# Phase 4 단계 6 수정 라운드 브리프 (Queen, 2026-12-09)

> 단계 6 작업자(P4-FS · FP · FH · FT · FD)가 **작업 전에 끝까지** 읽는다. 공통 규칙·검증·보고 형식 = `PHASE4_STEP2_BRIEF.md` §2·§3(메모 `PHASE4_NOTES_<글자>.md`, 커밋 신원·끝 두 줄, 개인 경로 0, `run_ci.sh --phase 4` 한 번). 입력 = 반박 검토 `PHASE4_REVIEW.md`(R-α RA-01~09 · R-β 변이 표 R01~R36 · RB-01~15) + 단계 4 메모 `PHASE4_NOTES_I2.md`. 결정 = `docs/_shared/BRIEF.md` D-086. 이 브리프와 PLAN이 어긋나면 이 브리프가 이긴다.

## 1. 원칙

- **기준 = main `276e1e0` 뒤 지시문의 기준 커밋**(P4-I2 병합 — 원형 재실행이 화면 결함 몇 개를 이미 고쳤고, 월드맵 이름표 한 번 누름 = 고르기만(N-I2-08)으로 바뀌었다). R-β 변이는 **지금 코드에서 같은 뜻으로** 다시 넣는다(줄 번호가 바뀌었으면 메모에 새 위치).

- **고치기 전에 재현한다**: 지적마다 먼저 그 결함을 보이는 시험(또는 재현 견본)을 만들어 실패를 확인하고 → 고치고 → 통과를 확인한다. 재현이 안 되면 고치지 말고 메모에 "재현 안 됨 — 근거".
- **판별력 완료 조건**: R-β가 살아남았다고 적은 변이(R01~R15 · R17 · R18 · R20~R23 · R26 · R28 · R30 · R33 · R34)를 **같은 바이트로 다시 넣으면 시험이 잡아야 한다** — 작업자마다 자기 몫 변이를 다시 넣어 확인하고 표로 남긴다(P3 D-067 "18/18" 방식). 시험은 **그려진 값·실제 목적지·키보드 길**을 본다(모델 사전 `get_shown()`만 보는 단언으로는 안 됨).
- 시험의 판정 뜻·기준을 약하게 만들지 않는다. 정본과 다르게 해야 하면 멈추고 Queen에게.

## 2. Queen 결정 (D-086)

