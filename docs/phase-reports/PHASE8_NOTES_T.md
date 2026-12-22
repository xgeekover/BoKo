# Phase 8 메모 — P8-T 단계 1 (CI 시간 한도 · E 게이트 Phase 8 · SD-T24) (작업자 메모, 정본 아님)

> 지시: Queen → P8-T(2026-12-22). 읽은 것: `PHASE8_STEP1_BRIEF.md` 2 · 3.3 · 4절 · `PHASE8_NOTES_S.md` 6 · 7절 · BRIEF D-163 · D-165~D-168 · TEST_PLAN 0.7.35의 3.3(SD-T24) · 4.1 · 5.6 · 6.2(181~184) · 7.1 · 7.2절 · `PHASE8_SURVEY_TESTS.md` C · G절.
> 기준 커밋 `7a18e3fb`. 새 계획 ID 없음(합계 665 불변). Core · `modules/` · TEST_PLAN은 고치지 않았다.

## 1. 한 일(P8-S 메모 6절 P8-T 줄 ①~⑧)

| # | 무엇 | 곳 |
|---|---|---|
| ① ④ | `EVIDENCE_SPEC[8]` 항목 20 · 행 5 · manifest 겹친 키 · SHA256SUMS 3줄 + 같은 폴더 manifest와 이름 · 해시 같음 · PCK 대조 키 · 노트 칸 · 가이드 제목 줄 | `tools/ci/check_required_tests.py` |
| ② ⑤ | 게이트 커밋(PASS · 깨끗한 트리 · 그 Phase · 창 run 중 run_id 마지막 — 6절) · 앞부분 대조(숫자뿐인 짧은 꼴도 낱말) · run_id 대조 · "하나 이상 맞으면 PRESENT" — P8 전부 + P7 `SCN06-3RUN` | 같은 파일 |
| ③ | `UNDECIDABLE_<항목 id>_<날짜>.md` — "됨" 아홉 항목만 · 실제 기록 먼저 · 항목 줄 끝 ` basis=record\|undecidable` · JSON `items[].basis` · `counts.undecidable` | 같은 파일 |
| ⑥ | 견본 14 + 한 곳만 틀리게 고친 경우 29 + 판정 불가 기록 11 + 망가뜨린 검사기 15 | `tests/fixtures/ci_selftest/` · `tests/unit/tools/test_ci_tools_p8.gd` · `tools/ci/judge_ci.py`(자기 시험만 — 겹치는 견본 `base` · `remove`, `basis` 대조. 판정 규칙은 그대로) |
| ⑦ | SD-T24 + 판별력 시험 하나 | `tests/integration/save/test_platform_rename_semantics.gd` |
| ⑧ | 시간 한도 | 3절 |

`tests/unit/tools/test_judge_perf.gd`: SCN-06 기록 시험 둘에 게이트 증거(PASS · dirty false)를 더했다(이제 게이트 커밋이 없으면 INCOMPLETE라서). `tools/development/run_windowed_gate.sh`는 고칠 것이 없다 — W1 한도를 `TIMEOUTS`에서 읽어 적는다.

## 2. E 게이트

**견본**(`tests/fixtures/ci_selftest/` 아래, 새 계획 ID 아님):

