class_name SlotAddress
extends RefCounted
## 값 객체 — 블록이 들어갈 자리(CODING_ENGINE §3.2). ProgramModel(편집 연산·drop_targets·커서 ED-CUR)이 만들고 읽는다.
## slot ∈ 루트 main·functions / 문장 슬롯 body·then·else / 식 슬롯 condition·value·left·right·operand / 입력 식 `input:<name>`.
## 문장 목록은 index(0…n, 그 사이 틈), 식 자리는 index = -1.

var parent_id: String = ""      # "" = 루트
var slot: StringName = &""
var index: int = -1
