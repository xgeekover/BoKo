# ADR-0008: 런타임 Translation 로딩 다국어(JSON 카탈로그 → TranslationServer)

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A2 아키텍트
- **근거 자료**: BRIEF D-012, `DATA_MODEL.md` §3, `ARCHITECTURE.md` §5.7, 실측 G-9, `TECH_SPIKE_REPORT.md` §7

## 맥락

- 원문 §11.2: 한국어·영어 초기 지원, 표시 텍스트 하드코딩 금지, "Godot Localization 시스템 또는 별도 Translation Resource 활용". Phase 1 게이트 "다국어 전환 성공".
- 모듈은 import 단계 없이 꽂혀야 한다(원문 §7 Plug & Play). Godot의 CSV/PO 번역은 에디터 import로 `.translation`을 만드는 방식이라 모듈 추가 때 import가 필요하다.
- 실측: JSON → `Translation.new()` → `add_message` → `TranslationServer.add_translation()` → `set_locale` 전환이 동작한다(G-9, A1 §7). 없는 키는 키 문자열 그대로 나온다. 별도 TranslationDomain도 가능하지만 UI 자동 번역 연결은 미실측. 기본 폰트에는 한글이 없다.

## 결정

1. 원문 문장은 JSON 카탈로그(`boko.locale`, DATA_MODEL §3.3): Core는 `localization/<locale>/*.json`, 모듈은 `modules/<id>/locales/<locale>.json`.
2. 부팅 때 `LocalizationManager`가 카탈로그를 읽어 검증(키 규칙·네임스페이스 일치·빈 문자열·길이)하고 `TranslationPort.add_catalog(source_id, locale, messages)`로 등록. 실구현 `GodotTranslationAdapter`는 카탈로그마다 `Translation` 객체를 만들어 `TranslationServer`에 넣는다. 모듈을 빼면 `remove_catalogs(module_id)`.
3. **키 규칙**: 네임스페이스형 최소 3마디(`core.ui.run`, `adventure_island.stage.s01.title`), 모듈은 자기 네임스페이스만. 자리표시자 `{name}`.
4. **대체 순서**: 현재 로케일 → `en` → `ko` → 키 그대로(디버그 빌드는 `⟦key⟧`로 표시). 검증기가 모든 지원 로케일의 키 집합을 비교한다.
5. domain·application은 문장을 만들지 않고 **키 + 인수**만 넘긴다(FailureInfo·ValidationIssue·RewardGrant 등). presentation은 Control의 `text`에 키를 넣고 자동 번역, 인수가 있으면 `tr(key).format(args)`.
6. **하드코딩 검사 — 범위 정본(개정 2026-11-29, R2-019)**: `tools/development/i18n_check.gd`(자립 SceneTree 스크립트, 표식 줄 `I18N_CHECK RESULT: PASS|FAIL violations=<n>`)가 CI C4에서 매번 돌고, 위반 1건이라도 있으면 **오류**(경고 단계 없음, REQ-L10N-003). UI_UX_SPEC §9.3 L-1은 이 범위를 그대로 인용한다.
   - **대상 파일**: `core/**/*.gd`, `presentation/**/*.gd`, `modules/*/scripts/**/*.gd`(builtin Script Hook), `presentation/**/*.tscn`·`*.tres`, `modules/**/*.tscn`·`*.tres`(모듈 씬의 `Label3D` 등).
   - **표시 지점**(여기에 넘기는 문자열 리터럴만 본다): `.gd` — `text =`·`tooltip_text =`·`placeholder_text =`·`set_text(`·`add_item(`(ItemList·OptionButton·PopupMenu)·`set_item_text(`·`add_tab(`/`set_tab_title(`·`Label3D.text`·`RichTextLabel.text`/`append_text(`/`add_text(`·`AcceptDialog.dialog_text`/`ok_button_text`·`Window.title`·`tr(`/`tr_n(`의 인수·`String.format()`의 틀 문자열, 그리고 파사드 `show_bubble(`·`show_line(`의 키 인수 / `.tscn`·`.tres` — 속성 `text`·`tooltip_text`·`placeholder_text`·`title`·`dialog_text`·`ok_button_text`의 값.
   - **문자열 패턴(위반)**: 그 리터럴(`"…"`·`'…'`·`"""…"""`, `+`로 이어 붙인 조각 각각 포함)이 **키 정규식 `^[a-z0-9_]+(\.[a-z0-9_]+){2,}$`(DATA_MODEL §3.1)에 맞지 않으면 전부** — 언어·글자 종류·낱말 수와 무관(한글 문장뿐 아니라 영어 한 낱말 `"OK"`·`"Run"`·`"Back"`도 위반).
   - **예외(허용 목록)**: 빈 문자열 · 숫자·기호만으로 된 리터럴(`"0"`, `"/"`, `"×"`, `"%d"` 같은 서식만) · `presentation/app/debug/**`(디버그·벤치 빌드 오버레이) · `tests/**`·`tools/**`·`addons/**`(검사 대상 아님) · 표시 지점이 아닌 리터럴(BokoLog·`BokoError.make()`의 개발자용 영어 메시지, ID·`StringName`·경로·JSON 키). 제품명·핵심 메시지도 키(`core.brand.*`)로만 넣는다. 그 밖 예외는 검사 설정 파일의 `exceptions[{file, line_text, reason, approved_by}]`로만 — 코드 주석으로 끄지 않는다(ADR-0003 결정 6과 같은 방식).
   - **한계**: 변수·식으로 만든 문자열(`label.text = name_var`)은 정적으로 못 잡는다 → 의사 로캘 `xx` 화면 순회(UI_UX_SPEC §9.3 L-4)와 전환 검사(L-5)로 보완. 데이터 JSON(stage·world·blocks)의 표시 문구는 `*_key` 필드만 허용하는 스키마 검사(DATA_MODEL §3·MODULE_SYSTEM)가 맡는다.
