# Phase 4 메모 — P4-FH 단계 6 수정(허브·메뉴 화면) (작업자 메모, 정본 아님)

> **병합 가능 지점(12-11 지시 뒤) = `81509c5`** — 끝 run `20261211T092720Z-81509c5-90am`(headless `--phase 4`, 깨끗한 트리: C6 `1467 test cases | 0 errors | 0 failures | 0 orphans` · 필수 645 실행·통과 · PENDING 0 · V1~V12·PI·L1·T1·M1~M7·S1·R1·R2·R4·R5·G1 PASS · R3 `not_executed=9` = 창 모드 9뿐(headless 실행이라)) · 창 모드 UX-A03·IT-LO-08 = 통과(§0). 그 전 지점(D-087까지) = `7d98abf`.

## 0. 게이트 직전 결함(Queen 12-11 지시 — 결정 번호는 BRIEF에서 Queen이 매김)(월드맵 이름표·스테이지 타일, 의사 로캘 xx) · 2026-12-11

- 지시: Queen(12-11, 게이트 직전). main `e2510b8`로 ff. **화면 잠금 풀림**(ioreg `CGSSessionScreenIsLocked` 없음 — 시작·끝 확인). 창 모드 = `tools/ci/run_tests.sh --windowed`(caffeinate, 격리 HOME) — 두 suite만.
- **재현(main 그대로, 창 모드)**: UX-A03 `test_no_clipping_or_overlap_matrix` 실패 504줄 · IT-LO-08 `test_pseudo_locale_xx_no_overflow` 실패 6줄. 504줄 전체(`BOKO_UI_DEBUG=1`)를 나눔:
  **모두 xx**(ko·en 0) · 화면 = 월드맵 이름표 이름 3줄 204 · 스테이지 타일 제목 3줄 264 · 월드맵 카드(xx 크게 Compact)의 「들어가기」·진행 글 화면 밖 36. **퍼즐·코치 실패 줄 0**
  (퍼즐 xx 줄은 D-059 보고 줄 그대로 — 실패 아님). IT-LO-08 6줄 = 이름표 4 · s03 타일 제목 2.
- **headless로도 재현**(`test_fh_menus` 두 시험에 xx·1920×1080@1.25·글자 크게·"넘쳐 그려짐" 검사를 더함): 같은 꼴 + **진짜 언어 결함 하나 더** — 쉬는 중(미등록) 섬 이름표 이름
  `core.module.resting.title` en "This island is resting right now"가 Compact에서 en으로도 3줄(2줄만 보임) · s12 「Challenge」 글이 Compact 160 타일보다 넓어 타일 밖으로(en).
- **고침**(기준·보고 줄 그대로, 말줄임 없음):
  - 월드맵 이름표: 폭 = 칸 폭(− 16)에 맞춰 넓힘(기본 156/220 ~ `TAG_MAX_W` 300) · 이름 = `AutoFit.fit_wrapped_label`(새 — 2줄 안, 100 → 85 %) · Compact 한 쪽 섬
    `PAGE_SIZE_COMPACT` 4(칸 ≥ 256 — 정본 "한 쪽 최대 6개" 안, 넘으면 ◀▶) · 쉬는 중 섬 이름표·카드 이름 = 짧은 `core.ui.map.resting_name`("쉬는 섬" · "Resting island" —
    쉬는 중 제목·본문은 카드 상태 줄에 그대로).
  - 카드: Compact 폭 880 → 1184(넓을수록 줄바꿈이 줄어 낮다) · 이름 = 줄바꿈 + 맞춤(2줄, `CARD_NAME_MAX_W` 300) · 그래도 카드가 이름표 줄까지 높아지면 이름표 줄·3D 섬 줄을
    그만큼 위로(`_relayout_band` — 위 막대 아래까지, 보통 카드는 0).
  - 스테이지 타일: 제목 줄 제한 없음(캡션 22 px는 더 못 줄임) · 「도전」 = 번호 아래 제 줄(줄바꿈) · 타일 높이 = 기본 이상 + 안 내용 최소 높이(`_fit_tile` — 넘쳐 그려지지 않음).
