# Phase 7 — Optimization & QA 착수 계획 (Queen, 2026-12-19)

- **원문 §13 Phase 7 목표**: CPU/GPU 프로파일링 · 메모리 사용량 측정 · 로딩 성능 개선 · 리소스 정리 · 장시간 실행 테스트 · 다양한 해상도 테스트 · 저사양 환경 테스트. **게이트**: 크래시 없음 · 심각한 성능 문제 없음 · 메모리 누수 확인 · 목표 성능 달성 여부 보고.
- **게이트 판정(TEST_PLAN §6.2 · §6.3 · §6.4)**:
  - REQ-PROC-171 = PT-05 2 h 안정성 + SCN-06 3회 — macOS 판정 가능 · Windows = 사용자 PC 세션 · Linux = 판정 불가(D-040)
  - 172 = PT-04 기준 기기 FPS 판정식 + PT-06 원인 — **〔달성형〕 RD-LOW · RD-NORMAL이 없으면 판정 불가**
  - 173 = PT-05 L-1~L-6 + PT-01 + LK — macOS 판정 가능
  - 174 = 원문 §10 표 5행 + CPU/GPU 표 — **〔보고형〕** 보고가 완전하면 통과
  - **사람 체크리스트(MAN-P7)는 없다.** 사람 몫은 기기 위 실행(OD-05)과 174 리뷰뿐이다.
- **R 게이트는 P7 일을 거의 보지 않는다**(조사 PA B절): `--phase 7` 필수 계획 ID = 663(조사 시점 — P6와 같은 집합 · 없는 것 0) → 단계 0이 LK-T11을 더해 **664**(계획 합계 665 — TEST_PLAN 0.7.29). PT · BENCH는 측정 보고서로 판정한다(설계대로). 그래서 `--phase 7` CI PASS는 **회귀 막이**일 뿐이고, P7 기준의 근거는 측정 보고서(`docs/release/perf/`)와 E 게이트 대조다. 아래 Q-PA7-3으로 headless 긴 반복 누수 시험 하나를 P7 계획 ID로 더한다.
- **조사 근거**: 착수 조사 두 건(읽기 전용) `PHASE7_SURVEY_TESTS.md`(게이트 · 시험 · CI) · `PHASE7_SURVEY_STRUCTURE.md`(측정 도구 · 저사양 PC 세션 꾸러미 · 최적화 후보 · 작업 분해 · 위험). 세부는 그 문서, **결정은 이 문서와 BRIEF D-126 · D-127이 정본**.

## 사용자 결정

