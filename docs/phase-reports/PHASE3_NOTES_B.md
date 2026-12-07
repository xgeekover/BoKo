# Phase 3 메모 — P3-B 보드 시뮬레이션·메커닉·목표 판정 (작업자 메모, 정본 아님)

> 지시: Queen → P3-B(2026-12-07). 읽은 것: `PHASE3_STEP2_BRIEF.md` 전부 · `PHASE3_PLAN.md`(P3-B 행·부록 A P3-B·부록 C C-5·C-6) ·
> `PHASE1_WAVE1_BRIEF.md` §2~§5 · `PHASE3_NOTES_S.md` §3·§9 · CODING_ENGINE §8·§12·§13.0·§13.6 · TEST_PLAN §3.1 ·
> DATA_MODEL §3.2·§6·§7·§10·§14 · ARCHITECTURE §5.14.5. 기준 커밋 `ff8976c`(main 끝). 브랜치 `worktree-agent-a816cdbb7b40dc216`.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `ff8976c`, 작업 트리 깨끗 |
| 1. mechanics.json · MechanicDefinition · MechanicRegistry | 완료 | 18종(타일 5 + 오브젝트 13), CR-17 API 전부 |
| 2. BoardSimulation(18종·전역 틱·구름·state_key) | 완료 | `from_stage` 포함 — `BoardFixtures.simulation`이 실제가 됨 |
| 3. StageEvaluator · 실제 StageResult | 완료 | `evaluate`·`goals_not_met_failure`. StarRater = 스텁 그대로(P4) |
| 4. composition_root mechanics 등록 · BoardFixtures | 완료 | 실패 = boot_errors, 늘 freeze |
| 5. 시험 SIM-T01~T54 · SC-T01~T18 | 완료 | 72개 태그·통과 + ID 없는 확인 시험 5개 |
| 6. 변이 · run_ci --phase 3 | 완료 | §5·§6 — 최종 run `20261207T095839Z-6d9bbf7-ziec`: 내 ID 72개 전부 통과, 실패 검사 R1·R3(창 모드 P1·P2 ID만) |

커밋: `bd4a660`(구현 + 시험 72) · `933d07a`(자기 행 밖 최소안 CR-B1·CR-B2 — **Queen 승인 대기, 따로 되돌릴 수 있게 분리**) ·
`3f951ac`(변이 생존 2개를 잡는 SC 보강 + ID 없는 확인 시험) · `6d9bbf7`(메모) · CI 기록 메모 커밋(문서만).

## 2. 만든 것 · 실제/스텁/대역

| 대상 | 상태 | 비고 |
|---|---|---|
| `core/data/mechanics/mechanics.json` | 실제 | DATA_MODEL §6.4 표 그대로 18종 + `default_legend`. `visual_key` = `core.visual.<id>`(타일 `tile_<id>`), `since_core` 0.1.0 |
| `MechanicDefinition` | 실제 | `from_dict`(규칙 MD-1~MD-12, 위반 = `mechanic_def_invalid`)·`to_dict`(왕복) + 보조 `param_defaults()`·`has_param()`·`props_for_state()` |
| `MechanicRegistry` | 실제 | CE §8.2 API 전부(`register_catalog` 전부 아니면 전무, MR-1~MR-5) |
| `BoardSimulation` | 실제 | ProgramWorldPort 6메서드 + `from_stage` + 보조 `get_tick()`·`get_cycle_lcm()`·`is_loaded()` |
| `TimedPlatformRule` | 척추 그대로 | 판정 식은 이것만 부른다(TP-8) |
| `StageEvaluator` | 실제 | `evaluate`·`goals_not_met_failure`·`KNOWN_GOAL_TYPES` |
| `StageResult` | 실제 | 필드·왕복은 척추 그대로, 값은 evaluate가 채움. `stars`만 P4(StarRater) |
| `StarRater` · `AttemptFacts` | 스텁 그대로 · 값 객체 그대로 | StarRater 구현 = P4(C-6) |
| `CompositionRoot` | 실제 | `mechanics/mechanics.json` 등록·freeze(blocks와 같은 규칙) |
| `BoardFixtures`(대역 도우미) | 실제 | `simulation()` = 실제 Core 표(`core_mechanics()` — 처음 한 번 읽어 재사용), `simulation_result()`, extra `start` |
| `TestServices` | 손대지 않음 | 고칠 필요가 없었다 |

