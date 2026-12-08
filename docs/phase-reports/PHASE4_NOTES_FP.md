# Phase 4 단계 6 — P4-FP 퍼즐 위 화면 수정 메모 (작업자 메모, 정본 아님)

> 지시: Queen → P4-FP(2026-12-09). 범위 = `PHASE4_STEP6_BRIEF.md` §3.2(공통 규칙 = `PHASE4_STEP2_BRIEF.md` §2·§3). 계획 ID 새로 없음.
> 읽은 것: 단계 6 브리프 전체 · 단계 2 브리프 §2·§3 · `PHASE4_REVIEW.md` R-β 절(변이 표 · RB-01~03·09·10) · `docs/_shared/BRIEF.md` D-084·D-085·D-086 ·
> `PHASE4_NOTES_R.md` · `PHASE4_NOTES_I2.md`(N-I2-10~15 · CR-I2-1·3) · UI_UX_SPEC §5.11·§5.12·§6.11·§6.12·§8 · WF-08 §3 · WF-09.
> 기준 커밋 `e6aa807`(`git merge-base --is-ancestor e6aa807 HEAD` 참 — 작업 트리 깨끗). 임시 파일 = `build/scratch/p4fp/`.
> R-β 변이 정의 원본(`muts.json` — old/new 바이트)을 그대로 읽어 같은 뜻으로 다시 넣는다(§4).
> 일하는 중 Queen 추가: **D-087**(CR-I1-1 보상 지연 = 화면 수명) · **Queen 추가 지시 2**(FH 남은 요청 CR-FH-1 보석 수집 · CR-FH-2 보상 아이 말 · CR-FH-7 = RB-08 — Queen이 D-087 다음 결정으로 BRIEF에 적을 것) —
> `git merge main`(FT `cd01907` · FH `0fab4d2` 병합 — 내 파일과 겹침 0, FH가 바꾼 문장 키 중 내 화면이 쓰는 것 0).

## 1. 진행

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| 1 | RB-01 코치 키보드 덫 · RB-02 첫 말풍선 「건너뛰기」 · RB-03 Q-R1 되돌림 · RB-09 말풍선 자리 · CR-I2-1 대상 다시 찾기 · N-FP01 s02 t3 실행 단추 | 재현 → 고침 → 통과 | `2bfba36` |
| 2 | RB-03 뒤따름(안내를 보지 않아야 하는 기존 시험의 본 기록 준비 — 주인 없는 도우미 3) · RB-10 보상 Enter·Space 지킴이 · N-FP03 보상 바깥 누름 · CR-I2-3 이름 · RB-08 미션 패널 초점 · **CR-I1-1 보상 지연 = 화면 수명(Queen D-087)** · 변이 시험(R08~R15·R17·R18·R30) | 재현 → 고침 → 통과 | `1e0d969` · `ad4c2e3` |
| 3 | `git merge main`(FT·FH) · **추가 지시 2**: CR-FH-1 보석 둥지 남김 · CR-FH-2 보상·미션 아이 말 · CR-FH-7 = RB-08 Enter 시험 | 재현 → 고침 → 통과(CR-FH-2 = Q-FP1 결정 요청 하나) | `f752e1c` · `9aefd27` |
| 4 | N-FP07 새 블록 카드 블록 여럿 → 「알았어!」 화면 밖(AUTO-P4-01 p3_shell이 찾은 자리) | 재현 → 고침 → 통과 | `4d55973` |
| 5 | 변이 11 마지막 확인(지금 코드) · 메모 · CI(`20261208T171306Z-ec4b27b-3tjb`) | 실패 = FT 소유 시험 2(CR-FP2·3 대기)뿐 — §5 | `ec4b27b` · (이 커밋) |

## 2. 재현 → 고침 → 통과 (지적마다)