- **WF-03 판단(이름표를 짧게 보여도 되는가)**: 안 된다 — WF-03 섬 이름표 행 "잠김이면 이름 대신 '???'는 쓰지 않고 **이름 그대로**(기대감)", 해금 조건 칩·카드는 고른 섬
  하나만 보여 주므로 고르지 않은 섬의 이름은 이름표가 유일한 자리. 그래서 말줄임(`ellipsis_by_design`)을 쓰지 않고 다 보이게 했다(N-FH-07).
- **확인**: 창 모드 다시 — UX-A03 `PASSED`(4 min 17 s) · IT-LO-08 포함 `test_shell_windowed` 4/4 `PASSED`(`build/scratch/FH/runs/w_fix1.log`) · headless `test_fh_menus` 14 ·
  `test_{world_map,stage_select}_screen` · UX-A07 · `test_menu_p4` 통과 · 변이(이번 고침 되돌림 4 + R01·R02·R03·R33·R34·X-CRI26 다시) **10/10 잡힘**(§3 끝).
  `--phase 4` = 위 머리 줄. 창 모드 CI 전체(`--windowed`)는 돌리지 않음(지시 — 게이트는 Queen).

> 지시: Queen → P4-FH(2026-12-09). 기준 커밋 `e6aa807`(`git merge-base --is-ancestor e6aa807 HEAD` 참 — 시작 때 작업 트리 깨끗). 계획 ID 새로 없음.
> 읽은 것: `PHASE4_STEP6_BRIEF.md` 전체(§1 원칙 · §2 D-086 표 · §3.3 범위·소유 · §4) · `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE4_REVIEW.md` R-β(변이 표 · RB-04·06·07·08·11·14)
> · R-α RA-08 · `docs/_shared/BRIEF.md` D-086 · `PHASE4_NOTES_{U,H,W,I2}.md`(N-I2-08 · CR-I2-6) · UI_UX_SPEC §8·§9.4·WF-03·WF-04·WF-05·WF-11 · GAME_DESIGN §4.2.3·§7.5(R2-013)
> · DATA_MODEL §8.3. R-β 변이 정의 원본 = Queen 스크래치 `p4review/muts.json`(같은 뜻으로 지금 코드에 다시 넣음 — §3). 임시 파일 = `build/scratch/FH/`.

## 1. 진행

