# Phase 7 메모 — P7-O1 퍼즐 화면 (BUG-0090) (작업자 메모, 정본 아님)

> 지시: Queen → P7-O1(2026-12-19, 브리프 `PHASE7_STEP1_BRIEF.md` 3.4절 · D-130). 기준 커밋 `c998796`(확인: `git merge-base --is-ancestor` 참).
> 읽은 것: 브리프 전부 · `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE6_STEP1_BRIEF.md` 2절 · `PHASE7_PLAN.md` · `PHASE7_SURVEY_STRUCTURE.md` C-1 · "BUG-0090 진단 순서" ·
> `BUG-0090.md` · `PHASE6_REPORT.md` 성능 줄 · `2026-12-18_M4-DEV_P6_polish.md` 4.3 · 4.4절 ① · `git show da44ea1 --stat` · 후보 코드(`board_overlay` · `overlay_marks` ·
> `block_view` · `control_bar` · `coding_editor_screen` · `new_block_card` · `new_block_art`).
> **여기 적은 시간 값은 모두 "부하 중 · 참고"**(다른 작업자가 동시에 시험을 돌림 — 판정 · 주장에 쓰지 않는다, 브리프 2절 MC-1).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | 기준 `c998796` 조상 참 · 작업 트리 깨끗 · 격리 HOME으로 `--import` 종료 0 |
| 1. 원인 노드 확정(임시 계측) | 완료 | 2절 — **`NewBlockArt`(새 블록 카드 그림) 21개가 틀마다 다시 그림**. 조사 후보 ①~④는 편집만 상태에서 0번 |
| 2. 고침 | 완료 | 3절 — `presentation/procedural/new_block_art.gd`만(층 + 변환 움직임). 카드 · 편집기 · HUD 코드는 그대로 |
| 3. headless 회귀 `## @test-id BUG-0090` | 완료 | 새 `tests/integration/ui/test_p7_o1_puzzle_redraw.gd` — **고치기 전 실패 확인**(4절) → 고친 뒤 통과 |
| 4. 결함 파일 `수정됨` | 완료 | 고침 · 회귀 시험과 같은 커밋(R5) — 원인 · 수정 · 회귀 칸, 재검증 = P7-M A/B 예정 |
| 5. 끝 CI `--phase 6` | 완료 | run `20261219T103904Z-fc76ceb-rrty`(커밋 `fc76ceb` · 깨끗) — `CI_VERDICT RESULT: FAIL failed_checks=2` = R3(창 모드 ID 9개 `not_executed`) · PR1 `not_run`뿐(정상 FAIL). 5절 |

## 2. 원인 노드 확정 (단계 1 — 임시 계측, 병합하지 않음)

**계측**: `build/scratch/O1/diag_redraw.gd`(git 무시 폴더 — 커밋하지 않음). headless SceneTree 대본이 **BENCH-09 장면 그대로**(`tests/performance/bench/bench_puzzle.gd`를
`bench_prepare({puzzle_mode: edit|run, layout: A})`로 세움 — 제품 셸 · 견본 모듈 `perf_worst` · 300노드 프로그램)를 띄우고, 준비 뒤 90틀 + 2 s 정착 →
**모든 CanvasItem**의 `draw`와 Control의 `resized` · `theme_changed` · `minimum_size_changed` · 사각형 바뀜 신호(item rect changed), Container의 `sort_children`에 계수기를 달고
120틀 동안 센다(+ 트리 노드 추가 · 제거 수). headless 더미 렌더러라도 `queue_redraw` → `_draw` · `draw` 신호는 그대로 돈다(그림 명령만 버림).

| 실행(HEAD `c998796`) | 120틀 동안 틀마다(120/120) 다시 그린 노드 | 그 밖 |
|---|---|---|
| 편집만(`--mode=edit`) | **`CodingEditorScreen/NewBlockCard/…/Blocks/Block_<id>/Demo/NewBlockArt` 21개 전부**(블록 21종 — 견본 스테이지 `perf_worst.s01`이 모든 블록을 처음 보임) | 다른 노드 draw · 배치 신호 **0** · 노드 추가 · 제거 0 |
| 실행 중(`--mode=run`) | 같은 NewBlockArt 21개 | 프로그램 영역 스크롤 10번(실행 강조 — 틀마다 아님) |
| 편집만 + 카드 그림 없음(`--no-art` = `NewBlockCard.demo_provider`가 null → **`da44ea1` 앞 카드와 같음**) | **없음** | 모든 신호 0 |
| 편집만 + 카드 닫음(`--close-card`, 날아가기 끝난 뒤) | **없음** | 모든 신호 0 |

