# Phase 2 작업 메모 — P2-D 조립·시연·첫 성능 측정·사용자 점검 준비 (작업자 메모, 정본 아님)

> P2-D가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는다. 정본(ARCHITECTURE·DATA_MODEL·TEST_PLAN·PERFORMANCE_PLAN·GAME_DESIGN·
> UI_UX_SPEC·ADR·BRIEF)은 고치지 않았다 — 바꿀 곳은 아래 "정본 변경 요청"(문서·절·전/후 문장).
> 형식: `N-Dxx` = 정본과 다름 / 보충 / 실측, `Q-Dx` = Queen 결정 요청. 공통 규칙 = `PHASE1_WAVE1_BRIEF.md` §2~§5(소유 = 이번 단계 혼자).

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `58cf8d5`(빨리 감기 불필요). 기준선 `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`, testcase 518(V6 xml=static=518), T1 `BRAND_CHECK:PASS; I18N_CHECK:PASS; SCENE_PERF_CHECK:PASS; ASSET_CHECK:PASS`, G1 pass(dirty False) — run `20261129T230925Z-58cf8d5-50zy` |
| 0. 정본 읽기 | 완료 | PHASE2_PLAN 전체(단계 2 행·단계 1 진행 기록 Q-B1·Q-B2·Q-C1·Q-C2·bench 요청) · PHASE2_NOTES_A·B·C · WAVE1_BRIEF §2~§5 · BRIEF §8·D-001~D-050 · ARCHITECTURE §4.2·§5.14.3·§5.15·§7.1~§7.4·§9·§13 · ADR-0010·0026 · PERFORMANCE_PLAN §1.2·§1.3·§2·§3·§5.1·§6·§7·§10 · TEST_PLAN §7 |
| 1. 허브 조립 | 완료 | RigFactory → 보코·NPC 리그, P2-A 소품, asset_keys 실제 연결(없음 = boot_errors), 효과음(AudioManager 풀·버스·발소리 간격), 품질 적용, 오버레이 |
| 2. Q-B1·Q-B2·bench 프로필 | 완료 | SceneManager S5 args `input`·`audio` · `[layer_names]` · `CompositionRoot.build_profile()` |
| 3. 디버그 메뉴 「탐험 시험」 | 완료 | `core.ui.menu.explore_test`(ko 「탐험 시험」·en "Explore Test") |
| 4. 실제 리그 통합 시험 | 완료 | `tests/integration/explore/test_hub_assembly.gd` 4 + `tests/integration/app/test_explore_hub_shell.gd` 6 + `tests/unit/presentation/audio/test_audio_manager.gd` 5 + 성능 suite 1 · 판별력 변이 5/5 잡음 |
| 5. MAN-P2-01 시연 기록 | 완료 | `docs/phase-reports/evidence/P2/MAN-P2-01_2026-11-30.md` + `evidence/P2/demo/` 17장(0.6 MB) · 원본 `build/evidence/P2/demo/` 25장 |
| 6. 첫 성능 측정(M4) | 완료 | `docs/release/perf/P2_M4_2026-11-30.md` · 원자료 `docs/release/perf/data/2026-11-30_M4-DEV_P2/` · 86/86 COMPLETED(벤치 빌드 f225c56) |
| 7. Windows 측정 빌드 다시 | 완료 | `BoKo_bench_windows_1a44d25.zip` 42,281,667 B · SHA-256 `90dcd8b548002c6cd7f37272cb24d0f04ba823ded4af6e1a828e3e876811bc2f` · `WINDOWS_BENCH_HOWTO.md` 고침 |
| 8. 사용자 수동 점검 준비 | 완료 | `docs/phase-reports/PHASE2_MANUAL_CHECKS.md` · `tools/development/run_game.sh`(실행 확인 — 디버그 프로필 부팅·메인 메뉴) |
| 9. 끝 조건(`--phase 2 --windowed`·selftest·허브 스크린샷) | 완료 | `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261130T011533Z-f9d0c72-fgt1`, 커밋 `f9d0c72`) · selftest PASS 37 · 허브 스크린샷 `build/evidence/P2/hub/` 18장 + `index.md` |

## 만든 것 · 고친 것

