# Phase 4 단계 2 — P4-W 허브 아트 · 절차 에셋 메모

- 작업자: P4-W(2b 묶음) · 기준 커밋 `f19263e`(조상 확인 — `git merge-base --is-ancestor f19263e HEAD` = 참) · 브랜치 = 이 worktree 가지
- 지시문: `PHASE4_STEP2_BRIEF.md` §1·§2·§3·§4.2 · 계획 ID 0(생성기·배치기·예산 시험은 ID 없음)

## 1. 진행 표

| # | 일 | 상태 | 비고 |
|---|---|---|---|
| 1 | 정본·기존 생성기·시험 허브 읽기 | 끝 | |
| 2 | 새 메시 생성기(허브 명소 14) + 자산 키 + 예산 행 | 끝 | `presentation/procedural/lowpoly_landmarks.gd`(새) |
| 3 | `core.fx.*` 최소 키 4종(효과 생성기) | 끝 | `presentation/procedural/procedural_fx.gd`(새) |
| 4 | 허브 배치기 `presentation/explore/hub_props.gd` | 끝 | 단계 3 P4-H가 WorldHubController에서 부른다(아래 §6.4) |
| 5 | 보드 NPC 겉모습(`entity_view.gd` + RigFactory 겉모습 표) | 끝(이쪽 몫) | 표를 거는 한 줄은 PuzzleStage — 변경 요청 CR-W1 |
| 6 | W1 허브 배치 제안(마커 표 + `props` JSON) | 끝 | §6 · 기계 확인 = `tests/unit/presentation/explore_props/w1_hub_proposal.json` |
| 7 | 시험(ID 없음) · 미리보기 캡처 · CI · 보고 | 끝 | CI §8 |

## 2. 만든 것 · 바꾼 것

- **새 생성기 `LowPolyLandmarks`**(`presentation/procedural/lowpoly_landmarks.gd`, 자산 키 `core.mesh.<이름>`): `map_tower`(지도탑 — 육각 나무 탑·전망 발판·둥근 지붕) · `tower_map`(탑에 거는 지도 — m02 허브 변화) · `mission_board`(모험 게시판 — 색 쪽지, 글자 없음) · `wind_gate`(바람길 정거장 — 떠 있는 팔각 타일 발판 + 반원 아치) · `wind_ribbon`(바람 리본 — 아치를 지나 뒤로 휘며 하늘로, 크기 = 높이) · `boko_statue`(보코 부품을 1.35배로 모아 금색으로 물들인 동상 + 돌 받침) · `bridge_span`(긴 다리 — variant 0 통째 · 1 끊긴 양 끝 · 2 고친 가운데, 크기 = 길이) · `fountain` · `stepping_stone` · `pond`(크기 = 반지름) · `flag_pole` · `flag_cloth`(m01 허브 변화) · `plaza`(착륙 광장 바닥 — 가운데 2×2 블록 범주 색 무늬, 크기 = 반지름) · `ground_cover`(풀·꽃 무더기를 메시 하나로 — 크기 = 반지름).
- **크기 인수**: `ProceduralAssetLibrary.SIZED`(`island_hub`·`island_chunk` 반지름 · `bridge_span` 길이 · `wind_ribbon` 높이 · `pond`·`plaza`·`ground_cover` 반지름 — 범위로 자름) + `build_mesh_sized(생성기, 모양, 크기)`(캐시 열쇠에 크기). `PropScatter.build`가 배치 사전의 `size`를 받는다(이름 뒤 `_s<크기>`).
- **효과 `ProceduralFx`**(`core.fx.sparkle`·`smoke`·`wind`·`block_scatter` → `procedural:fx_*`): GPUParticles3D + 작은 로우폴리 조각(흰 정점 색 × 입자 색) · 효과 하나 ≤ 48 입자, 4개가 한꺼번에 나와도 ≤ 200(PERFORMANCE_PLAN §5.5) · 충돌·끌개 없음 · `use_fixed_seed` · 한 번 터지는 효과는 루트 아래 Timer가 수명 뒤 스스로 지운다, 늘 도는 효과(허브 props)는 계속 · `amount_ratio` 인수(품질 입자 비율). 흩어지는 블록 색 = `BlockStyles.CATEGORY_FILL` 이동·행동·반복·조건.
- **허브 배치기 `HubProps`**(`presentation/explore/hub_props.gd`): world.json `hub.props` 원소마다 마커를 찾아 그 아래에 `HubProp<순번>_<생성기>` 노드 — 마커 아래 Marker3D 자식이 있으면 자식마다(MultiMesh, 16 m 덩어리), 없으면 MeshInstance3D 하나 · `collide` = 나무 세운 원기둥 / 걷는 지형·구조물(섬·언덕·다리·정거장·분수·연못·광장) 삼각형 그대로(양면) / 그 밖 볼록 껍질(LAYER_WORLD), 울타리는 + LAYER_BOUNDARY 막 · 품질 밀도 그룹(`boko_prop`)은 충돌 없는 작은 흩뿌림만 · `core.fx.*`는 늘 도는 효과 · 모르는 키·없는 마커·틀린 꼴 = 경고 1줄(BokoLog `scene`) 후 그 원소만 건너뜀 · 다시 부르면 전에 만든 노드를 지우고 새로 · `set_subtree_enabled`(허브 변화로 숨길 때 보이기 + 충돌 함께) · `library_for(world)`(월드 팔레트).
- **보드 NPC 겉모습**: `RigFactory.set_npc_looks`·`npc_look`·`create_npc`·`npc_looks_from(NpcDefinition 배열)`(world.json `npcs[]` rig·appearance) + `EntityView` npc = `rig_factory.create_npc(params.npc_id)`(표가 없거나 그 NPC가 없으면 예전 그대로 `core.rig.npc_basic` 기본 모습 — 기존 시험 불변).
- **빌더 보조**: `LowPolyMeshBuilder.append_transformed`(부품 빌더를 변환해 모으기) · `tint`(휘도를 따라 한 색조로 — 동상).
- 자산 키 18줄(`core.mesh.*` 14 · `core.fx.*` 4), `tests/performance/budgets.json` 생성기 행 14(명소 = `hub_building` 2,500 · 징검돌 = `hub_rock` 150 — §5.2 행 추가 없음, Q-1 두 표 일치 시험 그대로 통과).

