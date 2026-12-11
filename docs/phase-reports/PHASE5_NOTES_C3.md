# Phase 5 단계 1b — P5-C3 신비의 숲섬(Mystery Forest) 콘텐츠 메모 (작업자 메모, 정본 아님)

- 작업자: P5-C3 · 기준 커밋 `2449769`(조상 확인 — `git merge-base --is-ancestor 2449769 HEAD` = 참) · 브랜치 = 이 worktree 가지(병합하지 않음 — 단계 2에 Queen이 W2 다음 두 번째로). 작업 중 Queen 허락으로 main(`807d3ea` — P5-V 검증기·스키마, D-097)을 가지 안에 병합(충돌 없음)
- 지시문: `PHASE5_STEP1_BRIEF.md` §1·§2.5·§2.6 · 공통 규칙 `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE5_PLAN.md` 부록 C(Q-P5-8·9·10·16) · BRIEF D-072·D-073·D-093~D-097(Q-S4) · `PHASE5_SURVEY_STRUCTURE.md` A.3 · 짝 문서 `docs/game-design/worlds/mystery_forest.md` · GAME_DESIGN §4.2.1·§5·§7·§9.8 · DATA_MODEL v0.7.11 · UI_UX_SPEC §6.16 · W1 본보기(`modules/adventure_island/**` · `PHASE4_NOTES_C.md` · `PHASE4_NOTES_H.md`) · `PHASE5_NOTES_WA.md` §4 · `PHASE5_NOTES_V.md`
- Queen 전달 반영: 스테이지 수 = **10**(지시문 "12"는 Queen 정정 — 처음부터 10으로 만듦) · 엔티티 id 소문자 snake(모두 그렇다) · 목표 칩 `label_key` = **미룸**(동결 대기 — 5절) · W2 해금 대상 = `robo_factory.s09` · 개념 필수성 = 탐색으로, 못 보인 범위는 그대로 적음
- 계획 ID 없음.

## 1. 진행 표

| # | 일 | 상태 | 비고 |
|---|---|---|---|
| 0 | 시작 확인 · 정본 읽기 | 끝 | 작업 트리 깨끗, 기준 커밋 조상 참 |
| 1 | 첫날 — 스케치 의도 해답 제품 엔진 재대조 | 끝 | 2절 — 의도 해답 10/10 일치 |
| 2 | 작업 도구(빠른 시뮬레이터 · 경계 있는 전수 탐색) + 제품 엔진 차등 시험 | 끝 | 3절 — 무작위 900 + 기준 해답 33 전부 일치 |
| 3 | 스테이지 10 완전 명세 · 재설계(탐색으로 찾은 지름길 막기) · 경계 있는 전수 탐색 | 끝 | 4·5절 · 짝 문서 4·5절 |
| 4 | world.json · manifest · 허브 씬 마커 + props · 허브 변화 · ko·en 114키 · 2D 그림 4 | 끝 | 6절 |
| 5 | 검증기(FULL) · 문장 · 시험 영향 | 끝 | 7절 — 실패는 모두 동결 대기·병합 순서 대기 |
| 6 | 짝 문서 v0.3 | 끝 | `mystery_forest.md` |

## 2. 첫날 — 스케치 의도 해답 제품 HeadlessRunner 재대조 (2026-12-11)

- **입력**: 기준선 = Phase 0 Python 시뮬레이터(`docs/game-design/worlds/sim/sketches.py` — 숲섬 10 스케치 + 앞 월드 전략 `SHORTCUTS` 2개). 스케치를 **읽기만** 해서(import — `out/sketches.json`을 쓰지 않음) 스테이지 JSON으로 꺼냈다(보드·엔티티·액터·목표·팔레트는 스케치 그대로, 문구 키·par는 자리값). 해답 = 의도 해답(`par`) + 앞 월드 전략 2개(`shortcut_1` = `계속{앞으로; 손}`, `shortcut_2` = `계속{앞으로}`) = 스테이지당 3, 합 30.
- **경로**: W1 도구를 읽기만(P5-T 일반화 도구는 아직 main에 없음) — `tools/development/content/run_reference_solutions.gd`(제품 `ExecutionLimits.merge → HeadlessRunner.run → StageEvaluator.evaluate`, 대역 없음) · `compare_baseline.py --baseline`. 꺼내는 스크립트 = `build/scratch/c3/day1_sketch_stages.py`(커밋 안 함).
- **명령과 결과**:
  - `PYTHONDONTWRITEBYTECODE=1 python3 build/scratch/c3/day1_sketch_stages.py <repo> build/scratch/c3/day1` → `DAY1_SKETCH stages=10 rows=30`
  - `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --stages <scratch>/day1/stages/ --out build/scratch/c3/day1/engine.json` → `REFSOL_SUMMARY stages=10 solutions=30 errors=0`, 종료 0
  - `python3 -I tools/development/content/compare_baseline.py build/scratch/c3/day1/engine.json --baseline build/scratch/c3/day1/baseline.json` → `BASELINE_COMPARE rows=30 match=23 mismatch=7 missing=0`