| 경로 | 무엇 |
|---|---|
| `presentation/app/composition/composition_root.gd` | `core/data/assets/asset_keys.json` **없음·읽기 실패·해석 실패 = boot_errors**(`core_data_missing`·`core_data_unreadable`·`core_data_invalid` — N-D02), 같은 표를 ResourceManager·ModuleValidator에. `static build_profile(platform = null)`(bench 기능 태그 = bench · 디버그 = debug · 그 밖 = release). 로그 최소 수준 INFO = release·bench |
| `presentation/app/app.gd` | `_make_config()` = `CompositionRoot.build_profile()`(P2-C 요청 — OS 질의는 PlatformPort로만, N-D03) · 성능 오버레이 `PerfOverlay.create_if_allowed(profile)` → DebugRoot(디버그·벤치 프로필만, F3) · `SceneManager.set_audio(audio)` |
| `presentation/app/scene_manager.gd` | **Q-B1**: `content_args(route)` = route.args + `input`(셸 InputManager) + `audio`(셸 AudioManager) → TEST_SCENE 콘텐츠 루트 `setup`. `set_audio()` 보조(§5.14.3 setup 시그니처 그대로) |
| `presentation/audio/audio_manager.gd` | P2 기본: 버스 Music·Sfx·Voice(없으면 실행 중 생성 — 버스 배치 파일 없이), `apply_volumes` 네 버스, 효과음 풀 8(가장 오래된 것 끊기), `play_sfx(ref)`(core.sfx.* → AssetLoaderPort.resolve → load_now(core) · 실패 = false + WARN 참조당 1번), `play_ui(kind)`, **모든 BaseButton pressed → tap**(SceneTree.node_added — 화면은 AudioManager를 모른다), 재생 기록(시험) |
| `presentation/explore/explore_sfx.gd` (새) | `ExploreSfx` — 발소리(걸은 거리 ≥ 보폭마다: 걷기 0.9 m ≈ 0.30 s, 달리기 1.4 m ≈ 0.25 s, 느린 걸음 최대 0.6 s 간격) · 점프 · 착지(아래 속도 ≥ 2 m/s) · 상호작용 소리 |
| `presentation/explore/player_controller.gd` | 신호 더하기 `jumped()`·`landed(fall_speed)`(공중 ≥ 0.12 s) — 계약 신호 3개 그대로(N-D05) |
| `presentation/explore/world_hub_controller.gd` | 리그 조립(args 리그 → args `rig_factory` → `RigFactory.from_assets(services.assets)` · 플레이어 `core.rig.boko` · NPC = 마커 메타 `rig`/`appearance`), args `audio` → ExploreSfx, 품질(settings display.quality → `QualityPresets.apply` + `settings_changed(display)`에 다시), Sun 그룹 `boko_sun`, 조명 N-A15 값(환경광 흰색→하늘 35 % 0.62·햇빛 0.9 크림색·LINEAR) |
| `presentation/explore/test_hub/explore_test_hub.gd` | **꾸미기**(충돌 지형 그대로): 땅 덮개 풀 260·꽃 120(PropScatter, `boko_prop`, 충돌 없음, 구조물·NPC·시작·복귀 지점 비움) · 나무 10·큰 바위 2(+곁 바위 6, **충돌 있음** — 길·울타리 밀기 자리에서 먼 구석) · 울타리 보이는 것 = 로우폴리 1 m × 80(충돌 상자 높이 1.0 m에 맞춤) · 섬 = 잔디 윗판 + 흙 몸통 + 아래 바위 뿌리(island_hub) · 구름 12·먼 작은 섬 4 · 집 박공 지붕·문·창·굴뚝. NPC 마커 메타 `rig`: TestGuide = `core.rig.npc_cylinder`, TestBuilder = `core.rig.npc_box` |
| `presentation/characters/procedural_rig.gd` | 발밑 그림자 노드를 그룹 `boko_blob_shadow`에(QualityPresets SH-4 — low만 보임) |
| `presentation/menus/main_menu/main_menu_screen.gd` + `localization/{ko,en}/ui.json` | 디버그 빌드만 「탐험 시험」(`ExploreTest`) → T13 `open_test_scene(test_hub.tscn)` · 키 `core.ui.menu.explore_test` ko 「탐험 시험」 / en "Explore Test" |
| `project.godot` | **Q-B2** `[layer_names]` 3d_physics 1 World · 2 Player · 3 NPC · 4 Interact(편집기 표시용) |
| `tests/performance/bench/bench_hub.{gd,tscn}` (새) | BENCH-02 **실제 장면** = 조립된 시험 허브 + 대본(섬 한 바퀴 달리기 + 2.5 s마다 점프, 제품 InputMap 액션) — `--scene=res://tests/performance/bench/bench_hub.tscn` |
| `tests/performance/launcher/run_bench.{sh,ps1}` | `--scene`·`--render-scale`·`--tag`(sh) · 계획 full = BENCH-00 → (BENCH-02 허브·BENCH-01·BENCH-02 대리) × Rep → BENCH-02 허브 여유 3(sh·ps1 같게, 실행 id에 `hub`) |
| `tools/development/run_game.sh` (새) | 사용자 수동 점검용 한 줄 실행(가져오기 → 창 모드 게임, 점검용 기록 = `build/manual_home/`) |

## 시험 — 무엇으로 통과했나 (실물 / 대역) — 계획 ID 없음(ID 꼴 태그 없음)

