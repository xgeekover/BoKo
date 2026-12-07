# Phase 3 메모 — P3-G 엔진 연동·흐름 (단계 3) (작업자 메모, 정본 아님)

> 지시: Queen → P3-G(2026-12-07). 읽은 것: `PHASE3_STEP3_BRIEF.md` 전부(§3 P3-G 덧붙임 ①~⑤) · `PHASE3_STEP2_BRIEF.md` §1~§4 ·
> `PHASE3_PLAN.md`(작업 분해 단계 3 P3-G 행 · 부록 A P3-G 42개 · 변형 표 · 부록 C C-4·C-5·C-12·C-14) · `PHASE3_NOTES_{A,B,C,E,S}.md`(정본과
> 다르게 한 곳·나에게 넘긴 요청 — N-B12·Q-B1·CR-B3, N-C11·N-C14, N-E12·N-E15·N-E21·CR-E3·CR-E4) · 정본 CODING_ENGINE v0.4.3 §6(§6.9 포함)·§8·§11·
> §13(내 ID 표) · TEST_PLAN v0.7.8 §3.4·§3.9·§3.13·§5.7 · ARCHITECTURE v0.9.7 §5.14.2(T7·T13·T14·T18)·§5.14.3·§5.14.5·§7.4 · PERFORMANCE_PLAN
> §5.7·§7 BENCH-07 · UI_UX_SPEC WF-10. 기준 커밋 `bb3435e`(worktree = main 끝 확인). 브랜치 `worktree-agent-a70737c86189571cc`.
> Queen 알림(작업 중): 일시정지 「다시 실행」「처음 자리로」 키 = P3-V `puzzle.json`의 `core.ui.restart`·`core.ui.reset`(ui.json에 두지 않음) ·
> 마지막 CI 전에 main(1156d28) 병합 · **덧붙임**: `presentation/camera` 소유 — 보드 카메라 맞춤을 투영한 상자 가운데로(P3-V 실측 79 %) + ID 없는 시험(§3 N-G23).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `bb3435e` |
| A. core 연동(StageSession·StageManager·GameManager·ExecutionController·HintDefinition·AttemptInfo) | 완료 | `48d65cc` |
| B. presentation(PuzzleStage tick·SceneManager PUZZLE·Main poll·일시정지 메뉴·시험 씬·EntityView/BoardView 대조 표) | 완료 | `48d65cc` |
| C. CR-B3 `core.visual.*` 18개 + 대조 시험 | 완료 | `48d65cc`·`415127b` |
| D. 견본 모듈 `tests/fixtures/modules/p3_engine/engine_lab`(8 스테이지) | 완료 | 메커닉 18종·구름·3별 기준 해답 |
| E. 계획 ID 42개 | 완료(전부 통과 — §6) | IT-CE 15 · 엔진 보드 25 · LK-T06 · PB-T07 |
| F. 결함 수정(N-G08 실험 블록) | 완료 | `415127b` |
| G. 변이 · main 병합 · run_ci `--phase 3` | 완료 | §7·§8 — 1회째 매개변수 시험 3개가 추출되지 않아 고침(N-G22), 마지막 run `20261207T110934Z-3b2b93a-f6h4`: 내 ID 42 실행·통과, 실패 검사 = R1(남의 ID)·R3(창 모드 + L10N-T03)·V2·V5(L10N-T03 — Q-G1) |
| H. (Queen 덧붙임) 보드 카메라 투영 가운데 맞춤 + 시험 | 완료 | N-G23 |

## 2. 만든 것

