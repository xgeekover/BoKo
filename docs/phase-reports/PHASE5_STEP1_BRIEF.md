# Phase 5 단계 1 작업자 브리프 (Queen, 2026-12-11)

> 단계 1 작업자가 **작업 전에 끝까지** 읽는다. 공통 규칙·검증·보고 형식 = `PHASE4_STEP2_BRIEF.md` §2·§3(메모 `PHASE5_NOTES_<글자>.md`, 커밋 신원·끝 두 줄, 개인 경로 0, R1 함정). 계획 = `PHASE5_PLAN.md`, 계약 = 단계 0 P5-S 결과(`PHASE5_NOTES_S.md` §4 · GAME_DESIGN §9.8 자산 키 38 · DATA_MODEL · UI_UX_SPEC · ARCHITECTURE · MODULE_SYSTEM — 판 올림분), 결정 = BRIEF D-092~D-096. 이 브리프와 PLAN이 어긋나면 이 브리프가 이긴다.

## 1. 순서와 큰 규칙

- **1a(먼저)**: P5-T · P5-V · P5-WA · P5-E1 · P5-C4. **1b**: P5-WB(**P5-WA 병합 뒤** — 자산 키·예산 파일을 넘겨받음) · P5-P · P5-E2 · P5-C2 · P5-C3.
- **Core 쪽(T · V · WA · WB · P · E1 · E2)**은 main에 병합된다 → 단계 1.5 P5-I0 통합 수정 → **Core 0.2.0 동결**.
- **콘텐츠(C2 · C3 · C4)는 자기 가지에서만** 일하고 **병합하지 않는다** — 병합은 동결 뒤 단계 2(W2 → W3 → W4, 병합마다 G-1). 콘텐츠 가지에서 Core 파일을 고치지 않는다(G-1 FAIL) — Core에 필요한 것은 메모에 "Core 요청"으로 적어 Queen에게(그 Core 작업자에게 넘긴다).
- **R-8**: module_id 문자열을 `core/**`·`presentation/**`에 쓰지 않는다. 엔딩·함께 풀기·숨기기·안개는 데이터 구동.
- 자산 키 이름은 GAME_DESIGN §9.8 표 그대로(바꾸면 멈추고 Queen에게 — 콘텐츠·아트가 같은 이름을 쓴다). `asset_keys.json`의 키는 **생성기와 같은 커밋**에 넣는다.
- Phase 4 교훈: 화면 시험은 **그려진 값 · 실제 목적지 · 키보드 길**을 본다(모델 사전만 보는 단언 금지) · 변이로 시험 판별력을 보인다 · 병합마다 main CI · 시험 판정 뜻을 약하게 하지 않는다.
- 검증: `tools/ci/run_ci.sh --phase 4`(headless) — 시험 실패 0 · 필수 645 통과(창 9 미실행 정상) · M1~M7·S1·V12 PASS. `--phase 5`는 참고(새 ID가 다 생기기 전엔 R1 missing이 정상). 콘텐츠 가지는 자기 모듈이 들어 있으므로 C5·S1·CT가 그 모듈도 본다 — 실패가 자기 모듈 몫이면 고친다.

## 2. 작업자별 범위 · 소유

