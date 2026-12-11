# P5-PB — Phase 5 착수 계획 조사: 콘텐츠 · 구조 · 작업 분해 (2026-12-11)

> **Phase 5 착수 조사 원본**(읽기 전용 조사 작업자 산출 — 콘텐츠·구조·작업 분해, 2026-12-11). Queen이 대조해 `PHASE5_PLAN.md`를 썼다. **결정은 `PHASE5_PLAN.md`와 BRIEF D-094·D-095가 정본** — 이 문서의 권장안·추정과 다르면 PLAN을 따른다. 줄 번호는 조사 시점 기준.

- 작성: 계획 조사 작업자 P5-PB(읽기 전용). 받는 사람: Queen(`docs/phase-reports/PHASE5_PLAN.md` 작성용).
- 범위 밖(P5-PA 몫): 게이트 판정표 · 시험 ID 배정 · CI 변경. 이 글은 콘텐츠 · Core 빈자리 · 작업 분해 · 위험 · 질문만 다룬다.
- 근거 표기: 문서 `문서 §절` 또는 `문서:줄`, 코드 `파일:줄`. 줄 번호는 조사 시점 기준이다. **(추측)** = 문서·코드에 직접 적혀 있지 않은 내 해석이다.
- 표기: 월드 W1 모험섬 `adventure_island` · W2 로보 공장섬 `robo_factory` · W3 신비의 숲섬 `mystery_forest` · W4 별항구 `space_adventure`. CI의 창 단계 "W1/W2"와 헷갈리지 않게 CI 단계는 "CI-W1"처럼 쓴다.
- Python 시뮬레이터(`docs/game-design/worlds/sim/`)는 **읽기만 했다**. 실행하지 않았고 결과 파일도 만들지 않았다. 아래 "시뮬레이터 결과"는 저장소에 이미 있는 `sim/out/*.json`과 월드 문서 "점검" 열을 옮긴 것이다.
- 크기 표기: **S** ≈ 1~2일 1인 · **M** ≈ 3~5일 1인 · **L** ≈ 1주 이상(추측 — P4 실적에서 어림한 상대값).

---

## A. 월드 3개 콘텐츠 현황

### A.1 한눈에 — W1(P4 시작 시점)과 비교한 완성도

| 항목 | W1 (P4 시작 때) | W2 로보 공장섬 | W3 신비의 숲섬 | W4 별항구 |
|---|---|---|---|---|
| 문서 판·상태 | v0.4 "완전 명세"(`adventure_island.md:1,9`) | v0.2 "개요 + 스케치", Proposed(`robo_factory.md:1,8`) | v0.2 + 12-08 블록 이름 정정(`mystery_forest.md:1,8,289`) | v0.2 Proposed(`space_adventure.md:1,8`) |
| 학습 주제(원문 §6) | 순차 실행 | 반복(반복·횟수·중첩·최적화) | 조건(If·If/Else·장애물·아이템 감지·조건 행동) | 함수·변수(정의·호출·변수·변경·복합 문제) |
| 스테이지 수(OD-18, D-072·D-093) | 12 | 10 = 일반 9 + 도전 s10 | 10 = 일반 9 + 도전 s10 | 12 = 일반 8 + L5 s09~s12(s12 최종 도전·엔딩) |
| 정확한 보드(ASCII) | 12/12 | **10/10** | **10/10**(높이는 s01만 적힘) | **4/12**(s01·s02·s05·s07) — 나머지 8개는 글 스케치 |
| 스테이지 JSON 초안 | 12개(`<details>` 블록 — P4-C가 글자 그대로 꺼냄, `PHASE4_NOTES_C.md` §3) | **없음** | **없음** | **없음** |
| 기준 해답 | 30개(성공 18 · 실패 예시 12) | 의도 해답 10개(성공만). 실패 예시는 s03 한 줄 메모뿐(`robo_factory.md` §4.3) | 의도 해답 10개(성공만) | 의도 해답 4개 확정 + 8개 "초안"(s03·s04·s06·s08~s12) |
| par | 최적성 탐색 12/12 ✅(`sim/out/w1_par.md`) | **추정**(의도 해답의 블록·명령, `robo_factory.md:67`) | 추정 | 추정 4 + "≈" 8 |
| 시뮬레이터 결과 | `verify.json` 237검사 실패 0 + P4 엔진 재대조 30/30 | `sketches.json` 10행: 의도 해답 성공 10 · L1만으로 불가 10 · 앞 월드 전략 해당 없음 | 10행: 성공 10 · L1 불가 10 · **앞 월드 전략 ⚠ 2**(s05·s07이 `계속{앞으로; 손}`으로 풀림) | **4행만**(s01·s02·s05·s07): 성공 4 · L1 불가 4 · 앞 월드 전략 6개 안 통함 |
| 제품 엔진(HeadlessRunner) 대조 | 30/30(P4-C 첫날) | 없음 — 견본 `p4_w2`의 s01·s02 두 개만 제품 엔진으로 성공 확인(`PHASE4_NOTES_C.md` §3) | 없음 | 없음 |
| world.json 초안 | 있음(§2.3) | 없음(목표 6·미션 5 표만) | 없음(목표 7·미션 4 표만) | 없음(목표 8·미션 4 표만) |
| 문장 | ko 대부분 + en 일부(P4에서 147키씩 완성) | ko: 미션 첫 대사 1줄씩 · 힌트 "아이디어" · 이야기. en: 제목뿐 | 같음 | 같음 |
| 허브 | 마커·좌표 표(§3) | 한 문단(구역 5 · 바람방울 8 · 허브 변화 5, `robo_factory.md:60-63`) | 한 문단(구역 5 · 안개가 미션마다 걷힘, `mystery_forest.md:60-63`) | 한 문단(구역 5 · 별자리 지도 · 낮은 중력 구역, `space_adventure.md:61-64`) |
| 컷신 | 오프닝 6컷(§2.4) | 없음 | 없음 | 엔딩 = 이야기 방향뿐(GAME_DESIGN §2.4) — 컷 구성 없음 |
| 보상 | 정본 그대로 | 미션 5개 표(코인·XP) + 월드 모자 `robo_factory.cos_hat_gear`(GAME_DESIGN §7.6) | 미션 4개 + `mystery_forest.cos_hat_mushroom` | 미션 4개 + `space_adventure.cos_hat_bubble` + m04 `core.cos_acc_tangly` |

**한 줄 판정**: W2 ≈ 보드·의도 해답은 다 있고 시뮬레이터로 확인됨(완성도 중) · W3 ≈ 같은 수준이지만 개념 강제 결함 2 + QD-7 예외 2(중) · W4 ≈ 8/12 미점검, 연료 계산·복합 문제·엔딩이 스케치뿐(낮음). 세 월드 모두 스테이지 JSON · 실패 예시 해답 · en 문장 · world.json · 허브 배치 · 제품 엔진 대조가 없다.

### A.2 W2 로보 공장섬 — 스테이지

| stage | 개념 | 새 블록 | 보드 | 목표 | par 추정(블록/명령) | max_blocks | 점검(Phase 0) | 메모 |
|---|---|---|---|---|---|---|---|---|
| s01 | N번 반복 도입 | `repeat_times` | 6×3 | activate_all device | 3/8 | 6 | ✅ | 코치 마크 "감싸 넣기" |
| s02 | 반복 안 여러 블록 | — | 5×5 | reach | 5/12 | 8 | ✅ | |
| s03 | 횟수 정확히 | — | 9×3 | activate_all | 3/12 | 6 | ✅ | 실패 예시 `반복 5번` → fell_void 넣기로 함 |
| s04 | 여러 장치(원문 예시) | — | 5×5 | activate_all | 5/24 | 8 | ✅ | |
| s05 | 반복 앞뒤(원문 예시 "로봇 생산 라인") | — | 9×3 | activate_all ∧ reach | 6/13 | 9 | ✅ | 스위치 → 컨베이어(시작 off) |
| s06 | 중첩 도입 | (중첩) | **4×4** | activate_all | 8/36 | 10 | ✅ | 바깥 반복만 = 11 > 10 |
| s07 | 중첩 연습 | — | 5×3 | activate_all | 8/36 | 10 | ✅ | 바깥 반복만(9)도 ★★ |
| s08 | `계속 반복` 도입 | `repeat_forever` | 12×3 | activate_all | 3/22 | 5 | ✅ | Q-W2-01: `repeat_times(11)`과 블록 수 같음 |
| s09 | 제한된 블록(원문 예시) | — | 5×3 | activate_all | 7/24 | 9 | ✅ | **W3 해금 스테이지** |
| s10 ★도전 | L5 최적화 | — | 6×7 | activate_all | 13/52 | 14 | ✅ | `반복 2번`이면 마지막에 떨어짐 → forever 필요 |

- 메커닉: tile `ground` `void` `wall` `goal` · entity `device` `conveyor` `switch` `door` `bridge` `gem` `coin`(`robo_factory.md` §1). 모두 Core에 있다(B.1).
- NPC: 오토(원기둥 + 외바퀴 + 머리 톱니) · 도·레·미(크기 다른 작은 구 3대, `npc_minibots` 한 ID — GAME_DESIGN §3.6). 미션 5개, 모자 `cos_hat_gear`.
- 허브 변화 5: m01 바람개비 돌기 · m02 램프 켜짐 · m03 선반 정리 · **m04 컨베이어가 움직여 탈 수 있음**(Q-W2-02, 물리) · s09 정거장 점등(`robo_factory.md:62`).
- **TBD·미점검**: par 전부 추정 · Q-W2-01(s08 forever의 쓸모 — s10이 맡음) · Q-W2-02(탈 수 있는 컨베이어 — "성능 측정 후") · 실패 예시 해답 없음 · en 문장 없음.
- **새로 찾은 것**(정본 규칙과 대조, 추측 아님 — 숫자만 비교):
  - GAME_DESIGN §5.5 난이도 규칙 ① "다음 섬 해금에 필요한 스테이지의 par는 앞 스테이지 par의 1.5배를 넘지 않는다"(`GAME_DESIGN.md:496`): W3 해금 스테이지 s09 par 7 ÷ s08 par 3 = **2.33배** → 규칙 위반.
  - CT-T01 "그 밖 월드 5×5 ~ 12×12"(`TEST_PLAN.md:602`, GAME_DESIGN §4.2.1 `:353`): 짧은 변이 5보다 작은 보드가 **7개**(s01 6×3 · s03 9×3 · s05 9×3 · s06 4×4 · s07 5×3 · s08 12×3 · s09 5×3).

