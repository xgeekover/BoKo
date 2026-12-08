# Phase 4 메모 — P4-T 단계 2 (모듈 오류 표 시험 · 견본) (작업자 메모, 정본 아님)

> 지시: Queen → P4-T(2026-12-08). 읽은 것: `PHASE4_STEP2_BRIEF.md` §1·§2·§3·§4.6, `PHASE4_PLAN.md` 부록 A(T 행)·B-2,
> `docs/_shared/BRIEF.md` D-071~D-076, MODULE_SYSTEM §3.1·§3.4(오류 코드 정본)·§5.4·§12.1~§12.3, 제품 `core/application/module/module_validator.gd`·
> `module_service.gd`·`core/domain/module/{module_manifest,dependency_resolver,module_dependency,module_script_decl}.gd`·`schema/schema_reader.gd`,
> 시험 도우미 `tests/support/{module_fixture_patcher,raw_dir_module_source,in_memory_module_source,fake_module_probe}.gd`, 기존 견본 `tests/fixtures/modules/valid/**`·
> `docs/module-system/examples/sky_garden`, `tools/ci/check_required_tests.py`(`expand()` — 범위 태그 펼침 규칙: `A..B` 같은 접두·같은 자리 수 연속, 쉼표로 여러 범위).
> 기준 커밋 `3b6eeb0`(`git merge-base --is-ancestor 3b6eeb0 HEAD` 참). 계획 ID 61(MT-010~037 · 040~045 · 047~048 · 050~057 · 060~066 · 070~079).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `3b6eeb0`, 깨끗 |
| A. 기준 견본 | 완료 | `tests/fixtures/modules/manifest_cases/sky_garden_min`(docs 예제 이름만 바꿈 — N-T01) + 썸네일 `.import` |
| B. 표 구동기 | 완료 | `manifest_cases/module_case_table.gd`(class_name 없음, preload) — N-T04·N-T05 |
| C. 패치 표 5개 + 시험 5개 | 완료 | 아래 §2. 사례 75(대기 7) |
| D. 변이 확인 | 완료 | 표마다 틀린 기대 하나씩(5건) → 5건 모두 해당 시험만 실패, 되돌림 확인(§5) |
| E. CI | 완료 | §5.1 — 내 ID 61 실행·통과, failed 0, FAIL은 예상 항목만 |

## 2. 만든 것

| 파일 | 계획 ID(범위 태그) | 사례 | 대기 |
|---|---|---|---|
| `tests/module/test_manifest_errors.gd` `test_manifest_error_table` | `MT-010..MT-037` | 30(MT-035 = 3꼴) | 0 |
| (같은 파일) `test_base_fixture_is_clean` | ID 없음 — 기준 견본이 메모리 사본·실제 파일(ResModuleSource) 모두 FULL 문제 0 | — | — |
| `tests/module/test_missing_resources.gd` `test_missing_resource_table` | `MT-040..MT-045, MT-047..MT-048` | 11 | 4 |
| `tests/module/test_duplicate_ids.gd` `test_duplicate_id_table` | `MT-050..MT-057` | 11 | 2 |
| `tests/module/test_version_mismatch.gd` `test_version_mismatch_table` | `MT-060..MT-066` | 10 | 1 |
| `tests/module/test_dependency_errors.gd` `test_dependency_error_table` | `MT-070..MT-079` | 13 | 0 |

