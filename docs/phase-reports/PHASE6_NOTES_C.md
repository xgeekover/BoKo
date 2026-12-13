# Phase 6 메모 — P6-C 콘텐츠 가지 (단계 1 — W4 s12 다시 만들기 · 바람방울 8 × 4월드) (작업자 메모, 정본 아님)

- 작업자: P6-C · 기준 = main `2103862`(`git merge-base --is-ancestor 2103862 HEAD` → OK) · 가지 `worktree-agent-a068073fe57c76d26` · **push 안 함** · **main에 병합하지 않음**(단계 2 — `core-v0.3.0` 태그 뒤 Queen이 월드마다 G-1′).
- 지시: `PHASE6_STEP1_BRIEF.md` 2절(공통) · 3.7절(P6-C) · 계약 = 단계 0 P6-S(`PHASE6_NOTES_S.md` — HubCollectible · N-S-03 음악 키) · DATA_MODEL v0.7.15 §8.2.2 HubCollectible · 앞선 콘텐츠 메모 `PHASE5_NOTES_C5.md`(Q-C5-6 · 탐색 도구).
- 소유: `modules/**`(가지에서만) · `docs/game-design/worlds/**` · `tools/development/content/**` · 이 메모. 계획 ID 배정 없음. 소유 밖은 고치지 않았다 — 7절 "변경 요청".
- 커밋 갈라 두기: 월드 커밋은 `modules/<id>/**`만, 짝 문서·도구·메모는 따로(10절 커밋 목록).

## 0. 진행 표

| # | 일 | 상태 |
|---|---|---|
| 0 | 시작 확인 · 읽기 | 끝 |
| 1 | W4 s12 다시 만들기(덫 스위치 · 손·만약 한도 · par · 기준 해답 · 힌트 · 함께 풀기 그대로) | 끝 — 1절 |
| 1a | 개념 필수성 확인(관찰 동치 탐색 + 새 변수 가족 탐색) | 끝 — 2절(확인 범위만 주장) |
| 1b | 제품 엔진 기준 해답 · 검증기 · s12를 쓰는 기존 화면·시나리오 시험 | 끝 — 5절 |
| 2 | 바람방울 8 × 4월드(`hub.collectibles` + 허브 마커) · 걸어서 닿는지 점검 도구 | 끝 — 3절 |
| 3 | `theme.music` = `core.music.*` | **못 함(기다림)** — P6-SN 키가 main에 아직 없음(`git log 2103862..main` 비어 있음) · 6절 |
| 4 | (Could) W1 루미 대화 훅 | 미룸 — 6절 |
| 5 | 짝 문서 4개 · 도구 · 메모 | 끝 |
| 6 | 끝 CI(`run_ci.sh --phase 6`, 깨끗한 커밋 트리 `f4685ae`) | 끝 — 5절 18(FAIL = 예상한 넷: CU1 · PR1 · R1 · R3, `failed` 0) |

## 1. W4 s12 다시 만들기 (`modules/space_adventure/stages/s12.json` — 짝 문서 4.12절)

| 항목 | 전(v0.3.2) | 후(P6-C) |
|---|---|---|
| 보드 | 7×6 · 덫 없음 | 8×6 · 켜진 덫 스위치 셋(누르면 이어진 다리가 접힘) |
| 바람 | 장치 넷(`device`) | 꺼진 스위치 넷(홀수 번 · 덫은 짝수 번 — 손 횟수를 고르게 늘리는 풀이를 막음) |
| 목표 | `activate_all device` ∧ 보석 ∧ `reach` [4,2] | `activate_all switch` on(새 칩 키 `goal.switches_on`) ∧ 보석 ∧ `reach` [1,2] |
| 팔레트 | 30종 전부 · `max_blocks` 18 | 23종(기다리기·될 때까지·만약-아니면·곱하기·비교 셋 뺌) · `max_blocks` 19 · `block_limits {interact: 1, if: 1}` · `max_variables` 1 |
| par | 16 / 35 | **17 / 35**(돌기를 함수 밖 두 고리로 — 오른쪽 셋 · 왼쪽 둘) |
| 기준 해답 | par · fail_no_door | `par` 17/35 ★3 · `tail_call` 17/34 ★3 · `fail_hand_always` `fell_void` · `fail_item_only` `fell_void` |
| 힌트 | 3 | 3(다시 씀 — ① 덫·다리 칸 빛남 `for_failure_codes [fell_void]` ② 함수 만들기·또는·변수 바꾸기 ③ 앞 4블록) |
| 그대로 | — | `solve_together` 노바 · 명령 상한(105) · 보상 · 미션 m04 · 학습 목표 셋 · 제목 · 성공 문장 |
| 별보석 | 4 | **4 그대로 → `core.ach_gems_all` count 44 그대로**(Queen에 알림 — 바꿀 것 없음) |

