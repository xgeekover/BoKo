# Phase 3 — Coding Engine 착수 계획 (Queen, 2026-12-07)

- **원문 §13 Phase 3 목표**: 블록 데이터 모델 · 블록 편집 UI · 블록 연결 · Program Model · Interpreter · 명령 실행 · 실행 중지 · Step 실행 · 오류 안내. **게이트**: 블록 생성 및 연결 · 프로그램 검증 · 순차 실행 · 실행 중단 및 초기화 · 잘못된 프로그램 처리 · 단위 테스트 통과.
- **게이트 판정(TEST_PLAN §6.2)**: REQ-PROC-131(REG-T11·PM-T08~T14·T24~T26 + **SCN-03 창 모드 W1**) · 132(PV-T01~T40) · 133(VM-T01~T05 + EC-T03) · 134(EC-T07~T10·T26·T28·T30·T35~T37 · CD-T04·T09·T11 · ES-T10·T11) · 135(PV-T40·EC-T02 · VM-T27~T32·EC-T20~T23·T38·T39 · VM-T45·SIM-T52~T54 · ES-T09 · 크래시 0) · 136(REG·PM·PV·VM·CD·SIM·EC·DBG 실패 0 + R 게이트) · **(P3 보고 필수) REQ-UI-906·D-037 = PT-AB**(PERFORMANCE_PLAN §8 BENCH-09 — **보고형**(TEST_PLAN §6.4): A/B 표 + 4값. 기준 저사양 기기(Windows, D-050)는 사용자 일정이라 지금 없음 → "판정 불가 — A 유지(기본안), M4 값은 참고" + 해소 계획(Windows 벤치 zip으로 사용자 측정, 늦어도 P7 RD-LOW). 행이 없으면 미실행).
- **필수 계획 ID(`--phase 3`)**: P1 118 + P2 9 + **P3 301**(299 + INST-T01·T02 — D-055로 `tests/plan_decisions.json` INST=adopted) = **428**. ID 하나 = `## @test-id` 하나 = 계획 표 "이름"의 `func test_…` 하나(TEST_PLAN §5.1~5.3). P3 창 모드 = UX-A03·UX-A09·ES-T05 + **SCN-03**(단계 0 정정 C-1 뒤). 작업자 배정 = 부록 A(Queen이 `planned_tests.json`과 기계 대조 — 301개, 중복·누락 0).
- **변형 실행(TEST_PLAN §5.7)**: ① 이번 ID 중 뒤 Phase 산출물이 입력인 것(부록 A ⓥ·◐ — 견본 모듈 `tests/fixtures/modules/p3_*/`, 공개 API만, 머리 주석 `P3 변형 — 원형은 P<n>`, 보고서 "변형 실행" 표) ② **P1 변형의 원형 재실행 의무(VR-4)**: IT-LO-03(원형 P3) · IT-SL-03(퍼즐 화면에 블록으로 보이기) · IT-LO-06(퍼즐 화면 몫) — PHASE1_REPORT "변형 실행" 표. 없으면 그 게이트 미실행.
- **계약**: ARCHITECTURE §3.2·§5.2·§5.3·§5.11·§5.14.2·§5.14.5·§7.2·§13 P3 행·§13.1 · CODING_ENGINE 전체(§13 = 단위 테스트 정본) · DATA_MODEL §4~§6·§10·§14 · UI_UX_SPEC §4~§6·§8·§11.2 · PERFORMANCE_PLAN §5.7·§5.10·§6·§7(BENCH-01·07·09)·§8 PT-AB · TEST_PLAN §3.1·§3.4·§3.9·§3.13·§3.14·§5.7. 단계 0이 고정한 시그니처를 바꿔야 하면 멈추고 메모에 "계약 변경 요청"(ARCHITECTURE §13.1 — 정본 먼저, 영향 작업자에게 알림).

## 사용자 결정 (2026-12-07, D-055 — 모두 권장안)

| 항목 | 결정 | 계획에 미치는 것 |
|---|---|---|
| OD-13 퍼즐 화면 배치 | 블록 상자·내 코드 **나란히**(CHG-01) | P3-V가 UI_UX_SPEC §4.2~§4.5 Regular/Compact 수치 그대로. 확인 = UX-A08(비가림)·UX-A03(잘림 0) |
| OD-14 원문 해석 6건 | 모두 승인 | ① "다시 실행"(`core.ui.restart`) = 멈춤·끝 상태의 실행 버튼 + **일시정지 메뉴 「다시 실행」**(P3-G, WF-10) ② 부딪힘·너무 높음·빈손·잠긴 문 = 실행을 끝내지 않는 경고 "앗!"(D-032 — B·E, V 노란 표시 §6.9) ③ 함수·변수 이름 = 그림 이름 8개에서 고르기(P3-F §5.10, 타이핑 없음)·정수 −9999~9999(VM-T21). ④~⑥은 P4·P5 대상 |
| OD-15 실행 선택 기능 | **해 보기·기록하기 넣음** · 다시 보여 주기 = P6 여유 시 | INST-T01·T02 필수 → 계약 C-3. E 엔진 `instant_run` · F 블록의 "▶ 해 보기"·"● 기록하기"(CE §11.4) · V "둘러보는 중" 칩·배너(UI_UX_SPEC §5.9·§6.1) |
| OD-16 매개변수·재귀 | 둘 다 넣지 않음 | 설계 그대로 — PV-T28 `recursive_call`·PM-T25 드롭 거부·VM-T27 깊이 방어 |
| OD-17 PRD 제안 기능 | Should 전부 + 단축키·움직임 줄이기(읽어 주기·쉬어 가기 = P6 전) | V: 단축키 F1·F5~F8(UI_UX_SPEC §6.1)·`reduce_motion` 대체(§7.7)·색만으로 구분 안 함(§8) · F: 키보드만으로 편집(§5.11) · C: 보코 방향 화살표(CHAR-801, §4.7) |
| (D-054 이어짐) | P2 사람 확인 1~6·Windows 측정 = 나중 | P3 보고서 "사람 확인 대기"에 다시 적는다 |

## 작업 분해 (같은 단계에서 같은 파일을 두 작업자가 고치지 않는다 — 공통 규칙은 `PHASE1_WAVE1_BRIEF.md` §2~§5, 단계마다 메인 `run_ci.sh` PASS 뒤 다음 단계)

