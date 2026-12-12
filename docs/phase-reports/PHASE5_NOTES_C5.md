# Phase 5 메모 — P5-C5 모듈 수정(G-1′) · 개념 필수성 탐색 넓히기 (단계 6 수정 라운드) (작업자 메모, 정본 아님)

- 작업자: P5-C5 · 기준 = main `8e18d65`(worktree 시작 커밋 확인) · **push 안 함** · 병합은 Queen.
- 지시: `PHASE5_STEP6_BRIEF.md` 0절·2절(P5-C5 1~5)·4절 · 근거 `PHASE5_REVIEW.md` RA-01(반례 표) · RA-02 · RB-09(모듈 문구) · R-α "시도했지만 찾지 못한 것"의 콘텐츠 줄 · 결정 BRIEF D-103 ①② · 앞선 콘텐츠 메모 `PHASE5_NOTES_C2.md`·`C3`·`C4`·`CQ` · 짝 문서 세 개 · 원칙 GAME_DESIGN 5.1절 원칙 4 · G-1′ = MODULE_SYSTEM 10.3절.
- 계획 ID 없음. 소유 밖(Core 경계 · 다른 `tests/**` · `tools/ci/**` · `docs/game-design/worlds/sim/**`)은 고치지 않았다 — 필요한 것은 12절 "요청".

## 0. 진행 표

| # | 일 | 상태 |
|---|---|---|
| 0 | 시작 확인(`8e18d65`) · 읽기 · 가지 둘 만듦 | 끝 |
| 1 | RA-01 반례 다섯 제품 엔진 재현 | 끝 — 3절(5/5 그대로 성공) |
| 2 | 탐색 도구 `concept_search.py`(+ 계획 실행기) · 자기 대조 | 끝 — 5절 |
| 3 | W4 s04·s08·s09·s10·s11 고침(가지 A) · 기준 해답 엔진 대조 · 검증기 FULL | 끝 — 4절 |
| 4 | RB-09 모듈 문구 · `minimum_core_version`(W2 0.2.1 · W4 0.2.2) | 끝 — 8·9절(W4 0.2.2 = F2 병합 뒤) |
| 5 | 전 스테이지(W2~W4 32) 계획 실행 — 시간 상한 · 범위 | 끝 — 7절(새로 찾은 곳 4.1절 — W3 s08 · W4 s02·s03·s06 고침 · W4 s12 Queen 결정) |
| 6 | 짝 문서 필수성 표 "확인 범위" 꼴 | 끝 — W2 5.5절(생성물 원본으로 — R-C5-2) · W3 5.3.1 · W4 5.2.1절 |
| 8 | Queen 결정 뒤(가지 A = main `8a2bee0` 병합 · CU 줄 `58179c0`) — 가지 B에 main 병합 · R-C5-1·2·3 · Q-C5-6 | 끝 — 14절 |
| 7 | 끝 CI(가지 B 위에 가지 A 병합한 임시 가지) | 끝 — 10절 끝 줄(run `20261212T061730Z-77b962b-gkce`) |

## 1. 반영표 (브리프 2절 P5-C5 1~5)

| # | 브리프 | 한 것 | 어디 |
|---|---|---|---|
| 1 | RA-01 W4 s04·s08·s09·s10·s11 개념 필수성 | 반례 다섯 제품 엔진으로 재현(3절) → 넓힌 탐색이 같은 스테이지에서 반례를 더 찾음(s11 5블록 · s04 9블록 · s09 11블록 ★★★ · s10 10블록·9블록) → 스테이지마다 막는 수단(block_limits · 팔레트 줄임 · `max_variables`)으로 고침. 보드·기준 해답·par·별 기준·학습 목표 그대로(기준 해답 16개 제품 엔진 expect 일치 · 검증기 FULL errors 0). 반례 전부 고친 판에서 `program_invalid` 또는 실패(제품 엔진) · 브리핑·힌트를 바뀐 팔레트에 맞춤 | 4절 · 가지 A `6392cda` |
| 2 | 탐색 넓히기(전 스테이지) | 반례 가족 넷을 문법으로 정의해 넣은 새 도구 `concept_search.py`(관찰 동치 전수 + 맨 위 넓히기 + 함수 가족 · 열린 고리 factored · 순서만) + 확인 목록 `concept_plan.json`(W2~W4 32 스테이지 44줄) · 실행기. 시간 상한을 줄마다 적고 끝나지 않은 것은 INCOMPLETE와 도달 크기 그대로. 새로 찾은 우회(W3 s08 · W4 s02·s03·s06)는 1과 같이 고침 · W4 s12(주장 없음)는 결정 요청 | 4.1·5·6·7절 · 가지 B · 가지 A `4e7a966` |
| 3 | RB-09 모듈 문구 | "←" 3곳 · W4 업적 반말 · s11 브리핑 ko·en · "별 조각" → "별보석"(Core 이름 보석과 맞춤 — 한 방식) · 오토 다리 · W2 obj_challenge · W2 en s03 | 8절 · 가지 A `6392cda` |
| 4 | `minimum_core_version` | W2 0.2.1 · **W4 0.2.2**(Queen "F2 병합" 알림 뒤 main `2ff1a83`을 가지 A에 병합 → 올림) · W3 0.2.0 그대로 · 검증기 `CORE_VERSION_*` 갈래 통과(Core 0.2.2 위 FULL PASS) | 9절 · 가지 A `73ce93a` · `6aba9ec`(main 병합) · `5e53626` |
| 5 | 짝 문서 필수성 표 = 확인 범위 꼴 | W2 · W3 · W4 짝 문서에 "확인 범위(문법 · 전수 크기 · 맨 위 문장 · 함수 가족 · 시간 상한 · 탐색 밖 블록)" 표 | 7절 · 가지 B |


## 2. 가지 (둘 다 `8e18d65`에서 — 커밋을 섞지 않음)

| 가지 | 담은 것 | 커밋 |
|---|---|---|
| **A `p5-c5-modules`** | `modules/**`만(+ main `2ff1a83` 병합) — W4 s02·s03·s04·s06·s08·s09·s10·s11 `palette` · W3 s08 `palette.input_limits` · W2·W4 로캘 · 세 manifest | `6392cda` RA-01 고침 + RB-09 문구 · `73ce93a` minimum_core_version(RA-02) · `4e7a966` 넓힌 탐색이 새로 찾은 곳 고침(W4 s02·s03·s06 · W3 s08) · `6aba9ec` main 병합(Core 0.2.2) · `5e53626` W4 0.2.2 |
| **B `p5-c5-tools`** | `tools/development/content/concept_search.py`·`run_concept_plan.py`·`concept_plan.json`(새) · 짝 문서 3 · 이 메모 | 끝 커밋은 최종 응답에 |

- G-1′(main 병합 뒤 — Queen 지시 꼴): main(`2ff1a83`) 위에 가지 A 끝(`5e53626`)을 시험 병합한 임시 커밋 → `check_core_untouched.sh --modify --merge` **PASS mode=modify changed=16 violations=0 modules_modified=mystery_forest,robo_factory,space_adventure** · 두 점(main..병합)의 `modules/` 밖 0 → 임시 가지 지움(병합 전에도 `73ce93a`·`4e7a966`을 main `8e18d65` 위에서 같은 꼴로 PASS — 10절). 가지 B는 `tests/module/content_rules.json`을 고치지 않았다(W2~W4 행 값 — 보드 크기·스테이지 수·도입 스테이지·해금 — 이 이번 고침과 무관).

## 3. RA-01 반례 재현 (R-α 표 그대로 — 고치기 전 `8e18d65`, 제품 엔진)

- 방법: R-α 재현 설명대로 다시 만듦(검토자 대본은 지워짐). 스테이지 사본(`reference_solutions`만 바꿈) → `run_reference_solutions.gd --stages res://build/scratch/c5/ra_stages/`.

