# World 4 — 별항구 Space Adventure (`space_adventure`) · 완전 명세 v0.3.2

| 항목 | 내용 |
|---|---|
| 목적 | 월드의 주제·분위기·NPC·미션·허브와 스테이지 12개의 **완전 명세**(보드·높이·엔티티·목표·팔레트·par·`max_blocks`·힌트 3·기준 해답·실패 예시)와 검증 결과 |
| 상위 문서 | `docs/game-design/GAME_DESIGN.md` 2·3·5·7·9.8절 |
| 데이터 정본 | `modules/space_adventure/**`(manifest · world.json · stages · locales · scenes · scripts) — 이 문서의 표와 다르면 데이터가 이긴다(이 문서는 설명) |
| 관련 REQ | REQ-WORLD-001~003·013·014(a~e)·015(a~c)·016·901~903, REQ-PLAY-014·015, REQ-BLOCK-024~026·041, REQ-SAFE-802 |
| 상태 | Proposed · v0.3 2026-12-11 · P5-C4(Phase 5 단계 1a — Core 0.2.0 동결 뒤 단계 2에 병합) · v0.3.1 2026-12-12 단계 2 병합 준비(P5-CQ — 목표 칩 `label_key` 3 · Core 키 `core.var.fuel`·`core.npc.tangly.name`) · **v0.3.2 2026-12-12 단계 6 수정 라운드(P5-C5 — 반박 검토 RA-01 개념 필수성 고침 s04·s08~s11 · RB-09 문구 · RA-02 `minimum_core_version`, G-1′)** |

## 1. 월드 개요

| 항목 | 내용 |
|---|---|
| 주제 (원문 §6) | **함수와 변수** — 함수 정의 · 함수 호출 · 변수 · 변수 변경 · 복합 문제 해결 |
| 학습 목표 | 되풀이되는 묶음에 이름을 붙여(함수) 여러 곳에서 부른다 · 숫자를 기억해 두고(변수) 바꿔 가며 쓴다 · 간단한 계산(+ − ×)과 비교(< = >) · 마지막 구간(L5)에서 복합 조건(그리고·또는·아니다)과 함수 재사용으로 큰 문제를 푼다 |
| 이야기 | 하늘이 별로 바뀌는 군도 꼭대기의 별항구. 탱글이의 재채기로 별자리 지도가 엉켜 별돛배가 뜨지 못한다. 노바 선장의 조종 훈련과 계산 로봇 셈의 계산 교실을 거쳐 별자리를 다시 잇고, 마지막에 하늘 꼭대기 구름 둥지의 탱글이와 "바람의 춤"을 춘다(엔딩 — 2.4절) |
| 분위기 | 별빛 가득하지만 **어둡지 않은** 밝은 남보라 하늘, 달빛 같은 흰 패널 발판, 청록 신호등, 둥실 떠 있는 작은 행성 장식. 무서운 우주(블랙홀·외계 괴물) 없음. 별돛배는 돛단 둥근 배(로켓 아님), 셈의 머리는 둥근 화면(상자 머리 로봇이 격자 위에 서는 구성 피함 — GAME_DESIGN 9.8절 독자 IP) |
| 지형 | 달빛 패널 발판(높이 0~3), 도킹 패드(장치), 연료 전지, 별보석(`gem` — v0.3.2: 이야기 낱말을 Core 아이템 이름 '보석'과 맞춤, Q-P5-9 · RB-09), 별빛 열쇠·문, 다리 스위치, 별 사이 하늘(빈 곳) |
| 메커닉(BRIEF §5) | tile: `ground` `void` `goal` / entity: `device`(도킹 포트·돛·신호등·바람 장치) `fuel_cell` `gem`(별보석) `key` `door` `switch` `bridge`, 스테이지 `resource_rules.fuel`(s06) |
| NPC | **노바 선장**(안내, "먼저 계획부터!") · **셈**(계산 로봇, "기억해 둘게! 지금 3이야") · **탱글이**(m04 · 엔딩) — 2절 |
| 블록 범위 | L1~L3 + L4(함수·변수·계산·비교) + **L5는 s09~s12**(`logic_and` `logic_or` `logic_not`, D-019). **새 블록은 스테이지마다 1개, 짝이 꼭 필요할 때만 2개**(QD-7): s01 `function_call` · s02 `function_define` · s05 `value_variable`+`variable_change` · s06 `variable_set`+`op_add` · s07 `op_subtract` · s08 `compare_equal`+`compare_less` · s09 `op_multiply`+`compare_greater` · s10 `logic_and` · s11 `logic_or`+`logic_not` (`value_number`는 숫자 칩 — 새 블록으로 세지 않음, GAME_DESIGN 5.1절 원칙 1) |
| 팔레트를 일부러 줄인 곳(원칙 3 — 도입·연습에서 대체 블록을 뺀다) | s01 점프 없음(패드는 '도킹' 함수로만) · **s02·s03·s05·s06·s07 감지·조건·될 때까지·계속 반복 없음**, s04는 `만약`·`아이템?`만(5절 — 벽 따라가기 · '아이템 될 때까지 앞으로' 같은 감지 반복 풀이가 함수·변수 없이 풀어 버린다) · s06·s07 `variable_change` 없음(정하기 + 계산으로 바꾸게) · s07 `op_add` 없음(빼기에 집중) · s08 `N번 반복`·`계속 반복`·`목표?`·`막혔나?` 없음(세며 반복하게) · **v0.3.2(RA-01 — 근거 5.2절)**: s04·s08 `block_limits {interact: 1}`(손 블록 하나 — '모든 칸 손'·함수 묶음 풀이를 막음) · s09 `variable_change`·감지 셋·`만약`·`만약-아니면`·`계속 반복` 없음 + `block_limits {repeat_times: 1, function_call: 1}` + `max_variables 1`(감지로 반복을 끝내거나 함수를 세 번 불러 비교를 피하지 않게) · s10 = L1 + `될 때까지` + 감지 셋 + `만약` + `그리고`만(N번·계속 반복·함수·변수·계산·비교 없음) + `block_limits {if: 1, repeat_until: 1}` · s11 = L1 + `N번 반복` + `될 때까지` + 감지 셋 + `만약` + 논리 셋(계속 반복·함수·변수·계산·비교 없음) + `block_limits {if: 1, repeat_times: 1, repeat_until: 2, interact: 2}` |
| 스테이지 | 12개 — 일반 8(s01~s08) + L5 구간 4(s09~s12, s12 = 최종 도전·엔딩 · `solve_together` 노바) |
| Core 버전 | `minimum_core_version` **0.2.1**(v0.3.2 — RA-02 · D-103 ②: 동결 Core 0.2.0에서는 변수 스테이지를 화면 조작으로 끝까지 풀 수 없었다 — D-101. 목표는 **0.2.2** — s07·s12 「변수 만들기」 키보드 길(RB-01)이 Core PATCH 0.2.2에 들어가면 올린다) · 0.2.0 때부터 쓰는 것: 새 자산 키 · `completion.finale` · `solve_together` · `hidden_when` — GAME_DESIGN 9.8절, DATA_MODEL 7.8·8.2절) |

