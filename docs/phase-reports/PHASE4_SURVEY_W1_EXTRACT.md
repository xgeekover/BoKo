# W1 모험섬(`adventure_island`) 명세 추출 — Phase 4 계획용

> **Phase 4 착수 조사 원본**(읽기 전용 조사 작업자 산출 — W1 명세 전수 추출(구조 조사의 B절 근거), 2026-12-08). Queen이 대조해 `PHASE4_PLAN.md`를 썼다. **결정은 `PHASE4_PLAN.md` 부록 C(D-074)가 정본** — 이 문서의 권장안·추정과 다르면 PLAN을 따른다. 줄 번호는 조사 시점 기준.

- 주 입력: `docs/game-design/worlds/adventure_island.md`(v0.3, 2,313줄, 상태 Proposed · 2026-11-28 — `:9`). 줄 번호는 별도 표시가 없으면 이 파일(`adventure_island.md:NNN` → `:NNN`으로 줄여 씀).
- 다른 파일은 경로를 함께 적는다(GAME_DESIGN = `docs/game-design/GAME_DESIGN.md`).
- **추측**이라고 적은 곳은 문서에 없는 내 해석이다. 저장소는 읽기만 했다(Godot 실행·파일 수정 없음).
- 스테이지 JSON 12개는 문서 안에 **전체 초안이 들어 있다**(`<details>` 블록 — s01 `:332-436` … s12 `:2080-2185`). 파이썬 `json.loads`로 12개 모두 파싱됐다.

---

## 1. 스테이지 표 (s01~s12)

### 1-A. 기본 정보

| id | 제목 ko / en | 유형(`kind`) | 미션 | 학습 주제 · 새 블록 | 학습 목표(`learning.objectives`) · level | 근거 |
|---|---|---|---|---|---|---|
| s01 | 첫 걸음 / First Steps | tutorial | m01 | 순서대로 실행 · 앞으로 가기 · 새 `move_forward` | obj_move, obj_sequence · L1 | `:252`, `:269-285` |
| s02 | 빙글 돌아서 / Turn Around | tutorial | m01 | 방향 전환(오른쪽) · 새 `turn_right`+`turn_left`(2개인 사유 QD-7 `:451`) | obj_turn, obj_sequence · L1 | `:253`, `:440-457` |
| s03 | 보물을 찾아라 / Find the Treasure | normal | m02 | 상호작용(줍기) · 왼쪽 돌기 · 새 `interact` | obj_interact, obj_turn, obj_sequence · L1 | `:254`, `:617-633` |
| s04 | 한 번에 쭉! / All the Way | normal | m02 | 블록 줄이기 — `move_forward`의 `steps` 숫자(최적화 첫걸음) | obj_move, obj_sequence · L1 | `:255`, `:754-769` |
| s05 | 뒷걸음 동굴 / Backstep Cave | normal | m02 | 뒤로 가기 · 새 `move_backward` | obj_move, obj_sequence · L1 | `:256`, `:901-916` |
| s06 | 폴짝 언덕 / Hop Hill | normal | m03 | 점프(높이 1칸 오르내리기) · 새 `jump` | obj_jump, obj_sequence · L1 | `:257`, `:1039-1054` |
| s07 | 다리를 건너라 / Cross the Bridge | normal | m03 | 순서가 중요(스위치 먼저) · 새 블록 없음(`interact` 두 번째 쓰임) | obj_interact, obj_sequence · L1 | `:258`, `:1171-1185` |
| s08 | 바위를 피해서 / Around the Rocks | normal | m03 | 간단한 경로 찾기 · 새 블록 없음 | obj_pathfinding, obj_turn, obj_sequence · L1 | `:259`, `:1337-1351` |
| s09 | 할머니께 빵 배달 / Bread for Grandma | normal | m04 | 상호작용(전달) · 들고 가기 · 새 블록 없음(`interact` 세 번째 쓰임) | obj_interact, obj_sequence · L1 | `:260`, `:1500-1514` |
| s10 | 숨쉬는 구름 발판 / Breathing Clouds | normal | m04 | 기다리기(때 맞추기) · 새 `wait` · 구름 발판 `timed_platform`(D-031) | obj_wait, obj_sequence · L1 | `:261`, `:1647-1662` |
| s11 | 섬 한 바퀴 / Around the Island | normal("선택 종합") | m05 | 종합 응용(줍기·점프·스위치·전달) · 새 블록 없음. **W2 해금에 필요 없음** | obj_jump, obj_interact, obj_pathfinding, obj_sequence · L1 | `:262`, `:1798-1812` |
| s12 | 보물섬 대모험 / Treasure Island Quest | **challenge (L5)** | m05 | 최적화된 명령 작성 · 경로 순서 정하기 | obj_challenge, obj_pathfinding · **L5**, concepts `sequencing`+`problem_solving` | `:263`, `:2020-2034` |

- 구성: 튜토리얼 2 + 일반 9 + 도전 1 = 12. **W2 해금 = s10 완료**, s11·s12는 월드 완료(보상·업적·모자)에만 필요(`:28`, `:177`).
- 보코 시작 방향 곡선: s01~s04 `N` → s05~s07 `E` → s08~ 섞임(`:265`).
- 모든 스테이지 `learning.concepts`는 `["sequencing"]`, s12만 `["sequencing","problem_solving"]`(JSON 파싱 결과).

### 1-B. 보드 · 메커닉 · 팔레트 · 목표

팔레트 약어: F=`move_forward` B=`move_backward` L=`turn_left` R=`turn_right` J=`jump` W=`wait` I=`interact`.
타일 범례(DATA_MODEL 기본 = `core/data/mechanics/mechanics.json` `default_legend`): `.` ground · `#` wall · `_` void · `~` water · `G` goal.

