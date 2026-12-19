# Phase 7 메모 — P7-O2 설정 · 보코 상태 (BUG-0089 · BUG-0093) (작업자 메모, 정본 아님)

> 지시: Queen → P7-O2(2026-12-19 — 브리프 `PHASE7_STEP1_BRIEF.md` 3.5절, D-130). 기준 커밋 `c998796`(`git merge-base --is-ancestor` 참 — 확인함).
> 읽은 것: 브리프 1 · 2 · 3.5절 · `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE6_STEP1_BRIEF.md` 2절 · `PHASE7_PLAN.md` 부록 A "BUG-0093 범위" ·
> `PHASE7_SURVEY_STRUCTURE.md` C-3 · C-4 · `PHASE7_SURVEY_TESTS.md` D절 · `docs/quality/defects/{BUG-0089,BUG-0093,BUG-0091}.md` ·
> `docs/adr/ADR-0024-scene-and-resource-lifecycle.md` · `settings_screen.gd` · `character_status_screen.gd` · `screen_tour.gd` · `test_p6_fl_layout_fixes.gd`(BUG-0091 회귀) ·
> 설정 · 보코 상태를 여는 기존 시험 전부(2절 표) · `bench_p6.gd`(측정 대본) · `2026-12-18_M4-DEV_P6_polish.md`(측정 기록).
> 격리 홈 `BOKO_GODOT_HOME=build/scratch/O2/home`(headless). 다른 작업자가 동시에 시험을 돌린다 — **시간 값은 모두 "부하 중 · 참고"**(판정 · 주장에 쓰지 않음, 브리프 2절).
> 화면 = 잠김(`CGSSessionScreenIsLocked` = true, 2026-12-19 확인) → 창 레이아웃 시험(UX-A03 · W1)은 **창 실행 대기**.

## 1. 진행 표

| # | 할 일 | 상태 | 근거 |
|---|---|---|---|
| 0 | 시작 확인 · import | 끝 — 기준 커밋 조상 참 · `--import` exit 0 | — |
| 1 | 기존 시험이 기대는 것 조사 · 비용 나눠 보기 | 끝 | 2 · 3절 |
| 2 | 회귀 시험 먼저 — 고치기 전 실패 확인 | 끝 — 두 태그 시험 모두 고치기 전 FAILED(11 failures) | 4절 |
| 3 | 설정(BUG-0089): 여는 틀의 운영체제 음성 목록 묻기 빼기 · 화면 동안 한 번 | 끝 | 3 · 5절 |
| 3′ | 설정 탭 지연 생성(브리프 문구) | **하지 않음 — 소유 밖 기존 시험 둘이 깨짐**(N-O2-01 · Q-O2-1) | 2절 |
| 4 | 선택 줄 줄바꿈(BUG-0093) + 슬라이더 폭 맞춤 + 화면 순회 탭 넷 | 끝(같은 커밋) | 5절 |
| 5 | 보코 상태 미리보기 다음 틀(BUG-0089) · 미리 데우기 검토 | 끝(데우기 = 검토만 — Q-O2-2) | 5 · 6절 |
| 6 | 결함 파일 두 개 `수정됨` | 끝(고침과 같은 커밋) | 결함 파일 |
| 7 | 관련 기존 headless suite · 끝 CI `--phase 6` 한 번 | 끝 — 고침 커밋 `5eb22d6`에서 run `20261219T110124Z-5eb22d6-19qd` | 7절 |

## 2. 기존 시험이 설정 · 보코 상태에 기대는 것 (조사)

