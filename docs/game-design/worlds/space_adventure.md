# World 4 — 별항구 Space Adventure (`space_adventure`) · 개요 + 스테이지 스케치 v0.2

| 항목 | 내용 |
|---|---|
| 목적 | 월드의 주제·분위기·NPC·미션과 스테이지 약 10개의 개요·보드 스케치를 정한다(Phase 5에서 W1처럼 완전 명세) |
| 상위 문서 | `docs/game-design/GAME_DESIGN.md` §2·§3·§5·§7 |
| 관련 REQ | REQ-WORLD-001~003·013·014(a~e)·015(a~c)·016·901~903, REQ-PLAY-014·015, REQ-BLOCK-024~026·041, REQ-SAFE-802 |
| 상태 | Proposed · 2026-11-28 · B3 작성, 수정 라운드 1 반영(F2) |

## 1. 월드 개요

| 항목 | 내용 |
|---|---|
| 주제 (원문 §6) | **함수와 변수** — 함수 정의 · 함수 호출 · 변수 · 변수 변경 · 복합 문제 해결 |
| 학습 목표 | 되풀이되는 묶음에 이름을 붙여(함수) 여러 곳에서 부른다 · 숫자를 기억해 두고(변수) 바꿔 가며 쓴다 · 간단한 계산(+ − ×)과 비교(< = >) · 마지막 구간(L5)에서 복합 조건(그리고·또는·아니다)과 함수 재사용으로 큰 문제를 푼다 |
| 이야기 | 하늘이 별로 바뀌는 군도 꼭대기의 별항구. 탱글이의 재채기로 별자리 지도가 엉켜 별돛배가 뜨지 못한다. 노바 선장의 조종 훈련과 계산 로봇 셈의 계산 교실을 거쳐 별자리를 다시 잇고, 마지막에 하늘 꼭대기 구름 둥지의 탱글이와 "바람의 춤"을 춘다(엔딩, GAME_DESIGN §2.4) |
| 분위기 | 별빛 가득하지만 **어둡지 않은** 밝은 남보라 하늘, 달빛 같은 흰 패널 발판, 청록 신호등, 둥실 떠 있는 작은 행성 장식. 무서운 우주(블랙홀·외계 괴물) 없음 |
| 지형 | 달빛 패널 발판, 도킹 포트(장치), 연료 전지 칸, 별 조각(보석), 우주 정거장 벽(벽), 별 사이 하늘(빈 곳) |
| 메커닉(BRIEF §5) | tile: `ground` `void` `wall` `goal` / entity: `device`(도킹 포트·신호등) `fuel_cell` `switch` `door` `gem`(별 조각) `npc` `package` `coin`, 스테이지 `resource_rules.fuel`(s06) |
| NPC | **노바 선장**(안내, "먼저 계획부터!"), **셈**(계산 로봇, "기억해 둘게! 지금 3이야"), **탱글이**(엔딩) |
| 음악 분위기 | 신스 아르페지오 + 글로켄슈필 + 부드러운 패드, 95 BPM(추정), 반짝이는 장조. 엔딩은 W1~W3 주제 선율을 겹친 메들리 |
| 블록 범위 | L1~L3 + L4(함수·변수·계산·비교) + **L5는 s09~s12 마지막 구간**(`logic_and` `logic_or` `logic_not`, D-019). **새 블록은 스테이지마다 1개, 짝이 꼭 필요할 때만 2개**(QD-7, v0.3): s01 `function_call` · s02 `function_define` · s05 `value_variable`+`variable_change` · s06 `variable_set`+`op_add` · s07 `op_subtract` · s08 `compare_equal`+`compare_less` · s09 `op_multiply`+`compare_greater` · s10 `logic_and` · s11 `logic_or`+`logic_not` (`value_number`는 W1 s04부터 쓰던 숫자 칩 — 자동 채움·블록 수에 안 셈, CE BD-3·BD-6) |
| 스테이지 | 12개 — 일반 8(s01~s08) + L5 구간 4(s09~s12, s12 = 최종 도전·엔딩) |

### 1.1 색 팔레트 (`theme.palette` + 보조색 — Compatibility 렌더러에서 Phase 2 재조정)

| 이름 | 값 | 쓰는 곳 |
|---|---|---|
| sky_top | `#3B3F9E` | 밝은 남색 별하늘(검정 금지) |
| sky_bottom | `#8A7BE0` | 보랏빛 은하수 |
| tile_top | `#D3DCEB` | 달빛 패널 |
| tile_side | `#7A86A8` | 패널 옆면 |
| accent | `#4DF0FF` | 청록 신호등 — 목표·발밑 화살표 |
| fog | `#5A5FB8` | 먼 별 안개 |
| 보조 planet | `#FF8FB1` | 작은 행성 장식 |
| 보조 star | `#FFF6C2` | 별 조각(보석)·별빛 |
| 보조 fuel | `#7CF07A` | 연료 전지 |