| 스테이지 · 주장 개념 | 반례 | 제품 결과 |
|---|---|---|
| s04 함수 | `반복5{손; 앞으로}; 왼쪽; 반복4{손; 앞으로}; 왼쪽; 반복3{손; 앞으로}` | success · blocks 11 · commands 26 · ★2 · `interacted_nothing` ×6 |
| s08 세는 변수 + 비교 | f1 = `{앞으로; 손; 앞으로; 손}` + 부르기 ×5 | success · 10 · 20 · ★2 |
| s09 비교 | f1 = `{반복3{앞으로(크기); 손; 오른쪽}; 크기 ← 크기 × 2}` + 부르기 ×3 + 뒤로 | success · 13 · 40 · ★2 |
| s10 그리고 | `반복5{점프}; 손; 왼쪽; 반복3{점프}; 손; 왼쪽; 반복4{점프}` | success · 10 · 16 · ★2 |
| s11 또는·아니다 | `반복3{앞으로; 손}; 앞으로; 반복4{앞으로; 손}; 앞으로(2); 손; 앞으로` | success · 10 · 19 · ★2 |

- R-α가 말한 s08 "11블록 변형(f1 3번)"은 f1 = 손 넷이면 12블록이라 `max_blocks` 11 초과(program_invalid)였다 — 다른 꼴로 읽힌다(결론에는 영향 없음).

### 3.1 넓힌 탐색이 더 찾은 반례 (고치기 전 데이터 — 모두 제품 엔진 success)

| 스테이지 | 반례(개념 없이) | 블록 · 명령 · 별 | 가족 |
|---|---|---|---|
| s11 | `계속{반복4{손; 앞으로}; 앞으로}` | 5 · 20 · ★2 | 숫자 고정 반복 묶음 + 모든 칸 손(신호등 칸 4·9 = 5칸 간격, 계속 반복의 명령마다 목표 확인으로 도착 칸에서 끝) |
| s04 | `앞으로; 반복2{반복4{손; 앞으로}; 왼쪽}; 반복3{앞으로; 손}` | 9 · 25 · ★2 | 모든 칸 손 + 겹친 고정 반복 |
| s09 | `막혔나? 될 때까지{반복3{앞으로(크기); 손; 오른쪽}; 크기 ← 크기 × 2}; 뒤로` | 11 · 40 · **★3**(par 12보다 짧음 — `STAGE_PAR_LOOSE` 경고) | 감지로 반복 끝내기(셋째 'ㄷ' 끝에서만 앞이 빈 곳) |
| s10(첫 고침안 — 함수·변수만 뺌) | `막혔나? 될 때까지{앞으로(2); 점프}; 계속{왼쪽; 반복2{손; 점프; 앞으로}}` | 10 · 20 · ★2 | 고정 반복 + 계단 앞에서 멈추는 '앞으로' |
| s10(둘째 안 — N번 반복 ≤ 1) | `앞으로; 점프; 오른쪽; 반복3{왼쪽; 손; 점프; 점프; 점프}; 앞으로` | 10 · 19 · ★2 | 앞뒤를 걸어 다리를 3·3·3으로 맞춘 고정 반복 |
| s10 · s11(손으로 생각해 확인) | `계속{막혔나? 될 때까지{점프}; 만약 아이템?{손; 왼쪽}; 점프}`(s10 9블록) · `계속{막혔나? 될 때까지{만약 아이템?{손}; 앞으로}; 손; 앞으로}`(s11 9블록) | 정확 모형 success | 감지를 차례로 쓰기(그리고 = '막힐 때까지 간 뒤 아이템?') |

## 4. 고침 — 스테이지별 전·후 (가지 A — `modules/space_adventure/stages/*.json`)

| 스테이지 | 전(`8e18d65`) | 후 | 막는 것 | 기준 해답(제품 엔진, 후) |
|---|---|---|---|---|
| s04 함수 | 팔레트 L1 + N번 반복 + 만약 + 아이템? + 함수 · 한도 없음 | 같은 팔레트 + `block_limits {interact: 1}` | 모든 칸 손 · 겹친 고정 반복(손이 하나면 세 통로 5·4·3칸에 닿는 길은 함수뿐) | par 13/20 ★3 · fail_plain_walk goals_not_met — 그대로 |
| s08 세는 변수 + 비교 | 한도 없음 | `block_limits {interact: 1}` | 모든 칸 손 + 함수 묶음 · 손 여러 개(손 하나면 줍는 손이 반복·함수 안 — 비교 없이 멈출 감지는 '아이템?'뿐) | par · less_than 9/16 ★3 · fail_no_count fell_void — 그대로 |
| s09 비교 | W3 블록(감지 셋 · 만약 · 만약-아니면 · 계속 · 될 때까지) + 함수 + 정하기·계산·비교 · `repeat_times` ≤ 1 | 감지 셋·만약·만약-아니면·계속 반복 뺌 · `block_limits {repeat_times: 1, function_call: 1}` · `max_variables: 1` | 감지로 반복 끝내기(★3 반례) · 함수 세 번 부르기 · 계속 반복 + 막혔나?{뒤로} · 둘째 변수로 세기 | par · equal_eight 12/40 ★3 · with_function 14/40 ★2(부르기 1번) · fail_add_one fell_void — 그대로 |
| s10 그리고 | W3 블록 − 만약-아니면 + 함수 + 변수·계산·비교 + 그리고 · `if` ≤ 1 | L1 + 될 때까지 + 감지 셋 + 만약 + 그리고 · `block_limits {if: 1, repeat_until: 1}` | 고정 반복(N번·계속 모두) · 감지 차례로(될 때까지 둘) · 함수 묶음 · 변수로 세기 | par 9/16 ★3 · fail_item_only · fail_blocked_only fell_void — 그대로 |
| s11 또는·아니다 | W3 블록 − 만약-아니면 + 함수 + 변수·계산·비교 + 논리 셋 · `if` ≤ 1 | L1 + N번 반복 + 될 때까지 + 감지 셋 + 만약 + 논리 셋 · `block_limits {if: 1, repeat_times: 1, repeat_until: 2, interact: 2}` | 계속 반복 박자 풀이(5블록) · 고정 반복 둘 · 함수 묶음 · 변수로 세기. 될 때까지 둘·손 둘은 `not_guard`(아니다 ★★) 때문에 남김 | par 8/17 ★3 · not_guard 10/17 ★2 · fail_hand_always · fail_short goals_not_met — 그대로 |

- 보드·엔티티·목표·par·별 기준(`two_star_block_slack` 2)·`max_blocks`·학습 목표·`learning.concepts`·힌트 빛남 블록(모두 팔레트 안)·새 블록 카드 그대로. 바뀐 것은 `palette`(blocks · block_limits · s09 `max_variables`)와 s04 실패 예시 메모 한 줄(별보석)뿐.
- 고친 판 반례 확인(`build/scratch/c5/verify2` — 고친 팔레트 + 원래 기준 해답 + 반례 후보, 제품 엔진): R-α 다섯과 3.1절 반례 전부 = `program_invalid`(팔레트 밖·한도 넘음) 또는 실패(`c5_seq_sense_until` fell_void). 논리를 쓰는 `아니다 막혔나? 될 때까지{손}; 만약 아이템?{손}; 앞으로` 꼴(s11)은 ★2 성공 — 개념을 쓴 풀이라 맞다.
- 브리핑·힌트: s04 브리핑·힌트 1에 "손 블록 하나" · s11 브리핑 덫 규칙 · s09 힌트 2 블록 이름(8절). s09·s10은 감지·반복을 뺐지만 힌트가 그 블록을 말하지 않는다(확인).

### 4.1 넓힌 탐색이 새로 찾은 곳 (브리프 2절 2 "새로 나오면 1과 같이 고친다")

