# Phase 8 메모 — P8-E 단계 1.5 (실행을 따라가는 표시 여섯 + 남은 약속 셋) (작업자 메모, 정본 아님)

> 지시: Queen → P8-E(2026-12-22 — D-170). 정본: `PHASE8_STEP15_BRIEF.md` 2절 ② ~ ⑦ · UI_UX_SPEC 5.6 · 6.2 · 6.3 · 6.4절 · CODING_ENGINE 9.3 · 9.4절. 기준 커밋 `400a1f20` → 끝낼 때 main `d53ec7e5`(P8-G · P8-H · P8-T · 배선 한 줄)를 병합했다.
> 뒤에 더한 일: BUG-0106 · BUG-0107(D-172 — 11절) · 남은 약속 셋과 BUG-0108 ~ 0110의 번호(D-174 — 1절 표 끝 · 5절).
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
| 지금 블록 | 실행 중인 블록 머리가 80 ms 동안 1.04배로 커진다. 끝나면 원래 크기 | 모든 블록의 누르는 자리(UX-R06 간격 12) · 배치 횟수 그대로(0번) · "다음" 점선 · 문장 꼬리표 · 이웃 블록에 닿지 않음 · 보이는 폭 안 · 다시 배치해도 유지 | `12_grow_*`(움직임 줄이기 = `12_grow_still_regular`) |
| 별 점 | 지금 블록의 별이 1.2 s 주기로 1.00 ~ 1.04배 | 1.3초 동안 크기가 두 끝을 오가고, 레일 점 · 별을 다시 그린 횟수 0 · 멈추면 없음 | 정지 그림으로는 안 보임(아래) |
| 바뀐 값 | 변수 띠에서 값이 **바뀐** 칩이 노랗게 반짝(0.35 s 머묾 + 0.35 s 흐려짐). 움직임 줄이기 = 파란 둘레 고리만 0.7 s | 바뀐 변수만 · 같은 값 · 처음 자리로 · 띠 다시 만들기는 반짝이지 않음 · 0.2초마다 바뀌면 깜빡이지 않고 노란 채(UX-R19) | `13_flash_*` · `13_flash_still_*` |
| 함께 | 여섯이 한 화면에 | 바뀐 것이 없으면 다시 그리는 컨트롤 0(도는 동안 · 멈춘 동안) | `9_all_*` |

**판별력**: 표시 시험 25개를 고치기 전 코드(`400a1f20` + 새 이름의 빈 껍데기)에서 돌리면 **24개가 실패**한다. 통과하는 하나(`test_the_view_settles_on_the_current_block_with_motion_on`)는 움직임을 켠 길이 예전처럼 맞는지 지키는 시험이다. 엔진 시험 8개는 모두 실패한다. 새 코드에 일부러 넣은 고장 43가지 가운데 42가지를 잡았다(남은 하나 = 겹친 두 방어 중 하나만 뺀 것 — 둘 다 빼면 잡힌다).

**별 점 맥박은 거의 눈에 띄지 않는다.** 정본 7.7절이 맥박 진폭을 4 % 이하로 정했고 별의 반지름이 17 px라, 커지는 몫이 0.7 px다. 다른 표시를 해치지 않아 정본대로 넣었다. 눈에 띄게 하려면 작은 점에만 진폭을 키우는 정본 고침이 필요하다(예: 12 % = 2 px) — Queen 판단.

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
5. 지금 블록이 커진 몫(한쪽 2 %)만큼 문장 꼬리표가 비켜 놓이고, "다음" 점선은 머리 바깥 4 px다 — 바로 위 커진 블록의 테두리와 2 px 떨어진다. 다음이 지금 블록 자신이면(앞으로 가기 1/2) 6 px 바깥.
6. 좁은 화면에서 ⑤ · ⑥의 오른쪽 끝이 보이는 폭 밖이면 그만큼 왼쪽으로 옮긴다.

## 4. 새 공개 이름 (정본 반영용)

