# Phase 4 단계 2 — P4-D 도구 · 자동 대리 점검 · 착수 묶음 메모

> 작업자 P4-D(2b 묶음, 계획 ID 0). 지시문 = `PHASE4_STEP2_BRIEF.md` §4.3. 기준 커밋 `f19263e`(ancestor 확인 OK), 브랜치 `p4-d`.
> 이 메모는 단계마다 바로 고친다(사용량 한도로 끊겨도 이어받을 수 있게).

## 1. 진행 표

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| ① | CR-J2-1 글자 수 대조 시험 지움 → 사본 상수 지움(이 순서, 커밋 둘) | 끝 | `06d7401` · `fe3244a` |
| ② | CR-J2-2 `ui_check` — 넘겨 볼 수 없는 영역에 다 가려진 누를 것 = 실패 · J01 재현 견본 · 소비자 2 · UI_UX_SPEC §11.2 | 끝(창 소비자 = 결함 대기 D-Q1) | `ce44806` · `81f2450` |
| ③ | CR-J2-4 벤치 요약 실행별 10 ms 넘는 프레임 수·%·몰림 간격 + 시험 | 끝 | `aa21727` |
| ④ | 창 그리기 지킴이 `tests/support/window_draw_guard.gd` + tests/ui 7개(14 시험) + 고장 시험 | 끝(잠긴 화면에서만 확인 — 풀린 화면 창 실행 대기) | `81f2450` |
| ⑤ | AUTO-P4-01 틀(실제 입력 GUI 대본 봇) + 검출기 5종 + 고장 시험 | 끝(대본 = 지금 화면 `p3_shell` — W1 전체 대본은 단계 4 P4-I) | `400de5d` |
| ⑥ | AUTO-UXH 검출기(H02·H05·H07·H10·H13) + 고장 시험 + 지금 화면 첫 실행 | 끝 | `c88a994` |
| ⑦ | W2 화면 순회·기준 그림(ui_tour W2 · ui_w2.sh · ui_baseline.gd) + CI 선택 단계 `--w2` | 끝(기준 그림은 커밋하지 않음 — D-Q2) | `bfe88f5` |
| ⑧ | `tools/performance/judge_perf.py pt01` + 시험 | 끝(입력 = BENCH-05 결과 계약 — 실행기는 P4-I) | `dfb4482` |
| ⑨ | (여유) `check_required_tests.py --evidence` | 못 함(시간 — 소유도 tools/ci 두 파일 밖) | |

## 2. 정본과 다르게 한 곳 (N-Dnn)

