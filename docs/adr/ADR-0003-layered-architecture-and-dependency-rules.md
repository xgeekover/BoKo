# ADR-0003: 계층 아키텍처(domain · application · infrastructure · presentation)와 의존성 규칙 자동 검사

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A2 아키텍트
- **근거 자료**: `docs/architecture/ARCHITECTURE.md` §1·§2·§10, 실측 G-1~G-7(ARCHITECTURE 머리), `docs/architecture/TECH_SPIKE_REPORT.md` §3·§8

## 맥락

- 원문 §3.2는 "Clean Architecture의 의존성 분리 원칙", SOLID, "테스트 가능한 도메인 로직", "콘텐츠와 실행 엔진의 분리"를 요구하고, §4.1-B는 "블록 UI와 프로그램 실행 엔진, 3D 캐릭터 제어 시스템을 반드시 분리한다"고 한다. Phase 0 게이트에는 "의존성 방향 명확"이 있다(원문 §13).
- PRD는 이를 REQ-ARCH-002(의존성 검사 스크립트 위반 0건), REQ-ARCH-025(코딩 도메인이 UI·3D 노드 타입을 참조 0, 정적 검사), REQ-ARCH-011(엔진·콘텐츠 경계)로 받았다.
- Godot 프로젝트는 아무 스크립트나 `class_name`으로 서로 참조할 수 있어서, 규칙을 문서로만 두면 금방 무너진다. GDScript에는 패키지·접근 제한자가 없다.
- 실측: `@abstract` 클래스·메서드가 4.7.2에서 동작하고 구현 누락은 파싱 오류가 된다(G-1·G-2). `class_name`은 `--import` 전에는 해석되지 않는다(G-5, A1 §3). headless 스크립트는 실행 중 오류 때 끝나지 않을 수 있다(G-7).

## 결정

1. 코드를 네 계층으로 나누고 **경로 첫 마디를 계층**으로 삼는다: `core/domain/`(Node 없는 순수 규칙), `core/application/`(유스케이스·서비스·포트 정의), `core/infrastructure/`(포트 구현 — 파일·OS·번역·자원), `presentation/`(씬·UI·3D·입력·오디오). 조립은 `presentation/app/composition/` 한 곳(ADR-0009).
2. 의존은 안쪽으로만: presentation → application → domain, infrastructure → application → domain. infrastructure와 presentation은 서로 모른다. domain·application·infrastructure 클래스는 `RefCounted`이며 Node를 상속하지 않는다.
3. 계층마다 **금지 Godot API 식별자 목록**을 둔다(ARCHITECTURE §2.3 — 예: domain에서 `Node`·`FileAccess`·`OS`·`Time`·`JSON`·`print`·난수·`await`, core 전체에서 `@tool`·`static var`, 전 계층에서 네트워크·`OS.shell_open`).
4. 규칙을 `tools/development/layer_check.gd`(자립 SceneTree 스크립트, `class_name` 미사용)와 `layer_rules.json`으로 **자동 검사**한다. 검사 항목 R-1~R-13: `res://` 경로 리터럴, `class_name` 참조, Autoload 이름, 금지 식별자, `extends` 기반, `@tool`, 씬의 스크립트 참조, Core 안 `module_id` 문자열, 모듈의 `.gd` 위치·선언, `class_name` 중복, 문자열 조립 경로 `load`, 네트워크·외부 실행, `static var`.
5. CI 순서: `--version` → `--import` → `check_scripts.gd`(ADR-0002) → `layer_check.gd` → 모듈 검증 → GdUnit4 → 엔진 밖 판정. 판정은 종료 코드가 아니라 **시간 제한 + 표식 줄**(`LAYER_CHECK RESULT: PASS|FAIL …`).
6. 예외는 규칙 파일의 `exceptions`(파일·기호·사유·승인자)로만, 코드 주석으로 켜지 않는다.
7. 포트는 `@abstract class_name …Port extends RefCounted`. Node 구현체는 RefCounted **어댑터**가 감싼다(단일 상속 때문에 Node가 포트를 상속할 수 없음).

## 근거

