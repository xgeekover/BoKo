# Phase 1 반박 검토 B — 셸·지역화/로그/이벤트·CI 판정 무결성·테스트 빈틈

> 검토자: 독립 반박 검토자 B (이 코드를 쓰지 않음). 기준 커밋 `ee773b0`(main). 저장소는 읽기만 했고, 실험은 `build/scratch/review_b/` 사본에서만 했다.
> 목적: "Phase 1 품질 게이트가 정당하게 통과했다"는 주장을 반박할 근거를 찾는다.
> 제외(이미 알려짐): `PHASE1_FIX_LIST.md` F-01~F-19·Q-E 결정, D-045 변형 5건(정직하게 표기된 경우), IT-LO-08 부분 상태(F-10), `PHASE1_DOCSYNC.md` (나) Q-1~Q-11, M1~M7/S1 not_applicable(D-041), ARCHITECTURE §13의 P2+ 항목.

## 요약

- **건수**: CRITICAL **0** · MAJOR **4**(B-01·B-03·B-07·B-12) · MINOR **9**(B-02·B-04·B-05·B-06·B-08·B-09·B-10·B-11·B-13) — 합계 13. CONFIRMED 12 · PLAUSIBLE 1(B-06).
- **판정(반박 결과)**: 게이트 판정 자체는 재현된다 — 기준 커밋 내용의 깨끗한 사본에서 `tools/ci/run_ci.sh --phase 1 --windowed` = `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261129T102837Z-2ef905a-9cv9`, C6 364·W1 3 testcase, R1 `missing=0`, R3 `not_executed=0`). 그러나 "정당하게 통과"는 **부분적으로 반박된다**:
  1. P1 게이트 행이 직접 요구하는 ID 두 개가 계획 기대의 일부를 재지 않는다 — **ES-T12**(REQ-PROC-112: "일시정지를 켜고 끈 주체 = 한 곳 — 호출 기록")는 Main 자기 기록만 보며 두 번째 쓰기 주체가 있어도 통과(B-07, 변형 시험으로 확인), **IT-SL-02**(REQ-PROC-113: "배율 적용")는 headless 창 1280×720에서 늘 참이라 저장 배율을 무시해도 통과(B-12, 변형 시험으로 확인).
  2. R 게이트(R1~R3)를 계산하는 `check_required_tests.py`는 어떤 회귀 시험에도 묶여 있지 않다 — SELF-10은 얼린 결과 파일을 재생할 뿐이라 R1·R3를 늘 참으로 만들어도 SELF 전부 녹색(B-01). P1-E가 더한 W1 판정에도 견본이 없다(B-02).
  3. 현재 저장소의 유일한 `--phase 1 --windowed` PASS 기록은 `dirty: true` 트리(29e02b0)다 — 판정기가 `dirty`를 보지 않는다(B-08, 깨끗한 재현은 PASS).
- **CI 판정 경로에서 fail-open 아님을 확인한 것**: `--windowed` 없이 `--phase 1`이면 창 모드 ID가 R3 `not_executed`로 FAIL(조회 = `gdunit_wnd`), 창 모드 ID를 headless 폴더에 두거나 그 반대도 R3 FAIL, `.gdignore` 폴더의 태그는 R1 missing, W1 단계 종료 코드·XML 수·`<failure>`·static 수·Overall Summary·orphans 모두 판정, C7·C8 단계가 결과 파일을 못 쓰면 S1·R 실패, 판정기 출력 마지막 줄이 없으면 FAIL.
- **표본(계획 행 + 태그된 시험을 열어 대조한 ID, 47개 이상)**: SD-T07·T11·T12·T14·T26 · IT-SL-01·02·03·04·05·06·11·12 · IT-LO-01·03·04·05·06·07(·08은 F-10 제외) · LK-T01·T03·T05·T08·T09·T10 · ES-T12 · PS-T01~T15(15) · L10N-T01~T04 · LG-T01·T02 · LC-T01~T32(공통 판정 함수 + LC-T14·T15·T26·T27·T31·T32 견본·코드) · SELF-01~14.
- **변형(mutation) 실험**(사본 `build/scratch/review_b/repo`, 모두 원복): C8 R1·R3 강제 참 → SELF 녹색(B-01) · 시험 씬의 별칭/직접 트리 일시정지 쓰기 → ES-T12 녹색(B-07) · presentation `call(&"save_now")`·Callable `put_draft`·`set(&"paused")` → 계층 검사 녹색(B-07) · ResourceManager 예상 밖 ERROR → LK-T08·T09 녹색(B-09) · 저장 UI 배율 무시 → IT-SL-02 녹색(B-12). 반대로 LK-T01 고아 기준값은 실측 0이라 "고아 0" 대신 기준값 비교를 쓰는 차이는 실제 영향이 없어 보고하지 않음.

