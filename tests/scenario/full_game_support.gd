extends RefCounted
## [테스트 도우미 — class_name 없음, preload] P6-T 단계 3: SCN-06(전체 게임 자동 플레이) · IT-SL-07(원문 §11.1 7항목 저장) 공용.
## 모두 **제품 길**로만 움직인다 — 화면 단추 pressed · 입력 의도(InputManager.trigger) · 이동 액션 세기(Input.action_press walk_* —
## 제품 InputMap 액션 → InputManager.get_move_vector → PlayerController, ExploreDriver.steer와 같은 계산). 저장을 손으로 쓰지 않는다(VR-2).
## - 걷기: walk_pick_bell — 허브 보코를 그 바람방울 마커 쪽으로 걸어서(막히면 옆걸음 · 뛰기 의도) 제품 줍기 판정(HubBells — 수평 ≤ 0.8 m ·
##   높이 0.3~1.8 m)이 줍는 데까지. pick_nearest_bell — 지금 그려진 방울을 가까운 차례로(발 높이에서 주울 수 있는 높이만) 걸어 본다.
## - 보코 상태(상점 · 장착): open_status_from_hud · wear(칸 → 타일 → 확인 상자 「사기」) · buy_candidates(타일 상태 buy).
## - 리그 대조(IT-SL-13 꼴): reference_look(지금 장착을 입힌 기준 리그 — LoadoutResolver.describe) · look(제품 리그).
## - 저장 투영: seven(원문 §11.1 7항목 — 설정 · 완료 월드 · 완료 스테이지 · 획득 보상(코인 · 꾸미기 · 업적 · 바람방울) · 경험치 · 캐릭터 설정 ·
##   진행 중 미션) + P6 선택 키(바람방울 목록 · 합계 · 플레이 시간) · canon(비교용 정규 JSON) · disk_doc(제품이 쓴 파일 그대로).
## - 끝내기: quit_by_window_close(창 닫기 요청 → App T16) · quit_from_main_menu(메인 메뉴 「끝내기」 → 확인).

const P4Shell := preload("res://tests/support/p4_shell.gd")
const MOVE: Array[StringName] = [&"walk_forward", &"walk_back", &"walk_left", &"walk_right", &"run"]
const CHECK_MS: int = 1200               # 이만큼마다 나아간 거리를 본다
const MIN_PROGRESS: float = 0.25         # 그동안 이보다 덜 움직였으면 막힘
const SIDESTEP_MS: int = 800             # 막히면 옆으로(번갈아)
const MAX_STALLS: int = 14
const JUMP_GAP_MS: int = 600
const SLOTS: Array[StringName] = [&"hat", &"outfit", &"body_color", &"accessory"]
## (P6-F2 BUG-0082 · RA-02) 스테이지 성공 평가(RewardGrant — 보상 화면 배지 카드) **밖**에서 풀리는 것이 맞는 업적 조건 종류:
## 실행 시작(ProgressionService.record_run_started — runs_total · step_mode_runs_total) · 바람방울 줍기(hub_collectibles_total).
## 그 밖(스테이지 · 별 · ★3 · 보석 · 끈기 · 힌트 없이 · 블록 · 월드 …)은 문턱을 넘는 **그 성공**의 grant에 있어야 한다 — 다음 실행 토스트로 밀리면 실패
const OUTSIDE_GRANT_TYPES: Array[String] = ["runs_total", "step_mode_runs_total", "hub_collectibles_total"]


# ================================================================================================ 업적 알림 자리
## (BUG-0082) 스테이지 grant 밖에서 풀린 업적 id 중 조건 종류가 OUTSIDE_GRANT_TYPES 밖인 것(= 배지 카드에서 토스트로 밀린 것) — 비어야 한다
static func misplaced_outside(s: AppServices, ids: Array) -> Array:
	var out: Array = []
	for id: Variant in ids:
		var def: AchievementDefinition = s.progression.get_achievement(StringName(String(id)))
		if def == null or not OUTSIDE_GRANT_TYPES.has(String(def.condition.get("type", ""))):
			out.append(String(id))
	out.sort()
	return out


## (BUG-0082) 이 업적이 스테이지 grant 밖(실행 시작 · 바람방울 — 토스트)에서 풀리는 종류인가
static func unlocks_outside_grant(s: AppServices, id: String) -> bool:
	var def: AchievementDefinition = s.progression.get_achievement(StringName(id))
	return def != null and OUTSIDE_GRANT_TYPES.has(String(def.condition.get("type", "")))


