# Phase 7 메모 — P7-R 해상도 · 순회 시험 (REQ-TEST-026 · BUG-0058) (작업자 메모, 정본 아님)

> 지시: Queen → P7-R(2026-12-20 — 브리프 `PHASE7_STEP1_BRIEF.md` 3.7절, 단계 1b). 기준 커밋 `5113ba00`(`git merge-base --is-ancestor` 참 — 확인함).
> 읽은 것: 브리프 2 · 3.7 · 4절(+ `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE6_STEP1_BRIEF.md` 2절) · TEST_PLAN UX-A08 · UX-A03 · IT-LO-06 · IT-LO-08 행 · 4.1절 · 5.6절 · 6.2절 REQ-TEST-026 행 ·
> PERFORMANCE_PLAN 9절 · UI_UX_SPEC 4.5절 · 11.2절 UX-A03 · UX-A08 · `PHASE7_PLAN.md` · `PHASE7_SURVEY_TESTS.md` E-4 · F-1 · D절 · `PHASE7_NOTES_O2.md` ·
> `docs/quality/defects/INDEX.md` 1절 · BUG-0058 줄 · `PHASE5_REPORT.md` 4.5절 · `PHASE6_NOTES_CS.md` N-CS-09 · `tools/ci/check_required_tests.py` R2 · R3 · R5.
> 화면 = 잠김(`CGSSessionScreenIsLocked` = Yes — 2026-12-20 01:33 · 02:12 다시 확인) → 창 시험은 **창 실행 대기**(아래 4절). 주 모니터 = 1920×1080 하나 → 창 게이트(`run_windowed_gate.sh`)는 돌리지 않음(지시).

## 1. 진행 표

| # | 할 일 | 상태 | 근거 |
|---|---|---|---|
| 0 | 시작 확인 · import | 끝 — 기준 커밋 조상 참 · `--import` exit 0 · 다른 Godot 0 | — |
| 1 | UX-A08 §9 15해상도 · 중복 제거 · 월드 진행 줄 · 시간 한도 | 끝 — **논리 화면 23 / 뺀 22**(2절) · 한도 1,500 → **1,600 s**(3절) · **제품 결함 때문에 실패**(6절 — 시험이 맞게 실패) | 실행 3회(1 · 2 = 강제 종료, 3 = 끝까지) |
| 2 | UX-A03 §9 15 + 전체 화면 두 크기 | 코드 끝 · C2 통과 · **창 실행 대기**(4절) | 창 한 번 시도 = 0 프레임 |
| 3 | IT-LO-06 · 08 화면 표 부분까지 · 낡은 주석 | 코드 끝 · C2 통과 · **창 실행 대기**(4절) | 같음 |
| 4 | BUG-0058 보상 모달 Backspace 시험 | 끝 — headless 통과 · 변이에서 실패(5절) · R5 밖(5절) | `test_character_status_keys` 4/4 |
| 6 | (Queen D-140) BUG-0096 고침 — 회귀 시험 먼저 · 고침 · 결함 파일 수정됨 · UX-A08 문제 0 · 놀이 길 확인 | 끝 — 10절 | 회귀 시험 옛 코드 실패 · 고친 코드 통과 |
| 5 | 끝 CI · R1 · R2 · 추출기 | 끝 — 고치기 전 CI `qg62` FAIL 5(예상 3 + UX-A08 결함 실패) → **고친 뒤 CI `sbc9` FAIL 3 = 예상한 셋뿐** · R1 · R2 exit 0 · 추출 665 | 9절 |

## 2. UX-A08 — §9 15해상도 × UI 배율 3 = 45 → 같은 논리 화면 빼고 23

- 논리 크기 = UIManager와 같은 식(`logical_size` — 배율 = max(자동, 수동), D-036). 같다 = 논리 가로 · 세로(0.01 px로 반올림) **와** 실제 UI 배율(0.001)이 모두 같다.
  처음 나온 조합이 대표다(§9 표 순서 · 배율 auto → 1.25 → 1.5). 결과 줄 `UX_A08_LOGICAL` · `UX_A08_LOGICAL_RUN` · `UX_A08_LOGICAL_SKIP <뺀 것> = <대표>`.
