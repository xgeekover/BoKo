# Phase 7 단계 6 — P7-P 메모 (측정 문서 · 판정기 — R-α 지적 · D-149/D-154 약속 정리 · 예산 확정 제안) (작업자 메모, 정본 아님)

- 작업자: P7-P · 기준 커밋 `ac7d1001`(시작 HEAD = 기준 커밋) · 가지 = 이 worktree 가지(병합 · push 안 함 — Queen). 지시 = `PHASE7_STEP6_BRIEF.md` 3.2절 + 2절 공통 규칙(D-155).
- **측정은 하지 않았다**(창 Godot 실행 0). 값은 모두 저장소 보관본(`docs/release/perf/data/**`)에서 다시 읽은 것이다. 판정 규칙 · 지표 정의 · 예산 값 · 반복 수는 바꾸지 않았다.
- 고친 파일: `docs/release/perf/2026-12-20_RD-LOW-01_P7_r1.md` · `2026-12-21_M4-DEV_P7_m2.md` · `RD_SESSION_GUIDE.md` · 새 표시 파일 `docs/release/perf/data/2026-12-20_RD-LOW-01_P7/DEVICE_CLASS_D148.md`(보관 목록 밖) · `docs/quality/PERFORMANCE_PLAN.md`(0.6.5) · `TEST_PLAN.md`(0.7.32) · BUG-0089 · BUG-0094 · `PHASE7_NOTES_M2.md` · `tools/performance/judge_perf.py` · 그 시험 `tests/unit/tools/test_judge_perf.gd`(판정기 고침의 시험 — 소유 목록에 이름은 없지만 판정기 짝).
- 고치지 않음: 보관본 매니페스트 안 파일 · `budgets.json` · `tools/ci/**`(T2 — 변경 요청 3절) · `PHASE7_PLAN.md` · `BRIEF.md` · `INDEX.md`(Queen — 변경 요청 6절) · 제품 코드 · F 결함 파일.

## 1. R-α 지적별 처리

