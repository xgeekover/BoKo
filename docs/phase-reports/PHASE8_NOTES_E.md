# Phase 8 메모 — P8-E 단계 1.5 (실행을 따라가는 표시 여섯) (작업자 메모, 정본 아님)

> 지시: Queen → P8-E(2026-12-22 — D-170). 정본: `PHASE8_STEP15_BRIEF.md` 2절 ② ~ ⑦ · UI_UX_SPEC 5.6 · 6.2 · 6.3 · 6.4절 · CODING_ENGINE 9.3 · 9.4절. 기준 커밋 `400a1f20` → 끝낼 때 main `00121693`(P8-G · P8-H · 배선 한 줄)을 병합했다.
> 뒤에 더한 일(Queen — D-172): BUG-0106 두 가지 · BUG-0107(11절).
> 고친 것: `core/domain/coding/program_interpreter.gd` · `core/application/coding/{execution_controller,execution_debugger,step_info}.gd` · `presentation/editor/{block_editor,block_view,program_area_view,coding_editor_screen}.gd` · `localization/{ko,en}/puzzle.json`(새 키 둘 · 문장 아홉 고침) · 시험. `control_bar.gd`는 고칠 필요가 없었다. **저장 · 모듈 스키마 · 설정 키 · `modules/` 변경 0.** 판 · CHANGELOG · 정본은 고치지 않았다(6절에 문구).

## 1. 항목마다 — 아이가 보는 것 · 시험 · 그림

그림은 `build/scratch/e/shots/`(커밋 안 함). 이름 끝 = `compact`(논리 1280×720) · `regular`(1920×1080) · `_hc`(고대비).

| # | 아이가 보는 것 | 시험(`tests/integration/coding/test_run_follow_aids.gd`) | 그림 |
|---|---|---|---|
| ② | 한 단계에서 멈추면 다음에 실행할 블록에 파란 점선 테두리 + "다음". 판단 블록(만약 · 만약-아니면 · 될 때까지)이면 "다음: 확인하기". 마지막 블록 뒤 · 도는 동안 · 끝난 뒤에는 없다. 좁은 화면에서는 지금 블록과 다음 블록이 함께 보이게 넘긴다 | 멈출 때마다 붙은 블록 = 다음 한 단계에 강조되는 블록 · 「계속」「멈춤」「처음 자리로」면 사라짐 · 좁은 화면에서 둘 다 보임(움직임 켬 · 끔) | `2_next_*` · `2_check_*` |
| ③ | 고르지 않은 몸통이 40 %로 흐려진다. 고대비는 흐리지 않고 **빗금 + 점선 둘레**(블록 · 글 뒤는 비워 대비 그대로) | 예/아니요가 바뀌면 흐린 쪽도 바뀜 · 다시 실행 · 처음 자리로 · 고치기에서 원래대로 · 고대비 = 불투명 100 % | `3_faded_*` |
| ④ | 도는 동안 · 끝난 뒤 판단 블록(또는 그 안 조건 알약)을 누르면 그 옆에 까닭 한 문장 + ✔/✘. 다시 누르기 · 다른 블록 · Esc = 닫힘. 키보드는 ↑↓로 그 블록을 고르면 같다. 새 판단이 오면 문장이 따라 바뀐다 | 실제 마우스 · 키 입력으로 끝난 뒤 · 도는 동안 · 실행한 적 없을 때 = 고르기뿐 · 고친 뒤 = 고르기뿐 · 도구 띠와 겹치지 않음 | `4_why_run_*` · `4_why_end_*` |
| ⑤ | 부르기 블록 아래에 "⤵ 함수 실행 중". 함수 안의 함수면 부른 블록 둘에. 함수가 끝나면, 실행이 끝나면 사라진다 | 함수 안 함수 · 반복 안 부르기 · 이웃한 두 부르기를 단계마다 견줌 · 자동 실행에서는 디버거와 틀마다 견줌 | `5_calls_*` |
| ⑥ | 변수 블록 · 변수 알약의 이름 칩 오른쪽 아래에 "= 6". 변수 띠와 같은 수 | 틀마다 모든 표시 = 변수 띠(함수 안에서 바뀐 값 포함) · 좁은 화면 × ko · en · xx × 큰 글자 × 고대비에서 보이는 폭 안 · 다른 글을 가리지 않음 | `6_vars_*` · `8_*` |
| ⑦ | 도는 동안 직접 넘기면 3초 동안 화면이 따라가지 않는다. 그 뒤 다음 블록부터 다시 따라간다 | 휠 · 두 손가락 · 막대 · ◀ ▶ · 키보드 ↑↓ = 직접 / 자동 넘김 · 꼬리표 틈 · 막대 위 지나가기 = 아님 · 미끄러지는 도중 넘기면 그 자리에서 멈춤 | `7_rest_a`(따라감) · `_b`(쉼) · `_c`(3초 뒤) |
| 함께 | 여섯이 한 화면에 | 바뀐 것이 없으면 다시 그리는 컨트롤 0(도는 동안 · 멈춘 동안) | `9_all_*` |