- 돈 23(창@배율 → 논리): 1280×720@auto → 1280×720 · 1366×768@auto → 1366×768 · 1366×768@1.5 → 1280.62×720 · 1600×900@auto → 1600×900 ·
  1600×900@1.25 → 1536×864 · 1920×1080@auto → 1920×1080 · 1280×800@auto → 1280×800 · 1440×900@auto → 1440×900 · 1920×1200@auto → 1920×1200 ·
  1920×1200@1.25 → 1536×960 · 2560×1080@auto · @1.25 · @1.5 → 2560×1080 · 2048×864 · 1706.67×720 · 3440×1440@auto · @1.25 · @1.5 → 2580×1080 · 2064×864 · 1720×720 ·
  3840×1080@auto · @1.25 · @1.5 → 3840×1080 · 3072×864 · 2560×720 · 1600×1200@auto · @1.25 · @1.5 → 1600×1200 · 1536×1152 · 1280×960 · 1280×1024@auto → 1280×1024.
- 뺀 22(= 대표): 1280×720@1.25 · @1.5 · 1600×900@1.5 · 1920×1080@1.5 · 2560×1440@1.5 · 3840×2160@1.5 = 1280×720@auto / 1366×768@1.25 = 1366×768@auto /
  1920×1080@1.25 · 2560×1440@1.25 · 3840×2160@1.25 = 1600×900@1.25 / 2560×1440@auto · 3840×2160@auto = 1920×1080@auto / 1280×800@1.25 · @1.5 · 1440×900@1.5 ·
  1920×1200@1.5 · 2560×1600@1.5 = 1280×800@auto / 1440×900@1.25 = 1440×900@auto / 2560×1600@auto = 1920×1200@auto / 2560×1600@1.25 = 1920×1200@1.25 /
  1280×1024@1.25 · @1.5 = 1280×1024@auto. (TEST_PLAN 예 2560×1440 · 3840×2160 = 1920×1080과 맞다.)
- 예전 C-11 창 7 × 배율 3(21조합, 중복 제거 없음)의 논리 화면 14개는 23 안에 모두 있다 — 판정 범위가 줄지 않음. 새로 생긴 논리 화면 9:
  1600×900 · 1440×900 · 3840×1080 · 3072×864 · 2560×720 · 1600×1200 · 1536×1152 · 1280×960 · 1280×1024(1536×864는 C-11의 1920×1080@1.25와 같다).
- 고정 시험 `test_logical_matrix_keeps_every_distinct_screen_once`(셸 없음): 45 = 돈 + 뺀 · 돈 논리 화면은 서로 다름 · 따로 센 45개 논리 화면 집합 = 돈 집합 ·
  뺀 것의 대표가 돈 쪽에 있고 논리 크기 · 배율이 같음 · C-11 14개 유지 · TEST_PLAN 예 · 1366×768@1.5(0.62 px 차이)는 남음 · 23개.
- `WINDOWS`(C-11 7)와 `run_matrix`는 그대로 남겼다 — 내 것 아닌 시험 8개(`test_puzzle_header_fit` 등)가 `Layout.WINDOWS` · `run_matrix`를 쓴다. 몸통은 새 `run_combos`로 옮겼고
  `run_matrix`는 예전과 같은 조합을 만들어 넘긴다(순서 · 문제 줄 머리 꼴 같음). 견본 8×8(계획 ID 없는 보조)도 같은 23 조합.
- 월드 진행 줄 `UX_A08_PROGRESS begin|end world=<id> (i/n) stages= done= visits= at=<UTC>Z elapsed_s= world_s=` — 조사 E-4 ② 시간 튐 구간 가리기용(판정 아님).

## 3. 시간 · 한도

