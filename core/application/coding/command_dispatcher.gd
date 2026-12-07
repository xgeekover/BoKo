class_name CommandDispatcher
extends RefCounted
## 표현 포트(CommandPresenterPort)의 유일한 사용자(ARCHITECTURE §5.11, CODING_ENGINE §8.1 CD-1~CD-5) — P3 척추(단계 1).
## 결과를 해석하지 않는다(규칙 없음 — CD-4). 대기는 한 번에 하나: 명령 표현(g, seq, outcome) 또는 결과 연출(g, −1).
## 로그는 logger가 있을 때만 — 생성자 계약(§5.11)을 바꾸지 않으려고 선택 필드로 둔다(조립하는 쪽이 넣는다):
##   옛 세대 완료(EC-GEN3) = 디버그 1줄 `late_callback_dropped g=… seq=…`(EC-GEN4 — 오류 아님) ·
##   같은 세대의 맞지 않는 완료(CD-2 seq 다름·대기 없음, CD-5 명령 대기 중의 −1·두 번째 −1) = 경고 1줄 `completion_seq_mismatch`.
##   기록 data의 `code`에 같은 이름(MemoryLogSink.consume·find가 코드로 고른다). [단계 2 P3-C — CD-T04·T05·T11 로그 칸]

signal command_completed(generation: int, command_seq: int, outcome: CommandOutcome)
signal outcome_presented(generation: int)                     # present_outcome 완료(command_seq = -1)

const LOG_CATEGORY: StringName = &"exec"
const LATE_CALLBACK: StringName = &"late_callback_dropped"          # EC-GEN4(디버그)
const SEQ_MISMATCH: StringName = &"completion_seq_mismatch"         # CD-2·CD-5(경고)

var logger: BokoLog = null          # 선택 — 버린 완료 통지 경고(completion_seq_mismatch)
var discarded: int = 0              # 버린 완료 통지 수(시험·진단용)

var _presenter: CommandPresenterPort
var _generation: int = 0
var _pending_kind: StringName = &""          # &"" | &"command" | &"outcome"
var _pending_gen: int = -1
var _pending_seq: int = -1
var _pending_outcome: CommandOutcome = null


func _init(presenter: CommandPresenterPort) -> void:
	_presenter = presenter
	if _presenter != null:
		_presenter.presentation_completed.connect(_on_presentation_completed)


## 시뮬레이션에 즉시 적용(결정적) → 표현 요청. 결과는 바로 돌려주고, 표현 완료는 command_completed로.
## presenter.is_alive() == false면 기다리지 않고 같은 호출 안에서 완료(CD-3).
func dispatch(command: Command, world: ProgramWorldPort) -> CommandOutcome:
	var outcome: CommandOutcome = world.apply_command(command)          # CD-1 ①
	var g: int = command.generation
	var seq: int = command.seq
	_pending_kind = &"command"                                          # CD-1 ②
	_pending_gen = g
	_pending_seq = seq
	_pending_outcome = outcome
	if _presenter == null or not _presenter.is_alive():                 # CD-3
		_complete_command(g, seq)
		return outcome
	var events: Array[SimulationEvent] = outcome.events if outcome != null else []
	_presenter.present(events, g, seq)                                  # CD-1 ③
	return outcome                                                      # CD-1 ④


## 현재 세대를 올린다: 이후 도착하는 이전 세대의 presentation_completed는 버린다.
func set_generation(generation: int) -> void:
	_generation = generation


func get_generation() -> int:
	return _generation


func present_outcome(success: bool, failure: FailureInfo, generation: int) -> void:
	_pending_kind = &"outcome"
	_pending_gen = generation
	_pending_seq = -1
	_pending_outcome = null
	if _presenter == null or not _presenter.is_alive():
		_pending_kind = &""
		outcome_presented.emit(generation)
		return
	_presenter.present_outcome(success, failure, generation)


## generation 이하의 진행 중 표현을 멈춘다(presenter 전달). 그 세대의 대기도 비운다 — 완료 신호 없음
func cancel(generation: int) -> void:
	if _pending_kind != &"" and _pending_gen <= generation:
		_clear_pending()
	if _presenter != null:
		_presenter.cancel(generation)


func sync_to(snapshot: BoardSnapshot) -> void:
	if _presenter != null:
		_presenter.sync_to(snapshot)


func set_speed(multiplier: float) -> void:
	if _presenter != null:
		_presenter.set_speed(multiplier)


## 대기 중인가(&"" | &"command" | &"outcome") — 시험·진단 보조
func get_pending_kind() -> StringName:
	return _pending_kind


func _on_presentation_completed(generation: int, command_seq: int) -> void:
	if generation != _generation:                                        # CD-2·CD-5 세대 필터(EC-GEN3)
		discarded += 1
		if logger != null:                                               # EC-GEN4: 디버그 1줄(오류 아님)
			logger.debug(LOG_CATEGORY, "%s g=%d seq=%d" % [String(LATE_CALLBACK), generation, command_seq],
					{"code": String(LATE_CALLBACK), "g": generation, "seq": command_seq, "current_g": _generation})
		return
	if command_seq < 0:                                                  # CD-5
		if _pending_kind != &"outcome" or _pending_gen != generation:
			_discard(generation, command_seq)
			return
		_clear_pending()
		outcome_presented.emit(generation)
		return
	if _pending_kind != &"command" or _pending_seq != command_seq or _pending_gen != generation:   # CD-2
		_discard(generation, command_seq)
		return
	_complete_command(generation, command_seq)


func _complete_command(generation: int, command_seq: int) -> void:
	var outcome: CommandOutcome = _pending_outcome
	_clear_pending()                                                     # 먼저 비운다 — 같은 완료가 두 번 와도 두 번째는 버림
	command_completed.emit(generation, command_seq, outcome)


func _clear_pending() -> void:
	_pending_kind = &""
	_pending_gen = -1
	_pending_seq = -1
	_pending_outcome = null


## 같은 세대인데 대기와 맞지 않는 완료(CD-2·CD-5) — 버림 + 경고 1줄
func _discard(generation: int, command_seq: int) -> void:
	discarded += 1
	if logger != null:
		logger.warn(LOG_CATEGORY, "%s g=%d seq=%d pending_seq=%d" % [String(SEQ_MISMATCH), generation, command_seq, _pending_seq],
				{"code": String(SEQ_MISMATCH), "g": generation, "seq": command_seq, "pending_seq": _pending_seq,
				"pending": String(_pending_kind)})