| 지적 | 처리 | 자리 |
|---|---|---|
| **M1** PT-04 미달은 1 % low인데 fps_avg 개선을 나란히 적음 | RD-LOW: PT-04 행 = "미달 지표 = 1 % low 21.5 < 24" · fps_avg 비교 줄을 1 % low로 바꿈(M4 1차 +45.5 % · 2차 **−10.7 %**, 범위 안 겹침) — "마지막 빌드에서 이 지표가 나아졌다는 근거 없음". M2: 요약 행 · 4.1절에 1 % low −10.7 % | r1 2절 · m2 요약 · 4.1절 · NOTES_M2 |
| **M2** 근사 표시 · `device_notes.md` 초안 · PT-01이 J2에 기댐 | 표시 파일 `DEVICE_CLASS_D148.md`(매니페스트 밖 — `class: low` = RD-LOW 근사 D-148 · 판정 값 근사 · 초안 대체 · J2 전 도구 값). 보고서 머리 · 판정 칸마다 "근사(D-148)" · PT-01 행에 J2 의존(J2 전 도구 `8b41268c` = `REFERENCE_ONLY exact=unknown transitions=100` · PT-04 `scenes=6 reps=short` — 다시 돌려 확인) · J2 커밋 07:07Z < 세션 08:30Z | r1 머리 · 1 · 2절 · 표시 파일 |
| **M3** 설정 164.8 → 93.0 −43.5 %는 부하 기다림 실행 몫 | 전 쪽 r2 · r3은 MC-2를 101 · 100 s 기다린 실행(`conditions.json` load avg 7.73 · 9.39) · 깨끗한 r1 130.2 → 93.0 **약 −29 %** 병기 · "방향만 말하고 크기는 말하지 않음" | m2 요약 · 4.1절 표 · 줄 · NOTES_M2 |
| **M4** D-149/D-154로 취소된 약속 | "D-149/D-154로 하지 않음 — 영향" 표시(지우지 않음): r1 5 · 35줄 · PERFORMANCE_PLAN §2.4(227) · §4.1(297) · §8 PT-05(661) · §10.1 P7 두 칸(736) · U-PP-01 · TEST_PLAN 993 · 997 · 998 · 1007 · 1015 · 1016 · 1034 · BUG-0094 심각도 · 재검증 · `RD_SESSION_GUIDE.md` 상태 · 2차 zip 행 · 6절 제목 · 10절 2차 행. `PHASE7_PLAN.md`(23 · 30 · 31 · 49 · 54줄)는 변경 요청(6절) | 각 파일 |
| **M5** §10.2 빠진 절 | r1 새 2.1 원문 §10 목표 대비 · 2.2 CPU/GPU 표 · 2.3 병목 목록(B-1 BENCH-01 CPU 한계 · B-2 BENCH-02 CPU 한계(근거 약함) · B-3 판단 불가 · B-4 도구 몫) · 2.4 예산 대조 + 원인 · 편차 · 근사. 머리에 조건 · 명령 행. `unstable_worst` 적음. m2 41줄 저사양 행이 r1 2.1절을 가리킴 | r1 2.1 ~ 2.4절 · m2 1절 |
| **L-M** "I1 효과" · "+1 ~ +6틀" | 4.2절 제목 · 요약 행 → "`437af16` → `0efcd3e` 차이" + 범위 안 제품 바뀜(I1 `e7a20b3d` · D-142 `ab179d9c` · `f92205e4` · `5e21d9a8` · I2 `fdd21bc5`) 상자 · "+48 ~ +198 ms · 최대 +23.9 %(stage_exit robo_factory s09)" | m2 요약 · 4.2절 · NOTES_M2 |
| **L** 판정기 MC-2 | `pt04`에서 부하 통제 실패 실행 무효(2절) | judge_perf.py |
| **L** m2 판 번호 | v0.6.3 → v0.6.4(PT-01 · PT-04 입력 줄) | m2 3줄 |
| **L** PT-01 돌아오기 범위 | "708 ~ 711" → **701.1 ~ 711.3**(+ 진입 487.1 ~ 518.9 · 첫 · 교차 나눔) | r1 2절 · 2.1절 |
| **L** zip SHA-256 | 64자 `880a5c55…83971b` 전부(맥 원본 zip으로 다시 셈 — 같음) | r1 머리 |
| **L** "허브 +14 %(O3)" | "O3로 본다 — 가르는 따로 된 시험 없음" | m2 4.1절 |
| **L** BUG-0089 0/80 | 뺀 ab 후 쪽 `status` r2 1/10 = 144.5 ms(부하 아래) 단서 | m2 5절 · BUG-0089 재검증 |
| 3.2-6 도구 결함 `tasklist` | PERFORMANCE_PLAN §3.1 **알려진 한계** "v1.1 — 다음 저사양 측정 전에 고침"(코드 안 고침) | PERFORMANCE_PLAN · r1 2절 · 2.3절 B-4 |
| H1 남은 몫 | H1 본문은 Queen이 D-153에서 바로잡음(r1 41줄 그대로). P 몫 = 그 값들을 r1 2.4절 예산 대조(덮개 밖 끊김 · 모달 — 넘음)에 올림 | r1 2.4절 |

- **보관본 폴더 해시**: 표시 파일을 더해 폴더 목록 SHA-256이 바뀐다. r1 원자료 칸에 새 값(1,060파일)과 보관 때 값 `eb895f8a…`(1,059파일 — `! -name DEVICE_CLASS_D148.md`로 다시 나옴)을 둘 다 적었다. 두 `ARCHIVE_MANIFEST.json`은 그대로(바이트 같음).

## 2. 판정기 — `pt04` 부하 통제 실패 실행 무효(§3.1 MC-2 — 있던 규칙)

- `_make_run`: 실행 폴더 `conditions.json`에서 `load_control_failed: true` 또는 `load_ok: false`면 `load_control_failed` 참(파일 없는 옛 결과 = 거짓 — 예전 동작).
- `judge_pt04`: 그 실행을 `status`가 COMPLETED가 아닌 실행 · 그리기 부족 실행과 같이 **무효(`invalid_runs`)**로 빼고 행 · 기기에 `load_failed_runs`를 따로 셈 · md 칸 `실행 (무효 — 부하 n · 카드 다름)`. 반복 수(5) 대조는 유효 실행만.
- **다른 명령은 그대로**: `pt06`은 전부터 `gpu_util_pct` 칸에서만 뺌 · `pt01` · `pt03` · `pt05` · `pt06` 나머지 칸은 빼지 않음 → Q-P-1.
- 시험 `test_pt04_load_control_failed_runs_are_invalid`(계획 표 밖 회귀 — ID 없음): BENCH-02 6번째 실행(fps 30 · 부하 실패) → `MET … reps=ok` · 행 runs 5 · 무효 1 · 부하 1 · md "5 (1 — 부하 1 · 0)" / BENCH-04 3번째가 부하 실패 → `UNDECIDABLE … reps=short`. **고치기 전 판정기(기준 커밋)로 돌리면 FAILED**(`load_failed_runs` 칸 없음 — 24개 중 1 실패) · 고친 뒤 24/24 PASSED(격리 홈 headless).