| 견본 | 경우 | 기대 |
|---|---|---|
| `ev_p8_complete` | 모두 실제 기록(지난 게이트 run · 지난 커밋 스모크 기록이 함께 있음 · PCK 대조는 숫자뿐인 짧은 커밋 · MAN은 7.1절 양식 · 노트 해시는 P8-D 초안과 같은 줄 꼴) | COMPLETE · 판정 불가 0 |
| `ev_p8_undecidable` | "됨" 아홉 항목을 판정 불가 기록으로 채움 | COMPLETE · 판정 불가 9 |
| `ev_p8_partial` | 칸 · 키 · 제목 줄 · 파일 빠짐, 결과가 `통과`인 판정 불가 기록 | INCOMPLETE |
| `ev_p8_other_commit` | 더 늦은 게이트 run(다른 커밋) 하나를 더함 | INCOMPLETE — 대조 항목 17개가 `commit_match` · `run_id_match` |
| `ev_p8_undecidable_not_allowed` | "안 됨" 항목에 칸이 완전한 판정 불가 기록 | INCOMPLETE — 그 항목은 NOT_RUN(실제 기록이 있으나 칸이 빠졌으면 INCOMPLETE) |
| `ev_p8_no_gate` | 게이트 run 없음(`run.json` 없음) | INCOMPLETE — 대조 항목 모두 `gate_commit` |
| `ev_p7_scn06_old_commit` | P7 SCN-06이 지난 커밋 기록뿐 | INCOMPLETE — `commit_match` |
| `ev_p8_record_undecidable`(구멍 1) | 실제 기록 이름의 스모크 셋이 결과 `판정 불가` | macOS · Linux INCOMPLETE(`result_undecidable`) · Windows는 판정 불가 기록이 따로 있어 `basis=undecidable` |
| `ev_p8_failed_record`(구멍 1) | 스모크 · PCK 대조가 FAIL | COMPLETE이지만 두 줄에 `outcome=FAIL` |
| `ev_p8_gate_failed`(구멍 2) | 칸이 완전한 게이트 run이 모두 FAIL | INCOMPLETE — GATE-RUN `verdict_fail` · 대조 항목 모두 `gate_commit` |
| `ev_p8_commit_in_remark`(구멍 3) | 게이트 커밋을 비고에만 · 커밋 칸에 두 커밋 · 커밋 칸 없음 | INCOMPLETE — `commit_match` 둘 · `build` 하나 |
| `ev_p8_notes_wrong_hash`(구멍 4) | 노트의 Linux 해시 한 자 다름 | INCOMPLETE — `manifest_match` |
| `ev_p8_run_id_in_history`(구멍 5) | 노트는 게이트 run_id를 회차 기록에만 적음 · 보고서는 게이트 실행 칸 둘이 서로 다른 run | INCOMPLETE — 노트 `gate_run` · 보고서 `run_id_match` |
| `ev_p8_manifest_failed`(구멍 6) | manifest의 Linux 내보내기 종료 1 · 로그 오류 3 · macOS 다시 묶기 해시 다름 | COMPLETE이지만 `outcome=FAIL repack_same_hash=windows:true,linux:true,macos:false` |

`ev_p7_partial`의 기대도 바뀜: `SCN06-3RUN` 빠진 칸 = `executor` · `gate_commit`(그 견본의 게이트는 창 실행이 아니다).

**판별력**: `test_broken_checkers_are_caught_by_fixtures`가 검사기 사본에서 규칙 하나를 빼고 그 견본을 돌려 자기 시험이 실패하는지 매번 본다 — 구멍 1 둘(판정 불가를 기록으로 셈 · 결말 숨김) · 2 하나 · 3 둘(아무 줄에서나 커밋을 읽음 · 하나만 맞아도 됨) · 4 하나 · 5 셋(아무 줄에서나 run_id를 읽음 · 그 칸 뒤쪽의 run_id도 셈 · 칸 하나만 맞아도 됨) · 6 둘(manifest 결말 무시 · 다시 묶기 값 숨김), 앞의 규칙 넷(커밋 대조 · "됨" 항목 제한 · basis · run_id 대조). 열다섯 가지 모두 잡힌다. 한 곳만 틀리게 고친 견본 29 · 판정 불가 기록 11 · 결과 글 23 · manifest 결말 7가지도 함께 본다.

## 3. 시간 한도(Queen 확인 끝 — TEST_PLAN에 붙일 글은 10절)

**C6 · PR 안쪽을 17,000으로 둔 까닭**: 실측 × 5는 15,320이라 처음에는 16,000을 냈다. 그런데 Core 0.3.5(단계 1.5) 작업자 셋이 지금 시험을 더하고 있어 16,000이면 곧 다시 한도 끝에 걸린다. 그래서 Queen이 17,000으로 정했다(실측 3,400 s까지 규칙 안). PR 단계는 안쪽 합을 따라간다.