| 단계 | 작업자 | 범위 | 작업 공간 |
|---|---|---|---|
| 0 | Queen + **P3-S** | Queen: 계약 결정 D-056(부록 C). P3-S: "단계 0 계약 목록" 1~4 반영 → **Queen이 diff를 직접 검토한 뒤** 메인 병합 | worktree |
| 1 | **P3-S 척추**(같은 작업자 이어서) | `core/data/blocks/blocks.json`(= `docs/coding-system/blocks.catalog.json` 30종) · `assets/ui/icons/blocks/*.svg` 30개(자체 제작 — REG-04 부팅 검사가 아이콘 존재를 요구) · `localization/{ko,en}/blocks.json`(`core.block.*`) · **파싱·조회만 실제**: `BlockDefinition.from_dict`·`BlockRegistry` 등록·조회(REG 규칙 검사는 A), `ProgramNode`·`ProgramModel` 읽기 API(from_dict·to_dict·empty·duplicate_deep·find_node·address_of·count_blocks·node_count·max_depth), `PaletteSpec`·`ExecutionLimits`(merge·core_defaults)·`ValidationContext`, DATA_MODEL §10 값 객체 전부 to_dict/from_dict(`BoardSnapshot` 정규 직렬화 포함)·`FailureCodes`·`ValidationCodes`·`SimulationEventTypes`·`TimedPlatformRule`(TP-8)·`CommandDispatcher`(CD-1~5) · 제품 코드 `core/application/coding/{instant_presenter,virtual_clock}.gd`(AR §3.2 — 테스트 대역 아님) · `presentation/app/composition/composition_root.gd`에서 blocks.json 등록·freeze · `tests/support/` 대역 5종 구현 · 값 객체 왕복 시험(ID 없음) | worktree |
| 2 | **P3-A 블록·편집 모델·검증기** | `core/domain/coding/{block_definition,block_registry,block_handlers,placement_check,palette_item,palette_flags,program_model,program_node,variable_decl,slot_address,program_change,program_validator,validation_context,validation_codes,validation_issue}.gd` · `core/domain/coding/edit/**`(EditOp 8종·undo 100·drop_targets DT-1~8·ED-CUR) · `core/domain/stage/palette_spec.gd` · `core/data/blocks/**` · `tests/fixtures/{blocks,programs}/**` · `tests/support/program_builder.gd` · `tests/unit/coding/test_{block_registry,program_model,program_validator}.gd` — 78개 | worktree |
| 2 | **P3-B 보드 시뮬레이션·메커닉·목표 판정** | `core/domain/board/**`(18종 규칙·전역 tick·구름 발판·`state_key()`) · `core/data/mechanics/**`(DATA_MODEL §6.4) · `core/domain/stage/{stage_evaluator,attempt_facts,goal_status,stage_result,star_rater}.gd` · `presentation/app/composition/composition_root.gd`(mechanics 등록) · `tests/support/{board_fixtures,test_services}.gd` · `tests/unit/{board,stage}/**` — 72개 | worktree |
| 2 | **P3-C 퍼즐 3D 표현·디스패처** | `presentation/puzzle/**`(PuzzleStage·BoardPresenter·BoardView MultiMesh·EntityView 13종·ActorView 트윈·BoardPresenterAdapter — LIM-T6 길이 안, `cancel`·`sync_to`·`is_alive`) · `presentation/editor/board_frame.*`(SubViewport 물리 크기·SV-1 상한·SV-2 갱신·100 ms 디바운스) · `presentation/{procedural,characters,camera}/**`(퍼즐 엔티티 메시·`frame_board`·소개 1.2 s·방향 화살표 — 계약 파일 `character_rig.gd` 제외) · `presentation/app/perf/quality_presets.gd` · `core/data/assets/asset_keys.json` · `tests/performance/budgets.json` · `core/application/coding/command_dispatcher.gd` · `tests/support/recording_rig.gd` · `tests/unit/coding/test_command_dispatcher.gd` · `tests/unit/presentation/{puzzle,board_frame}/**` — 13개. **첫날 스파이크**: `own_world_3d` 조명·그림자·안개(UI_UX_SPEC §4.6 미실측) | worktree |
| 2 | **P3-D 도구·UI 정적 검사·착수 묶음** | 아래 "P3 착수 묶음 배치"의 D 몫 · `tools/development/{ui_check.gd,asset_check.gd,auto_playcheck/**,build_windows_bench.sh}` · `tests/performance/launcher/**` · `tests/unit/tools/**` · `tests/integration/ui/**`(headless UX-A — 화면은 UIManager 화면 표에서 열거해 뒤에 생기는 화면도 자동 포함, 창 크기는 `UIManager.window_size_override`) — 6개 | worktree |
| 2 | **P3-E 실행 엔진** | `core/domain/coding/{program_interpreter,vm_frame,step_result,trace_entry,command,sense_result,failure_info,failure_codes,run_report,execution_limits}.gd` · `core/application/coding/**`(dispatcher 제외 — 상태 기계·세대·LIM-T·EC-W·즉시 실행·ExecutionDebugger·HeadlessRunner) · `localization/{ko,en}/coding.json`(`core.fail/warn/validate/debug/editor.drop/editor.palette.*`) · `tests/support/{scripted_world,recording_presenter}.gd` · `tests/unit/coding/test_{program_interpreter,execution_controller,execution_debugger}.gd` — 73개. 실제 보드가 필요한 25개는 G(ScriptedWorld로 ID 없는 확인은 해도 됨) | worktree |
| 3 | **P3-F 블록 편집기** | `presentation/editor/{block_editor,palette_view,program_area_view,block_view,drop_resolver,param_popover,insert_cursor,name_picker,block_counter}.*`(UI_UX_SPEC §5.1~§5.13 — 발판 타일 + 레일 §4.9, ▶ 해 보기·● 기록하기) · `assets/ui/icons/editor/**` · `localization/{ko,en}/editor.json` · `tests/unit/presentation/editor_blocks/**`(DropResolver 경계) · `tests/ui/test_block_editor_scenarios.gd` — SCN-03(창) | worktree |
| 3 | **P3-V 퍼즐 화면·실행 시각화** | `presentation/editor/{coding_editor_screen,board_frame,control_bar,top_bar}.*`(UI_UX_SPEC R/C 배치·제어 바 상태 표 §6.1) · `presentation/hud/**`(BoardOverlay: 강조 §6.2·순서 배지·발자국 §6.3·한 단계 정보 §6.4·속도 §6.5·잠금 §6.6·검증 §6.7·실패 패널 §6.8·경고 §6.9·힌트 카드 §6.10·박자 칩 §6.15·둘러보기 배너) · 단축키·움직임 줄이기 · `presentation/ui/**`(화면 등록·테마) · `assets/ui/icons/ui/**` · `localization/{ko,en}/puzzle.json` · `tests/integration/ui/test_puzzle_*.gd` · `tests/ui/test_puzzle_layout_windowed.gd` — UX-A03(창)·A07·A08·A10 | worktree |
| 3 | **P3-G 엔진 연동·흐름** | `core/**`(StageSession `bind_presenter`·팔레트·한도·힌트·신호 중계·편집 잠금, StageManager 초안 디바운스, GameManager P3 진입 C-4, 단계 2 엔진 결함 수정) · `presentation/{app,menus/pause,puzzle,camera,procedural}/**`(SceneManager PUZZLE 경로 ARCHITECTURE §7.4 · 일시정지 메뉴 WF-10 「다시 실행」「처음 자리로」 · 시험 씬 "견본 퍼즐 열기") · `core/data/assets/asset_keys.json` · `localization/{ko,en}/ui.json` · `tests/fixtures/modules/p3_*/**`(변형 견본 — 메커닉 18종·구름·기준 해답) · `tests/integration/coding/test_engine_rig_sync.gd`(IT-CE) · `tests/unit/coding/test_engine_on_board.gd`(보드가 필요한 엔진 25개) · `tests/integration/scene/test_puzzle_leaks.gd`(LK-T06) · `tests/performance/{bench/vm_microbench.*,test_vm_step_cost.gd}`(BENCH-07·PB-T07) — 42개 | worktree |
| 4 | **P3-H 조립·시연·측정** | 화면 ↔ 세션 ↔ 컨트롤러 ↔ 어댑터 ↔ 오버레이 연결 · ES-T01~T11(`tests/integration/coding/test_execution_safety.gd`, ES-T05는 `tests/ui/test_puzzle_windowed.gd`) · UX-A09(창) · **P1 변형 원형 재실행** IT-LO-03·IT-SL-03·IT-LO-06(`ui_tour.gd`에 퍼즐 상태) · BENCH-01 실제 퍼즐 장면 + **BENCH-09 A/B**(B = 비교용 임시 코드, Mock 표시 — PT-AB 준비) → `docs/release/perf/<날짜>_<device_id>_P3_puzzle_view_ab.md` · Windows 벤치 zip 갱신(BENCH-09 포함)+HOWTO · 시연 기록(준비·실행 강조·한 단계·실패 패널·경고·해 보기) · C6·W1 실측 | 메인(단계 3 병합 뒤) |
| 5 | 반박 검토 2명 | R-α 정확성·계약(CE 의미 — VM-1·EC 전이 표·세대·LIM-T·무한 반복 열쇠·구름 틱, 결정성, R-14, 변형 정직성 VR-2, 단계 0 계약 반영) / R-β UI·3D·테스트 판별력·성능(일부러 고장 낸 변이를 계획 ID가 잡는가, 창 모드, OD-17 접근성, 참고 서비스 비복제 UI_UX_SPEC §4.9, PT-AB 보고 형식) | 읽기 전용 |
| 6 | 수정 라운드 + 정본 반영 | 검토 지적 + 메모의 "정본 변경 요청" → CE·ARCH·DM·UI_UX·TEST_PLAN·PERFORMANCE_PLAN(계획 ID·합계 불변 — R4) · **C6·W1 타임아웃 = 실측 × 5**(문서·`ci_pipeline.py`·`run_tests.sh` 같은 커밋) | worktree |
| 7 | Queen + 사용자 | 커밋된 깨끗한 트리에서 `run_ci.sh --phase 3 --windowed` → `evidence/P3/` → PHASE3_REPORT(변형 실행 표 — P3 ⓥ + P1 원형 3건 run_id · 미구현(스텁) 표 · Mock/실제 구분 · PT-AB 행 · 사람 확인 대기) → 승인 대기 | — |

