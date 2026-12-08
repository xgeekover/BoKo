# Phase 4 메모 — P4-I2 단계 4-2 조립 · 시연 · 측정 (작업자 메모, 정본 아님)

> **병합 가능 지점 = `239d2c1`** — 끝 run **`20261208T145910Z-239d2c1-fvq8`**(`--phase 4`, 깨끗한 트리): C6 `1400 test cases | 0 errors | 0 failures | 0 orphans` ·
> `required_tests.json` failed = [] · **R1 `required=645 missing=0`** · C6 로그 `PENDING` 0 · V·M1~M7·S1·L1·T1·PI·R2·R4·R5·G1 PASS · R3 `not_executed=9 failed=0`
> (창 모드 9뿐 — 화면 잠김) → **끝 조건 충족**. 같은 커밋 2·3회차 `20261208T152124Z-239d2c1-6itr` · `20261208T153806Z-239d2c1-bsz7` 같은 판정. 이 뒤 커밋은 이 메모뿐.

> 지시: Queen → P4-I2(2026-12-08). 기준 커밋 `a6f300a`(`git merge-base --is-ancestor a6f300a HEAD` 참 — 작업 트리 깨끗). 계획 ID 3: **IT-LO-02 · SCN-04 · SCN-05**.
> 읽은 것: `PHASE4_STEP4_BRIEF.md` §2 · `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE4_PLAN.md`(게이트 판정 줄 · 부록 B-1 VR-4 · 부록 C E-4·E-7·E-9·E-11) ·
> `docs/_shared/BRIEF.md` D-071~D-085 · TEST_PLAN §3.14 SCN-04·05 · §3.8 IT-LO-02 · §5.7 · §6.2 REQ-PROC-141~145 · `PHASE4_NOTES_{D,I1,G}.md`(+ H·U·R·A·C 필요한 절).
> 임시 파일 = `build/scratch/p4i2/`. 일을 나눠 **하위 작업자 5**(같은 worktree · 파일 소유를 나눔 · 커밋·검토는 P4-I2만): `screens`(UX-A01·A02·A06·A03 ·
> IT-LO-06·08) · `w1ui`(UX-A08·A10 · E-9 UX-A07·A11 · AUTO-UXH 실제 W1) · `engine`(IT-CE-01·15 · INST-T02 · IT-SL-01·02·03 · IT-LO-02) · `perf`(BENCH-05 ·
> 전환 예산 · judge_perf pt01 · Windows zip · U-MS-18) · `uxfix`(원형 재실행이 찾은 화면 결함 고치기 — §2).

## 1. 진행

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| 1 | SCN-04 headless `tests/scenario/test_w1_playthrough.gd` + `ScenarioDriver` 구현 | 통과 | `90ec49f` |
| 2 | SCN-04 창 짝 시험 `tests/ui/test_w1_playthrough_windowed.gd` + AUTO-P4-01 `w1_full` | 창 실행 대기(GdUnit 창 — 잠긴 화면) · 같은 대본 창 실행(GdUnit 밖) PASS · 같은 몸통 headless PASS | `e1fdf42` |
| 3 | SCN-05 `tests/scenario/test_learning_objectives.gd` | 통과 | `90ec49f` |
| 3 | IT-LO-02 `test_switch_updates_module_texts` | 통과 | `e987625` |
| 4 | VR-4 원형 재실행(§4 표) | 전부 원형으로 · 창 3개는 창 실행 대기 | `e987625` · `94c99fb` · (screens — §2 고침과 함께) |
| 5 | E-9 UX-A07·A11 모듈 문장 · §1.3 네 행 · text_limits 범주 4 | 통과 | `94c99fb` |
| 6 | 측정(BENCH-05 · transitions[] · budgets · pt01 · zip · U-MS-18) | 끝 — §5 | `ecdf46b` |
| 6 | C6·W1 시간 실측 | C6 3회 — §5.3 · W1 = 창 실행 대기 | |
| 7 | AUTO-P4-01 W1 전체 · AUTO-UXH 실제 W1 | 끝 — §6 | `e1fdf42` · `94c99fb` |
| 8 | 창 모드 | 화면 잠김 → `tools/development/run_windowed_gate.sh`(창 실행 대기) | |

