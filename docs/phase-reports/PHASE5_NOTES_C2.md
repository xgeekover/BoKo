# Phase 5 단계 1b — P5-C2 로보 공장섬 콘텐츠 메모 (작업자 메모, 정본 아님)

- 작업자: P5-C2 · 기준 커밋 `2449769`(조상 확인 — `git merge-base --is-ancestor 2449769 HEAD` = 참) · 브랜치 = 이 worktree 가지(병합하지 않음 — 단계 2에 Queen). 작업 중 Queen 전달(D-097)로 main `807d3ea`(P5-V 검증기·스키마)를 가지 안에 병합(충돌 없음).
- 지시문: `PHASE5_STEP1_BRIEF.md` §1·§2.5·§2.6 · 공통 규칙 `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE5_PLAN.md`(부록 C Q-P5-8·9·10) · BRIEF D-072·D-073·D-093~D-097 · `PHASE5_SURVEY_STRUCTURE.md` A.2 · 짝 문서 `docs/game-design/worlds/robo_factory.md` · GAME_DESIGN §4.2.1·§5·§7·§9.8 · DATA_MODEL v0.7.11 · `PHASE5_NOTES_WA.md` §3·§6 · W1 본보기 `modules/adventure_island/**` · `PHASE4_NOTES_C.md` · `PHASE4_NOTES_H.md`
- 계획 ID 없음. 소유 = `modules/robo_factory/**` · `docs/game-design/worlds/robo_factory.md` · `docs/game-design/worlds/sim/` 안 **W2 전용 새 파일**(`w2_stages.py` · `w2_build.py` · `w2_search.py` · `w2_doc.py` · `w2_head.md` · `w2_tail.md` · `out/w2_*.json`). Core·tests·tools·시뮬레이터 공유 파일은 고치지 않았다.

## 1. 진행 표

| # | 일 | 상태 | 비고 |
|---|---|---|---|
| 0 | 시작 확인 · 읽기 | 끝 | worktree = `2449769`, 트리 깨끗. `--import` 끝 0 |
| 1 | **첫날 — 의도 해답 제품 엔진 재대조** | 끝 — 의미 어긋남 0 · ID 꼴 1(§2) | Q-C2-1 |
| 2 | 스테이지 10 완전 명세 · 재설계 · 기준 해답 32 | 끝 | §3 |
| 3 | 경계 있는 탐색(par 최적성 · 개념 필수성) | 끝(s10은 블록 ≤ 8까지 — §4) | §4 |
| 4 | world.json · manifest · 허브 씬 · 로캘 ko·en · 그림 4 · 월드 완료 컷신 훅 | 끝 | §5 |
| 5 | 검증(제품 엔진 · 모듈 검증기 · 스키마 · 문장 · 창 미리보기) · CI | 끝 | §6 |
| 6 | 짝 문서 v0.3(생성물) | 끝 | §5 |

## 2. 첫날 — 의도 해답 제품 HeadlessRunner 재대조 (2026-12-11)

- **입력**: Phase 0 스케치 `docs/game-design/worlds/sim/sketches.py`의 W2 10행을 **고치지 않고** 스테이지 JSON으로 꺼냄(작업 사본 `build/scratch/c2/day1_make.py` — 커밋 안 함, 보드·엔티티·목표·팔레트·`max_blocks` 그대로, 제목·힌트 키는 자리만). 해답 = 의도 해답 10 + 스케치 메모의 실패 예시 1(s03 `반복 5번` — 월드 파일 v0.2 §4.3). 기준선 = 같은 프로그램을 같은 스케치 보드로 Phase 0 Python 시뮬레이터(`boko_sim.Runner`)에 돌린 값(= `sim/out/sketches.json` 10행과 같음).
- **경로(제품 코드 그대로, 대역 없음)**: `tools/development/content/run_reference_solutions.gd`(P4-C 도구 — 고치지 않고 `--stages <작업 사본 폴더>`로 실행) = `ExecutionLimits.merge` → `HeadlessRunner.run`(ProgramValidator · ExecutionController · BoardSimulation) → `StageEvaluator.evaluate`. P5-T 일반화 도구는 아직 main에 없다.
- **명령**: `PYTHONDONTWRITEBYTECODE=1 python3 -I build/scratch/c2/day1_make.py . build/scratch/c2/day1_stages` → `DAY1_MAKE stages=10 rows=11` · `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --stages <절대 경로>/build/scratch/c2/day1_stages/ --out …/day1_engine.json` → `REFSOL_SUMMARY stages=10 solutions=11 errors=0`(종료 0).