**판별력**: 새 시험 27개(표시 19 · 엔진 8)를 고치기 전 코드(`400a1f20` + 새 이름의 빈 껍데기)에서 돌리면 **26개가 실패**한다. 통과하는 하나(`test_the_view_settles_on_the_current_block_with_motion_on`)는 움직임을 켠 길이 예전처럼 맞는지 지키는 시험이다. 새 코드에 일부러 넣은 고장 30가지 가운데 29가지를 잡았다(남은 하나 = 겹친 두 방어 중 하나만 뺀 것 — 둘 다 빼면 잡힌다).

## 2. ② 앞을 내다보는 일이 실행을 바꾸지 않는다는 증거

`peek_next_statement_id`(ProgramInterpreter)는 프레임 목록을 읽기만 한다. 감지(`world.sense`) · `state_key`를 부르지 않고 단계 수도 올리지 않는다. 답이 ""인 때는 셋뿐이다: 프로그램 끝 · 명령 결과를 기다리는 중 · 그 단계 앞에서 단계/명령 한도에 걸림.

`tests/unit/coding/test_next_step_preview.gd`(출력 줄 그대로):

```
NEXT_STEP_RANDOM programs=400 answers=14364 wrong=0 ends={ "faulted:step_limit": 34, "finished": 328, "faulted:endless_loop": 29, "faulted:command_limit": 9 }
NEXT_STEP_STAGES stages=44 solutions=128 vm_steps=5846 answers=4014 wrong=0 reports_equal=128
```

- 무작위 400개(ScriptedWorld): 안 보고 돌린 실행과 단계 사이마다 세 번씩 본 실행의 **단계 결과 전부 · 단계 수 · 명령 수 · 변수 · 월드 호출 차례**가 같다.
- 출시 네 월드 44스테이지의 기준 해답 128개(실패 해답 포함 · 실제 BoardSimulation): 한 단계 모드로 끝까지 돌린 `RunReport` 전체(기록 · 끝 스냅숏 · 목표 · 시간)가 글자까지 같다. 답 4,014개가 모두 실제 다음 블록이었다.
- 끝없는 반복 · 입력 범위 · 호출 깊이 실패는 **"다음"이라고 한 그 블록에서** 난다 — 표시는 맞다.

## 3. 표시가 겹칠 때 차례 (그림을 보고 정함)