| 실행(같은 기계 · 부하 평균 1.9 ~ 3.3) | 결과 | UX-A08 소요 |
|---|---|---|
| 기준 커밋 그대로(C-11 21조합) `a08_base` | PASSED | **320.2 s** |
| P7-R 실행 1 · 2(감시 없음) | 둘 다 W2 robo_factory 들어가자마자 **강제 종료**(exit 134 — 6절) | W1 80.1 · 82.2 s까지 |
| P7-R 실행 3(감시 있음, 23조합 · 방문 48,576 · 미션 다시 보기 528) | FAILED — 문제 4줄 = 모두 6절 결함 | **301.9 s**(W1 79.7 · W2 69.2 · W3 69.6 · W4 83.1 s) |

- 23조합이 예전 21조합과 거의 같아서 시간도 비슷하다(예전에도 중복을 빼지 않고 21조합을 돌았다).
- **UX-A08 `timeout` 1,500,000 → 1,600,000 ms**: 실측 301.9 s × 5 = 1,510 s → 100 s 단위 올림(TEST_PLAN §4.1 실측 × 5 · 앞선 반올림 꼴). 끝 CI C6 표본이 나오면 9절에 함께 적는다.
  C6 · PR 단계 한도(15,000 · 16,100 s)는 바꿀 까닭이 없다(UX-A08 시간이 줄었다). **끝 CI C6 표본 = 303.0 s**(run `qg62`) → 두 표본 최대 303.0 × 5 = 1,515 → 1,600 s 그대로.
- UX-A03 `timeout` 1,800,000 → **임시 3,000,000 ms**(창 실측 못 함): P6 게이트 run `yarq` UX-A03 357.2 s × 조합 306/126 ≈ 870 s(+ 둘째 셸 · 전체 화면 전환) 추정.
  첫 창 실측 뒤 × 5로 다시 정해야 한다(변경 요청 CR-R-2). IT-LO-06 · 08은 timeout 인수 없음(GdUnit 기본 300 s) — yarq 19.9 · 37.6 s → 화면 표 부분이 붙어 약 2 ~ 2.5배 추정.

## 4. UX-A03 · IT-LO-06 · IT-LO-08 (창 — `tests/ui/`)

- **UX-A03**(`test_puzzle_layout_windowed.gd`): ① 셸 하나로 순회 두 부분 × §9 창 15(`Layout.MATRIX_WINDOWS` — 중복 제거 없음) ② 그 셸을 닫고 새 셸(같은 새 저장 →
  같은 멈춤)로 **전체 화면에 한 번 들어간 채** 순회 × 1280×720 · 1920×1080. 멈춤마다 (15 + 2) × 배율 3 × 글자 2 × 언어 3 = **306** 조합(예전 126).
  - 창 크기: 모니터에 들어가면 실제 창, 아니면 같은 비율로 줄인 창 + `window_size_override`(예전 꼴 그대로 — `static set_window`로 꺼내 IT-LO-08도 쓴다). 들어간다 판정 뒤
    실제 창이 목표와 다르면(창 관리자가 깎음) 덮어쓰기로 바꾼다. 결과 줄 `UX_A03_WINDOWS`(real · scaled · fs_real · fs_scaled).
  - 전체 화면: 제품 `GodotPlatformAdapter.apply_display`와 같은 `DisplayServer.window_set_mode(FULLSCREEN)` → 모드가 바뀌고 크기가 600 ms 그대로일 때까지(상한 15 s).
    전체 화면 창 = 모니터 크기 → 목표와 같으면 덮어쓰기 없음(`fs_real`), 다르면 덮어쓰기(`fs_scaled`). 들어가지 못하면 문제 줄.
  - 조합마다 **창 조건 확인**: 보이는 사각형 크기 = 그 목표의 논리 크기(0.5 %) — 아니면 "창 조건 어긋남" 문제 줄(예전 "매 측정마다 실제 창 크기를 확인" 꼴).
  - 두 순회 모두 열지 못한 상태 0 · 화면 표 전부 · W1 흐름 전부 · 퍼즐 상태 · 건너뛴 것 = `coding_editor:default` 하나 · 두 순회가 같은 멈춤 · 멈춤마다 306.
  - 진행 줄 `UX_A03_PROGRESS`. 퍼즐 멈춤에는 6절 감시(`Layout.watch_band_storm`)를 건다 — 창 게이트가 결함으로 통째로 죽지 않게.