### 2.1 보관본 셋 다시 판정 — 판정 차이 표(3.2-4)

`build/scratch/p/rejudge.py`: 보관본마다 판정 명령을 기준 커밋 판정기(`base`)와 고친 판정기(`new`)로 돌려(`--budgets tests/performance/budgets.json`, 출력 = `build/scratch/p/rejudge_P7/`) 보관된 판정 파일(`archived`)과 대조 — 표준 출력 결과 줄 · JSON 판정 값(기기 · 행 · 스윕).

| 보관본 | 명령 | 보관 → base | base → new | 결과 줄 |
|---|---|---|---|---|
| RD-LOW `…_p7_3f90687` | pt01 · pt03 · pt04 · pt06 | **0** | **0** | 같음 |
| M2 `2026-12-21_M4-DEV_P7` | pt01 · pt03 · pt04 · pt06(p7) · pt01 전 · 후(i1) · pt05 · pt02 · pt03 세 폴더 | **0** | **0** | 같음 |
| M1 `2026-12-20_M4-DEV_P7` | pt01 | 2(exact unknown → ok · transitions 100 → 80 — J2, D-144 알려진 것) | 0 | 같음 |
| 〃 | pt04 | 6(작은 창 행 → 참고 행 · 기기 `card_missing=closed` · `reps short → ok` — J2) | **4 행 — 판정 행 아님**: BENCH-01 여유 low 2560x1440 실행 9 → 7 · medium 3 → 2 · BENCH-02 여유 low 9 → 8 · BENCH-02 ⑧ 1280x720 참고 행 3 → 2(+ `reps_below_plan`). 값 이동 fps 193.92 → 195.08 · 171.33 → 174.97 · 228.73 → 229.81 · 34.27 → 34.11. 기기 값 `REFERENCE_ONLY` 그대로 | 같음 |
| 〃 | pt06 | 2(스윕 "혼합" → "CPU 한계" — J2) | 0 | 같음 |
| 〃 | pt03 · pt05 · pt02 · pt03 세 폴더 | 0 | 0 | 같음 |

- M1 `p7`의 부하 통제 실패 6실행(BENCH-01 여유 medium r3 · 여유 s1.0 r3 · 여유 low r3 · BENCH-02 여유 s1.0 r3 · BENCH-02 실사용 1280 r2 · BENCH-09 r3) 가운데 pt04 행에 드는 5개가 위 4행을 바꿨다. M1 보고서는 이 행 값을 인용하지 않는다(고치지 않음). RD-LOW `p7` · M2 `p7`은 부하 통제 실패 0이라 차이 0.

## 3. 변경 요청 — PT-02 `overall` 필수(3.2-4 · D-144 ④) → T2 · Queen

판정기는 이미 늘 `overall{verdict, devices, rule}`을 쓴다(자료 없으면 `NO_DATA` — 기존 시험이 MET · NOT_MET · 기기 둘을 봄). 남은 것은 E 게이트가 그 칸을 요구하는 것인데 `tools/ci/check_required_tests.py`는 T2 소유라 고치지 않았다. 제안 패치:

```python
# EVIDENCE_SPEC[7] PT02 항목에 칸 더함
{"id": "PT02", ..., "format": "boko.pt02_verdict",
 "keys": {"overall.verdict": ["MET", "NOT_MET", "UNDECIDABLE", "NO_DATA"]}},
# ev_check_item json 가지
doc = load_json(full, None)
missing = [] if isinstance(doc, dict) and doc.get("format") == item["format"] else ["format"]
for dotted, allowed in (item.get("keys") or {}).items():
    cur = doc
    for part in dotted.split("."):
        cur = cur.get(part) if isinstance(cur, dict) else None
    if cur not in allowed:
        missing.append(dotted)
```

