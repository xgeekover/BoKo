class_name TestModuleRoots
extends RefCounted
## [테스트 도우미 — tests/support 전용, P5-T] **견본 모듈 루트 규칙**(PHASE5_PLAN 단계 0 목록 7 · Queen D-096 Q-S8 · PHASE5_SURVEY_TESTS C-4·E-2·E-3).
## 실제 모듈 루트(`res://modules`)와 견본 루트(`tests/fixtures/modules/…`)를 한 부팅에 같이 실을 때 쓰는 **단 하나의 규칙**:
##   ① 견본 루트 안의 module_id가 `res://modules`에도 있으면 그 견본 루트를 뺀다(같은 id 둘 = 둘 다 builtin → 둘 다 `ID_DUPLICATE_MODULE` 격리 —
##      예: G-3 리허설에서 `modules/sky_garden`과 `tests/fixtures/modules/rehearsal/sky_garden`).
##   ② 견본 W2(`p4_w2/sample_w2` — P4 변형, 실제 W2 `robo_factory`의 대역)는 **실제 W2가 있으면** 뺀다 — 시험은 `w2_id()`·`w2_root()`로
##      "지금의 W2"를 받는다(실제 W2가 병합되는 순간 시험 코드를 고치지 않고 원형 입력으로 바뀐다 — G-1).
## 고정 월드 목록을 단언하지 말고 `real_ids()`(열거)를 쓴다 — 5번째 월드(G-3 리허설)가 들어와도 시험이 그대로 통과해야 한다.

const REAL_ROOT: String = "res://modules"
const SAMPLE_W2_ROOT: String = "res://tests/fixtures/modules/p4_w2"
const SAMPLE_W2: StringName = &"sample_w2"
## 견본 W2가 대신하는 실제 월드(GAME_DESIGN §7.1 W2 — 해금 = adventure_island.s10)
const REAL_W2: StringName = &"robo_factory"
const REHEARSAL_ROOT: String = "res://tests/fixtures/modules/rehearsal"
## 견본 루트 → 그 루트가 대신하는 실제 module_id(규칙 ②)
const STAND_INS: Dictionary = {SAMPLE_W2_ROOT: REAL_W2}
## (P6-T) 바람방울 견본 루트 — 시험 전용 표본 모듈 `sample_bells`(`hub.collectibles` 8개 — DATA_MODEL v0.7.15 §8.2.2, 마커 = 최상위 `Bell01`~`04` ·
## 묶음 `WindBellSpots/B1`~`B3`(B3 = `visible_when` s01 완료) · 3마디 `Grove/Spots/B1`). `modules/` 밖이라 출시 목록·리허설·CU1에 들어가지 않는다.
## 쓰는 곳: IT-SL-14(P6-EX — 출시 월드 G-1′ 전 입력) · MT 바람방울 경우 기준(P6-PR). 실제 모듈과 id가 겹치지 않으므로 filter()가 빼지 않는다
## (어느 실제 모듈이 `sample_bells`라는 id를 쓰게 되면 규칙 ①로 빠진다). 지도 순서 6(리허설 sky_garden 5 다음) · 처음부터 열림.
const P6_BELLS_ROOT: String = "res://tests/fixtures/modules/p6_bells"
const SAMPLE_BELLS: StringName = &"sample_bells"


## 루트 하나 아래 모듈 폴더들의 manifest `module_id`(manifest가 없거나 못 읽으면 폴더 이름) — 정렬
static func root_ids(root: String) -> PackedStringArray:
	var out := PackedStringArray()
	var r: String = root.trim_suffix("/")
	var da: DirAccess = DirAccess.open(r)
	if da == null:
		return out
	for d: String in da.get_directories():
		if d.begins_with("."):
			continue
		var mp: String = "%s/%s/manifest.json" % [r, d]
		if not FileAccess.file_exists(mp):
			continue
		var id: String = d
		var j := JSON.new()
		if j.parse(FileAccess.get_file_as_string(mp)) == OK and typeof(j.data) == TYPE_DICTIONARY \
				and typeof((j.data as Dictionary).get("module_id", null)) == TYPE_STRING:
			id = String((j.data as Dictionary)["module_id"])
		out.append(id)
	out.sort()
	return out


## 실제 출시 루트(`res://modules`)의 module_id 열거
static func real_ids() -> PackedStringArray:
	return root_ids(REAL_ROOT)


## (P5-I) 출시 월드 목록 = 콘텐츠 규칙 표 `tests/module/content_rules.json`의 `release_worlds`(E-13 — CT-T08이 표·모듈과 대조한다).
## 원형 시험이 "실제 4개"를 고정 목록 없이 단언할 때 쓴다(열거 ⊇ 출시 목록 — 다섯째 리허설 월드가 있어도 그대로 통과)
const CONTENT_RULES_PATH: String = "res://tests/module/content_rules.json"


static func release_worlds() -> PackedStringArray:
	var out := PackedStringArray()
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(CONTENT_RULES_PATH))
	if d is Dictionary:
		for v: Variant in (d as Dictionary).get("release_worlds", []):
			out.append(String(v))
	return out


static func has_real(module_id: StringName) -> bool:
	return String(module_id) in real_ids()


## 지금의 W2: 실제 robo_factory가 있으면 그것, 없으면 견본 sample_w2
static func w2_id() -> StringName:
	return REAL_W2 if has_real(REAL_W2) else SAMPLE_W2


## 지금의 W2가 들어 있는 루트
static func w2_root() -> String:
	return REAL_ROOT if has_real(REAL_W2) else SAMPLE_W2_ROOT


## 견본 W2가 쓰이는가(실제 W2가 아직 없다 — P4 변형 입력)
static func w2_is_sample() -> bool:
	return not has_real(REAL_W2)


## 규칙 ①·② 적용 + 같은 루트 중복 제거(순서 유지). REAL_ROOT 자체는 빼지 않는다.
static func filter(roots: Array) -> Array[String]:
	var real: PackedStringArray = real_ids()
	var out: Array[String] = []
	for v: Variant in roots:
		var r: String = String(v).trim_suffix("/")
		if r in out:
			continue
		if r != REAL_ROOT:
			if STAND_INS.has(r) and String(STAND_INS[r]) in real:
				continue
			var clash: bool = false
			for id: String in root_ids(r):
				if id in real:
					clash = true
			if clash:
				continue
		out.append(r)
	return out


## filter한 루트마다 ResModuleSource(trust 기본 builtin)
static func sources(roots: Array) -> Array:
	var out: Array = []
	for r: String in filter(roots):
		out.append(ResModuleSource.new(r))
	return out


## 루트들을 filter한 뒤 열거되는 module_id 전부(정렬) — "카드 수 = 등록 수" 같은 단언의 기대값
static func ids_of(roots: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for r: String in filter(roots):
		for id: String in root_ids(r):
			if not id in out:
				out.append(id)
	out.sort()
	return out
