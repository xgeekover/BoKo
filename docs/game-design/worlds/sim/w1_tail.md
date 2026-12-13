---

## 5. 기준 해답 검증 결과 (Phase 0 임시 검증)

> **Phase 0 임시 검증 — 정식 검증은 Phase 4 자동 테스트.** 아래는 저장소의 Python 시뮬레이터 결과다. 게임 코드(BoardSimulation·ProgramInterpreter)가 아니며, 이 결과로 Phase 4 테스트를 대신하지 않는다(Phase 4에서 두 결과를 대조하는 기준선).

### 5.1 방법

| 항목 | 내용 |
|---|---|
| 실행 환경 | macOS 27.2, Python 3.14.6, 2026-11-28(v0.3 재실행: 수정 라운드 1, F2) |
| 파일(저장소) | `docs/game-design/worlds/sim/` — `boko_sim.py`(시뮬레이터·AST 실행기·프로그램 검증·별 공식), `search.py`(par 최적성 탐색), `w1_stages.py`(이 문서 §4의 스테이지 데이터 원본), `verify.py`(검증), `gen_w1.py`·`gen_w1_tables.py`·`build_w1_doc.py`(이 문서 §4·§5 생성·조립), `w1_head.md`·`w1_summary_notes.md`·`w1_tail.md`(손으로 쓴 앞뒤 부분) |
| 재현 | `cd docs/game-design/worlds/sim && python3 verify.py` → 종료 코드 0, 마지막 줄 `ALL OK`. 문서 다시 만들기: `python3 gen_w1.py && python3 gen_w1_tables.py && python3 build_w1_doc.py` |
| 의미 규칙 | **CODING_ENGINE §8 확정 규칙**: 이동 M1~M6(벽·장애물·NPC·닫힌 문 = `blocked` 경고, 땅끼리 높이 차 = `blocked` 경고, 보드 밖·`void`·`water`는 **높이와 무관하게** 낙하 = 종료), **막힌 단위 뒤 같은 블록의 남은 단위는 건너뜀**(VM-R3), `jump` J1~J6(앞 1칸, Δh −1·0·+1, \|Δh\| ≥ 2 = `too_high` 경고, 틈 못 건넘), `interact` SIM-I1(발밑 → 앞 칸, 규칙이 맞는 첫 후보), 코인 = 들어가면 자동, `sense_goal` = 목표 칸 위 ∨ 목표 모두 이룸, 목표 판정 = 스테이지의 `goals.evaluate`(`on_program_end` / `on_goals_met` — 단위 명령마다 확인, EC-G4), `repeat_forever`는 명령마다 + 반복 머리마다 목표 확인 |
| 시간(D-031) | 단위 명령마다 **`tick += 1`을 먼저**(SIM-G1, TP-1) 하고 그 틱으로 판정. `timed_platform`은 `((tick + phase) mod period) < solid_ticks`일 때만 밟을 수 있고 아니면 `void`와 같다(판정 식은 한 함수 — TP-8). **서 있는 동안 사라지면 낙하**(틱이 넘어간 직후 발밑이 `gone` → `fell_void`, 그 명령은 실행 안 함 — TP-3, 확정). **`sense_blocked`는 `tick + 1` 기준**으로 앞 칸을 본다(TP-5) — 자체 검사로 "감지 결과 = 바로 다음 `move_forward` 결과"를 s10 보드 48경우에서 확인(옛 "현재 틱" 감지로 돌리면 18경우가 어긋남 — 검사가 차이를 잡는다는 대조). 반복 감지 열쇠 = `tick mod L`(L = period 최소공배수, TP-7) |
| 프로그램 검증 | 모든 기준 해답과 시작 프로그램을 실행 전에 검사: 팔레트 밖 블록(잠긴 시작 블록 제외) · `max_blocks` · `block_limits` · 리터럴 입력 범위(블록 범위 ∩ `palette.input_limits` → `param_out_of_range`). 식이 꽂힌 입력의 런타임 범위 위반은 값 범위 실패(VM-V7) |
| 집계 | `blocks_used` = 모든 노드 중 `value_number` 제외(K-15, W1은 식 노드 없음), `commands_executed` = 발행한 단위 명령(막힌 1회 포함, 건너뛴 단위 제외, `goals_met`으로 끝나면 그 순간까지 — EV-2). 실행 한도 `max_steps` 10000 · `max_commands` = 스테이지 값 `max(50, 3 × par.commands)`(CE §7.1 권고) |
| 별 공식 | DATA_MODEL §7.7 기본 공식 + GAME_DESIGN §7.2 값(`two_star_block_slack = 2`, `par.commands` 사용) |
| par 최적성 | 상태(칸·방향·인벤토리·오브젝트 상태·`tick mod L`) 위에서 L1 블록 하나를 간선으로 하는 **사전식 (블록 수, 명령 수) 최소 탐색**(다익스트라). "목표를 모두 채운 상태"에 처음 닿는 비용 = 최적(`on_goals_met` 스테이지는 단위마다 목표를 확인해 채워지면 그 블록에서 멈춤). `steps` 범위 = 1~9 ∩ **`palette.input_limits`**(s01~s03은 1~1 — DATA_MODEL §7.6, R1-002). 구름 발판은 확정 엄격 해석(TP-3) |

