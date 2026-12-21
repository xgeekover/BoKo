extends GdUnitTestSuite
## (P7-O3 — BUG-0064 그림 몫 회귀) 창 모드 suite(W1 — `tests/ui/`, `tools/ci/run_ci.sh --windowed`가 실제 창으로 돌린다): GAME_DESIGN 7.6절 꾸미기 규칙 ②
## "몸 색은 **실제 화면에서** 타일과 갈라져 보여야 한다"를 **80칸** 모두에서 잰다 — 출시 네 월드 × (허브 · 첫 스테이지 퍼즐) × 몸 색 카탈로그 전부(5) ×
## 창 둘(Compact 1280×720 · Regular 1920×1080). 칸마다 ⓐ 가장자리 ΔE00 10번째 백분위 ≥ 13 그리고 ⓑ 영역 ΔE00(몸 ↔ 둘레 고리 바닥) ≥ 12, INVALID 0.
## 재는 길 = 측정 기록(`docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` 6절 — 규칙 ②의 근거)과 **같은 도구 · 같은 대본**: 대본 `p6_boko`(p6_plans —
## 메인 → 월드맵 → 월드마다 허브 · 첫 스테이지 퍼즐, 실제 GUI 누름) + 걸음 `boko_sep`(boko_sep.gd — 색마다 바꿔 입힘 → 카메라 멈춤 → 같은 카메라 세 장 →
## 숫자). 숫자는 도구 기록(events.jsonl의 `boko_sep` 사건)에서 읽는다 — 이 suite가 숫자를 따로 계산하지 않는다.
## **칸마다 세 번 재고 중앙값으로 판정**(CAPTURES — 자리마다 `boko_sep` 걸음을 세 번): 퍼즐 칸의 가장자리 p10은 같은 색이어도 한 번 찍을 때마다 ±3쯤 흔들린다
## (P7-O3 창 실측 — 기본 산호색도 우주 퍼즐 Regular 12.1~16.0, 몸 밖 화소 · 숨쉬기 자세 차). 기록(P6-M)은 한 번 찍기였다 — 이 판정 방법은 Queen 결정 대기(메모 5절 Q-O3-1).
## 시작 저장 = 모든 월드를 ★3으로 끝낸 저장(도구 `--save=worlds_done:all`과 같은 데이터 — p4_main.worlds_done_data, 모듈 루트에서 읽음 · 고정 월드 목록 없음).
## 후보 몸 색을 재 보려면 `core/data/progression/cosmetics.json`의 그 색만 바꾼 작업 트리에서 이 suite(또는 `run_p4_flow.sh --plan p6_boko`)를 돌린다
## (메모 PHASE7_NOTES_O3 5절 — 값은 창 실측으로만 고른다).
## 기록 = `build/evidence/P7/boko_sep/<UTC>/<창>/`(git 무시 — events.jsonl · 가면 겹친 그림 shots/boko_*.png). 표준 출력 `BOKO_SEP_CELL …` 줄 · 마지막 `BOKO_SEP_RULE2 …`.
## 화면이 꼭 그 크기라 창이 그 크기로 안 열리면(1920×1080 화면 하나뿐일 때의 1920×1080 — 메뉴 막대 · 제목 줄 · 독 때문에 macOS가 줄인다) 화면 전체로 연다
## (그림 크기 = 같은 1920×1080 — meta.json `fullscreen`). `boko_sep`을 잴 때마다 크기를 다시 확인 · 맞춘다(_fit). 잴 때나 끝에 크기가 다르면
## 그 창은 실패로 알린다(meta.json `unfit` — 더 작은 화면이면 더 큰 화면에서 다시).
## 창 그리기 지킴이(tests/support/window_draw_guard.gd): 그릴 수 없으면(잠긴 화면 · 최소화) "창 실행 대기"로 바로 실패(D-069).
## **실물**: 셸 전부(main.tscn · App.boot · SceneManager · UIManager · 화면) · 실제 네 월드 모듈 · Core 카탈로그 cosmetics.json · ProceduralRig.apply_cosmetics ·
## 실제 창 · gl_compatibility 렌더러. **대역**: TestServices(FakePlatform · InMemorySaveStorage — 저장 견본 · MemoryLogSink). 시계 = SystemClock(W1 창 시험과 같음).