- **판정**: **의도 해답 10/10 일치**(성공 · 블록 · 명령 · 끝 칸 · 경고 수). 어긋난 7행은 엔진 결함·콘텐츠 결함이 아니라 **기준선 쪽 한계**로 보인다 — 고치지 않았고 Queen 확인을 청한다(9절 Q-C3-1):
  - 6행(s01·s02·s03의 `shortcut_1·2`): 그 스테이지 팔레트에 `repeat_forever`가 없어 제품 ProgramValidator가 실행 전에 거부(`program_invalid: block_not_in_palette` → `internal_error`, 블록 0·명령 0). Python `Runner`는 팔레트를 검사하지 않고 돌린다(스케치 점검의 `shortcut_check`도 이 셋은 "팔레트에 블록이 없음"으로 건너뛰었다).
  - 1행(s05 `shortcut_2` = `계속{앞으로}`): 둘 다 실패, **실패 코드만 다름** — 기준선 `command_limit`(명령 300) / 제품 `endless_loop`(명령 2). Phase 0 시뮬레이터에는 무한 반복 조기 감지(CODING_ENGINE §5.9 VM-E1)가 없다 — 정본대로면 제품 쪽이 맞다.
- 팔레트 안에서 돌 수 있는 24행만 보면 23 일치 + 1(위 endless_loop) — 성공 여부는 24/24 같음. **s05·s07의 `shortcut_1`(`계속{앞으로; 손}`)이 제품 엔진에서도 성공**(블록 3 · 명령 23 / 15) — 스케치 점검 ⚠ 그대로 재현.

| 스테이지 | 해답 | 기준선 (성공·실패·블록·명령) | 제품 엔진 | 일치 |
|---|---|---|---|---|
| s01 | `par` | 성공 · — · 3 · 9 | 성공 · — · 3 · 9 | ✅ |
| s01 | `shortcut_1`·`_2` | 실패 · command_limit | 실패 · 검증 거부(팔레트 밖 `repeat_forever`) | — 입력 무효 |
| s02 | `par` | 성공 · — · 6 · 19 | 성공 · — · 6 · 19 | ✅ |
| s02 | `shortcut_1`·`_2` | 실패 · fell_void | 실패 · 검증 거부(팔레트 밖) | — 입력 무효 |
| s03 | `par` | 성공 · — · 6 · 14 | 성공 · — · 6 · 14 | ✅ |
| s03 | `shortcut_1`·`_2` | 성공 · — · 3 · 17 / 실패 · fell_void | 실패 · 검증 거부(팔레트 밖) | — 입력 무효 |
| s04 | `par` · `shortcut_1` · `shortcut_2` | 성공 6·19 · 실패 fell_void 3·9 · 실패 fell_void 2·5 | 같음(경고 4·0도 같음) | ✅ ✅ ✅ |
| s05 | `par` · `shortcut_1` | 성공 9·16 · **성공 3·23** | 같음(경고 7도 같음) | ✅ ✅ |
| s05 | `shortcut_2` | 실패 · command_limit · 2 · 300 | 실패 · **endless_loop** · 2 · 2 | ❌ 실패 코드만(기준선에 VM-E1 없음) |
| s06 | `par` · `shortcut_1` · `shortcut_2` | 성공 10·24 · 실패 fell_void 3·5 · 실패 fell_void 2·3 | 같음 | ✅ ✅ ✅ |
| s07 | `par` · `shortcut_1` · `shortcut_2` | 성공 5·12 · **성공 3·15** · 실패 fell_void 2·9 | 같음 | ✅ ✅ ✅ |
| s08 | `par` · `shortcut_1` · `shortcut_2` | 성공 8·21 · 실패 fell_void 3·9 · 실패 fell_void 2·5 | 같음 | ✅ ✅ ✅ |
| s09 | `par` · `shortcut_1` · `shortcut_2` | 성공 9·27 · 실패 fell_void 3·11 · 실패 fell_void 2·6 | 같음 | ✅ ✅ ✅ |
| s10 | `par` · `shortcut_1` · `shortcut_2` | 성공 13·28 · 실패 fell_void 3·7 · 실패 fell_void 2·4 | 같음 | ✅ ✅ ✅ |

## 3. 작업 도구와 차등 시험 (스크래치 — 커밋 안 함, 지시문대로)

- `build/scratch/c3/w3lab.py` — 숲섬 메커닉 부분집합(땅·빈 곳·벽·목표 · 높이 · 보석·열쇠·소포·스위치(연결)·문·다리·NPC·장애물·코인)의 상태 전이 + 정확한 인터프리터(VM-R3 막힌 단위 건너뛰기 · 계속 반복 안 명령마다·머리마다 목표 확인 · 반복 머리 상태 되풀이 = `endless_loop` · 명령 한도). CODING_ENGINE §5·§8을 옮겼다.
- **차등 시험**: ① 완전 명세 기준 해답 33개 — 제품 엔진과 성공·실패 코드·블록·명령·끝 칸·경고 수 33/33 같음(`cmp3.py`) ② 무작위 프로그램 600개(스테이지마다 60, 반복·만약·만약-아니면·감지 섞음, 깊이 ≤ 3) — 제품 `run_reference_solutions.gd`로 돌려 **600/600 일치**(실패 코드 분포: fell_void 267 · goals_not_met 302 · endless_loop 28 · 성공 3). 이 일치를 본 뒤에만 탐색에 썼다. ③ 다시 만든 s05 무작위 300개 — **300/300 일치**(goals_not_met 180 · fell_void 99 · endless_loop 21).
- **구조 전수(`noif_struct.py`)**: 팔레트에 N번·계속 반복이 없고 될 때까지 ×1인 스테이지에서 `만약` 없는 프로그램 = "순서 줄" 또는 "A + 될 때까지(c){B} + C" 꼴뿐인 것을 써서, B의 의미(우주 모든 상태에서의 끝 상태 — 몸 도중 목표 = 성공)를 넓이 우선으로 모두 만들고 A·C 최단과 맞춘다. 명령 한도는 보지 않는다(넉넉히 셈 — "없음" 주장에 안전). 첫 판 s05에서 알려진 6블록 리듬 풀이를 다시 찾는 것으로 확인. `checks2.py`는 찾은 프로그램을 실행기로 다시 돌려 한도 안 성공만 따로 센다(`REAL`).
- `build/scratch/c3/w3np2.py`·`checks2.py` — **경계 있는 전수 탐색**(관찰 동치): 그 스테이지 팔레트·`block_limits`·`input_limits` 안의 모든 프로그램을 블록 수 순서로 만든다(걸음 1~9 · 횟수 2~20 전부, 중첩은 블록 수로만 제한). 보드에서 명령으로 닿는 모든 상태(우주)에서 (끝 상태 · 목표 도달)이 같은 프로그램은 대표 하나만 — '풀이가 있다/없다'는 바뀌지 않는다. 명령 수는 같은 의미끼리 칸마다 최솟값(하한)이라 "더 적은 명령은 없다"에 안전. 목록이 상한(cap)을 넘으면 그 크기까지만 — 표에 "≤ n"으로 적는다. numpy(스크래치 venv)로 돌림.
- P5-T 콘텐츠 도구 일반화에 넘길 수 있음(요청 CR-C3-4).

