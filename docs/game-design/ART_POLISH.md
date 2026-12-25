# 그림 다듬기 — 방향 · 약속 · 나눔 (Core 0.5.0, 2026-12-25, BRIEF D-193)

사용자 요청(2026-12-25): "BoKo 디자인 및 그래픽 퀄리티 개선해주세요. 완성도 있게 될 수 있도록 품질 점검해주세요."

## 1. 무엇이 부족했나 (0.4.0 화면 77장을 보고)

| # | 보이는 것 | 까닭 |
|---|---|---|
| 1 | 3D 가장자리가 깨져 보임 | 기본 화질 "낮음" = 3D를 75 % 크기로 그리고 가장자리 다듬기 끔 |
| 2 | 하늘이 한 가지 색, 섬이 허공에 뜬 느낌이 없음 | 배경 단색 |
| 3 | 섬이 텅 비어 있음 | 땅 한 색 · 나무 20그루 · 길 없음 · 그림자 없음 |
| 4 | 보코와 친구들이 각진 통처럼 보임 | 몸이 플랫 셰이딩 저폴리 |
| 5 | 대화 · 미션의 친구 얼굴이 동그라미에 점 셋 | 자리 표시 그림이 그대로 남음 |
| 6 | 첫 화면 제목이 흰 상자 속 글자 | 로고 없음 |
| 7 | 월드맵 섬 넷이 색만 다른 판 | 섬마다의 모습 없음 |
| 8 | 퍼즐 판이 단색 배경에 떠 있음 | 판 둘레 꾸밈 없음 |
| 9 | 흰 카드 위 흰 단추가 아래 줄만 보임 | 단추 테두리 · 바탕 차이 없음 |
| 10 | 새 블록 그림이 작고 리본이 잘림 · 이야기 장면 글이 왼쪽 위에 붙음 · 끝 화면 별이 치우침 | 배치 |

## 2. 방향

- 참고 그림의 **원칙**만 따른다(GAME_DESIGN 9.1절): 면이 보이는 로우폴리 · 따뜻한 해와 푸른 그늘 · 떠 있는 섬과 드러난 바위 · 빽빽한 소품 · 길로 이어진 구역. 구도 · 물건 · 캐릭터는 베끼지 않는다.
- **땅 · 나무 · 바위 · 건물 = 면이 보이게. 캐릭터(보코 · 친구들)와 꾸미기 = 둥글고 매끈하게**(`LowPolyMeshBuilder.smooth_normals`) — 배경과 갈리고 귀엽다.
- 색은 월드 팔레트에서. 그늘은 회색이 아니라 푸른 쪽, 볕은 노란 쪽. 순백 넓은 면 금지.
- 아이가 읽어야 하는 것(보코 방향 · 칸 경계 · 높이 · 블록 · 단추)이 언제나 꾸밈보다 먼저다. 꾸밈이 놀이 정보를 가리면 뺀다.
- 무섭지 않게 · 광고 없음 · 글자를 그림에 넣지 않음(번역).

## 3. 바탕 (이미 있음 — 모두 이것을 쓴다)

| 이름 | 하는 일 |
|---|---|
| `SceneLook` | 해 · 주변광 · 하늘 돔 · 구름바다. 3D 장면은 자기 빛을 만들지 않고 이것을 쓴다 |
| `LowPolyMeshBuilder` | `bake_light`(구운 명암) · `grade_height`(높이 물들이기) · `soften_normals` · `smooth_normals` · `flatten_below` · `vertex_count` |
| `LowPolySky.puff_cluster` | 구름 |
| `LowPolyPalette` | `grass_deep/sun/dry` · `foliage_pine` · `path/path_edge` · `contact_material` |
| `HubDecor` · `LowPolyDecor` | 허브 길 · 풀 · 접지 그림자 · 먼 섬 나무 |
| `ProceduralAssetLibrary.raw()` | 구운 빛을 끈 라이브러리(색 역할 시험용) |
| `tools/development/art/run_shot.sh` | **창 없이** 화면 찍기(초점을 뺏지 않음) |
| `run_p4_flow.sh --plan p6_menu --no-window` | 화면 34장을 창 없이 한 바퀴(약 100초) |

## 4. 지키는 한도

- 네 섬 모듈(`modules/**`)의 스테이지 · 문장과 저장 형식은 바꾸지 않는다. **D-195 · D-196으로 푼 것**: 이야기 카메라와 배우 자리 · 엔딩에 필요한 소품(기존 Core 생성기만) · 친구와 게시판의 방향 · 모자 목록 그림(네 모듈 1.1.1). 규칙 · 판정 · 진행도 그대로. 충돌은 보이는 모양에서 만들어지므로 소품이 커지거나 둥글어지면 조금 달라진다 — 새 길이 열리거나 막히지 않는지 잰다(6절).
- 삼각형 한도 = `tests/performance/budgets.json`. 셰이더 · 후처리 · 실시간 그림자를 새로 쓰지 않는다(그림자는 품질 "보통" 이상에서 QualityPresets가 켠다). 재질은 공유하고, 되풀이하는 것은 MultiMesh 하나로.
- 접근성: 글자 대비 · 최소 글자 22 px · 단추 크기 · 고대비 · 움직임 줄이기 · 색만으로 구분하지 않기(UI_UX_SPEC)를 그대로 지킨다.
- 새 글자를 넣으면 ko · en 카탈로그에(하드코딩 금지). 사용자 화면의 말투는 지금 규칙을 따른다.
- 새 외부 그림 · 모델 · 글꼴을 들이지 않는다(모두 코드로 만든다).

## 5. 나눔 (한 파일은 한 사람만)

