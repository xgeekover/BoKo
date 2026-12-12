# Phase 5 메모 — P5-F1 Core PATCH 0.2.1 (작업자 메모, 정본 아님)

> 지시: Queen → P5-F1(2026-12-12). 지시문 = `PHASE5_PATCH021_BRIEF.md` 할 일 1~7 + 5a(공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2·3절). 기준 = main `8b4ef46`.
> **Queen 추가 지시(D-101 범위 넓힘 — Q-I-3)**: CD-6(= P5-I CD-I-1 미션 패널 보상 줄)도 0.2.1에 · main `fb063e7`(P5-I 병합)을 이 가지에 병합 — 충돌 0(병합 커밋 `d762249`) · `tests/**` P5-I 소유 제약 풀림.
> 근거 = `PHASE5_NOTES_D.md` 5절(CD-1~CD-4)·6절 · BRIEF D-101 · 창 모드 실패 기록(run `20261211T221021Z-ac17ae7-90k1` W1 — 읽기만). 임시 파일 = `build/scratch/p5f1/`(git 무시 — 변이 스크립트·대본 실행 산출물).
> 동결 규칙(MODULE_SYSTEM 10.3절): 아래는 모두 **Core PATCH** — "새 월드가 처음 쓴 Core 기능의 기존 결함"(월드 추가가 Core 변경을 요구했나 = 아니오: 데이터는 그대로, 결함만 고침).

## 1. 반영표 (지시문 2절 번호 그대로)

| # | 일 | 상태 | 고친 곳 · 시험 |
|---|---|---|---|
| 1 | CD-1 미리 만든 변수 | 끝 | `StageManager._restore_program`: 빈 프로그램 = `ProgramModel.empty(preset_variables)` · 초안·시작 프로그램에 같은 id 선언이 없으면 더함(N-F1-01) · 시험 `test_p5_f1_preset_variables.gd`(7) · 셸 `test_p5_f1_chip_tap_target.gd` cd1 |
| 2 | CD-2 칩 자리에 식 — 탭·키보드 | 끝 | 칩 고르기 = 삽입 커서가 그 칩 자리 · 말풍선 안내 한 줄 · 말풍선 위 팔레트 누름 = 닫고 넣기 · Enter = 첫 칩 · 말풍선·이름 고르기 안 Tab = 다음 칩 · 유령 식 into(N-F1-02~05) · 시험 셸 4 + 편집기 4 |
| 3 | CD-3 코치 구멍 · 팔레트 넘김 | 끝 | `coach_target` palette_block = 보이게 넘김 · `PaletteView.reveal_tile` 배치 뒤 다시(2틀) · 구멍 = 보이는 사각형(가려지면 넘김 칸 — N-F1-06) · 시험 `test_p5_f1_coach_scroll.gd`(2) |
| 4 | CD-4 「변수 만들기」 64 | 끝 | `program_area_view.gd` 64×64 · 같은 띠의 변수 칩 = 보조 대상 48(이름 칩과 같은 꼴 — 그대로, N-F1-07) · 셸 시험 cd1 · W4 대본 ⑦ ux 0 |
| 5a | CD-5 끝 화면 넘침 | 끝 | `ending_screen.gd` 숫자 줄 = 흐름 줄 + 넘치는 줄만 줄바꿈(언어·테마 바뀌면 다시) · 같은 조건 새 화면 넷 중 **보상 화면 제목 줄** 넘침 발견 → 흐름 줄(N-F1-08) · 시험 `test_p5_f1_ending_fit.gd` · `test_p5_f1_new_screens_fit.gd` · 창 모드 짝 = **Queen 허락 대기** |
| 5b | **CD-6 미션 패널 보상 줄**(추가 지시) | 끝 | `presentation/hud/mission_panel.gd`: 넘기는 몸통 = 머리·할 일 · 보상·배우는 것 = 몸통 밖(단추 줄 위) 늘 보임 · "도전" 한 줄 카드 안 폭 줄바꿈(N-F1-09) · UX-A08 4월드 본 시험 통과(44 스테이지 · 미션 다시 보기 528 · 실패 0 · 보고 0줄) · 빠른 시험 `test_p5_f1_mission_panel_fit.gd`(2) |
| 5 | O-2 `ui_tour.gd`(선택) | **건너뜀** | 시간 — 결함 다섯과 끝 검증을 먼저. 그대로 남는 것: 대표 화면이 첫 월드에 묶임 · 보상 = 빈 인수 · 끝 화면 없음(P5-D O-2) |
| 6 | Core 0.2.1 | 끝 | `core_info.gd` · `project.godot` · CHANGELOG `[0.2.1]` · 버전 시험(`test_core_info_asset_keys.gd` — 0.2.1 · 설정 일치 · 0.2.0 모듈 호환) · 저장 견본 `new_default.json` core_version |
| 7 | 시험 · P5-D 대본 | 끝 | 새 시험 7파일 23 testcase(2절) · 변이 15(4절) · 대본 headless 4·5절 |