**왜 `da44ea1`부터인가**(파일 단위 대조): 바로 앞 `c4372e0`의 `new_block_card.gd`는 그림을 `res://presentation/characters/new_block_demo.gd`(제공자 규약)에서 찾았는데
그 파일이 없었다(`git ls-tree c4372e0` — 없음) → 그림 자리 숨김. `da44ea1`(P6-ED 1b)이 카드가 **`NewBlockArt`를 직접 만들게** 바꿨다(`demo_for`) →
카드가 열려 있는 동안 블록마다 그림이 `_process`에서 **틀마다 `queue_redraw`**(`new_block_art.gd` `_process`) → `_draw`가 원 ~20개(`draw_circle` = 64분할 다각형) ·
호(`draw_arc`) · 다각형(`draw_colored_polygon`) · 굵은 AA 선을 새로 올리고, 리본 `TextLine`을 그릴 때마다 새로 만들어 모양 잡기(shaping)를 한다.
→ P6-M `sample`의 "지금 빌드에만 `glBufferData` · `glDeleteBuffers`(다각형마다 GL 버퍼 만들고 지움) · vm 할당 · `memmove` · sin/cos"와 들어맞는다.

**벤치가 카드를 연 채로 잰다**: `bench_puzzle.gd`는 카드를 닫지 않는다(저장 루트 `user://bench/puzzle/`의 `seen_blocks`는 카드를 닫을 때만 적히므로 매번 다시 뜸) →
BENCH-09 "편집만" · "실행 중"과 BENCH-01은 **모두 새 블록 카드(그림 21개)가 열린 퍼즐 화면**을 쟀다. 실행 중 값도 같은 원인(`_press_run`은 단추 신호를 직접 부름 — 카드가 떠 있어도 실행).

**조사 후보 ①~④는 원인 아님**(편집만 120틀 동안 draw · 배치 신호 0): ① `board_overlay.gd`(RESIZED · THEME_CHANGED 핑퐁 없음 — 그릴 때마다 `StyleBoxFlat.new()`는
있지만 그리는 일이 없음) ② FitLabel / InkLabel 테마 고리 없음 ③ `overlay_marks.gd` ④ HintDots. ⑤ `new_block_art.gd`가 원인(카드가 열렸을 때만 — 조사 표 그대로).

## 3. 고침 (단계 2)

**무엇을**: `NewBlockArt`(`presentation/procedural/new_block_art.gd`)를 **층**으로 나눠 한 번 그리고, 움직임은 층의 **변환**으로만 한다(브리프 "핑퐁 끊기 · 기하 캐시"의
이 경우 꼴 — 다각형을 틀마다 새로 만들지 않음).

| 층(안쪽 자식 — `INTERNAL_MODE_FRONT`, 그리는 순서 = 예전 `_draw` 순서) | 그리는 것 | 움직임 | 다시 그리는 때 |
|---|---|---|---|
| 이 노드(`_draw`) | 땅 칸 · 감지 벽 · 기다림/되풀이 점 | — | 찬 점 수가 바뀔 때(한 주기 6번) |
| `Scene`(Node2D — 장면 → 노드 = `fit_transform(size)`) / `Prop` · `Mark` | 보석 · 생각 블록 · 말풍선 / 말풍선 "?" | 자리 · 말풍선 = 크기(r/15) · "?" = r > 8일 때 보임 | 나타날 때(한 주기 1번) |
| `Scene` / `Actor` | 보코(발바닥 = 원점) | 자리 · 눌림 = `SQUASH_STEP`(0.02) 눈금으로 그린 그림 + 나머지 크기 변환 | 눌림이 눈금을 넘을 때(뛰기 ≤ 10 · 돌기 8 · 손 4번/주기 — 나머지 종류 0) |
| `Scene` / `Pointer` | 방향 화살(0°) | 자리 · 돌림 | 나타날 때 |
| `Top` | 범주 칩(장면 좌표) + 리본(노드 좌표 — `TextLine`은 이때만 만든다) | — | 리본 글 · 크기 · 테마 |

