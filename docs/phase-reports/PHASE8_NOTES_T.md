# Phase 8 메모 — P8-T 단계 1 (CI 시간 한도 · E 게이트 Phase 8 · SD-T24) (작업자 메모, 정본 아님)

> 지시: Queen → P8-T(2026-12-22). 읽은 것: `PHASE8_STEP1_BRIEF.md` 2 · 3.3 · 4절 · `PHASE8_NOTES_S.md` 6 · 7절 · BRIEF D-163 · D-165~D-168 · TEST_PLAN 0.7.35의 3.3(SD-T24) · 4.1 · 5.6 · 6.2(181~184) · 7.1 · 7.2절 · `PHASE8_SURVEY_TESTS.md` C · G절.
> 기준 커밋 `7a18e3fb`. 새 계획 ID 없음(합계 665 불변). Core · `modules/` · TEST_PLAN은 고치지 않았다.

## 1. 한 일(P8-S 메모 6절 P8-T 줄 ①~⑧)

| # | 무엇 | 곳 |
|---|---|---|
| ① ④ | `EVIDENCE_SPEC[8]` 항목 20 · 행 5 · manifest 겹친 키 · SHA256SUMS 3줄 + 같은 폴더 manifest와 이름 · 해시 같음 · PCK 대조 키 · 노트 칸 · 가이드 제목 줄 | `tools/ci/check_required_tests.py` |
| ② ⑤ | 게이트 커밋(완전한 GATE-RUN 중 run_id 마지막) · 앞부분 대조(숫자뿐인 짧은 꼴도 낱말) · run_id 대조 · "하나 이상 맞으면 PRESENT" — P8 전부 + P7 `SCN06-3RUN` | 같은 파일 |
| ③ | `UNDECIDABLE_<항목 id>_<날짜>.md` — "됨" 아홉 항목만 · 실제 기록 먼저 · 항목 줄 끝 ` basis=record\|undecidable` · JSON `items[].basis` · `counts.undecidable` | 같은 파일 |
| ⑥ | 견본 7 + 한 곳만 틀리게 고친 경우 20 + 판정 불가 기록 11 | `tests/fixtures/ci_selftest/` · `tests/unit/tools/test_ci_tools_p8.gd` · `tools/ci/judge_ci.py`(자기 시험만 — 겹치는 견본 `base` · `remove`, `basis` 대조. 판정 규칙은 그대로) |
| ⑦ | SD-T24 + 판별력 시험 하나 | `tests/integration/save/test_platform_rename_semantics.gd` |
| ⑧ | 시간 한도 | 3절 |

`tests/unit/tools/test_judge_perf.gd`: SCN-06 기록 시험 둘에 완전한 게이트 증거를 더했다(이제 게이트 커밋이 없으면 INCOMPLETE라서). `tools/development/run_windowed_gate.sh`는 고칠 것이 없다 — W1 한도를 `TIMEOUTS`에서 읽어 적는다.

## 2. E 게이트 — Queen이 TEST_PLAN 5.6절에 옮길 것

**견본 이름**(`tests/fixtures/ci_selftest/` 아래, 새 계획 ID 아님):

| 견본 | 경우 | 기대 |
|---|---|---|
| `ev_p8_complete` | 모두 실제 기록(지난 게이트 run · 지난 커밋 스모크 기록이 함께 있음 · PCK 대조는 숫자뿐인 짧은 커밋 · MAN은 7.1절 양식) | COMPLETE · 판정 불가 0 |
| `ev_p8_undecidable` | "됨" 아홉 항목을 판정 불가 기록으로 채움 | COMPLETE · 판정 불가 9 |
| `ev_p8_partial` | 칸 · 키 · 제목 줄 · 파일 빠짐, 결과가 `통과`인 판정 불가 기록 | INCOMPLETE |
| `ev_p8_other_commit` | 더 늦은 게이트 run(다른 커밋) 하나를 더함 | INCOMPLETE — 대조 항목 17개가 `commit_match` · `run_id_match` |
| `ev_p8_undecidable_not_allowed` | "안 됨" 항목에 칸이 완전한 판정 불가 기록 | INCOMPLETE — 그 항목은 NOT_RUN(실제 기록이 있으나 칸이 빠졌으면 INCOMPLETE) |
| `ev_p8_no_gate` | 완전한 GATE-RUN 없음 | INCOMPLETE — 대조 항목 모두 `gate_commit` |
| `ev_p7_scn06_old_commit` | P7 SCN-06이 지난 커밋 기록뿐 | INCOMPLETE — `commit_match` |

`ev_p7_partial`의 기대도 바뀜: `SCN06-3RUN` 빠진 칸 = `executor` · `gate_commit`(그 견본의 게이트는 창 실행이 아니다).