정본 문구: UI_UX_SPEC v0.4.15(5.2·5.5·5.6·5.11·5.12·2.4절 · WF-07 화면 높이 줄) · CODING_ENGINE v0.4.8(3.3절 표 한 줄 · ED-CUR1) · DATA_MODEL v0.7.14(7.6절 프리셋 행) · CHANGELOG.

## 2. 만든 것 · 바꾼 것

| 파일 | 무엇 |
|---|---|
| `core/application/stage/stage_manager.gd` | CD-1 — 빈 프로그램 = 프리셋 · `with_preset_variables`(순수 — 같은 id 없을 때만 끝에 더함) |
| `presentation/editor/block_editor.gd` | CD-2 — 칩 누름·Enter = 커서를 칩 자리(입력 `input:<이름>` · 미리 채운 숫자면 그 식 칸) · 말풍선 안내 조건(그 자리에 들어갈 값·계산 블록이 팔레트에 있음) · 칩이 사라지면 말풍선 닫음 · Tab 칩 차례 · 유령 into → 커서 |
| `presentation/editor/param_popover.gd` · `name_picker.gd` | 안내 줄(`core.editor.chip.tap_value`) · 지나가는 사각형(팔레트 — 누름은 닫기만 하고 그대로 타일로, 말풍선 패널 위는 제외) · Tab = `chip_step` |
| `presentation/editor/ghost_strip.gd` | 식 유령에 `into`(부모 유령 · 자리) |
| `presentation/editor/palette_view.gd` · `coding_editor_screen.gd` · `presentation/ui/overlays/coach_overlay.gd` | CD-3 — 배치 뒤 다시 보이기 · palette_block 대상 보이게 · 구멍 = 보이는 사각형(`visible_rect_of` · `hole_source_rect`) |
| `presentation/editor/program_area_view.gd` | CD-4 |
| `presentation/menus/ending/ending_screen.gd` · `presentation/menus/reward/reward_screen.gd` | CD-5 · 보상 제목 줄 흐름 줄 |
| `presentation/hud/mission_panel.gd` | CD-6 — 몸통(넘김) = 머리·할 일 · 늘 보이는 칸(Fixed) = 보상·배우는 것 · 몸통 높이 = 화면 − 늘 보이는 칸 − 단추 줄 |
| `localization/{ko,en}/editor.json` | `core.editor.chip.tap_value` ko 23자 · en 42자(편집기 안내 범주 30/64 · 한 문장) |
| 시험(새) | `tests/unit/application/stage/test_p5_f1_preset_variables.gd`(7) · `tests/unit/presentation/editor_blocks/test_p5_f1_chip_target.gd`(4) · `tests/integration/ui/test_p5_f1_chip_tap_target.gd`(5) · `test_p5_f1_coach_scroll.gd`(2) · `test_p5_f1_ending_fit.gd`(1 — 조합 18) · `test_p5_f1_new_screens_fit.gd`(2 — 상태 4 × 조합 18) · `test_p5_f1_mission_panel_fit.gd`(2 — 막힌 7 스테이지 × 창 2 × 언어 3 × 글자 2, 판정 = UX-A08 `mission_panel_problems` 그대로) |
| 시험(기존 — P5-I 가지 diff에 없음 확인) | `tests/unit/application/stage/test_stage_manager.gd` 한 줄(깨진 초안 → 빈 프로그램 = `ProgramModel.empty()` 사전 — 전에는 빈 사전) · `tests/unit/domain/common/test_core_info_asset_keys.gd`(버전 시험) · `tests/fixtures/saves/v1/new_default.json` |