| 스테이지 | 찾은 것(제품 엔진 success) | 처리 |
|---|---|---|
| **W3 s08** `만약` 필수(학습 목표 obj_if_else) | `손; 앞으로(3); 막혔나? 될 때까지{앞으로(2); 오른쪽; 앞으로(2)}; 오른쪽; 앞으로(2); 손` — 10블록 = `max_blocks` · ★2 (소용돌이 다리 5·4·4·2·2를 '두 칸·돌기·두 칸' 박자로 덮음. C3 표는 "≤ 8 없음 · 9~10 미확인"이었다) | **고침(가지 A `4e7a966`)**: `palette.input_limits` 앞으로·뒤로 칸 수 = 1(기준 해답 셋은 모두 앞으로(1) — 그대로, 제품 엔진 expect 일치). 고친 뒤 `만약` 없는 풀이 `max_blocks` 10까지 없음(전수 ≤ 9 + 맨 위 문장 ≤ 10 = 전부) · 조건 없는 풀이(순서만) ≤ 10 없음. W3 `minimum_core_version` 0.2.0 그대로 · `module_version` 1.0.1 |
| **W4 s02** 함수 | `앞으로(3); 반복4{앞으로; 오른쪽; 손}; 뒤로(3); 반복3{앞으로; 왼쪽; 뒤로; 손; 앞으로; 오른쪽; 앞으로(2)}` 14블록 ★2(맞붙은 포트 둘 = 작은 네모 걸음 · 나머지 셋 = 3칸 박자) | **고침(가지 A `4e7a966`)**: `block_limits {interact: 1}`(par·실패 예시의 손은 함수 안 하나) → 함수 없이 `max_blocks` 17까지 전수 없음(factored) |
| **W4 s03** 함수 | 손 둘 + 겹친 고정 반복 14블록 ★2(= `max_blocks`) | **고침(`4e7a966`)**: `interact` ≤ 1 → 함수 없이 14까지 전수 없음 |
| **W4 s06** 변수 + 더하기(C4 "필수 — 3.4절 논증") | `손; 앞으로; 왼쪽; 손; 뒤로(3); 반복2{오른쪽; 손; 뒤로(5)}; 뒤로(2)` 10블록 ★2(뒷걸음으로 5칸·7칸 비행을 같은 몸체에 — C4 논증의 '반복은 블록을 줄이지 못함'이 뒷걸음·나눠 날기를 빠뜨림) | **고침(`4e7a966`)**: `interact` ≤ 1 → 변수 없이 10까지 전수 없음 + 함수 가족 본문 ≤ 7 없음 |
| **W4 s12**(도전 — 짝 문서 "주장 없음", 학습 목표 obj_problem · obj_reuse · obj_logic) | 논리·함수 없이 `반복6{앞으로; 손}; 오른쪽; 반복5{앞으로; 손}; 왼쪽; 반복4{뒤로; 손}; 왼쪽; 반복3{앞으로; 손}; 왼쪽; 뒤로(2)` 17블록 ★2(탐색) · 손으로 만든 `v1 ← 6; 반복5{반복(v1){앞으로; 손}; 오른쪽; v1 ← v1 − 1}` **10블록** ★2(par 16보다 짧음 — 명령 45 > 35라 ★2). 이 보드에는 손을 쓰면 안 되는 칸이 없어 par의 '만약 (아이템? 또는 막혔나?)'도, 한 곳에서만 부르는 함수도 필요가 없다(함수를 펴 넣으면 14블록 — par 16이 느슨) | **고치지 않음 — Queen 결정 요청 Q-C5-6**: 주장 없는 도전 스테이지이고, 고치려면 덫 칸(누르면 안 되는 스위치·다리)·손/만약 한도와 par 다시 계산이 필요하다(보드·par 바뀜 — 이번 브리프의 "par 그대로" 밖) |

## 5. 탐색 도구 — `tools/development/content/concept_search.py` (가지 B)

- **왜 새로**: `search_programs.gd`(P5-T)는 제품 엔진으로 프로그램을 하나씩 돌려 크기 4~6에서 멈춘다(R-α: W3 s08 크기 4 INCOMPLETE). RA-01 반례는 10~13블록. 같은 문법을 `max_blocks`까지 가려면 같은 뜻의 조각을 합쳐야 한다.
- **판정 모형** = Phase 0 시뮬레이터 `docs/game-design/worlds/sim/boko_sim.py`(읽기만 — C2·C3·C4가 제품 엔진과 기준 해답 96개·무작위 900개로 맞춘 것). 찾은 프로그램은 ① 같은 모형으로 명령 한도까지 정확 실행 ② `--emit-stage` 스테이지 사본 → `run_reference_solutions.gd`(제품 HeadlessRunner)로 확인 — 탐색이 "찾음"이라고 한 것은 모두 제품 엔진으로 다시 돌렸다(3.1절).
- **full(관찰 동치)**: 우주 U = 출발 상태에서 팔레트 단위 명령으로 닿는 모든 상태, 목표 상태로 돌아갈 수 없는 상태는 FAIL로 합침. 조각(문장 목록)의 뜻 = U → U ∪ {FAIL, WIN} 사상 두 벌(m0 보통 · m1 계속 반복 안 — 명령마다 목표 확인, CE 5.10절 · EC-G1) + block_limits 블록 수. 같은(또는 블록 수로 지배되는) 조각은 하나만 남긴다 — 어떤 문맥에서도 바꿔 써도 결과가 같으므로 "없음" 주장에 건전. 명령 수 한도는 탐색에서 보지 않는다(완화 — "없음"에 건전, "찾음"은 정확 실행이 다시 봄).
  - ① 크기 차례 전수: 크기 n의 모든 문장(단순 · N번 반복 횟수 2..20 ∩ input_limits · 계속 반복(목록 끝) · 될 때까지 · 만약 · 만약-아니면 · 조건 = 감지 · 아니다/그리고/또는(크기 ≤ 5) · 변수가 바뀌지 않는 비교 = 상수)과 목록을 만든다 — **끝난 크기까지 완전**.
  - ② 맨 위 넓히기: 끝난 크기 K까지의 문장(크기 ≤ K+1)을 간선으로 출발 상태부터 블록 수 최소 경로(다익스트라, block_limits 지킴)를 `max_blocks`까지 — **"맨 위 문장이 각각 ≤ K+1블록인 모든 프로그램"에 완전**. 숫자 고정 반복 묶음 · 모든 칸 손 · 앞뒤 걸어 맞추기 가족이 여기 든다.
  - ③ 함수 가족(`--functions F`): 함수 본문 = 크기 2..F인 모든 목록 사상, main = ② 간선 + 부르기 · 반복 c번{부르기} · 반복 c번{부르기; 단순} · 반복 c번{단순; 부르기} · 될 때까지/만약 C{부르기} · 계속{부르기} — "함수 본문 = 길 조각" 가족.
  - **열거하지 않는 것**: 변수·계산 블록(`variable_set` · `variable_change` · `value_variable` · `op_*`) — 결과 줄 `unsearched=`에 적는다. 그때 NONE은 "열거한 문법 안에서 없음"이다.
- **factored(열린 고리 · 모으는 칸 분리)**: 감지·조건·계속 반복이 없는 문법(단순 + N번 반복)에서, 장치 켬·보석 줍기·동전이 움직임과 손 후보 차례를 바꾸지 않을 때(문·NPC·장애물·열쇠·연료 전지 없음 — 도구가 확인) 상태 = 위치 × 켠 비트. W2처럼 장치가 많아 U가 큰 스테이지(s10 = 장치 20)를 `max_blocks` 근처까지 본다. `--no-nest` = 반복 안에 반복 금지(중첩 필수성).
- **seq**: 순서 블록만 — 출발 상태부터 넓이 우선(factored 모형이 맞으면 그것으로).
- **자기 대조**(가지 B 커밋 전·후 실행): `--selftest 300`(무작위 프로그램 300개 — 의미 사상 합성 끝 상태 ↔ 정확 실행 끝 상태) W4 s11·s04·s10 · W3 s05·s09 · W2 s05·s02 — **어긋남 0 / 2,100**. factored ↔ 정확 순서 탐색 W2 s01~s09 · W4 s02·s03(한도 max_blocks · 13) — **22/22 같음**(처음 대조에서 factored의 처음 비트 계산 버그를 찾아 고친 뒤). factored ↔ full W2 s03 par 찾기 — 같은 크기 3(s06·s07은 full이 U 32,768·17,408이라 크기 3~4에서 멈춘다 — W2에 factored를 쓰는 까닭. factored는 두 스테이지 par 8을 찾음 = C2 "par 최소 증명"과 같음).
- **메모리 상한**(`--max-mb`, 기본 800): 같은 기계를 세 작업자가 쓴다 — 넘으면 그 크기를 미완으로 두고 INCOMPLETE. 첫 판이 문장 후보를 모두 목록에 모아 두어 20 GB까지 오른 일이 있어(바로 끔) 생성기로 바꿨다.
- `run_concept_plan.py` + `concept_plan.json`: 확인 목록 44줄(스테이지 · 주장 개념 · 뺀 블록 · 문법 · 줄마다 시간 상한) → `<out>/summary.md`·`summary.json`. 같은 명령으로 다시 돌릴 수 있다.

