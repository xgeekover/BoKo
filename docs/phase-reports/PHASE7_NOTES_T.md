# Phase 7 메모 — P7-T 단계 1a (CI 도구: 창 BUG 태그 → `gdunit_wnd` · `--evidence` 최소판 · 창 게이트 "다른 Godot · CI 프로세스 0") (작업자 메모, 정본 아님)

> 지시: Queen → P7-T(2026-12-19). 읽은 것: `PHASE7_STEP1_BRIEF.md` 전부(1 · 2 · 3.1절) · `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE6_STEP1_BRIEF.md` 2절 ·
> `PHASE7_PLAN.md` · `PHASE7_NOTES_S.md` · `PHASE7_SURVEY_TESTS.md` A-3 · D(BUG-0064 행) · E-4 · E-5 · TEST_PLAN 5.6절(v0.7.29) ·
> PERFORMANCE_PLAN 7.3 · 8절 머리 · 10.2절 · TEST_PLAN 6.2절 171~174 · P7 목표 행.
> 기준 커밋 `c998796`(`git merge-base --is-ancestor c998796 HEAD` 참). 계획 ID 배정 없음(SELF 견본만 — 합계 665 불변).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `c998796`, 깨끗한 트리 |
| 1. 창 BUG 태그 → `gdunit_wnd` + 견본 | 완료 | 2절 — 견본 2(대조 PASS · 음성 FAIL R3 · R5), 옛 코드로는 대조가 FAIL · 음성 R5가 PASS(판별력 확인) |
| 2. `--evidence` 최소판 + 견본 | 완료 | 3절 — 명세 P7 항목 9 · 행 9, 견본 2(COMPLETE · INCOMPLETE), 일부러 깨뜨린 판(칸 검사 끔)을 견본이 잡음 |
| 3. `run_windowed_gate.sh` 다른 Godot · CI 프로세스 0 | 완료 | 4절 — 가짜 목록 3갈래 + 이 기계 실제(다른 작업자 벤치를 잡아 WAITING) |
| 3b. 자기 시험 새 파일 | 완료 | 5절 — `tests/unit/tools/test_ci_tools_p7.gd` 6 testcase 통과 |
| 4. 문서 검사 · 마지막 CI(`--phase 6`) | 완료 | 9절 — `mt8h` 예상한 FAIL 2(R3 창 9 · PR1) · required failed 0 · testcase 1,889 실패 0 |

## 2. 창 BUG 태그 → `gdunit_wnd` (TEST_PLAN §5.6 v0.7.29 — Q-PA7-4)

- `tools/ci/check_required_tests.py`: 태그 하나를 어느 XML에서 찾을지를 함수 `windowed()` 하나로 정한다 — 계획 ID는 지금처럼 계획의 `mode`, **계획에 없는 `BUG-*` 태그는 파일이 `tests/ui/` 아래면 `gdunit_wnd`**(상수 `WINDOWED_BUG_ROOT` — `judge_ci.py` `WINDOWED_SUITE_ROOTS`와 같은 폴더). R3(`not_executed`에 `BUG-NNNN(windowed)`) · R5(`r5_detail.bugs[]`에 `source: "gdunit_wnd"`) 둘 다 같은 함수를 쓴다. headless 폴더의 BUG 태그 · `TP-SOLVE`는 그대로 `gdunit`.
- 새 표식 줄 `r5_bugs_not_passed: BUG-NNNN(windowed), …`(R5를 못 넘은 결함 — 창 태그면 `(windowed)`). 마지막 줄 꼴은 그대로.
- **headless만 돈 실행**(작업자 · 병합 CI `run_ci.sh --phase 6` — `--windowed` 없음)에서 `수정됨` 이상인 창 BUG 태그는 **R3 `not_executed`(`(windowed)`) + R5 실패**가 된다. 창 모드 계획 ID가 R3 `not_executed`인 것과 같은 까닭(W1을 안 돌림)이라 "FAIL이 정상" 목록에 하나 더 든다 — 계약 문장("R3 · R5를 `gdunit_wnd`에서 찾는다") 그대로 엄격하게 했다(N-T-01, Q-T-1).
- 견본(`tests/fixtures/ci_selftest/`, `kind: c8_live` — 매번 지금의 C8을 돌림, `self_id` null = 새 계획 ID 아님):

