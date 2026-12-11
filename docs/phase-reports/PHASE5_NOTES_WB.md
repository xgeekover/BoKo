# Phase 5 단계 1b — P5-WB 아트 ② 숲 · 별항구 · NPC 액세서리 · 월드 모자 · 효과 메모

- 작업자: P5-WB · 기준 커밋 `2449769`(조상 확인 — `git merge-base --is-ancestor 2449769 HEAD` = 참) · 브랜치 = 이 worktree 가지
- 지시문: `PHASE5_STEP1_BRIEF.md` §1·§2.6 · 공통 규칙 `PHASE4_STEP2_BRIEF.md` §2·§3 · BRIEF D-014·D-094·D-096 · GAME_DESIGN 9절·9.8절(숲 8 · 별항구 9 · 액세서리 6 · 모자 3 · 효과 3) · 숲·별항구 월드 파일 1·2·3절 · `PHASE5_NOTES_WA.md`(생성기 꼴 그대로) · `PHASE4_NOTES_W.md`
- 계획 ID 0(생성기 시험은 ID 없음 — 9.8절 표 대조 · 삼각형 수 · 결정성 · 원점 · 상태 쌍 모양 차이 · 크기 인수 · 충돌 모양 · 액세서리·모자 부착점)

## 1. 진행 표

| # | 일 | 상태 | 비고 |
|---|---|---|---|
| 1 | 정본 · WA 생성기 · 배치기 · 리그 · 시험 읽기 | 끝 | |
| 2 | 숲 8 · 별항구 9 · 액세서리 6 · 모자 3 · 효과 3 + 라이브러리 · 자산 키 · 예산 · 허브 충돌 표(CR-WA1) | 끝 | `d74ea12`(키와 생성기 같은 커밋) |
| 3 | 생성기 시험(ID 없음 27) + 공장 시험 조임 + 변이 30으로 판별력 | 끝 | §4 |
| 4 | 미리보기 캡처(창 모드) · 화면 확인 · 다듬기 | 끝 | `bccc8fd` · §5 |
| 5 | CI `--phase 4` · 보고 | 끝 | §7 |

## 2. 만든 것 · 바꾼 것

- **새 생성기 `LowPolyForest`**(`presentation/procedural/lowpoly_forest.gd`) · **`LowPolySpace`**(`lowpoly_space.gd`) — 파일 꼴 = `LowPolyFactory`(`SHAPE_COUNT` · `has` · `shape_of`(표 밖 = 0) · `build(생성기, 팔레트, 모양, 크기)`), 라이브러리 builder 첫머리에 넘김 줄 하나씩. 9.8절 이름·모양 번호·크기 인수 표 그대로:

