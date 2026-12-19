# Phase 6 메모 — P6-FL 창 게이트 결함 고침 · Core 0.3.2 (작업자 메모, 정본 아님)

> 지시: Queen → P6-FL(2026-12-19) — BRIEF D-122 · `docs/quality/defects/BUG-0091.md` · `BUG-0092.md`. 읽은 것: `CHANGELOG.md` `[0.3.1]` · `PHASE6_NOTES_I1.md`(0.3.1 판 올림 `aafaab1`) ·
> P6-M 좁히기 기록(그 worktree의 `build/perf/lay_*.log` · 게이트 run `20261218T230319Z-ce2c44d-8ljd` W1 로그 — 읽기만).
> 기준 = main `86ab840`(이 worktree 가지). 격리 홈 `BOKO_GODOT_HOME=build/scratch/FL/home`(headless) · `build/scratch/FL/home_wnd`(창). 주 모니터 2560×1440 · 화면 풀림(`CGSSessionScreenIsLocked` 0).
> 커밋: `ea33f2f`(고침 · 시험 · 0.3.2 판 글자 · CHANGELOG) · `2e720f6`(보상 몸통 끊기 — 창 폴더 IT-LO-08이 찾은 ①의 짝 · 시험) · 문서 커밋(결함 파일 · INDEX · 이 메모 — 전체 CI를 돌린 커밋) ·
> `05ac53e`(짝 시험 태그 걷음 — CI 1회 R2) · 끝 메모 커밋(CI 결과 — 5절, 문서만). push · 태그 · 병합 없음(Queen).

## 1. 진행 표

| # | 할 일 | 상태 | 근거 |
|---|---|---|---|
| 1 | BUG-0091 126줄 전부 보기 · 원인 | 끝 — 126줄 = 조합 9 × 7줄 × 정보 접힘 · 펼침, 모두 xx · large · "화면 밖" | 2.1절 |
| 2 | BUG-0091 고침 | 끝 — 설명 · 라이선스 원문 최소 폭 800 걷음 · 제품 이름 줄바꿈 | 2.1절 · `settings_screen.gd` |
| 3 | BUG-0092 "가끔"의 진짜 원인 | 끝 — 몸통 한도를 열 때 한 번만 잼 + 창 시험이 카드가 열린 동안 창 크기를 바꾸고, 카드가 열리는 순간이 실제 시간 1.2 s Timer라 조합이 기계 빠르기에 따라 달라짐 | 2.2절 |
| 4 | BUG-0092 고침 | 끝 — 화면 크기 · 몸통 내용이 바뀌면 다시 잼(미션 패널 · 새 블록 카드와 같은 꼴) + 넘치는 몸통 끝이 🎬 단추를 가로지르면 그 줄 위에서 끊음(`2e720f6` — 창 폴더 1회차가 찾음) | 2.2절 · 2.4절 · `reward_screen.gd` |
| 5 | 회귀 시험(`@test-id BUG-0091` · `BUG-0092` — headless) | 끝 — 고치기 전 실패 · 뒤 통과 · 변이 잡힘 | 3절 |
| 6 | Core 0.3.2 판 글자 · CHANGELOG | 끝 | 2.3절 |
| 7 | 창 UX-A03 3번 이어서 · 창 폴더 전체 1번 | 1회차(`ea33f2f`): UX-A03 3/3 통과(0 · 0 · 0) · 창 폴더 15 중 14 — IT-LO-08 실패 1줄(🎬 305×7) → 고침 `2e720f6` · 2회차(`2e720f6`): UX-A03 3/3 통과(0 · 0 · 0) · 창 폴더 15/15 통과 | 4절 |
| 8 | 전체 headless CI(`--phase 6 --rehearsal`) | 1회(`3b7871d`) FAIL — R2 dup(BUG-0092 태그 둘) + R3(창 ID만) → 태그 걷음 → **2회(`05ac53e`) 실패 = R3(창 ID 9)뿐** · 시험 실패 0 · R1 · R2 · R5 · PR1 · CU1 · M3 · S1 · G1 PASS | 5절 |
| 9 | 결함 파일 · INDEX | 끝 — 둘 다 `수정됨`(`검증됨` = Queen 창 게이트 뒤) · BUG-0092 중(추정) → 하 · INDEX 셈 다시 | `BUG-0091.md` · `BUG-0092.md` · INDEX |

