class_name ProfileService
extends RefCounted
## 놀이 친구(0.6.0 — ADR-0031 · 사용자 요청 2026-12-26, OD-21): 한 컴퓨터에서 아이마다 자기 진행 · 스튜디오 · 설정으로 논다.
## 인터넷 계정이 아니다 — 비밀번호 · 이메일 · 가입이 없고(원문 16절 12 · 13), 다른 컴퓨터에서는 보이지 않는다.
## 자리: p1 = 저장 루트 그대로(0.5까지의 기록), p2 ~ p6 = profiles/<id>/(SaveFileNames.profile_dir). 따로 적어 두는 목록 파일은 없다 —
##   저장이 있는 자리가 곧 친구다(SaveStoragePort.list_profiles). 별명 · 별 · 옷 · 마지막으로 논 때도 그 저장에서 읽는다.
## 새 친구는 처음 저장이 생길 때 비로소 있다(별명을 정하거나 섬에 들어감) — 만들다 그만두면 아무것도 남지 않는다.
## 바꾸는 차례(switch_to): 앞 친구를 모두 저장 → 자리를 바꿈 → 설정 → 진행 → 스튜디오 → 옛 저장이 이미 채운 업적. **메인 메뉴에서만**(GameManager.play_as가 지킨다).

signal switched(profile: StringName)

const LOG_CATEGORY: StringName = &"save"

var _storage: SaveStoragePort = null
var _settings: SettingsService = null
var _save: SaveManager = null
var _studio: StudioService = null
var _progression: ProgressionService = null
var _clock: ClockPort = null
var _logger: BokoLog = null
var _migrator: SaveMigrator = null


func _init(storage: SaveStoragePort, settings: SettingsService, save: SaveManager, studio: StudioService, progression: ProgressionService,
		clock: ClockPort, logger: BokoLog, migrator: SaveMigrator = null) -> void:
	_storage = storage
	_settings = settings
	_save = save
	_studio = studio
	_progression = progression
	_clock = clock
	_logger = logger
	_migrator = migrator if migrator != null else SaveMigrator.standard()


func current() -> StringName:
	return _storage.get_profile()


## 저장이 있는 친구 수
func count() -> int:
	return _storage.list_profiles().size()


func can_add() -> bool:
	return next_free() != &""


## 새 친구가 쓸 자리 — p2부터 빈 곳, 다 찼으면 p1(첫 친구를 지운 뒤). 없으면 &"". 저장이 하나도 없으면 p1
func next_free() -> StringName:
	var used: Array[StringName] = _storage.list_profiles()
	if used.is_empty():
		return SaveFileNames.FIRST_PROFILE
	for p: StringName in SaveFileNames.PROFILE_IDS:
		if p != SaveFileNames.FIRST_PROFILE and not used.has(p):
			return p
	return SaveFileNames.FIRST_PROFILE if not used.has(SaveFileNames.FIRST_PROFILE) else &""


## 저장이 있는 친구들의 카드 — 자리 순서(늘 같은 곳에 있어야 아이가 찾는다)
func list_cards() -> Array[ProfileCard]:
	var out: Array[ProfileCard] = []
	for p: StringName in _storage.list_profiles():
		out.append(card_of(p))
	return out


func card_of(profile: StringName) -> ProfileCard:
	var card := ProfileCard.new()
	card.profile = profile
	card.is_current = profile == current()
	var data: SaveData = _save.get_data() if card.is_current and _save.is_loaded() else _peek(profile)
	card.readable = data != null
	if data == null:
		return card
	var view := ProgressView.new(data)
	card.nickname = view.get_nickname()
	card.stars = view.total_stars()
	for sid: String in view.get_stage_ids():
		card.stages_done += int(view.is_stage_completed(StringName(sid)))
	for slot: String in SaveData.EQUIP_SLOTS:
		var worn: String = view.get_equipped(StringName(slot))
		if worn != "":
			card.loadout[slot] = worn
	card.last_played_unix = data.updated_at
	return card


## 부팅: 마지막으로 논 친구(저장 시각이 가장 새것 — 같으면 앞자리)의 자리로. 저장을 읽기 **전에** 부른다. 저장이 하나도 없으면 p1.
func choose_at_boot() -> StringName:
	var best: StringName = SaveFileNames.FIRST_PROFILE
	var used: Array[StringName] = _storage.list_profiles()
	if used.size() == 1:
		best = used[0]
	elif used.size() > 1:
		var newest: int = -1
		for p: StringName in used:
			var data: SaveData = _peek(p)
			var at: int = data.updated_at if data != null else 0
			if at > newest:
				newest = at
				best = p
	_storage.set_profile(best)
	if best != SaveFileNames.FIRST_PROFILE:
		_settings.use_profile(best)
		if _studio != null:
			_studio.use_profile(best)
	return best