## 6. 반례 가족 (브리프 2절 2 — 무엇을 어떻게 넣었나)

| 가족 | 정의(문법으로) | 들어간 곳 |
|---|---|---|
| 모든 칸 손 | 빈 칸 손짓(`interacted_nothing` = 경고뿐)을 아무 데나 둔 프로그램 — 손은 단순 블록이라 모든 문법에 든다 | full ①② · factored(켠 비트는 손 칸마다) |
| 숫자 고정 반복 묶음 | `N번 반복`(횟수 2..20)의 몸체 = 임의 목록, 겹침 허용 · 맨 위에 여러 묶음 | full ①(크기 K까지 전부) · ②(묶음 하나 ≤ K+1, 개수·총 크기 제한 없이 max_blocks까지) · factored(max_blocks 근처까지) |
| 함수 본문 = 길 조각 | 함수 본문 = 크기 2..F 목록(임의 길 조각 · 반복 · 조건 포함), main의 부르기 꼴 6가지 | full ③ `--functions` |
| (W3) 덫 두 번 누르기 | 스위치 칸에서 손을 짝수 번 누르는 프로그램 — 덫 스테이지는 손 ≤ 1이라 같은 손 블록이 반복 안에서 두 번 지나가야 한다 | full ①②(상태에 스위치·다리 상태가 들어 있어 두 번 눌러 되돌림이 그대로 판정됨) |
| (새로 본 것) 감지 차례로 · 앞뒤 걸어 맞추기 · 계단에서 멈추는 '앞으로' | 탐색이 찾은 꼴(3.1절) — 별도 가족이 아니라 full 문법에 이미 든다 | full ①② |

## 7. 탐색 범위 · 시간 — 전 스테이지 (W2 10 · W3 10 · W4 12 = 32 — 브리프의 "33"은 셈이 하나 다르다: OD-18 수 10·10·12)

- 입력 = 가지 A 모듈의 사본(`build/scratch/c5/modsnap` = `73ce93a` · `modsnap2` = `4e7a966` — 가지를 오가도 입력이 바뀌지 않게) · 명령 = 10절 · 결과 파일 `build/scratch/c5/plan1/<id>.json`·`.log` + 고친 뒤 다시 본 줄 `build/scratch/c5/extra/*.json`(git 무시).
- **시간 예산(Queen 안내, 14:24 받음)**: "탐색 전체 벽시계 약 2시간 · jobs ≤ 2 · 우선순위 ① RA-01 다섯 ② W2 s10 · W3 s08 · W4 s12 ③ 나머지". 첫 실행(14:16~14:24, 바깥 상한 36000 s로 잡았던 것)은 그때까지 W2 전부 · W3 s01~s08(+ s09 조건)을 끝냈다 — 끊고, 남은 줄을 우선순위 차례 · 줄마다 새 상한(`concept_plan.json` — 기본 전수 300 s · 맨 위 300 s · 함수 240 s, RA-01 다섯은 전수 600~900 s, 메모리 800~1,500 MB)으로 다시 시작(14:25). 끝난 줄은 다시 돌리지 않았다(입력 같음).
- 읽는 법: **NONE** = `max_blocks`까지 그 문법 전수 끝(= 필수) · **INCOMPLETE** = "전수 ≤ K" + "맨 위 문장 ≤ K+1인 프로그램 `max_blocks`까지 없음(끝)"이 확인 범위 · **FOUND** = 그 개념 없이 풀림. "탐색 밖 블록"이 있으면 그 블록은 열거하지 않았다.

- **실제 벽시계**: 첫 실행 14:16~14:24(W2 전부 · W3 s01~s08) · 둘째 실행 14:25~14:49(priority 1·2·3 남은 줄, jobs 2) · 고친 데이터로 다시 본 줄·더 깊게(메모리 2,000 MB) 14:49~15:04 ≈ **50분**(그 전 설계 단계의 변형 탐색 — s10·s11 안 고르기 — 은 따로 약 40분). 줄마다 쓴 시간은 표의 "시간 s / 상한".
- 고친 뒤 다시 본 줄: W3 s08(만약 · 조건) · W4 s02 · s03 · s06(고친 데이터) · s05 · s07(함수 가족을 돌리도록 도구를 고친 뒤) · s08 · s11(메모리 2,000 MB로 더 깊게 — s11은 크기 6 문장 만들기가 메모리를 넘어 같은 범위).
- **W4 s09**: 표의 전체 문법(U 40,960 — 장치 9개)은 크기 3까지만 갔다. 비교 없이는 조건 블록이 하나도 없어(감지·논리 뺌) `될 때까지`를 못 쓰고, 함수는 한 번만 부를 수 있어 펴 넣는 것보다 길다 — 그래서 남는 문법(단순 + N번 반복 ≤ 1)을 열린 고리로 따로 봤다: **변수 없는 프로그램 크기 ≤ 8 전부 없음**(factored, 메모리 상한 600 MB에서 멈춤). 변수 부분은 논증(짝 문서 5.2.1절 — 탐색 아님).
- **W4 s01**: 팔레트에 점프가 없어 출발 상태에서 목표 상태로 가는 단위 명령 길이 없다(우주 분석 — 크기와 무관하게 '함수 부르기' 없이는 풀이 없음).

#### robo_factory

| 스테이지 | 확인한 개념(문법에서 뺀 것) | `max_blocks` | 문법 | 확인 범위 | 시간 s / 상한 | 탐색 밖 블록 | 결과 |
|---|---|---|---|---|---|---|---|
| s01 | 반복 (순서 블록 밖 전부) | 6 | 순서 블록만 | ≤ 6 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 6까지 전수 |
| s02 | 반복 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s03 | 반복 (순서 블록 밖 전부) | 6 | 순서 블록만 | ≤ 6 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 6까지 전수 |
| s04 | 반복 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s05 | 반복 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s06 | 반복 (순서 블록 밖 전부) | 10 | 순서 블록만 | ≤ 10 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 10까지 전수 |
| s06 | 중첩 반복 (반복 안의 반복) | 10 | 열린 고리(단순 + N번 반복) | ≤ 10 전부 | 66.1 / 300 | - | **필수** — `max_blocks` 10까지 전수 |
| s07 | 반복 (순서 블록 밖 전부) | 10 | 순서 블록만 | ≤ 10 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 10까지 전수 |
| s08 | 반복 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s08 | 계속 반복 (계속 반복) | 8 | 열린 고리(단순 + N번 반복) | ≤ 8 전부 | 0.4 / 300 | - | **반례 8블록** — 이 개념 없이도 풀림 |
| s09 | 반복 (순서 블록 밖 전부) | 9 | 순서 블록만 | ≤ 9 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 9까지 전수 |
| s10 | 반복 (순서 블록 밖 전부) | 14 | 순서 블록만 | ≤ 14 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 14까지 전수 |
| s10 | 계속 반복 (계속 반복) | 14 | 열린 고리(단순 + N번 반복) | ≤ 10 전부 | 566.5 / 600 | - | 확인 범위만 — 전수 ≤ 10 없음(11~14 미확인) |