### 2.1 P5-T 시험 준비 · 판정 도구 · 콘텐츠 도구 (1a — 계획 ID: MT-163 · MT-164 · MT-170 · MT-171)
- 견본 `tests/fixtures/modules/p4_w2/robo_factory`의 module_id를 **`sample_w2`**로(D-096) + "실제 모듈이 `res://modules`에 같은 id로 있으면 견본 루트를 뺀다" 규칙을 견본 루트를 싣는 모든 곳에 · 고정 목록 단언(IT-MR-01 · MT-150 · SCN-05 · UX-A10 등)은 열거로 → **가짜 W2~W4**(같은 id·해금 사슬·스테이지 수의 빈 모듈)를 임시 루트로 넣어 리허설해 깨지는 시험을 미리 고친다(콘텐츠 병합 순간 tests를 고칠 일이 없게 — G-1).
- `tools/ci/check_core_untouched.sh`(G-1 · G-1′ `--modify` · 표식 줄 `mode=` — MODULE_SYSTEM §10) · 리허설 도구(G-3 — `PLUG_REHEARSAL`) · `tests/fixtures/modules/rehearsal/sky_garden`(예제 사본 — `*.import`만 추가 허용) · 판정기·파이프라인에 G-1·G-3 단계(`--phase 5`에서) · `run_windowed_gate.sh`의 `--phase 4` 고정 풀기.
- 콘텐츠 도구 일반화(`tools/development/content/**` — W1 전용을 월드 인수로: 스케치 → 스테이지 JSON · 기준선 대조 · 아이콘 생성 · 경계 있는 par·개념 필수성 탐색) — **콘텐츠 작업자가 첫날 기댄다, 가장 먼저**.
- 소유: `tests/support/**` · `tests/fixtures/modules/**`(K 견본 제외) · `tests/module/{content_rules.json,test_content_rules.gd}`(구조만 — W2~W4 행은 단계 2·3) · 리허설로 드러난 시험 파일(목록을 메모에 먼저) · `tools/ci/{check_core_untouched.sh,plug_rehearsal*,ci_pipeline.py,judge_ci.py}` · `tools/development/content/**` · `tools/development/run_windowed_gate.sh` · `tests/fixtures/ci_selftest/**` · `tests/unit/tools/**`(K·M 파일 제외).

### 2.2 P5-V 검증기 · 스키마 (1a — 계획 ID: MT-165)
- 새 선택 필드 검증(`hidden_when` 참조 · `completion.finale` · `solve_together`(npc_id 참조) · `fog_radius`) · `validate_set` 4모듈(해금 사슬 — `REF_UNLOCK_TARGET_MISSING`) · **`--export-schema`**(JSON Schema draft 2020-12, 결정적 출력, 저장소 사본 `docs/module-system/schema/**` = 재생성) + MT-165.
- 소유: `core/application/module/**` · `core/domain/module/**`(보안 스캐너 파일 제외) · `core/domain/stage/**`(StarRater 제외) · `tools/module_validator/**` · `docs/module-system/schema/**`(새) · `localization/{ko,en}/module.json` · `tests/module/test_*`(V 몫 새 파일) · MODULE_SYSTEM 해당 줄.

### 2.3 P5-WA 아트 ① 공장 + 등록 (1a)
- GAME_DESIGN §9.8 공장 키(9) 생성기 + `ProceduralAssetLibrary` 등록·`SIZED` + 자산 키 + 예산 행 + 생성기 시험(삼각형 수·결정성) + 미리보기 캡처. 범용 키 월드 팔레트 재사용.
- 소유: `presentation/procedural/lowpoly_factory.gd`(새) · `presentation/procedural/procedural_asset_library.gd` · `core/data/assets/asset_keys.json` · `tests/performance/budgets.json` · `tools/development/asset_check.gd` · `tests/unit/presentation/procedural/**`(새 파일). **병합 뒤 asset_keys·budgets·library 소유는 P5-WB로**.

### 2.4 P5-E1 월드 완료 흐름 · 엔딩 (1a)
- 계약대로: GameManager T6c `replay_world_complete` · GM-8 대기 값 · 보상 화면 뒤 `completion.cutscene`(trigger `world_complete`) · 끝 화면 `ending`(마지막 월드 — `completion.finale`) · 월드맵 🎬 고르기 칸(처음 이야기 · 마지막 이야기) · `hidden_when` 허브 소비 · RewardCalculator 규칙 5에서 `RewardGrant.world_completed` 채우기(D-096 Q-S2) · Core 문장(`ending.json` 새 · reward · explore).
- 소유: `core/application/game/**` · `core/domain/progression/reward_calculator.gd` · `presentation/menus/{reward,world_map,ending}/**`(ending 새) · `presentation/explore/world_hub_controller.gd` · `presentation/hook_host/**` · `presentation/app/{scene_manager.gd,composition/**}` · `presentation/ui/ui_manager.gd` · `localization/{ko,en}/{reward,explore,ending}.json` · 해당 시험.