| 견본 | 무엇 | 기대 | 옛 코드(`c998796`) |
|---|---|---|---|
| `c8_windowed_bug` | 창 폴더 `BUG-9001`(W1 XML 통과) + headless 폴더 `BUG-9002`(headless XML 통과), 둘 다 결함 파일 `수정됨` | PASS(R1~R5 pass) | FAIL — `not_executed: BUG-9001` · R5 FAIL |
| `c8_windowed_bug_headless_only` | 같은 소스, 창 폴더 suite가 **headless XML에만**(W1 안 돎) | FAIL R3 · R5(`BUG-9001(windowed)`) | R3는 ZQ-T03만 · **R5 PASS**(headless 결과로 대신함 — 계약 위반을 못 잡음) |

  결함 번호 9001 · 9002는 견본 전용 가짜(실제 기록부 다음 번호는 BUG-0094). 견본 결함 파일은 `.gdignore` 폴더 안이라 실제 R5 · 기록부와 섞이지 않는다.
- `test_ci_selftest.gd` `test_full_selftest_covers_every_fixture`가 견본 폴더 전체(이제 53)를 돈다 — 그 파일은 고치지 않았다(소유 밖 — 브리프 3.1 "새 파일"만). 이름 붙은 재생은 새 시험 파일(5절)이 한다.
- 실행: `python3 -I tools/ci/judge_ci.py --selftest` → `CI_SELFTEST RESULT: PASS cases=53 mismatches=0`. 옛 코드 대조는 `git show HEAD:tools/ci/check_required_tests.py`를 스크래치에 두고 같은 견본에 돌림(위 표 오른쪽 열).

## 3. `--evidence` 최소판 (TEST_PLAN §5.6 v0.7.29 — Q-PA7-6)

**명령**(CI 단계 아님 — Phase 보고서를 쓸 때 Queen이 돌림):
`python3 -I tools/ci/check_required_tests.py --evidence --phase 7 [--repo <root>] [--out <file.json>]`
(`<run_dir>`를 함께 주면 `<run_dir>/required_evidence.json`). 기존 R 게이트 호출(`<run_dir> --phase N --repo …`)은 그대로다 — 인수 해석만 위치 무관으로 바꿈.

**있는지만 본다**: 기록 파일이 있는가 · 필수 칸이 **값과 함께** 있는가. 값이 맞는지 · 판정이 옳은지는 보지 않는다(사람 · `judge_perf.py` 몫).

**표식 줄 · JSON 칸(§5.6 "P7-T가 정하고 이 절에 옮겨 적는다" — 변경 요청 6절 C-T-1)**:

| 무엇 | 꼴 |
|---|---|
| 항목 줄 | `EVIDENCE_ITEM <id> PRESENT\|INCOMPLETE\|NOT_RUN files=<n> missing=<칸,…\|-> path=<첫 파일\|-> (있음\|증거 불완전\|미실행)` |
| 행 줄 | `EVIDENCE_ROW <REQ> <가장 나쁜 항목 상태> items=<id:상태,…> (…)` |
| 마지막 줄 | `REQUIRED_EVIDENCE RESULT: COMPLETE\|INCOMPLETE\|NO_SPEC phase=<N> items=<n> present=<p> incomplete=<i> not_run=<m>` — 종료 0 = COMPLETE만 · 1 = 그 밖 · 2 = 사용법 |
| JSON | `format: boko.required_evidence` · `version 1` · `phase` · `spec` · `fields`(칸 설명) · `items[]`(`id` · `what` · `status` · `status_ko` · `files[]`(`path` · `missing`) · `missing_fields`) · `rows[]`(`row` · `status` · `items[]`) · `counts` · `result` |
| 상태 | `NOT_RUN` = 파일 없음(§5.6 "미실행") · `INCOMPLETE` = 칸 빠짐(§5.6 "증거 불완전") — **둘 다 통과로 세지 않는다** · `PRESENT` = 있음(통과가 아니다 — 판정은 사람) |
| 명세 없는 Phase | `NO_SPEC`(종료 1) — 최소판 명세는 P7만. 앞 Phase의 MAN-* · UX-H 기록 대조는 이 최소판 밖 |

