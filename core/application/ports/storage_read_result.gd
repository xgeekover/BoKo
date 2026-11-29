class_name StorageReadResult
extends RefCounted
## SaveStoragePort.read_text()의 결과 (ARCHITECTURE §5.4).
var status: StringName = &"not_found"   # &"ok" | &"not_found" | &"too_large" | &"io_error"
var text: String = ""
var modified_unix: int = 0