## 2. 연결 빈틈 · 화면 결함(제품 최소 수정 — 하나씩)

- **N-I2-01** `presentation/explore/world_hub_controller.gd` `ANCHOR_STAND_OFF` 1.6 → **1.2**: 미션 끝 도착 자리(NPC 마커 앞) 거리가 상호작용 한계
  `PlayerTuning.INTERACT_DISTANCE`(1.6 m)와 **같아** 부동소수 오차로 그 NPC가 상호작용 대상이 되지 않았다(루미 앞에 섰는데 E가 먹지 않음). SCN-04가 찾음.
  시험: `test_w1_hub.gd` 도착 시험에 "거리 < 상호작용 거리 · 도착 뒤 대상 = 바우"(강화).
- **N-I2-02** `presentation/hud/dialogue_box.gd` `_finish`: **먼저 자기 모달을 닫고 그다음 `finished`**. 전에는 finished 안에서 허브가 연 미션 패널을 뒤이은
  `close_modal(&"dialogue")`("그 위에 쌓인 것"까지 닫음)가 함께 닫아 **NPC에게서 미션을 받을 수 없었다**(실제 셸에서만 — 로컬 오버레이 길에선 안 드러남). SCN-04가 찾음.
  시험: `test_p4_shell_wiring.gd` `test_npc_intro_dialogue_leaves_the_mission_panel_open`.
- **N-I2-07** `presentation/app/composition/composition_root.gd` 개발 인수 `--module-root=` 여러 번 = 그 루트들(디버그 빌드만 — 전에는 마지막 하나). AUTO-P4-01
  `w1_full`이 W1 + 견본 W2로 돌게(창 짝 시험과 같은 루트).
- **N-I2-08** `presentation/menus/world_map/world_map_screen.gd` 이름표: 마우스 누름이 포커스(focus_entered → 고르기)를 먼저 옮겨, **안 골라진 섬 이름표를 한 번 눌러도
  곧바로 들어갔다**(WF-03 "클릭 = 선택" — 카드·「스테이지 목록」을 볼 틈 없음). 그 누름이 막 고른 섬이면 이번 누름 = 고르기만. 키보드(←→ 포커스 → Enter)·pressed만
  오는 길은 그대로. AUTO-P4-01 `w1_full`(실제 마우스)이 찾음. 시험: `test_world_map_screen.gd` `test_mouse_click_on_an_unselected_tag_selects_without_entering`(push_input).
### 2.1 원형 재실행이 찾은 화면 결함(하위 uxfix — 시험·판정 기준 그대로, 제품만 · 커밋 `239d2c1`)
- **N-I2-10 D1** 코치 ⏭ 건너뛰기(`coach_overlay.gd` `_place`)가 (w − 244, 104) 고정 → Compact에서 프로그램 머리줄 ↷와 겹치고 대상 타일과 0 px·구멍 8 px 덮음(**headless
  UX-A02 실패**). 퍼즐 화면(내부 함수 `_coach_skip_zones`)이 안전 구역 둘(팔레트 타일 위 띠 · 보드 위 띠)을 넘기고 코치(내부 함수 `_place_skip`)가 구멍에서 ≥ 12 px 자리를
  고른다(Compact (1056,84) 212×64 · Regular (1684,104)). 구멍이 ①을 덮으면 ② 보드 오른쪽 위 — WF-08 "오른쪽 위" 글자 그대로는 아님(단계 6 문구). UX-A02 실패 → 통과.
- **N-I2-11 D3** en `core.ui.status.need_blocks` "Put in some blocks first" → "Add blocks first"(Compact 상태 칩 — 모든 스테이지 시작 상태, ko·키 그대로).
- **N-I2-12 D4** 보상 별 기준(Criterion) 줄바꿈(고정 열 282/336) · **N-I2-13 D5** 월드맵 Tagline 최소 폭 240(제안 "Head 아래 줄"은 카드가 커져 Compact에서 W1 이름표
  누름 자리를 덮어 `test_world_map_screen` 실패 → 쓰지 않음) · **N-I2-14** 미션 패널 몸통 ScrollContainer(Compact 큰 글자 747 px > 720 — N-R09와 같은 꼴, 단추 줄 고정) ·
  **N-I2-15** 설정 소리 이름 줄바꿈·언어 카드 HFlow(xx 큰 글자 Compact 넘침 — 고치기 전부터 있던 것).
