# Phase 3 게이트 전 수정 — P3-J2 화면 코드 메모 (작업자 메모, 정본 아님)

> 지시: Queen D-067 → P3-J2(2026-12-08, 게이트 전 수정 라운드 작업자 하나). 읽은 것: `docs/_shared/BRIEF.md` D-066·D-067 행 · `PHASE3_NOTES_K.md`(결함 K-D1 ·
> 창 프레임 회귀 · CR-K1·CR-K2 · K-Q2·K-Q3) · `docs/release/perf/2026-12-08_M4-DEV_P3_vm_cost.md` 4절(측정 명령·조건) · `PHASE3_NOTES_J.md`(단계 6a 화면 추가분) ·
> `PHASE3_STEP6_BRIEF.md` 5절(공통 검증 규칙). 시작 커밋 `e4b4d57`(main — 빨리 감기 필요 없음). 시각은 UTC(이 Mac 시계 = UTC+9). Godot = 격리 HOME(`tools/ci/g`).

## 1. 진행 표

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| 1 | 결함 K-D1 고침(CR-K2) · UX-A01 `SIZE_EXEMPT` K-D1 줄 지움 · UI_UX_SPEC 0.4.7 | **완료**(2절) | `81e1167` |
| 1b | UX-A01 함수 안 단언 — 머리줄 단추는 프로그램 영역 안에 다(K-D1 꼴이 다 밀려 나가도 잡게) | **완료**(2절) | `49da70d` |
| 1c | Compact 🔒 칩 폭 = 기록하기 칸 64 그대로(실제 창 그림에서 72를 보고 고침) | **완료**(2절) | `abeae4b` |
| 2 | K-Q3 원인 가르기(벤치 방법 ↔ 6a 화면 코드) | **완료**(3절 — 원인 = 화면 코드) | — |
| 3 | K-Q3 화면 몫 줄임 | **완료**(4절) | `ebcbf8b` |
| 3b | (관찰에서) 프로그램 영역 점 격자 — 화면을 다시 보이면 draw call +527이던 잠복 결함 | **완료**(4절 ⑦) | `f1cb69e` |
| 3c | 묶음 내보내기 이름 `flush` → `draw_into`(첫 headless CI의 계층 검사 R-19 — 동작 같음) | **완료** | `3c2839e` |
| 3d | 제어 바 상태 칩 글 맞춤 — 첫 창 CI UX-A03이 잡은 내 회귀(4절 ⑤) | **완료** | `0e175d9` |
| 4 | K-Q3 같은 명령으로 다시 재기 | **완료 — 기준 맞음**(5절: p50 low 3.270 · medium 3.353 ms — P3-M 대비 −23 · −25 %) | 기록 커밋 |
| 5 | CR-K1 — UX-A07이 `text_limits.json`을 직접 읽음 | **완료**(6절) | `ba06a80` |
| 6 | Windows 측정 zip 다시 만듦(커밋 안 함) · HOWTO 이름·SHA-256·커밋 | **완료**(8절) | 기록 커밋 |
| 7 | 검증(headless·창 CI · 그림 · 문서 R1·R2) | **완료**(9절 — headless `20261207T210924Z-0e175d9-wk6f` R3 창 9만 · 창 `20261207T211736Z-0e175d9-c0jk` R3 pass 428/428, W1 = P2 그리기 4 창 실행 대기 · 문서 R1 ALL PASS · R2 0) | 메모 커밋 |

## 2. 결함 K-D1(CR-K2) — Compact 실행 중 🔒 칩이 ↷를 밀어냄

- **고친 방법**: `presentation/editor/program_area_view.gd` 머리줄. 🔒 칩은 이미 실행 중 기록하기 **자리**에 보였으나(기록하기를 숨기고 칩을 보임) 칩에 글
  "실행 중/Running"이 붙어 기록하기 아이콘(64)보다 넓었다 → Compact(424 폭)에서 ↶·↷가 오른쪽으로 밀림. 이제 Compact 칩 = **아이콘만 + 툴팁 "실행 중"**,
  여백 16 + 🔒 아이콘 돌 32 + 16 = **64 = 기록하기 아이콘 칸**(`81e1167`은 여백 20 — 아이콘 돌을 24로 잘못 셈해 칩 72가 됐고, 실제 창 그림에서 재서 `abeae4b`로 바로잡음) — 실행 전후 머리줄 폭이 같아 ↶·↷가 움직이지 않는다. Regular는 아이콘 + 글 그대로(자리가 넉넉).
  칩은 누를 것이 아니다(초점 없음 — UX-A01 판정 밖) — 툴팁만 받으려고 마우스는 통과시킨다.
