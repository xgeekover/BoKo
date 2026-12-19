# Phase 7 단계 1 — P7-J 메모 (판정 도구 후속 — D-134 · D-135 · PERFORMANCE_PLAN v0.6.2) (작업자 메모, 정본 아님)

- 작업자: P7-J · 기준 커밋 `3f906874`(`git merge-base --is-ancestor 3f906874 HEAD` 참 확인 — 시작 HEAD = 기준 커밋) · 가지 = 이 worktree 가지(병합 · push 안 함 — Queen).
- 읽은 것: PERFORMANCE_PLAN v0.6.2 2.4 · 7.1(BENCH-01 · 06) · 7.2 "v0.6.2 확정 이름" · 8절 머리(입출력 · 표) · PT-02 · PT-04 · PT-05, BRIEF D-134 · D-135,
  `PHASE7_NOTES_L.md` 0 · 2 · 5절, `PHASE7_NOTES_K.md` 7절 변경 요청 6 · 7 · 9, `tools/development/summarize_bench.py`(장면 키 `puzzle:<A|B>:<run|edit>_closed`),
  `tests/performance/bench/bench_soak.gd`(스테이지 패스 줄 `boko.soak_stage_row`) · `bench_puzzle.gd`(`content_stats.card*`) · `bench_runner.gd`(settings `puzzle_layout` · `puzzle_mode`).
- 소유 = `tools/performance/judge_perf.py` · `tests/unit/tools/test_judge_perf.gd` · `tests/support/subprocess_runner.gd` · 이 메모. 새 견본 폴더는 만들지 않았다
  (견본은 시험 안에서 `user://test/judge_perf/` 임시 폴더로 만든다 — 기존 시험과 같은 꼴). 계획 ID는 새로 만들지 않았다(TEST_PLAN 665 그대로).
- 고치지 않음: `docs/_shared/**` · PERFORMANCE_PLAN · TEST_PLAN · `tests/performance/**` · `tools/development/**` · `tools/ci/**` · 제품 코드 · 결함 파일.

## 1. 바꾼 것 (지시 1 ~ 6)

