# ADR-0011: 디렉터리 구조 확정 (원문 §12 기준 → 계층 우선 배치)

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A2 아키텍트
- **근거 자료**: 원문 §12, BRIEF D-002, `ARCHITECTURE.md` §10, ADR-0002(`tools/ci/check_scripts.gd`), ADR-0003, `TECH_SPIKE_REPORT.md` §6·§11

## 맥락

- 원문 §12는 기본 구조를 주고 "Phase 0에서 실제 Godot 프로젝트 구조와 의존성을 검토한 후 확정"하라고 한다(REQ-ARCH-027·028).
- 원문 구조의 `core/`는 기능별(`game, world, stage, player, coding, module, save, localization, resource, event`)이라 한 폴더 안에 순수 규칙·파일 I/O·Node 코드가 섞이게 된다. ADR-0003의 계층 자동 검사는 계층이 경로에 드러나야 한다.
- D-002: 저장소 루트 = Godot 프로젝트 루트, `docs/`·`build/`는 `.gdignore`. ADR-0002는 `tools/ci/check_scripts.gd`를 Godot로 실행한다. A1: `.json`은 PCK에 기본 포함되나 필터를 좁혀 명시 권고, 4.7은 스크립트마다 `.uid` 파일을 만든다(커밋 대상).
- D-008 개정으로 builtin 모듈의 Optional Scripts(Script Hook) 자리가 필요하다.

## 결정

확정 트리는 ARCHITECTURE §10.1. 요지:

```text
core/{domain,application,infrastructure}/<기능>/   core/data/(Core 소유 JSON)
presentation/{app(+composition),ui,menus,editor,hud,effects,characters,explore,puzzle,camera,input,audio,procedural,module_hooks,hook_host}/
modules/<module_id>/{manifest.json,world.json,stages/,scenes/,assets/,locales/,(builtin 선택) scripts/}
assets/{characters,environments,animations,audio,materials,fonts,ui}/ + THIRD_PARTY.md
localization/{ko,en}/   addons/(gdUnit4)   tests/{unit,integration,module,performance,support,fixtures,manual}/
tools/{module_validator,development,ci}/   build/(.gdignore)   docs/(.gdignore)
```

| 규칙 | 내용 |
|---|---|
| 계층 우선 | `core/<계층>/<기능>/` — 원문 기능 이름은 둘째 마디로 보존 |
| Node 코드 위치 | Node를 쓰는 원문 Core 컴포넌트(SceneManager·PlayerController·CameraController·InputManager·AudioManager·UIManager)는 `presentation/` |
| Core 데이터 | `core/data/{blocks,mechanics,progression,learning,assets}/` — 모듈이 고칠 수 없음 |
| `.gdignore` | `docs/`, `build/`, `tests/fixtures/layer_check/`. **`tools/ci/`는 gdignore 하지 않는다**(`check_scripts.gd`) |
| 내보내기 제외 | `tests/*`, `tools/*`, `addons/gdUnit4/*` (`exclude_filter`) |
| 내보내기 포함 명시 | `include_filter="modules/*/*.json, modules/*/stages/*.json, modules/*/locales/*.json, localization/*/*.json, core/data/*/*.json"` |
| `.uid` | 커밋 대상(`.gitignore`에 넣지 않음) |
| 파일 이름 | 소문자 snake_case ASCII. 대소문자만 다른 파일 금지(OS 간 차이 제거) |

원문 §12와 다른 점 18개와 이유는 ARCHITECTURE §10.3 표가 정본이다(대표: ① core 계층 우선, ② `core/player` → `presentation/explore`·`characters`, ③ `core/domain/board`·`core/data` 추가, ④ 모듈 `locales/`·`scripts/` 추가, ⑤ `addons/`·`tests/{support,fixtures,manual}`·`tools/ci` 추가, ⑥ `presentation/module_hooks`·`hook_host` 추가, ⑦ `docs/` 하위 폴더는 Queen 구조).

## 근거