- 표: `tests/fixtures/modules/{manifest_cases/manifest_cases.json, resources_missing/resource_cases.json, dup_module/duplicate_cases.json, version_cases/version_cases.json, deps/dependency_cases.json}`.
- 표 구동(시험 함수 하나 = 표 하나): ① 기준 견본 문제 0 확인 ② 표의 case_id가 함수 범위의 ID를 **빠짐없이·범위 밖 없이** 덮는지(사례 없는 ID = 실패) ③ 사례마다 견본 만들기(실패 = 실패 — 대기 사례도) → 제품 검증 → §12.1 판정(문제 = 적힌 키만 비교하는 부분 집합, 상태 = 정확히, 필요하면 경고·오류 개수·`details`) ④ 출력 줄 `MT_TABLE_SUMMARY table=… ids=… cases=… matched=… pending=… pending_now_matching=… failures=…`, 대기 사례마다 `MT_TABLE … PENDING(…) expected=… actual=…`.
- 실행기 두 가지: `validate`(제품 ModuleValidator — FULL, `solve`·`inspect_scenes`·`probe_scripts` 끔. F1~F3는 이 표들의 대상이 아니다 — 단 MT-048은 F1을 켠다) · `boot`(제품 ModuleService.discover_all — BOOT·디버그 빌드: 검증 → module_id 중복 → DependencyResolver → WorldRegistry 등록 — MT-050·066·070~077·079).
- 검증기 생성 = 실제 Core 데이터(`CoreDataLoader` → BlockRegistry·MechanicRegistry·AssetKeyTable·ModuleScriptRules), `core_catalogs`·`solutions` = null(P4-M 몫).

## 3. 검증기 대기 (P4-M에게 가는 변경 요청 — 시험은 정본 기대대로, 표에 `pending` 표시)

지금 제품 검증기(P1 — manifest·world 수준)가 정본 기대 코드를 내지 않는 사례 **7개**. 견본은 만들어지고 검증기도 돌지만 대조를 실패로 세지 않는다(출력 줄에 남음).
P4-M 병합 뒤 Queen이 표에서 `"pending"` 키를 지운다(`PENDING_NOW_MATCHES` 줄이 나오면 지울 때가 됐다는 신호). 지우고 실패하면 아래 "견본 꼴"이 M 구현과 맞는지 먼저 본다.

| # | ID | 기대 코드(정본) | 견본(표 · 사례) | 지금 결과 | M 몫(그룹) |
|---|---|---|---|---|---|
| 1 | MT-045 | `REF_RESOURCE_NOT_FOUND` `stages/s01.json` `$.presentation.backdrop_scene` | resource_cases "stage backdrop scene missing" — s01 `presentation.backdrop_scene = scenes/backdrop.tscn`(없음) | loaded, 문제 0 | G5 자산 참조에 스테이지 `presentation.backdrop_scene`·`music` 추가(§3.4.4 표 그대로). 같은 ID의 월드 음악·지도 아이콘 2개는 지금도 통과 |
| 2 | MT-047 | `REF_SCENE_DEPENDENCY_MISSING` | resource_cases "hub scene depends on a missing texture" — `InMemoryModuleSource.scene_inspections`에 `scenes/hub.tscn` 의존 `assets/textures/missing_grass.png`(모듈 안 · 없음) 주입 | loaded, 문제 0 | G5 씬 의존 검사(`ModuleSourcePort.inspect_scene` → 의존마다 `resource_exists`). 제품 `ResModuleSource.inspect_scene`은 아직 not_implemented(P4-K 소유 — `core/infrastructure/module/**`) |
| 3 | MT-048 | `REF_MARKER_NOT_UNIQUE`(F) | resource_cases "marker NpcPoppy twice…" — 허브 씬 텍스트에 `Props/NpcPoppy` 추가 + FakeModuleProbe에 같은 노드 목록 주입, FULL `inspect_scenes = true` | loaded, 문제 0 | F1 씬 마커(`ModuleProbePort.probe_scene`의 `node_paths`·`node_names`) |
| 4 | MT-048 | `REF_MARKER_WRONG_TYPE`(F) | resource_cases "PlayerSpawn is a Node3D" — 텍스트·FakeModuleProbe 모두 `PlayerSpawn` = Node3D | loaded, 문제 0 | F1(`node_types`) |
| 5 | MT-055 | `ID_DUPLICATE` `stages/s01.json` | duplicate_cases "entity id gem_1 twice" — s01 `entities`에 `gem_1` 하나 더 | loaded, 문제 0 | G4/G7 스테이지 안 유일성(엔티티 `id`) |
| 6 | MT-055 | `ID_DUPLICATE` `stages/s01.json` | duplicate_cases "solution_id twice" — 두 번째 해답 `solution_id = par` | loaded, 문제 0 | G4/G7(`solution_id`). 같은 ID의 `script_id` 중복은 지금도 통과 |
| 7 | MT-064 | `VERSION_FEATURE_TOO_NEW` `stages/s01.json` | version_cases — 시험용 MechanicRegistry(Core 18종 + `fixture_future_gem` since_core 0.2.0, gem 정의 복사), Core 0.2.0, s01에 그 엔티티 하나 | loaded, 문제 0 | G7 메커닉·블록 `since_core` > `minimum_core_version`(§3.4.3). **검증기 생성자의 `mechanics`를 실제로 써야** 시험 레지스트리가 먹힌다 |

