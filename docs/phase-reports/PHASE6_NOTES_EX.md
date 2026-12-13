# Phase 6 메모 — P6-EX 단계 1b (탐험: 클릭 이동 · 바람방울 · 길 곡선 · 미션 컷신 · 👕 · 허브 보코) (작업자 메모, 정본 아님)

> 지시: Queen → P6-EX(2026-12-13). 읽은 것: `PHASE6_STEP1_BRIEF.md` 1·2·3.8·5절, `PHASE4_STEP2_BRIEF.md` 2·3절(공통 규칙 — P4 → P6),
> 단계 1a 메모 PR·T·SN·AR·AX·C, 정본 DATA_MODEL v0.7.15 §8.2.2 · GAME_DESIGN v0.4.10 §4.1.5·§7 · UI_UX_SPEC(WF-04 · §2.1 "P6 새 화면" 표) ·
> TEST_PLAN v0.7.23 IT-SL-14 · MODULE_SYSTEM §3.4.11 끝 "P6 새 선택 필드" 표(런타임 `REF_MARKER_MISSING`) · §6.2(미션 컷신 "수락 직후 / 완료 직후").
> 기준 커밋 `7c5b5aa`(처음 HEAD = `d0596e4` → `git merge --ff-only main` → `git merge-base --is-ancestor 7c5b5aa HEAD` 참).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree를 `7c5b5aa`로 앞당김, 작업 트리 깨끗 |
| A. 바람방울(표시 · 줍기 · HUD 수 · 없는 마커 · 소리) | 완료 | `presentation/explore/hub_bells.gd`(새) · 허브 `_attach_bells` · HUD 「방울 n/m」 칩 |
| B. 클릭 이동(OD-11) | 완료 | `PlayerController.walk_to` · 허브 `click_at` 땅 클릭 · 먼 대상 = 걸어가서 말 걸기 |
| C. 길 안내 곡선(RB-12 · BUG-0022) | 완료 | `presentation/explore/guide_path.gd`(새) — 막히면 꺾고 한쪽으로 돌기 → Chaikin → 같은 간격 |
| D. 미션 시작·끝 컷신 | 완료(시작 컷신은 CR-EX-1 뒤 제품에서 돈다) | `start_mission` · 완료 대사 → 미션 끝 컷신 → 월드 완료 흐름 |
| E. 👕 · en 문장(BUG-0059) · 허브 리그 · BokoPalette(CR-AX-4) | 완료 | 3절 |
| F. 시험 | 완료 | IT-SL-14 + 보조 20개(4절) |
| G. 마지막 CI | 완료 | 5절 — 실패 0 · FAIL 판정은 예상한 3개뿐 |

## 2. 만든 것 · 바꾼 것

