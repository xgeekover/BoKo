# Phase 3 메모 — P3-D 도구·UI 정적 검사·착수 묶음 (작업자 메모, 정본 아님)

> 지시: `PHASE3_STEP2_BRIEF.md`(§2 소유 — 예외 `tests/unit/tools/test_project_settings.gd` PS-T08 · `assets/THIRD_PARTY.md` "자체 제작" 목록 · §3 시험·검증 ·
> §4 기록·보고 · §5 P3-D) + `PHASE3_PLAN.md`(작업 분해 P3-D 행 · "P3 착수 묶음 배치" D 몫 · 부록 A P3-D 6개 · 부록 C C-2·C-13) +
> `PHASE1_WAVE1_BRIEF.md` §2~§5. 배경: `PHASE2_NOTES_M.md`(N-M-02·03 · Q-M1) · `PHASE2_NOTES_AUTO.md`(Q-AUTO-2) · `PHASE2_NOTES_FX3.md`(Q-FX3-2) ·
> PERFORMANCE_PLAN v0.5.1 §3.1 MC-2. 정본: UI_UX_SPEC v0.4.4 §1.2·§3.3·§7·§8·§11.2 · TEST_PLAN v0.7.8 §2.1 X10 · §3.10 PS-T08 · GAME_DESIGN v0.4.2 §4.1.3.
> 형식: `N-D-xx` = 정본과 다르게 한 곳·보충.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `ff8976c`(지시 커밋) — 빨리 감기 불필요. 화면 잠김(`CGSSessionScreenIsLocked=Yes` — 작업 내내) |
| 0. 기준선 CI | 완료 | `ff8976c` 깨끗한 트리 `run_ci.sh --phase 3` — C6 406 s(아래 실행 기록) |
| 1. UI 정적 검사 도구 | 완료 | `tools/development/ui_check.gd`(라이브러리 + 글자 범위 CLI) · 단위 시험 `tests/unit/tools/test_ui_check.gd`(6) — `a8b5bfc`·`01f54ba` |
| 2. UX-A 계획 시험 6개 | 완료(전부 통과) | `tests/integration/ui/test_screen_hit_areas.gd`(A01ⓥ·A02ⓥ·A06ⓥ) · `test_theme_tokens_fonts.gd`(A04·A05·A11) · 순회 도우미 `screen_tour.gd` |
| 3. Q-1 메시 상한 일치 | 완료 | `test_asset_check.gd::test_mesh_budgets_match_perf_budgets_json` |
| 4. Q-2 PS-T08 넓힘 | 완료 | `test_project_settings.gd::test_third_party_ledger_complete`(C-13) — 대장 고칠 것 없음(지금 파일 모두 덮임) |
| 5. Q-M1 · N-M-02 · N-M-03 | 완료 | `run_bench.sh`·`run_matrix.sh`·`build_windows_bench.sh` + `test_bench_launcher.gd`(5 → 7 시험) — `01f54ba` |
| 6. Q-AUTO-2 | 완료 | `auto_playcheck/pc_contract.gd` + `test_playcheck_contract.gd`(2) — `edf055f` |
| 7. Q-FX3-2 | 완료(창 실행 확인 대기) | `analyze_playcheck.py` cam_close + 고장 시험 M14 + 파이썬 시험 4개(20 → 24), 감싸기 하한 18 → 24 — `edf055f`. 실제 창 자동 점검으로 M14 확인은 화면 잠김으로 못 함(아래) |
| 8. 변이 | 완료 | 아래 변이 표 1~21 |
| 9. 게이트 CI | 완료 | `b2d1dc1` 깨끗한 트리 — R1·R3만 실패(R3 = 기준선과 같은 창 모드 5개), 내 ID 6개 소스·실행·통과. C6 406 → 476 s |

## 만든 것 · 바꾼 것

