extends GdUnitTestSuite
## 새 버전 목록 서명 도구 `tools/release/sign_update.py`(ADR-0033) — 도구가 만든 것을 **게임이 읽는 길**(UpdateDocs · Crypto)로 읽는다. 시험용 열쇠로만.

const WORK := "test/sign_update"
const VERSION := "99.1.0"

var _tmp := ""
var _key := ""
var _feed := ""


func before_test() -> void:
	_tmp = SubprocessRunner.fresh_dir(WORK)
	_key = _tmp.path_join("key.pem")
	_feed = _tmp.path_join("feed.json")
	var key: CryptoKey = Crypto.new().generate_rsa(2048)
	key.save(_key)
	_write(_feed, JSON.stringify({"public_key": key.save_to_string(true)}))
	for n: String in ["windows-x86_64.zip", "macos-universal.dmg", "linux-x86_64.tar.gz"]:
		_write(_tmp.path_join("rel/BoKo-%s-%s" % [VERSION, n]), "package " + n)
	_write(_tmp.path_join("notes.json"), JSON.stringify({"ko": ["새 음악"], "en": ["New music"]}))


func after_test() -> void:
	SubprocessRunner.remove_tree(_tmp)


func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _run(args: Array[String]) -> String:
	var all := PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/release/sign_update.py", "--feed", _feed])
	all.append_array(PackedStringArray(args))
	return String(SubprocessRunner.run(all, 60)["output"])


func test_the_game_reads_what_the_tool_signed() -> void:
	assert_str(_run(["--release", _tmp.path_join("rel"), "--key", _key, "--notes", _tmp.path_join("notes.json")])).contains("SIGN_UPDATE RESULT: PASS version=" + VERSION)
	assert_str(_run(["--check", _tmp.path_join("rel")])).contains("PASS")
	var e: Dictionary = UpdateDocs.read_envelope(FileAccess.get_file_as_string(_tmp.path_join("rel/" + UpdateDocs.manifest_name(VERSION))))
	var pub := CryptoKey.new()
	pub.load_from_string(String((JSON.parse_string(FileAccess.get_file_as_string(_feed)) as Dictionary)["public_key"]), true)
	assert_bool(Crypto.new().verify(HashingContext.HASH_SHA256, String(e["payload"]).sha256_buffer(), Marshalls.base64_to_raw(String(e["signature"])), pub)).is_true()
	var r: Result = UpdateDocs.read_offer(String(e["payload"]), VERSION, CoreInfo.core_version(), &"windows")
	assert_bool(r.ok).is_true()
	var o: UpdateOffer = r.value
	assert_str(o.sha256).is_equal(FileAccess.get_sha256(_tmp.path_join("rel/" + o.file_name)))
	assert_array(o.notes_for("ko")).contains_exactly(["새 음악"])


func test_a_changed_package_or_list_fails_the_check() -> void:
	_run(["--release", _tmp.path_join("rel"), "--key", _key])
	_write(_tmp.path_join("rel/BoKo-%s-windows-x86_64.zip" % VERSION), "package windows-x86_64.ziq")
	assert_str(_run(["--check", _tmp.path_join("rel")])).contains("FAIL reason=packages_differ")


func test_missing_things_are_named_without_paths() -> void:
	var out: String = _run(["--release", _tmp.path_join("rel"), "--key", _tmp.path_join("none.pem")])
	assert_str(out).contains("FAIL reason=signing_key_not_found")
	assert_bool(out.contains(_tmp)).is_false()
	_write(_tmp.path_join("notes.json"), JSON.stringify({"ko": ["가".repeat(81)], "en": ["x"]}))
	assert_str(_run(["--release", _tmp.path_join("rel"), "--key", _key, "--notes", _tmp.path_join("notes.json")])).contains("FAIL reason=notes_ko")


## 이 판의 소식 파일이 도구의 한도 안에 있다(두 언어 · 4줄 · 80자)
func test_the_news_of_this_version_fits() -> void:
	var path: String = "res://docs/release/%s/update_notes.json" % CoreInfo.CORE_VERSION
	assert_bool(FileAccess.file_exists(path)).is_true()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	for locale: String in ["ko", "en"]:
		var lines: Array = d[locale]
		assert_int(lines.size()).is_between(1, UpdateDocs.MAX_NOTES)
		for l: String in lines:
			assert_int(l.length()).is_less_equal(UpdateDocs.NOTE_MAX)
