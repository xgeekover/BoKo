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
## 출력: <shots>/w2_report.json · w2_report.md, 마지막 줄 `W2_RESULT: PASS|FAIL shots=<n> expected=<m> review=<k> candidates=<c> waiting=<…>
##   missing=<…>` → 종료 코드 0 | 1.

const SCREENS: PackedStringArray = ["main_menu", "world_map", "puzzle_ready", "puzzle_failed", "reward", "settings"]
const LOCALES: PackedStringArray = ["ko", "en"]
const DEFAULT_SIZES: String = "1280x720 1920x1080 2560x1080 1920x1200"
const DIFF_CHANNEL: int = 16          # 채널 차이 문턱(UI_UX_SPEC §11.2)
const DIFF_SHARE: float = 0.005       # 0.5 %


func _initialize() -> void:
	var args: Dictionary = {"shots": "", "baseline": "res://tests/baselines/ui", "sizes": DEFAULT_SIZES}
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			args[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var shots: String = String(args["shots"])
	if shots == "":
		print("W2_RESULT: FAIL shots=0 expected=0 review=0 candidates=0 waiting=none missing=no_shots_dir")
		quit(2)
		return
	var report: Dictionary = judge(shots, String(args["baseline"]), String(args["sizes"]).split(" ", false))
	write_report(shots, report)
	print(result_line(report))
	quit(0 if String(report["verdict"]) == "PASS" else 1)


## 비교 전체 → 보고 사전
static func judge(shots: String, baseline: String, sizes: PackedStringArray) -> Dictionary:
	var rows: Array = []
	var missing := PackedStringArray()
	var waiting := PackedStringArray()
	var problems := PackedStringArray()
	for size: String in sizes:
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
					problems.append("%s/%s: window was %dx%d, not %s" % [size, name, img.get_width(), img.get_height(), size])
					rows.append(row)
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
	var review: int = rows.filter(func(r: Variant) -> bool: return String((r as Dictionary)["status"]) == "review").size()
	var candidates: int = rows.filter(func(r: Variant) -> bool: return String((r as Dictionary)["status"]) == "candidate").size()
	var verdict: String = "PASS" if missing.is_empty() and problems.is_empty() else "FAIL"
	return {"format": "boko.w2_report", "baseline": baseline, "sizes": Array(sizes), "rows": rows, "missing": Array(missing),
		"waiting": Array(waiting), "problems": Array(problems), "review": review, "candidates": candidates,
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
	return "W2_RESULT: %s shots=%d expected=%d review=%d candidates=%d waiting=%s missing=%s" % [r["verdict"], shots, int(r["expected"]),
			int(r["review"]), int(r["candidates"]), ",".join(PackedStringArray(r["waiting"] as Array)) if not (r["waiting"] as Array).is_empty() else "none",
			",".join(PackedStringArray(r["missing"] as Array)) if not (r["missing"] as Array).is_empty() else "none"]


static func write_report(shots: String, r: Dictionary) -> void:
	var f := FileAccess.open(shots.path_join("w2_report.json"), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(r, " ", false))
		f.close()
	var md := PackedStringArray(["# W2 화면 순회 · 기준 그림 비교", "", "- 판정: **%s** · 그림 %d / 기대 %d · 사람 확인 요청 %d · 후보(사람 확인 대기) %d" % [
			r["verdict"], (r["rows"] as Array).size(), int(r["expected"]), int(r["review"]), int(r["candidates"])],
			"- 화면 표에 아직 없음(기다림): %s" % (", ".join(PackedStringArray(r["waiting"] as Array)) if not (r["waiting"] as Array).is_empty() else "없음"),
			"- 못 찍음: %s" % (", ".join(PackedStringArray(r["missing"] as Array)) if not (r["missing"] as Array).is_empty() else "없음"), "",
			"| 해상도 | 그림 | 상태 | 차이 비율 |", "|---|---|---|---|"])
	for row: Variant in (r["rows"] as Array):
		var d: Dictionary = row
		md.append("| %s | %s | %s | %s |" % [d["size"], d["name"], d["status"], str(d.get("diff_share", "—"))])
	for p: Variant in (r["problems"] as Array):
		md.append("- 문제: %s" % String(p))
	var g := FileAccess.open(shots.path_join("w2_report.md"), FileAccess.WRITE)
	if g != null:
		g.store_string("\n".join(md) + "\n")
		g.close()