시험 — 실제 BoardSimulation + 실제 Core 메커닉 표로 돈다(Mock 없음):
- `tests/unit/board/test_board_simulation.gd` SIM-T01~T54 — 명령은 `Command`를 직접 만들어 `apply_command`(VM·디스패처 없이 보드 의미만).
  입력 도우미 = BoardFixtures(대역 — 텍스트 보드 → StageDefinition).
- `tests/unit/stage/test_stage_evaluator.gd` SC-T01~T18 — 목표 견본 보고서는 **실제 BoardSimulation**에 명령을 넣고 파일 안의 작은
  컨트롤러 대역(`_report()` — EC-G1·G2·G3 규칙만)이 RunReport를 만든다. P3-E ExecutionController는 쓰지 않는다(아직 스텁이고 평가 규칙만
  보면 된다). 한도·무한 반복(SC-T14)·끝 방식 조합(SC-T10 진리표)은 고정 견본 보고서를 직접 적는다.
- `tests/unit/board/test_mechanic_registry.gd`(계획 ID 없음 5개) — 18종·정의 왕복·MR/MD 규칙·from_stage 거부 코드·빈 보드·조립 등록.

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-B)

- **N-B01 낙하 뒤 액터 칸**: `fell_void`/`fell_water`(M5·J5·컨베이어·vanish)에서 액터의 스냅숏 칸은 **그대로**(마지막으로 서 있던 칸) — 떨어진
  칸은 `actor_fell.into`·`FailureInfo.cell`에만. 보드 밖 칸이 스냅숏에 들어가지 않게. 컨베이어 고리는 실려 간 칸까지 옮겨진 뒤 실패(사건 열과 같음).
- **N-B02 메커닉 파라미터 타입**: DM §6.2는 "InputParam 형식"인데 배열·ID 파라미터 타입이 없다 → `int·bool·enum·text` + `entity_list`(links)·
  `item_list`(accepts — `values` 필수)·`ns_id`(npc_id)·`loc_key`(line_key). CR-B4.
- **N-B03 장애물 상호작용**: DM §6.4 표는 obstacle interaction "—"인데 CE §8.5 표는 "앞 장애물 → `interacted_nothing{not_usable}`" — 앞 칸 후보가
  되려면 `reach=front`가 필요해 `interaction: {reach: front, rules: []}`로 넣었다. CR-B5.
- **N-B04 "맞는 규칙 없음" 이유**: DM InteractionRule에 실패 이유 필드가 없어 CE §8.5 표를 코드로: 닫힌 문 → `door_locked`(`requires_item`
  key → `needs_key` / none → `needs_switch`), 상태 `open` → `already_open`, `on` → `already_on`, 그 밖 → `not_usable`.
  NPC 고마움 말 = 상수 `core.dialog.npc_thanks`(전달 직후 · `served` 규칙은 DM `event: npc_spoke`).
- **N-B05 즉시 실행 보고서**: `StageEvaluator.evaluate`는 `stopped`뿐 아니라 `exploration = true`도 `null`(CE §12.3 "StageResult 없음" —
  ST-2와 같은 거름을 평가 함수에도). 계약 주석은 stopped만 적고 있다.