## 발견 사항

### B-01 [MAJOR · CONFIRMED] C8(R1~R3 계산)이 어떤 회귀 시험에도 묶여 있지 않다 — SELF-10은 얼려 둔 `required_tests.json`을 다시 읽을 뿐

- **위치**: `tests/unit/tools/test_ci_selftest.gd:72-75`(SELF-10 = `_replay("self_10a"/"self_10b")`), `tools/ci/judge_ci.py:412-425`(`check_r`가 `<run_dir>/required_tests.json`의 `r1`·`r3` 불리언을 그대로 읽음), `tools/ci/check_required_tests.py:198-201`(실제 R1·R3 계산)
- **계약**: TEST_PLAN §3.12 SELF-10 "계획 ID 태그를 지운 소스 / 오타 ID → FAIL, 잡는 검사 R1 / R2", §4.5 "기록 재생(빠름, **매 실행** C9 전)", REQ-TEST-901 "일부러 실패시킨 테스트가 실패로 판정되는 기록", ADR-0021 결정 4·5.
- **문제**: 기록 재생은 판정기(`judge_ci.py`)만 다시 돌린다. R1~R3 값을 만드는 것은 C8 `check_required_tests.py`인데, 재생 견본의 `run/required_tests.json`은 P1-A가 예전에 기록한 **결과 파일**(예: `self_10a`는 `r1: false`가 이미 적혀 있음)이라, 지금의 `check_required_tests.py`를 한 줄도 실행하지 않는다. 저장소 어디에도(`grep -rl check_required_tests tests tools`) 이 스크립트를 돌리는 시험이 없다. 실제 실행 경로(`selftest_live.sh`)는 `run_ci.sh`에 없고, 마지막 기록은 P1-A 단계(커밋 `bf6a8c9` 무렵)이며 P1-E가 판정기를 바꾼 `2b2ec7d` 뒤에는 재생만 돌렸다(PHASE1_NOTES_E 실행 기록 "judge_ci.py --selftest").
- **실패 시나리오**: 누군가 `check_required_tests.py`를 고치다 R1·R3가 늘 참이 되게 만들면(예: 창 모드 조회 분기·태그 파서 수정 실수) 계획 ID가 빠지거나 한 번도 안 돈 상태에서도 `--phase 1` 게이트가 PASS이고, SELF-10을 포함한 SELF 15건도 모두 녹색이다.
- **증거(사본 `build/scratch/review_b/repo`)**: `check_required_tests.py`의 `r1 = not missing`→`r1 = True`, `r3 = …`→`r3 = True`로 바꿈 → `python3 -I tools/ci/judge_ci.py --selftest` = `CI_SELFTEST RESULT: PASS cases=16 mismatches=0` · GdUnit `tests/unit/tools/test_ci_selftest.gd` = `15 test cases | 0 failures`(SELF-10 `test_missing_and_typo_test_ids_are_fail` pass). 같은 변형 검사기를 `LC-T01` 태그를 지우고 XML이 하나도 없는 실행 폴더에 돌리면 `missing_in_source: LC-T01`·`not_executed` 117개인데 `REQUIRED_TESTS RESULT: PASS … missing=1`(`r1 True r3 True`). 사본은 원복함.
- **제안**: SELF-10(그리고 창 모드 R3 경로)을 재생할 때 견본의 소스 트리·XML에 **현재** `check_required_tests.py`를 돌려 `required_tests.json`을 새로 만들고 판정하게 하거나, C8 단위 시험(태그 삭제·오타·미실행·창 모드 ID가 headless XML에만 있음)을 따로 둔다.

### B-02 [MINOR · CONFIRMED] P1-E가 더한 W1 판정에 자기 검증 견본이 없다

