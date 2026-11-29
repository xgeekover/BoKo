# Phase 2 작업 메모 — P2-A 캐릭터 리그·절차 로우폴리 자산·CC0 효과음 (작업자 메모, 정본 아님)

> P2-A가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는다. 설계 정본(docs/**의 ARCHITECTURE·DATA_MODEL·TEST_PLAN·ADR·GAME_DESIGN)은 고치지 않았다.
> 형식: `N-Axx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안". 계약 질문·변경 요청은 따로 표시.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `c2c48e9`(merge 불필요). 기준선 `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`(424 testcase, run_id `20261129T215507Z-c2c48e9-oycu`) |
| 1. 정본 읽기 | 완료 | PHASE2_PLAN(P2-A 행·D-050), WAVE1_BRIEF §2~§5, BRIEF §8·D-001~D-050, ADR-0010, ARCHITECTURE §2.3·§2.4·§5.9·§5.14.6·§9·§10.1·§10.2, DATA_MODEL §1.1·§1.6·§8.2.1·§8.3·§11.2, PERFORMANCE_PLAN §5.1~§5.6, TEST_PLAN §3.13(PB)·PS-T08·PS-T11, GAME_DESIGN §1.3·§3·§7.6·§9·§10, UI_UX_SPEC §7.1. 무드보드 jpg는 git 제외라 이 worktree에 없다 — GAME_DESIGN §9.1의 원칙(A1~A6)만 따랐다(메인 체크아웃은 읽지 않는다 — 공통 지시 §2) |
| 2. 절차 생성기 | 완료 | `presentation/procedural/`: `LowPolyMeshBuilder`(면 법선 플랫 셰이딩, 정점 색 — 상자·깎은 상자·원기둥·구·돔·초타원 둥근 상자·토러스·띠·울퉁불퉁 구), `LowPolyPalette`(theme.palette 6색 → 소품 색 계산, 공유 재질), `LowPolyProps`(나무 2·바위 2·풀·꽃·울타리·다리·작은 집·구름), `LowPolyTerrain`(허브 섬 — 들로네 윗면·흙 띠·바위 뿌리, 작은 섬, 언덕, 보드 타일), `LowPolyCosmetics`(모자 4·옷 2·장신구 2·NPC 장신구 4), `BokoParts`·`NpcParts`, `ProceduralAssetLibrary`(생성기 목록·캐시·기본 붙일 자리), `PropScatter`(MultiMesh, 16 m 덩어리, 인스턴스 색, visibility_range_end) |
| 3. 리그·RigFactory | 완료 | `ProceduralRig`(@abstract 공통 — 위상 트윈 2개 + 상태별 평행 트윈), `ProceduralBokoRig`, `ProceduralNpcRig`(7모양), `RigFactory`(키 → source → 등록된 구현, 데이터·코드 두 교체 길) |
| 4. 자산 키 | 완료 | `core/data/assets/asset_keys.json` 43키 = rig 8 · mesh 26 · sfx 9 |
| 5. CC0 효과음 | 완료 | Kenney 공식 사이트 팩 4개에서 소리 13 + License.txt 4(아래 "효과음 출처") |
| 6. 테스트(PB-T01 + 단위) | 완료 | 5 suite 33 케이스(아래 실행 기록) |
| 7. 화면 확인 스크린샷 | 완료 | `build/evidence/P2/rig/` 26장 + 시트 2장(아래 "스크린샷") |

## 만든 것 요약

- **보코(독자 디자인)**: GAME_DESIGN §3.1 표의 부품을 코드로 — 초타원 "보석 같은 둥근 상자" 한 덩어리 몸(코랄), 몸 곡면을 따라 휜 크림 얼굴판(D1), 노란 탐험 모자 + 앞으로 튀어나온 챙(D2), 등의 청록 블록 주머니(덮개가 열림) + 뒤로 기운 꼬리 깃발(D3), 짧은 팔(벙어리장갑)·다리·남색 신발, 블롭 그림자. 표정 4종(웃음·크게 웃음·놀람·갸웃 — 입 메시 교체), 눈 깜빡임. 모델 **599 삼각형**(GAME_DESIGN §9.5 목표 ≤ 600 충족), 숨긴 효과 포함 1,031(PERFORMANCE_PLAN 3,000 안).
- **NPC 7모양**: basic·cylinder(루미형)·box(바우형)·cone(솔형)·sphere·turtle·tangly(구름) — 실루엣이 서로 다르다. 266~400 삼각형(숨긴 효과 포함 546~680).
- **애니메이션 8상태**(GAME_DESIGN §3.3·§3.4 묘사대로): idle 숨쉬기·깜빡·깃발 살랑 / walk 칸당 바운스 2회·기울임·팔다리 흔들기 / run 앞으로 숙임·팔 뒤로·깃발 눕기 / turn 살짝 뛰며 기울기·착지 찌그러짐 / jump 준비 찌그러짐 → 늘어남 → 만세 → 착지 / interact 기울여 팔 뻗기·덮개 열림·반짝(할 것 없음 = 두 팔 벌리고 갸웃 + "?" 구름) / success 콩콩 만세 → 360° 빙글 → 모자 톡 → 손 흔들기 / fail 종류별(떨어짐 = 팔 휘젓기 → 가라앉기 → 구름 퐁, 물 = 첨벙 + 물방울 왕관 + 부르르, 연료 = 푸시식 연기 + 둥실, 한도 = 빙글빙글 털썩, 그 밖 = 두리번 + 머리 긁고 웃기). walk + `bump` = 제자리 "콩" + 별 3개 0.6 s.
- **꾸미기**: 소켓 head·back·hand_r·face + 몸 띠(outfit) + body_color(몸 재질 알베도, 팔다리 = 9 % 진하게).
- **RigFactory**: `core.rig.*` → asset_keys source → 등록된 만들기 함수. `from_assets(AssetLoaderPort)`(P2-D가 `services.assets`로) · `from_key_table(AssetKeyTable)` · `register_builder(source, 함수)` · `loadout_from_appearance(NPC appearance)`.

## 효과음 출처·라이선스 확인 (D-050)

| 팩(공식 페이지) | 받은 zip | 라이선스 확인 | 고른 소리 → 키 |
|---|---|---|---|
| Kenney Impact Sounds 1.0 <https://kenney.nl/assets/impact-sounds> | 800,850 B · SHA-256 `029d734a…de77f8` | 팩 `License.txt` "License: (Creative Commons Zero, CC0)" — 같이 둠 | `footstep_grass_000~004.ogg` → `core.sfx.foot_grass`(AudioStreamRandomizer `foot_grass.tres`), `impactSoft_medium_000.ogg` → `core.sfx.land` |
| Kenney Interface Sounds 1.0 <https://kenney.nl/assets/interface-sounds> | 834,536 B · `f2193d07…81232` | 같음 | `click_001.ogg` → `core.sfx.ui_tap`, `pluck_002.ogg` → `core.sfx.interact` |
| Kenney Music Jingles <https://kenney.nl/assets/music-jingles> | 1,239,525 B · `b729ba57…197b8` | "License (Creative Commons Zero, CC0)" | `jingles_PIZZI10/02.ogg`·`jingles_STEEL02.ogg` → `core.sfx.success_1/2/3`, `jingles_PIZZI05.ogg` → `core.sfx.fail` |
| Kenney Digital Audio <https://kenney.nl/assets/digital-audio> | 990,367 B · `24e6ce28…e4f06` | "License (Creative Commons Zero, CC0)" | `phaseJump1.ogg` → `core.sfx.jump` |

- 받는 법: 공식 페이지의 내려받기 단추가 부르는 사이트 자체 요청(`https://kenney.nl/download-link/<팩 id>` → `https://kenney.nl/download/<팩 id>/<서명>?expires=…` — kenney.nl 밖이면 받지 않게 스크립트로 막음). 다른 재배포 사이트 안 씀. zip은 `build/scratch/P2-A/dl/`(git 제외)에만. UI Audio 팩도 받았으나 쓰지 않아 저장소에 없다.
- 고르는 법(듣지 못하므로 파형 실측): 스크래치 분석기(Godot `AudioStreamPlayback.mix_audio` → 11 kHz 자기상관으로 100 ms 구간 기본 주파수·RMS)로 길이·최대 dBFS·음높이 윤곽을 재서 골랐다 — 성공 = 오르는 아르페지오(PIZZI02 263→459 Hz, PIZZI10 290→394 Hz, STEEL02 263→459 Hz 1.39 s), 실패 "어—오" = 높은 음 → 낮은 음 두 음(PIZZI05 368 → 216 Hz, 0.54 s, −5.6 dBFS — 부저형 error_* 소리는 피함, GAME_DESIGN §10.1), 점프 = 오르는 소리(phaseJump1 175→298 Hz), 착지 = 부드러운 충돌 0.12 s, 버튼 = 0.10 s 클릭. **사람 귀로 듣는 확인은 아직** — 단계 2 시연·사용자 점검 때 바꿀 수 있다(키만 고치면 됨).
- 파일 이름 규칙: 원본 이름 그대로, 폴더 = `assets/audio/sfx/kenney_<팩 이름 snake>/`, Music Jingles의 하위 폴더(`Pizzicato jingles/`·`Steel jingles/`)는 평평하게. `License.txt` 4개는 줄바꿈만 LF로 바뀜(저장소 `.gitattributes` `* text=auto eol=lf`) — 대장에 원본·저장소 사본 SHA-256 둘 다.
- `assets/THIRD_PARTY.md`: 기존 글꼴 줄과 같은 꼴로 **파일마다 한 줄**(17줄) + 변경 이력 1줄. 소리 합계 127,285 B.

## 스크린샷 (Queen 화면 확인 — Compatibility 렌더러, 1280×720, M4)

`build/evidence/P2/rig/`(git 제외): `boko_front.png`·`boko_side_right.png`·`boko_back.png`·`boko_three_quarter_top.png`·`boko_top_down.png` / 상태별 `boko_state_{idle,walk,run,turn,jump,interact,interact_nothing,success_spin,success_wave,fail_fall,fail_water,fail_goals,fail_dizzy,walk_bump}.png` + 묶음 `boko_states_sheet.png` / 꾸미기 `boko_cos_*.png` + `boko_cosmetics_sheet.png` / `npc_lineup.png`(보코 + NPC 7) / `props_lineup.png` / `hub_island_multimesh.png`(허브 섬 + MultiMesh 소품 270개).
다시 찍기: `godot --path . --resolution 1280x720 -s res://tests/unit/presentation/characters/preview/rig_preview_capture.gd`(창 모드, 격리 HOME 권장 — 한 번 재생 상태는 트윈을 멈추고 `custom_step`으로 정한 시각까지 진행해 결정적).

## 정본과 다르게 한 곳 / 보충 (Queen 검토 요청)

- **N-A01 PB-T01 파일 위치** — TEST_PLAN §3.13 머리는 `tests/unit/presentation/test_perf_budgets.gd`, 지시는 "`tests/performance/**`의 PB-T01 파일". 그런데 C6(`run_tests.sh`)는 `tests/unit·integration·module·scenario`만 돌린다 → `tests/performance`에 두면 R3 `not_executed`. 그래서 **`tests/unit/presentation/procedural/test_procedural_mesh_budgets.gd`**(내 소유 경로)에 두었고 예산 값 파일만 지시대로 `tests/performance/budgets.json`. 판정기는 파일 위치를 보지 않는다(R1~R3 영향 없음). **관련 — PS-T11**: `--phase 2`부터 `tests/performance`에 suite ≥ 1이 있어야 하는데 이 폴더에 suite를 두면 C6가 안 돌린다(위와 같은 이유) — P2-C의 BENCH suite가 들어올지, C6에 `tests/performance`(벤치 전용 suite 제외)를 넣을지 **Queen 결정 요청**. 실측: `--phase 2`에서 PS-T11 = "no suite in tests/performance (phase 2)"로 실패(내 변경 전에도 같음 — 이 폴더엔 suite가 없었다). V6 정적 개수(`judge_ci.py` TEST_SUITE_ROOTS)는 `tests/performance`를 세지 않으므로 벤치 전용 suite를 두어도 V6는 깨지지 않는다.
- **N-A02 삼각형 예산 두 표가 다름** — GAME_DESIGN §9.5(보코 ≤ 600, NPC ≤ 500, 타일 ≤ 24, 나무 ≤ 120, 바위 ≤ 60, 허브 ≤ 60 k)와 PERFORMANCE_PLAN §5.2(3,000 · 2,000 · 60 · 300 · 150 · 40,000). 지시대로 `budgets.json` = PERFORMANCE_PLAN §5.2. 실제 값은 디자인 목표도 대부분 맞춘다: 보코 599 · NPC 266~400 · 나무 79/49 · 바위 24/**62**(GD 60 초과 2) · 보드 타일 **36**(GD 24 초과 — 깎은 모서리 + 잔디 띠, PP 60 안) · 허브 섬 556 · 작은 섬 218 · 집 100 · 꾸미기 30~104. PB-T01은 리그의 **숨긴 효과 메시까지** 센다(엄격). 제안: GAME_DESIGN §9.5를 "디자인 목표", §5.2를 "검사 상한"으로 문구 정리.
- **N-A03 turn은 방향을 바꾸지 않는다(계약 질문)** — §9.1 "제자리 애니메이션만 · 이동은 리그 밖"을 방향에도 적용: 리그는 0.12 m 깡충 + 회전 쪽으로 기울기·살짝 비틀기 + 착지 찌그러짐만 하고 끝나면 쉬는 자세(루트 회전 0). **실제 90° 회전은 리그 밖**(PlayerController / ActorView가 같은 길이 `get_state_duration(&"turn")`/speed로 트윈) — §9.2 그림에 회전 주체가 안 적혀 있어 확인 요청. params `{"direction": &"left"|&"right"}`(기본 right).
- **N-A04 jump의 포물선(계약 질문)** — params에 `height_delta`가 **있으면**(퍼즐) 몸(Model 노드)에 정점 0.4 m + 0.25 m × max(오르는 단, 0)(높이 한 단 = 0.5 m, GAME_DESIGN §9.6 — 직선 이동 중간점 위로 "0.4 m + 오르는 높이의 절반")의 호를 더하고 블롭 그림자를 줄인다. **없으면**(탐험 — 물리가 몸을 띄움) 제자리 동작만(겹쳐 두 번 뛰지 않게). §9.1 params 예시에 이 뜻을 적을 것을 제안.
- **N-A05 fail 길이 = 종류와 무관하게 1.2 s** — GAME_DESIGN §3.3은 0.9~1.4 s, 그런데 `get_state_duration(state)`에 params가 없어 종류별 길이를 알릴 수 없다 → 모두 1.2 s(state_finished도 1.2 s/speed). 받는 kind: `fall`·`void`·`vanish`(구름 퐁), `water`, `fuel`, `limit`·`step_limit`·`loop`(어지러움), 그 밖(목표 미달 — 두리번 + 머리 긁기). 원문 §9.1 표의 `{kind: fall|water}`·`{kind: fuel}`와 맞음.
- **N-A06 state_finished 규칙 보충** — 한 번 재생 상태가 다른 상태로 **끊겨도** state_finished(끊긴 상태)를 다음 프레임에 보낸다(기다리는 쪽이 멈추지 않게, 리그가 그 사이 해제되면 엔진이 버림). 반복 상태(idle·walk·run)는 보내지 않는다 — walk + bump도(퍼즐은 자기 트윈 길이로 기다린다). `play_state(walk|run|idle)`은 걸음 위상을 0으로 되돌려 퍼즐 한 칸 = 한 주기(0.45 s)가 맞게 한다. 트리 밖에서 부른 play_state는 `_ready`에서 마지막 것만 재생.
- **N-A07 경고는 BokoLog로(push_warning 안 씀)** — GdUnit 설정(`report/godot/push_error=true`)에서 push_warning도 "Godot Runtime Error"로 테스트를 실패시킨다(실측). 그래서 리그·팩토리는 주입된 `BokoLog`(범주 `&"scene"`, data.code = `rig_unknown_state`·`cosmetic_unbuildable`·`rig_unknown_key`·`rig_builder_null`)로만 경고하고 `last_warning`에 남긴다. 로거는 `RigFactory.from_assets(assets, library, logger)` → `ProceduralRig.configure(…, logger)`. 모르는 rig 키 = 대체 `procedural:npc_basic` 리그 + 경고(null을 돌려주지 않음 — 게임 계속).
- **N-A08 꾸미기 loadout 해석 규칙(구현이 정한 것)** — 값 = CosmeticDefinition.visual(또는 `visual` 키를 가진 정의 전체). 붙일 자리 순서 = `visual.socket` → 생성기 기본(`ProceduralAssetLibrary.DEFAULT_ATTACH`, 예: `acc_hardhat`·`acc_bread_hat` → head, `acc_map_roll` → back, `outfit_glasses` → face, `acc_flag` → hand_r) → 칸 기본(hat → head, outfit → 몸 띠 `OutfitAnchor`, accessory → back). `visual.color`는 그 메시를 물들인다(재질 알베도 × 정점 색). `kind: "scene"`은 아직 못 붙인다(ResourceManager 연결 = P2-D, 경고 후 건너뜀). hat이 비거나 못 만들면 기본 탐험 모자, body_color 없으면 코랄. apply_cosmetics는 **전체 교체**(이전 장식은 지운다).
- **N-A09 NPC appearance → loadout** — DATA_MODEL §8.3 `appearance {body_color, accessory}`를 `RigFactory.loadout_from_appearance()`가 `{body_color: {color}, accessory: {key}}`로 바꾼다(P2-D의 NpcView가 쓸 것).
- **N-A10 자산 키 이름·범위** — 꾸미기 메시는 W1 문서 예(`core.mesh.hat_leaf`)를 따라 `core.mesh.hat_*`·`outfit_*`·`acc_*`(꾸미기 ID `core.cos_*`와 다름). DM-GD-11의 NPC 리그 5종 + `core.rig.npc_basic`(W1·sky_garden 예시가 씀) + `core.rig.tangly`(source `procedural:npc_tangly`). `core.visual.*`(타일·엔티티·구름 발판 표현 = 메시 + 애니메이션)는 **P3(BoardView) 몫이라 등록하지 않았다** — 메시 생성기 `tile_block`·`cloud`는 있다. 보충: W1 월드 문서는 NPC 3명 모두 `core.rig.npc_basic`인데 GAME_DESIGN §3.6은 실루엣을 다르게(원기둥·상자·원뿔) 요구 → P4 W1 world.json에서 `npc_cylinder`·`npc_box`·`npc_cone`을 쓰기를 제안.
- **N-A11 효과음 키** — `core.sfx.interact`는 GAME_DESIGN §10.2 목록에 없는 새 키(탐험 상호작용 공용 — 퍼즐용 `pickup_item`·`nothing`·`deliver`는 목록에 있음). 목록에 더할 것을 제안. 성공은 목록대로 `success_1~3`. 발소리는 `foot_<style>` 중 `foot_grass`만(W1).
- **N-A12 대장 검사 범위(도구 변경 요청)** — PS-T08(`tests/unit/tools/test_project_settings.gd`, 내 소유 아님)은 `addons/` 폴더·`assets/fonts/` 파일만 본다. `assets/audio/**`는 내 테스트 `test_core_sfx_keys.gd::test_every_third_party_audio_file_is_in_the_ledger`가 대신 본다. **요청**: PS-T08이 `assets/audio/**`(·앞으로의 `assets/**` 서드파티)도 보게 확장.
- **N-A13 `presentation/characters/character_rig.gd.uid` 미커밋(Queen 파일)** — 단계 0 계약 파일의 `.uid`가 저장소에 없어 `--import` 때마다 새로 생긴다(작업자마다 다른 uid → 병합 때 충돌·`--phase` G1 "깨끗한 트리" 실패 원인). 내 브랜치엔 넣지 않았다. **요청**: Queen이 하나를 커밋.
- **N-A14 디자인 결정(보코)** — 첫 캡처에서 모서리 깎은 상자 몸 + 사각 얼굴판이 "상자 머리 로봇·TV 화면"처럼 보였다(GAME_DESIGN §1.3 피할 것 1행) → 몸을 초타원(지수 3.2) "보석 같은 둥근 상자"(§3.1 표가 허용한 두 번째 방법)로, 얼굴판은 몸 곡면을 따라 휘고 모서리를 둥글게. head 소켓 위치는 §3.5 그대로(몸 중심 + 0.33), 모자 바닥은 소켓 −0.075(둥근 몸 꼭대기에 얹힘). 망토(acc_cape)는 주머니(D3)를 가리지 않게 양옆 두 장. 목도리는 얼굴판 아래(몸 바닥 띠).
- **N-A15 조명 권고(P2-B·P2-D에게)** — 같은 팔레트도 환경광에 따라 크게 달라졌다(실측): `AMBIENT_SOURCE_SKY` 0.6 + 등 뒤 햇빛 → 크림 얼굴판이 회청색, 노란 모자가 올리브색. 미리보기 설정 `ambient = 색(흰색 → sky_bottom 35 %) 0.62` + 햇빛 0.9(크림색, 앞 위에서, 그림자 끔) + `TONE_MAPPER_LINEAR`에서 목표 색이 나왔다(GAME_DESIGN §9.3 "색은 Compatibility에서 맞춘다"). 정점 색 재질은 `vertex_color_is_srgb = true`.
- **N-A16 계약 밖 보조 공개 메서드** — `configure()`·`get_current_state()`·`get_locomotion()`·`get_playback_speed()`·`is_playing_one_shot()`·`get_cosmetic_node()`·`get_body_color()`·`set_expression()`·`pose_at()`·`logger`·`last_warning`. 소비 코드는 쓰지 않는다 — `test_rig_factory.gd::test_consumer_code_does_not_name_rig_implementations`가 `presentation/**`(characters·procedural 밖)에 구현 클래스 이름이 나오면 실패시킨다(P2-B 병합 뒤에도 지킴).
- **N-A17 블롭 그림자 노드(품질 프리셋 연결 질문)** — PERFORMANCE_PLAN §5.4 SH-4: low = 블롭 그림자, medium·high = 끔(실제 그림자). 리그마다 `BlobShadow`(MeshInstance3D, 그림자 드리우지 않음) 노드가 있다 — 품질 적용(P2-C PB-T06)·조립(P2-D)이 이 이름으로 켜고 끄면 된다. 계약에 메서드를 더할지는 Queen 판단.
- **N-A18 화면 밖 애니메이션 정지(OFF-2)** — 리그 트윈은 모두 리그 노드에 묶여 있어(`create_tween`) `VisibleOnScreenEnabler3D`가 노드 처리를 끄면 같이 멈춘다(조립 P2-D).
- **N-A19 CompositionRoot 메모(P2-D에게)** — `asset_keys.json`이 이제 있다: P1-E N-E05의 제안("P2에서 파일이 생기면 '없음 = boot_errors'로")을 적용할 때. 지금 파일은 `AssetKeyTable.from_dict`로 읽히는 것을 테스트가 확인한다.

## Mock(대역) 사용

- `FakeAssetLoader`(tests/support, P1-D) — `test_rig_factory.gd`의 키 해석(AssetLoaderPort) 2케이스.
- `MemoryLogSink`(tests/support, P1-C) + 실물 `BokoLog` — 경고 기록 확인 2케이스.
- `SwapRig`·`RigConsumer` — `test_rig_factory.gd` 안 class_name 없는 내부 클래스(리그 교체 시험용 다른 구현·소비 코드 흉내). tests/support의 `fake_rig.gd`는 P2-B 몫이라 만들지 않았다.
- 그 밖(PB-T01·생성기·리그·효과음 키)은 모두 실물 + 실제 `asset_keys.json`·`budgets.json`.

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 수정 전) | run_id `20261129T215507Z-c2c48e9-oycu` · `CI_VERDICT RESULT: PASS failed_checks=0` · 424 testcase |
| `--import` + `check_scripts.gd`(코드 1차 뒤, 격리 HOME) | `CHECK files=236 errors=0` |
| 창 모드 미리보기 1차 | 26장 — 문제 발견: 상자 몸이 TV 로봇처럼 보임, 팔이 몸에 붙어 안 보임, 하늘 환경광에 색이 회청·올리브로 틀어짐, 깎지 않은 상자 면 감김 방향 반대(집 창·문이 안 보임), 섬 윗면 바큇살 무늬 → 모두 고침(N-A14·N-A15, `add_box` 면 방향, 들로네 윗면) |
| `run_tests.sh --add tests/unit/presentation/{procedural,characters}`(1차) | 31 중 실패: push_warning이 런타임 오류로 집계(N-A07), 팩토리 해제 뒤 꾸미기 해석 Callable 무효(해석 람다를 넘기도록 고침), 압축 법선 근사 비교 → 고친 뒤 **31/31 통과, orphans 0** |
| 같은 폴더 + `tests/unit/tools`(효과음·대장 뒤) | **104/104 통과**, orphans 0 |
| 중간 커밋 | `087c68f`(생성기·리그·키·PB-T01) · `57d69b5`(효과음·대장·메모) |
| `tools/ci/run_ci.sh`(`57d69b5`) | run_id `20261129T224242Z-57d69b5-2w0c` · **`CI_VERDICT RESULT: PASS failed_checks=0`** · testcase **457**(V6 xml=static=457, 기준선 424 + 33) · L1 `LAYER_CHECK RESULT: PASS violations=0 files=257` · V3 `CHECK files=242 errors=0` · orphans 0 · G1 warn(dirty = 미추적 `character_rig.gd.uid` 하나 — N-A13) |
| `tools/ci/run_ci.sh --phase 2`(`57d69b5`) | run_id `20261129T224426Z-57d69b5-vxbv` · FAIL failed_checks=6(예상 — 다른 작업자 몫·창 모드·dirty): R1 missing 8 = PB-T02·T03·T04·T06·T08·T09·SCN-01·SCN-02(P2-B·P2-C 몫), R3 failed 1 = PS-T11(N-A01), not_executed 3 = 창 모드 IT-LO-06·08·IT-SL-04(`--windowed` 안 줌), T1 = scene_perf·asset_check 없음(P2-C), G1 dirty. **PB-T01은 missing·failed·not_executed 어디에도 없음**(executed_passed 115에 포함) |
