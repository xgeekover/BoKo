# Phase 4 메모 — P4-FH 단계 6 수정(허브·메뉴 화면) (작업자 메모, 정본 아님)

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
| 9 | CR-I1-2 문장 키 정본 이름(D-087 — Queen 추가 배정) | 옛 이름 grep: 코드 2파일 · 카탈로그 4파일 · 시험 3파일 | `core.ui.status.unlock.<type>` 9키 → `core.unlock.<type>`(`WorldMapModel.UNLOCK_KEY_PREFIX`) · `core.ui.status.hub_{find_npc,talk,use,controls,mission_progress}` 5키 → `core.ui.hub.*`(`ExploreHud` 상수) · 이번 새 키 = `core.ui.status.find_board`(§2 — N-FH-06) | UX-A07(`test_puzzle_translation_keys`) · 옛 이름 grep 0 |
| 8 | R33·R34 제품 확인 | 재현 안 됨 — 지금 값 타일 Compact 160×168 · 이름표 156×128(실제 W1+W2 Compact·Regular × ko·en 모든 사각형 ≥ 64) | 없음(검출기 판별력은 P4-FT) | `test_stage_tiles_are_big_enough_in_every_layout` · `test_island_tags_are_big_enough…` |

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

(§3 표는 변이 실행 뒤 채움)

## 4. 실제로 돌린 명령

(끝에 채움)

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
| CR-FH-5 | 코인 겉모습(GAME_DESIGN §4.2.3 "길 바닥에 붙어 빙글 도는 납작한 원판") | 지금 `piece_coin`은 0.32 m 높이에 세워 떠 있다(R2-013 짝의 동전 쪽) — RB-14 범위 밖이라 고치지 않음 | 다음 라운드 결정(보드 수집 연출과 함께 — FP) |

## 7. 보고(끝에 채움)
