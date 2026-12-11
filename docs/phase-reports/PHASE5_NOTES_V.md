# Phase 5 메모 — P5-V 단계 1a (모듈 검증기 새 필드 · 4모듈 해금 사슬 세트 검사 · JSON Schema 내보내기 · MT-165) (작업자 메모, 정본 아님)

> 지시: Queen → P5-V(2026-12-11, 계획 ID **MT-165**). 읽은 것: `PHASE5_STEP1_BRIEF.md` §1·§2.2 · `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE5_PLAN.md` ·
> `docs/_shared/BRIEF.md` D-093·D-095·D-096 · `PHASE5_NOTES_S.md`(특히 4절 스텁·5절 CR-S6) · DATA_MODEL v0.7.11(§7.2·§7.8 SolveTogether·§7.12 `fog_radius`·
> §8.2 `completion.finale`·§8.2.2 `hidden_when`·§3·§9) · MODULE_SYSTEM v0.7.10(§3·§5.2·§5.5·§8.3·§9·§12.3 MT-165·§13.1) · `PHASE4_NOTES_M.md`(검증기·CLI 구조).
> 기준 커밋 `beddddf`(`git merge-base --is-ancestor beddddf HEAD` 참 — 시작 HEAD = `beddddf`).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `beddddf`, 작업 트리 깨끗 |
| A. 새 선택 필드 검증 · `validate_set` 4모듈 사슬 | 완료 | 커밋 `3af76ac` — 2절 |
| B. `--export-schema` · 저장소 사본 · MT-165 | 완료 | 커밋 `f0d1038` · 다듬기 `f750005` — 3절 |
| C. MODULE_SYSTEM 해당 줄 · CI | 완료 | 6.1절 — 마지막 run `20261211T144357Z-f750005-ye3f`(실패 = R3 창 모드 9뿐) |

## 2. 새 선택 필드 · 세트 검사 (새 코드 없음 — 157·M6·`--list-codes` 불변)

| 필드·검사 | 어디서 | 코드 · 자리 |
|---|---|---|
| `hub.state_props[].hidden_when` 자기 모듈 대상 | `ModuleValidator` G5(잠금 참조 — `visible_when`과 같은 목록 상수로 둘 다 돈다) | `REF_UNKNOWN_ID` `$.hub.state_props[i].hidden_when.requires[j].stage_id`·`mission_id` |
| 같은 필드의 다른 모듈 대상 | `validate_set`(대상 목록에 `hidden_when` 더함) | `REF_UNLOCK_TARGET_MISSING`(부팅 경고 / `--all` 세트 builtin 오류) |
| 꼴(단계 0 P5-S 선파싱 — Q-S9) | `WorldDefinition.parse`(손대지 않음) | `WORLD_WRONG_TYPE`·`WORLD_BAD_VALUE` · 둘 다 없음 = `WORLD_MISSING_FIELD …visible_when` |
| `completion.finale` | `WorldDefinition.parse`(단계 0 그대로) | bool 아님 = `WORLD_WRONG_TYPE`, null = `WORLD_NULL_NOT_ALLOWED` — 시험만 더함 |
| 스테이지 `solve_together` 꼴 | `StageDefinition.parse`(G2 — 새 `_check_solve_together`) | 객체·null 아님 `STAGE_WRONG_TYPE` · `npc_id` 없음 `STAGE_MISSING_FIELD` · 문자열 아님 `STAGE_WRONG_TYPE` · null `STAGE_NULL_NOT_ALLOWED` · NsId 아님 `ID_BAD_NSID` · 모르는 키 `STAGE_UNKNOWN_FIELD`(경고) |
| `solve_together.npc_id` 참조 | `ModuleValidator._check_world_refs`(G5) | 이 모듈 `npcs[]`에 없음(다른 모듈 NPC 포함) = `REF_UNKNOWN_ID` `$.solve_together.npc_id` |
| `presentation.fog_radius` | `StageRules`(P4 그대로) | 1~16·null 밖 = `STAGE_BAD_VALUE` — 회귀 시험만 더함(0·17·2.5 거부, 1·3·16·null 통과) |
| **해금 사슬 대상 존재**(P5-V 새 판정) | `validate_set` | 대상 모듈이 **있는데** `stage_id` ∉ 그 `stage_list` · `mission_id` ∉ 그 `missions`(`details.reason` = `not_defined`) / `world_stars_at_least` > 3 × 스테이지 수 · `stages_completed_in_world` > 스테이지 수 · `stage_stars_at_least` > 3(`out_of_range`, `needed`·`limit`) → 같은 `REF_UNLOCK_TARGET_MISSING`(W→E 규칙 그대로). 옛 갈래(모듈 없음·격리 — 간주)는 `reason` = `not_loaded` |