#### mystery_forest

| 스테이지 | 확인한 개념(문법에서 뺀 것) | `max_blocks` | 문법 | 확인 범위 | 시간 s / 상한 | 탐색 밖 블록 | 결과 |
|---|---|---|---|---|---|---|---|
| s01 | 조건(될 때까지 + 감지) (순서 블록 밖 전부) | 5 | 순서 블록만 | ≤ 5 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 5까지 전수 |
| s02 | 조건 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s02 | 만약 (만약·만약-아니면) | 8 | 전체(감지·조건·반복·논리) | 전수 ≤ 8 | 9.9 / 600 | - | **필수** — `max_blocks` 8까지 전수 |
| s03 | 조건 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s03 | 만약 (만약·만약-아니면) | 8 | 전체(감지·조건·반복·논리) | 전수 ≤ 5 · 맨 위 문장 ≤ 6(끝) | 60.9 / 600 | - | 필수(확인 범위) — 전수 ≤ 5 · 맨 위 문장 ≤ 6인 프로그램 ≤ 8 없음 |
| s04 | 조건 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s04 | 만약 (만약·만약-아니면) | 8 | 전체(감지·조건·반복·논리) | 전수 ≤ 8 | 10.3 / 600 | - | **필수** — `max_blocks` 8까지 전수 |
| s05 | 조건 (순서 블록 밖 전부) | 11 | 순서 블록만 | ≤ 11 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 11까지 전수 |
| s05 | 만약 (만약·만약-아니면) | 11 | 전체(감지·조건·반복·논리) | 전수 ≤ 7 · 맨 위 문장 ≤ 8(끝) | 85.7 / 600 | - | 필수(확인 범위) — 전수 ≤ 7 · 맨 위 문장 ≤ 8인 프로그램 ≤ 11 없음 |
| s06 | 조건 (순서 블록 밖 전부) | 12 | 순서 블록만 | ≤ 12 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 12까지 전수 |
| s06 | 만약 (만약·만약-아니면) | 12 | 전체(감지·조건·반복·논리) | 전수 ≤ 10 · 맨 위 문장 ≤ 11(끝) | 96.6 / 600 | - | 필수(확인 범위) — 전수 ≤ 10 · 맨 위 문장 ≤ 11인 프로그램 ≤ 12 없음 |
| s07 | 조건(앞 월드 어휘만) (조건·될 때까지·감지 셋) | 7 | 열린 고리(단순 + N번 반복) | ≤ 7 전부 | 13.7 / 300 | - | **필수** — `max_blocks` 7까지 전수 |
| s07 | 만약 (만약·만약-아니면) | 7 | 전체(감지·조건·반복·논리) | 전수 ≤ 5 · 맨 위 문장 ≤ 6(끝) | 103.0 / 600 | - | 필수(확인 범위) — 전수 ≤ 5 · 맨 위 문장 ≤ 6인 프로그램 ≤ 7 없음 |
| s08 | 조건 (순서 블록 밖 전부) | 10 | 순서 블록만 | ≤ 10 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 10까지 전수 |
| s08 | 만약 (만약·만약-아니면) | 10 | 전체(감지·조건·반복·논리) | 전수 ≤ 9 · 맨 위 문장 ≤ 10(끝) | 34.3 / 600 | - | **필수** — `max_blocks` 10까지 전수 |
| s09 | 조건 (순서 블록 밖 전부) | 11 | 순서 블록만 | ≤ 11 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 11까지 전수 |
| s09 | 만약 (만약·만약-아니면) | 11 | 전체(감지·조건·반복·논리) | 전수 ≤ 6 · 맨 위 문장 ≤ 7(끝) | 73.9 / 600 | - | 필수(확인 범위) — 전수 ≤ 6 · 맨 위 문장 ≤ 7인 프로그램 ≤ 11 없음 |
| s10 | 조건(앞 월드 어휘만) (조건·될 때까지·감지 셋) | 13 | 전체(감지·조건·반복·논리) | 전수 ≤ 7 · 맨 위 문장 ≤ 8(끝) | 243.2 / 600 | - | 필수(확인 범위) — 전수 ≤ 7 · 맨 위 문장 ≤ 8인 프로그램 ≤ 13 없음 |
| s10 | 만약 (만약·만약-아니면) | 13 | 전체(감지·조건·반복·논리) | 전수 ≤ 6 · 맨 위 문장 ≤ 7(미완) | 226.3 / 600 | - | 확인 범위만 — 전수 ≤ 6 없음(그 위 미확인) |

#### space_adventure

| 스테이지 | 확인한 개념(문법에서 뺀 것) | `max_blocks` | 문법 | 확인 범위 | 시간 s / 상한 | 탐색 밖 블록 | 결과 |
|---|---|---|---|---|---|---|---|
| s01 | 함수 부르기 (함수 부르기) | 10 | 전체(감지·조건·반복·논리) | 우주 분석(크기와 무관) | 0.0 / 60 | - | **필수** — 팔레트에 점프가 없어 출발에서 목표로 가는 단위 명령 길이 없음 |
| s02 | 함수 (함수 만들기·부르기) | 17 | 열린 고리(단순 + N번 반복) | ≤ 17 전부 | 70.5 / 300 | - | **필수** — `max_blocks` 17까지 전수 |
| s03 | 함수 (함수 만들기·부르기) | 14 | 열린 고리(단순 + N번 반복) | ≤ 14 전부 | 194.3 / 300 | - | **필수** — `max_blocks` 14까지 전수 |
| s04 | 함수 (함수 만들기·부르기) | 15 | 전체(감지·조건·반복·논리) | 전수 ≤ 5 · 맨 위 문장 ≤ 6(끝) | 197.8 / 900 | - | 필수(확인 범위) — 전수 ≤ 5 · 맨 위 문장 ≤ 6인 프로그램 ≤ 15 없음 |
| s05 | 변수(바꾸기) (변수·계산 전부) | 7 | 전체(감지·조건·반복·논리) | 전수 ≤ 7 · 맨 위 문장 ≤ 7(끝) · 함수 가족 NONE body<=4 main_stmt<=7 tried=6919 | 27.7 / 840 | - | **필수** — `max_blocks` 7까지 전수 |
| s06 | 변수 + 더하기 (변수·계산 전부) | 10 | 전체(감지·조건·반복·논리) | 전수 ≤ 10 · 맨 위 문장 ≤ 10(끝) · 함수 가족 NONE body<=7 main_stmt<=10 tried=1751 | 2.0 / 840 | - | **필수** — `max_blocks` 10까지 전수 |
| s07 | 변수 + 빼기 (변수·계산 전부) | 10 | 전체(감지·조건·반복·논리) | 전수 ≤ 10 · 맨 위 문장 ≤ 10(끝) · 함수 가족 NONE body<=5 main_stmt<=10 tried=22267 | 268.9 / 840 | - | **필수** — `max_blocks` 10까지 전수 |
| s08 | 세는 변수 + 비교 (비교 둘·변수 정하기·바꾸기) | 11 | 전체(감지·조건·반복·논리) | 전수 ≤ 5 · 맨 위 문장 ≤ 5(끝) · 함수 가족 INCOMPLETE body<=2 tried=384 | 429.0 / 1140 | op_add,op_subtract,value_variable | 필수(확인 범위) — 전수 ≤ 5 · 맨 위 문장 ≤ 5인 프로그램 ≤ 11 없음 |
| s09 | 비교(반복 끝내기) (비교 셋) | 14 | 전체(감지·조건·반복·논리) | 전수 ≤ 3 · 맨 위 문장 ≤ 4(끝) · 함수 가족 INCOMPLETE body<=2 tried=328 | 297.3 / 1140 | op_add,op_multiply,op_subtract,value_variable,variable_set | 필수(확인 범위) — 전수 ≤ 3 · 맨 위 문장 ≤ 4인 프로그램 ≤ 14 없음 |
| s10 | 그리고 (그리고) | 11 | 전체(감지·조건·반복·논리) | 전수 ≤ 6 · 맨 위 문장 ≤ 7(끝) | 53.9 / 1200 | - | 필수(확인 범위) — 전수 ≤ 6 · 맨 위 문장 ≤ 7인 프로그램 ≤ 11 없음 |
| s11 | 논리(또는·아니다) (논리 셋) | 10 | 전체(감지·조건·반복·논리) | 전수 ≤ 5 · 맨 위 문장 ≤ 6(끝) | 244.8 / 1200 | - | 필수(확인 범위) — 전수 ≤ 5 · 맨 위 문장 ≤ 6인 프로그램 ≤ 10 없음 |
| s12 | (도전 — 주장 없음, 참고) (논리 셋) | 18 | 전체(감지·조건·반복·논리) | 전수 ≤ 3 · 맨 위 문장 ≤ 4(미완) | 95.6 / 600 | op_add,op_multiply,op_subtract,value_variable,variable_change,variable_set,functions | **반례 17블록** — 이 개념 없이도 풀림 |

