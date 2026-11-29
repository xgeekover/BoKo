class_name HookScriptProbe
extends RefCounted
## ModuleProbePort.probe_hook_script()의 결과 (ARCHITECTURE §5.13, MODULE_SYSTEM §5.2).
var loaded: bool = false            # 컴파일 성공(깨진 스크립트도 load()는 non-null → 오류 수·can_instantiate로 판정)
var extends_base: bool = false      # S-5
var is_abstract: bool = false       # S-6
var can_instantiate: bool = false   # S-6
var error: BokoError = null
