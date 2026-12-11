# Phase 5 단계 3 작업자 브리프 — P5-I 원형 재실행·4월드 시험 · P5-D 자동 대리 점검 (Queen, 2026-12-12)

> 작업 전에 끝까지 읽는다. 공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2절·3절(메모 `PHASE5_NOTES_<글자>.md`, 커밋 신원·끝 두 줄, 개인 경로 0, R1 함정). 계획 = `PHASE5_PLAN.md`(작업 분해 3단계 · 부록 B), 구조 조사 = `PHASE5_SURVEY_STRUCTURE.md`(단계 3 행) · 시험 조사 = `PHASE5_SURVEY_TESTS.md`, 결정 = BRIEF D-092~D-099(+ D-100 단계 2 병합 — Queen이 기록), 콘텐츠 = `PHASE5_NOTES_{C2,C3,C4,CQ}.md` · 월드 짝 문서(아직 main에 없으면 `git show p5-content-docs:<경로>`) `docs/game-design/worlds/{robo_factory,mystery_forest,space_adventure}.md`.

## 1. 지금 상태와 큰 규칙

- **Core 0.2.0 동결**(태그 `core-v0.2.0` = `eab0094`). 세 월드는 데이터만 병합됨(W2 `bde07bb` · W3 `e8ce509` · W4 `c11c472` — G-1 PASS, CU1 `merges=3`, 목록 `tools/ci/check_core_untouched.json`). 지금 main = 4월드.
- **동결 규칙**(MODULE_SYSTEM 10.3절): `core/ presentation/ localization/ assets/ addons/ project.godot`를 고치면 **Core PATCH** — 숨기지 않고 보고서 "Core 쪽 변경 목록"에 사유와 "월드 추가가 Core를 요구했나"를 적는다. 이 단계 작업자는 **Core 파일을 고치지 않는다** — 고쳐야 할 결함이 보이면 멈추지 말고 메모 "Core 결함"(재현 · 원인 · 제안)으로 Queen에게(단계 6 Core PATCH로 모은다). `tests/ tools/ docs/` 변경은 허용(보고서에 나열).
- **`modules/**`도 고치지 않는다**(콘텐츠 결함 = 메모 "콘텐츠 결함" → 단계 6 G-1′ PR).
- 판정 원칙(P4-I1): 제품이 맞으면 시험 준비를 고치고, 제품이 틀리면 결함으로 보고한다. 판정 뜻을 약하게 하지 않는다. 화면 시험은 **그려진 값 · 실제 목적지 · 키보드 길**. 변이로 판별력을 보인다.
- R-8: module_id 문자열을 `core/**`·`presentation/**`에 쓰지 않는다(시험·도구는 실제 모듈 id를 써도 된다 — 단 고정 목록 단언 대신 열거).

## 2. P5-I 원형 재실행 · 4월드 시험 (소유 = `tests/**`(모듈 견본 `tests/fixtures/modules/**`는 정리만) · `docs/quality/TEST_PLAN.md` 해당 행 · 메모 `PHASE5_NOTES_I.md`)

