class_name UpdateService
extends RefCounted
## 새 버전 알리기와 바꾸기의 순서(ADR-0033 · 사용자 요청 2026-12-26). 화면은 이 서비스만 본다.
##   IDLE → check() → CHECKING → NONE(없음 · 확인 못 함 = last_error) | OFFER
##   OFFER → start() → DOWNLOADING → UNPACKING → RESTARTING(restart_requested — App이 T16으로 저장하고 끈다)
##   받기 · 확인 · 풀기가 안 되면 OFFER로 돌아가고 last_error에 까닭. 게임 파일은 그때까지 하나도 바뀌지 않는다.
## 확인은 켤 때 한 번(App — 메인 메뉴가 열린 뒤), 보호자 공간 「지금 확인하기」. `parental.check_updates`가 꺼져 있으면 켤 때 확인하지 않는다.
## 포트가 없으면(디버그 · 벤치 · 시험) is_supported() = false — 아무것도 하지 않고 화면에도 나오지 않는다.

signal changed()
signal restart_requested()

enum Stage { IDLE, CHECKING, NONE, OFFER, DOWNLOADING, UNPACKING, RESTARTING }

const LIST_MAX_BYTES: int = 1024 * 1024
const MANIFEST_MAX_BYTES: int = 64 * 1024
const LOG_CATEGORY: StringName = &"boot"

var _port: UpdatePort
var _settings: SettingsService
var _platform: PlatformPort
var _logger: BokoLog
var _current: SemVer
var _stage: Stage = Stage.IDLE
var _offer: UpdateOffer = null
var _error: StringName = &""
var _wanted: String = ""              # 받는 중인 목록의 버전
var _put_off: bool = false            # 「나중에」 — 이번에 켠 동안은 카드를 다시 보이지 않는다


func _init(port: UpdatePort, settings: SettingsService, platform: PlatformPort, logger: BokoLog, current: SemVer = null) -> void:
	_port = port
	_settings = settings
	_platform = platform
	_logger = logger
	_current = current if current != null else CoreInfo.core_version()
	if _port != null:
		_port.text_ready.connect(_on_text)
		_port.download_ended.connect(_on_downloaded)
		_port.unpack_ended.connect(_on_unpacked)


func is_supported() -> bool:
	return _port != null


func stage() -> Stage:
	return _stage


func offer() -> UpdateOffer:
	return _offer


## 마지막에 안 된 까닭: &"" | &"check_failed" | &"download_failed" | &"bad_file" | &"no_space" | &"start_failed"
func last_error() -> StringName:
	return _error


func is_enabled() -> bool:
	return is_supported() and bool(_settings.get_settings().get_value("parental", "check_updates"))


func current_version() -> String:
	return str(_current)


## 이 컴퓨터에서 바꿀 수 없는 까닭(포트의 install_block · 이 운영체제의 꾸러미가 없으면 &"not_here"). &"" = 바꿀 수 있다
func block_reason() -> StringName:
	if _port == null or _offer == null or not _offer.has_file():
		return &"not_here"
	return _port.install_block()


## 메인 메뉴에 「새 버전이 나왔어」를 보일까
func should_show_card() -> bool:
	return _offer != null and _stage == Stage.OFFER and not _put_off


func put_off() -> void:
	_put_off = true
	changed.emit()


## 켤 때 한 번(App): 지난번 바꾸기의 뒤를 치우고, 켜져 있으면 확인한다. 돌려주는 값 = 지난번 결과(&"" | &"updated" | &"failed")
func on_started() -> StringName:
	if _port == null:
		return &""
	var last: StringName = _port.last_result()
	_port.clean_up()
	if is_enabled():
		check()
	return last


## 새 버전을 확인한다. 이미 하는 일이 있거나 새 버전을 찾아 두었으면 그대로 둔다
func check() -> void:
	if _port == null or not (_stage == Stage.IDLE or _stage == Stage.NONE):
		return
	_error = &""
	_wanted = ""
	_move(Stage.CHECKING)
	_port.fetch_text(_port.releases_url(), LIST_MAX_BYTES)


## 내려받고 바꾸기 시작(보호자 확인을 거친 화면이 부른다). 바꿀 수 없는 컴퓨터면 false
func start() -> bool:
	if _stage != Stage.OFFER or block_reason() != &"":
		return false
	_error = &""
	_move(Stage.DOWNLOADING)
	_port.download(_port.file_url(_offer.version, _offer.file_name), _offer.file_name, _offer.size)
	return true


## 받는 중이면 그만둔다(풀기부터는 곧 끝나므로 멈추지 않는다)
func cancel() -> void:
	if _stage == Stage.DOWNLOADING:
		_port.cancel()
		_move(Stage.OFFER)


## 0.0 ~ 1.0
func progress() -> float:
	if _stage == Stage.DOWNLOADING:
		return clampf(float(_port.downloaded_bytes()) / float(maxi(1, _offer.size)), 0.0, 1.0)
	return 1.0 if _stage == Stage.UNPACKING or _stage == Stage.RESTARTING else 0.0


func poll() -> void:
	if _port != null:
		_port.poll()


## 끌 때(App)
func close() -> void:
	if _port != null:
		_port.close()


# ------------------------------------------------------------------------------------------------
func _on_text(url: String, ok: bool, text: String) -> void:
	if _stage != Stage.CHECKING:
		return
	if not ok:
		_not_found(&"check_failed", "no answer")
		return
	if _wanted == "":
		if url != _port.releases_url():
			return
		var j := JSON.new()
		if j.parse(text) != OK or typeof(j.data) != TYPE_ARRAY:
			_not_found(&"check_failed", "release list was not a list")
			return
		_wanted = UpdateDocs.newest_version(j.data, _current)
		if _wanted == "":
			_not_found(&"", "this is the newest version")
			return
		_port.fetch_text(_port.file_url(_wanted, UpdateDocs.manifest_name(_wanted)), MANIFEST_MAX_BYTES)
		return
	var envelope: Dictionary = UpdateDocs.read_envelope(text)
	if envelope.is_empty() or not _port.is_signed(String(envelope["payload"]), String(envelope["signature"])):
		_not_found(&"check_failed", "update list is not signed by BoKo")
		return
	var r: Result = UpdateDocs.read_offer(String(envelope["payload"]), _wanted, _current, _platform.get_os_family())
	if not r.ok:
		_not_found(&"check_failed", r.error.message)
		return
	_offer = r.value
	_log("new version found", {"version": _offer.version})
	_move(Stage.OFFER)


func _not_found(error: StringName, why: String) -> void:
	_error = error
	_log("update check ended", {"why": why})
	_move(Stage.NONE)


func _on_downloaded(code: StringName) -> void:
	if _stage != Stage.DOWNLOADING:
		return
	if code != &"":
		_back_to_offer(code)
		return
	_move(Stage.UNPACKING)
	_port.unpack(_offer.file_name, _offer.sha256)


func _on_unpacked(code: StringName) -> void:
	if _stage != Stage.UNPACKING:
		return
	if code == &"" and _port.start_swap(current_version()) != OK:
		code = &"start_failed"
	if code != &"":
		_back_to_offer(code)
		return
	_log("new version is ready — restarting", {"version": _offer.version})
	_move(Stage.RESTARTING)
	restart_requested.emit()


func _back_to_offer(code: StringName) -> void:
	_error = code
	_log("update stopped — this version stays", {"why": String(code)})
	_move(Stage.OFFER)


func _move(to: Stage) -> void:
	_stage = to
	changed.emit()


func _log(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.info(LOG_CATEGORY, message, data)