### 5.2 결과 — 기준 해답 @@SOLUTIONS@@개 전부 기대와 일치 (v0.3)

검증 항목 **@@CHECKS@@개, 실패 @@FAILED@@**. 항목: 보드·오브젝트 배치·시작 칸 유효성, W1 보드 ≤ 8×8, 팔레트 L1만, **스테이지마다 새 팔레트 블록 ≤ 1(2개면 사유 기록 — s02, QD-7)**, **`palette.input_limits` 형식(min·max 둘 다, 키 블록 ∈ 팔레트, 블록 범위 안 — DATA_MODEL §7.6)**, **`x_` 필드 없음(R-4)**, `goals.evaluate` 명시, **s01·s02 `on_goals_met`(R2-012)**, **튜토리얼 키 영역 `adventure_island.tutorial.<stage>.<n>`(DATA_MODEL §3.2 — R1-007)**, 힌트 1~3단계, `reveal_solution_prefix ≤ ⌊par/2⌋`, 힌트 블록 ⊆ 팔레트, 힌트 칸 ⊆ 보드, **`max_blocks ≥ par + 2`(QD-7 — W1은 s12만 `max_blocks`)**, 시작 프로그램 검증, 3별 해답 존재, **기준 해답마다 프로그램 검증 통과**, 코인이 par 경로 위, 성공 해답 명령 수 ≤ 스테이지 `max_commands`, par = 탐색 최적, s10 `wait` 없이는 9블록 안에 풀 수 없음, **D-031 감지 `tick + 1` = 다음 이동 결과(48경우)**.

| 구분 | 수 | 결과 |
|---|---|---|
| 성공 해답(`expect.success = true`) | @@SUCCESS@@ | 전부 일치(성공 여부·별·블록 수·명령 수) |
| 실패 예시 해답(`expect.success = false`) | @@FAILURE@@ | 전부 일치(`failure_code`) |
| par = 탐색 최적 | 12 스테이지 | 12 일치(s01~s03은 `input_limits` 1~1 조건 — 조건 없이 탐색하면 s01 (1, 2)·s02 (3, 5)·s03 (4, 6)이 더 짧다. 그래서 `input_limits`가 데이터에 실제로 있어야 par 주장이 참이다) |

@@RESULTS@@

par 최적성:

@@PAR@@

### 5.3 확정 규칙과의 대조 · 바뀐 점

v0.1(DATA_MODEL §6.3 기본안) → v0.2(CODING_ENGINE §8 확정 규칙) → v0.3(DATA_MODEL v0.3 계약 필드·수정 라운드 1)로 바꾸며 달라진 것과, 앞으로 규칙이 바뀌면 다시 볼 곳.

