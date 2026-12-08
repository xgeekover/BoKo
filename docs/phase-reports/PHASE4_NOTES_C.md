# Phase 4 메모 — P4-C W1 Adventure Island 콘텐츠 (단계 2b) (작업자 메모, 정본 아님)

> 지시: Queen → P4-C(2026-12-08, `PHASE4_STEP2_BRIEF.md` §1·§2·§3·§4.1). 읽은 것: STEP2 BRIEF 전부 · `PHASE4_PLAN.md`(부록 A·B-2·C) ·
> `docs/_shared/BRIEF.md` D-071~D-075 · `PHASE4_SURVEY_STRUCTURE.md` B절 · `PHASE4_SURVEY_W1_EXTRACT.md` · 정본 `docs/game-design/worlds/adventure_island.md` ·
> DATA_MODEL §3·§7~§9 · MODULE_SYSTEM §2·§3 · UI_UX_SPEC UX-R13 · TEST_PLAN §3.15(CT-T).
> 기준 커밋 `f19263e`(`git merge-base --is-ancestor f19263e HEAD` 참). 계획 ID 8개 = CT-T01~T08.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `f19263e`, 작업 트리 깨끗 |
| 1. 첫날 — 기준 해답 30개 제품 엔진 재대조 | 완료 — **30/30 일치** | §2. 어긋남 0 → Queen에게 올릴 불일치 없음 |
| 2. 모듈 데이터(manifest · world.json · 스테이지 12 · s12 goal 타일) | 완료 | §3. 정본과 다르게 한 곳 N-C01~N-C04(§7) |
| 3. 문장 ko·en(147키씩) | 완료 | §4 — 글자 수·UX-R13 점검 PASS |
| 4. 허브 자리 씬 · 2D 그림 4 | 완료 | 마커만(모양은 단계 3 P4-H) · 그림 = 자체 생성 도구 |
| 5. 견본 W2 `p4_w2/robo_factory` | 완료 | 해금 = s10, 스테이지 2(제품 엔진으로 기준 해답 성공) |
| 6. CT-T01~T08 + `content_rules.json` | 완료 — 8/8 PASS, 변이 10건 모두 잡음 | §5·§6(CT-T07·T08 P4 변형) |
| 7. 월드 파일 v0.4 · GAME_DESIGN 한 줄 | 완료 | 생성기 원본을 고쳐 다시 만듦(N-C04), R1·R2 종료 0 |
| 8. CI `--phase 4` 전후 비교 | 완료 | §10 — 기존 시험 깨짐 0, 기대한 fail만(M1~M7·S1·R1·R3 창 모드) |

## 2. 첫날 — 기준 해답 30개 제품 HeadlessRunner 재대조 (2026-12-08)

- **입력**: 정본 `adventure_island.md` §4의 스테이지 JSON 초안 12개(`<details>` 블록)를 **그대로** 꺼냄(고치기 전 — s12 goal 타일 전). 기준선 = Phase 0 Python 시뮬레이터 `docs/game-design/worlds/sim/out/verify.json` `rows` 30개.
- **경로(제품 코드 그대로)**: `ExecutionLimits.merge(core_defaults, stage.execution_limits)` → `HeadlessRunner.run(stage, program, limits)`(ProgramValidator·ExecutionController·BoardSimulation·InstantPresenter·VirtualClock) → `StageEvaluator.evaluate(stage, report, null)`. 레지스트리 = `core/data/blocks/blocks.json`·`core/data/mechanics/mechanics.json`. 대역·Mock 없음. 별은 대조하지 않음(StarRater = P4-A — blocks·commands가 같으므로 별 공식 입력도 같다).
- **도구(새, 소유 `tools/development/content/`)**: `run_reference_solutions.gd`(SceneTree 자립 실행 — 해답마다 `REFSOL <json>` + `REFSOL_SUMMARY`) · `compare_baseline.py`(기준선과 대조한 마크다운 표 + `BASELINE_COMPARE` 줄, 다르면 종료 1).
- **명령과 결과**:
  - `godot --headless --path . --import` → 0
  - `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --stages <정본에서 꺼낸 폴더> --out build/scratch/C/refsol_md.json` → `REFSOL_SUMMARY stages=12 solutions=30 errors=0`, 종료 0
  - `python3 -I tools/development/content/compare_baseline.py build/scratch/C/refsol_md.json` → `BASELINE_COMPARE rows=30 match=30 mismatch=0 missing=0`, 종료 0
