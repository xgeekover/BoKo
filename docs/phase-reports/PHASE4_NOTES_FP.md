# Phase 4 단계 6 — P4-FP 퍼즐 위 화면 수정 메모 (작업자 메모, 정본 아님)

> 지시: Queen → P4-FP(2026-12-09). 범위 = `PHASE4_STEP6_BRIEF.md` §3.2(공통 규칙 = `PHASE4_STEP2_BRIEF.md` §2·§3). 계획 ID 새로 없음.
> 읽은 것: 단계 6 브리프 전체 · 단계 2 브리프 §2·§3 · `PHASE4_REVIEW.md` R-β 절(변이 표 · RB-01~03·09·10) · `docs/_shared/BRIEF.md` D-084·D-085·D-086 ·
> `PHASE4_NOTES_R.md` · `PHASE4_NOTES_I2.md`(N-I2-10~15 · CR-I2-1·3) · UI_UX_SPEC §5.11·§5.12·§6.11·§6.12·§8 · WF-08 §3 · WF-09.
> 기준 커밋 `e6aa807`(`git merge-base --is-ancestor e6aa807 HEAD` 참 — 작업 트리 깨끗). 임시 파일 = `build/scratch/p4fp/`.
> R-β 변이 정의 원본(`muts.json` — old/new 바이트)을 그대로 읽어 같은 뜻으로 다시 넣는다(§4).

## 1. 진행

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| 1 | RB-01 코치 키보드 덫 · RB-02 첫 말풍선 「건너뛰기」 · RB-03 Q-R1 되돌림 · RB-09 말풍선 자리 · CR-I2-1 대상 다시 찾기 · N-FP01 s02 t3 실행 단추 | 재현 → 고침 → 통과 | (이 커밋) |

## 2. 재현 → 고침 → 통과 (지적마다)

| 지적 | 재현(고치기 전 — 실제 키·클릭) | 고침 | 통과 시험 |
|---|---|---|---|
| RB-01 | `test_fp_coach_keyboard` 고치기 전 실행 `repro_coach`: 카드 Enter 뒤 초점 없음 · Tab 40번 = `TopBar/Pause → … → BoardOverlay/CameraTop` 반복(코치 0) · Enter·Esc 무효 · Esc = 일시정지 · 한 단계 말풍선 초점 없음 · Space 무효 | 코치 [다음]·「건너뛰기」 Tab 사슬 맨 앞(어둡게 막는 동안은 + 구멍 대상의 키보드 자리만) · 단계를 보이면 초점(tap → [다음], 팔레트 타일 → 그 타일을 고른 팔레트, 단추 → 그 단추, 그 밖 어둠 → 「건너뛰기」) · Esc = 코치 닫기(카드 다음, 일시정지 앞) · 카드·코치가 닫히면 초점 = 팔레트(한 단계 말풍선 = 한 단계 단추) | `test_rb01_*` 5 |
| RB-02 | 같은 실행: 「건너뛰기」 실제 클릭 뒤 말풍선·어둠 4조각 그대로 | 화면이 `coach.skip_pressed`를 받아 한 단계 첫 말풍선이면 닫기(튜토리얼은 TutorialDirector가 받던 그대로) | `test_rb02_step_tip_skip_click_closes` |
| RB-03 | 같은 실행: 첫 진입 기록 없음 → 카드 0(`guides_allowed() == false`) | `guides_allowed()` = 세션·저장 문서가 있으면 참 — 무엇을 띄울지는 본 기록(seen_blocks·seen_tips)만 | `test_rb03_*` 2 · `test_coach_tutorial.test_guides_follow_seen_records_only`(④를 새 규칙으로) |
| RB-09 | 같은 실행: s01 t4 말풍선 (360,250) 560×110 — 1280×720 보드·프로그램 가운데와 겹침 · 1920×1080 (680,430) 같음 | 대상 없는 말풍선 = 화면이 준 구역(편집기 열 = 프로그램 + 팔레트) 오른쪽 아래 — 보드 0 · 프로그램 가운데 절반 0 · 제어 바 0 | `test_rb09_*` |
| CR-I2-1 | 같은 실행: Regular → Compact 뒤 코치 대상 null · 구멍 0 · 어둠 0 / 언어 ko → en 같음 | TutorialDirector가 해석기를 그 값에 묶어(`finder`) 코치에 넘기고 코치가 대상이 사라지거나 숨으면 프레임마다 다시 찾음(한 단계 말풍선 = 한 단계 단추) | `test_cr_i2_1_*` |
| N-FP01(새로 찾음) | 진단(커밋 안 함): s02 t3(구멍 = 「앞으로 가기」 타일 · 기다림 = 실행 시작)에서 실행 단추 실제 클릭 → 단계 그대로(어둠 밑) — 「건너뛰기」 말고 길 없음(키보드도 Tab 제한 뒤 같은 덫) | TutorialDirector `ACTION_TARGETS`(블록 넣기 → 팔레트 · 실행 시작·끝·성공 → 실행 단추): 구멍 밖이면 코치가 작은 구멍(흰 테두리, 빛 없음)으로 밝히고 누를 수 있게 — 어둠 조각 = 화면에서 구멍들을 뺀 가로 띠(구멍 하나면 전과 같은 4조각) · Tab 사슬에도 | `test_s02_t3_run_button_stays_pressable_for_run_started_step` |

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-FP)

- **N-FP01** 코치 작은 구멍: UI_UX_SPEC §5.12 "대상 바깥을 어둡게"에 더해, 지금 단계가 기다리는 사건을 일으키는 단추(실행 단추·팔레트)가 구멍 밖이면 그것도 밝혀 누를 수 있게 했다
  (W1 s02 t3 덫). 정본 문장 요청 → §6 CR-FP1.
- **N-FP02** 말풍선만 단계(대상 없음 · tap 아님)는 초점을 옮기지 않는다 — 실행 중 Enter(실행 단추를 누르던 손)가 코치를 건너뛰지 않게. Tab 사슬 맨 앞에는 「건너뛰기」가 있다.

## 4. 변이 표 (R-β `muts.json` old → new를 지금 코드에 같은 바이트·같은 뜻으로 — 한 번에 하나, 해당 suite 묶음 뒤 원래 바이트로)

(작성 중)

## 5. 실제로 돌린 명령과 결과

| 때 | 명령 | 결과 |
|---|---|---|
| 시작 | `git merge-base --is-ancestor e6aa807 HEAD` | 참 |
| 기준 | `rt.sh base_fp` = `test_{coach_tutorial,reward_screen,mission_panel}` | `17 \| 0 failures` |
| RB 재현 | `rt.sh repro_coach` = `test_fp_coach_keyboard.gd`(고치기 전 제품) | `12 test cases \| 1 errors \| 44 failures` — 실패 9(위 표) · 통과 3(R17·R18·RB-03 둘째 = 지금 코드가 맞는 쪽) |
| 고친 뒤 | `rt.sh fix_coach3/4` = `test_fp_coach_keyboard` + `test_coach_tutorial` | `13 \| 0` · `5 \| 0` |

## 6. 변경 요청 · 결정 요청

| # | 대상 | 무엇 | 제안 |
|---|---|---|---|
| CR-FP1 | UI_UX_SPEC §5.12(FD) | N-FP01 작은 구멍 · RB-01 코치 키보드(초점 · Tab · Esc = 코치 닫기) · RB-09 대상 없는 말풍선 자리 | §5.12 코치 마크 문단에 세 문장 |
