class_name LearningGuideModel
extends RefCounted
## 배움 노트(`learning_guide` — WF-13 · UI_UX_SPEC §2.1 P6 새 화면) 탭 내용 계산 — **읽기 전용**(P6-LG). 화면(learning_guide_screen.gd)은 이 값만 그린다.
## 출처 = 데이터뿐(목록을 코드에 적지 않는다): BlockRegistry(블록 정의 — name·desc·help·icon·category·level·concepts) · WorldRegistry(월드·스테이지·학습 목표·
##   튜토리얼 단계·컷신 id) · 저장 읽기 ProgressView(ui_state.seen_blocks·seen_tips · progress.worlds.<id>.first_entered_at · 스테이지 완료·process_stamps) ·
##   Core 데이터 learning/categories.json(학습 분류 6개 — DATA_MODEL §8.5) · GameManager 전이표(이야기 다시 보기를 지금 부를 수 있는가).
## **저장에 쓰지 않는다**: ProgressionService.mark_seen·SaveManager 쓰기를 부르지 않는다(튜토리얼 다시 보기가 seen_tips를 지우지 않는다 — WF-13).
## 아이가 아직 닿지 않은 것: 못 본 블록 = 개수만(이름·그림 없음) · 들어가 보지 않은 섬 = 배운 것·일지·이야기 목록에 없음(한 줄 안내만) ·
##   열리지 않은 튜토리얼 = 잠김(내용 없음).

const TABS: Array[StringName] = [&"blocks", &"learned", &"journal", &"parents", &"tutorial"]
const DEFAULT_TAB: StringName = &"blocks"
## 과정 도장(GAME_DESIGN §7.2 ④ · DATA_MODEL §12.3 process_stamps 값) — 보이는 차례
const STAMPS: Array[String] = ["used_step", "fixed_after_failure", "used_hint"]
## 이야기 다시 보기 종류 → GameManager 요청(T6 꼴 · T6c — WF-03과 같은 동작)
const STORY_METHODS: Dictionary = {&"intro": "replay_world_intro", &"complete": "replay_world_complete"}
const STORY_LABEL_KEYS: Dictionary = {&"intro": "core.ui.map.story_intro", &"complete": "core.ui.map.story_complete"}
const CATEGORIES_PATH: String = "learning/categories.json"
const TUTORIAL_TIP_PREFIX: String = "tutorial:"     # seen_tips 값 꼴 "tutorial:<stage_id>"(DATA_MODEL §12.3 v0.7.10)


## 탭 인수 정리(없거나 모르는 값 = blocks)
static func normalize_tab(tab: Variant) -> StringName:
	if typeof(tab) == TYPE_STRING or typeof(tab) == TYPE_STRING_NAME:
		var t := StringName(String(tab))
		if TABS.has(t):
			return t
	return DEFAULT_TAB


static func view_of(services: AppServices) -> ProgressView:
	if services != null and services.save != null:
		return services.save.get_progress_view()
	return ProgressView.new()


static func _string_list(v: Variant) -> PackedStringArray:
	var out := PackedStringArray()
	if typeof(v) == TYPE_ARRAY:
		for x: Variant in (v as Array):
			if typeof(x) == TYPE_STRING or typeof(x) == TYPE_STRING_NAME:
				out.append(String(x))
	return out


static func seen_block_ids(services: AppServices) -> PackedStringArray:
	return _string_list(view_of(services).get_ui_state().get("seen_blocks", []))


static func seen_tips(services: AppServices) -> PackedStringArray:
	return _string_list(view_of(services).get_ui_state().get("seen_tips", []))


# ================================================================================================ 블록 사전
## 쓸 수 있는 블록(availability.enabled) 정의 — 레지스트리 차례
static func enabled_blocks(services: AppServices) -> Array[BlockDefinition]:
	var out: Array[BlockDefinition] = []
	if services == null or services.blocks == null:
		return out
	for d: BlockDefinition in services.blocks.get_all():
		if d.availability_enabled:
			out.append(d)
	return out


## 본 블록(seen_blocks ∩ 쓸 수 있는 블록)을 범주별로 — [{category: StringName, blocks: Array[BlockDefinition]}], 범주 차례 = BlockRegistry.CATEGORY_ORDER
## (표에 없는 범주는 뒤에, 나온 차례대로). 범주 안 차례 = 레지스트리 차례
static func seen_block_groups(services: AppServices) -> Array[Dictionary]:
	var seen: PackedStringArray = seen_block_ids(services)
	var by_cat: Dictionary = {}
	var extra: Array[StringName] = []
	for d: BlockDefinition in enabled_blocks(services):
		if not seen.has(String(d.block_id)):
			continue
		if not by_cat.has(d.category):
			var fresh: Array[BlockDefinition] = []
			by_cat[d.category] = fresh
			if not BlockRegistry.CATEGORY_ORDER.has(d.category):
				extra.append(d.category)
		(by_cat[d.category] as Array[BlockDefinition]).append(d)
	var out: Array[Dictionary] = []
	var order: Array[StringName] = BlockRegistry.CATEGORY_ORDER.duplicate()
	order.append_array(extra)
	for c: StringName in order:
		if by_cat.has(c):
			out.append({"category": c, "blocks": by_cat[c]})
	return out


