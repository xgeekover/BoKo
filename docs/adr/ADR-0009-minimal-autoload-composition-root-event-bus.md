# ADR-0009: Autoload 최소화(`App` 하나) · Composition Root · EventManager(이벤트 버스) 사용 범위

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A2 아키텍트
- **근거 자료**: `ARCHITECTURE.md` §3.1·§4·§7.1, `TECH_SPIKE_REPORT.md` §8(`static var` 금지 권고), ADR-0002

## 맥락

- 원문 §4.1-A는 Core 컴포넌트 13개(GameManager, SceneManager, … EventManager)를 나열한다. Godot에서 흔한 방식은 이들을 모두 Autoload(전역 싱글톤)로 두는 것이다.
- 전역 싱글톤이 많으면: 테스트에서 가짜로 바꾸기 어렵고(테스트 실행 때도 Autoload가 뜬다), 아무 곳에서나 부를 수 있어 의존 방향(ADR-0003)이 무너지며, `_ready()`의 부팅 I/O가 테스트를 오염시킨다.
- 반면 씬을 에디터에서 단독 실행(F6)할 때는 서비스가 있어야 편하다.
- REQ-ARCH-024는 "씬 해제 뒤 남은 구독 0"을 요구한다.

## 결정

1. **Autoload는 `App` 하나**(`presentation/app/app.gd`, Node). `App`은 `AppServices`를 쥐고 `boot(main)`으로 부팅 순서를 실행할 뿐, `_ready()`에서 I/O를 하지 않는다. 게임 규칙·화면 로직이 없다.
2. 원문 Core 컴포넌트의 형태: application·domain·infrastructure 컴포넌트(GameManager·WorldManager·StageManager·SaveManager·LocalizationManager·EventManager·ResourceManager)는 `AppServices`의 RefCounted 필드. Node가 필요한 것(SceneManager·UIManager·InputManager·AudioManager)은 상주 셸 씬 `Main`의 자식. PlayerController·CameraController는 콘텐츠 씬 안.
3. **Composition Root** = `presentation/app/composition/composition_root.gd`의 `static func build(config: AppConfig) -> AppServices`. 구체 클래스를 `new()`하는 곳은 여기 하나. 생성자 주입만, 서비스 로케이터 금지.
4. 씬 주입: SceneManager·UIManager가 씬 루트의 `setup(services: AppServices, args: Dictionary)`를 트리에 붙이기 전에 부른다. 자식은 부모에게서 받는다. F6 단독 실행만 디버그 빌드에서 `App.dev_services()`(별도 저장 위치 `user://dev/`)로 대체.
5. `App` 이름 참조는 presentation에서만(계층 검사 R-3).
6. **EventManager 범위**: 타입 지정 `signal`로 선언한 교차 관심사 알림만 — `locale_changed`, `settings_changed`, `progress_changed`, `reward_granted`, `achievement_unlocked`, `module_report_ready`, `save_failed`, `toast_requested`. 실행 흐름·요청-응답·화면 전환·표현 완료·문자열 이름 범용 `emit`은 금지. 이벤트 추가는 이 ADR과 ARCHITECTURE §4.4를 고치는 변경.
7. **구독 정리**: Node는 자기 메서드 Callable로만 구독(대상 해제 시 엔진이 연결 해제), 람다 구독 금지, RefCounted 구독자는 `dispose()`에서 해제. 테스트가 씬 열고 닫은 뒤 연결 수가 그대로인지 확인.
8. core에서 `static var` 상태 금지(A1 권고 — 테스트 간 누수). 전역 상태는 `AppServices` 인스턴스에만.
9. 테스트는 `TestServices.build(overrides)`로 가짜 포트를 채운 `AppServices`를 만든다(ARCHITECTURE §4.5).

## 근거