| 파일 | 하는 일 |
|---|---|
| `tools/development/ui_check.gd` (새) | UX-A 판정 몸통(정적 함수) — `hit_controls`·`min_size_problems`(UX-R05·R08)·`rect_gap`·`spacing_problems`(UX-R06)·`primary_count`(UX-R01)·`theme_font_problems`·`control_font_problems`(UX-R09)·`contrast_ratio`(WCAG 2.x)·`to_lab`·`ciede2000`·`min_delta_e`(Machado 2009 1.0, 선형 RGB)·`text_codepoints`·`missing_glyphs`·`core_catalog_texts`. class_name 없음(자립 G-5), presentation을 모른다(R-1·R-2 — 나무·Theme·글꼴·색은 부르는 쪽이 넘김). CLI = Core 카탈로그 전체 글자(+ xx) ⊆ 동봉 글꼴 합집합(`UI_CHECK RESULT: PASS missing=0 chars=322 fonts=3`) |
| `tests/integration/ui/screen_tour.gd` (새) | 실제 셸에서 `UIManager.SCREENS`·`MODALS`를 열거해 화면·상태마다 visit — 창 크기 `UIManager.window_size_override`(1920×1080 Regular · 1280×720 Compact) × ko·en. 상태 표 `states_of()`(시작 오류 2 · 설정 소리/언어 · 안내 · 확인), 표에 없는 화면은 인수 없이 한 상태 → 표에 화면이 더해지면 저절로 순회. + 토스트. `open_shell()` = 메인 메뉴까지 벽시계 상한 기다림(N-D-08) |
| `tests/integration/ui/test_screen_hit_areas.gd` (새) | **UX-A01** `test_hit_areas_min_size` · **UX-A02** `test_hit_area_spacing_no_overlap` · **UX-A06** `test_one_primary_action_per_screen` — 머리 주석 `P3 변형 — 원형은 P4·P6` |
| `tests/integration/ui/test_theme_tokens_fonts.gd` (새) | **UX-A04** `test_theme_min_font_sizes`(테마 + 화면 순회) · **UX-A05** `test_token_contrast_ratios`(§7.1 쌍 · 실제 테마 버튼·글자 타입 · 블록 9색 · ΔE 보고 + S-4 재현 확인) · **UX-A11** `test_fonts_cover_catalog_glyphs`(모든 로케일 카탈로그 + xx ⊆ 테마의 모든 글꼴) |
| `tests/unit/tools/test_ui_check.gd` (새, ID 없음) | 판정 몸통 경계 — 보조 48·제어 바 16·겹침·주 행동 너비·글자 크기 덮어쓰기·CIEDE2000(Sharma·Wu·Dalal 2005 표 1의 4쌍)·CLI |
| `tests/unit/tools/test_asset_check.gd` | + `test_mesh_budgets_match_perf_budgets_json`(Q-1 — 분류 이름 대응 `BUDGET_KEY_OF` · budgets.json에만 있는 키 `BUDGET_ONLY` · 분류 없음 기본값 = hub_building) |
| `tests/unit/tools/test_project_settings.gd` | PS-T08 = `addons/**`·`assets/**` 모든 파일(`.import`·`.uid`·`.gitkeep`·숨김 제외)이 서드파티 표 행(`/`로 끝나면 폴더) 또는 "자체 제작" 접두어 + 표 행은 실제 파일·폴더를 가리킴 |
| `tests/performance/launcher/run_bench.sh` | Q-M1: macOS MC-2 = `iostat -n 0 -C -w <표본> -c 2` 둘째 줄 → 100 − id(측정 전 10 s 평균 CPU 사용률) ≤ `--cpu-max-pct`(15), Linux = 1분 load ≤ `--load-max`(1.0). conditions.json `mc2_metric`·`cpu_load_pct_10s_before`·`load_max_pct`·`cpu_sample_s`·`load_avg_1m_record`(기록만). 기다림 주기는 표본 시간을 뺀 쉼. 시험 주입 `--cpu-override`·`--mc2-metric`·`--cpu-sample-s`. N-M-02: `--out`·`--home` 절대 경로 |
| `tests/performance/launcher/run_matrix.sh` | 새 MC-2 인수 전달 · plan.json `mc.mc2_metric`·`cpu_max_pct`·`cpu_sample_s` · conditions_session.txt `load_metric`·`load_cpu_pct_10s`(요약 도구가 읽는 `load` 줄) · N-M-02: `--out`·`--resume` 절대 경로, 없는 `--resume` = 종료 2 |
| `tools/development/build_windows_bench.sh` | N-M-03: `check_export_log` 한 함수(오류 줄 → FAIL · 알려진 무해 줄 셈)를 export·macos-local이 함께, macos-local build_info.json `export_log_known_harmless_lines` = 실제 수(전 0 고정). 시험용 `--step check-log --log F` |
| `tests/unit/tools/test_bench_launcher.gd` | CPU 지표로 다시 씀(주입 `_calm()`) + MC-2 경계 15/15.5 · `--cpu-max-pct` · Linux load 경로 · 못 읽은 값 −1 · 실제 `iostat` 1 s 표본 + 새 시험 `test_relative_out_resume_and_home_become_absolute`(N-M-02) · `test_export_log_check_is_shared_by_export_and_macos_local`(N-M-03) |
| `tools/development/auto_playcheck/pc_contract.gd` (새) | Q-AUTO-2: 도구가 덕 타이핑으로 기대는 이름 목록(노드 경로·find_child·이름 앞·스크립트 상수 19·메서드 8묶음·신호 3묶음) |
| `tests/unit/tools/test_playcheck_contract.gd` (새, ID 없음) | ① 도구 글(`call`·`has_method`·`connect`·`has_signal`·`get_node_or_null`·`find_child`·`consts.get`/`const_*`·`begins_with`) ↔ 목록 완전성(빠짐·남는 줄 0) ② 셸 메인 메뉴 「탐험 시험」(T13 — 도구와 같은 길)으로 연 시험 허브·플레이어·카메라·NPC·리그·InputManager·AudioManager에 실제로 있음 |
| `tools/development/auto_playcheck/analyze_playcheck.py` | Q-FX3-2: `cam_close` = 카메라 ↔ (발밑 + 0.6 m) < 1.0 m(CANON — GAME_DESIGN §4.1.3 v0.4.1 ②), 제외 = 낙하 복귀 중(rc)·카메라 멈춤(ch)·복귀 스냅 틱(FX3 측정 식과 같음) → 03-1 행, 심각도 "중". **다른 문턱·검출기·고장 시험은 그대로** |
| `tools/development/auto_playcheck/pc_mutations.gd` | 고장 시험 `M14_camera_on_chest`(카메라 컨트롤러 멈춤 + 가슴 0.5 m 뒤, 되돌리는 구간에서 1 s 기다림) → 기대 cam_close |
| `tests/unit/tools/test_auto_playcheck_analysis.py` | + `CamCloseTests` 4개(경계 1.0 정확히 = 통과 · 0.999 검출 · rc·ch·복귀 스냅 제외 · M14 창 통과/고장 · 기준선 오탐 · 03-1 믿음/안 믿음 · analyze 끝까지) → Ran 24 |
| `tests/unit/tools/test_auto_playcheck_python_suite.gd` | `MIN_TESTS` 18 → **24**(N-D-10) |

