# Phase 5 단계 1a — P5-WA 아트 ① 공장 + 자산 키 등록 메모

- 작업자: P5-WA · 기준 커밋 `beddddf`(조상 확인 — `git merge-base --is-ancestor beddddf HEAD` = 참) · 브랜치 = 이 worktree 가지
- 지시문: `PHASE5_STEP1_BRIEF.md` §1·§2.3 · 공통 규칙 `PHASE4_STEP2_BRIEF.md` §2·§3 · BRIEF D-014·D-094·D-096 · GAME_DESIGN 9절·9.8절 · 공장 월드 파일 1·3절 · `PHASE4_NOTES_W.md`
- 계획 ID 0(생성기 시험은 ID 없음 — 삼각형 수 · 결정성 · 예산 · 충돌 모양)

## 1. 진행 표

| # | 일 | 상태 | 비고 |
|---|---|---|---|
| 1 | 정본·P4 생성기·배치기·시험 읽기 | 끝 | |
| 2 | 공장 키 9 생성기 + 라이브러리 등록·크기 인수 + 자산 키 + 예산 행 | 끝 | `c6c239e`(키와 생성기 같은 커밋) |
| 3 | 생성기 시험(ID 없음 10) + 변이 11로 판별력 확인 | 끝 | §4 |
| 4 | 미리보기 캡처(창 모드) · 화면 확인 · 통풍구 다듬기 | 끝 | `ce615aa` · §5 |
| 5 | CI `--phase 4` · 보고 | 끝 | §7 — 시험 실패 0 · R3(창 모드 9)만 |

## 2. 만든 것 · 바꾼 것

- **새 생성기 `LowPolyFactory`**(`presentation/procedural/lowpoly_factory.gd`) — GAME_DESIGN 9.8절 공장 키 9, 이름·모양 번호·크기 인수 표 그대로:

| 키(`core.mesh.`) | 모양 | 크기 인수 | 분류 · 예산 행 | 삼각형(실측) | 모양 요지 |
|---|---|---|---|---|---|
| `factory_windmill` | 0 탑 · 1 날개 4장(원점 = 회전축) | — | landmark · hub_building | 220 · 92 | 팔각 기둥 + 놋쇠 띠 + 머리 상자 + 꼬리 날개 + 앞으로 나온 축 꼭지 / 종이 바람개비 날개(22° 비틂) |
| `factory_hall` | 0 | — | landmark · hub_building | 542 | 상자 몸 + 앞뒤로 뻗은 반원 지붕(골판 두 톤) + 박공 햇살 창 + **비대칭 앞면**(왼쪽 미닫이문 · 오른쪽 큰 창) + 옆 둥근 창 |
| `factory_lamp` | 0 꺼짐 · 1 켜짐 | — | prop · hub_rock | 72 · 116 | 꺼짐 = 닫힌 종 갓(꺼진 장치 색) / 켜짐 = 놋쇠 꽃잎 셋이 열리고 빛 구(accent) |
| `factory_shelf` | 0 정리됨 · 1 어지러움 | — | landmark · hub_building | 216 · 216 | 칸마다 상자 3 줄 맞춤 / 셋은 앞 바닥에 흩어짐 · 하나 기댐 · 나머지 기울어짐(결정적) |
| `factory_crate_stack` | 0·1·2 = 1·2·3단 | — | prop · hub_rock | 48 · 84 · 120 | 깔판 + 단마다 작아지고 조금 돌아간 상자(띠 2) |
| `factory_conveyor` | 0 멈춤 · 1 돎 | 길이 4 (2~16) | landmark · hub_building | 200 · 248(4 m) / 460 · 700(16 m) | 낮은 띠(윗면 0.26 m · 가장자리 0.29 m — 계단 0.3 m 아래) · 굴림대 · 양 끝 드럼 / 멈춤 = 가늘고 흐린 V · 돎 = 넓은 accent V + 가장자리 청록 불빛 |
| `factory_charger` | 0 꺼짐 · 1 켜짐 | — | prop · hub_building | 262 · 250 | 팔각 발판 + 뒤 기둥 + 앞으로 뻗은 팔(Γ) + 소켓 · 줄 / 꺼짐 = 플러그가 발판에 누움 · 켜짐 = 소켓에 꽂힘 + 팔 밑 빛 띠 + 발판 고리 켜진 색 |
| `factory_gear` | 0 | 반지름 1.2 (0.4~4) | landmark · hub_building | 212 | x-y 평면(앞 −Z), 톱니 10, 안쪽 고리 · 구멍 무늬 4 · 축통 |
| `factory_bubble_vent` | 0 | — | landmark · hub_building | 330 | 받침(청록 불빛) + 관(놋쇠 고리 2) + 벌어진 입(살 3) + 비스듬히 오르는 납작한 구름 방울 셋 |