### A.3 W3 신비의 숲섬 — 스테이지

| stage | 개념 | 새 블록 | 보드 | 목표 | par 추정 | max_blocks | 점검 | 메모 |
|---|---|---|---|---|---|---|---|---|
| s01 | 될 때까지 + 목표에 왔나? | `repeat_until` `sense_goal`(2 — 사유) | 10×3(h 0~2) | reach | 3/9 | 5 | ✅ | `repeat_times`를 팔레트에서 뺌 |
| s02 | 만약 + 막혔나?(원문 예시) | `if` `sense_blocked`(2 — 사유) | 7×7 | reach | 6/19 | 8 | ✅ | |
| s03 | 아이템 위인가? | `sense_item` | 10×3 | collect_all gem ∧ reach | 6/14 | 8 | ✅ | |
| s04 | 만약-아니면 | `if_else` | 7×7 | reach | 6/19 | 8 | ✅ 앞 월드 전략 2개 안 통함 | |
| s05 | 원문 예시 "특정 조건에서만 문" | — | 11×3 | reach | 9/16 | **10 = par+1**(QD-7 예외) | ⚠ **`계속{앞으로; 손}`(3블록)로 풀림** | 재설계 Phase 5(`mystery_forest.md:173`) |
| s06 | 원문 예시 "상황에 맞게 경로" | — | 7×7 | reach | 10/24 | **10 = par**(QD-7 못 지킴) | ✅ | "Phase 5에서 보드를 길게"(`:194`) |
| s07 | N번 + 만약(W2 복습) | — | 9×3 | collect_all ∧ reach | 5/12 | 7 | ⚠ **`계속{앞으로; 손}`로 풀림** | 재설계 Phase 5 |
| s08 | 반복 뒤 블록 · 배달 | — | 7×7 | deliver package→npc ∧ reach | 8/21 | 10 | ✅ | |
| s09 | 세 갈래 조건 | — | 7×7 | collect_all ∧ reach | 9/27 | 11 | ✅ | **W4 해금 스테이지** |
| s10 ★도전 | 반복 + 조건 | — | 7×7 | collect_all ∧ reach | 13/28 | 14 = par+1 | ✅ | |

- 메커닉: `water` `key` `door` `obstacle` `npc` `package` 포함, 모두 Core에 있음. 보석 = 이야기상 "반딧불 열매".
- NPC: 반디(빛나는 구 + 잎 날개) · 모스(이끼 거북) · 포리와 소리(버섯 쌍둥이, `npc_twins` 한 ID). 미션 4개, 모자 `cos_hat_mushroom`.
- 허브: 안개가 미션마다 한 구역씩 **걷힌다**(숨기기), 바람방울 3개는 안개가 걷힌 구역에만(`mystery_forest.md:62`).
- **TBD·미점검**: s05·s07 개념 강제(재설계안 = "손해 장치" 또는 `block_limits`로 `interact` 개수 제한, `:173`) · s06 여유 · Q-W3-01 안개 연출 `fog_radius`(채택 권장, `:281`) · Q-W3-02 구멍도 '막힘'(플레이테스트 — OD-23으로 불가) · Q-W3-03 팔레트에서 블록 빼기.
- **새로 찾은 것**: CT-T01 5×5 최소에 걸리는 3줄 보드 4개(s01 · s03 · s05 · s07). 이야기의 "반딧불 열매"와 Core 문장의 아이템 이름 `core.mechanic.gem.name`("보석")이 어긋난다(B.11).

### A.4 W4 별항구 — 스테이지

| stage | 개념 | 새 블록 | 보드 | 목표 | par | max_blocks | 점검 | 상태·문제 |
|---|---|---|---|---|---|---|---|---|
| s01 | 함수 부르기(원문 예시 "우주선") | `function_call` | 8×3(h) | activate_all ∧ reach | 8/10(잠긴 4 + 4) | 10 | ✅ | `jump`을 팔레트에서 뺌, 잠긴 `starter_program` |
| s02 | 함수 만들기(원문 예시) | `function_define` | 10×3 | activate_all ∧ reach | 15/29 | 17 | ✅ | s01 → s02 par 1.9배(해금 스테이지는 아님) |
| s03 | 함수 + 반복 | — | 9×9 | activate_all | ≈10/≈30 | 12 | **미점검** | 보드 = 글 스케치 |
| s04 | 함수 안 조건 | — | 8×6 | collect_all ∧ reach | ≈9/≈20 | 10 | **미점검** | W3 전략으로 풀리지 않게 모양을 정해야 함(`:152`) |
| s05 | 변수 도입 | `value_variable` `variable_change`(2) | 7×9 | reach | 5/35 | 7 | ✅ | `preset_variables` '칸 수' |
| s06 | 원문 예시 "연료 계산" | `variable_set` `op_add`(2) | 10×5 | reach ∧ resource_at_least fuel 2 | ≈10/≈25 | 12 | **미점검** | "수치는 Phase 5에서 확정"(`:189`) · "결정적 보드에서 계산이 꼭 필요하게 만들기 어렵다"(`:192`) |
| s07 | 빼기 | `op_subtract` | 9×7 | reach | 8/35 | 10 | ✅ | `variable_change`를 뺌 |
| s08 | 비교 · 세는 변수 | `compare_equal` `compare_less`(2) | 12×3 | collect_count gem 3 ∧ reach | ≈9/≈20 | **"—(위험 참조)"** | **미점검** | 순서 풀이(7) < 변수 풀이(9) — `max_blocks`로 강제 불가, 안개는 표현 전용(`:229`) |
| s09 | L5 함수 재사용 · 곱하기·크다 | `op_multiply` `compare_greater`(2) | 10×10 | activate_all | ≈12/≈40 | 14 | **미점검** | 매개변수 없음(OD-16) → 전역 변수 |
| s10 | 그리고 | `logic_and` | 8×8 | collect_all ∧ reach | ≈11/≈30 | 13 | **미점검** | `block_limits {if:1, if_else:1}`로 강제 |
| s11 | 또는·아니다 | `logic_or` `logic_not`(2) | 8×8 | activate_all ∧ reach | ≈11/≈30 | 13 | **미점검** | 스케치가 "**장치 위**이거나 별 조각 위면 손"(`:270`)을 감지해야 함 — B.1 |
| s12 ★최종 | 전부 | — | **12×12** | activate_all ∧ reach | ≈15/≈60 | 17 | **미점검** | 엔딩 진입 · 힌트 넉넉히(흐린 블록 ⌊par/2⌋, `:292`) · OD-26 "노바와 함께 풀기" |

- 메커닉: `device` `fuel_cell` `switch` `door` `gem` `npc` `package` `coin` + `resource_rules.fuel`. 모두 Core에 있음(B.1).
- NPC: 노바 선장(키 큰 원뿔 + 둥근 헬멧) · 셈(정육면체 머리 숫자 화면 + 다리 넷) · 탱글이(엔딩 — `core.rig.tangly` 있음). 미션 4개, 모자 `cos_hat_bubble`(반투명 α 0.35), 엔딩 보상 `core.cos_acc_tangly`.
- 허브: 계산 교실 칠판에 "변수 값이 실시간으로 바뀌는 장식" · 별자리 지도가 미션마다 이어짐 · **낮은 중력 구역**(점프가 더 높음, `:63`) · 출항 부두(엔딩 출발).
- 엔딩(GAME_DESIGN §2.4 `:128-133`): 별돛배 → 구름 둥지 → 탱글이와 바람의 춤(s12) → 네 섬이 가까이 떠오름 → 새 섬 실루엣 "다음 섬으로!" → 꾸미기 "탱글이 구름 친구". 데이터 연결 = W4 `completion.cutscene`(GAME_DESIGN §7.1 `:546`).
- **TBD·미점검**: OD-18 근거 그대로 — **연료 계산(s06)·복합 문제(s09~s12)는 Phase 0 미점검**(GAME_DESIGN §5.6 `:507`) · Q-W4-02(s08 비교 강제) · Q-W4-03(`block_limits` 공정성 — 팔레트 "×N" 표시는 있음, `palette_view.gd:188-189`) · Q-W4-05(변수 도입 순서) · Q-W4-01은 OD-16(매개변수 없음, D-055)으로 해소 · Q-W4-04는 OD-26(D-093)으로 해소.
- **새로 찾은 것**:
  - s11: `sense_item`은 "스위치·장치는 주울 것이 아니라 대상이 아니다"(`CODING_ENGINE.md:1392`, `board_simulation.gd:570-575`) → 스케치대로는 감지할 블록이 없다(새 감지 = 새 블록 = Core MINOR). 기존 어휘로 다시 설계해야 한다.
  - s08: 이야기 "딱 세 개만" — `collect_count`는 "`count`개 **이상**"(DATA_MODEL §7.5 `:993`) → "딱"을 판정할 목표 종류가 없다. 문구를 바꾸거나 `reach` 칸으로 표현해야 한다.
  - CT-T01 5×5 최소에 걸리는 보드 3개(s01 8×3 · s02 10×3 · s08 12×3).
  - s12 12×12: Compact 1280×720 가운데 칸 **29.1 × 23.5 px < 32**(GAME_DESIGN §4.2.1 `:353`, D-060 "P5 스테이지 설계 때 재검토"). s09 10×10도 위험(추측 — 측정 없음).
  - W4는 함수·변수·논리 블록을 **실제 콘텐츠로 처음** 쓴다(이름 고르기 · 함수 영역 · 변수 띠는 P3에 견본으로만 시험). 블록 옆 값 말풍선 "= 6"·"⤵ 함수 실행 중" 꼬리표는 P6로 미룸(PHASE3_REPORT 7절 `:109`, UI_UX_SPEC `:636-638`).