| 시험(소유 밖) | 기대는 것 | 탭 지연 생성이면 |
|---|---|---|
| `tests/integration/ui/test_settings_p4.gd` `test_p6_accessibility_switches_are_shown` | `ui.push(&"settings")` **바로 뒤(틀 0)** `find_child("Row_high_contrast" · "Row_color_patterns" · "Row_read_aloud")`(보기 편하게 탭 — 고르지 않음) | **실패**(노드 없음) |
| `tests/integration/ui/test_p6_fl_layout_fixes.gd` BUG-0091 `test_settings_pages_stay_on_screen_with_large_text` | 열고 3틀 뒤 고르기 전에 `find_child("Page_info")` · `find_child("Product")`를 잡아 두고 뒤에 씀 | **실패**(null — `Product.get_line_count()`) · BUG-0091 R5도 깨짐 |
| `test_settings_p4.gd` `test_accessibility_and_gameplay_choices_store_values` | 고르지 않은 탭의 `press_choice` | 시험 API가 쪽을 만들게 하면 통과 |
| `test_settings_p4.gd` `test_settings_without_a_consumer_are_not_shown` | 숨은 설정 줄 = null | 통과(뜻이 약해짐) |
| `test_accessibility_p6.gd` 둘 · `test_screen_hit_areas.gd` · `screen_tour` · `test_p6_i0_wiring.gd` · `test_full_game_playthrough.gd` · `test_asset_check.gd` | `select_tab` 뒤에 찾음 | 통과 |
| `test_character_status_screen.gd` · `test_equipped_cosmetic.gd` · `test_full_game_playthrough.gd` | 열고 ≥ 2틀 뒤 `get_preview_rig()` · `get_preview_viewport()` | 통과(다음 틀에 만듦) |
| `tests/performance/bench/bench_p6.gd`(측정 대본) | 열고 **1틀** 뒤 `get_preview_viewport()` · `get_preview_rig()` 약한 참조(`had_preview`) | 게터가 아직 안 만든 미리보기를 그때 만들게 함 → 그대로(1틀 뒤 = 연 틀이 끝난 뒤) |

→ **N-O2-01**: 브리프 3.5절 "처음 보이는 탭만 첫 틀에 만들고 나머지는 탭을 고를 때"는 위 두 시험(소유 밖 — 지시 "기존 설정 시험은 모두 통과")과 함께 설 수 없다
(틀 0에 고르지 않은 탭의 노드를 찾는다). 그래서 **탭 지연 생성은 하지 않았다**. 대신 3절 실측으로 여는 틀의 가장 큰 몫(운영체제 음성 목록)을 뺐다. Queen 결정 Q-O2-1.

## 3. 비용 나눠 보기 (실측 — 부하 중 · 참고, 판정 · 주장에 쓰지 않음)

- **headless 설정 열기**(임시 탐침 시험 — 커밋 안 함, Apple M4 · 셸 `Rig`): `ui.push(&"settings")` 10.4 ~ 11.1 ms(첫 번째 37.2 ms) — 나눠 보면 장면 만들기 · setup · bind_ui
  2.9 ~ 3.3 ms + **트리에 붙이기 7.1 ~ 7.4 ms**, 그다음 틀 0.5 ~ 0.8 ms. 노드 192개 중 탭 쪽 내용 118(소리 21 · 화면 25 · 언어 4 · 보기 편하게 25 · 게임 24 · 보호자 2 · 정보 17).
  쪽 만들기 함수만(트리 밖): 소리 0.11 · 화면 0.21 · 언어 0.03 · 보기 편하게 0.18 · 게임 0.46 · 보호자 0.02 · 정보 0.24 ms. → 소리 밖 여섯 쪽을 미루면 아끼는 몫 ≈ 5 ms(추정 — 노드 비율).
- **운영체제 음성 목록**(창 모드 짧은 탐침 `DisplayServer.tts_get_voices_for_language` — 창은 그리지 않고 바로 끝남, M4 · macOS 27.2): ko 9개 **68.7 ms**(첫 번) · en 41개 42.9 ·
  ko 41.6 · en 43.1 · ko 41.8 ms. headless 표시 서버는 TTS가 없어 headless 시험에서는 이 비용이 안 보인다.
- 고치기 전 코드는 설정을 열 때 `_refresh()`(setup) → `is_read_aloud_available()` → `list_voices()`로 **한 번**, 값 하나를 바꿀 때마다 **두 번 더**(`_on_choice` → `_refresh` ·
  `settings_changed` → `_refresh`) 물었다(4절 고치기 전 실패 줄 `["ko", "ko", "ko"]`). 제품 · 벤치 빌드는 `GodotSpeechAdapter`(project.godot `text_to_speech=true`).
- **해석(추정)**: M4 설정 열기 ~110 ms(P6-M 기록) = 음성 목록 ~42 ~ 69 + 만들기 · 붙이기 ~10 + 그리기 첫 틀(글리프 · 아이콘 · 캔버스 — 벤치는 실행마다 새 프로세스라 차가움) 나머지.
  탭 지연 생성보다 음성 목록 빼기가 몫이 크다. 확인은 단계 2 · 4 P7-M 같은 시각 A/B(BENCH-05 `--p6=ui`).
