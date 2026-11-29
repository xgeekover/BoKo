# Phase 1 — Core Foundation 착수 계획 (Queen, 2026-11-29)

- **계약 = ARCHITECTURE v0.5 §5.14**(매니저 7개 + EventManager·SettingsService·CoreDataPort 공개 API), 포트 §5.1~§5.10, GameManager 전이표, 전환 절차 §7.4, P1 타입 스텁 §13.0 — 병렬 구현 전 확정본(§13.1, REQ-PROC-019). 구현 중 계약을 바꿔야 하면 멈추고 정본·ADR 개정 줄 먼저(§13.1).
- 게이트(원문 §13 P1, TEST_PLAN §6.2): REQ-PROC-111 실행 · 112 씬 전환(LK-T01·T03·ES-T12) · 113 저장/불러오기(SD-T01~T23·T25~T29, IT-SL-01~06·11·12, PS-T15) · 114 다국어(IT-LO-01~08, L10N-T01~T04) · 115 자동 테스트(`CI_VERDICT RESULT: PASS` + SELF-01~14).

## 작업 분해 (같은 파일을 두 작업자가 고치지 않는다)

| 단계 | 작업자 | 범위 | 작업 공간 |
|---|---|---|---|
| 0 | P1-A 뼈대 | `project.godot`(ARCHITECTURE §12.1 고정값·ADR-0026 InputMap·엔진 파일 로그 끔), 디렉터리 트리(§10.1), `.gitattributes`, GdUnit4 6.2.3 포함(ADR-0002), `assets/THIRD_PARTY.md`, `core/domain/common/*`(Result·BokoError·SemVer·Ids·CoreInfo …), application 포트 전부(§5.1~§5.10 — 시그니처), P1 타입 스텁(§13.0), CI 도구(`tools/ci/`: pre_import_check.py · check_scripts.gd · layer_check.gd · judge_ci.py(V1~V11) · required-tests(R1~R5) · run_ci.sh(C0~C10) · selftest SELF-01~14), 견본 테스트 1개로 CI 녹색 | 메인 체크아웃(혼자) |
| 1 | P1-B 저장·플랫폼 | domain/save, application/save(SaveManager·SettingsService), infrastructure/save(FileSaveStorage 원자적 쓰기·지문·충돌 사본), infrastructure/platform(GodotPlatformAdapter·InstanceLock·SystemClock) + SD-T·IT-SL·PS-T15 | worktree |
| 1 | P1-C 다국어·데이터·로깅 | domain/localization, application/localization·event(LocalizationManager·EventManager), infrastructure/localization·data·logging(JsonCatalogLoader·GodotTranslationAdapter·CoreDataLoader·BokoLog 싱크·EngineErrorCapture), `localization/ko|en` Core 카탈로그, **`tools/development/i18n_check.gd`**(C4, D-041 도입 P1), **글꼴 Jua·Pretendard 동봉**(OD-03) + IT-LO·L10N-T | worktree |
| 1 | P1-D 흐름 | domain/module(Manifest·WorldDefinition·Registry 골격), application game·world·stage·module(GameManager 전이표·WorldManager·StageManager 골격·ModuleService/Validator manifest·world 수준), infrastructure/module·resource(ResModuleSource·ResourceManager) + 단위 테스트 | worktree |
| 2 | P1-E 셸·조립 | presentation/app(App·Main·SceneManager·CompositionRoot·AppServices), UIManager 최소, Main Menu, Settings 최소(언어 전환), 시험 씬 + LK-T01·T03·ES-T12·통합 테스트, **창 모드 작업 W1(`run_ci.sh --windowed` — IT-SL-04·IT-LO-06, D-043)**, 창 모드 실행 스크린샷 | 메인(1단계 병합 뒤) |
| 3 | 반박 리뷰 | 계약 준수·정확성·계층 규칙·테스트 공백(계획 ID ↔ `@test-id`) | 읽기 전용 |
| 4 | Queen | 수정 반영 → Phase 1 게이트 실행(`run_ci.sh`) → PHASE1_REPORT → 사용자 승인 대기 | — |

## 단계 0 결과 (Queen 확인, 2026-11-29)

- P1-A 완료. Queen이 직접 `tools/ci/run_ci.sh` 실행 → `CI_VERDICT RESULT: PASS failed_checks=0`(108 testcase, V1~V11·PI·L1·T1·R1~R5 pass, M1~M7·S1 = not_applicable — D-041). `judge_ci.py --selftest` → `CI_SELFTEST RESULT: PASS cases=16`.
- **반증 확인**: 저장소 사본에 실패 단언 1개 + domain 계층 위반 파일 1개를 심어 실행 → `CI_VERDICT RESULT: FAIL failed_checks=4`(V2·V5·L1·R3). 판정기가 녹색만 내는 것이 아님을 확인.
- 공개 저장소 점검: CI 실행 기록 `run.json`이 컴퓨터 이름(hostname)을 담고 있어 제거(`ci_pipeline.py` host.node 삭제, 기록 견본 16개 정리, 재생 자기 검증 PASS 유지).
- 작업 메모 `PHASE1_NOTES.md` N-01~N-24 검토 → 결정 D-041(아직 없는 도구 = 도입 Phase 전 not_applicable) · D-042(CoreDataLoader `ResourceLoader.list_directory` R-11 예외 한 기호) · D-043(정본 표기 정정 4건, W1 = P1-E, `.ps1` = P8). 정본 ARCHITECTURE v0.8 · TEST_PLAN v0.6 · DATA_MODEL v0.7.1, R1 ALL PASS · sim ALL OK.
- `--phase 1`은 단계 1·2 산출물이 들어올 때까지 FAIL(정상 — 요구 ID 미구현).

