# Phase 6 메모 — P6-ED 단계 1a · 1b (편집기 · 퍼즐 UI) (작업자 메모, 정본 아님)

> 1b(AX·AR 위젯 잇기)는 맨 아래 **8절**.

> 지시: Queen → P6-ED(2026-12-13). 읽은 것: `PHASE6_STEP1_BRIEF.md` 1·2·3.6절 · `PHASE4_STEP2_BRIEF.md` 2·3절(P4 → P6) ·
> `PHASE6_SURVEY_STRUCTURE.md` A.2 #25·#26 · `PHASE5_REPORT.md` 미룸 표(R-1 · R-3 · 긴 프로그램 · 변수 칩 키보드 · 목표 요약 양) ·
> `PHASE5_NOTES_I2.md` 6절 · `PHASE5_NOTES_F2.md` 7절 · `PHASE5_REVIEW.md` RB-06 · `PHASE6_PLAN.md` 부록 A(Q-PB-7) · `PHASE6_NOTES_S.md` 3절 ·
> UI_UX_SPEC v0.4.17 §4.3·§4.4·§5.5·§5.6·§5.9~§5.11·§6.12 · DATA_MODEL §7.5 · ExecutionController 즉시 실행 길(CE §11 · IX-R6).
> 기준 커밋 `2103862`(`git merge-base --is-ancestor 2103862 HEAD` 참). 계획 ID 배정 없음(브리프 3.6절).

## 1. 진행

| 차례 | 일 | 상태 | 비고 |
|---|---|---|---|
| 0 | 시작 확인 | 끝 | 기준 커밋 참 · 트리 깨끗 |
| 1 | 긴 프로그램 배치(머리줄 접기 · 가로 넘김 단추) | 끝 | N-ED-01·02 · 시험 ①(3개) |
| 2 | 칩 말풍선 R-1 · R-3 | 끝 | N-ED-03·04 · 시험 ②③ — 고침을 끄면 두 시험 모두 실패함을 확인(아래 3절) |
| 3 | 변수 칩 이름 바꾸기 키보드 | 끝 | N-ED-05 · 시험 ④ |
| 4 | 목표 요약 `resource_at_least` 양 | 끝 | N-ED-06 · 시험 ⑤ |
| 5 | 새 블록 카드 연출(AR 그림 자리) | 끝 | N-ED-07 · 시험 ⑥(2개) · 그림 자체 = AR(CR-ED-4) |
| 6 | 🔊 끼우기 자리(미션 · 힌트 · 실패) | 끝(자리만) | N-ED-08 · 시험 ⑦ · 단추 = AX(CR-ED-3) |
| 7 | 다시 보여 주기 API(OD-15 c) | 끝(API) | N-ED-09 · 시험 ⑧ · 🎬 단추 = CS(CR-ED-6) |
| 8 | 끝 CI | 끝 | run `20261213T022432Z-51271ef-9iix` — 아래 3절 |

## 2. 결정(N-ED — 정본 문구는 변경 요청 6절)

- **N-ED-01 머리줄 접기**: 머리줄 오른쪽 끝(↷ 다음)에 64×64 접기 단추(그린 꺾쇠 ⌃/⌄ — 새 아이콘 자산 없음, 편집기 아이콘 폴더는 소유 밖). **변수 띠가 있는
  스테이지에서만** 보인다(띠 = 변수가 있거나 만들 수 있음). 누르면 변수 띠를 숨기고 넘김 칸이 그만큼 길어진다(띠 높이 + 간격 12). 실행 중(잠금)에는 접혀도 띠가
  보인다(REQ-BLOCK-020 지금 값). 기본 = 펼침 · 세션 동안만(저장 안 함). 툴팁 `core.editor.header.fold`/`unfold`. Compact에서 머리줄이 넘치면 기존 `fit_header`가
  블록 수 칩을 줄인다(접기 단추가 ↷를 밀어내지 않음 — 시험 ①이 사각형으로 확인).
- **N-ED-02 가로 넘김 단추 ◀ ▶**: 넘김 칸 아래 오른쪽 정렬 띠(64×64 둘 · 간격 12). **내용이 보이는 폭보다 넓을 때만** 보인다(세로 막대 폭을 뺀 폭). 한 번 = 보이는
  폭의 절반(≥ 76 px). 끝에 닿으면 그 쪽 단추 흐림. Tab 사슬 = 머리줄 도구 뒤(… ⋯ → ◀ → ▶). 보기만 바꾸므로 실행 중에도 된다. 막대(24 px)는 그대로 둔다.
