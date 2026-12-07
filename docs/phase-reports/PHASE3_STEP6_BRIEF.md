# Phase 3 단계 6 지시 — 수정 라운드 + 정본 맞춤 (Queen, 2026-12-08)

> 입력: `PHASE3_STEP6_INVENTORY.md`(남은 86항목 — 묶음 W1~W5 = 작업자 **P3-I·J·K·L·N**) · `PHASE3_REVIEW.md`(R-α A1~A12 · M1 · R-β B1~B25 · 정본 어긋남) · BRIEF D-055~D-065 ·
> 공통 규칙 = `PHASE3_STEP2_BRIEF.md` §1~§4 + `PHASE3_STEP3_BRIEF.md` §2(아래가 다르게 정한 곳만 덮어쓴다). 시작 커밋 = 이 지시를 담은 커밋 또는 그 뒤(`git log --oneline -1`, 아니면 `git merge --ff-only main`).

## 1. 순서

| 차례 | 작업자 | 일 | 비고 |
|---|---|---|---|
| 6a (동시) | **P3-I** 엔진 코드 · **P3-J** 화면 코드 · **P3-L** 엔진 계약 정본 · **P3-N** UX·게임·성능 정본 | §4 | 결정(§2)·계약(§3)은 Queen이 정했다 — 정본과 코드를 동시에 써도 같은 이름·뜻으로 맞는다 |
| 6b | **P3-K** 도구·시험 인프라·TEST_PLAN·측정 | §4.5 | P3-I·J 병합 뒤, 다른 Godot 실행이 없는 조용한 때(측정 — load ≤ 4) |

- **P3-J는 P3-I의 새 API(§3 C6-1)를 쓰는 부분(목표 칩·박자 구슬의 표현 기준)을 맨 나중에 한다**: `git log main --oneline | grep "Merge P3-I"`가 보이면 `git merge main`(충돌 없으면) 뒤 진행. 안 보이면 다른 일을 먼저 끝내고, 그것만 남으면 5분 간격으로 최대 3시간 기다린다(백그라운드 루프 — foreground sleep 금지). 그래도 없으면 그 부분은 "P3-I 대기"로 보고하고 끝낸다(대역·스텁으로 꾸미지 않는다).
- 정본 작업자(P3-L·N)는 문서만 고친다 — Godot 실행은 필요 없다(문서 R1만).

## 2. Queen 결정 D-065

**목록 §5의 Q1~Q18 = 권장안 그대로**. 덧붙임:
- **Q1 VM-P1 = (a)**: 열쇠 정의(스냅숏 정규 직렬화)·SIM-T52 기대 그대로 + 상태 세대 캐시(§3 C6-5). (b)는 P3-K 전·후 측정이 요구할 때만.
- **Q2 VM-P2 = (a)**: §3 C6-4.
- **Q6 N-B14**: 재현 시험 먼저(화면 문장에 `{n}`이 글자로 남는가) → 남으면 (a) `n` 채움.
- **Q9 + R-β B8 — 실행 시각화(UI_UX_SPEC §6.2~§6.4) 이번 범위**: 실행 중 변수 띠(REQ-BLOCK-020 — C6-6) · 명령 없는 단계 강조 **최소 표시 250 ms(표시 전용 — VM을 기다리게 하지 않는다, CE 정본 그대로)** · 단위 진행 칩 "2/3" · 반복 꼬리 "2/3"·"2번째"·"∞ 5번째" · 고른 분기 ✔/✘ 배지. **P6로 옮김**(정본에 P6 표시 + Phase 3 보고서 미구현 표): 고르지 않은 몸통 40 % 흐림 · "⤵ 함수 실행 중" 꼬리표 · 한 단계 "다음" 점선·꼬리표 · 식 값 말풍선 "= 6". 까닭: 원문 §5.3 「현재 실행 중인 블록 표시·실행 순서 표시」와 REQ-EXEC-014·015 수용 기준은 이번 범위로 채워지고, 옮기는 것은 설계 문서의 다듬기다 — 보고서에 숨기지 않고 적는다.
- **Q15**: 한 단계 꼬리표 가림(R-β B3) 단계 6.
- **R-β B4 「모두 지우기」**: REQ-UI-811(Should, P3 — OD-17 "Should 전부" 채택)이라 이번에 만든다 — §3 C6-2(기존 묶음 연산 ED-BATCH로, 새 연산 종류 없음).
- **R-β B7 구름 박자 구슬·4상태 예고(UI_UX_SPEC §6.15)**: 정본에 Phase 표시가 없고 메커닉이 P3에 있으므로 이번 범위.
- **R-β B12 ENDING 감시**: §3 C6-3.
- **R-β B18 Compact 브리핑 말줄임**: 브리핑 줄을 한 번 누르면 전문 팝오버가 열릴 때만 말줄임 허용(UI_UX_SPEC §9.1·§4.4 예외 한 줄 — P3-N, 구현 P3-J).
- **정본 어긋남 R-β ⑤ `collect_count` 문장**: 목표 종류 이름을 인수 `{item}`으로(CE §10 — P3-L, `coding.json`·평가 인수 — P3-I).
- **정본 어긋남 R-β ⑥ 움직임 줄이기 중 소개 반짝임**: UI_UX_SPEC §7.7을 따른다 — 크기 튐 없이 같은 시간 동안 고정 테두리 강조(§4.7 문구 정정 — P3-N, 구현 P3-J).
- **블록 범주 색(R-β 독자 IP 메모)**: P3는 그대로(색맹 구분도 S-4 실측과 묶여 있음) — 사람 확인 UX-H12에 넣고 Phase 3 승인 때 사용자에게 알린다.
- **판별력 기준(R-β 변이 18 살아남음)**: 이번 수정의 완료 조건에 "R-β 변이 R03~R23 중 살아남은 것이 다시 돌렸을 때 잡힌다"를 넣는다(P3-K가 같은 변이 도구로 다시 돌려 확인). 새 시험은 **계획 ID를 새로 만들지 않는다** — ID 없는 보조 시험이거나 기존 ID 함수 안의 단언(계획 ID 합계 656 · P3 필수 428 불변, R4).