## 2. 학습 목표 · NPC · 미션

| objective_id | category | level | 제목(ko) | 원문 주제 | 스테이지 |
|---|---|---|---|---|---|
| `space_adventure.obj_func_call` | functions | 4 | 함수 부르기 | (b) 함수 호출 | s01·s02·s03 |
| `space_adventure.obj_func_define` | functions | 4 | 함수 만들기 | (a) 함수 정의 | s02·s03·s04 |
| `space_adventure.obj_variable` | variables | 4 | 변수에 숫자 기억하기 | (c) 변수 | s05·s06 |
| `space_adventure.obj_variable_change` | variables | 4 | 변수 바꾸기 | (d) 변수 변경 | s05·s07·s08 |
| `space_adventure.obj_math` | variables | 4 | 간단한 계산과 비교 | 원문 L4 간단한 계산 | s06·s07·s08·s09 |
| `space_adventure.obj_problem` | problem_solving | 5 | 여러 개념을 묶어 풀기 | (e) 복합 문제 해결 | s09~s12 |
| `space_adventure.obj_logic` | problem_solving | 5 | 그리고·또는·아니다 | L5 복합 조건 | s10·s11·s12 |
| `space_adventure.obj_reuse` | problem_solving | 5 | 함수 다시 쓰기 | L5 함수 재사용 | s09·s12 |

| mission_id | NPC | 미션 제목 (ko / en) | stage_ids | 수락 대사(ko 초안) | 미션 보상 |
|---|---|---|---|---|---|
| `space_adventure.m01` | 노바 선장 | 별돛배 조종 훈련 / Pilot Training | s01, s02, s03, s04 | "정거장 들르기, 매번 똑같지? 이름을 붙여 두자!" | 코인 20 · XP 30 |
| `space_adventure.m02` | 셈 | 셈의 계산 교실 / Sem's Number Class | s05, s06, s07, s08 | "숫자를 기억해 두면 편해. 지금 1!" | 코인 20 · XP 30 |
| `space_adventure.m03` | 노바 선장 | 별자리 잇기 / Connect the Stars | s09, s10, s11 | "다 배운 걸 합칠 때야." | 코인 20 · XP 30 |
| `space_adventure.m04` | 탱글이 | 탱글이와 바람의 춤 / Dance with Tangly | s12 (최종 도전) | "…나랑 놀아 줄 거야?" | 코인 50 · XP 60 + `core.cos_acc_tangly` |

월드 해금·완료·보상: GAME_DESIGN §7.1·§7.4 표(해금 = W2: W1 s10 완료 · W3: W2 s09 완료 · W4: W3 s09 완료 — 도전·선택 종합 스테이지는 해금에 필요 없음, 완료 = 모든 스테이지, `world_complete` 코인 100·XP 150 + 월드 모자).

## 3. 허브

착륙 데크(착륙) · 조종 훈련장(노바) · 계산 교실(셈 — 칠판에 변수 값이 실시간으로 바뀌는 장식) · 별자리 관측대(별자리 지도가 미션마다 이어짐 = 허브 변화) · 출항 부두(별돛배, 엔딩 출발). 바람방울 8개는 낮은 중력 구역(점프가 더 높음 — 허브 연출만, 퍼즐 규칙과 무관)에 둔다.


## 4. 스테이지 목록 (개요 + 보드 스케치)

> W2~W4는 Phase 0에서 **개요 + 스케치** 수준이다. par는 의도 해답의 (블록, 명령) — **추정**이며 Phase 5에서 W1과 같은 방식(완전 명세 + 기준 해답 + par 최적성 탐색)으로 확정한다. "점검" 열은 저장소 시뮬레이터(`docs/game-design/worlds/sim/sketches.py`, CODING_ENGINE §8 규칙 — v0.3: 감지 `tick + 1`·프로그램 검증 포함)로 본 결과다(Phase 0 임시): ① 의도 해답이 목표를 이루고 프로그램 검증(팔레트·`max_blocks`·`block_limits`)을 통과하는지 ② **순서 블록(L1)만으로는 `max_blocks` 안에 풀 수 없는지** ③ **앞 월드 전략**(앞 월드 블록만 쓰는 흔한 풀이 — 벽 따라가기·`계속{앞으로; 손}` 등, `sketches.py` `SHORTCUTS`)으로 `max_blocks` 안에 풀리지 않는지. ②·③을 통과해도 **모든 우회 풀이가 없다는 증명은 아니다**(시험한 전략만) — 개념 필수성(REQ-WORLD-016)의 최종 확인은 Phase 5. `max_blocks`는 도전이 아닌 스테이지에서 **의도 해답 + 2 이상**(QD-7 — ★★ 여유와 같게)이고, 못 지킨 곳은 메모에 사유를 적었다. "미점검" 행은 보드·해답이 글 스케치뿐이라 **Phase 5 검증 예정**이다(R2-023).