| id | 보드 W×H · 높이 | 카메라(`presentation.camera_preset`) | 타일 종류 | 엔티티(id·type·params) | 팔레트(`palette.blocks`) · 제한 | 목표(`goals`) · evaluate | 시작 | 근거 |
|---|---|---|---|---|---|---|---|---|
| s01 | 3×3 | iso_default | ground·void·goal | `coin_1` coin | F · `input_limits {"move_forward.steps": {min 1, max 1}}` | `reach [1,0]` · **on_goals_met** | [1,2] N | `:278-283`, `:346-350` |
| s02 | 3×3 | iso_default | ground·void·goal | `coin_1` coin | F L R · `input_limits` steps 1~1 | `reach [2,0]` · **on_goals_met** | [0,2] N | `:449-455`, `:519-526` |
| s03 | 4×3 | iso_default | ground·void(**G 없음**) | `gem_1` gem, `coin_1` coin | F L R I · `input_limits` steps 1~1 | `collect_all gem` · on_program_end | [3,2] N | `:626-631`, `:637-649` |
| s04 | 6×5 | iso_default | ground·void·goal | `coin_1`, `coin_2` coin | F L R I | `reach [5,0]` · on_program_end | [0,4] N | `:763-767`, `:773-787` |
| s05 | 6×3 | iso_default | ground·void·**wall**·goal | `gem_1` gem, `coin_1` coin | F B L R I | `collect_all gem` ∧ `reach [5,2]` · on_program_end | [0,2] E | `:910-914`, `:920-932` |
| s06 | 7×3 · **heights 0~2**(`"0012210"`) | **iso_low** | ground·void·goal | `gem_1` gem, `coin_1` coin | F B L R J I | `collect_all gem` ∧ `reach [6,1]` · on_program_end | [0,1] E | `:1048-1052`, `:1058-1070`, `:1109` |
| s07 | 7×3 | iso_default | ground·void·goal | `sw_1` switch `links [br_1, br_2]`, `br_1`·`br_2` bridge `state retracted` `orientation EW`, `coin_1` coin | F B L R J I | `reach [6,1]` · on_program_end | [0,1] E | `:1180-1183`, `:1189-1203` |
| s08 | 7×6 | iso_default | ground·**water**·**wall**·goal | `rock_1`·`rock_2` obstacle `variant rock`, `rock_3`·`rock_4` obstacle `variant crate`, `coin_1`·`coin_2` coin | F B L R J I | `reach [6,0]` · on_program_end | [0,5] N | `:1346-1349`, `:1355-1374` |
| s09 | 5×4 | iso_default | ground·void(**G 없음**) | `pkg_1` package, `npc_sol` npc `{npc_id adventure_island.npc_sol, accepts [package], line_key adventure_island.npc.npc_sol.board_line}`, `coin_1` coin | F B L R J I | `deliver package → npc_sol` · on_program_end | [0,3] N | `:1509-1512`, `:1518-1532` |
| s10 | 7×3 | iso_default | ground·void·goal | `cloud_1`·`cloud_2` **timed_platform** `period 4, solid_ticks 2, phase 1` | F B L R J **W** (I 없음) | `reach [6,1]` · on_program_end | [0,1] E | `:1656-1660`, `:1666-1678` |
| s11 | 7×6 · **heights 0~2**(`"0121000"`) | **iso_low** | ground·void(**G 없음**) | `pkg_1` package, `gem_1` gem, `sw_1` switch `links [br_1]`, `br_1` bridge `retracted` `orientation NS`, `npc_lumi` npc `{npc_id adventure_island.npc_lumi, accepts [package], line_key …npc_lumi.board_line}`, `coin_1`·`coin_2` coin | F B L R J W I · **starter_program** `F(2) → I`(잠금 없음 `:1856`) | `deliver package → npc_lumi` ∧ `collect_all gem` · **on_goals_met** | [0,5] N | `:1803-1810`, `:1816-1836`, `:1883`, `:1919` |
| s12 | 6×6 | iso_default | ground·**wall**·**water**(**G 없음** — 도착 칸 [5,0]은 `.`) | `gem_1`~`gem_3` gem, `rock_1`·`rock_2` obstacle `rock`, `coin_1`·`coin_2` coin | F B L R J W I · **`max_blocks 15`** | `collect_all gem` ∧ `reach [5,0]` · on_program_end | [0,5] N | `:2029-2032`, `:2038-2058`, `:2112` |

- s02도 `starter_program` 있음: `F(1) → F(1)`(잠금 없음, `:500`, JSON `:527`).
- 튜토리얼 단계(`tutorial[]`): s01 4단계(`:322-327`), s02 4단계(`:493-498`). 필드 `step_id`·`text_key`·`highlight {ui, cells}`·`advance_on`(`block_added`/`run_started`/`run_finished`/`stage_succeeded`).
- 메커닉 집계(`:24`): tile `ground void water wall goal` / entity `gem coin package switch bridge npc obstacle timed_platform`. **`key`·`door`·`conveyor`·`device`·`fuel_cell`은 W1에서 안 씀.**
- 보석 총 7개(s03·s05·s06·s11 각 1, s12 3), 코인 15개 — "모두 par 경로 위"가 검증 항목(`:267`).

### 1-C. 별 기준 · 기준 해답 · 힌트

필드 이름(문서 그대로): `par.blocks`, `par.commands`, `stars.two_star_block_slack`(모든 스테이지 2), `reference_solutions[].solution_id / program / expect{success, stars, blocks_used, commands_executed | failure_code} / note`. **`star_thresholds`라는 필드는 없다.** 별 규칙: ★★★ = 블록 ≤ par.blocks ∧ 명령 ≤ par.commands, ★★ = 블록 ≤ par.blocks + 2, ★ = 성공(`:266`, 각 스테이지 par 행). 실행 한도 `execution_limits.max_commands = max(50, 3 × par.commands)`(`:266`) → s01~s11은 50, s12는 69(`:2181`).

| id | par 블록 / 명령(움직임) | ★★ 블록 상한 | 기준 해답(`solution_id` → 기대) | 대안 풀이 | 힌트 수(1·2·3단계 보조) | 새 블록 카드 | 근거 |
|---|---|---|---|---|---|---|---|
| s01 | **2 / 2** | 4 | `par` ★3 2/2 · `extra_block` ★2 3/2 · `fail_short` goals_not_met | `extra_block`(3번 눌러도 on_goals_met으로 성공 ★2) | 3 (cells · blocks · prefix 1) | 있음 `:280` | `:284`, `:312-316` |
| s02 | **5 / 5** | 7 | `par` ★3 5/5 · `fail_wrong_turn` fell_void | — | 3 (prefix 2) | 있음 `:452` | `:456`, `:484-487` |
| s03 | **6 / 6** | 8 | `par` ★3 6/6 · `fail_forgot_pickup` goals_not_met | — | 3 (prefix 3) | 있음 `:628` | `:632`, `:661-664` |
| s04 | **3 / 10** | 5 | `par` ★3 3/10 · `one_by_one` ★1 10/10 · `fail_too_far` fell_void | `one_by_one`(steps 안 쓰는 풀이 ★1) | 3 (prefix 1) | 있음 `:764` | `:768`, `:799-803` |
| s05 | **7 / 12** | 9 | `par` ★3 7/12 · `turn_around` ★2 9/14 | `turn_around`(뒤로 대신 돌아서기 ★2) | 3 (prefix 3) | 있음 `:911` | `:915`, `:944-947` |
| s06 | **7 / 7** | 9 | `par` ★3 7/7 · `fail_walk_into_hill` goals_not_met(경고 1) | — | 3 (cells 2칸, prefix 3) | 있음 `:1049` | `:1053`, `:1082-1085` |
| s07 | **7 / 11** | 9 | `par` ★3 7/11 · `fail_no_switch` fell_void · `turn_around` ★2 9/13 | `turn_around` ★2 | 3 (prefix 3) | 없음 | `:1184`, `:1215-1219` |
| s08 | **7 / 14** | 9 | `par` ★3 7/14 · `fail_pond` fell_water · `long_way` ★3 7/14 | `long_way`(다른 경로, 같은 ★3) | 3 (cells 2칸, blocks 2개, prefix 3) | 없음 | `:1350`, `:1386-1390` |
| s09 | **6 / 8** | 8 | `par` ★3 6/8 · `fail_empty_hands` goals_not_met | — | 3 (cells 2칸, prefix 3) | 없음 | `:1513`, `:1544-1547` |
| s10 | **4 / 8** | 6 | `par` ★3 4/8 · `fail_rush` fell_void · `fail_second_cloud` fell_void | — | 3 (cells 2칸, prefix 2) | 있음 `:1657` | `:1661`, `:1690-1694` |
| s11 | **12 / 14** | 14 | `par` ★3 12/14 · `fail_no_switch` fell_void · `fail_walk_hill` goals_not_met(경고 1) | — | 3 (blocks 2개, prefix 5) | 없음 | `:1811`, `:1848-1852` |
| s12 | **13 / 23** | 15 (= `max_blocks`) | `par` ★3 13/23 · `turn_around` ★2 15/25 | `turn_around` ★2 | 3 (prefix 4) | 없음 | `:2033`, `:2070-2073` |

- 기준 해답 합계 **30개**(성공 18 · 실패 예시 12, `:2213-2216`). 모든 스테이지 힌트는 정확히 3단계(1 = `highlight_cells`, 2 = `highlight_blocks`, 3 = `reveal_solution_prefix`).
- par 최적성: 12개 모두 "사전식 최소(블록, 명령) 탐색 = par"(`:2254-2267`). s01~s03은 `input_limits` 1~1 조건에서만 참 — 조건 없으면 s01 (1,2)·s02 (3,5)·s03 (4,6)이 더 짧음(`:2217`).
- 보상: 일반·튜토리얼 = Core 기본(첫 성공 코인 10·XP 20, 새 별당 5·5), s12 = 스테이지 `rewards {first_clear {coins 30, xp 50}, per_new_star {coins 10, xp 10}}`(`:266`, `:2184`).

