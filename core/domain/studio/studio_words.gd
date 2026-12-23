class_name StudioWords
extends RefCounted
## 스튜디오 글 — 이름 낱말 카드(STUDIO.md 3.6절: 꾸미는 말 10 × 장소 10, 직접 쓰지 않는다)와 스테이지 글 키를 고르는 규칙. 글자는 카탈로그(localization/*/studio.json)에만 있다.

const LOOKS: Array[StringName] = [&"sparkly", &"winding", &"secret", &"above_clouds", &"cool", &"fun", &"quiet", &"big", &"rainbow", &"sleepy"]
const PLACES: Array[StringName] = [&"maze", &"treasure_path", &"bridge", &"garden", &"factory", &"forest_path", &"seaside", &"sky_path",
		&"playground", &"cave"]

const TITLE_KEY: String = "core.studio.title"             # "{look} {place}"
const UNTITLED_KEY: String = "core.studio.untitled"
const SUCCESS_KEY: String = "core.studio.success"


static func is_title(look: StringName, place: StringName) -> bool:
	return LOOKS.has(look) and PLACES.has(place)


static func title_key(look: StringName, place: StringName) -> String:
	return TITLE_KEY if is_title(look, place) else UNTITLED_KEY


## 제목 자리표시자 → 글 키(LocText.set_key의 key_arg_names = ["look", "place"]). 이름이 없으면 {}
static func title_args(look: StringName, place: StringName) -> Dictionary:
	return {"look": "core.studio.look.%s" % look, "place": "core.studio.place.%s" % place} if is_title(look, place) else {}


## 미션 한 줄 = 켜진 목표의 조합(예: core.studio.brief.flag_gem). goals = StudioBoard.GOALS 순서의 켜진 것
static func brief_key(goals: Array[StringName]) -> String:
	if goals.is_empty():
		return "core.studio.brief.none"
	return "core.studio.brief." + "_".join(PackedStringArray(goals.map(func(g: StringName) -> String: return String(g))))