## 변이 표 (판별력 — 변이를 넣고 그 suite만 돌림, 원본 되돌림을 `diff`/`git diff`로 확인, 커밋에 없음)

| # | 대상 시험 | 변이 | 결과(실패 출력 한 줄) |
|---|---|---|---|
| 1 | UX-A01·A02 | `ui_check.gd` `HIT_MIN` 64 → 81 · `GAP_MIN` 12 → 25(경계 밀기) | `3 test cases \| 0 errors \| 2 failures` — `1280x720/ko/main_menu:default: Margin/…/Menu/Start hit area 448.0x80.0 < 81x81` · `1280x720/en/confirm:quit: …/Cancel and …/Confirm only 16.0 px apart (< 25)` |
| 2 | UX-A06 | `PRIMARY_VARIATIONS`에 `SelectedButton` 더함 | `1 failures` — `1280x720/en/settings:language: 2 primary actions (want 0 — WF-11 §1 …)` |
| 3 | UX-A06 | 시험의 `want`를 늘 1로(NO_PRIMARY 무시 — 조건 뒤집기) | `1 failures` — `1920x1080/ko/settings:sound: 0 primary actions (want 1)` |
| 4 | UX-A04 | `FONT_MIN` 22 → 23 | `CaptionLabel.font_size font_size 22 < 23 (UX-R09 minimum)` · `1920x1080/ko/boot:default: Version font_size 22 < 23` |
| 5 | UX-A05 | `srgb_to_linear`가 감마를 풀지 않음 | `S-4 parity: ink on paper computes 5.012, spec says 14.49`(ΔE도 normal 11.64 · protan 4.06 math-sensor) |
| 6 | UX-A11 | ko `core.ui.ok`에 동봉 글꼴에 없는 `✕`(데이터) | `fonts().title lacks 1 glyph(s): U+2715 '✕' (ko:core.ui.ok)` |
| 7 | PS-T08 | 대장에서 `assets/ui/icons/blocks/` 자체 제작 줄 지움 | `not in assets/THIRD_PARTY.md …: assets/ui/icons/blocks/compare_equal.svg` |
| 8 | PS-T08 | 서드파티 폴더 줄(`addons/gdUnit4/`)을 정확히 같은 경로만으로(경계) | `addons/gdUnit4/LICENSE` … 없음으로 실패 |
| 9 | Q-1 | `asset_check.gd` tree 300 → 301 | `prop_tree: asset_check 301 != budgets.json hub_tree 300` |
| 10 | Q-1 | 시험 대응 표에서 `prop_rock` 지움 | `asset_check class prop_rock has no budgets.json key in BUDGET_KEY_OF` · `budgets.json triangles.hub_rock has no asset_check class` |
| 11 | Q-M1 | `run_bench.sh` macOS 기본 MC-2 지표를 load로(옛 동작) | `test_mc1_… FAILED` — `Expecting 'cpu_pct_10s' but was 'load_1m'`(실제 표본) |
| 12 | Q-M1 | MC-2 비교 `<=` → `<`(경계) | `test_mc2_… FAILED` — 15 %에서 `mc2=ok` 없음 |
| 13 | N-M-02 | `run_matrix.sh` `--out` 절대 경로 바꾸기 지움 | `test_relative_out_resume_and_home_become_absolute FAILED`(relative HOME) |
| 14 | N-M-03 | 무해 줄 정규식 `preset.[012]` → `[0123]` | `test_export_log_check_… FAILED`(preset.3 줄이 통과) |
| 15 | Q-AUTO-2 | 도구가 목록에 없는 경로 사용(`pc_probe` `^"HouseTrim"` → `^"HouseTrims"`) | `node path 'HouseTrims' used at pc_probe.gd:135 is not in pc_contract.gd` |
| 16 | Q-AUTO-2 | 게임 쪽 이름 바뀜(`player_controller.gd` `CloudPuff` → `CloudPuffX` — 남의 파일, 실행 한 번 뒤 되돌림) | `player has no node CloudPuff` |
| 17 | Q-FX3-2 | `cam_close` 비교 `<` → `<=`(경계) | `FAIL: test_cam_close_boundary_and_exclusions … [6, 7, 8, 26] != [6, 7, 26]` |
| 18 | Q-FX3-2 | 낙하 복귀 중(rc) 제외를 지움 | `… [6, 7, 11, 26] != [6, 7, 26]` |
| 19 | 하한(감싸기) | 파이썬 시험 하나를 조용히 뺌(`def _off_…`) | `test_playcheck_analyzer_python_tests_pass FAILED` — `Expecting to be greater than or equal: 24 but was 23` |
| 20 | (검사기) | — 단위 시험 `test_ui_check.gd`는 지금 화면에 없는 경계(48·16·겹침·좁은 주 행동·덮어쓴 글자)를 양쪽에서 확인 | (변이 1·2·4·5가 같은 함수를 고장 냄) |

