# Phase 4 메모 — P4-C W1 Adventure Island 콘텐츠 (단계 2b) (작업자 메모, 정본 아님)

> 지시: Queen → P4-C(2026-12-08, `PHASE4_STEP2_BRIEF.md` §1·§2·§3·§4.1). 읽은 것: STEP2 BRIEF 전부 · `PHASE4_PLAN.md`(부록 A·B-2·C) ·
> `docs/_shared/BRIEF.md` D-071~D-075 · `PHASE4_SURVEY_STRUCTURE.md` B절 · `PHASE4_SURVEY_W1_EXTRACT.md` · 정본 `docs/game-design/worlds/adventure_island.md` ·
> DATA_MODEL §3·§7~§9 · MODULE_SYSTEM §2·§3 · UI_UX_SPEC UX-R13 · TEST_PLAN §3.15(CT-T).
> 기준 커밋 `f19263e`(`git merge-base --is-ancestor f19263e HEAD` 참). 계획 ID 8개 = CT-T01~T08.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `f19263e`, 작업 트리 깨끗 |
| 1. 첫날 — 기준 해답 30개 제품 엔진 재대조 | 완료 — **30/30 일치** | §2. 어긋남 0 → Queen에게 올릴 불일치 없음 |

## 2. 첫날 — 기준 해답 30개 제품 HeadlessRunner 재대조 (2026-12-08)

- **입력**: 정본 `adventure_island.md` §4의 스테이지 JSON 초안 12개(`<details>` 블록)를 **그대로** 꺼냄(고치기 전 — s12 goal 타일 전). 기준선 = Phase 0 Python 시뮬레이터 `docs/game-design/worlds/sim/out/verify.json` `rows` 30개.
- **경로(제품 코드 그대로)**: `ExecutionLimits.merge(core_defaults, stage.execution_limits)` → `HeadlessRunner.run(stage, program, limits)`(ProgramValidator·ExecutionController·BoardSimulation·InstantPresenter·VirtualClock) → `StageEvaluator.evaluate(stage, report, null)`. 레지스트리 = `core/data/blocks/blocks.json`·`core/data/mechanics/mechanics.json`. 대역·Mock 없음. 별은 대조하지 않음(StarRater = P4-A — blocks·commands가 같으므로 별 공식 입력도 같다).
- **도구(새, 소유 `tools/development/content/`)**: `run_reference_solutions.gd`(SceneTree 자립 실행 — 해답마다 `REFSOL <json>` + `REFSOL_SUMMARY`) · `compare_baseline.py`(기준선과 대조한 마크다운 표 + `BASELINE_COMPARE` 줄, 다르면 종료 1).
- **명령과 결과**:
  - `godot --headless --path . --import` → 0
  - `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --stages <정본에서 꺼낸 폴더> --out build/scratch/C/refsol_md.json` → `REFSOL_SUMMARY stages=12 solutions=30 errors=0`, 종료 0
  - `python3 -I tools/development/content/compare_baseline.py build/scratch/C/refsol_md.json` → `BASELINE_COMPARE rows=30 match=30 mismatch=0 missing=0`, 종료 0
- **판정**: 성공 여부 · 실패 코드 · blocks_used · commands_executed **30개 모두 일치**. 참고 칸(끝 칸 · 경고 수)도 30개 모두 같음. 엔진 경고 = s06 `fail_walk_into_hill`·s11 `fail_walk_hill`의 `blocked` 1개씩(기준선 `warnings 1`과 같음). → 엔진 결함·콘텐츠 결함 가름이 필요한 행 없음.