# ================================================================================================ 걷기
## 세계 수평 방향으로 걷게 하는 이동 액션 세기(카메라 기준 — ExploreDriver.steer와 같은 계산)
static func steer(yaw: float, world_dir: Vector3, run: bool, strength: float) -> void:
	var flat := Vector3(world_dir.x, 0.0, world_dir.z)
	if flat.length_squared() < 1e-6:
		release_walk()
		return
	var local: Vector3 = flat.normalized().rotated(Vector3.UP, -yaw) * clampf(strength, 0.0, 1.0)
	_press(&"walk_right", maxf(local.x, 0.0))
	_press(&"walk_left", maxf(-local.x, 0.0))
	_press(&"walk_back", maxf(local.z, 0.0))
	_press(&"walk_forward", maxf(-local.z, 0.0))
	_press(&"run", 1.0 if run else 0.0)


static func release_walk() -> void:
	for a: StringName in MOVE:
		Input.action_release(a)


static func _press(action: StringName, strength: float) -> void:
	if strength > 0.001:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


## 지금 그려진 방울 [{id, dist, rise}] — 보코 발에서 수평 거리 차례. reachable = 발 높이에서 주울 수 있는 높이(0.3~1.75 m)
static func drawn_bells(d: ScenarioDriver) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var h: WorldHubController = d.hub()
	if h == null or h.get_bells() == null or h.get_player() == null:
		return out
	var feet: Vector3 = h.get_player().global_position
	for id: StringName in h.get_bells().get_drawn_ids():
		var m: Node3D = h.get_bells().get_marker(id)
		if m == null or not m.is_inside_tree():
			continue
		var at: Vector3 = m.global_position
		var rise: float = at.y - feet.y
		out.append({"id": id, "dist": Vector2(at.x - feet.x, at.z - feet.z).length(), "rise": rise,
				"reachable": rise >= HubBells.PICK_MIN_RISE and rise <= HubBells.PICK_MAX_RISE - 0.05})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	return out


## 그 방울 쪽으로 걸어서 줍기까지(제품 판정이 그려진 목록에서 뺄 때까지). {ok, ms, stalls, jumps, walked}
static func walk_pick_bell(d: ScenarioDriver, id: StringName, max_s: float) -> Dictionary:
	var out: Dictionary = {"ok": false, "ms": 0, "stalls": 0, "jumps": 0, "walked": 0.0}
	var h: WorldHubController = d.hub()
	var bells: HubBells = h.get_bells() if h != null else null
	var marker: Node3D = bells.get_marker(id) if bells != null else null
	if marker == null or not bells.get_drawn_ids().has(id):
		d.stuck.append("walk %s: not drawn (%s)" % [String(id), d.where()])
		return out
	var player: PlayerController = h.get_player()
	var cam: CameraController = h.get_camera_controller()
	var tree: SceneTree = player.get_tree()
	var t0: int = Time.get_ticks_msec()
	var check_t: int = t0
	var check_pos: Vector3 = player.global_position
	var last_pos: Vector3 = player.global_position
	var side_until: int = 0
	var side: float = 1.0
	var last_jump: int = 0
	while Time.get_ticks_msec() - t0 < int(max_s * 1000.0):
		if not bells.get_drawn_ids().has(id):
			release_walk()
			out["ok"] = true
			out["ms"] = Time.get_ticks_msec() - t0
			d.note("bell %s: walked %.1f m in %d ms (stalls %d, jumps %d)" % [String(id), float(out["walked"]), int(out["ms"]),
					int(out["stalls"]), int(out["jumps"])])
			return out
		if not is_instance_valid(player) or not player.is_inside_tree():
			break
		var now: int = Time.get_ticks_msec()
		var p: Vector3 = player.global_position
		out["walked"] = float(out["walked"]) + Vector2(p.x - last_pos.x, p.z - last_pos.z).length()
		last_pos = p
		var at: Vector3 = marker.global_position
		var to: Vector3 = Vector3(at.x - p.x, 0.0, at.z - p.z)
		var dist: float = to.length()
		var dir: Vector3 = to
		if now < side_until:
			dir = to.normalized().rotated(Vector3.UP, side * PI * 0.5) + to.normalized() * 0.25
		steer(cam.get_view_yaw(), dir, dist > 2.0 and now >= side_until, clampf(dist / 0.6, 0.5, 1.0))
		var rise: float = at.y - p.y
		if dist < 0.6 and rise > HubBells.PICK_MAX_RISE - 0.1 and now - last_jump > JUMP_GAP_MS:
			d.shell.sh.input().trigger(&"jump")
			last_jump = now
			out["jumps"] = int(out["jumps"]) + 1
		if now - check_t >= CHECK_MS:
			if Vector2(p.x - check_pos.x, p.z - check_pos.z).length() < MIN_PROGRESS and dist > 0.5:
				out["stalls"] = int(out["stalls"]) + 1
				if int(out["stalls"]) > MAX_STALLS:
					break
				if int(out["stalls"]) % 2 == 0:
					side = -side
				side_until = now + SIDESTEP_MS
				if now - last_jump > JUMP_GAP_MS:
					d.shell.sh.input().trigger(&"jump")
					last_jump = now
					out["jumps"] = int(out["jumps"]) + 1
			check_t = now
			check_pos = p
		await tree.physics_frame
	release_walk()
	out["ms"] = Time.get_ticks_msec() - t0
	d.note("bell %s: not picked after %d ms (stalls %d, jumps %d, at %s)" % [String(id), int(out["ms"]), int(out["stalls"]),
			int(out["jumps"]), str(player.global_position if is_instance_valid(player) else Vector3.ZERO)])
	return out


