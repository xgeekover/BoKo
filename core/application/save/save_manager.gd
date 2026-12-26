class_name SaveManager
extends RefCounted
## 진행 저장(slot_1)의 정책(ARCHITECTURE §5.14.7, 규칙 SM-1~SM-10): 복구 순서·마이그레이션·검증·디바운스·읽기 전용·충돌 모드.
## I/O는 SaveStoragePort(원자적, ADR-0007)만. 설정(settings.json)은 SettingsService가 같은 포트로 따로 다룬다.
##
## 불러오기(SM-1, DATA_MODEL §12.5): PRIMARY → TEMP → BACKUP 순서로 읽기·파싱·(마이그레이션)·검증 → 모두 실패면 새 저장.
##   - 읽어 본 사본 중 못 쓴 것은 모두 보관(F-01 — 지우지 않는다, SD-T15·IT-SL-05): PRIMARY slot_1.corrupt-<unix>.json ·
##     TEMP slot_1.corrupt-<unix>-tmp.json · BACKUP slot_1.corrupt-<unix>-bak.json.
##   - TEMP·BACKUP에서 되살렸거나 손상 뒤 새로 시작하면 그 내용을 PRIMARY에 쓴다(복구 쓰기), 마이그레이션도 같다(M-4 —
##     slot_1.v<old>.premigrate.bak 보관 뒤 쓰기). 파일이 하나도 없으면(created_new) 불러오기 안에서는 쓰지 않는다.
##   - 더 새 버전 파일(M-5) = 읽기 전용(read_only_newer) — PRIMARY 쓰기 0, 안내 1회.
##   - **열 수 없음(io_error) ≠ 깨짐 ≠ 충돌**(수정 라운드 C-2 — 검토 A-04): 순서상 정상본 앞의 사본이 있는데 열리지 않거나 PRIMARY 지문을
##     읽지 못하면(FP_UNREADABLE) = 저장 안 하는 실행(status unavailable) — 읽을 수 있는 최선본(없으면 기본값)으로 놀되 이번 실행은
##     쓰기·충돌 사본·보관(정리 포함) 0, 안내 notice_key = core.ui.notice.save_unavailable 1회 + WARN(save_unavailable) 1회.
##     열리지 않는 사본은 가장 새것일 수 있다 — 되살리기 쓰기가 그것을 덮거나(TEMP) 지우지(BACKUP·옛 PRIMARY) 않게.
## 지문(SM-7): 기억하는 지문은 하나 = "이 실행이 마지막으로 본 PRIMARY". ① PRIMARY를 읽은 직후 ② 성공한 PRIMARY 쓰기마다 그 직후
##   (불러오기 안의 마이그레이션·복구 쓰기 포함). 모든 PRIMARY 쓰기 = write_text_atomic(DOC, text, 기억한 지문).
##   ③ ERR_FILE_ALREADY_IN_USE → 충돌 모드(SM-8). 단 지금 PRIMARY 지문이 FP_UNREADABLE이면(실행 중에 열리지 않게 됨) 충돌이 아니라
##   SM-5 쓰기 실패(ERR_FILE_CANT_OPEN — 덮어쓰기 0, 더러움 유지, 다음 저장 시점에 다시 — C-2) ④ 그 밖 실패 → SM-5 + 디스크 내용이 방금 쓰려던 바이트와 같을 때만
##   지금 지문을 다시 기억(C-1 — 다르면 남의 쓰기이므로 이전 지문을 둔다 → 다음 쓰기가 충돌을 잡는다).
## 읽지 않은 상태(SM-10): load_or_create() 전에는 save_now·reset_progress = ERR_UNAVAILABLE, flush = OK(아무것도 안 함),
##   mark_dirty·put_draft·set_last_location = 무시 + WARN 1회(save, not_loaded). 기억한 지문은 ""(= FP_ABSENT)로 시작.
## 보호자 안내(D44-1 — 표시 경로 하나): 불러오기 안내(복구·새로 시작·읽기 전용)는 SaveLoadResult.notice_key로만 돌려준다 —
##   toast_requested를 보내지 않는다(부팅 중엔 화면이 없어 사라진다). 메인 메뉴가 처음 열린 뒤 셸(App)이 그 키를 한 번 보여 준다.
##   쓰기 실패 = write_failed + events.save_failed(save_write_failed, core.ui.toast.save_failed) + BokoLog ERROR(save).
##   충돌 = conflict_detected(name) + events.save_failed(save_conflict, core.parent.save_conflict) + read_only_changed(true).
##   그 호출에서 충돌 사본 쓰기도 실패하면 이어서 SM-5(write_failed + events.save_failed(save_write_failed) + ERROR) — F-02.
## 로그·결과 객체에 닉네임·OS 절대 경로를 쓰지 않는다(SM-6) — 파일 이름만.
signal loaded(result: SaveLoadResult)
signal written(reason: StringName)
signal write_failed(error: BokoError)           # EventManager.save_failed로도 중계. presentation은 EventManager 쪽만(EV-1)
signal read_only_changed(read_only: bool)
signal conflict_detected(copy_name: String)     # 쓰기 직전 지문 불일치 → 충돌 사본(SM-8). 이름만(경로 아님)
const DOC: StringName = &"slot_1"
const DEBOUNCE_MS: int = 30000
const MAX_SAVE_BYTES: int = 4 * 1024 * 1024     # DATA_MODEL §1.5 — 이보다 큰 저장은 쓰지 않는다(SD-T19)
const LOG_CATEGORY: StringName = &"save"
## 보호자용 안내 키(해요체, D-035 — UI_UX_SPEC §10.3·WF-14 §4). Core 카탈로그(P1-C)에 있어야 한다.
const NOTICE_RECOVERED: String = "core.ui.notice.recovered_backup"
const NOTICE_CORRUPT_NEW: String = "core.ui.notice.created_after_corrupt"
const NOTICE_READ_ONLY: String = "core.ui.notice.read_only"
const NOTICE_SAVE_UNAVAILABLE: String = "core.ui.notice.save_unavailable"   # C-2 — 카탈로그 localization/<locale>/save.json
const KEY_SAVE_FAILED: String = "core.ui.toast.save_failed"
const KEY_SAVE_CONFLICT: String = "core.parent.save_conflict"