### 1.1 색 팔레트 (`theme.palette` + 보조색)

| 이름 | 값 | 쓰는 곳 |
|---|---|---|
| sky_top | `#3B3F9E` | 밝은 남색 별하늘(검정 금지) |
| sky_bottom | `#8A7BE0` | 보랏빛 은하수 |
| tile_top | `#D3DCEB` | 달빛 패널 |
| tile_side | `#7A86A8` | 패널 옆면 |
| accent | `#4DF0FF` | 청록 신호등 — 목표·발밑 화살표 |
| fog | `#5A5FB8` | 먼 별 안개 · s08 퍼즐 안개 |
| 보조 planet | `#FF8FB1` | 작은 행성 장식 |
| 보조 star | `#FFF6C2` | 별보석·별빛 |
| 보조 fuel | `#7CF07A` | 연료 전지 |

## 2. 학습 목표 · NPC · 미션 · 엔딩

| objective_id | category | level | 제목(ko / en) | 원문 주제 | 스테이지 |
|---|---|---|---|---|---|
| `space_adventure.obj_func_call` | functions | 4 | 함수 부르기 / Calling functions | (b) 함수 호출 | s01·s02 |
| `space_adventure.obj_func_define` | functions | 4 | 함수 만들기 / Making functions | (a) 함수 정의 | s02·s03·s04 |
| `space_adventure.obj_variable` | variables | 4 | 변수에 숫자 기억하기 / Remembering numbers | (c) 변수 | s05·s06 |
| `space_adventure.obj_variable_change` | variables | 4 | 변수 바꾸기 / Changing variables | (d) 변수 변경 | s05·s07·s08 |
| `space_adventure.obj_math` | variables | 4 | 간단한 계산과 비교 / Simple math and compare | 원문 L4 간단한 계산 | s06·s07·s08·s09 |
| `space_adventure.obj_problem` | problem_solving | 5 | 여러 개념 묶어 풀기 / Putting it all together | (e) 복합 문제 해결 | s09~s12 |
| `space_adventure.obj_logic` | problem_solving | 5 | 그리고·또는·아니다 / And, or, not | L5 복합 조건 | s10·s11·s12 |
| `space_adventure.obj_reuse` | problem_solving | 5 | 함수 다시 쓰기 / Reusing functions | L5 함수 재사용 | s12 (함수를 두 반복에서 다시 부르는 연습은 s03·s04) |

| NPC (`npc_id`) | 리그 · 겉모습(Core 키 — GAME_DESIGN 9.8절) | 허브 자리 | 역할 |
|---|---|---|---|
| 노바 선장 / Captain Nova `space_adventure.npc_nova` | `core.rig.npc_cone` · 몸 `#5B7BE8` · `core.mesh.acc_round_helmet` | `NpcNova`(조종 훈련장) | 월드 안내 · m01·m03 · s12 함께 풀기 |
| 셈 / Sem `space_adventure.npc_sem` | `core.rig.npc_box` · 몸 `#F2B33D` · `core.mesh.acc_number_screen`(둥근 화면) | `NpcSem`(계산 교실) | 변수 담당 · m02 |
| 탱글이 / Tangly `space_adventure.npc_tangly` | `core.rig.tangly` · 몸 `#F4F1FF` | `NpcTangly`(구름 둥지 쪽) | m04 · 엔딩. 이름 키 = Core 키 `core.npc.tangly.name`(Core 0.2.0 — D-099, 모듈 키는 지움) |

| mission_id | NPC | 미션 제목 (ko / en) | stage_ids | 수락 대사(ko) | 미션 보상 |
|---|---|---|---|---|---|
| `space_adventure.m01` | 노바 | 별돛배 조종 훈련 / Pilot Training | s01~s04 | "어서 와, 보코! 나는 노바 선장이야." / "별돛배를 띄우려면 조종 훈련부터!" / "먼저 계획부터! 같은 일엔 이름을 붙이자." | 코인 20 · XP 30 |
| `space_adventure.m02` | 셈 | 셈의 계산 교실 / Sem's Number Class | s05~s08 | "안녕! 나는 계산 로봇 셈이야." / "숫자를 기억해 두면 편해. 지금 1!" / "같이 세고, 더하고, 빼 보자!" | 코인 20 · XP 30 |
| `space_adventure.m03` | 노바 | 별자리 잇기 / Connect the Stars | s09~s11 | "엉킨 별자리를 다시 이어야 해." / "다 배운 걸 합칠 때야, 보코!" | 코인 20 · XP 30 |
| `space_adventure.m04` | 탱글이 | 탱글이와 바람의 춤 / Dance with Tangly | s12 (최종 도전) | "…나랑 놀아 줄 거야?" / "바람길을 한 번에 이어 줘. 같이 춤추자!" | 코인 50 · XP 60 + `core.cos_acc_tangly`(지급 기록만 — 모양 P6, Q-P5-14) |

월드 해금·완료·보상(GAME_DESIGN 7.1·7.4절): 해금 = `stage_completed: mystery_forest.s09` · 완료 = 모든 스테이지 · `completion.cutscene: "ending"` · **`completion.finale: true`**(이야기의 마지막 월드 → 컷신 뒤 끝 화면) · `world_complete` 코인 100 · XP 150 + `space_adventure.cos_hat_bubble`(우주 헬멧 — `core.mesh.hat_bubble`, `visual.color` null: 꾸미기 색이 반투명 유리까지 칠하는 Core 문제 CR-WB1이 고쳐질 때까지) · 업적 `space_adventure.ach_world_complete`.

### 2.4 엔딩 이야기 컷신 `ending` (trigger `world_complete` — s12 성공 = 월드 완료)

`modules/space_adventure/scripts/ending_cutscene.gd`(CutsceneHook — `schedule` 사슬만, while·await·static 없음, Queen 승인 대상), 6장면 약 33 s, 첫 장면부터 건너뛰기(Core). 끝나면 Core가 끝 화면(`ending`) → 월드맵(UI_UX_SPEC 2.4절). 훅을 못 쓰면 Core 그림 카드 + 아래 자막 차례(대체 — Q-P4-9).

| # | 말하는 이 | 자막(ko / en) | 카메라 · 배우(허브 마커) |
|---|---|---|---|
| 1 | 내레이션 | 고친 별돛배가 하늘 꼭대기로 떠올라. / The mended starship rises to the top of the sky. | `CamEndingDock` · 보코 `BokoShipSpot` · 노바 `NovaDockSpot` |
| 2 | 탱글이 | …미안해. 같이 놀고 싶었을 뿐이야. / ...I'm sorry. I just wanted to play. | `CamEndingNest` · 보코 `BokoNestSpot` · 탱글이 `TanglyNestSpot` |
| 3 | 보코 | 괜찮아! 우리 방금 같이 춤췄잖아. / It's okay! We just danced together! | 보코 success |
| 4 | 탱글이 | 이제 박자 맞춰 바람을 불어 줄게! / From now on, I'll blow the wind in rhythm! | 탱글이 jump |
| 5 | 내레이션 | 네 섬이 가까이 모이고 바람길이 빛나. / The four islands gather and the wind roads glow. | `CamEndingSky` |
| 6 | 노바 | 저 구름 너머에 새 섬이 보여. 다음 섬으로! / New islands beyond the clouds. On to the next! | `CamEndingFar`(새 섬 실루엣 자리 — 원문 §7 Plug & Play) |