- **IT-LO-06**(키 모양 문자열 ko · en) · **IT-LO-08**(xx 기하 두 창): `tour.walk(sh, at_stop)` — **두 부분**(UX-A03이 도는 같은 표). 세션 없는 퍼즐 화면 하나만 건너뜀.
  확인 = 열지 못한 상태 0 · W1 흐름 전부 · **화면 표 전부(`not_visited()` 0 — 새로 더함)** · 건너뛴 것 하나 · 센 수(06 = 2 × (P1 15 + 멈춤 − 1), 08 = 2 × (멈춤 − 1)).
  IT-LO-08 창 바꾸기 = `Windowed.set_window`(1920×1080이 모니터보다 크면 줄인 창 + 덮어쓰기 — 1920×1080 모니터에서도 돈다), 결과 줄 `IT_LO_08_WINDOWS` · `IT_LO_08_STOPS`.
  낡은 주석(머리 15행 "P6 몫 … 화면 19종의 나머지" · 199행 "화면 19종의 나머지는 P6")과 두 시험 설명을 고쳤다.
- **실행**: 화면 잠김 → `run_tests.sh --windowed --add tests/ui/test_shell_windowed.gd`(IT-LO-06만) = `창 실행 대기 — the window cannot draw 30 frames … frames drawn 0`
  (WindowDrawGuard, 0.6 s). **창 시험 셋 모두 실행하지 않음 = 통과 아님.** 파싱은 C2(`check_scripts.gd` — 750 파일 errors 0)로만 확인.
- 화면이 풀리면(1920×1080 모니터) 실제 창으로 재는 것 = 1280×720 · 1366×768 · 1600×900 · 1280×800 · 1440×900(창) + 전체 화면 1920×1080(`fs_real`).
  나머지 10 창 + 전체 화면 1280×720은 줄인 창 + 덮어쓰기 — **큰 모니터 필요 — 게이트에서 확인**(2560×1440 게이트 모니터에서는 2560×1440 이하가 실제 창).

## 5. BUG-0058 — 보상 모달에서 Backspace

- 시험 `test_backspace_does_not_close_the_reward_modal`(`tests/integration/ui/test_character_status_keys.gd`, `## @test-id BUG-0058`): 실제 P4Shell W1 s01 기준 해답 실행 →
  맨 위 `reward`(모달 표 `UIManager.MODALS`에 있음 확인) · 애니메이션 끝 → **Backspace**: 맨 위 그대로 `reward` · 흐름 RESULT · 마지막 보상 같은 것 · 같은 화면 노드 →
  **Esc**: 보상 닫힘(맨 위 `coding_editor`, 흐름 PUZZLE — T9). headless 통과(2.3 s, 묶음 4/4).
- 변이: `ui_manager.gd` `_on_action`의 모달 Backspace 버림 두 줄을 지우고 실행 → 이 시험이 **첫 단언에서 실패**("Backspace closed the reward like Esc (BUG-0058)") +
  기존 `test_backspace_is_not_back_on_a_modal_…`도 실패. 되돌림(`git checkout`) 확인.
- **R5에 안 걸린다(확인)**: `check_required_tests.py` R5는 `docs/quality/defects/BUG-NNNN.md` **파일**만 읽는다(상태 수정됨 · 검증됨 · 닫힘). BUG-0058은 INDEX 줄만 있고
  파일이 없다(INDEX 1절 "옛 결함 = INDEX 줄만") → R5 목록에 없다. 대신 계획 밖 BUG 태그라 R2(접두어 `BUG-` 허용)를 지나고 R3에서 headless XML 통과를 본다(9절 CI로 확인).

## 6. 제품 결함 BUG-0096(Queen D-140 — 상(추정)) — 편집기 ◀ ▶ 띠가 한 프레임에 끝없이 번갈아 켜져 엔진이 죽음 → **10절에서 고침**