| # | 규칙 | 변화 | 영향받은 W1 해답 | 상태 |
|---|---|---|---|---|
| R1 | 막힌 단위 뒤 같은 블록의 남은 단위 | 계속 시도(전부 막힘) → **건너뜀**(VM-R3) | s06 `fail_walk_into_hill` 명령 6 → **2**, s11 `fail_walk_hill` 명령 8 → **5**(경고도 1개) | 반영 완료. `failure_code` 그대로(`goals_not_met`) |
| R2 | 빈 곳·물로 이동할 때 높이 | 높이 검사가 먼저 → **높이와 무관하게 낙하**(M5) | 의존 해답 없음(모든 `void` 진입이 높이 0 → 0) | 반영 완료 |
| R3 | 부딪힘 | 경고(계속) → **경고 확정**(D-032) | s06·s11 실패 해답 | 일치 |
| R4 | `jump` | 앞 1칸 ±1 → **확정**(틈 못 건넘, K-3) | s06·s11·s12 par | 일치 |
| R5 | `interact` 대상 | 발밑 → 앞 칸 → **"규칙이 맞는 첫 후보"**(SIM-I1) | W1에는 발밑과 앞 칸에 동시에 대상이 있는 칸이 없음 | 일치 |
| R6 | 코인 | 자동(기본안) → **자동 확정**(CE §8.6) | 코인 15개 모두 par 경로 위(검증) | 일치 |
| R7 | `sense_goal` | 목표 칸 → **목표 칸 ∨ 목표 모두 이룸**(K-6) | W1은 감지 블록 없음 | 영향 없음(W3부터) |
| R8 | 목표 판정 | `on_program_end` 기본 유지(EC-G4) + **s01·s02·s11은 `on_goals_met`**(v0.3, R2-012·R2-004) | s01 v0.2 `fail_overshoot`(앞으로 3번 → 깃발을 지나 떨어짐)는 이제 **성공 ★★**(깃발에 닿는 순간 끝, 세 번째 블록은 실행 안 함) → 해답 이름 `extra_block`으로 바꾸고, 실패 예시는 `fail_short`(한 칸 모자람 → `goals_not_met`)로 새로 둠. s02·s11 기존 해답은 결과 같음 | 반영 완료. W1 JSON은 `evaluate`를 모든 스테이지에 명시. "멈추는 것까지가 프로그램"은 s03부터(`on_program_end`) |
| R9 | 블록 수 | 모든 노드 → **`value_number`만 제외**(K-15) | W1은 식 노드 없음 | 영향 없음(W4부터) |
| R10 | par와 시작 블록 | **잠긴 시작 블록도 par에 포함**(EV-1) — 잠기지 않은 시작 블록도 아이가 지우지 않으면 센다 | s02 시작 프로그램(앞으로 2개)·**s11 시작 프로그램(앞으로(2)·손, v0.3)**이 par 5·12에 포함 | 일치 |
| R11 | 실행 한도 | `max_steps` 5000 → **10000**, 스테이지 `max_commands = max(50, 3 × par.commands)` 권고 반영 | 모든 성공 해답이 스테이지 한도 안(검증) | 반영 완료 |
| R12 | `wait`의 쓸모 | pulse 제안(DM-GD-01 초안) → **D-031 `timed_platform` 채택** | s10 재설계: 구름 2개 `period 4 · solid_ticks 2 · phase 1`, par `기다리기 → 앞으로(3) → 기다리기 → 앞으로(3)` | 반영 완료 |
| R13 | 시간 순서 | 명령 뒤 상태 갱신 → **`tick += 1` 먼저, 그 틱으로 판정**(SIM-G1) | s10 | 반영 완료 |
| R14 | 구름 발판 위에 서 있는 동안 발판이 사라지면? | v0.2 미확정 → **확정: 엄격 해석**(틱이 넘어가는 순간 발밑이 `gone`이면 `fell_void`, 그 명령은 실행 안 함 — BRIEF D-031, DATA_MODEL v0.3 §6.3 TP-3, GAME_DESIGN DM-GD-01·BP-GD-01 채택) | s10 — 기준 해답 3개는 v0.2에서 두 해석 모두 같은 결과였다. 관대 해석이었다면 `앞으로 → 뒤로 → 앞으로(6)`(블록 3, 명령 8)가 par(4)보다 짧았다 — 확정으로 par 최적성이 성립 | **확정**(v0.3). 시뮬레이터는 엄격 해석 하나만 쓴다 |
| R15 | NPC에게 줄 것 없이 `interact` | 말하기(경고 아님) → **확정**(CE §8.5) | s09 `fail_empty_hands` | 일치 |
| R16 | `sense_blocked` 감지 시점 | 현재 틱 → **`tick + 1`**(D-031 갱신, TP-5) | W1은 감지 블록 없음(W3부터). 시뮬레이터 자체 검사로 확인 | 반영 완료(v0.3) |
| R17 | 튜토리얼 숫자 칩 | `x_input_limits`(로더가 무시 — R-4) → **`palette.input_limits` `{"move_forward.steps": {"min": 1, "max": 1}}`**(DATA_MODEL §7.6, DM-GD-10 채택, R1-002). 팔레트에 없는 `move_backward` 키는 뺐다(키의 블록 ∈ 팔레트) | s01~s03 par 최적성(이 조건에서만 참) | 반영 완료(v0.3) |
| R18 | 반복 감지 열쇠 | `tick % (period 곱)` → **`tick mod L`(최소공배수)**(TP-7) | s10(두 구름 period 같음 — 결과 같음) | 반영 완료(v0.3) |
| R19 | 다음 섬 해금 | W2 = s11 완료 → **W2 = s10 완료**(GAME_DESIGN §7.1, QD-7·R2-004) | s11은 미션 m05(루미)로 옮겨 "선택 종합"이 됨. 데이터: s11 `mission_id`, world.json `missions` | 반영 완료(v0.3) |
| R20 | 로컬라이즈 키 | 튜토리얼 `…stage.<s>.tut.<n>` → **`adventure_island.tutorial.<s>.<n>`**, 업적·꾸미기 `…ach.world_complete.*`·`…cos.hat_leaf.name`은 **그대로**(DATA_MODEL v0.3 §3.2에 `<module_id>.ach.<name>`·`<module_id>.cos.<name>` 영역이 추가됨 — R1-007, F6) | 키 이름만 | 반영 완료(v0.3) |