- **판정**: 성공 여부 · 실패 코드 · blocks_used · commands_executed **30개 모두 일치**. 참고 칸(끝 칸 · 경고 수)도 30개 모두 같음. 엔진 경고 = s06 `fail_walk_into_hill`·s11 `fail_walk_hill`의 `blocked` 1개씩(기준선 `warnings 1`과 같음). → 엔진 결함·콘텐츠 결함 가름이 필요한 행 없음.

| 스테이지 | 해답 | 기준선 (성공·실패 코드·블록·명령) | 제품 엔진 (성공·실패 코드·블록·명령) | 경고(엔진) | 일치 | 참고: 끝 칸·경고 수 |
|---|---|---|---|---|---|---|
| s01 | `par` | 성공 · — · 2 · 2 | 성공 · — · 2 · 2 | 0 | ✅ | 같음 [1, 0]/[1, 0] · 0/0 |
| s01 | `extra_block` | 성공 · — · 3 · 2 | 성공 · — · 3 · 2 | 0 | ✅ | 같음 [1, 0]/[1, 0] · 0/0 |
| s01 | `fail_short` | 실패 · goals_not_met · 1 · 1 | 실패 · goals_not_met · 1 · 1 | 0 | ✅ | 같음 [1, 1]/[1, 1] · 0/0 |
| s02 | `par` | 성공 · — · 5 · 5 | 성공 · — · 5 · 5 | 0 | ✅ | 같음 [2, 0]/[2, 0] · 0/0 |
| s02 | `fail_wrong_turn` | 실패 · fell_void · 4 · 4 | 실패 · fell_void · 4 · 4 | 0 | ✅ | 같음 [0, 0]/[0, 0] · 0/0 |
| s03 | `par` | 성공 · — · 6 · 6 | 성공 · — · 6 · 6 | 0 | ✅ | 같음 [1, 0]/[1, 0] · 0/0 |
| s03 | `fail_forgot_pickup` | 실패 · goals_not_met · 5 · 5 | 실패 · goals_not_met · 5 · 5 | 0 | ✅ | 같음 [1, 0]/[1, 0] · 0/0 |
| s04 | `par` | 성공 · — · 3 · 10 | 성공 · — · 3 · 10 | 0 | ✅ | 같음 [5, 0]/[5, 0] · 0/0 |
| s04 | `one_by_one` | 성공 · — · 10 · 10 | 성공 · — · 10 · 10 | 0 | ✅ | 같음 [5, 0]/[5, 0] · 0/0 |
| s04 | `fail_too_far` | 실패 · fell_void · 1 · 5 | 실패 · fell_void · 1 · 5 | 0 | ✅ | 같음 [0, 0]/[0, 0] · 0/0 |
| s05 | `par` | 성공 · — · 7 · 12 | 성공 · — · 7 · 12 | 0 | ✅ | 같음 [5, 2]/[5, 2] · 0/0 |
| s05 | `turn_around` | 성공 · — · 9 · 14 | 성공 · — · 9 · 14 | 0 | ✅ | 같음 [5, 2]/[5, 2] · 0/0 |
| s06 | `par` | 성공 · — · 7 · 7 | 성공 · — · 7 · 7 | 0 | ✅ | 같음 [6, 1]/[6, 1] · 0/0 |
| s06 | `fail_walk_into_hill` | 실패 · goals_not_met · 1 · 2 | 실패 · goals_not_met · 1 · 2 | blocked | ✅ | 같음 [1, 1]/[1, 1] · 1/1 |
| s07 | `par` | 성공 · — · 7 · 11 | 성공 · — · 7 · 11 | 0 | ✅ | 같음 [6, 1]/[6, 1] · 0/0 |
| s07 | `fail_no_switch` | 실패 · fell_void · 1 · 3 | 실패 · fell_void · 1 · 3 | 0 | ✅ | 같음 [2, 1]/[2, 1] · 0/0 |
| s07 | `turn_around` | 성공 · — · 9 · 13 | 성공 · — · 9 · 13 | 0 | ✅ | 같음 [6, 1]/[6, 1] · 0/0 |
| s08 | `par` | 성공 · — · 7 · 14 | 성공 · — · 7 · 14 | 0 | ✅ | 같음 [6, 0]/[6, 0] · 0/0 |
| s08 | `fail_pond` | 실패 · fell_water · 1 · 4 | 실패 · fell_water · 1 · 4 | 0 | ✅ | 같음 [0, 2]/[0, 2] · 0/0 |
| s08 | `long_way` | 성공 · — · 7 · 14 | 성공 · — · 7 · 14 | 0 | ✅ | 같음 [6, 0]/[6, 0] · 0/0 |
| s09 | `par` | 성공 · — · 6 · 8 | 성공 · — · 6 · 8 | 0 | ✅ | 같음 [2, 1]/[2, 1] · 0/0 |
| s09 | `fail_empty_hands` | 실패 · goals_not_met · 5 · 7 | 실패 · goals_not_met · 5 · 7 | 0 | ✅ | 같음 [2, 1]/[2, 1] · 0/0 |
| s10 | `par` | 성공 · — · 4 · 8 | 성공 · — · 4 · 8 | 0 | ✅ | 같음 [6, 1]/[6, 1] · 0/0 |
| s10 | `fail_rush` | 실패 · fell_void · 1 · 2 | 실패 · fell_void · 1 · 2 | 0 | ✅ | 같음 [1, 1]/[1, 1] · 0/0 |
| s10 | `fail_second_cloud` | 실패 · fell_void · 2 · 6 | 실패 · fell_void · 2 · 6 | 0 | ✅ | 같음 [4, 1]/[4, 1] · 0/0 |
| s11 | `par` | 성공 · — · 12 · 14 | 성공 · — · 12 · 14 | 0 | ✅ | 같음 [4, 1]/[4, 1] · 0/0 |
| s11 | `fail_no_switch` | 실패 · fell_void · 11 · 11 | 실패 · fell_void · 11 · 11 | 0 | ✅ | 같음 [4, 3]/[4, 3] · 0/0 |
| s11 | `fail_walk_hill` | 실패 · goals_not_met · 4 · 5 | 실패 · goals_not_met · 4 · 5 | blocked | ✅ | 같음 [0, 3]/[0, 3] · 1/1 |
| s12 | `par` | 성공 · — · 13 · 23 | 성공 · — · 13 · 23 | 0 | ✅ | 같음 [5, 0]/[5, 0] · 0/0 |
| s12 | `turn_around` | 성공 · — · 15 · 25 | 성공 · — · 15 · 25 | 0 | ✅ | 같음 [5, 0]/[5, 0] · 0/0 |

