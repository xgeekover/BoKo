# Phase 4 메모 — P4-I2 단계 4-2 조립 · 시연 · 측정 (작업자 메모, 정본 아님)

> 지시: Queen → P4-I2(2026-12-08). 기준 커밋 `a6f300a`(`git merge-base --is-ancestor a6f300a HEAD` 참 — 작업 트리 깨끗). 계획 ID 3: **IT-LO-02 · SCN-04 · SCN-05**.
> 읽은 것: `PHASE4_STEP4_BRIEF.md` §2 · `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE4_PLAN.md`(게이트 판정 줄 · 부록 B-1 VR-4 · 부록 C E-4·E-7·E-9·E-11) ·
> `docs/_shared/BRIEF.md` D-071~D-085 · TEST_PLAN §3.14 SCN-04·05 · §3.8 IT-LO-02 · §5.7 · §6.2 REQ-PROC-141~145 · `PHASE4_NOTES_{D,I1,G}.md`(+ H·U·R·A·C 필요한 절).
> 임시 파일 = `build/scratch/p4i2/`. 일을 나눠 하위 작업자 4(같은 worktree · 파일 소유 나눔 · 커밋은 P4-I2만): `screens`(UX-A01·A02·A06·A03 · IT-LO-06·08) ·
> `w1ui`(UX-A08·A10 · E-9 UX-A07·A11 · AUTO-UXH 실제 실행) · `engine`(IT-CE-01·15 · INST-T02 · IT-SL-01·02·03 · IT-LO-02) · `perf`(BENCH-05 · 전환 예산 ·
> judge_perf pt01 · Windows zip · U-MS-18).

## 1. 진행

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| 1 | SCN-04 headless `tests/scenario/test_w1_playthrough.gd` + `ScenarioDriver` 구현 | 통과(§3) | 이 메모와 같은 커밋 |
| 2 | SCN-04 창 짝 시험 `tests/ui/test_w1_playthrough_windowed.gd` + AUTO-P4-01 `w1_full` | 진행 | |
| 3 | SCN-05 `tests/scenario/test_learning_objectives.gd` | 통과(§3) | 이 메모와 같은 커밋 |
| 3 | IT-LO-02 | 하위 `engine` 진행 | |
| 4 | VR-4 원형 재실행 | 하위 `screens`·`w1ui`·`engine` 진행 | |
| 5 | E-9 UX-A07·A11 모듈 문장 · §1.3 · text_limits | 하위 `w1ui` 진행 | |
| 6 | 측정(BENCH-05 · transitions[] · budgets · pt01 · zip · U-MS-18 · C6·W1 시간) | 하위 `perf` 진행 · C6 3회는 끝에 | |
| 7 | AUTO-P4-01 W1 전체 · AUTO-UXH 실제 W1 | 진행 | |
| 8 | 창 모드 | 화면 잠김(`CGSSessionScreenIsLocked=Yes`) — 창 실행 대기 스크립트 | |

## 2. 연결 빈틈(제품 최소 수정 — 하나씩)

- **N-I2-01** `presentation/explore/world_hub_controller.gd` `ANCHOR_STAND_OFF` 1.6 → **1.2**: 미션 끝 도착 자리(NPC 마커 앞)의 거리가 상호작용 한계
  `PlayerTuning.INTERACT_DISTANCE`(1.6 m)와 **같아** 부동소수 오차(1.6000001 > 1.6)로 그 NPC가 상호작용 대상이 되지 않았다 — 미션 끝에 루미 앞에 섰는데
  E를 눌러도 아무 일도 없음(아이는 한 발 더 다가가야 함). SCN-04 첫 실행에서 앞에 세운 보코의 대상이 5 s 동안 비어 있어 찾음. 시험:
  `tests/integration/explore/test_w1_hub.gd` 도착 시험에 "거리 < 상호작용 거리 · 도착 뒤 대상 = 바우" 단언 추가(강화).
- **N-I2-02** `presentation/hud/dialogue_box.gd` `_finish` 순서: **먼저 자기 모달을 닫고 그다음 `finished`**. 전에는 `finished`를 먼저 내고 뒤에
  `UIManager.close_modal(&"dialogue")`를 불렀는데, 받는 쪽(허브 `_on_dialogue_finished`)이 그 신호 안에서 미션 패널 모달을 열면 close_modal이 "그 모달과
  위에 쌓인 것"을 닫아 **미션 패널이 열리자마자 사라졌다**(실제 셸에서 NPC 수락 대사 → 미션 패널 없음 — 아이가 NPC에게서 미션을 받을 수 없음.
  F6·시험 허브의 로컬 오버레이 길에서는 안 드러남). 시험: `tests/integration/app/test_p4_shell_wiring.gd`
  `test_npc_intro_dialogue_leaves_the_mission_panel_open`(실제 셸 — 상호작용 의도 → 대사 끝 → 스택 = explore_hud · mission_panel, 시작 켜짐).

## 3. 계획 ID

