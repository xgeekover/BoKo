# Phase 7 메모 — P7-F 고침 (단계 6 — BUG-0100 · 0101 · 0099 · 0098 · 미리 그리기 방어 · BUG-0090 시험 · 발자국 대비 · Core 0.3.4) (작업자 메모, 정본 아님)

> 지시: Queen → P7-F(2026-12-21 — 브리프 `PHASE7_STEP6_BRIEF.md` 3.1절, D-155). 기준 커밋 `ac7d1001`(worktree HEAD = 그 커밋 — 확인함).
> 읽은 것: 브리프 1 · 2 · 3.1절 · `PHASE7_STEP1_BRIEF.md` 2절 · `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE6_STEP1_BRIEF.md` 2절 · BRIEF D-142 · D-149 · D-152 ~ D-155 ·
> `docs/quality/defects/BUG-0098 ~ 0101.md` · `PHASE7_NOTES_O2.md`(BUG-0089 · 0095) · R-β 탐침(main worktree `build/scratch/rb/test_rb_probe.gd` — 읽기만, 복사 안 함).
> 격리 홈 `BOKO_GODOT_HOME=build/scratch/f/ghome` · 시작 때 `--import` exit 0. 다른 작업자(P7-P · T2 · FP)가 동시에 돈다 — **시간 값은 같은 시각 A/B 밖에서는 "부하 중 · 참고"**.

## 1. 진행 표

| # | 할 일 | 상태 | 근거 |
|---|---|---|---|
| 1 | BUG-0100 움직임 줄이기 → 전환 덮개 · 셸 경로 회귀 시험 | 끝 | 2절 |
| 2 | BUG-0101 음성 목록 다시 묻기(BUG-0095 그대로) | 끝 | 3절 |
| 3 | `make_warmup()` 방어(계약 — 브리프 3.1-3) | 끝 | 4절 |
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

## 3. BUG-0101 — 게임 중 음성을 깔아도 읽어 주기 줄이 숨은 채

- **어느 때에 다시 묻나(N-F-01 — 브리프 문구와 다르게 한 곳)**: 브리프 · 결함 파일은 "설정 화면을 열 때(또는 앱이 포커스를 다시 얻을 때) 한 번 `forget_voices()`".
  **설정을 열 때마다 비우기는 하지 않았다**: ① BUG-0095 회귀 시험(소유 밖)이 "설정 「보기 편하게」를 열고 닫고 다시 열기 = 운영체제 질의 `["ko"]` 1번"을 단언한다 —
  열 때마다 비우면 2번(BUG-0095를 되돌림) ② 설정 화면(presentation)은 어댑터를 바로 부를 수 없다(L1 R-2 — P7-O2 실험) · 포트 `SpeechPort`에는 비우기가 없다
  (포트 계약 = 소유 밖 — 넣으려면 변경 요청). → **"앱 창이 포커스를 다시 얻을 때"**(운영체제 음성을 깔려면 앱을 떠나야 한다)로 하고, 비우는 것은 **"음성 없음"으로
  기억한 언어만**(음성이 있던 목록은 그대로 — 돌아올 때마다 느린 질의 0, BUG-0095).
- **고침**: 어댑터 `watch_focus(window)` · `unwatch_focus()` · `forget_missing_voices()` · 조립(`composition_root.gd` — 소유 "필요할 때만")이 `watch_settings` 다음에
  `watch_focus(SceneTree root)`. 설정 화면은 앱 창 `focus_entered`를 `CONNECT_DEFERRED`로 받아 「보기 편하게」를 보고 있으면 줄을 다시 판정(어댑터가 먼저 잊은 뒤 —
  탭을 다시 열지 않아도 줄이 나타남). 여는 틀에 묻지 않음(BUG-0089) 그대로.
- **알려진 한계(적음 — 고치지 않음)**: 게임 중 음성을 **지운** 경우 그 언어 기억(음성 있음)은 남는다 — BUG-0095 때와 같음(언어를 바꾸거나 다시 시작하면 다시 묻는다).
  말하기가 지운 음성 id로 가면 운영체제가 무시한다(추정 — 확인 안 함).
