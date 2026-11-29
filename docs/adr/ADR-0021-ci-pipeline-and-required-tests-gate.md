# ADR-0021: CI 파이프라인 C0~C10과 "있어야 할 테스트" 게이트 — ADR-0002 판정의 확장

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: B5 품질(QA) 설계자
- **근거 자료**: `docs/quality/TEST_PLAN.md` §0.1(B5-T1~T6)·§4·§5, ADR-0002, `docs/architecture/TECH_SPIKE_REPORT.md` §2·§3·§5, `docs/architecture/ARCHITECTURE.md` §2.4, `docs/module-system/MODULE_SYSTEM.md` §9.5·§10.3·§12

## 맥락

- ADR-0002가 테스트 프레임워크(GdUnit4 6.2.3)와 엔진 밖 판정 V1~V7을 정했다. 그 뒤 계층 검사(ARCHITECTURE §2.4), 모듈 검증 CLI(MODULE_SYSTEM §9), 모든 스테이지 풀이 가능성(D-021)이 생겨 **CI 단계와 판정을 한 곳에서** 정해야 한다.
- B5 실측(2026-11-28, GdUnit4 6.2.3, Godot 4.7.2): CLI 기본은 **fail-fast** — `-c` 없이 실행하면 실패한 suite의 나머지 테스트가 **실행되지 않고**, XML은 루트 `tests="4"`·`skipped="0"`인 채 `<testcase>` 요소만 3개다(TEST_PLAN B5-T1). ADR-0002 §2 명령에는 `-c`가 없다. XML `testsuite@timestamp`는 UTC, 로그 요약에 `orphans` 수가 있다(B5-T2·T3).
- 원문 §14 「실행하지 않고 통과했다고 보고 금지」, §16-7. 녹색 결과는 "있는 테스트가 통과"일 뿐이라, 계획 문서(CODING_ENGINE §13 216개, MODULE_SYSTEM §12 147케이스, TEST_PLAN §3 186개, UI_UX_SPEC UX-A 11개)에 있는 테스트가 **실제로 존재하고 돌았는지**는 아무도 확인하지 않는다.
- 외부 CI 서비스는 기본 요구로 넣지 않는다(BRIEF §7-9, D-023).

## 결정

