# ADR-0025: 플랫폼(OS) 종속 코드 격리 — `PlatformPort` 한 곳

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-29
- **작성**: A2 아키텍트(수정 라운드 1, 수정자 F6 — Queen QD-4·R2-010)
- **근거 자료**: 원문 §16-15, `ARCHITECTURE.md` §2.3·§2.4(R-16)·§5.8·§11.1, ADR-0007(원자적 저장), 실측 G-8(macOS rename), `TECH_SPIKE_REPORT.md` §10(Linux·Windows 내보내기)·§11.1, BRIEF D-001·D-017·D-028·D-036

## 맥락

- 원문 §16-15 「플랫폼별 차이를 고려해 OS 종속 코드를 격리한다」, §1 목표 4·§3.1 「Windows, Linux, macOS」. PRD REQ-PLAT-010 수용 기준: "OS 분기 코드(`OS.get_name()` 등)가 지정 위치(ARCHITECTURE가 정함) 밖에서 0건".
- 세 OS의 차이가 실제로 드러나는 곳: ① 사용자 데이터 경로(`user://`의 실제 위치) ② 창 모드·전체 화면·VSync ③ HiDPI(macOS Retina는 화면 배율 2.0, Windows는 OS 배율 설정) ④ 파일 교체 의미(`rename`이 기존 파일을 덮는지 — macOS는 덮음(G-8), Windows 미확인) ⑤ 파일 이름 대소문자(Windows·macOS 기본은 구분 안 함, Linux는 구분) ⑥ 단축키 수정 키(macOS Cmd / 그 밖 Ctrl) ⑦ 내보내기 형식·기능 태그.
- 개발 환경은 macOS M4뿐이다(D-028). Windows·Linux 실행 검증은 Phase 8 기기 결정에 달려 있다 — 차이를 한 곳에 모아 두어야 나중에 실측 보정이 그 한 곳만 고친다.
- 이 결정은 v0.3까지 ARCHITECTURE §5.8·§11.1에만 있었고 ADR이 없었다(R2-010).

## 결정