| 지적 | 재현(고치기 전 — 실제 키·클릭) | 고침 | 통과 시험 |
|---|---|---|---|
| RB-01 | `test_fp_coach_keyboard` 고치기 전 실행 `repro_coach`: 카드 Enter 뒤 초점 없음 · Tab 40번 = `TopBar/Pause → … → BoardOverlay/CameraTop` 반복(코치 0) · Enter·Esc 무효 · Esc = 일시정지 · 한 단계 말풍선 초점 없음 · Space 무효 | 코치 [다음]·「건너뛰기」 Tab 사슬 맨 앞(어둡게 막는 동안은 + 구멍 대상의 키보드 자리만) · 단계를 보이면 초점(tap → [다음], 팔레트 타일 → 그 타일을 고른 팔레트, 단추 → 그 단추, 그 밖 어둠 → 「건너뛰기」) · Esc = 코치 닫기(카드 다음, 일시정지 앞) · 카드·코치가 닫히면 초점 = 팔레트(한 단계 말풍선 = 한 단계 단추) | `test_rb01_*` 5 |
| RB-02 | 같은 실행: 「건너뛰기」 실제 클릭 뒤 말풍선·어둠 4조각 그대로 | 화면이 `coach.skip_pressed`를 받아 한 단계 첫 말풍선이면 닫기(튜토리얼은 TutorialDirector가 받던 그대로) | `test_rb02_step_tip_skip_click_closes` |
| RB-03 | 같은 실행: 첫 진입 기록 없음 → 카드 0(`guides_allowed() == false`) | `guides_allowed()` = 세션·저장 문서가 있으면 참 — 무엇을 띄울지는 본 기록(seen_blocks·seen_tips)만 | `test_rb03_*` 2 · `test_coach_tutorial.test_guides_follow_seen_records_only`(④를 새 규칙으로) |
| RB-09 | 같은 실행: s01 t4 말풍선 (360,250) 560×110 — 1280×720 보드·프로그램 가운데와 겹침 · 1920×1080 (680,430) 같음 | 대상 없는 말풍선 = 화면이 준 구역(편집기 열 = 프로그램 + 팔레트) 오른쪽 아래 — 보드 0 · 프로그램 가운데 절반 0 · 제어 바 0 | `test_rb09_*` |
| CR-I2-1 | 같은 실행: Regular → Compact 뒤 코치 대상 null · 구멍 0 · 어둠 0 / 언어 ko → en 같음 | TutorialDirector가 해석기를 그 값에 묶어(`finder`) 코치에 넘기고 코치가 대상이 사라지거나 숨으면 프레임마다 다시 찾음(한 단계 말풍선 = 한 단계 단추) | `test_cr_i2_1_*` |
| RB-10 | `repro_reward`(옛 보상 화면 + 읽기 함수 하나만): 열린 지 0.5 s 안 실제 Enter → 주 행동(「다음 단계」)이 눌려 보상 화면이 사라짐(시험이 해제된 화면을 부르다 오류) | `RewardScreen._input`: ui_accept(Enter·Space) — 열린 지 0.5 s 안 = 먹고 아무것도 안 함 · 그 뒤 연출 중 = 연출 끝내기 · 끝난 뒤 = 초점 단추 | `test_fp_reward_flow.test_rb10_*` |
| N-FP03(새로 찾음) | 같은 실행: 0.5 s 뒤 카드 밖(바탕 어둠) 실제 클릭 → 연출 그대로(코인 칸 "+0") — 바탕 어둠이 MOUSE_FILTER_STOP이라 화면 `_gui_input`에 닿지 않음(WF-09 "연출 중 클릭 = 남은 연출 끝"이 카드 밖에서 죽어 있었다) | 보상 화면 바탕 어둠 = MOUSE_FILTER_PASS(화면 루트가 STOP이라 아래로는 안 샘) | `test_mouse_click_outside_after_half_second_finishes_the_animation` |
| CR-I2-3 | — (이름 겹침: 새 섬 한 줄 `NewWorld` ↔ 단추 `Buttons/NewWorld`) | 한 줄 이름 = `NewWorldNote`(단추 이름 그대로 — AUTO-P4-01 `Buttons/NewWorld` 불변) | `test_reward_screen.test_level_new_world_and_primary_action`(`NewWorld` 이름 = 단추뿐) |
| RB-08(FH 몫 — 파일이 FP 소유라 FP가 고침) | `repro_mp`(옛 미션 패널): 잠긴 오퍼 → 초점 없음 · Tab = 뒤 메인 메뉴 단추만(`TestScene → … → Quit`) | 「시작!」이 비활성이면 「나중에」에 초점 | `test_mission_panel.test_rb08_*` |
| CR-I1-1(D-087) | `repro_reward`: 성공(보상 지연 1.2 s 시작) 직후 메인 메뉴로 → 가라앉힌 object_count A=2997 → 1.6 s 뒤 B=2996(**정확히 −1** — 화면이 해제된 뒤 SceneTree 타이머가 풀림, P4-I1 §4 진단과 같다) · 화면 자식 Timer 없음 | 지연 = 화면 자식 `Timer`(`RewardDelay`, one_shot) — 화면과 함께 해제, `teardown()`에서 멈춤, 콜백 = 같은 세대 `request_reward` | `test_cr_i1_1_leaving_before_the_reward_leaves_no_timer_behind`(A=B) · `test_cr_i1_1_reward_delay_timer_is_a_screen_child`(화면 자식 · 성공 때 돎 · 떠나면 해제 · 떠난 뒤 1.5 s 울림 0) |
| CR-FH-1(추가 지시 2) | `repro_gem`(병합 직후 — FH 덤불·받침대 보석): W1 s03 ★3 실행 뒤 보석 엔티티 통째로 안 보임 · 그려진 색 0(둥지까지 사라짐) — 움직임 줄이기도 같음 | `EntityView`: FH `piece_gem` 한 메시를 **정점 색으로 셋**(결정 = `GEM_COLOR` 두 색 · 손 말풍선 = `HAND_CUE_*` 세 색 · 나머지 = 둥지 — FH 생성기 시험과 같은 가름, 메시 메타에 한 번만) → 둥지 `piece_gem` + `GemLift`(결정 + 말풍선) — 줍기 연출·숨김은 `GemLift`만, 처음 자리로면 돌아옴. 나눌 수 없으면(생성기 바뀜) 예전처럼 통째 | `test_fp_gem_collect` 2(실제 실행 · 그려진 색) · `test_board_presenter`(줍기·sync_to = 둥지 보임 · GemLift 숨김) · `test_visual_asset_keys`(몸통 = 대표 생성기 메시를 나눈 것) |
| CR-FH-2(추가 지시 2) | — | ko `core.ui.reward.next` 「다음 단계」 → **「다음으로」**(「다음 스테이지」 = 7자 > 버튼 ko 6자 — UX-A07 실패 확인 `uxa07` → Q-FP1) · `reward_star_blocks`·`reward_star_both` "…이하" → "…까지" · 미션 도전 "블록 {n}개 이하로" → "블록 {n}개까지 써서"(같은 §9.4 까닭) | UX-A07 `test_puzzle_translation_keys` · `test_text_limits` 통과 |
| CR-FH-7 = RB-08(추가 지시 2) | 위 RB-08 행 | 위와 같음 + 시험에 실제 Enter(「나중에」 = 닫기) | `test_rb08_locked_offer_focuses_later_and_tab_moves` |
| N-FP07(새로 찾음) | CR-FP3 확인 중 진단(`ap_run.sh` — p3_shell 대본에 카드 걸음을 임시로 넣음): 견본 engine_lab s01 새 저장 = 처음 보는 블록 **여섯**(블록마다 설명) → Compact 1280×720 「알았어!」 (500, **983**) 280×88 — 화면 밖(마우스로 못 닫음) · `test_puzzle_overlays_fit` 새 꼴 `new_block_six` 37줄 | 새 블록 카드: 블록 그림 = 줄 흐름(HFlow) · 몸통(블록·문장)만 세로로 넘김(화면 높이에 맞춤) · 「알았어!」 늘 보임 | `test_puzzle_overlays_fit`(창 2 × 언어 3 × 글자 2 — 120 판정) · 대본 다시 = `DONE plan=p3_shell steps=11/11` |
| N-FP01(새로 찾음) | 진단(커밋 안 함): s02 t3(구멍 = 「앞으로 가기」 타일 · 기다림 = 실행 시작)에서 실행 단추 실제 클릭 → 단계 그대로(어둠 밑) — 「건너뛰기」 말고 길 없음(키보드도 Tab 제한 뒤 같은 덫) | TutorialDirector `ACTION_TARGETS`(블록 넣기 → 팔레트 · 실행 시작·끝·성공 → 실행 단추): 구멍 밖이면 코치가 작은 구멍(흰 테두리, 빛 없음)으로 밝히고 누를 수 있게 — 어둠 조각 = 화면에서 구멍들을 뺀 가로 띠(구멍 하나면 전과 같은 4조각) · Tab 사슬에도 | `test_s02_t3_run_button_stays_pressable_for_run_started_step` |

