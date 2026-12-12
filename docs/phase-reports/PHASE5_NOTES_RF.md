# Phase 5 메모 — P5-RF 창 all_worlds 1/2 실패(w1_s06_run ⑥) 원인 조사 (작업자 메모, 정본 아님)

> 지시: Queen → P5-RF(2026-12-13). 일 = 창 실행 `run_p4_flow.sh --plan all_worlds --size 1920x1080`이 두 번에 한 번 걸음 `w1_s06_run`에서
> ⑥ `reward.stars want=3 got=0` · `reward.coins want="no grant" got=""` · `reward.xp want="no grant" got=""`로 멈춘 원인 — **제품 버그인가, 대본·환경인가**.
> 기준 = `b5ffee6`(이 작업 가지의 바탕). 실패 실행의 커밋 `9b62ee1`과 `core/`·`presentation/`·`modules/`·`localization/`·`project.godot`·
> `tools/development/auto_playcheck/` 바이트가 같다(`git diff --stat b5ffee6 9b62ee1 -- …` 빈 출력). 증거 = 주 저장소 `build/evidence/P5/demo/all_worlds/`(실패) ·
> `…/all_worlds_retry/`(같은 커밋 통과 — git 무시, 읽기만). 소유 = `tools/development/auto_playcheck/**` · `tests/unit/tools/test_auto_p4_01*.gd`·
> `test_playcheck_contract.gd` · 새 `tests/integration/ui/test_reward_focus_loss.gd` · 이 메모. **Core 0.2.2(`core/`·`presentation/` 등)는 고치지 않았다.**
> 창 Godot은 띄우지 않았다(headless만).

## 1. 결론

**대본·환경 문제(제품 버그 아님).** 실패 모양(맨 위 보상이 사라짐 · 그려진 별 0 · 카드 글 없음 · `get_last_grant()` = null)은 **보상 모달이 닫히고
`GameManager.dismiss_result()`(T9)가 불린 뒤**의 모양이다. 그 길은 대본 밖 입력 하나 — 「↺ 다시 하기」 누름 또는 뒤로(Esc·Backspace) — 로만 열린다.
실패 실행에는 그 순간 창 포커스가 나갔다 들어온 흔적(`ignored_call pause`·`resume`)이 있고, 대본은 그 사이 입력을 하나도 보내지 않았다.
포커스 변화만으로는 보상이 흔들리지 않음을 headless로 보였다(3절 ①). → 창이 받은 **사람·다른 창의 입력**이 보상을 닫았다.
대책은 대본 몫: 점검 노드가 표식 없는 입력을 먹고 기록한다(4절).

## 2. 증거 읽기 — 실패 모양이 만들어지는 길