1. **로컬 스크립트가 정본**: `tools/ci/run_ci.sh`(+ `.ps1`) 한 명령으로 C0 환경 확인(엔진 `4.7.2.stable.official.ed1daf0bf` 정확 일치, GdUnit4 6.2.3, 새 실행 폴더) → C1 `.godot/` 삭제 후 `--import` → C2 `check_scripts.gd` → C3 `layer_check.gd` → C4 정적 도구·계획 ID 추출 → C5 모듈 CLI FULL → C6 GdUnit4 headless → C7 풀이 가능성 대조 → C8 있어야 할 테스트 → C9 종합 판정 → C10 보고서. 창 모드 작업 W1~W3는 `--windowed`. 단계별 외부 타임아웃(30/300/120/120/120/300/900/60 s, 전체 45분)은 Phase 1 실측 후 "실측 × 5"로 다시 정한다. C0·C1 실패만 중단, 나머지는 끝까지 돌고 C9에서 한 번에 판정.
2. **GdUnit4는 언제나 `-c`** 로 실행한다(ADR-0002 §2 명령 수정 제안). 재시도(`flaky_check_enable`)는 끈 채 고정.
3. **판정 확장**(하나라도 어긋나면 FAIL): ADR-0002 V1~V7(V6은 "suite 파일마다 `<testcase>` **요소** 수 = `func test_` 정의 수"로 강화, `tests` 속성은 쓰지 않음) + **V8** 건너뛴 테스트 0(승인 면제만 예외) · **V9** 신선도(새 폴더, 산출물 수정 시각·XML UTC timestamp가 실행 창 안) · **V10** `check_scripts`의 `files=N` = 바깥에서 센 `.gd` 수 · **V11** 로그 `Overall Summary` 1줄·testcase 수 일치·`orphans = 0` · **L1** 계층 표식 · **T1** 정적 도구 표식 · **M1~M7**(MODULE_SYSTEM) · **S1** 스테이지 수 = CLI `stages_solved` = 풀이 testcase 수 · **R1~R5**.
4. **"있어야 할 테스트" 게이트(R)**: 계획 테스트 함수 위에 `## @test-id <ID>` 주석(계획 문서의 함수 이름은 그대로). `extract_planned_tests.py`가 **문서를 정본으로** ID·적용 Phase·조건부 여부를 추출하고(문서가 적은 합계와 추출 수가 같아야 함 — R4), `check_required_tests.py`가 R1 존재 · R2 유일·오타 없음 · R3 이번 실행 XML에서 실행·통과 · R5 동적 케이스(스테이지별)·결함 회귀를 대조한다. 요구 집합은 Phase마다 커지고 줄지 않는다. 직전 게이트 대비 사라진 ID는 경고.
5. **면제(waiver)** 는 `tests/waivers.json`에 사유·만료 Phase와 함께, **승인자는 사용자**. 면제는 통과로 세지 않고 보고서에 따로 보인다.
6. **판정기 자기 검증**: 기록 재생(매 실행)과 실제 실행(`selftest_live.sh`, Phase 게이트마다) 두 방식으로 SELF-01~12(assert 실패·push_error·런타임 오류·파싱 오류·import 생략·무한 루프·옛 XML·빠진 suite·깨진 비테스트 스크립트·계획 ID 누락·push_error 설정 삭제·대조군 PASS)를 돌려 기대 판정과 일치해야 한다 — REQ-TEST-901의 "확인 기록".
7. **증거**: 산출물은 `build/ci/<run_id>/`(git 제외), 게이트 증거는 `verdict.json`·`summary.md`·`run.json`·`required_tests.json`·`results.xml` 사본을 `docs/phase-reports/evidence/P<N>/<run_id>/`에, 보고서에는 run_id와 `verdict.json` SHA-256.

## 근거

- fail-fast 기본값은 실측으로 확인한 "조용히 빠지는 테스트" 경로다. V6을 요소 수·suite별로 세고 `-c`를 강제하면 두 겹으로 막힌다.
- 계획 ID 대조는 "테스트를 안 쓰고 녹색"을 막는 유일한 기계적 방법이다. 문서를 정본으로 삼으면 계획과 코드가 어긋날 때 둘 중 하나를 고치게 강제된다(원문 §16-3 설계 문서 유지).
- 주석 태그는 계획 문서(CODING_ENGINE §13.0 "함수 이름 = 아래 이름")를 그대로 지키면서 ID를 붙일 수 있다.
- 모든 판정이 엔진 밖(Python 표준 라이브러리·셸)이라 프레임워크·엔진 버전이 바뀌어도 유지된다(ADR-0002와 같은 정신).

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 테스트 함수 이름에 ID 넣기(`test_pm_t01_…`) | XML에 ID가 바로 보이는 장점이 있지만 CODING_ENGINE·MODULE_SYSTEM이 이미 정한 함수 이름을 바꿔야 한다. 주석 + 소스 대조로 같은 효과 |
| 테스트 개수 하한만 검사(예: ≥ 500) | 어떤 테스트가 빠졌는지 모르고, 다른 테스트를 늘리면 숨겨진다 |
| 계획 ID 목록을 별도 파일로 손으로 관리 | 문서와 목록이 어긋난다. 문서가 정본이어야 한 곳만 고친다 |
| 외부 CI 서비스를 정본으로 | 외부 의존(BRIEF §7-9). 로컬 스크립트를 그대로 외부에서 돌리는 것은 선택으로 허용 |
| 실패 시 자동 재시도 | 가끔 실패하는 결함을 숨긴다(원문 §16-7 취지 위반) |
| 첫 실패에서 파이프라인 중단 | 한 번에 볼 수 있는 증거가 줄고, 뒤 단계(풀이·R 게이트)의 결과가 없어 판정이 불완전 |

