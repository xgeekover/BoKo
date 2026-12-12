# Phase 5 메모 — P5-I2 단계 6 시험 판별력 · 대리 점검 대본 · G-1 도구 (작업자 메모, 정본 아님)

> 지시: Queen → P5-I2(2026-12-12). 지시문 = `PHASE5_STEP6_BRIEF.md` 0절 · 3절(P5-I2 1~6) · 4절(공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2·3절).
> 근거 = `PHASE5_REVIEW.md` RA-04 · RB-03 · RB-04 · RB-05(T2·H2·P2 — C2c는 F2 몫) · 판별력 변이 표. 결정 = BRIEF D-103 ⑥. 앞 작업 = `PHASE5_NOTES_I.md`(4월드 시험 · SCN-07) ·
> `PHASE5_NOTES_D.md`(대리 점검 대본 · 검출기 ⑥⑦) · `PHASE5_NOTES_F1.md` 6절(대본 요청). G-1 정의 = MODULE_SYSTEM 10.3절(고치지 않음 — 5절 정본 요청).
> 기준 = main `8e18d65`(`git log --oneline -1` 확인). 소유 = `tests/**`(F2·C5 몫 빼고) · `tools/development/auto_playcheck/**` · `tools/ci/check_core_untouched.sh`(+ 그 시험) ·
> `docs/quality/TEST_PLAN.md` · 이 메모. **Core 경계(`core/**`·`presentation/**` 등)·`modules/**`·`tools/ci/check_core_untouched.json`·MODULE_SYSTEM은 고치지 않았다**
> (변이는 파일 한 곳을 바꿔 돌리고 원본 바이트로 되돌림 — 커밋 없음). 임시 파일 = `build/scratch/i2/`(git 무시 — 변이 실행기 `mut.py` · `flow_mut.py` · 대본 세기 `plan_dump.gd` · 로그).

## 1. 반영표 (브리프 3절 번호 그대로)

| # | 일 | 상태 | 고친 곳 · 시험 |
|---|---|---|---|
| 1 | **RA-04 G-1 도구** — `--merge`에 두 점 · `--list`에 first-parent | 끝 | `tools/ci/check_core_untouched.sh`: `--merge M` = 세 점(M^1...M^2) ∪ **두 점(M^1..M)** 경로를 같은 규칙으로(두 점에만 있는 위반 이유 끝 `(merge_commit_only)` · 새 모듈 manifest는 M^2와 **M** 둘 다 · 정보 줄 `CORE_UNTOUCHED_RANGES`). `--list` = since 뒤 HEAD first-parent 커밋 중 `modules/`를 바꾼 것이 **선언된 병합뿐**인지(동기화 병합 예외 — N-5I2-01) · 요약 줄 끝 `undeclared=`(judge_ci CU1 정규식과 호환 — 앞부분 그대로). MT-171(같은 함수 — 새 ID 아님)에 evil merge 셋 + 짝 · first-parent 다섯 갈래(버리는 저장소를 실행 중에 만듦 — R-α `g1_evil_merge_demo.sh` 꼴). 지금 저장소 `--list` = **PASS merges=3**(두 점 = 세 점 25·23·27 · first-parent `modules/` 커밋 3 = 선언 3) |
| 2 | **RB-03 월드맵 카드 별 글** | 끝 | ① 빠른 시험 `test_world_map_screen.gd` `test_partial_progress_draws_earned_over_total_on_card_and_tag`(별 4 / 36 — 카드·이름표 그린 글 · 다른 섬 고르면 0 / 30) ② SCN-07 시작 때 골라진 카드 별 = 시작 저장에서 센 값(N-5I2-03) ③ P5-D ⑥ `map`: 들어가기 전(`_enter_card` 0 / 3n) · 미션 사이 월드맵마다(`_mNN_card` — 일부 진행) — 대본 `all_worlds` ⑥ map 4 → **20** |
| 3 | **RB-04 끝 화면 "끝낸 섬 n / m"** | 끝 | `tests/integration/ui/test_world_complete_flow.gd` `test_ending_counts_only_completed_islands_over_all_registered`(실제 4월드 중 1·3번 완료 = **2 / 4** 그린 글 · totals · 별) — "1 / 2" 대신 2 / 4(N-5I2-04) |
| 4 | **RB-05 남은 변이 셋** | 끝 | T2 = `test_solve_together.gd` `test_ignoring_the_offer_then_failing_again_shows_the_chip` · H2 = `test_hint_aids_w1.gd` `test_ghosts_are_capped_at_half_par_even_without_the_validator`(W1 s12 사본 prefix 13 → 화면 6 = ⌊13/2⌋ — `StageDefinition.from_dict` 세션, 검증기 안 지남) · P2 = 새 `tests/unit/presentation/puzzle/test_overlay_link_drawing.gd`(실제 `_draw`가 낸 삼각형 묶음을 셈 — N-5I2-05) |
| 5 | **P5-D 대본 요청(F1 6절)** | 끝 — 탭 길 · 키보드 갈래(0.2.1 = FAIL 기준 → **F2 병합 뒤 0.2.2 = PASS**) · 칩 수명과 대본 대조 = 7절 | `p4_worlds.gd`: W4 칩 자리 식 다섯(s05·s06·s07·s09 `steps` · s12 `count`) = **칩 누르기 → 말풍선이 열린 채 값 블록 타일** · 미리 채운 숫자 바꿔 끼우기 열(s06~s09·s12) = 숫자 칩 → 타일(N-F1-02) · 끌기 표시 상수 지움. `p4_flow.gd`: `reveal_first`(타일을 먼저 보이게 — 말풍선이 열리면 팔레트 휠은 말풍선 몫) · 지나가는 사각형 판정(`passes_through` — 받개 위여도 pass_rect 안·패널 밖이면 가려짐 아님) · 패널이 타일을 덮으면 사람 길(닫기 → 팔레트 넘겨 패널 밖 → 칩 다시 → 타일 — `reposition_and_tap`) · 그래도 덮으면 표시 `tap_blocked` + 0.2.0 끌기(N-5I2-06 · 6절 요청 R-1). `w4_full` **PASS 287/287** · 표시 4(아래 3절) |
| 6 | 견본 `p4_w2` 남김 · TEST_PLAN | 끝 | 견본 지우지 않음(Q-I-2). TEST_PLAN **v0.7.21**(§2.4 M 행 MT-171 RA-04 갈래 · §3.14 SCN-07 시작 카드 별 · 변경 이력) — **새 계획 ID 0 → 계획 ID 658 · `--phase 5` 필수 654 그대로**(extract `PLANNED_TESTS RESULT: PASS total=658 r4=pass`) |

