# Phase 4 메모 — P4-S 단계 0 (계약 고정: 시그니처 스텁 · 허브 데이터 규약 · 정본 정정) (작업자 메모, 정본 아님)

> 지시: Queen → P4-S(2026-12-08). 읽은 것: `PHASE4_PLAN.md` 전부(특히 "단계 0 — 계약 목록" 1~8 · 부록 C · 공유 파일 소유자 · 착수 조사 요점),
> `PHASE1_WAVE1_BRIEF.md` §2~§5, `docs/_shared/BRIEF.md` D-071~D-074·용어집·§8, `PHASE3_NOTES_S.md`(같은 역할의 P3 형식), 고친 정본의 해당 절.
> 기준 커밋 `42e8959`(main 끝 — `git merge-base --is-ancestor 42e8959 HEAD` 참). **단계 0만 하고 멈춘다** — 단계 1(척추)은 Queen이 diff를 본 뒤.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `42e8959`, 작업 트리 깨끗 |
| A. 시그니처 스텁(목록 1·2·3·4·5·7) | 완료 | 새 `.gd` 31개(+ `.gd.uid` 31개)·`.tscn` 10개·Core 데이터 뼈대 5개, 기존 `.gd` 9개 고침 + 시험 5개(생성자 인수만) — 아래 §3 |
| B. 허브 데이터 규약(목록 6) | 완료 | DATA_MODEL §8.2.2 `props`·고정 마커·`hub_anchor` 우선, `WorldDefinition.hub_props` 보관 |
| C. 정본 정정(목록 8) | 완료 | 6개 문서 + WF-04 제목 — 아래 §2 |
| 검증 | 완료 | 아래 §6(실제로 돌린 명령과 출력만) |

## 2. 정본 정정 (부록 C 반영표)

판 올림: ARCHITECTURE 0.9.10 → **0.9.11**, DATA_MODEL 0.7.6 → **0.7.7**, MODULE_SYSTEM 0.7.3 → **0.7.4**, UI_UX_SPEC 0.4.7 → **0.4.8**, TEST_PLAN 0.7.9 → **0.7.10**. 각 문서 제목·"작성" 칸·변경 이력 줄("Queen D-074 … 반영 P4-S(Queen 배정)").

| # | 문서 · 절 | 바꾼 것 |
|---|---|---|
| 목록 3 · Q-P4-1 | AR §5.14.10(새 절) · §5.14.1 아래 줄 · §5.14.5 ST-1·P 행 · §6.5 | ProgressionService·MissionService 생성자·공개 API, `MissionOffer`, `StageOutcomeService`(StageManager가 이미 받는 의존으로 만든다 — 생성자·`stage_evaluated` 불변), 규칙 PS-1~4. §6.5 시퀀스에 StageOutcomeService·`apply_success`·`record_attempt` |
| 목록 1 | AR §6.5 코드 블록 · DATA_MODEL §11.1 입력 줄·§14 | `RewardInput`(필드 9) · `RewardCalculator.calculate(input) -> RewardGrant` · `RewardTable` · `XpTable`(`level_for`·`reward_for`·`title_key_for`). §14: §8.4 행을 떼어 UnlockSpec·UnlockCondition·평가 3종 = `core/domain/progression/`("UnlockSpec 위치"), §11 행에 RewardTable·RewardCalculator·RewardInput |
| 목록 4 | AR §6.5 끝 줄 | 보상 모달 args `{result, grant}` → **`{stage_id}`**(계획 목록 4 — 값은 `GameManager.get_last_result()`·`get_last_grant()`, §5.14.2 그대로) |
| 목록 4 | UI_UX_SPEC §2.1 #14·§2.3 표·§3.2 WF-04 행 · WF-04 제목 · AR §5.14.3 HUB 행 | 탐험 HUD 화면 ID `hub` → **`explore_hud`**. AR HUB 행 args에 `hook_host`·`world` |
| 목록 4 | AR §7.2 마커 규약 | 허브 args `world_id·anchor·hook_host·world` |
| Q-P4-2 | AR §5.14.5 주석 · §15 | U-AR-23 해소(StageManager에 WorldManager 의존을 더하지 않음) |
| Q-P4-1 | AR §15 | U-AR-18 해소. **새 U-AR-27**(평가 사슬이 표를 얻는 길 — 아래 CR-S1) |
| Q-P4-3 · 목록 6 | DATA_MODEL §8.2.2 · AR §7.2 | HubSpec 선택 필드 `props`(HubProp `marker`·`asset`·`variant`·`collide`) · 고정 마커 `RecoveryPoints`·`FallLimit`(없으면 생성 지점·생성 지점 − 4 m — `player_tuning.gd` `FALL_BELOW_SPAWN` 실값) · 모듈 허브 NPC = world.json `npcs[].hub_anchor` 우선(마커 메타는 시험 허브 대체로만). `schema_version` 불변(M-1) |
| Q-P4-4 | UI_UX_SPEC §11.1 UX-H14 | P4 게이트 = 해당 없음(보호자 공간 화면 P6) |
| Q-P4-5 · Q-P4-6 · Q-P4-7 · Q-P4-10 | AR §13 P4·P5·P6 행 · §13.1 | P4 = Script Hook 3종 기반 + 오프닝 컷신 실사용 · 튜토리얼 진행·코치 마크·새 블록 카드·첫 코치 말풍선 · 모듈 CLI·FULL·StageSolutionChecker·G10 · 꾸미기·업적 정의 파싱·모듈 정의분 지급 기록. P5 = 4모듈 세트·독립성·플러그 리허설. P6 = 튜토리얼 다시 보기·NPC 대화 훅 실사용·Core 꾸미기·업적 카탈로그·보호자 공간 |
| Q-P4-8 | UI_UX_SPEC §12.1 | U-UX-09 해소(3D 절차 섬 · 등록 월드만) |
| Q-P4-9 | AR §5.12.4 상자 · UI_UX_SPEC §2.4 표 "훅이 없거나 실패" · §12.1 | Core 기본 그림 카드 + 자막 키 차례 = **실패 경로 전용**, 선언 안 한 자리는 컷신 없이. U-UX-20 해소 |
| Q-P4-12 | DATA_MODEL §7.12 | `presets.json` = 이름 목록, 수치는 코드 상수 + 이름 집합 대조 시험 |
| Q-P4-13 | MODULE_SYSTEM §3.5.3 · §14.1 | U-MS-19 해소(파일당 200 + 생략 1줄 — 구현 P4-M) · U-MS-20 해소(builtin 경고·external 거부 — 구현과 §3.1·§3.6.2 ④·PERFORMANCE_PLAN §5.5 문구는 P4-K) |
| Q-P4-16 | UI_UX_SPEC §5.12 | 튜토리얼 단계가 실행 끝을 기다리는 동안 실패 패널 없음(규칙 한 줄) |
| Q-P4-17 | DATA_MODEL §3.2 · UI_UX_SPEC §5.9 | 선택 키 `<module_id>.stage.<local_id>.new_block`(있으면 우선, 없으면 블록 `description_key`) |
| Q-P4-18 | AR §5.12.2 CutsceneFacade 주석 | actor에 Core 리그 키 `core.rig.*`(컷신 동안만) |
| 목록 5 · AD-4 | MODULE_SYSTEM §5.2 · AR §13.1 | ModuleValidator 생성자 8인수 = 계약 시그니처(계약 변경 AD-4 기록), 타입 위치, 스캐너 둘의 시그니처 |
| E-1 | TEST_PLAN §3.2 · §9.1 | RW-T14 이름 칸 "조건부" 삭제 · RW-T08 = 채택(D-073) · U-TP-11 해소 |
| E-5 | TEST_PLAN §3.15 | CT-T03 = OD-18 결정 44개 · CT-T04 목록 근거 = 월드 표 "종류"·"개념 · 새 블록" 열 · **CT-T07 이름 → `test_next_world_unlock_matches_table`**, 규칙 = 표 `unlock_rule`과 같음 · 도전 참조 0 |
| E-9 | UI_UX_SPEC §9.3 L-3 | UX-A07·A11이 P4부터 `res://modules/*/locales`도 |
| E-13 | TEST_PLAN §5 머리 · §3.7·§5.7 IT-SL-02 · MODULE_SYSTEM §2.2 | 162 → 163 · `NpcPip` → **`NpcLumi`**(`adventure_island.md` §2.2·§3 — 루미 = m01 NPC, 허브 첫 NPC) · W2 해금 = GAME_DESIGN §7.1 `stage_completed: adventure_island.s10`(W3·W4도 같은 옛 기본안이라 함께 — N-S07) |
| 부록 B-2 · E-2 · E-3 | TEST_PLAN §5.7 | P4 변형 실행 표(원형 P5) 5행 |

