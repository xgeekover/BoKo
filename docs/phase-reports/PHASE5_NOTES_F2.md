# Phase 5 메모 — P5-F2 Core PATCH 0.2.2 (작업자 메모, 정본 아님)

> 지시: Queen → P5-F2(2026-12-12). 지시문 = `PHASE5_STEP6_BRIEF.md` 0절(파일 소유) · 1절(P5-F2 1~11) · 4절, 공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2·3절. 기준 = main `8e18d65`.
> 근거 = `PHASE5_REVIEW.md` R-α RA-03·05·06·07·08 · R-β RB-01·02·05(C2c)·06·07·08·09(재현·파일:줄) · 결정 = BRIEF D-103(③ 칩 삽입 대상 수명 · ④ 범위 · ⑤ 버섯 갓). 검토자 대본은 남아 있지 않아 재현 설명대로 다시 만들었다(키보드 대본 = 시험 `test_p5_f2_w4_keyboard.gd`, 측정 = `test_p5_f2_chip_keyboard.gd` ⑤).
> 임시 파일 = `build/scratch/f2/`(git 무시 — 변이 스크립트 `mut.py`·`batch*.sh`·로그). 동결 규칙(MODULE_SYSTEM 10.3절): 아래는 모두 **Core PATCH** — 분류는 CHANGELOG `[0.2.2]` 항목마다.

## 1. 반영표 (지시문 1절 번호 그대로)