- 창 UX-A03 몸통 진단(창 지킴이만 건너뛴 headless 사본, 커밋 안 함): **118줄 → 0**(남은 2 = headless에서 늘 실패하는 "실제 창" 단언) · IT-LO-08 진단 4/0.

## 3. 계획 ID (내 몫 3)

### SCN-04 `test_w1_full_autoplay` (headless)
- 길(E-11): 새 저장(`"first_run": true`) → 첫 실행 화면(언어 ko 카드 → 「다음」 → 별명 「건너뛰기」) → T4 → W1 허브(첫 진입 = 오프닝 컷신 **끝까지** 33.7 s →
  조작 카드 ✕) → 미션 5개: NPC 상호작용(InputManager.trigger interact) → 수락 대사 「다음」 → 미션 패널 「시작!」(accept + T7) → 퍼즐(새 블록 카드 「좋아!」 ·
  튜토리얼 s01·s02 · 편집 연산으로 ★3 기준 해답 · 「실행」) → 보상(「다음 단계」 T10 / 미션 끝 「섬으로」 = 허브 + 완료 대사 / s10 「새 섬으로」 = 월드맵 → W1
  「들어가기」) → 끝에 HUD 🗺 → 월드맵. 모든 진행 = 화면 단추 `pressed`(보이고 켜진 단추만)·입력 의도·편집 연산 — 서비스 지름길 없음.
- 단언: 12 스테이지 ★3 · stage_evaluated 각 1 · first_clear · 지갑 코인 650 = grant 합 · XP 775 = grant 합 · 미션 m01~m05 completed · 월드 완료 · 별 36 ·
  s12 grant에 `cos_hat_leaf` · `ach_world_complete` · 허브 변화(state_props — 미션마다 그 소품만 새로 켜짐, 끝에 6개 모두) · 미션 끝 허브 Route = 그 NPC 마커 +
  outro_mission · 월드맵 W1 completed 36/36 · 견본 W2 s10 전 locked → s10 뒤 open + 「새 섬이 열렸어!」 · 막힘 0 · BokoLog ERROR 0.
- **SCN-04◐**: "W2 열림"만 P4 변형(견본 `p4_w2/robo_factory` 카드 상태 — 원형 P5), W1 12 스테이지는 원형. 시계 = 제품 `SystemClock`(N-I2-03).

### SCN-04 창 짝 시험 (ID 없음 — E-4) `tests/ui/test_w1_playthrough_windowed.gd`
- AUTO-P4-01 `w1_full` 대본(214걸음 — `p4_plans.gd`, 스테이지 JSON의 ★3 해답에서 만듦)을 GdUnit 안 실제 셸에서 같은 몸통(`p4_flow.gd`)으로: 마우스 누름·끌기·휠
  (`Viewport.push_input`) · E 키 · 허브 걷기 W/A/S/D(`Input.parse_input_event`). m01 = 걸어가서 E · m02 = 도착 자리에서 E · m03·m04 = HUD 🗺 → 📋 → 타일 →
  미션 패널 · m05 = 「새 섬으로」 뒤 월드맵에서 W1 → 📋. 첫 블록 = 끌기, 나머지 = 누르기(튜토리얼 스테이지는 코치 구멍 안 누르기만), 숫자 = 칩 → 말풍선 ± → 닫기.
- 상태: **GdUnit 창 실행 = 창 실행 대기**(잠긴 화면 — 지킴이). 진단(창 지킴이만 건너뛴 사본, 커밋 안 함) headless GdUnit = `W1_WINDOWED RESULT: DONE steps=214/214
  findings=0 ms=89276` · **같은 대본 창 실행**(GdUnit 밖 `run_p4_flow.sh` — 잠긴 화면이어도 그렸다) = `AUTO_P4_01_VERDICT RESULT: PASS` 196 s(§6).

