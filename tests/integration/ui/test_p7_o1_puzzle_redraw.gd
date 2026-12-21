extends GdUnitTestSuite
## (P7-O1 — BUG-0090 회귀) 퍼즐 화면 **편집만** 상태에서 틀마다 다시 그리거나 다시 배치하는 2D 노드가 없다 — **계수로** 판별한다
## (`draw` · `resized` · `sort_children` · `minimum_size_changed` 신호 수 — 노드마다).
## 원인(메모 `PHASE7_NOTES_O1.md` 2절): 새 블록 카드의 그림 NewBlockArt가 블록마다 `_process`에서 틀마다 `queue_redraw` → 원 · 호 · 다각형 · 리본 글을
##   틀마다 새로 올렸다(BENCH-09 편집만 · 실행 중 ×2.2 — 벤치 견본 스테이지가 블록 21개를 처음 보여 카드가 열린 채 잼). 고친 뒤 그림의 움직임은
##   **층 변환**(자리 · 돌림 · 크기)으로만 하고, 띄엄띄엄 바뀌는 것(기다림 · 되풀이의 찬 점 수 · 말풍선이 나타남)만 다시 그린다.
## 세 부분: ① 실제 셸 퍼즐 화면 + 새 블록 카드(W4 s12 — 처음 보는 블록 23, 동작 종류 일곱)를 그림 한 주기(LOOP_SEC) 동안 — 어느 노드도 틀마다 그리거나
##   배치하지 않음 + 그림은 실제로 움직임(층 변환이 바뀌거나 띄엄띄엄 다시 그림) ② 동작 종류 여덟(기다림 포함 — s12 팔레트에 없음) 그림 하나씩 + 움직임
##   줄이기 = 한 주기 동안 다시 그림 0 ③ 카드를 닫은 편집기 = 틀 60개 동안 그리기 · 배치 신호 0(조사 후보 board_overlay · FitLabel · overlay_marks · HintDots
##   핑퐁이 생기면 잡힌다).
## (P7-F — 단계 6 R-β 4 보강) ②의 움직임 줄이기 확인이 실제로 무엇을 지키게: 예전에는 멈춘 그림에 `_process`를 한 번도 부르지 않아(엔진도 부르지 않음)
##   "다시 그림 0"이 저절로 참이었다. 이제 ②-a 엔진이 그 그림을 돌리지 않음(is_processing 거짓 — 제품의 멈춤 장치) + 엔진 틀 한 주기 동안 층 변환 · 보이기
##   그대로 · 다시 그림 0 ②-b **`_process`를 강제로 한 주기 돌려도** 보코 층의 크기 변환이 틀마다 항등(눌림은 그 값 그대로 그린다 — 변환으로 흉내 내지
##   않음; 같은 강제 구동에서 보통 그림은 항등이 아닌 틀이 있어 이 확인이 실패할 수 있음을 함께 봄) · 한 주기 끝 = 처음 자세 ②-c **고대비**를 켜면(제품 설정 →
##   UIManager 테마) 그림마다 보이는 층이 모두 다시 그려지고 고대비 색 묶음을 읽는다. 그림들은 퍼즐 화면(UIRoot 화면 자리) 아래에 둔다(테마가 닿게).
## 고치기 전 코드에서 ①이 실패한다(그림마다 144/144틀 — 메모 3절). **실물**: 셸 전부 · 실제 W4 모듈 · CodingEditorScreen · NewBlockCard · NewBlockArt.
## **대역**: ShellFixture 기본(InMemory 저장 · FakeClock). 시간: headless 틀은 실제 시간이 아주 짧아, 그림 시계를 틀마다 1/60 s씩 직접 민다(`_process`).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const W4_S12: StringName = &"space_adventure.s12"
const W4: StringName = &"space_adventure"
const DT: float = 1.0 / 60.0
const LAYOUT_SIGNALS: Array[StringName] = [&"resized", &"minimum_size_changed"]

var _sh: ShellFixture = null
var _counts: Dictionary = {}          # "신호|경로" → 수


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})