1. **문장 꼬리표는 화면에 하나**: 아이가 눌러 연 까닭 > 한 단계 꼬리표.
2. 부르기 블록에서는 "함수 안이야" 꼬리표를 내지 않는다 — "⤵ 함수 실행 중"이 같은 말을 한다. 함수 **안** 블록에는 그대로 나온다(기존 시험 `test_in_function_line_only_inside_functions`를 이 규칙으로 고침).
3. **자리를 나눈다**: ② = 머리 위 왼쪽 · ⑤ · ⑥ = 머리 아래 오른쪽 · 문장 꼬리표 = 그 아래 틈. 모두 블록 크기를 바꾸지 않는 겹침 조각이라 실행 중 줄 배치가 흔들리지 않는다.
4. 꼬리표는 흰 바탕 · 잉크 글 · 색 테두리다. 실행 중 흰 베일(30 %) 아래에서는 색 바탕 흰 글이 옅어져서 색은 테두리에만 썼다.
5. 좁은 화면에서 ⑤ · ⑥의 오른쪽 끝이 보이는 폭 밖이면 그만큼 왼쪽으로 옮긴다.

## 4. 새 공개 이름 (정본 반영용)

- **Core**: ProgramInterpreter `peek_next_statement_id() -> String` · ExecutionController `get_next_statement_id() -> String` · `StepInfo.callers: PackedStringArray` · `StepInfo.tick_cloud: Dictionary`(BUG-0106)
- **CodingEditorScreen**: 정적 `rhythm_key(info: StepInfo) -> String`(BUG-0106) · **RailList**: `cursor_y(i) -> float`(BUG-0107)
- **BlockEditor**: `signal condition_reason_requested(statement_id: String)` · `show_next_step(node_id: String)` · `show_callers(ids: PackedStringArray)` · `show_condition_reason(c: ConditionExplanation)` · `condition_reason_id() -> String` · 정적 `condition_content(c) -> Array` · `round_of(info) -> int` · 진단 `run_aids_of(node_id) -> Dictionary`
- **ProgramAreaView**(편집기 안): `follow_later(...)` · `note_user_scroll()` · `is_follow_resting() -> bool` · `end_follow_rest()` · `now_ms`(시계 — 시험용)
- **BlockView**(편집기 안): `RunTag` · `set_next` · `set_calling` · `is_calling` · `variable_id` · `set_variable_value` · `set_skipped` · `tag_hang` · `run_aids` · 정적 `answer_icon` · `RailList.set_skipped`
- **번역 키 둘**: `core.ui.step.next_check`("다음: 확인하기" / "Next: check") · `core.ui.step.calling`("함수 실행 중" / "Function running"). ⤵는 동봉 글꼴에 없어 글이 아니라 그림이다.

## 5. 일하다 찾은 이전 결함 (이 가지에서 고침 — 번호는 Queen)

모두 P3부터 있던 것이고, 여섯 표시가 바로 그 자리에 붙어 함께 고쳤다. 회귀 시험은 있지만 `## @test-id BUG-NNNN` 태그는 번호가 없어 달지 않았다.

