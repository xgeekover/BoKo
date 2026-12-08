# Phase 4 단계 3 작업자 브리프 (Queen, 2026-12-08)

> 단계 3 작업자(P4-H · U · R · G)가 **작업 전에 끝까지** 읽는다. 공통 규칙·검증·보고 형식 = `PHASE4_STEP2_BRIEF.md` §2·§3(그대로 적용 — 메모 `PHASE4_NOTES_<글자>.md`, 커밋 신원·끝 두 줄, `run_ci.sh --phase 4` 한 번, 개인 경로 0). 계획 정본 = `PHASE4_PLAN.md`, 결정 = `docs/_shared/BRIEF.md` D-071~(특히 D-074~D-081). 이 브리프와 PLAN이 어긋나면 **이 브리프가 이긴다**.

## 1. 지금 main에 있는 것 (기준 커밋은 지시문에)

- 단계 0·1 계약·척추(P4-S) · 허브 생성기·`core.fx.*`·배치기 `presentation/explore/hub_props.gd`(P4-W) · 도구·자동 점검 틀·W2·창 그리기 지킴이(P4-D) · MT 오류 표 시험(P4-T) · **진행·평가 사슬 실제 구현**(P4-A — StarRater · RewardCalculator · UnlockEvaluator · ProgressionService · MissionService · StageOutcomeService, StageManager 연결) · **W1 모듈 `modules/adventure_island`**(P4-C — 스테이지 12 · ko·en · 마커만 있는 허브 자리 씬 · 아이콘 · 견본 W2 `tests/fixtures/modules/p4_w2/robo_factory`).
- 아직 없는 것: 모듈 검증 CLI·FULL(P4-M — 진행 중, `--phase 4`의 M1~M7·S1 fail은 그때까지 정상) · 보안 스캐너·probe 본문(P4-K — 진행 중, 지금 `ScriptSourceScanner.scan`은 스텁 = 빈 목록).
- 각 작업자의 이전 메모가 좋은 출발점이다: `PHASE4_NOTES_{S,A,C,W,D,T}.md`, W1 허브 배치 제안 `tests/unit/presentation/explore_props/w1_hub_proposal.json`.

## 2. 공통 주의 (단계 3 특유)

- **화면 등록·경로 추가가 기존 시험 기대를 바꾼다**: UIManager 화면 표에 새 화면 ID가 들어가거나 SceneManager에 HUB·WORLD_MAP 경로가 생기면 ① 첫 실행 화면 push 경로가 켜지고 ② 일시정지 메뉴에 「섬으로」·「월드맵」이 저절로 나타나며 ③ UX-A01·A02·A06(화면 표 열거) 대상이 늘어난다. 바꾼 커밋에서 그 기대를 함께 맞춘다(자기 소유 시험이면 직접, 아니면 소유자에게 메모 요청 + Queen에게 보고). 등록은 P4-U, 경로는 P4-G — 둘이 **같은 날 병합되도록** 작업 순서를 잡고, 서로의 계약(화면 ID·`setup(services, args)` args — 단계 0 표, `PHASE4_NOTES_S.md` §3)은 바꾸지 않는다.
- **R-8**: `adventure_island`(그리고 모든 module_id) 문자열을 `core/**`·`presentation/**`에 쓰지 않는다. W1 전용 배치·연출은 모듈 데이터·모듈 스크립트·tools·tests에만.
- 실제 W1 데이터로 돌릴 수 있게 되었으니 새 시험은 가능하면 **실제 모듈**을 쓴다(견본은 W2·오류 사례만). 실제 모듈을 쓴 시험이 커지면 C6 시간이 는다 — 무거운 것은 메모에 적어 단계 4 실측에 넘긴다.
- 화면은 아이가 쓴다: 누를 것 ≥ 64×64(UX-A01) · 화면마다 주 동작 하나(UX-A06) · 문장은 키로(ko·en 함께, 말풍선 ≤ 40자·≤ 2문장) · 움직임 줄이기·고대비·큰 글자(UX-R20) · 색만으로 구분하지 않음 · 독자 IP(참고 서비스·기존 게임의 화면 구도를 따라 하지 않는다 — BoKo "발판 타일" 모티프, UI_UX_SPEC §8·§4.9).

## 3. 작업자별 범위 · 소유

### 3.1 P4-H 허브 · 훅 · 컷신 · 대화 (계획 ID 4: MT-095·096·098·099)