- **색**(9.8절 "색"): 윗면·금속판 = `tile_top` · 옆·받침 = `tile_side` · 빛·신호 = `accent` · 방울 = `fog` 쪽 흰빛. 보조색은 공장 월드 파일 1.1절 값을 생성기 상수로(`BRASS` `#D9A441` · `TEAL` `#3DD6C6` · `DEVICE_OFF` `#8A94A6` · `DEVICE_ON` `#7CF0C0`). 글자·숫자 없음.
- **꼴**: 플랫 셰이딩 · 정점 색(재질 하나 공유) · 앞 −Z · 원점 = 바닥 가운데(날개·톱니 = 회전축) · 결정적 · **표 밖 모양 번호 = 0**(`LowPolyFactory.shape_of`).
- **`ProceduralAssetLibrary`**: `MESH_GENERATORS` 9줄(분류 = 9.8절 "예산 범주" 앞 낱말) · `SIZED` 2줄(컨베이어 길이 · 톱니 반지름 — 뜻·기본·범위 9.8절 그대로) · builder 첫머리에 `if LowPolyFactory.has(gen): return LowPolyFactory.build(gen, p, variant, s)` 한 줄(공장 match는 생성기 파일 안).
- **`asset_keys.json`** 9줄(`kind: mesh`, `source: procedural:factory_*`) · **`budgets.json`** `generators` 9줄(새 `triangles` 행 없음 — Q-1 두 표 일치 시험 그대로 통과) + `note` 한 구절. **`asset_check.gd`는 바꾸지 않았다**(새 분류·행이 없어 손댈 곳 없음).
- **시험** `tests/unit/presentation/procedural/test_factory_props.gd`(ID 없음 10 testcase): 9.8절 표 대조(키 ↔ 생성기 ↔ 분류 ↔ 예산 행 ↔ 모양 수 ↔ 크기 인수, 공장 생성기 = 표의 9개 그대로) · 디자인 목표 삼각형(모든 모양 × 크기 최소/기본/최대) · 결정성(위치·색) + 표 밖 번호(n · n+5 · −1) = 모양 0 · 플랫 셰이딩 · 원점(바닥 y = 0, 땅 발자국이 원점을 둘러싸고 가운데) · 상태 쌍이 모양으로도 다름 · 날개 축(날개가 돌아도 탑에 닿지 않음, 가장 낮은 끝 ≥ 보코 키 + 점프) · 크기 인수(톱니 지름 · 컨베이어 길이 · 자름 · 띠 윗면 끊김 없음 · 계단 높이 아래) · 앞 −Z(홀 창 · 충전기 기둥 · 화살표 V) · 상자 단 높이 · **충돌**(실물 HubProps로 9.8절 `collide` 권장 모양마다 놓아 몸 1 · LAYER_WORLD · 충돌이 보이는 모양의 바깥 상자와 같음 · 볼록 껍질, 컨베이어는 위가 계단 높이 아래) · 크기 인수가 배치기를 거쳐 생성기에 닿음 · 월드 팔레트 역할색 + 고정 보조색.
- **미리보기 도구** `tests/unit/presentation/procedural/preview/factory_preview_capture.gd`(창 모드 개발 도구 — suite 아님, 게임 빌드 밖): 공장 팔레트 갤러리 13장 · 상태 쌍 흑백 사본 4장 · 공장 구석 모음 3장 → `build/evidence/P5/factory/`(git 무시).