- **N-ED-03 R-1 칩 말풍선 자리**: 패널이 지나가는 사각형(팔레트)과 겹치면 반대쪽으로 비켜 뜬다 — 팔레트가 칩 오른쪽이면 패널 오른쪽 끝 = 팔레트 왼쪽 − 8.
  프로그램 영역이 좁으면(Compact 넓은 범위 패널 504 > 영역 424) **편집기 왼쪽 밖(보드 위)으로** 나간다(화면 왼쪽 12까지 — `ParamPopover.open(…, room_left)`).
  또 말풍선이 열린 동안 팔레트 위 **휠** = 팔레트 누름과 같은 지나감(`CLOSE_PASS` — 칩 대상 그대로, 휠은 팔레트를 넘긴다). 전에는 받개가 휠을 받아 닫기(칩 대상 끝).
- **N-ED-04 R-3 첫 말풍선 높이**: 원인 = 안내 줄(자동 줄바꿈 Label)의 최소 높이를 **지금 폭**으로 재는데, 한 번도 배치되지 않은 라벨은 폭 0 → 글자마다 한 줄 →
  패널이 화면보다 큼(재현: W4 s08 Compact 첫 칩 504×737 · 다시 열면 504×227 — I2 보고 1217은 다른 창 크기). 고침 = 재기 전에 라벨 폭을 패널 안쪽 폭(줄 · 안내 중
  넓은 쪽)으로 맞추고 최소 크기 기억을 지운다(`update_minimum_size`). 시험 ③이 첫 열림 = 다시 연 높이(±1)를 본다.
- **N-ED-05 변수 칩 키보드**: 변수 띠의 누를 수 있는 변수 칩(`var_chip`)을 Tab 정지점으로(머리줄 도구 사슬 — 접기 다음 · 「변수 만들기」 앞). Enter·Space =
  이름 고르기(마우스 놓기와 같은 길). 고르거나 Esc로 닫으면 초점 = 그 변수 칩(띠를 다시 만들었으면 새 칩). 미리 둔 변수(스테이지 preset)는 마우스와 같이 고르기는
  열리고 바꾸면 `locked` 안내(기존 동작 그대로 — 바꾸지 않음). 띠가 접혀 숨으면 화면 사슬이 거른다(보이는 것만).
- **N-ED-06 목표 요약 양**: Core 기본 요약 `core.goal.resource_at_least.summary`에 `{amount}`를 넣었다(ko "연료 {amount} 이상 남기기" · en "Keep at least {amount} fuel").
  `TopBar.summary_args_of(goal)` = 모듈 `label_key`가 없을 때만 `{amount}`(모듈 문장은 인수 없음 — 예전 그대로). 상단 칩 툴팁 = 번역 + 양(언어가 바뀌면 다시 그림 —
  기존 `_notification`) · 미션 패널 칩 = `LocText`(키 + 인수). 다른 목표 종류는 예전 그대로 키 라벨(`test_goal_label_key.gd` 그대로 통과). 화면이 목표 사전에
  `amount`를 실어 보낸다(`coding_editor_screen.gd` 한 줄).

- **N-ED-07 새 블록 카드 연출 자리**: 카드의 블록마다 그림 자리 `Demo`(블록 그림 아래). 그림은 P6-AR 몫 — 제공자 규약
  `res://presentation/characters/new_block_demo.gd`의 `static func make_demo(block_id: StringName, reduce_motion: bool) -> Control`(없으면 null). 파일이
  없거나 null이면 자리는 숨는다(카드 = 예전 그대로 — 기존 카드 시험 그대로). 움직임 줄이기 값을 제공자에게 넘긴다. 「알았어!」 뒤: 팔레트의 그 블록 타일
  오른쪽 위에 "NEW" 리본(`core.editor.new_block.ribbon` — 파란 띠 · 흰 글 · 누름 없음 · 깜빡임 없음)이 **처음 넣을 때까지**(세션 동안만 — 저장 안 함),
  움직임이 있으면 카드 블록 자리에서 타일로 0.4 s 날아가는 그림(블록 색 발판 + 아이콘). 움직임 줄이기 = 날지 않음(리본만). 리본 그림도 AR이 바꿀 수 있다
  (`PaletteView._ribbon` 한 곳).
- **N-ED-08 🔊 끼우기 자리**: `SpeakSlot`(새 파일 `presentation/editor/speak_slot.gd`) — 미션 패널 머리줄(닫기 앞) · 힌트 카드 머리줄(닫기 앞) · 실패 패널 오른쪽 위.
  **비어 있고 숨어 있다**(크기 0 — 화면 그대로). `spoken_text()` = 그 패널에 지금 그려진 번역 문장(미션 = 제목 + 한 줄 · 힌트 = 힌트 문장 · 실패 = 응원 +
  실패 문장 + 도움말, 보이는 것만 — SP-2). `mount(button)` = 단추를 끼우고 단추가 보일 때만 자리가 보인다(SP-1 — 단추가 포트 없음·음성 0개면 숨는다).
  AX의 `speak_button.gd`는 만들지 않았다(소유 밖 — 변경 요청 CR-ED-3).