| 한도 | 앞 → **새** | 가장 큰 실측(× 5) | hvvs × 5 |
|---|---|---|---|
| W1 단계 | 3,500 → **6,000 s** | 1,164.1 s hvvs(5,821) — D-163 ② | 5,820.5 |
| UX-A03 시험 | 3,000 → **3,300 s** | 644.6 s hvvs(3,223) — D-163 ② | 3,223 |
| PR 안쪽 `tests` | 15,000 → **17,000 s** | 3,035.3 s jk34(15,177) | 15,152 |
| C6 단계 · `run_tests.sh` 기본 | 15,000 → **17,000 s** | 3,063.9 s 이번 CI(15,320) — PR 안쪽과 같은 시험이라 같은 값 | 14,996 |
| PR 단계 | 16,100 → **18,100 s** | 안쪽 한도 합 120 + 60 + 300 + 300 + 17,000 + 120 + 120 = 18,020 | 15,207 |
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
| N-T8-4 | 결과 칸 머리 "결과(통과 / 문제[심각도] / 해당 없음)"은 결과로 세지 않고, 결과 줄이 없으면 결과 열을 센다(P8 기록만 — 한 칸이라도 비면 `result` 빠짐) | 7.1절 양식에는 요약 결과 줄이 없다. 머리 글자를 세면 빈 양식도 "있음"이 된다. P7에서 정한 "고를 값 나열은 세지 않는다"와 같은 규칙 |
| N-T8-5 | 판정 불가 기록의 항목 · 결과 · 결정 ID는 칸 이름이 정확히 같은 줄만, 결과 줄이 여럿이면 모두 `판정 불가`로 시작 | 사유 글 속 "결과: 판정 불가"로 채워지지 않게 |
| N-T8-6 | GATE-RUN 폴더는 이름이 run_id 꼴인 것만(P8) | 그림 폴더가 게이트 run으로 잡히지 않게 |
| N-T8-7 | `basis=` · `outcome=`은 `PRESENT` 줄에만. `path=`는 근거가 된 파일 | 5.6절이 두 값만 정함 |

## 6. 명세의 구멍 — Queen 결정으로 막음

첫 보고 때 사본에서 `COMPLETE`가 나오던 것들이다.

| # | 구멍 | 지금 규칙 |
|---|---|---|
| 1 | `SMOKE_macos_<날짜>.md`의 결과에 `판정 불가`라고 쓰면 "안 됨" 항목이 통과 | 결과가 `판정 불가`인 실제 기록은 세지 않는다(`result_undecidable`). 결과는 실제 결말이어야 하고 항목 줄에 `outcome=PASS\|PROBLEM\|FAIL`로 보인다 |
| 2 | FAIL · `dirty: true` · 다른 Phase의 run도 게이트 커밋을 정함 | PASS · `dirty: false` · 그 Phase(P7 명세는 7) · 창 · 40자인 run만. 그런 run이 없으면 GATE-RUN이 까닭을 말한다(`verdict_fail` · `dirty` · `phase` · `commit_40`) |
| 3 | 비고에 게이트 커밋을 적은 다른 커밋의 기록이 맞음 | 그 기록의 커밋 칸(JSON `commit` 키)만 읽고, 그 칸의 커밋이 모두 맞아야 한다 |
| 4 | 노트의 해시가 manifest와 달라도 모름 | 노트의 SHA-256은 모두 그 패키지의 manifest 값과 같고 셋 다 있어야 한다 |
| 5 | 노트 · Phase 보고서의 게이트 run_id를 아무 줄에서나 찾음 | 그것을 이름으로 적은 칸(`게이트 실행` · `Phase N 게이트 실행` · `게이트 run_id` · `gate_run`)의 **첫** run_id만. 그런 칸이 여럿이면 모두 게이트 run이어야 한다. P7 `PHASE-REPORT`도 같다 |
| 6 | manifest의 `export_exit: 1` · `log_errors: 3`이 항목 줄에 안 보임 | manifest도 `outcome=PASS\|FAIL` — 모듈 FULL이 PASS 줄, 세 패키지 모두 종료 0 · 로그 오류 0 · PCK 대조 통과가 아니면 FAIL. `repack_same_hash`는 결말에 넣지 않고 값만 줄에 적는다 |

고르면서 정한 것:

- **결과 줄에 `판정 불가`가 들어 있으면 앞에 PASS가 있어도 거절한다.** "PASS — 사람 몫은 판정 불가"처럼 쓰지 말고 비고에 적는다. 결과 **열**의 판정 불가 줄은 결과 줄이 따로 있으면 `PROBLEM`으로 보인다.
- 결말은 가장 나쁜 낱말이 이긴다("PASS 3 · FAIL 1" = FAIL). `FAIL=0` · `실패 0건`은 세지 않는다. 체크리스트의 `문제[…]` · "문제 2건" · "3번 단계에서 멈춤"은 `PROBLEM`이다.
- 해시가 어느 패키지 것인지는 같은 줄의 파일 이름이나 OS 말(맥 · Windows · Linux)로 안다. P8-D 초안의 "맥 파일 SHA-256" 줄이 그대로 맞는다.