| 파일 | 내용 |
|---|---|
| `core/application/stage/stage_session.gd` | P3 실행 연결: `get_palette`(PaletteSpec.from_dict)·`get_limits`(merge, 범위 밖 = Core 기본 + WARN)·`bind_presenter`(1회 — CommandDispatcher·ExecutionDebugger·ExecutionController, `logger`(CR-E4)·`set_cloud_params`(CR-E3)·`next_hint_level`, 그다음 prepare 1회)·`prepare()`+`prepared` 신호·`request_hint`(1→2→3 유지, `no_hint`)·신호 중계(run_started·run_concluded·run_finished, 편집 원본 changed → program_changed)·편집 잠금(CE §3.5)·시도 기록 · 보조 `attach_engine`·`cloud_params()` |
| `core/application/stage/stage_manager.gd` | 월드 = `BoardSimulation.from_stage`(실패 = WARN + 빈 보드 — N-G04) · `attach_engine` · 초안 디바운스(`DRAFT_DEBOUNCE_MS` 1500, `poll()` — Main) · close_stage가 기다리던 초안까지 · `allow_experimental`(N-G08) |
| `core/application/game/game_manager.gd` | T7 출발에 시험 씬(C-4 — `debug·test·dev_scene`, 그 밖 = `not_allowed`) |
| `core/application/coding/execution_controller.gd` | goals_not_met의 `node_id`(마지막 보이는 단계 문장)·`command_seq`(마지막 명령)를 채움 + P3-E 임시 대체(`_goals_not_met_fallback`) 걷어 냄 · `allow_experimental`(N-G08) |
| `core/domain/stage/hint_definition.gd` · `core/application/stage/attempt_info.gd` | P1 스텁 → 구현(DM §7.8 꼴 검사·왕복 / `to_facts`) |
| `core/data/assets/asset_keys.json` | `core.visual.*` 18개(kind visual — CR-B3, N-G07) |
| `presentation/puzzle/puzzle_stage.gd` | setup에서 `session.bind_presenter(어댑터)` · `_process` → `controller.tick` · 메뉴 일시정지(overlay_changed → pause/resume(&"menu")) · 포커스(auto_pause_on_focus_loss) · 설정 속도 · `teardown()` · `get_controller()` |
| `presentation/puzzle/{board_presenter,entity_view,board_view}.gd` | `command_started` 신호(관찰용) · `EntityView.primary_generator`·`KNOWN_TYPES`·`SCRIPT_PATH` · `BoardView.SCRIPT_PATH` |
| `presentation/app/scene_manager.gd` | PUZZLE 경로(S3 `puzzle_stage.tscn` stage 범위 request_async → S5 `replace(&"coding_editor", {session})` → `get_3d_host()` 안 PuzzleStage, 호스트 없음 = S6 `puzzle_host_missing`) |
| `presentation/app/main.gd` · `composition/composition_root.gd` | 매 프레임 `stage_manager.poll()` · `stage_manager.allow_experimental = platform.is_debug_build()` |
| `presentation/menus/pause/pause_menu.gd` | 퍼즐(PUZZLE·RESULT + 컨트롤러 있음)에서 「⟳ 다시 실행」「↺ 처음 자리로」 한 줄(272×80, 간격 16 — WF-10) |
| `presentation/app/debug/test_scene.gd` · `localization/{ko,en}/ui.json` | 「견본 퍼즐」(`core.ui.test_scene.open_sample` — ko "견본 퍼즐" / en "Sample puzzle") → T7 |
| `tests/fixtures/modules/p3_engine/engine_lab/**` | 견본 모듈(아래 §5) |
| 시험 | `tests/integration/coding/test_engine_rig_sync.gd`(IT-CE 15) + 도우미 `puzzle_rig_harness.gd` · `tests/unit/coding/test_engine_on_board.gd`(25) · `tests/integration/scene/test_puzzle_leaks.gd`(LK-T06) · `tests/performance/test_vm_step_cost.gd`(PB-T07) + `bench/vm_microbench.gd`(BENCH-07) · ID 없음: `tests/unit/presentation/puzzle/test_visual_asset_keys.gd`(CR-B3 2) · `tests/unit/application/stage/test_stage_session_engine.gd`(7) · `tests/integration/app/test_puzzle_flow.gd`(6) |

### 실제 / 스텁 / 대역 사용

| 시험 | 실물 | 대역 | 스텁 |
|---|---|---|---|
| IT-CE-01~15 | PuzzleStage 씬(BoardPresenter·ActorView·EntityView·BoardPresenterAdapter) · StageSession이 만든 ExecutionController·CommandDispatcher·ExecutionDebugger · BoardSimulation · 실제 절차 리그(RigFactory `core.rig.boko`) · 제품 조립 TestServices(real_catalogs·real_assets) · HeadlessRunner(IT-CE-15 — 제품 InstantPresenter + VirtualClock) | FakeClock · MemoryLogSink · RecordingRig(IT-CE-03·11·13만) · 시험 안 기록 하위 클래스(RecordingWorld·TapRunner — HeadlessRunner `_make_world` 상속 지점) | 없음 |
| 엔진 보드 25 | BoardSimulation(실제 Core 메커닉 표) · 실제 blocks.json(REG-T10 = P3-A 픽스처) · VM·컨트롤러·디버거·StageSession(DBG-T07)·HeadlessRunner(EC-T38) · 제품 대체 InstantPresenter·VirtualClock | FakeClock · 시험 안 기록 하위 클래스(TapWorld·CountingDebugger·CountingPresenter) | 없음 |
| LK-T06 | IT-CE와 같은 조립 | FakeClock · MemoryLogSink | 없음 |
| PB-T07 | 제품 HeadlessRunner(InstantPresenter·VirtualClock·BoardSimulation·VM) | 없음 | 없음 |
| ID 없는 흐름 시험 | GameManager·StageManager·StageSession·일시정지 메뉴·시험 씬 · ④ 실제 셸(ShellFixture) | SceneManager 자리 대역(on_route_finished — flow_support와 같은 방식, ①~③) | **CodingEditorScreen.get_3d_host = null(P3-V 단계 3)** — ④는 호스트 유무로 계약 쪽을 고른다(N-G13) |

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-G)