- **위치**: `tools/ci/judge_ci.py:281-318`(`check_w1`), `tests/fixtures/ci_selftest/*`(16개 모두 W1 단계 없음 — `check_w1`이 바로 `return`).
- **계약**: TEST_PLAN §4.5 "판정기가 실패를 정말 잡는지 일부러 망가뜨린 입력으로 확인", ADR-0021.
- **문제**: W1(창 모드 XML의 V1·V2·V4~V8·V11)과 창 모드 ID의 R3 조회는 게이트 명령 `run_ci.sh --phase 1 --windowed`의 필수 경로인데, 회귀로 확인하는 견본이 0개다. PHASE1_NOTES_E 반증 ④(옛 실행 사본에 `<failure>`를 심음)는 손으로 한 번 한 기록일 뿐 다시 돌릴 수 없다. `judge_ci.py`가 바뀌어 W1이 조용히 통과해도 SELF 전부가 녹색으로 남는다.
- **제안**: `self_w1_fail`(gdunit_wnd에 `<failure>`), `self_w1_missing`(W1 단계는 있는데 XML 0개), `self_w1_notrun`(`windowed: true`인데 W1 단계 없음) 견본을 더한다.

### B-03 [MAJOR · CONFIRMED] 설정 화면: 음량이 "즉시 반영"되지 않고, 설정 저장 실패가 아이·보호자에게 전혀 알려지지 않는다

- **위치**: `presentation/menus/settings/settings_screen.gd:167-180`(`_on_slider`는 `_dirty_audio`에만 넣고 500 ms 타이머 뒤 `_flush_audio` → `SettingsService.set_value`), `presentation/audio/audio_manager.gd:34-36`(적용은 `settings_changed(&"audio")`에서만), `settings_screen.gd:182-188`(`set_locale` 결과의 `warnings`를 보지 않음), `settings_screen.gd:173-180`(`set_value` 결과를 버림), `core/application/save/settings_service.gd:122-125·143-146`(쓰기 실패 = `ok` + 경고 `settings_write_failed` + WARN 로그만).
- **계약**: WF-11 §1 "**모든 변경은 즉시 반영 + 500 ms 디바운스 저장**(`settings.json`). **저장 실패 → 토스트(보호자용)**." (Phase 열 "P1(언어·음량 최소)") · ARCHITECTURE §5.14 SettingsService 주석 "쓰기 실패 = 값은 메모리에 적용하고 ok + 경고 settings_write_failed(… save_failed 이벤트 없음)" — 즉 알림은 결과 경고를 받는 화면 몫인데 화면이 버린다.
- **실패 시나리오**: ① 아이가 "전체 소리" 손잡이를 끄는 동안 소리는 그대로이고, 손을 뗀 뒤 0.5 s가 지나야 바뀐다(끌기 중 값이 바뀔 때마다 `_timer.start()`로 다시 미뤄짐) — "즉시 반영"이 아니다. ② 디스크가 가득 차 `settings.json` 쓰기가 실패해도 언어 카드는 "언어를 바꿨어요" 토스트만 띄우고(`r.ok`가 참이므로) 실패 안내는 0. 다음 실행에서 언어·음량이 조용히 되돌아간다. ③ 설정 화면이 열린 채 0.5 s 안에 창을 닫으면 T16(`GameManager.request_quit`)은 진행만 `flush`하고 화면 `teardown()`은 불리지 않아 마지막 음량 변경이 저장되지 않는다.
- **증거**: 위 줄 그대로(`_on_slider` → `_dirty_audio[key] = …; _timer.start()`만, AudioManager는 `settings_changed`만 구독). `grep -rn "settings_write_failed\|warnings" presentation` = 0건. 이 경로를 보는 시험도 없다(IT-LO-04는 성공 경로만, 저장 실패 주입 시험 없음).
- **제안**: 슬라이더 값을 AudioManager에 바로 적용(미리 보기)하고 저장만 디바운스, `Result.warnings`에 `settings_write_failed`가 있으면 `toast_requested("core.ui.toast.save_failed")`(보호자용), 설정 화면 `teardown`/T16에서 대기 값 flush. 실패 주입(InMemorySaveStorage `fail_next_write`) 시험 추가.

### B-04 [MINOR · CONFIRMED] §4.3-3 "씬 단독 실행(F6) 대체 경로"가 어느 화면에도 없다 — `App.dev_services()`는 아무도 부르지 않는 코드