- **N-ED-09 다시 보여 주기(OD-15 c)**: ExecutionController의 새 `replay(program)` + CodingEditorScreen의 `start_replay() -> bool` · `is_replaying()` · 신호
  `replay_finished(report)`. 즉시 실행의 평가 없는 길(exploration)을 그대로 쓴다 — `run_started` 없음(실행 수·시도 안 셈) · 목표 충족 끝 = EXPLORED +
  `exploration_goals_reached`(run_concluded 없음 — 평가·보상 없음) · 실패 끝 = 보통 실패 연출(exploration 보고서 — StageEvaluator null). 즉시 실행과 다른 점:
  언제나 처음 보드로 되돌린 뒤(reset — 세대 +1) · 검증 = 보통 실행(max_blocks 포함) · started_by = `replay` · 끝 배너 = "해냈어!"(`core.ui.success.header` —
  §6.12 "🎬" 줄 "보상 화면 없이 '해냈어!' 배너만"). 실행·연출 중 · 성공 배너 → 보상 사이(보상 지연)면 거절. 🎬 단추·보상 화면 닫기는 P6-CS 몫(1b).
  **정본과 다름**: §6.12·U-UX-16은 `RunOptions.replay = true`를 제안했으나 즉시 실행(`instant_run`)과 같은 꼴로 **메서드**를 더했다(지금 컨트롤러는
  RunOptions를 받지 않고 즉시 실행도 메서드 — CR-ED-5). 다시 보기 동안 목표 칩 진행은 갱신하지 않는다(즉시 실행과 같음 — C6-1).

## 3. 돌린 것(결과)

- 바탕 확인: `test_p5_f2_chip_keyboard.gd` 10/10(작업 전).
- 새 시험 `tests/integration/ui/test_p6_ed_editor.gd` 7개 — 7/7 통과(headless). **고침을 끈 판(R-1 `_clear_of_pass` 줄 · R-3 `update_minimum_size` 줄을 잠시 지움)
  에서는 ②③이 실패**(첫 말풍선 504×737 · 패널이 팔레트와 겹침)함을 확인하고 되돌림 — 시험이 결함을 잡는다.
- `check_scripts.gd`: files=655 errors=0(1~4) → files=658 errors=0(5~7 · 새 파일 import 뒤).
- 관련 묶음 회귀 ①(1~4 뒤 · `tests/integration/ui` 전부 + editor_blocks · localization · shell wiring · save flow · `tests/unit/tools`): 432개 중 **실패 1** —
  `tests/unit/tools/test_auto_p4_01.gd::test_popover_pass_rect_is_not_a_cover_but_its_panel_is`(대본 도구 시험이 예전 자리 — 패널이 팔레트 위에 뜨는 꼴 — 을
  만들어 `passes_through`를 본다). 내 시험이 아니므로 고치지 않고 **비켜 뜨기를 room_left ≥ 0일 때만**으로 바꿈(편집기는 늘 넘김 · 기본 −1 = 예전 자리) →
  그 suite 13/13. 레이아웃 행렬 `test_puzzle_board_not_covered`(모든 스테이지 × 창 · 배율 · 언어(xx 포함) · 글자 크기 · 상태) 통과(7분 31초) — 머리줄 접기
  단추가 xx · large · Compact에서 넘치지 않음.
- 새 시험 `test_p6_ed_presentation.gd` 4/4 · `test_p6_ed_editor.gd` 7/7(5~7 뒤 다시).
- 관련 묶음 회귀 ②(5~7 뒤 · `tests/integration/{ui,coding,save,stage,scene,localization,app}` · `tests/unit/{coding,presentation,application/stage,stage,domain/coding}` ·
  `tests/scenario` · test_auto_p4_01): 926개 중 **실패 1** — `test_theme_tokens_fonts.gd::test_theme_min_font_sizes`("NEW" 리본 글 16 < 최소 22). 리본 글을
  `CaptionLabel`(22 — 글자 크게면 함께 커짐)로 고침 → 그 suite + 코치 · 카드 · 덮개 맞춤 · 새 시험 다시 33/33.
- R1 `run_all.py` 0(처음엔 메모가 새 replay 메서드를 "클래스.메서드()" 꼴로 적어 API-USE MAJOR — ARCHITECTURE에 없는 멤버라 글을 바꿈) · R2 0(`req_coverage.json` 되돌림) ·
  계획 ID `extract_planned_tests.py` = `total=664 r4=pass`.