- **N-G01 StageSession 생성자 불변 + `attach_engine`**: AR §5.14.5 생성자에는 BlockRegistry·ClockPort·BokoLog가 없다 → StageManager가 생성 직후 `attach_engine(blocks, mechanics, clock, logger, allow_experimental)`로 넣는다. 넣지 않은 세션(P1 단위 시험 조립)의 `bind_presenter` = null.
- **N-G02 bind_presenter = 만들기 + prepare 1회**: 처음 상태 스냅숏(EC-T01 — 이 world로 처음 prepare할 때)을 세션을 연 그 상태로 잡고 표현을 처음 자리로 sync_to. 화면의 Run·Step 앞 prepare는 따로 부른다(CE §6.3).
- **N-G03 세션 보조 공개 이름**(더하기만): `attach_engine` · `prepare()` · `prepared(issues)` 신호 · `cloud_params()`. StageManager `poll()`·`is_draft_pending()`·`allow_experimental` · ExecutionController `allow_experimental` · BoardPresenter `command_started` · PuzzleStage `get_controller()`·`teardown()` · EntityView `primary_generator`·`KNOWN_TYPES`·`SCRIPT_PATH` · BoardView `SCRIPT_PATH` → CR-G2.
- **N-G04 보드를 만들 수 없는 스테이지**: `from_stage` 실패면 세션은 열고 빈 `BoardSimulation.new()` + WARN `stage_board_invalid`(범주 exec). 이유: P1 견본 모듈(`tests/fixtures/modules/valid` — actor의 cell·goals의 all 목록인 옛 꼴)과 InMemoryModuleSource 스테이지로 도는 P1·P2 흐름 시험(IT-SL·IT-LO·LK)이 open_stage를 그대로 쓴다. 내용 규칙(G7)은 P4 모듈 검증기 — 거기서 막히면 이 길은 쓰이지 않는다.
- **N-G05 `prepared` 신호**: 일시정지 메뉴 「다시 실행」처럼 화면 밖에서 prepare한 검증 문제를 퍼즐 화면(P3-H 연결)이 말풍선(UI_UX_SPEC §6.7)으로 보이게.
- **N-G06 초안 디바운스**: 편집 → `program_changed` → `DRAFT_DEBOUNCE_MS`(1.5 s, ClockPort) 뒤 `SaveManager.put_draft`(메모리 + 그쪽 30 s 저장 디바운스 SM-4). 만기 확인 = StageManager의 `poll()`을 Main이 매 프레임(save.poll 앞 — 같은 프레임 저장 디바운스에 실린다). 시계 없는 조립은 바로 put. close_stage는 기다리던 것까지 넣고 바뀌었으면 save_now(P1 규칙 유지, "열 때와 같은데 디바운스 초안이 남은" 경우도 지금 값으로).
- **N-G07 `core.visual.*` source(CR-B3)**: 메시 생성기로 그리는 16종 = `procedural:` + 그 종류의 대표 생성기(EntityView.primary_generator — setup이 같은 함수로 몸통을 만든다 · BoardView.TILE_PIECES). 생성기가 없는 2종 = 그 모습을 만드는 Core 스크립트 `res://`(npc → `entity_view.gd`(리그 `core.rig.npc_basic`으로 그림), void → `board_view.gd`(그리지 않음)). `procedural:npc_basic`이 자연스럽지만 P2 시험 `test_asset_keys_file_is_valid_and_every_procedural_source_has_a_generator`가 rig 밖 종류를 메시 생성기로만 대조해 실패한다(내 소유 밖) → CR-G1. 대조 시험(ID 없음)이 두 표 + source = 표현 코드 함수를 본다.
- **N-G08 결함 수정 — 실험 블록**: 디버그 빌드 팔레트는 실험 블록을 보이는데(PaletteFlags.debug_build, CE §2.6) 컨트롤러 검증(`_validate`)이 `ValidationContext.allow_experimental`을 늘 false로 둬 그 블록을 실행할 수 없었다(원인: 컨트롤러가 빌드 종류를 알 길이 없음). → `ExecutionController.allow_experimental`(기본 false = 릴리스와 같음 — REG-T14 그대로), StageManager → 세션 → 컨트롤러, 조립 루트 = `platform.is_debug_build()`. REG-T10이 이 길을 본다.
- **N-G09 goals_not_met "어디서"**: `node_id` = 마지막 보이는 단계(node_entered)의 문장 — CE §10.3 "마지막 블록 옆 '여기서 끝났어'", `command_seq` = 마지막으로 디스패치한 명령(없으면 −1). 반복으로 끝나면 마지막 머리(그 반복 블록) → CR-G4.
- **N-G10 IT-CE 프레임 진행**: TEST_PLAN §3.4 "씬 러너 simulate_frames"는 실시간 프레임을 기다린다 → 결정성 위해 같은 Tween·tick 경로를 FakeClock.advance(ms) → `BoardPresenter.advance`(Tween.custom_step, 속도 배율 적용) → `controller.tick` 순서로 돌린다(PuzzleStage._process는 그동안 불리지 않음 — tick은 한 곳). 속도 기본 3.0(§3.4), IT-CE-14만 1.0(표). IT-CE-10·LK-T06만 실제 트리 프레임(queue_free)을 기다린다 → CR-G3.
- **N-G11 IT-CE-01·15 변형 입력 경로**: 견본 모듈을 TestServices 모듈 출처로 부팅 → `StageManager.open_stage` → 기준 해답(스테이지 `reference_solutions[0]`)을 편집 원본에 `EditOp.insert_node`로(같은 스테이지를 다시 열어 초안이 복원되면 그대로) → PuzzleStage. IT-CE-15의 headless 쪽 = 같은 편집 원본의 `HeadlessRunner`(상속 대역 TapRunner — `_make_world`로 이벤트 기록). 비교 = 화면 `get_normalized_run_ms()` ≤ headless `duration_ms`(속도 1.0이라 1배속 환산과 같음) · 이벤트열 to_dict · 끝 스냅숏 · ended_by.
- **N-G12 BENCH-07 값**: `vm_us_per_step` = (전체 µs − 실행마다 조립 비용) ÷ 단계, 조립 비용 = 같은 스테이지 빈 프로그램 평균. raw(조립 포함)도 적는다. 묶음 크기는 `repeat_times.count` 상한 20·단계 한도 안으로(감지 최악 20×10, 명령 없는 반복 20×20×2, 12겹 = 11겹 repeat(1) + wait — 슬롯 깊이 12). 결과는 `build/perf/vm_microbench_<회수>.json`, PB-T07 이력 `build/perf/vm_step_cost_history.json`(같은 기기 = OS·CPU 모델, 50 % 넘게 느려지면 표준 출력 경고 줄 — push_warning 안 씀).
- **N-G13 PUZZLE 경로 시험**: 화면 3D 호스트(`CodingEditorScreen.get_3d_host` — P3-V)가 이 worktree에서는 null → 계약대로 S6 `puzzle_host_missing` → T18(세션 close, 이전 흐름 = 메인 메뉴). ID 없는 셸 시험(④)은 호스트 유무로 계약 쪽을 골라 확인한다. **성공 쪽은 임시 호스트(커밋 안 함 — 스텁에 own_world_3d SubViewport)로 직접 돌려 통과를 확인했다**(PuzzleStage가 호스트 안·ContentRoot 비움·컨트롤러 = 세션 것·`leave_stage(MAIN_MENU)` 뒤 해제). P3-V 병합 뒤에는 성공 쪽이 돈다.
- **N-G14 메뉴·포커스 일시정지는 PuzzleStage**: GM-7 "퍼즐 화면은 pause/resume(&"menu")만" — 퍼즐 화면 = CodingEditorScreen(P3-V) + PuzzleStage(나) 중 PuzzleStage에 넣었다(세션 컨트롤러를 쥔 곳, 트리를 만지지 않음). 두 번 불러도 이유 집합이라 안전하지만 P3-V·H가 같은 중계를 또 두지 않도록 알림.
- **N-G15 일시정지 퍼즐 버튼 표시 조건**: Flow PUZZLE·RESULT ∧ 열린 세션에 컨트롤러. 다시 실행 비활성 = 편집 원본 노드 0(WF-10 "프로그램이 비었으면"). 툴팁은 P3-V 문구(없음).
- **N-G16 「견본 퍼즐」**: 월드 카드 순서의 첫 월드에서 첫 열린 스테이지. 등록된 스테이지가 없으면(P3 제품에는 모듈이 없다 — W1은 P4) 버튼 끔. 디버그 실행으로 열어 보려면 `--module-root=res://tests/fixtures/modules/p3_engine`(MODULE_SYSTEM §8.1 개발 인수).
- **N-G17 시도 기록**: run_concluded(평가 대상 — exploration 아님)마다 `step_mode_used |= mode ≠ run`, 실패면 중계 전에 `failures_before_success += 1`, 성공이면 중계(평가가 읽은) 뒤 0. stop은 run_concluded가 없어 세지 않는다(ST-2).
- **N-G18 견본 모듈 스테이지 잠금**: P3에는 완료 기록(평가 사슬 P4)이 없어 "앞 스테이지 완료" 잠금이 풀리지 않는다 → 견본 8개 모두 `unlock {mode: all, requires: []}`(언제나 열림).
- **N-G19 IT-CE-10**: "컨트롤러 정상 종료(CLOSED)" = 씬 해제 뒤 `controller.close()`(리그 세션은 StageManager 밖에서 조립 — GM-4 close_stage가 부르는 것과 같은 호출) → stop 보고서 1개·CLOSED·ERROR 0·고아 0.
- **N-G20 LK-T06 "해제된 노드의 트윈"** = 해제 전에 트리가 처리 중이던 트윈 전부(이 시험 트리에는 퍼즐 씬 것만 — 명령 Tween·소개 반짝임·카메라 소개). 보드에 목표 깃발·보석을 둬 반짝임 트윈도 생기게 했다.
- **N-G22 매개변수 시험 → 함수 안 반복**: GdUnit `test_parameters` 꼴(IT-CE-13 phase 4 · IT-CE-14 이벤트 15 · INST-T01 L1 7)은 계획 ID 추출기·V6 정적
  개수가 한 시험으로 보지 않는다(1회째 CI: `missing_in_source` INST-T01·IT-CE-13·IT-CE-14 · R2 placement 3 · V6 `xml 32/15`·`31/25`) → 같은 입력을
  함수 안 반복으로(경우마다 실패 메시지에 이름). 판별력 변이 결과는 그대로(CE-m2 = IT-CE-14).