## 2. 원인과 고침

### 2.1 BUG-0091 — 설정 정보 탭(하)

- **126줄 전부**(창 · 고치기 전 기준 `86ab840` — `BOKO_UI_DEBUG=1`로 전부 출력, 게이트와 같은 126): 조합 9개 × 7줄 × 2상태(정보 접힘 63 · 라이선스 펼침 63).
  조합 = **의사 로케일 xx · 글자 large**이면서 논리 폭이 1280인 창 전부 — 1280×720(배율 auto · 1.25 · 1.5) · 1280×800(셋) · 1366×768@1.5 · 1920×1080@1.5 · 1920×1200@1.5.
  7줄 = Product · Version · 설명 2(made · promise) · Credits · Credit_fonts · Credit_credit_jua(쪽 아래에 6 px만 보임). 126줄 모두 `outside the screen` 한 종류, x = 483 · 폭 800 →
  오른쪽 끝 1283(> 1280 + EPS 1). ko · en 0줄.
- **원인(실측)**: `_desc()`가 설명 글마다 최소 폭 800(= `2 × CARD_SIZE.x`)을 건다. 쪽은 가로 넘김을 끈 ScrollContainer라 내용 최소 폭만큼 넓어진다.
  Compact 1280 설계 셈 = 여백 48 + 탭 240 + 사이 48 + 카드 여백 48 + **800** + 48 + 48 = 1280(딱 맞음). xx · large에서 탭 글이 길어 탭 줄이 **336**이 되면 쪽 자리(카드 안쪽)는 704인데
  쪽은 800(정보 쪽은 InfoScroll 초점 테두리 여백 · 세로 막대를 더해 814 — 글 왼쪽 끝 483)으로 밀려 카드와 화면 밖으로 나간다. 소리 탭도 같은 `_desc`를 쓰지만 쪽이 800 그대로(480 + 800 = 1280 — EPS 안)라 화면 판정엔 안 걸림.
  headless로 같은 판정 몸통을 돌리면 **같은 126줄이 같은 좌표**로 나온다(`Product [P: (483.0, 163.0), S: (800.0, 47.0)]` — 3절 시험의 고치기 전 실행).
- **고침**(`settings_screen.gd`): `_desc()` = 쪽 폭에서 줄바꿈(최소 폭 없음 — 언어 탭 설명이 P4-I2 uxfix 6에서 이미 이렇게 함) · 라이선스 원문 Label도 최소 폭 800 걷음 ·
  제품 이름(HeadingLabel) 줄바꿈 켬 — 설명만 고치면 xx · large에서 제품 이름(706 px)이 쪽을 720으로 넓혀 카드 안쪽(704) 밖으로 16 px. 고친 뒤 정보 쪽 폭 = 카드 안쪽 폭(704 = 704).
  ko · en 보통 글자 · Regular는 보이는 것이 같다(설명 글은 전에도 쪽 폭만큼 채웠다 — 800은 최소 폭이었을 뿐, Compact ko 보통에서 쪽 = 800).

### 2.2 BUG-0092 — 보상 카드 단추 줄(중(추정) → 하)

- **"가끔"의 까닭**: 보상 모달은 성공 배너 1.2 s 뒤 **실제 시간 Timer**(`CodingEditorScreen._reward_delay` · `UiTokens.BANNER_SEC`)로 열린다. 창 시험은 그동안 퍼즐 성공 멈춤
  (`coding_editor:success`)에서 조합 126을 돌며 창 크기 · 배율 · 언어 · 글자 크기를 바꾼다 → **카드가 어느 조합에서 열리는지 = 기계 · 프레임 빠르기**. `RewardScreen._ready`는 몸통 한도
  (`_clamp_body` — min(내용 높이, 화면 높이 − 216))를 **한 번만** 재고(같은 꼴의 미션 패널 · 새 블록 카드는 `NOTIFICATION_RESIZED` · 몸통 `minimum_size_changed`로 다시 잰다 — 보상만 빠짐),
  다음 멈춤 `reward:w1_s01`이 1280×720부터 잴 때 그 값이 남는다. 1280×720에서 열리면 504로 맞고(게이트 run · 이 작업 창 기준 1번 = 0줄), 큰 화면에서 열리면 넘친다.