- **HookHost · ModuleScriptLoader · 파사드 구현 3종**(ARCHITECTURE §5.12 · MODULE_SYSTEM §6 · DATA_MODEL §9.5): builtin만(①) · manifest 선언(②) · 모듈 안 경로(③) · **텍스트 검사(P4-K `ScriptSourceScanner`) 통과 뒤에만 `load()`**(④ — 스캐너가 아직 스텁이어도 순서는 지금 만든다, 거부된 스크립트가 로드되지 않음을 가짜 스캐너 결과로 시험) · 파사드만 넘김(⑤) · 사용량 상한 H-5 · 50/500 ms H-6 · 오류 수 S-9 · 컷신 60 s · 무효화. 움직임 줄이기 때 한 번 터지는 효과 건너뛰기(UX-R20 — P4-W N-W08).
- **WorldHubController P4**: world.json NPC(`hub_anchor`로 마커 찾기 — 그룹 무관) · `state_props`(`set_subtree_enabled` — P4-W CR-W4) · 씬 직후 배치기 호출(CR-W4 순서: 배치 → 마커 읽기 → 품질 적용) · 모험 게시판(→ 스테이지 선택 흐름 요청) · NPC 머리 위 표시(`MissionService.npc_indicator` — 값 `new`·`in_progress`·`done`·`none`, 기호는 화면 몫) · 바람길 정거장(→ 월드맵) · HookHost 연결 · 첫 진입 길 안내.
- **화면**: 탐험 HUD(`explore_hud`) · 대화 상자(`dialogue` — `npc_dialogue` 훅 경로 포함, 실사용 연출은 P6) · 컷신 오버레이(`cutscene` — 자막 · 언제든 건너뛰기 · 훅 없음/실패 = Core 기본 그림 카드 + 자막 키 차례, Q-P4-9). 컷신 배우 탱글이 = `core.rig.*` 해석(Q-P4-18).
- **W1 모듈 몫**(단계 3 동안 `modules/adventure_island/**` 전부 네 소유 — P4-C는 끝났다): ① W1 허브 — `w1_hub_proposal.json`(P4-W 제안, 마커 33 · props 28)을 허브 씬 마커와 world.json `hub.props`에 넣는다 ② `state_props` BakerySmoke(m04 — P4-W CR-W3) ③ **오프닝 컷신 연결을 한 커밋에**: `scripts/opening_cutscene.gd`(CutsceneHook 상속, S-4 문법 부분집합 — `while`·`await` 없이 `schedule` 사슬) + world.json `hub.intro_cutscene: "opening"` + manifest `scripts` 선언(P4-C N-C01) ④ 첫 진입 = `ProgressionService.mark_world_entered`가 참일 때만 오프닝.
- presets 이름 일치 시험: `emote`(코드 상수를 만들면 같은 커밋 — D-076 Q-S10). (여유 시) OD-11 섬 탐험 마우스 클릭 이동(D-073 — 게이트 항목 아님, 못 하면 P6).
- **소유**: `presentation/explore/**` · `presentation/hook_host/**` · `presentation/module_hooks/**` · `presentation/hud/{explore_hud,dialogue_box,cutscene_overlay}.*` · `presentation/{procedural,characters}/**`(계약 `character_rig.gd` 제외) · `modules/adventure_island/**` · `localization/{ko,en}/explore.json`(새) · `tests/integration/{explore,hooks}/**` · `tests/integration/module/test_hook_host.gd` · `tests/unit/presentation/{explore_props,procedural,hook_host}/**` · `tests/ui/test_explore_{scenarios,visuals}.gd`.

### 3.2 P4-U 메뉴 흐름 화면 (계획 ID 0 — 화면 기능 시험은 ID 없이, E-8)

