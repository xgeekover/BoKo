# Phase 3 메모 — P3-N UX·게임·성능 정본 (단계 6a) (작업자 메모, 정본 아님)

> 지시: Queen → P3-N(2026-12-08), `PHASE3_STEP6_BRIEF.md` §2(결정 D-065)·§3(계약 C6-1~C6-7)·§4.4(소유·일)·§5(검증·보고).
> 읽은 것: `PHASE3_STEP6_INVENTORY.md`(§1 표 · §2.2 W5 행 · §5 Q1~Q18) · `PHASE3_REVIEW.md`(R-α · R-β B1~B25 · 정본 어긋남) · `PHASE3_NOTES_{V,C,D,F,G,H,M,E}.md`의 해당 줄 ·
> `docs/_shared/BRIEF.md` D-056~D-065 · PT-AB 보고서 `docs/release/perf/2026-12-07_M4-DEV_P3_puzzle_view_ab.md`와 원자료 · 확인용으로 코드 몇 곳을 읽기만 함
> (`presentation/menus/pause/pause_menu.gd` 떠나는 항목 · `tests/integration/ui/test_puzzle_translation_keys.gd` `RULES` · `tests/performance/launcher/*` 인수 · `tests/performance/bench/bench_runner.gd` 인수 · `localization/ko/puzzle.json` 키).
> 기준 커밋 `565e9fe`(지시를 담은 커밋 — 시작 때 `git log --oneline -1`로 확인, 빨리 감기 필요 없음). 정본만 고쳤다 — 코드·시험·다른 정본(CE·AR·DM·MS·TP·BRIEF)은 고치지 않았다.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 · 기준선 | 완료 | `565e9fe` · 문서 R1 ALL PASS · R2 0 · `verify.py` ALL OK(고치기 전) |
| A. UI_UX_SPEC 0.4.5 | 완료 | §1.2·§1.3·§1.5·§4.3·§4.4·§4.6·§4.7·§4.8·§5.2·§5.4·§5.6·§5.7·§6.2~§6.4·§6.8·§6.9·§6.15·§7.7·§9.1·§9.3·§11.1·§11.2·§12.1·§12.4·§12.5 |
| B. 와이어프레임 | 완료 | WF-06 · WF-08 · WF-10 |
| C. GAME_DESIGN 0.4.3 + 월드 | 완료 | §4.2.1 W1 설계 규칙 · §4.2.2 · 결정 표 · §5.4 · §12.1 · §12.6 / `worlds/sim/world_texts.py` 고친 뒤 `gen_worlds.py`로 `mystery_forest.md` 다시 생성 |
| D. PERFORMANCE_PLAN 0.5.2 | 완료 | §0.2 F-4 · §2.3 · §5.1 · §5.4 · §5.7(AP-PP-3 채택) · §5.10 · §6 · §7.1 · §8 · §11 · §12.1 · §12.3 · §12.4 |
| E. release/perf | 완료 | PT-AB 보고서(B24) · MEASUREMENT_FORM 규칙 9 · WINDOWS_BENCH_HOWTO 조건 칸 |
| F. 검증 · 커밋 | 완료 | §4 |

## 2. 항목별 처리 (목록 # = `PHASE3_STEP6_INVENTORY.md` §1 · R-β = `PHASE3_REVIEW.md` §3)