시험 `tests/unit/tools/test_ci_tools_p7.gd` `test_evidence_pt02_item`: `_ev_pt02`에 `overall` 없는 경우 → `INCOMPLETE` · `missing_fields == ["overall.verdict"]`. 견본 `ev_p7_complete` `pt02.json`은 이미 `overall`이 있어 기대 파일은 그대로. 정본 문구(TEST_PLAN §5.6 P7 항목 PT02 "format만" → "format + `overall.verdict`")는 패치가 들어온 뒤 P가 맞춘다.

## 4. 예산 확정 제안(3.2-5 — `budgets.json` 그대로, Queen 결정)

근거 = RD-LOW-01 1차(근사 D-148 · **최적화 전 기준선 `3f90687`** · 한 세션 — D-149/D-154) `…_p7_3f90687/` 판정 파일 · 결과. 마지막 측정 빌드(`0efcd3e` · Core 0.3.3)와 단계 6 고침(0.3.4)의 저사양 값은 없다.

| # | 항목 | 지금 | ① 확정 가능? | ② 제안 값 · 근거 | ③ `fail`이면(기준선 자료) | 대조 코드 |
|---|---|---|---|---|---|---|
| 1 | `transitions_ms.world_enter_ms` | 3000 · (칸 없음 = 경고) | 예 | 3000 — 중앙값 최대 518.9 · `pt01.json` | MET | pt01 |
| 2 | `stage_enter_ms` | 1500 | 예 | 1500 — 752.5(한 실행 최대 1,571.0 — 중앙값 대조) | MET | pt01 |
| 3 | `stage_exit_ms` | 2000 | 예 | 2000 — 725.6 | MET | pt01 |
| 4 | `module_discover_ms` | 300 · warn | 예 | 300 — 냉 197.2 · 온 194.0(BENCH-08 `content_stats`) | MET | **없음** |
| 5 | `boot_to_menu_ms_warm` | 5000 · warn | **아니오** — 기준선이 넘음 · 지표 정의(바깥 시계)와 P7 값(`engine_ms_at_menu`)이 다름 · M4는 마지막 빌드 +6.7 % | 제안 없음(경고 그대로) — 한도를 올리면 값을 본 뒤 바꾸는 꼴(D-143 Q-M-4) → 결함으로 볼지 Q-P-4 | **NOT_MET**(6,055 > 5,000) | 없음 |
| 6 | `boot_to_menu_ms_cold` | 10000 · warn | 예(바깥 시계 단서) | 10000 — 7,696 | MET | 없음 |
| 7 | `hitch_frame_ms` | 100 · warn | 예(UX 문턱 — 측정과 무관한 값) | 100 | **NOT_MET**(기준선 P6 구간 — r1 2.4절) | 없음(P6 표는 사람) |
| 8 | `hitch_count_outside_cover` | 0 · warn | 예 | 0 | 네 월드 전환 MET · P6 구간 **NOT_MET** | pt01 전환 칸(판정 밖) |
| 9 | `modal_open_first_frame_ms` | 100 · warn | 예 | 100 | **NOT_MET**(설정 140 ~ 148 · 배움 노트 309 ~ 332) · 월드맵 위 보코 상태 UNDECIDABLE(`tasklist`) | 없음 |
| 10 | `rss_design_cap_mib` | 600 · warn | 조건부 — BENCH-01 시험용 최악 퍼즐만 넘음(실제 장면 ≤ 573.1) | 600 그대로 · BENCH-01 빼는 규칙은 Queen | **NOT_MET**(3행 642 ~ 762) | pt03 |
| 11 | `video_mem_mib` | 256 · warn | 예 | 256 — 최대 72.9 | MET | pt03 |
| 12 | `cpu_script_ms_p95` | 8 · warn | 예 | 8 — 최대 2.95 | MET | pt06 |
| 13 | `vm_sim_ms_p95` | 2.0 · warn | **보류 권고** — 기준선 1.49는 안이지만 M4 마지막 빌드 2.109 · 2.043 > 2(m2 PT-06 over=2) | 2.0 그대로 | MET(기준선) · 마지막 빌드 기준이면 UNDECIDABLE | pt06 |
| 14 | `cpu_render_ms_p95` | 12 · warn | 예 | 12 — 최대 7.27 | MET | pt06 |
| 15 | `gpu_render_ms_p95` | 25 · warn | 예(이 기기 GPU 타이머 지원) | 25 — 최대 14.83 | MET | pt06 |
| 16 | `proc_cpu_pct_norm_median` | 70 · warn | 예 — 단 무딘 예산 | 70 — 최대 12.5 | MET — 논리 CPU 8로 나눠 메인 스레드가 다 차도 12.5 %라 CPU 한계를 거의 못 잡는다(관찰) | pt06 |

