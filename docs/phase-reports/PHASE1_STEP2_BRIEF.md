# Phase 1 단계 2 지시 (Queen → P1-E 셸·조립, P1-F 정본 동기화 — 2026-11-29)

> 단계 1(P1-B·C·D)은 메인에 병합됐다(`61e2d98`, 메인 `run_ci.sh` PASS 348 testcase). 단계 1 공통 규칙 `PHASE1_WAVE1_BRIEF.md` §2~§5(작업 공간·소유·테스트 규칙·기록·커밋·보고)는 **그대로 적용**한다. 아래는 단계 2에서 달라지거나 더해지는 것.

## 1. Queen 결정 (BRIEF D-044·D-045 — 단계 1 결정 요청 처리)

| # | 결정 | 근거·요청 |
|---|---|---|
| D44-1 | **불러오기 안내는 표시 경로 하나**: SaveManager는 불러오기 안내(`recovered_backup`·`created_after_corrupt`·`read_only`)를 `SaveLoadResult.notice_key`로만 돌려주고 `toast_requested`를 **보내지 않는다**(부팅 중엔 화면이 아직 없어 토스트가 사라진다). 메인 메뉴가 처음 열린 뒤 셸이 그 키를 한 번 보여 준다. 실행 중 저장 실패 토스트(`save_failed` → `toast_requested`)는 그대로 | P1-B 요청 6-2. **P1-E가** `save_manager.gd`의 해당 emit과 그 단언(테스트 2곳)을 고친다 |
| D44-2 | SD-T26(부팅 중 잠금 결과 처리) → **P1-E 몫** | P1-B 요청 6-1 |
| D44-3 | 저장 견본 폴더는 `tests/fixtures/saves/`(정본 표기 — 단계 1 지시의 `save/`는 오타) | P1-B 요청 6-5 |
| D44-4 | **IT-LO-08은 지금 "부분 통과"**(와이어프레임 상자 대체 배치). P1-E가 Phase 1 실제 화면(메인 메뉴·설정·시험 씬·일시정지·안내 상자·토스트)을 실제 테마로 재는 검사를 **더해야** 완전 통과 | P1-C 요청 6-2, N-C13 |
| D44-5 | 테마 글꼴: 제목·버튼·블록 = Jua **→ Pretendard 대체 사슬**(Jua에 `–`·`·`·`…` 없음 — N-C09 실측), 본문·숫자 = Pretendard. **`allow_system_fallback = false`**(OS마다 다른 대체 글꼴 금지 — 글자 범위는 `test_font_coverage.gd`가 보증). 글꼴을 얕게 `duplicate()`하지 않는다(BRIEF §8) | P1-C 요청 6-5 |
| D44-6 | EventManager 구독은 **메서드 Callable만**(람다 금지 — §4.4, LK-T10 실측 N-C07·N-B28: 람다는 객체 해제 뒤 연결이 남는다). 정적 규칙(계층 검사 새 규칙)은 단계 3 검토 뒤 Queen이 정한다 | P1-C 요청 6-1 |
| D44-7 | 정리 대상으로 기록(이번 단계에서 고치지 않음): ProgressSnapshot(P1-D 임시 다리) ↔ ProgressView(P1-B) 통합, JsonCatalogLoader 어휘 검사 ↔ StrictJsonScanner 통합 | P1-B 6-4·P1-D Q-D2·P1-C 6-3 |
| **D-045** | **뒤 Phase 산출물을 전제로 하는 P1 계획 ID**(예: IT-SL-01 "W1 s01~s03 기준 해답으로 진행" — W1은 P4, 코딩 엔진은 P3): ① P1에서는 **같은 공개 계약 경로**를 `tests/fixtures/modules/` 견본으로 실행하는 변형으로 시험한다(함수 이름·`@test-id` 그대로, 파일 머리에 "P1 변형 — 원형은 P<n>" 주석) ② 변형은 공개 API만 쓴다 — 저장 파일·`SaveData`를 직접 꾸미거나 내부를 우회하면 안 된다 ③ 변형 내용을 메모와 Phase 보고서 "변형 실행" 표에 적는다 ④ 원래 전제가 생기는 Phase에서 원형으로 다시 실행한다(그 Phase 요구 ID에 포함 — TEST_PLAN에 기록). 공개 계약으로도 변형이 불가능하면 "전제 없음"으로 보고(꾸미지 않는다) | IT-SL-01·IT-LO-03 등 |

