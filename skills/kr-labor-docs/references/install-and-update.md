# 설치와 업데이트 — 노무 서류 도우미 (kr-labor-docs)

> 출처: 엘비즈파트너스(LBIZ Partners) 「노무 서류 도우미」 v1.3 설치 절차(`docs/bot-instructions-draft/lbiz-labor-docs-getting-started/SKILL.md` 3절)를 바탕으로 정리했습니다.
> 원본: https://github.com/lbiz-partners/lbiz-labor-docs-bot · MIT License (Copyright (c) 2026 엘비즈파트너스(LBIZ Partners))

## 1. 필요한 프로그램

| 프로그램 | 용도 | 필수 여부 |
|---|---|---|
| `python3` (3.10 이상) | 도구 실행 | 필수 |
| `python-docx` (`pip install python-docx`) | DOCX 만들기 | 필수 |
| Node.js 18 이상 (`node`) | 계산 엔진(`engine/*.mjs`) | 필수(계산·임금명세서) |
| LibreOffice (`soffice`) + Noto Sans CJK KR 글꼴 | DOCX → PDF, 한글 표시 | PDF용(없으면 DOCX만) |
| poppler-utils (`pdftoppm`) | PDF → PNG 미리보기 | PNG 확인용 |
| `git`, `curl` | 도구 받기 | 설치 스크립트용 |
| `sha256sum` | 무결성 확인 | 필수 |

Debian/Ubuntu 예:
```bash
pip install python-docx
sudo apt-get install -y nodejs libreoffice fonts-noto-cjk poppler-utils git curl
```

## 2. 이 저장소에 들어 있는 도구 쓰기

이 저장소는 원본 도구 v1.3을 수정 없이 함께 담고 있다(`vendor/lbiz-labor-docs-bot/`의 `nomudocs/`, `engine/`, `render/`, `samples/`, `tests/`).
```bash
cd <이 저장소>/vendor/lbiz-labor-docs-bot
sha256sum -c MANIFEST.txt
python3 -m unittest discover -s tests
python3 -m nomudocs check samples/contract_regular.json
```

## 3. `~/nomu-tool` 설치·업데이트 (스크립트)

```bash
bash skills/kr-labor-docs/scripts/install_nomu_tool.sh            # 최신 정식 릴리즈 설치 또는 업데이트
bash skills/kr-labor-docs/scripts/install_nomu_tool.sh --check     # 하루 한 번만 확인(오늘 이미 확인했으면 건너뜀)
bash skills/kr-labor-docs/scripts/install_nomu_tool.sh --tag v1.3  # 특정 태그
```

스크립트가 하는 일 (원본 지침의 안전 절차와 같음):
1. 최신 정식 릴리즈 태그를 읽는다(`releases/latest` API → 실패하면 `git ls-remote --tags`). 공개 저장소라 토큰이 필요 없다.
2. 임시 폴더에 그 태그를 받는다.
3. `sha256sum -c MANIFEST.txt`와 `python3 -m unittest discover -s tests`를 돌린다.
4. **둘 다 통과할 때만** `~/nomu-tool`을 바꾼다. 쓰던 폴더의 저장소 밖 파일(`out/` 등 작업 자료)은 새 판으로 옮기고, 이전 판은 지우지 않고 `~/nomu-tool.prev`로 다음 교체 때까지 남긴다.
5. 더 낮은 판으로는 되돌리지 않는다. 네트워크·checksum·시험 중 하나라도 실패하면 쓰던 판을 그대로 둔다.
6. `~/nomu-tool/.last_check`(확인한 날짜)와 `~/nomu-tool/.current_tag`(설치한 태그)를 적는다.

판 확인은 **하루 한 번만** 한다(`--check`).

## 4. 손으로 설치하기

```bash
TAG=$(curl -fsSL https://api.github.com/repos/lbiz-partners/lbiz-labor-docs-bot/releases/latest | python3 -c "import sys,json; print(json.load(sys.stdin)['tag_name'])")
git clone --depth 1 --branch "$TAG" https://github.com/lbiz-partners/lbiz-labor-docs-bot ~/nomu-tool
cd ~/nomu-tool && sha256sum -c MANIFEST.txt
python3 -m unittest discover -s tests
```

## 5. 무결성 확인

```bash
cd ~/nomu-tool && sha256sum -c MANIFEST.txt
```
- 모든 줄이 `OK`여야 한다. 하나라도 다르면 그 도구를 쓰지 않고, SKILL.md 6절 「도구 없이 만들기」로 간다.

## 6. (선택) 공개 법령 조회 연결

- 법령 원문을 더 꼼꼼히 확인할 때 공개 법령 조회 MCP `https://mcp.gomdori.app/law`(제3자 무료 운영, 로그인 없음)를 쓸 수 있다.
- **사용자에게 먼저 묻고, 동의할 때만** 연결한다. 묻지 않고 연결하지 않는다. 조회할 때는 법령 이름·조문 번호 같은 검색어만 보낸다(개인정보 금지).
- 연결로 본 조문은 보조로만 쓰고, 이 스킬의 기준값·답 방식은 그대로 둔다.

---
> 출처: 엘비즈파트너스(LBIZ Partners) · https://github.com/lbiz-partners/lbiz-labor-docs-bot (v1.3) · MIT License
