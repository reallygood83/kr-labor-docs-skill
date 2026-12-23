#!/usr/bin/env bash
# install_nomu_tool.sh — 「노무 서류 도우미」 도구(lbiz-partners/lbiz-labor-docs-bot)를 ~/nomu-tool 에 설치하거나 안전하게 업데이트한다.
#
# 출처: 엘비즈파트너스(LBIZ Partners) https://github.com/lbiz-partners/lbiz-labor-docs-bot (MIT License)
#       원본 봇 지침 초안의 설치·업데이트 절차를 바탕으로 한 스크립트입니다.
#
# 사용법:
#   install_nomu_tool.sh              최신 정식 릴리즈로 설치/업데이트
#   install_nomu_tool.sh --check      오늘 이미 확인했으면 건너뛴다(하루 한 번)
#   install_nomu_tool.sh --tag v1.3   지정한 태그로 설치/업데이트
#   install_nomu_tool.sh --dir PATH   설치 위치 바꾸기(기본 ~/nomu-tool)
#
# 원칙: 받기·sha256 검사·시험이 모두 통과할 때만 바꾼다. 이전 판은 <설치위치>.prev 로 남긴다. 낮은 판으로 되돌리지 않는다.

set -uo pipefail

REPO="lbiz-partners/lbiz-labor-docs-bot"
TARGET="$HOME/nomu-tool"
TAG_OVERRIDE=""
DAILY=0

usage() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --check) DAILY=1 ;;
    --tag) shift; TAG_OVERRIDE="${1:-}"; [ -n "$TAG_OVERRIDE" ] || { echo "--tag 값이 없습니다." >&2; exit 2; } ;;
    --dir) shift; TARGET="${1:-}"; [ -n "$TARGET" ] || { echo "--dir 값이 없습니다." >&2; exit 2; } ;;
    -h|--help) usage; exit 0 ;;
    *) echo "알 수 없는 옵션: $1" >&2; usage; exit 2 ;;
  esac
  shift
done

PREV="${TARGET}.prev"
TODAY=$(date +%F)

for cmd in git curl python3 sha256sum; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "필요한 명령이 없습니다: $cmd" >&2; exit 1; }
done

if [ "$DAILY" = 1 ] && [ -f "$TARGET/.last_check" ] && [ "$(cat "$TARGET/.last_check")" = "$TODAY" ]; then
  echo "오늘은 이미 새 판을 확인했어요. 그대로 사용합니다."
  exit 0
fi

# 최신 정식 릴리즈 태그
if [ -n "$TAG_OVERRIDE" ]; then
  LATEST="$TAG_OVERRIDE"
else
  LATEST=$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" 2>/dev/null \
    | python3 -c "import sys,json; print(json.load(sys.stdin)['tag_name'])" 2>/dev/null) \
  || LATEST=$(git ls-remote --tags --refs "https://github.com/$REPO.git" 2>/dev/null | awk -F/ '{print $NF}' | sort -V | tail -1) \
  || LATEST=""
fi

# 지금 설치된 판
CURRENT=""
if [ -d "$TARGET" ]; then
  CURRENT=$(cat "$TARGET/.current_tag" 2>/dev/null || true)
  [ -z "$CURRENT" ] && CURRENT=$(git -C "$TARGET" describe --tags --exact-match 2>/dev/null || true)
  if [ -z "$CURRENT" ] && [ -f "$TARGET/VERSION" ]; then CURRENT="v$(cat "$TARGET/VERSION")"; fi
fi

if [ -z "$LATEST" ]; then
  echo "최신 판 정보를 읽지 못했어요(네트워크 확인). 쓰던 판을 그대로 사용합니다." >&2
  [ -d "$TARGET" ] && date +%F > "$TARGET/.last_check"
  exit 1
fi

if [ -d "$TARGET" ] && [ -n "$CURRENT" ] && [ -z "$TAG_OVERRIDE" ]; then
  NEWEST=$(printf '%s\n%s\n' "$CURRENT" "$LATEST" | sed '/^$/d' | sort -V | tail -1)
  if [ "$LATEST" = "$CURRENT" ] || [ "$NEWEST" != "$LATEST" ]; then
    echo "$CURRENT" > "$TARGET/.current_tag"
    date +%F > "$TARGET/.last_check"
    echo "새 판 없음: 지금 $CURRENT (최신 $LATEST)."
    exit 0
  fi
fi
if [ -d "$TARGET" ] && [ "$LATEST" = "$CURRENT" ]; then
  date +%F > "$TARGET/.last_check"
  echo "이미 $CURRENT 입니다."
  exit 0
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# 저장소에 없는 파일(작업 자료 out/ 등)을 새 판으로 옮긴다. 새 판에 이미 있는 파일은 덮지 않는다.
carry_user_data() {  # $1=쓰던 폴더 $2=새 폴더
  [ -d "$1" ] || return 0
  ( cd "$1" && { git ls-files --others -z 2>/dev/null || find . -mindepth 1 -maxdepth 1 ! -name .git -printf '%P\0'; } ) |
  while IFS= read -r -d '' f; do
    case "$f" in .last_check|.current_tag|*__pycache__*|*.pyc) continue ;; esac
    [ -e "$2/$f" ] && continue
    mkdir -p "$2/$(dirname "$f")" && cp -a "$1/$f" "$2/$f" || exit 1
  done
}

fail() {
  echo "$1 쓰던 판을 그대로 둡니다." >&2
  [ -d "$TARGET" ] && date +%F > "$TARGET/.last_check"
  exit 1
}

git clone --quiet --depth 1 --branch "$LATEST" "https://github.com/$REPO.git" "$TMP/new" \
  || fail "$LATEST 받기에 실패했어요."
( cd "$TMP/new" && sha256sum -c --quiet MANIFEST.txt ) \
  || fail "파일 검사(sha256sum -c MANIFEST.txt)에 실패했어요."
( cd "$TMP/new" && python3 -m unittest discover -s tests >/dev/null 2>&1 ) \
  || fail "자동 시험(unittest)에 실패했어요."
carry_user_data "$TARGET" "$TMP/new" \
  || fail "작업 자료를 옮기지 못했어요."

if [ -e "$TARGET" ]; then
  rm -rf "$PREV"
  mv "$TARGET" "$PREV" || fail "이전 판을 옮기지 못했어요."
fi
mkdir -p "$(dirname "$TARGET")"
mv "$TMP/new" "$TARGET" || fail "새 판을 제자리에 두지 못했어요."
date +%F > "$TARGET/.last_check"
echo "$LATEST" > "$TARGET/.current_tag"

if [ -n "$CURRENT" ]; then
  echo "노무 서류 도구를 $CURRENT 에서 $LATEST 로 바꿔 두었어요. (이전 판: $PREV)"
else
  echo "노무 서류 도구 $LATEST 를 $TARGET 에 설치했어요."
fi
