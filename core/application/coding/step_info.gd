class_name StepInfo
extends RefCounted
## 한 단계 실행 때 보여 줄 정보(CODING_ENGINE v0.4.1 §9.4, Queen D-057 CR-5) — ExecutionDebugger.get_step_info()·step_info_changed의 값,
## 화면 BoardOverlay.show_step_info의 입력. 채우는 곳 = ExecutionDebugger(P3-E).

var statement_id: String = ""               # 지금 블록
var block_id: StringName = &""
var visible_index: int = 0                  # 단계 번호(1부터)
var tick: int = 0                           # 박자 — world.snapshot().tick
var tick_cloud: Dictionary = {}             # (BUG-0106) 구름 발판이 있는 스테이지만: entity_id → **지금**(tick) solid인가 — next_tick_cloud와 견줘 "바뀌는가"를 안다
var next_tick_cloud: Dictionary = {}        # 구름 발판이 있는 스테이지만: entity_id → 다음 틱에 solid인가
var unit_index: int = 0                     # 명령 단위 k/n
var unit_count: int = 0
var iteration: int = 0                      # 반복 몇 번째 / 전체(모르면 -1)
var iteration_total: int = -1
var branch: StringName = &""
var condition: ConditionExplanation = null  # 직전 판단(§9.3), 없으면 null
var call_stack: PackedStringArray = PackedStringArray()
var callers: PackedStringArray = PackedStringArray()   # (P8-E) 지금 들어와 있는 함수들을 부른 블록 node_id — 바깥부터(call_stack에서 "main"을 뺀 것과 같은 차례)
var variables: Dictionary = {}              # variable_id → int
var actor: Dictionary = {}                  # world.snapshot().actor — 칸·높이·방향·인벤토리·자원
var last_events: Array[SimulationEvent] = []   # 방금 일어난 일
var last_warning: FailureInfo = null        # 마지막 명령의 비종료 경고, 없으면 null
