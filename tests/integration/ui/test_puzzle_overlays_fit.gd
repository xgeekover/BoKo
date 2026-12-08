extends GdUnitTestSuite
## (P4-R — 계획 ID 없음) 새 퍼즐 위 화면의 **headless 배치 판정**(UX-A01·A02·A03·A06 규칙을 그대로 — tools/development/ui_check.gd · 창 시험 clip_problems):
## 보상 화면(값이 많은 꼴 · 적은 꼴) · 미션 패널(offer · review) · 새 블록 카드(블록 둘 · 설명 하나 · 설명 붙은 여섯 — P4-FP) · 코치 말풍선(대상 있음) × 언어 ko·en·xx × 글자 크기 normal·large ×
## 창 Compact 1280×720 · Regular 1920×1080(UIManager.window_size_override — D-036 배율). 판정: 누를 것 ≥ 64×64(편집기 보조 48) · 사이 ≥ 12 · 겹침 0 ·
## 넘겨 볼 수 없는 곳에 다 가려진 누를 것 0 · 보이는 글·단추가 화면 안 · 글 넘침 0 · 주 행동 하나(코치 말풍선 = [다음] 하나).
## 그림(창) 판정은 P4-U가 화면 표에 올리면 UX-A03 창 시험(tests/ui)이 같은 규칙으로 본다 — 이 suite는 그 전에 잡는 headless 몫.
## 이 화면들은 UIManager 화면 표에 아직 없어(등록 = P4-U) 시험이 직접 씬을 만들어 OverlayRoot 높이의 CanvasLayer에 붙인다(셸 테마).
## **실물**: 셸(App.boot·UIManager 배율·테마 교체·글꼴·Core 카탈로그·의사 로케일 xx)·실제 W1 모듈·화면 넷. **대역**: TestServices.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]
const LANGS: Array[String] = ["ko", "en", "xx"]
const TEXT_SIZES: Array[String] = ["normal", "large"]
const S02: StringName = &"adventure_island.s02"
const S03: StringName = &"adventure_island.s03"

var _sh: ShellFixture = null
var _host: CanvasLayer = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	_host = CanvasLayer.new()
	_host.layer = 60
	add_child(_host)


func after_test() -> void:
	if is_instance_valid(_host):
		_host.queue_free()
	_sh.ui().window_size_override = Vector2i.ZERO
	_sh.ui().apply_text_size("normal")
	_sh.services.localization.set_locale("ko")
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## 화면 만들기: [이름, Callable() -> Control]
func _cases() -> Array:
	var big := RewardGrant.empty()
	big.coins = 135
	big.xp = 250
	big.xp_breakdown[&"persistence"] = 5
	big.unlocked[&"stages"] = [String(S03), "adventure_island.s04"]
	big.unlocked[&"missions"] = ["adventure_island.m02"]
	big.level_before = 2
	big.level_after = 3
	var r := StageResult.new()
	r.stage_id = S03
	r.success = true
	r.stars = 2
	r.blocks_used = 8
	r.commands_executed = 9
	r.attempt_index = 3
	var small := RewardGrant.empty()
	small.xp = 2
	var r3 := StageResult.new()
	r3.stage_id = S03
	r3.success = true
	r3.stars = 3
	r3.blocks_used = 6
	r3.commands_executed = 6
	r3.attempt_index = 1
	var offer: MissionOffer = _sh.services.missions.get_offer(&"adventure_island.npc_lumi")
	return [
		["reward_full", _scene.bind("res://presentation/menus/reward/reward_screen.tscn", {"stage_id": S03, "result": r, "grant": big})],
		["reward_small", _scene.bind("res://presentation/menus/reward/reward_screen.tscn", {"stage_id": S03, "result": r3, "grant": small})],
		["reward_empty_args", _scene.bind("res://presentation/menus/reward/reward_screen.tscn", {})],
		["mission_offer", _scene.bind("res://presentation/hud/mission_panel.tscn", {"offer": offer, "mode": &"offer", "stage_id": &""})],
		["mission_review", _scene.bind("res://presentation/hud/mission_panel.tscn", {"offer": null, "mode": &"review", "stage_id": S03})],
		["mission_empty_args", _scene.bind("res://presentation/hud/mission_panel.tscn", {})],
		["new_block_two", _scene.bind("res://presentation/editor/new_block_card.tscn", {"block_ids": ["turn_left", "turn_right"], "stage_id": S02})],
		["new_block_desc", _scene.bind("res://presentation/editor/new_block_card.tscn", {"block_id": "repeat_times", "stage_id": &"nomodule"})],
		# (P4-FP N-FP07) 처음 보는 블록이 여럿(견본 engine_lab s01 팔레트 6 — 스테이지 문장 없음 = 블록마다 설명): 「알았어!」가 화면 밖으로 밀리지 않는다
		["new_block_six", _scene.bind("res://presentation/editor/new_block_card.tscn", {"block_ids": ["move_forward", "turn_left", "turn_right",
				"jump", "wait", "interact"], "stage_id": &"nomodule"})],
		["coach_step", _coach],
	]