| stage_id | 제목 (ko / en) | 미션 | 가르치는 개념 | 새 블록 | 보드 | 목표 | par 추정 (블록/명령) | `max_blocks` | 점검 | 도전 |
|---|---|---|---|---|---|---|---|---|---|---|
| `s01` | 우주선을 조종하라 / Pilot the Ship | `m01` | 함수 부르기 도입(정의는 잠긴 시작 블록으로 제공) | `function_call` | 8×3 | `activate_all device` ∧ `reach` [7,1] | 8 / 10 | 10 | 의도 해답 성공 ✅ · L1만으로 불가 ✅ · 앞 월드 전략 6개 안 통함 ✅ |  |
| `s02` | 반복되는 작업을 함수로 만들어라 / Make It a Function | `m01` | 함수 만들기 | `function_define` | 10×3 | `activate_all device` ∧ `reach` [9,1] | 15 / 29 | 17 | 의도 해답 성공 ✅ · L1만으로 불가 ✅ · 앞 월드 전략 6개 안 통함 ✅ |  |
| `s03` | 두 번 쓰는 함수 / One Function, Two Loops | `m01` | 함수 + 반복 | — | 9×9 | `activate_all device` | ≈ 10 / ≈ 30 (추정) | 12 | 미점검(스케치만) — Phase 5 검증 예정 |  |
| `s04` | 똑똑한 함수 / Smart Function | `m01` | 함수 안의 조건(W3 복습) | — | 8×6 | `collect_all gem` ∧ `reach` | ≈ 9 / ≈ 20 (추정) | 10 | 미점검(스케치만) — Phase 5 검증 예정 |  |
| `s05` | 나선 성운 / Spiral Nebula | `m02` | 변수 도입 — 기억한 숫자 꺼내 쓰기·바꾸기 | `value_variable` `variable_change` | 7×9 | `reach` (나선 끝) | 5 / 35 | 7 | 의도 해답 성공 ✅ · L1만으로 불가 ✅ · 앞 월드 전략 6개 안 통함 ✅ |  |
| `s06` | 연료를 계산해 목적지에 도착하라 / Fuel Math | `m02` | 변수 정하기 + 더하기 — 계산해서 기억하기, 연료 자원 | `variable_set` `op_add` | 10×5 | `reach` ∧ `resource_at_least fuel 2` | ≈ 10 / ≈ 25 (추정) | 12 | 미점검(스케치만) — Phase 5 검증 예정 |  |
| `s07` | 줄어드는 궤도 / Shrinking Orbit | `m02` | 빼기 — 변수를 계산으로 줄이기 | `op_subtract` | 9×7 | `reach` (궤도 중심) | 8 / 35 | 10 | 의도 해답 성공 ✅ · L1만으로 불가 ✅ · 앞 월드 전략 6개 안 통함 ✅ |  |
| `s08` | 별 세기 / Counting Stars | `m02` | 비교(같다·작다)와 세는 변수 | `compare_equal` `compare_less` | 12×3 | `collect_count gem 3` ∧ `reach`(셈 앞) | ≈ 9 / ≈ 20 (추정) | —(위험 참조) | 미점검(스케치만) — Phase 5 검증 예정 |  |
| `s09` | 별자리 잇기 / Connect the Stars | `m03` | L5 함수 재사용(구간 시작) · 곱하기·크다 | `op_multiply` `compare_greater` | 10×10 | `activate_all device` | ≈ 12 / ≈ 40 (추정) | 14 | 미점검(스케치만) — Phase 5 검증 예정 |  |
| `s10` | 그리고! / And! | `m03` | `그리고` — 두 조건이 모두 맞을 때 | `logic_and` | 8×8 | `collect_all gem` ∧ `reach` | ≈ 11 / ≈ 30 (추정) | 13 | 미점검(스케치만) — Phase 5 검증 예정 |  |
| `s11` | 또는, 아니다 / Or, Not | `m03` | `또는`·`아니다` | `logic_or` `logic_not` | 8×8 | `activate_all device` ∧ `reach` | ≈ 11 / ≈ 30 (추정) | 13 | 미점검(스케치만) — Phase 5 검증 예정 |  |
| `s12` | 탱글이와 바람의 춤 / Dance with Tangly | `m04` | 최종 도전 — 차례·반복·조건·함수·변수·논리 모두 | — | 12×12 | `activate_all device` ∧ `reach` | ≈ 15 / ≈ 60 (추정) | 17 | 미점검(스케치만) — Phase 5 검증 예정 | ★ 도전 |

### 4.1 `space_adventure.s01` 우주선을 조종하라 / Pilot the Ship