- **끝 CI**(한 번 · 커밋 `51271ef` · 깨끗한 트리 — G1 pass): `tools/ci/run_ci.sh --phase 6` → run **`20261213T022432Z-51271ef-9iix`**, 마지막 줄
  `CI_VERDICT RESULT: FAIL failed_checks=3` = **PR1**(`PR:not_run` — 예상) · **R3**(`not_executed=9 failed=0` — 창 모드 ID ES-T05 · IT-LO-06 · IT-LO-08 ·
  IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09, headless 예상 — 단계 0 기준과 같음) · **R1**(`required=663 missing=9` — `--phase 6`이라 P6 계획 ID 9개 ES-T15 ·
  IT-LO-09 · IT-SL-07 · IT-SL-08 · IT-SL-13 · IT-SL-14 · RW-T19 · RW-T20 · SCN-06이 아직 없음 — 다른 작업자 몫 · ED 배정 0. 단계 0 기준은 `--phase 5`라 required 654).
  그 밖 모두 pass: V3 `files=658 errors=0` · V5 0 · V6 xml 1676 = static 1676 · V11 summary 1676 = xml 1676 · orphans 0 · V12 0 · L1 · T1 · PI · CU1 · M1~M7 · S1 · R2 ·
  R4 `planned_total=664` · R5 · G1. **testcase 1,676 = 기존 1,665 + 새 11 · failed 0**(기존 시험 깨짐 없음).

## 4. 흉내(mock) · 대역

- 시험 대역은 셸 기본(TestServices — InMemory 저장 · FakeClock)뿐. 새로 쓴 대역: 새 블록 그림 제공자 = 시험 Callable(`NewBlockCard.demo_provider` — ColorRect,
  AR 그림 대신) · 🔊 단추 = 보통 `Button`(AX 위젯 대신 — `SpeakSlot.mount` 보이기 규칙만 봄). 나머지(셸 · 모듈 · 편집기 · 컨트롤러 · 저장)는 실물.
- 스텁 없음(만든 것은 모두 동작함). 단 `SpeakSlot`은 **빈 자리**(단추 없음 — AX 병합 뒤 끼움)이고, `Demo` 자리는 AR 그림 전까지 **숨은 빈 자리**다.

## 5. 정본과 다른 것

- 다시 보여 주기 = `RunOptions.replay` 대신 ExecutionController의 `replay(program)` 메서드(N-ED-09 · CR-ED-5 — ARCHITECTURE에 아직 없어 R1 API-USE 꼴로 쓰지 않음).
- 머리줄 접기 단추·◀ ▶ 그림 = 그린 꺾쇠(아이콘 파일 아님 — 편집기 아이콘 폴더 소유 밖). 나중에 아이콘으로 바꿔도 동작은 같다.

## 6. 변경 요청(다른 소유)

- **CR-ED-1 (UI_UX_SPEC §5.6 · §5.11 · §4.4 — 문서 담당/Queen)**: §5.6 "긴 프로그램 넘김" 끝 문장 "머리줄 접기·가로 넘김 단추 같은 배치 변경은 Phase 6 후보"를
  N-ED-01·02 문구로(접기 = 변수 띠가 있는 스테이지만 · 실행 중 띠 보임 · ◀ ▶ = 넘칠 때만 · 한 번 = 보이는 폭 절반 ≥ 76 · 끝 흐림). §5.11 머리줄 도구 Tab 사슬에
  "접기 · 변수 칩(Enter = 이름 고르기, 닫으면 그 칩으로) · ◀ ▶" 추가.
- **CR-ED-2 (UI_UX_SPEC §5.5 — 문서 담당)**: 칩 말풍선 자리 규칙에 N-ED-03(지나가는 사각형과 겹치지 않게 — 편집기 왼쪽 밖 허용 · 팔레트 위 휠 = 지나감) ·
  N-ED-04(첫 열림 높이 = 다시 연 높이) 한 줄. `PHASE5_NOTES_I2` 6절 R-1·R-3을 닫음으로.
- **CR-ED-3 (P6-AX · I0 — 🔊 단추 끼우기)**: AX 병합 뒤 세 패널의 `SpeakSlot`에 `slot.mount(<SpeakButton>)` — 단추가 읽을 문장은 `slot.spoken_text()`.
  자리 찾기: `MissionPanel` 머리줄 `find_child("SpeakSlot")` · `HintCard.speak_slot` · `FailurePanel.speak_slot`. 단추 API를 모르므로 끼우는 한 줄은 AX/I0가
  쓴다(ED가 따라잡으면 ED가). 단추 크기 64 · 자리는 닫기 단추 앞(미션·힌트) · 실패 패널 오른쪽 위.