- **새 결함 후보(Queen에게 — 번호는 Queen)**: `presentation/ui/widgets/speak_button.gd` `is_available()`도 읽어 주기가 켜져 있으면 단추를 만들 때마다 · 설정 · 언어가 바뀔 때마다
  `list_voices()`를 묻는다(실패 패널 · 힌트 카드 · 미션 패널 · 배움 노트 — 그때마다 ~42 ms 추정). 근본 고침 후보 = `core/infrastructure/platform/godot_speech_adapter.gd`가 언어별 목록을 잠깐(또는 앱 동안) 기억.
  둘 다 소유 밖 — 변경 요청 CR-O2-2.

## 4. 회귀 시험 (`tests/integration/ui/test_p7_o2_settings_status.gd` — 새 파일, headless C6)

| 함수 | 태그 | 고치기 전(`c998796` 코드 + 이 시험) | 고친 뒤 |
|---|---|---|---|
| `test_settings_every_tab_stays_inside_the_screen_and_the_card` | `## @test-id BUG-0093` | **FAILED** — 문제 216줄 = 화면 밖 101줄(화면 탭 74 · 게임 탭 27 — 결함 파일의 101줄과 같음) + 쪽 > 카드 안쪽 115줄(화면 66 · 게임 20 · 소리 20 · 보기 편하게 9 — ko · en 보통 Compact 화면 탭도 812 > 800) + "Row_ui_scale · Row_offer_hints_after_failures did not wrap" | PASSED(문제 0) |
| `test_wrapped_choice_rows_keep_the_keyboard_order` | 없음(짝) | — | PASSED — 접힌 줄에서 실제 Tab 차례 = 트리 차례 14단추 · FOCUS_ALL · Enter로 고름 |
| `test_opening_settings_and_status_keeps_slow_work_out_of_the_first_frame` | `## @test-id BUG-0089` | **FAILED** — "settings asked the OS voice list while opening: [ko]" · 소리 탭에서 값 하나 바꾸니 `[ko, ko, ko]` · 같은 언어 다시 `[ko ×5]` · "preview built in setup" · "the preview was built in the frame that opened the screen" | PASSED |

- 조합(BUG-0093) = BUG-0091 시험과 같은 C-11: 창 7 × UI 배율 3 × 언어 3(ko · en · xx) × 글자 2 × 설정 상태 8(탭 일곱 + 정보 라이선스 펼침) = 1,008 판정. 판정 몸통 = 창 UX-A03 `clip_problems` + **쪽 폭 ≤ Pages 폭**(BUG-0091 시험의 정보 탭 검사를 모든 탭으로). 읽어 주기 줄도 재도록 FakeSpeechPort(ko · en · xx 음성).
- **변이**: 슬라이더 폭 맞춤을 끄면(`_fit_slider_widths` 첫 줄 return) BUG-0093 FAILED — 카드 밖 38줄(소리 20 · 게임 18). 고치기 전 실행이 선택 줄 · 음성 목록 · 미리보기 셋을 모두 잡았다(위 표).
- BUG-0089 대리 판별(시간 아님): ① 설정 — FakeSpeechPort `list_calls`: 열 때 · 소리 탭에서 값 바꿈 = 0 → 「보기 편하게」 탭 = `[ko]`(줄 보임) → 값 바꿈 · 탭 오감 = 그대로 → xx(음성 없음) = `[ko, xx]`(줄 숨김) → ko = 그대로(줄 보임) → 포트 바꿈 = 새 포트에 `[ko]`.
  ② 보코 상태 — 연 직후 · 1틀 뒤 SubViewport 0개(자리 카드 `Preview`는 있음) → 3틀 뒤 1개 · own_world_3d · 카메라 · 리그 = 장착을 입힌 기준 리그와 같은 모습 · 카드 사각형 그대로 → ← 뒤로 → 뷰포트 · 리그 해제.

## 5. 고침 (Core 다음 PATCH — 판 글자 · CHANGELOG는 단계 3 P7-I)