var _storage: SaveStoragePort
var _clock: ClockPort
var _events: EventManager
var _logger: BokoLog
var _migrator: SaveMigrator

var _data: SaveData = null
var _loaded: bool = false
var _load_result: SaveLoadResult = null
var _fingerprint: String = ""          # SM-10 안전장치: ""(= FP_ABSENT)로 시작
var _read_only_newer: bool = false
var _save_unavailable: bool = false    # C-2 — 이번 실행은 저장하지 않는다(저장 파일을 열 수 없음)
var _conflict: bool = false
var _conflict_suffix: String = ""
var _conflict_name: String = ""
var _read_only_announced: bool = false
var _dirty: bool = false
var _debounce_pending: bool = false
var _debounce_due_msec: int = 0
var _debounce_generation: int = 0      # 즉시 저장이 대기 중인 디바운스를 버릴 때마다 +1(SM-4)
var _armed_generation: int = -1
var _warned_not_loaded: bool = false


## migrator: 생략하면 제품 사슬(SaveMigrator.standard()). 테스트가 전용 단계(v1→v2…)를 넣을 때만 준다(§5.14.7 시그니처 + 선택 인수).
func _init(storage: SaveStoragePort, clock: ClockPort, events: EventManager, logger: BokoLog,
		migrator: SaveMigrator = null) -> void:
	_storage = storage
	_clock = clock
	_events = events
	_logger = logger
	_migrator = migrator if migrator != null else SaveMigrator.standard()