## 정본과 다르게 한 곳 · 보충 (N-D-xx)

- **N-D-01 (UX-A06 판정 대상)** — UX-R01 "한 화면에 주 행동 1개"를 그대로 하면 누를 것이 없는 화면(부팅 스플래시·토스트·P3 단계 0 빈 퍼즐 화면)과
  정본 와이어프레임에 주 행동이 없는 설정(WF-11 §1)이 실패한다. → ① 누를 컨트롤이 하나도 없는 화면 = 판정 대상 없음, 단 시험의 `NOTHING_TO_PRESS`
  표(근거)에 있어야 통과(새 빈 화면이 조용히 빠지지 않게) ② 와이어프레임에 주 행동이 없는 화면 = `NO_PRIMARY`(근거 — 지금 settings 하나), 0개여야 함.
  → Queen 결정 요청 Q-D1.
- **N-D-02 (UX-A01 "편집기 보조 ≥ 48"의 표시)** — 정본은 보조 대상(삽입 지점·파라미터 칩·식 슬롯)을 말로만 정한다. 검사기는 그룹
  `&"ui_aux_target"`(`ui_check.gd` `AUX_GROUP`)에 든 컨트롤만 48로 본다 → **P3-F(블록 편집기)는 그 컨트롤을 이 그룹에 넣어야 한다**(넣지 않으면 64로 잰다 —
  더 엄한 쪽). 누를 수 있는 컨트롤 = BaseButton·Slider·SpinBox·LineEdit·TextEdit·ItemList·Tree·TabBar + 포커스를 받는 컨트롤(블록 타일 같은 사용자
  컨트롤) + 그룹. 엔진 내부 자식(스크롤바)은 따로 세지 않는다.