- **위치**: `presentation/app/app.gd:91-106`(`dev_services()`), `presentation/menus/main_menu/main_menu_screen.gd:109-110`(`_ready()`가 `_primary.grab_focus()` — `setup` 없이 뜨면 `_primary == null`), 같은 꼴 `settings_screen.gd:71`·`pause_menu.gd:48`·`boot_error_screen.gd:56`. `grep -rn dev_services presentation` = app.gd 정의뿐.
- **계약**: ARCHITECTURE §4.3-3 "씬을 에디터에서 단독 실행(F6)하면 `setup`이 불리지 않는다 → 씬 루트의 `_ready()`가 `_services == null and OS.is_debug_build()`이면 `setup(App.dev_services(), {})` … 릴리스 빌드에서는 이 경로가 오류 로그 후 메인 메뉴로 돌아간다", §4.1 App 일 (3).
- **실패 시나리오**: 개발자가 `main_menu_screen.tscn`을 F6으로 열면 `_ready()`에서 null 호출 오류로 멈춘다(빈 화면). 문서가 약속한 "dev 저장 위치 user://dev/로 따로 조립" 경로는 한 번도 실행·시험되지 않는다(시험 0). 또 `dev_services()`는 `user://dev/`에 잠금을 잡지만 하트비트(Main)도 해제(T16)도 없어, 다음 F6 실행이 LK-3 회수 기준(15 s) 안이면 `held`(이미 켜져 있음)로 거부될 수 있다(코드 읽기 — 재현 안 함).
- **제안**: 화면 루트 `_ready()`에 §4.3-3 대체 경로를 넣거나, 계약을 "P1 화면은 F6 미지원"으로 고치고 `dev_services()`를 지운다.

### B-05 [MINOR · CONFIRMED] ARCHITECTURE §4.4가 "LK-T03 연결 수 검사가 원본·중계 이중 구독을 잡는다"고 하지만 LK-T03은 EventManager 신호만 센다

- **위치**: `tests/integration/scene/test_scene_transition_leaks.gd:62-87`(LK-T03 — `events.connection_count()`·`connection_counts()`만), `core/application/event/event_manager.gd:35-49`(세는 대상 = 버스 신호 8개).
- **계약**: ARCHITECTURE §4.4 EV-1 "presentation은 EventManager 쪽만 구독한다 … 그래서 두 곳을 모두 구독해 토스트·갱신을 두 번 하는 화면이 생기지 않는다(**LK-T03 연결 수 검사가 원본·중계 이중 구독을 잡는다** — TEST_PLAN 견본 추가 요청)".
- **문제**: 원본 신호(`SaveManager.write_failed`·`LocalizationManager.locale_changed`·`SettingsService.changed`·`ModuleService.report_updated`)의 구독 수는 어디서도 세지 않고, 계층 검사(`layer_rules.json`)에도 EV-1 규칙이 없다. 화면이 `services.save.write_failed.connect(_on_x)`와 `services.events.save_failed.connect(_on_x)`를 둘 다 걸어 저장 실패 토스트를 두 번 띄워도 LK-T03은 녹색이다(메서드 Callable이라 해제 뒤 수는 복귀). 지금 코드는 위반이 없음을 직접 확인했다(`grep "\.connect(" presentation`) — 결함은 "검사가 있다"는 정본 주장이다.
- **제안**: LK-T03(또는 별도 시험)에서 원본 신호 4개의 presentation 쪽 연결이 0인지 보거나, R-19처럼 정적 규칙(`write_failed`·`report_updated`·`localization.locale_changed`·`settings.changed`의 presentation `connect` 금지)을 둔다.

### B-06 [MINOR · PLAUSIBLE] FileLogSink에 동시 쓰기 보호가 없다 — 엔진 오류 포착기가 다른 스레드에서 같은 싱크에 쓴다