- 대기 아님(지금 제품이 정본대로 냄 — 68사례): MT-010~037 전부 · MT-040~044 · MT-045(월드 2개) · MT-050~054 · MT-055(script_id) · MT-056·057 · MT-060~063·065·066 · MT-070~079.
- 대기 수가 함수마다 보이는 곳: GdUnit 표준 출력(위 요약 줄 — `build/ci/<run_id>/` C6 로그) · 이 표.

## 4. 정본과 다르게 한 곳

- **N-T01 기준 견본 위치**: 정본 §12.2는 `base/sky_garden_min`이지만 `base/`는 P4-M 소유(브리프 §4.5) → 내 소유 `manifest_cases/sky_garden_min`에 두었다. 내용 = `docs/module-system/examples/sky_garden`에서 `sky_garden` → `sky_garden_min`, 바꾼 곳 둘: world `unlock.requires = []`(다른 모듈 대상 잠금이면 `REF_UNLOCK_TARGET_MISSING` 경고가 나 "경고 0" 기준이 깨짐) · manifest 선택 필드 `trust_level` 뺌(external 출처 사례가 신뢰 상승 오류 없이 돌게 — MT-037은 패치로 더한다). 썸네일 512×288(예제 그대로). → **Queen 결정 요청 Q-T1**.
- **N-T02 패치 표 위치**: 정본 §12.2는 `tests/fixtures/modules_text/cases/*.json`이지만 `modules_text/**`는 P4-K 소유 → 표를 각 소유 하위 디렉터리에(`manifest_cases/manifest_cases.json` 등). 가져오기 대상 폴더지만 `.json`은 `.import`가 생기지 않는다(확인).
- **N-T03 "부재"·복사 견본을 메모리에서**: §12.2의 `resources_missing/`(실제로 없는 모듈들)·`dup_module/`(두 디렉터리 + external 사본)·`deps/<시나리오>/`를 디렉터리로 복제하지 않고, 기준의 메모리 사본에서 파일을 지우거나(`delete`) 다른 디렉터리·출처·module_id로 복사해 만든다(지시 "base 원본 + 패치 표로 파일 수를 줄인다"). 그래서 그 폴더들에는 표 JSON 하나씩만 있다. 실제 파일 경로(ResModuleSource)는 `test_base_fixture_is_clean`이 기준 견본으로 본다.
- **N-T04 보충 op 두 개**: `delete`(파일 지우기) · `text_replace`(원본 텍스트 한 곳 바꾸기 — 정확히 1번 나와야 함). 줄 번호가 뜻을 갖는 MT-010(쉼표 빠짐 line 4)·MT-056·MT-057(중복 키 두 줄 번호)은 JSON 패치로는 다시 직렬화돼 줄이 바뀌므로 텍스트로. `ModuleFixturePatcher`(tests/support — 단계 2 소유 P4-A)는 고치지 않고 표 구동기가 먼저 처리한다.
- **N-T05 표 구동기 위치**: 공용 도우미를 둘 내 소유 경로가 없어(tests/support = P4-A, tests/module 나머지 = P4-M) `tests/fixtures/modules/manifest_cases/module_case_table.gd`(class_name 없음 — §12.2 견본 규칙)에. → 변경 요청 CR-T2(선택).
- **N-T06 모듈 이름**: 정본 F군의 a·b·c·x·y·z·d·e·f·g → `mod_a`…(module_id 정규식 3자 이상). MT-079 "f·e·d 차례로 발견"은 출처 4개(s_f·s_e·s_d·s_g 차례 — 출처 안 나열은 이름순이라)로 만든다.
- **N-T07 MT-010 "4번째 줄 쉼표 빠짐"의 읽기**: 3번째 줄 끝 쉼표를 빼면 파서가 4번째 줄 첫 토큰에서 멈춰 `JSON_PARSE_ERROR` line 4(기존 `test_module_validator.gd`와 같은 관찰). 4번째 줄 끝 쉼표를 빼면 line 5가 된다.
- **N-T08 MT-045 "배경 씬"** = 스테이지 `presentation.backdrop_scene`(DATA_MODEL §7.12 — 월드에는 배경 씬 필드가 없음). 월드 음악 = `theme.music`, 아이콘 = `map.icon`.
- **N-T09 MT-047·048의 대역 꼴**(Mock): 씬 의존 = `InMemoryModuleSource.scene_inspections`(`dependencies`·`dependency_refs` — 모듈 상대 경로를 출처 경로로), 마커 = `FakeModuleProbe.scenes`(`node_paths`·`node_names`·`node_types`). M이 다른 경로(예: 씬 텍스트 직접 해석)로 구현하면 Queen이 대기 표시를 지울 때 표의 `inspect_scenes`·`probe_scenes`를 맞춘다 — 허브 씬 **텍스트**도 같은 뜻으로 바꿔 두었다(MT-048).
- **N-T10 MT-050 판정**: "둘 다 quarantined(하나는 MANIFEST_ID_DIR_MISMATCH도)" · "external만 quarantined"에 더해 builtin 쪽 `loaded`·등록 순서 `[sky_garden_min]`까지 본다.

