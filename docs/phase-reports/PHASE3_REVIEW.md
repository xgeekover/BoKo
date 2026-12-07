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

## 3. R-β — UI·3D·시험 판별력·성능·접근성·독자 IP (worktree `aff7abe`, 2026-12-08)

총평: 엔진 핵심 변이(VM 논리·변수·반복 조건)는 계획 시험이 잡지만 **화면 쪽 시험은 판별력이 약하다 — 변이 23개 중 18개 살아남음**. 화면 잠김으로 창 시험은 돌리지 않았다(headless 확인만). Queen이 important 1·2·4·5·6을 코드로 다시 확인(초점 사슬 = 팔레트↔프로그램 둘만 · 변수 띠 = 한 단계에서만 · 「모두 지우기」 코드 0 · 실패 패널 높이 = min(필요, 남은 높이)뿐 · `presentation/puzzle`의 움직임 줄이기 사용 0).

변이 표(살아남음 18): PV-T23 하한(R03) · EC-T13 WAITING 중 한 단계(R04) · 되돌리기 깊이(R05) · 다시하기 뒤 되돌리기(R17) · 결과 연출 완료 신호 없음(R06) · SIM-T20 이미 그 상태(R07) · 실행 강조 이동(R08) · 레일 실행 번호(R09) · 힌트 열린 채 실패 겹침(R10) · F6↔F7(R11) · F1 연결(R12) · 움직임 줄이기 배너(R13) · BoardFrame 움직임 줄이기(R14) · 편집기 날아가기(R20) · 해 보기 검증 말풍선(R15b) · 넘친 본문 키보드 초점(R18) · 2회 실패 힌트 빛남(R21) · Ctrl+Shift+Z(R23). 잡힘 5: R01·R02·R16·R19·R22. 도구·결과: Queen 스크래치(단계 6 뒤 같은 변이 다시 돌림).