손대지 않은 것(지시대로 또는 다른 작업자 몫): **E-6**(SOLVE_CASE 셈 문구 — P4-M), Q-P4-11(world.json `theme.music` = null — P4-C 콘텐츠), Q-P4-14·15(작업 분해 — 계획에만), E-4·E-8(판정 줄·ID 없는 시험 — 보고서·P4-U·P4-R), E-7·E-10·E-11·E-14·E-15(도구·시험 작업 — P4-D·P4-M·P4-I), E-12(단계 6), CT-T04 GAME_DESIGN 근거 한 줄(P4-C가 목록과 함께).

- 계획 ID: 추출 전후 비교 — 바뀐 것은 **CT-T07 `name` 하나**(`…_not_single_gate` → `…_matches_table`), ID·Phase·모드·조건부 표기 불변, 합계 656·R4 pass(§6).

## 3. 새 계약 파일 (공개 시그니처)

본문은 빈 값·`null`·`Result.failure_code(&"not_implemented", …)`(ARCHITECTURE §13.0 방식). 머리 주석에 "구현 = 누구(단계)"를 적었다. 쓰지 않는 인수는 `_` 접두(경고 억제 — 호출 호환 같음).

**domain/progression** (`core/domain/progression/`)
- `UnlockSpec`(새): `MODES` · `mode: StringName = &"all"` · `requires: Array[UnlockCondition]` · `static from_dict(d) -> Result` · `to_dict()`
- `UnlockCondition`(고침): `TYPES`(DATA_MODEL §8.4 9종) · `type` · `params` · `from_dict`/`to_dict`(그대로 스텁)
- `UnlockContext`(새): `progress: ProgressView` · `registry: WorldRegistry`(MODULE_SYSTEM §5.5)
- `UnlockEvaluator`(새): `static evaluate(spec: UnlockSpec, context: UnlockContext) -> UnlockStatus`(스텁 = 빈 UnlockStatus)
- `RewardInput`(새): `stage` · `result` · `progress: ProgressView`(반영 전) · `table: RewardTable` · `xp_table: XpTable` · `mission: MissionDefinition` · `world: RegisteredWorld` · `achievements: Array[AchievementDefinition]` · `registry: WorldRegistry`
- `RewardCalculator`(새): `static calculate(input: RewardInput) -> RewardGrant`(스텁 = null — N-S03)
- `RewardGrant`(고침): DATA_MODEL §11.1 필드 전부 — `coins`·`xp`·`coins_breakdown`·`xp_breakdown`(키 상수 `COIN_PARTS`·`XP_PARTS`)·`items`·`achievements`·`first_clear`·`new_stars`·`new_coin_entities`·`unlocked`(`UNLOCK_KINDS`)·`level_before`·`level_after`·`new_title_key` · `to_dict()`
- `RewardTable`(새): `first_clear`·`per_new_star`·`replay`·`mission_complete`·`world_complete`·`first_clear_challenge`·`per_new_star_challenge`(Dictionary)·`persistence_bonus_xp`·`stage_coin_value`(int) · `from_dict`/`to_dict`
- `XpTable`(새): `levels: Array[Dictionary]` · `from_dict`/`to_dict` · `level_for(xp) -> int` · `reward_for(level) -> Dictionary` · `title_key_for(level) -> String`
- `CosmeticDefinition`·`AchievementDefinition`(새 — 필드만, Q-P4-10): DATA_MODEL §11.2·§11.3 필드 + `from_dict`/`to_dict` 스텁
- `StarRater.rate(stage, result) -> int` — 불변