- 게이트 run_id 칸은 **첫** run_id를 값으로 본다. `PHASE7_REPORT.md` 머리 줄이 게이트 run을 먼저 적고 같은 줄 뒤쪽에서 1회차를 말하기 때문이다. 그래서 P8 보고서도 그 칸에는 게이트 run을 먼저 적는다("1회차 … 다음 2회차 …" 순서로 쓰면 `run_id_match`).

**남은 것**: manifest 표의 "각각"은 `pck_check` · `repack_same_hash`까지 **패키지마다**로 읽었다(맨 위에 두면 `packages.<os>.repack_same_hash` 빠짐). `pck_check`가 객체면 그 안의 `result`를 본다.

## 7. 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 8`(headless · 자물쇠 · 깨끗한 커밋 `554a041`) | run `20261221T234111Z-554a041-gjc3` — `CI_VERDICT RESULT: FAIL failed_checks=3`, 모두 예상한 것: PR1 `not_run` · R3 `not_executed=10 failed=0`(창 ID 9 + BUG-0064 창 몫) · R5 BUG-0064 창 몫(나머지 36건 ok). **R1 `required=665 missing=0`** · V6 `xml=1979 static=1979` |
| 같은 run ↔ `hnq4`(P7 끝 병합 CI) | testcase 1,970 → 1,979(새 9 · 사라진 것 0) · `SD_T24_HOST` 줄 하나 · `--phase 8`이라서 생긴 다른 차이 없음 |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=69 mismatches=0`(앞 55) |
| 관련 시험 묶음 8 파일(CI 도구 P7 · P8 · 자기 시험 · 성능 판정 · 리허설 · 게이트 증거 · SD-T24 · 저장) | 83 testcase 실패 0(구멍 여섯을 막고 main `00121693`을 합친 트리). 한도를 고치기 전에는 `test_time_limits_follow_measurements`가 5곳에서 실패했다(판별력) |
| `--evidence --phase 7 --repo .` | `REQUIRED_EVIDENCE RESULT: COMPLETE phase=7 items=10 present=10 incomplete=0 not_run=0` — 표준 출력이 고치기 전과 한 글자도 같다. JSON은 `spec` 글과 `100e797` 기록 둘의 빠진 칸 `commit_match`만 다름 |
| R1 · R2 · 추출기 | 종료 0 · 종료 0(`out/` 되돌림) · `total=665 r4=pass` |

- **위 CI(`gjc3`)는 구멍 여섯을 막기 전 · C6 한도 16,000일 때의 커밋에서 돌았다.** 그 뒤 바뀐 것은 E 게이트 검사기 · 그 견본 · 시험과 한도 값이다. 두 번째 전체 CI는 돌리지 않았다(Queen이 병합 뒤 main에서 한 번 — 지시).
- P8-D의 병합된 노트 · 가이드 초안에 값을 채우고 Windows 지시서 부록 A-1 · A-2 · A-3 양식으로 쓴 기록을 견본 저장소에 넣어 봤다 — 모두 `PRESENT`(결말 PASS · PROBLEM · PROBLEM).
- 10절의 글을 TEST_PLAN에 임시로 적용한 트리에서 R1 종료 0(`checks=192 passed=192 findings=0`) · R2 종료 0 · 추출기 `total=665 r4=pass` — 되돌림.
- `--phase 7` CI는 돌리지 않았다: `--phase 8` 실행이 같은 시험을 모두 돌고 요구 집합이 더 넓다(P7 요구 ID 전부 + SD-T24).
- 첫 CI(`y9wd`)는 C3 뒤에 내가 멈췄다 — GATE-RUN 항목 줄이 앞선 게이트 run을 보여 주는 것을 고치려고. 증거로 쓰지 않는다.
- **돌리지 않은 것**: 창 실행(W1 · UX-A03 새 한도는 값만 바꿈) · `--rehearsal`(PR 안쪽 새 한도) · Windows · Linux.

## 8. `--evidence --phase 8` — 지금 없는 것

`REQUIRED_EVIDENCE RESULT: INCOMPLETE phase=8 items=20 present=2 incomplete=1 not_run=17`(main을 합친 트리 — 정상). 있음 = `INSTALL-KO` · `INSTALL-EN`, 불완전 = `RELEASE-NOTES`(`gate_commit` · `gate_run` · `sha256` — 게이트 뒤에 채울 칸), 나머지 열일곱은 파일이 아직 없다.

| 항목 | 누가 · 언제 |
|---|---|
| `GATE-RUN` | 게이트 커밋이 정해진 뒤 창 게이트 `--phase 8` |
| `RELEASE-MANIFEST` · `SHA256SUMS` · `PCK-CHECK` | P8-P 도구를 게이트 커밋에서 돌린 뒤 |
| `SMOKE-MACOS` · `AUTO-P8-01-MACOS` · `AUTO-P8-02-MACOS` | 맥 스모크 · 대리 점검(P8-M) — 판정 불가 기록으로 채울 수 없다 |
| `SMOKE-WINDOWS` · `SMOKE-LINUX` · `MAN-P8-01-*` 셋 · `MAN-P8-02-*` 셋 · `MAN-P8-03` | 판정 불가 기록 아홉(D-165 · D-167 U-P8-4) — 게이트 커밋이 정해진 뒤 |
| `RELEASE-NOTES` | 초안 있음(P8-D) — run_id · 해시 셋은 게이트 뒤 |
| `PHASE-REPORT` | 게이트 뒤 |

## 9. 변경 요청

| 받는 쪽 | 요청 |
|---|---|
| Queen | 10절의 글을 병합 커밋에서 TEST_PLAN에. `PHASE8_REPORT.md`의 게이트 실행 칸에는 게이트 run을 먼저 적는다 |
| P8-P | manifest `module_full` = `MODULE_VALIDATOR RESULT: …` 줄 그대로 · `core_version` = 판 폴더 이름 · `export_exit` · `log_errors` · `size`는 정수 · `repack_same_hash`는 참거짓 · `pck_check`와 `repack_same_hash`는 패키지마다(6절 남은 것) · SHA256SUMS는 줄 셋, 끝 줄바꿈 하나, 해시와 이름 사이 빈칸 둘 |
| P8-D | 가이드에 `macOS` · `Windows` · `Linux`가 **혼자** 든 제목 줄 하나씩(영어판도) · 노트에 `\| 판 \| 0.3.4 … \|` 꼴 줄(제목 줄의 판은 세지 않음) — 병합된 초안이 이미 맞다. 노트에 패키지 셋 말고 다른 파일의 SHA-256은 적지 않는다. 판이 0.3.5가 되면 폴더 · 노트의 판도 함께 |
| 기록 작성자(P8-M · P8-P 스모크 도구) | 커밋은 40자 전체로, 첫 칸 이름 `커밋` · `빌드(커밋)` 줄에 그 커밋 **하나만**. 결과 줄에는 결말만(다른 몫의 판정 불가 · 단서는 비고에) |

## 10. TEST_PLAN에 붙일 글(Queen 병합 커밋용)

판 번호는 `v0.7.36`으로 적었다 — 다른 번호면 그 글자만 바꾼다. "줄" = 그 글로 **시작하는 줄 전체**를 바꿈, "조각" = 그 글만 바꿈. 찾을 글은 모두 지금 TEST_PLAN(main `00121693`까지 바뀌지 않음)에 한 번만 나온다. 이 글들을 임시로 적용해 R1 · R2 · 추출기를 돌려 보고 되돌렸다(7절).

**A1** — 5.6절 P8 항목 표 · 줄

찾을 글:

````text
| `SHA256SUMS` | 판 폴더
````

바꿀 글:

````text
| `SHA256SUMS` | 판 폴더 `BoKo-<core_version>-SHA256SUMS.txt` | 줄마다 `<64자 16진>` + 빈칸 둘 + 패키지 이름, 정확히 3줄 · 이름과 해시 = 같은 폴더 manifest `packages.*` | 안 됨 | manifest와 · 그 manifest의 커밋 | 181 |
````

**A2** — 5.6절 P8 항목 표 · 줄

찾을 글:

````text
| `GATE-RUN` | `<run_id>/` |
````

바꿀 글:

````text
| `GATE-RUN` | `<run_id>/` | P7과 같음(`run.json` `start_utc` · `commit` · `windowed: true` + `verdict.json` `result`) + **게이트 커밋을 정할 수 있는 run**(v0.7.36 — 아래 "게이트 커밋") | 안 됨 | (기준) | 181 |
````

**A3** — 5.6절 P8 항목 표 · 줄

찾을 글:

````text
| `RELEASE-NOTES` | 판 폴더
````

바꿀 글:

````text
| `RELEASE-NOTES` | 판 폴더 `RELEASE_NOTES.md` | 판(semver — 판 폴더 이름과 같음) · "알려진 문제"가 든 제목 줄 · 게이트 run_id 칸 · 세 패키지의 SHA-256(64자) — **모두 같은 폴더 manifest의 그 패키지 값과 같음**(v0.7.36 — 아래 "릴리스 노트의 해시") | 안 됨 | run_id · manifest와 | 184 |
````

**A4** — 5.6절 커밋 대조 · 줄

찾을 글:

````text
  - **게이트 커밋** = 
````

바꿀 글:

````text
  - **게이트 커밋**(v0.7.36 — P8 · P7 같음) = `GATE-RUN` 폴더 가운데 칸이 다 있고 **결과 PASS · `dirty: false` · `phase` = 그 Phase(P8은 8, P7은 7) · 창 실행 · 커밋 40자**인 run 중 run_id 순서로 **마지막** 것의 `run.json` `commit`. 칸은 다 있으나 이 조건에 안 맞는 run은 게이트 커밋을 정하지 못한다 — 그런 run뿐이면 `GATE-RUN`은 `INCOMPLETE`이고 까닭을 적는다(`verdict_fail` · `dirty` · `phase` · `commit_40`). 게이트 커밋이 없으면 대조가 필요한 항목은 파일이 있어도 `INCOMPLETE`(빠진 칸 `gate_commit`), 파일이 없으면 `NOT_RUN` 그대로.
````

**A5** — 5.6절 커밋 대조 · 줄

찾을 글:

````text
  - **기록의 커밋** = 
````

바꿀 글:

````text
  - **기록의 커밋**(v0.7.36) = **그 기록 자신의 커밋 칸**에서만 읽는다: `.md`는 첫 칸 이름이 `커밋` · `commit` · `commit_full` · `빌드(커밋)`인 줄, 또는 `빌드` 줄의 `커밋` 뒤 첫 마디(7.1절 양식). JSON은 맨 위 `commit` · `commit_full` 키. 비고 · 사유 · 안내 줄이 다른 커밋을 말해도 세지 않는다. 그 칸의 16진 7~40자 낱말이 **모두** 게이트 커밋의 앞부분과 같으면(대소문자 무시) **대조 맞음** — 짧은 꼴과 전체를 함께 적어도 된다. 대조에서는 숫자만으로 된 짧은 꼴도 낱말로 세지만, 칸이 있는지는 위 칸 찾기 규칙 그대로라 기록은 **40자 전체 커밋**을 적는다. 커밋 칸이 없으면 빠진 칸 `build`.
````

**A6** — 5.6절 판정 불가 기록 첫 줄 · 줄

찾을 글:

````text
  - "됨"인 항목에서 실제 기록
````

바꿀 글:

````text
  - **실제 기록의 결말**(v0.7.36 — P8의 `SMOKE-*` · `AUTO-P8-*` · `MAN-P8-*` · `PCK-CHECK`): 결과는 실제 결말이어야 한다(PASS · FAIL · 통과 · 실패 · 문제 n건 · 끝까지 혼자 함 · n번 단계에서 멈춤 등). 결과 줄이 없는 7.1절 양식은 결과 열을 보고, 한 칸이라도 비면 `result` 빠짐(미실행)이다. 결과가 `판정 불가`인 파일은 실제 기록으로 세지 않는다 — 빠진 칸 `result_undecidable`. "됨" 항목은 아래 판정 불가 기록 파일로만 채우고, "안 됨" 항목은 `INCOMPLETE`다. 결과 칸에는 결말만 적는다(다른 몫의 판정 불가는 비고에).
  - **항목 줄의 결말**: 실제 기록으로 채운 위 항목은 줄 끝에 ` outcome=PASS|PROBLEM|FAIL`이 붙는다(JSON `items[].outcome`). `PROBLEM` = 문제가 적힌 체크리스트. 실패한 기록도 증거로는 "있음"이라 `COMPLETE`가 될 수 있다 — **있음은 통과가 아니다**. 게이트 커밋의 기록이 여럿이면 가장 나쁜 결말을 보인다. `RELEASE-MANIFEST`도 결말을 보인다: `module_full`이 PASS 줄이 아니거나 어느 패키지든 `export_exit`가 0이 아님 · `log_errors`가 0이 아님 · `pck_check`가 통과가 아니면 `outcome=FAIL`. `repack_same_hash`는 결말에 넣지 않고 같은 줄에 값만 적는다(` repack_same_hash=windows:true,linux:true,macos:false`).
  - "됨"인 항목에서 실제 기록(칸 완전 · 실제 결말 · 대조 맞음)이 없을 때만 본다. 판정 불가 기록이 칸 완전(항목 · 결과 · 결정 ID · 커밋 · 일시 · 실행자) · 항목 id 같음 · 결과가 `판정 불가`로 시작 · 커밋 대조 맞음이면 → `PRESENT`이고 항목 줄 끝에 ` basis=undecidable`(실제 기록이면 ` basis=record`, P8 항목만). 실제 기록과 판정 불가 기록이 같이 있으면 실제 기록이 이긴다.
````

**A7** — 5.6절 견본(P8) · 줄

찾을 글:

````text
- **견본**(자기 검증 — 새 계획 ID 아님, 합계 불변)
````

바꿀 글:

````text
- **릴리스 노트의 해시**(v0.7.36): 노트에 나오는 64자 16진은 **모두** 어느 패키지 것인지 같은 줄에 하나만 적혀 있어야 하고(파일 이름 또는 맥 · Windows · Linux), 같은 폴더 manifest의 그 패키지 `sha256`과 같아야 한다. 다르거나 어느 것인지 모르면 `manifest_match`, 셋 가운데 없는 것이 있으면 `sha256`.
- **빠진 칸 이름**(v0.7.36 — 위에 없는 것): `run_id_match` · `item` · `item_match` · `decision` · `version` · `known_issues` · `lines` · `contents` · `heading_macos` · `heading_windows` · `heading_linux`, manifest는 점 경로(`packages.windows.sha256`). `--phase 8` JSON에는 `gate`(`run_id` · `commit`)도 있다.
- **견본**(자기 검증 — 새 계획 ID 아님, 합계 불변): `tests/fixtures/ci_selftest/` 아래 `ev_p8_complete`(다 있음) · `ev_p8_partial`(일부 빠짐) · `ev_p8_undecidable`(판정 불가 기록 아홉으로 채움) · `ev_p8_other_commit`(커밋 다름) · `ev_p8_undecidable_not_allowed`("안 됨" 항목의 판정 불가 기록) · `ev_p8_no_gate`(게이트 run 없음) · `ev_p7_scn06_old_commit`(지난 커밋 기록만). v0.7.36 규칙마다 하나: `ev_p8_record_undecidable`(결과가 판정 불가인 실제 기록) · `ev_p8_failed_record`(FAIL 기록 — COMPLETE + `outcome=FAIL`) · `ev_p8_gate_failed`(FAIL 게이트 run뿐) · `ev_p8_commit_in_remark`(게이트 커밋을 비고에만 적음) · `ev_p8_notes_wrong_hash`(노트 해시 한 자 다름) · `ev_p8_run_id_in_history`(게이트 run_id가 회차 기록에만 · 칸 둘이 서로 다름) · `ev_p8_manifest_failed`(내보내기 실패 manifest — COMPLETE + `outcome=FAIL`). 시험 `tests/unit/tools/test_ci_tools_p8.gd` — 규칙 하나만 뺀 검사기 사본을 견본이 잡는지도 매번 본다.
````

**A8** — 5.6절 커밋 대조 · 줄

찾을 글:

````text
  - **run_id 대조**:
````

바꿀 글:

````text
  - **run_id 대조**(v0.7.36 — P8 `RELEASE-NOTES` · `PHASE-REPORT`, P7 `PHASE-REPORT`): 게이트 run_id는 **그것을 이름으로 적은 칸**에서만 읽는다 — 표 첫 칸이나 `이름: 값` 줄의 이름이 `게이트 실행` · `Phase N 게이트 실행` · `게이트 run_id` · `gate_run`. 값은 그 칸의 첫 run_id이고, 그런 칸이 여럿이면 모두 게이트 커밋을 정한 run_id와 같아야 한다(다르면 `run_id_match`, 칸이 없으면 `gate_run`). "게이트 1회차" 같은 회차 기록 · 본문 · 같은 칸 뒤쪽에 나온 run_id는 세지 않는다.
````

**B1** — 4.1절 단계 표 C6 줄 · 타임아웃 칸 머리 · 조각

찾을 글:

````text
**15000 s**(P6-M 2026-12-18
````

바꿀 글:

````text
**17000 s**(v0.7.36 — P8-T · Queen: 실측 최대 3,063.9 s(run `20261221T234111Z-554a041-gjc3`, testcase 1,979, 부하 중) × 5 = 15,320 — Core 0.3.5(단계 1.5)의 작업자 셋이 시험을 더하는 중이라 16,000이면 곧 다시 끝에 걸려 17,000으로 정함. 도구 세 곳 같은 커밋. 이전 15000 s = P6-M 2026-12-18
````

**B2** — 4.1절 단계 표 W1 줄 · 타임아웃 칸 머리 · 조각

찾을 글:

````text
**3500 s**(v0.7.28
````

바꿀 글:

````text
**6000 s**(v0.7.36 — D-163 ②: 게이트 run `20261221T122439Z-0918939-hvvs` 1,164.1 s × 5 = 5,821 → 6,000. 이전 3500 s = v0.7.28
````

**B3** — 4.1절 단계 표 PR 줄 · 타임아웃 칸 머리 · 조각

찾을 글:

````text
**16100 s**(P6-M 2026-12-18
````

바꿀 글:

````text
**18100 s**(v0.7.36 — P8-T · Queen: **안쪽 한도 합** worktree 120 + pre_import 60 + import 300 + modules 300 + tests(= C6) 17,000 + status 120 + cleanup 120 = 18,020 → 18,100. 이전 16100 s = P6-M 2026-12-18
````

**B4** — 4.1절 "P8 첫 CI 변경" 표 · 줄

찾을 글:

````text
| PR 안쪽 `tests` |
````

바꿀 글:

````text
| PR 안쪽 `tests` | `tools/ci/plug_rehearsal.py` 안쪽 한도(= C6 값) | 15,000 s | 3,030.4 s | 15,152 s | **17,000 s**(최대 실측 3,035.3 s × 5 = 15,177 + 0.3.5 시험 몫) · PR 단계 **18,100 s**(안쪽 한도 합 18,020) |
````

**B5** — 같은 표 · 줄

찾을 글:

````text
| C6 단계 · `run_tests.sh` 기본 |
````

바꿀 글:

````text
| C6 단계 · `run_tests.sh` 기본 | `ci_pipeline.py` `TIMEOUTS["C6"]` · `tools/ci/run_tests.sh` | 15,000 s | 2,999.2 s | 14,996 s | **17,000 s**(P8-T CI 3,063.9 s × 5 = 15,320 + 0.3.5 시험 몫) |
````

**B6** — 같은 표 · 줄

찾을 글:

````text
| SCN-07 `test_w2_w4_full_autoplay` |
````

바꿀 글:

````text
| SCN-07 `test_w2_w4_full_autoplay` | `tests/scenario/test_w2_w4_playthrough.gd` 시험 한도 | 1,800 s | 556.4 s | 2,782 s | **2,900 s**(최대 실측 557.8 s × 5 = 2,789) |
````

**B7** — 같은 표 · 줄

찾을 글:

````text
| IT-SL-08 `test_kill_mid_session_recovers` |
````

바꿀 글:

````text
| IT-SL-08 `test_kill_mid_session_recovers` | `tests/integration/save/test_kill_mid_session.gd` 시험 한도 · 하네스(하위 프로세스) 한도 | 540 s · 480 s | 139.8 s | 699 s | **810 s · 750 s**(최대 실측 140.8 s × 5 = 704 — 하네스 한도가 먼저 걸려 둘을 함께) |
````

**B8** — 같은 표 아래 · 줄

찾을 글:

````text
  - **값 정하기**:
````

바꿀 글:

````text
  - **값 정하기**(v0.7.36 — 정해짐): 표의 마지막 칸이 도구의 값이다. 실측은 P8 새 시험을 더한 트리 · 다른 작업자가 같이 도는 동안의 값과 P7 게이트 무렵 다섯 run의 최대다. C6 · PR 안쪽 · PR 단계는 Core 0.3.5(단계 1.5)가 더할 시험 몫까지 Queen이 정했다. 한도끼리의 관계(C6 = `run_tests.sh` = PR 안쪽 · PR ≥ 안쪽 합 · hvvs × 5 이상)는 `tests/unit/tools/test_ci_tools_p8.gd`가 본다. 50 % 경고선 · "늘리기 전에 원인부터"는 그대로.
````