- **Core**: ProgramInterpreter `peek_next_statement_id() -> String` · ExecutionController `get_next_statement_id() -> String` · `StepInfo.callers: PackedStringArray` · `StepInfo.tick_cloud: Dictionary`(BUG-0106)
- **CodingEditorScreen**: 정적 `rhythm_key(info: StepInfo) -> String`(BUG-0106) · **RailList**: `cursor_y(i) -> float`(BUG-0107)
- **BlockEditor**: `signal condition_reason_requested(statement_id: String)` · `show_next_step(node_id: String)` · `show_callers(ids: PackedStringArray)` · `show_condition_reason(c: ConditionExplanation)` · `condition_reason_id() -> String` · 정적 `condition_content(c) -> Array` · `round_of(info) -> int` · 진단 `run_aids_of(node_id) -> Dictionary`
- **ProgramAreaView**(편집기 안): `follow_later(...)` · `note_user_scroll()` · `is_follow_resting() -> bool` · `end_follow_rest()` · `now_ms`(시계 — 시험용)
- **BlockView**(편집기 안): `RunTag` · `set_next` · `set_calling` · `is_calling` · `variable_id` · `set_variable_value` · `set_skipped` · `tag_hang` · `run_aids` · `set_lively` · `grow_margin` · 정적 `answer_icon` · `RailList.set_skipped` · `RailList.set_pulsing` · `PulseStar` · `Part.apply_grow` · `Part.flash_change`
- **번역 키 둘**: `core.ui.step.next_check`("다음: 확인하기" / "Next: check") · `core.ui.step.calling`("함수 실행 중" / "Function running"). ⤵는 동봉 글꼴에 없어 글이 아니라 그림이다.

## 5. BUG-0108 · 0109 · 0110 (일하다 찾은 이전 결함 — 결함 파일은 main에 있어 고치지 않음, 칸에 넣을 글)

모두 P3부터 있던 것이다. 회귀 시험은 `tests/integration/coding/test_run_follow_aids.gd`(headless · 실제 화면 · 실제 실행 엔진)이고, 셋 다 고치기 전 코드에서 FAILED, 고친 뒤 PASSED다.

### BUG-0108 — "또는" · "그리고"의 까닭이 결정하지 않은 쪽을 말함
- **수정**: (P8-E — Core 0.3.5) 까닭 문장을 고를 때 가장 깊은 감지 대신 **그 판단이 나온 쪽**을 고른다(`BlockEditor.condition_content`). 또는 = '예'면 예인 쪽 · 그리고 = '아니요'면 아니요인 쪽 · 둘 다 까닭이면 감지가 있는 쪽 · 반대로 = 안쪽 물음. 한 단계 꼬리표와 눌러 여는 까닭이 같은 길을 쓴다.
- **회귀 테스트**: `test_reason_names_the_side_that_decided`(`## @test-id BUG-0108` — 묶은 조건 여섯 꼴).
- **재검증**: 게이트는 (예정 — Phase 8).

### BUG-0109 — 한 단계 꼬리표가 틀리게 나옴
- **수정**: (P8-E — Core 0.3.5) ① "예" 그림을 `tick.svg`(박자 시계)에서 `check.svg`(✔)로 — 꼬리표와 판단 블록 머리 배지 둘 다. ② 반복을 나가는 머리의 번호를 마지막 바퀴로 자름 — 꼬리표와 상태 칩. ③ 「계속」으로 자동 실행에 들어가면 꼬리표를 지움. ④ 두 줄이면 띄어쓰기에서만 나눔.
- **회귀 테스트**: `test_step_tags_are_true_and_readable`(`## @test-id BUG-0109` — 넷을 차례로). `tests/integration/coding/test_puzzle_assembly.gd`의 단언 하나가 시계 그림을 옳다고 고정하고 있어 함께 고쳤다.
- **재검증**: 그림 `4_why_end_*`(✔) · `3_faded_compact`(두 줄). 게이트는 (예정 — Phase 8).

### BUG-0110 — 지금 블록이 화면 밖으로 나감 · 잠긴 칩이 휠을 삼킴
- **수정**: (P8-E — Core 0.3.5) ① 한 단계에서 화면을 옮기는 일을 배치가 끝난 뒤 내용 좌표로 한 번만 한다(`ProgramAreaView.follow_later`). 전에는 움직임 줄이기에서 넘기기 전 자리로 한 번 더 넘겼다. ② 실행 중에는 숫자 칩이 휠을 받지 않고 넘김 칸으로 보낸다.
- **회귀 테스트**: `test_the_run_stays_in_view_and_the_wheel_works_over_locked_chips`(`## @test-id BUG-0110`).
- **재검증**: 게이트는 (예정 — Phase 8).