## 3. 허브 (`scenes/hub.tscn` — 스크립트 없는 Node3D + Marker3D 70개, 모양 = world.json `hub.props` 25)

약 40×40 m, 높이 0(낮은 중력 구역 · 실시간 칠판 = P6 — D-094). 앞 = −Z.

| 구역 | 마커(x, z m) | 소품(`props` — Core 자산 키, `variant`) | 허브 변화(`state_props`) |
|---|---|---|---|
| 착륙 데크(가운데) | `PlayerSpawn`(0, 2) · `LandingDeck`(0, 1) · `MissionBoard`(4, −1) · `Stardust`(데크 위 3 m) | `core.mesh.island_hub` `0/21` · `core.mesh.space_deck_panel` `0/5` · `core.mesh.mission_board` · `core.fx.stardust` | — |
| 조종 훈련장(서북 — 노바) | `NpcNova`(−9, −7) · `TrainingRings`(자식 3) · `SignalLightsOff`/`On`(자식 3) | `core.mesh.space_training_ring` `0/1.6` · `core.mesh.space_signal_light` `0`/`1` | m01 완료 → 꺼진 신호등 `hidden_when` · 켜진 신호등 `visible_when` |
| 계산 교실(동북 — 셈) | `NpcSem`(9, −6) · `Blackboard`(12, −9) · `ClassDeck` | `core.mesh.space_blackboard`(글자 없는 무늬) · `space_deck_panel` `0/3` | — |
| 별자리 관측대(북) | `ObservatoryDeck` · `Telescope`(−2, −15) · `Antenna`(4, −16) · `ConstStar1~4`(한 자리 (0, 6.5, −16.5) — 원점 = 네 조각 전체 아래 가운데, P5-WB) | `core.mesh.space_telescope` · `core.mesh.space_antenna` · `core.mesh.space_constellation` `0`~`3`(조각 1~4개) | m0k 완료 → 모양 k−1 `visible_when`, 다음 미션 완료 → `hidden_when`(지금 모양 하나만) |
| 출항 부두(남동 — 별돛배) | `StarshipBroken`/`StarshipFixed`(9, 12) · `DockDeck` · `NestCloud` · `NpcTangly`(13, 13) | `core.mesh.space_starship` `0`(고장)/`1`(고친) · `core.mesh.cloud` | m03 완료 → 고장 난 배 `hidden_when` · 고친 배 `visible_when` |
| 둘레 | `WindRoadGate`(0, 17) · `PlanetOrbs`(자식 4, 공중) · `MoonRocks`(자식 5) · `SkyClouds` · `FarIslands` · `RecoveryPoints`(5) · `FallLimit`(y −4) | `core.mesh.wind_gate` · `core.mesh.space_planet_orb` `1/1.2` · `core.mesh.rock_small` · `core.mesh.cloud` · `core.mesh.island_chunk` | — |
| 엔딩 컷신 자리 | `CamEndingDock` · `BokoShipSpot` · `NovaDockSpot` · `CamEndingNest` · `TanglyNestSpot` · `BokoNestSpot` · `CamEndingSky` · `CamEndingFar` | — | — |

- 새 Core 자산 키(`space_*` · `acc_round_helmet` · `acc_number_screen` · `hat_bubble` · `fx.stardust`)는 Core 0.2.0(P5-WB 생성기)과 함께 들어온다 — 그 전에는 검증기가 `REF_UNKNOWN_CORE_ASSET_KEY`(동결 대기). 바람방울 8개 자리는 P6(OD-28).

## 4. 스테이지 목록

> 보드 표기: `>v<^` 보코 시작(방향) · `d` 장치 · `*` 별보석 · `f` 연료 전지 · `k` 열쇠 · `D` 문 · `s` 스위치 · `=` 다리 · `G` 도착 칸 · `.` 땅 · `_` 빈 곳 · `h` 높이 행. 목표는 모두 `on_program_end`. par = 기준 해답 `par`의 (블록, 명령) — `value_number`는 세지 않는다(BD-3). `max_blocks` = 도전이 아니면 par + 2 이상(QD-7). 검증 결과 = 5절.

| stage_id | 제목 (ko / en) | 미션 | 개념 · 새 블록 | 보드 | 목표 | par | `max_blocks` · 한도 | 도전 |
|---|---|---|---|---|---|---|---|---|
| `s01` | 우주선을 조종하라 / Pilot the Ship | m01 | 함수 부르기 · `function_call` | 8×3 · h 0~1 | `activate_all device` ∧ `reach` [7,1] | 8 / 10 | 10 · `max_functions` 1 | |
| `s02` | 함수로 묶어라 / Make It a Function | m01 | 함수 만들기 · `function_define` | 10×3 | `activate_all device` ∧ `reach` [9,1] | 15 / 29 | 17 | |
| `s03` | 두 번 쓰는 함수 / One Function, Two Loops | m01 | 함수 + 반복(두 곳에서 부르기) | 6×8 | `activate_all device` | 12 / 36 | 14 | |
| `s04` | 똑똑한 함수 / Smart Function | m01 | 함수 안의 조건(W3 복습) | 7×6 | `collect_all gem` ∧ `reach` [2,1] | 13 / 20 | 15 · `interact` ≤ 1 | |
| `s05` | 나선 성운 / Spiral Nebula | m02 | 변수 꺼내 쓰기·바꾸기 · `value_variable` `variable_change` | 7×9 | `reach` [6,8] | 5 / 35 | 7 · 미리 만든 변수 '칸 수' = 1 | |
| `s06` | 연료를 계산하라 / Fuel Math | m02 | 정하기 + 더하기, 연료 · `variable_set` `op_add` | 8×7 | `reach` [0,5] ∧ `resource_at_least fuel 2` | 8 / 24 | 10 · 미리 만든 변수 '연료'(`core.var.fuel`) = 1 · 연료 시작 2 | |
| `s07` | 줄어드는 궤도 / Shrinking Orbit | m02 | 빼기 · `op_subtract` | 9×7 | `reach` [4,2] | 8 / 35 | 10 | |
| `s08` | 별 세기 / Counting Stars | m02 | 세는 변수 + 비교 · `compare_equal` `compare_less` | 12×3 · 안개 2 | `collect_all gem` ∧ `reach` [10,1] | 9 / 16 | 11 · `interact` ≤ 1 · '개수' = 0 | |
| `s09` | 별자리 잇기 / Connect the Stars | m03 | 두 배·크다(L5 시작) · `op_multiply` `compare_greater` | 6×5 · `top_down` 아님 | `activate_all device` ∧ `reach` [0,0] | 12 / 40 | 14 · `repeat_times` ≤ 1 · `function_call` ≤ 1 · 변수 1개 · 감지 없음 · '크기' = 1 | |
| `s10` | 그리고! / And! | m03 | 그리고 · `logic_and` | 6×5 · h 0~3 | `collect_all gem` ∧ `reach` [1,1] | 9 / 16 | 11 · `if` ≤ 1 · `repeat_until` ≤ 1 | |
| `s11` | 또는, 아니다 / Or, Not | m03 | 또는·아니다 · `logic_or` `logic_not` | 12×3 | `collect_all gem` ∧ 신호등 둘 `entity_state off` ∧ `reach` [11,1] | 8 / 17 | 10 · `if` ≤ 1 · `repeat_times` ≤ 1 · `repeat_until` ≤ 2 · `interact` ≤ 2 | |
| `s12` | 탱글이와 바람의 춤 / Dance with Tangly | m04 | 최종 도전 — 함수·변수·반복·조건·논리 | 7×6 | `activate_all device` ∧ `collect_all gem` ∧ `reach` [4,2] | 16 / 35 | 18 · 함께 풀기 노바 | ★ 도전 |