- **증상**: `Failed method: CanvasItem::_redraw_callback. Message queue out of memory … Try increasing 'memory/limits/message_queue/max_size_mb'` →
  `handle_crash: Program crashed with signal 11`(exit 134). UX-A08이 W2 robo_factory 첫 스테이지 전후에서 두 번 연속 죽음(실행 1 · 2). 그 suite · 뒤 suite가 결과 없이 사라진다.
- **곳**: `presentation/editor/program_area_view.gd` — `_queue_hscroll`(174 · 175행 `_content.minimum_size_changed` · `_scroll.resized`에 연결) → 지연 `_update_hscroll` →
  `needs_hscroll()` = 내용 최소 가로 > `_scroll.size.x` − (세로 막대가 보이면 그 폭). 띠가 켜지면/꺼지면 넘김 칸 높이가 바뀌고 → 다시 `_queue_hscroll`.
- **원인(추정 — 관찰 값으로)**: `_update_hscroll`이 ScrollContainer가 다시 정렬하기 **전** 크기 · 세로 막대 상태를 읽는다. 내용 최소 가로가 (칸 폭 − 세로 막대 폭)과 칸 폭 사이이고
  (376 < **389** < 400) 내용 높이가 띠 켬 · 끔 두 칸 높이 사이면(672 < **712** < 748) 매번 반대쪽 낡은 상태를 보고 띠를 뒤집는다 → 지연 호출이 같은 큐 비우기 안에서 끝없이 쌓임.
  605행 주석("번갈아 켜지지 않는다")의 가정이 이 낡은 읽기 때문에 깨진다. 잡을 때 값: `scroll=(400, 672) v_bar=false content_min=(389, 712)`.
- **최소 재현**(headless, 화면 노드 크기 = 논리 화면 — 델타 줄이기로 15걸음 → 5걸음): `robo_factory.s02` 퍼즐 화면 · ko 1280×1024 성공 상태 → en으로 · 1280×960 성공 상태 →
  1280×1024 준비 상태 → 죽음. 사람 말로: 영어 · W2 s02 · 창 1600×1200 UI 배율 150 %(논리 1280×960)에서 1280×1024 창(논리 1280×1024)으로 바꿀 때.
- **UX-A08 전체에서 4곳**(실행 3, 모두 `ready` 상태 — 앞 조합에서 크기가 바뀐 직후):
  `robo_factory.s02@1280x1024@auto/en/normal` · `robo_factory.s04@1280x1024@auto/en/normal`(위와 같은 값) ·
  `robo_factory.s09@1600x1200@auto/xx/normal`(scroll (554, 848) · content_min (531, 918)) · `mystery_forest.s07@1280x1024@auto/en/normal`(content_min (390, 688)).
  W1 · W4와 견본 8×8은 0(한 프레임 최대 1번). 1600×1200 · 1280×1024는 예전 C-11 창 7에 없던 해상도라 지금까지 안 보였다.
- 스크린샷 없음(headless 더미 렌더러 · 화면 잠김). 로그 `build/scratch/R/a08_run2.log`(죽음) · `diag10.log`(신호 세기) · `a08_run3.log`(4곳) — 커밋 안 함.
- **시험 쪽 처리(느슨하게 하지 않음)**: `Layout.watch_band_storm`(시험 코드)이 띠 `visibility_changed`를 세어 **한 프레임 32번**(정상 0 ~ 2)이면 **실패 줄**을 남기고
  그 화면의 띠 갱신 연결 두 개만 끊어 죽음을 막는다(띠를 고치지 않는다 — 실패 줄이 남아 UX-A08은 실패). 결함이 고쳐지면 번갈아 켜짐이 없어 아무것도 안 한다.
  → **UX-A08은 이 결함 때문에 FAILED**(문제 4줄 = 위 4곳, 다른 문제 0). 감시 없이 돌리면 죽음(실행 1 · 2 · 진단 `diag4` · `diag7`) · 감시가 있으면 같은 곳에서 실패 줄(`diag12`) 확인.

## 7. 판별력 확인 (일부러 틀린 조건)