**빠진 칸 이름**(5.6절이 이름을 정하지 않아 정함): `run_id_match` · `item` · `item_match` · `decision` · `version` · `known_issues` · `sha256` · `lines` · `manifest_match` · `contents` · `heading_macos` · `heading_windows` · `heading_linux`, manifest는 점 경로(`packages.windows.sha256`). `--phase 8`의 JSON에는 `gate`(`run_id` · `commit`)도 있다.

**판별력**(검사기 사본을 일부러 망가뜨리고 견본을 돌림 — 여섯 모두 잡힘): 커밋 대조 끔 2 · 판정 불가를 모든 항목에 허용 1 · 판정 불가를 `record`로 표시 1 · 숫자뿐인 커밋을 낱말로 안 셈 4 · "파일 모두 맞아야" 3 · run_id 대조 끔 1(뒤 수 = 어긋난 견본 수).

## 3. 시간 한도 — Queen이 TEST_PLAN 4.1절 단계 표에 옮길 것

| 한도 | 앞 → **새** | 가장 큰 실측(× 5) | hvvs × 5 |
|---|---|---|---|
| W1 단계 | 3,500 → **6,000 s** | 1,164.1 s hvvs(5,821) — D-163 ② | 5,820.5 |
| UX-A03 시험 | 3,000 → **3,300 s** | 644.6 s hvvs(3,223) — D-163 ② | 3,223 |
| PR 안쪽 `tests` | 15,000 → **16,000 s** | 3,035.3 s jk34(15,177) | 15,152 |
| C6 단계 · `run_tests.sh` 기본 | 15,000 → **16,000 s** | 3,063.9 s 이번 CI(15,320) — PR 안쪽과 같은 시험이라 같은 값 | 14,996 |
| PR 단계 | 16,100 → **17,100 s** | 안쪽 한도 합 120 + 60 + 300 + 300 + 16,000 + 120 + 120 = 17,020 | 15,207 |
| SCN-07 시험 | 1,800 → **2,900 s** | 557.8 s 이번 실측(2,789) | 2,782 |
| IT-SL-08 하네스(하위 프로세스) | 480 → **750 s** | 140.8 s vtkn(704) | 699 |
| IT-SL-08 시험 함수 | 540 → **810 s** | 하네스 + 60 s | 699 |

실측(s) — 앞 다섯은 주 저장소 `build/ci/`의 기록에서 읽음:

| run | C6 | PR 안쪽 | SCN-07 | IT-SL-08 |
|---|---|---|---|---|
| `20261220T083205Z-c1354b2-vtkn` | 3,022.1 | — | 557.5 | 140.8 |
| `20261221T085720Z-25394f9-9wp7` | 2,995.9 | — | 556.3 | 139.5 |
| `20261221T095348Z-100e797-jk34` | 3,001.0 | 3,035.3 | 556.4 · 556.5 | 139.4 · 140.0 |
| `20261221T122439Z-0918939-hvvs`(게이트) | 2,999.2 | 3,030.4 | 556.3 · 556.4 | 139.6 · 139.8 |
| `20261221T145338Z-94c26c8-hnq4` | 3,008.1 | — | 556.3 | 139.6 |
| P8-T 두 시험만(**부하 중** — 부하 평균 9.3 → 3.4) | — | — | 557.8 | 140.5 |
| P8-T CI(**부하 중**) | 3,063.9 | — | 557.2 | 140.3 |

- 이번 값은 다른 작업자가 같이 도는 동안 쟀다(CI 때 부하 평균 3.0 → 5.4) — 조용한 기계 표본이 아니다. PR 안쪽은 이번에 재지 않았다(`--rehearsal` 없음). 새 시험은 합쳐 약 7 s라 PR 안쪽도 3,200 s 아래로 본다(추정) — 창 게이트에서 확인.
- 도구 주석의 "최근 실행 최대 3,035.3 s"는 이번 CI 전 값이다. 3,063.9 s로도 16,000 s 안이라 값은 그대로 뒀다.
- IT-SL-08은 하네스 하위 프로세스 한도(480 s)가 함수 한도(540 s)보다 먼저 걸린다. 4.1절 표는 함수 한도만 적었지만 그것만 올리면 실제 한도가 480 s로 남아 둘을 함께 올렸다.
- 한도끼리 어긋나지 않는지(C6 = `run_tests.sh` = PR 안쪽 · PR ≥ 안쪽 합 · hvvs × 5 이상)는 `test_time_limits_follow_measurements`가 본다. 판정 규칙은 바꾸지 않았다.

## 4. SD-T24