### 4.1 `space_adventure.s01` 우주선을 조종하라 — 함수 부르기

```text
________   h 00000000
>d..d.dG   h 01001010
________   h 00000000
```
- **이야기**: 노바 "도킹 함수는 내가 만들어 뒀어. 불러 봐!" — 도킹 패드 셋(한 칸 높음, 간격 불규칙).
- **시작 프로그램(잠김)**: 함수 f1 '도킹' = { 점프; 손; 점프 } — 모든 노드 `locked`(제품 검증기는 잠김을 노드마다 본다).
- **팔레트**: W3 블록 − 점프 + `function_call` · `max_functions` 1(팔레트에 `function_define`이 없으면 Core 기본이 0이라 잠긴 정의가 `too_many_functions` — 5.1절 N-C4-1. 검증기 경고 `STAGE_PALETTE_INCONSISTENT` 1건은 의도: 정의는 잠긴 시작 블록으로만).
- **기준 해답**: `par` 부르기 f1 → 앞으로(1) → 부르기 f1 → 부르기 f1 = 8 / 10 · `fail_no_walk`(패드 사이를 안 걸음) `goals_not_met`.
- **힌트**: ① 패드마다 보코가 하는 일이 같지?(패드 칸) ② 패드 앞에서 '함수 부르기'로 도킹을 불러(`function_call` 빛남) ③ 흐린 블록 1개.
- **필수성**: 점프는 잠긴 함수 안에만 있어 높은 패드에 오르는 길은 부르기뿐(도달 가능성 — 크기와 무관).

### 4.2 `space_adventure.s02` 함수로 묶어라 — 함수 만들기

```text
__________
>........G
_d_dd__d__
```
- **이야기**: 남쪽 포트 넷, 간격 1·2·1·3 들쭉날쭉. 팔레트 = L1(기다리기 없음) + `repeat_times` + 함수 블록.
- **기준 해답**: `par` 함수 f1 = { 오른쪽; 앞으로; 손; 뒤로; 왼쪽 } / 앞으로 → 부르기 → 앞으로(2) → 부르기 → 앞으로 → 부르기 → 앞으로(3) → 부르기 → 앞으로(2) = 15 / 29 · `fail_last_port` `goals_not_met`.
- **힌트**: ① 포트에 들를 때마다 하는 일이 같지? ② '함수 만들기'에 포트 들르기를 넣어 봐 ③ 흐린 블록 2개.

### 4.3 `space_adventure.s03` 두 번 쓰는 함수

```text
____.d
____._
____.d
____._
____.d
____._
>.....
__d_d_
```
- **이야기**: 태양 돛이 동쪽 줄에 둘(남쪽 칸), 북쪽 줄에 셋(동쪽 칸). 모퉁이 (4,6) 앞 (5,6)은 전망 발판(땅). 팔레트 = s02와 같음.
- **기준 해답**: `par` 함수 f1 = { 앞으로(2); 오른쪽; 앞으로; 손; 뒤로; 왼쪽 } / 반복 2번{부르기} → 왼쪽 → 반복 3번{부르기} = 12 / 36 · `fail_turn_right` `fell_void`.
- **힌트**: ① 두 줄에서 돛 하나 펴는 일이 같지? ② 함수 안에 돛 하나 펴기 ③ 흐린 블록 2개.
- **설계**: 두 줄의 돛 수가 달라(2·3) 겹친 반복으로 묶을 수 없다. 함수 없이 반복 둘 = 15 > 14.

### 4.4 `space_adventure.s04` 똑똑한 함수 — 함수 안의 조건(W3 복습)

```text
_____._
__G.*._
_____*_
_____._
_____*_
>**.*..
```
- **이야기**: 별보석이 불규칙하게 흩어진 통로 셋(5·4·3칸, 왼쪽으로 꺾음). 팔레트 = L1 + `repeat_times` + `if` + `sense_item` + 함수 · `block_limits {interact: 1}`(v0.3.2 — 손 블록 하나).
- **기준 해답**: `par` 함수 f1 = { 만약 아이템? {손}; 앞으로 } / 반복 5번{부르기} → 왼쪽 → 반복 4번{부르기} → 왼쪽 → 반복 3번{부르기} = 13 / 20 · `fail_plain_walk` `goals_not_met`.
- **힌트**: ① 손 블록은 하나뿐! 별보석마다 쓰려면?(v0.3.2 — 별보석 칸 빛남은 그대로) ② 함수 안에 '만약 아이템?'과 '손'(`if`·`sense_item` 빛남) ③ 흐린 블록 2개.
- **설계**: 함수 없이 반복 셋 = 17 > 15. GAME_DESIGN 5.1절 원칙 3의 "앞 월드 개념을 함께"(함수 + W3 `if`). **v0.3.2(RA-01)**: 빈 칸 손짓은 경고뿐이라 '모든 칸 손'이 안전했다 — R-α `반복5{손; 앞으로}; 왼쪽; 반복4{…}; 왼쪽; 반복3{…}` 11블록 · 넓힌 탐색 `앞으로; 반복2{반복4{손; 앞으로}; 왼쪽}; 반복3{앞으로; 손}` 9블록이 함수 없이 풀었다. 손 블록을 하나로 묶으면 손 하나가 세 통로(길이 5·4·3 — 같은 몸체의 고정 반복으로 덮이지 않음)에 닿는 길은 함수(여러 곳에서 부르기)뿐이다.

### 4.5 `space_adventure.s05` 나선 성운 — 변수 도입