| 항목 | 결정 | 계획에 미치는 것 |
|---|---|---|
| Phase 6 승인 (D-125) | 아홉 가지 모두 · 사람 몫 대기인 채로 · BUG-0093 = 중 · Phase 7 | BUG-0093 · 0088 · 0089 · 0090 · 0064 그림 몫 = P7 |
| OD-05 기준 기기 (D-126) | Phase 7 중 Windows 기준 PC에서 측정 **실행할 수 있음** — 사용자가 그 PC에서 **Claude Code 세션을 열어 점검** | 그 세션이 저장소만 보고 따라 할 지시서 · 측정 zip(P7-K) · 1차(기준선) · 2차(최적화 뒤) 두 번 |
| OD-29 판정 식 (D-126) | 선택 없음 → 무응답 기본값: 일반 `fps_avg ≥ 60 ∧ low1 ≥ 48` · 저사양 `≥ 30 ∧ ≥ 24` · 58.8 = 참고 · 로딩 (b1) 잠정값 | 60 Hz 화면에서 일반 PC 평균 59.x는 "미달 + 58.8 참고 판정"으로 적는다(조사 PA A-2 — 다시 묻지 않음) |
| OD-30 호환 모드 (D-126) | 측정에서 문제가 보일 때만 보호자 공간 「문제 해결」 · 자동 품질 없음 · 기본 '낮음' | 1차 세션의 연기 시험(드라이버 · ANGLE · 화면 이상)이 판단 자료 · 필요할 때만 단계 3에서 구현 |
| OD-31 배포 (D-126) | 서명 없이 · 파일 직접 전달 | Phase 8 몫 · 측정 zip도 직접 전달(아래 U-3) |
| **기준 기기 수 (D-128)** | **저사양 PC 1대만**(RD-NORMAL 없음) | REQ-PROC-172 일반 PC 행(`fps_avg ≥ 60 ∧ low1 ≥ 48`) · PERF-010 = **판정 불가**로 계획에 적는다 → 172 행 = 판정 불가 → Phase 8로 가려면 게이트 때 이름 지정 승인(TEST_PLAN §6.3). RD-FLOOR(OpenGL 3.3 바닥) 기기도 따로 없다 → PLAT-007은 그 저사양 PC가 근사(§4.4)로 맞으면 근사 판정, 아니면 판정 불가 |
| **측정 횟수 (D-128)** | 그 PC를 **두 번** 쓸 수 있음 | 1차 = Core 0.3.2 기준선 · 2차 = 0.3.3 뒤 + 밤 2 h 장시간 — **D-149 · D-154로 하지 않음**(영향: 저사양 값 = 1차 기준선뿐 · Windows soak · compat 미측정) |
| **결과 회수 (D-128)** | **세션이 저장소 가지에 push** | 지시서에 push 규칙: 측정 전용 가지(`perf/rd-low-<날짜>`)만 · main 금지 · 결과 폴더만 · push 전 개인 정보 검사(Windows 사용자 이름 · 컴퓨터 이름 · `C:\Users\` 경로 · 메일 0) · 커밋 신원 = noreply · Queen이 맥에서 검토한 뒤 `docs/release/perf/data/`로 옮김(가지는 병합하지 않음). 기기 사양은 공개 저장소에 올라간다(이름 · 사용자 칸 없음) |

## 작업 분해 (같은 단계에서 같은 파일을 두 작업자가 고치지 않는다 — 공통 규칙 `PHASE4_STEP2_BRIEF.md` §2·§3, 병합마다 main CI)

**순서 원칙**:
1. **측정 꾸러미가 먼저다.** 기준 기기 1차는 **최적화 전 Core 0.3.2**를 잰다(PERF-019 "개선 전후" · 바람방울 결정의 기준선).
2. **사용자 PC 시간이 임계 자원이다** — 세션 두 번으로 묶고, 장시간(soak)은 2차에 밤으로. 맥에서 같은 계획을 먼저 리허설한다. — **D-149 · D-154로 하지 않음**(영향: 저사양 값 = 1차 기준선뿐 · Windows soak · compat 미측정)
3. 최적화 주장은 **같은 시각 A/B**(P6-M 방식)로만 하고 RD-LOW 값은 2차에서 확인한다. — **D-149 · D-154로 하지 않음**(영향: 저사양 값 = 1차 기준선뿐 · Windows soak · compat 미측정)
4. Core는 **통합 한 번 → 0.3.3 PATCH 한 번**(P6처럼 태그 뒤 PATCH가 둘 셋 생기지 않게). OD-30 칸이 설정 키를 더하게 되면 그때 MINOR 여부를 따로 정한다.
5. M4 PT-05 시험 운전을 **Windows 세션보다 먼저** 한다(P6 기록 RSS +13 MiB/바퀴 — 2 h면 L-4 · L-5를 넘을 수 있음, 조사 PA G-1 ③).

| 단계 | 작업자 | 범위 | 소유 | 크기 |
|---|---|---|---|---|
| 0 | **P7-S 계약** | 아래 "단계 0 계약 목록" · 정본 판 올림 · 새 계획 ID 1(LK-T11) · 지시서 뼈대 | `docs/quality/{PERFORMANCE_PLAN,TEST_PLAN}.md` · `RD_SESSION_GUIDE.md`(새 — docs/release/perf 아래)(뼈대 — 새) · `tools/ci/extract_planned_tests.py` 자기 시험 합계 · `tests/performance/budgets.json`(이름 · 칸만) | S~M |
| 1 | **P7-K 측정 꾸러미** | ps1 · sh 계획 `smoke · p7 · soak · compat`(P6 화면 · 냉/온 · 배율 스윕 · 창 크기 지정 — N-6M-03 포함) · BENCH-04 `menu` · BENCH-02를 실제 월드 허브로(옛 장면은 A/B 기준만) · MC 기다림 주기 10 s · 벤치 전용 다시 그리기 계수기(G-8) · ps1 끝 요약 줄 `RD_RESULT` · 결과 이름 규칙 · 지시서 완성 · HOWTO 손질 · 맥 리허설(`run_matrix.sh --plan p7`) · BENCH-06 등록(L의 장면) | `tests/performance/launcher/**` · `tests/performance/bench/{bench_runner,bench_hub}.gd` + 새 `bench_menu.gd` · `tools/development/{build_windows_bench.sh,summarize_bench.py}` · `docs/release/perf/{RD_SESSION_GUIDE,WINDOWS_BENCH_HOWTO}.md` | L |
| 1 | **P7-L 장시간 · 누수 · 판정** | BENCH-06 `soak` 장면(대본 바퀴 · 월드맵 idle 검사점 · EventManager 연결 수) · `judge_perf.py` pt03 · pt04 · pt05(L-1~L-6 + 안정성) · pt06 표 · SCN-06 3회 스크립트(새 프로세스 3번 → run_id · XML SHA-256 · 시간) · **LK-T11** headless 긴 반복 누수(허브↔퍼즐 · 월드 전환 N회 → L-1 · L-2 · L-3 · L-6 정확) · M4 PT-05 시험 운전 | 새 `tests/performance/bench/bench_soak.gd` · `tools/performance/judge_perf.py` · 새 `tools/performance/run_scn06_repeat.sh` · LK-T11 시험 파일(새) | M~L |
| 1 | **P7-T CI 도구** | `check_required_tests.py`: `tests/ui/` BUG 태그의 R3 · R5를 `gdunit_wnd`에서 찾기(SELF 견본) · `--evidence` 최소판(P7 보고서 · 측정 기록 파일 · 필수 칸 존재만) · `run_windowed_gate.sh --preflight`에 "다른 Godot · CI 프로세스 0" 검사 | `tools/ci/check_required_tests.py` · `tools/development/run_windowed_gate.sh` · 그 자기 시험 | S~M |
| 1 | **P7-O1 퍼즐 화면(BUG-0090)** | 원인 노드 확정(진단 — 조사 PB C-1 후보: `board_overlay.gd` 레이아웃 · 테마 핑퐁 + 그릴 때마다 `StyleBoxFlat.new()` · FitLabel · `overlay_marks` · HintDots) → 고침 → headless "틀마다 다시 그리지 않음" `@test-id BUG-0090` + BENCH-09 같은 시각 A/B | `presentation/editor/**` · `presentation/hud/{board_overlay,overlay_marks}.gd` · `presentation/procedural/new_block_art.gd` | M~L |
| 1 | **P7-O2 설정 · 보코 상태(BUG-0089 · 0093)** | 설정 = 보이는 탭 먼저 · 나머지는 탭을 누를 때 · 선택 줄 HFlow(BUG-0093) · **화면 순회 `states_of(&"settings")`에 display · gameplay · accessibility · parent 탭을 고침과 같은 커밋에** / 보코 상태 미리보기 다음 틀로 · 데우기(ADR-0024 "닫으면 해제" 유지) · headless `@test-id BUG-0089` · `BUG-0093` | `presentation/menus/{settings,character_status}/**` · `tests/integration/ui/screen_tour.gd`(settings 상태만) | M |
| 1 | **P7-O3 허브 · 글 · 검증기 · 그림** | 바람방울 반짝: 재질 공유 · 화면 밖 멈춤 · 비율 연결(**'낮음' 끔 여부는 1차 값 뒤 — 단계 3**) · `LocKey.has_control_char` 빠른 길 · BUG-0088(허용 목록 소문자 + MODULE_SYSTEM 2.1 · `@test-id BUG-0088`) · BUG-0064 그림 몫(4칸 — 색 · 바닥 · 윤곽선 중 하나 · 창 `@test-id BUG-0064` — P7-T 병합 뒤) | `presentation/explore/hub_bells.gd` · `presentation/procedural/procedural_fx.gd` · `core/domain/localization/**` · `core/application/module/module_validator.gd` · `docs/module-system/MODULE_SYSTEM.md` 2.1절 · BUG-0064 몫 팔레트 · 타일 파일 | M |
| 1 | **P7-R 해상도 · 순회 시험** | REQ-TEST-026: UX-A08 논리 화면 중복 제거 → PP §9 15해상도 · 월드마다 진행 줄(시각) · 시험 한도 다시 / UX-A03 15해상도 + 전체 화면 축(1280×720 · 1920×1080) / IT-LO-06 · 08이 화면 표 부분까지 돌기(VR-4 원형 마감 → `test_shell_windowed.gd` 15 · 199줄 주석 지움) / BUG-0058 보상 모달 Backspace 시험 | `tests/integration/ui/test_puzzle_layout.gd` · `tests/ui/test_puzzle_layout_windowed.gd` · `tests/ui/test_shell_windowed.gd` · `tests/integration/ui/test_character_status_keys.gd`(시험 하나 더함) | M |
| 1.5 | **P7-K** | P7-K · L · T 병합(Core 변경 0) 직후 **깨끗한 커밋 = Core 0.3.2 + 도구** → 측정 zip · SHA-256 → 사용자에게 전달(U-3) | 위 K 행 | S |
| 2 | **기준 기기 1차**(사용자 + 그 PC의 세션) | 지시서 단계 0~3(준비 · 기기 기록 · 연기 시험 · 본 측정 p7) + 선택(compat · OS 배율 125/150 % 스크린샷) → 결과 회수 → 맥에서 표 · 기록(`docs/release/perf/data/<날짜>_RD-LOW-01_P7/`) | `docs/release/perf/**`(기록 작업자 P7-M) | 사용자 반나절 |
| 2 | **P7-M M4 측정(1차)** | M4 같은 계획 · PT-05 2 h(macOS 판정) · SCN-06 3회 · 개선 전 BENCH-08 · PT-06 병목 목록 · 에디터 프로파일러 상위 함수(M4 — "기준 기기 아님") | `docs/release/perf/**` · `tools/performance/**`(L 소유 파일 빼고) | M |
| 3 | **P7-I 통합 · 0.3.3** | O1 · O2 · O3 · R 병합 · 바람방울 '낮음' 규칙 확정(1차 값 — Q-PB-7) · OD-30 칸(1차에서 문제가 보였을 때만) · headless + 창 + 대리 점검 한 바퀴(고대비 · 움직임 줄이기 · 읽어 주기 · xx · large) · 0.3.3(`core_info.gd` · `project.godot` · CHANGELOG · 저장 견본) · 태그 · 새 zip | O · R 소유 전부(이 단계 단독) | M |
| 4 | **기준 기기 2차** + **P7-M 2차** | 같은 꾸러미 + soak(Windows PT-05) + compat / M4 전후 비교 · PT-01~06 · 원문 §10 표 5행 · CPU/GPU 표 → 측정 보고서 | `docs/release/perf/**` | 사용자 반나절 + 밤 · M — **D-149 · D-154로 하지 않음**(영향: 저사양 값 = 1차 기준선뿐 · Windows soak · compat 미측정) |
| 5 | 반박 검토 R-α · R-β | R-α: 측정 정직성 · 4값 판정 · 기기 등급 · 근사 표시 · 빌드 출처 · 예산 · 전후 비교 / R-β: 최적화가 고대비 · 움직임 줄이기 · 읽어 주기 · 창 배치 · 키보드를 깨뜨렸나 · 해상도 확장이 찾은 것 | 읽기 전용 | — |
| 6 | 수정 + 정본 동기화 | 기준 기기 값으로 예산 확정(PERFORMANCE_PLAN 5.8절 경고 → **P7 게이트 실패 기준**, REQ-PERF-015) · 품질 프리셋 · OD-30 결론 · 0.3.x PATCH(보고) | 지적별 · Queen | — |
| 7 | Queen + 사용자 | 게이트(`run_windowed_gate.sh --phase 7`) + E 게이트 대조 → `PHASE7_REPORT.md` | — | — |

- **임계 경로**: S → K(꾸러미 · 리허설 · zip) → **사용자 1차 세션** → I(바람방울 규칙 · 0.3.3) → 새 zip → **사용자 2차 세션 + soak** → M 보고 → 반박 → 게이트. O1 · O2 · O3 · R은 K와 나란히 간다(바람방울 '낮음' 규칙만 1차 값을 기다림). — **D-149 · D-154로 하지 않음**(영향: 저사양 값 = 1차 기준선뿐 · Windows soak · compat 미측정)
- **Core 경계 밖 도구**(`tests/performance/**` · `tools/**` · 런처 · `export_presets.cfg`)는 동결 규칙 4에 따라 보고서에 나열만 한다. O1 · O2 · O3의 Core 고침은 단계 3에서 0.3.3 하나로 묶는다(단계 1 병합 = main에 들어가되 태그는 단계 3).
- **창 몫**: R · O2가 화면 순회 · 해상도를 넓히면 새 배치 결함이 드러날 수 있다(P6 BUG-0091 교훈). 병합마다 창 레이아웃 suite를 게이트 전에 먼저 돌린다(Queen — 화면이 풀렸을 때).

### 단계 0 — 계약 목록

1. **측정 계획 이름 · 내용**(PERFORMANCE_PLAN §2 · §7): `smoke`(장면마다 1회 · 드라이버 · GPU 타이머 · RSS 읽기 확인) · `p7`(PT-04 BENCH-01~04 low 실사용 5 + 여유 3 · 배율 스윕 · BENCH-05 · BENCH-08 냉/온 · P6 화면 · 창 1280×720) · `soak`(PT-05 2 h 10 m) · `compat`(`--rendering-driver opengl3_angle` 짧은 한 바퀴). sh · ps1 같은 이름.
2. **결과 이름 · 자리**: `<YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>.zip` · 회수 = 그 PC의 세션이 측정 전용 가지 `perf/rd-low-<YYYYMMDD>-<n>`의 `docs/release/perf/incoming/<결과 이름>/` 한 폴더로 push(D-128) → Queen 검토 → `docs/release/perf/data/<날짜>_<device_id>_P7/`(PERFORMANCE_PLAN 7.3절) · `session_notes.md`(측정값 아님).
3. **판정 스크립트 입출력**(`judge_perf.py` pt03 · pt04 · pt05 · pt06): 입력 = 결과 폴더들 · 출력 = 4값(달성 · 미달 · 판정 불가 · 참고) 표 + 근거 경로. OD-29 기본값 식 · 58.8 참고 열.
4. **기기 등급 기록 규칙**: ps1 `Get-DeviceInfo` + 사람 메모(출시 연도 · 모델 — 모델명은 사용자 동의 때만) → RD-LOW · RD-NORMAL · **근사**(§4.4) 표시. 컴퓨터 · 사용자 이름은 적지 않음.
5. **T-2 표식**: 벤치 빌드는 이미 릴리스 템플릿 + `bench` 태그 → PERFORMANCE_PLAN §2.2를 "초기 로딩 판정 = 벤치 빌드 `bench_boot` 값"으로 고치고 T-2 릴리스 표식은 미룸(Q-PB-6).
6. **예산 "P7부터 실패"**(§5.8): 실패로 올리는 것은 **기준 기기 값으로 확정한 예산만**, 확정은 단계 6 · M4 값은 경고 그대로. 판정 코드 = `judge_perf.py`.
7. **새 계획 ID LK-T11**(TEST_PLAN §3.9 · §3.0 합계 664 → 665 · R4 같은 커밋): headless 긴 반복 누수 — L-1 orphan 0 · L-2 노드 수 · L-3 연결 수 · L-6 자원 수 복귀(정확).
8. **SCN-06 3회 꼴**: 같은 커밋 · 새 프로세스 3번 · 시험 루트 매번 새로 · 기록 = `docs/release/perf/`(TEST_PLAN 171 행).
9. **세션 지시서 뼈대** `RD_SESSION_GUIDE.md`: 맨 위 "사용자가 세션에 붙일 첫 문장" · 할 일 · **하지 말 일**(저장소 수정 · 커밋 · push(허락 전) · 측정 중 도구 호출 · 설치 · 판정 내리기 · 실패 실행 빼기) · Windows 함정 표(조사 PB B.8) · 결과 묶음 규칙. 루트 `CLAUDE.md`는 만들지 않는다(맥 세션에도 닿음).
10. **Core 판 규칙**: MODULE_SYSTEM §10.3에 "Phase 7" 줄 — 단계 1 Core 고침은 main에 들어가고 단계 3 통합 뒤 0.3.3 태그 한 번 · 태그 뒤는 0.3.x PATCH 보고 · 모듈 `minimum_core_version` 0.3.0 그대로(새 요구 없음).

## 위험

| # | 위험 | 대책 |
|---|---|---|
| R-1 | ps1이 Windows에서 처음 돈다 — 문법 · WMI · 인코딩 오류로 1차 세션이 날아감 | `smoke` 계획 · 맥 리허설 · 실패하면 세션은 기록만 하고 멈춤 → 맥에서 고쳐 새 zip |
| R-2 | Claude Code 세션 자체가 측정을 흔듦(node RAM · 대기 CPU — 4 GB 기기) | 측정 중 도구 호출 0 · 대안: 사람이 `.cmd`로 돌리고 세션은 묶음만 · smoke에서 켬/끔 한 번 비교 |
| R-3 | 172 = RD-NORMAL이 없어 판정 불가(D-128 — 저사양 PC 1대만) | 계획에 판정 불가로 적음 · 저사양 행은 그대로 판정 · 게이트 때 이름 지정 승인(TEST_PLAN §6.3) |
| R-4 | RSS 증가(+13 MiB/바퀴)가 2 h 누수 기준을 넘음 | M4 PT-05 시험 운전을 1차 세션 전에 → 넘으면 음악 스트림 해제 · 범위 캐시(ADR-0024)를 단계 1에 |
| R-5 | 1차 전에 최적화가 들어가 "전후"가 사라짐 | 1.5의 zip = Core 0.3.2 고정 · O 병합은 zip 뒤 |
| R-6 | BUG-0090 원인 노드를 못 찾음(릴리스 템플릿에 기호 없음) | 벤치 계수기 · 하나씩 끈 진단 빌드 · 기한을 넘기면 미룸 목록에 이름으로 |
| R-7 | 바람방울 '낮음' 끔이 아트 · 정본(GAME_DESIGN §9.9)을 바꿈 | 1차 값으로 결정 · 바꾸게 되면 사용자 확인(U-4 — 그때 묻는다) |
| R-8 | 최적화가 접근성 · 움직임 줄이기 · 고대비를 깨뜨림 | 단계 3 대리 점검 조합 · R-β 과녁 |
| R-9 | 해상도 · 순회 확장이 새 배치 결함을 드러내 일정이 밀림 | 그것이 목적(REQ-TEST-026) — 결함 기록부 · 단계 3 · 6에서 처리 · 창 suite를 게이트 전에 먼저 |
| R-10 | 창 BUG 태그 · 성능 BUG의 R5 — `수정됨`이 되는 순간 headless(또는 창) 태그 시험이 없으면 CI FAIL | P7-T 먼저 병합 · O 작업자는 고침과 같은 커밋에 태그 시험 |
| R-11 | UX-A08 시간 튐(부하에 가장 민감) | 게이트 사전 검사 "다른 Godot 0"(P7-T) · 진행 줄 시각(P7-R) · 해상도 확장 전 중복 제거 |
| R-12 | 공개 저장소에 기기 사양이 올라감 · 세션 push가 개인 정보를 실어 나름(D-128) | 이름 · 사용자 칸 없음 · 모델명은 사용자 동의 때만 · push 전 검사(사용자 이름 · 컴퓨터 이름 · `C:\Users\` · 메일) · 측정 전용 가지만 · noreply 신원 |
| R-13 | soak 중 절전 · 업데이트 재부팅 | 사람이 설정 · `conditions.json` · 실패는 판정 불가로 기록 |

## 부록 A — Queen 결정 (D-127, 착수 조사 두 건 → Queen 대조)

- **조사 P7-PB(구조 · 꾸러미)**: Q-PB-1 측정 빌드 = **맥 zip + 직접 전달**, 세션은 저장소를 clone해 지시서만 읽음(빌드 스크립트가 Windows에서 안 돎 · A/B 출처 같음) · Q-PB-2 계획 `smoke · p7 · soak · compat` + `run_matrix.sh --plan p7` · Q-PB-3 지시서 `RD_SESSION_GUIDE.md`(새 — docs/release/perf 아래) + 첫 문장, 루트 `CLAUDE.md` 안 만듦 · Q-PB-4 1차 = Core 0.3.2 기준선 · Q-PB-5 0.3.3 PATCH 한 번(OD-30 칸이 설정 키를 더하면 그때 MINOR 판단) · Q-PB-6 T-2 = 정본 고침 + 미룸 · Q-PB-7 바람방울 = RD-LOW 실제 허브가 저사양 기준을 못 넘고 반짝을 끈 진단에서 넘으면 '낮음'에서 멈춘 반짝(그때 사용자 확인) · Q-PB-8 BENCH-02 = 실제 월드 허브(옛 장면은 A/B 기준만) · Q-PB-9 에디터 프로파일러 = M4만("기준 기기 아님") · Q-PB-10 결과 회수 = USB 기본(U-3) → **사용자 결정 D-128로 세션 push(측정 전용 가지)** · Q-PB-11 BENCH-10 · 셰이더 미리 데우기 = 미룸 후보(RD-LOW 첫 진입 끊김이 예산을 넘을 때만).
- **조사 P7-PA(게이트 · CI)**: Q-PA7-1 RD-NORMAL · RD-FLOOR = 사용자에게 물음(U-1) · Q-PA7-2 PT-05 · SCN-06 3회 = **CI 밖**(런처 계획 + 판정 스크립트 · 새 프로세스 3번 스크립트 → `docs/release/perf/`) · Q-PA7-3 **새 계획 ID LK-T11**(headless 긴 반복 누수) · Q-PA7-4 **창 BUG 태그를 `gdunit_wnd`에서 찾게 도구를 고침**(BUG-0064) · Q-PA7-5 **TEST-026 넓힘**(UX-A08 중복 제거 + 15해상도 · UX-A03 15해상도 + 전체 화면 두 크기 — §9보다 줄이지 않음) · Q-PA7-6 `--evidence` 최소판 만듦 · Q-PA7-7 Windows OS 배율 125 · 150 % 스크린샷 = 지시서 선택 항목(안 하면 그 칸 판정 불가) · Q-PA7-8 IT-LO-06 · 08이 화면 표까지 돎 · 게이트 사전 검사 "다른 Godot 0".
- **바로잡음**: PHASE6_REPORT 3.1절의 "IT-LO-06 · IT-LO-08이 도는 화면 순회의 `states_of`에 P6 새 화면 넷"은 코드와 다르다 — IT-LO-06 · 08은 P1 순회 + W1 흐름만 돌고 화면 표 부분은 UX-A03만 돈다(조사 PA D절). `test_shell_windowed.gd` 15 · 199줄 주석은 낡은 것이 아니었다. P7-R이 마감한다.
- **BUG-0093 범위**: 순회에 없는 설정 탭은 「화면」 · 「게임」만이 아니라 「접근성」 · 「보호자」도 — P7-O2가 넷 모두 더한다.

## 단계 진행 기록 (Queen)

- 2026-12-19 Phase 6 승인(D-125) → 착수 사용자 결정(D-126) · W1 한도 3,500 → 착수 조사 두 건 → 이 계획 · Queen 결정(D-127). 다음 = 사용자 확인(계획 · U-1~U-3) → 단계 0 P7-S.
- 2026-12-19 사용자: 계획대로 시작 · 기준 PC = 저사양 1대만(172 일반 PC 행 판정 불가) · 그 PC 두 번 · 결과 = 세션이 측정 전용 가지에 push — D-128. 단계 0 P7-S 착수.
- 2026-12-19 단계 0 P7-S 병합 `7221a79`(PERFORMANCE_PLAN 0.6.0 · TEST_PLAN 0.7.29 — LK-T11 · 합계 665 · MODULE_SYSTEM 0.7.22 · `RD_SESSION_GUIDE.md` 뼈대 v0.1 · `budgets.json` `runtime_budgets` — 메모 `PHASE7_NOTES_S.md`) · Queen 결정 Q-S-1~12(D-129). 다음 = 단계 1(K · L · T · O1 · O2 · O3 · R).
- 2026-12-19 단계 1 착수 — 브리프 `PHASE7_STEP1_BRIEF.md`(D-130): 1a T · K · L · O1 · O2 · O3, 1b R. 병합 T → L → K → 측정 zip(기준선) → O · R.
- 2026-12-19~20 단계 1 끝 — 병합 순서: T `c72314b` → L `603c819`(D-135) → K `3f906874`(D-134) → **단계 1.5 기준선 zip `BoKo_bench_windows_3f90687.zip`**(D-136 — 지시서 v0.6, 1차 세션 시작 가능) → O1 · O2 · O3(D-137 — BUG-0064 · 0088 · 0089 · 0090 · 0093 · 0095 수정됨) → LK(D-138 — BUG-0094 원인 = 장면마다 셰이더 재컴파일 + macOS GL→Metal 잔존 · ShaderKeeper · ADR-0024 개정) → J(D-139 — 판정 도구 후속 · pt02) → R(D-140 · D-141 — 해상도 매트릭스가 찾은 크래시 BUG-0096 상(추정)을 같은 가지에서 고침). 정본 줄 PERFORMANCE_PLAN 0.6.3 · TEST_PLAN 0.7.30. 다음 = 단계 2: 사용자 1차 세션(zip `3f90687`) · P7-M M4 1차(조용한 기계 — 전후 A/B는 `3f90687` 대 `437af16` 맥 벤치 빌드).
- 2026-12-20 RD-LOW 1차 회수 · 판정(D-147 — PT-01 MET · PT-03 판정 불가 · PT-04 NOT_MET 기준선 · PT-06 COMPLETE) · 근사 기준 기기(D-148). 사용자: 2차 회차 · Windows soak · compat 생략(D-149) → 단계 4 = P7-M 2차(맥)만. 단계 3 나머지 = 대리 점검 한 바퀴 · 0.3.3 · 태그(새 벤치 zip 없음).
- 2026-12-21 단계 3 끝 — P7-I2 병합(대리 점검 한 바퀴 · Core 0.3.3) · 태그 `core-v0.3.3`(D-150). 다음 = 단계 4 P7-M 2차(맥 — 화면 풀림 · 사람 입력 없음 4 ~ 5시간).
- 2026-12-21 단계 4 끝 — P7-M2 병합(맥 2차 1920×1080 · D-151 · D-152). 새 결함 BUG-0098(설정 열기 남은 멈칫) · BUG-0099(허브 위 배움 노트 열기 — 회귀 후보) → 단계 6. 다음 = 단계 5 반박 검토 R-α · R-β.
- 2026-12-21 단계 5 끝(R-α · R-β — D-153 · 사용자 D-154 저사양 2차 그대로 생략) · 단계 6 착수(D-155 — F · P · T2 · FP) · 발자국 번호 지금 모양 + UX-R11 예외(사용자 D-156) · P7-P · P7-T2 병합 · 예산 확정 · BUG-0102(D-157).
- 2026-12-21 P7-P 후속(예산 10행 확정 · D-157 · D-158) · P7-F 병합(Core 0.3.4 · D-159). 남은 것: T2 후속 병합 → main CI → 태그 `core-v0.3.4` → 단계 7 게이트.
- 2026-12-21 main CI 9wp7(D-160) · 태그 `core-v0.3.4` · 단계 7 게이트 1회차 jk34 FAIL(창 전환 — 시험 도구, D-161) → 지킴이 고침 → 2회차 **`20261221T122439Z-0918939-hvvs` PASS** · SCN-06 3회 PASS(`0918939`) · 증거 저장 · 결함 12 검증됨(D-162). 남은 것: PHASE7_REPORT → 사용자 이름 지정 승인.
- 2026-12-22 게이트 뒤 headless CI hnq4(예상된 FAIL 셋뿐) · PHASE7_REPORT 작성 · 초안 검토 결정(D-163 — PT-AB RD-LOW 달성(근사) · CI 한도 Phase 8). 남은 것: 사용자 이름 지정 승인.
- 2026-12-22 **사용자 승인**(D-164 — 보고서 11절 14가지 모두 · PT-05 0.3.4 재측정 안 함) → Phase 7 끝 · Phase 8 착수.