- **N-D01** (② 창 소비자) 새 규칙의 첫 창 실행(`tests/ui/test_puzzle_layout_windowed.gd`, 잠긴 화면 — 배치 계산은 그리기와 무관)이 **의사 로케일 xx에서만** 프로그램 영역 머리줄 ↷(`BlockEditor/Columns/ProgramAreaView/Column/Header/Redo`)가 영역 밖으로 다 밀리는 것을 찾았다 — 208줄 = Compact 3창(1280×720·1280×800·1366×768) × 배율 3 × 글자 2 × 8상태 + 1920 창 2 × 배율 1.25·1.5 × 글자 2 × 8상태. ko·en은 모두 들어간다(headless UX-A01 머리줄 단언·새 규칙 통과). 블록 수 칩 글이 xx에서 길어져 머리줄을 넓힌 것(K-D1과 같은 꼴, 원인 = 칩 폭). 제품 화면(`presentation/editor/**`)은 내 소유 밖이고 D-059 ①(xx × Compact 제어 바 예외)을 머리줄로 넓힐지는 Queen 몫이라 **P3 K-D1·K-Q2와 같은 "결함 대기" 방식**으로 그 경로 + xx + "넘겨 볼 수 없음" 줄만 실패 대신 보고 줄(표준 출력 "결함 대기" 개수 줄)로 센다(통과로 세지 않음 — 결정 요청 D-Q1). ko·en의 같은 줄은 그대로 실패(시험이 스스로 확인).
- **N-D02** (④) 지킴이의 판정 기준 = `window_can_draw()` 하나(지시문 그대로). 실제로 그린 프레임 수는 이유 줄에만 적는다 — 잠긴 화면에서 그 값이 참이던 때(D-068)처럼 기하만 재는 시험이 돌 수 있게. 단 오늘 잠긴 화면에서는 되살린 뒤에도 `window_can_draw()=false`라 14개 모두 "창 실행 대기"로 15 s 안에 끝났다(전에는 UX-A03이 같은 이유로 이미 실패 — 지킴이 전 실행에서 확인).
- **N-D04** (⑤ AUTO-P4-01 위치·꼴) 지시문의 "auto_playcheck 재사용"은 기록기(`pc_log.gd`)·진입 꼴(`playcheck_main.gd`처럼 실제 메인 씬 + 점검 노드)을 재사용했고, 입력은 지시대로 `Viewport.push_input`(SCN-03 길 — P2 봇의 `Input.parse_input_event`가 아님). 탐험 허브 물리 봇(`pc_core`)은 GUI 대본에 맞지 않아 새 파일 `p4_flow.gd`(몸통)·`p4_plans.gd`(대본)·`p4_driver.gd`·`p4_main.gd`·`analyze_p4_flow.py`·`run_p4_flow.sh`로 뒀다(tools 계층 — presentation 클래스 이름 없이 Main 공개 메서드를 이름으로 부름, L1 위반 0). 검출기 ① 크래시 고장은 `quit(134)`로 결과 줄 없이 끝내는 것(tools는 `OS.kill`을 못 씀 — R-16), ② 오류 고장은 ConsoleLogSink와 같은 꼴의 `[BoKo ERROR]` 줄을 `push_error`로 넣는 것(BokoLog 경로 자체가 아니라 같은 출력 줄 — 검출기는 줄을 센다), ⑤ 빈 그림 고장은 찍은 그림을 한 색으로 바꾸는 것(창 실행에서만 — headless는 그림이 없어 "판정 안 함").
- **N-D05** (⑥ AUTO-UXH H02) UX-R02 "같은 자리"를 둘로 나눴다: **구역**(왼쪽 위 = 뒤로/일시정지 · 오른쪽 위 = 보조, 위 띠 15 %·옆 25 % — 수치는 제안) 밖 = 실패, **화면끼리 자리 차이**(> 8 px) = 사람 확인 요청 보고 줄(H02 방법이 "스크린샷 나란히 비교" — 사람 몫). 첫 실행: 설정 「← 뒤로」 (48, 48) · 퍼즐 ☰ (12, 4)(Compact 논리 px) — 57 px, 둘 다 왼쪽 위 구역 안 → 보고 줄. H07 문턱 ΔL* 15는 정본 수치가 없어 **제안값**(그보다 가까우면 아이콘 등 다른 표지가 달라야 함). 지금 토큰 성공 `GO_GREEN` · 실패 `OOPS_ORANGE`의 ΔL* = 3.8(회색조로 거의 같음 — UX-R21대로 아이콘·글이 구분해야 함, 실제 표지 대조는 P4-I 실행 몫).
- **N-D06** (⑥ H13) 고대비(`accessibility.high_contrast`)는 설정만 있고 테마가 아직 쓰지 않는다(`theme_options.gd` — P4 화면 작업 몫) → 조합 8개 중 고대비 켬 4개는 지금 화면에서 고대비가 아닌 화면을 잰 것.
- **N-D07** (⑦ W2) 기준 그림(48장 — 지금은 32장: 월드맵·보상이 화면 표에 없어 기다림)은 **커밋하지 않았다**: 단계 3·4에서 화면이 바뀌고(허브·월드맵·보상 새로) 첫 실행 그림은 "사람 확인 대기" 후보라서. 도구는 기준이 없으면 후보를 `<out>/candidates/`에 두고 PASS + 사람 확인 경고(D-Q2). 판정은 "그림 차이 = 자동 실패 아님"(UI_UX_SPEC §11.2) — W2 FAIL은 앱이 끝나지 않음·그림 빠짐·창 크기 다름만. 새 자기 검증 견본 `tests/fixtures/ci_selftest/self_w2_{pass,review,fail,notrun}/`(새 폴더 4 — 기존 견본 손대지 않음, `self_w1_pass` 사본 + W2 단계·로그·mtime).
- **N-D08** (⑧) PT-01 입력 칸 `transitions[]`(world·entry first/return/cross·ms·ok·stale_cached·core_reloads·before/after 메모리)은 §7.2 결과 형식에 **새로 더하는 칸**(BENCH-05 실행기 = 단계 4 P4-I가 쓴다 — 없으면 표식 짝 `world_enter_request` → `hub_interactive`로 시간만, 정확 검사 기록이 없으면 MET라 하지 않음). 예산 3 s는 PERFORMANCE_PLAN §5.8 사본(budgets.json에 전환 예산 칸 없음 — P4-W 소유).
- **N-D09** (CI) `--phase 4` 실행의 R3 `failed`에 P1 ID **PS-T11**(`test_test_directories_exist` — "no suite in tests/module (phase 4)")이 있다. 기준 커밋에서도 `tests/module`에 suite가 0이라 `--phase 4`면 같은 실패(내 변경과 무관 — `BOKO_CI_PHASE` ≥ 4에서 module suite ≥ 1 요구, TEST_PLAN §2.1). P4-C·M·T·K가 `tests/module/`에 suite를 넣으면 풀린다. 지시문 §3 ① "failed = 0"을 이 한 줄 때문에 채우지 못함 — 보고.
- **N-D03** (②) `tests/integration/ui/test_screen_hit_areas.gd`의 머리줄 단언(`header_outside_area`)은 남겼다 — 일반 규칙은 "다 가려짐"만 보고, 머리줄 단언은 "일부라도 밀림"까지 보는 더 엄한 몫.