## 아직 못 본 블록 수(쓸 수 있는 블록 − 본 블록) — 이름은 알려 주지 않는다(WF-13)
static func unseen_count(services: AppServices) -> int:
	var seen: PackedStringArray = seen_block_ids(services)
	var n: int = 0
	for d: BlockDefinition in enabled_blocks(services):
		if not seen.has(String(d.block_id)):
			n += 1
	return n


## 정적 예시 프로그램(WF-13 "예시 프로그램 그림") — 데이터로 만든다(새 데이터 파일 없음):
##   문장 칸(body·then·else)이 있는 블록 = 그 칸마다 **본** 단순 명령 하나(칸·식이 없는 명령) · 참/거짓 식 칸 = **본** 감지 블록 하나 ·
##   수 식 칸 = **본** 수 블록 하나(입력 기본값). 식 블록(output ≠ none) = 그 식을 받는 **본** 문장 블록(if·변수 정하기 등)에 넣는다.
##   못 본 블록은 예시에 쓰지 않는다(미리 알려 주지 않는다). 만들 것이 없으면(단순 명령 · 받을 블록을 아직 못 봄) null — 화면은 예시 칸을 숨긴다.
static func example_program(services: AppServices, def: BlockDefinition) -> ProgramNode:
	if services == null or services.blocks == null or def == null:
		return null
	var ids: PackedStringArray = seen_block_ids(services)
	var seen: Array[BlockDefinition] = []
	for d: BlockDefinition in enabled_blocks(services):
		if ids.has(String(d.block_id)):
			seen.append(d)
	if def.output != &"none" and def.output != &"":
		var host: BlockDefinition = _host_for(seen, def)
		return _filled(services, host, seen, def) if host != null else null
	if not _has_any_slot(def):
		return null
	return _filled(services, def, seen, null)


static func _has_any_slot(def: BlockDefinition) -> bool:
	return not def.slots.is_empty()


## 식 블록 inner를 받을 본 문장 블록(그 식 칸의 expects가 inner.output과 같은 것 — 레지스트리 차례 첫째)
static func _host_for(seen: Array[BlockDefinition], inner: BlockDefinition) -> BlockDefinition:
	for d: BlockDefinition in seen:
		if d.output != &"none" and d.output != &"":
			continue
		for sd: BlockDefinition.BlockSlotDef in d.slots:
			if sd.kind == &"expression" and sd.expects == inner.output:
				return d
	return null


## def 노드를 만들고 칸을 채운다. put = 식 칸에 넣을 정해진 식 블록(없으면 본 블록에서 고른다)
static func _filled(services: AppServices, def: BlockDefinition, seen: Array[BlockDefinition], put: BlockDefinition) -> ProgramNode:
	var node: ProgramNode = leaf_node(def)
	var command: BlockDefinition = _simple_command(seen)
	var placed: bool = false
	for sd: BlockDefinition.BlockSlotDef in def.slots:
		if sd.kind == &"statements":
			if command != null and services.blocks.can_place(command.block_id, def.block_id, sd.name).ok:
				var list: Array[ProgramNode] = [leaf_node(command)]
				node.set_list(String(sd.name), list)
		elif sd.kind == &"expression":
			var expr: BlockDefinition = null
			if put != null and not placed and sd.expects == put.output:
				expr = put
				placed = true
			elif put == null:
				expr = _simple_expression(seen, sd.expects)
			if expr != null:
				node.set_expr(String(sd.name), leaf_node(expr))
	return node


## 본 블록 중 칸·식이 없는 명령(입력은 int 기본값만 — 함수 부르기·변수처럼 이름 입력이 있는 것은 빼고) — 레지스트리 차례 첫째
static func _simple_command(seen: Array[BlockDefinition]) -> BlockDefinition:
	for d: BlockDefinition in seen:
		if (d.output == &"none" or d.output == &"") and d.slots.is_empty() and _int_inputs_only(d):
			return d
	return null


## 본 블록 중 칸이 없는 식(expects와 같은 output — 감지·수)
static func _simple_expression(seen: Array[BlockDefinition], expects: StringName) -> BlockDefinition:
	for d: BlockDefinition in seen:
		if d.output == expects and d.slots.is_empty() and _int_inputs_only(d):
			return d
	return null