| 임시 | 증상 | 까닭 · 고침 | 시험 |
|---|---|---|---|
| E-F1 | 판단이 "예"일 때 ✔가 아니라 **시계 그림**이 붙음(블록 머리 배지 · 한 단계 꼬리표) | `tick.svg`가 ✔가 아니라 박자 시계 그림이다 → `check.svg` | `test_reason_names_the_side_that_decided` · `test_puzzle_assembly.gd`(기존 단언이 틀린 그림을 고정하고 있었다) |
| E-F2 | 반복이 끝날 때 "2번 중 **3번째**" | 나가는 머리의 `iteration` = 전체 + 1 → 마지막 바퀴로 자름(꼬리표 · 상태 칩) | `test_step_tag_never_counts_past_the_last_round_nor_stays_after_continue` |
| E-F3 | 「계속」으로 자동 실행에 들어가도 멈췄던 한 단계 꼬리표가 그대로 남음 | 한 단계 모드가 아니면 갱신도 지움도 없었다 → 도는 동안 지움 | 같은 시험 |
| E-F4 | 움직임 줄이기 + 한 단계: 멀리 있는 블록(함수 몸통)으로 가면 **지금 블록이 화면 밖**으로 나감 | 같은 틀에 넘기기 전 자리로 한 번 더 넘김 → 배치가 끝난 뒤 내용 좌표로 한 번 | `test_current_and_next_blocks_are_both_in_view_on_a_small_screen` |
| E-F5 | "또는" · "그리고" 조건에서 까닭이 **결정한 쪽이 아닌 쪽**을 말함(연료 때문에 '예'인데 "앞 칸으로 갈 수 있어서 '아니요'") — W4 `s08`~`s12`가 이 블록을 쓴다 | 가장 깊은 감지를 언제나 골랐다 → 그 판단이 나온 쪽 | `test_reason_names_the_side_that_decided` |
| E-F6 | 두 줄 꼬리표가 낱말 가운데서 끊김("'아 / 니요'") | 엔진 줄바꿈이 한글 음절 사이에서 끊는다 → 띄어쓰기에서만 | 그림 `3_faded_compact`(시험 없음) |
| E-F7 | 실행 중 숫자 칩 위에서 휠을 굴리면 프로그램 영역이 넘어가지 않음 | 잠긴 칩이 값은 안 바꾸면서 휠을 삼켰다 → 실행 중에는 넘김 칸으로 보냄 | `test_auto_scroll_rests_three_seconds_after_the_child_scrolls` |

**만들지 않은 다른 약속 셋**(D-170의 11가지에 없음 — 손대지 않았다): UI_UX_SPEC 6.2절 795줄 [P3] "블록 1.04배로 커짐(80 ms)"과 "별 점 맥박" · 5.6절 670줄 "바뀐 값은 잠깐 반짝(움직임 줄이기면 테두리만)". 코드에 없다. 쓰는 곳 없는 키: `core.debug.loop.until.continue` · `.exit`.

## 6. 정본 반영 (통합 P8-I — 글자 그대로)

**`docs/game-design/UI_UX_SPEC.md`**

| 자리 | 지금 | 바꿀 문구 |
|---|---|---|
| 5.6절 669줄 끝 | `변수 블록·알약 오른쪽의 작은 값 말풍선 "= 6"은 **P6로 옮김**(아래).` | `실행 중·끝난 뒤에는 변수 블록·변수 알약의 이름 칩 오른쪽 아래에도 같은 값의 작은 꼬리표 "= 6"이 걸린다 **[Core 0.3.5]**(좁은 화면에서 오른쪽 끝이 보이는 폭 밖이면 그만큼 왼쪽으로 — 블록 크기는 바뀌지 않는다). IDLE·고치기에서 숨긴다.` |
| 5.6절 671줄 | `**P6로 옮김** = 블록·알약 옆 값 말풍선 "= 6". … (Phase 3 보고서 미구현 표에 적는다).` | `블록·알약 옆 값 꼬리표 "= 6"은 P6로 옮겼다가 만들지 않은 채 남아(D-170) **Core 0.3.5에서 만들었다**(P8-E).` |
| 6.2절 792줄 끝에 더함 | — | `**v0.4.24(Queen D-170 — P8-E)**: [P6로 옮김] 여섯은 Phase 6에서 만들어지지 않았고 **Core 0.3.5에서 모두 만들었다** — 아래 표시를 **[Core 0.3.5]**로 바꿨다.` |
| 6.2절 796줄 | `3초 동안 자동 스크롤을 쉰다 **[P6로 옮김]**(v0.4.6 — Queen D-066 Q-N1).` | `3초 동안 자동 스크롤을 쉰다 **[Core 0.3.5]**. "직접" = 휠·두 손가락·넘김 막대·◀ ▶·키보드 ↑↓(입력으로만 판단 — 자동 넘김이 낸 움직임은 세지 않는다). 미끄러지는 도중이면 그 자리에서 멈춘다. 실행·한 단계·계속을 누르면 바로 다시 따라간다. 한 단계에서는 지금 블록과 다음 블록이 한 칸에 들어가면 둘 다 보이게 넘긴다.` |
| 6.2절 797줄 | `꼬리표가 남는다(`Command.call_stack`, DATA_MODEL §10.1) **[P6로 옮김]**.` | `꼬리표가 남는다(`StepInfo.callers`) **[Core 0.3.5]** — 함수 안의 함수면 부른 블록마다, 실행이 끝나면 사라진다. 그 블록에는 "함수 안이야" 꼬리표를 겹치지 않는다.` |
| 6.3절 807줄 | `고르지 않은 몸통은 40% 흐리게 **[P6로 옮김]**` | `고르지 않은 몸통은 40% 흐리게 **[Core 0.3.5]**(고대비 = 흐리지 않고 바탕 빗금 + 점선 둘레. `repeat_until`은 한 번도 들어가지 않고 끝났을 때만. 다시 실행·처음 자리로·고치기 = 원래대로)` |
| 6.3절 807줄 | `조건 블록을 누르면(프로그램 영역 안, 3D를 가리지 않음) **[P6로 옮김]**(v0.4.6 — …)` | `조건 블록(또는 그 안 조건 알약)을 누르면, 키보드는 ↑↓로 고르면(프로그램 영역 안, 3D를 가리지 않음 — 한 단계 꼬리표와 같은 자리·같은 문장) **[Core 0.3.5]**. 다시 누르기·다른 블록·Esc = 닫기. 고친 뒤에는 보이지 않는다. 문장 = 그 판단이 나온 쪽의 근거(또는 = 예인 쪽·그리고 = 아니요인 쪽)` |
| 6.4절 820줄 | `"다음: 확인하기" 표시 **[P6로 옮김]**.` | `"다음: 확인하기"(`core.ui.step.next_check`) 표시 **[Core 0.3.5]**. 다음 = 컨트롤러의 `get_next_statement_id` — 멈춰 있을 때만, 프로그램 끝·한도에 걸림이면 표시하지 않는다.` |

