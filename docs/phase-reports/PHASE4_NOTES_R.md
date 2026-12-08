# Phase 4 단계 3 — P4-R 퍼즐 위 P4 메모 (작업자 메모, 정본 아님)

> 지시: Queen → P4-R(2026-12-08). 범위 = `PHASE4_STEP3_BRIEF.md` §3.3(공통 규칙 = `PHASE4_STEP2_BRIEF.md` §2·§3). 계획 ID 0 — 화면 기능 시험(ID 없음, E-8).
> 읽은 것: 단계 3 브리프 전체 · 단계 2 브리프 §2·§3 · `docs/_shared/BRIEF.md` D-071~D-081 · `PHASE4_PLAN.md` 부록 C · UI_UX_SPEC §2·§5·§6·§7·§1.3 · WF-07·08·09 ·
> GAME_DESIGN §7.2~§7.5·§8.3·§8.4·§10.2 · DATA_MODEL §7.12·§10.9·§11.1 · `PHASE4_NOTES_{A,D,S,W}.md` · `PHASE3_NOTES_J2.md`(K-D1).
> 기준 커밋 `7f8e4ad`(`git merge-base --is-ancestor 7f8e4ad HEAD` 참 — 작업 트리 깨끗). 임시 파일 = `build/scratch/p4r/`.

## 1. 진행

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| 1 | **D-079 D-Q1 xx 머리줄 ↷ 밀림 제품 고침 + 창 시험 결함 대기 표 `XX_PENDING` 지움**(같은 커밋) + headless 배치 계산 시험 · 변이 | 끝(창 = 잠긴 화면 "창 실행 대기" — §3) | (이 커밋) |

## 2. 정본과 다르게 한 곳 · 내가 정한 것 (N-R)

- **N-R01** (D-Q1 고침 방법) 블록 수 칩에 **폭 상한**을 준다: `ProgramAreaView.fit_header()`가 영역 안쪽 폭 − (나머지 보이는 머리줄 칸 = 빈칸·기록하기/🔒·↶·↷의 최소 폭) −
  칸 사이 간격을 재서 `BlockCounter.set_max_width()`로 넘긴다(크기·글자 크기·언어·보이기가 바뀌면 다시 — 한 프레임 한 번). 칩은 글자 꼴("블록 7/12")이 상한을
  넘으면 **🧩 + 숫자 꼴**("7/12" — 말 없음, 언어와 상관없는 폭 · UI_UX_SPEC §5.8 칩 그림 `🧩 7 / 12` 그대로), 그래도 넘으면 숫자만으로 줄인다. 자물쇠·"!"·칸 막대·툴팁은
  그대로(상태가 색만으로 남지 않음). 넘치지 않으면 지금까지와 같다(ko·en Compact 기본 = 글자 꼴 — 시험이 확인).
  - 부수 발견: 고치기 전에는 **ko·en도** 한도 도달(12/12 🔒)·넘음(13/12 "!") 칩에서 Compact 머리줄이 영역 안쪽 폭을 넘었다(en은 ↷가 일부 밀림 — 창 시험 8상태엔
    그 칩 상태가 없어 안 잡혔다). 같은 고침으로 풀렸다.

## 3. 실제로 돌린 명령과 결과

| 때 | 명령 | 결과 |
|---|---|---|
| 시작 | `git merge-base --is-ancestor 7f8e4ad HEAD` | 참 |
| 1 | `tools/ci/run_tests.sh --add res://tests/integration/ui/test_puzzle_header_fit.gd`(headless — 창 7 × 배율 3 × ko·en·xx × 글자 크기 2 × 칩 3상태 × 잠금 2 = 756) | `2 test cases \| 0 failures` · `HEADER_FIT checked=756 numbers_only={ "ko": 36, "en": 72, "xx": 148 }` |
| 1 변이 M0 | 제품 두 파일(`block_counter.gd`·`program_area_view.gd`)을 기준 커밋 것으로 되돌림(시험이 부르는 새 함수 셋만 빈 몸) → 같은 시험 | **잡힘** — `4 failures`, 문제 816줄: xx 634(그중 "넘겨 볼 수 없음" 196 = 창 시험 D-Q1 줄과 같은 규칙, 예 `1280x720@auto/xx/normal/ready/open/3-<null>: …/Header/Redo is hidden by …/ProgramAreaView which does not scroll`) · ko 36 · en 144(12/12·13/12 머리줄 폭 초과 — N-R01 부수 발견). 되돌린 뒤 제품 파일 = 고친 것 |
| 1 창 | `tools/ci/run_tests.sh --windowed --add res://tests/ui/test_puzzle_layout_windowed.gd`(**잠긴 화면** — `CGSSessionScreenIsLocked = true`) | "창 실행 대기 — the window cannot draw 30 frames after restoring it (window_can_draw=false …)" 6 s — **창 결과는 Queen이 풀린 화면에서 다시**(브리프 §3.3) |
| 1 회귀 | `tools/ci/run_tests.sh --add res://tests/integration/ui --add res://tests/unit/presentation/editor_blocks` | `64 test cases \| 0 failures`(UX-A01·A02·A06·A07·A08 포함) |
| 1 | `check_scripts.gd` | `CHECK files=514 errors=0` |