## 부팅 1회(§6.1). 어떤 경우에도 쓸 SaveData가 생긴다(SM-1). 두 번째 호출은 첫 결과를 그대로 돌려준다.
func load_or_create() -> SaveLoadResult:
	if _loaded:
		_warn("load_or_create called again — returning the first result", {"code": "already_loaded"})
		return _load_result
	var result := SaveLoadResult.new()
	var now: int = _clock.unix_now()
	var primary_read: StorageReadResult = _storage.read_text(DOC, SaveStoragePort.Copy.PRIMARY)
	_fingerprint = _storage.get_fingerprint(DOC)    # SM-7 ① — 읽은 직후(손상이어도 그 파일의 실제 지문)
	var primary_bad: bool = false
	var bad_copies: Array[SaveStoragePort.Copy] = []
	var unopenable: Array[String] = []
	var chosen: Dictionary = {}
	for copy: SaveStoragePort.Copy in [SaveStoragePort.Copy.PRIMARY, SaveStoragePort.Copy.TEMP, SaveStoragePort.Copy.BACKUP]:
		var rr: StorageReadResult = primary_read if copy == SaveStoragePort.Copy.PRIMARY else _storage.read_text(DOC, copy)
		if rr.status == &"not_found":
			continue
		if rr.status == &"io_error":
			# C-2: 열 수 없음은 깨짐이 아니다 — 보관하지 않고(복사도 같은 이유로 실패) 그 뒤 사본으로 넘어간다
			result.errors.append(BokoError.make(&"save_io_error", "save file could not be opened", "", {"copy": _copy_label(copy)}))
			unopenable.append(_copy_label(copy))
			continue
		var attempt: Dictionary = _interpret(rr, now)
		if String(attempt["kind"]) == "bad":
			var e: BokoError = attempt["error"]
			e.args["copy"] = _copy_label(copy)
			result.errors.append(e)
			bad_copies.append(copy)
			if copy == SaveStoragePort.Copy.PRIMARY:
				primary_bad = true
			continue
		chosen = attempt
		chosen["copy"] = copy
		break

	if _fingerprint == SaveStoragePort.FP_UNREADABLE and not unopenable.has("primary"):
		unopenable.append("primary")   # 읽기는 됐는데 지문을 못 읽음 — 이 지문으로는 어떤 쓰기도 덮어쓰지 못한다
	if not unopenable.is_empty():
		return _finish_unavailable(result, chosen, now, unopenable)

	# F-01(DATA_MODEL §12.5 "읽지 못한 파일은 보관"): 읽어 본 사본 중 못 쓴 것 전부 — 되살리기 쓰기가 TEMP(1단계)·옛 BACKUP(3단계)을
	# 지우기 전에. 이름은 사본마다 다르다(PRIMARY corrupt-<t> · TEMP corrupt-<t>-tmp · BACKUP corrupt-<t>-bak).
	for copy: SaveStoragePort.Copy in bad_copies:
		_preserve(result, copy, _corrupt_suffix(copy, now))

	if chosen.is_empty():
		_data = SaveData.create_default(now)
		if result.errors.is_empty():
			result.status = &"created_new"   # 파일 없음 — 쓰지 않는다(지문 = FP_ABSENT, 첫 쓰기는 만들기만 — SM-10)
		else:
			result.status = &"created_after_corrupt"
			result.notice_key = NOTICE_CORRUPT_NEW
			_write_primary(&"recovery")
	elif String(chosen["kind"]) == "newer":
		_data = chosen["data"]
		_read_only_newer = true
		result.status = &"read_only_newer"
		result.notice_key = NOTICE_READ_ONLY
	else:
		_data = chosen["data"]
		var copy: SaveStoragePort.Copy = chosen["copy"]
		var from_version: int = int(chosen["from_version"])
		match copy:
			SaveStoragePort.Copy.TEMP:
				result.status = &"recovered_tmp"
				if primary_bad:
					result.notice_key = NOTICE_RECOVERED   # PRIMARY가 없을 뿐이면(5단계 중단 — 손실 없음) 안내하지 않는다
			SaveStoragePort.Copy.BACKUP:
				result.status = &"recovered_backup"
				result.notice_key = NOTICE_RECOVERED
			_:
				result.status = &"loaded"
		if from_version > 0:
			result.migrated_from = from_version
			_preserve(result, copy, "v%d.premigrate.bak" % from_version)   # M-4 — 쓰기 전에 원본 보관
			_write_primary(&"migration")
		elif copy != SaveStoragePort.Copy.PRIMARY:
			_write_primary(&"recovery")

	return _finish_load(result)