| 파일 · 함수 | 모드 | 실물 | 대역 |
|---|---|---|---|
| `tests/integration/explore/test_hub_assembly.gd` `test_hub_builds_real_rigs_from_core_asset_keys` | headless | 시험 허브 전체 · RigFactory · ProceduralBokoRig·ProceduralNpcRig(cylinder·box) · ResourceManager + CoreDataLoader(실제 asset_keys) · QualityPresets(low → medium) | TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink) |
| 같은 파일 `test_walk_run_jump_interact_drive_the_real_rig_and_sounds` | headless | 위 + InputMap 실제 키 이벤트(explore_driver) · AudioManager(헤드리스 오디오) · ExploreSfx — 리그 상태 walk → run → idle → jump → idle → interact, NPC 리그 interact, 발소리 수 ≈ 걸은 거리 / 보폭(±1.5), 점프·착지·상호작용 소리 각 1 | 같음 |
| 같은 파일 `test_closing_the_hub_leaves_no_orphans` | headless | 허브·리그 해제, 고아 노드 수 ≤ 시작 전 | 같음 |
| `tests/integration/app/test_explore_hub_shell.gd` 5 | headless | 셸 전부(main.tscn·App.boot·SceneManager·UIManager·메인 메뉴·InputManager·AudioManager)·시험 허브 — 「탐험 시험」 버튼 → 허브 입력 = 셸 InputManager(Q-B1)·ExploreSfx·보코 리그·버튼 소리, 메인 메뉴 복귀 뒤 허브·리그 해제·문맥 0 · 모달(UI_MODAL)이 탐험 이동을 막음 · 릴리스 메뉴에 버튼 없음 · asset_keys 없음 = `core_data_missing` · `build_profile` | TestServices(ShellFixture 기본) · FakePlatform(release·bench 기능 태그) · InMemoryCoreData(빈 — 없는 파일) |
| `tests/unit/presentation/audio/test_audio_manager.gd` 5 | headless | AudioManager·ResourceManager·CoreDataLoader·실제 소리 파일·AudioServer — 키 5종 재생·풀 8·모르는 키 false + WARN 1·버스 Sfx/Music/Voice 음량·버튼 → tap · `[layer_names]` = PlayerTuning.LAYER_* | TestServices(MemoryLogSink) |
| `tests/performance/test_bench_runner_smoke.gd` `test_bench_02_runs_the_assembled_hub_scene` | headless 하위 프로세스(C6 밖 성능 suite) | 벤치 실행기 + bench_hub.tscn — COMPLETED, `settings.content = scene:…`, 품질 low 적용 기록(소품 > 0·발밑 그림자 ≥ 3·그림자 광원 0) | — |

## 정본과 다르게 한 곳 · 보충 · 실측 (N-D)

- **N-D01 (Q-B1 구현 — 계약 더하기)**: ARCHITECTURE §5.14.3 표 TEST_SCENE 행 args `{}` → 지금 `route.args + {input, audio}`(셸 InputManager·AudioManager). `SceneManager.content_args(route)`·`set_audio(audio)` 더함(setup 시그니처 그대로). HUB 행(P4)도 같은 두 키를 얹어야 한다. 허브는 `args["input"]`이 있으면 자기 InputManager를 만들지 않는다(없을 때만 — F6·시험·벤치).
- **N-D02 (asset_keys 없음 = boot_errors)**: ARCHITECTURE §4.2 v0.9.3 문장 "`assets/asset_keys.json`이 없으면(P1 — 파일은 P2 산출물) 검증기에 null(…), INFO 1줄"은 P2부터 맞지 않는다 → 없음도 Core 버그(`core_data_missing`, boot_errors → BOOT_ERROR). 경로 표기도 실제는 `core/data/assets/asset_keys.json`(CoreDataLoader 루트 `res://core/data/` + 상대 `assets/asset_keys.json`). P1의 "없으면 검증기 null"은 지웠다(테스트·셸은 모두 실제 CoreDataLoader로 조립 — 영향 0 확인: 전체 CI).
- **N-D03 (bench 프로필 위치)**: `App._make_config()`가 `OS.has_feature("bench")`를 직접 부르면 계층 규칙(forbidden_outside — `OS.*`는 platform만, presentation은 `OS.is_debug_build`만)에 걸린다 → `CompositionRoot.build_profile(platform)`(조립 루트가 GodotPlatformAdapter.has_build_feature로 묻는다)을 App이 부른다(App의 CompositionRoot 참조 = 기존 R-2 예외 하나 그대로).
- **N-D04 (성능 오버레이 연결)**: DebugRoot에 `PerfOverlay.create_if_allowed(profile)` — debug·dev_scene·bench만. F3 처리는 오버레이 한 곳(`handle_toggle_input` 기본 — InputManager의 `debug_overlay` 신호는 쓰는 곳이 없다, N-C05). 벤치 실행기는 측정 중 오버레이를 만들지 않는다(Q-C1 그대로).
- **N-D05 (PlayerController 신호 더하기)**: `jumped()`·`landed(fall_speed)` — §5.15 계약 신호 3개(`interacted`·`focus_target_changed`·`fell_and_recovered`)는 그대로, N-B01처럼 더하기만.
- **N-D06 (효과음 간격 — 정본에 없는 수치)**: GAME_DESIGN §10 효과음 목록에는 발소리 간격 규칙이 없다 → `ExploreSfx` 상수 한 곳: 보폭 걷기 0.9 m·달리기 1.4 m(속도로 섞음), 느린 걸음 최대 0.6 s, 0.4 m/s 아래 없음, 착지 소리 = 아래 속도 ≥ 2.0 m/s, 착지 뒤 0.15 s 발소리 쉼. 리그 걸음 주기(walk 0.45 s에 바운스 2 = 0.225 s)와 일부러 맞추지 않았다(그 속도면 초당 4.4번 — 시끄럽다는 판단, 사용자 점검에서 들어 보고 조정). UI 소리는 kind 3개 모두 `core.sfx.ui_tap`(UI_UX_SPEC 소리 절 P6).
- **N-D07 (버스는 실행 중 생성)**: `default_bus_layout.tres`가 없어 AudioManager가 Music·Sfx·Voice 버스를 실행 중에 만든다(이름으로 찾아 두 번 만들지 않음). 버스 배치 파일을 둘지는 P6(음악)과 함께.
- **N-D08 (시험 허브 꾸미기의 충돌)**: 나무·큰 바위에는 충돌(원기둥)을 줬다 — 사용자 점검 MAN-P2-02 "벽 통과 0"에서 나무를 지나가면 혼란. 풀·꽃은 충돌 없음(걸어 지나가는 풀). 품질 밀도(`boko_prop`)는 땅 덮개에만(나무는 밀도로 숨기면 보이지 않는 충돌이 남는다). SCN-01·02 길과 MAN-P2-02 울타리 밀기 자리에서 떨어진 구석에만 두었고 SCN-01·02 창 모드 재실행 PASS.
- **N-D09 (실측 — 창 1920×1080은 이 Mac에서 1900×920)**: 개발 머신 화면 = 1920×1080(배율 1.0, 메뉴 막대 30 px + Dock — 작업 영역 1920×972). `--windowed --resolution 1920x1080`은 macOS가 작업 영역에 맞춰 줄여 **게임 창 1900×920**(App 부팅 뒤)이 된다 — `--fullscreen`·`window_set_mode(EXCLUSIVE_FULLSCREEN)`·테두리 없는 창도 1920×1080이 되지 않았다(이 실행 환경에서 전체 화면 전환이 일어나지 않음, 실측 1920×940/1900×920). 그래서 "1920×1080" 시연·허브 스크린샷은 실제 창 **1900×920**, 1280×720은 그대로 1280×720. 성능 측정도 같은 창(결과 JSON `settings.resolution`에 실제 크기).
- **N-D10 (실측 — 품질 medium·high가 하얗게 뜬다)**: 조립 허브에서 medium(주 방향광 그림자 켬)으로 바꾸면 화면 전체가 밝게 바랜다. 원인 조사(같은 장면·같은 카메라, 땅 한 점 색, 1280×720): low (138, 230, 148) · low+MSAA 2× 같음 · low+배율 1.0 같음 · **low+햇빛 그림자만 켬 (199, 255, 214)** · 그림자 켬 + 햇빛 0.45 (170, 255, 185) · **환경광 0이면 그림자 켬/끔 같음 (104, 170, 104)**. → Compatibility(macOS M4, opengl3)에서 그림자를 켠 방향광이 있으면 **환경광(AMBIENT_SOURCE_COLOR)이 더 크게 더해진다**(엔진 동작 추정 — 확인 안 됨). 품질 표(PERFORMANCE_PLAN §6)는 고치지 않았다 → **Q-D1**.