## 3. 정본과 다르게 한 곳 (N-Wnn)

- **N-W01 `variant` 꼴**: DATA_MODEL §8.2.2는 "변형·크기 인수, 뜻은 생성기가 정한다"까지만 적었다. 배치기는 `null | "<모양 0~999>" | "<모양>/<크기>"`(크기 = 양수, 생성기의 길이·높이·반지름 m)로 읽는다 — 정본 문구 요청 CR-W2.
- **N-W02 끊긴/고친 다리 = 겹치지 않는 둘**: state_props는 "보이기"만 있고 숨기기가 없다(UnlockSpec에 부정 없음 — DATA_MODEL §8.4). 그래서 끊긴 다리(variant 1, 양 끝)는 늘 보이고, 고친 다리(variant 2)는 **비어 있던 가운데만** 그린다 — 둘이 함께 보이면 통째(variant 0)와 같은 삼각형(시험: 1 + 2 = 0, 걷는 면 빈틈 < 0.1 m). 같은 방식이 지도(탑은 늘, 지도만 나중) · 깃발(깃대는 늘, 펄럭이는 천만 나중)에도 쓰였다.
- **N-W03 땅 덮개 = 무더기 메시**: 허브 씬에 풀 마커를 수백 개 둘 수 없어서 `ground_cover`(원 안 풀·꽃을 메시 하나로, 결정적)를 만들고 무더기 자리만 마커로 둔다. 무더기는 MultiMesh라 품질 밀도(무더기 단위)·보이는 거리가 그대로 먹는다. 예산 행은 §5.2에 "땅 덮개 무더기"가 없어 `hub_building`(2,500)에 넣었다(최대 크기에서 1,856 이하 — 디자인 목표 2,000).
- **N-W04 입자 크기 곡선**: `ParticleProcessMaterial.scale_curve` = CurveTexture(32×1 수치 곡선). 그림 텍스처가 아니라 TX-1(3D 텍스처 없음) 대상 밖으로 보았다. 색 그라데이션 텍스처는 쓰지 않는다(흩어지는 블록 = 색마다 방출기 4개).
- **N-W05 섬 바닥**: 우선안 그대로 Core 키(`core.mesh.island_hub`, 크기 = 반지름)로 충분 — 굽기 도구(`.tres`)는 필요 없었다. 충돌은 섬 메시 삼각형 그대로(보이는 가장자리에서 떨어짐 — 시험 허브의 상자 충돌보다 정확).
- **N-W06 보드 NPC 시험 자리**: 보드 NPC(EntityView) 시험을 내 소유 경로 `tests/unit/presentation/explore_props/test_npc_looks.gd`에 두었다(`tests/unit/presentation/puzzle/**`는 내 소유가 아님).
- **N-W07 미리보기 씬**: `presentation/explore/dev/**`는 만들지 않았다. 대신 시험 쪽 캡처 도구 `tests/unit/presentation/explore_props/preview/hub_preview_capture.gd`(창 모드 — 게임 빌드에 안 들어감)가 명소 갤러리·제안 허브(허브 변화 전·후)를 그린다.
- **N-W08 움직임 줄이기**: 효과(`core.fx.*`)를 줄이거나 건너뛰는 판단은 부르는 쪽(HookHost 파사드·배치기 호출자)의 몫으로 남겼다 — 단계 3 P4-H가 `accessibility.reduce_motion`이면 한 번 터지는 효과를 건너뛰게(UX-R20) 정하면 된다.

