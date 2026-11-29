# Phase 0 수정 라운드 1 — 발견 배정표 (Queen, 2026-11-28)

입력: `R1_CONTRACTS_REVIEW.md`(R1-001~010), `R2_REQUIREMENTS_REVIEW.md`(R2-001~023), `KNOWN_ISSUES.md`(#1~#3), `INTEGRATION_LOG_DM_AR.md` §5(역방향 정합 목록).
각 수정자는 **자기 담당 파일만** 고친다. 발견 상세(증거·수정 제안)는 원 보고서의 해당 절을 읽는다.

## Queen 결정 (수정자가 따를 것)
- **QD-1 (R2-003)**: `InstantPresenter`·`VirtualClock`은 **제품 코드**(application 계층, 모듈 검증 CLI·HeadlessRunner가 씀 — ARCHITECTURE v0.3 정본). 테스트도 쓸 수 있지만 테스트 대역(Mock)이 아니다. 테스트 전용 대역은 `tests/support/`에 다른 이름으로.
- **QD-2 (R2-001)**: 원문 §10 "CPU/GPU 사용량 모니터링"은 **축소하지 않는다**. 측정 지표에 CPU 시간(프로세스·물리·스크립트)과 GPU 시간(`RenderingServer` viewport 렌더 시간 측정 CPU/GPU), OS 수준 프로세스 CPU%를 넣고, 개발용 성능 오버레이(디버그 빌드)와 벤치 보고서에 둘 다 나오게 한다.
- **QD-3 (R2-007)**: 사용자가 답하지 않은 결정은 **원문 축소 쪽으로 기본값을 두지 않는다**. 어린이 플레이테스트를 못 하면 해당 게이트 항목은 "판정 불가"로 남고, 넘어가려면 사용자가 그 항목을 이름으로 지정해 승인한다(ADR-0023).
- **QD-4 (R2-010)**: 원문 §16-4 "모든 주요 기술 결정은 ADR로"를 완화하지 않는다. 새 ADR: **ADR-0024 씬·리소스 수명**, **ADR-0025 플랫폼(OS) 종속 코드 격리**, **ADR-0026 입력 체계**. R2 `r2/out/adr_map.txt`에서 ADR이 필요한데 없는 D-번호가 더 있으면 같은 수정자가 추가(ADR-0027~)
- **QD-5 (R2-011)**: 각 설계 문서 끝에 **"REQ 추적표" 부록**을 둔다 — PRD에서 그 문서가 담당인 Must REQ 전부: REQ ID · 다루는 절. 부분 반영(9건)은 내용을 보강. 근거 데이터: `docs/_shared/review/r2/out/req_coverage.json`.
- **QD-6 (R2-016)**: "아키텍처 검토" 정의 = **작성자가 아닌 독립 검토자**가 체크리스트(계층·의존 방향·SOLID·테스트 가능성·확장성(Core 무수정)·성능·보안·플랫폼 격리·리스크)로 ARCHITECTURE·DATA_MODEL·ADR을 판단 검토하고 `docs/_shared/review/ARCH_REVIEW.md`에 기록. 통과 = CRITICAL 0, MAJOR는 수정 또는 사용자 수용. 수정 라운드 뒤 Queen이 실행한다.
- **QD-7 (R2-004·005·012)**: W2 해금 조건은 s11에 묶지 않는다(문지기 급경사 완화 — 대안은 GAME_DESIGN이 정함). 개념 도입 스테이지 `max_blocks ≥ par + 2`. 한 스테이지에 새 블록은 원칙적으로 1개(불가피하면 2개, 사유 기록). W1 s01·s02는 목표 달성 즉시 성공(`on_goals_met`).
- **QD-8 (R2-018)**: 일시정지 메뉴에 "다시 실행(Restart)"을 둔다(원문 §5.3 "재시작"), UI_UX_SPEC이 정본.
- **QD-9 (R2-020)**: 블록 수 초과 등 경고 표시는 주황(D-035).
- **QD-10 (R2-017)**: "월드별 독립 실행"은 개발용 런처(디버그) + 모듈 단독 검증 CLI로 원문을 충족하되, 해석이므로 PRD §6.2 변경 표에 "확인 권장"으로 올린다.

## 수정자 배정
| 수정자 | 담당 파일 | 처리 항목 |
|---|---|---|
| F1 | `docs/coding-system/CODING_ENGINE.md`, `docs/coding-system/*`, ADR-0012·0013·0014 | KNOWN #2(D-031·D-035), 역방향 정합(§5 CE 항목), R1-001, R2-006(0012~0014 몫), QD-1 표기, QD-5 |
| F2 | `docs/game-design/GAME_DESIGN.md`, `docs/game-design/worlds/**`(sim 포함), ADR-0018·0019 | R1-002, R1-007(GD 키 — 예약 영역은 F6가 DATA_MODEL에 추가), R2-004·005·008(데이터)·012·013·014·015·023, QD-7, 역방향 정합(GD), D-031 감지 tick+1을 sim에 반영 후 재검증, QD-5 |
| F3 | `docs/game-design/UI_UX_SPEC.md`, `docs/game-design/wireframes/**`, ADR-0020 | KNOWN #3, R1-003·008, R2-008(UI 흐름·WF-01), R2-014·015(UI 문구), R2-018·019(UI 몫)·020, QD-8·9, 역방향 정합(UX), QD-5 |
| F4 | `docs/quality/TEST_PLAN.md`, `docs/quality/PERFORMANCE_PLAN.md`, ADR-0021·0022·0023 | QD-1(R2-003 TEST_PLAN §1.4), QD-2(R2-001 성능 측면), QD-3(R2-007 P4·P6 행), QD-6(REQ-PROC-102 정의), R1-009(성능 기준 식), R1-010(TEST_PLAN 몫), R2-022(게이트 몫), 역방향 정합(TP·PP: LC-T16·T17, tick+1 감지 케이스), CE §13 합계 재계산(F1이 케이스를 추가하므로 **마지막에**), QD-5 |
| F5 | `docs/module-system/MODULE_SYSTEM.md`, `docs/module-system/examples/**`, ADR-0015·0016·0017 | KNOWN #1 MS 몫(`ModuleProbePort`를 ARCHITECTURE §5.13 정본에 맞춤, timed_platform 범위 확정, 낡은 문장 삭제, presets.json, MT-146), R2-017(MS 몫)·021, QD-5 |
| F6 | `docs/architecture/ARCHITECTURE.md`, `docs/architecture/DATA_MODEL.md`, ADR-0003~0011, 새 ADR-0024~ | R2-009(Phase 1 매니저 7개 공개 API), QD-4(새 ADR), R1-004·005·006·007(DM §3.2 예약 영역 추가)·010(ADR-0011 몫), R2-003(AR 표기 확인)·019(ADR-0008 몫), QD-5 |
| F7 | `docs/PRD.md`, `docs/_shared/OPEN_DECISIONS.md` | R2-002(OD 감지 시점), QD-3(OD-23 기본값), QD-4(REQ-PROC-013 완화 문구 복원), QD-2(REQ-PERF-009), R1-009(CHG-13), R2-022(변경 표), QD-10, QD-6(REQ-PROC-102 수용 기준), 새 결정 반영 |