| 파일 | 내용 |
|---|---|
| `presentation/explore/hub_bells.gd`(새) | `HubBells` — `hub_collectibles(world)` 줄마다 마커(허브 씬 뿌리 기준 경로) 찾기 · 없으면 그 방울만 빼고 `REF_MARKER_MISSING`(Node3D 아님 = `REF_MARKER_WRONG_TYPE`) 런타임 문제를 `modules.report_runtime_issue`로(월드는 연다 — CR-PR-5) · 그리기(모양 `core.mesh.wind_bell` 원점 = 마커, 반짝 `ProceduralFx.build_for(fx_bell_glint, …, reduce_motion)`) · 천천히 흔들림(0.4 Hz, 깜빡임 아님) · 줍기(Queen 결정: 수평 ≤ 0.8 m · 마커 − 발 ∈ [0.3, 1.8] m, 플레이어 입력이 켜진 동안만) → `pick_collectible` → 사라짐(0.3 s 작아짐 · 움직임 줄이기면 바로) + 신호 `bell_picked` · 실패면 `bell_refused`(그 자리를 벗어났다 들어올 때까지 다시 묻지 않음) · 진행이 바뀌면 `refresh`(visible_when) |
| `presentation/explore/guide_path.gd`(새) | `GuidePath` — `plan`(probe로 한 걸음씩, 막히면 25°씩 꺾음: 처음 양쪽 → 그 뒤 한쪽만 175°까지) · `smooth`(Chaikin 2회, 양 끝 고정) · `resample`(같은 간격, 상한) · `physics_probe`(땅 광선 LAYER_WORLD · 기울기 46° · 높이 차 0.6 m · 무릎 0.5 m 광선 LAYER_WORLD+BOUNDARY) |
| `presentation/explore/player_controller.gd` | `walk_to(point, stop_radius)` · `cancel_walk` · `is_walking` · `get_walk_target` · 신호 `walk_finished(arrived · cancelled · stuck · blocked · timeout)` — 키 이동이 이긴다 · 입력 꺼짐/순간 이동/낙하 = cancelled · StuckWatchdog 걸림 = stuck(재사용) · 벽에 막혀 0.5 s = blocked · 15 s = timeout. 입력이 있으면 리그 `reset_idle_timer()`(has_method — CR-AR) |
| `presentation/explore/world_hub_controller.gd` | (덧붙임 위주) 바람방울 붙이기 · 줍으면 `ExploreSfx.play_wind_bell()`(CR-SN-2) · `apply_quality` → 방울 반짝 입자 비율 · 설정 accessibility → 리그 `set_reduce_motion`(보코·NPC, has_method) + 방울 · `click_at` 땅 = `GROUND_TARGET`(걷기 + 자리 고리) · 먼 대상 = 1.3 m까지 걸어가서 `interact_with`(못 가면 GO_CLOSER 토스트) · `show_guide` = `GuidePath`(물리가 아무것도 못 보면 옛 직선) · `start_mission(mission_id, stage_id)` · `_play_outro` → 미션 끝 컷신 · 미션 컷신 뒤 보코 = 컷신 전 자리 · 머리 위 표시 윤곽·길 점·고리 색 = `UiTokens.palette(high_contrast)` · 미션 패널 args에 `start_mission` Callable |
| `presentation/hud/explore_hud.gd` | 위 띠 「방울 {count}」 칩(그 월드에 방울이 있을 때만, 값이 바뀌면 1.2배 튐 — 움직임 줄이기면 없음) · [👕 보코] 144×64(`character_status {tab: wardrobe}` push — UIManager에 등록돼 있을 때만 보임) · `bind_ui`가 `refresh` |
| `presentation/hud/dialogue_box.gd` | 얼굴 선 색 = `get_theme_color(&"ink", UiTokens.PALETTE_TYPE)`(없으면 `UiTokens.INK`) |
| `presentation/hook_host/hook_host.gd` | 훅 말풍선 Label3D 글·윤곽 = `UiTokens.palette(high_contrast)` ink · paper |
| `localization/{ko,en}/explore.json` | `core.ui.hub.bells` 「방울 {count}」/"Bells {count}" · en `core.ui.hub.find_npc` "Find a friend with a ! above"(BUG-0059) · `core.ui.hub.controls`에 클릭 걷기 |
| `tests/integration/explore/test_fh_hub.gd` | T 메모 "없음 단언" 4 뒤집음: `test_clicking_a_far_npc_says_go_closer` → `test_clicking_a_far_npc_walks_there_and_talks` + `test_clicking_the_ground_walks_there` |

## 3. 정본과 다른 곳 · 판단(N-EX)