| 지시 | 상태 | 어떻게 |
|---|---|---|
| 1 카드 닫힘 실행 인식(K 변경 요청 9) | 바꿈 | `card_of()` — 결과 `content_stats.card`(요청 값) > 실행 이름 종류 조각 `-BENCH-NNpuzzle<A\|B>_<run\|edit>[_closed]-rN-`(실행 폴더 이름 · `run_id`) > BENCH-01 · 퍼즐 장면인데 정보 없음 = `open`(`card_source = default` — 옛 결과 = 카드 열린 화면, §7.1 기본 open) > 없음(대리 장면 `standin` · 다른 장면). 퍼즐 실제 장면 변형 = `puzzle:<A\|B>:<run\|edit>`(settings `puzzle_layout` · `puzzle_mode`, 없으면 이름 조각), 장면 키 `scene_key` = 변형 + 닫힘이면 `_closed`(summarize_bench와 같은 꼴). pt03 · pt04 · pt06 묶음 키 끝에 `card` — 열림 · 닫힘이 다른 행. pt06 스윕(② — 열림만, D-134 Q-K-4)은 닫힘 실행을 뺀다(0.75 점 = ① 여유 열림만) |
| 2 pt04 퍼즐 = 나쁜 값(D-134) | 바꿈 | BENCH-01 판정 행을 카드마다 계산(`role = card_part`) + 그 뒤에 판정 행(`role = puzzle_worst` · `card = "worst"` · `worst_card` · `by_card{open, closed}` 두 값 모두). 기기 판정 · `scenes`는 판정 행만 셈(4장면 그대로). 나쁜 쪽 = 판정 심각도(NOT_MET > UNDECIDABLE > MET — 기준 기기 규칙 전 값 `base_verdict`) → 같으면 기준 대비 여유 min(fps ÷ 기준, low1 ÷ 기준)가 작은 쪽. 한쪽만(유효 실행 0도 빠짐) → 그 값 + `card_missing=<open\|closed>`(행 칸 · 표시 `flags` · 기기 `card_missing` · 표 "카드 빠짐"). `card_open_at_ready` ≠ 요청(열림인데 안 뜸 · 닫힘인데 떠 있음) → 판정에서 빼고 `card_mismatch_runs`(행 · 기기 · 표 "카드 다름") — **pt03 · pt06도 같은 규칙**(Queen 결정 — 6절). `reps`는 카드 설정 행도 본다(한 설정만 5회 미만이어도 `short`) |
| 3 pt05 정적 메모리(D-135) | 바꿈 | 기준 뒤 `static_mib`가 모두 0 · 없음 → L-4 `static_mib_per_h` · L-5 `static` 칸 = `{status: unavailable, verdict: UNDECIDABLE, reason: static_unavailable}`, `_combine`이 `unavailable`을 뺀다 → L-4 · L-5 = RSS · footprint(L-4는 객체 기울기도) 칸만으로. 행 칸 `static_memory`(`unavailable`\|`measured`) · `cells_undecidable[]` · 표 열 둘. 0을 값으로 쓰지 않음(0 → 없음 — 섞여 있으면 0이 아닌 표본만). 전에는 이유 `static_unsupported`로 행 전체가 UNDECIDABLE이었다(그 기존 시험 단정을 D-135대로 MET으로 고침). 20바퀴 · 2 h 미만 L-4 = 참고(`reference_*`) — **이미 됨**(L N-L03), 시험만 더함 |
| 4 판정 줄 꼴(8절 머리 v0.6.2) | 일부 바꿈 | pt03 · pt04 · pt06은 **이미 됨**(등급마다 한 줄 · low 마지막 · normal 줄). pt05는 normal 줄이 없었다 → `NO_DATA device=normal … id=-`를 더하고 순서 = 그 밖 등급 → normal → low. 새 pt02도 같은 꼴 |
| 5 pt02(D-135 ④) | 새로 | `judge_perf.py pt02 <결과 폴더…> [--out]` — 아래 1.1 |
| 6 `remove_tree`(K 변경 요청 6) | 바꿈 | `DirAccess.open(dir)` + `include_hidden = true` · `get_files()` · `get_directories()`, 링크는 따라가지 않고 링크만 지움(`is_link` — `test_p5_f2_symlink_gate.gd`와 같은 꼴, 링크 너머 폴더를 비우지 않게) |

### 1.1 pt02 판정

- 입력: 결과 폴더(재귀) 안 BENCH-06 스테이지 패스 실행 — `soak_stage_pass.jsonl`(줄 `boko.soak_stage_row`: `i` · `kind` · `world` · `stage` · `node_count` · `orphan_nodes` · `stable` …) 먼저, 결과 `soak.stage_pass[]`로 채움(`i` 차례). **결과 JSON이 없는 폴더도 읽는다**(크래시 — 기기는 세션 `device.json`). `find_runs`가 `soak_stage_pass.jsonl`도 찾게 했다(pt03 · pt04 · pt05 · pt06은 여전히 이 실행을 뺀다 — `bench = BENCH-06/stages`).
- 월드마다: 기준 = 첫 `hub_after_stage`(허브 **두 번째 진입**) `node_count`. 첫 진입(`hub_first`)은 참고 값(`hub_first_nodes` · `first_to_baseline_delta`). 그 뒤 진입 > 기준 → `increased`(NOT_MET), < 기준 → `decreased` 표시 + 값(`[{stage, nodes, delta}]` — 무엇이 사라졌는지는 측정 보고서 몫), 모든 줄(월드맵 줄 포함) `orphan_nodes` = 0(아니면 NOT_MET `orphans`). 허브 재진입이 없는 월드 = UNDECIDABLE `baseline_missing`.
- 실행: 어김 → NOT_MET(패스가 덜 끝나도 — 확정 어김) · 결과 COMPLETED가 아니거나 `map_end` 줄이 없음 → UNDECIDABLE `pass_incomplete` · 표시 `decreased` · `unstable_checkpoints=<n>`(`stable` false 줄).
- 기기: 정확 기준이라 **기기와 무관**(N-J03) — 자료가 있는 기기 행은 등급과 상관없이 MET · NOT_MET. 기기 행 = 실행 중 나쁜 값. 자료 없는 등급(normal · low) = NO_DATA 줄.
- **게이트 값(Queen 결정 — 6절)**: `overall` = 자료가 있는 기기 행 가운데 가장 나쁜 값(NO_DATA 행은 뺀다) + 표준 출력 `PT02_OVERALL: <값> devices=<자료 있는 등급 목록|->` — 마지막 줄(device=low) **바로 앞**(마지막 줄 규칙은 그대로).
- 출력: `pt02.json`(`format` = `boko.pt02_verdict` · `overall{verdict, devices, rule}` · `rows[]`(실행 — `world_rows[]`) · `devices[]` · `exact_device_independent: true`) · `pt02.md` · `PT02_RESULT: <값> device=<class> worlds=<n> increased=<k> decreased=<m> id=<device_id>`(k · m = 그런 진입이 있는 **월드 수**, 진입 수는 JSON `increased_entries` · `decreased_entries`). `--budgets`는 받되 읽지 않는다(시간 예산은 pt01).