1. **한 곳**: OS를 묻거나 OS마다 다르게 동작하는 코드는 `core/infrastructure/platform/**`(`GodotPlatformAdapter` + `os/` 아래 OS별 분기 파일)에만 둔다. 그 밖의 모든 코드는 `PlatformPort`(application 포트, ARCHITECTURE §5.8)만 본다.
2. **포트 표면**(v0.4 + v0.5): `get_os_family()`, `get_preferred_locale()`, `is_debug_build()`, `has_build_feature(tag)`, `get_user_args()`, `apply_display(window_mode, vsync, max_fps)`, `get_user_data_dir_display()`, `get_screen_scale()`, `get_memory_usage_bytes()`, `request_quit(exit_code)`, **(v0.5) `acquire_instance_lock(root) -> InstanceLockResult`·`refresh_instance_lock() -> bool`·`release_instance_lock()`**(단일 인스턴스 잠금 — 아래 개정 줄). **URL 열기·파일 관리자 열기 메서드는 두지 않는다**(D-023, REQ-SAFE-906).
3. **자동 검사(R-16)**: **`OS.*`·`DisplayServer.*` 멤버 접근 전부**와 `ProjectSettings.globalize_path`가 `core/infrastructure/platform/**` 밖에 있으면 계층 검사 위반(2026-11-29 개정 — 열거가 아니라 접두 규칙. 예: `OS.get_name`·`OS.has_feature`·`OS.get_version`·`OS.get_data_dir`·`OS.get_processor_name`·`DisplayServer.screen_get_size`·`DisplayServer.get_name` 모두 위반). 예외(허용 목록)는 presentation의 `OS.is_debug_build()`(§4.3 디버그 대체), `core/infrastructure/logging/**`의 `OS.add_logger`·`OS.remove_logger`, `tools/**` 진입 스크립트의 `OS.get_cmdline_user_args`, `tests/**`뿐(정본 ARCHITECTURE §2.3).
4. **경로**: 코드·데이터·로그는 가상 경로(`res://`·`user://`)만 쓴다. OS 절대 경로는 어댑터 안에서만 만들고(보호자 안내 글자 `get_user_data_dir_display()`), 로그·보고서·결과 객체에는 쓰지 않는다(개인정보·사용자 이름 — D-011). 저장 위치는 `application/config/use_custom_user_dir=true`, `custom_user_dir_name="BoKo"` → Windows `%APPDATA%\BoKo`, macOS `~/Library/Application Support/BoKo`, Linux `~/.local/share/BoKo`(Godot 문서 기준 — Phase 1 macOS, Phase 8 Windows·Linux 실측).
5. **파일 교체 차이**: 원자적 저장은 "기존 파일 위로 rename"에 기대지 않는 절차(ADR-0007 결정 2)로 OS 차이를 없애고, 그 절차는 `FileSaveStorage`(`core/infrastructure/save/`) 한 곳에 있다. OS별 실측 테스트 SD-T24(Windows·Linux = Phase 8 기기, 없으면 판정 불가 — ADR-0023).
6. **대소문자**: 모든 파일·폴더 이름은 소문자 ASCII snake_case(DATA_MODEL ID 규칙). 모듈 검증기가 같은 폴더 안 "대소문자만 다른 이름"을 오류로 잡는다(MODULE_SYSTEM `FILE_*`).
7. **창·DPI**: 창 모드·VSync·최대 FPS는 `apply_display()`만. UI 배율 계산(D-036 — UIManager)의 입력은 Godot가 주는 **창 물리 픽셀**(`display/window/dpi/allow_hidpi=true`)이다. HiDPI 화면에서는 같은 물리 픽셀이 실제 크기(mm)로는 더 작으므로 어댑터가 `get_screen_scale()`을 준다 — 그 값을 배율 공식에 넣을지는 Phase 1 macOS Retina 실측 뒤 UI_UX_SPEC이 정한다(ARCHITECTURE U-AR-16). OS별 렌더러 덮어쓰기 금지(세 OS 모두 Compatibility — D-001, PS-T02).
8. **키 수정자**: Cmd/Ctrl 차이는 InputMap 이벤트의 `command_or_control_autoremap`으로 흡수하고 OS 분기를 쓰지 않는다(ADR-0026).
9. **빌드 차이**: 내보내기 프리셋(릴리스 3종 + 벤치 3종, ARCHITECTURE §10.2)과 기능 태그(`bench`)로 구분하고, 코드는 `has_build_feature()`로만 묻는다. 줄 끝은 `.gitattributes`로 LF 고정.

## 근거

- 차이를 한 폴더에 모으면 Phase 8 실측 보정(경로·rename·DPI)이 그 폴더만 바꾼다 — 게임 코드·테스트는 그대로(원문 §16-15의 목적).
- 포트 뒤에 두면 `FakePlatform`으로 OS·로케일·배율을 고정해 headless 테스트할 수 있다(ARCHITECTURE §4.5).
- 식별자 목록 검사(R-16)는 REQ-PLAT-010의 "지정 위치 밖 0건"을 사람 리뷰가 아니라 CI가 판정하게 한다.
- URL·파일 관리자 열기를 포트에 두지 않으면 D-023을 구조로 지킨다(실수로 부를 메서드가 없다).

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 필요한 곳에서 `OS.get_name()`으로 그때그때 분기 | 차이가 코드 전체에 흩어져 Phase 8 보정이 어디를 고쳐야 할지 모르게 된다. REQ-PLAT-010 판정 불가 |
| OS별 GDExtension·네이티브 플러그인 | D-001(GDScript 고정)·D-033(네이티브 코드 금지 정신)·이식성 목표에 어긋난다. 현재 차이는 Godot API로 충분 |
| `ProjectSettings` 플랫폼별 덮어쓰기(`.windows` 접미 설정)를 넓게 사용 | 설정 파일에 숨은 분기가 생기고 검사하기 어렵다. 렌더러 덮어쓰기는 PS-T02가 금지, 그 밖에 필요하면 이 ADR 개정으로만 |
| HiDPI 배율을 지금 공식에 곱하기 | 근거 실측이 없다(U-AR-16). D-036 공식은 Queen 결정이라 실측 뒤 UI_UX_SPEC이 정한다 |

