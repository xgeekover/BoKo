# BoKo Phase 0 — 독립 아키텍처 검토 (ARCH_REVIEW)

| 항목 | 내용 |
|---|---|
| 검토자 | **R3** — 독립 검토자(설계 문서를 쓰지 않았다. QD-6 정의) |
| 날짜 | 2026-11-29 |
| 판정 대상 게이트 | 원문 §13 Phase 0 Quality Gate "아키텍처 검토 완료"(REQ-PROC-102). 통과 기준 = **CRITICAL 0, MAJOR는 수정 또는 사용자 수용** |
| 검토한 문서(버전) | `ARCHITECTURE.md` v0.4 · `DATA_MODEL.md` v0.4 · `CODING_ENGINE.md` v0.2(§5·§6·§7·§8) · `MODULE_SYSTEM.md` v0.3(§3.6·§3.7·§6·§10) · `TECH_SPIKE_REPORT.md`(A1, 완료) · `TEST_PLAN.md` v0.2(§1·§3.9·§4) · `BRIEF.md`(D-001~D-038, §7.5 QD-1~10, §8) · `ORIGINAL_SPEC.md`(§3.2·§4·§7·§10·§13·§15·§16) · ADR 전문: 0002·0006 / 결정 절: 0003·0004·0005·0007·0009·0013·0020·0021·0024·0025·0028 / 그 밖 ADR(0001·0008·0010~0012·0014~0019·0022·0023·0026·0027)은 ARCHITECTURE가 인용한 범위만 확인(본문 정독 안 함 — 그 부분 판단은 "미확인") |
| 검토 방법 | 문서 주장 대신 "이대로 구현하면 무슨 일이 생기나"를 따졌다. 의심 가는 Godot 동작 3건은 스크래치 프로젝트(`<scratchpad>/R3/p1`, `p2` — 저장소 밖, 외부 타임아웃 `spike/tools/to`)에서 Godot **4.7.2.stable.official.ed1daf0bf** headless로 직접 실측했다(아래 R3-E1~E3) |
| 범위 밖 | KNOWN_ISSUES #1~#6, R1·R2 보고서가 이미 다룬 항목은 다시 보고하지 않았다 |

### R3 실측 (재현 방법은 각 발견에)

| # | 확인 | 결과 |
|---|---|---|
| R3-E1 | 스크립트가 **하나도 없는** `.tscn`(AnimationPlayer `autoplay` + method 트랙, AnimationTree 상태 기계 `advance_expression`)을 `load()`·`instantiate()`·트리에 붙이기 | method 트랙이 **씬 밖 절대 경로** `/root/Victim`의 `set_meta()`를 호출했고(`method_track_pwned=true`), `advance_expression = "get_node('/root/Victim').set_meta(...)"`도 실행됐다(`expression_pwned=true`). 저장된 `.tscn`에는 `GDScript`·`type="Script"`·`script = ` 줄이 **없다** → MODULE_SYSTEM §3.6.2 텍스트 검사 통과 |
| R3-E2 | `Expression`의 도달 범위 | `OS`·`Engine` 싱글톤 이름은 못 쓰지만(`Invalid named index`), 기반 노드가 있으면 `get_tree().root.get_node(...)`·`get_tree().quit(7)` 같은 **임의 메서드 사슬**이 실행된다 |
| R3-E3 | 계층 검사 R-1(`res://` 리터럴)·R-2(`class_name` 토큰)를 피하는 참조 | `core/domain/sneaky.gd`의 `const Infra = preload("../infrastructure/secret_io.gd")`(상대 경로, class_name 없음)가 동작했고, `load("uid://qnuryrwd2ku7")`(`.uid` 파일 값)로도 같은 infrastructure 스크립트가 로드됐다 |

---

## 1. 체크리스트 판정표

| # | 항목 | 판정 | 근거(요지) | 관련 발견 |
|---|---|---|---|---|
| 1 | 계층과 의존 방향 | **조건부 통과** | 4계층 규칙·금지 표가 일관되고, 문제 삼은 컴포넌트 배치가 모두 규칙을 지킨다: HeadlessRunner·InstantPresenter·VirtualClock = application(ExecutionController를 조립하므로 맞음, AR §3.2), HookHost·ModuleScriptLoader = presentation(훅 타입이 presentation에 있으므로 맞음, AR §3.3), ResourceManager = infrastructure(`AssetLoaderPort` 구현, §5.14.6), SceneManager = presentation(§5.14.3), ModuleProbe는 경로 문자열 비교로 infra→presentation 참조를 피함(§5.13). 그러나 ① App(presentation)→CompositionRoot(composition)가 규칙 파일상 금지(AR3-007) ② 자동 검사에 실측된 우회 경로가 있다(AR3-002) | AR3-002, AR3-007, AR3-019 |
| 2 | SOLID·결합도 | **조건부 통과** | 유일 Autoload `App`은 부팅·보관만 하고 규칙이 없다(ADR-0009) — god object 아님. 조립 순서(§4.2)를 따라가면 서비스 사이 순환 없음(Settings→Localization, Module→Localization, Game→Stage/World/Save, 역방향 없음). EventManager는 타입 지정 신호 8개로 범위가 좁다. 약점: 모든 화면이 `AppServices` 전체를 받는 "주입된 서비스 로케이터"(AR3-014), 같은 사실의 이중 신호(AR3-015), SceneManager의 동기 teardown(AR3-013). StageManager는 의존 9개·책임 3개로 가장 무겁다 | AR3-013, AR3-014, AR3-015 |
| 3 | 테스트 가능성 | **통과** | domain은 RefCounted·값 타입·`Callable`·`signal`만 쓰고 Node·시계·난수·파일·`await`가 금지 식별자다(AR §2.3). 포트마다 대역이 정해져 있다(§4.5 표). 결정성: 시계 = ClockPort(FakeClock/VirtualClock), 난수 = `AppConfig.random_seed` 하나, 보드 틱 = 명령 수(프레임과 무관, CE §6.7). "실패해도 exit 0" 함정은 실측(A1 §2, B5-T1)에 근거해 외부 타임아웃 + 표식 줄 + XML 요소 수 + suite별 testcase 수 + 신선도 + 판정기 자기 검증(SELF-01~12)으로 겹겹이 막는다(ADR-0002 V1~V7, ADR-0021 V8~V11) — 내가 아는 우회 경로(import 생략·fail-fast·파싱 오류 파일 건너뜀·옛 XML·진입 함수 런타임 오류 무한 대기)가 모두 판정에 걸린다. 경미한 틈: AR3-009, AR3-020, AR3-021 | AR3-009, AR3-020, AR3-021 |
| 4 | 확장성 — Core 무수정 월드 추가 | **조건부 통과** | 4개 월드(순차·반복·조건·함수/변수)의 요구는 메커닉 18종·블록 30종·목표 7종·훅 3종으로 담긴다 — **모두 Phase 3에 구현한다는 전제**(AR §13, MS §10.2 전제 표). 반박: "Core 무수정"은 **기존 어휘 안의 월드**에만 성립한다. 블록(`core/data/blocks`)·메커닉(`core/data/mechanics` + BoardSimulation 코드)·`tile_style`(presets.json 4종)·훅 종류는 모듈이 들고 올 수 없다. 5번째 월드가 새 메커닉을 원하면 Core MINOR 릴리스(mechanics.json·BoardSimulation 판정 순서·state_key·FailureInfo 카탈로그·EntityView·Core 번역·since_core)가 필요하다. 규칙을 Core가 소유하는 것은 결정성·공정성·보안상 **합리적 경계**로 보지만, PRD REQ-ARCH-001 수용 기준("블록·메커닉 레지스트리 확장을 Core diff 0으로 시연")과 정면으로 모순되고 사용자 확인 목록에 없다(AR3-006) | AR3-006 |
| 5 | 실행 엔진 견고성 | **조건부 통과** | 스택 VM(재귀·await 0, 시제품 실측) + 상태 기계 전이표(모든 칸 정의) + 실행 세대 번호 + 복사본 실행 + 표현 감시 + `is_alive()`는 연타·Stop/Reset·씬 전환 중 늦은 콜백을 잘 막는다. **무한 반복 감지(`tick mod L`)는 타당하다**: 목표 7종(DM §7.5)이 모두 스냅숏 상태(수집·엔티티 상태·자원·액터 칸)로만 정해지고, `cycle` 상태가 `t mod period`의 함수이며 모든 period가 L을 나누므로 같은 열쇠 재등장 ⇒ 이후 동작 영구 반복 ⇒ 거짓 양성 없음(제외한 `steps`·`commands`·UNTIL/FOREVER `iteration`은 한도 판정·표시에만 쓰임을 확인). 결함: 트리 일시정지 소유권·process_mode 부재로 일시정지 메뉴→나가기 교착과 거짓 표현 시간 초과(AR3-003), ENDING 중 close/종료 시 성공 유실(AR3-004), 완료 통지의 `command_seq` 미확인(AR3-008). 감지 증명의 구현 정합 장치 부재(AR3-020) | AR3-003, AR3-004, AR3-008, AR3-020 |
| 6 | 성능(저사양) | **조건부 통과**(실측 근거 없음 — 설계 방향만 판정) | 방향은 맞다: Compatibility 고정, 타일 MultiMesh(draw call 1,176→32 실측), 범위 캐시·노드 비캐시, 부팅 시 메타데이터만, 프레임 예산 200단계(M4 1.1~1.2 ms 실측). 그러나 저사양 실측 0건(D-028, A1 §12), SubViewport 비용 미측정(U-AR-14), 인터프리터 저사양 3~5배는 추정. 숨은 비용: SubViewport 물리 해상도 상한 없음·상시 갱신, 한글 동적 폰트 래스터화(AR3-017), 허브 재인스턴스(ADR-0024 결정 5 — 측정 후 예외 경로 있음) | AR3-017, AR3-018 |
| 7 | 보안·격리 | **조건부 통과** | "load()만 해도 `_static_init` 실행"을 감안한 **부팅 경로에는 코드 실행 구멍이 없다**: 부팅은 `exists()`·`get_dependencies()`·텍스트만 보고(MS §3.6.1·§6.3), 모듈 스크립트 로드는 builtin + 선언 + 첫 사용 때뿐, external은 v1에서 스캔조차 안 한다. 잘못된 모듈은 등록 전 격리, 런타임 훅 고장은 그 훅만 끈다. 그러나 ① **"씬 = 데이터"(D-030) 전제가 실측으로 거짓** — 스크립트 없는 씬이 씬 밖 임의 메서드를 부른다(R3-E1, AR3-001) ② `--import`가 import 스크립트 검사보다 먼저 돈다(AR3-010) ③ S-4 정적 검사기의 "허용 식별자" 의미가 미정(AR3-011) | AR3-001, AR3-010, AR3-011 |
| 8 | 플랫폼 격리 | **조건부 통과** | PlatformPort 한 곳 + R-16 + "기존 파일 위 rename에 기대지 않는" 원자적 저장(ADR-0007 결정 2 — 모든 rename 대상이 없는 이름이라 Windows 의미 차이와 무관함을 확인) + 소문자 ASCII 경로 + `command_or_control_autoremap` + HiDPI 입력 정의. 빠진 것: **게임 두 개 동시 실행 시 저장 덮어쓰기**(AR3-005), fsync·Windows 공유 위반 재시도(AR3-012), R-16이 열거식이라 새는 OS 질의(AR3-002). Windows·Linux 실행 동작은 전부 미실측(D-028) | AR3-002, AR3-005, AR3-012 |
| 9 | 리스크와 Phase 1 착수 준비도 | **조건부 통과** | §5.14가 Phase 1 매니저 7개 + EventManager·SettingsService·CoreDataPort의 시그니처·전이표·규칙을 이미 정해 계약만으로 착수 가능한 수준이다. 착수 전에 고칠 것: AR3-007(규칙 파일 모순 — 첫 커밋부터 L1 FAIL), AR3-002(layer_check 설계), AR3-005(저장 — P1 게이트 "저장·불러오기"), AR3-016(P3/P4 타입 스텁 목록), AR3-003 중 T14 순서·process_mode(P1 전이표 몫). 5대 리스크는 §4 | §4 |

---

## 2. 발견 목록

심각도: **CRITICAL** = 이대로 구현하면 원문 요구 위반·데이터 손실·보안 구멍·구조적 재작업 / **MAJOR** = Phase 1~3 중 재설계를 부를 결함·모호한 계약 / **MINOR** = 그 밖.

집계: **CRITICAL 0 · MAJOR 6 · MINOR 15**

### AR3-001 [MAJOR] "씬 = 데이터"(D-030) 전제가 Godot 4.7.2에서 거짓 — 스크립트 없는 모듈 씬이 씬 밖 임의 메서드를 호출한다