- **위치**: `core/infrastructure/logging/engine_error_capture.gd:78-94`(뮤텍스를 **푼 뒤** `sink.write(…)` — 엔진이 부른 스레드에서), `core/infrastructure/logging/file_log_sink.gd:40-51·92-105`(`_file`·`_size`·`_rotate()`에 잠금 없음, 메인 스레드 BokoLog도 같은 객체에 씀), `presentation/app/composition/composition_root.gd:55-57`(같은 FileLogSink를 BokoLog 싱크이자 포착기 대상으로 연결).
- **계약**: ARCHITECTURE §5.10 "`_log_error`는 다른 스레드에서도 불리므로 … Mutex로 지킨다", §8 "엔진 경고·오류는 … `boko.log`로 옮긴다 — BoKo 로그 하나로 모은다". ResourceManager는 스레드 로딩(`request_async` — 시험 씬·P4 허브)을 쓴다.
- **실패 시나리오**: 스레드 로딩 중 의존 자원 오류(엔진 ERROR)가 작업 스레드에서 `_log_error` → `FileLogSink.write`를 부르는 순간 메인 스레드가 같은 싱크에 `write`하거나 1 MiB 회전(`close()`→`rename`)을 하면, 한 `FileAccess`를 두 스레드가 동시에 쓰거나 닫힌 핸들에 쓴다 — 줄이 섞이거나(최소) 엔진 크래시(최악). 또 `_forwarding`이 켜진 동안 다른 스레드의 엔진 오류는 **세기만 하고 파일에는 남지 않는다**(보호자가 보낼 기록에서 빠짐).
- **증거**: 코드 읽기. 재현은 하지 않았다(스레드 경합 창이 좁다). 이 경로(엔진 오류 → 파일)를 실제 엔진 오류로 시험하는 케이스도 없다(LG-T01은 `install_engine_capture`를 켜지만 엔진 오류를 일으키지 않는다).
- **제안**: FileLogSink.write 안에 Mutex(또는 포착기가 줄을 큐에 넣고 메인 스레드 `poll`에서 쓰기), 그리고 다른 스레드 엔진 오류를 실제로 내는 시험 1개.

### B-07 [MAJOR · CONFIRMED] ES-T12가 "트리 일시정지를 켜고 끈 주체 = 한 곳"을 시험하지 않는다 — Main 자기 기록만 보고, R-18 정적 규칙은 별칭 한 줄로 빠져나간다

- **위치**: `tests/integration/scene/test_shell_pause.gd:64-65`(`main.get_pause_log() == [true, false]` — **Main이 자기가 쓴 것만** 기록), `presentation/app/main.gd:104-106`(`_apply_pause`만 `_pause_log`에 추가), `tools/development/layer_rules.json` `forbidden_outside["res://presentation/app/main.gd"].patterns = ["get_tree().paused =", "set_pause("]`(글자 패턴), `tools/development/layer_check_core.gd:753-771`, R-19 = `layer_check_core.gd:750-751`(`.메서드(` 꼴만).
- **계약**: TEST_PLAN §3.9 ES-T12 기대 "트리 일시정지를 켜고 끈 주체 = GameManager 쪽 한 곳뿐(**퍼즐·시험 화면의 `get_tree().paused` 쓰기 0 — 호출 기록**)"; REQ-PROC-112(P1 게이트 행)가 ES-T12를 요구; ARCHITECTURE §7.1·GM-7·R-18 "적용은 Main만"; R-19(§4.3-2) presentation의 흐름·저장 쓰기 금지.
- **문제**: 시험은 다른 코드가 트리 일시정지를 썼는지 볼 수단이 없다(호출 기록 = Main 내부 배열). 정적 규칙 R-18은 `get_tree().paused =` 글자만 찾으므로 `var t := get_tree(); t.paused = true`·`get_tree().set(&"paused", true)`는 통과한다. 같은 꼴로 R-19도 `services.save.call(&"save_now", …)`·`var w := services.save.put_draft; w.call(…)`을 못 잡는다.
- **증거(사본)**: ① `presentation/app/debug/test_scene.gd` `_on_pause()`에 `var tree: SceneTree = get_tree(); tree.paused = true`를 더함 → `check_layers.sh` = `LAYER_CHECK RESULT: PASS violations=0`, ES-T12 = `1 test cases | 0 failures`(PASS). ② 같은 자리에 `get_tree().paused = true`(직접 꼴) → 계층 검사는 `R-18` 1건으로 FAIL이지만 **ES-T12는 그대로 PASS** — 계획이 ES-T12에 맡긴 "호출 기록" 판정은 사실상 없다. ③ `presentation/menus/zz/r19_probe.gd`에 `services.save.call(&"save_now", &"x")`·`Callable` 경유 `put_draft`·`t.set(&"paused", true)` → `LAYER_CHECK RESULT: PASS violations=0`. 사본은 모두 원복.
- **실패 시나리오**: P3 퍼즐 화면(PuzzleStage)이 실행 중 `var tree := get_tree(); tree.paused = false`로 스스로 풀면 GameManager는 PAUSED{menu}로 알고 있는데 트리는 돈다 — AR3-003이 막으려던 "닫힌 메뉴 뒤 돌아가는/멈춘 화면"이 CI 녹색으로 들어온다.
- **제안**: ES-T12에서 `SceneTree`의 `paused` 변경을 바깥에서 관찰(예: 매 프레임 `get_tree().paused`와 `game.has_overlay(PAUSED)`가 늘 같은지 + Main 기록 외 변경 0), R-18을 토큰 판정(`SceneTree` 타입 값의 `.paused` 대입·`set(&"paused"`)으로, R-19에 `call(&"<금지 메서드>"`·메서드 참조(괄호 없는 `.save_now`)를 더한다.