- **N-D-03 (UX-A02 제어 바 16)** — "퍼즐 하단 제어 바 ≥ 16"은 두 컨트롤이 모두 Theme 변형 `ControlBarButton`·`RunButton`(§7.8)일 때. P3-V가 제어 바
  버튼에 이 변형을 쓰면 자동으로 16을 잰다. 주 행동(UX-A06·UX-R08) = 변형 `PrimaryButton`·`RunButton`.
- **N-D-04 (UX-A05 값의 출처)** — §7.1 토큰은 코드 `UiTokens`에 있으면 그 값(14쌍 중 10쌍 이상이 코드 값 — 시험이 하한을 단언), 없는 토큰(warn.yellow·danger·
  program.bg·고대비·블록 9색 — 아직 코드에 없음, P3-F/V·P4)은 정본 표의 값. 코드에 생기면 저절로 코드 값을 잰다(상수 이름 = 토큰 이름 대문자·`.`→`_`).
  블록 색이 BlockStyles(§7.8)로 생기면 그 값을 읽게 시험을 고쳐야 한다(지금은 정본 사본) — 단계 3 소유자에게 알림.
- **N-D-05 (UX-A05 ΔE "보고")** — 보고(`UX_A05_DELTA_E` 줄) + 옮긴 계산이 정본 §7.2 S-4 실측값을 그대로 내는지 확인(대비 0.01 · ΔE 0.05 안, 최소 쌍
  이름 같음). 실측: normal 14.36 condition–sensor · protan 8.69 function–variable · deutan 9.85 condition–sensor · tritan 5.73 condition–variable
  (정본 14.4·8.7·9.9·5.7). Machado 행렬은 **선형 RGB**에 곱해야 S-4와 같다(감마 RGB에 곱하면 deutan 13.3 등 — 스크래치 비교).
- **N-D-06 (UX-A04 범위)** — 글자 크기 `large`(×1.2)·고대비 테마는 ThemeOptions(P4)가 없어 기본 테마만 잰다. 역할: Label·BodyLabel·기본 = 본문 ≥ 24,
  Button 계열 ≥ 26, Title·Display 40~56, 그 밖 ≥ 22.
- **N-D-07 (UX-A11 범위)** — 모듈 카탈로그(`modules/*/localization`)는 P4(지금 모듈 0). P1 선행 시험 `tests/unit/localization/test_font_coverage.gd`(ID 없음)는
  소유 밖이라 그대로 두었다 — UX-A11이 같은 검사를 테마 글꼴 전부로 한다(겹침 정리는 그 파일 소유자에게).
- **N-D-08 (셸 기다림)** — `ShellFixture.idle()`은 프레임 600개 상한인데 headless 프레임이 아주 빨라 다른 작업으로 CPU가 바쁠 때 스레드 로딩(부팅·시험 허브)보다
  먼저 닳는다(실측: 시험 허브 전환 약 1,540프레임 · 한 번은 부팅도 넘음 → `shell did not become idle`). 내 시험은 벽시계 상한(30 s)으로 기다린다
  (`screen_tour.open_shell` · `test_playcheck_contract._settle`). ShellFixture 자체(소유 밖)는 그대로 — **같은 문제가 다른 셸 시험에도 잠재**(Queen 알림 Q-D4).
- **N-D-09 (Q-M1 기다림 주기)** — PERFORMANCE_PLAN §3.1 "10 s마다 다시 보며 — CPU 사용률은 매번 10 s 평균을 다시 잰다": 한 번 보는 데 표본 10 s가 들어
  그만큼 쉼에서 뺀다(주기 10 s). Windows `run_bench.ps1`은 표본 10 s + 쉼 10 s(주기 20 s) — 이번에 고치지 않았다(Q-M1은 macOS 몫, Windows 실기기 첫 실행 전).
