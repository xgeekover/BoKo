class_name QualityAdvisor
extends RefCounted
## 그래픽 칩 이름 → 시작 화질(0.5.0 — D-194). 아이와 부모가 설정을 몰라도 그 컴퓨터에 맞게 보이도록.
## 근거: 기준 저사양 PC(Intel UHD 620)에서 "보통"도 GPU p95 12 ~ 15 ms였다(docs/release/perf/2026-12-20_RD-LOW-01_P7_r1.md — 0.3.2 그림).
## 그래도 내장 그래픽의 시작은 낮음 — 그림이 늘었고 그 PC에서 다시 재지 않았다. 고른 뒤 느리면 QualityGuard가 한 단계씩 내린다.
## 이름만 본다(개인정보 아님 — 저장하지도 보내지도 않는다).

## 소프트웨어 그리기 · 가상 머신
const SOFTWARE: Array[String] = ["llvmpipe", "softpipe", "swiftshader", "basic render", "virtualbox", "vmware", "virgl", "parallels"]
const HIGH: Array[String] = ["rtx", "gtx 10", "gtx 16", "gtx 20", "gtx 97", "gtx 98", "radeon pro", "arc(tm)", "intel arc"]
const MEDIUM: Array[String] = ["geforce", "quadro", "iris(r) xe", "iris xe", "radeon rx", "radeon graphics", "radeon(tm) graphics"]


static func recommend(adapter: String) -> StringName:
	var name: String = adapter.to_lower()
	if name.strip_edges().is_empty():
		return &"low"
	for word: String in SOFTWARE:
		if name.contains(word):
			return &"low"
	if name.contains("apple"):
		return &"high"                 # Apple 칩 — 맥(M4)에서 재서 정함(PERFORMANCE_PLAN 6절)
	for word: String in HIGH:
		if name.contains(word):
			return &"high"
	if name.contains("radeon rx"):         # RX 5000 ~ 9000 = 높음, 그 앞(RX 400 · 500)은 보통
		var number: int = _first_number(name.get_slice("radeon rx", 1))
		return &"high" if number >= 5000 else &"medium"
	for word: String in MEDIUM:
		if name.contains(word):
			return &"medium"
	return &"low"


## 글 안의 첫 숫자 덩어리("580 series (radeonsi, polaris10, …)" → 580). String.to_int()는 뒤의 숫자까지 이어 붙인다
static func _first_number(text: String) -> int:
	var digits: String = ""
	for i: int in range(text.length()):
		if text[i] >= "0" and text[i] <= "9":
			digits += text[i]
		elif not digits.is_empty():
			break
	return digits.to_int()


## 한 단계 아래(없으면 &"")
static func step_down(quality: StringName) -> StringName:
	match quality:
		&"high": return &"medium"
		&"medium": return &"low"
	return &""