---

### 5.4 Phase 4 제품 엔진 재대조 (v0.4, P4-C)

기준 해답 30개를 **제품 코드**(`HeadlessRunner` — ProgramValidator·ExecutionController·BoardSimulation, `StageEvaluator`)로 다시 돌려 위 기준선(`sim/out/verify.json`)과 대조했다: 성공 여부·실패 코드·`blocks_used`·`commands_executed` **30개 모두 일치**(끝 칸·경고 수도 같음). 도구 `tools/development/content/run_reference_solutions.gd`(실행) · `compare_baseline.py`(대조표), 표 전체는 `docs/phase-reports/PHASE4_NOTES_C.md` §2. s12 도착 칸을 goal 타일로 바꾼 뒤에도 같은 결과. 별(`expect.stars`)은 StarRater 구현(P4-A) 뒤 Phase 4 시험이 대조한다.

## 6. 미결정 사항 · 변경 이력

| ID | 내용 | 기본안 | 결정 |
|---|---|---|---|
| Q-W1-01 | s10 구름 발판 위에서 발판이 사라질 때의 규칙(§5.3 R14) | 엄격 해석(떨어짐) | **확정**(BRIEF D-031 보충, DATA_MODEL v0.3 §6.3 TP-3) |
| Q-W1-02 | s01~s03의 `steps` 입력 제한 | 채택(튜토리얼 단순화) | **확정** — DATA_MODEL v0.3 §7.6 `palette.input_limits`(DM-GD-10 채택). v0.3 데이터에 반영(§5.3 R17) |
| Q-W1-03 | NPC 액세서리 메시 키 3종(`core.mesh.acc_map_roll`·`acc_hardhat`·`acc_bread_hat`) asset_keys 추가 | 추가 | 형식 반영(DATA_MODEL §1.6, DM-GD-11) — 키 목록 값은 Phase 2 asset_keys 작성 때 |
| Q-W1-04 | 튜토리얼 `highlight.ui` 값(`palette_block:<id>`, `run_button`) | UI_UX_SPEC §5.12 값 사용 | UI_UX_SPEC §5.12·`presets.json` `tutorial_targets`(DATA_MODEL §7.12) |
| Q-W1-05 | 오프닝 컷신 대사 키 영역 `<module_id>.cutscene.<script_id>.<n>`(§2.4) | DATA_MODEL §3.2 예약 영역 추가(GAME_DESIGN DM-GD-14) | A2(DATA_MODEL) |
| Q-W1-06 | s02 튜토리얼 t1(시작 프로그램 실행)은 일부러 깃발에 못 미치는 실행(`goals_not_met`)이다 — 실패 연출 대신 코치 마크 ②를 이어서 보일지 | 튜토리얼 단계가 진행 중이면 실패 설명 대신 코치 마크(꾸중·주황 고리 없이 "깃발은 오른쪽!") | UI_UX_SPEC(F3) |