- 문장 카탈로그 소유: blocks(S → 단계 2부터 A) · coding(E) · editor(F) · puzzle(V) · ui(G). 표에 없는 파일은 그 단계에 소유자 없음 — 필요하면 Queen에게 요청.

### 단계 0 — 계약 목록 (ARCHITECTURE §13.1 "Phase 착수 계약")

1. **시그니처 스텁**(ARCHITECTURE §13.0 방식 — class_name·필드·시그니처, 본문 `not_implemented`/빈 값, `.uid` 함께 커밋): CE §2.2 BlockRegistry 전 API·PlacementCheck·PaletteItem·PaletteFlags·BlockHandlers.KNOWN · CE §3.2~§3.4·§3.9 ProgramModel 편집 API·ProgramNode·VariableDecl·SlotAddress·EditOp(ED-INS~ED-BATCH)·DragSource·DropTarget·ProgramChange · CE §4.1 ProgramValidator·ValidationContext · AR §5.11 ProgramInterpreter·StepResult · CE §9.6·§10.2 ExecutionDebugger·TraceEntry·StepInfo·ConditionExplanation·FailureExplanation · CE §6.12 HeadlessRunner(C-7)·InstantPresenter·VirtualClock · CE §8.2 `BoardSimulation.from_stage` · DM §6·§14 MechanicDefinition·CycleSpec·MechanicRegistry·TimedPlatformRule · StageEvaluator·AttemptFacts(C-5) · ExecutionController 즉시 실행 추가분(C-3).
2. **표현 경계 스텁**: `presentation/puzzle/puzzle_stage.{tscn,gd}`(정본 `setup(services, args)` — args = `{session}` + 선택 `rig`(D-057 CR-7)·`get_adapter()`·`get_camera_rig()`) · `BoardPresenterAdapter`(CommandPresenterPort 구현) · BoardView 상수 `CELL_SIZE 1.0`·`HEIGHT_STEP 0.5`(C-10) · `presentation/editor/coding_editor_screen.{tscn,gd}`(`setup(services, args)`·`get_3d_host() -> SubViewport`) · `BoardFrame`(C-8) · `BlockEditor`(UI_UX_SPEC §5.13 의도 신호 + `instant_requested`·`record_toggled`, `bind(program, registry, palette, limits)`·`set_locked`·`highlight`·`show_run_counts`) · `BoardOverlay`(`show_failure`·`show_warning`·`show_step_info`·`show_banner`·`clear`) · UIManager 화면 ID `&"coding_editor"`.
3. **테스트 대역 API**(`tests/support/`, CE §13.0): ProgramBuilder · BoardFixtures(`c(period, solid_ticks, phase)`) · RecordingPresenter · ScriptedWorld(C-12) · RecordingRig — 구현은 단계 1.
4. **정본 정정(계약 먼저)**: 부록 C C-1~C-16을 TEST_PLAN·UI_UX_SPEC·ARCHITECTURE·CODING_ENGINE·DATA_MODEL·PERFORMANCE_PLAN에 반영(각 문서 변경 이력 줄) + PERFORMANCE_PLAN MC-2 macOS를 CPU 사용률 기준으로(Q-M1). 계획 ID 수 불변(R4 — UX-A 이름 칸 추가·SCN-03 창 모드 표기만).