## 4. 스테이지 설계 — 정본(v0.2 스케치)과 다르게 한 곳 (N-C3nn)

| # | 무엇 | 왜 · 근거 |
|---|---|---|
| N-C301 | **Q-P5-10 `block_limits {interact: n}` 단독으로는 s05·s07 결함을 못 막는다** → 버섯 스위치 덫(켜진 `switch` + **2칸 뒤 시냇물(`water`) 위 펼친 `bridge`**, 기존 메커닉) + 손 ×1 | 반례: `계속{앞으로; 손}`은 손 블록이 1개라 어떤 n ≥ 1로도 남고, n = 0이면 줍지 못해 안 풀린다. 빈 칸 손은 경고(D-032)라 "걸음마다 손"이 늘 안전한 것이 원인 — 같은 결함이 s03·s09·s10(보석)에도 있었다. 덫은 되돌릴 수 있어(두 번 누르기) 손 ×1이 함께 필요(`앞으로; 손; 손` 막기). Queen 승인 요청 Q-C3-2 |
| N-C302 | **앞 월드 반복(`repeat_times`·`repeat_forever`)을 s01~s06·s08·s09 팔레트에서 뺌**(s07 = N번 반복 복습만, s10 도전 = 둘 다) | GAME_DESIGN 5.1절 원칙 3 "기본은 남긴다"의 예외. 감지 없는 반복 + `될 때까지` 겹치기가 `만약` 없는 지름길을 만든다(예: s04 `반복 5{막혔나?까지{앞}; 왼}` 5블록 < 의도 6 — par를 새 블록 없는 해답이 가져감). Q-C3-3 |
| N-C303 | `block_limits {repeat_until: 1}` — s02·s04·s05·s06·s08 | 겹친 `될 때까지`(`goal?까지{막혔나?까지{앞}; 돌기}`, s08 `goal?까지{오; blocked?까지{앞}; 손}` 7블록 < 8)가 `만약` 없이 같은·더 적은 블록으로 돈다 |
| N-C304 | **s06·s10에서 `만약-아니면`을 뺌** | `goal?까지{막혔나?{오}아니면{앞; 왼}}`(벽 따라가기 7블록 · 명령 42)이 s06의 겹친 조건(10블록)보다 짧아 par가 됨 — 전수 탐색으로 발견. `만약`만이면 벽 따라가기도 10블록 이상 → 의도 해답이 par(전수 ≤ 10 확인) |
| N-C305 | **s05 재설계(두 번째 — Queen Q-C3-4)**: 꺾이는 소용돌이 길 7×7(왼쪽 모퉁이 넷) · 열쇠 3개를 들고 시작(`actor.inventory {key: 3}`) · 길 위 덩굴 문 셋 + **열면 안 되는 옆문 둘** + 버섯 스위치 덫 · 개념 = "막혔으면 먼저 손, 그래도 막혔으면 왼쪽"(`만약` + `만약-아니면`) · par 9/30 · `max_blocks` 11 · `top_down` · 칸 수 고정(`input_limits`) 뺌 | 첫 판(12×3 직선 복도)은 `만약` 없는 6블록 리듬 풀이 `goal?까지{앞; 손; 앞; 앞}`이 ★★로 통과 — 개념 필수성 위반. **70배치 모두 리듬 풀이가 남은 원인 = 문 간격의 규칙성**: 직선 복도에서는 닫힌 문 앞의 막힌 걸음(VM-R3)이 고정 걸음 몸체의 위상을 문마다 다시 맞춰, 손 하나 든 리듬이 늘 문 앞에서 손을 쓰고 스위치 칸은 건너뛴다(간격을 바꾸면 몸체 길이만 바뀐다). 꺾이는 길에서는 모퉁이가 구름이라 리듬이 떨어진다. 옆문 = 탐색 반례 막기: 첫 문 앞 칸 왼쪽(`만약 blocked{손; 왼}아니면{앞}` 7블록) · 스위치 앞 칸 오른쪽(걸음마다 손 쓰는 오른쪽 벽 따라가기 8블록 — 칸마다 두 번 눌러 스위치를 되돌림). 결과 = 5절 |
| N-C306 | s06 길을 7구간(왼쪽 넷·오른쪽 둘)으로 늘림, 6×7 | QD-7: 순서 풀이 13 > `max_blocks` 12 = par + 2(v0.2 `max_blocks` = par 예외 해소). 왼쪽 모퉁이가 많아 "왼쪽 먼저"가 par |
| N-C307 | s07 보드 `>*.**s*dG`(덫) · `repeat_forever` 빼고 N번 반복 ×1 · 손 ×1 | v0.2 보드는 `반복 2{앞; 손; 앞2; 손}; 앞2`(조건 없음 — 보석 간격 1·2 되풀이)로도 풀렸다. N번 반복 ×1 = `반복8{앞; 반복2{손}}` 두 번 누르기 막기 |
| N-C308 | s08 길을 새로(시작 동쪽, 오른쪽 소용돌이 5·4·4·2·2) · 반디를 목표 동쪽 칸에 | s02와 같은 꼴을 피하고 반복 뒤 "손" 한 번으로 건네게 |
| N-C309 | s09 7×7 → 6×6(빈 테두리 줄 뺌) + 덫 | 같은 길, 보석 자리 그대로 옮김 |
| N-C310 | s10 길을 새로(왼쪽 넷·오른쪽 둘) + 덫 · `만약-아니면` 뺌 · par 12/31(계속 반복 바깥) · `max_blocks` 13 | v0.2 길은 오른쪽 모퉁이가 더 많아 "오른쪽 먼저"가 par(명령 26 < 28) — s06 방식(왼쪽 먼저)이 ★★가 되던 것 |
| N-C311 | 퍼즐 보드에 장애물(바위·통나무)을 두지 않음 — 모퉁이·길 둘레 = 구름(빈 곳) | 모퉁이 너머에 바위를 두었더니 부딪혀 멈추는 리듬 `goal?까지{앞4; 오; 앞}`(5블록)이 `만약` 없이 s02를 풀었다(탐색 반례) → 되돌림. 정본의 "쓰러진 통나무(장애물)"는 허브 소품(`forest_log`)으로만 |
| N-C312 | s03 보드 `>**s*d.*.G`(덫) · 안개 3 | 시작 때 보석 둘·스위치가 보이게(덫을 처음 만나는 스테이지) |
| N-C313 | 이야기 낱말 = Core 이름(Q-P5-9): 반딧불 열매 → **반딧불 보석**, 등불 → **등불 소포**, 버섯 **스위치**, 덩굴 **문** | 실패·감지 문장이 Core 이름(보석·소포·스위치·문)을 쓴다. 목표 칩 `label_key`는 미룸(5절) |
| N-C314 | NPC 포리·소리 = 항목 둘(Q-P5-8), 미션은 포리 · 액세서리 `acc_mushroom_cap` 같고 몸 색만 다름 | GAME_DESIGN 9.8절 표 그대로 |
| N-C315 | `completion.cutscene` 없음 · manifest `scripts: []` | W3 완료 연출 = 보상 화면 + 허브 변화(m04 반딧불 춤). 컷신 훅은 보안 표면(D-9)이라 필요할 때만 — W4가 엔딩을 맡는다. `completion.finale` 없음(지시문대로) |
| N-C316 | s01 `learning.level` = 3 | 검증기 규칙 "팔레트 블록 레벨 ≤ 스테이지 레벨"(`sense_goal` L3) — 학습 목표 `obj_until`은 L2 그대로 |
| N-C317 | 실행 한도 `max_commands` = max(50, 3 × par 명령) 모든 스테이지 | GAME_DESIGN 권고값(DATA_MODEL 7.11절). 덫을 한도로 막지 않는다(GAME_DESIGN 7.8절 F7 — 한도는 안전장치) |
| N-C319 | 덫 모양을 두 번 바꿈: ① 닫히는 덩굴 문(스위치 전용) → `앞2; goal?까지{뒤; 손; 앞2}`(막힌 걸음 뒤 스위치를 다시 눌러 되돌림)로 풀림 ② 스위치 바로 앞 다리 → s09 `goal?까지{손; 만약 blocked{왼}아니면{앞}}`이 물 앞에서 제자리 돌며 다시 눌러 되돌림(7블록 성공) ③ **두 칸 뒤 다리**(지금) — 접힌 뒤 앞으로 가면 곧바로 물이라 되돌릴 틈이 없다 | 탐색·차등 시험으로 찾음. 덫 스테이지 무작위 1,000개 제품 대조 일치 |
| N-C318 | 안개: s03 3 · s05·s07·s09·s10 2 · 덫(스위치·다리)은 `fog_reveal`로 늘 그림(CR-C3-5) · 카메라 = 3줄 복도 `iso_default`, 2D 안개 보드(s05·s09·s10) `top_down` | GAME_DESIGN 4.2.2절 "`top_down` — 미로·W3 안개 스테이지". 다리는 안개 속에서 숨지만(Q-S4) 아래 시냇물 타일은 흐리게 보여 "건너야 할 물"은 안다 |