- **미션 이야기**: 원문 예시 「우주선을 조종하라」 — 통로의 도킹 패드 셋(한 칸 높음, 간격 불규칙). 노바: "'도킹'은 내가 만들어 뒀어. 패드 앞에서 부르기만 해!"
- **개념**: 함수 부르기 도입(정의는 잠긴 시작 블록으로 제공) · **새 블록**: `function_call`
- **허용 팔레트**: W3 블록 − `jump` + `function_call` (이 스테이지만 `jump` 없음 — 패드에 오르는 길은 '도킹' 함수뿐. `function_define`은 잠긴 시작 블록으로만 보이고 팔레트에는 s02부터)
- **보드 스케치** (8×3, `^>v<` 시작, `*` 보석/열매/별 조각, `d` 장치, `k` 열쇠, `D` 문, `s` 스위치, `→↑←↓` 컨베이어, `N` NPC, `p` 소포, `f` 연료 전지):

```text
________   h 00000000
>d..d.dG   h 01001010
________   h 00000000
```
- **의도 해답**: 함수 f1 = { 점프; 손; 점프 } / 부르기 f1 → 앞으로(1) → 부르기 f1 → 부르기 f1  → 블록 8 · 명령 10 (`value_number`는 세지 않음)
- **목표**: `activate_all device` ∧ `reach` [7,1]
- **힌트 3단계 아이디어**: ① 패드마다 보코가 하는 일이 같지? ② 패드 앞에서 '함수 부르기'로 도킹을 불러 ③ 부르기(흐린 블록 1개). 다음 패드까지는?
- **설계 메모**: v0.3 재설계(R2-005 — v0.2는 par 13으로 최종 도전 수준이었다): `starter_program`에 `function_define 도킹 = {점프; 손; 점프}` **잠금**(locked, 팔레트 밖 허용 — DATA_MODEL §7.2). **par 8** = 잠긴 4 + 아이가 놓는 4(부르기 → 앞으로 → 부르기 → 부르기, CE EV-1). `max_blocks` 10 = par + 2. 점프가 팔레트에 없어 순서 블록만으로는 패드에 못 오른다

### 4.2 `space_adventure.s02` 반복되는 작업을 함수로 만들어라 / Make It a Function

- **미션 이야기**: 원문 예시 「반복되는 작업을 함수로 만들어라」 — 이번엔 남쪽 포트 넷, 간격이 1·2·1·3으로 들쭉날쭉. 직접 함수를 만든다
- **개념**: 함수 만들기 · **새 블록**: `function_define`
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call`
- **보드 스케치** (10×3, `^>v<` 시작, `*` 보석/열매/별 조각, `d` 장치, `k` 열쇠, `D` 문, `s` 스위치, `→↑←↓` 컨베이어, `N` NPC, `p` 소포, `f` 연료 전지):

```text
__________
>........G
_d_dd__d__
```
- **의도 해답**: 함수 f1 = { 오른쪽; 앞으로(1); 손; 뒤로(1); 왼쪽 } / 앞으로(1) → 부르기 f1 → 앞으로(2) → 부르기 f1 → 앞으로(1) → 부르기 f1 → 앞으로(3) → 부르기 f1 → 앞으로(2)  → 블록 15 · 명령 29 (`value_number`는 세지 않음)
- **목표**: `activate_all device` ∧ `reach` [9,1]
- **힌트 3단계 아이디어**: ① 간격이 들쭉날쭉하면 반복으로 줄이기 어려워. 대신 무엇을 묶을까? ② '함수 만들기'에 포트 들르기 5블록을 넣고 이름(그림)을 골라 ③ 함수 정의(흐린 블록)
- **설계 메모**: 순서만으로 25블록 > 17(`max_blocks` 17 = par + 2)

### 4.3 `space_adventure.s03` 두 번 쓰는 함수 / One Function, Two Loops

- **미션 이야기**: 태양 돛이 동쪽 줄과 북쪽 줄에 셋씩. 같은 '돛 펴기'를 두 반복에서 다시 쓴다
- **개념**: 함수 + 반복 · **새 블록**: —
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call`
- **보드 스케치**:

```text
. d . d . d . . .   ← 북쪽 줄: 태양 돛 3개(2칸 간격)
. . . . . . . . .
^ . . . . . . . .   시작(0,2) 동쪽 보기 … 동쪽 줄을 마친 뒤 북쪽으로 꺾어
(세로 줄에도 같은 간격의 돛 3개)
```
- **의도 해답(초안)**: 함수 f1 = { 앞으로(2); 왼쪽; 앞으로; 손; 뒤로; 오른쪽 } → 반복 3번{ 부르기 f1 } → 왼쪽 → 반복 3번{ 부르기 f1 }
- **목표**: `activate_all device`
- **힌트 3단계 아이디어**: ① 두 줄에서 하는 일이 같다면 한 번만 만들 수 있을까? ② 함수 안에 '돛 하나 펴기'를 넣고 반복에서 불러 ③ 함수 정의(흐린 블록)
- **설계 메모**: Phase 5에서 보드 확정 시 '함수 없이 반복 두 개'(블록 13+)가 `max_blocks`를 넘는지 점검

