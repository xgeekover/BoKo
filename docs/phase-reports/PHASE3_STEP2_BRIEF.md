# Phase 3 단계 2 지시 (Queen → P3-A·B·C·D·E, 2026-12-07)

> 입력: `PHASE3_PLAN.md`(작업 분해 표의 자기 행 · 부록 A 자기 ID · 부록 C 계약 결정) · BRIEF D-055~D-057 · `PHASE3_NOTES_S.md`(척추가 실제로 만든 것과 스텁 목록 §9) ·
> 공통 규칙 `PHASE1_WAVE1_BRIEF.md` §2~§5(아래가 다르게 정한 곳만 덮어쓴다). 계약 = 단계 0 스텁 시그니처 + 정본(AR 0.9.6 · CE 0.4.1 · DM 0.7.4 · UI_UX 0.4.4 · TP 0.7.8 · PP 0.5.1).

## 1. 시작

- worktree가 `592229b`(단계 0·1 병합) 또는 그 뒤인지 `git log --oneline -1`로 확인. 아니면 `git merge --ff-only main`.
- `cd`로 worktree 밖에 나가지 않는다. push 하지 않는다.

## 2. 소유 (PHASE1_WAVE1_BRIEF §2를 이렇게 바꾼다)

- 고칠 수 있는 파일 = `PHASE3_PLAN.md` 작업 분해 표 **단계 2의 자기 행** 경로 + 그 안의 새 파일(`.uid` 함께 커밋). 단계 0 스텁 중 자기 행에 든 것은 정본대로 채운다.
- 그 밖(다른 작업자 행·`core/application/ports/**`·`core/domain/common/**`·`project.godot`·`tools/ci/**`·`docs/**` 정본·BRIEF·README·CHANGELOG)은 고치지 않는다. 필요하면 그 부분만 멈추고 메모에 **"계약/도구 변경 요청: 무엇·왜·제안"** — 나머지는 계속.
- 예외(이 단계만): **P3-A**는 CR-19·Q-7 때문에 `docs/coding-system/CODING_ENGINE.md` §1.3·§1.5와 `docs/coding-system/blocks.catalog.json`을 고친다(변경 이력 줄 "Queen D-057 CR-19"). **P3-D**는 PS-T08이 든 `tests/unit/tools/test_project_settings.gd`와 `assets/THIRD_PARTY.md`의 "자체 제작" 목록을 소유한다(Q-2). **P3-C**는 C-16 주석(`quality_presets.gd`).
- 다른 작업자 스텁·코드가 아직 비어 있어 자기 시험이 못 돌면: 꾸미지 말고 자기 파일 안의 `class_name` 없는 내부 대역으로 시험하거나, 그 ID를 "전제 없음 — 단계 3 교차 확인"으로 보고한다(부록 A가 보드 의존 25개를 이미 P3-G로 뺐다).

## 3. 시험·검증

- 계획 ID는 **부록 A의 자기 ID만** — 함수 바로 위 `## @test-id <ID>`, 함수 이름 = 계획 표 "이름" 열 그대로(`planned_tests.json`의 `name`). 남의 ID를 달지 않는다.
- **판별력**: 시험 파일마다 일부러 고장 낸 변이 2개 이상(예: 조건 뒤집기·경계 하나 밀기)으로 그 시험이 실패하는 것을 확인하고, 변이·실패 출력 한 줄을 메모에 적는다(코드는 되돌린다).
- 실행: 커밋한 깨끗한 트리에서 `tools/ci/run_ci.sh --phase 3` 한 번. **기대 = 판정 FAIL이고 실패 검사는 R1뿐**, `build/ci/<run_id>/required_tests.json`의 `missing_in_source`에 **자기 ID가 0개**, `not_executed`·`failed`도 0. 다른 검사(V·L1·T1·R2·R3·G1)는 모두 pass. 그 밖이 실패하면 원인을 고친다.
- 검사 출력을 `| tail`로 받아 종료 코드를 믿지 않는다 — 로그 파일로 돌리고 종료 코드를 본다(R1 `docs/_shared/review/r1/run_all.py`도 같다).
- C6 소요 시간(전 → 후)을 메모에 적는다(TEST_PLAN "실측 × 5" 규칙 — 개정은 단계 6).
- 새 문장 키는 ko·en 함께(C4 i18n). 정적 타입 경고 = 오류. 결정성: 시간·난수는 주입(FakeClock·고정 시드).