SD-T21(세 번 저장 → 본 · bak · tmp) · SD-T22(tmp만 쓰고 멈춤 / 본 → bak 이동 직후 멈춤 → 다음 불러오기)를 `user://test/sd_t24/`의 실제 파일로 되풀이한다. 재시도 기다림도 실제다. 대역은 시계와 로그 싱크뿐. 이번 출력: `SD_T24_HOST os=macOS result=PASS`. **macOS 몫만이다** — Windows · Linux 몫은 돌린 적이 없다(판정 불가 그대로).
판별력: rename 단계에서 bak 또는 tmp를 없애면 어긋남이 나오고 표식 글이 `result=FAIL`이 되는지 두 번째 시험이 본다(그 시험은 표식 줄을 로그에 찍지 않는다).

## 5. 정한 것(N-T8)

| ID | 무엇 | 왜 |
|---|---|---|
| N-T8-1 | 파일이 없는 항목은 게이트가 없어도 `NOT_RUN` | 5.6절에 "게이트가 없으면 대조 항목은 **모두** INCOMPLETE"와 "파일 없음 → NOT_RUN"이 함께 있다. 없는 것을 "불완전"으로 올려 적지 않는 쪽 |
| N-T8-2 | SHA256SUMS도 커밋을 본다 — 같은 폴더 manifest의 커밋으로 | 표의 대조 칸은 "manifest와"뿐이지만 문단 제목은 "커밋 대조(P8 전부)". 안 보면 지난 판 폴더의 짝이 이번 판의 빠진 체크섬을 채운다(시험 있음) |
| N-T8-3 | 가이드 제목 줄은 **그 OS 이름만** 든 줄이 OS마다 하나 | "제목 줄 각각". 셋을 나열한 문서 제목 하나로 채워지면 절이 빠진 것을 못 본다 |
| N-T8-4 | 결과 칸 머리 "결과(통과 / 문제[심각도] / 해당 없음)"은 결과로 세지 않고, 대신 채워진 결과 열을 센다(P8 기록만) | 7.1절 양식에는 요약 결과 줄이 없다. 머리 글자를 세면 빈 양식도 "있음"이 된다. P7에서 정한 "고를 값 나열은 세지 않는다"와 같은 규칙 |
| N-T8-5 | 판정 불가 기록의 항목 · 결과 · 결정 ID는 칸 이름이 정확히 같은 줄만, 결과 줄이 여럿이면 모두 `판정 불가`로 시작 | 사유 글 속 "결과: 판정 불가"로 채워지지 않게 |
| N-T8-6 | GATE-RUN 폴더는 이름이 run_id 꼴인 것만(P8) | 그림 폴더가 게이트 run으로 잡히지 않게 |
| N-T8-7 | `basis=`는 `PRESENT` 줄에만. `path=`는 근거가 된 파일 | 5.6절이 두 값만 정함 |

## 6. 명세의 구멍 — 글자대로 구현했다. Queen이 정할 것

사본에서 실제로 해 본 것(① ② ③ 모두 `COMPLETE`가 나왔다):

1. **판정 불가를 실제 기록 이름으로 쓰면 통과한다.** `SMOKE_macos_<날짜>.md`의 결과에 `판정 불가`라고 쓰면 "안 됨" 항목이 `PRESENT basis=record`가 되고 `counts.undecidable`에도 안 잡힌다(결과 낱말 목록에 `판정 불가`가 있다). 제안: P8 실제 기록의 결과가 `판정 불가`로 시작하면 `result` 빠짐.
2. **FAIL 게이트도 게이트 커밋을 정한다.** GATE-RUN은 `verdict.json` 결과가 FAIL이어도, `run.json`이 `dirty: true`거나 다른 Phase여도 완전하다. 제안: P8 게이트 커밋은 `PASS` · `dirty: false` · `phase: 8`인 run에서만.
3. **다른 커밋의 기록이 비고에 게이트 커밋을 적으면 맞는 것이 된다**("그중 하나가 같으면"). 제안: 커밋 칸이 첫 칸인 줄 또는 `빌드` 줄에서만.
4. PCK 대조 `result: FAIL` · manifest `export_exit: 1` · `repack_same_hash: false`도 "있음"이다(있는지만 보는 계약 그대로). 181 행 판정은 사람이 값을 봐야 한다.
5. 릴리스 노트의 SHA-256은 하나 이상 있는지만 본다 — manifest와 다른 해시를 적어도 모른다. 제안: 세 해시가 manifest와 같은지.
6. manifest 표의 "각각"이 `pck_check` · `repack_same_hash`까지 거는지 모호하다. **패키지마다**로 읽었다(맨 위에 두면 `packages.<os>.repack_same_hash` 빠짐).