- 경로가 계층을 말하면 검사기는 문자열 접두 비교만으로 판단한다 — 단순하고 빠르며, 새 작업자도 "어디에 둘지"를 헷갈리지 않는다.
- 도메인이 Node·파일·시간을 모르면 인터프리터·보드 시뮬레이션·보상·마이그레이션을 headless 단위 테스트로 결정적으로 돌릴 수 있다(REQ-ARCH-007, REQ-EXEC-901).
- `@abstract`가 구현 누락을 파싱 오류로 잡으므로 포트 계약이 컴파일 시점에 강제된다(G-2).
- 검사기가 `class_name`에 기대지 않으면 import 상태와 무관하게 돌고(G-5), 표식 줄 판정은 "끝나지 않음·exit 0" 함정(G-7, ADR-0002)을 피한다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 원문 §12처럼 기능 폴더(`core/coding/`, `core/save/` …) 안에 계층을 섞음 | 계층을 경로로 판정할 수 없어 자동 검사가 파일마다 주석·목록에 의존하게 된다. 기능 이름은 둘째 마디로 보존했다(ADR-0011) |
| 계층 2개(core / presentation)만 | 파일·번역·OS 의존이 core에 섞여 headless 테스트가 I/O에 묶인다 |
| 규칙을 리뷰로만 지킴 | 병렬 작업자가 많고 GDScript에 접근 제한이 없어 어긋남을 늦게 발견한다. REQ-ARCH-002가 "검사 스크립트 위반 0"을 요구 |
| 외부 도구(Python·gdtoolkit)로 검사 | 가능하지만 툴체인이 늘어난다. Godot만 있으면 도는 GDScript 검사기를 기본으로 하고, 엔진 밖 판정 스크립트는 ADR-0002를 따른다 |
| GDExtension/C#로 강한 모듈 경계 | D-001(GDScript 고정)과 저사양·이식성 목표에 비해 과하다 |

## 결과

- 장점: 의존 방향이 기계적으로 지켜진다. domain 전체 headless 테스트. 블록 UI를 바꿔도 엔진 파일 diff 0(REQ-ARCH-026)을 검사로 보일 수 있다.
- 단점·비용: 포트·어댑터 클래스가 늘어난다(Node 구현마다 어댑터 하나). 동적 호출(`call("…")`)·문자열 조립 경로는 정적으로 못 잡으므로 R-11 금지 + 리뷰로 보완한다.
- 후속 작업(Phase 1): `layer_check.gd`·`layer_rules.json`·`tools/ci/check_layers.sh/.ps1` 구현, `tests/fixtures/layer_check/`(`.gdignore`) 자체 검증, 테스트 묶음에 편입. 람다 구독 동작 실측(U-AR-11).

## 관련 REQ·문서