| # | 위치 | 심각도·판정 | 결함 | 고침 방향 |
|---|---|---|---|---|
| B1 | `presentation/editor/block_editor.gd` 초점 사슬 | important · CONFIRMED | **키보드 덫**: Tab·Shift+Tab이 편집기에 들어가면 팔레트↔프로그램만 오감 — 제어 바·실패 패널에 키보드로 못 감(§5.11 Tab 순서, §8, OD-17) | 화면 루트에서 사슬 명시(상단 바 → 팔레트 → 프로그램 → 제어 바) + Tab 순회 시나리오 시험 |
| B2 | `presentation/editor/coding_editor_screen.gd` 한 단계 정보 반영 | important · CONFIRMED | Run 중·끝난 뒤 변수 값이 안 보임(REQ-BLOCK-020 Must P3 "실행 중 현재 값", UI §5.6) — 한 단계에서만 갱신 | 변수 띠를 모드와 상관없이 갱신·끝난 뒤 유지(D-065 Q9) |
| B3 | `block_editor.gd` 꼬리표 배치 | important · CONFIRMED | 한 단계 꼬리표가 오른쪽 자리가 없으면 블록 위에 놓여 「시작」·"내 코드"·다음 블록 머리를 덮음(h_04, 14단계 겹침 25건) | 오른쪽 줄바꿈 또는 블록 아래 틈 + "다른 블록 머리와 겹침 0" 단언 |
| B4 | 코드 전체 | important · CONFIRMED | **「모두 지우기」 + 확인 없음** — REQ-UI-811(Should, P3, OD-17 Should 전부 채택) "프로그램 전체 지우기 전 확인", UI §5.7. P3-F가 범위 밖으로 적었으나 정본상 P3 | 머리줄 ⋯ → 확인 모달 → 되돌리기 1칸 + 시험 |
| B5 | `presentation/hud/board_overlay.gd` 실패 패널 크기 | important · CONFIRMED | 높이 상한(WF-08 Regular ≤ 200 · Compact ≤ 176, U-UX-19) 미적용 — 230 px, 1280×720에서 보드 약 43 % 가림, h_05에서 보코 안 보임 | 높이 = min(필요, 상한, 가능) + 본문 스크롤(D-059 ②) |
| B6 | `presentation/puzzle/entity_view.gd` · `board_presenter.gd` | important · CONFIRMED | 3D 퍼즐에 움직임 줄이기 없음(구름 부풂·흩어짐 0.25 s, 1.15배 튐, 소개 반짝임 1.35배 튐) — UI §6.15·§7.7·UX-R20·OD-17 | 설정을 읽어 길이 0 또는 페이드, 넘침 없앰 |
| B7 | overlay·3D | important · CONFIRMED | UI §6.15 **박자 구슬·4상태 예고(곧 사라짐·곧 나타남)** 없음 — 아이가 실행 전에 구름 박자를 볼 수 없어 `wait` 계획 불가. 어느 메모에도 "안 한 것"으로 없음 | `TimedPlatformRule.is_solid(params, tick)`·`tick + 1`로 구슬·예고 상태 |
| B8 | 편집기·오버레이 | important · CONFIRMED | UI §6.2~§6.4 실행 시각화 일부 없음: 명령 없는 단계 강조 최소 표시 250 ms(표시 전용 — CE "VM을 기다리게 하지 않는다") · 단위 진행 "2/3" · 반복 꼬리 "2/3"·"2번째"·"∞ 5번째" · 고른 분기 ✔/✘ · 흐림 · "⤵ 함수 실행 중" · "다음" 점선 | D-065: 앞의 넷 단계 6, 나머지 P6(보고서 미구현 표) |
| B9 | `tests/integration/ui/test_puzzle_layout.gd` | important(시험) · CONFIRMED | 단축키는 진짜 키 이벤트로 F5만 시험 — F6·F7·F8·F1 뒤바꿈·끊김이 살아남음(R11·R12). 실제 동작은 다섯 키 모두 됨 | 다섯 키 모두 진짜 키 이벤트로 |
| B10 | `block_editor.gd` 강조 · `block_view.gd` 레일 번호 | important(시험) · CONFIRMED | REQ-EXEC-014 수용 기준 "강조된 node_id == 인터프리터 현재 node_id(통합 테스트)"의 화면 몫 시험 없음(R08·R09) | 실행 중 강조 == VM 현재 문장 단언 + 번호 그리기 확인 |
| B11 | 편집기 시험 도구·PB-T10 | important(시험) · CONFIRMED | 움직임 줄이기 시험 없음(편집기 시험 도구가 늘 끔, PB-T10에 SV-2 ② 분기 없음 — R13·R14·R20) | 켠 경우 시험 추가 |
| B12 | `core/application/coding/command_dispatcher.gd` · `execution_controller.gd` ENDING | important(시험) · PLAUSIBLE(멈춤) | 결과 연출 완료 신호가 안 오면 ENDING에 머묾 — 감시 타이머 없음(CE CD-3·EC-W1은 명령 완료만) | ENDING 감시(경고 로그 + 완료 처리) + 정본 + 시험. 재현: 죽은 표현기로 결과 연출 → 완료 신호 0 |
| B13~B17 | 시험 | nit · CONFIRMED | EC-T13 WAITING 중 한 단계(R04) · SIM-T20 "이미 그 상태면 이벤트 없음"(R07) · PV-T23 하한(R03) · ED-U1 깊이 100·다시하기 뒤 되돌리기(R05·R17) · UX-A08 "힌트 열린 채 실패"(R10) · 해 보기 검증 말풍선(R15b) · 2회 실패 힌트 빛남(R21) · Ctrl+Shift+Z(R23) · 넘친 본문 키보드 초점(R18) | 각 경우 시험 추가(계획 ID 합계 그대로 — ID 없는 보조 시험 또는 기존 ID 함수 안) |
| B18 | `presentation/hud/top_bar.gd` 브리핑 줄 | nit(정본 충돌) · CONFIRMED | Compact에서 브리핑이 "…"로 잘리는데 P3에는 전문을 볼 곳이 없음(§9.1 말줄임 규칙 vs §4.4·WF-06) | D-065: 한 번 누르면 전문 팝오버 — 그때만 말줄임 허용(정본 §9.1·§4.4) |
| B19 | `presentation/editor/block_counter.gd` | nit · CONFIRMED | 한도 없을 때 맨 숫자만(아이콘·글자 없음 — §5.8, REQ-UI-810) | 🧩 아이콘 + 글자 |
| B20 | `presentation/editor/block_view.gd` | nit · CONFIRMED | `gameplay.show_step_numbers` 설정 무시(§6.3) | 끄면 채운 점 |
| B21 | `localization/ko/coding.json` 일부 | nit · CONFIRMED | "{name}은(는)" 조사 병기(§9.1 금지) · "{min}~{max}여야 해"(조사 틀림·압박형), en "It must be" | 조사 없는 권유형 문장 |
| B22 | `presentation/puzzle/board_frame.gd` · `puzzle_stage.gd` | nit · PLAUSIBLE | SV-2 ①: 편집 상태 소개 카메라 이동이 30 Hz · 움직임 줄이기면 ONCE라 소개 반짝임이 안 보일 수 있음 | 창 모드로 확인 후 카메라 이동 중 매 프레임 |
| B23 | `puzzle_stage.gd` 그림자 거리 | nit · PLAUSIBLE | `_ready`에서 한 번만 계산 — 위에서 보기·창 크기 변경 뒤 그림자 잘릴 수 있음 | 카메라 맞춤이 바뀔 때 다시 계산 |
| B24 | PT-AB 보고서 | nit · CONFIRMED | A/B 표에 미측정 행(1366×768·4K 배율 1.5·실사용)이 없음(§10.2 "미측정 행을 지우지 않는다") · 편집만 p95 Δ +43 % 언급 없음 | 미측정 행 추가 + p95 한 줄 |
| B25 | `docs/phase-reports/evidence/P3/p3v_puzzle_screen/` | nit · CONFIRMED | 빈 팔레트·블록 0인데 실행 켜짐 — 낡은 그림 | 단계 6 뒤 새 그림(보고서는 새 그림을 씀) |