```text
.______
.......
._____.
._..._.
._^_._.
.___._.
....._.
______.
______G
```
- **이야기**: 셈 "칸 수를 1로 기억해 뒀어. 꺾을 때마다 +1!" — 미리 만든 변수 '칸 수'(`core.var.preset_a`, 처음 1, `palette.preset_variables` — 기준 해답 프로그램도 이 변수를 선언에 갖는다: 편집기 `ProgramModel.empty(preset_variables)`와 같게).
- **팔레트**: L1 + `repeat_times` + 함수 + `variable_change` `value_variable` `value_number`.
- **기준 해답**: `par` 반복 7번{ 앞으로(칸 수); 오른쪽; 칸 수 += 1 } = 5 / 35 · `fail_no_change` `fell_void`.
- **힌트**: ① 꺾을 때마다 걷는 칸 수가 어떻게 변해? ② 앞으로(칸 수) 뒤에 '칸 수 바꾸기 +1' ③ 흐린 블록 2개.
- **새 블록 2개 사유**(QD-7): 변수는 '꺼내 쓰기'와 '바꾸기'가 함께 있어야 처음 뜻이 생긴다('정하기'는 셈이 대신 — s06에서 처음).

### 4.6 `space_adventure.s06` 연료를 계산하라 — 정하기 + 더하기, 연료 (원문 예시 「연료를 계산해 목적지에 도착하라」)

```text
____f..f
____^__.
_______.
_______.
_______.
G......f
_______.
```
- **이야기**: 셈 "꺾을 때마다 2칸 멀어져. 연료 2는 남겨!" — 비행 네 번(1·3·5·7칸), 출발 패드마다 연료 전지(그 비행에 쓸 만큼: 1·3·5·7), 시작 연료 2 = 착륙 예비. `resource_rules.fuel {cost_per_move 1, cost_per_jump 1}`.
- **팔레트**: L1(기다리기 없음) + `repeat_times` + 함수 + `variable_set` `op_add` `value_variable` `value_number`(`variable_change` 없음 — 계산으로 바꾸게. 감지 없음 — 연료 전지가 꺾는 자리마다 있어 '아이템 될 때까지 앞으로; 오른쪽'이 변수 없이 풀었다, 5.2절).
- **미리 만든 변수**: '연료'(`core.var.fuel`, 처음 1, `palette.preset_variables` — GAME_DESIGN 8.5절, v0.3.1에서 `core.var.preset_a` '칸 수'를 바꿈: 비행 칸 수 = 그 비행에 쓸 연료). 기준 해답 프로그램도 같은 이름표로 선언한다.
- **기준 해답**: `par` 반복 4번{ 손; 앞으로(연료); 오른쪽; 연료 ← 연료 + 2 } = 8 / 24(도착 연료 = 2) · `fail_no_refuel` `out_of_fuel` · `fail_add_one`(+1) `fell_void`.
- **힌트**: ① 패드마다 연료를 싣고 그 연료만큼 날아(전지 칸) ② '변수 정하기'로 연료를 '연료 + 2'로 정해 둬(`variable_set`·`op_add` 빛남 — v0.3.2 RB-09: 편집기에 없는 "←" 대신 블록 이름) ③ 흐린 블록 3개.
- **목표 칩**(v0.3.1 — Queen Q-CQ-2: 기본 요약 "연료 넉넉히 남기기"는 양을 말하지 않는다): `resource_at_least fuel 2` = `space_adventure.stage.s06.goal.fuel_left` "연료를 2 이상 남기기 / Keep at least 2 fuel". 도착 칩은 기본 "깃발까지 가기".
- **새 블록 2개 사유**: 계산 결과는 담을 곳이 있어야 쓸 수 있어 '정하기'와 첫 계산 기호 '더하기'를 함께.
- **연료가 하는 일**: 연료가 꼭 맞아서(전지 합 16 = 비행 칸 16, 예비 2) **한 칸이라도 돌아가면** 예비가 2보다 작아지거나 연료가 바닥난다 — 그래서 길을 더듬는 풀이(벽 따라가기 — 셋째 비행 끝의 곁길 1칸)가 막히고, 아이는 "얼마나 날지"를 계산해 둬야 한다. 필수성 근거 = 5.2절.

### 4.7 `space_adventure.s07` 줄어드는 궤도 — 빼기

```text
__......_
__.____._
__._G._._
__.__._._
__...._._
_______._
>........
```
- **팔레트**: L1 + `repeat_times` + 함수 + `variable_set` `op_subtract` `value_variable` `value_number`(`variable_change`·`op_add` 없음 — `칸 수 + (−1)`로 피하지 않게).
- **기준 해답**: `par` 칸 수 ← 7 → 반복 7번{ 앞으로(칸 수); 왼쪽; 칸 수 ← 칸 수 − 1 } = 8 / 35(변수는 편집기가 만드는 대로 처음 0 — 정하기가 필요) · `fail_no_shrink` `fell_void`.
- **힌트**: ① 이번엔 칸 수가 늘어나? 줄어들어? ② '변수 정하기'로 칸 수를 '칸 수 − 1'로!(v0.3.2 RB-09) ③ 흐린 블록 1개.

### 4.8 `space_adventure.s08` 별 세기 — 비교와 세는 변수 (재설계 — Q-P5-10)

```text
____________
>**.**.*.*G.
____________
```
- **이야기**: 셈 "별보석 여섯 개를 세고 바로 다음 칸!" — 안개(`presentation.fog_radius` 2 — 안개 안 별보석·깃발은 그리지 않는다, UI_UX_SPEC 6.16절). 옛 "딱 세 개" 문구는 `collect_count`가 "이상"이라 판정할 수 없어 버림 → **모든 별보석 + 여섯째 다음 칸 `reach`**.
- **팔레트**: L1 + `repeat_until` + `if`·`if_else` + `sense_item` + 함수 + 변수·계산 + `compare_equal` `compare_less`(`repeat_times`·`repeat_forever`·`sense_goal`·`sense_blocked` 없음 — 몇 번인지 세며 반복하게. '끝까지 가서 돌아 한 칸'을 막으려 막혔나?도 뺐다, 5.2절) · `block_limits {interact: 1}`(v0.3.2). 미리 만든 변수 '개수'(`core.var.preset_b`, 처음 0).
- **기준 해답**: `par` (개수 = 6) 될 때까지{ 앞으로; 만약 아이템? { 손; 개수 += 1 } } → 앞으로 = 9 / 16 · `less_than` (5 < 개수) 될 때까지 … = 9 / 16(같은 문제의 다른 말투) · `fail_no_count` `fell_void`.
- **힌트**: ① 안개 너머 별보석은 몇 개일까?(도착 칸) ② 주울 때마다 개수 +1, 개수 = 6이면 멈춰 ③ 흐린 블록 2개.
- **새 블록 2개 사유**: '딱 여섯'(같다)과 '여섯보다 적은 동안'(작다)은 같은 세기 문제의 두 말투.
- **설계**: 끝을 알려 주는 감지(`목표?`)와 정해진 횟수(`N번 반복`)·목표 확인 반복(`계속 반복`)을 빼서, 반복을 끝내는 길은 비교뿐이다. 순서 풀이 13 > 11 · '아이템 될 때까지' 함수 풀이 12 > 11. **v0.3.2(RA-01)**: R-α `f1 = {앞으로; 손; 앞으로; 손}` × 5번 부르기(10블록 — 모든 칸 손 + 함수 묶음)가 세지도 비교하지도 않고 풀었다 → 손 블록 하나. 이제 별보석 여섯을 줍는 손은 반복·함수 안에 있어야 하고, 비교 없이 반복을 끝낼 감지는 '아이템?'(다음 별보석에서 멈춤)뿐이라 여섯째 다음 칸에서 멈출 길이 없다('아이템 될 때까지' 함수 여섯 번 = 12 > 11).