static func _int_inputs_only(d: BlockDefinition) -> bool:
	for ip: BlockDefinition.BlockInputParam in d.inputs:
		if ip.type != &"int":
			return false
	return true


## 블록 하나(입력 int 기본값 채움 — NewBlockCard와 같은 규칙)
static func leaf_node(def: BlockDefinition) -> ProgramNode:
	var node := ProgramNode.new()
	node.block_id = def.block_id
	for ip: BlockDefinition.BlockInputParam in def.inputs:
		if ip.type == &"int" and ip.default_value != null:
			node.params[String(ip.name)] = int(ip.default_value)
	return node


# ================================================================================================ 배운 것
## 아이가 닿은 월드 = 첫 진입 기록이 있거나 끝낸 스테이지가 있다
static func is_world_reached(view: ProgressView, world_id: StringName) -> bool:
	if view.get_world_record(world_id).get("first_entered_at", null) != null:
		return true
	return view.stages_completed_in_world(world_id) > 0


## 닿은 월드마다 학습 목표 ✔/○ — [{world_id, name_key, objectives: [{objective_id, category, title_key, description_key, done: bool}]}].
## done = 그 목표를 가진 스테이지를 모두 끝냈다(ProgressionService.learning_progress — completed ≥ total > 0, PROG-022). 숫자는 화면에 내지 않는다
static func learned_worlds(services: AppServices) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if services == null or services.worlds == null:
		return out
	var view: ProgressView = view_of(services)
	for w: RegisteredWorld in services.worlds.list_worlds():
		if not is_world_reached(view, w.module_id):
			continue
		var lp: Dictionary = services.progression.learning_progress(w.module_id) if services.progression != null else {}
		var objs: Array[Dictionary] = []
		for o: LearningObjective in services.worlds.list_objectives(w.module_id):
			var p: Dictionary = lp.get(o.objective_id, {})
			var total: int = int(p.get("total", 0))
			objs.append({"objective_id": o.objective_id, "category": o.category, "title_key": o.title_key,
					"description_key": o.description_key, "done": total > 0 and int(p.get("completed", 0)) >= total})
		out.append({"world_id": w.module_id, "name_key": w.manifest.display_name if w.manifest != null else "", "objectives": objs})
	return out


## 아직 닿지 않은 등록 월드 수(이름은 알려 주지 않는다 — 한 줄 안내만)
static func unreached_world_count(services: AppServices) -> int:
	if services == null or services.worlds == null:
		return 0
	var view: ProgressView = view_of(services)
	var n: int = 0
	for w: RegisteredWorld in services.worlds.list_worlds():
		if not is_world_reached(view, w.module_id):
			n += 1
	return n


## 학습 분류 6개(Core 데이터 learning/categories.json — 파일 차례). 읽지 못하면 빈 목록
static func categories(services: AppServices) -> PackedStringArray:
	var out := PackedStringArray()
	if services == null or services.core_data == null:
		return out
	var r: TextReadResult = services.core_data.read_core_data(CATEGORIES_PATH)
	if r == null or r.status != &"ok":
		return out
	var d: Variant = JSON.parse_string(r.text)
	if typeof(d) != TYPE_DICTIONARY:
		return out
	return _string_list((d as Dictionary).get("categories", []))


## 아이가 만나 본 분류 = 본 블록의 concepts ∪ 끝낸 스테이지가 하나라도 있는 학습 목표의 category — categories() 차례, 그 표에 있는 것만
static func met_categories(services: AppServices) -> PackedStringArray:
	var met: Dictionary = {}
	var seen: PackedStringArray = seen_block_ids(services)
	for d: BlockDefinition in enabled_blocks(services):
		if seen.has(String(d.block_id)):
			for c: StringName in d.concepts:
				met[String(c)] = true
	if services != null and services.worlds != null and services.progression != null:
		for w: RegisteredWorld in services.worlds.list_worlds():
			var lp: Dictionary = services.progression.learning_progress(w.module_id)
			for o: LearningObjective in services.worlds.list_objectives(w.module_id):
				if int((lp.get(o.objective_id, {}) as Dictionary).get("completed", 0)) > 0:
					met[String(o.category)] = true
	var out := PackedStringArray()
	for c: String in categories(services):
		if met.has(c):
			out.append(c)
	return out


# ================================================================================================ 탐험 일지
## 본 이야기(WF-13 — 들어가 본 섬의 첫 진입 컷신 · 끝낸 섬의 완료 컷신) — [{world_id, name_key, kind: &"intro"|&"complete", method, label_key}]
static func story_entries(services: AppServices) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if services == null or services.worlds == null:
		return out
	var view: ProgressView = view_of(services)
	for w: RegisteredWorld in services.worlds.list_worlds():
		if w.world == null:
			continue
		var name_key: String = w.manifest.display_name if w.manifest != null else ""
		if w.world.hub_intro_cutscene != &"" and view.get_world_record(w.module_id).get("first_entered_at", null) != null:
			out.append({"world_id": w.module_id, "name_key": name_key, "kind": &"intro", "method": STORY_METHODS[&"intro"],
					"label_key": STORY_LABEL_KEYS[&"intro"]})
		if w.world.completion_cutscene != &"" and view.is_world_completed(w.module_id):
			out.append({"world_id": w.module_id, "name_key": name_key, "kind": &"complete", "method": STORY_METHODS[&"complete"],
					"label_key": STORY_LABEL_KEYS[&"complete"]})
	return out