### SCN-05 `test_learning_objectives_coverage` (headless)
- 주제 5 → 목표·스테이지: (a) obj_move s01·s04·s05 · (b) obj_turn s02·s03·s08 · (c) obj_jump s06·s11 · (d) obj_sequence s01~s11 · (e) obj_pathfinding s08·s11·s12.
  새 저장 0/total → 공개 흐름(T5·T6·T7·accept·InstantPresenter)으로 스테이지마다 learning_progress 대조(목표별 completed = 끝낸 스테이지 셈) → 끝 8 목표 모두 completed = total.

### IT-LO-02 `test_switch_updates_module_texts` (headless — 하위 engine)
- 실제 셸 · 실제 W1 · 모듈 카탈로그 등록(제품 부팅 경로). 대화 말풍선 열린 채 ko → en → ko(섬 이름·루미 이름·m01 수락 대사) · 미션 패널 열린 채 ko → en → ko
  (섬·NPC 이름 · m01 제목 · s01 briefing · 학습 목표 둘) — 각 문장 = 그 언어 `locales/<loc>.json` 값, 키 모양 0, 화면 인스턴스·씬 세대·흐름·세션·저장 문서 그대로,
  en ≠ ko(공허 대조 아님). 변이(카탈로그 뒤바꿈)로 실패 확인.

## 4. 변형 실행 표 (VR-4 — PHASE4_PLAN 부록 B-1, ES-T03·T10은 P4-G가 끝냄) · run_id = §7 끝 CI

| ID | 원형 입력(이번) | 남은 변형 | 결과 |
|---|---|---|---|
| IT-SL-01 | W1 s01~s03 ★3 공개 흐름(T5·T6 · m01 수락 · T7 · 실행 · T10 · m02 수락 · T11 · T16) → FileSaveStorage 같은 루트로 다시 조립 → 별·코인·XP·미션·통계 같음 | 없음 | 통과(headless) |
| IT-SL-02 | 위 흐름이 만든 `last_location {adventure_island, NpcLumi}` + en·배율 1.25 → 실제 셸 「이어하기」 → SceneManager HUB → 보코가 NpcLumi 앞(E-13) | 없음 | 통과 |
| IT-SL-03 | 실제 셸: 허브 게시판 → 스테이지 선택 s01 → 미션 패널 「시작!」 → 퍼즐 블록 3 → 「섬으로」 → 다시 조립 → 같은 길 → 편집기에 그 블록들 | 없음 | 통과 |
| IT-LO-06 (창) | P1 화면 15 + **W1 흐름 25상태**(월드맵·오프닝 자막·탐험 HUD·대화·미션 패널·스테이지 선택·새 블록 카드·퍼즐 s01 9상태·일시정지 둘·📜·보상·진행 중 허브) × ko·en | P6 화면 · 견본 W2 잠긴 카드(원형 P5) | 창 실행 대기(진단 headless 통과) |
| IT-LO-08 (창) | 같은 순회 × 의사 로캘 xx × 창 2 — P4 화면은 UX-A03 몸통 + UX-A01 크기 몸통 | 같음 | 창 실행 대기(진단 headless 통과) |
| UX-A01·A02·A06 | W1 흐름 25상태 + 화면 표 22상태 × 창 2 × ko·en | P6 화면 | §2.1 고친 뒤 통과(고치기 전 A02 실패 — D1) |
| UX-A03 (창) | 같은 46상태 × 126조합 | 같음 | 창 실행 대기(진단 — §2.1 전/후 줄 수) |
| UX-A08 | 실제 W1 12 스테이지 × 8상태 × C-11 조합(12,096 방문) + 📜 미션 패널 보상 줄 144 — 견본 8×8 = ID 없는 보조 | 없음 | 통과 |
| UX-A10 | W1 12 × 해상도 17(204 측정 · 판정 170 = iso_default) — 견본 7 + D-062 탐침 = 보조 | 없음 | 통과 · iso_low 보고 §8 |
| IT-CE-01 | 실제 W1 12 스테이지(stage_list 순서) × ★3 — `StageManager.open_stage`, 앞 성공이 다음을 엶(잠금 우회 없음) | 없음 | 통과 |
| IT-CE-15 | 같은 입력 × 속도 1.0·3.0 × 33 ms 프레임(판정 그대로) | 없음 | 통과 |
| INST-T02 | 실제 평가 사슬에 붙은 W1 s01 세션 — ★3 해답 즉시 실행 = EXPLORED · 평가·보상·진행·저장 쓰기 0 · 다음 스테이지 잠김 그대로(+ 같은 해답 Run 대조 = 평가 1·보상 1) | 없음 | 통과 |
| ES-T03 · ES-T10 | (P4-G 단계 3 원형 — `20261208T120337Z-1d56e0e-km8k`) | — | — |

