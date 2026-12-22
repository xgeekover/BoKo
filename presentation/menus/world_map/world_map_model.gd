class_name WorldMapModel
extends RefCounted
## 월드맵 읽기 모델(WF-03 · Queen D-074 Q-P4-8) — 화면(WorldMapScreen)과 3D(WorldMap3D)가 **같은** 섬 목록을 쓰게 한 곳에서 만든다.
## 재료 = WorldManager.list_world_cards()(잠금·상태·별 — P4-A) + WorldRegistry(이름·태그라인·앵커·팔레트·컷신) + 저장 진행(ProgressView 읽기만).
## **등록된 월드만** 섬이 된다(미등록 자리 표시 없음). 진행 기록이 있는 미등록 월드는 WorldManager가 주는 "쉬는 중"(resting) 카드 그대로(SV-2).
## 자리(앵커) — WF-03 "월드맵 앵커 목록": `map.map_anchor` = island_1 ~ island_8(MAP_ANCHORS — presets.json `map_anchor`와 이름 집합이 같다,
##   Queen D-076 Q-S10 이름 일치 시험). 앵커가 없거나 모르거나 겹치면 `map.order` 순서(= 카드 순서)로 빈 앵커에 자동 배치하고, 8개를 넘으면
##   그 뒤 자리(8, 9, …)로 이어진다(Entry.anchor·slot). **카드·섬 그리기 순서 = WorldManager 카드 순서**(`map.order` → `module_id`, resting 끝 —
##   TEST_PLAN IT-MR-01 · MODULE_SYSTEM §5.3): 등록 월드만 고르게 펴 그리므로(Q-P4-8) 자리는 순서를 바꾸지 않는다 — N-U07. 한 화면 최대 PAGE_SIZE개(넘으면 ◀▶).
## 상태(WorldCard.state): open · locked(남은 조건 unmet — 안내 문장 unlock_line) · completed · resting. **간주**(U-DM-09 — 다른 모듈 대상이
##   없어 충족으로 본 조건, unlock.assumed)는 열린 섬으로 그린다(아이에게 차이 없음 — 보고·디버그용 assumed 칸만 참).
## 새 섬(WF-03·Q-P4-8 "새 섬이 열렸어!"): 열렸고(open) 아직 들어가 보지 않았고(first_entered_at 없음) 처음부터 열린 섬이 아닌(world.json
##   unlock.requires가 있음) 등록 월드 — 등록된 다음 월드가 있을 때만 생긴다.
## (P5-E1 — UI_UX_SPEC §2.4 다시 보기 · WF-03) 이야기 두 갈래: 처음 이야기 = has_intro ∧ entered · 마지막 이야기 = has_complete_story(completion.cutscene)
##   ∧ world_completed(완료 기록). 둘 다면 화면이 고르기 칸을 띄운다(story_options).

## 앵커 이름 → 자리 번호(왼쪽부터). 이름 집합 = core/data/presentation/presets.json `map_anchor`(시험이 대조 — 수치는 코드, 이름은 데이터)
const MAP_ANCHORS: Dictionary = {
	&"island_1": 0, &"island_2": 1, &"island_3": 2, &"island_4": 3,
	&"island_5": 4, &"island_6": 5, &"island_7": 6, &"island_8": 7,
}
const PAGE_SIZE: int = 6
## 잠긴 섬 카드에 보이는 남은 조건 최대 수(WF-03 "해금 조건 칩 최대 2개")
const MAX_UNLOCK_LINES: int = 2
## 잠금 해제 조건 문장 키(UnlockCondition.type → 키) = DATA_MODEL §3.2 예약 영역 `core.unlock.<type>`(글자 수 = "한 줄 안내" 범주 — text_limits.json
## `^core\.unlock\.`, P4-I1). P4 단계 3의 임시 이름(N-U01)은 P4-FH가 정본 이름으로 되돌렸다(D-087 CR-I1-2)
const UNLOCK_KEY_PREFIX: String = "core.unlock."
const DEFAULT_TILE_TOP := Color("#7BD389")
const DEFAULT_TILE_SIDE := Color("#B98A5A")
const DEFAULT_ACCENT := Color("#FFC83D")


