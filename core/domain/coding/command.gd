class_name Command
extends RefCounted
## 인터프리터가 내보내는 단위 동작 요청(DATA_MODEL §10.1). to_dict/from_dict = P3 척추(단계 1). 만드는 곳 = ProgramInterpreter(P3-E).

const COMMANDS: Array[StringName] = [&"move", &"turn", &"jump", &"interact", &"wait"]

var seq: int = 0                          # 실행 세션 안 명령 순번(1부터)
var command: StringName = &""             # &"move" | &"turn" | &"jump" | &"interact" | &"wait"
var args: Dictionary = {}                 # move: {direction}, turn: {turn}, 그 밖 {}
var node_id: String = ""
var unit_index: int = 0
var unit_count: int = 0
var call_stack: PackedStringArray = PackedStringArray()
var generation: int = 0


func to_dict() -> Dictionary:
	return {"seq": seq, "command": String(command), "args": MsgCodec.to_json_value(args), "node_id": node_id,
			"unit_index": unit_index, "unit_count": unit_count, "call_stack": MsgCodec.to_json_value(call_stack),
			"generation": generation}


static func from_dict(d: Dictionary) -> Result:
	var name_v: String = MsgCodec.get_str(d, "command")
	if not COMMANDS.has(StringName(name_v)):
		return Result.failure_code(&"bad_value", "Command.command must be one of move/turn/jump/interact/wait", "",
				{"field": "command", "value": name_v})
	var c := Command.new()
	c.seq = MsgCodec.get_int(d, "seq")
	c.command = StringName(name_v)
	c.args = MsgCodec.from_json_value(MsgCodec.get_dict(d, "args"))
	c.node_id = MsgCodec.get_str(d, "node_id")
	c.unit_index = MsgCodec.get_int(d, "unit_index")
	c.unit_count = MsgCodec.get_int(d, "unit_count")
	c.call_stack = MsgCodec.get_str_array(d, "call_stack")
	c.generation = MsgCodec.get_int(d, "generation")
	return Result.success(c)