- **증거**: 실패 줄 단추 y 688 = 카드 위 여백 24 + 몸통 **648** + 줄 사이 16, **648 = 864 − 216 = 논리 1536×864(1920×1080 · 배율 1.25)의 한도** 그대로. 언어 · 글자 크기 · 배율이 달라도 y 688
  같음(몸통 높이 고정). 카드 높이 ≈ 24 + 648 + 16 + 88 + 30 = 806 → 162줄 = 논리 높이 720(42조합) · 768(12조합) = 54조합 × 단추 3(800 높이는 단추 끝 776 < 800이라 통과).
  headless에서 1536×864에서 열고 1280×720으로 바꾸면 **같은 줄이 같은 좌표**(`Retry [P: (216.0, 688.0), S: (240.0, 88.0)]` · `ToIsland (480, 688)` · `Next (744, 688)`)로 나온다.
  지시서 후보 "몸통이 잰 뒤에 자람(레벨 업 · 업적 · 카드 줄)"은 아님 — 내용은 `_build`에서 한 번에 다 만든다. 둘째 후보 "잴 때 배치가 덜 끝남"은 고침이 함께 덮는다(내용 최소 크기 신호로 다시 잼).
- **고침**(`reward_screen.gd`): `_notification(NOTIFICATION_RESIZED)` → `_clamp_body.call_deferred()` · `Content.minimum_size_changed` → `_clamp_body`(CONNECT_DEFERRED). 한도 식은 그대로.
- **다시 매김 하**: 실제 놀이에서 일어나는 길 = 카드가 열린 채 논리 화면이 작아질 때(창 줄이기 · 전체 화면 → 창 · 다른 모니터)뿐. UI 배율 · 글자 크기 · 언어는 카드 위에서 못 바꾼다.
  일어나도 별 · 값은 보이고 Enter(초점 = 주 행동) · Esc는 듣는다(코드 읽기 — 따로 시험 안 함), 창을 다시 키우면 돌아온다 = TEST_PLAN 8.2 "겉모양 · 사소한 불편".

### 2.3 Core 0.3.2 판 글자

`core/domain/common/core_info.gd` `CORE_VERSION` · `project.godot` `config/version` · `tests/fixtures/saves/v1/new_default.json` `core_version` = 0.3.2 ·
`tests/unit/domain/common/test_core_info_asset_keys.gd` `test_core_version_is_semver_0_3_1` → `…_0_3_2`(호환 목록에 0.3.2 · "아직 없음" = 0.3.3 · 0.4.0) · `CHANGELOG.md` `[0.3.2]`.
`git grep "0\.3\.1"`의 나머지는 판 글자가 아님: `kill_harness.sh`(주석 — 판은 `project.godot`에서 읽음) · `test_p6_f1_*`(머리 주석 "Core 0.3.1 PATCH" — 그 고침의 판) ·
`third_party.md` 사본(대장 바뀐 기록 줄) · `expected_input_actions.json`(guide_toggle가 0.3.1에 들어왔다는 기록) — 그대로 둠. 네 모듈 `minimum_core_version` 0.3.0 그대로.

### 2.4 창 폴더가 찾은 ①의 짝 — 보상 몸통이 🎬 단추를 가로지름(`2e720f6`)

- `ea33f2f`로 창 폴더(`tests/ui` 전체 — 15 testcase)를 돌리자 UX-A03는 통과했지만 **IT-LO-08** `test_shell_windowed.gd` `test_pseudo_locale_xx_no_overflow`가 1줄로 실패:
  `1920x1080/reward:w1_s01: @CenterContainer/Card/Box/Body/Content/ReplayRow/Replay hit area 305.0x7.0 < 64x64`(이 시험은 `clip_problems`에 더해 누를 것의 **보이는** 크기 ≥ 64를 본다 —
  `UiCheck.min_size_problems` · CR-F4).
- 원인(headless로 같은 줄 재현 — 임시 진단 시험, 커밋 안 함): 이 시험에서 보상은 성공 멈춤의 마지막 크기 1280×720(Compact)에서 열리고, 보상 멈춤은 1920×1080 → 1280×720 순서로 잰다.
  xx · Compact 카드의 내용은 929 px. 고치기 전에는 열 때의 한도 504가 남아 🎬(내용 y 857 ~ 929)가 다 가려져 판정 목록에서 빠졌고(넘겨 볼 수 있는 몸통 — 통과),
  ①로 1920×1080에서 한도를 다시 재자 864가 🎬 줄을 가로질러 7 px만 보였다. 같은 가로지름은 고치기 전에도 **열리는 화면에 따라** 날 수 있었다(ko · en을 1536×864에서 — 57 · 25 px, 변이 m3).