- **월드맵**(`world_map` — WF-03 · Q-P4-8): 3D 절차 섬(메뉴 배경 자산 재사용), **등록된 월드만** 그린다 · 카드 상태(열림 · 잠김(남은 조건 안내) · 완료 · 쉬는 중 · 간주) · 별 합 · 📋 스테이지 선택 · 🎬 이야기 다시 보기(컷신 재생 요청 — 흐름은 GameManager, 오버레이는 P4-H) · "새 섬이 열렸어!"는 등록된 다음 월드가 있을 때만.
- **스테이지 선택**(`stage_select {world_id}` — WF-05): 잠김·별·진입(StageManager 잠금 평가 + `WorldManager.check_enter`, D-074 Q-P4-2) · 월드맵 📋·허브 모험 게시판에서.
- **첫 실행**(`first_run` — WF-01 · OD-21): 언어 카드 → 별명(선택, 건너뛰기 기본, ≤ 12자 — `ProgressionService.set_nickname`) → 오프닝(흐름은 P4-G).
- **메인 메뉴 P4**(🗺 월드맵 · 이어하기 = 실제 허브/퍼즐) · **설정 P4 전체**(WF-11 — 화면·보기 편하게·게임·정보 탭, 「기본값으로」, 언어 바꾸면 5초 되돌리기 토스트) · **일시정지 원형**(WF-10 — 🏝 섬으로 · 🗺 월드맵 · 🏠 시작 지점으로(허브) · 👪 어른과 함께 상자(퍼즐: 배우는 것·물어볼 질문 — OD-22 P4 몫) · 📖 배움 노트는 숨김(P6)).
- **UIManager 화면 표 등록 — 새 화면 10종 모두**(단계 0 스텁 경로 그대로: world_map · stage_select · mission_panel · reward · first_run · explore_hud · dialogue · cutscene · coach · new_block_card — H·R 화면도 네가 표에 올린다, 내용은 그 소유자). 테마·위젯.
- **화면 기능 시험(ID 없음 — E-8)**: 스테이지 선택 잠김·별·진입, 월드맵 카드 상태, 첫 실행 별명 저장·건너뛰기, 설정 되돌리기 토스트. presets 이름 일치 시험 `map_anchor`(Q-S10).
- **소유**: `presentation/menus/{world_map,stage_select,first_run,main_menu,settings,pause}/**` · `presentation/ui/**`(`overlays/coach_overlay.*` 제외) · `presentation/app/debug/ui_tour.gd` · `assets/ui/icons/ui/**` · `localization/{ko,en}/{ui,settings,parent,save,brand}.json` · `tests/integration/ui/test_{menu,world_map,stage_select,first_run,settings,pause,screen_hit_areas}*.gd` · `tests/ui/test_shell_windowed.gd`.

### 3.3 P4-R 퍼즐 위 P4 (계획 ID 0 — 화면 기능 시험은 ID 없이, E-8)

- **미션 패널**(`mission_panel {offer, mode, stage_id}` — WF-07): 대사 뒤 오퍼 카드 · 퍼즐 📜 다시 보기 · 보상 미리보기 · "도전" 한 줄(par).
- **보상 화면**(`reward {stage_id}` — UI_UX_SPEC §6.11·§6.12 · WF-09 P4분): 별 0.4 s 차례·기준 문장 · 블록/걸음 vs 기준 · 코인·XP 카운트업 · 🔓 새로 열림 · 과정 격려 한 줄 · 🌱 끈기 +5 · [다음 단계][섬으로][다시 하기] · 새 섬이면 [새 섬 보러 가기]. 값은 `GameManager.get_last_result/grant`. **정의가 아직 없는 꾸미기(레벨 보상 Core 꾸미기 — P6 카탈로그)는 아이콘 카드를 그리지 않는다**(D-076 Q-S7). 레벨 업 연출은 P6.
- **튜토리얼**(Q-P4-5): 코치 마크(`tutorial[]` · `advance_on` 4종 · 대상 = presets `tutorial_targets`) · 튜토리얼 단계가 실행 끝을 기다리는 동안 실패 패널을 띄우지 않음(Q-P4-16) · **새 블록 카드**(Q-P4-17 — 스테이지 키 `<module>.stage.<local>.new_block`이 있으면 우선, 없으면 블록 `description_key`; `ProgressionService.mark_seen(&"block", id)`) · 한 단계 첫 코치 말풍선 · 편집기 소리(끼움·뺌 등 — 기존 CC0 효과음 팩에서, `assets/THIRD_PARTY.md` 대장).
- **퍼즐 화면 연결**: 📜 · 실행 끝 → 보상 모달 · 모듈 backdrop·테마 팔레트 · **P4-W CR-W1**(`puzzle_stage.gd` `_build()`에서 `factory.set_npc_looks(RigFactory.npc_looks_from(world.npcs))`).
- **D-079 D-Q1 — 결함 고침(게이트 조건)**: 의사 로케일 xx에서 프로그램 영역 머리줄 ↷가 영역 밖으로 다 밀림(블록 수 칩이 머리줄을 넓힘) → 제품 고침(칩 줄이기·머리줄 폭 상한 등) + **같은 커밋에서** `tests/ui/test_puzzle_layout_windowed.gd`의 결함 대기 표(`XX_PENDING`) 지우기. 그 시험은 창 모드 — 잠긴 화면이면 배치 계산(그리기 무관)은 headless 판정으로 보이고, 창 결과는 Queen이 풀린 화면에서 다시 본다.
- presets 이름 일치 시험 `tutorial_targets`(Q-S10). **화면 기능 시험(ID 없음 — E-8)**: 보상 화면이 RewardGrant 값을 그대로 보임 · 미션 패널 상태 · 튜토리얼 진행.
- **소유**: `presentation/hud/{mission_panel,board_overlay,hint_card,failure_panel,overlay_marks}.*` · `presentation/ui/overlays/coach_overlay.*` · `presentation/editor/**` · `presentation/menus/reward/**` · `presentation/puzzle/**` · `presentation/audio/**` · `assets/ui/icons/editor/**` · `assets/audio/**`·`assets/THIRD_PARTY.md`(새 효과음만) · `core/data/assets/asset_keys.json`(단계 3 — 효과음·편집기 키. P4-H가 키를 더해야 하면 메모로 너에게 요청) · `localization/{ko,en}/{puzzle,editor,coding,reward,mission}.json`(reward·mission 새) · `tests/integration/ui/test_{puzzle,reward,mission,coach,new_block}*.gd` · `tests/ui/test_puzzle*_windowed.gd` · `tests/ui/test_block_editor_scenarios.gd` · `tests/unit/presentation/{puzzle,editor_blocks}/**`.