| 갈래 | 맡는 파일 |
|---|---|
| A 캐릭터 | `presentation/characters/**` · `procedural/boko_parts.gd` · `npc_parts.gd` · `lowpoly_cosmetics.gd` · `hud/dialogue_box.*` · `hud/mission_panel.*` · `hud/npc_bubble.gd` · 새 `characters/portrait_*.gd` |
| B 명소 | `procedural/lowpoly_landmarks.gd` · `lowpoly_factory.gd` · `lowpoly_forest.gd` · `lowpoly_space.gd` · `lowpoly_props.gd` · `lowpoly_collectibles.gd` · `lowpoly_decor.gd` · `lowpoly_terrain.gd` · `procedural_fx.gd` · `explore/**` |
| C 퍼즐 판 | `procedural/lowpoly_puzzle.gd` · `presentation/puzzle/**` · `presentation/studio/**`의 3D 장면 · `editor/board_frame.gd` · `hud/board_overlay.gd` · `hud/overlay_marks.gd` |
| D 메뉴 3D | `menus/main_menu/**` · `menus/world_map/**` · `menus/ending/**` · `menus/first_run/**` · `menus/boot/**` · `hud/cutscene_overlay.*` · `ui/overlays/loading_overlay.*` |
| E 2D 화면 | `presentation/ui/**`(위 overlay 빼고) · `menus/`의 stage_select · reward · character_status · learning_guide · pause · parent · settings(화질 줄 빼고) · `hud/explore_hud.*` · `hud/hint_card.gd` · `hud/failure_panel.gd` · `editor/**`(board_frame 빼고) · `procedural/new_block_art.gd` · `assets/ui/**` |
| Queen | 바탕(3절) · 화질 자동 고르기(`app/perf/**` · 설정 화질 줄) · 측정 · 문서 · 병합 · 게이트 |

## 6. 충돌이 달라진 만큼 (검토에서 잼, 0.4.0과 비교)

- 둥근 나무 둘레 0.969 → 1.056 m(숲은 0.945 → 1.059 m), 언덕 비탈의 면 나눔, 섬 가장자리의 들쭉날쭉한 끝, 숲섬 안개 둘레(최대 16 cm).
- 모험섬 안쪽에서 걷지 못하게 된 넓이 약 11 m²(섬의 1 % 안쪽 — 잎이 커진 나무 둘레). **친구 · 게시판 · 정거장 · 방울까지의 거리는 거의 그대로**이고 새로 열리거나 막힌 길은 없다.
- 그대로 두는 까닭: 충돌이 보이는 모양보다 작으면 보코가 잎 속으로 들어간다(GAME_DESIGN 4.1.2절 "보이는 모양을 덮는 충돌").

## 7. 반박 검토 (만들지 않은 세 사람)

- 코드와 안전: 큰 것 0 · 중간 6 · 작은 것 7 — 모두 고치거나(12) 이유를 적음(1 — 6절 충돌). 중간 여섯 = 「기본값으로」가 자동 화질을 끔 · 새 초상이 움직임 줄이기를 따르지 않음 · 숨은 초상도 그려짐 · 섬 크기 오타 하나로 허브 입장이 멈춤 · 스테이지가 많은 미션이 화면 밖으로 나감 · 가장 느린 컴퓨터에서 화질이 내려가지 않음.
- 화면(새로 찍은 그림만 보고): 큰 것 6 · 중간 7 · 작은 것 7. 큰 것 가운데 둘은 0.4.0에도 있던 것(BUG-0144 엔딩의 빈 하늘 · BUG-0145 뒷모습으로 열리는 보코 화면). 고치다가 하나를 더 찾음(BUG-0146 광장을 등진 게시판과 친구).
- 배운 것: 자동 점검이 "끝까지 재생됨"만 보면 무엇이 보이는지는 모른다 → 자막마다 주인공이 화면 안 · 자막 상자 위 · 가려지지 않음을 재는 시험을 둔다(`test_cutscene_framing.gd`). 마커의 방향도 잰다(`test_hub_facing.gd`).
- **두 번째 화면 검토(D-197 — 첫 검토의 고침이 모두 합쳐진 뒤, 또 다른 새 사람)**: 큰 것 3 · 중간 11 · 작은 것 6. 모두 고침. 넷은 0.4.0에도 있던 것(BUG-0147 목표 개수의 뒷자리 · BUG-0148 힌트 띠 · BUG-0149 낱말 끊김 · BUG-0150 바람 띠).
- 두 번째에서 배운 것: 처음 상태만 보면 놓친다 — 숫자가 두 자리가 된 뒤, 힌트를 셋 다 연 뒤, 실패한 뒤, 문을 지나 뒤에서 본 뒤를 찍어야 보였다 → **나올 수 있는 가장 긴 값 · 가장 큰 보상 · 실패할 수 있는 모든 칸 · 모든 친구와의 대화**를 도는 시험으로 바꿨다(`test_puzzle_screen_room.gd` · `test_reward_screen_room.gd` · `test_art_review_hub.gd` · `test_hub_floor_review.gd`).
- **창 시험을 먼저 돌려 더 찾은 것(D-199)**: 빛과 바닥이 바뀌자 보코 몸 색과 바닥의 색 차(GAME_DESIGN 7.6절 규칙 ②)가 80칸 가운데 7칸에서 기준 아래로 내려갔다(BUG-0064가 되살아남). 눈으로는 괜찮아 보여서 검토자도 Queen도 놓쳤다 → 문턱은 그대로 두고 광장 표지 · 돌 · 밤하늘 그늘 · 얼굴판을 고쳐 80/80. **빛 · 바닥 · 그림자를 바꾸면 `run_p4_flow.sh --plan p6_boko --no-window`를 바로 돌린다**(창 없이 1분).