## 2. 정한 것 (N-J)

- **N-J01 카드 정보 없는 BENCH-01 = 열림**: 옛 결과(P3 ~ P6)와 카드 인수 전 시험 견본은 카드 열린 화면(§7.1 "기본 open — Phase 3~6 기록과 이어진다"). 그래서 D-134 판정에서는 `card_missing=closed`가 붙는다(판정 값은 그대로). 대리 장면(`standin`)은 카드가 없다(None).
- **N-J02 카드 상태 다름 제외**: 처음엔 지시대로 pt04만 뺐다 → **Queen 결정으로 pt03 · pt06도 뺀다**(6절). (닫힘 요청인데 안 닫힌 실행은 벤치가 ABORTED로 끝내서 원래 빠진다 — `bench_puzzle.gd` `new block card did not close`. 남는 경우 = 열림 요청인데 카드가 안 뜬 실행.)
- **N-J03 pt02 기기 규칙**: §8 머리 "달성 · 미달은 기준 기기 행만"을 그대로 걸면 M4 스테이지 패스(정본 PT-02 절차 "M4(P7-M)에서 1회")가 늘 REFERENCE_ONLY가 되어 PT-02를 판정할 길이 없다. PT-02 정확 기준(노드 수 · orphan)은 기기와 무관(P7-L N-L07 · PT-01 정확 기준 · PT-05 OS 몫 예외와 같은 꼴) → 자료가 있는 기기 행은 MET · NOT_MET. 그 대신 **마지막 줄(device=low)은 RD-LOW가 패스를 돌지 않으면 NO_DATA** → Queen 결정: 이 규칙을 받고, 게이트는 `PT02_OVERALL` 줄(자료가 있는 행 가운데 가장 나쁜 값)을 읽는다(6절).
- **N-J04 자료 없는 등급 줄 값**: pt03 · pt04 normal = UNDECIDABLE `no_reference_device`(D-128 — 이미 그렇게 돌던 것) · pt06 normal = NO_DATA `no_reference_device`(보고형 값 셋) · pt05 · pt02 normal = **NO_DATA**(§8 머리 "자료가 없는 등급도 줄을 낸다(NO_DATA)" — 두 명령은 기기 등급 규칙의 예외라 "계획된 판정 불가" 행이 아니다). low = 모두 NO_DATA.
- **N-J05 pt04 퍼즐 판정 행 자리**: 카드 설정 행 바로 뒤. JSON `rows[]`에 셋(열림 · 닫힘 · 나쁜 쪽)이 다 있고 `role`로 가른다 — 표를 읽는 쪽은 `role != "card_part"`가 판정 행.
- **N-J06 `remove_tree` 링크**: 숨은 것까지 지우게 되면서 링크를 따라가면 시험 폴더 밖을 지울 수 있다 → 링크는 링크만 지운다(전에는 `get_directories_at`가 디렉터리 링크를 따라 들어갔다).

## 3. 변경 요청 (소유 밖 — 적기만)

상태(Queen 검증 뒤): 1 · 2 · 3 = **결정됨**(6절 — 1은 정본 8절 · PT-02 칸 · E 게이트 행을 Queen이 고침, 3은 판정 도구에 반영), 4 · 5 = 칸 이름은 6.2절 표(Queen이 정본에 옮김).