- **정본**: UI_UX_SPEC §4.4 Compact 줄("실행 중에는 기록하기 대신 🔒 '실행 중' 칩") → "기록하기 **자리에** 🔒 칩 — 기록하기처럼 아이콘만 + 툴팁 '실행 중', 폭 64"로
  한 줄 고침 · 판 0.4.6 → **0.4.7**(변경 이력 "Queen D-067"). §6.6 "머리줄 오른쪽에 작은 🔒 칩(누를 수 없음)"은 그대로 맞다.
- **시험**: UX-A01 `SIZE_EXEMPT`의 K-D1 줄을 **같은 커밋에서 지움**(예외 0). 그리고 UX-A01 **함수 안** 단언을 하나 더했다(`49da70d` — 계획 ID 그대로):
  프로그램 영역 머리줄의 누를 것(기록하기·↶·↷)은 영역 사각형 안에 **다** 들어온다. 까닭: 보이는 사각형 규칙(CR-F4)은 **다 가려진** 컨트롤을 판정 목록에서 빼서,
  칩이 조금만 더 넓었으면(변이 J01 — en ↷ 0 px) 크기 검사가 ↷를 아예 보지 못했다. 프로그램 영역은 넘겨 보는 스크롤이 아니라 밀려 나간 단추는 다시 볼 길이 없다
  (도구 쪽 일반 규칙은 변경 요청 CR-J2-2).
- **그림**(`f1cb69e` 트리 — 머리줄·편집기 코드는 마지막 `0e175d9`와 같음, 실제 창 1280×720 — `ioreg … CGSSessionScreenIsLocked` = Yes인데 `window_can_draw` = true, 스크래치 창 시험(커밋 안 함): 실제 셸 + 퍼즐 화면 + PuzzleStage +
  견본 세션(UX-A 화면 순회와 같은 1×5 보드) 실행 중, `UIManager.window_size_override` 1280×720): `docs/phase-reports/evidence/P3/j2_compact_running_ko.png`(104 KB) ·
  `…_en.png`(103 KB). **직접 열어 확인**: 프로그램 영역 머리줄에 [블록 1 / Blocks 1] · 🔒 칩(아이콘만, 폭 64) · ↶ · ↷가 **모두 영역 안**에 온전히 보인다
  (잰 값: 칩 x 828–892 · ↶ 904–968 · ↷ 980–1044, 영역 안쪽 끝 1044 — ko·en 같음). 강조된 「앞으로 가기 1/4」(단위 진행 칩)·레일 ★·보드 발자국 ①·상태 칩
  「실행 중 · 1번째 / Running · step 1」 · 프로그램 영역 점 격자(4절 ⑦ 뒤 처음부터 보임). 제목 줄이 키(`ux_tour.stage.board.title`)인 것은 시험 견본 스테이지(문장 카탈로그 없음) 때문.

## 3. K-Q3 원인 가르기 — 결과: **화면 코드**(벤치 방법 변경 몫 없음)

측정 기록 `docs/release/perf/2026-12-08_M4-DEV_P3_frame_regression.md` 1·2절 — 같은 명령·같은 실행 파일에 PCK만 바꾼 임시 변형 빌드(저장소 밖 스크래치, 커밋 안 함).

| 변형 | 코드 × 퍼즐 벤치 | low p50 | medium p50 | low p95 | 10 ms 넘는 프레임(low) | draw call(low) |
|---|---|---|---|---|---|---|
| A | 6a 전 `565e9fe` × 옛 벤치(= P3-M 다시) | 4.239 | 4.387 | 6.05 | 3.6 % | 1,127 |
| B | 6a 전 × **새 벤치** | 4.263 | 4.437 | 6.17 | 3.6 % | 1,128 |
| C | **6a 뒤** `e4b4d57` × 옛 벤치 | 5.127 | 5.378 | 7.82 | 4.5 % | 1,575 |
| D | 6a 뒤 × 새 벤치(= P3-K 다시) | 5.240 | 5.673 | 15.04 | 7.2 % | 1,601 |

