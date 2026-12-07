# Phase 3 단계 5 반박 검토 기록 (Queen 정리)

> 검토자는 읽기 전용(파일·커밋 없음). Queen이 결과를 받아 **중요(important) 항목은 코드를 직접 읽어 확인**하고 여기에 옮긴다. 고침은 단계 6(`PHASE3_STEP6_BRIEF.md`).
> 심각도: important = 이 Phase가 만들거나 키운 결함 · nit = 작은 결함. 판정: CONFIRMED = 코드 경로를 끝까지 읽어 확정 · PLAUSIBLE = 실행해야 확정(재현 시험 제안 붙음).

## 1. R-α — 정확성·계약 (main `65518e5`, 2026-12-07)

총평: 엔진 핵심(EC 전이 표 11행 × 호출 10개·세대·LIM-T·무한 반복 열쇠·VM 규칙·구름 박자·결정성)은 반박을 버텼다. 조립·컨트롤러 경계에서 important 3건.

| # | 위치 | 심각도·판정 | 결함 | 고침 방향 |
|---|---|---|---|---|
| A1 | `core/application/coding/execution_controller.gd` 표현 완료 처리(542-548) | important · CONFIRMED(Queen 확인) | 한 단계(STEPPING) 표현 중 창 포커스를 잃어 일시정지 이유 `focus`가 있으면 표현이 끝날 때 `user` 이유를 넣지 않는다 → 포커스가 돌아와 `focus`가 풀리면 STEPPING으로 돌아가 **한 단계를 더 실행**(누르지 않았는데 두 걸음). ES-T02·EC-T15는 RUNNING만 봤다 | 한 단계 모드면 다른 이유가 있어도 언제나 `user`를 넣는다. 재현 시험: step → WAITING → pause(focus) → 표현 완료 → resume(focus) → tick 5 → PAUSED·명령 기록 1개 |
| A2 | 같은 파일 `prepare`(95-116) + `presentation/editor/coding_editor_screen.gd` IDLE 처리·`refresh_run_view` | important · CONFIRMED(Queen 확인) | `prepare`가 보드는 처음 자리로 되돌리지만 디버거 기록은 지우지 않는다 → 화면이 IDLE에서 표시를 지운 뒤 다음 프레임에 디버거의 지난 발자국·실행 번호를 **다시 그린다**. 길: FAILED 뒤 오류 있는 프로그램으로 실행 · 일시정지 메뉴 「다시 실행」(오류) · 둘러보기 뒤 실행(오류). 「살펴볼 것 n」 단추도 남음 | `prepare`가 디버거도 지운다(IDLE 불변식). 조립 시험에 이 길 추가 |
| A3 | `coding_editor_screen.gd` 목표 칩 갱신·구름 확인(세션 월드 직접 질의) | important · CONFIRMED(Queen 확인) | 편집기 화면(`presentation/editor/`)이 세션에서 보드 월드 포트를 받아 스냅숏·목표 평가를 직접 부른다 — AR §2.4 R-14·CE §3.1의 뜻(편집기는 ExecutionController만)을 이름 없이 우회(계층 검사는 클래스 이름·경로만 봄). 부작용: 목표 칩이 시뮬레이션(표현보다 한 명령 앞) 기준이라 보코가 닿기 전에 1/1, 해 보기 뒤에도 1/1(D-063 R-β 항목 ①의 원인) | 목표 진행을 세션·디버거 질의로 노출(표현 기준) · R-14 금지 목록에 월드 포트 받기 추가 + 검사기 견본 |
| A4 | `coding_editor_screen.gd` 해 보기 시작 | nit · CONFIRMED | 해 보기는 실행 시작 신호를 내지 않아(N-E10 — 엔진은 옳음) 화면 초기화가 안 된다 → 상태 칩 "실행 중 · 2번째", 「길을 찾았어!」 배너가 남음 | 해 보기 시작에도 같은 초기화 |
| A5 | `presentation/hud/board_overlay.gd` 연속 실패 횟수 | nit · CONFIRMED | 해 보기 실패가 연속 실패 횟수에 들어가 2회·3회 안내가 앞당겨짐(IX-4·IX-R2) | 둘러보기 보고서면 세지 않음 |
| A6 | `presentation/editor/block_editor.gd` 기록하기 | nit · CONFIRMED | 기록 중 팔레트 ▶가 블록을 넣은 뒤 별도 임시 블록을 실행 → 넣은 블록이 강조되지 않음(CE §11.4·IX-1) | 넣은 노드로 즉시 실행 |
| A7 | `execution_controller.gd` 시간 한도 | nit · PLAUSIBLE | 표현 대기 중 시간 한도를 넘으면 걷기 트윈이 남은 채 결과 연출이 시작 → 겹침·늦은 완료 경고 | 결론 전에 취소 + 스냅숏 맞춤. 재현: 시간 한도를 1초로 줄인 한도 객체, 완료 안 보내는 표현기, 시계 +250/tick |
| A8 | `execution_controller.gd` resume·run·step | nit · CONFIRMED | 없는 이유로 resume, 다른 이유가 남은 PAUSED에서 run·step → 로그 없이 넘어감(REQ-EXEC-004 "무시 + 로그") | `ignored_call` 로그 |
| A9 | `core/domain/coding/step_result.gd` · `core/application/coding/failure_explanation.gd` · `core/application/coding/run_options.gd` · `tests/integration/ui/test_screen_hit_areas.gd` 머리말 | nit · CONFIRMED | 구현이 끝났는데 머리말이 "스텁" — 보고서 스텁 표를 grep으로 만들면 거짓으로 잡힘 | 머리말 정정 |
| A10 | `tests/integration/coding/test_execution_safety.gd` · `test_screen_hit_areas.gd` 머리 주석 · ES-T10 변형 표 | nit · CONFIRMED | VR-2: 대역 목록 빠짐(SceneManager 자리 대역·흉내 트리 일시정지·custom_step 프레임 / RecordingRig·BoardFixtures). ES-T10 섬으로 변형 행 = 메인 메뉴 행과 입력 같음 | 머리 주석 보강 · 변형 표에 "추가 범위 없음" |
| A11 | `core/application/stage/stage_session.gd` 구름 파라미터 | nit · CONFIRMED | 시뮬레이션의 파라미터 대응을 쓰지 않고 키 이름을 고정해 다시 조립(TP-8 규칙 중복) — 이름이 바뀌면 "다음 박자" 예고가 어긋남 | 같은 대응 사용 |
| A12 | `core/domain/coding/program_interpreter.gd` 수 리터럴 | nit · PLAUSIBLE | 검증 안 거친 초안이면 리터럴 범위 확인이 없어 int64 넘침 값이 범위 검사를 통과할 수 있음(제품 경로는 늘 검증 — 지금 도달 불가) | VM에서도 범위 확인. 재현: 검증 없이 시작, 2^62 × 4 → `value_out_of_range` |

