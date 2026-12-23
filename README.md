# kr-labor-docs-skill — 노무 서류 도우미 Agent Skill

> **출처 표시 (Attribution)**
> - 원작자: **엘비즈파트너스(LBIZ Partners)**
> - 원본 저장소: [`https://github.com/lbiz-partners/lbiz-labor-docs-bot`](https://github.com/lbiz-partners/lbiz-labor-docs-bot) (v1.3)
> - 라이선스: **MIT License** (`Copyright (c) 2026 엘비즈파트너스(LBIZ Partners)`) — 전문 [`LICENSE`](LICENSE), 자세한 출처 [`NOTICE.md`](NOTICE.md)
> - 정부 공개 기준 자료 출처: 고용노동부 표준근로계약서·최저임금 고시(고용노동부고시 제2026-60호 등), 국세청 근로소득 간이세액표(소득세법 시행령 [별표 2], 2026.03.01 시행), 국민연금법 부칙(법률 제20903호 제4조)
>
> 이 저장소는 엘비즈파트너스가 만든 「노무 서류 도우미」 도구(v1.3)와 봇 지침 초안을 **수정 없이 그대로 포함**하고, 이를 Claude Code·Cursor·Codex·Grok Bot 등에서 쓸 수 있는 범용 Agent Skills 형식으로 정리한 패키지입니다.

## 소개

사업주(사장님)가 알려 준 내용으로 **근로계약서·재직/경력증명서·임금명세서** 양식을 채우고, 최저임금·4대보험·소득세를 계산하고, 필수 항목 빈칸과 독소조항을 점검하는 AI 에이전트용 스킬입니다.
결과는 DOCX·PDF·PNG와 점검결과.json으로 나옵니다.

- **법률 자문이 아닙니다.** 판단·대리 작성·상담은 하지 않습니다.
- 원본 도구 `nomudocs` CLI(`python3 -m nomudocs check/make`)를 그대로 사용합니다.

## 지원 서류 8종

| 서류 | `doc` 값 | 기준 양식 |
|---|---|---|
| 정규직 근로계약서 | `contract_regular` | 고용노동부 표준근로계약서(기간의 정함이 없는 경우) |
| 계약직 근로계약서 | `contract_fixed` | 표준근로계약서(기간의 정함이 있는 경우) |
| 알바·단시간 근로계약서 | `contract_parttime` | 단시간근로자 표준근로계약서 |
| 18세 미만 근로계약서 | `contract_minor` | 연소근로자 표준근로계약서 + 친권자 동의서 |
| 외국인(E-9·H-2) 근로계약서 | `contract_foreign` | 외국인고용법 시행규칙 별지 제6호서식 |
| 재직증명서 | `cert_employment` | 근로기준법 §39 |
| 경력증명서 | `cert_career` | 근로기준법 §39 |
| 임금명세서 | `payslip` | 근로기준법 §48②, 시행령 §27의2 |

지원하지 않음: 농·축산·어업 외국인용 별지 제6호의2서식, 해고예고통지서·징계·합의서.

## 설치

### 스킬 설치 (Claude Code / Cursor / Codex / Grok Bot)

스킬 폴더는 [`skills/kr-labor-docs/`](skills/kr-labor-docs/SKILL.md) 입니다.

```bash
# skills CLI (Claude Code, Cursor, Codex 등)
npx skills add reallygood83/kr-labor-docs-skill
```

- **Claude Code**: `~/.claude/skills/kr-labor-docs/` (개인) 또는 프로젝트의 `.claude/skills/kr-labor-docs/` 에 복사
- **Cursor**: 프로젝트의 `.cursor/skills/kr-labor-docs/` 또는 `.agents/skills/kr-labor-docs/` 에 복사
- **Codex**: `~/.codex/skills/kr-labor-docs/` 또는 프로젝트의 `.agents/skills/kr-labor-docs/` 에 복사
- **Grok Bot**: 스킬 폴더 `skills/kr-labor-docs/` 를 봇 스킬로 등록

```bash
git clone https://github.com/reallygood83/kr-labor-docs-skill.git
cp -r kr-labor-docs-skill/skills/kr-labor-docs ~/.claude/skills/   # 예: Claude Code
```

### 도구 설치 (`~/nomu-tool`)

필요한 프로그램: Python 3.10+, `python-docx`, Node.js 18+, (PDF용) LibreOffice + Noto Sans CJK KR, (PNG용) poppler-utils.

```bash
pip install python-docx
bash skills/kr-labor-docs/scripts/install_nomu_tool.sh
```

이 스크립트는 원본 저장소의 최신 정식 릴리즈를 받아 `sha256sum -c MANIFEST.txt`와 `python3 -m unittest discover -s tests`가 **둘 다 통과할 때만** 설치·교체합니다.
이 저장소의 `vendor/lbiz-labor-docs-bot/` 에도 원본 v1.3이 그대로 들어 있어 바로 쓸 수 있습니다.
자세한 내용: [skills/kr-labor-docs/references/install-and-update.md](skills/kr-labor-docs/references/install-and-update.md)

## 사용법

에이전트에게 이렇게 말하면 됩니다.

> 새 알바 근로계약서 만들어 줘. 12월 1일부터, 월·수·금 10시~15시, 시급 10,500원.

에이전트는 사업장 기본정보 → 서류별 항목을 한 번에 하나씩 확인한 뒤 아래 명령으로 점검·생성합니다.

함께 들어 있는 원본 도구(v1.3)로 실행:
```bash
cd vendor/lbiz-labor-docs-bot
python3 -m nomudocs check samples/contract_regular.json              # 점검만
python3 -m nomudocs make  samples/contract_regular.json out/job1     # DOCX + PDF + PNG + 점검결과.json
python3 -m unittest discover -s tests                                # 자동 시험
sha256sum -c MANIFEST.txt                                            # 원본 파일 무결성 확인
```

설치 스크립트로 받은 도구(`~/nomu-tool`)로 실행:
```bash
cd ~/nomu-tool
python3 -m nomudocs check samples/contract_regular.json
python3 -m nomudocs make  samples/contract_regular.json out/job1
```

업무 규칙 전체는 [skills/kr-labor-docs/SKILL.md](skills/kr-labor-docs/SKILL.md), 서류별 체크리스트는 [skills/kr-labor-docs/references/workflow-rules.md](skills/kr-labor-docs/references/workflow-rules.md)에 있습니다.

## 저장소 구조

```
skills/kr-labor-docs/
  SKILL.md                      스킬 본문 (역할·경계, 개인정보, 8종 서류, CLI, 기준값, 폴백)
  references/workflow-rules.md  서류별 체크리스트, JSON 키, 독소조항, 기준값·연도 규칙
  references/install-and-update.md  설치·업데이트·무결성 확인
  scripts/install_nomu_tool.sh  ~/nomu-tool 설치·안전 업데이트 스크립트
vendor/lbiz-labor-docs-bot/     원본 도구 v1.3 (수정 없음, git archive v1.3 그대로)
  nomudocs/ engine/ render/ samples/ tests/ docs/
  LICENSE NOTICE.md MANIFEST.txt README.md RATES_CHECK.md ...
LICENSE, NOTICE.md              원본과 같은 내용의 MIT 라이선스·출처 파일
.gitignore                      원본과 같은 내용
README.md                       이 안내 문서
```

> 원본 도구는 `vendor/lbiz-labor-docs-bot/` 한 곳에만 두고, 저장소에는 바로가기(심볼릭 링크)를 쓰지 않았습니다(Windows에서도 그대로 받을 수 있습니다).
> 원본 v1.3의 자동 시험 중 하나가 "도구 폴더에 `skills/` 폴더가 없어야 한다"를 확인하기 때문에, 원본 파일을 고치지 않도록 도구를 하위 폴더에 분리했습니다.
> 원본 파일 무결성 확인과 자동 시험은 `vendor/lbiz-labor-docs-bot/` 안에서 실행합니다.

## 면책 고지

- 이 스킬과 도구는 **양식 채우기·계산·빈칸 점검 도구**이며 **법률 자문이 아닙니다.**
- 서류 내용의 확인과 근로자에게 교부하는 책임은 **사업주**에게 있습니다.
- 해고·징계·체불·다툼·산재·조항의 적법성처럼 판단이 필요한 일은 **공인노무사** 또는 **고용노동부 고객상담센터(국번 없이 1350)** 에 문의하세요.
- 4대보험은 공단 고지액, 소득세는 국세청 근로소득 간이세액표가 최종 기준입니다. 도구가 `[확인 필요]`로 표시한 값은 확정값이 아닙니다.
- 소프트웨어는 MIT 라이선스에 따라 「있는 그대로」 제공되며 결과를 보증하지 않습니다.

## 개인정보 보호

- 주민등록번호 전체는 받지 않습니다(생년월일만). 비밀번호·계좌번호도 받지 않습니다.
- 만든 파일과 입력 JSON은 전달한 뒤 바로 지웁니다(`out/<작업>`).
- 근로자 개인정보를 오래 저장하지 않습니다.
- 이 저장소의 예시(`vendor/lbiz-labor-docs-bot/samples/`)는 모두 원본에 들어 있던 가짜 값입니다.

## 라이선스와 출처

- 라이선스: **MIT License** — [`LICENSE`](LICENSE)
- 원본 도구와 계산 엔진(`engine/vendor/`)의 저작권: **엘비즈파트너스(LBIZ Partners)**
- 이 패키지에서 새로 정리한 스킬 문서(`skills/`, `README.md`)도 같은 MIT 라이선스를 따르며, 원본 저작권 표시를 함께 둡니다.

---

> **출처 표시 (Attribution)**
> - 원작자: **엘비즈파트너스(LBIZ Partners)**
> - 원본 저장소: [`https://github.com/lbiz-partners/lbiz-labor-docs-bot`](https://github.com/lbiz-partners/lbiz-labor-docs-bot) (v1.3)
> - 라이선스: **MIT License** (`Copyright (c) 2026 엘비즈파트너스(LBIZ Partners)`) — 전문 [`LICENSE`](LICENSE), 자세한 출처 [`NOTICE.md`](NOTICE.md)
> - 정부 공개 기준 자료 출처: 고용노동부 표준근로계약서·최저임금 고시(고용노동부고시 제2026-60호 등), 국세청 근로소득 간이세액표(소득세법 시행령 [별표 2], 2026.03.01 시행), 국민연금법 부칙(법률 제20903호 제4조)
>
> 이 저장소는 엘비즈파트너스가 만든 「노무 서류 도우미」 도구(v1.3)와 봇 지침 초안을 **수정 없이 그대로 포함**하고, 이를 Claude Code·Cursor·Codex·Grok Bot 등에서 쓸 수 있는 범용 Agent Skills 형식으로 정리한 패키지입니다.
