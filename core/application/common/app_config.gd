class_name AppConfig
extends RefCounted
## 조립 설정 (ARCHITECTURE §4.2). CompositionRoot.build(config)가 읽는다. 필드만 — 동작 없음.

var profile: StringName = &"release"   # &"release" | &"debug" | &"dev_scene" | &"test" | &"bench"
var save_root: String = "user://"       # 테스트·F6 단독 실행은 user://dev/ 등으로 분리
var module_roots: PackedStringArray = ["res://modules"]
var enable_file_log: bool = true
var random_seed: int = 0                # presentation 난수의 유일한 출처. 0 = 시작 시 한 번 정함. 테스트는 고정(DT-4)
# 로그 싱크: profile == &"test"면 ERROR도 push_error를 부르지 않는 기록 전용 경로(MemoryLogSink)만(AR3-021, ADR-0028).
# --- 월드 단독 실행·개발용(MODULE_SYSTEM §8.1, REQ-MOD-015) — PlatformPort.get_user_args()의 "--" 뒤 인수에서 채운다 ---
var module_filter: PackedStringArray = []        # 비면 전부. 예: ["sky_garden"]
var include_filter_dependencies: bool = true     # 필터 모듈의 필수 의존 모듈도 함께 등록
var start_route: StringName = &""                # 예: &"hub" | &"stage:<stage_id>" — 메인 메뉴를 건너뜀
var dev_save: bool = false                       # true면 save_root = "user://dev/"
var dev_unlock_all: bool = false                 # 디버그 빌드에서만 효과