| # | 일 | 재현(고치기 전 실패) | 고침 | 통과 시험 |
|---|---|---|---|---|
| 1 | RB-07 월드맵 Tab | Tab이 다음 이름표로 가며 W2를 고름(`["Tag_robo_factory", "Enter", "Back", …]` — 「스테이지」에 못 닿음) | 이름표 줄 = Tab 정지점 하나(고른 이름표만 FOCUS_ALL, 나머지 FOCUS_CLICK) · 이름표에서 ←→ = 섬 고르기(초점 따라감) | `test_fh_menus::test_keyboard_only_reaches_the_selected_island_buttons_and_arrows_pick_islands` |
| 2 | CR-I2-6 Compact 카드가 이름표를 덮음 | Compact **모든** 조합에서 겹침(카드 위 393~482 < 이름표 아래 502 — W2만이 아니었다) | Compact 이름표 줄 0.52 → 0.40 · 3D 섬 줄 0.42 → 0.30(`WorldMap3D.set_screen_y`) · 카드 위아래 여백 24 → 16 · 줄 간격 16 → 8 | `test_island_tags_are_big_enough_and_never_under_the_card`(Compact·Regular × 글자 보통·크게 × ko·en × 모든 섬 선택 × 쉬는 중·조건 2줄) · `test_compact_island_row_moves_up_with_the_tags` |
| 3 | RB-04 클릭 말하기 | 루미를 실제 클릭 → 대화 없음 · 먼 NPC 클릭 → 안내 없음 · 말풍선 클릭 → 대화 없음 | 허브 `_unhandled_input` 왼쪽 클릭 → 카메라 시선 물리 질의(LAYER_NPC·LAYER_INTERACT) → 거리 안 = `PlayerController.interact_with`(E와 같은 길), 밖 = 토스트 `core.ui.toast.hub_go_closer` · HUD 말풍선 클릭 = `use_target` | `test_fh_hub::test_clicking_a_near_npc_talks_to_it` · `…_far_npc_says_go_closer` · `…_prompt_bubble_talks_to_the_focused_npc` |
| 4 | RA-08 잠긴 미션 진행 | 미션 unlock(xp ≥ 100000) 미충족인데 s03 완료 → 저장 기록 `accepted`(current s04) | `MissionService.on_stage_completed`: `mission_state == locked`면 쓰지 않음 | `test_fh_hub::test_stage_completion_does_not_advance_a_locked_mission` |
| 5 | RB-11 아이 말 사전 | 추적 카드 "1 / 2 단계" · 새 미션 없어도 "! 표시 친구를 찾아봐" | 내 소유 문장만 — §2 표 | `test_tracker_card_draws_done_over_total` · `test_tracker_card_without_new_missions_points_to_the_board` |
| 6 | RB-14 보석 차별 요소 | (아래 §1.2) | `piece_gem` = 덤불(짝수)·받침대(홀수)에 박힌 결정 + 손 아이콘 말풍선(엇갈린 두 장) | `test_lowpoly_generators::test_gem_sits_in_a_bush_or_pedestal_under_a_hand_cue` |
| 7 | RB-06 고대비 | — | **코드 변경 없음**(D-086: P6 · 설정 숨김 유지 — N-U04 그대로). 검출기 "판정 불가" 보고는 P4-FT | — |
| 8 | R33·R34 제품 확인 | 재현 안 됨 — 지금 값 타일 Compact 160×168 · 이름표 156×128(실제 W1+W2 Compact·Regular × ko·en 모든 사각형 ≥ 64) | 없음(검출기 판별력은 P4-FT) | `test_stage_tiles_are_big_enough_in_every_layout` · `test_island_tags_are_big_enough…` |
| 9 | CR-I1-2 문장 키 정본 이름(D-087 — Queen 추가 배정) | 옛 이름 grep: 코드 2파일 · 카탈로그 4파일 · 시험 3파일 | `core.ui.status.unlock.<type>` 9키 → `core.unlock.<type>`(`WorldMapModel.UNLOCK_KEY_PREFIX`) · `core.ui.status.hub_{find_npc,talk,use,controls,mission_progress}` 5키 → `core.ui.hub.*`(`ExploreHud` 상수) · 이번 새 키 = `core.ui.status.find_board`(§2 — N-FH-06) | UX-A07(`test_puzzle_translation_keys`) · 옛 이름 grep 0 |

### 1.1 RB-04 세부
- 대상 고르기 = 카메라 시선의 **첫** NPC 몸(StaticBody3D, 부모 NpcView) 또는 상호작용 영역(Interactable — 게시판·정거장 포함). 지형·소품(LAYER_WORLD)은 보지 않는다
  (집 뒤 NPC를 눌러도 거리 안이면 말한다 — 거리 1.6 m 안이라 가려질 일이 드묾).
- 거리 = `PlayerController.can_reach`: InteractionArea와 같은 수평 거리 ≤ `INTERACT_DISTANCE`·높이 차 ≤ 1.5, **정면 각도는 보지 않음**(직접 고른 대상) — 말할 때 보코가 그쪽으로 돈다.
- 무시: 대화·컷신 중(busy) · 입력 문맥이 탐험이 아님(미션 패널 등 모달) · 플레이어 입력 꺼짐 · 트리 일시정지(허브 PAUSABLE). 먼 대상 토스트는 2.5 s에 한 번(연타 쌓임 방지).
- 말풍선(PanelContainer) = MOUSE_FILTER_STOP + 손가락 커서. 누를 것 판정(UiCheck)에는 들지 않는다(초점 없음 — 키보드는 E). 260×64 ≥ 64.