### 1-D. D-072 / OD-18 "변형 보드 v1.1"

- **W1 문서에는 언급이 없다**(`adventure_island.md`에서 `D-072`·`OD-18`·`변형`·`v1.1` grep 0건). W1의 "대안 풀이"(`extra_block`·`one_by_one`·`turn_around`·`long_way`)는 같은 보드의 다른 기준 해답일 뿐, 변형 보드가 아니다.
- 다른 문서의 정의: "같은 프로그램이 조금씩 다른 보드 여러 개에서 모두 성공해야 하는" 스테이지 — 조건문을 꼭 쓰게 만드는 장치(`docs/_shared/OPEN_DECISIONS.md:344`). 스키마 제안은 `StageDefinition.variants: Array[Board 부분]`(GAME_DESIGN `:1067` DM-GD-08, `docs/architecture/DATA_MODEL.md:1965` U-DM-19 "보류 — v1.1에서 별도 ADR, 평가·별점·UI·기준 해답 검증 모두 영향").
- 결정: D-072(2026-12-08, `docs/_shared/BRIEF.md:98`) — OD-18 권장안 = 스테이지 44개(모험섬 12) + L5는 각 월드 마지막 도전 + 별항구 s09~s12 + **변형 보드는 v1.1로 미룸**(`OPEN_DECISIONS.md:58`, `:346`). → **Phase 4 W1 제작에는 영향 없음**(변형 보드 필드를 만들 필요 없음).

---

## 2. `world.json` 초안 요점 (§2.3, `:74-180`)

| 최상위 필드 | 값 | 근거 |
|---|---|---|
| `format` / `schema_version` | `"boko.world"` / 1 | `:78-79` |
| `world_id` | `"adventure_island"` | `:80` |
| `tagline_key` | `adventure_island.world.tagline` | `:81` |
| `map` | `{order 1, map_anchor "island_1", icon "assets/ui/world_icon.png"}` | `:82` |
| `unlock` | `{mode "all", requires []}` — 처음부터 열림 | `:83` |
| `completion` | `{type "all_stages"}` | `:84` |
| `theme` | `palette`(6색 `sky_top #5EC8FF`·`sky_bottom #DFF6FF`·`tile_top #7CCB5B`·`tile_side #B5835A`·`accent #FFC93C`·`fog #E8F7FF`), `tile_style "grass"`, `music "assets/audio/music_adventure_island.ogg"`, `ambience "assets/audio/amb_breeze.ogg"` | `:85-91` |
| `hub` | `player_spawn "PlayerSpawn"`, `camera_preset "follow_default"`, `stage_board_anchor "MissionBoard"`, **`presentation_hook null`**, **`intro_cutscene "opening"`**, `state_props` 5개(아래) | `:92-100` |
| `npcs` | 3명(§4 참고) | `:101-111` |
| `missions` | 5개(m01~m05, §4 참고) | `:112-144` |
| `learning_objectives` | 8개(§3 참고), 키 `…obj.<name>.title`·`.desc` | `:145-162` |
| `achievements` | 1개 `adventure_island.ach_world_complete`, icon `assets/ui/ach_world_complete.png`, condition `world_completed`, reward null | `:163-167` |
| `cosmetics` | 1개 `adventure_island.cos_hat_leaf`(slot hat, icon `assets/ui/cos_hat_leaf.png`, visual `{kind procedural, key core.mesh.hat_leaf, color #5FBF4A}`, source reward) | `:168-172` |
| `rewards` | `{world_complete: {coins 100, xp 150, items ["adventure_island.cos_hat_leaf"]}}` | `:173` |

- `hub.state_props`(데이터만으로 허브 변화, DM-GD-05 — `:178`): `FlagWaving`(m01 완료) · `LumiMapOnTower`(m02) · `BridgeFixed`(m03) · `WindRoadRibbon`(**stage_completed s10**) · `BokoStatue`(m05) — 각 `visible_when {mode all, requires [...]}`(`:94-100`).
- 허브 씬 경로: **world.json에는 없다.** 허브 씬은 manifest `entry_scene`(GAME_DESIGN `:287` "모듈 `entry_scene`(스크립트 없음, D-030)"). W1 문서는 manifest의 `scripts` 부분만 보여 준다(`:197`, `:200`). 경로 값은 문서에 없음 — 견본 모듈은 `scenes/hub.tscn`(추측: 같은 경로 사용).
- scripts/hooks 선언(manifest): `{ "scripts": [ { "script_id": "opening", "hook": "cutscene", "path": "scripts/opening_cutscene.gd" } ] }`(`:197`) — `CutsceneHook` 상속, `trust_level = builtin`(`:189`). `hub.presentation_hook`은 null(`:93`) — 허브 연출 훅(파티클·소리)은 "선택"(GAME_DESIGN `:291`, `:334`). OD-25 결정 = 3종(섬 연출·컷신·NPC 대화 연출) 허용(`OPEN_DECISIONS.md:65`).
- 노트(`:177-180`): W2 `unlock` = `stage_completed adventure_island.s10`(v0.2의 s11에서 바꿈) · state_props 노드 이름은 `^[A-Z][A-Za-z0-9]*$` · 업적·꾸미기 키 영역 · **바람방울 8개는 world.json에 넣지 않음**(DM-GD-03 보류 — 채택되면 `hub.collectibles`).

---

## 3. 학습 목표 (§2.1, `:49-60`)

| objective_id | category | level | 제목(ko) | 원문 주제 | 스테이지 | 줄 |
|---|---|---|---|---|---|---|
| `adventure_island.obj_move` | sequencing | 1 | 앞으로·뒤로 움직이기 | (a) 이동 | s01, s04, s05 | `:53` |
| `adventure_island.obj_turn` | sequencing | 1 | 왼쪽·오른쪽으로 돌기 | (b) 방향 전환 | s02, s03, s08 | `:54` |
| `adventure_island.obj_jump` | sequencing | 1 | 점프로 높은 곳 오르내리기 | (c) 점프 | s06, s11 | `:55` |
| `adventure_island.obj_sequence` | sequencing | 1 | 블록 순서대로 실행하기 | (d) 순차 실행 | s01~s11 | `:56` |
| `adventure_island.obj_pathfinding` | sequencing | 1 | 목표까지 길 계획하기 | (e) 간단한 경로 찾기 | s08, s11, s12 | `:57` |
| `adventure_island.obj_interact` | sequencing | 1 | 줍기·스위치·전달하기 | 원문 §5.1 상호작용 | s03, s07, s09, s11 | `:58` |
| `adventure_island.obj_wait` | sequencing | 1 | 때를 기다리기 | 원문 §5.2 L1 대기, D-031 | s10 | `:59` |
| `adventure_island.obj_challenge` | problem_solving | 5 | 더 적은 블록으로 해내기 | 원문 §5.2 L5 | s12 | `:60` |

- `description_key`(`…obj.<name>.desc`) 8개의 **문장 초안은 문서에 없다**(제목 ko만 있음).

---

## 4. NPC · 미션 (§2.2, `:62-72` + world.json `:101-143`)

### NPC