- **N-B06 evaluate 필드 규칙**: `stars` = 0(StarRater는 P4 평가 사슬이 채움) · `step_mode_used` = `report.mode ≠ run` ∨ `attempt.step_mode_used` ·
  `fixed_after_failure` = 성공 ∧ `failures_before_success > 0`(정의 "직전 실행이 실패"의 근사 — 세션 집계는 StageSession) · `failure_code` =
  `report.failure.code`, failure가 없는데 목표 미달이면 `goals_not_met` · `coins_collected` = 끝 스냅숏의 수집된 coin(성공 여부와 무관하게 적고,
  지갑 반영은 보상 계산이 성공만) · 빈 `goal_status` = 모두 충족(C-12 ScriptedWorld 기본).
- **N-B07 이벤트 순번**: `SimulationEvent.seq` = ④ 단조 계수(VM-E2b 예시 그대로). `restore()`가 0으로 되돌린다(실행 시작 지점 — 같은 프로그램을
  다시 돌리면 같은 이벤트열). SIM-T54는 `seq`를 빼고 비교한다.
- **N-B08 인벤토리 0 지우기**: 아이템 수가 0이 되면 항목을 지운다(시작 인벤토리의 0도) — 같은 상태 = 같은 열쇠. `resources`(연료)는 0을 남긴다.
- **N-B09 from_stage 검사 범위**: 시뮬레이션이 돌 수 없는 꼴만 MODULE_SYSTEM 코드로 거부 — `STAGE_BOARD_SHAPE`·`STAGE_UNKNOWN_LEGEND_CHAR`·
  `STAGE_UNKNOWN_MECHANIC`·`STAGE_CELL_OUT_OF_BOARD`·`STAGE_CELL_OCCUPIED`·`STAGE_ENTITY_TILE_NOT_ALLOWED`·`STAGE_BAD_ENTITY_STATE`(구름에
  state를 줌·모르는 state)·`STAGE_BAD_ENTITY_PARAM`(모르는 파라미터)·`STAGE_BAD_LINK`·`STAGE_ACTOR_START_INVALID`(틱 0 유효 속성)·
  `STAGE_GOAL_INVALID`·`STAGE_BAD_VALUE`. 파라미터 범위(TPV-2)·목표 대상 존재 등 내용 규칙은 모듈 검증기(G7, P4) 몫.
- **N-B10 SIM-T49 컨베이어 → 사라진 구름**: CE §8.6 정본 규칙은 "실려 갈 칸이 구멍이면 `actor_conveyed` 없이 `actor_fell`"이라, 표의 기대
  "`actor_conveyed` 뒤 `actor_fell`"이 둘 다 맞도록 컨베이어 두 칸 연쇄로 시험했다(첫 칸에서 실려 간 뒤 둘째 칸에서 떨어짐).
- **N-B11 FailureInfo "어디서·왜"**: `cell` = 막힌 칸·떨어진 칸·문 칸·연료 부족이면 선 칸, `h`·`facing` = 액터 현재 값, `message_args` = `{x, z}` +
  (`edge`·`cause`·`needed`·`have`·`reason`·`delta`·`needs`). 변형 키(`core.warn.blocked.<reason>`·`core.warn.interacted_nothing.<reason>`·
  `core.warn.door_locked.needs_*`·`core.fail.fell_void.conveyor|vanish`·`core.fail.goals_not_met.<type>`)는 `FailureCodes.message_key()` + 접미어로
  만든다(DM §10.6 규칙). 문장은 P3-E `coding.json`, 완전성 검사는 DBG-T06(P3-E).
- **N-B12 빈 보드**: `BoardSimulation.new()`(from_stage 없이 — P1 StageManager 골격·`test_port_contracts`) = `state_key` "" · 목표 없음 ·
  감지 = edge · 명령 = `internal_error`. P3-G가 StageManager를 `from_stage`로 바꿀 때까지 그대로.
- **N-B13 sense_goal `goals_met`**: 목표가 하나 이상일 때만(빈 목록의 "모두 충족"으로 참이 되지 않게).
- **N-B14 goals_not_met 인수**: `{goal_index, goal_type, current, required, left}` + resource_at_least `need`·`have`. CE §10.3 reach 문장의 `{n}`
  (깃발까지 칸 수)은 목표 상태만으로 계산할 수 없어 넣지 않았다(화면/디버거가 스테이지에서 계산 — P3-E·V).
