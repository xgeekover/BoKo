extends GdUnitTestSuite
## Core 효과음 키(core.sfx.*, DATA_MODEL §1.6 · GAME_DESIGN §10.2 · D-050 CC0 팩): 키마다 res:// 파일이 있고 AudioStream으로 열리며
## 짧고(≤ 3 s, 효과음) 반복 재생이 꺼져 있다. 서드파티 파일은 대장(assets/THIRD_PARTY.md)에 파일 이름이 있다. 실물 파일 — 대역 없음.
## 길이 · 반복 검사는 OGG(Kenney 팩)와 그 묶음(AudioStreamRandomizer)만 본다 — 합성 WAV 31(`assets/audio/sfx/boko_synth/`)의 길이 · 반복 꺼짐 ·
##   꼴은 `tests/unit/presentation/audio/test_audio_p6.gd`의 `test_synth_sfx_files_match_the_name_contract`가 본다(P6-I1 — RA-09 셋째 점, 요청 R-F3-5).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const LEDGER: String = "res://assets/THIRD_PARTY.md"
## 사용자 결정 D-050이 고른 쓰임(발소리·점프·착지·상호작용·버튼·성공·실패)마다 키가 있어야 한다
const REQUIRED: Array[String] = ["core.sfx.foot_grass", "core.sfx.jump", "core.sfx.land", "core.sfx.interact",
		"core.sfx.ui_tap", "core.sfx.success_1", "core.sfx.fail"]


func _table() -> AssetKeyTable:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(KEYS_FILE))
	var r: Result = AssetKeyTable.from_dict(j.data)
	return r.value


func test_sfx_keys_load_as_short_non_looping_audio() -> void:
	var table: AssetKeyTable = _table()
	var found: int = 0
	for key: String in table.keys():
		if table.get_kind(key) != "sfx":
			continue
		found += 1
		var src: String = table.get_source(key)
		assert_str(src).starts_with("res://assets/audio/")
		var stream: AudioStream = load(src) as AudioStream
		assert_object(stream).override_failure_message("%s → %s is not an AudioStream" % [key, src]).is_not_null()
		if stream is AudioStreamOggVorbis:
			assert_bool((stream as AudioStreamOggVorbis).loop).override_failure_message(key + " loops").is_false()
			assert_float(stream.get_length()).override_failure_message(key + " too long").is_less_equal(3.0)
		elif stream is AudioStreamRandomizer:
			var rnd := stream as AudioStreamRandomizer
			assert_int(rnd.streams_count).is_greater(1)
			for i: int in range(rnd.streams_count):
				var inner: AudioStreamOggVorbis = rnd.get_stream(i) as AudioStreamOggVorbis
				assert_object(inner).is_not_null()
				assert_bool(inner.loop).is_false()
	assert_int(found).is_greater_equal(REQUIRED.size())
	for k: String in REQUIRED:
		assert_bool(table.has_key(k)).override_failure_message("missing " + k).is_true()


func test_every_third_party_audio_file_is_in_the_ledger() -> void:
	var ledger: String = FileAccess.get_file_as_string(LEDGER)
	var missing: PackedStringArray = PackedStringArray()
	_scan("res://assets/audio", ledger, missing)
	assert_array(Array(missing)).override_failure_message("not in THIRD_PARTY.md: " + ", ".join(missing)).is_empty()


func _scan(dir: String, ledger: String, missing: PackedStringArray) -> void:
	for f: String in DirAccess.get_files_at(dir):
		if f.begins_with(".") or f.ends_with(".import") or f.ends_with(".uid") or f.ends_with(".tres"):
			continue   # .tres = BoKo가 만든 묶음(서드파티 파일을 가리키기만)
		var rel: String = dir.path_join(f).trim_prefix("res://")
		if not ledger.contains("`%s`" % rel):
			missing.append(rel)
	for d: String in DirAccess.get_directories_at(dir):
		_scan(dir.path_join(d), ledger, missing)