**P7 항목(코드 `EVIDENCE_SPEC[7]`)**:

| 항목 | 찾는 곳 | 필수 칸 |
|---|---|---|
| `PERF-REPORT` | `docs/release/perf/<YYYY-MM-DD>_<device_id>_P7*.md`(바로 아래, 이름에 SCN-06 든 것 빼고) — 맞는 파일 **모두** | 실행자 · 일시 · 빌드(커밋) · 결과 · 기기 등급 · 원자료 SHA-256 · 판정 4값 열 |
| `PERF-DATA` | `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_P7/`(PERFORMANCE_PLAN 7.3절) | 비어 있지 않음 |
| `PT03` · `PT04` · `PT05` · `PT06` | `docs/release/perf/**/pt0N.json`, 경로에 `_P7` | `format` = `boko.pt0N_verdict`(PERFORMANCE_PLAN 8절 머리) |
| `SCN06-3RUN` | `docs/release/perf/**` 이름에 `SCN-06`(`scn06`)이 든 `.md` · `.json` | 실행자 · 일시 · 빌드(커밋) · 결과 |
| `GATE-RUN` | `docs/phase-reports/evidence/P7/<run_id>/`(save_gate_evidence.py) — 하나라도 칸이 다 있으면 됨 | `run.json` `start_utc` · `commit` · `windowed: true` + `verdict.json` `result` |
| `PHASE-REPORT` | `docs/phase-reports/PHASE7_REPORT.md` | 게이트 run_id · 결과 |

행 = TEST_PLAN §6.2 171(PT05 · SCN06 · 보고서 · 원자료) · 172(PT04 · PT06 · 보고서 · 원자료) · 173(PT05 · 보고서 · 원자료 · 게이트) · 174(보고서 · 원자료 · PT03 · PT04 · PT06) · PERF-017(PT06 · 보고서) · TEST-026(게이트 — W1 · W2 자동) · TEST-027(보고서 · 원자료 · PT03 · PT04) · PLAT-007(보고서) · `PHASE7_REPORT`(보고서 자신). 행 상태 = 그 행 항목 중 가장 나쁜 것.

**칸 찾기 규칙(줄 단위)**: 제목 줄(`#`)은 보지 않는다. 표 줄이면 칸 이름이 **첫 칸**에 있을 때 값 = 나머지 칸, 다른 칸 안이면 값 = 이름 뒤 그 칸의 첫 마디(`,` `;` `·`까지 — 「조건」 칸 안 "측정자 …" 꼴). 표가 아니면 값 = 이름 뒤 그 줄 나머지(`이름: 값` · JSON `"commit": "…"`). 값에서 `<…>` 자리 표시 · `…`를 지운 뒤 칸마다 꼴을 찾는다:

