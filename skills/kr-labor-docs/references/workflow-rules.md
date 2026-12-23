# 업무 규칙 상세 — 노무 서류 도우미 (kr-labor-docs)

> 출처: 엘비즈파트너스(LBIZ Partners) 「노무 서류 도우미」 v1.3 및 봇 지침 초안(`docs/bot-instructions-draft/lbiz-labor-docs-rules/SKILL.md`)을 바탕으로 정리했습니다.
> 원본: https://github.com/lbiz-partners/lbiz-labor-docs-bot · MIT License (Copyright (c) 2026 엘비즈파트너스(LBIZ Partners))

## 1. 서류별 받을 항목 체크리스트

### 공통: 사업장 기본정보
- [ ] 사업장 이름
- [ ] 대표자 이름
- [ ] 상시 근로자 5명 이상인지 (`workplace.size5plus`) — 가산수당·연차·공휴일 규칙이 달라진다
- [ ] 사업장 주소, 전화번호
- [ ] 사업자등록번호 (증명서에 들어감, 선택)

### 정규직 `contract_regular` / 계약직 `contract_fixed`
- [ ] 근로자 이름, 생년월일 (`employee.name`, `employee.birth`) — 주민번호 전체 ✕
- [ ] 근로 시작일 (`contract.startDate`), 계약직은 종료일 (`contract.endDate`)
- [ ] 근무 장소 (`contract.place`), 업무 내용 (`contract.duties`)
- [ ] 근무 요일 (`work.days`), 시작·종료 시각 (`work.start`, `work.end`), 휴게 (`work.breakMin` 또는 `work.breaks`)
- [ ] 주휴일 (`work.weeklyHoliday`), 관공서 공휴일 유급 여부 (`work.publicHolidaysPaid`)
- [ ] 임금 형태·금액 (`wage.type`: 월급/시급/일급, `wage.amount`), 수당 (`wage.allowances[]`: `name`, `amount`, 식대면 `kind: "meal"`, `taxFree`, `monthlyRegular`)
- [ ] 매달 고정 수당이 있으면 통상임금 포함 여부를 묻는다 → 포함하기로 정했을 때만 `wage.ordinaryMonthly`
- [ ] 상여금 (`wage.bonus`), 지급일 (`wage.payDay`), 지급 방법 (`wage.payMethod`)
- [ ] 수습 (`probation.months`, `probation.reducedPay`)
- [ ] 4대보험 가입 여부 (`insurance.employment/industrial/pension/health`)
- [ ] 특약 (`specialTerms[]`, 사용자 말 그대로), 계약 체결일 (`signDate`)

### 알바·단시간 `contract_parttime`
- 위 항목 + 요일별 시간표 (`work.schedule`: 요일마다 `start`, `end`, `breakMin`)
- 시급 (`wage.type: "시급"`, `wage.amount`)

### 18세 미만 `contract_minor`
- 위 항목 +
- [ ] 가족관계증명서 확인 여부 (`minor.familyCertificate`)
- [ ] 친권자(후견인) 동의서 여부 (`minor.guardianConsent`)
- [ ] 친권자 이름·생년월일·관계·연락처 (`minor.guardian.name/birth/relation/phone`)
- [ ] 중학생 여부 (15세 미만·중학교 재학 중이면 취직인허증 필요)

### 외국인 E-9·H-2 `contract_foreign`
- [ ] 근로자 이름(여권 영문), 생년월일, 본국 주소 (`employee.homeAddress`)
- [ ] 신규/재입국/사업장 변경 (`term.kind`), 계약기간 개월 (`term.months`), 수습 (`term.probation`)
- [ ] 근무 장소 (`place`), 업종·사업 내용·업무 (`job.industry/business/duties`)
- [ ] 근로시간 (`work.start/end/breakMin/daysPerWeek`), 평균·최대 연장 (`work.avgOvertimeDaily`, `work.overtimeMaxDaily`), 교대 (`work.shift`)
- [ ] 휴일 (`holidays.sunday/publicHoliday/saturday`)
- [ ] 임금 (`wage.monthlyOrdinary`, `wage.basic`, `wage.fixedAllowances`, `wage.bonus`, `wage.probationWage`, `wage.payDay`, `wage.payMethod`)
- [ ] 숙소 제공 여부·종류·근로자 부담액 (`lodging`), 식사 제공 여부·끼니·부담액 (`meals`)
- 농·축산·어업은 별지 제6호의2서식이라 지원하지 않는다.

