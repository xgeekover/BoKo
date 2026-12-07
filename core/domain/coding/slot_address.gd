class_name SlotAddress
extends RefCounted
## [P3 단계 0 스텁 — 값 객체, 구현 P3-A] 블록이 들어갈 자리(CODING_ENGINE §3.2).
## slot ∈ 루트 main·functions / 문장 슬롯 body·then·else / 식 슬롯 condition·value·left·right·operand / 입력 식 `input:<name>`.
## 문장 목록은 index(0…n, 그 사이 틈), 식 자리는 index = -1.

var parent_id: String = ""      # "" = 루트
var slot: StringName = &""
var index: int = -1
