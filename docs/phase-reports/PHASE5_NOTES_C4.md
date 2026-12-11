# Phase 5 메모 — P5-C4 별항구 Space Adventure 콘텐츠 (단계 1a, 가지에서만) (작업자 메모, 정본 아님)

> 지시: Queen → P5-C4(2026-12-11) + D-097 전달(P5-V 병합 — 가지에 `main` 병합 `32d035e`). 읽은 것: `PHASE5_STEP1_BRIEF.md` §1·§2.5 · `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE5_PLAN.md`(부록 C Q-P5-10 · 위험 REQ-WORLD-015 (c)) ·
> `docs/_shared/BRIEF.md` D-072·D-073·D-093~D-096 · `PHASE5_SURVEY_STRUCTURE.md` A.4 · 짝 문서 `docs/game-design/worlds/space_adventure.md` v0.2 ·
> GAME_DESIGN 2.4·3.6·4.2.1·5·7·8.5·9.8절 · DATA_MODEL 5·7·8·9절 · `PHASE5_NOTES_S.md` 4절 · W1 본보기 `modules/adventure_island/**` · `PHASE4_NOTES_C.md` · `PHASE4_NOTES_H.md` ·
> CODING_ENGINE 8절 · 제품 코드(PaletteSpec · ProgramValidator · 편집기 변수 만들기 · CutsceneFacade · ModuleValidator 범주 검사 · `tools/development/text_limits.json`).
> 기준 커밋 `beddddf`(조상 확인 참). 계획 ID 없음. **병합하지 않는다**(단계 2 — W2 → W3 → W4, Queen).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | HEAD = `beddddf`, 작업 트리 깨끗 |
| 1. 첫날 — 완전 명세 12 스테이지 + 제품 엔진 재대조 | 완료 | 2절. 첫 실행 어긋남 2종(콘텐츠 형식 — 엔진 의미 규칙 아님) → 고침 → 31/31 일치 |
| 2. 개념 필수성(전수 탐색) | 완료 | 3절. **Phase 0 스케치·점검의 빈틈**(감지 반복 풀이)을 찾아 팔레트·보드 재설계 → 반례 0 |
| 3. world.json · manifest · 허브 자리 씬 · props · state_props | 완료(**동결 대기**) | 4절 · 7절 |
| 4. 문장 ko·en 135키 | 완료 | `check_module_texts.py` PASS |
| 5. 2D 그림 4 | 완료 | 자체 그림(글자 없음) |
| 6. 엔딩 컷신 훅 | 완료(**Queen 승인 대기**) | `scripts/ending_cutscene.gd` |
| 7. 짝 문서 v0.3 · 시뮬레이터 | 완료 | `space_adventure.md` · `sim/w4_verify.py` · `sim/w4_search.py` · `gen_worlds.py`(W4 건너뜀) |
| 8. CI | 완료 — 실패는 모두 대기 분류 | 8.1절 |
| 9. 전달 반영(D-097 · C2 · WB) | 완료 | 10절 |

## 2. 첫날 — 기준 해답 제품 HeadlessRunner 재대조

- **입력**: 이 작업의 스테이지 JSON 12(완전 명세 — 설계 원본은 scratch 생성 스크립트, 커밋 = JSON). 기준선 = 같은 파일을 Phase 0 Python 시뮬레이터로 돌린 결과(`docs/game-design/worlds/sim/w4_verify.py` → `sim/out/w4_verify.json`). W4는 Phase 0 기준선이 4 스테이지(s01·s02·s05·s07)뿐이고 그것도 스케치 DSL이라, **스케치를 데이터로 옮긴 뒤 같은 데이터로** 두 엔진을 돌렸다.
- **경로(제품 코드 그대로 — 도구는 W1 것을 읽기만, 인수로 폴더 지정)**: `run_reference_solutions.gd --stages res://modules/space_adventure/stages/`(ExecutionLimits.merge → HeadlessRunner → StageEvaluator) · `compare_baseline.py <엔진> --baseline docs/game-design/worlds/sim/out/w4_verify.json`. 대역·Mock 없음. 별은 대조하지 않음(블록·명령이 같으면 같다 — Python 별은 기준선에 있음).
- **첫 실행(어긋남)**: 31 해답 중 17 일치 · **14 = 엔진 `internal_error`(`program_invalid`)** — Python은 모두 실행됨.

| 스테이지 | 해답 수 | 엔진 사유 | 원인(분류) | 고친 것 |
|---|---|---|---|---|
| s01 | 2 | `too_many_functions` | **콘텐츠 형식**: PaletteSpec 기본 `max_functions` = 팔레트에 `function_define`이 있을 때만 1(`palette_spec.gd` FUNCTION_BLOCKS) — s01은 정의를 잠긴 시작 블록으로만 주므로 0 → 잠긴 정의 1개가 초과. DATA_MODEL 7.6절 "함수 블록이 있으면 1"은 둘 다로 읽힌다 | s01 `palette.max_functions: 1` 명시(검증기 경고 `STAGE_PALETTE_INCONSISTENT` 1건 — 정의를 팔레트 밖 잠긴 블록으로 주는 의도, CODING_ENGINE 4절 373줄 "불일치는 경고") |
| s05 · s06 · s08 · s09 | 12 | `unknown_variable` | **콘텐츠 형식**: 미리 만든 변수(`palette.preset_variables`)를 프로그램 `variables`에 선언하지 않음 — 편집기는 `ProgramModel.empty(preset_variables)`로 선언해 두고, 검증기는 선언 없는 참조를 거부. Python Runner는 팔레트에서 바로 채워 돌렸다 | 기준 해답 프로그램에 그 변수 선언(초기값 = 팔레트 값) |

  - 둘 다 **Python 검증기(`boko_sim.validate_program`)에 없는 검사**이고 CODING_ENGINE 8절 의미 규칙(이동·감지·연료·목표)과는 무관 — 엔진 결함 아님으로 보고 고쳤다(Queen 확인 요청 Q-C4-1). 시뮬레이터 공유 파일의 규칙은 바꾸지 않았다(바꾸려면 Queen 결정).
- **고친 뒤(같은 날)**: 31/31 일치. 그 뒤 3절 재설계(팔레트·보드)마다 다시 돌림 — **마지막 결과 = 아래 표**.

**마지막 대조(커밋 뒤 스테이지 — 아래 8절 명령)**: `BASELINE_COMPARE rows=31 match=31 mismatch=0 missing=0` — 성공 여부·실패 코드·블록·명령 31/31 같고, 참고 칸(끝 칸·경고 수)도 31/31 같다.

| 스테이지 | 해답 | 기준선 (성공·실패 코드·블록·명령) | 제품 엔진 (성공·실패 코드·블록·명령) | 경고(엔진) | 일치 | 참고: 끝 칸·경고 수 |
|---|---|---|---|---|---|---|
| s01 | `par` | 성공 · — · 8 · 10 | 성공 · — · 8 · 10 | 0 | ✅ | 같음 [7, 1]/[7, 1] · 0/0 |
| s01 | `fail_no_walk` | 실패 · goals_not_met · 7 · 9 | 실패 · goals_not_met · 7 · 9 | interacted_nothing,interacted_nothing | ✅ | 같음 [6, 1]/[6, 1] · 2/2 |
| s02 | `par` | 성공 · — · 15 · 29 | 성공 · — · 15 · 29 | 0 | ✅ | 같음 [9, 1]/[9, 1] · 0/0 |
| s02 | `fail_last_port` | 실패 · goals_not_met · 14 · 24 | 실패 · goals_not_met · 14 · 24 | 0 | ✅ | 같음 [9, 1]/[9, 1] · 0/0 |
| s03 | `par` | 성공 · — · 12 · 36 | 성공 · — · 12 · 36 | 0 | ✅ | 같음 [4, 0]/[4, 0] · 0/0 |
| s03 | `fail_turn_right` | 실패 · fell_void · 12 · 17 | 실패 · fell_void · 12 · 17 | 0 | ✅ | 같음 [4, 7]/[4, 7] · 0/0 |
| s04 | `par` | 성공 · — · 13 · 20 | 성공 · — · 13 · 20 | 0 | ✅ | 같음 [2, 1]/[2, 1] · 0/0 |
| s04 | `fail_plain_walk` | 실패 · goals_not_met · 13 · 19 | 실패 · goals_not_met · 13 · 19 | 0 | ✅ | 같음 [2, 1]/[2, 1] · 0/0 |
| s05 | `par` | 성공 · — · 5 · 35 | 성공 · — · 5 · 35 | 0 | ✅ | 같음 [6, 8]/[6, 8] · 0/0 |
| s05 | `fail_no_change` | 실패 · fell_void · 4 · 5 | 실패 · fell_void · 4 · 5 | 0 | ✅ | 같음 [3, 3]/[3, 3] · 0/0 |
| s06 | `par` | 성공 · — · 8 · 24 | 성공 · — · 8 · 24 | 0 | ✅ | 같음 [0, 5]/[0, 5] · 0/0 |
| s06 | `fail_no_refuel` | 실패 · out_of_fuel · 7 · 4 | 실패 · out_of_fuel · 7 · 4 | 0 | ✅ | 같음 [5, 0]/[5, 0] · 0/0 |
| s06 | `fail_add_one` | 실패 · fell_void · 8 · 9 | 실패 · fell_void · 8 · 9 | interacted_nothing | ✅ | 같음 [6, 0]/[6, 0] · 1/1 |
| s07 | `par` | 성공 · — · 8 · 35 | 성공 · — · 8 · 35 | 0 | ✅ | 같음 [4, 2]/[4, 2] · 0/0 |
| s07 | `fail_no_shrink` | 실패 · fell_void · 5 · 15 | 실패 · fell_void · 5 · 15 | 0 | ✅ | 같음 [7, 0]/[7, 0] · 0/0 |
| s08 | `par` | 성공 · — · 9 · 16 | 성공 · — · 9 · 16 | 0 | ✅ | 같음 [10, 1]/[10, 1] · 0/0 |
| s08 | `less_than` | 성공 · — · 9 · 16 | 성공 · — · 9 · 16 | 0 | ✅ | 같음 [10, 1]/[10, 1] · 0/0 |
| s08 | `fail_no_count` | 실패 · fell_void · 8 · 18 | 실패 · fell_void · 8 · 18 | 0 | ✅ | 같음 [11, 1]/[11, 1] · 0/0 |
| s09 | `par` | 성공 · — · 12 · 40 | 성공 · — · 12 · 40 | 0 | ✅ | 같음 [0, 0]/[0, 0] · 0/0 |
| s09 | `equal_eight` | 성공 · — · 12 · 40 | 성공 · — · 12 · 40 | 0 | ✅ | 같음 [0, 0]/[0, 0] · 0/0 |
| s09 | `with_function` | 성공 · — · 14 · 40 | 성공 · — · 14 · 40 | 0 | ✅ | 같음 [0, 0]/[0, 0] · 0/0 |
| s09 | `fail_add_one` | 실패 · fell_void · 12 · 27 | 실패 · fell_void · 12 · 27 | interacted_nothing | ✅ | 같음 [5, 3]/[5, 3] · 1/1 |
| s10 | `par` | 성공 · — · 9 · 16 | 성공 · — · 9 · 16 | 0 | ✅ | 같음 [1, 1]/[1, 1] · 0/0 |
| s10 | `fail_item_only` | 실패 · fell_void · 7 · 6 | 실패 · fell_void · 7 · 6 | 0 | ✅ | 같음 [3, 4]/[3, 4] · 0/0 |
| s10 | `fail_blocked_only` | 실패 · fell_void · 7 · 4 | 실패 · fell_void · 7 · 4 | interacted_nothing | ✅ | 같음 [1, 4]/[1, 4] · 1/1 |
| s11 | `par` | 성공 · — · 8 · 17 | 성공 · — · 8 · 17 | 0 | ✅ | 같음 [11, 1]/[11, 1] · 0/0 |
| s11 | `not_guard` | 성공 · — · 10 · 17 | 성공 · — · 10 · 17 | 0 | ✅ | 같음 [11, 1]/[11, 1] · 0/0 |
| s11 | `fail_hand_always` | 실패 · goals_not_met · 4 · 22 | 실패 · goals_not_met · 4 · 22 | interacted_nothing,interacted_nothing,interacted_nothing | ✅ | 같음 [11, 1]/[11, 1] · 3/3 |
| s11 | `fail_short` | 실패 · goals_not_met · 7 · 15 | 실패 · goals_not_met · 7 · 15 | 0 | ✅ | 같음 [10, 1]/[10, 1] · 0/0 |
| s12 | `par` | 성공 · — · 16 · 35 | 성공 · — · 16 · 35 | 0 | ✅ | 같음 [4, 2]/[4, 2] · 0/0 |
| s12 | `fail_no_door` | 실패 · fell_void · 14 · 16 | 실패 · fell_void · 14 · 16 | blocked,blocked,blocked,blocked | ✅ | 같음 [6, 1]/[6, 1] · 4/4 |

BASELINE_COMPARE rows=31 match=31 mismatch=0 missing=0

## 3. 개념 필수성 (REQ-WORLD-016 · GAME_DESIGN 5.1절 원칙 4 — 시험한 것만 주장)

### 3.1 방법 (`sim/w4_verify.py` ③ — 새 도구 `sim/w4_search.py`)
- ① **순서 블록만**: `search.optimal`(상태 탐색 — 순서 프로그램 완전) max_blocks 안 해 없음 ② **앞 월드 전략** 6개(`sketches.SHORTCUTS`) ③ **전수 탐색** — 그 스테이지 팔레트에서 '확인할 개념'의 블록을 뺀 블록으로 (가) 일반: 블록 4개 이하 모든 프로그램(리터럴 칸 1..min(8, 보드−1) · 횟수 2..8) (나) **감지 반복 가족**: 한 칸 이동·돌기·손·(점프)·계속/될 때까지 반복·만약/만약-아니면·감지(·논리) 블록 6~8개 이하 모든 프로그램 ④ 스테이지 전용 반례 후보(함수 없이 같은 묶음, 다른 반복, 더하기로 두 배, 겹친 만약 …).
- 같은 뜻 이웃 쌍(앞으로 a; 앞으로 b · 왼쪽; 오른쪽 · 손; 손)은 더 짧은 쪽이 따로 열거돼 뺐다(`redundant_pair` 머리말).
- **한계**: (가)는 4블록까지만(5블록 = 1,460만 개 — 시간). 그 위는 (나)·①·④와 보드 논증뿐이다.

### 3.2 전수 탐색이 찾은 Phase 0 스케치의 빈틈 → 재설계

| 스테이지 | 찾은 반례(개념 없이, max_blocks 안) | 고친 것 |
|---|---|---|
| s03 · s04 · s05 · s07 | **벽 따라가기**: `계속{ 막혔나? { 왼쪽 } 아니면 { 앞으로; 오른쪽(; 손) } }` 6~7블록 — 1칸 폭 나무 모양 길(곁길·포트 칸 포함)은 오른손 규칙이 모두 지나간다. v0.3 "막다른 곁길 1칸"은 옛 6개 전략만 막았다 | s02·s03·s05·s07 팔레트에서 감지·조건·될 때까지·계속 반복을 뺌(L1 + N번 반복 + 함수/변수), s04는 `만약`·`아이템?`만 |
| s06 | `계속{ 손; 아이템 될 때까지{앞으로}; 오른쪽 }` 6블록 — 연료 전지가 꺾는 자리마다 있어 표지 노릇 | 감지·조건 없는 팔레트 |
| s08 | `막힐 때까지{앞으로; 손}; 왼쪽; 왼쪽; 앞으로` 7블록(끝까지 갔다 돌아 한 칸) | `막혔나?`도 뺌(`N번 반복`·`계속 반복`·`목표?`와 함께) |
| s10(첫 안) | `계속{ 점프; 점프; 점프; 점프; 왼쪽; 손 }` · `계속{앞으로; 점프; 만약 막혔나? {왼쪽; 손}}` 7블록 — 다리 길이가 모두 4 | 다리 5·3·4칸, 계단 자리 들쭉날쭉 |
| s11(첫 안) | `계속{앞으로; 반복 2번{손}}` 4블록(스위치를 두 번 = 그대로) · `계속{앞으로; 손; 만약 막혔나?{손}}` · `반복 7번{앞으로; 손}; 앞으로(4)` | 쉬는 신호등 둘(켜면 안 됨 — `entity_state off`) + 접힌 다리(한 번 눌러 펼침) + 손 칸·신호등 자리를 박자 풀이가 안 맞는 배치로(두 차례 더 반례 — '한 칸 걸러 손'은 문 앞 부딪힘이 박자를 맞춰 줌 → scratch 배치 탐색, 3.3절 끝) |
| s09 | 없음 | — |

### 3.3 결과 (마지막 — `sim/out/w4_verify.json` `necessity`)

| 스테이지 | 확인한 개념(탐색에서 뺀 블록) | `max_blocks` | ① 순서만 | ② 앞 월드 전략 6 | ③(가) 일반 ≤ 4블록 | ③(나) 감지 반복 가족 | ③(다) N번 반복 가족 ≤ 5블록 | ④ 반례 후보 | 결론 |
|---|---|---|---|---|---|---|---|---|---|
| s01 | 함수 부르기 | 10 | 없음 | 0 | 0 / 313,834 | ≤ 6: 0 / 67,836 | — | — | **필수**(도달 가능성 — 점프는 잠긴 함수 안에만) |
| s02 | 함수 | 17 | 없음 | 0 | 0 / 344,286 | (감지 없음) | 0 / 977,554 | — | 필수(시험 범위) |
| s03 | 함수 | 14 | 없음 | 0 | 0 / 258,366 | (감지 없음) | 0 / 977,554 | 함수 없이 묶음 둘 15블록 · 겹친 반복 실패 | 필수(시험 범위) |
| s04 | 함수 | 15 | 없음 | 0 | 0 / 188,835 | ≤ 7: 0 / 14,688 | — | 함수 없이 반복 셋 17블록 | 필수(시험 범위) |
| s05 | 변수(바꾸기) | 7 | 없음 | 0 | 0 / 344,286 | (감지 없음) | 0 / 977,554 | — | 필수(시험 범위) |
| s06 | 변수 + 더하기(연료) | 10 | 없음 | 0 | 0 / 258,366 | (감지 없음) | 0 / 977,554 | 전지 없이 · 1 더하기 실패 | **필수**(3.4절 논증 + 시험 범위) |
| s07 | 변수 + 빼기 | 10 | 없음 | 0 | 0 / 344,286 | (감지 없음) | 0 / 977,554 | — | 필수(시험 범위) |
| s08 | 세는 변수 + 비교 | 11 | 없음 | 0 | 0 / 41,900 | ≤ 7: 0 / 43,788 | — | 끝 갔다 돌기·함수 여섯 번(12) 막힘 | 필수(시험 범위) |
| s09 | 비교(반복 끝내기) | 14 | 없음 | 0 | 0 / 162,718 | ≤ 7: 0 / 596,760 | — | 계속 반복 실패 · **더하기로 두 배 13블록 성공(★★)** | 비교 필수 · 곱하기는 ★★★에만 |
| s10 | 그리고 | 11 | 없음 | 0 | 0 / 204,648 | ≤ 7: 0 / 1,416,123 | — | 겹친 만약(`if` ≤ 1) · 아이템만 · 막힘만 실패 | 필수(시험 범위) |
| s11 | 논리(또는 · 아니다 둘 다 뺌) | 10 | 없음 | 0 | 0 / 414,175 | ≤ 7: 0 / 477,768 | — | 늘 손 · 손+막히면 손 · 박자 셋 · 자리 세기(11) · 드모르간(11) · 만약 둘 막힘 | 논리 블록 하나 필수(시험 범위) |
| s12 | (도전 — 주장 없음) | 18 | 없음 | 0 | 0 / 230,340 | ≤ 5: 0 / 8,548 | — | — | — |

- "시험 범위" = 위 칸의 탐색에서 반례 0이라는 뜻이다(블록 5~max_blocks 사이 일반 프로그램 전부는 보지 못했다 — 3.1절 한계). ③(다)는 감지가 없는 팔레트에서 남는 문법(앞으로 1..7 · 돌기 · 손 · N번 반복 2..7) 전부를 5블록까지 본 것.
- 박자 풀이 배치 탐색(s11): scratch `s11_layouts.py`로 손 칸·신호등 자리 후보마다 `계속{…}` 몸체 6블록 이하 6,090개를 돌려 통과하는 배치 중 손 칸이 세 묶음인 'KEDLGSBGLG'를 골랐다.

### 3.4 REQ-WORLD-015 (c) "연료를 계산해 목적지에 도착하라" — **대체 사유 없음**

- s06: 비행 넷(1·3·5·7칸)의 출발 패드마다 그 비행만큼의 연료 전지, 시작 연료 2 = 착륙 예비, 목표 `reach` ∧ `resource_at_least fuel 2`. 의도 해답 `반복 4번{ 손; 앞으로(칸 수); 오른쪽; 칸 수 ← 칸 수 + 2 }` 8블록(`variable_change` 없음 — 계산으로 바꿈).
- **변수·계산 없이는 max_blocks 10 안에 풀 수 없다**: ① 순서만 = 최적 11블록(탐색) ② 연료가 꼭 맞아 명령 순서가 하나로 정해진다(한 칸이라도 더 가면 예비 < 2 — 실패 예시 `fail_add_one`·`fail_no_refuel`) → 그 순서는 '손·앞으로 k·오른쪽'의 k가 1·3·5·7로 모두 달라 N번 반복의 같은 몸체로 두 비행을 덮을 수 없다(반복은 블록을 줄이지 못함) ③ 감지·조건은 팔레트에 없다 ④ 전수: 블록 4개 이하 · 감지 반복 가족 8개 이하 — 없음(3.3절).

## 4. 만든 것 (모두 가지 안 — `modules/space_adventure/**` · 짝 문서 · 시뮬레이터 공유/W4 파일)

| 경로 | 내용 |
|---|---|
| `manifest.json` | `module_version 1.0.0` · **`minimum_core_version 0.2.0`** · `stage_list` 12 · `learning_categories [functions, variables, problem_solving]` · `scripts [{ending, cutscene, scripts/ending_cutscene.gd}]` |
| `world.json` | 해금 `stage_completed mystery_forest.s09` · `completion {all_stages, cutscene: ending, finale: true}` · 팔레트 6색 · `tile_style space` · 음악 null · NPC 3(노바 `npc_cone`+`acc_round_helmet` · 셈 `npc_box`+`acc_number_screen` · 탱글이 `core.rig.tangly`) · 미션 4(m04 보상 `core.cos_acc_tangly`) · 학습 목표 8 · 업적 1 · 꾸미기 `cos_hat_bubble`(`core.mesh.hat_bubble`) · `world_complete` 100/150 + 모자 · `hub.props` 25 · `state_props` 8(`hidden_when` 2) |
| `stages/s01~s12.json` | 완전 명세(짝 문서 4절). 기준 해답 31(성공 18 · 실패 예시 13). s12 `solve_together {npc_id: space_adventure.npc_nova}` · s08 `presentation.fog_radius 2` |
| `scenes/hub.tscn` | 스크립트 없는 Node3D + Marker3D 70(구역 마커 · 소품 자리 · NPC 3 · MissionBoard · WindRoadGate · RecoveryPoints 5 · FallLimit · 엔딩 컷신 자리 8) |
| `scripts/ending_cutscene.gd` (+ `.uid`) | CutsceneHook, 6장면 약 33 s, `schedule` 사슬만 · 멤버 초기화식 상수(리터럴)만 · 파사드 메서드만 · 자막 키 글자 그대로(LOC_UNUSED_KEY 방지 — P4-H 교훈) |
| `locales/{ko,en}.json` | 135키씩(스테이지 81 · 미션 17 · NPC 8 · 학습 목표 16 · 컷신 6 · 월드 3 · 업적 2 · 꾸미기 1 · 새 블록 카드 9). 톤 = W1과 같게(대사·힌트 반말, 학습 목표 설명 해요체), 이름 = OD-08(노바 선장·셈은 GAME_DESIGN 3.6절) |
| `assets/ui/*.png` (+ `.import`) | 썸네일 512×288 · 월드 아이콘 256 · 업적 128 · 모자 128 — 자체 그림(단순 도형, 글자 없음, 별돛배 = 돛단 둥근 배), 가져오기 무손실 |
| `docs/game-design/worlds/space_adventure.md` | v0.3 완전 명세(짝 문서) |
| `docs/game-design/worlds/sim/w4_verify.py` · `w4_search.py`(새) · `README.md` · `gen_worlds.py`(W4 건너뜀 한 줄) · `out/w4_verify.json`(새) | W4 기준선 · 형식 검사 · 개념 필수성 |

## 5. 정본과 다르게 한 곳 · 내가 정한 것 (N-C4)

- **N-C4-1** 첫날 콘텐츠 형식 2종(2절) — 엔진이 맞다고 보고 데이터를 고침.
- **N-C4-2** 팔레트 줄임(GAME_DESIGN 5.1절 원칙 3 예외 — 짝 문서 1절 표): s02·s03·s05·s06·s07 감지·조건·될 때까지·계속 반복 없음 · s04 `만약`·`아이템?`만 · s06·s07 `variable_change` 없음 · s07 `op_add` 없음 · s08 `N번 반복`·`계속 반복`·`목표?`·`막혔나?` 없음 · s09 `variable_change` 없음 + `repeat_times ≤ 1` · s10·s11 `if_else` 없음 + `if ≤ 1`. 근거 = 3.2절 반례. GAME_DESIGN 5.1·5.2·5.5·5.6절 W4 문장(예: "s07만 `variable_change`를 뺀다", "점검: W4 4개")은 내 소유 밖 — 변경 요청 CR-C4-5.
- **N-C4-3** s08 재설계(Q-P5-10 "세 개째 다음 칸 `reach`, 학습 목표 스테이지"): "별 조각 **여섯** + 여섯째 다음 칸" — 끝 감지·횟수 반복을 빼서 **비교가 필요해졌다**(학습 목표 스테이지보다 강함). `collect_all gem`(선택 보석 금지 — GAME_DESIGN 7.5절)으로 두고 "딱"은 문구에서 뺌. 안개 2.
- **N-C4-4** s09: 'ㄷ' 셋을 이으면 나선(5×5 → 뒷걸음 칸 포함 6×5). 함수 재사용은 한 곳에서만 부르면 블록이 늘어 필수가 아니다 → `obj_reuse`를 s12로(학습 목표 표). 곱하기는 ★★★에만 필요(`크기 + 크기` = 13블록 ★★).
- **N-C4-5** s10: 계단(높이 차 = 막혔나? 예)과 길 위 열쇠(아이템? 예)로 한 감지만으로는 모퉁이를 가를 수 없게. 열쇠는 목표가 아닌 장식 아이템(줍지 않아도 됨) — 보석이 아니라 GAME_DESIGN 7.5절 '선택 보석 금지'와 맞음.
- **N-C4-6** s11: 장치 감지 없이(Q-P5-10) — 문·접힌 다리(막혔나?)와 열쇠·별 조각 셋(아이템?)에 손, **쉬는 신호등 둘은 켜면 안 됨**(배치 = 컴퓨터 탐색 'KEDLGSBGLG')(`entity_state device off`, 목표 칩은 Core 기본 문장 — 모듈 `label_key`는 `text_limits.json`에 범주가 없어 쓰지 않음, CR-C4-1). 필수 = 논리 블록 하나(또는 ★★★ / 아니다 ★★).
- **N-C4-7** s12: 12×12 → **7×6**(Q-P5-10 "10×10 이하") · `iso_default`. 목표에 `collect_all gem` 추가 · 둥지 앞 발판(빈손 손짓 경고 없게) · `max_blocks` 18 · 3단계 공개 5(⌊16/2⌋ 안).
- **N-C4-8** s02 제목 ko "반복되는 작업을 함수로 만들어라"(17자) → **"함수로 묶어라"**(제목 상한 12), s06 "연료를 계산해 목적지에 도착하라" → **"연료를 계산하라"**. 원문 예시 미션 문장은 브리핑·짝 문서에 남김.
- **N-C4-9** 탱글이 이름 키 = 모듈 키(`space_adventure.npc.npc_tangly.name`) — GAME_DESIGN 2.5절 `core.npc.tangly.name`은 Core 카탈로그에 없다(CR-C4-3).
- **N-C4-10** 변수 이름표: GAME_DESIGN 8.5절 `core.var.fuel`은 Core 카탈로그에 없어 s06도 `core.var.preset_a`(칸 수) — 비행 칸 수 = 그 비행의 연료라 이야기와 맞다(CR-C4-3).
- **N-C4-11** 허브 `intro_cutscene` 없음(첫 진입 컷신은 W1 오프닝만 — 계약에 없음) · 낮은 중력·실시간 칠판·바람방울 = P6(D-094 · OD-28) · `hub.props`의 새 키 20곳은 이름만(동결 대기 7절).
- **N-C4-12** 스테이지 `learning.concepts`는 manifest 범주(functions·variables·problem_solving) 안에서만(`WORLD_CATEGORY_NOT_COVERED` 경고 0 — 반복·조건 복습은 학습 목표가 아니라 팔레트로).

## 6. 변경 요청 · Core 요청 (멈춘 것 없음)

| # | 대상(소유) | 무엇 · 왜 | 제안 |
|---|---|---|---|
| CR-C4-1(**동결 대기** — Queen: 단계 1.5에 범주, 단계 2에 넣음) | `tools/development/text_limits.json`(Core 쪽 — Queen 배정) | 목표 칩 모듈 `label_key`(DATA_MODEL 7.5절, Q-P5-9가 C2·C3에 쓰라고 함) 범주가 없다 — 모듈 키 `<id>.goal.*`를 쓰면 UX-A07이 "범주 없음" | `^(?!core\.)[a-z][a-z0-9_]*\.goal\.[a-z0-9_]+$` → `module_summary`(30/64) 행. 동결 전에 |
| CR-C4-2 | `tests/module/test_content_rules.gd` CT-T05(P5-T / 단계 3 시험 PR) | `value_number`를 새 블록으로 센다 → W4 s05가 "새 블록 3개"(GAME_DESIGN 5.1절 원칙 1은 숫자 칩을 세지 않음) | `counts_as_block = false`인 블록(= `value_number`)은 새 블록 셈에서 뺀다 |
| CR-C4-3 | Core 카탈로그(`localization/*/blocks.json` 등) | `core.var.fuel` · `core.npc.tangly.name`(GAME_DESIGN 8.5·2.5절)이 없다 | 넣을지 Queen 결정 — 넣으면 s06 이름표·탱글이 이름 키를 바꿀 수 있다(G-1′) |
| CR-C4-4 | `docs/game-design/worlds/sim/boko_sim.py`(내 소유지만 규칙 = Queen 결정) | Python 검증기에 없는 검사 2(기본 `max_functions` · 미리 만든 변수 선언) | 넣으면 Phase 0 W1 `verify.py` 결과 불변 확인 후 — 결정 요청 |
| CR-C4-5 | GAME_DESIGN 5.1·5.2·5.5·5.6절 · 7.1절(s12 행) · DATA_MODEL 7.6절 `max_functions` 문구(정본 동기화) | W4 점검 문장(4개만 점검·s07만 변수 바꾸기 뺌·s12 12×12·par 추정)이 v0.3과 다름 · "함수 블록이 있으면 1" = 엔진은 `function_define`만 | 짝 문서 v0.3 1·4·5절을 근거로 단계 6 정본 동기화 |
| CR-C4-7(Q-C4-3 조건 ①) | 퍼즐 표현 `presentation/puzzle/entity_view.gd`(P5-P/단계 1.5) | 장치 off/on이 **등 색·밝기만** 다르다(`apply_state` device = 등 재질) — s11 "켜면 안 되는 신호등"이 켜졌는지 모양으로 안 보인다 | 켜짐 = 모양도 바뀜(예: 등이 솟음·고리 · UI_UX_SPEC 9.3절 "색만으로 나누지 않는다") |
| CR-C4-8(Q-C4-3 조건 ③) | Core 문장 `core.fail.goals_not_met.entity_state`(코딩 문장 소유자) | 지금 "아직 그대로인 장치가 있어." — 목표가 "꺼 둔 채로"(바꾸면 안 됨)일 때는 원인과 반대로 말한다. 데이터로는 못 고침(목표 칩 `label_key`도 CR-C4-1 동결 대기) | 목표 상태가 엔티티 기본 상태와 같으면 다른 문장(예: "건드리면 안 되는 장치가 바뀌었어.") 또는 목표 `label_key`를 실패 설명에도 쓰기 |
| CR-C4-6 | `tests/module/content_rules.json` W4 행(단계 3 시험 PR — E-9) | 값 제안 | `board_min [3,3]` · `board_max [12,12]` · `height_min 0` · `height_max 4`(실제 0~3) · `stage_count 12` · `intro_stages` s01~s11 · `two_new_blocks_reason` s05·s06·s08·s09·s11(짝 문서 4절 사유) · `goals_met_stages []` · `unlock_rule stage_completed mystery_forest.s09` · `next_world` 없음(마지막 월드) |

## 7. 동결 대기 · 병합 순서 대기 (고치지 않는 실패 — 그 줄 말고는 0)

| 검사 | 결과 | 분류 |
|---|---|---|
| ModuleValidator FULL(`check_modules.sh --all`) | `VERSION_CORE_TOO_OLD`(0.2.0 > Core 0.1.0) · `REF_UNKNOWN_CORE_ASSET_KEY` 20(`core.mesh.space_*` 16 · `acc_round_helmet` · `acc_number_screen` · `hat_bubble` · `fx.stardust`) | **동결 대기**(Core 0.2.0 · P5-WB 생성기) |
| 〃 | `REF_UNLOCK_TARGET_MISSING world.json $.unlock.requires[0]`(`mystery_forest.s09` — W3 모듈 없음) | **병합 순서 대기**(E-8 — D-097) · 해금 id = 짝 문서 `mystery_forest.md` s09 그대로 |
| 〃 | 경고 `STAGE_PALETTE_INCONSISTENT s01 $.palette.max_functions` | 의도(N-C4-1) |
| 〃 | 12 스테이지 기준 해답 풀이(F3 — 제품 엔진) | 통과(`stages_solved` 24 = W1 12 + W4 12) |
| GdUnit `tests/module` | 91 testcase · 실패 2 함수 = MT-002 `test_shipped_and_fixture_modules_all_load_full`(위 오류로 격리) · `test_reference_solutions`(격리돼 SOLVE_CASE 12 ≠ stage_list 24) | 동결 대기 + 병합 순서 대기 — **MT-165(스키마) 통과** |

## 8. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git merge-base --is-ancestor beddddf HEAD` | 종료 0 |
| `BOKO_GODOT_HOME=<scratch> tools/ci/to 900 tools/ci/g --headless --path . --import` | 종료 0(새 PNG·`.gd`의 `.import`·`.uid`. 출력의 `preset.N.options` 오류 6줄은 기존 — 작업 전 첫 가져오기에도 있음) |
| `… --script res://tools/development/content/run_reference_solutions.gd -- --stages res://modules/space_adventure/stages/ --out res://build/scratch/c4/engine.json`(첫 실행) | `REFSOL_SUMMARY stages=12 solutions=31 errors=0` — 그중 14 = `internal_error`(`program_invalid: too_many_functions` 2 · `unknown_variable` 12 — 2절) |
| 같은 명령(마지막 — 커밋 `f1dd90f` 스테이지) | `REFSOL_SUMMARY stages=12 solutions=31 errors=0` |
| `cd docs/game-design/worlds/sim && PYTHONDONTWRITEBYTECODE=1 python3 w4_verify.py`(전체 — 약 40분) → `… --only s02,s03,s05,s06,s07,s11` → `… --only s11` | 마지막 `out/w4_verify.json`: `ok true` · 기준 해답 31 mismatch 0 · 검사 280 실패 0 · 개념 필수성 3.3절 표. 중간 실행에서 반례(3.2절)가 나와 재설계 |
| `python3 -I tools/development/content/compare_baseline.py build/scratch/c4/engine.json --baseline docs/game-design/worlds/sim/out/w4_verify.json` | `BASELINE_COMPARE rows=31 match=31 mismatch=0 missing=0`, 종료 0 |
| `python3 -I tools/development/content/check_module_texts.py modules/space_adventure` | `MODULE_TEXTS RESULT: PASS keys=135 violations=0`(중간 1회 FAIL — en 브리핑 3문장 · 범주 없는 목표 칩 키 → 고침) |
| `BOKO_GODOT_HOME=<scratch> tools/ci/check_modules.sh --all --profile full --out build/scratch/c4/val2.json`(main 병합 뒤) | `MODULE_VALIDATOR RESULT: FAIL modules=2 loaded=1 quarantined=1 … errors=22 warnings=1 stages_solved=24 checks=157` — 오류 22 = 동결 대기 21 + 병합 순서 대기 1, 경고 1 = 의도(7절). 보안·씬·스크립트 코드 0 |
| `tools/ci/run_tests.sh --report-dir res://build/scratch/c4/gd_module --timeout 1200 --add res://tests/module` | `91 test cases | 0 errors | 4 failures` — 실패 = MT-002 · `test_reference_solutions`(7절 — 격리 때문, 동결·병합 순서 대기). MT-165(스키마) 통과 |
| `godot … --script res://build/scratch/c4/make_w4_icons.gd -- --out res://modules/space_adventure/assets/ui/` | `W4_ICONS RESULT: PASS files=4` |
| `python3 docs/_shared/review/r1/run_all.py > …; echo $?` | 중간 1회 종료 1(NUM-STAGES-W4 — 스테이지 절 제목 꼴) → 제목을 `### 4.n \`space_adventure.sNN\``로 → 종료 0(`R1 ALL PASS`) |
| `python3 docs/_shared/review/r2/run_all.py` | 종료 0(추적 파일 변경 없음) |
| `git diff --cached`의 더한 줄에서 `/Users/`·`/Volumes/`·`/private/` | 커밋마다 0 |

### 8.1 CI (`BOKO_GODOT_HOME=<scratch> tools/ci/run_ci.sh --phase 4`, 커밋 `f1dd90f`, 깨끗한 트리)

- run **`20261211T155000Z-f1dd90f-v00b`** — `CI_VERDICT RESULT: FAIL failed_checks=7` = V2(C6 exit 100) · V5(실패 6) · M2·M3·M5(모듈 검증 FAIL) · S1 · R3(`not_executed=9 failed=5`). 그 밖 V1·V3·V4·V6(`xml=1490 static=1490`)·V7~V12 · PI · L1(`violations=0 files=685`) · T1(BRAND·I18N·SCENE_PERF·ASSET PASS) · M1·M4·M6(`checks=157 stages_solved=24`)·M7 · R1(`required=645 missing=0`)·R2·R4(`planned_total=657`)·R5 · G1(`dirty=False`) PASS. testcase 1,490.
- **실패 4 testcase = 모두 이 모듈이 `res://modules`에 있고 격리된 탓**(고치지 않음 — 7절 분류):

| testcase (필수 ID) | 무엇이 다른가 | 분류 |
|---|---|---|
| `test_module_loading::test_shipped_and_fixture_modules_all_load_full` (MT-002) | space_adventure 오류(동결 대기 21 + 병합 순서 대기 1) | 동결·병합 순서 대기 |
| `test_reference_solutions::…` (MT-120 · TP-SOLVE) | 격리돼 SOLVE_CASE 12 ≠ stage_list 24 | 동결·병합 순서 대기 |
| `test_module_registry_flow::test_quarantine_one_and_boot_to_main_menu` (MT-150) | 고정 목록 `[adventure_island, alpha_world, beta_world]` 단언에 space_adventure가 더해짐(지금은 격리 — 동결 뒤엔 등록) | **P5-T 시험 준비 대기**(고정 목록 → 열거 — STEP1 브리프 2.1절) + 동결 대기 |
| `test_module_registry_flow::test_registry_frozen_after_boot` (IT-MR-04) | 부팅 `module` WARN 수 1 단언 — 격리된 모듈이 경고를 더함 | 동결 대기(+ P5-T 확인) |