## 3. 계약 (Queen 확정 — 이 이름·뜻 그대로. 정본은 P3-L이 AR·CE·DM에 적는다)

| # | 계약 | 뜻 |
|---|---|---|
| **C6-1** | `ExecutionDebugger.get_goal_status() -> Array[GoalStatus]` | **표현까지 끝난 상태** 기준의 목표 진행(마지막 `on_outcome` 때 평가). prepare·처음 자리로(IDLE) 뒤 = 그 보드의 처음 상태 값. **해 보기(둘러보기) 실행은 갱신하지 않는다**(칩은 실행 전 값 — IX-R2 "시도로 세지 않음"과 같은 뜻). `StepInfo.tick`·`next_tick_cloud`도 표현 기준이어야 한다(시뮬레이션이 한 명령 앞선 값을 보이지 않게) — P3-I가 지금 뜻을 확인하고 다르면 맞춘다. 화면의 목표 칩·박자 구슬은 이것과 `StageSession.cloud_params()`만 쓴다(R-α A3) |
| **C6-2** | 「모두 지우기」 = `EditOp.composite`(ED-BATCH) | **새 연산 종류를 만들지 않는다**(EditOp 14종 그대로): 화면이 고정 블록(시작·끝) 밖 최상위 노드(main 문장 → 함수 정의 순)를 지우는 연산 묶음 하나를 적용한다 — 전부 아니면 전무, 되돌리기 **1칸**으로 전부 복원. 이미 비었으면 아무것도 하지 않음(되돌리기 기록 없음). 실행 중 잠금 규칙은 다른 연산과 같다. P3-J 몫(엔진 변경 없음 — 묶음이 실제로 1칸인지 시험) |
| **C6-3** | ENDING 감시 | ENDING 진입 때 EC-W1과 같은 감시 시간(잘린 dt 누적, 일시정지 이유가 있으면 세지 않음)을 건다. 넘으면 경고 로그 `outcome_presentation_timeout` → `outcome_presented(g)`와 같은 처리(R-β B12) |
| **C6-4** | `ExecutionLimits.frame_time_cap_ms: float` | 한 `tick()` 안의 VM 실행 시간 상한. **제품 기본 2.0**, 0 = 끔. `ClockPort`로 tick 안 경과를 재고 넘으면 그 tick을 끝낸다(다음 프레임에 이어 감 — 결과·단계 순서 불변, DET-4). HeadlessRunner·InstantPresenter 경로는 0(끔 — headless 결과·EC-T38·IT-CE 기대 불변). core 기본값만(모듈 스테이지 JSON으로 덮어쓰지 않음). K-12 표에 한 행 |
| **C6-5** | 무한 반복 열쇠 캐시 | BoardSimulation에 **상태 세대**(상태를 바꾸는 모든 경로에서 +1)를 두고 `state_key(L)`은 같은 세대·같은 `L`이면 지난 문자열을 재사용한다. 열쇠 정의·SIM-T52 기대·AR3-020 "별도 직렬화 금지" 그대로(캐시는 같은 직렬화의 재사용) |
| **C6-6** | `BlockEditor.show_variable_values(values: Dictionary) -> void` (variable_id → int) | 화면이 실행·한 단계 표시를 반영할 때마다(`refresh_run_view`) 부르고, 끝난 뒤에도 남기며, IDLE(prepare·처음 자리로)에서 비운다. `show_step_info`(꼬리표)는 한 단계 전용 그대로 |
| **C6-7** | R-14 강화 | `presentation/editor/**`·`presentation/hud/**`는 세션의 월드 포트를 받지 않는다(`get_world` 호출 금지) — 규칙·검사기 견본은 **P3-K가 P3-J 병합 뒤** 켠다. P3-J는 그 전에 호출을 모두 없앤다 |