1. **PERFORMANCE_PLAN §8 머리 표 · PT-02 칸 + `tools/ci/check_required_tests.py` E 게이트**(무엇) `pt02` 행(입력 = `soak` 계획 스테이지 패스 · 판정식 = 두 번째 진입 기준 · 마지막 줄 꼴 `PT02_RESULT: <값> device=<class> worlds=<n> increased=<k> decreased=<m>`)과 "PT-02 정확 기준은 기기와 무관 — 자료가 있는 기기 행이 판정"(N-J03) 예외 문장, E 게이트 항목 `PT02`(`pt02.json` · `boko.pt02_verdict`). (왜) 스테이지 패스는 M4 1회 계획이라 마지막 줄(low)은 보통 NO_DATA다 — 게이트가 low 줄을 읽으면 PT-02가 늘 판정 불가. (제안) PT-02는 "MET · NOT_MET 줄이 하나라도 있으면 그 줄" 또는 "device=ref_dev 줄"을 읽는다고 정본에 적는다.
2. **PERFORMANCE_PLAN §8 머리 "판정 줄 꼴"**(무엇) 자료 없는 등급 줄 값(N-J04 — pt03 · pt04 normal = UNDECIDABLE no_reference_device, pt05 · pt06 · pt02 = NO_DATA)을 한 문장으로. (왜) "NO_DATA 줄"과 "normal = UNDECIDABLE no_reference_device"가 두 군데에 따로 있다.
3. **PERFORMANCE_PLAN PT-04 · §7.2 ④**(무엇) `card_open_at_ready`가 요청과 다른 실행을 pt03 · pt06에서도 뺄지(N-J02). (왜) 지시는 pt04만. 열림 요청인데 카드가 안 뜬 실행이 pt06 프로파일 · pt03 메모리 "카드 열림" 행에 남는다.
4. **PERFORMANCE_PLAN PT-04 · §8 머리 표 pt04 행**(무엇) 판정 JSON 칸 이름 `role`(`card_part` · `puzzle_worst`) · `worst_card` · `by_card` · `card_missing` · `card_mismatch_runs`와 표 꼴(카드 열 — 열림 · 닫힘 · 나쁜 쪽)을 적는다. 반복 수는 카드마다 5 + 3(`reps=short`가 한 설정만 모자라도 섬 — 1절 지시 2).
5. **PERFORMANCE_PLAN PT-05 · §8 머리 표 pt05 행**(무엇) 칸 이름 `static_memory` · `cells_undecidable[]`(`{cell, verdict: UNDECIDABLE, reason: static_unavailable}`)과 "옛 이유 `static_unsupported`(행 전체 판정 불가)는 쓰지 않는다".

## 4. 실행한 명령 · 결과 (경로는 저장소 기준 · 격리 HOME `build/scratch/J/home`)

| 무엇 | 명령(요지) | 결과 |
|---|---|---|
| 가져오기 | `tools/ci/to 1800 tools/ci/g --headless --path . --import` | 종료 0 |
| 판정 도구 시험 | `tools/ci/run_tests.sh --add res://tests/unit/tools/test_judge_perf.gd` | **19/19 통과**(기존 12 + 새 7: 카드 나쁜 쪽 · 카드 다름 제외 · pt03 · pt06 카드 행 + 스윕 · pt05 정적 칸 + 짧은 기울기 참고 · 판정 줄 꼴 · pt02 · `remove_tree` 숨은 것 · 링크). 기존 pt05 정적 0 단정 1곳은 D-135대로 UNDECIDABLE → MET으로 고침 |
| `remove_tree`를 쓰는 시험 | `tools/ci/run_tests.sh --add res://tests/unit/tools` | 202 testcase · 실패 0 · 오류 0(통합 · 성능 쪽 사용처는 끝 CI C6에서) |
| 돌연변이 점검 | 판정 도구 5곳 + `remove_tree` 1곳을 고장 낸 뒤 같은 시험 → 되돌림 | pt04 카드 섞기 · 스윕에 닫힘 섞기 · 정적 0을 다시 판정 불가로 · pt02 기준 = 첫 진입 · 카드 다름을 빼지 않기 · `include_hidden = false` → 새 시험 7개(+ 기존 pt05 1개) 모두 FAILED. 되돌린 뒤 통과 |
| 실제 기록 확인 | `judge_perf.py pt02 ~ pt06 docs/release/perf/data/…P3 · P5 · P6` | Traceback 없음 · 모두 NO_DATA — 커밋된 기록은 줄인 표(`runs_reduced.json`)뿐이라 `boko.perf_result` 원자료가 없다(카드 · 스테이지 패스 실제 자료로 돌려 본 것은 **없음** — 시험 견본뿐) |