## 8. RB-09 모듈 문구 (가지 A `6392cda` · `check_module_texts.py` W2 PASS keys=129 · W4 PASS keys=137 · 글자 수 규칙 R2 아래 10절)

| 키 | 전 | 후 | 까닭 |
|---|---|---|---|
| `space_adventure.stage.s06.hint.2` ko | '연료 ← 연료 + 2'로 계산해 둬. | '변수 정하기'로 연료를 '연료 + 2'로 정해 둬. | 편집기에 없는 "←" → 블록 이름 |
| `…s07.hint.2` ko | '칸 수 ← 칸 수 − 1'로 줄여 봐. | '변수 정하기'로 칸 수를 '칸 수 − 1'로! | 〃(30자 안) |
| `…s09.hint.2` ko | 크기 ← 크기 × 2, 크기 > 4면 끝! | '변수 정하기'로 크기를 '크기 × 2'로! 크기 > 4면 끝. | 〃 (en 세 줄은 이미 "set X to …" 꼴 — 그대로) |
| `space_adventure.ach.world_complete.desc` ko | 별항구의 모든 스테이지를 마쳤어요. | 별항구 스테이지를 모두 해냈어! | 해요체 → 반말(다른 세 월드와 같은 꼴) |
| `…s11.briefing` ko / en | 아이템 위거나 앞이 막히면 손! 신호등은 쉬게. / On an item or blocked? Use a hand, not on lights. | 아이템 위거나 앞이 막히면 손! 신호등엔 손 대지 마. / Hand on items or when blocked. Never on lights! | 덫 규칙이 바로 읽히게 · en 문법 |
| `…s11.success` ko / en | 문 둘, 별 조각 둘! 또는 박사야. / Two doors, two star bits. OR expert! | 문도 열고 별보석도 셋! 또는 박사야. / Door open, three star gems. OR expert! | 보드는 문 하나 · 별보석 셋(수가 틀렸음) |
| 이야기 낱말 "별 조각" / "star bit"(s04 브리핑·성공·힌트 1 · s08 브리핑·힌트 1 · s10 브리핑 · s11 성공) | 별 조각 / star bit | **별보석 / star gem** | 실패 문장 `{item}` = Core 이름 "보석/Gem"(`core.mechanic.gem.name`) — 이야기 글을 Core 이름에 맞추는 한 방식(Q-P5-9). 짝 문서 표기·s04 실패 예시 메모도 같이 |
| `…s04.briefing` · `…s04.hint.1` | 별 조각이 군데군데 있어. 살피고 줍자! · 별 조각이 어디 있을지 미리 알 수 있어? | 별보석이 군데군데 있어. 손 블록 하나로 다 줍자! · 손 블록은 하나뿐! 별보석마다 쓰려면? | 고친 팔레트(손 ≤ 1)와 맞춤 |
| `robo_factory.npc.npc_otto.idle.3` ko / en | 내 외바퀴도 하나-둘, 하나-둘. / My wheel goes one-two, one-two. | 내 두 다리도 하나-둘, 하나-둘. / My two legs go one-two, one-two. | 생성기 리그는 다리(`npc_parts.gd` `legs: true`) — 대사를 그림에 맞춤 |
| `robo_factory.obj.obj_challenge.title` ko / en | 최적화된 반복 설계 / Smart loop design | 가장 짧은 반복 만들기 / Make the shortest loops | 미션 패널 "배우는 것"에 보이는 아이 말 |
| `robo_factory.stage.s03.briefing` en | Count the machines. One extra and you fall! | Count the machines. One loop too many goes over the edge! | 실패 주어 = 아이 → 상황(반복 하나가 넘침) |

- Core 쪽 문구(끝 화면 "꽂히면" · `entity_state.keep.hint` · "힌트는 여기까지야.")는 F2 몫 — 고치지 않음.
- 오토 "외바퀴"는 GAME_DESIGN 3.6절 NPC 표(`원기둥 몸 + 외바퀴`)와 W2 짝 문서 독자 IP 줄(생성물 원본 `sim/w2_head.md`)에도 있다 — 둘 다 내 소유 밖 → 12절 요청.

## 9. `minimum_core_version` (RA-02 · D-103 ② — 가지 A `73ce93a`)

| 모듈 | 전 | 후 | 까닭 |
|---|---|---|---|
| robo_factory | 0.2.0 | **0.2.1** | 0.2.0에서는 s01 튜토리얼에서 막힘(D-101 13/189 — 코치 구멍 CD-3) |
| space_adventure | 0.2.0 | **0.2.2**(먼저 0.2.1 — `73ce93a`, Queen "F2 병합" 알림 뒤 main `2ff1a83`을 가지 A에 병합(`6aba9ec`)하고 올림 — `5e53626`) | 0.2.1까지는 s07·s12를 키보드로 못 풂(RB-01) → Core PATCH 0.2.2 |
| mystery_forest | 0.2.0 | 0.2.0 그대로 | 0.2.0에서 끝까지 됨 |

- 두 모듈 `module_version` 1.0.0 → 1.0.1(콘텐츠 고침 — 저장 `module_version_seen`은 선택 필드, 판정에 안 씀).
- 검증기 `VERSION_CORE_TOO_OLD`·`VERSION_CORE_MAJOR_MISMATCH` 갈래: Core 0.2.1(병합 전)·**Core 0.2.2(병합 뒤)** 위 FULL `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 … errors=0 warnings=1 stages_solved=44`(경고 1 = W4 s01 `max_functions` 의도 — C4 N-C4-1) · 세 모듈 기준 해답 제품 엔진 expect 일치(0.2.2 위 다시).
- 0.2.2 Core 문장 바뀜(끝 화면 한 줄 · `entity_state.keep.hint` · 함께 풀기 끝 줄)을 전제하는 모듈 글은 없다(확인 — 모듈 글은 그 문장을 인용하지 않음). 포리·소리 버섯 갓 무늬는 Core 생성기 — 모듈 데이터 변경 없음.

## 10. 실제로 돌린 명령과 결과 (worktree 뿌리 · `BOKO_GODOT_HOME=build/scratch/c5/home`)