정본끼리 어긋남(단계 6): ① 브리핑 말줄임(UI §9.1 · §1.3 vs §4.4 · WF-06) ② 변수 값 표시 범위(AR §7.2 `show_step_info` "한 단계일 때만"(D-061) vs UI §5.6·REQ-BLOCK-020) ③ CE CD-3·EC-W1이 결과 연출 완료를 다루지 않음(B12) ④ PERFORMANCE_PLAN §5.1 SC-PUZZLE draw call 뜻(CR-M4 — D-065 Q5) ⑤ CE §10 `collect_count` 문장 "보석이 {left}개 남았어" — 목표 종류가 보석이 아니면 틀림 ⑥ 움직임 줄이기 중 소개 반짝임(UI_UX_SPEC §4.7 "그래도 반짝임" vs UI_UX_SPEC §7.7 "반짝이 = 정지").

버틴 영역: 엔진 변이 판별력(VM 논리·변수·반복 조건) · 단축키 실제 동작(F5~F8·F1 진짜 키, 모달 아래 꺼짐, Delete, 키보드로 팔레트 넣기) · SubViewport 정책 SV-1·30 Hz·모달 아래 멈춤 · 퍼즐 glow 끔·그림자 거리 공식 · PT-AB 형식(판정 4값·해소 계획·Mock 표시·기기·원자료) · 2D 움직임 줄이기 적용(코드상) · 독자 IP(발판 타일 + 레일 점, 깃발 발판 = 모자 아님, 직소 없음) · P3-F가 안 한 기능 중 새 블록 카드(seen_blocks)·여러 개 고르기·접기(Could)·소리(P4·P6)는 P3 결함 아님.

독자 IP 메모(PLAUSIBLE — 기억에 기댄 비교): 블록 범주 색 중 움직이기 하늘 파랑 `#4FA8FF`·변수 귤 주황 `#FF8A3D`가 참고 서비스의 같은 뜻 범주 색과 가깝다. 이 색표는 색맹 모사 구분도(S-4)를 실측해 맞춘 것이라 하나만 바꾸면 다른 범주와의 구분이 다시 흔들린다 → D-065: P3는 유지, **사람 확인 UX-H12**(실제 화면 대조)와 Phase 3 승인 때 사용자에게 알림.