(low n 2 · medium n 1, 19:22 ~ 20:07Z, load 1.6 ~ 2.7, 다른 Godot 0.) **벤치 몫 B − A ≈ +0.6 ~ 1.1 %(없음)** · **화면 코드 몫 C − A = +0.9 ~ 1.0 ms · draw call +448** ·
D − C(새 벤치가 드러낸 몫 — p95 7.8 → 15 ms)도 6a 화면 코드의 실제 모습(아래).

- **2D draw call +475** = 보드 위 칸 표시(`OverlayMarks` — 단계 6a 구름 박자 구슬·4상태 예고 + 발자국)를 모양마다 `draw_circle`·`draw_arc`로 그림(진단: 칸 표시 몫
  6a 전 114 → 6a 뒤 568). Compatibility 렌더러는 다각형 명령마다 draw call 하나. 실행 중 변수 띠·반복 "2/3"·분기 ✔/✘·꼬리표·초점 고리는 몫이 작았다.
- **16 프레임쯤마다 10 ms 넘는 프레임** = 화면 반영마다 `BlockEditor`의 `_apply_marks`가 블록 머리 300개·레일 점 목록 150개를 전부 다시 그리게 한 것
  (그 프레임: 머리 `_draw` 300번 ≈ 2 ms + 레일 점 149번 ≈ 2 ms + 칸 표시 0.8 ms + 제어 바 다시 배치 0.65 ms — GDScript 몫만, 나머지는 엔진이 다시 기록한 그리기
  명령). 6a 전에도 반영마다 전부 다시 그렸지만(P3-M 3.6 %), 6a의 강조 최소 표시(250 ms ÷ 배속 — 판단 블록을 보인 뒤 다음 강조)가 명령마다 반영을 한 번 더
  만들어 두 배가 됐다. 옛 벤치 × 6a 뒤 코드(C)에서 p95가 7.5 ms에 머문 것은 옛 벤치가 표시 시계를 흘리지 않아 강조 대기열이 멈췄기 때문 — CR-J1(새 벤치)이
  맞고, 새 벤치가 드러낸 것은 6a 코드의 실제 모습이다.

## 4. K-Q3 고친 것(화면 코드만 — `ebcbf8b`)

| # | 어디 | 무엇 |
|---|---|---|
| ① | `presentation/editor/block_editor.gd` `_apply_marks` | **바뀐 것만 다시 그림** — 선택·강조가 바뀐 머리, 실행 번호(`get_block_run_counts`)가 바뀌었거나 강조가 들어오고 나간 블록을 담은 레일 목록만. 모든 목록은 같은 값(run_counts·highlight_id·show_numbers)을 읽는다. 블록 나무를 다시 만들었거나 번호 설정이 바뀌면 전부(`_apply_marks_all`) |
| ② | 새 `presentation/ui/widgets/canvas_batch.gd`(`CanvasBatch`) | 작은 원·호·선·삼각형을 **삼각형 목록 하나**(`canvas_item_add_triangle_array`)로. 모양 = 원점 기준 틀(반지름·두께·각도별 캐시)을 Transform2D로 옮겨 붙임(점마다 GDScript 반복 없음), 가장자리 부드럽게 = 1 px 투명 띠 |
| ③ | `presentation/hud/overlay_marks.gd` | 층마다 묶음 하나: 구름 그림 → ⏳ → 힌트 별빛·발자국 원 → 번호 글 → 실패 고리 → 아이콘(층 순서 그대로 — ⏳만 같은 구름의 구슬 위로) · **같은 발자국 길이면 다시 그리지 않음**(화면이 반영마다 부른다) · 카메라 위에서 보기·돌리기 때는 화면이 다시 그리게 함(`coding_editor_screen.gd`) |
| ④ | `presentation/editor/block_view.gd` 레일 점 | 점 모양(원·테두리·별·▶·채운 점) 묶음 하나 + 번호 글 + 배지 상자 + 배지 글(점 하나 안 겹침 순서 그대로) · 별 꼭짓점 = `star_points`(draw_star와 같은 모양) — 6a 전부터 있던 몫(349 draw call)이지만 저사양 기준 기기 몫이라 같이 줄임 |
| ⑤ | `presentation/editor/control_bar.gd` | 같은 상태·인수의 `show_state`는 다시 배치하지 않음(실행 중 명령마다 RUNNING ↔ 표현 대기) — 검증 실패 글(`show_status_key`) 뒤에는 되돌림 · 둘째 줄이 같으면 `set_detail` 건너뜀(지연 배치 없음). **내가 낸 회귀 하나**: 그 뒤 명령 수 "n번째"가 길어져도 상태 칩 글 맞춤을 다시 하지 않아 첫 창 CI UX-A03이 "clipped text 192 > 188 px"(en Compact 실행 중)로 잡았다 → `0e175d9`: 보이는 글이 바뀌면 다음 프레임 전에 한 번 다시 배치 + 회귀 시험 ⑥ |
| ⑥ | `presentation/editor/palette_view.gd` | 팔레트 흐림 = dim이 바뀐 타일만 다시 그림 |
| ⑦ | `presentation/editor/program_area_view.gd` 점 격자(`f1cb69e`) | 진단(화면 숨겼다 다시 보이기 — UIManager가 위에 화면을 쌓고 내릴 때와 같은 일)에서 draw call 450 → 977이 그대로 남았다. 원인 = 점 격자(§7.1 program.grid)의 첫 그리기가 열 정렬 전 스크롤 사각형(크기 0)으로 끝나 **격자가 아예 안 보이다가**, 다시 보일 때 점마다 `draw_circle`로 그려짐(≈ +530). 고침: 스크롤 사각형이 바뀌면(스크롤 노드의 사각형 바뀜 신호) 베일·격자를 다시 · 격자 = 점 틀을 칸마다 붙인 삼각형 목록(사각형이 바뀔 때만 다시 만듦, 그리기 명령 하나) → 다시 보여도 450 → 450. 6a 전부터 있던 잠복 결함(정본 모습 = 격자가 보임) |