### A.5 세 월드 합계와 제작량 (추정)

| 항목 | W2 | W3 | W4 | 합 |
|---|---|---|---|---|
| 스테이지 | 10 | 10 | 12 | 32(W1 포함 44 — CT-T03) |
| 새 블록 | 2 | 6 | 14 | 22(+ W1 7 + `value_number` = 30) |
| 새 블록 2개 스테이지(`two_new_blocks_reason` 필요) | 0 | 2(s01·s02) | 5(s05·s06·s08·s09·s11) | 7 |
| 미션 · NPC 항목 | 5 · 2(도·레·미를 한 항목으로 볼 때) | 4 · 3 | 4 · 3 | 13 · 8 |
| 문장 키(언어당, W1 147 기준 어림 — 추측) | ≈ 115 | ≈ 120 | ≈ 155(엔딩 자막 · 새 블록 카드 14 포함) | **≈ 390 × ko·en ≈ 780** |
| 2D 그림(썸네일 · 월드 아이콘 · 업적 · 모자) | 4 | 4 | 4(+ 탱글이 꾸미기 아이콘) | 12~13 |
| 허브 새 소품(월드 상징 — B.3, 추측) | ≈ 10 | ≈ 10~12 | ≈ 10 | ≈ 30~32 |

---

## B. Core에 없는 것 — 데이터만으로는 만들 수 없는 것

판정 기준: MODULE_SYSTEM §10.2 경계(`MODULE_SYSTEM.md:1487`) · ADR-0006 결정 2 · `:49` — "기존 규칙 어휘" = Core 메커닉 18 · 블록 30 · 목표 7 · 훅 3 · `tile_style` · **Core 자산 키**. 이 밖은 Core MINOR(OD-33, D-039). 모듈 PR이 `modules/` 밖을 한 줄이라도 건드리면 G-1 FAIL(`MODULE_SYSTEM.md:1506`, C-3 `:1481`: `core/` `presentation/` `localization/` `assets/` `tools/` `tests/` `addons/` `project.godot`).

