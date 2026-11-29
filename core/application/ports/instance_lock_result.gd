class_name InstanceLockResult
extends RefCounted
## PlatformPort.acquire_instance_lock()의 결과 (ARCHITECTURE §5.8, v0.5 QD-13).
var status: StringName = &"unavailable"   # &"acquired" | &"acquired_stale" | &"held" | &"unavailable"
var holder_started_unix: int = 0          # held일 때 다른 인스턴스의 시작 시각(로그용 — 개인정보 아님)
var error: BokoError = null