## 4. 작업자별 일 · 소유 (소유 밖은 고치지 않는다 — 필요하면 메모에 "변경 요청")

### 4.1 P3-I 엔진 코드
- **소유**: `core/**`(단 `core/data/assets/**` 제외) · `localization/{ko,en}/{coding,blocks,board}.json` · `tests/unit/{coding,board,stage,domain,application}/**` · `docs/phase-reports/PHASE3_NOTES_I.md`
- **일**: 목록 §2.2 W1 행 항목 전부 · R-α A1(한 단계 모드면 표현 완료 때 언제나 `user` 이유) · A2 엔진 몫(prepare가 디버거를 지운다 — IDLE 불변식) · A3 엔진 몫(C6-1) · A7(먼저 재현 시험) · A8 · A11 · A12(먼저 재현 시험) · **M1 = C6-5 + C6-4 필수**, VM-P3·VM-P4 권장(판별 유지가 조건) — 전·후 마이크로 벤치(`tests/performance/bench/vm_profile.gd` headless, load 기록)를 메모에 · C6-3 · R-β B13(EC-T13에 WAITING 중 한 단계 → mixed) · B14(SIM-T20 "이미 그 상태면 이벤트 없음") · B15(PV-T23 하한) · B16(ED-U1 깊이 100·다시하기 뒤 되돌리기) · B21(`coding.json` 조사 병기·압박형 문장 → 조사 없는 권유형, en 같이) · R-β ⑤(`collect_count` `{item}`) · Q6(N-B14).

### 4.2 P3-J 화면 코드
- **소유**: `presentation/**` · `assets/ui/**` · `core/data/assets/asset_keys.json` · `localization/{ko,en}/{puzzle,editor,ui}.json` · `tests/integration/{coding,ui,app,scene,localization,save}/**` · `tests/ui/**` · `tests/unit/presentation/**` · `docs/phase-reports/PHASE3_NOTES_J.md` · `docs/phase-reports/evidence/P3/s6_*`
- **일**: 목록 §2.2 W2 행 항목 전부 · R-α A2 화면 몫(IDLE에서 「살펴볼 것 n」도 지움 + 조립 시험: FAILED → 오류 블록 → 실행 → 발자국·실행 번호 빔) · A3 소비(C6-1·`cloud_params()`·StepInfo로 바꾸고 `get_world` 호출 0) · A4 · A5 · A6 · A9(시험 머리말) · A10 · **R-β B1~B11 · B17~B20 · B22 · B23**(B2 = C6-6, B4 = C6-2(⋯ 메뉴 → 확인 모달 → `EditOp.composite` 하나 → 되돌리기 1칸 + 시험), B7 = 박자 구슬·4상태 예고, B8 = §2 이번 범위 다섯) · B18 팝오버 · R-β ⑥ 소개 반짝임 · Q-H2(SCN-03 = "유령 0이 될 때까지, 상한") · **새 시연 그림 `evidence/P3/s6_*.png`**(장당 ≤ 300 KB — 꼬리표가 블록을 가리지 않음 · 실행 중 변수 띠 · 반복 "2/3"·분기 ✔/✘ · 박자 구슬 · 모두 지우기 확인 · Compact 실패 패널 · 키보드 초점이 제어 바에 있음 — 실제 창, 화면 잠김 확인, 못 그리면 "창 실행 대기").
- 단축키 시험(B9)은 다섯 키(F5~F8·F1) 모두 **진짜 키 이벤트**(`InputEventKey`)로(P3-V 교훈 — `InputEventAction`은 단축키를 거침).

### 4.3 P3-L 엔진 계약 정본
- **소유**: `docs/coding-system/**`(CE + `prototype/gen_catalog.py`) · `docs/architecture/{ARCHITECTURE,DATA_MODEL}.md` · `docs/module-system/MODULE_SYSTEM.md` · `docs/phase-reports/PHASE3_NOTES_L.md`
- **일**: 목록 §2.2 W4 행 항목 전부 · §3 C6-1~C6-7을 AR·CE·DM에 선언(AR §7.2·§7.4 CR-H1 이름들 포함 — 다른 작업자 메모가 쓰는 이름이 R1 API-USE를 통과하게) · R-α 정본 어긋남 ①②(WAITING + 한 단계 + 일시정지 = 이유 {r, user} — A1 고침과 같게)③(R-14 문구 = "ExecutionController만 쓴다")④(Q3 = 실행 스택)⑤⑦ · R-β ⑤ `{item}` · CR-A1(`duplicate_node`) · CR-A3(옛 블록 이름 — CE §8.3·§10.3 포함) · 판 올림 AR 0.9.9 · CE 0.4.5 · DM 0.7.5(변경 이력 "Queen D-065").