## 5. 끝 점검 (커밋된 깨끗한 트리 `550979b` — 그 뒤 커밋은 이 메모뿐)

| 무엇 | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 7` | run_id `20261219T144947Z-550979b-jx57` · `CI_VERDICT RESULT: FAIL failed_checks=2` = **PR1 `not_run` · R3 창 9개 `not_executed`**(ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01 · SCN-02 · SCN-03 · UX-A03 · UX-A09 — 예상한 FAIL) · G1 pass(dirty=False) · required 664 · failed 0 · missing_in_source 0 · testcase **1,915 · 실패 0**(P7-K 끝 1,908 + 이 일 7) · C6 3,049.6 s(다른 작업자 부하 — 참고) |
| R1 · R2 · 추출 | R1 종료 0(`R1 ALL PASS` · checks 192 · findings 0) · R2 종료 0(출력 폴더는 `git checkout`으로 되돌림) · `extract_planned_tests.py --repo . --out <임시>` → `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |

## 6. Queen 결정 반영 (검증 뒤 — 판정 도구 · 시험만, CI 전체는 다시 돌리지 않음 — Queen 지시)

### 6.1 바꾼 것

| 결정 | 어떻게 |
|---|---|
| 1 PT-02 게이트 값 | `judge_pt02` → `overall = {verdict, devices, rule}` — 자료가 있는 기기 행(NO_DATA 뺌) 가운데 가장 나쁜 값(NOT_MET > UNDECIDABLE > MET), `devices` = 그 행들의 등급(행 차례 · 겹침 없음). 표준 출력 `PT02_OVERALL: <값> devices=<등급,…|->`를 마지막 줄(device=low) 바로 앞에 넣는다. `pt02.md` 머리에 "전체(게이트 값)" 줄 |
| 2 자료 없는 등급 값 | 받음 — 바꿀 것 없음(N-J04 그대로) |
| 3 카드 상태 다름 = pt03 · pt06도 뺌 | pt03: 묶기 전에 `card_state_ok is False` 실행을 빼고 행 `card_mismatch_runs` · 기기 `card_mismatch_runs`(유효 실행이 없는 설정 몫도 셈). pt06: 같은 실행을 표 · 스윕 모두에서 빼고(`mine`), 행 · 기기 `card_mismatch_runs`. 표 열 "카드 다름(뺀 실행)" |

### 6.2 새 JSON 칸 이름 (Queen이 정본 PERFORMANCE_PLAN §8 · PT-02 · PT-04 · PT-05에 옮길 표)