- `presentation/menus/settings/settings_screen.gd`
  - **선택 줄(BUG-0093)**: `[이름 칸 240 — 줄바꿈 | 단추 묶음 HFlowContainer "Choices"(남은 폭 · 간격 16)]`. 넓으면 예전과 같은 한 줄, 좁으면 단추가 이름 칸 오른쪽에서 다음 줄로. 단추 이름 · 크기 · 차례(Tab = 트리 차례) 그대로.
  - **슬라이더 폭(BUG-0093 — 결함 파일 "소리 탭 슬라이더 줄 최소 폭도 함께")**: 소리 4개 · 실행 속도 = `min(정한 폭 480 · 360, 카드 안쪽 폭 − 세로 막대 − 그 줄의 다른 칸)`, 하한 160. 다시 재는 때 = Pages 크기 · 그 쪽 다시 놓기. 넓을 때는 WF-11 트랙 480 그대로.
    실행 속도 이름 칸도 줄바꿈(선택 줄과 같게).
  - **음성 목록(BUG-0089)**: `is_read_aloud_available()` = 포트 id · 언어별로 이 화면 동안 한 번만 묻는다. 읽어 주기 줄 · 설명은 처음 숨김, 「보기 편하게」 탭을 볼 때(또는 묻지 않고 알 때 — 포트 없음 · 이미 물음) 정한다.
    「기본값으로」의 "보이는 값만"(N-AX-09)은 그대로(그 탭에서 부름).
- `presentation/menus/character_status/character_status_screen.gd`(BUG-0089): 미리보기 자리 카드는 연 틀에, 안의 3D(SubViewport · 환경 · 해 · 카메라 · 리그)는 `_process` 2번째(다음 틀)에 만든다.
  게터(`get_preview_viewport` · `get_preview_rig` — 시험 · 진단)와 입기(반짝 = `core.sfx.equip`의 화면 짝)는 아직이면 그때 만든다. `release_preview()`는 아직 안 만든 것도 막는다 — "닫으면 해제" 그대로.
- `tests/integration/ui/screen_tour.gd` `states_of(&"settings")`: sound · **display** · language · **accessibility** · **gameplay** · **parent** · info · info_licenses(탭 차례) — 고침과 같은 커밋.

## 6. 보코 상태 "리그 · 재질 미리 데우기" 검토 (구현 안 함 — Q-O2-2)

- P6-M 기록: 월드맵 위 열기 196.6 · 206.3 ms, 허브 위 52 ~ 59 ms. 허브에는 보코 리그가 이미 그려져 셰이더 · 재질이 데워져 있고 월드맵에는 없다 → 차이 ~150 ms는 **리그 재질의 첫 그리기(셰이더 컴파일)**로 보인다(추정 — 조사 PB C-3과 같음, 확인 안 함).
- 이번 고침은 그 일을 **연 틀에서 다음 틀로 옮길 뿐**이다 — 월드맵 위에서는 둘째 틀이 여전히 100 ms를 넘을 수 있다(측정 몫 P7-M). 연 틀(2D)과 3D 첫 그리기가 한 틀에 겹치지 않게 된 것.
- 데우기 후보: 부팅 로딩 덮개 뒤(또는 월드맵 첫 진입 덮개 뒤)에서 보코 리그를 화면 밖 SubViewport(own_world_3d)에 한 틀 그리고 해제 — 노드 · 자원은 남지 않아 ADR-0024 "닫으면 해제"를 바꾸지 않는다(GPU 셰이더 캐시만 남음).
  자리는 App 부팅 순서 · SceneManager(소유 밖 · Core). Compatibility 렌더러에 디스크 셰이더 캐시가 있는지 · 꾸미기 재질 변형까지 데워지는지는 확인 안 함. → 단계 3에서 기준 기기 값을 보고 Queen이 정함.

## 7. 실행한 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import`(시작 · 새 시험 파일 `.uid`) | exit 0 |
| `run_tests.sh --add …/zz_o2_probe.gd`(임시 탐침 — 지움) | 3절 값 |
| `tools/ci/g --path . --resolution 320x240 -s build/scratch/O2/tts/tts_probe.gd`(창 모드 짧은 탐침 — 그리기 없음) | 3절 값 |
| `run_tests.sh --add …/test_p7_o2_settings_status.gd`(고치기 전 — `BOKO_UI_DEBUG=1`) | 2 testcase · 11 failures · exit 100(4절) |
| 같은 것(고친 뒤) | 3 testcase · 실패 0 · exit 0(4.1 s) |
| 변이 — 슬라이더 폭 맞춤 끔 | BUG-0093 FAILED 38줄 · 나머지 PASSED(되돌림 확인 `cmp`) |
| 변이 — 선택 단추를 줄(HBox)에 바로 넣음(HFlow 안 씀) | BUG-0093 FAILED(화면 밖 349 · 카드 밖 95 — 화면 탭 375 · 게임 60 · 보기 편하게 9, "did not wrap" 둘) · 키보드 차례 시험 FAILED(조건 단언) · BUG-0089 PASSED(되돌림 확인 `cmp`) |
| `run_tests.sh --add res://tests/integration/ui --add res://tests/integration/app` + `test_equipped_cosmetic` · `test_asset_check` · `test_uxh_check` · `test_localization_screens` · `test_scene_transition_leaks` · `test_full_game_playthrough`(고친 뒤 · headless · 부하 중) | **68 suite · 348 testcase · 0 errors · 0 failures** · exit 0(23 min — 부하 중 · 참고). 설정 · 보코 상태 · 화면 순회(설정 상태 8) · 접근성 · BUG-0091 · 장착 · 키보드 · 장면 누수 포함. 끝에 엔진 줄 `ERROR: 9 resources still in use at exit` — GdUnit 판정 밖(PHASE6_NOTES_F1 105줄과 같은 종류), 고치기 전 같은 묶음과 비교는 안 함 |
| 마지막 시험 파일로 다시: 새 시험 + `test_settings_p4` · `test_accessibility_p6` · `test_p6_fl_layout_fixes` | 16 testcase · 실패 0 · exit 0(위 큰 묶음이 도는 사이 새 시험에 줄 검사를 더해서 다시 돌림) |
| R1 · R2 · 추출기(커밋 전) | R1 exit 0 `checks=192 passed=192 findings=0` · R2 exit 0(`Must REQ 457` · `owner-exact 456` · `nowhere 0` — 출력 폴더 되돌림) · `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |
| `tools/ci/run_ci.sh --phase 6`(깨끗한 트리 `5eb22d6` · G1 dirty=False · 부하 중) | run_id `20261219T110124Z-5eb22d6-19qd` · `CI_VERDICT RESULT: FAIL failed_checks=2` = **PR1 `not_run` · R3 창 모드 `not_executed` 9개(ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09 — 모두 windowed)뿐**(브리프가 정상이라 한 FAIL). `required_tests.json` failed **0** · missing 0 · R1 required 663 missing 0 · R2 dup 0 · R4 665 · R5 PASS(BUG 27개 모두 ok — BUG-0089 · BUG-0093 ok). testcase **1,886**(게이트 1,883 + 새 3) · XML 실패 0. 그 밖 검사 모두 pass(V1~V12 · CU1 · PI · L1 · T1 · M1~M7 · S1 · G1). 52 min |
| 창 레이아웃 시험 UX-A03 · W1(`tests/ui/*_windowed.gd`) | **창 실행 대기** — 화면 잠김(2026-12-19) |

## 8. 변경 요청 · Queen 결정 요청

- **Q-O2-1(탭 지연 생성)**: 브리프대로 탭 지연 생성까지 하려면 소유 밖 시험 두 곳을 "탭을 고른 뒤 찾기"로 바꿔야 한다 — CR-O2-1: ① `tests/integration/ui/test_settings_p4.gd` `test_p6_accessibility_switches_are_shown` 처음에
  `screen.call(&"select_tab", &"accessibility")`(자동 음소거 줄은 소리 탭이라 그 전에 확인) ② `tests/integration/ui/test_p6_fl_layout_fixes.gd` 90 · 91줄 `Page_info` · `Product`를 정보 탭을 고른 뒤 찾기.
  그다음 P7-O2(또는 단계 3)가 `settings_screen.gd`에 "처음 고를 때 쪽 만들기 + 시험 API(`press_choice` · `selected_choice` · `apply_defaults_now` · `get_parent_button` · `set_licenses_shown`)가 그 쪽을 만들기"를 넣는다.
  실측(3절)으로는 아끼는 몫이 M4에서 ~5 ms(추정)라 음성 목록(~42 ~ 69 ms)보다 작다 — 권장: P7-M 같은 시각 A/B로 이번 고침 뒤 설정 열기 첫 틀을 재고, 기준 기기에서 아직 100 ms를 넘으면 그때.
- **CR-O2-2(새 결함 후보)**: 3절 끝 — `speak_button.gd` · `godot_speech_adapter.gd`의 음성 목록 반복 묻기(소유 밖).
- **CR-O2-3**: `tests/integration/ui/test_accessibility_p6.gd` 134 ~ 138줄은 `row.get_children()`에서 Button을 찾는데, 선택 단추가 이제 `Row_*/Choices` 아래라 그 고리는 **아무것도 단언하지 않고 통과**한다(뜻이 약해짐 — 실패는 아님).
  제안: `row.find_children("*", "Button", true, false)`. 같은 뜻의 단언은 새 시험 `test_wrapped_choice_rows_keep_the_keyboard_order`가 한다(FOCUS_ALL · Tab 차례).
- **Q-O2-2(미리 데우기)**: 6절 — 월드맵 위 보코 상태 둘째 틀이 기준 기기에서 100 ms를 넘으면 부팅 덮개 뒤 리그 데우기(App · SceneManager 소유) — 단계 3 결정.
- **측정 대본 참고(변경 요청 아님)**: `bench_p6.gd` `_status_cycles`는 1틀 뒤 게터로 미리보기 참조를 잡는다 — 게터가 그때 만들므로 `had_preview`는 그대로 참. 다만 그 틀의 시간에는 미리보기 만들기가 들어간다(고치기 전에는 연 틀에 들어갔다).

## 9. 후속 — Queen D-132 (2026-12-19 · main `95c1307` 병합 뒤)

Queen 결정: N-O2-01 받아들임(탭 지연 생성은 지금 안 함 — CR-O2-1 보류, RD-LOW 값을 본 뒤) · Q-O2-2(부팅 리그 데우기) 단계 3으로. 할 일 셋(각각 커밋).
`git merge main`(`95c1307` — BUG-0095 파일 · P7-T 도구 등) = 충돌 없음.

### 9.1 CR-O2-3 판별력 복구 (`tests/integration/ui/test_accessibility_p6.gd` — 소유 넘겨받음)

- `test_settings_new_rows_fit_and_take_focus` 끝 키보드 확인: `row.get_children()`(바로 아래 자식만 — 줄바꿈 뒤 단추가 `Row_*/Choices` 아래라 0개) →
  `row.find_children("Choice_*", "Button", true, false)` + **단추 수 = 2(끔 · 켬)** + 단추마다 `visible` · FOCUS_ALL.
- 변이(설정 화면에 잠깐 넣고 되돌림 — `cmp` 확인):

| 변이 | 고친 시험 | 고치기 전 시험 |
|---|---|---|
| 없음 | PASSED | — |
| 색 무늬 줄 「켬」 단추 숨김(`visible = false`) | **FAILED** "color_patterns: Choice_color_patterns_true hidden" | PASSED(아무것도 단언 안 함) |
| 색 무늬 줄 「켬」 단추 뺌(만들고 바로 free) | **FAILED** "color_patterns: 1 choice buttons (want off + on)" | PASSED(아무것도 단언 안 함) |

### 9.2 BUG-0095 — 음성 목록 기억을 어댑터 한 곳에 (소유 넘겨받음: `speak_button.gd` · `godot_speech_adapter.gd` · `test_godot_speech_adapter.gd`)

- **고치기 전 실측**(새 시험을 먼저 씀 — headless, 운영체제 질의 자리 `_voices`만 바꿔 세는 하위 클래스): 설정 「보기 편하게」 두 번 = 2번(화면마다 따로 기억) ·
  🔊 다섯(미션 패널 + 따로 넷) = 누적 12 · 고대비 바꿈 · 패널 다시 열기 · 설정 다시 = 20 · en = 36 · ko로 돌아옴 = **51**(기대 3) → FAILED 5 단언.
- **고침**: `GodotSpeechAdapter`가 언어별로 기억(`_known_voices` — `list_voices` · `speak` 둘 다). 운영체제 질의 = `_voices` 한 자리(시험 이음매).
  비우기: ① 기억과 다른 언어를 물으면(언어 바뀜 — 조립 없이 돈다) ② `watch_settings(events, settings)` — `accessibility.read_aloud` 값이 바뀔 때만(메서드 Callable 구독 ·
  다시 부르면 앞 구독 끊음 · `unwatch_settings`) ③ `forget_voices()`. 설정 화면의 `_voice_ok`(BUG-0089 때 넣은 화면별 기억)는 지움 — 「보기 편하게」 탭을 볼 때만
  포트에 묻는 것(BUG-0089)은 그대로. 🔊 단추는 머리말만. BUG-0089 시험의 "같은 언어 다시 안 묻기" 단언은 BUG-0095 시험으로 옮김(대역 포트는 질의를 모두 센다).
- **계층(L1) 확인**: ⓐ presentation(`speak_button.gd`)에서 어댑터를 바로 부르는 줄을 잠깐 넣음 → `LAYER_VIOLATION … presentation->infrastructure R-2 GodotSpeechAdapter`
  2건 · FAIL(되돌림) — 비우기 신호를 presentation이 어댑터에 바로 줄 수는 없다(포트 계약에 메서드를 더하거나 버스를 거쳐야 함). ⓑ 어댑터(infrastructure 계층)가 `EventManager` ·
  `SettingsService`(application)를 참조 = PASS. ⓒ 조립(`presentation/app/composition/` — composition 계층은 infrastructure 참조 허용)에 아래 두 줄을 잠깐
  넣음 → L1 PASS · `test_p6_i0_wiring` · `test_scene_transition_leaks` · `test_menu_p4` · `test_event_manager` · `test_read_aloud` 29 testcase 통과 → 되돌림(소유 밖).
- **CR-O2-4(변경 요청 — composition_root 소유자)**: 무엇 = `presentation/app/composition/composition_root.gd` 설정 서비스를 만드는 줄(`s.settings = …`) 바로 다음에
  `if s.speech is GodotSpeechAdapter:` / `	(s.speech as GodotSpeechAdapter).watch_settings(s.events, s.settings)`. 왜 = BUG-0095 비우기 ②(읽어 주기 설정이 바뀔 때)가
  제품에서 돌게(지금은 ①언어 · ③만 돈다 — 그사이 운영체제 음성을 지우거나 깔면 언어를 바꾸거나 다시 켤 때까지 옛 목록). 제안 = 위 두 줄(검증 ⓒ). 참고: 설정을 읽기 전에
  부르므로 저장된 read_aloud가 켜짐이면 첫 accessibility 변경 때 한 번 더 비운다(질의 1번 — 무해).
- **실행**: 새 시험 고치기 전 FAILED(위) → 고친 뒤 PASSED. 관련 11 suite(새 시험 · 어댑터 단위 · 설정 · 보코 상태 · 읽어 주기 IT-LO-09 · 접근성 · 설정 P4 · I0 조립 ·
  ED 1b · ED 표현 · 배움 노트 · 포트 계약) **55 testcase 실패 0**. 시간 값 없음.

### 9.3 엔진 종료 줄 "ERROR: 9 resources still in use at exit" 대조 → **기존**

- 같은 묶음(7절의 큰 묶음 — `tests/integration/ui` · `tests/integration/app` + 6 파일)을 기준 커밋 `c998796` 사본(`git archive` → `build/scratch/O2/base` · 따로 import ·
  따로 격리 홈)에서 돌림 → 끝 줄 **`ERROR: 9 resources still in use at exit`** + `WARNING: 126 ObjectDB instances were leaked at exit` — 고친 뒤(7절 `5eb22d6` 때 ·
  이번 `12e94be` 때)와 **같은 두 줄 · 같은 수**. 고친 뒤에만 나오는 것이 아니다 → **기존**(내 변경과 무관 — 원인은 찾지 않음, GdUnit 판정 밖).
  참고: 전체 C6(CI) 끝 줄은 `123 resources` — P6 게이트 `yarq`(`f4182ea`) C6 로그와 이번 CI(`5eb22d6`)가 같은 123.
- 기준 사본 실행: 67 suite · 345 testcase 중 `test_dev_scene_fallback` `test_dev_lock_released_so_next_run_is_not_refused` 1 FAILED("another BoKo holds the dev
  lock") — 기준 사본과 고친 뒤 묶음을 **동시에** 돌려 개발 잠금이 겹친 것(같은 시험이 고친 뒤 묶음에서는 PASSED · 기준 코드라 내 변경과 무관). 판정 밖.
- 고친 뒤 묶음(`12e94be` + 어댑터 단위 시험): **70 suite · 356 testcase · 0 errors · 0 failures**.

### 9.4 창 레이아웃 시험 (화면 풀림 — 2026-12-19 확인)

- `run_tests.sh --windowed --add tests/ui/test_puzzle_layout_windowed.gd --add tests/ui/test_shell_windowed.gd`(`12e94be` · 격리 홈 따로 · headless 묶음 둘과 동시 — 레이아웃 판정이라 부하와 무관):
  **5 testcase 모두 PASSED** — UX-A03 `test_no_clipping_or_overlap_matrix`(멈춤 65 × 조합 126, 설정 상태 8 — sound · display · language · accessibility · gameplay ·
  parent · info · info_licenses 모두 방문) · IT-SL-04 · IT-LO-06 · IT-LO-08 · 메뉴 배경. → BUG-0093의 "창 실행 대기"가 풀림(창 게이트 UX-A03 = 설정 탭 일곱 통과).

### 9.5 마무리 실행

| 명령 | 결과 |
|---|---|
| R1 · R2 · 추출기(각 커밋 전) | R1 exit 0 `ALL PASS`(BUG-0095 메모 · 결함 파일의 계층 표기 두 줄을 R1 API-USE · API-LAYER-USE에 맞게 고친 뒤) · R2 exit 0(출력 폴더 되돌림) · `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |
| `tools/ci/run_ci.sh --phase 6`(깨끗한 트리 `8c2e016` · G1 dirty=False · 부하 중) | run_id `20261219T123230Z-8c2e016-5x7m` · `CI_VERDICT RESULT: FAIL failed_checks=2` = PR1 `not_run` · R3 창 모드 `not_executed` 9개(모두 windowed)뿐. `required_tests.json` failed **0** · missing 0 · R1 663 · R2 dup 0 · R4 665 · R5 PASS(BUG 28개 모두 ok — BUG-0089 · BUG-0093 · **BUG-0095** ok). testcase **1,894**(XML 실패 0 — main 병합분 포함, 새 BUG-0095 시험 · 어댑터 기억 시험 · 고친 접근성 시험 ok). 그 밖 검사 29개 pass(L1 `violations=0 files=839`). C6 끝 줄 `123 resources` — 9.3절과 같이 기존 |