### 1.2 RB-14 세부
- 생성기·자산 키(내 소유)만: `LowPolyPuzzle.piece_gem`(자산 키 `core.mesh.piece_gem`·`core.visual.gem` 그대로 — 새 키 없음, 예산 표 `budgets.json`도 그대로)에
  둥지 + 손 말풍선을 함께 그린다 → **보드 엔티티 코드(`entity_view.gd` — P4-FP 소유)를 고치지 않아도 보드에 바로 보인다**. 결정 자리(0.24~0.6 m)는 그대로, 둥지가
  아래 반(가장 넓은 곳 0.38 m까지 — `NEST_TOP` 0.4)을 감싼다. 삼각형: 덤불 330 · 받침대 246(≤ puzzle_entity 400).
- 손 말풍선 = 세운 둥근 판(테두리 + 바탕 + 꼬리) + 손바닥·손가락 4·엄지, 앞뒤 두 면 × 엇갈린 두 장(XY·ZY) — 보드 카메라 Q/R 회전 네 쪽에서 보인다. 손 색 = 보코 코랄.
- 덤불/받침대 고르기 = variant 짝/홀(지금 보드는 variant 0 = 덤불 + 청록 결정 — W1 숲 섬에 맞음).
- 허브 쪽 보석: **없음**(W1 `hub.props` 자산 키에 보석 없음 — 같은 모양 적용 대상 없음).
- 남는 것(FP 요청 CR-FH-1): 지금 수집 연출은 `_body` 전체가 떠오르며 사라진다 → 덤불·말풍선도 함께 사라짐. 결정만 날아가게 하려면 보드 쪽에서 부분을 나눠야 함.

## 2. 아이 말 사전(RB-11 — 내 소유 문장만)

| 키 | 전 | 후 | 까닭 |
|---|---|---|---|
| `core.ui.hub.mission_progress`(옛 `core.ui.status.hub_mission_progress`) ko | `{n} / {m} 단계` | `스테이지 {n} / {m}` | 미션 패널 `스테이지 {n} / {total}`·월드맵 `스테이지 {done}/{total}`과 같게 — "단계"는 「한 단계」(Step) 버튼 말 |
| `core.ui.status.find_board`(새) | — | ko `게시판에서 스테이지를 골라 봐` · en `Pick a stage at the board` | 받을 새 미션(!)이 없을 때 추적 카드(길 안내 목표도 게시판) |
| `core.ui.toast.hub_go_closer`(새) | — | ko `가까이 가서 눌러 봐` · en `Walk closer, then click` | RB-04 먼 NPC 클릭 |
| `core.ui.mission.state.completed` | ko `완료` · en `Done` | ko `다 했어` · en `All done` | 월드맵 `다 했어!`·미션 패널 `core.ui.mission.done` `다 했어`와 같게 |
| `core.unlock.stages_completed_in_world`(옛 `core.ui.status.unlock.…`) ko | `{world}에서 {count}단계 해내면 열려!` | `{world}에서 스테이지 {count}개 해내면 열려!` | 같음 |
| `core.unlock.xp_at_least` ko | `경험치 {xp} 모으면 열려!` | `XP {xp} 모으면 열려!` | 보상 화면 `XP +{n}`(UI_UX_SPEC WF-09 "✨ XP")과 같게 |

## 3. 변이 표(판별력 완료 조건 — 같은 뜻을 지금 코드에 다시 넣음)

한 번에 하나: 바이트 한 곳만 바꿈(R-β `muts.json`의 old/new와 같은 뜻 — 줄 번호는 지금 코드) → 묶음 실행 → 원래 바이트로 되돌림(끝에 `git status` = 메모뿐).
묶음: **메뉴** = `test_fh_menus` + `test_{world_map,stage_select,first_run}_screen` + `test_settings_p4` + `test_menu_p4` · **허브** = `tests/integration/{explore,hooks}` · **생성기** = `tests/unit/presentation/procedural`.
도구 = `build/scratch/FH/{muts_fh.py,runmut.sh}`(git 무시), 결과 원자료 `build/scratch/FH/runs/mut_results.txt`·`mut_<ID>.log`. 커밋 `130eeee`(변이 = 그 위 작업 트리).