## 7. 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 8`(headless · 자물쇠 · 깨끗한 커밋 `554a041`) | run `20261221T234111Z-554a041-gjc3` — `CI_VERDICT RESULT: FAIL failed_checks=3`, 모두 예상한 것: PR1 `not_run` · R3 `not_executed=10 failed=0`(창 ID 9 + BUG-0064 창 몫) · R5 BUG-0064 창 몫(나머지 36건 ok). **R1 `required=665 missing=0`** · V6 `xml=1979 static=1979` |
| 같은 run ↔ `hnq4`(P7 끝 병합 CI) | testcase 1,970 → 1,979(새 9 · 사라진 것 0) · `SD_T24_HOST` 줄 하나 · `--phase 8`이라서 생긴 다른 차이 없음 |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=62 mismatches=0`(앞 55) |
| 관련 시험 묶음 8 파일(CI 도구 P7 · P8 · 자기 시험 · 성능 판정 · 리허설 · 게이트 증거 · SD-T24 · 저장) | 80 testcase 실패 0. 한도를 고치기 전에는 `test_time_limits_follow_measurements`가 5곳에서 실패했다(판별력) |
| `--evidence --phase 7 --repo .` | `REQUIRED_EVIDENCE RESULT: COMPLETE phase=7 items=10 present=10 incomplete=0 not_run=0` — 표준 출력이 고치기 전과 한 글자도 같다. JSON은 `spec` 글과 `100e797` 기록 둘의 빠진 칸 `commit_match`만 다름 |
| R1 · R2 · 추출기 | 종료 0 · 종료 0(`out/` 되돌림) · `total=665 r4=pass` |

- `--phase 7` CI는 돌리지 않았다: `--phase 8` 실행이 같은 시험을 모두 돌고 요구 집합이 더 넓다(P7 요구 ID 전부 + SD-T24).
- 첫 CI(`y9wd`)는 C3 뒤에 내가 멈췄다 — GATE-RUN 항목 줄이 앞선 게이트 run을 보여 주는 것을 고치려고. 증거로 쓰지 않는다.
- **돌리지 않은 것**: 창 실행(W1 · UX-A03 새 한도는 값만 바꿈) · `--rehearsal`(PR 안쪽 새 한도) · Windows · Linux.

## 8. `--evidence --phase 8` — 지금 없는 것

`REQUIRED_EVIDENCE RESULT: INCOMPLETE phase=8 items=20 present=0 incomplete=0 not_run=20`. 스무 항목 모두 파일이 아직 없다(정상).

| 항목 | 누가 · 언제 |
|---|---|
| `GATE-RUN` | 게이트 커밋이 정해진 뒤 창 게이트 `--phase 8` |
| `RELEASE-MANIFEST` · `SHA256SUMS` · `PCK-CHECK` | P8-P 도구를 게이트 커밋에서 돌린 뒤 |
| `SMOKE-MACOS` · `AUTO-P8-01-MACOS` · `AUTO-P8-02-MACOS` | 맥 스모크 · 대리 점검(P8-M) — 판정 불가 기록으로 채울 수 없다 |
| `SMOKE-WINDOWS` · `SMOKE-LINUX` · `MAN-P8-01-*` 셋 · `MAN-P8-02-*` 셋 · `MAN-P8-03` | 판정 불가 기록 아홉(D-165 · D-167 U-P8-4) — 게이트 커밋이 정해진 뒤 |
| `RELEASE-NOTES` · `INSTALL-KO` · `INSTALL-EN` | P8-D(노트의 run_id · 해시는 게이트 뒤) |
| `PHASE-REPORT` | 게이트 뒤 |

## 9. 변경 요청

| 받는 쪽 | 요청 |
|---|---|
| Queen | TEST_PLAN 4.1절 단계 표(C6 · W1 · PR 행)와 "P8 첫 CI 변경" 표를 3절 값으로, 5.6절에 2절 견본 · 칸 이름을 병합 커밋에서. 6절 1 · 2 · 3 · 5를 넣을지 결정(넣으면 검사기 몇 줄 + 견본) |
| P8-P | manifest `module_full` = `MODULE_VALIDATOR RESULT: …` 줄 그대로 · `core_version` = 판 폴더 이름 · `export_exit` · `log_errors` · `size`는 정수 · `repack_same_hash`는 참거짓 · 둘 다 패키지마다(6절 6) · SHA256SUMS는 줄 셋, 끝 줄바꿈 하나, 해시와 이름 사이 빈칸 둘 |
| P8-D | 가이드에 `macOS` · `Windows` · `Linux`가 **혼자** 든 제목 줄 하나씩(영어판도) · 노트에 `\| 판 \| 0.3.4 … \|` 꼴 줄(제목 줄의 판은 세지 않음) |
| 기록 작성자 | 커밋은 40자 전체로(숫자뿐인 짧은 꼴만 적으면 `build` 빠짐) |