**뺀 표시 없음**(D-065·D-066 표시 전부 그대로 — 결정 요청 없음). 그림 대조: 고치기 전·후 같은 장면 그림을 열어 발자국 번호·구슬·레일 점(노란 채운 점 + 번호, 빈 점)이
같은 모양임을 눈으로 확인(진단 그림 — 커밋 안 함).

## 5. 전후 측정(같은 명령 — 측정 기록 3절)

빌드 = 같은 커밋 macOS 벤치 빌드 `0e175d9`(`--step macos-local`, dirty false, PCK `a5023a21…5db0` = Windows zip PCK) · 21:04:52 ~ 21:09:24Z · 1분 load 1.68 ~ 2.28 ·
다른 Godot 0(실행마다 앞뒤 `pgrep -fl -i godot` 0 · MC-1 6/6) · MC-2 6/6(10 s CPU 4 ~ 6 %) · 화면 잠김 Yes · 창 그림 6/6. (앞서 `f1cb69e`로 두 번 쟀다 — 그 회차의
`pgrep` 1은 결과를 기다리던 내 작업 셸, 명령줄에 낱말 godot — 그래서 명령줄에 그 낱말이 없게 기다려 다시 잼.)

| 품질 | | P3-M(n 5) | P3-K(n 3) | **고친 뒤(n 3)** | P3-M 대비 |
|---|---|---|---|---|---|
| low | p50 | 4.246 | 5.200 | **3.270** (3.201–3.364) | **−23.0 %**(기준 ≤ 4.67 — 맞음) |
| low | p95 | 5.98 | 14.85 | **4.84** | −19 % |
| low | 10 ms 넘는 프레임 | 3.6 % | 7.1 % | **0.1 %**(실행마다 8 ~ 10개, 주기 없음) | |
| low | draw call | 1,126 | 1,601 | **452** | −60 % |
| low | `cpu_render_ms` · `editor_ms` p95 | 2.39 · 0.001 | 3.25 · 0.37 | **1.39 · 0.004** | |
| medium | p50 | 4.474 | 5.686 | **3.353** (3.327–3.388) | **−25.1 %**(기준 ≤ 4.92 — 맞음) |
| medium | p95 | 6.64 | 16.10 | **4.70** | −29 % |
| medium | 10 ms 넘는 프레임 | 3.9 % | 7.8 % | **0.0 %**(실행마다 2 ~ 5개) | |
| medium | draw call | 1,330 | 1,805 | **659** | −50 % |
| medium | `cpu_render_ms` · `editor_ms` p95 | 2.72 · 0.001 | 3.69 · 0.57 | **1.67 · 0.004** | |