## 지금 그려진 방울을 가까운 차례로 걸어 본다(주울 수 있는 높이만 — 못 가면 다음). 주운 id(없으면 &"")
static func pick_nearest_bell(d: ScenarioDriver, max_each_s: float = 25.0, tries: int = 4) -> StringName:
	var tried: Array[StringName] = []
	for _i: int in range(tries):
		var pick: StringName = &""
		for b: Dictionary in drawn_bells(d):
			if bool(b["reachable"]) and not tried.has(b["id"]):
				pick = b["id"]
				break
		if pick == &"":
			break
		tried.append(pick)
		var r: Dictionary = await walk_pick_bell(d, pick, max_each_s)
		if bool(r["ok"]):
			return pick
	d.stuck.append("no bell picked by walking (tried %s — %s)" % [str(tried), d.where()])
	return &""


# ================================================================================================ 월드맵 쪽
## 그 섬 이름표가 지금 쪽에 없으면 화면의 ‹ › 단추(Prev · Next — 보이고 켜진 것만 누름)로 그 섬의 쪽까지 넘긴다.
## 한 쪽 섬 수(Compact 4)보다 월드가 많을 때(리허설 다섯째 월드) 월드맵이 다른 쪽을 고른 채 열릴 수 있다
static func show_tag(d: ScenarioDriver, world_id: StringName) -> bool:
	var wm: WorldMapScreen = d.world_map_screen()
	if wm == null:
		d.stuck.append("show_tag %s: not on the world map (%s)" % [String(world_id), d.where()])
		return false
	var index: int = -1
	var entries: Array = wm.get_entries()
	for i: int in range(entries.size()):
		if (entries[i] as WorldMapModel.Entry).world_id == world_id:
			index = i
	if index < 0:
		d.stuck.append("show_tag %s: not on the map (%s)" % [String(world_id), d.where()])
		return false
	for _turn: int in range(entries.size() + 1):
		if wm.get_tag(world_id) != null:
			return true
		var want_page: int = index / wm.page_size()
		var arrow: String = "Prev" if want_page < wm.get_page() else "Next"
		if not await d.press_named(wm, arrow, "world map page " + arrow):
			return false
		d.note("world map: page %s → %d for %s" % [arrow, wm.get_page(), String(world_id)])
	d.stuck.append("show_tag %s: tag never shown (%s)" % [String(world_id), d.where()])
	return false


## 그 섬을 고른다: 다른 쪽이면 ‹ ›로 넘기고(쪽을 넘기면 그 쪽 첫 섬이 골라진다), 아직 안 골라졌으면 이름표를 한 번 누른다.
## 이미 고른 섬의 이름표를 또 누르면 「들어가기」와 같으므로(제품 `_on_tag_pressed`) 누르지 않는다
static func select_on_map(d: ScenarioDriver, world_id: StringName) -> bool:
	if not await show_tag(d, world_id):
		return false
	var wm: WorldMapScreen = d.world_map_screen()
	if wm.get_selected() != world_id and not await d.press(wm.get_tag(world_id), "world map tag " + String(world_id)):
		return false
	if wm.get_selected() != world_id:
		d.stuck.append("select_on_map %s: selected %s (%s)" % [String(world_id), String(wm.get_selected()), d.where()])
		return false
	return true