| # | 항목 | 근거 | 지금 상태 | 몫 |
|---|---|---|---|---|
| B.1 | **메커닉·블록·목표** | BRIEF §4·§5, ARCHITECTURE §13 P5 행(`ARCHITECTURE.md:3248` "W2~W4 메커닉·블록은 Phase 3에서 이미 구현") | `mechanics.json` 타일 5 + 오브젝트 13 = 18 · `blocks.json` 30종 전부 · BoardSimulation이 컨베이어 연쇄·고리(`board_simulation.gd:770-836`)·연료(`:434-437`, `:721-744`)·`collect_count`(`:1033`)·`activate_all`(`:1055`)·`resource_at_least`(`:1074`)를 구현 | **스케치 전부 기존 어휘로 가능 — 3곳 빼고**: ① W4 s11 "장치 위?" 감지 없음 ② W4 s08 "딱 3개" 목표 없음 ③ W3 s05 재설계안 "손해 장치"는 새 메커닉. → **권장: 셋 다 데이터 쪽 재설계**(`block_limits`·문구·보드). 새 감지/목표를 만들면 Core MINOR + 정본 4종(CE·DATA_MODEL·MODULE_SYSTEM·시험) |
| B.2 | **허브 아트 생성기** | D-014 · W1 방식 = 허브 씬은 마커만 + world.json `hub.props`의 `core.mesh.*`(`modules/adventure_island/scenes/hub.tscn` 노드 116개 중 Marker3D 115, `world.json` props 28) · `PHASE4_NOTES_W.md` §2(새 명소 생성기 14 + fx 4) | `asset_keys.json` 107키 — 범용(나무·바위·집·섬·다리·구름·울타리) + **W1 전용 명소**(지도탑·게시판·바람길 정거장·동상·분수…). 공장·숲·우주 소품 **0개**. 모르는 키 = `REF_UNKNOWN_CORE_ASSET_KEY` 오류(`module_validator.gd:472-477`) → 키가 main에 들어오기 전에는 모듈 PR이 검증을 못 통과 | **Core MINOR**(새 생성기 ≈ 30 + 예산 행 `tests/performance/budgets.json` + 자산 키). 대안(데이터만): 모듈 씬에 기본 도형(`BoxMesh`·`CylinderMesh`·`PrismMesh`·`TorusMesh` + `StandardMaterial3D` — 허용 목록 `module_script_rules.json` `allowed_resource_types`)으로 직접 짓기 — 플랫 셰이딩·밀도 품질·충돌 규칙·예산 시험을 못 쓴다(추측) → Q-P5-5 |
| B.3 | **허브 변화 "숨기기"**(W2 m03 어지러운 선반 → 정리, W3 안개가 걷힘) | `state_props`는 `visible_when`(보이기)만 — 부정 조건 없음(`PHASE4_NOTES_W.md` N-W02, DATA_MODEL §8.4) | 데이터로는 불가. **훅 경로는 있음**: `hub_presentation` 훅 → `HubFacade.set_marker_visible`(`hub_facade.gd:11`, 충돌까지 함께 `hub_facade_impl.gd:34-41`) + `HubProgressView.missions_completed`(`hub_progress_view.gd:9`). 실제 허브 연결도 있음(`hook_host.gd:107-129`) — P4에서는 견본 모듈로만 씀 | 둘 중 하나: **Core MINOR** `state_props[].hidden_when`(DATA_MODEL 선택 필드 + 검증기 + WorldHubController) / **모듈 훅 스크립트**(데이터 + builtin 스크립트, Core 0줄 — `modules/*/scripts/**` Queen 승인·보안 검사 대상) → Q-P5-6 |
| B.4 | 허브 물리 연출(W2 탈 수 있는 컨베이어 · W4 낮은 중력 구역 · W4 칠판 실시간 값) | Q-W2-02 · `space_adventure.md:63` | 없음. 모듈 씬에 `AnimatableBody3D`·`Area3D`·글자 노드(`Label3D`)는 허용 목록 밖(`allowed_node_types` 18종). 추측: `StaticBody3D.constant_linear_velocity`로 "흐르는 바닥"은 데이터로 될 수도 있다(시험한 적 없음) | Core(PlayerController·허브 규칙) 또는 **범위 밖으로 미룸**(권장 — 원문 요구 아님) → Q-P5-7 |
| B.5 | **바람방울 허브 수집품**(월드당 8, GAME_DESIGN §7.9) | OD-28(Phase 6 전) | 코드·스키마 0(grep `바람방울|collectible` 결과 없음) | P6 — W2~W4 허브는 놓을 자리만 마커로(모르는 Marker3D는 무해) |
| B.6 | **테마 팔레트 · `tile_style`** | DATA_MODEL §8.2.1 "표현 계층이 고를 타일 메시 변형"(`DATA_MODEL.md:1189`) | 팔레트는 퍼즐(`puzzle_stage.gd:213-214, 256-266`)·허브(`world_hub_controller.gd:955`)·월드맵 섬(`world_map_3d.gd:4-5`)이 씀 → 색만 바꾸는 것은 데이터로 됨. **`tile_style`은 검증만**(`module_validator.gd:861-864`, presentation 참조 0) — `metal`·`forest`·`space`를 넣어도 W1 잔디 블록 모양에 색만 바뀐다 | 선택 Core MINOR(타일 윗면 무늬 3종 + 허브 섬 바닥 변형) — 없으면 "색 바꾼 블록"으로 출시(아트 리뷰 사람 몫) → Q-P5-16 |
| B.7 | **NPC 리그·액세서리** | GAME_DESIGN §3.6 · DATA_MODEL §8.3(`appearance` = `body_color` + `accessory` Core 키뿐, `:1222`) | 리그 모양 7종 있음(`npc_parts.gd:7` basic·cylinder·box·cone·sphere·turtle·tangly). 액세서리는 W1용 6종뿐(`acc_flag`·`cape`·`map_roll`·`hardhat`·`bread_hat`·`scarf`). **버섯 모양 없음** · 크기(scale) 필드 없음 · NPC 하나 = 몸 하나 | **Core MINOR**: 액세서리 ≈ 6(톱니 · 잎 날개 · 버섯 갓 · 헬멧 · 숫자 화면 · 이끼 등딱지?) + 버섯 리그 1(또는 갓 액세서리). 도·레·미·포리·소리는 **NPC 항목을 나누면 데이터로 됨**(크기 차이는 포기 또는 `appearance.scale` 선택 필드 = Core) → Q-P5-8 |
| B.8 | **월드 모자 · 탱글이 꾸미기** | GAME_DESIGN §7.6(`:618-646`) | W1 모자 = `visual.kind: procedural` + `core.mesh.hat_leaf`. `hat_gear`·`hat_mushroom`·`hat_bubble`·`acc_tangly` 키 없음. `core.cos_acc_tangly`는 Core 카탈로그(P6 — Q-P4-10) 항목이고 검증기는 `core.*` 보상 항목을 카탈로그와 대조하지 않는다(`module_validator.gd:597`) → 지급 기록만 남고 모양 없음 | 모자 3: Core 키(Core MINOR) 또는 `visual.kind: scene`(모듈 씬 — 데이터, `module_validator.gd:839-845`) → Q-P5-15. 탱글이: P6 카탈로그(지급 기록만 — D-076 레벨 보상과 같은 방식) → Q-P5-14 |
| B.9 | **엔딩(OD-26)** | GAME_DESIGN §2.4·§7.1 `:546` "엔딩 = W4 s12 성공 = W4 `completion.cutscene`" | 데이터 자리는 있음: `completion.cutscene` 파싱(`world_definition.gd:34,150`) · 컷신 맥락 trigger에 `world_complete` 정의(`cutscene_context.gd:5`) · 컷신 훅·대체 카드(ARCHITECTURE §5.12.4). **그러나 월드 완료 컷신을 트는 호출자가 없다** — 컷신을 트는 곳은 허브 첫 진입(`world_hub_controller.gd:1141`)과 다시 보기(`game_manager.gd:216-230`)뿐. UI_UX_SPEC §2.1 #20이 "월드 완료" 컷신을 **P6**로 둠(`UI_UX_SPEC.md:170`), ARCHITECTURE §13 P6 행 "나머지 컷신". **엔딩 흐름(보상 화면 → 엔딩 → "다음 섬으로!" → 돌아갈 곳) 화면 명세·와이어프레임 없음**(UI_UX_SPEC·WF-01~14에 "엔딩" 0건) | 트리거·흐름 = **Core**(presentation/app 흐름 — P5 MINOR로 당기거나 P6). 엔딩 연출 내용 = **모듈**(W4 `scripts/ending_cutscene.gd` CutsceneHook + `cutscene.ending.<n>` 자막 키 + 허브 씬 마커). s12 성공 ⇒ W4 모든 스테이지 성공(스테이지가 앞 스테이지 성공으로 차례로 열림 — GAME_DESIGN §7.1)이라 `completion.cutscene` = 엔딩이 맞다 → Q-P5-3 |
| B.10 | **"노바와 함께 풀기" · 힌트 2·3단계 표시** | OD-26(D-093) · Q-GD-08 · UI_UX_SPEC §6.10(`:864-868`) | 힌트 카드는 **1단계 칸 강조(`highlight_cells`)만** 그린다(`coding_editor_screen.gd:677-697`). `highlight_blocks`(팔레트 빛남)·`reveal_solution_prefix`(흐린 유령 블록)는 파싱만(`hint_definition.gd:11-12`) — **W1 12 스테이지가 이미 이 값을 갖고 있는데 안 그려진다**(`modules/adventure_island/stages/*.json` 12/12). 실패 패널의 "같은 실패 2·3회" 단계(`failure_panel.gd:5-6,116-123`)는 같은 코드·같은 칸 기준이라 "아무 실패 3번 → NPC가 함께 풀자고 권함"과 다르다. 데이터 필드·화면 명세 없음 | **Core**(힌트 UI — ARCHITECTURE §13 P6 "힌트 UI"와 겹침) + 새 선택 필드(예: 스테이지 `presentation의 assist 필드(제안) {after_failures, npc_id}` — 추측 이름) → Q-P5-4 |
| B.11 | 월드별 아이템 이름(W3 "반딧불 열매" · W4 "별 조각") | 실패·감지·목표 문장은 아이템 인수를 `core.mechanic.<id>.name`으로 바꾼다(UI_UX_SPEC `:1182`) · EntityPlacement에 이름 필드 없음(DATA_MODEL §7.4) | 화면에는 "보석"으로 나온다(목표 칩은 `label_key`로 덮을 수 있음 — DATA_MODEL §7.5) | 데이터 쪽: 이야기 낱말을 Core 이름에 맞춤(권장) / Core MINOR: theme별 이름 덮어쓰기 → Q-P5-9 |
| B.12 | **안개 `fog_radius`** | DATA_MODEL §7.12(`:1088` "표현 전용") · Q-W3-01 "채택 권장" · W4 s08 | 스키마·검증만(`stage_rules.gd:888-890`, `stage_definition.gd:147`), presentation 참조 **0** | **Core MINOR**(BoardView/오버레이) — 쓰지 않으면 0 → Q-P5-16 |
| B.13 | **JSON Schema 내보내기**(OD-27 c) | MODULE_SYSTEM §13.1(`validate_modules.gd -- --export-schema <dir>` → `docs/module-system/schema/*.schema.json`, draft 2020-12, 손으로 고치지 않음) · REQ-MOD-047 | 없음 — CLI 옵션 목록에 없음(`validate_modules.gd:8`). 검증 규칙이 표가 아니라 GDScript 읽기 코드라 "같은 규칙 표에서 생성"할 표가 없다(추측) | `tools/module_validator/**` + `docs/module-system/schema/**`(모듈 PR 아님 — tools PR). 크기 M |
| B.14 | 월드맵 4섬 · 월드 전환 | WF-03 · MODULE_SYSTEM §10.2 전제 "섬 개수에 고정되지 않음" | 등록 월드만 그림 · Compact 한 쪽 4섬(`world_map_screen.gd:42`) · `map_anchor` island_1~8(`presets.json`) · 월드 범위 로드·해제(P4 SceneManager). D-090·D-091에서 이름표 넘침 결함이 창 모드에서 늦게 나왔다 | **데이터만**(`map.order` 2·3·4, `map_anchor` island_2~4) — 시험·측정은 필요(4섬 · en · xx) |
| B.15 | **판정 도구 G-1 · G-3** | MODULE_SYSTEM §10.3 · TEST_PLAN `:215` · ARCH `:3248` | `tools/ci/check_core_untouched.sh` **없음** · 리허설 스크립트(`PLUG_REHEARSAL` 표식) **없음** · `tests/fixtures/modules/rehearsal/sky_garden/` **없음**(예제 원본은 `docs/module-system/examples/sky_garden/`에 있음) | tools/tests PR — **첫 콘텐츠 PR보다 먼저**(콘텐츠 PR마다 G-1을 돌려야 하므로). CI 연결은 P5-PA |
| B.16 | **시험 묶음이 진짜 W2를 견디는가** | MODULE_SYSTEM §10.2 C-6·C-7 "새 스테이지는 저절로 포함 · 기존 테스트 결과 동일" | ① `tests/support/p4_world_fixture.gd:111-117` `real_sources()` = `res://modules` + `tests/fixtures/modules/p4_w2`(module_id **`robo_factory`**). 진짜 `modules/robo_factory`가 들어오는 순간 builtin끼리 ID가 겹쳐 **둘 다 격리**(`module_service.gd:221`). 견본 경로를 쓰는 파일 **18개**(시험 16 · 도구 2 — `p4_shell.gd:14`, `auto_playcheck/p4_plans.gd`, `run_p4_flow.sh` 등) ② `adventure_island` 문자열을 쓰는 시험 65개 · `res://modules` 루트를 쓰는 시험 30개 — 섬 수·월드 순서·화면 순회 상태 수가 바뀐다(추측 — 어느 것이 깨질지는 리허설로만 안다) ③ `tests/module/content_rules.json` = W1 행만, `release_worlds` = W1만(`:5-6`); CT-T08 "표의 module_id ⊆ 열거한 모듈"(`TEST_PLAN.md:609`) → 모듈보다 먼저 행을 넣으면 실패, 뒤에 넣으면 그 사이 CT-T01~T07이 W2~W4를 안 본다 | **tests PR(Core 쪽)이 먼저** — 콘텐츠 PR이 tests/를 고치면 G-1 FAIL. 권장: 단계 1에 견본 ID를 바꾸고(`sample_w2` 등) 가짜 W2~W4로 **미리 리허설**해서 깨지는 시험을 고친다 → Q-P5-11·12 |
| B.17 | 콘텐츠 제작 도구 | `PHASE4_NOTES_C.md` §2·§3 | `run_reference_solutions.gd`(`--stages`로 일반화 가능, 기본값 W1 `:13`) · `compare_baseline.py`(기준선 = W1 `verify.json`) · `make_w1_icons.gd`(W1 고정 `:11`) · `check_module_texts.py`(일반) · 스케치 → 스테이지 JSON 변환기 없음(추측) · W1 par 탐색은 **L1 순서 프로그램 전용 다익스트라**(`adventure_island.md` §5.1 "par 최적성") — 반복·조건·함수 프로그램에는 못 씀 | tools PR(일반화) — 크기 M. par 최적성은 W2~W4에서 "경계 있는 열거 + 시험한 것만 주장"(위험 D-2) |
| B.18 | Core 버전 | ARCHITECTURE §12(`:3194-3197` MINOR = 하위 호환 기능) | `CORE_VERSION := "0.1.0"`(`core_info.gd:6`) · asset_keys에 `since_core` 없음 | 0.2.0(`core_info.gd` + `project.godot` + CHANGELOG 같은 커밋 — PS-T05). W2~W4 manifest `minimum_core_version: 0.2.0` |
| B.19 | 소리 | GAME_DESIGN §10.3 · Q-P4-11 | `theme.music` null · 발소리 `core.sfx.foot_grass`만 | P6(소리 다듬기) — P5 범위 아님 |

### B.20 Core MINOR 후보 묶음 (권장 = ●, 선택 = ○, 미룸 = ✕)