- **N-D11 (플레이어 물리 시간 계측)**: PERFORMANCE_PLAN §1.2 `player_ms`("탐험 PlayerController 물리 처리" — 감싸기는 presentation 쪽)를
  `PlayerController.script_timer`(물리 처리 한 번의 µs) → `WorldHubController.set_perf_sampler()` → `PerfSampler.add_script_usec(&"player")`로
  연결했다. 셸에서는 디버그 오버레이의 표본기(App → SceneManager args `perf_sampler`), 벤치에서는 실행기의 표본기(bench_hub가 부모의
  `_sampler`를 읽는다 — 벤치 대본 코드). 측정 첫 시작(6cdddd1)에서 빠진 것을 알아채 측정을 멈추고 넣은 뒤 다시 빌드·측정했다(f225c56).
- **N-D12 (실측 — 이 Mac의 vsync 상한 약 40 FPS)**: 벤치 빌드(macOS 공식 릴리스 템플릿, opengl3 = "OpenGL API 4.1 Metal")를 창 모드로
  vsync 켬(실사용 측정 — §3.2)으로 돌리면 **빈 장면(BENCH-00)도 약 39.6 FPS**(프레임 간격 20~32 ms 고르게 퍼짐, 16.7 ms 계단 아님),
  vsync 끔(여유 측정)이면 같은 빈 장면 747 FPS(5 s 확인 실행). 화면 = 외부 1920×1080@60(배율 1.0). → M4의 실사용 측정 값은 **장면 비용이
  아니라 이 기기·드라이버의 vsync 동작이 정한 상한**이다(P2-C N-C18의 "BENCH-00조차 약 25 ms"와 같은 현상). 장면 비용은 여유 측정
  (vsync 끔) 행으로 본다 — 측정 기록에 두 표를 나눠 적었다.
- **N-D13 (런처 조건 기록의 잘못 셈)**: `run_bench.sh`의 `other_godot_processes`는 `pgrep -fil 'godot|boko'`라 명령줄에 "boko"가 들어간
  모든 프로세스(저장소 경로 `…/Boko/…`가 명령줄에 든 작업 셸 — 실측 확인)를 센다 → M4 실행마다 1~2로 적혔다(실제 Godot·BoKo 실행 파일은
  0 — 세션 확인 `pgrep -fil 'godot|BoKo_bench'` = 0, `conditions_session.txt`). 고칠 곳: 런처가 실행 파일 이름(`BoKo_bench`·`godot`)만
  세게(다음 런처 손볼 때 — 측정 중이라 이번엔 고치지 않았다).