- REQ-ARCH-002·003·004·007·008·011·025·026·027·028, REQ-EXEC-007·901, REQ-PLAT-010
- ARCHITECTURE §1·§2·§5·§10, ADR-0002(CI 판정), ADR-0009(Composition Root), ADR-0011(디렉터리)

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): 계층 검사 규칙 **R-14** 추가 — `presentation/editor/**`는 `ProgramInterpreter`·`CommandDispatcher`·`BoardSimulation`·`ProgramWorldPort`를 참조하지 않는다(REQ-BLOCK-040, CODING_ENGINE AMP-9). **R-15** 추가 — `core/application/module/**`·`core/infrastructure/module/**`에서 `Expression`·`str_to_var`·`bytes_to_var_with_objects`·`JSON.to_native(…, true)` 금지(REQ-MOD-043, MODULE_SYSTEM AP-2). 규칙 파일 키 `forbidden_by_path`(ARCHITECTURE §2.4).
- 개정(2026-11-28): `module_scripts` 계층의 허용 식별자 목록 위치를 `tools/development/module_script_rules.json` → **`core/data/modules/module_script_rules.json`**으로 옮긴다(`tools/**`는 내보내기 제외라 부팅·런타임이 읽을 수 없음 — MODULE_SYSTEM AP-1). CI 순서의 GdUnit4 단계는 `-c` 필수(ADR-0002 개정).
- 개정(2026-11-29, 수정 라운드 1 — 결정 유지): 검사 규칙 **R-16**(OS 질의·분기 식별자는 `core/infrastructure/platform/**` 밖 금지, presentation `OS.is_debug_build()`만 허용 — ADR-0025, REQ-PLAT-010)과 presentation의 `change_scene_to_*`·`reload_current_scene` 금지(ADR-0024), **R-17**(Mock 접두 `Fake`·`Recording`·`Scripted`·`InMemory` 클래스는 테스트 지원 폴더(ARCHITECTURE §4.5)에만 — Queen QD-1, R2-003)을 더했다. 전 계층 금지 목록에 `OS.shell_show_in_file_manager`·`OS.execute_with_pipe`·`OS.create_instance`·`MultiplayerPeer` 추가(REQ-SAFE-901·906). 제품 대체 구현(`InstantPresenter`·`VirtualClock`·`RawDirModuleSource`)은 제품 코드이며 Mock이 아니다(ARCHITECTURE §4.5). 규칙 파일 키 `forbidden_outside`·`test_double_prefixes`(ARCHITECTURE §2.4).
- 개정(2026-11-29, 수정 라운드 2 — 결정 유지·검사 강화, Queen QD-15·ARCH_REVIEW AR3-002·AR3-007·AR3-010·AR3-014): **R3 실측(R3-E3)** — `core/domain/` 파일의 `preload("../infrastructure/x.gd")`(상대 경로)와 `load("uid://…")`가 R-1(`res://` 리터럴만)·R-2(`class_name` 토큰만)를 통과했다. 결정 3·4를 보강한다: ① R-1은 `preload`·`load`·`extends`·`ResourceLoader.*`의 **모든** 문자열 리터럴을 파일 위치 기준으로 **풀어서**(상대 → `res://`, `uid://` → `.uid`·씬 머리·`.import`에서 만든 표) 판정하고 풀 수 없는 `uid://`는 core·presentation에서 위반 ② domain·application의 Godot 전역 사용은 **허용 목록 방식**(`layer_rules.json` `allowed_globals` — 엔진 클래스·싱글톤·전역 함수 중 목록 밖은 모두 위반. `Engine`·`ClassDB`·`ResourceSaver`·`ProjectSettings`·`*Server`·`Thread`·`WorkerThreadPool`을 하나하나 적지 않아도 막힌다) ③ R-3 보강: `"/root"` 문자열·`get_tree().root`·`get_tree().get_root()`·`Engine.get_main_loop`는 `presentation/app/**` 밖에서 위반 ④ R-16을 `OS.*`·`DisplayServer.*` **접두 규칙 + 허용 목록**으로(ADR-0025 개정) ⑤ 새 규칙 **R-18**(트리 일시정지 쓰기는 `presentation/app/main.gd`만 — ADR-0024 개정, QD-11), **R-19**(presentation(app·composition 제외)은 흐름·저장 쓰기 메서드 `open_stage`·`close_stage`·`save_now`·`flush`·`mark_dirty`·`put_draft`·`set_last_location`·`load_or_create`·`reset_progress`·`report_boot_failure`를 직접 부르지 않음 — 보호자 공간의 `reset_progress`만 예외, AR3-014) ⑥ 결정 6의 `exceptions`에 **명시적 예외 4건**을 처음 등록: `presentation/app/app.gd` → `CompositionRoot`(AR3-007 — v0.4의 `exceptions: []`는 첫 커밋부터 L1 FAIL을 부르는 모순이었다), R-11 예외 ResourceManager·ResModuleSource·GodotModuleProbe. 예외 항목에 `rule` 필드 추가 ⑦ 결정 5의 CI 순서 맨 앞(`--version` 뒤, `--import` 앞)에 **엔진 밖 사전 검사** `tools/ci/pre_import_check.py`(모듈 `.import` 가져오기 스크립트·`.gd` 위치·`@tool`·`static`·씬 텍스트 규칙 — FAIL이면 `--import` 중단, AR3-010). 정본 = ARCHITECTURE v0.5 §2.3·§2.4. 검사기 견본 쌍(LC-T)은 TEST_PLAN에 등록 요청.
- 개정(2026-11-29, 수정 라운드 2-보충 — 결정 유지·검사 보강, ARCH_REVIEW §6 AR3-101): **R3 재검증 실측(R3-E4·E5, G3 재확인 ARCHITECTURE G-14)** — `.tscn`/`.tres`의 `[ext_resource … uid="…" path="…"]`는 **uid가 path보다 우선**한다. v0.5 검사(알고리즘 4 = `type="Script"`의 path만 비교)는 presentation 씬이 uid로 infrastructure 스크립트를 붙여도, 모듈 씬이 uid로 Core 씬을 인스턴스해도 통과했다. 결정 3·4를 보강한다: ① 알고리즘 4 — **모든** `ext_resource`의 대상 = uid를 먼저 푼 파일, uid ≠ path = R-1 위반(`uid-mismatch`), 풀 수 없는 uid = core·presentation·composition·modules에서 위반(`uid-unresolved` — `.gd`의 `uid://`와 같은 규칙), 대상 계층 비교는 스크립트·인스턴스 씬·리소스 모두 ② R-7 = 모듈 씬의 실제 대상이 스크립트이거나 같은 모듈 밖(공개 Core 경로 제외)이면 위반 ③ 알고리즘 2 uid 표 — 정수 id 키, **같은 uid를 가진 두 파일 = 위반**(`uid-duplicate` — 모듈 폴더를 복사하면 겹친 uid가 원본 모듈의 참조까지 복사본으로 돌린다, G-15), 엔진 표(`ResourceUID`)에 있는 id는 대조. `tests/**`는 일부러 어긋난 견본 때문에 제외. 정본 ARCHITECTURE v0.6 §2.4, 견본 TEST_PLAN LC-T28·T29.
- 개정(2026-11-29, 좁은 재검증 V1 대응 — 결정 유지·검사 보강, ARCH_REVIEW §7 AR3-201·AR3-205): ① **R-10 보강(AR3-205)** — `class_name`이 엔진 클래스 이름(`ClassDB.class_exists()`)과 같아도 위반(`hides-native`). V1-E6: Godot 4.5+ 네이티브 `Logger`와 같은 `class_name Logger`는 파싱 오류였다 → BoKo 로거 이름 = `BokoLog`(ADR-0028 개정). 견본 LC-T30. ② **알고리즘 4 보강(AR3-201)** — V1-E1: `ext_resource`의 `path` 칸에 `uid://`를 적거나(uid 칸 없음) 상대 path를 쓰면 Godot는 실제로 그 대상을 붙이는데, v0.6 규칙 문장(파일 글자 기준, "어느 접두에도 속하지 않는 대상은 비교하지 않는다")대로면 통과했고, 공백·여러 줄·같은 칸 2개(엔진은 뒤 값)는 구현 방식에 따라 통과했다. 결정 3·4를 보강한다: 판정 재료 = **엔진 출력** `ResourceLoader.get_dependencies()`(검사기는 `--import` 뒤 엔진 안 — gdignore 견본만 같은 결과를 내는 텍스트 흉내), `uid://` 한 조각도 uid 표로 풀어 실제 대상으로, 어느 계층에도 속하지 않는 대상은 규칙 파일 `asset_prefixes`(Core 자산)에 있을 때만 비교를 건너뛰고 그 밖은 **위반**(`target-unknown` — 기본 거부). 견본 LC-T31(텍스트 흉내와 엔진 판정 일치)·MODULE_SYSTEM MT-195(모듈 쪽). ③ **(AR3-203)** Core 자산을 모듈로 복사해 머리 uid가 겹치면 Core 씬의 참조가 모듈 파일로 넘어간다(V1-E4) — 모듈 검증기는 모듈 자신의 의존만 보므로 볼 수 없고, 알고리즘 2(`uid-duplicate`)·4(Core 씬의 `uid-mismatch` + presentation → modules)만 잡는다. 견본 LC-T32.
