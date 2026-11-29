# ADR-0017: 모듈 번역은 메인 TranslationDomain + 출처별 Translation 객체 · 월드 단독 실행은 디버그 전용 개발 런처

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: B2 모듈 시스템 설계자
- **근거 자료**: `docs/module-system/MODULE_SYSTEM.md` §0(E-6), §7, §8, `DATA_MODEL.md` §3·U-DM-16, `ARCHITECTURE.md` §4.2·§4.3·§5.7·U-AR-12, `TECH_SPIKE_REPORT.md` §7.2, ADR-0008·ADR-0009, PRD I-05

## 맥락

### A. 번역 도메인
- D-012·ADR-0008: 모듈 `locales/<locale>.json`을 런타임 `Translation`으로 만들어 TranslationServer에 등록. 키는 `<module_id>.…` 네임스페이스형.
- A1 실측: 모듈별 `TranslationDomain`(`get_or_add_domain`, `remove_domain`)이 동작한다. 단 Control 자동 번역은 노드의 `translation_domain`을 따르며 **UI 연결은 미실측**.
- B2 실측(E-6): 메인 도메인에 출처별 `Translation` 객체를 넣고 `remove_translation()`하면 그 모듈 키만 사라지고 Core 키는 그대로, 다시 넣으면 돌아온다. 같은 로케일·같은 키를 나중에 넣은 객체는 먼저 넣은 Core 문장을 덮지 못했다.
- 월드 카드(모듈 이름 + Core "잠김" 라벨), 미션 패널(모듈 제목 + Core 버튼), 코딩 화면(Core 블록 이름 + 모듈 힌트)처럼 **한 화면에 Core와 모듈 문장이 섞인다**.
- DATA_MODEL U-DM-16·ARCHITECTURE U-AR-12가 B2에게 결정을 넘겼다.

### B. 월드 단독 실행
- 원문 §6 끝: "월드별 독립 실행 및 콘텐츠 검증이 가능해야 한다". PRD I-05 기본안: (1) 개발·테스트용으로 지정 월드 하나만 로드해 바로 실행 (2) 다른 월드가 없어도 그 월드가 동작.
- 유일한 Autoload는 `App`(D-029), 구체 클래스 생성은 Composition Root 한 곳. 아이용 제품에 숨은 개발 기능을 두고 싶지 않다.

## 결정

### A. 번역
1. 모듈 카탈로그는 **TranslationServer 메인 도메인**에 넣는다. `GodotTranslationAdapter`는 **(source_id, locale)마다 `Translation` 객체 하나**를 만들어 참조를 쥐고, `remove_catalogs(source_id)`는 그 객체들만 `remove_translation()`한다. `TranslationDomain`은 쓰지 않는다.
2. 충돌 방지 네 겹: 검증기(`LOC_FOREIGN_KEY`·`LOC_NAMESPACE_MISMATCH`·`LOC_BAD_KEY`) → `module_id` 유일·예약어 → 등록 순서 Core 먼저 → 어댑터가 `<source_id>.` 접두가 아닌 키를 버림.
3. 등록된 모든 모듈의 카탈로그를 **부팅 때 전부** 등록한다(월드맵이 모든 섬 이름을 쓰고, 언어 전환은 즉시). 격리 모듈 카탈로그는 등록하지 않는다.
4. 설정의 언어 목록은 Core 지원 로케일(`ko`, `en`)만. 모듈이 추가 로케일을 지원해도 UI 언어는 늘지 않는다.

### B. 단독 실행
5. **디버그 빌드 전용 실행 인수**(`PlatformPort.get_user_args()`): `--only-module=<id>[,…]`(그 디렉터리만 발견 — 나머지는 읽지도 않음, 필수 의존 자동 포함), `--no-deps`, `--start=world_map|hub|stage:<stage_id>`, `--dev-save=isolated|none`(기본 `isolated` = `user://dev/<module_id>/`), `--unlock-all`(개발 저장에서만), `--module-root=<dir>`.
6. `App`이 인수를 `AppConfig`(새 필드)로 옮기고 Composition Root가 `ModuleServiceOptions`·저장소 구현을 고른다 — 실제 부팅과 같은 코드 경로.
7. 릴리스 빌드는 이 인수들을 무시하고 경고 로그만 남긴다.
8. 콘텐츠 검증 쪽 단독 실행은 `validate_modules.gd --module <dir>`(ADR-0015, MODULE_SYSTEM §9).

## 근거