| 변이(임시 — 되돌림 확인) | 결과 |
|---|---|
| `logical_matrix` 같음 열쇠에서 논리 세로를 뺌(다른 화면이 합쳐짐) | `test_logical_matrix_keeps_every_distinct_screen_once` FAILED |
| `run_combos` 화면 노드 가로를 논리 화면의 절반으로(넘치는 배치) | 견본 8×8 FAILED(문제 1,130줄) |
| 감시 없이 결함 조건 | 강제 종료(위) / 감시 있음 = 실패 줄 1 · 정상 화면은 0(견본 최대 1번/프레임) |
| `ui_manager.gd` 모달 Backspace 버림 두 줄 지움 | BUG-0058 시험 FAILED(첫 단언) |
| 창 시험 셋 | 창 실행 대기 — 변이 못 함(화면이 풀리면: 넘치는 노드를 넣어 UX-A03 실패 확인 예정) |

## 8. 변경 요청 (정본 · 남의 파일 — 내가 고치지 않음)

- **CR-R-1 (TEST_PLAN UX-A08 행 또는 §4.1 기록)**: UX-A08 시험 한도 1,500 → **1,600 s**(P7-R 실측 301.9 s × 5 = 1,510). 단계 한도(C6 · PR)는 그대로.
- **CR-R-2 (TEST_PLAN §4.1 W1 3,500 s · `ci_pipeline.py` `TIMEOUTS["W1"]`)**: UX-A03 조합 126 → 306 · IT-LO-06 · 08 화면 표 부분 → W1 소요가 늘어난다(추정 684 → 약 1,200 ~ 1,400 s,
  한도 안). 첫 창 게이트 실측 뒤 × 5로 W1 한도와 UX-A03 시험 인수(지금 임시 3,000 s)를 함께 다시 정해 주세요. 지금 기계(1920×1080)는 게이트 조건이 아니라 못 잰다.
- **CR-R-3 (TEST_PLAN UX-A03 행 · REQ-TEST-026 줄 — 뜻 확인)**: "전체 화면 두 크기" = 전체 화면 모드에 한 번 들어간 뒤 모니터 크기와 다른 크기는 `window_size_override`로 논리 크기를 맞춘다
  (게이트 모니터 2560×1440에서는 두 크기 모두 덮어쓰기). 이렇게 읽어도 되는지 Queen 확인 · 정본 한 줄.
- **CR-R-4 (Queen 결정)**: 6절 결함 때문에 UX-A08(필수)이 실패한다 — 결함을 고칠 때까지 이 가지를 붙잡을지 · 실패를 안고 합칠지. 고치는 쪽(편집기 소유자)에 넘길 값은 6절.
  → **Queen D-140**: 실패째 병합하지 않음 · P7-R이 같은 가지에서 고침(10절). CR-R-1 · CR-R-3 받음, CR-R-2는 창 게이트 실측 뒤.
- **CR-R-5 (INDEX — 내 것 아님)**: `docs/quality/defects/INDEX.md` BUG-0096 줄 상태 `분석됨` → `수정됨` · 4절 셈(열린 '상' 1 → 0 자동 몫)을 결함 파일과 맞춰 주세요.

## 9. 실행 · 끝 확인