- **N-B15 SIM-T54 크기**: "무작위 명령열 200개 × 보드 4종"을 보드마다 200열 × 24명령(열 길이는 정본에 없음)으로, k는 열마다 무작위. 약 4.1 s.
- **N-B16 SIM-T52 잎 열거**: `to_dict()`의 모든 잎(빈 사전·빈 배열 포함)을 하나씩 바꿔 `restore()` → 열쇠가 달라져야 한다. 단 ① 구름 발판 `state`는
  틱에서 계산하는 파생 값이라 restore가 다시 계산 → 대상 밖(TP-2) ② `tick`은 L = 1이면 열쇠 밖이 맞다(TP-7)고 확인.
- **N-B17 BoardFixtures**: extra `start`({cell, facing} — 구름 위 시작 등), `simulation_result()`(실패 코드), `core_mechanics()`(실제 표 캐시).

## 4. 계약/도구 변경 요청 · Queen 결정 요청

| # | 무엇 | 사실 | 제안 · 지금 상태 |
|---|---|---|---|
| CR-B1 | `core.mechanic.<id>.name` 18개 · `core.dialog.npc_thanks` 카탈로그 | L10N-T03(`test_referenced_keys_exist`)이 Core 데이터의 `*_key`와 코드의 `core.*` 리터럴을 ko·en 카탈로그에서 찾는다 → mechanics.json `name_key`(DM §6.2 필수)·BoardSimulation 상수가 없는 키로 잡힘(실측 FAIL 38줄). 단계 2에 이 영역 카탈로그 소유자가 없다 | **최소안 적용(커밋 `933d07a`, 승인 대기)**: 새 파일 `localization/{ko,en}/board.json`(19키, 문구 최종은 UI_UX_SPEC). 받아들이지 않으면 그 커밋을 되돌리고 소유자를 정해 주면 된다 |
| CR-B2 | L10N-T03 Core 데이터 걷기 | 코드 리터럴 쪽은 `LocKey.is_asset_key`를 빼는데 데이터 쪽은 안 뺀다 → mechanics.json `visual_key`(`core.visual.*` — DM §3.2 "번역 키가 아니라 자산 키, Core 카탈로그에 있으면 부팅 검사 오류")를 번역 키로 요구. 카탈로그에 넣는 길은 정본 위반 | **최소안 적용(같은 커밋)**: `tests/unit/localization/test_core_catalogs.gd` `_walk_data` 두 줄에 `not LocKey.is_asset_key(...)`(P1 소유 시험 — 승인 대기) |
| CR-B3 | `core.visual.*` 자산 키 18개 | DM §6.2 `visual_key` 검증 = "asset_keys에 존재" — `core/data/assets/asset_keys.json`(P3-C·G 소유)에 아직 없다. MechanicRegistry(domain)는 AssetKeyTable을 모르므로 검사하지 않았다 | P3-C(EntityView 13종)가 키를 더할 때 mechanics.json의 `visual_key` 목록과 맞춘다 · 대조 시험은 C4 asset_check 또는 P3-G |
| CR-B4 | DM §6.2 메커닉 파라미터 타입 | N-B02 | 단계 6 정본 반영 때 DM §6.2 `params`에 `entity_list`·`item_list`·`ns_id`·`loc_key` 한 줄 |
| CR-B5 | DM §6.4 obstacle `interaction` | N-B03 | 단계 6에 DM §6.4 obstacle 행을 "front: 규칙 없음 → not_usable"로 |
| CR-B6 | `StageEvaluator.evaluate` 계약 주석 | N-B05·N-B06 | 단계 6에 AR §5.14.5 주석에 "exploration → null"·필드 출처 한 줄 |
| Q-B1 | (정보) P3-E에게 | 이 코드가 만드는 메시지 키 변형 목록 = N-B11. `goals_not_met_failure`는 `node_id`·`command_seq`를 비워 두므로 컨트롤러가 마지막 블록으로 채운다(EC-G2) | — |