| # | 사실 | 근거 |
|---|---|---|
| E1 | 기대 `{screen: reward, visible: Buttons}`는 맞았다(③ stuck 없음) → 보상 모달은 **열렸다** | events.jsonl: `w1_s06_run` 클릭(df 3820~3827) 뒤 사건은 df 4343 ⑥ 셋뿐 |
| E2 | 보상은 RESULT일 때만 열린다 → 열릴 때 결과·보상 기록은 있었다 | `coding_editor_screen.gd:1103-1104` `request_reward` · `reward_screen.gd` `setup`(인수 없으면 `get_last_result/grant`) |
| E3 | `"no grant"` = `get_last_grant()` null = `_flow != RESULT` | `game_manager.gd:128` · 대본 `p4_flow.gd` `reward_expected` |
| E4 | RESULT를 **로그 없이** 벗어나는 길은 `dismiss_result`뿐 — 경로 전환(`on_route_finished`)은 `scene: route requested`·`transition …` 줄이 먼저 남는데 실패 로그에 없다 · 거부(`flow request rejected` WARN)도 없다 | `game_manager.gd:287`(T9) · `:453`·`:556` `_set_flow` · stdout.log 94~104줄 |
| E5 | `dismiss_result`를 부르는 곳은 `RewardScreen._close_and_dismiss` 하나이고, 그 함수는 **먼저 모달을 닫는다** → 맨 위 = coding_editor → 대본 `reward_drawn`이 별 0 · 카드 "" | `reward_screen.gd:696-705` · 부르는 곳 = 「다시 하기」 `_on_action(&"retry")`(:685) · `handle_back()`(:150) ← `UIManager.back()`(`ui_manager.gd:228`) ← InputManager `ui_back`·`pause`(`input_manager.gd:16·21` · `project.godot` ui_back = Esc·Backspace, pause = Esc) |
| E6 | 닫힘은 보상이 열리고 약 1.8 s 안(별 0.4 s × 3 + 카운트업 0.6 s — 그 뒤였으면 값 확인이 통과했다) | `reward_screen.gd:27-28` · `p4_flow.gd` `check_values`(8 s 안에 한 번이라도 맞으면 통과) |
| E7 | 대본은 기대가 맞은 뒤 값 확인이 끝날 때까지 입력을 보내지 않는다(`expect` → 6틀 → `check_values` 반복 — `_push` 없음) | `p4_flow.gd` `run_plan`·`expect`·`check_values` |
| E8 | 성공 평가 뒤 `exec: ignored_call {"call":"pause","state":"SUCCEEDED"}` · `resume`(같은 상태) = 퍼즐 화면이 받은 **포커스 잃음·되찾음**(`puzzle_stage.gd:117-127`) 또는 일시정지 메뉴 열고 닫음(`:383-391` — Esc 두 번). 어느 쪽이든 그 순간 창에 OS 포커스·키 활동이 있었다 | stdout.log 102~103줄 · 통과 실행 s06에는 없음 |
| E9 | 로그 상태가 둘 다 SUCCEEDED → 「다시 하기」(controller.reset() → IDLE)가 먼저였다면 IDLE로 찍혔다. 즉 포커스 변화가 닫힘보다 먼저였거나, 닫은 입력이 뒤로(Esc·Backspace — reset 없음, R08)였다 | `reward_screen.gd:696-707` · `execution_controller.gd` `pause`·`resume` `_ignored` |
| E10 | headless 같은 대본은 언제나 통과(839/839) — headless에는 OS 입력·포커스가 없다 | Queen 확인 |

→ 정리: **대본 밖 입력(클릭 「다시 하기」 또는 Esc/Backspace)이 포커스 변화와 함께 들어와 열린 보상을 닫았다.** 클릭이었다면 창을 다시 눌러
포커스를 되찾는 클릭이 그 단추 자리에 떨어진 꼴, 키였다면 다른 창에 치던 Esc·Backspace가 앞으로 나온 BoKo 창에 들어간 꼴. 둘 다 환경이다.

## 3. 재현 — `tests/integration/ui/test_reward_focus_loss.gd` (headless, 실제 셸 + 실제 W1 s06 ★3 기준 해답, 판정 = 대본 `p4_flow.gd` 읽기 함수 그대로)

포커스 주입 = 엔진이 OS에서 받아 하는 그대로: `get_tree().root.propagate_notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT/IN)` +
`get_tree().notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT/IN)`(SceneTree가 루트부터 퍼뜨림 — PuzzleStage가 받는 알림).

| 묶음 | 시험 | 보이는 것 |
|---|---|---|
| ① 포커스만 | `test_focus_out_and_in_right_after_success_keeps_the_reward` | 성공 직후(보상 지연 1.2 s 안) 잃음·되찾음 → 보상 열림 · 대본 값 확인 통과 · RESULT · grant 있음. 로그 = 실패 실행과 **같은 두 줄**(pause·resume, SUCCEEDED) |
| ① | `test_focus_lost_while_the_reward_opens_keeps_the_reward` | 잃은 채로 보상이 열리고 그 뒤 되찾음 → 통과 |
| ① | `test_focus_out_and_in_during_the_reward_animation_keeps_the_reward` | 대본 기대가 맞은 뒤 별 채우는 중 잃음·되찾음 → 통과 |
| ② 실패 모양 | `test_back_key_after_the_reward_opened_gives_the_failing_signature` | 기대가 맞은 뒤 Esc 하나(대본 밖) → 대본 값 확인 = 실패 실행과 **같은 세 줄**(stars 3/0 · coins·xp "no grant"/"") · 맨 위 coding_editor · PUZZLE · 그 뒤 포커스 로그도 같은 두 줄 |
| ② | `test_retry_click_after_the_reward_opened_gives_the_failing_signature` | 기대가 맞은 뒤 「다시 하기」 클릭 하나 → 같은 세 줄 |
| ③ 대책 | `test_the_playcheck_guard_blocks_outside_input_on_the_reward` | 점검 노드(p4_driver.gd — 대본 없이 붙임)가 있으면 ②의 Esc·클릭(표식 없음)을 먹음 → 보상 그대로 · 값 확인 통과 · external_input 4 · focus 4 · 대본 자기 Esc(표식)는 닿아 보상을 닫음 |