- 요약: **기준선에서 MET인 확정 가능 10행**(1 · 2 · 3 · 4 · 6 · 11 · 12 · 14 · 15 · 16) · **NOT_MET 5행**(5 부팅 온 · 7 · 8 · 9 덮개 밖 · 모달 · 10 RSS 설계 상한) · **보류 1행**(13 vm_sim — M4 마지막 빌드가 넘음).
- 게이트 효과 단서 둘: ⓐ 이 표의 ③은 **기준선** 자료 기준이다 — 게이트가 마지막 빌드의 기준 기기 값을 요구하면 16행 모두 UNDECIDABLE(저사양 2차 없음). ⓑ `judge_perf.py`는 `severity`를 **읽기만 하고 쓰지 않는다**(판정 값 · 종료 코드에 안 들어감 — 4 · 5 · 6 · 7 · 9행은 대조 코드도 없음) → `fail`로 바꿔도 지금은 아무 것도 바뀌지 않는다. 확정하려면 도구 고침(`budget` 넘음 + `fail` → 그 PT 판정 NOT_MET 또는 따로 줄)이 먼저다.
- `triangles` 14행 = 자산 검사 PB-T01(CI — 이미 실패 기준) · 런타임 측정과 무관 → 이번 확정 대상 밖.

## 5. 새 결함 후보(번호 · 상태는 Queen — 다음 BUG-0102)

- **C-P-1 — 저사양 기준선 온시작 부팅 6.06 s > 예산 5 s**(PERFORMANCE_PLAN §5.8 · REQ-PERF-013): RD-LOW-01 1차 BENCH-08 `engine_ms_at_menu` 온 6,055 (5,944–6,121, 5) · 냉 7,696 ms. 셸 `boot_ms` 1.0 s를 뺀 약 5.0 s가 셸 밖(엔진 시작 · 첫 씬 · 셰이더 — 나누지 않음). 지금까지 어느 보고서도 이 넘음을 적지 않았다(r1 2.4절에 처음 적음). 예산은 추정 · 경고라 결함이 아닐 수도 있다. 원인 분석 안 함 · 마지막 빌드 저사양 값 없음(M4 A/B 마지막 +6.7 %). 심각도 추정 하(한 번 기다림 · 기능 정상).
- (도구 몫 — 결함 아님) `severity` 미사용(4절 ⓑ) · `proc_cpu_pct_norm` 무딤(4절 16행).

## 6. 변경 요청 — `PHASE7_PLAN.md`(Queen 소유)

D-149/D-154로 하지 않은 약속이 남은 줄: 23(측정 횟수 "그 PC를 두 번") · 30("세션 두 번으로 묶고, 장시간은 2차에 밤으로") · 31("RD-LOW 값은 2차에서 확인") · **49**(단계 4 "기준 기기 2차 … soak(Windows PT-05) + compat") · 54(임계 경로 "사용자 2차 세션 + soak"). 103줄 진행 기록에 생략은 적혀 있다. 제안: 각 줄 끝에 "— D-149/D-154로 하지 않음(영향: 저사양 값 = 1차 기준선 · Windows soak · compat 미측정)"을 더함(지우지 않음).

## 7. Queen 질문

- **Q-P-1** MC-2 무효를 `pt01` · `pt03` · `pt05` · `pt06` 다른 칸에도 넓힐까(§3.1은 "판정 무효"라 모든 PT에 걸림)? RD-LOW · M2 `p7`은 실패 0이라 차이 없고, M1은 바뀔 수 있다.
- **Q-P-2** 표시 파일 방식(보관본 폴더 안 · 매니페스트 밖 · 폴더 해시 새 값과 옛 값 둘 다 적음)으로 됐나?
- **Q-P-3** PT-02 `overall` 필수 패치(3절)를 T2가 넣을지 Queen이 넣을지.
- **Q-P-4** C-P-1(부팅 온 6.06 s)을 결함으로 열지, 예산 확정 보류 목록으로만 둘지.
- **Q-P-5** 예산 확정(4절) — 확정 가능 10행을 이번에 `fail`로 올릴지(도구가 `severity`를 쓰게 하는 고침이 먼저), 사용자 결정이 필요한지.

