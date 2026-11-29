@abstract
class_name LogSinkPort
extends RefCounted
## 로그 싱크 (ARCHITECTURE §5.10, ADR-0028). 구현: FileLogSink·ConsoleLogSink(infrastructure/logging),
## 테스트 MemoryLogSink(tests/support). level = BokoLog.Level 값.
@abstract func write(level: int, category: StringName, message: String, data: Dictionary) -> void