## 3. 만든 것

| 경로(소유) | 내용 |
|---|---|
| `modules/adventure_island/manifest.json` | DATA_MODEL §9 — `module_version 1.0.0` · `minimum_core_version 0.1.0` · `entry_scene scenes/hub.tscn` · `stage_list` 12 · `learning_categories [sequencing, problem_solving]`(N-C02) · `trust_level builtin` · `scripts` 없음(N-C01) |
| `modules/adventure_island/world.json` | 정본 §2.3 그대로 + `theme.music`·`ambience` = null(Q-P4-11) · `hub.props: []`(Q-P4-3 — P4-W 제안 → 단계 3 P4-H) · `hub.intro_cutscene` = null(N-C01). 꾸미기 `cos_hat_leaf`·업적 `ach_world_complete`·`rewards.world_complete` 정본 그대로 |
| `modules/adventure_island/stages/s01~s12.json` | 정본 §4 `<details>` JSON을 **글자 그대로** 꺼냄 + s12 `board.tiles[0]` `......` → `.....G`(도착 칸 [5,0] = goal 타일, 깃발이 그려지게 — 30개 해답 결과 불변, §2 표를 다시 돌림) |
| `modules/adventure_island/locales/{ko,en}.json` | 147키씩(스테이지 72 + 새 블록 카드 7 · 튜토리얼 8 · 미션 21 · NPC 11 · 학습 목표 16 · 컷신 6 · 월드 3 · 업적 2 · 꾸미기 1) — §4 |
| `modules/adventure_island/scenes/hub.tscn` | 스크립트 없는 Node3D `Hub` + Marker3D만: PlayerSpawn (0,0) · NpcLumi (−6,−12) · NpcBau (−14,−4) · NpcSol (10,6) · MissionBoard (4,−2) · WindRoadGate (0,−20) · 상태 소품 FlagWaving · LumiMapOnTower · BridgeFixed · WindRoadRibbon · BokoStatue · `RecoveryPoints`(Node3D + Marker3D 5) · `FallLimit` (y −4). 위치 = 정본 §3 표(x, z m), 높이 0 — 모양·지형 높이는 단계 3 P4-H |
| `modules/adventure_island/assets/ui/*.png` + `.import` | 썸네일 512×288 · 월드 아이콘 256×256 · 업적 128×128 · 잎사귀 모자 128×128 — 자체 제작(아래 도구, 글자 없음), 가져오기 무손실(TX-2·TX-3) |
| `tests/fixtures/modules/p4_w2/robo_factory/` | 견본 W2(P4 변형 — 원형 P5): world.json 해금 = `stage_completed adventure_island.s10`(GAME_DESIGN §7.1) · 스테이지 2(`worlds/robo_factory.md` s01·s02 스케치 — 의도 해답 = 기준 해답, 제품 엔진으로 성공 3/8 · 5/12 확인) · 로캘 ko·en 22키 · 허브(PlayerSpawn · NpcOtto · RecoveryPoints · FallLimit) · 썸네일(견본 1×1 복사) |
| `tests/module/test_content_rules.gd` + `content_rules.json` | CT-T01~T08(§5) |
| `tools/development/content/` | `run_reference_solutions.gd` · `compare_baseline.py`(§2) · `make_w1_icons.gd`(2D 그림 — 단순 도형, 결정적) · `check_module_texts.py`(모듈 문장 점검 — 키 집합·참조·글자 수·UX-R13) |
| `docs/game-design/worlds/sim/{w1_stages.py,w1_head.md,w1_tail.md}` → 다시 생성 `adventure_island.md` v0.4 · `sim/out/w1_stages.md` | 월드 파일은 생성기 결과물이라 원본을 고치고 `verify.py`(ALL OK, 237 검사 실패 0 — `out/verify.json` 바뀜 없음) → `gen_w1.py` → `gen_w1_tables.py` → `build_w1_doc.py`로 다시 만듦. 고치기 전 왕복 재생성 = 바이트 같음 확인 |
| `docs/game-design/GAME_DESIGN.md` §5.1 원칙 2 끝 한 줄 | CT-T04 W1 `intro_stages` 근거(판 올림 없음 — "W1 관련 줄만") |