| | 항목 | 크기 | 비고 |
|---|---|---|---|
| ● | 허브 아트 생성기 ≈ 30 + 예산 행 + 자산 키(B.2) | **L**(P4-W 14개의 2~3배) | 임계 경로 |
| ● | NPC 액세서리 ≈ 6 + 버섯 리그(B.7) · 월드 모자 3(B.8) | M | |
| ● | 시험 묶음 준비(견본 ID 분리 · 가짜 W2~W4 리허설로 깨지는 시험 고치기)(B.16) | M | 콘텐츠 PR 전제 |
| ● | G-1 `check_core_untouched.sh` · G-3 리허설 도구 · `rehearsal/sky_garden` 견본(B.15) | S~M | 콘텐츠 PR 전제 |
| ● | 콘텐츠 도구 일반화(B.17) | M | 콘텐츠 작업자 첫날이 기댐 |
| ● | JSON Schema 내보내기(B.13) | M | OD-27 c 결정 |
| ● | 버전 0.2.0 · CHANGELOG(B.18) | S | 묶음 끝 |
| ●/○ | 엔딩 트리거·흐름(B.9) + 화면 명세 | M | Q-P5-3 |
| ●/○ | 힌트 2·3단계 표시(B.10) — W1 결함 성격 | M | Q-P5-4 |
| ○ | "함께 풀기" 필드 + 화면(B.10) | S~M | Q-P5-4 |
| ○ | `state_props.hidden_when`(B.3) | S | Q-P5-6 — 안 하면 모듈 훅 스크립트 |
| ○ | `fog_radius` 그리기(B.12) | S~M | Q-P5-16 |
| ○ | `tile_style` 무늬 3종(B.6) | M | Q-P5-16 |
| ○ | 월드별 아이템 이름(B.11) | S | Q-P5-9 — 권장은 데이터 쪽 |
| ✕ | 새 감지·새 목표(B.1) · 허브 물리(B.4) · 바람방울(B.5) · 소리(B.19) | — | 재설계 또는 P6 |

---

## C. 작업 분해 제안

### C.1 원칙 (Phase 4에서 배운 것)

1. **Core MINOR를 먼저, 따로 병합하고 동결한다**: 단계 1 Core PR들 → 통합 수정 → 버전 0.2.0 → **동결 표지**(예: 태그 `core-0.2.0` — 추측 이름) → 그 뒤 콘텐츠 PR은 `modules/<new_id>/**`만(G-1). 동결 뒤 Core 결함은 **Core PATCH PR로 정직하게**(0.2.x) 보고한다 — "콘텐츠에 필요해서 Core를 고쳤다"는 기록이 된다(R-α 대상).
2. **콘텐츠 작업은 단계 1과 동시에 시작한다**(파일이 안 겹침): 첫날 스케치 → 스테이지 JSON → 제품 HeadlessRunner 재대조(P4-C 30/30 방식). 허브 `props`가 새 키를 부르는 부분만 Core 병합을 기다린다.
3. **병합마다 main CI**(D-083 "main 녹색") — 콘텐츠 PR도 G-1 + 전체 CI.
4. **UI 병렬 뒤 통합 수정 작업자**(P4-I1 — 화면이 처음 붙자 시험 13개 어긋남, `PHASE4_REPORT.md` §5) → 단계 1 끝에 P5-I0(동결 전).
5. **화면 시험은 그려진 값 · 목적지 · 키보드 길을 본다**(R-β: 일부러 넣은 고장 34개 중 26개 생존 — 모델 값·노드 존재만 봤다). 엔딩·힌트 2·3단계·함께 풀기·4섬 월드맵에 그대로.
6. **창 모드·xx 의사 로캘은 일찍**(D-090 — headless만 통과하다 게이트 직전 창 모드에서 넘침). 4섬 월드맵 · 12×3/12×12 보드 · 함수 블록 Compact.
7. **같은 단계에서 같은 파일 두 작업자 금지**(공유 파일 소유자 표 C.3). `modules/*/scripts/**`는 Queen 승인(P4 방식).

### C.2 단계 · 작업자 · 범위 · 소유