## 3. 실제로 돌린 명령과 결과

| 때 | 명령 | 결과 |
|---|---|---|
| 시작 | `git merge-base --is-ancestor f19263e HEAD` | 참 |
| ① | GdUnit `tests/unit/tools/test_text_limits.gd` · `tests/integration/ui/test_puzzle_translation_keys.gd`(headless) | 1/1 · 2/2 통과 |
| ② | GdUnit `tests/unit/tools/test_ui_check.gd`(headless) | 10/10 통과(새 2 — J01 재현 견본 포함) |
| ② | GdUnit `tests/integration/ui/test_screen_hit_areas.gd`(headless — UX-A01·A02·A06) | 3/3 통과(새 규칙 실제 화면 문제 0) |
| ② 변이 | `presentation/editor/program_area_view.gd` 임시 변이(Compact 🔒 칩 글 보이게 + 오른쪽 여백 120 — J01 꼴) → UX-A01 | **잡힘**: `1280x720/{ko,en}/coding_editor:running: …/Header/Redo is hidden by …/ProgramAreaView which does not scroll`(+ en Undo) — 되돌린 뒤 `git status` 제품 변화 0 |
| ② 창 | `tests/ui/test_puzzle_layout_windowed.gd`(창, **잠긴 화면 — 참고**) | 새 규칙 208줄(N-D01, 전부 xx) + `window_can_draw` 단언 실패(잠김) |
| ③ | GdUnit `tests/unit/tools/test_summarize_bench.gd` | 7/7 통과(새 1 — 주기적 끊김 견본: p95 < 10인데 수 4 · 4 % · 간격 25, 10.0 ms 경계) |
| ④ | GdUnit `tests/unit/tools/test_window_draw_guard.gd`(headless) | 6/6 통과(고장: 늘 못 그림 → 12프레임에 이유 · 3프레임째 그림 → "" · headless 이유 · 오지 않는 신호 200 ms 상한 · stop) |
| ④ 창 | `tests/ui` 전부(창, **잠긴 화면 — 참고**) | 14/14 "창 실행 대기 — the window cannot draw 30 frames after restoring it …"로 실패, 전체 15 s(300 s 기다림 없음). 풀린 화면 실행 = 창 실행 대기 |
| 문서 | R1 `run_all.py` · R2 `run_all.py` | R1 exit 0(192/192) · R2 exit 0(추적 파일 변화 없음) |
| C2 | `check_scripts.gd` | `CHECK files=467 errors=0` |
| ⑤ | GdUnit `tests/unit/tools/test_auto_p4_01.gd`(headless) | 8/8 통과 53 s — A 판정 함수 4 · B 분석기 2(크래시 2꼴 · 오류 2줄 · stuck/not_found/blank · 걸음 미완 · **고장 넣었는데 안 걸리면 caught=no**) · C 실제 셸 끝에서 끝: 깨끗한 실행 PASS(걸음 10/10 — 메뉴 → 시험 씬 → 견본 퍼즐 → 블록 4 끌기(개수 정확히 0→4) → 실행 → 성공 배너 글 → Esc 일시정지 → 메뉴) · 고장 crash·log_error·stuck·not_found·covered 각각 그 검출기로 FAIL caught=yes |
| ⑤ 창 | `tools/development/auto_playcheck/run_p4_flow.sh`(창 1280×720, **잠긴 화면**이지만 GdUnit 밖 실행이라 그려짐) | 깨끗한 실행 PASS(그림 4장 판정 — 메뉴·시험 씬·퍼즐·일시정지, 그림 열어 확인) · `--fault blank` → blank=1 caught=yes · `--fault covered` → not_found=1 caught=yes |
| ⑥ | GdUnit `tests/unit/tools/test_uxh_check.gd`(headless) | 7/7 통과 3 s — 고장: H02 40 px 이동·구역 밖 2 · H05 반응 없는 행·숨은 노드만 바뀐 행(반응 = 색 조절·직접 그리기는 통과) · H07 같은 밝기+같은/없는 표지 · H10 12종 낱말(보통 낱말 10 통과)·LinkButton·[url]·툴팁 · H13 큰 글자로 밀린 단추. 실제: Core 카탈로그 H10 0 · 셸 화면 순회 240방문(화면 표 + 퍼즐 4상태 × Compact × ko·en × 조합 8) H13 0 · H02 구역 0 · 자리 차이 보고 2줄(N-D05) |
| ⑦ | `tools/development/ui_w2.sh --sizes "1280x720 1920x1080"` 두 번(두 번째는 첫 번째 후보를 기준으로) | 1회 `W2_RESULT: PASS shots=16 expected=16 review=0 candidates=16 waiting=world_map,reward` · 2회 16장 모두 same(차이 비율 최대 0.00008 — 실패 상태 몇 픽셀) = 결정적 |
| ⑦ | `tools/development/ui_w2.sh`(해상도 4, 잠긴 화면 — GdUnit 밖이라 그려짐) | `W2_RESULT: PASS shots=32 expected=32 review=0 candidates=32 waiting=world_map,reward missing=none`(2560×1080도 목표 크기 그대로) · 그림 열어 확인(퍼즐 실패 ko 1280×720 · 설정 en 1920×1080) |
| ⑦ | `python3 -I tools/ci/judge_ci.py --selftest` · GdUnit `test_ci_selftest.gd`·`test_ui_baseline.gd` | `CI_SELFTEST RESULT: PASS cases=41 mismatches=0`(기존 37 판정 그대로 + 새 4) · 21/21 · 4/4 통과 |
| ⑧ | GdUnit `tests/unit/tools/test_judge_perf.gd` | 3/3 통과(RD-LOW 1.8 s MET · 잔존·재로드·ABORTED·짝 끊김 → NOT_MET exact=fail · 3.2 s → NOT_MET budget=over · M4 → REFERENCE_ONLY · 반복 4 → reps=short · 표식 짝만 → REFERENCE_ONLY exact=unknown · 없음 → NO_DATA) |
| C3 | `check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=508` |
| CI 1 | `tools/ci/run_ci.sh --phase 4`(깨끗한 트리 `7d9694f`) | run `20261208T101022Z-7d9694f-y4yk` · `CI_VERDICT RESULT: FAIL failed_checks=12` — 정상 실패(M1~M7·S1 모듈 CLI 없음 · R1 missing 217 = 남의 P4 ID · R3 not_executed 9 = 창 모드 ID) + **내 회귀 1**: `test_playcheck_contract` 완전성 시험이 `p4_flow.gd`의 덕 타이핑 이름 넷(`ui`·`top_screen_id`·`scene_manager`·`is_transitioning`)을 목록 밖으로 잡음 → `0cac976`에서 목록·존재 시험에 더함(2/2 통과) · 그리고 **R3 failed 1 = PS-T11**(N-D09) |
| CI 2 | `tools/ci/run_ci.sh --phase 4`(깨끗한 트리 `0cac976`) | run **`20261208T102108Z-0cac976-l1a4`** · `CI_VERDICT RESULT: FAIL failed_checks=12` = 정상 실패만(M1~M7·S1 · R1 `required=645 missing=217` — 남의 P4 ID · R3 `not_executed=9` 창 모드 ID) + R3 `failed=1` **PS-T11뿐**(N-D09 — 내 회귀 0) · V5 실패 1(같은 PS-T11) · V6·V11 testcase **1095** · L1 `violations=0 files=513` · T1 PASS · V3 `CHECK files=477 errors=0` · PI PASS · R4 656 · G1 깨끗 · C6 810.5 s(1회 590.1 s — 부하 차이, 한도 2,400 s) |