## 5. 개념 필수성 · par — 경계 있는 전수 탐색 결과

방법 = 3절(작업 도구). 범위 = 블록 ≤ n(표의 "≤ n") 안의 **모든** 프로그램(걸음 1~9 · 횟수 2~20, `block_limits`·`input_limits` 그대로). "미확인" = 목록 상한(cap)으로 그 크기를 다 보지 못함 — 주장하지 않는다.

| 스테이지 | par (블록/명령) | ① 가장 작은 (블록, 명령) — 팔레트 전부 | ② `만약`·`만약-아니면` 없이 | ③ 앞 월드 어휘만(L1 + N번·계속 반복) | ④ 순서 블록(L1)만 |
|---|---|---|---|---|---|
| s01 | 3 / 9 | (3, 9) — 전수 ≤ 5 = `max_blocks` | (팔레트에 `만약` 없음 — 조건 = `될 때까지` + `목표에 왔나?`) | = ④(팔레트에 앞 월드 반복 없음) | **없음** ≤ 5 |
| s02 | 6 / 19 | (6, 19) — 전수 ≤ 8 | **없음** ≤ 8 | = ④ | **없음** ≤ 8 |
| s03 | 6 / 13 | (6, 13) — 전수 ≤ 6 | **없음** ≤ 6 (7~8 미확인 — 상한) | = ④ | **없음** ≤ 8 |
| s04 | 6 / 19 | (6, 19) — 전수 ≤ 8 | **없음** ≤ 8 | = ④ | **없음** ≤ 8 |
| s05 | 9 / 30 | 블록 ≤ 8 풀이 없음(전수 — 명령 한도 없이 세어도) → 9가 최소 · 9블록 명령 최소는 미확인 | **없음** ≤ 11 = `max_blocks`(구조 전수 `noif_struct.py` — U 848 · B 의미 1,243,004 · 64.7초) | = ④ | **없음** ≤ 11 |
| s06 | 10 / 25 | (10, 25) — 전수 ≤ 10 (11~12 미확인) | **없음** ≤ 12 | = ④ | **없음** ≤ 12 |
| s07 | 5 / 12 | (5, 12) — 전수 ≤ 6 | **없음** ≤ 7 | **없음** ≤ 7 = `max_blocks` | **없음** ≤ 7 |
| s08 | 8 / 23 | 블록 ≤ 7 풀이 없음(전수) → 8이 최소 · 8블록 명령 최소는 미확인 | **없음** ≤ 8 (9~10 미확인) | = ④ | **없음** ≤ 10 |
| s09 | 9 / 27 | 블록 ≤ 6 풀이 없음(전수 — 7~8 미확인) | **없음** ≤ 7 (8~11 미확인) | = ④ | **없음** ≤ 11 |
| s10 | 12 / 31 | 블록 ≤ 7 풀이 없음(전수 — 8~11 미확인) | **없음** ≤ 7 (8~13 미확인) | **없음** ≤ 10 (11~13 미확인) | **없음** ≤ 13 = `max_blocks` |

- **개념 필수성(조건 블록 없이는 `max_blocks` 안에 풀이 없음)**: 팔레트에 앞 월드 반복이 없는 스테이지(s01~s06·s08·s09)는 반복하려면 `될 때까지`(감지)가 필요하므로 "조건 없는 프로그램" = ④ 순서 블록뿐 — **s01~s09 모두 `max_blocks`까지 전수로 풀이 없음**. 앞 월드 반복이 있는 s07은 ③ 전수 ≤ 7(= `max_blocks`) 없음 — **Q-P5-10 대상 s05·s07 결함 해소 확인**. s10은 ③ 전수 ≤ 10 없음(11~13은 목록 상한으로 미확인 — 손 ×1 · 불규칙 모퉁이라 감지 없는 반복이 길을 못 따라가는 것은 ④ ≤ 13 없음과 같은 까닭), ④ ≤ 13 없음.
- **`만약` 필요성(②)**: s02·s04·s06·s07은 `max_blocks`까지 전수로 `만약` 없는 풀이 없음. s03·s08·s09·s10은 시험한 크기까지 없음(그 위는 미확인 — 우주가 커 목록 상한). **s05는 `max_blocks` 11까지 `만약` 없는 풀이 없음**(구조 전수 — 3절). 첫 판(직선 복도)은 6블록 리듬 풀이가 있었고 70배치 모두 남았다(원인 = 문 간격의 규칙성 — N-C305) → Queen Q-C3-4로 다시 만듦.
- **par 최적성(①)**: s01·s02·s04·s06·s07은 par 블록까지 전수 — par는 최소 블록이고 그 블록 수의 명령 하한 = par 명령. s03은 par 6까지 전수(명령 하한 13 = par). s05·s08은 블록 최소만(par − 1까지 전수 없음 — par 블록의 명령 최소는 미확인). s09·s10은 par보다 작은 블록을 일부만(≤ 6 · ≤ 7) — "그 범위에서 더 짧은 풀이 없음"만 주장한다.

## 6. 만든 것