### 2.1 RB-03 뒤따름 — 안내를 보지 않아야 하는 기존 시험(`broad1` = 고친 코치 + 기존 시험 전부 headless: `1413 test cases | 4 errors | 39 failures` — 실패 시험 9)

| 실패 시험 | 원인 | 처리 |
|---|---|---|
| `test_puzzle_layout.test_shortcuts_follow_ui_top_and_state` · `test_puzzle_screen_controls` 3 | 견본 세션 퍼즐(첫 진입 기록 없음 → 예전엔 안내 없음)에 이제 새 블록 카드 → 단축키·Esc가 카드에 | **주인 없는 도우미** `test_puzzle_layout.gd open_screen()`이 화면을 열기 전에 본 기록(`mark_guides_seen` — 팔레트 블록 · `tutorial:<id>` · `step_mode`) — 쓰는 곳: 이 둘 + `test_puzzle_header_fit`·`test_puzzle_board_fit`·`test_localization_screens`·창 `tests/ui/test_puzzle_layout_windowed` |
| `test_execution_safety` 3(일시정지·편집 잠금·긴 일시정지) | 같은 까닭(engine_lab 견본) | **주인 없는 도우미** `puzzle_screen_support.gd enter()` · `puzzle_rig_harness.gd mount_screen()`에 같은 본 기록 |
| `test_uxh_check.test_uxh_real_w1_h05_feedback_rows` | `_open_session(s03·s05·s10·s12)`이 첫 진입 기록 없이 세션을 열어 예전엔 안내 없음 → 이제 새 블록 카드 | **FT 소유** → 변경 요청 CR-FP2 |
| `test_auto_p4_01.test_e2e_clean_run_walks_menu_to_puzzle_and_back` | `p3_shell` 대본: 첫 실행을 마친 저장(본 블록 없음)으로 견본 퍼즐 → 새 블록 카드가 4걸음째 끌기를 막음(`steps=3/10`) — 카드 걸음을 넣어 보니 카드 「알았어!」가 화면 밖(N-FP07 — 제품 고침) | **FT 소유** → 변경 요청 CR-FP3 |