- **N-D14 (절차 메시 캐시가 허브마다 새로)**: 허브에 들어갈 때마다 RigFactory(`from_assets`)·시험 허브 꾸미기가 새 ProceduralAssetLibrary로
  메시를 다시 만든다(ADR-0010 "절차 생성 비용은 캐시(core 범위)로 한 번만"과 다름). 시험 허브 첫 진입 끊김(first_entry_hitch_ms)에 들어
  있다(측정 기록 냉/온시작 표). 앱 수명 라이브러리 하나(조립 루트 또는 SceneManager가 쥐고 args `rig_factory`로)를 P4 월드 진입 측정
  (`world_enter_ms`) 때 넣기를 제안 — 지금은 바꾸지 않았다.

- **N-D15 (실측 — F3가 오버레이에 닿지 않았다)**: 오버레이가 `debug_overlay`를 직접 읽으면(P2-C 기본 `handle_toggle_input`) 셸에서는 InputManager가
  같은 키를 `_unhandled_input`에서 먼저 받아 처리됨으로 표시해(트리 순서상 먼저) F3가 오버레이에 오지 않았다(허브 캡처에서 발견). → 오버레이는 키를
  읽지 않고 App이 `InputManager.action_triggered(&"debug_overlay")`에 `toggle()`을 잇는다(N-C05 "한 곳 처리" = InputManager). 벤치 빌드(릴리스 템플릿)에서도
  반응하게 오버레이를 붙일 때 `input.debug_reactions = true`(ADR-0026 정정 줄 "디버그·벤치 빌드"). 시험 `test_f3_toggles_the_debug_overlay_through_the_shell_input`.
- **N-D16 (실측 — 허브 대본 한 자리의 끊김, 원인 미확인)**: BENCH-02 허브 실제 장면은 실행마다 측정 창 안에서 한 번 75~146 ms 프레임이 난다(한 바퀴의
  같은 자리 — 보코 약 (−4.6, 0, 4.9), 게시판 옆을 지나 시작 자리 쪽으로 돌 때, 시작 뒤 약 18.7 s). headless로 같은 대본을 돌리면 없다(렌더 쪽).
  게시판·NPC 초점 표시 재질을 미리 그려도 그대로(스크래치 확인). 첫 진입 끊김(워밍업 안 약 240 ms)과 별개. P7 프로파일링 대상 — 측정 기록에 적었다.
- **N-D17 (실측 — low 프리셋 배율 0.75가 M4에서 더 느리다)**: 여유 측정 허브 1920 low — 배율 1.0 830 FPS · 0.75(low 프리셋 값) 378 · 0.5 407.
  Compatibility의 3D 배율 < 1은 중간 렌더 타깃 + 확대 복사를 더한다(추정) → gpu_bound_sweep은 M4에서 판단 불가. 기준 기기(Windows)에서 다시 보고
  PERFORMANCE_PLAN §6 low의 `scaling_3d_scale`을 정할 것 → **Q-D3**.

## 판별력 확인 — 변이를 하나씩 넣고 해당 suite 실행(되돌림 = 원본 다시 쓰기, 스크래치 `build/scratch/P2-D/mutate.py`)

| # | 변이 | 실행한 suite | 결과 |
|---|---|---|---|
| M1 | SceneManager가 허브 args에 셸 InputManager를 넣지 않음(Q-B1) | `test_explore_hub_shell.gd` | 실패 — 셸 입력 = 허브 입력·모달 차단 시험 |
| M2 | NPC 마커 메타 `rig` 무시(늘 npc_basic) | `test_hub_assembly.gd` | 실패 — `test_hub_builds_real_rigs_from_core_asset_keys`(cylinder 기대) |
| M3 | asset_keys 없음을 boot_errors로 보지 않음 | `test_explore_hub_shell.gd` | 실패 — `test_missing_core_asset_key_table_is_a_boot_error` |
| M4 | 착지 신호를 내지 않음 | `test_hub_assembly.gd` | 실패 — `test_walk_run_jump_interact_drive_the_real_rig_and_sounds`(착지 소리 1 기대). 첫 시도는 `pass`로 바꿔 안 읽는 변수 경고 = 오류로 로드 실패 → 조건문으로 바꿔 다시 |
| M5 | 버튼 → tap 연결 없음 | `test_audio_manager.gd` | 실패 — `test_any_button_press_plays_the_tap_sound` |

## Mock(대역) 사용

- TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink — `real_catalogs`·`real_assets`로 CoreDataLoader·ResourceManager·GodotTranslationAdapter는 실물) · InMemoryCoreData(빈 — asset_keys 없음 시험) · FakePlatform(release·bench 기능 태그). 리그·소리·허브·셸·입력은 모두 실물. SCN-01·02는 FakeRig 그대로(P2-B).

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 58cf8d5) | run `20261129T230925Z-58cf8d5-50zy` · `CI_VERDICT RESULT: PASS failed_checks=0` · 518 testcase |
| `tools/development/build_windows_bench.sh --step fetch` · `verify` · `install` | `PASS fetched`(1,281,349,702 B) · `PASS verified`(SHA-512 공식 = 계산 `ca4d71c4…`, sha512_match true, SHA-256 `f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011`) · `PASS installed`(4.7.2.stable) |
| `tools/ci/run_tests.sh --add tests/integration/explore/test_hub_assembly.gd`(1차) | 3/3 PASSED, orphans 0 |
| `tools/ci/run_tests.sh --add tests/unit/presentation --add tests/integration/app --add tests/integration/explore` | 117/117 PASSED, orphans 0 |
| `tools/ci/run_ci.sh`(작업 중, 미커밋) | FAIL 1원인: 계층 L1 R-3 `get_tree().root`(AudioManager 버튼 연결) → 부모(Main) 아래만 보게 고침 → `check_layers.sh` PASS violations=0 |
| `tools/ci/run_tests.sh --windowed`(tests/ui — SCN-01·02 + 셸 창 4) | 6/6 PASSED(SCN-01 10.5 s · SCN-02 34.3 s) — 꾸미기 충돌(나무·바위)·조명 바꾼 뒤 |
| `tools/ci/run_tests.sh --add res://tests/performance` | 3/3 PASSED(BENCH-02 허브 장면 포함) |
| 캡처(스크래치 `build/scratch/P2-D/capture.gd` — 실제 셸 부팅 → 「탐험 시험」 → 실제 키 이벤트) | 1차(작업 중) demo 24장 · hub 9장 × 2 → 커밋 뒤 다시: demo 24장(f225c56 코드) · hub 9장 × 2(71fcdcb — F3 오버레이 보임) |
| 커밋 `6cdddd1` → `--step export`·`--step macos-local` → 측정 시작 | 측정 중 `player_ms` 계측이 없음을 알아 멈춤(N-D11) → 계측 넣고 커밋 `f225c56` → 다시 빌드(`BoKo_bench_windows_f225c56.zip` · macOS 벤치) |
| M4 측정(스크래치 `measure.sh` — 벤치 빌드 f225c56, `run_bench.sh` 한 줄씩) | 세션 `build/perf/P2_M4_20261129T234733Z` — 86/86 COMPLETED, 시간 초과 0. 첫 세션 2실행 뒤 스크립트 버그(bash 3.2 `set -u` + 빈 배열)로 멈춤 → 고쳐 같은 세션에 이어 씀(냉·온시작 2실행 유지). MC-2: 시작 0.99(통과) 뒤 1.4~3.3(실패 기록) |
| `python3 -I tools/development/summarize_bench.py build/perf/P2_M4_20261129T234733Z docs/release/perf/data/2026-11-30_M4-DEV_P2` | 실행 86 · 설정 34 · summary.json·runs_reduced.json·tables.md(스크래치 분석기와 같은 결과 — cmp 확인) |
| 끊김 조사(스크래치 `hitch_probe.gd`) | 창 모드: t = 18.7 s, (−4.5, 0, 4.7)에서 75 ms · 초점 표시 예열 뒤에도 같음 · headless: 없음(N-D16) |
| F3 오버레이 고침 → 커밋 `71fcdcb` · 문서·데이터 커밋 `1a44d25` → `--step export` | `WINDOWS_BENCH_BUILD RESULT: PASS exported` · `BoKo_bench_windows_1a44d25.zip` 42,281,667 B · SHA-256 `90dcd8b548002c6cd7f37272cb24d0f04ba823ded4af6e1a828e3e876811bc2f` · `BoKo_bench.exe` 109,268,480 B(`d34d36f3…0562` — 공식 템플릿 그대로) · `BoKo_bench.pck` 4,392,752 B(`2e8426b6…de22`) · `build_info.json` git_dirty false · 무해 ERROR 줄 6(N-C15) |
| `tools/ci/to 45 tools/development/run_game.sh` | 가져오기 → 창 1280×720 게임 — `services assembled … profile debug`, 메인 메뉴까지(45 s 뒤 강제 종료 — 점검용 기록 폴더는 지움) |
| 변이 5개(`mutate.py`) | 5/5 해당 시험 실패(위 표) — 되돌린 뒤 `git status` 깨끗 |

## 끝 조건 (실제 실행 — 커밋 `f9d0c72`, 깨끗한 트리)

| 조건 | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 2 --windowed` | run `20261130T011533Z-f9d0c72-fgt1` — **`CI_VERDICT RESULT: PASS failed_checks=0`** · testcase **533**(V6 xml = static = 533 — 기준선 518 + 이 작업 15) · W1 창 모드 6(SCN-01 10.5 s · SCN-02 34.3 s + 셸 창 4) · R1 required 127 missing 0 · R3 executed_passed 127, not_executed 0, failed 0 · L1 `LAYER_CHECK RESULT: PASS violations=0 files=305` · T1 `BRAND_CHECK:PASS; I18N_CHECK:PASS; SCENE_PERF_CHECK:PASS; ASSET_CHECK:PASS` · V3 `CHECK files=284 errors=0` · V11 orphans 0 · G1 commit f9d0c72 dirty False phase 2 · `verdict.json` SHA-256 `cb1db5fba5c53c0104334b3d61ea3f7b1effc5f64e9c04fb28107d89883033c7` |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=37 mismatches=0`(`tools/ci/` 무변경) |
| 조립 허브 스크린샷(실제 창) | `build/evidence/P2/hub/` — `hub_{1920,1280}_{play_spawn_low,play_npc_low,overview_low,closeup_low,deck_low,play_npc_medium,overview_medium,overlay}.png` + `menu_{1920,1280}.png` + `index.md`(1920 요청 = 1900×920 — N-D09) |
| 시연 | `docs/phase-reports/evidence/P2/MAN-P2-01_2026-11-30.md` · 원본 `build/evidence/P2/demo/` |
| Windows 측정 빌드 | `build/windows_bench/BoKo_bench_windows_1a44d25.zip` 42,281,667 B · SHA-256 `90dcd8b548002c6cd7f37272cb24d0f04ba823ded4af6e1a828e3e876811bc2f`(커밋 1a44d25 — 코드는 f9d0c72와 같음, 그 뒤는 문서만) |