| 키(`core.mesh.`) | 모양 | 크기 인수 | 분류 · 예산 행 | 삼각형(실측) | 충돌(배치기) | 모양 요지 |
|---|---|---|---|---|---|---|
| `forest_mushroom_giant` | 0 둥근 · 1 납작한 · 2 기운 갓 | 키 2.4 (1.2~5) | prop · hub_tree | 168 | cylinder(밑동) | 이끼 깃 + 퍼진 밑동 + 줄기 + 테·반구 갓(분홍) + 주름 + 흰 점. 갓 아랫면 = 키 × 0.64(납작 0.78) |
| `forest_mushroom_cluster` | 0·1·2 배치 | — | prop · hub_rock | 112 · 144 · 144 | 없음(밀도 흩뿌림) | 이끼 자리 + 작은 버섯 3~4(갓 = 분홍 · accent) |
| `forest_firefly_lantern` | 0 꺼짐 · 1 켜짐 | — | prop · hub_rock | 98 · 138 | 없음 | 그루터기 + 기둥 + 앞(−Z) 고리 + 손잡이 + 유리병 + 둥근 뚜껑 / 켜짐 = 뚜껑 뒤로 젖힘 + 빛 구(accent) + 반딧불 둘 |
| `forest_fog_bank` | 0 언덕 · 1 긴 둑 · 2 봉우리 둘 | 반지름 4 (2~12) | landmark · hub_building | 646 · 550 · 608 | hull | 뭉게구름: 몸 반구 + 땅에 닿는 둘레 뭉게(바깥으로 불룩) + 위·꼭대기 뭉게. 불투명, fog → 흰빛 3단. 키 = 반지름 × 0.72(2.6~6.5) |
| `forest_turtle_rock` | 0 | — | landmark · hub_building | 300 | trimesh | 넓고 낮은 등딱지 바위(윗면 약 1.04 m) + 이끼 판 6 + 앞 머리 돌(디딤 0.86 m) + 발 돌 4 + 꼬리. 눈 없음 |
| `forest_vine_arch` | 0 | — | landmark · hub_building | 454 | trimesh | 기둥 둘(감는 덩굴) + 반원 아치 9마디 + 잎 14(바깥으로) + 꽃 5. 통로 = Z, 빈 반폭 0.83 · 높이 2.63 m |
| `forest_signpost` | 0 | — | prop · hub_rock | 92 | hull | 이끼 둔덕 + 기둥 + 꼭대기 버섯 갓 + 화살표 판 둘(−X 노랑 · +X 분홍, 글자 없음) |
| `forest_log` | 0 | 길이 3 (1.5~8) | prop · hub_tree | 97 | hull | 누운 팔각 통나무(길이 = X, 밑면 평평) + 나이테 + 이끼 띠 + 가지 그루 + 작은 버섯 |
| `space_deck_panel` | 0 | 반지름 5 (1.5~12) | landmark · hub_building | 310 | trimesh | 16각 낮은 판(윗면 0.16 m) · 부채꼴 패널 두 톤 · 비스듬 옆면 · 가운데 네 꼭지 별 · 신호 점 16 |
| `space_starship` | 0 고장 · 1 고친 | — | landmark · hub_building | 302 · 304 | hull | 받침 나무 둘 위 둥근 배(그릇 띠 셋 — 행성 분홍 띠) + 갑판 + 난간 + 둥근 창 + 키 + 돛대 꼭대기 별 + 활대 / 고장 = 9° 기움 · 돛대 14° · 돛 말림 · 앞 돛 꾸러미, 고친 = 부푼 큰 돛(별 무늬 accent) + 앞 돛 |
| `space_telescope` | 0 | — | landmark · hub_building | 188 | hull | 받침 + 기둥 + 갈래 + 분홍 경통(앞 −Z 위 35°) + 렌즈(accent) + 접안경 + 보조 망원경 |
| `space_constellation` | 0~3 = 조각 1~4 | — | landmark · hub_building | 68 · 40 · 80 · 92 | 없음 | 별 7 · 막대 8(새 돛 모양 — 실제 별자리 아님). 조각 k의 첫 막대 = 앞 조각의 별에서 |
| `space_blackboard` | 0 | — | landmark · hub_building | 308 | hull | 세 다리 이젤 + 뒤로 8° 기운 판(남보라 회색) + 달빛 테 + 분필 받침 + 블록 무늬 넷(이동·행동·반복·조건 색, 들여쓰기) + 점 셋 |
| `space_signal_light` | 0 꺼짐 · 1 켜짐 | — | prop · hub_rock | 74 · 98 | hull | 받침 + 기둥 + 머리 / 꺼짐 = 낮은 덮개 · 켜짐 = 빛 구가 목 위로 솟음 + 빛 띠(키 +0.25 m) |
| `space_planet_orb` | 0 민 구 · 1 고리 · 2 달 | 반지름 0.8 (0.3~3) | prop · hub_building | 100 · 196 · 136 | 없음 | 행성 분홍 구 · 비스듬한 별빛 고리 · 달빛 작은 달 |
| `space_antenna` | 0 | — | landmark · hub_building | 184 | hull | 받침 + 기둥 + 이음 구 + 앞 위로 기운 접시(양면) + 받침살 셋 + 끝 빛 구 |
| `space_training_ring` | 0 | 반지름 1.5 (1~4) | landmark · hub_building | 236 | trimesh | 세운 고리(통로 = Z) + 앞 신호 점 8 + 바닥 받침. 관 굵기 0.1~0.15(안쪽 아래 끝 ≤ 0.3 m) |