## 8. 검사

- 판정기 시험: `test_judge_perf.gd` 24/24 PASSED(격리 홈 headless) · 기준 커밋 판정기로 돌리면 새 시험 FAILED(2절).
- R1 `docs/_shared/review/r1/run_all.py` 종료 0(`checks=192 passed=192 findings=0`) · R2 종료 0(`out/` 되돌림) · 추출기 `PLANNED_TESTS RESULT: PASS total=665 r4=pass` · E 게이트 `--evidence --phase 7` = `present=7 incomplete=0 not_run=3`(PERF-REPORT 3파일 모두 칸 빠짐 없음 — RD-LOW 보고서 포함).
- 더한 줄 검사(로컬 절대 경로 — 사용자 · 볼륨 · 임시 폴더 머리 · 로컬 사용자 이름 · 개인 메일 · 컴퓨터 이름) = 0.
- CI(커밋 `93416eea` · 깨끗한 트리) run `20261221T054820Z-93416ee-mjhi`: `CI_VERDICT RESULT: FAIL failed_checks=3` = **PR1 not_run · R3 not_executed=10 failed=0 · R5 BUG-0064(창 시험)** — 예상한 셋뿐. GdUnit testcase **1,948**(P7-M2 기준 1,947 + 새 시험 1) · 실패 0 · `required_tests.json` executed_passed 655 · R1 required 664 missing 0 · G1 dirty=False.
- 이 절과 보고서 문구 셋(2절 PT-01 예산 칸 · PT-04 `unstable_worst` 문장 · 2.4절 summarize 출처)은 CI 뒤 문서만 커밋.

---

# 후속(Queen D-157 · 사용자 D-158 — 병합 `d90bdaee` 뒤 같은 가지, `main` `dcb026b0` → `849a17e0`(D-158)으로 빨리 감기)

- 지시: ① 예산 확정(Q-P-5 · REQ-PERF-015) ② T2 변경 요청 중 TEST_PLAN 몫 · `p7m_archive.py` 경로 길이 ③ 추출기 · R1 · R2 · E 게이트 유지 · 메모 · 커밋(push 안 함). Godot은 공유 자물쇠(`<git 공통 폴더>/boko_windowed.lock`) 안에서만.
- 고친 파일: `tests/performance/budgets.json` · `tools/performance/judge_perf.py` · `tests/unit/tools/test_judge_perf.gd`(시험 1개 더함) · `tools/performance/p7m_archive.py` · `docs/quality/PERFORMANCE_PLAN.md`(0.6.6) · `docs/quality/TEST_PLAN.md`(0.7.33) · 이 메모.
- 고치지 않음: `tools/ci/**`(T2 — PT-02 `overall.verdict` 검사 · 모니터 선언 선택지는 T2가 같은 때에) · 보관본 · 보고서 · BRIEF · INDEX · PHASE7_PLAN.

## 9. 예산 확정(D-157 Q-P-5)