정본끼리 어긋남(단계 6 정본 맞춤): ① CE §6.1 그림 "PAUSED → RUNNING" vs §6.2 표 "멈추기 전 모드"(D-058 Q-E1 그림 미반영) ② CE §6.2 WAITING 행 — 한 단계 + 일시정지 이유 집합 미정(A1) ③ AR §2.4 R-14 문구(이름·경로)가 CE §3.1·REQ-BLOCK-040 뜻보다 약함(A3) ④ CE §7.2 "가장 안쪽 반복" = 블록 구조로 읽히나 구현 = 실행 스택(함수 호출 너머) ⑤ CE EC-GEN1 vs §6.2(D-058 Q-E2 미반영) ⑥ TEST_PLAN SC-T18 기대 "EC-T18·T19 보고서" vs 구현 = 파일 안 대역 보고서 ⑦ CE §6.2 내부 사건 표 VM 명령 행에 `node_entered` 없음(CR-E1).

버틴 영역(결함 없음): EC 전이 표 · 세대 3중 거름 · LIM-T(시간원 하나·일시정지 누적 0·250 ms 자르기) · 무한 반복 열쇠 거짓 양성/음성 · VM 규칙 · 구름 박자 · 결정성 · 즉시 실행 실패 길(IX-R1·R3·R6) · 일시정지 중계 한 곳 · 목적지 규칙 · 단계 0 계약(AR §5.11·§7.2·EditOp 14종·StarRater 스텁 미사용) · VR-4 원형 재실행 3건 · 검증 한 길.

## 2. P3-M 측정에서 드러난 결함 (D-064로 결함 승격)

| # | 위치 | 심각도 | 결함 | 고침 |
|---|---|---|---|---|
| M1 | 무한 반복 열쇠(보드 스냅숏 정규 JSON — 반복 머리마다) · VM 단계 할당 · 디버거 단계 기록 | important(측정 확정) | 최악 보드(16×16·엔티티 128)에서 명령 없는 끝나지 않는 반복이 단계 예산 200을 다 쓰는 프레임 = **109.6 ms**(107.7–111.2, M4 headless, `PHASE3_NOTES_M.md` §4) — 단계당 548 µs(반복 머리 1,562 µs). 작은 보드는 단계당 약 20 µs. 단계 예산만으로는 프레임 시간을 묶지 못한다 | VM-P1(열쇠 = 실행 중 바뀌는 상태만 + 보드 상태 세대 캐시) + VM-P2(tick 시간 상한 2.0 ms — PERFORMANCE_PLAN §5.7 AP-PP-3) 필수, VM-P3·P4 권장. 같은 벤치 명령으로 전·후 측정 |
