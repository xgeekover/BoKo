extends SceneTree
## W2 기준 그림 비교(P4-D — PLAN 부록 C E-7 · UI_UX_SPEC §11.2 "해상도 스크린샷 비교"). 자립 스크립트(class_name 없음 — headless로 돈다).
##   godot --headless --path . --script res://tools/development/ui_baseline.gd -- --shots=<ui_w2.sh out> [--baseline=<기준 폴더>]
##       [--sizes="1280x720 1920x1080 2560x1080 1920x1200"]
## 입력: <shots>/<W>x<H>/<화면>_<언어>.png + stdout.log(ui_tour `UI_TOUR W2 WAITING|MISSING` · `UI_TOUR RESULT` · `exit=`).
## 판정(그림마다): 기준 <baseline>/<W>x<H>/<이름>.png가 없으면 **후보**(<shots>/candidates/<W>x<H>/에 복사 — "사람 확인 대기": 사람이 보고 기준으로
##   넣는다) · 크기가 다르면 review(size) · 채널 차이 > DIFF_CHANNEL인 픽셀 비율 > DIFF_SHARE면 **사람 확인 요청**(review) · 아니면 same.
##   그림 차이는 **자동 실패가 아니다**(의도한 디자인 변경과 구분 — 사람이 본다). FAIL = 앱 실행 실패(결과 줄 없음·exit≠0) · 찍어야 할 그림 없음
##   (MISSING 또는 파일 없음) · 창이 목표 크기가 아님(그 해상도를 못 잼 — 큰 모니터에서).
## 기대 그림 = 대표 화면 6 × 언어 2(UI_UX_SPEC §11.2) − ui_tour가 WAITING(화면 표에 아직 없음)이라 적은 화면.
## (P7-T2 — 사용자 D-158 · Queen D-160) **건너뜀(창 조건)**: `--screen=<W>x<H>`(모니터의 쓸 수 있는 영역 — ui_w2.sh가 macOS NSScreen visibleFrame으로 줌)가 있고
##   그 해상도 창이 그 안에 들어가지 않으며(가로 > W 또는 세로 > H − 제목 막대 40 — UX-A03 window_condition과 같은 규칙) 실제로 찍힌 그림이 목표보다
##   작으면(창 관리자가 줄임 → 예전 size_mismatch) 그 해상도는 실패가 아니라 **건너뜀** — 까닭을 `W2_SKIP <W>x<H> reason=…` 줄 · 보고 skipped에 남기고
##   통과로 세지 않는다(결과 `PASS_WITH_SKIPS`). 들어가는 해상도(예 1280×720)의 크기 다름 · 앱 실패 · 그림 빠짐은 예전 그대로 FAIL. 모든 해상도를 건너뛰면 FAIL
##   (잴 것이 없음 — 공허 통과 막기). `--screen`이 없으면(모름 — macOS 밖) 건너뜀 없음 = 예전 그대로.
## 출력: <shots>/w2_report.json · w2_report.md, 마지막 줄 `W2_RESULT: PASS|PASS_WITH_SKIPS|FAIL shots=<n> expected=<m> review=<k> candidates=<c> waiting=<…>
##   missing=<…> judged=<건너뛰지 않은 그림 수> skipped=<해상도,…|none>` → 종료 코드 0(PASS · PASS_WITH_SKIPS) | 1.

const SCREENS: PackedStringArray = ["main_menu", "world_map", "puzzle_ready", "puzzle_failed", "reward", "settings"]
const LOCALES: PackedStringArray = ["ko", "en"]
const DEFAULT_SIZES: String = "1280x720 1920x1080 2560x1080 1920x1200"
const DIFF_CHANNEL: int = 16          # 채널 차이 문턱(UI_UX_SPEC §11.2)
const DIFF_SHARE: float = 0.005       # 0.5 %
const TITLE_BAR: int = 40             # (P7-T2) 창 제목 막대 몫 — tests/ui/test_puzzle_layout_windowed.gd TITLE_BAR와 같은 값