| 스테이지 | 해답 | 기준선 (성공·실패 코드·블록·명령) | 제품 엔진 (성공·실패 코드·블록·명령) | 경고(엔진) | 일치 | 참고: 끝 칸·경고 수 |
|---|---|---|---|---|---|---|
| s01 | `par` | 성공 · — · 2 · 2 | 성공 · — · 2 · 2 | 0 | ✅ | 같음 [1, 0]/[1, 0] · 0/0 |
| s01 | `extra_block` | 성공 · — · 3 · 2 | 성공 · — · 3 · 2 | 0 | ✅ | 같음 [1, 0]/[1, 0] · 0/0 |
| s01 | `fail_short` | 실패 · goals_not_met · 1 · 1 | 실패 · goals_not_met · 1 · 1 | 0 | ✅ | 같음 [1, 1]/[1, 1] · 0/0 |
| s02 | `par` | 성공 · — · 5 · 5 | 성공 · — · 5 · 5 | 0 | ✅ | 같음 [2, 0]/[2, 0] · 0/0 |
| s02 | `fail_wrong_turn` | 실패 · fell_void · 4 · 4 | 실패 · fell_void · 4 · 4 | 0 | ✅ | 같음 [0, 0]/[0, 0] · 0/0 |
| s03 | `par` | 성공 · — · 6 · 6 | 성공 · — · 6 · 6 | 0 | ✅ | 같음 [1, 0]/[1, 0] · 0/0 |
| s03 | `fail_forgot_pickup` | 실패 · goals_not_met · 5 · 5 | 실패 · goals_not_met · 5 · 5 | 0 | ✅ | 같음 [1, 0]/[1, 0] · 0/0 |
| s04 | `par` | 성공 · — · 3 · 10 | 성공 · — · 3 · 10 | 0 | ✅ | 같음 [5, 0]/[5, 0] · 0/0 |
| s04 | `one_by_one` | 성공 · — · 10 · 10 | 성공 · — · 10 · 10 | 0 | ✅ | 같음 [5, 0]/[5, 0] · 0/0 |
| s04 | `fail_too_far` | 실패 · fell_void · 1 · 5 | 실패 · fell_void · 1 · 5 | 0 | ✅ | 같음 [0, 0]/[0, 0] · 0/0 |
| s05 | `par` | 성공 · — · 7 · 12 | 성공 · — · 7 · 12 | 0 | ✅ | 같음 [5, 2]/[5, 2] · 0/0 |
| s05 | `turn_around` | 성공 · — · 9 · 14 | 성공 · — · 9 · 14 | 0 | ✅ | 같음 [5, 2]/[5, 2] · 0/0 |
| s06 | `par` | 성공 · — · 7 · 7 | 성공 · — · 7 · 7 | 0 | ✅ | 같음 [6, 1]/[6, 1] · 0/0 |
| s06 | `fail_walk_into_hill` | 실패 · goals_not_met · 1 · 2 | 실패 · goals_not_met · 1 · 2 | blocked | ✅ | 같음 [1, 1]/[1, 1] · 1/1 |
| s07 | `par` | 성공 · — · 7 · 11 | 성공 · — · 7 · 11 | 0 | ✅ | 같음 [6, 1]/[6, 1] · 0/0 |
| s07 | `fail_no_switch` | 실패 · fell_void · 1 · 3 | 실패 · fell_void · 1 · 3 | 0 | ✅ | 같음 [2, 1]/[2, 1] · 0/0 |
| s07 | `turn_around` | 성공 · — · 9 · 13 | 성공 · — · 9 · 13 | 0 | ✅ | 같음 [6, 1]/[6, 1] · 0/0 |
| s08 | `par` | 성공 · — · 7 · 14 | 성공 · — · 7 · 14 | 0 | ✅ | 같음 [6, 0]/[6, 0] · 0/0 |
| s08 | `fail_pond` | 실패 · fell_water · 1 · 4 | 실패 · fell_water · 1 · 4 | 0 | ✅ | 같음 [0, 2]/[0, 2] · 0/0 |
| s08 | `long_way` | 성공 · — · 7 · 14 | 성공 · — · 7 · 14 | 0 | ✅ | 같음 [6, 0]/[6, 0] · 0/0 |
| s09 | `par` | 성공 · — · 6 · 8 | 성공 · — · 6 · 8 | 0 | ✅ | 같음 [2, 1]/[2, 1] · 0/0 |
| s09 | `fail_empty_hands` | 실패 · goals_not_met · 5 · 7 | 실패 · goals_not_met · 5 · 7 | 0 | ✅ | 같음 [2, 1]/[2, 1] · 0/0 |
| s10 | `par` | 성공 · — · 4 · 8 | 성공 · — · 4 · 8 | 0 | ✅ | 같음 [6, 1]/[6, 1] · 0/0 |
| s10 | `fail_rush` | 실패 · fell_void · 1 · 2 | 실패 · fell_void · 1 · 2 | 0 | ✅ | 같음 [1, 1]/[1, 1] · 0/0 |
| s10 | `fail_second_cloud` | 실패 · fell_void · 2 · 6 | 실패 · fell_void · 2 · 6 | 0 | ✅ | 같음 [4, 1]/[4, 1] · 0/0 |
| s11 | `par` | 성공 · — · 12 · 14 | 성공 · — · 12 · 14 | 0 | ✅ | 같음 [4, 1]/[4, 1] · 0/0 |
| s11 | `fail_no_switch` | 실패 · fell_void · 11 · 11 | 실패 · fell_void · 11 · 11 | 0 | ✅ | 같음 [4, 3]/[4, 3] · 0/0 |
| s11 | `fail_walk_hill` | 실패 · goals_not_met · 4 · 5 | 실패 · goals_not_met · 4 · 5 | blocked | ✅ | 같음 [0, 3]/[0, 3] · 1/1 |
| s12 | `par` | 성공 · — · 13 · 23 | 성공 · — · 13 · 23 | 0 | ✅ | 같음 [5, 0]/[5, 0] · 0/0 |
| s12 | `turn_around` | 성공 · — · 15 · 25 | 성공 · — · 15 · 25 | 0 | ✅ | 같음 [5, 0]/[5, 0] · 0/0 |