### 4.4 `space_adventure.s04` 똑똑한 함수 / Smart Function

- **미션 이야기**: 별 조각이 불규칙하게 흩어진 두 통로. "살피고-줍고-걷기"를 함수 하나로
- **개념**: 함수 안의 조건(W3 복습) · **새 블록**: —
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call`
- **보드 스케치**:

```text
* . . * . *  G      ← 둘째 통로(북쪽 방향, 별 조각 불규칙)
. 
^ * . * * .         ← 첫 통로(동쪽 방향, 별 조각 불규칙)
```
- **의도 해답(초안)**: 함수 f1 = { 만약 아이템?{ 손 }; 앞으로 } → 반복 5번{ 부르기 f1 } → 왼쪽 → 반복 4번{ 부르기 f1 }
- **목표**: `collect_all gem` ∧ `reach`
- **힌트 3단계 아이디어**: ① 별 조각을 만날지 말지 모를 때 쓰던 블록은? ② 함수 안에 '만약 아이템이면 손' + 앞으로 ③ 함수 정의(흐린 블록)
- **설계 메모**: Phase 5 점검: 함수 없이 `도착까지{만약 아이템?{손}; 앞으로}`(W3 전략)로 풀리지 않게 통로 모양을 정한다(R2-023)

### 4.5 `space_adventure.s05` 나선 성운 / Spiral Nebula

- **미션 이야기**: 셈: "'칸 수'를 1로 기억해 뒀어. 성운 길은 꺾을 때마다 한 칸씩 길어져. 칸 수를 하나씩 늘리자!"
- **개념**: 변수 도입 — 기억한 숫자 꺼내 쓰기·바꾸기 · **새 블록**: `value_variable` `variable_change`
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call` `variable_change` `value_number` `value_variable` · 스테이지 변수 '칸 수'(`palette.preset_variables`, 처음 1)
- **보드 스케치** (7×9, `^>v<` 시작, `*` 보석/열매/별 조각, `d` 장치, `k` 열쇠, `D` 문, `s` 스위치, `→↑←↓` 컨베이어, `N` NPC, `p` 소포, `f` 연료 전지):

```text
.______
.......
._____.
._..._.
._^_._.
.___._.
....._.
______.
______G
```
- **의도 해답**: 반복 7번{ 앞으로(v1); 오른쪽; v1 += 1 }  → 블록 5 · 명령 35 (`value_number`는 세지 않음)
- **목표**: `reach` (나선 끝)
- **힌트 3단계 아이디어**: ① 꺾을 때마다 걷는 칸 수가 어떻게 변해? ② 앞으로(칸 수) 뒤에 '칸 수 바꾸기 +1' ③ 반복과 앞으로(칸 수)(흐린 블록)
- **설계 메모**: v0.3: 새 블록 2개(QD-7 사유) — 변수는 '꺼내 쓰기'(`value_variable`)와 '바꾸기'(`variable_change`)가 함께 있어야 처음 뜻이 생긴다. '정하기'(`variable_set`)는 셈이 대신 해 둠(스테이지 `preset_variables`) → s06에서 처음. `value_number`는 숫자 칩(안 셈). 의도 해답 5블록, `max_blocks` 7 = par + 2. 순서만으로 13블록 > 7. **v0.2 점검의 빈틈을 막음**: v0.2 보드는 W3 '벽 따라가기'(`도착까지{만약 막혔나?{오른쪽}; 앞으로}`, 6블록)로 변수 없이 풀렸다 → 다섯째 구간 끝에 막다른 곁길 1칸을 둬 벽 따라가기가 곁길로 빠져 떨어지게 했다(앞 월드 전략 점검 ✅)

### 4.6 `space_adventure.s06` 연료를 계산해 목적지에 도착하라 / Fuel Math