| ID | 내용 | 까닭 |
|---|---|---|
| N-EX-01 | 줍기 판정은 **플레이어 입력이 켜진 동안**만(대화·컷신·복귀 중 아님) · 거절된 줍기는 그 자리를 벗어났다 다시 들어올 때까지 다시 묻지 않음 | 읽기 전용 저장에서 매 프레임 시도·로그가 쌓이지 않게 |
| N-EX-02 | 런타임 없는 마커 = `ModuleIssue.error(REF_MARKER_MISSING, "world.json", "$.hub.collectibles[i].marker")` · phase `runtime` · BokoLog는 **WARN**(HookHost는 ERROR) · Node3D가 아닌 노드 = `REF_MARKER_WRONG_TYPE`(정본 표는 F만) | 아이 진행은 막히지 않음(월드는 연다). 표의 심각도(E)는 문제 기록에 그대로 |
| N-EX-03 | 자산 키 `core.mesh.wind_bell` · `core.fx.bell_glint`가 아직 `asset_keys.json`에 없다(AR 1b) → 키를 먼저 풀고 `procedural:` source가 아니면 `procedural:wind_bell` · `procedural:fx_bell_glint`로 그림 | AR 키 줄이 들어오면 코드 수정 없이 키 길로 바뀐다 |
| N-EX-04 | HUD 칩 = 「방울 {count}」(count = "n/m" 한 자리표시자) · 🔔 글자 없음 · m = 그 월드 방울 전부(마커가 없어 뺀 것 포함) | button 범주 6/14(「방울 {n}/{m}」 = 8자 넘침) · 동봉 글꼴에 이모지가 없을 수 있다(UX-A11) · 월드 보너스 규칙(전부 모음)과 같은 분모 |
| N-EX-05 | 클릭 이동 = **곧게 걷기**(길 찾기·내비게이션 메시 없음 — ARCHITECTURE U-UX-15 결정 전). 벽에 막히면 멈춤(blocked) · 먼 대상은 막히면 GO_CLOSER 토스트. 길 안내는 probe로 꺾어 돌아가지만 충돌 없는 물(연못)은 못 가린다 | 가장 작은 변경. 길 찾기가 필요하면 Queen 결정(Q-EX-3) |
| N-EX-06 | 미션 시작 컷신 = 허브 `start_mission`: 수락(처음 받는 미션일 때만 컷신) → 컷신(trigger `mission_intro`) → 끝나면(건너뛰어도) `enter_stage`. **미션 패널(ED)이 args `start_mission`을 불러야** 제품에서 돈다 — 지금 패널은 수락 + 입장을 바로 한다(CR-EX-1) | 패널이 수락 직후 같은 호출에서 스테이지로 가서 허브가 끼어들 자리가 없다 |
| N-EX-07 | 👕 단추 글 키 = 기존 `core.ui.hub.boko_name`(「보코」/"Boko") — 정본 표의 `core.ui.character`와 글은 같다 · 아이콘 = `assets/ui/icons/cosmetics/outfit_star_vest.svg`(UI 아이콘에 옷 없음) | CS가 월드맵 👕에 `core.ui.character`를 넣으면 같은 키 두 파일 = `LOC_DUPLICATE_KEY`. I0에서 한 키로 맞추면 된다(Q-EX-2) |
| N-EX-08 | 미션 끝 순서 = 완료 대사 → 미션 끝 컷신(`mission_outro`) → (월드 완료 흐름이면) 완료 컷신. 미션 컷신이 끝나면 보코를 **컷신 전 자리**로(오프닝처럼 시작 지점이 아님) | 정본은 "완료 직후"만 — 월드 완료 흐름의 "대사 → 컷신" 순서에 맞춤. NPC 앞에 도착한 아이를 처음 자리로 옮기지 않게 |
| N-EX-09 | 조작 안내 카드 문장에 클릭 걷기를 더함(ko 「WASD·클릭 걷기 · Space 점프 · E 말하기」 29자 · en 43자) | 마우스만 쓰는 아이(PRD A-2)가 클릭 이동을 알 수 있게 |
| N-EX-10 | CR-AX-4 범위: 대화 얼굴 선(테마 색 묶음) · 훅 말풍선 3D 글 · 머리 위 표시 윤곽 · 길 점 · 클릭 고리(`UiTokens.palette(hc)`). 그대로 둔 것: 머리 위 기호 색 `INDICATOR_COLORS`(3D — Q-PB-11) · 컷신 오버레이 검정 페이드 · 흰 구름 판(꾸밈) | 3D는 테마가 닿지 않아 palette(hc) 값을 직접 읽음 |
| N-EX-11 | `set_reduce_motion`을 보코 리그뿐 아니라 NPC 리그에도(has_method — 없으면 건너뜀) | 같은 설정을 허브 전체에 |
| N-EX-12 | IT-SL-14 "네 월드 32개째" = 저장에 `stats.hub_collectibles_total` 24를 미리 넣음(출시 월드에는 방울이 아직 없다 — 콘텐츠 단계 2) · 지갑 단언 = 방울 5 + 보너스 + 그 줍기에 달린 업적 보상(B3을 보이게 하려고 s01 완료를 넣으면 다음 줍기에 `core.ach_first_clear` +10이 함께 달린다 — 서비스 규칙) | 계획 문장 그대로 재되, 서비스의 단일 업적 평가를 거스르지 않게 |
| N-EX-13 | en `find_npc` = "Find a friend with a ! above" — 말맛은 사람 확인(BUG-0059 "말맛은 사람 확인") | |