- **NPC 액세서리 6 · 월드 모자 3**(`lowpoly_cosmetics.gd` — 원점 = 리그 소켓, 붙일 소켓 = 라이브러리 `DEFAULT_ATTACH`): `acc_gear_top`(158 — 축 기둥 + 서 있는 놋쇠 톱니 · 청록 축통, head) · `acc_antenna`(42 — 받침 + 안테나 + 주황 구슬, head) · `acc_leaf_wings`(80 — 잎 두 장 길이 0.6, back) · `acc_mushroom_cap`(103 — 넓은 분홍 갓 + 흰 점 + 주름, head — 갓 아래 끝이 눈보다 위) · `acc_round_helmet`(135 — 둥근 헬멧 + 깃 고리 + 앞 창, head) · `acc_number_screen`(158 — 목 + **둥근** 민트 머리 + 앞 둥근 모서리 화면 + 점 셋 + 귀 나사, head) · `hat_gear`(276 — 강철 반구 + 놋쇠 톱니 고리·이 10 + 앞 청록 바이저) · `hat_mushroom`(124 — 분홍 반구 갓 + 흰 점 + 앞 크림 챙) · `hat_bubble`(184 = 불투명 104 + 반투명 구 80 — 깃 고리 + 앞 안테나 별, α 0.35 구 = 두 번째 표면).
- **효과 3**(`procedural_fx.gd`): `fx_fireflies`(한 번 12 · 늘 14 — 넓은 상자에서 떠돌며 두 번 깜빡, 반딧불 색) · `fx_bubbles`(10 · 10 — 비스듬히(+X) 오르다 부풀고 톡, 흰빛을 sky_top 쪽 22%) · `fx_stardust`(16 · 18 — 내려앉으며 돌고 반짝, 별빛 색). 7종 한 번 터짐 합 92 ≤ 200.
- **`NpcParts`**: 구 몸 장식의 안테나를 지움(→ `acc_antenna`) · `NPC_ACCESSORY_RIGS`(액세서리 → 맞춘 몸 — 9.8절 쓰는 곳 칸).
- **`ProceduralAssetLibrary`**: `MESH_GENERATORS` 26줄 · `SIZED` 6줄 · `DEFAULT_ATTACH` 9줄 · 숲·우주 넘김 줄 · `_add_glass_surface`(GLASS_GENERATORS의 두 번째 표면) + `glass_material()`(라이브러리당 하나).
- **`HubProps`(CR-WA1)**: `COLLISION_MODE`에 `factory_conveyor` · `forest_turtle_rock` · `forest_vine_arch` · `space_deck_panel` · `space_training_ring` = trimesh, `forest_mushroom_giant` = cylinder · 새 표 `CYLINDER_PROBE_HEIGHT`(버섯 = 보코 키 1.2 m) · `DENSITY_GENERATORS` + 버섯 무더기 · `NO_SHADOW_GENERATORS` + 착륙 데크.
- **`asset_keys.json`** 29줄(mesh 26 · fx 3) · **`budgets.json`** `generators` 26줄(새 `triangles` 행 없음 — Q-1 그대로) + `note` 한 구절. **`asset_check.gd`는 바꾸지 않았다**(새 분류·행 없음).
- **시험**(ID 없음 27): `test_forest_props.gd` 11 · `test_space_props.gd` 10 · `test_npc_accessories_hats_fx.gd` 6 — 실물 생성기 · 실물 자산 키 표 · 실물 배치기 · 실물 RigFactory, 걷기·서기·지나가기 주장은 **실제 물리**(배치기가 만든 충돌 모양에 광선 · 보코 캡슐 겹침)로 본다. **공장 시험 조임**: `test_factory_props.gd` 컨베이어 충돌 = trimesh만(전엔 볼록 껍질도 받음).
- **미리보기 도구** `tests/unit/presentation/procedural/preview/wb_preview_capture.gd`(창 모드 — suite 아님): 갤러리 17 · NPC 줄 앞·뒤 · 모자 · 효과 3 · 숲·별항구 구석 각 2(위 · 보코 눈높이) = 27장 + 흑백 5 + 시트 5 → `build/evidence/P5/wb/`(git 무시).

## 3. 정본과 다르게 한 곳 · 정해 둔 것 (N-WBnn)