## 결과

- 장점: OS 차이 = 폴더 하나 + 포트 하나, 자동 검사, 테스트 가능, 외부 열기 원천 차단.
- 단점·비용: 작은 OS 질의도 포트를 거쳐야 한다(포트 메서드 추가 = 이 ADR·ARCHITECTURE §5.8 개정). Windows·Linux 동작은 Phase 8 전까지 추정(D-028).
- 후속 작업: Phase 1 — `GodotPlatformAdapter`·`FakePlatform`, R-16 검사 + 견본(TEST_PLAN LC-T 추가 필요 — F4/B5에 요청), PS-T09(`use_custom_user_dir`), macOS 저장 경로·Retina 배율 실측(U-AR-16). Phase 8 — Windows·Linux 경로·rename(SD-T24)·창 모드 실측, 보정은 이 폴더 안에서만.

## 관련 REQ·문서

- REQ-PLAT-001·002·003·010·011·012, REQ-SAFE-901·906, REQ-SAVE-902, REQ-UI-905
- ARCHITECTURE §2.3·§2.4·§5.8·§11.1, ADR-0001(렌더러), ADR-0007(저장 절차), ADR-0023(판정 불가), ADR-0026(입력), TEST_PLAN PS-T02·T09·SD-T24

## 개정 이력