## 2. 변이 표 (제품·도구 한 곳을 바꿔 그 suite → 원본 바이트로 되돌림 · 커밋 없음 — `build/scratch/i2/mut.py`·`flow_mut.py`)

| ID | 넣은 고장 | 파일 | 돌린 시험 | 결과 |
|---|---|---|---|---|
| G1a | `--merge` 두 점 끔(세 점만 — 0.2.1 때 도구) | `tools/ci/check_core_untouched.sh` | MT-171 | **잡힘**(11 단언) |
| G1b | 병합 결과 M의 manifest 확인 끔 | 〃 | MT-171 | **잡힘**(4) |
| G1c | first-parent 판정 끔(요약 PASS/FAIL에서 뺌) | 〃 | MT-171 | **잡힘**(8) |
| G1d | 동기화 병합 = 나무만 같으면 통과(실어 온 쪽 줄 감사 끔) | 〃 | MT-171 | **잡힘**(7) |
| G1e | 동기화 병합 = 실어 온 쪽 줄만 깨끗하면 통과(나무 같음 확인 끔) | 〃 | MT-171 | **잡힘**(3) |
| G1f | first-parent 감사를 돌리지 않음 | 〃 | MT-171 | **잡힘**(15) |
| M1 | 카드 별 = 최대 별(R-β M1) | `presentation/menus/world_map/world_map_screen.gd` | 월드맵 화면 11 | **잡힘**(3) — 전에 살아남음 0/41 |
| M2 | 이름표 별 −1(R-β M2) | 〃 | 월드맵 화면 11 | **잡힘**(1) — 전에 빠른 suite 살아남음 |
| M1-SCN | M1 그대로 SCN-07 | 〃 | `test_w2_w4_playthrough.gd` | **잡힘**(3 — W2·W3·W4 시작 카드 "30/30" ≠ 0/30·27/30·27/30, 561 s) — 전에 PASSED 559 s |
| M1-flow | M1 그대로 대본 `w3_full` | 〃 | `run_p4_flow.sh --plan w3_full` | **잡힘** — ⑥ mismatch `w3_enter_card map.stars want=0/30 got=30/30`(3/183 걸음) — 전에는 월드 끝 카드만 봄 |
| E2 | 끝낸 섬 = 등록 섬 전부 | `presentation/menus/ending/ending_screen.gd` | 월드 완료 흐름 8 | **잡힘**(2) — 전에 0/11 |
| E3 | 섬 수 분모 = 분자 | 〃 | 월드 완료 흐름 8 | **잡힘**(2) — 전에 0/11 |
| T2 | 권유에 답 없이 다시 실패 → 🤝 칩 줄 지움 | `presentation/editor/coding_editor_screen.gd` | 함께 풀기 7 | **잡힘**(1) |
| H2 | 유령 화면 상한 ⌊par/2⌋ → par | 〃 | 힌트 보조 3 | **잡힘**(2) |
| P2 | 연결 표시 그리기 통째로 뺌 | `presentation/hud/overlay_marks.gd` | 연결 그리기 1 | **잡힘**(1) |
| P2b | 화살촉만 안 그림 | 〃 | 연결 그리기 1 | **잡힘**(4) — 첫 꼴(줄 삭제)은 안 쓰는 변수 경고 = 컴파일 실패라 판별 아님 → `if false:`로 다시 |
| P2c | 점선 대신 실선(빈칸 없음) | 〃 | 연결 그리기 1 | **잡힘**(2) |
| P2d | 안개에 숨은 끝의 연결도 그림 | 〃 | 연결 그리기 1 | **잡힘**(1) |
| X1 | (도구) 지나가는 사각형 판정이 패널을 안 봄 | `tools/development/auto_playcheck/p4_flow.gd` | `test_auto_p4_01.gd` 10 | **잡힘**(1) — 첫 판 시험(패널 가운데 점이 팔레트 밖)은 살아남음 → 시험을 "팔레트 위 패널 자리"로 고침 |
| K1 | 칩 말풍선 `pass_rect` 이름 바꿈(도구가 덕 타이핑으로 부르는 이름) | `presentation/editor/param_popover.gd` | `test_playcheck_contract.gd` 2 | **잡힘**(1 — "ParamPopover has no method pass_rect") |
| X2 | (도구) 받개 이름 확인 뺌 | 〃 | 〃 | 살아남음 — **같은 뜻 변이**(부모 = 말풍선 확인 + 패널 확인이 같은 경우를 다 막는다: 말풍선의 자식은 받개·패널 둘뿐) |