| 지적 | 결정 |
|---|---|
| RA-01 `.remap` 옆 파일 우회 · RA-09 숨김 파일 건너뜀 | 모듈 **원본 트리**(개발·CI·검증기·HookHost 로더·입구 probe·C0b)에서 `.remap` 파일과 숨김 파일·폴더(이름이 `.`으로 시작 — `.gdignore` 같은 엔진 표지도 모듈 안에선 금지)를 **거부**한다(보안 코드 — 새 코드가 필요하면 MODULE_SYSTEM §3.4.9에 더하고 코드 수 표 갱신). 로더·probe는 `load()` 전에 `<path>.remap` 존재를 확인한다 |
| RA-02 멤버 초기화식이 `new()`에서 계측 밖 실행 | 둘 다: ① S-4 규칙 — 멤버 변수 초기화식은 **상수 식만**(리터럴 · `const` 참조 · 값 타입 생성자), 함수·메서드 호출 금지 ② `ModuleScriptLoader.instantiate`를 HookHost의 시간·오류 계측(`_guard`) 안에서 |
| RA-03 내보낸 빌드에 훅 원문 없음 → 오프닝이 늘 대체 카드 | **정본 MODULE_SYSTEM §3.6.1 그대로**: 내보낸(템플릿) 빌드의 builtin 모듈은 원문을 읽을 수 없으면 런타임 S-4를 건너뛰고 CI 보증에 기댄다(원문이 있으면 검사). 단 S-5·S-6(기반 상속·추상·생성 가능)은 그대로. probe 텍스트 관문도 같은 규칙(빈 글을 "통과"로 세지 않는다 — 방향 일치). 실제 내보낸 빌드로 오프닝 훅이 돈다는 실측을 남긴다(U-MS-18과 함께) |
| RA-04 PENDING 건너뛰기 갈래 · 판정기가 PENDING을 안 봄 | 남은 `PENDING` 갈래를 지우고 늘 단언(화면이 이제 있다). **판정기에 새 검사**: C6 로그에 `PENDING` 표식 줄이 1개라도 있으면 FAIL(자기 시험 견본 함께) — 게이트 조건을 기계로 |
| RA-05 지수 증가 자원 고갈 | 알려진 한계(builtin 신뢰 범위 — Q-K2와 같은 결정) — MODULE_SYSTEM §6.4 알려진 한계 표에 한 줄 |
| RA-06 입구 probe "로드 전" 관문이 실제로는 로드 뒤 | **코드 순서를 고친다**(SceneManager S3 — 텍스트 관문·probe가 진입 씬 `load()`보다 먼저). 못 하면 멈추고 보고 |
| RA-07 IT-SM·RW 일부가 W1 대역으로 돎 | 실제 W1 모듈로 바꾼다(대조 결과 어긋남 0 — 추적만) |
| RA-08 잠긴 미션이 스테이지 완료로 진행됨 | MissionService 고침 — locked 미션은 진행하지 않는다(DATA_MODEL §8.3) + 시험 |
| RB-01 코치 마크 키보드 덫 | 고침: [다음]·「건너뛰기」 포커스 가능 · Enter/Space = 누름 · **Esc = 코치 닫기**(일시정지가 아니라 맨 위 덮개) · 실제 키 이벤트 시험 |
| RB-02 첫 한 단계 말풍선 「건너뛰기」 무동작 | 고침 + 실제 클릭 시험 |
| RB-03 Q-R1 전제 틀림 | **Q-R1 되돌림**: 안내(새 블록 카드 · 튜토리얼 코치 · 첫 한 단계 말풍선)는 **본 기록(`seen_blocks`·`tutorial_done`·`seen_tips`)만**으로 띄운다 — 허브 첫 진입 기록과 무관. 시험 셸 기본 저장(D-085)은 그대로 쓰고, 안내를 보지 않아야 하는 시험은 본 기록을 준비한다 |
| RB-04 "클릭 말하기"인데 클릭 무동작 | 고침: 허브에서 NPC를 클릭하면 말 걸기(상호작용 거리 안 — 멀면 그쪽으로 걷기는 OD-11 클릭 이동이라 P6, 대신 "가까이 가서 눌러 봐" 안내). WF-04 그대로 |
| RB-05 자동 점검이 새 화면을 빈 상태로 잼 | UX-A01·A02·A06 화면 순회와 AUTO-UXH가 P4 새 화면을 **실제 W1(+ 견본 W2) 데이터 인수**로 연다(월드맵 · 스테이지 선택 · 미션 패널 오퍼 · 보상(실제 grant) · 첫 실행 · 탐험 HUD · 대화 · 컷신). 찾은 문제는 고친다(기준은 그대로) |
| RB-06 고대비 없음 | 고대비 모드(UI_UX_SPEC §7.1)는 PRD 요구 행이 없고 Phase 표기가 없다 → **P6**(설정 숨김 유지 — 지금 상태와 같음). 단 AUTO-UXH H13은 고대비 조합을 "통과"로 세지 말고 "미구현 — 판정 불가"로 보고(보고서 미구현 표) |
| RB-07~13 nit | 싼 것은 고친다: 월드맵 Tab(RB-07) · 비활성 「시작!」 포커스(RB-08) · 보상 Enter 0.5 s 지킴이(RB-10) · 아이 말 사전 용어 맞춤(RB-11 — §9.4). 코치 말풍선 자리(RB-09)는 보드·프로그램 가운데를 가리지 않는 자리로. 길 안내 곡선(RB-12)은 P6. AUTO-P4-01(RB-13)은 P4-I2 몫 결과 확인 |
| RB-14 IP — 보석·스위치·떠 있는 섬·작은 로봇 조합 | GAME_DESIGN R2-013의 **차별 요소를 만든다**: 보석은 수풀·받침대에 박혀 있고 손 아이콘으로 "꺼내기"를 보인다(절차 아트 · 퍼즐 보드 · 허브). UX-H12 사람 대조는 그대로 사람 확인 대기 |
| P4-I2 남은 요청 | CR-I2-1(창 크기·언어가 바뀌면 코치가 대상을 잃음)·CR-I2-3(보상 화면 `NewWorld` 이름 둘) = FP · CR-I2-6(Compact 월드맵에서 W2 카드가 이름표 줄 아래를 덮음) = FH · CR-I2-2(의사 로캘 xx가 모듈 문장을 만들지 않음) = FT · Q-I2-1(s11 `iso_low` Compact 칸 깊이 31.2 < 32) = **보고 줄 유지**(D-060 — `iso_low` ≤ 8×8은 보고 줄, 사람 확인 "Compact에서 보석·화살표 읽힘"에 포함) · Q-I2-3(GAME_DESIGN §5.6 주제↔스테이지 표가 실제 데이터와 다름) = FD · UI_UX_SPEC 판 올림 한 줄(E-9 §1.3 네 행) = FD |
| 타임아웃(실측 × 5) | **C6**: P4-I2 실측 981.4 · 975.2 · 972.1 s(부하 4~10) → 최대 × 5 = 4,907 → **5,000 s**(FD 문서 · FT `ci_pipeline.py`·`run_tests.sh` 같은 값). **W1**: 풀린 화면 게이트 전 실측(Queen이 `tools/development/run_windowed_gate.sh`로 3회) 뒤 같은 규칙 — 그때까지 1,200 s 그대로. TEST_PLAN §4.1 "전체 상한 45분"은 실측 합 기준 문장으로 다시 적는다(FD) |
| 단계 3·4 남은 정본 요청 | P4-FD가 모아서 반영(§3.5) |