| npc_id | 이름 | 역할 | 외형(`appearance`) | `hub_anchor` | 대사 키 | 근거 |
|---|---|---|---|---|---|---|
| `adventure_island.npc_lumi` | 루미 | 안내·튜토리얼(m01·m02·m05) | rig `core.rig.npc_basic`, body `#7FA7FF`, accessory `core.mesh.acc_map_roll` | `NpcLumi` | name 1 + idle 2 + 보드 대사 `npc_lumi.board_line`(s11) 1 = 4 | `:25`, `:72`, `:102-104`, s11 `:1834` |
| `adventure_island.npc_bau` | 바우 | 목수(m03), 말버릇 "튼튼!" | `npc_basic`, `#E8B04A`, `core.mesh.acc_hardhat` | `NpcBau` | name 1 + idle 2 = 3 | `:72`, `:105-107` |
| `adventure_island.npc_sol` | 솔 할머니 | 빵집·우체국(m04) | `npc_basic`, `#F7A8B8`, `core.mesh.acc_bread_hat` | `NpcSol` | name 1 + idle 2 + `npc_sol.board_line`(s09) 1 = 4 | `:72`, `:108-110`, s09 `:1531` |
| (탱글이) | 탱글이 | s10부터 멀리서 숨바꼭질 카메오, m04 수락 후 빵집 굴뚝 위 잠깐 등장(컷신 아님) | **world.json `npcs`에 없음** | — | 0 | `:25`, `:242`, 이야기 `:1652` |

- 잡담 `idle_line_keys`는 NPC마다 2줄 이상(`:72`). 문장 초안은 바우 1줄 예시("튼튼한 다리는 차례대로 놓는 거야. 튼튼!")뿐.
- 보드 위 NPC(`npc` 엔티티)의 `line_key` 문장 초안은 없음.

### 미션

| mission_id | NPC | 제목 ko / en | stage_ids | 수락(`intro_keys`) | 완료(`outro_keys`) | 보상 | 근거 |
|---|---|---|---|---|---|---|---|
| m01 | lumi | 보코, 첫 모험! / Boko's First Adventure | s01, s02 | 3줄(게임 첫 NPC 대사라 3개로 나눔, R2-015) | 1 | 코인 20 · XP 30 | `:66`, `:113-119` |
| m02 | lumi | 루미의 보물 지도 / Lumi's Treasure Map | s03, s04, s05 | 2 | 1 | 20 · 30 | `:67`, `:120-125` |
| m03 | bau | 바우의 다리 공사 / Bau's Bridge Work | s06, s07, s08 | 2 | 1 | 20 · 30 | `:68`, `:126-131` |
| m04 | sol | 솔 할머니의 배달 / Grandma Sol's Delivery | s09, s10 | 2 | 1 — **m04 완료(= s10) = W2 해금** | 20 · 30 | `:69`, `:132-137` |
| m05 | lumi | 섬 한 바퀴와 보물섬 / Island Tour & Treasure Quest | s11, s12(둘 다 해금에 불필요) | 2 | 1 | 코인 30 · XP 40 | `:70`, `:138-143` |

- 모든 미션 `unlock: null`(첫 스테이지가 열리면 열림), `rewards.items: []`.
- 미션 대사 키 합계: title 5 + intro 11 + outro 5 = **21**. ko 문장 초안은 모두 있음(`:66-70`), en 문장은 없음(제목만 en).
- 말풍선 문구 규칙: ≤ 40자 · ≤ 2문장 · 문장 ≤ 30자(R2-015, UI_UX_SPEC §1.3 — `:66`, `:211`).

---

## 5. 오프닝 컷신 `opening` (§2.4, `:182-212`)

| 항목 | 값 | 줄 |
|---|---|---|
| 트리거 | `world_intro` — W1 허브 첫 진입 1회(`progress.worlds.adventure_island.first_entered_at`이 비었을 때). 재생 **시작할 때** 값을 기록 → 건너뛰거나 도중에 꺼도 다시 강제하지 않음 | `:184`, `:192` |
| 컷 수 | **6컷**(말풍선 6개) — 내레이션 4 + 루미 2 | `:202-209` |
| 길이 | 30~40 s(**추정**, 6 × 약 5 s + 전환) | `:190` |
| 대사 키 | `adventure_island.cutscene.opening.1`~`.6`(모듈 `locales/ko.json`·`en.json`) | `:191` |
| 연출(CutsceneFacade) | ① 구름바다 위 섬들·블록바람(카메라 넓게) ② 밤, 탱글이 하품→재채기 ③ 블록이 흩어지고 바람길 끊김 ④ 아침, 보코 주머니에 블록(보코 손 동작) ⑤ 보코가 블록을 놓자 발밑 타일이 움직임 → 루미가 달려옴 ⑥ 루미가 지도를 펼침 → 제목 "BoKo – Coding Adventure" → 허브(PlayerSpawn) | `:204-209` |
| 훅 | manifest `scripts` `{script_id "opening", hook "cutscene", path "scripts/opening_cutscene.gd"}`, `CutsceneHook` 상속(S-5), builtin. 스크립트는 연출만 — 퍼즐·진행·저장에 닿지 않음(S-1~S-9) | `:189`, `:197`, `:200` |
| 스킵 | 첫 장면부터 언제든 ⏭ 건너뛰기. 다시 보기 = 월드맵 섬 카드 「이야기 다시 보기」(WF-03)·탐험 일지(WF-13) — 진행·보상·`first_entered_at` 안 바꿈 | `:184`, `:193` |
| 훅이 없을 때 | 현재 계약 = 컷신 없이 바로 허브. 제안(DM-GD-14) = Core가 같은 키 자막을 그림 카드 위에 차례로(`:194`). → DATA_MODEL §3.2에 **수용됨**(`docs/architecture/DATA_MODEL.md:249`, 2026-11-29) | `:194` |
| 끝난 뒤 | 보코가 착륙 광장에 내려앉고 루미가 바로 앞에서 `!` → m01 대화로 | `:212` |

- 필요한 연출 자원(추측 포함): 구름바다·하늘(테마), 탱글이 리그(`core.rig.tangly` 있음), 보코 리그, 루미 리그 + 지도 펼치기, 흩어지는 블록·끊긴 바람길 표현(**새로**, 추측), 제목 로고 표시(**새로**, 추측).

---

## 6. 허브 — 모험섬 (§3, `:216-242`)

W1 문서 §3은 마커 표 + 바람방울 표만 있다. 지형·구역 모양은 GAME_DESIGN §4.1을 따른다고 적혀 있다(`:218`).

### 마커(노드 이름 `^[A-Z][A-Za-z0-9]*$`)

| 마커 | 위치(허브 중심 기준 m, 대략) | 용도 | 줄 |
|---|---|---|---|
| `PlayerSpawn` | (0, 0) 착륙 광장 | 시작 · 월드맵에서 들어올 때 | `:222` |
| `NpcLumi` | (−6, −12) 지도탑 아래 | m01·m02·m05 | `:223` |
| `NpcBau` | (−14, −4) 끊긴 다리 앞 | m03 | `:224` |
| `NpcSol` | (10, 6) 빵집 문 앞 | m04 | `:225` |
| `MissionBoard` | (4, −2) 광장 게시판 | 스테이지 바로 고르기(= `hub.stage_board_anchor`) | `:226` |
| `WindRoadGate` | (0, −20) 섬 북쪽 끝 | 바람길 정거장(W2로). `WindRoadRibbon`은 s10 완료 때 보임 | `:227` |
| `FlagWaving` · `LumiMapOnTower` · `BridgeFixed` · `BokoStatue` | 광장 · 지도탑 · 끊긴 다리 · 지도탑 옆 | 미션 완료로 보이는 소품(`hub.state_props`) | `:228` |
| `Bell01`~`Bell08` | 아래 | 바람방울(DM-GD-03 — **보류**) | `:229`, `:231-240` |