## 월드맵 → 그 섬 고르기(쪽 넘김 포함) → 「들어가기」 → 허브
static func enter_world(d: ScenarioDriver, world_id: StringName) -> bool:
	if not await select_on_map(d, world_id):
		return false
	if not await d.press(d.world_map_screen().get_enter_button(), "world map enter " + String(world_id)):
		return false
	return await d.wait_route(Route.Kind.HUB, "world map → hub " + String(world_id))


# ================================================================================================ 보코 상태(상점 · 장착)
## 허브 HUD 👕(보코) → 보코 상태 화면
static func open_status_from_hud(d: ScenarioDriver) -> CharacterStatusScreen:
	var hud: ExploreHud = d.hub().get_ui_host() if d.hub() != null else null
	if hud == null:
		d.stuck.append("status: no hud (%s)" % d.where())
		return null
	if not await d.press(hud.get_boko_button(), "hud boko"):
		return null
	if not await d.wait_until(func() -> bool: return d.top_node() is CharacterStatusScreen, "status screen"):
		return null
	var cs: CharacterStatusScreen = d.top_node() as CharacterStatusScreen
	await d.shell.sh.frames(2)
	cs.finish_animation()
	return cs


## 칸 → 타일 → (사야 하면) 확인 상자 「사기」. 누른 뒤 타일 상태(wearing이면 입힘)
static func wear(d: ScenarioDriver, cs: CharacterStatusScreen, slot: StringName, id: StringName) -> String:
	if not await d.press(cs.get_slot_button(slot), "status slot " + String(slot)):
		return ""
	await d.shell.sh.frames(2)
	var tile: Button = cs.get_tile(id)
	if tile == null:
		d.stuck.append("status: no tile %s in %s" % [String(id), String(slot)])
		return ""
	if not await d.press(tile, "status tile " + String(id)):
		return ""
	await d.shell.sh.frames(2)
	if cs.is_confirm_open():
		if not await d.press(cs.get_confirm_buy_button(), "status confirm buy " + String(id)):
			return ""
		await d.shell.sh.frames(2)
	cs.finish_animation()
	await d.shell.sh.frames(1)
	var t: Button = cs.get_tile(id)
	return String(t.get_meta(&"tile_state", "")) if t != null else ""


## 화면이 그린 타일 상태 {id: state} — 칸마다(칸 단추를 눌러 본다)
static func tile_states(d: ScenarioDriver, cs: CharacterStatusScreen) -> Dictionary:
	var out: Dictionary = {}
	for slot: StringName in SLOTS:
		if cs.get_slot_button(slot) == null:
			continue
		if not await d.press(cs.get_slot_button(slot), "status slot " + String(slot)):
			continue
		await d.shell.sh.frames(2)
		for row: Dictionary in d.services.progression.list_cosmetics(slot):
			var t: Button = cs.get_tile(row["cosmetic_id"])
			if t != null:
				out[row["cosmetic_id"]] = {"slot": slot, "state": String(t.get_meta(&"tile_state", "")), "price": row["price_coins"]}
	return out


## 같은 장착을 입힌 기준 리그의 모습(IT-SL-13과 같음)
static func reference_look(s: AppServices) -> Dictionary:
	var ref: CharacterRig = RigFactory.from_assets(s.assets, null, s.logger).create(&"core.rig.boko", LoadoutResolver.visuals(s.progression))
	var out: Dictionary = LoadoutResolver.describe(ref)
	ref.free()
	return out


static func hub_look(p: P4Shell) -> Dictionary:
	var rig: CharacterRig = p.hub().get_player().get_rig() if p.hub() != null and p.hub().get_player() != null else null
	return LoadoutResolver.describe(rig) if rig != null else {}


static func puzzle_look(p: P4Shell) -> Dictionary:
	var rig: CharacterRig = p.presenter().get_actor_view().get_rig() if p.presenter() != null and p.presenter().get_actor_view() != null \
			else null
	return LoadoutResolver.describe(rig) if rig != null else {}