- "잡힘"은 모두 단언 실패 내용으로 확인(로그 `build/scratch/i2/mut/<ID>.log`) — 컴파일 오류·시간 초과로 센 것 없음(P2b 첫 꼴·X1 첫 꼴은 버리고 다시).

## 3. 돌린 명령과 결과 (worktree · 격리 HOME `build/scratch/i2/home` · 변이·병렬 확인 = `home2`)

| 명령 | 결과 |
|---|---|
| `git log --oneline -1` | `8e18d65 Phase 5 step 5 review results …` |
| `python3 tools/ci/pre_import_check.py` → `tools/ci/to 900 tools/ci/g --headless --path . --import` | `PRE_IMPORT_CHECK RESULT: PASS violations=0 files=102` · 종료 0 |
| `bash tools/ci/check_core_untouched.sh --list tools/ci/check_core_untouched.json` | 병합마다 `CORE_UNTOUCHED_RANGES three_dot=25 two_dot=25 two_dot_only=0`(23·27도 같음) · `CORE_UNTOUCHED_FIRST_PARENT since=beddddf032a6 commits=26 touching_modules=3 declared=3 carried=0 undeclared=0` · `CORE_UNTOUCHED_LIST RESULT: PASS merges=3 pass=3 fail=0 required=mystery_forest,robo_factory,space_adventure uncovered=- undeclared=-` · 0.7 s |
| `run_tests.sh --add res://tests/unit/tools/test_check_core_untouched.gd` | 1/1 통과 · 5 s(첫 판 = `git rm`이 색인 파일을 거부 → `-f` · 둘째 판 = 같은 HOME 다시 돌기에서 옛 `.git`이 남음(SubprocessRunner.remove_tree는 숨김을 못 지움) → 시험이 먼저 `rm -rf`) |
| `run_tests.sh --add` 월드맵 화면 | 11/11 · 2 s |
| `run_tests.sh --add` 연결 그리기 · 힌트 보조 · 함께 풀기 · 월드 완료 흐름 | 19/19 · 약 47 s |
| `run_tests.sh --add` `test_auto_p4_01.gd` · 연결 그리기 | 11/11 · 71 s |
| `godot --headless --script res://build/scratch/i2/plan_dump.gd`(임시) | 걸음 수 p3_shell 11 · w1_full **212** · w2_full **194** · w3_full **183** · w4_full **287** · all_worlds **870**(전 839) · ⑥ map 20(전 4) · 끌기 40(첫 블록 끌기만 — 칩 끌기 0) · 칩 탭 15(칩 자리 5 + 바꿔 끼우기 10) |
| `run_p4_flow.sh --plan w4_full --headless`(판 a~e) | a: not_found @ s06 바꿔 끼우기 — 말풍선이 열린 채 팔레트 휠이 말풍선 몫(80번 굴려도 팔레트 v 그대로) → `reveal_first` · b: s05 타일 "covered by Catcher" → 지나가는 사각형 판정 · c: s06 op_add "covered by Panel" → 사람 길·표시 · d: **PASS 287/287** 표시 5 · e(사람 길 더함): **PASS 287/287** · ⑥ 0 · ⑦ 30상태 430개 0 · ④ 0 · 표시 4(s06 op_add · s07 op_subtract · s08·s09 value_variable — 패널 504×227이 팔레트 x 1080~1264를 다 덮고 y 304~531, s09 op_multiply는 넘겨서 탭으로 됨) |
| `bash build/scratch/i2/batch1.sh`(SCN-07 깨끗 → SCN-07 변이 M1 → 대본 변이 M1) | SCN-07 깨끗 **1/1 통과 740 s**(이 기계 부하 — 전 557 s) · M1 잡힘 3 · 대본 M1 잡힘 |
| `godot --headless --script res://tools/ci/check_scripts.gd` | `CHECK files=644 errors=0` |
| `run_tests.sh --add` 바꾼 suite 7(G-1 · 대본 판정 · 연결 그리기 · 월드맵 · 힌트 보조 · 함께 풀기 · 월드 완료 흐름) | **41/41 통과** |
| `run_p4_flow.sh --plan w4_kbd --headless`(키보드 갈래 — Core 0.2.1, F2 전) | **FAIL ④ 1 = `w4_s07_b01_kbd_make_v1 MakeVariable(keyboard: Tab never reached)`**(Tab 60번 — 초점 PaletteView까지) 135/287 · 124 s = R-β RB-01 재현(갈래의 판별력 — F2 0.2.2에서 통과해야 함) |
| `run_p4_flow.sh --plan w4_full --headless`(판 f — 패널 크기 안정 기다림 더함) | **PASS 287/287** · ⑥ 0 · ⑦ 0 · 표시 4 · s08·s09 첫 말풍선 패널 = **504×1217**(y 84부터 — 화면 720보다 큼, 3틀 잇달아 같은 크기) · 다시 열면 504×227(6절 R-3) |
| `run_p4_flow.sh --plan all_worlds --headless` | **PASS 870/870** · 773 s · ④ 0 · ⑥ 0(카드 ⑥ map 20곳 — 들어가기 전 0 / 최대 · 미션 사이 일부 진행 · 월드 끝) · ⑦ 110상태 1,546개 0 · 표시 5(`tap_blocked` — W4 s06 op_add·value_variable · s07 op_subtract · s08·s09 value_variable) |
| `tools/ci/run_ci.sh --phase 5`(깨끗한 트리 `c039284`) | run `20261212T053008Z-c039284-6562` · `CI_VERDICT RESULT: FAIL failed_checks=4` = V2·V5(시험 실패 1 = `test_playcheck_contract.gd` `test_tool_uses_only_listed_names` — 새 덕 타이핑 이름 `pass_rect`·`panel_rect`가 도구 계약 목록 `pc_contract.gd`에 없음, **내 빠뜨림**) · R3(창 9) · PR1(not_run). **CU1 PASS**(`undeclared=-` — 새 두 점·first-parent 검사로 실제 세 병합 PASS) · 그 밖 PASS → 계약 목록 `popover` 줄 + 계약 시험 존재 확인(변이 K1) |
| (main `2ff1a83` 병합 `fef569d` 뒤 — 0.2.2) `run_tests.sh --add` 바꾼 suite 8(끝 화면 문장 고친 월드 완료 흐름 포함) | **43/43 통과** |
| (0.2.2) `run_p4_flow.sh --plan w4_kbd` · `w4_full` | **둘 다 PASS 287/287**(244 s · 243 s) · 표시 0 · 칩 탭 15곳 모두 지나가는 누름으로 그 칩 자리 · 「변수 만들기」 Tab 9·11번 |
| (0.2.2) `run_p4_flow.sh --plan all_worlds`(옛 대본 몸통) | **FAIL ③ 1 @ `w4_s04_b08_repeat_times`**(655/870 · 두 번 재현 — w4_full 단독은 통과) — 진단 사건 `drop_miss`: 놓을 자리 (653,179) = 프로그램 영역 위 64 px 저절로 넘김 띠(168~232) 안 · 영역 v 190 → 끄는 동안 내용이 움직여 빗나감. 대본 몸통 고침(`56e8edf` — 놓을 곳 위아래 80 px 여백 · 0.2.2 미룬 넘김 3틀 기다림 · 끄기 직전 다시 보이게) · N-5I2-08 |
| (main `11a0adc` 병합 `2023c28` 뒤) `bash tools/ci/check_core_untouched.sh --list tools/ci/check_core_untouched.json` | **PASS merges=4**(modify `8a2bee0` 두 점 = 세 점 16 · `modules_modified=mystery_forest,robo_factory,space_adventure`) · first-parent `commits=36 touching_modules=4 declared=3 carried=1 undeclared=0` — 내 동기화 병합 `2023c28`이 선언된 modify 병합을 실어 옴(N-5I2-01 예외가 실제 이력에서 통과) |
| (main `11a0adc` 병합 뒤 · 대본 몸통 `56e8edf`) `run_p4_flow.sh --plan` all_worlds · w4_kbd · w2_full · w3_full · w4_full(headless, 우회 없음) | **모두 PASS** — all_worlds **870/870**(770 s · ③④⑥⑦ 0 · ⑥ map 20 · ⑦ 110상태 1,529개) · w4_kbd 287/287(「변수 만들기」 Tab 9·11) · w2_full 194/194 · w3_full 183/183 · w4_full 287/287 · **표시 0**(tap_blocked 0 — 칩 탭 15곳 모두 탭 길) |
| **끝 CI** `tools/ci/run_ci.sh --phase 5`(headless · 깨끗한 트리 `d5ed38a` = main `11a0adc` 병합 뒤) | run **`20261212T072727Z-d5ed38a-zce1`** · `CI_VERDICT RESULT: FAIL failed_checks=2` = **R3 `not_executed=9 failed=0`(창 모드 9) · PR1 `not_run`뿐** · C6 **1,650 testcase 실패 0**(V2·V5 0 · V6 1650 · V11 orphans 0) · **CU1 PASS** `merges=4 pass=4 … undeclared=-`(새 두 점·first-parent 검사로 실제 네 병합 PASS) · M3·M6 `modules=4 loaded=4 errors=0 warnings=1 stages_solved=44 checks=157` · S1 44 · V3 `files=648 errors=0` · L1 `files=737` · R1 `required=654 missing=0` · R4 658 · G1 `dirty=False` |
| R1 · R2 · 계획 ID | `R1 ALL PASS` · R2 종료 0(`req_coverage.json` 되돌림) · `PLANNED_TESTS RESULT: PASS total=658 r4=pass` |