- 시험(ID 없음 — 내 ID는 MT-165 하나): `tests/module/test_p5_fields.gd`(4 — 필드마다 통과·실패 쌍, exact 대조) · `tests/module/test_module_set.gd`(5 — 가짜 4모듈 사슬).
- **변이 판별**: ① `hidden_when`을 목록에서 뺌 ② 대상 존재 판정을 늘 "문제 없음"으로 ③ `solve_together` 꼴 검사 호출을 지움 → 9개 중 **4개 실패**(되돌린 뒤 9 통과). 실행 기록 6절.

## 3. JSON Schema 내보내기 (MT-165)

- 생성기 `tools/module_validator/module_schema_export.gd`(`ModuleSchemaExport` — tools 계층, 새 파일) · CLI `--export-schema <dir>`(`validate_modules.gd` — Core 데이터를 읽지 않고 4파일만 쓰고 종료, 표식 줄 `MODULE_VALIDATOR RESULT: PASS modules=0 … checks=0`, 쓰기 실패 = `ERROR reason=schema_write_failed` 종료 3).
- 저장소 사본 `docs/module-system/schema/{manifest,world,stage,locale}.schema.json` = `--export-schema res://docs/module-system/schema`로 **낸 그대로**(손 편집 0).
- "같은 규칙 표": 필드 이름 = 파서의 알려진 키 목록(manifest·dependency·script·world·map·theme·palette·hub·npc·mission·objective·stage·solve_together·execution_limits·locale — 시험이 대조) · enum·범위 = 파서·규칙 상수 · 정규식 = `Ids`·`SchemaReader`·`AssetKeyTable`·`SemVer` 판정 함수와 같은 규칙(시험이 표본 70여 개로 대조).
- 시험 `tests/module/test_schema_export.gd`: **MT-165**(①②③④ — 실제 CLI 하위 프로세스 두 번) + ID 없는 셋(키 목록 대조 · 정규식 대조 · 망가뜨린 문서 20가지를 그 자리에서 거부). 최소 해석기 `tests/module/json_schema_mini.gd`(모르는 키워드를 만나면 문제로 적는다 — 스키마가 앞서 나가면 시험이 깨진다).
- **독립 대조(스크래치 — 커밋 안 함)**: 참조 구현 `jsonschema` 4.26(Draft202012Validator, `build/scratch/p5v/py`에만 설치)로 ① 네 스키마의 메타 스키마 검사 통과 ② W1 · 예제 sky_garden · 견본 sky_garden_min의 모든 문서 위반 0.
- **변이 판별**: (A) 저장소 사본 한 글자 손 편집 + 로컬라이즈 키 정규식 `{2,}` → `{1,}` + 해석기 `required` 무시 → 4개 중 3개 실패 (B) 스테이지 `kind` enum을 `[normal, tutorial]`로 + 스키마에서 `solve_together` 지움 → MT-165 ③ `violations=1`(W1 s12 challenge)·키 목록 시험·망가뜨린 문서 시험 실패. 되돌린 뒤 4 통과.

## 4. 정본과 다르게 한 곳 · 내가 정한 것 (N-V)