- **N-D-10 (감싸기 하한)** — FX3 메모는 하한을 20으로 적었지만 파일은 18로 남아 있었다. 이번에 실제 수 24로.
- **N-D-11 (Q-AUTO-2 방식)** — 도구 호출 자리를 상수로 바꾸지 않고(창 모드 도구를 지금 돌려 볼 수 없어 위험), 목록 + "도구 글 ↔ 목록" 완전성 시험으로 둘이
  어긋나지 못하게 했다. "rock" 생성기 앞은 도구 글에 나오지 않는다(`tree`가 아니면 바위) — `IMPLIED_NAMES`.
- **N-D-12 (Q-FX3-2 창 실행 미확인)** — 고장 시험 M14와 `cam_close`는 분석기·합성 프레임 파이썬 시험으로만 확인했다. 실제 창 자동 점검(`run_playcheck.sh
  --modes "mutation scripts bot"`)은 작업 내내 화면이 잠겨 돌리지 못했다(headless로 돌려 보니 도구의 "허브 들어가기 60 s"가 고정 fps 프레임으로 80 ms 만에
  닳아 `hub_not_entered` — 도구 설계상 창 모드 전용). 그 실행 전까지 cam_close는 그 실행 분석에서 "믿을 수 없음"이면 03-1이 "detector not trusted"로
  드러난다(조용히 통과하지 않음). → Queen 결정 요청 Q-D3.

## 계약·도구·정본 변경 요청 (고치지 않았다)