## 4. 문장 (ko·en)

- **원천**: 정본에 ko 초안이 있는 것은 그대로(스테이지 제목 · 성공 말풍선 · 힌트 · 새 블록 카드 · 튜토리얼 · 미션 제목·대사 · 컷신 · 학습 목표 제목). en은 스테이지·미션 제목 17개만 정본에 있고 나머지는 새로.
- **새로 쓴 ko**(정본에 없던 것): 월드 설명·태그라인 · 학습 목표 설명 8 · NPC 잡담 6 · 보드 NPC 대사 2(s09 솔 · s11 루미 — 빈손으로 말 걸 때 나오는 말 = 무엇을 가져와야 하는지 알려 줌, mechanics `npc` 규칙 2) · 업적 이름·설명 · 꾸미기 이름(GAME_DESIGN §7.5 "잎사귀 모자 / Leaf Cap") · 스테이지 `briefing` 12(정본 "미션 이야기"의 따옴표 대사에서, s08만 지문을 대사로).
- **톤**: 대사·힌트·피드백 = 다정한 반말(P3 `core.ui.*`·`core.fail.*`와 같게 — D-035), 설명(학습 목표 desc) = 해요체(P3 `core.block.*.desc`와 같게). 이름 = OD-08 승인본(D-073 — 루미·바우·솔 할머니·탱글이·블록바람·바람길). 바우 말버릇 "튼튼!" = en "Sturdy!".
- **점검**: `python3 -I tools/development/content/check_module_texts.py modules/adventure_island` → `MODULE_TEXTS RESULT: PASS keys=147 violations=0`(견본 W2도 22키 PASS). 범주·상한 = UI_UX_SPEC §1.3 표를 모듈 키 접두로 옮긴 것(도구 머리의 RULES — 정식 표 `text_limits.json`에는 아직 모듈 범주가 없다, §8 변경 요청 2). 판별력: 3문장 대사·30자 넘는 문장·50자 브리핑을 넣으면 FAIL 3건으로 잡음(되돌림).
- 사람 확인 대기: 문장 톤·en 자연스러움(원어민 아님) — PLAN "사람 몫" 대사 약 280개 톤.