**domain/stage·module·common**
- `StageDefinition` 접근자 7개(더하기만, **실제 읽기** — `_source` 원본의 깊은 사본): `par_blocks() -> int` · `par_commands() -> int`(null = −1) · `star_rules() -> Dictionary` · `stage_rewards() -> Dictionary` · `tutorial_steps() -> Array[Dictionary]` · `presentation() -> Dictionary` · `reference_solutions() -> Array[Dictionary]`
- `WorldRegistry.get_cosmetic(id) -> CosmeticDefinition` · `get_achievement(id) -> AchievementDefinition`(스텁 null — MODULE_SYSTEM §5.3 "P4에 더한다")
- `WorldDefinition.hub_props: Array`(+ `HUB_KEYS`에 `props` — 배열 꼴만 읽어 보관)
- `ScriptSourceScanner.scan(text: String, rules: ModuleScriptRules) -> Array[SchemaIssue]` · `SceneTextScanner.scan(path: String, text: String, rules: ModuleScriptRules) -> Array[SchemaIssue]`(정적, 스텁 = 빈 목록)
- `ModuleScriptRules`(`core/domain/common/`): `hook_bases`·`allowed_identifiers`·`forbidden_keywords`·`limits`·`scene_rules` · `from_dict`/`to_dict` 스텁
- `CoreCatalogIndex`(`core/domain/common/` — 이름만, CR-S3)

**application**
- `ProgressionService`(고침): `_init(save: SaveManager, registry: WorldRegistry, xp: XpTable, events: EventManager, clock: ClockPort, logger: BokoLog)` · `apply_success(stage, result, grant) -> void` · `record_attempt(stage, result) -> void` · `set_nickname(nick: String) -> Result` · `mark_world_entered(world_id) -> bool` · `mark_seen(kind: StringName, id: StringName) -> void` · `learning_progress(world_id) -> Dictionary` · `get_profile_summary() -> Dictionary`(이름 — CR-S4)
- `MissionService`(고침): `_init(registry: WorldRegistry, save: SaveManager, events: EventManager, logger: BokoLog)` · `INDICATORS` · `get_offer(npc_id) -> MissionOffer` · `npc_indicator(npc_id) -> StringName` · `accept(mission_id) -> Result` · `mark_intro_seen(mission_id) -> void` · `on_stage_completed(stage_id) -> void` · `mission_for_stage(stage_id) -> MissionDefinition` · `next_stage_in_mission(stage_id) -> StringName` · `hub_anchor_for_stage(stage_id) -> StringName`
- `MissionOffer`(새, `core/application/stage/`): `STATES` · `npc_id` · `mission` · `state` · `next_stage_id` · `unlock: UnlockStatus`
- `StageOutcomeService`(새, `core/application/stage/`): `_init(registry, save, progression, missions, events, logger)` · `conclude(session: StageSession, report: RunReport) -> Dictionary`(`{"result", "grant"}`)
- `ModuleValidator`(고침 — AD-4): `_init(blocks, mechanics, asset_keys, core_catalogs: CoreCatalogIndex, script_rules: ModuleScriptRules, probe, solutions: StageSolutionChecker, logger)` — 새 셋은 받아 두기만
- `StageSolutionChecker`(새): `_init(blocks, mechanics, core_limits: ExecutionLimits, runner: HeadlessRunner)` · `check(stage) -> Array[ModuleIssue]`(MODULE_SYSTEM §3.7 그대로 — CR-S2)

**infrastructure**
- `GodotModuleProbe extends ModuleProbePort`(`core/infrastructure/module/`): `probe_scene(path) -> SceneInspection` · `probe_hook_script(path, base_path) -> HookScriptProbe`(스텁 = `ok = false`·`error = not_implemented` — N-S12). 조립 루트 주입 안 함(단계 3 P4-G)

**presentation**
- `ModuleScriptHook`(`module_hooks/hooks/` — AR §5.12.1 그대로, `@abstract get_hook_kind()`) · `CutsceneContext`(`module_hooks/views/` — 필드 3) — 시그니처에 나와서 먼저(N-S02)
- `HookHost extends Node`(`hook_host/`): `signal cutscene_finished(script_id, skipped)` · `setup(services, loader)` · `run_hub_entered(world, hub_root)` · `run_cutscene(world, script_id, context)` · `run_dialogue_line(world, npc, line_index, line_key)` · `release_all()`
- `ModuleScriptLoader`(`hook_host/`): `instantiate(module_root, trust_level, decl: ModuleScriptDecl, expected_hook) -> ModuleScriptHook`(스텁 null)
- 화면 스텁 10종(`extends Control`, `setup(services: AppServices, args: Dictionary)` — **UIManager·SceneManager 등록 안 함**):

| 화면 ID | 클래스 | 경로(UI_UX_SPEC §2.1·WF-08) | args |
|---|---|---|---|
| `world_map` | WorldMapScreen | `presentation/menus/world_map/world_map_screen.tscn` | `{}` |
| `stage_select` | StageSelectScreen | `presentation/menus/stage_select/stage_select_screen.tscn` | `{world_id}` |
| `mission_panel` | MissionPanel | `presentation/hud/mission_panel.tscn` | `{offer, mode, stage_id}` — mode `&"offer"`·`&"review"` |
| `reward` | RewardScreen | `presentation/menus/reward/reward_screen.tscn` | `{stage_id}` |
| `first_run` | FirstRunScreen | `presentation/menus/first_run/first_run_screen.tscn` | `{}` |
| `explore_hud` | ExploreHud | `presentation/hud/explore_hud.tscn` | `{world_id}` |
| `dialogue` | DialogueBox | `presentation/hud/dialogue_box.tscn` | `{npc_id, line_keys, mission_id}` |
| `cutscene` | CutsceneOverlay | `presentation/hud/cutscene_overlay.tscn` | `{world_id, script_id, context}` |
| `coach` | CoachOverlay | `presentation/ui/overlays/coach_overlay.tscn` | (CR-S5) |
| `new_block_card` | NewBlockCard | `presentation/editor/new_block_card.tscn` | (CR-S5) |