## 4. 정본과 다르게 한 곳 · 내가 정한 것 (N-5I2-nn)

- **N-5I2-01 first-parent 규칙의 동기화 병합 예외**: 작업자 가지가 main을 병합하면(그 사이 main에 선언된 콘텐츠 병합이 있으면) 그 병합 커밋의 C^1..C가 `modules/`를 바꾼다.
  이것까지 위반이면 콘텐츠 병합 뒤 main을 받은 모든 작업자 가지의 CU1이 FAIL이 된다. 그래서 병합 커밋은 **`modules/` 나무가 받아 온 부모 하나와 같고 그 부모 쪽
  first-parent 줄도 같은 규칙을 지킬 때만** 통과(carried — 재귀, 같은 커밋은 한 번만). 병합 커밋이 `modules/`를 따로 고치면 `merge_edits_modules`, 선언 안 된 커밋을 실어
  오면 `merge_brings_undeclared_change`, 일반 커밋은 `direct_commit`. 판정 뜻을 약하게 하지 않는다 — main 줄의 일반 커밋·evil 동기화 병합은 그대로 FAIL(변이 G1d·G1e).
- **N-5I2-02 `--merge` 판정 경로 = 세 점 ∪ 두 점**: changed = 합친 경로 수(실제 세 병합은 두 점 = 세 점이라 수가 같다). 표식 줄 모양 그대로(정보 줄만 더함 — judge_ci 손대지 않음).
- **N-5I2-03 SCN-07 시작 카드**: 시작 때 골라진 섬은 "맨 앞 새 섬"이다 — W2 시작 = W2(0 / 30), W3·W4 시작 = 아직 안 들어간 W2(시작 저장에 s01~s09 기록 → 27 / 30).
  그래서 "이 섬 카드 = 0/3n" 대신 **골라진 섬 카드 = 시작 저장에서 센 번 별 / 3 × stage_list**(골라진 섬이 이 섬이면 번 별 0도 단언). 섬 이름표를 눌러 고르면
  뒤의 들어가기 길(이름표 다시 누름 = 들어가기)이 바뀌어 누르지 않았다.