## 결과

**좋은 점** — "있는데 안 돈 테스트", "계획했는데 없는 테스트", "옛 결과 재사용", "고아 노드 누수"까지 판정이 잡는다. Phase 보고서의 자동 테스트 칸이 기계 산출물(`summary.md`)과 해시로 묶인다.

**나쁜 점·위험** — 문서 표 형식이 깨지면 추출이 깨진다(R4가 잡지만 작성자 부담). `@test-id` 주석을 다는 규율이 필요하다. 표 구동 테스트는 여러 ID를 한 함수가 맡아 ID별 결과가 XML에 따로 나오지 않는다(실패 메시지에 ID를 넣는 규칙으로 보완). 매개변수 테스트의 XML 이름 형식·`assert_error`가 남기는 로그·`simulate_frames`의 headless 동작은 미실측(Phase 1).

**후속 작업(Phase 1)** — `tools/ci/` 스크립트 6종(`run_ci`·`to`·`check_layers`·`check_modules`·`judge_ci.py`·`extract_planned_tests.py`·`check_required_tests.py`·`check_solvability.py`), `tests/fixtures/ci_selftest/`, ADR-0002 §2 명령에 `-c` 반영(A1·Queen), 첫 실측 소요 시간으로 타임아웃 재설정.

## 관련 REQ · 문서

REQ-TEST-024·025·901·902, REQ-PROC-002·004·027·115·136·145·152 · 원문 §13·§14·§16-7·§16-10 · BRIEF D-010·D-021·§8 · ADR-0002, ADR-0023 · `docs/quality/TEST_PLAN.md` §4·§5·§3.12 · `docs/module-system/MODULE_SYSTEM.md` §9.5·§10.3 · `docs/architecture/ARCHITECTURE.md` §2.4

## 개정 이력