## 4. 변경 요청 (소유 밖)

| # | 대상 | 무엇 | 왜 |
|---|---|---|---|
| CR-D1 | `docs/game-design/UI_UX_SPEC.md` §9.3 L-3 행 · 머리 버전·변경 이력(Queen) | L-3에 "v0.4.9(P4-D CR-J2-1): 옛 RULES 사본·대조 시험 지움 — 표 하나" · §11.2 UX-A01·A03 새 문구(이 브랜치, "P4-D — CR-J2-2")에 버전 번호·변경 이력 한 줄 | 내 허락 범위는 §11 줄만 — 버전 머리·이력·§9.3은 손대지 않았다 |

| CR-D2 | `tests/performance/budgets.json`(P4-W) · PERFORMANCE_PLAN §7.2(Queen) | 전환 예산 칸(`world_enter_ms` 3000 · `stage_enter_ms` 1500 · `stage_exit_ms` 2000) · 결과 형식에 `transitions[]` 칸(N-D08) | judge_perf.py가 지금은 §5.8 값을 사본 상수로 든다 |
| CR-D3 | P4-I(단계 4) | AUTO-P4-01 W1 전체 대본 `w1_full`(월드맵 → 허브 → NPC → 미션 → 퍼즐 → 보상 → 다음)을 `p4_plans.gd`에 같은 꼴로 · AUTO-UXH 실제 실행(H05 §6.14 행마다 · H07 실제 성공/실패/잠김 표지) · BENCH-05 실행기가 `transitions[]`을 쓰게 | 화면이 그때 생긴다 |