func _scene(path: String, args: Dictionary) -> Control:
	var node: Control = (load(path) as PackedScene).instantiate() as Control
	node.setup(_sh.services, args)
	return node


## 코치 말풍선: 화면 가운데 아래쪽 가짜 대상(64×64) 둘레 + [다음]
func _coach() -> Control:
	var root := Control.new()
	root.name = "CoachCase"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var target := Button.new()
	target.name = "Target"
	target.custom_minimum_size = Vector2(64.0, 64.0)
	target.position = Vector2(600.0, 560.0)
	target.size = Vector2(64.0, 64.0)
	root.add_child(target)
	var c := CoachOverlay.new()
	c.setup(_sh.services, {"stage_id": S03})
	root.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.set_meta(&"coach", c)
	root.set_meta(&"target", target)
	return root


func test_new_puzzle_overlays_fit_every_combination() -> void:
	var problems: Array = []
	var judged: Array[int] = [0]
	var ui: UIManager = _sh.ui()
	for win: Vector2i in SIZES:
		ui.window_size_override = win
		ui.recompute_scale()
		await _sh.frames(2)
		for text_size: String in TEXT_SIZES:
			ui.apply_text_size(text_size)
			for lang: String in LANGS:
				_sh.services.localization.set_locale(lang)
				await _sh.frames(1)
				for case: Array in _cases():
					var node: Control = (case[1] as Callable).call()
					node.theme = ui.get_theme()
					_host.add_child(node)
					if node.has_meta(&"coach"):
						var coach: CoachOverlay = node.get_meta(&"coach")
						coach.show_step("core.editor.coach.step_first", node.get_meta(&"target") as Control, true)
					if node is RewardScreen:
						(node as RewardScreen).finish_animation()
					await _sh.frames(2)
					var where: String = "%dx%d/%s/%s/%s" % [win.x, win.y, lang, text_size, String(case[0])]
					var view: Rect2 = node.get_viewport_rect()
					var root: Node = node.get_meta(&"coach") if node.has_meta(&"coach") else node
					var controls: Array[Control] = UiCheck.hit_controls(root)
					problems.append_array(Array(UiCheck.min_size_problems(controls, root, where)))
					problems.append_array(Array(UiCheck.spacing_problems(controls, root, where)))
					problems.append_array(Array(Windowed.clip_problems(root, view, where)))
					var primaries: int = UiCheck.primary_count(root)
					if primaries != 1:
						problems.append("%s: %d primary actions (want 1)" % [where, primaries])
					judged[0] += 1
					node.queue_free()
					await _sh.frames(1)
	print("OVERLAYS_FIT judged=%d" % judged[0])
	assert_int(judged[0]).is_equal(SIZES.size() * TEXT_SIZES.size() * LANGS.size() * 10)
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 40)))]).is_empty()
