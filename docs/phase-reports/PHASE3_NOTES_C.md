# Phase 3 메모 — P3-C 퍼즐 3D 표현·디스패처 (단계 2) (작업자 메모, 정본 아님)

> 지시: Queen → P3-C(2026-12-07, `PHASE3_STEP2_BRIEF.md` §5). 읽은 것: STEP2 BRIEF 전부 · `PHASE3_PLAN.md` 작업 분해 P3-C 행·부록 A P3-C 행·
> 부록 C(C-8·C-9·C-10·C-16) · `PHASE1_WAVE1_BRIEF.md` §2~§5 · `PHASE3_NOTES_S.md` §3·§8·§9 · 정본 CODING_ENGINE §6.4~§6.8·§7.3·§8.1·§8.8·§8.10·§13.0·§13.5,
> ARCHITECTURE §5.3·§7.2·§9, UI_UX_SPEC §4.2~§4.7, PERFORMANCE_PLAN §5.4~§5.10·§6, TEST_PLAN §3.13, GAME_DESIGN §3.2·§3.3·§4.2, DATA_MODEL §6.4·§7.3·§7.4·§7.12·§10.3~§10.5.
> 기준 커밋 `ff8976c`(main — 단계 0·1 병합 + 단계 2 지시).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `ff8976c`, 작업 트리 깨끗 |
| 첫날 스파이크(own_world_3d 조명·그림자·안개) | 완료 — 실제 창 | `CGSSessionScreenIsLocked = Yes`였지만 창이 그려졌다(`window_can_draw() = true`) — 아래 §2. 발견 2건을 고침(퍼즐 그림자 거리·glow) |
| A. 디스패처(CD-1~5 로그 칸) + CD-T01~T11 | 완료 | `test_command_dispatcher.gd` 11/11 |
| B. 퍼즐 3D(BoardView·EntityView 13종·ActorView·BoardPresenter·어댑터·PuzzleStage) | 완료 | PB-T05 + ID 없는 확인 9개 |
| C. 보드 카메라(frame_board·소개 1.2 s·rotate_board) · 방향 화살표 | 완료 | 같은 시험 파일 |
| D. BoardFrame(SV-1·SV-2·디바운스) + PB-T10 | 완료 | `test_board_frame.gd` 3/3 |
| E. C-16 주석 | 완료 | `quality_presets.gd` 주석만 |
| F. 변이 · run_ci `--phase 3` · 커밋 | 완료 | 변이 10건(§6) · 마지막 CI `20261207T095730Z-7391007-jzup`(§7) |

## 2. 첫날 스파이크 — own_world_3d SubViewport의 조명·그림자·안개 (UI_UX_SPEC §4.6 "실측 필요", U-UX-02)

- **화면**: `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked` → 작업 내내 `"CGSSessionScreenIsLocked"=Yes`. 그래서 처음에는 headless 일부터 했다. 대본에
  "그릴 수 없으면 `RenderingServer.force_draw(false)`" 길을 넣어 돌렸더니 이번에는 **창이 그려졌다**(`DisplayServer.window_can_draw() = true`, 강제 그리기 0회 —
  P2 Q-FX3-4 때와 달리). 아래 값은 모두 실제 창(macOS · `gl_compatibility` · Apple M4, 1920×1080)에서 읽은 것이다.
- **대본**: `build/scratch/P3-C/spike/own_world_probe.gd`(git 무시 — 사본 `evidence/P3/spike_own_world_2026-12-07/own_world_probe.gd.txt`).
  `godot --windowed --resolution 1920x1080 -s res://build/scratch/P3-C/spike/own_world_probe.gd`. **제품 코드 그대로**: BoardFrame(1920×1080 Regular 칸 (16,104) 1008×848) +
  PuzzleStage(8×8 견본 — 벽·물·구멍·높이 0~1·상자·문·보석·장치 + 실제 절차 보코 리그 `core.rig.boko`) + QualityPresets. 루트 세계에는 일부러 **빨간 배경 + 센 빨간 빛**(섞이면 보인다).
  같은 크기 그림끼리만 비교(low는 render_scale 0.75라 756×636 — 다른 품질과 화소 비교하지 않음).