**`docs/game-design/wireframes/WF-06_coding_editor.md`** 42줄: `("다음" 점선 꼬리표 = **P6로 옮김** — UI_UX_SPEC §6.4, Queen D-065)` → `다음 블록 점선 + "다음"/"다음: 확인하기" 꼬리표(**Core 0.3.5** — UI_UX_SPEC §6.4)`

**`docs/coding-system/CODING_ENGINE.md`**
- 5.1절 API 끝: `func peek_next_statement_id() -> String: ...   # 다음 보이는 단계의 문장("" = 끝·명령 결과 대기·한도에 걸림). 읽기만 — 프레임·단계 수·월드 불변(UI_UX_SPEC §6.4)`
- 6.10절 `is_editing_locked` 아래: `func get_next_statement_id() -> String: ...                               # PAUSED에서만 — VM peek_next_statement_id(그 밖 "")`
- 9.3절 끝: `화면이 한 문장만 보일 때는 그 판단이 **그렇게 나온 쪽**의 노드를 고른다: logic_or = 예인 쪽 · logic_and(아니요) = 아니요인 쪽 · 둘 다면 감지가 있는 쪽 · logic_not = 안쪽 물음(BlockEditor.condition_content).`
- 9.4절 StepInfo: `var callers: PackedStringArray    # 지금 들어와 있는 함수들을 부른 블록 node_id — 바깥부터(call_stack에서 "main"을 뺀 차례)`

**`docs/architecture/ARCHITECTURE.md`**: 5.11절 `ProgramInterpreter` · `ExecutionController`에 위 두 줄 · 7.2절 `BlockEditor`에 4절의 신호 하나와 함수 다섯.