## 4. 시험

| 파일 | 시험 | 계획 ID |
|---|---|---|
| `tests/integration/explore/test_hub_bells.gd` | `test_bell_pickup_saved_and_counted`(1.0 m 안 줍음 · 0.5 m 줍기 = +5 · 기록 · 통계 · 저장 1회 · 소리 1 · 방울 사라짐 → 다시 조립 = 안 그림 · 다시 줍기 0 · 쓰기 0 → s01 완료로 B3 나타남 → 나머지 7개 · 마지막 = 보너스 30 한 번 · 꾸미기 없음 · 32개째 `core.ach_bells_all` 1회 + 알림 1회 → 읽기 전용 = 줍지 않음 · 쓰기 0 · 소리 0 · 거절 1회) | **IT-SL-14** |
| 〃 | `test_pick_range_boundaries` · `test_missing_bell_marker_is_skipped_and_reported`(MT-046 통합 몫 — 그 방울만 빠짐 · issues[] 1 · 월드 열림 · 다른 방울 줍힘) · `test_reduce_motion_stills_bells_and_rigs` · `test_hud_bell_chip_and_boko_entry` | 없음 |
| `tests/integration/explore/test_hub_mission_cutscenes.gd` | 미션 시작 컷신 → Esc → Route PUZZLE · 컷신 없음 = 바로 · 이미 받은 미션 = 컷신 없음 · 완료 대사 → 미션 끝 컷신(보코 그 자리) · 월드 완료 흐름에서 미션 끝 컷신 → 완료 컷신 → 신호 | 없음 |
| `tests/unit/presentation/explore/test_click_walk_and_guide.gd` | walk_to 도착 · 키가 이김 · 입력 꺼짐 · 벽 = blocked(벽 안 넘음 · 끼임 0) · 땅 클릭/하늘 클릭 · GuidePath 꺾임 차례 · 직선 · 벽 돌기 · 막힘 · 상한 · 시험 허브 집 돌기(실제 물리) | 없음 |
| `tests/integration/explore/test_fh_hub.gd` | 먼 NPC 클릭 = 걸어가서 말하기 · 땅 클릭 = 걷기 | 없음 |

실행 기록(내 시험만 — `tools/ci/run_tests.sh --add …`, 격리 HOME `build/scratch/ex/home`):

| 무엇 | 결과 |
|---|---|
| 기존 탐험 시험(바꾸기 전 확인) `tests/integration/explore` + `tests/unit/presentation/explore` | 87개 · 실패 1(예상한 `test_clicking_a_far_npc_says_go_closer` — 바꿈) |
| 새 시험 4파일(1차) | 29개 · 실패 3 → 고침(IT-SL-14 지갑 단언에 업적 보상 · GuidePath 양쪽 오가기 → 한쪽 돌기) |
| 새 시험(2차) `test_hub_bells` + `test_click_walk_and_guide` | 15개 · 실패 0 |
| `check_scripts.gd` | `CHECK files=690 errors=0` |
| `check_layers.sh` · `check_brand.sh` | PASS(위반 0) · PASS(0) |
| `extract_planned_tests.py` | `total=664 r4=pass` · IT-SL-14 이름 = `test_bell_pickup_saved_and_counted` |
| R1 `run_all.py` | `R1 ALL PASS`(192 · findings 0) |

## 5. 마지막 CI