- **N-5I2-04 RB-04 "2 / 4"**: 브리프 예 "섬 2개 중 1개 = 1 / 2" 대신 실제 4월드 셸에서 1·3번 완료 = 2 / 4(앞에서부터가 아닌 둘 — 차례 셈 변이도 가름). E2 → 4 / 4 · E3 → 2 / 2 로 둘 다 다르다.
- **N-5I2-05 연결 그리기 시험**: `OverlayMarks._batch`를 기록 하위 클래스(`draw_into` 직전 점·색 복사 — 그리기 몸통 그대로)로 바꿔 끼운다. 기대 삼각형 수 = 이 시험이
  정본 모양(점선 칸마다 흰 밑줄 + 잉크 · 화살촉 하나)과 공개 상수(`LINK_DASH` · `LINK_END_GAP`)로 셈 + 화살촉 꼭짓점 자리 + 점선 빈칸에 잉크 없음 + 안개 끝 = 안 그림.
- **N-5I2-06 대본 탭 길과 끌기 대체**: 말풍선 패널(Compact 504×227)이 팔레트 오른쪽 열을 덮어, 팔레트 끝 타일(W4 op_add·op_subtract)은 말풍선이 열린 동안 누를 수 없다.
  대본은 사람처럼 먼저 넘겨 보고(닫기 → 팔레트 휠 → 칩 다시 → 타일), 그래도 패널 밑이면 표시 `tap_blocked`(판정 아님 — 0.2.0 CD-2 drag_only 표시와 같은 꼴, 전 대본은
  이 열 전부를 표시 없이 끌었다)를 남기고 끌기로 간다. 제품 쪽은 6절 R-1.