- **N-WB01 상태 쌍 = 통째 대안**(N-WA01과 같음): 등불 · 별돛배 · 신호등은 같은 자리 두 마커 — 하나 `visible_when`, 하나 `hidden_when`.
- **N-WB02 작은 행성 원점 = 구 가운데**(9.8절 꼴 규칙 "바닥 가운데"의 예외 — "공중 장식(마커 높이)"이고 마커를 돌리면 제자리에서 돈다. 고리·달은 그 둘레).
- **N-WB03 별자리 원점 = 네 조각을 모은 전체의 바닥 가운데**: 조각마다 같은 마커(관측대 위 하늘 높이)에 두고 모양 k마다 `visible_when` — 그대로 이어 붙는다. 조각 하나만의 바닥은 0이 아니다(시험은 합집합을 본다). x-y 평면(앞 −Z).
- **N-WB04 거대 버섯 충돌 = 밑동 원기둥, 반지름을 재는 높이 = 보코 키**: 배치기 새 표 `CYLINDER_PROBE_HEIGHT`(나무는 그대로 점프 키 2.3 m). 기본 키(2.4 m) 이상이면 갓 아랫면 ≥ 1.3 m라 갓 밑으로 걸어 들어가고(시험: 밑동 밖 모든 꼭짓점 > 1.3 m), 1.2 m 작은 버섯은 갓까지 막는다. 원기둥 높이는 나무와 같은 2.3 m. 기운 갓 = 12°(낮은 쪽 끝도 1.3 m 위).
- **N-WB05 통나무 길이 = X축**(앞에서 보면 길게 — 컨베이어(Z)와 다름, 돌리려면 마커 yaw). 반지름 = 길이에 따라 0.26~0.45 m. 생성기 함수 이름 `fallen_log`(`log`는 GDScript 내장 함수와 겹침 — 키·생성기 이름은 `forest_log` 그대로).
- **N-WB06 구 몸 안테나 → 액세서리**: `NpcParts` 구 장식의 안테나를 지웠다 — 9.8절 "도·레·미 = 구 + `acc_antenna`, 반디 = 구 + `acc_leaf_wings`"에서 몸에 안테나가 남으면 반디도 꼬마 로봇처럼 보인다. 액세서리 없는 `npc_sphere`는 장식 없는 구(저장소의 모듈·견본 데이터에 `npc_sphere` 사용 없음 — 리그 시험·미리보기 도구만 부른다, 기존 시험 영향 0).
- **N-WB07 우주 헬멧 반투명 구 = 두 번째 표면**: `LowPolyCosmetics.GLASS_GENERATORS` · `glass_builder` → 라이브러리 `_add_glass_surface`(재질 `glass_material` — α 0.35 · 정점 색 알베도, 라이브러리당 하나). 불투명 부분(표면 0)은 공유 정점 색 재질. 구 아래쪽은 보코 둥근 꼭대기 속(모자 높이 0.34 m ≤ 0.35 — 바닥 −0.125로 다른 모자 −0.075보다 낮다). 리그 색 덮기 문제는 CR-WB1.
- **N-WB08 부품 도우미 자리**: `slab` · `rod` · `spot_on_dome` · `gear_xy` = `LowPolyCosmetics` 공개 static(기존 "부품 도우미" 칸 — `brim` · `star`와 같은 곳). WA의 `LowPolyFactory._slab`·`_rod`는 그대로 두었다(중복 — CR-WB2).
- **N-WB09 액세서리 ↔ 맞춘 몸 = `NpcParts.NPC_ACCESSORY_RIGS`**(9.8절 쓰는 곳 칸): 크기·높이는 그 몸 소켓 기준. 다른 몸에도 붙지만 맞춤은 보장하지 않는다.
- **N-WB10 셈 = 상자 몸 + 둥근 머리 액세서리**(9.8절 "머리를 둥글게" — 머리 · 화면 · 점 셋이 `acc_number_screen` 하나). 3.6절 "다리 넷"은 `npc_box` 리그(W1 바우도 씀)를 바꾸지 않아 다리 둘 그대로 — 넷으로 하려면 새 리그 모양이 필요한데 9.8절 표에 없다(Q-WB1).
- **N-WB11 반디 잎 날개 크기**: 앞에서 본 실루엣(5 cm 칸 그림)이 도·레·미(구 + 안테나)와 겹침 비율 0.88이라 날개를 키웠다(길이 0.6 · 반폭 0.13 → < 0.85, 시험). 그 대신 허브 NPC 충돌 반지름(`NpcView._fit_body` — 보이는 메시)이 날개 끝(약 0.56 m)까지 커진다.
- **N-WB12 효과 색**: 반딧불 · 별가루 = 월드 파일 보조색 고정(`ProceduralFx.FIREFLY` · `STARDUST`), 비눗방울 = 흰빛을 `sky_top` 쪽 22%(월드를 따름).
- **N-WB13 안개 = 뭉게구름 꼴**: 첫 판(높은 반구 무리)이 미리보기에서 하얀 기둥 무리(유령처럼)로 읽혀 바꿨다(A-9). 둘레 뭉게가 바깥으로 불룩해 볼록 껍질 옆면이 곧거나 바깥으로 기운다 — 점프로 닿는 높이(≤ 1.15 m)에 설 수 있는 면 0(시험 — 실제 광선).
- **N-WB14 W3 계산색 `trunk`가 짙은 보라**(tile_side `#7A5C8C` × 0.72): 아치 기둥 · 통나무 몸은 `wood`(tile_side 밝게)로 — 어두운 덩어리 없음(A-9). 등불 그루터기 · 가지 그루만 `trunk`.
- **N-WB15 착륙 데크 = 그림자 없음**(`NO_SHADOW_GENERATORS` — 광장 바닥과 같게). 별돛배 원점 = 받침 나무 바닥(배는 0.3 m 위에 얹힘).