### 3.4 P4-G 흐름 연결 · 앱 조립 (계획 ID 15: MT-150 · 155 · 156 · IT-MR-01~05 · IT-SL-09·10 · LK-T02 · 04 · 07 · ES-T13·14)

- **SceneManager 경로 WORLD_MAP · HUB**(ARCHITECTURE §7.3·§7.4): 모듈 `entry_scene`을 `world_hub.tscn`에 실어 world 범위 로드·해제 · 마커 확인(S5) · 실패 = T18 대체 경로 · 전환 연출(타일 넘김 0.8 s · 구름 와이프).
- **조립 루트**: HookHost · ModuleScriptLoader · GodotModuleProbe 주입(본문은 H·K) · 흐름: 첫 실행 → 오프닝(첫 진입일 때만) → 허브 · 이어하기 · `last_location` 앵커(주인 없는 기록 SV-3 · 이어하기 대체 = 월드맵) · 개발용 월드 런처(`--only-module`·`--start=hub|stage:`·`--dev-save`·`--unlock-all` — OD-14 ⑥, `tools/development/run_world.sh`) · `tests/integration/save/kill_harness.sh`(IT-SL-10 · P6 IT-SL-08과 공유) · `tests/fixtures/saves/v1/`에 "P3 모양" 개발 저장 견본(견본 모듈 기록 · 시험 허브 위치).
- **변형 원형 재실행 둘을 네가**(같은 파일 소유 — PLAN 부록 B-1): ES-T03(목적지 = 실제 허브「섬으로」) · ES-T10(「섬으로」·「월드맵」 실제 목적지 + 허브 일시정지 → 메인 메뉴 행) — 머리 주석 `P3 변형 — 원형은 P4`를 지우고 메모 "변형 실행" 표에 적는다. 나머지 원형 재실행은 단계 4 P4-I.
- W2가 입력인 IT-MR-02·03·LK-T04 = 실제 W1 ↔ 견본 `p4_w2/robo_factory`(P4 변형 — 원형 P5).
- **소유**: `presentation/app/**`(`debug/ui_tour.gd` 제외) · `core/application/{game,common}/**` · `core/application/stage/stage_manager.gd` · `presentation/app/composition/composition_root.gd` · `tests/support/**`(`window_draw_guard.gd` 제외) · `tests/integration/{app,scene,save}/**` · `tests/integration/module/test_module_registry_flow.gd` · `tests/integration/coding/test_execution_safety.gd` · `tests/fixtures/saves/**` · `tests/fixtures/modules/p4_w2/**` · `tools/development/run_world.*`.

### 3.5 이어서 일하는 P4-M · P4-K

- 단계 2 소유 그대로(`PHASE4_STEP2_BRIEF.md` §4.5·§4.7). P4-M은 CLI가 들어가면 **실제 W1로 FULL PASS**(`check_modules.sh --all --profile full`)를 목표로 하고, W1 데이터 오류를 찾으면 P4-H(단계 3 `modules/adventure_island/**` 소유)에게 메모 요청 + Queen 보고.
