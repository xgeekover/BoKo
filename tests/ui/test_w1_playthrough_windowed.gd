extends GdUnitTestSuite
## **SCN-04 창 짝 시험**(계획 ID 없음 — PHASE4_PLAN 부록 C E-4 · P4-D CR-D3): 창 모드 suite(TEST_PLAN §4.1 W1 — `tools/ci/run_ci.sh --windowed`가 실제 창으로
## 돌린다, XML = build/ci/<run_id>/gdunit_wnd/). headless SCN-04(tests/scenario/test_w1_playthrough.gd)와 **같은 W1 길**을 **실제 GUI 입력**으로 끝까지:
## 마우스 누름·끌기·뗌·휠과 키(E · Esc 등)는 `Viewport.push_input`(SCN-03 · AUTO-P4-01과 같은 길), 허브 걷기는 W·A·S·D(`Input.parse_input_event` —
## 사람 손과 같은 길). 대본·몸통 = AUTO-P4-01 `w1_full`(tools/development/auto_playcheck/p4_plans.gd · p4_flow.gd) **그대로** — 이 suite와 도구 런처
## (`run_p4_flow.sh --plan w1_full`)가 같은 걸음을 밟는다(CR-D3 "같은 길"):
##   새 저장 → 첫 실행(ko 카드 · 다음 · 별명 건너뛰기) → 오프닝 ⏭ → 조작 카드 ✕ → 루미에게 걸어가 E → 수락 대사 「다음」 → 「시작!」 →
##   퍼즐 s01~s12(새 블록 카드 「좋아!」 · 코치 구멍 안 누르기 · 팔레트 끌기·누르기 · 숫자 칩 → 말풍선 ± → 닫기 · 넘겨 보기는 휠 · 「실행」) →
##   보상 「다음 단계」/「섬으로」/「새 섬으로」 → 허브 완료 대사 · 미션 m03·m04 = HUD 🗺 → 월드맵 📋 → 타일 → 미션 패널 · m05 = 월드맵에서 W1 → 📋 →
##   끝에 HUD 🗺 → 월드맵(W1 완료 · 견본 W2 열림 — "W2 열림"만 P4 변형, 원형은 P5).
## 검출기(AUTO-P4-01): 막힘 · 누를 것 못 찾음(가림 포함) · 빈 그림 + 이 suite: BokoLog ERROR 0 · 끝 진행(12 스테이지 ★3 · 월드 완료 · W2 열림).
## 그림(시연 기록 — 첫 실행 → 오프닝 → s01 → 보상 → 허브 변화 → 다음 섬 카드)은 `build/evidence/P4/demo/<UTC>/shots/`(git 무시) — 창이 그릴 때만.
## 창 그리기 지킴이(tests/support/window_draw_guard.gd): 그릴 수 없으면(잠긴 화면) "창 실행 대기"로 바로 실패(D-069).
## 시험 함수 한도 = `timeout` 인수(GdUnit 기본 300 s를 넘는다 — 단계 4 실측: headless 같은 대본 약 106 s, 창은 그보다 김).
## **실물**: 셸 전부(main.tscn · App.boot · SceneManager · UIManager · InputManager · 화면 전부) · 실제 W1 모듈 · HookHost·오프닝 · 평가 사슬 · 실제 창.
## **대역**: TestServices(FakePlatform · InMemorySaveStorage 빈 저장 · MemoryLogSink) · 시계 = 제품 SystemClock(HookHost 예약 — SCN-04와 같음).

const P4Shell := preload("res://tests/support/p4_shell.gd")
const P4Flow := preload("res://tools/development/auto_playcheck/p4_flow.gd")
const P4Plans := preload("res://tools/development/auto_playcheck/p4_plans.gd")
const DEMO_DIR: String = "res://build/evidence/P4/demo"

var _p: P4Shell = null
var _draw: String = ""


func before_test() -> void:
	_draw = await WindowDrawGuard.restore(get_tree())


func after_test() -> void:
	if _p != null:
		await _p.close()
		_p = null
	assert_bool(get_tree().paused).is_false()


func test_w1_full_gui_playthrough(timeout: int = 1500000) -> void:
	if WindowDrawGuard.stop(self, _draw):
		return
	var t0: int = Time.get_ticks_msec()
	_p = P4Shell.new()
	await _p.open(self, {"first_run": true, "clock": SystemClock.new()}, [P4Shell.W1_ROOT, P4Shell.W2_ROOT])
	var out: String = ProjectSettings.globalize_path(DEMO_DIR).path_join(Time.get_datetime_string_from_system(true).replace(":", ""))
	var flow := P4Flow.new()
	flow.main = _p.sh.main
	flow.tree = get_tree()
	assert_bool(flow.rec.open(out)).override_failure_message("cannot open " + out).is_true()
	DirAccess.make_dir_recursive_absolute(out.path_join("shots"))
	var steps: Array = P4Plans.plan("w1_full")
	assert_int(steps.size()).is_greater(100)
	flow.rec.event({"type": "start", "plan": "w1_full", "steps": steps.size(), "timeout_ms": timeout})
	var ok: bool = await flow.run_plan(steps)
	var meta: Dictionary = flow.meta()
	meta["plan"] = "w1_full"
	meta["steps_total"] = steps.size()
	meta["ok"] = ok
	meta["wall_ms"] = Time.get_ticks_msec() - t0
	flow.rec.write_json("meta.json", meta)
	flow.rec.close()
	print("W1_WINDOWED RESULT: %s steps=%d/%d findings=%d shots=%d ms=%d out=%s" % ["DONE" if ok and flow.findings.is_empty() else "FAILED",
			flow.steps_done, steps.size(), flow.findings.size(), flow.screens.size(), Time.get_ticks_msec() - t0, out.get_file()])
	assert_bool(ok).override_failure_message("stopped at step %d/%d: %s" % [flow.steps_done, steps.size(), str(flow.findings)]).is_true()
	assert_array(flow.findings).override_failure_message(str(flow.findings)).is_empty()
	var view: ProgressView = _p.services().save.get_progress_view()
	assert_int(view.stages_completed_in_world(P4Shell.W1)).is_equal(12)
	assert_int(view.stars_in_world(P4Shell.W1)).is_equal(36)
	assert_bool(view.is_world_completed(P4Shell.W1)).is_true()
	assert_bool(view.is_world_unlocked(P4Shell.w2()) or _p.services().world_manager.get_world_card(P4Shell.w2()).state == &"open").is_true()
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	assert_array(errs).override_failure_message("BokoLog ERROR: %s" % str(errs)).is_empty()