## 4. 기록·보고

- 메모 `docs/phase-reports/PHASE3_NOTES_<A|B|C|D|E>.md`를 단계마다 바로 갱신(사용량 한도로 끊길 수 있다): 진행 표 · 정본과 다르게 한 곳(N-xx) · 실제로 돌린 명령과 결과 · 변이 표 · 계약 변경 요청 · Queen 결정 요청.
- 커밋 메시지 한국어, 끝 두 줄은 `PHASE1_WAVE1_BRIEF.md` §4 그대로. 새 파일에 개인 경로·컴퓨터 이름 없음.
- 끝 보고(Queen에게, 짧게): 브랜치·마지막 커밋 · 자기 ID 상태(전부 소스에 있고 실행·통과 — run_id와 `required_tests.json`에서 옮긴 값) · 실제/스텁/대역 사용 표 · 변이 결과 · C6 전후 · 정본과 다르게 한 곳 · 계약 변경 요청.

## 5. 작업자별 덧붙임

- **P3-A**: CR-19(블록 이름 "될 때까지 반복"·"목표에 왔나?" — CE §1.3·`blocks.catalog.json`·`core/data/blocks/blocks.json`·ko `blocks.json`, 한 줄 설명 `desc` = 첫 문장·`help` = 전문 규칙을 CE §1.5에) · Q-7 함수 그림 이름 키 `core.func.preset_a~h`(ko·en `localization/*/blocks.json`). EditOp = CE §3.2 정본 모양(D-057 CR-1).
- **P3-B**: `mechanics.json`(DATA_MODEL §6.4)·MechanicRegistry(D-057 CR-17)·`BoardSimulation.from_stage` — `BoardFixtures.simulation`이 이것으로 실제가 된다. `composition_root.gd`는 이 단계에 B만 고친다(mechanics 등록).
- **P3-C**: 첫날 스파이크 — SubViewport `own_world_3d`의 조명·그림자·안개(UI_UX_SPEC §4.6 미실측)를 실제 창으로 확인해 메모에 적는다. 창 시험 전에 `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`로 화면 잠김을 확인(잠기면 창이 그려지지 않는다 — 그때는 headless로 할 수 있는 것부터). `BoardPresenter`(D-057 CR-8)·`BoardFrame` API(CR-9).
- **P3-D**: 착수 묶음 D 몫 전부(`PHASE3_PLAN.md` "P3 착수 묶음 배치") — Q-1 · Q-2(PS-T08 `addons/**`·`assets/**` + 자체 제작 목록, TP 0.7.7) · Q-M1 런처 구현 · N-M-02·03 · Q-AUTO-2 · Q-FX3-2(파이썬 시험 개수 하한 갱신 포함). UX-A는 화면을 UIManager 화면 표에서 열거(뒤 Phase 화면도 자동 포함), 창 크기 `UIManager.window_size_override`. 변형(ⓥ)은 파일 머리 주석 `P3 변형 — 원형은 P4·P6`.
- **P3-E**: 상태 기계는 CE §6.2 전이 표(EXPLORED 행·열 포함 — D-056 C-3·D-057 IX-R6) 그대로, 허용 안 된 전이는 무시 + 로그. 시간원은 `ClockPort` 하나(LIM-T). HeadlessRunner `_init(blocks, mechanics)`(C-7) — BoardSimulation이 아직 스텁이면 ScriptedWorld로 확인하고, 보드가 필요한 25개 ID는 P3-G 몫(부록 A).