- 고침: `_clamp_body`가 넘치는 경우(내용 > 한도) 한도가 누를 것이 든 줄을 가로지르면 그 줄 위에서 끊는다(`_cut_above_pressable` — 줄 위치 = 앞 줄 최소 높이 + 줄 사이). 몸통은 최대 한 줄
  만큼 짧아지고(위 예: 864 → 857) 🎬는 넘겨서 다 본다. 넘치지 않으면(내용 ≤ 한도) 전과 같다. 몸통 안 누를 것은 지금 🎬 하나뿐(카드 줄 · 도전 줄은 글).
- 판정(IT-LO-08 · `ui_check.gd`)은 손대지 않았다.

## 3. 시험 · 변이

새 파일 `tests/integration/ui/test_p6_fl_layout_fixes.gd`(headless — C6가 돌림, R5가 읽는 `gdunit` XML):

| 시험 | 내용 | 고치기 전 | 고친 뒤 |
|---|---|---|---|
| `test_settings_pages_stay_on_screen_with_large_text`(`@test-id BUG-0091`) | 창 7 × 배율 3 × 언어 3 × 글자 크기 2 × 설정 상태 6(소리 · 언어 · 보기 편하게 · 보호자 · 정보 · 정보 펼침) = 756 — 창 시험 판정 몸통 `clip_problems` + 정보 쪽 ≤ 카드 안쪽 폭 + 조건 단언(xx · large 1280×720: 탭 줄 > 240 · 제품 이름 줄바꿈) | 실패 238줄(화면 밖 126 = 창 게이트와 같은 줄 + 카드 폭 112) + 조건 단언 실패 | 통과 |
| `test_reward_buttons_stay_on_screen_after_the_screen_shrinks`(`@test-id BUG-0092`) | 값이 많은 보상 카드를 1536×864 · 1920×1080 × 글자 크기 2 × 언어 3에서 열고(UIManager `open_modal`) → 창 1280×720 · 1366×768 · 1920×1080 × 배율 3 × 글자 크기 2 × 언어 3 = 648 — 단추 줄 화면 안 + `clip_problems` + 조건 단언(연 순간 몸통 > 504인 열기 ≥ 1) | 실패 2,486줄(논리 1280×720 1,795 · 1365×768 618 · 1536×864 73 — 첫 줄들 = 창 게이트 162줄과 같은 좌표) | 통과 |
| `test_reward_replay_row_is_not_cut_to_a_sliver`(BUG-0092 짝 — 태그 없음, `2e720f6` · 태그 걷음 = 끝 커밋 — 6절 N-FL-06) | screen_tour W1 흐름(실제 퍼즐 풀이 → 실제 s01 보상, 🎬 줄 있음)을 Compact 1280×720 · xx에서 열고 창 1280×720 · 1366×768 · 1920×1080 × 배율 3 × 글자 크기 2 × 언어 3 = 54 — 단추 줄 + `clip_problems` + IT-LO-08과 같은 크기 판정(`UiCheck.min_size_problems`) + 조건 단언(1920×1080 xx 보통: 내용 > 한도이고 한도가 🎬 줄을 가로지름) | 통과(고치기 전 코드는 다시 재지 않아 한도 504가 남음 — 가로지름이 없다. 이 시험은 ①의 짝 ②를 지킨다 — 변이 m3) | 통과(11 s) |

- 창 크기는 제품 길: `UIManager.window_size_override` + 설정 `display.ui_scale(_auto)` → `recompute_scale`(배율 · 레이아웃 모드) · 글자 크기 = 설정 + `apply_text_size` · 언어 = `set_locale`.
  headless 창은 1280×720 고정이라 실제 뷰포트 논리 크기 = 1920×1080 ÷ 배율(16:9 — 보상 시험은 이 실제 뷰포트로), 16:10 · 21:9는 화면 노드 크기로(설정 시험 — `run_matrix`와 같음).