## 5. CT-T01~T08 (`tests/module/test_content_rules.gd`)

| ID | 함수 | 표(`content_rules.json` W1 행) | 판정 | 공허 통과 막기 |
|---|---|---|---|---|
| CT-T01 | `test_board_size_per_world` | `board_min [3,3]` · `board_max [8,8]` | 스테이지마다 `board.size` | 본 스테이지 > 0 |
| CT-T02 | `test_height_range_per_world` | `height_min 0` · `height_max 2` | 칸마다 `heights`(없으면 0) | 본 칸 > 0 |
| CT-T03 | `test_stage_count_per_world` | `stage_count 12` | `stage_list` 길이 = 표, 합 = 표 합(C7 S1 수) | 표 합 > 0 |
| CT-T04 | `test_intro_stage_has_block_slack` | `intro_stages` s01~s11 | `max_blocks`가 있으면 ≥ par + 2, 목록 스테이지는 stage_list 안 | 목록 비면 실패 · 본 수 > 0 |
| CT-T05 | `test_new_blocks_per_stage` | `two_new_blocks_reason`(s02) | map.order 순으로 앞 팔레트에 없던 블록 ≤ 1, 2개면 사유, 사유가 있는데 2개가 아니면 실패 | 새로 나온 블록 > 0 |
| CT-T06 | `test_first_stages_end_on_goals_met` | `goals_met_stages` s01·s02 | `goals.evaluate = on_goals_met` | 본 수 > 0 |
| CT-T07 | `test_next_world_unlock_matches_table` | `unlock_rule`(W1 자기 = 처음부터) · `next_world {robo_factory, s10}` | world.json `unlock` = 표, 스테이지 조건이 `kind: challenge`를 가리키지 않음(스테이지 파일을 열어 봄) | 대조 수 > 0 · 스테이지 조건 > 0 · 다음 월드를 못 찾으면 실패 |
| CT-T08 | `test_content_rules_table_covers_modules` | `release_worlds [adventure_island]` | 표 module_id ⊆ `res://modules` 열거 · 출시 월드 ⊆ 표 ∩ 열거 · 표에 없는 모듈 = 경고 줄 | 표·release 비면 실패 |

- **CT-T04 목록 근거**(E-5): 월드 파일 §4.0 표 "종류"·"개념 · 새 블록" 열 — 튜토리얼 s01·s02 + 새 블록·새 개념 도입 s03(interact)·s04(steps)·s05(move_backward)·s06(jump)·s08(경로 찾기)·s10(wait) + 연습 s07·s09(interact 2·3번째)·s11(선택 종합) = 도입·연습, 도전 s12(L5) 제외. 근거 한 줄 = GAME_DESIGN §5.1 원칙 2 끝. W1은 s12에만 `max_blocks`가 있어(15 = par 13 + 2) 도입·연습 11개는 모두 "`max_blocks` 없음 = 통과" 쪽이다 — 판별력은 아래 변이로 보였다.
- **CT-T07 표 꼴**(E-5 "W1 행만"): 다음 월드 해금을 W1 행의 `next_world`(`world_id`·`unlock_rule`)에 둠 — W2 행을 만들지 않고 GAME_DESIGN §7.1의 "W1 s10이 W2를 연다"를 W1 쪽 값으로 적음. 다음 월드 폴더는 `res://modules`가 먼저, 없으면 견본 루트(`P4_VARIANT_ROOTS`) — P5에 실제 robo_factory가 들어오면 같은 시험이 저절로 원형.
- **변이(판별력)** — `build/scratch/C/py/mutate_ct.py`(작업 사본), 한 군데씩 고장 → `tests/module`만 GdUnit → 되돌림. 10건 모두 **기대한 시험 하나만** 실패: s04 9×5(T01) · s06 높이 3(T02) · 표 stage_count 11(T03) · s05 `max_blocks 8` < par 7 + 2(T04) · 표 s02 사유 키 틀림(T05) · s03 팔레트에 jump 추가 = 새 블록 2개 사유 없음(T05) · s02 `on_program_end`(T06) · 견본 W2 해금 s11(T07) · 표 해금 s12 = 도전 참조(T07) · 표 release에 robo_factory(T08). `MUTATIONS ALL_OK`.