- 바람방울 8곳: 광장 분수 위(점프) · 빵집 지붕(통→차양→지붕, 점프 2단) · 지도탑 뒤 절벽 끝 · 연못 징검돌 끝(점프 3회) · 큰 나무 뒤 · m03 후 다리 너머 전망대 섬 · 바위 기둥 사이 틈 · 섬 아래 매달린 작은 바위(점프+달리기)(`:233-240`). 바람방울 범위 결정 OD-28은 "Phase 6 전"(`OPEN_DECISIONS.md:68`) — **아직 미결정**.
- 스테이지 입구: **별도 입구 오브젝트는 문서에 없다.** 진입 경로 = NPC 미션(말 걸기 → 미션 카드 → [출발!], GAME_DESIGN `:319-325`) + `MissionBoard`(`:226`).
- 잠금 표시: W1 문서에 없음. GAME_DESIGN: NPC 머리 위 `!` 노랑 = 새 미션 / `…` = 진행 중 / `✓` = 완료(GAME_DESIGN `:321`). 바람길 정거장은 해금 시 빛남(GAME_DESIGN `:291`).

### GAME_DESIGN에서 보충(W1 문서 밖)

- 크기 약 48 × 48 m, 높이 차 0~3 m, 끝에서 끝 약 15초(GAME_DESIGN `:287`). 구역 그림: 바람길 정거장(북) · 바우의 공사장(끊긴 다리) · 루미의 지도탑 · 솔 할머니 빵집 · 착륙 광장 · 모험 게시판 · 가장자리 절벽(GAME_DESIGN `:274-283`).
- NPC는 서로 10 m 이상 떨어짐(GAME_DESIGN `:289`). 첫 진입 길 안내 반짝이 길(UI_UX_SPEC, GAME_DESIGN `:293`).
- 허브 변화 표(GAME_DESIGN `:338-342`): m01 광장 바람 깃발 펄럭 · m02 지도탑 꼭대기 새 지도 · m03 끊긴 다리가 이어져 전망대 섬으로 · m04(s10) 빵집 굴뚝 연기 + 바람길 정거장 빛남 + 바람 리본 · m05 지도탑 옆 금색 보코 동상.
- 지형 요소(`:23`): 잔디 윗면 + 흙 옆면 타일 블록, 낮은 언덕(0~2), 작은 연못(물), 큰 바위 기둥, 나무 상자·바위, 섬 아래 구름바다. 분위기(`:22`): 작은 마을, 나무 다리, 빵 굽는 연기, "바람 깃발·풍차 없는".
- **허브 씬은 스크립트를 가질 수 없다**(D-030, `docs/_shared/BRIEF.md:56` — 실행 가능한 데이터도 금지).

---

## 7. 에셋 목록 (문서 요구 vs 기존 절차적 에셋)

기존 함수는 `presentation/procedural/*.gd`의 `func` 이름(grep), Core 자산 키는 `core/data/assets/asset_keys.json`.

### 7-A. 퍼즐 보드(스테이지)

| 요구 | 문서 근거 | 기존 | 상태 |
|---|---|---|---|
| 타일 ground·goal·wall·water, 높이 기둥 | `:24`, 각 보드 | `lowpoly_puzzle.gd` `tile_ground`·`tile_goal`·`tile_wall`·`tile_water`·`tile_pillar` | 있음 |
| 목표 깃발 | `:38` accent | `piece_goal_flag`(goal 타일에만 그림 — `presentation/puzzle/board_view.gd:73-74`) | 있음 (s12 주의 — §12) |
| gem · coin · package · switch | 보드 | `piece_gem`·`piece_coin`·`piece_package`·`piece_switch` | 있음 |
| bridge | s07·s11 | `lowpoly_props.gd` `bridge`(`core.visual.bridge`) | 있음 |
| obstacle rock / crate | s08·s12 | `rock_large` / `piece_crate`(`presentation/puzzle/entity_view.gd:83-84`, `:118`) | 있음 |
| timed_platform 구름 + 박자 구슬 | s10 `:1654`, 힌트 `:1684` | `lowpoly_props.gd` `cloud`(`core.visual.timed_platform`), 박자 구슬 `presentation/hud/board_overlay.gd` | 있음 |
| 보드 위 NPC(솔·루미) | s09·s11 | `core.visual.npc` → `entity_view.gd`가 고정 키 `core.rig.npc_basic`로 리그 생성(`presentation/puzzle/entity_view.gd:18`, `:78-79`) | 있음. 단 world.json `appearance`(몸 색·액세서리)를 보드에서 반영하는 코드는 보지 못함 — 추측: 솔/루미 구분 표시 추가 필요 |
| 방향 화살표·회전 궤적 | `:451`, `:479` | `piece_arrow`·`piece_turn_arc` | 있음 |
| 보석 "덤불 속 + 손 아이콘 말풍선" 모양 | GAME_DESIGN `:616` (R2-013) | `piece_gem`만 | **추측: 새로**(손 아이콘 표시) |

### 7-B. 캐릭터 · 꾸미기

| 요구 | 근거 | 기존 | 상태 |
|---|---|---|---|
| NPC 리그 `core.rig.npc_basic` | `:103-110` | asset_keys `core.rig.npc_basic` → `procedural:npc_basic` | 있음 |
| 액세서리 `acc_map_roll`·`acc_hardhat`·`acc_bread_hat` | `:72`, Q-W1-03 `:2304` | `lowpoly_cosmetics.gd` 같은 이름 3개 + asset_keys `core.mesh.*` | 있음(Q-W1-03 "Phase 2 asset_keys 작성 때"는 이미 반영됨) |
| 탱글이(컷신·카메오) | `:205`, `:242` | `core.rig.tangly` → `procedural:npc_tangly` | 있음 |
| 보코 | 전반 | `core.rig.boko`, `boko_parts.gd` | 있음 |
| 잎사귀 모자 `core.mesh.hat_leaf` | `:170` | `lowpoly_cosmetics.gd` `hat_leaf` + asset_keys | 있음 |

### 7-C. 허브 3D

| 요구 | 근거 | 기존 | 상태 |
|---|---|---|---|
| 섬 지형·언덕·잔디/흙 블록 | `:23`, GAME_DESIGN `:287` | `lowpoly_terrain.gd` `island_hub`·`island_chunk`·`island`·`hill`·`tile_block` | 있음(배치는 새로) |
| 나무·바위·풀·꽃·울타리 | `:23`, Bell05 | `tree_round`·`tree_pine`·`rock_small`·`rock_large`·`grass_tuft`·`flower`·`fence` | 있음 |
| 빵집(굴뚝 포함) | `:225`, `:242` | `house_small`(주석: "빵집·우체국 같은 집 한 채 … 굴뚝" — `lowpoly_props.gd:122`) | 있음 |
| 구름바다 | `:22`, `:43` | `cloud` | 있음 |
| 다리(끊긴/이어진 `BridgeFixed`) | `:224`, `:228` | `bridge` | 있음(끊긴 상태 모양은 추측: 새로) |
| 연기(빵집 굴뚝, m04) | GAME_DESIGN `:341` | `boko_parts.gd` `fx_smoke`(보코용 FX) | 추측: 재사용 가능 |
| 바람 깃발 `FlagWaving` | `:228` | `boko_parts.gd` `flag_pole`·`flag_cloth`, `acc_flag` | 추측: 재사용 가능 |
| **지도탑**(+ `LumiMapOnTower` 지도) | `:223`, `:228` | 없음 | **새로** |
| **모험 게시판** `MissionBoard` | `:226` | 함수 없음(테스트 허브는 상자 — `explore_object_view.gd:3`) | **새로**(추측) |
| **바람길 정거장** `WindRoadGate` + **바람 리본** `WindRoadRibbon` | `:227` | 없음 | **새로** |
| **보코 동상**(작은 금색 보코) `BokoStatue` | `:228`, GAME_DESIGN `:342` | 보코 리그 | 추측: 보코 메시 + 금색 재질로 새로 |
| 연못·징검돌, 분수, 바위 기둥, 전망대 섬 | `:23`, `:233-240` | `tile_water`·`rock_*`·`island_chunk` | 일부 재사용(분수는 **새로**, 추측) |
| 바람방울 Bell01~08 | `:229-240` | 없음 | **보류**(DM-GD-03, OD-28 미결정) |