쓰는 곳 없는 키: `core.debug.loop.until.continue` · `.exit`(손대지 않음).

## 6. 정본 반영 (통합 P8-I — 글자 그대로)

**`docs/game-design/UI_UX_SPEC.md`**

| 자리 | 지금 | 바꿀 문구 |
|---|---|---|
| 5.6절 669줄 끝 | `변수 블록·알약 오른쪽의 작은 값 말풍선 "= 6"은 **P6로 옮김**(아래).` | `실행 중·끝난 뒤에는 변수 블록·변수 알약의 이름 칩 오른쪽 아래에도 같은 값의 작은 꼬리표 "= 6"이 걸린다 **[Core 0.3.5]**(좁은 화면에서 오른쪽 끝이 보이는 폭 밖이면 그만큼 왼쪽으로 — 블록 크기는 바뀌지 않는다). IDLE·고치기에서 숨긴다.` |
| 5.6절 671줄 | `**P6로 옮김** = 블록·알약 옆 값 말풍선 "= 6". … (Phase 3 보고서 미구현 표에 적는다).` | `블록·알약 옆 값 꼬리표 "= 6"은 P6로 옮겼다가 만들지 않은 채 남아(D-170) **Core 0.3.5에서 만들었다**(P8-E).` |
| 6.2절 792줄 끝에 더함 | — | `**v0.4.24(Queen D-170 — P8-E)**: [P6로 옮김] 여섯은 Phase 6에서 만들어지지 않았고 **Core 0.3.5에서 모두 만들었다** — 아래 표시를 **[Core 0.3.5]**로 바꿨다.` |
| 5.6절 670줄 | `바뀐 값은 잠깐 반짝(움직임 줄이기면 테두리만)` | `바뀐 값은 그 칩이 노랗게 0.7초 반짝(0.35초 머묾 + 0.35초 흐려짐 — 거듭 바뀌면 깜빡이지 않고 머묾, UX-R19 · 움직임 줄이기면 둘레 고리만 — **Core 0.3.5**에서 만듦)` |
| 6.2절 795줄 끝 | `④ 레일 왼쪽 바깥에 ▶ 표시. **[P3]**` | `④ 레일 왼쪽 바깥에 ▶ 표시. **[P3]** — ②의 커짐과 ③의 맥박은 P3에 빠졌고 **Core 0.3.5**에서 만들었다(D-174). ②는 머리의 그림만 커지고 배치 · 누르는 자리는 바뀌지 않는다(누르는 자리까지 커지면 이웃과 10.7 px가 되어 UX-R06에 어긋난다). 둘 다 도는 동안만, 움직임 줄이기면 없다.` |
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
- 지금 실행 중인 블록이 1.04배로 커지고 별 점이 맥박 뜀 · 변수 띠에서 바뀐 값이 반짝(움직임 줄이기 = 둘레 고리만)
- 실행 중 직접 넘기면 3초 동안 자동 넘김을 쉼 · 한 단계에서는 지금 블록과 다음 블록을 함께 보이게 넘김
### Fixed — 실행 표시(P8-E)
- **BUG-0108** "또는" · "그리고" 조건의 까닭이 결정하지 않은 쪽을 말함 → 그 판단이 나온 쪽
- **BUG-0109** 한 단계 꼬리표: "예"에 ✔ 대신 시계 그림 · 다 돈 반복의 "2번 중 3번째" · 「계속」 뒤에도 남음 · 낱말 가운데 줄바꿈
- **BUG-0110** 움직임 줄이기에서 지금 블록이 화면 밖으로 넘어감 · 실행 중 숫자 칩 위에서 휠이 먹지 않음
- **BUG-0106** 좁은 화면에서 상태 칩의 다음 박자 예고 끝이 잘리고, 그대로 있는 구름에도 "구름이 생겨"가 나옴 → 짧은 글 · 바뀔 때만
- **BUG-0107** 빈 자리의 "여기에 넣어요"를 노란 삽입 띠가 가로질러 지운 글처럼 보임 → 띠는 빈 자리 위, 끄는 중에는 둘레
```

`tests/unit/tools/test_uxh_check.gd` 862 · 863줄 주석의 `§6.4 [P6로 옮김]`도 그때 고칠 것(소유 밖 — 손대지 않음).

## 7. 돌린 시험

모두 main `d53ec7e5`를 병합한 커밋 `318c0ff0`에서(그 뒤 바뀐 것은 이 메모뿐).

| 묶음 | 결과 |
|---|---|
| 새 시험 39개(표시 25 · 엔진 8 · BUG-0106 3 · BUG-0107 3) + 닿는 기존 suite, 모두 72 suite | **603개 · 실패 0** |
| 그 안: P8-H의 넷(`test_goal_chip_press` · `test_reward_preview` · `test_cloud_warning_cues` · `test_cloud_thinning`) · 엔진 · 편집기 · 퍼즐 화면 · 누르는 자리(UX-A01 · A02) · 코치 · 힌트 · 접근성 · 저장 왕복 · 장면 누수 · 번역 · 글자 수 · VM 단계 비용 | 위에 포함 |
| UX-A08(`tests/integration/ui/test_puzzle_layout.gd` — 44스테이지 · 48,576번 재기) | 9개 · 실패 0 |
| 창 시험 `tests/ui/test_block_editor_scenarios.gd`(끌기 · 누르기 — 창 자물쇠 안에서) | 1개 · 실패 0 |
| 계층 · 상표 · 스크립트 · 번역 검사 · R1 · R2 · 계획 ID 합계 | 모두 종료 0 · `total=665 r4=pass` |

도중에 한 번 실패: 1.04배를 처음에 `Control.scale`로 걸었더니 누르는 자리 간격 시험(UX-A02)이 10.7 px를 잡았다 → 그리기 변환으로 바꿈(`318c0ff0`).

기존 시험에서 고친 단언 둘: `test_puzzle_assembly.gd`(✔ 자리에 시계 그림을 기대하던 것) · `test_puzzle_run_view.gd`(부르기 블록의 "함수 안이야" — 3절 2).

## 8. 그리기 값 (M4 참고 — 판정 아님)

블록 164개 · 변수 자리 60곳 프로그램을 3배속으로 자동 실행(움직임 켬), headless, 옛 코드와 번갈아 5번씩(가운데 값):

| | 화면 반영 평균 | p50 | p95 | 최대 | 나무 한 틀 p50 |
|---|---|---|---|---|---|
| 옛 코드 | 53 µs | 3 µs | 204 µs | 254 µs | 148 µs |
| 새 코드 | 78 µs | 3 µs | 303 µs | 940 µs | 168 µs |

- 바뀐 것이 없는 틀의 화면 반영은 그대로 3 µs다. 최대 약 1 ms는 첫 값이 나올 때 "= n" 꼬리표 60개를 한꺼번에 만드는 **한 번**이다.
- 나무 한 틀 +0.02 ms = 커짐 · 맥박 · 반짝의 움직임. 스크립트가 틀마다 하는 일은 없다(엔진 트윈이 별 하나의 크기만 바꾼다).
- 창에서 그리는 값(GPU · draw call)은 재지 않았다. 저사양 PC 값도 없다.

## 9. 남은 것 · 확실하지 않은 것

- 그림은 실제 창에서 찍었지만 화면을 `SubViewport`(논리 크기 그대로)에 세워 받은 것이다. 실제 전체 화면 · 아이가 직접 쓰는 확인은 하지 않았다.
- 나머지 창 suite(`tests/ui`)와 전체 CI는 돌리지 않았다(지시 — 병합 뒤 Queen).
- 가로로 긴 블록은 좁은 화면에서 예전처럼 가로로 넘겨야 끝이 보인다. 새 꼬리표만 보이는 폭 안에 든다.

## 10. Queen 답(D-174)과 남은 물음

- 답: `repeat_until` 몸통은 한 번도 안 돌았을 때만 흐림 · 한 단계 · 계속은 3초 쉼을 끝냄(6절 796줄 문구에 적음) · "= 6" 자리 · 영어 박자 글 그대로.
- **남은 물음 하나**: 별 점 맥박의 진폭(1절 끝). 지금은 정본대로 4 %라 거의 안 보인다.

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
