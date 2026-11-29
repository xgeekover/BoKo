# Phase 1 수정 라운드 지시 (Queen → FX-1 · FX-2 · FX-3, 2026-11-29)

> 입력: 반박 검토 `docs/phase-reports/review/P1_REVIEW_A.md`(A-01~A-13)·`P1_REVIEW_B.md`(B-01~B-13), 수정 목록 `docs/phase-reports/PHASE1_FIX_LIST.md`(F-01~F-19). Queen이 A-01~A-04를 직접 재현해 확인했다. 공통 규칙은 `PHASE1_WAVE1_BRIEF.md` §2~§5(작업 공간·테스트 규칙·기록·커밋·보고)를 그대로 따른다.

## 1. 공통 규칙 (이번 라운드)

- **실패 먼저**: 지적마다 그 지적을 재현하는 회귀 테스트를 먼저 만들고(고치기 전 실패 확인 — 실행 출력 한 줄을 메모에), 고친 뒤 통과를 확인한다. 검토자의 재현 테스트(`build/scratch/review_a/proj/tests/review_a*/`, `P1_REVIEW_B.md`의 재현 절차)를 참고해도 되지만 그대로 복사하지 말고 프로젝트 테스트 규칙에 맞게 쓴다. 계획 ID가 없는 회귀 테스트에는 ID 꼴 문자열을 쓰지 않는다(R2).
- **정본 문서는 고치지 않는다.** 계약·정본 문구가 바뀌어야 하면 메모의 "정본 변경 요청" 절에 **바꿀 문서·절·바꿀 문장(전·후)**을 정확히 적는다 — 수정 라운드 뒤 문서 작업자 한 명이 한꺼번에 반영한다(같은 파일 동시 편집 금지).
- 아래 §2의 **사전 승인된 계약 변경**만 코드로 바로 진행한다. 그 밖에 계약을 바꿔야 하면 그 항목만 멈추고 메모에 적은 뒤 나머지를 계속한다.
- 자기 suite에서 **예상 밖 ERROR 로그가 나오면 실패**하도록(DT-12 `after_test` + MemoryLogSink 단언 — SELF-13 견본) 고친다(B-09는 소유자별로 나눠 맡음).
- 끝 조건: `tools/ci/run_ci.sh` PASS, `tools/ci/run_ci.sh --phase 1` → `CI_VERDICT RESULT: PASS`(창 모드 W1이 필요한 수정을 한 FX-3은 `--phase 1 --windowed`). 메모 `docs/phase-reports/PHASE1_NOTES_<FX1|FX2|FX3>.md`에 지적별 표(지적 · 회귀 테스트 파일:함수 · 고치기 전 실패 출력 · 고친 뒤 통과 · 고친 파일).
- 시작: `git log --oneline -1`이 이 문서를 담은 커밋이 아니면 `git merge --ff-only <그 커밋>`(Queen 프롬프트에 적힘).

## 2. 사전 승인된 계약 변경 (Queen D-048)

| # | 변경 | 이유 |
|---|---|---|
| C-1 (A-02) | SM-7 ④: 쓰기가 실패한 뒤 지문을 다시 기억하는 것은 **디스크 내용의 지문이 "방금 쓰려던 바이트"의 지문과 같을 때만**. 다르면 이전에 기억한 지문을 그대로 둔다(→ 다음 쓰기가 충돌을 잡는다) | 다른 인스턴스의 지문을 받아들여 그 진행을 덮어쓰는 구멍 |
| C-2 (A-04·A-06) | **"열 수 없음(I/O 오류)" ≠ "깨짐" ≠ "충돌"**. PRIMARY가 있는데 열리지 않으면: 읽을 수 있는 최선본(BACKUP 등)으로 플레이하되 **이번 실행은 저장하지 않는 모드** — 쓰기·충돌 사본·보관본 정리 0, 보호자 안내 새 키 1회(`core.ui.notice.save_unavailable` 계열 — 문구는 해요체, ko·en). 설정 파일이 열리지 않으면 기본값을 메모리에서만 쓰고 이번 실행엔 설정 파일을 쓰지 않는다(WARN 1회) | 진행이 조용히 사라지거나 덮어써짐 |
| C-3 (A-01·A-03) | 잠금 하트비트: 한 번의 일시적 쓰기 실패로 `owner.json`이 사라진 상태를 남기지 않는다(복구 또는 tmp를 소유 기록으로 인정 — LK-2·LK-3·LK-7 의미 유지). 잠금 해제·회수는 잠금 디렉터리 안의 **모든 파일**을 지운다(디렉터리 밖은 절대 건드리지 않음) | 살아 있는 잠금 탈취·잠금 영구 꺼짐 |
| C-4 (B-07) | 계층 검사 R-18: `main.gd` 밖에서 이름이 `paused`인 속성에 대입하는 모든 식(변수에 담은 트리 포함)을 위반으로. R-19: 금지 메서드 이름을 문자열로 부르는 `call`·`callv`·`Callable(…, "…")`·`&"…"`와 저장해 둔 참조로 부르는 경우를 받는 쪽 식과 무관하게 **메서드 이름 기준**으로 잡는다 | 정적 검사 우회 |
| C-5 (B-08) | `--phase N` 게이트 실행은 **커밋된 깨끗한 트리**에서만 PASS — `run.json`의 dirty가 참이면 새 판정 G1 = fail(일반 실행은 경고만) | 게이트 증거가 커밋과 일치해야 한다 |
| C-6 (F-04) | `ModuleSourcePort.get_root()`(ARCHITECTURE v0.9.1에 이미 선언) 구현 | 보고서가 추정값을 쓰지 않게 |