| 칸 | 이름(대소문자 무시) | 값 꼴 |
|---|---|---|
| executor | 실행자 · 측정자 · executor · operator | 글자 하나 이상 |
| datetime | 일시 · 날짜 · 측정일 · date · start_utc · started | `YYYY-MM-DD` |
| build | 커밋 · commit | 16진 7~40자(글자 a~f 하나 이상) — 「빌드」 칸 안의 Godot 판 해시는 세지 않게 `커밋` 뒤만 |
| result | 결과 · 판정 · 게이트 실행 · result · verdict · exit · 종료 코드 | 달성 · 미달 · 판정 불가 · 미측정 · 측정 완료 · 참고 · 통과 · 실패 · MET 등 코드 값 · COMPLETED · PASS · FAIL · 종료 코드 n. **고를 값 나열 줄**(`달성 / 미달 / …` · `달성/미달`)은 서식이라 세지 않는다 |
| device_class | 기기 · 등급 · class · device | RD-LOW · RD-NORMAL · RD-FLOOR · ref_dev · approx · 근사 · 기준 기기 아님 · M4 · low · normal |
| raw_sha256 | 원자료 · `data/` | 16진 64자 |
| verdict_column | (표) 머리 칸이 `판정`으로 시작 | 그 표 몸 줄 하나 이상의 그 칸이 4값 낱말로 시작(나열 줄 빼고) |
| gate_run | (아무 줄) | `YYYYMMDDTHHMMSSZ-<commit7>-<4자>` |

**실제 기록으로 본 판별력(스크래치 — 이름만 `_P7`로 바꾼 사본)**: P6 · P5 측정 기록(`2026-12-18_M4-DEV_P6_polish.md` · `2026-12-12_M4-DEV_P5_worlds.md`)은 **원자료 SHA-256만 빠짐**(둘 다 원자료 줄에 해시가 없고, 있는 64자 해시는 zip · 템플릿 것 — 맞게 잡음) · PERFORMANCE_PLAN §10.2 서식을 베끼고 안 채운 것은 **7칸 모두 빠짐** · PHASE6_REPORT는 run_id · 결과 둘 다 있음 · P6 게이트 증거 폴더는 칸 넷 모두 있음. 처음 판은 「빌드」 칸의 Godot 판 해시 · 제목 줄의 "결과(판정 불가 …)" · 서식 나열 "달성 / 미달 / …"을 칸으로 셌다 → 위 규칙으로 좁힘.

**견본**(`tests/fixtures/ci_selftest/`, `kind: evidence_live` — `judge_ci.py --selftest`가 매번 지금의 `--evidence`를 견본 `repo/`에 돌림, `self_id` null):

| 견본 | 무엇 | 기대 |
|---|---|---|
| `ev_p7_complete` | 9항목 모두 있고 칸 모두 채움(값은 가짜) | `COMPLETE` · 종료 0 · 행 9 모두 PRESENT |
| `ev_p7_partial` | 서식만 베낀 성능 보고서 · `format` 틀린 pt04 · 빈 원자료 폴더(`.keep`만) · 실행자 없는 SCN-06 기록 · `windowed: false` 게이트 증거 · pt03 · pt05 · pt06 · 보고서 없음 | `INCOMPLETE` · 종료 1 · 항목마다 상태 · 빠진 칸 정확히 · 행 상태 |

- 판별력: `ev_text_fields`가 늘 `[]`(칸 검사 끔)을 내게 바꾼 사본(스크래치)으로 돌리면 `ev_p7_partial`이 `MISMATCH`(PERF-REPORT · SCN06이 PRESENT로 나옴) — 견본이 잡는다.
- 실제 저장소(`c998796` 위): `REQUIRED_EVIDENCE RESULT: INCOMPLETE phase=7 items=9 present=0 incomplete=0 not_run=9`(P7 기록이 아직 없음 — 맞음) · `--phase 6` → `NO_SPEC`(종료 1).
- 전체 자기 검증: `CI_SELFTEST RESULT: PASS cases=55 mismatches=0`.

## 4. `run_windowed_gate.sh` — "다른 Godot · CI 프로세스 0" (조사 PA E-4 ① · PLAN 위험 R-11)

- **확인 0)** 을 다른 확인보다 **먼저** 둔다(화면 잠금 1) · 모니터 1b) · 트리 2) 앞). `--preflight`와 게이트 시작이 같은 길이라 둘 다 이 확인을 지난다.
  먼저 둔 까닭: 화면이 잠겨 있으면 1)에서 끝나 이 확인을 시험할 수 없다 — 먼저 두면 검사 자체 시험이 잠긴 화면에서도 판별한다(N-T-02).