- 키가 이미 `module_id` 접두로 전역 유일하므로 도메인 분리가 주는 추가 격리가 거의 없다. 반면 도메인 방식은 모듈 문장을 보여 주는 모든 노드에 도메인 지정 책임을 presentation 전체로 퍼뜨리고, Core·모듈 문장이 섞이는 화면에서 틀리기 쉽다. 그 UI 연결은 실측되지 않았다.
- 모듈 단위로 내리는 능력은 두 방식이 같다(E-6, A1 §7.2). `TranslationPort`의 `source_id` 시그니처는 어느 쪽이든 수용하므로 나중에 바꿀 수 있다.
- 단독 실행을 실제 부팅 코드로 하면 "개발 런처에서는 되는데 게임에서는 안 됨"이 없다. `--only-module`이 다른 디렉터리를 읽지조차 않으므로 숨은 모듈 간 결합이 바로 드러난다(독립성 증거). 격리 저장으로 아이의 진짜 저장을 보호한다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 모듈마다 `TranslationDomain` | 위 근거. UI 연결 미실측, 혼합 화면에서 노드별 도메인 지정 부담 |
| 모듈 카탈로그를 월드 진입 때만 등록 | 월드맵·스테이지 선택·보호자 화면이 모든 섬 이름을 쓴다. 크기가 작아(추정 0.3~0.7 MB) 이득 없음 |
| 월드별 별도 실행 파일(PRD I-05 (3)) | 원문이 요구한다고 보기 어렵고 빌드·배포 비용이 큼 |
| 릴리스 빌드에서도 `--only-module` 허용 | 아이용 제품에 숨은 개발 기능·잠금 우회(`--unlock-all`)를 남기지 않는다 |
| 별도 개발 전용 메인 씬 | 실제 부팅과 다른 경로가 생겨 결과를 믿기 어려움 |

## 결과

- 장점: presentation이 번역 도메인을 몰라도 된다. 단독 실행이 실제 부팅과 같은 경로. 독립성 테스트(MT-006·MT-007)가 같은 옵션을 쓴다.
- 단점: 메인 도메인 하나에 모든 키가 있으므로 격리는 접두 규칙·검증기에 기댄다. 카탈로그가 매우 커지면(external 다수) 메모리 재검토 필요.
- 재검토 조건: ① 측정상 카탈로그 메모리가 문제일 때 ② external 모듈에 접두 이상의 격리가 필요할 때.
- 후속: `GodotTranslationAdapter.add_catalog`의 접두 필터(Phase 1), `AppConfig` 필드·인수 해석(Phase 1, ARCHITECTURE 변경 제안 AP-6), `tools/development/run_world.sh`(Phase 4).

## 관련 REQ·문서

- REQ-L10N-001·002·004·005·901·902, REQ-MOD-014·015·016, REQ-PROC-153
- BRIEF D-012·D-029 / DATA_MODEL §3·U-DM-16 / ARCHITECTURE §4.2·§4.3·§5.7·U-AR-12 / ADR-0008·ADR-0009 / TECH_SPIKE_REPORT §7.2 / MODULE_SYSTEM §7·§8

## 개정 이력

- 개정(2026-11-28, 수정 라운드 1 F5 — 결정 유지): 결정 A(메인 도메인 + 출처별 `Translation`)는 BRIEF **D-034**로 승격됐고 PRD v0.2가 **REQ-L10N-903**으로 발급했다. DATA_MODEL v0.3 §3·ARCHITECTURE v0.3 §5.7이 U-DM-16·U-AR-12를 해소로 적는다.
- 개정(2026-11-28, 수정 라운드 1 F5): 결정 5·6의 인수는 ARCHITECTURE v0.3 §4.2 **`AppConfig`** 필드(`module_filter`·`include_filter_dependencies`·`start_route`·`dev_save`·`dev_unlock_all`·`module_roots`)에 맞춘다 — 결정 5의 `--dev-save=isolated|none`(기본 `user://dev/<module_id>/`)은 **`--dev-save`(bool) → `save_root = "user://dev/"`**로 바뀌고, 메모리 전용 저장은 런처 인수가 아니라 테스트 조립(`profile = &"test"`)이 맡는다. `--start`의 기본은 메인 메뉴(`start_route = &""`). "결과 > 후속"의 "ARCHITECTURE 변경 제안 AP-6"은 반영됨(MODULE_SYSTEM §8.1).
- 개정(2026-11-28, 수정 라운드 1 F5 — Queen QD-10, R2-017): 결정 B와 "월드별 별도 실행 파일" 기각은 원문 §6 끝 "월드별 독립 실행"의 **해석**이다(개발용 런처 + 모듈 단독 검증 CLI로 충족, 제품 릴리스에는 월드 단독 시작 기능 없음). 원문이 제품 기능으로도 읽힐 수 있으므로 "사용자 확인 불필요"로 닫지 않고 **PRD §6.2 변경 표의 "확인 권장" 항목**으로 사용자에게 묻는다(MODULE_SYSTEM §8 머리 상자·U-MS-14). 사용자가 제품 기능을 원하면 릴리스에서 `--only-module`만 허용하는 것이 가장 작은 변경이다.