**조립 루트·시험(같은 커밋, 생성자 인수만)**: `composition_root.gd` — ModuleValidator 8인수(새 셋 null), ProgressionService 생성 인수 (save, worlds, null, events, clock, logger), MissionService 생성 인수 (worlds, save, events, logger). 시험 — `test_module_validator.gd`(3곳)·`flow_test_support.gd`·`test_res_module_source.gd`·`test_module_boot_fixtures.gd`(ModuleValidator 8인수), `test_game_manager.gd`(MissionService 생성 인수 null 넷). 다른 변경 없음 — 기존 시험이 그대로 통과(§6).

**Core 데이터 뼈대**(목록 7 — 값은 단계 1): `core/data/progression/rewards.json`·`xp_levels.json`(`boko.progression`) · `core/data/presentation/presets.json`(`boko.presets`) · `core/data/modules/module_script_rules.json`(`boko.module_script_rules`) · `core/data/learning/categories.json`(`boko.learning`). 머리 + 정본 키, 값은 빈 컨테이너·null(N-S11). 아직 아무것도 읽지 않는다.

## 4. 계약 변경 요청 (정본이 비었거나 계획과 어긋난 곳 — 코드에는 넣지 않았다)

| # | 대상 | 무엇이 비었나·어긋났나 | 제안 |
|---|---|---|---|
| CR-S1 | 평가 사슬의 표 경로(AR §15 **U-AR-27**) | StageOutcomeService는 StageManager가 만든다(생성자 불변 — Q-P4-1). 그런데 `RewardInput`의 `table`·`xp_table`·`achievements`를 얻을 길이 StageManager의 기존 의존(registry·blocks·mechanics·save·progression·missions·events·clock·logger)에 없다 | ProgressionService에 `reward_input(stage, result) -> RewardInput` 하나 + 생성자에 `rewards: RewardTable`(진행 표를 쥔 쪽이 만든다). 대안: 표 두 개를 꺼내는 질의 둘(`get_reward_table`·`get_xp_table`). 승인되면 단계 1이 넣는다 |
| CR-S2 | `StageSolutionChecker` | 계획 목록 5 = `check(stage, runner)`, 정본 MODULE_SYSTEM §3.7 = `_init(blocks, mechanics, core_limits, runner)` + `check(stage)` | **정본 유지**(스텁 = 정본). 결정성 시험(flaky runner)도 생성자 주입으로 된다. 계획 꼴을 원하면 MS §3.7 계약 변경 |
| CR-S3 | `CoreCatalogIndex` | 이름만 정본(MS §5.2) — 필드·질의·위치 없음 | 위치 = `core/domain/common/`(값 객체 — AssetKeyTable 옆, DATA_MODEL §14 한 줄). 필드·질의는 P4-M이 G9(로케일 완전성·Core 키 대조)와 함께 정해 MS §5.2에 적기 |
| CR-S4 | `ProgressionService` 요약 이름 | 계획 = `profile_summary()`, 정본 AR §3.4·WF-11·WF-12 = `get_profile_summary()` | **정본 이름 유지**(`get_profile_summary`). 계획 이름으로 바꾸면 세 곳 정정(R1 API-USE가 잡는다) |
| CR-S5 | `coach`·`new_block_card` args | 계획 목록 4가 args를 주지 않았다 | 코치 `{stage_id}`(단계 = `StageDefinition.tutorial_steps()`) · 카드 `{block_id, stage_id}` — 퍼즐 화면이 직접 띄우는 오버레이라 P4-R이 확정해도 됨(지금 스텁 주석 = 제안) |
| CR-S6 | (도구 — Queen 소유 `docs/_shared/review/r1/check_lockeys.py`) | R1 LOC-AREA의 모듈 키 꼴 목록에 `stage.<local>.new_block`이 없다 — 구체 키(예: W1 s03 카드 키)를 문서에 적으면 MINOR 발견. 이번엔 정본 예를 `<local_id>` 꼴로 적어 피했다 | 꼴 목록에 `stage\.[a-z0-9_]+\.new_block` 한 줄(P4-C가 `adventure_island.md`에 카드 키를 적기 전) |
| CR-S7 | 생성자 의존(계획에 없음 — 내가 정함) | §5.14.0이 "생성자 인수 = 의존 전부"를 요구하는데 계획 목록 3은 메서드만 | ProgressionService(save·registry·xp·events·clock·logger) · MissionService(registry·save·events·logger) · StageOutcomeService(registry·save·progression·missions·events·logger) — 승인 또는 고칠 것 |
| CR-S8 | 값 모양(계획에 없음 — 내가 정함) | MissionOffer 필드 · `npc_indicator` 값 · `mark_seen` kind · `learning_progress`·`get_profile_summary`·`conclude` 사전 키 | §3·AR §5.14.10 그대로 승인 요청. 관찰: NPC 표식 기호가 WF-04(`!`·`?`·`…`)와 GAME_DESIGN §4(`!`·`…`·`✓`)에서 다르다 — 값은 뜻 이름(`new`·`in_progress`·`done`)으로 두고 기호는 화면 몫(정본 정정은 B3·B4 몫, 손대지 않음) |

## 5. 정본과 다르게 한 곳 · 내가 정한 것 (N-S 형식)