- **무엇을 세나**: 이 스크립트 자신 · **조상**(부른 셸 · `caffeinate` · 터미널 — 명령줄에 `run_windowed_gate.sh`가 들어 있어도) · **자손**(검사하는 파이썬 · `ps`)을 뺀 프로세스 중
  ① 실행 파일 이름(`ps -A -o comm`의 마지막 조각)이 `godot*` · `boko*`(대소문자 무시 — 벤치 런처 MC-1(`run_bench.sh` `count_godot`)과 같은 꼴, 명령줄은 보지 않음 — 저장소 경로 `…/Boko/…`가 든 셸을 세지 않게, N-D13 교훈)
  ② 셸 · 파이썬 · perl이 **실행 중인 스크립트 파일** 이름이 `run_ci.sh` · `ci_pipeline.py` · `run_tests.sh` · `run_windowed_gate.sh` · `run_matrix.sh` · `run_bench.sh` · `run_scn06_repeat.sh` · `selftest_live.*`인 것(`-c` 명령 문자열 감싸개 · `grep run_ci.sh` · `less …` 같은 "글로 읽는" 프로세스는 세지 않음 — 감싸개의 자식이 걸린다).
- **결과 줄**: 없으면 `WINDOWED_GATE CHECK others=0 (… 자기 · 조상 · 자손 <n>개 뺌)` 다음 확인으로. 있으면 줄마다 `WINDOWED_GATE OTHER pid=<pid> kind=godot|ci name=<이름> cmd=<명령줄 160자>`(최대 20) 다음
  `WINDOWED_GATE RESULT: WAITING reason=other_godot godot=<g> ci=<c> pids=<…> (창 실행 대기 — …)` **종료 6**. 목록을 못 읽으면 `WAITING reason=others_unknown detail=<까닭>` 종료 6.
  (OTHER 줄의 명령줄은 화면 출력일 뿐 — 커밋하는 파일에 남지 않는다. 게이트 로그 `build/windowed_gate_last.log`는 run_ci 출력만 담고 이 줄들은 담지 않는다.)
- 종료 코드 표를 머리 주석에 적음: 0 READY/PASS · 2 사용법 · 3 화면 · 4 트리 · 5 모니터 · **6 다른 Godot · CI**.
- 시험용 환경 변수 `BOKO_PS_SNAPSHOT_JSON=<파일>`(`{"self_pid", "processes": [{"pid", "ppid", "comm", "args"}]}`) — `BOKO_DISPLAY_PROFILE_JSON`과 같은 "검사 자체 시험용" 꼴.
- 실행(손 확인, 모두 `--preflight --allow-dirty --phase 7` + 가짜 모니터 2560×1440):

| 가짜 목록 | 결과 |
|---|---|
| 자기 · 조상(caffeinate) · 자손 + 저장소 경로 든 `zsh -c … run_ci.sh` 감싸개 · `grep -n run_ci.sh` · `less ci_pipeline.py` · `git` | `CHECK others=0 (… 4개 뺌)` → 다음 확인(이때 화면 잠김 → `screen_locked` 3) |
| 위 + 다른 `godot --headless …GdUnitCmdTool` · `/bin/bash tools/ci/run_ci.sh` · 파이썬 프레임워크 `Python -I tools/ci/ci_pipeline.py` · `BoKo_bench` | `WAITING reason=other_godot godot=2 ci=2 pids=700,710,720,730` 6 |
| JSON 아님 | `WAITING reason=others_unknown detail=JSONDecodeError` 6 |
| **이 기계 실제 ps**(가짜 목록 없음) | 다른 작업자의 `run_bench.sh` · `godot … bench_runner.tscn` · `BoKo_bench`를 잡아 `WAITING reason=other_godot godot=2 ci=1` 6 — 동시에 도는 단계 1 작업자(벤치)를 실제로 잡음 |