- **위치**: BRIEF D-030 · ADR-0006 결정 5·근거 3 · ARCHITECTURE §11.2 방어선 2·6 · MODULE_SYSTEM §3.6.2(텍스트 검사 패턴)·§3.6.3(Core가 여는 표면 목록)·§6.1(external 텍스트 씬 정책) · DATA_MODEL §9.5
- **근거**: R3-E1·E2 실측. 텍스트 `.tscn`에 `tracks/0/type = "method"`, `tracks/0/path = NodePath("/root/Victim")`, `"method": &"set_meta"` 만으로 인스턴스화 즉시(autoplay) 씬 밖 노드 메서드가 호출됐다. AnimationTree 전이의 `advance_expression`은 `Expression`이라 `get_node('/root/…')…`처럼 트리를 타고 임의 메서드 사슬을 실행한다. 두 경우 모두 §3.6.2의 검사 패턴(`[sub_resource type="GDScript"`, `[ext_resource type="Script"`, `script = `)에 걸리지 않고 `get_dependencies()`에도 `.gd`가 없다. 같은 원리로 property 트랙도 씬 밖 노드 속성을 쓸 수 있다(추정 — 실측은 method 트랙만).
- **영향**: v1은 builtin만이라 당장 피해는 "사내 작성자 리뷰"에 의존하는 수준이다. 그러나 설계는 검증기가 원문 §7 "허용된 인터페이스만 Core와 연결"(REQ-MOD-045)과 "콘텐츠 데이터와 실행 가능한 코드를 구분"을 **강제한다고 주장**하는데, 실제로는 모듈 씬이 `/root/App` → `AppServices`(저장·진행·모듈 전부)에 닿는다. HubFacade `play_scene_animation()`이 훅에서 모듈 AnimationPlayer를 재생하게 해 주므로 파사드 경계도 우회된다. MODULE_SYSTEM §6.1의 external "텍스트 씬은 텍스트 검사 통과분만 로드" 정책은 이대로면 **코드 실행 구멍**이다 — Creator SDK/`user://modules`를 켜는 순간 CRITICAL.
- **수정 제안**: 모듈 씬·리소스 검사 규칙 추가(텍스트는 BOOT `B*`·FULL, 바이너리는 FULL에서 로드 후 `SceneState`·`Animation` API로): ① Animation 트랙 `type = "method"` 금지(소리·속성 트랙만) ② `advance_expression`·그 밖 Expression 문자열을 담는 속성이 비어 있지 않으면 금지 ③ 모든 `NodePath` 값(트랙 path, `root_node`, `anim_player`, `advance_expression_base_node` 등)이 절대 경로(`/root…`)이거나 씬 루트 밖으로 나가는 `..`이면 금지 ④ `[connection]`은 금지 또는 대상 메서드 허용 목록(미확인 — 씬 밖 대상 연결 가능 여부는 실측 안 함). 오류 코드(`SECURITY_SCENE_METHOD_TRACK` 등)·고정 견본·MT 케이스 추가. D-030 문구를 "스크립트 없음 ≠ 코드 없음 — 씬은 *허용된 노드·트랙 종류만 담은* 데이터"로 고친다.
- **고칠 문서**: MODULE_SYSTEM §2.1·§3.4.9·§3.6.2·§3.6.3·§6.1·§12, ADR-0006(결정 5 + 개정 줄), ARCHITECTURE §11.2, DATA_MODEL §9.5, BRIEF D-030(Queen)

### AR3-002 [MAJOR] 계층 검사(layer_check) 설계에 실측된 우회 경로 — 의존 방향 자동 강제 주장이 성립하지 않는다

- **위치**: ARCHITECTURE §2.3(금지 식별자 표)·§2.4(R-1~R-3·R-16, "한계" 단락), ADR-0003 결정 3·4, ADR-0025 결정 3
- **근거**:
  1. R3-E3 실측: 상대 경로 `preload("../infrastructure/secret_io.gd")`와 `load("uid://…")`가 동작한다. R-1은 "`res://`로 시작하는 문자열 리터럴"만, R-2는 `class_name` 토큰만 보므로 **둘 다 통과**한다(R-11 "문자열 조립 경로"도 아님 — 리터럴이다). 4.7은 모든 스크립트에 `.uid`를 만든다(A1).
  2. application 금지 목록에 `Engine`이 없다 → `Engine.get_main_loop().root.get_node("App")`(타입 표기 없이)로 Autoload·씬 트리에 닿는다. `ClassDB`·`ResourceSaver`·`ProjectSettings`·`RenderingServer`·`AudioServer` 등도 application에서 금지되지 않는다.
  3. R-3은 `App` **식별자 토큰**만 본다 → `get_node("/root/App")` 문자열은 못 잡는다.
  4. R-16은 OS 질의 식별자 **열거(deny-list)** 라 `OS.get_version`·`OS.get_data_dir`·`OS.get_config_dir`·`OS.get_processor_name`·`OS.get_model_name`·`DisplayServer.screen_get_size`·`DisplayServer.get_name` 등이 빠진다(목록 끝 "…"·"등").
- **영향**: Phase 0 게이트 "의존성 방향 명확"과 REQ-PLAT-010 "지정 위치 밖 0건", R-8(Core 무수정) 판정이 **조용히 녹색**일 수 있다. 자동 검사가 유일한 강제 수단으로 설계돼 있어(§1.2 표 "강제 수단") 리뷰 체크리스트로 보완된다는 가정이 약하다.
- **수정 제안**: R-1을 "`preload`·`load`·`extends`·`ResourceLoader.*`·`ResourceLoader.load_threaded_request`의 **모든** 문자열 리터럴"로 넓히고 상대 경로는 파일 위치 기준으로 해석, `uid://`는 `.uid` 파일 표로 해석(해석 불가 = 위반) — 단순하게는 core·presentation에서 `uid://` 리터럴 자체를 금지. domain·application은 **허용 목록** 방식(쓸 수 있는 전역·싱글톤만 열거)으로 바꾸거나 최소한 `Engine`·`ClassDB`·`ResourceSaver`·`ProjectSettings`·`*Server`·`Thread`·`WorkerThreadPool`을 application 금지에 추가. R-3에 `"/root/App"`·`get_node("App"` 문자열 패턴. R-16은 `OS.`·`DisplayServer.` 전체를 platform 밖 금지 + 허용 목록(`OS.is_debug_build` 등). LC 견본(상대 경로·uid·Engine.get_main_loop·문자열 경로 App) 추가.
- **고칠 문서**: ARCHITECTURE §2.3·§2.4, ADR-0003, ADR-0025, TEST_PLAN §3.11

### AR3-003 [MAJOR] 트리 일시정지 소유권·process_mode 계약 부재 — 일시정지 메뉴에서 "섬으로/월드맵/메인 메뉴"를 누르면 전환이 멈출 수 있고, 긴 일시정지 뒤 거짓 표현 시간 초과가 난다

- **위치**: ARCHITECTURE §5.14.2 T14·GM-7, §6.4 일시정지 단락, §6.6 표, §7.1 상주 트리 · CODING_ENGINE §6.8(EC-W1)·§6.9 · ADR-0024 · TEST_PLAN §3.9 ES
- **근거**: 전역 `get_tree().paused = true`를 켜는 주체가 **퍼즐 화면(일시적 콘텐츠)** 이다(GM-7, CE §6.9). `process_mode = ALWAYS`가 명시된 것은 OverlayRoot·InputManager뿐(§7.1, ADR-0026 결정 3). SceneManager(`_process`에서 `load_finished` 대기, §5.14.3)와 Main(`_process`에서 `assets.poll()`·`save.poll()`, §5.14.0)은 기본 INHERIT라 일시정지 중 멈춘다. T14는 "일시정지 중 T5·T11·T12·T16 허용, 나가면 PAUSED 자동 해제"라고만 하고 **누가 `paused = false`를 하는지, Route 요청과 어떤 순서인지** 정하지 않는다. 자연스러운 구현 순서(leave_stage → close_stage → `route_requested` → SceneManager S1·S2가 퍼즐 화면 teardown → 그다음 `overlay_changed(PAUSED, false)`)에서는 해제 신호를 받을 화면이 이미 없다 → 트리는 계속 정지, 스레드 로딩 결과를 아무도 폴링하지 않음 → **로딩 화면에서 영구 정지**. 허브 일시정지(T14 HUB)는 소유자조차 없다. ES-T01(일시정지→닫기)·ES-T03(실행 중 월드로 — 일시정지 아님)은 이 경로를 시험하지 않는다.
  또 EC-W1 감시는 "**실시간** `max(8000, 8000/speed)` ms"(CE §6.8)인데 트리가 멈추면 `tick()`이 불리지 않다가 재개 첫 `tick()`에서 경과 시간을 본다 → 애니메이션 도중 일시정지 메뉴를 8초 넘게 열어 두면 재개 즉시 `presentation_timeout` → `sync_to`로 보코가 순간 이동하고 경고 로그가 남는다.
- **영향**: 원문 §5.3 "실행 중 게임 상태 변경 안전 처리"·QD-8(일시정지 메뉴 "다시 실행"/"섬으로")의 주 경로에서 멈춤. 아이는 앱을 강제 종료해야 한다.
- **수정 제안**: ① 트리 일시정지의 **유일한 소유자**를 상주 노드(Main 또는 UIManager)로 정하고 `GameManager.overlay_changed(PAUSED)`만 보고 켜고 끈다. 전이표에 "흐름 요청(T5·T11·T12·T16)은 PAUSED 해제(`overlay_changed(PAUSED,false)`)를 `route_requested` **전에** 낸다"를 규칙으로. ② §7.1에 노드별 process_mode 표(Main·SceneManager·UIManager 모달·AudioManager·DebugRoot; Main·SceneManager = ALWAYS). ③ EC-W1과 LIM-T를 같은 "잘린 dt 누적"으로(트리 정지 중 진행 없음). ④ ES 케이스 추가: 실행 중 일시정지 메뉴 → 섬으로(전환 완료·노드 잔존 0), 표현 중 일시정지 10 s → 재개(`presentation_timeout` 0).
- **고칠 문서**: ARCHITECTURE §5.14.2·§6.4·§6.6·§7.1, CODING_ENGINE §6.8·§6.9, ADR-0024, TEST_PLAN §3.9

### AR3-004 [MAJOR] ENDING(결과 연출) 중 세션을 닫거나 앱을 끄면 **이미 이룬 성공이 저장되지 않는다**

- **위치**: CODING_ENGINE §6.2(ENDING 행 `close()` → "→ CLOSED", 내부 사건 "끝 → … 완료 시 SUCCEEDED/FAILED + `run_finished`")·§6.11 · ARCHITECTURE §5.11(`close()` "실행 중이면 stop 보고서")·§5.14.5 ST-1·ST-2·§6.5 · TEST_PLAN ES-T03·T04
- **근거**: 평가·보상·진행·`save_now(&"stage_success")`는 `run_finished(report)`에서만 시작한다(ST-1). `run_finished`는 `present_outcome` 연출이 **끝난 뒤**에만 나온다. ENDING에서 `close()`는 보고서 없이 CLOSED이고(CE 표), AR 문구대로 stop 보고서를 내도 `ended_by = stopped`는 평가하지 않는다(ST-2). 시나리오: 목표 도착 → 성공 연출 중(1~2 s, 일시정지 메뉴로 트리가 멈추면 무기한) 아이가 Esc → "섬으로" 또는 창 닫기 → 별·코인·XP·미션 진행이 기록되지 않는다. ES-T03·T04는 RUNNING 중만 다룬다.
- **영향**: 아이가 푼 스테이지가 "안 푼 것"으로 남는다(데이터 손실의 한 형태). ARCHITECTURE §14 "전원이 꺼져도 별이 사라지지 않는다"와 어긋난다.
- **수정 제안**: 결과 **확정**과 결과 **연출**을 분리 — ENDING 진입 시 `run_concluded(report)`(또는 `run_finished`를 앞당김)로 StageManager가 평가·저장하고, `outcome_presented` 뒤에는 화면 상태(SUCCEEDED/FAILED, RESULT 전환)만 바꾼다. 또는 ENDING에서 `stop/reset/restart/close` 모두 "연출 건너뛰기 = 원래 결과의 `run_finished` 1회 먼저" 규칙으로 통일. EC·ES 케이스 추가(ENDING 중 close·종료 요청·일시정지 후 나가기 → 성공 저장됨).
- **고칠 문서**: CODING_ENGINE §6.2·§6.11·§13.7, ARCHITECTURE §5.11·§5.14.5·§6.5, TEST_PLAN §3.9

### AR3-005 [MAJOR] 게임을 두 개 띄우면 저장이 서로를 덮어쓴다 — 단일 인스턴스·쓰기 충돌 감지가 없다

- **위치**: ADR-0007 결정 2(고정 이름 `<doc>.tmp`·`<doc>.bak`) · ARCHITECTURE §5.4·§5.14.7(SM-1~SM-6) · ADR-0025 · DATA_MODEL §12.1
- **근거**: SaveManager는 부팅 때 한 번 읽은 메모리 진행을 "유일한 출처"로 쓰고(SM-3) 이후 통째로 다시 쓴다. 다중 인스턴스 방지·잠금·쓰기 전 변경 감지에 대한 언급이 저장소 문서 전체에 없다(R3 grep: "중복 실행·single instance·lock" 0건). 아이가 아이콘을 두 번 누르는 일은 흔하다.
- **영향**: 두 인스턴스가 모두 진행을 만들면 나중에 쓴 쪽이 다른 쪽의 별·코인·초안을 지운다. 같은 `.tmp` 이름으로 동시에 쓰면 섞인 파일이 생길 수 있다(복구 순서가 `.bak`으로 가면 직전 저장으로 후퇴). Phase 1 게이트 "저장 및 불러오기"의 신뢰 범위 밖 사례다.
- **수정 제안**: infrastructure(platform 또는 save)에 단일 인스턴스 잠금 — `user://boko.lock`(PID·시작 시각·주기 갱신 시각, 오래된 잠금 회수). 두 번째 인스턴스는 보호자 안내 후 종료하거나 SM-2 읽기 전용 모드로. FileSaveStorage는 쓰기 직전 PRIMARY의 수정 시각/내용 해시가 마지막 로드·쓰기 때와 같은지 확인하고 다르면 덮지 않는다(읽기 전용 + 안내). tmp 이름에 인스턴스 토큰. SD·IT-SL 케이스 추가.
- **고칠 문서**: ADR-0007, ARCHITECTURE §5.4·§5.14.7, ADR-0025, DATA_MODEL §12.1, TEST_PLAN §3.3·§3.7

