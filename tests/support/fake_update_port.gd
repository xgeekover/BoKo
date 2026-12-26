class_name FakeUpdatePort
extends UpdatePort
## [테스트 대역 — tests/support 전용] UpdatePort(ADR-0033) 대역: 인터넷 · 파일 · 프로세스 0. 답은 시험이 answer_* 로 준다. 부른 것은 calls에 남는다.

const LIST_URL: String = "list"

var calls: Array[String] = []
var signed: bool = true
var block: StringName = &""
var bytes: int = 0
var swap_error: Error = OK
var last: StringName = &""


## 새 버전 하나가 공개된 목록 글
static func list_of(version: String, with_manifest: bool = true) -> String:
	return JSON.stringify([{"tag_name": "core-v" + version, "draft": false, "prerelease": true,
			"assets": [{"name": UpdateDocs.manifest_name(version)}] if with_manifest else []}])


## 겉봉째의 업데이트 목록 글
static func manifest_of(version: String, os_family: StringName = &"windows", size: int = 55000000,
		notes: Dictionary = {"ko": ["새 음악", "아이마다 자기 기록"], "en": ["New music"]}) -> String:
	var payload: Dictionary = {"format": "boko.update", "schema_version": 1, "version": version,
			"packages": {String(os_family): {"name": UpdateDocs.package_name(version, os_family), "size": size, "sha256": "a".repeat(64)}},
			"notes": notes}
	return JSON.stringify({"payload": JSON.stringify(payload), "signature": "c2ln"})


## 확인이 끝까지 가도록 두 글을 차례로 답한다
func answer_new(version: String) -> void:
	text_ready.emit(LIST_URL, true, list_of(version))
	text_ready.emit(file_url(version, UpdateDocs.manifest_name(version)), true, manifest_of(version))


func releases_url() -> String:
	return LIST_URL


func file_url(version: String, file_name: String) -> String:
	return "files/%s/%s" % [version, file_name]


func fetch_text(url: String, _max_bytes: int) -> void:
	calls.append("fetch:" + url)


func is_signed(_payload: String, _signature: String) -> bool:
	return signed


func install_block() -> StringName:
	return block


func download(url: String, _file_name: String, _size: int) -> void:
	calls.append("download:" + url)


func downloaded_bytes() -> int:
	return bytes


func unpack(file_name: String, _sha256: String) -> void:
	calls.append("unpack:" + file_name)


func start_swap(from_version: String) -> Error:
	calls.append("swap:" + from_version)
	return swap_error


func cancel() -> void:
	calls.append("cancel")


func close() -> void:
	calls.append("close")


func last_result() -> StringName:
	return last


func clean_up() -> void:
	calls.append("clean_up")


func poll() -> void:
	pass