| 명령 | 결과 |
|---|---|
| `git log --oneline -1` | `8e18d65 Phase 5 step 5 review results …`(시작) |
| `python3 tools/ci/pre_import_check.py` → `tools/ci/to 900 tools/ci/g --headless --path . --import` | `PRE_IMPORT_CHECK RESULT: PASS violations=0 files=102 warnings=0` · 종료 0 |
| `run_reference_solutions.gd -- --module space_adventure`(고치기 전) | `REFSOL_SUMMARY stages=12 solutions=31 errors=0 expect_mismatch=0 check_errors=0` |
| R-α 반례 재현 `… --stages res://build/scratch/c5/ra_stages/` | 3절 표 — 다섯 모두 success ★2 · 새 반례 s09 `막혔나? 될 때까지` 11블록 ★3(`STAGE_PAR_LOOSE`) |
| `python3 -I tools/development/content/concept_search.py --stage … --without … [--emit-stage …]` → `… --stages <사본>` | 3.1절 표(모두 제품 엔진 success) |
| `concept_search.py --selftest 300`(W4 s11·s04·s10 · W3 s05·s09 · W2 s05·s02) | 각 `SELFTEST … n=300 … mismatch=0` |
| factored ↔ 정확 순서 탐색 대조(W2 s01~s09 · W4 s02·s03, 한도 max_blocks·13) | 22/22 같음(첫 대조에서 factored 처음 비트 버그 발견 → 고친 뒤) |
| 새로 찾은 반례(W4 s02·s03·s06 · W3 s08) — 고치기 전 데이터 `… --stages res://build/scratch/c5/verify3_old/<모듈>/` · 고친 뒤 `verify3/<모듈>/` | 고치기 전 4/4 success ★2(14·14·10·10블록) · 고친 뒤 4/4 `program_invalid` · 기준 해답 전부 expect 일치 |
| 고친 판 + 반례 `… --stages res://build/scratch/c5/verify2/` | `REFSOL_SUMMARY stages=5 solutions=34 errors=0 expect_mismatch=0` — 기준 해답 16 expect 일치 · 반례 전부 `program_invalid` 또는 실패 · 논리 쓴 not 꼴 ★2(4절) |
| `run_reference_solutions.gd -- --module <id>`(가지 A, 세 모듈 — `73ce93a` · W3·W4는 `4e7a966`에서 다시) | W2 `stages=10 solutions=32 errors=0 expect_mismatch=0 check_errors=0` · W3 `10 · 33 · 0 · 0 · 0` · W4 `12 · 31 · 0 · 0 · 0`(두 번 모두) |
| `tools/ci/to 900 bash tools/ci/check_modules.sh --all --profile full`(가지 A — `73ce93a`와 `4e7a966` 두 번) | `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157`(경고 = W4 s01 `max_functions` 의도) |
| `python3 -I tools/development/content/check_module_texts.py modules/<id>` | robo_factory `PASS keys=129 violations=0` · space_adventure `PASS keys=137 violations=0`(중간 1회 FAIL — s07 힌트 31자 → 줄임) |
| G-1′: `git commit-tree p5-c5-modules^{tree} -p 8e18d65 -p p5-c5-modules`(main에 `--no-ff` 병합과 같은 꼴) → `git branch tmp-c5-g1 <그 커밋>` → `bash tools/ci/check_core_untouched.sh --modify --merge tmp-c5-g1` → `git branch -D tmp-c5-g1`(`73ce93a` 때 한 번 · 끝 `4e7a966`에서 다시) | 처음 `PASS mode=modify changed=11 … modules_modified=robo_factory,space_adventure` · `4e7a966` `PASS mode=modify changed=16 …` · **main 병합 뒤(main `2ff1a83` 위 시험 병합, 가지 A `5e53626`) `CORE_UNTOUCHED RESULT: PASS mode=modify changed=16 violations=0 modules_modified=mystery_forest,robo_factory,space_adventure`** · 두 점 `M^1..M`의 `modules/` 밖 0 · 임시 가지 지움 |
| `python3 -I tools/development/content/run_concept_plan.py --jobs 2 --root build/scratch/c5/modsnap --out build/scratch/c5/plan1`(가지 A 모듈의 사본 — 가지를 오가도 입력이 바뀌지 않게) → Queen 예산 뒤 `… --only w4_,w2_s10_forever,w3_s09_if,w3_s10,w3_s07_cond`(priority 차례) | 7절 표 |
| 다시 본 줄: `concept_search.py --stage build/scratch/c5/modsnap2/<모듈>/stages/<s>.json --without … [--mode factored] [--functions F] [--max-mb 2000] --json build/scratch/c5/extra/<id>.json` | 7절 표(고친 데이터 · 깊게) |

## 11. 정본과 다르게 한 곳 · 내가 정한 것 (N-C5)

| # | 무엇 | 왜 |
|---|---|---|
| N-C501 | W4 s09·s10·s11 팔레트를 더 줄임(GAME_DESIGN 5.1절 원칙 3 "앞 블록을 함께"의 예외 — 짝 문서 1절 표·각 스테이지 절에 표시) | 막는 수단을 "block_limits만"으로 하면 s10(N번 반복 ≤ 1 · 앞뒤 걸어 맞추기 10블록)·s09(감지로 끝내기 ★3)가 그대로 남았다. 보드를 바꾸면 par·기준 해답·par 명령 수가 바뀐다 — 브리프 "보드·기준 해답·par 그대로"를 지키려고 팔레트로 막았다. 대신 쓰지 않던 블록만 뺐다(기준 해답 16개 모두 그대로 유효) |
| N-C502 | s11 `not_guard`(아니다 ★★)를 남기려고 손 ≤ 2 · 될 때까지 ≤ 2 | 손 ≤ 1 · 될 때까지 ≤ 1이면 '아니다'를 쓰는 풀이가 드모르간 11블록(> 10)뿐이라 새 블록 '아니다'가 쓸모없어진다. 남는 '감지 차례로' 꼴은 도착 칸이 섬 끝이라 실패(제품 엔진) — 배치에 기대는 막음이라 확인 범위와 함께 적음(7절) |
| N-C503 | 이야기 낱말 "별 조각" → "별보석"(ko) · "star bit" → "star gem"(en) | RB-09 · Q-P5-9 "아이템 이름 = Core 이름" — "별 조각(보석)"처럼 잇기보다 짧고, 실패 문장 "보석 n개가 남았어"와 낱말이 겹친다 |
| N-C504 | `module_version` 1.0.0 → 1.0.1(W2·W4) | 콘텐츠 고침 표시(판정·저장에 영향 없음 — 9절) |
| N-C505 | W2 짝 문서(생성물)에 손으로 절을 더함 | `robo_factory.md`는 `sim/w2_doc.py` 생성물인데 `sim/`은 내 소유 밖 — 12절 요청(다음 생성 때 사라지지 않게) |
| N-C506 | 탐색 판정 모형 = boko_sim(제품 엔진 아님) | 속도(제품 엔진 프로그램당 수 ms → 의미 합성). 찾은 것은 모두 제품 엔진으로 다시 확인 · 모형 대조(5절). "없음"은 모형과 엔진이 같다는 앞선 대조(C2·C3·C4)와 이번 자기 대조에 기댄다 |

## 12. 요청 (소유 밖 — 고치지 않음)

| # | 대상(소유) | 무엇 · 왜 | 제안 |
|---|---|---|---|
| R-C5-1 | GAME_DESIGN 3.6절 NPC 표(F2/Queen) | 오토 "원기둥 몸 + 외바퀴" — 생성기 리그는 다리(`npc_parts.gd` `legs: true`), 대사는 이번에 다리로 맞춤(RB-09) | "원기둥 몸 + 두 다리 + 머리 위 톱니" 또는 리그를 외바퀴로(그림 쪽이면 대사를 되돌림 — ko·en 한 줄) |
| R-C5-2(→ 14절 끝냄) | `docs/game-design/worlds/sim/w2_head.md`·`w2_tail.md`(생성물 원본 — Queen) | W2 짝 문서에 손으로 더한 것: 머리 표 판 v0.3.2 줄 · 확인 범위 절(옛 5.3.1 → 5.5절) · 변경 이력 줄. `w2_doc.py`를 다시 돌리면 사라진다. 146행 독자 IP 줄의 "외바퀴"도 | 두 파일에 같은 글을 옮기거나, W2 짝 문서를 손 관리로 돌리기(`gen_worlds.py`처럼 `w2_doc.py`에 "건너뜀") |
| R-C5-3 | GAME_DESIGN 5.1·5.2·5.5·5.6절 · 7.1절 W4 문장(F2 — CR-C4-5의 이어짐) | W4 팔레트 줄임·block_limits가 v0.3.2로 더 바뀜(s04·s08 손 ≤ 1 · s09 감지 없음 · s10·s11 팔레트) | 짝 문서 1절 표를 근거로 정본 동기화 |
| R-C5-4 | `tools/ci/check_core_untouched.json`(Queen — 병합마다 한 줄) | 가지 A 병합 = `mode: modify`, 모듈 `robo_factory`·`space_adventure`, 사유 "RA-01 W4 개념 필수성 · RB-09 문구 · RA-02 minimum_core_version" | 병합 뒤 한 줄 |
| R-C5-5 | TEST_PLAN(I2/Queen) | 새 도구는 개발 도구(`tools/development/content`)라 시험 ID 없음. 자기 대조(`--selftest`)를 빠른 시험으로 둘지 | 필요하면 `tests/module`에 "selftest 100 · 어긋남 0" 한 줄(파이썬 — Godot 밖) |