- **CR-FP2·CR-FP3 검증**(임시로 FT 파일에 넣고 돌린 뒤 되돌림 — 커밋 안 함): `test_uxh_check` H05 통과 · p3_shell 대본 `DONE steps=11/11 findings=0`(N-FP07 고친 뒤).
  병합한 main(FT 단계 6)에서도 두 시험은 그대로 실패 — FT가 RB-03 전에 끝냈다.

- 시험 셸 기본 저장(D-085)은 그대로. 제품 길(허브를 거친 W1 — SCN-04·창 짝·AUTO-P4-01 `w1_full`)은 원래 첫 진입 기록이 있어 바뀐 것 없음.

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-FP)

- **N-FP01** 코치 작은 구멍: UI_UX_SPEC §5.12 "대상 바깥을 어둡게"에 더해, 지금 단계가 기다리는 사건을 일으키는 단추(실행 단추·팔레트)가 구멍 밖이면 그것도 밝혀 누를 수 있게 했다
  (W1 s02 t3 덫). 정본 문장 요청 → §6 CR-FP1.
- **N-FP02** 말풍선만 단계(대상 없음 · tap 아님)는 초점을 옮기지 않는다 — 실행 중 Enter(실행 단추를 누르던 손)가 코치를 건너뛰지 않게. Tab 사슬 맨 앞에는 「건너뛰기」가 있다.
- **N-FP03** 보상 바탕 어둠 누름 = 연출 끝내기(WF-09 "연출 중 클릭" — 카드 밖에서도). 단추 누름은 지킴이 없이 그대로(정본 그대로 — 이번 지적은 키보드만).
- **N-FP04** 보상 지연 Timer = 화면 처리 모드를 따른다(예전 SceneTree 타이머는 트리 일시정지에도 흘렀다 — `create_timer` 기본 process_always). 퍼즐 화면은 UI라
  일시정지 메뉴가 떠도 그대로 흐르는지는 화면 처리 모드에 달림 — 이번 시험 범위 밖(성공 뒤 1.2 s 안 일시정지).