## 3. 정본과 다르게 한 곳 · 정해 둔 것 (N-WAnn)

- **N-WA01 상태 쌍 = 통째 대안**: P4는 숨기기가 없어 "늘 보이는 것 + 나중에 더해지는 조각"으로 나눴다(`PHASE4_NOTES_W` N-W02). P5는 `hidden_when`이 있으므로 9.8절 지시대로 램프·선반·컨베이어·충전기의 두 모양은 **각자 완결된 모양**이다 — 같은 자리 두 마커에 하나는 `visible_when`, 하나는 `hidden_when`. 둘을 함께 켜면 겹쳐 보인다(데이터 실수 — 모듈 검증이 잡을 일은 아님).
- **N-WA02 바람개비 날개 붙이는 자리**: `LowPolyFactory.WINDMILL_AXIS = (0, 5.0, −0.92)`(탑 원점 기준). 날개 마커는 탑 마커의 **자식 Marker3D가 아니라 형제 마커**여야 한다(자식 Marker3D는 HubProps가 "여러 자리"로 읽어 탑을 하나 더 그린다). 자리 = 탑 위치 + 탑 yaw로 돌린 이 값, yaw = 탑과 같게. 모듈 씬 AnimationPlayer가 그 마커의 `rotation:z`(로컬 Z축 — 날개 면에 수직)를 돌린다. 날개 끝 가장 낮은 높이 = 탑 바닥 + 2.70 m.
- **N-WA03 효과 자리**: 통풍구 효과(`core.fx.bubbles` — P5-WB)를 붙일 마커 = 통풍구 원점 + `BUBBLE_VENT_MOUTH (0, 1.78, 0)`. 홀 크기 상수 `HALL_WIDTH 7.0 · HALL_DEPTH 5.5 · HALL_WALL_TOP 2.85`(벽 장식 톱니를 걸 자리 계산용 — 앞 벽 평면 z = −2.75).
- **N-WA04 컨베이어 방향**: 길이 = 앞뒤(Z), 보내는 방향 = 앞(−Z) — 퍼즐 칸 컨베이어 조각(`piece_conveyor`)과 같은 뜻. 허브에서 옆으로 눕히려면 마커 yaw 90.
- **N-WA05 톱니 두께**: 크기 인수는 반지름뿐이라 두께 = 반지름 × 0.18(0.07~0.45 m로 자름) — 9.8절에 두께 칸이 없어 생성기가 정했다.
- **N-WA06 충전기 모양**: 9.8절 "플러그 내려감 / 꽂힘 + 빛 띠"에 더해 발판 가운데 고리 색도 바꾼다(꺼진 장치 → 켜진 장치 색) — 모양 차이(플러그 높이 · 빛 띠 유무)가 주이고 색은 보조(9.3절 5).
- **N-WA07 미리보기 도구 자리**: `tests/unit/presentation/procedural/preview/`(내 소유 시험 경로 안 새 폴더 — P4는 `explore_props/preview/`).