## 3. 정본과 다르게 한 곳 · 정한 것 (N-F1nn)

- **N-F1-01 프리셋 규칙**(지시문 권장 그대로): 같은 `variable_id` 선언이 없으면 끝에 더함 · 있으면 그 선언 그대로(이름·처음 값을 덮지 않음 — 0.2.0 결함 때 「변수 만들기」로 만든 v1 = 처음 값 0 초안은 그대로 남는다. 출시 전이라 실제 아이 저장은 없음). 더한 선언은 편집 기록이 아니다(열고 닫으면 초안을 쓰지 않음 — 시험 ⑤). **처음 값을 바꾸는 화면 길**: 정본에 편집 연산(`set_variable_initial`)만 있고 화면 명세(UI_UX_SPEC)에는 없다 · W4 기준 해답의 프리셋 처음 값 = 스테이지 값 그대로(s05 1 · s06 1 · s08 0 · s09 1) → **결함 아님**(DATA_MODEL 7.6절에 한 줄).
- **N-F1-02 CD-2 = Queen 방향 그대로**(칩 고르기 = 그 입력 자리가 탭 삽입 대상 · 값 블록 누름/Enter = 같은 `insert_node`). 모델은 이미 입력 자리 커서(`input:<이름>`)와 리터럴 바꿔 끼우기를 지원했다(ED-CUR3 "커서가 가리키는 식 칸") — 빠진 것은 화면이 커서를 칩으로 옮기는 길뿐. 미리 채운 숫자 칩(변수 정하기 값 · 계산 양쪽)도 같은 규칙(그 숫자가 놓인 식 칸 = 바꿔 끼움) — 전에는 "그 식 선택 → 지우기 → 빈 ◇ 누르기 → 타일"(P5-D N-D05).
- **N-F1-03 말풍선 위 팔레트 누름**: 말풍선이 열린 채 팔레트(지나가는 사각형)를 누르면 말풍선만 닫히고 그 누름은 타일로 간다(한 번 = 넣기 — 아이가 두 번 누르지 않게). 말풍선 패널이 팔레트 위에 떠도 패널 단추는 패널 몫(W4 s06 대본이 처음 판에서 잡음 — 4절).
- **N-F1-04 키보드 칩 차례(새 키 줄 — Queen 확인 Q-F1-1)**: Enter(선택 블록) = 첫 칩(전과 같음) + 그 칩이 삽입 대상 · **말풍선·이름 고르기 안 Tab·Shift+Tab = 같은 문장의 다음·앞 칩**(머리 줄 차례, ◇ 칸 안 식의 칩까지, 몸통 안 문장 제외, 끝 → 처음). 전에는 미리 채운 숫자 칩(변수 정하기 값 6 등)에 키보드로 닿을 길이 없었다(UX-H09 — 숫자 바꾸기도 못 함). 말풍선 안 Tab은 전에 뜻이 없었다(초점이 말풍선 밖으로 새던 자리).
- **N-F1-05 안내 한 줄 조건**: 그 칩 자리에 들어가는 값·계산 블록(숫자 블록 제외)이 팔레트에 있으면 — 켜짐과 상관없이(꺼진 변수 타일 = 누르면 "변수를 먼저 만들어 봐" 이유 말풍선). 모험섬 꼴 팔레트에는 안내 없음.
- **N-F1-06 코치 구멍**(P5-D 말 엇갈림 정리): P5-D 메모 5절 "이 한 줄로 W2 s01 통과"는 what-if 전 제안 문장, 4절 what-if·최종 보고 "효과 없음"이 실측이다 — **재현함**: 같은 틀 `reveal_tile` 한 줄 = 13/189에서 같은 not_found(`w2_whatif_a`). 원인 = 블록을 넣을 때마다 팔레트를 다시 만들어 대상 타일이 그 틀에 막 생김 → 엔진 `ensure_control_visible`은 같은 틀에 더한 자식에 듣지 않는다(엔진 문서 주석). 배치 뒤 다시(2틀) = **189/189**(`w2_whatif_b`). 구멍 = 대상의 보이는 사각형 · 대상이 넘김 영역에 일부·전부 가려지면 구멍 = 그 넘김 칸(팔레트 제목·타일·▲▼) — ▲▼·휠이 어둠에 막히지 않고 다 보이면 대상으로 돌아온다(자동으로 다시 넘기지 않음 — 아이 손을 거스르지 않게, Q-F1-2). 처음엔 "가려지면 구멍 없음"으로 했다가 말풍선이 그 자리(대상 없는 말풍선 = 편집기 오른쪽 아래 = 팔레트 ▼ 위)로 가 ▼를 덮는 것을 시험이 잡아 바꿨다.
- **N-F1-07 변수 띠**: 「변수 만들기」만 64(누르는 단추 — UX-A01). 변수 칩(이름 고르기)은 블록 이름 칩과 같은 보조 대상 48 그대로 — 띠 높이는 단추가 있으면 64(UI_UX_SPEC 5.6절).
- **N-F1-08 보상 화면 제목 줄**(5a "같은 꼴" 확인에서 찾음): 실제 월드 완료 결과(보상이 커서 레벨이 오름 → 제목 줄에 레벨 줄)에서 xx·큰 글자 = 제목·스테이지 이름·레벨이 한 줄 상자라 카드가 화면보다 넓어짐(레벨 줄 끝 1390 px · 카드 안 새로 열림 카드도 밀려 1283 px) → 흐름 줄. 🎬 고르기 칸 · 함께 풀기 권유 · 🤝 칩은 18조합 모두 0.

