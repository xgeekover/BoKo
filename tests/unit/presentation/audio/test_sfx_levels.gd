extends GdUnitTestSuite
## 효과음 크기·시작(Phase 2 수정 라운드 2 F-6·F-7 회귀, 계획 ID 없음). 정본 GAME_DESIGN §10.1 v0.4.1(Queen D-053): 기본 음량에서 효과음 피크
## ≤ −6 dBFS(재생 음량 값으로 맞춤 — 자산 파일은 고치지 않는다) · 입력 → 들리는 시작 ≤ 100 ms · 자산 앞쪽의 거의 들리지 않는 구간(−40 dBFS 아래)
## ≤ 20 ms. 자동 대리 점검: 모든 효과음 피크가 −6 dBFS보다 0.7~1.8 dB 컸고(AUTO-SND) 점프 소리 `phaseJump1.ogg` 앞 약 120 ms가 −40 dBFS 아래였다(D-SND-1).
## 판정: asset_keys.json의 core.sfx.* 키마다 실제 소리 파일을 AudioStreamPlayback.mix_audio로 풀어 — AudioManager 효과음 표의 재생 음량·시작
## 위치를 적용하고 기본 설정 음량(Master·Sfx — SettingsData 기본값)을 곱한 **출력 수준**으로 — 피크와 시작 뒤 −40 dBFS에 처음 닿는 시각을 잰다.
## 무작위 소리(AudioStreamRandomizer — 발소리)는 모든 하위 소리 + 무작위 음량 최대치로(가장 큰 경우).
## **실물**: 소리 파일·AudioServer(헤드리스 Dummy 드라이버 — mix_audio는 드라이버와 무관)·AudioManager(재생 경로 확인). **대역**: TestServices(MemoryLogSink 등).

const KEYS_PATH := "res://core/data/assets/asset_keys.json"
const PEAK_MAX_DBFS: float = -6.0           # 정본 §10.1
const AUDIBLE_DBFS: float = -40.0           # 정본 §10.1 "거의 들리지 않는" 수준 · 자동 점검 "들림" 문턱
const LEAD_MAX_SEC: float = 0.020           # 정본 §10.1

var _services: AppServices = null
var _mem: MemoryLogSink = null
var _audio: AudioManager = null


func before_test() -> void:
	_mem = MemoryLogSink.new()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _mem,
			"config": TestServices.default_config("user://test/sfx_levels/")})
	_audio = AudioManager.new()
	add_child(_audio)
	_audio.setup(_services)
	_audio.set_output_enabled_for_test(true)    # 헤드리스 Dummy 드라이버에서도 실제 재생 길(play·재생 위치)을 본다 — AudioManager 머리 주석


func after_test() -> void:
	# DT-12 ②: 소비되지 않은 BokoLog ERROR가 남으면 실패(예상 밖 오류)
	assert_array(_mem.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_mem.unconsumed_errors())).is_empty()
	if _audio != null and is_instance_valid(_audio):
		_audio.queue_free()
	await get_tree().process_frame
	_services.dispose()


func _sfx_keys() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(KEYS_PATH))
	var r: Result = AssetKeyTable.from_dict(parsed as Dictionary)
	assert_bool(r.ok).is_true()
	var table: AssetKeyTable = r.value
	var out: Dictionary = {}
	for k: String in table.keys():
		if k.begins_with("core.sfx."):
			out[k] = table.get_source(k)
	return out


## AudioManager 효과음 표(재생 음량 dB·시작 위치 s). 표가 없던 판(고치기 전)에서도 이 시험이 실패로 돌도록 메서드가 있을 때만 부른다
func _vol(key: StringName) -> float:
	return float(_audio.call(&"sfx_volume_db", key)) if _audio.has_method(&"sfx_volume_db") else 0.0


func _start(key: StringName) -> float:
	return float(_audio.call(&"sfx_start_sec", key)) if _audio.has_method(&"sfx_start_sec") else 0.0


## 기본 설정의 Master·Sfx 음량(0~1 → dB 합)
static func _default_bus_db() -> float:
	var d := SettingsData.create_default("ko")
	return linear_to_db(float(d.get_value("audio", "master"))) + linear_to_db(float(d.get_value("audio", "sfx")))