- **N-S01** 보상 모달 args: AR §6.5 `{result, grant}` → 계획 목록 4의 **`{stage_id}`**로 정본을 고쳤다(값은 GameManager `get_last_result`·`get_last_grant` — 이미 §5.14.2에 있는 길).
- **N-S02** module_hooks는 시그니처에 나오는 `ModuleScriptHook`·`CutsceneContext`만 단계 0에 두었다(AR §5.12.1 글자 그대로). 훅 3종·파사드 3종·`HubProgressView` 완성본은 계획대로 단계 1.
- **N-S03** `RewardCalculator.calculate` 스텁 = `null` — 빈 RewardGrant(모두 0)를 돌려주면 RW-T01("실패 = 보상 0")류가 구현 없이 통과해 보일 수 있다. `UnlockEvaluator.evaluate`는 빈 UnlockStatus(unlocked = false).
- **N-S04** null을 정수로: `par_commands()` null = −1 · `CosmeticDefinition.price_coins` null = −1 · `RewardGrant.new_title_key` null = `""` · `AchievementDefinition.reward` null = `{}`(정적 타입 — 주석에 적음).
- **N-S05** StageDefinition 접근자는 원본 사본만 돌려준다(기본값 채우기 없음) — StarRules 기본(2·null)은 StarRater, StageRewards 기본은 RewardCalculator, presentation 기본은 읽는 쪽(ST-T10이 StarRater에서 기본을 본다).
- **N-S06** WorldRegistry `get_cosmetic`·`get_achievement` 스텁을 더했다(MS §5.3이 "P4에 더한다"고 이미 선언 — 반환 타입이 이번에 생겨서). 색인 구현은 P4-M.
- **N-S07** MODULE_SYSTEM §2.2: E-13은 W2만 적었지만 W3·W4 칸도 같은 옛 기본안(`world_completed`)이라 GAME_DESIGN §7.1(`stage_completed` robo_factory.s09·mystery_forest.s09)로 함께 고쳤다.
- **N-S08** TEST_PLAN CT-T07 함수 이름을 바꿨다(E-5 "이름" — 옛 이름이 s10 단일 해금과 정반대 뜻). 추출 `name`만 바뀜, R 게이트는 이름을 대조하지 않는다. 시험은 P4-C가 새 이름으로 쓴다.
- **N-S09** 화면 클래스 이름 = AR §6.2 참여자 이름 꼴(WorldMapScreen·MissionPanel …), `.tscn` 루트 노드 = 클래스 이름. 코치·카드 경로 = WF-08 제안 경로.
- **N-S10** ModuleScriptRules·CoreCatalogIndex 위치 = `core/domain/common/`(DATA_MODEL §14 Core 데이터 행 — ModuleScriptRules는 원래 거기), 스캐너 결과 타입 = `Array[SchemaIssue]`(domain — `SceneInspection.rule_issues`의 `ModuleIssue`는 application이라 domain 스캐너가 쓸 수 없다. 옮기기는 ModuleValidator).
- **N-S11** Core 데이터 뼈대 값 = 빈 컨테이너·null. `module_script_rules.json` 뼈대에는 `scene_rules` 키를 **넣지 않았다** — `pre_import_check.py`는 `scene_rules`가 사전이면 기본값에 덮어쓰므로, 빈 키를 두면 C0b 규칙이 바뀔 수 있다(지금은 키 없음 → 내장 기본값 그대로).
- **N-S12** GodotModuleProbe 스텁은 null 대신 실패 결과(`ok = false`·`not_implemented`)를 돌려준다 — 통과로 보이지 않게.
- **N-S13** `WorldDefinition.hub_props`는 배열 꼴만 읽는다(원소 규칙은 G7·배치기). `HUB_KEYS`에 `props`를 더해 모르는 키 경고가 나지 않게.

## 6. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/p4s/planned_before.json`(고치기 전, `42e8959`) | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |
| `python3 docs/_shared/review/r1/run_all.py`·`r2/run_all.py`(고치기 전) | 종료 0 · 0(`R1 ALL PASS` checks=192) |
| `BOKO_GODOT_HOME=<scratch> tools/ci/to 400 tools/ci/g --headless --path . --import` | 종료 0, 새 `.gd.uid` 31개 생성(커밋 `16642d7` — 새 .gd 31 · 고친 .gd 14 = 제품 9 + 시험 5) |
| `… tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=465 errors=0` |
| `BOKO_GODOT_HOME=<scratch> tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=501` |
| `tools/ci/run_ci.sh --phase 3`(코드 커밋 `16642d7`, 깨끗한 트리) | run `20261208T090707Z-16642d7-ofkb` — `CI_VERDICT RESULT: FAIL failed_checks=1` = R3만(`not_executed=9 failed=0`, 아래와 같은 창 모드 9개) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/p4s/planned.json`(정본 정정 뒤) | `R4 ALL declared=656 extracted=656 ok` · **`PLANNED_TESTS RESULT: PASS total=656 r4=pass`** · 전후 비교: ID 차이 0, Phase·모드·조건부 차이 0, 이름 차이 1(CT-T07) |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/p4s/r1.log 2>&1; echo $?`(중간) | 종료 1 — ① REF-PATH(이 메모가 아직 없을 때 AR §15 U-AR-27의 경로) ② LOC-AREA(DATA_MODEL §3.2 예에 구체 키 — CR-S6) ③ API-USE(이 메모에 `클래스.new(` 꼴) → 셋 다 문장을 고쳐 해소 |

### 6.1 마지막 실행 (커밋 `caf2395`, 깨끗한 트리)

