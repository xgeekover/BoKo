# expect: ok
extends NpcDialogueHook

var _seen: Array[String] = []


func on_line(dialogue: DialogueFacade, line_index: int, line_key: String) -> void:
	var lines: Array = ["a", "b"]
	lines.append(line_key)
	var table: Dictionary = {"happy": 1, "calm": 2}
	if table.has("happy") and lines.size() > 1 and not _seen.has(line_key):
		_seen.append(line_key)
		dialogue.set_emote(&"lumi", &"happy")
	var lowered: String = line_key.to_lower()
	var key: String = lowered.strip_edges() if line_index > 9 else line_key
	if key.begins_with("hook_demo.") and key.length() < 80:
		dialogue.focus_camera(&"lumi")
	var parts: PackedStringArray = key.split(".")
	if len(parts) > 2 and table.get("calm", 0) == 2:
		dialogue.play_actor_state(&"lumi", &"talk")
	lines[0] = "first"
	table["calm"] = 3


func on_dialogue_finished(_dialogue: DialogueFacade) -> void:
	_seen.clear()