### 4.9 `space_adventure.s09` 별자리 잇기 — 곱하기·크다 (L5 구간 시작)

```text
Gd_d.d
_._.dd
_._d^d
_.___.
_d...d
```
- **이야기**: 엉킨 별자리 셋을 잇는다 — 크기 1·2·4의 'ㄷ'(변 셋, 변 끝마다 신호등)을 이어 그리면 나선이 된다. 끝나면 뒷걸음으로 망원경 칸(G).
- **팔레트**(v0.3.2): L1 + `N번 반복`·`될 때까지` + 함수 + `variable_set` 계산(+ − ×) · 비교(= < >)(`variable_change` 없음 — '크기 += 크기'로 피하지 않게 · 감지 셋·`만약`·`만약-아니면`·`계속 반복` 없음) · `block_limits {repeat_times: 1, function_call: 1}` · `max_variables 1` · 미리 만든 변수 '크기'(`core.var.preset_c`, 처음 1).
- **기준 해답**: `par` (크기 > 4) 될 때까지{ 반복 3번{ 앞으로(크기); 손; 오른쪽 }; 크기 ← 크기 × 2 } → 뒤로 = 12 / 40 · `equal_eight` (크기 = 8) … = 12 / 40 · `with_function`('ㄷ'을 함수로) = 14 / 40 ★★ · `fail_add_one`(+1) `fell_void`.
- **힌트**: ① 세 별자리에서 같은 것과 다른 것은? ② '변수 정하기'로 크기를 '크기 × 2'로! 크기 > 4면 끝(`op_multiply`·`compare_greater` — v0.3.2 RB-09: 편집기에 없는 "←" 대신 블록 이름) ③ 흐린 블록 3개.
- **새 블록 2개 사유**: '두 배로 커지는 수'(곱하기)와 '얼마보다 커졌나'(크다)는 한 이야기.
- **설계**: 반복 블록은 하나뿐이라 바깥 반복은 될 때까지(비교)여야 하고, 계속 반복은 목표 칸이 뒤에 있어 넷째 'ㄷ'(크기 8)에서 떨어진다. 곱하기 대신 '크기 + 크기'는 13블록(★★ — 곱하기는 ★★★에 필요). 함수 재사용(L5)은 한 곳에서만 부르면 함수가 블록을 늘리므로 이 스테이지의 필수 개념이 아니다 → `obj_reuse`는 s12. **v0.3.2(RA-01)**: R-α `f1 = {반복3{…}; 크기 ← 크기 × 2}` 세 번 부르기(13블록 ★★)와 넓힌 탐색 `막혔나? 될 때까지{반복3{…}; 크기 ← 크기 × 2}; 뒤로`(11블록 ★★★ — 셋째 'ㄷ' 끝에서 앞이 빈 곳)가 비교 없이 풀었다. `function_call` ≤ 1(기준 해답 `with_function`은 한 번 부름 — 그대로)과 감지·조건·계속 반복을 빼서, 비교 없이 반복을 끝낼 길은 N번 반복(1개 — 안쪽 'ㄷ'이 씀)뿐이다. 바깥을 N번 반복으로 하면 'ㄷ'을 펼쳐 써야 해 17 > 14, 변수가 하나라 1·1·1·2·2·2·4·4·4를 변 하나씩 만드는 셈 풀이도 없다(5.2절).

### 4.10 `space_adventure.s10` 그리고! (재설계)

```text
______   h 000000
_Gk.k*   h 033223
_____.   h 000003
_____.   h 000002
>..k.*   h 001112
```
- **이야기**: 노바 "별보석 그리고 막힌 곳, 둘 다면 왼쪽!" — 계단 길(높이 0~3, 다리 5·3·4칸 — 같은 박자가 되풀이되지 않게): 계단·평지는 점프로, 별보석이 있는 **그리고** 앞이 막힌 모퉁이에서만 줍고 왼쪽. 길 위 별빛 열쇠는 그냥 지나간다(목표 아님).
- **팔레트**(v0.3.2): L1 + `될 때까지` + 감지 셋 + `만약` + `logic_and` · `block_limits {if: 1, repeat_until: 1}`(N번·계속 반복 · 함수 · 변수·계산·비교 없음).
- **기준 해답**: `par` 목표? 될 때까지{ 만약 (막혔나? 그리고 아이템?) { 손; 왼쪽 }; 점프 } = 9 / 16 · `fail_item_only`(열쇠 위에서 돎) `fell_void` · `fail_blocked_only`(계단 앞에서 돎) `fell_void`.
- **힌트**: ① 열쇠 위에서도 돌면 어떻게 될까? ② '그리고' 양쪽에 막혔나?와 아이템? ③ 흐린 블록 2개.
- **설계**: 계단 앞도 '막혔나? = 예'(높이 차 — CODING_ENGINE 8.3절), 열쇠 위도 '아이템? = 예'라 한 감지만으로는 모퉁이를 가를 수 없다. `만약`이 하나뿐이고 `만약-아니면`이 없어 '만약 안의 만약'(같은 뜻)을 쓸 수 없다. **v0.3.2(RA-01)**: R-α `반복5{점프}; 손; 왼쪽; 반복3{점프}; …` 10블록(고정 반복), 넓힌 탐색 `막혔나? 될 때까지{앞으로(2); 점프}; 계속{왼쪽; 반복2{손; 점프; 앞으로}}` 10블록 · `앞으로; 점프; 오른쪽; 반복3{왼쪽; 손; 점프; 점프; 점프}; 앞으로` 10블록(앞뒤를 걸어 다리를 3·3·3으로 맞춤) · '감지 차례로'(`계속{막혔나? 될 때까지{점프}; 만약 아이템?{손; 왼쪽}; 점프}` 9블록)가 논리 없이 풀었다 → N번 반복·계속 반복을 빼고 `될 때까지`를 하나로(바깥 '목표? 될 때까지'가 씀). 한 감지 `만약` 하나와 한 감지 `될 때까지` 하나로는 모퉁이를 가를 수 없다.

### 4.11 `space_adventure.s11` 또는, 아니다 (재설계 — 장치 감지 없이, Q-P5-10)