### B-08 [MINOR · CONFIRMED] 게이트 PASS 기록이 커밋되지 않은 작업 트리에서 나왔다 — 판정기는 `dirty`를 판정하지 않는다

- **위치**: `tools/ci/ci_pipeline.py:191-193`(`dirty`를 기록만), `tools/ci/judge_ci.py`(어떤 검사도 `run.dirty`를 보지 않음), 저장소 `build/ci/` 실행 기록.
- **계약**: TEST_PLAN §4.3 "게이트 증거 … `run.json`·`verdict.json` … 보고서 본문에 SHA-256", §4.4-4 "증거 고정", REQ-PROC-027.
- **사실**: `build/ci/` 아래 `--phase 1 --windowed` PASS는 `20261129T101105Z-29e02b0-60mr` 하나뿐인데 `run.json` `"commit": "29e02b0…", "dirty": true`다(기준 커밋 `ee773b0`에 대한 실행 기록은 없다). PHASE1_NOTES_E의 첫 PASS(`…095852Z-2b2ec7d-oyi9`)도 "Q-E1 패치를 임시로 대고 커밋하지 않고 되돌린" 트리다. `--phase N`(게이트) 실행에서도 작업 트리가 더러우면 판정이 그대로 PASS라, 어떤 커밋에도 대응하지 않는 PASS가 증거로 남을 수 있다.
- **검토자 재현**: 같은 내용의 깨끗한 사본(`build/scratch/review_b/repo`, 커밋 = `ee773b0` 내용 + 추적 파일 `build/.gdignore`)에서 `tools/ci/run_ci.sh --phase 1 --windowed` → run `20261129T102837Z-2ef905a-9cv9` **`CI_VERDICT RESULT: PASS failed_checks=0`**(C6 364·W1 3 testcase, R1 `missing=0`, R3 `not_executed=0`). 즉 지금 결과 자체는 맞다 — 결함은 절차·판정기 쪽이다.
- **제안**: `--phase ≥ 1`이면 `dirty == true`를 `V0`(또는 C0) 실패로 하거나, 최소한 `verdict.json`에 `dirty`를 넣고 Phase 보고서가 깨끗한 실행 run_id만 인용하게 한다.

### B-09 [MINOR · CONFIRMED] DT-12 ② "소비되지 않은 ERROR → 실패"가 P1-D 계열 suite(LK-T08·T09 포함)와 통합 시험 하나에 없다 — 자체 `CollectSink`가 예상 밖 ERROR를 삼킨다

- **위치**: `tests/unit/infrastructure/resource/test_resource_manager.gd:13-40`(LK-T08·LK-T09 — `CollectSink`, `after_test`는 `_rm = null`뿐), `tests/unit/application/game/flow_test_support.gd:119-131·164-166`(`CollectSink`·`logger()` — game·stage·world·module suite 공용), `tests/integration/module/test_module_boot_fixtures.gd`(통합 — after_test 없음). 같은 꼴: `test_game_manager.gd`(18)·`test_stage_manager.gd`(7)·`test_world_manager.gd`(6)·`test_module_service.gd`(9)·`test_module_validator.gd`(16)·`test_progress_snapshot.gd`(3).
- **계약**: TEST_PLAN DT-12 ② "`after_test`에서 소비되지 않은 ERROR가 남으면 실패(예상 밖 오류를 놓치지 않음 — SELF-13이 확인)", ARCHITECTURE §8 "테스트 중 ERROR 싱크", AR3-021("싱크를 바꾼 뒤 예상 밖 오류를 놓침"). 기록 전용 싱크는 `push_error`를 부르지 않으므로 이 단언이 없으면 GdUnit이 볼 길이 없다.
- **증거(사본)**: `ResourceManager.load_now`의 캐시 적중 분기에 `_logger.error(&"scene", "MUTATION: unexpected error on cache hit", {})`를 넣음 → `tests/unit/infrastructure/resource/test_resource_manager.gd` = `6 test cases | 0 failures`(LK-T08·LK-T09 PASS). 원복함. (셸 시험은 MemoryLogSink를 쓰므로 같은 변형을 LK-T01이 뒤늦게 잡을 수는 있다 — 단위 수준 보증이 없다는 뜻.)
- **실패 시나리오**: GameManager·StageManager·ModuleService가 정상 경로에서 ERROR를 남기는 회귀(예: 잘못된 전이를 WARN 대신 ERROR로)가 이 suite들에서는 녹색이고, 셸이 그 경로를 지나지 않으면 CI 전체가 녹색이다. SELF-13의 "싱크를 바꿔도 놓치지 않는다" 보증이 이 suite들에는 성립하지 않는다.
- **제안**: `CollectSink`를 `MemoryLogSink`로 바꾸고 `after_test`에 `unconsumed_errors()` 단언(의도된 ERROR는 `consume`).