- 모듈 몫으로 고칠 실패 0(보안·씬·스크립트·문장·스키마 MT-165 통과). CI 뒤 바꾼 것(9절 D-097·C2·WB 전달 반영 — world.json 별자리 자리·`hidden_when` 3 · 별가루 높이 · 모자 색 null · 허브 씬 마커 자리 · `gen_worlds.py`·README)은 데이터·문서뿐이라 CI를 다시 돌리지 않고 `check_modules.sh --all`·`check_module_texts.py`·스키마 시험만 다시 돌렸다(8.2절).


### 8.2 CI 뒤 다시 돌린 것(데이터·문서만 바뀐 커밋)

| 명령 | 결과 |
|---|---|
| `tools/ci/check_modules.sh --all --profile full` | `MODULE_VALIDATOR RESULT: FAIL modules=2 loaded=1 quarantined=1 … errors=22 warnings=1 stages_solved=24 checks=157` — CI 때와 같은 오류 22(동결 대기 21 · 병합 순서 대기 1) · 경고 1 |
| `tools/ci/run_tests.sh … --add res://tests/module` | `91 test cases | 0 errors | 4 failures`(실패 함수 2 = MT-002 · MT-120/TP-SOLVE — 같은 대기 분류) · MT-165 통과 |
| `check_module_texts.py modules/space_adventure` | PASS keys=135 |
| `cd docs/game-design/worlds/sim && python3 gen_worlds.py` | `skip robo_factory` · `skip mystery_forest — 인수로 주지 않음` · `skip space_adventure` (파일 0 씀) |
| R1 · R2 | 종료 0 · 0 |

## 9. Queen 결정 요청

- **Q-C4-1** 첫날 어긋남 2종을 콘텐츠 형식으로 보고 데이터만 고친 것(엔진·시뮬레이터 규칙 불변) 확인.
- **Q-C4-2** 팔레트 줄임(N-C4-2) 수용 — 감지 반복 풀이를 막는 다른 길(보드 높이 올리기 등)보다 단순해서 골랐다. 아이에게 블록이 스테이지마다 늘었다 줄었다 하는 것은 사람 확인(Q-W4-06).
- **Q-C4-3** s11 "쉬는 신호등(켜면 안 됨)" 목표의 공정성 — 브리핑·힌트 1이 미리 알려 준다.
- **Q-C4-4** 엔딩 컷신 훅 `scripts/ending_cutscene.gd` 승인(S-4 문법: `extends CutsceneHook` · 리터럴 상수 · 타입 멤버 하나 · `schedule` 사슬 · 파사드 메서드만 — FULL 검증 보안 오류 0, 7절).
- **Q-C4-5** CR-C4-1(목표 칩 범주)을 동결 전에 넣을지 — C2·C3도 Q-P5-9로 필요.

## 9.1 Queen 결정(받음)

- Q-C4-1 승인(데이터만 고침) · Q-C4-2 승인(팔레트 줄임) · Q-C4-4 승인(엔딩 훅 — Queen 읽음) · Q-C4-5 목표 칩 범주 = 단계 1.5.
- **Q-C4-3 조건부 승인** — ② 충족(s11 브리핑 "아이템 위거나 앞이 막히면 손! 신호등은 쉬게." · 힌트 1 "손을 쓰면 안 되는 곳도 있어. 어디야?" + 신호등 칸 빛남) · ① 모양 = **Core 요청 CR-C4-7**(장치 켜짐이 색뿐) · ③ 실패 설명 = **Core 요청 CR-C4-8**(지금 문장이 원인과 반대). ①·③이 단계 1.5에 안 되면 s11을 다른 꼴(예: 건드리면 다리가 접혀 떨어지는 스위치 — 모양·`fell_void` 설명이 원인을 말함)로 바꿀 수 있다 — 그때는 배치 탐색(`s11_layouts.py` 방식)을 다시 한다.

## 10. 작업 중 받은 전달 (Queen)

| 전달 | 한 것 |
|---|---|
| **D-097**(P5-V 병합) | 가지에 `main` 병합(`32d035e`, 충돌 없음) → 새 검증기·스키마로 다시 확인: MT-165 ③(스키마) 통과 · 해금 `REF_UNLOCK_TARGET_MISSING`(`mystery_forest.s09`) = **병합 순서 대기**(id는 `mystery_forest.md` s09 그대로) · 그 밖 오류 = 동결 대기뿐 |
| **P5-C2 CR-C2-1** | `sim/gen_worlds.py` = 기본으로 아무 월드 파일도 쓰지 않음, 인수로 준 월드만 · W2(`w2_*`)·W4는 거부(`OWN_GENERATOR` 표) — 실행 확인 "skip robo_factory · skip mystery_forest(인수 없음) · skip space_adventure". 엔티티 id 소문자 snake(모두 그렇다) · 목표 칩 `label_key`는 쓰지 않음(CR-C4-1 = **동결 대기** — 단계 1.5 범주 뒤 단계 2) · W4 = 12 스테이지 · 필수성 = 탐색 + 한계 명시(3절) |
| **CR-C3-3** | `gen_worlds.py` `OWN_GENERATOR`에 `mystery_forest` 더함 — 이제 W2~W4 모두 거부(월드 파일을 쓰지 않음). W1 생성 사슬(`verify.py` → `gen_w1.py` → `gen_w1_tables.py` → `build_w1_doc.py`) 다시 돌림 = 종료 0, `adventure_island.md`·`out/*` **바이트 같음**(git diff 0) |
| **P5-WB 배치 안내** | 별자리 = 한 자리(원점 = 네 조각 아래 가운데) 네 마커 + 지금 모양만(`hidden_when` 3 더함) · 별가루 = 데크 위 3 m · 작은 행성 = 공중 마커(구 가운데)·`collide false` · 별돛배·신호등 = 두 마커(이미) · 훈련 고리 통로 = 마커 Z(이미) · **`cos_hat_bubble` `visual.color` = null**(CR-WB1) · 셈 "다리 넷" = 문장·짝 문서에 없음(GAME_DESIGN 3.6절은 단계 1.5 Queen) |
