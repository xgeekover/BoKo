# Phase 3 메모 — P3-D 도구·UI 정적 검사·착수 묶음 (작업자 메모, 정본 아님)

> 지시: `PHASE3_STEP2_BRIEF.md`(§2 소유 — 예외 `tests/unit/tools/test_project_settings.gd` PS-T08 · `assets/THIRD_PARTY.md` "자체 제작" 목록 · §3 시험·검증 ·
> §4 기록·보고 · §5 P3-D) + `PHASE3_PLAN.md`(작업 분해 P3-D 행 · "P3 착수 묶음 배치" D 몫 · 부록 A P3-D 6개 · 부록 C C-2·C-13) +
> `PHASE1_WAVE1_BRIEF.md` §2~§5. 배경: `PHASE2_NOTES_M.md`(N-M-02·03 · Q-M1) · `PHASE2_NOTES_AUTO.md`(Q-AUTO-2) · `PHASE2_NOTES_FX3.md`(Q-FX3-2) ·
> PERFORMANCE_PLAN v0.5.1 §3.1 MC-2. 정본: UI_UX_SPEC v0.4.4 §1.2·§3.3·§7·§8·§11.2 · TEST_PLAN v0.7.8 §2.1 X10 · §3.10 PS-T08.
> 형식: `N-D-xx` = 정본과 다르게 한 곳·보충.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `ff8976c`(지시 커밋) — 빨리 감기 불필요. 화면 잠김(`CGSSessionScreenIsLocked=Yes`) — 창 모드 실행(자동 대리 점검 등)은 잠김이 풀려야 함 |
| 0. 기준선 CI | 완료 | 커밋 `ff8976c` 깨끗한 트리 `run_ci.sh --phase 3` — 아래 "실행 기록" |
| 1. UI 정적 검사 도구 | 완료 | `tools/development/ui_check.gd`(라이브러리 + 글자 범위 CLI) |
| 2. UX-A 계획 시험 6개 | 완료(전부 통과) | `tests/integration/ui/test_screen_hit_areas.gd`(A01ⓥ·A02ⓥ·A06ⓥ) · `test_theme_tokens_fonts.gd`(A04·A05·A11) · 순회 도우미 `screen_tour.gd` |
| 3. 변이(UX-A) | 완료 | 아래 변이 표 1~6 |

## 만든 것

| 파일 | 하는 일 |
|---|---|
| `tools/development/ui_check.gd` | UX-A 판정 몸통(정적 함수) — `hit_controls`·`min_size_problems`(UX-R05·R08)·`rect_gap`·`spacing_problems`(UX-R06)·`primary_count`(UX-R01)·`theme_font_problems`·`control_font_problems`(UX-R09)·`contrast_ratio`(WCAG)·`to_lab`·`ciede2000`·`min_delta_e`(Machado 1.0, 선형 RGB)·`text_codepoints`·`missing_glyphs`·`core_catalog_texts`. class_name 없음(자립 G-5), presentation을 모른다(R-1·R-2 — 나무·Theme·글꼴·색은 부르는 쪽이 넘김). CLI = 카탈로그 전체 글자 ⊆ 동봉 글꼴 합집합(`UI_CHECK RESULT:`) |
| `tests/integration/ui/screen_tour.gd` | 실제 셸(ShellFixture)에서 `UIManager.SCREENS`·`MODALS`를 열거해 화면·상태마다 visit — 창 크기 `UIManager.window_size_override`(1920×1080 Regular · 1280×720 Compact) × ko·en. 상태 표 `states_of()`(시작 오류 2 · 설정 소리/언어 · 안내 · 확인), 표에 없는 화면은 인수 없이 한 상태 → 화면이 표에 더해지면 저절로 순회. + 토스트 |
| `tests/integration/ui/test_screen_hit_areas.gd` | **UX-A01** `test_hit_areas_min_size` · **UX-A02** `test_hit_area_spacing_no_overlap` · **UX-A06** `test_one_primary_action_per_screen` — 머리 주석 `P3 변형 — 원형은 P4·P6` |
| `tests/integration/ui/test_theme_tokens_fonts.gd` | **UX-A04** `test_theme_min_font_sizes`(테마 + 화면 순회) · **UX-A05** `test_token_contrast_ratios`(§7.1 쌍 · 실제 테마 버튼·글자 타입 · 블록 9색 · ΔE 보고 + S-4 재현 확인) · **UX-A11** `test_fonts_cover_catalog_glyphs`(모든 로케일 카탈로그 + xx ⊆ 테마의 모든 글꼴) |

