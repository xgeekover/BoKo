extends GdUnitTestSuite
## W2 기준 그림 비교 `tools/development/ui_baseline.gd`(P4-D — PLAN 부록 C E-7 · UI_UX_SPEC §11.2) — 계획 표 밖 회귀 시험(ID 없음), headless C6.
## 판정 규칙을 손으로 만든 그림 폴더로 경계 양쪽에서 본다 — **일부러 넣은 고장**: 픽셀 1 %를 40만큼 바꿈(사람 확인 요청) · 창 크기 다름(FAIL) ·
## 그림 빠짐(FAIL) · 앱이 끝나지 않음(FAIL). 잡음 수준(채널 차이 ≤ 16)은 같음, 기준 없음은 후보(사람 확인 대기), 화면 표에 아직 없는 화면(WAITING)은
## 기대에서 뺀다. 같은 파일 CLI를 하위 프로세스로 한 번(마지막 줄·종료 코드). 실제 앱 순회(창)는 tools/development/ui_w2.sh — 메모에 실행 기록.
## (P7-T2 — Queen D-160) 건너뜀(창 조건): 쓸 수 있는 화면(--screen)에 안 들어가 줄어든 해상도 = 건너뜀(PASS_WITH_SKIPS — 통과 아님) · 들어가는데 줄었으면 그대로 FAIL ·
## 안 들어가도 그림 크기가 맞으면 그대로 판정 · 화면을 모르면 예전 그대로 FAIL · 모두 건너뛰면 FAIL.
## **실물만**(대역 없음 — 그림은 이 시험이 만든 Image).

const UiBaseline = preload("res://tools/development/ui_baseline.gd")
const ROOT_REL := "test/ui_baseline"

var _root := ""


func before_test() -> void:
	_root = SubprocessRunner.fresh_dir(ROOT_REL)


func after_test() -> void:
	SubprocessRunner.remove_tree(_root)


static func _img(w: int, h: int, c: Color) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	img.fill(c)
	return img


func test_diff_share_threshold() -> void:
	var a := _img(100, 100, Color8(100, 150, 200))
	assert_float(UiBaseline.diff_share(a, a.duplicate() as Image)).is_equal(0.0)
	var noise := a.duplicate() as Image
	noise.fill_rect(Rect2i(0, 0, 50, 50), Color8(116, 166, 216))              # 채널 차이 16 = 문턱 이하 — 같음
	assert_float(UiBaseline.diff_share(a, noise)).is_equal(0.0)
	var changed := a.duplicate() as Image
	changed.fill_rect(Rect2i(0, 0, 10, 10), Color8(140, 150, 200))            # 100 / 10000 = 1 % 를 40만큼 — 0.5 % 넘음(고장)
	assert_float(UiBaseline.diff_share(a, changed)).is_equal_approx(0.01, 0.0001)
	assert_float(UiBaseline.diff_share(a, _img(50, 50, Color.BLACK))).is_equal(-1.0)   # 크기 다름


## 해상도 하나의 실행 폴더를 만든다: names = 찍힌 그림, log = ui_tour 표준 출력
func _tour_dir(size: String, names: Array, log_lines: Array, colour: Color = Color8(100, 150, 200), w: int = 64, h: int = 36) -> void:
	var d := _root.path_join("shots").path_join(size)
	DirAccess.make_dir_recursive_absolute(d)
	for n: Variant in names:
		_img(w, h, colour).save_png(d.path_join(String(n) + ".png"))
	var f := FileAccess.open(d.path_join("stdout.log"), FileAccess.WRITE)
	f.store_string("\n".join(PackedStringArray(log_lines)) + "\n")
	f.close()


const OK_LOG: Array = ["UI_TOUR W2 WAITING world_map not_registered", "UI_TOUR W2 WAITING reward not_registered",
		"UI_TOUR RESULT: PASS shots=8 missing=none waiting=world_map,reward", "exit=0"]
const EIGHT: Array = ["main_menu_ko", "main_menu_en", "puzzle_ready_ko", "puzzle_ready_en", "puzzle_failed_ko", "puzzle_failed_en",
		"settings_ko", "settings_en"]


