extends GdUnitTestSuite
## IT-SL-08 `test_kill_mid_session_recovers`(TEST_PLAN §3.7 — P6 · REQ-PROC-162) — P6-T 단계 3. IT-SL-10과 같은 꼴(하위 프로세스 · 바깥 하네스):
## `tests/integration/save/kill_harness.sh mid`(P6-T 단계 1a — 실제 게임 프로세스 · 격리 HOME · 모든 Godot 호출에 외부 시간 제한 · SIGKILL)가
## **플레이 중 세 지점**에서 프로세스를 강제 종료하고 다시 실행한다. 지점은 로그 줄로 정한다(시간 추정 아님):
##   hub   = 허브에 들어온 뒤 디바운스 저장 줄(`save` INFO saved reason debounce) 0.5 s 뒤 — 허브에 있는 채로
##   draft = 퍼즐(s11)이 열리고 개발 인수 `--dev-edit`(P6-I0 CR-T-1)가 **이번 실행 안에서** 기준 해답 블록을 편집 연산으로 넣은 뒤(실행 없음) 첫 디바운스
##           저장 0.5 s 뒤 — 이번 실행이 편집한 초안이 확정된 다음
##   run   = 같은 퍼즐 + `--dev-solve` → 실행 단추 1 s 뒤(실행 중 · 성공 저장 전)
## 시작 저장 = `tests/fixtures/saves/v1/p6_optional_fields.json`(W1 s01~s10 ★3 · s11 초안 · P6 새 선택 키 — 바람방울 목록 · 합계 · 플레이 시간).
## 판정(하네스 표식 줄 — 지점마다): 그 지점에서 죽음 · 남은 파일 = 온전한 boko.save · **마지막 확정 상태 = 그 지점의 것**(hub = 이번 실행이 쓴 허브 위치 ·
##   draft = 이번 실행이 편집한 초안 + s11 위치 · run = 실행이 커밋한 것 0 — 부팅 때 불러온 직후 업적 커밋(CR-PR-3)만 다름) · P6 선택 키 보존 →
##   같은 HOME으로 다시 실행: loaded(복구·새로 만듦 아님) · 손상 보관 0 · .tmp 0 · ERROR 0 · 진행 칸 = A가 남긴 파일 · 깨끗이 닫힌 같은 바이트에서 다시 연
##   대조 C와 문서 같음 · run은 대조 F(같은 시작 저장으로 끝까지 = 성공이 저장되는 실제 실행이었음).
## **실물**: 게임 프로세스 전부(main.tscn → App.boot → CompositionRoot → FileSaveStorage · InstanceLock · FileLogSink) · 실제 W1 모듈. 대역 없음
##   (개발용 월드 런처 인수 `--only-module` · `--start` · `--dev-save` · `--dev-edit` · `--dev-solve` · `--save-probe` — 디버그 빌드 제품 길).
## 실측: 하네스 한 번 약 140 s(최대 140.8 s) → 실측 × 5(TEST_PLAN §4.1) = 시간 상한 **750 s**(하위 프로세스 — 먼저 걸리는 쪽) · 함수 timeout **810 s**(+60 s — 하네스가
## 스스로 끝나거나 124로 끊긴 뒤 판정할 틈). P8-T · D-168 — 이전 480 · 540 s.

const KILL_HARNESS: String = "tests/integration/save/kill_harness.sh"
const POINTS: Array[String] = ["hub", "draft", "run"]
## 지점마다 반드시 PASS로 나와야 하는 핵심 판정(표식이 빠진 거짓 통과 방지 — 하네스가 판정을 건너뛰면 줄이 없다)
const CORE_CHECKS: Array[String] = ["a_reached_point", "a_killed_mid_play", "a_save_intact", "a_committed_point", "p6_keys_kept", "b_exit",
		"b_loaded", "b_rewrote_loaded_state", "no_corruption", "b_no_error", "b_kept_committed", "c_control_relaunch", "relaunch_same_as_clean"]


## @test-id IT-SL-08
func test_kill_mid_session_recovers(timeout: int = 810000) -> void:
	var t0: int = Time.get_ticks_msec()
	var base: String = SubprocessRunner.fresh_dir("test/it_sl_08")
	var argv := PackedStringArray(["/bin/bash", SubprocessRunner.repo_root() + "/" + KILL_HARNESS, "mid", "--home", base.path_join("home"),
			"--out", base.path_join("out")])
	var r: Dictionary = SubprocessRunner.run(argv, 750)
	var out: String = String(r["output"])
	var result: PackedStringArray = SubprocessRunner.lines_with_prefix(out, "KILL_HARNESS RESULT:")
	assert_int(result.size()).override_failure_message(out).is_equal(1)
	assert_str(result[0] if not result.is_empty() else "").override_failure_message(out).starts_with("KILL_HARNESS RESULT: PASS mode=mid")
	assert_int(int(r["exit"])).override_failure_message(out).is_equal(0)
	var fails: PackedStringArray = PackedStringArray()
	for l: String in SubprocessRunner.lines_with_prefix(out, "KILL_HARNESS CHECK "):
		if l.contains(" FAIL "):
			fails.append(l)
	assert_array(Array(fails)).override_failure_message(out).is_empty()
	for p: String in POINTS:
		for name: String in CORE_CHECKS:
			assert_int(SubprocessRunner.lines_with_prefix(out, "KILL_HARNESS CHECK %s.%s PASS" % [p, name]).size()) \
					.override_failure_message("%s.%s missing or not PASS\n%s" % [p, name, out]).is_equal(1)
	assert_int(SubprocessRunner.lines_with_prefix(out, "KILL_HARNESS CHECK run.f_run_would_finish PASS").size()).override_failure_message(out) \
			.is_equal(1)
	print("IT_SL_08 RESULT: %s · %d ms" % [result[0] if not result.is_empty() else "-", Time.get_ticks_msec() - t0])
	SubprocessRunner.remove_tree(base)
