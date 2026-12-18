# Phase 6 메모 — P6-F1 단계 6 화면 · 접근성 수정 (Core 0.3.1 PATCH 몫 — 작업자 메모, 정본 아님)

> 지시: Queen → P6-F1(2026-12-14). 지시문 = `PHASE6_STEP6_BRIEF.md` 1절 · 2절(1~8) · 6절(공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2·3절, "P4" → "P6").
> **지시문 바꿈(Queen 지시)**: `docs/quality/defects/**`는 고치지 않는다(ID2가 BUG-0075~0087을 같은 때 만듦) — 결함 상태 · 회귀 시험은 이 메모 2절 표에만 적고 I1이 결함 파일 · INDEX에 옮긴다.
> 기준 커밋 `bc279ea`(`git merge-base --is-ancestor bc279ea HEAD` 참). 임시 파일 = `build/scratch/p6f1/`(git 무시 — 시험 실행 보고 · 변이 스크립트).
> 근거: `PHASE6_REVIEW.md` RB-01~06 · `docs/quality/defects/BUG-0071.md`~`BUG-0074.md`(읽기만) · `PHASE6_NOTES_D.md` 7절(CD-P6-10~12 · `test_uxh_check.gd` 알려진 결함 줄) ·
> `PHASE6_NOTES_T.md` D-T3-2 · BRIEF D-118 · D-119 · ADR-0026(입력 표).
> 창 모드: 작업 내내 `CGSSessionScreenIsLocked = Yes`(화면 잠김) → 창 몫은 **창 확인 대기**(6절 명령).

## 1. 반영표 (브리프 2절 번호)