## 2. P1-E 셸·조립 (worktree)

**소유**: `presentation/**`, `core/application/composition`이 아닌 **`presentation/app/composition/**`**(CompositionRoot·AppServices — ARCHITECTURE §10.1 위치 그대로), `tests/support/test_services.gd`, `tests/integration/{scene,app,save,localization,logging}/**`의 **새 파일**, `tests/ui/**`, `tests/integration/save/instance_harness.sh`, 창 모드 W1에 필요한 **`tools/ci/{run_ci.sh,ci_pipeline.py,run_tests.sh,judge_ci.py}`의 W1 부분만**(기존 판정·SELF 결과가 바뀌면 안 된다 — `judge_ci.py --selftest` PASS 유지 확인), D44-1의 `core/application/save/save_manager.gd` emit 한 곳과 그 테스트 단언, 카탈로그 `localization/{ko,en}/*.json`(새 화면 키 — 두 로케일 같은 커밋), `docs/phase-reports/PHASE1_NOTES_E.md`. `project.godot`은 메인 씬·Autoload 등 **조립에 꼭 필요한 줄만**(PS-T 검사가 PASS로 남아야 함 — 바꾼 줄을 메모에 적는다).

**계약**: ARCHITECTURE §4.1(App) · §4.2(AppServices·조립 순서 — 잠금이 맨 앞) · §6.1(부팅 순서) · §7.1(노드별 `process_mode`) · §7.4(전환 절차 S1~S5·SC-*) · R-18(트리 일시정지 적용 = Main만) · R-19(presentation에서 흐름·저장 직접 호출 금지) · §5.14(매니저 API) · UI_UX_SPEC(WF-01 부팅·WF-02 메인 메뉴·WF-06 설정·WF-10 일시정지·WF-14 안내, §7.4 크기 토큰·D-036 UI 배율 하한 1.0) · ADR-0026(입력).

**만들 것**: App(Autoload — N-07 최소 창 1280×720 유지, `_ready()` I/O 없음) · Main · SceneManager · CompositionRoot·AppServices·`dev_services()` · UIManager 최소(화면 스택 push/pop) · 테마(D44-5) · 메인 메뉴 · 설정(언어 전환 ko↔en, `SettingsService.set_value(section, key, value)`) · 시험 씬(`GameManager.open_test_scene()`) · 일시정지 메뉴 최소 · 부팅 오류 화면 · "이미 실행 중" 안내(LK-5) · 불러오기 안내 표시(D44-1) · `TestServices.build(overrides)` · 창 모드 W1(`tools/ci/run_ci.sh --windowed` — TEST_PLAN §4.1 W1 행).

**단계 1이 넘긴 것(꼭 반영)**: `PHASE1_NOTES_D.md` Q-D4 ①~⑧(특히 `validation.is_debug_build = platform.is_debug_build()`, `report_updated → module_report_ready` 중계, 잠금 held면 FileModuleReportSink 없음), `PHASE1_NOTES_B.md`의 P1-E 항목(`GodotPlatformAdapter.request_quit`에 `quit_handler` 주입, 하트비트는 잠금 `acquired`·`acquired_stale`일 때만, LK-5 held면 저장·설정 읽기·쓰기 0·FileLogSink 없음), `PHASE1_NOTES_C.md`의 P1-E 항목(영어 슬로건 OD-20 미결정 → WF-01대로 en 화면에서 슬로건 줄 처리, 새 키는 ko·en 동시).

**계획 ID(자기 몫)**: LK-T01·T03·T05 · ES-T12 · IT-SL-01~04·11·12 · IT-LO-01·03·04·06 · LG-T01 · SD-T26 · IT-LO-08 실제 화면 보강(D44-4). 창 모드 ID(IT-SL-04·IT-LO-06)는 W1로 실제 창에서 돈다. 전제가 뒤 Phase이면 D-045.

**끝 조건**: `tools/ci/run_ci.sh` PASS · `tools/ci/run_ci.sh --phase 1 --windowed` → **`CI_VERDICT RESULT: PASS`**(Phase 1 요구 ID 전부 — 남는 missing이 있으면 이유를 적고 Queen에게) · 창 모드로 실행해 메인 메뉴까지 BokoLog ERROR 0 + **메인 메뉴 ko·en 스크린샷**과 설정·시험 씬 스크린샷을 `build/evidence/P1/`에 저장(REQ-PROC-111·MAN-P1-01) — 스크린샷은 Queen이 직접 본다.