- **N-FP05** RB-08은 브리프 §2·§3.3에서 FH 몫이지만 고칠 파일(`presentation/hud/mission_panel.gd`)이 FP 소유라 FP가 고쳤다 — FH가 같은 줄을 고치지 않게 Queen 확인.
- **N-FP06** RB-03 시험 준비를 **주인 없는 시험 도우미 3파일**(`tests/integration/ui/test_puzzle_layout.gd` · `tests/integration/coding/{puzzle_screen_support,puzzle_rig_harness}.gd` —
  단계 6 소유 표에 없음)에 넣었다. 지시 "안내를 보지 않아야 하는 시험은 본 기록을 준비"를 따른 시험 준비뿐(판정 불변).
- **N-FP08** 보석 나누기를 퍼즐 쪽(`EntityView`)에서 정점 색으로 했다 — 생성기(FH 소유 `lowpoly_puzzle.gd`)는 그대로. 생성기가 결정·말풍선 색을 바꾸면 나누기가 꺼지고
  (통째) `test_fp_gem_collect`가 실패한다. 더 곧은 길 = 생성기가 부분 메시(`piece_gem` 둥지 · 결정 · 말풍선)를 따로 내기 → CR-FP6.
- **N-FP09** 퍼즐 단위 시험 2파일(`tests/unit/presentation/puzzle/{test_board_presenter,test_visual_asset_keys}.gd` — 소유 표에 없음, 퍼즐 표현 시험)을 CR-FH-1 새 규칙
  (주운 보석 = 둥지 보임 · 결정 숨김)으로 바꿨다.

## 4. 변이 표 (R-β `muts.json` old → new를 지금 코드에 같은 바이트·같은 뜻으로 — 한 번에 하나, 해당 suite 묶음 뒤 원래 바이트로)

지금 코드 = `4d55973`(추가 지시 2·N-FP07까지). 도구 `build/scratch/p4fp/{mut.py,runmut.sh}`(R-β 원본 old/new 바이트 — 지금 코드에서 old가 정확히 한 번). suite 묶음 =
`test_fp_coach_keyboard` · `test_fp_reward_flow` · `test_reward_screen` · `test_mission_panel` · `test_coach_tutorial`(46 testcase — 변이 없으면 `46 | 0`).
변이마다 넣은 뒤 그 묶음을 돌리고 원래 바이트로 되돌림(끝에 `git status` 깨끗). **11/11 잡힘.**