## 3. 작업자별 범위 · 소유 (같은 파일 두 작업자 금지 — 표 밖은 메모로 요청)

### 3.1 P4-FS 보안·로드 경로 (RA-01 · 02 · 03 · 05 · 06 · 09)
- 소유: `core/domain/module/schema/**` · `core/infrastructure/module/**` · `core/application/module/**` · `presentation/hook_host/**` · `presentation/app/scene_manager.gd` · `tools/ci/pre_import_check.py` · `tools/module_validator/**` · `tests/module/{test_security,test_json_strict}.gd` · `tests/integration/module/{test_scene_security_flow,test_hook_host}.gd` · `tests/unit/tools/test_pre_import_check.gd` · `tests/fixtures/modules_text/**` · K 견본 디렉터리 · `docs/module-system/MODULE_SYSTEM.md`.
- 변이 몫: R28(일시정지 중 훅 시간). RA-01 재현 견본(`.remap` → 숨김 payload)을 통과·거부 견본 쌍에 더한다. 실제 내보낸 빌드 실측(RA-03)은 P4-I2가 남긴 내보내기 스크립트를 쓴다.

### 3.2 P4-FP 퍼즐 위 화면 (RB-01 · 02 · 03 · 09 · 10 · 퍼즐 위 변이)
- 소유: `presentation/editor/**` · `presentation/hud/{mission_panel,board_overlay,hint_card,failure_panel,overlay_marks}.*` · `presentation/menus/reward/**` · `presentation/ui/overlays/**` · `presentation/puzzle/**` · `localization/{ko,en}/{puzzle,editor,coding,reward,mission}.json` · `tests/integration/ui/test_{coach_tutorial,mission_panel,reward_screen,puzzle_overlays_fit,puzzle_header_fit}*.gd` · 새 시험 파일(`tests/integration/ui/test_fp_*.gd`).
- 변이 몫: R08~R15 · R17 · R18 · R30.