- **N-G23 보드 카메라 = 투영한 상자 가운데**(Queen 덧붙임 — P3-V 실측): `CameraController._refit_board`가 바라보는 점 = 맞춤 상자 가운데(3D)라
  원근으로 투영 범위가 아래로 치우쳐 아래 꼭짓점만 6 % 여백에 닿고 위가 13~16 % 비었다. → 거리 이분 탐색은 그대로, **거리마다 방향(yaw·pitch·fov·북쪽 위)을
  바꾸지 않고 카메라를 자기 오른쪽·위로 옮겨 8꼭짓점 투영 범위(정규 좌표 최소~최대)의 가운데를 0으로**(`_centred_board_xform` — 점마다 깊이가 달라 평균 깊이로
  최대 12번, 어긋남 < 0.0005). 맞춤 시점은 그대로(frame_board·상자·돌리기·크기) — 실행 중 움직임 없음. 측정(`build/scratch/p3g/cam_probe.gd`, iso_default,
  실제 BoardView N×N 상자, 프레임 = BoardFrame 사각형):

  | 프레임(창) | 보드 | 전: 위·아래 여백 · 높이 채움 · 가운데 어긋남 · **가운데 칸** | 후: 같은 값 |
  |---|---|---|---|
  | 608×536(1280×720 Compact) | 5×5 | 13.2 %·6.0 % · 80.8 % · −3.6 % · **47.8×39.8 px** | 6.0 %·6.0 % · 88.0 % · 0.0 % · **52.5×42.8 px** |
  | 〃 | 8×8 | 14.7 %·6.0 % · 79.3 % · −4.3 % · **35.3×29.6 px** | 6.0 %·6.0 % · 88.0 % · 0.0 % · **39.8×32.6 px** |
  | 〃 | 12×12 | 15.7 %·6.0 % · 78.3 % · −4.9 % · **25.7×21.5 px** | 6.7 %·6.7 % · 86.6 % · 0.0 % · **29.1×23.5 px**(가로가 묶음) |
  | 1008×848(1920×1080 Regular) | 5×5 | 같은 비율 · **75.6×62.9 px** | 88.0 % · **83.0×67.7 px** |
  | 〃 | 8×8 | · **55.9×46.9 px** | 88.0 % · **63.0×51.6 px** |
  | 〃 | 12×12 | · **40.7×34.0 px** | 88.0 % · **46.7×37.8 px** |

  가운데 칸이 약 10~13 % 커졌다(거리 8×8 23.3 → 20.8 m). 시험 `tests/unit/presentation/puzzle/test_board_camera_fit.gd`(ID 없음 2): 보드 5·8·12 ×
  프레임 608×536·1008×848(+ 창 비율 1280×720·1920×1080) × 프리셋 4 — 세로(가로) 가운데 어긋남 ≤ 프레임 2 %, 8꼭짓점 모두 안·여백 ≥ 6 %, 빡빡함,
  방향·fov 그대로·북쪽 위 / 프레임이 흘러도 보드 시점 불변. P3-C의 `test_board_presenter.gd` 맞춤 시험(여백·빡빡함)도 그대로 통과. P3-V의 UX-A10 파일은 건드리지 않았다.
