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

## Queen 결정 요청