| 경로 | 내용 |
|---|---|
| `modules/mystery_forest/manifest.json` | `module_version 1.0.0` · **`minimum_core_version 0.2.0`** · `entry_scene scenes/hub.tscn` · `stage_list` s01~s10 · `learning_categories [conditionals, loops, problem_solving]` · `trust_level builtin` · `scripts []` |
| `modules/mystery_forest/world.json` | map order 3 · `island_3` · 해금 `stage_completed robo_factory.s09` · `completion {type: all_stages}` · theme(GAME_DESIGN 9.2절 W3 행 · `tile_style forest` · 음악 null) · hub(PlayerSpawn · `follow_default` · MissionBoard · `state_props` 11 · `props` 41) · NPC 4(반디·포리·소리·모스) · 미션 4 · 학습 목표 7 · 업적 `ach_world_complete` · 꾸미기 `cos_hat_mushroom`(`core.mesh.hat_mushroom`, `#E46F9C`) · `rewards.world_complete` 100·150 + 모자 |
| `modules/mystery_forest/stages/s01~s10.json` | 짝 문서 4절 표 그대로 — 기준 해답 33(성공 16 · 실패 예시 17), 힌트 3단계(1 칸 빛남 · 2 팔레트 빛남 · 3 흐린 블록 ≤ ⌊par/2⌋) |
| `modules/mystery_forest/locales/{ko,en}.json` | 114키씩: 월드 3 · 스테이지 64(제목·브리핑·성공·힌트 3 × 10 + 새 블록 카드 4) · 미션 16 · NPC 13 · 학습 목표 14 · 업적 2 · 꾸미기 1. 톤 = 대사·힌트 반말, 학습 목표 설명 해요체(W1과 같게). 이름 = GAME_DESIGN 2.5·3.6절(반디·모스·포리·소리 — en 이름은 REQ-BRAND-013 사람 확인 대기) |
| `modules/mystery_forest/scenes/hub.tscn` | Node3D + Marker3D만 122(최상위 48 + 여러 자리 자식 74) — 짝 문서 3절 표. 스크립트·groups·외부 리소스 없음 |
| `modules/mystery_forest/assets/ui/*.png` + `.import` | 썸네일 512×288 · 월드 아이콘 256 · 업적 128 · 버섯 모자 128 — 자체 그림(W1 도구의 도형 함수 + 숲 팔레트, 결정적, 글자 없음, 밝은 해 질 녘). 가져오기 설정 = W1과 같음 |
| `docs/game-design/worlds/mystery_forest.md` | v0.3 완전 명세(짝 문서) |

- 생성은 스크래치 스크립트(`build/scratch/c3/` 안 w3spec · w3emit · hub · world · texts 파이썬 스크립트와 make_w3_icons Godot 스크립트 — 커밋 안 함). 이제 정본 값 = 모듈 데이터(짝 문서 머리 표).

## 7. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `godot --headless --path . --import` | 끝 0(`.import` 4 생성 — W1과 같은 설정) |
| `godot … --script res://tools/development/content/run_reference_solutions.gd -- --stages res://modules/mystery_forest/stages/ --out …` | `REFSOL_SUMMARY stages=10 solutions=33 errors=0` → `cmp3.py` `CMP3 rows=33 mismatch=0`(제품 · 기대값 · 작업 시뮬레이터 — s05 다시 만든 뒤) |
| 같은 도구로 무작위 프로그램 600개 · 새 s05 300개 | `REFSOL_SUMMARY stages=10 solutions=600 errors=0` → `FUZZ_CMP total 600 invalid 0 mismatch 0` · `REFSOL_SUMMARY stages=1 solutions=300 errors=0` → `FUZZ_CMP total 300 invalid 0 mismatch 0` |
| `venv/bin/python checks2.py … --stage s05 --modes full --T 8` · `noif_struct.py s05.json` · `checks2.py … --modes l1` | `s05 full RESULT U=848 searched<=8 found=0` · `NOIF_STRUCT … max_blocks=11 U=848 … B_semantics=1243004 hits=0` · `s05 l1 RESULT U=848 searched<=11 found=0` |
| `godot … validate_modules.gd -- --module res://modules/mystery_forest --profile full --core-version 0.2.0` | `FAIL … errors=27 warnings=1` — 오류 = 숲 자산 키 8 · `core.fx.fireflies` · `acc_leaf_wings` · `acc_mushroom_cap`가 Core에 아직 없음(**동결 대기** — P5-WB) · 경고 = 해금 대상 `robo_factory.s09` 모듈 없음(**병합 순서 대기** — D-097) |
| 같은 검증, 위 키만 기존 키로 잠시 바꾼 사본(`standin_validate.sh` — 끝나면 원본 복원) | **`PASS … errors=0 warnings=1 stages_solved=10 checks=157`** — 그 밖의 검사(G0~G9 · F1~F4 · 문장 참조 · 허브 마커·props·state_props · 해답 2회 결정성) 모두 통과 |
| `python3 -I tools/development/content/check_module_texts.py modules/mystery_forest` | `MODULE_TEXTS RESULT: PASS keys=114 violations=0` |
| `tools/ci/run_tests.sh --add res://tests/module --add …/test_puzzle_translation_keys.gd --add res://tests/integration/module` | `121 test cases | 0 errors | 6 failures` — 실패 = 모두 이 모듈이 지금 Core(0.1.0·숲 키 없음)에서 등록되지 않아서: `test_reference_solutions`(풀이 수 12 ≠ stage_list 22) · `test_module_loading`(3 — `VERSION_CORE_TOO_OLD` + 위 자산 키) · `test_module_registry_flow`(2 — 등록 수). **UX-A07(모듈 문장) · MT-165(스키마 — `SCHEMA_CHECK modules=2 … violations=0`)는 통과** |

- 판단: 위 실패는 "Core 0.2.0 동결 + P5-WB 키 병합" 뒤 저절로 풀리는 것(모듈이 등록되면 풀이 수 22 = 22) — **동결 대기**. 등록 수를 고정으로 단언하는 시험(`test_module_registry_flow`)이 4월드를 견디는지는 P5-T 리허설 몫(가짜 W2~W4)이라 손대지 않았다(G-1). 전체 CI(`run_ci.sh --phase 4`)는 8절.

## 8. CI