## (0.6.0 — ADR-0031) 놀이 친구를 바꾼 뒤: 앞 친구의 메모리 · 지문 · 충돌 · 읽기 전용 상태를 모두 버리고 지금 자리(SaveStoragePort.set_profile)의
## 저장을 처음처럼 읽는다. **부르기 전에 flush** — 여기서는 쓰지 않는다(이미 자리가 바뀌어 앞 친구의 진행을 새 친구 파일에 쓸 수 있다).
func reload() -> SaveLoadResult:
	var was_read_only: bool = is_read_only()
	_cancel_debounce()
	_data = null
	_loaded = false
	_load_result = null
	_fingerprint = ""
	_read_only_newer = false
	_save_unavailable = false
	_conflict = false
	_conflict_suffix = ""
	_conflict_name = ""
	_read_only_announced = false
	_dirty = false
	_debounce_pending = false
	_warned_not_loaded = false
	var result: SaveLoadResult = load_or_create()
	if was_read_only and not is_read_only():
		read_only_changed.emit(false)
	return result


## C-2 저장 안 하는 실행: 읽을 수 있는 최선본(마이그레이션은 메모리에서만 — 보관·쓰기 0) 또는 기본값. 안내 1회(notice_key) + WARN 1회.
func _finish_unavailable(result: SaveLoadResult, chosen: Dictionary, now: int, unopenable: Array[String]) -> SaveLoadResult:
	_save_unavailable = true
	_data = SaveData.create_default(now) if chosen.is_empty() else chosen["data"]
	result.status = &"unavailable"
	result.notice_key = NOTICE_SAVE_UNAVAILABLE
	if not chosen.is_empty():
		result.migrated_from = int(chosen["from_version"])
	_warn("save file could not be opened — playing from the best readable copy, this run will not save",
			{"code": "save_unavailable", "copies": Array(unopenable),
			"source": "default" if chosen.is_empty() else _copy_label(chosen["copy"])})
	return _finish_load(result)


func _finish_load(result: SaveLoadResult) -> SaveLoadResult:
	_loaded = true
	result.read_only = is_read_only()
	_load_result = result
	_info("save loaded", {"status": String(result.status), "migrated_from": result.migrated_from,
			"preserved": Array(result.preserved), "errors": result.errors.size()})
	if is_read_only():
		_announce_read_only()
	loaded.emit(result)
	return result


## 마지막 불러오기의 결과(부팅 · 친구 바꾸기) — 안내 notice_key를 셸이 읽는다. 불러오기 전 null
func get_load_result() -> SaveLoadResult:
	return _load_result


## 메모리 진행의 유일한 출처(SM-1). load_or_create() 전에는 null(SM-10 — 메모리 진행이 없다).
func get_data() -> SaveData:
	return _data


## 읽기 전용 질의. 불러오기 전에는 빈 진행의 보기.
func get_progress_view() -> ProgressView:
	return ProgressView.new(_data)


func has_progress() -> bool:
	return _data != null and _data.has_any_progress()


func is_loaded() -> bool:
	return _loaded


func is_read_only() -> bool:
	return _read_only_newer or _conflict


func has_conflict() -> bool:
	return _conflict


func get_conflict_copy_name() -> String:
	return _conflict_name


## C-2(수정 라운드): 저장 파일을 열 수 없어 이번 실행은 저장하지 않는다(status unavailable). is_read_only()(M-5·SM-8)와 따로 —
## 메인 메뉴의 "새 버전" 문구가 이 경우에 뜨지 않게. 안내는 불러오기 결과의 notice_key 1회.
func is_save_unavailable() -> bool:
	return _save_unavailable


## 30 s 디바운스 시작(이미 대기 중이면 그대로). 읽기 전용(M-5)·저장 안 하는 실행(C-2)이면 쓸 수 없으므로 시작하지 않는다(더러움만 기억).
func mark_dirty(reason: StringName) -> void:
	if not _loaded:
		_warn_not_loaded("mark_dirty")
		return
	_dirty = true
	if _read_only_newer or _save_unavailable or _debounce_pending:
		return
	_debounce_pending = true
	_debounce_due_msec = _clock.now_msec() + DEBOUNCE_MS
	_armed_generation = _debounce_generation
	_debug("dirty", {"reason": String(reason)})


