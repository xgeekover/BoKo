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
| ⑤ | AUTO-P4-01 틀 + 검출기 고장 시험 | 진행 중 | |
| ⑥ | AUTO-UXH 검출기 + 고장 시험 | 대기 | |
| ⑦ | W2 화면 순회·기준 그림 | 대기 | |
| ⑧ | `judge_perf.py` | 대기 | |
| ⑨ | (여유) `--evidence` | 대기 | |

## 2. 정본과 다르게 한 곳 (N-Dnn)

- **N-D01** (② 창 소비자) 새 규칙의 첫 창 실행(`tests/ui/test_puzzle_layout_windowed.gd`, 잠긴 화면 — 배치 계산은 그리기와 무관)이 **의사 로케일 xx에서만** 프로그램 영역 머리줄 ↷(`BlockEditor/Columns/ProgramAreaView/Column/Header/Redo`)가 영역 밖으로 다 밀리는 것을 찾았다 — 208줄 = Compact 3창(1280×720·1280×800·1366×768) × 배율 3 × 글자 2 × 8상태 + 1920 창 2 × 배율 1.25·1.5 × 글자 2 × 8상태. ko·en은 모두 들어간다(headless UX-A01 머리줄 단언·새 규칙 통과). 블록 수 칩 글이 xx에서 길어져 머리줄을 넓힌 것(K-D1과 같은 꼴, 원인 = 칩 폭). 제품 화면(`presentation/editor/**`)은 내 소유 밖이고 D-059 ①(xx × Compact 제어 바 예외)을 머리줄로 넓힐지는 Queen 몫이라 **P3 K-D1·K-Q2와 같은 "결함 대기" 방식**으로 그 경로 + xx + "넘겨 볼 수 없음" 줄만 실패 대신 보고 줄(표준 출력 "결함 대기" 개수 줄)로 센다(통과로 세지 않음 — 결정 요청 D-Q1). ko·en의 같은 줄은 그대로 실패(시험이 스스로 확인).
- **N-D02** (④) 지킴이의 판정 기준 = `window_can_draw()` 하나(지시문 그대로). 실제로 그린 프레임 수는 이유 줄에만 적는다 — 잠긴 화면에서 그 값이 참이던 때(D-068)처럼 기하만 재는 시험이 돌 수 있게. 단 오늘 잠긴 화면에서는 되살린 뒤에도 `window_can_draw()=false`라 14개 모두 "창 실행 대기"로 15 s 안에 끝났다(전에는 UX-A03이 같은 이유로 이미 실패 — 지킴이 전 실행에서 확인).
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

## 4. 변경 요청 (소유 밖)

| # | 대상 | 무엇 | 왜 |
|---|---|---|---|
| CR-D1 | `docs/game-design/UI_UX_SPEC.md` §9.3 L-3 행 · 머리 버전·변경 이력(Queen) | L-3에 "v0.4.9(P4-D CR-J2-1): 옛 RULES 사본·대조 시험 지움 — 표 하나" · §11.2 UX-A01·A03 새 문구(이 브랜치, "P4-D — CR-J2-2")에 버전 번호·변경 이력 한 줄 | 내 허락 범위는 §11 줄만 — 버전 머리·이력·§9.3은 손대지 않았다 |

## 5. Queen 결정 요청

- **D-Q1** (N-D01) xx × 머리줄 ↷ 밀림: (a) 제품 고침 — 블록 수 칩을 AutoFit(85 %)·아이콘만으로 줄이거나 머리줄 폭 상한(화면 작업자 — **권장**: 아이에게 보이는 en·ko는 괜찮지만 번역이 길어지면 같은 결함이 진짜 언어에서 난다) / (b) D-059 ①을 "xx × Compact 제어 바 + 프로그램 영역 머리줄"로 넓힘(보고 줄) / (c) 결함 대기 표 없이 UX-A03 실패로 두고 게이트에서 판정. 결정되면 창 시험의 결함 대기 표를 지운다.