- **N-V01 해금 사슬 "대상 없음"을 같은 코드로**: 대상 모듈은 있는데 스테이지·미션이 없거나 수가 닿지 않는 조건은 제품 `UnlockEvaluator`가 간주하지 않아 **영영 잠긴다**(다음 섬 막힘). 새 코드를 만들지 않고 `REF_UNLOCK_TARGET_MISSING`(이름 그대로 "대상 없음")에 `details.reason`으로 갈래를 나눴다 — 157·M6·`--list-codes`·MT-164 불변. 부팅은 경고(격리 안 함 — 옛 규칙과 같은 W), `--all` 세트 builtin = 오류. MODULE_SYSTEM §3.4.4 행·§5.2 메모에 적음. → Queen 확인 **Q-V1**.
- **N-V02 `solve_together` 꼴 검사 자리 = 스테이지 파서(G2)**: CR-S6은 "StageRules에"를 제안했지만 StageRules(G7)는 메커닉 레지스트리가 없으면 돌지 않는다 — 꼴은 공통 스키마 코드(`STAGE_*`)라 `hidden_when` 선파싱(Q-S9)과 같은 자리에 두었다(게임 실행 중 `from_dict`도 같은 판정). NPC 참조만 G5.
- **N-V03 스키마에 Core 데이터 값·Core 버전을 넣지 않음**: 블록·메커닉 id·자산 키 목록·presets 값(카메라·타일 모양)은 넣으면 자동 완성이 좋아지지만, P5-WA·WB가 같은 단계에 `asset_keys.json`을, I0가 Core 0.2.0 버전을 바꾸면 저장소 사본이 그 커밋마다 낡아 MT-165 ②가 남의 병합에서 깨진다. 그래서 스키마 = **코드의 규칙 상수만**(정본 §13.1 "구조만"과 같음). 자산 키·마커·NsId는 꼴(정규식)만.
- **N-V04 스키마의 엄격도**: 검증기가 받아 주는 꼴은 막지 않는 쪽으로 맞췄다 — 모르는 키 허용 · null·빈 문자열을 받는 선택 칸은 `anyOf` · AssetRef 확장자 대소문자 무관 · Core 자산 키 꼴은 모듈 경로에서 뺌 · 허브 소품 `variant`는 문자열|null만(꼴은 Core 배치기 몫 — 검증기 밖) · 프로그램 `next_node_seq` 하한 없음(편집기 복구 규칙). 검증기도 오류로 보는 것만 엄격: `execution_limits` 모르는 키(`additionalProperties: false`) · `resource_rules` 모르는 자원 · 튜토리얼 단계 필수 셋 · `solve_together`·잠금 조건·목표·업적 조건의 필수 파라미터(`if`/`then`) · 스테이지 배경 씬·음악의 빈 문자열(G5 오류 — 월드 theme 음악은 빈 문자열 허용). **검증기가 타입을 보지 않는 몇 칸**(보상 `coins`·`xp` = 정수 ≥ 0, 별 규칙 slack = 정수|null)은 DATA_MODEL 필드 표 타입을 따랐다(스키마가 조금 더 엄격). 콘텐츠 가지(C2~C4) CI의 MT-165 ③이 자기 모듈 문서를 이 스키마로 보므로, 위반이 나면 **데이터를 DATA_MODEL 타입대로** 고친다(콘텐츠 PR은 스키마·시험을 고칠 수 없다 — G-1). → 콘텐츠 작업자에게 알림 요청 **Q-V3**.
- **N-V05 MT-165 ③ 대상 = `res://modules` 열거 + docs 예제 sky_garden**(지금 W1 하나 — P5 게이트 때 4). 견본 루트(`tests/fixtures/modules/**`)는 넣지 않았다(P5-T 소유·바뀔 수 있음). 망가뜨린 문서 시험의 기준 문서만 견본 `manifest_cases/sky_garden_min`.
- **N-V06 MODULE_SYSTEM 판 올림·변경 이력 줄은 하지 않았다**: 같은 단계에 P5-T가 같은 문서(§10)를 고칠 수 있어 머리 줄·이력 표 끝이 겹친다 — 본문 해당 줄만(§3.4.4 행 · §5.2 P5-V 메모 · §9.2 `--export-schema` 줄 · §13.1 행). 판 올림은 Queen 병합 때 또는 단계 6 정본 동기화로. → **Q-V2**.

## 5. Mock 사용

- `InMemoryModuleSource`·`FakeModuleProbe`(견본 메모리 사본 — test_p5_fields·test_module_set) · 최소 JSON Schema 해석기(시험 도구 — 실제 구현 대신 MT-165 ③ 판정에 씀; 독립 대조는 스크래치에서 참조 구현). 그 밖 실물: ModuleService·ModuleValidator·StageDefinition·WorldDefinition·StageRules·UnlockEvaluator·CLI·Core 데이터.