- **판정: M4 참고 — 기준 기기 아님.** 완료 기준(p50 P3-M 대비 +10 % 이내 · 주기적 10 ms 넘는 프레임 제거) **맞음** — 6a 전보다도 빠르다(레일 점·발자국을 묶은 몫).
- 중간 커밋: `3c2839e` low 3.277 · medium 3.384 / `f1cb69e` low 3.341 · 3.343 · medium 3.363 · 3.386 / 점 격자 고침 전 `49da70d` 3.207 · 3.317, `abeae4b` 3.265 · 3.364 — 같은 범위.
- 남은 느린 프레임(0.0 ~ 0.1 %) = 강조·번호가 바뀐 블록을 담은 **큰 레일 목록**(main) 하나를 다시 그리는 프레임(그 목록 점 전부 — 계측 ≈ 2.5 ms) + 칸 표시 다시 그림 —
  명령마다가 아니라 main 목록 블록이 바뀔 때만. 더 줄이려면 레일 점을 목록 단위가 아니라 보이는 구간만(스크롤 따라 다시) — P6 성능 다듬기 후보(결정 요청 아님 — 기준 안).

## 6. CR-K1 — UX-A07이 글자 수 범주 표를 직접 읽음(`ba06a80`)

- `tests/integration/ui/test_puzzle_translation_keys.gd`: 판정 규칙(rules 차례 · 상한 null = 길이 검사 없음 · `placeholder_chars`)을 `tools/development/text_limits.json`에서
  읽는다(`format`·`schema_version` 확인). 옛 `RULES`·`PLACEHOLDER_CHARS` 상수는 **판정에 쓰지 않는 대조용 사본으로 남겼다** — 도구 시험
  `tests/unit/tools/test_text_limits.gd`가 preload로 그 두 이름을 읽는다(지우면 그 시험 파일이 적재되지 않는다 — 소유 밖). → 변경 요청 CR-J2-1.
- 판별력: json `button` ko 상한 6 → 3이면 UX-A07 실패("실행 중" 4 > 3 등), `placeholder_chars` 2 → 3이면 UX-A07 + 세는 법 시험 실패(변이 J07·J08).

## 7. 변이 표(판별력 — 커밋한 깨끗한 트리에서, 스크래치 변이 실행기: 파일 한 곳을 글자 그대로 바꿈 → 그 시험 파일만 GdUnit headless → 되돌림)