| 목록 # | ID | 문서 § | 무엇 | 상태 |
|---|---|---|---|---|
| 21 | VM-P2(PP 몫) | PP §5.7 · §11 OPT-11b · §12.3 AP-PP-3 | **AP-PP-3 채택** = 계약 C6-4 `ExecutionLimits.frame_time_cap_ms` 제품 2.0·0 = 끔·headless 0·core 기본값만, 근거 P3-M 109.6 ms/프레임 · 단계 예산과 둘 중 먼저 | 완료(CE 본문 = P3-L) |
| 24 | VM-P5(PP 몫) | PP §5.7 측정 행 · §7.1 BENCH-07 | BENCH-07 방법 변경(tick 루프만 + 최악 보드 forever)은 **P3-K 전·후 측정 뒤** — 대기 표시만 적고 BENCH-07 정의는 그대로 | **대기(P3-K #25 뒤)** |
| 25 | M1-측정(PP 수치) | PP §0.2 F-4 · §5.7 현재 기본 | F-4·§5.7의 "200단계 ≈ 1.1~1.2 ms"에 **시제품 값** 표시 + 제품 VM 실측(고치기 전 — P3-M §4: 12.08~33.99 µs/단계, 최악 548 µs/단계·109.6 ms/프레임)을 근거와 함께. **고친 뒤 값은 적지 않았다**(측정 전) | 부분 완료 · 고친 뒤 수치 **대기(P3-K)** |
| 27 | CR-M4 · Q5 | PP §5.1 · U-PP-05 | SC-PUZZLE draw call = **3D 몫(SubViewport)** + **2D UI 따로 한 행**(실측 630 · 편집만 512 — 예산은 "기록만") · U-PP-05 해소(2D 포함 — 849 = 630 + 219) · medium 3D 약 430 > 400 → MM-3 검토(기준 기기 뒤) | 완료 |
| 35 | CR-A3(UX·월드 몫) | UI_UX §6.8 endless_loop · §5.4 꼬리 캡 · GD §5.4 표 · `worlds/sim/world_texts.py` → `worlds/mystery_forest.md` | "~할 때까지 반복" → "될 때까지 반복", "목표에 도착했나?" → "목표에 왔나?". 생성기 먼저 고치고 `gen_worlds.py`로 다시 생성(W2·W4 파일 바이트 같음 확인). 자연어(이야기 대사 "도착할 때까지 폴짝!"·설계 메모 '도착할 때까지'·GD §5.1 '도착할 때까지')는 블록 이름 인용이 아니라 그대로(N-N-01) | 완료(CE·gen_catalog = P3-L, BRIEF §4 = Queen) |
| 43 | Q-C2c(PP 몫) | PP §5.10 SV-1·SV-2 | SV-1 셈(10⁶ px · 넘으면 내림 · 한 변 ≥ 64) · SV-2 30 Hz = ONCE/DISABLED 교대 명시 · 트리 일시정지 두 경로 | 완료(AR 몫 = P3-L) |
| 53 | CR-H3(PP 몫) | PP §5.7 "화면 몫" 행 | 화면은 `step_info_changed`를 구독하지 않고 프레임마다 `get_step_info` 1번(+4.5~6 µs/단계 근거) | 완료(CE 몫 = P3-L) |
| 55 | Q-C1 | PP §5.4 SH-3 · §6 그림자·glow · §11 OPT-4c·5b · UI_UX §4.6 · §12.1 U-UX-02 | 퍼즐 그림자 거리 = max(표 값, 카메라 → 맞춤 상자 먼 꼭짓점 + 2 m)(실측 0.19 % → 1.80 %) · 카메라 맞춤이 바뀔 때 다시(R-β B23) · 퍼즐 SubViewport glow 끔(순백 80.6 %) · own_world_3d 실측 결과 · U-UX-02 부분 해소 | 완료(AR U-AR-14 = P3-L) |
| 56 | Q-C2d | UI_UX §4.7 맞춤 해석 | 요 = 남쪽(+Z)에서 동쪽으로 15° · 여백 6 % = 정규 좌표 절댓값 ≤ 0.88 · 투영 상자 가운데 맞춤(높이 채움 79 → 88 %) | 완료 |
| 57 | V-REQ2 | UI_UX §4.7 칸 크기 · §11.2 UX-A10 | "≥ 40 px(추정)" → D-060 실측 기준(8꼭짓점 엄격 · ≤ 8×8 R ≥ 40·C ≥ 32 · 10×10~16×16·iso_low 보고 줄) + D-062 탐침 `hills_8x8` | 완료 |
| 58 | GD-1 | GD §4.2.1 · §4.2.2 iso_low · 결정 표 · §12.1 U-DM-04 | **W1 설계 규칙**(8×8 + 높이 차 ≥ 3 + iso_default → top_down·작은 보드·높이 차 줄이기, 근거 31.9 px) · 12×12 Compact 실측 29.1 × 23.5(P5 재검토) · iso_low 깊이 ≈ 0.7배 · "40 px과 일치" 정정 | 완료 |
| 59 | V-REQ1 | UI_UX §11.2 UX-A03(+ A08) · §4.4 · §12.1 U-UX-22 | `xx` × Compact 제어 바 넘침 = 보고 줄(실패 아님) · 실패 패널은 예외 없음 · P6·P7 두 줄 제어 바 재검토 | 완료 |
| 60 | N-H14 | UI_UX §11.2 UX-A03(+ A01 방법 칸) | 판정 = 보이는 사각형(`clip_contents` 조상까지) — 다 가려진 컨트롤은 판정 밖 | 완료(도구 CR-F4 = P3-K) |
| 61 | D-REQ6 | UI_UX §11.2 UX-A01·A02 | 보조 ≥ 48 대상 = 그룹 `ui_aux_target` · 제어 바 16 = 변형 `ControlBarButton`·`RunButton` | 완료 |
| 62 | Q-D1 | UI_UX §1.2 UX-R01 | 주 행동 없는 화면(설정)·누를 것 없는 화면(부팅·토스트) = 판정 대상 밖, 근거 표 `NO_PRIMARY`·`NOTHING_TO_PRESS` | 완료 |
| 63 | CR-E5 | UI_UX §6.15 · §12.4 | `core.debug.sense.clear.cloud` → `core.debug.sense.blocked.clear.cloud` | 완료 |
| 64 | CR-F3 · Q8 | UI_UX §4.3(줄 간격 12) · §5.2(겹쳐 그린 미리 보기) · §1.5(Compact ● 기록하기) · §5.7(도구 띠 2×2 · 여러 개 뺌 = 편집기 말풍선) · §12.1 U-UX-21 | Q8 (a) + "틈 벌어짐은 P6 사람 확인 뒤 재검토" | 완료 |
| 65 | N-F-20 | UI_UX §4.3 ProgramArea·Palette · §4.4 · §9.1 맞춤 라벨 행 · WF-06 배치 정정 줄 | 팔레트 ▲ → 아래 띠 [▲][▼] · "내 코드" 제목 → 내용 맨 위 줄 · 맞춤 라벨(100 → 85 % → 띄어쓰기 2줄 → 마지막 수단 줄바꿈) | 완료 |
| 66 | N-H06 · Q9 + R-β B8 | UI_UX §5.6 · §6.2~§6.4(머리 Phase 표시 + 항목마다 [P3]/[P6로 옮김]) · WF-06 상태 표 | 이번(P3) = 변수 띠 실행 중 갱신 · 강조 최소 250 ms(표시 전용 — VM을 기다리게 하지 않음, CE 정본 문구로 고침) · 단위 진행 "2/3" · 반복 꼬리 · 고른 분기 ✔/✘ / **P6로 옮김** = 몸통 40 % 흐림 · "⤵ 함수 실행 중" · "다음" 점선·꼬리표 · 값 말풍선 "= 6". 지운 것 없음, 까닭(일정) 한 줄 | 완료 · Phase 미정 1건 = 결정 요청 Q-N1 |
| 67 | V-REQ3 | UI_UX §4.3 칸 너비 규칙 · §4.4 ControlBar · §4.8 표 | Compact 간격 16 · 실행 200×80 · 칸 = 정본 이상 + 글자 맞춤 · 상태 칩 = 남는 너비(좁아짐 단계) · 보상 미리보기 = P4 | 완료 |
| 68 | V-REQ4 + R-β B5 | UI_UX §4.3 제목 블록 · §4.4 Compact 미션 줄 · §6.8 실패 패널 · §12.1 U-UX-19 · WF-08 | Regular 미션 두 줄·칩 줄이기 / Compact 말줄임(팝오버 조건 — B18) · 실패 패널 높이 = min(필요, 상한, 가능) + 몸통 스크롤(N-N-03) | 완료 |
| 69 | V-REQ5 · Q10 | UI_UX §1.3 새 행(한 줄 안내 30/64 · 대화 상자 본문 40/90 · 실패 설명 접두) · 세는 법 · §9.3 L-3 · §11.2 UX-A07 | 범주 행 추가 · 자리표시자 2자 · 범주 없는 접두 = 실패 · 표 위치 = `tools/development/text_limits.json`(Q10 a — 도구 P3-K), 그 전엔 시험 `RULES` 사본 | 완료(json = P3-K) |
| 70 | V-REQ6 | UI_UX §6.4 문장 키 · §6.9 · §4.8 · WF-08 | `core.ui.event.<SimulationEvent.type>`(16) · `core.ui.rhythm.next_appear|next_vanish` · "⚠ n" 칩(전문 `core.ui.status.warnings` = 툴팁) · 보드 말풍선 하나씩 | 완료 |
| 71 | V-REQ7 | PP §5.10 SV-2 ② | 움직임 줄이기 ONCE = 상태 변화 + 크기·퍼즐 3D 씬·카메라 변화 | 완료 |
| 72 | N-V19 · Q11 | UI_UX §6.3 발자국 길 | 번호 = 지나간 길 순서(`get_path_cells` 순서), 칸마다 가장 최근 | 완료 |
| 73 | CR-H2 | WF-10 | 떠나는 항목 = 목적지 화면이 있을 때만(섬으로 = 허브·월드맵 둘 다, P3 = 없음) · 월드맵 키 `core.ui.menu.world_map`(코드 `leave_items`와 대조) | 완료 |
| 74 | D-REQ4 | PP §2.3 · `MEASUREMENT_FORM.md` 규칙 9 · `WINDOWS_BENCH_HOWTO.md` 조건 칸 | `--cpu-max-pct`·`--cpu-sample-s` · 시험 전용 `--cpu-override`·`--load-override`·`--mc2-metric`·`--process-list-file` · conditions.json `mc2_metric`(macOS·Linux만)·`cpu_load_pct_10s_before`·`load_avg_1m_record` · P3-M `--layout`·`--puzzle-mode`·`--puzzle-program`·`--plan p3`·`frames_drawn` · Windows 주기 20 s(Q18 b) | 완료 |
| — | R-β B18 | UI_UX §4.4 · §4.8 제목 블록 · §9.1 말줄임 예외 · WF-06 | Compact 미션 줄 말줄임 = **한 번 누르면 전문 팝오버가 열릴 때만**(구현 P3-J) | 완료 |
| — | R-β ⑥ | UI_UX §4.7 소개 · §7.7 새 행 · GD §4.2.2 | 움직임 줄이기 중 소개 반짝임 = 크기 튐 없이 같은 시간 고정 테두리(§7.7 "반짝이 = 정지"와 같은 뜻) | 완료(구현 P3-J) |
| — | C6-6 · R-β B2 | UI_UX §5.6 | 변수 띠 = 모드 무관 갱신(`refresh_run_view`마다 `BlockEditor.show_variable_values`) · 끝난 뒤 유지 · IDLE에서 비움 | 완료(구현 P3-J) |
| — | C6-1 · C6-7 · R-α A3 | UI_UX §6.15 "화면이 읽는 곳" | 박자 구슬·목표 칩 = 표현 기준 디버거 질의(`get_goal_status`·StepInfo `tick`·`next_tick_cloud`) + `StageSession.cloud_params` · 화면은 월드 포트 안 받음 · 해 보기는 칩을 바꾸지 않음 | 완료 |
| — | C6-2 · R-β B4 | UI_UX §5.7 모두 지우기 | ED-BATCH 묶음 하나 · 되돌리기 1칸 · 이미 비면 아무 일 없음 · 잠금 규칙 같음 | 완료 · 잠긴 블록 = 결정 요청 Q-N2 |
| — | R-β B7 | UI_UX §6.15 머리 | 박자 구슬·4상태 예고 = P3 범위 표시 | 완료 |
| — | Q15 · R-β B3 | UI_UX §6.4 꼬리표 자리 · WF-06 | 꼬리표가 다른 블록 머리·「시작」·제목을 가리지 않음(오른쪽 또는 블록 아래 틈) | 완료(구현 P3-J) |
| — | R-β B22 | PP §5.10 SV-2 ① · UI_UX §4.7 | 스테이지 시작 소개 카메라 이동 = 매 프레임 쪽(①) | 완료 |
| — | R-β B24 | PT-AB 보고서 A/B 표 + 두 줄 | 미측정 행 3개(1366×768 · 3840×2160·UI 1.5 · 실사용 A/B) + 편집만 p95 Δ 한 줄(원자료 계산 — §4) | 완료 |
| — | D-065 독자 IP 메모 | UI_UX §11.1 UX-H12 | 블록 범주 색(`#4FA8FF`·`#FF8A3D`) 대조를 UX-H12에 넣음 · P3 유지 · 승인 때 사용자에게 알림 | 완료(알림 = Queen) |
| — | 판 올림 | UI_UX 0.4.5 · PP 0.5.2 · GD 0.4.3 · WF-06/08/10 · mystery_forest | 변경 이력마다 "Queen D-065" 행 | 완료 |

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-N)