### 7-D. 2D · 소리 · 음악

| 요구 | 근거 | 기존 | 상태 |
|---|---|---|---|
| 월드 아이콘 `assets/ui/world_icon.png` | `:82` | 없음 | **새로**(모듈 검증 `REF_RESOURCE_NOT_FOUND` 대상 — `core/application/module/module_validator.gd:350`, `:359-363`) |
| 업적 아이콘 `assets/ui/ach_world_complete.png` | `:165` | 없음 | **새로** |
| 꾸미기 아이콘 `assets/ui/cos_hat_leaf.png` | `:170` | 없음 | **새로** |
| 모듈 썸네일(manifest `thumbnail`) | 문서에 없음(견본 `assets/ui/thumbnail.png`) | 없음 | **새로**(추측 — manifest 필수 필드) |
| 음악 `assets/audio/music_adventure_island.ogg` — 우쿨렐레·마림바·손뼉 110 BPM(추정) 장조, 계획 중/실행 중 2레이어 | `:26`, `:89`, GAME_DESIGN `:945`, `:951-952` | `assets/audio/`에는 `sfx`만 있음 | **새로**(검증 대상 `module_validator.gd:351`). 2레이어면 스템 2개(추측). 확보 방안은 사용자 결정 Q-GD-05(GAME_DESIGN `:954`) |
| 앰비언스 `assets/audio/amb_breeze.ogg` | `:90` | 없음 | **새로**(검증 대상 `module_validator.gd:352`) |
| 효과음 | W1 문서에 W1 전용 효과음 목록 없음 | Core `core.sfx.*` 9개(foot_grass·jump·land·interact·ui_tap·success_1~3·fail) | W1 문서 범위 밖. UI_UX_SPEC이 요구하는 `core.sfx.cloud_puff`(`docs/game-design/UI_UX_SPEC.md:931`)는 asset_keys에 없음(Core 몫) |

---

## 8. 검증 상태 (§5, `:2191-2294`)

- **방법**(`:2195-2207`): 저장소의 Python 시뮬레이터 `docs/game-design/worlds/sim/`(`boko_sim.py` 시뮬레이터·실행기·프로그램 검증·별 공식, `search.py` par 최적성, `w1_stages.py` 스테이지 원본, `verify.py` 검증, `gen_w1*.py`·`build_w1_doc.py` 문서 생성). 재현 `python3 verify.py` → `ALL OK`. 실행 2026-11-28(macOS 27.2, Python 3.14.6). par 최적성은 (칸·방향·인벤토리·오브젝트 상태·`tick mod L`) 위 다익스트라.
- **"기준 해답 30개"**: 12 스테이지의 `reference_solutions` 합계 = 성공 18 + 실패 예시 12. 30개 모두 기대(성공 여부·별·블록 수·명령 수 / `failure_code`)와 일치, 검사 항목 **237개 실패 0**(`:2209-2216`; `sim/out/verify.json` `checks 237, ok true`로도 확인). 검사 항목에는 보드 ≤ 8×8, 팔레트 L1만, 새 팔레트 블록 ≤ 1(s02 사유), `input_limits` 형식, `x_` 필드 없음, `reveal_solution_prefix ≤ ⌊par/2⌋`, `max_blocks ≥ par + 2`, 코인이 par 경로 위, D-031 감지 48경우 등(`:2211`).
- **Phase 0 임시 검증**: "게임 코드(BoardSimulation·ProgramInterpreter)가 아니며, 이 결과로 Phase 4 테스트를 대신하지 않는다(Phase 4에서 두 결과를 대조하는 기준선)"(`:2193`, `:11`). 정식 = Phase 4 GdUnit4 + BoardSimulation(`:11`).
- **확정 규칙과 바뀐 점 R1~R20**(`:2273-2294`) 요약: VM-R3 막힌 단위 뒤 건너뜀(s06·s11 실패 해답 명령 수 변경) · 빈 곳/물 낙하는 높이 무관 · 부딪힘 = 경고 · `jump` 앞 1칸 ±1 · `interact` 첫 후보 · 코인 자동 · `on_goals_met`(s01·s02·s11)로 s01 해답 교체 · 잠긴/안 잠긴 시작 블록도 par 포함(s02·s11) · `max_steps` 10000·`max_commands` 권고 · s10을 `timed_platform`으로 재설계 · `tick += 1` 먼저 · 구름 위 소멸 = 엄격 해석(확정) · 빈손 NPC `interact` = 말하기 · `sense_blocked` `tick + 1` · `palette.input_limits`(s01~s03) · `tick mod L` · W2 해금 s11→s10 · 로컬라이즈 키 영역 정리.
- **P3 엔진에서 다시 돌려야 하는 이유(문서에 있는 것)**: 위 시뮬레이터는 별도 Python 구현이고 기준선일 뿐이며, 정식 검증은 Phase 4의 실제 BoardSimulation 테스트(`:11`, `:2193`; `sim/README.md` 2행). TEST_PLAN은 `tests/module/test_reference_solutions.gd`(스테이지 1개 = 동적 케이스 `SOLVE:<stage_id>`)를 **P4(W1)**에 둔다(`docs/quality/TEST_PLAN.md:162`, `:68`).
- 문서 밖 관찰(계획에 영향):
  - `tests/module/` 폴더가 아직 없다(`test_reference_solutions.gd`·`test_content_rules.gd`·`content_rules.json` 미작성).
  - `core/domain/stage/star_rater.gd:3-6`은 **스텁**(`return 0`, "구현 P4(ST-T)") — `expect.stars` 대조는 P4 별점 구현 뒤에야 가능. `two_star_block_slack`을 읽는 `.gd` 코드가 없다(grep 0).
  - 추측: 시뮬레이터는 11-28 규칙 기준이라 그 뒤 P3 엔진 구현 중 바뀐 세부(있다면)는 재실행으로만 드러난다.

---

## 9. 미점검 스케치 · 미결정 표시 (전수)

`스케치`·`미점검`·`TBD` 표시는 **W1 문서에 0건**(W1은 "완전 명세", 스케치는 W2~W4 문서). 대신 아래 표시들이 있다.

