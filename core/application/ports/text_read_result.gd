class_name TextReadResult
extends RefCounted
## ModuleSourcePort.read_text()·CoreDataPort 읽기의 결과 (ARCHITECTURE §5.5).
var status: StringName = &"not_found"   # &"ok" | &"not_found" | &"too_large" | &"io_error"
var text: String = ""