### AR3-006 [MAJOR] "Core 무수정 확장"의 실제 경계가 PRD 수용 기준과 모순되고, 그 해석이 사용자 확인을 받지 않았다

- **위치**: PRD REQ-ARCH-001 수용 기준("확장 지점(월드 모듈·블록 레지스트리·메커닉 레지스트리)마다 시험 추가 1회를 Core diff 0으로 시연") · REQ-MOD-013 · ARCHITECTURE §1.2 O 행·§13 P5 · DATA_MODEL §6("새 메커닉은 Core 변경, A2만") · ADR-0006 결정 2·대안 표 · MODULE_SYSTEM §10.2 전제 표·§10.3 G-1
- **근거**: 블록은 `core/data/blocks/blocks.json`, 메커닉은 `core/data/mechanics/mechanics.json` + BoardSimulation 의미 코드(CE §8) + `core.visual.*`·asset_keys + Core 번역 키다. `tile_style`은 Core `presets.json`의 4종(DM §8.2.1), 훅 종류는 Core 추상 클래스 3종. 모듈이 이것들을 들고 올 길이 없고, G-1 `check_core_untouched.sh`는 `modules/` 밖 변경을 FAIL로 판정한다. 따라서 REQ-ARCH-001의 블록·메커닉 시연은 **설계상 불가능**하다. 플러그 리허설(`sky_garden`)은 기존 메커닉·L1 블록만 쓰는 사례로, 이 경계를 시험하지 않는다.
- **판단(반박의 결과)**: 4개 월드는 담긴다. 5번째 월드가 새 규칙(얼음 미끄러짐·순간이동·움직이는 발판·적 순찰 등)을 원하면 Core MINOR 릴리스가 필요하다 — mechanics.json·판정 순서·`state_key` 정합(AR3-020)·SenseResult/FailureInfo 카탈로그·EntityView·Core 번역·`since_core` 올림. 규칙을 Core가 소유하는 것은 결정성(D-005)·기준 해답 검증(D-021)·보안(D-008)을 지키는 **합리적 경계**이고, 원문 §3.2("월드나 스테이지를 추가하기 위해 Core 코드를 수정하는 구조를 만들지 않는다")를 "새 *규칙*은 월드 추가가 아니라 엔진 기능 추가"로 읽으면 위반은 아니다. 다만 그 읽기는 **해석**이며 원문 §7이 "가장 중요한 확장성 요구사항"이라 한 만큼 사용자 확인이 필요하다. 지금은 해석이 기록되지 않았고 PRD Must 수용 기준과 충돌해 Phase 5 게이트가 판정 불가가 된다.
- **수정 제안**: ① PRD 변경 표·OPEN_DECISIONS에 "Core 무수정 = 기존 규칙 어휘(메커닉·블록·목표·훅·tile_style) 안의 월드. 새 규칙 = Core MINOR"를 올려 사용자 확인 ② REQ-ARCH-001 수용 기준을 "블록·메커닉 확장 = Core **코드** diff 0(Core 데이터 JSON 추가만)" 등으로 실현 가능하게 고침 ③ 값싼 확장(별도 ADR 검토): 모듈이 기존 프리미티브(MechanicProps·InteractionRule·OnEnter·Collect·Link·Cycle)만 조합한 **파생 메커닉**(예: `lava` = `void` 성질 + 모듈 메시)과 **블록 별칭**(같은 처리기·다른 기본값)을 데이터로 선언하고, 모듈이 tile 메시를 자산으로 공급 — 검증기가 프리미티브 조합만 허용하면 결정성·보안을 지키며 5번째 월드 수요의 상당 부분이 Core 무수정이 된다.
- **고칠 문서**: PRD(REQ-ARCH-001·REQ-MOD-013·변경 표), OPEN_DECISIONS, ARCHITECTURE §1.2·§13, ADR-0006 결과 절, MODULE_SYSTEM §10.2

### AR3-007 [MINOR] `App`(presentation)이 `CompositionRoot`(composition)를 부르는데 규칙 파일이 그 방향을 금지한다

- **위치**: ARCHITECTURE §2.3 표(presentation→composition ✘)·§2.4 `layer_rules.json` `allow.presentation`(composition 없음)·§4.1·§4.2, ADR-0009 결정 1·3
- **근거**: `res://presentation/app/app.gd`는 접두 `res://presentation/`(composition 접두 `res://presentation/app/composition/`이 아님) → presentation 계층. App의 일 (1)·(3)이 `CompositionRoot.build()`·`dev_services()`다 → R-2 위반. `exceptions: []`.
- **영향**: Phase 1 첫 커밋부터 L1 FAIL(또는 구현자가 임의로 예외를 넣음).
- **수정 제안**: App을 `presentation/app/composition/` 아래로 옮기거나, `allow`에 `presentation/app/app.gd → composition` 한 줄을 `exceptions`로 명시 등록.
- **고칠 문서**: ARCHITECTURE §2.3·§2.4·§4.1, ADR-0009

### AR3-008 [MINOR] 표현 완료 통지의 `command_seq`를 아무도 확인하지 않는다