명령: `BOKO_GODOT_HOME=<격리 폴더> tools/ci/run_tests.sh --report-dir res://build/ci/rf_final_it/gdunit --timeout 900 --add res://tests/integration/ui/test_reward_focus_loss.gd`
→ `Statistics: 6 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans | PASSED 48s 648ms`(마지막 실행).
제품 쪽 원인이 아니므로 이 suite는 **건너뛰지 않고 늘 도는 회귀 시험**이다(① = 포커스가 보상·RESULT를 흔들지 않음, ③ = 대본 막음).

## 4. 고친 것 — 대본(`tools/development/auto_playcheck/**`)

| 파일 | 바꾼 것 |
|---|---|
| `p4_flow.gd` | 대본 입력 표식: `_push`가 이벤트에 메타 `OWN_INPUT_META`를 단다. `is_script_input`(표식 또는 엔진 입력 device < 0) · `on_external_input`(대본 밖이면 세고 `external_input` 사건 — 마우스 움직임은 걸음마다 첫 하나, 그 밖은 200개까지 — true) · `describe_input` · `on_focus`(`focus` 사건 — 앱·창 × 잃음·되찾음, 걸음·맨 위 화면). `current_step` · meta.json에 `external_inputs`·`external_moves`·`focus_changes`. ⑥ 결과에 그때 맨 위 화면 `screen` |
| `p4_driver.gd` | `_input` — 설정된 뒤 대본 밖 입력이면 `set_input_as_handled()`(루트 마지막 자식이라 `_input`을 가장 먼저 받음 → GUI·`_unhandled_input`에 닿지 않음) · `_notification` → `on_focus` |
| `pc_input.gd` | 넣는 키·마우스 이벤트마다 같은 메타(`walk_to`의 W·A·S·D — `Input.parse_input_event` + flush로 같은 이벤트가 `_input`까지 감) |
| `analyze_p4_flow.py` | summary.json `external_inputs`·`external_moves`·`focus_changes`·`outside_events`·`env_suspect_steps`(결과가 난 걸음에 포커스·대본 밖 입력이 있으면) · summary.md "창 밖 손길" 줄 + "환경 간섭 의심" · ⑥ 줄에 `(맨 위 …)`. **판정은 그대로**(손길은 판정 아님) |

시험(`tests/unit/tools/test_auto_p4_01.gd` 더함): `test_outside_input_is_told_apart_from_script_input` · `test_pc_input_keys_keep_the_script_mark_through_the_engine` ·
`test_analyzer_reports_outside_touches_and_suspects_the_step`. 실패 실행 증거를 새 분석기로 다시 읽어도 판정 그대로(FAIL mismatch=3 — 옛 실행에는 손길 사건이 없어 0).
막음이 대본 자기 입력을 삼키지 않음(끝에서 끝): `run_p4_flow.sh --plan w1_full --headless` → `AUTO_P4_01_VERDICT RESULT: PASS crash=0 log_error=0 stuck=0
not_found=0 blank=0 mismatch=0 ux=0`, 212/212 걸음 · 허브 걷기(`w1_m01_walk` — PcInput W·A·S·D) ok · 옆걸음 0 · meta `external_inputs=0 external_moves=0
focus_changes=0`(headless에는 OS 입력이 없다). 층 규칙 R-16(도구의 OS 질의 금지) 때문에 키 이름은 `InputEventKey.as_text_keycode()`로 적는다.