func test_first_run_makes_candidates_and_second_run_compares() -> void:
	_tour_dir("64x36", EIGHT, OK_LOG)
	var shots := _root.path_join("shots")
	var base := _root.path_join("base")
	var r1: Dictionary = UiBaseline.judge(shots, base, PackedStringArray(["64x36"]))
	assert_str(String(r1["verdict"])).is_equal("PASS")
	assert_int(int(r1["expected"])).is_equal(8)                               # 6 화면 − 기다림 2 = 4 × 언어 2
	assert_int(int(r1["candidates"])).is_equal(8)                             # 기준 없음 = 후보(사람 확인 대기)
	assert_array(r1["waiting"] as Array).contains_exactly_in_any_order(["world_map", "reward"])
	# 사람이 승인했다고 치고 후보를 기준으로 — 다음 실행: 같은 그림 = same, 한 장을 바꾸면(고장) review
	DirAccess.make_dir_recursive_absolute(base.path_join("64x36"))
	for n: Variant in EIGHT:
		DirAccess.copy_absolute(shots.path_join("candidates/64x36/%s.png" % n), base.path_join("64x36/%s.png" % n))
	var changed := _img(64, 36, Color8(100, 150, 200))
	changed.fill_rect(Rect2i(0, 0, 8, 8), Color8(200, 150, 200))
	changed.save_png(shots.path_join("64x36/settings_en.png"))
	var r2: Dictionary = UiBaseline.judge(shots, base, PackedStringArray(["64x36"]))
	assert_str(String(r2["verdict"])).override_failure_message(str(r2)).is_equal("PASS")       # 차이는 실패가 아니다
	assert_int(int(r2["review"])).is_equal(1)
	assert_int(int(r2["candidates"])).is_equal(0)
	var line: String = UiBaseline.result_line(r2)
	assert_str(line).starts_with("W2_RESULT: PASS shots=8 expected=8 review=1 candidates=0 waiting=world_map,reward missing=none")


func test_missing_picture_wrong_size_and_unfinished_tour_fail() -> void:
	# 그림 빠짐(고장)
	_tour_dir("64x36", EIGHT.slice(0, 7), OK_LOG)
	var r: Dictionary = UiBaseline.judge(_root.path_join("shots"), _root.path_join("base"), PackedStringArray(["64x36"]))
	assert_str(String(r["verdict"])).is_equal("FAIL")
	assert_array(r["missing"] as Array).contains_exactly(["64x36/settings_en"])
	# 창 크기 다름(고장 — 모니터보다 큰 해상도)
	SubprocessRunner.remove_tree(_root.path_join("shots"))
	_tour_dir("64x36", EIGHT, OK_LOG, Color8(100, 150, 200), 60, 36)
	var r2: Dictionary = UiBaseline.judge(_root.path_join("shots"), _root.path_join("base"), PackedStringArray(["64x36"]))
	assert_str(String(r2["verdict"])).is_equal("FAIL")
	assert_str(str(r2["problems"])).contains("window was 60x36")
	# 앱이 끝나지 않음(결과 줄 없음 · exit 124)
	SubprocessRunner.remove_tree(_root.path_join("shots"))
	_tour_dir("64x36", EIGHT, ["UI_TOUR W2 WAITING world_map not_registered", "UI_TOUR W2 WAITING reward not_registered", "exit=124"])
	var r3: Dictionary = UiBaseline.judge(_root.path_join("shots"), _root.path_join("base"), PackedStringArray(["64x36"]))
	assert_str(String(r3["verdict"])).is_equal("FAIL")
	assert_str(str(r3["problems"])).contains("did not finish")


func test_cli_last_line_and_exit_code() -> void:
	_tour_dir("64x36", EIGHT, OK_LOG)
	var r := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(), "--script",
			"res://tools/development/ui_baseline.gd", "--", "--shots=" + _root.path_join("shots"), "--baseline=" + _root.path_join("base"),
			"--sizes=64x36"]), 120)
	var out := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(out).is_equal(0)
	assert_array(Array(SubprocessRunner.lines_with_prefix(out, "W2_RESULT: PASS shots=8 expected=8 review=0 candidates=8"))).has_size(1)
	assert_bool(FileAccess.file_exists(_root.path_join("shots/w2_report.json"))).is_true()
	assert_bool(FileAccess.file_exists(_root.path_join("shots/w2_report.md"))).is_true()