| # | 넣은 곳(지금 줄) · 내용 | 결과 | 잡은 시험 |
|---|---|---|---|
| R08 | `reward_screen.gd:141` Esc가 `_close_and_dismiss(true)`(처음 자리로) | 잡힘 `0 errors \| 3 failures` | `test_fp_reward_flow.test_r08_esc_keeps_the_board_where_the_run_ended`(실제 Esc 뒤 IDLE · 그려진 보코 = 시작 칸) |
| R09 | `reward_screen.gd:651` 「다음으로」가 `leave_stage(HUB)` | 잡힘 `2 errors \| 2 failures` | `test_r09_next_opens_the_next_stage_of_the_mission`(실제 클릭 → HUB) · `test_rb10_*`(마지막 Enter 목적지) |
| R10 | `reward_screen.gd:403` 끈기 줄 n = XP 합계 | 잡힘 `2 failures` | `test_reward_screen.test_r10_persistence_line_draws_the_persistence_value`(그려진 글) |
| R11 | `reward_screen.gd:334` `used <= par` → `<` | 잡힘 `2 failures` | `test_r11_check_mark_at_par_and_not_above`(Blocks/Ok 노드) |
| R12 | `reward_screen.gd:514` `level_after <= level_before` → `<` | 잡힘 `2 failures` | `test_r12_level_line_only_on_level_up`(Level 노드·글) |
| R13 | `mission_panel.gd:277` 최고 기록 별 `i <= best` | 잡힘 `2 failures` | `test_mission_panel.test_r13_best_row_draws_best_stars`(칠한 별 그림 수) |
| R14 | `mission_panel.gd:394` 「시작!」 = 오퍼의 다음 스테이지 | 잡힘 `1 failures` | `test_r14_start_enters_the_stage_the_panel_shows`(WORLD_MAP 모달 · 실제 클릭 → 열린 퍼즐 stage_id) |
| R15 | `mission_panel.gd:271` 코인 칸에 XP 값 | 잡힘 `1 failures` | `test_r15_preview_draws_coins_and_xp_text`(그려진 글) |
| R17 | `coach_overlay.gd:119` `_next.visible = true`(모든 단계) | 잡힘 `9 failures` | `test_fp_coach_keyboard.test_r17_next_button_only_on_tap_steps` · `test_rb01_keyboard_only_follows_target_steps`(초점이 [다음]으로) · `test_rb09_*` |
| R18 | `coach_overlay.gd:473` 움직임 줄이기에도 빛 트윈 | 잡힘 `2 failures` | `test_r18_reduce_motion_keeps_the_glow_still`(빛 세기 0.8 s 표본 · 트윈) |
| R30 | `reward_screen.gd:426` 정의가 있는 꾸미기 카드 안 그림 | 잡힘 `1 errors \| 2 failures` | `test_reward_screen.test_r30_defined_cosmetic_card_is_drawn`(W1 `cos_hat_leaf` 카드 · 이름 글) |

- R-β 기준 줄(a6f300a)과 다른 곳: 보상 133 → 141 · 623 → 651 · 375 → 403 · 306 → 334 · 486 → 514 · 398 → 426, 미션 238 → 277 · 355 → 394 · 232 → 271,
  코치 79 → 119 · 251 → 473(P4-I2 고침 + 이번 단계 코드가 앞에 들어옴 — 바이트는 같음).
- 첫 회(추가 지시 2 전, `m1`·`m2`)도 같은 11/11. R18 첫 회는 시험이 표본마다 단언해 실패 줄이 쌓여 로그가 수백 MB — 단언을 한 번으로 고침(`ad4c2e3`, 잡는 뜻 같음).

## 5. 실제로 돌린 명령과 결과