## 6. 변형 실행 (PLAN 부록 B-2 — 함수 머리 주석 `P4 변형 — 원형은 P5`)

| ID | 원형 입력 | P4 변형 입력 |
|---|---|---|
| CT-T07 | 실제 W2~W4 world.json | 견본 `tests/fixtures/modules/p4_w2/robo_factory`(해금 = GAME_DESIGN §7.1 그대로 — 공허 통과 아님: 스테이지 조건 1개를 실제 W1 s10 파일로 확인) |
| CT-T08 | 출시 4개 월드 모두 표에 | 표 `release_worlds` = W1 하나(P5가 4개로) |

## 7. 정본과 다르게 한 곳 (N-C)

| # | 무엇 | 왜 | 되돌릴 때 |
|---|---|---|---|
| N-C01 | world.json `hub.intro_cutscene` = **null**(정본 `"opening"`), manifest `scripts` **없음**(정본 `[{opening, cutscene, scripts/opening_cutscene.gd}]`) | 컷신 스크립트 `modules/adventure_island/scripts/**`는 단계 3 P4-H 소유(PLAN 공유 파일 표). 선언만 하고 파일이 없으면 S-7·F2(스크립트 로드)·layer_check 선언 대조가 깨질 수 있고, 선언 없이 참조만 두면 지금 검증기가 `REF_UNKNOWN_SCRIPT_ID` 오류 → 모듈 격리. 임시 스크립트를 만들지 않는다(원문 §16) | 단계 3: P4-H가 스크립트를 쓰는 커밋에서 world.json(단계 3 = H 소유)을 `"opening"`으로, manifest `scripts` 한 줄은 C에게 요청(§8 변경 요청 1). 정본 문서(월드 파일 §2.3·§2.4)는 목표 상태 그대로 둠. 오프닝 자막 키 `cutscene.opening.1~6`은 로캘에 이미 있음(훅 실패 시 Core 그림 카드 대체 — Q-P4-9) |
| N-C02 | manifest `learning_categories` = `[sequencing, problem_solving]`(MODULE_SYSTEM §2.2 표 "주 학습" 열 = `sequencing`) | s12 `learning.concepts`에 `problem_solving`(L5 — 정본 §4.12), 학습 목표 `obj_challenge` 분류도 `problem_solving`. 빼면 `WORLD_CATEGORY_NOT_COVERED`(경고 — "스테이지 concepts가 manifest 분류 밖") | §2.2 표 W4 행처럼 "(+ `problem_solving`, D-019)"를 W1 행에도 적을지 — §8 변경 요청 3 |
| N-C03 | 모듈 문장이 정본 표의 ko 초안과 다른 곳 4종 | ① m03 완료 대사 3문장 → 2문장("다리 완성, 튼튼! 전망대 섬까지 걸어가 봐." — UX-R13, 월드 파일 v0.4에도 반영) ② 힌트 3단계의 "(흐린 블록 n개)"는 보여 주는 것의 설명(표의 "함께 보여 주는 것" 열과 같은 내용)이라 문장에서 뺌 — 빼고 남은 말이 없으면 "…이야. 그다음은?"으로 ③ `briefing`(미션 한 줄 ≤ 30자)은 정본 "미션 이야기"의 따옴표 대사(s08은 지문뿐이라 대사로 고쳐 씀) ④ 새 블록 카드·성공 말풍선의 바깥 따옴표 제거 | 월드 파일 표는 ①만 고침(나머지는 표기 차이 — v0.4 변경 이력에 적음) |
| N-C04 | 정본 문서 `adventure_island.md`를 손으로 고치지 않고 생성기 원본(`sim/w1_stages.py`·`w1_head.md`·`w1_tail.md`)을 고쳐 다시 만듦 | 이 문서는 `build_w1_doc.py` 결과물 — 손으로 고치면 다음 재생성이 덮어씀. 고치기 전 왕복 = 바이트 같음, 고친 뒤 `verify.py` ALL OK(`out/verify.json` 불변) | — |