| 줄 | 표시 | 내용 |
|---|---|---|
| `:9` | 상태 Proposed | 문서 상태 "Proposed · 2026-11-28" |
| `:11` | Phase 0 임시 / Phase 4 | 모든 시뮬레이션 결과는 Phase 0 임시, 정식은 Phase 4 자동 테스트 |
| `:26` | (추정) | 음악 110 BPM 추정 |
| `:30` | Phase 2에서 재조정 | 팔레트 값은 Compatibility 렌더러 기준으로 Phase 2에서 재조정(GAME_DESIGN §9.3) |
| `:72` | 후보 | 액세서리 메시 키는 asset_keys에 추가할 후보(DM-GD-11) — 실제로는 이미 asset_keys에 있음 |
| `:180` | **보류** | 바람방울 8개 DM-GD-03 보류(U-DM-18, Q-GD-09) → world.json에 없음 |
| `:190` | 추정 | 컷신 길이 30~40 s |
| `:191` | 제안 | 컷신 키 영역 DATA_MODEL §3.2 추가 제안(DM-GD-14) — DATA_MODEL `:249`에 수용됨 |
| `:194` | 제안 · 후보 | 훅 없을 때 그림 카드 자막 대체(U-UX-20 해소 후보) — DATA_MODEL `:249`에 수용됨. UI_UX_SPEC `:262`·`:1376`은 아직 "미결정 U-UX-20"으로 적혀 있음(문서 간 불일치) |
| `:229` | DM-GD-03 | Bell01~08 마커 — 보류 기능 |
| `:2191`, `:2193` | Phase 0 임시 검증 | §5 전체 |
| `:2288` | v0.2 미확정 → 확정 | R14 구름 위 소멸 = 엄격 해석 확정 |
| `:2302` | Q-W1-01 확정 | 구름 발판 소멸 규칙 |
| `:2303` | Q-W1-02 확정 | s01~s03 `input_limits` |
| `:2304` | Q-W1-03 | 액세서리 키 — "키 목록 값은 Phase 2 asset_keys 작성 때"(현재 asset_keys에 있음 → 사실상 해소) |
| `:2305` | Q-W1-04 | 튜토리얼 `highlight.ui` 값 → UI_UX_SPEC §5.12·`presets.json` `tutorial_targets`(DATA_MODEL §7.12). 결정 열은 문서 지정만, **`core/data/presentation/`이 비어 있어 presets.json 없음**(관찰) |
| `:2306` | Q-W1-05 | 컷신 키 영역 — 결정자 A2(DATA_MODEL) → DATA_MODEL `:249`에 반영됨 |
| `:2307` | Q-W1-06 **열림** | s02 튜토리얼 t1(일부러 실패하는 실행) 때 실패 연출 대신 코치 마크를 이어 보일지 — 결정자 UI_UX_SPEC(F3) |

관련 문서 밖 열린 항목(W1에 영향):
- OD-28 바람방울·꾸미기 범위 — "Phase 6 전", 결정 칸 비어 있음(`OPEN_DECISIONS.md:68`).
- Q-GD-05 음악·효과음 확보 방안 — 사용자 결정 항목(GAME_DESIGN `:954-962`).
- TEST_PLAN CT-T07 "다음 월드 해금 조건이 앞 월드의 특정 스테이지 하나의 완료에만 묶이지 않는다"(`docs/quality/TEST_PLAN.md:608`) vs W1·GAME_DESIGN의 W2 해금 = `stage_completed s10` 하나(`:177`, GAME_DESIGN `:539`) — **문구상 충돌 가능**(추측: CT-T07의 표 `unlock_rule` 정의를 확인해야 함).

---

## 10. 제작량 추정

### 10-A. 데이터 파일

| 항목 | 수 | 비고 |
|---|---|---|
| `stages/s01.json`~`s12.json` | 12 | 문서에 전체 JSON 초안이 있음 — 옮겨 적기 + 엔진 검증 |
| `world.json` | 1 | `:77-174` 초안 그대로 사용 가능(형식 차이는 §11) |
| `manifest.json` | 1 | 문서엔 `scripts`만(`:197`). 나머지 필드(module_id, module_version, minimum_core_version, display_name, description, thumbnail, entry_scene, stage_list 12, dependencies, learning_categories, supported_locales, content_kind, world_file, trust_level builtin)는 견본 형식에서 새로 작성 |
| `locales/ko.json`·`en.json` | 2 | 아래 키 수 |
| 허브 씬 `scenes/hub.tscn`(추측 경로) | 1 | 스크립트 금지(D-030). 마커 11종 + 바람방울 8(보류) |
| 컷신 스크립트 `scripts/opening_cutscene.gd` | 1 | `CutsceneHook` 상속. **훅 기반 시설이 비어 있음**: `presentation/hook_host/`, `presentation/module_hooks/{facades,hooks,views}/` 모두 빈 폴더(관찰) |

### 10-B. 로캘 키 수 (문서 JSON에서 자동 집계 — 언어당)

| 영역 | 키 수 | 내역 |
|---|---|---|
| 스테이지 `adventure_island.stage.sNN.*` | 72 | 스테이지당 title·briefing·success + hint.1~3 = 6 × 12 |
| 튜토리얼 `adventure_island.tutorial.sNN.n` | 8 | s01 4 + s02 4 |
| 미션 `…mission.mNN.*` | 21 | title 5 + intro 11 + outro 5 |
| NPC `…npc.*` | 11 | name 3 + idle 6 + board_line 2(s09 솔, s11 루미) |
| 학습 목표 `…obj.*` | 16 | title 8 + desc 8 |
| 컷신 `…cutscene.opening.1~6` | 6 | |
| 월드 tagline | 1 | |
| 업적 `…ach.world_complete.name/desc` | 2 | |
| 꾸미기 `…cos.hat_leaf.name` | 1 | |
| **합계(문서 기준)** | **138** | + manifest `display_name`·`description` 2개(추측, 견본 패턴 `<mod>.world.name/description`) ≈ **140 / 언어 → ko+en ≈ 280 문자열** |

- ko 초안이 **문서에 있는 것**: 힌트 36, 튜토리얼 8, 성공 말풍선 12, 미션 대사 16 + 제목 5, 컷신 6, 스테이지 제목 12, 학습 목표 제목 8, 미션 이야기 12줄(briefing 용도로 보임 — 추측).
- ko 초안이 **없는 것**: 학습 목표 desc 8, NPC idle 6(예시 1줄뿐), board_line 2, tagline, 업적 name/desc, 꾸미기 name, NPC 이름 키 값(이름 자체는 있음).
- en: **제목(스테이지 12·미션 5)만 있음** — 나머지 en 약 120개는 새로 작성.
- 새 블록 카드 문장 7개(s01·s02·s03·s04·s05·s06·s10 — `:280`, `:452`, `:628`, `:764`, `:911`, `:1049`, `:1657`)는 스테이지 JSON에 키가 없다. GAME_DESIGN은 "카드 문장은 블록 `description_key`"(Core, GAME_DESIGN `:762`)라 모듈 키가 아니다 — 다만 W1 카드 문장은 스테이지 맥락 문장(예: s03 "보석은 손으로 꺼내야 해!")이라 Core 블록 설명과 맞출지 확인 필요(추측).

### 10-C. 메커닉 · 기능 — 엔진에 이미 있나 (grep 대조)