## 5. 자기 시험 새 파일 `tests/unit/tools/test_ci_tools_p7.gd`(+ `.uid`) — 계획 표 밖(ID 태그 없음)

| 함수 | 보는 것 |
|---|---|
| `test_windowed_bug_tags_are_found_in_w1_results` | 견본 `c8_windowed_bug` PASS 재생 · `c8_windowed_bug_headless_only` 재생 `failed=[R3,R5]` · 기대 `BUG-9001(windowed)` |
| `test_evidence_minimal_fixtures` | 견본 `ev_p7_complete` COMPLETE · `ev_p7_partial` INCOMPLETE 재생 · 서식만 베낀 보고서 빠진 칸 7 |
| `test_evidence_without_spec_is_not_complete` | 실제 저장소 `--evidence --phase 6` → `NO_SPEC` 종료 1 · JSON `format` |
| `test_windowed_gate_waits_for_other_godot_and_ci` | 가짜 목록(다른 godot · run_ci.sh · ci_pipeline.py · BoKo_bench) → `other_godot godot=2 ci=2` 종료 6 · 감싸개 · 자기 · 조상은 안 셈 |
| `test_windowed_gate_counts_nothing_but_others` | 자기 · 조상 · 자손 · 글로 읽는 프로세스만 → `others=0` · 다음 확인으로(종료 0 또는 화면 잠김 3 — 둘 다 이 검사 뒤) |
| `test_windowed_gate_unreadable_process_list_waits` | 못 읽는 목록 → `others_unknown` 종료 6 |

- 실행: `tools/ci/run_tests.sh --report-dir res://build/scratch/T/gd1 --add …test_ci_tools_p7.gd --add …test_ci_selftest.gd --add …test_gate_evidence.gd`(격리 HOME) → **31 testcase 실패 0**(새 suite 6 · `test_ci_selftest` 23 — 전체 자기 검증이 견본 55를 돎 · `test_gate_evidence` 2 — C8 인수 해석을 바꿔서 함께 돌림). 화면이 잠긴 때 돌렸다(그래도 판별됨 — 4절 첫 확인).
- `.uid` = `--import`(격리 HOME)로 만듦.

## 6. 정본과 다르게 한 곳 · 내가 정한 것 (N-T)

| # | 무엇 | 까닭 |
|---|---|---|
| N-T-01 | headless만 돈 실행에서 `수정됨` 이상 창 BUG 태그 = R3 `not_executed`(`(windowed)`) **+ R5 실패**(엄격) | 계약 "R3 · R5를 `gdunit_wnd`에서 찾는다" 그대로. 창 모드 계획 ID의 R3 `not_executed`와 같은 "FAIL이 정상" — 병합 CI(`--phase 6`)를 읽는 법에 한 줄 더함(Q-T-1) |
| N-T-02 | `run_windowed_gate.sh` 확인 0)을 화면 잠금 **앞**에 둠 — TEST_PLAN 4절 창 게이트 줄(724행)의 차례 ① 잠금 ② 모니터 ③ 트리보다 앞 | 잠긴 화면에서도 검사 자체 시험이 판별(V8 — 건너뛴 시험 금지). 기능상 차이 없음(모두 즉시 끝나는 확인) |
| N-T-03 | `--evidence` P7 명세에 `GATE-RUN`(게이트 증거 — TEST-026 · 173 행) · `PHASE-REPORT`(PHASE7_REPORT — 브리프 3.1 "P7 보고서")를 더하고, 수동 체크리스트 기록은 뺌 | §5.6 v0.7.29 파일 목록에 둘은 없지만 TEST-026(W1 · W2 자동) 행이 비지 않게 · 브리프가 "P7 보고서"를 적음. 수동 체크리스트는 PHASE7_PLAN "사람 체크리스트(MAN-P7)는 없다" |
| N-T-04 | SELF 견본 4개(`c8_windowed_bug*` · `ev_p7_*`)를 `tests/fixtures/ci_selftest/`에 두고 `test_ci_selftest.gd`는 고치지 않음 | 소유 = `tests/unit/tools/**` 중 새 파일 · 견본 폴더(브리프 3.1). §5.6 "자기 검증 시험 `test_ci_selftest.gd`에 견본 경우 1 이상"은 그 파일의 `test_full_selftest_covers_every_fixture`가 견본 폴더 전체를 돌아 채움. 이름 붙은 재생은 새 파일 `test_ci_tools_p7.gd` |
| N-T-05 | `tools/ci/judge_ci.py`를 고침(견본 종류 `evidence_live`) | 브리프 3.1 "필요할 때만" — `--evidence` 견본을 판정기 자기 검증에 넣으려면 필요. 기존 판정 경로는 그대로 |
| N-T-06 | `check_required_tests.py` 인수 해석을 위치 무관으로(`--evidence` · `--out` 추가) | 기존 호출(`<run_dir> --phase N --repo …` — ci_pipeline · judge_ci · test_gate_evidence)은 그대로 — 시험으로 확인(5절) |
| N-T-07 | E 게이트 칸 찾기 규칙(3절 표)을 내가 정함 | §5.6 "출력 표식 줄 이름과 JSON 칸은 P7-T가 정한다". 서식(§10.2)을 베끼고 안 채운 보고서가 "있음"이 되지 않게 자리 표시 · 고를 값 나열을 지움 |

