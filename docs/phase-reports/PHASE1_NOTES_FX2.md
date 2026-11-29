# Phase 1 수정 라운드 메모 — FX-2 모듈·월드·스테이지·흐름·리소스 (작업자 메모, 정본 아님)

> 지시: `PHASE1_FIX_ROUND_BRIEF.md`(§1 공통 규칙·§2 C-6·§3 소유) + `PHASE1_WAVE1_BRIEF.md` §2~§5. 입력: `review/P1_REVIEW_A.md` A-05·A-07~A-13, `PHASE1_FIX_LIST.md` F-03·F-04·F-06, `review/P1_REVIEW_B.md` B-09(자기 suite).
> 정본(ARCHITECTURE·DATA_MODEL·MODULE_SYSTEM·TEST_PLAN·ADR)은 고치지 않았다 — 바꿀 문장은 아래 "정본 변경 요청" 절.
> 형식: `N-FX2-xx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree가 이미 `eab15b7`(수정 라운드 지시 커밋). 기준선 `tools/ci/run_ci.sh` = `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261129T104245Z-eab15b7-rpkk`, C6 364 testcase) |

## 지적별 표

| 지적 | 회귀 테스트 파일:함수 | 고치기 전 실패 출력 | 고친 뒤 | 고친 파일 |
|---|---|---|---|---|
| A-05 | `tests/unit/infrastructure/resource/test_resource_manager.gd:test_load_now_joins_pending_load_after_its_scope_was_released` | `test_load_now_joins_pending_load_after_its_scope_was_released FAILED` — `core holds the path but get_loaded() is null`(+ `Cannot call method 'get_instance_id' on a null value`) | 7/7 PASS | `core/infrastructure/resource/resource_manager.gd`(`load_now`의 대기 중 분기: 부른 범위를 기다리는 범위에 먼저 넣고 `_finish_pending`이 캐시에 넣어 쥐게 — 따로 `_hold` 하지 않음) |
| B-09(리소스 suite — LK-T08·T09) | 같은 파일 `after_test`(MemoryLogSink `unconsumed_errors()` 단언, 자체 `CollectSink` 삭제) | 변형 확인: 캐시 적중 분기에 `_logger.error(…)`를 넣으면 고치기 전 suite는 `6 test cases, 0 failures`(검토 B 재현 — 고치기 전에는 못 잡음) | 같은 변형으로 `test_resource_manager_cache_hit FAILED`(LK-T08) — 변형은 되돌림 | `tests/unit/infrastructure/resource/test_resource_manager.gd` |
| A-09 | `tests/unit/domain/module/test_strict_json_scanner.gd:test_surrogate_pair_escape_key_duplicates_literal_key` | `FAILED` — `Expecting: '😀' but was '😀��'`(서로게이트 이스케이프 키 두 개가 반쪽 글자 `��`로 풀려 서로만 중복 — 리터럴 `😀`과의 중복은 놓침) + 출력 `Unicode parsing error … Unpaired surrogate (d83d)` 4줄 | PASS(엔진 출력 줄 없음) | `core/domain/module/schema/strict_json_scanner.gd`(`_decode_key`: 쌍을 U+10000 이상 한 글자로 합침, 짝 없는 반쪽·NUL은 이스케이프 글자 그대로) |
| A-10 | 같은 파일 `test_many_issues_in_a_large_file_scan_in_linear_time`(980,002 B·문제 139,999개 ≤ 3000 ms + 4배 입력 ≤ 8배 시간) · `tests/unit/application/module/test_module_validator.gd:test_validation_time_grows_linearly_with_lexical_issues`(900 KB 로케일 검증 ≤ 6000 ms + 4배 ≤ 8배) | 스캐너 `980 KB scan took 9947 ms (budget 3000)` · `4x input took 9947 ms vs 769 ms (not linear)` / 검증기(고친 스캐너를 옛 것으로 되돌려 확인) `900 KB locale validated in 8338 ms` · `4x issues took 8338 ms vs 824 ms (not linear)` | 스캐너 140k 537 ms(실측 표 — 2k 8 · 8k 32 · 32k 126 ms, 선형), 검증 10만 개 약 2.2 s, 둘 다 PASS. 깨끗한 1.6 MB 파일 80 → 97 ms(제어 문자 값 32개 존재 확인 비용) | 같은 스캐너(줄 번호 = 첫 문제 때 줄바꿈 목록 1회 + 이분 탐색, 키 풀기 = 구간 잘라 잇기, 문제가 이미 위치 순이면 정렬 생략) |
| A-13 | 같은 스캐너 파일 `test_raw_control_characters_are_rejected` · 검증기 `test_raw_newline_in_locale_message_is_a_lexical_error` | 스캐너 6사례 모두 `contains_exactly(["JSON_PARSE_ERROR"])` 실패(빈 목록) / 검증기 `Expecting: 'JSON_PARSE_ERROR' do contains 'U+000A'`(메시지 틀 없음) | PASS | 스캐너(문자열 안 제어 문자 = 값별 "다음 위치" 커서, 문자열 밖 공백 아닌 제어 문자 = 주 루프), `core/application/module/module_validator.gd`(`_lex_message`) — 코드 이름은 N-FX2-02 |
| A-07 | `tests/unit/application/module/test_module_validator.gd:test_locale_namespace_is_required_and_must_be_the_module_id` · 견본 고정 `tests/integration/module/test_module_boot_fixtures.gd:test_fixture_modules_are_canonical_with_zero_issues` | 검증기 `must be empty but was '["LOC_UNKNOWN_FIELD locales/en.json $.namespace", "LOC_UNKNOWN_FIELD locales/ko.json $.namespace"]'` · `expected LOC_MISSING_FIELD locales/ko.json $.namespace in ["LOC_UNKNOWN_FIELD …"]` · `expected LOC_NAMESPACE_MISMATCH …` / 견본(검증기만 고친 상태에서 옛 견본으로) `alpha_world: ["error LOC_MISSING_FIELD locales/en.json $.namespace", …]` | 정본 형식 경고 0 · 없음 = `LOC_MISSING_FIELD` · 남의 것 = `LOC_NAMESPACE_MISMATCH`(`namespace must be "<module_id>"`) · 타입 = `LOC_WRONG_TYPE`; 견본 2개 FULL 문제 0 | `core/application/module/module_validator.gd`(`LOCALE_KEYS`·`_parse_locale`), 견본 `tests/fixtures/modules/valid/{alpha_world,beta_world}/locales/{ko,en}.json`(`"namespace"` 추가), 대역 `tests/support/in_memory_module_source.gd`(`add_module` 로케일에 `namespace`) |

## 정본과 다르게 한 곳 · 보충

- **N-FX2-01 어휘 검사 비용(A-10)** — MODULE_SYSTEM §3.5.3 "줄 번호·JSON 경로는 문제가 있을 때만 계산한다(줄 = 그 위치까지의 `\n` 수 + 1, 경로 = 그 위치까지 다시 훑기)" — 줄 번호는 이제 "처음 문제가 날 때 줄바꿈 위치 목록을 한 번 만들고 이분 탐색"(같은 값, 비용만 다름). 경로는 원래도 다시 훑지 않고 쌓아 둔 프레임에서 만든다. 남은 비용: 문제 하나당 상수(스캐너 약 4 µs, 검증기의 ModuleIssue 변환·정렬 약 17 µs) — 한도 안 파일 하나(1 MiB)는 약 3 s 이하지만 스테이지 64개 × 512 KiB를 모두 문제로 채우면 선형이라도 수십 초다. 제안(Queen 결정): 파일당 어휘 문제 기록 상한(예: 보고 상한과 같은 200개 + "나머지 n개 생략" 한 줄) — 스캐너 반환 내용·FULL 보고 의미가 바뀌므로 이번 라운드에는 하지 않았다(아래 정본 변경 요청 R-3).
- **N-FX2-02 날 제어 문자 코드(A-13)** — MODULE_SYSTEM §3.4.2에 이 경우의 코드가 없다(검토 A-13 "정본 빈틈"). 표에 있는 이름만 쓰라는 지시에 따라 **`JSON_PARSE_ERROR`**(표준 JSON 파서라면 파싱 실패인 문법 위반)로 낸다 — 단계는 어휘 검사와 같은 B*(릴리스 builtin 부팅은 생략), `details.detail` = `U+000A` 꼴, 메시지 `raw control character U+000A must be escaped (standard JSON rejects it)`. 문자열 하나에 여러 개면 그 문자열의 첫 위치 하나만. 문자열 밖의 공백 아닌 제어 문자도 같다(실측: Godot 4.7.2 `JSON.parse`는 32 이하 바이트를 모두 공백으로 건너뛴다 — `{"a"\u000b: 1}`·`{"a":1}\u0001` 둘 다 OK). 정본 문구는 아래 R-1·R-2. FX-3(JsonCatalogLoader가 같은 스캐너를 부름)에게: 스캐너가 이제 `JSON_PARSE_ERROR` LexIssue도 돌려준다 — 공개 함수·반환 형태는 그대로.
- **N-FX2-03 짝 없는 서로게이트(A-09)** — Godot 4.7.2 `JSON.parse('{"a": "\ud83d"}')` = 오류 43 `Invalid UTF-16 sequence in string, unpaired lead surrogate`(실측) → 파싱이 성공한 바이트에는 짝 없는 반쪽이 없다(스캐너 전제 밖). 스캐너는 그래도 반쪽을 글자로 만들지 않는다(`String.chr(0xD83D)`가 `Unicode parsing error` 줄을 찍던 원인). 참고: 그 줄은 `EngineErrorCapture`(Logger `_log_error`)에 세지 않는다 — 회귀 테스트의 본 단언은 풀린 키 글자다.

## 정본 변경 요청

| # | 문서 · 절 | 전 | 후 | 이유 |
|---|---|---|---|---|
| R-1 | MODULE_SYSTEM §3.4.2 표 `JSON_PARSE_ERROR` 행 "단계"·"검사" 칸 | 단계 `B` · 검사 "Godot `JSON.parse` 실패(주석·잘못된 문법 등). 줄 = `get_error_line()+1`" | 단계 `B · B*` · 검사 "Godot `JSON.parse` 실패(주석·잘못된 문법 등). 줄 = `get_error_line()+1`. **어휘 검사(B*)도 이 코드로 낸다: 문자열 안 날 제어 문자 U+0000–U+001F, 문자열 밖 공백(스페이스·탭·LF·CR) 아닌 제어 문자 — Godot는 받아 주지만 RFC 8259 §7·§2가 거부(이식성). 문자열마다 첫 위치 하나, `details.detail` = `U+XXXX`, 메시지 `raw control character {U+XXXX} must be escaped (standard JSON rejects it)`**" | A-13 정본 빈틈(N-FX2-02). 별도 코드(예: `JSON_CONTROL_CHARACTER`)를 원하면 코드 상수 한 곳(`strict_json_scanner.gd`)과 검증기 메시지 한 줄만 바꾸면 된다 — 그때는 §3.4 개수 요약·`--list-codes`도 함께 |
| R-2 | MODULE_SYSTEM §3.5.3 `LexIssue.code` 주석 줄 + 아래 첫 글머리 | `var code: StringName          # &"JSON_DUPLICATE_KEY" \| &"JSON_TRAILING_COMMA" \| &"JSON_NONSTANDARD_NUMBER" \| &"JSON_DEPTH_EXCEEDED"` · "…키에 백슬래시가 있을 때만 이스케이프를 풀어 비교한다(`"a"`와 `"a"`도 중복으로 잡음 — …)" · "줄 번호·JSON 경로는 **문제가 있을 때만** 계산한다(줄 = 그 위치까지의 `\n` 수 + 1, 경로 = 그 위치까지 다시 훑기)" | `… \| &"JSON_DEPTH_EXCEEDED" \| &"JSON_PARSE_ERROR"(날 제어 문자 — §3.4.2)` · "…이스케이프를 풀어 비교한다(`"a"`와 `"a"`도 중복, **서로게이트 쌍 `😀`은 Godot처럼 한 글자로 합쳐 `"😀"`과도 중복**)" · "줄 번호·JSON 경로는 문제가 있을 때만 계산한다(줄 = 처음 문제 때 만든 줄바꿈 위치 목록의 이분 탐색, 경로 = 쌓아 둔 객체·배열 프레임). **문제가 많아도 시간은 바이트 수 + 문제 수에 비례한다(문제마다 앞부분을 다시 세지 않는다 — Phase 1 수정 라운드 A-10)**. 문자열 안 제어 문자는 값별 다음 위치 커서로 본다" | A-09·A-10·A-13 |
| R-3 (결정 요청) | MODULE_SYSTEM §4.2 I-8 또는 §3.5.3 | (없음) | (선택) "파일 하나의 어휘 문제는 처음 200개만 기록하고 `JSON_*` 대신 경고 한 줄 `… {n} more lexical issues omitted`" — Queen이 채택할 때만 | N-FX2-01: 선형이어도 64 × 512 KiB 최악 입력은 수십 초 |

## 실행 기록

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 수정 전) | `CI_VERDICT RESULT: PASS failed_checks=0` — run `20261129T104245Z-eab15b7-rpkk` |