class Entry:
	extends RefCounted
	var world_id: StringName = &""
	var state: StringName = &"locked"        # open · locked · completed · resting
	var assumed: bool = false                # 열린 까닭에 간주(U-DM-09)가 있다
	var name_key: String = ""                # 미등록(resting)이면 ""
	var tagline_key: String = ""
	var description_key: String = ""         # manifest description(REQ-MOD-029 — 미등록이면 "")
	var stars_earned: int = 0
	var stars_total: int = 0
	var stages_done: int = 0
	var stages_total: int = 0
	var unmet: Array[UnlockCondition] = []
	var anchor: StringName = &""             # 받은 앵커(자동 배치면 그 자리의 앵커 이름, 8 넘으면 "")
	var slot: int = 0
	var tile_top: Color = Color("#7BD389")    # = DEFAULT_TILE_TOP(팔레트 없음)
	var tile_side: Color = Color("#B98A5A")
	var accent: Color = Color("#FFC83D")
	var has_intro: bool = false              # world.json hub.intro_cutscene이 있다
	var entered: bool = false                # progress.worlds.<id>.first_entered_at이 있다
	var is_new: bool = false                 # "새 섬이 열렸어!"
	var has_complete_story: bool = false     # (P5-E1) world.json completion.cutscene이 있다
	var world_completed: bool = false        # (P5-E1) progress.worlds.<id>.completed(완료 기록 — 마지막 이야기 다시 보기)

	func enterable() -> bool:
		return state == &"open" or state == &"completed"

	## (P5-E1) 볼 수 있는 이야기 — [&"intro"](처음 이야기) · [&"complete"](마지막 이야기) 순서(P4 보이기 규칙 그대로 + 완료 컷신)
	func story_options() -> Array[StringName]:
		var out: Array[StringName] = []
		if entered and has_intro:
			out.append(&"intro")
		if world_completed and has_complete_story:
			out.append(&"complete")
		return out


## 섬 목록(카드 순서 = map.order → module_id, resting 끝). services가 비었으면 빈 목록
static func build(services: AppServices) -> Array[Entry]:
	var out: Array[Entry] = []
	if services == null or services.world_manager == null:
		return out
	var view: ProgressView = services.save.get_progress_view() if services.save != null else ProgressView.new()
	var cards: Array[WorldCard] = services.world_manager.list_world_cards()
	for card: WorldCard in cards:
		var w: RegisteredWorld = services.worlds.get_world(card.world_id) if services.worlds != null else null
		out.append(_entry(card, w, view))
	_assign_slots(out, cards, services.worlds)
	return out


static func _entry(card: WorldCard, w: RegisteredWorld, view: ProgressView) -> Entry:
	var e := Entry.new()
	e.world_id = card.world_id
	e.state = card.state
	e.name_key = card.display_name_key
	e.description_key = card.description_key
	e.stars_earned = card.stars_earned
	e.stars_total = card.stars_total
	if card.unlock != null:
		e.assumed = card.unlock.unlocked and not card.unlock.assumed.is_empty()
		if not card.unlock.unlocked:
			e.unmet = card.unlock.unmet.duplicate()
	var rec: Dictionary = view.get_world_record(card.world_id)
	e.entered = rec.get("first_entered_at", null) != null
	e.world_completed = view.is_world_completed(card.world_id)
	if w == null:
		for sid: String in view.get_stage_ids():
			if Ids.namespace_of(sid) == String(card.world_id):
				e.stages_total += 1
				if view.is_stage_completed(StringName(sid)):
					e.stages_done += 1
		return e
	e.stages_total = w.manifest.stage_list.size()
	for sid: StringName in w.manifest.stage_list:
		if view.is_stage_completed(sid):
			e.stages_done += 1
	if w.world != null:
		e.tagline_key = w.world.tagline_key
		e.has_intro = w.world.hub_intro_cutscene != &""
		e.has_complete_story = w.world.completion_cutscene != &""
		var pal: Variant = w.world.theme.get("palette", {})
		if pal is Dictionary:
			e.tile_top = _color((pal as Dictionary).get("tile_top", null), DEFAULT_TILE_TOP)
			e.tile_side = _color((pal as Dictionary).get("tile_side", null), DEFAULT_TILE_SIDE)
			e.accent = _color((pal as Dictionary).get("accent", null), DEFAULT_ACCENT)
		var requires: Variant = w.world.unlock.get("requires", [])
		var starts_open: bool = not (requires is Array) or (requires as Array).is_empty()
		e.is_new = e.state == &"open" and not e.entered and not starts_open
	return e


