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
| 2. `--evidence` 최소판 + 견본 | 대기 | 3절 |
| 3. `run_windowed_gate.sh` 다른 Godot · CI 프로세스 0 | 대기 | 4절 |
| 4. 마지막 CI(`--phase 6`) | 대기 | 7절 |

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