| # | 넣은 고장(지금 파일:줄) | R-β 결과 | 이번 | 잡은 시험 |
|---|---|---|---|---|
| R01 | `world_map_screen.gd:589` 고른 이름표 다시 누름 → 들어가지 않음 | 살아남음 | **잡힘** | `test_fh_menus::test_enter_key_on_the_selected_tag_enters_that_island`(실제 Enter) · `test_world_map_screen::test_mouse_click_on_an_unselected_tag_selects_without_entering`(P4-I2 — 둘째 클릭) |
| R02 | `world_map_screen.gd:426` 완료 섬 ✓ 표식 없음 | 살아남음 | **잡힘** | `test_completed_island_tag_draws_the_check_icon`(그려진 TextureRect 텍스처 = check.svg) |
| R03 | `world_map_screen.gd:482` 조건 줄 상한 무시 | 살아남음 | **잡힘** | `test_locked_card_draws_at_most_two_unlock_lines`(조건 3개 견본 → 그려진 줄 2) · `test_island_tags_are_big_enough_and_never_under_the_card`(3줄 카드가 이름표를 덮음) |
| R04 | `world_map_model.gd:104` 들어가 본 섬도 '새 섬' | 살아남음 | **잡힘** | `test_entered_island_is_not_new_again` |
| R05 | `stage_select_screen.gd:197` 별 최대 = 타일 수 | 살아남음 | **잡힘** | `test_star_total_label_counts_three_stars_per_stage`(그려진 `4/36`) |
| R06 | `stage_select_screen.gd:345` 누른 타일 stage_id 안 넘김 | 살아남음 | **잡힘** | `test_tile_of_a_later_mission_stage_starts_that_stage`(「시작!」 → 실제 퍼즐 경로 stage_id = s04) |
| R07 | `stage_select_screen.gd:350` 키보드 초점 잠긴 타일 안내 없음 | 살아남음 | **잡힘** | `test_keyboard_focus_on_a_locked_tile_draws_the_unlock_hint`(실제 → 키 · 그려진 안내 글) |
| R20 | `first_run_screen.gd:231` 별명 Enter = 건너뛰기 | 살아남음 | **잡힘** | `test_enter_in_the_nickname_field_saves_the_nickname`(실제 Enter) |
| R21 | `ui_manager.gd:51` 되돌리기 토스트 5 → 0.3 s | 살아남음 | **잡힘** | `test_language_undo_toast_lasts_five_seconds`(토스트 트윈 4.9 s 흘려도 있음 — 상수를 읽지 않음) |
| R22 | `world_hub_controller.gd:67` 진행 중도 '!' | 살아남음 | **잡힘** | `test_fh_hub::test_indicator_glyph_differs_for_new_in_progress_and_done` · `…_redraws_when_progress_changes_inside_the_hub`(그려진 Label3D 글자) |
| R23 | `world_hub_controller.gd:700` 진행 바뀌어도 다시 안 그림 | 살아남음 | **잡힘** | `test_indicator_redraws_when_progress_changes_inside_the_hub` |
| R26 | `explore_hud.gd:185` 추적 n = 전체 | 살아남음 | **잡힘** | `test_tracker_card_draws_done_over_total`(그려진 `스테이지 0 / 2`) |
| R33 | `stage_select_screen.gd:15` Compact 타일 56×56 | 살아남음 | **잡힘** | `test_stage_tiles_are_big_enough_in_every_layout`(실제 W1 Compact 사각형) |
| R34 | `world_map_screen.gd:31` Compact 이름표 56×56 | 살아남음 | **잡힘** | `test_island_tags_are_big_enough_and_never_under_the_card` |