- s12 goal 타일은 지시대로(정본 정정 — 월드 파일 v0.4 §4.12 JSON·보드 격자 `z=0 ...o.G`).

## 8. 변경 요청 (소유 밖 — 멈춘 것 없음)

1. **P4-H(단계 3) · Queen — 오프닝 컷신 연결 순서**(N-C01): H가 `scripts/opening_cutscene.gd`를 쓰는 커밋에서 world.json `hub.intro_cutscene: "opening"`(H 소유) + manifest `scripts: [{"script_id": "opening", "hook": "cutscene", "path": "scripts/opening_cutscene.gd"}]`(C 소유 — 그때 C에게 요청하거나 Queen이 그 한 줄을 H에게 넘김). 제안: manifest 한 줄도 H 커밋에 함께(파일·선언·참조가 한 커밋 — 중간 상태에서 검증 실패 없음).
2. **P4-D — `tools/development/text_limits.json`에 모듈 키 범주**(Queen D-074 E-9: UX-A07·A11이 P4부터 `res://modules/*/locales`도 "같은 표의 범주로" 본다 — 지금 표 13범주는 `core.*`만이라 모듈 키는 "범주 없음 = 실패"가 된다). 제안 = `tools/development/content/check_module_texts.py` 머리 `RULES`(UI_UX_SPEC §1.3 표를 모듈 키 꼬리로 옮김): world.name·stage/mission/ach title = 12/28 · world.description/tagline·obj title/desc·ach/cos desc = 30/64 문장규칙 · briefing 30/64 · hint 50/110 · success·new_block·tutorial·intro/outro·idle/board_line·cutscene = 말풍선 40/90 · npc/cos name = 8/18. §1.3 표에 없는 범주(학습 목표·업적·꾸미기)는 UI_UX_SPEC §1.3에 행을 더하는 일이라 Queen 확인 필요(§1.3 "범주 없는 새 키 접두는 실패 — 근거와 함께 표에 더한다").
3. **P4-M — MODULE_SYSTEM §2.2 표 W1 행 `learning_categories`**(N-C02): "`sequencing` (+ `problem_solving` — s12 L5)"로 W4 행과 같은 꼴 제안.
4. **P4-R(참고)** — s04는 새 팔레트 블록이 없지만(숫자 칩 "steps" 도입) 정본에 새 블록 카드 문장이 있어 `stage.s04.new_block` 키를 넣었다. 카드를 띄울지(새 블록 없음 = 안 띄움?)는 화면 규칙(UI_UX_SPEC §5.9 · Q-P4-17) 몫.
5. **(관찰)** 블록 이름 ko `interact` = "상호작용"인데 W1 정본 문장은 "'손'"으로 부른다(새 블록 카드 · 힌트 — "보석 위에서 '손(상호작용)' 블록!"). en 블록 이름은 "Use hand"라 en 문장은 자연스럽다. ko 블록 이름을 바꿀지는 `localization/*/blocks.json` 소유(PLAN 문장 카탈로그 표 밖 = 그 단계 소유자 없음 → Queen) · 문장 톤 사람 확인 몫 — 지금은 정본 문장 그대로.

## 9. Queen 결정 요청

- 없음(첫날 대조 불일치 0). 위 §8의 1·2는 순서·범주 확인이 필요하면 Queen이 정해 주면 된다.

## 10. 기존 시험 영향 · 실행한 명령과 결과