- `budgets.json`: 기준선에서 달성한 **10행 = `severity: fail`**(값 그대로) — 전환 세 행은 `transitions_ms`가 수만 두는 표(`load_budgets` · `p5_tables.py`가 수로 읽음)라 **옆 표 `transitions_severity`**를 더했다(§5.8 v0.6.0 "확정 때 심각도 칸을 더한다"). `runtime_budgets` 7행(`module_discover_ms` · `boot_to_menu_ms_cold` · `video_mem_mib` · `cpu_script_ms_p95` · `cpu_render_ms_p95` · `gpu_render_ms_p95` · `proc_cpu_pct_norm_median`) fail. 나머지 6행 warn 그대로. `note`에 확정 줄.
- `PERFORMANCE_PLAN` 0.6.6: §5.8 **확정 표 16행**(행마다 확정 값 · 심각도 · 기준선 값 · 근거 파일 링크 · 대조 코드 · 변경 이력) — warn 6행에 "확정 안 함 — 기준선 미달/보류 · P7 게이트 이름 지정 승인 목록(D-157)"(5 → BUG-0102 · 7~9 → BUG-0097 · 0098 · 0099). §1.3 예산 문단 확정 줄. §8 머리 "예산 대조" — 옛 문구 "`severity: fail`로 확정한 항목만 판정에 든다"를 D-157대로 바꿈(확정 예산 = PT 판정 밖 따로 대조 · 게이트 예산 실패 기준 = 그 대조). §5.8 예산 표 머리 · PT-01 통과 기준에 확정 표시.
- `judge_perf.py` — **확정 예산 대조**(PT 판정 · PT 줄 · 종료 코드 그대로):
  - 기준 기기 등급(`low` · `normal`) 실행만. `ref_dev`(M4) · `approx` 등은 `skipped_devices`(경고 열 그대로).
  - 대조 코드가 있는 명령만: `pt01`(전환 세 행 = 전환 예산 표 행 중앙값 · **BENCH-08** = `boot_to_menu_ms_cold|warm`(`engine_ms_at_menu` 중앙값) · `module_discover_ms`(`discover_cold.ms` 중앙값, 냉 · 온 부팅 중 나쁜 쪽) — BENCH-08은 PT-01 입력 밖 그대로 `excluded_runs`) · `pt03`(`rss_design_cap_mib` · `video_mem_mib`) · `pt06`(§1.3 다섯). #4 · #6은 결과 칸만으로 싸고 시험 가능해서 넣었다(사람 대조 아님). 단서: 부팅 값은 엔진 시계 — §1.2 정의(바깥 시계)보다 엔진 시작 전 몫만큼 짧다(런처 기록 없음 · §5.8 표에 적음).
  - 예산 × 기기 한 항목: 그 기기 행들 가운데 가장 나쁜 값 → MET · NOT_MET(넘는 행 하나라도) · NO_DATA(값 없음 — `미지원`이면 그 글). 행 범위 = 경고 열과 같음(품질 · 측정 · 배율을 가리지 않음 — RD-LOW `gpu_render` 최대 14.83은 ③ medium 여유 행).
  - 출력: `<cmd>.json` `budget_check` · `.md` 절 · 표준 출력 **PT 줄 앞** `BUDGET_CHECK: <상태> budget= value= max= unit= device= id= source=`(마지막 줄 = low PT 줄 규칙 그대로). warn 예산 · 다른 등급 = 줄 없음.
- 시험 `test_budget_check_fail_budgets_on_reference_classes_only`(1개): 저장소 `budgets.json` fail = 정확히 10행 · pt06(넘음 NOT_MET · 미지원 NO_DATA · vm_sim warn 줄 없음 · M4 줄 없음 · PT 줄 앞) · pt03(비디오 NOT_MET · RSS 설계 상한 warn 줄 없음) · pt01(전환 MET · NOT_MET · 자료 없음 NO_DATA · BENCH-08 냉 부팅 · discover MET · 온 부팅 warn 줄 없음 · PT01_RESULT 그대로) · fail 없는 예산 파일 = 줄 0.

### 9.1 다시 판정(세 보관본 — `build/scratch/p/rejudge2_P7/`, git 밖)

같은 입력 · 같은 `budgets.json`으로 `main` 판정기(`dcb026b0`)와 고친 판정기를 돌려 비교(`rejudge.py`의 작업 21개 그대로).

| 보관본 | 명령 | PT 줄 · 종료 코드 · 판정 JSON(`budget_check` 밖) | `BUDGET_CHECK` |
|---|---|---|---|
| RD-LOW(`…_p7_3f90687`) | pt01 · pt03 · pt04 · pt06 | 차이 **0** | **10줄 모두 MET · NOT_MET 0 · NO_DATA 0** — 전환 518.9 / 752.5 / 725.6 ms · 냉시작 부팅 7,696 ms · discover 197.2 ms · 비디오 72.85 MiB · script 2.949 · render 7.274 · gpu 14.83 ms · proc 12.5 % |
| M2(`2026-12-21_M4-DEV_P7`) | pt01 × 3 · pt02 · pt03 × 2 · pt04 · pt05 · pt06 | 차이 **0** | 줄 없음 — `skipped_devices` M4-DEV(`ref_dev`) |
| M1(`2026-12-20_M4-DEV_P7`) | pt01 · pt02 · pt03 × 2 · pt04 · pt05 · pt06 | 차이 **0** | 줄 없음 — 〃 |