- 로캘(ko·en): 브리핑 · 힌트 3 · 새 키 `space_adventure.stage.s12.goal.switches_on` 1(137 → 138키). `check_module_texts.py modules/space_adventure` = PASS keys=138 violations=0.
- 설계 과정: scratch `build/scratch/c/s12/v1.py`~`v3.py`(앞 두 판은 설계 중 버림 — 지금 판 = v3, 만든 대본 `make_s12.py`가 모듈 파일을 씀).

## 2. 개념 필수성 확인 (W4 s12 — 도전 스테이지 · 짝 문서 5.2.1절)

두 갈래로 봤다 — 판정 모형 = boko_sim(제품 엔진과 무작위 2,100개 끝 상태 대조 어긋남 0 — P5-C5), 찾은 것은 제품 엔진으로 다시 확인할 것(이번에는 찾은 것 0).

**(가) 관찰 동치 전수 + 맨 위 넓히기**(`concept_search.py` — `run_concept_plan.py --only w4_s12 --jobs 2`, 목록 두 줄 · U = 74,112 전부 · `--max-states 80000`)

| 줄 | 뺀 블록 | 결과 | 전수 끝난 크기 | 맨 위 문장 ≤ / 끝남 | 함수 가족 | 탐색 밖 | 시간 s / 상한 |
|---|---|---|---|---|---|---|---|
| `w4_s12_logic` | 논리 셋 | INCOMPLETE(찾은 것 없음) | 3 | 4 / 끝 | INCOMPLETE body ≤ 2 tried=714 | 변수·계산 5 | 886.1 / 2100 |
| `w4_s12_func` | 함수 만들기·부르기 | INCOMPLETE(찾은 것 없음) | 3 | 4 / 끝 | — | 변수·계산 5 | 285.2 / 1740 |

- 크기 4는 시간 상한 전에 사상 저장 상한(2,500 MB)에서 멈췄다. 설계 중(v3 — 모듈 파일과 보드·엔티티·팔레트·목표·par 같음 확인) 같은 문법으로 돈 결과도 같았다(`v3_nologic.log` 802.1 s · `v3_nofunc.log` 201.1 s — 크기 3 · 맨 위 4 · 없음).

**(나) 변수 가족 정확 실행**(`variable_family_search.py` — 커밋된 판으로 다시 돎, 가족마다 상한 900 s)

