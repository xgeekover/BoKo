extends GdUnitTestSuite
## (P4-R — 계획 ID 없음) 퍼즐 보드의 월드 표현(PHASE4_STEP3_BRIEF §3.3 "모듈 backdrop·테마 팔레트" · DATA_MODEL §8.2.1·§7.12):
## 팔레트 원본 = 월드 theme.palette 위에 스테이지 presentation.theme_override.palette를 칸별로 덮은 것(모르는 칸은 버림) · 둘 다 없으면 {}(Core 기본) ·
## 그 원본으로 만든 LowPolyPalette가 하늘·타일 색을 바꾼다. 실제 W1 값 대조는 test_coach_tutorial.gd(실제 셸 퍼즐).
## **실물**: PuzzleStage.theme_palette_of · LowPolyPalette · StageDefinition.from_dict · WorldDefinition·RegisteredWorld(값 객체). **대역**: BoardFixtures 견본 보드.

const ROWS: PackedStringArray = ["E→ . G"]


func _stage(presentation: Variant) -> StageDefinition:
	var d: Dictionary = BoardFixtures.stage_dict(ROWS, [{"type": "reach"}], {"stage_id": "lookw.s01"})
	if presentation != null:
		d["presentation"] = presentation
	var r: Result = StageDefinition.from_dict(d)
	assert_bool(r.ok).is_true()
	return r.value


func _world(palette: Dictionary) -> RegisteredWorld:
	var w := RegisteredWorld.new()
	w.module_id = &"lookw"
	w.world = WorldDefinition.new()
	w.world.theme = {"palette": palette, "tile_style": "grass"}
	return w


func test_world_palette_then_stage_override_per_role() -> void:
	var world: RegisteredWorld = _world({"sky_top": "#112233", "tile_top": "#445566"})
	var stage: StageDefinition = _stage({"camera_preset": "iso_default", "theme_override": {"palette": {"tile_top": "#ABCDEF", "bogus": "#000000"}}})
	var p: Dictionary = PuzzleStage.theme_palette_of(world, stage)
	assert_dict(p).is_equal({"sky_top": "#112233", "tile_top": "#ABCDEF"})
	var lp: LowPolyPalette = LowPolyPalette.from_theme(p)
	assert_str(lp.sky_top.to_html(false)).is_equal("112233")
	assert_str(lp.tile_top.to_html(false)).is_equal("abcdef")


func test_no_world_and_no_override_is_core_default() -> void:
	assert_dict(PuzzleStage.theme_palette_of(null, _stage(null))).is_empty()
	assert_dict(PuzzleStage.theme_palette_of(_world({}), _stage({"camera_preset": "iso_default"}))).is_empty()
	var core := LowPolyPalette.new()
	assert_str(LowPolyPalette.from_theme({}).sky_top.to_html()).is_equal(core.sky_top.to_html())
