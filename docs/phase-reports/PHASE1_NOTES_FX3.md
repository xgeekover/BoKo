# Phase 1 수정 라운드 메모 — FX-3 셸·화면·다국어·로깅·CI 판정기·도구 (작업자 메모, 정본 아님)

> 지시: `PHASE1_FIX_ROUND_BRIEF.md`(§1 공통 규칙 · §2 C-4·C-5 · §3 소유), 공통 규칙 `PHASE1_WAVE1_BRIEF.md` §2~§5.
> 입력: `review/P1_REVIEW_B.md`(B-01~B-12), `PHASE1_FIX_LIST.md`(F-05·F-07~F-10). 정본 문서는 고치지 않았다 — 바꿀 문장은 끝의 "정본 변경 요청" 절.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `eab15b7`(지시 커밋 — 빨리 감기 불필요). 기준선 `tools/ci/run_ci.sh` → run `20261129T104305Z-eab15b7-94gn` **`CI_VERDICT RESULT: PASS failed_checks=0`** · V6 `xml=364 static=364` |

## 지적별 표

| 지적 | 회귀 테스트 파일:함수 | 고치기 전 실패 출력 | 고친 뒤 통과 | 고친 파일 |
|---|---|---|---|---|
| B-01 C8 회귀 없음 | `tests/unit/tools/test_ci_selftest.gd`: SELF-10 `test_missing_and_typo_test_ids_are_fail`(+ `c8_tag_removed`·`c8_typo`) · `test_required_tests_checker_runs_live_on_sample_trees`(c8_* 11건) · `test_full_selftest_covers_every_fixture` — 견본 `tests/fixtures/ci_selftest/c8_*/{repo,run,expected.json}` (`kind: c8_live`) | 옛 판정기 + R1·R3 늘 참 변이(`r1 = True`·`r3 = True`): `CI_SELFTEST RESULT: PASS cases=16 mismatches=0`(SELF 전부 녹색 — 재현) | 같은 변이를 사본(`build/scratch/FX-3/mut_b01/`)에: `CI_SELFTEST RESULT: FAIL cases=37 mismatches=8`(c8_tag_removed R1 · c8_no_xml·failed·error·skipped·not_executed·windowed_failed·windowed_headless_only R3). 원본: `PASS cases=37 mismatches=0`, suite 19/19 | `tools/ci/judge_ci.py`(`selftest_c8_live` — 견본 사본에서 얼린 required_tests.json을 지우고 **지금의** `check_required_tests.py`를 돌린 뒤 `check_r`로 판정) |
| B-02 W1 견본 없음 | `test_ci_selftest.gd`: `test_windowed_w1_verdict_fixtures` — `self_w1_pass`(대조군)·`self_w1_fail`(`<failure>`+종료 100)·`self_w1_missing`(W1 종료 0·XML 0)·`self_w1_notrun`(`windowed: true`·W1 단계 없음) | (견본이 없던 것 자체가 결함 — 옛 판정기도 4건을 맞게 판정) · 변이 "W1 늘 pass"(`check_w1`의 `bad = []`, 사본 `build/scratch/FX-3/mut_b02/`) → `CI_SELFTEST RESULT: FAIL cases=37 mismatches=3`(fail·missing·notrun) | `CI_SELFTEST … OK` 4건 | 견본 4개(self_12 대조군 기반 + 창 모드 XML·로그·`static_test_counts_wnd`) |
| B-08 (C-5) dirty 게이트 | `test_ci_selftest.gd`: `test_gate_run_requires_committed_clean_tree` — `self_g1_dirty_gate`·`self_g1_nocommit_gate`(FAIL G1) · `self_g1_dirty_plain`(PASS + 경고 G1, `must_warn`) · `self_g1_clean_gate`(PASS) | 옛 판정기: `SELFTEST self_g1_dirty_gate expected=FAIL got=PASS failed=[-] MISMATCH missing=['G1']` (nocommit도 같음) | `OK` 4건 | `judge_ci.py` `check_g1`(+ `warn` 상태·verdict `warnings`·summary 줄), `ci_pipeline.py` C0 경고 줄, `run_ci.sh` 주석 |
| B-07 ES-T12 판별력 | `tests/integration/scene/test_shell_pause.gd`: ES-T12 `test_shell_keeps_processing_while_tree_paused`(+ PauseWatch: 프레임마다 `get_tree().paused` = GameManager PAUSED 대조 · PAUSABLE 탐침의 NOTIFICATION_PAUSED/UNPAUSED마다 Main 적용 기록과 짝) · `test_pause_watch_catches_a_second_tree_pause_writer`(관찰자 판별력 — 별칭 쓰기·스스로 풀기) | 검토자 변이(test_scene `_on_pause`에 `var tree: SceneTree = get_tree(); tree.paused = true`) → 옛 ES-T12 PASS(검토 B-07 ①) | 같은 변이 → `ES-T12 FAILED … change #1 to paused=true not applied by Main (Main log []) … test_scene.gd:100 _on_pause` + 계층 검사 `R-18 paused=` (변이 원복). 원본: suite 2/2 | `tests/integration/scene/test_shell_pause.gd` |
| B-07 (C-4) R-18·R-19 | `tests/unit/tools/test_layer_rules.gd`: `test_r18_aliased_tree_and_named_pause_writes`(견본 `lc_r18_bypass` — 위반 8: 별칭 `t.paused =`·`set(&"paused")`·`set_deferred("paused")`·`call(&"set_pause")`·`Callable(tree, "set_pause")`·`tree["paused"] =`·`self.get_tree().paused =`·퍼즐 화면 스스로 풀기 / ok: main.gd의 같은 꼴·읽기·지역 변수·사전 키 0) · `test_r19_named_calls_and_stored_method_refs`(`lc_r19_bypass` — 위반 6: `call(&"save_now")`·`callv("put_draft")`·`Callable(…, "put_draft")`·저장한 참조 `.put_draft`·`.flush.call()`·`&"open_stage"` / ok: app 예외·guardian `reset_progress`·`set_value`·`_flush_audio`) · LC-T26 기대 기호 갱신(`paused=`·`set_pause`) | `R-18 bypass bad list … R-18 get_tree().paused=`(8 중 1만) · `R-19 bypass … result 'PASS'`(6 중 0) — suite 35건 중 5 실패 | suite 35/35(실제 프로젝트 위반 0 포함) · `LAYER_CHECK RESULT: PASS violations=0 files=230` | `tools/development/layer_check_core.gd`(R-18 토큰 판정 `_r18_string_hit`, R-19 호출·참조·문자열), `layer_rules.json`(`property_writes`·`setter_methods`·`set_methods`), `tests/fixtures/layer_check/{lc_r18_bypass,lc_r19_bypass,cases.json,lc_t26/expected_bad.txt}` |
| B-11 사라진 계획 ID · 증거 폴더 | `c8_removed_since_gate`(직전 게이트 증거 3개 중 가장 최근 P1/20261101…에만 있는 ZQ-T09 → 경고, 판정 PASS) · `tests/unit/tools/test_gate_evidence.gd`: `test_saves_summary_artifacts_and_next_run_warns_on_removed_ids`·`test_refuses_overwrite_non_gate_and_unclean_runs` | `SELFTEST c8_removed_since_gate expected=PASS got=PASS failed=[-] MISMATCH live-c8 removed_since_last_gate lacks ['ZQ-T09']`(필드가 늘 `[]`) · 증거 스크립트 없음 | `OK` · suite 2/2 | `tools/ci/check_required_tests.py`(`last_gate_planned` — `docs/phase-reports/evidence/P<N>/<run_id>/planned_tests.json` 중 (N, run_id) 최대와 차집합 → `removed_since_last_gate`·`last_gate_evidence`·`WARN` 줄), 새 `tools/ci/save_gate_evidence.py`, `judge_ci.py`(경고로 표시) |