| 뺀 블록 | 가족 | 범위 | 시도 | 찾음 | 끝 |
|---|---|---|---|---|---|
| 논리 셋 | A(par main · f1 칸 몸체 전부) | 몸체 ≤ 7블록 전부 | 4,049,418 | 0 | 끝(380.9 s) |
| 논리 셋 | A1(함수 없는 한 고리) | 몸체 ≤ 5블록 전부 × a0 1..9 × d ±1 × n 4..6 × 돌기 0/왼/오 | 4,944,564 | 0 | 끝 |
| 논리 셋 | B(f1 짧은 몸체 33 고정 · main 토큰 줄 다익스트라) | 몸체 33 모두 **총 ≤ 11블록**까지 전부(시간 조각이 끊음 — 미완) | 110,106,266 | 0 | INCOMPLETE(1573.6 s) |
| 함수 둘 | A1 | 몸체 ≤ 5블록 전부 | 4,963,518 | 0 | 끝(347.1 s) |
| 함수 둘 | C(한 고리 돌기 셈) | par 칸 몸체 + 몸체 ≤ 2블록(16개) 전부 × e1·e2 = 숫자 0..4 또는 v 식(연산 ≤ 1, 48개) × 돌기 둘 × a0 1..9 × d ±1 × n 5..6 | 2,654,208 | 0 | 끝(176.0 s) |
- 첫 판(몸체 ≤ 5 · 고리 몸체 ≤ 4)도 같았다: 논리 없이 A 30,522 · A1 407,268 · B 89,545,160(몸체 33 모두 총 ≤ 11블록 — 그때 판은 시간 조각이 끊은 B를 NONE으로 적어서 지금 판은 INCOMPLETE로 적게 고침) · 함수 없이 A1 407,754 · C 11,819,664(몸체 71/2518 — 첫 몸체 = par 칸 몸체는 끝) — 모두 0.
- 판별력(옛 s12 `old_s12.json`, 같은 도구): A 18 · A1 4(최소 8블록 — P5 10블록 반례의 `v1 += −1` 판) · B 4(10블록 ★2) · C 44(13블록) FOUND.
- **주장 수준**: "필수(확인 범위)"(P5-C5 Q-C5-5 꼴 — 전수 ≤ 3 · 맨 위 문장 ≤ 4 + 변수 가족 위 범위) + 함수 쪽은 가족 C 꼴 전부에 대한 논증(짝 문서 5.2.1절). 그 밖(맨 위 문장 5블록 이상 · 가족 밖 변수 꼴)은 주장하지 않는다 → Queen Q-C-1.

## 3. 바람방울 8 × 4월드

- 형식: world.json `hub.collectibles` 8줄(`<module>.bell_01`~`bell_08` · 코인 5) · `marker` = 허브 씬 루트에서 본 경로(W1·W2·W4 `Bell0N` · W3 `WindBellSpots/BN`). 마커 = Marker3D · 단위 기저 · 스크립트·`groups=` 없음.
- 높이 가정(N-C02): 바람방울 메시는 원점 = 고리(방울은 아래로 매달림)라 마커를 서는 면 위 약 1.3 m에 둔다. 줍는 거리는 P6-EX가 정한다 — 점검은 "수평 ≤ 0.8 m · 마커가 서는 면 위 0.3~1.8 m"로 잡았다(7절 변경 요청 1).
- 점검 도구 `tools/development/content/bell_spot_check.gd`(새 — SceneTree 대본, presentation 클래스 이름을 쓰지 않고 노드 API·`call()`만): 제품 허브를 띄워(`--state=initial` 새 저장 / `final` 네 섬 완료 저장) 플레이어 캡슐(반지름 0.3 · 높이 0.9 · 오르기 0.3 · 점프 1.1 · 경사 46°)로 0.5 m 격자의 서는 면을 만들고 생성 지점에서 걷기·떨어지기·점프로 넓힌 뒤, 마커마다 ① 노드 있음 ② 방울이 묻히지 않음(반지름 0.25 구) ③ 닿는 서는 면이 있음을 본다. `visible_when`이 아직 아닌 방울은 숨김(참고로 지금 닿는지 적음).
- 판별력: 고치기 전 W2 4개(Bell01·04 서는 면 없음 · Bell02·03 닿지 않음) · W3 5개(B1·B3·B5·B7 땅에 묻힘 · B2 섬 밖)를 FAIL로 잡았다.