## 3. P1-F 정본 동기화 (worktree, 문서만)

**목적**: 병합된 코드와 정본 문서를 맞춘다 — 단계 3 반박 검토자가 "문서 = 계약"으로 코드를 대조하므로, 구현이 정당하게 더하거나 해석한 것이 문서에 없으면 거짓 지적이 쏟아지고, 문서와 다른 진짜 결함은 묻힌다.

**지금 상태(Queen 실행, e544daf 뒤)**: `r1/run_all.py` → `R1 FAIL: 2 findings (MAJOR 2)` — `API-USE`(작업 메모가 부르는 메서드·생성자 인수가 ARCHITECTURE에 없음: `SettingsService._init`·`BokoLog.redact`·`GameState.overlay_name`·`ModuleRecord.is_registered`·`Route.kind_name`·`StageSession._init`)와 `ID-MSCODE-USAGE`(Core 카탈로그 코드 `LOC_*` 5개가 MODULE_SYSTEM §3.4 표에 없음). 이것이 동기화할 차이의 실례다 — `-v`로 전체 목록을 본다. 작업 메모의 비공식 `§`·미래 파일 참조는 R1이 이제 건너뛴다(Queen).

**입력**: `docs/phase-reports/PHASE1_NOTES.md`(P1-A — N-03·09·12·21·22는 이미 반영) · `PHASE1_NOTES_B.md`(N-B01~31) · `PHASE1_NOTES_C.md`(N-C01~16) · `PHASE1_NOTES_D.md`(N-D01~29) + 위 §1 결정.

**할 일**: N-항목마다 셋 중 하나로 분류해 `docs/phase-reports/PHASE1_DOCSYNC.md` 표에 적는다(항목 · 분류 · 고친 문서·절 · 한 줄 요지):
- **(가) 반영** — 구현이 계약에 **더하기**(보조 메서드·선택 인수·이름 규칙·실측으로 정한 세부)거나 문서 내부 모순·표기 오류 정정이고, 원문 요구·기존 계약 의미를 줄이지 않는 것 → 해당 정본(ARCHITECTURE·DATA_MODEL·TEST_PLAN·MODULE_SYSTEM·UI_UX_SPEC·wireframes·ADR 예시)에 반영, 각 문서 변경 이력에 한 줄(버전 올림). ADR은 결정 본문을 바꾸지 말고 예시·표기만(정정 사유 한 줄).
- **(나) Queen 판단** — 구현이 계약과 **다르게** 동작하거나(의미 변경·축소 의심), 계약 변경 요청(포트에 메서드 추가 등)이거나, 다른 작업자 코드와 충돌하는 것 → 고치지 말고 표에 근거(문서 절·코드 파일:줄)와 선택지를 적는다.
- **(다) 기록만** — 진행 기록·실측 메모 등 정본에 넣을 필요 없는 것.

또 D-045를 TEST_PLAN에 적는다(§4 또는 §5 "있어야 할 테스트" 절 근처 — "P1 변형 실행" 규칙과 원형 재실행 Phase 기록 방법). D44-1(불러오기 안내 표시 경로)·D44-5(테마 글꼴 대체 사슬·시스템 대체 끔)를 해당 정본 절에 적는다.

**소유**: `docs/**` 중 정본 문서(위 목록) + `docs/phase-reports/PHASE1_DOCSYNC.md`. **고치지 않음**: 코드·테스트·도구 전부, `docs/_shared/BRIEF.md`·`OPEN_DECISIONS.md`·`ORIGINAL_SPEC.md`, `docs/phase-reports/PHASE1_NOTES*.md`·`*_BRIEF.md`·`PHASE1_PLAN.md`.

**끝 조건**: `python3 docs/_shared/review/r1/run_all.py` → `R1 ALL PASS` · `python3 docs/_shared/review/r2/run_all.py` 실행(전후 차이를 표에) · `(cd docs/game-design/worlds/sim && python3 verify.py)` → `ALL OK`. 검사 스크립트에 숫자를 박아 넣어 통과시키지 않는다.