## 7. 변경 요청 (내 소유가 아닌 곳)

| 받는 이 | 요청 |
|---|---|
| Queen(단계 6 정본 동기화) — TEST_PLAN §5.6 | **C-T-1** §5.6 v0.7.29 문단 "출력 표식 줄 이름과 JSON 칸은 P7-T가 정하고 이 절에 옮겨 적는다"에 3절 표(표식 줄 셋 · 상태 셋 · JSON 칸 · P7 항목 9 · 칸 찾기 규칙)를 옮김. 견본 이름 `ev_p7_complete` · `ev_p7_partial` · `c8_windowed_bug` · `c8_windowed_bug_headless_only` |
| Queen — TEST_PLAN 4절 창 게이트 줄(v0.7.24 "창 모드 게이트 한 번 실행") | **C-T-2** 확인 차례에 ⓪ "다른 Godot · BoKo 실행 파일 · CI 프로세스 0(종료 6 `WAITING reason=other_godot` · `others_unknown`)"을 맨 앞에 · `--preflight` "세 확인" → "네 확인" · 시험용 `BOKO_PS_SNAPSHOT_JSON` |
| P7-L | **C-T-3** SCN-06 3회 기록(`run_scn06_repeat.sh` 출력)은 `docs/release/perf/` 아래 **이름에 `SCN-06` 또는 `scn06`**이 든 `.md` · `.json`으로, 칸 실행자 · 일시(`YYYY-MM-DD`) · 커밋 · 결과(PASS · 종료 코드)를 넣어 주세요. `judge_perf.py` 출력 `pt0N.json`은 **경로에 `_P7`**이 든 곳(원자료 보관본 `docs/release/perf/data/<날짜>_<device_id>_P7/…` 안)에, `format` = `boko.pt0N_verdict`(PERFORMANCE_PLAN 8절 그대로). 다르면 `--evidence`가 "미실행"으로 냄 — 이름을 바꾸면 메모로 알려 주면 명세(`EVIDENCE_SPEC`)를 맞춤 |
| P7-M · Queen — PERFORMANCE_PLAN §10.2 서식 | **C-T-4** 서식에 `\| 실행자 · 일시 \|` 줄이 없고 측정자가 「조건」 칸 안에 있다 → 서식대로 쓰면 일시가 빠짐. 제안: 머리 표에 `\| 실행자 · 일시 \| <역할> · <YYYY-MM-DD> … \|` 줄을 더함(P5 · P6 기록이 이미 그 꼴). 원자료 SHA-256은 **「원자료」 줄에 64자 그대로**(앞뒤 줄임 `…` 꼴은 칸으로 세지 않음) |
| Queen — 병합 검사 읽는 법(브리프 2절 CI) | **C-T-5** P7-O3가 창 시험 `BUG-0064`를 `수정됨`으로 병합한 뒤부터 headless 병합 CI(`--phase 6`)에 R3 `not_executed: BUG-0064(windowed)` · R5 FAIL(`r5_bugs_not_passed: BUG-0064(windowed)`)이 **정상**으로 더해진다. 창 게이트(`run_windowed_gate.sh`)에서만 통과로 확인 |

