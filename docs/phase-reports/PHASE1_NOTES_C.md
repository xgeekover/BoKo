# Phase 1 작업 메모 — P1-C 다국어·Core 데이터·로깅·이벤트·글꼴 (작업자 메모, 정본 아님)

> P1-C가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는다. 설계 정본(docs/**의 ARCHITECTURE·DATA_MODEL·TEST_PLAN·ADR)은 고치지 않았다.
> 형식: `N-Cxx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree가 `bf6a8c9`(단계 0)에 있어 `git merge --ff-only bf42b2c`로 공통 지시 커밋까지 앞당김. 기준선 `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`(108 testcase, run_id `20261129T052105Z-bf42b2c-m8ki`) |
| 1. 정본 읽기 | 완료 | WAVE1_BRIEF, PHASE1_PLAN, PHASE1_NOTES(P1-A), BRIEF §8·D-041~043, ARCHITECTURE §2·§4.4·§4.5·§5.7·§5.10·§5.14.8·§5.14.9·§6.1·§8·§10, ADR-0008·0009, DATA_MODEL §1·§2.1·§3, TEST_PLAN §1.3·§3.8~§3.10, UI_UX_SPEC §1.3·§2.1·§7.4·§7.8·§9, WF-01·02·10·11·14, MODULE_SYSTEM §3.5 |
| 2. 글꼴 내려받기 | 완료 | Jua = google/fonts `ofl/jua` 커밋 `cbe7e8d4…` 고정(git blob 해시 = GitHub API 값), Pretendard = 공식 릴리스 v1.3.9 zip. 둘 다 OFL 1.1(라이선스 파일 확인, OFL 본문 diff 같음). 크기·SHA-256 → `assets/THIRD_PARTY.md` |
| 3. 엔진 실측(4.7.2) | 완료 | 아래 "엔진 실측" 절 |
| 4. 본체 코드 | 완료(1차) | domain `LocKey`·`PseudoLocale`, application `JsonCatalogLoader`·`LocalizationManager`·`EventManager`·`BokoLog`, infrastructure `GodotTranslationAdapter`·`CoreDataLoader`·`FileLogSink`·`ConsoleLogSink`·`EngineErrorCapture`, 대역 `FakeTranslation`·`InMemoryCoreData`·`MemoryLogSink`(이어받음). `check_scripts.gd` = `CHECK files=94 errors=0`, `check_layers.sh` = `LAYER_CHECK RESULT: PASS violations=0 files=95`. 중간 커밋 `fd8f71a` |
| 5. Core 카탈로그 | 완료(1차) | `localization/ko|en/{brand,ui,settings}.json` — 키 50개 |

## 엔진 실측 (Godot 4.7.2, 격리 HOME — 스크래치 `build/scratch/P1-C/probe/`)

- `ResourceLoader.list_directory("res://localization/")` = `["en/", "ko/"]`(폴더는 끝 `/`), 파일은 원래 이름(`.json` 포함, `.import` 없음). `.txt`(라이선스)는 나오지 않는다(리소스가 아님).
- `TranslationServer`: `add_translation`·`remove_translation`·`set_locale("xx")` 동작. 없는 키 `translate()` = 키 그대로. `set_locale("xx")`(카탈로그 없음) → 엔진 대체 `internationalization/locale/fallback` = `en` 문장. **엔진 자동 번역의 대체는 en 하나뿐** — ko 대체는 `GodotTranslationAdapter.translate()`에만 있다.
- `PackedByteArray.get_string_from_utf8()`은 **UTF-8 BOM을 조용히 뗀다** → CoreDataLoader가 BOM 바이트를 보면 U+FEFF를 다시 붙여 JsonCatalogLoader가 `JSON_BOM`으로 거부.
- 네이티브 `Logger`는 RefCounted, 가상 메서드 `_log_error(function, file, line, code, rationale, editor_notify, error_type, script_backtraces)`·`_log_message(message, error)`. `push_error` → error_type 0, `push_warning` → 1, `print` → `_log_message`.
- **글꼴 글자 범위(UI_UX_SPEC §7.4 "미확인" 해소)**: Jua 2,519자 — 한글 음절 2,367자(KS X 1001 수준, 11,172자 아님)·ASCII 94자·Latin-1 1자, `–`(U+2013)·`·`(U+00B7)·`…`·악센트 라틴·화살표 없음. Pretendard Regular·Bold 14,336자 — 한글 11,172자 전부·Latin-1 96자·`–`·`·`·`…`·`【】`. 두 글꼴 모두 `⟦⟧`(U+27E6·27E7)·`✕`·`⭐`·`↶`·`⟳` 없음. `FontVariation(base = Jua, fallbacks = [Pretendard])`(얕은 `duplicate()` 없이 새로 만듦)은 `–`를 가진다고 답한다.
- 람다 구독(LK-T10 근거): 아래 N-C07.

## 정본과 다르게 한 곳 / 보충 (Queen 검토 요청)

- **N-C01 JsonCatalogLoader 위치** — ARCHITECTURE §10.1 트리는 `infrastructure/localization/`에 두었으나, v0.4가 CoreDataPort(텍스트만 줌)를 넣은 뒤 카탈로그 해석은 LocalizationManager(application)가 불러야 한다(§2.3 application → infrastructure ✘). 그래서 `core/application/localization/json_catalog_loader.gd`(파일을 읽지 않는 순수 해석 — 어휘 검사 + `JSON` + `boko.locale` 스키마 + LocKey 규칙)에 두었다. 모듈 카탈로그(P4 ModuleValidator)도 같은 함수를 쓸 수 있다. **어휘 검사 중복 주의**: MODULE_SYSTEM §3.5.3의 `StrictJsonScanner`(domain/module/schema — P1-D 영역)가 생기면 JsonCatalogLoader.lexical_issues()를 그것으로 바꿔 하나로 합칠 것. 제안: §10.1 트리 정정.
- **N-C02 문제 코드** — 카탈로그 문제는 MODULE_SYSTEM §3.4 코드 이름을 그대로 썼다(`JSON_*`·`F_*`·`VERSION_SCHEMA_UNSUPPORTED`·`LOC_*`). Core에만 있는 규칙(LC-1)용으로 `LOC_ASSET_KEY`(자산 키 접두)·`LOC_DUPLICATE_KEY`(두 파일에 같은 키)·`LOC_READ_FAILED`·`LOC_NO_FILES`·`LOC_BAD_LOCALE`을 더했다(코드 표에 없음). `BokoError.code`: `load_core_catalogs` 실패 = `&"core_catalog_invalid"`(user_message_key `core.ui.notice.boot_failed`), `register_catalog` 실패 = `&"catalog_invalid"` — §5.14.8 주석에 코드가 적혀 있지 않아 정했다. 실패 Result의 `value` = 문제 전부(`Array[BokoError]`, 각 `args` = file·key·line). 제안: §5.14.8 주석에 두 코드를 적는다.
- **N-C03 실패해도 통과한 로케일은 등록** — `load_core_catalogs()`가 실패여도 LC-1을 통과한 로케일은 등록한다(LC-2 키 집합 불일치만 있으면 ko·en 둘 다 등록됨). 이유: 시작 오류 화면(boot_error, WF-14 §6)이 키 대신 문장을 보여야 한다. 결과는 여전히 `ok = false`(→ BOOT_ERROR).
- **N-C04 LocalizationManager 보조 메서드(더하기만)** — `register_pseudo_locale()`(Core en → 의사 로케일 `xx` 등록, 디버그·테스트용 — 부르는 쪽이 디버그 여부 판단), `is_pseudo_locale_registered()`, `core_messages(locale)`(등록된 Core 문장 복사본 — 글꼴 글자 범위 검사 등). `set_locale("xx")`는 의사 로케일을 등록했을 때만 성공, `get_supported_locales()`에는 넣지 않는다. 정본 §5.14.8 시그니처는 그대로.
- **N-C05 의사 로케일·없는 키 꺾쇠 = 【】** — UI_UX_SPEC §9.3 L-4 예시 `⟦Ŕûñ~~~⟧`·ADR-0008 결정 4 `⟦key⟧`의 `⟦⟧`(U+27E6·27E7)는 동봉 글꼴 둘 다 없다(위 실측) → 두부 또는 OS 대체 글꼴(OS마다 다름)로 보인다. Pretendard에 있는 `【】`(U+3010·3011)를 썼다(`PseudoLocale.OPEN/CLOSE`, `GodotTranslationAdapter.MISSING_OPEN/CLOSE`). 악센트는 Pretendard가 가진 Latin-1(á é í ó ú ñ ç ý …)만. 제안: 두 문서의 예시 글자를 `【】`로 정정.
- **N-C06 EventManager 보조** — `SIGNAL_NAMES`(§4.4 표 8개)·`connection_counts()`(신호별 연결 수, 진단·테스트용)를 더했다. 계약 메서드 `connection_count()`·`dispose()`는 그대로.
- **N-C08 EngineErrorCapture 한계** — `suppress_own(true)` 동안(ConsoleLogSink의 push_error 한 번 길이) 다른 스레드가 낸 엔진 오류도 세지 않는다(스레드별 구분은 `OS.get_thread_caller_id()`가 필요한데 R-16이 logging/**에 `OS.add_logger`·`remove_logger`만 허용). 옮기는 중 다시 들어오는 오류는 세되 옮기지 않는다(파일 쓰기 실패 재귀 방지).
- **N-C10 제품명 키 이름** — WF-02 표는 `core.brand.product`라 적었으나 PS-T13·Queen 지시는 `core.brand.product_name` → `core.brand.product_name`만 둔다. 제안: WF-02 정정.
- **N-C11 BokoLog 개인정보 2차 방어** — 1차는 호출자 책임(경로는 `user://`·`res://`로만, 닉네임 금지 — ADR-0028 결정 5). 더해 BokoLog가 싱크로 넘기기 전에 메시지·data 문자열의 OS 홈 경로 모양(`/Users/<이름>`·`/home/<이름>`·`<드라이브>:\Users\<이름>`·`/Volumes/<이름>`)을 `<home>`·`<volume>`으로 바꾼다(`BokoLog.redact()` — EngineErrorCapture가 엔진 줄을 옮길 때도). 닉네임은 이 계층이 모르므로 못 지운다(LG-T01 검사기가 잡는다).

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 수정 전) | `CI_VERDICT RESULT: PASS failed_checks=0` · 108 testcase · T1 = `I18N_CHECK:n/a(due P1)` |

## Queen 결정 요청

(작업하며 채운다)