- Autoload 하나면 전역 표면이 최소가 되고, 테스트는 AppServices만 새로 만들면 된다. `App`이 I/O 없이 뜨므로 GdUnit4 실행 때 부작용이 없다.
- Composition Root 한 곳이면 "무엇이 무엇을 쓰는가"가 한 파일에 보이고 포트 교체(가짜·향후 external 모듈 소스)가 쉽다.
- 이벤트 버스 범위를 좁히면 흐름 추적이 가능해진다(실행 흐름은 명시적 호출·전용 시그널).

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 원문 Core 13개를 모두 Autoload | 테스트 대체 어려움, 어디서나 호출 → 계층 규칙 붕괴, 부팅 I/O가 테스트에 섞임 |
| Autoload 0개(Main이 모두 조립) | F6 단독 실행 불가, 상주 노드와 서비스 수명 관리가 Main에 몰림. `App` 하나로 같은 이점을 거의 유지 |
| 서비스 로케이터(`App.get("save")`) | 숨은 의존, 정적 검사 불가 |
| 범용 이벤트 버스(문자열 이벤트) | 타입 없음, 오타가 런타임에야 드러남, 흐름 추적 불가 |

## 결과

- 장점: 테스트 쉬움, 의존 명확, 부팅 순서 한 곳, 구독 누수 검사 가능.
- 단점: 씬마다 `setup()` 보일러플레이트. 원문 컴포넌트 이름과 Godot 관습(Autoload)이 달라 처음 보는 사람에게 설명이 필요 — ARCHITECTURE §3 표로 대응.
- 후속 작업(Phase 1): `App`·`Main`·`CompositionRoot`·`AppServices`·`TestServices`, 상태 전이·구독 누수 테스트. BRIEF에 "유일한 Autoload = App" 승격 제안(BP-AR-4).

## 관련 REQ·문서

- REQ-ARCH-012~024, REQ-ARCH-003·007·008
- ARCHITECTURE §3.1·§4·§7.1, ADR-0002, ADR-0003

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): BP-AR-4는 BRIEF **D-029**로 채택됐다(유일한 Autoload = `App`).
- 개정(2026-11-28): ExecutionController의 새 신호 `run_started(generation, started_by)`(`stats.runs_total`)는 실행 흐름 신호라 **EventManager 이벤트가 아니다**(결정 6의 금지 범위 그대로 — StageManager가 직접 구독). `AppConfig`에 `random_seed`(presentation 난수 단일 출처)와 월드 단독 실행 필드(`module_filter`·`include_filter_dependencies`·`start_route`·`dev_save`·`dev_unlock_all` — 마지막은 디버그 빌드만)를 더했다(ARCHITECTURE §4.2). `AppServices`에 `module_probe: ModuleProbePort`.
- 개정(2026-11-29, 수정 라운드 1 — 결정 유지): `AppServices`에 `core_data: CoreDataPort`(Core 데이터·Core 번역 카탈로그 읽기)와 `boot_errors`를 더하고, 블록·메커닉 레지스트리는 `CompositionRoot.build()` 안에서 채운다(presentation `App`이 infrastructure를 부르지 않게). 조립 순서는 `localization` → `settings`(SettingsService가 LocalizationManager에 의존). EventManager 선언 코드(신호 8개 + `connection_count()`·`dispose()`)와 `ProgressChange` 값 객체 = ARCHITECTURE §5.14.9. 화면 전환 채널은 `GameManager.route_requested(Route)` 하나(ADR-0024), 모달은 상태 신호를 보고 presentation이 띄운다.
- 개정(2026-11-29, Queen — 수정 라운드 2, 독립 아키텍처 검토 AR3-007·014·015 — 결정 유지): `App`(presentation) → `CompositionRoot.build()` 호출은 계층 규칙의 **명시적 예외 1건**(ARCHITECTURE §2.4 `exceptions`, AR3-007). 화면이 `AppServices` 전체를 받는 방식은 사유를 기록하고 유지하되, presentation의 흐름·저장 쓰기 메서드 직접 호출은 R-19로 금지(AR3-014, U-AR-18). presentation은 같은 사실을 서비스 신호와 EventManager에서 이중으로 받지 않도록 **EventManager만 구독**한다(EV-1, AR3-015).