| # | 결함(다시 넣은 것) | `파일` | 시험 | 잡혔나(실패 출력) |
|---|---|---|---|---|
| J01b | K-D1 그대로(Compact도 칩 글·여백 8/12 — 고치기 전 코드; `abeae4b` 뒤 다시 돌림) | `presentation/editor/program_area_view.gd` | UX-A01 `test_hit_areas_min_size` | 잡힘 — `1280x720/ko/coding_editor:running: …/Header/Redo hit area 54.0x64.0 < 64x64` · en `11.0x64.0` + 두 언어 `… is pushed outside the program area` |
| J01 | 칩 글만 다시 보임(그때 여백 20 — 더 넓음, `49da70d` 트리) | 같은 파일 | 같은 시험 | 잡힘 — ko `Redo hit area 34.0x64.0` · **en은 ↷가 다 밀려 크기 줄 없음** → 새 단언 `en/coding_editor:running: …/Redo is pushed outside the program area` |
| J02 | 반영마다 머리·레일 목록 전부 다시 그림(`_apply_marks` 늘 전체) | `presentation/editor/block_editor.gd` | `test_run_view_redraw.gd` ①·② | 잡힘 — `Expecting: '[dots:a, head:a1]' but was '[dots:a, dots:b, dots:main, head:a, head:a1, …, head:r]'` |
| J03 | 강조가 바뀌어도 레일 점 목록을 다시 그리지 않음(덜 그림) | 같은 파일 | ① | 잡힘 — `Expecting: '[dots:a, head:a1]' but was '[head:a1]'` |
| J04 | 실행 번호가 바뀌어도 목록을 다시 그리지 않음 | 같은 파일 | ② | 잡힘 — `Expecting: '[dots:a, dots:main]' but was '<empty>'` |
| J05 | 같은 발자국 길도 다시 그림 | `presentation/hud/overlay_marks.gd` | ③ | 잡힘 — `Expecting: 1 but was 2`(draw 신호 수) |
| J06 | 검증 실패 글 뒤 같은 상태 `show_state`가 되돌리지 않음 | `presentation/editor/control_bar.gd` | ④ | 잡힘 — `Expecting: 'core.ui.status.ready' but was 'core.validate.cheer'` |
| J07 | json `button` ko 상한 6 → 3 | `tools/development/text_limits.json` | UX-A07 | 잡힘 — `ko core.ui.edit_locked [button] 4 chars > 3: 실행 중` 등 |
| J08 | json `placeholder_chars` 2 → 3 | 같은 파일 | UX-A07 · `test_limits_counting_rules` | 잡힘 — `Expecting: 13 but was 14` |
| J09 | 스크롤 사각형이 바뀌어도 격자·베일을 다시 그리지 않음(고치기 전 꼴) | `presentation/editor/program_area_view.gd` | ⑤ `test_program_grid_follows_the_scroll_rect` | 잡힘 — `Expecting: '[P: (12.0, 84.0), S: (776.0, 756.0)]' but was '[P: (12.0, 8.0), S: (0.0, 0.0)]'`(격자를 크기 0 사각형으로 — 고치기 전에 격자가 안 보이던 바로 그 꼴) · `Expecting: 992 but was 0` |
| J10 | 격자를 처음 한 번만 만듦(사각형이 바뀌어도 그대로) | 같은 파일 | ⑤ | 잡힘 — 같은 꼴 |
| J11 | "n번째"가 바뀌어도 상태 칩 글 맞춤을 다시 하지 않음(`0e175d9` 고치기 전 꼴) | `presentation/editor/control_bar.gd` | ⑥ `test_control_bar_refits_status_text_when_the_counter_grows` | 잡힘 — `n=88: fitted text Running · step 88 is 197 px in a 188 px label (stale fit)` · n=8888 228 px · n=888888 259 px |
| (측정) | 칸 표시·레일 점을 모양마다 그림(고치기 전 코드) | `overlay_marks.gd` · `block_view.gd` | 진단 draw call 나누기 + 벤치 draw call | 고치기 전 568 · 355 → 고친 뒤 3 · 14(부분 몫) · 벤치 draw call 1,601 → 452(low) — headless 시험으로는 draw call을 볼 수 없어 측정으로 판별 |

모두 실패 출력을 직접 확인했다(19:4x ~ 20:1xZ). 끝난 뒤 `git status` 깨끗(변이 되돌림). 스크립트 적재 오류(`Parse Error`·`Failed to load script`) 없음.
J06 출력의 GdUnit 원문은 기대·실제 글을 글자 단위 차이 꼴로 섞어 찍는다 — 표는 나눠 적었다.

## 8. Windows 측정 zip(커밋 안 함) · HOWTO

- 템플릿 tpz = 이전 작업자 작업 폴더 사본을 APFS 복제(`cp -c`) — `SHA512-SUMS.txt`는 `--step fetch`가 공식 릴리스에서 새로 받음 → `verify` **sha512 match=true**
  (SHA-256 `f298490b…248011`) → `install` → 마지막 코드 커밋에서 `macos-local`(PASS — 5절 측정 빌드) → `export`(PASS, 알려진 무해 줄 6).
- **`build/windows_bench/BoKo_bench_windows_0e175d9.zip` — 43,099,524 B, SHA-256 `66af8c0ce64d4b9767f643c100a774aa559e9aff920a4b9a54e43e3d5c0c5765`** ·
  `build_info.json` 커밋 `0e175d9` · `git_dirty: false` · `git_untracked: []` · zip 안 `unzip -t` 이상 없음 · `BoKo_bench.exe` `d34d36f3…`(옛 zip과 같은 공식 템플릿) ·
  **PCK `a5023a21…5db0` = 같은 커밋 macOS 벤치 빌드 PCK**. 커밋하지 않았다(`build/` git 제외). 빌드하는 동안 커밋 안 한 문서는 트리 밖에 잠시 두어 dirty false를 지킴.
