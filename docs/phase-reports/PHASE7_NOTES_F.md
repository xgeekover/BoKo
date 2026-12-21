# Phase 7 메모 — P7-F 고침 (단계 6 — BUG-0100 · 0101 · 0099 · 0098 · 미리 그리기 방어 · BUG-0090 시험 · 발자국 대비 · Core 0.3.4) (작업자 메모, 정본 아님)

> 지시: Queen → P7-F(2026-12-21 — 브리프 `PHASE7_STEP6_BRIEF.md` 3.1절, D-155). 기준 커밋 `ac7d1001`(worktree HEAD = 그 커밋 — 확인함).
> 읽은 것: 브리프 1 · 2 · 3.1절 · `PHASE7_STEP1_BRIEF.md` 2절 · `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE6_STEP1_BRIEF.md` 2절 · BRIEF D-142 · D-149 · D-152 ~ D-155 ·
> `docs/quality/defects/BUG-0098 ~ 0101.md` · `PHASE7_NOTES_O2.md`(BUG-0089 · 0095) · R-β 탐침(main worktree `build/scratch/rb/test_rb_probe.gd` — 읽기만, 복사 안 함).
> 격리 홈 `BOKO_GODOT_HOME=build/scratch/f/ghome` · 시작 때 `--import` exit 0. 다른 작업자(P7-P · T2 · FP)가 동시에 돈다 — **시간 값은 같은 시각 A/B 밖에서는 "부하 중 · 참고"**.

## 1. 진행 표

| # | 할 일 | 상태 | 근거 |
|---|---|---|---|
| 1 | BUG-0100 움직임 줄이기 → 전환 덮개 · 셸 경로 회귀 시험 | 끝 | 2절 |
| 2 | BUG-0101 음성 목록 다시 묻기(BUG-0095 그대로) | 진행 전 | — |
| 3 | `make_warmup()` 방어(계약 — 브리프 3.1-3) | 진행 전 | — |
| 4 | BUG-0099 허브 위 배움 노트 열기 첫 틀 | 진행 전 | — |
| 5 | BUG-0098 설정 열기 첫 틀 | 진행 전 | — |
| 6 | BUG-0090 시험 보강 | 진행 전 | — |
| 7 | (선택) N-I1-01 | 진행 전 | — |
| 8 | 발자국 번호 대비 — Queen이 전하는 사용자 결정 뒤 | 결정 대기 | — |
| 9 | Core 0.3.4 PATCH(마지막) | 진행 전 | — |

## 2. BUG-0100 — 움직임 줄이기가 전환 덮개에 닿지 않음

- **원인(확인)**: `SceneManager.request()`가 `set_transition(route.transition)`만 불러 덮개의 `_reduce_motion`이 늘 false. 덤으로 본 것: 덮개 `_draw`가 그때그때
  `get_transition()`을 물어, 덮는 **도중** 모양이 페이드로 바뀌면 남은 덮기 동안 아무것도 그리지 않았다(하늘색 판은 덮기를 시작할 때만 켬). 설정이 전환 중에
  바뀌는 길을 새로 여는 고침이라 함께 막았다.
- **고침**: `scene_manager.gd` — `request()`가 `set_transition(kind, reduce_motion)`(설정을 아직 읽지 않았으면 false — 카메라 · 보드와 같은 읽기) · 설정 버스
  `settings_changed(&"accessibility")` 구독(메서드 Callable) → 전환 중이면 덮개에 다시 알림(걷기부터 새 모양). `loading_overlay.gd` — 덮기 · 걷기 시작 때 모양을
  `_anim_style`로 정해 그것으로 그림 · 진단 `get_drawn_style()`(하늘색 판이면 fade). 걷기 규칙(모양으로 덮였으면 모양 · 페이드로 덮였으면 페이드 · 움직임 줄이기면
  페이드)은 그대로.
- **시험** `tests/integration/scene/test_p7_f_cover_reduce_motion.gd`(새 파일 · `.uid` 함께 — headless C6, 셸 경로 · 실제 W1 모듈 · 덮개 제품 길이):

| 함수 | 태그 | 고치기 전(`ac7d1001` 코드 + 이 시험) | 고친 뒤 |
|---|---|---|---|
| `test_reduce_motion_turns_every_scene_cover_into_a_fade` | `## @test-id BUG-0100` | **FAILED** — main->map · map->hub "drew [cloud_wipe]" · hub->puzzle "drew [tile_flip]" · 모두 "progress (1.0)" | PASSED |
| `test_reduce_motion_changed_while_covered_applies_from_the_uncover` | 없음(짝) | **FAILED** — ① 덮인 채 켬이 덮개에 안 닿음(걷기 2,850틀이 구름) · ② 켬으로 시작해도 구름 | PASSED |
| `test_a_cover_in_progress_keeps_drawing_its_style` | 없음(짝 — 덮개 단위) | **FAILED** — 덮는 도중 켬 → 구름 그리기 0번(덮개가 안 보임) | PASSED |

  - 판정은 **그린 모양**(틀마다 첫머리 — `get_drawn_style` · 모양 진행 · 불투명도)이다. 고치기 전 덮개에도 같은 판정이 돌도록 시험은 `get_drawn_style`이 없으면
    "하늘색 판이 보이면 fade, 아니면 get_transition"(고치기 전 그리기 규칙)으로 읽는다. 대조(움직임 줄이기 끔 = 구름 닦기)를 같은 시험 안에 둬 판별력을 확인.
  - 관련 suite(고친 뒤 · 부하 중): `tests/integration/scene` 전부(BUG-0097 틀 차례 · 장면 누수 · LK-T11 긴 순환 · ShaderKeeper) + `test_menu_p4`(덮개 모양) +
    `test_p7_o2_settings_status`(BUG-0089 미리 그리기) = **9 suite · 27 testcase 실패 0**.

## 9. 실행한 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import`(시작 · 새 시험 `.uid`) | exit 0 |
| 짧은 탐침(`build/scratch/f/probe/draw_probe.gd` — headless에서 그리기가 도는가) | `DS=headless can_draw=false` · 10틀 뒤 `frames_drawn=0` · `frame_post_draw` 0번 → 4절(미리 그리기 "그려졌나" 판정) |
| `run_tests.sh --add …/test_p7_f_cover_reduce_motion.gd`(제품 두 파일을 `ac7d1001`로 되돌린 채) | 3 testcase · 13 failures · exit 100(2절 표) |
| 같은 것(고친 뒤) | 3 testcase · 실패 0 · exit 0 |
| `run_tests.sh --add res://tests/integration/scene --add …/test_menu_p4.gd --add …/test_p7_o2_settings_status.gd`(고친 뒤) | 9 suite · 27 testcase · 0 errors · 0 failures · exit 0 |
