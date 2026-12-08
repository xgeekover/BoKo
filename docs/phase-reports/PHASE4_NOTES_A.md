# Phase 4 메모 — P4-A 단계 2 (진행·평가 사슬: 별 · 보상 · 잠금 해제 · 미션 · 진행 저장) (작업자 메모, 정본 아님)

> 지시: Queen → P4-A(2026-12-08). 읽은 것: `PHASE4_STEP2_BRIEF.md` §1·§2·§3·§4.4, `PHASE4_PLAN.md`(작업 분해 "2 P4-A" · 부록 A · 부록 B-2 · 부록 C Q-P4-1·Q-P4-10),
> `docs/_shared/BRIEF.md` D-026·D-071~D-076, ARCHITECTURE §5.14.5·§5.14.10·§6.5, DATA_MODEL §7.7·§7.10·§8.3·§8.4·§11·§12, GAME_DESIGN §7,
> TEST_PLAN §3.2·§3.5, `PHASE4_NOTES_S.md`. 기준 커밋 `3b6eeb0`(`git merge-base --is-ancestor 3b6eeb0 HEAD` 참 — 작업 트리 깨끗).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `3b6eeb0` |
| A. domain — StarRater · UnlockEvaluator · RewardCalculator · RewardGrant.to_dict · Achievement/CosmeticDefinition 읽기 | 완료 | 아래 §2 |
| B. application — ProgressionService · MissionService · StageOutcomeService · StageManager 사슬·잠금 · WorldManager P4 카드 · GameManager T10 미션 흐름 · 조립 루트 | 완료 | 아래 §2 |
| C. ST-T01~T10 · RW-T01~T18 | 완료(통과 28/28 — §5) | |
| D. IT-SM-01~11 | 완료(통과 11/11 — §5) | |
| E. 변이 점검 · CI · 보고 | 완료 | §5.1 변이 8건 · §5.2 CI |

## 2. 만든 것 · 바꾼 것 (요약 — 단계 끝에 다시 정리)

- `core/domain/stage/star_rater.gd` — OD-19 공식(DATA_MODEL §7.7). StarRules 기본 2·null, 꼴이 틀린 값 = 기본.
- `core/domain/progression/unlock_evaluator.gd` — 평가 + 간주(U-DM-09) + 공개 보조 `condition_state`·`evaluate_dict`·`stage_status`·`mission_status`·`world_status`·`make_context`.
- `core/domain/progression/reward_calculator.gd` — 규칙 1~10 + `RewardGrant.unlocked`(반영 전·뒤 가상 진행 비교). 공개 보조 `success_stat_deltas`·`achievement_met`·`world_completion_met`·`merge_reward`·`clone_progress`.
- `core/domain/progression/reward_grant.gd` — `empty()`·`to_dict()`.
- `core/domain/progression/{achievement,cosmetic}_definition.gd` — `from_dict`·`to_dict`(꼴 검사 — `achievement_invalid`·`cosmetic_invalid`).
- `core/application/progression/progression_service.gd` — 본문 전부 + 보조 `record_run_started`.
- `core/application/stage/mission_service.gd` — 본문 전부 + 보조 `mission_state` + 생성자 마지막 선택 인수 `clock`(CR-A1).
- `core/application/stage/stage_outcome_service.gd` — `conclude` + 보조 `attempt_id_for`.
- `core/application/stage/stage_manager.gd` — open_stage가 세션 `run_concluded`·`run_started` 구독, 시도 ID 멱등(ST-5), 카드 잠금 = `UnlockEvaluator.stage_status`. 생성자·신호 불변.
- `core/application/world/world_manager.gd` — 카드 state `completed`·`resting`, `unlock` = `UnlockEvaluator.world_status`(unmet·assumed).
- `core/application/game/game_manager.gd` — T10 `next_stage`: MissionService로 다음 스테이지·미션 끝 NPC 마커. MissionService가 모르는 스테이지는 P1 규칙.
- `presentation/app/composition/composition_root.gd` — MissionService에 `s.clock`.
- 시험 도우미 `tests/support/p4_world_fixture.gd`(class_name 없음) — W1 대역(정본 표 구조) + W2 견본 robo_factory.

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-A)