## 4. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `godot --headless --path . --import` | 끝 0(새 class_name 등록 · `.uid` 생성. 내보내기 프리셋 ERROR 6줄은 기준 커밋에서도 나는 것) |
| `tools/ci/run_tests.sh --add res://tests/unit/presentation/procedural/test_factory_props.gd` | 10 testcase · 0 errors · 0 failures |
| `tools/ci/run_tests.sh --add …/procedural --add …/explore_props --add res://tests/unit/tools/test_asset_check.gd --add res://tests/unit/presentation/puzzle/test_visual_asset_keys.gd --add res://tests/integration/explore` | 84 testcase · 0 failures(PB-T01 · 결정성 · 자산 키 표 ↔ 생성기 · Q-1 · 허브 배치기 · 허브 조립 회귀) |
| 변이 실행기(`build/scratch/WA/mutate.py` — 커밋 안 함, 변이 하나씩 넣고 suite를 돌린 뒤 원본으로) | 아래 표 — 11개 모두 잡힘(M5는 처음 살아남아 원점 시험을 "발자국 가운데"로 조인 뒤 잡힘) |
| `godot --path . --resolution 1280x720 -s res://tests/unit/presentation/procedural/preview/factory_preview_capture.gd` | 창 16장 + 흑백 4 + 시트 2(`build/evidence/P5/factory/`) — §5 |

| 변이 | 잡은 시험 |
|---|---|
| M1 램프 켜짐 = 꺼짐 모양에 색만 바꿈 | 상태 쌍 · 결정성(모양 0 = 1) |
| M2 상자 더미 예산 행 hub_building | 9.8절 표 대조 |
| M3 날개 축을 머리 상자에 붙임(z −0.7) | 날개 축(탑 꼭짓점이 날개 원판 안) |
| M4 표 밖 모양 번호를 그대로 씀 | 결정성 외 9개 |
| M5 홀 원점이 바닥 가운데가 아님(+x 4 m) | 원점(조인 뒤) |
| M6 컨베이어 띠 0.36 m(계단보다 높음) | 크기 인수 · 충돌 |
| M7 톱니 크기 인수 무시 | 크기 인수 |
| M8 홀 몸 색 = 고정색 | 팔레트 역할 |
| M9 홀 창이 뒤 벽 | 앞 −Z |
| M10 선반 어지러움 = 정리됨 자리 | 상태 쌍 · 결정성 |
| M11 컨베이어 크기 최대 12 | 표 대조 · 크기 인수 |

## 5. 미리보기 화면 확인(창 캡처를 직접 열어 봄 — 아트 리뷰는 사람 확인 대기)

- 화면이 잠겨 있지 않아 창 캡처가 됐다. 갤러리 · 흑백 쌍 · 구석 모음을 열어 보았다.
- **A-7 색 의존 금지(흑백 사본)**: 램프(닫힌 종 갓 ↔ 열린 꽃잎 + 구) · 선반(줄 맞춤 ↔ 바닥에 흩어짐) · 컨베이어(가는 V ↔ 넓은 V + 불빛) · 충전기(플러그 아래 ↔ 소켓 높이 + 팔 밑 띠) 모두 흑백에서 모양으로 갈린다.
- **R-β · 독자 IP 자기 점검**: 로봇처럼 읽히는 소품 없음 — 충전기는 Γ 팔 기둥(머리·눈 없음), 램프는 기둥 + 갓, 홀 앞면은 문·창이 비대칭이라 얼굴로 읽히지 않는다. 구석 모음에서 원기둥 NPC(오토 몸) · 구 NPC 셋(도·레·미 몸)과 나란히 두어도 실루엣이 겹치지 않는다(액세서리는 P5-WB 몫이라 몸만). 바람개비는 종이 바람개비 날개(풍차 격자 돛 아님), 지붕은 골판 반원(특정 작품 구도 아님) — **A-8 판정은 사람 몫**.
- 다듬은 것: 통풍구 방울 셋이 곧게 쌓여 눈사람처럼 보여서 바람에 밀리듯 비스듬히 · 납작하게 바꿨다(`ce615aa`).
- 남은 관찰(고치지 않음): 바람개비 탑이 5.55 m로 홀(4.45 m)보다 높다 — "가 보고 싶은 높은 곳"(A-3)으로 의도. 허브 실제 배치는 C2 몫.

## 6. 변경 요청 · 다음 작업자에게