- `_process(delta)` = 시계(`_phase`) + `_apply_pose()`(변환만). `pose_at` · `ribbon_layout` · `fit_transform` · 공개 함수 · 상수는 그대로(기존 시험 그대로 통과).
- 테마가 바뀌면(고대비 · 글자 크게) 모든 층 다시 · 크기가 바뀌면 `Scene` 변환 + `Top` 다시.
- **움직임 줄이기**: 그 자세 값 그대로 그린 한 장(변환 = 1) · `_process` 꺼짐 — 예전과 같음.

**그림이 같은가(창 실행 — 화면이 풀려 있었음)**: 임시 대본 `build/scratch/O1/art_compare.gd`가 옛(HEAD) 그림과 고친 그림을 같은 자세(장면 값 9개) · 크기
(320×200 · 240×160 · 192×120 — 카드 두 칸) · 블록 10종 + 움직임 줄이기로 SubViewport에 그려 픽셀을 비교(채널 차 > 0.1인 픽셀 수):

| 종류 | 다른 픽셀(자세 27개 합 · 한 장 최대) | 까닭 |
|---|---|---|
| 걷기(앞 · 뒤) · 기다림 · 되풀이 · 생각 | **0** | 옮김만 — 같은 그림 |
| 움직임 줄이기(10종 × 3크기) | **0** | 그 자세 그대로 그림 |
| 돌기 · 뛰기 · 손 | 107 · 119 · 28 / 최대 27 px(한 장의 0.05 % 안) | 눌림 눈금 사이 크기 변환 — 고정 크기 부분(눈 · 모서리 반지름)이 1 % 안에서 같이 늘고 줆 |
| 감지(말풍선) | 799 / 최대 207 px(0.34 %) | 말풍선이 **자라는 동안**(t 0.15~0.46 · 줄어드는 0.85~0.93)만 — 크기 변환이라 둘레 선 · "?" 획이 작을 때 가늘다. 다 자란 뒤는 같음 |

→ 멈춘 그림 · 옮김 그림은 같고, 바뀐 것은 움직이는 틀의 1 px 안팎 모양뿐이다(번쩍임 · 깜빡임 없음 — UI_UX_SPEC 7.7절 "부드러운 이동 · 크기" 그대로).

## 4. 회귀 시험 (단계 3)

`tests/integration/ui/test_p7_o1_puzzle_redraw.gd` `test_puzzle_edit_only_does_not_redraw_or_relayout_every_frame`(`## @test-id BUG-0090`, headless):
① 실제 셸 퍼즐 화면 + 새 블록 카드(W4 `space_adventure.s12`, 본 블록 0 → 카드 그림 23 · 동작 종류 7)를 **편집만**으로 두고, 그림 시계를 틀마다 1/60 s씩
직접 밀며 한 주기(144틀) 동안 화면 아래 모든 CanvasItem(안쪽 자식 포함)의 `draw`와 Control `resized` · `minimum_size_changed`, Container `sort_children`을 센다
→ 어느 것도 144틀 중 18번(1/8)을 넘지 않음 + 그림마다 실제로 움직였다(층 변환이 바뀌었거나 다시 그렸다 — 멈춰서 통과하지 않게).
② 동작 종류 여덟(기다림 포함) 그림 하나씩 같은 한도 + 움직임 줄이기 그림 = 다시 그림 0. ③ 카드를 닫은 편집기(날아가기 끝) 60틀 = 신호 0.

| 코드 | 결과 |
|---|---|
| 고치기 전(`c998796` 그대로 + 이 시험) | **FAILED** — ① 카드 그림 23개가 144~288번(틀마다) · ② 그림 8개 288번. ③은 통과(편집기 자체는 원래 0) |
| 고친 뒤 | **PASSED** — 가장 많은 것 = 되풀이 그림 6번(찬 점 수) · 감지 말풍선 1번 · 보드 그림(`BoardTexture`) 1번 |