| # | 일 | 상태 | 고친 곳 | 커밋 |
|---|---|---|---|---|
| 1 | BUG-0075(RB-01) 모달을 닫으면 초점이 사라짐 | 끝 | `UIManager.open_modal`이 아래 화면 초점 주인을 적고(모달 안 초점이면 적지 않음) `_remove_from`이 가장 아래 닫힌 모달의 것을 `_reveal` 뒤 돌려줌(초점 주인이 없고 · 트리 안 · 보임 · 초점 받음일 때만 — CD-P6-02 push/pop `_restore_focus`와 같은 `_give_focus_back`) | `83b1f02` |
| 2 | BUG-0076(RB-02·03) 쉬어 가기가 스택 밖 겹창을 기다리지 않음 | 끝 | `UIManager의 `is_overlay_open`` = 스택에 모달 **또는** 보이는 스택 화면의 선택 계약 `has_blocking_overlay()`가 참. 화면이 알림: 편집기(새 블록 카드 · 코치 말풍선) · 탐험 HUD(허브 대화 · 컷신 — 셸에선 모달이지만 방어) · 보코 상태(구매 확인). `BreakReminderClock._modal_open` = 그것 | `83b1f02` |
| 3 | BUG-0077(RB-04) 넘기는 글 영역 포커스 링 | 끝 | 테마 `ScrollContainer/focus`(안쪽 링 — 바깥은 부모가 자름) · 배움 노트 `PageScroll` · 실패 패널 몸통 `draw_focus_border` · `uxh_check.focus_ring`이 초점 받는 넘김 영역도 셈(`scroll` 수) + "엔진이 실제로 그리는가"(`ring_not_drawn`). UX-A01 누를 것 셈(D-066 D3)은 그대로 | `0fd0e83` |
| 4 | BUG-0078(RB-05) 대화 Enter 끝 SCRIPT ERROR | 끝 | `DialogueBox._unhandled_key_input`이 `advance()` 전에 뷰포트를 잡아 둠(마지막 줄이면 advance가 상자를 닫아 트리 밖 → `get_viewport()` null) | `83b1f02` |
| 5 | BUG-0079(RB-06) HUD 「조작 안내」 ✕ · 길 안내 키보드 길 | 끝(요청 R-F1-1 합친 뒤 실제 키) | ✕ = **Esc**(`ExploreHud.handle_back` — 뒤로 규칙 "맨 위 것부터", 그다음 Esc = 일시정지) · 길 안내 = **G**(새 액션 `guide_toggle` — EXPLORE 맨 위일 때만 · 대화·컷신 중 제외 · Space 점프 · E 말하기와 안 겹침) · 카드 둘째 줄 새 키 `core.ui.hub.controls_guide` ko「G 길 안내」 en「G show the way」(첫 줄은 UX-A07 ko 30자 상한이 차서 따로 — 7절 첫 CI). 👕 · 🗺은 Q-I0-2대로 Tab 정지점 아님 | `d6816dc` |
| 6a | BUG-0071 끝낸 스테이지 타일이 다음 미션을 수락 | 끝 | `StageSelectScreen._offer_for`: NPC 지금 제안이 타일 미션이면 그대로, 아니면 타일 미션의 제안(`mission_state` — 끝냈으면 completed = 다시 하기, 「시작!」이 수락 안 함) | `9e395de` |
| 6b | BUG-0072 옷장 칸 · 입기 뒤 초점 | 끝 | `CharacterStatusScreen._rebuild_content`가 내용 칸 안 초점 자리(경로)를 적고 다시 만든 같은 자리에 돌려줌(없으면 지금 칸 단추) — 칸 단추 · 입기 · 벗기 · 거절 · 배지 · 보석 칸 모두 | `accfd62` |
| 6c | BUG-0073 Compact 제어 바 넘침(xx · 큰 글자) | 끝 | `ControlBar.relayout` 마지막 단계 = **줄임표**: 아이콘 · 여백 단계를 다 써도 칩 최소 너비가 안 남으면 넓힌 칸을 정본 칸 쪽으로 비율대로 되돌림(정본 칸 아래로는 안 감) · 단추 글 85 %에서 `…` · `is_squeezed()`. 알려진 결함 줄 CD-P6-11 걷음 | `1aa1e1c` |
| 6d | BUG-0074 LineEdit · HSlider 포커스 링 | 끝 | 테마 `LineEdit/focus` · `HSlider/focus`(단추와 같은 바깥 링 — 보통 잉크 3 px · 고대비 검정 4 px) · 엔진이 Slider에는 focus 상자를 안 그려서 **FocusRing**(새 위젯 — 부모 초점 때 부모의 focus 상자를 그림)을 UIManager가 호스트 아래 Slider마다 붙임(`node_added`) · 슬라이더 `grabber_area_highlight` ≠ 보통 채움. 알려진 결함 줄 CD-P6-12 두 줄 걷음 | `0fd0e83` |
| 7 | CR-D-1 `P6_SCRIPTS` | 끝 | `test_playcheck_contract.gd`에 `reward` · `palette` | `ddf2b86` |
| 8 | 창 `p6_full_kbd` · H13 창 숫자 | **창 확인 대기**(화면 잠김) | headless `p6_full_kbd` = **PASS 92/92**(전 90/92 — BUG-0072 끝 걸음 `kf_slot_focus` 지남) · 6절 명령 | — |

- `839cf00`: R2 "한 ID = 한 함수" — 결함 태그를 결함마다 함수 하나로(보조 시험은 태그 대신 주석, 시험은 그대로 돈다).

## 2. 결함 상태 · 회귀 시험 (I1이 BUG 파일 · INDEX에 옮김 — 상태 = `수정됨`)