func after_test() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	_sh.services.settings.set_value(&"accessibility", &"high_contrast", false)
	_sh.services.stage_manager.allow_locked = false
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## @test-id BUG-0090
func test_puzzle_edit_only_does_not_redraw_or_relayout_every_frame() -> void:
	# ① 처음 보는 블록이 있는 스테이지 = 퍼즐 화면 + 새 블록 카드(편집만 — 실행 안 함)
	_sh.services.progression.mark_world_entered(W4)
	_sh.services.save.get_data().ui_state["seen_blocks"] = []
	_sh.services.save.get_data().ui_state["seen_tips"] = ["tutorial:" + String(W4_S12), "step_mode"]
	_sh.services.stage_manager.allow_locked = true
	var game: GameManager = _sh.services.game
	assert_bool(game.open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _sh.idle()
	assert_bool(game.enter_stage(W4_S12).ok).is_true()
	await _sh.idle()
	var screen: CodingEditorScreen = _sh.ui().get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = _sh.scenes().get_current_content() as PuzzleStage
	assert_object(screen).is_not_null()
	assert_object(stage).is_not_null()
	stage.get_camera_rig().skip_intro()
	await _sh.frames(5)
	var card: NewBlockCard = screen.new_block_card
	assert_object(card).override_failure_message("new block card did not open").is_not_null()
	var arts: Array[NewBlockArt] = card.arts()
	assert_int(arts.size()).is_greater_equal(20)
	var kinds: Dictionary = {}
	for a: NewBlockArt in arts:
		kinds[a.get_kind()] = true
		assert_bool(a.get_reduce_motion()).is_false()
	assert_int(kinds.size()).override_failure_message(str(kinds.keys())).is_equal(NewBlockArt.KINDS.size() - 1)   # 기다림만 없음(②가 본다)
	var frames: int = ceili(NewBlockArt.LOOP_SEC / DT)
	var before: Array[Dictionary] = []
	for a2: NewBlockArt in arts:
		before.append(_pose_of(a2))
	var moved: Dictionary = {}                                          # 그림 i → 층 변환이 바뀐 틀이 있었다
	_hook(screen)
	for f: int in range(frames):
		for i: int in range(arts.size()):
			arts[i]._process(DT)
			if not moved.has(i) and _pose_of(arts[i]) != before[i]:
				moved[i] = true
		await get_tree().process_frame
	var limit: int = floori(float(frames) / 8.0)                        # 한 주기에 띄엄띄엄(찬 점 수 · 말풍선 나타남)만 — 틀마다(=frames)가 아님
	var busy: PackedStringArray = _over(limit)
	assert_array(Array(busy)).override_failure_message("redrawn or laid out on more than %d of %d frames (card open, edit only):\n%s"
			% [limit, frames, "\n".join(busy)]).is_empty()
	for j: int in range(arts.size()):                                    # 움직임이 멈춘 것으로 통과하지 않게: 변환이 바뀌었거나 다시 그렸다
		var redrew: bool = int(_counts.get("draw|" + str(arts[j].get_path()), 0)) > 0
		assert_bool(moved.has(j) or redrew).override_failure_message("%s (%s) did not move" % [arts[j].name, arts[j].get_kind()]).is_true()
	# ② 동작 종류 여덟(기다림 포함) 하나씩 · 움직임 줄이기 = 다시 그림 0 — 그림은 퍼즐 화면 아래(UIManager 테마가 닿게 — ②-c)
	var host: Control = screen
	var solo: Array[NewBlockArt] = []
	for id: StringName in [&"move_forward", &"turn_left", &"jump", &"wait", &"interact", &"repeat_times", &"sense_goal", &"op_add"]:
		var art: NewBlockArt = NewBlockArt.new()
		art.setup(id)
		art.size = Vector2(240.0, 160.0)
		host.add_child(art)
		solo.append(art)
	var still: NewBlockArt = NewBlockArt.new()
	still.set_reduce_motion(true)
	still.setup(&"turn_right")
	host.add_child(still)
	await _sh.frames(2)
	# ②-a 제품의 멈춤 장치: 엔진이 멈춘 그림을 돌리지 않는다 → 엔진 틀 한 주기 동안 층 변환 · 보이기 그대로 · 다시 그림 0
	assert_bool(still.is_processing()).override_failure_message("the engine still drives the reduce-motion art").is_false()
	var still_pose: Dictionary = _pose_of(still)
	_counts.clear()
	for s: NewBlockArt in solo:
		_hook(s)
	_hook(still)
	for f2: int in range(frames):
		for s2: NewBlockArt in solo:
			s2._process(DT)
		await get_tree().process_frame
		assert_bool(_pose_of(still) == still_pose).override_failure_message("reduce-motion art moved on frame %d" % f2).is_true()
	var busy2: PackedStringArray = _over(limit)
	assert_array(Array(busy2)).override_failure_message("solo arts redrawn on more than %d of %d frames:\n%s" % [limit, frames, "\n".join(busy2)]).is_empty()
	var still_draws: int = 0
	for k: String in _counts.keys():
		if k.begins_with("draw|") and k.contains(str(still.get_path())):
			still_draws += int(_counts[k])
	assert_int(still_draws).override_failure_message("reduce_motion art redrew").is_equal(0)
	# ②-b `_process`를 강제로 한 주기: 움직임 줄이기 그림의 보코 층 크기 변환은 틀마다 항등(눌림을 변환으로 흉내 내지 않음) · 주기 끝 = 처음 자세.
	#      같은 구동에서 보통 그림(뛰기 · 돌기 · 손)은 항등이 아닌 틀이 있다 — 이 확인이 실패할 수 있는 확인임을 함께 본다
	var normal_scaled: Dictionary = {}
	for id2: StringName in [&"turn_right", &"jump", &"interact"]:
		var rm: NewBlockArt = NewBlockArt.new()
		rm.set_reduce_motion(true)
		rm.setup(id2)
		host.add_child(rm)
		var nm: NewBlockArt = NewBlockArt.new()
		nm.setup(id2)
		host.add_child(nm)
		var rm_start: Dictionary = _pose_of(rm)
		for f3: int in range(frames):
			rm._process(DT)
			nm._process(DT)
			assert_vector(_layer(rm, "Scene/Actor").scale).override_failure_message(
					"reduce-motion %s: actor layer scale is not identity on forced frame %d" % [id2, f3]).is_equal(Vector2.ONE)
			if not _layer(nm, "Scene/Actor").scale.is_equal_approx(Vector2.ONE):
				normal_scaled[id2] = true
		assert_bool(_pose_of(rm) == rm_start).override_failure_message("reduce-motion %s did not come back to its still pose" % id2).is_true()
		assert_float(rm.get_phase()).is_equal_approx(NewBlockArt.STILL_PHASE, 0.0001)
		rm.queue_free()
		nm.queue_free()
	assert_int(normal_scaled.size()).override_failure_message("normal arts never used a scale transform - the identity check above proves nothing").is_greater(0)
	# ②-c 고대비를 켜면 그림마다 보이는 층이 모두 다시 그려지고 고대비 색 묶음을 읽는다
	await _sh.frames(2)
	_counts.clear()
	var hc_arts: Array[NewBlockArt] = solo.duplicate()
	hc_arts.append(still)
	for a3: NewBlockArt in hc_arts:
		_hook(a3)
	_sh.services.settings.set_value(&"accessibility", &"high_contrast", true)
	await _sh.frames(2)
	for a4: NewBlockArt in hc_arts:
		assert_bool(BlockView.is_high_contrast(a4)).override_failure_message("%s does not read the high-contrast palette" % a4.get_kind()).is_true()
		for c: Node in [a4] + _internal(a4):                               # 그림 노드 + 그리는 층(스크립트 있는 Node2D — "Scene"은 그리지 않음), 보이는 것만
			var paints: bool = c == a4 or (c is Node2D and c.get_script() != null)
			if paints and (c as CanvasItem).is_visible_in_tree():
				assert_int(int(_counts.get("draw|" + str(c.get_path()), 0))).override_failure_message(
						"%s: %s was not redrawn in high contrast" % [a4.get_kind(), a4.get_path_to(c)]).is_greater(0)
	for s3: NewBlockArt in solo:
		s3.queue_free()
	still.queue_free()
	# ③ 카드를 닫은 편집기(날아가기가 끝난 뒤) = 그리기 · 배치 신호 0
	card.close()
	await get_tree().create_timer(1.0).timeout
	await _sh.frames(3)
	assert_object(screen.new_block_card).is_null()
	_counts.clear()
	_hook(screen)
	await _sh.frames(60)
	var busy3: PackedStringArray = _over(0)
	assert_array(Array(busy3)).override_failure_message("idle editor redraws or relayouts:\n%s" % "\n".join(busy3)).is_empty()


# ------------------------------------------------------------------ 도우미

## 노드와 그 아래(안쪽 자식 포함) CanvasItem 전부에 계수기를 단다
func _hook(n: Node) -> void:
	if n is CanvasItem:
		_count(n, &"draw")
		if n is Control:
			for s: StringName in LAYOUT_SIGNALS:
				_count(n, s)
			if n is Container:
				_count(n, &"sort_children")
	for c: Node in n.get_children(true):
		_hook(c)


func _count(o: Node, sig: StringName) -> void:
	var key: String = String(sig) + "|" + str(o.get_path())
	_counts[key] = 0
	o.connect(sig, func() -> void: _counts[key] = int(_counts.get(key, 0)) + 1)


## 수가 limit보다 많은 계수기("수  신호|경로")
func _over(limit: int) -> PackedStringArray:
	var out := PackedStringArray()
	for k: String in _counts.keys():
		if int(_counts[k]) > limit:
			out.append("%4d  %s" % [int(_counts[k]), k])
	out.sort()
	return out


## 그림 아래 층(안쪽 자식 포함 — Node2D · Control)의 지역 변환 + 보이기(움직임 판별)
func _pose_of(art: NewBlockArt) -> Dictionary:
	var out: Dictionary = {}
	for c: Node in _internal(art):
		out[str(art.get_path_to(c))] = [(c as CanvasItem).get_transform(), (c as CanvasItem).visible]
	return out


## 그림 안 층(안쪽 자식 경로 — 예 "Scene/Actor")
func _layer(art: NewBlockArt, rel: String) -> Node2D:
	for c: Node in _internal(art):
		if str(art.get_path_to(c)) == rel:
			return c as Node2D
	return null


func _internal(n: Node) -> Array[Node]:
	var out: Array[Node] = []
	for c: Node in n.get_children(true):
		if c is CanvasItem:
			out.append(c)
		out.append_array(_internal(c))
	return out