- **N-A01** UnlockEvaluator에 스테이지·미션·월드 잠금 판정 함수를 함께 두었다(정본 = `evaluate` 하나). StageManager·MissionService·WorldManager·RewardCalculator가 같은 규칙을 쓰게 — 이름 기록 요청.
- **N-A02** 간주(U-DM-09)의 "대상의 기록": 스테이지 조건 = `progress.stages[id]`, 미션 = `progress.missions[id]`, 월드 조건(world_completed·world_stars_at_least·stages_completed_in_world) = `progress.worlds[id]` 또는 그 네임스페이스의 스테이지 기록. registry가 null이면 간주하지 않는다.
- **N-A03** 레벨 업이 끼면 보상 화면 코인 합이 바뀐다: RW-T03("첫 성공 3별 → coins 25, xp 35 → Lv 2")은 `coins_breakdown.stage` 25 + `level_up` 10 = `coins` 35로 단언했다. RW-T02·T04~T06은 레벨 경계를 넘지 않는 XP에서 시작(표 값만 보게).
- **N-A04** 스테이지 `rewards`(StageRewards) 덮어쓰기 = **칸별**(준 칸만 바꾸고 빠진 칸은 Core 기본). 미션 `rewards`·월드 `rewards.world_complete`·업적 `reward`도 같은 합치기. DATA_MODEL §7.10 "N · Core 기본"의 해석 — 정본에 한 줄 요청.
- **N-A05** 레벨 업 보상(규칙 10)은 코인·꾸미기만 — RewardGrant `xp_breakdown`에 레벨 칸이 없어 레벨 보상의 xp는 쓰지 않는다(지금 표의 xp는 모두 0). 새 칭호 = 새로 닿은 레벨 중 가장 높은 칭호. D-076 그대로 Lv 5·10·15·20 Core 꾸미기도 지급 기록.
- **N-A06** StageResult(DATA_MODEL §10.9)에 보석 id·사용 블록 목록이 없어 `stages[].gems_collected`·`stats.gems_collected_total`·`stats.blocks_succeeded_with`(업적 `first_success_with_block`)를 P4 평가 사슬이 채우지 못한다 — Core 업적 카탈로그(P6) 전에 정본 결정 필요(아래 Queen 요청 Q-A2).
- **N-A07** stats 갱신 범위: 성공 = `no_hint_clears_total`(첫 성공 ∧ 힌트 0) · `retry_success_total`(fixed_after_failure) · `par_clears_total`(처음 3별) — RewardCalculator.success_stat_deltas 한 곳. 실행 시작 = `runs_total`(Stop 포함, 즉시 실행 제외) · `step_mode_runs_total`(started_by = step만 — 도중에 한 단계로 바꾼 mixed 실행은 세지 않음).
- **N-A08** 이벤트: `apply_success`는 보내지 않고, 평가 사슬이 저장 뒤 `reward_granted` → `progress_changed`(stage·mission·wallet·xp·cosmetic·achievement·world) → `achievement_unlocked`(§6.5 시퀀스 순서). `MissionService.accept`는 `progress_changed(mission)`.
- **N-A09** `MissionService.accept`가 불러오기 전(SaveManager.get_data() == null)이면 `save_unavailable`(정본 코드 목록 밖 — 기록 요청). `set_nickname`은 앞뒤 공백을 잘라 저장, 제어 문자 = `nickname_invalid`(args.reason).
- **N-A10** 평가 사슬은 평가 뒤 세션 `AttemptInfo.attempt_index`를 저장 attempts + 1로 다시 맞춘다(같은 세션의 다음 실행 번호 — DATA_MODEL §10.9 "저장 attempts + 1").
- **N-A11** `MissionService.get_offer`의 next_stage_id: accepted = 첫 미완료 스테이지(저장 current_stage_id가 아니라 진행으로 — 어긋나지 않게), available·completed = 첫 스테이지, locked = "" + `unlock`.
- **N-A12** 업적 정의(규칙 6)는 `ProgressionService.reward_input`이 `WorldRegistry.get_achievement`(P4-M — 지금 스텁 null)로 모은다 → **통합 경로의 W1 업적 지급은 P4-M 색인 병합 뒤** 살아난다(단위 RW-T10·T11은 정의를 직접 넣어 확인). P4-M이 색인에 쓸 수 있게 `AchievementDefinition.from_dict`·`CosmeticDefinition.from_dict`를 구현해 두었다(내 소유 경로 — NOTES_S §9.1은 P4-M 몫으로 적었으나 브리프 §4.4 소유가 우선). `RewardGrant.unlocked.cosmetics`도 `get_cosmetic` 뒤.
- **N-A13** 미션 수락 없이 스테이지 선택으로 들어가 깬 경우: `on_stage_completed`가 미션을 accepted(accepted_at = 그때)로 올리고 진행을 이어 간다(완료 조건을 채우면 completed). 미션 보상(규칙 5)은 수락 여부와 무관하게 "stage_ids 모두 처음 완료"로 1회.
- **N-A14** 평가 사슬은 불러온 저장이 있을 때만 mark_dirty·save_now를 부른다(불러오기 전 = SM-10 — 평가 결과·신호는 그대로, 반영만 없음).
- **N-A15** StageManager는 닫힌 세션의 run_concluded 연결을 close_stage에서 끊는다 — 그래서 늦은 보고서(IT-SM-09)는 StageManager에 닿지 않는다. 그래도 지금 세션이 아닌 보고서가 오면 WARN `late_conclusion` 후 무시(방어). 같은 시도 ID = WARN `attempt_duplicate` 후 무시(ST-5).

## 4. 변경 요청 · 계약 변경 요청

| # | 대상 | 무엇 | 제안 |
|---|---|---|---|
| CR-A1 | ARCHITECTURE §5.14.10 MissionService 생성자 | 수락·완료 시각(`accepted_at`·`completed_at`)을 쓸 시계가 없다(application은 `Time` 금지 — layer_rules allowed_globals). | 마지막 **선택 인수** `clock: ClockPort = null`을 더했다(더하기만 — 4인수 호출 그대로 유효, 없으면 시각 칸 null). 정본 코드 블록에 한 줄 |
| CR-A2 | 정본에 없는 공개 이름 | `ProgressionService.record_run_started` · `MissionService.mission_state` · `StageOutcomeService.attempt_id_for` · UnlockEvaluator 보조 5개 · RewardCalculator 보조 5개 · `RewardGrant.empty` | AR §5.14.10·§6.5에 "보조" 줄로 기록 |

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git merge-base --is-ancestor 3b6eeb0 HEAD` | 참(ANCESTOR_OK) |
| `BOKO_GODOT_HOME=<scratch> tools/ci/to 600 tools/ci/g --headless --path . --import` → `… --script res://tools/ci/check_scripts.gd` | `CHECK files=483 errors=0` |
| `tools/ci/run_tests.sh --report-dir res://build/scratch/p4a/gd1 --timeout 400 --add …/test_star_rater.gd --add …/test_reward_calculator.gd` | `Overall Summary: 28 test cases \| 0 errors \| 0 failures \| 0 flaky \| 0 skipped \| 0 orphans` |
| `tools/ci/run_tests.sh … --add res://tests/unit/application --add res://tests/unit/domain --add res://tests/integration/save --add res://tests/integration/module`(회귀) | `Overall Summary: 320 test cases \| 0 errors \| 0 failures` |
| `tools/ci/run_tests.sh … --add res://tests/integration/stage` | `Overall Summary: 11 test cases \| 0 errors \| 0 failures \| 0 flaky \| 0 skipped \| 0 orphans` |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/p4a/r1.log 2>&1; echo $?` | 0 — `R1 ALL PASS`(checks=192) |
| `python3 docs/_shared/review/r2/run_all.py …; echo $?` | 0(`r2/out` 변경 없음) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/p4a/planned.json` | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |

### 5.1 변이 점검(일부러 고장 → 해당 시험 실패 확인 → 되돌림, `build/scratch/p4a/mut.sh`)