- **N-5I2-08 대본 몸통의 0.2.2 맞춤(시간·자리)**: 0.2.2 편집기는 블록을 넣고 2틀 뒤 그 블록이 보이게 프로그램 영역을 넘긴다(RB-06) · 끄는 동안 영역 위아래 64 px 띠에서
  저절로 넘긴다(전부터 — DropResolver). 대본이 놓을 자리를 그 띠 안(가장자리 8 px 여백)으로 잡아 W4 s04가 연쇄 실행에서만 빗나갔다(사람은 띠 밖 가운데에 놓는다 —
  제품 결함 아님). 누르기·끌기 전 3틀 기다림 · 놓을 곳 위아래 80 px 여백(끝에 닿으면 멈춤) · 끄기 직전 다시 보이게. 판정 뜻(블록 자리·수 기대)은 그대로.
- **N-5I2-07 계획 ID**: RB-03~05 시험은 계획 ID 없는 기존 suite(화면 기능 시험 — PHASE4_PLAN 부록 C E-8 · P5-E2·P5-P 꼴)에 더했고, RA-04는 MT-171 같은 함수(G-1′ 선례 —
  "새 ID 아님")라 **새 ID 0**. 계획 ID 658 · `--phase 5` 필수 654 그대로.

## 5. 정본 요청 (MODULE_SYSTEM — Queen이 F2 병합 뒤 반영)

- **10.3절 G-1 행**(판정 칸): "콘텐츠 병합 커밋 M마다 `base = M^1` · `head = M^2`" 뒤에 — "**그리고 두 점 `M^1..M`(main이 실제로 받은 변화 — 병합 커밋 안 손 편집·충돌 풀이)의
  경로도 같은 규칙으로 본다(세 점 ∪ 두 점 · 새 모듈 manifest는 M^2와 M 둘 다). `--list`는 since 뒤 HEAD first-parent 커밋 중 `modules/`를 바꾼 것이 선언된 병합뿐인지도
  본다(일반 커밋으로 기존 모듈을 고친 꼴 = FAIL — 작업자 가지의 동기화 병합은 `modules/` 나무가 받아 온 부모와 같고 그 쪽 줄도 이 규칙을 지킬 때만 통과)** — 요약 줄
  끝 `undeclared=<shas|->`". G-1′ 행 "(base·head는 G-1과 같음)"은 그대로 두 점도 적용된다.
- **12.3절 MT-171 행**: 끝에 "· (P5-I2 RA-04, 같은 함수 — 새 ID 아님) `--merge` 두 점: 깨끗한 병합 / 병합 커밋 안 core 편집 / 병합 커밋이 새 모듈 manifest 지움 /
  G-1′ 병합 커밋 안 docs 편집 = PASS / FAIL / FAIL / FAIL · `--list` first-parent: 선언된 add·modify 병합 + 작업자 동기화 병합 / 같은 고침을 일반 커밋으로 / 동기화 병합이
  modules/를 따로 고침 / 선언 안 된 커밋을 실어 온 동기화 병합 = PASS / FAIL / FAIL / FAIL". 케이스 수 164 그대로.