## 변이 표 (판별력 — 변이를 넣고 그 suite만 돌림, 되돌림 확인)

| # | 대상 시험 | 변이 | 결과(실패 출력 한 줄) |
|---|---|---|---|
| 1 | UX-A01·A02 | `ui_check.gd` `HIT_MIN` 64 → 81 · `GAP_MIN` 12 → 25(경계 밀기) | `3 test cases \| 0 errors \| 2 failures` — `1280x720/ko/main_menu:default: Margin/…/Menu/Start hit area 448.0x80.0 < 81x81` · `1280x720/en/confirm:quit: …/Cancel and …/Confirm only 16.0 px apart (< 25)` |
| 2 | UX-A06 | `PRIMARY_VARIATIONS`에 `SelectedButton` 더함(설정 탭·언어 카드가 주 행동으로 셈) | `1 failures` — `1280x720/en/settings:language: 2 primary actions (want 0 — WF-11 §1 …)` |
| 3 | UX-A06 | 시험의 `want`를 늘 1로(NO_PRIMARY 예외 무시 — 조건 뒤집기) | `1 failures` — `1920x1080/ko/settings:sound: 0 primary actions (want 1)` |
| 4 | UX-A04 | `FONT_MIN` 22 → 23 | `test_theme_min_font_sizes FAILED` — `CaptionLabel.font_size font_size 22 < 23 (UX-R09 minimum)` · `1920x1080/ko/boot:default: Version font_size 22 < 23` |
| 5 | UX-A05 | `srgb_to_linear`가 감마를 풀지 않음(계산 고장) | `test_token_contrast_ratios FAILED` — `S-4 parity: ink on paper computes 5.012, spec says 14.49` (ΔE도 normal 11.64·protan 4.06 math-sensor로 어긋남) |
| 6 | UX-A11 | ko 카탈로그 `core.ui.ok`에 동봉 글꼴에 없는 `✕` 한 글자(데이터 고장) | `test_fonts_cover_catalog_glyphs FAILED` — `fonts().title lacks 1 glyph(s): U+2715 '✕' (ko:core.ui.ok)` |

변이 뒤 `git status`·`diff`로 원본과 같음 확인(변이는 작업 트리에서 그 suite 한 번만 — 커밋에 없음).

## 정본과 다르게 한 곳 · 보충 (N-D-xx)

- **N-D-01 (UX-A06 판정 대상)** — UX-R01 "한 화면에 주 행동 1개"를 그대로 하면 누를 것이 없는 화면(부팅 스플래시·토스트·P3 단계 0 빈 퍼즐 화면)과
  정본 와이어프레임에 주 행동이 없는 설정(WF-11 §1)이 실패한다. → ① 누를 컨트롤이 하나도 없는 화면 = 판정 대상 없음, 단 시험의 `NOTHING_TO_PRESS`
  표(근거)에 있어야 통과(새 빈 화면이 조용히 빠지지 않게) ② 와이어프레임에 주 행동이 없는 화면 = `NO_PRIMARY`(근거 — 지금 settings 하나), 0개여야 함.
  **Queen 결정 요청 Q-D1**: 설정 화면에 주 행동이 없는 것을 UX-R01 예외로 정본(§1.2 UX-R01 예외 목록)에 적을지.