- **N-F1-09 CD-6 고친 꼴**: P5-I 제안 셋 중 "보상 칸을 몸통 밖(단추 줄 위)에 고정"을 골랐고, 차례(WF-07 머리 · 할 일 · 보상 · 배우는 것)를 지키려고 배우는 것도 함께 몸통 밖에 둔다. 아주 긴 경우 넘겨 보는 것은 머리·할 일 — 할 일은 퍼즐 상단 목표 칩에 늘 보인다(WF-07 "읽지 않고 닫아도 목표를 놓치지 않는다"). ko·en·보통 글자는 넘김 없음(전과 같은 모양). UX-A08 판정(보상 줄 = 카드·화면 안)은 그대로 — 약하게 하지 않았다.

## 4. 실제로 돌린 명령과 결과

| 때 | 명령 | 결과 |
|---|---|---|
| 재현 | `run_p4_flow.sh --plan w2_full --headless`(고치기 전 · CD-1만) | FAIL not_found=1 @ `w2_s01_b04_interact`(covered by Hint) 13/189 — CD-3 재현 |
| what-if A | 같은 틀 reveal만(다시 보이기 틀 수 0) | 같은 자리 13/189 — "효과 없음" 재현 |
| what-if B | 배치 뒤 다시(2틀) | **PASS 189/189** · ⑦ 26상태 356개 0 · 201 s |
| W4 중간 1 | `--plan w4_full --headless`(CD-1·2·3·4 첫 판) | FAIL stuck @ `w4_s06_b10_value_2`(값이 안 바뀜) 123/268 — 말풍선 패널이 팔레트 위에 떠서 지나가는 사각형이 패널 단추 누름까지 닫음(N-F1-03) → 고침 + 편집기 시험 ② |
| W4 중간 2 | 같은 대본(고친 뒤) | **PASS 268/268** · ⑦ 30상태 430개 0(CD-4 ux 0) · 끝 화면 ⑥ · 표시 5 = drag_only(대본 몫 — 6절) · 243 s |
| 시험 | `run_tests.sh --add <새 시험>` 마다 | 끝 판 모두 통과(23 testcase) · 기존 editor_blocks 42 · stage 22 · reward 12 통과 |
| C2 | `godot --headless --script res://tools/ci/check_scripts.gd` | `CHECK files=633 errors=0` |
| 병합 전 대본 | `w2_full` · `w4_full` · `all_worlds` headless(`a613219` — CD-1~5) | **PASS 189/189**(200 s) · **PASS 268/268**(243 s) · **PASS 839/839**(771 s · ⑦ 110상태 1,546개 0) — 표시 5 = drag_only(6절) |
| CD-6 | `BOKO_UI_DEBUG=1 run_tests.sh --add res://tests/integration/ui/test_puzzle_layout.gd`(병합 뒤 + CD-6) | **8 testcase 실패 0** · `UX_A08_WORLDS stages=44 visits=44352 mission_reviews=528` · 미션 패널 보고 0줄(main = 68줄 실패 — P5-I) |
| 끝 대본 | `w2_full` · `w4_full` · `all_worlds` headless(`6b08f3d` — 병합 + CD-6 뒤) | `w2_full` **PASS 189/189**(200 s · ⑦ 26상태 356개 0 · 표시 0) · `w4_full` **PASS 268/268**(242 s · ⑦ 30상태 430개 0 · 표시 5) · `all_worlds` **PASS 839/839**(771 s · ⑦ 110상태 1546개 0 · 표시 5) |
| 끝 CI | `tools/ci/run_ci.sh --phase 5` | (5절에 채움) |