### 9.6 CR-O2-4 반영 — Queen 받아들임(`composition_root.gd`를 이 일 하나에 한해 O2 소유로)

- `git merge main`(`2a0b00c` — P7-L · D-135) 충돌 없음.
- `presentation/app/composition/composition_root.gd`: 설정 서비스를 만드는 줄 바로 다음에 `if s.speech is GodotSpeechAdapter:` → `watch_settings(s.events, s.settings)`
  두 줄 + 머리말 한 구절. overrides로 넣은 하위 클래스도 같은 분기를 탄다(대역 FakeSpeechPort는 어댑터가 아니라 안 탄다).
- 시험 `test_composition_root_wires_the_adapter_to_read_aloud_changes`(태그 없음 — `test_p7_o2_voice_list_cache.gd`): ① 제품 그대로 조립(`product_speech`)한 실물 어댑터가
  settings_changed에 구독 1 ② 같은 조립 길에 질의를 세는 하위 클래스 → 설정 읽기 · 두 번 물음 = 1번 · 읽어 주기 켬 뒤 = **다시 1번** · 고대비 = 0번 · 읽어 주기 끔 = 1번.
  **변이**: 조립 두 줄을 빼면 FAILED — "the product speech adapter does not listen to settings_changed" + 읽어 주기 뒤 질의 0번(세 단언). 되돌림 `cmp` 확인.