## 5. Queen 결정 요청

- **D-Q1** (N-D01) xx × 머리줄 ↷ 밀림: (a) 제품 고침 — 블록 수 칩을 AutoFit(85 %)·아이콘만으로 줄이거나 머리줄 폭 상한(화면 작업자 — **권장**: 아이에게 보이는 en·ko는 괜찮지만 번역이 길어지면 같은 결함이 진짜 언어에서 난다) / (b) D-059 ①을 "xx × Compact 제어 바 + 프로그램 영역 머리줄"로 넓힘(보고 줄) / (c) 결함 대기 표 없이 UX-A03 실패로 두고 게이트에서 판정. 결정되면 창 시험의 결함 대기 표를 지운다.
- **D-Q2** (N-D07) W2 기준 그림: (a) 게이트 실행(`run_ci.sh --phase 4 --windowed --w2`)의 후보를 사람이 보고 승인하면 Queen이 `tests/baselines/ui/<W>x<H>/`에 커밋(**권장** — 그때 화면이 완성) / (b) 지금 32장을 커밋하고 화면이 바뀔 때마다 갱신.
- **D-Q3** (N-D05) UX-H02 "같은 자리" 기준: 구역(지금 실패 기준) + 화면끼리 차이(지금 보고 줄)로 충분한지, 아니면 설정 「← 뒤로」(48, 48)와 퍼즐 ☰(12, 4)을 같은 자리로 맞출지(화면 작업자) — 사람 확인 몫으로 넘김.