- 중간에 네 번 만들었다가 버림(그 뒤 코드 커밋이 있어서): `…_49da70d.zip` · `…_abeae4b.zip` · `…_f1cb69e.zip` · `…_3c2839e.zip` — 마지막 것만 HOWTO에.
- `docs/release/perf/WINDOWS_BENCH_HOWTO.md`: 파일 이름·크기·SHA-256·커밋만(개발자 절 "그때의 zip" 줄에 P3-J2 커밋·PCK).

## 9. 실제로 돌린 명령과 결과

| 때(UTC) | 명령 | 결과 |
|---|---|---|
| 19:19 | `cp -c`(tpz) → `tools/development/build_windows_bench.sh --step fetch` → `verify` → `install` → `macos-local`(`e4b4d57`) | 모두 PASS(sha512 일치) |
| 19:22 ~ 19:27 | 원인 가르기 1회차 low — 변형 A·B·C·D(`run_bench.sh` 측정 기록 3절 인수) | 4/4 COMPLETED · 창 그림 · 1절 표 |
| 19:27 ~ 19:31 | 진단(커밋 안 함): draw call 나누기 6a 전·뒤 · 계측 6a 뒤 | 칸 표시 114 → 568 · 느린 프레임 안 = 머리 300·레일 점 149 다시 그림 |
| 19:31 ~ 19:43 | 고침 1·2 변형 빌드 측정 · `tools/ci/g --headless --script res://tools/ci/check_scripts.gd`(스크래치 트리) | low p50 3.85 → 3.33 · `CHECK files=433 errors=0` |
| 19:4x | GdUnit `-a res://tests/integration/ui -a res://tests/integration/coding -a res://tests/unit/presentation`(K-D1 줄 지운 트리) | **261/261 통과**(UX-A01 예외 0 포함) |
| 19:4x | GdUnit `test_run_view_redraw.gd` · `test_puzzle_translation_keys.gd` · `test_text_limits.gd` | 통과(새 시험 4 → 5 · UX-A07 json · 대조 시험 그대로) |
| 19:4x ~ 20:1x | 변이 J01~J11 · J01b(7절) | **12/12 잡힘** · 끝난 뒤 `git status` 코드 변화 없음 |
| 19:55 · 20:09 · 20:17 · 20:22 · 20:38 · 21:04 | 같은 커밋 macOS 벤치 빌드 + 기록 명령 low·medium × 3(`49da70d` · `abeae4b` · `f1cb69e` ×2 · `3c2839e` · `0e175d9`) → `python3 -I tools/development/summarize_bench.py <세션>/runs <출력>` | 모두 6/6 COMPLETED · 창 그림 6/6 · MC-1·MC-2 6/6 · 기록 = 마지막(5절) |
| 20:0x | 원인 가르기 2회차(medium · low) | 8/8 COMPLETED |
| 20:15 · 20:28 | 진단: 화면 숨겼다 다시 보이기(`49da70d` · `f1cb69e`) | 450 → 977 · 450 → 450 |
| 20:28 | 스크래치 창 시험 `tools/ci/g --windowed --resolution 1280x720 … GdUnitCmdTool … -a res://tests/ui/<임시>`(그림 두 장, 끝나고 임시 파일 지움) | 1/1 통과 · `window_can_draw` true · 2절 그림 |
| 20:30 | 첫 headless CI `tools/ci/run_ci.sh --phase 3`(`3249145`) | C3 L1 실패 — `LAYER_VIOLATION … R-19 flush`(CanvasBatch 내보내기 이름) → 중단, `3c2839e`에서 이름 바꿈 |
| 20:43 · 20:51 | headless · 창 CI(`3c2839e`) | headless = R3만(창 9) · 창 = **UX-A03 실패**(실행 중 상태 칩 글 잘림 192 > 188 — 내 회귀, 4절 ⑤) + W1 P2 그리기 4 → `0e175d9`에서 고침 |
| 21:09 ~ 21:17 | **headless CI** `tools/ci/run_ci.sh --phase 3`(깨끗한 트리 `0e175d9`) | run **`20261207T210924Z-0e175d9-wk6f`** · `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3만**(`not_executed=9 failed=0` — 창 모드 ID ES-T05·IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02·SCN-03·UX-A03·UX-A09) · **R1 `required=428 missing=0`** · R2 dup 0·orphan 0 · V3 `CHECK files=434 errors=0` · V6·V11 testcase **1064** · **L1 `violations=0 files=460`** · **R4 `planned_total=656`** · **G1 `commit=0e175d98b0b2 dirty=False`** · M1~M7·S1 해당 없음(모듈 CLI = P4) · `required_tests.json`: required 428 · found 428 · executed_passed 419 · missing [] · failed [] · C6 473,899 ms |
| 21:17 ~ 21:30 | **창 CI** `ioreg … CGSSessionScreenIsLocked` = Yes → `tools/ci/run_ci.sh --phase 3 --windowed`(같은 트리) | run **`20261207T211736Z-0e175d9-c0jk`** · `CI_VERDICT RESULT: FAIL failed_checks=1` = **W1만**: testcase 14 중 P2 그리기 suite 4개(`test_perf_windowed.gd` 2 "the W1 window did not draw" · `test_explore_visuals.gd` 2 "window never drew a frame (can_draw=false)") — 잠긴 화면의 알려진 모습 → **창 실행 대기** · **R3 pass**(`not_executed=0 failed=0` — UX-A03 행렬 포함 P3 창 ID 9개 모두 통과) · R1 required 428 · **executed_passed 428/428** · R4 656 · G1 깨끗 · C6 474,646 ms · W1 162,276 ms |
| (마지막) | 문서 R1 `python3 docs/_shared/review/r1/run_all.py > <로그> 2>&1; echo $?` · R2 `python3 docs/_shared/review/r2/run_all.py > <로그> 2>&1; echo $?`(이 메모 마지막 고침 트리) | R1 `exit=0` · `checks=192 passed=192 findings=0 (CRITICAL 0 / MAJOR 0 / MINOR 0)` · **R1 ALL PASS** · R2 `exit=0`(`r2/out` 추적 파일 변화 없음) |

## 10. 변경 요청(소유 밖 — 고치지 않았다)

| # | 대상(소유) | 무엇 | 왜 |
|---|---|---|---|
| CR-J2-1 | `tests/unit/tools/test_text_limits.gd`(도구 시험 — P3-K 몫) | `test_text_limits_match_the_ux_a07_rules`(RULES 대조 부분)·`A07.PLACEHOLDER_CHARS` 대조 **지움 가능** — 그 뒤 UX-A07 파일의 대조용 사본 `RULES`·`PLACEHOLDER_CHARS`도 지운다(화면 시험 소유자) | CR-K1 끝 — UX-A07이 json을 직접 읽는다(6절). 지금은 그 시험이 preload로 두 이름을 읽어 사본을 못 지움 |
| CR-J2-2 | `tools/development/ui_check.gd`(검사 도구) | 자르는 조상이 **넘겨 보는 스크롤(ScrollContainer)이 아닌데** 다 가려진 누를 것은 판정 밖으로 빼지 말고 실패로(또는 따로 줄) — 팔레트처럼 쪽 넘김으로 보이는 영역은 예외 표 | CR-F4 보이는 사각형 규칙의 사각지대: 변이 J01에서 en ↷가 다 밀려 크기 검사가 보지 못했다. 지금은 UX-A01 함수 안 단언이 프로그램 영역 머리줄만 지킨다(2절) |
| CR-J2-3 | `docs/game-design/UI_UX_SPEC.md` §9.3 L-3 행 · §11.2 UX-A07 행(정본 작업자 · Queen) | "UX-A07은 아직 `RULES` 사본" → "UX-A07이 `text_limits.json`을 직접 읽는다(Queen D-067 CR-K1, P3-J2)" | 이번 지시는 UI_UX_SPEC에서 K-D1·K-Q3 줄만 허락 — 그 두 줄은 손대지 않았다 |
| CR-J2-4 | `tools/development/summarize_bench.py`(측정 도구 — 선택) | 실행별 "10 ms 넘는 프레임 수·%"(와 몰림 간격) 칸 | 이번 회귀의 주기적 끊김은 p50·p95로는 늦게 보였다 — 이번에는 스크래치 도구로 셈(`run_rows.json`) |

## 11. 결정 요청

없음 — 완료 기준을 맞췄고(5절) 뺀 표시가 없다. 참고(결정 아님): 남은 큰 레일 목록 다시 그리기(5절 끝)는 P6 성능 다듬기 후보 · 기준 기기 값은 새 zip(`BoKo_bench_windows_0e175d9.zip`)으로 PT-AB 재판정 때.