| 결함 | 회귀 시험(`## @test-id`) | 보조 시험(태그 없음) |
|---|---|---|
| BUG-0071 | `tests/integration/ui/test_stage_select_screen.gd` `test_finished_mission_tile_offers_a_replay_without_accepting_the_next_mission` | — |
| BUG-0072 | `tests/integration/ui/test_character_status_keys.gd` `test_wardrobe_keeps_the_keyboard_focus_after_a_redraw` | 대리 점검 `p6_full_kbd` 끝 걸음 `kf_slot_focus`(headless PASS) |
| BUG-0073 | `tests/integration/ui/test_p6_f1_control_bar_fit.gd` `test_compact_bar_stays_on_screen_with_long_text_and_large_letters` | 같은 파일 `test_compact_bar_in_korean_keeps_full_labels` · `test_uxh_check.gd` `test_h02_h13_real_screens`(알려진 결함 줄 0) |
| BUG-0074 | `tests/integration/ui/test_p6_f1_focus_rings.gd` `test_settings_sliders_draw_a_focus_ring` | 같은 파일 `test_nickname_field_focus_ring` · `test_uxh_check.gd` `test_h13_focus_ring_needs_a_drawn_ring_for_sliders` |
| BUG-0075 | `tests/integration/ui/test_p6_f1_modal_focus.gd` `test_closing_a_confirm_dialog_gives_the_focus_back` | 같은 파일 `test_break_card_continue_gives_the_focus_back`(월드맵 · 배움 노트 위 「계속하기」 Enter) |
| BUG-0076 | `tests/integration/ui/test_break_reminder.gd` `test_break_card_waits_for_every_overlay` | — |
| BUG-0077 | `tests/integration/ui/test_p6_f1_focus_rings.gd` `test_learning_guide_text_areas_draw_a_focus_ring` | `test_uxh_check.gd` `test_h13_focus_ring_counts_focusable_scroll_areas` |
| BUG-0078 | `tests/integration/ui/test_p6_f1_modal_focus.gd` `test_finishing_a_dialogue_with_enter_has_no_script_error` | — |
| BUG-0079 | `tests/integration/ui/test_p6_f1_hud_keys.gd` `test_hud_keyboard_closes_the_controls_card_and_toggles_the_way_guide` | `screen_tour.gd`(첫 방문 허브 Esc = 카드 먼저) |

- BUG-0079의 G 키는 `project.godot` 액션 줄이 들어와야 실제 게임에서 움직인다(요청 R-F1-1). 그 전까지 회귀 시험은 줄이 없을 때만 같은 줄(G 하나)을 InputMap에 잠깐 세우고 끝에 지운다(PS-T14 InputMap 대조에 남지 않음 · 줄이 들어오면 아무 일 없음). 제품 `InputManager.process_event`는 InputMap에 없는 액션을 건너뛴다(엔진 오류 줄 없음).
- 결함마다 다른 길 위 같은 꼴은 보지 못한 것 없음 — BUG-0072 "같은 꼴"(벗기 · `_blocked` 거절)은 같은 `_rebuild_content`라 함께 고쳐짐(벗기 = 회귀 시험 ③).

## 3. 변이 (판별력 — 모두 되돌림 · 커밋 안 함, `build/scratch/p6f1/mut.py` 한 군데 바꾸고 돌린 뒤 원본 복원)