### SCN-04 `test_w1_full_autoplay` (headless — `tests/scenario/test_w1_playthrough.gd`)
- 길(E-11): 새 저장(`"first_run": true`) → 첫 실행 화면(언어 ko 카드 → 「다음」 → 별명 「건너뛰기」) → T4 → W1 허브(첫 진입 = 오프닝 컷신 **끝까지**
  33.7 s → 조작 카드 ✕) → 미션 5개: NPC 상호작용(InputManager.trigger interact) → 수락 대사 「다음」 → 미션 패널 「시작!」(accept + T7) → 퍼즐(새 블록 카드
  「좋아!」 · 튜토리얼 s01·s02 · 편집 연산으로 ★3 기준 해답 · 「실행」) → 보상(「다음 단계」 T10 / 미션 끝 「섬으로」 = 허브 + 완료 대사 / s10 「새 섬으로」 =
  월드맵 → W1 「들어가기」) → 끝에 HUD 🗺 → 월드맵.
- 단언: 12 스테이지 ★3 · stage_evaluated 각 1 · first_clear · 지갑 코인 650 = grant 합 · XP 775 = grant 합 · 미션 m01~m05 completed · 월드 완료 ·
  별 36 · s12 grant에 `cos_hat_leaf` · `ach_world_complete` · 허브 변화(state_props — 미션마다 그 소품만 새로 켜짐, 6개 모두 끝에 켜짐) · 미션 끝 허브
  Route = anchor NPC 마커 + outro_mission · 월드맵 W1 completed 36/36 · W2(견본) s10 전 locked → s10 뒤 open + 「새 섬」 표시 · 막힘 0 · BokoLog ERROR 0.
- **SCN-04◐**: "W2 열림"만 P4 변형(견본 `p4_w2/robo_factory` 카드 상태 — 원형 P5), W1 12 스테이지는 원형.
- 시계 = 제품 `SystemClock`(N-I2-03).

### SCN-05 `test_learning_objectives_coverage` (headless — `tests/scenario/test_learning_objectives.gd`)
- 주제 5 → 목표·스테이지: (a) obj_move s01·s04·s05 · (b) obj_turn s02·s03·s08 · (c) obj_jump s06·s11 · (d) obj_sequence s01~s11 · (e) obj_pathfinding s08·s11·s12.
  새 저장 0/total → 공개 흐름(T5·T6·T7·accept·InstantPresenter)으로 스테이지마다 learning_progress 대조 → 끝 8 목표 모두 completed = total.

## 4. 정본과 다르게 한 곳 · 내가 정한 것 (N-I2)

- **N-I2-03** SCN-04 시계 = `SystemClock`(TestServices 기본 FakeClock 아님): HookHost 예약·컷신 60 s 상한이 ClockPort 시간을 쓰므로 멈춘 시계면 오프닝이
  끝나지 않는다(첫 실행에서 75 s 막힘으로 나옴 — 제품 결함 아님, 시험 대역 문제).
- **N-I2-04** ScenarioDriver의 사람 몸짓 대신: 허브에서 NPC까지 걷기 = NPC 앵커 앞에 세우기(`place_at` — 허브가 미션 끝에 쓰는 같은 계산, 도착 자리면 그대로) ·
  블록 끌기 = 제품 편집 연산. 그 밖 입력은 단추 `pressed`(보이고 켜진 단추만 — 숨거나 꺼졌으면 막힘) · `InputManager.trigger`. 실제 GUI 입력은 창 짝 시험.
- **N-I2-05** SCN-04의 s10 보상은 주 행동 「새 섬으로」(월드맵)를 누른다 — 그 길에는 m04 완료 대사가 없다(제품 동작: 월드맵 → W1 들어가기 = 생성 지점).
- **N-I2-06** (문서 어긋남 — 단계 6) GAME_DESIGN §5.6 W1 행의 주제 ↔ 스테이지(배치 표: (a) s01·s04 · (d) s01~s12 …)와 실제 데이터·adventure_island.md §2.1
  ((d) obj_sequence = s01~s11, s12 없음 · 다른 주제는 데이터가 더 많음)가 다르다. SCN-05 판정 기준(주제마다 ≥ 1)은 둘 다 만족.

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor a6f300a HEAD` | 참 |
| `run_tests.sh --add tests/scenario/test_w1_playthrough.gd`(1·2회차) | 오류 — 내 시험 코드(WorldManager 질의 이름) |
| 같은 suite(3회차, FakeClock) | 실패 — 오프닝 컷신 75 s 안에 안 끝남(N-I2-03) |
| 같은 suite(SystemClock) | 실패 — 루미 앞 1.6 m에서 상호작용 대상 없음(N-I2-01) → 고침 |
| 같은 suite | 실패 — 수락 대사 뒤 미션 패널 없음(N-I2-02) → 고침 |
| 같은 suite | 실패 — 보상 「새 섬으로」 단추를 같은 이름의 카드로 찾음(내 도우미 — 단추만 찾게) |
| **같은 suite(오프닝 끝까지)** | **`1 test cases \| 0 errors \| 0 failures` — `SCN_04 RESULT: stages=12 stuck=0 errors=0 ms=116152`** |
| `run_tests.sh --add tests/integration/explore/test_w1_hub.gd` | `9 \| 0 failures` |
| `run_tests.sh --add tests/integration/app/test_p4_shell_wiring.gd` | `5 \| 0 failures` |
| `run_tests.sh --add tests/scenario/test_learning_objectives.gd` | `1 \| 0 failures` — `SCN_05 RESULT: topics=5 objectives=8 stages=12` |
| `check_scripts.gd` | `CHECK files=581 errors=0` |