BUG-0106 · 0107 몫:
- `UI_UX_SPEC.md` 5.2절 607줄 표 `커서 = 레일 위 깜빡이는 노란 띠(4 px) + "▶ 여기" 꼬리표` 뒤에 더함: `빈 목록이면 띠는 빈 자리 **위 틈**(첫 블록 앞과 같은 자리)이고, 끄는 중에는 빈 자리 **둘레**를 표시한다 — 안내 글 "여기에 넣어요"를 가로지르지 않는다(Core 0.3.5 — BUG-0107)`
- `UI_UX_SPEC.md` 818줄 다음 박자 예고 문장 끝에 더함: `예고는 **바뀔 때만** 나온다(Core 0.3.5 — BUG-0106): 생김 = 지금 없고 다음 박자에 있음 · 없음 = 있던 구름이 사라져 다음 박자에 하나도 없음. 그대로이거나 구름마다 다르면 방금 일어난 일을 보인다. 이 줄의 글은 Compact 상태 칩(글 너비 189 px, 22 px 글)에 다 들어가야 한다.`
- `CODING_ENGINE.md` 9.4절 StepInfo: `var tick_cloud: Dictionary        # 구름 발판이 있는 스테이지만: entity_id → 지금(tick) solid인가 — next_tick_cloud와 견줘 바뀌는지 안다`

**`CHANGELOG.md` `[0.3.5]`**

```
### Added — 실행을 따라가는 표시(P8-E — D-170 ②~⑦)
- 한 단계에서 멈추면 다음에 실행할 블록에 점선 + "다음"(판단 블록이면 "다음: 확인하기") — 실행을 바꾸지 않고 알아본다
- 고르지 않은 몸통 40 % 흐리게(고대비 = 빗금 + 점선) · 판단 블록을 누르거나 ↑↓로 고르면 예/아니요의 까닭
- 부른 블록에 "⤵ 함수 실행 중" · 변수 블록 · 알약에 지금 값 "= 6"
- 실행 중 직접 넘기면 3초 동안 자동 넘김을 쉼 · 한 단계에서는 지금 블록과 다음 블록을 함께 보이게 넘김
### Fixed — 실행 표시(P8-E)
- 판단이 "예"일 때 ✔ 대신 시계 그림 · 다 돈 반복의 "2번 중 3번째" · 「계속」 뒤에 남던 한 단계 꼬리표 · 움직임 줄이기에서 지금 블록이 화면 밖으로 넘어감 ·
  "또는" · "그리고" 조건의 까닭이 결정하지 않은 쪽을 말함 · 두 줄 꼬리표가 낱말 가운데서 끊김 · 실행 중 숫자 칩 위에서 휠이 먹지 않음
- **BUG-0106** 좁은 화면에서 상태 칩의 다음 박자 예고 끝이 잘리고, 그대로 있는 구름에도 "구름이 생겨"가 나옴 → 짧은 글 · 바뀔 때만
- **BUG-0107** 빈 자리의 "여기에 넣어요"를 노란 삽입 띠가 가로질러 지운 글처럼 보임 → 띠는 빈 자리 위, 끄는 중에는 둘레
```

`tests/unit/tools/test_uxh_check.gd` 862 · 863줄 주석의 `§6.4 [P6로 옮김]`도 그때 고칠 것(소유 밖 — 손대지 않음).

## 7. 돌린 시험

모두 main을 병합한 커밋 `bc3dac91`에서(그 뒤 바뀐 것은 이 메모뿐).

| 묶음 | 결과 |
|---|---|
| 새 시험 33개(표시 19 · 엔진 8 · BUG-0106 3 · BUG-0107 3) + 닿는 기존 suite, 모두 72 suite | **597개 · 실패 0** |
| 그 안: P8-H의 넷(`test_goal_chip_press` · `test_reward_preview` · `test_cloud_warning_cues` · `test_cloud_thinning`) · 엔진 · 편집기 · 퍼즐 화면 · 코치 · 힌트 · 접근성 · 저장 왕복 · 장면 누수 · 번역 · 글자 수 · VM 단계 비용 | 위에 포함 |
| UX-A08(`tests/integration/ui/test_puzzle_layout.gd` — 44스테이지 · 48,576번 재기) | 9개 · 실패 0 |
| 창 시험 `tests/ui/test_block_editor_scenarios.gd`(끌기 · 누르기 — 창 자물쇠 안에서) | 1개 · 실패 0 |
| 계층 · 상표 · 스크립트 · 번역 검사 · R1 · R2 · 계획 ID 합계 | 모두 종료 0 · `total=665 r4=pass` |