| 날짜 | 내용 |
|---|---|
| 2026-11-28 | v0.1 최초 작성(B3): 12 스테이지 완전 명세, 기준 해답 29개 Phase 0 임시 검증 통과(DATA_MODEL §6.3 기본안, 128 검사 실패 0) |
| 2026-11-28 | v0.2: CODING_ENGINE §8 확정 규칙·D-031·D-032로 시뮬레이터 개정 후 재검증 — 29개 해답 전부 일치, 174 검사 실패 0. s10을 `timed_platform`으로 재설계, 스테이지 `execution_limits.max_commands` 추가, 튜토리얼 `highlight.ui`를 UI_UX_SPEC §5.12 값(`run_button`)으로 |
| 2026-11-28 | v0.3(수정 라운드 1, F2): `x_input_limits` → `palette.input_limits`(R1-002) · s01·s02·s11 `on_goals_met`(R2-012·R2-004), s01 해답 교체(`extra_block` 성공 ★★ · `fail_short`) · W2 해금 s11 → s10, s11을 m05(선택 종합)로 + 시작 프로그램(R2-004·QD-7) · 오프닝 컷신 `opening` 데이터(§2.4, R2-008) · m01 첫 대사 3개로 나눔(R2-015) · 보석은 "손" 모양·새 블록 카드(R2-013) · 키 영역 정리(R1-007) · `hub.state_props`(DM-GD-05) · 시뮬레이터: 감지 `tick + 1`(D-031)·LCM 열쇠·프로그램 검증·`input_limits` → 재검증 @@SOLUTIONS@@ 해답 일치, @@CHECKS@@ 검사 실패 @@FAILED@@ |
| 2026-12-08 | v0.4(Phase 4 모듈 데이터, P4-C — Queen D-074·`PHASE4_STEP2_BRIEF.md` §4.1): 모듈 `modules/adventure_island/`(manifest · world.json · 스테이지 12 = §4 JSON 그대로 · 로캘 ko·en · 허브 자리 씬 · 2D 그림 4) · s12 도착 칸 [5,0] `.` → `G`(깃발이 그려지게 — 결과 불변) · §2.2 m03 완료 대사 3문장 → 2문장(UX-R13) · world.json `theme.music`·`ambience` = null(Q-P4-11) · §5.4 제품 엔진 재대조(30/30 일치). 모듈 문장 정리(이 문서 표는 그대로): 힌트 3단계 "(흐린 블록 n개)"는 보여 주는 것의 설명이라 문장에서 뺐다 · 스테이지 `briefing`은 "미션 이야기"의 따옴표 대사(≤ 30자)로 · 문서에 없던 ko(학습 목표 설명 8 · NPC 잡담 6 · 보드 NPC 대사 2 · 태그라인 · 월드 설명 · 업적 이름·설명 · 꾸미기 이름)와 en(스테이지·미션 제목 17개는 이 문서 그대로, 나머지 약 130개)을 새로 씀(이름 = OD-08 승인본, D-073) |
| 2026-12-13 | v0.4.1(Phase 6 콘텐츠, P6-C — 단계 1 가지, 병합은 단계 2 G-1′): world.json `hub.collectibles` 바람방울 8(§2.3 주 · §3 표 — 마커 `Bell01`~`Bell08`를 허브 씬에 더함, 코인 5 · `bell_06` `visible_when` m03). 표에서 Bell02·Bell07·Bell08 자리를 허브에 있는 지형으로 바꿈(소품 추가 없음 — `test_w1_hub_scene.gd`가 props = P4-W 제안 28개를 지킨다). 스테이지·로캘·`theme.music` 그대로(음악 키 `core.music.island`는 P6-SN 병합 뒤) |
| 2026-12-13 | v0.4.2(Phase 6 단계 2, P6-C — G-1′ 가지 `p6-c-w1`, Core 0.3.0 태그 위): world.json `theme.music` = `core.music.island`(P6-I0 CQ-1) · manifest `minimum_core_version` 0.1.0 → 0.3.0 · `module_version` 1.0.0 → 1.1.0(CQ-2) · 바람방울 점검 다시(바로 밑 높이 검사 `under_too_low`를 더한 `bell_spot_check.gd` — 처음 7 + 숨김 1 · 완료 8 통과). 스테이지·로캘·마커 그대로 |
