extends Node
## [자동 대리 점검 — class_name 없음] 실행 하나를 맡는 노드(playcheck_main.gd가 셸 Main 옆에 붙인다 — process_mode ALWAYS).
## 사용자 인수(`--` 뒤):
##   --mode=fps|scripts|bot|mutation|audio|audio_mutation  (기본 scripts)
##   --out=<절대 폴더>  기록 폴더(필수 — 런처가 build/evidence/P2/auto/<run>/<mode>/를 준다)
##   --seed=<정수>      봇 씨앗(기본 1) · --minutes=<게임 분>(봇, 기본 10) · --rows=02-1,02-3…(대본 일부만 — 기본 전부)
## 끝: meta.json을 쓰고 표준 출력 마지막 줄 `AUTO_PLAYCHECK RESULT: DONE|FAILED mode=<m> ticks=<n> shots=<k>` → 종료 코드 0 | 1.

const PcCore = preload("res://tools/development/auto_playcheck/pc_core.gd")
const PcScripts = preload("res://tools/development/auto_playcheck/pc_scripts.gd")
const PcBot = preload("res://tools/development/auto_playcheck/pc_bot.gd")
const PcMutations = preload("res://tools/development/auto_playcheck/pc_mutations.gd")
const PcAudio = preload("res://tools/development/auto_playcheck/pc_audio.gd")

var core := PcCore.new()
var _args: Dictionary = {}
var _main: Node = null


func configure(game_main: Node, user_args: PackedStringArray) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_main = game_main
	_args = parse_args(user_args)
	core.host = self
	core.main = game_main
	var logged: Dictionary = _args.duplicate()
	logged["out"] = String(_args.get("out", "")).get_file()     # 기록에는 폴더 이름만(절대 경로 = 개인 정보)
	core.args = logged
	if is_inside_tree():
		_ready()


## SceneTree._initialize 안에서는 루트가 아직 트리에 들어가기 전이다 — 트리에 들어온 뒤 시작한다
func _ready() -> void:
	if core.tree != null or core.main == null:
		return
	core.tree = get_tree()
	_run.call_deferred()


static func parse_args(user_args: PackedStringArray) -> Dictionary:
	var out: Dictionary = {"mode": "scripts", "seed": "1", "minutes": "10", "rows": "", "out": ""}
	for a: String in user_args:
		if a.begins_with("--") and a.contains("="):
			var k: String = a.substr(2, a.find("=") - 2)
			out[k] = a.substr(a.find("=") + 1)
	return out


func _run() -> void:
	var out_dir: String = String(_args.get("out", ""))
	var mode: String = String(_args.get("mode", "scripts"))
	if out_dir == "" or not core.rec.open(out_dir):
		print("AUTO_PLAYCHECK RESULT: FAILED mode=%s reason=no_out_dir" % mode)
		get_tree().quit(2)
		return
	var started_ms: int = Time.get_ticks_msec()
	core.start()
	core.event({"type": "start", "mode": mode, "args": core.args})
	var audio := PcAudio.new()
	if mode == "audio" or mode == "audio_mutation":
		await audio.prelude(core, mode == "audio_mutation")
	var ok: bool = await core.enter_hub()
	var scripts := PcScripts.new()
	var bot := PcBot.new()
	var mutations := PcMutations.new()
	if ok:
		match mode:
			"fps":
				await scripts.fps_check_with(core)
			"scripts":
				await scripts.run(core, String(_args.get("rows", "")))
			"bot":
				await bot.run(core, int(_args.get("seed", "1")), float(_args.get("minutes", "10")))
			"mutation":
				await mutations.run(core)
			"audio", "audio_mutation":
				await audio.run(core)
			_:
				core.event({"type": "fatal", "reason": "unknown_mode", "mode": mode})
				ok = false
	core.input.release_all()
	core.event({"type": "end", "ok": ok, "wall_ms": Time.get_ticks_msec() - started_ms})
	var meta: Dictionary = core.meta()
	meta["wall_ms"] = Time.get_ticks_msec() - started_ms
	meta["ok"] = ok
	core.rec.write_json("meta.json", meta)
	core.sampling = false
	core.probe.teardown()
	core.rec.close()
	print("AUTO_PLAYCHECK RESULT: %s mode=%s ticks=%d shots=%d wall_ms=%d" % ["DONE" if ok else "FAILED", mode, core.tick,
			core.rec.shot_count, int(meta["wall_ms"])])
	get_tree().quit(0 if ok else 1)