## 소리 하나를 start_sec부터 풀어 {"peak": 선형 최대, "first": 출력 수준 gain_db를 곱해 AUDIBLE_DBFS에 처음 닿는 시각(s, 없으면 -1)}
static func _decode(stream: AudioStream, start_sec: float, gain_db: float) -> Dictionary:
	var pb: AudioStreamPlayback = stream.instantiate_playback()
	pb.start(start_sec)
	var rate: float = AudioServer.get_mix_rate()
	var n: int = int(rate * maxf(stream.get_length() - start_sec, 0.1)) + 64
	var frames: PackedVector2Array = pb.mix_audio(1.0, n)
	var gain: float = db_to_linear(gain_db)
	var th: float = db_to_linear(AUDIBLE_DBFS)
	var peak: float = 0.0
	var first: float = -1.0
	for i: int in range(frames.size()):
		var a: float = maxf(absf(frames[i].x), absf(frames[i].y))
		peak = maxf(peak, a)
		if first < 0.0 and a * gain >= th:
			first = float(i) / rate
	pb.stop()
	return {"peak": peak, "first": first}


func test_every_core_sfx_peaks_at_or_below_minus_6_dbfs_at_default_volume() -> void:
	var keys: Dictionary = _sfx_keys()
	assert_int(keys.size()).is_greater_equal(5)
	var bus_db: float = _default_bus_db()
	var bad: Array[String] = []
	var report: Array[String] = []
	for key: String in keys.keys():
		var stream: AudioStream = load(String(keys[key]))
		var parts: Array[AudioStream] = []
		var random_db: float = 0.0
		if stream is AudioStreamRandomizer:
			var rnd := stream as AudioStreamRandomizer
			random_db = rnd.random_volume_offset_db
			for i: int in range(rnd.streams_count):
				parts.append(rnd.get_stream(i))
		else:
			parts.append(stream)
		var vol_db: float = _vol(StringName(key))
		var start: float = _start(StringName(key))
		var worst_db: float = -240.0
		var quietest_db: float = 0.0
		for part: AudioStream in parts:
			var r: Dictionary = _decode(part, start, 0.0)
			var pk_db: float = linear_to_db(maxf(float(r["peak"]), 1e-9))
			worst_db = maxf(worst_db, pk_db + random_db + vol_db + bus_db)
			quietest_db = minf(quietest_db, pk_db - random_db + vol_db + bus_db)
		report.append("%s %.2f..%.2f dBFS" % [key, quietest_db, worst_db])
		if worst_db > PEAK_MAX_DBFS:
			bad.append("%s peak %.2f dBFS (volume_db %.1f)" % [key, worst_db, vol_db])
		if quietest_db < AUDIBLE_DBFS:
			bad.append("%s too quiet %.2f dBFS" % [key, quietest_db])
	assert_array(bad).override_failure_message("sfx output peaks at default volume: %s — all: %s" % [str(bad), str(report)]).is_empty()


func test_every_core_sfx_is_audible_within_20_ms_of_its_start() -> void:
	var keys: Dictionary = _sfx_keys()
	var bus_db: float = _default_bus_db()
	var bad: Array[String] = []
	for key: String in keys.keys():
		var stream: AudioStream = load(String(keys[key]))
		var parts: Array[AudioStream] = []
		var random_db: float = 0.0
		if stream is AudioStreamRandomizer:
			var rnd := stream as AudioStreamRandomizer
			random_db = rnd.random_volume_offset_db
			for i: int in range(rnd.streams_count):
				parts.append(rnd.get_stream(i))
		else:
			parts.append(stream)
		var vol_db: float = _vol(StringName(key))
		var start: float = _start(StringName(key))
		for part: AudioStream in parts:
			var r: Dictionary = _decode(part, start, vol_db + bus_db - random_db)     # 가장 작게 나는 경우로
			if float(r["first"]) < 0.0 or float(r["first"]) > LEAD_MAX_SEC:
				bad.append("%s (%s from %.3f s): first sample >= %.0f dBFS at %.1f ms" % [key, part.resource_path.get_file(), start, AUDIBLE_DBFS,
						float(r["first"]) * 1000.0])
	assert_array(bad).override_failure_message("quiet lead-in longer than 20 ms: %s" % str(bad)).is_empty()


## 재생 경로: play_sfx가 효과음 표의 재생 음량을 플레이어에 걸고 시작 위치부터 튼다
func test_play_sfx_applies_the_table_volume_and_start() -> void:
	for key: StringName in [&"core.sfx.jump", &"core.sfx.foot_grass", &"core.sfx.ui_tap"]:
		assert_bool(_audio.play_sfx(key)).is_true()
		var found: AudioStreamPlayer = null
		for c: Node in _audio.get_children():
			var p := c as AudioStreamPlayer
			if p != null and p.playing and p.stream == _services.assets.load_now(_services.assets.resolve(String(key), ""), AssetLoaderPort.SCOPE_CORE):
				found = p
		assert_object(found).override_failure_message("no playing pool player for %s" % key).is_not_null()
		if found == null:
			continue
		assert_float(found.volume_db).is_equal_approx(_vol(key), 0.001)
		assert_float(found.get_playback_position()).is_greater_equal(_start(key) - 0.001)