- 변이(돌린 뒤 되돌림 · 커밋 안 함): **m1** = `_desc` 최소 폭 800 되돌림 + 보상 다시 재기 둘 다 끊음 → BUG-0091 시험 실패 238줄(= "화면 밖" **126** — 창 게이트와 같은
  9조합 × 14줄 + "정보 쪽이 카드 안쪽보다 넓음" 112) + 조건 단언 실패(쪽이 814로 넓어 제품 이름이 한 줄) · BUG-0092 시험 실패 2,486줄. **m2** = `RESIZED` 다시 재기만 끊음(내용 신호는 남김)
  → BUG-0092 시험 실패 24줄(논리 1280×720) — 둘 다 잡힘. **m3**(`2e720f6` 뒤) = 끊기 뺌(`minf(내용, 한도)`로) → 🎬 시험 실패 4줄(`1920x1080 … xx/normal … Replay hit area 305.0x7.0`
  = 창 폴더 실패 줄 · `1536x864` ko 200×57 · en 221×25 …) — 잡힘. 되돌린 뒤 `cmp`로 고친 파일과 같음 확인.
- 덧붙여 본 것: 고치기 전에는 **ko · en 보통 글자 Compact에서도** 정보 쪽이 814 px(글 800 + 초점 테두리 여백 · 세로 막대)로 카드 안쪽(800)보다 14 px 넓었다(화면 안 — 판정엔 안 걸림, m1의 112줄).
  고친 뒤 정보 쪽 = 카드 안쪽.
- 둘레 시험: `tests/integration/ui` 전체 + `test_asset_check.gd`(BUG-0084 정보 탭) + `test_uxh_check.gd`(H02 · H13 실제 화면 — 설정 정보 탭 포함) = `ea33f2f` 55 suite · 296 testcase 실패 0(14 min 37 s) · `2e720f6` 297 testcase(🎬 시험 더함) 실패 0.

### 3.1 실행한 명령과 결과(headless — `BOKO_GODOT_HOME=build/scratch/FL/home`)

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import` | exit 0(시작 · 새 시험 파일 `.uid` 만들 때 한 번 더) |
| 진단 probe(시험 파일 앞 꼴 — 정보 탭 좌표 · 문제 줄 출력) 고치기 전 → 설명만 → 설명 + 라이선스 + 제품 이름 | 정보 63 · 펼침 63(창 기준과 같은 줄) → 제품 이름이 쪽 720 > 704 → 0줄 · 쪽 = 704. 화면 · 게임 탭 101줄은 셋 다 같음(Q-FL-1) |
| `tools/ci/run_tests.sh --add res://tests/integration/ui/test_p6_fl_layout_fixes.gd`(설정만 고친 코드) | BUG-0091 PASSED · BUG-0092 FAILED 2,486줄 |
| 같은 시험(보상도 고침 — 깃발 방식 · 마지막 꼴) | 2/2 PASSED · 2/2 PASSED(2.3 s · 1.7 s) |
| 같은 시험 — 변이 m1 · m2(위) | 둘 다 FAILED(잡힘) → 되돌린 뒤 `git diff`로 고친 꼴 그대로 확인 |
| 같은 시험(두 화면 파일만 `86ab840`으로 — 정말 고치기 전, 시험은 3개 꼴) | 3 중 2 FAILED — BUG-0091 238줄 + 조건 단언 · BUG-0092 2,486줄 · 🎬 시험 PASSED(위 표 까닭) → 두 파일을 고친 꼴로 되돌림(`git diff` 확인) |
| 임시 진단 시험(screen_tour W1 · xx · 보상 1280×720 열기 → 1920×1080 — 커밋 안 하고 지움) | `ea33f2f`: 1920×1080 몸통 864 · 내용 929 · `Replay hit area 305.0x7.0`(창 폴더와 같음) → 끊기 넣은 뒤 몸통 857 · 🎬 다 가려짐(넘김) · 문제 0 |
| `run_tests.sh --add …/test_p6_fl_layout_fixes.gd`(`2e720f6`) | 3/3 PASSED(2.4 s · 1.8 s · 11.1 s) |
| `run_tests.sh --timeout 3000 --add res://tests/integration/ui --add …/test_asset_check.gd --add …/test_uxh_check.gd` | `ea33f2f` 296 testcase · 실패 0 · exit 0 · `2e720f6` 297 · 실패 0 · exit 0(로그의 `UXH_DIAG s05 end=FAILED`는 그 시험의 진단 출력 — 퍼즐 상태 이름, 시험 실패 아님) |
| `run_tests.sh --add test_core_info_asset_keys.gd --add test_save_data.gd --add test_save_migrator.gd --add test_project_settings.gd`(0.3.2 판 글자) | 32 testcase · 실패 0 · exit 0 |