## 4. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `godot --headless --path . --import` | 끝 0(새 class_name 등록 · `.uid` 생성. 내보내기 프리셋 ERROR 6줄은 기준 커밋에서도 나는 것) |
| `tools/ci/run_tests.sh --add …/test_forest_props.gd --add …/test_space_props.gd --add …/test_npc_accessories_hats_fx.gd --add …/test_factory_props.gd` | 37 testcase · 0 failures |
| `tools/ci/run_tests.sh --add …/procedural --add …/explore_props --add …/characters --add …/test_asset_check.gd --add …/test_visual_asset_keys.gd --add …/integration/explore --add …/unit/presentation/explore` | 186 testcase · 0 failures(PB-T01 · 결정성 · 자산 키 표 ↔ 생성기 · Q-1 · 배치기 · 리그 · 허브 조립 회귀) |
| 변이 실행기(`build/scratch/WB/mutate.py` — 커밋 안 함, 하나씩 넣고 5 suite 실행 뒤 원본으로) | 아래 표 — 30 모두 잡힘(M12는 처음 판에서 뒤 단언이 실행 오류를 내 가드를 넣고 다시 돌림) |
| `godot --path . --resolution 1280x720 -s res://tests/unit/presentation/procedural/preview/wb_preview_capture.gd` | 창 27장 + 흑백 5 + 시트 5(`build/evidence/P5/wb/`) — §5 |

| 변이 | 잡은 시험 |
|---|---|
| M01 등불 켜짐 = 꺼짐 모양에 병 색만 | 등불 상태 쌍 · 결정성(모양끼리 같음) · 팔레트 역할 |
| M02 버섯 원기둥 재는 높이 표 비움 | 버섯(밑동 원기둥 반지름) |
| M03 컨베이어 trimesh 줄 빼기 | 공장 충돌(조인 단언) |
| M04 안개 최소 키 1.6 m | 안개(점프보다 높음) |
| M05 안개 둘레 뭉게 낮고 납작하게 | 안개(실제 광선 — 점프 높이 안 설 수 있는 면) |
| M06 거북 등딱지 1.6 m | 거북 바위(꼭대기 ≤ 점프) |
| M07 아치 기둥 간격 0.55 | 아치 통로(보코 캡슐) |
| M08 데크 윗면 0.4 m | 데크(계단 높이) |
| M09 고리 관 굵게 | 고리(안쪽 아래 끝 ≤ 계단) |
| M10 별돛배 고친 = 고장 | 결정성 · 상태 쌍 |
| M11 별자리 조각 2 안 이어짐 | 별자리 조각 |
| M12 우주 헬멧 반투명 표면 빠짐 | 모자 규칙 |
| M13 톱니 헬멧 바이저 빠짐 | 모자 규칙(앞 요소) |
| M14 셈 머리 = 상자 | 셈 둥근 머리 |
| M15 잎 날개 소켓 = head | 표 대조 · 부착 · 실루엣 |
| M16 구 몸 안테나 되살림 | 실루엣(맨 구) |
| M17 반딧불 중력 −1.5 | 효과 |
| M18 안개 크기 상한 8 | 표 대조 · 안개 |
| M19 행성 원점 = 바닥 | 원점 |
| M20 버섯 무더기 밀도 그룹 빠짐 | 표 대조 · 충돌/밀도 |
| M21 데크 trimesh 줄 빼기 | 표 대조 · 충돌 · 데크(물리) |
| M22 버섯 무더기 들어올림 없음 | 원점(바닥 y = 0) |
| M23 우주 헬멧 별 높이(0.35 넘음) | 모자 규칙 |
| M24 NPC 버섯 갓이 눈을 가림 | 부착(눈 위) |
| M25 등불이 기둥 뒤(+Z) | 등불(앞 −Z) |
| M26 안개에 순백 | 안개 색 |
| M27 고리 신호 점이 뒤 | 앞 −Z |
| M28 버섯 키 인수 무시 | 버섯 크기 |
| M29 비눗방울 색이 월드를 안 따름 | 효과 색 |
| M30 갓 아랫면 키 × 0.5 | 버섯(갓 밑 보코 머리) |

