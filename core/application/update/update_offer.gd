class_name UpdateOffer
extends RefCounted
## 새 버전 하나(ADR-0033) — 서명을 확인한 업데이트 목록에서 읽은 값만 담는다(UpdateDocs.read_offer).

var version: String = ""
var file_name: String = ""        # 이 컴퓨터에 맞는 꾸러미. "" = 이 운영체제의 꾸러미가 없다(알리기만 한다)
var size: int = 0                 # 바이트
var sha256: String = ""
var notes: Dictionary = {}        # 언어 → Array[String](새로워진 것 몇 줄)


func has_file() -> bool:
	return file_name != ""


## 화면에 보일 크기(MB, 올림)
func size_mb() -> int:
	return ceili(float(size) / 1000000.0)


## 그 언어의 줄들. 없으면 영어, 그것도 없으면 빈 목록
func notes_for(locale: String) -> Array[String]:
	var out: Array[String] = []
	for line: Variant in notes.get(locale, notes.get("en", [])) as Array:
		out.append(String(line))
	return out