## 8. Queen 결정 요청

| # | 물음 | 권장 |
|---|---|---|
| Q-T-1 | N-T-01: headless만 돈 실행에서 창 BUG(`수정됨`)를 R5도 실패로 볼까(지금 · 엄격), R5는 W1 XML이 없으면 건너뛰고 R3만 알리게 할까(느슨) | 엄격 그대로(계약 문장 · 실행 안 한 회귀를 통과로 보이지 않음). 병합 검사 읽는 법에 C-T-5 한 줄 |
| Q-T-2 | N-T-02: 확인 0)을 맨 앞에 둔 것 | 그대로 |
| Q-T-3 | N-T-03: E 게이트 명세에 게이트 증거 · PHASE7_REPORT를 넣은 것(보고서를 쓰는 중에는 `PHASE-REPORT`가 늘 NOT_RUN) | 그대로 — 보고서를 다 쓴 뒤 한 번 더 돌려 COMPLETE를 확인 |

새 결함: 찾지 못함.

## 9. 실제로 돌린 검사 · 마지막 CI

| 명령 | 결과 |
|---|---|
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=55 mismatches=0`(견본 51 → 55) |
| `tools/ci/run_tests.sh … --add test_ci_tools_p7.gd --add test_ci_selftest.gd --add test_gate_evidence.gd`(격리 HOME) | 31 testcase 실패 0 · 건너뜀 0 |
| `python3 docs/_shared/review/r1/run_all.py` | 종료 0 · `checks=192 passed=192 findings=0` |
| `python3 docs/_shared/review/r2/run_all.py` | 종료 0(다시 쓴 `out/req_coverage.json` · `out/text_length.json`은 되돌림 — Queen 소유) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out …` | `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |
| **`tools/ci/run_ci.sh --phase 6`**(깨끗한 커밋 `dff843f` · dirty false) | run **`20261219T103444Z-dff843f-mt8h`** · `CI_VERDICT RESULT: FAIL failed_checks=2` = **R3 · PR1만**(예상) |

- `mt8h` 읽기(브리프 2절): ① `required_tests.json` `failed` **0** · `missing_in_source` 0 · `required` 663 · `not_executed` 9 = 창 모드 ID(ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09 — P6 게이트 전 headless CI와 같은 9) · 내 몫 계획 ID 없음 ② 그 밖 검사 PASS — C0~C7 종료 0 · V2 · V5(실패 · 오류 0) · V6(xml 1,889 = 정적 1,889) · V7 · V8(건너뜀 0) · V11 · R1 · R2 · R4 · R5(결함 25건 모두 ok — 창 BUG 태그는 아직 0) · C4_extract `total=665 r4=pass` · PR1만 `not_run`(정상) ③ testcase **1,889 = 1,883(P6 게이트 `yarq` C6) + 6(새 `test_ci_tools_p7`)** — 깨진 기존 시험 0.
- C6 2,956 s — 다른 작업자 CI · 벤치가 함께 돌던 때(4절 실제 ps에서 본 대로) — **부하 중 · 참고**, 판정 · 주장에 쓰지 않는다(MC-1).
- 이 절을 적은 뒤의 커밋은 이 메모만 바꾼다(코드 · 시험 · 견본은 `dff843f`와 같음).