### 4.4 P3-N UX·게임·성능 정본
- **소유**: `docs/game-design/**`(UI_UX_SPEC · GAME_DESIGN · wireframes · worlds — `sim/world_texts.py` 포함) · `docs/quality/PERFORMANCE_PLAN.md` · `docs/release/perf/**` · `docs/phase-reports/PHASE3_NOTES_N.md`
- **일**: 목록 §2.2 W5 행 항목 전부 · §2 Q9+B8 범위를 UI_UX_SPEC §6.2~§6.4에 표시(이번 = P3, 옮긴 넷 = P6) · §5.6 변수 띠 = 실행 중 갱신(C6-6) · B18(§9.1·§4.4 팝오버 예외) · R-β ⑥(§4.7 ↔ §7.7) · Q5(SC-PUZZLE draw call = 3D 몫 + 2D UI 따로 한 행) · PERFORMANCE_PLAN §5.7 AP-PP-3 채택(C6-4) · D-059·D-060·D-062 정본(GAME_DESIGN §4.2.1) · R-β B24(PT-AB 보고서 미측정 행·편집만 p95 Δ 한 줄) · 판 올림 UI_UX 0.4.5 · PP 0.5.2 · GD(변경 이력 "Queen D-065").

### 4.5 P3-K 도구·시험 인프라 (6b — 따로 지시)
- 목록 §2.2 W3 행 · C6-7 규칙·견본 · CR-M5(C6 2,400 s — TEST_PLAN·`tools/ci/ci_pipeline.py`·`tools/ci/run_tests.sh` 한 커밋, W1 한도는 잠금 풀린 때 실측 뒤) · M1 전·후 측정(P3-M과 같은 벤치 명령, 조용한 때) · VM-P5(BENCH-07 방법)·PB-T07 · 다른 작업자 메모의 TEST_PLAN 변경 요청 · **R-β 변이 R03~R23 다시 돌려 잡힘 확인** · S-OBS. 시작 때 Queen이 덧붙임 지시를 준다.

## 5. 검증 · 보고 (공통)

- 커밋한 깨끗한 트리에서 headless `tools/ci/run_ci.sh --phase 3` — 기대: 실패 검사 = R3(창 모드 `not_executed`만), R1 `missing=0`, `failed=0`, G1 깨끗. `planned_tests.json`의 계획 ID 합계·P3 필수 수가 시작 때와 같다(R4). 정본만 고친 작업자(P3-L·N)는 CI 대신 아래 문서 R1과 `python3 docs/_shared/review/r2/run_all.py`.
- **문서 R1** `python3 docs/_shared/review/r1/run_all.py` = ALL PASS(로그 파일로 돌리고 `$?` — `| tail` 금지). 메모에 쓰는 새 API 이름은 §3 계약 이름만(P3-L이 AR에 선언). 그 밖 새 이름이 필요하면 "계약 변경 요청"으로 적되 `Class.method()` 꼴을 피한다. `W1`·`TP` 같은 글자 뒤에 §를 붙이지 않는다(R1이 문서 이름으로 읽는다).
- **판별력**: 고친 결함마다 그 결함을 다시 넣는 변이로 새 시험이 실패하는 것을 확인하고 메모 변이 표에 한 줄(코드는 되돌림).
- 창 모드: `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`로 잠김 확인. P3-J는 `--windowed`로 창 ID(UX-A03·A09·SCN-03·ES-T05·IT-LO-06 등)를 돌려 본다 — 못 그리면 "창 실행 대기"(꾸미지 않음).
- 메모 `docs/phase-reports/PHASE3_NOTES_<I|J|K|L|N>.md`를 항목마다 바로 갱신(진행 표 · 항목 ID별 처리 · 정본과 다르게 한 곳 · 실제로 돌린 명령과 결과 · 변이 표 · 변경 요청 · 결정 요청).
- 커밋: 한국어, 신원 `xgeekover <94261459+xgeekover@users.noreply.github.com>`, 끝 두 줄은 `PHASE1_WAVE1_BRIEF.md` §4 그대로. 새 파일·더한 줄에 개인 경로·컴퓨터 이름 없음. push 금지.
- 끝 보고(짧게): 브랜치·마지막 커밋 · 항목 처리 표(목록 # · R-α · R-β → 완료/변경 요청/대기) · run_id와 `required_tests.json` 값 · 문서 R1 결과 · 변이 결과 · 실제/대역 · 결정 요청.