- **N-D-02 (UX-A01 "편집기 보조 ≥ 48"의 표시)** — 정본은 보조 대상(삽입 지점·파라미터 칩·식 슬롯)을 말로만 정한다. 검사기는 그룹
  `&"ui_aux_target"`(`ui_check.gd` `AUX_GROUP`)에 든 컨트롤만 48로 본다 → **P3-F(블록 편집기)는 그 컨트롤을 이 그룹에 넣어야 한다**(넣지 않으면 64로 잰다 —
  더 엄한 쪽). 누를 수 있는 컨트롤 = BaseButton·Slider·SpinBox·LineEdit·TextEdit·ItemList·Tree·TabBar + 포커스를 받는 컨트롤(블록 타일 같은 사용자
  컨트롤) + 그룹. 엔진 내부 자식(스크롤바)은 따로 세지 않는다.
- **N-D-03 (UX-A02 제어 바 16)** — "퍼즐 하단 제어 바 ≥ 16"은 두 컨트롤이 모두 Theme 변형 `ControlBarButton`·`RunButton`(§7.8)일 때. P3-V가 제어 바
  버튼에 이 변형을 쓰면 자동으로 16을 잰다.
- **N-D-04 (UX-A05 값의 출처)** — §7.1 토큰은 코드 `UiTokens`에 있으면 그 값(지금 11쌍 중 일부 토큰), 없는 토큰(warn.yellow·danger·program.bg·고대비 ·
  블록 9색 — 아직 코드에 없음, P3-F/V·P4)은 정본 표의 값. 코드에 생기면 저절로 코드 값을 잰다. 블록 색이 BlockStyles(§7.8)로 생기면 그 값을 읽게 시험을
  고쳐야 한다(지금은 정본 사본) — 단계 3 소유자에게 알림.
- **N-D-05 (UX-A05 ΔE "보고")** — 보고(`UX_A05_DELTA_E` 줄) + 옮긴 계산이 정본 §7.2 S-4 실측값을 그대로 내는지 확인(대비 0.01 · ΔE 0.05 안, 최소 쌍
  이름 같음). 실측: normal 14.36 condition–sensor · protan 8.69 function–variable · deutan 9.85 condition–sensor · tritan 5.73 condition–variable
  (정본 14.4·8.7·9.9·5.7). Machado 행렬은 **선형 RGB**에 곱해야 S-4와 같다(감마 RGB에 곱하면 deutan 13.3 등 — 스크래치 비교).
- **N-D-06 (UX-A04 범위)** — 글자 크기 `large`(×1.2)·고대비 테마는 ThemeOptions(P4)가 없어 기본 테마만 잰다.
- **N-D-07 (UX-A11 범위)** — 모듈 카탈로그(`modules/*/localization`)는 P4(지금 모듈 0). P1 선행 시험 `tests/unit/localization/test_font_coverage.gd`(ID 없음)는
  소유 밖이라 그대로 두었다 — UX-A11이 같은 검사를 테마 글꼴 전부로 한다(겹침 정리는 그 파일 소유자에게).

## 실행 기록

| 시각(UTC) | 명령 | 결과 |
|---|---|---|
| 09:12 | `tools/ci/run_ci.sh --phase 3`(커밋 `ff8976c` 깨끗한 트리 — 기준선) | run `20261207T091242Z-ff8976c-t9qf` — `CI_VERDICT RESULT: FAIL failed_checks=2`: **R1**(required 428 · missing 301 — P3 계획 ID 전부) · **R3**(`not_executed` 5 = IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02 — P1·P2 창 모드 ID, `--windowed` 없이 돌려서. 기준선부터 있는 실패, 내 ID 아님). 나머지 pass(G1 `dirty=False`). **C6 406 s**(406,329 ms) |
| 09:2x | `godot --headless -s tools/development/ui_check.gd`(격리 HOME) | `UI_CHECK RESULT: PASS missing=0 chars=322 fonts=3`(Jua 21자 없음 — 대체 글꼴이 그림) |
| 09:3x | `run_tests.sh --add res://tests/integration/ui/test_screen_hit_areas.gd` | `3 test cases \| 0 errors \| 0 failures` |
| 09:4x | `run_tests.sh --add res://tests/integration/ui/test_theme_tokens_fonts.gd` | `3 test cases \| 0 errors \| 0 failures` |