## 실패 code: &"profile_unknown" | &"profile_save_failed"(앞 친구의 고침을 디스크에 못 씀 — 바꾸지 않는다. args.error)
func switch_to(profile: StringName) -> Result:
	return _switch(profile, false)


## 지금 친구의 아직 안 쓴 고침(별명 · 섬에 들어감)을 디스크로. **자리를 세기 전에 부른다** — 방금 만든 친구는 저장이 미뤄져 있어(최대 30초)
## 그 전에는 목록에 없고, 그 자리가 빈자리로 보인다. 고친 것이 없으면 아무 파일도 만들지 않는다(새로 앉기만 한 친구는 여전히 없다)
func settle() -> Error:
	return _put_away()


## 새 친구의 빈자리로(value = 그 자리). 아직 아무 파일도 만들지 않는다. 실패 code: &"profile_full" + switch_to의 것
func start_new() -> Result:
	var err: Error = settle()                                # 먼저 — 아니면 방금 만든 친구의 자리를 또 준다(두 아이가 한 기록을 쓰게 된다)
	if err != OK:
		return _not_saved(err)
	var free: StringName = next_free()
	if free == &"":
		return Result.failure_code(&"profile_full", "all %d places are taken" % SaveFileNames.PROFILE_IDS.size())
	return _switch(free, true)


## 보호자 공간: 그 친구를 뺀다(파일은 profiles/removed_… 로 — SaveStoragePort.retire_profile). 지금 노는 친구는 먼저 다른 친구로 바꿔야 한다.
## 실패 code: &"profile_unknown" | &"profile_in_use" | &"profile_remove_failed"
func remove(profile: StringName) -> Result:
	if not _storage.list_profiles().has(profile):
		return Result.failure_code(&"profile_unknown", "no such profile")
	if profile == current():
		return Result.failure_code(&"profile_in_use", "the current profile cannot be removed")
	var err: Error = _storage.retire_profile(profile, _clock.unix_now())
	if err != OK:
		_log_warn("profile could not be removed", {"code": "profile_remove_failed", "profile": String(profile), "error": err})
		return Result.failure_code(&"profile_remove_failed", "profile could not be moved away", "", {"error": err})
	_log_info("profile removed", {"profile": String(profile)})
	return Result.success(profile)


func _switch(profile: StringName, fresh: bool) -> Result:
	if not SaveFileNames.is_profile(profile):
		return Result.failure_code(&"profile_unknown", "unknown profile id")
	if profile == current() and not fresh:
		return Result.success(profile)
	var err: Error = _put_away()
	if err != OK:
		return _not_saved(err)
	_storage.set_profile(profile)
	_settings.use_profile(profile, fresh)
	_save.reload()
	if _studio != null:
		_studio.use_profile(profile)
	if _progression != null and not fresh:
		_progression.evaluate_achievements_after_load()
	_log_info("profile switched", {"profile": String(profile), "fresh": fresh})
	switched.emit(profile)
	return Result.success(profile)


func _not_saved(err: Error) -> Result:
	_log_warn("profile not switched — the current one could not be saved", {"code": "profile_save_failed", "error": err})
	return Result.failure_code(&"profile_save_failed", "the current profile could not be saved", "", {"error": err})


## 앞 친구의 것을 모두 디스크로. 저장하지 않는 실행(읽기 전용 · 열 수 없음)이면 잃을 고침을 이미 알렸으므로 막지 않는다
func _put_away() -> Error:
	if _studio != null and _studio.flush() != OK:
		return ERR_FILE_CANT_WRITE
	var err: Error = _save.flush()
	return OK if err == ERR_UNAVAILABLE and (_save.is_read_only() or _save.is_save_unavailable()) else err


## 지금 친구를 바꾸지 않고 저장을 읽는다(원본 → 임시 → 백업 — SaveManager와 같은 차례). 읽을 수 있는 것이 없으면 null
func _peek(profile: StringName) -> SaveData:
	for copy: SaveStoragePort.Copy in [SaveStoragePort.Copy.PRIMARY, SaveStoragePort.Copy.TEMP, SaveStoragePort.Copy.BACKUP]:
		var rr: StorageReadResult = _storage.read_text_of(profile, SaveManager.DOC, copy)
		if rr.status != &"ok":
			continue
		var j := JSON.new()
		if j.parse(rr.text) != OK or typeof(j.data) != TYPE_DICTIONARY:
			continue
		var raw: Dictionary = j.data
		if SchemaMigrator.version_of(raw) < _migrator.current_version:
			var m: Result = _migrator.migrate(raw, rr.modified_unix)
			if not m.ok:
				continue
			raw = m.value
		var parsed: Result = SaveData.from_dict(raw)
		if parsed.ok:
			return parsed.value
	return null


func _log_info(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.info(LOG_CATEGORY, message, data)


func _log_warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(LOG_CATEGORY, message, data)