- `tools/ci/run_ci.sh --phase 4`(커밋 `ae3a7b0`, 깨끗한 트리) → run **`20261211T160055Z-ae3a7b0-oeuq`** — `CI_VERDICT RESULT: FAIL failed_checks=7` = V2 · V5(C6 실패 6) · M2 · M3 · M5 · S1 · R3(`failed=5 not_executed=9`).
  - C6 `1490 test cases | 0 errors | 6 failures` — 실패 suite 3: `test_module_loading`(3) · `test_reference_solutions`(1) · `test_module_registry_flow`(2). 계획 ID로 = **IT-MR-04 · MT-002 · MT-120 · MT-150 · TP-SOLVE**(창 모드 9는 미실행 — `--windowed` 없이 예상).
  - M2·M3·M5·S1 = `MODULE_VALIDATOR RESULT: FAIL modules=2 loaded=1 quarantined=1 … errors=29 stages_solved=22` — 숲섬이 격리됨: `VERSION_CORE_TOO_OLD`(지금 Core 0.1.0 < `minimum_core_version` 0.2.0) + 숲 키·액세서리·효과 키 없음 = **동결 대기**.
  - 그 밖은 모두 pass: V1·V3·V4·V6(`xml=1490 static=1490`)·V7~V12 · PI(`files=50`) · L1(`violations=0 files=684`) · T1(브랜드·i18n·씬 성능·에셋) · M1·M4·M6·M7 · **R1 `required=645 missing=0`** · R2 · R4 `planned_total=657` · R5 · G1 `dirty=False`. **UX-A07(모듈 문장) · MT-165(스키마 — 숲섬 문서 위반 0) 통과.**
- **동결 대기 확인(대역 실행 — `build/scratch/c3/standin_tests.sh`, 끝나면 원본 복원·트리 깨끗)**: 숲 키 등을 기존 키로, `minimum_core_version`을 0.1.0으로 잠시 바꾸면 숲섬이 등록되고 **`SOLVE_CASE mystery_forest.s01`~`s10` 10/10 PASS**(MT-120·TP-SOLVE 몫). 남는 실패는 실제 모듈 수를 고정으로 단언하는 시험(`test_module_loading` "모듈 4 → 5" · "스테이지 33" 등 · `test_module_registry_flow` 월드맵 카드 `[adventure_island]`·등록 수) + 해금 대상 W2 없음 경고뿐 = **P5-T 시험 준비(가짜 W2~W4 리허설로 고정 단언을 열거로) · 병합 순서 대기** 몫. 콘텐츠 가지에서 `tests/`를 고치지 않았다(G-1).
- 문서: `python3 docs/_shared/review/r1/run_all.py` → 종료 0(`checks=192 findings=0`) · r2 → 종료 0(`r2/out` 바뀜 없음).

## 9. 변경 요청 · Queen 결정 요청