- **결과**(`summary.json` 옮김, 근거 그림 `docs/phase-reports/evidence/P3/spike_own_world_2026-12-07/` — 5장, 각 ≤ 160 KB):

| 항목 | 실측 | 판정 |
|---|---|---|
| 세계 분리 | `find_world_3d()` 루트와 다름 · 모든 그림 `red_frac = 0`(루트의 빨간 배경·빛이 퍼즐에 안 섞임) · 창 그림 BoardFrame 밖 (255,247,234) = UI 바탕 | 정상 |
| 조명(Compatibility 그림자 패스 sRGB 합성 보정 `_match_sun_color`) | 평균 색 low (154,218,225) · medium (153,217,224) · medium 그림자 끔 (154,218,225) · high (153,217,224) — 바램 없음 | 정상(SubViewport에서도 보정이 맞음) |
| 그림자 — medium, 정본 "퍼즐 20 m" | 보드 카메라 ↔ 보드 가운데 **23.9 m**(8×8, iso_default, fov 35°) → 그림자 거리 밖. 그림자 끔과 비교해 어두워진 화소 **0.19 %** | **문제** → 고침(아래 N-C15) |
| 그림자 — medium, 거리 = 카메라 → 맞춤 상자 가장 먼 꼭짓점 + 2 m(**31 m**) | 어두워진 화소 **1.80 %**(벽·상자·보석 그림자 보임 — `sv_medium.png` vs `sv_medium_20m.png`) | 정상 |
| 그림자 — high(PSSM 2분할 50 m·4096) | 어두워진 화소 **1.87 %** | 정상 |
| glow — high, §6 표대로 켬 | 화소 **80.6 %가 순백**(255,255,255) — 하늘이 하얗게 날아가고 보드 가장자리가 번짐(`sv_high_glow.png`). 같은 장면 glow 끔 = 순백 0 % | **문제** → 퍼즐에서 끔(N-C16) |
| 깊이 안개(§5.5 허용 — `fog_enabled`, 지수 0.03, 색 #E8F7FF) | 위쪽 1/4 평균 (159,223,255) → (232,247,255) = 안개 색 그대로, 표본 화소 100 % 바뀜(카메라가 24 m라 0.03도 보드 전체가 뿌옇다 — `sv_medium_fog.png`) | 동작함(쓰려면 훨씬 옅게 — 지금 퍼즐은 안개 안 씀) |
| SV-2 멈춤 | `suspended`에서 보코를 2 m 옮겨도 SubViewport 그림 **같음**(마지막 그림 유지) → `running`으로 돌아오면 표본 53,424개 바뀜 | 정상 |

- **headless에서도 확인한 것**: QualityPresets.apply가 SubViewport 안 PuzzleStage의 주 방향광 하나만 켬(medium·high), low = 0, 그림자 거리 ≥ 카메라 → 가장 먼 꼭짓점, high glow 끔(시험 `test_puzzle_stage_assembles_tree_adapter_and_board_camera`).
- **PT-AB 해석에 옮길 것**: own_world_3d SubViewport에서 조명·그림자·안개는 정상 동작(M4). 다만 퍼즐 카메라가 멀어(≈ 24 m, 큰 보드일수록 더) 그림자 거리 = 카메라 맞춤이 필요하고, medium 그림자 지도 2048이 31 m를 덮어 그림자가 부드럽다(보기에는 충분 — 사람 확인 대기 후보).

## 3. 만든 것

| 파일 | 무엇 |
|---|---|
| `core/application/coding/command_dispatcher.gd` | 로그 칸만 고침: 옛 세대 완료 = 디버그 1줄 `late_callback_dropped g= seq=`(EC-GEN4) · 같은 세대 맞지 않는 완료(CD-2 seq 다름·대기 없음, CD-5 명령 대기 중 −1·두 번째 −1) = 경고 1줄 `completion_seq_mismatch`(CD-T11 ③이 이 이름을 요구 — 척추는 `outcome_unexpected`였다). `data.code`에 같은 이름 |
| `presentation/puzzle/board_view.gd` | 타일 = (조각)마다 MultiMesh 1개(타일 4종 + 높이 기둥 + 목표 깃발, void 없음) · `cell_to_local`(C-10) · `cell_top`·`get_board_aabb` |
| `presentation/puzzle/entity_view.gd`(새) | 오브젝트 13종 — 상태 즉시 배치(`apply_state`) + 트윈(`tween_state`·`tween_collect`·`tween_react`) |
| `presentation/puzzle/actor_view.gd`(새) | 보코 자리·방향(Body yaw) · 리그 주입 · 발밑 V자 화살표(no_depth_test·render_priority 100·accent α 0.7) · 회전 궤적 0.3 s |
| `presentation/puzzle/board_presenter.gd` | 계획표 `plan(events)`(LIM-T6 ①~③ 안으로 비례 축소) → 명령마다 Tween 하나 · `play_outcome` · `cancel_upto` · `sync_to` · `set_speed` · 시작 반짝임 · 시험 보조 `advance(s)` |
| `presentation/puzzle/board_presenter_adapter.gd` | CommandPresenterPort 실구현 — 취소 세대 거름(이중 방어) · `is_alive` = 유효·해제 예약 아님·트리 안 |
| `presentation/puzzle/puzzle_stage.gd` | `setup(services, {session, rig?})` → BoardPresenter·CameraRig·Environment 조립 · 품질(그림자 거리 = max(20 m, 카메라 맞춤) — N-C15 · glow 끔 — N-C16) · 처음 트리에 들어오면 소개 + 반짝임 |
| `presentation/camera/camera_controller.gd`·`camera_tuning.gd` | BOARD: 프리셋 4종(yaw·pitch·fov) · 맞춤 상자(보드 + 여백 1칸 + 보코 키) 8꼭짓점이 여백 6 % 안에 드는 거리 이분 탐색 · 뷰포트 크기 바뀌면 다시 · 소개 1.2 s·건너뛰기·움직임 줄이기 생략 · `rotate_board` |
| `presentation/editor/board_frame.gd` | BoardTexture + BoardViewport(own_world_3d) + BoardOverlay · SV-1 상한·SV-2 갱신·100 ms 디바운스 |
| `presentation/procedural/lowpoly_puzzle.gd`(새) · `procedural_asset_library.gd` | 퍼즐 조각 생성기 21개(타일 5 + 오브젝트·표시 16) |
| `core/data/assets/asset_keys.json` · `tests/performance/budgets.json` | 새 생성기마다 `core.mesh.*` 키 · 예산 분류(board_tile·puzzle_entity·door·device = puzzle_entity_large) — PB-T01이 새 생성기를 자동으로 잰다 |
| `presentation/app/perf/quality_presets.gd` | C-16 주석만(medium 바이어스 0.2·법선 2.0) |
| 시험 | `tests/unit/coding/test_command_dispatcher.gd`(CD-T01~T11) · `tests/unit/presentation/puzzle/test_board_view.gd`(PB-T05 + 2) · `test_board_presenter.gd`(ID 없음 7) · `tests/unit/presentation/board_frame/test_board_frame.gd`(PB-T10 + 2) |

## 4. 정본과 다르게 한 곳 · 내가 정한 것 (N-C 형식)

- **N-C01** CD-T11 ③ 로그 이름: 척추 디스패처는 명령 대기 중 −1을 `outcome_unexpected`로 적었다. CE §13.5 CD-T11 기대("②·③ … 각각 경고 로그 `completion_seq_mismatch`")대로 CD-2·CD-5의 모든 같은 세대 버림을 `completion_seq_mismatch` 하나로 맞췄다.
- **N-C02** 옛 세대 완료(EC-GEN3)는 **디버그** 1줄 `late_callback_dropped`(EC-GEN4 — CD-T04 "디버그 로그 1"). 같은 세대 버림만 경고.
- **N-C03** BoardFrame 보조 API(정본 CR-9 4메서드 밖, 더하기만): `bind_services(services)`(display.quality·reduce_motion 따라가기) · `set_quality(q)` · `set_reduce_motion(on)` · `get_update_mode()` · `step_frame()`(_process 본체 — 시험이 프레임 없이) · `update_render_size()` · `static capped_size(px, cap)` · `canvas_scale_override`(시험 보조 — UIManager.window_size_override와 같은 종류) · `resize_count`. P3-V가 화면에서 `bind_services`를 부르면 된다.
- **N-C04** SV-2 "30 Hz" = 60 FPS의 두 프레임에 한 번 `UPDATE_ONCE`, 사이 프레임은 `UPDATE_DISABLED`로 명시(ONCE가 한 번 그린 뒤 스스로 꺼지는 엔진 동작에 기대지 않음 — headless에서 시험 가능). 트리 일시정지 = `NOTIFICATION_PAUSED`(PAUSABLE일 때) + `step_frame`의 `get_tree().paused` 읽기(ALWAYS일 때) 둘 다. 쓰기 없음(R-18).
- **N-C05** SV-1 1 MP = 1,000,000 px(10진 — 2.1 MP = 1920×1080 2,073,600, 3.7 MP = 2560×1440 3,686,400과 맞음). 상한을 넘으면 같은 비율로 줄인 뒤 **내림**(상한을 넘지 않게), 아니면 반올림, 한 변 ≥ 64(UI_UX_SPEC §4.6 코드).
- **N-C06** LIM-T6 표현 계약 구현: `BoardPresenter.plan(events)`가 박자(걸음 0.45·점프 0.50·회전 0.30·상호작용 0.50·낙하 1.2·연료 1.0)를 차례로 놓고 오브젝트 변화는 박자에 겹친다(시간을 더하지 않음). 합이 `present_nominal_ms(events) − 100 ms`(①~③)를 넘으면 **전체를 같은 비율로 줄인다** — 그래서 1배속 완료 ≤ ①~③이 언제나 성립(완료 뒤 프레임 1개는 ④). 넘는 경우 = 컨베이어 2번 + 낙하(2.55 s → 2.5 s) 정도.
- **N-C07** 한 명령의 상호작용 박자는 하나(item_used + 문 열림, 스위치 + 다리처럼 이벤트가 여럿이어도 리그 interact 1번). 코인(밟으면 자동)은 직전 걸음 끝에 0.25 s 반짝(시간 더하지 않음). 구름 틱 변화는 명령 맨 앞 0.25 s, 보코 동작과 동시(CE §8.10).
- **N-C08** `actor_fell`: `into` ≠ 지금 칸이면 0.35 비율로 그 칸까지 가서 떨어짐(구멍 3 m · 물 0.6 m 잠김), `by_command: vanish`면 제자리에서. 리그 `fail {kind: fall|water|vanish}`. 결과 연출 실패 종류는 FailureInfo 코드로(fell_void → fall/vanish, fell_water → water, out_of_fuel → fuel, 한도 → limit, 무한 반복·컨베이어 고리 → loop, 그 밖 → other — AR §9.1 N-A05 목록).
- **N-C09** `is_alive()` = 노드가 유효 ∧ 해제 예약 아님 ∧ **트리 안**. 트리 밖이면 Tween이 돌지 않아 완료를 못 보내므로 살아 있지 않은 것으로 본다(디스패처가 기다리다 멈추지 않게 — CD-3).
- **N-C10** 보드 카메라 프리셋 yaw = 남쪽(+Z)에서 동쪽으로 돈 각(카메라가 보드 남남동에서 북북서를 봄 — 정본은 "15°"만). "최소 여백 6 %" = 화면 너비·높이의 6 %씩(정규 좌표 |x|,|y| ≤ 0.88). top_down 80°는 위 방향을 북쪽으로(화면 위 = N 유지).
- **N-C11** 퍼즐 조각은 `procedural:` 생성기 21개 + `core.mesh.*` 키(시각 키 `core.visual.*`(DATA_MODEL §6.4)는 mechanics.json 쪽 — P3-B가 정하면 그 키 → 이 생성기로 잇는 것은 P3-G/P4). 엔티티는 v1 개별 노드(≤ 128 — MM-3이 수집형 MultiMesh를 "쓸 수 있다"로만 둠). NPC 엔티티 = `core.rig.npc_basic` 리그(외형 appearance 연결은 P4 world.json과 함께).
- **N-C12** 월드 팔레트: PuzzleStage는 지금 W1 기본 팔레트(`LowPolyPalette.new()`). 세션의 월드 theme.palette 연결은 월드 데이터가 오는 P4(또는 P3-G 조립 때 args로).
- **N-C13** `presentation.fog_radius`(DATA_MODEL §7.12 — 맨해튼 반경 밖 흐리게, W3)는 구현하지 않았다(W3 = P5 콘텐츠). 환경 깊이 안개는 스파이크 대상만.
- **N-C14** PuzzleStage가 `ExecutionController.tick(delta)`를 부르는 연결(CE §6.7 "PuzzleStage._process가 매 프레임 호출")은 넣지 않았다 — 엔진 연결은 P3-G(단계 3) 몫(두 곳에서 tick하지 않게).
- **N-C15** 퍼즐 그림자 최대 거리 = max(표 값 — medium "퍼즐 20 m"·high 50 m, 카메라 → 맞춤 상자 가장 먼 꼭짓점 + 2 m). 정본 SH-3 "퍼즐 20 m"만으로는 8×8 보드에서도 그림자가 하나도 안 보였다(§2 실측). 거리는 카메라를 맞춘 뒤 계산(`_ready`에서 frame_board 다음에 품질 적용).
- **N-C16** 퍼즐 SubViewport의 glow는 품질과 상관없이 끈다(§6 표 "high glow 켬(약하게)"와 다름 — §2 실측: 순백 80.6 %). 허브(루트 뷰포트)는 그대로(P2 실측에서는 glow 차이 없음). 원인은 더 파지 않았다(Compatibility SubViewport의 glow 합성으로 추정).

## 5. 실제 / 스텁 / 대역 사용

| 시험 | 쓴 것 |
|---|---|
| CD-T01~T11 | 제품 CommandDispatcher + 대역 RecordingPresenter·ScriptedWorld(CD-T01은 시험 파일 안 `class_name` 없는 하위 클래스로 두 대역의 호출 순서를 한 일지에) · BokoLog + MemoryLogSink |
| PB-T05 | 실물 BoardView + ProceduralAssetLibrary(대역 없음) |
| PB-T10 | 실물 BoardFrame(headless — 렌더 없이 크기·모드). 화면 사각형은 UI_UX_SPEC §4.2 배치 식을 시험이 계산(CodingEditorScreen 배치 = P3-V 단계 3), 캔버스 배율 = `canvas_scale_override` |
| ID 없는 표현 시험 | 실물 BoardPresenter·어댑터·PuzzleStage·CameraController + 대역 RecordingRig(auto_finish 끔)·ScriptedWorld, 손으로 만든 SimulationEvent(실제 보드 의미 = P3-B·G) |

## 6. 변이(판별력 — STEP2 BRIEF §3) — 제품 코드를 일부러 고장 낸 뒤 그 시험 파일을 돌림, 끝나면 `git checkout`으로 되돌림

| 변이 | 고친 곳 | 실패한 계획 시험 | 실패 출력 한 줄(옮김) |
|---|---|---|---|
| CD-M1 세대 필터 끔 | `command_dispatcher.gd` `if generation != _generation` → `if false and …` | CD-T04 `test_old_generation_completion_dropped` | `11 test cases \| 1 errors \| 2 failures` · `Out of bounds get index '0'`(디버그 줄 없음) |
| CD-M2 seq 대조 끔 | CD-2 조건에서 `_pending_seq != command_seq` 뺌 | CD-T05 `test_mismatched_seq_dropped` · CD-T11 `test_duplicate_and_stale_completion_dropped` | `Expecting: 0 but was 1` |
| CD-M3 죽은 표현 확인 끔 | CD-3 `not _presenter.is_alive()` 뺌 | CD-T06 `test_dead_presenter_completes_synchronously` | `11 test cases \| 1 errors \| 2 failures` |
| PB5-M1 칸마다 MeshInstance3D도 | `board_view.gd` MultiMesh 옆에 칸마다 MeshInstance3D | PB-T05 `test_board_uses_multimesh` | `tile MeshInstance3D nodes found` |
| PB5-M2 조각을 두 MultiMesh로 | 같은 조각 MultiMesh를 하나 더 | PB-T05 | `12 MultiMeshInstance3D > 6 combinations` |
| PB5-M3 높이 기둥 빠뜨림 | `for k in range(h)` → `range(0)` | PB-T05 | `Expecting: 445 but was 0` |
| PB10-M1 픽셀 상한 끔 | `board_frame.gd` `capped_size` 상한 조건 끔 | PB-T10 `test_puzzle_subviewport_pixel_cap_and_update_policy` | `low: (1368, 1206) = 1649808 px > cap 1000000` |
| PB10-M2 편집 중도 매 프레임 | `_edit_every = 0 if hz >= 0 …`(30 Hz 없앰) | PB-T10 | `low editing [4, 4, 4, 4, 4, 4]`(4 = ALWAYS) |
| PB10-M3 모달 아래 멈추지 않음 | `_apply_update_mode` suspended 조건 뺌 | PB-T10 | `Expecting: 0 but was 4` |
| PB10-M4 상한 넘을 때 올림 | `floori` → `ceili` | PB-T10 | `low: (1066, 939) = 1000974 px > cap 1000000` |

- 대본: `build/scratch/P3-C/mutate.py`(git 무시). 변이마다 그 시험 파일만 headless로(`build/scratch/P3-C/t.sh`), 마지막에 작업 트리 깨끗함 확인(`git status --short` 빈 줄).

## 7. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `tools/ci/to 600 tools/ci/g --headless --path . --import`(격리 HOME) → `… --script res://tools/ci/check_scripts.gd` | `CHECK files=365 errors=0` |
| `godot --headless … GdUnitCmdTool.gd -c -a res://tests/unit/coding/test_command_dispatcher.gd`(격리 HOME) | `11 test cases \| 0 errors \| 0 failures` |
| 같은 방식 `-a res://tests/unit/presentation/puzzle -a …/board_frame -a res://tests/unit/coding` | `25 test cases \| 0 errors \| 0 failures` |
| 같은 방식 `-a res://tests/unit/presentation -a res://tests/unit/application -a res://tests/unit/tools -a res://tests/unit/coding`(새 생성기가 PB-T01·자산 키 시험·asset_check 시험을 깨지 않는지) | `Overall Summary: 392 test cases \| 0 errors \| 0 failures` · `Executed test suites: (56/56)` |
| `tools/ci/run_ci.sh --phase 3 > <log> 2>&1`(커밋 `d1aedcb`, 깨끗한 트리 — 첫 실행) | run **`20261207T093624Z-d1aedcb-lomt`** — `CI_VERDICT RESULT: FAIL failed_checks=2` = **R1**(`required=428 missing=288`) + **R3**(`not_executed=5 failed=0`). R3의 5개 = `IT-LO-06(windowed)`·`IT-LO-08(windowed)`·`IT-SL-04(windowed)`·`SCN-01(windowed)`·`SCN-02(windowed)` — P1·P2 창 모드 ID라 `--windowed` 없이 돌린 headless 실행에서는 늘 "실행 안 됨"(내 ID 아님, 화면 잠김이라 `--windowed`도 그리지 못함 — §8 Q-C3). 그 밖 V1~V11·PI·L1(`violations=0 files=391`)·T1(BRAND·I18N·SCENE_PERF·ASSET PASS)·R2·R4(`planned_total=656`)·G1(`dirty=False phase=3`) 모두 pass. C6 `exit=0 407334 ms`, testcase **646**(V6 `xml=646 static=646` — 척추 621 + 내 25). `required_tests.json`: `missing_in_source` 288 · `not_executed` 5 · `failed` 0 — **내 ID 13개는 셋 모두에 0개**(`found_in_source` 140 · `executed_passed` 135) |
| **`tools/ci/run_ci.sh --phase 3 > <log> 2>&1`(커밋 `7391007`, 깨끗한 트리 — 스파이크 고침 뒤 마지막)** | run **`20261207T095730Z-7391007-jzup`** — `CI_VERDICT RESULT: FAIL failed_checks=2` = **R1**(`required=428 missing=288`) + **R3**(`not_executed=5 failed=0` — 위와 같은 P1·P2 창 모드 ID 5개뿐). V1~V11·PI·L1(`violations=0 files=391`)·T1·R2(`dup=0 orphan=0 placement=0`)·R4(`planned_total=656`)·G1(`commit=73910073b594 dirty=False phase=3`) pass. C6 `exit=0 409785 ms`, testcase **646**(V6 `xml=646 static=646`), V3 `CHECK files=368 errors=0`. `required_tests.json`: `found_in_source` 140 · `executed_passed` 135 · `missing_in_source` 288 · `not_executed` 5 · `failed` 0 — **내 ID 13개(CD-T01~T11·PB-T05·PB-T10)는 세 목록 모두 0개**, XML에서 13/13 통과 |
| `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?`(커밋 `7391007`) | 종료 0, `checks=192 passed=192 findings=0` · `R1 ALL PASS` |
| C6 소요(전 → 후) | **후 = 407.3 s / 409.8 s**(첫 CI `407334 ms` · 마지막 CI `409785 ms`, testcase 646). 내 시험 4개 파일의 GdUnit 시간 합 = **0.38 s**(XML `time` — dispatcher 0.022·board_view 0.016·board_presenter 0.086·board_frame 0.257, 마지막은 디바운스 0.25 s 기다림) → **전 ≈ 406.9 s**(TEST_PLAN v0.7.6 "실측 약 409 s"와 같은 수준). 전 값을 따로 재려고 `ff8976c`를 `git archive`로 `build/scratch/` 아래에 풀어 `run_tests.sh`를 돌렸으나 그 임시 사본에서는 instance lock 등 107개가 실패(환경 차이 — 사본이 저장소 안)해 시간(464.8 s)을 쓰지 않았다 |
| `godot --windowed --resolution 1920x1080 -s res://build/scratch/P3-C/spike/own_world_probe.gd`(격리 HOME, 3회 — 3회째가 최종) | `display=macOS renderer=gl_compatibility adapter=Apple M4 can_draw=true` · §2 표 값 |

## 8. 계약 변경 요청 · Queen 결정 요청

- **Q-C1(스파이크 → 정본)**: §2 발견 두 건을 정본에 — ① PERFORMANCE_PLAN §5.4 SH-3 "퍼즐 20 m" → "카메라 맞춤 거리 이상"(N-C15) ② §6 표 glow high "켬(약하게)" 칸에 "퍼즐 SubViewport 제외"(N-C16), UI_UX_SPEC §4.6 "실측 필요" 줄을 실측 결과로. 단계 6 정본 반영 때 같이 할지.
- **Q-C2(정본 반영 후보 — 단계 6)**: ① CE §13.5 CD-T11의 `completion_seq_mismatch`를 CD-5(명령 대기 중 −1·두 번째 −1)에도 쓴다는 것(N-C01)을 §8.1 CD-5 줄에 ② LIM-T6 표현 계약을 "계획 합이 넘으면 비례 축소"로 지킨다는 구현 방식(N-C06) ③ BoardFrame 보조 API(N-C03)·SV-2 30 Hz = ONCE/DISABLED 교대(N-C04)·1 MP = 10⁶(N-C05)를 AR §7.2·PERFORMANCE_PLAN §5.10에 ④ 보드 카메라 yaw 방향·여백 6 % 해석(N-C10)을 UI_UX_SPEC §4.7에.
- **Q-C3(검증 규칙)**: STEP2 BRIEF §3 기대는 "실패 검사 = R1뿐"인데, headless `--phase 3`에서는 **R3도** 실패한다 — P1·P2 창 모드 ID 5개(`IT-LO-06`·`IT-LO-08`·`IT-SL-04`·`SCN-01`·`SCN-02`, 모두 `(windowed)`)가 `--windowed` 없이는 실행되지 않기 때문(내 ID·코드와 무관, 화면 잠김이라 `--windowed`로 돌려도 그리지 못함 — P2 Q-FX3-4). 단계 2 작업자 모두 같을 것이므로 기대를 "R1 + R3(창 모드 ID만)"으로 읽어도 되는지.
- 계약 변경 요청(시그니처): 없음 — 단계 0 스텁 시그니처를 그대로 채우고 보조는 더하기만 했다.