| ID | 바꾼 것 | 결과 |
|---|---|---|
| m75 | `ui_manager.gd` `entry["below_focus"]` → `entry["below_focus_x"]`(적은 초점을 못 찾음) | 잡힘 — modal_focus 2 시험 실패(초점 `<none>`) |
| m76a | `break_reminder_clock.gd` `_modal_open` 늘 거짓(기다림 끔 — R-β m4와 같음) | 잡힘 — `test_break_card_waits_for_every_overlay` |
| m76b | 편집기 `has_blocking_overlay` 늘 거짓 | 잡힘 |
| m76c | 편집기가 코치 말풍선을 셈하지 않음 | 잡힘 |
| m78 | `dialogue_box.gd` 옛 꼴(advance 뒤 `get_viewport()`) | 잡힘 — SCRIPT ERROR 1 |
| m77a | `PageScroll` `draw_focus_border = false` | 잡힘 — 배움 노트 시험(9 실패) |
| m77b | `uxh_check` `focus_scrolls` 늘 빈 목록 | 잡힘 — 도구 시험 |
| m74a | ThemeFactory `LineEdit/focus` 안 걸음 | 잡힘 — 별명 칸 시험(엔진 기본 #CCCCCC 대비 미달) |
| m74b | UIManager가 Slider에 FocusRing 안 붙임 | 잡힘 — 슬라이더 시험(1 오류 · 3 실패) |
| m74c | `uxh_check` `ring_not_drawn` 늘 "" | 잡힘 — 도구 시험 |
| m79a | `ExploreHud.handle_back`이 카드를 닫지 않음 | 잡힘(합친 시험 5 실패) |
| m79b | `InputManager.EXPLORE_ACTIONS`에서 `guide_toggle` 뺌 | 잡힘 |
| m79c | 허브가 `guide_toggle`을 받지 않음 | 잡힘 |
| m71 | 타일이 NPC 지금 제안을 넘김(옛 동작) | 잡힘 |
| m72 | 다시 그린 뒤 초점 돌려주기 끔 | 잡힘(1 오류 · 2 실패) |
| m73 | 줄임표 단계 끔 | 잡힘 — xx 시험(「힌트」 1280 밖) |
| mcrd1 | `palette_view.gd` `keyboard_tile` 이름 바꿈 | 잡힘 — 계약 시험 |
| mxx | `test_puzzle_layout.gd` `is_xx_compact_bar_line`이 언어를 안 봄(예외가 ko까지 넓어짐 — 자기 검사 판별력) | 잡힘 — `test_xx_exemption_is_narrow` |

## 4. 정한 것 (N-F1-nn)

- **N-F1-01 겹창 알림 = 질의 꼴**: 화면 계약에 선택 메서드 `has_blocking_overlay() -> bool`(UIManager 머리 주석). 신호 꼴(열림/닫힘 사건)이 아니라 묻는 꼴 — 겹창이 여럿 · 비정상 해제여도 셈이 어긋나지 않음. R-8(모듈 이름 없음) · 층 규칙(presentation 안) 지킴.
- **N-F1-02 탐험 HUD의 `has_blocking_overlay`는 방어**: 실제 셸에서 허브 대화 · 컷신은 UIManager 모달(이미 셈). UIManager 없이 허브가 직접 그린 경우(시험 씬)만 이 길.
- **N-F1-03 보코 상태 구매 확인 = 겹창**: 화면 안에 그린 확인 상자(모달 아님)도 쉬어 가기를 미룬다.
- **N-F1-04 초점 돌려주기 조건**: 지금 초점 주인이 없을 때만(모달이 닫히며 다른 곳에 이미 초점을 줬으면 그대로) · 트리 안 · 보임 · 초점 받음. 모달 안 초점이 열 때 이미 있으면 적지 않음.
- **N-F1-05 넘김 영역 링 = 안쪽**: `ScrollContainer/focus` 상자는 바깥 여백 없이 안쪽 테두리(바깥으로 그리면 부모 넘김 · 카드 자르기에 잘림). 두께 · 색은 단추 링과 같은 토큰(§7.1 `focus`).
- **N-F1-06 슬라이더 링 = 붙는 위젯**: 엔진(4.7.2)이 Slider에 `focus` 상자를 그리지 않음(실측 — 테마 항목 `slider` · `grabber_area` · `grabber_area_highlight`뿐). 설정 화면(F3 소유)을 고치지 않고 UIManager가 화면 · 겹창 호스트 아래에 들어오는 Slider마다 `FocusRing`(내부 자식 · 마우스 무시 · 초점 없음)을 붙임 — 앞으로 생길 슬라이더도 저절로.
- **N-F1-07 uxh H13 링 판정 넓힘**: 링 대상 = 초점 받는 단추 + 초점 받는 보이는 넘김 영역. "엔진이 실제로 그리는가": ScrollContainer = `draw_focus_border`, 그 밖 = 클래스에 `theme_override_styles/focus` 속성이 있음 또는 `is_drawing()`을 가진 내부 자식(FocusRing — 덕 타이핑, tools → presentation 의존 없음). 아니면 "has no focus ring (사유)".
- **N-F1-08 BUG-0079 키**: 정본 표(ADR-0026)에 맞는 줄이 없어 **G = 길 안내**(Guide · 한 손 WASD 근처 · Space 점프 · E 말하기 · Q/R 카메라 · Shift와 안 겹침)로 정함. ✕는 새 키 대신 **Esc**(이미 있는 `ui_back` 뒤로 규칙 — "맨 위 것부터 닫기", 카드가 없으면 예전대로 일시정지). 카드에는 G만 적음(Esc = 닫기는 모든 화면 공통 규칙) — 첫 줄 `core.ui.hub.controls`(29자)에 붙이면 UX-A07 줄 상한(ko 30)을 넘어 **둘째 줄 새 키** `core.ui.hub.controls_guide`(text_limits.json 규칙상 `core.ui.` 단추 범주 — ko 6 · en 14 안: 「G 길 안내」 6 · "G show the way" 14). 배움 노트 「조작 안내」 다시 보기(`CONTROLS_KEY` 한 줄)는 그대로 첫 줄만.
- **N-F1-12 D-059 예외 자기 검사의 줄 모으기**: `test_xx_exemption_is_narrow`의 실제 화면 부분이 배치 판정 줄을 머리 없이 더해 분류기(`": ControlBar:"`)에 닿지 않았다 — 실제 판정 몸통(`test_puzzle_layout_windowed.puzzle_problems`)과 같이 "자리: " 머리를 붙임. 줄임표 단계 뒤로 1000 px ko 넘침은 "단추가 바 밖"이 아니라 "ControlBar: … does not fit" 줄 → 그 제어 바 줄이 ko 실패 · xx 보고인지 본다(제어 바 줄이 하나도 안 생기면 실패 — 단언 더함). 예외의 뜻(xx · Compact · 제어 바만)은 그대로.
- **N-F1-09 BUG-0071 제안 채움**: `MissionOffer`(값 객체 — 채우는 쪽 = MissionService.get_offer)를 화면이 같은 필드로 채움(npc_id · mission · state = `MissionService.mission_state` · next_stage_id = 타일). `core/**`는 F2 소유라 새 API를 더하지 않음 — Q-F1-3.
- **N-F1-10 BUG-0073 줄임표 · 아이콘만 아님**: UI_UX_SPEC "아이콘만 허용 목록(10종)"에 제어 바 단추가 없어 아이콘만은 고르지 않음. 줄임표 단계는 ko · en(보통 · 큰 글자)에서 쓰이지 않음(시험 짝) — xx(번역 여유)에서만. 맞춤 실패는 `is_layout_ok() = false`로 그대로 보고(숨기지 않음).
- **N-F1-11 BUG-0072 초점 자리 = 경로**: 다시 만든 단추는 같은 이름이라 내용 칸 기준 NodePath로 찾음(칸 · 타일 · 벗기 · 배지 · 보석 칸 한 길).

## 5. 돌린 명령 · 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import`(`BOKO_GODOT_HOME` = 작업 폴더 아래 scratch) | 종료 0(새 `.gd`마다 다시 — `.uid` 생성 · 커밋) |
| `pre_import_check` | PASS violations=0 |
| `run_tests.sh --add test_p6_f1_modal_focus.gd` | 3/3 PASS |
| `run_tests.sh --add test_break_reminder.gd` | 4/4 PASS |
| `run_tests.sh --add test_p6_f1_focus_rings.gd test_uxh_check.gd` | 17/17 PASS · `UXH H13_NUM PASS combos×langs=24 problems=0` · KNOWN_DEFECT 줄 0 |
| `run_tests.sh --add test_p6_f1_hud_keys.gd` | PASS(합친 뒤 1/1) |
| `run_tests.sh --add tests/integration/explore tests/unit/presentation/input tests/unit/presentation/explore test_project_settings.gd test_learning_guide.gd` | 143/143 PASS |
| `run_tests.sh --add test_stage_select_screen.gd` | 6/6 PASS |
| `run_tests.sh --add test_character_status_keys.gd test_character_status_screen.gd` | 14/14 PASS |
| `run_tests.sh --add test_p6_f1_control_bar_fit.gd test_run_view_redraw.gd` | 8/8 PASS |
| `run_tests.sh --add test_uxh_check.gd test_screen_hit_areas.gd tests/integration/editor tests/unit/presentation/editor_blocks` | 63/63 PASS(첫 돌림 11 실패 = screen_tour가 첫 방문 허브 Esc로 일시정지를 기대 — BUG-0079 새 동작에 맞춰 카드 먼저 닫게 고침) · `UXH H13 PASS judged=112 problems=0` |
| `run_tests.sh --add test_world_complete_flow.gd test_p6_i0_wiring.gd test_p4_shell_wiring.gd test_execution_safety.gd test_seven_items_persist.gd`(허브 Esc = `open_pause` 쓰는 곳) | 34/34 PASS |
| `run_tests.sh --add test_playcheck_contract.gd` | 2/2 PASS |
| `caffeinate -dimsu tools/development/auto_playcheck/run_p4_flow.sh --plan p6_full_kbd --headless` | `AUTO_P4_01_VERDICT RESULT: PASS` · 걸음 92/92 |
| H13 숫자(headless — 24 조합×언어) | 링 대상 = 화면당 단추 + 넘김 영역(예: 보통 ko 325) · `ring_min_px` 3.0(고대비 4.0) · `ring_min_cr` 8.12(고대비 10.52) · `ring_below=0 · ring_none=0` · xx 글 잘림 보고 12~70(보고만 — Q-D-2) |
| 첫 끝 CI 실패 2 고친 뒤 `run_tests.sh --add test_puzzle_layout.gd test_puzzle_translation_keys.gd test_p6_f1_hud_keys.gd test_explore_screens.gd test_learning_guide.gd test_screen_hit_areas.gd test_uxh_check.gd` | 43/43 PASS · `UXH H13 PASS judged=112 problems=0` |
| 끝 CI(7절) | 7절 |

- 엔진 종료 줄 `ERROR: 7 resources still in use at exit`(시험 실행 끝)은 판정 밖(GdUnit 결과 0 실패) — CI 판정에 쓰지 않는 줄.

## 6. 창 확인 대기 (화면 잠김 — 풀리면 그대로 한 줄씩)

- `caffeinate -dimsu tools/development/auto_playcheck/run_p4_flow.sh --plan p6_full_kbd` — 기대: PASS 92/92(창 · 3D 위 링 그림 포함).
- `caffeinate -dimsu tools/ci/to 7200 tools/ci/run_ci.sh --phase 6 --windowed` — H13 창 숫자(3D 위 링 — 보드 덧판 · 허브 HUD, N-AX-03 · Q-D-3) · W1 창 XML.

## 7. 끝 CI

명령: `caffeinate -dimsu tools/ci/to 7200 tools/ci/run_ci.sh --phase 6`(headless · 깨끗한 트리).

| 돌림 | 커밋 | run_id | 마지막 줄 | testcases · failed | 그 밖 |
|---|---|---|---|---|---|
| 1 | `d2f9883` | `20261213T190807Z-d2f9883-0ep8` | `CI_VERDICT RESULT: FAIL failed_checks=4` | 1860 · 2 | V2 C6 · V5 2 · R3 not_executed=9 failed=1(UX-A07) · PR1 not_run · R1 missing=0 · R2 · CU1 · M3 · S1 PASS |
| 2 | `c3d7fa3` | `20261218T082517Z-c3d7fa3-gycj` | `CI_VERDICT RESULT: FAIL failed_checks=2` | 1860 · **0** | 남은 둘 = R3 not_executed=9 failed=0(창 전용) · PR1 not_run — 그 밖 모두 PASS(V2 all 0 · V5 0 · R1 required=663 missing=0 · R2 dup=0 · R5 · CU1 · M3 · S1 · G1 dirty=False) |

- 돌림 1 실패 ① `test_puzzle_translation_keys.gd` `test_translation_keys_complete_and_short`(UX-A07): BUG-0079에서 `core.ui.hub.controls` ko를 「… · G 길 안내」 38자로 늘림 — 줄 상한 ko 30 넘김 = **제품 잘못**. 첫 줄 원래 글로 되돌리고 G 안내를 카드 둘째 줄 새 키로(N-F1-08 · 상한 그대로) — `1a04305`.
- 돌림 1 실패 ② `test_puzzle_layout.gd` `test_xx_exemption_is_narrow`: BUG-0073 줄임표 단계로 단추가 1000 px 바 안에 남아 "단추가 바 밖" 줄이 사라지고, 남은 "ControlBar: … does not fit" 줄은 시험이 머리 없이 모아 분류기에 안 닿음 = **시험 차림 낡음**(예외 뜻은 그대로 — N-F1-12 · 변이 mxx 잡힘) — `1a04305`.


## 8. 태그 뒤 Core 변경 (core-v0.3.0 뒤 — 0.3.1로 묶을 것)

| 파일 | 사유 |
|---|---|
| `presentation/ui/ui_manager.gd` | BUG-0075 모달 초점 적기 · 돌려주기 · BUG-0076 `is_overlay_open` · 화면 계약 `has_blocking_overlay` · BUG-0074 Slider에 FocusRing 붙임(`node_added`) |
| `presentation/ui/overlays/break_reminder_clock.gd` | BUG-0076 겹창 기다림 = `UIManager.is_overlay_open` |
| `presentation/editor/coding_editor_screen.gd` | BUG-0076 새 블록 카드 · 코치 말풍선 알림 |
| `presentation/hud/explore_hud.gd` | BUG-0076 허브 대화 · 컷신 알림(방어) · BUG-0079 Esc = 조작 안내 카드 닫기 |
| `presentation/menus/character_status/character_status_screen.gd` | BUG-0076 구매 확인 알림 · BUG-0072 다시 그린 뒤 초점 |
| `presentation/hud/dialogue_box.gd` | BUG-0078 SCRIPT ERROR |
| `presentation/ui/theme/theme_factory.gd` | BUG-0074 · 0077 LineEdit · HSlider · ScrollContainer focus 상자 · 슬라이더 강조 채움 · `focus_ring_box` |
| `presentation/ui/widgets/focus_ring.gd`(+ `.uid`, 새) | BUG-0074 엔진이 안 그리는 Slider 포커스 링 |
| `presentation/menus/learning_guide/learning_guide_screen.gd` | BUG-0077 PageScroll `draw_focus_border` |
| `presentation/hud/failure_panel.gd` | BUG-0077 몸통 넘김 `draw_focus_border` |
| `presentation/input/input_manager.gd` | BUG-0079 EXPLORE 액션 `guide_toggle` · InputMap에 없는 액션 건너뜀 |
| `presentation/explore/world_hub_controller.gd` | BUG-0079 `guide_toggle` → `toggle_guide` |
| `presentation/menus/stage_select/stage_select_screen.gd` | BUG-0071 타일 미션의 제안 |
| `presentation/editor/control_bar.gd` | BUG-0073 줄임표 단계 · `is_squeezed` |
| `localization/ko/explore.json` · `localization/en/explore.json` | BUG-0079 새 키 `core.ui.hub.controls_guide`(「G 길 안내」 · "G show the way") — `core.ui.hub.controls`는 원래 글 그대로 |
| `tools/development/uxh_check.gd` | BUG-0077 · 0074 H13 링 판정(넘김 영역 셈 · 엔진이 그리는가) — 개발 도구(출시물 아님) |

- 시험만(Core 밖): `tests/integration/ui/{test_p6_f1_modal_focus,test_p6_f1_focus_rings,test_p6_f1_hud_keys,test_p6_f1_control_bar_fit}.gd`(+ `.uid`) · `test_break_reminder.gd` · `test_stage_select_screen.gd` · `test_character_status_keys.gd` · `screen_tour.gd` · `tests/unit/tools/{test_uxh_check,test_playcheck_contract}.gd`.
- 저장 형식 · 모듈 · 버전 글자 · CHANGELOG 변경 없음.

## 9. 요청 (다른 작업자 파일 — I1이 합침)

| # | 누구 · 파일 | 무엇 |
|---|---|---|
| R-F1-1 | I1 · `project.godot` [input] · `tests/unit/tools/expected_input_actions.json` | 새 액션 `guide_toggle` = 물리 키 G 하나(`InputEventKey` physical_keycode 71 · 게임패드 없음 — 결정 7) · 기대 목록 `actions`에 `"guide_toggle"`(PS-T14). 합친 뒤 `test_p6_f1_hud_keys.gd`의 잠깐 세우는 줄은 저절로 아무 일 안 함(지워도 됨) |
| R-F1-2 | ID2(또는 Queen) · ADR-0026 결정 4 표 · WF-04 39행 · UI_UX_SPEC 접근성 표 | `guide_toggle` · EXPLORE · **G** · 미션 추적 카드 · "길 안내 켜기/끄기" 줄 · 조작 안내 카드 "✕ 닫기 · Esc도 닫음(뒤로 규칙)" · 카드 둘째 줄 `core.ui.hub.controls_guide` 「G 길 안내」(브리프 5절 2 "F1이 정한 키" = G) |
| R-F1-5 | `tools/development/text_limits.json` 주인(I1 · Queen) | `core.ui.hub.controls_guide`를 줄(line) 범주 규칙(`^core\.ui\.hub\.(…\|controls\|…)$`)에 더할지 — 지금은 단추 범주(ko 6 · en 14)로 재고 그 안에 들어감(더 좁은 상한이라 판정이 약해지지 않음) |
| R-F1-3 | I1 · `tests/integration/save/test_save_load_flow.gd`(IT-SL-07) | BUG-0071 고침 — "NPC 제안 = 그 미션"인 스테이지만 고르는 우회를 걷을 수 있음(브리프 5절) |
| R-F1-4 | I1 · `tools/development/auto_playcheck/p6_plans.gd` 454행 주석 | "칸 단추를 누르지 않는다(누르면 초점이 사라짐 …)" — BUG-0072 고친 뒤 옛 사정(대본은 그대로 통과) |

## 10. Queen 결정 요청

| # | 무엇 | 제안 |
|---|---|---|
| Q-F1-1 | BUG-0079 키(N-F1-08): 길 안내 = G(새 액션) · ✕ = Esc(뒤로 규칙 — 카드가 있으면 첫 Esc는 카드만) | 받아들임 → R-F1-1 · R-F1-2 |
| Q-F1-2 | BUG-0073 줄임표 단계(N-F1-10): xx · 큰 글자 Compact 제어 바 단추 글 끝 `…`(아이콘만 아님 — 허용 목록 밖) | 받아들임 · UI_UX_SPEC §4.4 Compact 행에 "넘치면 넓힌 칸을 되돌리고 글 끝 줄임표" 한 줄(ID2) |
| Q-F1-3 | BUG-0071 `MissionOffer`를 화면이 채움(N-F1-9) | 0.3.1은 이대로 · 다음 MINOR에 `MissionService의 `get_offer_for_mission`(미션 ID 인자)`(F2 몫)로 옮길지 |
| Q-F1-4 | 넘김 영역 링 = 안쪽 · 슬라이더 링 = 붙는 위젯(N-F1-05 · 06) · 화면 계약 `has_blocking_overlay`(N-F1-01) | 정본 반영(UI_UX_SPEC §7.1 focus 행 · ARCHITECTURE §5.15 UIManager 화면 계약 — ID2) |
