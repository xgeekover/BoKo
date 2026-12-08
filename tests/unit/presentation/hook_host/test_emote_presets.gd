extends GdUnitTestSuite
## (P4-H — 계획 ID 없음) presets 이름 일치(Queen D-076 Q-S10): 대화 표정 코드 상수 DialogueBox.EMOTES = core/data/presentation/presets.json "emote"
## (WF-04의 8종 — DialogueFacade.set_emote가 받는 값). 그리고 파사드가 모르는 표정을 neutral로 바꾸고 거부(경고)하는지.
## **실물**: presets.json·PresentationPresets·DialogueBox·HookHost.facade_set_emote. 대역: MemoryLogSink.

const PRESETS: String = "res://core/data/presentation/presets.json"


func _presets() -> PresentationPresets:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(PRESETS))
	return PresentationPresets.from_dict(j.data).value


func test_dialogue_emote_constants_match_presets_json() -> void:
	var mine := PackedStringArray()
	for e: StringName in DialogueBox.EMOTES:
		mine.append(String(e))
	assert_array(mine).is_equal(_presets().names(&"emote"))


func test_unknown_emote_becomes_neutral_and_is_rejected() -> void:
	var sink := MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [sink]
	var services := AppServices.new()
	services.logger = BokoLog.new(sinks, BokoLog.Level.DEBUG)
	services.presets = _presets()
	var host: HookHost = auto_free(HookHost.new())
	host.setup(services, ModuleScriptLoader.new())
	var box: DialogueBox = auto_free((load("res://presentation/hud/dialogue_box.tscn") as PackedScene).instantiate() as DialogueBox)
	box.setup(null, {"npc_id": &"adventure_island.npc_lumi", "line_keys": PackedStringArray(["k.k.k"]), "mission_id": &""})
	host.set_dialogue_view(box)
	var session := HookSession.new()
	session.script_id = &"dlg"
	assert_bool(host.facade_set_emote(session, &"adventure_island.npc_lumi", &"happy")).is_true()
	assert_str(String(box.get_emote())).is_equal("happy")
	assert_bool(host.facade_set_emote(session, &"adventure_island.npc_lumi", &"angry")).is_false()
	assert_str(String(box.get_emote())).is_equal("neutral")
	assert_int(sink.consume(BokoLog.Level.WARN, &"module", &"HOOK_FACADE_REJECTED")).is_equal(1)
	box.set_emote(&"someone_else", &"sad")   # 다른 배우 = 무시
	assert_str(String(box.get_emote())).is_equal("neutral")