| 때 | 명령 | 결과 |
|---|---|---|
| 시작 | `git merge-base --is-ancestor e6aa807 HEAD` | 참 |
| 기준 | `rt.sh base_fp` = `test_{coach_tutorial,reward_screen,mission_panel}` | `17 \| 0 failures` |
| RB 재현 | `rt.sh repro_coach` = `test_fp_coach_keyboard.gd`(고치기 전 제품) | `12 test cases \| 1 errors \| 44 failures` — 실패 9(위 표) · 통과 3(R17·R18·RB-03 둘째 = 지금 코드가 맞는 쪽) |
| 고친 뒤 | `rt.sh fix_coach3/4` = `test_fp_coach_keyboard` + `test_coach_tutorial` | `13 \| 0` · `5 \| 0` |
| RB-03 뒤따름 | `rt.sh broad1` = unit·integration·module·scenario·performance 전부(코치 고친 뒤) | `1413 test cases \| 4 errors \| 39 failures` — 실패 시험 9(§2.1) |
| 보상·미션 재현 | `repro_reward`(옛 보상 화면·옛 퍼즐 화면 타이머) · `repro_mp`(옛 미션 패널) | `8 \| 2 errors \| 4 failures`(RB-10 · N-FP03 · CR-I1-1 둘) · `8 \| 2 failures`(RB-08) |
| 고친 뒤 | `fix_reward3` · `fix_all1/2` = `test_fp_*` + 보상·미션·코치 + `test_puzzle_{layout,screen_controls}` + `tests/integration/coding` | `8 \| 0` · `73 \| 0`(CR_I1_1 A=2975 B=2975) |
| 추가 지시 2 재현·고침 | `repro_gem` → `fix_gem4`(+ `tests/unit/presentation/{puzzle,procedural}` · `tests/performance`) · `uxa07`(「다음 스테이지」) → `uxa07b` · `mp2` | `2 \| 6 failures` → `49 \| 0` · `ko core.ui.reward.next 7 chars > 6` → `24 \| 0` · `8 \| 0` |
| N-FP07 | `nbc_repro` → `nbc_fix`(+ 코치 둘) · `ap_run.sh`(p3_shell 직접 — 임시 카드 걸음) | `1 \| 1 failures`(37줄) → `19 \| 0` · `DONE plan=p3_shell steps=11/11 findings=0` |
| FT 요청 검증 | `ft2`(병합 main 그대로) · `ft3`(CR-FP2·3 임시 적용 — 되돌림) | `21 \| 5 failures`(H05 · p3_shell) · H05 통과 + p3_shell은 N-FP07 고친 뒤 위 직접 실행으로 통과 |
| 변이 | `runmut.sh final R08 … R30`(지금 코드 `4d55973`) | 11/11 잡힘(§4) |
| **CI** | `tools/ci/run_ci.sh --phase 4`(깨끗한 트리 `ec4b27b`) | run **`20261208T171306Z-ec4b27b-3tjb`** · `CI_VERDICT RESULT: FAIL failed_checks=3` = V2·V5(C6 실패 시험 2 — **둘 다 FT 소유, RB-03 뒤 본 기록 준비 대기: CR-FP2 `test_uxh_check` H05 · CR-FP3 `test_auto_p4_01` p3_shell — 두 요청 모두 위에서 검증**) · R3 `not_executed=9 failed=0`(창 모드 9뿐) · C6 `1458 test cases \| 0 errors \| 5 failures`(그 둘) · `required_tests.json` failed 0 · missing 0 · C6 `PENDING` 0 · PI·L1·T1·M3·M6·S1 등 PASS · R4 656 |
| 문서 | R1 `run_all.py` · R2 `run_all.py` | 0(`R1 ALL PASS` 192) · 0(추적 파일 바뀜 없음) — 처음 R1이 아직 BRIEF에 없는 결정 번호를 잡아 메모 문구를 "추가 지시 2"로 |
| LK-T02 예열 없이 | 임시 사본(커밋 안 함 — 예열 줄만 지우고 앞에 "성공 직후 셸 닫기" 시험) | 새 코드: `8 \| 0` · `LK_T02 objects=[3710 × 10]` / 옛 코드도 이 순서에선 통과(`3711 × 10` — 타이머가 측정 전에 풀림: 흔들림은 CI 순서·부하에 기댐) → 결정적 재현은 위 A/B 시험. **예열(`_warm_up`)은 이제 지울 수 있다** → CR-FP4(FT) |

