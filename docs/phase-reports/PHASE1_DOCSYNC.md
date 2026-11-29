# Phase 1 정본 동기화 결과 (P1-F — 2026-11-29)

> P1-F(Queen 배정)가 단계 1 작업 메모 4개(`PHASE1_NOTES.md`·`_B`·`_C`·`_D`)의 N-항목 전부와 `PHASE1_STEP2_BRIEF.md` §1 결정(D-044·D-045)을 **병합된 코드와 대조**해 분류한 표다. 코드·테스트·도구는 고치지 않았다.
> 분류: **(가) 반영** = 구현이 계약에 더한 것(보조 메서드·선택 인수·이름 규칙·실측 세부)이거나 문서 내부 모순·표기 오류 정정 — 정본에 반영 · **(나) Queen 판단** = 의미 변경·축소 의심, 계약(포트) 변경 요청, 다른 작업자 코드와 충돌 — 고치지 않고 선택지를 적음 · **(다) 기록만** = 진행 기록·실측 메모.
> 기준 커밋 `c7c2266`. "확인한 코드" 열은 이 커밋의 파일:줄이다.

## 1. 요약

(작성 중 — 항목 표가 끝나면 채운다)

## 2. 검사 전후

| 검사 | 전(`c7c2266`) | 후 |
|---|---|---|
| `python3 docs/_shared/review/r1/run_all.py` | `R1 FAIL: 2 findings (CRITICAL 0 / MAJOR 2 / MINOR 0)` — API-USE 6건, ID-MSCODE-USAGE 5건 | (작성 중) |
| `python3 docs/_shared/review/r2/run_all.py` | Must REQ 457 · owner-exact 456 · other-doc-only 1(REQ-PROC-005) · nowhere 0 · 글자 수 위반 0/58 · 형식 누락 ADR 0/28 | (작성 중) |
| `(cd docs/game-design/worlds/sim && python3 verify.py)` | (작성 중) | (작성 중) |

## 3. 항목 표