## 6. 요청 (다른 작업자 소유)

- **R-1 (P5-F2 · Queen — Core 화면)**: Compact에서 칩 말풍선 패널(504×227)이 팔레트 오른쪽 열 위에 뜬다(W4 s06~s09 `variable_set` 값 칩처럼 칩이 프로그램 영역 오른쪽 끝이면
  패널 x 764~1268 · 팔레트 x 1080~1264). 말풍선이 열린 동안 팔레트 위 휠은 받개(= 닫기) 또는 패널(= 값 ±)이 받아 팔레트가 넘어가지 않는다. 그래서 **팔레트 끝 타일
  (op_add·op_subtract)은 "말풍선이 열린 채 값 블록 타일"(D-103 ③) 길로 넣을 수 없다**. 0.2.1에서는 Esc(커서가 칩에 남음) 뒤 탭이 칩 자리로 갔지만, 0.2.2(닫으면 칩을 열기
  전 자리로)에서는 끌기만 남는다(탭만 쓰는 아이 — 페르소나 A). 제안: 지나가는 사각형(팔레트)과 겹치지 않게 패널 자리 고르기(칩 왼쪽·프로그램 영역 안) 또는 말풍선이 열린
  동안 팔레트 위 휠 = 팔레트 넘김. 대본 표시 `tap_blocked` 4곳이 그 자리(3절 판 e). F2도 같은 것을 메모에 Phase 6 후보로 적었다(`PHASE5_NOTES_F2.md` RB-06 줄).
  **F2 병합(0.2.2) 뒤 대본에서는 재현 안 됨** — `w4_full`·`w4_kbd` 칩 탭 15곳 모두 패널에 안 덮이고 지나가는 누름으로 들어감 · 표시 0(0.2.2가 고른 칩을 보이게 넘기면서
  칩·패널 자리가 바뀐 것으로 보임 — 추정). 팔레트 끝 타일과 패널이 겹치는 꼴 자체는 남을 수 있어 창 확인 목록에 둔다.
- **R-3 (P5-F2 · 창 확인 — Core 화면)**: W4 s08·s09에서 그 스테이지 **첫** 칩 말풍선(`variable_set` 값 칩 — 안내 줄 있음)의 패널이 504×1217(y 84부터 — 화면 720보다 큼)로
  잡혀 팔레트 전체를 덮는다(3틀 잇달아 같은 크기 — 지나가는 값이 아님). 닫고 같은 칩을 다시 열면 504×227. 대본 판 e·f · all_worlds 모두 같은 자리(사건 `reposition` panel).
  안내 줄 높이(`_hint_height` — 첫 열림의 줄바꿈 계산)로 보인다(추정). headless 측정이라 창에서 같은지 확인 필요 — 창 확인 목록에 한 줄.
  **0.2.2 뒤 대본**: s08·s09 첫 말풍선이 타일을 덮지 않았고 크기 변화 사건(`panel_resize`)도 0 — 재현 안 됨(덮을 때만 크기를 적으므로 패널 크기 자체는 재지 않음).
- **R-2 (P5-F2 → I2 — 시험 문장)**: F2가 `core.ui.banner.ending_line`(RB-09 "꽂히면")을 바꾸면 `tests/integration/ui/test_world_complete_flow.gd`
  `test_fallback_cards_then_the_ending_screen_then_enter_to_the_world_map`의 문장 단언(`"새 섬이 꽂히면 또 만나!"`)이 바뀐다 — **F2 병합 뒤 고침**(Queen 알림 —
  `"새 섬이 나타나면 또 만나!"` · 7 + 다른 suite 43 testcase 통과).

## 7. F2 병합 뒤 몫 · 남은 것

- **키보드 갈래(판단 — R-β `kbd_main.gd` 꼴을 대본에 들임)**: 전체를 키보드 대본으로 따로 두지 않고, 같은 데이터 대본에 걸음 하나를 더했다 —
  `p4_flow.gd` `kbd_press`(마우스를 옮기지 않고 Tab을 눌러 초점이 대상에 올 때까지 → Enter · 닿지 못하면 ④ not_found "keyboard: Tab never reached") ·
  대본 `w<n>_kbd`(= `w<n>_full`과 같되 「변수 만들기」만 키보드 — `run_p4_flow.sh --plan w4_kbd`). 이유: 키보드 전용 대본을 따로 두면 데이터 대본과 두 벌로
  어긋난다 · 지금 키보드 구멍(RB-01)은 「변수 만들기」 한 걸음이고 나머지 키 길은 화면 시험(F1 셸 시험 · R-β 실측 s05·s06)이 본다.
  **F2 전(0.2.1) 기준 = FAIL**(s07 Tab 60번에도 닿지 않음 — RB-01 재현, 3절) → **F2 병합(main `2ff1a83` · 0.2.2) 뒤 `w4_kbd` PASS 287/287**
  (「변수 만들기」 s07 Tab 9번 · s12 Tab 11번에 초점 → Enter · F2 `test_p5_f2_w4_keyboard.gd`의 머리줄 Tab 정지점 길과 같음).