## 5. 미리보기 화면 확인(창 캡처를 직접 열어 봄 — 아트 리뷰는 사람 확인 대기)

- 화면이 잠겨 있지 않아 창 캡처가 됐다. 갤러리 · 흑백 사본 · NPC 줄 · 모자 · 효과 · 구석 모음을 열어 보았다.
- **A-7 색 의존 금지(흑백 사본)**: 등불(닫힌 뚜껑 · 흐린 병 ↔ 젖힌 뚜껑 + 빛 구) · 신호등(낮은 덮개 ↔ 솟은 구 + 띠) · 별돛배(말린 돛 · 기운 돛대 ↔ 펼친 돛 · 반듯한 돛대) 모두 흑백에서 모양으로 갈린다.
- **NPC 옆 실루엣**(보코 + NPC 8 줄, 흑백): 오토(원기둥 + 톱니) · 도(구 + 안테나) · 반디(구 + 잎 날개) · 포리·소리(같은 갓 — 몸 색으로) · 모스(거북) · 노바(원뿔 + 흰 헬멧) · 셈(상자 + 민트 둥근 머리 화면) — 서로 다르다. 첫 판에서 셈 머리(달빛 흰색)와 노바 헬멧이 비슷해 셈 머리를 민트로 바꿨다.
- **R-β · 독자 IP 자기 점검**: 숲 구석은 큰 버섯을 광장 **둘레**에만(한가운데 무리 없음 — 생성기는 한 그루씩, 실제 배치는 C3) · 셈은 상자 머리가 아니라 둥근 머리(격자 위 상자 머리 로봇 구도 아님) · 별돛배는 돛단 둥근 배(코·분사구 없음) · 별자리는 새 돛 모양. **A-8 판정은 사람 몫**.
- **A-9 무섭지 않게**: 안개 첫 판(높은 흰 반구 무리)이 유령처럼 보여 뭉게구름 꼴로 바꿨다(N-WB13) · 짙은 보라 아치·통나무를 밝게(N-WB14) · 칠판 판을 조금 밝게.
- **효과**: 반딧불(등불 둘레 노란 점) · 비눗방울(통풍구 위 비스듬히) · 별가루(데크 위 반짝) 보인다. 처음 캡처에서 입자가 안 보인 것은 미리보기가 프레임 수로 기다려서(창 실행은 프레임이 빨라 고정 30 fps 시뮬레이션이 거의 안 감) — 실제 시간으로 기다리게 고쳤다(효과 코드 문제 아님 — P4 연기도 같은 현상이었다).
- 모자: 톱니 헬멧 · 버섯 모자 · 우주 헬멧(반투명 구 너머로 머리가 보임) — 셋 다 앞 요소(바이저 · 챙 · 별)가 앞에 있다.

## 6. 변경 요청 · 다음 작업자에게