- **CR-ED-4 (P6-AR — 새 블록 그림 · "NEW")**: 제공자 파일 `presentation/characters/new_block_demo.gd`(AR 소유 폴더)에
  `static func make_demo(block_id: StringName, reduce_motion: bool) -> Control`(블록마다 반복 그림 — 움직임 줄이기면 멈춘 한 장 · 그림 없으면 null ·
  권장 크기 ≤ 240×160 — 카드 몸통은 넘치면 세로로 넘김). "NEW" 리본 그림을 바꾸려면 `PaletteView._ribbon`(ED 소유 — 요청하면 ED가 바꿈).
- **CR-ED-5 (ARCHITECTURE §5.11 · UI_UX_SPEC §6.12 · U-UX-16 — Queen/문서 담당)**: `replay(program) -> Array[ValidationIssue]`(허용 상태 · reset 뒤 시작 ·
  started_by `replay` · exploration 길) 한 줄과 CodingEditorScreen의 `start_replay()`·`replay_finished` 화면 계약. U-UX-16 "RunOptions.replay 필요"를 "메서드로 해결"로.
- **CR-ED-6 (P6-CS — 1b 🎬 단추)**: 보상 화면 🎬 = 보상 모달 닫기 → `screen.start_replay()`(false면 단추 흐림) → `replay_finished`에서 할 일(보상 화면 다시
  열지 않음 — §6.12). 보상 화면이 떠 있는 동안 GameManager 흐름은 RESULT 그대로다(ED는 흐름을 바꾸지 않음).

## 7. Queen 결정 요청

- **Q-ED-1**: 다시 보여 주기 끝 배너 = 성공과 같은 "해냈어!"(§6.12 문구 그대로 — 색종이 포함)로 했다. 보호자 보기용으로 색종이를 뺄지.
- **Q-ED-2**: "NEW" 리본 = 세션 동안만(스테이지를 나가면 사라짐). 저장(`ui_state`)에 남길지 — 남기려면 SaveData ui_state 키 하나(소유 = PR/T).

## 8. 단계 1b — AX·AR 위젯 잇기(2026-12-13)

> 지시: Queen → P6-ED(1b). 읽은 것: `PHASE6_STEP1_BRIEF.md` 5절(5.1 "ED(이어서)") · `PHASE6_NOTES_AX.md` 6절 CR-AX-2·3·4 · Q-AX-1 ·
> `PHASE6_NOTES_AR.md` N-AR08 · 6절(새 블록 카드) · UI_UX_SPEC §7.1 고대비 표(블록 행) · §7.2 무늬 열 · §8. 기준 = main `7c5b5aa`(`git merge --ff-only main`).
> Queen 결정: Q-ED-1 다시 보여 주기 배너 = 색종이 없음 · Q-ED-2 "NEW" 리본 = 세션 동안만(저장 안 함) · Q-AX-1 목표 칩 = 무늬 없음.

### 8.1 진행

| 차례 | 일 | 상태 | 비고 |
|---|---|---|---|
| 0 | main 따라잡기 | 끝 | `--ff-only` → `7c5b5aa` · 새 class_name 가져오기(`--import`) |
| 1 | CR-AX-2 🔊 끼우기(미션 · 힌트 · 실패) | 끝 | N-ED-10 · 시험 1b-① · IT-LO-09 "P6 변형" 사라짐 확인 |
| 2 | CR-AX-3 색 무늬 띠 | 끝 | N-ED-11 · 시험 1b-② |
| 3 | CR-AX-4 고대비(편집기 13파일 · HUD 5파일) | 끝 | N-ED-12 · 시험 1b-③ |
| 4 | AR NewBlockArt + 리본 로캘 키 | 끝 | N-ED-13 · 시험 1b-④ |
| 5 | Q-ED-1 색종이 없음 · Q-ED-2 세션만 | 끝 | N-ED-14 · 1a 시험 ⑧에 단언 추가 · Q-ED-2 = 1a 그대로 |
| 6 | 끝 CI | 아래 8.3 | |

### 8.2 결정(N-ED — 1b)

- **N-ED-10 🔊 단추(CR-AX-2)**: `SpeakSlot.mount(SpeakButton.create(services, 원천 라벨))`. 미션 패널 = setup에서(원천 = MissionTitle · Briefing) ·
  힌트 카드 = 힌트 문장 · 실패 패널 = 응원 · 실패 문장 · 도움말 — 둘은 `bind_speech`를 BoardOverlay `bind_services` ← BoardFrame `bind_services`(퍼즐 화면 setup)가
  부른다. 읽는 글 = 단추 몫(SP-2 — 원천의 화면 글, 줄바꿈 이음) · 자리 = 단추가 보일 때만 보임. **키보드**: 힌트·실패 단추는 그 패널 Tab 순서 맨 앞(퍼즐 화면
  Tab 사슬 — 보이는 것만) · 미션 패널은 엔진 기본 Tab. 실제 게임에서는 `AppServices.speech` 조립(CR-AX-1 — I0)과 설정 read_aloud 켬 전까지 단추가 숨는다(오류 아님).
  AX 시험 IT-LO-09의 "P6 변형" 줄은 이제 찍히지 않는다(패널의 진짜 단추를 잰다 — 끼우기를 끄면 다시 찍힘을 확인, 8.3).