| 명령 | 결과(출력에서 옮김) |
|---|---|
| **`tools/ci/run_ci.sh --phase 3`** | run **`20261208T091646Z-caf2395-vpqf`** — **`CI_VERDICT RESULT: FAIL failed_checks=1`**: 실패 판정은 **R3 하나**(`not_executed=9 failed=0`) = 창 모드 ID만(ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01 · SCN-02 · SCN-03 · UX-A03 · UX-A09 — `--windowed` 없이 예상된 것). R1 `required=428 missing=0` · R2 pass · R4 `planned_total=656` · V3 `CHECK files=465 errors=0` · V6 `xml=1064 static=1064`(GdUnit4 testcase **1064** — 새 시험 0) · V11 `orphans=0` · L1 `LAYER_CHECK RESULT: PASS violations=0 files=501` · T1 BRAND·I18N·SCENE_PERF·ASSET 모두 PASS · PI `violations=0` · G1 `dirty=False` · M1~M7·S1 not_applicable(모듈 0 — 지금과 같음) |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/p4s/r1.log 2>&1; echo $?` | 종료 **0**, `R1 ALL PASS`(checks=192 passed=192 findings=0 known-excluded=1) |
| `python3 docs/_shared/review/r2/run_all.py > build/scratch/p4s/r2.log 2>&1; echo $?` | 종료 **0** (R2는 `docs/_shared/review/r2/out/req_coverage.json`을 한 줄 다시 써서 — Queen 소유 출력이라 커밋하지 않고 되돌렸다) |
| `git diff 42e8959 HEAD`의 더한 줄에서 `/Users/`·`/Volumes/`·`/private/`·컴퓨터 이름 | 일치 1줄 = 이 줄의 검사 문자열 자체(경로 아님) — 실제 개인 경로·컴퓨터 이름 0(커밋마다 `git diff --cached`로 확인) |

- 계획 ID 시험은 쓰지 않았고 `@test-id` 태그도 달지 않았다(단계 2 작업자 몫). Mock 사용 없음 — 새 대역 0(대역은 단계 1).

## 7. Queen 결정 요청 · 질문

- **Q-S1** CR-S1(평가 사슬의 표 경로 — U-AR-27): 제안 (a) `ProgressionService.reward_input` + 생성자 `rewards` / (b) 표 질의 둘 / (c) 다른 길. 단계 1 조립 루트가 표를 읽어 넣을 자리가 이 결정에 달렸다.
- **Q-S2** CR-S2: StageSolutionChecker 정본 꼴(생성자 runner) 유지 확인.
- **Q-S3** CR-S4: 요약 이름 `get_profile_summary` 유지 확인.
- **Q-S4** CR-S7·CR-S8: 생성자 의존·값 모양(내가 정한 것) 승인 여부.
- **Q-S5** CR-S6(R1 도구 꼴 목록 한 줄) — Queen 소유 검사기라 손대지 않았다.
- **Q-S6** TEST_PLAN §6.2 REQ-PROC-144 ② 줄에도 "UX-H14 = P4 해당 없음(Q-P4-4)"을 적을지 — 이번엔 지시 범위(UI_UX_SPEC §11.1)만 고쳤다.

## 8. Queen 단계 0 검토 결정 반영 (Queen D-075 — 2026-12-08)

단계 0은 main에 병합됐다(23855b8, 기록 f67401a). 이 가지를 `git merge --ff-only main`으로 맞춘 뒤(9942f70 → f67401a, fast-forward) 단계 1을 했다.

| 결정 | 반영한 곳 |
|---|---|
| CR-S1 = (a) | `ProgressionService` 생성자 `(save, registry, rewards: RewardTable, xp: XpTable, events, clock, logger)`(rewards를 xp 앞에) · 질의 `reward_input(stage, result) -> RewardInput`(본문 = P4-A, 스텁 null) · AR §5.14.10 코드 블록·PS-4·P 행 · AR §15 U-AR-27 해소 · 조립 루트가 Core 표를 읽어 넣는다(§9) |
| CR-S2·S3·S4 | 변경 없음(정본 꼴·위치·이름 그대로) |
| CR-S5 | `coach_overlay.gd` args `{stage_id}` · `new_block_card.gd` args `{block_id, stage_id}` 주석을 확정안으로 |
| CR-S6 | Queen이 R1 꼴 목록에 더함(이 가지에 병합으로 들어옴) |
| CR-S7·S8 · N-S01~N-S13 | 승인·수용 — 코드 그대로 |
| Q-S6 | TEST_PLAN v0.7.11 §6.2 REQ-PROC-144 ② 줄에 "UX-H14 = P4 해당 없음(보호자 공간 화면 P6 — Q-P4-4)" + 변경 이력 줄 |

## 9. 단계 1 — 척추 (PHASE4_PLAN 작업 분해 "1 P4-S 척추" 행)

### 9.1 실제 / 아직 스텁

| 대상 | 실제(척추) | 아직 스텁(소유) |
|---|---|---|
| `core/data/progression/rewards.json` | GAME_DESIGN §7.4 값: first_clear 10/20 · per_new_star 5/5 · replay 0/2 · mission_complete 20/30 · world_complete 100/150 · 도전 30/50·10/10 · `persistence_bonus.xp` 5(D-073) · `stage_coin_value` 1 | — |
| `core/data/progression/xp_levels.json` | Lv 1~20, `xp_required` = 8·L·(L−1) · Lv 2~20 레벨 보상 코인 10, Lv 5·10·15·20 꾸미기(`core.cos_acc_flag`·`core.cos_acc_lantern`·`core.cos_acc_kite`·`core.cos_color_gold` — GAME_DESIGN §7.6) · 칭호 키 Lv 1·5·10·15·20 | 칭호 문장 최종 톤(B3) |
| `localization/{ko,en}/progression.json`(새 Core 카탈로그) | 칭호 5개(ko = GAME_DESIGN §7.3, en = 내가 옮긴 초안) — `core/data` `*_key` 값은 Core 카탈로그에 있어야 한다(L10N-T03) | en 문구 검토(B3·B4) |
| `core/data/presentation/presets.json` | DATA_MODEL §7.12 이름 목록 6종 그대로(Q-P4-12 — 수치는 코드 상수) | — |
| `core/data/modules/module_script_rules.json` | MODULE_SYSTEM §6.4 그대로: `hook_bases` 3 · `allowed_identifiers` 34 · `forbidden_keywords` 8 · `limits`. **`scene_rules` 없음**(N-S11 — P4-K가 `pre_import_check.py` 기본값과 같은 값으로) | S4-G1 값 타입 허용 메서드표 등 스캐너가 더 필요로 하는 키(P4-K — 넣으면 MODULE_SYSTEM §6.4 JSON과 함께) |
| `core/data/learning/categories.json` | DATA_MODEL §8.5 6종(`categories` 이름 목록) | 읽는 곳 없음 — 모듈 검증 G7(P4-M) |
| RewardTable · XpTable · PresentationPresets(새) · ModuleScriptRules | `from_dict`(꼴 검사 — 틀리면 `*_bad_format`·`*_bad_schema`·`*_bad_value`) · `to_dict`(정규형 — 왕복 같음) · XpTable `level_for`·`reward_for`·`title_key_for` | 보상 계산(RewardCalculator — P4-A) |
| UnlockSpec · UnlockCondition | `from_dict`·`to_dict`(9종 — 꼴 표 = `SchemaReader.UNLOCK_CONDITIONS`, 모듈 검증과 같은 규칙) · `UnlockSpec.is_always_open()` | 평가(UnlockEvaluator — P4-A) |
| `presentation/module_hooks/**` | 훅 3종·파사드 3종·뷰 2종 완성본(AR §5.12.1·§5.12.2 글자 그대로 — 쓰지 않는 기본 메서드 인수만 `_` 접두) | 파사드 구현(HubFacadeImpl·CutsceneFacadeImpl·DialogueFacadeImpl — P4-H) |
| 조립 루트 | `rewards.json`·`xp_levels.json` → ProgressionService · `presets.json` → `AppServices.presets` · `module_script_rules.json` → `AppServices.script_rules` + ModuleValidator. 없음·깨짐 = `core_data_missing`·`core_data_unreadable`·`core_data_invalid`(boot_errors — 블록·메커닉·자산 키 표와 같은 규칙, 빈 값 객체를 넣는다) | ModuleValidator `core_catalogs`(P4-M) · `solutions`(FULL 전용 — CLI·CI 조립 P4-M) · `module_probe`(GodotModuleProbe 주입 — P4-G) |
| ProgressionService · MissionService · StageOutcomeService | 생성자(표 주입) | 본문 전부(`reward_input` 포함 — P4-A) |
| tests/support 새 도우미 | `FakeModuleProbe`(경로마다 주입·호출 기록·기본 통과) · `FlakyHeadlessRunner`(`flaky_from_run`번째 `_make_world`부터 첫 명령 결과에 이벤트 사본 하나 — 보드 상태 불변) · `ModuleFixturePatcher`(견본 디렉터리 → InMemoryModuleSource, RFC 6902 add·remove·replace + raw_text) · `raw_dir_module_source.gd`(DirAccess 나열 + ResModuleSource 읽기 — **class_name 없음**, N-S14) | `ScenarioDriver` — 시그니처만(구현 P4-I) |
| 단계 0 스텁 그대로 | — | RewardCalculator·UnlockEvaluator·StarRater(P4-A) · Cosmetic/AchievementDefinition `from_dict`·WorldRegistry `get_cosmetic`·`get_achievement`(P4-M) · ScriptSourceScanner·SceneTextScanner·GodotModuleProbe(P4-K) · StageSolutionChecker·validator FULL(P4-M) · HookHost·ModuleScriptLoader(P4-H) · 화면 10종(P4-U·R·H) |

시험(계획 ID 없음 — `@test-id` 0): `tests/unit/domain/progression/test_spine_progression_data.gd`(8 — 데이터 5종 실제 읽기·정본 값·왕복·꼴 위반 코드·**presets 이름 = CameraTuning.BOARD_PRESETS 키·허브 기본 = WorldDefinition 기본값**·UnlockSpec 9종·조립 루트 읽기와 boot_errors·칭호 키 카탈로그) · `tests/unit/application/module/test_spine_p4_doubles.gd`(6 — 훅 기반 추상·상속 사슬·뷰 · FakeModuleProbe · FlakyHeadlessRunner(실제 HeadlessRunner·BoardSimulation) · ModuleFixturePatcher(`tests/fixtures/modules/valid/alpha_world`) · raw_dir 출처). 남의 시험 고친 것 0.

### 9.2 정본에 없는 공개 이름 (기록 요청 — 시그니처 계약은 그대로, 더하기만)

- 값 객체 보조: RewardTable 정적 `read_reward(v, with_items) -> Variant`(Reward·{coins, xp} 꼴 검증·정규화 — XpTable 레벨 보상과 P4-A 스테이지·미션·월드 보상이 같이) · XpTable `max_level()` · UnlockSpec `is_always_open()`(`SchemaReader.is_always_open`과 같은 규칙) · `PresentationPresets.KINDS`·`names(kind)`·`has_value(kind, value)`(`*` 마디 = 그 자리 아무 ID) · `ModuleScriptRules.HOOK_KINDS`·`hook_base_path(kind)`·`is_allowed_identifier(id)`.
- 오류 코드: `reward_table_bad_format|bad_schema|bad_value` · `xp_table_bad_*` · `presets_bad_*` · `script_rules_bad_*` · `unlock_condition_invalid` · `unlock_spec_invalid`(args.index·type·param·field) · 시험 도우미 `patch_invalid`.
- AppServices 필드 `presets`·`script_rules` — AR §4.2에 선언했다(v0.9.12).
- 칭호 키 꼴 **`core.ui.rank.<이름>.title`** + Core 카탈로그 새 파일 `progression.json`: DATA_MODEL §11 xp_levels 예의 `core.ui.title.lv2`는 text_limits 범주가 "button"(ko ≤ 6)이 되어 "블록바람 마스터"(8자)가 UX-A07에 걸린다 → "title" 범주(ko ≤ 10·en ≤ 24)에 드는 꼴로 정했다. DATA_MODEL §11 예를 이 꼴로 고칠지(Q-S9).
- 시험 도우미 API(정본 = MODULE_SYSTEM §12.2 이름뿐): `FakeModuleProbe` `scenes`·`hook_scripts`·`default_scene_ok`·`calls`·`set_scene(path, ok, node_names, node_types, rule_issues)`·`set_hook_script(path, loaded, extends_base, is_abstract, can_instantiate)`·`count(method)` / `FlakyHeadlessRunner` `flaky_from_run`·`run_count` / `ModuleFixturePatcher` `load_base(base_dir, module_dir, source)`·`apply(source, module_dir, patches) -> Result`·`patched(base_dir, patches, module_dir)` / raw_dir `new(root, source_id = &"raw", trust_level = &"builtin")` / `ScenarioDriver`(제안 — P4-I가 고칠 수 있음) `_init(main, services)`·`wait_route(kind, max_frames)`·`top_screen()`·`enter_world(world_id, anchor)`·`talk_to(npc_id)`·`start_mission_stage(mission_id, stage_id)`·`solve_current_stage(solution_id)`·`finish_reward(next)`·`errors_logged()`.

### 9.3 N-S 계속 (단계 1)

- **N-S14** `tests/support/raw_dir_module_source.gd`는 `class_name`을 두지 않았다 — `RawDirModuleSource`는 제품 도구 이름(TEST_PLAN §1.4 (가), `tools/module_validator` — P4-M)이라 같은 이름을 두 번 만들면 R-10 위반, `Raw*`는 대역 접두로 쓰지 않는다(TEST_PLAN §1.4). 쓰는 쪽은 `preload`. P4-M이 도구 클래스를 만들면 이 파일을 그것의 재사용으로 바꾼다(MODULE_SYSTEM §12.2 "tools의 것과 같은 구현 재사용").
- **N-S15** 이름 일치 시험(Q-P4-12)은 코드 상수가 있는 두 종류만 본다: `board_camera` = `CameraTuning.BOARD_PRESETS` 키, `hub_camera` ∋ `WorldDefinition` 기본 `follow_default`. `emote`·`tutorial_targets`·`map_anchor`·`tile_style`은 아직 코드 상수가 없다 — 그 상수를 만드는 작업자(P4-H·P4-R·P4-U·P4-W)가 같은 꼴의 대조를 더한다(Q-S10).
- **N-S16** 조립 루트는 ModuleValidator에 `script_rules`를 지금 넣는다(받아 두기만 — 단계 0 주석의 "단계 1에서 읽기"). `core_catalogs`·`solutions`는 null 그대로(CR-S3 = P4-M, StageSolutionChecker는 FULL 전용이라 부팅 조립에 두지 않음).
- **N-S17** `categories.json` 꼴 = `{"categories": [이름 6개]}` — 정본(DATA_MODEL §8.5)이 파일 안 꼴을 정하지 않았다. 값 객체를 두지 않았다(읽는 곳 없음).
- **N-S18** `module_script_rules.json`은 MODULE_SYSTEM §6.4 JSON 그대로(키 4개 + 머리) — ARCHITECTURE §5.12.3 표의 금지 식별자 목록(`OS`·`Engine` …)은 허용 목록 방식(S-4 — 목록 밖 거부)이라 파일에 따로 두지 않았다. 스캐너에 필요하면 P4-K가 키를 더하며 §6.4를 같이 고친다.

### 9.4 실제로 돌린 명령과 결과 (단계 1)

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git merge --ff-only main` | `Updating 9942f70..f67401a` Fast-forward |
| `BOKO_GODOT_HOME=<scratch> tools/ci/to 400 tools/ci/g --headless --path . --import` → `… --script res://tools/ci/check_scripts.gd` | 종료 0 · `CHECK files=480 errors=0` |
| `BOKO_GODOT_HOME=<scratch> tools/ci/run_tests.sh --report-dir res://build/scratch/p4s/gd1 --timeout 300 --add <새 시험 2개>` | `Overall Summary: 14 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`, 경고·ERROR 줄 0 |
| `BOKO_GODOT_HOME=<scratch> tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=516` |
| `tools/ci/run_ci.sh --phase 3`(코드 커밋 `87f1103`) | run `20261208T094057Z-87f1103-twey` — `CI_VERDICT RESULT: FAIL failed_checks=1` = R3만(`not_executed=9 failed=0`), V6 `xml=1078 static=1078` |
| **`tools/ci/run_ci.sh --phase 3`(커밋 `7668508`, 깨끗한 트리)** | run **`20261208T094958Z-7668508-kvu9`** — **`CI_VERDICT RESULT: FAIL failed_checks=1`**: 실패 판정은 **R3 하나**(`not_executed=9 failed=0` = 창 모드 ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01 · SCN-02 · SCN-03 · UX-A03 · UX-A09). R1 `required=428 missing=0` · R2 pass · R4 `planned_total=656` · V3 `CHECK files=480 errors=0` · V6 `xml=1078 static=1078`(testcase **1078** = 단계 0의 1064 + 새 시험 14) · V11 `orphans=0` · L1 `violations=0 files=516` · T1 BRAND·I18N·SCENE_PERF·ASSET PASS · PI `violations=0`(module_script_rules.json에 `scene_rules`가 없어 내장 기본값 그대로) · G1 `dirty=False` |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/p4s/r1.log 2>&1; echo $?` | 중간 1회 종료 1(API-USE — 이 메모가 정본에 없는 보조 이름을 `클래스.메서드(` 꼴로 적음 → 문장 고침) → 마지막 종료 **0**, `R1 ALL PASS` |
| `python3 docs/_shared/review/r2/run_all.py > build/scratch/p4s/r2.log 2>&1; echo $?` | 종료 **0**(이번엔 `r2/out` 변경 없음) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/p4s/planned_s1.json` | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` · 단계 0 끝과 비교해 ID·이름·Phase·모드 차이 0 |
| `git diff --cached`의 더한 줄에서 `/Users/`·`/Volumes/`·`/private/` | 일치 0(커밋마다) |

- Mock 구분: 새 시험 14개 중 대역 사용 = `InMemoryCoreData`("파일 없음"·"깨진 파일" 조립 2경우) · 시험 도우미 시험(FakeModuleProbe·FlakyHeadlessRunner·ModuleFixturePatcher·raw_dir — 도우미 자체를 본다, 계획 ID 통과 아님). 데이터·값 객체·조립 루트(`real_catalogs` = 실제 CoreDataLoader)·HeadlessRunner·BoardSimulation은 실물.

### 9.5 Queen 결정 요청 (단계 1)

- **Q-S7** `xp_levels.json` Lv 5·10·15·20 보상 꾸미기는 GAME_DESIGN §7.6의 **Core** 꾸미기(`core.cos_*`)다 — Core 꾸미기 카탈로그(cosmetics.json)는 P6(Q-P4-10). P4 RewardCalculator·ProgressionService가 이 항목을 ① 그대로 지급 기록(정의는 P6에 생김) ② P6까지 건너뜀 중 어느 쪽인지(P4-A 착수 전). 데이터는 GAME_DESIGN 값 그대로 두었다.
- **Q-S8** N-S14: P4-M이 `tools/module_validator`에 `RawDirModuleSource`를 만들 때 `tests/support/raw_dir_module_source.gd`를 그 재사용으로 바꾸는 일을 P4-M 범위에 넣을지.
- **Q-S9** 칭호 키 꼴 `core.ui.rank.<이름>.title` 승인 + DATA_MODEL §11 xp_levels 예(`core.ui.title.lv2`)를 이 꼴로 고칠지(단계 6 정본 반영 또는 지금).
- **Q-S10** N-S15: emote·tutorial_targets·map_anchor·tile_style 이름 일치 시험을 그 코드 상수를 만드는 작업자(P4-H·R·U·W) 범위에 적을지.