### B-10 [MINOR · CONFIRMED] IT-SL-11·IT-SL-12 ③ 실제 프로세스 경로가 계획의 "저장" 기대를 재지 않는다

- **위치**: `tests/integration/save/instance_harness.sh:110-116`(refuse — A는 `a_exit`·`a_t16`·`a_released`·`a_no_error`만), `:117-129`(kill — B는 `b_stale_warn`·`b_main_menu`·`b_no_error`·`b_released`만), `tests/integration/save/test_instance_lock_e2e.gd:37-39·100-102`(확인하는 표식 목록).
- **계약**: TEST_PLAN §3.7 IT-SL-11 "… `token`은 A의 것 그대로, **A는 이후 저장·종료 정상**(QD-13)", IT-SL-12 "①~④ 모두 잠금 회수(`acquired_stale`, WARN 1) → **정상 부팅·저장**".
- **문제**: 두 하네스 모드 모두 A·B가 메인 메뉴에서 `--auto-quit`로 끝나며 진행이 더럽지 않아 T16 `flush`가 아무것도 쓰지 않는다 — 실제 프로세스 경로에서 "저장이 된다"는 한 번도 확인되지 않는다(①②④는 같은 프로세스 셸에서 `save_now`로 확인하지만 ③ 실제 SIGKILL 회수 경로는 아니다). 예: B의 회수 뒤 A가 남긴 `boko.lock` 처리·지문 기억이 어긋나 첫 저장이 `ERR_FILE_ALREADY_IN_USE`(충돌 사본)로 가는 회귀가 생겨도 ③은 녹색이다.
- **제안**: 하네스에 "진행을 바꾸는 디버그 인수"가 없으면 B(kill)·A(refuse) 쪽에서 설정 한 값을 바꾸는 개발 인수나 `--auto-quit` 전 `save_now`를 부르는 디버그 경로를 두고 `saves/slot_1.json` 생성·갱신을 표식으로 확인한다.

### B-11 [MINOR · CONFIRMED] "사라진 계획 ID" 경고(§5.3)가 구현되지 않았고, 게이트 증거 폴더가 아직 없다

- **위치**: `tools/ci/check_required_tests.py:209`(`"removed_since_last_gate": []` 고정값), `tools/ci/extract_planned_tests.py`(직전 게이트 목록을 읽는 코드 없음), `docs/phase-reports/evidence/`(없음).
- **계약**: TEST_PLAN §5.3 "추출기는 직전 Phase 게이트 때의 목록(`docs/phase-reports/evidence/P<N>/<run_id>/planned_tests.json`)과 비교해 **사라진 ID를 경고로 보고**한다(조용한 축소 방지 — 원문 §18)", §4.3 "게이트 증거로 남길 때 … `docs/phase-reports/evidence/P<N>/<run_id>/`로 복사".
- **문제**: 필드는 늘 빈 배열이라 누군가 계획 표에서 행을 지우고 §3.0 합계를 함께 고치면(R4 통과) 요구 집합이 조용히 줄어도 아무 표시가 없다. P1은 R 게이트가 처음이라 지금 당장은 비교 대상이 없지만, P1 게이트 증거(`planned_tests.json` 포함)를 `docs/phase-reports/evidence/P1/`에 남기지 않으면 P2에서도 비교할 수 없다. 현재 실행 기록·스크린샷은 모두 git 무시 폴더(`build/ci/`·`build/evidence/P1/`)에만 있다.
- **제안**: P1 보고서 작성 때 §4.3대로 증거를 복사하고, `check_required_tests.py`가 가장 최근 `evidence/P*/…/planned_tests.json`을 읽어 차집합을 채우게 한다.