## 10. TEST_PLAN 0.7.33 · 보관 경로 길이(D-157 · D-158)

- §4.1 창 게이트 확인 ② 모니터: 켜진 모니터 하나 · 선언한 게이트 모니터 크기와 정확히 같음(기본 2560×1440 — 선언 선택지는 T2가 `run_windowed_gate.sh`에 더함) · 아니면 `WAITING reason=monitor`(종료 5) · `monitor_changed` 경고 · **게이트 모니터 = 단일 1920×1080(사용자 D-158 — 기본 2560×1440) · UX-A03 3840×1080 · 1600×1200 · 1280×1024 창은 건너뜀(창 조건 — 이유 기록) · 그 크기는 headless UX-A08이 덮음**. 문구 = Queen 전갈 그대로 + D-158 "통과로 세지 않음"(`main` `849a17e0`까지 빨리 감음).
- C4 행에 `C4_paths`(`check_path_length.py` — 경고 검사) · C9 행에 PL1 · §4.2 **PL1 행**(PASS → pass · WARN → warn(실패로 세지 않음) · 표식 없음 · FAIL · 종료 ≠ 0 → fail · 단계 기록 없으면 검사 없음 · 230자 · v1.1 결과 파일 이름 줄인 뒤 fail — Q-T2-2 · 보관본 폴더 이름 그대로 — Q-T2-1).
- §5.6 `PT02` 칸 = `format` + **`overall.verdict`**(Q-P-3 — 검사 구현 T2).
- `p7m_archive.py`: 옮기기 전에 보관될 경로(목록 포함 · 저장소 기준 글자 수 — `check_path_length.py`와 같은 셈)가 230자(`--max-path`)를 넘으면 `P7M_ARCHIVE_PATH_OVER <n> <경로>`를 긴 순서로 찍고 **아무것도 쓰지 않은 채** 종료 1(`P7M_ARCHIVE: REFUSED …`). `--allow-long-paths` = 경고만 · 보관 폴더가 저장소 밖 = 재지 않음. 이 도구에는 시험이 없어(지시: "시험이 있으면") 손 확인만: 짧은 경로 = 목록이 고치기 전 도구와 같음(`script` 칸 빼고) · 긴 보관 폴더 = 2경로 287 · 234자 → 거절 · 폴더 안 생김 · `--allow-long-paths` = 경고 뒤 3파일 · 저장소 밖 = `skipped=outside_repo` · `--max-path 60` = 거절.

## 11. 후속 검사

- 판정기 시험(공유 자물쇠 안 · 격리 홈 headless): `test_judge_perf.gd` **25/25 PASSED**(새 시험 포함) · `main` 판정기로 바꿔 돌리면 새 시험만 FAILED(1/25) — 판별력 있음.
- 다시 판정: 9.1절(PT 줄 · 판정 JSON 차이 0 · RD-LOW `BUDGET_CHECK` 10줄 MET · M4 줄 없음).
- R1 `run_all.py` 종료 0(ALL PASS — D-158은 `849a17e0`까지 빨리 감은 뒤) · R2 종료 0(`out/` 되돌림) · 추출기 `PLANNED_TESTS RESULT: PASS total=665 r4=pass` · E 게이트 `--evidence --phase 7` = `present=7 incomplete=0 not_run=3`(그대로).
- 더한 줄 검사(로컬 절대 경로 · 로컬 사용자 이름 · 개인 메일 · 컴퓨터 이름) = 0.
- CI(커밋 `396f8bad` · 깨끗한 트리 · 공유 자물쇠 안) run `20261221T070921Z-396f8ba-mibt`: `CI_VERDICT RESULT: FAIL failed_checks=3` = **PR1 not_run · R3 not_executed=10 failed=0 · R5 BUG-0064(창 시험)** — 예상한 셋뿐 · PL1 **warn**(`max=255 limit=230 over=255` — 실패로 세지 않음). GdUnit testcase **1,949**(1,948 + 새 시험 1) · 실패 0 · orphans 0 · `required_tests` executed_passed 655 · R1 required 664 missing 0 · G1 dirty=False.
- 이 절은 CI 뒤 문서만 커밋.