- L1 `LAYER_CHECK RESULT: PASS violations=0 files=842`. 관련 23 suite(`tests/integration/app` · `tests/integration/scene`(LK-T11 긴 순환 포함) · BUG-0095 · 설정 · 보코 상태 ·
  읽어 주기 · 접근성 · 설정 P4 · 메뉴 P4 · 어댑터 단위 · EventManager · 계층 규칙 · 포트 계약) **134 testcase 실패 0**.
- `tools/ci/run_ci.sh --phase 7`(깨끗한 트리 `c6f5c87` · G1 dirty=False phase=7 · 부하 중): run_id `20261219T132612Z-c6f5c87-jzpc` · `CI_VERDICT RESULT: FAIL failed_checks=2` =
  PR1 `not_run` · R3 창 모드 `not_executed` 9개뿐(D-135 `huy9`와 같은 꼴). `required_tests.json` failed **0** · missing 0 · R1 required **664** missing 0 · R2 dup 0 ·
  R4 665 · R5 PASS(BUG 28개 모두 ok — BUG-0089 · BUG-0093 · BUG-0095). testcase **1,903**(= `huy9` 1,897 + O2 새 6) · XML 실패 0 · LK-T11
  `test_long_transition_cycles_return_to_baseline` 통과(89.3 s — 부하 중 · 참고). 그 밖 검사 29개 pass. R1 · R2 exit 0 · `total=665 r4=pass`(커밋 전).