| 명령 | 결과 |
|---|---|
| `BOKO_GODOT_HOME=<scratch>/ghome tools/ci/to 600 tools/ci/g --headless --path . --import` | 종료 0 |
| `… tools/ci/g --headless --path . -s res://build/scratch/O1/diag_redraw.gd -- --frames=120 [--mode=run] [--no-art] [--close-card]` | 2절 표. `--no-art`만 끝낼 때 종료 134(대본이 정적 `demo_provider`에 람다를 남긴 채 끝냄 — 계측 대본 문제, 값은 끝나기 전에 찍힘) |
| `BOKO_GODOT_HOME=… tools/ci/run_tests.sh --report-dir res://build/scratch/O1/rep/pre --add res://tests/integration/ui/test_p7_o1_puzzle_redraw.gd`(고치기 전) | 종료 100 · 1 case · 2 failures(4절) |
| 같은 명령 + `test_p6_new_block_art.gd`(고친 뒤) | 종료 0 · 4 cases 실패 0 |
| 관련 suite 18개(새 블록 카드 · 그림 · 배움 노트 · 접근성 P6 · 코치 · 쉬어 가기 · 초점 고리 · 모달 초점 · 오버레이 맞춤 · 누름 영역 · 장면 전환 누수 · I0 잇기 · playcheck 계약 + 이 시험) `run_tests.sh --add …` | 종료 0 · **81 cases 실패 0** |
| `… tools/ci/g --windowed --resolution 1280x720 --path . -s res://build/scratch/O1/art_compare.gd` | 종료 0 · 3절 그림 비교 표(270 + 30장) |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py`(R2 `out/` 되돌림) · `python3 -I tools/ci/extract_planned_tests.py --repo . --out …` | R1 처음 종료 1(메모의 신호 이름을 R1 ID-EVT-USAGE가 사건 이름으로 읽음 — 낱말을 풀어 씀) → **R1 ALL PASS 종료 0** · **R2 종료 0** · `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |
| `tools/ci/run_ci.sh --phase 6`(깨끗한 커밋 `fc76ceb`) | run_id `20261219T103904Z-fc76ceb-rrty` · 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=2`(R3 창 모드 9 `not_executed` · PR1 `not_run` — 정상) · `required_tests.json` failed **0** · missing 0 · R5 `BUG-0090 ok` · V6 testcase **1,884**(P6 게이트 1,883 + 이 시험 1 — 깨진 것 0) · V3 · V11 · V12 · L1 · T1 · PI · CU1 · M1~M7 · S1 · R1 · R2 · R4(665) · G1 PASS · C6 2,954 s(부하 중) |
| `build/scratch/O1/ab_ref.sh edit` · `ab_ref.sh run` | 12번 모두 `BOKO_BENCH RESULT: COMPLETED` · 4.1절(참고) · 끝에 새 파일로 되돌림 확인(`cmp`) |

## 6. 정본과 다르게 한 곳 · 변경 요청 · Queen 결정 요청

- **Q-O1-1(Queen 결정 요청 — 측정 정의)**: BENCH-09 "편집만"은 이름과 달리 **새 블록 카드(그림 21개)가 열린 화면**을 잰다(2절). 카드를 닫은 편집기 자체는
  틀마다 그리는 것이 0이다. ① 벤치가 준비 끝에 카드를 닫게 할지(편집만 = 편집기만) ② 지금 그대로(카드 열림 = 새 블록 스테이지 첫 화면) 둘지는 측정 정의라
  Queen · P7-K 몫이다(`bench_puzzle.gd`는 O1 소유 밖). 단계 1.5 기준선 zip과 비교하려면 같은 정의를 유지해야 한다. 제안: 지금 정의는 그대로 두고
  (P6 · 1.5 기준선과 같은 장면 — 이 고침의 효과가 바로 보임), 카드를 닫은 "편집기만" 구간이 필요하면 새 인수(예 `--puzzle-mode=edit_closed`)로 더한다.
- **P7-M에게(메모)**: BUG-0090 재검증 = BENCH-09 편집만 · 실행 중 + BENCH-01 같은 시각 A/B(벤치 빌드, 옛 = 단계 1.5 zip 커밋 · 새 = O1 병합 뒤). 4.1절 참고 값은 쓰지 않는다.
- 정본과 다르게 한 곳: 없음(코드 고침 · 새 시험 · 결함 파일만). 새 결함: 없음.
- 그림 차이(3절 표 — 돌기 · 뛰기 · 손 · 말풍선이 움직이는 틀에서 1 px 안팎)는 R-β(단계 5) 확인 대상으로 적어 둔다. 움직임 줄이기 · 고대비 · 큰 글자 · xx는
  관련 suite 통과(5절) — 고대비 · 글자 크게는 테마가 바뀌면 모든 층을 다시 그린다.