- **N-G21 행 밖 최소 변경 1건**(따로 커밋 `449da3e` — 되돌릴 수 있게): P1 `tests/unit/application/stage/test_stage_manager.gd`가 `request_hint()`의 스텁 반환(`not_implemented`, 주석 "# P3")을 기대 → 구현 결과 `no_hint`로 한 줄.

## 4. 계약/도구 변경 요청 · Queen 결정 요청

| # | 대상 | 무엇·왜 | 제안 |
|---|---|---|---|
| CR-G1 | `tests/unit/presentation/procedural/test_lowpoly_generators.gd`(P2 — 이 단계 소유자 없음) · DM §1.6 | `visual` 종류 source를 메시 생성기로만 대조 — 리그로 그리는 npc(`procedural:npc_basic`)를 적을 수 없다(N-G07) | kind visual이면 메시 생성기 ∪ RIG_SOURCES ∪ Core `res://` 허용으로 고치고 npc → `procedural:npc_basic`. 아니면 지금 꼴(res:// 스크립트)을 DM §1.6 예에 한 줄 |
| CR-G2 | AR §5.14.5·§5.11·§7.1(Main 행)·§7.2 | N-G03의 보조 이름 · Main 프레임 구동에 `stage_manager.poll()` | 단계 6 정본 반영 |
| CR-G3 | TEST_PLAN §3.4 머리 | IT-CE 프레임 = 결정적 진행(N-G10) | "simulate_frames 또는 같은 Tween·tick을 custom_step으로" 한 줄 |
| CR-G4 | CE §10.3 goals_not_met 행·§6.6 EC-G2 | `node_id`·`command_seq` 출처(N-G09) | "마지막 보이는 단계의 문장 · 마지막 명령 seq" 한 줄 |
| Q-G1 | (보고) L10N-T03 | Queen 지시대로 `core.ui.restart`·`core.ui.reset`을 ui.json에 두지 않았다 → P3-V `puzzle.json` 병합 전에는 이 worktree에서 `test_core_catalogs.gd::test_referenced_keys_exist`(L10N-T03)가 4줄(ko·en × 2키, `pause_menu.gd`) 실패 — 막히지는 않음(병합 순서 V → G면 사라짐) | 병합 순서 확인 |
| Q-G2 | (발견) PERFORMANCE_PLAN §5.7 | PB-T07 실측(M4, 100회): 긴 프로그램 단계당 **12~18 µs**(명령 없는 반복 12.1 · 감지 최악 17.6) — 시제품 3~6 µs의 3~4배. `frame_step_budget` 200이면 2.4~3.5 ms/프레임 > 예산 2.0 ms(M4에서도). 원인 추정: 디버거 on_step trace·반복 머리마다 무한 반복 열쇠(`state_key` JSON 정규 직렬화) — 재지 않았다 | P3-H 측정(1,000회 단독 실행)·BENCH-01 실행 중 프레임과 함께 판단. 고치면 VM-T·DBG-T 판별 유지 확인 필요 |
| Q-G3 | (흐름 — C-4) | P3에서 견본 퍼즐을 `leave_stage(HUB)`로 떠나면 HUB 화면이 없어 T18 HUB 실패 → `report_entry_failure`(그 월드 이번 실행 unavailable) + `world_map()` → WORLD_MAP 화면도 없어 → `boot_error(e)`. C-4는 "T18 대체 경로로 간다"까지만 적었다 | P3-H ES-T03·T10 변형 목적지(C-4 "P3에 있는 화면")를 정할 때 함께 — 예: P4 전까지 퍼즐 메뉴의 "섬으로"를 메인 메뉴로 보내거나 T18 HUB 실패의 대체를 메인 메뉴로 |

## 5. 견본 모듈 `tests/fixtures/modules/p3_engine/engine_lab`(IT-CE-01·15 변형 입력 · 시험 씬 「견본 퍼즐」)

| 스테이지 | 메커닉 | 목표 | 3별 기준 해답(블록·명령) |
|---|---|---|---|
| s01 높이 건너기 | ground·goal·wall·높이(jump ±1) | reach | move · jump · jump · move (4·4) |
| s02 보석 줍기 | void·water(길 옆)·gem(interact)·coin(밟으면) | collect_all gem + reach (4,0) | move(2) · interact · move(2) (3·5) |
| s03 열쇠와 문 | key·door(requires key) | reach | move · interact · move · interact · move(2) (5·7) |
| s04 스위치 다리 | switch(links)·bridge(구멍 위) | reach | move · interact · move(3) (3·5) |
| s05 소포 전달 | package·npc(accepts) | deliver package → npc | move · interact · move · interact (4·4) |
| s06 움직이는 길 | conveyor 2칸 연쇄·obstacle(길 밖) | reach | move · move (2·2) |
| s07 연료 넣고 켜기 | fuel_cell·연료 규칙·device | activate_all device on | move · interact · move(3) · interact (4·6) |
| s08 구름 건너기 | timed_platform(s10 — period 4·solid 2·phase 1) | reach | repeat_until(not sense_blocked){wait} · move(2) (3·4) |

- 18종 = 타일 5(ground·void·water·wall·goal) + 오브젝트 13(gem·coin·key·package·switch·door·bridge·npc·obstacle·conveyor·device·fuel_cell·timed_platform). 생성기 = `build/scratch/p3g/gen_fixture.py`(커밋 안 함 — JSON이 정본). 힌트 2단계·잠금 언제나 열림(N-G18). 썸네일 = P1 견본과 같은 그림(새 `.import`·uid).
- 별 수(StarRater)는 P4 — 해답의 `expect.stars: 3`·`par`는 기록. P3 시험은 성공·끝 변환·시간·이벤트열을 본다.

## 6. 계획 ID 배치 (42개 — 부록 A P3-G)

| 파일 | ID |
|---|---|
| `tests/integration/coding/test_engine_rig_sync.gd` | IT-CE-01ⓥ · 02~14 · 15ⓥ (15) |
| `tests/unit/coding/test_engine_on_board.gd` | REG-T10 · PV-T40 · VM-T30~T32·T38·T42~T44 · EC-T02~T04·T12·T16~T19·T33·T34·T38 · DBG-T07·T08·T10 · INST-T01 · INST-T02◐ (25) |
| `tests/integration/scene/test_puzzle_leaks.gd` | LK-T06 |
| `tests/performance/test_vm_step_cost.gd` | PB-T07 |

### 변형 실행

| ID | 원형 입력 | 변형 입력 | 원형 재실행 Phase |
|---|---|---|---|
| IT-CE-01 | W1 스테이지마다 3별 기준 해답 | 견본 모듈 engine_lab 8 스테이지의 3별 기준 해답(메커닉 18종·구름) — StageManager.open_stage 공개 경로 | P4 |
| IT-CE-15 | W1 스테이지마다 3별 기준 해답(속도 1.0·3.0, 30 FPS) | 같은 견본 8 스테이지 · 속도 1.0·3.0 · 프레임 33 ms | P4 |
| INST-T02◐ | 즉시 실행으로 목표 충족 → StageResult 없음 | EXPLORED·배너·exploration = true는 원형. "StageResult 없음" = StageEvaluator.evaluate가 즉시 실행 보고서에 null(평가 사슬 ST-1은 P4) | P4 |

## 7. 변이 표 (판별력 — 코드는 되돌렸다)

`build/scratch/p3g/mutate.py`(커밋 안 함): 변이 하나를 넣고 그 시험 파일만 `run_tests.sh`로 돌린 뒤 원본으로 되돌림(끝에 `git status` = 변이 대상 파일 변경 없음).

| 시험 파일 | 변이 | 실패한 시험(출력에서 옮김) |
|---|---|---|
| test_engine_rig_sync | CE-m1 `BoardPresenter.sync_to`가 보코를 놓지 않음 | IT-CE-01·07·08 — `engine_lab.s01 facing` 외 14 실패 |
| 〃 | CE-m2 걷기 박자 0.45 → 0.75 s | IT-CE-14 — `conveyor_3 took 2110 ms > 2100`(LIM-T6 예산) |
| 〃 | CE-m3 구름이 gone이 될 때 몸통 숨기기 빠뜨림(`tween_state`) | IT-CE-12 |
| 〃 | CE-m4 컨트롤러가 디스패치 직후 표현을 기다리지 않고 완료 처리 | IT-CE-01·02·07·10·12 |
| 〃 | CE-m5 `cause: tick` 상태 변화를 EntityView에 넘기지 않음 | IT-CE-12(4 실패) |
| test_board_camera_fit(ID 없음) | CAM-m1 가운데 맞추기 끔(되풀이 0) · CAM-m2 여백 6 % → 4.5 %로 맞춤 · CAM-m3 세로 이동 빠뜨림 | 각각 `iso_default 5x5 frame 608x536 vertical centre off -0.0359` · `… outside margin` · 세로 어긋남 |
| 〃 | (처음 CE-m3 — **살아남음**) `EntityView.apply_state`의 구름 분기 끔 | 통과 — apply_state는 sync_to(처음·멈춤·처음으로) 길이고 IT-CE-12는 명령마다 트윈 길을 본다 → 트윈 길 변이 CE-m3·m5로 바꿨다(시험 보강 아님 — 변이가 잘못된 길을 겨눔) |
| test_engine_on_board | EB-m1 goals_not_met `node_id` 안 채움 | EC-T04 `test_run_goals_not_met` |
| 〃 | EB-m2 `allow_experimental`을 검증 문맥에 안 넣음(N-G08 이전) | REG-T10 `test_extension_block_data_only` |
| 〃 | EB-m3 FOREVER 머리 목표 확인 끔 | EC-T17 `test_forever_goal_check_at_head` |
| 〃 | EB-m4 즉시 실행 배너 신호 끔 | INST-T02 `test_instant_never_succeeds` — `Expecting size:` |
| test_puzzle_leaks | LK-m1 명령 Tween을 노드가 아니라 SceneTree에 묶음 | LK-T06 — `a tween bound to the freed puzzle is still processed` |
| 〃 | LK-m2 소개 반짝임 Tween을 SceneTree에 묶음 | LK-T06 — 같은 메시지 |
| test_vm_step_cost | PB-m1 보고서 `steps_executed`를 안 채움 | PB-T07 — `maze`·`sense_worst`… 단계 0 |
| 〃 | PB-m2 HeadlessRunner가 실행하지 않고 `not_started` 보고서 | PB-T07(8 실패) — 처음 고른 PB-m2(경고도 오류로)는 묶음에 경고가 없어 살아남아 바꿨다 |
| test_visual_asset_keys(ID 없음) | VK-m1 `core.visual.gem` source → piece_coin | `core.visual.gem` |
| 〃 | VK-m2 `primary_generator(door)` → piece_door_panel | `core.visual.door` |
| test_stage_session_engine(ID 없음) | SS-m1 run_finished 중계 끔 · SS-m2 디바운스 만기 1 ms 앞당김 · SS-m3 편집 잠금 끔 | 각각 신호 중계 · 초안 디바운스 · 편집 잠금 시험 |
| test_puzzle_flow(ID 없음) | PF-m1 T7 시험 씬 허용 끔 · PF-m2 「처음 자리로」가 reset 안 함 · PF-m3 「다시 실행」이 restart 대신 run | T7·견본·일시정지·셸 5 시험 / 일시정지 시험 / 일시정지 시험 |

## 8. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `tools/ci/to 600 tools/ci/g --headless --path . --import` → `… --script res://tools/ci/check_scripts.gd`(격리 HOME) | 마지막 `CHECK files=394 errors=0` |
| `tools/ci/run_tests.sh --add res://tests/integration/coding/test_engine_rig_sync.gd` | `32 test cases \| 0 errors \| 0 failures \| 0 orphans`(IT-CE 15 ID — 13은 매개변수 4, 14는 15) |
| `… --add res://tests/unit/coding/test_engine_on_board.gd` | `31 test cases \| 0 errors \| 0 failures`(25 ID — INST-T01 매개변수 7) |
| `… --add …/test_puzzle_leaks.gd` · `…/test_vm_step_cost.gd` | 각 `1 test cases \| 0 failures` — PB-T07 `BOKO_PERF PB-T07 reps=100 …(record only)`, 약 7 s |
| `… --add …/test_visual_asset_keys.gd --add res://tests/unit/presentation/procedural` | `14 test cases \| 0 failures`(P2 생성기·자산 키 시험 포함) |
| `… --add …/test_stage_session_engine.gd` · `…/test_puzzle_flow.gd` | 7 · 6 `\| 0 failures` |
| 넓게(`tests/unit/application`·`coding`·`presentation/puzzle`·`procedural`·`integration/scene`·`app`·`unit/localization`) — 중간 | `365 test cases \| 2 failures` = P1 `test_stage_manager`의 스텁 기대(→ N-G21로 고침) · **L10N-T03**(Q-G1 — Queen 지시로 남김) |
| `python3 docs/_shared/review/r1/run_all.py`(메모 표기 고친 뒤) | 종료 0, `checks=192 passed=192 findings=0` · `R1 ALL PASS` |
| **`tools/ci/run_ci.sh --phase 3`(1회째 — 커밋 `c2091f5`, main 병합 뒤, 깨끗한 트리)** | run `20261207T105848Z-c2091f5-p3hw` — `CI_VERDICT RESULT: FAIL failed_checks=6`: V2·V5(C6 실패 1 = **L10N-T03** — Q-G1) · **V6** `xml=976 static=953`(매개변수 시험 — N-G22) · R1 `missing=20`(남의 17 + **내 3: INST-T01·IT-CE-13·IT-CE-14** — 매개변수 꼴) · **R2 `placement=3`**(같은 원인) · R3 `not_executed=5`(창 모드 P1·P2)·`failed=1`(L10N-T03). V1·V3·V4·V7~V11·PI·L1(`violations=0 files=418`)·T1·R4·G1 pass. C6 436,342 ms(시작 load average 16.05 — 다른 작업자 동시 실행) → N-G22로 고쳐 다시 |
| 고친 뒤 `run_tests.sh --add …/test_engine_rig_sync.gd --add …/test_engine_on_board.gd` | `40 test cases \| 0 failures`(= 15 + 25 — 매개변수 없음) |
| `… --add res://tests/unit/presentation/puzzle --add …/test_engine_rig_sync.gd --add …/test_puzzle_leaks.gd`(카메라 고친 뒤) | `31 test cases \| 0 failures`(P3-C 맞춤 시험 포함) |
| **`tools/ci/run_ci.sh --phase 3`(마지막 — 커밋 `3b2b93a`, main `ee88a57` 포함, 깨끗한 트리)** | run **`20261207T110934Z-3b2b93a-f6h4`** — `CI_VERDICT RESULT: FAIL failed_checks=4` = **R1** `required=428 missing=17`(남의 ID: ES-T01~T11·SCN-03·UX-A03·A07~A10 — 내 ID 0) · **R3** `not_executed=5`(IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02 — 창 모드만)·`failed=1`(**L10N-T03** — Q-G1) · **V2·V5** = 같은 C6 실패 1(`test_core_catalogs.gd > test_referenced_keys_exist`). 그 밖 V1·V3(`CHECK files=395 errors=0`)·V4·V6(`xml=955 static=955`)·V7~V11(`summary=955 xml=955 orphans=0`)·PI·L1(`violations=0 files=419`)·T1(BRAND·I18N·SCENE_PERF·ASSET PASS)·R2(`dup=0 orphan=0 placement=0`)·R4(656)·G1(`commit=3b2b93ad4e3f dirty=False phase=3`) **pass**. C6 `exit=100 435550 ms`, 시작 load average 3.66 |
| 같은 run, 내 ID(`build/scratch/p3g/final_check.py`) | **42개 모두 소스에 태그·C6에서 PASSED** — `missing_in_source` 0 · `not_executed` 0 · `failed` 0(`mine PASSED in C6 log: 42 of 42`) · required_tests `found_in_source 411 · executed_passed 405` |

## 9. C6 소요 시간

| | 값 | 조건 |
|---|---|---|
| 후(마지막) | **435.6 s**(`C6 … 435550 ms`, testcase 955) | run `20261207T110934Z-3b2b93a-f6h4`, 시작 load average 3.66(끝 3.83) |
| 후(1회째) | 436.3 s(testcase 976 — 매개변수 펼침) | run `20261207T105848Z-c2091f5-p3hw`, 시작 load average 16.05(다른 작업자 동시) |
| 전(추정) | **≈ 425.9 s** | 마지막 run의 XML에서 내 시험 파일 시간 합 9.62 s를 뺀 값(PB-T07 7.71 · IT-CE 1.02 · 엔진 보드 0.35 · 세션 0.22 · 흐름 0.21 · 카메라 0.06 · LK 0.03 · 시각 키 0.02 — `build/scratch/p3g/xml_times.py`). 따로 기준 실행은 하지 않았다(main 병합분 차이 포함) |

- 더한 시간의 대부분은 PB-T07(BENCH-07 묶음 100회 — C-14 "C6 안 100회 기록 전용"). 나머지 41개 + ID 없는 시험은 합 약 2 s(프레임을 기다리지 않는 결정적 진행 — N-G10).