## 4. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `godot --headless --path . --import` | 끝 0(worktree 첫 가져오기) |
| GdUnit `-a tests/unit/presentation/procedural -a tests/unit/presentation/explore_props` | 37 testcase · 0 errors · 0 failures(새 suite 3 — test_hub_landmarks 10 · test_hub_props 12 · test_npc_looks 3, 기존 suite 4 — PB-T01 포함) |
| `godot --path . --resolution 1280x720 -s res://tests/unit/presentation/explore_props/preview/hub_preview_capture.gd` | 창 26장(`build/evidence/P4/hub/` — gitignore). 화면 확인: 명소 15장 갤러리 · 허브 전경 전·후 · 보코 시점 · 탑 · 정거장 · 다리 전·후 · 빵집 · 게시판 |
| GdUnit `-a tests/unit/presentation -a tests/integration/explore -a tests/unit/tools/test_asset_check.gd`(회귀 — 보드·리그·허브·품질·Q-1) | 224 testcase · 0 failures |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py` | R1 ALL PASS(checks 192, findings 0) · R2 종료 0(추적 파일 변화 없음) |
| `tools/ci/run_ci.sh --phase 4` | §8 |

## 5. 변경 요청

- **CR-W1(PuzzleStage — 단계 3 퍼즐 화면 소유자, 한 줄)**: 보드 NPC 겉모습을 world.json대로 보이려면 `presentation/puzzle/puzzle_stage.gd` `_build()`에서 팩토리를 만든 직후 `factory.set_npc_looks(RigFactory.npc_looks_from(world.npcs))`(world = `_services.worlds.get_world(_session.world_id).world`, 없으면 건너뜀). BoardPresenter·EntityView 시그니처는 그대로. 허브(WorldHubController)도 world.json NPC를 만들 때 같은 `create_npc(npc_id)`를 쓰면 보드·허브 겉모습이 하나로 맞는다(P4-H).
- **CR-W2(DATA_MODEL §8.2.2 HubProp — Queen/정본 소유)**: `variant` 꼴 한 줄 — `null | "<모양>" | "<모양>/<크기>"`(모양 `^\d{1,3}$`, 크기 양수 — 크기를 받는 키와 뜻·범위는 Core 표 `ProceduralAssetLibrary.SIZED`). 모듈 검증 G7(P4-M)이 같은 꼴로 검사할 수 있게. 그리고 `asset` 허용 접두에 `core.fx.*`(늘 도는 효과 — 충돌 없음)를 더한다.
- **CR-W3(world.json `hub.state_props` — 단계 3 P4-H, C에게 요청)**: GAME_DESIGN §4.1.6 m04 "빵집 굴뚝에서 연기"를 데이터로 — `{ "node": "BakerySmoke", "visible_when": { "mode": "all", "requires": [ { "type": "mission_completed", "mission_id": "adventure_island.m04" } ] } }` 한 줄(제안 JSON `state_props_add`).
- **CR-W4(WorldHubController — P4-H)**: 허브 씬 인스턴스 직후 `HubProps.from_assets(services.assets, HubProps.library_for(world), services.logger).apply_world(world, content)` → 그다음 마커 읽기·품질 적용(순서: 배치 → `_apply_settings_quality`). state_props 평가는 `HubProps.set_subtree_enabled(node, 충족)`로(충돌 함께). 셰이더 미리 데우기(N-D16)가 숨은 허브 변화 메시도 데우므로 숨겨 둔 명소의 첫 등장 끊김은 그대로 막힌다 — 늘 도는 입자(GPUParticles3D)는 데우기 대상 밖이라 첫 등장 측정(BENCH)에서 보이면 P4-H가 더한다.

## 6. W1 허브 배치 제안 (단계 3 P4-H가 `modules/…/scenes/hub.tscn`·world.json에 옮긴다)

### 6.1 원칙

- 크기 = GAME_DESIGN §4.1.1 약 48 × 48 m(섬 반지름 24 m — 실제 윗면 둘레 21.7~23.8 m), 높이 0~1.55 m(언덕 1 m + 위 언덕 0.55배). 북 = −Z, 위치 단위 m, yaw = 도(마커가 −Z로 보는 방향을 그만큼 돌림).
- 정본 마커 자리(`adventure_island.md` 3절)를 그대로 두고 둘레에 명소를 놓았다: 지도탑은 루미 뒤 언덕 위, 보코 동상은 지도탑 옆, 끊긴 다리는 바우 앞에서 서쪽 작은 섬(전망대 섬)으로, 빵집은 솔 할머니 뒤, 바람길 정거장은 북쪽 끝(리본은 북쪽 하늘로). 첫 화면(생성 지점에서 북쪽)에 정거장·지도탑·게시판이 함께 보인다.
- 길(광장 → 각 NPC·정거장)과 서는 자리(생성·NPC·복귀 지점·게시판 앞) 둘레는 비웠다 — 시험 `test_w1_proposal_standing_spots_are_on_clear_ground`가 물리 광선·보코 캡슐로 확인한다.
- 합계(제안 전부, 허브 변화 소품 포함): 삼각형 GAME_DESIGN §9.5 허브 목표 60k 이하(시험), 늘 도는 입자 ≤ 200.

### 6.2 마커(허브 씬 — 스크립트 없는 Marker3D, 자식 좌표는 제안 JSON 파일)

| 마커 | 위치 (x, y, z) | yaw | 비고 |
|---|---|---|---|
| `PlayerSpawn` | (0, 0, 0) | 0 | 정본 |
| `NpcLumi` | (−6, 0, −12) | −153.4 | 정본(광장을 봄) |
| `NpcBau` | (−14, 0, −4) | −105.9 | 정본 |
| `NpcSol` | (10, 0, 6) | 59.0 | 정본 |
| `MissionBoard` | (4, 0, −2) | 116.6 | 정본(= `stage_board_anchor`, 게시판 앞면이 생성 지점 쪽) |
| `WindRoadGate` | (0, 0, −20) | 180 | 정본 |
| `FallLimit` | (0, −4, 0) | 0 | 정본 기본값과 같음 |
| `RecoveryPoints` | (0, 0, 0) | 0 | 자식 7: (0,16.5) (14,12) (18,−1) (6,−17) (−16,−9) (−16,6) (−31.8,−4 전망대 섬) |
| `IslandGround` | (0, 0, 0) | 0 | 섬 바닥 |
| `Hills` | (0, 0, 0) | 0 | 자식 4: (14,0,−9) · (14,1,−9) 배율 0.55 · (−13,0,11) · (−9.5,0,−15.5) |
| `LookoutIsland` | (−31.8, 0, −4) | 0 | 전망대 섬(다리 건너) |
| `LandingPlaza` | (0, 0, 0.5) | 0 | 착륙 광장 바닥 |
| `MapTower` | (−9.5, 1, −15.5) | −148.5 | 언덕 위 |
| `LumiMapOnTower` | (−8.852, 5.72, −14.443) | −148.5 | 허브 변화(= 탑 + `MAP_ANCHOR` 회전) |
| `BokoStatue` | (−4.5, 0, −16.5) | −164.7 | 허브 변화 |
| `WindRoadRibbon` | (0, 0, −20) | 180 | 허브 변화(리본 + 반짝임) |
| `BridgeBroken` | (−24.5, 0.05, −4) | 90 | 늘 보임(섬 윗면과 z-싸움 없게 5 cm 위) |
| `BridgeFixed` | (−24.5, 0.05, −4) | 90 | 허브 변화 |
| `FlagPole` | (3, 0, 2.2) | 0 | |
| `FlagWaving` | (3, 2.85, 2.2) | 0 | 허브 변화(= 깃대 + `FLAG_TOP`) |
| `Bakery` | (10, 0, 9.6) | 0 | 빵집(문 = −Z, 솔 할머니 쪽) |
| `BakerySmoke` | (10.739, 3.15, 10.003) | 0 | 굴뚝 꼭대기 — 허브 변화 제안(CR-W3) |
| `Fountain` | (−3.2, 0, 3) | 0 | 착륙 광장 분수 |
| `Pond` · `PondStones` | (5, 0, 15.5) | 0 | 징검돌 자식 5 |
| `TreesRound` · `TreesPine` | (0, 0, 0) | 0 | 자식 10 · 10(둘레 13~19.5 m, 결정적 흩뿌림) |
| `RocksLarge` · `RocksSmall` | (0, 0, 0) | 0 | 자식 4 · 12 |
| `GrassPatches` · `GrassPatchesSmall` | (0, 0, 0) | 0 | 자식 4 · 5(풀 무더기) |
| `SkyClouds` · `FarIslands` | (0, 0, 0) | 0 | 자식 10 · 3(섬 밖 멀리, 충돌 없음) |

### 6.3 `hub.props` 초안(JSON 그대로)

```json
"props": [
  {"marker": "IslandGround", "asset": "core.mesh.island_hub", "variant": "0", "collide": true},
  {"marker": "Hills", "asset": "core.mesh.hill", "variant": "0", "collide": true},
  {"marker": "LookoutIsland", "asset": "core.mesh.island_chunk", "variant": "0/3.5", "collide": true},
  {"marker": "LandingPlaza", "asset": "core.mesh.plaza", "variant": "0/5.5", "collide": false},
  {"marker": "MapTower", "asset": "core.mesh.map_tower", "variant": "0", "collide": true},
  {"marker": "LumiMapOnTower", "asset": "core.mesh.tower_map", "variant": "0", "collide": false},
  {"marker": "BokoStatue", "asset": "core.mesh.boko_statue", "variant": "0", "collide": true},
  {"marker": "MissionBoard", "asset": "core.mesh.mission_board", "variant": "0", "collide": true},
  {"marker": "WindRoadGate", "asset": "core.mesh.wind_gate", "variant": "0", "collide": true},
  {"marker": "WindRoadRibbon", "asset": "core.mesh.wind_ribbon", "variant": "0/14", "collide": false},
  {"marker": "WindRoadRibbon", "asset": "core.fx.sparkle", "variant": null, "collide": false},
  {"marker": "BridgeBroken", "asset": "core.mesh.bridge_span", "variant": "1/9", "collide": true},
  {"marker": "BridgeFixed", "asset": "core.mesh.bridge_span", "variant": "2/9", "collide": true},
  {"marker": "FlagPole", "asset": "core.mesh.flag_pole", "variant": "0", "collide": true},
  {"marker": "FlagWaving", "asset": "core.mesh.flag_cloth", "variant": "0", "collide": false},
  {"marker": "Bakery", "asset": "core.mesh.house_small", "variant": "0", "collide": true},
  {"marker": "BakerySmoke", "asset": "core.fx.smoke", "variant": null, "collide": false},
  {"marker": "Fountain", "asset": "core.mesh.fountain", "variant": "0", "collide": true},
  {"marker": "Pond", "asset": "core.mesh.pond", "variant": "0/2.4", "collide": false},
  {"marker": "PondStones", "asset": "core.mesh.stepping_stone", "variant": "0", "collide": true},
  {"marker": "TreesRound", "asset": "core.mesh.tree_round", "variant": "1", "collide": true},
  {"marker": "TreesPine", "asset": "core.mesh.tree_pine", "variant": "2", "collide": true},
  {"marker": "RocksLarge", "asset": "core.mesh.rock_large", "variant": "0", "collide": true},
  {"marker": "RocksSmall", "asset": "core.mesh.rock_small", "variant": "0", "collide": false},
  {"marker": "GrassPatches", "asset": "core.mesh.ground_cover", "variant": "0/3.6", "collide": false},
  {"marker": "GrassPatchesSmall", "asset": "core.mesh.ground_cover", "variant": "1/2.4", "collide": false},
  {"marker": "SkyClouds", "asset": "core.mesh.cloud", "variant": "0", "collide": false},
  {"marker": "FarIslands", "asset": "core.mesh.island_chunk", "variant": "1", "collide": false}
]
```

### 6.4 옮길 때 주의

- 마커 아래 Marker3D 자식 = "여러 자리"(배치기 규칙) — 나무·바위·풀 무더기·징검돌·구름·먼 섬·언덕·복귀 지점의 자식 좌표·yaw·배율은 `tests/unit/presentation/explore_props/w1_hub_proposal.json`의 `markers[].children`을 그대로 옮긴다(배율은 자식 Marker3D의 균일 scale — 배치기가 충돌 모양에 구워 넣는다). 허브 씬 마커 자신에는 배율을 주지 않는다.
- 허브 변화 노드(`FlagWaving`·`LumiMapOnTower`·`BridgeFixed`·`WindRoadRibbon`·`BokoStatue`·`BakerySmoke`)는 위 표의 마커 그대로 — 배치기가 만든 노드가 그 마커의 자식이라 마커를 숨기면 함께 숨는다.
- 바람방울 8개(`Bell01`~`Bell08`)는 DM-GD-03 보류라 넣지 않았다(채택되면 분수 위·빵집 지붕·징검돌 끝 등 3절 표 자리에 마커만 더하면 된다).

## 7. Queen 결정 요청

- **Q-W2 PS-T11 `--phase 4` 실패(기존 상태)**: §8 — tests/module에 suite가 하나라도 들어오기 전까지 `--phase 4` CI의 failed가 1이다(내 몫 밖 · 내 소유 파일로 고칠 수 없음). 병합 순서상 C·M·T·K 병합 전에 W·D를 먼저 넣으면 그 run도 같은 1건이 남는다는 것만 확인해 주세요.

- **Q-W1 땅 덮개 무더기의 예산 행**: PERFORMANCE_PLAN §5.2에 "허브 땅 덮개 무더기" 행이 없어 `hub_building`(2,500)에 넣었다(N-W03). 행을 따로 둘지(§5.2 + `budgets.json` + `asset_check` 분류 + Q-1 대응표를 같은 커밋에서) 정해 주세요. 기본안 = 지금대로(디자인 목표 2,000은 시험이 본다).

## 8. CI

- run `20261208T100526Z-9b8ba46-b4p5`(커밋 9b8ba46, 깨끗한 트리) — 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=12`.
- testcase **1,089**(단계 0 병합 1,064 + 이 작업 25 — test_hub_landmarks 10 · test_hub_props 12 · test_npc_looks 3) · V6 xml = static 1,089 · V11 orphans 0.
- `required_tests.json`: required 645 · `missing_in_source` 217(= 다른 작업자의 P4 ID — 내 배정 ID 0) · `not_executed` 9(창 모드 ID) · **`failed` 1 = PS-T11** `test_test_directories_exist`("no suite in tests/module (phase 4)").
  - **내 변경과 무관한 기존 상태**: 기준 커밋 f19263e의 `tests/module`에는 자리 파일 하나뿐(suite 0)이고 PS-T11은 `--phase 4`에서 "tests/module suite ≥ 1"(TEST_PLAN §2.1 — module 폴더 첫 Phase P4)을 요구한다. 2b의 P4-C(`tests/module/test_content_rules.gd`)·2a의 M·T·K가 suite를 넣으면 풀린다. 이 실패 하나 때문에 V2(C6 종료 100)·V5(failure 1)·R3(failed 1)이 함께 fail — Queen 확인 요청 Q-W2.
- 그 밖: V1·V3·V4·V6~V11 · PI · L1(위반 0, 509 파일) · T1(브랜드·i18n·씬 성능·에셋 PASS) · R2 · R4(656) · R5 · G1(dirty=False) **PASS**. M1~M7·S1 = 모듈 CLI 없음(정상 — 브리프 §3).