### P3 착수 묶음 배치 (PHASE2_REPORT §8)

| 항목 | 내용 | 맡는 곳 |
|---|---|---|
| Q-1 | `tests/performance/budgets.json` ↔ `asset_check.gd` `MESH_BUDGETS` 값 일치 시험 1개(분류 이름 대응 포함 — `hub_tree`↔`prop_tree` 등 이름이 다름) | D |
| Q-2 | PS-T08을 `assets/**` 전체로(규칙 C-13) | 규칙 단계 0 · 구현 D |
| quality_presets 주석 | `quality_presets.gd:34-37` medium 바이어스 문구 → 상수(0.2·법선 2.0)에 맞춤(C-16) | C(그 파일 소유) |
| Q-M1 | macOS MC-2 → CPU 사용률 기준 | PERFORMANCE_PLAN 개정 단계 0 · 런처 구현 D |
| N-M-02 · N-M-03 | `run_matrix.sh` `--out`·`--resume` 절대 경로 · `build_windows_bench.sh --step macos-local` 오류 줄 검사·무해 줄 셈 | D |
| Q-AUTO-2 | D-053대로 도구 쪽 이름 목록 유지 + 그 이름이 허브 씬에 있는지 보는 headless 시험(이름이 바뀌면 CI가 먼저 깨짐) | D |
| Q-FX3-2 | `analyze_playcheck.py`에 `cam_close`(카메라↔가슴 < 1.0 m) 검출기 + 파이썬 시험(고장 시험 포함, 개수 하한 갱신) | D |
| D-047 | gdlint·gdformat 재결정 → **켜지 않음 유지, P7에 경고 전용으로 재검토**(D-056) | 단계 0 |

## 위험

- **범위·임계 경로**: 301 ID + 편집기 UI + 퍼즐 3D — 지금까지 가장 큰 Phase. 임계 경로 = 척추(1) → E(2, 가장 큼) → G(3) → H(4). 완화: 값 객체·파서·디스패처·대역을 척추에서 먼저 고정, 실제 보드가 필요한 엔진 ID 25개를 G로.
- **정본·코드 엇갈림**(즉시 실행 EXPLORED · P3 퍼즐 진입 경로 · StageEvaluator 입력 계층 등 부록 C) — 단계 0에서 정본부터(D-053 방식). 병렬 중 발견되면 멈추고 요청.
- **SubViewport 실측 공백**: `own_world_3d` 조명·그림자 미실측(UI_UX_SPEC §4.6) + P2-M에서 M4는 `render_scale` 0.75·0.5가 1.0보다 느렸음 → SV-1 축소가 M4에서 역효과일 수 있다. C 첫날 스파이크, PT-AB 해석에 그대로 적는다(판정은 기준 기기).
- **PT-AB 기기**: 기준 저사양(Windows) 측정은 사용자 일정 — 보고형이므로 "판정 불가 + 해소 계획 + M4 참고"로 보고하고, REQ-UI-906 저사양 조건은 "미확인"으로 남긴다.
- **CI 시간**: C6 +135~320 s 추정(540~730 s) → 실측 × 5가 2,100 s를 넘을 가능성이 큼. W1도 UX-A03 조합·SCN-03·ES-T05로 1,200 s 규칙에 닿을 수 있음 — H 실측 → 단계 6 개정.
- **headless 프레임 시험 결정성**(IT-CE·ES — 트윈·`simulate_frames`·FakeClock): 고정 속도·고정 시드·외부 타임아웃, 표 구동 실패 메시지에 ID.
- **창 모드 게이트**: 화면 잠김이면 W1이 그리지 못함(P2 Q-FX3-4) — 잠금 풀림 대기 스크립트를 다시 쓴다.
- **독자 IP**: 블록 = 발판 타일 + 레일, 직소 맞물림·모자 블록 금지(UI_UX_SPEC §4.9, REQ-BRAND-016·017) — R-β 점검 항목.
- **공유 파일**: P1·P2 파일(composition_root·scene_manager·game_manager·pause_menu·camera·procedural·quality_presets·test_project_settings·localization 시험·ui_tour)은 단계마다 소유자 한 명. 새 `.gd`의 `.uid`는 만든 작업자가 커밋(P2 3168586 교훈). 새 문장 키는 ko·en 함께, 하드코딩 0(C4 i18n).
- **사람 몫**: 끌기 체감·실패 문구 톤은 자동으로 판정하지 않는다 → "사람 확인 대기"(D-052 방식)에 더한다.

## 부록 A — 계획 ID 배정 (P3 301개, 각 1회 — Queen 기계 대조 완료)

ⓦ = 창 모드, ⓥ = 변형 실행, ◐ = 일부만 변형.