- **미션 이야기**: 원문 예시 「연료를 계산해 목적지에 도착하라」 — 셈: "가는 데 9칸, 착륙 예비 2. 둘을 더해 기억해 두자!"
- **개념**: 변수 정하기 + 더하기 — 계산해서 기억하기, 연료 자원 · **새 블록**: `variable_set` `op_add`
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call` `variable_change` `value_number` `value_variable` `variable_set` `op_add`
- **보드 스케치**:

```text
f f f f f              ← 연료 전지 줄(각 3)
^ . . . . . . . . G     ← 시작 연료 1, 이동 1칸 = 연료 1, 도착 때 연료 2 남기기(착륙 예비)
(전지 줄에서 몇 개를 실을지 계산)
```
- **의도 해답(초안)**: 필요 ← 9 + 2 (= 11, 가는 칸 + 예비) → 실을 전지 수를 아이가 확인(전지 하나 3, 4개면 12 + 시작 1 ≥ 11) → 반복 4번{ 손; 앞으로 } → … 목적지로. 수치는 Phase 5에서 더하기만으로 확인되게 확정
- **목표**: `reach` ∧ `resource_at_least fuel 2`
- **힌트 3단계 아이디어**: ① 필요한 연료 = 가는 칸 수 + 예비. 지금 연료는? ② '정하기'로 필요 ← 9 + 2 ③ 변수 정하기(흐린 블록)
- **설계 메모**: v0.3: 새 블록 2개(QD-7 사유) — 계산 결과는 담을 곳이 있어야 쓸 수 있어 '정하기'와 첫 계산 기호 '더하기'를 함께. 빼기·곱하기는 s07·s09로 나눔(v0.2는 계산 블록 3개를 한 번에). 연료 규칙 `resource_rules.fuel{cost_per_move:1}`. 나눗셈 블록 없음(CE K-10). **위험**: 결정적 보드에서 '계산'이 꼭 필요하게 만들기 어렵다 — Phase 5에서 순서 풀이 > `max_blocks`·앞 월드 전략 점검 + 플레이테스트

### 4.7 `space_adventure.s07` 줄어드는 궤도 / Shrinking Orbit

- **미션 이야기**: 바깥에서 안으로 감기는 궤도, 한 번 꺾을 때마다 한 칸씩 짧아진다
- **개념**: 빼기 — 변수를 계산으로 줄이기 · **새 블록**: `op_subtract`
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call` `variable_set` `value_number` `value_variable` `op_add` `op_subtract` (이 스테이지만 `variable_change` 없음 — '빼기'로 줄이게)
- **보드 스케치** (9×7, `^>v<` 시작, `*` 보석/열매/별 조각, `d` 장치, `k` 열쇠, `D` 문, `s` 스위치, `→↑←↓` 컨베이어, `N` NPC, `p` 소포, `f` 연료 전지):

```text
__......_
__.____._
__._G._._
__.__._._
__...._._
_______._
>........
```
- **의도 해답**: v1 ← 7 → 반복 7번{ 앞으로(v1); 왼쪽; v1 ← (v1 − 1) }  → 블록 8 · 명령 35 (`value_number`는 세지 않음)
- **목표**: `reach` (궤도 중심)
- **힌트 3단계 아이디어**: ① 이번엔 칸 수가 늘어나? 줄어들어? ② 칸 수 ← 칸 수 − 1 ③ 변수 정하기(흐린 블록)
- **설계 메모**: v0.3: `variable_change`를 팔레트에서 빼 새 블록 `op_subtract` 하나에 집중(GD §5.1-3 — v0.2는 `variable_change −1`로도 같은 블록 수라 빼기가 필요 없었다). 의도 해답 8블록, `max_blocks` 10 = par + 2. 순서만으로 13블록 > 10. 첫 구간 끝에 막다른 곁길 1칸 → '벽 따라가기'로는 안 풀림(점검 ✅)

### 4.8 `space_adventure.s08` 별 세기 / Counting Stars

- **미션 이야기**: 셈: "별 조각을 딱 세 개만 모아 와. 세 개째를 주우면 바로 그 다음 칸에서 멈춰!"
- **개념**: 비교(같다·작다)와 세는 변수 · **새 블록**: `compare_equal` `compare_less`
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call` `variable_set` `variable_change` `value_number` `value_variable` `op_add` `op_subtract` `compare_equal` `compare_less`
- **보드 스케치**:

```text
^ . * . . * * . * . * G   ← 별 조각 6개, 셈은 '딱 3개째' 다음 칸에서 기다림
(안개 DM-GD-06 `fog_radius`로 3칸 앞까지만 보임)
```
- **의도 해답(초안)**: 개수 ← 0 → (개수 = 3) 될 때까지{ 만약 아이템?{ 손; 개수 += 1 }; 앞으로 }  (또는 '(개수 < 3)인 동안' — 같은 문제의 두 말투)
- **목표**: `collect_count gem 3` ∧ `reach`(셈 앞)
- **힌트 3단계 아이디어**: ① 몇 개 주웠는지 어디에 기억해 둘까? ② 주울 때마다 개수 += 1, 개수 = 3이 될 때까지 반복 ③ 개수 ← 0(흐린 블록)
- **설계 메모**: v0.3: 새 블록 2개(QD-7 사유) — '딱 3개'(같다)와 '3개보다 적은 동안'(작다)은 같은 세기 문제의 두 말투라 함께 보여 주고 비교한다. `compare_greater`는 s09로. **설계 위험(ADR-0019)**: 보드가 보이면 순서 풀이(7블록)가 세는 변수 풀이(9블록)보다 짧다 → `max_blocks`로 비교 블록을 강제할 수 없다. 대안: ① 안개(DM-GD-06 채택, DATA_MODEL §7.12 `fog_radius` — 표현 전용이라 시뮬레이션상 강제는 아님) ② 보드 변형(DM-GD-08, 보류) ③ 학습 목표 스테이지로만 두고 별 기준은 관대하게. Phase 5 결정

### 4.9 `space_adventure.s09` 별자리 잇기 / Connect the Stars

- **미션 이야기**: 엉킨 별자리 세 개를 하나씩 다시 잇는다. 모양은 같고 크기가 두 배씩 커진다
- **개념**: L5 함수 재사용(구간 시작) · 곱하기·크다 · **새 블록**: `op_multiply` `compare_greater`
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call` `variable_set` `variable_change` `value_number` `value_variable` 계산(+ − ×)·비교(= < >) 블록
- **보드 스케치**:

```text
별자리 세 개(크기 1·2·4 — 두 배씩 커지는 네모 고리)에 신호등 장치
함수 f1 = 고리 한 바퀴(변수 '변 길이'를 읽음)
```
- **의도 해답(초안)**: 변 ← 1 → (변 > 4) 될 때까지{ 부르기 f1; (다음 별자리로 이동); 변 ← 변 × 2 } / f1 = 반복 4번{ 앞으로(변); 손; 오른쪽 }
- **목표**: `activate_all device`
- **힌트 3단계 아이디어**: ① 세 별자리에서 똑같은 것과 다른 것은? ② 다른 것(크기)은 변수로 두 배씩, 같은 것(한 바퀴)은 함수로 ③ 함수 정의(흐린 블록)
- **설계 메모**: v0.3: 새 블록 두 개(QD-7 사유) — '두 배로 커지는 수'(곱하기)와 '얼마보다 커졌나'(크다)는 한 이야기라 함께. v1 함수는 매개변수가 없어(BRIEF §4) **전역 변수**로 크기를 넘긴다 — 매개변수 도입 여부(PRD Q-09)에 따라 다시 설계. 함수 재사용(REQ-BLOCK-025)의 필수성은 Phase 5 점검

### 4.10 `space_adventure.s10` 그리고! / And!