```text
____________
>k.Dd*s=*d*G
____________
```
- **이야기**: 셈 "아이템 위거나 앞이 막히면 손! 신호등엔 손 대지 마."(v0.3.2 RB-09 — 덫 규칙이 바로 읽히게) — 열쇠·문·별보석 셋, 접힌 다리와 스위치(앞이 빈 곳 = 막혔나? 예 → 한 번 눌러 펼침), **쉬는 신호등 둘**(장치 — 켜면 안 됨, 목표 `entity_state off`). 손 칸(열쇠 1 · 문 앞 2 · 별 5·8·10 · 스위치 6)과 신호등 칸(4·9)은 컴퓨터로 고른 배치다 — '계속{앞으로 k · 손 · 만약 막혔나?{손} · 만약 아이템?{손}}' 박자 풀이(몸체 6블록 이하 6,090개)가 모두 실패하고, 자리를 세어 손을 쓰는 풀이는 신호등이 손 칸을 세 묶음으로 나눠 11블록이다(P5-C4 — **v0.3.2: 이 배치 탐색은 `계속{반복4{손; 앞으로}; 앞으로}`(5블록 — 신호등 칸 4·9가 5칸 간격)를 보지 못했다**, 아래 설계).
- **팔레트**(v0.3.2): L1 + `N번 반복` + `될 때까지` + 감지 셋 + `만약` + `logic_and` `logic_or` `logic_not` · `block_limits {if: 1, repeat_times: 1, repeat_until: 2, interact: 2}`(계속 반복 · 함수 · 변수·계산·비교 없음).
- **기준 해답**: `par` 목표? 될 때까지{ 만약 (아이템? 또는 막혔나?) { 손 }; 앞으로 } = 8 / 17 · `not_guard` 목표? 될 때까지{ (아니다 아이템?) 될 때까지{손}; 만약 막혔나? {손}; 앞으로 } = 10 / 17 ★★(아니다) · `fail_hand_always`(늘 손 → 쉬는 신호등을 켬) `goals_not_met` · `fail_short`(10번) `goals_not_met`.
- **힌트**: ① 손을 쓰면 안 되는 곳도 있어. 어디야?(쉬는 신호등 칸) ② '또는' 양쪽에 아이템?과 막혔나? ③ 흐린 블록 2개.
- **목표 칩**(v0.3.1 — Core 기본 요약 "알맞게 바꾸기"는 "켜야 한다"로 거꾸로 읽혀서): `entity_state lamp_1 off` = `space_adventure.stage.s11.goal.lamp_first` "첫째 신호등은 꺼진 채로 두기 / Leave the first light off" · `lamp_2 off` = `goal.lamp_second` "둘째 신호등도 꺼진 채로 두기 / Leave the second light off"(첫째 = x 4, 둘째 = x 9 — 보코가 동쪽으로 가며 만나는 차례). 켜 버리면 실패 문장 `core.fail.goals_not_met.entity_state.keep`(Core 0.2.0 — D-099), 켜짐은 모양으로도 보인다.
- **새 블록 2개 사유**: 원문 L5 「복합 조건」의 나머지 두 낱말, 최종 도전 전 마지막 일반 스테이지. 필요한 것은 **논리 블록 하나**(또는 — ★★★ / 아니다 — ★★)다.
- **설계(v0.3.2 — RA-01)**: 빈 칸 손짓은 경고뿐이라 '손 칸만 골라 손'이 고정 박자로 된다 — R-α `반복3{앞으로; 손}; 앞으로; 반복4{앞으로; 손}; 앞으로(2); 손; 앞으로` 10블록(고정 반복 둘) · 넓힌 탐색 `계속{반복4{손; 앞으로}; 앞으로}` 5블록(★★ — 신호등 칸 4·9가 5칸 간격이라 '앞으로' 두 번 자리에 떨어지고, 계속 반복은 명령마다 목표를 확인해 도착 칸에서 끝남) · `계속{막혔나? 될 때까지{만약 아이템?{손}; 앞으로}; 손; 앞으로}` 9블록이 논리 없이 풀었다. 그래서 계속 반복을 빼고 N번 반복 ≤ 1 · 될 때까지 ≤ 2 · 손 ≤ 2(둘은 `not_guard` — '아니다' ★★ 기준 해답 — 를 위해 남김). 남는 '감지 차례로' 꼴 `목표? 될 때까지{막혔나? 될 때까지{만약 아이템?{손}; 앞으로}; 손; 앞으로}`는 도착 칸이 섬 끝이라(앞이 막힘) 마지막 묶음이 도착 칸을 지나 떨어진다(제품 엔진 `fell_void` — 바깥 '목표?'는 머리에서만 본다). 확인 범위 = 5.2절.

### 4.12 `space_adventure.s12` 탱글이와 바람의 춤 — **도전(L5)**

```text
>k.*..d
______.
__d.G.D
__*___.
__.___*
__d.*.d
```
- **이야기**: 하늘 꼭대기 구름 둥지로 감겨 들어가는 바람길 다섯(6·5·4·3·2칸). 길 끝마다 바람 장치, 길 위 별보석·열쇠, 둥지 앞 문. 성공 = 월드 완료 → 엔딩(2.4절).
- **팔레트**: 30종 전부 · `max_blocks` 18 · **`solve_together: {npc_id: space_adventure.npc_nova}`**(실패 3번 → 노바가 힌트를 차례로 함께 보자고 권함 — 정답 공개 아님, OD-26).
- **기준 해답**: `par` 함수 f1 = { 반복 (칸 수)번{ 앞으로; 만약 (아이템? 또는 막혔나?) {손} }; 오른쪽 } / 칸 수 ← 6 → 반복 5번{ 부르기 f1; 칸 수 ← 칸 수 − 1 } = 16 / 35 · `fail_no_door`('막혔나?'를 뺌) `fell_void`.
- **힌트**: ① 바람길마다 같은 일은 뭐고, 다른 건 뭐야?(장치 칸) ② 같은 일은 함수로, 길이는 변수로(`function_define`·`logic_or`·`op_subtract`) ③ 흐린 블록 5개(⌊16/2⌋ 안 — 엔딩 스테이지라 넉넉히).
- **설계**: 둥지 앞 (5,2)는 발판(땅) — 마지막 칸에서 '막혔나?'가 아니어서 빈손 손짓 경고가 없다. 보드 7×6(12×12 스케치를 줄임 — Compact 읽기, Q-P5-10).

## 5. 검증 결과 (Phase 5 — P5-C4)

### 5.1 제품 엔진 재대조 (CODING_ENGINE 8절 정본)

- 같은 스테이지 파일을 ① Python 시뮬레이터(`sim/w4_verify.py` → `sim/out/w4_verify.json`)와 ② 제품 HeadlessRunner(`tools/development/content/run_reference_solutions.gd`)로 돌려 `compare_baseline.py --baseline sim/out/w4_verify.json`으로 대조: 기준 해답 31개(성공 18 · 실패 예시 13) — **31/31 일치**(성공 여부·실패 코드·블록·명령 + 끝 칸·경고 수) — 표는 `docs/phase-reports/PHASE5_NOTES_C4.md` 2절.
- **N-C4-1(첫 실행 어긋남 — 콘텐츠 형식)**: ① s01 잠긴 정의 → 엔진 `too_many_functions`(PaletteSpec 기본 `max_functions`는 `function_define`이 팔레트에 있을 때만 1) → `max_functions: 1` 명시 ② 미리 만든 변수를 프로그램이 선언하지 않음 → 엔진 `unknown_variable`(Python 시뮬레이터는 선언 없이도 돌림) → 기준 해답에 선언. 둘 다 Python 검증기에 없는 검사이고 엔진 의미 규칙(8절)과는 무관.