| W1이 쓰는 것 | `core/data/mechanics/mechanics.json` | `board_simulation.gd` 등 | 판정 |
|---|---|---|---|
| tile ground·void·water·wall·goal | 5개 모두 있음(`default_legend` 같음) | 낙하·물 `board_simulation.gd:556-559`, `:750-753` | 있음 |
| gem·coin·package (수집) | 있음(`collect.mode` interact / coin = enter) | — | 있음 |
| switch `links` → bridge `retracted/extended`, `orientation NS/EW` | 있음 | link 처리 `:376` | 있음 |
| npc `npc_id`·`accepts`·`line_key`, 전달 | 있음(params 3개 일치) | deliver `:894`, `:920`, `:1049` | 있음 |
| obstacle `variant rock/crate` | 있음 | 표시 `entity_view.gd:83` | 있음 |
| timed_platform `period/solid_ticks/phase` | 있음(min/max: period 2~8, solid 1~7, phase 0~7 — W1 값 4/2/1 범위 안) | cycle `:31`, `:486-488`, `:610` | 있음 |
| board `heights` | — | `:281-315` | 있음 |
| 목표 `reach`(cell 지정)·`collect_all`·`deliver` | — | `:421`, `:1017`, `:1033`, `:1049`; `stage_evaluator.gd:9` | 있음 |
| `goals.evaluate` `on_goals_met` | — | `core/application/coding/execution_controller.gd:570`, `run_options.gd:3` | 있음 |
| `palette.input_limits`·`max_blocks` | — | `core/domain/stage/palette_spec.gd:29-82` | 있음 |
| `starter_program`·`execution_limits`·`success_key` | — | `stage_definition.gd:61`, `:77`, `:80` | 파싱 있음 |
| `hints[].highlight_cells/highlight_blocks/reveal_solution_prefix` | — | `hint_definition.gd:25-66` | 파싱 있음 |
| **`stars.two_star_block_slack` / 별 계산** | — | `star_rater.gd` 스텁, slack 읽는 코드 0 | **엔진 추가 필요(P4 ST-T)** |
| **`tutorial[]`(`advance_on` 등)** | — | `stage_definition.gd`의 KNOWN_KEYS에만 있음, `advance_on` 쓰는 코드 0 | **엔진 추가 필요**(추측: 코치 마크 P4) |
| **스테이지 `rewards`·world `rewards`·미션 보상** | — | world는 원본 보관만("내용 검증은 P4" `world_definition.gd:6`), `core/data/progression/` 비어 있음(`rewards.json` 없음) | **엔진 추가 필요(P4)** |
| **`hub.state_props` 표시** | — | `world_definition.gd`·`module_validator.gd`만, presentation 0 | **엔진 추가 필요** |
| **`hub.stage_board_anchor`(게시판)·`intro_cutscene`(컷신 재생)** | — | domain 파싱만, presentation 0 | **엔진 추가 필요** |
| `presentation.camera_preset` `iso_default`·`iso_low` | — | `presentation/camera/camera_tuning.gd:95-100` | 있음 |
| `theme.tile_style "grass"` | — | "presets 대조는 P4"(`world_definition.gd:164`) | 추측: P4 presets 필요 |

결론: **새 메커닉/엔티티 종류는 0개** — W1의 타일·엔티티 13종은 모두 Core에 있다. 추가가 필요한 것은 메커닉이 아니라 별점·보상·튜토리얼·허브 상태 소품·컷신 훅 같은 P4 기능 층이다.

---

## 11. 형식 차이 (문서 초안 vs 견본 `tests/fixtures/modules/p3_engine/engine_lab/`)

### 스테이지 (`stages/s01.json` vs 문서 s01 `:332-436`)

| 항목 | 견본 engine_lab s01 | 문서 W1 초안 | 영향 |
|---|---|---|---|
| 필드 집합 | 17개(`success_key`·`starter_program`·`stars`·`execution_limits`·`presentation`·`tutorial` **없음**) | 23개(위 6개 포함, s12는 `rewards`까지 24) | 6개 모두 `StageDefinition.KNOWN_KEYS`에 있어 경고 없음(`stage_definition.gd:10-12`). 다만 소비 코드가 없는 것 있음(§10-C) |
| `unlock` | `{"mode":"all","requires":[]}`(= 항상 열림) | **`null`**(= `stage_list` 바로 앞 스테이지 성공, `stage_definition.gd:25`, GAME_DESIGN `:542`) | 의미가 다름 — W1은 null이 맞음 |
| `goals.list[].reach` | `{"type":"reach"}` — cell 없음(G 타일 사용) | `{"type":"reach","cell":[x,z]}` 명시 | 둘 다 지원(`board_simulation.gd:421`) |
| `goals.evaluate` | 있음(`on_program_end`) | 모든 스테이지 명시(R8 `:2282`) | 같음 |
| `hints` | 2개, `level`·`text_key`만 | 3개, `highlight_cells`/`highlight_blocks`/`reveal_solution_prefix` 포함 | 지원(`hint_definition.gd`) |
| `reference_solutions[].solution_id` | `"best"` | `"par"` 등 | 이름 관례만 다름 |
| `board.heights` | s01에 있음 | s06·s11에만 | 선택 필드 |
| `palette` | `blocks`만 | `input_limits`(s01~s03)·`max_blocks`(s12) | 지원(`palette_spec.gd`) |
| `kind` | normal | tutorial/normal/challenge | 지원(`stage_definition.gd:9`) |

### 월드 (`world.json`)

| 항목 | 견본 | 문서 초안 | 영향 |
|---|---|---|---|
| `map.icon` | 없음 | `assets/ui/world_icon.png` | 파일 없으면 `REF_RESOURCE_NOT_FOUND` 오류(`module_validator.gd:350`, `:359-363`) |
| `theme.music`·`ambience` | `null` | `.ogg` 경로 | 위와 같음(`:351-352`) — 파일 준비 전엔 null로 두는 선택지(추측) |
| `hub` | `player_spawn`·`camera_preset`·`stage_board_anchor null` 3개 | + `presentation_hook`·`intro_cutscene`·`state_props` | 파싱 있음(`world_definition.gd`), 표시는 없음 |
| `npcs[].appearance` | 없음 | `body_color`·`accessory` | 검증 있음(`module_validator.gd:356` core 키 대조) |
| `missions[].rewards` | `null` | `{coins, xp, items}` | P4 보상 |
| `missions[].outro_keys` | `[]` | 1개씩 | — |
| 최상위 `rewards` | 없음 | `world_complete` | P4 보상 |
| `achievements`·`cosmetics` | `[]` | 각 1개(아이콘 png 경로 포함) | 아이콘 파일 필요 |

### 로캘 · manifest · 허브 씬

- 로캘 파일 형식(견본): `{"format":"boko.locale","schema_version":1,"locale":"ko","namespace":"engine_lab","messages":{…}}` — W1 문서에는 파일 형식 서술 없음(키 이름만).
- manifest: W1 문서는 `scripts` 배열만(`:197`). 견본 manifest에는 `scripts` 없음. `ModuleScriptDecl.HOOKS = ["hub_presentation","cutscene","npc_dialogue"]`(`core/domain/module/module_script_decl.gd:6`) — 문서의 `hook: "cutscene"`과 맞음.
- 허브 씬: 견본 `scenes/hub.tscn`은 루트 `Hub` 아래 `PlayerSpawn`·`NpcPip`(Marker3D)뿐. 그런데 허브 컨트롤러는 `NpcAnchors`·`RecoveryPoints` **그룹 노드 아래**에서 마커를 찾고 npc_id를 마커 이름의 snake_case로 만든다(`presentation/explore/world_hub_controller.gd:27-29`, `:380-400`) — 문서 §3 마커 표에는 그룹 구조·복귀 지점(RecoveryPoints)이 없다. world.json `hub_anchor`("NpcLumi") ↔ `npc_id`("adventure_island.npc_lumi") 연결은 P4 몫으로 보임(추측, 컨트롤러 주석 `"world_id"(P4)` `:16`).

---

## 12. 그 밖의 관찰 (계획 작성자 참고)

1. **s12 도착 칸에 깃발이 안 그려진다**: s12 `goals`의 `reach [5,0]`인데 보드 그 칸은 `.`(ground) — `G` 타일이 없다(`:2040`, JSON `:2080-2185`). 깃발 조각은 goal 타일에만 그린다(`board_view.gd:73-74`). → 타일을 `G`로 바꾸거나 reach 칸 표시를 추가해야 할 수 있음(추측). s03·s09·s11은 도착 목표가 없어 해당 없음.
2. 모듈 폴더 `modules/`는 비어 있음(확인). `adventure_island` 문자열은 presentation에 쓰면 계층 검사 위반(LC-T08 — `docs/quality/TEST_PLAN.md:513`).
3. 스테이지 보드 크기 범위 3×3 ~ 8×8, 높이 0~2는 W1 콘텐츠 규칙(CT-T01·T02, `TEST_PLAN.md:602-603`) — W1 문서 값은 모두 범위 안(최대 7×6, 높이 최대 2).
4. W1 문서 §1의 "s01~s10의 par는 모두 7블록 이하"(`:177`) — 실제 par 블록 최대 7(s05~s08) 맞음.