- 개정(2026-11-29, 수정 라운드 2 — 결정 유지·보충, Queen QD-13·QD-15·ARCH_REVIEW AR3-002·AR3-005): ① **단일 인스턴스 잠금**을 포트에 추가(결정 2) — 아이가 아이콘을 두 번 누르면 두 인스턴스가 저장을 서로 덮어쓴다(AR3-005). 잠금 = `user://boko.lock/` **디렉터리**(`DirAccess.make_dir_absolute()`가 이미 있으면 `ERR_ALREADY_EXISTS` — G1 실측 G-12, macOS. `FileAccess`에는 배타 생성이 없다) + `owner.json`(`boko.instance_lock`: token·pid·시작·갱신 시각). **오래된 잠금은 하트비트로만 판정**(5 s 갱신, 15 s 지나면 오래됨 — 비정상 종료 직후 재실행이 오래 막히지 않게) — Godot 4.7.2 `OS.is_process_running()`은 자식 프로세스만 확인해 자기 PID도 false를 준다(G-11 실측). 두 번째 실행은 저장·설정 I/O 0으로 "보코가 이미 켜져 있어!"를 보이고 종료(LK-5). OS별 코드(`OS.get_process_id` 등)는 이 폴더의 `instance_lock.gd`에만. Windows·Linux의 디렉터리 배타 생성은 Phase 1·8 실측(D-028). 2층(SaveManager 지문 대조)은 ADR-0007 개정 ② **R-16을 접두 규칙 + 허용 목록으로**(결정 3, QD-15 ③): `OS.*`·`DisplayServer.*` 전체가 platform 밖에서 위반 — v0.4의 식별자 열거는 `OS.get_version`·`OS.get_data_dir`·`DisplayServer.screen_get_size` 등을 놓쳤다. 예외는 presentation `OS.is_debug_build`, `core/infrastructure/logging/**` `OS.add_logger`·`OS.remove_logger`, tools 진입 스크립트 `OS.get_cmdline_user_args`, tests. 정본 ARCHITECTURE v0.5 §2.3·§2.4·§5.8.
- 개정(2026-11-29, 수정 라운드 2-보충 — 결정 유지·보충, ARCH_REVIEW §6 AR3-104): 단일 인스턴스 잠금은 스크립트가 돈 뒤에야 걸리므로 그 전에 엔진이 하는 `user://` 쓰기는 막지 못한다. G3 실측(ARCHITECTURE G-16, macOS, headless): Godot 파일 로그를 켜 두면 두 번째 인스턴스가 시작하며 첫 인스턴스의 열린 `logs/godot.log`를 `godot<시각>.log`로 돌리고 새 `godot.log`를 만들었고, 두 인스턴스의 줄이 섞였다(Windows는 열린 파일 이름 변경이 실패·잠금일 수 있다 — Phase 8). `debug/file_logging/enable_file_logging=false`만으로는 데스크톱에서 계속 쓴다(기능 덮어쓰기 `enable_file_logging.pc`의 기본값 `true`가 이긴다). 결정: 프로젝트 설정에서 **엔진 파일 로그를 끈다** — `enable_file_logging`·`enable_file_logging.pc` 둘 다 `false`(ARCHITECTURE §12.1 고정 설정, PS-T15). 진단은 잠금 뒤에 여는 BoKo `FileLogSink`(`user://logs/boko.log`)와 오류 포착 로거(`core/infrastructure/logging/`의 `OS.add_logger`)로 모은다. LK-5 "두 번째 인스턴스 쓰기 0"의 범위 = BoKo 파일(`saves/`·`settings.json`·`logs/`·`boko.lock/`) — IT-SL-11 기대값도 이 범위로 고쳤다. 창 모드의 다른 엔진 `user://` 쓰기(셰이더·파이프라인 캐시)는 Phase 1 실측(ARCHITECTURE U-AR-22).
- 개정(2026-11-29, 좁은 재검증 V1 대응 중 발견 — 결정 유지·허용 목록 보충, 수정자 G4 · ARCH_REVIEW §7 AR3-205 관련): 결정 3 R-16 허용 목록의 `tools/**` 진입 스크립트에 `OS.add_logger`·`OS.remove_logger`를 더한다. C2 `tools/ci/check_scripts.gd`(ADR-0002 V3)는 자립 스크립트라 BoKo 포착기(`EngineErrorCapture`, `core/infrastructure/logging/`)를 쓸 수 없고 자기 안의 네이티브 `Logger` 하위 클래스로 로드 오류를 세는데, 허용 목록이 `core/infrastructure/logging/**`만 두어 도구 자체가 R-16 위반이 되는 모순이었다. 정본 ARCHITECTURE v0.7 §2.3·§2.4.
- 개정(2026-12-13, Phase 6 단계 0 — 결정 유지·포트 하나 추가, P6-S · Queen D-111 · PHASE6_PLAN 단계 0 목록 8): **읽어 주기 포트 `SpeechPort`**(ARCHITECTURE §5.8.1 — `list_voices(locale)` · `speak(text, locale, volume)` · `stop()` · `is_speaking()`)를 더한다. OS 음성 API `DisplayServer.tts_*`는 결정 3(R-16)의 `DisplayServer.*` 접두 규칙에 걸리므로 어댑터는 이 폴더(`core/infrastructure/platform/godot_speech_adapter.gd` — P6-AX)에만 둔다. `PlatformPort`에 섞지 않고 포트를 따로 둔 까닭: 음성이 없는 기기·헤드리스 시험에서 `AppServices.speech = null`(읽어 주기 불가 → 단추 숨김)로 끄고, 시험 대역(`tests/support/fake_speech_port.gd`)을 플랫폼 대역과 따로 쓰기 위해서다. 네트워크 음성은 쓰지 않는다(OS 안 음성만 — REQ-UI-809 "네트워크 사용 0"). 엔진 조건: 프로젝트 설정 `audio/general/text_to_speech = true`(아직 없음 — P6-AX·I0). Windows·Linux 실제 음성은 사람 확인 대기(D-028 · 계획 Q-PA-12).