### 3.3 P4-FH 허브·메뉴 화면 (RB-04 · 06(검출기 제외) · 07 · 08 · 11 · 14 · RA-08 · 허브·메뉴 변이)
- 소유: `presentation/menus/{world_map,stage_select,first_run,main_menu,settings,pause}/**` · `presentation/ui/**`(`overlays/**` 제외) · `presentation/explore/**` · `presentation/hud/{explore_hud,dialogue_box,cutscene_overlay}.*` · `presentation/{procedural,characters}/**`(`character_rig.gd` 제외) · `core/data/assets/asset_keys.json` · `core/application/stage/mission_service.gd` · `localization/{ko,en}/{ui,settings,explore,parent,save,brand}.json` · `tests/integration/ui/test_{menu_p4,world_map_screen,stage_select_screen,first_run_screen,settings_p4,pause_p4}*.gd` · `tests/integration/{explore,hooks}/**` · `tests/unit/presentation/{procedural,explore_props}/**` · 새 시험 파일(`tests/integration/ui/test_fh_*.gd`).
- 변이 몫: R01~R07 · R20~R23 · R26 · R33 · R34. RB-14 보석 차별 요소(퍼즐 보드 엔티티 겉모습은 `presentation/puzzle/entity_view.gd` — FP 소유이므로 메모로 FP에 요청하거나 FP와 Queen이 조정; 생성기·키는 FH).

### 3.4 P4-FT 시험·도구·판정 (RA-04 · RA-07 · RB-05 · RB-06 검출기)
- 소유: `tools/ci/{judge_ci.py,ci_pipeline.py}` · `tests/fixtures/ci_selftest/**` · `tests/unit/tools/**`(FS 파일 제외) · `tools/development/**`(`content/**` 제외) · `tests/integration/ui/test_screen_hit_areas.gd` · `tests/integration/module/test_module_registry_flow.gd` · `tests/integration/scene/**` · `tests/integration/stage/**` · `tests/unit/progression/**` · `tests/support/**` · `presentation/app/debug/**`.
- 변이 몫: R33·R34의 **검출기 판별력**(실제 데이터 순회로 잡히는지 — 제품 고침은 FH).

### 3.5 P4-FD 정본 동기화 (코드 없음)
- 소유: `docs/architecture/**` · `docs/game-design/**`(UI_UX_SPEC 포함 — 단 §11 UX-A·UX-H 줄은 FT가 요청하면 FD가 쓴다) · `docs/quality/**` · `docs/coding-system/**` · `docs/_shared/review/r1/**`(검사기 표 — Queen 승인분만).
- 할 일: 메모에 쌓인 정본 요청 전부 — CR-A2(보조 이름) · Q-A2(StageResult 선택 필드 P6 기록) · CR-K6 · N-M16 · Q-M1 · inspect_scene 판정 자리 하나로(K CR-K3 ↔ M CR-M2 — 지금 코드 = K 쪽 판정 + 검증기 중복 제거, 그대로 정본화) · CR-R1~R3 · CR-I1-1·2 · Q-H3(GAME_DESIGN NPC 기호 = WF-04) · Q-G2·G3 · Q-T1 · CR-T2 · Q-S8 · U-AR-27 · 단계 3·4 새 이름(`replay_world_intro` 등) · **C6·W1 타임아웃 = 실측 × 5**(P4-I2 측정 — TEST_PLAN §4.1 · `ci_pipeline.py` · `run_tests.sh`는 FT가 같은 값으로 — FD·FT가 숫자를 메모로 맞추고 Queen이 같은 날 병합) · PHASE4 문서 판 올림·변경 이력.
- 다른 작업자가 정본 문구를 바꿔야 하면 그 문장을 메모에 적고 FD에게(Queen 경유).

## 4. 끝 조건 (작업자마다)

깨끗한 트리 `--phase 4`: 실패 0 · PENDING 0(판정기 검사 포함 — FT 병합 뒤) · 필수 645 실행·통과 · M1~M7·S1 PASS · 자기 몫 변이 표 전부 "잡힘" · 지적마다 재현 → 고침 → 통과 기록.