| 작업자 | ID | 수 |
|---|---|---|
| P3-A | REG-T01~T09·T11~T14 · PM-T01~T26 · PV-T01~T39 | 78 |
| P3-B | SIM-T01~T54 · SC-T01~T18 | 72 |
| P3-C | CD-T01~T11 · PB-T05 · PB-T10 | 13 |
| P3-D | UX-A01ⓥ · A02ⓥ · A04 · A05 · A06ⓥ · A11 | 6 |
| P3-E | VM-T01~T29·T33~T37·T39~T41·T45 · EC-T01·T05~T11·T13~T15·T20~T32·T35~T37·T39 · DBG-T01~T06·T09 | 73 |
| P3-F | SCN-03ⓦ | 1 |
| P3-V | UX-A03ⓦⓥ · A07 · A08ⓥ · A10ⓥ | 4 |
| P3-G | IT-CE-01ⓥ·02~14·15ⓥ · LK-T06 · PB-T07 · (보드가 필요한 교차 케이스) REG-T10 · PV-T40 · VM-T30~T32·T38·T42~T44 · EC-T02~T04·T12·T16~T19·T33·T34·T38 · DBG-T07·T08·T10 · INST-T01 · INST-T02◐ | 42 |
| P3-H | ES-T01·T02·T03ⓥ·T04·T05ⓦ·T06~T09·T10◐·T11 · UX-A09ⓦ | 12 |
| **합계** | | **301** |

변형 실행 예정(보고서 "변형 실행" 표로 옮김):

| ID | 원형 입력 | 변형 입력 | 원형 재실행 |
|---|---|---|---|
| IT-CE-01·15 | W1 스테이지별 ★3 기준 해답 | 견본 모듈 `tests/fixtures/modules/p3_*/` 스테이지·기준 해답(메커닉 18종·구름) | P4 |
| UX-A10 | 모든 스테이지 × 해상도 | 견본 스테이지 + BENCH-01 최악 16×16 보드 | P4(W1)·P5(전 월드) |
| UX-A01·A02·A03·A06·A08 | 화면 19종 | P3에 있는 화면·상태(부팅·메인·설정·일시정지·퍼즐 준비/실행/실패/둘러보기) | P4·P6, 화면이 생길 때마다(IT-LO-06과 같은 방식) |
| ES-T03 | 실행 중 "월드로 돌아가기" → 허브 | 같은 `leave_stage` 경로, 목적지 = P3에 있는 화면(C-4) | P4 |
| ES-T10◐ | 섬·월드맵·메인 메뉴 | 메인 메뉴 = 원형, 섬·월드맵 = 변형(C-4) | P4 |
| INST-T02◐ | 즉시 실행으로 목표 충족 → StageResult 없음 | EXPLORED·배너·`exploration=true`는 원형. "StageResult 없음"은 평가 사슬(ST-1)이 P4라 P3에서는 자명 | P4 |
| (P1) IT-LO-03·IT-SL-03·IT-LO-06 | — | VR-4 원형 재실행 의무 → P3-H | P3 |

## 부록 C — 단계 0 계약 결정 (Queen D-056, 계획 작업자 검토 → Queen 원본 대조)