- **CR-WB1(`presentation/characters/procedural_rig.gd` — 단계 1 소유 표 밖, 내 소유는 `procedural_npc_rig.gd`만)**: `apply_cosmetics`가 `visual.color`가 있으면 `mi.material_override`로 **모든 표면**을 덮는다 → 반투명 표면이 있는 꾸미기(`hat_bubble`)에 색을 주면 구가 불투명해진다. 제안: `material_override` 대신 `set_surface_override_material(0, …)`(표면 0만 물들임). 지금은 `space_adventure.cos_hat_bubble`의 `visual.color` = null이면 영향 없음 — **C4에게: 우주 헬멧 꾸미기 정의는 색 null**.
- **CR-WB2(단계 1.5 — WA 파일)**: `LowPolyFactory._slab`·`_rod` → `LowPolyCosmetics.slab`·`rod`로 바꾸면 중복이 없어진다(동작 같음).
- **P5-C3(숲 배치)**: 거대 버섯 = 광장 **둘레**(IP), `variant "<모양>/<키>"`, `collide true`(밑동). 버섯 무더기 `collide false`(밀도). 등불 = 같은 자리 두 마커(0 `hidden_when` · 1 `visible_when`). 안개 덩어리마다 `hidden_when`(걷힘) + `collide true`(걷히면 충돌도 꺼짐 — `set_subtree_enabled`). 거북 바위 앞(−Z) = 머리 디딤돌(땅 → 0.86 → 1.0 m), 모스는 바위 옆. 덩굴 아치 통로 = 마커 Z(길에 맞춰 yaw). 갈림길 표지 화살표 = −X 노랑 · +X 분홍. `core.fx.fireflies` = 등불·연못 둘레.
- **P5-C4(별항구 배치)**: 착륙 데크 `"0/<반지름>"` `collide true`(걷는 바닥). 별돛배 = 두 마커(0 `hidden_when` · 1 `visible_when`). 별자리 = 한 마커(관측대 위 하늘)에 조각 넷 — 모양 k마다 `visible_when`. 작은 행성 = 공중 마커(원점 = 구 가운데) `collide false`. 훈련 고리 통로 = 마커 Z. 신호등 = 두 마커. `core.fx.stardust` = 데크 위 약 3 m.
- **P5-C2(공장)**: `core.fx.bubbles` = 통풍구 마커 + `LowPolyFactory.BUBBLE_VENT_MOUTH`(N-WA03).
- **NPC appearance(Q-P5-8)**: 오토 `npc_cylinder` + `acc_gear_top` · 도·레·미 `npc_sphere` + `acc_antenna`(몸 색 셋) · 반디 `npc_sphere` + `acc_leaf_wings` · 포리·소리 `npc_basic` + `acc_mushroom_cap`(몸 색 둘) · 모스 `npc_turtle`(액세서리 없음) · 노바 `npc_cone` + `acc_round_helmet` · 셈 `npc_box` + `acc_number_screen`. 월드 모자 꾸미기 `visual` = `{kind: procedural, key: core.mesh.hat_gear | hat_mushroom | hat_bubble, socket: null}`(소켓 = head 자동).

## 7. CI

- `tools/ci/run_ci.sh --phase 4`(커밋 `a889031`, 깨끗한 트리) → run **`20261211T153650Z-a889031-q5mj`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 하나**(`not_executed=9 failed=0` — 창 모드 ID 9, `--windowed` 없이 예상).
- C6 `1504 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`(기준 WA 1,477 + 이 작업 27) · V1~V12 PASS(V6 `xml=1504 static=1504` · V11 orphans 0 · V12 `C6=0`) · R1 `required=645 missing=0` · R2 · R4 `planned_total=657` · R5 · M1~M7 · S1 PASS(`checks=157 stages_solved=12`) · L1 `violations=0 files=684` · T1(브랜드 · i18n · 씬 성능 · 에셋) · PI · G1 `dirty=False` PASS.
- 문서: R1 `checks=192 findings=0 ALL PASS` · R2 종료 0(추적 파일 변화 없음) · 계획 ID 추출 `total=657 r4=pass`.
- vault 교훈 노트(창 캡처 실제 시간 기다림 · 물리 시험 · 껍질 옆면 · 실루엣 IoU)는 worktree 경로 가드로 vault에 못 써서 세션 임시 폴더 초안으로 남겼다(Queen/사용자가 옮김).

## 8. Queen 결정 요청

- **Q-WB1**: 셈 "다리 넷"(3.6절) — 9.8절 표(npc_box + 액세서리)로는 다리 둘. 새 리그 모양(예: `npc_box4`)을 Core 0.2.0에 넣을지, 3.6절을 "다리 둘"로 고칠지. 기본안 = 3.6절 문구를 고친다(키 이름 고정 표를 늘리지 않음).
- **Q-WB2**: CR-WB1(`procedural_rig.gd` 한 줄)을 누가 넣을지 — 기본안 = 단계 1.5 P5-I0.
