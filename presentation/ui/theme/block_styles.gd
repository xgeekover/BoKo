class_name BlockStyles
extends RefCounted
## 블록 카테고리 색 표(UI_UX_SPEC §7.2 · §7.8 BlockStyles 자리 — Queen D-061 CR-F2). 블록 모양은 StyleBox로 표현되지 않아 BlockView가 이 표에서
## 색을 읽어 직접 그린다. UX-A05(test_token_contrast_ratios)가 **이 표의 값**으로 글자 대비·색각 모사 ΔE를 잰다(정본 사본이 아니라 코드 값).
## 바탕(윗면) · 옆면(바탕 × 0.75) · 글자색(대비 ≥ 4.5 쪽 고정 — loop·logic만 흰 글자). 감지(sensor)는 condition의 옅은 변형(§5.1).

const CATEGORY_FILL: Dictionary = {
	&"motion": Color("#4FA8FF"), &"action": Color("#FFD43B"), &"loop": Color("#7448E0"), &"condition": Color("#FF6FA8"),
	&"function": Color("#2FBF71"), &"variable": Color("#FF8A3D"), &"math": Color("#9FE8FF"), &"logic": Color("#4F5D75"),
}
const CATEGORY_SIDE: Dictionary = {
	&"motion": Color("#3B7EBF"), &"action": Color("#BF9F2C"), &"loop": Color("#5736A8"), &"condition": Color("#BF537E"),
	&"function": Color("#238F55"), &"variable": Color("#BF682E"), &"math": Color("#77AEBF"), &"logic": Color("#3B4658"),
}
const SENSOR_FILL := Color("#FFB3D0")
const SENSOR_SIDE := Color("#BF869C")
const WHITE_TEXT: Array[StringName] = [&"loop", &"logic"]
## 색 구분 이름(UX-A05 — 카테고리 8 + 감지 1 = 9색)
const SENSOR: StringName = &"sensor"


## 9색 이름(카테고리 8 + sensor)
static func names() -> Array[StringName]:
	var out: Array[StringName] = []
	for k: Variant in CATEGORY_FILL.keys():
		out.append(k as StringName)
	out.append(SENSOR)
	return out


## 윗면 색(이름 = 카테고리 또는 sensor). 모르면 비활성 바탕
static func fill_of(style_name: StringName) -> Color:
	if style_name == SENSOR:
		return SENSOR_FILL
	return CATEGORY_FILL.get(style_name, UiTokens.DISABLED_BG)


## 옆면 색
static func side_of(style_name: StringName) -> Color:
	if style_name == SENSOR:
		return SENSOR_SIDE
	return CATEGORY_SIDE.get(style_name, fill_of(style_name).darkened(0.25))


## 블록 글자색(loop·logic = 흰 글자, 그 밖 잉크)
static func text_of(style_name: StringName) -> Color:
	return UiTokens.PAPER if WHITE_TEXT.has(style_name) else UiTokens.INK


## 블록 정의(카테고리·유형) → 색 이름(감지 유형 = sensor)
static func style_name(category: StringName, block_type: StringName) -> StringName:
	return SENSOR if block_type == &"sensor" else category