## (P7-T2 — D-160) 화면 100×80(제목 막대 40 → 세로 40까지): 64x36은 들어가고 128x72는 안 들어간다
func test_sizes_the_screen_cannot_hold_are_skipped_not_passed() -> void:
	var shots := _root.path_join("shots")
	var base := _root.path_join("base")
	var screen := Vector2i(100, 80)
	var both := PackedStringArray(["64x36", "128x72"])
	_tour_dir("64x36", EIGHT, OK_LOG)
	_tour_dir("128x72", EIGHT, OK_LOG, Color8(100, 150, 200), 100, 40)            # 창 관리자가 줄인 그림
	var r: Dictionary = UiBaseline.judge(shots, base, both, screen)
	assert_str(String(r["verdict"])).override_failure_message(str(r)).is_equal("PASS_WITH_SKIPS")
	assert_array(r["problems"] as Array).is_empty()
	assert_int((r["skipped"] as Array).size()).is_equal(1)
	var sk: Dictionary = (r["skipped"] as Array)[0]
	assert_str(String(sk["size"])).is_equal("128x72")
	assert_str(String(sk["got"])).is_equal("100x40")
	assert_str(String(sk["reason"])).contains("does not fit the usable screen 100x80")
	assert_int(int(r["candidates"])).is_equal(8)                                    # 들어가는 64x36은 예전처럼 판정(기준 없음 = 후보)
	var skipped_rows: Array = (r["rows"] as Array).filter(func(x: Variant) -> bool: return String((x as Dictionary)["status"]) == "skipped_window")
	assert_int(skipped_rows.size()).is_equal(8)
	assert_str(UiBaseline.result_line(r)).starts_with("W2_RESULT: PASS_WITH_SKIPS shots=16 expected=16 review=0 candidates=8")
	assert_str(UiBaseline.result_line(r)).ends_with(" judged=8 skipped=128x72")                # 건너뛴 8장은 판정하지 않음
	# 화면을 모르면(macOS 밖 · --screen 없음) 예전 그대로 크기 다름 = FAIL
	var unknown: Dictionary = UiBaseline.judge(shots, base, both)
	assert_str(String(unknown["verdict"])).is_equal("FAIL")
	assert_str(str(unknown["problems"])).contains("128x72/main_menu_ko: window was 100x40")
	assert_str(UiBaseline.result_line(unknown)).ends_with(" skipped=none")
	# 들어가는 해상도가 줄었으면(고장) 건너뜀이 아니라 그대로 FAIL
	SubprocessRunner.remove_tree(shots)
	_tour_dir("64x36", EIGHT, OK_LOG, Color8(100, 150, 200), 60, 36)
	_tour_dir("128x72", EIGHT, OK_LOG, Color8(100, 150, 200), 100, 40)
	var broken: Dictionary = UiBaseline.judge(shots, base, both, screen)
	assert_str(String(broken["verdict"])).is_equal("FAIL")
	assert_str(str(broken["problems"])).contains("64x36/main_menu_ko: window was 60x36")
	# 안 들어가도 그림 크기가 맞으면(창 관리자가 줄이지 않음) 예전처럼 판정 — 건너뜀 없음
	SubprocessRunner.remove_tree(shots)
	_tour_dir("64x36", EIGHT, OK_LOG)
	_tour_dir("128x72", EIGHT, OK_LOG, Color8(100, 150, 200), 128, 72)
	var held: Dictionary = UiBaseline.judge(shots, base, both, screen)
	assert_str(String(held["verdict"])).override_failure_message(str(held)).is_equal("PASS")
	assert_array(held["skipped"] as Array).is_empty()
	# 모든 해상도를 건너뛰면 잴 것이 없다 — FAIL
	SubprocessRunner.remove_tree(shots)
	_tour_dir("128x72", EIGHT, OK_LOG, Color8(100, 150, 200), 100, 40)
	var nothing: Dictionary = UiBaseline.judge(shots, base, PackedStringArray(["128x72"]), screen)
	assert_str(String(nothing["verdict"])).is_equal("FAIL")
	assert_str(str(nothing["problems"])).contains("every W2 size was skipped")


func test_cli_prints_skip_lines_and_exits_zero_with_skips() -> void:
	_tour_dir("64x36", EIGHT, OK_LOG)
	_tour_dir("128x72", EIGHT, OK_LOG, Color8(100, 150, 200), 100, 40)
	var r := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(), "--script",
			"res://tools/development/ui_baseline.gd", "--", "--shots=" + _root.path_join("shots"), "--baseline=" + _root.path_join("base"),
			"--sizes=64x36 128x72", "--screen=100x80"]), 120)
	var out := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(out).is_equal(0)
	assert_array(Array(SubprocessRunner.lines_with_prefix(out, "W2_SKIP 128x72 got=100x40 reason=window 128x72 does not fit"))).has_size(1)
	assert_array(Array(SubprocessRunner.lines_with_prefix(out, "W2_RESULT: PASS_WITH_SKIPS shots=16 expected=16"))).has_size(1)
