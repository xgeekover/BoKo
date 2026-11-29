@abstract
class_name AssetLoaderPort
extends RefCounted
## 자원 로딩 (ARCHITECTURE §5.9 — 구현 ResourceManager, 수명 규칙 RM-1~RM-8 §5.14.6).
signal load_finished(request_id: int, path: String, ok: bool)   # 요청한 호출 안이 아니라 다음 poll()에서(RM-3)
const SCOPE_CORE: StringName = &"core"
const SCOPE_STAGE: StringName = &"stage"


## &"world:<module_id>" — 호출자가 범위 문자열을 조립하지 않는다(§5.14.6).
static func world_scope(module_id: StringName) -> StringName:
	return StringName("world:" + String(module_id))


## AssetRef(모듈 상대 경로) 또는 Core 자산 키 → res:// 경로 또는 "procedural:<key>"
@abstract func resolve(ref: String, module_root: String) -> String
@abstract func load_now(path: String, scope: StringName) -> Resource
@abstract func request_async(path: String, scope: StringName) -> int     # request_id
@abstract func poll() -> void                                            # Main이 매 프레임 호출
@abstract func get_loaded(path: String) -> Resource
@abstract func release_scope(scope: StringName) -> void                  # &"world:<id>" | &"stage"
## 계측(테스트·PT-01용 — 디버그·벤치 빌드에서만 값을 채우고 릴리스는 빈 값): 범위에 쥔 경로 목록, 경로별 로드 횟수
@abstract func list_scope(scope: StringName) -> PackedStringArray
@abstract func get_load_counts() -> Dictionary                           # path → int (실제 디스크 로드 횟수)