# ================================================================================================ 저장 투영
## 원문 §11.1 7항목(+ P6 선택 키) — 비교용(정규 JSON으로 canon). 진행은 SaveData, 설정은 설정 문서
static func seven(data: SaveData, settings: Dictionary) -> Dictionary:
	var worlds: Dictionary = {}
	var bells: Dictionary = {}
	for wid: Variant in data.worlds.keys():
		var w: Dictionary = data.worlds[wid]
		worlds[wid] = {"completed": w.get("completed", false), "completed_at": w.get("completed_at", null)}
		if w.has("hub_collectibles"):
			bells[wid] = w["hub_collectibles"]
	var stages: Dictionary = {}
	for sid: Variant in data.stages.keys():
		if bool((data.stages[sid] as Dictionary).get("completed", false)):
			stages[sid] = data.stages[sid]
	var owned: Array = data.cosmetics_owned.duplicate()
	owned.sort()
	var out: Dictionary = {
		"settings": settings,
		"worlds_completed": worlds,
		"stages_completed": stages,
		"rewards": {"coins": data.coins, "cosmetics": owned, "achievements": data.achievements, "bells": bells,
				"bells_total": data.stats.get("hub_collectibles_total", 0)},
		"xp": data.xp_total,
		"character": {"rig_id": data.rig_id, "equipped": data.equipped},
		"missions": data.missions,
		"p6": {"hub_collectibles": bells, "hub_collectibles_total": data.stats.get("hub_collectibles_total", null),
				"play_time_sec": data.stats.get("play_time_sec", null)},
	}
	return out.duplicate(true)          # 깊은 복사 — 저장 메모리(살아 있는 사전)와 떨어진 그때 값


static func seven_now(s: AppServices) -> Dictionary:
	return seven(s.save.get_data(), s.settings.get_settings().to_dict())


## 제품이 쓴 파일 그대로(PRIMARY) — 없거나 깨지면 {}
static func disk_doc(root: String, doc: StringName) -> Dictionary:
	var path: String = root + SaveFileNames.primary_name(doc)
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v as Dictionary if v is Dictionary else {}


## 파일의 7항목(제품 SaveData.from_dict로 읽어서 — 같은 정규화)
static func seven_on_disk(root: String) -> Dictionary:
	var r: Result = SaveData.from_dict(disk_doc(root, SaveManager.DOC))
	var settings: Dictionary = disk_doc(root, SettingsService.DOC)
	var sr: Result = SettingsData.from_dict(settings)
	return seven(r.value as SaveData, (sr.value as SettingsData).to_dict() if sr.ok else settings) if r.ok else {}


## 비교용 정규 JSON(키 정렬 · 수는 모두 실수 — 파일에서 읽은 값과 메모리 값의 int/float 차이를 지운다)
static func canon(v: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(v)), "", true)


## 두 투영에서 다른 최상위 항목 이름
static func diff_keys(a: Dictionary, b: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for k: Variant in a.keys():
		if canon(a.get(k)) != canon(b.get(k, null)):
			out.append(String(k))
	for k: Variant in b.keys():
		if not a.has(k):
			out.append(String(k))
	return out


# ================================================================================================ 끝내기(게임 길)
## 창 닫기 요청(OS 창 ✕ — NOTIFICATION_WM_CLOSE_REQUEST → App T16: 스테이지 닫기 · flush · 잠금 풀기 · platform.request_quit(0))
static func quit_by_window_close(d: ScenarioDriver, platform: FakePlatform) -> bool:
	var n: int = platform.quit_calls.size()
	d.main.get_tree().root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	return await d.wait_until(func() -> bool: return platform.quit_calls.size() > n, "quit by window close")


## 메인 메뉴 「끝내기」 → 확인 상자 「끝내기」(T16)
static func quit_from_main_menu(d: ScenarioDriver, platform: FakePlatform) -> bool:
	var n: int = platform.quit_calls.size()
	if not await d.wait_top(&"main_menu", "main menu for quit"):
		return false
	if not await d.press_named(d.top_node(), "Quit", "main menu quit"):
		return false
	if not await d.wait_until(func() -> bool: return d.top_node() != null and d.top_node().find_child("Confirm", true, false) != null,
			"quit confirm"):
		return false
	if not await d.press_named(d.top_node(), "Confirm", "quit confirm"):
		return false
	return await d.wait_until(func() -> bool: return platform.quit_calls.size() > n, "quit from main menu")