### 2.5 P5-C4 별항구 콘텐츠 (1a 첫날 — 가장 큼, 가지에서만)
- 첫날 엔진 재대조(P5-T 콘텐츠 도구 — 아직 없으면 W1 도구를 가지 안 사본으로) → 완전 명세(보드·높이·엔티티·목표·팔레트·par·`max_blocks`·힌트 3·실패 예시 해답·`execution_limits`·카메라) · **미점검 8 스테이지 확정**(s06 연료 · s09~s12) · **재설계**(s08 → `reach` · s11 장치 감지 없이 · s12 10×10 이하 또는 `top_down` — Q-P5-10) · REQ-WORLD-015 (c) 연료 계산을 변수·계산이 꼭 필요한 문제로(못 하면 근거를 메모에 — 보고서 "대체 사유") · world.json(NPC·미션·학습 목표·업적·모자·보상·해금·`completion.finale: true`·`completion.cutscene`) · 허브 씬 마커 + `props`(키 이름은 §9.8) · ko·en 문장 · 2D 그림 · **엔딩 컷신 훅**(`modules/space_adventure/scripts/` — S-4 허용 문법, Queen 승인) · `solve_together`(s12) · `minimum_core_version` 0.2.0.
- 소유(가지): `modules/space_adventure/**` · `docs/game-design/worlds/space_adventure.md`(짝 문서) · 시뮬레이터 공유 파일 `docs/game-design/worlds/sim/**`(**C4 한 명** — 규칙을 바꾸면 Queen 결정, 정본 = CODING_ENGINE §8).

### 2.6 1b 작업자 (지시문에서 기준 커밋과 함께)
- **P5-WB 아트 ②**(숲 8 · 우주 9 · NPC 액세서리 6 · 월드 모자 3 · 효과 3 — §9.8) — 소유: `presentation/procedural/{lowpoly_forest,lowpoly_space}.gd`(새) · `npc_parts.gd` · `lowpoly_cosmetics.gd` · `procedural_fx.gd` · `presentation/characters/procedural_npc_rig.gd` · **`presentation/explore/hub_props.gd`**(CR-WA1 — `COLLISION_MODE`에 `factory_conveyor` trimesh + WB 몫 cylinder·trimesh 키를 한 번에) + (WA 병합 e70ed6c 뒤) `asset_keys.json` · `budgets.json` · `procedural_asset_library.gd` · `asset_check.gd`.
- **P5-P 퍼즐 표현**(`fog_radius` 그리기 — D-096 Q-S4: 안개 안의 엔티티·깃발 숨김) — 소유: `presentation/puzzle/**` · `presentation/procedural/{lowpoly_puzzle,lowpoly_terrain,lowpoly_palette}.gd` · `presentation/hud/overlay_marks.gd`(안개 안 칸 표시 숨김). 안개는 `BoardPresenter.build`가 받는 스테이지 원본의 `presentation.fog_radius`로 켠다(편집기 화면 배선 불필요 — 필요하면 E2에게 요청).
- **P5-E2 힌트 2·3단계 · 함께 풀기** — 소유: `presentation/editor/**` · `presentation/hud/{board_overlay,hint_card,failure_panel}.gd`(함께 풀기 제안·힌트 머리 = BoardOverlay) · `localization/{ko,en}/{puzzle,editor}.json`.
- **P5-C2 로보 공장섬 · P5-C3 신비의 숲섬**(가지에서만) — C4와 같은 꼴, 재설계: W2 s09 par 간격 · W3 s05·s07 `block_limits` · 여러 몸 NPC = 항목 나눔(Q-P5-8) · 아이템 이름 = Core 이름 + 목표 칩 `label_key`(Q-P5-9) · W3 `fog_radius`. 소유: `modules/<id>/**` · `docs/game-design/worlds/<id>.md` · 시뮬레이터 새 파일(`sim/` 안 월드 전용 — 공유 파일은 C4에게 요청).