## 즉시 원자적 쓰기. OK | ERR_UNAVAILABLE(읽지 않음 SM-10 · 읽기 전용 SM-2 · 충돌 모드에서 PRIMARY 대신 사본에 쓴 경우)
## | ERR_FILE_ALREADY_IN_USE(이번 호출에서 충돌을 알아챔 — 사본에 씀, SM-8) | ERR_INVALID_DATA(검증 실패) |
## ERR_PARAMETER_RANGE_ERROR(4 MiB 초과) | 포트 오류값. 실패해도 메모리 진행 유지 + write_failed(SM-5).
func save_now(reason: StringName) -> Error:
	if not _loaded:
		_warn_not_loaded("save_now")
		return ERR_UNAVAILABLE
	if _read_only_newer or _save_unavailable:
		return ERR_UNAVAILABLE
	return _write_primary(reason)


## Main이 매 프레임 — 디바운스 만기면 save_now(&"debounce").
func poll() -> void:
	if not _loaded or not _debounce_pending:
		return
	if _armed_generation != _debounce_generation:
		_debounce_pending = false   # 사이에 즉시 저장이 있었다 — 버린다(SM-4)
		return
	if _clock.now_msec() >= _debounce_due_msec:
		_debounce_pending = false
		save_now(&"debounce")


## 종료 요청(SM-9): 더러우면 동기 저장. 읽지 않은 상태 = 아무것도 안 하고 OK(SM-10). 읽기 전용(M-5) = ERR_UNAVAILABLE(SM-2).
## 충돌 모드면 충돌 사본에 쓴다.
func flush() -> Error:
	if not _loaded:
		return OK
	if _read_only_newer or _save_unavailable:
		return ERR_UNAVAILABLE
	if not _dirty and not _debounce_pending:
		return OK
	return save_now(&"flush")


## 편집 원본 to_dict() 결과(`boko.program`). 상한(노드 300·합계 200)은 SaveData.put_draft → mark_dirty.
## 읽기 전용(M-5)이면 메모리에만(SM-2).
func put_draft(stage_id: StringName, program: Dictionary) -> void:
	if not _loaded:
		_warn_not_loaded("put_draft")
		return
	var r: Result = _data.put_draft(String(stage_id), program, _clock.unix_now())
	if not r.ok:
		_warn("draft rejected", {"code": String(r.error.code), "stage_id": String(stage_id)})
		return
	var dropped: PackedStringArray = r.value
	if not dropped.is_empty():
		_info("oldest drafts dropped", {"code": "draft_trimmed", "count": dropped.size()})
	mark_dirty(&"draft")


## 없음 = {}. 해석(from_dict) 실패 처리는 StageManager — 데이터는 지우지 않는다.
func get_draft(stage_id: StringName) -> Dictionary:
	if _data == null:
		return {}
	return _data.get_draft_program(String(stage_id))


func set_last_location(world_id: StringName, anchor: StringName, stage_id: StringName = &"") -> void:
	if not _loaded:
		_warn_not_loaded("set_last_location")
		return
	_data.set_last_location(String(world_id), String(anchor), String(stage_id))
	mark_dirty(&"last_location")


## 보호자 「진행 처음부터」(DATA_MODEL §12.1): 현재 slot_1.json을 slot_1.reset-<unix>.json으로 보관(최근 1개) → 새 SaveData 원자 쓰기.
## 실패 code: &"save_unavailable"(args.error = ERR_UNAVAILABLE — 읽지 않음 SM-10 · 읽기 전용) | &"save_reset_preserve_failed" |
##           &"save_reset_write_failed"(args.error = 쓰기 오류값). 닉네임도 지운다(새 프로필).
func reset_progress() -> Result:
	if not _loaded:
		_warn_not_loaded("reset_progress")
		return Result.failure_code(&"save_unavailable", "reset_progress before load_or_create", "", {"error": ERR_UNAVAILABLE})
	if is_read_only() or _save_unavailable:
		return Result.failure_code(&"save_unavailable", "reset_progress in read-only mode", "", {"error": ERR_UNAVAILABLE})
	var now: int = _clock.unix_now()
	if _storage.exists(DOC, SaveStoragePort.Copy.PRIMARY):
		var perr: Error = _storage.preserve_copy(DOC, SaveStoragePort.Copy.PRIMARY, "reset-%d" % now)
		if perr != OK:
			_error("reset: could not preserve the current save", {"code": "save_reset_preserve_failed", "error": perr})
			return Result.failure_code(&"save_reset_preserve_failed", "could not preserve current save", "", {"error": perr})
	var previous: SaveData = _data
	_data = SaveData.create_default(now)
	var err: Error = _write_primary(&"reset")
	if err != OK:
		if not _conflict:
			_data = previous
		return Result.failure_code(&"save_reset_write_failed", "reset write failed", "", {"error": err})
	return Result.success()