| 무엇 | 결과 |
|---|---|
| 넓힌 회귀(마지막 CI 전) `run_tests.sh` — explore · ui · hooks · localization · app · module · scene · scenario · presentation 하위 · tools | 674개 · 실패 0 · 고아 0 |
| **마지막 CI** `tools/ci/run_ci.sh --phase 6`(깨끗한 트리 · 커밋 `0950e45`) | run_id `20261213T050942Z-0950e45-xqad` · 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=3` · C6 시험 **1,779** · 실패 0 · 고아 0 |

판정: V1~V12 · CU1 · PI · L1 · T1(BRAND · I18N · SCENE_PERF · ASSET) · M1~M7 · S1 · R2 · R4(664) · R5 · G1 = **PASS**. FAIL 3 = 예상한 것뿐 —
PR1 `not_run` · R1 `missing_in_source` 5(ES-T15 · IT-SL-13 = 다른 작업자 몫, IT-SL-07 · IT-SL-08 · SCN-06 = 기존) · R3 창 모드 `not_executed` 9.
내 ID: **IT-SL-14 = 실행·통과**(`required_tests.json` failed 0 · missing·not_executed에 없음 · XML `test_hub_bells` 실패 0).

## 6. 변경 요청(CR)

| ID | 누구에게 | 무엇 · 왜 |
|---|---|---|
| CR-EX-1 | P6-ED(`presentation/hud/mission_panel.gd`) · I0 | 「시작!」(`_on_start`)에서 args `start_mission`(Callable `(mission_id, stage_id) -> bool`)이 있으면 그것을 부르고 참이면 닫기 — 지금의 `missions.accept` + `game.enter_stage`를 대신. 왜: MODULE_SYSTEM §6.2 "미션 수락 직후" 컷신을 허브가 끼워 넣으려면(N-EX-06). 허브가 컷신을 틀 때 패널을 먼저 닫는다(`close_overlay(&"mission_panel")` — 패널이 다시 닫아도 무해) |
| CR-EX-2 | P6-CS · I0 | ① 허브 보코 장착 한 줄: `loadout_resolver.gd`가 main에 없어(이 작업 끝 기준) 넣지 않음 — 자리 = `world_hub_controller.gd` `_player_rig()`의 `_rig_factory.create(key, {})` 두 번째 인수. ② 👕 글 키: 월드맵 👕에 `core.ui.character`를 새로 넣으면 탐험 HUD도 그 키로 바꾸면 된다(`explore_hud.gd` `KEY_BOKO` 한 줄 — 지금은 `core.ui.hub.boko_name`, N-EX-07) |
| CR-EX-3 | P6-AR | `core.mesh.wind_bell` · `core.fx.bell_glint` 키 줄(이미 AR 메모 4절 계획) — 들어오면 `HubBells`가 키 길로 그린다(N-EX-03) |
| CR-EX-4 | 결함 목록 소유자(I0) | `docs/quality/defects/INDEX.md` BUG-0059(en 허브 문장) · BUG-0022(길 안내 직선) 상태 → 고침(P6-EX) · 사람 확인(말맛 · 그림) 대기 |
| CR-EX-5 | P6-T(정보) | 메모 "없음 단언" 4(`test_fh_hub.gd` 먼 NPC 클릭)를 이 작업이 뒤집었다 — 이름도 `test_clicking_a_far_npc_walks_there_and_talks`로 바꿈(계획 ID 없음) |

## 7. Queen 결정 요청

| ID | 질문 | 지금 한 것(기본값) |
|---|---|---|
| Q-EX-1 | 미션 시작 컷신을 "수락 직후 → 컷신 → 스테이지"(허브 `start_mission`, 패널 수정 필요 — CR-EX-1)로 할지 | 그렇게 만들고 패널 수정은 요청 |
| Q-EX-2 | 탐험 HUD 👕 글 키 = `core.ui.character`(정본 표 — CS와 한 키) vs 지금 `core.ui.hub.boko_name` | 키 충돌을 피해 기존 키(글 같음) |
| Q-EX-3 | 클릭 이동에 길 찾기(내비게이션 메시 — U-UX-15)가 필요한지 | 곧게 걷기 · 막히면 멈춤/안내(N-EX-05) |
| Q-EX-4 | HUD 「방울 n/m」의 m에 마커가 없어 뺀 방울을 넣을지 | 넣음(월드 보너스 규칙과 같은 분모 — N-EX-04) |