| # | 문제(근거) | 결정 |
|---|---|---|
| C-1 | SCN-03이 headless로 추출됨 — 이름 칸에 `(창 모드)` 없음(TEST_PLAN §3.14, 추출기는 이름 칸만 읽음). REQ-PROC-131은 W1 요구 | 이름 칸에 `(창 모드)` 추가(SCN-01·02와 같게). P3 창 모드 4개 |
| C-2 | UX-A01~A11 계획 이름이 비어 있음(UI_UX_SPEC §11.2에 이름 칸 없음) — ID-1 위반. 또 §11.2는 `tests/ui/`라 했지만 C6는 `tests/ui`를 돌리지 않음 | §11.2에 이름 칸 추가(R4 수 11 그대로): A01 `test_hit_areas_min_size` · A02 `test_hit_area_spacing_no_overlap` · A03 `test_no_clipping_or_overlap_matrix` · A04 `test_theme_min_font_sizes` · A05 `test_token_contrast_ratios` · A06 `test_one_primary_action_per_screen` · A07 `test_translation_keys_complete_and_short` · A08 `test_puzzle_board_not_covered` · A09 `test_input_latency_press_and_run` · A10 `test_board_fits_board_view` · A11 `test_fonts_cover_catalog_glyphs`. headless UX-A는 `tests/integration/ui/`, A03·A09만 `tests/ui/`(창) |
| C-3 | 즉시 실행 계약이 정본에 없음(CE §11 IX-3 "AR §5.11에는 아직 없음", AR State에 EXPLORED 없음, DM `started_by`에 `instant` 없음 — U-DM-20 보류) | AR §5.11에 `func instant_run(program: ProgramModel) -> Array[ValidationIssue]` · `State.EXPLORED`(맨 뒤에 추가 — 기존 순번 불변) · `signal exploration_goals_reached(generation: int)` · RunReport `exploration: bool`·`started_by = &"instant"` · CE §6.2 전이 표에 EXPLORED 행·열(IX-R1·IX-R4). ST-2 그대로 |
| C-4 | P3에 퍼즐로 들어갈 길이 없음(`game_manager.gd` T7 `enter_stage`는 WORLD_MAP·HUB에서만, 그 화면은 P4) | AR §5.14.2 T7 출발에 TEST_SCENE 추가 — debug·test·dev_scene 프로필 한정(T13과 같은 규칙). SceneManager PUZZLE 경로는 P3 구현, 디버그 시험 씬에 "견본 퍼즐 열기". P4 전까지 `leave_stage(HUB/WORLD_MAP)`은 T18로 되돌아감 → ES-T03·ES-T10의 그 목적지 행은 변형(원형 P4). 허브 경로를 P3로 당기지 않는다 |
| C-5 | StageEvaluator(domain) 입력 AttemptInfo가 application — domain → application 금지(AR §2) | `static func evaluate(stage: StageDefinition, report: RunReport, attempt: AttemptFacts) -> StageResult` + 새 domain 값 객체 `core/domain/stage/attempt_facts.gd`(attempt_index·hints_used_max_level·step_mode_used·failures_before_success·attempt_id). application의 AttemptInfo에 `to_facts` 메서드를 추가해 만든다(단계 0에서 AR에 선언). `stopped` 보고서 → `null`(SC-T11 "null 또는 NO_RESULT" 확정) |
| C-6 | StarRater·StageResult Phase 엇갈림(AR §13 P3 행은 StarRater 포함, TEST_PLAN ST-T는 P4, `stage_result.gd` 주석 "실제 구현 P4"인데 SC-T15는 P3에서 실제 필드 필요) | P3 = StageEvaluator + 실제 StageResult. StarRater는 시그니처만(별 계산·ST-T = P4). AR §13 P3 행은 정본 반영 단계에서 고침 — 요구 축소 아님(ST-T의 Phase는 원래 P4) |
| C-7 | HeadlessRunner 생성자 없음(AR은 `run()`만, MODULE_SYSTEM MT-119는 상속) | `func _init(blocks: BlockRegistry, mechanics: MechanicRegistry)`, 상속 가능, `run()`은 AR 그대로 |
| C-8 | "BoardView" 이름 둘(AR §7.2 = 타일 MultiMesh·PB-T05 / UI_UX_SPEC §4.3 = 화면 사각형 SubViewport 크기 계산) | 3D 노드 = `presentation/puzzle/board_view.gd` BoardView, 화면 사각형 = `presentation/editor/board_frame.gd` BoardFrame(AR §7.2 트리 이름). UI_UX_SPEC 문구는 정본 반영 때 |
| C-9 | SubViewport 갱신 모드 충돌(UI_UX_SPEC "ALWAYS" vs PERFORMANCE_PLAN SV-2·PB-T10 "편집 중 30 Hz, 모달·일시정지 DISABLED"), PB-T10이 `high` 편집 중 매 프레임을 빠뜨림 | SV-2가 정본(R3 AR3-017 반영본). PB-T10 기대에 `high` 열 추가, UI_UX_SPEC 줄 정정 |
| C-10 | IT-CE-05가 가리키는 "ARCHITECTURE BoardView 규약"이 없음(높이 한 단 0.5 m는 GAME_DESIGN·AR 다른 곳에 있음) | BoardView 상수 `CELL_SIZE = 1.0`·`HEIGHT_STEP = 0.5` + AR §7.2에 한 줄 |
| C-11 | UX-A03 행렬 범위(UI_UX_SPEC 전 화면 × 14 해상도 × 3 배율 × 3 언어 × 2 글자 크기 vs TEST_PLAN P4 게이트 부분집합·P7 전체) | P3·P4 = P4 부분집합(종횡비마다 2 + 1280×720) × 3 × 3 × 2, 전체 행렬은 P7. 기준 이미지는 지금 있는 화면만 |
| C-12 | ScriptedWorld가 목표를 대본으로 못 씀(CE §13.0) | 기본 `evaluate_goals` = `[]`(목표 없음 → 프로그램 끝 = 성공), 선택적 목표 대본. 실제 보드 의미가 필요한 25개 ID는 P3-G |
| C-13 | PS-T08을 `assets/**`로 넓힐 때 자체 제작 자산 처리 없음(Q-2, 척추가 블록 아이콘 30개 추가) | `assets/**`의 모든 파일(`.import`·`.uid`·`.gitkeep` 제외)은 `assets/THIRD_PARTY.md` 표 행이나 새 "자체 제작" 목록(경로 접두어 허용)에 있어야 한다. 기존 오디오 대장 시험은 그대로 |
| C-14 | PB-T07(BENCH-07 1,000회)이 C6에 약 60 s 추가 | C6 안에서는 100회(기록 전용 "판정 아님"), 1,000회는 H 측정 실행. 직전 값은 `build/perf/`에 두고 50 % 비교 |
| C-15 | C6·W1 타임아웃(실측 × 5 규칙) | 단계 6에서 H 실측으로 개정 — 문서·`ci_pipeline.py`·`run_tests.sh` 같은 커밋 |
| C-16 | `quality_presets.gd:34-37` 주석이 상수(SHADOW_BIAS 0.2·NORMAL 2.0)와 다름 | 주석만 고침(P3-C) |
| D-047 | gdlint·gdformat 재결정 | **켜지 않음 유지**(gdtoolkit 4.5.0이 이미 쓰는 문법 `@abstract`·형 붙은 반복 변수를 못 읽을 수 있음 = 거짓 실패, 도구 사슬 추가, 정확성은 V3·경고=오류·계층 검사·반박 검토·변이가 맡음). P7에 경고 전용으로 다시 본다 |
| Q-AUTO-2 | 자동 점검 도구가 기대는 노드 이름 | 도구 쪽 목록 유지 + 그 이름이 허브 씬에 있는지 보는 headless 시험(P3-D) |

## 단계 진행 기록 (Queen)