## 앵커 → 자리(머리 주석 규칙). 등록 월드가 앞(카드 순서 = map.order), resting이 뒤
static func _assign_slots(entries: Array[Entry], cards: Array[WorldCard], registry: WorldRegistry) -> void:
	var taken: Dictionary = {}
	var pending: Array[Entry] = []
	for i: int in range(entries.size()):
		var e: Entry = entries[i]
		var want: StringName = &""
		var w: RegisteredWorld = registry.get_world(cards[i].world_id) if registry != null else null
		if w != null and w.world != null:
			want = StringName(w.world.map_anchor)
		if MAP_ANCHORS.has(want) and not taken.has(int(MAP_ANCHORS[want])):
			e.slot = int(MAP_ANCHORS[want])
			e.anchor = want
			taken[e.slot] = true
		else:
			pending.append(e)
	for e: Entry in pending:
		var s: int = 0
		while taken.has(s):
			s += 1
		e.slot = s
		e.anchor = anchor_for_slot(s)
		taken[s] = true


static func anchor_for_slot(slot: int) -> StringName:
	for k: Variant in MAP_ANCHORS.keys():
		if int(MAP_ANCHORS[k]) == slot:
			return StringName(k)
	return &""


## 남은 조건 하나의 안내 문장: {"key", "args", "key_args"(값이 번역 키인 인수 이름)}. 이름 = 레지스트리의 키(스테이지 제목·섬 이름·미션 제목),
## 모르면 id 그대로(LocText가 tr()해도 그대로 남는다)
static func unlock_line(c: UnlockCondition, registry: WorldRegistry) -> Dictionary:
	var p: Dictionary = c.params
	var args: Dictionary = {}
	var key_args := PackedStringArray()
	match c.type:
		&"stage_completed", &"stage_stars_at_least":
			args["stage"] = _stage_title(StringName(String(p.get("stage_id", ""))), registry)
			key_args.append("stage")
		&"mission_completed":
			args["mission"] = _mission_title(StringName(String(p.get("mission_id", ""))), registry)
			key_args.append("mission")
		&"world_completed", &"world_stars_at_least", &"stages_completed_in_world":
			args["world"] = _world_name(StringName(String(p.get("world_id", ""))), registry)
			key_args.append("world")
	for k: String in ["stars", "count", "xp"]:
		if p.has(k):
			args[k] = int(p[k])
	return {"key": UNLOCK_KEY_PREFIX + String(c.type), "args": args, "key_args": key_args}


static func _stage_title(stage_id: StringName, registry: WorldRegistry) -> String:
	var s: StageDefinition = registry.get_stage(stage_id) if registry != null else null
	return s.title_key if s != null and not s.title_key.is_empty() else String(stage_id)


static func _world_name(world_id: StringName, registry: WorldRegistry) -> String:
	var w: RegisteredWorld = registry.get_world(world_id) if registry != null else null
	return w.manifest.display_name if w != null and w.manifest != null else String(world_id)


static func _mission_title(mission_id: StringName, registry: WorldRegistry) -> String:
	if registry == null:
		return String(mission_id)
	var w: RegisteredWorld = registry.get_world(StringName(Ids.namespace_of(String(mission_id))))
	if w != null and w.world != null:
		var m: MissionDefinition = w.world.find_mission(mission_id)
		if m != null and not m.title_key.is_empty():
			return m.title_key
	return String(mission_id)


static func _color(v: Variant, fallback: Color) -> Color:
	if typeof(v) == TYPE_STRING and Color.html_is_valid(String(v)):
		return Color.html(String(v))
	return fallback