| 월드 | 마커 | 바꾼 것 | 처음 상태 | 완료 상태 |
|---|---|---|---|---|
| W1 | `Bell01`~`Bell08` 새로 | 짝 문서 표 자리 — Bell02(빵집 지붕 → 빵집 뒤) · Bell07(바위 기둥 → 나무 T3·T4 틈) · Bell08(매달린 바위 → 남쪽 가장자리 바위 L4)는 허브에 그 지형이 없고 소품을 더할 수 없어(`test_w1_hub_scene.gd` props = P4-W 제안 28) 바꿈 · `bell_06` `visible_when` m03(전망대 섬 — 다리) | PASS 7 + 숨김 1 | PASS 8 |
| W2 | 있던 `Bell01`~`Bell08` | Bell01~04(탑 꼭대기 옆 y 5.6 · 홀 지붕 y 4.8 · 선반 위 · 충전기 위)를 땅 위 숨은 자리로 | PASS 8 | PASS 8 |
| W3 | 있던 `WindBellSpots/B1~B8` | B1·B3·B5·B7 y 0 → 고리 높이 · B2 섬 밖 (19, 0.6, 13) → (20, 1.3, 9.5) · 안개 셋 `visible_when` = 안개가 걷히는 조건 그대로(B5 m01 · B6 m02 · B7 s09) | PASS 5 + 숨김 3 | PASS 8 |
| W4 | `Bell01`~`Bell08` 새로 | 새 설계(망원경 뒤 · 칠판 뒤 · 훈련장 서쪽 · 서·남서·동 가장자리 · 정거장 뒤 · 배와 둥지 사이) | PASS 8 | PASS 8 |

- 숨김 참고: W1 bell_06은 처음 상태에서 닿지 않음(끊긴 다리 — 의도대로). W3 B5·B6은 안개 껍질이 걸음을 다 막지 않아 처음 상태에서도 닿는 자리지만 `visible_when`이라 보이지 않는다 · B7은 닿지 않음.
- 업적 `core.ach_bells_all` 32 = 8 × 4 그대로.

## 4. 도구 (`tools/development/content/**`)

- **새 `variable_family_search.py`**: `concept_search.py`가 열거하지 않는 변수·계산 블록(`unsearched=`)을 쓰는 반례 가족을 boko_sim 정확 실행으로 본다(찾은 것은 제품 엔진으로 다시 확인할 것). 가족 A(par main 그대로 · f1 반복 몸체 전부 바꿈) · A1(함수 없는 한 고리 `v←a0; 반복 n{반복(v){B}; T; v+=d}`) · B(f1 짧은 몸체 고정 · main 토큰 차례 다익스트라 — 보드 × v × 명령 수 상태, 깊은 복사 없이 상태 넣고 빼기) · C(한 고리 돌기 셈 `반복(e2){돌기}`). 종료 코드 0 NONE · 1 FOUND · 3 INCOMPLETE. 판별력 = 옛 s12(`build/scratch/c/s12/old_s12.json`)에서 A 18 · A1 4(P5의 10블록 반례 꼴 재현) · B 4(10블록 ★2 — 함수 꼴) · C 44(13블록) FOUND.
- **새 `bell_spot_check.gd` + `.uid`**: 3절.
- `run_concept_plan.py`: 줄마다 `max_states`(상태 공간이 기본 60,000보다 큰 스테이지 — s12 = 74,112) 넘김 한 줄.
- `concept_plan.json`: `w4_s12_info_logic`(참고) → `w4_s12_logic`(또는) · `w4_s12_func`(함수) 두 줄.

## 5. 실제로 돌린 명령과 결과 (worktree 뿌리)