- **N-N-01 자연어 "도착할 때까지"는 둠(#35)**: 블록 이름을 인용한 곳(백틱·작은따옴표 안 블록 이름, 힌트에서 블록을 가리키는 말)만 바꿨다. 이야기 대사 "도착할 때까지 폴짝!"(아이에게 하는 말 — 블록 이름이 아님), s01 팔레트 메모 "세지 말고 '도착할 때까지'를 배우게"·GD §5.1 같은 문장(배울 **개념**을 말함)은 그대로. s08 힌트 ② "줍기 → 도착할 때까지 반복 → 손"은 블록 배치를 말하므로 "줍기 → '목표에 왔나?' 될 때까지 반복 → 손"으로.
- **N-N-02 꼬리 캡 문구(#35 밖)**: UI_UX §5.4 `repeat_until` 꼬리 "⟲ ~할 때까지" → "⟲ 될 때까지"(블록 이름과 맞춤 — 목록에 없던 곳).
- **N-N-03 실패 패널 높이(#68 ↔ R-β B5)**: 목록 #68(V-REQ4, N-V10)은 "높이 = 줄 수 있는 높이(상한보다 커질 수 있음)"였고 R-β B5·D-065(B5 = P3-J)는 "상한 적용 + 본문 스크롤"이다 → 뒤의 결정을 따라 **min(필요, 상한 R 200·C 176, 줄 수 있는 높이) + 몸통만 스크롤, 머리말·버튼 늘 보임**으로 적었다(D-059 ②의 "넘침은 예외 없이 고침"과도 맞음).
- **N-N-04 Compact 제어 바 좌표(#67)**: 실행 200×80·간격 16으로 바꾼 뒤의 x는 정본 칸 너비로 **계산**한 값(12 → 228 → 380 → 532 → 716 → 852, 상태 칩 ≈ 252)이고 측정값이 아니다 — 글자 맞춤으로 칸이 넓어지면 상태 칩이 줄어든다고 같이 적었다.
- **N-N-05 2D UI draw call 예산은 정하지 않음(#27)**: Q5 (a) "2D UI는 따로 한 행(실측 630)"을 "기록만(예산 미정)"으로 적었다 — 측정 한 번(M4)으로 상한 숫자를 만들지 않았다(결정 요청 Q-N3).
- **N-N-06 D-065 목록 밖 줄의 Phase(#66)**: §6.3 "자동 실행 중·끝난 뒤 조건 블록을 누르면 조건 설명 말풍선"은 D-065 범위 목록(이번 다섯 · 옮긴 넷) 어디에도 없다 — [Phase 미정]으로 표시. 같은 처지의 §6.2 "직접 스크롤하면 3초 쉼"·§6.4 "처음 한 번 코치 말풍선"은 표시 없이 두고, §6.2 머리 문단에 "표시가 없는 줄 = v0.4.4 그대로, Phase 확인은 결정 요청"이라고 적었다 → Q-N1. 한 단계 모드의 자동 설명은 꼬리표로 [P3], 강조 4가지 표시(REQ-EXEC-014 핵심)는 [P3].
- **N-N-07 PT-AB 편집만 p95 해석(B24)**: 보고서 표의 숫자는 요약 도구 출력 그대로이고, 내가 더한 "짝·홀 프레임" 줄만 원자료에서 새로 계산했다(§4 명령) — 원인은 "미확인"으로 적었다(빠른 쪽 프레임만 봐도 A p95가 길다).
- **N-N-08 F-4·§5.7 수치(#25)**: 시제품 값을 지우지 않고 "시제품" 표시 + 제품 실측(고치기 전)을 붙였다. 200단계 ≈ 2.4~4 ms는 실측 단가 × 200의 **계산**이라 그렇게 적었다. 고친 뒤 값 칸은 비워 두고 "P3-K 전·후 측정"으로.
- **N-N-09 W1 설계 규칙의 범위(#58)**: GD §4.2.1 W1 높이는 0~2라 "높이 차 ≥ 3"은 지금 W1 콘텐츠에서는 생기지 않는다 — 규칙을 그대로 두되 "높이를 넓힐 때·다른 월드의 8×8 보드에도"를 같은 줄에 적었다.
- **N-N-10 「모두 지우기」 문구는 계약 C6-2 그대로**: 처음에 "잠긴 블록 밖"을 넣었다가 계약에 없는 말이라 뺐다 — 잠긴 블록 문제는 결정 요청 Q-N2.
- **N-N-11 강조 최소 표시(§6.2)**: v0.4.4 "표현 계층의 대기" 문구가 CE의 "VM을 기다리게 하지 않는다"(CE 다른 작업자에게 행)와 달리 읽혀서 CE 문구로 고쳤다. 강조가 VM보다 늦게 따라가는 방식 같은 새 동작은 적지 않았다(구현 P3-J 몫).
- **N-N-12 MEASUREMENT_FORM 규칙 9**: 규칙이 8 → 9개가 됐다. PT-AB 보고서 머리의 "채우는 규칙 8개"는 그 보고서를 쓸 때의 사실이라 고치지 않았다.
- **N-N-13 UX-H12 블록 색 줄**: §4.4 소유 목록에는 없지만 Queen 결정(D-065 "사람 확인 UX-H12에 넣고")을 이 문서의 해당 행에 옮긴 것이다.

## 4. 실제로 돌린 명령과 결과 (worktree 루트에서, 로그는 저장소 밖 스크래치)

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git log --oneline -1` | `565e9fe docs: Phase 3 step 5 R-β review + step 6 brief — D-065 …` — 빨리 감기 필요 없음 |
| (고치기 전) `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?` | `0` · `checks=192 passed=192 findings=0` · `R1 ALL PASS` |
| (고치기 전) `python3 docs/_shared/review/r2/run_all.py > <log> 2>&1; echo $?` | `0` |
| (고치기 전) `python3 docs/game-design/worlds/sim/verify.py > <log> 2>&1; echo $?` | `0` · `solutions: 30 mismatch: 0` · `checks: 237 failed: 0` · `ALL OK` |
| 저장소 밖 사본에서 `PYTHONDONTWRITEBYTECODE=1 python3 sim/gen_worlds.py` 후 `diff -q` 월드 파일 4개 | 고치기 전 생성기 출력 = 커밋된 파일 4개 모두 같음(손으로 고친 곳 없음 확인) |
| `PYTHONDONTWRITEBYTECODE=1 python3 docs/game-design/worlds/sim/gen_worlds.py`(생성기 고친 뒤) | 종료 0 · 바뀐 파일 = `mystery_forest.md`뿐(`robo_factory.md`·`space_adventure.md` 바이트 같음 — `git status`) · W3 점검 s01~s10 모두 `(True, None)` |
| 중간 R1(메모 파일 만들기 전) | `R1 FAIL: 1 findings` — REF-PATH `docs/phase-reports/PHASE3_NOTES_N.md` 없음(이 메모를 만들기 전이라 — 아래 최종에서 사라짐). 그 밖 191개 통과 |
| PT-AB 편집만 p95(B24) — `python3 -I` 짧은 스크립트: `docs/release/perf/data/2026-12-07_M4-DEV_P3/runs_reduced.json`에서 `settings.measurement = headroom`·`puzzle_mode = edit` 실행 20개의 `frame_ms`를 짝·홀 인덱스로 나눠 중앙값·p95(가까운 순위) | A low rep1~5 짝/홀 중앙값 차 0.17·0.18·0.14·0.16·0.17 ms, 빠른 쪽 p95 4.37·4.67·4.76·4.66·4.71 · A medium 차 0.49·0.47·0.54·0.44·0.45, 빠른 쪽 p95 4.10·4.00·3.69·3.83·3.96 · B low 차 0.03·0.03·0.04·0.04·0.05, p95 3.49~3.73 · B medium 차 0.05·0.04·0.06·0.06·0.06, p95 3.51~3.63 |
| (최종 — 커밋한 트리) R1 · R2 · verify | §4.1 |

### 4.1 최종 검증

| 명령 | 결과 |
|---|---|
| `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?`(깨끗한 트리 `a2ad0bc`) | `0` · `checks=192 passed=192 findings=0 (CRITICAL 0 / MAJOR 0 / MINOR 0) known-excluded=1` · `R1 ALL PASS` |
| `python3 docs/_shared/review/r2/run_all.py > <log> 2>&1; echo $?`(같은 트리) | `0` |
| `PYTHONDONTWRITEBYTECODE=1 python3 docs/game-design/worlds/sim/verify.py > <log> 2>&1; echo $?`(같은 트리) | `0` · `solutions: 30 mismatch: 0` · `checks: 237 failed: 0` · `ALL OK`(실행이 루트에 남긴 `out/verify.json`은 지움 — 커밋 안 함) |
| `git diff --name-only HEAD~1 HEAD` | 바뀐 파일 12개 모두 P3-N 소유 경로(`docs/game-design/**` · `docs/quality/PERFORMANCE_PLAN.md` · `docs/release/perf/**` · 이 메모). 더한 줄에 개인 경로 0(grep) |

Godot·CI는 돌리지 않았다(정본만 — 지시문 §5).

## 5. 변경 요청 (소유 밖 — 고치지 않았다)

| # | 대상 · § | 무엇 | 왜 |
|---|---|---|---|
| CR-N1 | DATA_MODEL §1.5 보드 크기 행(P3-L) | "넘으면 모듈 검증 경고(칸 크기 하한 40 px, …)" → 칸 크기 기준은 UI_UX_SPEC §4.7 실측 기준(D-060: ≤ 8×8 R ≥ 40·C ≥ 32, 12×12 Compact 위험) | UI_UX 0.4.5·GD 0.4.3과 어긋남(#57·#58) |
| CR-N2 | TEST_PLAN 부록 REQ-PROC-123 행(P3-K) | "UX-A10(… 보드 8꼭짓점이 BoardView 안, 칸 ≥ 40 px …)" → "BoardFrame 안 · 칸 크기 = UI_UX_SPEC §11.2 UX-A10(D-060·D-062)" | 같은 기준 · 이름(D-057 Q-4) |
| CR-N3 | TEST_PLAN PB-T10 · `tests/ui`·편집기 시험(P3-K·P3-J) | SV-2 ② 움직임 줄이기 ONCE 조건(크기·퍼즐 3D 씬·카메라 변화 — PP §5.10 v0.5.2)을 분기로 시험 | R-β B11·R14가 살아남은 자리 |
| CR-N4 | `tools/development/summarize_bench.py`(P3-K, 선택) | 예산 대조에 퍼즐 SubViewport 3D 몫 draw call을 따로 내기(지금 `draw_calls_med`는 전체 값 — 2D 포함) | PP §5.1 SC-PUZZLE = 3D 몫(Q5 a) 대조를 손 계산 없이 |
| CR-N5 | ARCHITECTURE §7.2 BlockEditor `show_step_info` 주석(P3-L) | "한 단계일 때만"(D-061)과 C6-6 `show_variable_values`(모드 무관)의 나눔을 한 줄 — 꼬리표 = 한 단계 전용, 변수 값 = 실행 중 늘 | R-β 정본 어긋남 ② |
| CR-N6 | PHASE3_REPORT 미구현 표(Queen) | P6로 옮긴 넷(몸통 40 % 흐림 · "⤵ 함수 실행 중" · "다음" 점선·꼬리표 · 값 말풍선 "= 6") + 틈 벌어짐 미리 보기(U-UX-21) · 두 줄 제어 바(U-UX-22) · 보상 미리보기(P4) | D-065 "보고서에 숨기지 않고 적는다" |
| CR-N7 | BRIEF §4 블록 이름(Queen) | CR-A3 "될 때까지 반복"·"목표에 왔나?" | 목록 #35 Queen 몫 |

## 6. 결정 요청

| # | 질문 | 선택지 | 내 제안 |
|---|---|---|---|
| Q-N1 | UI_UX §6.2~§6.4에서 D-065 범위 목록(이번 다섯 · 옮긴 넷)에 이름이 없는 줄의 Phase — ① §6.3 "자동 실행 중·끝난 뒤 **조건 블록을 누르면** 조건 설명 말풍선"(P3-F N-F-18 ⑥ "조건 설명 말풍선" 안 함) ② §6.2 "아이가 실행 중 직접 스크롤하면 3초 동안 자동 스크롤을 쉰다"(N-F-18 ⑦ 안 함) ③ §6.4 "제어 바 위에 처음 한 번만 코치 말풍선"(`seen_tips` 저장 — P4 저장과 묶임). 셋 다 정본에 Phase 표시 없이 남겨 두었다(머리 문단에 "결정 요청"으로 적음) | (a) P3(P3-J가 이번에) (b) P6로 옮김(①②) · P4(③ — `seen_tips`) + 보고서 미구현 표 | (b) — ①은 한 단계 꼬리표가 같은 설명을 이미 보여 주고, ②는 다듬기, ③은 저장(P4)과 묶여 있다 |
| Q-N2 | 「모두 지우기」(C6-2)에 **잠긴 블록**(`starter_program` `locked` — 예 GD W4 s01 잠긴 시작 함수)이 있을 때 — 묶음에 잠긴 노드를 넣으면 전부 아니면 전무라 연산 전체가 실패 | (a) 잠긴 노드와 그 조상은 묶음에서 뺀다(잠긴 것만 남음) (b) 잠긴 블록이 있으면 메뉴 항목을 끈다 | (a) — 아이가 지울 수 있는 것은 다 지워지고 되돌리기 1칸 그대로. 정하면 UI_UX §5.7·CE 한 줄 |
| Q-N3 | SC-PUZZLE 2D UI draw call(따로 한 행)에 예산 숫자를 둘지 | (a) "기록만" 유지 — 기준 기기 측정 뒤 정함 (b) 지금 상한(예: 실측 630에 여유) | (a) — M4 한 번으로 상한을 만들지 않음 |

## 7. 다른 작업자에게

- **P3-J**: UI_UX §6.2 강조 최소 표시는 표시 전용(VM을 기다리게 하지 않음) — R-β B10 "실행 중 강조 == VM 현재 문장" 단언은 최소 시간 규칙과 부딪히지 않게(예: 명령 단계·최소 시간이 지난 프레임에서 비교) 시험을 짜야 할 수 있다. §4.4 Compact 미션 팝오버·§6.8 실패 패널 높이 식·§6.9 "⚠ n"·§6.15 화면이 읽는 곳·§5.7 모두 지우기가 이번 정본 문구다.
- **P3-K**: PP §5.7 측정 행에 BENCH-07 방법 변경(VM-P5)을 "대기"로 적어 두었다 — 전·후 측정 뒤 PP 수치(F-4 "고친 뒤"·§5.7 현재 기본)를 채울 사람이 필요하다(정본 소유 = P3-N, 다음 라운드). `text_limits.json`(Q10 a)의 범주는 UI_UX §1.3 v0.4.5 표 그대로(시험 `RULES`와 같은 순서·접두).
- **P3-L**: CE·gen_catalog의 블록 이름(CR-A3), CE §6.7 C6-4 본문, AR U-AR-14(Q-C1)는 이쪽 정본과 같은 뜻으로 적어 두었다 — 이름: `ExecutionLimits.frame_time_cap_ms`·`BlockEditor.show_variable_values`·`StageSession.cloud_params`·`ExecutionDebugger.get_goal_status`(§3 계약 이름만 씀).