- 위 headless 행 run_id = **`20261208T145910Z-239d2c1-fvq8`**(셋 다 같은 판정). 창 행(IT-LO-06·08·UX-A03) = 창 실행 대기 — `run_windowed_gate.sh`의 run_id로 채운다.

## 5. 측정 (M4-DEV = 참고값, 기준 기기 아님 — `docs/release/perf/2026-12-08_M4-DEV_P4_w1_transitions.md`)

### 5.1 BENCH-05 W1 축약 · PT-01 (하위 perf) — **측정 조건 위반(MC-1·MC-2 — 같은 기계의 다른 Godot · dirty 빌드)**: 모든 값 "판정 불가, 참고"
| 지표 | 창 1920×1080 중앙값(최소–최대, 5) | headless | 예산(§5.8) |
|---|---|---|---|
| `world_enter_ms` 첫 | **988.0** (969–1055) · 최대 프레임 494 | 594.7 | 3000 |
| `stage_enter_ms` 첫 | **1027.4** (987–1239) · 최대 프레임 332 | 794.6 | 1500 |
| `stage_exit_ms` 돌아오기 | **1115.8** (1061–1160) · 최대 프레임 426 | 794.1 | 2000 |
- `judge_perf.py pt01`: `TRANSITION_BUDGETS: ok rows=3 over=0 device=ref_dev` · `PT01_RESULT: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=10`(게이트 아님).
- 관찰: 전환마다 덮개가 다 덮은 동안 320~540 ms 프레임 하나(U-AR-26 예상 240 ms보다 큼 — 렌더 첫 그리기 추정, 덮개 밖 끊김 0) — RD-LOW `world_enter_ms`의 가장 큰 위험.
  교차 진입(월드 둘)은 못 잼 · 이전 월드 캐시 검사 = 월드 하나라 공허.
- 결과 형식 `transitions[]`(PERFORMANCE_PLAN §7.2 한 줄) · `budgets.json` `transitions_ms` 3000/1500/2000 · judge_perf가 사본 상수 대신 budgets.json(P4-D CR-D2 끝).

### 5.2 Windows 벤치 zip · U-MS-18
- zip(커밋 안 함): `BoKo_bench_windows_e987625.zip` · 43,747,960 B · SHA-256 `1e20a19edfeab5d613caeb9951c16b09c56ba9058296c4482abc797b48702def` — **dirty 빌드**(그때 작업 트리) →
  커밋된 깨끗한 트리에서 `build_windows_bench.sh --step all`로 다시 만들어 HOWTO 줄을 바꿔야 한다(MC-6 — 변경 요청 CR-I2-5).
- **U-MS-18 실측**(MT-191 뜻 — 내보낸 릴리스 빌드에서 ResourceUID가 모듈 파일 uid를 아는가): 실제 `macos` 프리셋 W1 **5/5** · 견본 포함 빌드 **8/8**(W1 5 + `uid_ok` 3) ·
  릴리스 부팅 `started`, W1 REGISTERED(격리 아님) · 대조 견본 uid 위장 = `SECURITY_SCENE_UID_MISMATCH` → `U_MS_18 RESULT: PASS real=PASS fixture=PASS`
  (`tools/development/check_export_uids.{gd,sh}`). MODULE_SYSTEM §14.1 U-MS-18 "미실측" → 실측 통과(정본 줄 = 단계 6).

### 5.3 C6·W1 시간 실측(단계 6 타임아웃 개정용)
- C6(`--phase 4` 전체 CI의 C6 단계, 커밋 `239d2c1`, 1,400 testcase): **981.4 · 975.2 · 972.1 s**(중앙 975.2 — 지금 한도 2400 s. 실측 × 5 = 약 4,880 s).
  측정 때 같은 기계의 다른 작업자 Godot으로 부하 평균 4~10(조용한 기계면 더 짧을 것 — P4-I1 때 630 s). SCN-04 한 시험 = 118 s.
