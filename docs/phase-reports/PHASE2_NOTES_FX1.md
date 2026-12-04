# Phase 2 수정 라운드 메모 — FX2-1 탐험·카메라·화면 (작업자 메모, 정본 아님)

> 지시: `PHASE2_FIX_ROUND_BRIEF.md`(§1 E-1~E-5 · §2 소유 파일·끝 조건·보고) + `PHASE1_WAVE1_BRIEF.md` §2~§5 + `PHASE1_FIX_ROUND_BRIEF.md` §1(실패 먼저 · 정본 안 고침).
> 입력 `review/P2_REVIEW_A.md`(A-01~A-06) · `PHASE2_PLAN.md` "단계 1 진행 기록"(V-1·V-2·N-D16) · `PHASE2_NOTES_D.md`(N-D10·N-D16).
> 정본(GAME_DESIGN·UI_UX_SPEC·ARCHITECTURE·TEST_PLAN·PERFORMANCE_PLAN·ADR)은 고치지 않았다 — 바꿀 문장은 맨 아래 "정본 변경 요청".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `3c7f7fe`(지시 커밋) — 빨리 감기 불필요 |
| 0. 기준선 CI | 완료 | `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261204T212400Z-3c7f7fe-2juz`, C6 533 testcase) |
| 1. A-01 · A-03 카메라 | 고침 | 실패 4/4 확인 → `CameraController` 고침 → 14/14 통과(새 4 + 기존 10) |

## 지적별 표

| 지적 | 회귀 테스트(파일:함수) | 고치기 전 실패 출력 | 고친 뒤 | 고친 파일 |
|---|---|---|---|---|
| A-01 | `tests/unit/presentation/camera/test_camera_walls_in_hub.gd`: `test_standing_behind_the_house_keeps_the_camera_out_of_the_wall`(MAN-P2-03 #4 집 뒤 0.3·0.6·1.0 m) · `test_walking_round_the_house_walls_keeps_the_camera_out_of_the_house`(벽 0.15 m 따라 걷기·달리기) · `test_orbiting_with_back_to_a_wall_keeps_the_camera_out_of_it`(문·전망대 벽에 등 대고 R 4 s → Q 4 s, 실제 Q/R 키 이벤트). 판정 = 매 물리 프레임 카메라 점이 LAYER_WORLD 모양 안이 아니고 반지름 0.15 m 구(near 평면 여유)가 아무 모양과도 겹치지 않음 | `camera in or touching collision terrain in 80 frames, first: ["behind_house_gap_0.3 cam=(9.0, 1.473576, -5.780848) inside=true arm=1.00 …"]` · `… in 409 frames, first: ["round_house_run_false cam=(11.58655, 1.473576, -0.859733) inside=false arm=1.00 …"]` · `… in 584 frames, first: ["door_snap cam=(6.499152, 1.473576, -3.5) inside=true arm=1.00 player=(5.68, 0.0, -3.5)"]`(실행 `4 test cases \| 0 errors \| 5 failures`) | 통과(`4 test cases \| 0 errors \| 0 failures`, 기존 `test_camera_follow.gd` 10/10) | `presentation/camera/camera_controller.gd` · `camera_tuning.gd` |
| A-03 | 같은 파일 `test_jumping_with_a_pulled_in_camera_keeps_the_head_on_screen`(문·집 뒤·전망대 벽·좁은 틈에서 점프 2회씩 — 실제 Space 키, 드라이버 화면 이탈 감시 + 매 프레임 머리 점 확인) | `head off screen in 118 frames, first: ["jump_(5.68, 0.0, -3.5)_0 @(5.68, 0.23209, -3.5)", …]` + `camera in or touching collision terrain in 202 frames` | 통과 | 같은 파일 |

## 정본과 다르게 한 곳 · 해석 (N-FX1-xx)

- **N-FX1-01 (A-01 — E-1 "당김"을 고른 방식)** — 카메라를 벽 안에 두던 원인은 `_cast_arm`의 `clampf(safe − 0.08, MIN_DISTANCE, length)`(막힌 길이를 1.0 m로 **올려** 잡음). 고친 규칙: ① 막힌 길이는 올려 잡지 않는다(0 아래로만 자름) — 0.25 m 구가 지나간 자리라 카메라 둘레 0.25 m는 늘 비어 있다(near 0.1 m 평면 모서리 약 0.12 m) ② 쓸기 시작점 = 대상 가슴(몸 캡슐 안)에서 뒤처진 바라보는 점까지 구를 쓸어 닿는 곳(달리며 모서리를 돌 때 감쇠로 뒤처진 바라보는 점이 벽 모서리 안쪽을 가로지르던 경우 — 그대로 두면 쓸기가 벽 안에서 시작한다) ③ 기본 높이각(35°) 팔이 `MIN_DISTANCE`(1.0 m)보다 짧으면(벽에 등을 댐) 높이각을 40°~89°(5° 간격)에서 1.0 m를 확보하는 첫 값으로 올려 **벽 위로 넘겨** 내려다본다 — 지금 높이각 팔이 1.0 m보다 짧을 때는 바로(중간 높이각에서 카메라가 몸에 붙지 않게), 아니면 감쇠(올림 8/s · 내림 2.5/s), 내릴 때는 기본 팔이 1.5 m 확보될 때만(깜빡임 없음)·내리는 높이각이 다시 막히면 멈춤. 89° = 머리 바로 위(천장이 없으면 늘 열림, 위 방향 = 대상 앞쪽). "반투명 처리"는 고르지 않았다 — 카메라 자리가 벽 **안**이면(집 상자 두께 5 m) 벽을 투명하게 해도 카메라가 충돌 지형 안이라 E-1 위반.
- **N-FX1-02 (A-03 — 머리 점 화면 안 지키기)** — 바라보는 점(감쇠 피벗)을 정한 뒤 머리 점(발 + 1.2 m — 화면 이탈 감시와 같은 점)이 수직 시야 ±(30° − 4°) 밖이면 그만큼 카메라를 위·아래로 **기울인다**(자리는 그대로 — 벽 밖 보장 유지). 떨어지는 동안(hold)은 하지 않는다. 수직 감쇠율(5/s)은 그대로(점프 때 화면이 출렁이지 않게 — 원래 의도).

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 3c7f7fe) | run `20261204T212400Z-3c7f7fe-2juz` · `CI_VERDICT RESULT: PASS failed_checks=0` · 533 testcase |
| `tools/ci/run_tests.sh --add res://tests/unit/presentation/camera/test_camera_walls_in_hub.gd`(고치기 전) | `4 test cases \| 0 errors \| 5 failures` |
| `tools/ci/run_tests.sh --add res://tests/unit/presentation/camera`(고친 뒤) | `14 test cases \| 0 errors \| 0 failures` |