1. **`assets/THIRD_PARTY.md` 머리 줄 3~4**(소유 밖 — 내 몫은 "자체 제작" 목록): PS-T08 범위 문장이 옛것("`addons/` 아래 폴더마다, `assets/fonts/` 아래 파일마다
   … PS-T08 확장은 요청 중"). → "`addons/**`·`assets/**`의 모든 파일이 아래 표의 행 또는 '자체 제작' 목록(경로 접두어)에 있어야 한다(TEST_PLAN v0.7.7 C-13)".
2. **단계 3 자산**: P3-F `assets/ui/icons/editor/**`·P3-V `assets/ui/icons/ui/**`가 자체 제작이면 "자체 제작" 목록에 접두어가 있어야 PS-T08이 통과한다 — 단계 3에서
   그 목록을 고칠 소유자 지정 필요(지금 미리 넣지 않았다: 없는 파일을 덮는 줄은 대장을 약하게 만든다).
3. **`tools/development/summarize_bench.py`**(소유 밖): 머리 주석·tables.md 문장 "Windows `cpu_load_pct_10s_before`" → "macOS·Windows". 판정 코드는 고칠 것 없음
   (`MC2_KEYS`가 CPU 키를 이미 15로 읽는다 — 런처가 macOS에서 `load_avg_1m_before`를 쓰지 않으므로 CPU 키로 판정됨, 시험이 `metrics == ["cpu_load_pct_10s_before"]` 확인).
4. **PERFORMANCE_PLAN §2.3 "v0.5 실제 런처"·`docs/release/perf/MEASUREMENT_FORM.md`·`WINDOWS_BENCH_HOWTO.md`**: 런처 인수에 `--cpu-max-pct`·`--cpu-sample-s`
   (시험 전용 `--cpu-override`·`--mc2-metric`) 한 줄, conditions.json 칸 이름(`mc2_metric`·`cpu_load_pct_10s_before`·`load_avg_1m_record`).
5. **TEST_PLAN §4(C6) / FX3 정본 변경 요청 6**: 파이썬 분석기 시험 수 "지금 24개 — 24개 아래로 줄면 실패".
6. **UI_UX_SPEC §11.2**: UX-A01 "편집기 보조 ≥ 48" 대상 표시 = 그룹 `ui_aux_target`(N-D-02) · UX-A02 제어 바 = 변형 `ControlBarButton`·`RunButton`(N-D-03) 한 줄.

## Queen 결정 요청

- **Q-D1** 설정 화면(WF-11)처럼 주 행동이 없는 화면을 UX-R01 예외로 정본 §1.2에 적을지(지금은 시험의 `NO_PRIMARY` 표 — N-D-01).
- **Q-D2** 퍼즐 화면 상태(준비·실행·실패·둘러보기)를 UX-A01·A02·A06 순회에 넣는 일(`screen_tour.gd` `states_of(&"coding_editor")` — 세션 인수)은 단계 3·4 누구 몫인지
  (P3-V는 `tests/integration/ui/test_puzzle_*.gd`만 소유 — 이 도우미는 내 소유). 지금은 스텁 화면 한 상태(누를 것 없음 → `NOTHING_TO_PRESS`).
- **Q-D3** 화면이 풀린 때 `tools/development/auto_playcheck/run_playcheck.sh --modes "mutation scripts bot" --seeds 11`로 M14·cam_close 확인 실행(약 3~4분) — 누가·언제(N-D-12).
- **Q-D4** `ShellFixture.idle()` 600프레임 상한을 벽시계 상한으로 바꿀지(소유자 결정 — N-D-08). CPU가 바쁜 공유 Mac에서 셸 시험이 들쭉날쭉할 수 있다.

## 실행 기록

| 시각(UTC) | 명령 | 결과 |
|---|---|---|
| 09:12 | `tools/ci/run_ci.sh --phase 3`(커밋 `ff8976c` 깨끗한 트리 — 기준선) | run `20261207T091242Z-ff8976c-t9qf` — `CI_VERDICT RESULT: FAIL failed_checks=2`: **R1**(required 428 · missing 301 — P3 계획 ID 전부) · **R3**(`not_executed` 5 = IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02 — P1·P2 창 모드 ID, `--windowed` 없이 돌려서. 기준선부터 있는 실패, 내 ID 아님). 나머지 pass(G1 `dirty=False`). **C6 406 s**(406,329 ms) |
| — | `godot --headless -s tools/development/ui_check.gd`(격리 HOME) | `UI_CHECK RESULT: PASS missing=0 chars=322 fonts=3`(Jua 21자 없음 — 대체 글꼴이 그림) |
| — | `run_tests.sh --add res://tests/integration/ui`(+ `test_playcheck_contract.gd`) | `8 test cases \| 0 errors \| 0 failures` |
| — | `run_tests.sh --add …/test_ui_check.gd` | `6 test cases \| 0 errors \| 0 failures`(CIEDE2000 Sharma 4쌍 ±0.0001) |
| — | `run_tests.sh --add …/test_project_settings.gd --add …/test_asset_check.gd` | `18 test cases \| 0 errors \| 0 failures` |
| — | `run_tests.sh --add …/test_bench_launcher.gd` | `7 test cases \| 0 errors \| 0 failures` |
| — | `python3 -I -m unittest discover -s tests/unit/tools -p 'test_auto_playcheck*.py'` | `Ran 24 tests` · `OK` |
| — | `run_bench.sh --check-conditions --cpu-sample-s 1`(실제) | `"mc2_metric": "cpu_pct_10s"`, `"cpu_load_pct_10s_before": 75`, `"load_avg_1m_record": 26.14` — 다른 작업자 CI로 바쁨(측정 아님, 표본 동작 확인) |
| — | `playcheck_main.gd --mode=mutation` **headless**(정식 아님, 확인용) | `AUTO_PLAYCHECK RESULT: FAILED … ticks=3705 wall_ms=82` — `hub_not_entered`(N-D-12) |
| 09:44 | **`tools/ci/run_ci.sh --phase 3`(커밋 `b2d1dc1` 깨끗한 트리 — 게이트)** | run **`20261207T094429Z-b2d1dc1-b2yp`** — `CI_VERDICT RESULT: FAIL failed_checks=2`: **R1**(required 428 · missing **295** = 기준선 301 − 내 6) · **R3**(`not_executed` 5 = IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02 창 모드 — 기준선과 같음, `failed` 0). V1~V11·PI·L1(`violations=0 files=391`)·T1·R2·R4·R5·G1(`dirty=False`) pass. GdUnit testcase **638**(기준선 621 + 17: UX-A 6 · ui_check 6 · Q-1 1 · 런처 2 · 이름 목록 2), XML `<failure` 0. `required_tests.json`: 내 ID 6개(UX-A01·A02·A04·A05·A06·A11) `missing_in_source`·`not_executed`·`failed` 어디에도 없음, `executed_passed` 122 → 128 · `found_in_source` 127 → 133. **C6 476 s**(475,951 ms — 기준선 406 s, +70 s: 셸 순회 UX-A 4개 · 시험 허브 열기 1 · 런처 시험 · 다른 작업자 CI와 같은 Mac에서 동시 실행) |