- W1(창 suite) = **창 실행 대기**(잠긴 화면 — 측정 못 함). 추정 위험: UX-A03 원형(46상태 × 126조합 — screens 추정 약 8분) + SCN-04 창 짝(창 196 s 실측 —
  GdUnit 밖) + 기존 창 suite → **지금 W1 한도 1200 s를 넘을 수 있다**. `run_windowed_gate.sh` 요약 줄이 W1 초를 찍는다 → 단계 6 개정(실측 × 5).

## 6. 자동 대리 점검(D-052 — MAN-P4-01 · UX-H 객관 몫)

### 6.1 AUTO-P4-01 W1 전체(`run_p4_flow.sh --plan w1_full --save empty --module-root res://modules,res://tests/fixtures/modules/p4_w2`)
- **창 실행(1280×720, GdUnit 밖 — 잠긴 화면이어도 그렸다)**: `AUTO_P4_01_VERDICT RESULT: PASS crash=0 log_error=0 stuck=0 not_found=0 blank=0` · 214/214 걸음 · 196 s ·
  그림 19장(판정 = 빈 그림 0) → `build/evidence/P4/demo/auto_p4_01_w1_full_windowed/`(git 무시). 직접 열어 봄: 첫 실행 · 오프닝 자막 · 허브 첫 진입 · s01 보상
  (별 차례·코인 세기 도중) · m01 뒤 허브(루미 앞 「E · 클릭 말하기」) · s10 뒤 「새 섬이 열렸어!」 로보 공장섬 카드 · 끝 월드맵.
- headless: 같은 결과 PASS 106 s.
- 검출 목록(첫 실행들에서 대본이 찾은 것 — 고친 것): N-I2-08 이름표 한 번 = 들어감(제품 — 고침) · Compact 팔레트 아래 타일이 ▲▼ 띠에 가림 = 넘겨 보기 필요(제품 정상 —
  대본에 휠 넘겨 보기) · 프로그램 영역 숫자 칩 위 휠 = 숫자 바뀜(편집기 설계 — 대본은 세로 막대 위에서 휠) · 보상 화면에 `NewWorld` 이름이 카드와 단추 둘(대본은
  `Buttons/NewWorld`로 — 변경 요청 CR-I2-3).
- 사람 몫(이해해서 푸는지·재미·톤)은 만들지 않았다 — MAN-P4-01 = 사람 확인 대기.

### 6.2 AUTO-UXH 실제 W1(하위 w1ui — `tests/unit/tools/test_uxh_check.gd`)
- **H05**(§6.14 행마다): PASS 19 — 버튼 올림·누름 · 블록 집기 · 놓을 자리 미리 보기 · 끼움 · 빼기 · 되돌리기 · 실행 시작 · 한 단계 · 멈춤 · 처음 자리로(3D) · 목표 진행(s03) ·
  성공 · 실패 · 경고(s05) · 구름 발판(s10, 3D) · 별·코인(보상) · 한도 도달·놓을 수 없음(s12) / **사람 확인 요청 1**: 업적 토스트(P6 몫).
- **H07**: PASS 4 — 월드맵 열림/잠김 ΔL* 16.6 + 🔒 · 스테이지 선택 열림/잠김 타일 ΔL* 0(색 같음 — 아이콘 cap ↔ lock으로만) · 성공 배너/실패 패널 ΔL* 0(둘 다 #FFF7E6 —
  아이콘으로만) → 규칙(ΔL* < 15면 다른 표지)대로 PASS, 색 차이 0은 사람 확인 몫으로 적는다.
- **H13** PASS(7화면 × ko·en × 조합 8 — 문제 0) · **H10** PASS(7화면 + 모듈 문장 338 — 0) · **H02** 구역 PASS + 사람 확인 요청 3줄(왼쪽 위 단추 자리: 퍼즐 (12,4) ↔
  허브 (16,12) ↔ 월드맵·스테이지 선택 (48,48) — D-Q3 그대로).

