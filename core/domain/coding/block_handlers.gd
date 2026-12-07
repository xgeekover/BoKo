class_name BlockHandlers
extends RefCounted
## [P3 단계 0 — Core 처리기 표] CODING_ENGINE §2.4 표를 옮긴 값(DATA_MODEL §4.3 `execution` 검증 기준 — REG 규칙이 이 표로 판정).
## 키 = ExecutionSpec `kind`, 값 = 그 kind의 `command`·`op`·`sensor` 허용 값 목록(DATA_MODEL §4.4 Enum과 같음).
## 처리기 키(BlockRegistry.handler_of)는 §2.4 표의 "처리기 키" 열이다(예: &"command.move", `if`·`if_else` = &"control.if").
## 쓰는 쪽(REG 규칙·VM 처리기) 구현 = P3-A·P3-E.

const KNOWN: Dictionary = {
	&"command": [&"move", &"turn", &"jump", &"interact", &"wait"],
	&"control": [&"repeat_times", &"repeat_until", &"repeat_forever", &"if", &"if_else"],
	&"sensor": [&"blocked", &"item", &"goal"],
	&"function": [&"define", &"call"],
	&"variable": [&"set", &"change"],
	&"expression": [&"literal", &"variable", &"add", &"subtract", &"multiply", &"less", &"equal", &"greater",
			&"and", &"or", &"not"],
}