기존 시험에서 고친 단언 둘: `test_puzzle_assembly.gd`(✔ 자리에 시계 그림을 기대하던 것) · `test_puzzle_run_view.gd`(부르기 블록의 "함수 안이야" — 3절 2).

## 8. 그리기 값 (M4 참고 — 판정 아님)

블록 164개 · 변수 자리 60곳 프로그램을 3배속으로 자동 실행, headless, 옛 코드와 번갈아 5번씩(가운데 값). 화면 반영(`step_run_view`) 한 틀:

| | 평균 | p50 | p95 | 최대 |
|---|---|---|---|---|
| 옛 코드 | 57 µs | 3 µs | 216 µs | 266 µs |
| 새 코드 | 79 µs | 3 µs | 303 µs | 977 µs |

- 바뀐 것이 없는 틀은 그대로 3 µs다. 최대 약 1 ms는 첫 값이 나올 때 "= n" 꼬리표 60개를 한꺼번에 만드는 **한 번**이다.
- 창에서 그리는 값(GPU · draw call)은 재지 않았다. 저사양 PC 값도 없다.

## 9. 남은 것 · 확실하지 않은 것

- 그림은 실제 창에서 찍었지만 화면을 `SubViewport`(논리 크기 그대로)에 세워 받은 것이다. 실제 전체 화면 · 아이가 직접 쓰는 확인은 하지 않았다.
- 나머지 창 suite(`tests/ui`)와 전체 CI는 돌리지 않았다(지시 — 병합 뒤 Queen).
- 가로로 긴 블록은 좁은 화면에서 예전처럼 가로로 넘겨야 끝이 보인다. 새 꼬리표만 보이는 폭 안에 든다.

## 10. Queen에게 묻는 것

- **Q-E-1** 될 때까지 반복: 정본은 "고르지 않은 몸통"이라고만 한다. 몇 바퀴 돈 뒤 끝난 몸통은 **흐리게 하지 않았다**(실행한 블록이고 레일 번호가 있다). 끝날 때마다 흐리게 하기를 원하면 `_skipped_slots`의 한 줄이다.
- **Q-E-2** ⑦: 한 단계 · 계속을 누르면 3초가 남아도 바로 따라가게 했다(누른 단계가 화면 밖이면 아무 일도 없어 보인다). 정본 글자 그대로면 3초를 지켜야 한다.
- **Q-E-3** ⑥ 자리: 정본은 "오른쪽"이다. 오른쪽 바깥에 두면 블록이 넓어져 좁은 화면에서 넘치므로 이름 칩의 **오른쪽 아래 모서리**에 걸쳤다.
- **Q-E-4** 5절의 이전 결함 일곱에 번호를 줄지, 빠진 약속 셋(1.04배 · 맥박 · 띠 반짝)을 0.3.5에 넣을지.
- **Q-E-5** BUG-0106에서 **같은 칸에 나오는 다른 줄 다섯**도 잘리고 있어 함께 줄였다(11절 표). 영어 예고는 "Next beat: …"로는 칸에 안 들어가 "Cloud comes next" · "Cloud fades next"로 했다. 문장을 봐 달라.

## 11. BUG-0106 · BUG-0107 (결함 파일은 main에 있어 고치지 않음 — 칸에 넣을 글)

### BUG-0106