- 경로 접두만으로 계층을 판정할 수 있어 검사기가 단순하다(ADR-0003).
- 원문 기능 이름을 둘째 마디에 남겨 추적성이 유지된다.
- 원문이 core에 둔 PlayerController가 presentation으로 가는 것은 D-005(결과는 domain이 결정) 때문에 core에 물리 코드가 필요 없어서다.
- gdignore·내보내기 필터는 A1 실측과 ADR-0002 실행 방식에 맞춘다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 원문 §12 그대로(기능 우선) | 계층 자동 검사가 경로로 안 됨, 한 폴더에 계층 혼재 |
| 기능 우선 + 하위 `domain/`·`application/` 폴더(`core/coding/domain/`) | 가능하나 Node 코드가 core 아래 남고, 검사 규칙이 "중간 마디" 일치가 되어 실수 여지. 또 presentation의 기능 폴더와 이중 구조가 된다 |
| 모든 코드를 `src/` 아래로 | 원문 §12의 최상위 이름(core·presentation·modules…)과 멀어진다 |
| `tools/ci/`도 gdignore | ADR-0002의 `check_scripts.gd`를 Godot가 실행할 수 없게 됨(초안에서 철회) |

## 결과

- 장점: 의존 규칙 자동 검사, 원문 이름 추적, 내보내기·테스트 경계 명확.
- 단점: 원문과 폴더 모양이 달라 문서 설명이 필요(ARCHITECTURE §10.3 표). 기능 하나가 여러 계층 폴더에 걸쳐 흩어진다(예: save → domain/save·application/save·infrastructure/save).
- 후속 작업(Phase 1): 폴더 골격·`.gdignore`·`project.godot`·내보내기 프리셋 생성, 확정 구조와 실제 최상위를 비교하는 검사 스크립트(REQ-ARCH-027 수용 기준).

## 관련 REQ·문서

- REQ-ARCH-004·011·027·028·901, REQ-PLAT-015, REQ-L10N-006, REQ-MOD-024
- 원문 §12, BRIEF D-002, ARCHITECTURE §10, ADR-0002, ADR-0003, TECH_SPIKE_REPORT §6·§11

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): 새 경로 — `core/data/modules/`(`module_script_rules.json`), `core/data/presentation/`(`presets.json`), `presentation/app/debug/`(성능 계측, 디버그·벤치만), `tests/scenario/`, `tests/ui/`, `tests/fixtures/ci_selftest/`·`tests/fixtures/i18n_check/`(둘 다 `.gdignore`), `docs/quality/{defects,playtest,checklists}/`, `tools/ci/check_core_untouched.sh`(ARCHITECTURE §10.1).
- 개정(2026-11-28): 내보내기 프리셋에 벤치 3종 `bench_windows`·`bench_linux`·`bench_macos`(릴리스 템플릿 + `custom_features="bench"` + `tests/performance/*` 포함, PERFORMANCE_PLAN §2.2). `HeadlessRunner`·`InstantPresenter`·`VirtualClock`은 `core/application/coding/`(domain/stage가 아님 — ADR-0004 개정).
- 개정(2026-11-29, 수정 라운드 1 — 결정 유지): R1-010 — 문서 이름 없는 `§10.3` 참조를 "ARCHITECTURE §10.3"으로. 새 파일 위치: `core/application/ports/core_data_port.gd`(CoreDataPort), `core/application/game/{game_state,route}.gd`, `core/application/save/save_load_result.gd`, `core/application/stage/{stage_session,stage_card,attempt_info}.gd`, `core/application/progression/progress_change.gd`(ARCHITECTURE §5.14). 테스트 대역은 `tests/support/`에만(접두 `Fake`·`Recording`·`Scripted`·`InMemory` — 계층 검사 R-17).
- 개정(2026-11-29, 수정 라운드 2 — 결정 유지, ARCH_REVIEW AR3-001·002·005·010): 새 파일 위치 — `core/infrastructure/platform/instance_lock.gd`(단일 인스턴스 잠금, ADR-0025 개정)·`core/application/ports/instance_lock_result.gd`, `core/domain/module/schema/scene_text_scanner.gd`(모듈 씬 텍스트 규칙 — ADR-0006 개정), `core/data/modules/module_script_rules.json`의 선택 키 `scene_rules`(같은 파일), `tools/ci/pre_import_check.py`(`--import` 전 엔진 밖 사전 검사 — `.gdignore` 하지 않는 `tools/ci/`, 내보내기 제외 그대로), `tools/development/gdscript_globals_4_7.json`(계층 검사 허용 목록 판정용 전역 함수 전체 목록), `tests/fixtures/modules/scenes_exec/`(실행 가능한 데이터 견본 — 가져오기 대상이지만 테스트가 인스턴스화하지 않음). 런타임 파일 `user://boko.lock/`(디렉터리)·`user://saves/slot_1.conflict-<unix>.json`(DATA_MODEL §12.1). 정본 ARCHITECTURE v0.5 §10.1.