## 5. 실제로 돌린 명령과 결과

- 가져오기: `BOKO_GODOT_HOME=build/scratch/T/home tools/ci/to 600 tools/ci/g --headless --path . --import` → 종료 0(새 `.uid` 6개·썸네일 `.import` 생성).
- 모듈 시험만: `tools/ci/run_tests.sh --report-dir res://build/scratch/T/gd3 --add res://tests/module` → 종료 0, 6 testcase PASSED. 요약 줄:
  `manifest_cases ids=28 cases=30 matched=30 pending=0` · `resource_cases ids=8 cases=11 matched=7 pending=4` · `duplicate_cases ids=8 cases=11 matched=9 pending=2` · `version_cases ids=7 cases=10 matched=9 pending=1` · `dependency_cases ids=10 cases=13 matched=13 pending=0` (모두 `failures=0`, `pending_now_matching=0`).
- 변이 확인(`build/scratch/T/mutate.py` → 시험 → `git checkout -- tests/fixtures/modules`): MT-022 기대 코드 바꿈 · MT-079 순서 뒤집음 · MT-064 대기 표시 지움 · MT-050 사례 뺌 · MT-040 상태 loaded → 다섯 시험 함수가 각각 그 사례만 실패(`missing issue` · `registration order` · `status loaded, expected quarantined` · `no case for MT-050` · `status quarantined, expected loaded`). 되돌린 뒤 `git status` 깨끗.
- CI: (아래 §5.1)

### 5.1 CI