### 5.2 개념 필수성 (REQ-WORLD-016 · REQ-WORLD-015 (c) — 시험한 것만 주장)

| 스테이지 | 확인한 개념(탐색에서 뺀 블록) | `max_blocks` | ① 순서만 | ② 앞 월드 전략 6 | ③(가) 일반 ≤ 4블록 | ③(나) 감지 반복 가족 | ③(다) N번 반복 가족 ≤ 5블록 | ④ 반례 후보 | 결론 |
|---|---|---|---|---|---|---|---|---|---|
| s01 | 함수 부르기 | 10 | 없음 | 0 | 0 / 313,834 | ≤ 6: 0 / 67,836 | — | — | **필수**(도달 가능성 — 점프는 잠긴 함수 안에만) |
| s02 | 함수 | 17 | 없음 | 0 | 0 / 344,286 | (감지 없음) | 0 / 977,554 | — | 필수(시험 범위) |
| s03 | 함수 | 14 | 없음 | 0 | 0 / 258,366 | (감지 없음) | 0 / 977,554 | 함수 없이 묶음 둘 15블록 · 겹친 반복 실패 | 필수(시험 범위) |
| s04 | 함수 | 15 | 없음 | 0 | 0 / 188,835 | ≤ 7: 0 / 14,688 | — | 함수 없이 반복 셋 17블록 | 필수(시험 범위) |
| s05 | 변수(바꾸기) | 7 | 없음 | 0 | 0 / 344,286 | (감지 없음) | 0 / 977,554 | — | 필수(시험 범위) |
| s06 | 변수 + 더하기(연료) | 10 | 없음 | 0 | 0 / 258,366 | (감지 없음) | 0 / 977,554 | 전지 없이 · 1 더하기 실패 | **필수**(4.6절 '연료가 하는 일' + 시험 범위) |
| s07 | 변수 + 빼기 | 10 | 없음 | 0 | 0 / 344,286 | (감지 없음) | 0 / 977,554 | — | 필수(시험 범위) |
| s08 | 세는 변수 + 비교 | 11 | 없음 | 0 | 0 / 41,900 | ≤ 7: 0 / 43,788 | — | 끝 갔다 돌기·함수 여섯 번(12) 막힘 | 필수(시험 범위) |
| s09 | 비교(반복 끝내기) | 14 | 없음 | 0 | 0 / 162,718 | ≤ 7: 0 / 596,760 | — | 계속 반복 실패 · **더하기로 두 배 13블록 성공(★★)** | 비교 필수 · 곱하기는 ★★★에만 |
| s10 | 그리고 | 11 | 없음 | 0 | 0 / 204,648 | ≤ 7: 0 / 1,416,123 | — | 겹친 만약(`if` ≤ 1) · 아이템만 · 막힘만 실패 | 필수(시험 범위) |
| s11 | 논리(또는 · 아니다 둘 다 뺌) | 10 | 없음 | 0 | 0 / 414,175 | ≤ 7: 0 / 477,768 | — | 늘 손 · 손+막히면 손 · 박자 셋 · 자리 세기(11) · 드모르간(11) · 만약 둘 막힘 | 논리 블록 하나 필수(시험 범위) |
| s12 | (도전 — 주장 없음) | 18 | 없음 | 0 | 0 / 230,340 | ≤ 5: 0 / 8,548 | — | — | — |

- "시험 범위" = 위 칸의 탐색에서 반례 0이라는 뜻이다(블록 5~max_blocks 사이 일반 프로그램 전부는 보지 못했다 — `sim/w4_search.py` 머리말). ③(다)는 감지가 없는 팔레트에서 남는 문법(앞으로 1..7 · 돌기 · 손 · N번 반복 2..7) 전부를 5블록까지 본 것.
- 박자 풀이 배치 탐색(s11): scratch `s11_layouts.py`로 손 칸·신호등 자리 후보마다 `계속{…}` 몸체 6블록 이하 6,090개를 돌려 통과하는 배치 중 손 칸이 세 묶음인 'KEDLGSBGLG'를 골랐다.

## 6. 미결정 · 변경 이력

| ID | 내용 | 기본안 | 결정 |
|---|---|---|---|
| Q-W4-01 | 함수 매개변수(PRD Q-09) | v1 없음(OD-16 · D-055) — s09·s12는 전역 변수 | 해소 |
| Q-W4-02 | 비교가 꼭 필요한 스테이지(s08) | 끝 감지·횟수 반복을 팔레트에서 빼고 세며 반복(4.8절) + 안개 | P5-C4 |
| Q-W4-03 | 논리 블록 강제를 `block_limits`로 하는 방식이 아이에게 공정하게 느껴지는가 | 팔레트에 '만약 블록 1개만!' 표시(×N) | 플레이테스트 |
| Q-W4-04 | s12를 못 깨면 엔딩을 못 보는가 | 엔딩은 s12 성공 시. 힌트 넉넉히 + 실패 3번 뒤 '노바와 함께 풀기'(OD-26 · D-093) | 해소 |
| Q-W4-05 | 변수 도입 순서(s05 미리 만든 변수 → s06 정하기) | 이 안 | 플레이테스트 |
| Q-W4-06 | 팔레트를 스테이지마다 줄인 것(1절 표)이 아이에게 혼란스러운가 | 새 블록 카드·힌트 2단계 빛남으로 안내 | 플레이테스트 · 사람 확인 |

| 날짜 | 내용 |
|---|---|
| 2026-11-28 | v0.1 최초 작성(B3) · v0.2 수정 라운드 1(F2) |
| 2026-12-11 | **v0.3 완전 명세(P5-C4)**: 스테이지 12 데이터(`modules/space_adventure/stages`) · 미점검 8 확정 · 재설계 s08(세기 + `reach`) · s11(장치 감지 없이 — 문·열쇠·스위치) · s12(7×6) · s09('ㄷ' 나선) · s10(계단 + 열쇠) · s06(연료가 꼭 맞는 비행 넷) · 감지 반복 풀이를 막으려 s02~s05·s07 팔레트 줄임 · NPC·미션·허브·엔딩 컷신 · 검증 5절. 문서는 이제 손으로 고친다(`sim/gen_worlds.py`가 W4를 건너뜀) |
| 2026-12-12 | **v0.3.1 단계 2 병합 준비(P5-CQ — D-099)**: s11 목표 칩 `label_key` 2(쉬는 신호등 "꺼진 채로 두기" — ko·en) · s06 연료 칩 "연료를 2 이상 남기기"(Queen Q-CQ-2) · s06 미리 만든 변수 이름표 `core.var.preset_a`('칸 수') → `core.var.fuel`('연료', GAME_DESIGN 8.5절) + 힌트 3 문장 · 탱글이 NPC `name_key` → `core.npc.tangly.name`(모듈 키 지움). 로캘 135 → 137키. 보드·해답·par·별 불변(이름표는 실행 의미가 없다) |