## 이야기 다시 보기를 **지금** 부를 수 있는가 — GameManager 전이표(ALLOWED_FLOWS · 일시정지 중 허용 ALLOWED_WHILE_PAUSED · 전환 중 아님)를 읽어
## 판정한다(거부될 요청을 누르게 하지 않는다). 퍼즐에서 연 배움 노트(stage_id 있음)는 늘 false(WF-13)
static func story_available(services: AppServices, method: String, from_stage: bool) -> bool:
	if from_stage or services == null or services.game == null or not services.game.has_method(method):
		return false
	var game: GameManager = services.game
	if game.is_transitioning() or not GameManager.ALLOWED_FLOWS.has(method):
		return false
	if not (GameManager.ALLOWED_FLOWS[method] as Array).has(game.get_state()):
		return false
	return not (game.has_overlay(GameState.Overlay.PAUSED) and not GameManager.ALLOWED_WHILE_PAUSED.has(method))


## 지금 못 볼 때 안내 키 — 전이표가 허브(HUB)에서 허용하면 "섬에서 볼 수 있어"(WF-13 core.ui.guide.story_in_hub의 자리),
## 아니면 "월드맵에서 볼 수 있어"(지금 전이표 = WORLD_MAP만 — N-LG-03)
static func story_hint_key(method: String) -> String:
	var flows: Array = GameManager.ALLOWED_FLOWS.get(method, []) as Array
	if flows.has(GameState.Flow.HUB):
		return "core.ui.status.guide_story_in_hub"
	return "core.ui.status.guide_story_on_map"


## 끝낸 스테이지의 과정 도장 — 닿은 월드 차례·스테이지 차례: [{world_id, name_key, stages: [{stage_id, title_key, stamps: PackedStringArray}]}]
## (끝낸 스테이지가 없는 월드는 빠진다). 도장 = STAMPS 차례로 기록에 있는 것만(긍정 도장만 — 실패 횟수 없음, F10)
static func journal_worlds(services: AppServices) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if services == null or services.worlds == null:
		return out
	var view: ProgressView = view_of(services)
	for w: RegisteredWorld in services.worlds.list_worlds():
		var stages: Array[Dictionary] = []
		for st: StageDefinition in services.worlds.list_stages(w.module_id):
			if not view.is_stage_completed(st.stage_id):
				continue
			var have: PackedStringArray = _string_list(view.get_stage_record(st.stage_id).get("process_stamps", []))
			var stamps := PackedStringArray()
			for s: String in STAMPS:
				if have.has(s):
					stamps.append(s)
			stages.append({"stage_id": st.stage_id, "title_key": st.title_key, "stamps": stamps})
		if not stages.is_empty():
			out.append({"world_id": w.module_id, "name_key": w.manifest.display_name if w.manifest != null else "", "stages": stages})
	return out


# ================================================================================================ 튜토리얼
## 튜토리얼이 있는 스테이지(stage.tutorial_steps() 비지 않음) — 월드 차례·스테이지 차례:
## [{stage_id, world_id, title_key, steps: PackedStringArray(text_key), open: bool}]. open = 그 튜토리얼을 이미 봤다(seen_tips "tutorial:<id>")
## 또는 그 스테이지를 끝냈다 — 닫힌 것은 단계 글을 넘기지 않는다(steps 빈 목록)
static func tutorial_stages(services: AppServices) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if services == null or services.worlds == null:
		return out
	var view: ProgressView = view_of(services)
	var tips: PackedStringArray = seen_tips(services)
	for w: RegisteredWorld in services.worlds.list_worlds():
		for st: StageDefinition in services.worlds.list_stages(w.module_id):
			var raw: Array[Dictionary] = st.tutorial_steps()
			if raw.is_empty():
				continue
			var open: bool = tips.has(TUTORIAL_TIP_PREFIX + String(st.stage_id)) or view.is_stage_completed(st.stage_id)
			var steps := PackedStringArray()
			if open:
				for step: Dictionary in raw:
					var k: String = String(step.get("text_key", ""))
					if not k.is_empty():
						steps.append(k)
			out.append({"stage_id": st.stage_id, "world_id": w.module_id, "title_key": st.title_key, "steps": steps, "open": open})
	return out