- **시험** `tests/integration/ui/test_p7_f_voice_recheck.gd`(새 파일 · `.uid` — headless C6): `test_read_aloud_row_comes_back_after_a_voice_is_installed`(`## @test-id BUG-0101`)
  ①~⑥(결함 파일 회귀 칸) · 짝 `test_composition_root_wires_the_adapter_to_the_app_window`. 대역 = 운영체제 질의 `_voices`만 바꾼 하위 클래스(BUG-0095 시험과 같은 방식) ·
  앱 창 포커스는 headless에 운영체제 사건이 없어 root 창 `focus_entered`를 시험이 낸다(엔진이 창을 다시 앞으로 가져올 때 내는 신호). **고치기 전** = FAILED
  (② "row stayed hidden … BUG-0101" · 질의 `["ko"]` · ⑥ en 숨김 · 짝 `watch_focus` 없음) → **고친 뒤** PASSED.
- 관련 14 suite(새 시험 · BUG-0095 · 어댑터 단위 · 포트 계약 · 소리 P6 · 설정 P4 · 설정 화면 · 읽어 주기 · 접근성 · ED 1b · ED 표현 · I0 조립 · BUG-0089/0093 · BUG-0091)
  **75 testcase 실패 0** · L1 `LAYER_CHECK RESULT: PASS violations=0 files=858`.

## 4. `make_warmup()` 계약 방어 (R-β 5 — 브리프 3.1-3)

- **계약(구현 = 브리프 문구 그대로 — T2가 ARCHITECTURE · ADR-0024에 같은 꼴로 씀)**: 화면은 **새로 만든 · 부모 없는 노드**(또는 null)를 준다 → 소유가 SceneManager로
  (덮개 아래 붙였다가 해제). 위반이면 **경고(화면 스크립트 · 원인마다 한 번, `code = warmup_contract`) + 건너뜀 · 해제하지 않음**. 원인 = `has_parent` · `in_tree` ·
  `reused`(이미 넘겨받은 노드 id — 최근 32개) · `freed`(해제된 객체 — 화면이 첫 미리 그리기를 쥐고 다시 준 "같은 노드 재사용"은 실제로 이 꼴) · `not_a_node`.
  셰이더 키는 **붙인 뒤 엔진이 한 틀이라도 그렸을 때**(`Engine.get_frames_drawn()`이 늘었나) 뗄 때 "데워짐"으로 적는다 — 안 그려졌으면(최소화 창) 적지 않아
  다음 들어갈 때 다시 그린다.
- **정본과 다르게 · 더한 것(N-F-02 — T2 · Queen 확인 요청 Q-F-1)**: ⓐ **headless 예외** — headless는 그리기가 아예 없어 그린 틀 수가 늘 0이다(탐침 9절).
  "그려진 뒤에만"을 그대로 두면 headless에서는 매번 다시 붙여 BUG-0097 시험 ④("두 번째 들어가기 = 미리 그리기 없음" — 소유 밖)가 깨진다. 그래서 **그린 틀이
  하나도 없는 실행(= 0)은 붙였다 뗀 것을 그린 것으로 본다**(다시 해도 셰이더 컴파일이 없어 얻는 것이 없음). `DisplayServer.get_name()`으로 headless를 묻는 길은
  L1 `forbidden_outside`(`DisplayServer.`는 `core/infrastructure/platform/` 밖 금지)라 쓰지 않았다. 창 제품 실행은 메인 메뉴를 그린 뒤라 0일 수 없다.
  ⓑ **시험 보조** `SceneManager.frames_drawn_source: Callable`(비면 `Engine.get_frames_drawn`) — headless 시험이 최소화 창 · 그려진 틀을 흉내 낸다(`transition_time_scale`과
  같은 시험 손잡이). ⓒ 진단 기록 `get_warmup_log()` 칸: `drawn`(옛 뜻 = 붙였나)을 `attached`로 옮기고 `drawn` = 실제로 그려져 키를 적었나 · `skipped` = 위반 원인
  (읽는 곳 없음 — 확인함).