- **`res://modules/adventure_island`가 생겨도 P1~P3 시험은 깨지지 않았다.** 대부분의 시험은 `tests/support/test_services.gd`가 `module_roots = []`로 조립하고, 실제 `res://modules`를 기본값으로 쓰는 곳(`AppConfig.new()` — `presentation/app/app.gd`)은 벤치에서만 띄운다. 그래도 아래처럼 전후 CI를 같은 조건으로 돌려 확인했다.
- **기준(모듈 없음)** `tools/ci/run_ci.sh --phase 4` → run `20261208T093523Z-68c54df-cex0`: testcase 1,064 · required failed **1 = PS-T11**(`tests/module` 폴더에 suite가 아직 없음 — P4부터 suite ≥ 1, 이 작업의 CT suite로 풀림) · V10 fail(실행 도중 내가 `tools/development/content/make_w1_icons.gd`를 만들어 C2 수와 바깥 수가 1 어긋남 — 내 탓, 코드 문제 아님) · M1~M7·S1·R1 fail(모듈 CLI 없음·남의 ID — 정상).
- **모듈 넣은 뒤** `tools/ci/run_ci.sh --phase 4` → run **`20261208T094934Z-e1d8990-bcxu`**(커밋 `e1d8990`, 깨끗한 트리): `CI_VERDICT RESULT: FAIL failed_checks=10` — fail = **M1~M7 · S1 · R1 · R3(not_executed 9 = 창 모드 ID만)** 뿐(브리프 §3 "FAIL이 정상" 목록). V1~V11 · PI(`files=25` — 모듈 텍스트 검사 대상 생김) · L1(위반 0) · T1(BRAND·I18N·SCENE_PERF·ASSET PASS) · R2 · R4(656) · R5 · G1 PASS. testcase **1,072**(+8 = CT) · required failed **0** · executed_passed 418 → **427**(+ CT-T01~T08 8 + PS-T11) · CT-T01~T08은 `missing_in_source`·`not_executed`에 없음(실행·통과) · `missing_in_source` 209 = P4 남의 ID(217 − 8). S1 = `stage_list_total 12`, `status not_applicable`(CLI 없음 — M 병합 뒤 판정).
- 그 뒤 커밋은 문서·메모뿐(`b5860de` 월드 파일·GAME_DESIGN, 이 메모) — 시험 입력이 바뀌지 않아 CI를 다시 돌리지 않았다. 대신: `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/C/planned2.json` → `total=656 r4=pass` · `python3 docs/_shared/review/r1/run_all.py` → 종료 0(`checks=192 passed=192 findings=0`, R1 ALL PASS) · `python3 docs/_shared/review/r2/run_all.py` → 종료 0 — R2가 `docs/_shared/review/r2/out/text_length.json`을 다시 썼다(월드 파일 줄 번호가 밀린 것) → **되돌림**(Queen 소유, 커밋 안 함).
- 그 밖에 돌린 것:
  - `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd`(기본 = 모듈 폴더) → `stages=12 solutions=30 errors=0`, `compare_baseline.py` → `match=30`(s12 goal 타일 뒤) · 견본 W2 `--stages res://tests/fixtures/modules/p4_w2/robo_factory/stages/` → 2/2 성공(3/8 · 5/12 = expect 그대로)
  - 제품 `ModuleValidator`(지금 구현분 — G0~G6 일부, BOOT·FULL 프로필, asset_keys 실제)로 `adventure_island`·견본 `robo_factory` 검증 → 둘 다 오류·경고 0(작업 사본 스크립트 `build/scratch/C/boot_check.gd`). G7·G9·F1~F4는 P4-M 구현 뒤 CLI가 본다
  - `godot --headless --path . --script res://tools/development/content/make_w1_icons.gd` → `W1_ICONS RESULT: PASS files=4` → `--import`로 `.import`(compress/mode=0 · 밉맵 없음)
  - `GdUnitCmdTool -a res://tests/module` → 8/8 PASS · 변이 10건 `MUTATIONS ALL_OK`(§5)
  - `python3 -I tools/development/content/check_module_texts.py modules/adventure_island` → PASS 147키

## 11. Mock · 대역

- 없음. 첫날 대조·CT 시험·검증기 확인 모두 제품 코드(HeadlessRunner·StageEvaluator·ModuleValidator)와 실제 데이터 파일. CT 시험은 JSON 파일만 읽는다(씬·스크립트 load 없음).
- 견본(실물 아님): `tests/fixtures/modules/p4_w2/robo_factory` — P4 변형 입력(원형 P5), §6.