- **위치**: CODING_ENGINE §6.2 내부 사건(`command_completed(g', seq, outcome)` — g'와 상태만 확인)·§8.1 · ARCHITECTURE §5.3·§5.11
- **근거**: 같은 세대 안에서 늦게 오거나 두 번 온 완료(예: 보코 트윈과 구름 트윈이 각각 완료를 보내는 구현 실수)가 **다음 명령**을 기다리는 중에 도착하면 그 명령의 완료로 받아들여진다. 계약은 "정확히 1회"지만 이중 방어가 없다.
- **영향**: 결과는 맞지만 화면이 시뮬레이션보다 앞서 달려 애니메이션이 겹치고, 계속 누적될 수 있다(IT-CE "최종 위치 == 시뮬레이션"은 통과해도 중간 표시가 어긋남).
- **수정 제안**: 디스패처가 대기 중인 `(g, seq)`와 정확히 같을 때만 `command_completed`를 내고, 아니면 버림 + 디버그 로그. CD 테스트 1개.
- **고칠 문서**: CODING_ENGINE §6.2·§8.1·§13.5, ARCHITECTURE §5.11

### AR3-009 [MINOR] HeadlessRunner의 시간 한도가 실제 화면과 다르게 흐른다 — 기준 해답 "풀이 가능"이 `time_limit`을 보증하지 못한다

- **위치**: CODING_ENGINE §6.7·§6.12(`tick(0.016)`마다 `VirtualClock.advance(16)`)·§7.1(`max_run_ms` 스테이지 덮어쓰기 1000~)·§7.3 LIM-T · MODULE_SYSTEM §3.7 · DATA_MODEL §7.11
- **근거**: 화면에서는 `max_run_ms` 누적이 WAITING_PRESENTATION을 포함하므로 사실상 Σ(1배속 애니메이션 시간)이다. headless에서는 InstantPresenter가 동기 완료하므로 한 `tick()`에 명령 수십 개가 지나가고 시간은 16 ms만 오른다. 스테이지가 `max_run_ms`를 낮게 덮어쓰면(허용됨) CI(D-021)는 통과, 게임에서는 `time_limit` 실패가 날 수 있다. 또 `tick(delta)` 인수와 `ClockPort.now_msec()` 중 무엇이 시간원인지 이중이다(LIM-T1).
- **수정 제안**: 검증기 규칙 — 모든 기준 해답에 대해 `max_run_ms ≥ commands_executed × (가장 긴 1배속 애니메이션 길이) × 2`(아니면 `STAGE_LIMIT_TOO_TIGHT`), 또는 VirtualClock이 명령마다 명목 애니메이션 시간만큼 전진. 시간원을 하나로 정한다.
- **고칠 문서**: CODING_ENGINE §6.7·§6.12·§7.3, MODULE_SYSTEM §3.7·§3.4.7

### AR3-010 [MINOR] CI에서 import 시점 코드 실행이 모듈 보안 검사보다 먼저 일어난다

- **위치**: ADR-0021 결정 1(C1 `--import` → … → C5 모듈 CLI) · TEST_PLAN §4.1 · MODULE_SYSTEM §3.6.2-3(`SECURITY_IMPORT_SCRIPT` — "이 설정은 `--import` 때 코드를 실행")
- **근거**: 검사기가 스스로 "`import_script/path`는 `--import` 때 코드를 실행한다"고 적었는데 그 검사가 C5에 있고 `--import`는 C1이다. `@tool`이 붙은 모듈 `.gd`(R-9·S-4 위반)도 에디터를 여는 개발자 기계에서 검사 전에 돈다(추정 — 에디터 동작 미실측).
- **영향**: builtin은 저장소 코드라 현재 피해는 작지만 방어선 순서가 뒤집혀 있다. Creator SDK 도구로 갈 때 그대로 옮기면 문제다.
- **수정 제안**: C0와 C1 사이에 **엔진 밖 텍스트 사전 검사**(python `-I`: `modules/**` `.import`의 두 키, `.gd` 위치·`@tool`·`static`, 씬 텍스트 금지 패턴 — AR3-001 규칙 포함). 실패 시 `--import`를 하지 않고 중단.
- **고칠 문서**: ADR-0021, TEST_PLAN §4.1, MODULE_SYSTEM §3.6.2·§9

### AR3-011 [MINOR] Script Hook 정적 검사기(S-4)의 "허용 식별자 목록" 의미가 구현 가능한 수준으로 정의되지 않았다

- **위치**: ARCHITECTURE §5.12.3 · MODULE_SYSTEM §6.4 H-3·`module_script_rules.json` 형식 · §2.4 R-9
- **근거**: 허용 목록(`allowed_identifiers` 약 35개)에 지역 변수·매개변수·자기 메서드·파사드 메서드(`has_marker`·`spawn_effect` …)·내장 메서드(`size`·`append`)가 없다. "자기 메서드"·"지역 변수"는 허용한다고 하지만 이를 구분하려면 선언 수집과 멤버 접근의 정적 타입 추론이 필요하다. `Object` 메서드(`set_meta`·`emit_signal`·`notification`·`has_method`·`free`)·람다·`Array.map(func…)`·`$`/`%` 처리 규칙도 없다.
- **영향**: Phase 4 구현자가 토큰 수준 검사기를 만들면 거짓 양성(정상 훅 거부)이나 거짓 음성(Object 메서드로 우회)이 난다. builtin 신뢰는 리뷰가 받치므로 MINOR.
- **수정 제안**: 허용 **문법 부분집합**(문장·식 형태)을 짧은 BNF로 정의하고, 멤버 접근은 파사드·값 타입으로 정적 선언된 변수에만, Object 메서드 금지 목록과 람다 금지를 명시. 통과·거부 견본 쌍을 고정.
- **고칠 문서**: ARCHITECTURE §5.12.3, MODULE_SYSTEM §6.4·§12

### AR3-012 [MINOR] 원자적 저장의 내구성(fsync)과 Windows 공유 위반 재시도가 정해지지 않았다

- **위치**: ADR-0007 결정 2 · ARCHITECTURE §5.4·§14("전원이 꺼져도 별·꾸미기가 사라지지 않는다") · TEST_PLAN SD-T24
- **근거**: 절차는 rename 순서상 어느 시점에 끊겨도 `<doc>`/`.tmp`/`.bak` 중 하나가 남도록 잘 짜였다(모든 rename 대상이 없는 이름 — Windows 의미와 무관함을 확인). 그러나 `FileAccess.close()`가 디스크까지 내리는지(fsync)는 정하지 않았다(Godot 4.7.2 동작 미확인). 전원 차단 시 rename 메타데이터만 반영되고 새 PRIMARY 내용이 비면 복구는 `.bak`(직전 저장)으로 간다. Windows에서는 백신·색인기가 잠깐 잡은 파일 때문에 delete/rename이 공유 위반으로 실패하는 일이 흔한데 단계 4 성공·5 실패면 다음 저장까지 PRIMARY가 없다(복구 순서가 `.tmp`를 읽으므로 손실은 아님).
- **수정 제안**: 단계별 짧은 재시도(예: 3 × 50 ms)와 실패 시 상태 규칙, §14 문구를 "직전 정상 저장 이상이 남는다"로 정확히. Phase 1에 `FileAccess` flush/fsync 동작 확인 항목 추가.
- **고칠 문서**: ADR-0007, ARCHITECTURE §14, TEST_PLAN §3.3

### AR3-013 [MINOR] SceneManager가 떠나는 화면을 그 화면의 버튼 처리기 호출 사슬 안에서 동기적으로 정리한다

- **위치**: ARCHITECTURE §5.14.2(흐름 요청 → `route_requested` 동기 발신)·§7.4 S1·S2 · ADR-0024 결정 3
- **근거**: 예: 허브 게시판 버튼 처리기 → `GameManager.enter_stage()` → `route_requested` → `SceneManager.request()` → S2 ① `teardown()`(HookHost `release_all`·구독 해제·트윈 kill). `queue_free`는 지연되지만 `teardown()`은 즉시라, 처리기가 반환한 뒤 이어지는 코드는 이미 해제된 파사드·구독 위에서 돈다.
- **수정 제안**: `request()`는 세대 발급·입력 잠금만 동기로 하고 S2 이후는 `call_deferred`(다음 유휴 시점)로 미룬다고 규정.
- **고칠 문서**: ARCHITECTURE §7.4, ADR-0024

### AR3-014 [MINOR] 모든 화면이 `AppServices` 전체를 받는다 — 주입된 서비스 로케이터, 그리고 무거운 StageManager

- **위치**: ARCHITECTURE §4.2·§4.3(`setup(services: AppServices, args)`)·§5.14.5 · ADR-0009 결정 3·4
- **근거**: 화면은 `services.stage_manager.open_stage()`·`services.save.save_now()`를 GameManager 상태 기계를 거치지 않고 부를 수 있고 계층 검사는 이를 못 잡는다(presentation→application 허용). "자식에게 필요한 것만 넘긴다"는 루트가 전부 가진 뒤의 관례일 뿐이다. StageManager는 의존 9개에 세션 수명·평가 파이프라인(ST-1)·힌트를 함께 맡는다.
- **수정 제안**: 화면 종류별 좁은 입력(읽기 모델 + 허용 명령 몇 개) 또는 layer_rules에 "presentation이 부를 수 있는 application 메서드 허용표"를 둔다. StageManager에서 평가·보상·저장 파이프라인을 별도 서비스로 떼는 것을 Phase 4 전에 검토.
- **고칠 문서**: ARCHITECTURE §4.3·§5.14.5, ADR-0009

### AR3-015 [MINOR] 서비스 신호와 EventManager 중계가 같은 사실을 두 번 보낸다

- **위치**: ARCHITECTURE §5.14.0 신호 행("같은 사실을 다른 이름으로 두 번 보내지 않는다") vs §5.14.7(`write_failed` + `events.save_failed`)·§5.14.8(`locale_changed` 중계, SettingsService `changed` + `settings_changed`)
- **영향**: 두 곳을 모두 구독한 화면은 토스트·갱신을 두 번 한다. 규칙과 API가 서로 어긋나 구현자마다 다르게 쓴다.
- **수정 제안**: "presentation은 EventManager만 구독, 서비스 신호는 application 안에서만" 같은 한 줄 규칙.
- **고칠 문서**: ARCHITECTURE §4.4·§5.14.0, ADR-0009

### AR3-016 [MINOR] Phase 1 계약이 P3·P4 타입에 기대는데 "P1 타입 스텁" 목록이 없다

- **위치**: ARCHITECTURE §5.14.5(StageManager·StageSession), §5.14.7(`put_draft(stage_id, program: ProgramModel)`·`get_draft() -> ProgramModel`), §5.14.2(`StageResult`·`RewardGrant`), §13 P1 행
- **근거**: 정적 타입 GDScript는 시그니처에 나온 클래스(ProgramModel·ProgramWorldPort·BoardSimulation·PaletteSpec·ExecutionLimits·RunOptions·HintDefinition·StageResult·RewardGrant·UnlockStatus·WorldCard·ModuleRecord …)가 있어야 파싱된다. 그런데 ProgramModel·BoardSimulation은 P3다. SaveManager가 ProgramModel을 직렬화·복원하려면 BlockRegistry도 필요할 수 있는데 의존 목록에 없다.
- **수정 제안**: §13 P1 행에 "P1 타입 스텁 목록"(빈 RefCounted + `not_implemented`, Phase 보고서 Mock/스텁 표기 — 원문 §16-5·6)을 둔다. 초안 API는 `Dictionary`(`boko.program`)로 바꿔 SaveManager가 ProgramModel·BlockRegistry를 몰라도 되게 하고 변환은 StageManager가 한다.
- **고칠 문서**: ARCHITECTURE §5.14.5·§5.14.7·§13

### AR3-017 [MINOR] 퍼즐 SubViewport·한글 폰트의 숨은 비용에 상한·정책이 없다

- **위치**: ARCHITECTURE §7.2 · ADR-0020 결정 4 · PERFORMANCE_PLAN(PT-AB) · U-AR-14
- **근거**: `SubViewport.size = 사각형 논리 크기 × 캔버스 최종 배율 × render_scale` — 4K 화면·배율 1.5에서는 3D 타깃이 약 2000×1700 px 이상이 된다(저사양 내장 GPU 채움률). 보상 모달 아래·편집만 하는 동안에도 상시 갱신이다. 한글 OFL 동적 폰트는 첫 글리프 래스터화와 UI 배율 변경 때 재래스터로 끊김이 날 수 있다(추정 — 미실측).
- **수정 제안**: 품질 프리셋별 SubViewport **물리 픽셀 상한**(예: 저사양 1 MP), IDLE·모달 아래에서 갱신 빈도 정책, 폰트 사전 워밍 또는 MSDF 검토를 PT-AB·BENCH 항목에 넣는다.
- **고칠 문서**: ADR-0020, PERFORMANCE_PLAN, ARCHITECTURE §7.2

### AR3-018 [MINOR] 스크립트가 붙은 Core 씬을 백그라운드 스레드로 로드하는 동작이 미실측이다

- **위치**: ARCHITECTURE §5.14.6 RM-4(`load_threaded_request`)·§7.4 S3(`world_hub.tscn`·`puzzle_stage.tscn`·`TEST_SCENE`)
- **근거**: GDScript 리소스를 스레드에서 처음 로드·컴파일하는 경로의 안정성은 Godot 버전마다 이슈가 있었다(미확인 — 4.7.2 실측 없음). A1 스파이크는 이 경로를 재지 않았다.
- **수정 제안**: Phase 1 첫 주 스파이크 항목으로 확인. 문제가 있으면 Core 씬(스크립트 포함)은 `load_now`·사전 로드(core 범위), 모듈 자산(스크립트 없음)만 스레드 로딩.
- **고칠 문서**: ARCHITECTURE §5.14.6, TECH_SPIKE 후속(Phase 1)

### AR3-019 [MINOR] ADR-0004 결정 6 본문이 여전히 `HeadlessRunner(domain)`이다

- **위치**: ADR-0004 결정 6(l.21) vs 개정 줄(l.55)·ARCHITECTURE §3.2
- **수정 제안**: 결정 본문을 application으로 고치고 개정 줄은 이력으로 남긴다(ADR만 읽는 구현자가 domain에 두지 않게).
- **고칠 문서**: ADR-0004

### AR3-020 [MINOR] 무한 반복 감지의 정당성이 "`state_key()`가 다음 동작을 정하는 상태를 빠짐없이 담는다"에 기대는데 이를 강제하는 장치가 없다

- **위치**: ARCHITECTURE §5.2(`state_key()`) · CODING_ENGINE §5.9 · DATA_MODEL §6.3 TP-7
- **근거**: 증명 자체는 맞다(판정표 5행). 그러나 구현자가 BoardSimulation에 동작에 영향을 주는 필드를 더하고 `state_key()`에 빠뜨리면 **거짓 양성** — 정상 프로그램을 "같은 일을 끝없이 되풀이"로 끊는다(아이에게 가장 나쁜 실패). 지금 문서는 키를 스냅숏과 별도로 만드는 것처럼 읽힌다.
- **수정 제안**: `state_key()` = `snapshot().to_dict()`에서 `tick`만 `tick mod L`로 바꾼 정규 직렬화로 **정의**(별도 직렬화 금지). 속성 테스트: 무작위 프로그램 중간에서 `restore(snapshot())` 후 계속 실행한 결과 == 끊지 않은 결과.
- **고칠 문서**: ARCHITECTURE §5.2, CODING_ENGINE §5.9·§13.4, DATA_MODEL §6.3

### AR3-021 [MINOR] Logger ERROR 싱크가 `push_error`를 쓰는데 GdUnit4 `report/godot/push_error=true`는 그것을 테스트 실패로 본다

- **위치**: ARCHITECTURE §8("`push_error`는 Logger의 ERROR 싱크에서만") · ADR-0028 결정 1·4 · ADR-0002 결정 1 · TEST_PLAN §1.3
- **근거**: 저장 실패·모듈 격리 같은 **정상적인 오류 경로**를 시험하는 통합 테스트가 실제 싱크(`ConsoleLogSink`)로 조립되면 `logger.error()` → `push_error` → 테스트 실패가 된다. 어떤 프로필에서 어떤 싱크를 쓰는지 정해지지 않았다.
- **수정 제안**: `AppConfig.profile = test`에서는 `MemoryLogSink`만(`push_error` 없음)이라고 §4.2·§8에 명시하고, ERROR 수준 기대는 `MemoryLogSink`로 단언.
- **고칠 문서**: ARCHITECTURE §4.2·§8, ADR-0028, TEST_PLAN §1.3

---

## 3. 종합 판정

| 기준 | 현재 |
|---|---|
| CRITICAL 0 | **충족** (0건) |
| MAJOR는 수정 또는 사용자 수용 | **미충족** — MAJOR 6건(AR3-001~006) 모두 미처리 |

**판정: 지금 상태로는 게이트 "아키텍처 검토 완료"를 넘지 못한다.** 설계의 뼈대(계층·포트·시뮬레이션 우선·스택 VM·세대 번호·데이터 우선 모듈·엔진 밖 CI 판정)는 견고하고 구조적 재작업이 필요한 결함은 없다. 6건 모두 문서 수정으로 닫을 수 있는 크기다.

통과하려면:

| 순서 | 할 일 | 발견 | 처리 방식 |
|---|---|---|---|
| 1 | 트리 일시정지 소유자·process_mode 표·T14 순서·EC-W1 시간원 확정 | AR3-003 | 수정(A2·B1·B5) |
| 2 | ENDING 중 close/종료/나가기에서 결과 확정·저장 규칙 | AR3-004 | 수정(B1·A2·B5) |
| 3 | 단일 인스턴스 잠금 + 쓰기 전 변경 감지 | AR3-005 | 수정(A2·B5) — 또는 사용자가 위험 수용 |
| 4 | layer_check R-1 확장(상대·`uid://`)·application 금지 보강·R-3 문자열·R-16 허용 목록 방식 | AR3-002 | 수정(A2·B5) |
| 5 | 모듈 씬 검사에 method 트랙·expression·씬 밖 NodePath 규칙, D-030 문구 정정 | AR3-001 | 수정(B2·A2·Queen) — v1 한정 수용도 가능하나 external 정책 문장은 반드시 고쳐야 함 |
| 6 | "Core 무수정 = 기존 규칙 어휘 안의 월드" 해석 사용자 확인 + REQ-ARCH-001 수용 기준 정정 | AR3-006 | **사용자 결정**(Queen이 OD로 올림) |

MINOR 15건은 해당 Phase 착수 전까지 처리하면 된다. 단 AR3-007·AR3-016은 Phase 1 첫 커밋 전에 고치는 편이 싸다.

---

## 4. 가장 큰 기술 리스크 5개 (체크리스트 9)

| # | 리스크 | 근거 | 완화책 |
|---|---|---|---|
| 1 | **저사양·Windows·Linux 실측이 하나도 없다** — 30 FPS·SubViewport·Compatibility 색감·한글 폰트·rename·DPI가 모두 추정 | D-028, A1 §12, U-AR-13·14, AR3-017 | Phase 2·3 초기에 대표 저사양 기기 1대(또는 사용자 VM) 확보 결정을 앞당기고, PT-AB(SubViewport vs 전체 화면)를 Phase 3 첫 주에. 판정 불가 ≠ 통과(ADR-0023) 유지 |
| 2 | **실행 엔진–표현–화면 수명의 타이밍 경계** — 일시정지·결과 연출·씬 전환·앱 종료가 겹칠 때 멈춤·결과 유실 | AR3-003, AR3-004, AR3-008, AR3-013 | 소유자 하나(트리 일시정지), 결과 확정과 연출 분리, `(g, seq)` 완전 일치, 전환 지연 실행. ES 퍼즈 테스트(ES-T06)에 일시정지·ENDING·close·quit을 섞는다 |
| 3 | **콘텐츠 신뢰 경계가 "스크립트 유무"로만 그어져 있다** — Godot 씬은 스크립트 없이도 메서드 호출·Expression을 실행 | AR3-001(R3-E1·E2 실측), AR3-010, AR3-011 | 씬 노드·트랙·속성 허용 목록 방식 검사, import 전 사전 검사. external(Creator SDK)은 이 검사기가 완성·감사되기 전까지 계속 금지 |
| 4 | **자동 검증 도구 자체의 정확성과 Phase 1 부담** — layer_check·S-4 스캐너·CI 판정기(V1~V11·R·SELF)·모듈 CLI를 Phase 1~3에 직접 만들어야 하고, 도구의 구멍이 곧 게이트의 구멍 | AR3-002(R3-E3 실측), AR3-011, ADR-0021 | 도구마다 위반 견본 쌍(LC·SELF·MT)을 먼저 쓰고 도구를 나중에 쓰는 순서, Phase 1 범위에 "판정기 자기 검증 통과"를 명시 |
| 5 | **확장성 약속의 해석 차이** — "새 월드 = Core 무수정"이 기존 규칙 어휘 안에서만 성립 | AR3-006 | 사용자 확인, 파생 메커닉·블록 별칭 데이터 확장 ADR 검토, Phase 3에 18 메커닉·30 블록 전부 구현(이미 계획) |

**Phase 1 착수 준비도**: §5.14 계약(매니저 7개 시그니처·GameManager 전이표 T1~T18·SceneManager 전환 S1~S7·SaveManager SM-1~6·LocalizationManager LC-1~4·CoreDataPort)과 §4.5 대역표, ADR-0002/0021 CI 판정으로 원문 §13 Phase 1 게이트(실행·씬 전환·저장/불러오기·다국어 전환·자동 테스트)를 **계약만으로 시작할 수 있다**. 시작 전 처리 권장: AR3-007(규칙 파일 모순), AR3-002(검사기 설계), AR3-005(저장), AR3-016(타입 스텁), AR3-003의 T14 순서·process_mode 부분.

---

## 5. 변경 이력

| 날짜 | 내용 |
|---|---|
| 2026-11-29 | 최초 작성(R3). 판정표 9항목, 발견 21건(CRITICAL 0 · MAJOR 6 · MINOR 15), R3 실측 3건(R3-E1~E3, Godot 4.7.2 headless, 저장소 밖 스크래치) |

---

## 6. 재검증(2026-11-29)

| 항목 | 내용 |
|---|---|
| 검토자 | R3(같은 독립 검토자 — 수정 라운드 2의 수정자 G1·G2가 아님) |
| 입력 | `docs/_shared/review/FIX_ROUND_2.md`(QD-11~15) · ARCHITECTURE **v0.5** · DATA_MODEL **v0.5** · MODULE_SYSTEM **v0.4** · CODING_ENGINE **v0.3** · TEST_PLAN **v0.3** · PERFORMANCE_PLAN **v0.3** · ADR-0004·0006·0007(개정 줄)·OPEN_DECISIONS OD-33·PRD REQ-ARCH-001 |
| 방법 | 고쳤다는 주장 대신 현재 본문을 직접 읽었다. 내 실측 견본을 새 규칙에 대 보고(R3-E1 → MODULE_SYSTEM §3.6.2 ②, R3-E3 → ARCHITECTURE §2.4 R-1), 새 규칙이 놓칠 만한 경로 1개를 Godot 4.7.2 headless로 추가 실측했다(R3-E4·E5, 스크래치 `<scratchpad>/R3/p3`, 외부 타임아웃) |
| 본문 | §1~§5는 고치지 않았다 |

### 6.1 추가 실측

| # | 확인 | 결과 |
|---|---|---|
| R3-E1′ | R3-E1 원본 `mod_scene.tscn`에 새 §3.6.2 ② 텍스트 규칙(§3.6.2a 허용 목록)을 글자 그대로 적용(python `-I` 간이 검사기) | **9건 거부** — `SECURITY_SCENE_FORBIDDEN_TYPE`(AnimationTree 노드 1 + AnimationNode* 리소스 5), `SECURITY_SCENE_METHOD_TRACK` 1, `SECURITY_SCENE_EXPRESSION` 1, `SECURITY_SCENE_PATH_ESCAPE`(`/root/Victim`) 1. 서로 독립인 규칙 넷이 각자 잡는다 |
| R3-E3′ | R3-E3 견본에 새 R-1 적용(문서 규칙 대조) | `preload("../infrastructure/secret_io.gd")` → 정규화 `res://core/infrastructure/…` → domain→infrastructure 위반. `load(<변수>)`(uid 문자열을 변수로) → core에서 R-11 위반. `load("uid://…")` 리터럴 → uid 표로 풀어 판정. **`.gd` 경로는 막힌다** |
| **R3-E4** | `.tscn`의 `[ext_resource type="Script" uid="<A의 uid>" path="res://presentation/ok.gd"]` — **uid와 path가 다른 파일**을 가리킴 | Godot는 **uid를 우선**한다: 실제로 붙은 스크립트 = `res://core/infrastructure/secret.gd`. `ResourceLoader.get_dependencies()`는 `"uid://…::::res://presentation/ok.gd"`(path 글자)를 준다 |
| **R3-E5** | 모듈 씬 `modules/m/scenes/hub.tscn`의 `[ext_resource type="PackedScene" uid="<Core 씬 uid>" path="res://modules/m/scenes/prop.tscn"]` + 인스턴스 노드 | `get_dependencies()` = 모듈 안 경로 `prop.tscn`만, 텍스트도 모듈 안 경로만 보인다. 그런데 `SceneState.get_node_instance()` = **`res://presentation/core_screen.tscn`**, 인스턴스화하자 그 **Core 씬의 스크립트 `_ready()`가 돌아** 씬 밖 `/root/Victim`에 표지를 남겼다(`true`) |

### 6.2 AR3 ID별 판정

| ID | 원 심각도 | 재검증 판정 | 근거(file:절) |
|---|---|---|---|
| AR3-001 | MAJOR | **해소** — 단, uid로 다른 파일을 끌어오는 잔여 경로는 AR3-101(MAJOR)로 따로 | D-030이 "실행할 수 없는 데이터"로 강화되고 허용 목록 방식이 됐다(MODULE_SYSTEM §3.6.2 ②-1~6·§3.6.2a, 오류 코드 §3.4.9 `SECURITY_SCENE_METHOD_TRACK`·`EXPRESSION`·`CONNECTION`·`PATH_ESCAPE`·`FORBIDDEN_TYPE`·`FORBIDDEN_PROPERTY`). 바이너리·런타임은 `SceneState`·`Animation` API로 같은 규칙을 다시 적용한다(§3.6.2 ④, E-13). 월드 진입 시 인스턴스화 **전에** 재확인한다(§3.6.2 ⑤, ARCHITECTURE §7.4 S5). external 정책에도 같은 규칙이 붙었다(§3.6.2 ⑥, §6.1). R3-E1′에서 원본 견본이 거부됨을 확인했다. 회귀 MT-180(원본 재현)~190, IT-MR-05(TEST_PLAN §2.4·부록). ADR-0006 개정 줄도 맞다 |
| AR3-002 | MAJOR | **부분 해소** — `.gd`는 해소, `.tscn`/`.tres`의 uid·path 불일치 경로가 남음(→ AR3-101) | ARCHITECTURE §2.3 domain·application 전역 **허용 목록**(`allowed_globals`) · §2.4 R-1 경로 풀기(상대·`uid://`, 풀 수 없는 uid = 위반) · R-3 보강(`"/root"`·`get_tree().root`·`Engine.get_main_loop` — presentation/app 밖 금지) · R-16 `OS.*`·`DisplayServer.*` 접두 규칙 + 허용 목록 · LC-T20~T27. 다만 알고리즘 4번(`.tscn`/`.tres`)은 여전히 `[ext_resource … path="…"]`의 **path만** 비교한다. R-1이 만든 uid 표를 쓰지 않는다(R3-E4) |
| AR3-003 | MAJOR | **해소** | 트리 일시정지 소유 = GameManager, 적용 = Main 하나(ARCHITECTURE §5.14.2 GM-7, 계층 검사 R-18). 떠나는 순서 ①~④가 고정됐다(T14: 오버레이 닫기 → `close_stage`(stop·close) → **해제** → `route_requested`). 노드별 process_mode 표(§7.1 — App·Main·SceneManager·UIRoot·Overlay = ALWAYS, ContentRoot·PuzzleStage = 명시적 PAUSABLE). 감시 시간 = 잘린 dt 누적이고 pause 중에는 세지 않는다(CODING_ENGINE §6.8 EC-W2). 회귀 ES-T10·T11·T12, LC-T26. 상호작용 점검: `stop()`·`close()`는 동기라 트리가 정지된 채 불려도 끝난다(CE §6.9). 해제 뒤 오는 `resume(&"menu")`는 CLOSED에서 무시된다. 문제 없음 |
| AR3-004 | MAJOR | **해소** | ENDING 진입 즉시 `run_concluded(report)` → StageManager가 **같은 호출 안에서** 평가·보상·`save_now`를 끝낸 뒤 연출을 시작한다(CE §6.2 EC-END1, ARCHITECTURE §5.14.5 ST-1). 떠나는 모든 길에서 `run_finished`는 정확히 1회다(EC-END2). 시도 ID 멱등(ST-5, EC-END3). 창 닫기 = `auto_accept_quit=false` → T16 flush 후 종료(SM-9, §4.1 App (4)). 회귀 EC-T37, ES-T13·T14, IT-SL-09·10, IT-SM-11. 상호작용 점검: Flow가 연출 중에 이미 RESULT가 되지만(T8 v0.5), T14·T11이 RESULT를 허용하고 닫는 중의 `run_finished`로는 모달을 열지 않는다(T8). 맞물린다 |
| AR3-005 | MAJOR | **해소** — 딸린 MINOR 2건(AR3-103·104) | 1층 = 단일 인스턴스 잠금(ARCHITECTURE §5.8 LK-1~LK-7). 디렉터리 배타 생성은 G-12 실측, PID 대신 하트비트를 쓰는 것은 G-11 실측이 근거다. 잠금은 조립 순서 맨 앞에서 잡고(§4.2), held면 저장·설정 I/O 0(LK-5). 2층 = 쓰기 전 지문 대조 + 충돌 사본(§5.14.7 SM-7·SM-8, §5.4 `write_text_atomic(…, expected_fingerprint)`). 회귀 IT-SL-11·12, SD-T25·T26. 상호작용 점검: 노트북 잠자기 뒤 잠금을 잃어도(LK-7) SM-7이 덮어쓰기를 막는다. ENDING 즉시 저장(ST-1)도 같은 `save_now` 경로라 충돌 시 사본으로 간다(SM-8). 일시정지 중에도 Main(ALWAYS)이 하트비트를 돌린다. 이 셋의 상호작용에서 새 결함은 찾지 못했다 |
| AR3-006 | MAJOR | **사용자 결정으로 남는 것이 맞다** | 경계("기존 규칙 어휘 안의 월드, 새 규칙 = Core MINOR")가 ARCHITECTURE §1.2 O 행, ADR-0006 결과 절, MODULE_SYSTEM §10.2 머리에 명시됐다. OD-33은 "Phase 0 승인 때" 결정이고, 무응답이면 게이트 ② 판정이 보류된다(OPEN_DECISIONS §0.2). QD-3과 맞다. PRD REQ-ARCH-001 수용 기준도 "설계상 불가능"을 인정하고 ②로 고쳐 사용자 확인 대기에 올렸다. 원문 해석의 문제라 문서만으로 닫을 수 없으니 이 처리가 옳다. 남은 문구 어긋남 1건은 AR3-105 |
| AR3-007 | MINOR | 해소 | §2.3 명시적 예외 1건 + §2.4 `exceptions` 첫 등록, LC-T24 |
| AR3-008 | MINOR | 해소 | CE §8.1 CD-2·§6.2 EC-SEQ1(`(g, seq)` 완전 일치, 대기 정보를 먼저 비움), CD-T11·EC-T35 |
| AR3-009 | MINOR | 해소 | CE §6.12·§7.3 LIM-T6~T8(명령마다 명목 1배속 표현 시간을 앞당김, 시간원 하나, headless 누적 ≥ 화면 누적), IT-CE-14·15, EC-T38·T39 |
| AR3-010 | MINOR | 해소 | CI C0b `pre_import_check.py`가 `--import` **전**에 돈다(TEST_PLAN §4.1 C0b·PI, MODULE_SYSTEM §3.6.2 ③·§9), SELF-14 |
| AR3-011 | MINOR | 해소 | 허용 문법 부분집합 + Object 메서드 금지(ARCHITECTURE §5.12.3 S4-G1·G2), MT-190 견본 쌍 |
| AR3-012 | MINOR | 해소(fsync는 Phase 1 실측 대기) | 재시도 SD-T27. 보장 문구를 "직전 정상 저장 이상"으로 정확히 고쳤다(§5.4). fsync 미확인은 G-13·U-AR-21로 정직하게 남겼다 |
| AR3-013 | MINOR | 해소 | §7.4 S1만 동기, S2부터 `call_deferred` + 세대 확인(SC-8) |
| AR3-014 | MINOR | 부분 해소(수용 가능) | R-19 = presentation에서 흐름·저장 **쓰기 메서드 이름** 금지(이름 기반이라 우회 여지는 있다. AppServices 통째 주입 자체는 그대로). StageManager 분리는 하지 않았다. v1에는 충분하다고 본다 |
| AR3-015 | MINOR | 해소 | §4.4 EV-1(중계되는 사실은 presentation이 EventManager 쪽만 구독) |
| AR3-016 | MINOR | 해소 | §13.0 P1 타입 스텁 목록, 초안 API = `Dictionary`(§5.14.7) |
| AR3-017 | MINOR | 해소(측정은 계획) | PERFORMANCE_PLAN §5.10 SV-1 픽셀 상한(1.0·2.1·3.7 MP)·갱신 정책, PB-T10, BENCH-10(한글 폰트) |
| AR3-018 | MINOR | 해소(실측 대기) | §5.14.6 RM-4 미실측 주의 + 대체 경로, U-AR-19 Phase 1 첫 주 |
| AR3-019 | MINOR | 해소 | ADR-0004 결정 6 본문 = application |
| AR3-020 | MINOR | 해소 | §5.2 `state_key() == canonical(snapshot().to_dict()에서 tick만 tick mod L로)` — 별도 직렬화 금지, SIM-T52~T54·VM-T45 |
| AR3-021 | MINOR | 해소 | TEST_PLAN DT-12(test 프로필 = 기록 전용 싱크), SELF-13, ADR-0028 |

### 6.3 새 발견

#### AR3-101 [MAJOR] `.tscn`/`.tres`의 `ext_resource`는 **uid가 path보다 우선**한다. path만 보는 계층 검사와 모듈 의존 검사를 uid로 피해 다른 파일(Core 스크립트·Core 씬 포함)을 끌어올 수 있다

- **위치**: ARCHITECTURE §2.4 알고리즘 4번(`.tscn`/`.tres`의 `[ext_resource type="Script" path="…"]`만 비교 — R-1의 uid 표를 쓰지 않음). MODULE_SYSTEM §3.6.2 ①(`get_dependencies()`로 모듈 밖 의존 판정 → `SECURITY_SCENE_EXTERNAL_DEPENDENCY`)·②-2(인스턴스 노드는 "대상 파일을 같은 규칙으로 검사" — 대상을 path로 정함). §3.6.2 ④·⑤ `probe_scene()`이 인스턴스된 PackedScene까지 따라가는지는 정해지지 않았다
- **근거**: R3-E4·E5 실측. Godot 4.7.2는 `ext_resource`의 `uid`가 풀리면 `path`를 무시한다. `get_dependencies()`도 path 글자를 돌려준다. 그래서 모듈 씬 텍스트·의존 목록에는 모듈 안 파일만 보이는데, 실제로는 **Core 씬을 인스턴스화해 그 스크립트가 돈다**(E5: `_ready()`가 씬 밖 노드에 표지). presentation 씬이 infrastructure 스크립트를 붙이는 것도 같은 방법으로 계층 검사를 통과한다(E4).
- **현실성**: 일부러 꾸밀 때만의 문제가 아니다. 모듈 폴더를 복사해 새 월드를 만들면(MODULE_SYSTEM §10.1 1단계가 권하는 방식이다) 복사본 씬의 `ext_resource` uid는 **원본 모듈 파일**을 가리킨 채 남는다. 그러면 새 모듈은 검증을 통과하면서도 몰래 다른 모듈 자산에 의존한다. REQ-MOD-014 모듈 독립성, 원문 §7 "허용된 인터페이스만"을 데이터가 피하는 경로다. external(Creator SDK)에서는 모듈 데이터로 Core 스크립트를 실행하는 길이 된다.
- **영향**: AR3-001·002 수정의 핵심 주장("씬 밖·모듈 밖에 닿는 데이터 0", "uid를 풀어 판정")이 리소스 파일에서 성립하지 않는다.
- **수정 제안(작다)**: ① layer_check 4번과 MODULE_SYSTEM ①·②-2에서 `ext_resource`의 대상 = **uid를 먼저 풀고**(R-1의 uid 표, 런타임은 `ResourceUID.text_to_id`·`get_id_path`), **uid와 path가 다른 파일이면 오류**(`SECURITY_SCENE_UID_MISMATCH` / layer 위반)로 한다. 풀 수 없는 uid는 path로 판정한다(Godot의 대체 동작과 같게). ② `probe_scene()`·월드 진입 재확인(⑤)은 인스턴스된 PackedScene을 **재귀로** 같은 규칙에 넣고, 인스턴스 대상의 실제 경로(`SceneState.get_node_instance().resource_path`)가 모듈 안인지 확인한다. ③ 견본 쌍(E4·E5 원본)을 LC·MT에 추가한다.
- **고칠 문서**: ARCHITECTURE §2.4, MODULE_SYSTEM §3.6.2·§3.4.9·§12, TEST_PLAN LC·MT

#### AR3-102 [MINOR] 씬 허용 목록과 가져온 `.glb`·중첩 인스턴스의 관계가 정해지지 않았다

- **위치**: MODULE_SYSTEM §3.6.2a(노드 허용 16종 — `Skeleton3D`·`BoneAttachment3D` 없음, `Camera3D`·`DirectionalLight3D` 거부), §3.6.2 ②-2(".glb는 ext_resource PackedScene으로 허용")·④·⑤
- **근거**: 텍스트 검사기는 `.glb`를 읽지 못한다. glTF 가져오기는 리그가 있으면 `Skeleton3D`, 카메라·빛이 있으면 `Camera3D`·`DirectionalLight3D`를 만든다. 그 내용을 어느 단계가 어떤 규칙으로 보는지 정하지 않았다. 재귀로 본다면 리그 있는 소품·움직이는 장식이 모두 거부되고, 보지 않는다면 검사 밖에 남는다.
- **수정 제안**: 가져온 씬은 FULL·R에서 `SceneState`로 재귀 검사한다고 명시한다(AR3-101 ②와 같은 장치). 허용 목록에 `Skeleton3D`·`BoneAttachment3D`(스크립트·식 없는 변형 전용)를 넣을지 정하거나, "가져오기 설정에서 카메라·빛 제거"를 작성 가이드(§10)에 넣는다.
- **고칠 문서**: MODULE_SYSTEM §3.6.2·§3.6.2a·§10

#### AR3-103 [MINOR] SaveManager가 "읽지 않은 상태"(held·부팅 실패)에서 쓸 때의 동작이 없고, `expected_fingerprint`의 빈 값이 "대조 생략"을 뜻한다

- **위치**: ARCHITECTURE §5.4(`write_text_atomic(doc, text, expected_fingerprint: String = "")` — 비어 있으면 비교하지 않음)·§5.14.7 SM-1·SM-7·LK-5(held면 `load_or_create()`를 부르지 않음)·T16(`save.flush()`)
- **근거**: held 인스턴스는 SaveManager를 읽지 않은 채 BOOT_ERROR → T16 → `flush()`로 끝난다. 지금은 "더러울 때만 쓴다"는 우연에 기대어 안전하다. 어떤 경로든 그 상태에서 `mark_dirty`·`save_now`가 불리면 기억한 지문이 `""`이라 **대조 없이** 기본 SaveData로 PRIMARY를 덮을 수 있다. 2층 방어가 정확히 그 상황에서 꺼지는 셈이다.
- **수정 제안**: SaveManager에 명시 상태 `NOT_LOADED`(쓰기 = `ERR_UNAVAILABLE`, flush = no-op)를 둔다. PRIMARY 쓰기에는 빈 지문을 금지한다(없는 파일 = `"absent"` 토큰). 설정 쓰기만 지문 없는 별도 메서드로 둔다.
- **고칠 문서**: ARCHITECTURE §5.4·§5.14.7, TEST_PLAN SD

#### AR3-104 [MINOR] "두 번째 인스턴스는 `user://`에 아무것도 쓰지 않는다"(LK-5)가 엔진 수준에서 성립하지 않는다

- **위치**: ARCHITECTURE §4.2·LK-5, §8("Godot 파일 로그 `debug/file_logging/enable_file_logging`도 켠다"), TEST_PLAN IT-SL-11(기대: B가 "로그 파일에 쓴 바이트 0")
- **근거(추정 — 엔진 동작, 미실측)**: Godot 파일 로그는 스크립트가 돌기 전 엔진 시작 때 `user://logs/godot.log`를 열고, 이전 로그를 돌려 이름을 바꾼다(회전). 두 번째 인스턴스가 첫 인스턴스의 열린 로그를 돌리거나(Windows에서는 실패·잠금 가능) 새로 쓴다. 진행 저장과는 무관하지만 IT-SL-11의 기대값은 실제와 어긋나 거짓 실패를 낼 수 있다.
- **수정 제안**: IT-SL-11의 "로그 파일"을 `boko.log`(FileLogSink)로 한정하고 엔진 로그는 예외로 적는다. 또는 Godot 파일 로그 경로를 인스턴스별 이름으로 바꿀지 Phase 1에 실측해 정한다.
- **고칠 문서**: ARCHITECTURE §5.8 LK-5·§8, TEST_PLAN IT-SL-11

#### AR3-105 [MINOR] REQ-ARCH-001 ②의 "Core **코드** 변경 없이 새 메커닉"과 ARCHITECTURE §1.2의 "새 규칙 = BoardSimulation 판정 순서 변경(Core MINOR)"이 같은 말이 아니다

- **위치**: PRD REQ-ARCH-001 수용 기준 ② vs ARCHITECTURE §1.2 O 행·ADR-0006 결과 절
- **근거**: 새 *의미*를 가진 메커닉은 BoardSimulation 코드가 필요하다. 코드 없이 되는 것은 기존 프리미티브(MechanicProps·InteractionRule 등)를 조합한 메커닉뿐이다. ② 시연이 어느 쪽인지 정하지 않으면 Phase 5 판정에서 다시 해석이 갈린다.
- **수정 제안**: ② 시연 대상을 "기존 프리미티브만 조합한 메커닉 1개 + 같은 처리기의 블록 1개(Core 데이터만)"로 적는다. 새 의미 메커닉은 OD-33에 따라 Core MINOR이다. OD-33 답과 함께 정리하면 된다.
- **고칠 문서**: PRD REQ-ARCH-001(Queen·F7 몫), ARCHITECTURE §1.2

### 6.4 최종 판정

| 기준 | 재검증 결과 |
|---|---|
| CRITICAL 0 | **충족**(0건) |
| MAJOR는 수정 또는 사용자 수용 | **미충족 — 2건 남음**: ① **AR3-101**(새 MAJOR, 미수정 — uid가 path보다 우선하는 경로. AR3-001·002 수정의 잔여) ② **AR3-006**(사용자 결정 OD-33 — 처리 방식은 옳고 답만 남음). AR3-001·003·004·005는 해소, AR3-002는 `.gd` 부분은 해소이고 리소스 파일 부분이 AR3-101로 넘어갔다 |

**판정: 게이트 "아키텍처 검토 완료"는 아직 넘지 못한다.** 넘는 조건은 둘이다. (1) AR3-101 수정 — 규칙 1개(uid를 먼저 풀고 uid·path 불일치 = 오류) + probe 재귀 + 견본 2쌍, 문서 3곳이면 되는 작은 수정이다. 또는 사용자가 v1 builtin 한정으로 위험을 이름 지정해 수용한다. (2) 사용자의 OD-33 답. 둘이 끝나면 CRITICAL 0 · 남은 MAJOR 0으로 기준을 충족한다. MINOR AR3-102~105는 해당 Phase 착수 전까지 처리하면 된다(AR3-103·104는 P1 저장·잠금 구현 전에 하길 권장).

수정 라운드 2의 질은 높다. 내 MAJOR 5건 각각에 원본 재현 회귀 테스트가 붙었고, 일시정지 소유권·ENDING 즉시 저장·단일 인스턴스 잠금·지문 대조 사이의 상호작용에서 새 결함은 찾지 못했다(AR3-103은 기존 빈 기본값의 함정, AR3-104는 엔진 로그 범위 문제다).

---

## 7. 좁은 재검증 V1(2026-11-29)

| 항목 | 내용 |
|---|---|
| 검증자 | V1(좁은 범위 반증 검증자 — 설계·수정에 참여하지 않음. R3·G3와 다른 사람) |
| 대상 | 수정 라운드 2-보충(G3)이 "고쳤다"고 보고한 AR3-101(MAJOR)·102·103·104(MINOR) |
| 입력 | MODULE_SYSTEM **v0.5** §0 E-14~E-16·§3.4.9·§3.6.2 ①~⑥·§3.6.2a·§10.1(1-b·5)·§12.3 MT-191~194·§14.1 U-MS-18 · ARCHITECTURE **v0.6** G-14~G-16·§2.4 알고리즘 2·4(R-1·R-7)·§5.4·§5.5·§5.8 LK-5·§5.14.7 SM-7~SM-10·§8·§12.1 · DATA_MODEL §12.1·§12.5 · TEST_PLAN **v0.4** LC-T28·T29·SD-T16·SD-T28·IT-SL-11·PS-T15·§3.17 · ADR-0003·0006·0007·0025 개정 줄 · 스크래치 `<scratchpad>/R3/p3`(원 견본)·`<scratchpad>/G3/`(수정자 실측) |
| 방법 | 주장을 **반박하려고** 규칙 문장을 "실제 구현자가 글자대로 구현한다"고 보고 대 보았다. 구멍 후보는 Godot **4.7.2.stable** headless로 실제 동작을 확인했다 — 스크래치 `<scratchpad>/V1/`(`p`·`x`·`y`·`z`·`log_*`·`lg` 프로젝트), 모든 호출에 외부 `timeout`, `HOME`을 스크래치로 돌려 `user://` 격리, 프로젝트 루트에 `project.godot`를 만들지 않음. `<scratchpad>` = `<scratchpad>` |
| 본문 | §1~§6은 고치지 않았다. 이 절만 덧붙였다 |

### 7.1 실측 (V1-E1 ~ V1-E6)

**V1-E1 — `ext_resource` 변형 12종**(`<scratchpad>/V1/p`, `v1_run.gd`·`v1_num.gd`: 각 씬을 `get_dependencies()` → `load()` → `SceneState.get_node_instance()` → `instantiate()`·트리 부착, 씬 밖 `/root/Victim`의 표지로 스크립트 실행 확인). "B ①" = MODULE_SYSTEM §3.6.2 ①(엔진 `get_dependencies()` + `ResourceUID`), "F·R" = ④·⑤ 재귀 `SceneState`, "LC 4" = ARCHITECTURE §2.4 알고리즘 4(파일 텍스트를 읽는 규칙 문장 그대로)

| # | 변형(presentation 씬 → infrastructure 스크립트 / 모듈 씬 → Core 씬) | Godot 4.7.2 실제 동작 | `get_dependencies()` 항목 | B ① | F·R | LC 4(글자대로) |
|---|---|---|---|---|---|---|
| 1 | **R3-E4 원본** `uid="<secret.gd>" path="res://presentation/ok.gd"` | secret.gd가 붙음 | `uid://…::::res://presentation/ok.gd` | — | — | **거부**(`uid-mismatch` + presentation→infrastructure) |
| 2 | **R3-E5 원본** 모듈 `uid="<core_screen>" path="…/m/scenes/prop.tscn"` | Core 씬 인스턴스·`_ready()` 실행 | `uid://…::::res://modules/m/scenes/prop.tscn` | **거부**(UID_MISMATCH + EXTERNAL_DEPENDENCY) | **거부**(instance_of = `res://presentation/core_screen.tscn`) | **거부**(R-7) |
| 3 | **path 칸에 uid**: `path="uid://<secret>"`(uid 칸 없음) / 모듈 `path="uid://<core_screen>"` | **uid의 파일이 붙음·인스턴스됨**(표지 `secret_ran_pa_pathuid`) | `uid://…` **한 조각**(`::` 없음) | 거부 — 단 규칙 문장이 아니라 "모듈 루트 밖" 접두 판정 덕(문장은 `"<uid>::<type>::<path>"` 꼴만 다룸) | 거부 | **통과** — "uid가 없으면 path가 대상"이고 `uid://…`는 어느 `layers` 접두에도 속하지 않아 "계층 비교를 하지 않는다" |
| 4 | **상대 path** `path="../core/infrastructure/secret.gd"` / 모듈 `path="../../../presentation/core_screen.tscn"` | **풀어서 로드**(secret.gd 붙음 · Core 씬 인스턴스) | 정규화된 `res://core/…`·`res://presentation/…` | 거부 | 거부 | **통과** — 알고리즘 4는 path 정규화를 정하지 않음(R-1의 정규화는 `.gd` 리터럴만) → 접두 없음 → 비교 안 함 |
| 5 | **공백** `uid = "<secret>" path = "…/ok.gd"` | uid 우선(secret.gd) | 3조각 정상 | 거부 | 거부 | 구현이 `uid="` 정규식이면 **통과** |
| 6 | **여러 줄 태그**(`[ext_resource type="Script"⏎ path="…/ok.gd"⏎ uid="<secret>" …]`) | uid 우선(secret.gd) | 3조각 정상 | 거부 | 거부 | 줄 단위 구현이면 **통과** |
| 7 | **uid 칸 2개**(앞 = ok.gd의 uid, 뒤 = secret의 uid) | **뒤 값**이 이김(secret.gd) | 뒤 uid | 거부 | 거부 | "첫 일치" 구현이면 **통과**(앞 uid = path → 일치) |
| 8 | **path 칸 2개**(uid 없음, 앞 = ok.gd, 뒤 = secret.gd) | **뒤 값**(secret.gd) | 뒤 path | 거부 | 거부 | "첫 일치" 구현이면 **통과** |
| 9 | uid만 있고 path 없음 | `Parse Error: Missing 'path'` → 로드 실패 | `uid://…::::<null>` | 거부(UID_MISMATCH) | `REF_SCENE_LOAD_FAILED` | 거부 — 무해 |
| 10 | 키 대문자 `UID="…"` | 키 무시 → path(ok.gd) | path | path 판정(정확) | — | 정확 |
| 11 | 값 대문자 `uid="UID://…"` · 숫자 id `uid="5723130062436251081"`(따옴표 유무 둘 다) | `invalid UID … using text path` → path | path만 | path 판정(정확) | — | "풀 수 없음" 위반(오탐 방향 — 무해) |
| 12 | `.tres` 안 `[ext_resource type="Script" uid="<secret>" path="…/ok.gd"]` | uid 우선(secret.gd가 붙으려다 타입 불일치 오류) | 3조각 | 거부 | — | 거부 |

결론: **모듈 쪽(B ①·F·R)은 12종 모두 실제 대상을 본다** — 판정 재료가 엔진 출력(`get_dependencies()`는 상대 경로 정규화·뒤 값 우선·공백·여러 줄을 엔진 파서대로 처리, `SceneState.get_node_instance().resource_path`는 uid가 이긴 결과)이기 때문이다. **계층 검사 알고리즘 4(글자대로)는 원본 E4는 잡지만 #3·#4를 확정적으로, #5~#8을 구현 방식에 따라 놓친다**(→ AR3-201).

**V1-E2 — 내보낸 PCK에서 uid 표(U-MS-18)**(`<scratchpad>/V1/x`): Linux 프리셋 `--export-pack`(기본 설정 = 텍스트 리소스 → 바이너리 변환) 뒤 편집기 바이너리로 `--main-pack <pck> --script res://probe.gd`. ① PCK에 `.godot/uid_cache.bin`이 들어 있고(`strings`로 확인) 실행 중 `res://.godot/uid_cache.bin` 존재, 모듈 씬 uid 2개·Core 씬 uid 모두 `has_id() == true` ② 정상 모듈 `hub_ok` = `uid://…::::res://modules/m/scenes/prop.tscn` → 풀림·일치 ③ **낡은 uid**(`hub_stale`, 원본 트리에서 `invalid UID` 경고)는 내보내기가 path 파일의 **유효한 uid로 다시 써** PCK 안에서는 풀림·일치 ④ **위장 uid**(`hub_bad` = R3-E5)는 내보내기가 path를 **실제 대상 `res://presentation/core_screen.tscn`으로 다시 써** uid = path(불일치 0) — 실제 대상 기준 `EXTERNAL_DEPENDENCY`로만 잡힌다. 한계: 실제 릴리스 템플릿·macOS/Windows 내보내기가 아니라 편집기 바이너리 + PCK다.

**V1-E3 — 모듈 폴더 복사(MT-194 견본 이름 그대로)**(`<scratchpad>/V1/y`): `base` 격인 `modules/sky_garden_min`(씬 머리·`ext_resource` uid 있음)을 `cp -R` → `sky_copy`, 경로만 바꿔 `--import`. `UID duplicate detected` 2건. **원본 `sky_garden_min/hub`의 의존 = 자기 `prop.tscn`으로 풀림(불일치 0), 복사본 `sky_copy/hub`만 원본 `prop.tscn`으로 풀림(불일치 1)**. G3의 E-15(`w`/`w2`)는 반대로 원본만 불일치였다 — 스캔 순서상 뒤 경로가 uid를 가져간다. **어느 경우에도 "둘 다"는 아니다**(→ AR3-203).

**V1-E4 — 모듈 파일이 Core 자산의 uid를 가지면**(`<scratchpad>/V1/z`): `res://assets/tree.tscn`(uid U)을 `modules/m/scenes/tree.tscn`으로 복사(머리 uid U 그대로) → `--import` → **Core `presentation/main.tscn`의 `[ext_resource uid="U" path="res://assets/tree.tscn"]`이 모듈의 `tree.tscn`을 인스턴스**(`instance_of = res://modules/m/scenes/tree.tscn`). 모듈 자신의 의존 목록은 깨끗해 B ①·F·R은 볼 수 없다. 잡는 곳은 CI 계층 검사 알고리즘 2(`uid-duplicate`)·4(Core 씬의 `uid-mismatch`, presentation→modules)뿐이다(→ AR3-203).

**V1-E5 — 엔진 파일 로그**(`<scratchpad>/V1/log_{both,baseonly,none}`): 둘 다 `false` → `user://`에 `logs/` 없음(G-16 재현). `enable_file_logging=false`만 → `logs/godot.log` 생성(G-16 재현). 그런데 **그 `baseonly` 설정에서 `ProjectSettings.get_setting("debug/file_logging/enable_file_logging") == false`**, `get_setting_with_override(…) == true`, `OS.has_feature("pc") == true`. 즉 `get_setting()`은 기능 덮어쓰기를 적용하지 않는다(→ AR3-204).

**V1-E6 — `class_name Logger`**(`<scratchpad>/V1/lg`, 범위 밖 우연 발견): Godot 4.7.2에는 네이티브 `Logger` 클래스가 있다(`ClassDB.class_exists("Logger") == true` — 4.5+ `OS.add_logger`용). `class_name Logger`인 스크립트는 **`Parse Error: Class "Logger" hides a native class.`**로 로드 실패(→ AR3-205).

### 7.2 AR3-101 ~ 104 판정

| ID | 원 심각도 | V1 판정 | 근거(file:절, 실측) |
|---|---|---|---|
| AR3-101 | MAJOR | **해소**(MAJOR 근거 전부) — 계층 검사 쪽 잔여는 **AR3-201(MINOR)**로 분리 | MAJOR의 근거는 ① 모듈 데이터가 uid로 Core 씬·스크립트를 끌어와 실행(R3-E5, external에서 보안 경계) ② 복사한 모듈이 몰래 다른 모듈에 의존(REQ-MOD-014)이었다. ①: MODULE_SYSTEM §3.6.2 ①이 판정 대상을 "uid를 먼저 푼 실제 파일"로 바꾸고 `SECURITY_SCENE_UID_MISMATCH`(§3.4.9, B)를 두었으며, ④·⑤가 `SceneState.get_node_instance().resource_path`로 **재귀**한다(방문 집합·깊이 8, I-8). V1-E1 12종 모두 B ① 또는 F·R에서 실제 대상이 드러나 거부된다 — 판정 재료가 엔진 출력이라 글자 변형(#4~#8)이 통하지 않는다. #3(path 칸의 `uid://`)은 B ①에서 문장 규정 밖이지만 "모듈 루트 밖" 접두 판정과 F·R이 거부한다. 내보낸 빌드는 위장을 실제 경로로 다시 쓰므로(V1-E2 ④) 릴리스에서도 실제 대상 기준 `EXTERNAL_DEPENDENCY`로 잡힌다. external은 `uid=`가 있으면 언제나 오류(§3.6.2 ⑥). ②: §10.1 1-b uid 끊기 단계 + `strip_module_uids.py` + 알고리즘 2 `uid-duplicate` + MT-194(기대값 오류는 AR3-203). 계층 검사(R3-E4 원본): §2.4 알고리즘 4가 **모든** `ext_resource`를 uid 먼저 풀어 판정 → 원본 거부(V1-E1 #1), LC-T28·T29 견본 쌍. 남은 것은 손으로 쓴 `.tscn`에서만 생기는 글자 변형(#3~#8)으로, 편집기는 이 꼴을 쓰지 않는다 — §2.4 "한계"의 문자열 조립 경로와 같은 급 → MINOR. ADR-0003·0006 개정 줄은 본문과 맞다 |
| AR3-102 | MINOR | **해소**(문서 대조 — 실측 재확인은 하지 않음, G3 E-16에 기댐. 견본 검증은 P4 MT-193) | MODULE_SYSTEM §3.6.2 ④가 가져온 `.glb`/`.gltf`를 "속을 보는 유일한 단계"로 정하고 FULL은 모듈 안 `.glb`를 직접 한 번 더 `probe_scene()`, ⑤가 진입 전 같은 재귀. §3.6.2a에 `Skeleton3D`·`BoneAttachment3D`·`Skin` 추가, 뼈 이름 트랙 경로 예외, `SkeletonModifier3D` 계열·이름 접미사 노드·`Camera3D`·`DirectionalLight3D` 거부, §10.1 5단계 작성 안내(정확한 내보내기 설정 이름은 P4 실측이라고 정직하게 적음). B·B*가 `.glb` 속을 못 보는 것도 명시(`get_dependencies() == []`) |
| AR3-103 | MINOR | **해소**(지적한 경로) — 단 **이 수정이 새 경로 AR3-202(MINOR)를 만들었다** | ARCHITECTURE §5.4: 기본값 제거, `""` = `FP_ABSENT`("없을 때만 만든다"), `FP_UNCHECKED`는 `&"settings"`만(그 밖 `ERR_INVALID_PARAMETER`). §5.14.7 SM-10: `NOT_LOADED`에서 `save_now`·`reset_progress` = `ERR_UNAVAILABLE`, `flush` = OK·no-op, `mark_dirty`·`put_draft`·`set_last_location` 무시 → held·부팅 실패 경로에서 기본 SaveData로 PRIMARY를 덮는 길이 없다. 첫 실행: `created_new` → 지문 `FP_ABSENT` → 첫 쓰기는 만들기 → 맞다. 손상 복구: SM-7이 지문을 `load_or_create()` **끝에**(보관·복구 뒤) 읽으므로 `recovered_tmp`(PRIMARY 없음 → `FP_ABSENT`)·`recovered_backup`·`created_after_corrupt`(손상 PRIMARY가 남으면 그 실제 지문) 모두 다음 쓰기가 통과한다. 설정: SettingsService만 `FP_UNCHECKED`, `load_or_default()` 전 쓰기 0(SM-7 v0.6). SD-T28 ①~④가 지적 경로를 재현한다. **그러나** SM-7은 "마이그레이션 쓰기"를 PRIMARY 쓰기에 넣고 "기억한 지문"으로 쓰게 하는데, 그 지문은 `load_or_create()` **끝에** 생기고 그 전에는 `""`(= `FP_ABSENT`)다 → AR3-202. ADR-0007 개정 줄은 본문과 맞다 |
| AR3-104 | MINOR | **해소** — 단 회귀 테스트 PS-T15의 실행 중 판정이 무력함(**AR3-204, MINOR**) | 설정 값이 맞다: ARCHITECTURE §8·§12.1 고정 설정 = `debug/file_logging/enable_file_logging=false` **와** `….pc=false`. G3 G-16 실측(headless, macOS)을 V1-E5가 재현했다(둘 다 → `logs/` 없음, base만 → `godot.log` 생성). 미실측 부분은 정직하게 적혀 있다: 창 모드 엔진 캐시 쓰기 U-AR-22(IT-SL-11은 BoKo 파일·`logs/`만 판정, 그 밖은 기록만), Windows 열린 파일 이름 변경 Phase 8. LK-5·IT-SL-11 기대값 정정, ADR-0025 개정 줄 일치. 엔진 시작 전 메시지가 파일에 남지 않는 대가도 §8에 적혀 있다 |

**U-MS-18("풀 수 없는 uid = 오류"가 내보낸 빌드에서 정상 builtin 모듈을 격리시킬 위험) — Phase 0 게이트를 막는 결함이 아니다. Phase 4 실측 항목으로 충분하다.** 근거: ① V1-E2에서 PCK에 uid 표가 들어가고 모듈 uid가 모두 풀렸다 ② 내보내기는 낡은 uid를 유효한 uid로 다시 쓰므로 릴리스에서 "풀 수 없음"은 사실상 생기지 않는다 ③ 원본 트리의 낡은 uid는 CI FULL(E)이 내보내기 전에 막는다 ④ 틀렸을 때의 대체(릴리스 builtin 부팅만 W) 경로도 적혀 있다. 남는 것은 실제 릴리스 템플릿(macOS·Windows)으로 같은 확인 1회다. 덧붙임: 내보낸 빌드에서는 위장 견본이 `UID_MISMATCH` 0·`EXTERNAL_DEPENDENCY` 1로 나온다(V1-E2 ④). MT-191의 "release 프로필 부팅" 기대값(UID_MISMATCH 포함)은 원본 트리 부팅에만 맞으므로 Phase 4 내보낸 빌드 확인에서는 기대값을 실제 대상 기준으로 읽어야 한다.

### 7.3 새 발견

#### AR3-201 [MINOR] 계층 검사 알고리즘 4가 `ext_resource`를 글자로 읽고, 어느 계층에도 속하지 않는 대상은 "비교하지 않는다"(기본 허용) — path 칸의 `uid://`·상대 path·글자 변형으로 presentation 씬이 infrastructure 스크립트를 붙여도 통과한다

- **위치**: ARCHITECTURE §2.4 알고리즘 4(첫 항목 "`uid`가 없으면 `path`가 대상이다", 둘째 항목 "어느 접두에도 속하지 않는 대상 … 은 계층 비교를 하지 않는다"), 알고리즘 1(파일을 `FileAccess`로 읽음). 같은 문장 구조가 MODULE_SYSTEM §3.6.2 ①("항목이 `"<uid>::<type>::<path>"`이면 … 푼다")에도 있다.
- **근거**: V1-E1 #3·#4는 Godot가 실제로 infrastructure 스크립트를 붙이는데 규칙 문장대로면 통과한다. #5~#8(공백·여러 줄·같은 칸 2개 — 엔진은 뒤 값을 씀)은 정규식·줄 단위·첫 일치로 구현하면 통과한다. 모듈 쪽은 엔진 출력과 F·R 재귀가 막지만, presentation→infrastructure 방향에는 계층 검사 말고 다른 방어가 없다.
- **왜 MINOR인가**: 편집기는 이 꼴을 쓰지 않는다(늘 `uid="uid://…" path="res://…"`). 손으로 `.tscn`을 고친 경우만 생기고, Core 코드는 1인 개발·리뷰 대상이다. §2.4 "한계"의 문자열 조립 경로와 같은 급이다. AR3-101의 MAJOR 근거(모듈 데이터 → Core 실행, 모듈 독립성)와는 무관하다.
- **수정 제안(작다)**: ① 알고리즘 4의 실제 대상을 엔진 출력 `ResourceLoader.get_dependencies()`로 정한다. 검사기는 `--import` 뒤 엔진 안에서 돈다. 이 출력은 상대 경로를 정규화하고, 같은 칸이 둘이면 뒤 값을 쓰고, 공백·여러 줄도 엔진 파서대로 처리한다. `.gdignore` 자기 검증 견본만 텍스트 대체 경로를 쓴다. ② 항목이 `uid://`로 시작하면(`::` 없음 = path 칸의 uid) 그것도 uid 표로 푼다. 같은 문장을 MODULE_SYSTEM ①에도 넣는다 ③ 어느 `layers` 접두에도 속하지 않는 대상은 **명시 허용 접두**(`res://assets/`·`res://core/data/`·`res://localization/`)에 있을 때만 비교를 건너뛰고, 그 밖(`uid://…`·`res://` 밖·접두 없음)은 위반으로 한다(기본 거부) ④ LC-T28에 V1-E1 #3·#4·#7 견본을 더한다.
- **고칠 문서**: ARCHITECTURE §2.4, MODULE_SYSTEM §3.6.2 ①, TEST_PLAN LC-T28 — P1 `layer_check.gd` 구현 전

#### AR3-202 [MINOR] 지문을 `load_or_create()` "끝에" 기억하는데 마이그레이션 쓰기는 그 안에서 일어난다 — v0.6의 "`""` = `FP_ABSENT`"와 만나 스키마를 올린 첫 업데이트 뒤 모든 아이의 저장이 충돌 모드로 간다

- **위치**: ARCHITECTURE §5.14.7 SM-7("`load_or_create()` 끝에 … 기억한다. 모든 PRIMARY 쓰기(… **마이그레이션 쓰기**)는 … 기억한 지문"), SM-10("기억한 지문은 `""`로 시작", "`load_or_create()`가 끝나기 전 … `save_now` = `ERR_UNAVAILABLE`"), §5.4(`""` = `FP_ABSENT`), DATA_MODEL §12.5 M-4·ADR-0007 결정 4("결과 검증 후에만 원자적 쓰기" — 불러오기 중의 쓰기), §5.4 주석은 반대로 "읽은 때·쓴 때의 지문"이라 한다(문서 안 불일치).
- **근거(문서 대조 — 미구현이라 실측 불가)**: 글자대로 구현하면 `schema_version`이 옛 값인 `slot_1.json`을 읽고 메모리에서 마이그레이션한 뒤의 쓰기가 지문 `""` → "없을 때만 만들기"가 된다. PRIMARY(옛 파일)가 있으므로 `ERR_FILE_ALREADY_IN_USE` → SM-8 충돌 모드(`is_read_only() = true`)가 된다. 그 실행의 진행은 `conflict-<unix>.json`(복구 후보 아님, 최근 3개만)에만 가고 PRIMARY는 옛 버전에 머문다. 다음 실행도 같은 일을 되풀이한다. 그래서 **정상 사용에서 아이 진행이 PRIMARY에 저장되지 않는 경로**가 된다. v0.5에서는 `""` = 대조 생략이라 이 모호함이 해가 없었다. AR3-103 수정이 이를 해로운 것으로 바꿨다. v1은 스키마 1이라 잠복하고, 첫 스키마 변경(출시 뒤 업데이트)에서 드러난다. 이 경로를 잡는 테스트가 없다: SD-T16은 `premigrate.bak` 생성만 보고, SD-T10·T11은 domain 순수 함수다. 같은 모호함이 SettingsService의 불러오기 중 쓰기(손상본 보관 뒤 기본값 쓰기)에도 있으나, 설정이라 피해는 작다. `get_fingerprint()`가 읽기 실패 때 무엇을 돌려주는지도 정해지지 않았다(`""`면 같은 결과).
- **수정 제안**: SM-7을 "**PRIMARY를 읽은 직후**(복구·보관 단계마다 PRIMARY를 바꿨으면 그 직후) 지문을 기억하고, `load_or_create()` 안의 마이그레이션·복구 쓰기도 그 지문을 쓴다"로 고친다. `NOT_LOADED` 거부는 외부 API(`save_now` 등)에만 적용한다고 SM-10에 적는다. `get_fingerprint()`의 실패 값을 정한다(예: `"unreadable"` — 어떤 지문과도 다르고, `FP_ABSENT`로 다루지 않는다). 테스트: SD-T16에 "옛 버전 견본 → `load_or_create()` → PRIMARY가 현재 버전, `has_conflict() == false`, 이어서 `save_now == OK`"를 더한다(`InMemorySaveStorage`가 §5.4 지문 의미를 구현할 것).
- **고칠 문서**: ARCHITECTURE §5.4·§5.14.7, ADR-0007 개정 줄, TEST_PLAN SD-T16 — P1 SaveManager 구현 전

#### AR3-203 [MINOR] MT-194 기대값 "원본·복사본 둘 다 `SECURITY_SCENE_UID_MISMATCH`"는 실제와 다르다. 모듈 파일이 Core 자산의 uid를 가지면 Core 씬이 모듈 파일을 인스턴스하는데, 이를 모듈 검증기가 보지 못한다

- **위치**: MODULE_SYSTEM §12.3 MT-194, §0 E-15·§10.1 1-b("원본까지 복사본을 가리킨다"), ADR-0006 개정 줄("원본·복사본을 서로 가리키므로"), TEST_PLAN §3.17 AR3-101 행
- **근거**: V1-E3 — MT-194 견본 이름(`sky_garden_min` → `sky_copy`) 그대로 하면 **복사본만** 불일치이고 원본은 맞게 풀린다. G3의 `w`/`w2`는 원본만 불일치였다. 겹친 uid는 스캔 순서상 뒤 경로가 가져가고, 불일치는 늘 한쪽에만 난다. 그래서 MT-194는 쓰인 대로 구현하면 실패한다. V1-E4 — Core 자산을 모듈로 복사하면(머리 uid 그대로) Core 씬의 참조가 모듈 파일로 넘어간다. 모듈 자신의 의존은 깨끗하므로 B ①·F·R은 못 보고, CI 계층 검사 알고리즘 2·4만 잡는다. 내보낸 빌드는 이 결과를 실제 경로로 굳힌다(V1-E2와 같은 다시 쓰기).
- **영향**: 검사 장치는 CI에 있으므로(알고리즘 2 `uid-duplicate`는 두 파일 모두) 보안 결함은 아니다. 테스트 기대값 오류와 절차 문서의 빈칸이다.
- **수정 제안**: MT-194 기대값을 "가져오기 경고 ≥ 1, **두 모듈 중 정확히 한쪽**(스캔 순서상 앞 경로 — 이 견본에서는 `sky_copy`)에 `UID_MISMATCH`, `layer_check` `uid-duplicate` = 겹친 파일 수 × 2"로 고친다. E-15·1-b·ADR-0006의 "서로/원본까지"는 "한쪽이 다른 쪽을 가리킨다(어느 쪽인지는 스캔 순서)"로 고친다. §10.1 1-b에 "Core 자산(`res://assets/**` 등)을 모듈로 복사해 왔을 때도 uid를 끊는다"를 더하고, 이 경우는 CI 계층 검사만 잡는다고 적는다. LC-T29에 V1-E4 견본을 더한다.
- **고칠 문서**: MODULE_SYSTEM §0 E-15·§10.1·§12.3, ADR-0006, TEST_PLAN LC-T29 — P4/P5 전

#### AR3-204 [MINOR] PS-T15의 실행 중 판정 `ProjectSettings.get_setting("debug/file_logging/enable_file_logging") == false`는 고장 난 설정에서도 참이다

- **위치**: TEST_PLAN PS-T15("실행 중 `ProjectSettings.get_setting(…) == false`(기능 덮어쓰기 적용 뒤 값)")
- **근거**: V1-E5 — `.pc` 키가 빠져 엔진이 실제로 `godot.log`를 쓰는 설정에서도 `get_setting()`은 `false`를 돌려준다. 기능 덮어쓰기를 적용한 값은 `get_setting_with_override()`가 주고(`true`), 괄호 속 설명이 틀렸다. 같은 테스트의 텍스트 판정(두 키 모두 존재)과 고장 견본 대조는 유효하므로 PS-T15 전체가 무력하지는 않다.
- **수정 제안**: 실행 중 판정을 `ProjectSettings.get_setting_with_override("debug/file_logging/enable_file_logging") == false`로 바꾸고, 가능하면 "실행 뒤 `user://logs/godot.log` 없음"(G-16과 같은 판정)을 더한다.
- **고칠 문서**: TEST_PLAN PS-T15 — P1

#### AR3-205 [MINOR] `class_name Logger`가 Godot 4.7의 네이티브 `Logger`와 겹쳐 파싱 오류다(범위 밖 우연 발견 — G3가 만든 것이 아님)

- **위치**: ARCHITECTURE §5.10 `class_name Logger   # core/application/common/logger.gd`. 문서 전반의 `Logger` 타입 표기(ARCHITECTURE·MODULE_SYSTEM·TEST_PLAN·PERFORMANCE_PLAN·ADR-0002·0028 등). AR3-104 수정이 기대는 `OS.add_logger`가 바로 이 네이티브 `Logger`를 받는다.
- **근거**: V1-E6 — `Parse Error: Class "Logger" hides a native class.` P1 첫 컴파일에서 Logger를 받는 모든 스크립트가 깨진다. 이름을 바꾸지 않으면 §2.4 R-4 허용 목록 판정(엔진 클래스 이름 = `ClassDB.get_class_list()`)도 application의 `Logger` 사용을 엔진 클래스 사용으로 오판한다.
- **수정 제안**: 이름을 바꾼다(예: `BokoLogger`). 오류 포착 어댑터는 `extends Logger`(네이티브)로 `core/infrastructure/logging/`에 두고, 이름이 겹치지 않음을 계층 검사 R-10 옆에 "`class_name`이 엔진 클래스 이름과 같으면 위반"으로 둔다.
- **고칠 문서**: ARCHITECTURE §5.10·§8·§2.4, ADR-0028, 관련 문서의 타입 표기 — P1 첫 커밋 전

### 7.4 게이트 판정

| 기준 | V1 결과 |
|---|---|
| CRITICAL 0 | **충족**(0건 — 새 발견 5건 모두 MINOR) |
| MAJOR는 수정 또는 사용자 수용 | **AR3-101 해소**(모듈 쪽 MAJOR 근거가 12개 변형 모두에서 닫힘. 계층 검사 잔여는 AR3-201 MINOR). 남은 MAJOR는 **AR3-006 1건** — 사용자 결정 OD-33(R3 §6.2 판단대로 문서로 닫을 수 없음) |

**판정: 게이트 "아키텍처 검토 완료"에 남은 조건은 사용자의 OD-33 답 하나다.** AR3-101~104 수정은 지적 경로를 닫았고, 보고 내용(실측 표기·미실측 표기 포함)은 대체로 정확하다. MINOR AR3-201~205와 R3의 AR3-105는 게이트를 막지 않는다. 처리 시점은 해당 Phase 착수 전이다: AR3-201·202·204·205는 **P1 구현 전**이고, 특히 AR3-202는 SaveManager를 글자대로 구현하면 잠복 결함이 되므로 P1 저장 구현 전에 고치길 권한다. AR3-203은 P4/P5 전이다. U-MS-18은 Phase 4 실측 항목으로 충분하며, V1-E2가 그 전제를 지지한다.