**14/14 잡힘.** 대조(이번 고침을 되돌림 — 고침이 시험에 묶였는지): X-RB04 `world_hub_controller.gd:613` 클릭 처리 끔 → 잡힘(`test_clicking_a_near_npc_talks_to_it`·`…_far_npc_says_go_closer`) ·
X-RB07 `world_map_screen.gd:452` 모든 이름표 FOCUS_ALL → 잡힘(`test_keyboard_only_reaches…`) · X-CRI26 `world_map_screen.gd:26` Compact 이름표 줄 0.52 → 잡힘(`test_island_tags…`) ·
X-RA08 `mission_service.gd:130` 잠김 검사 지움 → 잡힘(`test_stage_completion_does_not_advance_a_locked_mission`) · X-RB14 `lowpoly_puzzle.gd:113` 손 말풍선 뺌 → 잡힘(`test_gem_sits_in…`) — **5/5**.

**12-11 지시 뒤 다시(2026-12-11)**: R01 `:642` · R02 `:478` · R03 `:535` · R33 `stage_select_screen.gd:18` · R34 `:37` → 잡힘(같은 시험) · X-CRI26 `:32`(Compact 이름표 줄 0.52) → 잡힘
(이제 `test_compact_island_row_moves_up_with_the_tags` — 카드에 닿으면 줄을 올리는 안전망이 생겨 겹침 시험 대신 섬 줄 자리 단언이 잡는다) · 이번 고침 되돌림 4:
X-D090-name `:320` 이름 맞춤 안 함 → 잡힘(`test_island_tags…` — 맞춤 meta) · X-D090-width `:337` 이름표 폭 고정 → 잡힘 · X-D090-band `:768` 줄 올림 끔 → 잡힘 ·
X-D090-tile `stage_select_screen.gd:333` 타일 높이 고정 → 잡힘(`test_stage_tiles…`) — **10/10**.

## 4. 실제로 돌린 명령

