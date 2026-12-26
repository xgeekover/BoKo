# BoKo ARCHITECTURE — 기술 아키텍처 (v0.9.24, Phase 8 — Core 0.3.5 새 공개 이름 · 결과 소리 · 성공 말풍선 · 블록 아이콘 확인; v0.9.22 Phase 7 단계 6 — 정본 맞춤: 셰이더 살려 두기 · 미리 그리기 계약 · 메뉴 화면 미리 읽기 · 저장소 경로 길이)

| 항목 | 내용 |
|---|---|
| 목적 | BoKo의 계층·컴포넌트·포트(인터페이스)·런타임 흐름·씬 구조·디렉터리를 확정해, 병렬 작업자(B1 코딩 엔진, B2 모듈 시스템, B3 게임 디자인, B4 UI/UX, B5 품질)와 Phase 1 이후 구현의 **계약**으로 삼는다 |
| 범위 | 구조와 계약(시그니처·다이어그램·규칙). 구현 코드는 Phase 1부터. 데이터 형식은 `DATA_MODEL.md`(정본), 블록 의미·VM 내부·실행 상태 기계는 `CODING_ENGINE.md`, 모듈 검증 절차는 `MODULE_SYSTEM.md`, 화면 배치는 `UI_UX_SPEC.md`·ADR-0020, 테스트·CI 판정은 ADR-0002·ADR-0021·`TEST_PLAN.md`, 성능 측정은 `PERFORMANCE_PLAN.md` |
| 작성 | A2 아키텍트 · 2026-11-28 · 상태 **Proposed** · v0.3 Stage B 제안 통합 I1(`docs/_shared/INTEGRATION_LOG_DM_AR.md`) · v0.4 수정 라운드 1(F6, 2026-11-29 — `docs/_shared/review/FIX_ROUND_1.md`) · **v0.5 수정 라운드 2**(G1, 2026-11-29 — 독립 아키텍처 검토 `docs/_shared/review/ARCH_REVIEW.md` 대응, Queen `FIX_ROUND_2.md` QD-11~15) · **v0.6 수정 라운드 2-보충**(G3, 2026-11-29 — R3 재검증 `ARCH_REVIEW.md` §6 AR3-101~104) · **v0.7 좁은 재검증 대응**(G4, 2026-11-29 — `ARCH_REVIEW.md` §7 V1 AR3-201~205) · v0.8 Phase 1 구현 중 정정(Queen) · **v0.9 Phase 1 정본 동기화**(P1-F(Queen 배정), 2026-11-29 — 병합된 코드와 계약 대조, 기록 `docs/phase-reports/PHASE1_DOCSYNC.md`) · v0.9.9 Phase 3 단계 6 정본 맞춤(P3-L, 2026-12-08 — Queen D-065, §17) · v0.9.10 Phase 3 단계 6b 정본 마무리(P3-K(Queen 배정), 2026-12-08 — Queen D-066: R-14 ② 규칙 켬 · 디버거 선택 인수) · v0.9.1·v0.9.2 Queen(D-046 `get_root`·Q-E1 T14) · **v0.9.3 Phase 1 수정 라운드 정본 반영**(P1-H(Queen 배정), 2026-11-29 — FX-1·2·3 병합 코드 대조, D-048 C-1~C-6, 기록 `docs/phase-reports/PHASE1_DOCSYNC.md` §4) · **v0.9.4 Phase 2 정본 동기화**(P2-H(Queen 배정), 2026-12-05 — 병합된 P2 코드(`56f8472`)와 계약 대조, 기록 `docs/phase-reports/PHASE2_DOCSYNC.md`) · **v0.9.5 Phase 3 착수 계약**(P3-S(Queen 배정), 2026-12-07 — Queen D-056 `docs/phase-reports/PHASE3_PLAN.md` 부록 C 반영: 즉시 실행·T7 시험 씬·AttemptFacts·HeadlessRunner 생성자·BoardFrame/BoardView) · **v0.9.11 Phase 4 착수 계약**(P4-S(Queen 배정), 2026-12-08 — Queen D-074 `docs/phase-reports/PHASE4_PLAN.md` 부록 C·"단계 0 — 계약 목록": §5.14.10 P4 서비스 공개 API · §6.5 `RewardInput` · §5.12 표현 경계 · §13 P4~P6 행) · **v0.9.12 Phase 4 척추**(P4-S, 2026-12-08 — Queen D-075: ProgressionService `reward_input`·생성자 `rewards` · AppServices `presets`·`script_rules` · U-AR-27 해소) · **v0.9.13 Phase 4 단계 6 정본 동기화**(P4-FD(Queen 배정), 2026-12-09 — Queen D-076~D-086: P4 단계 2~4가 더한 공개 보조 이름 기록 · 단계 6 결정 RA-01·02·03·06·08·CR-I1-1 반영, 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`) · **v0.9.14 Phase 4 단계 6 마지막 정본 문구**(P4-FD(Queen 배정), 2026-12-09 — Queen D-088 CR-FS1: 원본 트리 나열 · 입구 관문 `check_hub_entry_before_load` · `ModuleRemapRules`·로더·HookHost 보조 · S-4 `member_init`) · **v0.9.15 Phase 5 착수 계약**(P5-S(Queen 배정), 2026-12-11 — Queen D-094·D-095 단계 0: GameManager 월드 완료 흐름 GM-8·T6c(+ T8·T10·T11 보충) · 7.2절 P5 화면 보조 이름(힌트 2·3단계·함께 풀기·안개·끝 화면) · 13절 P5 행 = Core 0.2.0 → 동결 → 데이터만, Core 경계 = G-1 정의, OD-33 승인, 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`) · **v0.9.16 Phase 5 단계 1.5 통합 수정 · Core 0.2.0**(P5-I0, 2026-12-12 — Queen D-098: GM-8 "허브가 탐험 HUD를 거쳐" · `get_pending_world_complete` 용도 · 7.2절 P5 보조 이름 기록(E1·E2·P·I0) · `fog_reveal` 소비, 반영표 `docs/phase-reports/PHASE5_NOTES_I0.md`) · **v0.9.17 Phase 6 착수 계약**(P6-S(Queen 배정), 2026-12-13 — Queen D-111·D-112: §5.8.1 SpeechPort(ADR-0025 개정) · §5.14.10 ProgressionService P6 API·PS-5~PS-8 · §5.15 AudioManager 음악·보드 사건 소리 · UIManager 새 화면 4 · §13 P6 행, 반영표 `docs/phase-reports/PHASE6_NOTES_S.md`) · **v0.9.18 Phase 6 단계 1.5 정본 동기화**(P6-ID(Queen 배정), 2026-12-13 — Queen D-114·D-115: §5.11 `replay`(다시 보여 주기 — U-UX-16) · §5.14.10 `save_write_failed`·공개 보조 3·기본 꾸미기 입기 = 칸 null·플레이 시간 시계 · §5.15 UIManager 효과음 요청·화면 찾기·모달 Backspace · AudioManager 출력 없음 · §9.1 CharacterRig `set_reduce_motion`·`reset_idle_timer`, 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`) · **v0.9.19 Phase 6 단계 6 정본 동기화 2**(P6-ID2(Queen 배정), 2026-12-14 — Queen D-116 · D-119: I0 정본 요청 CR-I0-1~4 — 진행 공개 질의 · 플레이 시간 시계 · 셸 끝내기 소리 · 전이표 HUB 다시 보기 · UIManager 초점 돌려주기 · 업적 토스트, 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`) · **v0.9.20 Phase 6 단계 6 통합 정본 줄**(P6-I1(Queen 배정), 2026-12-18 — Queen D-120: §5.8.1 SP-6 읽어 줄 글 다듬기 · §5.14.10 PS-5 실행 시작 업적 = 알리기 전 저장 · `MissionOffer` 화면 채움 = 기술 부채 · §5.15 UIManager 화면 계약 `has_blocking_overlay` · `is_overlay_open` · 슬라이더 링 위젯) · **v0.9.21 Phase 7 단계 6 정본 맞춤**(P7-T2(Queen 배정), 2026-12-21 — Queen D-155: §5.14.3 SceneManager 보조 `keep_shaders_from` · `get_shader_keeper` · 그룹 · 화면 계약 `make_warmup()`(새 · 부모 없는 노드 — 소유 넘김 · 위반이면 경고 + 건너뜀 · 한 틀 그려진 뒤 데워짐) · ShaderKeeper(상한 512 · 앱 수명) · §7.4 SC-9 · SC-10 · §10.2 모듈 `readme.md` · 저장소 경로 길이 ≤ 230자(경고 PL1), 메모 `docs/phase-reports/PHASE7_NOTES_T2.md`) · **v0.9.22 P7-F 구현 반영**(P7-T2, 2026-12-21 — Queen D-159 · P7-F CR-F-4 · Q-F-1: §5.14.3 SceneManager ④ 메뉴 화면 미리 읽기 `WARM_SCREENS` · `get_warmed_screens()` · 배움 노트 탭 고를 때 짓기 · 미리 그리기 "그려진 뒤에만"의 headless 예외 · 시험 손잡이 `frames_drawn_source` · 위반 원인 다섯 · 진단 칸 · SC-10 ④) |
| 관련 문서 | `docs/_shared/BRIEF.md`(D-001~D-038), `docs/_shared/ORIGINAL_SPEC.md`, `docs/architecture/DATA_MODEL.md`, `docs/architecture/TECH_SPIKE_REPORT.md`(A1), `docs/coding-system/CODING_ENGINE.md`, `docs/module-system/MODULE_SYSTEM.md`, `docs/game-design/UI_UX_SPEC.md`, `docs/quality/TEST_PLAN.md`·`PERFORMANCE_PLAN.md`, ADR-0003~ADR-0011, ADR-0020(퍼즐 화면), **ADR-0024(씬·리소스 수명)·ADR-0025(플랫폼 격리)·ADR-0026(입력 체계)·ADR-0027(배포 패키지)·ADR-0028(오류 처리·로깅)** |
| 관련 요구(원문 절) | §1(목표 3·4·5·6), §3.1, §3.2(설계 원칙 8개), §4(전체 아키텍처 A~D), §5.1, §5.3, §7(Plug & Play·보안), §10(저사양), §11, §12(디렉터리), §13(Phase), §14(테스트), §16-15(OS 종속 격리) |
| 관련 REQ ID (PRD §0.2) | **담당 Must REQ 전부와 다루는 절 = 부록 A REQ 추적표**. 요약: REQ-ARCH-001~028·901·903 (주 담당), REQ-EXEC-007·010·022·901, REQ-MOD-012·043~046, REQ-MODE-901~904, REQ-CHAR-010·012, REQ-PLAT-010·011, REQ-PERF-005~008, REQ-SAVE-902, REQ-L10N-003·004 — 컴포넌트별 대응은 §3 표의 REQ 열 |
| 반영한 BRIEF 개정 | D-008 개정(Optional Scripts 조건부 실행 → §5.12 Script Hook·파사드), D-023(인앱 결제·외부 링크 없음 → §11.1), D-026(실패 압박 완화 → §6.5·§14), D-027(`repeat_forever` → §5.11·§6.3), 용어 Reset/Restart·Challenge Stage·Script Hook, BRIEF §8 스파이크 함정(GdUnit4 6.2.3, `--import` 먼저, `list_directory`, `is_abstract`, MultiMesh) / v0.3: D-029(유일한 Autoload `App`, §4), D-030(씬 = 데이터, §5.12·§11.2), D-031(전역 `tick`·구름 발판 → §5.2 `state_key()`·§13), D-032(경고/종료, §5.11), D-033(모듈 셰이더·폰트 금지 → §11.2), D-034(어휘 검사 단계·번역 메인 도메인 → §5.7·§6.1), D-035(문구 톤 → §8·§14), D-036(UI 배율 자동 → §3.1), D-037(퍼즐 3D = SubViewport → §6.2·§7), BRIEF §8 B2(`load()` = 코드 실행 → §5.12.4·§11.2)·B4(SubViewportContainer 함정 → §7.2)·B5(GdUnit4 `-c` → §2.4) / **v0.5**: D-030 개정(실행 가능한 데이터 금지 → §11.2·§5.5·§7.4 S5), BRIEF §8 R3 실측(스크립트 없는 씬의 코드 실행·상대 경로/`uid://` 우회 → §2.4), Queen QD-11(일시정지 소유 → §5.14.2 T14·GM-7·§7.1)·QD-12(결과 확정 먼저 → §5.11·§5.14.5·§6.5)·QD-13(단일 인스턴스·지문 대조 → §5.4·§5.8·§5.14.7)·QD-14(→ §11.2)·QD-15(계층 검사 → §2.3·§2.4) / **v0.6**: R3 재검증 AR3-101(`ext_resource` uid 우선 → §2.4 알고리즘 2·4, §5.5·§5.13 재귀)·AR3-103(빈 지문 → §5.4·§5.14.7 SM-10)·AR3-104(엔진 파일 로그 → §8·§12.1·LK-5) / **v0.7**: BRIEF §8 V1 실측(Godot 4.7 네이티브 `Logger` → BoKo 로거 `BokoLog`) — AR3-201(§2.4 알고리즘 4 엔진 출력·`target-unknown`)·AR3-202(§5.4 `FP_UNREADABLE`·§5.14.7 SM-7 지문 기억 시점·SM-10)·AR3-203(§2.4 알고리즘 2 Core 자산 복사)·AR3-205(§5.10 `BokoLog`·`EngineErrorCapture`, §2.4 R-10 `hides-native`, G-17) |

### 이 문서의 근거가 된 실측 (Godot 4.7.2.stable, 스크래치 `<scratchpad>/A2/p/`)

| # | 확인 | 결과 |
|---|---|---|
| G-1 | `@abstract class_name WorldPort extends RefCounted` + `@abstract func sense(...) -> bool` | 동작. `GDScript.is_abstract()` = true. 전역 클래스 캐시(`.godot/global_script_class_cache.cfg`)에 `"is_abstract": true`, `"base"` 기록 |
| G-2 | 추상 메서드를 구현하지 않은 하위 클래스 | **파싱 오류**: `Class "BadWorld" must implement "WorldPort.sense()" … or be marked as "@abstract"` → 포트 계약 누락을 컴파일 시점에 잡는다 |
| G-3 | 추상 함수의 기본 인자(`args: Dictionary = {}`), 추상 클래스에 선언한 `signal`을 하위 클래스가 `emit` | 둘 다 동작. `present()` 호출 안에서 동기적으로 완료 시그널을 보내도 연결된 콜백이 즉시 실행됨 |
| G-4 | 타입 지정 `Dictionary[StringName, int]`, `Array[WorldPort]` | 동작 |
| G-5 | `class_name` 사용 스크립트를 `--script`로 실행 | 프로젝트를 한 번 `--import` 하기 전에는 **`Could not find type`** 오류 → 검사 도구는 `class_name`에 기대지 않는 자립 스크립트로 쓴다(§2.4) |
| G-6 | `extends SceneTree` 스크립트의 `quit(3)` | 종료 코드 3 |
| G-7 | `_initialize()` 안에서 **실행 중 오류**가 나면 | 그 함수만 멈추고 `quit()`에 닿지 못해 **프로세스가 끝나지 않는다**(멈춤) → 모든 headless 도구·테스트는 바깥에서 **시간 제한 + 결과 표식(sentinel) 줄**로 판정(§2.4, ADR-0002와 정합) |
| G-8 | `DirAccess.rename_absolute(tmp, 기존파일)` (macOS) | 성공(err=0), 기존 파일 교체. Windows 동작은 미확인 → 저장 절차는 "기존 파일 위로 rename"에 기대지 않게 설계(ADR-0007) |
| G-9 | 런타임 `Translation` 생성·등록 | `TranslationServer.translate()`가 등록 문장을 돌려줌 |
| G-10 | `JSON.parse_string` 숫자 | 모두 `float` (DATA_MODEL §0 F-1) |
| G-11 (v0.5, G1 — 스크래치 `<scratchpad>/G1/p/`) | `OS.is_process_running(pid)` — 자기 PID와 없는 PID | **둘 다 false** + `ERROR: The process … does not exist or is not a child of the calling process`(unix 드라이버) → 자식 프로세스만 확인된다. **다른 인스턴스 생존 확인에 쓸 수 없다** → 단일 인스턴스 잠금은 PID가 아니라 **갱신 시각(하트비트)** 으로 오래됨을 판정(§5.8, QD-13) |
| G-12 (v0.5) | `DirAccess.make_dir_absolute("user://boko.lock")` 두 번 | 첫 번째 `0`(OK), 두 번째 **`32`(`ERR_ALREADY_EXISTS`)** — 디렉터리 만들기가 "없을 때만 만들기"(배타 생성)로 동작(macOS). `make_dir_recursive_absolute`는 이미 있어도 `0`이라 쓰면 안 된다. `FileAccess`에는 배타 생성 모드가 없다 → 잠금 = 디렉터리. Windows·Linux 동작은 미실측(D-028, Phase 1·8) |
| G-13 (v0.5) | `FileAccess.flush()` | 호출 가능·`get_error() == OK`. 디스크까지 내리는지(fsync)는 이 실측으로 알 수 없다 → Phase 1 확인 항목(U-AR-21, AR3-012) |
| G-14 (v0.6, G3 — 스크래치 `<scratchpad>/G3/p1/`, R3-E4·E5 재확인) | `.tscn`의 `[ext_resource … uid="<A의 uid>" path="<B>"]`(uid·path가 다른 파일), `ResourceLoader.get_dependencies()`, `ResourceUID` | 붙는 스크립트·인스턴스 = **uid의 파일 A**(path 무시). `get_dependencies()` = `"<uid>::<type>::<path>"`(path = 적힌 글자), uid가 없으면 `"<path>"` 하나. `ResourceUID.text_to_id()`·`has_id()`·`get_id_path()`·`uid_to_path()`로 **로드 없이** 풀린다. 등록 안 된 uid는 경고 `invalid UID … using text path instead` 뒤 path. 같은 id가 다른 글자로 적힌다(정규형 따로) → 정수 id로 비교 → §2.4 알고리즘 4(uid를 먼저 푼 대상으로 판정, uid ≠ path = 위반 — AR3-101), MODULE_SYSTEM §3.6.2 ①(E-14) |
| G-15 (v0.6) | 모듈 폴더 `cp -R` + 씬의 경로만 바꿈 → `--import` | `UID duplicate detected` **경고만**, 파일은 그대로. 겹친 uid는 한쪽(이번엔 복사본)으로 가고 **다른 쪽 파일의 참조도 그리로 간다**(원본 모듈 씬이 복사본 씬을 인스턴스). 복사본의 uid 표기(`*.uid`·`.import`의 `uid=`·씬 `uid="…"`)를 지우고 다시 가져오면 해소 → 같은 uid를 가진 두 파일 = 위반(§2.4 알고리즘 2 `uid-duplicate`), 새 월드 절차에 uid 끊기 단계(MODULE_SYSTEM §10.1 1-b) |
| G-16 (v0.6) | Godot 파일 로그를 두 인스턴스로(같은 `user://`): 기본 설정 / `debug/file_logging/enable_file_logging=false`만 / `.pc=false`까지 | 기본 설정이면 데스크톱은 `--headless --script`에서도 `user://logs/godot.log`를 쓴다. 두 번째 인스턴스가 시작하며 **첫 인스턴스가 쓰던 `godot.log`를 `godot<시각>.log`로 돌리고** 새 `godot.log`를 만들었고, 그 파일에 두 인스턴스의 줄이 섞이고 NUL 구멍이 생겼다(`file` 판정 data). `enable_file_logging=false`**만** 두면 여전히 쓴다(데스크톱 기능 덮어쓰기 `enable_file_logging.pc`의 기본값 `true`가 이긴다). **둘 다 `false`**면 `logs/`가 생기지 않고 두 인스턴스 모두 `user://`에 파일 0(빈 앱 데이터 폴더만 생김) → §8·§12.1 엔진 파일 로그 끔(AR3-104). 창 모드의 다른 엔진 쓰기(셰이더·파이프라인 캐시)는 headless라 보지 못했다 → U-AR-22 |
| G-17 (v0.7, G4 — 스크래치 `<scratchpad>/G4/lg/`, V1-E6 재확인) | `class_name Logger extends RefCounted` / `class_name BokoLog extends RefCounted` + `class_name EngineErrorCapture extends Logger`(`_log_error` 재정의)를 `--import` 뒤 로드, `OS.add_logger(capture)` → `push_error`·`push_warning` 각 1회 | `Logger`: `ClassDB.class_exists("Logger") == true`, 스크립트는 **`Parse Error: Class "Logger" hides a native class.`** → `can_instantiate() == false`. `BokoLog`·`EngineErrorCapture`: `class_exists == false`(겹치는 네이티브 없음), 둘 다 전역 클래스 캐시에 등록·`can_instantiate() == true`, 포착기 누계 = **1**(ERROR만, WARNING 제외), `Callable`로 넘긴 누계를 BokoLog가 읽음 → §5.10 이름·§2.4 R-10 `hides-native`(AR3-205) |

A1 스파이크(`TECH_SPIKE_REPORT.md`, ADR-0002)에서 가져와 이 문서에 적용한 사실: 테스트 = **GdUnit4 6.2.3** + 엔진 밖 판정(V1~V7) · CI는 매번 `--import` 먼저 · 내보낸 빌드 나열은 `ResourceLoader.list_directory()` · `load(path).new()`는 추상 클래스도 만든다 → 동적 생성 전 `is_abstract()` · Compatibility 렌더러는 자동 배칭이 없다 → 반복 메시는 MultiMesh(draw call 1,176→32) · `.json`은 PCK에 기본 포함 · 4.7은 스크립트마다 `.uid` 생성(커밋 대상) · `static var` 상태 금지(테스트 간 누수).

---

## 1. 아키텍처 개요와 원칙

### 1.1 한 장 요약

```text
                ┌──────────────────────────── presentation/ ────────────────────────────┐
                │ Main 셸 · SceneManager · UIManager · 화면 10종 · BlockEditor            │
                │ 탐험(PlayerController·CameraController·NPC) · 퍼즐(BoardPresenter)      │
                │ CharacterRig · InputManager · AudioManager · 절차적 메시                 │
                └───────────────┬───────────────────────────────────▲───────────────────┘
                     호출·구독   │                                   │ 포트 구현(어댑터)
                ┌───────────────▼──────────── core/application/ ────┴───────────────────┐
                │ GameManager · WorldManager · StageManager · MissionService             │
                │ ExecutionController · ExecutionDebugger · CommandDispatcher            │
                │ HeadlessRunner · InstantPresenter · VirtualClock                       │
                │ ModuleService · ModuleValidator · SaveManager · SettingsService        │
                │ LocalizationManager · ProgressionService · EventManager · ports/*      │
                └───────────────┬───────────────────────────────────▲───────────────────┘
                                │ 사용                               │ 포트 구현
                ┌───────────────▼─────── core/domain/ ──┐   ┌────────┴──── core/infrastructure/ ─┐
                │ ProgramModel · ProgramValidator       │   │ FileSaveStorage(원자적 쓰기)        │
                │ ProgramInterpreter(스택 VM)            │   │ ResModuleSource · SceneInspector    │
                │ BlockRegistry · BoardSimulation       │   │ GodotTranslationAdapter             │
                │ MechanicRegistry · StageEvaluator     │   │ ResourceManager · CoreDataLoader    │
                │ StarRater · RewardCalculator          │   │ GodotPlatformAdapter · SystemClock  │
                │ SaveMigrator · WorldRegistry · SemVer │   │ FileLogSink                         │
                └───────────────────────────────────────┘   └─────────────────────────────────────┘
   modules/<id>/  = 기본은 데이터(JSON·스크립트 없는 씬·자산, D-008·D-030) ── ModuleSourcePort 로만 읽힌다
                    + (builtin만, 선언된 것만) scripts/*.gd = Script Hook ── presentation/hook_host 가 훅으로만 부른다(§5.12)
```

### 1.2 원칙 — BoKo에서 구체적으로 무엇을 뜻하는가 (원문 §3.2)

| 원칙(원문 §3.2) | BoKo에서의 구체적 의미 | 강제 수단 |
|---|---|---|
| Clean Architecture 의존성 분리 | 의존은 **안쪽(domain)으로만** 향한다. domain은 Godot `Node`·파일·OS·시간·번역을 모른다. 바깥 기술(파일, TranslationServer, 씬)은 application이 정의한 **포트** 뒤에 숨긴다 | §2 규칙 + 자동 검사 `tools/development/layer_check.gd`(CI·테스트) |
| SOLID — S(단일 책임) | 원문 §4.1 컴포넌트를 각각 하나의 클래스로 두고 책임을 §3 표에 한 줄로 적는다. "Manager"가 화면도 그리고 파일도 쓰는 일은 없다(예: SaveManager는 정책, FileSaveStorage는 I/O) | 리뷰 체크리스트 |
| SOLID — O(개방·폐쇄) | **새 월드·스테이지 = 데이터 추가만**(원문 §3.2 마지막 줄). 새 블록 = `blocks.json` 항목 추가(같은 처리기면 코드 변경 없음). 새 메커닉은 Core 변경이지만 레지스트리에 등록만 하면 됨. **경계(v0.5 명시 — ARCH_REVIEW AR3-006)**: "Core 무수정" = **기존 규칙 어휘(메커닉 18종·블록 30종·목표 7종·Script Hook 3종·`tile_style`) 안의 월드** 추가다. 새 규칙(새 메커닉·새 블록)은 월드 추가가 아니라 **Core MINOR 릴리스**(`mechanics.json`·BoardSimulation 판정 순서·`state_key` 정합·감지/실패 카탈로그·EntityView·Core 번역·`since_core`) — 규칙을 Core가 소유하는 것이 결정성(D-005)·기준 해답 검증(D-021)·보안(D-008)의 근거이기 때문. 이 해석은 **사용자 승인(OPEN_DECISIONS OD-33 — BRIEF D-039)**(v0.9.15 — Queen D-095 E-12: 옛 "확인 대기" 정정). P5는 같은 원칙을 새 아트 자산 키·월드 완료(엔딩) 흐름·힌트 화면까지 넓혀 Core 0.2.0으로 먼저 넣고 동결한다(사용자 D-094 — §13 P5 행) — PRD REQ-ARCH-001 수용 기준 문구는 Queen이 맞춘다 | Phase 5 품질 게이트 "Core 코드 변경 없음" 검사(§13) — 판정 대상은 기존 어휘 안의 월드 |
| SOLID — L(치환) | 포트의 모든 구현(실물·제품 대체 구현·테스트 대역)은 같은 계약을 지킨다. 예: `InstantPresenter`(**제품 대체 구현** — headless 경로, application 제품 코드, §4.5)와 `BoardPresenterAdapter`(화면 실물)는 둘 다 "완료 시 `presentation_completed`를 반드시 1회" | 포트 계약 테스트(같은 테스트 묶음을 모든 구현에 실행) |
| SOLID — I(인터페이스 분리) | 포트를 쓰임새별로 작게: 인터프리터는 `ProgramWorldPort`(감지·명령 적용)만, 화면은 `CommandPresenterPort`만 안다. 저장소는 텍스트 문서 I/O만 | 포트 시그니처(§5) |
| SOLID — D(의존 역전) | application이 포트(추상 클래스)를 정의하고 infrastructure·presentation이 구현한다. 객체 생성은 **Composition Root 한 곳**(§4) | `@abstract`(G-1·G-2), 계층 검사 |
| 모듈형 아키텍처 | Core(엔진) / Coding Engine / World Module / UI 네 덩어리(원문 §4.1)를 폴더와 계층으로 분리. 월드는 `modules/<id>/` 단위로 꽂고 뺀다 | §10 디렉터리, 모듈 독립성 테스트 |
| 데이터 중심 콘텐츠 | 블록·메커닉·스테이지·월드·보상·업적·번역이 모두 JSON(DATA_MODEL). 코드에 스테이지 번호나 월드 이름이 나오지 않는다 | 계층 검사의 "모듈 ID 문자열 금지" 규칙(§2.4 R-8), 로컬라이즈 검사 |
| 재사용 가능한 게임 시스템 | 탐험·퍼즐이 같은 CharacterRig(D-004), 모든 월드가 같은 퍼즐 씬·보드 표현, 모든 잠금 해제가 같은 UnlockSpec | §9, DATA_MODEL §8.4 |
| 테스트 가능한 도메인 로직 | domain 전체가 Node 없이 headless 단위 테스트 가능. 프로그램 실행 전체(실행 제어+인터프리터+보드 시뮬레이션)를 화면 없이 돌리는 `HeadlessRunner`(application, §3.2)로 모든 스테이지의 기준 해답을 자동 검증(D-021) | TEST_PLAN(B5) |
| 명확한 인터페이스와 계약 | 포트는 정적 타입 GDScript 추상 클래스, 데이터는 DATA_MODEL 표. 구현이 계약을 빠뜨리면 파싱 오류(G-2) | |
| 콘텐츠와 실행 엔진 분리 | 모듈의 기본은 데이터다. Optional Scripts는 builtin + 선언 + Core 훅 상속 조건에서 **연출만** 맡고 판정 규칙은 못 바꾼다(D-008 개정, §5.12). 규칙은 Core의 MechanicRegistry, 블록 의미는 Core의 VM. 블록 UI(BlockEditor)와 실행 엔진(ProgramInterpreter)과 3D 캐릭터(CharacterRig)는 서로 다른 계층(원문 §4.1 B "반드시 분리") | 계층 검사, 보안 검사 |

---

## 2. 계층 정의와 의존 방향 (ADR-0003)

### 2.1 계층

| 계층 | 경로 | 담는 것 | 기반 클래스 | 쓸 수 있는 Godot API |
|---|---|---|---|---|
| **domain** | `core/domain/**` | 순수 규칙: 프로그램 모델·검증·인터프리터(VM)·블록 레지스트리·보드 시뮬레이션·메커닉·목표 판정·별점·보상·잠금 해제·업적 판정·저장 데이터와 마이그레이션·매니페스트/월드/스테이지 모델·semver | `RefCounted` (또는 domain 클래스) | **허용 목록만**(§2.3 — v0.5): 값 타입(`int`,`float`,`bool`,`String`,`StringName`,`Vector2i`,`Vector3i`,`Rect2i`,`Array`,`Dictionary`,`Packed*Array`), 수학 함수, `RefCounted`, `Callable`, `signal` |
| **application** | `core/application/**` | 유스케이스·서비스·포트 정의·읽기 모델(화면용 DTO)·이벤트 버스 | `RefCounted` | **허용 목록만**(§2.3): domain에 더해 `JSON`(텍스트↔Variant 순수 변환), `Error` 상수, `Resource`(불투명 핸들로만 전달) |
| **infrastructure** | `core/infrastructure/**` | 포트 구현(어댑터): 파일 I/O·원자적 저장·모듈 파일 읽기·씬 검사·번역 등록·자원 로딩·OS·시계·로그 | `RefCounted` | 엔진 API 전부(`FileAccess`,`DirAccess`,`ResourceLoader`,`TranslationServer`,`OS`,`Time`,`DisplayServer`,`Engine`…). **`Node` 상속 금지**(수명은 AppServices가 쥔다) |
| **presentation** | `presentation/**` | 씬·UI·3D 표현·입력·오디오·카메라·캐릭터 리그·포트 어댑터(Node를 감싸는 RefCounted) | `Node` 계열 또는 `RefCounted` | 엔진 API 전부 |
| (조립) composition | `presentation/app/composition/**` | Composition Root(§4) | `RefCounted` | 모든 계층 참조 허용(이곳만) |
| (자료) modules | `modules/**` (아래 줄 제외) | 데이터만 | — | GDScript 금지 |
| (확장) module_scripts | `modules/<id>/scripts/**` (**builtin만**, manifest `scripts`에 선언된 것만 — DATA_MODEL §9.5) | Optional Scripts = Script Hook 구현 | Core 훅 API(`presentation/module_hooks/` — 추상 훅·추상 파사드·읽기 전용 값) | 허용 식별자 목록(§5.12.3)만: 훅 기반 클래스·파사드·값 타입·수학. 파일·OS·씬 트리·`load`·리플렉션 금지 |
| (검증) tests | `tests/**` | 테스트·가짜 구현·고정 견본 | — | 모든 계층 + `addons/` |
| (도구) tools | `tools/**` | 모듈 검증 CLI·계층 검사·개발 도구 | — | domain·application·infrastructure (presentation 금지) |

### 2.2 의존 방향

```mermaid
flowchart TB
    P["presentation/"] --> A["core/application/"]
    P --> D["core/domain/"]
    I["core/infrastructure/"] --> A
    I --> D
    A --> D
    C["presentation/app/composition/"] --> P
    C --> A
    C --> I
    C --> D
    T["tests/"] -.-> C
    TL["tools/"] --> I
    TL --> A
    TL --> D
    M["modules/ (데이터)"] -. "ModuleSourcePort로 읽힘" .-> I
    MS["modules/id/scripts/ (builtin Script Hook)"] --> H["presentation/module_hooks/ (훅 API)"]
    P --> H
```

- 화살표 = "참조해도 된다". 그 밖의 방향은 전부 금지.
- infrastructure와 presentation은 **서로 모른다**. presentation이 파일·자원이 필요하면 application 포트(`AssetLoaderPort` 등)로 받는다.
- domain 안의 하위 폴더(coding·board·stage·progression·module·save·common·localization)끼리는 참조해도 되지만 순환을 피한다(`common` ← 나머지 전부, `coding` ↔ `board`는 포트(`ProgramWorldPort`)로만 연결).

### 2.3 금지 의존 표

| 출발 \ 대상 | domain | application | infrastructure | presentation | composition | modules(.gd) | addons |
|---|---|---|---|---|---|---|---|
| **domain** | ✔ | ✘ | ✘ | ✘ | ✘ | ✘ | ✘ |
| **application** | ✔ | ✔ | ✘ | ✘ | ✘ | ✘ | ✘ |
| **infrastructure** | ✔ | ✔ (포트·DTO) | ✔ | ✘ | ✘ | ✘ | ✘ |
| **presentation** | ✔ (읽기 모델·값 타입·enum) | ✔ | ✘ | ✔ | ✘ | ✘ | ✘ |
| **composition** | ✔ | ✔ | ✔ | ✔ | ✔ | ✘ | ✘ |
| **tools** | ✔ | ✔ | ✔ | ✘ | ✘ | ✘ | ✘ |
| **tests** | ✔ | ✔ | ✔ | ✔ | ✔ | ✘ | ✔ |
| **module_scripts** | ✘ | ✘ | ✘ | 훅 기반 클래스·파사드 타입만 | ✘ | 같은 모듈 `scripts/`만 | ✘ |

- **명시적 예외 1건(v0.5, AR3-007)**: `res://presentation/app/app.gd`(Autoload `App`, presentation 계층) → `CompositionRoot`(composition). App의 일 (1)·(3)(§4.1)이 `CompositionRoot.build()`·`dev_services()`이므로 규칙 파일 `exceptions`에 한 줄로 등록한다(§2.4). 그 밖의 presentation → composition은 여전히 ✘.

**domain · application = Godot 전역 허용 목록 방식**(v0.5, Queen QD-15 ③ — 금지 목록 열거가 아님): 이 두 계층에서 엔진 클래스·싱글톤 이름(검사기가 `ClassDB.get_class_list()`·`Engine.get_singleton_list()`로 얻는 전체 집합)과 GDScript 전역 함수 이름이 토큰으로 나오면 **아래 허용 목록에 있을 때만** 통과한다. 그래서 `Engine`·`ClassDB`·`ResourceSaver`·`ProjectSettings`·`*Server`·`Thread`·`WorkerThreadPool`·`OS`·`Time`·`Input` 같은 이름을 하나하나 적지 않아도 모두 위반이다(AR3-002 — `Engine.get_main_loop().root…`로 트리에 닿는 길). 목록 정본 = `layer_rules.json` `allowed_globals`(이 표는 v1 내용).

| 계층 | 허용 엔진 이름(이 밖 전부 금지) | 허용 전역 함수·상수 | 대신 쓸 것 |
|---|---|---|---|
| domain | 값 타입 `int`·`float`·`bool`·`String`·`StringName`·`Vector2i`·`Vector3i`·`Rect2i`·`Array`·`Dictionary`·`PackedByteArray`·`PackedInt32Array`·`PackedInt64Array`·`PackedFloat32Array`·`PackedStringArray`·`PackedVector2Array`·`PackedVector3Array`·`Callable`·`Signal`·`Variant`, 기반 `RefCounted` | `abs`·`absi`·`min`·`mini`·`max`·`maxi`·`clamp`·`clampi`·`sign`·`signi`·`floor`·`floori`·`ceil`·`ceili`·`round`·`roundi`·`posmod`·`wrapi`·`lerp`·`is_equal_approx`·`typeof`·`str`·`len`·`range`·`hash`·`is_instance_valid`·`assert`, 상수 `OK`·`ERR_*`·`TYPE_*`·`PI`·`TAU`·`INF` | 포트, `Result` 반환, 결정적 계산(난수·시간·`print*`·`push_*`·`await`·`load`/`preload`·`tr`·`JSON` 없음) |
| application | domain 전부 + `JSON`(텍스트↔Variant 순수 변환), `Resource`(불투명 핸들 — 타입 표기·전달만) | domain 전부 | 포트(`ClockPort`, `SaveStoragePort`, …), `BokoLog`(`print*` 대신 — v0.7, 이름 AR3-205) |

계층별 **금지 Godot API**(식별자 단위로 검사 — domain·application은 위 허용 목록이 우선하고, 아래 행은 나머지 계층·경로별 추가 금지):

| 계층 | 금지 식별자(대표) | 대신 쓸 것 |
|---|---|---|
| infrastructure | `Node` 상속(`extends Node…`) | RefCounted 어댑터 |
| 모든 core | `@tool`, `static var`(테스트 간 상태 누수 — A1 §8.1. `const`·`static func`는 허용) | — |
| 모듈 처리 코드 `core/application/module/**`·`core/infrastructure/module/**` | `Expression`, `str_to_var`, `bytes_to_var_with_objects`, `JSON.to_native(…, true)`(객체 복원) — **데이터 안의 코드 문자열을 실행·복원하지 않는다**(REQ-MOD-043, MODULE_SYSTEM §3.6.4) | `JSON.parse`(값만) + 스키마 변환 |
| `presentation/editor/**` | `ProgramInterpreter`, `CommandDispatcher`, `BoardSimulation`, `ProgramWorldPort`(블록 UI는 실행 엔진을 직접 부르지 않는다 — REQ-BLOCK-040, 원문 §4.1-B) | `ExecutionController`(application)만 |
| 전 계층(tests 제외) | `OS.shell_open`, `OS.shell_show_in_file_manager`, `OS.execute`, `OS.execute_with_pipe`, `OS.create_process`, `OS.create_instance`, `HTTPRequest`, `HTTPClient`, `StreamPeerTCP`, `PacketPeerUDP`, `WebSocketPeer`, `MultiplayerPeer`, `JavaScriptBridge` | **예외 둘(0.6.0 — ADR-0033 · D-209)**: `web_update_adapter.gd`의 `HTTPRequest` · `update_launcher.gd`의 `OS.create_process`. 그 밖은 없음 — 네트워크·외부 링크·파일 관리자·외부 프로그램 실행 금지(D-023, 원문 §16-11~14, REQ-SAFE-901·906) |
| `core/infrastructure/platform/**` 밖 전부(tests 제외) | **`OS.*`·`DisplayServer.*` 전체**(v0.5 — 접두 규칙, 열거가 아님: `OS.get_version`·`OS.get_data_dir`·`OS.get_config_dir`·`OS.get_processor_name`·`OS.get_model_name`·`DisplayServer.screen_get_size`·`DisplayServer.get_name` 등도 모두 위반) + `ProjectSettings.globalize_path`. **허용 목록(이것만 예외)**: presentation `OS.is_debug_build`(§4.3 디버그 대체) / `core/infrastructure/logging/**` `OS.add_logger`·`OS.remove_logger`(`EngineErrorCapture` — 네이티브 `Logger` 하위 클래스로 "Logger 오류 수" 포착, §5.10·§5.12) / `tools/**`의 `extends SceneTree` 진입 스크립트 `OS.get_cmdline_user_args`(자립 검사기 인수 — `class_name`을 못 쓰므로 PlatformPort를 조립할 수 없다, G-5)·`OS.add_logger`·`OS.remove_logger`(v0.7 — `tools/ci/check_scripts.gd`가 자기 안의 네이티브 `Logger` 하위 클래스로 로드 오류를 센다, ADR-0002 V3. v0.6까지 이 허용이 빠져 C2 도구 자체가 R-16 위반이었다) | `PlatformPort`(§5.8) — R-16, ADR-0025 |
| `presentation/app/**` 밖 전부(tests 제외) | **씬 트리 루트 접근**(v0.5, R-3 보강 — QD-15 ④): `"/root"`로 시작하는 문자열 리터럴(`get_node("/root/App")` 등), `.tscn`/`.tres`의 `NodePath("/root…")`, `get_tree().root`·`get_tree().get_root()`, `Engine.get_main_loop` | 주입(§4.3). 트리 루트를 만지는 곳은 App·Main·SceneManager뿐 |
| `presentation/app/main.gd` 밖 전부(tests 제외) | **트리 일시정지 쓰기**(v0.5, R-18 — QD-11 / **v0.9.3 토큰 판정 — Queen D-048 C-4, 검토 B-07**): **받는 쪽 식과 무관하게** 이름이 `paused`인 속성 대입 `<식>.paused =`(변수에 담은 트리 `var t := get_tree(); t.paused = …` 포함)·`set`/`set_deferred`/`set_indexed`(`&"paused"`, …)(`call(&"set", &"paused", …)` 포함)·첨자 대입 `<식>["paused"] =`·setter `set_pause`(호출·저장한 참조·이름 문자열). 읽기(`get_tree().paused`·`get("paused")`)·사전 키는 통과 | `GameManager.set_overlay(PAUSED, …)` — Main만 `overlay_changed`를 보고 트리에 적용(§5.14.2 GM-7) |
| `presentation/**` | `change_scene_to_file`, `change_scene_to_packed`, `reload_current_scene` | SceneManager.request(route) — 상주 셸 유지(§7.4, ADR-0024) |

### 2.4 의존 규칙 자동 검사 설계 — `tools/development/layer_check.gd`

**실행 방식**
```text
godot --headless --path . --script res://tools/development/layer_check.gd -- \
      --rules res://tools/development/layer_rules.json
```
- 스크립트는 `extends SceneTree`이며 **`class_name`을 쓰지도, 참조하지도 않는 자립 스크립트**다(G-5: 가져오기 전에도 실행되게).
- 바깥 감싸기 스크립트 `tools/ci/check_layers.sh`(`.ps1` 동반)가 **시간 제한(120 s)** 을 걸고, 표준 출력의 마지막 표식 줄 `LAYER_CHECK RESULT: PASS|FAIL violations=<n> files=<m>`을 찾아 판정한다. 표식이 없으면(시간 초과·실행 중 오류, G-7) 실패. 종료 코드는 보조 신호로만 쓴다(ADR-0002 방침과 같음).
- 같은 검사를 테스트 묶음 안 테스트 하나(`tests/unit/tools/test_layer_rules.gd`)에서도 호출해 "자동 테스트 통과" 게이트에 포함한다.
- (v0.9, Phase 1 구현) 검사기는 두 파일이다 — CLI `layer_check.gd`(`extends SceneTree`)가 본체 `layer_check_core.gd`(`class_name` 없음)를 상대 경로 `preload`로 쓴다. 자기 검증(LC-T)은 본체를 같은 프로세스에서 불러 빠르게 돌고, 프로세스 경계가 필요한 경우만 CLI를 하위 프로세스로 띄운다. 둘 다 자립 스크립트 규칙(G-5)을 지킨다.
- CI 순서(ADR-0002 §2에 끼워 넣음): `godot --version` 확인 → **엔진 밖 사전 검사 `tools/ci/pre_import_check.py`**(v0.5, AR3-010 — python `-I`, 엔진 없이 `modules/**`의 `.import` `import_script/path`·`nodes/root_script`, `.gd` 위치(R-9)·`@tool`·`static`, 씬 텍스트 규칙(MODULE_SYSTEM §3.6.2 ②)을 본다. **FAIL이면 `--import`를 하지 않고 중단** — `--import`·에디터가 여는 순간 도는 코드보다 검사가 먼저여야 한다. 표식 `PRE_IMPORT_CHECK RESULT: PASS|FAIL violations=<n> files=<m>`. ADR-0021 C0와 C1 사이 단계) → `--import`(매번) → `tools/ci/check_scripts.gd` → **`layer_check.gd`** → `tools/module_validator`(builtin 전체, FULL 프로필) → GdUnit4(**언제나 `-c`** — 기본 fail-fast는 실패 suite의 나머지 테스트를 조용히 건너뛴다, BRIEF §8 B5·ADR-0021) → 엔진 밖 판정(ADR-0002 V1~V7 + ADR-0021 V8~V11·L1·T1·M1~M7·S1·R1~R5 + v0.9.3 G1 — `--phase N` 게이트는 커밋된 깨끗한 트리에서만 PASS, Queen D-048 C-5·TEST_PLAN §4.2). 모든 Godot 호출에 외부 타임아웃. 콘텐츠 PR에는 `tools/ci/check_core_untouched.sh`(Phase 5+ "Core 코드 변경 0" 자동 판정, MODULE_SYSTEM §10.3)를 더한다.

**규칙 파일 `layer_rules.json`** (요지)
```json
{
  "layers": [
    { "name": "composition",    "prefix": "res://presentation/app/composition/" },
    { "name": "domain",         "prefix": "res://core/domain/" },
    { "name": "application",    "prefix": "res://core/application/" },
    { "name": "infrastructure", "prefix": "res://core/infrastructure/" },
    { "name": "presentation",   "prefix": "res://presentation/" },
    { "name": "tools",          "prefix": "res://tools/" },
    { "name": "tests",          "prefix": "res://tests/" },
    { "name": "module_hooks",   "prefix": "res://presentation/module_hooks/" },
    { "name": "module_scripts", "prefix": "res://modules/*/scripts/" },
    { "name": "modules",        "prefix": "res://modules/" },
    { "name": "addons",         "prefix": "res://addons/" }
  ],
  "allow": {
    "domain": ["domain"],
    "application": ["domain", "application"],
    "infrastructure": ["domain", "application", "infrastructure"],
    "presentation": ["domain", "application", "presentation", "module_hooks"],
    "composition": ["domain", "application", "infrastructure", "presentation", "module_hooks", "composition"],
    "tools": ["domain", "application", "infrastructure", "tools"],
    "module_hooks": ["module_hooks"],
    "module_scripts": ["module_hooks", "module_scripts:same_module"],
    "tests": ["*"]
  },
  "allowed_globals": { "domain": ["int", "float", "bool", "String", "StringName", "Vector2i", "Vector3i", "Rect2i", "Array",
                                  "Dictionary", "Packed*Array", "Callable", "Signal", "Variant", "RefCounted",
                                  "abs", "min", "max", "clamp", "floor", "ceil", "round", "posmod", "wrapi", "lerp",
                                  "typeof", "str", "len", "range", "hash", "is_instance_valid", "assert", "…§2.3 표 그대로"],
                       "application": ["@domain", "JSON", "Resource"] },
  "gdscript_global_functions": "res://tools/development/gdscript_globals_4_7.json",
  "forbidden_identifiers": { "infrastructure": ["extends Node…"], "*core*": ["@tool", "static var"] },
  "forbidden_by_path": {
    "res://presentation/editor/": ["ProgramInterpreter", "CommandDispatcher", "BoardSimulation", "ProgramWorldPort"],
    "res://core/application/module/": ["Expression", "str_to_var", "bytes_to_var_with_objects"],
    "res://core/infrastructure/module/": ["Expression", "str_to_var", "bytes_to_var_with_objects"],
    "res://presentation/": ["change_scene_to_file", "change_scene_to_packed", "reload_current_scene"]
  },
  "forbidden_outside": { "res://core/infrastructure/platform/": { "prefixes": ["OS.", "DisplayServer."], "names": ["ProjectSettings.globalize_path"],
                                                                 "allow": { "presentation": ["OS.is_debug_build"],
                                                                            "res://core/infrastructure/logging/": ["OS.add_logger", "OS.remove_logger"],
                                                                            "tools:scene_tree_entry": ["OS.get_cmdline_user_args", "OS.add_logger", "OS.remove_logger"] } },
                         "res://presentation/app/": { "string_prefixes": ["/root"], "names": ["get_tree().root", "get_tree().get_root", "Engine.get_main_loop"] },
                         "res://presentation/app/main.gd": { "property_writes": ["paused"], "setter_methods": ["set_pause"],
                                                             "set_methods": ["set", "set_deferred", "set_indexed"] } },
  "forbidden_calls_from": { "res://presentation/": { "except": ["res://presentation/app/", "res://presentation/menus/guardian/:reset_progress"],
                                                     "methods": ["open_stage", "close_stage", "save_now", "flush", "mark_dirty", "put_draft",
                                                                 "set_last_location", "load_or_create", "reset_progress", "report_boot_failure"] },
                            "res://presentation/editor/": { "rule": "R-14", "methods": ["get_world"] },
                            "res://presentation/hud/": { "rule": "R-14", "methods": ["get_world"] } },
  "test_double_prefixes": { "prefixes": ["Fake", "Recording", "Scripted", "InMemory"], "only_under": "res://tests/support/" },
  "module_script_rules": "res://core/data/modules/module_script_rules.json",
  "asset_prefixes": ["res://assets/", "res://core/data/", "res://localization/"],
  "exclude": ["res://.godot/", "res://addons/", "res://tests/fixtures/layer_check/",
              "res://tests/fixtures/ci_selftest/", "res://tests/fixtures/i18n_check/"],
  "exceptions": [
    { "file": "res://presentation/app/app.gd", "symbol": "CompositionRoot", "rule": "R-2",
      "reason": "Autoload App이 조립 루트를 부르는 유일한 자리(§4.1 일 (1)·(3))", "approved_by": "A2 — ARCH_REVIEW AR3-007(수정 라운드 2)" },
    { "file": "res://core/infrastructure/resource/resource_manager.gd", "symbol": "load", "rule": "R-11", "reason": "범위 캐시 로더(RM-8)", "approved_by": "A2" },
    { "file": "res://core/infrastructure/module/res_module_source.gd", "symbol": "load", "rule": "R-11", "reason": "모듈 자산 존재·로드(RM-8)", "approved_by": "A2" },
    { "file": "res://core/infrastructure/module/godot_module_probe.gd", "symbol": "load", "rule": "R-11", "reason": "FULL·월드 진입 로드 검사(§5.13)", "approved_by": "A2 — 수정 라운드 2" },
    { "file": "res://core/infrastructure/data/core_data_loader.gd", "symbol": "ResourceLoader.list_directory", "rule": "R-11", "reason": "CoreDataPort.list_catalog_files(locale) 등 Core 데이터 폴더 나열(§5.14.8 — 내보낸 빌드에서 DirAccess 대신)", "approved_by": "Queen D-042 (Phase 1)" }
  ]
}
```
**구현 보충 키(v0.9, Phase 1 P1-A — 규칙 의미 불변)**: 실제 `layer_rules.json`은 위 요지 밖에 `format`(`boko.layer_rules`)·`note`, `core_layers`·`presentation_layers`, `forbidden_by_path_rule`(경로별 금지의 규칙 번호 R-14·R-15·R-16), `r12_forbidden`(§2.3 전 계층 금지 표), `asset_keys`(R-7 모듈 씬이 기대도 되는 Core 경로 표 — DATA_MODEL §1.6)를 더 두고, `allowed_globals.domain`의 "§2.3 표 그대로"는 표를 펼쳐 적는다. 판정 세부: 같은 `OS.x`가 R-12 목록에도 있으면 R-12만 보고(R-16 중복 없음) · R-11 예외의 `symbol: "load"`는 그 파일의 R-11 전부(`ResourceLoader.*` 포함 — RM-8 "범위 캐시 로더"의 뜻, 다른 기호 이름은 그 기호만) · 계층 밖 소스 파일(예: `res://assets/*.tscn`)에는 uid 규칙만. 위반 줄의 `symbol` 값: `uid-mismatch`·`uid-unresolved`·`uid-duplicate`·`target-unknown`·`hides-native`·`duplicate:<Class>`·`path-outside-res:<리터럴>` 등. (v0.9.3, 수정 라운드 C-4) `forbidden_outside["res://presentation/app/main.gd"]`는 글자 `patterns` 대신 토큰 판정용 키 `property_writes`·`setter_methods`·`set_methods`(+ `note`)를 갖는다 — 아래 알고리즘 8 R-18. (v0.9.10 — Queen D-065 C6-7·D-066, P3-K) `forbidden_calls_from`의 항목은 선택 키 **`rule`**(위반 줄의 규칙 번호 — 없으면 R-19)·`note`를 가질 수 있다: R-14 ② 편집기·HUD의 `get_world` 항목이 `rule: "R-14"`다(잡는 법은 R-19와 같다 — 호출·괄호 없는 참조·이름 문자열).

`exceptions`에는 `{ "file", "symbol", "rule", "reason", "approved_by" }`를 적어야 하며 리뷰 대상이다. 코드 안 주석으로 예외를 켜는 방법은 두지 않는다. v0.4까지 `exceptions: []`였던 것은 **첫 커밋부터 L1 FAIL**을 부르는 모순이었다(App → CompositionRoot는 §4.1이 요구하는 호출, R-11 예외는 RM-8이 이미 약속 — AR3-007). `gdscript_globals_4_7.json`은 GDScript 4.7 전역 함수 이름 전체(허용 목록 판정의 "전체 집합", Phase 1에 엔진 문서에서 옮겨 적고 엔진 버전을 올릴 때 다시 만든다).

**알고리즘**
1. `res://` 아래 `.gd`, `.tscn`, `.tres` 파일을 모은다(`exclude` 제외). 계층 = 가장 긴 `prefix` 일치.
2. 모든 `.gd`에서 `class_name X`를 읽어 **클래스 이름 → 파일(→ 계층)** 표를 만든다(전역 캐시에 기대지 않음). `project.godot`의 `[autoload]` 절에서 Autoload 이름 → 스크립트 경로도 표에 넣는다(`App` → presentation). **(v0.5) `uid://` 표**: 모든 `*.uid` 파일(스크립트 옆, 4.7이 만듦 — A1), `.tscn`/`.tres` 머리의 `uid="uid://…"`, `.import`의 `uid=`를 읽어 **`uid://…` → `res://` 경로** 표를 만든다. **(v0.6, AR3-101)** 키는 `ResourceUID.text_to_id()`의 정수(같은 id가 다른 글자로 적힐 수 있다 — G-14). **같은 uid를 두 파일이 가지면**(모듈 폴더 복사 — G-15) 두 파일 모두 R-1 위반(`symbol = uid-duplicate`) — 어느 쪽으로 풀릴지가 가져오기 스캔 순서에 달려 있어 판정할 수 없다(뒤 경로가 가져가고 앞 경로 쪽 참조만 넘어간다 — 불일치는 한쪽에만, V1-E3). **(v0.7, AR3-203)** 모듈 폴더끼리뿐 아니라 **Core 자산(`res://assets/**` 등)을 모듈로 복사**한 경우도 같다 — 이때는 Core 씬의 참조가 모듈 파일로 넘어가고(V1-E4) 모듈 검증기는 모듈 자신의 의존만 보므로 볼 수 없어, 이 규칙과 알고리즘 4(Core 씬의 `uid-mismatch` + presentation → modules)만 잡는다(LC-T32). 검사기는 엔진 안에서 돌므로(`--import` 뒤) 엔진 표(`ResourceUID.has_id()`)에 그 id가 있으면 `get_id_path()`와 대조하고, 경로가 다르면 같은 위반으로 본다(실제로 쓰이는 대상 = 엔진 표). 엔진이 모르는 id(`.gdignore` 자기 검증 견본 등)는 파일 표만으로 판정한다.
3. 각 `.gd`를 주석을 걷어 낸 토큰으로 나눈 뒤(문자열 리터럴은 R-1·R-3 판정을 위해 남긴다):
   - **R-1(v0.5 확장, QD-15 ①②)** `preload`·`load`·`extends "…"`·`ResourceLoader.*`(`load`·`load_threaded_request`·`exists`·`get_dependencies` …)의 **모든** 문자열 리터럴 경로 → 대상 계층 비교. 경로를 **먼저 푼다**: `res://…`는 그대로, **상대 경로**(`"x.gd"`·`"./x.gd"`·`"../infrastructure/x.gd"`)는 그 파일의 디렉터리 기준으로 정규화(R3-E3 실측 우회), **`uid://…`**는 2번의 uid 표로 푼다 — **풀 수 없는 `uid://`는 core·presentation에서 위반**(대상을 모르면 허용할 수 없다). 정규화 결과가 `res://` 밖(`..`가 너무 많음)이면 위반.
   - R-2 식별자 토큰이 클래스 표에 있으면 → 대상 계층 비교(`extends X`, 타입 표기 `: X`, `X.new()`, `is X`, `as X` 모두 해당). 예외는 규칙 파일 `exceptions`뿐(App → CompositionRoot 1건, AR3-007).
   - R-3 Autoload 이름 토큰 → presentation 밖에서 쓰면 위반. **(v0.5 보강, QD-15 ④)** `"/root"`로 시작하는 문자열 리터럴·`get_tree().root`·`get_tree().get_root()`·`Engine.get_main_loop` → `presentation/app/**` 밖에서 위반(문자열 경로로 `App`·트리에 닿는 길 — AR3-002 근거 3). `.tscn`/`.tres`의 `NodePath("/root…")` 값도 같은 규칙.
   - R-4 출발 계층의 금지 식별자(§2.3 표) → 위반. **(v0.5) domain·application은 허용 목록 판정**: 토큰이 엔진 클래스·싱글톤 이름(`ClassDB.get_class_list()` ∪ `Engine.get_singleton_list()` — 검사기는 엔진 안에서 돌므로 이 목록을 얻는다) 또는 GDScript 전역 함수 이름(`gdscript_globals_4_7.json`)인데 `allowed_globals`에 없으면 위반(QD-15 ③).
   - R-5 domain·application·infrastructure 파일의 `extends`가 Node 계열이면 위반(기반이 RefCounted 또는 같은 허용 계층 클래스여야 함).
   - R-6 core 아래 `@tool` → 위반.
4. `.tscn`/`.tres`의 **모든** `[ext_resource …]`(Script·PackedScene·그 밖 리소스) → **대상 = uid를 먼저 푼 파일**(v0.6, ARCH_REVIEW AR3-101 — Godot는 uid가 풀리면 path를 무시한다, G-14·R3-E4·E5. v0.5까지는 `type="Script"`의 `path`만 비교해 presentation 씬이 uid로 infrastructure 스크립트를 붙여도 통과했다):
   - **(v0.7, ARCH_REVIEW AR3-201) 판정 재료 = 엔진 출력**: 항목을 파일 글자가 아니라 `ResourceLoader.get_dependencies(<그 파일>)`로 얻는다 — 검사기는 `--import` 뒤 엔진 안에서 돌므로 쓸 수 있고, 엔진 파서가 공백(`uid = "…"`)·여러 줄 태그·같은 칸 2개(**뒤 값**이 이김)·상대 `path`(`"../x.gd"` → `res://…`)를 **실제 로드와 똑같이** 처리한다(V1-E1 #4~#8 — 글자 정규식·줄 단위·첫 일치 구현은 이 변형을 놓쳤다). 항목 꼴은 셋: `"<uid>::<type>::<path>"`(uid 칸 있음) · **`"uid://…"` 한 조각**(`path` 칸에 uid를 적은 꼴 — `::` 없음, Godot는 그 uid의 파일을 붙인다, V1-E1 #3) · `"<path>"` 한 조각(uid 없음, 정규화된 `res://`). 엔진이 모르는 파일(`.gdignore` 자기 검증 견본)만 텍스트를 읽되 같은 결과를 흉내 낸다 — 키는 소문자 `uid`·`path`만, 따옴표 안 값, 같은 키가 둘이면 뒤 값, 태그는 `]`까지 여러 줄을 이어 읽고, 상대 `path`는 그 파일 디렉터리 기준으로 정규화.
   - **대상 풀기**: uid 조각(3조각의 첫째, 또는 `uid://`로 시작하는 한 조각)은 2번의 uid 표로 푼 경로가 대상이다. ① 3조각인데 푼 경로 ≠ 셋째 조각(`path`) → **R-1 위반**(`symbol = uid-mismatch`) — 아래 판정은 푼 경로로 계속한다 ② 풀 수 없는 uid(한 조각 꼴 포함) → **core·presentation·composition·modules에서 R-1 위반**(`uid-unresolved` — 3번 `.gd`의 `uid://`와 같은 규칙: 대상을 모르면 허용할 수 없다). 모듈 쪽은 모듈 검증기가 같은 경우를 `SECURITY_SCENE_UID_MISMATCH`로도 낸다(MODULE_SYSTEM §3.6.2 ①). ③ uid가 없으면 `path`가 대상이다 — 정규화 결과가 `res://` 밖이면 위반.
   - **대상 계층 비교 — 기본 거부**(v0.7, AR3-201): 대상이 `layers` 접두 중 하나에 속하면 그 씬·리소스 파일의 계층에서 `allow`와 비교한다(스크립트·인스턴스 씬·리소스 모두 — 예: presentation `.tscn`이 uid·상대 path로 `core/infrastructure/**` 스크립트를 붙이면 위반). 어느 `layers` 접두에도 속하지 않는 대상은 규칙 파일 **`asset_prefixes`**(Core 자산 `res://assets/`·`res://core/data/`·`res://localization/` — 명시 허용 목록)에 있을 때만 계층 비교를 건너뛴다(uid 규칙 ①②는 적용). **그 밖 대상**(못 푼 `uid://…` 글자, `res://` 밖, 어느 목록에도 없는 경로 — 예 `res://misc/x.gd`)은 **R-1 위반**(`symbol = target-unknown` — ②로 이미 `uid-unresolved`인 항목은 한 번만 센다). 모듈 파일(`modules/**` 씬·리소스)은 이 비교 대신 아래 R-7로 판정한다. v0.6은 "어느 접두에도 속하지 않는 대상은 비교하지 않는다"(기본 허용)여서, `path` 칸의 `uid://`와 정규화하지 않은 상대 path가 접두 없음으로 통과했다(V1-E1 #3·#4 — Godot는 실제로 infrastructure 스크립트를 붙였다).
   - **R-7**: `modules/<id>/` 아래 씬·리소스의 실제 대상이 ⓐ 스크립트(`.gd`·`.gdc`·`.cs`)이거나 ⓑ **같은 모듈 밖**이고 `asset_keys.json` `module_scene_dependency: true` 경로(DATA_MODEL §1.6)도 아니면 위반(D-008·D-030 — 모듈 스크립트는 씬에 붙지 않고 훅으로만, 모듈 씬의 의존은 자기 모듈 안. 모듈 검증기 MODULE_SYSTEM §3.6.2 ①과 같은 판정을 CI 계층 검사가 한 번 더 — R3-E5).
   - `tests/**`는 이 4번의 uid 규칙에서 빠진다 — 일부러 어긋난 견본(MODULE_SYSTEM §12.2 `scenes_uid/`)이 있다. 검사기 자기 검증 견본은 LC-T28·T29·**LC-T31**(v0.7 — 엔진 출력 기준·`uid://` 한 조각·상대 path·글자 변형·`target-unknown`, V1-E1 #3~#8)·**LC-T32**(v0.7 — Core 자산을 모듈로 복사해 Core 씬이 모듈 파일을 인스턴스, V1-E4).
5. R-8 core·presentation 코드 안에 manifest에 있는 `module_id` 문자열 리터럴(예: `"adventure_island"`)이 나오면 위반 — "월드 추가 시 Core 코드 수정 없음"(원문 §3.2)을 코드 수준에서 지킨다. 테스트는 예외.
6. R-9 `modules/` 아래 `.gd` 파일이 `modules/<id>/scripts/` 밖에 있거나, 그 모듈 manifest `scripts`에 선언되지 않았으면 위반. `.cs`·`.gdextension`·네이티브 라이브러리는 어디서든 위반. `module_scripts` 계층 파일에는 §5.12.3 허용 식별자 목록 밖 식별자 → 위반(R-4의 허용 목록 판).
7. R-10 `class_name` 중복 → 위반. **(v0.7, ARCH_REVIEW AR3-205)** `class_name`이 **엔진 클래스 이름**(`ClassDB.class_exists()` — R-4와 같은 엔진 목록)과 같아도 위반(`symbol = hides-native`): Godot가 `Parse Error: Class "X" hides a native class.`로 그 스크립트를 로드하지 않는다(V1-E6·G-17 — 4.5+ 네이티브 `Logger`). C2 스크립트 전수 로드도 파싱 오류로 잡지만, 이 규칙은 gdignore 견본에서도 같고 엔진을 올려 새 네이티브 클래스가 생겼을 때 이름으로 바로 알린다(LC-T30).
8. R-12 금지 식별자(네트워크·외부 링크·외부 프로그램, §2.3 표) → 위반. R-13 core의 `static var` → 위반. **R-16**(v0.4, ADR-0025 / **v0.5 접두 규칙**) `OS.`·`DisplayServer.`로 시작하는 멤버 접근 전부와 `ProjectSettings.globalize_path`가 `core/infrastructure/platform/**` 밖에 있으면 위반 — 허용 목록(§2.3 표: presentation `OS.is_debug_build`, `core/infrastructure/logging/**` `OS.add_logger`·`OS.remove_logger`, tools 진입 스크립트 `OS.get_cmdline_user_args`·`OS.add_logger`·`OS.remove_logger`(v0.7 — C2 `check_scripts.gd`의 오류 포착)과 tests만 예외. v0.4의 식별자 열거("…"·"등")는 `OS.get_version`·`DisplayServer.screen_get_size` 같은 질의를 놓쳤다(AR3-002 근거 4) — REQ-PLAT-010 "지정 위치 밖 0건"의 판정. 같은 규칙으로 presentation의 `change_scene_to_*`도 위반(ADR-0024). **R-17**(v0.4, QD-1) `class_name`이 `Fake`·`Recording`·`Scripted`·`InMemory`로 시작하는 파일이 `tests/support/` 밖에 있으면 위반(§4.5 — 테스트 대역은 그곳에만). **R-18**(v0.5, QD-11) 트리 일시정지 쓰기가 `presentation/app/main.gd` 밖(tests 제외)에 있으면 위반(§5.14.2 GM-7 — 일시정지 소유 = GameManager, 적용 = Main 하나). **v0.9.3(Queen D-048 C-4 — 검토 B-07)**: v0.5의 글자 패턴(`get_tree().paused =`·`set_pause(`)는 별칭(`var t := get_tree(); t.paused = true`)을 놓쳤다 → **토큰 판정**: 받는 쪽 식과 무관하게 `.paused =`(규칙 파일 `property_writes`), setter 이름 `set_pause`(호출·괄호 없는 참조·맨 이름 — `setter_methods`), `set`·`set_deferred`·`set_indexed`(`set_methods`)의 첫 인수 `"paused"`·`&"paused"`(`call(&"set", &"paused", …)` 꼴 포함), 첨자 대입 `<식>["paused"] =`, 그리고 문자열·`&"…"`로 적은 `"set_pause"`(`call`·`callv`·`Callable(…, "set_pause")`). 읽기는 통과(LC-T26 + 수정 라운드 회귀 견본 `lc_r18_bypass` 위반 8). **R-19**(v0.5, AR3-014) `presentation/**`(app·composition 제외)에서 흐름·저장 쓰기 메서드 이름(`open_stage`·`close_stage`·`save_now`·`flush`·`mark_dirty`·`put_draft`·`set_last_location`·`load_or_create`·`reset_progress`·`report_boot_failure`)을 호출하면 위반 — 화면은 GameManager 흐름 요청·읽기 질의·세션의 실행 제어만 부른다. 예외: 보호자 공간(`presentation/menus/guardian/**`)의 `reset_progress`. **v0.9.3(C-4)**: **메서드 이름 기준**으로 잡는다 — `.m(` 호출, 저장한 참조 `.m`(괄호 없음 — `var f := save.flush` 등), 이름 문자열·`&"m"`(`call`·`callv`·`Callable(…, "m")` 등 — 받는 쪽 식과 무관, 그 이름의 문자열 리터럴이면 문맥 없이 위반). 한계: 문자열을 조립해 만든 이름(`"save_" + "now"`)은 정적으로 못 잡는다 → 리뷰(LC-T27 + 회귀 견본 `lc_r19_bypass` 위반 6).
9. **R-14**(v0.9.9 문구 — R-α ③·Queen D-064·D-065 C6-7) **블록 UI·HUD는 실행 엔진을 `ExecutionController`만 쓴다**(REQ-BLOCK-040 — 실행 제어는 컨트롤러, 실행 표시는 그 짝인 읽기 전용 질의 `ExecutionDebugger`·`StepInfo`와 세션 질의 `StageSession.cloud_params()`만, CODING_ENGINE §3.1·§9.6 DBG-G5, AMP-9). 뜻은 "이 이름을 쓰지 않는다"가 아니라 **VM·디스패처·월드를 받지 않는다**이다 — 세션을 거쳐 받아도 같은 위반이다. 검사: ① `presentation/editor/**`가 `ProgramInterpreter`·`CommandDispatcher`·`BoardSimulation`·`ProgramWorldPort`를 참조(클래스 이름·경로) → 위반 ② **(C6-7)** `presentation/editor/**`·`presentation/hud/**`가 세션의 월드 포트를 받는 호출(**`get_world`** — 메서드 이름 기준, R-19와 같은 잡는 법: `.get_world(` 호출·괄호 없는 참조·이름 문자열) → 위반. v0.9.8까지는 ①만 있어, 편집기 화면이 `session.get_world()`로 월드 포트를 받아 `snapshot()`·`evaluate_goals()`를 직접 부르는 우회(이름 없이 — 목표 칩이 시뮬레이션 기준이라 보코가 닿기 전 1/1, R-α A3)를 잡지 못했다. 화면의 목표 진행·박자는 `ExecutionDebugger.get_goal_status()`·`StepInfo`·`StageSession.cloud_params()`로 읽는다. **② 규칙과 검사기 견본은 P3-K가 P3-J(화면) 병합 뒤 켠다** — 화면이 호출을 모두 없애기 전에 켜면 CI가 깨진다. **(v0.9.10) 켰다**: `forbidden_calls_from` `res://presentation/editor/`·`res://presentation/hud/` 항목(`rule: "R-14"`, `methods: ["get_world"]`) + 견본 `tests/fixtures/layer_check/lc_t16_world/`(TEST_PLAN LC-T16 같은 ID 안 — 위반 4 · 통과: 디버거·세션 질의, `get_world_3d()` 같은 다른 이름, `presentation/puzzle/`). 켠 때 실제 프로젝트 위반 0(P3-J가 호출을 모두 없앴다). `presentation/puzzle/**`(PuzzleStage — 3D 보드를 세션 월드에서 만든다)는 ② 대상이 아니다. **R-15** `core/application/module/**`·`core/infrastructure/module/**`에서 `Expression`·`str_to_var`·`bytes_to_var_with_objects`, 또는 둘째 인수가 `true`인 `JSON.to_native(` → 위반(MODULE_SYSTEM AP-2). R-14 ①과 R-15는 `forbidden_by_path`로, R-14 ②는 `forbidden_calls_from`(`rule: "R-14"`)으로 적는다(v0.9.10).
10. `module_scripts` 계층의 허용 식별자 목록은 `module_script_rules.json`(Core 데이터, §5.12.3)을 읽는다 — 부팅 검증·`ModuleScriptLoader`·CLI·이 검사기가 **같은 파일**을 쓴다.
11. 위반마다 `LAYER_VIOLATION <file>:<line> <from>-><to> <rule> <symbol>` 한 줄, 끝에 표식 줄, `quit(0 | 1)`.

**검사기 자체 검증**: `tests/fixtures/layer_check/`(`.gdignore`로 Godot 가져오기 제외 → 일부러 틀린 `.gd`가 프로젝트를 오염시키지 않음)에 규칙마다 위반 예와 통과 예를 두고(R-14·R-15 견본 쌍 포함 — TEST_PLAN AP-TP-4가 제안한 LC-T16, 등록은 TEST_PLAN), 검사기를 `--root res://tests/fixtures/layer_check/` 로 돌려 기대 위반 목록과 대조한다. 검사기는 파일을 `FileAccess`로 직접 읽으므로 gdignore된 폴더도 읽을 수 있다(개발 환경 한정). 단 `.tscn`/`.tres` `ext_resource`는 엔진이 아는 파일이면 언제나 엔진 출력(`get_dependencies()`)으로 판정하고, 텍스트 흉내는 엔진이 모르는 견본에만 쓴다(알고리즘 4, v0.7) — 엔진 출력 경로는 견본을 **임시 프로젝트**에 복사해 `--import` 뒤 검사기를 하위 프로세스로 돌려 확인하고(본 프로젝트에 틀린 견본을 가져오지 않는다 — MODULE_SYSTEM MT-194와 같은 방식), 같은 견본의 텍스트 흉내 판정과 결과가 같은지 대조한다(LC-T31).

**한계(정직하게)**: 문자열을 조립해 만든 경로(`load("res://" + x)`)나 `Variant`를 통한 동적 호출(`obj.call("m")`)은 정적으로 잡지 못한다(v0.9.3: R-18·R-19의 금지 이름은 **문자열 리터럴로 적혀도** 잡는다 — 조립한 이름 `"save_" + "now"`만 남는다, C-4). 그래서 core에서는 `load`·`preload`·`ResourceLoader.*`의 첫 인수가 문자열 리터럴이 아닌 경우(변수·조립)를 **R-11로 금지**(infrastructure의 ResourceManager·ResModuleSource·GodotModuleProbe만 `exceptions`에 등록 — 그 밖에 CoreDataLoader는 `ResourceLoader.list_directory` 한 기호만, v0.8 D-042)하고, 리뷰 체크리스트에 동적 호출을 넣는다. v0.4까지 적지 않았던 우회 셋 — 상대 경로·`uid://`·`Engine.get_main_loop()`/`"/root/App"` 문자열(R3-E3 실측) — 은 v0.5의 R-1 경로 풀기·R-3 보강·R-4 허용 목록이 막는다. **v0.5가 놓친 넷째 — `.tscn`/`.tres` `ext_resource`의 uid가 path보다 우선하는 것(R3-E4·E5, G-14)과 복사로 겹친 uid(G-15) — 는 v0.6의 알고리즘 2(`uid-duplicate`)·4(uid를 먼저 푼 대상, `uid-mismatch`·`uid-unresolved`, R-7 모듈 밖 대상)가 막는다**(LC-T28·T29). **v0.6이 남긴 다섯째 — 손으로 쓴 `ext_resource` 글자 변형(`path` 칸의 `uid://`·상대 path·공백·여러 줄·같은 칸 2개, V1-E1 #3~#8)과 어느 접두에도 없는 대상의 기본 허용 — 은 v0.7의 알고리즘 4(엔진 출력 기준·`target-unknown` 기본 거부)가 막는다**(LC-T31, ARCH_REVIEW AR3-201). 검사기 자체 검증 견본(`tests/fixtures/layer_check/`)에 이 셋과 R-16 접두·R-18·R-19·App 예외의 위반/통과 쌍을 더한다(TEST_PLAN LC-T — G2·B5에 등록 요청).

---

## 3. 컴포넌트 매핑 (원문 §4.1 전부)

형태: **RC** = `RefCounted`(AppServices가 소유, Autoload 아님), **Node** = 씬 트리 노드, **AL** = Autoload. Phase = 처음 만드는 Phase(원문 §13). REQ = PRD §0.2 ID.

### 3.1 BoKo Core (원문 §4.1-A, 13개)

| 원문 컴포넌트 | REQ | 계층 | 파일 | 형태 | 책임(한 줄) | Phase |
|---|---|---|---|---|---|---|
| GameManager | REQ-ARCH-012, REQ-MODE-904 | application | `core/application/game/game_manager.gd` | RC | 게임 흐름 상태 기계(BOOT → MAIN_MENU → WORLD_MAP → HUB → PUZZLE → RESULT, 겹침: PAUSED·SETTINGS) 와 유스케이스 조율. 화면 전환은 `route_requested(route: Route)` 신호로 **요청만** 한다 | P1 |
| SceneManager | REQ-ARCH-013 | presentation | `presentation/app/scene_manager.gd` | Node(Main 자식) | `route_requested`를 구독해 콘텐츠 씬 교체·전환 연출·비동기 로딩(로딩 세대 토큰), 이전 씬 해제(노드 잔존 0), 씬 루트에 `setup(services, args)` 주입. 메뉴 배경·월드맵·허브는 `ContentRoot`에, **퍼즐 씬은 CodingEditorScreen의 `get_3d_host()`(SubViewport) 안에** 인스턴스한다(D-037, §7) | P1 |
| WorldManager | REQ-ARCH-014 | application | `core/application/world/world_manager.gd` | RC | WorldRegistry 조회, 월드 카드 목록(잠금·별 합·완료), 월드 진입 가능 판정 | P1(골격)·P4 |
| StageManager | REQ-ARCH-015, REQ-PROG-020 | application | `core/application/stage/stage_manager.gd` | RC | 스테이지 세션 열기(StageDefinition → BoardSimulation·ExecutionController 조립, 초안 복원), 결과 평가 → 보상 → 진행 갱신 → 저장, 힌트 단계 제공, 세션 닫기(초안 저장) | P1(골격)·P3·P4 |
| PlayerController | REQ-ARCH-016, REQ-CHAR-013 | presentation | `presentation/explore/player_controller.gd` | Node(`CharacterBody3D`) | 탐험 모드 물리 이동(걷기·달리기·회전·점프), 상호작용 영역 감지, CharacterRig 구동. 퍼즐 모드에는 존재하지 않음(허브 해제, REQ-MODE-902). 원문 §12 `core/player` → presentation(§10.3) | P2 |
| CameraController | REQ-ARCH-017, REQ-CHAR-014 | presentation | `presentation/camera/camera_controller.gd` | Node(`Node3D`+`Camera3D`) | 탐험 추적 카메라(충돌 회피), 퍼즐 보드 카메라 프리셋, 모드 전환 보간 | P2 |
| InputManager | REQ-ARCH-018, REQ-UI-901 | presentation | `presentation/input/input_manager.gd` | Node(Main 자식) | InputMap 액션 → 의도(이동 벡터·달리기·점프·상호작용·일시정지·뒤로) 변환, 입력 문맥 스택(EXPLORE/PUZZLE/UI_MODAL)으로 겹침 차단. 액션·키 표 정본 = **ADR-0026**, API = §5.15 | P2 |
| AudioManager | REQ-ARCH-019 | presentation | `presentation/audio/audio_manager.gd` | Node(Main 자식) | 버스 음량(설정), 음악 교차 페이드, 효과음 풀(동시 8개), SimulationEvent·UI 이벤트 → 효과음 | P2·P6 |
| UIManager | REQ-ARCH-020, REQ-UI-020 | presentation | `presentation/ui/ui_manager.gd` | Node(`Main/UIRoot`) | 화면 스택(push/pop/replace), 모달·토스트, 포커스, 큰 터치 타깃 테마(D-016). **UI 배율**: 루트 `Window.content_scale_factor` = 자동 배율 `clamp(1 / min(창W/1920, 창H/1080), 1.0, 1.5)`(설정 `display.ui_scale_auto`, 기본), 수동이면 `max(자동 배율, display.ui_scale)`(수동 1.0~1.5 — 하한 1.0, 자동보다 작게 못 함). 그래서 지원 해상도(≥ 1280×720)에서 64 px(1080p 기준 논리 px) 버튼이 실제로도 64 px 이상이다(D-036). 창 크기·배율·글자 크기가 바뀌면 다시 계산하고 **레이아웃 모드**(Regular: 논리 ≥ 1760×900 / Compact)를 화면들에 통지(`layout_mode_changed(mode)` 신호, UI_UX_SPEC §4.2, ADR-0020) | P1 |
| SaveManager | REQ-ARCH-021, REQ-SAVE-001~011·901·902 | application | `core/application/save/save_manager.gd` | RC | SaveData 읽기(복구 순서)·마이그레이션·검증·쓰기(디바운스·원자적, SaveStoragePort), 읽기 전용 모드 | P1 |
| LocalizationManager | REQ-ARCH-022, REQ-L10N-001~005·901·902 | application | `core/application/localization/localization_manager.gd` | RC | Core·모듈 카탈로그 읽기·검증·등록(TranslationPort), 로케일 전환, `locale_changed` 이벤트 | P1 |
| ResourceManager | REQ-ARCH-023, REQ-PERF-005·008 | infrastructure | `core/infrastructure/resource/resource_manager.gd` | RC(`AssetLoaderPort` 구현) | 범위별 캐시(core / world:<id> / stage), 스레드 로딩·폴링, 월드 전환 시 해제, AssetRef·Core 자산 키 해석 | P1 |
| EventManager | REQ-ARCH-024 | application | `core/application/event/event_manager.gd` | RC | 타입 지정 시그널을 가진 이벤트 버스 — 교차 관심사 알림 전용(§4.4, ADR-0009). 씬 해제 뒤 남은 구독 0 | P1 |

### 3.2 Coding Engine (원문 §4.1-B, 9개) — 블록 UI / 실행 엔진 / 3D 캐릭터 분리 (REQ-ARCH-025·026)

| 원문 컴포넌트 | REQ | 계층 | 파일 | 형태 | 책임 | Phase |
|---|---|---|---|---|---|---|
| BlockRegistry | REQ-BLOCK-037·038 | domain | `core/domain/coding/block_registry.gd` | RC | BlockDefinition 등록·조회·연결 규칙 질의 `can_place(block_id, parent_block_id, slot) -> PlacementCheck`·`can_place_in_input(block_id, parent_block_id, input_name)`(슬롯 이름이 블록마다 겹쳐 부모가 필요 — CODING_ENGINE §2.2), 팔레트 항목 계산 `build_palette()` | P3 |
| BlockDefinition | REQ-BLOCK-027~036·039 | domain | `core/domain/coding/block_definition.gd` | RC(값 객체) | 블록 메타데이터 10속성(DATA_MODEL §4) | P3 |
| BlockEditor | REQ-BLOCK-002·003·040 | presentation | `presentation/editor/block_editor.gd` (+ `palette_view.gd`, `program_area_view.gd`, `block_view.gd`) | Node(`Control`) | 팔레트·프로그램 영역·드래그/탭으로 추가(D-018 방식 A), 편집 연산을 ProgramModel에 위임, 실행 강조·순서 번호 표시. **실행 엔진을 직접 부르지 않는다**(ExecutionController만) | P3 |
| ProgramModel | REQ-EXEC-001·902 | domain | `core/domain/coding/program_model.gd` (+ `program_node.gd`) | RC | AST 보관, 편집 연산(insert/move/remove/set_param + 되돌리기 스택), `node_id` 할당, 직렬화, 블록 수 계산 | P3 |
| ProgramValidator | REQ-EXEC-002 | domain | `core/domain/coding/program_validator.gd` | RC | 구조·문맥·타입·팔레트·한도 검증 → `Array[ValidationIssue]` | P3 |
| ProgramInterpreter | REQ-EXEC-003·903 | domain | `core/domain/coding/program_interpreter.gd` | RC | 명시적 스택 VM(D-007): `step()`·`resume()`, 감지는 `ProgramWorldPort.sense()`, 명령은 `StepResult`로 내보냄 | P3 |
| ExecutionController | REQ-EXEC-004·009·011~013·019~022 | application | `core/application/coding/execution_controller.gd` (+ `execution_session.gd`, `run_options.gd`) | RC | Run·Step·Pause·Stop·Reset·Restart·Close 상태 기계(CODING_ENGINE §6 — IDLE·RUNNING·STEPPING·WAITING_PRESENTATION·PAUSED·ENDING·SUCCEEDED·FAILED·STOPPED·CLOSED), **실행 세대 번호**, 프레임 예산 `tick()`, 1배속 환산 시간 한도(ClockPort), 중간 목표 확인(`repeat_forever`·`on_goals_met`, D-027), RunReport 작성 | P3 |
| ExecutionDebugger | REQ-EXEC-005·014~017 | application | `core/application/coding/execution_debugger.gd` | RC | 현재 블록·실행 순서 추적(TraceEntry), 감지 근거, 실패·경고 설명 모델(FailureInfo → 화면용 `FailureExplanation`) | P3 |
| CommandDispatcher | REQ-EXEC-006·010 | application | `core/application/coding/command_dispatcher.gd` | RC | Command → `ProgramWorldPort.apply_command()`(즉시, 결정적) → `CommandPresenterPort.present()` → 완료 대기 → 세대 확인 후 `command_completed`. 표현 포트의 **유일한 사용자** — 컨트롤러의 `present_outcome`·`cancel`·`sync_to`·`set_speed`도 디스패처를 거친다(CODING_ENGINE AMP-8) | P3 |

원문 흐름(§4.1-B, REQ-EXEC-007)과의 대응:

| 원문 단계 | BoKo 구현 |
|---|---|
| Block Editor | `BlockEditor`(presentation) |
| Program Model | `ProgramModel`(domain) — 실행 시작 때 **깊은 복사본**을 실행에 넘긴다(실행 중 편집이 VM을 망가뜨리지 않게) |
| Program Validator | `ProgramValidator`(domain) — 오류가 있으면 인터프리터에 도달하지 않는다 |
| Program Interpreter | `ProgramInterpreter`(domain) |
| Command Dispatcher | `CommandDispatcher`(application) — D-005대로 "시뮬레이션에 적용 → 이벤트를 표현 계층에 넘기고 완료 대기" |
| 3D Character Controller | `BoardSimulation`(domain, 결과 결정) + `BoardPresenter`/`ActorView`/`CharacterRig`(presentation, 결과를 애니메이션으로 따라감) |

원문 목록에 없지만 이 흐름에 필요한 구성 요소:

| 구성 요소 | REQ | 계층 | 파일 | 책임 |
|---|---|---|---|---|
| BoardSimulation | REQ-EXEC-901 | domain | `core/domain/board/board_simulation.gd` | `ProgramWorldPort` 실구현. 보드 상태·전역 `tick`(D-031)·명령 적용·감지·목표 상태(D-005), 무한 반복 감지 열쇠 `state_key()` |
| MechanicRegistry | REQ-MOD-902 | domain | `core/domain/board/mechanic_registry.gd` | 타일·오브젝트 규칙 표(DATA_MODEL §6 — 18종) |
| TimedPlatformRule | REQ-BLOCK-009 | domain | `core/domain/board/rules/timed_platform_rule.gd` | 구름 발판 판정 순수 정적 함수(`is_solid(params, tick)`) — BoardSimulation과 화면 박자 표시가 같이 쓴다(DATA_MODEL §6.3 TP-8, UI_UX_SPEC §6.15) |
| HeadlessRunner | REQ-ARCH-007, REQ-TEST-902 | **application** | `core/application/coding/headless_runner.gd` | `_init(blocks: BlockRegistry, mechanics: MechanicRegistry)`(v0.9.5 — Queen D-056 C-7. 상속할 수 있다: 테스트 대역은 상속 — MODULE_SYSTEM MT-119) · `run(stage: StageDefinition, program: ProgramModel, limits: ExecutionLimits) -> RunReport` — 실제 화면과 **같은** ExecutionController·VM·CommandDispatcher·BoardSimulation 경로를 `InstantPresenter` + `VirtualClock`으로 끝까지 돌린다(CODING_ENGINE §6.7, MODULE_SYSTEM §3.7). 기준 해답 자동 검증(D-021)·CLI 검증기·단위 테스트. ExecutionController(application)를 조립하므로 domain에 둘 수 없다 |
| InstantPresenter · VirtualClock | REQ-ARCH-007 | application | `core/application/coding/instant_presenter.gd`, `virtual_clock.gd` | **제품 코드**(테스트 전용 아님 — CLI 검증기·StageSolutionChecker가 `tests/support/`를 쓸 수 없다). `InstantPresenter` = `CommandPresenterPort` 구현, `present()` 안에서 바로 완료 신호. `VirtualClock` = `ClockPort` 구현(OS 시간 없음). **시계 진행(v0.5, AR3-009 — 정본 CODING_ENGINE §6.12·§7.3 LIM-T6~T8)**: ① HeadlessRunner가 `ExecutionController.tick()` 루프마다 `advance(100)`(30 FPS 한 프레임 × 최고 속도 3.0 — 명령 없는 계산 프레임의 화면 쪽 상한) ② `InstantPresenter`가 `present()`마다 완료 신호 직전에 **명목 1배속 표현 시간**(LIM-T6 표)만큼 `advance`. 시간 출처는 `ClockPort` 하나다(`tick(delta)`의 인수는 시간원이 아니다). 그래서 headless의 1배속 환산 누적 ≥ 같은 프로그램의 화면 누적이고, 기준 해답이 headless에서 `time_limit` 없이 성공하면 게임에서도 `time_limit`으로 실패하지 않는다(LIM-T8). v0.4의 "루프마다 `advance(16)`"은 한 `tick()`에 명령 수십 개가 지나가도 16 ms만 흘러 이 보증이 없었다. 시간 한도까지 결정적. 테스트의 `FakeClock`(§4.5)과 같은 동작이며 위치만 제품 코드 |
| StageEvaluator · StarRater · AttemptFacts | REQ-PROG-005·011~016·020·901·902 | domain | `core/domain/stage/stage_evaluator.gd`, `star_rater.gd`, `attempt_facts.gd` | 목표 판정 → StageResult, 별점(DATA_MODEL §7.7). v0.9.5(Queen D-056 C-5): 평가 입력은 domain 값 객체 `AttemptFacts`(만드는 곳 = application의 `AttemptInfo.to_facts()` — domain → application 금지, §2) — 시그니처 §5.14.5. C-6: P3 = StageEvaluator + 실제 StageResult, StarRater의 별 계산은 P4(ST-T) |
| BoardPresenter · BoardPresenterAdapter · ActorView · BoardView | REQ-EXEC-010 | presentation | `presentation/puzzle/*.gd` | 보드 3D(타일 MultiMesh), 이벤트 → 애니메이션, `CommandPresenterPort` 어댑터(§5.3) |

### 3.3 World Module System (원문 §4.1-C, 10요소)

| 원문 요소 | REQ | 데이터(정본: DATA_MODEL) | 코드(계층·파일) |
|---|---|---|---|
| World Manifest | REQ-MOD-003·025~035 | `manifest.json` (DM §9) | `ModuleManifest` (domain/module) |
| World Metadata | REQ-MOD-004 | `world.json` (DM §8) | `WorldDefinition` (domain/module) |
| Stage Definitions | REQ-MOD-005 | `stages/<local_id>.json` (DM §7) | `StageDefinition` (domain/stage) |
| Stage Scenes | REQ-MOD-006 | 모듈 `presentation.backdrop_scene`(스크립트 없는 장식 씬) + Core 공용 퍼즐 씬 | `presentation/puzzle/puzzle_stage.tscn` — 보드는 데이터로 절차 생성 |
| NPC Definitions | REQ-MOD-007 | `world.json npcs[]` (DM §8.3) | `NpcDefinition` (domain/module), `NpcView` (presentation/explore) |
| Mission Definitions | REQ-MOD-008 | `world.json missions[]` (DM §8.3) | `MissionDefinition` (domain/module), `MissionService` (application/stage) |
| Rewards | REQ-MOD-009 | 스테이지·미션·월드 `rewards` (DM §7.10, §8) | `RewardCalculator` (domain/progression), `ProgressionService` (application/progression) |
| Learning Objectives | REQ-MOD-010, REQ-PROG-022 | `world.json learning_objectives[]` (DM §8.5) | `LearningObjective` (domain/module), Learning Guide 화면 |
| World Assets | REQ-MOD-011 | `modules/<id>/assets/**` | AssetRef 해석: `ResourceManager` |
| Optional Scripts | REQ-MOD-012·044 | manifest `scripts` + `modules/<id>/scripts/*.gd` (DATA_MODEL §9.5, D-008 개정) | **builtin만**, 검증(S-1~S-9) 통과 시 `ModuleScriptLoader`(presentation/hook_host)가 Script Hook으로 생성 → Core가 훅 메서드만 호출하고 파사드만 넘김(§5.12). external은 로드조차 안 함 |

모듈 장치:

| 구성 요소 | REQ | 계층 | 파일 | 책임 |
|---|---|---|---|---|
| ModuleSourcePort | REQ-MOD-045 | application/ports | `core/application/ports/module_source_port.gd` | 모듈 파일 읽기 추상화(§5.5) |
| ResModuleSource | REQ-MOD-904 | infrastructure | `core/infrastructure/module/res_module_source.gd` | `res://modules/*` (trust `builtin`). 나열은 `ResourceLoader.list_directory()`(A1 실측). 향후 `UserModuleSource`(`user://modules`, `external`) |
| SceneInspector | REQ-MOD-038 | infrastructure | `core/infrastructure/module/scene_inspector.gd` | 씬 안 노드 이름·스크립트 참조 확인 — **로드 없이**: `ResourceLoader.get_dependencies()`(외부 스크립트 의존) + 텍스트 검사(내장 `GDScript`·`script = `). 로드가 필요한 마커 검사는 `ModuleProbePort`(§5.13) |
| ModuleProbePort · GodotModuleProbe | REQ-MOD-038·044 | application/ports · infrastructure | `core/application/ports/module_probe_port.gd`, `core/infrastructure/module/godot_module_probe.gd` | FULL(CLI·CI)·런타임의 **로드 검사**(씬 `SceneState` 노드 경로·타입, builtin 스크립트 `get_base_script()` 사슬 = `module_script_rules.json` `hook_bases` 경로 문자열 비교·`is_abstract()`·`can_instantiate()`). 호출자가 보안 검사 통과 + builtin을 보장해야 하며 external 경로면 즉시 거부(MODULE_SYSTEM §5.2). 경로로 비교하므로 infrastructure가 presentation 클래스를 참조하지 않는다 |
| ModuleScriptLoader | REQ-MOD-012·043·044 | presentation | `presentation/hook_host/module_script_loader.gd` (훅 타입이 presentation에 있으므로 여기 — infrastructure에 두면 계층 위반) | 훅 **첫 생성 때** builtin 선언 스크립트만 `load()` → `is_abstract()`·상속 사슬·`can_instantiate()` 검사(S-5·S-6) → 훅 인스턴스. 실패 = 그 훅만 끄고 `HOOK_LOAD_FAILED` 보고(격리 아님). external 경로는 호출 자체가 막혀 있음 |
| ModuleService | REQ-MOD-022·023·046·904·905 | application | `core/application/module/module_service.gd` | 발견 → 검증(BOOT 프로필) → 의존성 해석 → 등록 → 보고(D-009) |
| ModuleValidator | REQ-MOD-036~042 | application | `core/application/module/module_validator.gd` | 원문 §7 검증 7항목 + 보안(씬 실행 데이터·uid 우선 포함)·어휘·로케일·크기(MODULE_SYSTEM §3, 코드 157 — v0.6), 프로필 BOOT/FULL(`ValidationOptions`). 파일 존재는 포트로, 순수 스키마 규칙은 `core/domain/module/schema/*`. 어휘 검사(`StrictJsonScanner`)는 D-034 표대로 |
| StageSolutionChecker | REQ-WORLD-903, REQ-TEST-902 | application | `core/application/module/stage_solution_checker.gd` | FULL 전용: 기준 해답마다 `ExecutionLimits.merge` → `ProgramValidator` → `HeadlessRunner.run()` → `StageEvaluator`·`StarRater` → `expect` 대조 + 결정성(2회 실행 `to_dict()` 비교) |
| WorldRegistry | REQ-MOD-023, REQ-ARCH-014 | domain | `core/domain/module/world_registry.gd` | 등록된 월드·스테이지·미션 조회(원문 §7 "World Registry에 등록") |
| DependencyResolver | REQ-MOD-040 | domain | `core/domain/module/dependency_resolver.gd` | 위상 정렬·순환 감지·실패 전파 |
| module_validator CLI | REQ-MOD-016·047·048 | tools | `tools/module_validator/validate_modules.gd` | 같은 ModuleValidator를 headless로 실행(원문 §6 "월드별 독립 실행 및 콘텐츠 검증"). tools 전용 `RawDirModuleSource`(원본 트리 나열) |

MODULE_SYSTEM §5가 정한 그 밖의 클래스(계층은 위 표의 규칙대로): `ModuleRecord`·`ModuleIssue`·`ValidationOptions`·`ModuleServiceOptions`·`ModuleReportSink`(application/module — 실구현 `FileModuleReportSink`는 infrastructure/module, v0.9), `ModuleCandidate`·`ResolutionPlan`(domain/module — v0.9 정정: domain `DependencyResolver`의 시그니처가 쓰므로 application에 두면 R-2 위반이던 내부 모순, P1-D N-D02), `StrictJsonScanner`·`LexIssue`·`SchemaIssue`(v0.9 — `ResolutionPlan.issues`·스키마 parse의 domain 문제 값)·`SchemaReader`·`ScriptSourceScanner`(domain/module/schema — 파일·엔진 API 없이 텍스트만 본다), `RegisteredWorld`·`WorldFilter`(domain/module), `UnlockEvaluator`·`UnlockContext`·`UnlockStatus`(domain/progression), `WorldCard`(application/world 읽기 모델 — 필드는 MODULE_SYSTEM §5.5).

### 3.4 UI System (원문 §4.1-D, 10개 화면) — 모두 presentation, 화면마다 `setup(services: AppServices, args: Dictionary)` 를 가진다

| 원문 화면 | REQ | 씬 | 데이터 출처(application 읽기 모델) | 비고 |
|---|---|---|---|---|
| Main Menu | REQ-UI-001 | `presentation/menus/main_menu/main_menu_screen.tscn` | `GameManager.has_save()` | 시작·이어하기·설정·나가기 |
| World Selection | REQ-UI-002 | `presentation/menus/world_map/world_map_screen.tscn` | `WorldManager.list_world_cards() -> Array[WorldCard]` | 섬 전경형 월드맵(D-015) |
| Stage Selection | REQ-UI-003 | `presentation/menus/stage_select/stage_select_screen.tscn` | `StageManager.list_stage_cards(world_id) -> Array[StageCard]` | 월드맵·허브 미션 게시판에서 진입 |
| Coding Editor | REQ-UI-004·018·019·021 | `presentation/editor/coding_editor_screen.tscn` | `StageSession`(StageManager) | BlockEditor + ControlBar(Run/Step/Stop/Reset/Hint, Restart) + 3D 뷰 영역(원문 §9.2) |
| Mission Panel | REQ-UI-005 | `presentation/hud/mission_panel.tscn` | `MissionService.get_offer(npc_id)`, 스테이지 목표 요약 | 탐험·퍼즐 공용 |
| Character Status | REQ-UI-006, REQ-PROG-008 | `presentation/menus/character_status/character_status_screen.tscn` | `ProgressionService.get_profile_summary()` | XP·레벨·코인·꾸미기 |
| Reward Screen | REQ-UI-007 | `presentation/menus/reward/reward_screen.tscn` | `RewardGrant`, `StageResult` | 별·코인·XP·새로 열린 것 |
| Settings | REQ-UI-008, REQ-SAVE-002 | `presentation/menus/settings/settings_screen.tscn` | `SettingsService` | 언어·음량·화면·접근성 |
| Pause Menu | REQ-UI-009 | `presentation/menus/pause/pause_menu.tscn` | `GameManager`(`set_overlay(PAUSED, …)`, §5.14.2 T14) | 계속·**다시 실행(Restart)**·처음 자리로(Reset)·섬으로·설정 — 버튼 목록 정본은 UI_UX_SPEC WF-10(QD-8, 용어집 Restart). §6.6 실행 중 처리 |
| Learning Guide | REQ-UI-010 | `presentation/menus/learning_guide/learning_guide_screen.tscn` | `BlockRegistry`(읽기), 학습 목표 진행 | 블록 사전·개념 설명 |

UI_UX_SPEC은 위 10개를 화면 19종(부팅·첫 실행, 보호자 공간, 공용 오버레이 등 — 와이어프레임 WF-01~WF-14)으로 세분한다. 추가 화면도 같은 규칙(presentation, `setup(services, args)`, 읽기 모델만 받음)을 따르고, 보호자 공간의 "진행 처음부터"는 `SaveManager`의 보관 후 초기화(DATA_MODEL §12.1)를 부른다.

---

## 4. Autoload 최소화 · Composition Root · 테스트 대체 (ADR-0009)

### 4.1 Autoload는 하나: `App`

| Autoload | 스크립트 | 하는 일 | 하지 않는 일 |
|---|---|---|---|
| `App` | `res://presentation/app/app.gd` (`extends Node`, `PROCESS_MODE_ALWAYS` — §7.1) | (1) Composition Root를 불러 `AppServices`를 만들고 쥔다 — presentation → composition 참조의 **유일한 명시적 예외**(§2.3·§2.4 `exceptions`, AR3-007) (2) `boot(main)` — 부팅 순서 실행(§6.1, 단일 인스턴스 잠금 결과 확인 §5.8 LK-5) (3) 디버그 빌드에서 씬 단독 실행(F6)용 `dev_services()` — v0.9.3(수정 라운드 B-04): F6 서비스의 잠금 하트비트(5 s, Main이 없으므로 App의 `_process`)와 해제(`dispose_dev_services()` — 창 닫기에서도), 잠금이 `held`면 설정·저장 I/O 0(LK-5와 같게), 저장 위치 `App.dev_save_root`(기본 `user://dev/` — 시험은 `user://test/…`로 바꿔 부른다) (4) 창 닫기 요청(`NOTIFICATION_WM_CLOSE_REQUEST`, `auto_accept_quit = false`) → `game.request_quit()`(T16 — flush 후 종료, v0.5). v0.9.3: 그 앞에 `UIManager.flush_pending()`(열린 화면이 디바운스로 기다리던 저장 — §5.15) | `_ready()`에서 **I/O를 하지 않는다**(테스트 실행 때 Autoload가 떠도 아무 파일도 건드리지 않게). 게임 규칙·화면 로직 없음 |

**App 공개 보조(v0.9.3 — P1-E 구현 계약 더하기, 수정 목록 F-19 · Queen Q-E3·Q-E4)**: `boot(main: Node, services: AppServices = null, profile: StringName = &"")` — `services`를 주면(테스트 `TestServices`) 조립을 건너뛴다(v0.9.4 — P2 수정 라운드 B-04·Queen E-6: 이때 **셸 프로필** = `profile`, 기본 `test` — 시험이 release·debug·bench 셸 조립을 볼 때만 준다. 제품 경로(services 없음)는 이 실행 파일의 빌드 프로필 = `CompositionRoot.build_profile()`이고 `profile` 인수를 무시한다), 두 번째 호출은 무시 + WARN · `shutdown()` — 테스트 조립 해제(셸 구독 끊기 → 트리 일시정지 해제 → `AppServices.dispose()`. 제품 경로는 부르지 않는다 — 앱 종료가 객체를 버린다) · `get_services()` · `get_boot_outcome()`(`&""`·`&"started"`·`&"held"`·`&"failed"`) · `dev_services()`·`dispose_dev_services()`. **디버그 빌드 전용 개발 인수**(App 몫 — `PlatformPort.get_user_args()`, 릴리스 = 무시 + WARN `dev_args_ignored`): `--auto-quit=<초>`(그 시간 뒤 T16 — 다중 인스턴스 하네스 IT-SL-11·12) · `--ui-tour --out=<폴더>`(P1 화면 순회 스크린샷 뒤 T16 — TEST_PLAN W2 `ui_tour`의 P1 최소판) · `--save-probe`(수정 라운드 B-10 — 정상 부팅 직후와 `--auto-quit`의 T16 직전에 `save_now` 1번씩 + INFO 표식, presentation/app이라 R-19 예외 안) · **v0.9.13(Queen D-084 CR-G4 — P4-G N-G13)** `--dev-solve[=quit]`(퍼즐 화면이 열리면 그 스테이지의 첫 ★3 기준 해답을 편집 연산으로 넣고 화면의 실행 단추를 누른다 — 제품 길 그대로, `=quit`이면 결과 연출이 끝난 뒤 T16. INFO 표식 `dev solve` — 개발용 월드 런처·kill 하네스 IT-SL-10). 조립 인수(`--only-module=`·`--no-deps`·`--start=`·`--dev-save`·`--unlock-all`·`--module-root=` — MODULE_SYSTEM §8.1)는 CompositionRoot가 잠금보다 먼저 읽는다(§4.2). v0.9.13(P4-I2 N-I2-07): `--module-root=`를 여러 번 주면 그 루트들을 차례대로 읽는다(디버그 빌드만 — 자동 대리 점검이 모험섬 + 견본 둘째 섬으로 돈다). `--unlock-all`(디버그 빌드 ∧ 개발 저장에서만 — P4-G N-G11)은 GameManager가 `world_locked`만, StageManager가 `stage_locked`만 통과시킨다(카드·화면 표시는 그대로 — §5.14.2 `dev_unlock_active`·§5.14.5 `allow_locked`). **v0.9.19(Queen D-116 CR-I0-2 — P6-I0 구현 기록)**: ① `stop_sound_then(done: Callable)` — 끝내기(T16의 마지막 `request_quit`) 앞 소리 정리: 실제 소리 출력이 있으면 AudioManager `stop_all_sound()` → 실시간 0.15 s(`QUIT_SOUND_SETTLE_SEC` — 일시정지·시간 배율 무시) 뒤 `done`, 출력이 없거나(Dummy 드라이버) 셸이 없으면 바로 `done`(재생 중에 프로세스가 끝나 엔진 종료 경고가 남지 않게 — N-SN-16). 공개 = 시험이 `done` 대신 기록 Callable을 넣어 차례를 본다 ② 개발 인수 `--dev-edit`(디버그 빌드 — `--dev-solve`와 같은 길로 기준 해답을 편집 연산으로 넣되 **실행하지 않는다**, 초안 디바운스 저장을 탄다 · INFO 표식 `dev edit` · `--dev-solve`와 함께면 `--dev-solve`가 이긴다 — kill 하네스 초안 지점) ③ 셸이 트리에서 나갈 때(`_exit_tree`) 자기가 넣은 정적 실행기(보호자 공간 진행 지우기 `default_reset_executor`)를 거둔다 — 다음 조립·시험에 남지 않게(BUG-0066).

**셸 프로필과 디버그 도구(v0.9.4 — P2-D N-D03·N-D04·N-D15, 수정 라운드 B-04·Queen E-6·Q-C1)**: 제품 조립 설정의 `profile` = `CompositionRoot.build_profile()`(기능 태그 `bench` = `bench` · 디버그 빌드 = `debug` · 그 밖 = `release` — OS 질의는 PlatformPort `has_build_feature`·`is_debug_build`로만, presentation이 `OS.has_feature`를 직접 부르지 않는다 — §2.4 `forbidden_outside`). 셸 프로필이 `debug`·`dev_scene`·`bench`일 때만 App이 성능 오버레이(`PerfOverlay.create_if_allowed(profile)` — `presentation/app/debug/perf_overlay.gd`, PERFORMANCE_PLAN T-10)를 `DebugRoot`에 붙이고 그 표본기를 `SceneManager.set_perf_sampler()`로 넘긴다(허브 플레이어 물리 시간 `player_ms` — §5.15). **F3 처리는 한 곳 = 셸 InputManager**: 오버레이는 키를 읽지 않고(`handle_toggle_input = false`) App이 `InputManager.action_triggered(&"debug_overlay")`에 `toggle()`을 잇는다(오버레이가 직접 읽으면 트리 순서상 먼저 받는 InputManager가 처리됨으로 표시해 F3가 닿지 않는다 — P2-D 실측). 셸 InputManager의 `debug_reactions`(F3를 `action_triggered`로 낼지)도 App이 **셸 프로필로** 정한다 — 오버레이가 붙은 프로필 = 켬(릴리스 템플릿인 벤치 빌드 포함 — ADR-0026 정정 줄 "디버그·벤치 빌드"), `release`·`test` = 끔(InputManager 기본값 `OS.is_debug_build()`에 맡기지 않는다 — 시험 실행·디버그 템플릿에서도 프로필이 정한다, PB-T09가 App 조립 경로로 확인). 벤치 실행기는 측정 중에는 오버레이를 만들지 않는다(결과 파일만 — PERFORMANCE_PLAN §1.3).

- 그 밖의 원문 Core 컴포넌트는 Autoload가 **아니다**: application/domain/infrastructure 컴포넌트는 `AppServices`의 RefCounted 필드, SceneManager·UIManager·InputManager·AudioManager는 `Main` 셸 씬의 자식 노드.
- `App`을 이름으로 참조할 수 있는 곳은 **presentation뿐**이며(계층 검사 R-3), 그것도 씬 루트가 주입을 못 받았을 때의 디버그 대체 경로(§4.3)로만 쓴다. 정상 경로는 주입이다.

### 4.2 Composition Root와 `AppServices`

- `presentation/app/composition/composition_root.gd` (`class_name CompositionRoot`, RefCounted): `static func build(config: AppConfig) -> AppServices`. v0.9.13 보조(P4-G N-G04): `static func make_hook_loader() -> ModuleScriptLoader` — 허브 훅 로더(presentation 타입이라 AppServices에 담지 못한다 → App이 받아 `SceneManager.set_hook_loader`로 넘긴다). **구체 클래스(`FileSaveStorage`, `GodotTranslationAdapter` …)를 `new()` 하는 곳은 여기 하나**다. **v0.9.3(P1-E 구현 — 계약 더하기, F-19)**: 실제 시그니처 `static func build(config: AppConfig, quit_handler: Callable = Callable(), overrides: Dictionary = {}) -> AppServices` — `quit_handler` = `func(code: int)`(App이 트리 종료를 넘긴다 → `GodotPlatformAdapter`에 주입, §5.8 구현 메모), `overrides` = 테스트 조립 전용(키 = AppServices 포트 이름: `clock`·`platform`·`save_storage`·`translation`·`core_data`·`assets`·`module_sources`(Array)·`module_probe`, + `log_sinks`(Array — 주면 콘솔 싱크 대신)·`report_sink`(키가 있으면 그 값, null 포함)·`install_engine_capture`(bool)). 제품 경로(App)는 `overrides` 없이 부른다. 개발 런처 인수(MODULE_SYSTEM §8.1 — 디버그 빌드만, 릴리스 = 무시 + WARN)는 `save_root`가 잠금보다 먼저 정해져야 하므로 build 안에서 잠금 **전에** 읽는다(test 프로필은 읽지 않는다). **v0.9.4(P2-D N-D02)**: `core/data/assets/asset_keys.json`(CoreDataPort 상대 경로 `assets/asset_keys.json`)이 **없거나** 읽기·해석에 실패하면 Core 버그 → `boot_errors`(`core_data_missing`·`core_data_unreadable`·`core_data_invalid` — BOOT_ERROR). 읽은 표 하나를 ResourceManager(RM-5 — RigFactory·AudioManager가 `core.rig.*`·`core.sfx.*`·`core.mesh.*`를 푼다)와 ModuleValidator에 함께 넣는다. (v0.9.3까지의 "없으면 검증기에 null + INFO"는 파일이 P2 산출물이던 P1 동안의 규칙 — P2부터 파일이 있으므로 지움.) 보조 `static func build_profile(platform: PlatformPort = null) -> StringName`(§4.1 "셸 프로필" — 인수가 없으면 GodotPlatformAdapter로 묻는다).
- `core/application/common/app_services.gd` (`class_name AppServices`, RefCounted): 포트·서비스를 **포트 타입으로** 담는 상자. application 계층에 있으므로 infrastructure 타입을 모른다.

```gdscript
class_name AppServices
extends RefCounted
## 앱 수명 동안 하나. CompositionRoot가 채우고 App이 쥔다. 화면은 setup()으로 받는다.

# 포트 (구현은 CompositionRoot가 주입)
var clock: ClockPort
var platform: PlatformPort
var save_storage: SaveStoragePort
var module_sources: Array[ModuleSourcePort] = []
var module_probe: ModuleProbePort      # FULL·런타임 로드 검사(§5.13). 부팅 검증은 쓰지 않는다
var translation: TranslationPort
var assets: AssetLoaderPort
var core_data: CoreDataPort      # Core 소유 데이터·Core 번역 카탈로그 읽기(§5.14.8, v0.4)
var speech: SpeechPort          # v0.9.17(P6 — §5.8.1): 읽어 주기 OS 음성. null 허용 = 읽어 주기 불가(단추 숨김 — SP-1)
var logger: BokoLog             # v0.7(AR3-205): 타입 이름 `Logger`는 Godot 네이티브와 겹친다(§5.10). 필드 이름 `log`는 내장 함수 log()와 겹치므로 쓰지 않는다

# 도메인 레지스트리
var blocks: BlockRegistry
var mechanics: MechanicRegistry
var worlds: WorldRegistry
# v0.9.12(P4 척추 — Queen D-075): Core 데이터 값 객체. 조립 루트가 core/data/presentation/presets.json·core/data/modules/module_script_rules.json을
#   CoreDataLoader로 읽어 채운다(못 읽으면 빈 값 객체 + boot_errors). 보상·레벨 표(rewards.json·xp_levels.json)는 필드가 아니라 ProgressionService 생성자로(§5.14.10)
var presets: PresentationPresets         # 표현 값 이름 목록(DATA_MODEL §7.12 — 카메라 프리셋·표정·월드맵 자리·튜토리얼 대상)
var script_rules: ModuleScriptRules      # 모듈 스크립트·씬 규칙(§5.12.3 — ModuleValidator·ModuleScriptLoader·GodotModuleProbe가 같은 값)

# 애플리케이션 서비스
var events: EventManager
var settings: SettingsService
var save: SaveManager
var localization: LocalizationManager
var modules: ModuleService
var progression: ProgressionService
var missions: MissionService
var world_manager: WorldManager
var stage_manager: StageManager
var game: GameManager
# v0.9.19(Queen D-116 CR-I0-1 — P6-I0 CR-PR-4): 플레이 시간 시계(§5.14.10 P6 구현 기록 ②). 조립 = 셸. Main이 매 프레임 poll, 창 떠남 = App이 on_focus_changed, T16 앞 flush
var play_clock: PlayTimeClock

# 조립 중 Core 데이터를 못 읽은 기록(Core 버그). 비어 있지 않으면 App.boot()가 GameManager.report_boot_failure()로 BOOT_ERROR (v0.4)
var boot_errors: Array[BokoError] = []
# 단일 인스턴스 잠금 결과(v0.5, QD-13 — §5.8 LK). status == &"held"면 App.boot()는 LK-5 경로(저장·설정 I/O 0)
var instance_lock: InstanceLockResult

# v0.9.3(P1-E 구현 — 계약 더하기, F-19): 조립 해제. 정리 Callable(엔진 오류 포착기 해제·로그 파일 닫기)은 조립 루트만 넣는다
func add_disposer(disposer: Callable) -> void: ...   # dispose() 때 넣은 반대 순서로 한 번씩
func dispose() -> void: ...                          # 정리 Callable(반대 순서) → EventManager 연결 모두 끊기. 두 번 불러도 안전
func is_disposed() -> bool: ...
```

```gdscript
class_name AppConfig
extends RefCounted
var profile: StringName = &"release"   # &"release" | &"debug" | &"dev_scene" | &"test" | &"bench"
var save_root: String = "user://"       # 테스트·F6 단독 실행은 user://dev/ 등으로 분리
var module_roots: PackedStringArray = ["res://modules"]
var enable_file_log: bool = true
var random_seed: int = 0                # presentation 난수(연출 흔들림 등)의 유일한 출처. 0 = 시작 시 한 번 정함. 테스트는 고정(TEST_PLAN DT-4)
# 로그 싱크(v0.5, AR3-021 — ADR-0028 개정): profile == &"test"면 ERROR도 push_error를 부르지 않는 기록 전용 경로(MemoryLogSink)만.
#   그 밖 프로필은 ConsoleLogSink(ERROR → push_error) + FileLogSink. 싱크 구성은 CompositionRoot/TestServices가 profile로 정한다
# --- 월드 단독 실행·개발용(MODULE_SYSTEM §8.1, REQ-MOD-015) — PlatformPort.get_user_args()의 "--" 뒤 인수에서 채운다 ---
var module_filter: PackedStringArray = []        # 비면 전부. 예: ["sky_garden"] — 이 모듈만 등록
var include_filter_dependencies: bool = true     # 필터 모듈의 필수 의존 모듈도 함께 등록
var start_route: StringName = &""                # 예: &"hub" | &"stage:<stage_id>" — 메인 메뉴를 건너뜀
var dev_save: bool = false                       # true면 save_root = "user://dev/" (진짜 진행 기록을 건드리지 않음)
var dev_unlock_all: bool = false                 # 디버그 빌드에서만 효과. 릴리스 빌드는 무시하고 경고 로그
```

조립 순서(의존 순): `clock`, `platform` → **`platform.acquire_instance_lock(config.save_root)` → `instance_lock`**(v0.5 — 어떤 `user://` 쓰기보다 먼저, §5.8 LK-1. `held`면 `FileLogSink`를 만들지 않는다 — 두 번째 인스턴스는 BoKo 파일(`saves/`·`settings.json`·`logs/boko.log`·`boko.lock/`)에 아무것도 쓰지 않는다. `FileLogSink`는 첫 기록 때 파일을 연다. 스크립트보다 먼저 도는 **엔진 파일 로그는 프로젝트 설정으로 끈다**(§8·§12.1, v0.6 AR3-104 — G-16: 켜 두면 두 번째 인스턴스가 첫 인스턴스의 `godot.log`를 돌려 버린다). 그 밖 엔진의 `user://` 쓰기(창 모드 셰이더·파이프라인 캐시)는 U-AR-22) → `logger` → `save_storage`, `translation`, `assets`, `core_data`, `module_sources`, `module_probe` → `events` → `blocks`, `mechanics`(build 안에서 CoreDataLoader로 채움 — composition만 infrastructure를 안다) → `localization`, `settings`(SettingsService가 LocalizationManager에 의존), `save` → `worlds`, `modules` → `progression`, `missions`, `world_manager`, `stage_manager` → `game`. 생성자 주입만 쓰고(필드 대입은 CompositionRoot 안에서만), 서비스가 다른 서비스를 **찾아오는**(service locator) 코드는 금지.

### 4.3 씬에 서비스 넣기

1. SceneManager·UIManager가 씬을 인스턴스화한 뒤 트리에 붙이기 **전에** 루트의 `setup(services: AppServices, args: Dictionary) -> void`를 부른다.
2. 씬 루트는 받은 서비스를 자식에게 필요한 것만 다시 넘긴다(자식이 `App`을 찾지 않는다).
   - **결정(v0.5, ARCH_REVIEW AR3-014 — 사유 기록)**: v1은 화면마다 좁은 서비스 묶음 타입을 두지 않고 `setup(services: AppServices, args)`를 유지한다. 사유: 화면 19종(UI_UX_SPEC)마다 전용 입력 타입을 두면 Phase 1 계약 표면이 크게 늘고, 화면이 쓰는 서비스는 UI_UX_SPEC 화면 표가 이미 정한다. 대신 "주입된 서비스 로케이터"의 위험(화면이 GameManager 상태 기계를 건너뛰고 `stage_manager.open_stage()`·`save.save_now()`를 직접 부름)은 **계층 검사 R-19**(§2.4 — presentation이 흐름·저장 쓰기 메서드를 부르면 위반, 보호자 공간 `reset_progress`만 예외. v0.9.3 C-4: 받는 쪽 식과 무관하게 **메서드 이름 기준** — 호출·저장한 참조·이름 문자열(`call`·`callv`·`Callable(…, "m")`·`&"m"`), 조립한 이름만 리뷰)로 막는다. 화면은 ① GameManager 흐름 요청 ② 읽기 질의·읽기 모델 ③ 받은 `StageSession`·`ExecutionController`의 실행 제어 ④ `SettingsService.set_*`·`MissionService.accept`·꾸미기 구매(ProgressionService)처럼 화면 명세가 정한 명령만 부른다. 좁은 묶음은 Phase 4 화면이 늘 때 다시 본다(U-AR-18과 함께).
3. 디버그 대체: 씬을 에디터에서 단독 실행(F6)하면 `setup`이 불리지 않는다 → 씬 루트의 `_ready()`가 `_services == null`이면 **`DevSceneFallback.ensure(self)`**(`presentation/app/dev_scene_fallback.gd` — v0.9.3 수정 라운드 B-04: `/root/App` 경로는 R-3상 `presentation/app/**` 안에서만 쓸 수 있어 화면 대신 이 도우미가 App을 찾는다)를 부른다 — 디버그 빌드면 `App.dev_services()`를 받아 `setup(services, {})`(true), 아니면 false. `dev_services()`는 `AppConfig.profile = &"dev_scene"`, 저장 위치 `App.dev_save_root`(기본 `user://dev/`)로 별도 조립하고, 잠금을 잡았으면 App이 하트비트(5 s)를 돌리고 창 닫기·`dispose_dev_services()`에서 푼다(다음 F6 실행이 `held`로 거부되지 않게). 잠금이 `held`면 설정·저장 I/O 0(LK-5와 같게 — 로케일은 OS 언어). 릴리스 빌드에서는 이 경로가 오류 로그 후 (부팅된 서비스가 있으면) 메인 메뉴로 돌아간다(T12 `back_to_main_menu`).

### 4.4 EventManager(이벤트 버스) 사용 범위

| 허용(교차 관심사 알림 — 보내는 쪽이 받는 쪽을 몰라도 되는 것) | 금지(직접 호출·전용 시그널로) |
|---|---|
| `locale_changed(locale: String)` | 프로그램 실행 흐름(run/step/stop, 명령 완료) → `ExecutionController`·`CommandDispatcher` 시그널 |
| `settings_changed(section: StringName)` | 요청-응답(값을 돌려받아야 하는 것) |
| `progress_changed(change: ProgressChange)` | 화면 전환 → `GameManager.route_requested` |
| `reward_granted(grant: RewardGrant)` | 표현 완료 통지 → `CommandPresenterPort.presentation_completed` |
| `achievement_unlocked(achievement_id: StringName)` | 같은 씬 안 부모-자식 통신 |
| `module_report_ready(report: ModuleLoadReport)` | 문자열 이름으로 아무 이벤트나 보내는 범용 `emit(name, data)` |
| `save_failed(error: BokoError)` · `toast_requested(key: String, args: Dictionary)` | |

- 이벤트는 EventManager에 **타입 지정 `signal`로 선언**한 것만 존재한다. 새 이벤트는 이 표와 ADR-0009를 고치는 변경이다.
- **EV-1 — 같은 사실은 한 번만 받는다**(v0.5, ARCH_REVIEW AR3-015): EventManager로 **중계되는** 사실의 원본 서비스 신호(`SaveManager.write_failed` → `save_failed`, `LocalizationManager.locale_changed` → `locale_changed`, `SettingsService.changed` → `settings_changed`, `ModuleService.report_updated` → `module_report_ready`)는 **application 안 구독자 전용**이다 — presentation은 EventManager 쪽만 구독한다. 중계되지 않는 신호(`GameManager.state_changed`·`overlay_changed`·`route_requested`, `StageSession`·`ExecutionController`·`CommandDispatcher` 신호, `SaveManager.conflict_detected`·`read_only_changed`)는 presentation이 원본을 직접 구독한다. 그래서 두 곳을 모두 구독해 토스트·갱신을 두 번 하는 화면이 생기지 않는다(v0.9.3 수정 라운드 B-05: LK-T03이 화면마다 원본 신호 4개 — `save.write_failed`·`localization.locale_changed`·`settings.changed`·`modules.report_updated` — 의 Core 밖 구독 0을 확인한다. 조립 루트의 `events.<신호>.emit` 중계만 허용. 판별력 회귀 `test_origin_and_relay_double_subscription_is_caught`).
- 이벤트 인수는 값 객체 또는 복사본(받는 쪽이 고쳐도 보낸 쪽 상태가 바뀌지 않게).
- **구독 정리(REQ-ARCH-024 "씬 해제 뒤 남은 구독 0")**: Node는 자기 **메서드 Callable**로만 구독한다(`events.locale_changed.connect(_on_locale_changed)`) — 대상 Object가 해제되면 엔진이 연결을 끊는다. 람다 구독은 금지(람다가 붙잡은 객체가 해제돼도 연결이 남는다 — **v0.9 확인됨**(D-044 D44-6, LK-T10 Godot 4.7.2 실측): 해제 뒤 연결 수가 남는 경우 = Node 안에서 만들었지만 `self`를 쓰지 않는 람다 · 바깥에서 만든 람다가 Node를 붙잡음(이때 emit하면 `Lambda capture … was freed` 오류) · **RefCounted 안 `self` 람다**(EventManager ↔ 구독 객체가 서로 붙잡아 해제되지 않는다 — 테스트 종료 때 `ObjectDB instances were leaked`, P1-B 실측). 메서드 Callable은 0으로 돌아간다. 그래서 규칙은 Node·RefCounted 구독자 모두 **메서드 Callable만**이다. 계층 검사 정적 규칙으로 올릴지는 Phase 1 단계 3 검토 뒤 Queen이 정한다). RefCounted 구독자는 `dispose()`에서 직접 끊는다. 테스트: 씬을 열고 닫은 뒤 EventManager 모든 시그널의 `get_connections().size()`가 열기 전과 같음.

### 4.5 테스트 시 대체

| 포트 | 실물(infrastructure/presentation) | 테스트 대체(`tests/support/`) |
|---|---|---|
| `ClockPort` | `SystemClock`(게임) / `VirtualClock`(HeadlessRunner — 제품 코드, §3.2) | `FakeClock`(`advance(ms)`) |
| `SaveStoragePort` | `FileSaveStorage` | `InMemorySaveStorage`(실패 주입: `fail_next_write`) |
| `ModuleSourcePort` | `ResModuleSource` | `InMemoryModuleSource`(경로→텍스트 사전), 또는 `ResModuleSource("res://tests/fixtures/modules")` |
| `TranslationPort` | `GodotTranslationAdapter` | `FakeTranslation`(키를 그대로 돌려줌, 호출 기록) |
| `PlatformPort` | `GodotPlatformAdapter` | `FakePlatform`(OS·로케일 고정, 단일 인스턴스 잠금 결과 주입 — v0.5) |
| `AssetLoaderPort` | `ResourceManager` | `FakeAssetLoader`(즉시 성공·실패 주입) |
| `CommandPresenterPort` | `BoardPresenterAdapter`(게임) / `InstantPresenter`(HeadlessRunner — 제품 코드, 같은 호출 안 완료) | `InstantPresenter` 그대로, `RecordingPresenter`(이벤트 기록·수동 완료 — 늦은 완료·취소 시나리오) |
| `ModuleProbePort` | `GodotModuleProbe` | `FakeModuleProbe`(노드 목록·상속 결과·로드 실패 주입) |
| `CoreDataPort` | `CoreDataLoader` | `InMemoryCoreData`(경로→텍스트 사전 — 카탈로그 누락·중복 키 주입) |
| `LogSinkPort` | `FileLogSink`, `ConsoleLogSink` | `MemoryLogSink`(test 프로필의 유일한 ERROR 경로 — `push_error` 없음, §8 v0.5) |
| 전체 | `CompositionRoot.build()` | `TestServices.build(overrides: Dictionary) -> AppServices` (가짜로 채운 AppServices) |

- domain 테스트는 포트도 거의 필요 없다(`BoardSimulation`을 직접 만들고 `ProgramInterpreter`에 넘김).

**제품 대체 구현과 테스트 대역(Mock)의 구분 — 원문 §16-6, REQ-PROC-026, Queen QD-1(R2-003)**

> **한 줄 규칙**: `tests/support/`에 있고 이름이 `Fake*`·`Recording*`·`Scripted*`·`InMemory*`로 시작하면 **테스트 대역**, 그 밖은 모두 **제품 코드**다.
>
> 그래서 `InstantPresenter`·`VirtualClock`은 application 제품 코드다(모듈 검증 CLI·`StageSolutionChecker`·`HeadlessRunner`가 쓰는 headless 실행 경로) — 테스트가 써도 Mock이 아니다.

| 범주 | 위치 | 이름 규칙 | 예 | 보고서 표기 |
|---|---|---|---|---|
| 제품 대체 구현 | `core/**`(application) · `tools/**` | 역할 이름(`Instant*`·`Virtual*`·`Raw*` 허용) | `InstantPresenter`·`VirtualClock`(`core/application/coding/`), `RawDirModuleSource`(`tools/module_validator/`) | "headless 경로(InstantPresenter) 통과" vs "창 모드 실제 표현 통과"를 구분해 쓴다 |
| 테스트 대역(Mock) | `tests/support/`만 | 접두 `Fake*`·`Recording*`·`Scripted*`·`InMemory*` | `FakeClock`, `InMemorySaveStorage`, `RecordingPresenter`, `InMemoryCoreData`, `TestServices` | "IT-SM-04 통과 — InMemorySaveStorage"처럼 어떤 대역으로 통과했는지 함께 |
| 강제 | 계층 검사 R-2 — `tests` 계층 클래스를 `tests/` 밖(core·presentation·tools)이 참조하면 위반. 위 접두 클래스(`class_name`)를 `tests/support/` 밖에 만들면 **R-17** 위반(§2.4, v0.4) | | | Phase 보고서의 Mock 목록 = `tests/support/` 클래스 목록(REQ-PROC-026) |

- 테스트 프레임워크 = **GdUnit4 6.2.3**(`addons/gdUnit4/`, `report/godot/push_error=true`, CLI는 언제나 `-c`), 판정 = 엔진 밖 V1~V7(ADR-0002) + V8~V11·R 게이트(ADR-0021). 가짜 포트는 `tests/support/`에 두고 `class_name`을 붙인다(테스트는 `--import` 뒤에 돌기 때문에 해석된다).

---

## 5. 핵심 포트(인터페이스)와 공개 API — GDScript 4.7 정적 타입 시그니처

규칙:
- 포트는 `@abstract class_name … extends RefCounted` + `@abstract func`(G-1). 구현이 빠지면 파싱 오류(G-2).
- **Node 구현체는 포트를 직접 상속할 수 없다**(GDScript 단일 상속: `Node3D`이면서 `RefCounted`일 수 없음). 그래서 Node 쪽 구현은 **RefCounted 어댑터**가 Node를 감싼다(예: `BoardPresenterAdapter` → `BoardPresenter`(Node3D)). 어댑터는 `is_instance_valid()`로 Node가 사라졌는지 확인한다.
- 모든 포트 메서드는 **동기**다(`await` 없음). 시간이 걸리는 일은 "요청 → 시그널로 완료" 형태(G-3: 같은 호출 안 동기 완료도 허용).
- 실패는 예외가 아니라 반환값(`Result`, `Error`, 상태 필드)으로 알린다.

### 5.1 공통 타입 (domain/common)

```gdscript
# core/domain/common/boko_error.gd
class_name BokoError
extends RefCounted
var code: StringName            # 예: &"save_corrupt", &"manifest_missing_field"
var message: String             # 개발자용 영어 문장(로그)
var user_message_key: String    # 아이·보호자에게 보일 로컬라이즈 키(없으면 "")
var args: Dictionary            # 키 자리표시자 값
var cause: BokoError            # 원인 연결(없으면 null)
static func make(p_code: StringName, p_message: String, p_user_key: String = "", p_args: Dictionary = {}) -> BokoError: ...
func with_cause(p_cause: BokoError) -> BokoError: ...   # 보조(v0.8, D-043) — cause를 채운 자기 자신
func to_dict() -> Dictionary: ...                       # 보조(v0.8) — 로그·보고용
```

```gdscript
# core/domain/common/result.gd
class_name Result
extends RefCounted
var ok: bool
var value: Variant
var error: BokoError
var warnings: Array[BokoError] = []
static func success(p_value: Variant = null) -> Result: ...
static func failure(p_error: BokoError) -> Result: ...
# 보조(Phase 1 P1-A 추가 — 위 두 시그니처는 그대로, D-043): 줄임 표기 `failure(&"code")`는 정적 타입에서 파싱 오류라 쓰지 않는다
static func failure_code(p_code: StringName, p_message: String = "", p_user_key: String = "", p_args: Dictionary = {}) -> Result: ...
func add_warning(p_warning: BokoError) -> Result: ...      # 경고를 더한 자기 자신
func has_error_code(p_code: StringName) -> bool: ...
func to_dict() -> Dictionary: ...                         # 로그·보고용
```

`Command`, `SenseResult`, `SimulationEvent`, `CommandOutcome`, `BoardSnapshot`, `FailureInfo`, `ValidationIssue`, `RunReport`, `StageResult`의 필드는 DATA_MODEL §10이 정본이다.

### 5.2 `ProgramWorldPort` — 인터프리터·디스패처가 보는 월드 (감지·명령 적용, D-005, ADR-0004)

domain 안 포트다(인터프리터가 domain이므로 application에 둘 수 없다).

```gdscript
# core/domain/coding/ports/program_world_port.gd
@abstract
class_name ProgramWorldPort
extends RefCounted
## 퍼즐 모드 실구현 = BoardSimulation. v1 액터는 1명(boko)이라 actor 인수 없음.
## 모든 메서드는 동기·결정적(같은 상태 + 같은 입력 → 같은 출력). 시간·난수·I/O 금지.

## 감지 블록 평가. sensor ∈ {&"blocked", &"item", &"goal"} (BlockDefinition.execution.sensor)
@abstract func sense(sensor: StringName) -> SenseResult

## 단위 명령 1개를 보드에 적용하고 결과를 돌려준다(상태가 바뀐다).
@abstract func apply_command(command: Command) -> CommandOutcome

## 현재 목표 충족 상태(StageDefinition.goals 순서).
@abstract func evaluate_goals() -> Array[GoalStatus]

## 초기화·표현 동기화·테스트 비교용 상태 사진(tick 포함, DATA_MODEL §10.5).
@abstract func snapshot() -> BoardSnapshot
@abstract func restore(snapshot: BoardSnapshot) -> void

## 무한 반복 감지(endless_loop) 열쇠의 보드 부분 — 같은 문자열 ⇔ 이후 동작이 같은 보드 상태.
## = snapshot에서 tick을 빼고 (tick mod L)을 넣은 것, L = 이 보드 구름 발판 period의 최소공배수(없으면 1).
## L은 보드만 알므로 VM이 snapshot으로 대신 만들 수 없다(D-031, DATA_MODEL §6.3 TP-7, CODING_ENGINE §5.9).
## v0.5 정의(AR3-020): state_key() == canonical(snapshot().to_dict() 에서 "tick" 값만 tick mod L 로 바꾼 것)
##   canonical = 키 정렬·정수 그대로의 결정적 직렬화. **별도 직렬화 금지** — 키를 snapshot과 따로 만들지 않는다.
## v0.9.9(Queen D-065 C6-5·Q1 (a) — 정의 불변): 실구현은 상태 세대 캐시를 둔다 — 상태를 바꾸는 모든 경로에서 세대 +1,
##   같은 세대·같은 L이면 지난 문자열을 재사용(같은 직렬화의 재사용 — CODING_ENGINE §5.9 VM-E2e). 계산 = BoardSnapshot.state_key(cycle_lcm)(DATA_MODEL §10.5)
@abstract func state_key() -> String
```

- **`state_key()` 완전성 계약**(v0.5, ARCH_REVIEW AR3-020): 무한 반복 감지가 거짓 양성(정상 프로그램을 "같은 일을 끝없이 되풀이"로 끊음 — 아이에게 가장 나쁜 실패)을 내지 않으려면 열쇠가 **다음 동작을 정하는 보드 상태를 빠짐없이** 담아야 한다. 그래서 열쇠를 스냅숏에서만 만든다(위 정의). 그러면 의무가 하나로 모인다 — **`BoardSnapshot`은 다음 동작을 정하는 보드 상태 전부를 담는다**(`restore(snapshot())` 뒤 이어 실행한 결과 == 끊지 않은 결과, DATA_MODEL §10.5). BoardSimulation에 동작에 영향을 주는 필드를 더하면서 스냅숏에 빠뜨리면 restore가 틀리는 버그로 드러난다. 이를 강제하는 속성 테스트(무작위 프로그램 중간 지점에서 restore 후 계속 == 연속 실행, 그리고 `state_key()` == 정의식)는 CODING_ENGINE §13(수정자 G2) 몫이다.

- 구름 발판(D-031)의 판정 식은 `TimedPlatformRule`(domain 정적 순수 함수, §3.2)에만 있다. BoardSimulation과 presentation의 박자 표시가 같은 함수를 부른다 — presentation → domain 값 함수 호출은 §2.3이 허용하는 "읽기" 범위다.

### 5.3 `CommandPresenterPort` — 명령 결과를 3D로 보여 주기 (애니메이션 재생·완료 대기)

```gdscript
# core/application/ports/command_presenter_port.gd
@abstract
class_name CommandPresenterPort
extends RefCounted
## 실구현: presentation/puzzle/board_presenter_adapter.gd (BoardPresenter(Node3D)를 감쌈 — v0.9.6 생성자 _init(presenter: BoardPresenter), §7.2)
## 계약: present()/present_outcome() 한 번에 presentation_completed를 정확히 1회 보낸다
##       — 단, cancel(g)로 취소된 세대 g 이하의 요청은 완료 신호를 보내지 않는다.

## command_seq = -1 은 성공/실패 연출(present_outcome)의 완료.
signal presentation_completed(generation: int, command_seq: int)

@abstract func present(events: Array[SimulationEvent], generation: int, command_seq: int) -> void
@abstract func present_outcome(success: bool, failure: FailureInfo, generation: int) -> void
## 애니메이션 없이 즉시 배치(Reset·취소 후·세션 시작).
@abstract func sync_to(snapshot: BoardSnapshot) -> void
## generation 이하의 진행 중 표현을 즉시 멈춘다(트윈 kill). 완료 신호 없음.
@abstract func cancel(generation: int) -> void
## 1.0 = 기본 속도. 설정 gameplay.execution_speed.
@abstract func set_speed(multiplier: float) -> void
## 감싼 Node가 아직 유효한가(씬 전환 뒤 false).
@abstract func is_alive() -> bool
```

### 5.4 `SaveStoragePort` — 저장소 (원자적 텍스트 문서 I/O)

```gdscript
# core/application/ports/save_storage_port.gd
@abstract
class_name SaveStoragePort
extends RefCounted
## 문서 이름 → 파일: &"settings" → user://settings.json, &"slot_1" → user://saves/slot_1.json
## 정책(복구 순서·검증·마이그레이션)은 SaveManager. 이 포트는 원자적 I/O만 (ADR-0007).
enum Copy { PRIMARY, BACKUP, TEMP }
const FP_ABSENT: String = "absent"        # v0.5 — "PRIMARY가 없음"의 지문. 쓰기에 넘기면 "없을 때만 만든다"
const FP_UNCHECKED: String = "unchecked"  # v0.6(AR3-103) — 대조 생략. &"settings"에만 허용(SM-7)
const FP_UNREADABLE: String = "unreadable"  # v0.7(AR3-202) — get_fingerprint()가 있는 PRIMARY를 읽지 못함. 어떤 실제 지문과도 같지 않고 FP_ABSENT도 아니다

@abstract func read_text(doc: StringName, copy: Copy = Copy.PRIMARY) -> StorageReadResult
## tmp에 쓰기 → flush·닫기 → 다시 읽어 길이·내용 확인 → (기존 BACKUP 삭제) → 기존 PRIMARY를 BACKUP으로 → tmp를 PRIMARY로(ADR-0007 결정 2).
## v0.5(QD-13): PRIMARY를 건드리기 직전에 현재 지문을 expected_fingerprint와 비교 — 다르면 아무것도 바꾸지 않고
##   (tmp만 지움) ERR_FILE_ALREADY_IN_USE(지문 불일치 — 다른 쓰기 주체가 파일을 바꿨거나, 지금 PRIMARY를 열 수 없음(FP_UNREADABLE).
##   v0.9.3(수정 라운드 C-2): 둘을 가르는 것은 SaveManager — 쓴 뒤 get_fingerprint()가 FP_UNREADABLE이면 충돌이 아니다, §5.14.7 SM-7 ③).
##   v0.9(P1 구현): "건드리기 직전" = 2단계(다시 읽어 확인) 뒤·3단계(옛 BACKUP 삭제 — 첫 변경) 전.
## v0.6(ARCH_REVIEW AR3-103): **기본값 없음**(모든 호출이 지문을 넘긴다). 값의 뜻 —
##   "<size>:<modified_unix>:<sha256 hex>" = 지금 PRIMARY가 그 지문일 때만 쓴다 / FP_ABSENT = PRIMARY가 없을 때만 만든다 /
##   **"" = FP_ABSENT와 같다** — 빈 값이 대조를 끄지 않는다(기억한 지문을 잃었거나 읽기 전에 쓰려 해도 "있으면 덮어쓰지 않음",
##   v0.5의 `= ""` 기본값은 "대조 생략"이라 2층 방어가 바로 그 상황에서 꺼졌다) /
##   FP_UNCHECKED = 대조 생략 — doc == &"settings"일 때만. 다른 문서면 아무것도 쓰지 않고 ERR_INVALID_PARAMETER /
##   FP_UNREADABLE(v0.7) = 언제나 불일치 → 아무것도 바꾸지 않고 ERR_FILE_ALREADY_IN_USE(지문을 모르면 덮어쓰지 않는다 — 보수적)
## v0.5(AR3-012): 삭제·rename 단계가 실패하면 50 ms 간격 최대 3회 다시 시도(Windows 백신·색인기의 일시적 공유 위반). 최종 실패 = ERR_FILE_CANT_WRITE
##   — 어느 단계에서 멈춰도 PRIMARY·BACKUP·TEMP 중 하나에 직전 정상본 이상이 남는다(아래 표).
@abstract func write_text_atomic(doc: StringName, text: String, expected_fingerprint: String) -> Error
## v0.5: PRIMARY 지문 "<size>:<modified_unix>:<sha256 hex>"(없으면 "absent"). SaveManager가 읽은 때·쓴 때의 지문을 기억해 대조한다(SM-7)
## v0.7(AR3-202): 있는데 읽지 못하면 FP_UNREADABLE — ""·"absent"를 돌려주지 않는다. 기억 시점 = PRIMARY를 읽은 직후 + **성공한 쓰기마다 그 직후**
##   (load_or_create() 안의 마이그레이션·복구 쓰기 포함 — SM-7 ①②)
@abstract func get_fingerprint(doc: StringName) -> String
## v0.5: 메모리 내용을 별도 이름 <doc 줄기>.<suffix>.json(예: slot_1.conflict-<unix>.json)으로 원자적으로 쓴다. 복구 후보가 아니다(SM-8)
@abstract func write_aside(doc: StringName, suffix: String, text: String) -> Error
## 마이그레이션 직전 원본·손상 파일을 지우지 않고 다른 이름으로 보관.
## v0.9(P1 구현 이름 규칙): suffix가 ".bak"·".json"으로 끝나면 <doc 줄기>.<suffix>, 아니면 <doc 줄기>.<suffix>.json —
##   SaveManager는 "corrupt-<unix>"·"reset-<unix>"·"v<N>.premigrate.bak"을 넘긴다(DATA_MODEL §12.1 이름 그대로)
@abstract func preserve_copy(doc: StringName, from_copy: Copy, suffix: String) -> Error
@abstract func exists(doc: StringName, copy: Copy = Copy.PRIMARY) -> bool
```

**원자적 쓰기 — 단계별 실패 상태**(v0.5, AR3-012 — 구현 `FileSaveStorage`, 정본 ADR-0007 결정 2):

| 단계 | 실패하면(재시도 3 × 50 ms 뒤) | 남는 것 | 다음 읽기(복구 순서 PRIMARY → TEMP → BACKUP) |
|---|---|---|---|
| 1 tmp 쓰기·`flush()`·닫기 / 2 다시 읽어 확인 | 중단, tmp 지움 | PRIMARY(직전 정상본)·BACKUP 그대로 | PRIMARY |
| 3 옛 BACKUP 삭제 | 중단 | PRIMARY 그대로 + TEMP(새 정상본) | PRIMARY(직전) — TEMP는 다음 쓰기의 1단계가 덮는다 |
| 4 PRIMARY → BACKUP rename | 중단 | PRIMARY 그대로 + TEMP(새) | PRIMARY(직전) |
| 5 TEMP → PRIMARY rename | 중단 | PRIMARY 없음 · BACKUP(직전) · TEMP(새) | **TEMP(새)** — 손실 없음. 다음 쓰기는 PRIMARY가 없으면 4단계를 건너뛴다 — 바꿔 넣을 PRIMARY가 없으므로 3단계(옛 BACKUP 삭제)도 건너뛰어 직전 BACKUP을 남긴다(v0.9 P1 구현 — 더 보수적, SD-T27) |

- 내구성: `FileAccess.flush()` 뒤 `close()`. `flush()`가 디스크까지 내리는지(fsync)는 미확인(G-13) → **Phase 1 확인 항목 U-AR-21**. 전원이 끊겼을 때 rename만 반영되고 새 PRIMARY 내용이 비어 있으면 읽기 단계의 검증(파싱·스키마)이 실패해 TEMP → BACKUP으로 내려간다 — 그래서 보장은 "**직전 정상 저장 이상이 남는다**"이다(§14 문구 정확화).

```gdscript
# core/application/ports/storage_read_result.gd
class_name StorageReadResult
extends RefCounted
var status: StringName      # &"ok" | &"not_found" | &"too_large" | &"io_error"  — too_large = DATA_MODEL §1.5 저장 파일 4 MiB 초과(settings.json도 같은 한도, v0.9)
var text: String
var modified_unix: int
```

**구현 메모(v0.9, Phase 1 P1-B — 포트 시그니처 불변)**:
- 이름 규칙(문서 이름 → 상대 파일 이름, `<doc 줄기>.<suffix>.json`, 보관본 가족·정렬 열쇠)은 **`SaveFileNames`**(`core/application/save/save_file_names.gd`, 정적 함수만·I/O 없음) 한 곳에 둔다 — SaveManager(충돌 사본·보관본 이름을 `SaveLoadResult.preserved`·`get_conflict_copy_name()`에 낼 때)와 포트 구현 `FileSaveStorage`·대역 `InMemorySaveStorage`가 같은 규칙을 쓴다(infrastructure → application 참조 = §2.3 허용).
- `FileSaveStorage.new(root: String, sleep_ms: Callable = Callable(), max_read_bytes: int = MAX_DOC_BYTES)` — 재시도 간격 기다리기는 `OS.delay_msec`인데 `OS.*`는 platform 폴더 밖 금지(R-16)라 Callable로 받는다(빈 Callable이면 `SystemClock.delay_msec`, 테스트는 `FakeClock`의 기록 전용 함수). 실패 주입 테스트 훅 = `set_fault_injector(f: Callable)`(f(step) → Error, 단계 이름 `write_tmp`·`verify_tmp`·`delete_backup`·`primary_to_backup`·`temp_to_primary`·`aside`·`preserve` — TEST_PLAN SD-T22·T27). 제품 경로에서는 부르지 않는다. 읽기 열기(`read_text`·`get_fingerprint`, v0.9.3 수정 라운드): 있는 파일이 열리지 않으면 쓰기 단계와 같은 재시도(50 ms × 최대 3회, 같은 sleep Callable) 뒤 `io_error`·`FP_UNREADABLE` — 부팅 순간 백신이 잠깐 잡은 파일로 "저장 안 하는 실행"(§5.14.7 SM-11)이 되지 않게. 이 재시도에는 실패 주입 단계가 없다(테스트는 실제 권한으로).
- **보관본 개수 규칙**(DATA_MODEL §12.1 — `conflict` 최근 3 · `reset` 1 · `premigrate` 1, v0.9.3 Queen D-046 Q-2)은 포트 구현이 지킨다: `write_aside`·`preserve_copy`가 쓴 직후 같은 가족의 오래된 것을 지운다(`SaveFileNames.prune_victims` 공용 — `FileSaveStorage`·`InMemorySaveStorage` 같은 규칙). 포트에 나열·삭제 메서드가 없으므로 위 "정책은 SaveManager" 주석의 예외 하나다 — 개수는 정하는 쪽(DATA_MODEL)이 정본이고 SaveManager는 이름(접미)만 넘긴다. `corrupt` 가족에는 개수 규칙이 없어 지우지 않는다.

### 5.5 `ModuleSourcePort` — 모듈 파일 출처

```gdscript
# core/application/ports/module_source_port.gd
@abstract
class_name ModuleSourcePort
extends RefCounted
## builtin: ResModuleSource("res://modules"), 향후 external: UserModuleSource("user://modules")

@abstract func get_source_id() -> StringName         # &"builtin" | &"user"
@abstract func get_trust_level() -> StringName       # &"builtin" | &"external"  (D-008)
@abstract func get_root() -> String                   # 이 소스의 루트(예: "res://modules" — 끝 "/" 없이, DATA_MODEL §13 sources[].root 예와 같게) — 모듈 보고 `sources[].root`(v0.9.1, D-046 — 구현 F-04·D-048 C-6, 모듈 0개 소스도 루트를 낸다)
@abstract func list_module_dirs() -> PackedStringArray   # 예: ["res://modules/adventure_island"]
@abstract func read_text(path: String, max_bytes: int) -> TextReadResult
## 원시 파일(JSON 등 가져오기 하지 않는 파일)
@abstract func raw_file_exists(path: String) -> bool
## 가져오기된 자산(png·glb·tscn·ogg) — 내보내기 빌드에서도 맞게 ResourceLoader.exists 기반
@abstract func resource_exists(path: String) -> bool
## 디렉터리 나열. v0.9.14(Queen D-088 CR-FS1 — P4-FS RA-09): **원본 트리**(res://project.godot 있음 — 개발·CI·검증기) = 원시 나열(DirAccess — 숨김·옆 .remap 파일까지 그대로 보인다,
##   그래야 거부할 수 있다) / **내보낸 빌드** = ResourceLoader.list_directory()(원래 이름을 줌 — A1 실측, 내보낸 빌드의 .import/.remap 이름을 숨김). 옛 "DirAccess 금지"는 내보낸 빌드 몫만 남는다
@abstract func list_files(dir: String, extensions: PackedStringArray, recursive: bool) -> PackedStringArray
## 씬의 노드 이름과 스크립트 참조 여부(마커 검사·보안 검사). external은 로드 전 텍스트 검사.
@abstract func inspect_scene(path: String) -> SceneInspection
```

```gdscript
class_name TextReadResult
extends RefCounted
var status: StringName      # &"ok" | &"not_found" | &"too_large" | &"io_error"
var text: String

class_name SceneInspection
extends RefCounted
var ok: bool
var node_names: PackedStringArray
var node_paths: PackedStringArray      # 씬 루트 기준 경로(마커 이름 유일성·위치 검사)
var node_types: PackedStringArray      # node_paths와 같은 순서의 클래스 이름(Marker3D·AnimationPlayer …)
var has_script: bool
var script_paths: PackedStringArray
var dependencies: PackedStringArray    # ResourceLoader.get_dependencies() — 로드 없이 얻는 외부 의존(MODULE_SYSTEM E-4). v0.6: 항목 = 실제 대상(uid를 먼저 푼 경로)
var dependency_refs: Array[Dictionary] = []   # v0.6(AR3-101) — ext_resource마다 {"uid": String, "path": 적힌 글자, "resolved": 푼 경로 | "" (풀 수 없음) | path (uid 없음)}. MODULE_SYSTEM §3.6.2 ①
var rule_issues: Array[ModuleIssue] = []   # v0.5 — 씬 규칙(실행 가능한 데이터·허용 목록, MODULE_SYSTEM §3.6.2a) 위반. 비면 통과
var error: BokoError
```

- `inspect_scene()`은 **로드하지 않는다**(의존 목록 + 텍스트 검사). **v0.6(AR3-101)**: 의존 항목 `"<uid>::<type>::<path>"`의 uid를 `ResourceUID`(`text_to_id`·`has_id`·`get_id_path` — 로드 없음, G-14)로 풀어 `dependency_refs`·`dependencies`(실제 대상)를 채운다 — 이 일은 엔진 API가 필요하므로 infrastructure(`ResModuleSource`)가 하고, 판정(`SECURITY_SCENE_UID_MISMATCH` 등)은 ModuleValidator가 한다. `node_paths`·`node_types`는 원본이 텍스트(`.tscn`)일 때 텍스트에서 얻고, 바이너리이거나 내보낸 빌드라 못 읽으면 비운 채 `ok`를 돌려준다 — 그때 마커 검사는 `ModuleProbePort`(§5.13, FULL·월드 진입)가 한다. 씬·스크립트는 `load()`만 해도 코드가 돌 수 있기 때문이다(BRIEF §8 B2).

- **구현 메모(v0.9, Phase 1 P1-D — 포트 시그니처 불변)**: `ResModuleSource.new(root: String = "res://modules", source_id: StringName = &"builtin", trust_level: StringName = &"builtin")`(기본값은 위 정본 그대로, 선택 인수는 테스트가 고정 견본 루트를 external 출처로 읽게, MODULE_SYSTEM §12.2). `get_root()`는 v0.9.3부터 포트 메서드다(수정 라운드 F-04 — 끝 "/"를 지운 루트, ModuleService가 보고 `sources[].root`에 그대로 쓴다. v0.9의 "첫 모듈 디렉터리의 부모" 추정은 지움). `read_text`는 UTF-8 BOM 바이트를 글자 U+FEFF로 남긴다(Godot 4.7.2 UTF-8 해석은 BOM을 조용히 지우므로 — 검증기가 `JSON_BOM`을 낼 수 있게, MODULE_SYSTEM §3.4.2). **`inspect_scene()`은 P1에 `ok = false` + `not_implemented`**(씬 보안 G10은 P4) — P1 부팅 검증은 이 메서드와 ModuleProbePort를 부르지 않으며, `GodotModuleProbe`는 P4 산출물이라 `AppServices.module_probe`는 P1에 null이어도 된다.
- **v0.9.13 — 씬 의존 판정 자리 하나로**(Queen D-082 "단계 6에서 하나로" — P4-K CR-K3·N-K07·N-K13 ↔ P4-M CR-M2·N-M05, 지금 코드 그대로 정본화): 제품 출처 `ResModuleSource`의 `inspect_scene()`(P4 구현 — 여전히 로드 없음)은 사실(`dependencies`·`dependency_refs`)과 함께 **B 판정**을 `rule_issues`에 `details.stage = "B"`로 담는다 — uid 위장 `SECURITY_SCENE_UID_MISMATCH` · 스크립트 의존 `SECURITY_SCENE_HAS_SCRIPT` · 모듈 밖 의존 `SECURITY_SCENE_EXTERNAL_DEPENDENCY` · 없는 의존 `REF_SCENE_DEPENDENCY_MISSING` · external 바이너리 `SECURITY_EXTERNAL_BINARY_RESOURCE`. 씬 텍스트 규칙(MODULE_SYSTEM §3.6.2a — `SceneTextScanner`) 위반은 `details.stage = "B*"`. ModuleValidator(G10)는 출처가 B를 냈으면 **그것을 쓰고**(파일 이름만 붙여 옮김), 사실만 주는 출처(시험 대역 `InMemoryModuleSource.scene_inspections`)면 **같은 규칙으로 직접 판정**한다. `B*`는 텍스트 검사가 켜졌을 때만 넣고, 같은 문제(코드·파일·`json_path`·메시지가 같음)는 한 번만 넣는다. 그래서 위 v0.6 문장의 "판정은 ModuleValidator"는 "판정 규칙은 하나 — 제품 출처는 B를 스스로 내고 검증기는 옮긴다"로 읽는다. 릴리스 builtin 부팅은 `B*`를 버린다(MODULE_SYSTEM U-MS-04). 출처 설정 보조(포트 밖, `ResModuleSource`만): `set_script_rules(rules: ModuleScriptRules)` · `set_public_scene_dependencies(paths: PackedStringArray)`(조립 루트·모듈 검증 CLI가 같은 규칙·공개 Core 경로를 넣는다 — P4-M §8 · P4-G N-G14).
- **v0.9.13 — 모듈 원본 트리의 `.remap`·숨김 파일**(Queen D-086 RA-01·RA-09 — 구현 P4-FS 단계 6): 모듈 **원본 트리**(개발·CI·검증기·HookHost 로더·입구 probe·C0b)에서 `.remap` 파일과 이름이 `.`으로 시작하는 파일·폴더(`.gdignore` 같은 엔진 표지 포함)는 **거부**한다 — 옆 `.remap` 파일이 `load()`를 다른 원본으로 돌려 모든 텍스트 검사를 우회할 수 있다(R-α 재현). 로더·probe는 `load()` 전에 `<path>.remap`이 없는지 확인한다. **v0.9.14(Queen D-088 CR-FS1 — P4-FS 구현 기록)**: 새 검증 코드는 없다 — 숨김 = 기존 `FILE_BAD_NAME`(`details.hidden`), `.remap` = 기존 `SECURITY_FORBIDDEN_FILE_TYPE`(대소문자 무관), C0b 위반 = `REMAP_FILE`·`HIDDEN_FILE`·`SYMLINK`(링크는 이름과 무관), 로더 실패 사유 = `remapped`. 숨김 이름의 **유일한 예외 = 정확히 `.DS_Store`인 파일**(조용히 건너뜀 — 엔진 로더가 없어 payload 불가, Queen Q-FS1. 대소문자 변형·`._*`·그 이름의 폴더·링크는 거부). 판정은 domain 한 곳 **`ModuleRemapRules`**(`core/domain/module/schema/` — 텍스트만): `IGNORED_OS_FILE`·`has_hidden_segment(rel)`·`is_ignored_os_file(rel)`·`problem(path, remap_text, exported_build) -> String`·`canonical_target(path, target)` — 검증기 G0·`ResModuleSource` 나열·로더·프로브가 같은 함수, C0b는 같은 상수(시험이 대조). 내보낸 빌드 판별 = `res://project.godot` 없음(`ResModuleSource.is_source_tree()`·`ModuleScriptLoader.is_exported_build` — 시험용 끄기 스위치 없음, P4-FS N-FS02). 원본 트리 원시 나열 = `ResModuleSource.raw_collect(dir, exts, recursive, out, depth)`(DirAccess, 깊이 32 — 모듈 검증 CLI의 `RawDirModuleSource`도 같은 것). 내보낸 빌드의 엔진 `.remap`(`.gd` → `.gdc`, `.tscn` → 바이너리)은 모듈 원본이 아니라 내보내기 결과이므로 이 규칙의 대상이 아니다(아래 §5.12.4 RA-03 규칙). v0.9.14: 그래도 **내보내기 꼴만** 받는다 — 파일 전체가 `[remap]`·빈 줄·`path=` 한 줄이고 대상이 `x.gdc` 또는 `res://.godot/exported/<n>/export-<md5>-x.scn|res`(`ModuleRemapRules.canonical_target` — 엔진은 첫 `path`, ConfigFile은 마지막을 읽으므로 글자 그대로 비교, P4-FS N-FS03).
- **v0.9.13 — 자산 크기 출처**(Queen D-082 Q-M1 — 단계 6, 지금 코드 그대로 정본화): 이 포트에는 파일 크기·그림 크기 질의를 **두지 않는다**(바이너리를 `read_text`로 읽으면 UTF-8 해석 오류). FULL F4 자산 예산(MODULE_SYSTEM §3.4.9 크기 코드)의 크기 출처는 `ValidationOptions.asset_stats: ModuleAssetStats`(application 기반 클래스 — `file_size(path) -> int`·`image_size(path) -> Vector2i`, 기본 = "모름" −1·`Vector2i.ZERO` = 그 파일 예산 검사 생략)이고, 모듈 검증 CLI가 `FileAssetStats`(tools — PNG IHDR 머리)를 넣는다. 부팅·대부분의 시험은 null(생략). 포트로 옮기는 것은 계약 변경(§13.1)이라 하지 않았다(P4-M N-M04).

### 5.6 `ClockPort` — 시계·시간

```gdscript
# core/application/ports/clock_port.gd
@abstract
class_name ClockPort
extends RefCounted
## 실행 시간 한도·디바운스용 단조 증가 밀리초 (Time.get_ticks_msec 기반)
@abstract func now_msec() -> int
## 저장 시각 기록용 벽시계 초 (Time.get_unix_time_from_system 기반)
@abstract func unix_now() -> int
```

domain은 시계를 쓰지 않는다. 시간이 필요한 domain 함수(예: 마이그레이션의 시각 채우기)는 인수로 받는다. v0.9.9: 실행 엔진의 프레임 시간 상한(`ExecutionLimits.frame_time_cap_ms` — Queen D-065 C6-4·Q2 (a), CODING_ENGINE §6.7)도 이 `now_msec()`로 잰다(1 ms 해상도 — 실제 끊김은 상한 이상·상한 + 1 ms 미만). 시간원은 하나(LIM-T0) — 상한 전용 실시간 시계를 따로 두지 않는다.

### 5.7 `TranslationPort` — 번역 (D-012, ADR-0008)

```gdscript
# core/application/ports/translation_port.gd
@abstract
class_name TranslationPort
extends RefCounted
## 실구현: GodotTranslationAdapter — 카탈로그마다 Translation 객체를 만들어 TranslationServer **메인 도메인**에 등록(G-9).
## 별도 TranslationDomain은 쓰지 않는다(D-034, MODULE_SYSTEM §7.3 — 한 화면·한 문장 안에 Core와 모듈 문장이 섞이므로).
## source_id: &"core" 또는 module_id. 모듈을 빼면 remove_catalogs(module_id) = 그 출처의 Translation 객체만 제거.

@abstract func add_catalog(source_id: StringName, locale: String, messages: Dictionary) -> void
@abstract func remove_catalogs(source_id: StringName) -> void
@abstract func set_locale(locale: String) -> void
@abstract func get_locale() -> String
## 대체 순서: 현재 로케일 → en → ko → 키 그대로 (DATA_MODEL §3.1)
@abstract func translate(key: String, args: Dictionary = {}) -> String
@abstract func has_key(key: String, locale: String) -> bool
@abstract func loaded_locales() -> PackedStringArray
```

presentation의 `Label`·`Button`은 `text`에 **키**를 넣고 Godot 자동 번역(`auto_translate_mode`)으로 표시한다. 자리표시자가 있는 문장만 `tr(key).format(args)`. domain·application은 문장을 만들지 않고 **키+인수**를 넘긴다.

### 5.8 `PlatformPort` — 플랫폼 (원문 §16-15)

```gdscript
# core/application/ports/platform_port.gd
@abstract
class_name PlatformPort
extends RefCounted
## 실구현: core/infrastructure/platform/godot_platform_adapter.gd — OS별 분기는 이 폴더 안에만.
@abstract func get_os_family() -> StringName            # &"windows" | &"macos" | &"linux" | &"other"
@abstract func get_preferred_locale() -> String         # OS 언어 → "ko" | "en"
@abstract func is_debug_build() -> bool
@abstract func has_build_feature(tag: StringName) -> bool   # 내보내기 기능 태그(예: &"bench" — §8·§10.2). v0.4
@abstract func get_user_args() -> PackedStringArray     # 명령줄 "--" 뒤 인수
@abstract func apply_display(window_mode: StringName, vsync: bool, max_fps: int) -> void
@abstract func get_user_data_dir_display() -> String    # 보호자 안내용(저장 위치 표시 — 글자만, 링크·파일 관리자 열기 없음)
func get_refresh_rate() -> float: ...                    # (Core 0.5.0 — D-194) 모니터 주사율(Hz), 모르면 0
@abstract func get_screen_scale() -> float              # HiDPI 배율(macOS Retina 2.0 등, 그 밖 1.0) — UI 배율 보정 판단용(ADR-0025, U-AR-16). v0.4
@abstract func get_memory_usage_bytes() -> int          # 성능 표시(원문 §10 CPU/GPU 모니터링 보조)
@abstract func request_quit(exit_code: int) -> void
## --- 단일 인스턴스 잠금(v0.5, Queen QD-13 — AR3-005). 규칙 LK-1~LK-7(아래 표) ---
## App.boot()가 **어떤 user:// 읽기·쓰기보다 먼저** 1회. root = AppConfig.save_root("user://" 또는 "user://dev/")
@abstract func acquire_instance_lock(root: String) -> InstanceLockResult
## Main._process가 5 s마다(Main = ALWAYS라 일시정지 중에도). 잠금의 token이 이제 내 것이 아니면 false(LK-7)
@abstract func refresh_instance_lock() -> bool
## T16 마지막. 내 token일 때만 지운다(남의 잠금은 건드리지 않는다)
@abstract func release_instance_lock() -> void
```

```gdscript
# core/application/ports/instance_lock_result.gd  (v0.5)
class_name InstanceLockResult
extends RefCounted
var status: StringName            # &"acquired" | &"acquired_stale"(오래된 잠금 회수) | &"held"(다른 인스턴스 실행 중) | &"unavailable"(잠금을 만들 수 없음 — 잠금 없이 진행)
var holder_started_unix: int = 0  # held일 때 다른 인스턴스의 시작 시각(로그용 — 개인정보 아님)
var error: BokoError = null
```

**구현 메모(v0.9, Phase 1 P1-B — 포트 시그니처 불변)**: `GodotPlatformAdapter.new(clock: ClockPort = null, quit_handler: Callable = Callable(), lock_sleep_ms: Callable = Callable())`, `set_quit_handler(quit_handler: Callable)`. infrastructure는 씬 트리에 닿을 수 없으므로(R-3 — `Engine.get_main_loop` 금지) `request_quit(code)`는 주입된 `quit_handler.call(code)`만 한다 — **CompositionRoot가 트리 종료를 부르는 Callable을 넣어야** 실제로 끝난다(없으면 아무것도 하지 않음). `apply_display()`는 headless 실행이면 창을 건드리지 않고 `Engine.max_fps`만 적용한다.

| 규칙 | 내용 (구현 `core/infrastructure/platform/instance_lock.gd`, GodotPlatformAdapter가 쓴다) |
|---|---|
| LK-1 | 잠금 = **디렉터리** `<root>boko.lock/`을 `DirAccess.make_dir_absolute()`로 만든다 — 이미 있으면 `ERR_ALREADY_EXISTS`(G-12: 배타 생성은 디렉터리 만들기에만 있다). 만든 쪽이 그 안에 `owner.json`(`boko.instance_lock`, DATA_MODEL §1.1·§12.1: `token`(시작 때 무작위 16바이트 hex)·`pid`(정보용)·`started_unix`·`refreshed_unix`)을 쓴다 |
| LK-2 | 하트비트: 실행 중 5 s마다 `refreshed_unix`를 다시 쓴다(`owner.json.tmp` → 옛 파일 삭제 → rename — 기존 파일 위 rename에 기대지 않음, ADR-0007과 같은 원칙. 삭제·rename은 §5.4와 같이 50 ms 간격 최대 3회 다시 시도). **소유 기록 = `owner.json`, 없거나 깨졌으면 `owner.json.tmp`**(v0.9.3 수정 라운드 C-3 — rename이 끝내 실패해 tmp만 남아도 그 기록으로 판정한다). `owner.json`이 없거나 깨진 자리(처음 잡을 때 포함)에서는 tmp를 덮지 않고 `owner.json`을 직접 쓴 뒤 tmp를 지운다(기록이 비는 순간이 없다) |
| LK-3 | **오래된 잠금** = `now − refreshed_unix > 15 s`(하트비트 3번 놓침) ∨ `refreshed_unix − now > 60 s`(시계 되돌림) ∨ 소유 기록(LK-2 — `owner.json`, 없거나 깨졌으면 `owner.json.tmp`)이 100 ms 뒤 다시 읽어도 없거나 깨짐(만든 쪽이 쓰기 전에 죽음). **PID 생존은 보지 않는다** — Godot 4.7.2 `OS.is_process_running()`은 자식 프로세스만 확인한다(G-11) |
| LK-4 | 오래되면 회수: 판정에 쓴 소유 기록의 `token`을 다시 읽어 같을 때만 지우고 `make_dir`를 1회 다시 시도 → 성공 = `acquired_stale`(WARN), 경합에서 지면 = `held`. 좁은 경합(두 새 인스턴스가 동시에 회수)은 2층 — SaveManager 지문 대조(§5.14.7 SM-7) — 이 막는다. **지우기(회수·정상 해제 T16 모두) = 잠금 디렉터리 안의 모든 파일(숨김 파일 `.DS_Store`·`._*` 포함) → 디렉터리**(v0.9.3 C-3 — 낯선 파일 하나가 잠금을 영구히 끄지 않게). 디렉터리 밖은 건드리지 않고, 안의 하위 디렉터리로는 들어가지 않으며(있으면 디렉터리 삭제가 실패해 회수 = `lock_reclaim_failed`), 파일 링크는 링크만 지운다 |
| LK-5 | `held`(두 번째 실행): App은 저장·설정 파일을 **읽지도 쓰지도 않는다**(설정 손상본 보관·저장 복구 쓰기도 없음 — SaveManager·SettingsService는 읽지 않은 상태라 쓰기 0, SM-10). `FileLogSink`를 만들지 않고, 엔진 파일 로그는 프로젝트 설정으로 꺼져 있다(§12.1, v0.6 — G-16) — 그래서 두 번째 인스턴스가 BoKo 파일과 `logs/`에 쓰는 바이트는 0이다(IT-SL-11. 엔진 캐시 쓰기는 U-AR-22). Core 카탈로그만 읽고 로케일은 `get_preferred_locale()`, `GameManager.report_boot_failure(BokoError{code: &"already_running", user_message_key: "core.ui.notice.already_running"})` → BOOT_ERROR 화면이 아이 말로 "보코가 이미 켜져 있어!"(+ 작게 "방금 꺼졌다면 잠깐 뒤에 다시 눌러 줘" — 비정상 종료 직후 15 s 안의 재실행) + [알겠어] → 종료(T2·T16). 다른 창을 앞으로 가져오는 기능은 없다(프로세스 간 통신 없음) |
| LK-6 | `unavailable`(잠금 디렉터리를 만들 수 없음 — 권한·읽기 전용 매체): WARN 1회 + 잠금 없이 진행. 저장은 SM-7이 지킨다. v0.9(P1 구현) `error.code` = `lock_root_unavailable`(저장 루트 길 중간이 파일 — 엔진 오류 줄 없이 판정) · `lock_path_blocked`(잠금 자리 `boko.lock`을 **파일**이 막음 — `held`로 보지 않는다: 아이가 "켜지지 않는 게임"을 겪지 않게) · `lock_create_failed` · `lock_reclaim_failed` · `lock_owner_write_failed` |
| LK-7 | 잠금을 잃음(`refresh_instance_lock() == false` — 예: 노트북 잠자기 15 s 초과 뒤 다른 인스턴스가 회수): WARN 1회, 갱신 중지, 게임 계속. 진행 저장은 SM-7 지문 대조가 덮어쓰기를 막는다. v0.9(P1 구현): `refresh`는 "지금 쥐고 있고 token이 내 것"일 때만 true라 `acquire` 결과가 `held`·`unavailable`이면 처음부터 false — **Main은 status ∈ {`acquired`, `acquired_stale`}일 때만 하트비트를 돌린다**(아니면 거짓 WARN). 하트비트 중 `owner.json` 쓰기의 일시적 실패는 잃음이 아니다(true) — 실패해도 소유 기록(`owner.json` 또는 tmp)은 남고 다음 하트비트가 `owner.json`을 되살린다(v0.9.3 C-3). 구현 테스트 훅 `InstanceLock.set_fault_injector(f)`(단계 `owner_write`·`owner_remove`·`owner_rename` — 제품 경로에서는 부르지 않는다) |
| 대역 | `FakePlatform`(§4.5)이 `acquire_instance_lock()` 결과(`acquired`·`held`·`unavailable`)와 `refresh` 실패를 주입한다. 실물 잠금 동작(G-12의 Windows·Linux)은 IT-SL·SD 케이스(TEST_PLAN — G2·B5에 등록 요청) |

#### 5.8.1 `SpeechPort` — 읽어 주기 (v0.9.17 — P6 단계 0, ADR-0025 개정 · REQ-UI-809)

설정 `accessibility.read_aloud`(DATA_MODEL §12.4)가 켜져 있으면 미션 문장·힌트·실패 설명 옆 🔊 단추가 그 문장을 **OS 음성**으로 읽는다. 네트워크는 쓰지 않는다(OS 안 음성만 — 클라우드 음성 금지). OS 음성 API(`DisplayServer.tts_*`)는 R-16에 따라 `core/infrastructure/platform/**` 안에서만 부른다 → 포트를 하나 더한다(PlatformPort에 섞지 않는다 — 시험 대역을 따로 두고, 음성이 없는 기기에서도 다른 플랫폼 기능이 그대로이게).

```gdscript
# core/application/ports/speech_port.gd  (P6 단계 0 = 추상 스텁 · 어댑터·가짜·단추 = P6-AX)
@abstract
class_name SpeechPort
extends RefCounted
## 실구현: core/infrastructure/platform/godot_speech_adapter.gd(DisplayServer.tts_* — 이 폴더 안에서만, R-16) · 시험 대역: tests/support/fake_speech_port.gd
## 그 로케일("ko"·"en")로 읽을 수 있는 OS 음성 id 목록(정렬). 빈 목록 = 읽어 주기 불가 → 🔊 단추·설정 항목을 숨긴다(UI_UX_SPEC U-UX-14)
@abstract func list_voices(locale: String) -> PackedStringArray
## 문장 하나를 읽는다 — 읽던 것이 있으면 끊고 새로 시작(겹쳐 읽지 않음). volume 0~1 = 설정 audio.voice × audio.master. 성공 = true(시작함), 음성 없음·빈 문장 = false
@abstract func speak(text: String, locale: String, volume: float) -> bool
## 읽던 것을 멈춘다(화면을 떠날 때·다른 🔊를 누를 때·설정을 끌 때). 읽는 것이 없으면 아무것도 안 함
@abstract func stop() -> void
## 지금 읽는 중인가(🔊 단추 모양 — 읽는 중이면 ■)
@abstract func is_speaking() -> bool
```

| 규칙 | 내용 |
|---|---|
| SP-1 | 조립 = CompositionRoot가 `AppServices.speech`에 어댑터를 넣는다. **null 허용**(시험·헤드리스) — null이거나 `list_voices(지금 로케일)`이 비면 읽어 주기 불가(단추·설정 항목 숨김, 오류 아님) |
| SP-2 | 읽을 글 = 화면에 보이는 번역 문장 그대로(`LocalizationManager.translate` 결과 — 자리표시자 채운 뒤). 키·코드·경로를 읽지 않는다 |
| SP-3 | 네트워크 0: 어댑터는 `DisplayServer.tts_*`만 쓴다(HTTP 클래스 금지 — R-16·보안 검사 그대로). 시험 IT-LO-09가 가짜 포트로 호출 기록을 보고, 실제 OS 음성은 사람 확인(Windows) · Queen 확인(M4) — 계획 Q-PA-12 |
| SP-4 | 엔진 설정: `DisplayServer.tts_*`는 프로젝트 설정 `audio/general/text_to_speech = true`일 때만 동작한다(지금 `project.godot`에 없음 — P6-AX가 I0와 함께 켠다, 공유 파일) |
| SP-5 | 소리 버스: OS 음성은 Godot 오디오 버스를 거치지 않는다 → 음량은 `speak(volume)` 인수로만. 창이 뒤로 가면(`audio.mute_when_unfocused`) `stop()` |
| SP-6 | **보낼 글 다듬기**(v0.9.20 — Queen D-119 · D-120 BUG-0083, Core 0.3.1): 어댑터는 넘기기 전에 순수 함수 `speech_text`로 — 엔티티(`&amp;` 등) 한 번 풀기 → 태그 꼴(`<…>`) 지움 → 제어 문자 · 양방향 제어 지움(줄바꿈은 쉼으로 남김) → 빈칸 겹침 줄임 · 2,000자 상한 → Windows · Linux는 남은 `&` `<` `>`를 XML 글자로(엔진 문서 — 그 OS 음성은 SSML로 읽을 수 있다), macOS는 평문. 시험은 OS 음성 대신 이 함수를 본다. 모듈 글 검사 = MODULE_SYSTEM §3.4 `LOC_BAD_VALUE`(글 안 태그 꼴 · 제어 문자). 실제 OS 음성은 사람 확인 |

### 5.9 `AssetLoaderPort` — 자원 로딩 (ResourceManager)

```gdscript
# core/application/ports/asset_loader_port.gd
@abstract
class_name AssetLoaderPort
extends RefCounted
signal load_finished(request_id: int, path: String, ok: bool)   # 요청한 호출 안이 아니라 다음 poll()에서(§5.14.6 RM-3)
const SCOPE_CORE: StringName = &"core"
const SCOPE_STAGE: StringName = &"stage"
static func world_scope(module_id: StringName) -> StringName: ...      # &"world:<module_id>" (v0.4)
## AssetRef(모듈 상대 경로) 또는 Core 자산 키 → res:// 경로 또는 "procedural:<key>"
@abstract func resolve(ref: String, module_root: String) -> String
@abstract func load_now(path: String, scope: StringName) -> Resource
@abstract func request_async(path: String, scope: StringName) -> int     # request_id
@abstract func poll() -> void                                            # SceneManager가 매 프레임 호출
@abstract func get_loaded(path: String) -> Resource
@abstract func release_scope(scope: StringName) -> void                  # &"world:<id>" | &"stage"
## 계측(테스트·PT-01용 — 디버그·벤치 빌드에서만 값을 채우고 릴리스는 빈 값): 범위에 쥔 경로 목록, 경로별 로드 횟수
@abstract func list_scope(scope: StringName) -> PackedStringArray
@abstract func get_load_counts() -> Dictionary                           # path → int (실제 디스크 로드 횟수)
```

- "Core 리소스 재로드 0"·"이전 월드 참조 0"(TEST_PLAN LK-T08·T09, PERFORMANCE_PLAN PT-01)은 `get_load_counts()`·`list_scope()`로 판정한다(AP-TP-5·AP-PP-4).

### 5.10 `LogSinkPort`·`BokoLog`·`EngineErrorCapture`

**이름(v0.7, ARCH_REVIEW AR3-205)**: Godot 4.5+에는 네이티브 클래스 `Logger`(`OS.add_logger()`가 받는 기반 클래스)가 있어 v0.6까지의 `class_name Logger`는 `Parse Error: Class "Logger" hides a native class.`로 로드되지 않았다(V1-E6, G-17 재확인). 그래서 BoKo 로거 = **`BokoLog`**(`boko_log.gd`), 엔진 오류 포착기 = 네이티브 `Logger`를 상속한 **`EngineErrorCapture`**다. 두 이름 모두 `ClassDB.class_exists() == false`이고 4.7.2에서 로드·`OS.add_logger` 등록·오류 포착이 된다(G-17). **이 문서와 다른 문서에서 `Logger`라고만 쓴 것은 Godot 네이티브 클래스**이고, "Logger 오류 수"는 `EngineErrorCapture`가 센 엔진 오류 수다(application·presentation은 `BokoLog.engine_error_count()`로 읽는다). 필드·인수 이름은 `logger`를 그대로 쓴다. 엔진 클래스 이름과 같은 `class_name`은 계층 검사 R-10이 막는다(§2.4).

```gdscript
@abstract
class_name LogSinkPort
extends RefCounted
@abstract func write(level: int, category: StringName, message: String, data: Dictionary) -> void

class_name BokoLog   # core/application/common/boko_log.gd
extends RefCounted
enum Level { DEBUG, INFO, WARN, ERROR }
func _init(sinks: Array[LogSinkPort], min_level: Level) -> void: ...
func debug(category: StringName, message: String, data: Dictionary = {}) -> void: ...
func info(category: StringName, message: String, data: Dictionary = {}) -> void: ...
func warn(category: StringName, message: String, data: Dictionary = {}) -> void: ...
func error(category: StringName, message: String, data: Dictionary = {}) -> void: ...
## "Logger 오류 수" — 엔진 오류 포착기가 센 엔진 오류 누계. 훅(S-9)·검증기(I-8)·로드 검사가 호출 앞뒤 값을 비교한다.
## 포착기가 연결되지 않았으면(단위 테스트) 0. BoKo 자신의 error() 기록은 이 수에 들어가지 않는다(아래 suppress_own).
func engine_error_count() -> int: ...
## CompositionRoot가 조립 때 1회 — EngineErrorCapture.error_count를 Callable로 넘긴다(application은 infrastructure 타입을 모른다).
func set_engine_error_counter(counter: Callable) -> void: ...
# --- v0.9 보조(Phase 1 P1-C 구현 — 위 계약 불변) ---
func get_min_level() -> Level: ...
static func level_name(level: int) -> String: ...
## 개인정보 2차 방어(1차 = 호출자 — 경로는 user://·res://로만, 닉네임 금지, ADR-0028 결정 5): 싱크로 넘기기 전에 메시지·data 문자열의
## OS 홈·볼륨 경로 모양(/Users/<이름>·/home/<이름>·<드라이브>:\Users\<이름>·/Volumes/<이름>)을 <home>·<volume>으로 바꾼다.
## EngineErrorCapture가 엔진 줄을 옮길 때도 쓴다. 닉네임은 이 계층이 모르므로 못 지운다(LG-T01 검사기가 잡는다)
static func redact(text: String) -> String: ...
static func redact_data(data: Dictionary) -> Dictionary: ...
```

```gdscript
class_name EngineErrorCapture   # core/infrastructure/logging/engine_error_capture.gd
extends Logger                  # Godot 네이티브 Logger(4.5+). BoKo에서 네이티브 Logger를 상속하는 유일한 클래스
## OS.add_logger/OS.remove_logger는 install()/uninstall() 안에서만(R-16 허용 목록 = core/infrastructure/logging/**).
##   CompositionRoot가 조립 때 `logger` 다음으로 install(presentation은 infrastructure 타입을 모르므로 App이 아니라 조립 루트 — §2.3), uninstall은 테스트 조립 해제용.
##   tools의 check_scripts.gd는 자립 스크립트라(G-5) 자기 안의 네이티브 Logger 하위 클래스를 따로 쓴다(R-16 tools 진입 스크립트 허용).
## _log_error의 ERROR·SCRIPT·SHADER마다 누계 +1(WARNING은 세지 않는다 — error_type 0·2·3 / 1, TECH_SPIKE_REPORT §2).
##   엔진 경고·오류 줄은 FileLogSink(있을 때만 — held·test 프로필은 없음)로 옮긴다(§8). 다른 스레드에서도 불리므로 누계는 Mutex로 지킨다.
## BoKo 자신의 ConsoleLogSink가 부른 push_error는 세지도 옮기지도 않는다(ConsoleLogSink가 suppress_own(true/false)로 감싼다)
##   — 안 그러면 BokoLog.error → push_error → 포착 → 다시 기록으로 되돌아오고, 검증기가 남긴 격리 로그가 CORE_VALIDATOR_FAULT로,
##   훅 실행 중의 정상 오류 기록이 HOOK_RUNTIME_ERROR로 오판된다.
func install() -> void: ...
func uninstall() -> void: ...
func error_count() -> int: ...
func suppress_own(active: bool) -> void: ...
# --- v0.9 보조(Phase 1 P1-C 구현) ---
func is_installed() -> bool: ...
func set_file_sink(sink: LogSinkPort) -> void: ...   # 엔진 줄을 옮길 FileLogSink(held·test 프로필은 넣지 않는다). 옮기는 중 다시 들어온 오류는 세되 옮기지 않는다(재귀 방지)
```

- **스레드 한계(v0.9.3 — Queen D-046 Q-5 · 수정 목록 F-13, 검토 B-06 나머지)**: ① `suppress_own(true)` 동안 다른 스레드가 낸 엔진 오류도 세지 않는다 ② 엔진 줄을 FileLogSink로 옮기는 동안 다른 스레드가 낸 엔진 오류는 세지만 파일에 남지 않는다. 둘 다 창이 매우 좁고(`push_error` 1회·한 줄 쓰기 길이), I-8·S-9 판정은 같은 스레드 호출 앞뒤 값 비교라 Phase 1은 그대로 둔다. 스레드를 가르려면 R-16 허용 목록 밖 `OS.get_thread_caller_id()`가 필요하다 → **P3(스레드 실행이 늘어날 때) 결정**(§15 U-AR-25).
- **`FileLogSink`**(`core/infrastructure/logging/file_log_sink.gd`, v0.9.3 수정 라운드 B-06): 한 줄 쓰기(열기·크기 계산·회전·store·flush)와 `close()`를 Mutex 하나로 묶는다 — 엔진 오류 포착기가 다른 스레드에서 같은 싱크에 쓴다(Godot `Mutex`는 재귀라 회전 안의 `close()`가 안전).

### 5.11 실행 엔진 공개 API (ADR-0005 — B1 CODING_ENGINE이 내부를 채우되 이 시그니처는 계약)

```gdscript
# core/domain/coding/program_interpreter.gd
class_name ProgramInterpreter
extends RefCounted
enum State { READY, RUNNING, AWAITING_COMMAND, FINISHED, FAULTED }
func _init(registry: BlockRegistry) -> void: ...
## program은 실행 전용 복사본. 검증은 이미 통과했다고 가정하지 않고 최소 구조 확인 후 시작.
func start(program: ProgramModel, world: ProgramWorldPort, limits: ExecutionLimits) -> Result: ...
## VM 1단계(노드 1개 평가). AWAITING_COMMAND 상태에서는 아무것도 하지 않고 kind=&"waiting".
func step() -> StepResult: ...
## 직전 StepResult.command의 결과를 받고 RUNNING으로(outcome.status == &"failed"면 FAULTED).
func resume(outcome: CommandOutcome) -> void: ...
func get_state() -> State: ...
func get_current_node_id() -> String: ...
func get_current_statement_id() -> String: ...     # 강조할 문장 블록(식이면 그 식을 품은 문장) — CODING_ENGINE §6.5
func peek_next_statement_id() -> String: ...       # v0.9.23 — 다음 보이는 단계의 문장("" = 끝 · 명령 결과 대기 · 한도). 읽기만 — 프레임 · 단계 수 · 월드 불변
func is_inside_forever() -> bool: ...              # 스택에 repeat_forever 프레임이 있는가(중간 목표 확인용)
func get_variables() -> Dictionary: ...            # variable_id → int (한 단계 정보 — REQ-BLOCK-020)
func get_call_stack() -> PackedStringArray: ...    # ["main", "f1"]
func get_steps_executed() -> int: ...
func get_commands_executed() -> int: ...
## v0.9.7(Queen D-058 CR-E4): 팔레트 `input_limits`를 VM에 넣는다(CODING_ENGINE §3.8 ③ — start()에는 팔레트가 없다). 컨트롤러가 start 전에 부른다.
func set_input_limits(input_limits: Dictionary) -> void: ...
func get_innermost_loop_id() -> String: ...       # 시간 한도 실패의 node_id(가장 안쪽 반복)

# core/domain/coding/step_result.gd
class_name StepResult
extends RefCounted
var kind: StringName          # &"advanced" | &"command" | &"waiting" | &"finished" | &"faulted"
var node_id: String           # 이번 단계에서 평가한 노드
var command: Command          # kind == &"command"일 때
var sense: SenseResult        # 감지를 평가했을 때(디버거 근거)
var failure: FailureInfo      # kind == &"faulted"일 때(한도 초과·계산 오류·endless_loop·internal_error)
# --- CODING_ENGINE §5.4 (AMP-2) ---
var phase: StringName         # &"expr" | &"stmt" | &"loop_head" | &"unit"
var statement_id: String      # 이 단계가 속한 문장 블록 — 편집기 강조는 이 값
var value: Variant            # 식 값 / 조건 값 / 변수의 새 값 / null
var branch: StringName        # &"then" | &"else" | &"none" | &"enter" | &"exit" | &""
var iteration: int            # 반복 머리: 몇 번째(1부터) / 명령 단위: unit_index
var iteration_total: int      # TIMES만 전체, 그 밖 -1 / 명령 단위: unit_count
var call_stack: PackedStringArray
var visible: bool             # 아이에게 보이는 단계 경계인가(phase ≠ expr)
```

```gdscript
# core/application/coding/command_dispatcher.gd
class_name CommandDispatcher
extends RefCounted
## 표현 포트(CommandPresenterPort)의 유일한 사용자. 결과를 해석하지 않는다(규칙 없음 — CODING_ENGINE CD-1~CD-5).
signal command_completed(generation: int, command_seq: int, outcome: CommandOutcome)
signal outcome_presented(generation: int)                     # present_outcome 완료(command_seq = -1)
func _init(presenter: CommandPresenterPort) -> void: ...
## 시뮬레이션에 즉시 적용(결정적) → 표현 요청. 결과는 바로 돌려주고, 표현 완료는 command_completed로.
## presenter.is_alive() == false면 기다리지 않고 같은 호출 안에서 완료(CD-3).
func dispatch(command: Command, world: ProgramWorldPort) -> CommandOutcome: ...
## 현재 세대를 올린다: 이후 도착하는 이전 세대의 presentation_completed는 버린다.
func set_generation(generation: int) -> void: ...
func present_outcome(success: bool, failure: FailureInfo, generation: int) -> void: ...
func cancel(generation: int) -> void: ...
func sync_to(snapshot: BoardSnapshot) -> void: ...
func set_speed(multiplier: float) -> void: ...
## v0.9.9(Queen D-057 Q-6 — P3 척추 보조, 더하기만 — 생성자 계약 불변. CODING_ENGINE §8.1과 같음)
var logger: BokoLog          # 선택 — 버린 완료 통지 로그(CD-2·CD-5 completion_seq_mismatch warn · EC-GEN4 late_callback_dropped debug)
var discarded: int           # 버린 완료 통지 수(시험·진단)
func get_generation() -> int: ...
func get_pending_kind() -> StringName: ...   # 대기 중인 것 &"" | &"command" | &"outcome"(시험·진단)
```

```gdscript
# core/application/coding/execution_controller.gd
class_name ExecutionController
extends RefCounted
## 상태 뜻·전이 표(허용 안 된 호출 = 무시 + 로그)의 정본은 CODING_ENGINE §6.1·§6.2.
## v0.9.5(Queen D-056 C-3 — 즉시 실행 채택 D-055 OD-15): EXPLORED = 즉시 실행이 끝나 보드가 처음과 다른 상태(편집 가능, 평가 없음).
##   **맨 뒤에 더한다** — 기존 값의 순번(0~9)은 바뀌지 않는다.
enum State { IDLE, RUNNING, STEPPING, PAUSED, WAITING_PRESENTATION, ENDING, SUCCEEDED, FAILED, STOPPED, CLOSED, EXPLORED }
signal state_changed(state: State)
signal node_entered(node_id: String, generation: int)     # 현재 블록 강조(원문 §5.3) — node_id = StepResult.statement_id
signal run_started(generation: int, started_by: StringName)   # stats.runs_total(Stop한 실행도 셈)
## v0.5(QD-12): ENDING 진입 **즉시** 1회 — 결과 확정(ended_by ∈ {finished, goals_met, failed}). StageManager가 이것으로 평가·보상·저장한다.
## 연출(present_outcome)은 그 뒤에 시작한다 → ENDING 중 나가기·앱 종료·크래시에도 성공이 남는다. 세부 전이 정본 CODING_ENGINE §6.2
signal run_concluded(report: RunReport)
## 화면용 끝 알림 — 연출이 끝났거나(SUCCEEDED/FAILED) 연출 없이 끝났을 때(STOPPED·ENDING 건너뛰기). 평가에 쓰지 않는다
signal run_finished(report: RunReport)
## v0.9.5(C-3): 즉시 실행이 모든 목표를 이룬 채 끝났을 때 1회 — 화면의 "길을 찾았어!" 배너(CODING_ENGINE IX-R2). 성공이 아니다(평가·보상 없음)
signal exploration_goals_reached(generation: int)
func _init(registry: BlockRegistry, dispatcher: CommandDispatcher, debugger: ExecutionDebugger, clock: ClockPort) -> void: ...
## 세션 준비: 검증(오류가 있으면 실행 불가) + 보드 초기 스냅숏 보관 + 표현 sync_to.
## options.goal_evaluate = 스테이지 goals.evaluate(기본 on_program_end).
func prepare(program: ProgramModel, world: ProgramWorldPort, limits: ExecutionLimits, palette: PaletteSpec,
		options: RunOptions = null) -> Array[ValidationIssue]: ...
func run() -> void: ...          # 전체 실행(멈춘 상태면 이어서)
func step() -> void: ...         # 다음 "보이는 단계"(문장 블록 1개 진입 또는 단위 명령 1개)까지 진행 후 PAUSED
## 이유 집합 {user, menu, focus}: 이유가 모두 없어질 때만 이어 간다(메뉴·포커스·아이의 멈춤이 서로 덮지 않게).
func pause(reason: StringName = &"user") -> void: ...    # 현재 명령의 표현이 끝나면 멈춤
func resume(reason: StringName = &"user") -> void: ...
func stop() -> void: ...         # 세대++ · 표현 cancel · 보드는 멈춘 자리 그대로 · RunReport(ended_by=stopped). ENDING이면 연출 건너뛰기
func reset() -> void: ...        # Reset: 세대++ · 표현 cancel · 보드·캐릭터 초기 스냅숏 restore + sync_to · IDLE. 실행하지 않음, 프로그램 그대로
func restart() -> void: ...      # Restart(원문 §5.3 재시작): reset() 후 곧바로 run() — RunReport.started_by = restart
## v0.9.5(C-3): 즉시 실행(CODING_ENGINE §11) — 블록 하나로 만든 program을 검증하고(오류면 실행 안 함 — 반환값) **보드를 처음으로 되돌리지 않고**
##   지금 자리·틱에서 같은 VM·디스패처·시뮬레이션으로 실행한다(세대++, RunReport.started_by = instant · exploration = true). 허용 상태·전이 = CODING_ENGINE §6.2
func instant_run(program: ProgramModel) -> Array[ValidationIssue]: ...
## v0.9.18(P6 — Queen D-114 Q-ED-1 · D-115 Q-CS-2, P6-ED CR-ED-5): 다시 보여 주기(UI_UX_SPEC §6.12 — U-UX-16) — 보통 실행처럼 검증하고(오류면 실행 안 함 — 반환값)
##   reset() 뒤 처음 자리에서 탐색 실행(RunReport.started_by = replay · exploration = true). 평가·보상·통계 없음. 허용 상태·전이 = CODING_ENGINE §6.2
func replay(program: ProgramModel) -> Array[ValidationIssue]: ...
func close() -> void: ...        # 세션 닫기(스테이지 나감·앱 종료): 실행 중이면 stop 보고서 1개 → CLOSED, 이후 모든 호출 무시. ENDING이면 연출만 건너뛴다 — 결과는 run_concluded로 이미 확정(v0.5)
func tick(delta: float) -> void: ...   # 퍼즐 씬의 _process가 호출(frame_step_budget만큼 VM 진행, 재귀 없음)
func get_generation() -> int: ...
func get_state() -> State: ...
func get_last_report() -> RunReport: ...
func is_editing_locked() -> bool: ...  # RUNNING·STEPPING·WAITING_PRESENTATION·PAUSED·ENDING이면 true
func get_next_statement_id() -> String: ...  # v0.9.23 — PAUSED에서만(그 밖 "")
func set_speed(multiplier: float) -> void: ...   # 0.5~3.0으로 잘라 디스패처에 전달(다음 트윈부터)
## v0.9.9(Queen D-058 CR-E4 · D-061 CR-G2 — P3-E N-E14·P3-G N-G08, 더하기만 — 생성자 계약 불변. CODING_ENGINE §6.10과 같음)
var logger: BokoLog                    # 선택 — ignored_call·late_callback_dropped(debug), completion_seq_mismatch·presentation_timeout·outcome_presentation_timeout(warn)
var allow_experimental: bool = false   # 실험 블록 검증 허용 = 디버그 빌드(ValidationContext.allow_experimental) — 세션(StageSession)이 컨트롤러를 만들 때 넣는다
func get_normalized_run_ms() -> float: ...   # 지금 실행의 1배속 환산 누적(LIM-T4 — max_run_ms와 비교하는 값). 진단·시험

# core/application/coding/run_options.gd
class_name RunOptions
extends RefCounted
var goal_evaluate: StringName = &"on_program_end"

# core/application/coding/headless_runner.gd — 화면 없이 끝까지 실행(§3.2 표, CODING_ENGINE §6.12). 제품 코드
class_name HeadlessRunner
extends RefCounted
## v0.9.5(Queen D-056 C-7): 생성자 확정. 상속할 수 있다(테스트 대역은 상속 — MODULE_SYSTEM MT-119)
func _init(blocks: BlockRegistry, mechanics: MechanicRegistry) -> void: ...
## v0.9.9: 한도 사본에 frame_time_cap_ms = 0(Queen D-065 C6-4 — VirtualClock 경로). 실행할 수 없으면 internal_error 보고서(CODING_ENGINE §6.12 — CR-E6)
func run(stage: StageDefinition, program: ProgramModel, limits: ExecutionLimits) -> RunReport: ...
## v0.9.9(Queen D-058 CR-E4): 상속 지점 — 스테이지 → 월드(ok → value = ProgramWorldPort, 기본 = BoardSimulation.from_stage). MT-119 대역이 덮어쓴다
func _make_world(stage: StageDefinition) -> Result: ...

# core/application/coding/instant_presenter.gd — 제품 대체 구현(§3.2). v0.9.6(Queen D-057 CR-6)
class_name InstantPresenter
extends CommandPresenterPort
## clock이 있으면 present()마다 완료 신호 직전에 present_nominal_ms(events)만큼 advance(CODING_ENGINE §6.12·LIM-T6). null = 앞당기지 않음(단위 시험)
func _init(clock: VirtualClock = null) -> void: ...
## LIM-T6 명목 1배속 표현 시간(① 기본 600 ② 종료 실패 명령이면 대신 1500 ③ actor_conveyed마다 +500 ④ +100) — BoardPresenterAdapter·IT-CE-14도 이 함수를 읽는다
static func present_nominal_ms(events: Array[SimulationEvent]) -> int: ...

# core/application/coding/virtual_clock.gd — 제품 대체 구현(§3.2). OS 시간 없이 advance(ms)로만 흐른다
class_name VirtualClock
extends ClockPort
func advance(ms: int) -> void: ...
```

- **즉시 실행**(v0.9.5 — D-055 OD-15 채택, Queen D-056 C-3): `instant_run(program)`은 IDLE·STOPPED·EXPLORED에서(SUCCEEDED·FAILED는 먼저 자동 Reset) 받는다. 실행 중 상태는 보통 실행과 같고(세대·편집 잠금·취소·한도 — IX-R5), 끝나면 EXPLORED + `run_finished`(목표를 모두 이뤘으면 그 앞에 `exploration_goals_reached`), `run_concluded`·결과 연출은 없다. 종료 실패면 보통 실패 길(ENDING → FAILED, 실패 설명)이고 그 보고서도 `exploration = true`라 평가하지 않는다(§5.14.5 ST-2). EXPLORED에서 Run·Step·Restart는 prepare가 보드를 처음 상태(틱 0)로 되돌린 뒤 보통 실행(IX-R4). 전이 표 정본 CODING_ENGINE §6.2
- **다시 보여 주기**(v0.9.18 — P6-ED CR-ED-5, Queen D-114 Q-ED-1 · D-115 Q-CS-2, U-UX-16 해소): `replay(program)`은 IDLE·STOPPED·EXPLORED·SUCCEEDED·FAILED에서 받는다(CLOSED·실행 중·연출 중 = 무시 + 로그, 빈 목록. 프로그램·보드 없음 = 무시). 검증은 보통 실행과 같고(블록 수 한도 포함) 오류면 실행하지 않고 그 목록을 돌려준다. 받으면 `reset()`(세대++ · 처음 보드) 뒤 즉시 실행과 같은 **탐색 실행**(`started_by = replay` · `exploration = true`): `run_started`를 내지 않아 실행 수·시도를 세지 않고, 목표를 다 이루면 EXPLORED + `exploration_goals_reached` + `run_finished`(`run_concluded`·평가 없음). 종료 실패면 보통 실패 길(그 보고서도 `exploration = true`라 평가하지 않음 — §5.14.5 ST-2). 화면 쪽(퍼즐 화면 다시 보여 주기 진입점 · 끝 배너 꽃가루 없음)은 UI_UX_SPEC §6.12. 전이 표 정본 CODING_ENGINE §6.2
- 중간 목표 확인(D-027, CODING_ENGINE EC-G1): 실행이 `repeat_forever` 안에 있거나 스테이지가 `on_goals_met`이면 ① 명령 결과(`ok`·`blocked`) 직후 ② `repeat_forever` 머리 단계 직후 `world.evaluate_goals()`를 확인해 모두 충족이면 `ended_by = goals_met`으로 끝낸다. 충족 전에 종료 실패하거나 한도·`endless_loop`에 닿으면 그대로 종료 실패(DATA_MODEL §7.5).
- 끝(성공·실패)은 곧바로 SUCCEEDED/FAILED가 아니라 **ENDING**(연출 재생) → `outcome_presented` 뒤 SUCCEEDED/FAILED + `run_finished`. 화면은 상태만 보고 버튼·연출을 정한다(UI_UX_SPEC §6.1). **결과 확정과 결과 연출을 나눈다**(v0.5, Queen QD-12 — AR3-004): ENDING에 들어가는 순간 `run_concluded(report)`가 먼저 나가고 StageManager가 평가·보상·`save_now`를 끝낸 뒤 연출이 시작된다. v0.4는 평가가 연출 뒤 `run_finished`에서만 시작해, 성공 연출 중 나가기·창 닫기면 별·코인·XP·미션 진행이 기록되지 않았다.
- 경고(`blocked`·`too_high`·`interacted_nothing`·`door_locked`)는 실행을 끝내지 않고 `RunReport.warnings`에 쌓는다(D-032).
- **v0.9.9(Queen D-065 — 단계 6 계약, 정본 CODING_ENGINE)**: ① 프레임 시간 상한 `ExecutionLimits.frame_time_cap_ms`(제품 2.0 ms, 0 = 끔 — 한 `tick()` 안 VM 실행을 `ClockPort`로 재고 넘으면 그 tick을 끝냄, 결과·단계 순서 불변 DET-4. HeadlessRunner 경로는 0 — C6-4, CODING_ENGINE §6.7, DATA_MODEL §7.11) ② ENDING 감시 — 결과 연출 완료가 EC-W1과 같은 감시 시간 안에 오지 않으면 경고 로그 `outcome_presentation_timeout` → `outcome_presented(g)`와 같은 처리(C6-3, CODING_ENGINE §6.8 EC-W3) ③ `prepare()`는 디버거도 지운다(IDLE 불변식 — R-α A2, CODING_ENGINE §6.3) ④ 한 단계 모드의 표현 완료는 다른 일시정지 이유가 있어도 언제나 `user`를 더한다(R-α A1, CODING_ENGINE §6.2).

`ExecutionDebugger`(`trace_appended(entry: TraceEntry)`, `step_info_changed(info: StepInfo)`, `explain(failure: FailureInfo) -> FailureExplanation`, `get_trace() -> Array[TraceEntry]`, `get_path_cells()`, v0.9.9 **`get_goal_status() -> Array[GoalStatus]`**(표현 기준 목표 진행 — Queen D-065 C6-1, 본문 CODING_ENGINE §9.6 DBG-G1~G5)·보조 `next_hint_level`·`bind_world`·`set_cloud_params` · v0.9.10 선택 인수 `begin_run(…, exploration: bool = false)`(해 보기 = 목표 진행 갱신 안 함 — DBG-G3)·`on_outcome(…, presented: bool = true)`(디스패치 때 false = 결과·경고만, 표현 완료 때 true = 표현 기준 상태 — DBG-G1, Queen D-066·P3-I N-I-01·N-I-08 — 기본값이 있어 기존 호출 그대로) …)와 `ProgramModel` 편집 API(명령 패턴·되돌리기 100단계·`drop_targets()`)는 CODING_ENGINE §3·§9가 정한다.

### 5.12 Script Hook(허용 확장 지점)과 파사드 — Optional Scripts (D-008 개정, ADR-0006, REQ-MOD-012·043~045)

원문 §4.1-C "Optional Scripts"를 **유지**하되 원문 §7 "외부 모듈의 스크립트를 무조건 실행하지 않는다 · 허용된 인터페이스만 Core와 연결한다"를 지키는 구조다. 데이터 쪽 조건(S-1~S-9)은 DATA_MODEL §9.5.

| 원칙 | 내용 |
|---|---|
| 맡는 일 | **연출만**: 월드 허브 분위기·변화 연출, 컷신, NPC 대화 연출. 퍼즐 판정(메커닉·목표·별점·보상)·진행·저장은 스크립트가 바꿀 수 없다 |
| 부르는 쪽 | Core(`HookHost`, presentation)가 **훅 메서드만** 부른다. 모듈 스크립트가 Core를 먼저 부를 길은 파사드뿐 |
| 넘기는 것 | **추상 파사드 객체**만. Node·AppServices·도메인 객체(BoardSimulation·SaveData)는 넘기지 않는다. 파사드는 키(마커 이름·로컬라이즈 키·Core 효과 키)만 받고 값 타입만 돌려준다 |
| 퍼즐 모드 | 어떤 훅도 부르지 않는다(REQ-MODE-902 — 퍼즐에서는 프로그램만 캐릭터를 움직인다) |
| 수명 | 허브·컷신이 끝나면 파사드를 무효화(`is_valid() == false`, 모든 호출 무시)하고 예약 콜백을 취소한 뒤 훅 참조를 놓는다 — 훅이 파사드를 붙잡고 있어도 해가 없다 |
| 실패 | 훅 호출 전후로 "Logger 오류 수"(`BokoLog.engine_error_count()` — 네이티브 `Logger`를 상속한 `EngineErrorCapture`가 `OS.add_logger`로 센 엔진 오류, A1 실측: 런타임 오류 포착, §5.10)를 비교해 늘었으면 그 세션 동안 훅을 끄고 기본 연출로 진행(`HOOK_RUNTIME_ERROR`). 컷신은 제한 시간(기본 60 s) 안에 `finish()`가 없으면 강제 종료(`HOOK_TIMEOUT`). 아이는 컷신을 **언제나 건너뛸 수 있다**. 런타임 실패는 모듈을 격리하지 않고 그 훅만 끈다 |
| 호출 시간(MODULE_SYSTEM H-6) | HookHost가 훅 호출마다 `ClockPort`로 걸린 시간을 잰다: 50 ms 초과 = 경고 로그, **500 ms 초과 = 그 세션 동안 그 훅을 끈다**(GDScript 호출은 중간에 끊을 수 없어 이미 멈춘 프레임은 되돌릴 수 없지만 반복되지 않게) |
| 파사드 사용량 상한(MODULE_SYSTEM H-5) | `schedule()` 대기 32개·최소 간격 0.05 s, `spawn_effect` 동시 16개, `show_bubble` 대기열 8개, 자기 메서드가 아닌 Callable 거부 — 넘으면 그 호출만 무시하고 `HOOK_FACADE_REJECTED`(경고) |
| 신뢰 | builtin만. GDScript에는 샌드박스가 없으므로 안전은 "게임과 함께 배포·코드 리뷰(`modules/*/scripts/**` 변경은 Core 담당 승인 — MODULE_SYSTEM H-2)" + 정적 검사(이 문서 §5.12.3)로 보장한다 — 한계는 ADR-0006 |

#### 5.12.1 훅 추상 클래스 (`presentation/module_hooks/hooks/`)

```gdscript
# presentation/module_hooks/hooks/module_script_hook.gd
@abstract
class_name ModuleScriptHook
extends RefCounted
## 모든 Optional Script의 뿌리. 모듈 스크립트는 이것을 직접 상속하지 않고 아래 3종 중 하나를 상속한다.
## Core 호출 순서: new() → (종류별 메서드들) → Core가 참조를 놓음
@abstract func get_hook_kind() -> StringName   # 3종 기반 클래스가 구현(모듈 스크립트는 구현하지 않는다)
```

```gdscript
# presentation/module_hooks/hooks/hub_presentation_hook.gd
@abstract
class_name HubPresentationHook
extends ModuleScriptHook
func get_hook_kind() -> StringName:
	return &"hub_presentation"
## 허브 씬이 트리에 붙고 마커 배치가 끝난 직후 1회.
@abstract func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void
## 허브에 돌아왔을 때 진행이 바뀌었으면(스테이지 완료 등) — 허브 변화 연출.
func on_progress_changed(hub: HubFacade, progress: HubProgressView) -> void:
	pass
## 허브를 떠나기 직전 1회. 이 뒤로 hub는 무효.
func on_hub_exiting() -> void:
	pass
```

```gdscript
# presentation/module_hooks/hooks/cutscene_hook.gd
@abstract
class_name CutsceneHook
extends ModuleScriptHook
func get_hook_kind() -> StringName:
	return &"cutscene"
## 컷신 시작. 끝나면 반드시 cutscene.finish(). 안 부르면 Core가 제한 시간 뒤 강제 종료.
@abstract func play(cutscene: CutsceneFacade, context: CutsceneContext) -> void
## 아이가 건너뛰기를 눌렀을 때. 이 뒤로 cutscene은 무효.
func on_skipped() -> void:
	pass
```

```gdscript
# presentation/module_hooks/hooks/npc_dialogue_hook.gd
@abstract
class_name NpcDialogueHook
extends ModuleScriptHook
func get_hook_kind() -> StringName:
	return &"npc_dialogue"
## 대사 한 줄을 보여 주기 직전. 대사 순서·내용(키)은 데이터(world.json)가 정하고, 훅은 표정·카메라·동작만 바꾼다.
@abstract func on_line(dialogue: DialogueFacade, line_index: int, line_key: String) -> void
func on_dialogue_finished(dialogue: DialogueFacade) -> void:
	pass
```

읽기 전용 값(`presentation/module_hooks/views/`):

```gdscript
class_name HubProgressView      # 값만, 메서드 없음
extends RefCounted
var world_id: StringName
var world_completed: bool
var stages_completed: int
var stages_total: int
var missions_completed: PackedStringArray

class_name CutsceneContext
extends RefCounted
var cutscene_id: StringName      # manifest scripts[].script_id
var trigger: StringName          # &"world_intro" | &"mission_intro" | &"mission_outro" | &"world_complete"
var mission_id: StringName       # 없으면 &""
```

#### 5.12.2 추상 파사드 (`presentation/module_hooks/facades/`) — 구현은 `presentation/hook_host/`

```gdscript
# presentation/module_hooks/facades/hub_facade.gd
@abstract
class_name HubFacade
extends RefCounted
## 허브 씬에 대한 제한된 창구. Node 참조를 돌려주지 않는다. 무효 뒤 모든 호출은 false/기본값.
@abstract func is_valid() -> bool
@abstract func has_marker(marker: StringName) -> bool
@abstract func get_marker_position(marker: StringName) -> Vector3
@abstract func set_marker_visible(marker: StringName, visible: bool) -> bool
## 모듈 씬 안 AnimationPlayer(스크립트 없는 리소스)를 노드 이름·애니메이션 이름으로 재생
@abstract func play_scene_animation(player_node: StringName, animation: StringName) -> bool
## Core 효과 키(core.fx.*)만, 마커 위치에
@abstract func spawn_effect(effect_key: StringName, at_marker: StringName) -> bool
## Core 소리 키(core.sfx.*) 또는 이 모듈 assets/ 상대 경로
@abstract func play_sfx(sound_ref: StringName) -> bool
@abstract func show_bubble(speaker: StringName, loc_key: String, args: Dictionary = {}) -> bool
## Core 소유 타이머. 무효화 때 취소. callback은 이 훅 객체 자신의 메서드여야 한다(아니면 거부)
@abstract func schedule(seconds: float, callback: Callable) -> bool
```

```gdscript
# presentation/module_hooks/facades/cutscene_facade.gd
@abstract
class_name CutsceneFacade
extends RefCounted
@abstract func is_valid() -> bool
@abstract func move_camera_to(marker: StringName, duration_sec: float) -> bool
## actor = &"boko" · npc_id · Core 리그 키 core.rig.*(v0.9.11 Queen D-074 Q-P4-18 — world.json npcs에 없는 컷신 배우: 컷신 동안만 Core가 만들고 끝나면 지운다), state ∈ CharacterRig.STATES (§9)
@abstract func play_actor_state(actor: StringName, state: StringName) -> bool
@abstract func move_actor_to(actor: StringName, marker: StringName, duration_sec: float) -> bool
@abstract func show_line(speaker: StringName, loc_key: String, args: Dictionary = {}) -> bool
@abstract func fade(to_black: bool, duration_sec: float) -> bool
@abstract func schedule(seconds: float, callback: Callable) -> bool
@abstract func finish() -> void
```

```gdscript
# presentation/module_hooks/facades/dialogue_facade.gd
@abstract
class_name DialogueFacade
extends RefCounted
@abstract func is_valid() -> bool
## emote 목록 = core/data/presentation/presets.json "emote"(DATA_MODEL §7.12 — WF-04의 8종). 모르는 값은 neutral + 경고.
## sad·worried는 아이의 실패에 반응해 쓰지 않는다(D-026).
@abstract func set_emote(actor: StringName, emote: StringName) -> bool
@abstract func focus_camera(actor: StringName) -> bool
@abstract func play_actor_state(actor: StringName, state: StringName) -> bool
```

파사드에 **없는 것**(의도): 파일·저장·보상·진행·스테이지/보드·씬 전환·다른 모듈·Core 서비스·네트워크·Node 참조. 즉 퍼즐 판정·진행·저장에 영향을 줄 수 있는 메서드가 하나도 없다.

#### 5.12.3 모듈 스크립트 정적 검사 — 허용 식별자 목록 (DATA_MODEL §9.5 S-4)

`tools/module_validator`·`layer_check.gd`·부팅 검증·`ModuleScriptLoader`가 같은 목록 **`core/data/modules/module_script_rules.json`**(`boko.module_script_rules`, DATA_MODEL §1.1)을 쓴다. `tools/**`는 내보내기에서 빠지므로(§10.2) 규칙 파일은 Core 데이터에 둔다(MODULE_SYSTEM AP-1). 파일에는 허용 식별자·금지 키워드·한도와 함께 **훅 기반 클래스 경로표 `hook_bases`**(`hub_presentation` → `res://presentation/module_hooks/hooks/hub_presentation_hook.gd` …)가 있어, 로드 검사(S-5)가 클래스 이름이 아니라 경로로 상속 사슬을 비교한다. 형식 요지는 MODULE_SYSTEM §6.4.

| 허용 | 금지(대표) |
|---|---|
| `extends`는 훅 기반 클래스 이름 3종 중 하나(경로 문자열 금지) | `load`, `preload`, `ResourceLoader`, `FileAccess`, `DirAccess`, `ProjectSettings` |
| 훅·파사드·값 클래스 이름(`presentation/module_hooks/**`) | `OS`, `Engine`, `ClassDB`, `Expression`, `Time`, `Input`, `DisplayServer`, 모든 `*Server` 싱글톤 |
| 값 타입(`int`,`float`,`bool`,`String`,`StringName`,`Vector2`,`Vector3`,`Color`,`Array`,`Dictionary`,`PackedStringArray`) | `Node`와 모든 하위 클래스, `get_tree`, `get_node`, `$`, `%` |
| 수학·문자열 내장 함수(`sin`,`cos`,`lerp`,`clamp`,`min`,`max`,`abs`,`floor`,`ceil`,`round`,`str`,`len`,`range`, `randf_range`/`randi_range` — 연출용) | 리플렉션: `call`, `callv`, `call_deferred`, `set`, `get`, `set_script`, `get_script`, `Callable(` 생성자, `connect`(파사드 `schedule`만) |
| `for … in range(<상수 ≤ 1000>)`, `if`, `match`, 지역 변수, 자기 메서드 | `while`, `await`, `signal` 선언, `static`, `@tool`, `class_name`(모듈 스크립트는 전역 이름을 만들지 않는다), `print*`·`push_*` |
| | 네트워크·외부 실행 식별자(§2.3 R-12) |

`while`·`await` 금지 이유: GDScript는 호출을 중간에 끊을 수 없으므로(선점 불가) 끝나지 않는 반복이나 끝나지 않는 코루틴은 게임을 멈추게 할 수 있다. 시간에 따른 연출은 파사드 `schedule()`로만.

**허용 문법 부분집합(S-4의 구현 가능한 정의 — v0.5, ARCH_REVIEW AR3-011)**: 위 표의 "지역 변수·자기 메서드"를 토큰 수준에서 구분할 수 있도록, 검사기(`ScriptSourceScanner`, domain — 텍스트만)는 아래 부분집합 밖의 문장·식을 모두 거부한다. 이 문법이 정본이고 `allowed_identifiers`는 그 안의 이름 목록이다.

```text
script     := "extends" HookBase { member }                      # HookBase ∈ {HubPresentationHook, CutsceneHook, NpcDialogueHook}
member     := "const" NAME [":" Type] "=" literal
            | "var" NAME ":" Type ["=" const_expr]                 # 타입 표기 필수 — 정적 타입이 멤버 접근 판정의 근거. v0.9.13: 초기화식 = 상수 식만(S4-G6)
            | "func" NAME "(" [NAME ":" Type {"," NAME ":" Type}] ")" ["->" Type] ":" block
stmt       := "var" NAME ":" Type ["=" expr] | lvalue ("="|"+="|"-="|"*=") expr | call
            | "if" expr ":" block {"elif" expr ":" block} ["else" ":" block]
            | "for" NAME "in" "range(" INT_CONST {"," INT_CONST} ")" ":" block     # 상수 ≤ 1000, 중첩 ≤ 2
            | "match" expr ":" { literal ":" block } | "return" [expr] | "pass"
lvalue     := NAME | NAME "[" expr "]"                             # 지역 변수·매개변수·자기 멤버 변수만
expr       := literal | NAME | expr BINOP expr | UNOP expr | expr "[" expr "]" | "(" expr ")"
            | expr "if" expr "else" expr | call | NAME "." FIELD   # FIELD = 뷰 타입(HubProgressView·CutsceneContext)의 필드 읽기
call       := NAME "(" args ")"                                    # 자기 메서드 또는 허용 전역 함수(sin·clamp·str·range …)
            | RECV "." METHOD "(" args ")"                          # 아래 멤버 접근 규칙
Type       := 값 타입 | 파사드·뷰 타입 | "Array[" Type "]" | "Dictionary"
const_expr := literal | CONST_NAME | 값타입 "(" [const_expr {"," const_expr}] ")" | const_expr BINOP const_expr | UNOP const_expr | "(" const_expr ")"   # v0.9.13·v0.9.14 — 호출·var 멤버 참조 없음
```

| 규칙 | 내용 |
|---|---|
| S4-G1 멤버 접근 | `RECV.METHOD(…)`는 RECV가 **정적 타입이 선언된** 매개변수·지역 변수·자기 멤버 변수이고 그 타입이 ① 파사드(`HubFacade`·`CutsceneFacade`·`DialogueFacade`) → 그 추상 클래스에 선언된 메서드만(§5.12.2) ② 값 타입 → 타입별 허용 메서드표만(`String`: `length`·`is_empty`·`begins_with`·`ends_with`·`format`·`to_lower`·`to_upper`·`strip_edges`·`split`·`substr` / `Array`: `size`·`is_empty`·`append`·`push_back`·`pop_back`·`clear`·`has`·`find`·`erase` / `Dictionary`: `size`·`is_empty`·`has`·`get`·`keys`·`values`·`erase` / `Vector3`: `lerp`·`distance_to`·`normalized`·`length`)일 때만 허용. 타입 없는 변수(`var x = …`)의 멤버 호출 = 위반 |
| S4-G2 Object 메서드 | 어떤 수신자에도(`self` 포함) `set`·`get`·`set_meta`·`get_meta`·`has_meta`·`emit_signal`·`connect`·`disconnect`·`notification`·`has_method`·`call`·`callv`·`call_deferred`·`set_deferred`·`free`·`queue_free`·`set_script`·`get_script`·`get_class`·`is_class`·`get_property_list`·`get_method_list`·`propagate_call`·`get_instance_id` 금지(`Dictionary.get`은 S4-G1 ②로만) — `instance_from_id`·`Callable(`도 금지 |
| S4-G3 람다·Callable | 식 자리의 `func(…)`(람다)·`Array.map(func…)`·`.bind(` 금지. 예약 콜백은 **자기 메서드 이름 하나**를 `schedule(seconds, _on_tick)`의 둘째 인수로만 넘긴다(파사드가 다시 확인 — §5.12.2) |
| S4-G4 노드 문법 | `$`·`%`(노드 경로 축약), `@onready`·`@export`·그 밖 모든 주석(annotation), `signal`, `class`(내부 클래스), `static`, `await`, `while`, `break` 없는 무한 반복 구성 금지 |
| S4-G5 견본 | 통과·거부 견본 쌍을 MODULE_SYSTEM MT-190(`modules_text/scripts/grammar_ok_*`·`grammar_bad_*`)이 고정한다. 문법을 넓히는 것은 이 표 + `module_script_rules.json` + 견본 쌍을 함께 고치는 Core 변경 |
| S4-G6 멤버 초기화식(v0.9.13 — Queen D-086 RA-02) | 멤버 변수(`var`) 초기화식은 **상수 식만** — 리터럴 · `const` 이름 · 값 타입 생성자(인수도 상수 식) · 그 연산. 자기·전역 함수 호출 · 메서드 호출 · `var` 멤버 참조는 금지 — 위반 = `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER` + `details.rule = member_init`(v0.9.14 — Queen D-088 CR-FS1, 구현 `ScriptSourceScanner`, MODULE_SYSTEM §3.4.9 S-4 행·§6.4 H-3 ⑧). 까닭: 멤버 초기화식은 Core의 `new()` 안에서 돌아 훅 메서드 계측(시간·오류 수 — MODULE_SYSTEM S-9) **밖**에서 실행된다(R-α 재현). 같은 결정의 둘째 몫 = `ModuleScriptLoader.instantiate`의 `new()`도 HookHost 계측 안에서(§5.12.4). 스캐너·견본 = P4-FS 단계 6(MODULE_SYSTEM §6.4 S-4와 같은 커밋) |

MODULE_SYSTEM §6.4 H-3이 더한 규칙(같은 규칙 파일): ① 재귀 금지(자기 메서드 호출 그래프에 고리 없음 — 직접·간접) ② `for` 중첩 ≤ 2, `range()` 인수는 상수 ≤ 1,000 → 한 호출당 반복 상한 10⁶ ③ `str_to_var`·`bytes_to_var*`·`Object`·`ClassDB`·`Engine`·`JavaScriptBridge` 금지 ④ **`_static_init`·`static` 금지 — 로드 부작용 0**(BRIEF §8 B2: `load()`만 해도 정적 초기화가 돈다) ⑤ 문자열 리터럴에 `res://`·`user://` 금지. 검사기는 `ScriptSourceScanner`(domain, 텍스트만).

#### 5.12.4 로드·호출 순서

> **컷신 대체(2026-11-29, Queen — DM-GD-14)**: `CutsceneHook`을 쓸 수 없을 때(OD-25 0종·`HOOK_LOAD_FAILED`·S-9 위반) HookHost는 훅 없이 `<module_id>.cutscene.<script_id>.1`부터 키가 없을 때까지 차례로 그림 카드 위 자막으로 보여 준다(DATA_MODEL §3.2). 오프닝·엔딩 이야기가 훅 유무와 관계없이 사라지지 않는다. **v0.9.11(Queen D-074 Q-P4-9)**: 이 대체는 **실패 경로 전용**이다 — 데이터가 컷신(`script_id`)을 선언했는데 훅을 쓸 수 없을 때(`HOOK_LOAD_FAILED`·S-9·시간 초과)만. 컷신을 선언하지 않은 자리(`intro_cutscene: null` 등)는 컷신 없이 진행한다(UI_UX_SPEC §2.4 같은 규칙 — U-UX-20 해소).

```mermaid
sequenceDiagram
    autonumber
    participant Val as ModuleValidator (부팅)
    participant SM as SceneManager
    participant HH as HookHost (presentation/hook_host)
    participant SL as ModuleScriptLoader (presentation/hook_host)
    participant Hook as 모듈 스크립트 (HubPresentationHook 하위)
    Val->>Val: S-1~S-4, S-7 — 파일 목록·소스 텍스트만 검사(로드 안 함 — load = 코드 실행). external이면 .gd 존재만으로 오류
    Note over Val: S-5·S-6(로드 검사)은 CI(FULL 프로필, ModuleProbePort)가 출시 전에 이미 확인
    SM->>HH: 허브 씬 준비 완료(world_id)
    HH->>SL: instantiate(module_root, trust_level, decl, &"hub_presentation")
    SL->>SL: trust == builtin? → load(path) → is_abstract()==false · can_instantiate() · get_base_script() 사슬에 hook_bases 경로 (S-5·S-6, 훅 첫 생성 때)
    SL-->>HH: ModuleScriptHook 또는 null(실패 → HOOK_LOAD_FAILED 보고, 그 훅만 끄고 기본 연출 — 모듈은 격리하지 않음)
    HH->>HH: HubFacadeImpl 생성(이 허브 씬만 감쌈) · 오류 수 기록
    HH->>Hook: on_hub_entered(facade, progress)
    HH->>HH: 오류 수 비교 → 늘었으면 훅 끄기(S-9)
    Note over HH,Hook: 허브를 떠날 때
    HH->>Hook: on_hub_exiting()
    HH->>HH: facade 무효화 · schedule 취소 · 훅 참조 해제
```

```gdscript
# presentation/hook_host/module_script_loader.gd
class_name ModuleScriptLoader
extends RefCounted
## trust_level != &"builtin" 이면 load()를 부르지 않고 null. 성공 시 expected_hook 종류의 훅 인스턴스.
func instantiate(module_root: String, trust_level: StringName, decl: ModuleScriptDecl, expected_hook: StringName) -> ModuleScriptHook: ...

# presentation/hook_host/hook_host.gd
class_name HookHost
extends Node
## 허브·컷신·대화 화면이 훅을 부를 때 거치는 유일한 길. 오류 수 비교·시간 제한·무효화를 맡는다.
func setup(services: AppServices, loader: ModuleScriptLoader) -> void: ...
func run_hub_entered(world: WorldDefinition, hub_root: Node3D) -> void: ...
func run_cutscene(world: WorldDefinition, script_id: StringName, context: CutsceneContext) -> void: ...   # 끝나면 cutscene_finished
func run_dialogue_line(world: WorldDefinition, npc: NpcDefinition, line_index: int, line_key: String) -> void: ...
func release_all() -> void: ...      # 씬을 떠날 때: 훅 정리·파사드 무효화·예약 취소
signal cutscene_finished(script_id: StringName, skipped: bool)
```

**v0.9.13 — P4 구현 기록·단계 6 결정**(위 여섯 시그니처 불변, 더하기만 — Queen D-084 CR-H5 · D-086):

| # | 내용 |
|---|---|
| HH-1 보조 이름(P4-H N-H01·N-H02) | `HookHost`: 컷신 `skip_cutscene()`·`is_cutscene_playing()`·`is_cutscene_fallback()` · 화면 연결 `set_cutscene_view(view: CutsceneOverlay)`·`set_dialogue_view(view: DialogueBox)` · 대화 끝 훅 `run_dialogue_finished(world, npc)` · 시간 진행 `tick()`·`get_hook_now_msec()` · 끈 훅 질의 `is_script_disabled(world_id, script_id)` · 시험·진단 `get_call_log()`·`get_line_log()`·`fallback_keys(module_id, script_id)`·`get_loader()`·`is_released()` · 파사드 구현이 부르는 `facade_*` 묶음(파사드 메서드마다 하나 — 모듈 스크립트는 이 이름을 모른다). `ModuleScriptLoader`: 생성자 `_init(rules: ModuleScriptRules = null, logger: BokoLog = null, scanner: Callable = Callable())`(조립 루트는 인수 없이 만들고 HookHost `setup`이 services의 규칙·로거를 넣는다) · `set_rules`·`get_rules`·`set_logger` · `last_failure()`·`get_loaded_paths()`·`get_scanned_paths()`·`clear_cache()` · 정적 `resolve_path(module_root, rel)` |
| HH-2 수명(P4-G CR-G2 · N-G04·N-G05 · P4-H N-H19) | HookHost는 **허브 전환마다 SceneManager가 새로 만든다**(이름 `HookHost`, 조립 루트 `CompositionRoot.make_hook_loader` → App → `SceneManager.set_hook_loader`로 받은 로더로 `setup`) — 허브 루트가 `setup` 안에서 부모가 없을 때만 자식으로 붙이고, 아니면 SceneManager가 붙인다(§7.2). `release_all()`은 **두 번 불려도 안전**(허브 teardown · §7.4 S2 ① · 허브 `_exit_tree`가 모두 불러도 `on_hub_exiting` 1번). "이번 실행 동안 다시 시도하지 않음"(끈 훅)·진행 스냅샷(`on_progress_changed`)은 HookHost가 아니라 **실행 범위**(AppServices 메타 `boko_hook_run_state` — 메모리만, 저장 안 함)에 둔다 |
| HH-3 시간 상한(Queen D-084 Q-H1·Q-H2) | 훅 호출 하나가 50 ms를 넘으면 코드 없는 WARN, **500 ms를 넘으면 그 훅을 끄고 코드 = `HOOK_TIMEOUT`**(MODULE_SYSTEM S-9 — 느린 호출 전용 코드는 두지 않는다). 컷신 60 s 상한을 넘으면 **강제 종료하고 흐름을 잇는다** — 대체 카드(Core 그림 카드 + 자막 키 차례)를 처음부터 다시 틀지 않는다(이미 60 s 이야기를 보여 줬다). 대체 카드 = 실행 오류·500 ms 초과·로드 실패(`HOOK_LOAD_FAILED`)일 때만(위 상자 Q-P4-9). 예약 `schedule` 최소 간격 0.05 s = 그보다 짧은 예약 거부(N-H05) |
| HH-4 파사드 문장 키(P4-H N-H06) | 파사드가 받는 문장 키 = 그 모듈 이름 영역(`<module_id>.`)만 — Core·다른 모듈 키는 거부(훅이 다른 출처 문장을 빌려 쓰지 않게) |
| HH-5 생성도 계측 안(Queen D-086 RA-02 — 구현 P4-FS 단계 6) | `ModuleScriptLoader.instantiate`의 `new()`(멤버 초기화식이 도는 곳)를 HookHost의 시간·오류 계측(`_guard`와 같은 S-9 비교) **안에서** 부른다 — 오류가 늘거나 500 ms를 넘으면 그 훅을 끈다. 같은 결정의 첫 몫 = 멤버 초기화식 상수만(§5.12.3 S4-G6). v0.9.14 보조: 생성 계측 기록 = `get_create_log() -> Array[Dictionary]`(`{script_id, ms, errors, created}` — 호출 기록 `get_call_log`와 따로, 기존 시험의 차례·개수 뜻을 바꾸지 않게 — P4-FS N-FS05). 훅 시간에서 트리 일시정지 동안은 뺀다(D-088) |
| HH-6 내보낸 빌드(Queen D-086 RA-03 — MODULE_SYSTEM §3.6.1 그대로, 구현 P4-FS) | 내보낸(템플릿) 빌드의 builtin 모듈은 `.gd` 원문이 없고 `.gdc` + 엔진 `.remap`만 있다(export-pack 실측). 로더는 **원문을 읽을 수 있으면** 런타임 S-4를 검사하고, **읽을 수 없으면 런타임 S-4를 건너뛰고 CI 보증**(출시 전 FULL PASS)에 기댄다(v0.9.14 보조 — `ModuleScriptLoader`의 정적 `source_policy`(인수 source_exists·exported_build·exporter_remap → StringName) · 정적 `is_exported_build` · CI 보증으로 받은 경로 `get_ci_trusted_paths()`. 원본 트리에서 원문이 없으면 거부 — 생략은 내보낸 빌드 + 내보내기 꼴 remap일 때만) — 그래도 **S-5·S-6(기반 상속·추상·생성 가능)은 그대로** 본다. 입구 probe의 텍스트 관문도 같은 규칙: 빈 글을 "통과"로 세지 않는다(못 읽음 = 검사 생략으로 따로 표시 — 두 경로의 실패 방향을 맞춘다). 실제 내보낸 빌드에서 오프닝 훅이 도는 실측을 남긴다(U-MS-18과 함께) |
| HH-7 `.remap` 확인(Queen D-086 RA-01) | 로더는 `load()` 전에 모듈 원본에 `<path>.remap`이 없는지 확인한다(있으면 `HOOK_LOAD_FAILED`, 실패 사유 `remapped` · 숨김 경로 = `bad_path` — v0.9.14, §5.5 v0.9.13 `.remap`·숨김 파일 규칙) |

### 5.13 `ModuleProbePort` — 로드가 필요한 모듈 검사 (MODULE_SYSTEM AP-4)

```gdscript
# core/application/ports/module_probe_port.gd
@abstract
class_name ModuleProbePort
extends RefCounted
## 실구현: core/infrastructure/module/godot_module_probe.gd. FULL 프로필(CLI·CI)과 런타임(월드 진입 마커 확인)만 쓴다.
## 부팅(BOOT) 검증은 이 포트를 부르지 않는다 — 씬·스크립트는 load()만 해도 코드가 돈다(BRIEF §8 B2).
## 호출자 책임: 대상이 builtin이고 보안 검사(MODULE_SYSTEM §3.6 1~3단계)를 통과했다. external 경로면 즉시 실패를 돌려준다.

## 씬을 로드해 SceneState로 노드 경로·타입을 읽는다(마커 검사 REF_MARKER_*). 로드 중 Logger 오류가 늘면 ok = false.
## v0.5: 같은 호출이 SceneState·Animation API로 씬 규칙(MODULE_SYSTEM §3.6.2a)을 적용해 rule_issues를 채운다 — 인스턴스화하지 않는다.
## 월드 진입(SceneManager §7.4 S5)도 인스턴스화 직전에 이 메서드를 부른다(캐시된 PackedScene — 추가 로드 없음).
## v0.6(AR3-101·102): SceneState.get_node_instance()가 있는 노드마다 그 PackedScene(가져온 .glb 포함)의 실제 resource_path가
##   모듈 안인지 보고 같은 규칙을 **재귀로** 적용한다(방문 집합·깊이 8). 하위 씬 위반은 instance_path를 붙여 rule_issues에 — MODULE_SYSTEM §3.6.2 ④
@abstract func probe_scene(path: String) -> SceneInspection
## 스크립트를 로드해 훅 계약을 확인한다: get_base_script() 사슬에 base_path가 있는가, is_abstract(), can_instantiate().
@abstract func probe_hook_script(path: String, base_path: String) -> HookScriptProbe

# core/application/ports/hook_script_probe.gd
class_name HookScriptProbe
extends RefCounted
var loaded: bool            # 컴파일 성공(깨진 스크립트도 load()는 non-null — A1 실측 → Logger 오류 수·can_instantiate로 판정)
var extends_base: bool      # S-5
var is_abstract: bool       # S-6
var can_instantiate: bool   # S-6
var error: BokoError
```

- `tools/module_validator`(tools 계층)는 presentation을 참조할 수 없고, `ModuleValidator`(application)는 `ResourceLoader`를 쓸 수 없다 → 로드 검사는 이 포트 뒤 infrastructure에 둔다. 훅 기반 클래스는 **경로 문자열**(`module_script_rules.json` `hook_bases`)로 비교하므로 infrastructure가 presentation 클래스 이름을 참조하지 않는다(§2.3 규칙 유지).
- 런타임 훅 생성(`ModuleScriptLoader`, presentation)은 같은 검사를 직접 하며 실패하면 그 훅만 끈다(§5.12.4).

### 5.14 Phase 1 서비스 공개 API — 원문 §13 P1 매니저 7개 (R2-009 · REQ-PROC-019 계약 확정 기록)

원문 §13 Phase 1 목표의 매니저 7개(GameManager·SceneManager·WorldManager·StageManager·ResourceManager·SaveManager·LocalizationManager)와 이들이 기대는 EventManager·SettingsService·새 포트 `CoreDataPort`의 **공개 API 정본**이다. Phase 1 구현자는 이 절과 §5.1~§5.10 포트만 보고 시작한다(원문 §15 「공유 인터페이스와 계약을 먼저 확정한 후 병렬 작업」, REQ-ARCH-012~015·021~024). 이 절을 바꾸는 것은 **계약 변경**이다 — 이 문서 변경 이력과 관련 ADR 개정 줄을 남기고, 이미 구현이 있으면 같은 Phase 안에 고친다(§13.2).

#### 5.14.0 공통 규칙

| 항목 | 규칙 |
|---|---|
| 형태 | application·infrastructure = `RefCounted`(AppServices 필드, Autoload 아님 — D-029). presentation = `Node`(`main.tscn` 셸의 자식) |
| 생성 | RefCounted는 `CompositionRoot.build(config)`가 §4.2 조립 순서대로 **생성자 주입**으로 만든다. SceneManager·UIManager·InputManager·AudioManager는 `main.tscn`에 미리 있는 노드이고 `App.boot(main)`이 `setup(...)`을 1회 부른다 |
| 의존 | 생성자(`_init`)·`setup()` 인수 = 의존 전부. 서비스가 다른 서비스를 찾아오는 코드(서비스 로케이터)·`App` 이름 참조 금지(presentation 디버그 대체 경로 §4.3만 예외) |
| 오류 | 값이 있는 요청 = `Result`(§5.1: `ok`·`value`·`error: BokoError`), 파일 I/O 한 번 = Godot `Error`, 여러 단계 결과 = 전용 결과 객체(`SaveLoadResult` — `status: StringName` + `errors`). **예외·`push_error`로 흐름을 바꾸지 않는다**(§8). `BokoError.code`는 아래 각 API 주석에 적힌 값만 쓴다 |
| 허용되지 않은 호출 | 상태 기계 밖 호출(예: PUZZLE이 아닌데 `leave_stage`)은 **아무것도 바꾸지 않고** `Result.failure(&"bad_transition")` + BokoLog WARN. 화면이 버튼을 꺼서 막고, 서비스가 이 규칙으로 한 번 더 막는다 |
| 신호 | 과거형·상태형 이름(`…_changed`·`…_finished`·`…_failed`). 인수는 값 객체 또는 복사본. 교차 관심사는 EventManager로 **중계**만 한다(§4.4) — 같은 사실을 다른 이름으로 두 번 보내지 않는다. 원본 신호와 중계 신호가 둘 다 있는 경우(SaveManager `write_failed`/`save_failed` 등)는 **받는 쪽을 나눈다**: 원본 = application 안, 중계 = presentation(§4.4 EV-1, v0.5) |
| 동기 | 모든 메서드는 동기(`await` 없음, §5 규칙). 시간이 걸리는 일(씬 로딩)은 요청 → 신호 완료이고, 세대 번호로 늦은 결과를 버린다(§6.4) |
| 프레임 구동 | RefCounted 서비스는 스스로 시간을 흘려보내지 않는다. `Main._process`가 매 프레임 `services.assets.poll()`·`services.stage_manager.poll()`(v0.9.9 — 초안 디바운스, Queen D-061 CR-G2: `save.poll()` 앞 — 만기 초안이 같은 프레임의 저장 디바운스에 실린다)·`services.save.poll()`을, 5 s마다 `services.platform.refresh_instance_lock()`을 부른다(테스트는 직접 호출 + `FakeClock`). Main은 `PROCESS_MODE_ALWAYS`라 **일시정지 중에도** 돈다(§7.1 표, v0.5) |
| Phase 열 "P" | 처음 구현하는 Phase. 그 전에는 메서드가 있되 `Result.failure(&"not_implemented")`(또는 빈 목록)를 돌려주고 Phase 보고서 "미구현" 목록에 오른다 — 임시 구현을 완료로 보고하지 않는다(원문 §16-5) |

#### 5.14.1 한눈에 — 계층 · 생성 위치 · 의존

| 컴포넌트 | 계층 · 파일 | 생성 | 생성자/`setup` 의존 | 연결 포트 | P | 대표 테스트 |
|---|---|---|---|---|---|---|
| GameManager | application `core/application/game/game_manager.gd` (+ `game_state.gd`, `route.gd`) | CompositionRoot(마지막) | SaveManager, WorldManager, StageManager, MissionService, PlatformPort, BokoLog, AppConfig | PlatformPort(종료·디버그 여부) | P1 | LK-T01, IT-SM-02·09, IT-SL-02 |
| SceneManager | presentation `presentation/app/scene_manager.gd` | `main.tscn` 노드 → `App.boot()`이 `setup()` | AppServices, ContentRoot, UIManager, OverlayRoot, InputManager | AssetLoaderPort | P1 | LK-T01·T02·T04, IT-MR-02·03 |
| WorldManager | application `core/application/world/world_manager.gd` (+ `world_card.gd`) | CompositionRoot | WorldRegistry, ModuleService, SaveManager, AssetLoaderPort, BokoLog | AssetLoaderPort(썸네일·entry_scene 해석) | P1 골격 · P4 | IT-MR-01·02 |
| StageManager | application `core/application/stage/stage_manager.gd` (+ `stage_session.gd`, `stage_card.gd`, `attempt_info.gd`) | CompositionRoot | WorldRegistry, BlockRegistry, MechanicRegistry, SaveManager, ProgressionService, MissionService, EventManager, ClockPort, BokoLog | ClockPort(실행 엔진), SaveStoragePort(SaveManager 경유) | P1 골격 · P3 · P4 | IT-SM-01~10 |
| ResourceManager | infrastructure `core/infrastructure/resource/resource_manager.gd` (`AssetLoaderPort` 구현) | CompositionRoot(`assets`) | AssetKeyTable, BokoLog, `instrument: bool` | 자기가 AssetLoaderPort | P1 | LK-T08·T09, PT-01 |
| SaveManager | application `core/application/save/save_manager.gd` (+ `save_load_result.gd`) | CompositionRoot | SaveStoragePort, ClockPort, EventManager, BokoLog | SaveStoragePort | P1 | SD-T12~T20, IT-SL-01~06 |
| LocalizationManager | application `core/application/localization/localization_manager.gd` | CompositionRoot | TranslationPort, CoreDataPort, PlatformPort, EventManager, BokoLog | TranslationPort, CoreDataPort | P1 | IT-LO-01~08, L10N-T01~T04 |
| EventManager | application `core/application/event/event_manager.gd` | CompositionRoot(포트 다음, 서비스 전) | 없음 | — | P1 | LK-T03 |
| SettingsService | application `core/application/save/settings_service.gd` | CompositionRoot | SaveStoragePort, LocalizationManager, PlatformPort, EventManager, BokoLog | SaveStoragePort, PlatformPort | P1 | SD-T03·T13, IT-SL-06, IT-LO-04 |

MissionService·ProgressionService(application, P4)는 이 절 범위 밖이다 — P1 CompositionRoot는 두 서비스를 위 "Phase 열" 규칙(`not_implemented`)으로 만든다. **P4 생성자·공개 API = §5.14.10**(v0.9.11 — Queen D-074 단계 0, 평가 사슬 StageOutcomeService 포함).

#### 5.14.2 `GameState` · `Route` · `GameManager` — 흐름 상태 기계와 전이표

```gdscript
# core/application/game/game_state.gd
class_name GameState
extends RefCounted
## 값 공간(enum)만 담는다. 현재 값은 GameManager가 쥔다. 상태마다 보이는 화면은 UI_UX_SPEC §2.3이 정한다.
enum Flow { BOOT, MAIN_MENU, WORLD_MAP, HUB, PUZZLE, RESULT, STUDIO }
## 겹침 상태 — Flow와 독립이고 동시에 여럿 켜질 수 있다(일시정지 위에 설정).
enum Overlay { PAUSED, SETTINGS }
static func flow_name(flow: Flow) -> StringName: ...      # 로그·테스트 표시용(&"hub" 등)
static func overlay_name(overlay: Overlay) -> StringName: ...   # v0.9 보조(P1-D) — &"paused" | &"settings"
```

```gdscript
# core/application/game/route.gd
class_name Route
extends RefCounted
## 주 화면 전환 요청 하나(값 객체 — 만든 뒤 고치지 않는다). GameManager가 만들고 SceneManager가 해석한다(§7.4).
## 모달(보상·일시정지·설정·대화·컷신 자막)은 Route가 아니다 — 규칙 GM-3.
enum Kind { MAIN_MENU, WORLD_MAP, HUB, PUZZLE, BOOT_ERROR, TEST_SCENE, STUDIO }
var kind: Kind
var world_id: StringName = &""            # HUB·PUZZLE
var anchor: StringName = &""              # HUB 도착 마커(last_location.anchor). 비면 world.json hub.player_spawn
var stage_id: StringName = &""            # PUZZLE
var session: StageSession = null          # PUZZLE — StageManager.open_stage()가 이미 만든 세션
var transition: StringName = &"cloud_wipe"   # &"cloud_wipe" | &"tile_flip"(허브↔퍼즐) | &"none" — UI_UX_SPEC §2.2
var args: Dictionary = {}                 # 화면 setup(services, args)에 그대로(예: {"first_run": true}, {"outro_mission": &"…"})
var error: BokoError = null               # BOOT_ERROR
var scene_path: String = ""               # TEST_SCENE만(디버그·test 프로필). 그 밖 Kind에서는 무시
var reason: StringName = &""              # 로그용 — &"continue" | &"enter_world" | &"leave_stage" | &"fallback" …
static func main_menu(p_args: Dictionary = {}) -> Route: ...
static func world_map() -> Route: ...
static func hub(p_world_id: StringName, p_anchor: StringName = &"") -> Route: ...
static func puzzle(p_session: StageSession) -> Route: ...   # v0.9: transition = &"tile_flip", world_id·stage_id를 세션에서 채운다
static func boot_error(p_error: BokoError) -> Route: ...
static func studio(p_args: Dictionary = {}) -> Route: ...    # (Core 0.4.0 — ADR-0029) args = {studio_id, open: &"list" | &"editor"}
static func test_scene(p_scene_path: String) -> Route: ...
func target_flow() -> GameState.Flow: ...   # 전환이 끝나면 될 Flow (BOOT_ERROR → BOOT, TEST_SCENE → MAIN_MENU 유지)
func to_dict() -> Dictionary: ...           # 로그·테스트 비교용(session 대신 stage_id)
static func kind_name(p_kind: Kind) -> String: ...   # v0.9 보조(P1-D) — "main_menu" … "test_scene", 범위 밖 = "unknown"
```

```gdscript
# core/application/game/game_manager.gd
class_name GameManager
extends RefCounted
## 게임 흐름 상태 기계. 화면을 직접 바꾸지 않는다 — 주 화면 전환은 route_requested로 요청만 하고(SceneManager가 수행),
## SceneManager의 on_route_finished 보고를 받고서야 Flow가 바뀐다. 전이표(아래)가 정본.
## 생성자에서 stages.stage_evaluated를 구독한다(성공 → RESULT, T8).
signal route_requested(route: Route)
signal state_changed(previous: GameState.Flow, current: GameState.Flow)
signal overlay_changed(overlay: GameState.Overlay, active: bool)   # PAUSED는 Main이 같은 호출 안에서 트리에 적용(GM-7, v0.5)

func _init(save: SaveManager, worlds: WorldManager, stages: StageManager, missions: MissionService,
		platform: PlatformPort, logger: BokoLog, config: AppConfig) -> void: ...

# --- 조회 ---
func get_state() -> GameState.Flow: ...
func has_overlay(overlay: GameState.Overlay) -> bool: ...
func get_pending_route() -> Route: ...          # 전환 중이면 그 Route, 아니면 null
func is_transitioning() -> bool: ...
func has_save() -> bool: ...                    # 메인 메뉴 「이어하기」 표시 = SaveManager.has_progress()
func is_first_run() -> bool: ...                # 진행 기록 없음 ∧ ui_state.tutorial_done == false
func get_current_world_id() -> StringName: ...  # HUB·PUZZLE·RESULT에서, 그 밖 &""
func get_last_result() -> StageResult: ...      # RESULT일 때 보상 화면이 읽는다(그 밖 null)
func get_last_grant() -> RewardGrant: ...

# --- 흐름 요청: 전이표 밖 = failure(&"bad_transition"), 전환 중 = failure(&"transition_busy") ---
func start() -> void: ...                                    # T1 — App.boot()의 마지막(§6.1)
func report_boot_failure(error: BokoError) -> void: ...      # T2 — Core 데이터·Core 카탈로그 실패(§8 "프로그래밍 버그")
func continue_game() -> Result: ...                          # T3 — code: &"no_save"
func finish_first_run() -> Result: ...                       # T4 — code: &"no_world"
func open_world_map() -> Result: ...                         # T5
func enter_world(world_id: StringName, anchor: StringName = &"") -> Result: ...   # T6 — code: WorldManager.check_enter의 값
func enter_stage(stage_id: StringName) -> Result: ...        # T7 — code: StageManager.check_open의 값, 통과하면 WorldManager.check_enter로 이번 실행 진입 실패(world_unavailable) 확인(v0.9.3 F-16)
func open_studio(args: Dictionary = {}) -> Result: ...                                      # T19 (Core 0.4.0 — ADR-0029)
func play_studio_stage(stage: StageDefinition, title_args: Dictionary = {}, back_args: Dictionary = {}) -> Result: ...   # T20
func set_studio_back(args: Dictionary) -> void: ...                                         # T20에서 돌아갈 Route.studio args를 바꾼다(완성한 뒤 = 목록으로)
func is_studio_play() -> bool: ...
func dismiss_result() -> Result: ...                         # T9 — 「다시 하기」: RESULT → PUZZLE(같은 세션, 씬 전환 없음)
func next_stage() -> Result: ...                             # T10
func leave_stage(to: Route.Kind = Route.Kind.HUB) -> Result: ...   # T11 — to ∈ {HUB, WORLD_MAP, MAIN_MENU}
func back_to_main_menu() -> Result: ...                      # T12
func open_test_scene(scene_path: String) -> Result: ...      # T13 — 디버그·test 프로필만. 릴리스 = failure(&"not_allowed")
func set_overlay(overlay: GameState.Overlay, active: bool) -> Result: ...   # T14·T15
func request_quit() -> void: ...                             # T16 — 세션 close → save.flush() → 잠금 해제 → platform.request_quit(0). 창 닫기 요청도 여기로(App)

# --- SceneManager가 부른다 ---
func on_route_finished(route: Route) -> void: ...            # Flow 확정 + state_changed. 대기 중인 Route가 아니면 무시
func on_route_failed(route: Route, error: BokoError) -> void: ...   # T18 대체 경로

# --- v0.9.13 보조(P4 — 더하기만, 기존 시그니처 불변) ---
## 월드맵 「이야기 보기」(Queen D-084 CR-U1 — P4-I1 N-I1-06, UI_UX_SPEC §2.4 다시 보기·WF-03) — 전이표 T6r
func replay_world_intro(world_id: StringName) -> Result: ...
## --unlock-all(AppConfig.dev_unlock_all)이 지금 효과가 있는가 = 디버그 빌드에서만 참(P4-G N-G11 — T6이 world_locked만 통과)
func dev_unlock_active() -> bool: ...

# --- v0.9.15 보조(P5 단계 0 계약 — 더하기만, 기존 시그니처 불변. 구현 P5-E1, 단계 0 = 스텁) ---
## 월드맵 「🎬 마지막 이야기」(UI_UX_SPEC §2.4 월드 완료 흐름 · WF-03) — 전이표 T6c
func replay_world_complete(world_id: StringName) -> Result: ...
## T8이 정해 두고 아직 쓰지 않은 월드 완료 흐름의 world_id(없으면 &"") — 규칙 GM-8. 쓰는 곳 = 보상 화면 「이야기」 한 줄(다시 계산하지 않고 읽음) · 시험 · 진단(v0.9.16 — P5-I0 CR-E1-2)
func get_pending_world_complete() -> StringName: ...
```

**전이표(정본)** — UI_UX_SPEC §2.2 흐름도·§2.3 상태 표와 같은 상태 이름을 쓴다.

| # | 현재 Flow | 호출 | 다음 Flow | Route / 하는 일 | 실패 코드 |
|---|---|---|---|---|---|
| T1 | BOOT | `start()` | MAIN_MENU | `main_menu({first_run: is_first_run()})` — 첫 실행이면 메인 메뉴 위에 `first_run` 화면 | — |
| T1d | BOOT | `start()` + `AppConfig.start_route`(디버그 빌드만) | HUB / PUZZLE / WORLD_MAP | `&"hub"` → 첫 등록 월드 `hub(…)`, `&"stage:<id>"` → `open_stage` 뒤 `puzzle(…)`, `&"world_map"` → `world_map()`(v0.9.13 — P4-G N-G12, MODULE_SYSTEM §8.1 시작 경로 문법에 이미 있음). 릴리스 빌드는 무시 + WARN → T1 | 시작 경로 실패 → T1 |
| T2 | BOOT | `report_boot_failure(e)` | BOOT | `boot_error(e)` | — |
| T3 | MAIN_MENU | `continue_game()` | PUZZLE 또는 HUB | `last_location.stage_id`에 초안이 있고 열 수 있으면 `open_stage` → `puzzle`, 아니면 `hub(world_id, anchor)`. 월드가 미등록·잠김이면 `world_map()`(MODULE_SYSTEM SV-7) | `no_save` |
| T4 | MAIN_MENU | `finish_first_run()` | HUB | `hub(WorldManager.get_first_world_id())` | `no_world`(열린 월드 0 — 메인 메뉴 유지 + 안내) |
| T5 | MAIN_MENU · HUB | `open_world_map()` | WORLD_MAP | `world_map()` | — |
| T6 | WORLD_MAP | `enter_world(id, anchor)` | HUB | `hub(id, anchor)` | `world_unknown` · `world_locked` · `world_unavailable` |
| T6c | WORLD_MAP · HUB(v0.9.19 — Queen D-116 CR-I0-3: 허브 일시정지 위 포함 — PAUSED를 먼저 지우고 요청) | `replay_world_complete(id)`(v0.9.15 보조 — P5, 구현 P5-E1) | HUB | T6과 같은 입구 검사 → `hub(id)` + `args = {play_cutscene: <world.json completion.cutscene>, cutscene_trigger: &"world_complete"}` · reason `replay_world_complete`. 허브는 이 인수면 **진행을 바꾸지 않고** 그 컷신을 trigger `world_complete`로 틀고 그 허브에 머문다(끝 화면·월드맵 이동 없음 — UI_UX_SPEC §2.4 다시 보기). 거절이면 Route 없음 | T6 코드 · `no_complete_cutscene`(그 섬에 완료 컷신이 없음) · `not_completed`(그 월드 완료 기록 없음 — 처음 보는 완료 컷신은 GM-8 흐름 몫) |
| T6r | WORLD_MAP · HUB(v0.9.19 — CR-I0-3, T6c와 같음. 허브 → 허브 Route는 SceneManager가 허브를 새로 짓는다 — 같은 월드면 자원 범위 유지. PUZZLE · 퍼즐 일시정지 = 그대로 `bad_transition`) | `replay_world_intro(id)`(v0.9.13 보조) | HUB | T6과 같은 입구 검사 → `hub(id)` + `args = {play_cutscene: <world.json hub.intro_cutscene>}` · reason `replay_world_intro`. 허브는 이 인수면 **진행을 바꾸지 않고**(첫 진입 기록·오프닝 판단 없음) 그 컷신을 튼다. 거절이면 Route 없음 | T6 코드 · `no_intro`(그 섬에 오프닝 컷신이 없음) · `not_entered`(첫 진입 기록 없음 — 처음 보는 오프닝은 첫 진입 흐름 몫) |
| T7 | WORLD_MAP · HUB · 시험 씬(v0.9.5 — Flow = MAIN_MENU이고 마지막 전환이 TEST_SCENE일 때, `AppConfig.profile ∈ {debug, test, dev_scene}`만 — T13과 같은 규칙. Queen D-056 C-4: P3에는 월드맵·허브 화면이 없어 디버그 시험 씬의 "견본 퍼즐 열기"가 퍼즐로 가는 길이다) | `enter_stage(id)` | PUZZLE | `StageManager.open_stage(id)` → `puzzle(session)`(`transition = tile_flip`). v0.9.5: P4 전까지 그 퍼즐에서 `leave_stage(HUB·WORLD_MAP)`은 그 화면이 없어 T18 대체 경로로 간다 — TEST_PLAN ES-T03·ES-T10의 그 목적지 행은 변형(원형 P4). 허브 경로를 P3로 당기지 않는다 | `stage_unknown` · `stage_locked` · `world_unavailable` · 시험 씬에서 그 밖 프로필 = `not_allowed` |
| T8 | PUZZLE | (`StageManager.stage_evaluated`, `result.success == true`) | RESULT | Route 없음 — 퍼즐 화면이 `state_changed`를 보고 보상 모달을 띄운다(GM-3). 실패한 평가는 PUZZLE 그대로. **v0.5(QD-12)**: `stage_evaluated`는 ENDING 진입 즉시(연출 전) 오므로 Flow는 연출 중에 이미 RESULT다 — 퍼즐 화면은 **연출이 끝난 뒤**(`session.run_finished`) 모달을 연다. 연출 중 일시정지·나가기는 RESULT에서 허용(T14·T11). **세션이 닫히는 중의 `run_finished`로는 보상 모달을 열지 않는다**: ENDING을 떠나는 모든 길(연출 완료·`stop()`·`reset()`·`restart()`·`close()`)이 `run_finished`를 정확히 1회 내므로(CODING_ENGINE EC-END2), `StageManager.close_stage()` 안(T10·T11·T14 ②·T16·T18 — `StageSession.is_closed()` 또는 `stage_closed` 직전)에서 온 것은 화면이 무시한다 — 결과는 이미 ENDING 진입 때 저장됐고(ST-1), 떠나는 화면에 모달을 띄울 이유가 없다. `reset()`·`restart()`(일시정지 메뉴 "다시 실행" 포함)로 연출을 건너뛴 경우도 모달 대신 다시 하기 흐름(T9와 같은 결과)으로 간다. **v0.9.15(P5 — GM-8)**: 같은 때 `grant.world_completed`가 있고 그 월드가 `completion.cutscene`·`completion.finale` 중 하나라도 선언했으면 대기 중인 월드 완료 흐름 = 그 world_id | — |
| T9 | RESULT | `dismiss_result()` | PUZZLE | Route 없음(같은 세션 — 보드는 Reset 상태로) | — |
| T10 | RESULT | `next_stage()` | PUZZLE 또는 HUB | 같은 미션에 다음 스테이지가 있으면 `close_stage(&"next")` → `open_stage` → `puzzle`, 미션이 끝났으면 `close_stage` → `hub(world, npc 마커)` + `args.outro_mission`(UI_UX_SPEC §2.2, REQ-MODE-904). **v0.9.15(P5 — GM-8)**: 대기 중인 월드 완료 흐름이 있으면 다음 스테이지를 열지 않고 `close_stage(&"leave")` → `hub(world, npc 마커)` + `args = {outro_mission(있으면), world_complete: {script_id, then}}` — 흐름 값을 쓰고 지운다 | 원인 그대로(v0.9.3 Queen D-046 Q-9 — 수정 F-03): `StageManager.check_open`의 code(`stage_unknown` · `stage_locked` · `world_unavailable`) → 통과하면 T7과 같은 GameManager의 `WorldManager.check_enter` 확인(이번 실행 진입 실패 = `world_unavailable`, user key `core.module.resting.title`) → `open_stage` 실패면 그 code. **어느 실패든** 세션을 닫고(`close_stage(&"leave")`) HUB로(지금 월드에 못 들어가면 WORLD_MAP — T11과 같음) + WARN 1 |
| T11 | PUZZLE · RESULT | `leave_stage(to)` | HUB · WORLD_MAP · MAIN_MENU | `close_stage(&"leave")` → 해당 Route. 허브 월드가 없으면(단독 실행 등) HUB 대신 WORLD_MAP. **v0.9.15(P5 — GM-8)**: to ∈ {HUB, WORLD_MAP}이고 대기 중인 월드 완료 흐름이 있으면 그 월드 `hub(world)` + `args.world_complete`(T10과 같은 값 — 미션 대사 없음)로 가고 흐름 값을 지운다. to = MAIN_MENU면 흐름 값을 버린다(다시 보기로 볼 수 있다 — DEBUG 1줄) | `bad_transition`(to가 셋 밖) |
| T12 | WORLD_MAP · HUB | `back_to_main_menu()` | MAIN_MENU | `main_menu()`. v0.9: 마지막 전환이 TEST_SCENE이고 Flow = MAIN_MENU(T13 시험 씬 중)일 때도 허용 — T13 "돌아올 때 `back_to_main_menu()`"와 맞춤(P1 구현) | — |
| T13 | MAIN_MENU | `open_test_scene(p)` | MAIN_MENU(유지) | `test_scene(p)`; 돌아올 때 `back_to_main_menu()` — Phase 1 게이트 「기본 씬 전환」의 시험 씬(LK-T01). v0.9: 허용 프로필 = `AppConfig.profile ∈ {debug, test, dev_scene}`(dev_scene = F6 단독 실행, 디버그 빌드 전용) | `not_allowed`(릴리스·bench) |
| T14 | HUB · PUZZLE · RESULT · 시험 씬(디버그 빌드 — `open_test_scene`, ES-T12 · v0.9.2 Q-E1) | `set_overlay(PAUSED, on/off)` | (같음) | Route 없음 — `overlay_changed`(→ Main이 트리 정지·해제, GM-7). 일시정지 중 허용 흐름 호출 = T5·T11·T12·T16 · T6r·T6c(v0.9.19 CR-I0-3 — 허브 일시정지 메뉴 위 배움 노트 🎬, `open_world_map`처럼 PAUSED를 지우고 요청). **떠나는 순서 고정(v0.5, QD-11)**: ① 일시정지 메뉴가 자기 오버레이를 닫는다(버튼 처리기 — 닫지 못한 경우 ③의 신호로 UIManager가 닫는다) ② PUZZLE·RESULT면 GM-4 `StageManager.close_stage()` → `ExecutionController.stop()`·`close()`(stop 보고서·세대++·CLOSED) ③ GameManager가 PAUSED를 지우고 `overlay_changed(PAUSED, false)` → Main이 **같은 호출 안에서** `get_tree().paused = false` ④ 그다음에야 `route_requested(route)` → `SceneManager.request()`. T16은 ③ 뒤 `save.flush()` → `platform.request_quit(0)`. 이 순서라 전환(S1~S7)은 언제나 **정지되지 않은 트리**에서 돈다 | `bad_transition` |
| T15 | BOOT 밖 전부 | `set_overlay(SETTINGS, on/off)` | (같음) | Route 없음 | — |
| T16 | 전부 | `request_quit()` | — | 열린 세션 `close_stage(&"quit")` → `save.flush()` → `platform.release_instance_lock()` → `platform.request_quit(0)`. 저장 실패는 로그만 남기고 종료. **창 닫기**: `App`이 `get_tree().auto_accept_quit = false`로 두고 `NOTIFICATION_WM_CLOSE_REQUEST`를 받으면 이 메서드를 부른다(v0.5, QD-12 — 디바운스 대기 중인 진행·초안도 flush로 남는다). ENDING 중이면 결과는 이미 ST-1로 저장돼 있다 | — |
| T17 | (전환 중) | 흐름 요청 무엇이든 | (그대로) | 없음 | `transition_busy` |
| T18 | (전환 실패) | `on_route_failed(route, e)` | 대체 | HUB 실패 → `WorldManager.report_entry_failure` + 토스트 `core.module.*` + `world_map()` / PUZZLE 실패 → 세션 close + 이전 Flow의 Route(HUB 또는 WORLD_MAP) / WORLD_MAP·MAIN_MENU 실패 → `boot_error(e)` / BOOT_ERROR 화면도 실패 → `platform.request_quit(3)`. **v0.9 구현 세부**: HUB 실패의 토스트는 GameManager가 직접 보내지 않는다(의존에 EventManager 없음) — 대체 `world_map()` Route의 `args = {notice_key: "core.module.resting.title", world_id}`로 월드맵 화면이 띄운다(Route.args = 화면 setup args). PUZZLE 실패의 "이전 Flow의 Route" = HUB·PUZZLE·RESULT → 허브(그 월드에 못 들어가면 월드맵), WORLD_MAP → 월드맵, MAIN_MENU·BOOT → 메인 메뉴. TEST_SCENE 실패 → `main_menu()`(시험 씬은 메인 메뉴에서만 연다) | — |
| T19 | WORLD_MAP | `open_studio(args)`(Core 0.4.0 — ADR-0029) | STUDIO | Route STUDIO. 열림 조건은 화면이 `StudioService.is_unlocked()`로 본다. 돌아가기 = T5 `open_world_map()`(STUDIO도 허용). 전환 실패 → `world_map()` |
| T20 | STUDIO | `play_studio_stage(stage, title_args, back_args)`(Core 0.4.0 — ADR-0029) | PUZZLE | `StageManager.open_studio_stage` — 레지스트리 밖 세션(`is_studio`). 보상 · 진행 · 초안 · `last_location` 없음(GM-5 예외). 떠나기(T10 · T11)는 언제나 `Route.studio(back_args)`, 메인 메뉴만 예외 |

| 규칙 | 내용 |
|---|---|
| GM-1 | Flow는 `on_route_finished()`에서만 바뀐다(씬 전환이 없는 T8·T9 제외). 그 전에는 `get_pending_route()`로만 보인다 |
| GM-2 | 한 번에 전환 하나(T17). 연타·겹친 요청은 거부되고, SceneManager의 `load_generation`이 늦은 로딩 결과를 버린다 |
| GM-3 | **Route = 주 화면만.** 보상(T8)·일시정지·설정·대화·컷신 자막 같은 모달은 presentation이 `state_changed`·`overlay_changed`를 보고 UIManager로 띄운다 — StageManager(application)가 UIManager(presentation)를 부르는 일이 없다(§2.3) |
| GM-4 | 퍼즐을 떠나는 모든 길(T10·T11·T16·T18)은 Route 요청 **전에** `StageManager.close_stage()` — 실행 중이면 stop 보고서 1개·세대++·초안 저장(§6.4·§6.6) |
| GM-5 | HUB·PUZZLE로 전환이 끝나면 `SaveManager.set_last_location(world, anchor, stage_id)`(PUZZLE이면 stage_id, HUB면 `&""`) → 이어하기(T3)의 근거(DATA_MODEL §12.3 `last_location.stage_id`) |
| GM-6 | PUZZLE·RESULT에서는 어떤 Script Hook도 부르지 않는다(MODULE_SYSTEM H-7) — HookHost는 허브 씬 안에만 있다 |
| GM-7 | **트리 일시정지의 소유자 = GameManager**(v0.5, Queen QD-11 — v0.4는 퍼즐 화면(일시적 콘텐츠)이 `get_tree().paused`를 켜서 허브 일시정지엔 소유자가 없고, 나갈 때 해제 신호를 받을 화면이 먼저 사라져 로딩 화면에서 영구 정지할 수 있었다 — AR3-003). PAUSED를 바꾸는 길은 `set_overlay(PAUSED, …)`와 T14 떠나기 ③뿐이고, **트리에 적용하는 코드는 `Main`(presentation/app/main.gd) 하나**다 — `overlay_changed(PAUSED, x)`를 받아 같은 호출 안에서 `get_tree().paused = x`(계층 검사 R-18). 같은 신호로 UIManager가 일시정지 메뉴를 열고 닫고, 퍼즐 화면은 `ExecutionController.pause(&"menu")`/`resume(&"menu")`만 부른다(트리를 만지지 않는다). 노드별 `process_mode`는 §7.1 표 — 상주 셸·SceneManager·오버레이는 ALWAYS라 일시정지 중에도 폴링·메뉴가 돈다. GameManager는 실행 엔진을 직접 부르지 않는다(떠날 때의 정지는 GM-4 `close_stage` 경유) |
| GM-8 | **월드 완료 흐름**(v0.9.15 — P5 단계 0 계약, 사용자 OD-26 · Queen D-095 Q-P5-3, 구현 P5-E1. 화면 규칙 = UI_UX_SPEC §2.4 "월드 완료 흐름 · 엔딩"): ① **정함**(T8) — `RewardGrant.world_completed`(DATA_MODEL §11.1 — 그 월드 완료 조건을 처음 충족한 결과)가 있고 그 월드 world.json이 `completion.cutscene` 또는 `completion.finale`(DATA_MODEL §8.2)을 선언했으면 대기 값 = 그 world_id ② **유지** — T9(다시 하기)·T14·T15 ③ **씀** — T10·T11(HUB·WORLD_MAP): 다음 스테이지를 열지 않고 그 월드 허브로, Route `args.world_complete = {script_id: <completion.cutscene — 없으면 &"">, then: &"ending"(finale이 참) \| &"world_map"}` — 쓰면 지운다 ④ **버림** — T11(MAIN_MENU)·T12·T16·T18·T7(다른 스테이지 열기). 허브(WorldHubController — args `world_complete`)는 진입 흐름에서 미션 대사(`outro_mission`, 있으면) → 컷신(trigger `world_complete`, `script_id`가 있으면 — 건너뛰기·대체 카드 = 오프닝과 같음) → 끝나면 신호 `world_complete_finished(world_id: StringName, then: StringName)`를 내고 **허브가 자기 UI 호스트(= 탐험 HUD)를 거쳐**(v0.9.16 — P5-I0 CR-E1-1, 구현 P5-E1 N-E1-01: 허브가 탐험 HUD의 덮개 통로로 끝 화면을 연다) `then = ending`이면 끝 화면 `ending {world_id}`(UI_UX_SPEC §2.1 #21)를 띄우고 그것이 닫히면, `then = world_map`이면 바로 `GameManager.open_world_map()`(T5 — 화면은 흐름 요청만, R-19 — 게이트 정거장과 같은 길). UI 호스트가 없으면(F6·시험) 허브에 머문다. 다시 보기(T6c)는 `play_cutscene` + `cutscene_trigger`로 — 흐름 값과 무관, 허브에 머문다. 진행·저장을 바꾸지 않는다(PS-1). module_id나 "마지막 월드"를 코드에 쓰지 않는다(R-8 — `finale`은 데이터) |

#### 5.14.3 `SceneManager` — 주 화면 교체의 유일한 수행자

```gdscript
# presentation/app/scene_manager.gd
class_name SceneManager
extends Node
## GameManager.route_requested의 유일한 수행자. ContentRoot 자식과 퍼즐 3D 호스트(CodingEditorScreen.get_3d_host())만 바꾸고
## UIRoot 주 화면은 UIManager.replace()로 바꾼다. 전환 절차·해제 순서·실패 처리 정본 = §7.4(ADR-0024).
signal transition_started(route: Route, generation: int)
signal transition_finished(route: Route, generation: int)
signal transition_failed(route: Route, generation: int, error: BokoError)

## App.boot()가 1회 — services.game.route_requested를 request에, transition_* 를 game.on_route_*에 연결한다.
func setup(services: AppServices, content_root: Node3D, ui: UIManager, overlay_root: CanvasLayer, input: InputManager) -> void: ...
## 새 전환을 시작하고 올린 load_generation을 돌려준다. 앞 전환이 아직 로딩 중이면 그 결과는 버려진다.
## 동기로 하는 일은 S1(세대·입력 잠금·연출 시작)뿐 — S2 이후는 call_deferred로 다음 유휴 시점에(SC-8, v0.5).
func request(route: Route) -> int: ...
func get_load_generation() -> int: ...
func is_transitioning() -> bool: ...
func get_current_route() -> Route: ...       # 마지막으로 끝난 전환(없으면 null)
func get_current_content() -> Node: ...      # ContentRoot의 현재 씬 루트, PUZZLE이면 호스트 안 PuzzleStage(테스트 LK-T01·T02)
func _process(_delta: float) -> void: ...    # 전환 중 load_finished 대기(폴링 자체는 Main이 assets.poll())
# --- v0.9.4 보조(P2-D N-D01 — Queen Q-B1. setup 시그니처는 그대로 두고 더함) ---
func set_audio(audio: AudioManager) -> void: ...          # App이 setup 뒤 1회 — 콘텐츠 args["audio"]로 넘길 셸 AudioManager
func set_perf_sampler(sampler: PerfSampler) -> void: ...  # App이 성능 오버레이를 붙였을 때만(디버그·벤치 프로필 — §4.1) — 콘텐츠 args["perf_sampler"]
func content_args(route: Route) -> Dictionary: ...        # S5에서 콘텐츠 루트 setup에 넘길 args = route.args 복사본 + input·audio(+ perf_sampler) — 아래 표 끝 열
# --- v0.9.9 보조(Queen D-061 Q-G3 · D-063 CR-H1 — P3-H, 더하기만) ---
const SCREEN_ROUTES: Array[Route.Kind] = [Route.Kind.MAIN_MENU, Route.Kind.BOOT_ERROR, Route.Kind.TEST_SCENE, Route.Kind.PUZZLE,
		Route.Kind.WORLD_MAP, Route.Kind.HUB]   # 화면이 있는 Route 종류 — v0.9.13: P4-G 단계 3이 WORLD_MAP·HUB를 더했다(그래서 일시정지 메뉴에 「섬으로」·「월드맵」이 저절로 나온다)
static func has_destination(kind: Route.Kind) -> bool: ...   # = SCREEN_ROUTES.has(kind) — 일시정지 메뉴는 목적지 화면이 있는 떠나는 항목만 보인다(D-061)
# --- v0.9.13 보조(P4-G N-G02·N-G04 · Queen D-084 CR-G4 · D-085 CR-K8 — 더하기만) ---
func set_hook_loader(loader: ModuleScriptLoader) -> void: ...   # App이 setup 뒤 1회 — 조립 루트 보조 make_hook_loader가 만든 것(AppServices는 presentation 타입을 담지 못한다 — §2.3)
func get_hook_loader() -> ModuleScriptLoader: ...
## HUB 입구 검사(§7.4 S5 — 인스턴스 전). 통과 = null. 실패 BokoError code = 원인: &"marker_missing" | &"marker_not_unique" | &"scene_rules" | &"probe_failed"
##   | &"scene_load_failed" | &"entry_scene_missing" | &"world_unknown"(args path·missing·repeated·codes·probe_code, 하위 씬 위반이 있으면 첫 위반의 instance_path·instance_of)
##   → GameManager T18이 args를 REF_ENTRY_SCENE_FAILED details로 옮긴다(details.reason = code)
static func check_hub_entry(world: WorldDefinition, path: String, packed: PackedScene, probe: ModuleProbePort) -> BokoError: ...
## v0.9.14 보조(Queen D-086 RA-06 · D-088 CR-FS1 — P4-FS): 입구 관문 — 진입 씬을 자원 관리자가 **로드하기 전**(§7.4 S3 앞). probe의 자기 로드 전 관문(숨김·.remap·
##   의존 닫힘 텍스트의 로드 위험 — MODULE_SYSTEM §3.6.2 ④)을 지난 뒤에만 로드해 SceneState 규칙(⑤)까지 본다. 통과 = null, ok == false → probe_failed(args.probe_code —
##   로드 전 관문이면 scene_load_unsafe), rule_issues → scene_rules(codes · 첫 하위 씬 위반 instance_path·instance_of). probe == null(시험 셸 기본) = 통과.
##   check_hub_entry(시그니처 그대로) = 이것 + 마커 확인(S5)
static func check_hub_entry_before_load(path: String, probe: ModuleProbePort) -> BokoError: ...
# --- v0.9.21 보조(Phase 7 — BUG-0094 P7-LK · BUG-0097 · BUG-0089 P7-I1 · 단계 6 미리 그리기 방어 P7-F, 정본 맞춤 P7-T2 · Queen D-155 — 더하기만, 위 계약 불변) ---
const GROUP: StringName = &"boko_scene_manager"   # 화면 · 콘텐츠가 이 노드를 찾는 그룹(keep_shaders_from — 그룹에 없으면 = 시험 단독, 아무 일 없음)
const WARMUP_METHOD: StringName = &"make_warmup"   # 화면 계약 선택 메서드 이름(아래)
func get_shader_keeper() -> ShaderKeeper: ...     # 앱 수명 ShaderKeeper 하나(SceneManager가 쥔다 — 시험 · 진단)
## 화면이 닫히기 전에(또는 재질을 만든 뒤) 자기 재질의 셰이더 키를 앱 수명 ShaderKeeper에 남긴다 — S2 자동 몫(떠나는 콘텐츠 · UIRoot, SC-9)과 같은 keeper ·
##   같은 규칙(키마다 재질 하나). 새로 쥔 키 수. 예: 보코 상태 3D 미리보기(미리보기를 만들 때 · 장착이 바뀔 때)
func keep_shaders_from(root: Node) -> int: ...
## 시험 · 진단 — 미리 그리기마다 {name, frame, keys, attached(덮개 아래 붙였나), drawn(붙인 틀이 실제로 그려져 키를 데워짐으로 적었나), skipped(계약 위반 원인 —
##   "has_parent" · "in_tree" · "reused" · "freed" · "not_a_node", 지켰으면 "")}(최근 WARMUP_LOG_MAX개 — v0.9.22: P7-F가 옛 drawn(= 붙였나)을 attached로 옮김)
func get_warmup_log() -> Array[Dictionary]: ...
func is_holding_cover() -> bool: ...              # 시험 · 진단 — S5를 마치고 첫 그리기를 기다리며 덮어 두는 중인가(SC-10 ②)
# --- v0.9.22 보조(Core 0.3.4 — P7-F 구현 · Queen D-159 · CR-F-4 · Q-F-1, 정본 맞춤 P7-T2 — 더하기만) ---
const WARM_SCREENS: Array[StringName] = [&"settings", &"learning_guide", &"character_status"]   # ④ 메뉴 화면 미리 읽기 대상(UIManager.SCREENS의 id)
## 시험 손잡이(transition_time_scale과 같은 꼴) — 미리 그리기가 그려졌나를 볼 "엔진이 그린 틀 수"(-> int)를 주는 Callable. 비면 Engine.get_frames_drawn(제품).
##   headless 시험이 최소화 창(그 틀이 안 그려짐) · 그려진 틀을 흉내 낸다
var frames_drawn_source: Callable = Callable()
## 시험 · 진단 — ④로 스레드 로딩을 요청한 메뉴 화면 씬 경로(아직이면 빈 것 · 화면 표에 없거나 파일이 없는 id는 빠짐)
func get_warmed_screens() -> PackedStringArray: ...
## 화면 계약 — 미리 그리기(선택 메서드 `make_warmup() -> Node`, v0.9.21 — 구현 P7-I1 · 방어 P7-F, ADR-0024 2026-12-21 개정): 새 콘텐츠 · 맨 위 화면이 가지면
##   SceneManager가 S5 다음 틀에 한 번 부른다(덮개 연출이 있는 전환만 — SC-10).
##   ① 돌려주는 것 = **그 부름에서 새로 만든 · 부모 없는 노드**(보통 own_world_3d SubViewport · UPDATE_ONCE) 또는 null(그릴 것 없음).
##      **소유는 SceneManager로 넘어간다** — SceneManager가 자기 아래(덮개 아래)에 붙여 한 번 그리고 다음 틀에 떼어 해제한다. 화면은 그 노드를 쥐거나
##      다시 쓰지 않는다(노드는 캐시하지 않음 — ADR-0024 결정 5).
##   ② **계약 위반**(이미 부모가 있음 · 앞서 넘긴 같은 노드를 다시 줌)이면 SceneManager는 경고 한 줄을 남기고 **그 노드를 건너뛴다 —
##      붙이지도 해제하지도 않는다**(남의 트리에 있는 노드를 떼거나 지우지 않는다). 전환은 그대로 끝난다.
##      (v0.9.22 — P7-F 구현) 위반 원인 다섯 = `has_parent` · `in_tree` · `reused`(이미 넘겨받은 노드 — 최근 WARMUP_TAKEN_MAX 32개 id) · `freed`(해제된 객체 — 화면이
##      첫 노드를 쥐고 다시 준 "같은 노드 재사용"은 실제로 이 꼴) · `not_a_node`. 경고는 화면 스크립트 · 원인마다 한 번(code `warmup_contract`) · 기록 칸 skipped.
##   ③ 그 노드 재질의 셰이더 키(ShaderKeeper.keys_under)는 ShaderKeeper에 남기고(앱 수명 — keep_shaders_from과 같은 길), "이 앱에서 미리 그림"(데워짐) 표시는 **그 노드가 실제로 한 틀 그려진 뒤에만**
##      한다 — 창이 최소화돼 그 틀이 그려지지 않았으면 표시하지 않고 다음 기회(다음 전환)에 다시 그린다. 이미 데워진 키뿐이면 그리지 않고 바로 해제한다
##      (넘겨받은 노드라 해제는 SceneManager 몫 — 틀을 더 쓰지 않음).
##      "그려졌나" = 붙일 때와 뗄 때의 엔진이 그린 틀 수(frames_drawn_source — 비면 Engine.get_frames_drawn)가 늘었나.
##      **headless 예외**(v0.9.22 — P7-F N-F-02 · Q-F-1 받음 D-159): 그린 틀이 하나도 없는 실행(headless — 그린 틀 수가 늘 0, 그리기 · 셰이더 컴파일 자체가 없다)은
##      붙였다 뗀 것을 그린 것으로 본다(다시 붙여도 얻는 것이 없고, 그대로 두면 headless에서 매번 다시 붙여 "두 번째 들어가기 = 미리 그리기 없음"이 깨진다).
##      창 제품 실행은 메인 메뉴를 그린 뒤라 0일 수 없다. headless 여부를 DisplayServer로 묻지 않는다(L1 — `DisplayServer.`는 platform 밖 금지).
##   덮개 연출이 없는 전환(시험 셸 · `none`)은 부르지 않는다. 예: 월드맵 화면 = 👕 보코 상태 미리보기(BUG-0089).
##   ④ **메뉴 화면 미리 읽기**(v0.9.22 — Core 0.3.4 BUG-0098 · BUG-0099, 구현 P7-F · CR-F-4 · D-159): 앱에서 **처음** 덮개 연출이 있는 전환(부팅 → 메인 메뉴)의
##      미리 그리기 차례(③과 같은 틀)에 **한 번**, WARM_SCREENS(⚙ 설정 · 📖 배움 노트 · 👕 보코 상태)의 화면 씬을 자원 관리자 **core 범위**(앱 수명 — §6.2)로
##      **스레드 로딩 요청**한다(request_async — 결과를 기다리지 않음 · 틀을 더 쓰지 않음 · 노드를 만들지 않음). 다 읽기 전에 그 화면을 열면 UIManager의 load가 같은
##      로딩을 이어받는다(예전과 같은 비용 — 같은 경로 = 같은 리소스 인스턴스, RM-1). 까닭 = 처음 여는 틀의 대부분이 그 씬 · 스크립트를 디스크에서 읽고
##      컴파일하는 일이었다(P7-F 5절 headless 탐침). 진단 get_warmed_screens. 덮개 연출이 없는 전환(시험 셸)은 하지 않는다.
##      **ADR-0024 "닫으면 해제"와 부딪히지 않는다**: 미리 읽는 것은 리소스(PackedScene · 스크립트)뿐 · core 범위 — 연 화면 노드는 예전처럼 닫으면 해제(RM-6 · 결정 5).
##      짝 고침(같은 결함 — P7-F): 📖 배움 노트 화면은 **탭 쪽 내용을 그 탭을 처음 고를 때 짓는다**(여는 틀 = 탭 단추 + 여는 탭 쪽 하나 — 노드 616 → 91).
```

```gdscript
# presentation/app/shader_keeper.gd
class_name ShaderKeeper
extends RefCounted
## (v0.9.21 기록 — BUG-0094 P7-LK, ADR-0024 2026-12-19 개정) 재질 셰이더 살려 두기. SceneManager가 **앱 수명 동안 하나** 쥔다(get_shader_keeper).
## 왜: Godot 4.7은 BaseMaterial3D · ParticleProcessMaterial · CanvasItemMaterial의 셰이더를 "같은 셰이더 키의 재질이 살아 있는 동안"만 둔다 — 장면을 떠나 재질이
##   모두 풀리면 다시 들어올 때 같은 셰이더를 다시 컴파일한다(macOS 호환 렌더러는 그때마다 프로세스 메모리가 는다 — soak 바퀴마다 +14 MB).
## 무엇: 키(서명 — 클래스 + bool · int 속성 값 + 객체 속성 있음/없음)마다 재질 하나를 끝까지 쥔다 — BaseMaterial3D = 텍스처 · next_pass를 뺀 얕은 사본 ·
##   ParticleProcessMaterial · CanvasItemMaterial = 원본 · ShaderMaterial = 파일 셰이더(resource_path 있음)의 Shader만. 쥔 것은 어디에도 붙이지 않고 바꾸지 않는다
##   (그림 · 접근성 설정과 무관). 노드 · 범위 캐시는 그대로 풀리므로 REQ-ARCH-013 잔존 0 · RM-1~RM-8 · LK-T11은 그대로다.
const MAX_HELD: int = 512                          # 상한 — 넘으면 더 쥐지 않고 over_cap_count()로 센다(SceneManager가 WARN 한 번)
func retain_from(root: Node) -> int: ...           # root 아래(내부 자식 포함) 모든 재질 → 새로 쥔 키 수(null이면 0)
func retain(m: Material) -> bool: ...              # 재질 하나(+ next_pass 사슬) → 새로 쥐었나
static func keys_under(root: Node) -> PackedStringArray: ...   # root 아래 재질의 셰이더 키(retain_from과 같은 훑기 · 쥐지 않음 — 미리 그리기가 새 키를 본다)
static func key_of(m: Material) -> String: ...     # 재질 하나의 키(파일 셰이더 = "shader:<경로>" · 그 밖 = signature) — 쥘 수 없는 종류 = ""
static func signature(m: Material) -> String: ...  # "클래스|값|값…"(BaseMaterial3D는 텍스처를 넣지 않는다 — 셰이더 키가 아님, 실측)
func held_count() -> int: ...
func over_cap_count() -> int: ...
func has_signature(m: Material) -> bool: ...
func held() -> Array[Resource]: ...                # 쥔 것 전부(시험 · 진단)
```

| Route.Kind | ContentRoot | UIRoot 주 화면(UIManager) | 자원 범위(§7.3) | 씬 루트 `setup(services, args)`의 args |
|---|---|---|---|---|
| MAIN_MENU | 메뉴 배경 3D(경로 제안 `presentation/menus/main_menu/menu_backdrop.tscn` — v0.9.23: 섬 위 보코(`MenuBoko`) + 구름, 화면 ↔ 3D = 그룹 `menu_backdrop`이 글 · 단추가 없는 자리를 받음) | `replace(&"main_menu")`, `args.first_run`이면 `push(&"first_run")` | `core` | `route.args` |
| WORLD_MAP | 월드맵 3D(`presentation/menus/world_map/world_map_3d.tscn` — v0.9.13: P4-U가 만든 그대로, `setup(services, {})`, 화면 ↔ 3D = 그룹 `world_map_3d` · v0.9.23: 고른 섬 위 보코(`MenuBoko`)) | `replace(&"world_map", route.args)`(v0.9.13 — T18 대체 경로의 `{notice_key, world_id}`가 여기로: 월드맵이 그 섬을 골라 두고 안내 토스트 1회) | `core`(+ 섬 썸네일은 `core`) | `{}` |
| HUB | `presentation/explore/world_hub.tscn`(core) + 모듈 `entry_scene` 인스턴스를 `HubContent`로 | `clear()` + HUD `explore_hud`(v0.9.11 — 화면 ID, Route `HUB`와 이름이 겹치지 않게. UI_UX_SPEC §2.1 #14) | `world:<id>` | `{world_id, anchor}` + `route.args` + `{input, audio, perf_sampler}`(v0.9.4 — TEST_SCENE 행과 같은 셸 키, P4에 HUB 화면이 생길 때 같은 `content_args`로) + **v0.9.11(Queen D-074 단계 0 목록 4)** `hook_host`(HookHost — §5.12.4) · `world`(WorldDefinition — 레지스트리의 정의) · v0.9.13 `content_scene`(입구 검사를 통과한 모듈 `entry_scene` PackedScene — 허브가 `HubContent`로 인스턴스) · 선택 `play_cutscene`(T6r 다시 보기) · `outro_mission`(T10) |
| PUZZLE | **비움**(D-037) | `replace(&"coding_editor")` → `get_3d_host()` 안에 `presentation/puzzle/puzzle_stage.tscn` | `stage`(+ `world:<id>` 유지) | `{session}`(+ 선택 `rig`: CharacterRig — 시험이 RecordingRig를 넣는다. v0.9.6 Queen D-057 CR-7 — 4인수 꼴 없음) + `content_args`의 셸 키 `input`·`audio`·`perf_sampler`(디버그·벤치 프로필만). **v0.9.9(Queen D-064 CR-M1)**: 화면(`coding_editor` args)도 같은 `perf_sampler`를 받는다 — PuzzleStage는 `controller.tick()`을 `add_script_usec(&"vm_sim", …)`, 화면은 `refresh_run_view()`를 `add_script_usec(&"editor", …)`로 재고 그 프레임의 VM 단계 수를 `set_vm_steps_this_frame`(PERFORMANCE_PLAN §1.2 `vm_sim_ms`·`editor_ms` — 허브 `player_ms`와 같은 꼴). 없으면(릴리스) 재지 않는다 — 벤치가 `_process`를 끄고 대신 부르지 않아도 된다 |
| BOOT_ERROR | 비움 | `replace(&"boot_error")` | — | `{error}` |
| TEST_SCENE | `route.scene_path` 인스턴스 | `clear()` | `stage` | `route.args` + `{input: 셸 InputManager, audio: 셸 AudioManager, perf_sampler: 오버레이 표본기(디버그·벤치 프로필만)}`(v0.9.4 — P2-D N-D01·Queen Q-B1: 시험 허브가 셸 문맥 스택(모달 UI_MODAL·전환 잠금)과 따로 놀지 않게 자기 InputManager를 만들지 않는다. 키가 없을 때만(F6·시험·벤치) 허브가 자기 것을 만든다. 모르는 키는 씬이 무시한다) |

화면 ID → 씬 경로 표의 정본은 UI_UX_SPEC §2.1이다(UIManager 상수 표가 그것을 옮긴다).

- **v0.9.13 — P4 구현 기록**(P4-G·P4-U, Queen D-084 Q-G2 · CR-U2 — 지금 코드 그대로): ① 여섯 Route 모두 화면이 있다(아래 P1 문단의 `screen_unavailable` 갈래는 SCREEN_ROUTES 밖 종류에만 남는다) ② **화면 표에 그 ID가 아직 없으면**(`world_map`·`explore_hud` — 화면 등록 = UIManager 표) 전환은 끝내고 UIRoot `clear()` + WARN `screen_unregistered` 한 번(T18 대체 경로 끝이 BOOT_ERROR로 번지지 않게 — P4-G N-G03). P4-U 등록 뒤로는 쓰이지 않는 방어 갈래이고, 남긴다(Q-G2 — 지우려면 SceneManager 소유자 변경) ③ `setup`이 `ui.set_content_provider(get_current_content)`를 건다 — 허브 일시정지 「🏠 출발점으로」가 콘텐츠의 `respawn()`을 부른다(CR-U2) ④ 덮개(`loading_overlay`)에 `set_transition(route.transition)` — 그림(cloud_wipe·tile_flip·움직임 줄이기면 페이드)은 덮개 몫(P4-U CR-G1 ②).
- **P1 구현(v0.9.3, F-19 — P1-E N-E09)**: 위 표 중 MAIN_MENU·BOOT_ERROR·TEST_SCENE만 화면이 있다. WORLD_MAP·HUB·PUZZLE Route는 S6에서 `BokoError{code: &"screen_unavailable"}`로 실패하고 GameManager가 T18 대체 경로를 탄다(그 화면이 생기는 P3·P4에서 이 분기를 지운다). TEST_SCENE은 `route.scene_path`가 없으면 `scene_missing`.

#### 5.14.4 `WorldManager` — 월드 쪽 읽기 질의

```gdscript
# core/application/world/world_manager.gd
class_name WorldManager
extends RefCounted
## 콘텐츠(WorldRegistry) + 진행(SaveManager.get_progress_view())으로 월드 카드·잠금·진입 가능을 계산한다.
## 저장을 고치지 않는다(잠금 해제 기록은 ProgressionService, MODULE_SYSTEM SV-4).
func _init(registry: WorldRegistry, modules: ModuleService, save: SaveManager, assets: AssetLoaderPort, logger: BokoLog) -> void: ...
func list_world_cards() -> Array[WorldCard]: ...               # 등록 월드(map.order → module_id, MODULE_SYSTEM §5.3) + 진행 기록 있는 미등록 월드("resting")를 끝에
func get_world_card(world_id: StringName) -> WorldCard: ...    # 없으면 null. WorldCard 필드 = MODULE_SYSTEM §5.5
func get_unlock_status(world_id: StringName) -> UnlockStatus: ...   # UnlockEvaluator(domain) — U-DM-09 간주 규칙 포함
func can_enter(world_id: StringName) -> bool: ...              # = check_enter(world_id).ok
## ok → value = RegisteredWorld. 실패 code: &"world_unknown"(미등록·격리) | &"world_locked" | &"world_unavailable"(이번 실행 진입 실패)
func check_enter(world_id: StringName) -> Result: ...
func get_entry_scene_path(world_id: StringName) -> String: ... # manifest.entry_scene → AssetLoaderPort.resolve(ref, root). 없으면 ""
func get_first_world_id() -> StringName: ...                   # 열린 월드 중 map.order 최소(T4). 없으면 &""
## SceneManager 진입 실패(T18): ModuleService.report_runtime_issue(phase = entry) + mark_unavailable(이번 실행 동안)
func report_entry_failure(world_id: StringName, issue: ModuleIssue) -> void: ...
```

P1 골격 = `list_world_cards`(상태 `open`·`locked`, 별 수는 저장 값 그대로)·`check_enter`·`get_entry_scene_path`·`get_first_world_id`·`report_entry_failure`. P4 = `resting` 카드·별 합계·`UnlockStatus.unmet` 안내 문장·월드 완료 상태.

- **P1 잠금 판정(v0.9, P1-D 구현 — UnlockEvaluator(P4) 전)**: 월드 = 저장 `progress.worlds[id].unlocked`(SV-4) ∨ "언제나 열림" UnlockSpec(`requires`가 비었거나 `always`뿐). 스테이지(StageManager) = 완료함 ∨ (`unlock` 없음 → `stage_list` 첫 스테이지는 열림, 그 밖은 바로 앞 스테이지 완료 — DATA_MODEL §7.2 기본) ∨ "언제나 열림" 꼴. 그 밖 조건은 잠금으로 두고 P4가 평가한다. `UnlockStatus.unmet`·`assumed`는 P1에 비어 있다.
- **P1 진행 읽기**: WorldManager·StageManager·GameManager는 `SaveManager.get_progress_view()`(§5.14.7 `ProgressView`)만 읽는다 — 저장을 고치지 않는다(SM-3). (v0.9의 임시 다리 `ProgressSnapshot`은 Phase 1 수정 라운드 F-06에서 지웠다 — 쓰던 읽기 둘 `get_stage_attempts`·`is_tutorial_done`은 ProgressView로 옮김, v0.9.3)

#### 5.14.5 `StageManager` · `StageSession` · `StageCard` — 스테이지 세션 열기·평가·닫기

```gdscript
# core/application/stage/stage_manager.gd
class_name StageManager
extends RefCounted
## 세션 열기(StageDefinition → BoardSimulation·실행 엔진 조립, 초안 복원) → 실행 결과 평가 → 보상 → 진행 → 저장 → 닫기.
## v1 열린 세션은 동시에 최대 1개. 화면을 부르지 않는다(GM-3) — 결과는 신호로만.
signal stage_opened(session: StageSession)
signal stage_evaluated(result: StageResult, grant: RewardGrant)   # 평가된 실행마다(실패 포함). 실패면 grant == null
signal stage_closed(stage_id: StringName, reason: StringName)      # reason: &"leave" | &"next" | &"quit" | &"error"

func _init(registry: WorldRegistry, blocks: BlockRegistry, mechanics: MechanicRegistry, save: SaveManager,
		progression: ProgressionService, missions: MissionService, events: EventManager,
		clock: ClockPort, logger: BokoLog) -> void: ...
func list_stage_cards(world_id: StringName) -> Array[StageCard]: ...   # manifest.stage_list 순서(WF-05)
func get_stage_card(stage_id: StringName) -> StageCard: ...            # 없으면 null
## ok → value = null. 실패 code: &"stage_unknown" | &"stage_locked" | &"world_unavailable"
## v0.9.3(Queen D-046 Q-8 — 수정 F-16): 여기의 world_unavailable = 그 스테이지의 월드가 레지스트리에 **없음**만(생성자에 WorldManager·ModuleService가 없다).
##   이번 실행 진입 실패(T18 WorldManager.report_entry_failure → ModuleService.mark_unavailable — 런타임 unavailable)는 GameManager가 WorldManager.check_enter로 확인한다(T7·T10).
##   check_open만 부르는 쪽(P4 스테이지 선택 화면 등)은 WorldManager도 함께 본다. v0.9.11(Queen D-074 Q-P4-2): StageManager에 WorldManager 의존을 **더하지 않는다**(U-AR-23 해소)
func check_open(stage_id: StringName) -> Result: ...
## 열린 세션이 있으면 먼저 close_stage(&"next"). ok → value = StageSession(초안이 있으면 ProgramModel에 복원)
func open_stage(stage_id: StringName) -> Result: ...
func open_studio_stage(stage: StageDefinition, title_args: Dictionary = {}) -> Result: ...   # (Core 0.4.0 — ADR-0029) 레지스트리 밖 세션(is_studio) — 잠금 · 초안 · 보상 · 진행 없음
func get_session() -> StageSession: ...       # 없으면 null
## 실행 중이면 controller.close()(stop 보고서 1개·세대++) → 초안 저장(편집 원본 get_program().to_dict() → SaveManager.put_draft + save_now — v0.5 Dictionary API) → stage_closed.
## 세션이 없으면 아무것도 하지 않는다(두 번 불러도 안전).
func close_stage(reason: StringName = &"leave") -> void: ...
# --- v0.9.9 보조(Queen D-061 CR-G2 — P3-G N-G03·N-G08, 더하기만) ---
var allow_experimental: bool = false   # 디버그 빌드 = 실험 블록 검증 허용 → 세션 → 컨트롤러(조립 루트가 platform.is_debug_build()로 넣는다)
var allow_locked: bool = false         # v0.9.13 보조(P4-G N-G11) — --unlock-all(디버그 빌드 ∧ 개발 저장): check_open·open_stage가 stage_locked만 통과(unknown·unavailable은 그대로, 카드 표시 불변)
func poll() -> void: ...               # Main이 매 프레임(§5.14.0) — 초안 디바운스(1.5 s) 만기면 put_draft 1회
func is_draft_pending() -> bool: ...   # 시험·진단 — 초안 디바운스가 기다리는 중인가
```

```gdscript
# core/application/stage/stage_session.gd
class_name StageSession
extends RefCounted
## 열린 스테이지 하나의 상태 묶음. 퍼즐 화면(CodingEditorScreen·PuzzleStage)은 Route.session으로 이것만 받는다.
signal program_changed()                                      # 편집 → StageManager가 초안 저장 디바운스(SaveManager.put_draft)
signal run_started(generation: int, started_by: StringName)   # controller 신호 중계(stats.runs_total — Stop한 실행도 셈)
signal run_concluded(report: RunReport)                       # controller 신호 중계(ENDING 진입 즉시) → StageManager가 평가·보상·저장(ST-1, v0.5)
signal run_finished(report: RunReport)                        # controller 신호 중계(연출 뒤 또는 연출 건너뛰기 — EC-END2) — 화면용(보상 모달은 이것 뒤, 단 세션이 닫히는 중이면 무시 — T8), 평가하지 않는다
signal hint_level_changed(level: int)
signal prepared(issues: Array[ValidationIssue])               # v0.9.9 보조(CR-G2) — prepare() 결과(검증 문제 목록). 화면이 검증 표시를 그린다
var stage: StageDefinition        # 읽기 전용으로만 쓴다
var world_id: StringName
## v0.9(P1-D 구현): StageManager만 만든다(화면·테스트 대역은 만들지 않는다). serial = 열린 세션 번호
func _init(p_stage: StageDefinition, p_world_id: StringName, p_program: ProgramModel, p_world: ProgramWorldPort, p_attempt: AttemptInfo, p_serial: int) -> void: ...
func get_program() -> ProgramModel: ...          # 편집 중 원본. 실행에는 duplicate_deep() 복사본을 넘긴다(§3.2)
func get_world() -> ProgramWorldPort: ...        # 이 세션의 BoardSimulation
func get_palette() -> PaletteSpec: ...
func get_limits() -> ExecutionLimits: ...        # ExecutionLimits.merge(Core 기본, stage.limits) — DATA_MODEL §7.11
func get_run_options() -> RunOptions: ...        # goal_evaluate = stage.goals.evaluate
## 표현 어댑터가 준비되면 1회: CommandDispatcher(presenter)·ExecutionDebugger·ExecutionController(§5.11)를 만든다.
## 두 번째 호출은 기존 컨트롤러를 그대로 돌려준다. 화면 = BoardPresenterAdapter, headless = InstantPresenter(HeadlessRunner).
func bind_presenter(presenter: CommandPresenterPort) -> ExecutionController: ...
func get_controller() -> ExecutionController: ...   # bind 전 null
func get_debugger() -> ExecutionDebugger: ...
func cloud_params() -> Dictionary: ...           # v0.9.9 Queen D-065 — 구름 발판 entity_id → 파라미터(아래 규칙). 화면 박자 구슬·예고와 디버거가 같은 값을 쓴다
# --- v0.9.9 보조(Queen D-061 CR-G2 — P3-G N-G03, 더하기만) ---
## StageManager가 생성 직후 1회: 실행 엔진 부품 + 편집 원본의 편집 문맥(ProgramModel.set_edit_context — CODING_ENGINE §3.9)
func attach_engine(blocks: BlockRegistry, mechanics: MechanicRegistry, clock: ClockPort, logger: BokoLog,
		allow_experimental: bool = false) -> void: ...
## 컨트롤러 prepare를 이 세션 값으로(편집 원본·세션 월드·한도·팔레트·RunOptions) → prepared(issues). bind 전이면 []. 화면·일시정지 메뉴 「다시 실행」이 부른다
func prepare() -> Array[ValidationIssue]: ...
## 다음 힌트 단계(1 → 2 → 3, 3 뒤는 3 유지). ok → value = HintDefinition(DATA_MODEL §7.8). 힌트가 없으면 failure(&"no_hint")
func request_hint() -> Result: ...
func get_hint_level() -> int: ...                # 이 세션 최고 단계(0 = 안 씀) → StageResult 입력
func get_attempt_info() -> AttemptInfo: ...      # 평가 입력(아래)
func is_closed() -> bool: ...
func get_serial() -> int: ...                    # v0.9 보조(P1-D)
func mark_closed() -> void: ...                  # v0.9 보조 — StageManager.close_stage()만 부른다
```

```gdscript
# core/application/stage/stage_card.gd — 스테이지 선택 화면 읽기 모델(WF-05)
class_name StageCard
extends RefCounted
var stage_id: StringName
var number: int                  # manifest.stage_list 안 위치 + 1
var title_key: String
var kind: StringName             # &"normal" | &"tutorial" | &"challenge"
var unlocked: bool
var unlock: UnlockStatus         # 잠긴 이유 안내
var completed: bool
var best_stars: int
var mission_id: StringName       # 없으면 &""
var has_draft: bool

# core/application/stage/attempt_info.gd — StageEvaluator 입력의 원천(세션 상태). 필드 뜻의 정본은 CODING_ENGINE §12(평가 입력 표)
class_name AttemptInfo
extends RefCounted
var attempt_index: int           # 저장 attempts + 1
var failures_before_success: int # 이 세션에서 성공 전 실패 수(끈기 보너스 — DATA_MODEL §11.1)
var step_mode_used: bool
var hints_used_max_level: int
## v0.9.5(Queen D-056 C-5): domain StageEvaluator에 넘길 값 객체를 만든다(domain → application 금지, §2).
## attempt_id는 비워 두고 StageManager가 채운다 — 시도 ID "<session_serial>:<generation>"의 세대는 보고서에 있다(ST-5)
func to_facts() -> AttemptFacts: ...

# core/domain/stage/attempt_facts.gd — v0.9.5(C-5) StageEvaluator 입력(domain 값 객체, 메모리 전용 — 저장하지 않는다)
class_name AttemptFacts
extends RefCounted
var attempt_index: int
var hints_used_max_level: int
var step_mode_used: bool
var failures_before_success: int
var attempt_id: String           # StageResult.attempt_id(DATA_MODEL §10.9)

# core/domain/stage/stage_evaluator.gd — 목표 판정(순수 정적 함수 — 결정적, 입력을 바꾸지 않는다. CODING_ENGINE §12.1)
class_name StageEvaluator
extends RefCounted
## v0.9.5(C-5): ended_by == stopped인 보고서 → null(평가·보상 대상 아님 — ST-2, TEST_PLAN SC-T11). 별(stars)은 StarRater(P4 — C-6)
## v0.9.9(Queen D-058 CR-B6 — P3-B N-B05·N-B06): exploration = true(즉시 실행) 보고서도 null(ST-2와 같은 거름). 필드 출처 — stars = 0(StarRater는 P4 평가 사슬이 채움) ·
##   step_mode_used = report.mode ≠ run ∨ attempt.step_mode_used · fixed_after_failure = 성공 ∧ failures_before_success > 0 · failure_code ← report.failure.code
##   (failure가 없는데 목표 미달이면 goals_not_met) · coins_collected = 끝 스냅숏의 수집된 coin(성공 여부와 무관 — 지갑 반영은 보상 계산이 성공만) · 빈 goal_status = 모두 충족
static func evaluate(stage: StageDefinition, report: RunReport, attempt: AttemptFacts) -> StageResult: ...
## 프로그램 끝 목표 미달의 FailureInfo(goals_not_met — CODING_ENGINE EC-G2, DATA_MODEL §10.6)
static func goals_not_met_failure(goal_status: Array[GoalStatus], snapshot: BoardSnapshot) -> FailureInfo: ...

# core/domain/stage/star_rater.gd — v0.9.6(Queen D-057 CR-18): 시그니처만, 구현 P4(ST-T). 공식 = DATA_MODEL §7.7
class_name StarRater
extends RefCounted
static func rate(stage: StageDefinition, result: StageResult) -> int: ...
```

| 규칙 | 내용 |
|---|---|
| ST-1 | **평가 경로 = `session.run_concluded(report)`**(v0.5, QD-12 — ENDING 진입 즉시, 연출 전) → (v0.9.11 Queen D-074 Q-P4-1: 아래 사슬은 `StageOutcomeService.conclude(session, report)` 한 호출 — §5.14.10, StageManager는 시도 ID 확인·`stage_evaluated`만) `StageEvaluator`·`StarRater`(domain) → 성공이면 `RewardCalculator.calculate(RewardInput)`(§6.5) → `ProgressionService.apply_success` → `MissionService.on_stage_completed` → `SaveManager.save_now(&"stage_success")` → `events.reward_granted`·`progress_changed` → `stage_evaluated`(§6.5). **이 사슬은 결과 연출이 시작되기 전에 같은 호출 안에서 끝난다** — 연출 중 나가기(T11)·창 닫기(T16)·크래시에도 성공·보상이 저장에 남는다. 실패면 `attempts`·통계만 갱신(`ProgressionService.record_attempt`) + `mark_dirty`(차감 없음, D-026) → `stage_evaluated(result, null)`. `session.run_finished`(연출 뒤)는 평가하지 않는다 — 화면이 보상 모달·실패 설명을 띄우는 신호다 |
| ST-2 | `ended_by = stopped`인 보고서는 평가하지 않는다(시도 횟수 그대로 — IT-SM-06, CODING_ENGINE U-CE-08) — `run_concluded`는 stop에서 나오지 않는다(ENDING에 들어가지 않으므로). 즉시 실행(채택 시)의 `exploration = true` 보고서도 평가하지 않는다 |
| ST-5 | **보상은 시도 ID 기준 멱등**(v0.5, QD-12): 시도 ID = `"<session_serial>:<generation>"`(`session_serial` = `open_stage`마다 1 오르는 앱 실행 안 번호, `generation` = `RunReport.generation`) → `StageResult.attempt_id`(DATA_MODEL §10.9). StageManager는 세션마다 확정한 시도 ID 집합을 쥐고, 같은 ID의 `run_concluded`가 다시 오면(구현 실수·중계 중복) 평가하지 않고 WARN — 같은 성공을 두 번 주지 않는다. 앱을 다시 켠 뒤에는 같은 시도가 다시 올 수 없고(실행 상태는 저장하지 않음, ST-3), 처음 클리어 보상은 저장의 `completed`·`best_stars`로 이미 한 번만 준다(DATA_MODEL §11.1) |
| ST-3 | 초안 = **편집 원본**(`get_program()`)만. 실행 상태는 저장하지 않는다(IT-SM-09, SD-T20) |
| ST-4 | 팔레트가 바뀐 초안의 금지 블록은 지우지 않고 편집기가 검증 문제로 보여 준다(MODULE_SYSTEM SV-6) |
| SS-1 | **세션이 실행 엔진을 조립한다**(v0.9.9 — Queen D-058 CR-E3 · D-061 CR-G2): `bind_presenter(presenter)` 1회에 CommandDispatcher(`logger`)·ExecutionDebugger(**`set_cloud_params(cloud_params())` 1회** — 한 단계 정보 "다음 박자", CODING_ENGINE §9.4 · `next_hint_level`)·ExecutionController(`logger`·`allow_experimental`)를 만들고 신호를 중계한 뒤 `prepare()` 1회. 화면은 이 세션의 질의(`get_controller`·`get_debugger`·`cloud_params`·`prepare`)만 쓰고 **월드 포트를 받지 않는다**(`get_world`는 PuzzleStage(3D 보드를 세션 월드에서 만든다)·세션 자신 같은 조립 쪽 몫 — §2.4 R-14 ②, C6-7) |
| SS-2 | **`cloud_params()`**(v0.9.9 — Queen D-065, R-α A11): 스테이지 `entities` 중 `cycle` 메커닉(v1 = `timed_platform` 구름 발판)마다 `entity_id → {파라미터 이름 → 값}`(메커닉 `param_defaults()` 위에 엔티티 `params`를 얹은 값. 이름은 CycleSpec `period_param`·`on_param`·`phase_param`이 가리키는 것 — `timed_platform`은 `period`·`solid_ticks`·`phase`, DATA_MODEL §6.2). **시뮬레이션이 판정에 쓰는 것과 같은 파라미터 대응**(TP-8)을 그대로 쓴다 — 키 이름을 따로 고정해 다시 조립하지 않는다(이름이 바뀌면 "다음 박자" 예고가 어긋남). 값은 `TimedPlatformRule.is_solid(params, tick)`에 그대로 넘기는 꼴이고, 화면의 박자 구슬·4상태 예고(UI_UX_SPEC §6.15)는 이 값과 표현 기준 `StepInfo.tick`(CODING_ENGINE §9.6 DBG-G4)으로 그린다. 구름이 없으면 빈 사전. 세션 동안 바뀌지 않는다(구름 파라미터는 불변 — CODING_ENGINE §8.2) |
| P | P1 골격 = `list_stage_cards`·`get_stage_card`·`check_open`·`open_stage`(정의 조립·초안 복원)·`close_stage`(초안 저장). P3 = `bind_presenter`·실행 연결 + domain `StageEvaluator.evaluate(stage, report, attempt.to_facts())`·실제 StageResult(v0.9.5 C-5·C-6 — StarRater 별 계산은 P4). P4 = 평가 사슬·보상·미션(ST-1 — v0.9.11: 사슬 본체 = StageOutcomeService, 생성자·`stage_evaluated` 불변, Q-P4-1) |

#### 5.14.6 `ResourceManager` — `AssetLoaderPort` 구현 (범위 캐시 · 스레드 로딩)

```gdscript
# core/infrastructure/resource/resource_manager.gd
class_name ResourceManager
extends AssetLoaderPort
## 범위(scope)별 캐시 + 스레드 로딩. 공개 메서드는 AssetLoaderPort(§5.9)가 전부다 — 호출자는 포트 타입으로만 본다.
## 수명 규칙의 정본 = 아래 RM-1~RM-8 + §7.3·§7.4(ADR-0024).
## instrument = true(디버그·벤치·test 프로필)일 때만 list_scope()·get_load_counts()가 값을 채운다.
func _init(asset_keys: AssetKeyTable, logger: BokoLog, instrument: bool) -> void: ...
```

| 규칙 | 내용 |
|---|---|
| RM-1 | **같은 경로 = 같은 Resource 인스턴스.** 여러 범위가 같은 경로를 요청하면 Resource 하나를 공유하고 범위마다 "쥠" 표시만 더한다. `release_scope(s)`는 s의 쥠만 지우고, **어느 범위도 쥐지 않은 경로만** 참조를 놓는다 → Core 자산은 월드를 바꿔도 다시 읽지 않는다(LK-T08, PT-01 "Core 재로드 0") |
| RM-2 | 범위 이름 = `AssetLoaderPort.SCOPE_CORE`(`&"core"`) · `AssetLoaderPort.world_scope(id)`(`&"world:<module_id>"`) · `SCOPE_STAGE`(`&"stage"`). 그 밖 이름 = 거부(`load_now` → null, `request_async` → 실패 결과) + WARN. `release_scope(&"core")`는 앱 종료 때만(그 밖은 무시 + WARN). v0.9(P1 구현): 포트에 "앱 종료" 신호가 없으므로 이 호출은 언제나 무시 + WARN이고, 앱 종료 = ResourceManager 객체 해제(참조가 모두 풀린다) |
| RM-3 | `request_async`는 언제나 request_id를 돌려주고, 결과 `load_finished(id, path, ok)`는 **그 호출 안에서 보내지 않고 다음 `poll()`에서** 보낸다(이미 캐시에 있어도) — 호출자가 신호를 연결하기 전에 결과를 놓치지 않게. 같은 경로의 동시 요청은 디스크 로드 하나로 합친다 |
| RM-4 | 스레드 로딩 = `ResourceLoader.load_threaded_request(path, "", false)` + `poll()`의 `load_threaded_get_status`/`load_threaded_get`. 실패(경로 없음·로드 오류) = `ok = false` + WARN(`&"scene"`). **미실측 주의(v0.5, AR3-018)**: 스크립트가 붙은 Core 씬(`world_hub.tscn`·`puzzle_stage.tscn`·`TEST_SCENE`)을 스레드에서 처음 로드·컴파일하는 경로는 4.7.2에서 재지 않았다 → Phase 1 첫 주 실측(U-AR-19). 문제가 있으면 Core 씬은 `load_now`·부팅 뒤 `core` 범위 사전 로드로 바꾸고 스레드 로딩은 모듈 자산(스크립트 없음 — D-030)만 — 호출자(SceneManager)의 계약(`request_async` → `load_finished`)은 그대로 |
| RM-5 | `resolve(ref, module_root)`: `core.<kind>.<name>` 자산 키 → `asset_keys.json` → `res://…` 또는 `procedural:<key>` / 그 밖 = AssetRef(모듈 상대, DATA_MODEL §1.6 — `..`·절대 경로·다른 모듈 경로는 `""`) |
| RM-6 | `PackedScene`·텍스처·오디오·메시를 쥘 뿐 **씬 인스턴스(Node)를 쥐지 않는다** — 노드 수명은 SceneManager(§7.4) |
| RM-7 | `poll()`은 `Main._process`가 매 프레임 1회. 노드를 만들지 않는다 |
| RM-8 | 문자열 조립 경로 `load`를 쓰는 core 파일 예외(계층 검사 R-11)는 이 파일과 ResModuleSource, GodotModuleProbe(§5.13 — v0.5 등록)뿐 — 규칙 파일 `exceptions`(§2.4). CoreDataLoader의 예외는 `ResourceLoader.list_directory` 나열 한 기호뿐이고 `load`는 포함하지 않는다(v0.8, D-042) |

범위 상수 `SCOPE_CORE`·`SCOPE_STAGE`·`world_scope()`는 포트(§5.9)에 있다 — 호출자가 범위 문자열을 조립하지 않는다.

#### 5.14.7 `SaveManager` · `SaveLoadResult` — 진행 저장 정책

```gdscript
# core/application/save/save_manager.gd
class_name SaveManager
extends RefCounted
## 진행 저장(slot_1)의 정책: 복구 순서·마이그레이션·검증·디바운스·읽기 전용. I/O는 SaveStoragePort(원자적, ADR-0007)만.
## 설정(settings.json)은 SettingsService가 같은 포트로 따로 다룬다 — 한쪽이 깨져도 다른 쪽이 산다.
signal loaded(result: SaveLoadResult)
signal written(reason: StringName)
signal write_failed(error: BokoError)           # EventManager.save_failed로도 중계(보호자용 토스트). presentation은 EventManager 쪽만 구독(§4.4 EV-1)
signal read_only_changed(read_only: bool)
signal conflict_detected(copy_name: String)     # v0.5(QD-13) — 쓰기 직전 지문 불일치 → 충돌 사본으로 저장(SM-8). 이름만(경로 아님)
const DOC: StringName = &"slot_1"
const DEBOUNCE_MS: int = 30000

## v0.9(P1 구현 — 더하기만): 마지막 선택 인수 migrator = 테스트 전용 마이그레이션 사슬을 넣는 유일한 길(SD-T10·T16·T29). 생략(null) = 제품 사슬
func _init(storage: SaveStoragePort, clock: ClockPort, events: EventManager, logger: BokoLog, migrator: SaveMigrator = null) -> void: ...
## 부팅 1회(§6.1). 복구 순서 = DATA_MODEL §12.5(본 → tmp → bak → 새 저장 + corrupt 보관). 어떤 경우에도 쓸 SaveData가 생긴다.
## v0.9: 두 번째 호출은 첫 결과를 그대로 돌려주고 WARN(다시 읽지 않는다)
func load_or_create() -> SaveLoadResult: ...
func get_data() -> SaveData: ...                  # 메모리 진행의 유일한 출처. 고치는 쪽은 SM-3의 application 서비스뿐. 불러오기 전 = null(SM-10)
func get_progress_view() -> ProgressView: ...     # 읽기 전용 질의(WorldManager·UnlockEvaluator·화면 읽기 모델). 불러오기 전 = 빈 진행의 보기(null 아님)
func has_progress() -> bool: ...                  # 스테이지·미션·월드 기록이 하나라도 있음
func is_loaded() -> bool: ...                     # v0.6(AR3-103) — load_or_create()가 끝났는가. false = NOT_LOADED, 쓰기 0(SM-10)
func is_read_only() -> bool: ...                  # 더 새 버전이 쓴 파일(M-5) 또는 충돌 모드(SM-8) — PRIMARY 쓰기 0
func has_conflict() -> bool: ...                  # v0.5 — 이번 실행에서 SM-8 충돌이 났는가(보호자 공간 안내)
func get_conflict_copy_name() -> String: ...      # v0.5 — 충돌 사본 파일 이름(예: "slot_1.conflict-1764400000.json"), 없으면 ""(보호자 안내 — 경로 아님, SM-6)
func is_save_unavailable() -> bool: ...           # v0.9.3(C-2) — 이번 실행이 SM-11 저장 안 하는 실행인가(저장 파일을 열 수 없음). is_read_only()와 따로
func mark_dirty(reason: StringName) -> void: ...  # 30 s 디바운스 시작(이미 대기 중이면 그대로). 읽기 전용(M-5)·저장 안 하는 실행(SM-11)이면 디바운스를 걸지 않는다(더러움만 기억)
## 즉시 원자적 쓰기. OK | ERR_UNAVAILABLE(읽기 전용 SM-2 · 읽지 않음 SM-10 · 저장 안 하는 실행 SM-11) | ERR_FILE_CANT_OPEN(v0.9.3 — 실행 중 PRIMARY를 열 수 없음,
##   SM-7 ③ 단서 → SM-5) | 포트 오류값. 실패해도 메모리 진행 유지 + write_failed(SM-5)
## v0.9(P1 구현 보충): 충돌을 **알아챈 그 호출** = ERR_FILE_ALREADY_IN_USE(포트 값 그대로 — 충돌 사본은 씀), 그 뒤 충돌 모드의 save_now·flush =
##   같은 사본을 갱신하고 ERR_UNAVAILABLE(PRIMARY 쓰기 0 — SM-2와 같은 값). conflict_detected·save_failed(save_conflict)·read_only_changed(true)는 1회.
##   포트 오류값 밖 두 값: 메모리 진행이 DATA_MODEL §12.3 검증 실패 = ERR_INVALID_DATA(쓰지 않음 — 다음 불러오기가 손상으로 보지 않게),
##   직렬화 결과 4 MiB(§1.5) 초과 = ERR_PARAMETER_RANGE_ERROR(SD-T19). 둘 다 SM-5 경로이고 더러움을 유지해 flush·다음 저장이 다시 시도한다
func save_now(reason: StringName) -> Error: ...
func poll() -> void: ...                          # Main이 매 프레임 — 디바운스 만기면 save_now(&"debounce")
func flush() -> Error: ...                        # 종료 요청: 더러우면 동기 저장(NOTIFICATION_WM_CLOSE_REQUEST — IT-SL-04). 읽지 않은 상태면 아무것도 안 하고 OK(SM-10)
## v0.5(AR3-016): 초안은 `boko.program` Dictionary로 주고받는다 — SaveManager는 ProgramModel·BlockRegistry를 모른다(변환은 StageManager: ProgramModel.to_dict()/from_dict)
func put_draft(stage_id: StringName, program: Dictionary) -> void: ...     # 편집 원본 to_dict() 결과, 상한 DATA_MODEL §12.3 → mark_dirty
func get_draft(stage_id: StringName) -> Dictionary: ...                    # 없음 = {}. 해석(from_dict) 실패 처리는 StageManager — 데이터는 지우지 않음
func set_last_location(world_id: StringName, anchor: StringName, stage_id: StringName = &"") -> void: ...   # GM-5
func reset_progress() -> Result: ...              # P6 보호자 「진행 처음부터」: slot_1.reset-<t>.json 보관 → 새 SaveData 원자 쓰기
## v0.9: 본체는 P1에 구현(SD-T28 ①이 읽지 않은 상태의 거부를 요구 — 화면은 P6). 실패 code: &"save_unavailable"(args.error = ERR_UNAVAILABLE —
##   읽지 않음 SM-10·읽기 전용 SM-2·저장 안 하는 실행 SM-11) | &"save_reset_preserve_failed" | &"save_reset_write_failed". 닉네임도 기본값으로 돌아간다
```

```gdscript
# core/domain/save/progress_view.gd — get_progress_view()의 반환(v0.9, P1-B 구현 질의 목록). 읽기 전용, 인수는 StringName, 목록·사전은 복사본
class_name ProgressView
extends RefCounted
func _init(data: SaveData = null) -> void: ...   # null = 빈 진행(불러오기 전)
func has_progress() -> bool: ...
func get_coins() -> int: ...
func get_xp_total() -> int: ...
func get_nickname() -> String: ...
func get_world_ids() -> PackedStringArray: ...
func has_world_record(world_id: StringName) -> bool: ...
func is_world_unlocked(world_id: StringName) -> bool: ...
func is_world_completed(world_id: StringName) -> bool: ...
func get_world_record(world_id: StringName) -> Dictionary: ...
func get_stage_ids() -> PackedStringArray: ...
func has_stage_record(stage_id: StringName) -> bool: ...
func is_stage_completed(stage_id: StringName) -> bool: ...
func get_stage_best_stars(stage_id: StringName) -> int: ...
func get_stage_record(stage_id: StringName) -> Dictionary: ...
func get_stage_attempts(stage_id: StringName) -> int: ...   # v0.9.3(F-06) — Stop 제외 시도 수(기록 없으면 0) — StageManager AttemptInfo
func stars_in_world(world_id: StringName) -> int: ...
func stages_completed_in_world(world_id: StringName) -> int: ...
func total_stars() -> int: ...
func get_mission_ids() -> PackedStringArray: ...
func get_mission_state(mission_id: StringName) -> StringName: ...   # 기록 없음 = &""
func is_mission_completed(mission_id: StringName) -> bool: ...
func get_mission_record(mission_id: StringName) -> Dictionary: ...
func owns_cosmetic(cosmetic_id: StringName) -> bool: ...
func get_cosmetics_owned() -> PackedStringArray: ...
func get_equipped(slot: StringName) -> String: ...
func has_achievement(achievement_id: StringName) -> bool: ...
func get_achievement_ids() -> PackedStringArray: ...
func get_stat(key: StringName) -> int: ...
func get_last_location() -> Dictionary: ...
func has_draft(stage_id: StringName) -> bool: ...
func get_ui_state() -> Dictionary: ...
func is_tutorial_done() -> bool: ...            # v0.9.3(F-06) — ui_state.tutorial_done — GameManager.is_first_run()의 둘째 조건
func get_achievement_unlocked_at(achievement_id: StringName) -> int: ...   # v0.9.19(Queen D-116 CR-I0-1 — P6-I0 CR-CS-5) 업적을 얻은 시각(유닉스 초 — achievements[id].unlocked_at). 없거나 꼴이 틀리면 0. 보코 상태 화면 날짜(UI_UX_SPEC WF-12)
```

```gdscript
# core/application/save/save_load_result.gd
class_name SaveLoadResult
extends RefCounted
var status: StringName      # &"loaded" | &"recovered_tmp" | &"recovered_backup" | &"created_new" | &"created_after_corrupt" | &"read_only_newer" | &"unavailable"(v0.9.3 — SM-11)
var migrated_from: int = 0  # 0 = 마이그레이션 없음, 아니면 원래 schema_version
var preserved: PackedStringArray = PackedStringArray()   # 보관한 파일 이름(slot_1.corrupt-<t>.json·slot_1.corrupt-<t>-tmp.json·slot_1.corrupt-<t>-bak.json, slot_1.v1.premigrate.bak) — 경로 아님
var read_only: bool = false
var notice_key: String = "" # 보호자용 안내 키(해요체, D-035). 없으면 ""
## v0.9(D-044 D44-1): 불러오기 안내의 **유일한 표시 경로** — SaveManager는 이 키를 위해 toast_requested를 보내지 않는다(부팅 중엔 화면이 없다).
##   메인 메뉴가 처음 열린 뒤 셸이 1회 notice 대화 상자(WF-14 §4)로 보인다. 값: "core.ui.notice.recovered_backup"(PRIMARY가 깨져 TEMP·BACKUP에서 되살림) |
##   "core.ui.notice.created_after_corrupt"(모두 손상 → 새로 시작) | "core.ui.notice.read_only"(M-5) |
##   "core.ui.notice.save_unavailable"(v0.9.3 SM-11 — 카탈로그 localization/<locale>/save.json). PRIMARY가 **없고** TEMP만 정상(5단계 중단 — 손실 없음)이면
##   recovered_tmp + ""(안내 없음). 실행 중 저장 실패 토스트(save_failed → toast_requested, UI_UX_SPEC §10.3)는 그대로
var errors: Array[BokoError] = []
```

| 규칙 | 내용 |
|---|---|
| SM-1 | 복구 순서·보관 이름·마이그레이션 단계의 정본은 DATA_MODEL §12.1·§12.5. `load_or_create()`는 끝까지 가고, 그 뒤 `get_data()`는 언제나 non-null |
| SM-2 | 읽기 전용(M-5): `save_now`·`flush`는 쓰지 않고 `ERR_UNAVAILABLE`, `put_draft`는 메모리에만. 플레이는 메모리 진행으로 계속되고 안내는 1회(SD-T12) |
| SM-3 | SaveData를 고치는 코드는 application 서비스(ProgressionService·MissionService·StageManager·GameManager의 `set_last_location`)뿐. presentation은 `get_progress_view()`·읽기 모델로만 본다 |
| SM-4 | 저장 시점(§6.5): 즉시 = 스테이지 성공(**ENDING 진입 즉시, 결과 연출보다 먼저** — ST-1, v0.5 QD-12)·미션 수락·꾸미기 구매/장착·스테이지 나감(초안)·종료 요청(`flush`) / 그 밖 = `mark_dirty`. 디바운스는 ClockPort 기준이고 세대 번호를 가진다 — 사이에 즉시 저장이 있었으면 대기 중인 디바운스는 버린다(SD-T18) |
| SM-5 | 쓰기 실패: 메모리 유지, `write_failed` + `events.save_failed`, 다음 저장 시점에 다시 시도. 연속 실패해도 게임을 멈추지 않는다(SD-T17) |
| SM-6 | 로그·결과 객체에 닉네임·OS 절대 경로를 쓰지 않는다(§8, D-011) |
| SM-7 | **쓰기 전 지문 대조**(v0.5, Queen QD-13 — AR3-005 2층 / **v0.7 기억 시점 — ARCH_REVIEW AR3-202**): 기억한 지문은 하나이고 언제나 "이 실행이 마지막으로 본 PRIMARY"다. ① `load_or_create()`가 PRIMARY를 **읽은 직후** `storage.get_fingerprint(DOC)`(크기·수정 시각·해시 — 없으면 `FP_ABSENT`, 손상이어도 그 파일의 실제 지문)를 기억한다. ② **성공한 PRIMARY 쓰기마다 바로 그 직후** `get_fingerprint(DOC)`를 다시 읽어 **그 쓰기 결과의 지문**을 기억한다 — `load_or_create()` **안의** 쓰기(마이그레이션 쓰기 M-4, 복구 쓰기 = TEMP·BACKUP에서 되살린 내용이나 손상 뒤 새 저장을 PRIMARY에 쓰는 경우)와 밖의 `save_now`·`flush`·`reset_progress` 모두. 모든 PRIMARY 쓰기는 `write_text_atomic(DOC, text, 기억한 지문)`이다. v0.6은 "`load_or_create()` **끝에** 기억"이라 그 안의 마이그레이션 쓰기가 아직 `""`(= `FP_ABSENT`, SM-10)로 불렸고, PRIMARY(옛 버전 파일)가 있으니 `ERR_FILE_ALREADY_IN_USE` → SM-8 — **스키마를 올린 첫 업데이트 뒤 모든 실행의 저장이 충돌 사본으로 가고 PRIMARY는 옛 버전에 머무는** 결함이었다(AR3-202, 회귀 SD-T29). ③ `ERR_FILE_ALREADY_IN_USE`(지문 불일치 — 다른 인스턴스가 썼다)면 SM-8 — `load_or_create()` 안에서 생겨도 같다(결과·`get_data()`는 끝까지 만들고 충돌 모드로 시작). **단(v0.9.3 수정 라운드 C-2)** 그때 `get_fingerprint()`가 `FP_UNREADABLE`이면(실행 중에 PRIMARY를 열 수 없게 됨 — 백신·권한) **충돌이 아니다**: SM-5 쓰기 실패(`ERR_FILE_CANT_OPEN`, `save_write_failed`, 덮어쓰기 0, 기억한 지문 그대로 — 다시 열리면 다음 저장 시점이 대조를 거쳐 쓰고, 그사이 남이 바꿨으면 그때 SM-8). 실행 중에는 "저장 안 하는 실행"(SM-11)으로 바꾸지 않는다(Queen Q-FX1-2 — SM-5는 다시 시도한다). ④ 그 밖 I/O 실패면 SM-5. 지문을 다시 기억하는 것은 **디스크 내용이 방금 쓰려던 바이트와 같을 때만**(v0.9.3 Queen D-048 C-1 — 검토 A-02: 남의 지문을 받아 그 진행을 덮어쓰지 않게): 지금 지문이 기억과 같거나 `FP_UNREADABLE`이면 그대로 · `FP_ABSENT`(PRIMARY 없음)이고 TEMP = 방금 쓰려던 텍스트(5단계가 끝내 실패 — §5.4 표)면 `FP_ABSENT` · PRIMARY = 방금 쓰려던 텍스트이고 읽기 앞뒤 지문이 같으면(5단계 rename이 실제로는 됐는데 실패로 보고됨) 그 지문 · 그 밖(1~4단계 실패 뒤 남이 PRIMARY를 바꿈)은 이전 지문을 그대로 두고 WARN `save_fingerprint_kept`(→ 다음 쓰기가 SM-8로 잡는다). application은 해시를 쓰지 않으므로 지문 형식을 풀지 않고 포트 읽기로 내용을 비교한다. `get_fingerprint()`가 있는 PRIMARY를 읽지 못하면 `FP_UNREADABLE`(§5.4) — 그 값으로는 언제나 불일치라 덮어쓰지 않는다. **불러오기 때** PRIMARY 지문이 `FP_UNREADABLE`이면 SM-11. 설정(`settings.json`)은 단일 인스턴스 잠금(§5.8 LK)만 쓴다 — 충돌해도 잃는 것이 진행이 아니다. **v0.6(AR3-103)**: 그래서 SettingsService만 `FP_UNCHECKED`로 쓰고(포트가 `&"settings"` 밖에는 거부 — §5.4), `load_or_default()` 전(잠금 `held` LK-5 포함)에는 설정도 쓰지 않는다(SM-10과 같은 규칙). SaveManager는 `FP_UNCHECKED`를 쓰지 않는다 |
| SM-8 | **충돌 모드**: PRIMARY를 **덮어쓰지 않는다**. 메모리 진행을 `write_aside(DOC, "conflict-<unix>", text)`로 `slot_1.conflict-<unix>.json`에 쓰고(이번 실행 동안 같은 이름을 계속 갱신, 사본은 최근 3개만 — 오래된 것부터 지움), `is_read_only() = true`·`has_conflict() = true`, `conflict_detected(name)` + `events.save_failed(BokoError{code: &"save_conflict", user_message_key: "core.parent.save_conflict"})` → 보호자용 토스트, 보호자 공간이 `get_conflict_copy_name()`으로 "다른 창에서 보코가 함께 켜져 있었어요. 이 창의 진행은 따로 보관했어요"(해요체, D-035)를 보여 준다. 아이의 플레이는 메모리 진행으로 그대로 계속된다. 충돌 사본은 복구 후보가 아니다(보호자가 고른다 — DATA_MODEL §12.1). **v0.9.3(Queen D-046 Q-3 — 수정 F-02)**: 충돌을 알아챈 그 호출에서 충돌 사본 쓰기까지 실패하면 이 실행의 진행은 어디에도 없다 — 그 호출에서 이어서 SM-5(`write_failed` + `events.save_failed(save_write_failed, core.ui.toast.save_failed)` + ERROR `save_write_failed`)를 보낸다(`save_failed`는 `save_conflict` → `save_write_failed` 두 번 — 사실이 둘). 더러움이 남아 다음 저장 시점(디바운스·`flush`)이 같은 사본을 다시 시도한다 |
| SM-9 | **종료 요청 = flush 후 종료**(v0.5, QD-12): 창 닫기(`NOTIFICATION_WM_CLOSE_REQUEST`)·메뉴 종료는 모두 T16 → `flush()`(더러우면 동기 저장 — 디바운스 대기분·초안 포함) → `release_instance_lock()` → 종료. 충돌 모드면 flush는 충돌 사본에 쓴다 |
| SM-10 | **읽지 않은 상태(`NOT_LOADED`)에서는 PRIMARY를 쓰지 않는다**(v0.6, ARCH_REVIEW AR3-103): `load_or_create()`가 끝나기 전 — 조립 직후·잠금 `held`(LK-5 — 읽지 않은 채 BOOT_ERROR → T16)·부팅 실패로 BOOT_ERROR가 된 실행 — 에는 `is_loaded() == false`이고 `save_now`·`reset_progress` = `ERR_UNAVAILABLE`(쓰기 0), `flush` = 아무것도 안 하고 `OK`(T16이 그대로 끝난다), `mark_dirty`·`put_draft`·`set_last_location` = 무시 + WARN 1회(`save`, `not_loaded`). 메모리 진행이 없으므로 **기본 SaveData로 PRIMARY를 덮는 길이 없다**. **이 거부는 외부 API(위 6개)에만 적용한다**(v0.7, AR3-202) — `load_or_create()` 안의 마이그레이션·복구 쓰기는 `is_loaded() == false`인 채 내부 쓰기 경로로 하며, SM-7 ①에서 이미 기억한 지문(읽은 직후)을 쓴다(`""`가 아니다). 2층 방어가 꺼지지 않게 하는 이중 장치: 기억한 지문은 `""`로 시작하고 포트는 `""`를 `FP_ABSENT`로 다룬다(§5.4) — 정상 경로에서는 `""`로 쓰는 일이 없고, 이것은 지문을 잃은 경우의 안전장치다 — 어떤 경로로든 지문 없이 PRIMARY 쓰기가 불려도 "**없을 때만 만들기**"가 되어, 파일이 있으면 `ERR_FILE_ALREADY_IN_USE` → SM-8 충돌 사본(덮어쓰기 0). `load_or_create()`가 파일 없음(`created_new`)으로 끝나면 기억하는 지문 = `FP_ABSENT`(첫 쓰기는 만들기만 — 그사이 다른 인스턴스가 만들었으면 충돌로 간다). 회귀 SD-T28 · SD-T29(v0.7 — 마이그레이션·복구 쓰기 뒤 일반 저장이 PRIMARY에) |
| SM-11 | **저장 안 하는 실행**(v0.9.3 수정 라운드 — Queen D-048 C-2, 검토 A-04: "열 수 없음(I/O 오류)" ≠ "깨짐" ≠ "충돌"): `load_or_create()`의 복구 순서(PRIMARY → TEMP → BACKUP)에서 **정상본보다 앞에 있는 사본이 있는데 열리지 않거나**(`read_text` = `io_error`) PRIMARY 지문이 `FP_UNREADABLE`이면 `status = &"unavailable"`·`notice_key = "core.ui.notice.save_unavailable"`·`is_save_unavailable() == true`. C-2 글자("PRIMARY가 있는데 열리지 않으면")보다 넓게 — 정상본 앞의 TEMP(5단계 중단 흔적 = 가장 새 진행일 수 있음)·BACKUP이 열리지 않아도 같다(되살리기 쓰기의 1단계가 TEMP를 덮고 3단계가 옛 BACKUP을 지우므로 — Queen Q-FX1-1 수용). 정상본 **뒤**에 있는 사본은 읽지 않으므로 평소대로. 그 실행은 읽을 수 있는 최선본(마이그레이션은 메모리에서만, 없으면 기본 SaveData)으로 플레이하되 **저장소 쓰기 계열 호출 0**(PRIMARY·충돌 사본·손상본 보관·보관본 정리 모두): `save_now`·`flush` = `ERR_UNAVAILABLE`, `mark_dirty`는 디바운스를 걸지 않음, `put_draft`·`set_last_location`은 메모리에만, `reset_progress` = `save_unavailable`. 열리지 않는 사본은 손상본으로 보관하지 않는다(복사도 같은 이유로 실패). 안내는 `notice_key` 1회(D44-1 경로 — 메인 메뉴가 처음 열린 뒤 notice 대화 상자) + WARN `save_unavailable` 1회 — `save_failed`·`toast_requested`·`read_only_changed`·`conflict_detected` 0. `is_read_only()`는 M-5·SM-8만 뜻한다(이 경우 false, `SaveLoadResult.read_only`도 false). 메인 메뉴의 저장 상태 줄은 원인별로 고른다 — `has_conflict()` → `core.parent.save_conflict` · `is_save_unavailable()` → `core.ui.notice.save_unavailable` · `is_read_only()` → `core.ui.notice.read_only`(이 순서 — 충돌도 `is_read_only()`가 참이므로, Queen F-20). 다음 실행에 다시 열리면 평소대로. 실행 중에 PRIMARY가 열리지 않게 된 경우는 SM-11이 아니라 SM-7 ③ 단서(SM-5) |

#### 5.14.8 `LocalizationManager` · `SettingsService` · 새 포트 `CoreDataPort`

```gdscript
# core/application/localization/localization_manager.gd
class_name LocalizationManager
extends RefCounted
## 카탈로그 읽기·검증·등록(TranslationPort)과 로케일 전환. 문장을 만들지 않는다 — 키+인수(§5.7).
signal locale_changed(locale: String)          # EventManager.locale_changed로도 중계

func _init(translation: TranslationPort, core_data: CoreDataPort, platform: PlatformPort,
		events: EventManager, logger: BokoLog) -> void: ...
## 부팅 1회(§6.1): localization/<locale>/*.json 전부 → 검증(LC-1·LC-2) → add_catalog(&"core", locale, messages).
## ko·en 둘 다 있어야 ok. ok → value = PackedStringArray(등록한 로케일). 실패 = Core 버그 → GameManager.report_boot_failure
## v0.9(P1 구현): 실패 error.code = &"core_catalog_invalid"(user_message_key "core.ui.notice.boot_failed"), 실패 Result.value = Array[BokoError] 문제 전부
##   (각 code = MODULE_SYSTEM §3.4 이름 — Core 전용 5개는 §3.4.12, args = file·key·line). 실패여도 LC-1을 통과한 로케일은 등록한다
##   (BOOT_ERROR 화면이 키 대신 문장을 보여야 하므로) — 결과는 여전히 ok = false
func load_core_catalogs() -> Result: ...
## 모듈 등록 단계(ModuleService, MODULE_SYSTEM §7.2). record.catalogs의 로케일마다 add_catalog(module_id, …)
func register_module_catalogs(record: ModuleRecord) -> Result: ...
## 위 둘의 공통 경로(테스트도 쓴다). 키 규칙·네임스페이스를 다시 확인하고 하나라도 어기면 등록하지 않는다
## v0.9: 실패 error.code = &"catalog_invalid"(register_module_catalogs도 같음), value = Array[BokoError] 문제 전부
func register_catalog(source_id: StringName, locale: String, messages: Dictionary) -> Result: ...
func unregister_source(source_id: StringName) -> void: ...       # translation.remove_catalogs(source_id)
## 지원하지 않는 로케일 = failure(&"locale_unsupported"). 같은 값 = ok(신호 없음). 바뀌면 translation.set_locale → locale_changed.
## 저장하지 않는다 — 설정 저장은 SettingsService.set_locale()이 이 메서드를 부른 뒤 한다.
func set_locale(locale: String) -> Result: ...
func get_locale() -> String: ...
func get_supported_locales() -> PackedStringArray: ...           # Core 카탈로그가 있는 로케일(v1 ["ko", "en"])
func resolve_initial_locale(saved_locale: String) -> String: ... # 설정 값 → 비거나 미지원이면 platform.get_preferred_locale() → "ko"·"en" 아니면 "en"(DATA_MODEL §12.4)
func translate(key: String, args: Dictionary = {}) -> String: ...   # application 쪽 문장(보고서 등). 화면은 tr()·auto_translate
func has_key(key: String, locale: String) -> bool: ...
func missing_keys(keys: PackedStringArray, locale: String) -> PackedStringArray: ...   # 검사·테스트용(L10N-T03)
# --- v0.9 보조(Phase 1 P1-C 구현 — 위 계약 불변) ---
## LC-2 비교(L10N-T01·T02와 같은 규칙). 문제 목록(비면 같음)
static func compare_catalogs(a: Dictionary, b: Dictionary, a_name: String, b_name: String) -> Array[BokoError]: ...
## 의사 로케일 xx(UI_UX_SPEC §9.3 L-4)를 Core en 문장으로 만들어 등록 — 디버그·테스트만(부르는 쪽이 판단), load_core_catalogs() 뒤에만.
## 등록했을 때만 set_locale("xx")가 성공하고, get_supported_locales()에는 넣지 않는다
func register_pseudo_locale() -> Result: ...
func is_pseudo_locale_registered() -> bool: ...
func core_messages(locale: String) -> Dictionary: ...   # 등록된 Core 문장 복사본(글꼴 글자 범위 검사 등)
```

| 규칙 | 내용 |
|---|---|
| LC-1 | Core 카탈로그 검사: 키 정규식·네임스페이스 `core`(DATA_MODEL §3.1), 같은 키가 두 파일에 있으면 오류, 자산 키 접두(§3.2 예약 제외 행)면 오류, 빈 값·2,000자 초과 오류 |
| LC-2 | ko·en 키 집합·자리표시자 집합 비교 — 다르면 오류(CI L10N-T01·T02가 먼저 막는다. 부팅은 확인만) |
| LC-3 | 등록 = 메인 TranslationDomain에 (source_id, locale)마다 `Translation` 하나(D-034). 대체 순서 현재 → en → ko → 키(디버그 `【key】` — v0.9 표기 정정: 동봉 글꼴 Jua·Pretendard에 `⟦⟧`(U+27E6·27E7)가 없어 두부로 보였다, P1-C cmap 실측) |
| LC-4 | 로케일 전환은 실행·저장 데이터에 영향 없음(§6.6). 열린 화면은 `NOTIFICATION_TRANSLATION_CHANGED`로 갱신(IT-LO-01·03) |

```gdscript
# core/application/save/settings_service.gd
class_name SettingsService
extends RefCounted
## settings.json(boko.settings, DATA_MODEL §12.4)의 읽기·검증·저장·적용. 진행 저장(SaveManager)과 파일·실패가 분리돼 있다(M-8).
signal changed(section: StringName)            # EventManager.settings_changed로도 중계
## v0.9(P1 구현 — 더하기만): 마지막 선택 인수 migrator = 테스트 전용 마이그레이션 사슬(생략 = 제품 사슬). 한 줄로 적는다(R1 API 대조)
func _init(storage: SaveStoragePort, localization: LocalizationManager, platform: PlatformPort, events: EventManager, logger: BokoLog, migrator: SettingsMigrator = null) -> void: ...
func load_or_default() -> Result: ...          # ok → value = SettingsData. 없음·손상 = 기본값(+ 손상본 보관), 진행 저장 영향 0
## v0.9 읽기 규칙(P1 구현, 정본 DATA_MODEL §12.4 끝): PRIMARY → (PRIMARY가 없을 때만 TEMP — 5단계 중단 흔적) → 기본값. 손상 때 BACKUP으로 내려가지 않는다.
##   손상본 = settings.corrupt-<그 파일의 수정 시각>.json(생성자에 ClockPort가 없다). 손상·마이그레이션·TEMP 복구 뒤에는 정상 파일로 다시 쓴다
##   v0.9.3(수정 라운드 C-2): 읽으려던 파일(PRIMARY, 없으면 TEMP)이 있는데 열리지 않으면(io_error) 손상이 아니다 — 기본값을 메모리에서만 쓰고
##   그 실행엔 settings.json을 쓰지 않는다(보관·다시 쓰기·set_value/set_locale 저장 0 — 값 적용·changed는 그대로, settings_write_failed 경고 없음).
##   Result 경고·WARN settings_unavailable 각 1회. is_read_only()는 M-5만(이 경우 false). 다음 실행에 다시 열리면 원래 값 그대로
func get_settings() -> SettingsData: ...
func is_loaded() -> bool: ...                   # v0.9 — load_or_default()가 끝났는가(끝나기 전 쓰기 0 — SM-7 v0.6 줄)
func is_read_only() -> bool: ...                # v0.9 — 더 새 버전이 쓴 설정(M-8 ← M-5): 메모리만 바꾸고 쓰지 않는다(열 수 없는 설정 파일 — v0.9.3 C-2 — 은 여기에 넣지 않는다)
## DATA_MODEL §12.4 검증(범위 밖 = failure(&"setting_out_of_range"), 모르는 키 = &"setting_unknown") → 즉시 원자적 저장 → changed(section)
## v0.9 보충 code: 불러오기 전 = failure(&"not_loaded") + WARN. 타입이 틀린 값도 setting_out_of_range. 같은 값이면 쓰기·신호 0.
##   쓰기 실패 = 값은 메모리에 적용하고 ok + 경고 settings_write_failed(WARN 로그 — 진행이 아니므로 save_failed 이벤트 없음)
func set_value(section: StringName, key: StringName, value: Variant) -> Result: ...
func set_locale(locale: String) -> Result: ...  # localization.set_locale() 성공 뒤 저장(WF-01 언어 카드). v0.9: LocalizationManager가 없으면 failure(&"localization_unavailable"), 불러오기 전 not_loaded
func apply_all() -> void: ...                   # 부팅 1회: 로케일 + platform.apply_display(). 소리·UI 배율은 AudioManager·UIManager가 changed로 적용
```

```gdscript
# core/application/ports/core_data_port.gd  — 새 포트(v0.4)
@abstract
class_name CoreDataPort
extends RefCounted
## Core 소유 읽기 전용 데이터(core/data/**, localization/**)의 출처. 실구현 core/infrastructure/data/core_data_loader.gd(CoreDataLoader).
## 모듈 파일은 ModuleSourcePort만 읽는다. 쓰기 메서드 없음. 나열은 ResourceLoader.list_directory()(A1 실측 — 내보낸 빌드).
@abstract func read_core_data(relative_path: String) -> TextReadResult       # "blocks/blocks.json" → res://core/data/blocks/blocks.json
@abstract func list_catalog_locales() -> PackedStringArray                  # res://localization/ 아래 폴더 이름
@abstract func list_catalog_files(locale: String) -> PackedStringArray      # res://localization/<locale>/*.json
@abstract func read_catalog(path: String) -> TextReadResult
```

- 왜 새 포트인가: v0.3은 `LocalizationManager.load_core_catalogs()`(application)가 파일을 어떻게 읽는지 정하지 않았고, §6.1이 presentation의 `App`이 infrastructure `CoreDataLoader`를 직접 부르는 모양이었다(§2.3 위반). 이제 레지스트리(블록·메커닉·진행 표)는 `CompositionRoot.build()` 안에서 `CoreDataLoader`로 채우고(composition만 infrastructure를 안다), 번역 카탈로그는 LocalizationManager가 이 포트로 읽는다. 테스트 대역 = `InMemoryCoreData`(§4.5).

#### 5.14.9 `EventManager` · `ProgressChange`

```gdscript
# core/application/event/event_manager.gd
class_name EventManager
extends RefCounted
## 교차 관심사 알림 전용 버스(§4.4 표가 정본, ADR-0009). 보내는 쪽은 `events.<신호>.emit(…)`. 새 신호 = §4.4·ADR-0009 개정.
signal locale_changed(locale: String)
signal settings_changed(section: StringName)
signal progress_changed(change: ProgressChange)
signal reward_granted(grant: RewardGrant)
signal achievement_unlocked(achievement_id: StringName)
signal module_report_ready(report: ModuleLoadReport)
signal save_failed(error: BokoError)
signal toast_requested(key: String, args: Dictionary)
func connection_count() -> int: ...    # 위 신호 8개의 연결 수 합 — LK-T03 "화면을 열고 닫은 뒤 그대로"
func dispose() -> void: ...            # 앱 종료: 모든 연결 끊기
# --- v0.9 보조(Phase 1 P1-C 구현 — 진단·테스트) ---
const SIGNAL_NAMES: Array[StringName] = [&"locale_changed", &"settings_changed", &"progress_changed", &"reward_granted", &"achievement_unlocked", &"module_report_ready", &"save_failed", &"toast_requested"]   # §4.4 표 8개
func connection_counts() -> Dictionary: ...   # 신호 이름 → 연결 수

# core/application/progression/progress_change.gd — progress_changed 인수(값 객체)
class_name ProgressChange
extends RefCounted
var kind: StringName       # &"stage" | &"mission" | &"world" | &"wallet" | &"xp" | &"cosmetic" | &"achievement"
var id: StringName         # 바뀐 대상 NsId(wallet·xp는 &"")
var world_id: StringName   # 화면 갱신 범위(없으면 &"")
```

#### 5.14.10 `ProgressionService` · `MissionService` · `MissionOffer` · `StageOutcomeService` — Phase 4 진행·미션·평가 사슬 (v0.9.11 — Queen D-074 단계 0 계약)

Phase 4 착수 계약(`docs/phase-reports/PHASE4_PLAN.md` "단계 0 — 계약 목록" 3 · 부록 C Q-P4-1·Q-P4-2). 이름을 구현 전에 여기서 선언하고(D-065 방식) 구현(P4 단계 2 P4-A)은 이 시그니처를 바꾸지 않는다 — 바꿔야 하면 §13.1 계약 변경. 생성 = CompositionRoot(ProgressionService·MissionService — §4.2 조립 순서 그대로, 보상·레벨 표 = Core 데이터 `rewards.json`·`xp_levels.json` — v0.9.12) · StageManager(StageOutcomeService — 생성자로 이미 받는 의존으로 자기가 만든다). 본문은 P4 단계 2 전까지 §5.14.0 "Phase 열" 규칙(스텁).

```gdscript
# core/application/progression/progression_service.gd
class_name ProgressionService
extends RefCounted
## 진행·보상 반영 — 저장 진행을 바꾸는 application 길(SM-3). 쓰기 시점은 부르는 쪽: 평가 사슬은 apply_success 뒤 save_now(&"stage_success"), 그 밖은 mark_dirty
func _init(save: SaveManager, registry: WorldRegistry, rewards: RewardTable, xp: XpTable, events: EventManager, clock: ClockPort, logger: BokoLog) -> void: ...
## v0.9.12(Queen D-075 CR-S1 — U-AR-27 해소): 보상 계산 입력을 만든다 — 이 결과를 반영하기 **전** 진행·RewardTable·XpTable·그 스테이지의 미션·월드·업적 정의.
##   평가 사슬(StageOutcomeService — StageManager 생성자 불변)이 RewardCalculator 앞에서 부른다
func reward_input(stage: StageDefinition, result: StageResult) -> RewardInput: ...
## 성공 반영: 최고 기록(best_stars 유지)·attempts·지갑·XP·꾸미기·업적·스테이지 코인 엔티티(grant.new_coin_entities)·통계·도장·월드 완료·잠금 해제 기록(SV-4)
func apply_success(stage: StageDefinition, result: StageResult, grant: RewardGrant) -> void: ...
## 평가된 실패 — attempts·통계만, 차감 없음(D-026). stop·즉시 실행은 오지 않는다(ST-2)
func record_attempt(stage: StageDefinition, result: StageResult) -> void: ...
## OD-21 별명(선택, 건너뛰기 기본 — DATA_MODEL §12.3 ≤ 12자). ok → value = null. 실패 code: &"nickname_invalid" | &"save_unavailable"
func set_nickname(nick: String) -> Result: ...
## progress.worlds.<id>.first_entered_at — 컷신 재생을 시작할 때 기록(UI_UX_SPEC §2.4). true = 이번이 첫 진입(방금 기록)
func mark_world_entered(world_id: StringName) -> bool: ...
## ui_state 한 번만 보기(DATA_MODEL §12.3): kind = &"block"(seen_blocks — 새 블록 카드) | &"tip"(seen_tips — 코치 마크)
func mark_seen(kind: StringName, id: StringName) -> void: ...
## 학습 목표 달성(REQ-PROC-143 ① · SCN-05): objective_id → {completed: int, total: int}
func learning_progress(world_id: StringName) -> Dictionary: ...
## 보코 상태·보호자 공간 요약(§3.4 Character Status · WF-11·WF-12): {nickname, xp_total, level, title_key, coins, stars_total, worlds_completed}
func get_profile_summary() -> Dictionary: ...
## v0.9.13 보조(Queen D-080 CR-A2 — P4-A): 실행 시작 통계 — runs_total(Stop 포함, 즉시 실행 제외)·step_mode_runs_total(started_by = step만). StageManager가 세션 run_started마다
func record_run_started(stage_id: StringName, started_by: StringName) -> void: ...

# core/application/stage/mission_service.gd
class_name MissionService
extends RefCounted
## 미션 상태 기계(DATA_MODEL §8.3 locked → available → accepted → completed)와 NPC·스테이지·허브 앵커 질의. 미션 상태를 바꾸는 유일한 길
## v0.9.13(Queen D-080 CR-A1): 마지막 **선택 인수** clock — accepted_at·completed_at 시각(application은 Time 금지). null이면 시각 칸 null(4인수 호출 그대로 유효). 조립 루트는 넣는다
func _init(registry: WorldRegistry, save: SaveManager, events: EventManager, logger: BokoLog, clock: ClockPort = null) -> void: ...
func get_offer(npc_id: StringName) -> MissionOffer: ...                  # 허브 대화·미션 패널(WF-04·WF-07)
func npc_indicator(npc_id: StringName) -> StringName: ...                # &"new" | &"in_progress" | &"done" | &""(GAME_DESIGN §4 NPC 표식 — 기호는 화면)
## available → accepted + save_now(§6.5 저장 시점 "미션 수락"). 이미 accepted·completed = ok. 실패 code: &"mission_unknown" | &"mission_locked" | &"save_unavailable"(v0.9.13 — 불러오기 전, P4-A N-A09)
func accept(mission_id: StringName) -> Result: ...
func mark_intro_seen(mission_id: StringName) -> void: ...                # progress.missions.<id>.intro_seen
func on_stage_completed(stage_id: StringName) -> void: ...               # 평가 사슬(ST-1)이 성공 뒤 1회 — current_stage_id·completed. v0.9.13(Queen D-086 RA-08): **locked 미션은 진행하지 않는다**(DATA_MODEL §8.3 — 스테이지 완료가 미션 잠금을 넘지 않음, 구현 P4-FH 단계 6). 수락 없이 스테이지 선택으로 깬 available 미션은 accepted(accepted_at = 그때)로 올린다(P4-A N-A13)
func mission_for_stage(stage_id: StringName) -> MissionDefinition: ...   # 없으면 null
func next_stage_in_mission(stage_id: StringName) -> StringName: ...      # T10 「다음」 — 미션의 마지막이면 &""
func hub_anchor_for_stage(stage_id: StringName) -> StringName: ...       # 미션 NPC의 world.json hub_anchor(T10 허브 복귀·GM-5 last_location). 없으면 &""
func mission_state(mission_id: StringName) -> StringName: ...            # v0.9.13 보조(CR-A2) — 저장 기록 또는 질의마다 계산한 상태(locked·available·accepted·completed)

# core/application/stage/mission_offer.gd — get_offer의 읽기 모델(값 객체, 만든 뒤 고치지 않는다)
class_name MissionOffer
extends RefCounted
var npc_id: StringName
var mission: MissionDefinition   # 줄 미션(없으면 null — 잡담만)
var state: StringName            # &"none" | &"locked" | &"available" | &"accepted" | &"completed"
var next_stage_id: StringName    # 「시작!」이 열 스테이지(없으면 &"")
var unlock: UnlockStatus         # locked일 때 남은 조건, 그 밖 null
# v0.9.20(Queen D-120 Q-F1-3 — BUG-0071, Core 0.3.1): 스테이지 선택 화면이 끝낸 스테이지 타일의 "그 미션 다시 하기" 제안을 이 필드로 직접 채운다
#   (state = MissionService의 mission_state · next_stage_id = 타일 — 0.3.1 PATCH라 Core API를 더하지 않음). **기술 부채**: 다음 MINOR(v1.1)에 MissionService 질의로 옮긴다

# core/application/stage/stage_outcome_service.gd — Q-P4-1(U-AR-18 해소): ST-1·§6.5 사슬을 StageManager에서 뗐다
class_name StageOutcomeService
extends RefCounted
func _init(registry: WorldRegistry, save: SaveManager, progression: ProgressionService, missions: MissionService, events: EventManager, logger: BokoLog) -> void: ...
## run_concluded 한 번의 결과 확정(§6.5). 반환 {"result": StageResult | null, "grant": RewardGrant | null} — 실패면 grant = null,
## stop·즉시 실행(ST-2)이면 둘 다 null. stage_evaluated는 StageManager가 이 값으로 낸다(신호·생성자 불변)
func conclude(session: StageSession, report: RunReport) -> Dictionary: ...
static func attempt_id_for(session: StageSession, report: RunReport) -> String: ...   # v0.9.13 보조(CR-A2) — 시도 ID "<session_serial>:<generation>"(ST-5 멱등 키)
```

| 규칙 | 내용 |
|---|---|
| PS-1 | 진행을 바꾸는 길은 ProgressionService·MissionService뿐(SM-3) — 화면·HookHost·GameManager는 저장(`SaveData`)을 직접 고치지 않는다(R-19). 별명 = `set_nickname`, 첫 진입 = `mark_world_entered`, 한 번만 보기 = `mark_seen`, 미션 = `accept`·`mark_intro_seen` |
| PS-2 | 평가 사슬 = StageOutcomeService(Q-P4-1). StageManager가 `session.run_concluded`를 받아 시도 ID를 확인하고(ST-5) `conclude()` 결과로 `stage_evaluated(result, grant)`를 낸다 — StageManager 생성자·신호 불변, 사슬은 단독으로 시험한다 |
| PS-3 | StageManager에 WorldManager 의존을 더하지 않는다(Q-P4-2 — U-AR-23 해소). 스테이지 선택 화면은 `check_open`과 `WorldManager.check_enter`를 함께 보고, T7은 GameManager가 이미 확인한다 |
| PS-4 | 보상 계산 입력 = `RewardInput`(§6.5). 평가 사슬은 `ProgressionService.reward_input(stage, result)`로 입력을 받는다(v0.9.12 — Queen D-075 CR-S1: 진행 표·저장 진행·레지스트리를 쥔 쪽이 만든다, U-AR-27 해소) |
| P | 단계 0(v0.9.11) = 시그니처 스텁 · 단계 1(v0.9.12) = 조립 루트가 `rewards.json`·`xp_levels.json`을 읽어 RewardTable·XpTable로 넣음(본문은 여전히 스텁) · 단계 2 = 구현(P4-A — ST-T·RW-T·IT-SM) |

**P6 더하기 — 꾸미기 · 업적 · 바람방울 · 플레이 시간**(v0.9.17 — P6 단계 0 계약, 계획 "단계 0 — 계약 목록" 3. 단계 0 = 아래 이름의 **스텁**(본문 = 실패 코드 `not_implemented` 또는 빈 값), 구현 = P6-PR. 이 시그니처를 바꾸려면 §13.1):

```gdscript
# core/application/progression/progression_service.gd — P6 공개 API(위 블록의 같은 클래스에 더함, 생성자 불변)
class_name ProgressionService
## Core 카탈로그 넣기 — 조립 루트가 core/data/progression/cosmetics.json·achievements.json(DATA_MODEL §11 꼴)을 읽어 부팅 1회.
## 부르지 않으면 모듈 정의(WorldRegistry)만 본다(시험·옛 조립)
func set_core_catalog(cosmetics: Array[CosmeticDefinition], achievements: Array[AchievementDefinition]) -> void: ...
## 꾸미기 정의(Core 카탈로그 먼저, 없으면 WorldRegistry.get_cosmetic). 없으면 null
func get_cosmetic(cosmetic_id: StringName) -> CosmeticDefinition: ...
## 옷장·상점 목록(카탈로그 순 — Core → 모듈 등록 순). slot = &""이면 전부. 원소 = {cosmetic_id, slot, owned: bool, equipped: bool,
##   price_coins: int(−1 = 살 수 없음), can_buy: bool, locked: UnlockStatus | null}. source = default인 꾸미기는 늘 가진 것으로 본다(저장에 쓰지 않음)
func list_cosmetics(slot: StringName = &"") -> Array[Dictionary]: ...
## 사기: 지갑 −price_coins · inventory.cosmetics_owned += id → save_now(&"cosmetic_bought") **한 번**. ok → value = 남은 코인(int).
## 실패 code: &"cosmetic_unknown" | &"not_for_sale"(price null) | &"already_owned" | &"cosmetic_locked"(unlock 미충족) | &"not_enough_coins" | &"save_read_only" | &"save_unavailable"
##   | &"save_write_failed"(v0.9.18 — Queen D-114 Q-PR-2: 쓰기 실패 → 바꾼 것을 모두 되돌림 · args.error, PS-7)
func buy_cosmetic(cosmetic_id: StringName) -> Result: ...
## 입기: 가진 것만. 그 slot을 이 id로 바꾼다 → save_now(&"cosmetic_equipped") 한 번. ok → value = null.
##   v0.9.18(P6-PR N-PR-07): **기본 꾸미기(source = default)를 입기 = 그 slot을 null로**(보이는 모습 = 기본 — get_loadout. 저장 `equipped`는 소유 목록 안만 — DATA_MODEL §12.3). 이미 그 칸에 입은 것 = ok(쓰기 없음)
## 실패 code: &"cosmetic_unknown" | &"not_owned" | &"save_read_only" | &"save_unavailable" | &"save_write_failed"(되돌림 — v0.9.18)
func equip_cosmetic(cosmetic_id: StringName) -> Result: ...
## 벗기: 그 slot을 null로(보이는 모습 = 기본 — 아래 loadout) → save_now(&"cosmetic_equipped") 한 번. 이미 비었으면 ok(쓰기 없음).
## 실패 code: &"bad_slot" | &"save_read_only" | &"save_unavailable" | &"save_write_failed"(되돌림 — v0.9.18)
func unequip_slot(slot: StringName) -> Result: ...
## 장착 꼴(읽기만): slot(hat·outfit·body_color·accessory) → CosmeticDefinition | null. 해석할 수 없는 id(모듈이 없어짐)·null은
##   그 slot의 기본(source = default인 Core 꾸미기 — hat = core.cos_hat_explorer · body_color = core.cos_color_coral · 그 밖 null)으로 돌려준다(저장은 그대로 — DATA_MODEL §12.3)
func get_loadout() -> Dictionary: ...
## 바람방울 줍기(DATA_MODEL §8.2.2·§11.1 규칙 12): 처음이면 hub_collectibles += id · stats.hub_collectibles_total +1 · 코인 coins ·
##   그 월드 전부면 + hub_collectibles_complete · evaluate_achievements(&"collectible") → save_now(&"collectible_picked") **한 번**.
## ok → value = {coins: int, bonus_coins: int, world_done: bool, achievements: Array[StringName]}. 이미 주운 것 = ok(전부 0, 쓰기 없음).
## 실패 code: &"collectible_unknown" | &"collectible_hidden"(visible_when 미충족) | &"save_read_only" | &"save_unavailable" | &"save_write_failed"(되돌림 — 업적 기록 포함, v0.9.18)
func pick_collectible(world_id: StringName, collectible_id: StringName) -> Result: ...
## 허브 그리기용(읽기만): 그 월드 hub.collectibles 순서대로 {collectible_id, marker, collected: bool, visible: bool}
func hub_collectibles(world_id: StringName) -> Array[Dictionary]: ...
## 업적 평가 — 스테이지 밖 판정의 **유일한 자리**(PS-5). trigger = &"run_started" | &"collectible" | &"load".
##   기록에 없는 업적 중 조건이 참인 것 → achievements[id] = {unlocked_at} · reward 지급 → 반환(새로 단 id, 카탈로그 순). 저장 쓰기·알림은 PS-5
func evaluate_achievements(trigger: StringName) -> Array[StringName]: ...
## 플레이 시간 누적(DATA_MODEL §12.3 — stats.play_time_sec += seconds, seconds ≤ 0 무시) → mark_dirty(&"play_time")
func add_play_time(seconds: int) -> void: ...
# --- v0.9.18 공개 보조(P6-PR N-PR-06 · CR-PR-7 — 읽기만, 위 계약 불변) ---
func all_cosmetics() -> Array[CosmeticDefinition]: ...      # 꾸미기 정의 전부(카탈로그 순 — Core → 모듈 등록 순)
func all_achievements() -> Array[AchievementDefinition]: ...  # 업적 판정 대상 전부(Core + 등록된 모듈, 카탈로그 순) — 평가 사슬·evaluate_achievements·업적 화면이 같은 목록
func get_achievement(achievement_id: StringName) -> AchievementDefinition: ...   # Core 카탈로그 먼저, 없으면 WorldRegistry. 없으면 null
# --- v0.9.19 공개 보조(Queen D-116 CR-I0-1 — P6-I0 CR-PR-3 · CR-CS-4, 위 계약 불변) ---
func evaluate_achievements_after_load() -> Array[StringName]: ...   # 저장을 불러온 직후 한 번(App.boot — 메인 메뉴 전, PS-5 `load`). 새 업적이 있으면 save_now(&"achievement") 한 번 → id마다 achievement_unlocked + progress_changed. 읽기 전용·불러오기 전 = 빈 목록(PS-6). 쓰기 실패여도 업적은 메모리에 남고 mark_dirty(되돌리지 않음)
func level_progress() -> Dictionary: ...      # {level, xp_total, floor_xp, next_xp(최대 레벨 = -1), remaining, ratio(0~1), max_level} — 화면이 Core 레벨 표를 직접 읽지 않게. 레벨 표 없음 = level 0 · ratio 0
func reward_level_of(cosmetic_id: StringName) -> int: ...   # 이 꾸미기를 레벨 보상으로 주는 가장 낮은 레벨, 없으면 0(보상 전용 안내 「레벨 n이 되면 받아」 — WF-12)
```

**P6 구현 기록(v0.9.18 — P6-PR N-PR-06·09, Queen D-114 Q-PR-2)**: ① Core 카탈로그 읽기 = `CoreProgressionCatalog`(`core/domain/progression/core_progression_catalog.gd` — 실패 코드 `core_catalog_bad_format`·`core_catalog_bad_schema`·`core_catalog_bad_value`) ② 플레이 시간 시계 = `PlayTimeClock`(`core/application/progression/play_time_clock.gd`) — 쌓인 **정수 초**를 60초마다(poll)·**멈출 때**(메인 메뉴로·일시정지·창 떠남)·종료 직전(flush) `add_play_time`으로 더하고 밀리초 나머지는 다음 번으로(DATA_MODEL §12.3 `stats.play_time_sec`) — 조립 한 줄은 셸(P6-I0). **세는 때 한 곳(v0.9.19 — Queen D-116 CR-I0-1)**: `PlayTimeClock`의 정적 `counts(flow, paused, focused)` = Flow ∉ {BOOT, MAIN_MENU} ∧ PAUSED 아님 ∧ 창이 앞 — 플레이 시간 시계와 쉬어 가기 시계(`BreakReminderClock` — UI_UX_SPEC 2.1절 `break_reminder`)가 같은 함수를 부른다. 셸이 만든 시계 = `AppServices.play_clock` ③ 판정 보조 정적 함수 두 개: StageEvaluator `block_ids_of`(프로그램에 쓴 블록 id — 업적 조건) · ModuleValidator `is_node3d_family`(바람방울 마커 형식 — MODULE_SYSTEM `REF_MARKER_WRONG_TYPE`) ④ `save_write_failed`는 정본 코드다(Q-PR-2 — `docs/phase-reports/PHASE6_PLAN.md` 위험 E-7 "저장 실패면 되돌림": 지갑만 빠지거나 소유만 남는 반쪽 상태가 없다).


| 규칙 | 내용 |
|---|---|
| PS-5 | **업적 판정 한 곳**(DATA_MODEL §11.1 규칙 11): 조건 함수 = `RewardCalculator.achievement_met` 하나. 스테이지 성공은 평가 사슬(규칙 6 → `RewardGrant.achievements`)이 그대로 판정하고, 그 밖의 때는 `evaluate_achievements`만 판정한다 — 부르는 곳은 셋: `record_run_started` 끝(trigger `run_started`, 쓰기 = 새 업적이 있으면 알리기 **전에** `save_now(&"achievement")` · 실패면 mark_dirty(메모리에 둠) · 새 업적이 없으면 mark_dirty — v0.9.20 Queen D-120 BUG-0086, Core 0.3.1: 강제 종료 뒤 같은 배지 토스트 두 번 없음) · `pick_collectible` 안(`collectible`, 그 쓰기에 함께) · 저장을 불러온 직후 App이 1회(`load`, 새 업적이 있으면 save_now(&"achievement")). 기록이 열쇠라 두 길이 같은 업적을 두 번 주지 않는다. **알림 사건** = 이미 있는 `EventManager.achievement_unlocked(achievement_id)` — 새 신호 없음. 평가 사슬은 저장 뒤 그대로 내고(StageOutcomeService), 스테이지 밖 길은 `evaluate_achievements`를 부른 쪽이 저장(또는 mark_dirty) 뒤 id마다 한 번 낸다 + `progress_changed(achievement)`. 화면(알림 줄 — P6-CS)은 신호만 듣는다 |
| PS-6 | **읽기 전용 저장**(SaveManager `is_read_only()` — DATA_MODEL §12.5 M-5 · 충돌): 사기·입기·벗기·줍기는 아무것도 바꾸지 않고 `save_read_only`로 끝난다(지갑·장착·바람방울 그대로 — 화면은 안내 토스트, 바람방울은 그 자리에 남음). 불러오기 전·저장 불가(SM-11) = `save_unavailable`. `evaluate_achievements`·`add_play_time`은 읽기 전용이면 아무것도 하지 않는다(빈 목록) |
| PS-7 | **한 번 쓰기**: 사기·입기·벗기·줍기는 각각 `save_now` **한 번**(지갑과 소유·장착이 따로 쓰여 반쪽 상태가 남지 않게 — 한 SaveData 안에서 바꾼 뒤 한 번). 이벤트 = 저장 뒤 `progress_changed`(`wallet`·`cosmetic` — 줍기는 + `world`). **쓰기 실패(v0.9.18 — Q-PR-2)**: `save_now`가 OK가 아니면 그 호출에서 바꾼 것(코인·소유·장착·월드 기록·통계·업적 기록)을 모두 되돌리고 `save_write_failed`(args.error)로 끝난다 — 사건 없음 |
| PS-8 | 장착 반영: 화면·리그는 저장을 읽지 않는다 — `get_loadout()` 하나를 `presentation/characters/loadout_resolver.gd`(P6-CS)가 탐험 보코·퍼즐 보코·보코 상태 미리보기에 똑같이 입힌다(시험 IT-SL-13). `progress_changed(cosmetic)`를 들으면 다시 입힌다 |

### 5.15 그 밖의 Core 컴포넌트 — 최소 공개 API (원문 §4.1-A, Phase 2+)

원문 §4.1-A 13개 중 위 절에 없는 5개(PlayerController·CameraController·InputManager·AudioManager·UIManager)의 최소 공개 API다. **설정 화면 저장 실패(v0.9.3, 수정 라운드 B-03 — WF-11 §1)**: `SettingsService.set_value`·`set_locale` 결과 경고 `settings_write_failed`(값은 메모리에 적용된 채 ok — §5.14.8)를 설정 화면이 버리지 않고 보호자용 토스트 `core.ui.toast.save_failed`(10 s)로 보인다 — 그 화면을 연 동안 1번. 모두 presentation `Node`이고, 서비스는 `setup()`으로만 받는다(§4.3). 수치(속도·거리·시간)의 정본은 GAME_DESIGN §4.1·UI_UX_SPEC이고 코드는 한 곳의 상수 표에 둔다.

```gdscript
# presentation/ui/ui_manager.gd — Main/UIRoot(CanvasLayer 10)의 스크립트 (P1)
class_name UIManager
extends CanvasLayer
## 화면 스택·모달·토스트·포커스·UI 배율(D-036 — §3.1 식)·레이아웃 모드. 화면 ID → 씬 경로 = UI_UX_SPEC §2.1(정본).
enum LayoutMode { REGULAR, COMPACT }
signal screen_changed(top_screen_id: StringName)
signal layout_mode_changed(mode: LayoutMode)
signal ui_scale_changed(scale: float)
signal back_unhandled()                          # v0.9.3(P1 구현) — 뒤로 규칙 끝까지 처리할 것이 없음 → SceneManager가 콘텐츠(시험 씬 등)의 handle_back()으로
signal audio_preview_requested(key: StringName, value: float)   # v0.9.3(수정 라운드 B-03) — 설정 화면 음량 미리 듣기(저장 전). App이 AudioManager.preview_volume에 잇는다(화면은 AudioManager를 모른다)
func setup(services: AppServices, input: InputManager, overlay_root: CanvasLayer) -> void: ...
func replace(screen_id: StringName, args: Dictionary = {}) -> Control: ...    # 스택을 비우고 하나 — 주 흐름(SceneManager만 부른다)
func push(screen_id: StringName, args: Dictionary = {}) -> Control: ...       # 되돌아올 화면(설정·학습 가이드·보호자 공간·스테이지 선택)
func pop() -> void: ...
func open_modal(screen_id: StringName, args: Dictionary = {}) -> Control: ... # 한 번에 하나(+ 확인 상자 1) — InputManager에 UI_MODAL push
func close_modal(screen_id: StringName = &"") -> void: ...                   # v0.9.3: screen_id를 주면 그 모달만
func show_toast(key: String, args: Dictionary = {}, seconds: float = UiTokens.TOAST_SEC) -> void: ...   # 큐, 동시 1개, 기본 2.5 s(v0.9.3: 저장 실패 등 보호자용은 10 s — UI_UX_SPEC §10.3)
func back() -> bool: ...          # 뒤로 규칙(UI_UX_SPEC §2.3-3). 처리했으면 true — 아니면 호출자(허브·퍼즐)가 일시정지(T14)
func clear() -> void: ...         # 스택·모달 모두 닫기(HUB 진입)
func top_screen_id() -> StringName: ...
func get_stack_ids() -> PackedStringArray: ...
func get_layout_mode() -> LayoutMode: ...
func get_ui_scale() -> float: ...   # 현재 루트 content_scale_factor
func recompute_scale() -> void: ... # 창 크기·display.ui_scale_auto/ui_scale·글자 크기 변경 때(100 ms 디바운스)
# --- v0.9.3 보조(Phase 1 수정 라운드 B-03·B-12 — 위 계약 불변) ---
func preview_audio(key: StringName, value: float) -> void: ...   # 설정 화면이 손잡이를 움직이는 즉시(key = "master"·"music"·"sfx"·"voice", 0~1) → audio_preview_requested
func flush_pending() -> void: ...    # T16 직전(App이 request_quit 전에 — 창 닫기·--auto-quit): 스택 화면마다 선택 메서드 flush_pending()(디바운스로 기다리는 설정 저장 등)
func get_toast_keys() -> PackedStringArray: ...   # 보이는 토스트 + 기다리는 토스트의 키(시험·진단용 — 순서대로)
# --- v0.9.13 보조(P4-U — Queen D-084, 위 계약 불변) ---
func show_action_toast(key: String, args: Dictionary, action_key: String, action: Callable, seconds: float = 5.0) -> void: ...   # 누를 것 하나가 있는 토스트(설정 언어 5초 되돌리기 — WF-11). 기다리던 토스트보다 먼저
func get_toast_node() -> Control: ...                            # 시험·진단
func set_content_provider(provider: Callable) -> void: ...       # SceneManager.setup이 get_current_content를 건다(허브 일시정지 「출발점으로」 — CR-U2)
func get_current_content() -> Node: ...                          # provider가 돌려준 지금 콘텐츠(없으면 null)
# --- v0.9.18 보조(P6-CS CR-CS-7 · N-CS-04·07·09 — Queen D-115 Q-CS-2·Q-CS-3, 위 계약 불변) ---
signal sfx_requested(ref: StringName)                            # 화면 짝이 있는 효과음 요청(레벨 업·새 섬·입기·코인) — App이 AudioManager.play_sfx에 잇는다(화면은 AudioManager를 모른다)
func request_sfx(ref: StringName) -> void: ...                   # &""이 아니면 sfx_requested 1회
func get_screen(screen_id: StringName) -> Control: ...           # 스택에서 그 ID의 화면·모달(위에서부터 첫 것, 없으면 null) — 보상 화면 🎬이 아래 퍼즐 화면을 찾는다(UI_UX_SPEC §6.12)
func is_backspace_back() -> bool: ...                            # 지금 처리 중인 뒤로(ui_back)가 Backspace에서 왔는가 — 화면 안 상자가 같은 규칙을 쓴다
# --- v0.9.19 보조(Queen D-116 — P6-CS N-CS-08, 위 계약 불변) ---
func show_achievement_toast(achievement_id: StringName) -> void: ...   # 업적 알림(🏅 + "새 배지! {이름}") — 같은 토스트 큐. events.achievement_unlocked를 UIManager가 듣는다. 같은 평가의 보상 화면 배지는 건너뜀 · 보상 모달 동안 기다림(UI_UX_SPEC §2.3-4)
## 키보드 초점 돌려주기(v0.9.19 — Queen D-116 CR-I0-4 · BUG-0067, UI_UX_SPEC §2.3-6): push로 덮을 때 덮인 화면의 초점을 적고, pop으로 다시 드러낼 때 돌려준다
##   (그 사이 다른 것이 초점을 잡았거나 그 컨트롤이 사라졌·숨었으면 그대로). 모달(open_modal · close_modal)도 같은 꼴 — Core 0.3.1 BUG-0075(Queen D-119)
# --- v0.9.20 보조(P6-F1 — Queen D-120 Q-F1-4, 위 계약 불변) ---
func is_overlay_open() -> bool: ...   # 스택에 모달이 있거나, 보이는 스택 화면의 선택 메서드 has_blocking_overlay()가 참 — 쉬어 가기 시계가 기다린다(UI_UX_SPEC §2.1 break_reminder · BUG-0076)
## 화면 계약 — 겹창 알림(v0.9.20 — Q-F1-4, BUG-0076 Core 0.3.1): 화면은 선택 메서드 `has_blocking_overlay() -> bool`로 자기가 자식으로 띄운 겹창(편집기 새 블록 카드 · 코치 말풍선,
##   탐험 HUD 대화 · 컷신, 보코 상태 구매 확인)이 떠 있는지 알린다 — 신호가 아니라 묻는 꼴(겹창이 여럿이거나 비정상으로 풀려도 셈이 어긋나지 않음). R-8 · 층 규칙 그대로
## 포커스 링 위젯(v0.9.20 — Q-F1-4, BUG-0074 Core 0.3.1): 엔진이 focus 상자를 그리지 않는 Tab 정지점(지금 = Slider)이 2D 호스트 아래로 들어오면 UIManager가
##   `FocusRing`(presentation/ui/widgets — 내부 자식 · 마우스 · 초점 없음, 부모 테마 `focus` 상자를 그림)을 붙인다 — 화면 코드는 모른다. 넘김 영역 링은 테마 `ScrollContainer/focus`(안쪽 테두리)
## 모달 Backspace(v0.9.18 — Q-CS-3, UI_UX_SPEC §2.3-3): 단축키 단계(_shortcut_input — GUI 다음 · InputManager의 _unhandled_input보다 먼저)에서 Backspace 프레임을
##   표시하고, 그 프레임의 ui_back은 **맨 위가 모달일 때만** 버린다(Esc는 그대로 닫는다. 모달이 아닌 push 화면에서는 Backspace도 뒤로 — ADR-0026). 입력은 먹지 않는다
## 화면 표(v0.9.13 — UI_UX_SPEC §2.1): SCREENS += world_map·stage_select·first_run·explore_hud / MODALS += mission_panel·reward·dialogue·cutscene·coach·new_block_card.
##   push로 덮인 화면 = 숨김 + process_mode DISABLED(가려진 화면 처리 중지 — LK-T07 OFF-1), 다시 드러나면 원래 값. 모달 아래 화면은 덮인 것으로 보지 않는다(보상 모달 아래 퍼즐 3D는 계속 돈다).
##   coach·new_block_card는 퍼즐 화면이 자식 오버레이로 띄운다(UI_UX_SPEC §5.9·§5.12) — 표 등록은 열거·시험용
## (v0.9.17 — P6 단계 0, UI_UX_SPEC §2.1 "P6 새 화면 4" 표) SCREENS += character_status · learning_guide · parent_corner(셋 다 push — 덮인 화면은 숨김·처리 중지,
##   설정과 같은 "S(모달 스택)") / MODALS += break_reminder(open_modal). 인수: character_status {tab} · learning_guide {tab, stage_id} · parent_corner {} · break_reminder {minutes}.
##   표에 넣는 것은 그 씬과 같은 커밋(없는 씬을 등록하면 UX-A 화면 순회가 깨진다 — 단계 0은 이름만). **GameState에 새 Overlay 값 없음**: 넷 다 GameManager 흐름을
##   바꾸지 않는 UI 스택 화면이다(일시정지에서 연 학습 가이드는 PAUSED 위 push — PAUSED 그대로). 쉬어 가기 카드는 퍼즐 실행 중·다른 모달이 떠 있으면 끝날 때까지 미룬다
## 화면 쪽 공개 보조(P4-U CR-G1 — 시험·SceneManager가 부른다): 월드맵 화면 get_card_world_ids() -> Array[StringName](지금 쪽에 그린 섬 카드의 world_id, 왼쪽부터 —
##   WorldManager 카드 순서 그대로, IT-MR-01·MT-155) · 덮개 loading_overlay set_transition(kind: Variant, reduce_motion: Variant = null)(kind = &"tile_flip"·&"cloud_wipe"·그 밖 = 페이드
##   또는 Route — 그 transition, 움직임 줄이기면 페이드)·get_transition()·get_progress() · 문장 LocText.set_key(key, args, key_arg_names)(값이 번역 키인 인수를 그릴 때마다 번역)
static func auto_scale_for(window_size: Vector2) -> float: ...   # D-036 자동 배율 식(창 크기만으로)
var window_size_override: Vector2i = Vector2i.ZERO   # 시험 보조: 0이 아니면 배율·레이아웃을 이 창 크기로 계산(headless 창은 엔진이 1280×720으로 되돌린다 — IT-SL-02)
```

```gdscript
# presentation/input/input_manager.gd — Main 자식, process_mode = ALWAYS (P2, 메뉴 액션은 P1)
class_name InputManager
extends Node
## InputMap 액션 → 의도. 문맥 스택 맨 위만 입력을 받는다(겹침 차단). 액션·기본 키 표의 정본 = ADR-0026.
## 빈 스택 = 메뉴 문맥(ui_* 액션만, 이동·점프 없음).
enum Context { EXPLORE, PUZZLE, UI_MODAL }
signal action_triggered(action: StringName)   # 눌림 1회 — &"jump" | &"interact" | &"pause" | &"ui_back" | &"program_run" …
signal context_changed(top: Context)
func setup(services: AppServices) -> void: ...
func push_context(context: Context, owner: Object) -> int: ...   # 토큰을 돌려준다. owner가 해제되면 자동 pop(누수 방지)
func pop_context(token: int) -> void: ...
func top_context() -> Context: ...
func has_context() -> bool: ...
func get_move_vector() -> Vector2: ...       # 맨 위가 EXPLORE일 때만, 아니면 Vector2.ZERO(퍼즐 중 이동 키는 보코를 못 움직인다 — REQ-MODE-902)
func is_run_held() -> bool: ...              # EXPLORE 달리기
func get_camera_orbit() -> float: ...        # -1..1, 키 + 오른쪽 드래그 합(EXPLORE만)
func set_locked(locked: bool, reason: StringName) -> void: ...   # 전환 중 잠금(SceneManager §7.4 S1·S7)
# --- v0.9.4 보조(P2-B N-B05 — ADR-0026 범위 안, 위 계약 불변) ---
func is_locked() -> bool: ...
func is_explore_active() -> bool: ...        # 맨 위 문맥 = EXPLORE이고 잠기지 않음
func get_camera_zoom() -> float: ...         # 지난 질의 뒤 모은 휠 칸 수(+ = 멀리, EXPLORE만 — 읽으면 비워진다)
func accepts(action: StringName) -> bool: ... # 지금 문맥이 그 눌림 액션을 받는가: 잠김 = 없음, ui_back·pause = 모든 문맥, jump·interact = EXPLORE만, debug_overlay = debug_reactions일 때만
func trigger(action: StringName) -> bool: ... # accepts면 action_triggered 1회(시험·디버그 런처가 실제 키와 같은 길로 — 잠금·문맥 포함)
func process_event(event: InputEvent) -> bool: ...   # _unhandled_input 본체(시험이 직접 부른다). 텍스트 입력 포커스 = UI_MODAL처럼(ADR-0026 결정 8)
var debug_reactions: bool                     # F3(debug_overlay)를 action_triggered로 낼지 — 셸에서는 App이 셸 프로필로 정한다(§4.1, v0.9.4). 빈 스택의 top_context() = UI_MODAL(P1 동작 — 메뉴 문맥은 has_context() == false로 구별)
```

```gdscript
# presentation/audio/audio_manager.gd — Main 자식 (P2 기본 · P6 다듬기)
class_name AudioManager
extends Node
## 버스 음량(settings audio.*), 음악 교차 페이드(MusicA/MusicB), 효과음 풀 8개. 소리 참조 해석 = AssetLoaderPort(core.sfx.* · core.music.* · 모듈 assets/ 상대 경로).
## v0.9.4 P2 기본(P2-D N-D07 — 음악 교차 페이드·SimulationEvent 소리 표는 P6): 버스 Master + Music·Sfx·Voice — `default_bus_layout.tres`가 없어
##   **없으면 실행 중에 만든다**(이름으로 찾아 두 번 만들지 않음, 버스 배치 파일은 P6과 함께). 효과음 = core.sfx.* → AssetLoaderPort.resolve → load_now(core),
##   해석 실패 WARN은 참조마다 1번. 화면은 AudioManager를 모른다 → **트리(Main 아래)에 들어오는 모든 BaseButton의 pressed → play_ui(&"tap")**
##   (SceneTree.node_added — 셸 수명 동안 하나). UI kind 3개(tap·back·toast)는 P2에 모두 core.sfx.ui_tap.
signal music_changed(ref: StringName)
signal sfx_played(ref: StringName)                            # v0.9.4 — 진단·시험
func setup(services: AppServices) -> void: ...                # events.settings_changed(&"audio") 구독
func play_music(ref: StringName, fade_sec: float = 1.0) -> void: ...
func stop_music(fade_sec: float = 1.0) -> void: ...
func play_sfx(ref: StringName) -> bool: ...                   # 풀이 차면 가장 오래된 소리를 끊고 재생. 해석 실패 = false + WARN(소리 없이 진행)
func play_ui(kind: StringName) -> void: ...                   # 버튼·뒤로·토스트 소리(UI_UX_SPEC 소리 절)
func play_for_events(events: Array[SimulationEvent]) -> void: ...   # SimulationEvent 종류 → 소리 키(대응 표는 UI_UX_SPEC 소리 절, P6)
func apply_volumes(audio: Dictionary) -> void: ...            # 0~1 → dB, 0이면 그 버스 음소거
func preview_volume(key: StringName, value: float) -> void: ...   # v0.9.3(수정 라운드 B-03) — 설정 화면 손잡이 미리 듣기(저장 전 — UIManager.audio_preview_requested를 App이 잇는다). 저장된 값이 따라잡으면(settings_changed(&"audio")) 그 미리 듣기 항목을 지운다. P1 = Master 버스만
func set_focus_muted(muted: bool) -> void: ...                # audio.mute_when_unfocused
# --- v0.9.4 보조(시험·진단 — 위 계약 불변) ---
func get_play_log() -> Array[StringName]: ...   # 재생 요청한 참조(최근 64개)
func played_count(ref: StringName) -> int: ...
func clear_play_log() -> void: ...
func get_pool_size() -> int: ...
func get_applied_master() -> float: ...
func get_applied_volume(key: String) -> float: ...
# --- v0.9.17 P6 단계 0 계약(구현 P6-SN — 위 계약 불변, 더하기만) ---
const MUSIC_FADE_SEC: float = 1.0                     # 곡을 바꿀 때 MusicA ↔ MusicB 교차 페이드
const RUN_FILTER_SEC: float = 0.5                     # 편집 ↔ 실행 소리 결이 바뀌는 시간(GAME_DESIGN §10.3)
## 곡 고르기(GAME_DESIGN §10.3): GameManager.state_changed·route_requested를 듣고(setup에서 잇는다 — 허브·장면 관리자 파일은 고치지 않는다)
##   MAIN_MENU·WORLD_MAP = core.music.title · HUB·PUZZLE·RESULT = 그 월드 WorldDefinition.theme.music(null = stop_music) · 끝 화면(모달 ending) = core.music.ending.
##   같은 참조면 다시 시작하지 않는다. 판단만 하는 정적 함수 — 시험이 상태 → 곡을 표로 본다
static func music_for(flow: GameState.Flow, world_music: StringName, ending: bool) -> StringName: ...
## 2레이어 대신(Q-PB-3): true = 실행 중(필터 풀림 · 0 dB), false = 편집 중(저역 통과 · −3 dB). 퍼즐 밖에서는 필터 없음(set_run_intensity를 부르지 않고 곡이 바뀌면 풀린다)
func set_run_intensity(running: bool) -> void: ...
## 보드 사건 → 소리 키(UI_UX_SPEC §6.14 표 "보드 사건" 열 — 정적·결정적). 소리 없는 사건 = &"". tile_style = 그 월드 theme.tile_style(발소리 고르기)
static func sfx_for_event(event: SimulationEvent, tile_style: StringName) -> StringName: ...
## play_for_events 본문(P6): 사건마다 sfx_for_event → play_sfx. 한 명령의 사건 열에서 같은 키는 한 번만(겹침 방지). npc_spoke = play_npc_voice
## NPC 옹알이: core.sfx.npc_voice를 npc_id 결정적 해시로 음높이 0.85~1.25배(GAME_DESIGN §10.2 — 모듈 NPC 이름을 키에 쓰지 않는다)
func play_npc_voice(npc_id: StringName) -> void: ...
static func npc_voice_pitch(npc_id: StringName) -> float: ...
# --- v0.9.19 보조(Queen D-116 CR-I0-2 — P6-I0 CR-SN-4, 위 계약 불변) ---
func stop_all_sound() -> void: ...     # 끝낼 때: 음악·효과음·보드 소리 대기열을 페이드 없이 바로 멈추고 재생 객체를 놓는다 + 곡 참조 비움(music_changed("")). App.stop_sound_then이 부른다
func is_any_playing() -> bool: ...     # 지금 소리를 내는 플레이어가 있나(효과음 풀 · 음악 — 시험·진단)
# --- v0.9.24 결과 소리(BUG-0111 — P8-J, 더하기만) ---
static func result_key(success: bool, stars: int) -> StringName: ...   # 성공 = 별 수별 success_1~3, 실패 = fail
func play_result(success: bool, stars: int, presenter: BoardPresenter) -> void: ...   # 퍼즐 화면이 실행마다 한 번. 앞 보드 소리가 남아 있으면 그 뒤에(UI_UX_SPEC 6.14절 ⑤)
```

**AudioManager P6 규칙**(v0.9.17): ① `ui_press` 이름은 없다 — 버튼 누름 = `core.sfx.ui_tap` 하나(UI_UX_SPEC §6.14를 코드 이름으로 맞춤) ② 효과음 표 `SFX_TABLE`(재생 음량·시작 위치)에 새 키 31을 넣는 것은 그 파일과 같은 커밋(P6-SN) ③ `set_focus_muted` P6 = Master만이 아니라 Music·Sfx·Voice 함께(지금처럼 Master 음소거로 충분하면 그대로 — 결과 동작만 계약: 창이 뒤로 가면 모든 소리 0, 읽어 주기 `stop()` — §5.8.1 SP-5) ④ 버스 배치 파일(`default_bus_layout.tres`)은 만들지 않는다 — 실행 중 버스 만들기 그대로(필터 = Music 버스의 AudioEffectLowPassFilter 하나를 그때 더한다). ⑤ **출력 없음(v0.9.18 — P6-SN N-SN-16, 단계 1.5 브리프 5절 9)**: 오디오 드라이버가 출력 없는 드라이버(`Dummy` — 헤드리스 CI·벤치·출력 장치 없는 PC)면 플레이어에 스트림·음량만 걸고 재생은 하지 않는다(종료 때 재생 객체가 남지 않게 — 어차피 들리지 않음). 기록·곡 고르기·페이드·소리 결 상태는 그대로 ⑥ 끝 화면 음악 = 한 곡(`core.music.ending` — 메들리는 미룸, Queen D-114 Q-SN-2 · GAME_DESIGN §10.3). ⑦ **구현 세부(v0.9.19 — Queen D-116, P6-SN N-SN-02 · 06 · 07 · 11 · 13 — GAME_DESIGN §10.3에 같은 값)**: 곡 = `route_requested`에서 미리(전환 구름 동안) 교차 페이드 1.0 s, `state_changed`에서 다시 맞춤(같은 곡이면 그대로) · 소리 결 = Music 버스 저역 통과 3,000 Hz + 음악 플레이어 −3 dB ↔ 풀림 0 dB, 0.5 s(−3 dB는 플레이어 음량에 — 버스 음량 = 설정 값) · 보드 사건 소리 = 그 사건 첫 단계 시작 시각 ÷ 표현 속도에 낸다(늦은 소리 대기열은 트리 일시정지면 멈춤, 그 사이 세대가 바뀌거나 표현이 다시 맞춰지면 버림) · 창 떠남 = AudioManager가 `NOTIFICATION_APPLICATION_FOCUS_OUT/IN`을 직접 받아 `audio.mute_when_unfocused`면 Master 음소거 + 읽어 주기 `stop()` · 업적 소리 `core.sfx.achievement` = AudioManager가 `achievement_unlocked`를 직접 듣고 낸다(토스트 쪽은 소리를 내지 않음).

```gdscript
# presentation/camera/camera_controller.gd — 콘텐츠 씬 안(허브 CameraRig, PuzzleStage CameraRig) (P2)
class_name CameraController
extends Node3D
## 탐험 추적(스프링 암·충돌 회피·자동 정렬), 퍼즐 보드 프리셋(presets.json board_camera), 대화 투샷, 컷신 이동.
## 값은 GAME_DESIGN §4.1.3·UI_UX_SPEC §4.7. 퍼즐 SubViewport 안 카메라는 own_world_3d라 허브 카메라와 섞이지 않는다(D-037).
enum Mode { EXPLORE_FOLLOW, BOARD, DIALOGUE, CUTSCENE }
signal mode_changed(mode: Mode)
func setup(services: AppServices, input: InputManager) -> void: ...
func follow(target: Node3D, preset_id: StringName = &"follow_default") -> void: ...
func frame_board(preset_id: StringName, board_size: Vector2i) -> void: ...
func rotate_board(quarter_turns: int) -> void: ...      # gameplay.allow_camera_rotate일 때만 버튼이 부른다
func frame_two_shot(a: Node3D, b: Node3D, duration_sec: float) -> void: ...
func set_shot_band(band: Vector2) -> void: ...         # (Core 0.5.0) 투샷이 쓸 세로 띠(화면 높이 비율: 위 끝 · 대화 상자의 위 변) — 대화 중에 바뀌면 다시 맞춘다
func move_to(position: Vector3, look_at: Vector3, duration_sec: float) -> void: ...   # CutsceneFacade.move_camera_to의 구현
func set_mode(mode: Mode, blend_sec: float = 0.4) -> void: ...
func get_camera() -> Camera3D: ...
# --- v0.9.4 보조(P2-B N-B06 · 수정 라운드 A-01~A-03, 위 계약 불변). frame_board·rotate_board는 P3까지 모드만 바꾸는 스텁(UX-A10 퍼즐 카메라 = P3) ---
func get_mode() -> Mode: ...
func get_view_yaw() -> float: ...            # 탐험 이동의 카메라 기준 방향
func get_distance() -> float: ...            # 지금 팔 길이(가림으로 당겼으면 짧다)
func get_zoom() -> float: ...
func get_pitch() -> float: ...
func is_occluded() -> bool: ...
func is_turning_by_hand() -> bool: ...       # Q/R·오른쪽 드래그 중 또는 놓은 뒤 감쇠 0.3 s 동안(PlayerController가 이동 기준 yaw를 다시 잡는다)
func hold(enabled: bool) -> void: ...        # 낙하 중 위치 고정(바라보기만)
func is_holding() -> bool: ...
func snap(align_behind: bool = false) -> void: ...   # 복귀 때 즉시(지도를 가로지르는 휘돌기 없음)
func is_target_on_screen(target_point: Vector3) -> bool: ...
func step(delta: float) -> void: ...         # 한 프레임 갱신 본체(시험이 시간을 직접 구동)
## 탐험 추적 규칙(v0.9.4 — 수치 정본 GAME_DESIGN §4.1.3, 상수 표 presentation/camera/camera_tuning.gd):
##   ① 가림 = **당기기**(대상 가슴에서 바라보는 점까지, 그 점에서 카메라 쪽으로 반지름 0.25 m 구 쓸기 — 막히면 즉시 짧게, 풀리면 천천히).
##      막힌 길이를 올려 잡지 않는다 → 카메라는 **충돌 지형 안에 절대 들어가지 않는다**(Queen D-051 E-1). 기본 높이각 팔이 1.0 m보다 짧으면
##      높이각을 40°~89°(5° 간격)에서 1.0 m를 확보하는 첫 값으로 올려 벽 위에서 내려다본다(A-01 — 반투명 처리는 고르지 않음: 카메라 자리가 벽 안이면 E-1 위반)
##   ② 머리 점(발 + 1.2 m)이 수직 시야 ±(30° − 4°) 밖이면 자리를 그대로 둔 채 위·아래로 기울인다(A-03 — 짧은 팔 점프에서 머리가 화면 밖으로 안 나감)
##   ③ 자동 정렬은 대상이 카메라 앞쪽 ±60° 안으로 갈 때만(A-02 — 옆걸음·뒤로 걷기는 정렬 안 함)
##   ④ 대상이 공중이면 바라보는 점이 마지막 바닥보다 1 m 넘게 내려가지 않는다(N-B09 — 가장자리 낙하 때 카메라가 섬 아래로 끌려가지 않게)
```

```gdscript
# presentation/explore/player_controller.gd — 허브 씬 Player(player.tscn) (P2)
class_name PlayerController
extends CharacterBody3D
## 탐험 모드 물리 이동(걷기·달리기·회전·점프·낙하 복귀)과 상호작용 감지. 모양·애니메이션은 CharacterRig만 건드린다(§9).
## 퍼즐 모드에는 없다(REQ-MODE-902). 수치 정본 = GAME_DESIGN §4.1.2, 코드 상수 표 = presentation/explore/player_tuning.gd 한 곳.
signal interacted(target_id: StringName)             # NPC·게시판·물체 — WorldHubController가 받는다
signal focus_target_changed(target_id: StringName)   # 가장 가까운 상호작용 대상(&"" = 없음) — HUD 말풍선
signal fell_and_recovered()                          # 섬 밖 낙하 → 1.0 s 뒤 마지막 안전 지점(벌점 없음)
func setup(services: AppServices, input: InputManager, rig: CharacterRig, camera: CameraController) -> void: ...
func set_input_enabled(enabled: bool) -> void: ...   # 대화·컷신·전환 중 false
func place_at(position: Vector3, facing: Vector3) -> void: ...   # 마커 위치로(속도 0). 구름 퐁 연출 중이면 연출을 끊는다
func get_rig() -> CharacterRig: ...
# --- v0.9.4 보조(P2-B N-B01 · P2-D N-D05·N-D11 · 수정 라운드 A-05 — 위 계약 신호 3개·메서드 불변, 더하기만) ---
signal unstuck(recovered_to_point: bool)             # 끼임 감시가 빠져나오기를 함(진단 — 1단계 들어 올림 false · 2단계 복귀 지점 true)
signal jumped()                                      # 점프 시작(효과음·진단)
signal landed(fall_speed: float)                     # 공중 ≥ 0.12 s 뒤 바닥에 닿음 — 닿기 직전 아래 속도 m/s(착지 소리)
signal cloud_popped()                                # 낙하 복귀 순간 "구름 퐁" 시작(효과음·진단)
func set_rig(rig: CharacterRig) -> void: ...         # setup의 rig 인수와 같은 길(리그는 주입 — 구체 클래스를 모른다)
func set_input(input: InputManager) -> void: ...
func set_camera(camera: CameraController) -> void: ...
func set_spawn(spawn_position: Vector3) -> void: ...
func set_recovery_points(points: PackedVector3Array) -> void: ...   # 허브가 정한 복귀 지점(RecoveryPoints/*)
func set_fall_limit(y: float) -> void: ...           # 섬 밖 높이(FallLimit — 없으면 생성 지점 − 4 m)
func get_fall_limit() -> float: ...
func is_input_enabled() -> bool: ...
func is_recovering() -> bool: ...                    # 낙하 1.0 s 동안만(구름 퐁 연출 중엔 false)
func is_cloud_popping() -> bool: ...
func get_last_safe_position() -> Vector3: ...
func recovery_target() -> Vector3: ...
func get_focus_target_id() -> StringName: ...
func get_interaction_area() -> InteractionArea: ...
func get_horizontal_speed() -> float: ...
func get_facing() -> Vector3: ...
func is_turning_in_place() -> bool: ...
func get_watchdog() -> StuckWatchdog: ...
var script_timer: Callable                           # 물리 처리 한 번의 µs를 받는 함수 — WorldHubController가 PerfSampler.add_script_usec(&"player")로 잇는다(PERFORMANCE_PLAN §1.2 player_ms)
## 낙하 복귀 규칙(v0.9.4 — P2-B N-B02, GAME_DESIGN §4.1.2 "마지막 안전 지점" ↔ TEST_PLAN SCN-02 "정해진 복귀 지점"을 함께): 바닥에 0.25 s 이상
##   서 있던 마지막 위치를 기억하고, 섬 밖 높이 아래로 내려간 때부터 1.0 s 뒤 **허브가 정한 복귀 지점 중 그 위치에 가장 가까운 곳**으로(복귀 지점이
##   없으면 생성 지점) — 가장자리 바로 앞에 다시 서서 또 떨어지지 않게. 옮기는 순간 "구름 퐁"(GAME_DESIGN §4.1.2) 1.0 s 동안 조작을 받지 않는다.
## 46°보다 가파른 면(v0.9.4 — 수정 라운드 A-06): 다리 광선이 받치는 면도 매 물리 프레임 발밑·발끝 아래를 쏘아 본다 — 오르막 성분을 빼고(벽처럼),
##   발밑이 가파르면 미끄러져 내려간다. 그 동안은 "걸을 수 있는 바닥"이 아니다(코요테·점프·제자리 회전·안전 지점 기억 없음).
```

---

## 6. 런타임 흐름

### 6.1 부팅 · 모듈 발견/검증/등록 (D-009)

```mermaid
sequenceDiagram
    autonumber
    participant Main as Main (main.tscn)
    participant App as App (Autoload)
    participant CR as CompositionRoot
    participant Set as SettingsService
    participant Loc as LocalizationManager
    participant Data as CoreDataLoader
    participant Mod as ModuleService
    participant Src as ResModuleSource
    participant Val as ModuleValidator
    participant Reg as WorldRegistry
    participant Save as SaveManager
    participant GM as GameManager
    participant SM as SceneManager
    Main->>App: boot(self)
    App->>CR: build(AppConfig)
    CR->>CR: platform.acquire_instance_lock(save_root) — user:// 쓰기 전 맨 처음(§5.8 LK-1~LK-6, v0.5)
    Note over App,GM: instance_lock.status == held(두 번째 실행) → Core 카탈로그만 읽고 GM.report_boot_failure(already_running) → "보코가 이미 켜져 있어!" → 종료. 저장·설정 I/O 0(LK-5)
    CR->>Data: blocks.json · mechanics.json · progression/*.json · asset_keys · presets (build 안 — composition만 infrastructure를 안다)
    Data-->>CR: BlockRegistry · MechanicRegistry · XpTable … (실패 = Core 버그 → AppServices.boot_errors)
    CR-->>App: AppServices (모든 포트 구현 주입)
    App->>Loc: load_core_catalogs() (CoreDataPort: localization/ko, en — §5.14.8)
    App->>Set: load_or_default() → apply_all() (locale = resolve_initial_locale, display)
    Note over App,GM: boot_errors가 있거나 Core 카탈로그 실패면 GM.report_boot_failure(e) → BOOT_ERROR (§5.14.2 T2)
    App->>Mod: discover_all()
    Mod->>Src: list_module_dirs()
    loop 모듈 디렉터리마다 (서로 독립)
        Mod->>Val: validate(dir, source)
        Val->>Src: read_text(manifest.json / world.json / stages/*.json)
        Val->>Src: raw_file_exists / resource_exists (thumbnail, entry_scene, locales…)
        Note over Val: 부팅 검증 = BOOT 프로필(파일 목록·크기·스키마·ID·버전·참조 ID·보안 텍스트 검사).<br/>스크립트·씬은 로드하지 않는다(load = 코드 실행). 어휘 검사(중복 키 등)는<br/>릴리스 빌드의 builtin만 생략(D-034). 씬 마커·스크립트 로드 검사는 CI(FULL)와 월드 진입 시(§6.2)
        alt 오류 없음
            Val-->>Mod: ModuleValidation(ok, 파싱된 모델)
        else 오류 있음
            Val-->>Mod: issues → quarantined (게임은 계속)
        end
    end
    Mod->>Mod: DependencyResolver (위상 정렬 · 순환 · 실패 전파)
    Mod->>Reg: register(loaded)
    Mod->>Loc: register_module_catalogs(loaded)
    Mod-->>App: ModuleLoadReport → user://logs/module_report.json, events.module_report_ready
    App->>Save: load_or_create() → SaveLoadResult (복구 순서 · 마이그레이션, DATA_MODEL §12.5)
    App->>App: progression.reconcile(Reg) (없는 모듈 기록은 보존)
    App->>GM: start()
    GM-->>SM: route_requested(Route.main_menu({first_run}))
    SM->>SM: §7.4 S1~S7 → UIManager.replace(&"main_menu") (+ first_run push)
    SM-->>GM: on_route_finished(route) → Flow = MAIN_MENU
```

**P1 구현 범위(v0.9.3 — P1-E 구현 계약 더하기, 수정 목록 F-19 · Queen Q-E3)**: ① 테스트는 `App.boot(main, TestServices.build(…))`로 조립을 건너뛰고(§4.1 App 공개 보조), 끝에 `App.shutdown()` ② build 안 Core 데이터 읽기는 **P1에 있는 파일만** — `assets/asset_keys.json`(P1 당시: 없으면 Core 자산 키 대조 생략 + INFO — **v0.9.4: P2부터 없음 = `boot_errors`**, §4.2), `blocks.json`·`mechanics.json`·`progression/*.json`은 P3·P4 산출물이라 읽지 않는다(BlockRegistry·MechanicRegistry = P1 스텁, §13.0) ③ 개발 런처 인수는 build가 잠금 **전에** 읽는다(§4.2) ④ App은 `game.start()` 뒤 디버그 개발 인수(`--auto-quit=`·`--ui-tour --out=`·`--save-probe` — §4.1)를 본다 ⑤ SceneManager의 P1 Route = MAIN_MENU·BOOT_ERROR·TEST_SCENE만 화면이 있다 — WORLD_MAP(P4)·HUB(P4)·PUZZLE(P3)은 S6에서 `screen_unavailable`(args `route` = `Route.kind_name`)로 실패 → T18 대체 경로(§5.14.3 표 아래).

부팅 시간 원칙: 부팅에서는 **씬·메시·텍스처·모듈 스크립트를 로드하지 않는다**(존재 확인·텍스트 검사만). 월드 자산은 월드 진입 때 로드한다(원문 §10 초기 로딩 최소화). 같은 검증 코드를 CLI·CI는 FULL 프로필(로드 검사·기준 해답 실행 포함)로 돌리고, Phase 8 릴리스 게이트는 내보내기 직전 같은 소스로 `validate_modules.gd --all --profile full` PASS를 요구한다(D-034 — 릴리스 부팅이 어휘 검사를 생략해도 되는 근거). 부팅 모듈 단계 예산은 PERFORMANCE_PLAN(MODULE_SYSTEM U-MS-09).

### 6.2 월드 진입(탐험 모드) → NPC 미션 → 스테이지(퍼즐 모드) 진입

```mermaid
sequenceDiagram
    autonumber
    actor Kid as 아이
    participant WMap as WorldMapScreen
    participant GM as GameManager
    participant WM as WorldManager
    participant SM as SceneManager
    participant RM as ResourceManager
    participant Hub as WorldHubController (허브 씬 루트)
    participant PC as PlayerController
    participant MP as MissionPanel
    participant MS as MissionService
    participant Stg as StageManager
    Kid->>WMap: 섬 선택
    WMap->>GM: enter_world(world_id)
    GM->>WM: can_enter(world_id) (UnlockSpec 판정)
    GM-->>SM: route_requested(HUB, world_id)
    SM->>SM: 전환 연출 시작 · load_generation++ (늦은 로딩 결과 버림)
    SM->>RM: release_scope("world:<이전>") · request_async(entry_scene, "world:<id>")
    RM-->>SM: load_finished
    SM->>SM: 마커 확인(받은 PackedScene의 SceneState — FULL에서 이미 확인한 것을 다시 확인. 없으면 REF_ENTRY_SCENE_FAILED 보고 + "쉬는 중" 안내 + 월드맵 복귀, 이번 실행 동안 unavailable)
    SM->>Hub: setup(services, {world_id}) → add_child
    Hub->>Hub: 마커 위치에 PlayerController · NpcView · 미션 게시판 생성(Core 씬)
    Kid->>PC: 걸어가 NPC 앞에서 상호작용
    PC->>Hub: interacted(npc_id)
    Hub->>MS: get_offer(npc_id)
    MS-->>Hub: MissionOffer(mission, 다음 스테이지, 상태)
    Hub->>MP: show(offer) — 대사(intro_keys) · 목표 · 보상 미리보기
    Kid->>MP: 수락
    MP->>MS: accept(mission_id) → 저장(미션 상태 accepted)
    MP->>GM: enter_stage(stage_id)
    GM->>Stg: open_stage(stage_id) → StageSession (BoardSimulation · ExecutionController · 초안 복원)
    GM-->>SM: route_requested(PUZZLE, stage_id)
    SM->>SM: 허브 인스턴스 queue_free(PlayerController 포함 — 퍼즐 모드엔 없음, REQ-MODE-902) · 허브 PackedScene은 world 범위 캐시에 남김 · ContentRoot는 비움
    SM->>SM: UIManager.replace(CodingEditorScreen) → host = screen.get_3d_host() (BoardViewport: SubViewport, own_world_3d=true — D-037)
    SM->>SM: 퍼즐 씬 인스턴스화 → PuzzleStage.setup(services, {session}) → host.add_child(PuzzleStage)
```

### 6.3 프로그램 실행 1스텝 (Editor → ProgramModel → Validator → Interpreter → CommandDispatcher → BoardSimulation → SimulationEvent → CharacterRig → 다음 스텝)

```mermaid
sequenceDiagram
    autonumber
    actor Kid as 아이
    participant Ed as BlockEditor
    participant PM as ProgramModel
    participant EC as ExecutionController
    participant PV as ProgramValidator
    participant VM as ProgramInterpreter
    participant Dbg as ExecutionDebugger
    participant CD as CommandDispatcher
    participant Sim as BoardSimulation (ProgramWorldPort)
    participant Pres as BoardPresenterAdapter (CommandPresenterPort)
    participant Rig as ActorView + CharacterRig
    Kid->>Ed: 실행(Run) 누름
    Ed->>EC: prepare(PM.duplicate_deep(), Sim, limits, palette, RunOptions{goal_evaluate})
    EC->>PV: validate(program, palette, limits)
    PV-->>EC: issues (error 있으면 → Ed가 블록 표시, 실행 안 함)
    EC->>VM: start(program, Sim, limits)
    Ed->>EC: run()  (generation = g, run_started(g, &"run"))
    loop PuzzleStage._process → EC.tick(delta) — 프레임마다 최대 frame_step_budget 단계
        EC->>VM: step()
        opt 감지 블록
            VM->>Sim: sense(&"blocked")
            Sim-->>VM: SenseResult(value, reason, cell)
        end
        VM-->>EC: StepResult(kind=command, node_id=n5, Command{move, seq=s})
        EC->>Dbg: on_step(result) → trace
        EC-->>Ed: node_entered(n5, g) (블록 강조 · 순서 번호)
        EC->>CD: dispatch(command, Sim)
        CD->>Sim: apply_command(command)
        Note over Sim: tick += 1 먼저 → 구름 발판 상태 변화·사라짐 판정(D-031) → 명령 적용
        Sim-->>CD: CommandOutcome(status, events[entity_state_changed{tick}?, actor_moved…], failure?, warning?)
        CD->>Pres: present(events, g, s)
        Note over EC: WAITING_PRESENTATION — VM은 멈춰 있음
        Pres->>Rig: walk 상태 + 바인딩된 Tween으로 칸 이동 (속도 배율)
        Rig-->>Pres: 트윈·애니메이션 끝
        Pres-->>CD: presentation_completed(g, s)
        CD->>CD: g == 현재 세대? (아니면 버림)
        CD-->>EC: command_completed(g, s, outcome)
        EC->>VM: resume(outcome)
        Note over EC: 아래 세 갈래 모두 ENDING에 들어가는 순간 run_concluded(report)를 먼저 낸다 → StageManager 평가·보상·저장(§6.5) → 그다음 연출(v0.5, QD-12)
        alt outcome.status == failed (낙하·연료 등)
            EC->>CD: present_outcome(false, failure, g) (state = ENDING)
            CD->>Pres: present_outcome(false, failure, g)
            CD-->>EC: outcome_presented(g) (state = FAILED)
            EC-->>Ed: run_finished(RunReport(ended_by=failed)) → 실패 설명(블록·칸)
        else 중간 목표 확인으로 충족(repeat_forever 안 / on_goals_met)
            EC->>CD: present_outcome(true, null, g) (ENDING → SUCCEEDED)
            EC-->>Ed: run_finished(RunReport(ended_by=goals_met)) → §6.5
        else VM FINISHED
            EC->>Sim: evaluate_goals()
            EC->>CD: present_outcome(충족?, goals_not_met?, g) (ENDING → SUCCEEDED/FAILED)
            EC-->>Ed: run_finished(RunReport(ended_by=finished)) → §6.5
        end
    end
```

- 명령 없이 계산만 하는 단계(변수·조건·반복 머리)는 한 프레임 `tick()` 안에서 여러 개 처리된다(`frame_step_budget`). 화면이 멈추지 않고, 같은 상태가 되풀이되는 반복은 몇 바퀴 안에 `endless_loop`로, 그 밖의 무한 반복은 `max_steps`·`max_commands`로 끝난다(원문 §5.3, CODING_ENGINE §5.9·§7).
- (용어 주의) 위 `EC.tick(delta)`는 **프레임 루프**이고, 보드의 **전역 틱**(`BoardSnapshot.tick`, D-031)은 단위 명령 1개마다 1씩 오르는 시뮬레이션 시간이다 — 둘은 무관하다.
- **한 단계 실행(Step)**: `step()`은 다음 *보이는 단계*(문장 블록 1개 진입 또는 단위 명령 1개의 표현 완료)까지 진행하고 `PAUSED`. 같은 VM·같은 디스패처를 쓴다(D-007, D-018 "같은 엔진"). Step만 눌러 끝까지 간 결과 == Run 결과(CODING_ENGINE DET-4).
- **headless**: `HeadlessRunner`(application, §3.2)는 같은 ExecutionController·VM·디스패처·`BoardSimulation`을 `InstantPresenter` + `VirtualClock`으로 루프에서 돌린다(기준 해답 검증·CLI·단위 테스트). `InstantPresenter`는 같은 호출 안에서 완료를 보내고 컨트롤러는 재귀 없이 상태 기계 루프로 이어 간다.

### 6.4 중지 · 초기화 · 일시정지 · 씬 전환 중 실행 취소 — 실행 세대(generation) 번호

규칙: ExecutionController는 정수 `generation`을 가진다. **run·step 시작·stop·reset·close(세션 닫기) 때마다 1 올린다.** 모든 표현 요청과 완료 통지는 세대 번호를 달고 다니며, 현재 세대와 다르면 **조용히 버린다**. 같은 방식을 씬 로딩(SceneManager `load_generation`)과 저장 디바운스 타이머에도 쓴다.

```mermaid
sequenceDiagram
    autonumber
    actor Kid as 아이
    participant Ed as CodingEditorScreen
    participant EC as ExecutionController
    participant CD as CommandDispatcher
    participant Pres as BoardPresenterAdapter
    participant SM as SceneManager
    Note over EC: 실행 중 · generation = 7 · 명령 s=12 표현 중
    Kid->>Ed: 중지(Stop)
    Ed->>EC: stop()
    EC->>EC: generation = 8 · VM 폐기 · state = STOPPED
    EC->>CD: set_generation(8)
    EC->>CD: cancel(7)
    CD->>Pres: cancel(7) (트윈 kill, 완료 신호 없음)
    EC->>CD: sync_to(Sim.snapshot()) (3D를 시뮬레이션 자리로 — 보드는 멈춘 자리 그대로)
    Pres--xCD: (만약 늦게) presentation_completed(7, 12)
    CD->>CD: 7 ≠ 8 → 버림
    EC-->>Ed: run_finished(RunReport(ended_by=stopped))
    Kid->>Ed: 초기화(Reset)
    Ed->>EC: reset()
    EC->>EC: generation = 9 · Sim.restore(초기 스냅숏 — tick 0)
    EC->>CD: cancel(8) · sync_to(초기 스냅숏) (즉시 배치, 구름 발판도 틱 0 상태로)
    Note over Kid,EC: 재시작(Restart) = reset() 후 곧바로 run() (generation 10)
    Note over Kid,SM: 실행 중 "섬으로"(일시정지 메뉴 — 트리 정지 중, T14 떠나기 순서 ①~④, v0.5)
    Kid->>Ed: 일시정지 메뉴 「섬으로」
    Ed->>Ed: ① 메뉴 오버레이 닫기
    Note over Ed,SM: Ed → GameManager.leave_stage(HUB) — 화면은 흐름 요청만(R-19)
    SM->>EC: ② (StageManager.close_stage 경유) stop()·close() → 실행 중이면 stop 보고서 1개 · generation++ · CLOSED
    Note over SM: ③ GameManager: PAUSED 해제 → overlay_changed(PAUSED, false) → Main이 get_tree().paused = false (같은 호출 안)
    Note over SM: ④ route_requested(HUB) → SceneManager.request(): S1만 동기, S2~ 는 call_deferred(§7.4 SC-8)
    SM->>SM: (다음 유휴 시점) 퍼즐 씬 teardown · queue_free → 노드에 묶인 Tween도 함께 사라짐
    Pres->>Pres: is_alive() == false → 이후 present()는 아무것도 하지 않음(디스패처가 기다리지 않고 완료 처리)
```

- **일시정지(Pause)**: `pause(reason)`는 VM을 더 진행하지 않는다. 지금 표현 중인 명령 1개는 끝까지 재생한 뒤 멈춘다(최대 한 칸 — 0.3~0.6 s, 아이에게 "멈췄다"가 바로 보이는 범위). 이유는 집합 `{user, menu, focus}`로 쌓이고 `resume(reason)`은 그 이유만 지운다 — 모두 지워져야 이어 간다. **일시정지 메뉴**(v0.5, QD-11): 허브·퍼즐이 `GameManager.set_overlay(PAUSED, true)` → `overlay_changed` → **Main이 `get_tree().paused = true`**(트윈·PAUSABLE 콘텐츠 즉시 정지, GM-7) · UIManager가 메뉴를 연다(오버레이 = ALWAYS, §7.1) · 퍼즐 화면이 `pause(&"menu")`. 메뉴에서 떠날 때의 순서는 T14 ①~④(오버레이 닫기 → stop·close → 해제 → 전환 요청).
- 트윈은 반드시 **노드에 묶어** 만든다(`node.create_tween()`). `get_tree().create_tween()`으로 캐릭터를 움직이지 않는다(씬이 사라진 뒤 콜백이 살아남지 않게).
- 실행 시간 한도(`max_run_ms`)는 `ClockPort.now_msec()`로 잰 프레임 사이 시간(최대 250 ms로 자름) × 현재 속도의 합(**1배속 환산**)이며 RUNNING·STEPPING·WAITING_PRESENTATION에서만 쌓는다 — 일시정지·연출 시간은 빠지고 느린 속도로 보는 아이가 손해 보지 않는다(CODING_ENGINE §7.3).
- 표현이 `max(8000, 8000/속도)` ms 안에 끝나지 않으면(표현 계층 고장) 경고 로그 `presentation_timeout` → `sync_to(world.snapshot())` → 완료로 간주(CODING_ENGINE EC-W1) — 화면이 영원히 멈추지 않는다. **이 감시는 일시정지 시간을 세지 않는다**(v0.5, QD-11): `pause(reason)`가 감시를 멈추고 `resume`이 다시 건다 — 애니메이션 도중 일시정지 메뉴를 8초 넘게 열어 두어도 재개 때 거짓 `presentation_timeout`(보코 순간 이동)이 나지 않는다(세부 정본 CODING_ENGINE §6.8).

### 6.5 스테이지 완료 → 평가 → 보상 → 저장

```mermaid
sequenceDiagram
    autonumber
    participant EC as ExecutionController
    participant Stg as StageManager
    participant SO as StageOutcomeService (v0.9.11 — Q-P4-1)
    participant Ev as StageEvaluator + StarRater (domain)
    participant RC as RewardCalculator (domain)
    participant PS as ProgressionService
    participant MS as MissionService
    participant Save as SaveManager
    participant EM as EventManager
    participant GM as GameManager
    participant UI as UIManager (퍼즐 화면 경유)
    Note over EC: ENDING 진입 — 결과 확정(연출 전, v0.5 QD-12)
    EC-->>Stg: run_concluded(RunReport) (StageSession 중계)
    Stg->>Stg: attempt_id 확인(ST-5 — 이미 확정한 시도면 무시)
    Stg->>SO: conclude(session, report)
    SO->>Ev: evaluate(stage_def, report, attempt_info.to_facts()) → StageResult · 성공이면 StarRater.rate → stars
    alt 실패
        Note over UI: 실패 설명(FailureExplanation)은 퍼즐 화면이 EC.run_finished + ExecutionDebugger.explain()으로 직접 만든다 — StageManager는 화면을 부르지 않는다(§5.14.2 GM-3)
        SO->>PS: record_attempt(stage, result) → Save mark_dirty(디바운스) — 코인·별·XP 차감 없음, 재시도 무제한(D-026)
        SO-->>Stg: {result, grant: null}
        Stg-->>GM: stage_evaluated(result, null) (Flow = PUZZLE 그대로)
    else 성공
        SO->>RC: calculate(RewardInput) → RewardGrant (v0.9.11 — 아래 코드 블록)
        SO->>PS: apply_success(stage, result, grant) (최고 기록 · 코인 · XP · 아이템 · 잠금 해제 · 업적 기록)
        SO->>MS: on_stage_completed(stage_id) (미션 진행 · 완료)
        SO->>Save: save_now(&"stage_success") (원자적 쓰기 — 실패해도 메모리 진행은 유지)
        alt 저장 실패
            Save-->>EM: save_failed(error) → 토스트(보호자용 안내) · 다음 기회에 재시도
        end
        SO-->>EM: reward_granted(grant) · progress_changed(…)
        SO-->>Stg: {result, grant}
        Stg-->>GM: stage_evaluated(result, grant) → Flow = RESULT (T8, route 없음)
    end
    Note over EC,UI: 이 시점에 저장까지 끝났다 → 그다음 EC가 present_outcome(연출) 시작. 연출 중 나가기·창 닫기·크래시에도 결과가 남는다
    EC-->>UI: (연출 끝) run_finished(report) → 성공이면 퍼즐 화면이 UIManager.open_modal(&"reward", {stage_id})(v0.9.11 Queen D-074 단계 0 목록 4 — 보상 화면은 GameManager.get_last_result()·get_last_grant()를 읽는다) / 실패면 실패 설명. 세션이 닫히는 중(close_stage 안)에 온 run_finished는 무시(T8, CODING_ENGINE EC-END2)
```

**보상 계산 입력(v0.9.11 — Queen D-074 단계 0 목록 1)**: 옛 4인수 `calculate(result, previous_best, rewards, core_defaults)`로는 DATA_MODEL §11.1 규칙 5(미션·월드 완료)·6(업적)·8(스테이지 코인 엔티티 기록)·9(끈기 — 이전 attempts·completed)·10(레벨 업 — 이전 XP·레벨 표)의 입력이 모자라 한 값 객체로 묶는다. 모두 읽기 전용 — 계산은 입력을 바꾸지 않는다(RW-T17). 표 값 = GAME_DESIGN §7.4·§7.3(`rewards.json`·`xp_levels.json`, DATA_MODEL §11).

```gdscript
# core/domain/progression/reward_input.gd
class_name RewardInput
extends RefCounted
var stage: StageDefinition       # kind(도전 기본값)·stage_rewards()(덮어쓰기)·stage_id·mission_id
var result: StageResult          # success·stars·coins_collected·attempt_id
var progress: ProgressView       # 이 결과를 반영하기 **전** 진행(best_stars·attempts·completed·coins_collected·XP·보유 꾸미기·업적)
var table: RewardTable           # Core 기본 보상
var xp_table: XpTable            # 레벨 표
var mission: MissionDefinition   # 이 스테이지의 미션(없으면 null) — 규칙 5
var world: RegisteredWorld       # 이 스테이지의 월드(stage_list·completion·rewards.world_complete) — 규칙 5
var achievements: Array[AchievementDefinition]   # 새로 충족됐는지 볼 업적(P4 = 모듈 정의분 — Q-P4-10) — 규칙 6
var registry: WorldRegistry      # RewardGrant.unlocked 계산(null이면 빈 목록)

# core/domain/progression/reward_calculator.gd — 결정적·순수 정적 함수(DATA_MODEL §11.1 규칙 1~10)
class_name RewardCalculator
extends RefCounted
static func calculate(input: RewardInput) -> RewardGrant: ...

# core/domain/progression/reward_table.gd — rewards.json(Reward = {coins, xp, items} 원본 Dictionary)
class_name RewardTable
extends RefCounted
var first_clear: Dictionary
var per_new_star: Dictionary
var replay: Dictionary
var mission_complete: Dictionary
var world_complete: Dictionary
var first_clear_challenge: Dictionary
var per_new_star_challenge: Dictionary
var persistence_bonus_xp: int     # persistence_bonus.xp — 규칙 9
var stage_coin_value: int         # 규칙 8
static func from_dict(d: Dictionary) -> Result: ...

# core/domain/progression/xp_table.gd — xp_levels.json
class_name XpTable
extends RefCounted
var levels: Array[Dictionary]     # {level, xp_required, reward?, title_key?}
static func from_dict(d: Dictionary) -> Result: ...
func level_for(xp: int) -> int: ...              # 누적 XP → 레벨(최대 레벨 유지 — RW-T13)
func reward_for(level: int) -> Dictionary: ...   # 그 레벨에 처음 닿을 때 1회(규칙 10). 없으면 {}
func title_key_for(level: int) -> String: ...    # 칭호 키. 없으면 ""
```

**v0.9.13 — 평가 사슬 보조 이름**(Queen D-080 CR-A2 — P4-A 구현, 정본 시그니처 `calculate`·`evaluate`·`rate` 불변, 더하기만 — 같은 규칙을 StageManager·MissionService·WorldManager·RewardCalculator가 나눠 쓰게):

| 클래스(domain) | 보조 |
|---|---|
| `UnlockEvaluator`(정적) | `condition_state(c: UnlockCondition, view: ProgressView, registry: WorldRegistry) -> StringName`(met·unmet·assumed — U-DM-09 간주) · `evaluate_dict(spec_dict, context) -> UnlockStatus` · 대상별 잠금 `stage_status(stage_id, context)`·`mission_status(mission_id, context)`·`world_status(world_id, context)` → UnlockStatus · `make_context(view, registry) -> UnlockContext`. 간주의 "대상의 기록" = 스테이지 `progress.stages[id]` · 미션 `progress.missions[id]` · 월드 조건 `progress.worlds[id]` 또는 그 네임스페이스의 스테이지 기록, registry가 null이면 간주하지 않는다(P4-A N-A02) |
| `RewardCalculator`(정적) | `success_stat_deltas(view, result) -> Dictionary`(성공 통계 한 곳 — N-A07) · `achievement_met(cond, before, after, deltas) -> bool` · `world_completion_met(world, view) -> bool` · `merge_reward(base, override, with_items) -> Dictionary`(칸별 덮어쓰기 — DATA_MODEL §7.10 v0.7.10) · `clone_progress(view) -> SaveData`(반영 전·뒤 가상 진행 비교 — `RewardGrant.unlocked`) |
| `RewardGrant` | 정적 `empty() -> RewardGrant`(모두 0 — 계산 실패가 아닌 "보상 없음") · `to_dict()` |
| `StarRater` | 정본 `rate`만. **별 기준 읽기 모델은 두지 않는다**(Queen D-084 CR-R2 — 지금 코드 그대로 정본화): 보상 화면의 ★★ 기준 블록 수 = `rate`로 par부터 위로 잰 "★★를 받는 가장 큰 블록 수"(화면 정적 보조 `RewardScreen.star_criteria`·`two_star_blocks` — UI가 공식을 다시 쓰지 않는다, UI_UX_SPEC §6.12) |

저장 시점: 스테이지 성공 직후(즉시 — **ENDING 진입 때, 결과 연출보다 먼저**, v0.5 QD-12), 미션 수락, 꾸미기 구매·장착, 설정 변경(설정 파일), 스테이지에서 나갈 때(초안), 앱 종료 요청(`NOTIFICATION_WM_CLOSE_REQUEST`) — 그 밖의 변경(실행 횟수 등)은 30 s 디바운스.

### 6.6 프로그램 실행 중 게임 상태 변경 처리 (원문 §5.3 마지막 줄)

| 상황 | 처리 |
|---|---|
| 아이가 실행 중 블록을 끌어 놓으려 함 | `is_editing_locked()`가 true인 동안(RUNNING·STEPPING·WAITING_PRESENTATION·PAUSED·ENDING) 편집 잠금 + "멈추고 고쳐 볼까?" 안내와 [멈추기] 버튼(= `stop()`). 실행은 **복사본**으로 돌기 때문에 편집이 VM을 망가뜨릴 수 없다 |
| 일시정지 메뉴 열기 | `GameManager.set_overlay(PAUSED, true)` → Main이 트리 정지(GM-7) + 퍼즐 화면 `pause(&"menu")` — 표현 감시(EC-W1)·실행 시간 한도는 이 동안 세지 않는다 |
| 일시정지 메뉴에서 섬으로·월드맵·메인 메뉴·종료 | T14 순서 고정: 오버레이 닫기 → `close_stage()`(`stop()`·`close()`) → PAUSED 해제(Main 트리 해제) → `route_requested` → SceneManager(정지되지 않은 트리에서 전환) |
| 창 포커스 잃음 | 설정 `auto_pause_on_focus_loss`면 `pause(&"focus")`, 돌아오면 `resume(&"focus")` |
| 언어 바꾸기 | 실행에 영향 없음(domain은 키만 씀). 화면 문장은 `NOTIFICATION_TRANSLATION_CHANGED`로 갱신 |
| 설정(속도) 바꾸기 | `set_speed()` 즉시 반영(다음 표현부터) |
| 스테이지 나가기·월드 바꾸기·메인 메뉴 | `StageManager.close_stage()` → `close()`(실행 중이면 stop 보고서 1개, 세대++, CLOSED) → 초안 저장 → 씬 해제 |
| 앱 종료 요청(창 닫기 `NOTIFICATION_WM_CLOSE_REQUEST`) | `GameManager.request_quit()`(T16): `close()` → 초안·진행 `flush()`(동기) → 잠금 해제 → 종료. 결과 연출(ENDING) 중이면 결과는 이미 저장됐다(ST-1, QD-12) |
| 결과 연출(ENDING) 중 나가기·일시정지 | 결과·보상은 ENDING 진입 때 이미 확정·저장(ST-1). 나가면 연출만 건너뛴다(`close()`), 일시정지는 RESULT에서도 허용(T14) |
| 실행 중 저장 발생(디바운스) | 저장 데이터에는 실행 중 상태를 넣지 않는다(초안 = 프로그램만) |
| 실행 중 모듈 목록 변경 | v1 없음(모듈은 부팅 때만 등록) |
| 늦게 도착한 표현 완료·로딩 완료 | 세대 번호 불일치 → 버림(§6.4) |

---

## 7. 씬 트리 구조와 리소스 수명 (ADR-0024)

### 7.1 상주 씬 트리

```text
/root
├── App                      (Autoload, Node)  — AppServices 보관, 부팅 (유일한 Autoload, D-029)
└── Main                     (main.tscn — 메인 씬, 앱 수명 동안 교체되지 않음)
    ├── ContentRoot          (Node3D)          — 전체 화면 3D 자리: 메뉴 배경 / 월드맵 / 허브 중 하나. **퍼즐 중에는 비어 있다**(D-037)
    ├── UIRoot               (CanvasLayer, layer 10)  — UIManager: 화면 스택. 퍼즐 화면(CodingEditorScreen)은 자기 BoardViewport(SubViewport) 안에 퍼즐 3D를 품는다(§7.2)
    ├── OverlayRoot          (CanvasLayer, layer 50)  — 일시정지 메뉴 · 전환 페이드 · 토스트 · 대화 상자 (process_mode는 아래 표)
    ├── DebugRoot            (CanvasLayer, layer 100) — 디버그·벤치 빌드만: FPS·메모리·실행 세대 표시, PerfSampler(`presentation/app/debug/`, PERFORMANCE_PLAN)
    ├── SceneManager         (Node)
    ├── InputManager         (Node)
    └── AudioManager         (Node)  — MusicA/MusicB(교차 페이드), Sfx 풀 8개
```

**노드별 `process_mode`(v0.5 — Queen QD-11, AR3-003)** — 트리 일시정지(`get_tree().paused`)의 소유자는 GameManager이고 적용은 Main만 한다(§5.14.2 GM-7, 계층 검사 R-18). 일시정지 중에도 돌아야 하는 것은 ALWAYS, 멈춰야 하는 월드·퍼즐 콘텐츠는 **명시적으로** PAUSABLE(Main이 ALWAYS라 자식은 기본으로 ALWAYS를 물려받으므로 콘텐츠 자리에서 끊는다):

| 노드 | `process_mode` | 이유 |
|---|---|---|
| `App`(Autoload) | ALWAYS | 부팅·종료 요청(`NOTIFICATION_WM_CLOSE_REQUEST` → T16)은 일시정지 중에도 받아야 한다 |
| `Main`(셸 루트) | ALWAYS | `_process`에서 `assets.poll()`·`stage_manager.poll()`(v0.9.9 — 초안 디바운스, CR-G2)·`save.poll()`·`platform.refresh_instance_lock()`(§5.8) — 일시정지 중 멈추면 스레드 로딩 결과·디바운스·잠금 갱신이 멈춘다 |
| `SceneManager` | ALWAYS | 전환 중 `load_finished` 대기(§5.14.3). T14 순서상 전환은 정지되지 않은 트리에서 시작하지만, 어떤 경로로든 정지 중 요청이 와도 멈추지 않게 |
| `UIRoot`(UIManager) · `OverlayRoot` | ALWAYS | 일시정지 메뉴·대화 상자·토스트·전환 페이드·설정(T15 — 일시정지 위 설정). 화면 입력은 InputManager 문맥 스택이 맨 위 모달만 받게 한다 |
| `InputManager` | ALWAYS | 일시정지 메뉴 조작·`pause` 액션(ADR-0026 결정 3) |
| `AudioManager` | ALWAYS | UI 소리·메뉴 음악. 월드 효과음은 소리를 내는 쪽이 멈추므로 새로 나오지 않는다 |
| `DebugRoot` | ALWAYS | FPS·메모리 표시 |
| `ContentRoot`(메뉴 배경·월드맵·허브) | **PAUSABLE**(명시) | 허브 PlayerController·NPC·카메라·HookHost 예약 콜백·컷신 시간 제한이 일시정지 동안 멈춘다(T14 HUB) |
| `PuzzleStage`(BoardViewport 안 — UIRoot 아래지만) | **PAUSABLE**(명시) | 보드 트윈·`EC.tick()` 구동이 멈춘다. UIRoot의 ALWAYS를 여기서 끊는다 |
| 화면 밖·비활성 오브젝트 | DISABLED | SC-5(§7.4) |

- 화면 전환은 `get_tree().change_scene_to_*`를 **쓰지 않는다**. SceneManager가 `ContentRoot`의 자식(또는 퍼즐이면 CodingEditorScreen의 3D 호스트 자식)만 교체하고 UIManager가 `UIRoot` 화면을 교체한다 → 상주 노드(오디오·입력·오버레이)가 끊기지 않는다.
- UI 배율: UIManager가 루트 `Window.content_scale_factor`를 정한다(§3.1, D-036). 레이아웃은 논리 1280×720 이상에서 반응형(Regular/Compact — UI_UX_SPEC §4.2).

### 7.2 콘텐츠 씬

```text
WorldHub (모듈 entry_scene 인스턴스 — 스크립트 없음)          ← Core가 루트에 WorldHubController 를 붙인 래퍼 씬
presentation/explore/world_hub.tscn
├── HubContent        (모듈 entry_scene 인스턴스: 지형·장식·Marker3D들)
├── Player            (player.tscn: PlayerController(CharacterBody3D) + RigSocket → CharacterRig)
├── Npcs              (NpcView × n, 각 마커 위치)
├── CameraRig         (CameraController, 탐험 추적)
├── HookHost          (presentation/hook_host — 선언된 허브 연출·컷신·대화 훅만 호출, §5.12)
└── Environment       (WorldEnvironment·DirectionalLight3D — 월드 theme 팔레트로 설정, 그림자 최소)

(v0.9.4 — P2 구현, P2-B N-B08·P2-D N-D01·FX2-1 N-FX1-10) WorldHubController(world_hub.tscn 루트, PAUSABLE)가 읽는 HubContent 마커 이름 규약:
  PlayerSpawn(DATA_MODEL hub.player_spawn) · RecoveryPoints/*(낙하 복귀 지점) · FallLimit(섬 밖 높이) · NpcAnchors/*(NPC 자리 — 마커 메타
  rig = core.rig.* 키 · appearance = DATA_MODEL §8.3. P4 world.json npcs[].hub_anchor·rig가 오면 그쪽을 따른다). setup args(모두 선택):
  input·audio·perf_sampler(§5.14.3 content_args) · rig_factory · player_rig · player_rig_key(기본 core.rig.boko) · npc_rigs · content_scene · world_id·anchor·hook_host·world(P4 — v0.9.11 Queen D-074 단계 0 목록 4).
  **P4 모듈 허브(v0.9.11 — Q-P4-3)**: NPC 자리 = world.json `npcs[].hub_anchor`가 우선(NpcAnchors/* 마커 메타는 시험 허브 대체로만) · 복귀·낙하 마커 이름은
  `RecoveryPoints`·`FallLimit`로 고정(없으면 생성 지점·생성 지점 − 4 m) · 절차 아트 = HubSpec `props`(DATA_MODEL §8.2.2)를 Core 배치기가 마커에 붙인다(모듈 씬은 스크립트·`groups=` 금지, R-8).
  리그 = args → RigFactory.from_assets(services.assets) 순(§9.2). 허브 진입·주 방향광 그림자 상태 변경 때 숨은 메시(초점 표시·리그 효과·
  구름 퐁·자리 표시 몸)를 카메라 앞 1 m에 0.001배로 2프레임 그려 셰이더를 미리 컴파일한다(Compatibility는 재질 변형을 처음 그릴 때
  컴파일 — 게시판 초점 표시가 처음 보인 프레임 75~146 ms 실측, 미리 데운 뒤 50 ms 넘는 프레임 0). 품질 = settings display.quality →
  QualityPresets.apply(PERFORMANCE_PLAN §6, settings_changed(&"display")에 다시). 시험 허브(presentation/explore/test_hub/ — Core 시험 콘텐츠라
  스크립트가 있다, modules/ 밖이라 D-030 대상 아님)도 같은 마커 규약. NpcView 충돌 원기둥 반지름 = 리그의 보이는 메시(쉬는 자세 — 숨긴 효과·
  발밑 그림자 제외)에서 몸 높이 안 가장 먼 수평 거리(구체 리그 클래스를 모른다 — §9, 수정 라운드 A-04).

CodingEditorScreen (UIRoot 화면, Control) presentation/editor/coding_editor_screen.tscn — D-037, ADR-0020
├── TopBar
├── BoardFrame        (Panel, presentation/editor/board_frame.gd — 화면의 보드 사각형(UI_UX_SPEC §4.3·§4.4 표의 "BoardView" 칸), 3D는 이 사각형 밖에 그려질 수 없다)
│   ├── BoardTexture  (TextureRect: ViewportTexture → BoardViewport, 확대 표시)
│   ├── BoardViewport (SubViewport: own_world_3d=true — get_3d_host()가 돌려주는 자리)
│   │   └── PuzzleStage (Core 공용) presentation/puzzle/puzzle_stage.tscn
│   │       ├── Backdrop          (선택: 모듈 backdrop_scene, 스크립트 없음)
│   │       ├── BoardPresenter    (Node3D)
│   │       │   ├── BoardView     (presentation/puzzle/board_view.gd — 타일 종류별 MultiMeshInstance3D, 절차적 로우폴리, D-014)
│   │       │   ├── Entities      (EntityView × n — 상태가 바뀌는 메커닉은 개별 노드, 구름 발판 포함)
│   │       │   └── ActorView     (Node3D → CharacterRig)
│   │       ├── CameraRig         (CameraController, 보드 프리셋 — presets.json board_camera)
│   │       └── Environment       (WorldEnvironment·DirectionalLight3D — own_world_3d라 메뉴·허브와 섞이지 않음)
│   └── BoardOverlay  (Control — 실패 패널·경고 말풍선·힌트 카드·성공 배너·카메라 버튼·발자국 번호·박자 칩)
├── ProgramArea · Palette
└── ControlBar        (Run · Step · Stop · Reset · Hint · 속도 · Restart)
```

**퍼즐 화면 배치(원문 §9.2 "3D와 코딩 영역이 가려지지 않게", REQ-UI-021) — D-037·ADR-0020으로 확정(U-AR-02 해소)**:
- **표현 경계 시그니처**(v0.9.6 — Queen D-057 CR-7~CR-11, 구현 P3-C·P3-F·P3-V):

```gdscript
# presentation/puzzle/puzzle_stage.gd — 씬 루트(§7.4 S5). args = {session}(+ 선택 rig: CharacterRig)
class_name PuzzleStage
extends Node3D
func setup(services: AppServices, args: Dictionary) -> void: ...
func get_adapter() -> BoardPresenterAdapter: ...
func get_camera_rig() -> CameraController: ...
## v0.9.9 보조(Queen D-061 CR-G2 — P3-G N-G03·P3-C, 더하기만)
func get_controller() -> ExecutionController: ...   # setup이 session.bind_presenter(adapter)로 만든 컨트롤러 — 화면이 연결에 쓴다(§7.4 S5)
func teardown() -> void: ...                        # §7.4 S2 ① — 진행 중 트윈 정리(완료 신호 없음)·구독 해제. 세션·컨트롤러 닫기는 GameManager(GM-4)
func get_presenter() -> BoardPresenter: ...
func apply_quality(quality: StringName) -> Dictionary: ...   # PERFORMANCE_PLAN §6 퍼즐 몫(그림자 거리·glow 끔 — U-AR-14 해소 값)
func get_quality() -> StringName: ...
func get_world_environment() -> WorldEnvironment: ...
func get_sun() -> DirectionalLight3D: ...

# presentation/puzzle/board_presenter.gd — 보드 3D(BoardView·Entities·ActorView를 품는다)
class_name BoardPresenter
extends Node3D
## v0.9.9 기록(Queen D-061 CR-G2 · D-063 CR-H1 — P3-C·P3-G·P3-H 구현 이름, 더하기만). 완료 = presentation_finished 1회(포트 계약은 어댑터 §5.3)
signal presentation_finished(generation: int, command_seq: int)
signal command_started(events: Array[SimulationEvent], generation: int, command_seq: int)   # 명령 하나의 표현 시작 — 받은 이벤트열 그대로(관찰용)
var sync_calls: int = 0      # 즉시 배치(sync_to)를 받은 횟수 — 시험·진단(ES-T11 "순간 이동 0")
func build(stage: Dictionary, snapshot: BoardSnapshot, rig: CharacterRig, library: ProceduralAssetLibrary,
		rig_factory: RigFactory = null) -> void: ...
static func start_snapshot(stage: Dictionary) -> BoardSnapshot: ...
func play_command(events: Array[SimulationEvent], generation: int, command_seq: int) -> void: ...
func play_outcome(success: bool, failure: FailureInfo, generation: int) -> void: ...
func cancel_upto(generation: int) -> void: ...
func sync_to(snapshot: BoardSnapshot) -> void: ...
func set_speed(multiplier: float) -> void: ...
func play_intro_sparkle(total_sec: float) -> int: ...       # 시작 소개 반짝임(결과·완료 신호와 무관)
func advance(seconds: float) -> void: ...                   # 시험 보조 — 진행 중 Tween을 앞당김(custom_step)
## LIM-T6 표현 계약 이행(CODING_ENGINE §7.3 — Q-C2b): 이벤트 열 → {steps, total, budget, scale}. 합이 ①~③을 넘으면 전체 비례 축소
static func plan(events: Array[SimulationEvent]) -> Dictionary: ...
## v0.9.23 기록(Core 0.3.5 — P8-H, 더하기만): goal_cells(목표 번호) · is_vanish_soon(구름 id, 박자) · get_tick — 오버레이가 묻는 읽기 전용 조회

# presentation/puzzle/board_presenter_adapter.gd — CommandPresenterPort 실구현(§5.3)
class_name BoardPresenterAdapter
extends CommandPresenterPort
func _init(presenter: BoardPresenter) -> void: ...

# presentation/editor/coding_editor_screen.gd — UIManager 화면 coding_editor. args = {session}(+ v0.9.9 perf_sampler — §5.14.3 PUZZLE 행)
class_name CodingEditorScreen
extends Control
func setup(services: AppServices, args: Dictionary) -> void: ...
func get_3d_host() -> SubViewport: ...
## v0.9.9 기록(Queen D-061 V-REQ8 · D-063 CR-H1 — P3-V·P3-H 구현 이름, 더하기만)
## 실행 엔진 연결: PuzzleStage가 컨트롤러를 만든 뒤(§7.4 S5) 화면이 호스트의 child_entered_tree로 받아 1회(나가면 연결 해제)
func bind_controller(controller: ExecutionController, debugger: ExecutionDebugger) -> void: ...
func get_controller() -> ExecutionController: ...
## 실행 표시 반영 — 프레임마다 1번(_process). 디버거 질의(get_step_info·get_block_run_counts·get_path_cells·get_goal_status)만 읽는다 —
## step_info_changed를 구독하지 않는다(CODING_ENGINE §9.4 CR-H3). 여기서 BlockEditor.show_variable_values(C6-6)·목표 칩(C6-1)·박자(cloud_params)를 갱신.
## 세션의 월드 포트를 받지 않는다(§2.4 R-14 ② — C6-7). 결정적 프레임 시험은 직접 부른다
func refresh_run_view() -> void: ...
func show_step_info(info: StepInfo) -> void: ...    # 상태 칩 한 단계 줄 + 오버레이 보코·박자 칩
static func compute_layout(view: Vector2) -> Dictionary: ...   # UI_UX_SPEC §4.2 표(Regular/Compact) — 시험이 같은 식으로 잰다
func get_layout() -> Dictionary: ...
func get_layout_mode() -> String: ...
func apply_layout() -> void: ...
func layout_problems() -> PackedStringArray: ...   # 넘침·겹침 문제 목록(빈 목록 = 통과 — UX-A03·A08)
func bind_ui(ui: UIManager) -> void: ...
func teardown() -> void: ...
func handle_back() -> bool: ...

# presentation/editor/board_frame.gd — 화면의 보드 사각형
class_name BoardFrame
extends Panel
func get_board_viewport() -> SubViewport: ...
func get_overlay() -> BoardOverlay: ...
## SV-2 세 경우(PERFORMANCE_PLAN §5.10): &"running"(매 프레임) | &"editing"(low·medium 30 Hz / high 매 프레임) | &"suspended"(모달 아래·트리 일시정지 — 멈춤)
func set_render_state(state: StringName) -> void: ...
func get_render_size() -> Vector2i: ...         # 지금 SubViewport 물리 크기(SV-1 상한 적용 뒤 — TEST_PLAN PB-T10)
## v0.9.9 기록(Queen D-058 Q-C2c — P3-C N-C03·N-C04·N-C05, 더하기만): SV-1 = 1 MP는 10⁶ px(10진), 상한을 넘으면 같은 비율로 줄인 뒤 **내림**
##   (아니면 반올림), 한 변 ≥ 64 / SV-2 "30 Hz" = 60 FPS의 두 프레임에 한 번 UPDATE_ONCE, 사이 프레임 UPDATE_DISABLED(ONCE가 스스로 꺼지는 데 기대지 않음)
func bind_services(services: AppServices) -> void: ...   # display.quality·accessibility.reduce_motion 따라가기
func set_quality(quality: StringName) -> void: ...
func get_quality() -> StringName: ...
func set_reduce_motion(enabled: bool) -> void: ...       # PERFORMANCE_PLAN §5.10 SV-2 ②
func request_redraw() -> void: ...                       # 다음 프레임 한 번 그리기(편집 중 상태 변화 — SV-2)
func get_update_mode() -> SubViewport.UpdateMode: ...
func step_frame() -> void: ...                           # _process 본체 — 시험이 프레임 없이
func update_render_size() -> void: ...
static func capped_size(px: Vector2, cap_px: float) -> Vector2i: ...

# presentation/editor/block_editor.gd — 의도 신호(UI_UX_SPEC §5.13). 실행 엔진을 직접 부르지 않는다
class_name BlockEditor
extends Control
signal program_changed()
signal run_requested()
signal step_requested()
signal stop_requested()
signal reset_requested()
signal restart_requested()
signal instant_requested(program: ProgramModel)
signal record_toggled(enabled: bool)
func bind(program: ProgramModel, registry: BlockRegistry, palette: PaletteSpec, limits: ExecutionLimits) -> void: ...
func set_locked(locked: bool) -> void: ...
func highlight(node_id: String) -> void: ...
func show_run_counts(counts: Dictionary) -> void: ...
## v0.9.8(Queen D-061 — P3-F CR-F1·Q-F2): 조립·접근성·검증 표시·실행 중 블록 안 표시
func bind_services(services: AppServices) -> void: ...        # 문장 카탈로그·테마·설정
func set_reduce_motion(on: bool) -> void: ...                   # UI_UX_SPEC §7.7
func show_issues(issues: Array[ValidationIssue]) -> void: ...   # 실행 전 검증 표시(UI_UX_SPEC §6.7)
func show_step_info(info: StepInfo) -> void: ...                # 한 단계 실행 중 꼬리표(한 단계 전용 — 아래 BE-2)
func show_variable_values(values: Dictionary) -> void: ...      # v0.9.9 Queen D-065 C6-6 — 변수 띠의 실행 중 현재 값(variable_id → int, 아래 BE-1)
## v0.9.9 기록(Queen D-061 CR-F1·V-REQ8 · D-063 CR-H1 — P3-F N-F-01·P3-H, 더하기만): 조회 보조(시험·코치 마크 대상 찾기 — UI_UX_SPEC §5.12)
func step_badge_key() -> String: ...            # 지금 꼬리표 문장 키(없으면 "")
func step_badge() -> Control: ...
static func step_badge_content(info: StepInfo) -> Array: ...
func get_program() -> ProgramModel: ...
func is_compact() -> bool: ...
func is_locked() -> bool: ...
func is_recording() -> bool: ...
func is_dragging() -> bool: ...
func selected_node_id() -> String: ...
func last_notice_key() -> String: ...
func palette_tile(block_id: StringName, function_id: String = "") -> Control: ...
func block_head(node_id: String) -> Control: ...
func block_view(node_id: String) -> BlockView: ...
func selection_tool(action: StringName) -> Control: ...
func try_button() -> Control: ...
func trash_area() -> Control: ...
func block_count() -> int: ...
## 즉시 실행 프로그램(CODING_ENGINE IX-1 — 프로그램 안 블록은 같은 node_id, 팔레트 블록은 임시 ID)
func instant_program_for_node(node_id: String) -> ProgramModel: ...
func instant_program_for_item(item: PaletteItem) -> ProgramModel: ...
## v0.9.23 기록(Core 0.3.5 — P8-E 구현 이름, 더하기만): 실행을 따라가는 표시(UI_UX_SPEC §6.2~§6.4)
signal condition_reason_requested(statement_id: String)
func show_next_step(node_id: String) -> void: ...
func show_callers(ids: PackedStringArray) -> void: ...
func show_condition_reason(c: ConditionExplanation) -> void: ...
func condition_reason_id() -> String: ...
static func condition_content(c: ConditionExplanation) -> Array: ...
func run_aids_of(node_id: String) -> Dictionary: ...       # 진단

# presentation/hud/board_overlay.gd — BoardFrame을 덮는 Control
class_name BoardOverlay
extends Control
func show_failure(explanation: FailureExplanation) -> void: ...
func show_warning(explanation: FailureExplanation) -> void: ...
func show_step_info(info: StepInfo) -> void: ...
func show_banner(message_key: String) -> void: ...
func clear() -> void: ...
## v0.9.9 기록(Queen D-061 V-REQ8 — P3-V·P3-H 구현 이름, 더하기만)
signal hint_requested()
signal try_step_requested()
signal hint_more_requested()
signal hint_closed()
signal camera_top_toggled(on: bool)
signal camera_rotate_requested(quarter_turns: int)
func set_layout_mode(mode: String) -> void: ...
func get_layout_mode() -> String: ...
func set_reduce_motion(on: bool) -> void: ...
func set_speed(multiplier: float) -> void: ...
func set_projector(projector: Callable) -> void: ...        # 칸 → 오버레이 좌표(카메라 unproject를 사각형 비율로 — 아래 셋째 줄)
func show_path(cells: Array[Vector2i]) -> void: ...         # 발자국(ExecutionDebugger.get_path_cells — UI_UX_SPEC §6.3)
func set_actor_cell(cell: Vector2i) -> void: ...
func show_hint(level: int, max_level: int, text_key: String, highlight_cells: Array[Vector2i] = []) -> void: ...
func hide_hint() -> void: ...
func set_hint_preview_key(key: String) -> void: ...
## v0.9.23 기록(Core 0.3.5 — P8-H, 더하기만): 목표 칩 → 칸 반짝 · 구름 리듬 말풍선
func bind_board(stage: PuzzleStage) -> void: ...
func show_goals(indices: PackedInt32Array) -> void: ...
func show_pattern(entity_id: String) -> void: ...
func hide_pattern() -> void: ...
func reset_failure_streak() -> void: ...                    # 스테이지가 열릴 때 같은 실패 횟수를 0부터
func get_failure_repeat() -> int: ...                       # 같은 실패 연속 횟수(힌트 반짝임 — 둘러보기(exploration) 실패는 세지 않는다, IX-R2·R-α A5)
func set_rhythm(enabled: bool, tick: int = 0) -> void: ...   # 박자 칩(구름 발판 스테이지만 — 표현 기준 tick, CODING_ENGINE §9.6 DBG-G4)
func set_camera_rotate_allowed(allowed: bool) -> void: ...
func fold_failure() -> void: ...
func unfold_failure() -> void: ...
func get_failure_edge() -> StringName: ...
func layout_problems() -> PackedStringArray: ...

# presentation/puzzle/entity_view.gd — 보드 오브젝트 하나(상태가 바뀌는 메커닉 — MM-3). v0.9.9 기록(Queen D-061 CR-G2 — P3-G N-G07)
class_name EntityView
extends Node3D
const KNOWN_TYPES: Array[StringName] = [&"gem", &"coin", &"key", &"package", &"switch", &"door", &"bridge", &"npc", &"obstacle",
		&"conveyor", &"device", &"fuel_cell", &"timed_platform"]   # 모습을 만드는 오브젝트 13종(DATA_MODEL §6.4)
const SCRIPT_PATH: String = "res://presentation/puzzle/entity_view.gd"   # asset_keys `core.visual.*` 중 리그로 그리는 npc의 source(DATA_MODEL §1.6)
static func primary_generator(type: StringName, params: Dictionary = {}) -> StringName: ...   # 그 종류의 대표 메시 생성기(asset_keys `procedural:` source)

# presentation/puzzle/board_view.gd — 3D 타일(아래 "이름" 줄). v0.9.9 기록(CR-G2)
class_name BoardView
extends Node3D
const CELL_SIZE: float = 1.0
const HEIGHT_STEP: float = 0.5
const SCRIPT_PATH: String = "res://presentation/puzzle/board_view.gd"     # `core.visual.void`의 source(그리지 않음)
static func cell_to_local(cell: Vector2i, h: int) -> Vector3: ...

# --- v0.9.15 — P5 단계 0 계약(더하기만 — 화면 안 보조 이름, 구현 P5-E1·E2·P. 그 작업자가 이름을 바꾸면 이 블록을 함께 고친다) ---
# presentation/editor/palette_view.gd — 팔레트(힌트 2단계 빛남 — UI_UX_SPEC §6.10)
class_name PaletteView
extends Control
func set_hint_glow(block_ids: PackedStringArray) -> void: ...     # 빈 목록 = 끔. 첫 빛나는 타일이 스크롤 밖이면 보이게

# presentation/editor/block_editor.gd — 힌트 3단계 유령 블록(UI_UX_SPEC §6.10 — 누름 = 팔레트 탭 추가와 같은 Insert 1회)
class_name BlockEditor
signal ghost_placed(index: int)                                   # 차례인 유령 하나가 실제 블록으로 들어감(↶ 한 번에 되돌림)
func show_ghosts(ghosts: Array[Dictionary]) -> void: ...          # [{block_id, params, depth}] — 기준 해답 main 앞 n개(전위 순서), 빈 목록 = 띠 없음
func clear_ghosts() -> void: ...
func ghost_strip() -> Control: ...                                # 조회(시험·코치 마크)

# presentation/hud/board_overlay.gd — 함께 풀기(UI_UX_SPEC §6.10 — 스테이지 solve_together가 켠다)
class_name BoardOverlay
signal together_accepted()
signal together_declined()
func show_together_offer(npc_name_key: String, body_color: Color) -> void: ...
func set_hint_presenter(npc_name_key: String, body_color: Color) -> void: ...   # 힌트 카드 머리 = 그 NPC. 빈 키 = 기본 안내 얼굴
# v0.9.24 성공 말풍선(P8-J — UI_UX_SPEC 6.11절 3항, 더하기만)
signal result_skip_requested()                                    # 성공 말풍선 · 배너가 떠 있을 때 보드를 누름 → 화면이 바로 보상으로
func show_success(line_key: String, npc_name_key: String = "", npc_color: Color = Color.WHITE) -> void: ...   # 조회 success_key · success_speaker_key · is_success_shown
# v0.9.24 단계 6(P8-M — UI_UX_SPEC 6.9절, 더하기만)
func show_warning_cells(cells: Array[Vector2i]) -> void: ...      # 경고가 가리키는 칸의 노란 테두리(show_warning이 스스로 부른다)
# 화면 쪽: CodingEditorScreen.show_success_line · success_speaker · skip_to_reward · 정적 mentions_name / TopBar 정적 world_name_key · stage_number_text

# presentation/puzzle/board_presenter.gd — 안개(UI_UX_SPEC §6.16 — 표현 전용, DATA_MODEL §7.12 fog_radius · fog_reveal)
class_name BoardPresenter
signal fog_changed(hidden_cells: Array[Vector2i])                 # (v0.9.16 기록 — P5-P) 안개 칸 목록이 바뀜 → 화면이 보드 위 칸 표시에 잇는다
func set_fog_radius(radius: int) -> void: ...                     # 0 = 끔. 보코 표현 기준 칸에서 맨해튼 거리 > radius = 타일 흐림·엔티티 숨김
func set_fog_reveal(entity_ids: Array[StringName]) -> void: ...   # (v0.9.16 — P5-I0, D-098) 안개 칸이어도 그리는 엔티티(build가 presentation.fog_reveal로 넣음)

# presentation/menus/ending/ending_screen.gd — 끝 화면 `ending`(UI_UX_SPEC §2.1 #21 · §2.4) — 모달, args {world_id}
class_name EndingScreen
extends Control
signal closed()
func setup(services: AppServices, args: Dictionary) -> void: ...
```

**P5 보조 이름 기록**(v0.9.16 — P5-I0, Queen D-098 · 단계 1 메모 `PHASE5_NOTES_{E1,E2,P}.md` · 정본 이름은 위 블록 그대로, 아래는 시험·코치 마크·화면 연결용 공개 보조 — 계약 밖이지만 이름을 고정해 둔다):
- **안개**(P5-P · I0): `BoardPresenter` 조회 `get_fog_radius`·`get_fog_center`·`is_cell_fogged`·`get_fog_hidden_cells`·`is_fog_fading`·`advance_fog`(시험 보조)·`get_fog_reveal`·`is_fog_revealed` · 새 클래스 `BoardFog`(정적 `hidden_cells`·`is_fogged`·`radius_of`·`reveal_of`·`make_material` — 안개 보드에만 Core 셰이더 하나, PERFORMANCE_PLAN MM-6·TX-1 예외 D-098) · `BoardView` `enable_fog`·`disable_fog`·`set_cell_fog`·`set_goal_flag_hidden`(+ 조회) · `EntityView` `set_fog_hidden`·변수 `fog_hidden` · `OverlayMarks` `set_fog_cells`·`get_fog_cells`·`set_fog_reveal`·`is_entity_fogged`·`get_hint_cells`. 배선 = 퍼즐 화면(`CodingEditorScreen`)이 PuzzleStage가 호스트에 들어올 때 `fog_changed`를 보드 위 칸 표시에 잇고 처음 값을 넣는다(CR-P1).
- **연결 표시**(P5-I0 — UI_UX_SPEC §6.17): `OverlayMarks` `set_links`·`link_marks` · 화면 정적 `link_marks_of`(스테이지 정의의 `params.links` → {from_id, from_cell, to_id, to_cell}).
- **장치 켜짐 모양**(P5-I0 — CR-C4-7): `EntityView` 정적 `lamp_shape`·조회 `lamp_drawn`(등 자리·크기·빛 고리 — 색만으로 구분하지 않음).
- **목표 칩 문장**(P5-I0 — Q-P5-9): `TopBar` 정적 `summary_key_of`(목표 `label_key` → 없으면 `core.goal.<type>.summary` — 미션 패널과 같은 규칙).
- **힌트 2·3단계 · 함께 풀기**(P5-E2 메모 7절): `PaletteView` `hint_glow_ids`·`glowing_tiles`·`reduce_motion` · `BlockEditor` `ghosts`·`ghost_turn`·`ghost_node_id` · 새 클래스 `GhostStrip`(`build`·`set_done`·`turn`·`slot`·`slot_count`·`slot_state`·`press` · 정적 `prefix_of`·`ghost_head`·`literal_params`, 신호 `ghost_pressed`) · `BoardOverlay` `set_together_active`·`show_together_last`·`show_together_chip`·`decline_together`·`is_together_offer_shown`·`is_together_chip_on`·`reset_together`·변수 `together_chip` · `FailurePanel` 신호 `together_accepted`·`together_declined` + `show_together`·`set_together_active`·`get_together_state`·단추 `accept_button`·`decline_button` · `HintCard` `set_presenter`·`presenter_key`·안쪽 클래스 `NpcBadge`·정적 `body_color_of` · `CodingEditorScreen` `hint_ghosts`·`together_failures`·`together_state` · `BlockView.Part` 변수 `glow`. 3단계 유령 = 첫 **성공** 기준 해답(DATA_MODEL §7.8 — Queen D-098).
- **월드 완료 흐름 · 끝 화면**(P5-E1 N-E1-13): 허브(`WorldHubController`) 흐름 단계 조회·컷신 덮개 조회·끝 화면 조회·허브 변화 한 칸 보임 계산(정적) · `EndingScreen` 보인 값·지도 단추·연출 중·열린 시간·입력 받음·그림 멈춤·연출 끝내기·숫자 계산(정적) · 월드맵 이야기 갈래·고르기 칸 열기·닫기·조회 · 보상 화면 이야기 대기 조회.

**편집기 실행 표시 규칙**(v0.9.9 — Queen D-065 C6-6, R-β B2·정본 어긋남 ②):

| ID | 규칙 |
|---|---|
| BE-1 | **`BlockEditor.show_variable_values(values: Dictionary) -> void`**(variable_id → int — REQ-BLOCK-020 Must P3 "실행 중 현재 값", UI_UX_SPEC §5.6 변수 띠): 화면이 실행·한 단계 표시를 반영할 때마다(`CodingEditorScreen.refresh_run_view()` — 프레임마다 1번) 디버거 `StepInfo.variables`를 그대로 넘긴다 — **모드와 상관없이**(자동 실행·한 단계 모두). 실행이 끝난 뒤(SUCCEEDED·FAILED·STOPPED·EXPLORED)에도 마지막 값을 **남기고**, **IDLE(prepare·처음 자리로)에서 빈 사전으로 비운다**(디버거도 IDLE에서 비어 있다 — CODING_ENGINE §6.3 IDLE 불변식). 편집기는 값을 계산하지 않는다. 바뀐 값의 반짝임·움직임 줄이기는 UI_UX_SPEC §5.6·§7.7 |
| BE-2 | `show_step_info(info)`(블록 꼬리표)는 **한 단계 전용 그대로**(v0.9.8 — D-061): 한 단계 모드(PAUSED·STEPPING·한 단계의 표현 대기)일 때만 화면이 넘긴다. 변수 값은 꼬리표가 아니라 BE-1이 보인다(v0.9.8의 "변수 값 = 한 단계일 때만"을 BE-1이 넓힌다) |
| BE-3 | 「모두 지우기」(REQ-UI-811 — Queen D-065 C6-2)는 편집기가 `EditOp.composite(ops)` **하나**를 `ProgramModel.apply`한다(새 연산 종류 없음 — 묶음 규칙 CODING_ENGINE §3.2 ED-R4, 되돌리기 1칸). 실행 엔진 변경 없음 |

**일시정지 메뉴의 떠나는 항목**(v0.9.9 기록 — Queen D-061 Q-G3·D-063 CR-H1): `presentation/menus/pause/pause_menu.gd`(UIManager 화면 `pause` — `class_name` 없음)의 정적 `leave_items(services) -> Array[Dictionary]`가 **목적지 화면이 있는 항목만** 만든다 — 판정 = `SceneManager.has_destination(kind)`(`SCREEN_ROUTES`, §5.14.3). P3에는 HUB·WORLD_MAP 화면이 없어 섬으로·월드맵이 보이지 않는다(없는 목적지로 `leave_stage`를 부르면 T18 연쇄로 BOOT_ERROR — P3-G). P4가 `SCREEN_ROUTES`에 더하면 그대로 나타난다. 키 = 섬으로 `core.ui.pause.to_hub`, 월드맵 `core.ui.menu.world_map`(WF-10).

- **이름(v0.9.5 — Queen D-056 C-8·C-10)**: 3D 타일 노드 = `presentation/puzzle/board_view.gd` **BoardView**(MultiMesh, TEST_PLAN PB-T05), 화면의 보드 사각형 = `presentation/editor/board_frame.gd` **BoardFrame**(SubViewport 물리 크기 계산·PERFORMANCE_PLAN §5.10 SV-1 상한·SV-2 갱신 빈도·100 ms 디바운스 — UI_UX_SPEC §4.3의 "BoardView" 칸이 이것). 보드 → 3D 규약 = BoardView 상수 `CELL_SIZE = 1.0`(칸 한 변, m)·`HEIGHT_STEP = 0.5`(높이 한 단, m) — 높이 `h` 칸 위의 y = `h × HEIGHT_STEP`(TEST_PLAN IT-CE-05가 가리키는 규약).
- 퍼즐 3D는 **CodingEditorScreen의 BoardFrame 사각형 안 SubViewport**(`own_world_3d=true`)에 그린다. 퍼즐 중 `Main/ContentRoot`는 비어 있고, SceneManager는 PuzzleStage를 `screen.get_3d_host()`(= BoardViewport) 안에 인스턴스한다(§6.2). 비가림은 구조로 보장된다(검사 = Control 사각형 교집합 ∅, UI_UX_SPEC UX-A08).
- **`SubViewportContainer(stretch=true)`를 쓰지 않는다** — 논리 크기로 렌더해 큰 화면·UI 배율에서 흐려진다(BRIEF §8 B4 실측). 대신 `TextureRect` + `BoardViewport.size = 사각형 논리 크기 × 캔버스 최종 배율 × render_scale`을 직접 계산해 물리 해상도로 그린다(창 크기·UI 배율·품질 변경 때 100 ms 디바운스로 갱신). `render_scale`(품질 설정, PERFORMANCE_PLAN §6)로 3D만 낮은 해상도로 그리고 UI 글자는 선명하게 둔다.
- 3D 위 UI(실패 패널·경고·힌트·카메라 버튼)는 `BoardOverlay`에만 둔다. 3D 좌표 → 화면 위치 = `camera.unproject_position()`(SubViewport 픽셀)을 사각형 좌표로 비율 변환.
- 메뉴 배경·월드맵·허브(탐험 모드)는 옆 패널이 없으므로 **루트 뷰포트 전체 화면**(`ContentRoot`) 그대로.
- BoardPresenter·CameraController·CharacterRig 코드는 배치 방식과 무관하다(ADR-0004). 되돌릴 조건: Phase 3 측정에서 SubViewport 방식이 저사양 기준(또는 합의 환경)에서 전체 화면 방식보다 프레임 시간이 10% 이상 나쁘면 ADR-0020을 다시 연다(PERFORMANCE_PLAN PT-AB·BENCH-09) — 바뀌는 것은 BoardFrame 안뿐이다.

### 7.3 리소스 수명과 캐시 (원문 §10 리소스 캐싱·월드 전환 시 정리)

| 범위(scope) | 담는 것 | 로드 시점 | 해제 시점 |
|---|---|---|---|
| `core` | UI 테마·폰트·블록 아이콘·CharacterRig 씬·절차적 메시 캐시·공용 효과음 | 부팅 후 메인 메뉴 표시 전(작게) | 앱 종료 |
| `world:<id>` | 허브 씬 PackedScene·모듈 텍스처·음악·NPC 외형 | 월드 진입 | **다른 월드 진입 시** `release_scope` |
| (허브 인스턴스) | 캐시하지 않는다 — 퍼즐 진입 때 해제하고, 돌아올 때 world 범위에 남은 PackedScene으로 다시 인스턴스화(REQ-ARCH-013 "이전 씬 노드 잔존 0"). 재진입이 느리다는 측정이 나오면 PERFORMANCE_PLAN이 예외(명시적 캐시 + 잔존 검사 제외 목록)를 제안 | 월드 진입·퍼즐에서 복귀 | 퍼즐 진입·다른 월드·메인 메뉴 |
| `stage` | 스테이지 배경 씬·보드 생성 메시 | 스테이지 진입 | 스테이지 나감 |

- ResourceManager는 범위별 `Dictionary[path → Resource]`만 쥔다. 해제 = 참조를 놓는 것(Godot 참조 카운트가 실제 해제). 노드는 `queue_free()`.
- 계측(디버그·벤치 빌드): 범위별 쥔 경로 `list_scope(scope)`와 경로별 로드 횟수 `get_load_counts()`(§5.9) — "Core 리소스 재로드 0"·"월드 전환 뒤 이전 월드 참조 0"을 테스트로 판정(TEST_PLAN LK-T08·T09, PERFORMANCE_PLAN PT-01).
- 같은 타일 종류는 `MultiMesh` 하나로 그린다(드로 콜 절감, 원문 §10 "불필요한 노드 생성 최소화"). 상태가 없는 반복 엔티티도 종류별 MultiMesh를 쓸 수 있고, 상태가 바뀌는 엔티티(문·스위치·다리·NPC·컨베이어·장치·구름 발판)는 개별 `EntityView`(PERFORMANCE_PLAN MM-3). 화면 밖·비활성 오브젝트는 `visible=false` + `process_mode=DISABLED`.
- 측정 항목(메모리·전환 시간·SubViewport 비용)은 PERFORMANCE_PLAN(B5).

### 7.4 전환 절차 — `SceneManager.request(route)` (ADR-0024 정본, v0.4)

모든 주 화면 전환은 `GameManager.route_requested(route)` → `SceneManager.request(route)` **한 길**로만 일어난다(§5.14.2 GM-1~GM-4). 아래 단계 순서가 정본이고 ADR-0024가 이 결정을 기록한다.

| 단계 | 하는 일 | 실패하면 |
|---|---|---|
| S1 | `gen = ++load_generation` · `InputManager.set_locked(true, &"transition")` · 전환 연출 시작(`loading` 오버레이, `route.transition`) · `transition_started(route, gen)` — **여기까지만 `request()` 호출 안에서 동기**. 이어서 `_continue.call_deferred(gen)`로 S2 이후를 예약하고 반환한다(SC-8) | — |
| S2 | **떠나는 쪽 정리 — 새 자원을 요청하기 전에**(최대 메모리를 낮춘다): ① 현재 씬 루트에 `teardown()`이 있으면 호출(HookHost `release_all()`·EventManager 구독 해제·트윈 kill) — v0.9.13: 허브면 SceneManager도 그 허브의 `HookHost.release_all()`을 한 번 더 부른다(허브가 빠뜨려도 무효화 — 두 번 불려도 안전, §5.12.4 HH-2) ② `queue_free()` ③ UIManager `replace`/`clear`로 이전 화면 해제 ④ 범위 해제 — 스테이지를 떠나면 `release_scope(SCOPE_STAGE)`, 다른 월드·월드맵·메인 메뉴로 가면 `release_scope(world_scope(이전))`. 퍼즐 세션 정리(`StageManager.close_stage()`)는 이미 GameManager가 끝냈다(GM-4) | 해제는 실패하지 않는다(참조를 놓을 뿐) |
| S3 | 새 자원 요청 — HUB: **v0.9.13(Queen D-086 RA-06 — 구현 P4-FS 단계 6)**: 모듈 `entry_scene`의 **텍스트 관문·probe 입구 검사가 이 `load()`(`request_async`)보다 먼저**다 — 로드만 해도 씬 값 생성자·정적 초기화가 돌 수 있으므로(MODULE_SYSTEM E-K1) 검사를 S5(인스턴스 전)까지 미루지 않는다. v0.9.14(D-088 CR-FS1): 그 관문 = `SceneManager.check_hub_entry_before_load`(실패 = S6, 원인 `probe_failed` — 예전엔 S5가 이미 로드된 씬을 보고 `scene_rules`였다, P4-FS N-FS06). S5에는 로드된 PackedScene의 마커 확인만 남는다. 그다음 `request_async(entry_scene, world:<id>)` + `world_hub.tscn`(core) / PUZZLE: `puzzle_stage.tscn`(core) + 선택 `backdrop_scene`(stage) / 메뉴류: core 씬 `load_now`(이미 캐시) / TEST_SCENE: `request_async(scene_path, stage)` | 경로 해석 실패 → S6 |
| S4 | `load_finished(id, path, ok)` 수신 — **`gen`이 현재 세대가 아니면 버린다**(더 새 전환이 시작됨, §6.4). 요청한 것이 모두 올 때까지 기다린다(연출이 가림). 시간 제한으로 끊지 않고(로딩은 끝나거나 실패한다) 10 s가 지나면 WARN + 진행 표시(UI_UX_SPEC UX-R15) | `ok == false` → S6 |
| S5 | 검사 → 인스턴스화 → **`root.setup(services, args)` 먼저 → `add_child`**(§4.3). **퍼즐 화면 ↔ 컨트롤러 연결 시점**(v0.9.9 기록 — Queen D-063 CR-H1, P3-H N-H01): 화면(`replace(&"coding_editor")`)이 먼저 생기고 그 호스트에 PuzzleStage가 들어가므로, 컨트롤러를 만드는 `session.bind_presenter`(PuzzleStage.setup 안)는 화면 `_ready` 뒤다 → 화면이 호스트의 `child_entered_tree`로 PuzzleStage를 보고 `bind_controller(stage.get_controller(), session.get_debugger())`(나가면 연결 해제). SceneManager는 이 연결을 모른다(퍼즐 연결은 화면 한 곳). 모듈 씬(HUB `entry_scene`·PUZZLE `backdrop_scene`)은 **인스턴스화 전에** `module_probe.probe_scene(path)`로 마커와 씬 규칙(`rule_issues` — 실행 가능한 데이터 금지, MODULE_SYSTEM §3.6.2 ⑤)을 확인한다(v0.5). v0.6: 이 확인은 인스턴스된 하위 씬·가져온 `.glb`까지 재귀이고, 트리에 나온 파일마다 uid를 푼 실제 대상으로 의존을 다시 본다(AR3-101). HUB는 확인 뒤 `HubContent`로 붙이고 Core 노드(Player·NpcView·게시판)를 마커에 둔다. PUZZLE은 `UIManager.replace(&"coding_editor")` → `get_3d_host()` 안에 PuzzleStage | 마커 없음·씬 규칙 위반(`REF_ENTRY_SCENE_FAILED`, `reason = scene_rules`)·`setup` 실패 → S6. v0.9.13: 실패 원인 code = `SceneManager.check_hub_entry`의 값(§5.14.3 — `details.reason`), 하위 씬 위반이면 첫 위반의 `instance_path`·`instance_of`가 details에(Queen D-085 CR-K8). 마커 확인은 로드된 PackedScene의 SceneState로(인스턴스 없음), probe가 있으면 그 결과를 먼저 본다(P4-G N-G02) |
| S6 (실패) | 만들던 것을 S2와 같은 순서로 정리(v0.9.13 — P4-G N-G07: **이번 전환이 새로 쥔 범위도 놓는다** — 지금(마지막으로 끝난) 화면이 쓰는 범위면 남긴다: 같은 월드 허브↔퍼즐 · 퍼즐·시험 씬의 stage. 실패한 입구 씬은 `has_cached` false, MT-156) → `transition_failed(route, gen, error)` → `GameManager.on_route_failed()`가 대체 Route를 요청(T18). **빈 화면으로 남지 않는다** | — |
| S7 | 연출 끝 → `set_locked(false)` → `transition_finished(route, gen)` → `GameManager.on_route_finished(route)`(Flow 확정, GM-5 위치 기록) | — |

| 규칙 | 내용 |
|---|---|
| SC-1 | `get_tree().change_scene_to_*`·`reload_current_scene` 금지(계층 검사 R-16 묶음, §2.3). `Main` 셸과 상주 노드(오디오·입력·오버레이)는 앱 수명 동안 그대로다 |
| SC-2 | 같은 경로의 `PackedScene`은 범위 캐시에서 다시 쓰고(디스크 재로드 0), **인스턴스(Node)는 캐시하지 않는다**(§7.3, REQ-ARCH-013 "이전 씬 노드 잔존 0") |
| SC-3 | HUB → PUZZLE: 허브 인스턴스 해제, `world:<id>` 유지. PUZZLE → HUB: `stage` 해제, 허브를 world 범위의 PackedScene으로 다시 인스턴스 |
| SC-4 | 월드 A → B: `world:A` 해제 **후** `world:B` 요청 → 전환 뒤 A 전용 경로 `ResourceLoader.has_cached` = false(LK-T04, IT-MR-02) |
| SC-5 | 트윈은 노드에 묶고(`node.create_tween()`, §6.4), 구독은 메서드 Callable(§4.4) → 씬 해제와 함께 사라진다. 화면 밖·비활성 오브젝트는 `visible=false` + `process_mode=DISABLED`. **v0.9.13(Queen D-085 CR-I1-1)**: 화면이 거는 **지연(타이머)도 그 화면에 묶는다** — 자식 `Timer` 또는 `create_tween().tween_interval(…)`. 트리 타이머(`get_tree().create_timer`)는 화면이 해제돼도 남아 울린다(P4-I1 실측: 퍼즐 성공 배너 → 보상 1.2 s 지연이 화면 해제 뒤 울려 LK-T02 `object_count` −1 — 지금 코드는 아직 트리 타이머, 고침 = 퍼즐 화면 소유자) |
| SC-6 | 전환 중에는 입력을 잠그고(S1·S7), GameManager는 새 흐름 요청을 거부한다(T17). 그래도 겹치면 세대 번호가 늦은 결과를 버린다 |
| SC-7 | 검증: LK-T01~T10·IT-MR-02·03(노드 수·고아 노드·연결 수·범위 목록·로드 횟수), PERFORMANCE_PLAN PT-01(월드 전환 메모리·시간) |
| SC-8 | **떠나는 화면은 그 화면의 호출 사슬 밖에서 정리한다**(v0.5, AR3-013): `request()`는 S1만 동기로 하고 S2(teardown·`queue_free`·범위 해제)부터는 `call_deferred`로 다음 유휴 시점에 한다. 그래서 "허브 게시판 버튼 처리기 → `GameManager.enter_stage()` → `route_requested` → `request()`"가 반환한 뒤 처리기의 남은 코드가 이미 해제된 파사드·구독 위에서 도는 일이 없다. 예약된 S2는 시작할 때 `gen == load_generation`을 확인하고 아니면 아무것도 하지 않는다(그 사이 더 새 전환 — 그 전환이 같은 정리를 한다). 입력은 S1에서 이미 잠겼으므로 그 한 프레임 동안 떠나는 화면이 새 요청을 만들지 못한다(SC-6·T17) |
| SC-9 | **재질 셰이더 살려 두기**(v0.9.21 기록 — BUG-0094 · ADR-0024 2026-12-19 개정): S2 teardown **앞**에 떠나는 콘텐츠 · UIRoot의 재질 셰이더 키를 앱 수명 `ShaderKeeper`(§5.14.3 — 키마다 재질 하나 · 상한 512, 넘으면 WARN 한 번 · 더 쥐지 않음)에 남긴다. 화면은 `SceneManager.keep_shaders_from(root)`로 같은 일을 스스로 한다(그룹 `boko_scene_manager`로 찾음). 노드 · 범위 캐시는 그대로 풀린다(SC-2 · REQ-ARCH-013 그대로) |
| SC-10 | **덮개 연출이 있는 전환의 틀 차례 · 미리 그리기**(v0.9.21 기록 — BUG-0097 · BUG-0089 · ADR-0024 2026-12-20 · 2026-12-21 개정): ① 덮개가 다 덮인 틀에서는 S2를 하지 않고 다음 틀(덮인 채 시작한 틀)에서 S2~S5 ② S5를 마친 틀(새 장면 첫 그리기) · 미리 그리기 틀을 지나 보통 틀 하나 더 덮어 둔 뒤 걷는다(`UNCOVER_AFTER_BUILD_FRAMES` = 2) ③ S5 다음 틀에 새 콘텐츠 · 맨 위 화면의 `make_warmup()` 노드를 덮개 아래에서 한 번 그린다 — 계약(새 · 부모 없는 노드 · 소유 넘김 · 위반이면 경고 + 건너뜀 · 해제 안 함 · 한 틀 그려진 뒤에만 데워짐)은 §5.14.3. 덮개 연출이 없으면(시험 셸 · `none`) 예전 차례 그대로(같은 틀 S2 · 바로 걷기 · 미리 그리기 없음) · (v0.9.22 — P7-F · D-159) "그려진 뒤에만 데워짐"의 headless 예외(그린 틀 0 = 그린 것) ④ 앱에서 처음 덮개 연출이 있는 전환의 ③ 차례에 한 번 메뉴 화면 씬(`WARM_SCREENS`)을 core 범위 스레드 로딩(노드 없음 · 기다리지 않음 — §5.14.3) |

---

## 8. 오류 처리 · 로깅 원칙 (ADR-0028)

| 분류 | 예 | 처리 | 아이가 겪는 것 |
|---|---|---|---|
| 아이 프로그램 오류 | 빈 슬롯, 낙하, 무한 반복 | **정상 흐름**. ValidationIssue / FailureInfo → 블록·칸 표시 + 설명 키 + 힌트 제안. 부딪힘 등은 실행을 끝내지 않는 경고(D-032) | "아깝다! 보코가 구멍에 빠졌어. 구멍 앞에서 멈춰 볼까?"(반말 권유형, D-035) — 원인 블록이 흔들리고 실패 칸은 **주황** 표시(종료 실패 = 주황, 비종료 경고 = **노랑** — 빨강은 쓰지 않는다, D-035·Queen 확정 색 규칙) |
| 콘텐츠 오류 | 잘못된 manifest, 없는 씬 | 모듈 격리(D-009) + module_report + (디버그) 알림. 게임 계속. 런타임 훅 고장은 그 훅만 끔 | 그 섬이 월드맵에 안 보일 뿐(기록이 있으면 "쉬는 중" 카드) |
| 환경 오류 | 저장 쓰기 실패, 디스크 가득 · 저장 파일을 열 수 없음(v0.9.3 — 손상 아님, SM-11) | 재시도·백업 복구, 메모리 진행 유지, 보호자용 토스트 · 열 수 없으면 그 실행은 저장하지 않고 보호자 안내 1회 | "저장이 잘 안 됐어요. 어른께 알려 주세요."(시스템 안내 = 해요체, D-035 — 카탈로그 문장, 수정 라운드 F-05) |
| 프로그래밍 버그 | 불변식 위반 | 디버그: `assert` + 오류 로그 / 릴리스: 오류 로그 + 안전한 화면(월드맵)으로 복귀. 실행 엔진 안이면 `internal_error`로 그 실행만 끝냄 | 잠깐 화면이 바뀜, 진행은 저장됨 |

문장 예시는 톤을 보이기 위한 것이고 최종 문장은 UI_UX_SPEC·CODING_ENGINE §10 카탈로그가 정한다.

- 실패는 반환값(`Result`/`Error`/상태 필드). 흐름 제어에 `push_error`를 쓰지 않는다. `push_error`는 로그 목적으로 BokoLog의 ERROR 싱크(`ConsoleLogSink`)에서만 — 그 호출은 `EngineErrorCapture`가 세지 않는다(§5.10 `suppress_own`).
- **테스트 중 ERROR 싱크**(v0.5, ARCH_REVIEW AR3-021 — ADR-0028 개정): GdUnit4는 `report/godot/push_error=true`라 `push_error`를 테스트 실패로 센다(ADR-0002). 그래서 `AppConfig.profile = &"test"`(`TestServices.build()`·통합 테스트 조립)에서는 BokoLog의 ERROR가 **`push_error` 대신 기록 전용 경로**(`MemoryLogSink`)로만 간다 — 저장 실패·모듈 격리 같은 **의도된 오류 경로**를 시험하는 테스트는 `MemoryLogSink`의 기록(수준·범주·코드)을 **단언**한다. 의도하지 않은 엔진 오류(스크립트 오류·`push_error`를 직접 부른 코드)는 여전히 GdUnit4가 실패로 잡는다. 테스트 쪽 정본(어떤 suite가 어떤 싱크로 조립되는지·단언 방법)은 TEST_PLAN §1.3·ADR-0002(수정자 G2가 같은 기본안으로 맞춘다).
- 로그: `BokoLog`(application, v0.7 — 이름 AR3-205, §5.10) → 싱크 `ConsoleLogSink`(디버그), `FileLogSink`(`user://logs/boko.log`, 1 MiB × 3 회전 — 첫 기록 때 파일을 연다, 단일 인스턴스 잠금이 `held`면 만들지 않는다 §4.2), `MemoryLogSink`(test 프로필 — 위). **Godot 자체 파일 로그는 끈다**(v0.6, ARCH_REVIEW AR3-104 — v0.5는 "켠다"였다): `debug/file_logging/enable_file_logging=false` **와** `debug/file_logging/enable_file_logging.pc=false`(데스크톱 기능 덮어쓰기 — 이것을 빼면 기본값 `true`가 이겨 계속 쓴다, G-16). 이유: 엔진 로그는 스크립트보다 먼저 열리므로 단일 인스턴스 잠금(§5.8)이 막을 수 없고, 두 번째 인스턴스가 첫 인스턴스의 열린 `godot.log`를 돌리고(이름 변경) 두 인스턴스의 줄이 섞였다(G-16, macOS 실측 — Windows는 열린 파일 이름 변경이 실패·잠금일 수 있다, Phase 8). 엔진 경고·오류는 `core/infrastructure/logging/`의 오류 포착기 `EngineErrorCapture`(네이티브 `Logger` 하위 클래스, `OS.add_logger`)가 `boko.log`로 옮긴다 — 잠금 뒤에만 열리는 BoKo 로그 하나로 모은다. `App.boot()` 전(엔진 시작) 메시지는 표준 출력·오류에만 남는다(파일 없음 — 개발·CI는 표준 출력을 수집한다).
- **알려진 한계(v0.9.3, F-13)**: 엔진 오류 포착기(`EngineErrorCapture`)는 BoKo 자신의 `push_error`를 감싸는 동안과 엔진 줄을 파일로 옮기는 동안 **다른 스레드**의 엔진 오류를 각각 세지 않거나 파일에 남기지 않는다(§5.10 "스레드 한계") — P3에 다시 판단(U-AR-25).
- 로그에 **개인정보를 쓰지 않는다**(닉네임 포함 금지, D-011·D-023). 네트워크 전송 없음.
- 범주(category)는 `&"boot"`, `&"module"`, `&"save"`, `&"exec"`, `&"scene"`, `&"i18n"`, `&"perf"`, `&"hook"`.
- 실행 엔진 내부 오류(VM 불변식 위반)는 그 실행만 `FAULTED`(`internal_error`)로 끝내고 보드를 초기 스냅숏으로 되돌린다 — 앱은 계속.
- **성능 표식·벤치 인수**(PERFORMANCE_PLAN §2.2, AP-PP-2): 사용자 인수 `--perf-marks`(부팅 단계 표식 줄을 표준 출력에도 씀 — 동작 변화 없음)는 **릴리스 빌드에서도 허용**한다(릴리스 부팅 시간 측정). `--bench=<id>`·`--bench-out=<path>`는 `bench` 기능 태그가 있는 벤치 빌드(§10.2)에서만 읽고, 그 밖 빌드는 무시 + 경고 로그. 인수는 `PlatformPort.get_user_args()`로만 읽는다. 표식 줄에는 개인정보·절대 경로를 넣지 않는다.

---

## 9. CharacterRig 경계 — 모델·애니메이션 교체 가능 (원문 §5.1, D-004, D-014, ADR-0010)

### 9.1 계약

```gdscript
# presentation/characters/character_rig.gd
@abstract
class_name CharacterRig
extends Node3D
## 캐릭터 모델 + 애니메이션의 유일한 경계. 탐험(PlayerController)과 퍼즐(ActorView)이 같은 리그를 쓴다.
## 규칙: 제자리(in-place) 애니메이션만 — 위치 이동은 리그 밖(물리 또는 트윈)이 한다(루트 모션 금지).

signal state_finished(state: StringName)   # 한 번 재생 상태(turn/jump/interact/success/fail)가 끝났을 때

const STATES: Array[StringName] = [&"idle", &"walk", &"run", &"turn", &"jump", &"interact", &"success", &"fail"]

## state ∈ STATES. params 예: {"direction": &"right"}(turn), {"height_delta": 1}(jump),
## {"bump": true}(walk 끝에 부딪힘), {"kind": &"fall"}(fail)
@abstract func play_state(state: StringName, params: Dictionary = {}) -> void
## 1.0배속 기준 길이(초). 퍼즐 트윈 길이를 맞출 때 쓴다. 반복 상태(idle/walk/run)는 한 주기.
@abstract func get_state_duration(state: StringName) -> float
## 탐험 모드 이동 혼합: 0 = idle, 0~1 = walk, 1~2 = run
@abstract func set_locomotion(speed_ratio: float) -> void
@abstract func set_playback_speed(multiplier: float) -> void
## slot(hat/outfit/body_color/accessory) → CosmeticDefinition.visual (DATA_MODEL §11.2). visual.socket이 있으면 그 소켓에 붙인다
@abstract func apply_cosmetics(loadout: Dictionary) -> void
## 부착 지점: &"head", &"back", &"hand_r", &"face"(안경 같은 얼굴 장식 — GAME_DESIGN DM-GD-09). 모든 리그 구현이 4개를 다 가진다
@abstract func get_socket(socket: StringName) -> Node3D
## v0.9.18(Queen D-114 Q-AR-2·Q-AR-3 — P6-AR): 기본 = 아무것도 하지 않음(추상 아님 — 옛 리그·시험 대역이 그대로 맞는다)
## 움직임 줄이기(accessibility.reduce_motion — UI_UX_SPEC §7.7): 켜면 꾸미기 움직임·두리번을 멈춘다(쉬는 자리). 상태 연출(걷기·성공·실패)은 그대로
func set_reduce_motion(on: bool) -> void: ...
## 두리번 시계를 처음부터 — 아이 입력(누름·끌기·키, 마우스 올림은 세지 않음) 때 리그를 가진 쪽이 부른다
func reset_idle_timer() -> void: ...
```

**두리번 · 움직임 줄이기(v0.9.18 — Queen D-114 Q-AR-2·Q-AR-3)**: 두리번 = 리그 안 쉬는 시간이 8초(쉬는 자세가 이어진 시간) 차면 **한 번** 조용히(`glance` — `state_finished` 없음, 움직이기·`play_state`가 끊는다). 입력이 있으면 리그를 가진 쪽(퍼즐 무대 · 탐험 보코)이 `reset_idle_timer()`로 다시 센다. `set_reduce_motion`·`reset_idle_timer`는 계약 메서드이고(Q-AR-3), 기본 구현은 아무것도 하지 않는다 — 절차 리그가 실제 동작을 갖는다. 부르는 쪽은 리그 구현 이름 대신 계약 메서드를 부른다(기본 구현이 있으므로 `has_method` 확인 없이 — 지금 코드의 `has_method`는 계약 반영 전 호환). 계약 파일에 두 메서드를 넣는 것은 P6-I0(같은 단계).

**계약 해석·구현 규칙(v0.9.4 — P2 구현 대조, P2-A N-A03~N-A08·N-A16·N-A17 · P2-B N-B10 · Queen Q-B3)** — 위 시그니처는 그대로다(계약 파일 `presentation/characters/character_rig.gd`):
- **한 번 재생이 끝난 뒤(Q-B3)**: 한 번 재생 상태(turn·jump·interact·success·fail)가 끝나면 리그는 **마지막 `set_locomotion` 값의 반복 상태**(idle·walk·run)로 돌아가고 `state_finished(state)`를 보낸다. 다른 상태가 끼어들어 끊긴 한 번 재생도 `state_finished(끊긴 상태)`를 **다음 프레임**에 보낸다(기다리는 쪽이 멈추지 않게 — 그 사이 리그가 해제되면 엔진이 호출을 버린다). 반복 상태(walk + `bump` 포함)는 보내지 않는다. 소비 코드(PlayerController·NpcView)는 `state_finished`를 받으면 지금 혼합 값을 다시 보낸다 — 리그 쪽 복귀와 겹쳐도 안전하다(제자리 점프처럼 혼합 값이 그대로여서 `set_locomotion`이 다시 불리지 않는 경우의 이중 안전). `play_state(idle|walk|run)`는 걸음 위상을 0으로 되돌린다(퍼즐 한 칸 = walk 한 주기 0.45 s).
- **turn은 방향을 바꾸지 않는다**(N-A03 — "제자리 애니메이션만"을 방향에도 적용): 리그는 살짝 뛰기·회전 쪽으로 기울기·착지 찌그러짐만 하고 끝나면 루트 회전 0의 쉬는 자세. **실제 90° 회전은 리그 밖**(PlayerController·ActorView가 `get_state_duration(&"turn") / speed` 길이로 트윈). params `{"direction": &"left"|&"right"}`(기본 right).
- **jump의 포물선**(N-A04): params에 `height_delta`(칸 높이 단 수)가 **있으면**(퍼즐 — 위치 트윈은 직선) 리그가 몸에 호를 더한다 — 직선 위치 트윈의 중간점 위로 0.4 m + 0.25 m × max(오르는 단, 0)(높이 한 단 0.5 m라 출발점 기준 정점 = 0.4 m + 오르는 높이, GAME_DESIGN §3.3). **없으면**(탐험 — 물리가 몸을 띄움) 제자리 동작만(두 번 뛰지 않게).
- **fail 길이**(N-A05): `get_state_duration(state)`는 params를 받지 않아 종류별 길이를 알릴 수 없다 → P2 절차 리그는 fail = **1.2 s**(종류 무관 — GAME_DESIGN §3.3 0.9~1.4 s 안). 받는 `kind`: `fall`·`void`·`vanish`(구름 퐁) · `water` · `fuel` · `limit`·`step_limit`·`loop`(어지러움) · 그 밖(목표 미달 — 두리번 + 머리 긁기).
- **꾸미기 해석**(N-A08): loadout 값 = `CosmeticDefinition.visual`(또는 `visual` 키를 가진 정의 전체). 붙일 자리 = `visual.socket` → 생성기 기본(`ProceduralAssetLibrary.DEFAULT_ATTACH`) → 칸 기본(hat → head, outfit → 몸 띠, accessory → back). `visual.color`는 그 메시를 물들인다. `apply_cosmetics`는 **전체 교체**(이전 장식을 지운다), hat이 비거나 못 만들면 기본 탐험 모자, body_color가 없으면 기본 몸 색. `kind: "scene"` 장식은 P2에 아직 붙이지 않는다(경고 후 건너뜀 — ResourceManager 연결은 P4 꾸미기와 함께).
- **발밑 원형 그림자**(N-A17·PERFORMANCE_PLAN §5.4 SH-4): 리그마다 그림자를 드리우지 않는 원형 메시 노드를 두고 **그룹 `boko_blob_shadow`**에 넣는다 — 품질 적용(QualityPresets)이 그룹으로 low에서만 보이게 한다(계약 메서드를 더하지 않는다).
- **경계**(N-A16): 구현 클래스의 보조 공개 메서드(`configure`·`get_current_state`·`pose_at` 등)는 시험·미리보기 전용 — 소비 코드는 계약 메서드만 쓰고 구현 클래스 이름을 쓰지 않는다(`tests/unit/presentation/characters/test_rig_factory.gd`의 경계 시험이 `presentation/**`(characters·procedural 밖)에서 구현 이름을 찾으면 실패). 경고는 주입된 `BokoLog`(범주 `scene`)로만 — `push_warning`은 시험 프로필에서 런타임 오류로 집계된다(TEST_PLAN DT-12).

| 애니메이션 상태 | 원문 §5.1 | 탐험 모드에서 | 퍼즐 모드에서(SimulationEvent → 상태) |
|---|---|---|---|
| `idle` | 대기 애니메이션 | 멈춰 있을 때 | `actor_waited`, 명령 사이 |
| `walk` | 걷기 | 입력 세기 작을 때 | `actor_moved`, `actor_conveyed`, `actor_blocked`(`bump`) |
| `run` | 달리기 | 달리기 입력 | (실행 속도 2배 이상일 때 walk 대신 — 선택) |
| `turn` | 회전 | 제자리 방향 전환(선택) | `actor_turned` |
| `jump` | 점프 | 점프 입력 | `actor_jumped` |
| `interact` | 상호작용 | NPC·물체 상호작용 | `item_collected`, `item_used`, `item_delivered`, `npc_spoke`, `interacted_nothing`, `entity_state_changed(cause: interact)`(스위치·장치 조작). `entity_state_changed(cause: link·tick)`은 오브젝트만 움직이고 리그는 그대로 |
| `success` | 성공 애니메이션 | 미션 완료 연출 | `present_outcome(true)` |
| `fail` | 실패 애니메이션 | — | `actor_fell`(`{kind: fall\|water}` — 구름 발판이 사라진 `by_command: vanish`도 fall), `out_of_fuel`(`{kind: fuel}`), `present_outcome(false)` |

### 9.2 두 모드가 같은 리그를 쓰는 방식

```text
RigFactory.create(rig_id: "core.rig.boko", cosmetics) -> CharacterRig      (presentation/characters/rig_factory.gd)
        │
        ├── 탐험: Player(CharacterBody3D, PlayerController)
        │         └── RigSocket(Node3D) ── CharacterRig
        │         PlayerController._physics_process: velocity·move_and_slide → rig.set_locomotion(…),
        │                                            점프 시 rig.play_state(&"jump"), 멈춘 채 100° 넘게 돌면
        │                                            rig.play_state(&"turn") + 몸 회전은 PlayerController(0.25 s)
        │
        └── 퍼즐: ActorView(Node3D, BoardPresenter 자식)
                  └── CharacterRig
                  BoardPresenter.play_command(events, g, seq): 이벤트마다 rig.play_state(…) + ActorView.create_tween()로
                  칸 중심 → 칸 중심 이동(길이 = rig.get_state_duration(&"walk") / speed) → 모두 끝나면 완료 신호
```

- **RigFactory(v0.9.4 — P2-A 구현)**: `static from_assets(assets: AssetLoaderPort, library = null, logger = null)`(조립·허브가 `services.assets`로) · `static from_key_table(table: AssetKeyTable, …)` · `register_builder(source, builder: Callable)`(코드 교체 길 — 데이터 교체 길은 asset_keys의 source) · `create(rig_id, cosmetics = {}) -> CharacterRig`(모르는 키 = 대체 `procedural:npc_basic` 리그 + 경고 `rig_unknown_key` — null을 돌려주지 않는다, 게임 계속) · `static loadout_from_appearance(appearance) -> Dictionary`(DATA_MODEL §8.3 NPC `appearance {body_color, accessory}` → loadout).
- 구현체: **`ProceduralBokoRig`**(v1 — Godot 안에서 프리미티브 메시로 만든 로우폴리 보코, 트윈 기반 절차 애니메이션, D-014) / `GltfCharacterRig`(향후 — GLB의 `AnimationPlayer` 클립 이름을 `anim_map`으로 STATES에 대응) / `ProceduralNpcRig`(NPC). 어느 것을 쓸지는 Core 자산 키 `core.rig.*` → `asset_keys.json`이 정한다 — **리그를 바꿔도 PlayerController·BoardPresenter 코드는 바뀌지 않는다**.
- 퍼즐 결과는 BoardSimulation이 이미 정했으므로 리그는 "보여 주기"만 한다. 애니메이션이 늦거나 빨라도 결과가 바뀌지 않는다(D-005).

### 9.3 마스코트 바꾸는 순서 (REQ-CHAR-012 — v0.9.24, Queen D-180: 구조와 시연 시험은 있었고 순서가 적혀 있지 않았다)

**새 모델이 지킬 것**

| 규약 | 값 |
|---|---|
| 크기 | 1 단위 = 1 m. 키 약 0.90 m(GAME_DESIGN 3.1절 — 퍼즐 한 칸 1 m의 3분의 2쯤을 채움). 모자를 뺀 키다 |
| 원점 | 두 발 사이 바닥(y = 0). 쉬는 자세에서 발바닥이 바닥에 닿는다 |
| 앞 | −Z. 리그는 앞을 바꾸지 않는다(도는 일은 리그 밖) |
| 움직임 | 9.1절 표의 여덟 상태(`idle` · `walk` · `run` · `turn` · `jump` · `interact` · `success` · `fail`). 모두 제자리 — 루트 모션 금지 |
| 붙일 자리 | 소켓 넷 `head` · `back` · `hand_r` · `face` — 꾸미기가 여기에 붙는다 |
| 색 | `body_color` 꾸미기가 물들일 몸 재질 하나 |
| 그 밖 | 그룹 `boko_blob_shadow`의 원형 그림자 노드 · 움직임 줄이기에서 멈출 것 · 삼각형과 draw call 예산은 PERFORMANCE_PLAN 5절 |

**순서**

1. `presentation/characters/`에 `CharacterRig`를 잇는 구현을 만든다(GLB면 클립 이름을 상태에 대응시키는 표를 둔다). 추상 메서드를 모두 채운다.
2. 모델 파일과 저작권을 `assets/THIRD_PARTY.md`에 적는다.
3. `RigFactory.register_builder(<source>, <만들기 함수>)`로 등록하고, `asset_keys.json`의 `core.rig.boko` `source`를 그 값으로 바꾼다. 부르는 쪽(PlayerController · BoardPresenter · 메뉴의 보코)은 고치지 않는다.
4. `tests/unit/presentation/characters/`(계약 · 교체 시연 `test_rig_swap_by_data_keeps_consumer_code_unchanged` · `test_rig_swap_by_registered_builder_keeps_consumer_code_unchanged` · 구현 이름을 부르지 않는지)와 꾸미기 시험을 돌린다.
5. 앱 아이콘과 부팅 그림(`tools/release/icon/make_app_icon.gd`)을 새 모습으로 다시 만든다.
6. 사람이 본다: 독자 IP 비교(UX-H12) · 네 섬 바탕 위에서 보이는지(BUG-0064와 같은 잣대) · 꾸미기 23개가 어색하지 않은지.
7. Core MINOR로 판을 올린다(보이는 얼굴이 바뀜).

---

## 10. 디렉터리 구조 확정안 (원문 §12 기준, ADR-0011)

### 10.1 확정 트리 (저장소 루트 = Godot 프로젝트 루트 = `res://`, D-002)

```text
BoKo/
├── project.godot
├── README.md · CHANGELOG.md · .gitignore · .gitattributes(LF 고정, 바이너리 지정)
├── addons/                         # 서드파티 Godot 플러그인(테스트 프레임워크 — ADR-0002). 내보내기 제외
├── core/
│   ├── domain/                     # 순수 규칙 (Node 없음)
│   │   ├── common/                 #   Result, BokoError, SemVer, Ids, Dir, GridMath, CoreInfo, AssetKeyTable · ModuleScriptRules·CoreCatalogIndex(v0.9.11)
│   │   ├── coding/                 #   BlockDefinition, BlockRegistry, ProgramModel, ProgramNode, ProgramValidator,
│   │   │   └── ports/              #   ProgramInterpreter, StepResult, Command, SenseResult, FailureInfo, ExecutionLimits …
│   │   │                           #   ports/program_world_port.gd
│   │   ├── board/                  #   BoardSimulation, BoardState, BoardSnapshot, MechanicRegistry, MechanicDefinition, CycleSpec,
│   │   │                           #   SimulationEvent, CommandOutcome, rules/(TimedPlatformRule 등 판정 순수 함수)
│   │   ├── stage/                  #   StageDefinition, GoalDefinition, GoalStatus, StageEvaluator, StarRater, StageResult, AttemptFacts(v0.9.5)
│   │   ├── progression/            #   RewardCalculator·RewardInput·RewardTable·RewardGrant, UnlockSpec·UnlockCondition·UnlockContext·UnlockEvaluator·UnlockStatus, AchievementEvaluator, XpTable, Cosmetic/AchievementDefinition
│   │   ├── module/                 #   ModuleManifest, WorldDefinition, Npc/Mission/LearningObjective, WorldRegistry, RegisteredWorld,
│   │   │   └── schema/             #   DependencyResolver, ModuleCandidate·ResolutionPlan(v0.9 — domain), schema/(SchemaReader·SchemaIssue·LexIssue(v0.9), StrictJsonScanner, ScriptSourceScanner, SceneTextScanner — v0.5 씬 규칙)
│   │   ├── save/                   #   SaveData, SettingsData, SaveMigrator, SettingsMigrator, migrations/ (+ v0.9: ProgressView, SchemaMigrator, DocFieldReader)
│   │   └── localization/           #   LocKey 규칙 검사, PseudoLocale(의사 로케일 xx — v0.9)
│   ├── application/
│   │   ├── ports/                  #   모든 포트(§5) + 결과 DTO
│   │   ├── common/                 #   AppServices, AppConfig, BokoLog(boko_log.gd — v0.7, 네이티브 `Logger`와 이름이 겹치지 않게)
│   │   ├── game/                   #   GameManager, GameState, Route
│   │   ├── world/                  #   WorldManager, WorldCard
│   │   ├── stage/                  #   StageManager, StageSession, StageCard, MissionService · MissionOffer·StageOutcomeService(v0.9.11 — Q-P4-1)
│   │   ├── coding/                 #   ExecutionController, ExecutionSession, RunOptions, ExecutionDebugger, CommandDispatcher,
│   │   │                           #   HeadlessRunner, InstantPresenter, VirtualClock (§3.2 — 제품 코드)
│   │   ├── module/                 #   ModuleService, ModuleValidator, ValidationOptions, StageSolutionChecker, ModuleLoadReport, ModuleRecord, ModuleIssue, ModuleServiceOptions, ModuleReportSink(v0.9)
│   │   ├── progression/            #   ProgressionService
│   │   ├── save/                   #   SaveManager, SettingsService, SaveLoadResult, SaveFileNames(v0.9 — 저장 파일 이름 규칙, §5.4)
│   │   ├── localization/           #   LocalizationManager, JsonCatalogLoader(v0.9 정정 — 파일을 읽지 않는 순수 해석이라 application. CoreDataPort 뒤 infrastructure 자리는 계층 위반이던 내부 모순. 어휘 검사는 StrictJsonScanner와 통합 예정 — D-044 D44-7)
│   │   └── event/                  #   EventManager
│   ├── infrastructure/
│   │   ├── save/                   #   FileSaveStorage (원자적 쓰기)
│   │   ├── module/                 #   ResModuleSource, SceneInspector, GodotModuleProbe (향후 UserModuleSource), FileModuleReportSink(v0.9)
│   │   ├── localization/           #   GodotTranslationAdapter
│   │   ├── resource/               #   ResourceManager
│   │   ├── data/                   #   CoreDataLoader (core/data/*.json → domain)
│   │   ├── platform/               #   GodotPlatformAdapter, SystemClock, InstanceLock(v0.5 — §5.8 LK), os/(windows·macos·linux 분기)
│   │   └── logging/                #   FileLogSink, ConsoleLogSink, EngineErrorCapture(네이티브 Logger 상속 · OS.add_logger — R-16 허용 목록)
│   └── data/                       # Core 소유 데이터(JSON) — 모듈이 고칠 수 없음
│       ├── blocks/blocks.json
│       ├── mechanics/mechanics.json
│       ├── progression/            #   rewards.json, xp_levels.json, cosmetics.json, achievements.json
│       ├── learning/categories.json
│       ├── assets/asset_keys.json
│       ├── modules/module_script_rules.json   # 모듈 스크립트 허용 식별자·hook_bases (§5.12.3) + scene_rules(v0.5 — 모듈 씬 허용 목록, MODULE_SYSTEM §3.6.2a) — tools/가 아니라 여기, 내보내기 포함
│       └── presentation/presets.json          # 카메라 프리셋·표정·월드맵 자리·튜토리얼 대상 값 목록(DATA_MODEL §7.12)
├── presentation/
│   ├── app/                        # main.tscn(셸), app.gd(Autoload App), scene_manager.gd, dev_scene_fallback.gd(v0.9.3 — F6 대체 경로 §4.3-3)
│   │   ├── composition/            #   composition_root.gd (유일한 조립 지점)
│   │   └── debug/                  #   PerfSampler·성능 오버레이(DebugRoot 자식 — 디버그·벤치 빌드만, PERFORMANCE_PLAN)
│   ├── ui/                         # UIManager, 공용 위젯, theme/ (큰 터치 타깃)
│   ├── menus/                      # main_menu, world_map, stage_select, character_status, reward, settings, pause, learning_guide
│   ├── editor/                     # BlockEditor, palette_view, program_area_view, block_view, control_bar, coding_editor_screen, board_frame(BoardFrame — v0.9.5)
│   ├── hud/                        # MissionPanel, 탐험 HUD, 실행 상태·실패 설명 말풍선
│   ├── effects/                    # 파티클·트윈 효과, 전환 연출
│   ├── characters/                 # CharacterRig(추상), ProceduralBokoRig, ProceduralNpcRig, RigFactory
│   ├── explore/                    # world_hub.tscn, WorldHubController, PlayerController, NpcView, InteractionArea
│   ├── puzzle/                     # puzzle_stage.tscn, BoardPresenter, BoardPresenterAdapter, BoardView, EntityView, ActorView
│   ├── camera/                     # CameraController
│   ├── input/                      # InputManager
│   ├── audio/                      # AudioManager
│   ├── procedural/                 # 절차적 로우폴리 메시 생성기(타일·나무·바위·보코 부품, D-014)
│   ├── module_hooks/               # Script Hook API(§5.12): hooks/(추상 훅 3종), facades/(추상 파사드), views/(읽기 전용 값)
│   └── hook_host/                  # HookHost, ModuleScriptLoader, 파사드 구현(HubFacadeImpl·CutsceneFacadeImpl·DialogueFacadeImpl)
├── modules/                        # 기본은 데이터 (D-008 개정)
│   ├── adventure_island/           #   manifest.json, world.json, stages/, scenes/, assets/, locales/, (선택·builtin) scripts/
│   ├── robo_factory/
│   ├── mystery_forest/
│   └── space_adventure/
├── assets/                         # Core 공용 자산
│   ├── characters/ · environments/ · animations/ · audio/ · materials/ · fonts/
│   ├── ui/                         #   icons/blocks/, icons/ui/, theme 텍스처
│   └── THIRD_PARTY.md              #   서드파티 자산 대장(D-013)
├── localization/                   # Core 번역 카탈로그 (boko.locale)
│   ├── ko/                         #   ui.json, blocks.json, fail.json, …
│   └── en/
├── tests/
│   ├── unit/                       # domain·application 단위 (폴더는 core/ 구조를 따라감)
│   ├── integration/                # 엔진+리그 연동, Stage-Mission, Module Registry, Save/Load, Localization
│   ├── module/                     # 정상·잘못된 manifest·누락 리소스·중복 ID·버전 불일치·의존성 오류, 기준 해답
│   ├── scenario/                   # 여러 서비스를 엮은 흐름 시나리오(TEST_PLAN)
│   ├── ui/                         # 씬 테스트(화면 배치·비가림·글자 잘림 — UI_UX_SPEC UX-A*, 창 모드)
│   ├── performance/                # 월드 로딩·스테이지 전환·메모리·프레임·장시간 (벤치 빌드에만 포함 — §10.2)
│   ├── support/                    # 가짜 포트(§4.5), TestServices
│   ├── fixtures/
│   │   ├── modules/                #   검증 테스트용 모듈(가져오기 필요 → .gdignore 없음, class_name 금지)
│   │   ├── saves/v1/ …             #   마이그레이션 고정 견본(DATA_MODEL M-6)
│   │   ├── programs/               #   AST 견본
│   │   ├── layer_check/            #   계층 검사기 자체 검증(.gdignore)
│   │   ├── ci_selftest/            #   CI 판정 스크립트 자체 검증(일부러 깨진 suite — .gdignore, TEST_PLAN SELF-*)
│   │   └── i18n_check/             #   하드코딩 문장 검사기 견본(.gdignore)
│   └── manual/                     # 개발용 수동 확인 씬(내보내기 제외)
├── tools/
│   ├── module_validator/           # validate_modules.gd (headless CLI), RawDirModuleSource
│   ├── development/                # layer_check.gd(+ 본체 layer_check_core.gd — v0.9), layer_rules.json, privacy_scan.gd(v0.9 — LG-T01·T02 개인정보 검사기), i18n_check_rules.json(v0.9 — ADR-0008 결정 6 예외 설정), gdscript_globals_4_7.json(v0.5 — R-4 허용 목록 판정의 전체 집합), i18n_check.gd(하드코딩 문장 검사), stage_report.gd, run_world.sh/.ps1(월드 단독 실행), strip_module_uids.py(v0.6 — 복사한 모듈의 uid 끊기, python `-I`·엔진 없음, MODULE_SYSTEM §10.1 1-b·AR3-101)
│   └── ci/                         # pre_import_check.py(v0.5 — --import 전 엔진 밖 사전 검사, AR3-010), check_scripts.gd(ADR-0002) + run_tests.sh/.ps1, check_layers.sh/.ps1, check_modules.sh,
│                                   #   check_core_untouched.sh(Phase 5+ 콘텐츠 PR), 판정 스크립트(ADR-0021), save_gate_evidence.py(v0.9.3 — 게이트 증거 고정, TEST_PLAN §4.3).
│                                   #   GDScript가 있으므로 .gdignore 하지 않음
├── build/                          # .gdignore (D-002) — windows/, linux/, macos/ (산출물, git 제외)
└── docs/                           # .gdignore (D-002) — architecture/, adr/, game-design/, coding-system/,
                                    #   module-system/, release/, quality/(defects/·playtest/·checklists/ 포함), phase-reports/, reference/, _shared/
```

### 10.2 `.gdignore`와 내보내기 제외

| 경로 | `.gdignore` | 내보내기 제외 필터 | 이유 |
|---|---|---|---|
| `docs/`, `build/` | ✔ (이미 있음) | — | D-002 |
| `tools/ci/` | ✘ | ✔ (`tools/*`) | `check_scripts.gd`(ADR-0002)를 Godot가 실행해야 하므로 가져오기 대상 |
| `tests/fixtures/layer_check/`, `tests/fixtures/ci_selftest/`, `tests/fixtures/i18n_check/` | ✔ | — | 일부러 틀린 `.gd`·씬이 프로젝트 가져오기·클래스 등록을 오염시키지 않게(검사기는 `FileAccess`로 직접 읽음) |
| `tests/**`, `tools/**`, `addons/<테스트 프레임워크>/**`, `modules/*/readme.md`(v0.9.21 — 모듈 제작 메모 이름은 소문자, MODULE_SYSTEM 2.1절 v0.7.23 · BUG-0088) | ✘ (실행해야 함) | ✔ `exclude_filter` | 게임 빌드에 테스트·도구가 들어가지 않게. **그래서 부팅·런타임이 읽는 규칙 파일은 `tools/`가 아니라 `core/data/`에 둔다**(§5.12.3) |
| `core/data/**`, `modules/**/*.json`, `localization/**` | ✘ | 포함 — 의도를 드러내려고 경로를 좁혀 명시: `include_filter="modules/*/*.json, modules/*/stages/*.json, modules/*/locales/*.json, localization/*/*.json, core/data/*/*.json"` | A1 실측: `.json`은 필터 없이도 PCK에 들어가고 PCK·내보낸 앱에서 나열·읽기가 같다. `*.txt` 같은 넓은 필터는 루트 로그까지 넣으므로 금지(TECH_SPIKE_REPORT §6). `core/data/modules/`·`core/data/presentation/`도 `core/data/*/*.json`에 들어간다 |
| 스크립트 옆 `.uid` 파일 | — | — | Godot 4.7이 import 때 만든다 → **커밋 대상**(A1 §11.1) |

**내보내기 프리셋**(`export_presets.cfg`): 릴리스 `windows`·`linux`·`macos` 3종 + **벤치 `bench_windows`·`bench_linux`·`bench_macos`**(PERFORMANCE_PLAN §2.2, AP-PP-5·U-PP-12) — 릴리스 템플릿 + `custom_features="bench"` + `tests/performance/*` 포함(그 밖 `tests/**`·`tools/**`는 여전히 제외). 벤치 빌드만 `--bench=` 인수를 읽고(§8) `presentation/app/debug/` 계측을 켠다. 릴리스 빌드의 성능 수치는 `--perf-marks`와 엔진 밖 시계로 잰다(headless 렌더 모니터는 0 — BRIEF §8 B5).


**저장소 경로 길이**(v0.9.21 — Queen D-145 · D-155, 도구 P7-T2): 추적 파일 경로(저장소 루트 기준 글자 수)는 **230자 이하**를 지킨다. 까닭 = Windows 경로 한도 260(끝 NUL 포함 → 경로 259자) — `core.longpaths`를 켜지 않은 Git for Windows는 더 긴 경로를 checkout하지 못하고 색인 없는 반쪽 작업 트리를 남긴다(RD-LOW 1차 세션 2-1, D-145). 230이면 clone 폴더(드라이브 · 구분자 포함)에 259 − 1 − 230 = 28자가 남는다(사용자 폴더 아래 짧은 이름까지). 검사 = CI C4 단계 `C4_paths`(`python3 -I tools/ci/check_path_length.py` — 마지막 줄 `PATH_LENGTH RESULT: PASS|WARN max= limit= over= files= clone_root_budget= longest=`), 판정 **PL1 = 경고**(넘어도 failed에 세지 않음 — `verdict.json` `warnings`). 넘는 경로가 있으면 이름 줄이기를 **제안**만 한다 — 성능 보관본(`docs/release/perf/data/**`) 폴더 이름은 매니페스트 · 보고서 인용이 걸려 Queen이 정한다. 그때까지 Windows 기기 지시서는 짧은 clone 폴더 + `core.longpaths=true`(D-145 지시서 v0.7)를 그대로 쓴다.
### 10.3 원문 §12와 다른 점

| # | 원문 §12 | 확정안 | 이유 |
|---|---|---|---|
| 1 | `core/{game,world,stage,player,coding,module,save,localization,resource,event}` (기능별) | `core/{domain,application,infrastructure}/<기능>/` (계층 → 기능) | 의존 규칙을 **경로로 자동 검사**하려면 계층이 경로 첫 마디여야 한다(§2.4). 원문의 기능 이름은 둘째 마디로 대부분 보존 |
| 2 | `core/game` | `core/application/game`(GameManager) + `presentation/app`(Main·SceneManager) | 흐름 규칙과 씬 교체를 분리 |
| 3 | `core/player` | `presentation/explore`(PlayerController) + `presentation/characters`(CharacterRig) | PlayerController는 `CharacterBody3D`(Node·물리) → presentation. 퍼즐 결과는 domain(BoardSimulation)이 결정하므로 core에 물리 코드가 있을 필요가 없다(D-005) |
| 4 | `core/coding` | `core/domain/coding`(모델·검증·VM) + `core/application/coding`(실행 제어·디버거·디스패처) + `presentation/editor`(BlockEditor) | 원문 §4.1 B "블록 UI·실행 엔진·3D 캐릭터 분리" |
| 5 | `core/world`, `core/stage`, `core/module`, `core/save`, `core/localization` | 각 계층에 나눠 배치 | 순수 규칙 / 유스케이스 / I/O 분리 |
| 6 | `core/resource` | `core/infrastructure/resource` | 엔진 ResourceLoader 의존 |
| 7 | `core/event` | `core/application/event` | 이벤트 버스는 유스케이스 계층의 알림 수단 |
| 8 | (없음) | `core/domain/board` | 보드 시뮬레이션·메커닉 레지스트리(D-005, D-008)의 자리 |
| 9 | (없음) | `core/data/` | Core 소유 데이터(블록·메커닉·진행 표·자산 키·모듈 스크립트 규칙·표현 값 목록) — 데이터 중심 설계 |
| 10 | `presentation/{ui,menus,editor,hud,effects}` | + `app`, `characters`, `explore`, `puzzle`, `camera`, `input`, `audio`, `procedural` | 원문 Core 컴포넌트 중 Node인 것(SceneManager·CameraController·InputManager·AudioManager·PlayerController)과 D-004·D-014 요소의 자리 |
| 11 | `modules/<id>/{manifest.json, world.json, stages, scenes, assets}` | + `locales/`, + (선택·builtin) `scripts/` | D-012 모듈별 번역 / D-008 개정 Optional Scripts(원문 §4.1-C)의 자리 |
| 12 | (없음) | `addons/` | 테스트 프레임워크(ADR-0002) — Godot 플러그인 관례 위치 |
| 13 | `assets/{characters,environments,animations,audio,materials,fonts}` | + `ui/`, `THIRD_PARTY.md` | 블록 아이콘·UI 텍스처, D-013 대장 |
| 14 | `tests/{unit,integration,module,performance}` | + `scenario/`, `ui/`, `support/`, `fixtures/`, `manual/` | 흐름 시나리오·화면 테스트·가짜 포트·고정 견본·수동 확인 씬(TEST_PLAN) |
| 15 | `tools/{module_validator,development}` | + `ci/` | 시간 제한·표식 판정 감싸기 스크립트(G-7) |
| 16 | `docs/{architecture,adr,game-design,coding-system,module-system,release}` | + `quality/`, `phase-reports/`, `reference/`, `_shared/` | Queen이 만든 실제 구조(BRIEF §6) |
| 17 | `build/{windows,linux,macos}` | 같음 + `.gdignore` | D-002 |
| 18 | (없음) | `presentation/module_hooks/`, `presentation/hook_host/` | Script Hook API와 호출 측(§5.12) — 모듈 스크립트가 볼 수 있는 유일한 Core 표면 |

---

## 11. 플랫폼 종속 코드 격리(원문 §16-15) · 보안(원문 §7)

### 11.1 플랫폼 격리

- **결정 기록 = ADR-0025**(v0.4). OS를 묻는 코드(`OS.get_name()`, `OS.has_feature("windows")`, 경로 구분자, 창 모드·화면 배율 차이)는 **`core/infrastructure/platform/` 안에만** 둔다. 나머지는 `PlatformPort`(§5.8)만 본다. 계층 검사 **R-16**이 다른 곳의 OS 질의 식별자(§2.3 표)를 잡는다(presentation은 `OS.is_debug_build()`만 허용) — REQ-PLAT-010 "지정 위치 밖 0건"의 판정 수단.
- 저장 위치: `project.godot`에 `application/config/use_custom_user_dir=true`, `custom_user_dir_name="BoKo"` → Windows `%APPDATA%\BoKo`, macOS `~/Library/Application Support/BoKo`, Linux `~/.local/share/BoKo`(Godot 문서 기준 — Phase 1에서 세 OS 실측).
- 파일 이름·경로: 모두 소문자·ASCII·`_`(DATA_MODEL ID 규칙) → 대소문자를 구분하지 않는 파일 시스템(Windows·macOS 기본)과 구분하는 시스템(Linux) 사이 차이를 없앤다. 모듈 검증기가 "같은 디렉터리 안에 대소문자만 다른 파일"을 오류로 잡는다.
- 원자적 저장의 rename 의미 차이(G-8, Windows 미확인)는 FileSaveStorage 한 곳에서 처리(ADR-0007).
- 키 입력: macOS Cmd·Windows Ctrl 차이는 InputMap 이벤트의 `command_or_control_autoremap`으로 흡수(ADR-0026). 단축키 없이도 모든 기능을 마우스로 쓸 수 있다(D-016).
- 화면 배율(HiDPI): UI 배율 계산 입력은 창 물리 픽셀(`display/window/dpi/allow_hidpi=true`). Retina 등에서 실제 크기 보정이 필요한지는 `PlatformPort.get_screen_scale()` 실측 뒤 UI_UX_SPEC이 정한다(U-AR-16).
- 배포 패키지 형식·체크섬·설치 가이드 = ADR-0027(Phase 8).
- 렌더러: 세 OS 모두 Compatibility(D-001). 플랫폼별 렌더러 설정 덮어쓰기 금지.
- **외부 링크·브라우저·결제 없음(D-023)**: `PlatformPort`에 URL 열기 메서드를 두지 않는다. `OS.shell_open`·네트워크 클래스는 계층 검사 R-12로 전 계층에서 금지. 보호자용 정보(저장 위치 등)는 화면에 글로 보여 줄 뿐 링크를 열지 않는다.
- **새 버전 확인 · 바꾸기(0.6.0 — ADR-0033)**: `UpdateService`(application) → `UpdatePort` ← `WebUpdateAdapter`(infrastructure/platform/update — 배포판에서만 조립). 서명된 목록만 믿는다. 바꾸기 일(`UpdateFinishJob`)은 새 실행 파일이 `App.boot` 맨 앞에서 게임 대신 돌리고, 잠금(LK-1)이 풀린 뒤에만 파일 이름을 바꾼다. 저장 · 설정은 읽지도 쓰지도 않는다.

### 11.2 보안 — 모듈 스크립트 비실행과의 연결 (D-008)

| 방어선 | 어디서 | 내용 |
|---|---|---|
| 1. 파일 종류 | ModuleValidator + 계층 검사 R-9 | 허용·금지 목록 정본 = **MODULE_SYSTEM §2.1**(D-033). 요지: `.gd`는 builtin 모듈의 `scripts/` 안 선언된 것만. `.cs`·`.gdextension`·네이티브 라이브러리·실행 파일·`.pck`·`.zip`·`.gdc`·**셰이더(`.gdshader` 등)** → 오류, **폰트**는 모듈에 두지 않음(Core 폰트, D-013). external 모듈은 `.gd` 하나라도 있으면 오류이며 **로드하지 않는다** |
| 2. 씬 안 스크립트 **와 실행 가능한 데이터** | ModuleValidator(`SceneTextScanner`) + `ModuleProbePort`(FULL·월드 진입) + 계층 검사 R-7 + CI 사전 검사 | 모듈 씬·리소스가 `Script`/`GDScript` 리소스를 참조하면 오류(builtin도 — D-030 "씬은 데이터", 동작은 훅으로만). **v0.5(D-030 개정·QD-14)**: 스크립트가 없어도 AnimationPlayer method 트랙·AnimationTree `advance_expression`(Expression)이 씬 밖 `/root/…` 메서드를 부른다(R3 실측, MODULE_SYSTEM E-12) → method 트랙·Expression 속성·`[connection]`·씬 루트 밖 `NodePath`·허용 목록 밖 노드/리소스 타입도 오류(허용 목록 정본 MODULE_SYSTEM §3.6.2a, 코드 `SECURITY_SCENE_*` 6종). 검사는 **인스턴스화 전에**: 텍스트(부팅 B*·CI), 바이너리 builtin은 로드 후 `SceneState`·`Animation` API(로드만으로는 트랙·식이 돌지 않음 — E-13), 월드 진입 때 인스턴스화 직전 재확인(§7.4 S5). 이유는 **실측**: 씬·스크립트는 `load()`만 해도 `_static_init` 등 코드가 실행되고(BRIEF §8 B2, MODULE_SYSTEM E-1~E-3), 인스턴스화되면 트랙·식이 돈다(E-12). external은 텍스트 규칙 전부를 통과하기 전에는 로드하지 않고 바이너리 씬·리소스는 거부. **v0.6(AR3-101·102)**: 의존·인스턴스 대상은 **uid를 먼저 푼 실제 파일**로 판정하고(`ext_resource`의 uid가 path보다 우선 — G-14), uid ≠ path·풀 수 없는 uid = `SECURITY_SCENE_UID_MISMATCH`(부팅 B, 로드 없음), FULL·월드 진입 검사는 인스턴스된 하위 씬·가져온 `.glb`까지 **재귀**(MODULE_SYSTEM §3.6.2 ①·④·⑤). 계층 검사는 같은 경로를 R-1·R-7로 한 번 더(§2.4 알고리즘 2·4) |
| 3. Optional Scripts 조건 | ModuleValidator(부팅: 텍스트만) + CI(FULL: `ModuleProbePort`) + ModuleScriptLoader(첫 생성) | DATA_MODEL §9.5 S-1~S-9: builtin · manifest `scripts` 선언 · `scripts/` 안 · 정적 검사(§5.12.3, `static` 금지로 로드 부작용 0) · Core 훅 상속 · `is_abstract()`/`can_instantiate()` 검사(로드 필요 → 부팅에서는 하지 않음) · 훅 메서드만 호출 · 파사드만 전달 · 런타임 오류·500 ms 초과 시 훅 끄기 |
| 3b. 데이터 안 코드 문자열 | 계층 검사 R-15 | 모듈 처리 코드에서 `Expression`·`str_to_var`·객체 복원 금지 — JSON 값은 값으로만(REQ-MOD-043) |
| 3a. 샌드박스 부재 한계 | 리뷰 | GDScript에는 샌드박스가 없다. 정적 검사는 실수를 막지만 의도적 우회는 완전히 못 막는다 → builtin 신뢰는 출처·코드 리뷰로 보장(ADR-0006). external 스크립트는 실행하지 않는다 |
| 4. 경로 탈출 | AssetRef 규칙(DATA_MODEL §1.6) | `..`·절대 경로·다른 모듈 경로 금지 |
| 5. 자원 고갈 | 크기 한도(DATA_MODEL §1.5 — 파일 수 4,096·JSON 깊이 64 포함), 실행 한도(DATA_MODEL §7.11), 파사드 사용량 상한(§5.12) | 큰 파일·큰 보드·긴 프로그램·훅의 도배 거부 |
| 6. 허용된 인터페이스만 | 마커 규약(DATA_MODEL §8.2.2), 메커닉 ID 참조, 씬 허용 목록(MODULE_SYSTEM §3.6.2a) | 모듈 → Core 연결은 데이터 키뿐. **씬 트리 경로(`/root/App` 등)로 Core에 닿는 길은 방어선 2의 경로 규칙이 막는다**(v0.5 — v0.4까지는 "스크립트가 없으면 닿지 못한다"고 가정했으나 E-12가 깼다) |
| 7. 격리 | ModuleService | 검증 실패 모듈은 등록 안 함, 다른 모듈·게임 계속(원문 §7) |
| 8. 신뢰 상승 금지 | manifest `trust_level` | external 출처가 builtin 선언 시 오류 |

---

## 12. 버전 관리 (D-022)

| 대상 | 형식 | 정본 위치 | 올리는 규칙 |
|---|---|---|---|
| Core | semver `MAJOR.MINOR.PATCH` (Phase 1 시작 `0.1.0`) | `core/domain/common/core_info.gd`의 `const CORE_VERSION`과 `project.godot` `application/config/version` — **둘이 같은지 테스트로 확인** | MAJOR: 모듈 데이터 호환이 깨짐(1.0 이후) / MINOR: 블록·메커닉·목표 종류 추가 등 하위 호환 기능 / PATCH: 버그 수정 |
| 모듈 | semver `module_version` | manifest | 모듈 작성자 |
| 데이터 형식 | 문서 종류별 정수 `schema_version` | 각 JSON + `CoreInfo.SUPPORTED_SCHEMAS` | 형식을 깨는 변경 시(DATA_MODEL §12.5 M-1) |

```gdscript
# core/domain/common/core_info.gd
class_name CoreInfo
extends RefCounted
const CORE_VERSION := "0.1.0"
## 문서 종류별 읽을 수 있는 [최소, 최대] schema_version
const SUPPORTED_SCHEMAS: Dictionary = {
	"boko.manifest": [1, 1], "boko.world": [1, 1], "boko.stage": [1, 1], "boko.program": [1, 1],
	"boko.locale": [1, 1], "boko.blocks": [1, 1], "boko.mechanics": [1, 1], "boko.progression": [1, 1],
	"boko.learning": [1, 1], "boko.asset_keys": [1, 1], "boko.save": [1, 1], "boko.settings": [1, 1],
	"boko.module_report": [1, 1], "boko.module_script_rules": [1, 1], "boko.presets": [1, 1],
	"boko.instance_lock": [1, 1],   # v0.5 — 단일 인스턴스 잠금(§5.8 LK)
}
```

모듈 호환성 판정은 DATA_MODEL §9.3(0.x 동안 `C ≥ M`, 1.0부터 MAJOR 일치 추가 + schema_version 범위). 저장 파일은 `schema_version`만 본다(Core 버전은 진단용 기록).

### 12.1 프로젝트 고정 설정 · 제품 이름 (v0.4 — REQ-BRAND-001·002, REQ-PLAT-004~006·009·901)

`project.godot`에서 아래 값은 고정이며 PS-T(TEST_PLAN §3.10)·`tools/ci/check_brand.sh`가 매 CI에서 확인한다. 바꾸려면 해당 ADR 개정이 먼저다.

| 설정 | 값 | 근거 | 검사 |
|---|---|---|---|
| `application/config/name` | `BoKo – Coding Adventure`(창 제목도 이 값 — 문자열은 Core 카탈로그 `core.brand.product_name`과 같게) | 원문 §1, REQ-BRAND-001 | PS-T(이름) |
| `application/config/version` | `CoreInfo.CORE_VERSION`과 같음 | §12, D-022 | PS-T05 |
| 엔진 | Godot **4.7.2-stable** 고정, `config/features = ["4.7"]` | D-001, ADR-0001(확정 버전·공식 출처·확인 날짜 — REQ-PLAT-009) | PS-T01 |
| 언어 | GDScript만(`.cs`·`.gdextension`·네이티브 라이브러리 0 — 계층 검사 R-9), 정적 타입 경고 → 오류(`debug/gdscript/warnings/untyped_declaration=2` 등) | REQ-PLAT-005·901 | PS-T04, LC-T09 |
| 렌더러 | `rendering/renderer/rendering_method = gl_compatibility`(+ `.mobile`), 플랫폼별 덮어쓰기 0 | REQ-PLAT-006, D-001 | PS-T02 |
| 저장 위치 | `use_custom_user_dir = true`, `custom_user_dir_name = "BoKo"` | ADR-0025 결정 4 | PS-T09 |
| HiDPI | `display/window/dpi/allow_hidpi = true` | ADR-0025 결정 7 | PS-T(추가 요청) |
| 엔진 파일 로그 | `debug/file_logging/enable_file_logging = false` **그리고** `debug/file_logging/enable_file_logging.pc = false`(v0.6 — 둘째를 빼면 데스크톱에서 계속 쓴다, G-16) | §8, §5.8 LK-5(두 번째 인스턴스 `user://` 쓰기 0), ARCH_REVIEW AR3-104 | PS-T15 |
| Autoload | `App` 하나 | D-029 | PS-T06 |
| 최소 창 크기 | 1280×720 — Godot 4.7.2 ProjectSettings에는 최소 창 크기 항목이 없어(`--doctool` 확인) `App._ready()`가 `get_window().min_size`로 적용한다(I/O 없음 — §4.1, v0.9 P1-A 실측) | D-017 | 창 모드 확인(W1) |
| 입력 | 액션 목록 = ADR-0026 표, 게임패드 이벤트 0 | ADR-0026 결정 7 | PS-T(추가 요청) |
| 3D 물리 층 이름(v0.9.4 — Queen Q-B2, P2-D) | `[layer_names]` `3d_physics/layer_1..4` = `World` · `Player` · `NPC` · `Interact`, `layer_5` = `Boundary`(섬 가장자리), `layer_6` = `Camera`(Core 0.5.0 — 카메라만 막는 것) — 편집기 표시용(동작 무관). 값은 `PlayerTuning.LAYER_WORLD`·`LAYER_PLAYER`·`LAYER_NPC`·`LAYER_INTERACT`·`LAYER_BOUNDARY`·`LAYER_CAMERA`(1 ~ 6)와 같다 | P2-B Q-B2 | `tests/unit/presentation/audio/test_audio_manager.gd`(ID 없는 대조 — 층 이름 = 상수) |
| 가칭 폐기 | 코드·데이터·빌드 메타데이터·문서에서 `genesis`(대소문자 무시) 0건 — 허용 = `docs/_shared/ORIGINAL_SPEC.md`·`docs/PRD.md`의 폐기 안내 | REQ-BRAND-002 | `tools/ci/check_brand.sh`(`grep -ri genesis`, 허용 목록 제외) — TEST_PLAN 케이스 추가 요청 |
| 외부 서비스 | `addons/`에는 테스트 프레임워크만. 새 외부 의존(애드온·라이브러리·SDK)은 ADR로만, 네트워크·텔레메트리·광고·결제 SDK 0 | REQ-PLAT-012, REQ-SAFE-901·902, D-023 | PS-T08(대장), 리뷰 |

---

## 13. Phase별 구현 순서 (원문 §13) — 각 Phase가 만드는 계층·컴포넌트

| Phase | 만드는 것(계층) | 이 Phase의 아키텍처 확인 |
|---|---|---|
| **1 Core Foundation** | **계약 = §5.14(매니저 7개 + EventManager·SettingsService·CoreDataPort 공개 API) — 병렬 구현 전 확정본(REQ-PROC-019, §13.1)**. domain/common(Result·SemVer·CoreInfo), domain/save(SaveData·Migrator), domain/module(Manifest·WorldDefinition·Registry 골격), application 포트 전부 + GameManager·WorldManager·StageManager(골격)·SaveManager·SettingsService·LocalizationManager·ModuleService/Validator(manifest·world 수준)·EventManager, infrastructure 전부(FileSaveStorage·ResModuleSource·GodotTranslationAdapter·ResourceManager·Platform·Clock·Log·CoreDataLoader), presentation/app(App·Main·SceneManager·CompositionRoot)·UIManager·Main Menu·Settings 최소, **계층 검사기·테스트 실행 감싸기**, 단일 인스턴스 잠금(§5.8 LK)·SaveManager 지문 대조(SM-7·8), **P1 타입 스텁**(아래 §13.0) | 원문 게이트(실행·씬 전환·저장/불러오기·다국어 전환·자동 테스트) + 계층 검사 PASS |
| **2 3D Character Adventure** | presentation/characters(CharacterRig·ProceduralBokoRig·RigFactory), procedural, explore(PlayerController·WorldHubController·NpcView·InteractionArea), camera, input, audio(기본), 시험용 허브 씬, 성능 측정 오버레이 | 리그 교체 시험(가짜 리그로 바꿔도 PlayerController 무변경), 성능 측정 기록 |
| **3 Coding Engine** | domain/coding 전부(BlockDefinition·Registry·ProgramModel·Validator·Interpreter), domain/board 전부(BoardSimulation·MechanicRegistry·TimedPlatformRule — **BRIEF §5 메커닉 18종 전부, 전역 `tick`·`timed_platform` 포함**), domain/stage(StageEvaluator·AttemptFacts·실제 StageResult — **StarRater는 시그니처만**, 별 계산·ST-T = P4: v0.9.5 Queen D-056 C-6, 요구 축소 아님 — ST-T의 Phase는 원래 P4), application/coding(ExecutionController(즉시 실행 포함 — C-3)·Debugger·Dispatcher·HeadlessRunner·InstantPresenter·VirtualClock), presentation/editor(BlockEditor·CodingEditorScreen의 SubViewport 3D 호스트 BoardFrame — D-037·C-8), presentation/puzzle(BoardPresenter·Adapter·ActorView), `blocks.json`(**BRIEF §4 블록 L1~L5 30종 전부**) | 원문 게이트 + 세대 취소 테스트 + 기준 해답 headless 실행 + 첫 주 SubViewport A/B 측정(ADR-0020) |
| **4 First Playable World** | `modules/adventure_island` 전체, World Selection·Stage Selection·Mission Panel·Reward Screen·첫 실행·탐험 HUD·대화·컷신 자막, MissionService·ProgressionService·StageOutcomeService(§5.14.10), domain/progression(RewardCalculator·RewardInput·Unlock·XpTable — 꾸미기·업적은 정의 파싱·모듈 정의분 지급 기록까지, Core 카탈로그·상점·장착은 P6 — Q-P4-10), 진행 저장, **Script Hook 기반 3종 전부**(`module_hooks` 추상·파사드·`hook_host`·ModuleScriptLoader·정적 검사·견본 모듈 시험) + W1 **cutscene 실사용**(오프닝) — `hub_presentation`은 견본 모듈로만, `npc_dialogue` 실사용은 P6(v0.9.11 Q-P4-6), **튜토리얼 진행**(`tutorial[]`·`advance_on`)·코치 마크·새 블록 카드·한 단계 첫 코치 말풍선(Q-P4-5), **모듈 검증 CLI·FULL 프로필·StageSolutionChecker·보안 G10**(`judge_ci.py`가 P4부터 필수 — Q-P4-7) | 처음부터 끝까지 플레이 + 통합 테스트 |
| **5 World Module Expansion** | **먼저 Core 0.2.0**(v0.9.15 — 사용자 D-094 · Queen D-095, 이름 목록 = MODULE_SYSTEM §10.3 동결 규칙 1: 새 자산 키 38 — GAME_DESIGN §9.8 · NPC 액세서리·월드 모자 · 월드 완료(엔딩) 흐름 — GM-8 · 힌트 2·3단계 표시 · 함께 풀기 · 선택 필드 `hidden_when`·`solve_together`·`completion.finale`과 `fog_radius` 그리기 · JSON Schema 내보내기) → 통합 수정 → 0.2.0 → **동결**, 그 뒤 `modules/robo_factory`, `mystery_forest`, `space_adventure` — **데이터만**. 4모듈 세트 검증(`--all`·`validate_set`)·모듈 CLI 자체 시험(CLI·FULL 프로필 자체는 P4 — v0.9.11 Q-P4-7), 모듈 독립성 테스트(모듈 추가·삭제 시 다른 월드 영향 없음), 플러그 리허설(5번째 예제 모듈 `sky_garden`을 꽂고 빼기 — MODULE_SYSTEM §10) | **Core 무수정 = MODULE_SYSTEM §10.3 G-1 정의**(원문 "Core 코드 변경 필요 없음 검증" — v0.9.15 Queen D-095 E-11: 옛 "Core 디렉터리 diff = 0"을 이 정의로 맞춤 — 새 모듈 폴더 밖은 `tests/`·`tools/`·`docs/`까지 전부 위반) — `tools/ci/check_core_untouched.sh`가 콘텐츠 추가 병합마다 `M^1 M^2`로 판정(G-1), 병합된 모듈을 고치는 PR은 `--modify`(G-1′). **동결 규칙**: 0.2.0 뒤 `core/ presentation/ localization/ assets/ addons/ project.godot` 변경 = Core PATCH로 보고(숨기지 않음), `tests/ tools/ docs/` = 검증 확장으로 허용하되 보고서에 전부 나열(MODULE_SYSTEM §10.3). 그래서 W2~W4 메커닉·블록은 Phase 3에서 이미 구현돼 있어야 한다. **경계**(v0.5, AR3-006 — §1.2 O 행): 이 판정은 기존 규칙 어휘 안의 월드에 대한 것이다. 새 메커닉·블록이 필요한 월드는 먼저 Core MINOR 릴리스(별도 PR — 이 검사의 대상이 아님) 뒤 데이터만의 모듈 PR로 나눈다(OD-33 **승인** — D-039. P5 적용 D-094: 아트 자산 키·엔딩·힌트 화면까지 Core 0.2.0으로 먼저) |
| **6 Progression & Polish** | 업적·꾸미기(Character Status — Core 카탈로그·상점·장착·업적 토스트, Q-P4-10)·사운드·애니메이션 다듬기·튜토리얼 다시 보기·연출 다듬기(진행·코치 마크는 P4 — v0.9.11 Q-P4-5)·힌트 UI·Learning Guide·보호자 공간(Q-P4-4)·UI 개선, NPC 대화 연출 훅 실사용·나머지 컷신(오프닝은 P4 — Q-P4-6). **v0.9.17(P6 단계 0 — Queen D-111)**: 계약 = §5.8.1 SpeechPort · §5.14.10 P6 API·PS-5~PS-8 · §5.15 AudioManager P6 · UIManager 새 화면 4 · DATA_MODEL §8.2.2 `hub.collectibles`·§11·§12.3 · GAME_DESIGN §9.9 자산 키. 순서 = **Core 0.3.0 MINOR 한 번**(Core 일 전부 → 통합 → `0.3.0` 태그) → 그 뒤 모듈 G-1′ 네 번(바람방울 자리·`theme.music`·`minimum_core_version` 0.3.0 — MODULE_SYSTEM §10.3 "Phase 6" 줄). 태그 뒤 Core를 고치면 0.3.x PATCH로 보고 | 전체 흐름·저장·예외 상황 검증(REQ-PROC-161~164 — TEST_PLAN §6.2) |
| **7 Optimization & QA** | ResourceManager 범위 조정, MultiMesh·LOD·그림자 설정, 장시간 실행 | 측정 결과 보고(원문 §10) |
| **8 Build & Release** | 내보내기 프리셋 3종, 플랫폼 어댑터 실측 보정(저장 경로·rename·HiDPI — 고치는 곳은 `core/infrastructure/platform/`뿐, ADR-0025), 배포 패키지·체크섬·설치 가이드(ADR-0027), 릴리스 문서에 원문 §17 최종 목표 12개 판정·증거(REQ-BRAND-018, PRD 부록 D) | 세 OS 실행 테스트(기기가 없으면 판정 불가 — ADR-0023) |


### 13.0 P1 타입 스텁 목록 (v0.5, ARCH_REVIEW AR3-016)

정적 타입 GDScript는 시그니처에 나온 클래스가 있어야 파싱된다. §5.14의 Phase 1 계약은 P3·P4에 구현될 타입을 이름으로 쓰므로, Phase 1은 아래 클래스를 **스텁**으로 만든다: `class_name`·`extends`·§5의 필드와 메서드 시그니처만 두고 본문은 `Result.failure(&"not_implemented")`·빈 값·`null`(§5.14.0 "Phase 열" 규칙). 스텁은 **제품 코드 위치**(`core/**`)에 두며 Mock이 아니다 — Phase 보고서 "미구현(스텁)" 표에 이 목록을 그대로 올린다(원문 §16-5·§16-6, REQ-PROC-026). 추상 포트는 스텁이 아니라 P1에 완성한다(`@abstract`만 있으면 된다).

| 시그니처에 나오는 곳 | 스텁 클래스(계층 · 실제 구현 Phase) |
|---|---|
| StageManager·StageSession(§5.14.5) | `StageDefinition`(domain/stage · P1은 필드·`from_dict`만 실제 — 스테이지 카드·잠금 판정에 필요), `PaletteSpec`·`ExecutionLimits`·`HintDefinition`(domain/stage·coding · P3 — 파일 위치 정본 DATA_MODEL §14), `ProgramModel`(domain/coding · P3 — P1은 `to_dict()`/`from_dict()`만 실제: 초안 왕복), `BoardSimulation`(domain/board · P3), `ProgramWorldPort`·`CommandPresenterPort`(포트 — P1 완성), `RunOptions`·`ExecutionController`·`ExecutionDebugger`·`CommandDispatcher`(application/coding · P3), `RunReport`(domain/coding · P3), `StageResult`(domain/stage · P4), `RewardGrant`(domain/progression · P4), `AttemptInfo`(application/stage · P1 실제 — 필드만) |
| GameManager(§5.14.2) | `MissionService`·`ProgressionService`(application · P4 — §5.14.1 아래 줄), `StageResult`·`RewardGrant`(위와 같음) |
| WorldManager(§5.14.4) | `WorldCard`·`UnlockStatus`(application/world·domain/progression · P1 골격 실제·P4 확장), `RegisteredWorld`·`ModuleRecord`·`ModuleIssue`(P1 실제 — manifest·world 수준) |
| AppServices(§4.2) | `BlockRegistry`·`MechanicRegistry`(domain · P1은 빈 레지스트리 + CoreDataLoader 읽기, 의미는 P3), `MissionService`·`ProgressionService`(위). **P1 범위(v0.9)**: BlockRegistry = `_init(core_version: SemVer)`·`register_catalog`·`freeze`·`is_frozen`·`has_block`(CODING_ENGINE §2 중 BlockDefinition·PaletteItem이 필요 없는 부분), MechanicRegistry = `freeze`·`is_frozen`, ExecutionDebugger·MissionService·ProgressionService = 클래스만(공개 API는 P3·P4 문서가 정한다) |
| 포트 시그니처(§5.2·§5.3·§5.11) | (v0.9 — 표 누락 보충) `Command`·`SenseResult`·`FailureInfo`·`ValidationIssue`(domain/coding · P3), `CommandOutcome`·`BoardSnapshot`·`SimulationEvent`(domain/board · P3), `GoalStatus`(domain/stage · P3), `UnlockCondition`(domain/progression · P4) — 필드만(DATA_MODEL §10·§14), 포트를 P1에 완성하려고 둔 값 타입 |
| Script Hook(§5.12) | P4 전까지 만들지 않는다 — P1 시그니처에 나오지 않는다 |

- 초안 API는 `Dictionary`(`boko.program`)로 주고받아(§5.14.7 v0.5) SaveManager가 `ProgramModel`·`BlockRegistry`를 몰라도 된다 — P1 저장 왕복 테스트(IT-SL)는 ProgramModel 스텁 없이도 돈다.
- 스텁이 실제 구현으로 바뀌어도 시그니처는 바뀌지 않는다(바꾸면 §13.2 AD-4 — 계약 변경).
- (v0.9, Phase 1 병합 기록) 단계 1 병렬 작업 동안 P1-A는 위 표 밖에도 서로의 시그니처에 나오는 서비스·값 객체(EventManager·LocalizationManager·SaveManager·SaveLoadResult·ProgressView·ModuleLoadReport·ModuleManifest·WorldDefinition)의 **골격**(본문 `not_implemented`)을 먼저 두었다 — 구현 작업자가 이어받아 병합 때 실제 구현이 됐다. 스텁에서 쓰지 않는 인수 이름 앞의 `_`는 경고 억제일 뿐 호출 호환은 같다.

### 13.1 계약 우선 — 병렬 구현 전 확정 기록 (원문 §15, REQ-PROC-019)

| Phase | 병렬 작업 전에 확정할 계약 | 정본 위치 | 확정 기록 |
|---|---|---|---|
| 1 | 매니저 7개 + EventManager·SettingsService·CoreDataPort 공개 API, 포트 §5.1~§5.10, GameManager 전이표, 전환 절차, P1 타입 스텁(§13.0) | §5.14 · §5.1~§5.10 · §7.4 · §13.0 | 이 문서 v0.5 + Phase 0 승인 기록. Phase 1 착수 보고서에 "계약 = ARCHITECTURE v0.5 §5.14" 한 줄 |
| 2 | PlayerController·CameraController·InputManager·AudioManager·CharacterRig | §5.15 · §9 · ADR-0026 | Phase 2 착수 보고서 |
| 3 | 실행 엔진(§5.2·§5.3·§5.11), 블록 데이터(DATA_MODEL §4) | §5.11 · CODING_ENGINE | Phase 3 착수 보고서 · v0.9.5 Queen D-056(`docs/phase-reports/PHASE3_PLAN.md` 부록 C·"단계 0 계약 목록" — 즉시 실행 §5.11·T7 시험 씬 §5.14.2·AttemptFacts §5.14.5·HeadlessRunner 생성자·BoardFrame/BoardView §7.2 + 시그니처 스텁) |
| 4~6 | Script Hook·파사드(§5.12), 모듈 API(MODULE_SYSTEM §5) | §5.12 · MODULE_SYSTEM | 각 Phase 착수 보고서 · **P4 = v0.9.11 Queen D-074**(`docs/phase-reports/PHASE4_PLAN.md` 부록 C·"단계 0 — 계약 목록" — §5.14.10 P4 서비스 API·StageOutcomeService · §6.5 `RewardInput` · §5.12 HookHost·ModuleScriptLoader·화면 스텁 · ModuleValidator 생성자 = MODULE_SYSTEM §5.2(AD-4 — P1 5인수 꼴을 정본에 맞춤) + 시그니처 스텁) · **P5 = v0.9.15 Queen D-095**(`docs/phase-reports/PHASE5_PLAN.md` 부록 C·"단계 0 — 계약 목록" — §5.14.2 GM-8·T6c 월드 완료 흐름 · §7.2 P5 화면 보조 이름 · DATA_MODEL v0.7.11 선택 필드·RewardGrant `world_completed` · MODULE_SYSTEM v0.7.10 G-1′·동결 규칙·MT-165 + 시그니처 스텁) |

- 병렬 구현 중 계약을 바꿔야 하면: 작업을 멈추고 → 이 문서(또는 정본 문서)와 관련 ADR 개정 줄을 먼저 고치고 → 영향받는 작업자에게 알린 뒤 이어 간다. 한 파일은 한 작업자만 고친다(원문 §15, REQ-PROC-018 — 담당 표는 Phase 보고서).

### 13.2 설계 문서 · ADR 유지 규칙 (원문 §16-3·§16-4, REQ-PROC-013·023·024)

| # | 규칙 |
|---|---|
| AD-1 | **주요 기술 결정 = ADR.** BRIEF D-번호 중 기술 결정, 이 문서의 구조 결정(계층·씬 수명·플랫폼 격리·입력·오류 처리·배포 등)은 모두 ADR을 가진다(아래 대조표). 제품·문서 규칙(D-003 문서 언어, D-024 REQ ID 형식, D-035 문구 톤)은 문서 근거(BRIEF·UI_UX_SPEC)로 충분하다 |
| AD-2 | ADR 상태 = `Proposed`(Phase 0 작성) → `Accepted`(Phase 0 승인) → `Superseded by ADR-NNNN`(결정을 뒤집는 새 ADR이 생김 — 옛 ADR은 지우지 않고 상태 줄만 바꾼다) / `Deprecated`(더는 쓰지 않음, 대체 없음) |
| AD-3 | 결정을 **유지**하며 범위·이름·값을 보충하면 그 ADR 끝 "개정 이력"에 `개정(날짜, 계기 — 결정 유지)` 줄. 결정을 **뒤집으면** 새 ADR을 쓰고 옛 ADR을 `Superseded`로 — 개정 줄로 뒤집지 않는다 |
| AD-4 | 구현이 설계와 달라지면 **같은 Phase 안에** 이 문서·DATA_MODEL·ADR을 고치고 변경 이력을 남긴다(REQ-PROC-023). Phase 품질 게이트 체크리스트에 "설계 문서·ADR이 구현과 일치" 항목을 둔다 |
| AD-5 | 대조 검사: D-번호·구조 결정 ↔ ADR 대조(아래 표)를 검토 스크립트(`docs/_shared/review/r2/adr_map.py` 계열)로 매 Phase 보고 때 돌려 누락 0(REQ-PROC-024) |
| AD-6 | 아키텍처 검토(Phase 0 게이트 ②, REQ-PROC-102): 작성자가 아닌 독립 검토자가 계층·의존 방향·SOLID·테스트 가능성·확장성(Core 무수정)·성능·보안·플랫폼 격리·리스크 체크리스트로 이 문서·DATA_MODEL·ADR을 판단 검토하고 `docs/_shared/review/` 아래 ARCH_REVIEW.md(Queen이 R3 검토 때 만든다)에 기록(Queen QD-6) |

**결정 ↔ ADR 대조표**(v0.4):

| 결정 | ADR | 결정 | ADR |
|---|---|---|---|
| D-001 엔진·렌더러 | 0001 | D-020 스테이지 수 | 0019 |
| D-002 저장소 루트 | 0011 | D-021 기준 해답·par | 0018, 0021 |
| D-003 문서 언어 | (문서 규칙 — BRIEF §7) | D-022 버전 | 0007, 0016 |
| D-004 두 모드·같은 리그 | 0004, 0010 | D-023 네트워크·외부 링크 없음 | 0006, 0025(포트에 열기 없음) |
| D-005 시뮬레이션 우선 | 0004 | D-024 REQ ID | (문서 규칙 — PRD §0.2) |
| D-006 AST | 0005 | D-025 좌표 | 0012 |
| D-007 스택 VM | 0005, 0013 | D-026 실패 압박 완화 | 0018 |
| D-008 데이터 우선·Script Hook | 0006 | D-027 repeat_forever | 0005, 0013 |
| D-009 모듈 발견·격리 | 0006, 0015 | D-028 기기 리스크·판정 값 | 0022, 0023 |
| D-010 테스트 프레임워크 | 0002 | D-029 Autoload `App` | 0009 |
| D-011 저장 | 0007 | D-030 씬 = 데이터 | 0006 |
| D-012 다국어 | 0008 | D-031 전역 틱·구름 발판 | 0012, 0004 |
| D-013 폰트·대장 | 0001, 0010 | D-032 경고 vs 종료 실패 | 0012(인용 보강 — CODING_ENGINE 담당) |
| D-014 절차적 로우폴리 | 0010 | D-033 모듈 자산 목록 | 0006, 0015 |
| D-015 참고 이미지 | 0010 | D-034 어휘 검사·번역 도메인 | 0015, 0017 |
| D-016 입력 | **0026** | D-035 문구 톤 | (제품 규칙 — UI_UX_SPEC §1.4, ADR-0008 인용) |
| D-017 해상도·배율 | 0020 | D-036 UI 배율 자동 | 0020 |
| D-018 방식 A·B 같은 엔진 | 0005 | D-037 퍼즐 SubViewport | 0020 |
| D-019 도전 스테이지 | 0019 | D-038 콘텐츠 기본안 | 0018, 0019(인용 보강 — GAME_DESIGN 담당) |
| 구조: 계층·의존 검사(§2) | 0003 | 구조: 씬·리소스 수명(§7) | **0024** |
| 구조: Composition Root·이벤트 버스(§4) | 0009 | 구조: 플랫폼 격리(§11.1) | **0025** |
| 구조: 실행 세대 번호(§6.4) | 0004 결정 5, 0013 | 구조: 오류 처리·로깅(§8) | **0028** |
| 구조: 디렉터리(§10) | 0011 | 구조: 배포 패키지(§10.2·§13 P8) | **0027** |

---

## 14. 어린이 관점 점검 (BRIEF §7-8)

| 아키텍처 결정 | 8~12세 아이가 겪는 것 |
|---|---|
| 시뮬레이션 우선 + FailureInfo(블록·칸·이유) | 실패하면 "어느 블록에서, 어디서, 왜"를 그림으로 본다 — 막연한 "틀렸어요"가 없다 |
| 실행 세대 번호 · 복사본 실행 | 중지·초기화를 아무 때나 눌러도 화면이 꼬이지 않는다. 연타해도 안전 |
| 프레임 예산 + 실행 한도 + 무한 반복 감지 | 무한 반복을 만들어도 게임이 멈추지 않는다. 같은 동작을 되풀이하면 몇 바퀴 안에 "보코가 같은 동작을 끝없이 되풀이하고 있어. 멈추는 방법이 필요해"(반말, D-035)와 함께 그 반복 블록이 반짝인다 |
| 퍼즐 3D가 자기 액자 안(D-037) + 자동 UI 배율(D-036) | 3D와 블록 영역이 절대 겹치지 않아 어디를 볼지 분명하고, 작은 노트북 화면에서도 버튼이 실제로 크다 |
| 구름 발판과 전역 틱(D-031) | "기다리기"가 쓸모 있는 블록이 된다 — 구름이 나올 박자를 보고 계획한다. 구름 위에서 꾸물대면 떨어지니(사라지면 떨어짐) 꼼수 없이 때를 맞춘다 |
| 모듈 격리 | 섬 하나에 문제가 있어도 게임은 켜지고 다른 섬은 그대로 |
| 실패 압박 완화(D-026) | 실패해도 코인·별·XP가 줄지 않고 몇 번이든 다시 할 수 있다. 실패 직후엔 정답 대신 원인 설명 → 힌트 1~3단계 |
| Reset / Restart 구분 | "처음 자리로"(Reset)와 "처음부터 다시 실행"(Restart)이 따로 있어 원하는 것을 바로 누른다. 블록은 지워지지 않는다 |
| Script Hook 실패 대체 | 섬 연출 스크립트가 고장 나도 그냥 기본 연출로 넘어가고, 컷신은 언제든 건너뛸 수 있다 |
| 원자적 저장 + 백업 + 손상 파일 보관 | 전원이 꺼져도 **직전에 저장된 별·꾸미기 이상은** 사라지지 않는다(v0.5 정확화 — 마지막 저장 뒤 몇 초의 변화는 잃을 수 있다) |
| 결과 확정 먼저, 연출 나중(QD-12) | 별을 딴 순간 바로 저장되므로, 축하 연출 중에 창을 닫거나 나가도 별·코인이 남는다 |
| 단일 인스턴스 잠금 + 쓰기 전 지문 대조(QD-13) | 아이콘을 두 번 눌러도 "보코가 이미 켜져 있어!"가 나오고 별이 서로 지워지지 않는다. 그래도 겹치면 이 창의 진행을 따로 보관하고 보호자에게 알린다 |
| 같은 CharacterRig | 탐험할 때와 코딩할 때 보코가 똑같이 생기고 똑같이 움직인다 |
| 키+인수 번역 | 언어를 바꾸면 모든 글자가 바로 바뀐다 |
| 초안 저장 | 쉬었다 와도 만들던 블록이 그대로 있다 |

---

## 15. 미결정 사항

| ID | 내용 | 기본안 | 결정 주체 |
|---|---|---|---|
| U-AR-01 | ~~테스트 프레임워크~~ → **해결**: GdUnit4 6.2.3 + V1~V7 판정(ADR-0002). 계층 검사·모듈 CLI도 같은 "시간 제한 + 표식" 방식 | — | A1(완료) |
| U-AR-02 | ~~퍼즐 화면 3D 배치~~ → **해결**: CodingEditorScreen BoardView 사각형의 SubViewport(`own_world_3d`) + TextureRect, 물리 해상도 직접 계산(D-037, ADR-0020, §7.2). 저사양에서 10% 이상 불리하면 재검토 | — | B4(완료) |
| U-AR-03 | Windows에서 `DirAccess.rename_absolute`가 기존 파일을 교체하는지 | 교체에 기대지 않는 절차(ADR-0007) | Phase 1 실측 |
| U-AR-04 | ~~내보내기 빌드에서 모듈 나열·JSON 포함~~ → **해결**: PCK·내보낸 앱에서 같게 동작, `.json`은 필터 없이도 포함, 나열은 `ResourceLoader.list_directory()`(TECH_SPIKE_REPORT §6) | — | A1(완료) |
| U-AR-05 | ~~모듈 씬 로드가 스크립트 정적 초기화를 실행하는지~~ → **해결(실측)**: 실행된다(MODULE_SYSTEM E-1~E-3, BRIEF §8 B2) → 부팅은 모듈 스크립트·스크립트 가능 씬을 로드하지 않고 텍스트 검사, S-5·S-6은 CI와 훅 첫 생성 때(§5.12.4·§11.2) | — | B2(완료) |
| U-AR-06 | 게임패드 | v1 범위 밖(D-016, OD-12 기본안) — 액션 기반이라 나중에 InputMap에 이벤트만 더하면 됨. v1은 기본 `ui_*`의 게임패드 이벤트를 지운다(ADR-0026 결정 7) | 사용자(OD-12) |
| U-AR-07 | 여러 저장 프로필 | **정함(2026-12-26, 0.6.0 — ADR-0031)**: 놀이 친구 여섯까지. `ProfileService`(application) · `SaveStoragePort.set_profile` · `StudioShelfPort.set_profile` · `GameManager.play_as`(T21 — MAIN_MENU에서만) · `SaveManager.reload` · `SettingsService.use_profile` · `StudioService.use_profile`. 진행을 메모리에 따로 드는 서비스를 새로 만들면 `ProfileService._switch`에 더한다 | 사용자 |
| U-AR-08 | CC0 에셋 팩 사용 | 미결정(D-014). CharacterRig·asset_keys로 어느 쪽이든 수용 | 사용자 |
| U-AR-09 | "즉시 실행"(블록 하나 바로 실행) | 같은 엔진(노드 1개 프로그램)으로 가능 — 제안(D-018) | 사용자 |
| U-AR-10 | Script Hook 종류(v1 3종: 허브 연출·컷신·NPC 대화 연출)와 파사드 메서드 목록 | §5.12 안 | B2·B3·사용자(PRD Q-05) |
| U-AR-11 | 람다 구독이 대상 해제 뒤에도 남는지 | 남는다고 보고 금지(§4.4) — **v0.9 해소: 남는다**(LK-T10 실측 3경우, D-044 D44-6). 남은 일 = 정적 규칙 채택 여부(Queen, 단계 3 뒤) | Phase 1 실측(완료) |
| U-AR-12 | ~~모듈 번역 TranslationDomain~~ → **해결**: 메인 도메인 + 출처별 `Translation`(D-034, MODULE_SYSTEM §7.3, 이 문서 §5.7) | — | B2(완료) |
| U-AR-13 | 저사양·Windows·Linux 실기기 없음(D-028) — 플랫폼 어댑터(저장 경로·rename) 실측 불가 | 교체에 기대지 않는 저장 절차, Phase 8 실측. 판정 불가는 통과가 아님(ADR-0023) | 사용자 |
| U-AR-14 | 퍼즐 SubViewport의 VRAM·프레임 비용, `own_world_3d`에서 Compatibility 조명·그림자·안개, 발밑 화살표 `no_depth_test` 동작 | **부분 해소**(v0.9.9 — Queen D-058 Q-C1, P3-C 스파이크 M4 실측 `docs/phase-reports/evidence/P3/spike_own_world_2026-12-07/`): `own_world_3d` 세계 분리·조명(그림자 패스 색 보정 포함)·안개는 SubViewport에서 정상. **그림자 거리 = max(품질 표 값, 보드 카메라 → 맞춤 상자 가장 먼 꼭짓점 + 2 m)**(정본 "퍼즐 20 m"이면 8×8 보드에서 카메라가 23.9 m라 그림자 0.19 % — 31 m면 1.80 %) · **퍼즐 SubViewport glow는 품질과 상관없이 끔**(high에서 순백 80.6 %) — 둘 다 `PuzzleStage.apply_quality`(§7.2). 남은 것: VRAM·프레임 비용 = PERFORMANCE_PLAN PT-AB(M4는 참고 — 기준 기기 측정은 사람 몫, D-064 Q-M3) · `no_depth_test`(UI_UX_SPEC U-UX-02) | VRAM·프레임 비용 = 기준 기기 실측(P7 전) |
| U-AR-16 | HiDPI(macOS Retina 등)에서 64 px 물리 버튼의 실제 크기(mm)가 작아지는 문제 — `PlatformPort.get_screen_scale()`을 UI 배율에 반영할지 | 반영하지 않음(D-036 공식 그대로), Phase 1 macOS M4 Retina 실측 뒤 UI_UX_SPEC이 결정(ADR-0025 결정 7) | Phase 1 실측·UI_UX_SPEC |
| U-AR-17 | 탐험 카메라 수동 회전 키 — GAME_DESIGN §4.1.3 "Q/E"가 상호작용 E와 겹침 | Q/R(ADR-0026 결정 4) — GAME_DESIGN 정렬 필요 | B3(GAME_DESIGN)·Queen |
| U-AR-18 (v0.5) | ~~StageManager가 의존 9개에 세션 수명·평가 파이프라인(ST-1)·힌트를 함께 맡는다(AR3-014)~~ → **해소(v0.9.11 — Queen D-074 Q-P4-1)**: 평가·보상·저장 사슬을 `StageOutcomeService`(application, §5.14.10)로 뗐다 — StageManager가 이미 받는 의존으로 만들고, 생성자·`stage_evaluated` 신호 불변 | — | Queen(완료) |
| U-AR-19 (v0.5) | **스크립트가 붙은 Core 씬**(`world_hub.tscn`·`puzzle_stage.tscn`·`TEST_SCENE`)을 백그라운드 스레드로 처음 로드·컴파일하는 경로(RM-4 `load_threaded_request`)의 안정성 — 4.7.2 미실측(AR3-018) | Phase 1 첫 주 실측 항목. 문제가 있으면 Core 씬은 `load_now`·부팅 뒤 `core` 범위 사전 로드, 스레드 로딩은 모듈 자산(스크립트 없음)만 | Phase 1 실측 |
| U-AR-20 (v0.5) | **값싼 확장 — v1.1 후보**(AR3-006 제안): 모듈이 기존 프리미티브(MechanicProps·InteractionRule·OnEnter·Collect·Link·Cycle)만 조합한 **파생 메커닉**(예: `lava` = `void` 성질 + 모듈 메시)과 같은 처리기·다른 기본값의 **블록 별칭**을 데이터로 선언, tile 메시를 모듈 자산으로 공급 — 검증기가 프리미티브 조합만 허용하면 결정성·보안을 지키며 5번째 월드 수요 일부가 Core 무수정이 된다 | **v1 범위 밖 — 별도 ADR로 검토**(결정 아님). v1 경계 = §1.2 O 행(OD-33) | 사용자(OD-33)·A2 |
| U-AR-21 (v0.5) | `FileAccess.flush()`가 디스크까지 내리는지(fsync)·전원 차단 시 rename만 반영되는 경우(AR3-012, G-13) | 보장 문구를 "직전 정상 저장 이상"으로(§5.4·§14). 읽기 검증이 빈 PRIMARY를 거르고 TEMP → BACKUP으로 내려간다. **v0.9: Phase 1 구현은 `flush()` 뒤 `close()`만**(P1-B) — 전원 차단 실험은 기기·사람이 필요해 하지 않았다 | Phase 1 실측 → **미실시**(기기·사람 필요). 다음 확인 시점은 Queen이 정한다(후보: P8 실기기 보정 — ADR-0025) |
| U-AR-22 (v0.6) | 창 모드(Compatibility 렌더러)에서 엔진이 스크립트 전에 `user://`에 쓰는 것 — 셰이더·파이프라인 캐시 등(headless 실측 G-16은 파일 0이었으나 렌더링이 없었다) — 과 두 인스턴스의 경합. 엔진 파일 로그를 끈 뒤 Windows에서 남는 공유 위반 | IT-SL-11은 BoKo 파일·`logs/`만 바이트 0으로 판정하고 그 밖 `user://` 변화는 목록으로 기록(판정 제외). 캐시가 진행 저장과 무관하면 그대로 둔다(AR3-104) | Phase 1 실측(macOS 창 모드)·Phase 8(Windows·Linux) |
| U-AR-15 | 내보낸 빌드가 `.gd` 원문·`.tscn` 텍스트를 담는지 — 부팅 `B*` 텍스트 검사가 릴리스에서 가능한지(MODULE_SYSTEM U-MS-04) | 못 읽으면 CI 보증(builtin)에 기댄다 — 그래서 Phase 8 릴리스 게이트에 FULL PASS | Phase 8 실측 |
| U-AR-23 (v0.9.3) | ~~`StageManager.check_open`의 `world_unavailable`은 "월드가 레지스트리에 없음"만 본다 — 이번 실행 진입 실패(런타임 unavailable)는 StageManager 생성자에 WorldManager·ModuleService가 없어 GameManager가 `WorldManager.check_enter`로 확인한다(T7·T10, §5.14.5 주석 — P1-D N-D13·Queen D-046 Q-8 → 수정 F-16). `check_open`만 부르는 화면은 런타임 unavailable을 못 본다~~ → **해소(v0.9.11 — Queen D-074 Q-P4-2)**: StageManager에 WorldManager 의존을 **더하지 않는다**(분담 유지 — 스테이지 선택 화면은 `WorldManager.check_enter`도 보고, T7은 GameManager가 이미 확인, §5.14.10 PS-3) | — | Queen(완료) |
| U-AR-24 (v0.9.3) | **domain 하위 폴더 순환** `domain/stage`(`StageDefinition` → `domain/module/schema/SchemaReader`) ↔ `domain/module`(`WorldRegistry` → `StageDefinition`) — §2.2 "순환을 피한다"와 어긋남. 계층 규칙(R-1·R-2) 위반은 아니다(같은 domain 계층) — P1-D N-D29·Queen D-046 Q-11 → 수정 목록 F-17 | P1 그대로. **P3(스테이지 규칙 G7 구현 — 스테이지 코드가 크게 바뀔 때) 결정**: `SchemaReader` 계열을 `domain/common`으로 옮기거나 stage 정의 해석을 module 쪽으로 | Queen(P3) |
| U-AR-26 (v0.9.4) | **절차 메시 캐시가 허브마다 새로 만들어진다**(P2-D N-D14): 허브에 들어갈 때마다 RigFactory(`from_assets`)·시험 허브 꾸미기가 새 `ProceduralAssetLibrary`로 메시를 다시 만든다 — ADR-0010 "절차 생성 비용은 캐시(core 범위)로 한 번만"과 다르고 첫 진입 끊김(`first_entry_hitch_ms` 약 240 ms, M4)에 들어 있다 | Queen Q-D7: 앱 수명 라이브러리 하나(조립 루트 또는 SceneManager가 쥐고 args `rig_factory`로)를 **P7**(성능)에 — 위치·시점은 그때. P4 `world_enter_ms` 측정에 영향이 보이면 앞당김 | Queen(P7) |
| U-AR-25 (v0.9.3) | **EngineErrorCapture의 스레드 한계 두 가지**(§5.10·§8): ① `suppress_own(true)` 동안(ConsoleLogSink의 `push_error` 1회 길이) **다른 스레드**가 낸 엔진 오류도 세지 않는다 ② 포착기가 엔진 줄을 FileLogSink로 옮기는 동안(`_forwarding`) 다른 스레드가 낸 엔진 오류는 세지만 파일에 남지 않는다. 스레드를 가르려면 R-16 허용 목록 밖 `OS.get_thread_caller_id()`가 필요하다(P1-C N-C08·Queen D-046 Q-5 → F-13, 검토 B-06 나머지 — FileLogSink 자체는 Mutex로 고침) | P1 그대로(창이 매우 좁고 I-8·S-9 판정은 같은 스레드 호출 앞뒤 비교). **P3(스레드 실행이 늘어날 때) F-13과 함께 결정** — R-16 허용 목록(`core/infrastructure/logging/**`)에 `OS.get_thread_caller_id` 추가 + 스레드별 억제·옮기기 | Queen(P3) |
| U-AR-27 (v0.9.11) | ~~평가 사슬(StageOutcomeService — StageManager가 만든다)이 `RewardInput`의 표(RewardTable·XpTable)·업적 정의를 얻는 길~~ → **해소(v0.9.12 — Queen D-075 CR-S1 (a))**: ProgressionService 질의 `reward_input(stage, result) -> RewardInput` + 생성자 `rewards: RewardTable`(§5.14.10 PS-4) — StageManager 생성자 불변 | — | Queen(완료) |

## 16. 브리프 변경 제안

| # | 제안 | 사유 | 영향 | 상태(v0.3) |
|---|---|---|---|---|
| BP-AR-1 | 용어집에 `AppServices`, Composition Root, `ProgramWorldPort`, `CommandPresenterPort`, 실행 세대(generation), `HeadlessRunner`, `BoardPresenter` 추가 | 모든 작업자 문서가 같은 이름을 쓰게 | 용어집만 | 일부 채택(`HeadlessRunner`·`BoardPresenter` 남음) |
| BP-AR-2 | D-008(개정) 보충: Optional Scripts는 **씬에 붙지 않고** manifest `scripts` → Script Hook으로만 쓰인다. builtin 씬도 스크립트 참조 금지, 씬 동작은 Core가 마커에 붙인다 | 씬 스크립트는 Node를 상속하므로 D-008 ④(Core 훅 상속)를 만족할 수 없다. "씬 = 데이터, 동작 = 훅" 한 규칙으로 검증이 단순해진다 | B2·B3 | 채택됨(D-030) |
| BP-AR-3 | D-002 보충: `tests/fixtures/layer_check/`에 `.gdignore`(일부러 틀린 `.gd`). `tools/ci/`는 `check_scripts.gd` 때문에 gdignore 하지 않는다 | §10.2 | 디렉터리 | 제안(v0.3: `ci_selftest/`·`i18n_check/`도 같은 규칙) |
| BP-AR-4 | 원문 §4.1의 GameManager·SceneManager 등을 Autoload로 두지 않는다(유일한 Autoload = `App`)는 결정을 BRIEF D-번호로 승격 | 모든 작업자가 Autoload 이름을 코드 예시에 쓰지 않게 | B1~B4 문서 예시 | 채택됨(D-029) |
| BP-AR-5 | 용어집에 `HookHost`, 파사드(`HubFacade`·`CutsceneFacade`·`DialogueFacade`), 훅 3종 이름 추가 | D-008 개정 "허용 확장 지점"을 구체 이름으로 고정 | B2·B3 | 일부 채택(용어집 "훅 호스트·파사드") |
| BP-AR-6 (v0.3) | 용어집 추가: **프레임 틱**(`ExecutionController.tick(delta)` — 프레임 루프)과 **전역 틱**(`BoardSnapshot.tick` — 단위 명령 1개 = 1틱, D-031)을 구분하는 항목, `InstantPresenter`·`VirtualClock`(제품 코드), `ModuleProbePort` | 같은 낱말 "tick"이 두 뜻으로 쓰인다(§6.3) | 용어집 | 제안 |

## 17. 변경 이력

| 날짜 | 버전 | 내용 | 작성 |
|---|---|---|---|
| 2026-11-28 | 0.1 | 최초 작성(Phase 0). 실측 G-1~G-10 반영 | A2 |
| 2026-11-28 | 0.2 | BRIEF 개정 반영: D-008 개정(§5.12 Script Hook·파사드·정적 검사·로드 순서, 계층 `module_scripts`/`module_hooks`, 보안 표), D-023(R-12 네트워크·외부 링크 금지), D-026, D-027(`repeat_forever`), Reset/Restart(`restart()`), A1 실측(GdUnit4, `--import` 먼저, `list_directory`, `static var` 금지, `tools/ci` gdignore 철회), REQ-ARCH-013 대응(허브 인스턴스 캐시 철회), REQ-ARCH-024 구독 정리, §3 REQ 열 | A2 |
| 2026-11-28 | 0.3 | **Stage B 제안 통합 — 수용 77·기각 0·보류 3**(DM·AR·ADR 합계, 이 문서 대상 수용 29, 처리 기록 `docs/_shared/INTEGRATION_LOG_DM_AR.md`). CODING_ENGINE: `can_place(…, parent, slot)`, StepResult 필드·인터프리터 조회, `ProgramWorldPort.state_key()`(구름 발판 때문에 **필수**로), ExecutionController 상태 `ENDING`·`SUCCEEDED`·`FAILED`·`CLOSED`·`RunOptions`·`pause(reason)`·`close()`·`get_last_report()`·`is_editing_locked()`·`run_started`, 디스패처가 표현 포트 유일 사용자, 계층 규칙 R-14(편집기 → 실행 엔진 금지). MODULE_SYSTEM: 규칙 파일 `core/data/modules/module_script_rules.json`, R-15(코드 문자열 실행 API 금지), `presets.json`, 새 포트 `ModuleProbePort`(§5.13)·`SceneInspection` 필드, HookHost 사용량 상한·500 ms, `AppConfig` 단독 실행 필드, 새 클래스 목록, U-AR-05 실측 해결, `check_core_untouched.sh`. UI_UX_SPEC/D-036·D-037: UIManager 자동 배율(수동 = max(자동, 1.0~1.5))·레이아웃 모드, 퍼즐 3D = CodingEditorScreen SubViewport(§6.2·§7.1·§7.2, U-AR-02 해결), `TimedPlatformRule` 공유. GAME_DESIGN: 소켓 `face`. TEST_PLAN·PERFORMANCE_PLAN: `tests/scenario·ui·fixtures/ci_selftest·i18n_check`, `random_seed`, GdUnit4 `-c`, ResourceManager 계측, `presentation/app/debug/`, `--perf-marks`/`--bench`, 벤치 내보내기 프리셋. 정본 모순 INT-1 수정: `HeadlessRunner`를 domain → **application**으로, `InstantPresenter`·`VirtualClock`을 제품 코드로. BRIEF D-029~D-037 문구 정합, 작성자 표기 B4 → B5(품질) | I1(통합) |
| 2026-11-29 | 0.4 | **수정 라운드 1**(Queen `FIX_ROUND_1.md`, 수정자 F6): ① R2-009 — §5.14 Phase 1 매니저 7개(GameManager·SceneManager·WorldManager·StageManager·ResourceManager·SaveManager·LocalizationManager) + EventManager·SettingsService 공개 API(정적 타입 시그니처·신호·오류 방식·계층·생성 위치·의존), `GameState`·`Route`·GameManager 전이표 T1~T18·규칙 GM-1~7, `StageSession`·`StageCard`·`AttemptInfo`·`SaveLoadResult`·`ProgressChange`, ResourceManager 규칙 RM-1~8, SaveManager SM-1~6, Localization LC-1~4, §5.15 PlayerController·CameraController·InputManager·AudioManager·UIManager 최소 API. 새 포트 `CoreDataPort`(+ AppServices `core_data`·`boot_errors`, 조립 순서 localization → settings), `PlatformPort.has_build_feature()`·`get_screen_scale()`, `AssetLoaderPort` 범위 상수. §6.1·§6.5 시퀀스를 새 API에 맞춤(App이 infrastructure를 직접 부르던 모양, StageManager가 UI를 부르던 모양 제거) ② QD-4·R2-010 — 새 ADR-0024(씬·리소스 수명 — §7.4 전환 절차 S1~S7·SC-1~7 정본)·0025(플랫폼 격리 — R-16)·0026(입력 체계)·0027(배포 패키지 — REQ-PLAT-013 "형식은 ADR")·0028(오류 처리·로깅), §13.2 ADR 유지 규칙 AD-1~6 + 결정 ↔ ADR 대조표 ③ R2-003·QD-1 — §1.2 `InstantPresenter`를 "제품 대체 구현"으로, §4.5 제품 대체 구현 vs 테스트 대역 한 줄 규칙·표, 계층 검사 R-17 ④ §2.3·§2.4 R-16(OS 질의 격리), `change_scene_to_*` 금지, 외부 열기 금지 목록 보강(`shell_show_in_file_manager` 등) ⑤ R1-006 — §5.12.4 시퀀스 `instantiate(module_root, trust_level, decl, …)` ⑥ QD-8·R2-018 — §3.4 일시정지 메뉴 "다시 실행(Restart)" ⑦ Queen 색 규칙 — §8 종료 실패 주황·비종료 경고 노랑 ⑧ §12.1 프로젝트 고정 설정·브랜드 검사(REQ-BRAND-001·002, PLAT-004~006·009·012·901), §13.1 계약 확정 기록(REQ-PROC-019), §13 P1·P8 행, U-AR-06 갱신·U-AR-16·17 ⑨ QD-5 — 부록 A REQ 추적표 | F6(수정 라운드 1) |
| 2026-11-29 | 0.5 | **수정 라운드 2 — 독립 아키텍처 검토(R3, `ARCH_REVIEW.md`) 대응**(Queen `FIX_ROUND_2.md` QD-11~15, 수정자 G1): **AR3-001**(QD-14) §11.2 방어선 2·6 — 스크립트 없는 씬의 실행 가능한 데이터(method 트랙·Expression·`[connection]`·씬 밖 `NodePath`·허용 목록 밖 타입) 금지, `SceneInspection.rule_issues`, `probe_scene()`의 규칙 재적용, §7.4 S5 인스턴스화 전 재확인 · **AR3-002**(QD-15) §2.3 domain·application **Godot 전역 허용 목록**(`allowed_globals`), §2.4 R-1 경로 풀기(상대·`uid://` — 풀 수 없는 uid는 core·presentation 위반), R-3 보강(`"/root"`·`get_tree().root`·`Engine.get_main_loop`는 presentation/app 밖 위반), R-16 `OS.*`·`DisplayServer.*` 접두 규칙 + 허용 목록, R-11 예외 명시 · **AR3-007** `App → CompositionRoot` 명시적 예외(규칙 파일 `exceptions` 첫 등록 — v0.4 `[]`는 L1 FAIL 모순) · **AR3-003**(QD-11) 트리 일시정지 소유 = GameManager·적용 = Main(R-18), T14 떠나기 순서 ①~④ 고정, GM-7, §7.1 노드별 `process_mode` 표, §6.4 표현 감시가 일시정지 시간을 세지 않음 · **AR3-004**(QD-12) `ExecutionController.run_concluded`(ENDING 진입 즉시)·`StageSession.run_concluded`, ST-1(평가·보상·저장을 연출 전에)·ST-5(시도 ID 멱등)·T8·T14 RESULT 허용·T16 창 닫기 = flush 후 종료(SM-9), §6.5 시퀀스 · **AR3-005**(QD-13) `PlatformPort.acquire_instance_lock(root)`·`refresh_instance_lock()`·`release_instance_lock()` + `InstanceLockResult` + 규칙 LK-1~LK-7(디렉터리 배타 생성, 하트비트 5 s/오래됨 15 s, PID 판정 안 함 — 실측 G-11·G-12), `AppServices.instance_lock`·조립 순서 맨 앞, `SaveStoragePort.get_fingerprint()`·`write_aside()`·`write_text_atomic(…, expected_fingerprint)`, SaveManager `conflict_detected`·`has_conflict()`·`get_conflict_copy_name()`·SM-7·SM-8, CoreInfo `boko.instance_lock` · **AR3-006** §1.2 O 행·§13 P5 행 "Core 무수정 = 기존 규칙 어휘 안의 월드, 새 규칙 = Core MINOR(OD-33 확인 대기)", U-AR-20(파생 메커닉·블록 별칭 = v1.1 후보, 별도 ADR) · MINOR: AR3-010 CI `pre_import_check.py`를 `--import` 앞에 · AR3-011 §5.12.3 S-4 허용 문법 부분집합 S4-G1~G5 · AR3-012 §5.4 원자적 쓰기 재시도(3 × 50 ms)·단계별 실패 상태 표·`flush()`·§14 "직전 정상 저장 이상"·U-AR-21 · AR3-013 §7.4 SC-8(S2 이후 `call_deferred`) · AR3-014 §4.3 결정 사유 + R-19(presentation 흐름·저장 쓰기 직접 호출 금지) + U-AR-18 · AR3-015 §4.4 EV-1 · AR3-016 §13.0 P1 타입 스텁 목록, 초안 API `Dictionary` · AR3-018 RM-4 주의 + U-AR-19 · AR3-020 §5.2 `state_key()` 정의(스냅숏 정규 직렬화)·완전성 계약 · AR3-021 §4.2·§8 test 프로필 ERROR = 기록 전용(MemoryLogSink) · CODING_ENGINE AMP-12 정합(AR3-009 — §3.2 VirtualClock = 루프당 100 ms + 명령별 명목 1배속 표현 시간 LIM-T6, `ClockPort` 유일 시간원)·EC-END2 정합(T8 — 세션이 닫히는 중의 `run_finished`로 보상 모달 열지 않음) · 실측 G-11~G-13(스크래치 `<scratchpad>/G1/p/`) · §10.1 새 파일 위치 · 부록 A 보강 | G1(수정 라운드 2) |
| 2026-11-29 | 0.6 | **수정 라운드 2-보충 — AR3-101~104**(R3 재검증 `ARCH_REVIEW.md` §6, Queen 배정 수정자 G3): **AR3-101(MAJOR)** — R3-E4·E5(`ext_resource`는 uid가 path보다 우선)를 G3가 다시 실측(G-14: `get_dependencies()` = `"<uid>::<type>::<path>"`, `ResourceUID`로 로드 없이 풀림, 등록 안 된 uid는 path로 대체) · §2.4 알고리즘 2 uid 표의 정수 키·**`uid-duplicate`**(모듈 폴더 복사 G-15 — 겹친 uid가 원본 모듈 참조까지 복사본으로 돌림)·엔진 표 대조, 알고리즘 4를 **모든 `ext_resource`의 uid를 먼저 푼 대상**으로(`uid-mismatch`·`uid-unresolved` = R-1 위반, 대상 계층 비교, R-7 = 모듈 밖 실제 대상까지), 한계 문단 · §5.5 `SceneInspection.dependency_refs`·`inspect_scene()` uid 풀기, §5.13 `probe_scene()` 재귀(인스턴스된 PackedScene·가져온 `.glb`, 방문 집합·깊이 8), §7.4 S5·§11.2 방어선 2 · ModuleValidator 코드 157 · **AR3-103** §5.4 `write_text_atomic`의 `expected_fingerprint` **기본값 제거**, `FP_ABSENT`·`FP_UNCHECKED`(설정 전용), **빈 지문 = 없을 때만 만들기**(덮어쓰지 않고 충돌 사본), SaveManager `is_loaded()`·**SM-10**(NOT_LOADED = 쓰기 0, flush no-op), SM-7 설정 쓰기 규칙 · **AR3-104** 실측 G-16(엔진 파일 로그: 두 번째 인스턴스가 첫 인스턴스의 `godot.log`를 돌림, `enable_file_logging=false`만으로는 데스크톱에서 계속 씀) → §8 엔진 파일 로그 **끔**(`.pc`까지), §12.1 고정 설정 행(PS-T15), §4.2·LK-5 문구를 "BoKo 파일·`logs/` 쓰기 0"으로 정확화, U-AR-22(창 모드 엔진 캐시 쓰기 — Phase 1 실측) | G3(수정 라운드 2-보충) |
| 2026-11-29 | 0.7 | **좁은 재검증 V1 대응 — AR3-201~205(V1)**(Queen 배정 수정자 G4, `ARCH_REVIEW.md` §7): **AR3-205** — BoKo 로거 `class_name Logger`는 Godot 4.5+ 네이티브 `Logger`와 겹쳐 파싱 오류(V1-E6) → **`BokoLog`**(`core/application/common/boko_log.gd`), 엔진 오류 포착기 = 네이티브 `Logger`를 상속한 **`EngineErrorCapture`**(`core/infrastructure/logging/`, `install()`·`error_count()`·`suppress_own()` — BoKo 자신의 `push_error`는 세지 않음: 순환·`CORE_VALIDATOR_FAULT` 오판 방지), `BokoLog.engine_error_count()`·`set_engine_error_counter(Callable)`, "Logger 오류 수" = 네이티브 포착기의 엔진 오류 수로 정의. G-17 실측(두 이름 `class_exists == false`, 로드·등록·포착 확인). §2.3 허용 표·§4.2 AppServices `logger: BokoLog`(필드 이름 `logger` 유지)·§5.14 의존 열·생성자 7곳·§8·§12 폴더 트리를 같이 고침. §2.4 R-10에 `hides-native`(엔진 클래스 이름과 같은 `class_name` = 위반, LC-T30). R-16 tools 진입 스크립트 허용에 `OS.add_logger`·`OS.remove_logger`(C2 `check_scripts.gd`가 위반이던 모순, ADR-0025 개정) · **AR3-202** — §5.14.7 SM-7: 지문을 ① PRIMARY를 읽은 직후 ② **성공한 PRIMARY 쓰기마다 그 직후**(불러오기 안의 마이그레이션·복구 쓰기 포함) 기억 — v0.6 "`load_or_create()` 끝에"는 마이그레이션 쓰기를 빈 지문(= 없을 때만 만들기)으로 불러 스키마를 올린 첫 업데이트 뒤 모든 저장이 충돌 사본으로 갔다. SM-10 거부는 외부 API에만, §5.4 `FP_UNREADABLE`(읽지 못한 지문 — 언제나 불일치). 회귀 SD-T29 · **AR3-201** — §2.4 알고리즘 4: 판정 재료 = 엔진 출력 `get_dependencies()`(공백·여러 줄·같은 칸 2개·상대 path를 엔진이 처리, gdignore 견본만 텍스트 흉내), `path` 칸의 `uid://` 한 조각도 풀기, 어느 계층에도 없는 대상은 규칙 파일 `asset_prefixes`에 있을 때만 통과·그 밖 `target-unknown` 위반(기본 거부), 자기 검증은 임시 프로젝트 `--import`로 엔진 경로까지(LC-T31) · **AR3-203** — §2.4 알고리즘 2: 겹친 uid는 한쪽 참조만 넘어감(V1-E3), Core 자산을 모듈로 복사하면 Core 씬이 모듈 파일을 인스턴스하고 모듈 검증기는 못 봄 → 계층 검사만 잡는다(LC-T32) · **AR3-204**는 TEST_PLAN 몫(PS-T15 `get_setting_with_override`) — 이 문서 변경 없음 | G4 |
| 2026-11-29 | 0.8 | **Phase 1 구현 중 정본 정정(Queen)**: §5.1 `Result` 보조 함수(`failure_code`·`add_warning`·`has_error_code`·`to_dict`) 표기 — 기존 시그니처 불변, 줄임 표기 `failure(&"code")`는 정적 타입 파싱 오류(P1-A N-03, D-043) · §2.4 `exceptions`에 CoreDataLoader `ResourceLoader.list_directory`(R-11) 1줄 — §5.14.8 포트가 변수 폴더 나열을 요구하는데 예외가 없던 내부 모순(P1-A N-22, D-042), RM-8 문구 | Queen |
| 2026-11-29 | 0.9 | **Phase 1 정본 동기화**(단계 1 병합 코드 대조 — 더하기·정정만, 기존 계약 의미 불변. 항목별 근거 `docs/phase-reports/PHASE1_DOCSYNC.md`): §2.4 검사기 두 파일·규칙 파일 보충 키·`symbol` 값(N-10·N-11) · §4.4 람다 구독 금지 "확인됨"(LK-T10·N-B28, D-044 D44-6) · §5.4 이름 규칙 `SaveFileNames`·`preserve_copy` 이름·지문 대조 시점·PRIMARY 없을 때 3단계 생략·`too_large` 한도·`FileSaveStorage` 생성자·실패 주입 훅 · §5.5 `ResModuleSource` 선택 인수·BOM 보존·`inspect_scene` P1 = not_implemented · §5.8 `GodotPlatformAdapter` 생성자·`quit_handler` 주입, LK-6 사유 코드 5종·LK-7 하트비트 조건 · §5.10 `BokoLog.redact`·`redact_data`·`level_name`·`get_min_level`, `EngineErrorCapture.is_installed`·`set_file_sink` · §5.14.2 `GameState.overlay_name`·`Route.kind_name`·`puzzle()` 채움, T12·T13(시험 씬 돌아오기·허용 프로필)·T18(토스트 경로·대체 Route 세부) · §5.14.4 P1 잠금 판정·ProgressSnapshot 임시 다리(D44-7) · §5.14.5 `StageSession._init`·`get_serial`·`mark_closed` · §5.14.6 RM-2 앱 종료 = 객체 해제 · §5.14.7 SaveManager·SettingsService 선택 인수 `migrator`, `save_now` 충돌·오류값, `reset_progress` 실패 code, 불러오기 전 값, **`SaveLoadResult.notice_key` = 불러오기 안내의 유일한 경로(D44-1)**·키 3개·TEMP만 정상이면 안내 없음, 새 `ProgressView` 블록(질의 30개) · §5.14.8 SettingsService `is_loaded`·`is_read_only`·읽기 규칙·code 보충, LocalizationManager 실패 code·통과 로케일 등록·보조 4개, LC-3 꺾쇠 `【】` · §5.14.9 `SIGNAL_NAMES`·`connection_counts` · §3.3 `ModuleCandidate`·`ResolutionPlan` → domain/module(내부 모순 정정)·`SchemaIssue`·`ModuleReportSink` · §10.1 트리(JsonCatalogLoader → application 정정 등) · §12.1 최소 창 크기 행 · §13.0 포트 값 타입 스텁 행·P1 범위·골격 기록 · §15 U-AR-11 해소·U-AR-21 상태 | P1-F(Queen 배정) |
| 2026-11-29 | 0.9.1 | Queen D-046: §5.10 `ModuleSourcePort.get_root()` 추가(계약 먼저 — 모듈 보고가 소스 루트를 추정하지 않게, 구현은 수정 라운드 F-04) | Queen |
| 2026-11-29 | 0.9.2 | Queen Q-E1: 전이 T14 일시정지 허용 흐름에 시험 씬(디버그 빌드) 추가 — ES-T12(TEST_PLAN, R3 AR3-003·QD-11)가 시험 씬에서의 일시정지를 요구하는데 표가 막던 모순 | Queen |
| 2026-11-29 | 0.9.3 | **Phase 1 수정 라운드 정본 반영**(FX-1·FX-2·FX-3·F-20 병합 코드 대조 — Queen D-046·D-048 C-1~C-6 사전 승인 계약 변경과 계약 더하기·표기 정정, 항목별 근거 `docs/phase-reports/PHASE1_DOCSYNC.md` §4): §5.8 LK-2·3·4·7 소유 기록 = `owner.json` 또는 tmp·하트비트 재시도·해제/회수 = 잠금 폴더 안 파일 전부(C-3) · §5.4 `ERR_FILE_ALREADY_IN_USE` 두 뜻·읽기 열기 재시도·보관본 개수 규칙 = 포트 구현(Q-2) · §5.14.7 SM-7 ③ 열 수 없음 ≠ 충돌·④ 지문 재기억 = 쓰려던 바이트일 때만(C-1·C-2) · SM-8 충돌 사본 실패 = 그 호출에서 SM-5(F-02) · **새 SM-11 저장 안 하는 실행**(C-2·Q-FX1-1, 메인 메뉴 원인별 F-20) · `is_save_unavailable()`·`SaveLoadResult` `unavailable`·보관 이름·`ProgressView` 질의 2개(F-06) · §5.14.8 설정 파일 열 수 없음(C-2) · §5.14.2 T10 원인 그대로(F-03)·T7/`check_open` 분담(F-16) · §5.14.4 ProgressSnapshot 삭제(F-06) · §5.5 `get_root()` 끝 "/" 없음·포트 메서드(C-6) · §2.3·§2.4 R-18·R-19 토큰·이름 기준 판정(C-4) · §4.1·§4.2·§4.3-3·§6.1 P1-E 계약 더하기(`build` 선택 인수·overrides·`AppServices.dispose`·`App.boot`/`shutdown`·디버그 인수·`DevSceneFallback`·asset_keys 없음, F-19·B-04) · §4.4 EV-1 LK-T03 실제 검사(B-05) · §5.10 스레드 한계·FileLogSink Mutex(F-13·B-06) · §5.14.3 P1 Route `screen_unavailable` · §5.15 UIManager·AudioManager 미리 듣기·`flush_pending`·실제 시그니처(B-03) · §8 토스트 예 문장(F-05)·알려진 한계 · §2.4 CI 판정에 G1(C-5) · §15 U-AR-23·24·25(F-16·F-17·F-13) | P1-H(Queen 배정) |
| 2026-12-05 | 0.9.4 | **Phase 2 정본 동기화**(병합된 P2 코드 `56f8472`와 계약 대조 — 계약 더하기·해석·Queen 결정 기록, 항목별 근거 `docs/phase-reports/PHASE2_DOCSYNC.md`): §4.1 `App.boot` 셋째 인수 `profile`(셸 프로필)·셸 프로필이 성능 오버레이와 InputManager `debug_reactions`를 정함(B-04·E-6)·F3 = 셸 InputManager 한 곳(N-D15)·`profile = CompositionRoot.build_profile()`(N-D03) · §4.2 `asset_keys.json` 없음·실패 = `boot_errors`(N-D02)·`build_profile` · §5.14.3 `set_audio`·`set_perf_sampler`·`content_args`, TEST_SCENE·HUB args = route.args + 셸 `input`·`audio`·`perf_sampler`(Q-B1·N-D01) · §5.15 InputManager·AudioManager·CameraController·PlayerController 보조(N-B01·N-B05·N-B06·N-D05·N-D07·N-D11), 카메라 추적 규칙(벽 안 금지·높이각 올리기·머리 점·정렬 ±60° — A-01~A-03·E-1), 낙하 복귀 = 가장 가까운 정해진 복귀 지점(N-B02)·46° 가파른 면(A-06) · §6.1 P1 범위 ② asset_keys 문구 · §7.2 허브 마커 규약·args·셰이더 미리 데우기·NPC 충돌(N-B08·N-FX1-10·A-04) · §9.1 한 번 재생 뒤 반복 상태로·끊긴 한 번 재생 알림(Q-B3·N-A06)·turn은 방향을 바꾸지 않음·jump `height_delta`·fail 1.2 s·꾸미기 해석·발밑 그림자 그룹·경계(N-A03~08·16·17) · §9.2 RigFactory API(N-A09) · §12.1 3D 물리 층 이름(Q-B2) · §15 새 U-AR-26 절차 메시 캐시(Q-D7) | P2-H(Queen 배정) |
| 2026-12-07 | 0.9.5 | **Phase 3 착수 계약**(Queen D-056 — `docs/phase-reports/PHASE3_PLAN.md` 부록 C, 반영 P3-S): §5.11 즉시 실행(D-055 OD-15 채택) — `instant_run(program) -> Array[ValidationIssue]`·`State.EXPLORED`(맨 뒤, 기존 순번 불변)·`signal exploration_goals_reached(generation)`·요약 줄(C-3) · §3.2·§5.11 HeadlessRunner `_init(blocks, mechanics)`·상속 가능(C-7) · §5.14.2 T7 출발에 시험 씬(debug·test·dev_scene 프로필만, T13과 같은 규칙)·P4 전 허브·월드맵 목적지는 T18(변형 — C-4) · §3.2·§5.14.5 StageEvaluator `static func evaluate(stage, report, attempt: AttemptFacts) -> StageResult`·`goals_not_met_failure`, 새 domain 값 객체 `AttemptFacts`, `AttemptInfo.to_facts()`, stopped → null(C-5) · §13 P3 행 StarRater 시그니처만(C-6) · §7.2 BoardView(3D, `presentation/puzzle/board_view.gd`)·BoardFrame(화면 사각형, `presentation/editor/board_frame.gd`) 이름(C-8)·BoardView 상수 `CELL_SIZE = 1.0`·`HEIGHT_STEP = 0.5`(C-10) · §10.1·§13.1 | P3-S(Queen 배정) |
| 2026-12-07 | 0.9.6 | **Queen D-057**(단계 0 검토 결정, 반영 P3-S(Queen 배정)): §5.11 InstantPresenter `_init(clock: VirtualClock = null)`·`present_nominal_ms(events)`·VirtualClock `advance(ms)`(CR-6) · §5.3·§7.2 BoardPresenterAdapter `_init(presenter: BoardPresenter)`·BoardPresenter(CR-8) · §5.14.3 PUZZLE 행 args `{session}` + 선택 `rig`, 4인수 꼴 없음(CR-7) · §5.14.5 StarRater `static rate(stage, result) -> int` 시그니처만(구현 P4 — CR-18) · §7.2 표현 경계 시그니처(PuzzleStage·BoardPresenter·BoardPresenterAdapter·CodingEditorScreen·BoardFrame(CR-9)·BlockEditor(CR-10)·BoardOverlay(CR-11)) · T7 시험 씬 `not_allowed` 확정(Q-2) | P3-S(Queen 배정) |
| 2026-12-07 | 0.9.7 | **Queen D-058 CR-E4**(Phase 3 단계 2 결정): §5.11 ProgramInterpreter에 `set_input_limits(input_limits)`(CE §3.8 ③ 팔레트 입력 한도 — P3-E가 더한 공개 보조)·`get_innermost_loop_id()`. 나머지 공개 보조 이름(CR-E4 목록·CR-A2·Q-C2)은 단계 6 정본 반영 | Queen |
| 2026-12-07 | 0.9.8 | **Queen D-061**(Phase 3 단계 3 결정): §7.2 BlockEditor에 `bind_services`·`set_reduce_motion`·`show_issues`(P3-F 구현, CR-F1)·`show_step_info(info: StepInfo)`(Q-F2 — P3-H 연결). 나머지 공개 보조 이름은 단계 6 | Queen |
| 2026-12-08 | 0.9.9 | **Queen D-065 — Phase 3 단계 6 정본 맞춤**(반영 P3-L, 근거 `docs/phase-reports/PHASE3_STEP6_BRIEF.md` §2·§3 · `PHASE3_STEP6_INVENTORY.md` W4 · `PHASE3_REVIEW.md`). **계약 C6-1~C6-7**: §5.11 `ExecutionDebugger.get_goal_status()`(본문 CODING_ENGINE §9.6) · §5.14.5 StageSession `cloud_params()` 본문 SS-2(시뮬레이션과 같은 파라미터 대응 — R-α A11)·SS-1(세션이 엔진 조립 + `set_cloud_params` 1회 — CR-E3) · §7.2 BlockEditor `show_variable_values` 본문 BE-1(모드와 상관없이·끝난 뒤 유지·IDLE에서 비움)·BE-2(꼬리표 = 한 단계 전용)·BE-3(「모두 지우기」 = 편집 묶음 하나) · §5.11 ENDING 감시·`frame_time_cap_ms`·prepare = 디버거 지움·한 단계 완료 = `user` · §5.2 `state_key()` 세대 캐시(정의 불변) · **§2.4 R-14 문구**(R-α ③ — "ExecutionController만 쓴다", ② 편집기·HUD의 `get_world` 금지 = C6-7, 규칙·견본은 P3-K가 P3-J 병합 뒤). **CR-H1**: §7.2 CodingEditorScreen `bind_controller`·`refresh_run_view` 등 · §7.4 S5 화면 ↔ 컨트롤러 연결 시점(`child_entered_tree` → `bind_controller`) · §5.14.3 SceneManager `SCREEN_ROUTES`·`has_destination` · §7.2 일시정지 메뉴 `leave_items` · BoardPresenter `sync_calls` · BlockEditor `step_badge_key()`. **CR-G2**: StageSession `attach_engine`·`prepare()`·`prepared(issues)` · StageManager `poll()`·`is_draft_pending()`·`allow_experimental` · §5.14.0·§7.1 Main이 매 프레임 `stage_manager.poll()` · BoardPresenter `command_started` · PuzzleStage `get_controller()`·`teardown()` · EntityView `primary_generator`·`KNOWN_TYPES`·`SCRIPT_PATH` · BoardView `SCRIPT_PATH`. **V-REQ8**(P3-V·P3-F N-F-01): CodingEditorScreen `compute_layout`·`layout_problems` · BoardOverlay 보조·신호 · BlockEditor 조회 보조. **Q-C2c** BoardFrame 보조(SV-1 10⁶ px·내림·64 / SV-2 30 Hz = ONCE·DISABLED 교대). **CR-E4** ExecutionController `logger`·`allow_experimental`·`get_normalized_run_ms()` · HeadlessRunner `_make_world` · **Q-6** CommandDispatcher `logger`·`discarded`·`get_generation()`·`get_pending_kind()`(CODING_ENGINE §6.10·§8.1과 같음). **CR-B6** StageEvaluator 주석(exploration → null · 필드 출처). **CR-M1** §5.14.3 PUZZLE 행 — 화면·PuzzleStage가 `perf_sampler`로 `vm_sim`·`editor` 계측. **U-AR-14** 부분 해소(퍼즐 그림자 거리 = 카메라 맞춤 · glow 끔 — Q-C1). §9.2 그림의 `BoardPresenter.present` → 실제 이름 `play_command`. 생성자·기존 시그니처 불변(더하기만) | P3-L |
| 2026-12-08 | 0.9.10 | **Queen D-066 — Phase 3 단계 6b 정본 마무리**(반영 P3-K(Queen 배정), 근거 `docs/phase-reports/PHASE3_NOTES_K.md` · `PHASE3_NOTES_I.md` 변경 요청 ① · `PHASE3_NOTES_J.md` CR-J2): §2.4 **R-14 ② 켬**(C6-7 — `forbidden_calls_from` 편집기·HUD `get_world` 항목 `rule: "R-14"`, JSON 요지·구현 보충 키(`rule`·`note`)·견본 `lc_t16_world` · 켠 때 실제 위반 0) · §5.11 디버거 선택 인수 `begin_run(…, exploration)`·`on_outcome(…, presented)`(CODING_ENGINE §9.6 v0.4.6). §7.2 BlockEditor `show_step_info`(꼬리표 = 한 단계 전용)·`show_variable_values`(변수 값 = 모드 무관)의 나눔(P3-N CR-N5)은 v0.9.9 BE-1·BE-2에 이미 있다 — 바꾸지 않음. 기존 시그니처 불변(더하기만) | P3-K(Queen 배정) |
| 2026-12-08 | 0.9.11 | **Phase 4 착수 계약**(Queen D-074 — `docs/phase-reports/PHASE4_PLAN.md` 부록 C·"단계 0 — 계약 목록", 반영 P4-S(Queen 배정)): **§5.14.10 새 절** ProgressionService·MissionService 생성자·공개 API · `MissionOffer` · `StageOutcomeService`(Q-P4-1 — 평가 사슬을 StageManager에서 뗌, 생성자·`stage_evaluated` 불변) · 규칙 PS-1~4 · §5.14.1 아래 줄 · §5.14.5 ST-1·P 행·U-AR-23 줄(Q-P4-2) · **§6.5** 시퀀스(StageOutcomeService·`apply_success`·`record_attempt`) + `RewardInput`·`RewardCalculator.calculate(input)`·`RewardTable`·`XpTable`(`level_for`·`reward_for`·`title_key_for`) 코드 블록, 보상 모달 args `{stage_id}`(단계 0 목록 4) · §5.12.2 CutsceneFacade actor에 `core.rig.*`(Q-P4-18) · §5.12.4 컷신 대체 = 실패 경로 전용(Q-P4-9) · §5.14.3 HUB 행 HUD 화면 ID `explore_hud`·args `hook_host`·`world` · §7.2 HUB args·모듈 허브 규약(`npcs[].hub_anchor` 우선·`RecoveryPoints`·`FallLimit`·`props` — Q-P4-3) · §10.1 트리 · **§13** P4 행(Script Hook 3종 기반 + 오프닝 컷신 실사용 Q-P4-6 · 튜토리얼 진행 Q-P4-5 · 모듈 CLI·FULL·보안 Q-P4-7 · 꾸미기·업적 범위 Q-P4-10)·P5 행·P6 행 · §13.1 P4 확정 기록(ModuleValidator 생성자 = MODULE_SYSTEM §5.2 — 계약 변경 AD-4) · §15 U-AR-18·U-AR-23 해소, 새 U-AR-27(평가 사슬의 표 경로 — 결정 대기) | P4-S(Queen 배정) |
| 2026-12-08 | 0.9.12 | **Phase 4 척추**(Queen D-075 — 반영 P4-S): §5.14.10 ProgressionService 생성자에 `rewards: RewardTable`(xp 앞) · 질의 `reward_input(stage, result) -> RewardInput`(CR-S1 (a) — 본문 P4-A) · PS-4·P 행 · §15 U-AR-27 해소 · §4.2 AppServices `presets: PresentationPresets`·`script_rules: ModuleScriptRules`(조립 루트가 Core 데이터를 읽어 채움 — 못 읽으면 boot_errors). 그 밖 시그니처 불변 | P4-S(Queen 배정) |
| 2026-12-09 | 0.9.13 | **Phase 4 단계 6 정본 동기화**(Queen D-076~D-086, 반영 P4-FD(Queen 배정) — 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`, 기존 시그니처·의미 불변, 더하기·기록·결정 반영만): **보조 이름 기록** — §5.14.10 MissionService 선택 인수 `clock`(CR-A1)·`mission_state`·accept `save_unavailable` · ProgressionService `record_run_started` · StageOutcomeService `attempt_id_for` · §6.5 UnlockEvaluator·RewardCalculator·RewardGrant 보조 표(CR-A2) · StarRater 별 기준 읽기 모델 없음 = 화면이 `rate`로 잰다(CR-R2) · §5.14.2 GameManager `replay_world_intro`(전이표 T6r — CR-U1·N-I1-06)·`dev_unlock_active` · T1d `world_map`(N-G12) · §5.14.3 SCREEN_ROUTES에 WORLD_MAP·HUB · `set_hook_loader`·`get_hook_loader`·`check_hub_entry`(원인 code·CR-K8 args) · 미등록 화면 = clear + WARN(Q-G2 — 남김) · `set_content_provider`(CR-U2) · HUB args `content_scene`·`play_cutscene` · §5.14.5 StageManager `allow_locked` · §4.2 CompositionRoot `make_hook_loader` · §4.1 `--dev-solve[=quit]`·`--module-root=` 여러 번(N-G13·N-I2-07) · §5.15 UIManager `show_action_toast`·`get_toast_node`·`set_content_provider`·`get_current_content`·화면 표·가려진 화면 처리 중지 · §5.12.4 HH-1~HH-4(HookHost·로더 보조 · 허브마다 새 HookHost·`release_all` 두 번 안전 · 500 ms = `HOOK_TIMEOUT`(Q-H1) · 컷신 60 s 뒤 흐름 계속(Q-H2) · 파사드 키 = 자기 모듈만) · §5.5 **씬 의존 판정 자리 하나로**(CR-K3 ↔ CR-M2 — 제품 출처가 B 판정, 검증기는 옮기고 대역이면 직접 판정, 중복 하나) · 자산 크기 출처 `ValidationOptions.asset_stats`(Q-M1 — 포트에 넣지 않음). **단계 6 결정 반영**(구현은 같은 라운드 P4-FS·FH·FP): §5.5·HH-7 모듈 원본의 `.remap`·숨김 파일 거부(RA-01·RA-09) · §5.12.3 S4-G6 멤버 초기화식 = 상수 식만 + HH-5 `instantiate`도 계측 안(RA-02) · HH-6 내보낸 빌드 = 원문 없으면 런타임 S-4 생략·CI 보증, S-5·S-6 유지(RA-03) · §7.4 S3 입구 텍스트 관문·probe가 `load()`보다 먼저(RA-06) · §5.14.10 locked 미션 진행 금지(RA-08) · §7.4 SC-5 지연 타이머도 화면에 묶기(CR-I1-1) · S2 ① HookHost 두 번 해제 · S6 새로 쥔 범위 놓기(N-G07) | P4-FD(Queen 배정) |
| 2026-12-09 | 0.9.14 | **Phase 4 단계 6 마지막 정본 문구**(Queen D-088 CR-FS1 — P4-FS 구현 대조, 반영 P4-FD(Queen 배정) — 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md` 7절, 기존 시그니처 불변·더하기만): §5.5 `list_files` 주석 = 원본 트리 원시 나열(숨김·옆 파일 포함) / 내보낸 빌드 `list_directory` · `.remap`·숨김 = 새 코드 없음(`FILE_BAD_NAME`·`SECURITY_FORBIDDEN_FILE_TYPE`, C0b `REMAP_FILE`·`HIDDEN_FILE`·`SYMLINK`) · 유일한 예외 `.DS_Store` 파일(Q-FS1) · 판정 한 곳 `ModuleRemapRules` · `ResModuleSource.is_source_tree`·`raw_collect` · 내보내기 꼴 remap만 · §5.12.3 S4-G6 = MODULE_SYSTEM `member_init` 꼴(배열·사전 문구 지움 — 코드 대조) · §5.12.4 HH-5 `get_create_log` · HH-6 로더 `source_policy`·`is_exported_build`·`get_ci_trusted_paths` · HH-7 실패 사유 `remapped` · §5.14.3 `check_hub_entry_before_load` · §7.4 S3 관문 이름·원인 `probe_failed`. **하지 않음**: 포트 파일 `core/application/ports/module_source_port.gd`의 같은 주석 한 줄(코드 — 메모에 남김) | P4-FD(Queen 배정) |
| 2026-12-11 | 0.9.15 | **Phase 5 착수 계약**(Queen D-094·D-095 — `docs/phase-reports/PHASE5_PLAN.md` "단계 0 — 계약 목록" 3·4·6·9, 반영 P5-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`, 기존 시그니처·의미 불변 — 더하기·문구만): §5.14.2 GameManager 보조 `replay_world_complete`·`get_pending_world_complete`(구현 P5-E1, 단계 0 = 스텁) · 전이표 **T6c** + T8·T10·T11 보충 · 새 규칙 **GM-8 월드 완료 흐름**(OD-26 · Q-P5-3) · §7.2 P5 화면 보조 이름(PaletteView 빛남 · BlockEditor 유령 블록 · BoardOverlay 함께 풀기 · BoardPresenter 안개 · EndingScreen — Q-P5-4·Q-P5-16) · §13 P5 행 = Core 0.2.0 → 동결 → 데이터만, Core 경계 = G-1 정의(E-11), 동결 규칙, OD-33 승인(E-12) · §13.1 P5 줄 · §1.2 O 행·부록 REQ-ARCH-001 OD-33 문구 | P5-S(Queen 배정) |
| 2026-12-12 | 0.9.16 | **Phase 5 단계 1.5 통합 수정 · Core 0.2.0**(Queen D-098 — `docs/phase-reports/PHASE5_STEP15_BRIEF.md`, 반영 P5-I0 — 반영표 `docs/phase-reports/PHASE5_NOTES_I0.md`, 기존 시그니처·의미 불변 — 더하기·문구만): GM-8 끝 화면 경로 = 허브가 탐험 HUD(UI 호스트)를 거쳐(CR-E1-1) · `get_pending_world_complete` 쓰는 곳(보상 화면 한 줄·시험·진단 — CR-E1-2) · 7.2절 BoardPresenter `fog_changed`·`set_fog_reveal`(DATA_MODEL §7.12 `fog_reveal`) + **P5 보조 이름 기록**(E1 N-E1-13 · E2 7절 · P CR-P2 · I0 연결 표시·장치 모양·목표 칩 문장) | P5-I0 |
| 2026-12-13 | 0.9.17 | **Phase 6 착수 계약**(Queen D-111·D-112 — `docs/phase-reports/PHASE6_PLAN.md` "단계 0 — 계약 목록" 3·6·7·8·10, 반영 P6-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_S.md`): **§5.8.1 `SpeechPort`(새 추상 포트 — 목록·말하기·멈추기·읽는 중, SP-1~SP-5, ADR-0025 개정)** · §4.2 `AppServices.speech`(null 허용) · §5.14.10 ProgressionService P6 API(`set_core_catalog`·`get_cosmetic`·`list_cosmetics`·`buy_cosmetic`·`equip_cosmetic`·`unequip_slot`·`get_loadout`·`pick_collectible`·`hub_collectibles`·`evaluate_achievements`·`add_play_time` — 결과 코드 `save_read_only`·`save_unavailable` 등) + 규칙 **PS-5**(업적 판정 한 곳 · 알림 = 기존 `achievement_unlocked`) · **PS-6**(읽기 전용) · **PS-7**(한 번 쓰기) · **PS-8**(장착 반영 = `get_loadout` 하나) · §5.15 AudioManager P6(`music_for`·`set_run_intensity`·`sfx_for_event`·`play_npc_voice`·`npc_voice_pitch` · `ui_press` 없음) · UIManager 새 화면 4(`character_status`·`learning_guide`·`parent_corner` push · `break_reminder` 모달 — GameState Overlay 새 값 없음) · §13 P6 행(Core 0.3.0 → 태그 → G-1′). 코드 = ProgressionService 새 메서드 스텁 · `SpeechPort` 추상 · `AppServices.speech` 필드 | P6-S |
| 2026-12-13 | 0.9.18 | **Phase 6 단계 1.5 정본 동기화**(Queen D-114·D-115 — `docs/phase-reports/PHASE6_STEP15_BRIEF.md` 5절, 반영 P6-ID(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`, 기존 시그니처·의미 불변 — 더하기·문구만): §5.11 ExecutionController `replay(program)`(다시 보여 주기 — reset 뒤 탐색 실행, 평가·보상·통계 없음 · `started_by = replay`, CR-ED-5 · Q-ED-1 · Q-CS-2, UI_UX_SPEC U-UX-16 해소 — CODING_ENGINE §6.10 같은 줄) · §5.14.10 실패 코드 `save_write_failed`(사기·입기·벗기·줍기 — 되돌림, Q-PR-2 · CR-PR-7) · 기본 꾸미기 입기 = 칸 null(N-PR-07) · 공개 보조 `all_cosmetics`·`all_achievements`·`get_achievement`(N-PR-06) · 플레이 시간 시계 멈출 때도 더함(N-PR-09) · PS-7 쓰기 실패 되돌림 · §5.15 UIManager `sfx_requested`·`request_sfx`·`get_screen`·`is_backspace_back` + 모달 Backspace ≠ 뒤로(CR-CS-7 · Q-CS-3) · AudioManager ⑤ 출력 없는 드라이버 = 재생 안 함(N-SN-16) ⑥ 끝 화면 한 곡(Q-SN-2) · §9.1 CharacterRig `set_reduce_motion`·`reset_idle_timer`(기본 = 아무것도 안 함, Q-AR-2·Q-AR-3 — 계약 파일 반영은 P6-I0) | P6-ID |
| 2026-12-14 | 0.9.19 | **Phase 6 단계 6 정본 동기화 2**(Queen D-116 · D-119 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 5절, 반영 P6-ID2(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`, 기존 시그니처·의미 불변 — 구현된 공개 이름 기록 · 문구만): §4.1 App `stop_sound_then` · `--dev-edit` · 셸이 나갈 때 정적 실행기 거둠(CR-I0-2 · BUG-0066) · §4.2 `AppServices.play_clock`(CR-I0-1) · §5.14.7 ProgressView `get_achievement_unlocked_at` · §5.14.10 ProgressionService `evaluate_achievements_after_load` · `level_progress` · `reward_level_of` · 세는 때 한 곳 `PlayTimeClock` 정적 `counts`(CR-I0-1) · §5.14.2 T6r · T6c를 HUB(일시정지 위 포함)에서도 · T14 허용 목록(CR-I0-3) · §5.15 UIManager `show_achievement_toast`(N-CS-08) · 초점 돌려주기 push(CR-I0-4 · BUG-0067) · 모달 = 0.3.1(BUG-0075) · AudioManager `stop_all_sound` · `is_any_playing`(CR-I0-2) · P6 규칙 ⑦ 구현 세부(N-SN-02·06·07·11·13) | P6-ID2 |
| 2026-12-18 | 0.9.20 | **Phase 6 단계 6 통합 정본 줄**(Queen D-120 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 8절 5, 반영 P6-I1(Queen 배정) — F2 메모 5절 요청 · F1 Q-F1-3 · Q-F1-4): §5.8.1 SP-6 읽어 줄 글 다듬기 `speech_text`(BUG-0083) · §5.14.10 PS-5 실행 시작 새 업적 = 알리기 전에 `save_now`(BUG-0086) · `MissionOffer` 스테이지 선택 화면 채움 = 0.3.1 기술 부채 → v1.1 MissionService(BUG-0071 — Q-F1-3) · §5.15 UIManager `is_overlay_open` · 화면 계약 `has_blocking_overlay`(BUG-0076) · 슬라이더 FocusRing · 넘김 영역 안쪽 링(BUG-0074 · BUG-0077 — Q-F1-4). 공개 계약 시그니처 불변(보조 줄만) | P6-I1 |
| 2026-12-21 | 0.9.21 | **Phase 7 단계 6 정본 맞춤**(Queen D-155 — `docs/phase-reports/PHASE7_STEP6_BRIEF.md` P7-T2 4 · 6번 · 3번, 반영 P7-T2(Queen 배정) — 메모 `docs/phase-reports/PHASE7_NOTES_T2.md`, ADR-0024 2026-12-19 · 2026-12-20 개정이 "ARCHITECTURE 표에는 단계 6 정본 맞춤 때 더함"으로 남긴 몫): §5.14.3 SceneManager 보조 `GROUP` · `WARMUP_METHOD` · `get_shader_keeper` · `keep_shaders_from(root)` · `get_warmup_log` · `is_holding_cover`(구현 P7-LK · P7-I1 — 지금 코드 그대로) · 화면 계약 `make_warmup() -> Node`(새 · 부모 없는 노드 → 소유 넘김 · 위반이면 경고 + 건너뜀(해제 안 함) · 그 노드가 한 틀 그려진 뒤에만 데워짐 — 단계 6 방어, 구현 P7-F와 같은 계약) · ShaderKeeper 선언(상한 512 · 앱 수명 — BUG-0094) · §7.4 SC-9(셰이더 살려 두기) · SC-10(덮개 틀 차례 · 미리 그리기) · §10.2 모듈 제작 메모 이름 `modules/*/readme.md`(MODULE_SYSTEM 2.1절 v0.7.23과 맞춤 — `export_presets.cfg` · 내보내기 결과 같음) · 저장소 경로 길이 ≤ 230자(CI `C4_paths` · 판정 PL1 경고 — D-145). 공개 계약 시그니처 불변(보조 줄 · 기록만) | P7-T2 |
| 2026-12-21 | 0.9.22 | **P7-F 구현 반영**(Queen D-159 — P7-F 메모 `docs/phase-reports/PHASE7_NOTES_F.md` 4 · 5절 · 변경 요청 CR-F-4 · 확인 요청 Q-F-1 받음, 반영 P7-T2(Queen 배정) — 메모 `docs/phase-reports/PHASE7_NOTES_T2.md` 9.4절, ADR-0024 2026-12-21 개정 줄 보충): §5.14.3 SceneManager ④ **메뉴 화면 미리 읽기**(`WARM_SCREENS` 설정 · 배움 노트 · 보코 상태 — 앱에서 처음 덮개 연출이 있는 전환의 미리 그리기 차례에 한 번 core 범위 스레드 로딩 · 노드 없음 · 기다리지 않음 · 진단 `get_warmed_screens()` · 배움 노트 탭 쪽은 처음 고를 때 짓기 — ADR-0024 "닫으면 해제"와 부딪히지 않음: 리소스만 core 범위) · 미리 그리기 ③ "그려진 뒤에만 데워짐"의 **headless 예외**(그린 틀 0 = 그린 것) · 시험 손잡이 `frames_drawn_source` · 위반 원인 다섯(`has_parent` · `in_tree` · `reused` · `freed` · `not_a_node` — 경고 code `warmup_contract`) · 진단 기록 칸(`attached` · `drawn` · `skipped`) · §7.4 SC-10 ④. 시그니처는 코드(`presentation/app/scene_manager.gd` — Core 0.3.4) 그대로, 계약 불변 · 더하기만 | P7-T2 |
| 2026-12-22 | 0.9.23 | **Core 0.3.5 새 공개 이름**(Queen D-176 — 메모 `docs/phase-reports/PHASE8_NOTES_E.md` 4절 · `PHASE8_NOTES_H.md` 5절 · `PHASE8_NOTES_G.md` 5절): §5.11 다음 문장 미리 보기 둘 · §7.2 BlockEditor · BoardOverlay · BoardPresenter 더한 이름 · 상단 바 `bind_stage`(서비스 · 스테이지 · 목표 칩이 부를 곳 — 목표 칩 신호의 인수가 번호 목록이 됨) · §5.14.3 메뉴 · 월드맵의 보코 |
| 2026-12-22 | 0.9.24 | **Core 0.3.5 단계 5**(Queen D-179 — 메모 `docs/phase-reports/PHASE8_NOTES_J.md` 4절 · `PHASE8_NOTES_K.md` 7절): §5.15 AudioManager `play_result` · `result_key`(BUG-0111) · §7.2 BoardOverlay 성공 말풍선 · 조립 루트 `CompositionRoot.missing_block_icons`(CODING_ENGINE REG-04 — 없는 아이콘 = 부팅 오류) · §9.3 마스코트 바꾸는 순서(REQ-CHAR-012, D-180) · 단계 6(D-180): §7.2 BoardOverlay `show_warning_cells`(경고 칸 테두리) · NPC 말풍선 · 남은 목표 반짝, BlockEditor의 실패 · 경고 표시 — 이름과 시험은 `PHASE8_NOTES_L.md` · `PHASE8_NOTES_M.md` |

---

## 부록 A. REQ 추적표 (QD-5 — PRD에서 이 문서가 담당인 Must REQ 전부, 83행)

근거 데이터: `docs/_shared/review/r2/out/req_coverage.json`(PRD v0.2 §4·§8.2 담당 열). "주 담당" = PRD 담당 열의 첫 문서, "공동" = 함께 담당. **보강** = R2-011에서 "부분 반영"으로 판정돼 수정 라운드 1에서 내용을 더한 행. 절 번호는 이 문서의 절(다른 문서는 이름을 붙임).

| REQ ID | 요구 | 역할 | Phase | 다루는 절 |
|---|---|---|---|---|
| REQ-BRAND-001 | 프로젝트명 | 주 담당 | 상시 | §12.1(앱 이름·창 제목 고정, PS-T) |
| REQ-BRAND-002 | 가칭 폐기 | 주 담당 | 상시 | §12.1(`check_brand.sh` — `genesis` 0건) **보강** |
| REQ-BRAND-018 | 독립 IP이자 플랫폼 | 주 담당 | P8 | §1.1 · §13 Phase 8 행(릴리스 문서에 §17 12조건 판정) · ADR-0027 |
| REQ-MODE-903 | 공통 캐릭터 계층 | 주 담당 | P2 | §9.1 · §9.2 |
| REQ-CHAR-002 | 「걷기」 | 주 담당 | P2 | §9.1 상태 표(walk) · §5.15 PlayerController |
| REQ-CHAR-003 | 「달리기」 | 주 담당 | P2 | §9.1(run) · §5.15 PlayerController · ADR-0026(Shift) |
| REQ-CHAR-004 | 「회전」 | 주 담당 | P2 | §9.1(turn) · §5.15 |
| REQ-CHAR-005 | 「점프」 | 주 담당 | P2 | §9.1(jump) · §5.15 · ADR-0026(Space) |
| REQ-CHAR-006 | 「상호작용」 | 주 담당 | P2 | §9.1(interact) · §5.15 `interacted` · ADR-0026(E·Enter·클릭) |
| REQ-CHAR-010 | 교체 가능 구조 | 주 담당 | P2 | §9 · ADR-0010 |
| REQ-CHAR-012 | 마스코트 교체 | 주 담당 | P2 | §9.2(RigFactory·`core.rig.*`) |
| REQ-CHAR-013 | 충돌 및 물리 | 주 담당 | P2 | §3.1 PlayerController · §5.15(`fell_and_recovered`) |
| REQ-CHAR-014 | 카메라 | 공동 | P2 | §3.1 CameraController · §5.15 |
| REQ-CHAR-901 | 절차적 로우폴리 자산 | 주 담당 | P2 | §9.2 · §10.1 `presentation/procedural/` · ADR-0010 |
| REQ-EXEC-007 | 실행 흐름 | 주 담당 | P3 | §3.2 원문 흐름 표 · §6.3 |
| REQ-EXEC-010 | 3D 행동 수행 | 공동 | P4 | §5.3 · §6.3 · §9.2 |
| REQ-EXEC-022 | 게임 상태 변경 안전 처리 | 공동 | P3 | §6.4 · §6.6 · §5.14.2 GM-4·GM-7 · T14 떠나기 순서·§7.1 `process_mode` 표(QD-11) · §5.11 `run_concluded`·§5.14.5 ST-1·ST-5(결과 확정 먼저, QD-12) **보강(v0.5)** |
| REQ-EXEC-901 | 시뮬레이션 우선 | 공동 | P3 | §3.2 BoardSimulation · §5.2 · ADR-0004 |
| REQ-MOD-001 | 모듈형 게임 아키텍처 | 공동 | P5 | §1.1 · §3.3 · §10.1 `modules/` |
| REQ-MOD-043 | 보안 원칙 「콘텐츠 데이터와 실행 가능한 코드를 구분한다」 | 공동 | P5 | §2.3·§2.4 R-15 · §11.2 2(씬의 실행 가능한 데이터 금지 — QD-14)·3b · §5.5 `rule_issues` · §7.4 S5 **보강(v0.5)** |
| REQ-MOD-045 | 보안 원칙 「허용된 인터페이스만 Core와 연결한다」 | 공동 | P5 | §5.5 · §5.12(§5.12.3 S4-G 문법) · §11.2 2·6(씬 트리 경로 차단 — MODULE_SYSTEM §3.6.2a) **보강(v0.5)** |
| REQ-MOD-907 | Optional Script 실행 조건 | 공동 | P5 | §5.12 · §11.2 3 |
| REQ-UI-905 | UI 배율 자동 | 공동 | P3 | §3.1 UIManager · §5.15 UIManager(`recompute_scale`) · §7.1 |
| REQ-UI-906 | 퍼즐 화면 3D 뷰 = 자기 사각형 안의 SubViewport | 공동 | P3 | §7.2 · §5.14.3 PUZZLE 행 |
| REQ-L10N-003 | 하드코딩 금지 | 공동 | P1 | §5.7 · ADR-0008 결정 6(검사 범위 정본) |
| REQ-L10N-004 | 번역 수단 | 주 담당 | P1 | §5.7 · ADR-0008 |
| REQ-L10N-901 | 번역 파이프라인 | 주 담당 | P1 | §5.7 · §5.14.8 LocalizationManager |
| REQ-L10N-902 | 번역 키 규칙 | 주 담당 | P1 | §5.7 · §5.14.8 LC-1 · DATA_MODEL §3.1 |
| REQ-L10N-903 | 모듈 번역 등록 방식 | 주 담당 | P1 | §5.7(메인 도메인) · §5.14.8 `register_module_catalogs`·LC-3 |
| REQ-ARCH-001 | 확장형 플랫폼 | 주 담당 | P5 | §1.1 · §3.3 · §13 Phase 5 · §1.2 O 행 경계(기존 규칙 어휘 안의 월드 — OD-33 승인 D-039, P5 적용 D-094)·U-AR-20 **보강(v0.5)** |
| REQ-ARCH-002 | 설계 원칙 「Clean Architecture의 의존성 분리 원칙」 | 주 담당 | P1 | §2 · §2.4(R-1 경로 풀기·R-3·R-4 허용 목록·명시적 예외 — QD-15) · ADR-0003 **보강(v0.5)** |
| REQ-ARCH-003 | 설계 원칙 「SOLID」 | 주 담당 | 상시 | §1.2(SOLID 5행) |
| REQ-ARCH-004 | 설계 원칙 「모듈형 아키텍처」 | 주 담당 | P1 | §1.2 · §10 |
| REQ-ARCH-005 | 설계 원칙 「데이터 중심 콘텐츠 설계」 | 주 담당 | P4 | §1.2 데이터 중심 · DATA_MODEL |
| REQ-ARCH-006 | 설계 원칙 「재사용 가능한 게임 시스템」 | 주 담당 | P5 | §1.2 재사용 · §9 |
| REQ-ARCH-007 | 설계 원칙 「테스트 가능한 도메인 로직」 | 주 담당 | P3 | §1.2 · §3.2 HeadlessRunner · §4.5 |
| REQ-ARCH-008 | 설계 원칙 「명확한 인터페이스와 계약」 | 주 담당 | P0 | §5 전체(§5.14 포함) · §1.2 |
| REQ-ARCH-009 | 설계 원칙 「콘텐츠와 실행 엔진의 분리」 | 주 담당 | P5 | §1.2 · §5.12 |
| REQ-ARCH-010 | Core 무수정 확장 구조 | 주 담당 | P5 | §1.2 O · §13 Phase 5(Core diff 0) — 경계 = 기존 규칙 어휘 안의 월드, 새 규칙 = Core MINOR(OD-33) **보강(v0.5)** |
| REQ-ARCH-011 | 엔진·콘텐츠 분리 | 주 담당 | P1 | §2 · §3.3 |
| REQ-ARCH-012 | Core 「GameManager」 | 주 담당 | P1 | §3.1 · §5.14.2(GameState·Route·전이표, T14·GM-7 일시정지 소유 — QD-11) |
| REQ-ARCH-013 | Core 「SceneManager」 | 주 담당 | P1 | §3.1 · §5.14.3 · §7.4(SC-8 지연 정리, S5 씬 규칙 재확인) · §7.1 `process_mode` · ADR-0024 |
| REQ-ARCH-014 | Core 「WorldManager」 | 주 담당 | P1 | §3.1 · §5.14.4 |
| REQ-ARCH-015 | Core 「StageManager」 | 주 담당 | P1 | §3.1 · §5.14.5 |
| REQ-ARCH-016 | Core 「PlayerController」 | 주 담당 | P2 | §3.1 · §5.15 PlayerController |
| REQ-ARCH-017 | Core 「CameraController」 | 주 담당 | P2 | §3.1 · §5.15 CameraController |
| REQ-ARCH-018 | Core 「InputManager」 | 주 담당 | P2 (추정) | §3.1 · §5.15 InputManager · ADR-0026 |
| REQ-ARCH-019 | Core 「AudioManager」 | 주 담당 | P6 (추정) | §3.1 · §5.15 AudioManager |
| REQ-ARCH-020 | Core 「UIManager」 | 주 담당 | P3 (추정) | §3.1 · §5.15 UIManager |
| REQ-ARCH-021 | Core 「SaveManager」 | 주 담당 | P1 | §3.1 · §5.14.7(SM-7 지문 대조·SM-8 충돌 사본·SM-9 종료 flush — QD-12·13 / SM-10 읽지 않은 상태 쓰기 0·빈 지문 = 만들기만 — v0.6 AR3-103) · §5.4 · §5.8 LK **보강(v0.5·v0.6)** |
| REQ-ARCH-022 | Core 「LocalizationManager」 | 주 담당 | P1 | §3.1 · §5.14.8 |
| REQ-ARCH-023 | Core 「ResourceManager」 | 주 담당 | P1 | §3.1 · §5.9 · §5.14.6 · §7.3 · ADR-0024 |
| REQ-ARCH-024 | Core 「EventManager」 | 주 담당 | P1 (추정) | §4.4(EV-1 이중 구독 금지) · §5.14.9 |
| REQ-ARCH-025 | 3계층 분리 | 주 담당 | P3 | §3.2 · §2.4 R-14 |
| REQ-ARCH-028 | 구조 확정 | 주 담당 | P0 | §10 · ADR-0011 |
| REQ-ARCH-901 | 저장소 루트 | 주 담당 | P1 | §10.1 · ADR-0011 |
| REQ-ARCH-903 | Autoload는 `App` 하나 | 주 담당 | P1 | §4.1(App → CompositionRoot 명시적 예외) · §4.2 |
| REQ-PLAT-001 | Target Platform 「Windows」 | 주 담당 | P8 | §11.1 · §13 Phase 8 · ADR-0025 · ADR-0027 |
| REQ-PLAT-002 | Target Platform 「Linux」(Phase 8 「Linux 빌드」) | 주 담당 | P8 | §11.1 · §13 Phase 8 · ADR-0025 · ADR-0027 |
| REQ-PLAT-003 | Target Platform 「macOS」(Phase 8 「macOS 빌드」) | 주 담당 | P8 | §11.1 · §13 Phase 8 · ADR-0025 · ADR-0027 |
| REQ-PLAT-004 | 「Game Engine: Godot Engine 4.x」(Phase 1 목표 「Godot 프로젝트 생성」) | 주 담당 | P1 | §12.1 · ADR-0001 |
| REQ-PLAT-005 | 「Programming Language: GDScript」 | 주 담당 | P1 | §12.1 · §2.4 R-9 |
| REQ-PLAT-006 | 「Rendering: Compatibility Renderer」 | 주 담당 | P1 | §11.1 · §12.1 |
| REQ-PLAT-009 | 버전 확정 절차 | 주 담당 | P0 | §12.1 · ADR-0001 |
| REQ-PLAT-010 | OS 종속 코드 격리 | 주 담당 | P1 | §11.1 · §2.4 R-16(`OS.*`·`DisplayServer.*` 접두 + 허용 목록) · §5.8(단일 인스턴스 잠금 포함) · ADR-0025 **보강(v0.5)** |
| REQ-PLAT-011 | 오프라인 플레이 | 주 담당 | 상시 | §2.3(네트워크 금지) · §11.1 |
| REQ-PLAT-012 | 외부 서비스 금지 | 주 담당 | 상시 | §12.1(외부 서비스) · §2.3 R-12 |
| REQ-PLAT-013 | 배포 패키지 | 주 담당 | P8 | §10.2 · ADR-0027 **보강** |
| REQ-PLAT-014 | 설치·실행 가이드 | 주 담당 | P8 | §13 Phase 8 · ADR-0027 결정 5(가이드 목차) **보강** |
| REQ-PLAT-901 | 엔진 고정 | 주 담당 | P1 | §12.1 · ADR-0001 |
| REQ-PERF-005 | 핵심 목표 「리소스 캐싱」 | 공동 | P1 | §5.14.6 RM-1 · §7.3 |
| REQ-PROC-006 | Phase 0 산출물 「ARCHITECTURE.md」(목표 「전체 아키텍처 설계」, STEP 2 「기술 아키 | 주 담당 | P0 | 이 문서 전체 |
| REQ-PROC-013 | Phase 0 산출물 「ADR 문서」(목표 「ADR 작성」, STEP 2 「ADR 작성」) | 주 담당 | P0 | §13.2 AD-1·대조표 · `docs/adr/` |
| REQ-PROC-014 | Godot 기술 검증 | 주 담당 | P0 | 머리 실측 G-1~G-10 · TECH_SPIKE_REPORT |
| REQ-PROC-019 | 계약 우선 | 주 담당 | 상시 | §5.14 · §13.1 **보강** |
| REQ-PROC-023 | 규칙 3 「설계 문서와 ADR을 유지한다」 | 주 담당 | 상시 | §13.2 AD-2~AD-4 **보강** |
| REQ-PROC-024 | 규칙 4 「모든 주요 기술 결정은 ADR로 기록한다」 | 주 담당 | 상시 | §13.2 AD-1·AD-5·대조표 **보강** |
| REQ-PROC-026 | 규칙 6 「Mock 기능과 실제 기능을 구분한다」 | 주 담당 | 상시 | §4.5 제품 대체 구현 vs 테스트 대역 · §2.4 R-17 · §13.0 P1 타입 스텁(제품 위치, 보고서 "미구현(스텁)") **보강** |
| REQ-SAFE-901 | 네트워크 없음(0.6.0: 새 버전 확인만 — ADR-0033) | 주 담당 | 상시 | §2.3 · §11.1 |
| REQ-SAFE-902 | 텔레메트리 없음 | 주 담당 | 상시 | §8 · ADR-0028 결정 5 |
| REQ-SAFE-906 | 외부 링크·브라우저 없음 | 주 담당 | 상시 | §2.3(`shell_open`·`shell_show_in_file_manager`) · §5.8(열기 메서드 없음) · §11.1 |
| REQ-PROC-102 | P0 게이트 「아키텍처 검토 완료」 | 주 담당 | P0 | §13.2 AD-6 · v0.5 = `ARCH_REVIEW.md` MAJOR 6건 대응(§17 v0.5 행) |
| REQ-PROC-103 | P0 게이트 「의존성 방향 명확」 | 주 담당 | P0 | §2.2 · §2.3(허용 목록·명시적 예외) · §2.4(실측 우회 경로 차단 — QD-15) |