## 3. 작업 나누기 (같은 파일을 두 작업자가 고치지 않는다)

| 작업자 | 맡는 지적 | 소유 파일 |
|---|---|---|
| **FX-1 저장·설정·잠금** | A-01 · A-02 · A-03 · A-04 · A-06 · F-01 · F-02 · B-09(자기 suite) | `core/{domain,application,infrastructure}/save/**`(단 `core/domain/save/progress_view.gd` 제외 — FX-2), `core/infrastructure/platform/**`, `tests/unit/**/{save,platform}/**`, `tests/integration/save/**`(단 `instance_harness.sh` 제외 — FX-3), `tests/support/{fake_clock,in_memory_save_storage,fake_platform}.gd`, 새 카탈로그 파일 `localization/{ko,en}/save.json`(C-2의 새 키 — 기존 카탈로그 파일은 FX-3) |
| **FX-2 모듈·월드·스테이지·흐름·리소스** | A-05 · A-07 · A-08 · A-09 · A-10 · A-11 · A-12 · A-13 · F-03 · F-04 · F-06 · B-09(자기 suite — LK-T08·T09 포함) | `core/domain/{module,stage}/**`, `core/domain/save/progress_view.gd`, `core/application/{game,world,stage,module}/**`, `core/infrastructure/{module,resource}/**`, `tests/unit/**/{module,game,world,stage,resource}/**`, `tests/integration/module/**`, `tests/fixtures/modules/**`, `tests/support/{in_memory_module_source,fake_asset_loader}.gd`, `core/application/ports/module_source_port.gd`(C-6 한 메서드만) |
| **FX-3 셸·다국어·로깅·CI·도구** | B-01 · B-02 · B-03 · B-04 · B-05 · B-06 · B-07(C-4 + ES-T12 강화) · B-08(C-5) · B-09(자기 suite) · B-10 · B-11 · B-12 · F-05 · F-07 · F-08 · F-09 · F-10 | `presentation/**`, `core/application/common/{app_services,boko_log}.gd`, `core/{domain,application,infrastructure}/localization/**`, `core/application/event/**`, `core/infrastructure/{logging,data}/**`, 기존 `localization/{ko,en}/*.json`(save.json 제외), `assets/fonts/**`(F-09 `.import`), `tools/**`, `tests/unit/{localization,tools,…}/**`·`tests/integration/{scene,app,localization,logging}/**`·`tests/ui/**`·`tests/integration/save/instance_harness.sh`, `tests/fixtures/{i18n_check,layer_check,ci_selftest}/**`, `tests/support/{test_services,memory_log_sink,fake_translation,in_memory_core_data}.gd` |

- F-07(JsonCatalogLoader → `StrictJsonScanner`): FX-3이 JsonCatalogLoader를 그 스캐너를 **부르는 쪽**으로 바꾼다. 스캐너 내부(A-09·A-10·A-13)는 FX-2가 고친다 — 공개 함수 이름·반환 형태는 바꾸지 않는다(FX-2), FX-3은 지금 공개 API만 쓴다.
- B-11 증거 폴더: TEST_PLAN §5·§6이 정한 `evidence/P<N>/<run_id>/`를 저장소 안 커밋 가능한 위치(`docs/phase-reports/evidence/`)에 요약 산출물(verdict.json·summary.md·required_tests.json·run.json)만 복사하는 스크립트로. "지난 게이트 뒤 사라진 계획 ID" 경고는 직전 증거와 대조.
- B-13(gdlint)은 Queen 결정 D-047(Phase 1 미적용, P3 착수 때 재결정 — 아래 BRIEF)으로 끝났다 — 작업 없음.

## 4. 보고

공통 지시 §5 형식 + 지적별 표(위 §1) + "정본 변경 요청" 목록 + 마지막 커밋·브랜치.