- **미션 이야기**: 노바: "별 조각이 있는 **그리고** 길이 막힌 곳 — 둘 다일 때만 그 표시야."
- **개념**: `그리고` — 두 조건이 모두 맞을 때 · **새 블록**: `logic_and`
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call` `variable_set` `variable_change` `value_number` `value_variable` 계산·비교 + `logic_and` · **`block_limits: {if: 1, if_else: 1}`**
- **보드 스케치**:

```text
길 모퉁이(앞이 막힌 칸) 중 별 조각이 있는 곳에서만 '신호'를 남기고 왼쪽, 별 조각 없는 모퉁이는 오른쪽
```
- **의도 해답(초안)**: …까지{ 만약 (아이템? 그리고 막혔나?){ 손; 왼쪽 } 아니면 { 만약… } } — `if` 1개 제한으로 '만약 안의 만약' 대신 `그리고`가 필요
- **목표**: `collect_all gem` ∧ `reach`
- **힌트 3단계 아이디어**: ① 두 가지를 동시에 확인해야 하는 곳은 어디야? ② '그리고' 블록 양쪽에 조건 두 개 ③ 만약-아니면 + 그리고(흐린 블록)
- **설계 메모**: 블록 수만으로는 `그리고`가 중첩 `만약`보다 짧지 않다(둘 다 같음 — 분석). 그래서 **`palette.block_limits`로 `if`·`if_else` 개수를 제한**해 논리 블록이 필요하게 만든다(DATA_MODEL §7.6에 있는 필드). `max_blocks` 13 ≥ par + 2(추정 par 11)

### 4.11 `space_adventure.s11` 또는, 아니다 / Or, Not

- **미션 이야기**: 셈: "'또는'은 하나만 맞아도 예, '아니다'는 거꾸로!" — 신호등(장치)과 별 조각 중 아무거나 있으면 손
- **개념**: `또는`·`아니다` · **새 블록**: `logic_or` `logic_not`
- **허용 팔레트**: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `interact` `repeat_times` `repeat_forever` `repeat_until` `sense_goal` `if` `sense_blocked` `sense_item` `if_else` `function_define` `function_call` `variable_set` `variable_change` `value_number` `value_variable` 계산·비교 + `logic_and` `logic_or` `logic_not` · `block_limits`
- **보드 스케치**:

```text
문이 닫혔거나(막힘) 목표가 아닌 동안 계속… / 장치 위이거나 별 조각 위면 손
```
- **의도 해답(초안)**: (목표? 또는 …) 될 때까지{ 만약 (아니다 막혔나?){ 앞으로 } 아니면 { 왼쪽 } … }
- **목표**: `activate_all device` ∧ `reach`
- **힌트 3단계 아이디어**: ① '둘 중 하나라도'를 블록으로 어떻게 말할까? ② '또는' + 감지 두 개. 거꾸로가 필요하면 '아니다' ③ 반복과 첫 조건(흐린 블록)
- **설계 메모**: 새 블록 2개(QD-7 사유): 원문 L5 「복합 조건」의 나머지 두 낱말이고 최종 도전(s12) 전 마지막 일반 스테이지라 더 나눌 자리가 없다 — 스테이지 수를 늘리지 않는 대신 사유 기록. `또는`은 같은 행동을 두 번 쓰지 않게 해 블록을 줄인다(분석: `만약 A{X}; 만약 B{X}`보다 X 길이만큼 짧음) — `max_blocks`로 강제 가능. `아니다`는 `block_limits`로 `if_else`를 막아 필요하게

### 4.12 `space_adventure.s12` 탱글이와 바람의 춤 / Dance with Tangly — **도전(L5)**

- **미션 이야기**: 하늘 꼭대기 구름 둥지. 시무룩한 탱글이 둘레 네 바람길을 한 번에 다시 이으면, 바람이 노래하고 탱글이가 웃는다(엔딩 컷신으로 이어짐)
- **개념**: 최종 도전 — 차례·반복·조건·함수·변수·논리 모두 · **새 블록**: —
- **허용 팔레트**: 전체 30종(L1~L5)
- **보드 스케치**:

```text
네 구역(모험섬·공장·숲·별항구를 닮은 네 모서리)에 바람 장치가 있고,
구역마다 '돌기 + 장치 켜기' 패턴은 같지만 크기(변수)와 길(조건)이 다르다.
가운데 탱글이 둥지 = 목표
```
- **의도 해답(초안)**: 함수 '바람 잇기'(조건 포함) + 변수 '구역 크기' + 계속 반복 — 마지막 장치가 켜지면 탱글이가 춤추며 성공(계속 반복의 목표 확인)
- **목표**: `activate_all device` ∧ `reach`
- **힌트 3단계 아이디어**: ① 네 구역에서 똑같은 일은 무엇이고, 다른 것은 무엇이야? ② 같은 일은 함수로, 다른 크기는 변수로, 끝은 '계속 반복'에 맡겨 ③ 함수 정의(흐린 블록)
- **설계 메모**: 엔딩 진입 스테이지라 **힌트 3단계를 다른 스테이지보다 많이 보여 준다**(흐린 블록 최대 ⌊par/2⌋). 너무 어려우면 엔딩을 못 보는 아이가 생긴다 — 플레이테스트 가설 H9(GAME_DESIGN §11)


## 5. 미결정 · 변경 이력

| ID | 내용 | 기본안 | 결정 |
|---|---|---|---|
| Q-W4-01 | 함수 매개변수(PRD Q-09) | v1 없음 — s09는 전역 변수로 크기 전달 | 사용자 |
| Q-W4-02 | 비교 블록이 꼭 필요한 스테이지(s08) 설계 방법 | 안개(DM-GD-06) 또는 보드 변형(DM-GD-08) — Phase 5 | B3·A2 |
| Q-W4-03 | 논리 블록 강제를 `block_limits`로 하는 방식이 아이에게 공정하게 느껴지는가 | 팔레트에 '만약 블록 1개만!' 표시 | B4·플레이테스트 |
| Q-W4-05 | 변수 도입 순서: s05 = 미리 만든 변수 + `value_variable`·`variable_change`, s06 = `variable_set`·`op_add`(R2-005 제안 「s05 = set + value_variable, s07 = change」와 다름) | 이 안 — 바꾸기 없는 변수는 결정적 보드에서 쓸모가 없어 도입 문제가 안 된다. GAME_DESIGN §5.2와 일치 | B3(Phase 5 플레이테스트) |
| Q-W4-04 | s12 최종 도전을 못 깨면 엔딩을 못 보는가 | 엔딩은 s12 성공 시. 대신 힌트를 넉넉히, s12 실패 3회 뒤 '노바와 함께 풀기'(힌트 3단계 자동 제안 — 정답 공개는 아님) | 사용자(§12 Q-GD-08) |

| 날짜 | 내용 |
|---|---|
| 2026-11-28 | v0.1 최초 작성(B3) — 스케치 점검은 CODING_ENGINE §8 규칙의 스크래치 시뮬레이터(Phase 0 임시) |
| 2026-11-28 | v0.2 수정 라운드 1(F2): 도전이 아닌 스테이지 `max_blocks ≥ 의도 해답 + 2`(QD-7·R2-005, 못 지킨 곳은 사유), 새 블록 1개 원칙(2개면 사유), 점검에 프로그램 검증·**앞 월드 전략** 추가(R2-023 — 시험한 것만 주장), 미점검 행 = Phase 5 검증 예정, 해금 문장(W2 = W1 s10). 시뮬레이터 v0.3(감지 `tick + 1`) |