## 첫 성능 측정 요약 (M4 — 판정 아님, 기준 기기 아님 — 전체 = `docs/release/perf/P2_M4_2026-11-30.md`)

| 장면(1920 요청 창 = 실제 1920×940) | 품질 | 실사용 fps_avg(vsync 켬 — 이 Mac 상한 ≈ 40) | 여유 fps_avg(vsync 끔) | frame_ms p99(실사용) | draw call | primitives | RSS 최대 MiB | cpu_render p95 ms | player_ms p95 | gpu_render |
|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-02 허브(실제) | low | 36.9 | 830(배율 1.0) · 378(배율 0.75 = 프리셋) | 32.6 | 69 | 6.1 k | 221.1 | 3.63 | 0.36 | 미지원 |
| BENCH-02 허브(실제) | medium | 36.4 | 359 | 33.3 | 161 | 13.4 k | 223.3 | 3.79 | 0.36 | 미지원 |
| BENCH-02 허브(실제) | high | 34.6 | 208 | 35.3 | 183 | 17.3 k | 220.2 | 6.21 | 0.37 | 미지원 |
| BENCH-02 허브(대리) | low | 38.2 | 381 | 31.0 | 43 | 45.4 k | 207.6 | 3.05 | — | 미지원 |
| BENCH-01 퍼즐(대리) | low | 36.1 | 442 | 33.4 | 135 | 20.7 k | 225.8 | 4.88 | — | 미지원 |
| BENCH-00 빈 장면 | low | 39.6 | (확인 실행 747 — 1280 창, 5 s) | 30.2 | 0 | 0 | 197.9 | 2.27 | — | 미지원 |

냉시작(새 사용자 폴더) 엔진 시작 → 장면 557 ms · 첫 진입 끊김 246.3 ms / 온시작 502~531 ms · 238.9~239.5 ms. 1280×720 창도 같은 경향(전체 표).

## Queen 결정 요청 (Q-D)

- **Q-D1 (품질 medium·high가 하얗게 바랜다 — N-D10)**: Compatibility(M4 opengl3)에서 그림자를 켠 방향광 + AMBIENT_SOURCE_COLOR 환경광이면 밝게 뜬다.
  고를 것: ① 그대로 두고 Windows 기준 기기에서도 같은지 본 뒤 정함 ② 그림자를 켤 때 환경광 세기 보정(실측 비율로 — 원인 이해 없이 맞추는 땜질)
  ③ 환경광 소스를 바꿔 다시 실측(SKY 등) ④ medium·high의 실제 그림자를 P7까지 미룸. 사용자 점검(MAN-P2-03)은 기본 low라 영향 없음.
- **Q-D2 (1920×1080 창 — N-D09)**: 이 Mac에서는 1920×1080 창이 1900×920(시연·허브)·1920×940(벤치)이 된다. SCN-01·02(`run_tests.sh --windowed
  --resolution 1920x1080`)도 같은 창으로 돈다. 그대로 "1920×1080 요청 창"으로 기록할지, 1920×1080 전체 화면 증거가 꼭 필요하면 다른 화면(또는
  사용자가 Dock 숨김)에서 다시 찍을지.
- **Q-D3 (low 배율 0.75 — N-D17)**: M4에서는 배율 0.75가 1.0보다 느리다. PERFORMANCE_PLAN §6 low의 `scaling_3d_scale`을 Windows 기준 기기 측정 뒤
  정하기(그때까지 0.75 유지 — 정본 값).
- **Q-D4 (허브 대본 끊김 — N-D16)**: 75~146 ms 한 번(렌더 쪽, 원인 미확인)을 P7 프로파일링 목록에 올릴지, Phase 2 수정 라운드에서 먼저 볼지.
- **Q-D5 (부하 통제 실패 측정의 지위)**: 이 M4 기록은 MC-2를 지키지 못했다(같은 Mac의 다른 작업). 게이트가 보고형이라 "측정 완료"로 쓰되 수치는 참고 —
  다른 작업이 없는 시간에 다시 잴지.
- **Q-D6 (런처 `other_godot_processes` 잘못 셈 — N-D13)**: 다음 런처 손볼 때 실행 파일 이름만 세게 고칠지(작은 변경 — 지금은 측정 뒤라 두었다).
- **Q-D7 (절차 메시 캐시 — N-D14)**: 앱 수명 ProceduralAssetLibrary/RigFactory 하나를 둘 위치(조립 루트 또는 SceneManager)와 시점(P4 월드 진입 측정 때).


## 정본 변경 요청 (문서 · 절 · 전 → 후) — P2-D는 정본을 고치지 않았다