- **수정**: (P8-E — Core 0.3.5) ① 잘림: 상태 칩 둘째 줄의 글 너비는 논리 1280에서 196 px(영어 큰 글자 189 px)인데 글이 213 px(ko) · 296 px(en)였다. 글자는 이미 가장 작은 22 px이라 문장을 줄였다. ② 틀린 말: 디버거가 지금 박자의 구름 상태(`StepInfo.tick_cloud`)도 주고, 화면(`CodingEditorScreen.rhythm_key`)이 지금과 다음을 견줘 **바뀔 때만** 말한다. 그대로면 박자 이야기 대신 방금 일어난 일을 보인다. "사라져"도 이미 없는 구름에 나오던 같은 잘못이라 함께 고쳤다. 구름마다 박자가 달라 한 줄로 말하면 틀리는 때도 말하지 않는다(구름마다의 예고는 보드 구슬 · 점선).
- **회귀 테스트**: `tests/integration/ui/test_status_chip_beat.gd` `test_beat_line_is_true_and_fully_readable_on_a_small_screen`(`## @test-id BUG-0106` — 실제 셸 · W1 s10 · 여덟 박자 × ko · en × 보통 · 큰 글자, 기대값은 스테이지 원본의 박자에서 셈). 고치기 전 코드에서 FAILED, 고친 뒤 PASSED. 같은 파일: 이 칸에 나올 수 있는 20줄 모두가 들어가는지 · 박자가 다른 구름들.
- **재검증**: 그림 `11_beat{2,3,4}_{ko,en}[_large]`. 게이트는 (예정 — Phase 8).

| 키 | 전 | 후 |
|---|---|---|
| `core.ui.rhythm.next_vanish` | 다음 박자: 구름이 사라져 / Next beat: a cloud fades away | 다음 박자: 구름 없음 / Cloud fades next |
| `core.ui.rhythm.next_appear` | 다음 박자: 구름이 생겨 / Next beat: a cloud appears | 다음 박자: 구름 생김 / Cloud comes next |
| `core.ui.event.goal_progress` | 목표에 한 걸음 가까워졌어 / One step closer to the goal | 목표에 가까워졌어! / Closer to the goal! |
| `core.ui.event.actor_conveyed` | (ko 그대로) / The belt carried Boko | Belt moved Boko |
| `core.ui.event.entity_state_changed` | (ko 그대로) / Something changed | Things changed |
| `core.ui.event.interacted_nothing` | (ko 그대로) / Nothing to use here | Nothing to use |

### BUG-0107

- **수정**: (P8-E — Core 0.3.5) 빈 목록의 삽입 띠를 빈 자리 가운데가 아니라 **위 틈**에 그린다(`RailList.cursor_y` — 블록이 있을 때 첫 블록 앞과 같은 자리). 끄는 중 자리 표시도 글을 가로지르는 띠 대신 빈 자리 **둘레**다. 블록이 있는 목록의 틈 · 놓는 자리 판정 · 키보드 자리는 그대로다. 반복 · 만약-아니면 · 함수의 빈 몸통에도 같은 규칙이 든다.
- **회귀 테스트**: `tests/unit/presentation/editor_blocks/test_empty_slot_words.gd` `test_the_insert_line_never_strikes_through_the_empty_slot_words`(`## @test-id BUG-0107` — 빈 프로그램 · 반복 몸통 · 만약-아니면 두 몸통 × Compact · Regular · 고대비 · 큰 글자 · ko · en · xx). 고치기 전 코드에서 FAILED, 고친 뒤 PASSED. 같은 파일: 끄는 중 표시(전 FAILED) · 블록 사이 틈은 그대로(전후 PASSED).
- **재검증**: 그림 `10_empty_{compact,regular}[_hc]` · `10_empty_large_compact` · `10_empty_body_compact` · `10_empty_drag_compact`. 게이트는 (예정 — Phase 8).

보고 고치지 않은 것: 한 단계를 누를 때마다 상태 칩 글 길이에 따라 제어 바 단추의 그림 크기가 40 ↔ 24로 바뀐다(예전부터 — 칩 자리를 만드는 단계).