**변이 시험**(제품 한 곳을 틀리게 → 그 시험 → 되돌림 · 커밋 안 함 — `build/scratch/p5f1/mut/mutate.py`):

| # | 넣은 틀림 | 시험 | 판정 |
|---|---|---|---|
| m1 | 칩 누름이 커서를 옮기지 않음 | 셸 chip_tap_target | **잡힘**(9 실패) |
| m2 | 빈 프로그램 = 프리셋 없음(0.2.0 꼴) | 〃 | **잡힘**(4) |
| m3 | 「변수 만들기」 48 | 〃 | **잡힘**(2) |
| m5 | 말풍선 Tab 없음 | 〃 | **잡힘**(2) |
| m4c | 지나가는 사각형 누름이 말풍선을 닫지 않음 | 편집기 chip_target | **잡힘**(2) |
| m14 | 말풍선 패널 위 누름도 닫음(W4 s06 꼴) | 〃 | **잡힘**(2) |
| m10 | 유령 into 무시 | 〃 | **잡힘**(9) |
| m9 | (받개 `_has_point` 빼기) | 〃 | 안 잡힘 → 그 코드가 필요 없음을 확인하고 **지움**(닫기는 `_input`만으로 충분 — 처음 실패는 시험의 Button이 hover 없이 button_down을 내지 않는 꼴이었다) |
| m11 | 같은 틀 reveal만 | coach_scroll | **잡힘**(6) |
| m12 | 구멍 = 대상 전체 사각형(0.2.0 꼴) | 〃 | **잡힘**(4) |
| m13 | 끝 화면 0.2.0 판 | ending_fit | **잡힘**(18줄 — auto/xx/normal부터 제목·한 줄·끝낸 섬 화면 밖, 창 모드 33건과 같은 꼴) |
| m15 | 미션 패널 main(`fb063e7`) 판 | mission_panel_fit | **잡힘**(68줄 — P5-I CD-I-1과 같은 수 · 예 W2 s06 1280×720/xx/large RewardBox y 621~703, 카드 끝 696 밖) |

## 5. 끝 검증

| 무엇 | 결과 |
|---|---|
| 끝 CI(깨끗한 트리 `6b08f3d` = 병합 `fb063e7` + CD-6) | `tools/ci/run_ci.sh --phase 5`(headless) run **`20261211T235744Z-6b08f3d-3qo6`** · `CI_VERDICT RESULT: FAIL failed_checks=2` = **R3 `not_executed=9 failed=0`(창 모드 9) · PR1 `not_run`**(`--rehearsal` 안 줌)뿐 · C6 **1,623 testcase 실패 0**(V5 0 · V11 orphans 0 · 1,902 s) — UX-A08 `test_puzzle_board_not_covered` 통과(319 s · 4월드) · SCN-07 `test_w2_w4_full_autoplay` 통과(557 s) · P5-F1 새 시험 23 testcase · CU1 PASS merges=3 · M3·M6 `modules=4 errors=0 stages_solved=44 checks=157` · S1 44 · V3 `files=643 errors=0` · L1 `violations=0 files=732` · R1 `required=654 missing=0` · G1 `dirty=False` |
| P5-D 대본(우회 없음 — 표시 5 = 끌기 걸음 그대로, 6절 대본 요청) | `w2_full` **PASS 189/189**(200 s · ⑦ 26상태 356개 0 · 표시 0) · `w4_full` **PASS 268/268**(242 s · ⑦ 30상태 430개 0 · 표시 5) · `all_worlds` **PASS 839/839**(771 s · ⑦ 110상태 1546개 0 · 표시 5) |
| R1 · R2 | `python3 docs/_shared/review/r1/run_all.py` = R1 ALL PASS · R2 종료 0(`req_coverage.json` 다시 쓴 것은 되돌림) |
| 돌리지 않은 것 | 창 모드(W1·대본 창) — Queen 허락 전 · O-2 · 사람 확인 |