## 6. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git merge-base --is-ancestor beddddf HEAD` | 종료 0 |
| `BOKO_GODOT_HOME=<scratch> tools/ci/to 900 tools/ci/g --headless --path . --import` | 종료 0 |
| `run_tests.sh --add test_p5_fields.gd --add test_module_set.gd` | `9 test cases | 0 errors | 0 failures` |
| 같은 것, 변이 ①②③ 넣고 | `9 test cases | 2 errors | 6 failures` — 실패 시험 4(hidden_when · solve_together · 대상 존재 · 세트 hidden_when) |
| `run_tests.sh --add tests/module --add tests/unit/application/module --add tests/unit/domain/module --add tests/unit/domain/stage --add tests/integration/module`(A 뒤 회귀) | `207 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans` |
| `… --script res://tools/module_validator/validate_modules.gd -- --export-schema res://docs/module-system/schema` | `SCHEMA_EXPORT wrote …` 4줄 · `MODULE_VALIDATOR RESULT: PASS modules=0 … checks=0`, 종료 0 |
| `python3 build/scratch/p5v/xcheck.py <jsonschema 4.26> docs/module-system/schema .`(스크래치) | `metaschema OK` · adventure_island · examples/sky_garden · sky_garden_min `violations 0` · `TOTAL 0` |
| `run_tests.sh --add test_schema_export.gd` | `4 test cases | 0 errors | 0 failures` · `SCHEMA_CHECK modules=1 example=1 docs=22 violations=0` |
| 같은 것, 변이 (A) / (B) | (A) `6 failures` — 실패 시험 3 / (B) `1 errors | 3 failures` · `SCHEMA_CHECK … violations=1` |
| `check_scripts.gd` · `check_layers.sh` | `CHECK files=596 errors=0` · `LAYER_CHECK RESULT: PASS violations=0 files=680` |
| `run_tests.sh --add test_schema_export.gd --add test_p5_fields.gd --add test_module_set.gd --add tests/unit/tools/test_module_cli.gd` | `19 test cases | 0 errors | 0 failures` |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/p5v/r1.log 2>&1; echo $?` · r2 | 0(`R1 ALL PASS` checks=192 findings=0) · 0(`r2/out` 변경 없음) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/p5v/planned.json` | `PLANNED_TESTS RESULT: PASS total=657 r4=pass` |

### 6.1 CI

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `tools/ci/run_ci.sh --phase 4`(커밋 `f0d1038`, 깨끗한 트리) | run **`20261211T142239Z-f0d1038-7jhv`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 하나**(`not_executed=9 failed=0` — 창 모드 9, `--windowed` 없이 예상). C6 `1480 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans` · V6 `xml=1480 static=1480` · V11·V12 PASS · **R1 `required=645 missing=0`** · R4 `planned_total=657` · M1~M7 PASS(`modules=1 loaded=1 … warnings=0 stages_solved=12 checks=157`) · S1 PASS(12 = 12 = 12) · L1 `violations=0 files=680` · T1·PI PASS · G1 `dirty=False` |
| (참고) `check_required_tests.py <그 run의 planned_tests.json·gdunit 사본> --phase 5 --repo .` | `REQUIRED_TESTS RESULT: FAIL phase=5 required=653 missing=4 failed=0` — `missing_in_source: MT-163, MT-164, MT-170, MT-171`(P5-T 몫). **MT-165 실행·통과**(XML `test_export_schema_is_deterministic_and_matches_modules` 실패 없음) |
| 스키마 다듬기(N-V04 — 검증기보다 엄격하던 셋 풀기 · 튜토리얼 필수 셋 더함) 뒤 다시 내기 · 참조 구현 대조 | `TOTAL 0`(메타 스키마 OK · 모듈 위반 0) · `run_tests.sh --add test_schema_export.gd --add test_module_cli.gd` = `10 test cases | 0 failures` · R1 종료 0 |
| **`tools/ci/run_ci.sh --phase 4`(커밋 `f750005`, 깨끗한 트리 — 마지막)** | run **`20261211T144357Z-f750005-ye3f`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 하나**(`not_executed=9 failed=0`). C6 `1480 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans` · V6 `xml=1480 static=1480` · V12 `C6=0` · R1 `required=645 missing=0` · R4 `planned_total=657` · M1~M7 PASS(`stages_solved=12 checks=157`) · S1 PASS · L1 `violations=0 files=680` · G1 `dirty=False` |

## 7. 변경 요청 · Queen 결정 요청

- **Q-V1**(N-V01) 해금 사슬 대상 존재·수 판정을 `REF_UNLOCK_TARGET_MISSING`의 갈래(`details.reason`)로 둔 것 승인 — 대안 = 새 코드(157 → 158, M6·MT-164·`--list-codes`·판정기 숫자 함께).
- **Q-V2**(N-V06) MODULE_SYSTEM 판 올림·변경 이력 줄을 병합 때 Queen이(또는 단계 6) — 이번엔 본문 줄만.
- **Q-V3**(N-V04) 콘텐츠 작업자(C2·C3·C4)에게: 자기 가지 CI의 MT-165 ③이 자기 모듈 문서를 스키마로 본다 — 위반이면 데이터를 DATA_MODEL 타입대로(보상 수 = 정수 등). 스키마를 고칠 일이면 Core 쪽 요청으로.
- 변경 요청 없음(소유 밖 파일을 고치지 않았다).