func _initialize() -> void:
	var args: Dictionary = {"shots": "", "baseline": "res://tests/baselines/ui", "sizes": DEFAULT_SIZES, "screen": ""}
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			args[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var shots: String = String(args["shots"])
	if shots == "":
		print("W2_RESULT: FAIL shots=0 expected=0 review=0 candidates=0 waiting=none missing=no_shots_dir")
		quit(2)
		return
	var report: Dictionary = judge(shots, String(args["baseline"]), String(args["sizes"]).split(" ", false), parse_size(String(args["screen"])))
	write_report(shots, report)
	for s: Variant in (report["skipped"] as Array):
		print("W2_SKIP %s got=%s reason=%s" % [String((s as Dictionary)["size"]), String((s as Dictionary)["got"]), String((s as Dictionary)["reason"])])
	print(result_line(report))
	quit(0 if String(report["verdict"]) != "FAIL" else 1)


## "<W>x<H>" → Vector2i(못 읽으면 ZERO = 모름)
static func parse_size(text: String) -> Vector2i:
	var p := text.strip_edges().split("x")
	if p.size() != 2 or not p[0].is_valid_int() or not p[1].is_valid_int():
		return Vector2i.ZERO
	return Vector2i(int(p[0]), int(p[1]))


## (P7-T2 — D-160) 해상도 창이 쓸 수 있는 영역 screen 안에 들어가는가(screen = ZERO면 모름 → 참 = 건너뜀 없음)
static func holds(want: Vector2i, screen: Vector2i) -> bool:
	if screen == Vector2i.ZERO:
		return true
	return want.x <= screen.x and want.y <= screen.y - TITLE_BAR


## 비교 전체 → 보고 사전. screen = 쓸 수 있는 영역(ZERO = 모름 — 건너뜀 없음, 예전 그대로)
static func judge(shots: String, baseline: String, sizes: PackedStringArray, screen: Vector2i = Vector2i.ZERO) -> Dictionary:
	var rows: Array = []
	var missing := PackedStringArray()
	var waiting := PackedStringArray()
	var problems := PackedStringArray()
	var skipped: Array = []
	for size: String in sizes:
		var size_rows: Array = []                     # (P7-T2) 이 해상도의 크기 다름 줄 · 문제(건너뜀이면 문제로 넣지 않는다)
		var size_problems := PackedStringArray()
		var dir: String = shots.path_join(size)
		var tour_log: String = FileAccess.get_file_as_string(dir.path_join("stdout.log"))
		var run: Dictionary = parse_tour_log(tour_log)
		if not bool(run["finished"]):
			problems.append("%s: the app did not finish the tour (exit %s, result line %s)" % [size, str(run["exit"]),
					"yes" if bool(run["has_result"]) else "no"])
		for w: String in (run["waiting"] as PackedStringArray):
			if not waiting.has(w):
				waiting.append(w)
		var want := Vector2i(int(size.get_slice("x", 0)), int(size.get_slice("x", 1)))
		for scr: String in SCREENS:
			if (run["waiting"] as PackedStringArray).has(scr):
				continue
			for loc: String in LOCALES:
				var name: String = "%s_%s" % [scr, loc]
				var path: String = dir.path_join(name + ".png")
				if not FileAccess.file_exists(path):
					missing.append("%s/%s" % [size, name])
					continue
				var img := Image.load_from_file(path)
				var row: Dictionary = {"size": size, "name": name, "file": "%s/%s.png" % [size, name]}
				if img == null or img.is_empty():
					missing.append("%s/%s(unreadable)" % [size, name])
					continue
				if img.get_size() != want:
					row["status"] = "size_mismatch"
					row["got"] = "%dx%d" % [img.get_width(), img.get_height()]
					size_problems.append("%s/%s: window was %dx%d, not %s" % [size, name, img.get_width(), img.get_height(), size])
					rows.append(row)
					size_rows.append(row)
					continue
				var base_path: String = baseline.path_join(size).path_join(name + ".png")
				if not FileAccess.file_exists(base_path):
					var cand: String = shots.path_join("candidates").path_join(size)
					DirAccess.make_dir_recursive_absolute(cand)
					img.save_png(cand.path_join(name + ".png"))
					row["status"] = "candidate"
					rows.append(row)
					continue
				var base := Image.load_from_file(base_path)
				var share: float = diff_share(img, base)
				row["diff_share"] = snappedf(share, 0.00001)
				row["status"] = "review" if share < 0.0 or share > DIFF_SHARE else "same"
				rows.append(row)
		# (P7-T2 — D-160) 건너뜀(창 조건): 이 해상도가 쓸 수 있는 영역에 안 들어가고, 크기 다른 그림이 모두 목표보다 작다(창 관리자가 줄임)
		var shrunk: bool = not size_rows.is_empty()
		for r: Variant in size_rows:
			var got := parse_size(String((r as Dictionary)["got"]))
			if got.x > want.x or got.y > want.y:
				shrunk = false
		if shrunk and not holds(want, screen):
			var got0: String = String((size_rows[0] as Dictionary)["got"])
			for r: Variant in size_rows:
				var d: Dictionary = r                 # 같은 사전(참조) — rows의 그 줄도 바뀐다
				d["status"] = "skipped_window"
			skipped.append({"size": size, "got": got0, "reason": ("window %s does not fit the usable screen %dx%d (title bar %d) — the window manager shrank it to %s; "
					+ "not judged, not a pass (창 조건 — 건너뜀, D-160)") % [size, screen.x, screen.y, TITLE_BAR, got0]})
		else:
			problems.append_array(size_problems)
	if not skipped.is_empty() and skipped.size() == sizes.size():
		problems.append("every W2 size was skipped (window condition) — nothing was judged on this monitor")
	var review: int = rows.filter(func(r: Variant) -> bool: return String((r as Dictionary)["status"]) == "review").size()
	var candidates: int = rows.filter(func(r: Variant) -> bool: return String((r as Dictionary)["status"]) == "candidate").size()
	var verdict: String = "FAIL" if not (missing.is_empty() and problems.is_empty()) else ("PASS_WITH_SKIPS" if not skipped.is_empty() else "PASS")
	return {"format": "boko.w2_report", "baseline": baseline, "sizes": Array(sizes), "rows": rows, "missing": Array(missing),
		"waiting": Array(waiting), "problems": Array(problems), "review": review, "candidates": candidates,
		"skipped": skipped, "screen": "%dx%d" % [screen.x, screen.y] if screen != Vector2i.ZERO else "unknown",
		"expected": (SCREENS.size() - waiting.size()) * LOCALES.size() * sizes.size(), "verdict": verdict,
		"human": "그림 차이(review)·후보(candidate) = 사람 확인 요청/대기 — 자동 실패 아님(UI_UX_SPEC §11.2)"}


## ui_tour 표준 출력 → {finished, has_result, exit, waiting}
static func parse_tour_log(tour_log: String) -> Dictionary:
	var waiting := PackedStringArray()
	var has_result: bool = false
	var exit_code: int = -1
	for line: String in tour_log.split("\n"):
		if line.begins_with("UI_TOUR W2 WAITING "):
			waiting.append(line.get_slice(" ", 3))
		elif line.begins_with("UI_TOUR RESULT:"):
			has_result = true
		elif line.begins_with("exit="):
			exit_code = int(line.substr(5))
	return {"finished": has_result and exit_code == 0, "has_result": has_result, "exit": exit_code, "waiting": waiting}


## 채널 차이 > DIFF_CHANNEL인 픽셀 비율(0~1). 크기가 다르면 −1
static func diff_share(a: Image, b: Image) -> float:
	if a == null or b == null or a.get_size() != b.get_size():
		return -1.0
	var x: Image = a.duplicate() as Image
	var y: Image = b.duplicate() as Image
	if x.get_format() != Image.FORMAT_RGB8:
		x.convert(Image.FORMAT_RGB8)
	if y.get_format() != Image.FORMAT_RGB8:
		y.convert(Image.FORMAT_RGB8)
	var da: PackedByteArray = x.get_data()
	var db: PackedByteArray = y.get_data()
	if da == db:
		return 0.0
	var n: int = da.size() / 3
	var over: int = 0
	var i: int = 0
	while i < da.size():
		if absi(da[i] - db[i]) > DIFF_CHANNEL or absi(da[i + 1] - db[i + 1]) > DIFF_CHANNEL or absi(da[i + 2] - db[i + 2]) > DIFF_CHANNEL:
			over += 1
		i += 3
	return float(over) / float(maxi(1, n))


static func result_line(r: Dictionary) -> String:
	var shots: int = (r["rows"] as Array).size()
	var sk := PackedStringArray()
	for s: Variant in (r.get("skipped", []) as Array):
		sk.append(String((s as Dictionary)["size"]))
	var judged: int = (r["rows"] as Array).filter(func(x: Variant) -> bool: return String((x as Dictionary)["status"]) != "skipped_window").size()
	return "W2_RESULT: %s shots=%d expected=%d review=%d candidates=%d waiting=%s missing=%s judged=%d skipped=%s" % [r["verdict"], shots, int(r["expected"]),
			int(r["review"]), int(r["candidates"]), ",".join(PackedStringArray(r["waiting"] as Array)) if not (r["waiting"] as Array).is_empty() else "none",
			",".join(PackedStringArray(r["missing"] as Array)) if not (r["missing"] as Array).is_empty() else "none", judged,
			",".join(sk) if not sk.is_empty() else "none"]


static func write_report(shots: String, r: Dictionary) -> void:
	var f := FileAccess.open(shots.path_join("w2_report.json"), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(r, " ", false))
		f.close()
	var md := PackedStringArray(["# W2 화면 순회 · 기준 그림 비교", "", "- 판정: **%s** · 그림 %d / 기대 %d · 사람 확인 요청 %d · 후보(사람 확인 대기) %d" % [
			r["verdict"], (r["rows"] as Array).size(), int(r["expected"]), int(r["review"]), int(r["candidates"])],
			"- 화면 표에 아직 없음(기다림): %s" % (", ".join(PackedStringArray(r["waiting"] as Array)) if not (r["waiting"] as Array).is_empty() else "없음"),
			"- 못 찍음: %s" % (", ".join(PackedStringArray(r["missing"] as Array)) if not (r["missing"] as Array).is_empty() else "없음"),
			"- 쓸 수 있는 화면: %s · 건너뜀(창 조건 — 통과 아님, D-160): %d" % [String(r.get("screen", "unknown")), (r.get("skipped", []) as Array).size()], "",
			"| 해상도 | 그림 | 상태 | 차이 비율 |", "|---|---|---|---|"])
	for row: Variant in (r["rows"] as Array):
		var d: Dictionary = row
		md.append("| %s | %s | %s | %s |" % [d["size"], d["name"], d["status"], str(d.get("diff_share", "—"))])
	for p: Variant in (r["problems"] as Array):
		md.append("- 문제: %s" % String(p))
	for s: Variant in (r.get("skipped", []) as Array):
		md.append("- 건너뜀: %s — %s" % [String((s as Dictionary)["size"]), String((s as Dictionary)["reason"])])
	var g := FileAccess.open(shots.path_join("w2_report.md"), FileAccess.WRITE)
	if g != null:
		g.store_string("\n".join(md) + "\n")
		g.close()