| 스테이지 | 해답 | 기준선 Python (성공·실패 코드·블록·명령·끝 칸) | 제품 엔진 (성공·실패 코드·블록·명령·끝 칸 · ended_by) | 경고(기준선/엔진) | 일치 |
|---|---|---|---|---|---|
| s01 | `par` 반복 4번{앞으로; 손} | 성공 · — · 3 · 8 · [4,1] | 성공 · — · 3 · 8 · [4,1] · finished | 0/0 | ✅ |
| s02 | `par` 반복 3번{앞으로; 오른쪽; 앞으로; 왼쪽} | 성공 · — · 5 · 12 · [3,1] | 성공 · — · 5 · 12 · [3,1] · finished | 0/0 | ✅ |
| s03 | `par` 반복 4번{앞으로(2); 손} | 성공 · — · 3 · 12 · [8,1] | 성공 · — · 3 · 12 · [8,1] · finished | 0/0 | ✅ |
| s03 | `fail_count_over` 반복 5번{…} | 실패 · fell_void · 3 · 13 · [8,1] | 실패 · fell_void · 3 · 13 · [8,1] · failed | 0/0 | ✅ |
| s04 | `par` 반복 4번{앞으로(2); 손; 앞으로(2); 오른쪽} | 성공 · — · 5 · 24 · [0,4] | 성공 · — · 5 · 24 · [0,4] · finished | 0/0 | ✅ |
| s05 | `par` 앞으로 → 손 → 반복 5번{앞으로; 손} → 앞으로 | 성공 · — · 6 · 13 · [8,1] | **실행 전 거부** `internal_error`(`world_unavailable: entity id must be a unique entity id`) | — | ⚠ ID 꼴(아래) |
| s05 | 같은 해답 · 컨베이어 ID만 소문자(`conv_E_1` → `conv_e_1`) | 성공 · — · 6 · 13 · [8,1] | 성공 · — · 6 · 13 · [8,1] · finished | 0/0 | ✅ |
| s06 | `par` 반복 3번{반복 3번{앞으로; 손}; 뒤로(3); 오른쪽; 앞으로; 왼쪽} | 성공 · — · 8 · 36 · [3,3] | 성공 · — · 8 · 36 · [3,3] · finished | 0/0 | ✅ |
| s07 | `par` 반복 4번{반복 2번{…}; 뒤로(2); …} | 성공 · — · 8 · 36 · [4,2] | 성공 · — · 8 · 36 · [4,2] · finished | 0/0 | ✅ |
| s08 | `par` 계속{앞으로; 손} | 성공 · — · 3 · 22 · [11,1] | 성공 · — · 3 · 22 · [11,1] · **goals_met** | 0/0 | ✅ |
| s09 | `par` 반복 2번{반복 4번{앞으로; 손}; 오른쪽; 앞으로(2); 오른쪽} | 성공 · — · 7 · 24 · [0,0] | 성공 · — · 7 · 24 · [0,0] · finished | 0/0 | ✅ |
| s10 | `par` 계속{반복 5번{…}; 오른쪽; 앞으로(2); 오른쪽; 반복 5번{…}; 왼쪽; 앞으로(2); 왼쪽} | 성공 · — · 13 · 52 · [0,6] | 성공 · — · 13 · 52 · [0,6] · **goals_met** | 0/0 | ✅ |

- **판정**: 의미(성공 여부 · 실패 코드 · blocks_used · commands_executed · 끝 칸 · 경고 수) 어긋남 **0**. `repeat_forever` 안 목표 확인(CE §5.10 — 명령마다)·`repeat_times` 넘침 낙하(s03)·컨베이어 실어 가기(s05)·중첩 반복(s06·s07·s09)이 두 엔진에서 같다.
- **어긋남 1 — 의미가 아니라 데이터 꼴**: 스케치 도구가 컨베이어 엔티티 ID를 `conv_E_1`(대문자)로 만든다. DATA_MODEL §2.1 엔티티 `id` = `^[a-z0-9][a-z0-9_]{0,31}$` → 제품 `BoardSimulation`이 실행 전에 거부(`STAGE_BAD_VALUE` — `board_simulation.gd`의 엔티티 ID 검사), Python 기준선은 ID 꼴을 보지 않는다. ID만 소문자로 바꾸면 결과가 같다. **고친 것 없음**(스케치 도구는 시뮬레이터 공유 파일 = P5-C4 몫 — 내 스테이지 데이터는 처음부터 제품 ID 꼴로 쓴다). → **Q-C2-1**.
- **추가 관찰(재설계 근거 — 두 엔진 모두 같은 값, `build/scratch/c2/day1_extra.py`)**: ① s05 스케치는 par가 최소가 아니다 — `반복 7번{앞으로; 손}`(블록 3 · 명령 14, 경고 `interacted_nothing` 1)이 스위치·로봇 다섯·컨베이어를 한 반복에 삼켜 성공(의도 해답 6블록). 빈 칸 손짓은 경고일 뿐이라 줄 위의 "앞 · 반복 · 뒤"가 반복 하나로 흡수된다 ② s09 스케치 팔레트에 `repeat_forever`가 있어 `계속{반복 4번{앞으로; 손}; 오른쪽; 앞으로(2); 오른쪽}`(블록 7 · 명령 **20**, goals_met)이 의도 해답(7 · 24)보다 명령이 적다.