- **칩 수명(D-103 ③)과 대본 걸음 대조(읽기)**: 대본의 칩 걸음 셋 — ① 숫자 바꾸기(set_value: 칩 → ± → 받개 누름으로 닫기 — 값 블록을 넣지 않고 닫음 = 0.2.2에서 커서가
  칩을 열기 전 자리로: 대본은 다음 문장을 "그 블록 바로 뒤(감싸는 블록이면 몸 끝)"로 기대하는데 칩을 열기 전 자리 = 방금 넣은 블록 뒤라 같다 — 튜토리얼에서 칩 걸음을
  미룬 경우는 0.2.2 쪽이 오히려 대본 기대와 맞음) ② 칩 자리 식(칩 → 말풍선이 열린 채 값 타일 = 그 칩 자리 — 결정 그대로) ③ 패널이 타일을 덮을 때 사람 길(닫기 → 넘김 →
  칩 다시 → 타일 — 닫으면 대상이 풀려도 다시 고르므로 같다) · 끌기 대체(커서와 무관). 주의 하나: 지나가는 사각형 누름은 제품 `_input`이 **먼저 말풍선을 닫고** 그 누름이
  타일로 간다 — 0.2.2가 "닫기 = 칩을 열기 전 자리로"를 `close()`에 두면 ②가 칩이 아닌 곳에 들어간다 → **F2는 닫힌 까닭을 가른다**(`last_close_reason` — 지나감 =
  팔레트로 옮겨 간 동안 대상 유지, N-F2-02) · **0.2.2 실측**: `w4_full` PASS 287/287(칩 탭 15곳 모두 그 칩 자리 — 블록 자리·수 기대 통과 · set_value 62곳 뒤 다음 문장 자리
  그대로) · `all_worlds` 3절. 0.2.2의 말풍선 Shift+Tab = 팔레트(N-F2-01)는 마우스 대본이 쓰지 않는다(키보드 몫 — F2 시험).
- **F2 병합 뒤 한 일**(Queen 알림 — main `2ff1a83` 병합 `fef569d`, 충돌 0): `w4_kbd` · `w4_full` · `all_worlds`(3절 — 연쇄 실행 W4 s04 끌기 빗나감 → 대본 몸통 고침 N-5I2-08) · R-2.
- **C5 병합 뒤 한 일**(Queen 알림 — main `11a0adc` 병합 `2023c28`, 충돌 0): G-1 `--list` merges=4 PASS(modify 줄 · 동기화 병합 carried=1) · 대본 다섯 우회 없이 PASS(3절) · 끝 CI(3절 끝).
- **남은 것**: 창 확인(칩 말풍선 패널이 팔레트 끝 타일을 덮는 꼴 — R-1 · 첫 말풍선 높이 — R-3 · 연결 선 그림은 이제 headless 판별 시험이 있음) · 사람 확인 없음(내 몫).

## 8. Queen 결정 요청

- **Q-I2-1 콘텐츠 가지 자체의 CU1**: 새 first-parent 규칙에서는 콘텐츠 가지(예 P5-C5 가지 A — 기존 모듈을 일반 커밋으로 고침, 아직 병합·선언 전)를 HEAD로 돌린 CU1이
  `undeclared=`로 FAIL이다(뜻 그대로 — 그 커밋들은 선언된 병합이 아니다). C5 끝 CI가 I2 병합 뒤 main을 받은 가지 A 위라면 CU1 FAIL이 나온다. 제안: 콘텐츠 가지의 끝 CI는
  가지 B(도구·문서) 위에서, 가지 A는 브리프 4절대로 `--modify --merge` 흉내(임시 병합 가지)로 G-1′을 본다 · 또는 Queen이 C5 병합 뒤 main에서 CU1을 확인.
- **Q-I2-2 대본 `tap_blocked` 표시**: 판정 아님(표시)으로 둘지, R-1 고침 뒤에는 ④ not_found로 올릴지(지금은 0.2.0 CD-2 drag_only와 같은 정책).