## 4. 창 시험(UX-A03 · 창 폴더)

`caffeinate -dimsu tools/ci/run_tests.sh --windowed --add res://tests/ui/test_puzzle_layout_windowed.gd --report-dir res://build/fl/wnd_<n>`(`BOKO_UI_DEBUG=1` — 문제 줄 전부):

| 실행 | 코드 | 결과 | 문제 줄 | 시간 |
|---|---|---|---|---|
| 기준(고치기 전) | `86ab840` | FAILED | 126(전부 `settings:info*` — 2.1절) · `reward` 0(BUG-0092 이번엔 안 나옴) | 5 min 44 s |
| 1회차 1 | `ea33f2f` | PASSED(1 testcase · 실패 0) | 0 | 6 min 35 s |
| 1회차 2(바로 이어서) | `ea33f2f` | PASSED | 0 | 5 min 55 s |
| 1회차 3(바로 이어서) | `ea33f2f` | PASSED | 0 | 5 min 55 s |
| 1회차 창 폴더 전체(`--windowed`, `--add` 없음) | `ea33f2f` | **15 중 14 통과** — IT-LO-08 `test_pseudo_locale_xx_no_overflow` 실패 1줄(`1920x1080/reward:w1_s01 … Replay hit area 305.0x7.0 < 64x64` — 2.4절) | — | 11 min 28 s(rc 100) |
| **2회차 1** | `2e720f6` | PASSED | **0** | 5 min 57 s |
| **2회차 2**(바로 이어서) | `2e720f6` | PASSED | **0** | 6 min 0 s |
| **2회차 3**(바로 이어서) | `2e720f6` | PASSED | **0** | 5 min 57 s |
| **2회차 창 폴더 전체**(바로 이어서) | `2e720f6` | **15 / 15 PASSED**(UX-A03 · IT-LO-08 포함 · 실패 0) | — | 11 min 32 s(rc 0) |

- 홈 `build/scratch/FL/home_wnd` · 매번 앞에 화면 풀림 확인(0) · 창 실행 동안 작업 나무의 코드는 그 커밋 그대로(결함 문서 · 이 메모만 고치는 중) · headless 실행과 겹치지 않게 차례로.
- BUG-0092는 "가끔"이라 창 통과 3번만으로는 증명이 약하다 — 고침의 증거는 조건을 일부러 만드는 headless 시험(3절, 고치기 전 늘 실패 · 뒤 늘 통과)이고, 창 3번은 "다른 것이 새로 안 생김" 확인이다.

## 5. 전체 headless CI

`BOKO_GODOT_HOME=build/scratch/FL/home caffeinate -dimsu tools/ci/to 18000 tools/ci/run_ci.sh --phase 6 --rehearsal`(깨끗한 나무):

| 회 | run | 커밋 | 판정 | 실패한 검사 | 그 밖 |
|---|---|---|---|---|---|
| 1 | `20261219T033003Z-3b7871d-fr86` | `3b7871d`(문서 커밋) | FAIL failed_checks=2 | **R2 dup=1(`BUG-0092` — 두 함수에 태그)** · R3 not_executed=9(모두 창 ID — 허용) | C6 1,883 testcase 실패 0(46 min 50 s) · R1 missing 0 · R5 BUG-0091 · 0092 ok · PR1 · CU1 · M3 · S1 · G1 PASS |
| **2** | `20261219T050742Z-05ac53e-pnsm` | `05ac53e`(짝 시험 태그 걷음) | FAIL failed_checks=1 | **R3만** not_executed=9(ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01 · SCN-02 · SCN-03 · UX-A03 · UX-A09 — 모두 창 ID, failed 0) | **C6 1,883 testcase 실패 0**(47 min 26 s) · V1~V12 PASS · **R1** required 663 missing 0 · **R2** dup 0 · **R5** BUG-0091 · 0092 ok · **PR1** PASS(worlds 4 → 5 · diffs 0) · **CU1** PASS · **M3** PASS(157 checks · 44 stages) · **S1** PASS · **G1** PASS(dirty=False) · C6 단계 2,857 s(한도 15,000) · PR 2,874 s(한도 16,100) |