## 3. 스테이지 설계 — 확정 10 (원본 `sim/w2_stages.py` → `w2_build.py --write`)

| s | 제목 | 보드 | 목표 | par | max | 바뀐 점(v0.2 스케치 대비) |
|---|---|---|---|---|---|---|
| s01 | 생산 라인 깨우기 | 6×3 | 장치 4 | 3/8 | 6 | 그대로 + 코치 마크 6단계(감싸 넣기 · 숫자 칩) |
| s02 | 지그재그 점검길 | 5×5 | 도착 [3,1] | 5/12 | 8 | 그대로 + 코인 |
| s03 | 몇 번일까? | 9×3 | 장치 4 | 3/12 | 6 | 그대로 + 실패 예시 둘(넘침·모자람) |
| s04 | 네 변의 램프 | 5×5(벽) | 장치 4 | 5/24 | 8 | 그대로 + 코인 |
| s05 | 로봇 생산 라인 | **7×3** | 장치 5 ∧ 도착 [6,0] | **6/16** | **8** | **R-W2-1** 재설계(아래) |
| s06 | 창고 선반 정리 | **7×4** | 장치 9 | 8/**39** | 10 | **R-W2-2** 재설계 |
| s07 | 충전소 네 줄 | **9×3** | 장치 8 | 8/**40** | 10 | **R-W2-2** 재설계 |
| s08 | 끝없는 계단 라인 | **7×6** | 장치 6 | **6/27** | **8** | **R-W2-3** 재설계(Q-P5-10 s09 par 간격 · Q-W2-01) |
| s09 | 블록이 모자라! | 5×3 | 장치 8 | 7/**20** | 9 | par = `계속 반복` 판(첫날 관찰 ②) |
| s10 | 오토의 시험(도전) | 6×7 | 장치 20 | 13/**49** | 14 | 내려가는 자리 셋에 컨베이어(공장섬 메커닉을 퍼즐에서 처음) |

- **R-W2-1 s05**: 스케치 `>sddddd→G`(9×3)는 반복 하나가 줄 전체를 삼켰다(§2 관찰 ①). 새 보드 = 북쪽을 보고 시작(앞: 돌기) → 줄의 첫 기계 = 다리 스위치 + 로봇 다섯(반복 6번) → 돌아서 다리 건너 출하장(뒤: 왼쪽 · 앞으로(2)). 앞·뒤가 방향이 달라 반복에 흡수되지 않고, 스위치를 지나치면 다리가 없어 떨어진다. 컨베이어는 함정(`앞으로(3)`이면 실려 간 뒤 떨어짐)이 되어 응용 스테이지에서 뺐다.
- **R-W2-2 s06·s07**: 경계 있는 탐색이 스케치 장치 덩어리(4×4 · 5×3)에서 **s06 7블록 나선 풀이 · s07 6블록 풀이**, 그리고 **s06 중첩 없는 10블록 풀이**를 찾았다 — par가 틀렸고 s06 중첩 필수가 성립하지 않았다. 새 보드 = 빈칸으로 나뉜 기둥 줄(아래 통로로만 오감) + 바깥 반복 마지막 바퀴의 옆걸음 자리로 통로 두 칸 더. 이제 s06 중첩 없이 ≤ 10 풀이 없음, 두 par 모두 탐색 최소.
- **R-W2-3 s08**: 스케치(12×3 한 줄)는 `반복 11번`과 블록이 같아 `계속 반복`의 쓸모가 없었고(Q-W2-01) par 3이라 s09(7)가 2.33배(Q-P5-10 · GAME_DESIGN §5.5 ①). 새 보드 = 계단 6단(7×6): 몸체(앞으로·손·오른쪽·앞으로·왼쪽)가 마지막 장치 뒤 '내려가기'를 남겨 `N번 반복`은 마지막 바퀴에 떨어진다 → `계속 반복` 6블록(par), `N번 반복`은 첫 장치를 떼어 8블록(★★ — 탐색 최소). s09 7 / s08 6 = **1.17배** ✅.
- **CT-T01 "짧은 변 ≥ 3"**(Q-P5-10): 10 모두 짧은 변 ≥ 3 · 긴 변 ≤ 12(`w2_build.py` 점검).
- 기준 해답 **32**(성공 18 — ★★★ 11 · ★★ 7 / 실패 예시 14 — `fell_void` 12 · `goals_not_met` 2), 스테이지마다 실패 예시 ≥ 1. 힌트 3단계 전부(1 칸 · 2 블록 · 3 흐린 블록 ≤ ⌊par/2⌋). `execution_limits.max_commands = max(50, 3 × par.commands)`. 카메라 전부 `iso_default`(보드 ≤ 9×4 또는 6×7 — 12×12 Compact 문제 없음). 코인 4(par 경로 위).
- **여러 몸 NPC(Q-P5-8)**: `npc_minibots` → `npc_do`·`npc_re`·`npc_mi`(구 리그 · 몸 색 청록·귤빛·분홍 · `acc_antenna`), 미션은 대표 `npc_do`. **아이템 이름(Q-P5-9)**: W2 목표는 Core 이름 "장치"뿐(보석 없음) — 이야기 낱말(램프·로봇·충전기)은 브리핑·성공 말풍선의 별명. 목표 칩 `label_key`는 쓰지 않음(N-C205 · CR-C2-2).

## 4. 경계 있는 탐색 — par 최적성 · 개념 필수성 (`sim/w2_search.py`, 결과 `sim/out/w2_search.json`)

- **자기 점검**(빠른 해석기 = 기준선 `boko_sim.Runner`): 모든 기준 해답 + 무작위 프로그램(스테이지마다 1,500 · 그 뒤 300씩 재실행) — 어긋남 **0**(성공 여부 · 성공 때 명령 수 · 끝 칸 · 블록 수). 기준선 = 제품 엔진은 §6 대조 32/32.
- **범위**(결과 줄에 적음): 걸음 1~(긴 변 − 1) · 반복 횟수 2~20 · 중첩 깊이 무제한 · 명령 ≤ `max_commands` · 정규형(같은 결과에 블록이 더 드는 꼴 제외 — 목록은 짝 문서 5.3절). **시간 한도에 걸리면 "판정 못 함"**(없음으로 세지 않음).

| s | par | ① 순서 블록만 ≤ max | ② 전수 ≤ par | ③ 중첩 없이 ≤ max | ④ 계속 반복 없이 ≤ max |
|---|---|---|---|---|---|
| s01 | 3/8 | 없음 ✅ | par 최소 증명 | — | — |
| s02 | 5/12 | 없음 ✅ | par 최소 증명(같은 비용 다른 풀이 1 — 뒷걸음 계단) | — | — |
| s03 | 3/12 | 없음 ✅ | par 최소 증명 | — | — |
| s04 | 5/24 | 없음 ✅ | par 최소 증명 | — | — |
| s05 | 6/16 | 없음 ✅ | par 최소 증명 | — | — |
| s06 | 8/39 | 없음 ✅ | par 최소 증명 | **없음 ✅ 중첩 필수** | — |
| s07 | 8/40 | 없음 ✅ | par 최소 증명 | 9/40(★★) | — |
| s08 | 6/27 | 없음 ✅ | par 최소 증명 | — | 8/27(★★) |
| s09 | 7/20 | 없음 ✅ | par 최소 증명 | 9/20(★★) | 7/24(★★) |
| s10 | 13/49 | 없음 ✅ | 블록 ≤ **8** 풀이 없음(221 s — par 13 최소는 시험 밖) | — | ≤ **8** 없음(60 s — 14까지는 시험 밖) |

- **개념 필수성 결과**: 반복(모든 스테이지 — 순서 블록만으로는 `max_blocks` 안에 풀이 없음, 상태 탐색 완전) · **중첩 = s06** · **계속 반복 = s10은 블록 ≤ 8까지만 시험(그 범위에 `계속 반복` 없는 풀이도 블록 ≤ 8 풀이도 없음) — `max_blocks` 14까지 필수·par 13 최소는 **증명 못 함**(파이썬 전수: 블록 7 = 19 s · 8 = 221 s, 블록마다 약 10배). 처음 s10 전수(예산 13, 시간 한도 2,400 s)는 맨 바깥 후보 열거 안에서 시간 검사가 없어 끝나지 않았다 → 몸체 열거 안에 시간 검사를 넣고(`TimeUp` — 걸리면 "판정 못 함") 예산을 8로(`--budget 8 --concept-budget 8`). 설계 근거 = 마지막 줄 뒤 내려가기가 섬 밖(`fail_repeat_twice`) · 반례 찾기는 R-α 몫**. REQ-WORLD-016 "개념마다 1개 이상".

## 5. 만든 것

| 경로 | 내용 |
|---|---|
| `modules/robo_factory/manifest.json` | `module_version 1.0.0` · **`minimum_core_version 0.2.0`** · `stage_list` 10 · `learning_categories [loops, problem_solving]` · `trust_level builtin` · `scripts` 1(`factory_complete` 컷신) |
| `modules/robo_factory/world.json` | 해금 `stage_completed adventure_island.s10` · `completion {all_stages, cutscene: factory_complete}`(`finale` 없음) · 팔레트·`tile_style metal` · 허브(`state_props` 15 — `hidden_when` 7 · props 31) · NPC 4 · 미션 5 · 학습 목표 6 · 업적 1 · 꾸미기 `cos_hat_gear`(`core.mesh.hat_gear`) · `world_complete` 100/150 + 모자 |
| `modules/robo_factory/stages/s01~s10.json` | 생성물(`sim/w2_build.py --write`, `--check`로 원본과 같음 확인) |
| `modules/robo_factory/locales/{ko,en}.json` | 키 125씩(스테이지 63 · 코치 6 · 미션 21 · NPC 13 · 학습 목표 12 · 컷신 4 · 월드 3 · 업적 2 · 꾸미기 1) — 톤 = 다정한 반말(설명 = 해요체), 이름 OD-08 |
| `modules/robo_factory/scenes/hub.tscn` | 스크립트 없는 Node3D + Marker3D 107 + AnimationPlayer 1(`factory_loop` 6 s 반복 — 값 트랙 3: 날개·톱니 `rotation`, 상자 `position`. 트랙 경로에 `..` 없음, 메서드 트랙 없음). 생성 = 작업 사본 `build/scratch/c2/make_hub.py`(커밋 안 함 — P4-H와 같은 방식) |
| `modules/robo_factory/scripts/complete_cutscene.gd` (+ `.uid`) | 월드 완료 컷신 4장면(약 23 s) — `CutsceneHook`, `schedule` 사슬만, 키 글자 그대로(LOC_UNUSED_KEY 방지). **Queen 승인 대상(S-4)** |
| `modules/robo_factory/assets/ui/*.png` (+ `.import`) | 썸네일 512×288 · 월드 아이콘 256 · 업적 128 · 톱니 헬멧 128 — 자체 제작(작업 사본 `build/scratch/c2/make_w2_icons.gd` — W1 도구 도형 함수를 본뜸, 결정적, 글자 없음), 가져오기 무손실(`compress/mode=0` · 밉맵 없음) |
| `docs/game-design/worlds/sim/w2_*.py · w2_head.md · w2_tail.md · out/w2_{baseline,engine,search}.json` | W2 전용 원본·생성기·탐색·결과(공유 시뮬레이터 파일 고치지 않음) |
| `docs/game-design/worlds/robo_factory.md` | **v0.3 완전 명세 — 생성물**(`python3 w2_doc.py`, `--check`) |

## 6. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `PYTHONDONTWRITEBYTECODE=1 python3 w2_build.py --write` · `--check` | `W2_BUILD RESULT: PASS stages=10 solutions=32 problems=0` |
| `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --stages res://modules/robo_factory/stages/ --out …/sim/out/w2_engine.json` → `python3 w2_build.py --compare sim/out/w2_engine.json` | `REFSOL_SUMMARY stages=10 solutions=32 errors=0` · **`W2_COMPARE rows=32 mismatch=0`** |
| `python3 w2_search.py --stages … --random 300~1500 --time 1200~2400` | §4(자기 점검 어긋남 0) |
| `tools/ci/check_modules.sh --all --profile full`(가지 그대로) | `FAIL modules=2 loaded=1 quarantined=1 errors=6` — **예상한 동결 전 오류만**: `VERSION_CORE_TOO_OLD`(0.2.0 요구, 지금 0.1.0) 1 + `REF_UNKNOWN_CORE_ASSET_KEY` 5(`core.fx.bubbles` · `acc_gear_top` · `acc_antenna` ×3 — P5-WB 키). `stages_solved=22`(W1 12 + W2 10) |
| 같은 명령 + **임시 Core 패치**(작업 사본 `build/scratch/c2/temp_core_patch.py` — `CORE_VERSION` 0.2.0 · WB 키 4를 키 표에만; 확인 뒤 `git checkout`으로 되돌림, 커밋 없음) | **`MODULE_VALIDATOR RESULT: PASS modules=2 loaded=2 quarantined=0 errors=0 warnings=0 stages_solved=22 checks=157`** — 실제 S-4 스캐너·훅 probe(컷신 스크립트) · 씬 텍스트 검사(AnimationPlayer 트랙) · F3 풀이 가능성 · 해금 사슬 세트 검사(D-097) 모두 통과 |
| `python3 -I tools/development/content/check_module_texts.py modules/robo_factory` | `MODULE_TEXTS RESULT: PASS keys=125 violations=0`(처음 23건 = 도·레·미 되풀이가 문장 셋 → 쉼표로 한 문장, 고친 뒤 0) |
| `tools/ci/run_tests.sh --report-dir … --add res://tests/module/test_schema_export.gd --add res://tests/module/test_content_rules.gd` | 12 testcase · 0 failures(MT-165 스키마 ③에 W2 문서 포함 · CT-T01~T08 — CT-T07 다음 월드 = 실제 `modules/robo_factory` 해금 s10 확인) |
| 창 미리보기 `godot --path . --resolution 1280x720 -s <절대 경로>/build/scratch/c2/w2_hub_capture.gd` | 10장(`build/scratch/c2/hub_shots/` — git 무시): 배치기 보고 placed 30 · skipped 1(`core.fx.bubbles` — WB 전) · 삼각형 10,300(허브 예산 60k 안) · 충돌 32. 작업자가 직접 봄: 홀·램프·컨베이어(화살표 동쪽)·상자·선반·충전기·바람개비·정거장 리본이 자리에 있고 겹침 없음 → 톱니를 홀 옆 둥근 창에서 비켜 옮김. **아트 리뷰는 사람 확인 대기** |
| `tools/ci/run_ci.sh --phase 4`(커밋 `09d4762`) | run **`20261211T152022Z-09d4762-con4`** — `CI_VERDICT RESULT: FAIL failed_checks=8`(V2 · V5 · V7 · M2 · M3 · M5 · S1 · R3). C6 testcase **1,490**(1,477 + 이 가지의 W2 몫) · 61 failures · 7 errors · 11 suite. required 645 중 executed_passed 609 · not_executed 9(창 모드 — 정상) · **failed 28**(IT-MR-01~04 · IT-SM-01~11 · LK-T04 · MT-002 · MT-120 · MT-150 · RW-T09 · RW-T10 · RW-T16 · RW-T17 · SCN-04 · TP-SOLVE · UX-A01 · UX-A02 · UX-A06). 그 밖 C0~C4 · L1 · T1(브랜드·i18n·씬 성능·에셋) · PI · R1 · R2 · R4(657) · R5 · M1·M4·M6·M7 · V1·V3·V4·V6·V8~V12 · G1 PASS |
| 원인 가르기 — 실패 11 suite만 **임시 Core 패치**(0.2.0 + WB 키) 아래 다시 실행(`run_tests.sh --report-dir … --add <11 suite>`, 되돌림) | **원인 ① 실제 W2가 이 가지에서 격리**(`VERSION_CORE_TOO_OLD` + WB 키 — 동결 전 사실): `test_reference_solutions`(MT-120 · TP-SOLVE — "solve cases 12 != stage_list total 22") · `test_module_loading` · C5(M2·M3·M5) · C7(S1) → 패치 아래 **통과**. **원인 ② 견본 `tests/fixtures/modules/p4_w2/robo_factory`와 module_id가 겹쳐 둘 다 격리**(`real_sources()` = `res://modules` + 견본 루트 — D-095 핵심 발견, P5-T가 `sample_w2`로 바꿀 몫, D-096 Q-S8): 나머지 9 suite(`test_uxh_check` · `test_reward_calculator` · `test_screen_hit_areas` · `test_world_map_screen` · `test_fh_menus` · `test_module_registry_flow` · `test_stage_mission_flow` · `test_scene_transition_leaks` · `test_w1_playthrough` — "W2 sample not registered" · `has_world(robo_factory)` 거짓) → 패치 아래에도 그대로. V7 SCRIPT ERROR 7 = 모두 시험 코드가 없는 W2를 건드린 자리(`test_world_map_screen.gd:67` 등 — 모듈 코드 아님). **내 모듈 데이터로 고칠 수 있는 실패는 0**(tests/를 고치면 G-1 FAIL — 변경 요청 §8-7) |
| CI 뒤 커밋(`ab81511` · `8aea17e`) | 모듈 쪽 바뀜 = 허브 톱니 마커 자리 하나(`hub.tscn`)뿐, 나머지는 문서·탐색 도구. 다시: 임시 패치 FULL `MODULE_VALIDATOR RESULT: PASS … errors=0 warnings=0` · R1 `checks=192 findings=0 ALL PASS` · R2 종료 0(`docs/_shared/review/r2/out/req_coverage.json` 다시 쓰임 → 되돌림, Queen 소유) · `extract_planned_tests.py` `total=657 r4=pass` · `w2_build.py --check` · `w2_doc.py --check` PASS. 전체 CI는 다시 돌리지 않음(시험 입력 = 모듈 데이터 불변 — 마커 변환 하나) |
| `content_rules.json` W2 행 제안(§8-5)을 임시로 넣고 `test_content_rules.gd`(되돌림) | 8 중 7 통과 — CT-T07만 "다음 월드 mystery_forest를 res://modules·P4 견본 어디서도 찾지 못함"(W3 = P5-C3 가지 — W3가 들어오면 풀림. 행을 W3 병합 뒤 넣거나 CT-T07이 다음 월드가 없을 때 건너뛰게 — P5-T 구조 몫) |

## 7. 정본과 다르게 한 곳 (N-C2)

| # | 무엇 | 왜 · 처리 |
|---|---|---|
| N-C201 | 지시문 "12 스테이지" → **10 스테이지** | 정본 OD-18(D-072)·D-093 = 로보 공장섬 10(일반 9 + 도전 1). 12는 별항구 수 — 지시문 꼴을 C4에서 옮긴 것으로 보고 정본을 따랐다(Q-C2-4) |
| N-C202 | 팔레트에서 `wait` 뺌 | 구름 발판이 없어 쓸 곳이 없음 — GAME_DESIGN §5.1 원칙 3 "일부러 빼면 월드 파일에 표시" → 짝 문서 1절 |
| N-C203 | Q-P5-10 목록(s09 par 간격) 밖 재설계 s05·s06·s07·s10 | 첫날 관찰·탐색 반례(§2·§3·§4). Queen 승인 요청 Q-C2-2 |
| N-C204 | 학습 목표 스테이지 배치(v0.2 표와 다름) | `obj_count` = s03·s05(v0.2 s03·s08 — s08은 이제 `계속 반복` 판), `obj_forever` = s08·s10, `obj_repeat` s01~s05 |
| N-C205 | 목표 칩 `label_key` 없음(Q-P5-9 "목표 칩만 label_key") | 모듈 목표 칩 키(`<mod>.stage.<s>.goal…`)의 글자 수 범주가 `tools/development/text_limits.json`에 없어 UX-A07 시험(Core 쪽)이 "범주 없음"으로 실패할 것 — 칩은 Core 이름 "장치", 이야기 낱말은 브리핑·말풍선. CR-C2-2 |
| N-C206 | `completion.cutscene` 넣음 + 컷신 훅 스크립트 1 | 지시 "넣을지 메모에" → 넣음(OD-26 흐름이 W2에도 이야기 마무리를 준다, 훅 실패 때 대체 카드도 같은 자막). Queen 승인 Q-C2-3. `hub.intro_cutscene` = null(첫 진입 컷신 없음 — W1 오프닝만) |
| N-C207 | 짝 문서를 생성물로(`w2_doc.py`) | 공유 `gen_worlds.py`가 `robo_factory.md`를 덮어쓴다 → 다음 C4 실행 때 v0.3이 v0.2로 돌아갈 위험. CR-C2-1 |
| N-C208 | 허브 `ConveyorRunning` · `ConveyorCrate` = "보이기만" | D-094 ②(올라타기 P6). 허브 변화 m04 표 문구도 그렇게 |
| N-C209 | s01~s10 `goals.evaluate` 전부 `on_program_end` | W2 첫 판도 "멈추는 것까지가 프로그램"(CE EC-G4). s01은 끝 칸을 땅으로 두어 한 번 넘쳐도 떨어지지 않게(너그러움) — CT-T06 W2 `goals_met_stages` = 빈 목록 제안 |

## 8. 변경 요청 · Core 요청 (멈춘 것 없음)

1. **CR-C2-1(P5-C4 — 시뮬레이터 공유 파일)**: `sim/world_texts.py`의 `WORLDS`에서 `robo_factory`를 빼 주세요(또는 `gen_worlds.py`가 W2를 건너뛰게) — 이제 `robo_factory.md`는 `sim/w2_doc.py` 생성물(v0.3). `sketches.py` W2 10행은 그대로 두어도 된다(첫날 대조 원본).
2. **CR-C2-2(Core 요청 — `tools/development/text_limits.json` 소유자 · Queen)**: 모듈 목표 칩 키 범주 한 줄(예: `^(?!core\.)[a-z][a-z0-9_]*\.stage\.[a-z0-9_]+\.goal\.[0-9]+$` → summary ko 30/en 64, 문장 규칙) + `check_module_texts.py` RULES 같은 줄. 생기면 W2 s04·s05·s06·s07 칩을 "램프/로봇/선반 상자/충전기 모두 켜기"로 — 모듈 수정 PR(G-1′).
3. **P5-WB에게(Core 0.2.0 — 키 이름은 §9.8 그대로 씀)**: `core.mesh.acc_gear_top`(오토) · `core.mesh.acc_antenna`(도·레·미 ×3) · `core.mesh.hat_gear`(꾸미기) · `core.fx.bubbles`(`VentBubbles` 마커 = 통풍구 입 높이 1.78 — N-WA03). 컨베이어 trimesh 충돌(CR-WA1) — `ConveyorStopped`·`ConveyorRunning` `collide: true`.
4. **P5-E1에게(참고)**: W2 = `completion.cutscene: factory_complete`(finale 없음) — 월드 완료 흐름 ②만, ③ 끝 화면 없음. 다시 보기 = 오프닝 없음 → 고르기 칸 없이 바로.
5. **P5-T · Queen(단계 2 병합 직후 시험 PR — Q-P5-12) — `tests/module/content_rules.json` W2 행 제안**(값 = GAME_DESIGN §4.2.1 · §5.1 · §7.1 · 이 모듈):

```json
"robo_factory": {
  "board_min": [3, 3], "board_max": [12, 12], "height_min": 0, "height_max": 4, "stage_count": 10,
  "intro_stages": ["robo_factory.s01", "robo_factory.s02", "robo_factory.s03", "robo_factory.s04", "robo_factory.s05",
                   "robo_factory.s06", "robo_factory.s07", "robo_factory.s08", "robo_factory.s09"],
  "two_new_blocks_reason": {}, "goals_met_stages": [],
  "unlock_rule": { "mode": "all", "requires": [ { "type": "stage_completed", "stage_id": "adventure_island.s10" } ] },
  "next_world": { "world_id": "mystery_forest",
                  "unlock_rule": { "mode": "all", "requires": [ { "type": "stage_completed", "stage_id": "robo_factory.s09" } ] } }
}
```

6. **P5-C3 · P5-C4에게(D-097)**: W2 스테이지 ID = `robo_factory.s01`~`s10` 그대로(바꾸지 않음) — W3 해금 대상 `robo_factory.s09`.
7. **견본 충돌(P5-T)**: 기준 main(`807d3ea`)의 견본 `tests/fixtures/modules/p4_w2/robo_factory`가 아직 module_id `robo_factory` — 견본 루트를 함께 싣는 시험에서 실제 W2와 ID가 겹쳐 둘 다 격리된다(D-095 핵심 발견 · Q-S8 `sample_w2`). 이 가지 CI의 실제 목록 = §6(9 suite · required 26 — MT-120·TP-SOLVE는 원인 ①). P5-T 리허설(가짜 W2)과 대조해 주세요: 실제 W2는 스테이지 10 · NPC 4 · 미션 5 · 해금 s10 · `completion.cutscene` 있음(견본은 스테이지 2 · NPC 1 · 미션 1).

## 9. Queen 결정 요청

- **Q-C2-1**: 첫날 어긋남 1건(s05 컨베이어 ID 대문자 — §2)을 "스케치 도구 데이터 꼴, 엔진 결함 아님"으로 판정해 주실지.
- **Q-C2-2**: Q-P5-10 목록 밖 재설계(s05 · s06 · s07 · s10 — §3, 근거 = 탐색 반례·첫날 관찰) 승인.
- **Q-C2-3**: 월드 완료 컷신 훅 `scripts/complete_cutscene.gd`(S-4 — W1 오프닝과 같은 꼴, FULL 검증 통과) 승인. 승인하지 않으면 `completion.cutscene`·manifest `scripts`를 빼도 대체 카드 없이 지금 흐름 그대로다(데이터 두 줄).
- **Q-C2-4**: 스테이지 수 10(정본 D-072·D-093) 확인 — 지시문의 "12"를 따르지 않았다.

## 10. Mock · 대역

- 없음(검증은 제품 HeadlessRunner · StageEvaluator · ModuleValidator CLI · 실제 데이터). 예외 = **임시 Core 패치**(§6 — 동결 뒤 사실 두 가지를 흉내 낸 확인 1회, 되돌림·커밋 없음)와 탐색용 빠른 해석기(`w2_search.py` — 기준선과 자기 점검 어긋남 0, 결과는 "시험 범위"로만 주장).