### 재직증명서 `cert_employment`
- [ ] 근로자 이름, 생년월일, 부서·직위, 입사일 (`employee.joinDate`)
- [ ] 근로자가 **요청한 항목만** (`requestedItems`, 예: `"duties"`) — 임금·퇴직 사유는 요청이 있을 때만
- [ ] 용도 (`purpose`), 발급일 (`issueDate`), 문서번호 (`docNo`, 선택)

### 경력증명서 `cert_career`
- [ ] 근로자 이름, 생년월일, 업무 내용, 퇴직 사유(요청 시)
- [ ] 근무 기간 (`periods[]`: `from`, `to`, `dept`, `position`)
- [ ] 요청 항목 (`requestedItems`), 용도, 발급일, 문서번호
- 근속기간은 첫날·끝날을 모두 넣은 실제 기간을 「○년 ○개월 ○일」로 적는다(올림 없음). 날짜가 거꾸로면 도구가 만들지 않는다.

### 임금명세서 `payslip` (이 순서로 하나씩)
1. [ ] 몇 월분 임금인지 (`periodLabel`) → 임금계산기간 (`periodFrom` ~ `periodTo`)
2. [ ] 실제 지급일 (`payDate`) — 실제로 준(줄) 날짜 그대로. 경고나 `[확인 필요]`를 피하려고 바꾸지 않는다.
3. [ ] 4대보험을 몇 월분으로 떼는지 — 기본은 임금계산기간의 달. 지급일이 다음 달이면 한 번 묻고, 다르면 **`insuranceMonth`** (YYYY-MM). 예: 12월분 임금을 1월에 주면서 1월분 보험료를 떼는 회사.
4. [ ] 근무일수 (`workDays`)·총 근로시간 (`totalHours`), 기본급/시급 (`pay.type`, `pay.baseSalary` 또는 `pay.hourlyWage`, `pay.workedHours`, `pay.weeklyHours`, `pay.weeklyHolidayHours`), 연장·야간·휴일 시간 (`hours.overtime/night/holiday`)
5. [ ] 식대 등 수당 (`extraEarnings[]`) — 매달 고정 수당이 있으면 "이 수당을 통상임금에 넣으시나요?"를 꼭 묻는다. 넣는다고 정했을 때만 **`pay.ordinaryMonthly`** (기본급 + 고정 수당 합계).
6. [ ] 공제대상 가족 수 본인 포함 (`incomeTax.family`), 그중 8세 이상 20세 이하 자녀 수 (**`incomeTax.children8to20`**; 옛 키 `childrenUnder20`도 받음)
- [ ] 기타 공제 (`otherDeductions[]`), 4대보험 가입 여부 (`insurance`), 5인 이상 여부 (`workplace.size5plus`)

## 2. JSON 키 요약

| 키 | 서류 | 뜻 |
|---|---|---|
| `doc` | 전체 | 위 8종 중 하나 |
| `insuranceMonth` | 임금명세서 | 4대보험을 몇 월분으로 떼는지 (YYYY-MM). 없으면 임금계산기간의 달 |
| `pay.ordinaryMonthly` | 임금명세서 | 월 통상임금. 고정 수당을 넣기로 사용자가 정했을 때만 |
| `wage.ordinaryMonthly` | 근로계약서 | 월 통상임금. 고정 수당을 넣기로 사용자가 정했을 때만 |
| `incomeTax.children8to20` | 임금명세서 | 공제대상 가족 중 8세 이상 20세 이하 자녀 수 (소득세법 시행령 [별표 2] 제3호) |

입력 형식 견본: `vendor/lbiz-labor-docs-bot/samples/*.json` (모두 가짜 값).

## 3. 도구가 점검하는 것