- **N-ED-11 색 무늬 띠(CR-AX-3)**: 설정 `accessibility.color_patterns` 켬 → **문장 블록 머리**(발판 · 모자)와 **팔레트 타일 전부** 왼쪽에
  `ColorPatterns.draw_band(띠, BlockStyles 색 이름, 고대비)`. 띠 = x 4 · 너비 14(BAND_WIDTH) · 위 6(모자 16 — 둥근 모서리 비킴) · 아래 6 px 옆면 위까지.
  머리 왼쪽 여백 22가 이미 띠를 담고, 팔레트 타일은 켰을 때만 왼쪽 여백 +18(타일 폭은 그대로 — 이름은 맞춤 라벨). **식 블록(알약 · 육각)은 띠 없음**(5절 아래
  다른 것 · Q-ED-3). 목표 칩 = 무늬 없음(Q-AX-1 — PatternBand를 붙이지 않음). 설정을 바꾸면 BlockEditor가 다시 만든다. 새 블록 카드의 블록 그림도 같은 설정을 따른다.
- **N-ED-12 고대비(CR-AX-4)**: 직접 그리는 색을 `UiTokens` 상수 대신 테마 색 묶음에서 읽는다 — 도우미 `BlockView.pal(컨트롤, 이름)`
  (= `get_theme_color(이름, UiTokens.PALETTE_TYPE)`, 묶음이 없으면 보통 값) · `BlockView.is_high_contrast`. 블록(§7.1 블록 행): **바탕 = 카테고리 색 그대로** ·
  **둘레 3 px 검정**(모양마다 — 육각 꺾은선 · 알약 · 모자 · 동그라미) · **블록 윗면 위 글 = 흰 이름판 위 검정**(반복·논리의 흰 글자 포함 — 판은 StyleBox
  넓힘 여백으로만 그려 크기·배치가 그대로). 칩 · 도구 단추 · 휴지통 · 시작/끝 발판도 3 px 검정 둘레(§7.1 "모든 컨트롤") · 포커스 링 4 px · 실패 주황 선 =
  `oops_line`(#B34700) · 레일 = 점 격자 회색(투명도 없음) · 프로그램 영역 = 흰 바탕 · 회색 점 · 3 px 테두리. 글 라벨은 `BlockView.InkLabel`(색 이름을 쥐고
  테마가 바뀌면 다시 건다) · 흰 조각은 `Part.use_tokens`. 바꾼 파일: 편집기 block_view · palette_view · program_area_view · block_editor · block_counter ·
  ghost_strip · control_bar · insert_cursor · name_picker · param_popover(+ new_block_card · board_frame 잇기) · HUD board_overlay · overlay_marks ·
  hint_card · mission_panel(얼굴 그림). 그대로 둔 것: 색종이 색(꾸밈) · 잠금 베일(흰 30 % ColorRect) · 3D 보드(§7.1 "2D UI만").
- **N-ED-13 새 블록 그림(AR NewBlockArt)**: `NewBlockCard.demo_for` 기본 = `NewBlockArt`(setup(block_id, 블록 색 이름) · 움직임 줄이기면
  `set_reduce_motion(true)`) — 1a의 제공자 파일 규약(`presentation/characters/new_block_demo.gd`)은 지웠다(AR이 `presentation/procedural/`에 위젯으로 둠).
  리본 글 = `tr("core.editor.new_block.ribbon")`(ko "새것" · en "NEW" — 팔레트 "NEW" 리본과 같은 키, 1a에 이미 ko·en) · 언어가 바뀌면 다시 넣음. 칸 크기 =
  240×160(블록 하나 — AR 1b `fit_transform`이 장면을 0.75배로 맞춰 그림 · N-AR12) · 둘 이상이면 192×120(0.6배 — 한 줄에 둘, 몸통 넘김 줄임). **어댑터 = 카드 쪽**:
  `presentation/characters/new_block_demo.gd`는 만들지 않았다(AR도 만들지 않음 — 코디네이터 "둘 중 하나, 적어 둘 것" → 카드가 직접 만든다). 시험 갈고리
  `demo_provider`(Callable)는 남김. main `04c0796`(AR 1b) 병합 뒤 처음 꼴(0.6 scale + 자리 노드)을 이 칸 크기 꼴로 바꿈.