1. **ARCHITECTURE §5.14.3 SceneManager 표 "씬 루트 setup의 args" 열**
   - 전: `| TEST_SCENE | route.scene_path 인스턴스 | clear() | stage | {} |` · HUB 행 `{world_id, anchor} + route.args`
   - 후: TEST_SCENE `route.args + {input: 셸 InputManager, audio: 셸 AudioManager, perf_sampler: 성능 오버레이 표본기(디버그·벤치 프로필만)}` ·
     HUB `{world_id, anchor} + route.args + {input, audio, perf_sampler}`. 코드 블록에 `func set_audio(audio: AudioManager) -> void`·
     `func set_perf_sampler(sampler: PerfSampler) -> void`·`func content_args(route: Route) -> Dictionary`(보조) 더하기. (Q-B1 → P2-D 구현, N-D01)
2. **ARCHITECTURE §4.2 첫 항목의 asset_keys 문장**
   - 전: "`assets/asset_keys.json`이 **없으면**(P1 — 파일은 P2 산출물) 검증기에 null(Core 자산 키 대조 생략 — …), ResourceManager에는 빈 표, INFO 1줄. 있는데 읽기·해석 실패 = Core 버그 → `boot_errors`."
   - 후: "`core/data/assets/asset_keys.json`(CoreDataPort 상대 경로 `assets/asset_keys.json`)이 없거나 읽기·해석에 실패하면 Core 버그 → `boot_errors`(`core_data_missing`·`core_data_unreadable`·`core_data_invalid`). 읽은 표 하나를 ResourceManager(RM-5 — RigFactory·AudioManager가 `core.rig.*`·`core.sfx.*`를 푼다)와 ModuleValidator에 넣는다(v0.9.4 — P2-D N-D02)."
3. **ARCHITECTURE §4.1 App 공개 보조 문단 끝**에 더하기: "조립 설정의 profile = `CompositionRoot.build_profile()`(기능 태그 `bench` = bench · 디버그 빌드 = debug · 그 밖 = release — OS 질의는 PlatformPort, P2-D N-D03). 디버그·벤치 프로필이면 `PerfOverlay`를 DebugRoot에 붙이고 그 표본기를 SceneManager에 넘긴다(N-D04)." · §4.2 코드 블록 `static func build_profile(platform: PlatformPort = null) -> StringName` 한 줄.
4. **ARCHITECTURE §5.15 PlayerController 블록**에 더하기: `signal jumped()` · `signal landed(fall_speed: float)`(공중 ≥ 0.12 s) · `var script_timer: Callable`(물리 처리 µs — PERFORMANCE_PLAN §1.2 `player_ms`). **AudioManager 블록** 머리 주석: "P2 기본 = 버스 Music·Sfx·Voice(없으면 실행 중 생성) · 효과음 풀 8 · 트리에 들어오는 모든 BaseButton의 pressed → `play_ui(&"tap")`(화면은 AudioManager를 모른다)". **WorldHubController**(§7.2 그림 옆 설명): args `audio`·`rig_factory`·`player_rig_key`·`perf_sampler`, NPC 마커 메타 `rig`·`appearance`(P4 world.json `npcs[].rig`가 오면 그쪽).
5. **PERFORMANCE_PLAN §7.1 BENCH-02 행**에 더하기: "P2 실제 장면 = `tests/performance/bench/bench_hub.tscn`(조립된 시험 허브 — 보코·NPC 2 절차 리그·P2-A 소품·카메라, 섬 한 바퀴 달리기 + 2.5 s마다 점프 대본, `--scene=`), 대리 장면(standin)과 섞지 않는다". **§2.3 런처** 사용 줄에 `--scene`·`--render-scale`(sh `--tag`) 더하기, 기본 계획 = BENCH-00 → (BENCH-02 허브·BENCH-01·BENCH-02 대리) × 5 → BENCH-02 허브 여유 3.
6. **PERFORMANCE_PLAN §6 표 아래 U-PP-07 결과 줄**(측정 기록 `docs/release/perf/P2_M4_2026-11-30.md` 근거): `scaling_3d_scale`·MSAA는 Compatibility에서 동작(값 반영 확인), **그림자를 켠 방향광 + AMBIENT_SOURCE_COLOR 환경광에서 화면이 밝게 바랜다**(N-D10) — Q-D1 결정 뒤 문구.
7. **GAME_DESIGN §10 효과음**: 발소리 간격 규칙(보폭 걷기 0.9 m·달리기 1.4 m, 느린 걸음 최대 0.6 s, 착지 소리 = 아래 속도 ≥ 2 m/s — `ExploreSfx` 상수 한 곳)과 `core.sfx.interact`(N-A11) 더하기 — 사용자 귀 점검(PHASE2_MANUAL_CHECKS §6) 뒤 확정.
8. **TEST_PLAN §7.1 기록 파일 이름**: 정본 `docs/phase-reports/evidence/P<N>/MAN-<id>_<YYYY-MM-DD>.md` ↔ 이번 지시 `docs/phase-reports/evidence/P2/MAN-P2-01_2026-11-30.md`(지시대로 만들었다). 둘 중 하나로 맞추기.
9. **UI_UX_SPEC WF-02(메인 메뉴)**: 디버그 빌드 전용 단추에 「탐험 시험」(`core.ui.menu.explore_test`, 시험 허브 — T13) 더하기(「시험 장소」와 같은 줄).