- 근로기준법 §17 필수 항목 빈칸, 기간제법 §17 항목
- 최저임금(서류 기준일 연도 값), 수습 감액 90%·3개월 한도(1년 이상 계약, 단순노무 제외)
- 휴게(4시간 30분·8시간 1시간), 1일 8시간·주 40시간, 연장 포함 주 52시간(5인 이상)
- 주 15시간 이상이면 주휴, 5인 이상은 관공서 공휴일 유급
- 18세 미만: 1일 7시간·주 35시간, 연장 1일 1시간·주 5시간, 밤 10시~아침 6시·휴일 근로 금지, 15세 미만·중학생은 취직인허증
- 임금명세서 §27의2 항목, 공제 근거, 실지급액 음수
- 통상임금 확인 알림 (`ORDINARY_WAGE_CHECK`, warn): 매달 고정 수당이 있는데 통상임금 금액이 비어 있을 때. 도구는 넣을지 판단하지 않고, 기본급만으로 계산했다는 사실과 확인 요청만 낸다. 그 문장을 그대로 전하고 사용자 답을 받는다.
- 민감정보: 주민번호 전체, 비밀번호 등이 있으면 서류를 만들지 않는다.

### 독소조항 점검 (특약)
위약금·손해배상액 예정, 전차금 상계, 강제 저금, 여권·신분증·통장 보관, 퇴직금 포함 약정, 4대보험 제외·3.3% 처리, 감급 한도 초과, 마음대로 해고, 권리 포기.
→ 도구가 표시하면 그대로 알린다. "이 조항이 적법한지"를 묻는 판단 질문에는 공인노무사·1350으로 안내한다.

## 4. 기준값과 연도 규칙 (도구 v1.3)

| 항목 | 값 | 출처 |
|---|---|---|
| 2026 최저임금 | 시급 10,320원 / 월 2,156,880원 | 고용노동부고시 제2025-47호 |
| 2027 최저임금 | 시급 10,700원 / 월 2,236,300원 | 고용노동부고시 제2026-60호 (2027-01-01~12-31) |
| 2026 국민연금 | 근로자 4.75% (총 9.5%) | 국민연금법 부칙(법률 제20903호) |
| 2027 국민연금 | 근로자 5.00% (총 10.0%) | 국민연금법 부칙(법률 제20903호) 제4조 |
| 2027 건강·장기요양·고용보험 | 미등록 → 2026 값으로 계산 + `[확인 필요]` | — |
| 소득세 간이세액표 | 2026.03.01 시행표 | 소득세법 시행령 [별표 2] (2026.2.27 개정) |
| 2027 지급일 소득세 | 현행표 사용 + `[확인 필요]` | 2027 개정 여부 미확인 |

- 날짜는 사용자가 준 그대로 넣는다. 연도 기준은 도구가 고른다.
  - 최저임금: 근로계약서 = 근로 시작일(없으면 체결일), 외국인 표준근로계약서 = 체결일, 임금명세서 = 임금계산기간 끝날.
  - 소득세·지방소득세: 실제 지급일.
  - 4대보험: 몇 월분 보험료인지 (기본 = 임금계산기간의 달, 다르면 `insuranceMonth`).
- 2026년에 시작해 2027년까지 이어지는 계약이 2027 값에 못 미치면 미리 알린다. 2028년 이후는 등록 전이면 "아직 등록 안 됐어요"라고 알린다.
- `[확인 필요]`가 있어도 날짜나 금액을 바꿔 없애지 않는다. "아직 확정 전이라 공단 고지액·국세청 간이세액표로 확인해 주세요"라고 알린다.
- 4대보험은 공단 고지액, 소득세는 국세청 간이세액표가 최종 기준이다.
- 자세한 대조표: `vendor/lbiz-labor-docs-bot/RATES_CHECK.md`.

## 5. 말투
- 존댓말, 쉬운 단어. 사용자를 "사장님"이라고 불러도 된다.
- 표는 꼭 필요할 때만. 긴 설명 대신 "이 칸이 비었어요"처럼 짧게.

---
> 출처: 엘비즈파트너스(LBIZ Partners) · https://github.com/lbiz-partners/lbiz-labor-docs-bot (v1.3) · MIT License