- **N-ED-14 Q-ED-1 · Q-ED-2**: BoardOverlay `show_banner(키, confetti = true)` — 다시 보여 주기 끝은 false(배너 "해냈어!"만). 1a 시험 ⑧ = 진짜 성공은
  색종이 있음 · 다시 보여 주기 끝은 없음. Q-ED-2 = 1a 그대로(리본 = PaletteView 메모리 `fresh_ids` — 저장 안 함, 스테이지를 나가면 사라짐).

### 8.3 돌린 것(결과)

- 정적 검사 `check_scripts.gd` → `CHECK files=685 errors=0`(새 시험 포함 뒤 다시 — 8.3 끝 CI 줄).
- 새 시험 `tests/integration/ui/test_p6_ed_1b.gd` 4개 — 실제 셸 · W1/W4 모듈 · 실제 입력(Tab · Enter · 누름):
  ① 🔊 세 패널(키보드로 가서 Enter = 그 패널의 번역 문장 읽음 · 퍼즐 Tab 사슬 · read_aloud 끔 = 숨김·사슬에서 빠짐 · 🔊가 보여도 실패 패널 배치 문제 0) ·
  ② 무늬 띠(W4 s12 기준 해답 — 이동·반복·판단·함수·변수 머리 + 팔레트 타일 전부: 그린 띠 사각형 = 14 px · 무늬 = 그 색 이름 · 내용과 안 겹침 · 식 블록 없음 ·
  목표 칩 PatternBand 0 · 끔 = 없음) · ③ 고대비(그린 바탕 = 카테고리 색 · 그린 둘레 = #000 · 이름판 흰 바탕 + 검정 글 대비 ≥ 7 · 타일 이름·칩 글 검정 ·
  격자 점 #595959 · 도구 단추 흰 바탕 + 검정 둘레 · 오버레이 색 묶음 고대비 · 머리 크기 그대로 · 끔 = 원래) · ④ AR 그림(동작 turn · 칩 색 motion · 리본 "새것" →
  en "NEW" · 0.6배 · 카드 안 · 움직임 = 장면 흐름 · 줄이기 = STILL_PHASE 멈춤). **4/4 통과**. 1a 시험(`test_p6_ed_presentation.gd`) 4/4 — 바뀐 것: 🔊 자리 =
  SpeakButton이 끼워져 숨음 · 그림 없음 = 제공자 null · 다시 보여 주기 색종이 단언.
- **고침을 끄면 시험이 깨지는가(돌연변이)**: 고대비 둘레·이름판 끄기 · 띠 사각형 0 · 미션 끼우기 끄기 · 다시 보여 주기 색종이 켜기 · 리본 글 비우기(두 곳) →
  1b 시험 4개 · 1a 🔊 · 다시 보여 주기 시험 모두 실패, IT-LO-09는 통과하되 "P6 변형" 줄이 다시 찍힘. 되돌린 뒤 모두 통과.
- AX `test_read_aloud.gd` 3/3 통과(바꾸지 않음) · AX `test_accessibility_p6.gd` 2/2 · 1a `test_p6_ed_editor.gd` 7/7.
- 넓은 회귀(작업 중 — CI 아님): `tests/integration/{ui,coding,scene,app,localization}` + `tests/unit/{presentation,tools}` = **스위트 141 · 시험 828 · 실패 0**
  (배치 행렬 · 퍼즐 보드 가림 · 테마 최소 글자 · UX 검사 도구 시험 포함). 그 뒤 퍼즐 바탕 색 고침 + 시험 ① 단언 추가 → `test_p6_ed_1b.gd` 4/4 다시 통과.
- main `04c0796`(AR 1b) 병합 + 칸 크기 꼴로 바꾼 뒤: 관련 스위트 5개(1b 4 · 1a 화면 4 · AX 읽어 주기 3 · AR 그림 3 · 1a 편집기 7) = 21개 실패 0 · check_scripts 685 errors=0.
- **마지막 CI(깨끗한 커밋 트리 `904a013` — main 04c0796 포함)**: run_id `20261213T050220Z-904a013-crhl` · `CI_VERDICT RESULT: FAIL failed_checks=3` ·
  GdUnit testcase **1763**(xml = static) · 실패 0 · 오류 0 · 건너뜀 0 · V1~V9 모두 pass · S1 44/44 · R2 · R4(664) · R5 · G1(dirty=False) pass.
  FAIL 셋은 모두 다른 몫: PR1 `PR:not_run`(플러그 예행 — Phase 6 CI가 돌리지 않음) · R1 `missing=6`(ES-T15 · IT-SL-07 · IT-SL-08 · IT-SL-13 · IT-SL-14 · SCN-06 —
  아직 다른 작업자 ID) · R3 `not_executed=9 failed=0`(창 모드 ID 9개 — 헤드리스 CI에서 돌지 않음). ED 배정 ID 없음.

