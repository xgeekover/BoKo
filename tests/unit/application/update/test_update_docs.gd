extends GdUnitTestSuite
## 업데이트 글 읽기(ADR-0033) — 인터넷에서 온 글은 꼴이 조금만 달라도 "새 버전 없음"이어야 한다. 전부 순수 함수.

const NOW: String = "0.6.0"


func _list(rows: Array) -> Array:
	var out: Array = []
	for r: Array in rows:                            # [태그, 초안?, 목록 있음?]
		out.append({"tag_name": r[0], "draft": r[1], "assets": [{"name": "BoKo-%s-update.json" % String(r[0]).trim_prefix("core-v")}] if r[2] else []})
	return out


func _newest(rows: Array) -> String:
	return UpdateDocs.newest_version(_list(rows), SemVer.parse(NOW))


func test_the_newest_published_version_wins() -> void:
	assert_str(_newest([["core-v0.6.1", false, true], ["core-v0.10.0", false, true], ["core-v0.9.9", false, true]])).is_equal("0.10.0")


func test_nothing_new() -> void:
	assert_str(_newest([])).is_empty()
	assert_str(_newest([["core-v0.6.0", false, true], ["core-v0.5.1", false, true]])).is_empty()
	assert_str(_newest([["core-v0.7.0", true, true]])).override_failure_message("a draft").is_empty()
	assert_str(_newest([["core-v0.7.0", false, false]])).override_failure_message("no update list").is_empty()
	assert_str(_newest([["v0.7.0", false, true], ["core-v0.7", false, true], ["core-vlatest", false, true]])).is_empty()


func test_odd_lists_are_nothing_new() -> void:
	var now: SemVer = SemVer.parse(NOW)
	for odd: Variant in [null, 3, "x", {"message": "rate limit"}, [1, null, "x"], [{"tag_name": 5}], [{"tag_name": "core-v9.0.0", "assets": "x"}],
			[{"tag_name": "core-v9.0.0", "assets": [1, {"name": 2}]}],
			[{"tag_name": "core-v9.0.0", "draft": "no", "assets": [{"name": UpdateDocs.manifest_name("9.0.0")}]}]]:
		assert_str(UpdateDocs.newest_version(odd, now)).override_failure_message(str(odd)).is_empty()


func _payload(changes: Dictionary = {}, package: Dictionary = {}) -> String:
	var p: Dictionary = {"name": "BoKo-0.7.0-windows-x86_64.zip", "size": 55000001, "sha256": "0123456789ABCDEF".repeat(4)}
	p.merge(package, true)
	var d: Dictionary = {"format": "boko.update", "schema_version": 1, "version": "0.7.0", "packages": {"windows": p}, "notes": {"ko": ["새 음악"], "en": ["New music"]}}
	d.merge(changes, true)
	return JSON.stringify(d)


func _read(payload: String, os_family: StringName = &"windows") -> Result:
	return UpdateDocs.read_offer(payload, "0.7.0", SemVer.parse(NOW), os_family)


func test_a_good_list_is_read() -> void:
	var r: Result = _read(_payload())
	assert_bool(r.ok).is_true()
	var o: UpdateOffer = r.value
	assert_str(o.version).is_equal("0.7.0")
	assert_str(o.file_name).is_equal("BoKo-0.7.0-windows-x86_64.zip")
	assert_int(o.size).is_equal(55000001)
	assert_int(o.size_mb()).is_equal(56)
	assert_str(o.sha256).is_equal("0123456789abcdef".repeat(4))
	assert_array(o.notes_for("ko")).contains_exactly(["새 음악"])


func test_an_os_without_a_package_is_only_told() -> void:
	var r: Result = _read(_payload(), &"linux")
	assert_bool(r.ok).is_true()
	assert_bool((r.value as UpdateOffer).has_file()).is_false()


## 목록 안의 버전은 공개된 번호와 같고 지금보다 새것이어야 한다 — 서명된 옛 목록으로 되돌리지 못한다
func test_old_or_different_versions_are_refused() -> void:
	assert_bool(_read(_payload({"version": "0.7.1"})).ok).is_false()
	assert_bool(_read(_payload({"version": 7})).ok).is_false()
	assert_bool(UpdateDocs.read_offer(_payload({"version": "0.6.0"}), "0.6.0", SemVer.parse(NOW), &"windows").ok).is_false()
	assert_bool(UpdateDocs.read_offer(_payload({"version": "0.5.0"}), "0.5.0", SemVer.parse(NOW), &"windows").ok).is_false()


func test_odd_packages_are_refused() -> void:
	for bad: Dictionary in [{"name": 5}, {"name": "../BoKo.zip"}, {"name": "BoKo-0.7.1-windows-x86_64.zip"}, {"size": 0}, {"size": -5}, {"size": 1.5}, {"size": 999999999999},
			{"size": "55"}, {"sha256": "abc"}, {"sha256": "g".repeat(64)}, {"sha256": 5}]:
		assert_bool(_read(_payload({}, bad)).ok).override_failure_message(str(bad)).is_false()
	for bad: Dictionary in [{"format": 5}, {"format": "boko.save"}, {"schema_version": 2}, {"schema_version": "1"}, {"packages": []}]:
		assert_bool(_read(_payload(bad)).ok).override_failure_message(str(bad)).is_false()
	assert_bool(_read("[]").ok).is_false()
	assert_bool(_read("{").ok).is_false()


func test_notes_are_cut_to_fit() -> void:
	var o: UpdateOffer = _read(_payload({"notes": {"ko": ["가".repeat(300), "둘\n셋", "", "넷", 5, "다섯"], "xx": ["?"]}})).value
	assert_array(o.notes_for("ko")).contains_exactly(["가".repeat(60), "둘 셋"])
	assert_array(o.notes_for("en")).is_empty()


func test_envelope() -> void:
	assert_dict(UpdateDocs.read_envelope('{"payload": "p", "signature": "s"}')).is_equal({"payload": "p", "signature": "s"})
	for bad: String in ["", "[]", "{}", '{"payload": {}, "signature": "s"}', '{"payload": "p"}']:
		assert_dict(UpdateDocs.read_envelope(bad)).override_failure_message(bad).is_empty()