| 단계 | 작업자 | 범위 | 소유(glob) | 크기 |
|---|---|---|---|---|
| 0 | Queen + **P5-S 계약** | Q-P5 결정 반영 · 계약 목록(C.5) — 새 자산 키 이름·모양 번호·예산 범주 목록, 새 선택 필드 스텁(채택분), 엔딩·힌트·함께 풀기 화면 명세 줄, G-1·G-1′·G-3 문구, 견본 ID 바꾸기 규칙, `content_rules` 행 정책 → Queen diff 검토 뒤 병합 | 정본 `docs/{architecture,module-system,game-design,quality}/**`(변경 이력 줄 포함) · 스텁 `core/domain/module/**`·`core/domain/stage/stage_definition.gd`(접근자만) | S~M |
| 1 | **P5-WA 아트 ①(공장 + 등록)** | W2 허브 생성기 ≈ 10 · `ProceduralAssetLibrary` 등록·`SIZED` · 자산 키 전부(WB 몫 포함 — 요청으로) · 예산 행 · 미리보기 캡처 | `presentation/procedural/lowpoly_factory.gd`(새) · `presentation/procedural/procedural_asset_library.gd` · `core/data/assets/asset_keys.json` · `tests/performance/budgets.json` · `tests/unit/presentation/explore_props/**`(새 파일만) | L |
| 1 | **P5-WB 아트 ②(숲 · 우주 · 인물)** | W3·W4 허브 생성기 ≈ 20 · NPC 액세서리 ≈ 6 + 버섯 리그 · 월드 모자 3 · fx(반딧불·별 — 필요 시) | `presentation/procedural/lowpoly_{forest,space}.gd`(새) · `npc_parts.gd` · `lowpoly_cosmetics.gd` · `procedural_fx.gd` · `presentation/characters/procedural_npc_rig.gd` | L |
| 1 | **P5-P 퍼즐 표현**(채택분) | `fog_radius` 그리기 · `tile_style` 무늬(타일·허브 섬 바닥) · (채택 시) 월드별 아이템 이름 | `presentation/puzzle/**` · `presentation/procedural/{lowpoly_puzzle,lowpoly_terrain,lowpoly_palette}.gd` · `presentation/hud/{board_overlay,overlay_marks}.gd` | M |
| 1 | **P5-E1 엔딩 흐름**(Q-P5-3 채택 시) | 월드 완료 → 보상 화면 → `completion.cutscene`(trigger `world_complete`) → 끝 화면/"다음 섬으로!" → 목적지 · (채택 시) `hidden_when` 소비 · Core 문장 | `core/application/game/game_manager.gd` · `presentation/menus/reward/**` · `presentation/explore/world_hub_controller.gd` · `presentation/hook_host/**` · `presentation/app/{scene_manager.gd,composition/**}` · `presentation/ui/ui_manager.gd` · `localization/{ko,en}/{reward,explore}.json`(+ 새 `ending.json`) | M |
| 1 | **P5-E2 힌트·함께 풀기**(Q-P5-4 채택 시) | 힌트 2단계 팔레트 빛남 · 3단계 유령 블록(누르면 탭 추가 연산) · 3번 실패 → NPC "함께 풀기" 권함 | `presentation/editor/**` · `presentation/hud/{hint_card,failure_panel}.gd` · `localization/{ko,en}/{puzzle,editor}.json` | M |
| 1 | **P5-V 검증기·스키마** | 새 선택 필드 파싱·검증(채택분) · `--export-schema` + 생성물 · `validate_set` 4모듈 | `core/application/module/**` · `core/domain/module/**` · `core/domain/stage/**` · `tools/module_validator/**` · `docs/module-system/schema/**` · `localization/{ko,en}/module.json` | M |
| 1 | **P5-T 시험 준비·판정 도구·콘텐츠 도구** | 견본 `p4_w2` ID 분리 · **가짜 W2~W4로 리허설**(같은 ID·해금 사슬·스테이지 수의 빈 모듈) → 깨지는 시험 고치기 · `check_core_untouched.sh`(G-1, G-1′) · 리허설 도구(G-3) · `rehearsal/sky_garden`(MT-163 바이트 같음) · 콘텐츠 도구 일반화(스케치 → JSON · 기준선 대조 · 아이콘 생성 · 경계 있는 par·개념 필수성 탐색) | `tests/support/**` · `tests/fixtures/modules/**` · `tools/ci/{check_core_untouched.sh,plug_rehearsal*}` · `tools/development/content/**` · 리허설로 드러난 시험 파일(목록을 Queen에게 먼저) | M~L |
| 1~2 | **P5-C2 · P5-C3 · P5-C4 콘텐츠**(단계 1 첫날 시작) | 첫날 엔진 재대조 → 완전 명세(보드·높이·엔티티·목표·팔레트·par·`max_blocks`·힌트 3·`reveal`·실패 예시 해답·`execution_limits`·카메라) · 재설계(A.2~A.4 "새로 찾은 것") · world.json(NPC·미션·학습 목표·업적·모자·보상·해금·map) · 허브 씬 마커 + `props` · 로캘 ko·en · 2D 그림 · (C4) 엔딩 컷신 훅 · (채택 시) 허브 훅 | 각자 `modules/robo_factory/**` · `modules/mystery_forest/**` · `modules/space_adventure/**`. **정본 문서는 짝 PR**(각자 `docs/game-design/worlds/<id>.md`) · 시뮬레이터 새 파일(`sim/w2_stages.py`·`w3_`·`w4_` — 추측 이름) | 각 L(C4가 가장 큼) |
| 1.5 | **P5-I0 통합 수정**(동결 전) | 단계 1 병합 뒤 headless + 창 + xx 전체 → 어긋남 고치기 → 0.2.0 · CHANGELOG · 동결 표지 | 단계 1 소유 전부(이 단계 단독) · `core/domain/common/core_info.gd` · `project.godot` · `CHANGELOG.md`(Queen 소유 — Queen이 직접 또는 위임) | M |
| 2 | P5-C2·C3·C4 **모듈 PR** | 동결 main 위에서 `modules/<id>/**`만 · G-1 PASS · 전체 CI. 병합 순서 = 해금 순서(W2 → W3 → W4 — 해금 조건이 앞 월드 스테이지를 가리킴, 없어도 "충족 간주"라 순서가 필수는 아님 — MODULE_SYSTEM §5.5) | 위와 같음 | — |
| 3 | **P5-I 원형 재실행·4월드 시험** | P4 변형의 원형(MT-002·006·007·150 실제 4모듈 · RW-T16·IT-SM-08·IT-MR-02·03·LK-T04 진짜 W2 · SCN-04 "W2 열림" · CT-T07·T08) · `content_rules.json` W2~W4 행 · UX-A08·A10을 4월드로(`test_puzzle_board_fit.gd:50,261`이 W1만 봄) · W2~W4 끝까지 시나리오(headless + 창) · G-3 리허설 실행 · 독립성 4구성 | `tests/**`(모듈 견본 제외) | L |
| 3 | **P5-D 자동 대리 점검** | AUTO 플레이 대본 W2~W4(`auto_playcheck/p4_plans.gd`는 W1 고정 `:16-17`) · 화면 순회(4섬 · 엔딩 · 힌트) · 고장 시험 | `tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · `presentation/app/debug/ui_tour.gd` | M |
| 4 | **P5-M 조립·시연·측정** | BENCH-05 월드마다(4 + `sky_garden`) · `module_discover_ms` ≤ 300 ms(4모듈 — PERFORMANCE_PLAN `:680`) · BENCH-03 월드맵 · C6·CI-W1 시간 실측 · 시연 그림(세 월드 첫 진입 · 허브 변화 · W4 엔딩) · Windows 측정 zip 갱신 | `docs/release/perf/**` · `tools/performance/**` · 증거 폴더 | M |
| 5 | **반박 검토 R-α · R-β** | R-α: Core diff 정직성(G-1 우회 — 콘텐츠 PR에 presentation 끼워 넣기 · 동결 뒤 몰래 바뀐 Core · tests로 숨긴 동작 변경) · 기준 해답·par·개념 필수성 주장 반례 찾기 · 새 훅 스크립트 보안(D-008 ①~⑤) · 독립성. R-β: 4섬 월드맵 · 12×3·12×12 Compact · 함수·변수 실제 콘텐츠 UI · 엔딩·힌트 흐름(그려진 값·목적지·키보드) · 일부러 넣은 고장 · 독자 IP(B·D-8) · 문구 톤 | 읽기 전용 | — |
| 6 | 수정 라운드 + 정본 동기화 | Core 결함 → Core PATCH PR · 콘텐츠 결함 → 모듈 PR(G-1′) · 정본 반영 · 타임아웃 = 실측 × 5(P5-PA) | 지적별 배정 | — |
| 7 | Queen + 사용자 | 게이트(P5-PA 판정표) → PHASE5_REPORT | — | — |

- **작업자 수**: 구현 15(S · WA · WB · P · E1 · E2 · V · T · C2 · C3 · C4 · I0 · I · D · M — Q-P5-3·4·16을 모두 미루면 P·E1·E2가 빠져 12) + 반박 검토 2. 동시 최대 = 단계 1의 9명(WA · WB · P · E1 · E2 · V · T + C2·C3·C4 초안) → 사용량에 따라 **1a**(T · V · WA · C4 · E1)와 **1b**(WB · P · E2 · C2 · C3)로 나눈다(P4 2a/2b 방식).
- 합칠 수 있는 것: P5-P를 P5-WA에 · P5-E2를 P5-E1에(그러면 `presentation/editor/**`와 `presentation/menus/reward/**`가 한 사람) · P5-D를 P5-I에.

### C.3 공유 파일 소유자 (단계마다 한 명)

| 파일 | 0 | 1 | 1.5 | 2 | 3 | 6 |
|---|---|---|---|---|---|---|
| `core/data/assets/asset_keys.json` | S(키 이름만) | WA(WB·P·E는 요청) | I0 | 동결 | 동결 | 배정 |
| `presentation/procedural/procedural_asset_library.gd` · `tests/performance/budgets.json` | — | WA | I0 | 동결 | — | 배정 |
| `presentation/procedural/{npc_parts,lowpoly_cosmetics,procedural_fx}.gd` | — | WB | I0 | 동결 | — | 배정 |
| `presentation/procedural/{lowpoly_puzzle,lowpoly_terrain,lowpoly_palette}.gd` | — | P | I0 | 동결 | — | 배정 |
| `presentation/app/composition/composition_root.gd` | — | E1(다른 사람은 요청) | I0 | 동결 | — | 배정 |
| `presentation/explore/world_hub_controller.gd` · `presentation/hook_host/**` | — | E1 | I0 | 동결 | — | 배정 |
| `presentation/editor/**` · `presentation/hud/{hint_card,failure_panel}.gd` | — | E2 | I0 | 동결 | — | 배정 |
| `core/application/module/**` · `core/domain/module/**` · `core/domain/stage/**` · `tools/module_validator/**` | S(스텁) | V | I0 | 동결 | — | 배정 |
| `localization/{ko,en}/*.json`(Core 문장 — 파일 단위) | — | reward·explore·ending = E1 · puzzle·editor = E2 · module = V | I0 | 동결 | — | 배정 |
| `tests/support/**` · `tests/fixtures/modules/**` | — | T | I0 | — | I | 배정 |
| `tests/module/{content_rules.json,test_content_rules.gd}` | S(행 정책) | T(구조만) | — | — | I(W2~W4 행) | 배정 |
| `tools/development/content/**` · `tools/ci/{check_core_untouched.sh,plug_rehearsal*}` | — | T | I0 | — | I | 배정 |
| `tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · `presentation/app/debug/ui_tour.gd` | — | — | — | — | D | 배정 |
| `modules/robo_factory/**` · `modules/mystery_forest/**` · `modules/space_adventure/**` | — | C2 · C3 · C4(브랜치 — 병합은 단계 2) | — | C2 · C3 · C4 | 요청만(I는 고치지 않음) | 배정(G-1′) |
| `modules/*/scripts/**` | — | C3·C4 초안(Queen 승인) | — | Queen 승인 뒤 병합 | — | 배정 |
| `docs/game-design/worlds/{robo_factory,mystery_forest,space_adventure}.md` | — | C2 · C3 · C4 | — | 각자 짝 PR | — | FD |
| `docs/game-design/worlds/sim/{boko_sim,sketches,gen_worlds,world_texts,search}.py`(공유) | — | **C4 한 명**(규칙을 바꾸면 Queen 결정 — 정본 = CODING_ENGINE §8) | — | C4 | — | FD |
| `core/domain/common/core_info.gd` · `project.godot` · `CHANGELOG.md` | — | — | I0(Queen 승인) | 동결 | — | Queen |
| 정본 `docs/{architecture,module-system,game-design,quality}/**` | S | 메모로 요청 | — | — | — | FD |

- `adventure_island`·`robo_factory` 등 module_id 문자열은 `core/**`·`presentation/**`에 쓰지 않는다(R-8 — LC-T08). 월드 전용 배치·연출은 모듈 데이터·모듈 스크립트·tools·tests에만.

### C.4 의존 순서 · 임계 경로

```text
S(계약·자산 키 이름) ─┬─ WA·WB 아트(L) ──────────────┐
                      ├─ P · E1 · E2 · V ─────────────┤
                      ├─ T(견본 분리·가짜 리허설·G-1/G-3·도구) ─┤
                      │                                ▼
                      │                          I0 통합 수정 → 0.2.0 동결
                      └─ C2·C3·C4 초안(첫날 엔진 재대조 — 단계 1과 동시) ─┐   │
                                                                     ▼   ▼
                                              단계 2 모듈 PR: W2 → W3 → W4(G-1 + CI)
                                                                     ▼
                                              I(원형 재실행·4월드 시험·리허설) · D(자동 대본)
                                                                     ▼
                                              M(측정·시연) → R-α·R-β → 수정 → 게이트
```

- **임계 경로(추정)**: `S → WA·WB 허브 생성기(L) → I0 → 동결 → C4 모듈 PR(마지막 · 미점검 8 + 함수·변수 첫 실제 콘텐츠 + 엔딩) → I → M → R → 수정 → 게이트`. 둘째 줄: `S → T(견본 분리 + 가짜 리허설 + G-1 도구) → 첫 콘텐츠 PR`. C4의 설계(8 스테이지 + s08·s11 재설계 + 개념 필수성 탐색)가 아트보다 길어질 수 있다(추측) — C4를 단계 1 **첫날** 띄우고 엔딩 훅은 E1 계약(단계 0)만 보고 먼저 쓴다.
- 콘텐츠 PR이 새 자산 키를 부르는 `props`·`accessory`·모자 줄만 동결을 기다린다. 그 전에는 키 없는 자리 씬(마커만)으로 브랜치에서 엔진 재대조·문장·스테이지를 끝낸다.

### C.5 단계 0 계약 목록 (ARCHITECTURE §13.1 "Phase 착수 계약")

1. **새 Core 자산 키 목록**(이름 · 모양 번호 · 크기 인수 · 예산 범주 · `collide` 기본) — 콘텐츠 작업자가 world.json에 쓰고 아트 작업자가 만든다. 키가 바뀌면 둘 다 바뀌므로 먼저 고정.
2. 채택한 **새 선택 필드 스텁**(예: `hub.state_props[].hidden_when` · 스테이지 `presentation의 assist 필드(제안)` · `npcs[].appearance.scale`) — DATA_MODEL 표 + `from_dict`/접근자 + 검증 코드 이름. 스키마 버전 불변(M-1 — 선택 필드), 모르는 키 거부 규칙 때문에 `minimum_core_version` 0.2.0.
3. **엔딩 흐름 계약**: 누가 트는가(GameManager 흐름 T? 보상 화면 닫힘 뒤) · 경로 인수 · 건너뛰기 · 대체 카드 · 끝난 뒤 목적지 · 다시 보기(월드맵 🎬) — UI_UX_SPEC 새 절 + WF-09 보충.
4. **힌트 2·3단계 · 함께 풀기 계약**: 유령 블록 누름 = 탭 추가와 같은 연산(UI_UX_SPEC §6.10) · 실패 횟수 세는 곳(StageSession? — 시도 기록은 `AttemptFacts`) · 정답 공개 아님.
5. **G-1 · G-1′ · G-3**: G-1 = 모듈 **추가** PR(`base...head` ⊆ `modules/<new>/`, base에 없던 모듈) · **G-1′(새)** = 모듈 **수정** PR(⊆ `modules/<기존 id>/`, Core 0) — 지금 정본에는 수정 PR 규칙이 없다(G-1은 "추가만", `MODULE_SYSTEM.md:1506`) · G-3 리허설 표식 줄 그대로.
6. **동결 규칙**: 동결 뒤 `core/ presentation/ localization/ assets/ addons/ project.godot` = 0줄이 목표, 바뀌면 Core PATCH로 보고. `tests/ tools/ docs/`는 검증 확장으로 허용하되 보고서에 전부 나열(Q-P5-2).
7. **견본 ID 바꾸기**(`p4_w2` → 겹치지 않는 ID)와 원형 재실행 시점(단계 3).
8. **`content_rules.json` W2~W4 행 정책**(Q-P5-12).

---

## D. 위험

| # | 위험 | 근거 | 완화 |
|---|---|---|---|
| D-1 | **콘텐츠 ↔ 엔진 불일치** — 기준선은 Phase 0 Python(11-28 규칙)이다. W1은 30/30 맞았지만 W2~W4는 컨베이어 연쇄·`conveyor_loop` · `sense_blocked` = `tick + 1` · `repeat_forever` 안 목표 확인 · 함수·변수·연료처럼 규칙이 더 얽혀 있다 | `PHASE4_NOTES_C.md` §2 · DATA_MODEL §7.5 끝 문단 | 각 콘텐츠 작업자 첫날 제품 HeadlessRunner 재대조(스케치 의도 해답 24 + W4 새 해답). 어긋나면 Queen이 가름(정본 = CODING_ENGINE §8) |
| D-2 | **미점검 스케치 · 이미 보이는 설계 결함** — W4 8/12 미점검 · W3 s05·s07 개념 강제 실패 · W4 s08 강제 불가 · s11 감지 없음 · "딱 3개" · W2 s09 난이도 ① 위반(2.33배) · CT-T01 5×5 최소에 걸리는 3줄 보드 14개 · W3 s05·s06 QD-7 예외 · par 최적성은 W1의 L1 다익스트라를 못 씀 | A.2~A.4 · `GAME_DESIGN.md:496` · `TEST_PLAN.md:602` · `sketches.py:354-358`(L1 탐색도 `max_steps=9`·상태 40만 상한) | 재설계는 데이터 쪽(`block_limits`·보드·문구) · CT-T01 규칙(5×5)을 정본에서 고칠지 보드를 늘릴지 Q-P5-10 · REQ-WORLD-016은 "개념마다 1개 이상"이므로 강제 실패 스테이지는 "학습 목표 스테이지"로 남길 수 있음 · par는 "경계 있는 열거로 더 짧은 풀이 없음(시험한 범위)"만 주장 · R-α가 반례 찾기 |
| D-3 | **"Core diff = 0" 유혹** — 콘텐츠 중 12×12 보드 맞춤·NPC 모양·허브 충돌·문장 하나 때문에 presentation을 살짝 고치고 싶어진다. 콘텐츠 PR이 tests/ 한 줄만 고쳐도 G-1 FAIL | `MODULE_SYSTEM.md:1481,1506` · B.16 | 단계 1 가짜 리허설로 미리 드러내기 · 동결 + Core PATCH 길을 문서로 · 콘텐츠 PR마다 G-1 · R-α 전담 |
| D-4 | **시험 결합** — 견본 `robo_factory` ID 겹침(18 파일) · W1 이름을 쓰는 시험 65 · `res://modules` 루트 시험 30이 섬 수 변화에 깨질 수 있음 · `content_rules` 순서 | B.16 | P5-T가 단계 1에 분리·리허설 · 원형 재실행은 단계 3 |
| D-5 | **성능** — 허브 4개 각 ≈ 소품 28+(W1 기준) · 첫 진입 메시 생성 끊김(U-AR-26 약 240 ms) · 반투명(W3 안개 · W4 거품 헬멧 α 0.35)의 Compatibility 그리기 비용 · 월드 전환 해제 · 4모듈 부팅 ≤ 300 ms · 12×12·10×10 보드 Compact 칸 29.1×23.5 px | PHASE4_PLAN 위험 "성능" · PERFORMANCE_PLAN `:566,680` · D-060 | 생성기 예산 시험 · BENCH-05 월드마다 · s12 보드 크기·카메라 프리셋(`top_down`·`wide`)을 설계 때 정함 · 기준 기기(Windows) 측정은 사람 몫(D-054~D-092 이어짐) |
| D-6 | **CI 시간** — C6 1,012.7 s · CI-W1 560.2 s가 월드 1개 기준(D-091). 스테이지 12 → 44(MT-120은 해답마다 2회 결정성) · 셸을 부팅하는 수백 시험이 4모듈을 검증 · UX-A08(W1만 12,096 방문) · UX-A10을 4월드로 늘리면 3.7배(추측) → C6 5,000 · CI-W1 2,900 한도(`ci_pipeline.py:29-32`)를 넘을 수 있음 | 증거 `run.json` | 단계 3·4 실측 → 월드별 표본 축소 여부는 P5-PA |
| D-7 | **문장 양** — ≈ 390키 × ko·en ≈ 780(추측) + 엔딩 자막 · 새 블록 카드 22 · 톤(D-035) · UX-R13(한 문장 ≤ 30자) · en 이름 리뷰(REQ-BRAND-013) · xx 넘침(D-090) | A.5 · `PHASE4_NOTES_C.md` §4(W1 147키) | `check_module_texts.py`를 작업 중에 · xx 창 모드 일찍 · 톤·en 이름은 사람 확인 대기 |
| D-8 | **독자 IP** — W4 셈 = "정육면체 머리 + 다리" 로봇이 격자 위에 선다(GAME_DESIGN §1.3이 피하라는 "상자 머리 로봇이 격자 위를 걷는 구성" `:78`) · W3 큰 버섯 광장·버섯 쌍둥이(무드보드 "섬 전경의 화산·버섯·성 배치" `:81`) · W2 작은 로봇 + 컨베이어 + 보석(R-β P4 메모 "작은 로봇 조합이 참고 서비스 어휘와 가까움") | GAME_DESIGN §1.3 · PHASE4_REPORT §5 | 단계 0에서 실루엣·소품 지시(셈 머리 둥글게 · 버섯은 소품 하나로 등) · R-β 점검 · MAN-BRAND-01 사람 확인 |
| D-9 | **새 훅 스크립트** — W4 엔딩 컷신(첫 "월드 완료" 컷신) · (선택 시) W3 허브 훅(`hub_presentation` 첫 실사용). GDScript엔 샌드박스가 없어 허용 문법 검사의 빈틈 = 실제 실행 | D-008 · PHASE4_PLAN 위험 "스크립트 훅 보안" · RA-01~03 | Queen 승인 · 로드 전 검사 · 내보낸 빌드에서 실제 실행 확인(RA-03 방식) · R-α 우회 시도 |
| D-10 | **P6 경계** — 엔딩 트리거·월드 완료 컷신(UI_UX_SPEC `:170` P6)·힌트 UI(ARCH P6)를 P5로 당기면 P5가 커지고, 안 당기면 P5 시연에 엔딩·함께 풀기가 없다 | B.9·B.10 | Q-P5-3·4 — 당기면 동결 전에(단계 1), 안 당기면 W4 데이터만 넣고 "미룸 목록"에 이름으로 |
| D-11 | **함수·변수 UI 첫 실제 콘텐츠** — 이름 고르기 · 함수 영역 · 변수 띠 · `block_limits` "×N" · 잠긴 시작 블록이 W4에서 처음 실제 퍼즐로 쓰임(P3는 견본) | A.4 · UI_UX_SPEC §5.10·§5.6 | UX-A08·A10·창 모드를 W4 스테이지로 · R-β |
| D-12 | **허브 기획의 범위 밖 요소** — 탈 수 있는 컨베이어 · 낮은 중력 · 실시간 칠판 · 바람방울 | B.4·B.5 | Q-P5-7 — 미룸을 보고서에 이름으로(원문 요구 아님) |

---

## E. Queen 결정 질문 · 사용자 결정

### E.1 Queen 결정 질문 (Q-P5-n)

| ID | 질문 | 권장안 | 근거 |
|---|---|---|---|
| Q-P5-1 | Core MINOR를 어떻게 묶나 | 단계 1 Core PR 여러 개(작업자마다) → P5-I0 통합 수정 → 0.2.0 한 번 → 동결 표지 → 콘텐츠 PR | OD-33 "Core MINOR(별도 PR) 뒤 데이터만의 모듈 PR" · ARCH `:3248` · P4 병합마다 main 녹색 |
| Q-P5-2 | "Core 디렉터리 diff = 0"의 판정 범위 | ① 콘텐츠 PR마다 G-1(추가) / G-1′(수정 — 새 규칙) ② 동결 뒤 `core/ presentation/ localization/ assets/ addons/ project.godot` 0줄 ③ `tests/ tools/ docs/`는 검증 확장으로 허용·전부 나열 ④ Core 결함은 Core PATCH로 보고(숨기지 않음) | G-1 정의가 "추가만"이라 리뷰 뒤 모듈 수정 PR을 판정할 규칙이 없다(`MODULE_SYSTEM.md:1506`) · C-3은 tests/·tools/도 Core 쪽으로 셈(`:1481`) |
| Q-P5-3 | 엔딩(월드 완료 컷신 트리거·흐름)을 P5로 당기나 | **당긴다**(최소 경로: 월드 완료 스테이지 보상 화면 뒤 `completion.cutscene` 1회 · 건너뛰기 · 대체 카드 재사용 · 끝나면 월드맵 · 🎬 다시 보기) | OD-26이 "Phase 5 전" 결정(D-093) · 데이터 자리·trigger 이름이 이미 있다(B.9) · 동결 전에만 Core를 고칠 수 있다 · 안 당기면 P5 시연·게이트에 엔딩이 없음 |
| Q-P5-4 | 힌트 2·3단계 표시와 "노바와 함께 풀기"를 P5로 | 힌트 2·3단계 = **당긴다**(W1 12 스테이지가 이미 데이터를 갖고 있는데 안 그려짐 — 결함 성격) · 함께 풀기 = 당기되 **범용 선택 필드**(스테이지가 켬, NPC id 인수 — s12만 켬) | UI_UX_SPEC §6.10 · `coding_editor_screen.gd:677-697` · OD-26 "힌트를 차례로 권함, 정답 공개 아님" |
| Q-P5-5 | 허브 아트 경로 | **Core 생성기**(W1 방식) + 수량 절약: 범용 키(나무·바위·섬·다리·구름·울타리·집)를 월드 팔레트로 다시 쓰고 **월드 상징 소품 월드당 6~10개**만 새로 | D-014 · 플랫 셰이딩·예산·충돌·밀도 품질 재사용(`PHASE4_NOTES_W.md` §2) · 모듈 기본 도형 씬은 가능하지만 겉모습 일관성이 떨어짐(추측) |
| Q-P5-6 | 허브 변화 "숨기기"(W2 m03 · W3 안개) | **`state_props.hidden_when` Core 선택 필드**(작음) — 모듈 스크립트를 늘리지 않는다 | B.3 · 스크립트는 보안 표면(D-9) · 다른 월드(5번째 이후)도 데이터로 쓸 수 있음 |
| Q-P5-7 | 허브 물리·특수 연출(탈 컨베이어 · 낮은 중력 · 실시간 칠판 · 바람방울) | **P5 범위 밖**: 컨베이어는 보이기만(애니메이션 — HubFacade `play_scene_animation` 또는 늘 도는 소품), 낮은 중력·칠판 = P6 또는 v1.1, 바람방울 = P6(OD-28) | B.4·B.5 · 원문 요구 아님(GAME_DESIGN 기획) |
| Q-P5-8 | 여러 몸 NPC(도·레·미 3 · 포리·소리 2) | NPC 항목을 나눔(`npc_do`·`npc_re`·`npc_mi` 등 — 미션을 주는 NPC는 대표 1) · 크기 차이는 몸 색으로 대신(scale 필드는 만들지 않음) | DATA_MODEL §8.3 · 데이터로 됨 · Core 변경 최소 |
| Q-P5-9 | 월드별 아이템 이름("반딧불 열매" · "별 조각") | **이야기 낱말을 Core 이름에 맞춤**(예: "반딧불 보석" — 목표 칩만 `label_key`로 덮음) · 정본 월드 문서 정정 | B.11 · 새 메커니즘 없이 화면 문장이 한 이름으로 |
| Q-P5-10 | 이미 보이는 설계 결함 처리 | W3 s05·s07 = `block_limits {interact: n}` · W4 s08 = "세 개째 다음 칸" `reach`로 문구 바꾸고 학습 목표 스테이지로(변수 필수성은 s05·s07이 맡음) · W4 s11 = 장치 감지 없이 다시 설계(별 조각·문·목표 조합) · W2 s09 = s08·s09 par 간격 조정 또는 해금 스테이지 재검토 · CT-T01 = **정본을 "짧은 변 ≥ 3"으로 고침**(14개 보드를 늘리는 것보다 설계 의도에 맞음) · W4 s12 = 10×10 이하 또는 `top_down` | A.2~A.4 · REQ-WORLD-016(개념마다 1개 이상) · D-060 |
| Q-P5-11 | 견본 `p4_w2/robo_factory` 충돌 | 단계 1에 견본 module_id를 바꾼다(겹치지 않게) → 원형(진짜 W2) 재실행은 단계 3 | B.16 — 안 하면 첫 콘텐츠 PR이 tests/를 고쳐야 해서 G-1 FAIL |
| Q-P5-12 | `content_rules.json` W2~W4 행 시점 | 단계 1에 행을 미리 넣고, CT-T01~T07은 "모듈이 있을 때만" 적용 · CT-T08의 "표 ⊆ 모듈"은 `--phase 5` 게이트에서만 엄격(그 전엔 경고) — TEST_PLAN 문구는 P5-PA | `TEST_PLAN.md:602-609` · 콘텐츠 PR 시점에 규칙이 W2~W4를 보게 |
| Q-P5-13 | 월드 정본 문서와 시뮬레이터 | 콘텐츠 작업자가 **짝 PR**(모듈 PR 먼저 → 문서 PR) · 공유 시뮬레이터 파일은 한 명(C4) · W2~W4도 W1처럼 "생성기 → 문서" 방식(`gen_worlds.py`가 월드 파일을 덮어쓰므로) | G-1 · `sim/README.md` |
| Q-P5-14 | `core.cos_acc_tangly`(엔딩 보상) | GAME_DESIGN대로 `core.` 유지 · P5는 지급 기록만, 모양은 P6 Core 카탈로그 | D-076(레벨 보상 꾸미기 = 지급 기록만) · Q-P4-10 |
| Q-P5-15 | 월드 모자 3종 겉모습 | Core 절차 키(`hat_gear`·`hat_mushroom`·`hat_bubble`) — W1 `hat_leaf`와 같은 길 | GAME_DESIGN §7.6 · P6 꾸미기 카탈로그와 같은 생성기 |
| Q-P5-16 | `fog_radius` · `tile_style` 그리기 | `fog_radius` = **넣음**(작음 · Q-W3-01 채택 권장 · 표현 전용) · `tile_style` = 타일 윗면 무늬만 최소(아트 예산 남으면), 아니면 P6 + 아트 리뷰 사람 몫 | B.6·B.12 |
| Q-P5-17 | 단계 1 동시 인원 | 1a(T · V · WA · C4 · E1) → 1b(WB · P · E2 · C2 · C3) — C4는 첫날 | 사용량 · 임계 경로 |

### E.2 사용자 결정이 필요한 것

- **OPEN_DECISIONS "Phase 5 전" 칸이 빈 항목: 없음** — OD-26·OD-27 둘 다 D-093으로 결정됨(`OPEN_DECISIONS.md:66-67`). W2~W4 스테이지 수(10·10·12)도 D-093에 다시 확인됨.
- 결정 칸이 빈 **다른** 항목 중 P5와 닿는 것: **OD-28**(꾸미기 23종 · 바람방울 32 — "Phase 6 전") — W2~W4 허브·보상 설계가 이 기본안을 전제로 한다(바람방울 자리 · 월드 모자). P5에선 묻지 않아도 되지만 P6 착수 때 필요. (참고: 표의 OD-03·05·06·07·23 결정 칸이 비어 있지만 BRIEF D-039·D-040에 결정이 있다 — 표 정리만 필요, 추측 아님: `OPEN_DECISIONS.md:43-47,63`과 BRIEF `:65-66` 대조.)
- **원문 축소가 될 수 있는 것(사용자에게 알리고 확인)**:
  1. **"새 월드 추가 시 Core 코드 변경 불필요"의 범위** — OD-33(D-039)이 승인한 것은 "새 장치·새 블록 = Core 업데이트". P5 Core MINOR 0.2.0에는 **새 아트 자산 키(≈ 40)·엔딩 흐름·힌트 UI·(선택) 새 선택 필드**가 들어간다. ADR-0006 `:49`는 "Core 자산 키"도 어휘로 보므로 같은 원칙의 연장이지만, 사용자에게 "P5 Core 업데이트에 무엇이 들어갔는지"를 이름으로 알리는 것이 좋다(축소는 아님 — 해석 확장, 보고 대상).
  2. **엔딩·함께 풀기를 P6로 미루는 경우**(Q-P5-3·4 권장 아님) — OD-26 결정 내용이 P5 결과물에서 안 보인다. 일정 문제라 축소는 아니지만 사용자가 P5 결과를 볼 때 기대와 다르다 → 미루면 이름 지정으로 알린다.
  3. **REQ-WORLD-015 (c) "연료를 계산해 목적지에 도착하라"**(Should) — W4 s06이 미점검이고 "계산이 꼭 필요하게 만들기 어렵다"(`space_adventure.md:192`). 대응 스테이지를 못 만들면 "대체 사유"(PRD 수용 기준)로 보고 — 사용자 확인.
  4. **허브 기획 요소 제외**(탈 컨베이어 · 낮은 중력 · 실시간 칠판) — 원문 요구가 아니라 GAME_DESIGN 기획이라 축소는 아니지만, 미룸 목록에 이름으로.
- 그대로 이어지는 사람 몫(D-052·D-073·D-092 방식): 어린이 확인은 OD-23으로 계속 불가 · W2~W4 en 이름(REQ-BRAND-013) · 문구 톤 · 독자 IP 대조(MAN-BRAND-01) · 아트 리뷰 · Windows 기준 기기 측정 → "사람 확인 대기"로.