const P4Shell := preload("res://tests/support/p4_shell.gd")
const P4Flow := preload("res://tools/development/auto_playcheck/p4_flow.gd")
const P4Main := preload("res://tools/development/auto_playcheck/p4_main.gd")
const P4Worlds := preload("res://tools/development/auto_playcheck/p4_worlds.gd")
const P6Plans := preload("res://tools/development/auto_playcheck/p6_plans.gd")
const BokoSep := preload("res://tools/development/auto_playcheck/boko_sep.gd")
const PLAN: String = "p6_boko"
const OUT_DIR: String = "res://build/evidence/P7/boko_sep"
const WINDOWS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]
const EDGE_P10_MIN: float = 13.0         # GAME_DESIGN 7.6 규칙 ② ⓐ
const REGION_MIN: float = 12.0           # GAME_DESIGN 7.6 규칙 ② ⓑ
const WHERE: Array[String] = ["hub", "puzzle"]
const CAPTURES: int = 3                  # 자리마다 잰 번수 — 칸 판정 = 중앙값(머리 주석)

var _p: P4Shell = null
var _draw: String = ""
var _size0: Vector2i = Vector2i.ZERO
var _pos0: Vector2i = Vector2i.ZERO
var _full: bool = false


func before_test() -> void:
	_draw = await WindowDrawGuard.restore(get_tree())
	_size0 = DisplayServer.window_get_size()
	_pos0 = DisplayServer.window_get_position()


func after_test() -> void:
	if _p != null:
		await _p.close()
		_p = null
	if DisplayServer.get_name() != "headless" and _size0 != Vector2i.ZERO:
		if _full:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			# (Queen D-161) macOS 화면 전체 → 창 모드 공간 전환이 끝나 다시 그릴 수 있을 때까지(60프레임 + 최대 5 s) — 다음 suite가 전환 중에 시작하지 않게
			var t0: int = Time.get_ticks_msec()
			for i: int in range(60):
				await get_tree().process_frame
			while not DisplayServer.window_can_draw() and Time.get_ticks_msec() - t0 < 5000:
				await get_tree().process_frame
			_full = false
		DisplayServer.window_set_size(_size0)
		DisplayServer.window_set_position(_pos0)
	assert_bool(get_tree().paused).is_false()


## 창 하나에서 대본 끝까지(boko_sep 걸음은 CAPTURES번) → {"ok", "findings", "steps", "rows"(boko_sep 사건), "window", "drawn", "errors", "worlds", "fullscreen", "unfit"}
func _run(want: Vector2i, out_root: String) -> Dictionary:
	var fits: bool = await _fit(want, false)
	var full: bool = not fits and DisplayServer.screen_get_size() == want   # 화면이 꼭 그 크기 — 머리 주석
	if full:
		_full = true
		await _fit(want, true)
	var ws: Array[Dictionary] = P4Worlds.worlds()
	var data: SaveData = P4Main.worlds_done_data(int(Time.get_unix_time_from_system()), ws.size())
	_p = P4Shell.new()
	await _p.open(self, {"clock": SystemClock.new()}, [P4Shell.W1_ROOT], JSON.stringify(data.to_dict(), "  "))
	var out: String = out_root.path_join("%dx%d" % [want.x, want.y])
	var flow := P4Flow.new()
	flow.main = _p.sh.main
	flow.tree = get_tree()
	assert_bool(flow.rec.open(out)).override_failure_message("cannot open " + out).is_true()
	var steps: Array = P6Plans.plan(PLAN)
	flow.rec.event({"type": "start", "plan": PLAN, "steps": steps.size(), "window": [want.x, want.y]})
	var ok: bool = true
	var unfit: PackedStringArray = PackedStringArray()   # 잴 때 창 크기를 못 맞춘 걸음
	for s: Variant in steps:
		var step: Dictionary = s
		var sep: bool = String(step.get("do", "")) == "boko_sep"
		for k: int in range(CAPTURES if sep else 1):
			if sep and not await _fit(want, full):
				unfit.append("%s#%d %s" % [String(step.get("id", "")), k, str(DisplayServer.window_get_size())])
			ok = await flow.run_plan([step])
			if not ok:
				break
		if not ok:
			break
	var got: Vector2i = DisplayServer.window_get_size()
	var drawn: Vector2i = get_viewport().get_texture().get_size()
	var meta: Dictionary = flow.meta()
	meta["plan"] = PLAN
	meta["ok"] = ok
	meta["window_want"] = [want.x, want.y]
	meta["window_got"] = [got.x, got.y]
	meta["viewport_px"] = [drawn.x, drawn.y]
	meta["fullscreen"] = full
	meta["unfit"] = Array(unfit)
	flow.rec.write_json("meta.json", meta)
	flow.rec.close()
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	return {"ok": ok, "findings": flow.findings.duplicate(), "steps": "%d/%d" % [flow.steps_done, steps.size() + (CAPTURES - 1) * _sep_steps(steps)],
		"rows": _rows(out.path_join("events.jsonl")), "window": got, "drawn": drawn, "errors": errs, "worlds": ws.size(),
		"fullscreen": full, "unfit": unfit}


