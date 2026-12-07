# Phase 3 단계 3 지시 (Queen → P3-F·V·G, 2026-12-07)

> 입력: `PHASE3_PLAN.md`(작업 분해 표 **단계 3**의 자기 행 · 부록 A 자기 ID · 부록 C) · BRIEF D-055~D-058 · 단계 2 메모 `PHASE3_NOTES_{S,A,B,C,D,E}.md`(무엇이 실제인지, 정본과 다르게 한 곳) ·
> 공통 규칙 = `PHASE3_STEP2_BRIEF.md` §1~§4 그대로(아래가 다르게 정한 곳만 덮어쓴다).

## 1. 시작

- worktree가 이 지시를 담은 커밋 또는 그 뒤인지 `git log --oneline -1`로 확인. 아니면 `git merge --ff-only main`.
- 단계 2(A·B·C·D·E)가 모두 메인에 있다: 블록 규칙·편집 모델·검증기 · 보드 시뮬레이션·메커닉 18종·StageEvaluator · 퍼즐 3D 표현·BoardFrame·디스패처 · UI 정적 검사·착수 묶음 · VM·ExecutionController(즉시 실행 포함)·디버거·HeadlessRunner.

## 2. 검증 기준 (단계 2에서 바로잡음)

- headless `tools/ci/run_ci.sh --phase 3`의 기대: 실패 검사는 **R1(다른 작업자 ID)과 R3(창 모드 ID의 "실행 안 됨"만)**. R3의 `failed`는 0, `not_executed`는 창 모드 ID만. 그 밖 검사는 모두 pass. 자기 headless ID는 `missing_in_source`·`not_executed`·`failed` 어디에도 없어야 한다.
- **창 모드 ID**(F: SCN-03 · V: UX-A03)는 `tools/ci/run_ci.sh --phase 3 --windowed`에서 판정한다. 먼저 `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`로 화면 잠김을 확인한다. 잠겨 있으면 창이 안 그려질 수 있다(P2에서 실측 — 그런데 P3-C는 잠김 표시가 Yes인데도 그려졌다) → 창 실행 결과가 "창이 그리지 못함"이면 꾸미지 말고 "창 실행 대기"로 보고하고 Queen이 잠금이 풀린 때 다시 돌린다.

## 3. 소유 덧붙임 (PHASE3_PLAN 단계 3 행에 더해)

- **P3-F**: `localization/{ko,en}/blocks.json`(이 단계는 F 소유) — 변수 그림 이름 키 `core.var.preset_a~h`(Q-A1, 함수 `core.func.preset_*`와 같은 꼴). 편집기 보조 대상(48 px 허용)은 그룹 `ui_aux_target`에 넣는다(P3-D N-D 규칙 — 아니면 64 px로 판정). 복제는 `EditOp.duplicate_node`(D-058 CR-A1). 놓을 수 없는 자리 안내 문장은 이미 `coding.json`의 `core.editor.drop.*`(P3-E)에 있다 — 새로 만들지 않는다.
- **P3-V**: 제어 바 단추는 테마 형 `ControlBarButton`·`RunButton`(UX-A02 16 px 간격 판정 대상 — P3-D N-D). 구름 감지 설명 키는 CE 키 `core.debug.sense.blocked.clear.cloud`(CR-E5). UX-A03은 `tests/ui/`(창), A07·A08·A10은 `tests/integration/ui/`(headless — D-056 C-2). UX-A 시험이 쓰는 화면 순회(`tests/integration/ui/screen_tour.gd`, P3-D)는 **고치지 않는다** — 퍼즐 상태 순회는 P3-H(단계 4).
- **P3-G**: `core/**` 전체가 이 단계에 G 소유다(단계 2 엔진 결함 수정 포함). 할 일 덧붙임: ① CR-B3 — `core/data/assets/asset_keys.json`에 mechanics.json `visual_key`의 `core.visual.*` 18개를 P3-C EntityView와 맞춰 넣고, 두 표가 일치하는지 보는 ID 없는 시험 ② CR-E3 — StageSession이 bind 때 `ExecutionDebugger.set_cloud_params`(스테이지 entities의 구름 파라미터)와 `logger`를 넣는다 ③ `StageEvaluator.goals_not_met_failure`(P3-B 실제)가 비워 둔 `node_id`·`command_seq`를 컨트롤러가 채우고, P3-E의 임시 대체 경로를 걷어 낸다 ④ D-056 C-4 T7 시험 씬 출발 + 디버그 시험 씬 "견본 퍼즐 열기"(디버그·시험 프로필 한정) ⑤ 일시정지 메뉴 「다시 실행」「처음 자리로」(WF-10).
- 세 작업자 모두: 새 자체 제작 아이콘은 `assets/ui/icons/editor/`(F)·`assets/ui/icons/ui/`(V)에만 둔다 — 대장 접두어는 Queen이 미리 넣었다(PS-T08).

## 4. 보고

- `PHASE3_STEP2_BRIEF.md` §4와 같다. 메모 `docs/phase-reports/PHASE3_NOTES_<F|V|G>.md`. 창 모드 ID의 판정(창 실행 run_id 또는 "창 실행 대기")을 따로 적는다.
- 변형(ⓥ·◐) ID는 파일 머리 주석 `P3 변형 — 원형은 P<n>`과 메모의 "변형 실행" 행(ID · 원형 입력 · 변형 입력 · 원형 재실행 Phase).