**남는 한계(N-RF-01)**: ① 막음은 루트 뷰포트 `_input` 길만 — Input 싱글턴의 눌림 상태(허브에서 사람이 W를 누르고 있으면 PlayerController가 매 틱 묻는 이동)는
막지 못한다(걷기 걸음은 진척 확인·옆걸음으로 견딤). ② 포커스를 잃은 채 실행 중이면 제품 설정 `auto_pause_on_focus_loss`(기본 켬)로 실행이 멈춘다 —
되찾으면 이어 가고, 오래 잃으면 걸음 상한(실행 90 s) 뒤 ③ stuck + 분석기 "환경 간섭 의심"(제품이 맞게 한 일 — 설정을 끄지 않았다). ③ 끼워 넣은 팝업 창(OptionButton 등)
입력은 루트 `_input` 전에 갈린다 — 지금 대본이 여는 화면에는 없다.

돌린 시험(마지막 상태): `tests/unit/tools` 전체 → `Overall Summary: 169 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`(exit 0 —
중간에 층 규칙 R-16이 `OS.get_keycode_string`을 잡아 `as_text_keycode()`로 바꿈, 자리 값 비교는 근사로) · `test_reward_focus_loss.gd` 6/6(3절). 전체 CI는 돌리지 않았다.

## 5. 판별력(대본 몫 변이 — 한 곳 바꿔 돌리고 원본 바이트로 되돌림, 커밋 없음)

임시 실행기 = 스크래치 `mut.py`(old 한 곳 → new, `run_tests.sh --add <suite>`, 끝나면 원본 바이트 확인). 제품(`presentation/` 등)은 변이하지 않았다(소유 밖).

| ID | 넣은 고장 | 파일 | 돌린 시험 | 결과 |
|---|---|---|---|---|
| RF-M1 | 점검 노드가 대본 밖 입력을 먹지 않음(`set_input_as_handled` → `pass`) | `p4_driver.gd` | `test_reward_focus_loss.gd` | **잡힘** — ③ 실패: 값 확인 = 실패 실행과 같은 세 줄 · 맨 위 coding_editor(①②는 그대로 통과 — 막음과 무관) |
| RF-M2 | 대본 `_push`가 표식을 달지 않음 | `p4_flow.gd` | `test_auto_p4_01.gd` | **잡힘** — 끝에서 끝 깨끗한 실행·고장 시험 FAIL(대본 자기 클릭을 점검 노드가 먹음) |
| RF-M3 | PcInput 키가 표식을 달지 않음 | `pc_input.gd` | `test_auto_p4_01.gd` | **잡힘** — `test_pc_input_keys_keep_the_script_mark_through_the_engine` |

①(포커스만으로는 보상이 그대로)의 판별력: 같은 주입이 퍼즐 화면에 닿았음을 로그 두 줄(ignored_call pause·resume)로 단언하고, 같은 값 확인 함수가 ②에서는
실패 세 줄을 낸다(값 확인이 닫힌 보상을 놓치지 않음). 제품 쪽 변이(포커스가 보상을 닫게 바꾸기)는 소유 밖이라 하지 않았다.

## 6. Queen 결정 요청

- **Core 0.2.3 필요 없음** — 제품 코드 경로에 결함 없음(3절 ①: 포커스는 보상·RESULT를 흔들지 않음 · ②: 실패 모양은 사람 입력의 정상 결과 — R08 Esc =
  보상만 닫고 퍼즐로, 「다시 하기」 = 처음 자리로).
- 참고(결정 아님): `ui_back`에 Backspace도 묶여 있어(project.godot) 보상 화면에서 Backspace = Esc와 같다(다른 창에 치던 Backspace가 들어가도 보상이 닫힌다). 설계대로로 보인다.
- 창 실행 확인(창 Godot은 Queen 몫): 이 가지에서 `tools/development/auto_playcheck/run_p4_flow.sh --plan all_worlds --size 1920x1080 --out build/evidence/P5/rf/all_worlds`
  → 기대 PASS. 실행 중 창을 눌러 보거나 Esc를 쳐도 판정이 그대로이고 summary.md "창 밖 손길" 줄에 그 수가 남는지(막음 확인 — 선택).