# ---------------------------------------------------------------- 내부

## 읽은 사본 하나 해석 → {"kind": "ok"|"newer"|"bad", "data": SaveData, "from_version": int(0 = 그대로), "error": BokoError}
func _interpret(rr: StorageReadResult, now: int) -> Dictionary:
	if rr.status == &"too_large":
		return _bad(&"save_too_large", "save file larger than %d bytes" % MAX_SAVE_BYTES)
	if rr.status != &"ok":
		return _bad(&"save_io_error", "save file could not be read")
	if rr.text.to_utf8_buffer().size() > MAX_SAVE_BYTES:
		return _bad(&"save_too_large", "save file larger than %d bytes" % MAX_SAVE_BYTES)
	var j := JSON.new()
	if j.parse(rr.text) != OK:
		return _bad(&"save_corrupt", "save file is not valid JSON (line %d)" % (j.get_error_line() + 1))
	if typeof(j.data) != TYPE_DICTIONARY:
		return _bad(&"save_corrupt", "save file top level is not an object")
	var raw: Dictionary = j.data
	if String(raw.get("format", "")) != SaveData.FORMAT:
		return _bad(&"save_bad_format", "format is not %s" % SaveData.FORMAT)
	var version: int = SchemaMigrator.version_of(raw)
	if version <= 0:
		return _bad(&"save_bad_format", "schema_version missing or not an integer")
	if version > _migrator.current_version:
		var best: Result = SaveData.from_dict(raw)   # 더 새 버전 — 아는 만큼만 읽어 메모리에서 논다(M-5)
		var newer_data: SaveData = best.value if best.ok else SaveData.create_default(now)
		return {"kind": "newer", "data": newer_data, "from_version": 0, "error": null}
	var from_version: int = 0
	if version < _migrator.current_version:
		var m: Result = _migrator.migrate(raw, now)
		if not m.ok:
			return _bad(&"save_migration_failed", m.error.message)
		raw = m.value
		from_version = version
	var parsed: Result = SaveData.from_dict(raw)
	if not parsed.ok:
		var e := BokoError.make(&"save_invalid", parsed.error.message, "", {"field": parsed.error.args.get("field", "")})
		return {"kind": "bad", "data": null, "from_version": 0, "error": e}
	for w: BokoError in parsed.warnings:
		_warn("save loaded with a dropped entry", {"code": String(w.code), "field": String(w.args.get("field", ""))})
	return {"kind": "ok", "data": parsed.value, "from_version": from_version, "error": null}


func _bad(code: StringName, message: String) -> Dictionary:
	return {"kind": "bad", "data": null, "from_version": 0, "error": BokoError.make(code, message)}