| 변이 | 실패한 시험 |
|---|---|
| StageManager 시도 ID 멱등 끔 | IT-SM-11 |
| 끈기 조건 attempts ≥ 1 → ≥ 0 | RW-T02·T03·T04·T08 |
| 완료 미션 조기 반환 끔 | IT-SM-07(시계를 2분 넘겨 completed_at 변화로 잡음 — 처음엔 못 잡아 시험을 고침) |
| 별 여유 기본 2 → 3 | ST-T05·T08·T10 |
| 간주 규칙을 등록 모듈에도 적용 | IT-SM-08 · RW-T16 |
| best_stars = 이번 별(최고 유지 끔) | RW-T07 |
| 평가 사슬 save_now 뺌 | IT-SM-08 · IT-SM-11 |
| 첫 클리어 분기 끔 | RW 8개 |

### 5.2 CI (`tools/ci/run_ci.sh --phase 4`)

- run `20261208T102809Z-1958f7c-barf`(커밋 1958f7c, 깨끗한 트리): `CI_VERDICT RESULT: FAIL failed_checks=12` — M1~M7·S1(모듈 CLI 없음 — 예정) · R1 `required=645 missing=178`(남의 ID) · R3 `not_executed=9`(창 모드 9) **`failed=1` = PS-T11** · V6 `xml=1117 static=1117` · V11 orphans 0 · L1 위반 0 · T1·PI PASS · G1 dirty False. 내 39 ID = 모두 실행·통과.
  - **PS-T11**(`test_test_directories_exist`, P1 ID): `--phase 4`면 `tests/module`에 suite ≥ 1을 요구 — 이 가지엔 tests/module suite가 없다(M·T·K·C 소유, 그쪽 병합으로 해소). 내 변경과 무관(P4-S 단계 1 CI는 `--phase 3`이라 안 걸림).
- **마지막 run `20261208T104356Z-031ab20-s3kk`**(커밋 031ab20, 깨끗한 트리): `CI_VERDICT RESULT: FAIL failed_checks=12` — 같은 12(M1~M7·S1 · R1 missing 178 = 남의 ID · R3 `not_executed=9 failed=1` = 창 모드 9 + PS-T11). C6 `Overall Summary: 1117 test cases | 0 errors | 1 failures`(PS-T11만) · V3 `CHECK files=484 errors=0` · V6 `xml=1117 static=1117`(단계 1의 1078 + 내 39) · V11 orphans 0 · L1 `violations=0 files=520` · T1·PI PASS · R4 656 · G1 `dirty=False`. **ST-T01~10 · RW-T01~18 · IT-SM-01~11 = 39개 모두 실행·통과**(missing·not_executed·failed 어디에도 없음). 이 뒤 커밋은 이 메모뿐.
  - 첫 run의 C6 GdUnit 실패 5줄 중 PS-T11 외 4 = 벽시계·프레임 시험(`test_validation_time_grows_linearly_with_lexical_issues` · `test_many_issues_in_a_large_file_scan_in_linear_time` · `test_hub_shader_warmup` 2) — 그때 부하 평균 16~17(여러 작업자 CI 동시). 같은 3 suite만 다시 돌려 `36 test cases | 0 failures`(재현 안 됨 — 브리프 §2 알려진 함정).

## 6. 변형 실행 (PHASE4_PLAN 부록 B-2 — 원형 P5)

| ID | 원형 입력 | 이번 입력 |
|---|---|---|
| RW-T16 | 실제 robo_factory world.json | 견본 robo_factory(`tests/support/p4_world_fixture.gd` — 해금 = GAME_DESIGN §7.1 `stage_completed adventure_island.s10`, 스테이지 2) + W1 대역 |
| IT-SM-08 | 같음 | 같음 |

- W1 수치가 필요한 행(RW-T09·T10·T16, IT-SM 전부)은 **W1 대역**(정본 미션 표·보상·완료 규칙을 옮긴 견본, 보드는 한 줄 `...G`)으로 돌렸다 — 실제 W1(`modules/adventure_island`)은 P4-C 가지에 있고 main에 없다(Q-P4-15). **단계 4(P4-I)에 실제 W1로 다시 돈다.**

## 7. Queen 결정 요청

- **Q-A1** CR-A1(MissionService 선택 인수 clock) 승인 여부.
- **Q-A2** N-A06: 보석 수집·사용 블록 기록 경로 — StageResult에 필드 더하기(DATA_MODEL §10.9) vs RunReport를 평가 사슬 apply_success까지 넘기기. P4 게이트엔 영향 없음(W1 업적은 world_completed 하나).