## 5. 변이 (브리프 §3 — 시험 파일마다 2개 이상, 코드는 되돌림)

`build/scratch/p3b/mutate.py`(커밋 안 함): 변이 하나를 넣고 그 suite만 돌린 뒤 원래대로(마지막 `RESTORED_CLEAN` 확인).
처음 돌림에서 **E2·E5가 살아남았다** → SC-T10(§12.1 세 조건 진리표)·SC-T09(두 목표 모두 미달 → 첫 목표)를 보강(`3f951ac`)한 뒤 E1~E6 다시 — 모두 잡힘.

| 변이 | 잡은 시험(실패) | 실패 출력(요지 — GdUnit 차이 표시를 풀어 적음) |
|---|---|---|
| B1 틱 넘김 이벤트를 명령 뒤로 | SIM-T41·T44·T46·T49·T50·T54 | `test_events_reference_command`: 첫 이벤트 `entity_state_changed` 기대 — 실제 `actor_waited` |
| B2 sense_blocked 판정 틱 = 현재 틱 | SIM-T14·T47·T48 | `test_sense_blocked_table`: 15행 모두 실패(기준 틱 1 기대 — 0) |
| B3 state_key가 L 무시 | SIM-T51·T52 | `test_state_key_uses_tick_mod_lcm`: 틱 13 열쇠에 `"tick":1` 기대 — 실제 `"tick":0`(L 무시) · SIM-T52: 열쇠 ≠ 정규 직렬화 |
| B4 restore가 구름 state 재계산 안 함 | SIM-T50 | `Expecting 'gone' but was 'solid'` |
| B5 연료 판정을 막힘보다 먼저 | SIM-T36 | `Expecting '[resource_changed, actor_moved]' but was '[resource_changed, out_of_fuel]'` |
| B6 상호작용 후보 순서 뒤집기 | SIM-T29 | `Expecting '[item_collected]' but was '[item_used, …]'` |
| B7 컨베이어 재진입 검사 끔 | SIM-T33 | `Expecting '(1, 0)' but was '(1, 1)'` |
| B8 분류 안 된 변수 `_moves_done` 추가 | SIM-T53 | `unclassified: ["_moves_done"]` |
| B9 실패 명령 뒤 목표 캐시 안 갱신 | SIM-T54 | `board 3 run 38 k 4 step 4 …`(끊은 실행과 이벤트열 다름) |
| B10 collect_count `>=` → `>` | SIM-T37 | `Expecting '[true, 1, 1]' but was '[false, 1, 1]'` |
| B11 높이 막힘(M2) 빠뜨림 | SIM-T06 | `Invalid access to key 'reason'`(actor_blocked 없음) |
| E1 stopped 거르지 않음 | SC-T11 | `Expecting '<null>' but was <RefCounted>` |
| E2 성공에서 `failure == null` 빠뜨림 | SC-T10 | `[&"finished", true, false] [&"goals_met", true, false]` |
| E3 step_mode_used가 mode 무시 | SC-T15 | `Expecting 'true' but is 'false'` |
| E4 goal_status 얕은 사본 | SC-T16 | 보고서 정규 직렬화가 평가 뒤 바뀜 |
| E5 마지막 미충족 목표 고름 | SC-T09 | `Expecting 0 but was 1` |
| E6 성공에서 ended_by 조건 빠뜨림 | SC-T10 | `[&"failed", false, false]` |