- **시험** `tests/integration/scene/test_p7_f_warmup_contract.gd`(새 · headless C6 · 태그 없음 — 계획 ID · 결함 ID 없음) + 시험 도우미 `warmup_probe.gd` · `warmup_probe.tscn`
  (콘텐츠 씬 — `make_warmup`이 정적 mode대로 줌, 셸 시험 씬 길 T13):

| 함수 | 고치기 전(SceneManager = `d1b0cade`) | 고친 뒤 |
|---|---|---|
| `test_warmup_keys_count_as_warmed_only_after_a_drawn_frame` — 최소화(그린 틀 그대로) → 다시 들어가면 재시도 · 그려짐 → 데워짐 → 셋째 = 안 붙임 | **FAILED** — "no frame was drawn … but the keys were marked warmed" · "not tried again" | PASSED |
| `test_a_warmup_with_a_parent_is_skipped_not_freed` — 화면 자기 자식 → 경고 1번 · 건너뜀 · 그 노드 제자리 · 전환 끝 · 입력 풀림 | **FAILED** — 화면 자식을 붙였다가 해제(`Trying to cast a freed object`) | PASSED |
| `test_a_reused_or_non_node_warmup_is_skipped` — 쥐어 둔 첫 노드를 다시 줌(해제됨) · 자원을 줌 | **FAILED** — `_start_warmups`에서 `Trying to cast a freed object`(스크립트 오류) | PASSED |
| `test_the_same_live_node_given_twice_is_refused` — 살아 있는 같은 노드 두 번(전환 길로는 생기지 않음 — 안 함수 `_take_warmup` 직접) | (함수 없음) | PASSED |

- 관련 suite(고친 뒤 · 부하 중): `tests/integration/scene` 전부(BUG-0097 ④ 포함) · BUG-0089 미리 그리기(`test_p7_o2_settings_status`) · `test_menu_p4` · `tests/unit/presentation/menus`
  = **35 testcase 실패 0** · L1 PASS violations=0 files=861.

## 9. 실행한 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import`(시작 · 새 시험 `.uid`) | exit 0 |
| 짧은 탐침(`build/scratch/f/probe/draw_probe.gd` — headless에서 그리기가 도는가) | `DS=headless can_draw=false` · 10틀 뒤 `frames_drawn=0` · `frame_post_draw` 0번 → 4절(미리 그리기 "그려졌나" 판정) |
| `run_tests.sh --add …/test_p7_f_cover_reduce_motion.gd`(제품 두 파일을 `ac7d1001`로 되돌린 채) | 3 testcase · 13 failures · exit 100(2절 표) |
| 같은 것(고친 뒤) | 3 testcase · 실패 0 · exit 0 |
| `run_tests.sh --add res://tests/integration/scene --add …/test_menu_p4.gd --add …/test_p7_o2_settings_status.gd`(고친 뒤) | 9 suite · 27 testcase · 0 errors · 0 failures · exit 0 |
| `run_tests.sh --add …/test_p7_f_voice_recheck.gd`(제품 세 파일을 `ac7d1001`로 되돌린 채 / 고친 뒤) | FAILED(3절) / 2 testcase 실패 0 |
| 관련 14 suite(3절) · `tools/ci/check_layers.sh` | 75 testcase 실패 0 · L1 PASS violations=0 |
| 짧은 탐침(`build/scratch/f/probe/variant_probe.gd`) — `make_warmup`이 null · 해제된 노드를 줄 때 | null = typeof 0 · 해제된 노드 = typeof 24(OBJECT) · 둘 다 `== null` 참 · `is_instance_valid` 거짓 → typeof로 가름 |
| `run_tests.sh --add …/test_p7_f_warmup_contract.gd`(SceneManager를 `d1b0cade`로 되돌린 채 / 고친 뒤) | 4 testcase · 3 errors · 14 failures / 실패 0(4절) |
| `run_tests.sh --add res://tests/integration/scene --add …/test_p7_o2_settings_status.gd --add …/test_menu_p4.gd --add res://tests/unit/presentation/menus` | 35 testcase 실패 0 · L1 PASS |