## 창을 want 크기로 — 맞으면 true. full = 화면 전체(머리 주석). macOS가 실행 중에 창을 줄이는 일이 있어 잴 때마다 부른다(크기가 맞으면 아무것도 안 함).
func _fit(want: Vector2i, full: bool) -> bool:
	for t: int in range(5):
		if _size_is(want):
			return true
		if full:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_size(want)
		for i: int in range(30 if full else 20):
			await get_tree().process_frame
	return _size_is(want)


func _size_is(want: Vector2i) -> bool:
	return DisplayServer.window_get_size() == want and Vector2i(get_viewport().get_texture().get_size()) == want


static func _rows(events: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var f: FileAccess = FileAccess.open(events, FileAccess.READ)
	if f == null:
		return out
	while not f.eof_reached():
		var line: String = f.get_line()
		if line.is_empty():
			continue
		var ev: Variant = JSON.parse_string(line)
		if ev is Dictionary and String((ev as Dictionary).get("type", "")) == "boko_sep":
			out.append(ev as Dictionary)
	return out


static func _sep_steps(steps: Array) -> int:
	var n: int = 0
	for s: Variant in steps:
		if String((s as Dictionary).get("do", "")) == "boko_sep":
			n += 1
	return n


static func _median(xs: Array[float]) -> float:
	if xs.is_empty():
		return 0.0
	var v: Array[float] = xs.duplicate()
	v.sort()
	return v[v.size() / 2] if v.size() % 2 == 1 else (v[v.size() / 2 - 1] + v[v.size() / 2]) * 0.5


## 사건들 → 칸(월드 · 자리 · 색)마다 {"rows", "de_p10", "region_de"(중앙값), "lo"(가장자리 최솟값), "hi"}
static func _cells(rows: Array) -> Dictionary:
	var out: Dictionary = {}
	for r: Variant in rows:
		var row: Dictionary = r as Dictionary
		var key: String = "%s %s %s" % [String(row.get("world", "")), String(row.get("where", "")), String(row.get("color", "")).get_slice("_", 2)]
		if not out.has(key):
			out[key] = {"rows": []}
		((out[key] as Dictionary)["rows"] as Array).append(row)
	for key2: Variant in out.keys():
		var c: Dictionary = out[key2]
		var e: Array[float] = []
		var g: Array[float] = []
		for row2: Variant in (c["rows"] as Array):
			e.append(float((row2 as Dictionary).get("de_p10", 0.0)))
			g.append(float((row2 as Dictionary).get("region_de", 0.0)))
		c["de_p10"] = _median(e)
		c["region_de"] = _median(g)
		c["lo"] = e.min()
		c["hi"] = e.max()
	return out


## 칸 하나의 문제(없으면 "") — 판정 못 함 · INVALID(세 번 중 하나라도) · 규칙 ② ⓐ · ⓑ(중앙값)
static func _cell_problem(c: Dictionary) -> String:
	for r: Variant in (c["rows"] as Array):
		var row: Dictionary = r as Dictionary
		if not bool(row.get("judged", false)):
			return "not judged (%s)" % String(row.get("note", "no picture"))
		var why: Array = row.get("invalid", []) as Array
		if not why.is_empty():
			return "INVALID %s" % ",".join(PackedStringArray(why))
	if (c["rows"] as Array).size() != CAPTURES:
		return "%d captures (want %d)" % [(c["rows"] as Array).size(), CAPTURES]
	var bad: PackedStringArray = PackedStringArray()
	if float(c["de_p10"]) < EDGE_P10_MIN:
		bad.append("edge dE00 p10 median %.1f < %.0f" % [float(c["de_p10"]), EDGE_P10_MIN])
	if float(c["region_de"]) < REGION_MIN:
		bad.append("region dE00 median %.1f < %.0f" % [float(c["region_de"]), REGION_MIN])
	return " · ".join(bad)


## @test-id BUG-0064
## 규칙 ②(GAME_DESIGN 7.6 v0.4.14 — Queen D-122 Q-6M-1)를 80칸 모두 실측으로: 네 월드 × 허브 · 첫 퍼즐 × 몸 색 5 × 창 둘 — INVALID 0 ·
## 가장자리 ΔE00 p10 ≥ 13 · 영역 ΔE00 ≥ 12(칸마다 세 번 잰 중앙값). 기록(P6-M) 때 못 넘은 4칸 = 공장 허브 라벤더(Compact · Regular — 영역) · 숲 퍼즐 바다 Compact(영역) ·
## 숲 퍼즐 라벤더 Regular(가장자리 p10). 고치기 전 색(라벤더 #B69CFF · 바다 #4D8BFF)으로 이 시험 = 76/80(P7-O3 창 실측 — 공장 허브 라벤더 영역 8.0 · 6.8,
## 숲 퍼즐 바다 Compact 영역 9.9, 우주 퍼즐 바다 Regular 가장자리 10.5). 고친 색(라벤더 #A7B1FE · 바다 #0096D6)으로 80/80(두 번 — 메모 5절).
## 이 시험이 80/80일 때만 BUG-0064 그림 몫이 끝난다.
func test_body_colors_separate_from_the_floor_in_all_80_cells(timeout: int = 1800000) -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	assert_bool(DisplayServer.get_name() != "headless").override_failure_message("needs a real window (W1)").is_true()
	var colors: int = BokoSep.body_colors().size()
	var out_root: String = ProjectSettings.globalize_path(OUT_DIR).path_join(Time.get_datetime_string_from_system(true).replace(":", ""))
	var problems: PackedStringArray = PackedStringArray()
	var cells: int = 0
	var passed: int = 0
	for want: Vector2i in WINDOWS:
		var res: Dictionary = await _run(want, out_root)
		var tag: String = "%dx%d" % [want.x, want.y]
		var got: Vector2i = res["window"]
		var drawn: Vector2i = res["drawn"]
		print("BOKO_SEP_WINDOW want=%s got=%dx%d viewport=%dx%d fullscreen=%s unfit=%d ok=%s steps=%s rows=%d findings=%d" % [tag, got.x, got.y, drawn.x, drawn.y,
				str(res["fullscreen"]), (res["unfit"] as PackedStringArray).size(), str(res["ok"]), res["steps"], (res["rows"] as Array).size(),
				(res["findings"] as Array).size()])
		# 규칙 ②의 창 조건 — 그 크기로 못 열면 그 창의 칸은 조건 밖이다(실패로 알린다 — 더 큰 화면에서 다시)
		assert_array(Array(res["unfit"] as PackedStringArray)).override_failure_message("%s window not %s while measuring: %s" % [tag, tag, str(res["unfit"])]).is_empty()
		assert_bool(got == want and drawn == want).override_failure_message("%s window opened as %dx%d (viewport %dx%d) — the screen is too small for the rule 2 window; run on a larger screen" \
				% [tag, got.x, got.y, drawn.x, drawn.y]).is_true()
		assert_bool(bool(res["ok"])).override_failure_message("%s plan stopped at %s: %s" % [tag, res["steps"], str(res["findings"])]).is_true()
		assert_array(res["errors"] as Array).override_failure_message("%s BokoLog ERROR: %s" % [tag, str(res["errors"])]).is_empty()
		var rows: Array = res["rows"] as Array
		assert_int(rows.size()).override_failure_message("%s captures" % tag).is_equal(int(res["worlds"]) * WHERE.size() * colors * CAPTURES)
		var by_cell: Dictionary = _cells(rows)
		assert_int(by_cell.size()).override_failure_message("%s cells measured" % tag).is_equal(int(res["worlds"]) * WHERE.size() * colors)
		for key: Variant in by_cell.keys():
			var c: Dictionary = by_cell[key]
			cells += 1
			var cell: String = "%s %s" % [tag, String(key)]
			var problem: String = _cell_problem(c)
			var first: Dictionary = (c["rows"] as Array)[0] as Dictionary
			print("BOKO_SEP_CELL %s de_p10=%.1f (%.1f~%.1f) region_de=%.1f body_px=%d pairs=%d %s" % [cell, float(c["de_p10"]), float(c["lo"]),
					float(c["hi"]), float(c["region_de"]), int(first.get("body_px", 0)), int(first.get("pairs", 0)), "PASS" if problem.is_empty() else "FAIL " + problem])
			if problem.is_empty():
				passed += 1
			else:
				problems.append("%s: %s" % [cell, problem])
	print("BOKO_SEP_RULE2 cells=%d pass=%d fail=%d out=%s" % [cells, passed, problems.size(), out_root.get_file()])
	assert_int(cells).is_equal(WINDOWS.size() * P4Worlds.worlds().size() * WHERE.size() * colors)
	assert_array(Array(problems)).override_failure_message("rule 2 fails in %d of %d cells:\n%s" % [problems.size(), cells, "\n".join(problems)]) \
			.is_empty()