## 6. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `tools/ci/to 300 tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd`(격리 HOME, 구현 직후) | `CHECK files=361 errors=0` |
| `tools/ci/run_tests.sh … --add res://tests/unit/board --add res://tests/unit/stage`(첫 실행) | 모든 SIM 실패 — `STAGE_UNKNOWN_LEGEND_CHAR` → 원인: `register_catalog`의 절 이름 비교 `"entity"+"s" ≠ "entities"` → 고침 |
| 같은 명령(고친 뒤) | `54 test cases \| 0 errors \| 0 failures` (4s 308ms) · `18 test cases \| 0 errors \| 0 failures` (45ms) |
| `run_tests.sh --add res://tests/unit/localization`(CR-B1·B2 전) | `test_referenced_keys_exist FAILED` — `core.dialog.npc_thanks`·`core.mechanic.*.name`·`core.visual.*`(ko·en) |
| 같은 명령(CR-B1·B2 뒤) | `5 test cases \| 0 errors \| 0 failures` × 2 suite |
| `python3 -I build/scratch/p3b/mutate.py <repo>` | §5 표(17변이, 보강 뒤 모두 잡힘, `RESTORED_CLEAN`) |
| **`tools/ci/run_ci.sh`(기준 `ff8976c`, detached·깨끗한 트리 — C6 "전" 측정용, `--phase` 없음)** | run `20261207T094025Z-ff8976c-q99s` — `CI_VERDICT RESULT: PASS failed_checks=0`, testcase **621**, **C6 418,323 ms** |
| **`tools/ci/run_ci.sh --phase 3`(커밋 `6d9bbf7`, 깨끗한 트리) — 1회째** | run `20261207T094748Z-6d9bbf7-q98a` — `FAIL failed_checks=4`: R1(`required=428 missing=229`) · R3(`not_executed=5 failed=0`) · **V2·V5** = 시험 1개 실패 `test_strict_json_scanner.gd › test_many_issues_in_a_large_file_scan_in_linear_time` — `980 KB scan took 3627 ms (budget 3000)`(P1 시간 예산 시험, 내 코드와 무관). 그때 기계 부하 평균 15.6(10코어 — 다른 작업자 Godot 시험 2개가 동시에 돎), C1 가져오기 19,373 ms(기준 4,062). C6 577,524 ms(부하) |
| **같은 명령·같은 커밋 — 2회째(부하가 내려간 뒤, 최종)** | run **`20261207T095839Z-6d9bbf7-ziec`** — `CI_VERDICT RESULT: FAIL failed_checks=2` = **R1**(`required=428 missing=229`) · **R3**(`not_executed=5 failed=0`). 그 밖 V1~V11·L1(`violations=0 files=387`)·T1·R2(`dup=0 orphan=0 placement=0`)·R4(656)·R5·G1(`dirty=False phase=3`) 모두 pass. testcase **698**(= 621 + 계획 ID 72 + ID 없는 확인 5), **C6 414,699 ms** |
| 같은 run의 `required_tests.json` | **내 ID 72개: `missing_in_source` 0 · `not_executed` 0 · `failed` 0**(전부 소스에 있고 실행·통과). `not_executed` 5개는 모두 창 모드 P1·P2 ID — `IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02 (windowed)` — headless `--phase 3`만 돌리면 R3가 "창 모드 미실행"으로 잡는 구조(check_required_tests R3 정의). 브리프 기대("실패 검사는 R1뿐")와 다른 점 — Queen 확인 요청 Q-B2 |

- **C6 전 → 후**: 418,323 ms(`ff8976c`, 621개) → 414,699 ms(`6d9bbf7`, 698개). 차이는 측정 잡음 안 — 내 시험 자체는 SIM 약 4.4 s(그중 SIM-T54 약 4.1 s)·SC 약 0.05 s·확인 5개 약 0.03 s(suite 단독 실행). 부하가 걸린 1회째는 577,524 ms였다(실측 × 5 규칙을 정할 때 부하 조건을 같이 적어야 한다는 참고).
- **Q-B2**(Queen): headless `--phase 3`에서 R3는 창 모드 ID 5개 때문에 늘 실패한다. 작업자 확인 기준을 "R1·R3(창 모드 미실행만)"으로 볼지, 단계 7처럼 `--windowed`까지 돌릴지.