1. **`tests/module/content_rules.json` W2~W4 행**(E-9 · Q-P5-12 — 병합 직후 시험 PR): 콘텐츠 메모의 제안 행 그대로를 기준으로, CT-T01 = "짧은 변 ≥ 3"(Q-P5-10), CT-T05 = 숫자 칩(`value_number`)은 새 블록으로 세지 않음(D-099 — `two_new_blocks_reason`도 그 셈으로). 행을 넣은 뒤 CT 시험이 세 월드에서 실제로 무엇을 보는지(단언 수) 메모에.
2. **부록 B 원형 재실행**(VR-4 — 보고서 "변형 실행" 표의 원형 칸): MT-002 · MT-006 · MT-007 · MT-150(실제 모듈 4개 — MT-007 허용 차이 = 뺀 모듈을 가리키는 `REF_UNLOCK_TARGET_MISSING` 경고뿐, MODULE_SYSTEM 12.3절) · RW-T16 · IT-SM-08 · IT-MR-02 · IT-MR-03 · LK-T04(진짜 W2) · SCN-04◐("W2 열림"을 진짜 W2로) · CT-T07 · CT-T08(4월드 행 — E-13 `release_worlds`) · 숨은 P5 몫: UX-A10 전 월드 · IT-MR-01(카드 4) · SCN-05 원문 주제 19 · UX-A08 4월드(`test_puzzle_board_fit.gd`가 W1만 봄). P4 변형 시험은 지우지 말고 원형을 **더하거나** 원형으로 바꾼다(어느 쪽인지 표에 — 변형이 견본을 보는 이유가 남아 있으면 둘 다).
3. **독립성 4구성**(REQ-PROC-153 · MT-006·MT-007): 실제 4모듈에서 하나씩 뺀 4구성 → 남은 모듈 보고 항목이 전체와 같음(`load_order` 제외) · 허용 차이는 위 경고뿐 · 다른 모듈 디렉터리 `read_text` 0.
4. **W2~W4 처음부터 끝까지 시나리오**(headless — SCN-04 W1 꼴, `test_w1_playthrough.gd` 참고): 월드마다 허브 → 미션 → 모든 스테이지 기준 해답 → 보상 → 해금 → 월드 완료 흐름(W2·W4 완료 컷신 · W4 끝 화면 `completion.finale`) → 월드맵. 그려진 값(별·코인·해금 칸)과 실제 목적지를 본다. 창 모드 짝 시험이 필요하면 만들고(창 모드 판정 행), 화면이 잠겨 있으면 headless까지 + "창 확인 대기".
5. **견본 정리**: `tests/fixtures/modules/p4_w2`(`sample_w2`)를 아직 쓰는 시험 · 도구 목록 → 진짜 W2로 바꿀 수 있는 것은 바꾸고, 견본이 꼭 필요한 시험(실제 모듈로는 재현 못 하는 꼴)은 이유를 메모에. 견본을 지우는 것은 Queen 결정(지우지 말고 제안).
6. 새 시험 ID가 필요하면 TEST_PLAN에 행(계획 ID 수 변화를 메모에 — `extract_planned_tests.py`).

## 3. P5-D 자동 대리 점검 W2~W4 (소유 = `tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · 메모 `PHASE5_NOTES_D.md`)

1. `auto_playcheck/p4_plans.gd`는 W1 고정(`W1_ID`·`W1_MISSIONS` · 126·135줄 `Tag_robo_factory` = 옛 견본 id) → **월드 데이터에서 대본을 만든다**(미션 차례·받는 길·스테이지 목록을 world.json에서 — 고정 목록 없이). 대본 `w2_full`·`w3_full`·`w4_full`(또는 `world_full` + 인수) 추가, 끝은 월드 완료 흐름 · W4 끝 화면.
2. 화면 순회(UX 점검 `ui_check`·`uxh_check`): 4섬 월드맵 · 끝 화면 · 힌트 2·3단계 · 함께 풀기 · 안개 · 연결 표시 · 🎬 고르기 칸 — 실제 데이터 인수로 연다(빈 `{}` 금지 — P4 교훈). 그려진 값 검출기(별·코인·목적지)를 세 월드에도.
3. 고장 시험(P4-FT 꼴): 대본이 실제 결함을 잡는지 일부러 넣은 고장 몇 개로(되돌림, 커밋 안 함) — 메모 표.
4. `presentation/app/debug/ui_tour.gd`에 W1 고정이 있으면 **고치지 않고**(동결 — Core 파일) 메모 "Core 결함"으로(R-8 성격인지 판단 포함).
5. 실행: headless로 대본이 도는 데까지 + 창 모드는 잠금 확인(`ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`) — 잠겨 있으면 "창 확인 대기"로 남긴다(Queen이 사용자에게 요청). 풀려 있으면 `caffeinate -dimsu`로.

## 4. 검증 · 끝낼 때 (둘 다)

- 마지막 커밋 위 깨끗한 트리에서 `tools/ci/run_ci.sh --phase 5`(headless): 시험 실패 0 · 필수 누락 0 · CU1 PASS · M3·M6 `modules=4 errors=0` · S1 44 · 그 밖 실패는 R3(창 모드 미실행) · PR1(`--rehearsal` 안 주면 not_run)뿐. P5-I는 한 번 `--rehearsal`도(PR1 PASS diffs=0).
- 두 작업자가 같은 파일을 고치지 않는다(P5-I = `tests/**`, P5-D = `tools/development/**` 위 목록). 다른 쪽 파일이 필요하면 메모 요청.
- 메모(반영표 · 원형 표 "변형 → 원형" · 돌린 명령과 결과 · Core 결함 · 콘텐츠 결함 · Queen 결정 요청) 커밋. R1·R2 0. 최종 응답 40줄 이하. **push 금지.**
