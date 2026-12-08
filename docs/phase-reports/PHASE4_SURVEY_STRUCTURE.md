# P4-PB — Phase 4 착수 계획 조사: 구조 · 콘텐츠 · 계약 · 작업 분해 (2026-12-08)

> **Phase 4 착수 조사 원본**(읽기 전용 조사 작업자 산출 — 구조·콘텐츠·계약·작업 분해, 2026-12-08). Queen이 대조해 `PHASE4_PLAN.md`를 썼다. **결정은 `PHASE4_PLAN.md` 부록 C(D-074)가 정본** — 이 문서의 권장안·추정과 다르면 PLAN을 따른다. 줄 번호는 조사 시점 기준.

- 작성: 계획 조사 작업자 P4-PB(읽기 전용 조사). 받는 사람: Queen(`docs/phase-reports/PHASE4_PLAN.md` 작성용).
- 범위 밖(다른 작업자 P4-PA 몫): 시험 ID 배정 · 게이트 판정표 · CI 변경. 이 글은 **기능 영역**만 말한다.
- 근거 표기: 문서는 `문서 §절`, 코드는 `파일:줄`. 문서 줄 번호가 필요한 W1 명세는 `AI:줄`(= `docs/game-design/worlds/adventure_island.md:줄`). **(추측)** 표시는 문서·코드에 직접 없는 내 해석이다.
- 보조 추출본: `PHASE4_SURVEY_W1_EXTRACT.md`(W1 명세 전수 추출 — 스테이지 JSON 12개 파싱, 로캘 키 자동 집계, 메커닉 grep 대조. 이 글 B절의 근거 자료).

---

## A. P4 범위 목록

크기 감: **S** ≈ 1~2일 1인 · **M** ≈ 3~5일 1인 · **L** ≈ 1주 이상 또는 여러 파일 묶음(추측 — P3 실적 감으로 잰 상대값).

### A.1 원문 §13 Phase 4 목표 8개