## 실행 기록

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선) | run `20261129T104305Z-eab15b7-94gn` · `CI_VERDICT RESULT: PASS failed_checks=0` · 364 testcase |

## 정본과 다르게 한 곳 / 보충

- **N-FX3-01 G1의 "커밋 없음"** — C-5 문구는 "dirty가 참이면 G1 = fail"이다. 제목("커밋된 깨끗한 트리에서만 PASS")에 맞춰 `commit == nogit`(git 밖 사본)도 `--phase ≥ 1`에서 fail로 했다(selftest_live 사본은 nogit — 거기서 도는 `--phase 1` 견본 self_10a는 원래 FAIL 기대라 결과 불변). `--phase 0`은 dirty여도 `warn`(새 상태 값 — failed에 세지 않음, verdict.json `warnings`·summary.md "경고" 줄).
- **N-FX3-02 증거 폴더 파일** — 수정 라운드 지시 §3 "요약 산출물(verdict.json·summary.md·required_tests.json·run.json)만"에 **planned_tests.json을 더했다**(§5.3 "직전 게이트의 `…/planned_tests.json`과 비교"의 원본 — 없으면 B-11 경고를 낼 수 없다, 약 190 KB). TEST_PLAN §4.3이 적은 `results.xml`은 복사하지 않고 `evidence.json`에 SHA-256만(지시의 "요약 산출물만" + §4.3 "로그 전체는 크면 SHA-256만"). 복사본은 공개 저장소라 로컬 절대 경로를 `<repo>`·`<home>`으로 바꾸고, 원본 해시(`sha256_original`)를 따로 남긴다. 게이트 실행(`--phase ≥ 1`)·PASS·G1 pass만 받는다(`--allow-fail`이면 실패 기록으로). **P1 증거 복사는 하지 않았다** — 이 worktree의 실행은 다른 FX 병합 전이라 P1 게이트 증거가 아니다(Queen이 병합 뒤 `python3 -I tools/ci/save_gate_evidence.py build/ci/<run_id>`).
- **N-FX3-03 "직전 게이트"의 뜻** — 증거 폴더 전체에서 (Phase 번호, run_id) 최대인 것 하나와 비교한다(같은 Phase를 다시 게이트하면 그 Phase의 지난 증거와 비교 — 경고라 판정은 그대로).