7. 로케일 전환은 `set_locale()` + `events.locale_changed`; 실행 중인 프로그램에는 영향 없음.
8. 한글 OFL 폰트 동봉은 필수(D-013, A1 §7.3) — 폰트 선택은 B3.

## 근거

- import 없이 런타임 등록이 실측으로 동작하므로 모듈을 넣기만 하면 번역도 따라온다.
- JSON은 사람이 편집·검토하기 쉽고, 검증기·Creator SDK가 같은 형식을 읽는다.
- 키+인수 전달은 도메인을 언어와 분리해 언어 전환이 실행·저장에 영향을 주지 않게 한다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| CSV + 에디터 import(`.translation`) | 모듈 추가마다 import 필요 → Plug & Play에 어긋남. 내보낸 빌드에 새 모듈을 꽂는 경로(향후 external)와 맞지 않음 |
| PO/gettext | 도구 체인 추가, 같은 import 문제 |
| 코드 안 사전(GDScript 상수) | 하드코딩 금지 위반, 번역가가 다루기 어려움 |
| 모듈마다 별도 TranslationDomain | 통째로 내리기 좋지만 UI 노드마다 도메인 지정이 필요하고 연결이 미실측 → B2가 실측 후 선택(U-AR-12). 포트는 어느 쪽이든 수용 |

## 결과

- 장점: import 없는 모듈 번역, 언어 전환 즉시 반영, 누락 키 자동 검출.
- 단점: Godot 에디터의 번역 미리보기 기능을 쓰지 못한다(키가 보임). 대체로 디버그 표기(`⟦key⟧`)와 i18n 검사로 보완.
- 후속 작업: Phase 1에 LocalizationManager·어댑터·i18n_check·로케일 키 집합 비교 테스트. `internationalization/locale/fallback` 값 결정(PRD).

## 관련 REQ·문서

- REQ-L10N-001~006·901·902, REQ-ARCH-022, REQ-MOD-035, REQ-UI-903
- BRIEF D-012·D-013, DATA_MODEL §3, ARCHITECTURE §5.7, TECH_SPIKE_REPORT §7

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): U-AR-12 해소 — 모듈 번역도 **TranslationServer 메인 도메인**에 출처별 `Translation` 객체로 등록하고 별도 TranslationDomain을 쓰지 않는다(D-034, MODULE_SYSTEM §7.3 — 한 화면·한 문장 안에 Core와 모듈 문장이 섞이므로). 대안 표 마지막 줄의 "B2가 실측 후 선택"은 이 결정으로 닫힌다.
- 개정(2026-11-28): 모듈 카탈로그의 `ko`·`en` 누락은 **신뢰 수준과 무관하게 오류**(PRD REQ-MOD-035, DATA_MODEL §3.1) — 자동 번역 fallback이 한 로케일뿐이라 `en`에 키가 없으면 키 문자열이 화면에 보인다. 문장 톤은 D-035(아이 피드백 = 반말 권유형, 버튼 = 짧은 아이 말, 설정·보호자 = 해요체). 자산 키 접두(`core.sfx`·`core.mesh` 등)는 번역 키가 아니다(DATA_MODEL §3.2).
- 개정(2026-11-29, 수정 라운드 1 — 결정 유지·범위 명확화): R2-019 — 결정 6의 하드코딩 검사 범위를 "한글·공백 포함 문장"에서 **표시 지점에 넘기는 리터럴 중 키 정규식에 맞지 않는 것 전부**(영어 한 낱말 포함)로 명확히 하고, 대상 파일·표시 지점(`Label3D.text`·`RichTextLabel.append_text`·`AcceptDialog.dialog_text`·`Window.title`·파사드 `show_bubble`/`show_line` 포함)·예외·한계를 적었다. 이 결정이 범위의 정본이고 UI_UX_SPEC §9.3 L-1이 같은 범위를 인용한다. 위반은 경고가 아니라 오류. 카탈로그 읽기 경로 = 새 포트 `CoreDataPort`(ARCHITECTURE §5.14.8), `LocalizationManager` 공개 API = ARCHITECTURE §5.14.8.
- 개정(2026-11-29, 좁은 재검증 V1 대응 — 결정 유지·표기만, ARCH_REVIEW §7 AR3-205): 결정 6 예외 목록의 "Logger"를 BoKo 로거의 새 이름 **`BokoLog`**로 고쳤다(Godot 4.5+ 네이티브 `Logger`와 겹침 — ADR-0028 개정).
- 정정(2026-11-29, Phase 1 정본 동기화 P1-F — 결정 유지·표기만): 결정 4·결과의 디버그 표기 꺾쇠 `⟦key⟧`(U+27E6·27E7)는 실제로 **`【key】`**(U+3010·3011)로 표시한다 — 동봉 글꼴 Jua·Pretendard 둘 다 `⟦⟧` 글리프가 없어 두부·OS 대체 글꼴로 보였다(P1-C cmap 실측, D-044 D44-5 시스템 대체 끔). "없는 키를 디버그에서 눈에 띄게 감싼다"는 결정 내용은 그대로.