### B-12 [MAJOR · CONFIRMED] IT-SL-02의 "배율 적용" 단언은 CI에서 늘 참이다 — 저장된 UI 배율을 무시해도 통과

- **위치**: `tests/integration/save/test_save_load_flow.gd:111-115`(`expected = max(auto_scale, 1.25)`, `auto_scale`는 지금 창 크기에서 계산), `presentation/ui/ui_manager.gd:206-219`(`recompute_scale` — 수동 값 `display.ui_scale` 적용).
- **계약**: TEST_PLAN §3.7 IT-SL-02 기대 "… **언어·배율 적용**", P1-E 변형 표(PHASE1_NOTES_E "IT-SL-02 … 배율 = max(자동, 1.25)") — 변형이 "확인한다"고 적은 항목.
- **문제**: C6(headless)에서 이 suite가 도는 창은 1280×720이다(검토자 측정: `window=(1280, 720) auto=1.5 ui_scale=1.5`). 자동 배율이 이미 상한 1.5라 `max(1.5, 1.25) = 1.5` — 저장된 1.25가 적용되든 무시되든 기대값이 같다. 즉 "설정 문서의 배율이 다시 조립한 뒤 적용된다"를 이 시험은 구별하지 못한다(언어 부분만 유효).
- **증거(사본)**: `UIManager.recompute_scale`에서 수동 분기를 `target = auto_scale`(저장된 `ui_scale` 무시)로 바꿈 → `tests/integration/save/test_save_load_flow.gd` = `3 test cases | 0 failures`(IT-SL-02 PASS). 같은 suite에 `print`를 넣어 창 1280×720·자동 1.5를 확인. 모두 원복.
- **실패 시나리오**: 설정 화면(P4 화면 탭)이 생긴 뒤 UI 크기 설정이 저장은 되지만 다음 실행에 적용되지 않는 회귀(아이·보호자가 "크게"를 골랐는데 매번 기본 크기)가 IT-SL-02 녹색으로 통과한다. 1920×1080 이상 창(실제 데스크톱 기본)에서는 자동 1.0이라 차이가 바로 보인다.
- **제안**: 시험이 창 크기를 1920×1080으로 고정하거나(자동 = 1.0 → 기대 1.25), 저장 값을 자동보다 큰 값(예: 자동 1.0 환경에서 1.5)으로 골라 "적용 안 됨"과 구별되게 하고, 기대값을 상수로 적는다.

### B-13 [MINOR · CONFIRMED] gdlint·gdformat 게이트가 Phase 1에 정해지기로 했는데 결정 기록 없이 "not_enabled" PASS로 남았다

- **위치**: `tools/ci/judge_ci.py:356-357`(`C4_gdlint` 단계가 없으면 `gdlint:not_enabled`로 표기하고 T1을 막지 않음), `tools/ci/ci_pipeline.py`(C4에 gdlint 단계 자체가 없음), 저장소에 `gdlintrc` 없음.
- **계약**: TEST_PLAN §4.1 C4 "`gdlint`·`gdformat --check`(gdtoolkit **4.5.0** 고정, venv — **Phase 1에 `gdlintrc` 합의 뒤 게이트로**)", §4.2 T1 "gdlint·gdformat 종료 0(게이트로 켠 뒤)", TECH_SPIKE_REPORT §9.1 "규칙 설정(`gdlintrc`)은 Phase 1에서 정한다".
- **문제**: Phase 1 작업 메모·DOCSYNC·FIX_LIST 어디에도 gdlintrc 합의·연기 결정이 없다(`grep -rn gdlint docs/phase-reports` = 0). 판정기는 "켠 뒤"가 영원히 오지 않아도 PASS를 낸다 — 정본이 Phase 1 일로 적은 항목이 조용히 빠졌다(원문 §18 "침묵 ≠ 축소"). D-041 해당 없음 규칙(DUE_PHASE)에도 이 도구는 없다.
- **제안**: Phase 1 보고서에 "gdlint 게이트: 연기(사유·도입 Phase)" 결정을 적고 `DUE_PHASE`에 넣거나, gdlintrc를 정해 C4에 켠다.