## 7. 실제로 돌린 명령과 결과(요약 — 하위 작업자 몫 포함)

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor a6f300a HEAD` | 참 |
| SCN-04 suite(오프닝 끝까지) | `1 test cases \| 0 errors \| 0 failures` — `SCN_04 RESULT: stages=12 stuck=0 errors=0 ms=116152`(그 전 실패 = N-I2-03 FakeClock · N-I2-01 · N-I2-02 · 내 도우미) |
| SCN-05 suite | `1 \| 0` — `SCN_05 RESULT: topics=5 objectives=8 stages=12` |
| `test_w1_hub` · `test_p4_shell_wiring` · `test_world_map_screen`+`test_playcheck_contract`+`test_auto_p4_01` | `9 \| 0` · `5 \| 0` · `20 \| 0` |
| engine 4 suite(IT-CE · INST · IT-SL · IT-LO) + 하네스 회귀 4 suite | `50 \| 0` · `35 \| 0` |
| w1ui 6 suite(UX-A08·A10·A07·A11·text_limits·uxh) | `28 \| 0` |
| perf(test_judge_perf · summarize_bench · bench_runner_smoke · bench_launcher) | `5 \| 0` · `7 \| 0` · `5 \| 0` · `8 \| 0` |
| `run_p4_flow.sh --plan w1_full`(headless · 창) | PASS 106 s · PASS 196 s |
| 창 짝 시험 몸통 진단(headless GdUnit — 커밋 안 함) | `W1_WINDOWED RESULT: DONE steps=214/214 findings=0 ms=89276` |
| R1 `run_all.py` | 0(`R1 ALL PASS` 192/192) |
| `run_ci.sh --phase 4` ×3(커밋 `239d2c1`, 깨끗한 트리) | **`20261208T145910Z-239d2c1-fvq8`** · `…152124Z-239d2c1-6itr` · `…153806Z-239d2c1-bsz7` — 셋 다 `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 `not_executed=9 failed=0`(창 모드 9)뿐** · C6 `1400 \| 0 errors \| 0 failures \| 0 orphans` · R1 `required=645 missing=0` · PENDING 0 · V3 `CHECK files=583 errors=0` · L1 `violations=0 files=667` · M3·M6 `stages_solved=12 checks=157` · S1 SOLVE_CASE 12 · R4 656 · G1 `dirty=False` |
| `run_p4_flow.sh --plan w1_full`(커밋 `239d2c1` — 화면 고친 뒤 다시) | headless PASS 107 s · 창 PASS 194 s(그림 19 → `build/evidence/P4/demo/auto_p4_01_w1_full_windowed/`) |
| 창 모드 `run_windowed_gate.sh` | **돌리지 않음 — 창 실행 대기**: `CGSSessionScreenIsLocked=Yes`(시작·끝 확인) |

## 8. 변경 요청 · Queen 결정 요청

| # | 대상(소유) | 무엇 | 제안 |
|---|---|---|---|
| CR-I2-1 | 코치(P4-R) — `TutorialDirector`·`CodingEditorScreen` | screens D2 · uxfix 같음(UX-A02·A03 검사는 두 번째 크기에서 구멍 없는 상태만 본다): 창 크기·배치 모드·글자 크기가 바뀌면 팔레트 타일을 다시 만들어 코치 대상이 null — 그 단계의 어둡게·구멍이 돌아오지 않는다 | `TutorialDirector.refresh()`(지금 단계 다시 보이기)를 화면 RESIZED·THEME_CHANGED에서 — 단계 6 |
| CR-I2-2 | `LocalizationManager.register_pseudo_locale`(Core) | w1ui (b): 의사 로캘 xx를 Core 카탈로그만 만든다 — L-4 "모든 값". 시험이 모듈 xx를 직접 등록했다(N-w1ui-02) | 모듈 카탈로그도 xx로 만드는 한 줄 — 단계 6 |
| CR-I2-3 | 보상 화면(P4-R) | 단추 `NewWorld`와 같은 이름의 카드(새 섬 카드)가 있어 이름으로 찾는 도구가 헷갈린다(기능 결함 아님) | 카드 이름 `NewWorldCard` — 단계 6 |
| CR-I2-4 | ARCHITECTURE·PERFORMANCE_PLAN(정본) | perf: 제품에 전환 표식 줄(`BOKO_MARK hub_interactive` — §2.1 T-2)이 아직 없어 벤치가 공개 API로 밖에서 잰다 | P7 |
| CR-I2-6 | 월드맵(P4-U) | uxfix: Compact에서 W2를 골랐을 때 카드 위(442)가 이름표 줄 아래(374~502)를 덮는다 — 이름표 가운데(438)만 4 px 차로 눌린다(고치기 전부터) | Compact `TAG_Y` 올리기 또는 카드 높이 상한 — 단계 6 |
| CR-I2-5 | Windows zip(사람/Queen) | 지금 zip = dirty 빌드 | 커밋된 깨끗한 트리에서 `build_windows_bench.sh --step all` → HOWTO 줄 갱신 |
| Q-I2-1 | Queen | UX-A10 D-060 ④ 재측정: **s11 iso_low Compact 1280×720 가운데 칸 깊이 31.2 px**(하한 32에 0.8 모자람 — iso_low는 보고 줄, 판정 아님) · s06 32.8 · Regular s06 45.8 · s11 43.6 | iso_low 보고 유지 또는 s11 카메라 프리셋 iso_default로(콘텐츠) |
| Q-I2-2 | Queen | W1 창 suite 한도 1200 s 초과 위험(§5.3) — 게이트 창 실행 전에 알 것 | 단계 6에서 실측 × 5 |
| Q-I2-3 | Queen(단계 6 문서) | N-I2-06 GAME_DESIGN §5.6 W1 주제 ↔ 스테이지 배치 표 ≠ 데이터·W1 §2.1((d) s12 없음) | GAME_DESIGN 표를 W1 §2.1에 맞춤 |