## PRIMARY 쓰기 공통 경로(불러오기 안의 복구·마이그레이션 쓰기와 save_now 모두 — SM-7). 충돌 모드면 사본에.
func _write_primary(reason: StringName) -> Error:
	_data.updated_at = _clock.unix_now()
	_data.core_version = CoreInfo.CORE_VERSION
	var issues: Array[Dictionary] = _data.validate()
	if not issues.is_empty():
		var field: String = String(issues[0].get("field", ""))
		_report_failure(BokoError.make(&"save_invalid", "in-memory save failed validation at '%s'" % field,
				KEY_SAVE_FAILED, {"field": field, "reason": String(reason)}))
		return ERR_INVALID_DATA
	var text: String = JSON.stringify(_data.to_dict(), "  ")
	if text.to_utf8_buffer().size() > MAX_SAVE_BYTES:
		_report_failure(BokoError.make(&"save_too_large", "save would exceed %d bytes" % MAX_SAVE_BYTES,
				KEY_SAVE_FAILED, {"reason": String(reason)}))
		return ERR_PARAMETER_RANGE_ERROR
	if _conflict:
		return _write_conflict_copy(text, reason)
	var err: Error = _storage.write_text_atomic(DOC, text, _fingerprint)
	if err == OK:
		_fingerprint = _storage.get_fingerprint(DOC)    # SM-7 ② — 성공한 쓰기마다 그 직후
		_dirty = false
		_cancel_debounce()
		_info("saved", {"reason": String(reason)})
		written.emit(reason)
		return OK
	if err == ERR_FILE_ALREADY_IN_USE:
		if _storage.get_fingerprint(DOC) == SaveStoragePort.FP_UNREADABLE:
			# C-2: 열 수 없음 ≠ 충돌 — 실행 중에 PRIMARY가 열리지 않게 됨(백신·권한). 덮어쓰지 않았고 기억한 지문도 그대로 둔다:
			# 다시 열리면 다음 저장이 대조를 거쳐 쓰고, 그사이 남이 바꿨으면 그때 충돌로 잡는다.
			_report_failure(BokoError.make(&"save_write_failed", "save file could not be opened — not saved (not a conflict)",
					KEY_SAVE_FAILED, {"error": ERR_FILE_CANT_OPEN, "reason": String(reason), "cause": "unreadable"}))
			return ERR_FILE_CANT_OPEN
		_enter_conflict(text, reason)                    # SM-7 ③ → SM-8
		return ERR_FILE_ALREADY_IN_USE
	_remember_after_failed_write(text)                   # SM-7 ④(C-1) — 자기 실패를 충돌로 오인하지 않되 남의 지문은 받지 않는다
	_report_failure(BokoError.make(&"save_write_failed", "save write failed (error %d)" % err, KEY_SAVE_FAILED,
			{"error": err, "reason": String(reason)}))
	return err


## SM-7 ④(수정 라운드 C-1 — 검토 A-02): 쓰기가 실패한 뒤 지문을 다시 기억하는 것은 **디스크 내용이 방금 쓰려던 바이트와 같을 때만**.
## 1~4단계 실패는 PRIMARY를 바꾸지 않으므로 그때의 "지금 지문"이 기억과 다르면 남의 쓰기다 — 받아들이면 다음 저장이 그 진행을
## 충돌 사본 없이 덮는다. 그래서 다르면 이전 지문을 그대로 둔다(→ 다음 쓰기가 SM-8로 잡는다). 받아들이는 경우:
##   - PRIMARY = 방금 쓰려던 바이트(5단계 rename이 실제로는 됐는데 실패로 보고됨) → 그 PRIMARY의 지문(읽기 앞뒤 지문이 같을 때만)
##   - PRIMARY 없음 + TEMP = 방금 쓰려던 바이트(5단계가 끝내 실패 — §5.4 표, 손실 없음) → FP_ABSENT(다음 쓰기는 만들기만)
## 지문 형식("<size>:<mtime>:<sha256>")을 여기서 풀지 않는다 — application은 해시를 쓰지 않으므로 포트 읽기로 내용을 비교한다.
func _remember_after_failed_write(text: String) -> void:
	var current: String = _storage.get_fingerprint(DOC)
	if current == _fingerprint or current == SaveStoragePort.FP_UNREADABLE:
		return
	if current == SaveStoragePort.FP_ABSENT:
		var tmp: StorageReadResult = _storage.read_text(DOC, SaveStoragePort.Copy.TEMP)
		if tmp.status == &"ok" and tmp.text == text:
			_fingerprint = current
		return
	var rr: StorageReadResult = _storage.read_text(DOC, SaveStoragePort.Copy.PRIMARY)
	if rr.status == &"ok" and rr.text == text and _storage.get_fingerprint(DOC) == current:
		_fingerprint = current
		return
	_warn("save write failed and the save file changed meanwhile — keeping the last fingerprint (next save will not overwrite it)",
			{"code": "save_fingerprint_kept"})