### 3.1 P1-A (`PHASE1_NOTES.md`)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-01 | (가) | `tools/ci/check_scripts.gd:49-53` | TEST_PLAN §4.1 C2 행 | 실행 중인 자기 자신은 다시 로드하지 않고 `files=N`에만 센다(4.7.2 재로드 = Opcode 31 뒤 멈춤 실측) — V10 바깥 계수와 같게. 실측 세부 더하기 |
| N-02 | (다) | `project.godot`(고정 줄 4개) — PS-T02·T03·T13·T15가 텍스트로 지킴 | — | `ProjectSettings.save()`가 기본값과 같은 줄을 쓰지 않아 손으로 둠. 개발 규칙("에디터 저장 뒤 CI")이고 검사가 이미 잡는다 |
| N-03 | (가) 이미 반영 | `core/domain/common/result.gd` | ARCHITECTURE §5.1(v0.8, D-043) | 이번 변경 없음 |
| N-04 | (가) | `core/domain/common/semver.gd:6`(`_MAX_PART_DIGITS = 18`) | DATA_MODEL §1.3 SemVer 줄 | 숫자 마디 19자리 이상 = 형식 오류(int64 범위) — 정규식에 없던 실측 세부 더하기(정상 버전 값의 의미는 그대로) |
| N-05 | (가) | `core/domain/coding/command.gd:1-4`, `sense_result.gd`, `core/domain/stage/goal_status.gd`, `core/domain/board/{board_snapshot,command_outcome,simulation_event}.gd`, `core/domain/coding/{failure_info,validation_issue}.gd`, `core/domain/progression/unlock_condition.gd`(머리 `[P1 스텁 — 실제 구현 P3]`) | ARCHITECTURE §13.0 표(새 행) | 포트(§5.2·§5.3) 시그니처에 나오는 domain 값 타입 9개가 스텁 표에 없던 누락. 단계 간 상호 참조 골격은 병합으로 구현 작업자가 이어받아 끝남(나머지는 진행 기록) |
| N-06 | (가) | `core/domain/coding/block_registry.gd:1-27`(`_init(core_version)`·`register_catalog`·`freeze`·`is_frozen`·`has_block`), `core/domain/board/mechanic_registry.gd:9-13`, `core/application/coding/execution_debugger.gd`, `core/application/stage/mission_service.gd`, `core/application/progression/progression_service.gd` | ARCHITECTURE §13.0 표 AppServices 행 보충 | 정본 시그니처가 아직 없는 스텁의 P1 범위(BlockRegistry는 CODING_ENGINE §2 중 BlockDefinition이 필요 없는 부분만, 나머지는 클래스만)를 적음 |
| N-07 | (가) | `presentation/app/app.gd:7`·`:14`(`window.min_size = MIN_WINDOW_SIZE`) | ARCHITECTURE §12.1 표(새 행) | D-017 최소 창 1280×720은 4.7.2 ProjectSettings에 항목이 없어 `App._ready()`가 적용(I/O 없음) — P1-E가 유지 |
| N-08 | (나) | `project.godot` `[input]`(`debug_overlay` F3 배정 — 모든 빌드 공통 파일) | — | ADR-0026 결정 4 표 "`debug_overlay` — 릴리스 빌드는 배정 없음"과 다름(아래 §1 Q-1). 나머지(`ui_*` 게임패드 이벤트 제거, `program_*` 미배정, 물리 키)는 ADR과 같다 |
| N-09 | (가) 이미 반영 | `addons/gdUnit4/src/core/GdUnitSettings.gd` 키 | TEST_PLAN §3.10 PS-T03(v0.6) | 이번 변경 없음 |
| N-10 | (가) | `tools/development/layer_rules.json:2`·`:94`·`:200`·`:206`·`:292`(최상위 키 20개) | ARCHITECTURE §2.4 "규칙 파일" 아래 한 줄 | 요지 JSON 밖 보충 키(`format`·`note`·`core_layers`·`presentation_layers`·`forbidden_by_path_rule`·`r12_forbidden`·`asset_keys`)와 위반 `symbol` 값 목록을 적음 — 규칙 의미 불변 |
| N-11 | (가) | `tools/development/layer_check.gd:9`(`preload("layer_check_core.gd")`), `tools/development/layer_check_core.gd`(class_name 없음) | ARCHITECTURE §2.4 실행 방식 | CLI(`layer_check.gd`) + 본체(`layer_check_core.gd`) 두 파일 — LC-T가 본체를 같은 프로세스에서 부른다. 자립 스크립트 규칙(G-5) 그대로 |
| N-12 | (가) 이미 반영 | `tests/unit/tools/test_layer_rules.gd` LC-T20 | TEST_PLAN §3.11 LC-T20(v0.6) | 이번 변경 없음 |
| N-13 | (가) | `tools/ci/pre_import_check.py:16-17`·`:28`·`:52-61` | TEST_PLAN §4.1 C0b 행 | 규칙 데이터 `module_script_rules.json`(P4)이 없으면 MODULE_SYSTEM §3.6.2a 표 값을 내장 기본값으로 쓰고 출력 첫 줄에 적는다(같은 값 — 규칙 축소 없음) |
| N-14 | (가) | `tools/ci/ci_pipeline.py:10`·`:37`(`phase` 기본 0) | TEST_PLAN §4 명령 블록 | `run_ci.sh` 기본 = `--phase 0`(요구 집합이 비어 R1 공집합, R2~R5는 언제나 판정) |
| N-15 | (가) 이미 반영 | `tools/ci/judge_ci.py:23`(`DUE_PHASE`)·`:304` | TEST_PLAN §4.1 "아직 없는 도구"(v0.6, D-041) | 이번 변경 없음 |
| N-16 | (가) | `tools/ci/extract_planned_tests.py:7`·`:34-42`(`PHASE_EXCEPTIONS`)·`:118-128` | TEST_PLAN §5.2 | 적용 Phase 결정 순서(표의 Phase 열 → 이름 칸 `(P<n>)` → §2 스위트 Phase)와 실행 모드(이름 칸 `(창 모드)`)를 적음. 조건부 = `tests/plan_decisions.json` pending(INST-T01·T02·RW-T08) — 이미 정본과 같음 |
| N-17 | (가) | `tools/ci/judge_ci.py:98-110`(V2 = C0·C0b·C1·C2·C3·C4 도구·C6)·`:202`(V6)·`:233`(V9 `C9_*` 제외)·`:255-266`(V10) | TEST_PLAN §4.2 V2·V6·V9·V10 | V2에 C0b, V6 정적 계수 폴더, V9가 판정기 자신의 로그를 뺌, V10 바깥 계수 규칙(애드온·숨김·`.gdignore` 폴더 제외) — 판정 세부 더하기 |
| N-18 | (가) | `tests/fixtures/ci_selftest/self_08a`·`self_08b`·`self_10a`·`self_10b`, `tools/ci/ci_pipeline.py:11`·`:208-209`(`selftest_options`) | TEST_PLAN §3.12 표 아래 한 줄 | SELF-08·10의 두 경우를 각각 기록, SELF-10 ①은 P1에 요구되는 LC-T01로(표의 예 PV-T27은 P3 ID라 `--phase 1` R1 대상이 아님), 자기 검증 전용 옵션은 `run.json`에 남음 |
| N-19 | (다) | `tools/ci/run_ci.sh:7`, `tools/ci/ci_pipeline.py:252-253` | — | 진입점 = 파이썬 오케스트레이터(정본 명령 그대로). `.ps1`은 TEST_PLAN대로 P8(D-043), `--windowed`는 P1-E 몫 |
| N-20 | (다) | `export_presets.cfg`(프리셋 6개) | — | PS-T07용 필터만 채움, 플랫폼 옵션은 P8 — 진행 기록 |
| N-21 | (가) 이미 반영 | `core/domain/common/asset_key_table.gd` | DATA_MODEL §1.6 예시 `mat`(v0.7.1, D-043) | 이번 변경 없음 |
| N-22 | (가) 이미 반영 | `tools/development/layer_rules.json` `exceptions` | ARCHITECTURE §2.4(v0.8, D-042) | 이번 변경 없음 |
| N-23 | (다) | `project.godot`(`[editor_plugins]` 없음) | — | GdUnit4 CLI는 플러그인 없이 돈다. 개발자 선택 — 정본 요구 없음 |
| N-24 | (다) | `tests/unit/tools/test_layer_rules.gd`(LC-T31·T32 (가)=(나) 실측 통과) | — | 엔진 실측 기록(`get_dependencies()` 항목 꼴 등) — 정본 §2.4 알고리즘 4와 일치, 바꿀 것 없음 |

### 3.2 P1-B (`PHASE1_NOTES_B.md`)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|

### 3.3 P1-C (`PHASE1_NOTES_C.md`)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|

### 3.4 P1-D (`PHASE1_NOTES_D.md`)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|

### 3.5 단계 2 지시 §1 결정 (D-044·D-045)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