- **착수(2026-12-07)**: 사용자 결정 D-055(OD-13~17 권장안) · Queen 결정 D-056(부록 C). 계획 작업자의 ID 배정 301개를 `planned_tests.json`과 기계 대조(중복·누락·초과 0), C-1·C-2(추출 결과)·C-3·C-4·C-5(정본·코드 원문)를 Queen이 직접 확인.
- **단계 0·1 병합(d2aebb0, ff — P3-S)**: 정본 정정 C-1~C-15·Q-M1·D-047(AR 0.9.6·CE 0.4.1·DM 0.7.4·UI_UX 0.4.4·TP 0.7.8·PP 0.5.1) + 시그니처 스텁 39개·`.tscn` 2개 + 척추(blocks.json 30종·자체 제작 블록 아이콘 30개·`core.block.*` ko·en 99키·BlockRegistry 등록·조회·ProgramModel 읽기 API·DATA_MODEL §10 값 객체 왕복·BoardSnapshot 정규 직렬화·CommandDispatcher CD-1~5·InstantPresenter·VirtualClock·대역 5종·척추 시험 34개, `@test-id` 0). Queen 대조: 작업자 CI `20261207T085639Z-a640166-ohw1` PASS 621(G1 깨끗·L1 0·T1 PASS), 계약 diff(State.EXPLORED 맨 뒤·`instant_run`·T7 시험 씬·AttemptFacts·HeadlessRunner `_init`), 아이콘 = 자체 제작 단순 도형·대장 "자체 제작" 목록, 더한 줄 개인 경로 0. 첫 CI는 아이콘 `.import` `svg/scale` 1.0(TX-2 = 2.0)으로 FAIL → 고쳐 PASS. **Queen D-057**(계약 변경 요청 처리): CR-1 EditOp = 한 클래스·`kind` 14종·종류별 정적 생성자(계획의 "8종"은 잘못 셈 — CE §3.2 전부) · CR-2~6·8~17 제안대로 · CR-7 정본 `setup(services, args)` 유지 · CR-16 RecordingRig extends FakeRig · CR-18 StarRater `rate` 스텁(구현 P4) · Q-1 실패한 즉시 실행 = 보통 ENDING → FAILED, `run_concluded(exploration=true)`를 ST-2가 건너뜀(CE IX-R6) · Q-2 다른 프로필 = `not_allowed` · Q-4 UI_UX_SPEC 화면 사각형 뜻의 BoardView → BoardFrame(22·WF-06 1·WF-08 7곳). 이어서(단계 1 요청): **CR-19** 블록 이름 글자 수 초과("~할 때까지 반복"·"목표에 도착했나?" > UX-R12 8자) → "될 때까지 반복"·"목표에 왔나?"로, 한 줄 설명 30자 초과 10개는 `desc` = 첫 문장·`help` = 전문 규칙을 CE §1.5에 — **P3-A**(blocks 카탈로그 소유)가 CE §1.3·`blocks.catalog.json`·`blocks.json`·ko 카탈로그를 함께 · CR-20 `preload` 꼴 수용 · `call_fn`·`BoardFixtures.simulation(mechanics)` 수용 · Q-6 `BoardSnapshot.state_key(cycle_lcm)`·`MsgCodec`은 단계 6 정본 반영(DM §10.5·§14) · Q-7 함수 그림 이름 키 `core.func.preset_a~h` = **P3-A**(ko·en `blocks.json`).
- **단계 2 병합(5b38f26)**: P3-D(43438c1, ff) → P3-A(73124fe) → P3-C(3723d3a) → P3-B(17e55fc) → P3-E(5b38f26). 작업자마다 Queen이 그 실행의 `verdict.json`·`required_tests.json`에서 자기 ID(D 6·A 78·C 13·B 72·E 73)가 `missing_in_source`·`not_executed`·`failed` 0인지, G1 깨끗한 트리인지, 더한 줄 개인 경로 0인지, 메인과 겹치는 파일 0인지 대조. P3-C 스파이크 그림(SubViewport medium·high glow) 직접 확인. P3-B의 행 밖 커밋(`board.json`·L10N-T03 두 줄)은 diff를 읽고 수용(시험 완화 아님 — 코드 쪽과 같은 자산 키 규칙). **메인 합친 실행 `20261207T101029Z-5b38f26-vwoh`**(`--phase 3` headless): testcase 896 · 실패 0 · R1 missing 59(= 단계 3·4 몫 G 42 + F 1 + V 4 + H 12) · R3 = 창 모드 P1·P2 5개 실행 안 됨만 · 나머지 전부 pass · G1 깨끗. 변이: A 9 · B 17 · C 10 · D 19 · E 20 모두 잡힘(B의 살아남은 변이 2개는 시험 보강 뒤 잡힘). C6 소요는 작업자 동시 실행 부하로 흔들림(406~577 s) — 조용한 실측은 P3-H. 결정 = **D-058**.
- **단계 3 병합(782c481)**: P3-F(5e555a8) → P3-F 후속(868dfdd, ff — P3-V UX-A03가 찾은 Compact 머리줄 제목 말줄임 결함 수정: ▲를 아래 띠로·"내 코드" 제목을 내용 맨 위 줄로·맞춤 라벨 85 %·말줄임 없음) → P3-V(a937708) → P3-G(782c481). 작업 중 Queen 조율: 문장 키 소유(V = 제어 바·`core.ui.restart|reset`, F = 프로그램 영역) · `program_*` 단축키 F5~F8·F1 배정(1156d28, OD-17 채택) · ko `sense.blocked.height` 24자(ee88a57) · D-059·D-060(기준을 카메라에 맞춰 낮추지 않음 — 카메라를 고침). Queen 대조: 작업자마다 `verdict.json`·`required_tests.json`(자기 ID), G1, 개인 경로, 겹치는 파일. 그림 확인 — 편집기(발판 타일 + 레일, 홈·모자 블록 없음, 끌기 미리 보기)·Compact 영어 제목 · 퍼즐 화면 Regular 준비·Compact 실패(나란히 배치, 실패 패널 "아깝다!" + 원인 + 해 볼 것 + "고쳐 볼게", 구멍 칸 주황 고리). V 그림의 빈 블록 상자·보코 없음 = 대역 사용(조립은 P3-H). P3-G 범위 밖 커밋 1(P1 시험의 스텁 기대 `not_implemented` → `no_hint`) 수용. 결정 = **D-059·D-060·D-061**.
- **단계 3 합친 실행(7b68721)** `20261207T115327Z-7b68721-aubm`(headless `--phase 3`): R1 missing 12(= P3-H 몫 ES-T01~T11·UX-A09) · R3 = 창 모드 7개 실행 안 됨 + UX-A10 1줄(hills_8x8 Compact 깊이 31.9 < 32 — D-062) · 그 밖 pass · G1 깨끗. P3-G 카메라 가운데 맞춤으로 UX-A10 문제 3줄 → 1줄. **단계 4를 둘로**: P3-H 조립(worktree) → 병합 → P3-M 측정(조용한 때) — `PHASE3_STEP4_BRIEF.md`.
- **단계 4 조립 병합(0036039, ff — P3-H)**: 퍼즐 화면 ↔ 세션 ↔ 컨트롤러 ↔ 오버레이 ↔ 편집기 연결 · PuzzleStage 실제 보코 리그 · 일시정지 메뉴 목적지 규칙(D-061) · ES-T01~T11·UX-A09 · VR-4 원형 재실행 IT-LO-03·IT-SL-03·IT-LO-06 · D-062 탐침 · ShellFixture 벽시계 대기 · 시연 그림 `evidence/P3/h_*.png` 9장. 조립에서 드러나 고친 결함: 경고 "앗!" 말풍선 안 뜸 · 즉시 실행 실패 패널 없음 · 「처음 자리로」 뒤 실행 표시 남음 · 목표 칩 실행 중 갱신 없음 · UX-A03 판정이 스크롤로 가려진 타일을 화면 밖으로 셈(N-H14). Queen 대조: headless `20261207T125126Z-dfba032-3dmj`(R1 missing 0 · R3 창 모드 9개만 실행 안 됨 · failed 0 · G1 깨끗) · 창 `20261207T131732Z-06b4929-4zgm`(잠김 Yes — R1·R2·R3 pass 428/428, W1은 P2 그리기 측정 testcase 4개만 실패) · 더한 줄 개인 경로 0 · 그림 9장 직접 확인. 결정 D-063. 다음 = P3-M 측정.
- **단계 4 측정 병합(579a855, ff — P3-M)**: 바깥 부하(최대 load 30 — 이 작업과 무관)를 load ≤ 4까지 기다려 측정. C6 3회(476.2 · 498.2(부하 — 제외) · 468.0 s) → 제안 2,400 s · W1 = 창 실행 대기(잠긴 화면에서 P2 그리기 suite 실패) · Q-G2 원인 분해(무한 반복 열쇠·할당·디버거)와 실제 퍼즐 200단계 프레임 109.6 ms · PT-AB 보고서 `docs/release/perf/2026-12-07_M4-DEV_P3_puzzle_view_ab.md`(50/50 실행, 판정 불가 — A 유지) · Windows zip 새로 만듦(커밋 안 함) · 자동 점검 창 실행(M14 `cam_close` 통과). Queen 대조: 검증 run `20261207T155810Z-11bd64d-mg9w`(R1 missing 0 · R3 창 모드 9만 · failed 0 · G1 깨끗) · 소유 경로 · 개인 경로 0. 결정 D-064.
- **단계 5 R-α(읽기 전용, Godot 실행 없이 — 측정과 동시에)**: important 3 · nit 9 · 정본 어긋남 7 → `PHASE3_REVIEW.md`. important 3건은 Queen이 코드로 확인. R-β는 변이 실행이 필요해 측정 뒤에 시작.
- **단계 5 R-β(worktree — 변이 23개 직접 실행, 화면 잠김으로 headless만)**: 살아남은 변이 18 · important 7(키보드 덫 · Run 중 변수 값 · 꼬리표 가림 · 「모두 지우기」 · 실패 패널 높이 · 3D 움직임 줄이기 · 구름 박자 구슬) + 판별력 구멍 → `PHASE3_REVIEW.md` §3. Queen이 important 5건을 코드로 확인.
- **단계 6 착수 준비**: 읽기 전용 조사로 변경 요청 111항목(완료 25 · 남음 86) → `PHASE3_STEP6_INVENTORY.md` · 결정 D-065 · 지시 `PHASE3_STEP6_BRIEF.md`(계약 C6-1~C6-7, 6a = P3-I·J·L·N 동시, 6b = P3-K).
- **단계 6a 병합(8e950f9)**: P3-N(355240a, ff — UI_UX 0.4.5·PP 0.5.2·GD 0.4.3) → P3-L(f0f6f4b — CE 0.4.5·AR 0.9.9·DM 0.7.5·MS 0.7.3) → P3-I(f7353ad — M1 프레임 비용 549.67 → 20.82 µs/단계·표현 기준 목표 진행·ENDING 감시·R-α 엔진 몫·변이 26 모두 잡힘) → P3-J(8e950f9 — 키보드 초점 사슬·실행 중 변수 띠·꼬리표 비가림·「모두 지우기」·실패 패널 상한·3D 움직임 줄이기·박자 구슬·실행 시각화 P3 범위·이름 인수 번역·변이 43 모두 잡힘·새 그림 `evidence/P3/s6_*` 6장). 작업 중 Queen이 정본 병합 사실·맞춤 사항(표현 완료 기준·merge 필드·ENDING tick·1 ms 해상도)·결정(Q-N2·Q-L1)을 일하는 작업자에게 바로 전달. 결정 D-066. 다음 = 6b P3-K(도구·측정·변이 다시 돌리기·정본 마무리).
- **단계 6b 병합(3ebf38e — P3-K 096e771)**: 도구·측정·변이 다시 돌리기·정본 마무리(CE 0.4.6 · AR 0.9.10 · DM 0.7.6 · UI_UX 0.4.6 · PP 0.5.3 · TP 0.7.9). M1 고친 뒤 실제 퍼즐 VM 프레임 109.6 → 1.42 ms(M4 — 판정 불가) · R-β 살아남은 변이 18/18 잡힘 · R-14 ② 켬 · C6 2,400 s · BENCH-07 방법 v2 · D3 검사 도구 규칙 · 보이는 사각형 판정(CR-F4). 새로 드러남 = 결함 K-D1(Compact 실행 중 ↷ 잘림) · 창 프레임 회귀 +22~27 %. 결정 D-067 — 둘 다 **게이트 전 수정 라운드 P3-J2**에서 고친 뒤 단계 7.
- **게이트 전 수정 병합(f2c22dc — P3-J2 31f94f4)**: 결함 K-D1 고침(Compact 실행 중 🔒 칩 = 기록하기 자리에 아이콘만, UX-A01 크기 예외 0줄) · 창 프레임 회귀 원인 = 단계 6a 화면 코드(벤치 방법 몫 없음) → 바뀐 것만 다시 그림 · 작은 모양 묶어 그리기, 실행 중 p50 low 3.270 · medium 3.353 ms(P3-M 대비 −23 · −25 %, M4 참고) · CR-K1 끝 · UI_UX 0.4.7 · 새 Windows 측정 zip `0e175d9`. 결정 D-068 — 다음 = **단계 7 창 게이트**.
- **단계 7 게이트 1·2회차 FAIL(`8df99da`)**: UX-A03 · UX-A09가 "창이 그릴 수 없음"으로 실패(나머지 필수 426 · 게이트 6행 시험 · P2 그리기 suite 통과). 원인 = GdUnit 명령줄 도구가 창을 최소화하는데 P3 창 suite 둘이 되살리지 않음(전 실행은 모두 잠긴 화면이라 드러나지 않음). 결정 D-069 — 시험 2파일 고침(고치기 전 실패 · 고친 뒤 통과 확인) 뒤 3회차.
- **단계 7 게이트 3회차 PASS(`e02fb8f` — `20261207T234023Z-e02fb8f-wpr6`)**: 필수 428/428 · 창 14/14. 이어 W1 실측 중 ES-T05 시간 하한 흔들림 1회(88 ms < 90) → 결정 D-070 — 하한을 명세 100 ms − 가장 긴 프레임으로(변이 2개 잡힘 · 9회 연속 통과) · W1 타임아웃 1,200 s 그대로. 고친 커밋에서 4회차.
- **단계 7 게이트 4회차 PASS(`7bd5c34` — `20261208T000521Z-7bd5c34-l6fe`)**: `CI_VERDICT RESULT: PASS failed_checks=0` · 필수 428/428 · 테스트 1,064 + 창 14(화면 풀림 — P2 그리기 4 포함) · G1 깨끗 · 게이트 6행 시험 모두 통과. 증거 `evidence/P3/20261208T000521Z-7bd5c34-l6fe/`. 결과 보고 `PHASE3_REPORT.md` → **사용자 승인 대기**.