## 정본 변경 요청

| # | 문서 · 절 | 전 | 후 |
|---|---|---|---|
| CR-1 (C-4) | ARCHITECTURE §2.4 규칙 표 R-18 행 | (요지) "트리 일시정지 쓰기 `get_tree().paused =`·`set_pause(`는 `presentation/app/main.gd`만" | "트리 일시정지 쓰기는 `presentation/app/main.gd`만 — **받는 쪽 식과 무관하게** 이름이 `paused`인 속성 대입(`<식>.paused =`, 변수에 담은 트리 포함)·`set`/`set_deferred`/`set_indexed`(`"paused"`, …)·첨자 대입 `<식>["paused"] =`·setter `set_pause`(호출·참조·이름 문자열)를 위반으로(토큰 판정, 수정 라운드 C-4). 읽기는 통과" |
| CR-2 (C-4) | ARCHITECTURE §2.4 규칙 표 R-19 행 · §4.3-2 | (요지) "presentation(app·composition·보호자 예외 밖)의 `.open_stage(`·`.save_now(`… 호출 금지" | "… 금지 메서드를 **메서드 이름 기준**으로 — `.m(` 호출, 저장한 참조 `.m`(괄호 없음), 이름 문자열·`&"m"`(`call`·`callv`·`Callable(…, "m")` 등 — 받는 쪽 식과 무관). 한계: 문자열을 조립해 만든 이름(`"save_" + "now"`)은 정적으로 못 잡는다 → 리뷰" |
| CR-3 (C-4) | TEST_PLAN §3.11 LC-T26·LC-T27 행 끝 | (없음) | "+ 수정 라운드 C-4 우회 견본(계획 표 밖 회귀 `lc_r18_bypass` 위반 8 · `lc_r19_bypass` 위반 6 — `test_layer_rules.gd`, ID 없음)" |
| CR-4 (B-07) | TEST_PLAN §3.9 ES-T12 기대 칸 | "… 트리 일시정지를 켜고 끈 주체 = GameManager 쪽 한 곳뿐(퍼즐·시험 화면의 `get_tree().paused` 쓰기 0 — 호출 기록)" | "… (… — **바깥 관찰**: 매 프레임 `get_tree().paused` = GameManager PAUSED 겹침, 트리 일시정지가 실제로 바뀐 순간(PAUSABLE 노드의 `NOTIFICATION_PAUSED`/`UNPAUSED`)마다 Main 적용 기록과 짝)" |
| CR-5 (C-5) | TEST_PLAN §4.2 판정 표(새 행) · §6.1 | (없음) | "G1 \| `--phase N`(N ≥ 1) 게이트 실행은 커밋된 깨끗한 트리(`run.json` commit ≠ nogit · dirty = false)에서만 pass — 일반 실행(`--phase 0`)은 dirty여도 경고(warn, failed에 세지 않음) \| 커밋과 다른 트리의 PASS가 게이트 증거로 남음(B-08) \| Queen D-048 C-5" |
| CR-6 (B-01·B-02·C-5) | TEST_PLAN §4.5 "기록 재생" 항목 | "… `judge_ci.py --selftest`로 판정 → 시나리오마다 기대 판정 … 일치해야 한다." | "… 일치해야 한다. **C8 견본**(`c8_*`, expected `kind: c8_live`)은 재생이 아니라 매번 지금의 `check_required_tests.py`를 견본 소스 트리·XML에 돌려 R1~R5를 판정한다(태그 삭제·오타·중복·태그 위치·XML 없음·실패·오류·건너뜀·미실행·창 모드 ID headless만·W1 실패·사라진 ID 경고). W1 견본 4개·G1 견본 4개(계획 표 밖 — `self_id: null`)" |
| CR-7 (B-11) | TEST_PLAN §4.3 "게이트 증거로 남길 때" | "`run.json`·`verdict.json`·`summary.md`·`required_tests.json`·`results.xml`을 … 복사하고" | "`python3 -I tools/ci/save_gate_evidence.py <run_dir>` — `run.json`·`verdict.json`·`summary.md`·`required_tests.json`·`planned_tests.json`(§5.3 비교 원본)을 복사하고(로컬 절대 경로 → `<repo>`·`<home>`), `results.xml`·로그는 `evidence.json`에 SHA-256만. `--phase ≥ 1`·PASS·G1 pass만(그 밖은 `--allow-fail`)" |
| CR-8 (B-11) | TEST_PLAN §5.3 마지막 항목 | "추출기는 직전 Phase 게이트 때의 목록(…)과 비교해 사라진 ID를 경고로 보고한다" | "C8(`check_required_tests.py`)이 증거 폴더에서 (Phase, run_id)가 가장 큰 `planned_tests.json`과 비교해 `removed_since_last_gate`·`last_gate_evidence`에 적고 `WARN` 줄·판정기 경고로 보고한다(판정은 바꾸지 않음)" |

## Queen 결정 요청