func _enter_conflict(text: String, reason: StringName) -> void:
	_conflict = true
	_conflict_suffix = "conflict-%d" % _clock.unix_now()
	_conflict_name = SaveFileNames.base_name(SaveFileNames.aside_name(DOC, _conflict_suffix))
	_warn("save conflict: another writer changed the save — this run's progress goes to a separate copy",
			{"code": "save_conflict", "copy": _conflict_name, "reason": String(reason)})
	var aerr: Error = _storage.write_aside(DOC, _conflict_suffix, text)
	if aerr == OK:
		_dirty = false
		_cancel_debounce()
	_announce_read_only()
	conflict_detected.emit(_conflict_name)
	if _events != null:
		_events.save_failed.emit(BokoError.make(&"save_conflict", "save conflict — progress kept in a separate copy",
				KEY_SAVE_CONFLICT, {"copy": _conflict_name}))
	if aerr != OK:
		# F-02: 사본마저 못 썼다 = 이 실행의 진행이 어디에도 없다 → 이 호출에서 바로 SM-5(write_failed + save_failed + ERROR).
		# 더러움이 남아 다음 저장 시점(디바운스·flush)이 같은 사본을 다시 시도한다(_write_conflict_copy).
		_report_failure(BokoError.make(&"save_write_failed", "conflict copy write failed (error %d)" % aerr, KEY_SAVE_FAILED,
				{"error": aerr, "reason": String(reason)}))


## 충돌 모드의 저장 — 이번 실행 동안 같은 이름을 계속 갱신(SM-8). PRIMARY는 쓰지 않으므로 ERR_UNAVAILABLE.
func _write_conflict_copy(text: String, reason: StringName) -> Error:
	var aerr: Error = _storage.write_aside(DOC, _conflict_suffix, text)
	if aerr != OK:
		_report_failure(BokoError.make(&"save_write_failed", "conflict copy write failed (error %d)" % aerr,
				KEY_SAVE_FAILED, {"error": aerr, "reason": String(reason)}))
		return aerr
	_dirty = false
	_cancel_debounce()
	_debug("conflict copy updated", {"reason": String(reason)})
	return ERR_UNAVAILABLE


## SM-5: 메모리 유지, write_failed + events.save_failed, ERROR 로그. 다음 저장 시점(디바운스·flush·즉시 저장)에 다시 시도한다
## — 쓰지 못한 진행이 메모리에 있으므로 더러움으로 표시한다.
func _report_failure(e: BokoError) -> void:
	_dirty = true
	_error(e.message, {"code": String(e.code), "error": e.args.get("error", OK), "reason": e.args.get("reason", "")})
	write_failed.emit(e)
	if _events != null:
		_events.save_failed.emit(e)


func _preserve(result: SaveLoadResult, copy: SaveStoragePort.Copy, suffix: String) -> void:
	var err: Error = _storage.preserve_copy(DOC, copy, suffix)
	var file_name: String = SaveFileNames.base_name(SaveFileNames.preserve_name(DOC, suffix))
	if err == OK:
		result.preserved.append(file_name)
	else:
		_error("could not preserve a save copy", {"code": "save_preserve_failed", "file": file_name, "error": err})


func _cancel_debounce() -> void:
	if _debounce_pending:
		_debounce_generation += 1
	_debounce_pending = false


func _announce_read_only() -> void:
	if _read_only_announced:
		return
	_read_only_announced = true
	read_only_changed.emit(true)


func _warn_not_loaded(api: String) -> void:
	if _warned_not_loaded:
		return
	_warned_not_loaded = true
	_warn("save API called before load_or_create — ignored (SM-10)", {"code": "not_loaded", "api": api})


## 손상본 보관 접미(F-01): PRIMARY = "corrupt-<t>"(DATA_MODEL §12.1 이름 그대로), TEMP·BACKUP = "corrupt-<t>-tmp"·"corrupt-<t>-bak".
static func _corrupt_suffix(copy: SaveStoragePort.Copy, now: int) -> String:
	match copy:
		SaveStoragePort.Copy.TEMP:
			return "corrupt-%d-tmp" % now
		SaveStoragePort.Copy.BACKUP:
			return "corrupt-%d-bak" % now
	return "corrupt-%d" % now


static func _copy_label(copy: SaveStoragePort.Copy) -> String:
	match copy:
		SaveStoragePort.Copy.BACKUP:
			return "backup"
		SaveStoragePort.Copy.TEMP:
			return "temp"
	return "primary"


func _debug(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.debug(LOG_CATEGORY, message, data)


func _info(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.info(LOG_CATEGORY, message, data)


func _warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(LOG_CATEGORY, message, data)


func _error(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.error(LOG_CATEGORY, message, data)