| 명령 | 결과 |
|---|---|
| headless 빠른 묶음(무거운 두 시험 뺌) | 7 testcase PASSED(논리 매트릭스 고정 시험 포함) |
| UX-A08 기준 커밋 / P7-R 실행 1 · 2 · 3 | 3절 표 |
| `test_character_status_keys.gd` | 4/4 PASSED · 변이 실패 확인(5절) |
| C2 `check_scripts.gd` | `CHECK files=750 errors=0` |
| 창 시도 IT-LO-06 | 창 실행 대기(0 프레임) |
| 끝 CI `run_ci.sh --phase 7`(커밋 `b7f0418` · 깨끗한 트리 · run `20261219T171503Z-b7f0418-qg62`) | `CI_VERDICT RESULT: FAIL failed_checks=5` — 예상한 셋: **PR1** `not_run` · **R3** not_executed 10(창 ID — BUG-0064 · ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01 · 02 · 03 · UX-A03 · UX-A09) · **R5** `BUG-0064(windowed)`. 예상 밖 둘 + 하나: **V2**(C6 exit 100) · **V5**(실패 1) · **R3 failed = [UX-A08]** — 모두 6절 결함 때문(`UX_A08_BAND_STORM trips=4`, 다른 문제 0). C6 3,014.3 s · testcase 1,936 · 실패 1 · R1 required 664 missing 0 · R2 0 · R4 665. BUG-0058 시험 headless 통과(2.3 s — R3에 안 걸림, R5 목록에 없음 = 5절 확인). UX-A08 303.0 s · 견본 6.6 s |
| **BUG-0096 고친 뒤 끝 CI** `run_ci.sh --phase 7`(커밋 `66bd8db` · 깨끗한 트리 · run `20261219T182607Z-66bd8db-sbc9`) | `CI_VERDICT RESULT: FAIL failed_checks=3` = **예상한 셋뿐**: PR1 `not_run` · R3 not_executed 10(창 ID — failed 0) · R5 `BUG-0064(windowed)`. V2 · V5 통과(C6 exit 0 · 3,005.3 s · testcase 1,938 · 실패 0). R5 `BUG-0096` ok · BUG-0058 headless 통과. UX-A08 296.0 s(`trips=0` · 최대 2번/프레임) · 회귀 시험 0.8 s · 보조 0.5 s. CU1 통과 |
| R1 · R2 · 추출기(마지막 메모 내용 위) | R1 exit 0 `R1 ALL PASS`(checks 192) · R2 exit 0(출력 폴더 되돌림) · `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |

## 10. BUG-0096 고침 (Queen D-140 — `git merge main`으로 결함 파일 받음, main `4b6fe9b7`)

- **순서**: ① 판단 횟수 셈만 더함(`hscroll_update_count()` — 동작 같음) ② 회귀 시험을 써서 **옛 판단에서 실패 확인** ③ 고침 ④ 같은 시험 통과 · 옛 판단으로 되돌려 다시 실패 확인.
- **회귀 시험** `tests/integration/ui/test_p7_r_hscroll_band.gd`(새 파일 · `.uid` 함께):
  - `test_scroll_band_settles_in_the_two_state_zone`(`## @test-id BUG-0096`): ① 최소 재현 5걸음 ② **새 셸 · 새 화면**에서 값 조건을 직접 — en 준비 · 칸 폭 400 · 막대 24 · 내용 389 × 712(앞조건 376 < 389 < 400 확인, 아니면 실패),
    띠 끈 칸 높이 − 내용 높이 = 2 · 38 · 74 px를 띠 켬 시작(칸 높이 = 내용 − 40) · 끔 시작(내용 + 200) 양쪽에서 한 번에 옮김. 걸음마다 한 프레임 판단 ≤ 4 · 감시 0 · 마지막 4프레임 띠 그대로 ·
    띠 값 = 규칙 · 끄면 내용 ≤ 보이는 폭 · 켜면 ▶로 끝까지(◀ ▶ 흐림도 줄로 남김) · 화면 살아 있음.
  - 보조(태그 없음) `test_adding_and_removing_blocks_alone_keeps_the_band_still`: 창 en 1280×1024 그대로 블록 더하기(팔레트 누름과 같은 `tap_target` + `insert_node`) · 지우기 · ↶ · ↷ × 3바퀴.
- **옛 판단(되돌림)에서**: ① en 1280×960 성공 = 띠 끔 + 세로 막대 → **내용 마지막 13 px가 막대 밑에 가림**(낡은 값으로 한 번 판단한 둘째 모습) · en 1280×1024 준비 = 한 프레임 판단 32 · 감시 걸림.
  ② 따로 새 화면에서도 margin 2 · 띠 켬 시작에서 감시 걸림 + 띠 켬 시작 상태가 "띠 끔 + 막대 + 가림"으로 남음. 보조 = 시작 프로그램(블록 1)으로 돌아올 때 띠가 켜진 채 남아 실패(죽지는 않음).
