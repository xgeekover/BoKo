class_name PseudoLocale
extends RefCounted
## 의사 로케일 `xx`(UI_UX_SPEC §9.3 L-4, TEST_PLAN IT-LO-08): en 문장을 악센트 글자로 바꾸고 1.4배 이상 늘려 꺾쇠로 감싼다.
## 꺾쇠 없는 글자가 화면에 보이면 하드코딩, 잘리면 길이 대응 실패. 순수 함수(domain).
## 꺾쇠 = 【】(U+3010·U+3011): 정본 예시의 ⟦⟧(U+27E6·27E7)는 동봉 글꼴(Jua·Pretendard) 어디에도 없어 두부로 보인다 — PHASE1_NOTES_C N-C05.

const LOCALE: String = "xx"
const OPEN: String = "【"
const CLOSE: String = "】"
const PAD: String = "~"
const EXPAND_RATIO: float = 1.4
## ASCII 글자 → Latin-1 악센트 글자(동봉 Pretendard가 모두 가진 범위 U+00C0~U+00FF).
const ACCENTS: Dictionary = {
	"a": "á", "c": "ç", "e": "é", "i": "í", "n": "ñ", "o": "ó", "u": "ú", "y": "ý",
	"A": "Á", "C": "Ç", "E": "É", "I": "Í", "N": "Ñ", "O": "Ó", "U": "Ú", "Y": "Ý",
}


## 문장 하나. `{name}` 자리표시자는 그대로 둔다(String.format()이 채울 수 있게).
static func expand(text: String) -> String:
	var body: String = ""
	var i: int = 0
	var n: int = text.length()
	while i < n:
		var ch: String = text[i]
		if ch == "{":
			var j: int = text.find("}", i + 1)
			if j > i:
				body += text.substr(i, j - i + 1)
				i = j + 1
				continue
		body += String(ACCENTS.get(ch, ch))
		i += 1
	var target: int = ceili(float(n) * EXPAND_RATIO)
	var pad_count: int = maxi(1, target - body.length())
	return OPEN + body + PAD.repeat(pad_count) + CLOSE


## 카탈로그 전체(키 → 문장). 키는 그대로, 값만 바꾼다.
static func build(messages: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for key: Variant in messages.keys():
		out[key] = expand(String(messages[key]))
	return out


static func is_pseudo(text: String) -> bool:
	return text.begins_with(OPEN) and text.ends_with(CLOSE)