| # | 항목 | 근거 | 지금 코드 상태 | 크기 |
|---|---|---|---|---|
| A-01 | **월드 선택**(월드맵 `world_map`, 섬 카드·잠금 이유·별 합·🎬 이야기 다시 보기) | 원문 §13 P4 · ARCHITECTURE §3.4 · UI_UX_SPEC §2.1 #2 · WF-03(P4) · MODULE_SYSTEM §5.5 | **없음**(화면): `presentation/ui/ui_manager.gd:23-29` SCREENS에 없음, `presentation/app/scene_manager.gd:32` SCREEN_ROUTES에 WORLD_MAP 없음(`:11-12` "WORLD_MAP(P4)"). **일부**(질의): `core/application/world/world_manager.gd:7,24,43` — `unlocked`만 실제, `unmet`·`assumed`·`completed`·`resting` 카드는 P4. `WorldCard` 필드는 완료(`core/application/world/world_card.gd:4-11`) | M(3D 섬 전경이면 L — Q-P4-8) |
| A-02 | **스테이지 선택**(`stage_select`, WF-05 — 월드맵 📋·허브 모험 게시판에서) | 원문 §13 · ARCHITECTURE §3.4 · UI_UX_SPEC §2.1 #3 · WF-05(P4) | 화면 **없음**. 질의 **일부**: `core/application/stage/stage_manager.gd:200-223` — 잠금 = "앞 스테이지 완료/첫 스테이지/always"만, 그 밖 `unlock` 조건은 잠금으로 둠(`:10-11` "평가는 P4(UnlockEvaluator)") | M |
| A-03 | **미션 시스템**(MissionService · 미션 상태 `locked→available→accepted→completed` · NPC 머리 위 `!`/`…`/`✓` · intro/outro 대사 · 같은 미션 다음 스테이지 바로 · 미션 완료 보상) | 원문 §13 · ARCHITECTURE §3.3·§6.2·§13 P4 · GAME_DESIGN §4.1.4·§4.3 · DATA_MODEL §8.3 | `MissionService` **스텁**(`core/application/stage/mission_service.gd:1-3` — 공개 API 미정). `MissionDefinition` 파싱 **완료**(`core/domain/module/mission_definition.gd:9-18`, `unlock`·`rewards`는 원본 보관 "의미는 P4" `:4,15-16`). 저장 필드 **완료**(`core/domain/save/save_data.gd:21,367-374`). `GameManager.next_stage`의 허브 마커 = "MissionService(P4) 몫"(`core/application/game/game_manager.gd:252`) | L |
| A-04 | **코딩 블록** — P3 완료. P4 몫 = 새 블록 카드(처음 나오는 블록) · 한 단계 첫 코치 말풍선 · W1 s01·s02 튜토리얼 코치 마크(`tutorial[]`·`advance_on`) · 편집기 소리 | PHASE3_REPORT §7("새 블록 카드·한 단계 첫 코치 말풍선 P4", "편집기 소리 P4·P6") · GAME_DESIGN §8.3·§8.4 · UI_UX_SPEC §2.1 #16 | **없음**: `presentation/hud/`에 coach·new_block_card 없음. `tutorial[]`은 `StageDefinition` KNOWN_KEYS에만 있고 `advance_on` 소비 코드 0(W1 추출본 절 10-C) | M(튜토리얼 Phase 경계 — Q-P4-5) |
| A-05 | **3D 캐릭터 실행** — 탐험(P2)·퍼즐(P3) 완료. P4 몫 = 실제 W1 허브에서 탐험, 퍼즐의 모듈 `backdrop_scene`·월드 테마 팔레트, 보드 위 NPC 겉모습(world.json `appearance`) | ARCHITECTURE §3.3 Stage Scenes · `scene_manager.gd:13`("모듈 backdrop_scene은 P4") | **일부**: 퍼즐 보드 NPC는 고정 키 `core.rig.npc_basic`(`presentation/puzzle/entity_view.gd:18,78-79` — W1 추출본 절 7-A), 허브는 시험 허브(`presentation/explore/test_hub/explore_test_hub.gd:1-3`)뿐 | M |
| A-06 | **목표 판정** — `StageEvaluator` P3 완료. P4 몫 = **별 계산(StarRater)** + **평가 사슬 ST-1**(run_concluded → 평가·별 → 보상 → 진행 → 미션 → 저장 → 신호, 시도 ID 멱등 ST-5) | ARCHITECTURE §5.14.5 ST-1·ST-5·§6.5 · DATA_MODEL §7.7 · ADR-0018 | `StarRater` **스텁**(`core/domain/stage/star_rater.gd:7-8` — `return 0`). **사슬 없음**: StageManager는 `session.run_concluded`를 구독하지 않고 `stage_evaluated`도 보내지 않는다(`stage_manager.gd:5,15`; grep 결과 구독은 `coding_editor_screen.gd:197`뿐). 받는 쪽 T8은 **있음**(`game_manager.gd:577-585`) | M |
| A-07 | **보상**(코인·XP·레벨·첫 성공·새 별·재성공·미션/월드 완료·스테이지 코인 1회·끈기 보너스 + 보상 화면 `reward`) | 원문 §8·§13 · DATA_MODEL §11·§11.1 · GAME_DESIGN §7.2~§7.5 · UI_UX_SPEC §6.11·§6.12 · WF-09(P4: 별·코인·XP·열림 / P6: 업적·꾸미기·레벨 업 연출) | `RewardGrant` **스텁**(`core/domain/progression/reward_grant.gd:1-7` — 필드 0). `RewardCalculator` **없음**. `core/data/progression/`은 `.gitkeep`뿐(`rewards.json`·`xp_levels.json` 없음 — 스키마 이름은 `core/domain/common/core_info.gd:10` 등록됨). 보상 화면 **없음** | L |
| A-08 | **진행률 저장**(ProgressionService — 최고 기록·지갑·XP·잠금 해제 기록·미션 상태·`first_entered_at`·별명·`ui_state`) | 원문 §11.1·§13 · ARCHITECTURE §5.14.7 SM-3 · DATA_MODEL §12.3 | `ProgressionService` **스텁**(`core/application/progression/progression_service.gd:1-4`). 저장 스키마 v1에 P4 필드가 **이미 모두 있음**(`save_data.gd:255-276` — wallet·xp_total·inventory·worlds.*.first_entered_at·stages.*.coins_collected/process_stamps·missions.*·ui_state·stats). 마이그레이션 사슬 비어 있음(`core/domain/save/save_migrator.gd:20-21`) → P4는 **스키마 변경 없이** 가능(E-5). 쓰기 API 공백(D-2 #15) | M |

### A.2 ARCHITECTURE §13 P4 행 · §13.0 스텁 목록에서 더해지는 것

| # | 항목 | 근거 | 지금 코드 상태 | 크기 |
|---|---|---|---|---|
| A-09 | **domain/progression**: `UnlockSpec`·`UnlockCondition`·`UnlockContext`·`UnlockEvaluator`(U-DM-09 "미등록 모듈 = 충족 간주, 저장 기록 우선") · `RewardCalculator` · `XpTable` · (자리만) `CosmeticDefinition`·`AchievementDefinition` | ARCHITECTURE §13.0 · DATA_MODEL §8.4·§11·§14 · MODULE_SYSTEM §5.5 | `UnlockCondition` **스텁**(`core/domain/progression/unlock_condition.gd:9-10` not_implemented), `UnlockStatus` 필드만(`unlock_status.gd:5-7`). `UnlockSpec` 클래스 **없음** — 모든 정의가 원본 `Dictionary`(`mission_definition.gd:15`, `core/domain/module/world_definition.gd:24`, `core/domain/stage/stage_definition.gd:25`) | M |
| A-10 | **Script Hook 기반**: `presentation/module_hooks/`(추상 훅 3종·파사드 3종·뷰 2종) · `presentation/hook_host/`(HookHost·ModuleScriptLoader·파사드 구현 — H-5 사용량 상한·H-6 50/500 ms·오류 수 비교 S-9·컷신 60 s 제한·무효화) · `core/data/modules/module_script_rules.json`(허용 식별자·`hook_bases`·`scene_rules`) · 정적 검사 `ScriptSourceScanner`(S-4 문법 부분집합) | ARCHITECTURE §5.12 전체 · MODULE_SYSTEM §6 · DATA_MODEL §9.5 · D-008·D-030 · D-072 OD-25 | **없음**: `presentation/module_hooks/{hooks,facades,views}/`·`presentation/hook_host/` 모두 `.gitkeep`뿐. `module_script_rules.json` 없음(`core/data/modules/.gitkeep`) — CI C0b는 내장 기본값으로 돈다(`tools/ci/pre_import_check.py:16-17,52-60`). 값 객체 `HookScriptProbe`만 있음(`core/application/ports/hook_script_probe.gd`) | L |
| A-11 | **`modules/adventure_island` 전체**(manifest·world·스테이지 12·로캘 ko/en·허브 씬·오프닝 컷신 스크립트·2D 자산) | ARCHITECTURE §13 P4 · AI 전체 · GAME_DESIGN §4.1·§7.1 | **없음**(`modules/` 비어 있음). 견본은 `tests/fixtures/modules/{valid,p3_engine}`만 | L(B절) |
| A-12 | WorldManager P4 확장(`unmet`·`assumed` 채우기, `completed`·`resting` 카드, 별 합) · WorldRegistry P4 질의(`get_cosmetic`·`get_achievement`) | ARCHITECTURE §5.14.4 · MODULE_SYSTEM §5.3 `:980-982`·§5.5 | `world_manager.gd:7,24,43` P1 범위. WorldRegistry P4 메서드 없음 | S~M |
| A-13 | **모듈 검증 FULL·보안·CLI**: ModuleValidator P4 그룹(G0 인벤토리 · G7 스테이지 규칙·메커닉 · G9 로케일 완전성 · G10 씬·스크립트 보안 · FULL F1~F4) · `StageSolutionChecker`(기준 해답 headless 실행·결정성) · `GodotModuleProbe`(ModuleProbePort 실구현 — 씬 SceneState 재귀·훅 상속 사슬) · `SceneTextScanner` · `tools/module_validator/validate_modules.gd`(+ `RawDirModuleSource`) · `validate_set`(세트 검사) | MODULE_SYSTEM §3·§5.2·§9 · TEST_PLAN §4.1 C5·C7 · D-041 | **일부**: `core/application/module/module_validator.gd:10-11`("P4: G0, G7, G9, G10, FULL F1~F4"), 생성자에 `core_catalogs`·`script_rules`·`solutions` 없음(`:29-32`), `validate_set` 빈 함수(`:66-67`). `tools/module_validator/`는 `.gitkeep`뿐 → `tools/ci/check_modules.sh:5-7`이 `validator_not_implemented`를 내고, **모듈이 1개라도 있거나 `--phase ≥ 4`면 M1~M7 FAIL**(`tools/ci/judge_ci.py:31` `DUE_PHASE MODULE_CLI = 4`, `:379-386`). `core/infrastructure/module/`에 probe 없음 | **L(가장 큼 — 임계 경로)** |

### A.3 PHASE3_REPORT §7·§11이 P4로 넘긴 것

| # | 항목 | 근거 | 상태 | 크기 |
|---|---|---|---|---|
| A-14 | 별 계산 · 평가 사슬 · 보상 · 미션 · 보상 미리보기 자리 · 새 블록 카드 · 한 단계 첫 코치 말풍선 · 편집기 소리 | PHASE3_REPORT §7 | A-04·A-06·A-07·A-03에 포함. 보상 미리보기 = 미션 패널 카드(GAME_DESIGN §4.1.4 3단계) | (포함) |
| A-15 | **변형 실행 ID의 원형 재실행**(UX-A01·A02·A03·A06·A08·A10, IT-CE-01·15, INST-T02, ES-T03, ES-T10, IT-SL-03 허브·월드맵 길, IT-LO-06 나머지 화면) | PHASE3_REPORT §3·§11 ① · TEST_PLAN §5.7 | 전제 = 실제 섬 스테이지·허브·월드맵(이 Phase 산출물). 배정은 P4-PA | M(조립 단계) |
| A-16 | 도구 정리: CR-J2-1(글자 수 대조 시험 지우기) · CR-J2-2(잘림 검사 "다 가려진 단추" 사각지대) · CR-J2-4(벤치 요약 "10 ms 넘는 프레임" 칸) · D-069(창 시험이 그릴 수 없으면 바로 끝내기) | PHASE3_REPORT §11 ③ · `docs/phase-reports/PHASE3_NOTES_J2.md:166-169` | 미처리 | S |

### A.4 GAME_DESIGN · UI_UX_SPEC · 와이어프레임이 P4로 정한 것

| # | 항목 | 근거(Phase 표기) | 상태 | 크기 |
|---|---|---|---|---|
| A-17 | **첫 실행**(`first_run`: 언어 카드 → 별명 선택 입력, 건너뛰기 기본 — OD-21) | UI_UX_SPEC §2.1 #12(P4) · §2.4 · WF-01(P4) · GAME_DESIGN §8.4 | 화면 **없음** — `scene_manager.gd:254-255`가 화면이 있으면 push. `GameManager.finish_first_run()` **있음**(`game_manager.gd:170-181`, 인수 없음). 별명 쓰기 API **없음**(SaveManager 공개 함수에 없음, SM-3 — D-2 #15) | S~M |
| A-18 | **오프닝 이야기 컷신**(W1 `hub.intro_cutscene: "opening"`, trigger `world_intro`, 자막 6, 언제든 건너뛰기, 시작할 때 `first_entered_at` 기록, 섬 카드에서 다시 보기) + `cutscene` 오버레이 | UI_UX_SPEC §2.1 #20("P4(오프닝)·P6(나머지)") · §2.4 표 · WF-01(P4) · AI:182-212 · ARCHITECTURE §5.12.4 컷신 대체 상자 | **없음**. `first_entered_at` 저장 필드만 있음(`save_data.gd:337`) | M |
| A-19 | **탐험 HUD**(`explore_hud`)·**NPC 대화 상자**(`dialogue`)·NPC 머리 위 표시·**허브 변화**(`state_props`)·**모험 게시판**(`stage_board_anchor`)·바람길 정거장(→ 월드맵) | UI_UX_SPEC §2.1 #14·#15(P4) · WF-04("P4(기본)·P6(대화 연출 훅)") · GAME_DESIGN §4.1.1·§4.1.4·§4.1.6 · DATA_MODEL §8.2.2 | **없음**(표시). `WorldHubController`는 `npc_interacted`만 냄(`presentation/explore/world_hub_controller.gd:7,23`). `state_props`·`stage_board_anchor` 파싱만(`world_definition.gd:31,35`). NPC는 `NpcAnchors` 아래 마커 이름에서 만든다(`world_hub_controller.gd:380-398`) — world.json `npcs[]`와 미연결(D-2 #16) | M~L |
| A-20 | **미션 패널**(`mission_panel` — 대사 뒤 오퍼 카드 · 퍼즐 📜 다시 보기 · 보상 미리보기 · "도전" 한 줄 par — U-UX-13) | UI_UX_SPEC §2.1 #5(P4) · WF-07(P4) | 없음 | M |
| A-21 | **보상 화면 P4분**(별 0.4 s 차례·기준 문장 · 블록/걸음 vs 기준 · 코인·XP 카운트업 · 🔓 새로 열림 · 과정 격려 한 줄 · 🌱 끈기 +5 · [다음 단계][섬으로][다시 하기] · 새 섬이면 [새 섬 보러 가기]) | UI_UX_SPEC §6.11·§6.12 · WF-09(P4) | 없음. RESULT 상태·`get_last_result/grant`는 있음(`game_manager.gd:105-111`) | M |
| A-22 | 메인 메뉴 P4분(🗺 월드맵 버튼 · 이어하기 = 실제 허브/퍼즐) | UI_UX_SPEC §2.1 #1("P1(최소)·P4") · WF-02 | **일부** — `presentation/menus/main_menu/main_menu_screen.gd:7`("월드맵(P4 화면)·보호자 공간(P6 화면)은 그 화면이 생길 때") | S |
| A-23 | 설정 P4 전체(화면·보기 편하게·게임·정보 탭, 「기본값으로」, 언어 바꾸면 5초 되돌리기 토스트) | WF-11("P1 최소 · **P4(전체)** · P6(보호자 공간)") | **일부** — `presentation/menus/settings/settings_screen.gd:2-4`(P1 최소: 소리·언어) | M |
| A-24 | 일시정지 메뉴 원형(🏝 섬으로 · 🗺 월드맵 · 🏠 시작 지점으로(허브) · 👪 어른과 함께 상자(퍼즐 — 배우는 것·물어볼 질문) · 📖 배움 노트(화면 P6 — 숨김)) | WF-10(P4) · GAME_DESIGN §7.10 (2) | **일부** — `presentation/menus/pause/pause_menu.gd:2-7`(떠나는 항목은 SCREEN_ROUTES에 HUB·WORLD_MAP이 생기면 자동으로 나타남) | S |
| A-25 | 전환 연출 "타일 넘김"(허브↔퍼즐 0.8 s)·구름 와이프 300 ms | UI_UX_SPEC §2.2 · GAME_DESIGN §4.3 | **일부** — `scene_manager.gd:370-376` `_duration`에 `tile_flip` 분기. 실제 HUB 경로는 없음 | S |
| A-26 | XP·레벨(`xp_levels.json`, 레벨마다 코인 10 — 칭호·레벨 업 연출은 P6) | GAME_DESIGN §7.3 · DATA_MODEL §11 규칙 10 · WF-09 | 없음 | S |
| A-27 | 잠금 해제 규칙(W1 처음부터, 스테이지 = 바로 앞 성공, 도전은 해금에 불필요, 미션 = 첫 스테이지 열리면) | GAME_DESIGN §7.1 · DATA_MODEL §8.4 | **일부**(A-02·A-12) | (A-09에 포함) |
| A-28 | 학습 목표 달성 계산(REQ-PROC-143 ① "완료 기록으로 달성 계산", PROG-022) — 보여 주는 화면(배움 노트)은 P6 | TEST_PLAN §6.2 REQ-PROC-143(`docs/quality/TEST_PLAN.md:910`) · SCN-05 | 학습 목표 파싱만(`core/domain/module/learning_objective.gd`). 계산 없음 | S |
| A-29 | 개발용 월드 런처(`--only-module`·`--start=hub|stage:`·`--dev-save`·`--unlock-all`) — OD-14 ⑥ | MODULE_SYSTEM §8.1 · D-055 | **일부** — `core/application/common/app_config.gd:12-16` 필드, `game_manager.gd:555` `_start_route`. `tools/development/run_world.sh` 없음 (추측: 실제 모듈로 원형 확인 필요) | S |
| A-30 | 성능 첫 측정: BENCH-05 축약(W1) `world_enter_ms`·`stage_enter_ms` 첫 값, `judge_perf.py` 첫 판정(PT-01) | PERFORMANCE_PLAN §(P4 행 `:678`) · T-5(`:169` "첫 판정 PT-01 = P4") | `tools/performance/judge_perf.py` 없음 | S~M |
| A-31 | 아트 리뷰 체크리스트 결과 기록(P4 보고) | GAME_DESIGN §9.7 | — | S |
| A-32 | 실측·결정 숙제: U-MS-18(내보낸 빌드 uid — "Phase 4 첫 내보내기 빌드에서 MT-191") · U-MS-19(어휘 문제 기록 상한 — "P4에서 정한다") · U-MS-20(모듈 바이너리 씬 — "P4 모듈 보안 규칙과 함께") · U-AR-23(P4 재검토) · U-AR-18(P4 착수 전 검토) | MODULE_SYSTEM §14.1 · ARCHITECTURE §15 | 미처리 | S(각) |

### A.5 P4가 **아닌** 것(문서가 다른 Phase로 정함 — 혼동 방지)

| 항목 | Phase | 근거 |
|---|---|---|
| 보호자 공간(`parent_corner`) 화면 | **P6**(단, Q-P4-4) | UI_UX_SPEC §2.1 #17 · WF-11 · §11.5 P6 행("새 화면 포함: 보코 상태·배움 노트·보호자 공간") · `main_menu_screen.gd:7` |
| 배움 노트(`learning_guide`, "어른을 위한 설명"·탐험 일지) | P6(P3에 블록 사전 최소판) | WF-13 · UI_UX_SPEC §2.1 #10 |
| 보코 상태(꾸미기·업적·수집 탭), 상점, Core 꾸미기 23종·업적 24개 카탈로그 | P6 | ARCHITECTURE §13 P6 · UI_UX_SPEC §2.1 #6 · GAME_DESIGN 부록 A 68·70 (P4는 RewardGrant `items`·`achievements` 자리와 W1 모듈 정의분 기록만 — Q-P4-10) |
| NPC 대화 연출 훅 **활용**, 미션 시작·완료·월드 완료 컷신 | P6 | WF-04 · UI_UX_SPEC §2.1 #20 · ARCHITECTURE §13 P6 |
| 바람방울(허브 수집품 32) | 보류(OD-28·Q-GD-09, "Phase 6 전") | DATA_MODEL U-DM-18 · AI:180 |
| 변형 보드(`StageDefinition.variants`) | v1.1 | D-072 OD-18 · DATA_MODEL U-DM-19 |
| 소리 다듬기·월드 음악 | P6(OD-10 "소리: Phase 6 전") | ARCHITECTURE §13 P6 · GAME_DESIGN §10.4 |
| W2~W4 모듈, 4모듈 세트 판정·플러그 리허설 | P5 | ARCHITECTURE §13 P5 |
| "🎬 다시 보여 주기"(평가 없는 재생) | P6 여유 시 | D-055 OD-15 |

---

## B. W1 콘텐츠 제작 계획

### B.1 스테이지 12개 요약 (근거: AI §4.0·§4.1~4.12, 전수표 = `PHASE4_SURVEY_W1_EXTRACT.md` §1)

| id | 제목 | 유형 · 미션 | 학습 주제(새 블록) | 보드 | 메커닉 | par 블록/명령 | 기준 해답(성공·실패) |
|---|---|---|---|---|---|---|---|
| s01 | 첫 걸음 | tutorial · m01 | 순서 실행 (`move_forward`) | 3×3 | ground·void·goal·coin · `input_limits` 1~1 · **on_goals_met** · 튜토리얼 4단계 | 2/2 | par★3 · extra_block★2 · fail_short |
| s02 | 빙글 돌아서 | tutorial · m01 | 방향 전환(`turn_right`+`turn_left` — QD-7 사유) | 3×3 | 위 + starter_program F·F · **on_goals_met** · 튜토리얼 4단계 | 5/5 | par★3 · fail_wrong_turn(fell_void) |
| s03 | 보물을 찾아라 | normal · m02 | 줍기(`interact`) | 4×3 | gem·coin · `collect_all gem` | 6/6 | par★3 · fail_forgot_pickup |
| s04 | 한 번에 쭉! | normal · m02 | `steps` 숫자로 블록 줄이기 | 6×5 | coin 2 | 3/10 | par★3 · one_by_one★1 · fail_too_far |
| s05 | 뒷걸음 동굴 | normal · m02 | `move_backward` | 6×3 | wall·gem·coin | 7/12 | par★3 · turn_around★2 |
| s06 | 폴짝 언덕 | normal · m03 | `jump`(높이 0~2, `iso_low`) | 7×3 | heights·gem·coin | 7/7 | par★3 · fail_walk_into_hill(경고 1) |
| s07 | 다리를 건너라 | normal · m03 | 순서가 중요(스위치 먼저) | 7×3 | switch→bridge 2 | 7/11 | par★3 · fail_no_switch · turn_around★2 |
| s08 | 바위를 피해서 | normal · m03 | 경로 찾기 | 7×6 | water·wall·obstacle(rock·crate) | 7/14 | par★3 · fail_pond · long_way★3 |
| s09 | 할머니께 빵 배달 | normal · m04 | 전달(`deliver`) | 5×4 | package·npc(솔) | 6/8 | par★3 · fail_empty_hands |
| s10 | 숨쉬는 구름 발판 | normal · m04 | `wait`(때 맞추기) — **W2 해금 조건** | 7×3 | **timed_platform** 2(period 4·solid 2·phase 1) | 4/8 | par★3 · fail_rush · fail_second_cloud |
| s11 | 섬 한 바퀴 | normal(선택 종합) · m05 | 종합 응용 · starter F(2)→I · **on_goals_met** | 7×6 · `iso_low` | package·gem·switch·bridge·npc(루미)·heights | 12/14 | par★3 · fail_no_switch · fail_walk_hill |
| s12 | 보물섬 대모험 | **challenge(L5)** · m05 | 최적화 · 경로 순서 · `max_blocks 15` · 보상 덮어씀(30/50, 10/10) | 6×6 | wall·water·gem 3·rock 2 | 13/23 | par★3 · turn_around★2 |

- 합계: 튜토리얼 2 · 일반 9 · 도전 1. 기준 해답 **30개(성공 18 · 실패 예시 12)**, 힌트 스테이지당 정확히 3단계(1 칸 강조 · 2 블록 강조 · 3 해답 앞부분 ≤ ⌊par/2⌋). 별 기준 필드 = `par.blocks`·`par.commands`·`stars.two_star_block_slack = 2`(문서에 `star_thresholds` 같은 필드는 없음). 실행 한도 `max_commands = max(50, 3 × par.commands)`(AI:266).
- **새 메커닉 0개**: W1이 쓰는 타일 5 + 엔티티 8종은 모두 `core/data/mechanics/mechanics.json`·`board_simulation.gd`에 있다(W1 추출본 절 10-C grep 대조). 엔진 추가가 필요한 것은 메커닉이 아니라 **별·보상·튜토리얼 진행·허브 상태 소품·컷신 훅** 층이다.
- 보드 크기 3×3~7×6, 높이 ≤ 2 → CT-T01·T02(W1 ≤ 8×8, 0~2)와 GAME_DESIGN §4.2.1 W1 설계 규칙(8×8 + 높이 차 ≥ 3 + `iso_default` 금지) 모두 만족.

### B.2 world.json · 허브 · NPC · 미션 · 컷신 · 보상 요약 (AI §2·§3, GAME_DESIGN §4.1·§7)

- **world.json 초안 그대로 사용 가능**(AI:74-180): `unlock {mode all, requires []}`(처음부터 열림) · `completion all_stages` · 테마 6색 + `tile_style grass` · `hub {player_spawn PlayerSpawn, camera_preset follow_default, stage_board_anchor MissionBoard, presentation_hook null, intro_cutscene "opening", state_props 5}` · 학습 목표 8(obj_move·turn·jump·sequence·pathfinding·interact·wait·challenge) · 업적 1(`ach_world_complete`) · 꾸미기 1(`cos_hat_leaf`) · `rewards.world_complete {100, 150, items [cos_hat_leaf]}`.
- **NPC 3**: 루미(`npc_basic` #7FA7FF + `acc_map_roll`, `NpcLumi`) · 바우(#E8B04A + `acc_hardhat`, `NpcBau`) · 솔 할머니(#F7A8B8 + `acc_bread_hat`, `NpcSol`). 탱글이는 카메오(world.json `npcs`에 없음 — 컷신 리그 `core.rig.tangly`만).
- **미션 5**: m01 루미(s01·s02) · m02 루미(s03~s05) · m03 바우(s06~s08) · m04 솔(s09·s10 — 끝나면 **W2 해금**) · m05 루미(s11·s12 — 해금에 불필요). 보상 20/30(m05 30/40), `unlock null`.
- **허브 변화 state_props**: FlagWaving(m01) · LumiMapOnTower(m02) · BridgeFixed(m03 — 전망대 섬 길) · WindRoadRibbon(`stage_completed s10`) · BokoStatue(m05).
- **허브 마커**: PlayerSpawn · NpcLumi/NpcBau/NpcSol · MissionBoard · WindRoadGate · 상태 소품 4 (+ Bell01~08 보류). 크기 약 48×48 m, 높이 0~3 m(GAME_DESIGN §4.1.1). **주의**: 문서 마커 표에는 P2 허브 컨트롤러가 기대하는 `NpcAnchors`·`RecoveryPoints`·`FallLimit` 구조가 없다(`world_hub_controller.gd:27-29,368-398`; D-2 #16·#17).
- **오프닝 컷신**: manifest `scripts [{script_id opening, hook cutscene, path scripts/opening_cutscene.gd}]`(AI:197), 6컷(내레이션 4 + 루미 2), 30~40 s(추정), 자막 키 `adventure_island.cutscene.opening.1~6`, 연출 = 구름바다 → 탱글이 재채기 → 블록 흩어짐·바람길 끊김 → 보코 주머니 → 발밑 타일 → 루미 지도(AI:204-209). 훅이 실패하면 ARCHITECTURE §5.12.4 상자대로 자막 대체(정본 엇갈림 — D-2 #3).
- **보상**: 일반·튜토리얼 = Core 기본(첫 성공 10/20, 새 별 5/5, 재성공 0/2, 끈기 0/5) · s12 덮어씀 · 미션 20/30 · 월드 100/150 + 잎사귀 모자(GAME_DESIGN §7.4).

### B.3 모듈 디렉터리 (MODULE_SYSTEM §2.1 규약 → W1 파일 목록)

```text
modules/adventure_island/
├── manifest.json        # 견본 형식(engine_lab manifest)으로 새로 — module_id·version·minimum_core_version 0.1.0·display_name·description·thumbnail·
│                        #   entry_scene "scenes/hub.tscn"(추측 — 권장 이름)·stage_list 12·dependencies []·learning_categories [sequencing](MODULE_SYSTEM §2.2 — s12 concepts의 problem_solving을 넣을지는 C 확인)·
│                        #   supported_locales [ko, en]·content_kind world·world_file·trust_level builtin·scripts [opening]
├── world.json           # AI:77-174 초안
├── stages/s01.json … s12.json   # AI §4 <details> JSON 12개(모두 json.loads 통과 — W1 추출본 절 0)
├── scenes/hub.tscn      # 스크립트·실행 가능한 데이터 금지(D-030, MODULE_SYSTEM §3.6.2a) — 제작 방식 Q-P4-3
│   └── (선택) backdrops/*.tscn   # 퍼즐 배경 장식(ARCHITECTURE §3.3 Stage Scenes)
├── assets/ui/{thumbnail.png, world_icon.png, ach_world_complete.png, cos_hat_leaf.png}   # 4개 모두 없음 → REF_RESOURCE_NOT_FOUND
├── assets/audio/{music_adventure_island.ogg, amb_breeze.ogg}   # 없음 — P4는 theme.music/ambience = null 권장(Q-P4-11)
├── locales/ko.json · en.json   # 각 약 140키(B.8)
└── scripts/opening_cutscene.gd  # CutsceneHook 상속, S-4 문법 부분집합(while·await 금지 → schedule 사슬)
```

- 데이터 스키마 연결: manifest = DATA_MODEL §9 · world = §8(HubSpec §8.2.2, Npc·Mission §8.3, UnlockSpec §8.4, LearningObjective §8.5) · stage = §7(Par·StarRules §7.7, Hint §7.8, ReferenceSolution §7.9, StageRewards §7.10, Presentation·TutorialStep §7.12) · 로캘 = §3(키 영역 §3.2 — `<module>.tutorial.<stage>.<n>`, `<module>.cutscene.<script_id>.<n>`) · ScriptDecl = §9.5.
- **형식 차이(견본 → W1)**: 스테이지 `unlock`이 견본은 `{requires: []}`(항상 열림), W1은 **`null`**(바로 앞 성공) — 뜻이 다르며 W1이 맞다(`stage_definition.gd:25`). W1은 `success_key`·`starter_program`·`stars`·`execution_limits`·`presentation`·`tutorial`(+ s12 `rewards`)을 더 쓴다 — 파싱은 KNOWN_KEYS에 있으나 소비 코드가 없는 것(stars·tutorial·rewards)이 P4 몫(W1 추출본 절 11).
- **고칠 콘텐츠 1건**: s12 도착 칸 `[5,0]`이 `.`(ground)라 깃발이 안 그려진다(깃발은 goal 타일에만 — `presentation/puzzle/board_view.gd:73-74`). → `G`로 바꾸고 기준 해답 결과 불변을 확인(권장 — 추측: goal 타일은 밟기 규칙이 ground와 같음, P4-C가 엔진으로 확인).

### B.4 검증 경로 (원문 P4 게이트 "처음부터 끝까지 · 핵심 미션 완료")

1. **엔진 재대조(첫날)**: 30개 기준 해답을 P3 `HeadlessRunner`(제품 코드, `core/application/coding/headless_runner.gd`)로 돌려 Phase 0 Python 기준선(`docs/game-design/worlds/sim/out/verify.json` — 237 검사 실패 0)과 **성공·실패 코드·blocks_used·commands_executed**를 대조. 별(`expect.stars`)은 StarRater 구현(P4-A) 뒤 대조. 시뮬레이터는 11-28 규칙 기준(R1~R20, AI:2273-2294)이라 그 뒤 엔진 세부 차이는 재실행으로만 드러난다(E-2).
2. **모듈 검증 FULL**: `validate_modules.gd --all --profile full`(C5) → `adventure_island` FULL PASS = REQ-PROC-141 기준의 일부(`TEST_PLAN.md:908`). FULL에는 F3 풀이 가능성(StageSolutionChecker — 2회 실행 결정성 포함, MODULE_SYSTEM §3.7)·G7 스테이지 규칙·G9 로케일 완전성(ko·en 누락 = 오류)·G10 보안이 들어간다.
3. **풀이 가능성 3자 대조(C7 S1)**: `stage_list` 합 12 = CLI `stages_solved` = `test_reference_solutions` 통과 케이스 수(`tools/ci/check_solvability.py`).
4. **콘텐츠 규칙**(CT-T01~T08, `tests/module/test_content_rules.gd` + `content_rules.json` — R-8 때문에 Core가 못 보는 W1 전용 규칙). `tests/module/` 폴더 자체가 아직 없다.
5. **처음부터 끝까지**: SCN-04(새 저장 → W1 12개를 3별 해답으로 순서대로, headless + 창 1회) · SCN-05(학습 주제 5 ↔ 학습 목표 스테이지) · MAN-P4-01(사람 1회 — G-4).
6. **par 최적성**(선택 검사, GAME_DESIGN §12.5 TEST_PLAN 행): 사전식 최소 탐색은 Python `search.py`에만 있다 — Godot 쪽 재구현은 권장 아님(추측: 시간 대비 효용 낮음), 기준선 결과를 근거로 인용.

### B.5 "미점검 스케치" · 미결정 표시

- W1 문서에는 `스케치`·`미점검`·`TBD` 표시가 **0건**(스케치는 W2~W4 문서). 상태 = Proposed(AI:9), 모든 수치 검증은 "Phase 0 임시"(AI:11, 2193).
- 열린 것: **Q-W1-06**(s02 튜토리얼 t1의 의도된 "아직 못 감" 실행 때 실패 패널 대신 코치 마크를 이어 보일지 — 결정자 UI_UX_SPEC, AI:2307 — Q-P4-16) · 컷신 대체 동작(UI_UX_SPEC 미결정 U-UX-20 vs DATA_MODEL·ARCH 수용 — D-2 #3) · `theme.tile_style` 값 대조용 `presets.json` 없음(Q-W1-04, AI:2305) · 음악 110 BPM·컷신 길이 (추정).
- 문장 공백: ko 초안 없음 = 학습 목표 설명 8 · NPC 잡담 6(예시 1줄) · 보드 NPC 대사 2 · 태그라인 · 업적 이름/설명 · 꾸미기 이름. **en = 스테이지·미션 제목 17개뿐**(약 120개 새로).
- 새 블록 카드 문장 7개(s01~s06·s10)는 스테이지 맥락 문장("보석은 손으로 꺼내야 해!")인데 스테이지 JSON에 키 자리가 없고 GAME_DESIGN §8.3 ③은 "카드 문장 = 블록 `description_key`"(Core) — 출처 엇갈림(D-2 #18).
- 문서 밖 문구 충돌: TEST_PLAN CT-T07 이름 "다음 월드 해금이 특정 스테이지 하나에 묶이지 않는다"(`TEST_PLAN.md:608`) vs GAME_DESIGN §7.1 v0.3 "W2 = `stage_completed s10`" 하나(D-2 #14).

### B.6 절차적 에셋(D-014) — 새로 만들 것

| 종류 | 이미 있음(`core/data/assets/asset_keys.json` 82키 · `presentation/procedural/*.gd`) | **새로** |
|---|---|---|
| 퍼즐 보드 | 타일 5·높이 기둥·깃발·gem·coin·package·switch·bridge·rock·crate·구름 발판·방향 화살표 | 보드 위 NPC의 world.json 겉모습 반영(몸 색·액세서리 — `entity_view.gd:18` 고정 키) · (추측) 보석 "손 아이콘 말풍선"(GAME_DESIGN §7.5 R2-013) |
| 캐릭터 | 보코·NPC 리그 5종·탱글이·액세서리 3(map_roll·hardhat·bread_hat)·잎사귀 모자 | — |
| 허브 지형·소품 | island_hub·island_chunk·hill·tile_block·나무 2·바위 2·풀·꽃·울타리·house_small(빵집)·cloud·bridge·`fx_smoke`·`flag_pole/cloth`(보코 부품) | **지도탑(+ 꼭대기 새 지도)** · **모험 게시판** · **바람길 정거장 + 바람 리본** · **보코 동상(금색)** · 끊긴 다리 모양 · (추측) 분수·징검돌 · 바람 깃발(부품 재사용) |
| 효과 키 | **`core.fx.*` 0개**(asset_keys에 없음) | 허브 훅 `spawn_effect`·컷신용 최소 효과 키(반짝임·연기·바람·흩어지는 블록) — HubFacade는 `core.fx.*`만 받는다(ARCHITECTURE §5.12.2) |
| 2D | — | 썸네일 512×288 · 월드 아이콘 · 업적 아이콘 · 꾸미기 아이콘 · 미션 목표 아이콘 6종(깃발·보석·소포·장치·문·연료 — GAME_DESIGN §4.1.4, (추측) Core `assets/ui/icons/`) · NPC 머리 위 `!`/`…`/`✓` |
| 소리 | `core.sfx.*` 9 | (P4 최소) 편집기 소리·보상 카운트업·`core.sfx.cloud_puff`(UI_UX_SPEC `:931`이 요구, 없음) — 음악·앰비언스는 P6 |

- 성능 예산: 새 소품도 `tests/performance/budgets.json`·`asset_check.gd` 메시 예산 안(GAME_DESIGN §9.5). 허브 크기가 시험 허브(40×40)보다 크다(E-6).

### B.7 제작량 (W1 추출본 절 10)

| 항목 | 양 | 비고 |
|---|---|---|
| 스테이지 JSON | 12 | 초안 옮기기 + 엔진 대조 + s12 G 타일 |
| world.json · manifest.json | 1 · 1 | manifest는 `scripts` 외 새로 |
| 로캘 | 언어당 약 **140키**(스테이지 72 · 튜토리얼 8 · 미션 21 · NPC 11 · 학습 목표 16 · 컷신 6 · 그 밖 6) → ko+en ≈ 280 | ko 약 30 · en 약 120 새로. 말풍선 ≤ 40자·≤ 2문장·문장 ≤ 30자(UX-R13) |
| 허브 씬 | 1(48×48 m, 마커 11 + 소품) | Q-P4-3 |
| 훅 스크립트 | 1(opening) — 허브 연출 훅은 W1 `presentation_hook null` | 3종 기반은 견본 모듈로 시험(Q-P4-6) |
| 2D 자산 | 4(모듈) + Core 아이콘 | |
| 새 3D 소품 | 약 5~7 생성기 | B.6 |

---

## C. 작업 분해 제안

원칙(PHASE3_PLAN과 같음): 같은 단계에서 한 파일은 한 작업자만. 단계마다 메인 `run_ci.sh` PASS 뒤 다음 단계. 새 `.gd`의 `.uid`는 만든 작업자가 커밋. 새 문장 키는 ko·en 함께. **공유 파일 소유자는 아래 C.2 표가 정한다.** 표에 없는 파일은 그 단계에 소유자 없음 → Queen에게 요청.

### C.1 단계 · 작업자 · 범위 · 소유 파일

| 단계 | 작업자 | 범위 | 소유 파일(glob) |
|---|---|---|---|
| 0 | **Queen + P4-S** | Queen: D절 계약 결정·질문 F 답. P4-S: D절 "단계 0 계약 목록" 1~7 반영(시그니처 스텁·정본 정정) → Queen이 diff 직접 검토 후 병합 | D절 목록의 스텁 파일 전부 · 정본 문서 정정 줄 |
| 1 | **P4-S 척추**(이어서) | Core 데이터 4종 작성(`rewards.json`·`xp_levels.json` = GAME_DESIGN §7.3·§7.4 값, `presets.json`, `module_script_rules.json`(허용 식별자·`hook_bases`·`scene_rules` = MODULE_SYSTEM §3.6.2a·§6.4), `learning/categories.json`) + 값 객체 읽기(`RewardTable`·`XpTable`·`PresentationPresets`·`ModuleScriptRules` from_dict) · `UnlockSpec`/`UnlockCondition` from_dict/to_dict · `StageDefinition` 읽기 접근자 · `module_hooks` 추상 클래스 완성본(ARCHITECTURE §5.12.1·.2 그대로 — 스텁 아님) · 조립 루트에서 새 데이터 읽기·새 서비스 생성(스텁 주입) · `tests/support/` 새 대역(훅 견본 스크립트 빌더 등 — P4-PA 목록과 맞춤) · 값 객체 왕복 시험(ID 없음). **화면 ID를 UIManager에 등록하지 않는다**(등록하는 순간 `has_screen`·일시정지 목적지가 바뀌어 P3 시험이 흔들림 — 등록은 단계 3 소유자) | `core/domain/progression/**` · `core/domain/common/{presentation_presets,module_script_rules}.gd` · `core/data/{progression,presentation,modules,learning}/**` · `core/domain/stage/stage_definition.gd` · `presentation/module_hooks/**` · `presentation/app/composition/composition_root.gd` · `tests/support/**` |
| 2 | **P4-A 진행·평가 사슬** | `StarRater`(ST-T) · `RewardCalculator`(규칙 1~10) · `UnlockEvaluator` · `ProgressionService`(apply·기록·별명·첫 진입·ui_state·학습 목표 계산) · `MissionService`(오퍼·수락·진행·완료·NPC 표시·다음 스테이지·허브 마커) · `StageOutcomeService`(Q-P4-1) + StageManager ST-1·ST-5 연결 · WorldManager P4 · StageManager 잠금 평가 · GameManager P4분(next_stage 미션 흐름·허브 마커) · 실패 시 attempts·stats | `core/domain/progression/**`(단계 1 뒤) · `core/domain/stage/star_rater.gd` · `core/domain/save/progress_view.gd` · `core/application/{progression,world}/**` · `core/application/stage/**` · `core/application/game/**` · `tests/unit/{stage,progression}/**` · `tests/integration/stage/**` · `tests/integration/app/**`(게임 흐름 시험) |
| 2 | **P4-M 모듈 검증 FULL·CLI** | ModuleValidator G0·G7·G9·FULL F1·F2·F4(생성자에 `core_catalogs`·`script_rules`·`solutions` — D-1 #6) · `StageSolutionChecker`(F3) · `validate_set`(REF_UNLOCK_TARGET_MISSING 격상 등) · WorldRegistry P4 질의 · `tools/module_validator/**`(CLI·`RawDirModuleSource`·표식 줄 MODULE_SYSTEM §9.3) · U-MS-19 반영 · 모듈 시험 A~F·H·I군 + X2 `test_reference_solutions`(동적 `SOLVE:<id>`) | `core/application/module/**` · `core/domain/module/**`(schema 아래 **보안 스캐너 파일 제외**) · `tools/module_validator/**` · `tools/ci/{check_modules.sh,check_solvability.py}` · `tests/module/**`(보안·콘텐츠 규칙 파일 제외) · `tests/fixtures/modules/**` · `tests/unit/tools/test_module_cli.gd` |
| 2 | **P4-K 모듈 보안(G10)·로드 검사** | `ScriptSourceScanner`(S-4 문법 부분집합·H-3 재귀 금지 등 — ARCHITECTURE §5.12.3) · `SceneTextScanner`(MODULE_SYSTEM §3.6.2 ②·③) · `GodotModuleProbe`(ModuleProbePort 실구현 — SceneState 재귀 깊이 8·`hook_bases` 경로 사슬·is_abstract·can_instantiate) · `SceneInspector` · U-MS-20 결정 반영 · `pre_import_check.py`를 규칙 파일과 일치 · 통과·거부 견본 쌍(MT-180~195·MT-190 문법 견본) · G군 시험 | `core/domain/module/schema/{script_source_scanner,scene_text_scanner}.gd`(새) · `core/infrastructure/module/**` · `core/data/modules/module_script_rules.json`(단계 1 뒤) · `tools/ci/pre_import_check.py` · `tests/module/{test_security,test_json_strict}.gd` · `tests/fixtures/modules_text/**` |
| 2 | **P4-C W1 콘텐츠 데이터** | manifest·world·스테이지 12·로캘 ko/en(약 280 문장)·2D 아이콘 4 · **첫날 30개 해답 엔진 재대조**(B.4-1, 결과표) · s12 G 타일 · 미션·대사·튜토리얼·컷신 자막 문장 · `adventure_island.md` 정정 · CT 콘텐츠 규칙 시험. **주의(E-13)**: `modules/adventure_island`가 main에 들어가는 순간 C5가 필수가 되므로, CLI(P4-M) 병합 전에는 작업 가지에만 두고 병합 순서 = M → C | `modules/adventure_island/{manifest.json,world.json,stages/**,locales/**,assets/ui/**}` · `docs/game-design/worlds/adventure_island.md` · `docs/game-design/worlds/sim/**`(재실행 시) · `tests/module/{test_content_rules.gd,content_rules.json}` |
| 2 | **P4-W 허브 아트·절차 에셋** | Q-P4-3 방식으로 W1 허브 씬(48×48 m, 마커 11 + NpcAnchors/RecoveryPoints/FallLimit 정리) · 새 생성기(지도탑·게시판·정거장·리본·동상·끊긴 다리 등) · `core.fx.*` 최소 키 · asset_keys 추가 · 메시 예산 · (Q-P4-3 (b)면) Core 소품 배치기 | `presentation/procedural/**` · `presentation/characters/**`(계약 `character_rig.gd` 제외) · `core/data/assets/asset_keys.json` · `modules/adventure_island/scenes/**` · `modules/adventure_island/assets/{models,materials}/**` · `tests/performance/budgets.json` · `presentation/app/perf/quality_presets.gd` · (b) `presentation/explore/hub_props.gd`(새 파일만) |
| 2 | **P4-D 도구·착수 묶음** | A-16(CR-J2-1·2·4, D-069 즉시 끝내기) · `judge_perf.py`(PT-01 첫 판정) · BENCH-05 W1 축약 장면 · 자동 대리 점검 봇(`auto_playcheck`)을 W1 허브·월드맵·스테이지 선택까지 넓힘(D-052 — MAN-P4-01의 객관 부분) · `ui_check.gd` 새 화면 대응 | `tools/development/{ui_check.gd,auto_playcheck/**,summarize_bench.py,build_windows_bench.sh}` · `tools/performance/**` · `tests/performance/**`(budgets.json 제외) · `tests/unit/tools/**`(module_cli 제외) |
| 3 | **P4-H 허브·훅·컷신·대화** | `HookHost`·`ModuleScriptLoader`·파사드 구현 3종(H-5·H-6·S-9·60 s·무효화) · WorldHubController P4(world.json NPC·`hub_anchor`·state_props·게시판·NPC 표시·바람길 정거장·HookHost 연결) · 탐험 HUD · 대화 상자(+ `npc_dialogue` 훅 경로) · 컷신 오버레이(자막·건너뛰기·대체 자막) · `opening_cutscene.gd` · 첫 진입 길 안내 | `presentation/explore/**` · `presentation/hook_host/**` · `presentation/module_hooks/**`(views 보충) · `presentation/hud/{explore_hud,dialogue_box,cutscene_overlay}.*` · `presentation/{procedural,characters}/**`(단계 3) · `core/data/assets/asset_keys.json`(단계 3) · `modules/adventure_island/{scripts,scenes}/**`(단계 3) · `localization/{ko,en}/explore.json`(새) · `tests/integration/{explore,hooks}/**` |
| 3 | **P4-U 메뉴 흐름 화면** | 월드맵 · 스테이지 선택 · 첫 실행(별명 — ProgressionService 경유) · 메인 메뉴 P4 · 설정 P4 탭 · 일시정지 원형(어른과 함께 상자) · UIManager 화면 표 등록(UI_UX_SPEC §2.1 ID) · 테마·위젯 | `presentation/menus/{world_map,stage_select,first_run,main_menu,settings,pause}/**` · `presentation/ui/**` · `assets/ui/icons/ui/**` · `localization/{ko,en}/{ui,settings,parent,save,brand}.json` · `tests/integration/ui/test_{menu,world_map,stage_select,first_run,settings,pause}*.gd` · `tests/ui/test_shell_windowed.gd` |
| 3 | **P4-R 퍼즐 위 P4** | 미션 패널(오퍼·📜 다시 보기·보상 미리보기·"도전" 한 줄) · 보상 화면(P4분) · 코치 마크(`tutorial[]`·`advance_on`·`highlight.ui`) · 새 블록 카드 · 한 단계 첫 코치 말풍선 · 편집기 소리 · 퍼즐 화면 연결(📜·run_finished → 보상 모달) · 보드 NPC 겉모습 · 모듈 backdrop·테마 팔레트 | `presentation/hud/{mission_panel,coach_overlay,new_block_card,board_overlay,hint_card,failure_panel,overlay_marks}.*` · `presentation/menus/reward/**` · `presentation/editor/**` · `presentation/puzzle/**` · `presentation/audio/**` · `assets/ui/icons/editor/**` · `localization/{ko,en}/{puzzle,editor,coding,reward,mission}.json`(reward·mission 새) · `tests/integration/ui/test_{puzzle,reward,mission,coach}*.gd` · `tests/ui/test_puzzle*_windowed.gd` |
| 3 | **P4-G 흐름 연결·앱 조립** | SceneManager SCREEN_ROUTES += WORLD_MAP·HUB(모듈 `entry_scene`을 `world_hub.tscn`에 실어 world 범위 로드·해제 §7.3·§7.4, 마커 확인 S5, T18 대체) · 조립 루트(HookHost·ModuleScriptLoader·GodotModuleProbe 주입) · 첫 실행 → 오프닝 → 허브 · 이어하기 · last_location 앵커 · 개발용 런처 원형 · GameManager 단계 3 수정 | `presentation/app/**` · `core/application/{game,common}/**` · `tests/integration/{app,scene,save}/**` · `tools/development/run_world.*` |
| 3(계속) | P4-M · P4-K · P4-C | 단계 2 파일 그대로 계속(단계 3 소유자와 겹치지 않음) — M은 임계 경로라 단계 3까지 허용, C는 검증기가 찾은 콘텐츠 오류를 고친다 | 단계 2와 같음(단, `modules/adventure_island/{scripts,scenes}/**`는 H) |
| 4 | **P4-I 조립·시연·측정** | 화면 ↔ 서비스 ↔ 허브 ↔ 훅 연결 마무리 · SCN-04(headless + 창 1회)·SCN-05 · **P3 변형 원형 재실행**(A-15) · IT-SL-09·10(ENDING 중 종료) · BENCH-05 W1 축약 측정(M4) + Windows 벤치 zip 갱신 · **U-MS-18 내보낸 빌드 uid 실측** · 자동 대리 점검(MAN-P4-01 객관 부분) + UX-H 대리 기록(문제 찾기용) · 시연 기록(첫 실행→오프닝→s01→보상→허브 변화→W2 해금 카드) · C6·W1 시간 실측 | 메인(단계 3 병합 뒤): `tests/scenario/**` · `tests/integration/coding/test_engine_rig_sync.gd` · `presentation/app/debug/ui_tour.gd` · `docs/release/perf/**` · 그 밖 연결에 필요한 파일은 Queen 지정 |
| 5 | 반박 검토 2명 | **R-α 정확성·계약·보안**: 평가 사슬 멱등(ST-5)·보상 규칙 1~10 경계·잠금 간주(U-DM-09)·저장 원자성·**훅 보안 D-008 ①~⑤ 우회 시도**(문법 견본 밖 우회·로드 시 정적 초기화·파사드 밖 호출·시간 초과)·R-8(module_id 문자열)·변형 정직성 · **R-β UI·3D·판별력·IP**: 화면 9종·튜토리얼 흐름·일부러 고장 낸 변이·창 모드·접근성·독자 IP(허브 소품·월드맵·보상 화면)·UX-H 대리 점검 | 읽기 전용 |
| 6 | 수정 라운드 + 정본 반영 | 검토 지적 + 메모의 "정본 변경 요청" → ARCH·DM·MS·UI_UX·GD·TEST_PLAN·PERFORMANCE_PLAN · 타임아웃 = 실측 × 5 | worktree |
| 7 | Queen + 사용자 | 커밋된 깨끗한 트리 `run_ci.sh --phase 4 --windowed` → `evidence/P4/` → PHASE4_REPORT(변형 표·미구현 표·Mock/실제·사람 확인 대기·판정 불가 기준 이름 지정 승인 요청) | — |

### C.2 공유 파일 소유자 (단계마다 한 명)

| 파일 | 단계 1 | 단계 2 | 단계 3 | 단계 4 |
|---|---|---|---|---|
| `presentation/app/composition/composition_root.gd` | S | A(그 밖은 메모로 요청) | G | I |
| `presentation/app/scene_manager.gd` | — | — | G | I |
| `core/application/game/game_manager.gd` | — | A | G | I |
| `presentation/ui/ui_manager.gd` | — | — | U | I |
| `core/data/assets/asset_keys.json` | — | W | H | I |
| `presentation/{procedural,characters}/**` | — | W | H | I |
| `modules/adventure_island/{scenes,scripts}/**` | — | W(scenes) | H | I |
| `modules/adventure_island/{manifest,world,stages,locales}` | — | C | C | C(I가 요청) |
| `core/data/modules/module_script_rules.json` | S | K | K | I |
| `core/domain/stage/stage_definition.gd` | S | M(G7 규칙 — 접근자 불변) | M | I |
| `tests/support/test_services.gd` 등 기존 대역 | S | A | G | I |
| 로캘 카탈로그(Core) | — | — | ui·settings·parent·save·brand = U / puzzle·editor·coding·reward·mission = R / explore = H | I |

- **Core 로캘은 파일을 나눠 충돌을 피한다**: 같은 `core` 네임스페이스라도 파일 단위로 읽으므로(`core/infrastructure/data/core_data_loader.gd:44` `list_catalog_files`) 새 화면 문장은 `reward.json`·`mission.json`·`explore.json` 같은 새 파일에 둔다.
- `adventure_island` 문자열은 core·presentation에 쓰지 못한다(R-8 — LC-T08). W1 전용 배치·연출은 모듈 데이터·모듈 스크립트·tools·tests에만.

### C.3 의존 순서 · 임계 경로

```text
단계 0(계약) → 단계 1 S(데이터·값 객체·추상 훅·접근자)
   ├─ A(평가 사슬·진행·미션) ──────────────┐
   ├─ M(검증기 FULL·CLI·풀이 가능성) ───────┼─ (단계 3까지 계속) ─┐
   ├─ K(보안 스캐너·probe) ── M의 G10 연결 ─┘                     │
   ├─ C(콘텐츠·엔진 재대조) ─── [M 병합 뒤 main 병합] ────────────┤
   ├─ W(허브 씬·소품) ───────────────┐                           │
   └─ D(도구·봇·벤치)                │                           │
단계 3: H(허브·훅·컷신) ← W·S │ U(메뉴) ← A │ R(퍼즐 위) ← A │ G(흐름) ← A·H 경계
단계 4: I — SCN-04(창) · C5/C7 FULL · 변형 원형 재실행 · 측정  ← 모두
단계 5 R-α/R-β → 6 수정 → 7 게이트
```

- **임계 경로**: `S → M(검증기 FULL·StageSolutionChecker·CLI) → [C 병합] → I(C5·C7 판정·SCN-04)` — M이 P4에서 가장 큰 덩어리(모듈 시험 다수 + CLI + 결정성). 두 번째 줄: `S → A → G·H(허브 경로 + 오프닝 컷신) → I(SCN-04 창)`.
- 완화: ① 보안(K)을 M에서 떼어 병렬화(파일 경계는 스캐너 시그니처 — D-1 #6) ② M은 단계 3까지 계속 ③ C는 단계 2 첫날 엔진 재대조로 콘텐츠 위험을 앞당김 ④ W1 모듈을 main에 넣는 시점을 CLI 병합 뒤로(E-13).
- 작업자 수: 구현 12(S·A·M·K·C·W·D·H·U·R·G·I) + 반박 검토 2. 동시 최대 = 단계 2의 6명(A·M·K·C·W·D).

---

## D. 단계 0 계약 목록 · 정본 엇갈림

### D-1. 병렬 전에 고정할 계약 (ARCHITECTURE §13.1 "Phase 착수 계약" — P4 정본 자리 = ARCHITECTURE §5.12 · MODULE_SYSTEM §5 + 신설 절 권장)

1. **domain/progression 시그니처 스텁**(필드·`from_dict`/`to_dict`, 본문 `not_implemented`): `UnlockSpec`(mode·requires — DATA_MODEL §8.4) · `UnlockCondition.from_dict` · `UnlockContext`(progress·registry) · `UnlockEvaluator.evaluate(spec, context) -> UnlockStatus` · **`RewardInput`(새 값 객체)** + `RewardCalculator.calculate(input: RewardInput) -> RewardGrant`(ARCHITECTURE §6.5의 4인수로는 규칙 5·6·8·9·10 입력이 모자람 — #7) · `RewardGrant` 필드 전부(DATA_MODEL §11.1 표) · `RewardTable`(rewards.json) · `XpTable`(`level_for(xp)`·`reward_for(level)`·`title_key_for`) · `CosmeticDefinition`·`AchievementDefinition`(필드만 — 내용 P6) · `StarRater.rate(stage, result) -> int`(불변).
2. **StageDefinition 읽기 접근자(더하기만)**: `par_blocks()`·`par_commands() -> Variant(int|null)`·`star_rules() -> Dictionary`·`stage_rewards()`·`tutorial_steps()`·`presentation()`·`reference_solutions()`. 지금은 원본 `_source`만 보관(`stage_definition.gd:17-31`) — StarRater·보상·코치 마크·미션 카드가 같은 값을 읽게 한다.
3. **application 서비스 공개 API**(ARCHITECTURE §5.14.1이 "범위 밖"으로 남긴 MissionService·ProgressionService — 신설 5.14.10절 권장):
   - `ProgressionService`: `apply_success(stage, result, grant) -> Array[ProgressChange]` · `record_attempt(stage, result)`(실패·stats) · `set_nickname(nick) -> Result` · `mark_world_entered(world_id) -> bool`(첫 진입이면 true — 컷신 트리거) · `mark_seen(kind, id)`(seen_blocks·seen_tips·tutorial_done) · `learning_progress(world_id) -> Dictionary`(REQ-PROC-143) · `profile_summary()`(코인·XP·레벨 — HUD·보상 화면용; 꾸미기 부분은 P6).
   - `MissionService`: `get_offer(npc_id) -> MissionOffer`(null = 잡담만) · `npc_indicator(npc_id) -> StringName`(&"new"|&"in_progress"|&"done"|&"none") · `accept(mission_id) -> Result` · `mark_intro_seen(mission_id)` · `on_stage_completed(stage_id) -> MissionProgressResult` · `mission_for_stage(stage_id)` · `next_stage_in_mission(stage_id) -> StringName` · `hub_anchor_for_stage(stage_id) -> StringName`. 값 객체 `MissionOffer`(mission_id·npc_id·state·next_stage_id·title_key·intro_keys·outro_keys·goal 요약·reward preview).
   - `StageOutcomeService`(Q-P4-1): `_init(…)` · `conclude(session, report) -> Dictionary{result, grant}` — StageManager가 만들고 `stage_evaluated` 신호는 StageManager에 그대로.
4. **표현 경계 스텁**: `module_hooks` 추상 3종·파사드 3종·뷰 2종(ARCHITECTURE §5.12.1·.2 그대로) · `HookHost`(`setup`·`run_hub_entered`·`run_cutscene`·`run_dialogue_line`·`release_all`·`cutscene_finished`) · `ModuleScriptLoader.instantiate` · 화면 스텁 `.tscn/.gd`(정본 `setup(services, args)`) — `world_map {}` · `stage_select {world_id}` · `mission_panel {offer, mode: &"offer"|&"review", stage_id}` · `reward {stage_id}`(값은 `GameManager.get_last_result/grant`) · `first_run {}` · 탐험 HUD `{world_id}` · `dialogue {npc_id, line_keys, mission_id}` · `cutscene {world_id, script_id, context}` · 퍼즐 위 `coach`·`new_block_card`. WorldHubController args 추가: `world_id`·`anchor`·`hook_host`·`world`(WorldDefinition). 화면 ID 표(UI_UX_SPEC §2.1) 확정(#22).
5. **검증기 경계**: ModuleValidator 생성자에 `core_catalogs: CoreCatalogIndex`·`script_rules: ModuleScriptRules`·`solutions: StageSolutionChecker`(MODULE_SYSTEM §5.2 — P1 코드는 빠짐 `module_validator.gd:29-32`, AD-4 계약 변경 기록) · `ScriptSourceScanner.scan(text, rules) -> Array[SchemaIssue]` · `SceneTextScanner.scan(path, text, rules) -> Array[SchemaIssue]` · `StageSolutionChecker.check(stage, runner) -> Array[ModuleIssue]`(MODULE_SYSTEM §3.7) · `GodotModuleProbe`(ModuleProbePort 그대로).
6. **Core 데이터 파일 뼈대**: `rewards.json`·`xp_levels.json`·`presets.json`·`module_script_rules.json`·`learning/categories.json`(스키마 이름은 이미 `core_info.gd:8-12`에 있음).
7. **정본 정정(계약 먼저)** — 아래 D-2 표의 "권장 해결"을 각 문서 변경 이력 줄과 함께.

### D-2. 정본끼리 · 정본↔코드 엇갈림

| # | 엇갈림 | 근거 | 권장 해결 |
|---|---|---|---|
| 1 | **모듈 검증 CLI의 Phase**: ARCHITECTURE §13 P5 행 "모듈 검증 CLI 완성(FULL 프로필)" ↔ CI는 P4부터 필수 | ARCHITECTURE §13 P5 행 ↔ `tools/ci/judge_ci.py:31,379-386` · TEST_PLAN §4.1(`:704`) · D-041 | ARCHITECTURE §13 P4 행에 "모듈 검증 CLI(FULL — W1)·StageSolutionChecker·보안 G10" 추가, P5 행은 "4모듈 세트·독립성·플러그 리허설"로 |
| 2 | **Script Hook P4 범위**: ARCHITECTURE §13 P4 행 "허브 연출 훅부터" ↔ D-072 OD-25 3종 + UI_UX_SPEC §2.1 #20 "P4(오프닝)" + WF-01(P4) — W1은 `presentation_hook null`, `intro_cutscene "opening"`(AI:93-94) | ARCHITECTURE §13 · BRIEF D-072 · AI:197 | P4 = 3종 기반 전부 + **cutscene 실사용**(오프닝), hub_presentation·npc_dialogue는 견본 모듈로 시험. ARCH 행 정정(Q-P4-6) |
| 3 | **컷신 훅이 없거나 실패할 때**: ARCHITECTURE §5.12.4 상자 "키 `.1`부터 차례로 그림 카드 위 자막"(DM-GD-14 수용) ↔ UI_UX_SPEC §2.4 표 "컷신 없이 바로 허브" + U-UX-20 미결정 | ARCHITECTURE §5.12.4 · DATA_MODEL §3.2(`:249`) ↔ UI_UX_SPEC §2.4·§12.1 U-UX-20 | ARCH 쪽 채택(Core 기본 카드 + 자막), UI_UX_SPEC §2.4·U-UX-20을 "해소"로. 대체는 실패 경로 전용 |
| 4 | **보호자 공간 Phase**: UI_UX_SPEC #17·WF-11·§11.5 P6 행 = P6 ↔ OD-22 "필요한 시점 Phase 4 전(설정·보호자 화면)" · P4 게이트 ② 목록에 UX-H14(보호자 공간) | UI_UX_SPEC §2.1·§11.1·§11.5 · OPEN_DECISIONS OD-22 · `main_menu_screen.gd:7` | P6 유지, P4 UX-H14 = "해당 없음(P6 화면)" 명기(Q-P4-4) |
| 5 | **튜토리얼 Phase**: ARCHITECTURE §13 P6 행 "튜토리얼(stage tutorial)" ↔ GAME_DESIGN §8.4(s01 코치 마크, H1 "첫 Run 3분" P4 목표) · UI_UX_SPEC §2.4 6단계 · PHASE3_REPORT §7(새 블록 카드·첫 코치 말풍선 P4) | ARCHITECTURE §13 · GAME_DESIGN §8.4·§11.3 H1 | P4 = W1 `tutorial[]` 진행 + 새 블록 카드 + 첫 코치 말풍선, P6 = 다시 보기·다듬기. ARCH 행 정정(Q-P4-5) |
| 6 | **RewardCalculator 시그니처**: ARCHITECTURE §6.5 `calculate(result, previous_best, rewards, core_defaults)` ↔ DATA_MODEL §11.1 규칙 5(미션·월드 처음 완료) · 6(업적) · 8(코인 엔티티 기록) · 9(끈기 = attempts·completed) · 10(레벨 표) | ARCHITECTURE §6.5 ↔ DATA_MODEL §11.1 | 값 객체 `RewardInput` 한 개(D-1 #1) — ARCHITECTURE §6.5 다이어그램 정정 |
| 7 | **UnlockSpec 클래스 없음**: DATA_MODEL §14 "`UnlockSpec`은 `core/domain/progression/`" · MODULE_SYSTEM §5.5 `evaluate(spec: UnlockSpec, …)` ↔ 코드는 모두 원본 Dictionary | DATA_MODEL §14 ↔ `mission_definition.gd:15`, `world_definition.gd:24`, `stage_definition.gd:25` | `UnlockSpec.from_dict` 추가, 정의 클래스의 Dictionary 필드는 P1 계약 그대로(평가 때 변환) |
| 8 | **presets.json 정본 ↔ 코드 하드코딩**: DATA_MODEL §1.1·§7.12·MODULE_SYSTEM §3.6.3 "런타임 정본 = presets.json" ↔ 파일 없음, 보드 카메라 값은 `presentation/camera/camera_tuning.gd:93-100` 상수 | DATA_MODEL §7.12 ↔ `camera_tuning.gd:93-100` | presets.json = 이름 목록(board_camera·hub_camera·tile_style·map_anchor·tutorial_targets·emote), 수치는 camera_tuning 유지 + 이름 집합 일치 시험(Q-P4-12) |
| 9 | **진행 쓰기 주체 공백**: SM-3 "SaveData를 고치는 건 application 서비스뿐" ↔ 별명(OD-21)·`first_entered_at`(UI_UX_SPEC §2.4 "재생을 시작할 때")·`ui_state.seen_blocks`·`tutorial_done`·미션 `intro_seen`을 쓸 API 없음, `finish_first_run()` 인수 없음 | ARCHITECTURE §5.14.7 SM-3 ↔ SaveManager 공개 함수 목록 · `game_manager.gd:170` | ProgressionService·MissionService에 D-1 #3 메서드. HookHost·화면은 이 API로만 |
| 10 | **허브 NPC 출처**: P2 = `NpcAnchors` 아래 마커 이름 → snake_case `npc_id` + 마커 메타 `rig`·`appearance` ↔ DATA_MODEL §8.2.2·§8.3 = world.json `npcs[].hub_anchor`·`rig`·`appearance`, `npc_id`는 NsId(`adventure_island.npc_lumi`) | `world_hub_controller.gd:9-10,380-398` · `explore_test_hub.gd:20` ↔ DATA_MODEL §8.3 | 모듈 허브 = world.json NpcDefinition 우선(`hub_anchor` 이름으로 마커 찾기, 그룹 무관), 마커 메타는 시험 허브 대체로만 |
| 11 | **HubSpec에 복귀·낙하 마커 없음**: 컨트롤러는 `RecoveryPoints/*`·`FallLimit`을 읽음(섬 밖 낙하 "구름 퐁" D-051) ↔ DATA_MODEL §8.2.2는 `player_spawn`·NPC·게시판·state_props만 | `world_hub_controller.gd:27-29,368-377` ↔ DATA_MODEL §8.2.2 · AI §3 마커 표 | 고정 이름 규약(`RecoveryPoints`·`FallLimit` — 없으면 기본값)을 DATA_MODEL §8.2.2에 적고 W1 씬에 넣음 |
| 12 | **모듈 허브 씬에 절차 아트를 넣는 규약 없음**: ADR-0010 결정 1 "모듈은 키 또는 자기 assets/로 참조" · 모듈 씬 스크립트 금지(D-030)·`groups=` 금지(MODULE_SYSTEM §3.6.2a — 품질 밀도 그룹 `boko_prop` 못 씀) · R-8 ↔ P2 시험 허브는 Core 스크립트로 생성 | ADR-0010 · MODULE_SYSTEM §3.6.2a · `explore_test_hub.gd:1-3` | Q-P4-3 |
| 13 | **W2 해금 조건 기본값**: GAME_DESIGN §7.1 `stage_completed adventure_island.s10` ↔ MODULE_SYSTEM §2.2 표 "기본안 `world_completed: adventure_island`" | GAME_DESIGN §7.1 ↔ MODULE_SYSTEM §2.2 | MODULE_SYSTEM §2.2를 GAME_DESIGN으로 정정(P5 데이터지만 P4 RW-T16·SCN-04가 기대) |
| 14 | **CT-T07 이름 ↔ W2 해금 = s10 하나**: "특정 스테이지 하나에 묶이지 않는다" ↔ GAME_DESIGN §7.1 v0.3 결정(s10 단일) | `TEST_PLAN.md:608` ↔ GAME_DESIGN §7.1 | TEST_PLAN CT-T07 문구를 "표 `unlock_rule`과 같음 · 도전 스테이지 참조 0"으로(P4-PA 전달) |
| 15 | **P4에 W2가 없는데 "W2 열림"을 기대**: SCN-04 "월드 완료·W2 열림", RW-T16 "`robo_factory` world.json 해금 조건", CT-T08 "출시 4개 월드 모두 표에" | `TEST_PLAN.md:591` · §3.2 RW-T16 · CT-T08 | 견본 W2 모듈(변형, 원형 P5) 또는 `RewardGrant.unlocked.worlds` 대신 저장 기록 확인으로 — P4-PA가 변형 표에 |
| 16 | **RW-T14 조건부 표기**: TEST_PLAN §3.2 "(조건부 — DM-GD-02 채택 시)"·U-TP-11 ↔ `tools/ci/extract_planned_tests.py:41` CONDITIONAL에 없음(필수) · DATA_MODEL §11.1 규칙 8 "반영됨" | TEST_PLAN §3.2 ↔ 추출기 | DM-GD-02는 반영된 규칙 → TEST_PLAN 문구에서 "조건부" 삭제(P4-PA). RW-T08은 G-3 |
| 17 | **ModuleValidator 생성자**: MODULE_SYSTEM §5.2 `core_catalogs`·`script_rules`·`solutions` ↔ P1 생성자에 없음 | MODULE_SYSTEM §5.2 ↔ `module_validator.gd:29-32` | 단계 0에서 생성자 변경을 계약 변경(AD-4)으로 기록, 조립 루트·시험 대역 동시 수정 |
| 18 | **새 블록 카드 문장 출처**: GAME_DESIGN §8.3 ③ "카드 문장 = 블록 `description_key`" ↔ W1·GAME_DESIGN §7.5 스테이지 맥락 문장("보석은 손으로 꺼내야 해!"), 스테이지 JSON에 키 없음 | GAME_DESIGN §8.3·§7.5 · AI:280·628 | Q-P4-17 |
| 19 | **U-AR-23**(StageManager.check_open이 런타임 unavailable을 못 봄 — "P4 재검토") | ARCHITECTURE §15 U-AR-23 · `stage_manager.gd:10-12` | 분담 유지(생성자 불변): 스테이지 선택 화면은 `WorldManager.check_enter`도 본다, GameManager T7은 이미 확인(`game_manager.gd:519`). ARCHITECTURE §15 "해소" |
| 20 | **U-AR-18**(StageManager 의존 9개 + 평가 사슬) | ARCHITECTURE §15 U-AR-18 | Q-P4-1 |
| 21 | **이름 충돌**: UI_UX_SPEC §2.1 #14 화면 ID `hub`(탐험 HUD, 씬 `explore_hud.tscn`) ↔ `Route.Kind.HUB`·`GameState.Flow.HUB`(허브 3D 장면) | UI_UX_SPEC §2.1 · `core/application/game/game_state.gd:4` | 화면 ID를 `explore_hud`로(정본 한 줄) |
| 22 | **꾸미기·업적 의존**: W1 world.json `rewards.world_complete.items [cos_hat_leaf]`·`achievements [ach_world_complete]`(AI:163-173) + DATA_MODEL §11.1 규칙 6·7 ↔ 꾸미기·업적 화면·카탈로그 = P6 | AI:163-173 · ARCHITECTURE §13 P6 | Q-P4-10 |
| 23 | **컷신 배우 탱글이**: 컷신 파사드 `play_actor_state(actor, …)`의 actor = `&"boko"` 또는 npc_id — 탱글이는 world.json `npcs`에 없음(카메오), `hub_anchor`는 필수 필드라 npcs에 넣으면 허브에 상시 선다 | ARCHITECTURE §5.12.2 · AI:141,205 · DATA_MODEL §8.3 | Q-P4-18 |

---

## E. 위험

1. **범위·임계 경로** — 원문 P4 목표 8 + 검증기 FULL·CLI·보안 + 콘텐츠 12 + 화면 9종(월드맵·스테이지 선택·미션 패널·보상·첫 실행·탐험 HUD·대화·컷신·설정 P4) + 훅 기반. P3보다 넓다. 임계 경로 = S → M → (C 병합) → I. 완화: C.3.
2. **콘텐츠 ↔ 엔진 불일치** — 기준선은 Python 시뮬레이터(11-28 규칙)이고 P3 엔진은 그 뒤 세부가 바뀌었을 수 있다(경고 처리·명령 수 셈 — AI:2273-2294 R1~R20). 30개 중 어긋나면 par·별·힌트·문장까지 연쇄 수정. 완화: C 첫날 재대조, 어긋남 = 엔진 결함인지 콘텐츠인지 Queen이 가름(정본 = CODING_ENGINE §8).
3. **허브 제작 방식 미정**(D-2 #12) — 모듈 씬은 스크립트·`groups=`·Area3D·Timer 금지, Core 코드는 `adventure_island` 금지(R-8). 방식이 늦게 정해지면 W·H가 멈춘다. 완화: 단계 0에서 Q-P4-3 결정.
4. **스크립트 훅 보안(D-008 ①~⑤)** — ① builtin만(ModuleScriptLoader 첫 줄) ② manifest 선언(S-2) ③ 모듈 안 경로(S-3·경로 탈출) ④ 훅 기반 상속(S-5 — **`load()`만 해도 정적 초기화가 돈다**(BRIEF §8 B2): 부팅 텍스트 검사 S-4가 로드보다 먼저여야 하고, C0b `pre_import_check`가 `--import`보다 먼저) ⑤ 파사드만(H-5 사용량·H-6 50/500 ms·S-9 오류 수). GDScript에는 샌드박스가 없어 **S-4 문법 부분집합 스캐너의 빈틈 = 실제 코드 실행**. 완화: 통과·거부 견본 쌍(MT-190) 확장, R-α에 우회 시도 전담, `modules/*/scripts/**` 변경은 Core 담당 승인(MODULE_SYSTEM H-2). 오프닝 컷신을 `while`·`await` 없이 `schedule` 사슬로 써야 해서 작성 난이도가 있다.
5. **저장 마이그레이션** — 저장 v1 스키마에 P4 필드가 이미 있어(`save_data.gd:255-276`) 스키마 변경·마이그레이션은 **필요 없을 것**(DATA_MODEL M-1: 선택 필드 추가는 버전 불변). 위험은 내용 쪽: ① P1~P3 개발 저장에 견본 모듈(`engine_lab.*`) 기록·시험 허브 `last_location`이 남아 있을 수 있음 → SV-3 "주인 없는 기록" 처리·이어하기 대체 경로(월드맵) 확인 ② `progress.worlds.*.unlocked`(SV-4) 기록이 없던 저장에서 UnlockEvaluator가 계산으로 열어야 함 ③ 별명 `NICKNAME_MAX_LENGTH 12`(`save_data.gd:15`)·개인정보 로그 금지(ADR-0028). 완화: `tests/fixtures/saves/v1/`에 "P3 모양" 견본 추가(P4-PA).
6. **성능** — W1 허브(48×48 m, 소품 다수)가 시험 허브(40×40)보다 크다. U-AR-26(허브마다 절차 메시 다시 생성, 첫 진입 끊김 약 240 ms)이 `world_enter_ms` 첫 측정에 드러날 수 있음 — ARCHITECTURE §15 U-AR-26 "P4에 영향이 보이면 앞당김". 3D 월드맵·퍼즐 backdrop 추가 비용. 기준 기기(Windows) 측정은 사람 몫.
7. **창 모드** — W1 타임아웃 1,200 s(지금 171 s). P4에서 UX-A03 원형(화면 19종 × 실제 스테이지)·SCN-04 창 1회(12 스테이지 자동 진행)·새 화면 창 시험이 더해진다. C6(2,400 s)도 모듈 시험·SOLVE 12·IT-SM으로 늘어남. 화면 잠김이면 창 시험이 못 그림(D-069). 완화: I가 실측 × 5로 재설정(단계 6).
8. **독자 IP** — 허브 소품·월드맵·보상 화면·코치 마크가 참고 서비스 구도와 닮을 위험(REQ-BRAND-016·017), P3에서 넘어온 UX-H12 블록 범주 색 지적. R-β 점검 항목.
9. **사람 몫** — REQ-PROC-141의 **MAN-P4-01(사람 1회 수동 플레이)**, REQ-PROC-144 ② **작성자 아닌 리뷰어의 UX-H01~H14**, ③ 어린이 확인(OD-23 — 판정 불가), REQ-PROC-143 ② 개념 퀴즈(미실시), 대사 약 280개 문구 톤, 아트 리뷰 체크리스트, Windows 측정. 사용자는 PC를 직접 조작할 수 없다(D-052) → 자동 대리 점검으로 객관 부분만 확인하고 나머지는 "사람 확인 대기" → **게이트에서 기준 이름 지정 승인 없이는 141·144가 통과로 바뀌지 않는다**(G-4).
10. **계약 변경 연쇄** — ModuleValidator 생성자(D-2 #17), SCREEN_ROUTES에 HUB·WORLD_MAP 추가 → 일시정지 메뉴 항목이 자동으로 나타남(`pause_menu.gd:4-7`) → ES-T03·T10 등 P3 변형 시험의 기대가 바뀜. 화면 ID를 UIManager에 등록하는 순간 `first_run` push 경로가 켜짐(`scene_manager.gd:254-255`). 완화: 등록은 단계 3 소유자가 시험과 같은 커밋에서.
11. **문구 양·제한** — en 약 120 새 문장, ko 공백 약 30, 말풍선 ≤ 40자 규칙(i18n_check·UX-A07). 이름(OD-08 미결정 — G-2)이 바뀌면 대사 재작성.
12. **R-8 유혹** — W1 전용 배치·연출을 Core·presentation 코드에 쓰고 싶어진다(시험 허브 선례). 계층 검사가 잡지만 늦게 잡으면 재작업.
13. **CI 판정 전환 순서** — `modules/` 아래 모듈이 1개라도 생기면 M1~M7·S1이 즉시 필수가 된다(`judge_ci.py:379-386`). C가 W1을 M(CLI)보다 먼저 main에 넣으면 main CI가 FAIL. 병합 순서 M → C.
14. **내보낸 빌드 uid**(U-MS-18 미실측) — 틀리면 릴리스 부팅이 모든 모듈을 격리. P4 첫 내보내기에서 확인.
15. **P5 경계** — P4가 Core를 많이 바꾸므로, P5 "Core diff = 0"(ARCHITECTURE §13 P5) 전에 W2~W4가 쓸 Core 기능(꾸미기·업적 정의 처리 등)을 P4에서 어디까지 만들지가 P5 판정에 영향(Q-P4-10).

---

## F. Queen 결정 질문 (Q-P4-n)

| ID | 질문 | 권장안 | 근거 |
|---|---|---|---|
| Q-P4-1 | **U-AR-18** — 평가·보상·저장 사슬(ST-1·ST-5)을 `StageOutcomeService`로 뗄까? | **뗀다.** `core/application/stage/stage_outcome_service.gd`(RefCounted). StageManager가 생성자에 이미 받는 의존(`progression`·`missions`·`save`·`events`·`clock`)으로 **자기가 만든다**(StageSession을 만드는 것과 같은 방식) → StageManager 생성자·`stage_evaluated` 신호 **불변**, 사슬은 단독 시험 가능, 단계 2에서 A가 사슬을, 단계 3 G가 StageManager 흐름을 나눠 가질 수 있다 | ARCHITECTURE §15 U-AR-18 · §5.14.5 ST-1 · `stage_manager.gd:38-50`(생성자에 이미 progression·missions) |
| Q-P4-2 | U-AR-23 — StageManager에 WorldManager 의존을 더할까? | **더하지 않는다**(분담 유지, ARCHITECTURE §15 해소 기록) | `game_manager.gd:519-530` 런타임 확인이 이미 있음 · 생성자 변경 비용 |
| Q-P4-3 | **모듈 허브 씬의 절차 아트 방식**(스크립트 없는 씬 + R-8) | **(b) 데이터 규약**: HubSpec에 선택 필드 `props: [{marker, asset: core.mesh.*, variant, collide}]`(스키마 버전 불변 — DATA_MODEL M-1) → Core 배치기가 마커에 절차 메시·MultiMesh·충돌·품질 그룹(`boko_prop`)을 붙인다. 섬 바닥 같은 유일한 지형은 (a) `tools/development/` 굽기 도구로 `.tres` ArrayMesh를 만들어 씬에 넣는다. 대안 (a)만 = 품질 밀도 조절 불가(`groups=` 금지)·팔레트 변경 때 재굽기, (c) Core 스크립트 허브 = R-8·D-030 위반 | ADR-0010 결정 1 · MODULE_SYSTEM §3.6.2a · `explore_test_hub.gd:7-12`(품질 그룹 사용) |
| Q-P4-4 | 보호자 공간 화면을 P4에 넣을까? | **P6 유지.** P4 = 일시정지 "👪 어른과 함께" 상자(WF-10 P4)만. P4 게이트 ②의 UX-H14는 "해당 없음(P6 화면)"으로 기록 | UI_UX_SPEC §11.5 P6 행("새 화면 포함: … 보호자 공간") · OD-22는 설계 결정(시점 표기는 "결정 필요 시점") |
| Q-P4-5 | 튜토리얼(코치 마크)·새 블록 카드·첫 코치 말풍선을 P4에? | **P4 = W1 `tutorial[]` 진행(`advance_on` 4종)·코치 마크(`highlight.ui` = presets `tutorial_targets`)·새 블록 카드·한 단계 첫 코치 말풍선.** P6 = 다시 보기(배움 노트)·연출 다듬기. ARCHITECTURE §13 P6 행을 "튜토리얼 다듬기"로 정정 | GAME_DESIGN §8.4(첫 Run ≤ 3분 — P4 목표 H1) · PHASE3_REPORT §7 · s01·s02는 `kind: tutorial` |
| Q-P4-6 | Script Hook을 P4에서 어디까지? | 3종 **기반 전부**(추상·파사드·HookHost·로더·정적 검사·견본 모듈 시험) + W1 **cutscene(opening) 실사용**. `hub_presentation`은 W1이 null이라 견본 모듈로만, `npc_dialogue` 실사용은 P6 | D-072 OD-25 · AI:93-94,197 · WF-04 |
| Q-P4-7 | 모듈 검증 CLI·FULL·StageSolutionChecker·보안 G10을 모두 P4에? | **모두 P4**(CI가 이미 P4부터 필수). P5는 4모듈 세트·독립성·플러그 리허설. ARCHITECTURE §13 정정(D-2 #1). M·K로 나눠 병렬화 | `judge_ci.py:31` · TEST_PLAN §2.4(MT 구현 P4 / 게이트 P5) |
| Q-P4-8 | 월드맵 표현(U-UX-09) — 3D 섬 전경 vs 2D 지도, 그리고 등록 월드가 1개일 때 | **3D 절차 섬**(메뉴 배경 `menu_backdrop`·`island_chunk` 재사용) + **등록 월드만 그린다**(미등록 W2~W4 자리 표시 없음 — "섬 개수에 고정되지 않는 월드맵", MODULE_SYSTEM §14.4). W1 완료 후 "새 섬이 열렸어!"는 등록된 다음 월드가 있을 때만. 성능은 BENCH 기록 | UI_UX_SPEC U-UX-09 · MODULE_SYSTEM §10.2 전제 |
| Q-P4-9 | 컷신 대체 동작(D-2 #3) | ARCHITECTURE §5.12.4 채택, UI_UX_SPEC §2.4·U-UX-20 정정 | DATA_MODEL §3.2 수용(2026-11-29) |
| Q-P4-10 | 꾸미기·업적의 P4 범위(W1 월드 완료가 `cos_hat_leaf`·`ach_world_complete`를 줌) | P4 = `CosmeticDefinition`·`AchievementDefinition` **파싱·검증 + 모듈 정의분 지급 기록**(`inventory.cosmetics_owned`·`achievements` 저장, RewardGrant `items`·`achievements`), 보상 화면은 아이콘 카드만. Core 카탈로그(꾸미기 23·업적 24)·상점·장착·업적 토스트 = P6. → P5 "Core diff 0"을 위해 모듈 쪽 처리 경로는 P4에서 완성 | DATA_MODEL §11.1 규칙 6·7 · WF-09 · ARCHITECTURE §13 P5 |
| Q-P4-11 | W1 음악·앰비언스 파일 | P4 world.json `theme.music`·`ambience` = **null**, 보고서 "미구현(P6 소리)" 표. 임시 CC0 곡을 넣지 않는다(임시 구현을 완료처럼 보이게 하지 않음) | OD-10("소리: Phase 6 전") · 원문 §16-5 |
| Q-P4-12 | presets.json 정본화(D-2 #8) | 이름 목록 파일 + 수치는 코드 유지 + 이름 일치 시험 | MODULE_SYSTEM §3.6.3 |
| Q-P4-13 | U-MS-19(어휘 문제 기록 상한)·U-MS-20(모듈 바이너리 씬) | U-MS-19: 파일당 200개 + "나머지 n개 생략" 경고 1줄. U-MS-20: builtin = 경고·external = 거부(정본 제안대로), W1은 텍스트 씬만 | MODULE_SYSTEM §14.1 |
| Q-P4-14 | 작업자·병렬도(C절 12명, 단계 2 동시 6명) — 보안(K)을 검증기(M)에서 떼는 것 | 뗀다(임계 경로 단축 + 보안 집중 검토). 파일 경계 = 스캐너 시그니처(D-1 #5) | C.3 |
| Q-P4-15 | W1 모듈을 main에 넣는 시점(E-13) | P4-M CLI 병합 **뒤**(같은 날 연속 병합). 그 전 C는 작업 가지·임시 견본 경로에서 검증 | `judge_ci.py:379-386` |
| Q-P4-16 | Q-W1-06 — s02 튜토리얼 t1(일부러 못 가는 실행) 때 실패 패널 대신 코치 마크? | **코치 마크**(튜토리얼 단계가 `run_finished`를 기다리는 동안은 실패 패널을 띄우지 않음) — GAME_DESIGN §8.4 3:10 행 그대로, UI_UX_SPEC에 규칙 한 줄 | AI:2307 · GAME_DESIGN §8.4 |
| Q-P4-17 | 새 블록 카드 문장 출처(D-2 #18) | 기본 = Core 블록 `description_key`(해요체 설명), 스테이지 맥락 문장은 **선택 키 규약** `<module>.stage.<local>.new_block`(있으면 우선 — 필드 추가 없음, DATA_MODEL §3.2 키 영역에 한 줄) | GAME_DESIGN §8.3 ③ · DM-GD-14와 같은 "키 규약" 방식 |
| Q-P4-18 | 탱글이(컷신 배우) 표현(D-2 #23) | `hub_anchor`가 **필수**(DATA_MODEL §8.3, `npc_definition.gd:44`)라 world.json `npcs`에 넣으면 허브에 상시 서 버린다 → **CutsceneFacade의 actor 해석을 넓힌다**: `&"boko"` · npc_id · **Core 리그 키 `core.rig.*`(컷신 동안만 Core가 만들고 끝나면 지움)** — 데이터 변경 없음, ARCHITECTURE §5.12.2 주석 한 줄. 대안(npcs에 넣고 "허브 표시 안 함" 선택 필드 추가)은 스키마 더하기가 필요 | ARCHITECTURE §5.12.2 `play_actor_state(actor…)` · AI:141,242 |

---

## G. 사용자 결정이 필요한 것

OD-18·19·21·22·24·25는 D-072로 결정됨. 남은 것을 OPEN_DECISIONS §0.2 "필요한 시점" 열과 결정 칸으로 대조했다.

| # | 항목 | 왜 지금 | 권장안 | 근거 |
|---|---|---|---|---|
| G-1 | **OD-11 섬 탐험 마우스 클릭 이동** | 필요한 시점 "Phase 2 전(**늦어도 Phase 4**)", 결정 칸 **비어 있음**. 무응답 = 키보드만(클릭 이동은 원문 요구 아님 — 축소 아님) | **(1) 넣음(Could)** — 8~9세 마우스 사용자. 단 P4 범위가 커서 "P4 후반 여유 시, 아니면 P6"로 시점 허락을 함께 받기 | OPEN_DECISIONS OD-11(`:244-256`) · UI_UX_SPEC U-UX-15 |
| G-2 | **OD-08 세계·월드·NPC 이름** | 필요한 시점 "Phase 4 전(세계·월드·NPC 이름)", 결정 칸 비어 있음(무응답 = 기본안). P4에서 대사 약 280개를 쓰기 시작하면 이름을 바꿀 때 재작성 | **(1) 모두 승인**(블록바람 군도·보코·탱글이·루미·바우·솔 할머니·별항구) — 착수 때 한 줄 확인 | OD-08(`:205-216`) |
| G-3 | **RW-T08 끈기 보너스 채택**(원문에 없는 기능) | `tests/plan_decisions.json` `"RW-T08": "pending"`("값을 바꾸는 것은 사용자 결정 기록이 있을 때만"). 그런데 DATA_MODEL §11.1 규칙 9·`RewardGrant.xp_breakdown.persistence`·UI_UX_SPEC §6.12 "🌱 끈기 보너스 +5"·GAME_DESIGN §7.4가 이미 규칙으로 갖고 있다 | **채택**(XP +5, 첫 성공 전 실패 ≥ 1, 스테이지당 1회). 원문 §8 "문제 해결 과정"을 별을 깎지 않고 보상하는 수단, 원문 축소 아님. 채택 안 하면 정본 3곳에서 지워야 함 | TEST_PLAN U-TP-11 · `extract_planned_tests.py:41` |
| G-4 | **사람만 할 수 있는 게이트 기준을 어떻게 할지**(D-052: 사용자가 PC를 직접 조작할 수 없음) | REQ-PROC-141 = SCN-04 + **MAN-P4-01 사람 1회 수동 플레이** + FULL PASS · REQ-PROC-144 ② **작성자 아닌 리뷰어 UX-H01~H14** · ③ 어린이 확인 · REQ-PROC-143 ② 퀴즈(`TEST_PLAN.md:908-911`). 사람이 없으면 141·144 ②는 "판정 불가"로 남는다 | 착수 때 미리 알림: ① 객관 부분은 자동 대리 점검(창 모드 봇)으로 하고 기록 ② 사람 몫(MAN-P4-01 · UX-H 리뷰어 · 어린이 확인 ③ · 퀴즈 ②)은 "사람 확인 대기" 목록 ③ **게이트 때 기준 이름 지정 승인**(G-RULE-3·7)이 있어야 P5로 — D-072가 이미 144 ③·143 ②를 정했으므로, **141의 MAN-P4-01과 144 ②도 같은 방식**인지 확인받기(가족 등 다른 어른이 대신 할 수 있으면 그 일정) | TEST_PLAN §6.2·§7.4 · ADR-0023 · D-052 · D-072 |
| G-5 | (참고 — 지금 필요 없음) OD-26 엔딩(P5 전) · OD-27 제작 도구(P5 전) · OD-28 꾸미기·바람방울(P6 전) · OD-10 소리(P6 전) · OD-04·OD-09·OD-12(결정 칸 비어 있으나 무응답 기본안이 이미 적용 중) | — | 지금 묻지 않음. P4 착수 보고에 "무응답 기본안 적용 중" 한 줄 | OPEN_DECISIONS §0.2·§0.4 |

- 원문에 없는 기능 채택 여부는 G-1(클릭 이동)·G-3(끈기 보너스)이 해당한다. 그 밖에 P4 정본이 쓰는 원문 밖 기능(개발용 월드 런처 — OD-14 ⑥ 승인됨, 첫 진입 길 안내 반짝이 길 — UI_UX_SPEC 설계, 과정 격려 문구·탐험 일지 도장 — GAME_DESIGN U-DM-08 결정)은 이미 결정·승인 범위 안이다.
