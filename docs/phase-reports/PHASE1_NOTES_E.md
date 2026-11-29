# Phase 1 작업 메모 — P1-E 셸·조립 (작업자 메모, 정본 아님)

> P1-E가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는다. 정본(ARCHITECTURE·DATA_MODEL·TEST_PLAN·UI_UX_SPEC·ADR·BRIEF)은 고치지 않았다.
> 형식: `N-Exx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안". `Q-Ex` = Queen 결정 요청.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `c7c2266`(지시 커밋과 같음 — 빨리 감기 불필요). 기준선 `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`, V6 `xml=348 static=348`(run `20261129T061653Z-c7c2266-p78c`) |
| 0. 정본 읽기 | 완료 | STEP2_BRIEF §1·§2, WAVE1_BRIEF §2~§5, NOTES(A)·B·C·D(P1-E 몫), BRIEF §8, ARCHITECTURE §2.4 규칙 표·§4.1~§4.5·§5.8·§5.10·§5.14 전부·§5.15 UIManager·InputManager·AudioManager·§6.1·§7.1~§7.4·§8·§10.1, TEST_PLAN §1.2~§1.4·§3.7~§3.10(내 몫 ID)·§3.16·§4.1~§4.5·§5·§6.2 P1, UI_UX_SPEC §2·§4.2·§7·§9, WF-01·02·10·11·14, MODULE_SYSTEM §8.1, layer_rules.json |
| 1. D44-1 | 완료 | `save_manager.gd` 불러오기 안내 `toast_requested` emit 삭제 + 단언 2파일(SD-T12·T14 · IT-SL-05). 커밋 `b62376a` |
| 2. 조립 | 완료 | AppServices(`core/application/common/` — §4.2·§10.1 위치) · CompositionRoot · TestServices. 커밋 `b62376a` |
| 3. 셸·화면 | 완료 | App·Main·SceneManager(S1~S7)·UIManager·InputManager(P1 메뉴 액션)·AudioManager(P1 Master 음량)·테마(UiTokens·ThemeFactory)·메인 메뉴·설정·일시정지·부팅 스플래시·시작 오류·알림·확인·토스트·로딩 덮개·시험 씬·메뉴 배경·UI 순회. 커밋 `c6f1b04` |
| 4. 셸 시험 | 완료 | SD-T26 · LK-T01·T03·T05 · D44-1 안내 1회 · 부팅 실패(커밋 `8ad343b`) · IT-SL-01~03(`231b760`) · IT-LO-01·03·04(`1d07237`) · LG-T01(`ccae38c`) · IT-SL-11·12 + 하네스(`ba658f2`) · 창 모드 IT-SL-04·IT-LO-06·실제 화면 기하(`4e27681`). **ES-T12는 Q-E1 대기**(테스트·패치는 `tests/integration/scene/pending_q_e1/` — `.gdignore`) |
| 5. W1 창 모드 CI | 완료 | `run_ci.sh --windowed` → C6 뒤 W1(tests/ui 실제 창, `gdunit_wnd/`), judge `W1` 검사(W1 단계가 있는 실행에만). `judge_ci.py --selftest` = `CI_SELFTEST RESULT: PASS cases=16 mismatches=0`(바뀐 뒤). 커밋 `2b2ec7d` |
| 6. 스크린샷 | 완료 | 실제 창 실행(`--ui-tour`) → `build/evidence/P1/`(아래 목록). 실행 로그 BokoLog ERROR 0 |

## 만든 것

| 계층 | 파일 | 내용 |
|---|---|---|
| application | `core/application/common/app_services.gd` `AppServices` | §4.2 필드 그대로 + `add_disposer()`·`dispose()`·`is_disposed()`(N-E02) |
| composition | `presentation/app/composition/composition_root.gd` `CompositionRoot` | §4.2 조립 순서(잠금 맨 앞 → logger(held면 FileLogSink 없음) → 포트 → events → 레지스트리 → 서비스 → game). Q-D4 ①~⑥, 개발 런처 인수(MODULE_SYSTEM §8.1, 디버그만), Core 자산 키 표(없으면 null — N-E05), 엔진 오류 포착기 install/uninstall |
| presentation/app | `app.gd`(Autoload `App`) · `main.tscn`·`main.gd` · `scene_manager.gd` `SceneManager` | §6.1 부팅 순서·LK-5/6 처리·D44-1 안내·창 닫기 → T16 · 셸 노드·프레임 구동·잠금 하트비트(acquired·acquired_stale만)·**트리 일시정지 적용 유일 지점**(GM-7·R-18) · S1~S7·SC-8·T18 보고 |
| presentation/app/debug | `test_scene.tscn/.gd` · `ui_tour.gd` | 시험 씬(T13 — 도는 상자·자기 CanvasLayer UI) · P1 화면 순회 스크린샷(디버그 빌드 `--ui-tour --out=`) |
| presentation/ui | `ui_manager.gd` `UIManager` · `theme/ui_tokens.gd` `UiTokens` · `theme/theme_factory.gd` `ThemeFactory` · `widgets/loc_text.gd` `LocText` · `widgets/ui_build.gd` `UiBuild` · `overlays/{toast,notice_dialog,confirm_dialog}.tscn/.gd` · `overlays/loading_overlay.gd` | 화면 스택·모달·토스트·D-036 배율·레이아웃 모드 · 토큰(§7.1·§7.4·§7.5·§7.7) · 테마(D44-5 글꼴 사슬·시스템 대체 끔) · 인수 문장 라벨(§9.2-2) · 조립 도우미 · 공용 오버레이 · 전환 덮개 |
| presentation/menus | `main_menu/{main_menu_screen,menu_backdrop}` · `settings/settings_screen` · `pause/pause_menu` · `boot/{boot_splash,boot_error_screen}` | WF-02·WF-11·WF-10·WF-01·WF-14 §6의 P1 최소판 |
| presentation/input·audio | `input/input_manager.gd` `InputManager` · `audio/audio_manager.gd` `AudioManager` | P1 메뉴 액션(ui_back·pause)·문맥 스택·전환 잠금 · Master 음량(N-E12) |
| localization | `localization/{ko,en}/ui.json` | 새 키 `core.ui.notice.no_world` 하나(같은 커밋 `c6f1b04`) |
| tests/support | `test_services.gd` `TestServices` | 가짜로 채운 AppServices — **제품 CompositionRoot.build()에 대역 포트를 넘겨** 같은 순서·같은 중계로 조립 |
| tests | `integration/app/{shell_fixture.gd,test_boot_shell.gd}` · `integration/scene/test_scene_transition_leaks.gd` · `integration/save/{flow_support.gd,test_save_load_flow.gd,test_instance_lock_e2e.gd,instance_harness.sh}` · `integration/localization/test_localization_screens.gd` · `integration/logging/test_log_privacy.gd` · `ui/test_shell_windowed.gd` · `integration/scene/pending_q_e1/`(ES-T12 + 패치 — Q-E1) | 아래 표 |
| tools/ci | `run_ci.sh`·`ci_pipeline.py`·`run_tests.sh`·`judge_ci.py`의 W1 부분 | N-E17 |

## 계획 ID(P1-E 몫) — 어떤 구현으로 통과했나

| ID | 파일 · 함수 | 실물 / 대역 | 변형 |
|---|---|---|---|
| SD-T26 | `integration/app/test_boot_shell.gd` `test_single_instance_lock_rules` | 실제 셸(App.boot·화면) + FileLogSink 실파일. **대역**: FakePlatform(잠금 결과 주입)·FakeClock·InMemorySaveStorage·MemoryLogSink | — |
| LK-T01·T03·T05 | `integration/scene/test_scene_transition_leaks.gd` | 실제 셸 + 제품 ResourceManager·GodotTranslationAdapter·CoreDataLoader. 대역: FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink | — |
| IT-SL-01 | `integration/save/test_save_load_flow.gd` `test_progress_round_trip_through_rebuild` | 실물 FileSaveStorage·서비스 전부. 대역: FakeClock·FakePlatform·MemoryLogSink. SceneManager 자리 = 테스트(on_route_finished) | **P1 변형 — 원형 P4** |
| IT-SL-02 | 같은 파일 `test_screen_state_restored_on_continue` | 첫 실행 = 서비스만, 다시 조립 = **실제 셸** + FileSaveStorage | **P1 변형 — 원형 P4** |
| IT-SL-03 | 같은 파일 `test_draft_restored_on_stage_enter` | 실물 FileSaveStorage·StageManager·GameManager | **P1 변형 — 원형 P3·P4** |
| IT-SL-04 (창) | `ui/test_shell_windowed.gd` `test_quit_request_saves_synchronously` | **실제 창**(W1) + 실물 GodotPlatformAdapter(종료 처리기만 기록용)·InstanceLock·SystemClock·FileSaveStorage. 대역: MemoryLogSink | — |
| IT-SL-11 | `integration/save/test_instance_lock_e2e.gd` `test_second_instance_refused` | **실제 프로세스 2개**(instance_harness.sh refuse — 대역 없음) | — |
| IT-SL-12 | 같은 파일 `test_stale_lock_reclaimed_end_to_end` | ①②④·대조 = 실제 셸 + 실물 GodotPlatformAdapter·InstanceLock·SystemClock·FileSaveStorage(대역 MemoryLogSink) · ③ = 실제 프로세스 SIGKILL + 35 s 실제 대기(하네스 kill) | — |
| IT-LO-01 | `integration/localization/test_localization_screens.gd` `test_switch_updates_open_screen` | 실제 셸 + GodotTranslationAdapter(자동 번역)·CoreDataLoader. 대역: FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink | — |
| IT-LO-03 | 같은 파일 `test_switch_during_run_no_effect` | 실제 셸 + 견본 모듈 StageSession | **P1 변형 — 원형 P3** |
| IT-LO-04 | 같은 파일 `test_locale_persisted_and_applied_on_boot` | 실제 셸 두 번 + 실물 FileSaveStorage, 설정 화면 언어 카드 경로 | — |
| IT-LO-06 (창) | `ui/test_shell_windowed.gd` `test_ui_tour_no_raw_keys` | **실제 창**(W1) + 실제 셸 | **P1 변형 — 원형 P3·P4·P6** |
| LG-T01 | `integration/logging/test_log_privacy.gd` `test_logs_and_reports_have_no_personal_data` | 실제 셸 + **실제 FileLogSink·EngineErrorCapture·FileModuleReportSink** + privacy_scan.gd. 대역: FakeClock·FakePlatform·InMemorySaveStorage(실패 주입)·InMemoryModuleSource(깨진 견본)·InMemoryCoreData(boot_error 경로)·MemoryLogSink | — (대상 일부 없음 N-E16) |
| ES-T12 | `integration/scene/pending_q_e1/test_shell_pause.gd` `test_shell_keeps_processing_while_tree_paused` | 실제 셸 + 시험 씬 + 일시정지 메뉴 | **Q-E1 대기 — 커밋된 트리에서는 실행 안 됨(R1 missing 1)** |
| IT-LO-08 보강(D44-4) | `ui/test_shell_windowed.gd` `test_p1_screens_pseudo_locale_geometry`(ID 없음 — N-E25) | 실제 창 + 실제 테마·글꼴 + 의사 로케일 xx, 1920×1080·1280×720 | — |
| (ID 없음) | `test_boot_shell.gd` `test_load_notice_shown_once_after_main_menu`(D44-1) · `test_core_catalog_failure_shows_boot_error` | 실제 셸 | — |

반증 확인(녹색만 내지 않음): ① UIManager·SceneManager의 `queue_free`를 빼면 LK-T01·T03·T05 모두 FAIL(고아 46·1,900 등) → 원복 ② App.boot에 닉네임·user:// 실제 경로를 로그로 남기게 하면 LG-T01 FAIL(`L9 nickname`) → 원복(경로는 BokoLog.redact 2차 방어가 지움) ③ ES-T12는 지금 GameManager에서 FAIL(PAUSED 거부), 패치를 대면 PASS ④ W1 판정: 지난 실행 사본의 `gdunit_wnd` XML에 `<failure>`를 심으면 `W1 fail V5:failures=1`, XML을 지우면 `W1 fail V4·V6·…`.

## P1 변형 실행 표 (Queen D-045 — 원형은 표의 Phase에서 다시 실행)

| ID | 원형 전제(뒤 Phase) | P1 변형(공개 API만 — 저장 파일·SaveData를 꾸미지 않음) | 확인 못 한 것(전제 없음) | 원형 재실행 |
|---|---|---|---|---|
| IT-SL-01 | W1 s01~s03를 기준 해답으로 진행(코딩 엔진 P3·W1 콘텐츠 P4·진행을 쓰는 ProgressionService·MissionService P4) | 고정 견본 alpha_world로 흐름 T5·T6·T7·T11·T16(GM-5 위치 기록·GM-4 close_stage·flush) + 초안 2개(SaveManager.put_draft — P1에서 초안을 만드는 공개 경로) + 설정(locale·ui_scale·음량) → 서비스 폐기 → 같은 루트로 다시 조립 → **저장 문서 전체·설정 문서 전체 동일** | 별·코인·XP·미션·업적·통계를 **바꾸는** 공개 경로가 P1에 없다 → 기본값끼리만 같음 | P4 |
| IT-SL-02 | `last_location {adventure_island, NpcPip}` + "이어 하기" → 그 허브·그 마커(허브 화면 world_hub P4, 진행 기록 P4) | 흐름으로 last_location {alpha_world, PlayerSpawn}·설정 en·ui_scale 1.25를 만든 뒤 **실제 셸**로 다시 조립 → 언어 en 적용(OS 언어 ko보다 저장 설정 우선)·메인 메뉴 영어·배율 = max(자동, 1.25)·last_location 복원 | 「이어하기」 버튼·T3 → 허브 이동: P1에는 진행 기록을 만드는 공개 경로가 없어 `has_save()`가 늘 false(Q-E7), 허브 화면도 없음 | P4 |
| IT-SL-03 | 초안이 있는 스테이지 진입(퍼즐 화면 P3, W1 P4) | 견본 alpha_world.s01에 초안 저장 → 다시 조립 → T5·T6·T7(`GameManager.enter_stage`) → Route.puzzle의 session·StageManager 세션 프로그램 `to_dict()` = 초안 | 퍼즐 화면(CodingEditorScreen)에 블록으로 보이는지 | P3·P4 |
| IT-LO-03 | 프로그램 실행 중 전환 → 명령열·결과 동일, 말풍선만 갱신(실행 엔진·말풍선 P3) | "실행 중" = 시험 씬이 프레임마다 도는 중 + 열린 StageSession(견본) → en 전환 → 시험 씬 인스턴스·전환 세대·Flow·세션·프로그램·저장 문서 불변, 시험 씬은 계속 돌고 열린 화면 문장만 바뀜 | 명령열·실행 결과(엔진 없음) | P3 |
| IT-LO-06 | 화면 19종 순회 ko·en(창 모드) | Phase 1에 있는 화면·상태 13가지(메인 메뉴·부팅 스플래시·설정 소리/언어·시작 오류 2종·알림 3종·끝내기 확인·일시정지·토스트·시험 씬) × ko·en, 실제 창 | 나머지 화면(월드맵·허브 HUD·퍼즐 계열·보상·보코 상태·학습 가이드·보호자 공간·첫 실행 등 — P3·P4·P6) | P3·P4·P6(그 화면이 생길 때마다) |

## 정본과 다르게 한 곳 / 보충 (Queen 검토 요청)

- **N-E01 AppServices 위치** — STEP2_BRIEF §2 소유 문구 "`presentation/app/composition/**`(CompositionRoot·AppServices — §10.1 위치 그대로)" — §4.2·§10.1은 AppServices = `core/application/common/app_services.gd`이고, 화면(presentation)이 `setup(services: AppServices, …)`로 받으므로 composition 계층에 두면 R-2 위반이다 → §10.1 위치(application/common)에 새로 만들었다. 소유 확인 요청.
- **N-E02 AppServices 더하기** — §4.2 필드 그대로 + `add_disposer(Callable)`·`dispose()`·`is_disposed()`: 조립 해제(테스트·App.shutdown) 때 조립 루트가 맡긴 정리(엔진 오류 포착기 uninstall·로그 파일 닫기 — application은 infrastructure 타입을 모르므로 Callable)와 `events.dispose()`. 제안: §4.2 코드에 두 메서드 한 줄.
- **N-E03 CompositionRoot.build 시그니처·개발 인수** — §4.2 `static func build(config) -> AppServices` → `build(config, quit_handler: Callable = Callable(), overrides: Dictionary = {})`(더하기만). quit_handler = N-B06(인프라는 트리에 닿지 않음 — App이 `get_tree().quit`을 넘김), overrides = TestServices가 **같은 조립 코드**에 대역 포트를 넘기는 길(§4.5 "TestServices.build(overrides)"). 개발 런처 인수(MODULE_SYSTEM §8.1)는 "App이 get_user_args()를 AppConfig로 옮긴다"로 적혀 있지만 ① presentation은 `OS.*`를 못 쓰고(R-16) ② PlatformPort는 build 안에서 만들어지며 ③ `--dev-save`의 save_root가 **잠금보다 먼저** 정해져야 하므로 CompositionRoot가 platform을 만든 직후 `platform.get_user_args()`로 AppConfig에 옮긴다(디버그 빌드만, 릴리스 = 무시 + WARN, test 프로필은 보지 않음). 제안: §8.1 배선 문장을 "CompositionRoot가(잠금 전)"로.
- **N-E04 App 보충** — `boot(main, services: AppServices = null)`(테스트가 TestServices로 같은 부팅 순서를 돌게) · `shutdown()`(테스트 조립 해제 — 구독 끊기·트리 일시정지 해제·dispose·auto_accept_quit 복원) · `get_services()` · `get_boot_outcome()`(&"started"·&"held"·&"failed"). Main은 `App` 식별자 대신 `get_node("/root/App")`로 부른다 — `--script` 단독 로드(C2 check_scripts)에서 Autoload 이름이 식별자로 풀리지 않아 `Identifier not found: App`(실측). `"/root"`는 presentation/app 안이라 R-3 허용.
- **N-E05 P1 Core 데이터** — §6.1 "blocks·mechanics·progression·asset_keys·presets를 build 안에서" — `core/data/**`가 아직 비어 있다(blocks·mechanics = P3, progression = P4, asset_keys = P2, presets = P2·P4). P1 CompositionRoot는 `assets/asset_keys.json`만 읽는다: **없으면 검증기에 null**(ModuleValidator가 Core 자산 키 대조를 건너뜀 — 빈 표를 주면 견본 모듈의 `core.rig.npc_basic`이 REF_UNKNOWN_CORE_ASSET_KEY로 격리됨, 실측), ResourceManager에는 빈 표, 있는데 깨졌으면 boot_errors. BlockRegistry·MechanicRegistry = P1 스텁 그대로. 제안: P2에서 asset_keys.json이 생기면 "없음 = boot_errors"로 바꾼다(그 Phase의 작업자에게).
- **N-E06 로그 싱크·수준** — profile != test → ConsoleLogSink(+ 포착기), test → overrides `log_sinks`(MemoryLogSink는 tests/support라 조립 루트가 모른다), `enable_file_log ∧ 잠금 ≠ held` → FileLogSink(`<save_root>logs/`). 최소 수준: release = INFO, 그 밖 = DEBUG. 엔진 오류 포착기는 test 프로필에서 기본 끔(`install_engine_capture`로 켬 — LG-T01).
- **N-E07 글꼴 시스템 대체 끔(D44-5)** — `allow_system_fallback = false`를 글꼴 `.import`(P1-C 영역 `assets/fonts/**`)가 아니라 ThemeFactory가 불러온 FontFile에 실행 중 건다(캐시된 같은 리소스 — 모든 사용처에서 같은 값이어야 하므로 무해). 제안: `.import`의 `allow_system_fallback=false`로 옮기면 에디터 미리보기도 같아진다(Q-E5).
- **N-E08 테마 = 코드로 굽기** — UI_UX_SPEC §7.8의 `ThemeFactory`·`UiTokens`만 만들었다(`boko_theme.tres`·`fonts/*.tres`·`ThemeOptions`·`BlockStyles` = P3·P4). 시험 씬은 자기 CanvasLayer라 UIRoot의 Theme을 물려받지 못해 `ThemeFactory.build()`를 직접 건다.
- **N-E09 SceneManager의 P1 Route** — MAIN_MENU·BOOT_ERROR·TEST_SCENE만 화면이 있다. WORLD_MAP(P4)·HUB(P4 world_hub)·PUZZLE(P3 coding_editor)은 S6 `screen_unavailable` → T18(GameManager 대체 경로). 보충: S2는 SC-8의 "다음 유휴 시점"에 **덮개가 다 덮인 뒤**를 더해 시작한다(떠나는 화면이 반투명 덮개 아래에서 사라지지 않게), S7의 transition_finished는 덮개가 다 걷힌 뒤. `transition_time_scale`(테스트 = 0 — 같은 S1~S7 순서, 연출 없음).
- **N-E10 전환 연출** — 구름 와이프·타일 넘김 대신 하늘색 페이드(움직임 줄이기 모양), 1 s 넘으면 "불러오는 중", 5 s 넘으면 "조금만 기다려 줘…". 30 s 오류 처리·진행 막대·팁 카드는 P2·P4.
- **N-E11 P1 화면 범위(P4·P6 항목 숨김)** — 메인 메뉴: 월드맵(P4)·보호자 공간(P6) 버튼 없음 · 설정: 소리·언어 탭만(화면·보기 편하게·게임·보호자·정보 탭과 「기본값으로」, 되돌리기 5 s 토스트 = P4·P6) · 일시정지: 계속하기·설정·메인 메뉴만(다시 실행·처음 자리로·섬으로/월드맵·배움 노트·어른과 함께 상자 = P3·P4) · `first_run` 화면(P4)이 없어 `args.first_run`이어도 메인 메뉴 그대로 · 부팅 스플래시 최소 0.8 s·진행 막대 없음.
- **N-E12 AudioManager P1** — Master 버스 하나만 있어 `audio.master`만 적용(music·sfx·voice는 저장만). 음악·효과음 풀은 P2.
- **N-E13 아트 자리** — 로고 SVG·보코 리그가 없어 브랜드 이름 글자·단순 타일 섬(MultiMesh)·도는 상자로 대신(P2 아트).
- **N-E14 시작 오류 「다시 해 보기」 없음** — WF-14 §6 — 같은 프로세스에서 부팅을 다시 도는 계약(서비스 재조립·잠금 재획득)이 정본에 없다 → [끝내기]만. 제안: 정본에 재시도 정의 또는 버튼 삭제.
- **N-E15 디버그 빌드 개발 인수 2개(App)** — `--auto-quit=<초>`(그 시간 뒤 T16 — 다중 인스턴스 하네스 IT-SL-11·12), `--ui-tour --out=<절대 폴더>`(P1 화면 순회 스크린샷 → T16 — TEST_PLAN W2의 `--ui-tour --out` 문법을 따른 P1 최소판, `presentation/app/debug/ui_tour.gd`). 릴리스 빌드 = 무시 + WARN(§8.1과 같은 규칙). 흐름·저장은 공개 경로만(R-19).
- **N-E16 LG-T01 대상 중 아직 없는 것** — `RunReport.to_dict()`(실행 보고 — P3)·perf 표식 줄(`--perf-marks` — P2)은 만들어지지 않아 검사 대상에 없다. 생기면 같은 시험에 더한다(P1 변형이 아니라 "대상 없음").
- **N-E17 W1(창 모드 CI) 구현 범위** — TEST_PLAN §4.1 W1 행 그대로: `run_ci.sh --windowed` → C6 뒤 W1 = `run_tests.sh --windowed`(`--headless`·`--ignoreHeadlessMode` 빼고 `--windowed --resolution 1920x1080`, `-a res://tests/ui`, 제한 1,200 s) → `<run_dir>/gdunit_wnd/`. judge `W1` 한 검사가 V1·V2·V4~V8·V11을 gdunit_wnd에 같은 방식으로(V9 신선도는 `gdunit_wnd/**`도 본다) — **W1 단계가 기록된 실행에만** 검사를 만든다(기록 재생 SELF-01~14 결과 불변 확인). R3의 창 모드 ID는 원래대로 `gdunit_wnd` XML에서. 하지 않은 것: `*_wnd.gd` 이름 규칙(GdUnit `-i`가 건너뛴 suite를 skipped로 남기면 V8과 충돌할 수 있어 쓰지 않음 — 창 모드 suite는 `tests/ui/`에만), W2(화면 순회 기준 그림)·W3(성능 스모크).
- **N-E18 시험 파일 위치** — TEST_PLAN 표 파일 이름과 다른 것: ES-T12(표 = P3 suite `test_execution_safety.gd`) → `integration/scene/pending_q_e1/test_shell_pause.gd`(Q-E1 뒤 `integration/scene/`로) · IT-LO-01·03·04 → P1-C 파일이 아니라 새 파일 `test_localization_screens.gd`(STEP2 소유 = 새 파일만) · IT-LO-06·IT-SL-04 → `tests/ui/`(W1 루트) · IT-SL-11·12 → `test_instance_lock_e2e.gd`. R1~R3는 파일 위치를 보지 않는다.
- **N-E19 셸 보조 API(더하기만)** — UIManager: `back_unhandled` 신호(뒤로 규칙 끝 — SceneManager가 콘텐츠 `handle_back()`으로 넘김)·`get_theme()`·`get_top_screen()`·`has_screen()`·`get_toast_queue_size()`, 화면 계약 선택 메서드 `bind_ui(ui)`·`handle_back()`·`teardown()` · SceneManager `transition_time_scale` · Main `attach/detach`·노드 접근자·`get_pause_log()`·`is_lock_heartbeat_active()` · InputManager `trigger(action)`(키 입력과 같은 길 — 시험·런처)·`is_locked()` · 설정 화면 `select_tab()`·`press_locale()`.
- **N-E20 겹침 상태 → 화면** — GM-3·GM-7대로 UIManager가 `overlay_changed`를 보고 PAUSED → 일시정지 메뉴, SETTINGS → 설정 push. 그래서 메인 메뉴 「설정」도 WF-02의 `UIManager.push(settings)` 대신 **T15 `set_overlay(SETTINGS, true)`** 를 부른다(GameManager의 SETTINGS 상태가 화면과 늘 같게).
- **N-E21 메인 메뉴 「시험 장소」 버튼(디버그 빌드만)** — T13 시험 씬을 사람이 여는 입구(Phase 1 게이트 「기본 씬 전환」). `platform.is_debug_build()`일 때만 보인다(GameManager도 릴리스 프로필은 not_allowed). 스크린샷에도 보인다.
- **N-E22 새 카탈로그 키 1개** — `core.ui.notice.no_world`(ko "아직 들어갈 수 있는 섬이 없어요." / en "There's no island to visit yet.") — T4 `no_world` "메인 메뉴 유지 + 안내"의 안내 문장(P1은 모듈 0개라 「시작하기」가 늘 이것). ko·en 같은 커밋.
- **N-E23 project.godot** — 바꾼 줄 없음(메인 씬·Autoload는 P1-A가 이미 둠). PS-T 검사 그대로.
- **N-E24 알림 버튼 문구** — WF-14 §4 알림은 보호자용 해요체인데 버튼 [확인] 키가 카탈로그에 없어 `core.ui.ok`("알겠어" — 아이 말)를 썼다. 제안: 보호자 안내용 버튼 키(예: `core.ui.confirm` "확인") 추가 여부.
- **N-E25 IT-LO-08 실제 화면 보강(D44-4)** — 계획 ID IT-LO-08은 P1-C의 대체 배치 함수에 이미 달려 있고 한 ID = 한 함수(ID-4)라, 실제 화면 기하 검사는 **ID 없이** `test_p1_screens_pseudo_locale_geometry`(W1)로 더했다: 의사 로케일 xx로 P1 화면 13 상태 × 1920×1080·1280×720 — 화면 밖 넘침 0·버튼 겹침 0·버튼 ≥ 64. **이 검사가 실제 결함 1건을 찾았다**: 1280×720(Compact)에서 메인 메뉴 버튼 묶음이 화면 오른쪽 밖(x 991 + 544 > 1280) → WF-02 Compact(메뉴 폭 448·버튼 높이 80/64)와 왼쪽 글 줄바꿈으로 고침. 판정 기준은 UX-A03 전부가 아니다(글자 수 상한 UX-A07·줄 수·기준 그림은 P3·P4).
- **N-E26 P1 변형의 "SceneManager 자리"** — HUB·WORLD_MAP·PUZZLE 화면이 없어 IT-SL-01~03은 `flow_support.gd`가 `route_requested`를 받아 곧바로 `GameManager.on_route_finished(route)`(공개 API — §5.14.2 "SceneManager가 부른다")를 부른다. GameManager·StageManager·SaveManager의 흐름·저장 경로는 제품 코드 그대로.
- **N-E27 held 부팅의 로케일** — LK-5 "로케일은 get_preferred_locale()" — 설정을 읽지 않으므로 `localization.set_locale(resolve_initial_locale(""))`(= OS 언어 → ko·en 아니면 en)를 App이 직접 부른다(SettingsService.apply_all을 부르지 않음 — 설정 I/O 0).

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 작업 전) | run `20261129T061653Z-c7c2266-p78c` · **`CI_VERDICT RESULT: PASS failed_checks=0`** · 348 testcase |
| 스크래치 `build/scratch/P1-E/q.sh`(import·check·layers·i18n·test·wtest — 격리 HOME) | 단계마다 `CHECK errors=0`·`LAYER_CHECK RESULT: PASS violations=0`·`I18N_CHECK RESULT: PASS violations=0` · suite별 통과(위 반증 포함) |
| `tools/ci/g --path . --windowed --resolution 1280x720 -- --auto-quit=3`(격리 HOME, `to 60`) | exit 0 · 부팅 → 메인 메뉴 → T16, 콘솔 BokoLog ERROR 0 |
| `tests/integration/save/instance_harness.sh refuse …` / `kill … --stale-wait 16`(수동 시험) | `INSTANCE_HARNESS RESULT: PASS mode=refuse checks=12 failed=0`(15.8 s) / `PASS mode=kill checks=8 failed=0` |
| `python3 -I tools/ci/judge_ci.py --selftest`(W1 판정을 더한 뒤) | `CI_SELFTEST RESULT: PASS cases=16 mismatches=0` |
| `tools/ci/run_ci.sh`(커밋 `2b2ec7d`) | run `20261129T095538Z-2b2ec7d-5o50` · **`CI_VERDICT RESULT: PASS failed_checks=0`** · V6 `xml=363 static=363` · V11 orphans 0 · L1 `violations=0 files=228` · T1 `I18N_CHECK:PASS` |
| `tools/ci/run_ci.sh --phase 1 --windowed`(커밋 `2b2ec7d`) | run `20261129T095712Z-2b2ec7d-1j18` · **`CI_VERDICT RESULT: FAIL failed_checks=1`** — R1 `required=118 missing=1`(**ES-T12** — Q-E1) · W1 `testcases=3 all V rules pass` · R3 `not_executed=0 failed=0` · `required_tests.json`: found 117 · executed_passed 117 |
| 같은 커밋 + Q-E1 패치 임시 적용 + ES-T12 파일을 `tests/integration/scene/`로(커밋하지 않고 되돌림) `run_ci.sh --phase 1 --windowed` | run `20261129T095852Z-2b2ec7d-oyi9`(dirty) · **`CI_VERDICT RESULT: PASS failed_checks=0`** · V6 `xml=364 static=364` · W1 pass · R1 `missing=0` |
| `build/scratch/P1-E/evidence.sh`(실제 창 `--ui-tour`, 격리 HOME — 1920×1080·1280×720 + 두 번째 실행 거부 화면) | 1920·1280 각 exit 0 · `UI_TOUR SHOT` 5장씩(main_menu ko·en, settings en·ko, test_scene ko) · `UI_TOUR RESULT: FAIL … missing=pause_ko(… Q-E1)` · 두 실행 모두 콘솔 `[BoKo ERROR]` 0·`boko.log` ERROR 0 · already_running B = `UI_TOUR RESULT: PASS shots=1`(boot_error) |
| 같은 투어 + Q-E1 패치 임시 적용(되돌림) | `UI_TOUR RESULT: PASS shots=6 missing=none` → `build/evidence/P1/q_e1_preview/pause_ko.png` |

### 최종 실행 (커밋 `6c50660` — 이 뒤 커밋은 이 메모 한 파일뿐)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh` | run `20261129T100446Z-6c50660-vmut` · **`CI_VERDICT RESULT: PASS failed_checks=0`** · V6 `xml=363 static=363` · V11 `orphans=0` · L1 `violations=0 files=228` · T1 `I18N_CHECK:PASS` · `verdict.json` SHA-256 `1e2f4384b6db0683ee33e4821f43b17a353cdf0208caee9bab1b446397a04b53` |
| `tools/ci/run_ci.sh --phase 1 --windowed` | run `20261129T100611Z-6c50660-yier` · **`CI_VERDICT RESULT: FAIL failed_checks=1`** — R1 `required=118 missing=1` = **ES-T12**(Q-E1) · W1 `testcases=3 all V rules pass` · R3 `not_executed=0 failed=0` · `required_tests.json` found 117 · executed_passed 117 · failed [] · `verdict.json` SHA-256 `e5ec6ce221faad337130fb43af0d678bb7f2a5d8441755263f89dea4198bed4b` |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=16 mismatches=0` |

### 스크린샷 (`build/` — git 무시, 경로만)

- `build/evidence/P1/main_menu_ko.png` · `main_menu_en.png` · `settings_ko.png` · `settings_en.png` · `test_scene_ko.png` (1920×1080)
- `build/evidence/P1/1280x720/` 같은 5장 (1280×720 — Compact, UI 배율 1.5)
- `build/evidence/P1/already_running/boot_error.png` (두 번째 실행 — LK-5)
- `build/evidence/P1/q_e1_preview/pause_ko.png` (**Q-E1 패치를 임시로 댄 실행** — 커밋된 코드로는 시험 씬 일시정지가 거부된다)
- 실행 로그: `build/evidence/P1/run_1920.log`·`run_1280.log`(콘솔)·`boko_1920.log`·`boko_1280.log`(FileLogSink) — ERROR 0. WARN 1 = 투어가 시험 씬 일시정지를 시도해 거부된 줄(Q-E1)

## Queen 결정 요청

1. **Q-E1 (Phase 1 게이트를 막는 한 줄 — 다른 작업자 파일)**: ES-T12는 "시험 씬(T13)에서 일시정지(T14)"를 요구하는데, 전이표 T14의 현재 Flow = HUB·PUZZLE·RESULT이고 시험 씬은 Flow MAIN_MENU 유지(T13)라 `GameManager.set_overlay(PAUSED, true)`가 `bad_transition`이다(정본 안 모순: T13·T14 ↔ ES-T12). `core/application/game/game_manager.gd`는 P1-D 소유라 고치지 않았다. **제안 패치**(`tests/integration/scene/pending_q_e1/game_manager_q_e1.patch`, 1줄 — N-D16의 back_to_main_menu 예외와 같은 꼴): PAUSED는 `_in_test_scene()`이면 허용. P1-D 단위 테스트 22개(게임 suite)는 패치 상태에서도 통과(시험 씬이 아닌 메인 메뉴의 거부는 그대로). **적용 방법**: `git apply tests/integration/scene/pending_q_e1/game_manager_q_e1.patch` → `git mv tests/integration/scene/pending_q_e1/test_shell_pause.gd tests/integration/scene/` → `pending_q_e1/` 삭제 → 그러면 `run_ci.sh --phase 1 --windowed` = PASS(위 임시 실행 `20261129T095852Z-2b2ec7d-oyi9`). 정본 쪽은 T14 행 "현재 Flow"에 "시험 씬(T13)"을 더하는 정정.
2. **Q-E2 (D-045 변형 5건 승인)**: IT-SL-01·02·03·IT-LO-03·IT-LO-06 — 위 "P1 변형 실행 표". 특히 IT-SL-02는 핵심 동작(이어하기 → 그 허브)이 P4 전제라 "복원된 상태(언어·배율·마지막 장소)"까지만 확인한다 — 이 범위를 P1 통과로 볼지.
3. **Q-E3 (계약 보충 문서화 — P1-F/정본)**: N-E02(AppServices.dispose)·N-E03(CompositionRoot.build 인수·개발 인수 해석 위치)·N-E04(App.boot 선택 인수·shutdown)·N-E05(asset_keys 없음 = 대조 생략)·N-E09(S2 시작 조건·P1 Route)·N-E19(셸 보조 API)·N-E20(설정 = T15 경유).
4. **Q-E4 (디버그 개발 인수)**: `--auto-quit=`·`--ui-tour --out=`(N-E15)를 제품 코드(디버그 빌드 전용)에 둔 것 승인 + MODULE_SYSTEM §8.1 표·TEST_PLAN W2에 적기.
5. **Q-E5**: N-E07 — 글꼴 `allow_system_fallback=false`를 `.import`로 옮길지(P1-C 영역).
6. **Q-E6**: N-E25 — IT-LO-08 "완전 통과"(D44-4)를 실제 화면 기하 검사(ID 없음, W1)로 인정할지, 아니면 IT-LO-08 태그를 이 함수로 옮길지(P1-C 함수에서 떼야 함 — ID-4).
7. **Q-E7**: P1에는 진행 기록(stages·missions·worlds)을 만드는 공개 경로가 없어 `GameManager.has_save()`가 늘 false — 메인 메뉴 「이어하기」·T3는 P4까지 사람이 볼 수 없다. 받아들일지.
8. vault 적립 후보(BRIEF §7-10 — 하지 않음): Autoload 이름이 `--script` 단독 로드에서 식별자로 안 풀림(N-E04) · 의사 로케일 기하 검사가 Compact 넘침을 잡은 사례(N-E25) · GdUnit 창 모드에서 `get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)`로 창 닫기 경로 시험.