- **Core 요청 없음**(이번 고침은 데이터만 — 이름·문구도 모듈 키로 해결).

## 13. Queen 결정 요청

- **Q-C5-1** 팔레트 줄임(N-C501) 수용 — 아이에게 s09~s11에서 블록이 줄어드는 것은 Q-W4-06(플레이테스트)과 같은 결.
- **Q-C5-2** s11 손 ≤ 2 · 될 때까지 ≤ 2로 `not_guard`를 남긴 것(N-C502) — 아니면 손 ≤ 1 · 될 때까지 ≤ 1로 더 좁히고 `not_guard`를 빼거나 다른 '아니다' 해답으로 바꿈(그때 '아니다'는 ★★ 길이 없다).
- **Q-C5-3** "별보석/star gem" 한 방식(N-C503).
- ~~Q-C5-4~~ W4 `minimum_core_version` 0.2.2 — **받음**(F2 병합 알림 → `6aba9ec`·`5e53626`).
- **Q-C5-6** W4 s12(엔딩 스테이지)는 함수·논리 없이 10블록(변수 + 겹친 반복)으로 풀리고, par 16의 함수는 펴 넣으면 14블록이다(4.1절). 그대로 둘지(도전 = 어떤 전략도 됨 — 짝 문서에 사실을 적음) · 다음 수정 라운드에 덫 칸 + `interact`·`if` 한도로 다시 만들지(par·기준 해답 다시 계산).
- **Q-C5-5** 짝 문서 결론 문구: "필수(확인 범위)" = 전수 ≤ K + 맨 위 문장 ≤ K+1인 프로그램 `max_blocks`까지 없음 · 변수 블록이 남는 확인(W4 s08·s09)은 "변수 열거 밖"을 함께 적음 — 이 꼴로 보고서에 옮겨도 되는지.

### 10.1 끝 검증 (가지 B 끝 위에 가지 A `5e53626`(main `2ff1a83` 포함)을 `--no-ff`로 합친 임시 가지 `tmp-c5-ci` — 깨끗한 트리)

| 명령 | 결과 |
|---|---|
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/c5/r1.log 2>&1 && tail -2 build/scratch/c5/r1.log`(가지 B) | `checks=192 passed=192 findings=0` · `R1 ALL PASS` |
| `python3 docs/_shared/review/r2/run_all.py` → `git checkout docs/_shared/review/r2/out/req_coverage.json`(가지 B) | 종료 0 |
| `python3 tools/ci/pre_import_check.py` → `--import` | `PASS violations=0 files=102` · 종료 0 |
| `BOKO_GODOT_HOME=build/scratch/c5/home tools/ci/run_ci.sh --phase 5`(headless) | run **`20261212T061730Z-77b962b-gkce`** — `CI_VERDICT RESULT: FAIL failed_checks=4` · C6 testcase 1,644 중 실패 1 = V2·V5 — `tests/integration/ui/test_world_complete_flow.gd:181`이 끝 화면 한 줄을 옛 Core 글 "새 섬이 꽂히면 또 만나!"로 글자 그대로 본다(Core 0.2.2 RB-09가 "나타나면"으로 바꿈 — F2 CI 1·2차와 같은 줄, I2 소유 — 내 변경과 무관) · R3 `not_executed=9 failed=0`(창 모드) · PR1 `not_run` · 그 밖 PASS: CU1 `PASS merges=3`(목록에 이 modify 병합 줄은 아직 없음 — R-C5-4) · M3·M6 `modules=4 loaded=4 errors=0 warnings=1 stages_solved=44 checks=157` · S1 44(`reference_solution_cases_passed=44`) · R1 `required=654 missing=0` · R2 `dup=0 orphan=0` · R4 658 · L1 · PI · T1 · V11 orphans 0 · G1 `dirty=False` · C6 1,991 s · SCN W2·W3·W4 끝까지(`W2W4_PLAY … stuck=0 errors=0` ×3 — 고친 데이터로) |
- 임시 가지 `tmp-c5-ci`(가지 B `26a88b3` + 가지 A `5e53626`, 병합 커밋 `77b962b`)는 CI 뒤 지웠다(가지 A·B만 남김). CI 뒤 바뀐 것은 이 메모(10.1절)뿐이다.
- 그 전 CI 한 번(run `20261212T060446Z-d8b5696-k5u6` — 가지 B `8647890` + 가지 A `4e7a966`, Core 0.2.1)은 C6 도중 Queen "F2 병합" 알림을 받아 끊었다(W4 0.2.2로 올린 뒤 다시 — 위 줄).

## 14. Queen 결정 받은 뒤 (2026-12-12 — 가지 A = main `8a2bee0`, G-1′ PASS · CU 목록 `58179c0` merges=4 PASS)

- **결정 받음**: Q-C5-1(팔레트 줄임) · Q-C5-2(s11 손 ≤ 2 · `not_guard` 유지) · Q-C5-3(별보석 / star gem) · Q-C5-5(확인 범위 문구 그대로 보고서에) · **Q-C5-6 = 그대로 둠** → W4 짝 문서 4.12절·5.2.1절에 사실(함수·논리 없이 10블록 ★★ · par 16의 함수는 불필요)과 "Phase 6 콘텐츠 후보(덫 칸 + 한도로 다시 만들기)" · GAME_DESIGN §5.1-4·§5.6에도.
- **소유 넘겨받음**: `GAME_DESIGN.md`(F2 끝) → v0.4.9: **R-C5-1** §3.6 오토 = 두 다리(리그·대사와 맞춤) · **R-C5-3** W4 문장을 짝 문서 1절 표 기준으로 — §5.1-4 v0.4.9 문단(반례 가족 · 막는 수단 · 확인 범위 표 꼴) · §5.2 W4 s08~s11 행 · §5.3·§5.4 함수 재사용 자리(s09는 함수를 한 번만 부름 → s12 학습 목표, 필수 아님) · §5.6 점검 범위 문단 · §5.5·§7.1은 확인 — 바뀐 값 없음.
- **R-C5-2**: W2 짝 문서에 손으로 더한 것을 생성물 원본으로 옮김 — `sim/w2_head.md`(머리 표 v0.3.2 · Core 버전 0.2.1 · obj_challenge 제목 · 독자 IP 줄 "원기둥 + 두 다리") · `sim/w2_tail.md`(확인 범위 절을 **5.5절**로 — 생성 5.4절 뒤, 6절 앞 · 변경 이력 줄). `robo_factory.md`는 `w2_doc.py`로 다시 만듦.

| 명령 | 결과 |
|---|---|
| `git merge --no-ff main`(`58179c0`) → 가지 B | 충돌 없음 |
| `cd docs/game-design/worlds/sim && PYTHONDONTWRITEBYTECODE=1 python3 w2_doc.py` → `… w2_doc.py --check` | `W2_DOC RESULT: PASS`(생성물 = 원본) |
| `… python3 w2_build.py --check` | `W2_BUILD RESULT: PASS stages=10 solutions=32 problems=0` |
| R1 · R2 | 아래 커밋 직전 값(최종 응답) |
- Godot 전체 CI는 다시 돌리지 않았다(문서·도구뿐 — Queen이 병합 뒤 main CI).

