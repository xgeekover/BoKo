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
| 5. Core 카탈로그 | 완료 | `localization/ko|en/{brand,ui,parent,settings}.json` — 로케일마다 **49키**(brand 4 · ui 32 · parent 1 · settings 12), ko·en 키 집합·자리표시자 같음(L10N-T01·T02). Phase 1 화면에 안 쓰는 `core.ui.next`·`core.ui.skip`은 뺐다(첫 실행·컷신 = P4). SaveManager(P1-B)가 보낼 `core.parent.save_conflict`(SM-8)를 미리 넣었다 |
| 6. i18n_check · 견본 | 완료 | `tools/development/i18n_check.gd`(자립 SceneTree, 같은 프로세스용 static `run()`·`string_literals()`) + 예외 설정 `i18n_check_rules.json`(비어 있음) + `tests/fixtures/i18n_check/{bad,ok}/`·`expected_bad.txt`(28줄 — 손으로 줄마다 확인). 실제 프로젝트 `I18N_CHECK RESULT: PASS violations=0 files=78` |
| 7. 개인정보 검사기 | 완료 | `tools/development/privacy_scan.gd`(class_name 없음, static — LG-T01이 preload로 쓴다) + 합성 견본 `tests/unit/infrastructure/logging/fixtures/privacy_sample.log` |
| 8. 테스트 | 완료 | 아래 "실행 기록". 중간 커밋 `7c109d4` |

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
- **N-C07 LK-T10 실측 결과(람다 구독)** — ARCHITECTURE §4.4 "람다 구독은 금지(…남을 수 있다 — 추정, Phase 1 테스트로 확인)"의 확인. Godot 4.7.2에서 EventManager 신호에 연결 후 구독 객체를 해제한 뒤 연결 수: (A) 메서드 Callable → 0(엔진이 끊음) (B) 그 Node 안에서 만든, `self`를 쓰는 람다 → 0 (C) Node 안에서 만들었지만 `self`를 쓰지 않는 람다 → **1(남음)** (D) 바깥에서 만든 람다가 Node를 붙잡음 → **1(남음)**, 이때 emit하면 `Lambda capture at index 0 was freed` 오류 + SCRIPT ERROR(스크래치 실측 — 테스트는 emit하지 않는다) (E) RefCounted 안 `self` 람다 → 참조를 놓아도 **1(남음)**. → 추정이 맞았다: 람다 구독은 해제 뒤 연결이 남을 수 있다. **Queen 결정 요청**: 계층 검사에 "presentation·core에서 EventManager 신호 `.connect(func` 금지" 규칙을 더할지(지금은 문서 규칙 + LK-T03 연결 수 검사뿐).
- **N-C08 EngineErrorCapture 한계** — `suppress_own(true)` 동안(ConsoleLogSink의 push_error 한 번 길이) 다른 스레드가 낸 엔진 오류도 세지 않는다(스레드별 구분은 `OS.get_thread_caller_id()`가 필요한데 R-16이 logging/**에 `OS.add_logger`·`remove_logger`만 허용). 옮기는 중 다시 들어오는 오류는 세되 옮기지 않는다(파일 쓰기 실패 재귀 방지).
- **N-C09 글꼴 글자 범위 시험(UX-A11 선행, 태그 없음)** — UI_UX_SPEC §7.4 ②·§9.3 L-6의 "카탈로그 전체 글자 ⊆ 글꼴"은 계획 ID UX-A11(Phase 3, UX 몫)이다. Queen 지시로 지금 `tests/unit/localization/test_font_coverage.gd`(4케이스)를 만들었지만 **UX-A11 태그는 달지 않았다**(다른 담당·Phase의 ID — 나중에 그 담당이 태그를 옮기거나 이 파일에 달면 된다). 판정: ① Pretendard Regular·Bold ⊇ ko·en·xx 카탈로그 전체 글자 ② Jua ⊇ 카탈로그의 한글 음절·ASCII(제목·버튼 한 낱말 안에서 글꼴이 섞이지 않게) ③ `FontVariation(Jua → Pretendard)` ⊇ 전체. 결과: 전부 통과 — Jua에 없는 카탈로그 글자는 `–`·`·`·`…`와 의사 로케일의 악센트·`【】`뿐이고 모두 Pretendard가 가진다. **테마(P1-E)가 할 일**: 제목·버튼 글꼴은 Jua 단독이 아니라 대체 Pretendard를 둔 FontVariation이어야 제품명("BoKo – Coding Adventure")·핵심 메시지("CODE · PLAY · EXPLORE")가 두부 없이 나온다.
- **N-C10 제품명 키 이름** — WF-02 표는 `core.brand.product`라 적었으나 PS-T13·Queen 지시는 `core.brand.product_name` → `core.brand.product_name`만 둔다. 제안: WF-02 정정.
- **N-C11 BokoLog 개인정보 2차 방어** — 1차는 호출자 책임(경로는 `user://`·`res://`로만, 닉네임 금지 — ADR-0028 결정 5). 더해 BokoLog가 싱크로 넘기기 전에 메시지·data 문자열의 OS 홈 경로 모양(`/Users/<이름>`·`/home/<이름>`·`<드라이브>:\Users\<이름>`·`/Volumes/<이름>`)을 `<home>`·`<volume>`으로 바꾼다(`BokoLog.redact()` — EngineErrorCapture가 엔진 줄을 옮길 때도). 닉네임은 이 계층이 모르므로 못 지운다(LG-T01 검사기가 잡는다).
- **N-C12 시험 파일 위치(소유 범위 때문)** — TEST_PLAN 표의 파일 중 P1-E 소유 폴더에 있는 것: LK-T10 → 표는 `tests/integration/scene/test_scene_transition_leaks.gd`(LK-T01·T03·T05 = P1-E, T08·T09 = P1-D와 같은 파일)이지만 `tests/unit/application/event/test_event_manager.gd`에 두었다. LG-T02 → 표는 `tests/integration/logging/test_log_privacy.gd`(LG-T01 = P1-E)지만 `tests/unit/infrastructure/logging/test_log_privacy_scanner.gd`에 두었다. 판정기(check_required_tests.py)는 파일 위치를 보지 않으므로 R1~R3에 영향 없음. L10N-T01~T04(`tests/unit/localization/test_core_catalogs.gd`)·IT-LO(`tests/integration/localization/test_localization_flow.gd`)는 표 그대로 — P1-E는 IT-LO-01·03·04·06을 같은 파일에 더하면 된다.
- **N-C13 IT-LO-08은 대체 배치로 잰다(화면 아님)** — 기대값 "UX-A03 기하 검사 실패 0"의 UX-A03은 화면 19종 × 해상도 × 배율 × 언어 순회(창 모드 포함)인데 Phase 1 단계 1에는 화면이 없다(P1-E). 그래서 `test_pseudo_locale_xx_no_overflow`는 의사 로케일 `xx`를 실제 TranslationServer로 켜고, Core 키마다 **와이어프레임 상자**(WF-02 메뉴 버튼·WF-11 탭·카드·WF-14 확인 상자·토스트·로딩·WF-10 일시정지 — 크기 토큰 §7.4)에 동봉 글꼴로 넣어 1줄 폭(버튼·칩·탭은 85% 축소 허용 §9.1)·여러 줄 줄 수를 잰다(ko·en 실제 문장도 같은 상자로 대조). **화면 기하 검사를 대신하지 않는다** — P1-E가 화면을 만들면 같은 `register_pseudo_locale()` + `set_locale("xx")` 경로로 실제 화면 순회를 더해야 한다(Queen 결정 요청). 이 시험이 찾은 것 2건: ① 제품명·핵심 메시지 같은 **모든 로케일에서 같은 고정 문자열**을 1.4배로 늘리면 로고 상자(720 px, 40 px)를 넘는다(741 px) — 번역으로 길어지지 않는 문자열이라 xx에서도 원문 길이로 잰다(실제 438 px, §9.3 L-5 허용 목록과 같은 생각). ② **토스트**: WF-14 §2 상자 640×80(글 폭 544 px, 24 px)에 §1.3 en 상한 52자를 넣으면 이미 약 549 px로 1줄을 넘는다(실측 — `core.ui.toast.save_failed` en 43자 = 454 px로 1줄, xx = 742 px). 80 px 높이는 24 px × 1.45 줄 높이로 2줄을 담으므로 상자를 "2줄"로 쟀다. 제안: UI_UX_SPEC §1.3 토스트 "1줄"을 "≤ 2줄"로 하거나 en 상한을 45자 안팎으로(WF-14와 맞춤). 또 WF-14의 저장 실패 토스트 ko 문장 "저장이 잘 안 됐어요. 어른에게 알려 주세요."는 25자로 §1.3 토스트 ko 상한 24자를 1자 넘는다(정본 문장을 그대로 넣었다 — 글자 수 검사 UX-A07은 Phase 3).
- **N-C14 새 tools 파일 3개(i18n 검사·개인정보 검사)** — 지시대로 기존 tools 파일은 고치지 않고 새로 만들었다: `tools/development/i18n_check.gd`(C4가 자동 실행), `tools/development/i18n_check_rules.json`(ADR-0008 결정 6 "검사 설정 파일의 exceptions" — 비어 있음), `tools/development/privacy_scan.gd`(LG-T02 검사기 — TEST_PLAN이 위치를 정하지 않아 지시대로 tools/development). i18n_check 판정 세부: StringName·NodePath 리터럴(`&"…"`·`^"…"`)은 ID로 보고 뺀다 · 속성 대입은 식의 **맨 바깥** 리터럴만(호출 인수·사전·배열 안은 그 호출의 규칙으로 — `text = tr("key").format({"path": …})`의 사전 키·값은 표시 문자열이 아님) · 호출 규칙은 그 호출 괄호 바로 안의 인수만 · `func set_text(` 같은 정의 줄은 호출이 아님 · 지역 변수 `var text = "…"`도 `text =`로 잡힌다(정적 검사의 한계 — 표시 지점 이름을 지역 변수로 쓰지 말 것).
- **N-C15 다른 작업자 코드와 L10N-T03** — L10N-T03(`test_referenced_keys_exist`)은 `core/**`·`presentation/**`의 `core.*` 키 모양 문자열 리터럴(자산 키 접두 제외)·씬 표시 속성·`core/data/**` JSON의 `*_key(s)` 값이 ko·en 카탈로그에 모두 있는지 본다. 병합 뒤 B·D·E 코드가 카탈로그에 없는 키를 쓰면 이 시험이 실패한다(의도). 미리 넣은 키: `core.parent.save_conflict`(SM-8), `core.ui.toast.save_failed`, `core.ui.notice.already_running(.hint)`(LK-5), `core.ui.notice.read_only`·`recovered_backup`·`created_after_corrupt`(WF-14 §4 — SaveLoadResult 상태별 안내), `core.ui.notice.boot_failed(.retry/.log_hint)`. 새 키는 ko·en 둘 다 같은 커밋에 넣어야 L10N-T01도 통과한다.
- **N-C16 영어 슬로건은 임시안** — `core.brand.slogan`(en) = WF-01의 임시 영문안 "Make it with code, learn it on an adventure!"(OD-20·Q-12 미결정). en 카탈로그 `note`에 TODO를 적었다. WF-01대로 정해지기 전에는 en 화면에서 슬로건 줄을 숨기는 것이 P1-E 몫.

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 수정 전) | `CI_VERDICT RESULT: PASS failed_checks=0` · 108 testcase · T1 = `I18N_CHECK:n/a(due P1)` |
| `curl` google/fonts `ofl/jua`(커밋 고정) · `Pretendard-1.3.9.zip` → `shasum -a 256` | `assets/THIRD_PARTY.md` 표 값 그대로(Jua 2,119,352 B `769677ae…`, zip 47,304,526 B `04be351a…`, Regular 1,574,352 B `3ffbacde…`, Bold 1,576,660 B `2e91915f…`). 글꼴 합계 5,270,364 B |
| `tools/ci/check_scripts.gd` · `tools/ci/check_layers.sh`(코드 1차 뒤) | `CHECK files=94 errors=0` · `LAYER_CHECK RESULT: PASS violations=0 files=95`(D-042 예외 그대로 — `load()` 없음) |
| `run_tests.sh --add <P1-C 폴더들>`(첫 실행) | 69 testcase 중 68 통과 · **IT-LO-08 실패 1**(제품명 xx 741 > 720 px, 토스트 xx 742 > 544 px — N-C13 ①②) → 고정 문자열은 원문 길이로·토스트 상자 2줄로 고친 뒤 통과. 그 밖 처음부터 통과 |
| `i18n_check.gd`(실제·견본) | 실제 `I18N_CHECK RESULT: PASS violations=0 files=78` · bad 견본 `FAIL violations=28 files=5`(기대 28줄과 같음) · ok 견본 `PASS violations=0 files=3` |
| `tools/ci/run_ci.sh` | run_id `20261129T055424Z-fd8f71a-g6r0` · **`CI_VERDICT RESULT: PASS failed_checks=0`** · 177 testcase(V6 xml=static=177) · T1 `BRAND_CHECK:PASS; I18N_CHECK:PASS`(C4_i18n 로그 = `I18N_CHECK RESULT: PASS violations=0 files=78`) · L1 files=109 |
| `tools/ci/run_ci.sh --phase 1` | run_id `20261129T055454Z-fd8f71a-p7xt` · FAIL failed_checks=1(**R1만** — required 118, missing 47 = 다른 작업자 몫 SD-T·IT-SL·LK-T01·03·05·08·09·IT-LO-01·03·04·06·LG-T01·ES-T12). **P1-C 몫 9개(IT-LO-05·07·08·L10N-T01~T04·LK-T10·LG-T02)는 missing·failed·not_executed 어디에도 없음**(executed_passed). PS-T11·T13도 이제 통과(통합 suite ≥ 1, `core.brand.product_name` ko·en) |
| 최종 `tools/ci/run_ci.sh`(주석 정리·실제 디스크 이름을 견본 이름으로 바꾼 뒤) | run_id `20261129T055742Z-7c109d4-hvwu` · **`CI_VERDICT RESULT: PASS failed_checks=0`** · 177 testcase · T1 `I18N_CHECK:PASS`(C4_i18n `I18N_CHECK RESULT: PASS violations=0 files=78`) |
| 최종 `tools/ci/run_ci.sh --phase 1` | run_id `20261129T055811Z-7c109d4-m9rs` · FAIL failed_checks=1(R1만, missing 47 = 모두 다른 작업자 몫) · P1-C 몫 9개 missing·failed·not_executed 0 · executed_passed 71 |

### 계획 ID 결과(P1-C 몫) — 어떤 구현으로 통과했나

| ID | 파일 · 함수 | 구현 |
|---|---|---|
| IT-LO-05 | `tests/integration/localization/test_localization_flow.gd` `test_fallback_order` | 실물 LocalizationManager + GodotTranslationAdapter(TranslationServer) + CoreDataLoader(실제 카탈로그). 한쪽 로케일에만 있는 키는 시험용 출처 `fallback_isle`로 넣음. 대역 = MemoryLogSink(경고 단언)·StubPlatform(내부 클래스) |
| IT-LO-07 | 같은 파일 `test_core_catalog_completeness` | 실물(위와 같음) — 등록 뒤 `TranslationServer.translate()`로 ko·en 49키 전부·자리표시자 |
| IT-LO-08 | 같은 파일 `test_pseudo_locale_xx_no_overflow` | 실물 TranslationServer `xx` + 동봉 글꼴, **대체 배치(와이어프레임 상자)** — 화면 아님(N-C13) |
| L10N-T01·T02·T03·T04 | `tests/unit/localization/test_core_catalogs.gd` | 실물 CoreDataLoader·JsonCatalogLoader·i18n_check(같은 프로세스 + CLI 하위 프로세스 1회) |
| LK-T10 | `tests/unit/application/event/test_event_manager.gd` `test_lambda_subscription_probe` | 실물 EventManager — 실측값 고정(N-C07) |
| LG-T02 | `tests/unit/infrastructure/logging/test_log_privacy_scanner.gd` `test_privacy_scanner_selftest` | 실물 검사기 + 합성 견본 로그 |

## Queen 결정 요청

1. **N-C07** — 람다 구독 금지를 계층 검사 규칙으로 올릴지(LK-T10 실측: 해제 뒤 연결이 남는 경우 3가지).
2. **N-C13** — IT-LO-08을 대체 배치로 통과시킨 것을 받아들일지, 아니면 P1-E가 실제 화면 순회를 더할 때까지 "부분 통과"로 볼지. 그리고 UI_UX_SPEC §1.3 토스트 "1줄" ↔ WF-14 상자 폭 불일치(en 상한 52자가 1줄에 안 들어감), 저장 실패 토스트 ko 25자 > 상한 24자.
3. **N-C01** — 어휘 검사기를 하나로: P1-D(또는 P4)의 `StrictJsonScanner`(domain/module/schema)가 생기면 JsonCatalogLoader.lexical_issues()를 그것으로 바꿀지.
4. 정본 표기 정정 제안: N-C01(§10.1 JsonCatalogLoader 위치), N-C02(§5.14.8 실패 코드), N-C05(`⟦⟧` → `【】`), N-C10(WF-02 `core.brand.product`), N-C09(UX-A11 태그를 누가 달지).
5. 글꼴 가져오기 설정은 Godot 기본값 그대로(`allow_system_fallback=true` 포함)다 — 글자 범위 시험은 글꼴 자체 cmap(`has_char`)으로 보므로 영향 없지만, OS 글꼴로 조용히 대체되는 것을 막으려면 테마(P1-E)에서 `allow_system_fallback=false`를 검토.