- **원인(확인)**: `needs_hscroll()`이 넘김 칸의 지금 크기 · 세로 막대 보임을 읽음 → 띠를 켜고 끈 뒤 칸이 다시 정렬되기 전이면 낡음. 그 자리(위 앞조건 + 내용 높이가 띠 켬 · 끔 두 칸 높이 사이)에서는
  켬 · 끔 두 상태가 다 스스로 맞아(옛 605행 주석의 가정이 틀림) 낡은 값이 매번 반대쪽을 보게 했고, 뒤집을 때마다 칸 `resized` → 지연 판단이 같은 큐 비우기 안에 다시 들어감.
- **고침**(`presentation/editor/program_area_view.gd`): `needs_hscroll()` = 띠를 **끈** 칸으로 판단 — 칸 폭 = 열 폭(− 칸 판 여백) · 띠 끈 칸 높이 = 열 높이 − 보이는 다른 칸 최소 높이 − 간격(새 `_scroll_h_without_band()`) ·
  세로 막대 = 내용 높이 > 그 높이 · 켬 = 내용 가로 > 칸 폭 또는 (막대 있음 · 내용 가로 > 칸 폭 − 막대 폭). 띠 상태 · 칸의 지금 크기를 입력으로 쓰지 않아 같은 입력에 판단은 하나 → 띠가 바뀐 뒤 한 번 더 불려도 같은 답.
  두 상태 자리에서는 끈 쪽(막대 없이 내용이 다 보임). 605행 주석을 실제(두 상태가 있음 · 그래서 끈 칸으로 판단)로 고침. 다른 편집기 파일은 고치지 않음.
- **고친 뒤**: 회귀 시험 통과 — 걸음마다 한 프레임 판단 최대 2 · 뒤집힘 최대 1 · 띠 켬 상태에서 ▶가 13 px 끝까지(◀ 흐림 → 풀림, ▶ 끝에서 흐림 — 막대 h는 감춰져도 max 389 · page 376이라 ◀ ▶가 그 13 px를 맡음).
  보조: 블록 줄 하나 = +76 px(712 → 788 → 864 → 940)라 시작 프로그램으로 돌아올 때 자리(672 ~ 748)를 지나고, 띠는 규칙대로 켬 → 끔.
- **놀이 길 확인(결함 파일 "추정 — 확인 필요")**: 창을 그대로 두고 블록 더하기 · 빼기만으로 **그 자리에 들어간다**(위). 그 한 경우의 옛 코드는 죽지 않았고 이력에 따라 띠가 켜진 채 남았다 —
  죽음은 넘김 칸 크기가 바뀌는 순간(창 · 배율 바꿈)에 낡은 크기를 읽을 때. 변수 띠 접기 · 따라 넣기 띠(칸 높이를 바꾸는 다른 놀이 동작)는 시험하지 않음.
- **UX-A08 전체**(고친 코드): `test_puzzle_board_not_covered` **PASSED** 299.9 s — 23 논리 화면 · 44 스테이지 · 방문 48,576 · 미션 528, 문제 0 · `UX_A08_BAND_STORM max_toggles_per_frame=2 trips=0`.
  견본 8×8 PASSED(최대 1) · `test_puzzle_layout.gd` 9/9. 감시는 남김 — 한 번이라도 걸리면 실패 줄(6절 처리 그대로).
- **키 길 · 포커스 · 읽어 주기 · 고대비**: 띠 보임 판단만 바꿨다. `test_p6_ed_editor.gd`(◀ ▶ Tab 정지점 · Enter로 넘김 · 포커스 유지) · `test_accessibility_p6.gd` · `test_read_aloud.gd` ·
  `tests/unit/presentation/editor_blocks/`(편집기 단위) 합 58 testcase 0 실패.
- 결함 파일 `BUG-0096.md` = `수정됨`(원인 · 수정 · 회귀 · 재검증 칸) — 고침과 같은 커밋. INDEX 줄은 CR-R-5.