| 명령 | 결과 |
|---|---|
| `tools/ci/run_tests.sh --add res://tests/integration/ui/test_fh_menus.gd`(고치기 전) | 12 testcase · 실패 17(RB-07 경로 `["Tag_robo_factory", …]` · CR-I2-6 Compact 조합 전부 겹침 · 견본 문제 1 고침) |
| 같은 suite(고친 뒤) | 13 · 실패 0 |
| `--add res://tests/integration/explore/test_fh_hub.gd`(고치기 전 — 상수만 더함) | 8 · 실패 12(R22·R23은 이미 통과 = 제품 정상 · RB-04 셋 · RA-08 · RB-11 둘 · 진행 글 "단계") |
| 같은 suite(고친 뒤) | 8 · 실패 0 |
| 넓은 묶음 `tests/integration/{ui,explore,hooks,app,scene,stage,localization}` + `tests/unit/{presentation,application}` + `test_uxh_check` + `test_module_registry_flow` + `test_hook_host`(커밋 `aa6772d2`) | **606 testcase · 0 errors · 0 failures** |
| 키 이름·보석 뒤 `test_fh_*` · `test_{world_map,stage_select}_screen` · UX-A07 `test_puzzle_translation_keys` · `tests/integration/localization` · `tests/unit/{presentation/procedural,localization}` | 79 · 실패 0(보석 시험 첫 실행 = 시험 쪽 타입 오류 1 고침) |
| 옛 생성기 + 보석 시험(재현) | 실패 12(둥지·손 말풍선 없음) → 새 생성기 통과 · 삼각형 덤불 330 · 받침대 246 |
| 변이 19개(§3) `build/scratch/FH/runmut.sh …` | 19/19 잡힘 · 끝에 작업 트리 = 메모뿐 |
| 옛 키 이름 grep(`ui\.status\.unlock` · `ui\.status\.hub_` — core·presentation·localization·tests·tools·modules) | 0 |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py` | 둘 다 종료 0(R1 `checks=192 findings=0`) · R2 산출물 바뀐 것 없음 |
| `tools/ci/run_ci.sh --phase 4`(커밋 `7d98abf`, 깨끗한 트리) | **`20261208T163124Z-7d98abf-cmdb`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 `not_executed=9 failed=0`(창 모드 9뿐 — 화면 잠김)** · C6 `1422 test cases \| 0 errors \| 0 failures \| 0 orphans`(996.5 s) · R1 `required=645 missing=0 failed=0` · C6 로그 `PENDING` 0 · V1~V11·PI·L1·T1·M1~M7·S1·R1·R2·R4·R5·G1 PASS |

## 5. 정본과 다르게 한 곳 · 내가 정한 것 (N-FH)

- **N-FH-01** 월드맵 Compact 배치 값(UI_UX_SPEC·WF-03에 수치 없음): 이름표 줄 위 = 화면 높이 0.40(Regular 0.52 그대로) · 3D 섬 줄 = 0.30(Regular 0.42) ·
  카드 위아래 안쪽 여백 16(테마 24) · 카드 줄 간격 8(16). 「들어가기」 280×88·카드 폭 880은 그대로.
- **N-FH-02** 월드맵 키보드: 이름표 줄 = Tab 정지점 하나 + ←→ 고르기(WF-03 "←→ 섬 선택, Enter 들어가기, Tab으로 상단 버튼" 글자 그대로). ↑↓는 Godot 기본(가까운 카드
  단추·위 막대). 마우스 한 번 누름 = 고르기만(N-I2-08)은 그대로.
- **N-FH-03** 클릭 말하기 거리 판정에 정면 ±60°를 넣지 않음(§1.1) — WF-04 "NPC를 직접 클릭해도 됨"을 "그 NPC를 골랐다"로 읽음.
- **N-FH-04** 추적 카드 "! 친구" 문장은 받을 새 미션이 있을 때만 — 없으면 게시판 안내(WF-04 표의 "진행 중 미션이 없으면 ! NPC를 찾아보라는 카드"를 좁힘: 그 NPC가 없을 때).
- **N-FH-06** RB-11 새 안내 키 이름 = `core.ui.status.find_board`(정본 한 줄 안내 범주 `core.ui.status.*` — `text_limits.json` 그대로 받음). 짝인 `core.ui.hub.find_npc`와
  같은 꼴(`core.ui.hub.find_board`)로 두려면 `text_limits.json` 한 줄 안내 행의 `core\.ui\.hub\.(find_npc|…)`에 `find_board`를 더해야 하는데(P4-FT 소유 —
  넓은 `^core\.ui\.hub\.`는 단추 상한을 풀어 금지) 이번 끝 조건(UX-A07 그대로 통과)을 남의 파일에 걸지 않으려고 피했다. 바꿀지는 CR-FH-6.
- **N-FH-07**(12-11 지시) 월드맵 Compact 한 쪽 섬 4개(정본 최대 6 안) · 이름표 폭은 칸에 맞춰 300까지 · 카드 Compact 폭 1184 · 쉬는 중 섬 이름 = `core.ui.map.resting_name` ·
  카드가 이름표 줄에 닿으면 이름표·섬 줄을 올림 · 스테이지 타일 높이는 내용에 맞춰 늘어남(WF-05 200×200·160×168은 최소) — UI_UX_SPEC WF-03·WF-05 수치에 없는 것(CR-FH-8).
- **N-FH-05** RA-08: 정본 §8.3 상태 기계 그대로(잠긴 미션은 스테이지 완료로 건너뛰지 않음). 조건이 나중에 채워질 때 그 미션의 스테이지가 이미 다 완료면 수락 뒤 다음 스테이지
  성공 때 completed(지금 W1은 미션 unlock이 모두 null이라 해당 없음 — P5 월드 데이터에서 다시 볼 것).

## 6. 변경 요청 · Queen 결정 요청

| # | 대상(소유) | 무엇 | 제안 |
|---|---|---|---|
| CR-FH-1 | 보드 엔티티 `presentation/puzzle/entity_view.gd`(P4-FP) | RB-14 보석이 이제 둥지 + 손 말풍선을 함께 그린다(생성기 한 메시). 수집 연출(`tween_collect`)이 `_body` 전체를 올려 사라지게 해 덤불·받침대도 함께 사라진다 | 원하면 다음 라운드에 생성기를 결정·둥지·말풍선 셋으로 나눠 줄 수 있다(새 생성기 = `tests/performance/budgets.json` 행 + `tools/development/asset_check.gd` 표 — 소유자 필요) — 지금은 그대로 두어도 차별 요소는 보인다 |
| CR-FH-2 | 문장 `localization/{ko,en}/{reward,mission}.json`(P4-FP) | RB-11 남은 것: 보상 「다음 단계」(`core.ui.reward.next`) → 「다음 스테이지」 · "블록 {n}개 **이하**"(`core.ui.banner.reward_star_blocks`·`reward_star_both`·`mission_challenge`) → "블록 {n}개까지" | 버튼 글자 수(ko ≤ 6)는 「다음 스테이지」 6자 |
| CR-FH-3 | UI_UX_SPEC(P4-FD) | WF-03 키보드 줄에 "이름표 줄은 Tab 정지점 하나(고른 섬)" · WF-04 상호작용 말풍선 행에 "멀면 토스트 `core.ui.toast.hub_go_closer` — 클릭 이동은 P6" · WF-04 추적 카드 행에 `core.ui.status.find_board` · §9.4 표에 "스테이지(Stage) = 스테이지(‘단계’ 아님 — 한 단계 = Step)"·"XP = XP" 두 줄 | N-FH-01~04 |
| CR-FH-4 | GAME_DESIGN(P4-FD) | §4.2.3 보석 행: "덤불(숲 섬)·받침대(그 밖)" variant 규칙 · 손 말풍선 = 엇갈린 두 장(네 쪽에서 보임) | §1.2 |
| CR-FH-6 | `tools/development/text_limits.json`(P4-FT) · UI_UX_SPEC §1.3(P4-FD) | (선택) 추적 카드 게시판 안내 키를 `core.ui.hub.find_board`로 맞추려면 한 줄 안내 행 alternation에 `find_board` | 지금은 `core.ui.status.find_board`(N-FH-06) — 바꾸면 카탈로그·`ExploreHud.KEY_FIND_BOARD` 한 줄씩(FH) |
| CR-FH-7 | 미션 패널 `presentation/hud/mission_panel.gd`(P4-FP) | RB-08(단계 6 브리프 §3.3 제목에 FH 몫으로 적혔지만 파일은 FP 소유 — FP 목록 §3.2에는 없음): 「시작!」이 비활성(잠긴 오퍼·다음 스테이지 없음)이면 초점이 없어 Tab이 아무 일도 안 함 | 시작 비활성이면 `_ready`에서 「나중에」에 초점 + 실제 Tab 키 시험 — FP 또는 Queen 배정 |
| CR-FH-8 | UI_UX_SPEC WF-03·WF-05(FD — 다음 정본 동기화) | N-FH-07의 배치 규칙 문장(Compact 한 쪽 4 · 이름표 폭 · 카드 폭 · 이름표 줄 올림 · 타일 높이 = 최소) · 새 키 `core.ui.map.resting_name` | 12-11 지시 |
| CR-FH-5 | 코인 겉모습(GAME_DESIGN §4.2.3 "길 바닥에 붙어 빙글 도는 납작한 원판") | 지금 `piece_coin`은 0.32 m 높이에 세워 떠 있다(R2-013 짝의 동전 쪽) — RB-14 범위 밖이라 고치지 않음 | 다음 라운드 결정(보드 수집 연출과 함께 — FP) |

## 7. 끝 조건(브리프 §4)

- 깨끗한 트리 `--phase 4` 실패 0(C6) · PENDING 0 · 필수 645 실행·통과 · M1~M7·S1 PASS · 남은 FAIL = R3 창 모드 9(P4-I2와 같은 꼴 — 창 실행 대기) → **충족**.
- 내 몫 변이 14/14 잡힘(§3) · 지적마다 재현 → 고침 → 통과(§1 — R33·R34 제품 문제는 재현 안 됨, RB-06은 결정대로 코드 없음).
- 병합 가능 지점 = **`7d98abf`**(이 뒤 커밋은 이 메모뿐). main `d0d1b3b`(P4-FD 병합 + D-087) 병합해 둠.