- 1회 R2: `check_required_tests.py`는 ID 하나에 함수 하나(BUG-* 포함 — 중복 금지). 짝 시험의 `@test-id BUG-0092`를 걷어 BUG-0073 짝 시험과 같은 꼴로(N-FL-06).
  1회 증거(planned_tests.json · gdunit XML)를 scratch에 복사해 고친 나무로 검사기만 다시 돌림 → dup 0 · R2 통과 · R5 둘 다 ok · 남은 실패 = R3(창 ID 9)뿐.
- 2회 = 지시서 기대와 같음(시험 실패 0 · R1 missing 0 · PR1 · CU1 · M3 · S1 · G1 PASS · R3의 창 ID not_executed만 실패). 끝 메모 커밋은 이 메모만 바꾼다(코드 · 시험 그대로 — P6-M `ce2c44d`와 같은 꼴).
- 창 결과(4절 2회차)는 `2e720f6`에서 쟀다. `05ac53e`는 headless 시험 파일의 주석 한 줄(태그) · 문서만 바꿔 제품 코드가 같다(`git diff 2e720f6 05ac53e -- presentation core` 빈 것).

## 6. 지시와 다르게 한 것 · 내가 정한 것

| ID | 무엇 | 왜 |
|---|---|---|
| N-FL-01 | 제품 이름(Product)도 줄바꿈 켬 — 지시 "설명 글 최소 폭"보다 한 줄 더 | 설명만 고치면 xx · large에서 제품 이름 706 px가 쪽을 720으로 넓혀 카드 안쪽(704) 밖 16 px(화면 안이라 판정엔 안 걸림). 같은 결함(정보 쪽이 카드보다 넓음)이라 함께. ko · en은 한 줄 그대로 |
| N-FL-02 | 보상 고침은 미션 패널 · 새 블록 카드의 꼴(`NOTIFICATION_RESIZED` + 내용 `minimum_size_changed` CONNECT_DEFERRED)을 그대로 | 같은 화면 안전망이 화면마다 다르게 움직이지 않게. 처음에 짠 "한 틀에 한 번" 깃발 방식은 걷음(같은 결과 · 코드 더 많음) |
| N-FL-03 | BUG-0091 시험 상태에서 화면 · 게임 탭을 뺌 | 그 둘은 다른 원인(고정 폭 선택 단추 줄)으로 넘친다 — 고침 밖, 7절 Q-FL-1. 판정 규칙을 줄인 것이 아니라 이 시험이 보는 상태를 고른 것(창 시험 · 화면 순회 · 판정기는 손대지 않음) |
| N-FL-04 | 창 기준 실행은 고친 파일을 저장하기 전에 띄웠지만, 설정 화면 스크립트는 시험 도중(표 걷기 — 화면을 처음 열 때) 읽히므로 고친 `_desc`가 섞였을 수 있었다 → 결과는 126줄 그대로(고치기 전 동작)라 기준으로 씀 | 실제로 섞이지 않았음 = 결과 줄이 게이트와 같음. 보상 스크립트는 `class_name`이라 시험 시작 때 읽힘(고치기 전) |
| N-FL-05 | 보상 몸통 끊기(`_cut_above_pressable` — `2e720f6`)를 더함 — 지시 "두 결함만 고침"에서 한 걸음 더 | ①(다시 재기)만으로는 창 폴더 IT-LO-08이 새로 실패했다(2.4절 — 게이트를 막음). 판정을 고칠 수 없으니 제품이 "넘치는 몸통 끝에 단추가 몇 px만 보이는" 상태를 만들지 않게 했다. 넘치지 않는 카드는 전과 같고, 넘칠 때 몸통이 최대 한 줄만큼 짧아진다(🎬는 넘겨서 다 봄). BUG-0092의 고침 안(같은 `_clamp_body`)이라 따로 결함 번호를 받지 않음 — Q-FL-6 |
| N-FL-06 | 짝 시험 `test_reward_replay_row_is_not_cut_to_a_sliver`의 `@test-id BUG-0092` 태그를 걷음(끝 커밋) | 전체 CI 1회(`3b7871d`)가 R2 dup=1로 실패 — ID 하나에 함수 하나. BUG-0092 태그는 조건을 만드는 시험 하나에, 짝 시험은 태그 없이(BUG-0073 짝과 같음). 시험 내용은 그대로 |