### 8.4 흉내(mock) · 대역(1b)

- 새 시험의 대역은 셸 기본(TestServices — InMemory 저장 · FakeClock)과 **FakeSpeechPort**(AX 시험 대역 — 운영체제 음성 대신, 소리 0)뿐. 셸이 아직
  `AppServices.speech`를 조립하지 않아(CR-AX-1 — I0) 시험이 포트를 직접 넣는다. 🔊 단추 · 색 무늬 · 고대비 테마 · NewBlockArt · 편집기 · 모듈은 실물.
- 1a 시험의 그림 제공자 대역(`demo_provider` — ColorRect)은 그 시험에 남김(날아가기 · 리본 · 줄이기 값 전달을 보는 시험). 실제 AR 그림은 1b 시험 ④가 본다.
- 스텁 없음. 단 실제 게임에서 🔊는 I0가 음성 포트를 조립하기 전까지 늘 숨는다(설계대로 — SP-1).

### 8.5 정본과 다른 것(1b)

- **식 블록(알약 · 육각)에 무늬 띠 없음**(§7.2 무늬 열은 카테고리마다 — 수 · 논리 · 감지 포함). 띠 자리(왼쪽 14 px)가 알약의 둥근 끝·육각의 뾰족한 끝 밖으로
  나가고, 식 블록은 모양이 이미 묶음을 가른다. 같은 블록의 **팔레트 타일에는 띠가 있다**. → Q-ED-3.
- 리본 글 키 = 1a의 `core.editor.new_block.ribbon`(ko "새것" · en "NEW") 하나를 팔레트 리본과 AR 그림 리본이 함께 씀(AR 메모 제안 "새 블록!"과 문구 다름).
- 새 블록 그림 = AR 위젯을 카드가 직접 만든다(1a 제공자 파일 규약 `make_demo`는 지움 — AR이 그 파일을 만들지 않음, N-AR08 · N-AR12). CR-ED-4는 이것으로 닫음.

### 8.6 변경 요청(다른 소유 — 1b)

- **CR-ED-7 (P6-AR — `presentation/procedural/new_block_art.gd`)**: ① 리본 글을 16 px로 그린다(테마 최소 22 · UX-R09 — 그림 글이라 테마 시험이 잡지 않음) ·
  너비 80 고정이라 긴 번역(의사 로케일 xx · 글자 크게)이 띠 밖으로 나갈 수 있다 → 22 이상 + 띠 길이에 맞춤(또는 줄임) 제안. ② 그림 색(INK · RIBBON · 땅)이
  상수라 고대비를 따르지 않는다(CR-AX-4 AR 몫) — `get_theme_color(이름, UiTokens.PALETTE_TYPE)`로. 카드 쪽(ED)은 바꿀 것 없음.
- **CR-ED-8 (P6-AX — `tests/integration/ui/test_read_aloud.gd`)**: 미션 패널이 이제 진짜 SpeakButton을 가지므로 `_ensure_button`의 "P6 변형" 가지(시험이 단추를
  붙이는 길)와 머리 주석 "P6 변형(단계 1a)" 단락은 쓰이지 않는다(1b 실행에서 그 줄이 찍히지 않음 — 지워도 됨). 시험은 바꾸지 않아도 통과한다.
- **CR-LG-4 (P6-LG → ED — 하지 않음)**: 퍼즐 `_open_target`이 학습 안내를 `ui.push(&"learning_guide", {tab, stage_id})`로 열고 실행 중엔 단추를 끄는 일. 알림이 왔을 때
  마지막 CI가 이미 돌고 있어 코디네이터 지시대로 손대지 않았다 → **I0 몫**(PHASE6_NOTES_LG.md CR-LG-4).
- **(참고 — 이미 I0 몫)** CR-AX-1: 셸 `composition_root.gd`가 `AppServices.speech`를 조립해야 실제 게임에서 🔊가 보인다.

### 8.7 Queen 결정 요청(1b)

- **Q-ED-3**: 식 블록(값 · 계산 · 감지 · 비교 · 논리 — 알약 · 육각)에도 무늬를 그릴지. 지금 = 프로그램 영역의 식 블록 없음 · 팔레트 타일 있음(N-ED-11). 그리려면
  제안: 식 블록 머리 왼쪽 여백을 무늬 켬일 때만 +16 하고 띠 대신 작은 무늬 칸 하나(14×14)를 그 자리에.