## 6. 변경 요청 · 결정 요청

| # | 대상 | 무엇 | 제안 |
|---|---|---|---|
| CR-FP1 | UI_UX_SPEC §5.12(FD) | N-FP01 작은 구멍 · RB-01 코치 키보드(초점 · Tab · Esc = 코치 닫기) · RB-09 대상 없는 말풍선 자리 | §5.12 코치 마크 문단에 세 문장 |
| CR-FP2 | `tests/unit/tools/test_uxh_check.gd`(FT) | H05 `_open_session`이 첫 진입 기록 없이 W1 s03·s05·s10·s12 세션을 연다 — RB-03 뒤 새 블록 카드가 뜸 | `_open_session` 첫 줄에 `_p.mark_stage_guides_seen(stage_id)`(P4Shell이 이미 가진 도우미) |
| CR-FP3 | `tools/development/auto_playcheck/p4_plans.gd` `p3_shell`(FT) | 견본 퍼즐을 여는 첫 저장에 본 블록이 없어 새 블록 카드가 뜸(제품이 맞다) | `open_puzzle` 다음에 `w1_full`과 같은 걸음 `{"id": "new_block_ok", "do": "click", "target": "Box/Ok", "expect": {"not_visible": "NewBlockCard"}}`(걸음 수 10 → 11 — `test_auto_p4_01` 기대 `steps=10/10`도 함께) |
| CR-FP4 | `tests/integration/scene/test_scene_transition_leaks.gd`(FT) | CR-I1-1 고침으로 LK-T02 예열(`_warm_up` · `WARMUP_MARGIN_MS`)이 필요 없음 | 예열 줄·설명 지우기(판정 불변) |
| CR-FP5 | WF-09 · UI_UX_SPEC §6.12(FD) | RB-10 Enter·Space 0.5 s 지킴이 · N-FP03 바탕 누름 | WF-09 입력 줄: "Enter·Space도 열린 지 0.5 s 안은 무시, 그 뒤 연출 중이면 연출 끝내기" |
| CR-FP6 | `presentation/procedural/lowpoly_puzzle.gd`(FH) | N-FP08 — 퍼즐 쪽 색 나누기 대신 | 보석 부분 생성기(둥지 · 결정 · 손 말풍선)를 따로 — 나오면 `EntityView._build_gem`이 그것을 쓴다 |
| CR-FP7 | WF-09 · UI_UX_SPEC §6.12 · §9.4(FD) | CR-FH-2: 보상 주 행동 ko 문구 · "n개까지" | 정본 문구 = 「다음으로」(Q-FP1 결정에 따라) · 별 기준 "블록 {n}개까지" · §9.4 표에 "기준 이하 → n개까지" 한 줄 |
| **Q-FP1** | Queen | CR-FH-2 「다음 스테이지」는 7자 — 버튼 ko 상한 6(UI_UX_SPEC §1.3 · `text_limits.json` 버튼 범주)을 넘어 UX-A07이 실패한다(`uxa07` 실측). 판정을 약하게 하지 않으려고 「다음으로」(4자 — "단계"·"스테이지" 섞임 없음, 「🏝 섬으로」와 같은 꼴)로 했다 | 「다음으로」 그대로 / 「다음 스테이지」를 원하면 버튼 상한 또는 보상 단추 범주를 정본에서 정함(FD·FT) |