## 9. 정본과 다르게 한 곳 · 내가 정한 것 (N-I2)

- **N-I2-03** SCN-04·창 짝 시험 시계 = `SystemClock`(TestServices 기본 FakeClock 아님): HookHost 예약·컷신 60 s 상한이 ClockPort 시간을 쓰므로 멈춘 시계면 오프닝이 끝나지
  않는다(첫 실행에서 75 s 막힘으로 나옴 — 제품 결함 아님, 시험 대역 문제).
- **N-I2-04** ScenarioDriver의 사람 몸짓 대신: 허브에서 NPC까지 걷기 = NPC 앵커 앞에 세우기(`place_at` — 허브가 미션 끝에 쓰는 같은 계산, 도착 자리에서 대상이 잡히면 그대로) ·
  블록 끌기 = 제품 편집 연산. 그 밖 입력은 단추 `pressed`(보이고 켜진 단추만)·`InputManager.trigger`. 실제 GUI 입력·걷기는 창 짝 시험(같은 길).
- **N-I2-05** s10 보상은 주 행동 「새 섬으로」(월드맵)를 누른다 — 그 길엔 m04 완료 대사가 없다(제품 동작: 월드맵 → W1 들어가기 = 생성 지점).
- **N-I2-06** GAME_DESIGN §5.6 W1 행 ≠ 데이터(Q-I2-3). SCN-05 판정(주제마다 ≥ 1)은 둘 다 만족.
- **N-I2-09** 창 짝 시험·AUTO-P4-01 w1_full의 미션 받는 길을 섞었다: m01·m02 = NPC(걷기·도착 자리 E), m03·m04·m05 = 월드맵 📋 → 타일 → 미션 패널(WF-05 길) — 걷기 길 찾기
  (바우·솔은 장애물 사이)를 도구에 넣지 않고 두 제품 길을 다 지난다. headless SCN-04는 다섯 미션 모두 NPC.
- 하위 작업자 N(요약): engine N-E1~E5(IT-SL-02 앵커 상수 사용 · 초안 JSON 값 비교 · INST-T02 대조 실행 등) · screens N1~N9(상태 먼저 만들고 조합 돌기 · 보상 연출
  `finish_animation` 뒤 측정 · 퍼즐 상태 = s01) · w1ui N-w1ui-01~05(세션 공개 생성자 · 모듈 xx 직접 등록 · 미션 패널 높이는 UX-A08 밖 보고 줄 → §2.1에서 고침) ·
  perf(돌아오기 = `world_enter/return/stage_exit_ms` · 벤치 준비 = 첫 진입·안내 본 기록 · U-MS-18 견본 프리셋은 build 사본에만).