- 개정(2026-11-28, 수정 라운드 1 — **결정 1~7 유지**): ① 계층 검사 범위를 ARCHITECTURE v0.4 §2.4의 **R-1~R-17**로(R-14 편집기 → 실행 엔진 참조 금지, R-15 모듈 처리 코드의 `Expression`·`str_to_var` 등 금지, R-16 OS 질의는 platform 폴더 안에서만·presentation `change_scene_to_*` 금지, R-17 Mock 접두 클래스는 테스트 지원 폴더에만), 검사기 자기 검증 견본 LC-T16~T19를 TEST_PLAN §3.11에 등록. C4에 가칭 폐기 검사 `check_brand.sh`(표식 `BRAND_CHECK RESULT:` — T1 판정에 포함, REQ-BRAND-002). ② **제품 대체 구현 ≠ 테스트 대역**(Queen QD-1, R2-003): `InstantPresenter`·`VirtualClock`(application)·`RawDirModuleSource`(tools)는 제품 코드이고 Mock은 테스트 지원 폴더에만 두며, `Instant*`는 Mock 접두어가 아니다. 같은 `class_name`을 테스트 쪽에 다시 정의하면 R-10이 실패로 잡는다(LC-T10 견본). 보고서는 "대역 통과 / headless 제품 경로 통과 / 창 모드 실제 표현 통과"를 구분해 쓴다(TEST_PLAN §1.4). ③ R 게이트가 대조하는 계획 ID 원천의 수가 바뀌었다 — TEST_PLAN §3 186 → **206**(IT-CE-13, LC-T16~T19, PB-T08·T09, PS-T12~T14, 새 접두어 **CT** CT-T01~T08 모듈별 콘텐츠 규칙·**LG** LG-T01·T02 로그 개인정보), CODING_ENGINE §13 합계는 그 문서 §13 합계 줄이 정본(수정 라운드 1에 216 → **231** — TEST_PLAN §0.2·§3.0이 인용), 계획 ID 전체 560 → **595**(CE 231 + MODULE_SYSTEM 147 + UX-A 11 + TEST_PLAN 206). 추출 자기 검증(R4)은 각 문서가 적은 합계와 같아야 한다는 규칙 그대로.
- 개정(2026-11-29, 수정 라운드 2 — **결정 1·3·6 보충, 나머지 유지** · R3 AR3-010·AR3-021·AR3-002, Queen QD-14·QD-15): ① 결정 1의 순서에 **C0b 가져오기 전 텍스트 검사**를 C0와 C1 사이에 넣는다 — `python3 -I tools/ci/pre_import_check.py`(엔진 밖, MODULE_SYSTEM §9 정본: `modules/**`의 `.import` `import_script/path`·`nodes/root_script`, `.gd` 위치·`@tool`·`static`, 씬 텍스트 금지 규칙 §3.6.2). 첫 판은 `--import`(C1)가 모듈 보안 검사(C5)보다 먼저 돌아, 검사기가 스스로 "`--import` 때 코드를 실행한다"고 적은 설정이 검사 전에 실행됐다(AR3-010). C0b 실패는 C0·C1처럼 **중단**(가져오기를 하지 않는다). ② 결정 3에 **PI**(C0b 표식 `PRE_IMPORT_CHECK RESULT: PASS violations=0` 1개 + C1이 C0b 뒤에 시작)를 더한다. ③ 결정 6의 판정기 자기 검증을 **SELF-01~14**로: SELF-13 테스트 프로필에서 기대하지 않은 BokoLog ERROR(기록 전용 싱크라 `push_error` 없음 — ADR-0002 개정·TEST_PLAN DT-12)가 `after_test` 단언으로 FAIL, SELF-14 R3-E1 씬·`import_script`를 심으면 PI FAIL + `--import` 미실행. ④ C3 계층 검사는 ARCHITECTURE v0.5 §2.4(QD-15 — 상대 경로·`uid://` 풀기, 전역 허용 목록, `/root` 접근, 트리 일시정지 쓰기 R-18, presentation 흐름·저장 쓰기 호출 R-19)를 따르고 견본은 TEST_PLAN LC-T20~T27. ⑤ 계획 ID 수(맥락 절의 첫 판 수치는 기록으로 남김): CODING_ENGINE 241 · MODULE_SYSTEM 158 · TEST_PLAN 233 · UI_UX_SPEC UX-A 11 = **643**(R4가 이 합계를 문서와 대조).
- 개정(2026-11-29, Queen — 수정 라운드 2-보충 합계 갱신, 결정 유지): 위 ⑤의 계획 ID 수는 AR3-101~104 반영 뒤 CODING_ENGINE 241 · MODULE_SYSTEM **162** · TEST_PLAN **237** · UI_UX_SPEC UX-A 11 = **651**(R4는 문서에 적힌 현재 합계와 대조한다 — 이 줄의 숫자를 정본으로 삼지 않는다).
- 개정(2026-11-29, 좁은 재검증 V1 대응 — 결정 유지, 합계·표기 갱신, ARCH_REVIEW §7 AR3-201~205): ① 위 ⑤의 계획 ID 수는 V1 반영 뒤 CODING_ENGINE 241 · MODULE_SYSTEM **163**(MT-195) · TEST_PLAN **241**(LC-T30~T32·SD-T29) · UI_UX_SPEC UX-A 11 = **656**(R4는 문서에 적힌 현재 합계와 대조한다 — 이 줄의 숫자를 정본으로 삼지 않는다) ② 위 개정 줄 ③의 SELF-13 "Logger ERROR"를 BoKo 로거의 새 이름 `BokoLog`로 고쳤다(ADR-0028 개정).