| # | 명령 | 결과 |
|---|---|---|
| 1 | `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --module space_adventure`(제품 엔진 — s12 바꾼 뒤, 커밋된 트리에서 다시 돌림) | `REFSOL_SUMMARY stages=12 solutions=33 errors=0 expect_mismatch=0 check_errors=0`(전 31 → 33) · s12 `par` 17/35 끝 [1,2] · `tail_call` 17/34 · `fail_hand_always` `fell_void` · `fail_item_only` `fell_void` · `REFSOL_CHECK space_adventure.s12 errors=0 warnings=0` |
| 2 | `python3 -I tools/development/content/check_module_texts.py modules/space_adventure` | PASS keys=138 violations=0 |
| 3 | `tools/ci/check_modules.sh --all --profile full --out build/scratch/c/modval2.json`(s12·바람방울 뒤) | `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 … errors=0 warnings=5 stages_solved=44 checks=157` — 경고 = `WORLD_UNKNOWN_FIELD` collectibles 4(Core 0.2.2 — 예상) + W1 s01 `STAGE_PALETTE_INCONSISTENT`(전부터) |
| 4 | `tools/ci/run_tests.sh --report-dir res://build/scratch/c/gd_s12 --add <s12를 쓰는 세 suite>`(`test_p5_f2_w4_keyboard.gd` · `test_p5_f2_chip_keyboard.gd` · `test_w2_w4_playthrough.gd`) | 15 testcase · 0 errors · 0 failures · `P5F2_KBD space_adventure.s12 keys=450 mouse=0 ok=true stars=3` · `P5F2_RB06 s12 … 0%→100%`(칩 11) · `W2W4_PLAY RESULT: world=space_adventure stages=12 … stuck=0 errors=0` |
| 5 | `tools/ci/run_tests.sh --report-dir res://build/scratch/c/gd_hub --add res://tests/module --add res://tests/unit/presentation/explore_props --add res://tests/integration/explore --add res://tests/unit/presentation/explore --add res://tests/integration/module` | 43 suite · 230 testcase · 0 errors · 0 failures(`test_w1_hub_scene.gd` props 28 · `test_w1_hub.gd` 포함) |
| 6 | `build/scratch/c/bells/run.sh <module> <initial·final>` × 8(= `tools/ci/g --headless --path . --script res://tools/development/content/bell_spot_check.gd -- --module=<id> --state=<s> --only-module=<id> --start=hub --dev-save --unlock-all --no-deps`, 격리 HOME) — 커밋된 트리에서 다시 돌림 | 8/8 `BELL_SPOT RESULT: PASS`(3절 표) |
| 7 | `godot --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=656 errors=0` |
| 8 | `tools/ci/check_layers.sh` · `tools/ci/check_brand.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=753` · `BRAND_CHECK RESULT: PASS hits=0` |
| 9 | `python3 docs/_shared/review/r1/run_all.py` | 종료 0 · `R1 ALL PASS`(192) — 처음 1건(ID-GOAL-USAGE: W4 4.12절 **목표** 줄에 칩 키를 백틱으로 씀)을 고친 뒤 |
| 10 | `python3 docs/_shared/review/r2/run_all.py` | 종료 0 · 글자 수 검사 58 위반 0 · 출력 `req_coverage.json`·`text_length.json`(W1 문서 줄 번호만 바뀜)은 되돌림 |
| 11 | `python3 tools/ci/extract_planned_tests.py` | `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |
| 12 | `bash tools/ci/check_core_untouched.sh --list tools/ci/check_core_untouched.json`(미리 봄) | `CORE_UNTOUCHED_LIST RESULT: FAIL merges=4 pass=4 fail=0 … undeclared=<월드 커밋 4>` — 가지의 월드 커밋은 아직 G-1′ 병합이 아니라서(단계 2에 Queen이 no-ff 병합 + 목록 줄 → declared). 예상 |
| 13 | `build_w1_doc.py` · `w2_doc.py`(생성기 다시 돌림) | 손으로 고친 W1·W2 문서와 바이트 같음 |
| 14 | `python3 -I tools/development/content/run_concept_plan.py --only w4_s12 --jobs 2 --out build/scratch/c/concept` | `CONCEPT_PLAN_SUMMARY checks=2 found=0 none=0 incomplete=2 errors=0`(2절 (가)) |
| 15 | `python3 -I tools/development/content/variable_family_search.py --stage modules/space_adventure/stages/s12.json --without logic_and,logic_or,logic_not --family A,A1,B --body-max 7 --loop-body-max 5 --time-s 900` | `VARIABLE_FAMILY RESULT: INCOMPLETE … found=0 time_s=1573.6`(B만 미완 — 2절 (나)) |
| 16 | 같은 도구 `--without function_define,function_call --family A1 --loop-body-max 5` · `--family C --loop-body-max 2 --expr-ops 1` | `NONE … found=0 time_s=347.1` · `NONE … found=0 time_s=176.0` |
| 17 | 같은 도구 판별력(옛 s12 `build/scratch/c/s12/old_s12.json`) | `FOUND` — A 18 · A1 4 · B 4 · C 44 |
| 18 | `tools/ci/run_ci.sh --phase 6`(깨끗한 커밋 트리 `f4685ae` · run `20261213T025820Z-f4685ae-85ur`) | 끝 줄 `CI_VERDICT RESULT: FAIL failed_checks=4` = CU1 · PR1(`not_run`) · R1(`required=663 missing=9` — 다른 작업자 ID 6 + IT-SL-07·08·SCN-06, 내 배정 ID 없음) · R3(`not_executed=9 failed=0` — 창 모드). `required_tests.json` `failed` = **0**. V3(`CHECK files=656 errors=0`) · V6(xml=1665 static=1665) · V11(summary=1665 xml=1665) · V12(C6 실패 0) · L1 · T1 · PI · M1~M7(M3·M6 `MODULE_VALIDATOR … errors=0 warnings=5 stages_solved=44`) · S1(`reference_solution_cases_passed` 44) · G1(dirty=False) PASS — 기존 testcase 1,665 모두 통과. **CU1** = `CORE_UNTOUCHED_LIST RESULT: FAIL merges=4 pass=4 fail=0 … undeclared=971c31c,ea09573,6c813f0,16d1d4c` — 이 가지의 월드 커밋 넷이 G-1′ 병합(no-ff + 목록 줄)이 아닌 일반 커밋이라서(5절 12와 같음 — 단계 2 Queen 병합 뒤 declared) |

## 6. 못 한 것 · 미룬 것

- `theme.music`(N-S-03 키 `core.music.island`·`factory`·`forest`·`space`): P6-SN 키가 main에 들어오지 않았다(기준 `2103862` 뒤 main 커밋 0) → 넣지 않음. 들어오면 main을 가지에 병합하고 월드 커밋 넷에 한 줄씩.
- `minimum_core_version` 0.3.0 · `module_version` 올림: 단계 2(Queen 지시 뒤). 그 전까지 Core 0.2.2 검증기는 `hub.collectibles`를 `WORLD_UNKNOWN_FIELD` 경고(월드마다 1)로 무시한다(R-5 — 바람방울이 조용히 안 보임).
- (Could) W1 루미 대화 훅: 모듈 스크립트라 Queen 승인·로드 전 검사 대상 — Could이고 s12·바람방울(Must)을 먼저 끝내느라 이번 단계에서 미룸.

## 7. 변경 요청 (소유 밖 — 고치지 않음)

1. **P6-EX(허브 줍기)**: 줍는 자리 = 마커 전역 위치(DATA_MODEL §8.2.2). 이 가지의 마커는 방울 고리 높이(서는 면 위 0.3~1.8 m, 대부분 1.3 m)이고 서는 면은 수평 0.8 m 안에 있다 — 줍는 판정이 "수평 거리 + 높이 창"(예: 수평 ≤ 0.8 m · 높이 차 ≤ 1.8 m)이면 맞고, 3D 구 반지름 0.8 m이면 1.3 m 높이 마커는 닿지 않는다. 판정 규칙을 정하면 알려 주면 마커 높이를 맞춘다(`bell_spot_check.gd`의 `PICK_H`·높이 창 상수만 바꾸면 다시 점검).
2. **GAME_DESIGN 소유자**: 5.1절 원칙 4 끝 문장("W4 s12 … 함수·논리 없이도 풀린다 … Phase 6 콘텐츠 후보")과 5.3절 배치표 아래 "함수 재사용 → W4 s12(… 필수는 아님, Phase 6 콘텐츠 후보)"가 옛 판 사실이다 → 단계 2 병합 때 "v0.3.3 다시 만듦 — 확인 범위 = W4 짝 문서 5.2.1절"로.
3. **P6-EX·P6-T(엔딩 대리 점검 대본이 있으면)**: s12 기준 해답이 바뀌었다(par 17/35 · 도착 [1,2]). 기존 `test_p5_f2_w4_keyboard.gd`(s12 키보드만 ★3)·`test_p5_f2_chip_keyboard.gd`(RB-06 칩 노출)·`test_w2_w4_playthrough.gd`는 이 가지에서 통과(5절) — 기준 해답 `par`를 읽어 쓰므로 고칠 것 없음.

## 8. 정본과 다르게 한 곳 · 내가 정한 것 (N-C)

- **N-C01** s12 팔레트를 30종 → 23종으로 줄임(도전 스테이지의 "30종 전부"에서 벗어남 — 원칙 3 예외, 짝 문서 1절 표). 까닭 = `만약-아니면`·`될 때까지`·곱하기·비교가 있으면 한 고리 안에서 돌기를 고르는 길이 열린다.
- **N-C02** 바람방울 마커 = 고리 높이(서는 면 위 약 1.3 m) · 줍는 거리 가정 = 7절 1.
- **N-C03** s12 바람 = 장치 → 스위치(목표 `activate_all switch` + 모듈 칩 키 — Core 기본 요약 "장치 모두 켜기"가 맞지 않음).
- **N-C04** par 16 → 17 · `max_blocks` 18 → 19 · 보드 7×6 → 8×6 · 도착 [4,2] → [1,2](브리프 "par … 그대로"는 함께 풀기·명령 수만 그대로 — 블록 하나는 돌기를 함수 밖으로 뺀 값).
- **N-C05** W1 Bell02·07·08 자리 풀이를 바꿈(3절 표) · W2 Bell01~04 · W3 다섯 마커 옮김.

## 9. Queen 결정 요청

- **Q-C-1** s12 개념 필수성 주장 수준: 2절 표대로 "논리(또는) · 함수 — 필수(확인 범위)"로 짝 문서에 적었다(P5-C5 Q-C5-5 선례 — 전수 ≤ K + 맨 위 문장 ≤ K+1 + 변수 가족 정확 실행). 도전 스테이지라 주장 없이 "참고"로 낮출지.
- **Q-C-2** 줍는 거리(7절 1)를 P6-EX와 맞출 때까지 마커 높이 1.3 m를 그대로 둘지.

## 10. 커밋 (가지 `worktree-agent-a068073fe57c76d26`)

| 무리 | 커밋 | 경로 |
|---|---|---|
| W4 `space_adventure` | `16d1d4c` s12 다시 만들기 + 바람방울 8 | `modules/space_adventure/**`만(stages/s12.json · locales ko·en · world.json · scenes/hub.tscn) |
| W1 `adventure_island` | `6c813f0` 바람방울 8 | `modules/adventure_island/**`만(world.json · scenes/hub.tscn) |
| W2 `robo_factory` | `ea09573` 바람방울 8 + 마커 넷 옮김 | `modules/robo_factory/**`만 |
| W3 `mystery_forest` | `971c31c` 바람방울 8 + 마커 다섯 고침 | `modules/mystery_forest/**`만 |
| 짝 문서 | `ae82e0c` W1 · `d9a76e9` W2 · `dfa5dea` W3 · `c7cae22` W4 | `docs/game-design/worlds/**`만(W1·W2 생성 원본 `sim/w1_*`·`sim/w2_*` 포함) |
| 도구 | `a38b338` | `tools/development/content/**`만 |
| 메모 | 이 파일 | `docs/phase-reports/PHASE6_NOTES_C.md`만 |

- 월드 커밋은 서로 독립(같은 파일 없음) — Queen이 단계 2에 월드마다 cherry-pick/가지로 옮겨 no-ff G-1′ 병합할 수 있다. 그때 `minimum_core_version` 0.3.0 · `module_version` 올림 · (SN 키가 있으면) `theme.music`을 그 월드 커밋에 더한다.