## 6. 대본 요청(P5-D — `tools/**` 고치지 않음)

- `p4_worlds.gd` `expr_into_chip`: 끌기 + `mark: drag_only` → **탭 길**로(칩 `Head/Chip_<입력>` 클릭 = 말풍선 → 변수 타일 클릭 한 번 · 기대 = `Socket_input_<입력>/*` 그 블록). 끌기 표시 상수 지움(W4 s05·s06·s07·s09·s12 표시 5).
- `fill_socket` 바꿔 끼우기(미리 채운 숫자 → 계산·변수): 끌기 → 그 숫자 칩 클릭 → 타일 클릭(N-F1-02). 끌기 대본은 끌기 길 판별용으로 하나쯤 남겨도 된다.
- 말풍선 안내 줄(`ParamPopover/Panel/…/Hint`)이 ⑦ ux 상태에 들어간다(칩 말풍선을 연 채 잰다면) — 글자 수 범주는 편집기 안내 30/64.

## 7. 시험 요청(P5-I — `tests/**` 동시 작업)

- (P5-I 병합 뒤 — 그 시험이 이 가지에 들어왔다, 끝 CI 5절) `program_fill.gd`는 편집 연산만 쓰고 프리셋이 이미 있으면 그대로 두는 꼴이라 CD-1과 맞는다. 새 동작이 기존 시험 가정을 바꿀 수 있는 곳: ① 칩을 누른 뒤 **문장 블록**을 탭하면 그 칩의 문장 뒤에 들어간다(커서 = 칩 — ED-CUR2 규칙). 전에는 커서가 그대로였다 — 반복의 칸 수 칩을 고친 뒤 탭 = 반복 몸 끝(같은 결과), 중간 블록 칩을 고친 뒤 탭 = 그 블록 뒤(전과 다를 수 있음). `program_fill.gd`가 칩 값을 고친 뒤 커서 자리에 기대면 확인 요청. ② 빈 프로그램 `to_dict()` = `ProgramModel.empty()` 사전(전에는 빈 사전 — 손댄 기존 시험 한 줄). ③ 칩 말풍선 아래 안내 줄(변수·계산 블록이 있는 팔레트) — 화면 순회가 말풍선을 연 상태를 재면 그 줄도 잰다.

## 8. Queen 결정 요청 · 사람 확인

- **Q-F1-1** 말풍선·이름 고르기 안 Tab = 같은 문장의 다음 칩(N-F1-04 — UI_UX_SPEC 5.11절 새 줄)을 받을지.
- **Q-F1-2** 코치 구멍: 대상이 넘김에 가려지면 그 넘김 칸을 구멍으로(자동으로 다시 넘기지 않음 — N-F1-06).
- **Q-F1-3** 보상 화면 제목 줄 고침(N-F1-08)을 이 PATCH에 넣은 것(5a "같은 꼴" 범위로 판단).
- **창 확인 필요 항목**(Queen 창 모드 CI — 나는 돌리지 않았다): ① CD-5 끝 화면 `ending` — 창 W1 `test_no_clipping_or_overlap_matrix`(UX-A03, 창 7 × 배율 3 × 언어 3 × 글자 2 — 원래 33건) ② 보상 화면 제목 줄(N-F1-08 — 같은 판정, 창 순회의 보상 상태가 레벨 오름을 보는지는 순회 몫) ③ CD-6 미션 패널 — 창 W1의 미션 패널 상태(1920×1080 이상 창 포함) ④ 칩 말풍선 안내 줄 · 코치 구멍(창 그림 — 사람 확인).
- 사람 확인: 칩 말풍선 안내 줄이 아이에게 읽히는가 · 말풍선 위 팔레트 한 번 누름이 자연스러운가 · Tab 칩 차례.