| # | 일 | 상태 | 고친 곳 · 시험 |
|---|---|---|---|
| 1 | RB-01 「변수 만들기」·⋯ 키보드 길 (important) | 끝 | 머리줄 도구(기록하기·↶·↷·「변수 만들기」·⋯) = 화면 Tab 사슬의 프로그램 영역 다음 정지점(`BlockEditor.header_tools` · `CodingEditorScreen.focus_chain`) · Enter = 누름(원래 `ui_accept` 처리 있음) · 「변수 만들기」 뒤 초점 유지 · ⋯ 키로 열면 「모두 지우기」 초점 · Esc = 닫고 ⋯로 · 팔레트 ↑↓ = **꺼진 타일도**(Enter = 이유 말풍선 — 정본과 맞춤, N-F2-03) · Tab 사슬이 조상(프로그램 영역)을 먼저 잡아 머리줄 도구에서 멈추던 것 고침(N-F2-04). 시험 = **실제 셸·키 이벤트만으로 W4 s07 ★3**(`test_p5_f2_w4_keyboard.gd` — 메인 메뉴부터, 키 204 · 마우스 0) + **s12(엔딩 스테이지) ★3(키 435 · 마우스 0)** + s05·s06 ★3(R-β 대조) + `test_p5_f2_chip_keyboard.gd` ④ |
| 2 | RB-02 식 알약 키보드 고르기·빼기 | 끝 | 길 = "Enter가 알약 이름 칩을 열고 그 말풍선에서 Delete = 알약 빼기"(N-F2-05 — 사유): Enter = 선택 문장의 칩 차례 첫 칩(칸에 든 알약의 칩까지) · 칩이 없고 ◇ 칸에 알약만 = 그 알약 선택(Delete = 빼기) · 말풍선·이름 고르기 Delete = 그 칩이 붙은 알약 빼기 · 이름 고르기 Esc 뒤 초점 = 프로그램 영역. 시험 ③ 두 개(칩 자리 알약 넣기 → 빼기 → 칩 "1" · ◇ 알약) |
| 3 | RA-03·RB-07 칩 삽입 대상의 수명(D-103 ③) | 끝 | `BlockEditor` `_chip_prev`(칩을 열기 전 커서) · `_chip_armed`(팔레트로 옮겨 간 동안) · `ParamPopover.last_close_reason`(지나감·키·바깥). 값 블록 없이 닫음 = 열기 전 자리 · 열린 채 값 블록 = 칩 자리 · 문장 블록 = 열기 전 자리 · 팔레트로(누름·Shift+Tab) = 닫기 아님 · 팔레트를 떠남(Tab·밖 누름) = 닫기 · 끌기·실행·머리줄 도구 = 닫기. 키보드 길 = 말풍선 → **Shift+Tab** 팔레트 → 값 블록 Enter(N-F2-01). 시험 ① W1 셋 + R-β 대조 s05·s06 키보드 ★3 그대로. 커서가 화면에 보이는지 = 창 확인 ① |
| 4 | RB-05 C2c 말풍선 Shift+Tab 방향 | 끝 | 칩 3개 문장(변수 정하기 = 더하기 — 이름 · 왼쪽 · 오른쪽): Tab = 다음(→ 오른쪽 → 이름 → 왼쪽) · 가운데에서 Shift+Tab = 팔레트(오른쪽·이름 아님) — 시험 ② |
| 5 | RA-06 보상 화면 건너뛰기 | 끝 | `reward_screen.gd` `_pops` 모아 `finish_animation`에서 멈춤 + 크기 1(끝 화면 CD-7 꼴). 시험 `test_reward_screen.gd::test_skip_mid_pop_stays_settled` |
| 6 | RA-05 CD-7 시험 넓히기 | 끝 | `test_ending_screen.gd::test_finish_while_two_stars_pop`(두 별이 함께 튀는 50 ms 창) — "마지막만"·"첫 것만" 변이 잡힘 |
| 7 | RA-08 런타임 검증기 링크 = 오류 | 끝 | `ModuleSourcePort.list_links`(기본 빈 목록) · `ResModuleSource` 원본 트리 `DirAccess.is_link` · G0 = `SECURITY_FORBIDDEN_FILE_TYPE`(`what = symlink` — 새 코드 없음, 157) · 링크 아래 파일 목록에서 뺌 · 로드 검사 안 함. 시험 `tests/module/test_p5_f2_symlink_gate.gd`(실행 중 user:// 사본에 링크) · MODULE_SYSTEM v0.7.14 |
| 8 | RB-06 긴 프로그램 넘김(한정) | 끝 | ① 칩을 고르면(누름·키) 그 칩 · 블록을 넣으면 그 블록을 넘김 칸 안에 다 보이게(`ProgramAreaView.reveal` — 세로·가로, 말풍선은 넘긴 뒤 자리) ② 넘김 막대 두께 = 테마 값 `UiTokens.PROGRAM_SCROLLBAR` 24 · 손잡이 최소 48(테마 변형 `ProgramH/VScrollBar` — N-F2-06). 측정 3절. 배치 변경 = Phase 6 후보(7절) |
| 9 | RB-08 버섯 갓 | 끝 | `acc_mushroom_cap` = 이끼 갓 + 라벤더 안개 줄 둘 + 보랏빛 흙 테 + 반딧불 꼭지(숲 팔레트 — 흰 점 0) · 키·크기·자리 그대로 · 기존 생성기 시험 6 통과 + `test_p5_f2_mushroom_cap.gd` · GAME_DESIGN v0.4.8 §9.8 행. 월드 모자 `hat_mushroom`(같은 분홍 + 흰 점)은 브리프 범위 밖 — Q-F2-4 |
| 10 | RB-09 Core 문구 | 끝 | ending_line "꽂히면" → "나타나면" · keep.hint → "그대로 둘 것에는 손을 쓰지 말아 봐." · together_last → "힌트를 다 봤네! 이제 한 단계씩 같이 볼까?"(ko·en, 범주 30/64 안) · UI_UX_SPEC 예문 |
| 11 | Core 0.2.2 | 끝 | `core_info.gd` · `project.godot` · CHANGELOG `[0.2.2]`(항목마다 출처·분류) · `[0.2.1]` 바로잡음(0.2.2 때) 블록 + 줄 표시(RA-07 분류 · RB-01 CD-2 범위 · RA-03 W1 동작 변화 · RA-02) · 버전 시험(`test_core_info_asset_keys.gd` — 0.2.0·0.2.1·0.2.2 모듈 받아들임) · 저장 견본 `new_default.json` |
| — | O-2 `ui_tour.gd` | 건너뜀 | 선택 — 결함 열 개와 끝 검증을 먼저 |
| Q-F2-1 | 말풍선 Shift+Tab = 팔레트(Queen 받음) | 확인 | §5.11 문구 그대로("Tab = 다음 칩(끝 → 처음) · Shift+Tab = 팔레트로 — 칩 삽입 대상 유지") + "Q-F2-1 받음" 표시만 |
| Q-F2-2 | 막대 24 px + 자동 넘김(Queen 받음) | 확인 | 바꿈 없음 · 마우스 느낌 = 창·사람 확인 목록 |
| Q-F2-5 | **빈 main에 키보드로 못 돌아감(important — 막다른 곳)** | 끝 | 길 = **↑↓ 정지점 맨 위에 🚩 시작 발판**(N-F2-11 — 사유) · 고르면 블록 선택 없이 커서 = main 처음 · 흰 테두리 · Esc = 풀기 · 편집하면 풀림. 시험: **s12를 키만으로 "함수 먼저(정의 → 몸통) → ↑ 시작 발판 → main" 차례로 ★3**(키 439 · 마우스 0 — 대본 차례를 이것으로 바꿈) + `test_up_reaches_the_start_tile_and_an_empty_main`(빈 main · 첫 블록 앞 · Esc) |
| Q-F2-4 | 월드 모자 `hat_mushroom` 흰 점 없앰 | 끝 | NPC 갓과 같은 계열(이끼 갓 · 흙 테 · 안개 줄 하나 · 반딧불 꼭지 · 크림 챙 그대로 — 앞 요소 §7.6) · 키·크기 그대로 · 모듈 꾸미기 `visual.color` = null(물들이지 않음 — 모듈 요청 없음) · GAME_DESIGN §9.8 두 행 · 시험 `test_p5_f2_mushroom_cap.gd` +1 · 모자 규칙 시험 통과 |
| Q-F2-3 | 이름 고르기 칸 키보드 | 끝(작음 — 지금) | `NamePicker`: 열리면 지금 이름 칸 = 고른 칸(흰 테두리) · ←→ 한 칸 · ↑↓ 한 줄(4열 — 줄이 없으면 그대로) · Enter·Space = 고르기 · §5.10·§5.11 줄. 시험 `test_name_picker_grid_moves_and_chooses_by_keys`(함수 이름 칩 → →→↓↑ → Enter = 이름 바뀜 · 초점 = 프로그램 영역). 남은 빈칸: 변수 띠의 변수 칩(이름 바꾸기)은 Tab 정지점이 아님 — 블록 안 이름 칩으로는 됨(7절) |

정본: UI_UX_SPEC v0.4.16 · CODING_ENGINE v0.4.9(ED-CUR1) · MODULE_SYSTEM v0.7.14 · GAME_DESIGN v0.4.8 · CHANGELOG.

## 2. 만든 것 · 바꾼 것

| 파일 | 무엇 |
|---|---|
| `presentation/editor/block_editor.gd` | 칩 대상 수명(③) · Shift+Tab 팔레트로 · 알약 빼기 · Enter 칩 차례 첫 칩/◇ 알약 선택 · 머리줄 도구 목록 · 「변수 만들기」 초점 · ⋯ 메뉴 키 · 고른 칩·넣은 블록 보이게 |
| `presentation/editor/param_popover.gd` · `name_picker.gd` | 닫힌 까닭 · Delete = `remove_requested` · Shift+Tab 뜻(팔레트) |
| `presentation/editor/palette_view.gd` | ↑↓ 꺼진 타일도 |
| `presentation/editor/program_area_view.gd` | `reveal`·`reveal_later` · 넘김 막대 테마 변형 · ⋯ 초점 때 보이게 |
| `presentation/editor/coding_editor_screen.gd` | Tab 사슬 머리줄 도구 · 정지점 자신 먼저 · 「모두 지우기」 뒤 초점 |
| `presentation/ui/theme/ui_tokens.gd` · `theme_factory.gd` | `PROGRAM_SCROLLBAR` 24 · `PROGRAM_SCROLL_GRABBER_MIN` 48 · `ProgramH/VScrollBar` |
| `presentation/menus/reward/reward_screen.gd` | RA-06 |
| `presentation/procedural/lowpoly_cosmetics.gd` | RB-08 |
| `core/application/ports/module_source_port.gd` · `core/infrastructure/module/res_module_source.gd` · `core/application/module/module_validator.gd` | RA-08 |
| `localization/{ko,en}/{ending,coding,puzzle}.json` | RB-09 |
| `core/domain/common/core_info.gd` · `project.godot` · `CHANGELOG.md` | 0.2.2 |
| 시험(새) | `tests/integration/ui/test_p5_f2_chip_keyboard.gd`(8) · `tests/integration/ui/test_p5_f2_w4_keyboard.gd`(3) · `tests/module/test_p5_f2_symlink_gate.gd`(2) · `tests/unit/presentation/procedural/test_p5_f2_mushroom_cap.gd`(1) |
| 시험(기존 — 소유) | `test_p5_f1_chip_tap_target.gd`(D-103 ③에 맞춤 — Esc 뒤 커서 = 열기 전 자리 · Shift+Tab = 팔레트 · Tab 끝 → 처음) · `test_ending_screen.gd`(+1) · `test_reward_screen.gd`(+1) · `test_core_info_asset_keys.gd` · `tests/fixtures/saves/v1/new_default.json` |

## 3. 정본과 다르게 한 곳 · 정한 것 (N-F2nn)

- **N-F2-01 말풍선 안 Shift+Tab = 팔레트로**(D-103 ③ "말풍선 → Shift+Tab 팔레트 → 값 블록 Enter"를 글자 그대로): 0.2.1(Q-F1-1)의 "Shift+Tab = 앞 칩"을 바꿨다. 까닭: 칩 대상을 살린 채 팔레트로 가는 키가 필요한데, 앞 칩 + 끝에서만 팔레트 꼴은 **가운데 칩**(예: 계산 왼쪽 숫자 — s07 `v1 − 1`의 왼쪽)에서 팔레트로 갈 수 없었다(대본으로 확인). 앞 칩은 Tab 고리(끝 → 처음)로 닿는다. 숫자 칩이면 그 칩이 대상인 채 · 이름 칩이면 칩 고르기를 닫고 팔레트. **Q-F2-1**.
- **N-F2-02 "골라진 동안" 정의**: 말풍선이 열린 동안 + 팔레트로 옮겨 간 동안(팔레트 누름의 지나가는 사각형 · Shift+Tab). 끝 = 값 블록을 넣음(커서 = 연산이 정한 자리 ED-CUR4) · 문장 블록(열기 전 자리에 넣음) · Esc·Enter·바깥 누름 · 팔레트 초점을 떠남(타일 누름은 잠깐 초점을 타일로 옮겨서 다음 틀에 판단) · 팔레트 밖 누름(머리줄 도구·변수 띠·제어 바 — `_input`) · 끌기 시작 · 실행 잠금 · 머리줄 행동(↶ 등). 꺼진 타일 누름(이유 말풍선)은 대상 유지. 키보드 선택 뒤 칩은 "열기 전 자리" = 그 선택 뒤 — 그래서 감싸는 블록(반복)의 칩을 고친 뒤 몸통에 넣으려면 →(몸통 안)이 한 번 더 필요하다(0.2.1은 칩 자리 커서 → 문장 탭 = 몸통 안이었다 — F1 키보드 시험을 그렇게 고침).
- **N-F2-03 꺼진 타일 ↑↓**: 정본 §5.11에는 "켜진 타일만" 규칙이 없었고 마우스 누름은 이유 말풍선을 준다 → 키보드도 같게(꺼진 변수 타일 Enter = "먼저 변수를 만들어 봐"). §5.11 줄.
- **N-F2-04 Tab 사슬 정지점 자신 먼저**: 머리줄 도구는 프로그램 영역 안 조각이라, 사슬이 "조상" 일치를 먼저 잡아 기록하기에서 Tab이 제자리였다(시험 중 실측 — 고친 뒤 정상). 정지점 자신 → 없으면 조상 순.
- **N-F2-05 RB-02 길 고름**: 브리프 두 안 중 "Enter = 알약 이름 칩 → Delete" — §5.11에 이미 있는 Enter(첫 칩)·말풍선 키 고리를 그대로 넓혀 새 키가 없다. "→ = 식 칸" 안은 → 가 이미 "ㄷ자 몸통 안"이라 만약·반복까지(◇ + 몸통) 뜻이 갈려 기존 W3 키보드 흐름이 바뀐다. 칩 없는 ◇ 알약(감지)은 Enter = 그 알약 선택(선택 Delete·← 그대로).
- **N-F2-06 넘김 막대 24**: 정본 수치 없음 → `UiTokens.PROGRAM_SCROLLBAR` 24(엔진 기본 8)·손잡이 최소 48. 까닭: UX-A01은 넘기는 영역을 누를 것으로 재지 않는다(§8 표) — 주된 수단은 자동 넘김(이 PATCH)·휠, 막대는 보조. 보조 대상 48이면 Compact 프로그램 영역(400 폭)의 12 %를 먹는다. 프로그램 영역에만(테마 변형 — 다른 넘김 칸은 그대로). **Q-F2-2**.
- **N-F2-07 링크 = 기존 코드**: 새 검증 코드 대신 `SECURITY_FORBIDDEN_FILE_TYPE`(`details.what = symlink`) — `.remap`과 같은 꼴(코드 수 157 · M6 `checks` 그대로). 출처 포트에 기본 구현 메서드(빈 목록 — 메모리 출처 `InMemoryModuleSource`(시험 도우미)를 고치지 않아도 됨).
- **N-F2-08 버섯 갓 꼴**: 크기·자리(폭 0.8 · 아래 끝 −0.12 · 높이 ≤ 0.35)는 0.2.0 그대로라 "머리에 얹힘·눈 위" 기존 단언이 그대로 본다. 줄 = 갓 겉면을 감는 얇은 고리 둘(나이테 꼴), 꼭지 = 반딧불 노랑. 삼각형 ≈ 250(설계 목표 300 안).
- **N-F2-09 s12 키보드 = 돌림**: 변수 길은 s07과 같고, 함수는 팔레트 「함수 만들기」 Enter(커서 그대로) → main을 먼저 쌓고 → 함수 정의 선택 → →(몸통 안) → 몸통. 만약 ◇ = 또는(감지·감지)는 넣은 직후 커서가 빈 ◇에 있어 팔레트 Enter를 앞순서로(ED-CUR4가 다음 빈 ◇로). 대본 관찰: **빈 main에 키보드 커서를 되돌릴 길이 없었다**(시작 발판 = 마우스뿐) — 첫 판 대본은 main을 먼저 쌓아 피했고, Queen Q-F2-5로 고친 뒤(N-F2-11) 대본 차례를 "함수 먼저 → ↑ 시작 발판 → main"으로 바꿨다.
- **N-F2-11 Q-F2-5 길 고름**: 두 안 — ① ↑↓ 정지점에 🚩 시작 발판(고름) ② 새 키(Home 등). ①을 골랐다: §5.11의 ↑↓(커서·선택을 위아래로)를 그대로 넓혀 새 키가 없고, 마우스의 "🚩 시작 클릭 → 맨 앞"(§5.2 삽입 커서)과 같은 자리를 같은 그림(흰 테두리)으로 보인다 — 보이는 정지점이라 아이가 찾을 수 있다. 빈 몸통(반복·만약·함수)은 → 가 이미 그 처음으로 간다(그대로). 비지 않은 몸통의 첫 블록 앞은 Alt+↑(옮기기)로 — 이번 범위 밖.
- **N-F2-10 RB-06 측정 꼴**: R-β `measure.gd`는 남아 있지 않아 같은 조건(Compact 1280×720 · s12 기준 해답을 ProgramFill 편집 연산으로 · 넘김 0,0)에서 다시 쟀다 — 칩·이름 칩 10개. R-β의 "첫 값 칩 36 %"는 이 꼴에서 75 %(막대 24 기준 — 넘김 칸 오른쪽 끝)로 나왔다(측정 자리 차이 — 둘 다 "일부만 보임").

## 4. 실제로 돌린 명령과 결과

| 때 | 명령 | 결과 |
|---|---|---|
| 시작 | `git log --oneline -1` | `8e18d65`(main) |
| 준비 | `python3 tools/ci/pre_import_check.py` → `tools/ci/g --headless --path . --import`(격리 HOME `build/scratch/f2/home`) | PASS violations=0 files=102 · 종료 0 |
| RA-05·06 | `run_tests.sh --add test_ending_screen.gd --add test_reward_screen.gd` | 17 testcase 통과 |
| RA-08 | `run_tests.sh --add tests/module/test_p5_f2_symlink_gate.gd` | 2 통과 |
| RB-08·09 | `--add test_p5_f2_mushroom_cap.gd · test_npc_accessories_hats_fx.gd · test_failure_cause_variants.gd · test_solve_together.gd · test_puzzle_translation_keys.gd · test_ending_screen.gd` | 22 통과 |
| C2 | `tools/ci/g --headless --script res://tools/ci/check_scripts.gd` | `CHECK files=645 errors=0` |
| 편집기 | `--add test_p5_f1_chip_tap_target.gd`(고친 뒤) · `--add test_p5_f2_chip_keyboard.gd` | 5 · 8 통과 |
| 키보드 대본 | `--add test_p5_f2_w4_keyboard.gd` | **s07 ★3 keys=204 mouse=0** · **s12 ★3 keys=435 mouse=0**(Q-F2-5 뒤 "함수 먼저" 차례 = 439) · s06 ★3 keys=180 · s05 ★3 keys=125(4 통과 · 59 s) |
| 넓은 회귀 | `--add tests/unit --add tests/integration/coding --add tests/integration/ui --add tests/module` | 끝 CI와 겹쳐 중간에 멈춤(17 suite 실패 0) — 끝 CI C6로 대신 |
| R1 · R2 | `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py`(뒤 `req_coverage.json` 되돌림) | R1 ALL PASS(192) · R2 종료 0 · text_length 위반 0 |
| I2 시험 확인 | `build/scratch/f2/batch6.sh` — `test_world_complete_flow.gd` 181행 기대 글만 새 문장으로 잠시 바꿔 돌리고 되돌림(커밋 안 함) | 7 testcase 통과 → 6절 요청 |
| 끝 CI | `tools/ci/run_ci.sh --phase 5` | 5절 |

**RB-06 측정**(W4 s12 · Compact 1280×720 · 넘김 0,0에서 처음 노출 → 그 칩을 누른 뒤 — 0.2.1 꼴 = 변이 RB06a(고른 칩 넘기지 않음)로 같은 시험):

| 칩 | 처음 | 0.2.1 꼴 고른 뒤 | 0.2.2 고른 뒤 |
|---|---|---|---|
| n12 변수 정하기 값(6으로 바꿔야 함) | 75 % | 75 % | **100 %** |
| n14 함수 부르기 이름 | 52 % | 52 % | **100 %** |
| n15·n17·n3 변수 이름 · n18 값 · n1 함수 이름 · n4 칸 수(6개) | 0 % | 0 % | **100 %** |
| n11 변수 이름 · n13 반복 수 | 100 % | 100 % | 100 % |

넘김 막대 = 세로 24×344 · 가로 376×24(전 8 px — 변이 RB06b 로그 `v bar (8, 8)`).

**변이 시험**(제품 한 곳을 틀리게 → 그 시험 → 되돌림 · 커밋 안 함 — `build/scratch/f2/mut.py`, 결과 줄 `build/scratch/f2/mut_results.txt`):

| # | 넣은 틀림 | 시험 | 판정 |
|---|---|---|---|
| RA05-M2 | 끝 화면 마지막 pop만 멈춤 | test_ending_screen | **잡힘**(`test_finish_while_two_stars_pop` — `frame 1 s1 scale=(1.0138…)`) |
| RA05-M3 | 첫 pop만 멈춤 | 〃 | **잡힘** |
| RA06-M1 | 보상 pop 안 모음(고친 줄 되돌림) | test_reward_screen | **잡힘** |
| RA06-M2 | 크기 1 되돌림 빼기 | 〃 | **잡힘** |
| RA08-M1 | 검증기 링크 검사 끔(고친 줄 되돌림) | symlink_gate | **잡힘**(BOOT·FULL — 링크 아래 `FILE_UNEXPECTED` 경고뿐 · 격리 안 됨 — R-α 실측과 같음) |
| RA08-M2 | 링크 아래 파일을 목록에 남김 | 〃 | **잡힘** |
| RA08-M3 | 출처가 폴더 링크를 못 봄 | 〃 | **잡힘** |
| RB08-M1·M2 | 꼭지 흰색 · 갓 분홍(0.2.0 색) | mushroom_cap | **잡힘** ×2 |
| D103a | Esc 닫기가 커서를 되돌리지 않음(0.2.1 꼴) | chip_keyboard | **잡힘**(W1 셋) |
| D103b | 말풍선 열린 채 문장 타일 = 칩 문장 뒤(0.2.1 꼴) | 〃 | **잡힘** |
| D103c | 팔레트 누름 = 닫기(되돌림) | chip_keyboard + F1 | **잡힘**(F1 누르기만 ★3 · 알약 빼기) |
| C2c | 말풍선 Shift+Tab = 다음 칩 | chip_keyboard | **잡힘**(② · ③) |
| RB01a | 머리줄 도구를 Tab 사슬에서 뺌(고친 줄 되돌림) | chip_keyboard + w4_keyboard | **잡힘**(④ · **s07 키보드 ★3**) |
| RB01b | 꺼진 타일 건너뛰기(0.2.1 꼴) | chip_keyboard | **잡힘** |
| RB01c | 「변수 만들기」 뒤 초점 잃음 | 〃 | **잡힘**(`focus was lost`) — 첫 판은 변이가 컴파일 오류(안 쓰는 변수)라 버리고 다시 |
| RB02a | Enter = 바로 붙은 칩만(0.2.1 꼴) | 〃 | **잡힘** |
| RB02b | 말풍선 Delete = 아무 일 없음 | 〃 | **잡힘** |
| RB02c | 칩 없는 문장 Enter = 알약 선택 안 함 | 〃 | **잡힘** |
| RB06a | 고른 칩 넘기지 않음(0.2.1 꼴) | 〃 | **잡힘**(측정 표 0.2.1 열) |
| RB06b | 넘김 막대 테마 안 씀 | 〃 | **잡힘** |

**Queen Q-F2 후속 변이**(같은 `mut.py` — 돌린 suite = `test_p5_f2_chip_keyboard` · `test_p5_f2_w4_keyboard` · `test_p5_f2_mushroom_cap`):

| # | 넣은 틀림 | 판정 |
|---|---|---|
| Q5a | ↑↓에 시작 발판 정지점 없음(고친 줄 되돌림) | **잡힘** — `test_up_reaches…` + **s12 키보드 대본 `STUCK ↑ → 🚩 start`**(막다른 곳 재현) |
| Q5b | 시작 발판 고름이 커서를 안 옮김 | **잡힘** |
| Q3a | 이름 고르기 ←→ 무시 | **잡힘** |
| Q3b | 이름 고르기 Enter 무시 | **잡힘** |
| Q4a | 월드 모자 꼭지 흰색 | **잡힘** |
| Q4b | 월드 모자 갓 분홍(0.2.0 색) | **잡힘** |

Tab 사슬 조상 먼저(N-F2-04)는 고치기 전 실측이 곧 실패 기록이다(probe — Tab 6번째부터 계속 `Record`).

## 5. 끝 검증

| 무엇 | 결과 |
|---|---|
| CI 1차(깨끗한 트리 `8f65392`) | run **`20261212T045306Z-8f65392-xa3b`** · `CI_VERDICT RESULT: FAIL failed_checks=5` = R3 `not_executed=9 failed=0`(창 모드 9) · PR1 `not_run` · **V2·V5 = C6 testcase 1,641 중 실패 1**(`test_world_complete_flow.gd::test_fallback_cards_then_the_ending_screen_then_enter_to_the_world_map` — 181행이 끝 화면 한 줄을 옛 글 "새 섬이 꽂히면 또 만나!"로 글자 그대로 봄: RB-09로 바꾼 제품이 맞음 — **I2 소유 파일이라 고치지 않음 · 6절 요청**, 기대 글만 바꾸면 통과 확인) · **R2 `orphan=1`**(내 시험 주석 "## @test-id 없음 …"을 ID로 읽음 — 고침, 다음 커밋) · 그 밖 모두 PASS: CU1 PASS merges=3 · M3·M6 `modules=4 errors=0 warnings=1 stages_solved=44 checks=157` · S1 44 · R1 `required=654 missing=0` · R4 `planned_total=658`(변화 없음) · V7 0 · V11 orphans 0 · L1 `violations=0 files=736` · PI · T1 · G1 `dirty=False` · C6 2,104 s |
| Queen Q-F2 후속(전체 CI는 다시 안 돌림 — Queen 지시: 병합 뒤 main CI) | `run_tests.sh` 바뀐 곳 suite — `test_p5_f2_chip_keyboard`(10) · `test_p5_f2_w4_keyboard`(4 — s07·s05·s06·s12 ★3, 키 204·125·180·439 · 마우스 0) · `test_p5_f2_mushroom_cap`(2) · `test_npc_accessories_hats_fx`(6) · `test_p5_f1_chip_tap_target`(5) · `tests/unit/presentation/editor_blocks`(편집기 단위 전부) · `test_fp_coach_keyboard` · `test_p5_f1_new_screens_fit` · `test_p5_f2_symlink_gate`(2): **90 testcase 실패 0**(첫 판 1 실패 = 새 시험의 대본 걸음 잘못(선택 없이 ↑ = 마지막 블록) — 시험 고침 뒤 10/10) · `check_scripts` `files=647 errors=0` · R1 ALL PASS · R2 종료 0 |
| CI 2차(끝 코드 커밋 `08ad0c1` — 깨끗한 트리) | run **`20261212T053027Z-08ad0c1-mjey`** · `CI_VERDICT RESULT: FAIL failed_checks=4` = R3 `not_executed=9 failed=0` · PR1 `not_run` · **V2·V5 = C6 testcase 1,641 중 실패 1 — 1차와 같은 I2 소유 시험 한 줄(6절 요청)** · R2 `dup=0 orphan=0 placement=0`(고침 확인) · CU1 PASS merges=3 · M3·M6 `modules=4 errors=0 warnings=1 stages_solved=44 checks=157` · S1 44 · R1 `required=654 missing=0` · R4 658 · V11 orphans 0 · G1 `dirty=False` · C6 2,029 s. 내 새 시험 14 testcase·고친 기존 시험 모두 통과 |

## 6. 요청

- **P5-I2(시험 — 끝 CI의 유일한 시험 실패)**: `tests/integration/ui/test_world_complete_flow.gd:181` `is_equal("새 섬이 꽂히면 또 만나!")` → `"새 섬이 나타나면 또 만나!"`(RB-09 · Core 0.2.2 `core.ui.banner.ending_line`). 이 한 줄만 바꾸면 7 testcase 통과(4절 확인 — 되돌림). 그 파일은 I2 소유(RB-04 작업 중)라 고치지 않았다 — Queen 병합 때 맞춰 주거나 I2가 함께.
- **P5-I2(대본·시험)**: ① P5-D 대본(`tools/development/auto_playcheck`)의 칩 걸음 — 0.2.2부터 말풍선 Esc = 커서가 칩을 열기 전 자리로 · 말풍선 Shift+Tab = 팔레트(앞 칩 아님). 탭 길(칩 클릭 → 값 타일 클릭)은 그대로 된다. 키보드 갈래는 `tests/integration/ui/test_p5_f2_w4_keyboard.gd`의 걸음(머리줄 Tab → 「변수 만들기」 Enter · 선택 → Enter → Tab → Shift+Tab → 팔레트 Enter · F5)을 그대로 쓸 수 있다. ② 새 F2 시험은 모두 "계획 ID 없음" — TEST_PLAN 행이 필요하면 I2·Queen 판단(계획 ID 수 변화 없음). ③ 키 이동이 바뀐 것: 감싸는 블록의 칩을 고친 뒤 몸통에 넣으려면 →(N-F2-02) — 키보드로 쌓는 대본이 있으면 확인.
- **P5-C5**: W4 `minimum_core_version` 0.2.2(D-103 ② — F2 병합 뒤). 모듈 짝 문서 `mystery_forest.md` 76·77행 포리·소리 외형 칸은 키만 적어 바꿀 것 없음(갓 무늬는 Core 몫 — 그림 설명이 있으면 맞춤).
- **Queen**: MODULE_SYSTEM 10.3절 G-1 정의 문구는 I2 정본 요청 몫(나는 안 건드림).

## 7. Queen 결정 요청 · Phase 6 후보 · 창 확인 목록 · 사람 확인

- **Queen 결정(2026-12-12 — 병합 전)**: Q-F2-1 받음(§5.11 확인) · Q-F2-2 받음 · Q-F2-3 = 작아서 지금 고침 · Q-F2-4 = 지금 고침 · Q-F2-5 = 지금 고침(important) — 1절 반영표 Q-F2 줄.
- **남은 빈칸(새 결정 요청 아님 — 기록)**: 변수 띠의 변수 칩(이름 바꾸기 고르기)은 Tab 정지점이 아니다 — 같은 변수 이름은 블록 안 이름 칩(Enter → 이름 고르기)으로는 키보드로 고를 수 있으나 "변수 이름 자체 바꾸기"는 마우스뿐(Phase 6 Core 후보 — 머리줄 도구처럼 정지점으로). 비지 않은 몸통의 첫 블록 앞에 넣기 = Alt+↑ 옮기기로.
- **Phase 6 후보(RB-06 배치)**: 프로그램 영역 머리줄 접기 · 가로 넘김 단추(▶◀ 64) · Compact에서 칩 말풍선 패널이 팔레트 타일을 덮는 자리(시험 중 실측 — W4 s06 변수 정하기 칩 말풍선이 팔레트 타일 위에 떠 그 타일 누름이 패널 몫: N-F1-03 규칙 그대로라 결함은 아니나 탭 길이 한 번 막힘 → 키보드 Shift+Tab은 됨).
- **창 확인 목록**(나는 창 모드를 돌리지 않음): ⓪ 키보드로 고른 🚩 시작 발판의 흰 테두리 · 이름 고르기 고른 칸 테두리 · 월드 모자 새 무늬(보코 머리 — 꾸미기 창) ① 칩이 대상인 동안(말풍선이 닫히고 팔레트로 옮겨 간 동안) 그 칩·식 칸의 노란 점선 + 커서 꼬리표가 보이는가(ED-CUR1 — headless는 `cursor_on` 값만 봄) ② 머리줄 도구(기록하기·↶·↷·「변수 만들기」·⋯)·「모두 지우기」 초점 링이 보이는가 ③ 넘김 막대 24 모양·손잡이(Compact·Regular) · W4 s12 Regular에서 고른 칩 넘김 ④ 보상 화면·끝 화면 연출 중 건너뛰기 때 별이 멈춰 보이는가(RA-05·06) ⑤ 포리·소리 새 갓(허브·대화) — 얼굴 가림 없음.
- **사람 확인**: 새 갓이 다른 알려진 캐릭터와 닮지 않았는가(RB-08 사람 확인 목록 그대로 — 다른 IP 항목은 바꾸지 않음) · 문구 셋(RB-09) · W1 아이에게 칩 Esc 뒤 탭 자리가 자연스러운가(RB-07).