- **CR-WA1(`presentation/explore/hub_props.gd` — 단계 1 소유자 없음 → 1.5 P5-I0 또는 Queen 배정)**: 9.8절 `factory_conveyor` 충돌 = **trimesh**(위를 걷는 낮은 띠). 지금 배치기 `COLLISION_MODE`에 없어 기본 볼록 껍질이 된다. 한 줄 제안: `&"factory_conveyor": COLLISION_TRIMESH`. 껍질이어도 위가 0.29 m라 걸어 올라서지만 띠 사이 홈까지 맞추려면 trimesh. 시험(`test_collision_follows_the_recommended_shape_via_hub_props`)은 두 모양 다 받는다 — 줄이 들어오면 그대로 통과. **같은 표에 P5-WB 몫도 함께 넣으면 한 번에 끝난다**: `forest_mushroom_giant` cylinder · `forest_turtle_rock` · `forest_vine_arch` · `space_deck_panel` · `space_training_ring` trimesh(9.8절 충돌 칸).
- **P5-WB에게(병합 뒤 `asset_keys.json` · `budgets.json` · `procedural_asset_library.gd` · `asset_check.gd` 소유 이전)** — 구조 바꿈:
  - 월드 묶음 생성기 파일 꼴 = `LowPolyFactory`: `const SHAPE_COUNT: Dictionary`(생성기 → 모양 수) · `static func has(gen)` · `static func shape_of(gen, variant)`(표 밖 = 0) · `static func build(gen, palette, variant, size) -> LowPolyMeshBuilder`. 라이브러리 builder 첫머리 넘김 줄을 숲·우주에 하나씩 더하면 된다(`if LowPolyForest.has(generator): return LowPolyForest.build(…)`).
  - 라이브러리 `MESH_GENERATORS`·`SIZED`에 줄 추가 · `budgets.json` `generators`에 줄 추가(새 `triangles` 행 없음 — 9.8절) · `asset_check.gd`는 새 분류가 없으면 손댈 곳 없음.
  - 시험 꼴 = `test_factory_props.gd`의 `SPEC`(9.8절 행 복사) · `DESIGN_TARGET` · 변이 확인. 보조 도형 `_slab`(볼록 다각형 판) · `_rod`(두 점 막대)는 이 파일 안 static — 쓰려면 같은 꼴로 복사하거나 `LowPolyMeshBuilder`에 옮기는 것을 WB가 정한다(그 파일은 단계 1 소유자 없음 — 옮기려면 변경 요청).
- **P5-C2에게(공장 허브 배치)**: N-WA02(날개 형제 마커 + `rotation:z` 트랙) · N-WA03(효과 자리 · 홀 크기) · N-WA04(컨베이어 방향) · 상태 쌍은 마커 둘(N-WA01). `collide` 권장값 = 9.8절 표(탑 true · 날개 false · 램프 false · 톱니 false · 나머지 true).

## 7. CI

- `tools/ci/run_ci.sh --phase 4`(커밋 `c8b5603`, 깨끗한 트리) → run **`20261211T142204Z-c8b5603-5wt8`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 하나**(`not_executed=9 failed=0` — 창 모드 ID 9, `--windowed` 없이 예상).
- C6 `1477 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`(1,045 s — 기준 1,467 + 이 작업 10) · V1~V12 PASS(V6 `xml=1477 static=1477` · V11 orphans 0 · V12 `C6=0`) · R1 `required=645 missing=0` · R2 · R4 `planned_total=657` · R5 · M1~M7 · S1 PASS(`checks=157 stages_solved=12`) · L1 `violations=0 files=678` · T1(브랜드 · i18n · 씬 성능 · 에셋) · PI · G1 `dirty=False` PASS.
- 문서: R1 `checks=192 findings=0 ALL PASS` · R2 종료 0(추적 파일 변화 없음).

## 8. Queen 결정 요청

- **Q-WA1**: CR-WA1의 `hub_props.gd` 한 줄을 누가 넣을지(단계 1 소유 표에 없음). 기본안 = 단계 1.5 P5-I0이 WB 몫 4줄과 함께.