## 7. Queen 질문 · 요청

| ID | 질문 · 요청 | 내 제안 |
|---|---|---|
| Q-FL-1 | **설정 화면 · 게임 탭도 넘친다(이번 결함과 다른 원인 — 게이트 밖)**: headless 같은 판정 몸통으로 101줄(고치기 전후 같음) — 화면 탭 74(UI 크기 「1.5」 등 선택 단추 줄 · 품질 · 창 — **en · large 1280×720에서도** `Choice_ui_scale_1_5 [P: (1085, 248), S: (213, 64)]` 끝 1298 > 1280 · xx · normal · xx · large) · 게임 탭 27(힌트 권하기 단추 6개 줄 → 쪽 834 px, 그 쪽 폭으로 설명 글도 826 px — xx · large). 원인 = 고정 폭 선택 단추 줄(HBox)이 줄바꿈하지 않음(P4-U부터). 창 화면 순회가 설정의 소리 · 언어 · 정보만 들러 게이트에 안 걸림 | 새 결함 번호(하 — en은 출시 언어라 하~중) · Phase 7 고침(선택 줄을 HFlow로 · 또는 이름 칸 위 줄로). 고칠 때 화면 순회 `states_of(&"settings")`에 display · gameplay를 더하면 창 게이트가 지킨다(더하기만 하면 지금은 게이트가 실패) |
| Q-FL-2 | 소리 탭 쪽(슬라이더 줄 — 쪽 최소 폭 800 px, 고친 뒤에도)이 xx · large에서 카드 안쪽(704)보다 넓다 — 화면 안(1280 안)이라 판정에 안 걸리지만 카드 오른쪽 여백 위로 그려짐 | Q-FL-1과 함께 보기(판정은 화면만 보므로 카드 넘침은 사람 확인 몫) |
| Q-FL-3 | BUG-0092 다시 매김 중(추정) → **하**(2.2절) | 받아들임 요청 |
| Q-FL-4 | 보상 카드의 Compact/Regular 크기(모달 폭 · 별 · 카드 크기)는 지금도 **열 때** 정한다 — 열린 채 화면이 바뀌면 크기 꼴은 그대로고 몸통만 다시 잰다(늘 화면 안 — 논리 화면은 언제나 ≥ 1280×720이라 모달 폭 1200도 들어감) | 그대로(다시 만들면 연출 · 초점이 처음으로 돌아감). 정본 요청 없음 |
| Q-FL-5 | 창 시험 `reward:w1_s01` 멈춤의 "열린 조합"은 여전히 실제 시간으로 정해진다(이제 제품이 어느 조합에도 맞으므로 결과는 같음) | 시험 손댈 것 없음 — 결정적인 몫은 새 headless 시험이 맡음 |
| Q-FL-6 | N-FL-05 보상 몸통 끊기를 BUG-0092 고침 안으로 볼지(지금 그렇게 기록), 따로 결함 번호를 줄지 — 고치기 전에도 열리는 화면에 따라 🎬가 몇 px만 보일 수 있었다(ko · en 1536×864 — 변이 m3) | BUG-0092 안으로(같은 안전망의 같은 함수 · 같은 커밋 묶음 · 같은 시험 파일) |

정본 바꿈 요청(선택 — 정본은 고치지 않았다): **R-FL-1** UI_UX_SPEC §6.12(보상 화면)는 단추 수 · 크기 · 입력만 정하고, "몸통이 화면보다 길면 몸통만 세로로 넘기고 단추 줄은 늘 보인다"는
구현 쪽 안전망(`reward_screen.gd` 주석 — 실패 패널 §6.8과 같은 꼴)에만 있다. §6.12에 한 줄 — "몸통이 화면보다 길면 몸통만 넘기고 단추 줄은 늘 보인다(창 크기 · 배율 · 언어 · 글자
크기가 바뀌면 다시 잼) · 넘김 끝이 누를 것을 가로지르지 않는다(BUG-0092)" — 을 더하는 것을 제안(정본 담당).