- **Q-C3-1**(2절): 첫날 대조의 어긋남 7행 = 기준선 한계 — **Queen 승인**.
- **Q-C3-2**(N-C301): 버섯 스위치 덫 + 손 ×1 — **Queen 조건부 승인**(조건 ① 스위치 켜짐 상태와 다리 연결이 판 위에 모양으로 보임 ② 미션·힌트 1단계에 "누르면 다리가 접힌다" ③ 실패 설명에 원인). 데이터로 한 것: ② 덫 스테이지 s03·s05·s07·s09·s10의 미션 카드(브리핑)와 힌트 1 문장에 "(버섯) 스위치를 누르면 다리가 접혀" · ① 힌트 1이 스위치 칸과 이어진 다리 칸을 함께 빛냄(힌트 고리는 안개와 무관 — DATA_MODEL §7.12) · 켜짐/꺼짐은 이미 손잡이 기울기(모양 — EntityView) · ③ 힌트 1에 `for_failure_codes [fell_water]`(s05는 `endless_loop`도 — 감지 프로그램은 접힌 다리 앞 물을 '막힘'으로 보고 되돌아 맴돌므로) — 그 실패 뒤 힌트 패널이 이 단계를 먼저 권함. 안개 속 덫 = `fog_reveal`(CR-C3-5 결정 — 동결 대기). 연결 모양·원인 문장 = Core(P5-I0). 공정성 재확인 = R-β·사람.
- **Q-C3-3**(N-C302·N-C304): 앞 월드 반복·`만약-아니면` 빼기 — **Queen 승인**. `if_else` 학습 목표는 s04·s05·s08·s09에 그대로(s05 par가 `만약-아니면`을 씀).
- **Q-C3-4**(5절): s05 첫 판의 `만약` 없는 6블록 리듬 풀이 — **Queen 결정 = 다시 만듦** → N-C305(꺾이는 길). 결과: `만약` 없는 풀이 `max_blocks` 11까지 없음(구조 전수) · 순서 블록만 ≤ 11 없음 · 블록 ≤ 8 풀이 없음(전수) → par 9 최소. par·기준 해답·짝 문서 4.5절·실패 예시 3개 맞춤.
- **CR-C3-1(Core — 단계 1.5 I0 또는 Queen 배정, 동결 대기)**: 목표 칩 `label_key` 글자 수 범주 — `tools/development/text_limits.json`에 `^(?!core\.)[a-z][a-z0-9_]*\.stage\.[a-z0-9_]+\.goal\.[a-z0-9_]+$` → 범주 summary(ko 30 / en 64, UI_UX_SPEC 1.3절 "목표 요약" 행과 같음) + `tools/development/content/check_module_texts.py` RULES 같은 줄. 들어오면 단계 2에서 넣을 문구(보관): s03·s07·s09·s10 `stage.<id>.goal.gems` = "반딧불 보석 모으기 / Collect the glowgems" · s08 `stage.s08.goal.lantern` = "반디에게 등불 주기 / Give Bandi the lantern"(`goals.list[]`의 `collect_all gem` · `deliver`에 `label_key`).
- **CR-C3-2(P5-WB)**: 숲 키 8 · `core.fx.fireflies` · `acc_leaf_wings` · `acc_mushroom_cap` · `hat_mushroom` 병합(9.8절 이름 그대로 썼다). 허브 배치 참고: 안개 덩어리 반지름 5.5·6·5 m(크기 인수 `0/5.5`·`1/6`·`2/5`), 큰 버섯 높이 3.2·2.6·2.2, 통나무 4·3.5·2.5 m. `hub_props.gd` 충돌 표(CR-WA1)에 `forest_mushroom_giant` cylinder · `forest_turtle_rock`·`forest_vine_arch` trimesh가 들어가야 9.8절 권장 모양.
- **CR-C3-3(P5-C4 — 공유 시뮬레이터 소유자)**: `docs/game-design/worlds/sim/gen_worlds.py`는 W2~W4 월드 파일을 스케치로 덮어쓴다 — `mystery_forest.md` v0.3은 이제 손으로 관리(모듈 데이터가 정본 값)라 다시 돌리면 v0.2로 덮인다. W3을 생성 대상에서 빼 주기(또는 README에 한 줄).
- **CR-C3-5(Core — 표현, Q-C3-2 조건 ①) — Queen 결정**: 안개는 유지, Core 0.2.0에 StagePresentation 새 선택 필드 **`fog_reveal`**(엔티티 id 목록 — 그 엔티티는 안개 안에서도 그림, 타일은 안개 그대로 · 단계 1.5 P5-I0). 반영: 덫 스테이지 s03·s05·s07·s09·s10에 `fog_reveal = ["switch_1", "bridge_1"]`(스위치 + `links`의 다리 — 생성 스크립트가 `links`에서 뽑음). 지금 검증기 FULL·스키마 시험(`test_schema_export` 4/4)은 이 키를 거부하지 않음(presentation은 추가 키 허용) — 읽는 쪽이 없어 효과는 **동결 대기**(이름이 바뀌면 Queen이 알림). 스위치→다리 연결 모양은 같은 단계에서 Core가 한다.
- **CR-C3-6(Core — 문장, Q-C3-2 조건 ③)**: 실패 설명 `core.fail.fell_water.hint` = "다리를 펼 방법이 있을까?"는 덫 스테이지에서 원인과 반대다(다리는 펼쳐져 있었고 보코가 스위치를 눌러 접음). 이번 실행에서 보코의 손으로 접힌 다리 칸에서 빠졌으면 "다리가 접혀서 빠졌어 — 버섯 스위치를 눌렀니?" 같은 원인 문장을 고르는 Core 규칙(이벤트에 이미 있는 상호작용·상태 변화로 판단)을 청함. s05처럼 끝이 `endless_loop`인 경우도 같은 원인 문장이면 좋다. — **Queen: 같은 단계(P5-I0)에서 Core가 함.**
- **CR-C3-4(P5-T)**: 스크래치 작업 도구(빠른 시뮬레이터 · 경계 있는 전수 탐색 · 차등 시험 — 3절)를 콘텐츠 도구 일반화에 쓸 수 있으면 넘긴다(numpy 필요).
- **정본 동기화 요청(Queen/FD — 단계 6)**: GAME_DESIGN 5.1절 원칙 4 문단의 "W3 s05·s07은 `계속{앞으로; 손}`으로도 풀린다 — Phase 5 재설계" · 5.5절 W3 열(par 3 → 12, `max_blocks` 여유 "s05 +1·s06 +0" → 모두 +2) · 5.6절 W3 행(학습 목표 스테이지) · 2.5절 W3 NPC en 이름 · MODULE_SYSTEM 2.2절 W3 `learning_categories`(+ `loops`·`problem_solving`).

## 10. 남은 것 · 사람 확인 대기

- **동결 대기**: 숲 자산 키·액세서리·모자 키(P5-WB) · Core 0.2.0(`minimum_core_version`) · 목표 칩 `label_key`(CR-C3-1). **병합 순서 대기**: 해금 대상 `robo_factory.s09`(W2 병합 뒤 `--all` 세트 검사 오류가 사라져야 함).
- **동결 대기(P5-I0)**: StagePresentation `fog_reveal`(덫 스테이지 다섯에 넣음 — Core가 읽기 시작해야 효과) · 스위치→다리 연결 모양 · 빠짐 원인 문장(CR-C3-6) — Core가 같은 단계에서.
- 사람 확인 대기: 문구 톤 · en 이름(반디·모스·포리·소리) · 버섯 스위치 덫이 "함정"처럼 느껴지지 않는지 · 팔레트에서 블록을 뺀 스테이지의 혼란 · 허브 배치·안개 연출(창 화면 그림 — 숲 키 생성기가 들어온 뒤) · 독자 IP(큰 버섯은 광장 둘레, 무리 없음) · 아트 리뷰.
- 창 모드 화면 확인(허브·퍼즐 안개)은 숲 키·`fog_radius` 그리기(P5-P)가 main에 들어온 뒤 — 지금 가지에서는 못 함.