| 명령 | 자리 | 칸 | 뜻 |
|---|---|---|---|
| pt03 · pt04 · pt06 | `rows[]` | `card` | `open` · `closed` · 없음(카드 없는 장면) — pt04 나쁜 쪽 행은 `"worst"` |
| pt03 · pt04 · pt06 | `rows[]` | `scene_key` | 변형 + 닫힘이면 `_closed`(예 `puzzle:A:run` · `puzzle:A:run_closed`) — 퍼즐 실제 장면 `variant` = `puzzle:<A\|B>:<run\|edit>` |
| pt03 · pt04 · pt06 | `rows[]` · `devices[]` | `card_mismatch_runs` | `card_open_at_ready`가 요청과 달라 뺀 실행 수 |
| pt04 | `rows[]` | `role` | `row`(그 밖) · `card_part`(BENCH-01 판정 행 — 카드 설정 하나) · `puzzle_worst`(BENCH-01 판정 칸 — 나쁜 쪽) |
| pt04 | `rows[]`(`puzzle_worst`) | `worst_card` · `by_card{open, closed}` · `card_missing` | 나쁜 쪽 카드 · 두 설정 값(`verdict` · `base_verdict` · `reason` · `flags` · `runs` · `invalid_runs` · `card_mismatch_runs` · `fps_avg` · `fps_min` · `fps_max` · `low1_fps` · `low1_min` · `fps_spread_pct` · `rss_spread_pct` · `reference_0_98`) · 빠진 설정(`open` · `closed` · `both` · null) |
| pt04 | `rows[]` | `base_verdict` | 기준 기기 규칙(REFERENCE_ONLY)을 걸기 전 값 — 나쁜 쪽 고르기에 씀 |
| pt04 | `rows[]` · `devices[]` | `flags` 안 `card_missing=<open\|closed>` | 표시(판정 값은 그대로) |
| pt04 | `devices[]` | `card_missing[]` | `"<장면> <변형>: <빠진 설정>"` 목록 |
| pt05 | `rows[]` | `static_memory` | `measured` · `unavailable` · `unknown` |
| pt05 | `rows[]` | `cells_undecidable[]` | `{cell: "L-4 static_mib_per_h" \| "L-5 static", verdict: "UNDECIDABLE", reason: "static_unavailable"}` |
| pt05 | `criteria.L-4.parts.static_mib_per_h` · `criteria.L-5.parts.static` | `status: unavailable` · `verdict` · `reason` · `note` | 정적 칸(묶음 판정에서 뺌) — 옛 이유 `static_unsupported`는 쓰지 않는다 |
| pt02 | 최상위 | `format` = `boko.pt02_verdict` · `overall{verdict, devices, rule}` · `exact_device_independent` | 게이트 값 · 자료 있는 등급 · 규칙 문장 |
| pt02 | `rows[]`(실행) | `status` · `complete` · `verdict` · `reason`(`increased` · `orphans` · `pass_incomplete` · `no_hub_rows` · `baseline_missing` · `nodes_missing`) · `flags`(`decreased` · `unstable_checkpoints=<n>`) · `worlds` · `increased` · `decreased` · `increased_entries` · `decreased_entries` · `hub_visits` · `rows` · `orphans_map[]` · `world_rows[]` · `evidence[]` | 스테이지 패스 실행 하나 |
| pt02 | `world_rows[]` | `world` · `hub_first_nodes` · `first_to_baseline_delta` · `baseline_nodes` · `baseline_stage` · `visits` · `max_nodes` · `min_nodes` · `increased[{stage, nodes, delta}]` · `decreased[{stage, nodes, delta}]` · `orphans[{kind, world, stage, orphans}]` · `verdict` · `reason` · `flags` | 월드 하나 |
| pt02 | `devices[]` | `verdict` · `reason` · `flags` · `worlds` · `increased` · `decreased` · `passes` · `evidence[]` | 기기 행(실행 중 나쁜 값 · 월드 수) |
| pt02 | 표준 출력 | `PT02_RESULT: <값> device=<class> worlds=<n> increased=<k> decreased=<m> id=<device_id>` · `PT02_OVERALL: <값> devices=<등급,…\|->` | OVERALL은 마지막 줄(device=low) 바로 앞 |

### 6.3 확인

| 무엇 | 결과 |
|---|---|
| 판정 도구 시험 `test_judge_perf.gd` | **20/20 통과**(새 `test_pt03_pt06_card_mismatch_runs_are_excluded` + pt02 · 판정 줄 시험에 OVERALL 단정 — 섞인 경우 M4 NOT_MET + RD-LOW MET → `PT02_OVERALL: NOT_MET devices=ref_dev,low` · 마지막 줄 `device=low` MET) |
| 돌연변이 점검 | pt03 카드 다름 안 뺌 · pt06 카드 다름 안 뺌 · overall = 마지막 행 값 → 해당 시험 2개 FAILED, 되돌린 뒤 통과 |
| `tests/unit/tools` | **203 testcase · 실패 0 · 오류 0**(202 + 새 시험 1) |
| R1 · R2 · 추출 | R1 종료 0(`R1 ALL PASS`) · R2 종료 0(출력 폴더 `git checkout`으로 되돌림) · `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |

