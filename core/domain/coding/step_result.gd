class_name StepResult
extends RefCounted
## 값 객체 — ProgramInterpreter.step()의 결과(ARCHITECTURE §5.11, CODING_ENGINE §5.4 AMP-2). 채우는 곳 = ProgramInterpreter(P3-E 구현).

var kind: StringName = &""             # &"advanced" | &"command" | &"waiting" | &"finished" | &"faulted"
var node_id: String = ""               # 이번 단계에서 평가한 노드
var command: Command = null            # kind == &"command"일 때
var sense: SenseResult = null          # 감지를 평가했을 때(디버거 근거)
var failure: FailureInfo = null        # kind == &"faulted"일 때(한도 초과·계산 오류·endless_loop·internal_error)
# --- CODING_ENGINE §5.4 (AMP-2) ---
var phase: StringName = &""            # &"expr" | &"stmt" | &"loop_head" | &"unit"
var statement_id: String = ""          # 이 단계가 속한 문장 블록 — 편집기 강조는 이 값
var value: Variant = null              # 식 값 / 조건 값 / 변수의 새 값 / null
var branch: StringName = &""           # &"then" | &"else" | &"none" | &"enter" | &"exit" | &""
var iteration: int = 0                 # 반복 머리: 몇 번째(1부터) / 명령 단위: unit_index
var iteration_total: int = -1          # TIMES만 전체, 그 밖 -1 / 명령 단위: unit_count
var call_stack: PackedStringArray = PackedStringArray()
var visible: bool = false              # 아이에게 보이는 단계 경계인가(phase ≠ expr)