- `tools/ci/run_ci.sh --phase 4` → run `20261208T101653Z-a66a60f-m1sb`(커밋 `a66a60f`, dirty=False), 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=10` — **예상된 FAIL**(브리프 §3): M1~M7·S1 = 모듈 CLI 없음(`validator_not_implemented`) · R1 `required=645 missing=156`(다른 작업자 ID) · R3 `not_executed=9`(창 모드 ID만) · `failed=0`.
- `required_tests.json`: found_in_source 489(+61 = 내 ID) · executed_passed 480 · **failed 0** · 내 61개 ID는 `missing_in_source`·`not_executed`·`failed` 어디에도 없음(모두 실행·통과).
- 그 밖 검사 PASS: V1~V11(V6 `xml=1084 static=1084` — testcase 1,078 → 1,084, +6 = 내 시험 함수 6개) · PI · L1(`violations=0 files=523`) · T1(브랜드·i18n·씬 성능·에셋) · R2 · R4(`planned_total=656`) · R5 · G1(dirty=False).
- 기존 P1~P3 시험 깨짐 0(V2 `all 0`, failed 0).
- C6 로그의 표 요약 줄 5개 = §5 모듈 시험만 돌린 것과 같음, `PENDING(` 줄 7개.
- 문서 검사(메모를 더한 뒤): `python3 docs/_shared/review/r1/run_all.py` → 종료 0(`checks=192 passed=192 … R1 ALL PASS`) · `python3 docs/_shared/review/r2/run_all.py` → 종료 0(`req_coverage.json` 바뀜 없음) · `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/T/planned.json` → `total=656 r4=pass`.

## 6. 변경 요청 · Queen 결정 요청

- **CR-T1 → P4-M**: §3 표 7건(G5 backdrop·씬 의존 · F1 마커 2 · G4/G7 스테이지 안 유일성 2 · G7 `since_core`). 구현하면 `tests/module/test_{missing_resources,duplicate_ids,version_mismatch}.gd`가 `PENDING_NOW_MATCHES`를 찍는다 → Queen이 표의 `pending` 키를 지운다.
- **CR-T2 → P4-A(선택)**: 표 구동기(`module_case_table.gd`)를 `tests/support/`로 옮기고 `delete`·`text_replace` op를 `ModuleFixturePatcher`에 넣을지. 지금 꼴로도 동작한다 — 옮기면 시험 5개의 preload 한 줄씩만 바뀐다.
- **Q-T1 → Queen**: 기준 견본 둘(`base/sky_garden_min` — M이 MT-001·046용으로 만들면 · 내 `manifest_cases/sky_garden_min`)을 하나로 합칠지. 합치면 `module_case_table.gd`의 `BASE_DIR`·`BASE_ROOT` 두 줄만 바꾸면 된다(단 그 기준이 FULL 문제 0·경고 0이고 NPC `NpcPoppy` 허브 마커·s01 `gem_1`·`reference_solutions[1]` 등 표가 기대는 모양이어야 함 — `test_base_fixture_is_clean`이 첫 확인).

## 7. Mock 사용 목록

| 대역 | 어디 | 실물 대신 |
|---|---|---|
| `InMemoryModuleSource`(tests/support) | 모든 사례 | 모듈 파일 출처(ResModuleSource) — 기준 사본 + 패치. external 출처 흉내(trust external) |
| `InMemoryModuleSource.scene_inspections` | MT-047 | `ModuleSourcePort.inspect_scene` 의존 목록 |
| `FakeModuleProbe`(tests/support) | 모든 사례(기본 = 기준 허브 실제 노드), MT-048(주입) | 제품 GodotModuleProbe(P4-K — 아직 없음) |
| 시험용 MechanicRegistry | MT-064 | Core 메커닉 + since_core 0.2.0 가짜 엔티티 하나 |
| `flow_test_support.gd` tracked_logger | 모든 실행 | 로그 싱크(MemoryLogSink — 소비 안 한 ERROR 0을 after_test가 단언) |

실물: 제품 ModuleValidator · ModuleService · DependencyResolver · WorldRegistry · ModuleManifest/WorldDefinition/StageDefinition 해석 · StrictJsonScanner · Core 데이터 4종 · (기준 견본 확인) ResModuleSource.
