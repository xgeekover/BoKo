extends RefCounted
## [P5-E1 시험 도우미 — class_name 없음, preload로 쓴다] 월드 완료 흐름 시험의 **시험 견본 월드** = 실제 W1(`res://modules/adventure_island`)을
## 메모리 출처(InMemoryModuleSource — 뿌리를 `res://modules`로 둬서 허브 씬·자산·훅 스크립트는 디스크의 실제 파일을 그대로 쓴다)에 읽어
## **world.json `completion`만** 바꾼 것(ModuleFixturePatcher 패치 — 정수 보존):
##   · `completion = {type: stages_count, count: 1, cutscene?, finale?}` — s01 한 판으로 월드 완료(흐름까지 12판을 깨지 않게)
##   · cutscene = "opening"(실제 훅 — W1 오프닝 스크립트를 완료 컷신 자리에) · "ending_card"(**선언만 있고 디스크에 파일이 없는 훅** →
##     ModuleScriptLoader source_unreadable → HookHost HOOK_LOAD_FAILED → 대체 카드: 로캘 키 `adventure_island.cutscene.ending_card.1..2`)
##   · state_props(선택 — hidden_when 시험)
## 실제 W2~W4가 아직 없어(콘텐츠 = 단계 2) 데이터만 바꾼 W1로 Core 흐름을 본다 — Core는 module_id를 모른다(R-8).

const ROOT: String = "res://modules"
const W1_DIR: String = "res://modules/adventure_island"
const W1: String = "adventure_island"
const CARD_SCRIPT: String = "ending_card"
const CARD_LINES: Dictionary = {
	"ko": ["모두 덕분에 섬이 반짝여!", "또 놀러 와!"],
	"en": ["The island shines thanks to you!", "Come back soon!"],
}


## opts: cutscene(String — 없으면 선언 없음) · finale(bool — 없으면 선언 없음) · count(int, 기본 1) · state_props(Array — 있으면 hub.state_props 교체)
static func source(opts: Dictionary) -> InMemoryModuleSource:
	var src := InMemoryModuleSource.new(&"w1_story", &"builtin", ROOT)
	ModuleFixturePatcher.load_base(W1_DIR, W1, src)
	var completion: Dictionary = {"type": "stages_count", "count": int(opts.get("count", 1))}
	if opts.has("cutscene"):
		completion["cutscene"] = opts["cutscene"]
	if opts.has("finale"):
		completion["finale"] = opts["finale"]
	var patches: Array = [{"op": "replace", "file": "world.json", "path": "/completion", "value": completion}]
	if opts.has("state_props"):
		patches.append({"op": "replace", "file": "world.json", "path": "/hub/state_props", "value": opts["state_props"]})
	# 대체 카드용 훅: 선언 + 메모리 원문(부팅 검증 S-4 통과 — 오프닝과 같은 글) · 디스크에는 없음(로드 실패 → 대체 카드)
	var hook_text: String = FileAccess.get_file_as_string(W1_DIR + "/scripts/opening_cutscene.gd")
	patches.append({"op": "add", "file": "manifest.json", "path": "/scripts/-",
			"value": {"script_id": CARD_SCRIPT, "hook": "cutscene", "path": "scripts/%s.gd" % CARD_SCRIPT}})
	patches.append({"op": "raw_text", "file": "scripts/%s.gd" % CARD_SCRIPT, "text": hook_text})
	for loc: String in ["ko", "en"]:
		var lines: Array = CARD_LINES[loc]
		for i: int in range(lines.size()):
			patches.append({"op": "add", "file": "locales/%s.json" % loc, "path": "/messages/%s" % card_key(i + 1),
					"value": String(lines[i])})
	var r: Result = ModuleFixturePatcher.apply(src, W1, patches)
	assert(r.ok, "world complete fixture patch failed")
	return src


static func card_key(n: int) -> String:
	return "%s.cutscene.%s.%d" % [W1, CARD_SCRIPT, n]
