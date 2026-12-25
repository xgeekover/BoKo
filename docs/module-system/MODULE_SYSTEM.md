# BoKo MODULE_SYSTEM — 월드 모듈 시스템 설계 (v0.7.29, 그림 다듬기 — 네 모듈 1.1.1 = G-1′ 한 번(D-198); v0.7.28 모듈 대장과 출시 고지 글(D-182); v0.7.27 Phase 8 — 모듈 글꼴 = 오류(D-180); v0.7.26 Core 0.3.5 한 번 올림(D-176); v0.7.25 단계 0 — 10.3절 "Phase 8" 판 규칙 · Core 0.3.4 동결 · 릴리스 builtin 프로필)

| 항목 | 내용 |
|---|---|
| 목적 | 원문 §7이 "가장 중요한 확장성 요구사항"이라고 한 **Plug & Play 월드 모듈**의 생명주기·검증·격리·등록·로드·다국어·단독 실행·검증 CLI·새 월드 추가 절차·모듈 테스트를 Phase 1~5 구현의 계약으로 확정한다 |
| 범위 | 절차·규칙·오류 코드·API 시그니처. **스키마(필드·타입)는 `DATA_MODEL.md`가 정본**이며 여기서는 절 번호로 인용만 한다. 블록·메커닉의 실행 의미는 `CODING_ENGINE.md`(B1), 스테이지 수치·월드 내용은 `GAME_DESIGN.md`(B3), 화면 표시는 `UI_UX_SPEC.md`(B4), 테스트 실행 계획은 `TEST_PLAN.md`(B5)가 정한다 |
| 작성 | B2 모듈 시스템 설계자 · 2026-11-28 · 상태 **Proposed** · 수정 라운드 1(F5, 2026-11-28): DATA_MODEL·ARCHITECTURE **v0.3** 기준으로 역방향 정합(§14.7) · **수정 라운드 2**(G1, 2026-11-29 — 독립 아키텍처 검토 `docs/_shared/review/ARCH_REVIEW.md` 대응, Queen QD-14: v0.4) · **수정 라운드 2-보충**(G3, 2026-11-29 — R3 재검증 `ARCH_REVIEW.md` §6 AR3-101·102: v0.5) · **좁은 재검증 대응**(G4, 2026-11-29 — `ARCH_REVIEW.md` §7 AR3-201·203·205: v0.6) · **Phase 1 정본 동기화**(P1-F(Queen 배정), 2026-11-29 — `docs/phase-reports/PHASE1_DOCSYNC.md`: v0.7) · **Phase 1 수정 라운드 정본 반영**(P1-H(Queen 배정), 2026-11-29 — 코드 이름·개수 불변, `PHASE1_DOCSYNC.md` §4: v0.7.1) · **Phase 2 정본 동기화**(P2-H(Queen 배정), 2026-12-05 — 코드 이름·개수·케이스 수 불변, `docs/phase-reports/PHASE2_DOCSYNC.md`: v0.7.2) · **Phase 4 착수 계약**(P4-S(Queen 배정), 2026-12-08 — Queen D-074, 코드 이름·개수 157·케이스 수 163 불변: v0.7.4) · **Phase 4 단계 6 보안·로드 경로 + 정본 동기화 MS 몫**(P4-FS(Queen 배정 D-086·D-087), 2026-12-09 — 코드 이름·개수 157·케이스 수 163 불변: v0.7.7 · Queen 결정 Q-FS1 `.DS_Store` 예외: v0.7.8) · **Phase 4 단계 6 마지막 정본 문구**(P4-FD(Queen 배정 D-088), 2026-12-09 — 9.5절 C0b 예외 한 줄, 코드 이름·개수·케이스 수 불변: v0.7.9) · **Phase 5 착수 계약**(P5-S(Queen 배정), 2026-12-11 — Queen D-094·D-095 단계 0: G-1·**G-1′**·G-3 문구 · 동결 규칙 · 새 MT-165(JSON Schema 내보내기) · MT-007 허용 차이 · MT-163 `--trust builtin` · MT-170 = 비교기 시험 · OD-33 승인 문구 · 새 선택 필드의 코드 표(새 코드 없음) — 코드 이름·개수 157 불변, 케이스 수 163 → **164**: v0.7.10) · **v0.7.11**(2026-12-12, P5-V 단계 1a — Queen D-097): 새 선택 필드 검증 · 해금 사슬 세트 검사(`REF_UNLOCK_TARGET_MISSING`의 `details.reason` 갈래 `not_defined`·`out_of_range` — 새 코드 없음, 157 그대로) · `--export-schema` 구현과 저장소 사본(이 문서 3.4.4·5.2·9.2·13.1절 해당 줄) · **v0.7.12**(2026-12-12, P5-T 단계 1a — Queen Q-T1·N-T02): 10.3절 G-1 게이트 목록 파일 · CU 단계 · G-3 PR 단계(한도 6000 s) · 예제 문장 정정 — 코드 이름·개수 157 · 케이스 수 164 불변 · **v0.7.13**(2026-12-12, P5-I0 단계 1.5 — Queen D-098): 3.4절 `fog_reveal`·`presentation` 모르는 키 경고 · 2.2절 W2·W3 학습 범주 — 코드 이름·개수 157 · 케이스 수 164 불변 · **v0.7.18**(2026-12-13, P6-S 단계 0 — Queen D-111·D-112): 3.4절 `hub.collectibles` 코드 표(새 코드 없음) · 10.3절 "Phase 6" 줄(Core 0.3.0 → 태그 → G-1′) · 12.3절 기존 MT 행에 바람방울 경우 덧붙임 — 코드 이름·개수 157 · 케이스 수 164 불변 · **v0.7.19**(2026-12-13, P6-ID 단계 1.5 — Queen D-115: 3.4절 런타임 `REF_MARKER_WRONG_TYPE`(바람방울 마커) · 6.2절 미션 시작 컷신 차례 — 코드 이름·개수 157 · 케이스 수 164 불변, 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`) · **v0.7.20**(2026-12-14, P6-ID2 단계 6 — Queen D-116: 3.4절 · 3.6.3절 `theme.music`의 Core 키 `core.music.*`(CR-I0-10 · BUG-0065) · 6.2절 미션 끝 차례(N-EX-08) — 코드 이름·개수 157 · 케이스 수 164 불변, 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`) · **v0.7.21**(2026-12-18, P6-I1 단계 6 통합 — Queen D-120: 2.1절 모듈 자산 대장 `third_party.md`(선택) · 3.4절 · 3.8절 `LOC_BAD_VALUE` 글 안 표시 꼴 — 코드 이름·개수 157 · 케이스 수 164 불변) · **v0.7.22**(2026-12-19, P7-S(Queen 배정) Phase 7 단계 0 — Queen D-127 Q-PB-5 · 사용자 D-128: 10.3절 "Phase 7" 판 규칙 — Core 0.3.3 PATCH 태그 한 번 · `minimum_core_version` 0.3.0 그대로 — 코드 이름·개수 157 · 케이스 수 164 불변, 반영표 `docs/phase-reports/PHASE7_NOTES_S.md`) · **v0.7.23**(2026-12-19, P7-O3(Queen 배정) Phase 7 단계 1 — BUG-0088: 2.1절 트리 · 최상위 허용 항목의 제작 메모 · 크레딧 · 라이선스 파일 이름을 소문자 `readme.md` · `credits.md` · `license.txt`로 — 같은 절 이름 규칙 `FILE_BAD_NAME`과 맞춤, 대문자 이름은 지금처럼 오류 · 검증기 허용 목록 같이 고침 — 코드 이름·개수 157 · 케이스 수 164 불변, 반영표 `docs/phase-reports/PHASE7_NOTES_O3.md`) · **v0.7.24**(2026-12-21, P7-T2(Queen 배정) Phase 7 단계 6 — Queen D-155 · Q-S-12: 10.3절 Phase 6 1번 태그 이름을 실제 꼴 `core-v0.3.0`으로 · Phase 7 줄에 0.3.3 태그 · 단계 6 0.3.4 PATCH — 코드 이름·개수 157 · 케이스 수 164 불변, 메모 `docs/phase-reports/PHASE7_NOTES_T2.md`) · **v0.7.25**(2026-12-22, P8-S(Queen 배정) Phase 8 단계 0 — Queen D-166 · 사용자 D-165 · D-167 U-P8-1: 10.3절 "Phase 8" 판 규칙 — Core 0.3.4 동결 · 필요할 때만 0.3.5 PATCH 한 번 · 모듈 데이터 그대로 · 릴리스 builtin 프로필(D-034) — 코드 이름·개수 157 · 케이스 수 164 불변, 반영표 `docs/phase-reports/PHASE8_NOTES_S.md`) |
| 관련 문서 | `docs/_shared/BRIEF.md`(D-008 개정·D-009·D-012·D-022·D-029·D-030·D-031·D-033·D-034, §5, §8), `docs/_shared/ORIGINAL_SPEC.md`(§4.1-C, §6 끝, §7, §14 Module Test), `docs/architecture/DATA_MODEL.md` v0.3(§1·§2·§3·§6·§7·§8·§9·§13), `docs/architecture/ARCHITECTURE.md` v0.3(§3.2·§3.3·§4.2·§4.5·§5.5·§5.7·§5.9·§5.12·**§5.13**·§6.1·§6.2·§7.3·§10·§11.2·§13), `docs/architecture/TECH_SPIKE_REPORT.md`(§6·§7·§8), `docs/coding-system/CODING_ENGINE.md`(§2.8 모듈 검증기와의 계약·§4 ProgramValidator·§6.7·§7.1·§8·§12) + `blocks.catalog.json`(30블록), ADR-0002·ADR-0006·ADR-0008·ADR-0011, 이 문서의 ADR-0015·ADR-0016·ADR-0017, 예제 `docs/module-system/examples/` |
| 관련 REQ ID (PRD §0.2) | **주 담당**: 모듈 영역 REQ-MOD 전부(001~048, 901~911 — ID별 절은 부록 A), REQ-WORLD-018, REQ-TEST-010·013~018·902(모듈 부분), REQ-PROC-009·104 / **부 담당**: REQ-WORLD-001·004·007·010·013·903, REQ-L10N-001·002·901·902·903, REQ-ARCH-001·009·010·011, REQ-PROC-151~154, REQ-SAFE-801·901 / 절마다 머리에 다시 적는다. Must REQ별 다루는 절 = 부록 A(REQ 추적표) |
| 반영한 BRIEF | D-008 개정(Optional Scripts 조건부 실행 → §6), D-009(발견·격리 → §1·§4), D-012(모듈 `locales/` → §7), D-021(기준 해답 → §3.7), D-022(semver → §5.4), D-023(외부 링크·네트워크 없음 → §3·§13), D-026(실패 압박 완화 → §4.4), D-029(Autoload `App` 하나 → §5·§8), D-030(씬 스크립트 금지·unlock은 world.json → §2·§3.6), **D-030 개정(v0.4 — 실행 가능한 데이터 금지 → §3.6.2·§3.6.2a·§6.1, Queen QD-14)**, §8 스파이크 함정 전부(R3 실측 포함 — E-12) / **v0.5**: R3 재검증 실측 R3-E4·E5(`ext_resource`는 uid가 path보다 우선 → §3.6.2 ①·②-2·④·⑤·⑥, E-14~E-16) |
| 미결정 2건 결정 | **U-DM-10** JSON 중복 키 검사의 부팅 실행 → §3.5.4 (결정: 디버그 빌드·external은 부팅에서도, 릴리스 builtin은 CI에서만) · **U-DM-16 / U-AR-12** 모듈 번역의 TranslationDomain → §7.3 (결정: 메인 도메인 + 출처별 `Translation` 객체) |

> **읽는 법**: 표의 `B` = 부팅과 CLI 모두에서 하는 검사, `B*` = 부팅에서는 조건부(§3.2), `F` = CLI·CI 전체 검증에서만, `R` = 런타임(월드 진입·훅 실행)에서. 오류 코드는 한 번 정하면 이름을 바꾸거나 다른 뜻으로 재사용하지 않는다(REQ ID와 같은 규칙 — 테스트·SDK·보고서가 코드를 키로 쓴다).

---

## 0. 이 문서를 쓰기 위해 실측한 사실 (Godot 4.7.2.stable.official.ed1daf0bf, macOS M4, 2026-11-28)

스크래치 프로젝트 `<scratchpad>/B2/godot/p/`(저장소 밖)에서 A1의 격리 실행 도구로 돌렸다. 명령 형식: `docs/architecture/spike/tools/to 60 docs/architecture/spike/tools/g --headless --path <scratchpad>/B2/godot/p --script res://e1.gd -- <mode>` (`to` = 외부 타임아웃, `g` = HOME 격리). 모든 실행이 타임아웃 안에 끝났다. M4는 저사양 기준 기기가 아니므로 시간 값은 **상대 비교용**이다.

| # | 확인 | 결과 | 이 문서에 준 영향 |
|---|---|---|---|
| E-1 | 외부 스크립트(`ext_resource type="Script"`)를 가진 `.tscn`을 `ResourceLoader.load()`만 하고 **인스턴스화하지 않음** | 스크립트의 `static func _static_init()`이 **로드 순간 실행됨**(`SIDE_EFFECT_STATIC_INIT_RAN` 출력). `_init()`은 `instantiate()` 때 실행 | **"로드 = 코드 실행"**. ARCHITECTURE U-AR-05(추정)를 실측으로 확인 → 부팅 검증은 모듈 씬·스크립트를 로드하지 않는다. external은 텍스트 검사 전에 절대 로드하지 않는다(§3.6) |
| E-2 | 씬 안에 **내장 스크립트**(`[sub_resource type="GDScript"]`)를 가진 `.tscn`을 로드 | 역시 `_static_init` 실행 | 내장 스크립트도 금지 대상(D-030)이며 텍스트로 찾아야 한다 |
| E-3 | `.gd` 파일 자체를 `ResourceLoader.load()` | `_static_init` 실행 | 훅 스크립트 로드(S-5·S-6 검사)는 부팅이 아니라 **월드 진입 시 ModuleScriptLoader** 또는 CI에서만(§6.3) |
| E-4 | `ResourceLoader.get_dependencies(path)` | 외부 스크립트 경로·**없는 텍스처 경로**까지 돌려주고 아무것도 실행하지 않음. 내장 스크립트는 목록에 없음. 호출당 약 51 µs | 부팅에서 씬의 외부 의존(스크립트·모듈 밖 경로·누락 파일)을 **로드 없이** 검사(§3.6) |
| E-5 | 의존 텍스처가 없는 씬을 로드 | `load()`는 **non-null**(오류 로그만) · `SceneState`로 노드 이름·경로를 읽을 수 있음 · 부모가 다르면 같은 이름 노드 2개 허용 | "로드 성공"을 존재 증명으로 쓰지 않는다 → 의존마다 `ResourceLoader.exists()`. 마커 이름 **유일성**을 따로 검사(`REF_MARKER_NOT_UNIQUE`) |
| E-6 | 메인 도메인에 출처별 `Translation` 객체를 넣고 `remove_translation()`·재등록 | 모듈 키만 사라졌다가 다시 나타남, Core 키 영향 없음. 같은 로케일·같은 키를 **나중에 넣은** 객체는 먼저 넣은 Core 문장을 덮지 못함 | §7.3 결정(메인 도메인)의 근거. Core를 먼저 등록하면 덮어쓰기 방어가 한 겹 더 생긴다(검증기 `LOC_FOREIGN_KEY`가 1차 방어) |
| E-7 | Godot `JSON.parse` 관대함 추가 확인 | 거부: `//`·`/* */` 주석, **UTF-8 BOM**, 문서 뒤 군더더기, `NaN`, 작은따옴표 / 허용: **끝 쉼표·중복 키**(A1), **앞자리 0 숫자 `01`**, 지수 `1e2`(→100.0) | 어휘 검사 목록 = 중복 키·끝 쉼표·비표준 숫자·깊이. BOM은 Godot도 거부하지만 원인이 보이게 별도 코드(`JSON_BOM`) |
| E-8 | 어휘 검사기 시제품(`<scratchpad>/B2/godot/p/lex.gd`, 바이트 단위 + `PackedByteArray.find`로 문자열 건너뛰기)의 정확성 | 결함 파일 2개에서 중첩 객체 안 중복 키·이스케이프된 키 `"g\"h"` 중복·배열/객체 끝 쉼표·`01`을 모두 찾고, 문자열 안 `},]`·`"` 같은 함정에서 **오탐 0** | 같은 알고리즘을 `core/domain/module/schema/strict_json_scanner.gd`로 옮긴다(§3.5) |
| E-9 | 어휘 검사 비용(최선 5회, M4) | ① 스테이지 10개 + 로케일 2개 = **443 KB**(구조가 많은 파일): `JSON.parse` 3.4 ms, 어휘 검사 **18.6 ms(5.4배)** ② 로케일 하나 **863 KB**(문장 위주): parse 5.6 ms, 검사 5.5 ms(1.0배). 파일 읽기는 0.4 ms 미만 | §3.5.4 결정의 근거: 부팅 검증 중 가장 비싼 단일 검사. 4개 월드 ≈ 0.8~1.8 MB면 M4 30~75 ms, 저사양 3~5배 가정 시 0.1~0.4 s(**추정**) |
| E-10 | 존재 확인 비용 | `ResourceLoader.exists` 4.7 µs, `FileAccess.file_exists` 2.3 µs, `ResourceLoader.list_directory`(항목 5개) 230 µs. `.json`도 `ResourceLoader.exists()`가 true | 부팅 참조 검사는 무시할 만한 비용 → 파일·자산 존재 검사는 모두 `B` |
| E-11 | 예제 모듈 `sky_garden`을 스크래치 프로젝트 `res://modules/`에 복사해 `--import` 후 검사 | 허브 씬 로드·마커 3개·의존 0, 썸네일 가져오기, JSON 6개 파싱·어휘 문제 0. 잘못된 예 01은 **Godot가 오류 없이 받아** `module_version`을 뒤 값 `0.2.0`으로 바꿈 | §13.3 대조 결과 |
| E-12 (R3-E1·E2, 독립 검토 실측 2026-11-29) | **스크립트가 하나도 없는** `.tscn`(AnimationPlayer `autoplay` + `method` 트랙 `NodePath("/root/Victim")`·`set_meta`, AnimationTree 전이 `advance_expression = "get_node('/root/Victim').set_meta(…)"`)을 `load()`·`instantiate()`·트리에 붙이기 | 씬 밖 노드의 메서드가 **호출됐다**(두 경로 모두). `Expression`은 `OS`·`Engine` 이름은 못 쓰지만 `get_tree().root.get_node(…)`·`get_tree().quit()` 같은 메서드 사슬은 실행한다. 저장된 텍스트에 `GDScript`·`type="Script"`·`script = `가 없어 v0.3 텍스트 검사를 **통과**했다 | **"스크립트 없음 ≠ 코드 없음"** → 씬 규칙에 실행 가능한 데이터 금지(§3.6.2, D-030 개정·Queen QD-14) |
| E-13 (G1, 수정 라운드 2) | 같은 씬(+ `[connection]` 1개)을 `load()`만 하고 `PackedScene.get_state()`로 훑기 — 인스턴스화·트리 부착 없음 | `SceneState`가 노드 타입·`NodePath` 속성(`anim_player = ../AP`, 상대)·연결 수(1)를 주고, 속성 값인 `AnimationLibrary`→`Animation.track_get_type()`이 `TYPE_METHOD`(5)와 트랙 경로 `/root/Victim`을, `AnimationNodeStateMachine.get_transition(i).advance_expression`이 식 문자열을 준다. 그동안 씬 밖 노드의 표지는 **바뀌지 않았다**(로드만으로는 트랙·식이 돌지 않음) | 바이너리 builtin 씬(F)과 월드 진입 재확인(R)은 로드 후 `SceneState`·`Animation` API로 같은 규칙을 검사한다(§3.6.2 ④·⑤) |
| E-14 (R3-E4·E5 + G3, 수정 라운드 2-보충 — 스크래치 `<scratchpad>/G3/p1/`) | `.tscn`의 `[ext_resource … uid="<A의 uid>" path="<B>"]` — uid와 path가 **다른 파일**을 가리킴. `ResourceLoader.get_dependencies()`의 반환 형식, `ResourceUID` API, 등록되지 않은 uid | Godot는 **uid를 우선**한다 — 붙는 스크립트·인스턴스되는 씬 = uid의 파일(R3-E4: presentation 씬에 infrastructure 스크립트가 붙음. R3-E5: 모듈 씬 텍스트·의존 목록에는 모듈 안 `prop.tscn`만 보이는데 실제로는 Core 씬이 인스턴스되고 그 `_ready()`가 씬 밖 노드에 표지를 남김). `get_dependencies()`는 uid가 있으면 `"<uid>::<type>::<path>"`(3조각, path = 적힌 글자 그대로), 없으면 `"<path>"` 하나 → **로드 없이** `ResourceUID.text_to_id()`·`has_id()`·`get_id_path()`(4.7은 `uid_to_path()`도 있음)로 uid를 풀어 path와 비교할 수 있다. 등록되지 않은 uid는 경고 `invalid UID … using text path instead` 뒤 path를 쓴다. 같은 id가 다른 글자로 적힐 수 있다(`uid://b3r3core0test1` → 정규형 `uid://xke8uoyr5sps`) → 비교는 정수 id로 | §3.6.2 ①: 의존 대상 = uid를 먼저 푼 실제 파일, uid ≠ path·풀 수 없는 uid = `SECURITY_SCENE_UID_MISMATCH`(B). ④·⑤ 인스턴스 재귀 검사(AR3-101) |
| E-15 (G3) | 모듈 폴더를 `cp -R modules/w modules/w2`로 복사하고 씬의 경로만 `res://modules/w/` → `w2/`로 바꾼 뒤 `--import` | `UID duplicate detected between …w2… and …w…` **경고만** 나고 파일은 그대로. 겹친 uid는 **복사본**을 가리키게 되고 원본 `w`의 파일은 uid를 잃어(`get_resource_uid() == -1`) **원본 `w/hub.tscn`이 복사본 `w2/prop.tscn`을 인스턴스**한다(어느 쪽이 이기는지는 스캔 순서. **v0.6 정정 — ARCH_REVIEW §7 V1-E3·AR3-203**: v0.5의 "원본·복사본 둘 다 오염"은 틀렸다. 겹친 uid는 스캔 순서상 **뒤** 경로가 가져가고 **앞** 경로 모듈의 참조만 그리로 간다 — 불일치는 언제나 **한쪽**에만 난다. 이 견본 `w`/`w2`는 원본 `w`, V1의 `sky_garden_min`/`sky_copy`는 복사본 `sky_copy`가 다른 쪽을 가리켰다). 복사본의 `uid="…"`(씬 머리·`ext_resource`)·`*.uid` 파일·`.import`의 `uid=` 줄을 지우고 다시 `--import`하면 경고 0, 원본은 제 uid로 돌아오고 복사본은 path로 참조, 스크립트 `.uid`·`.import` uid는 새로 생긴다(헤드리스 가져오기는 `.tscn`에 새 uid를 써 넣지 않는다 — path 참조로 동작). **(v0.7.7 — N-M16)** 가져온 자산(썸네일 등)이 있는 사본을 이미 한 번 가져왔다면 uid를 끊은 뒤 **첫** `--import`는 편집기 파일 캐시의 옛 uid로 겹침 경고를 한 번 더 내고 새 uid를 붙인다 — 두 번째부터 0. 겹침 경고 수 = 겹친 파일 × 2(머리 uid 씬 2 + 가져온 썸네일 1 → 6) | §10.1 "1-b uid 끊기" 단계, MT-194 |
| E-16 (G3, AR3-102) | 리그(`Skeleton3D`·`Skin`)·카메라·방향광·애니메이션을 담은 `.glb`(`GLTFDocument`로 만든 견본)를 `--import` 후 `PackedScene.get_state()` | 노드 = `Node3D`·`Skeleton3D`·`MeshInstance3D`(`skin`, `skeleton = ..`)·`Camera3D`·`DirectionalLight3D`·`AnimationPlayer`, 리소스 = `ArrayMesh`·`Skin`·`AnimationLibrary`(→ `Animation` 회전 트랙 경로 `Skeleton3D:tip` — `:` 뒤는 **뼈 이름**), 연결 0. **`get_dependencies()` = `[]`**(가져온 씬은 내용을 안에 담는다) → 부팅(B)·텍스트(B*) 검사는 `.glb` 속을 볼 수 없다. `.import`의 `nodes/root_script=null`·`import_script/path=""` 기본 | §3.6.2 ④·⑤가 인스턴스된 가져온 씬을 재귀로 검사(유일한 단계), §3.6.2a에 `Skeleton3D`·`BoneAttachment3D`·`Skin` 추가, 카메라·방향광은 계속 거부 + §10.1 5단계 작성 안내 |

A1·A2가 이미 확인해 이 문서가 그대로 따르는 사실: 나열은 `ResourceLoader.list_directory()`(내보낸 빌드의 `DirAccess`는 `.import`/`.remap` 이름), 원시 JSON은 `FileAccess`, `JSON.get_error_line()`은 0부터(+1), `load(path).new()`는 추상 클래스도 생성(→ `is_abstract()`), 깨진 스크립트의 `load()`도 non-null, `--import` 전 `class_name` 미해석, headless 실패가 exit 0·무한 대기(→ 외부 타임아웃 + 표식 줄 판정).

---

## 1. 모듈 개념과 생명주기

관련 REQ: REQ-MOD-001·002·014·022·023·046·903·904·905, REQ-ARCH-010·011, REQ-WORLD-018

### 1.1 개념

| 용어 | 뜻 |
|---|---|
| 모듈(World Module) | `modules/<module_id>/` 디렉터리 하나. v1의 `content_kind`는 `world`뿐이므로 **모듈 하나 = 월드 하나**, `world_id = module_id`(DATA_MODEL §8) |
| 모듈 소스(Module Source) | 모듈 디렉터리를 내놓는 곳. `ModuleSourcePort`(ARCHITECTURE §5.5) 구현 하나 = 소스 하나. v1 제품 빌드는 **builtin 소스 하나**(`ResModuleSource("res://modules")`)만 쓴다(REQ-MOD-903 "v1은 builtin만 로드"). external 소스(`user://modules`)는 설계·테스트만 한다 |
| 신뢰 수준(trust) | **출처가 정한다**: builtin 소스 = `builtin`, external 소스 = `external`. manifest `trust_level`은 선언일 뿐이고 출처보다 높으면 오류(`SECURITY_TRUST_ESCALATION`, DATA_MODEL §9.2) |
| 메타데이터 | JSON 문서들(manifest·world·stages·locales). 부팅 때 읽어 도메인 모델로 만든다 |
| 자산 | 가져오기(import)된 Godot 리소스(씬·메시·텍스처·오디오)와 builtin 훅 스크립트. **월드에 들어갈 때만** 로드한다 |
| 모듈 기록(ModuleRecord) | 모듈 하나의 상태·파싱 결과·문제 목록을 담는 application 객체(§5.1). 격리된 모듈도 기록은 남는다(보고·보호자 화면용) |

### 1.2 생명주기 단계

```text
[부팅]  발견 Discover → 파싱 Parse → 검증 Validate → 해석 Resolve(의존성) → 등록 Register
[실행]  (월드 진입) 로드 Load → (다른 월드·메인 메뉴) 해제 Unload → (다시 진입) 로드 …
```

| 단계 | 언제 | 누가(ARCHITECTURE 컴포넌트) | 입력 → 출력 | 실패하면 |
|---|---|---|---|---|
| 1 발견 | 부팅, `App.boot()` 안(§6.1 시퀀스) | `ModuleService.discover_all()` → 소스마다 `list_module_dirs()` | 소스 루트 → 후보 디렉터리 목록 | 루트가 없음: 정상(모듈 0개 → 월드맵 빈 상태 안내, §4.4) / 나열 자체가 실패: 그 소스만 건너뛰고 보고에 `source_error` 기록, 다른 소스·게임은 계속 |
| 2 파싱 | 부팅 | `ModuleValidator` → `ModuleSourcePort.read_text()` + `StrictJsonScanner`(§3.5) + `JSON` | 파일 바이트 → `Dictionary` | 그 모듈 `quarantined`(`SIZE_FILE_TOO_LARGE`, `JSON_*`) |
| 3 검증 | 부팅(`BOOT` 프로필) / CLI·CI(`FULL` 프로필) | `ModuleValidator` + `core/domain/module/schema/*` 규칙 | `Dictionary` → 도메인 모델(`ModuleManifest`, `WorldDefinition`, `StageDefinition` …) + `ModuleIssue` 목록 | 오류 1개 이상 → `quarantined`. 경고만 → 통과 |
| 4 해석 | 부팅(모든 모듈의 3단계 뒤) | `DependencyResolver`(domain) | 통과한 모듈 집합 + Core 버전 → 로드 순서 + 상태 | `DEP_*` 오류 → `quarantined`, 필수 의존이 실패 → `disabled_dependency` (§5.4) |
| 5 등록 | 부팅 | `WorldRegistry.register()` → `freeze()`, `LocalizationManager.register_module_catalogs()` | 모델 → 레지스트리 항목 + 번역 카탈로그 | 레지스트리 거부(예: 버그로 같은 ID 두 번) → 그 모듈만 되돌리고 `quarantined`(`ID_DUPLICATE_MODULE`) — 모듈 단위로 **전부 등록하거나 전혀 등록하지 않는다**(§4.2) |
| 6 로드 | 아이가 월드맵에서 섬을 고를 때 | `SceneManager` + `ResourceManager`(범위 `world:<id>`) + `SceneInspector`(마커) + `HookHost`(§6) | `entry_scene`·음악·텍스처 → 허브 노드 트리 | 런타임 진입 실패(씬 로드 실패·마커 없음) → 월드맵으로 돌아가고 그 월드를 **이번 실행 동안 `unavailable`**로 표시, `REF_ENTRY_SCENE_FAILED` 보고. 진행 저장은 건드리지 않는다(§4.3) |
| 7 해제 | 다른 월드 진입·메인 메뉴 복귀·앱 종료 | `AssetLoaderPort.release_scope("world:<id>")`(구현 `ResourceManager`, ARCHITECTURE §5.9·§5.14.6), `HookHost.release_all()` | — | 해제는 실패하지 않는다(참조를 놓을 뿐). 노드 잔존은 REQ-ARCH-013 테스트가 잡는다 |

- **등록 해제(unregister)는 v1에 없다.** 모듈을 넣고 빼는 것은 게임을 다시 실행해서 반영한다(REQ-MOD-023 "게임 재실행만으로"). 실행 중 핫플러그는 범위 밖(§14 미결정 U-MS-05).
- 원문 §7의 7단계 중 "6 모듈 검증"과 "7 World Registry에 등록"은 **사람이 하는 작업이 아니라 부팅이 자동으로 수행**한다(D-009, PRD I-06). 사람은 CLI로 미리 검증해 볼 수 있다(§9).

### 1.3 상태 기계

```mermaid
stateDiagram-v2
    [*] --> discovered: 소스가 디렉터리를 내놓음
    discovered --> parsed: manifest 읽기·파싱 성공
    discovered --> quarantined: MANIFEST_NOT_FOUND · SIZE_FILE_TOO_LARGE · JSON_*
    parsed --> validated: 이 모듈 자신의 오류 0
    parsed --> quarantined: 오류 ≥ 1 (스키마·참조·보안·로케일 …)
    validated --> resolved: 의존성 충족
    validated --> quarantined: ID_DUPLICATE_MODULE · DEP_MISSING · DEP_VERSION_MISMATCH · DEP_CYCLE · DEP_SELF · DEP_TRUST_MISMATCH …
    validated --> disabled_dependency: DEP_FAILED (필수 의존 모듈이 격리·비활성)
    resolved --> registered: WorldRegistry·번역 등록 (원자적)
    registered --> active: 월드 진입 · 자산 로드 · 마커 확인 성공
    active --> registered: 다른 월드 / 메인 메뉴 (자산 해제)
    registered --> unavailable: 진입 실패 (이번 실행 동안)
    quarantined --> [*]
    disabled_dependency --> [*]
```

| 내부 상태 | `boko.module_report` `status`(DATA_MODEL §13) | 월드맵 | 진행 저장 |
|---|---|---|---|
| `registered`, `active` | `loaded` | 보임(잠금 규칙대로) | 읽고 씀 |
| `unavailable` | `loaded` + 런타임 문제(`issues[]`에 `REF_ENTRY_SCENE_FAILED`, §4.1) | "쉬는 중" 카드(§4.4) | 보존(쓰지 않음) |
| `quarantined` | `quarantined` | 숨김. 단 저장에 그 월드 기록이 있으면 "쉬는 중" 카드 | 보존(지우지 않음) |
| `disabled_dependency` | `disabled_dependency` | 위와 같음 | 보존 |

상태 판정 규칙: 이 모듈 **자신의** 오류가 하나라도 있으면 `quarantined`. 자신의 오류는 없고 오류가 `DEP_FAILED`뿐이면 `disabled_dependency`. 경고는 상태를 바꾸지 않는다.

### 1.4 부팅 알고리즘 (`ModuleService.discover_all`, ARCHITECTURE §6.1의 모듈 부분 상세)

```gdscript
func discover_all() -> ModuleLoadReport:
	var records: Array[ModuleRecord] = []
	# (1) 소스별·모듈별 검증 — 모듈끼리 서로의 파일을 읽지 않는다(독립성, §4.2 I-1)
	for source: ModuleSourcePort in _sources:            # 순서: builtin 먼저, external 다음
		for dir: String in source.list_module_dirs():
			if not _filter.accepts(dir):                 # 개발용 --only-module (§8.1). 걸러진 디렉터리는 읽지도 않는다
				continue
			records.append(_validator.validate_module(dir, source, _options))   # BOOT 프로필
	# (2) 모듈 간 검사 — module_id 중복(DATA_MODEL §2.3 규칙)
	_apply_module_id_uniqueness(records)                 # ID_DUPLICATE_MODULE
	# (3) 의존성 해석 — 위상 정렬·순환·버전·신뢰 방향·실패 전파 (§5.4)
	var plan: ResolutionPlan = DependencyResolver.resolve(_candidates(records), _core_version)
	_apply_resolution(records, plan)                     # DEP_* 문제 · disabled_dependency
	# (4) 등록 — 로드 순서대로, 모듈 단위 원자적
	for record: ModuleRecord in plan.ordered(records):
		_register_atomically(record)                     # WorldRegistry + 번역 카탈로그
	_worlds.freeze()                                     # 이후 register() 거부 → 부팅 뒤 레지스트리는 읽기 전용
	# (5) 보고 — user://logs/module_report.json + events.module_report_ready
	var report := ModuleLoadReport.from_records(records, _core_version, _clock.unix_now())
	_report_writer.write(report)                         # 쓰기 실패는 로그만(게임 계속)
	return report
```

- (v0.7, P1-D 구현) `_register_atomically` 순서 = 번역 카탈로그(LocalizationManager) → WorldRegistry(레지스트리에는 해제가 없으므로 마지막). 검증을 통과했는데 카탈로그 등록이 거부되면 그 모듈을 격리하고 `CORE_VALIDATOR_FAULT`(details.stage = `register_catalogs`, `error_code`) — 검증기 빈틈 = Core 버그. 레지스트리가 거부하면(`ID_DUPLICATE_MODULE`) 그 모듈의 카탈로그를 `unregister_source`로 되돌린다(I-3). (5)의 보고 출구는 `ModuleReportSink`(§5.1)이고, `events.module_report_ready` 중계는 조립 루트가 `report_updated`를 연결한다(ModuleService 의존에 EventManager가 없다 — ARCHITECTURE §4.4 EV-1).
- (1)의 모듈별 검증은 다른 모듈의 결과를 보지 않는다. 그래서 한 모듈을 지워도 **나머지 모듈의 (1) 결과는 바이트 단위로 같다** → 모듈 독립성 테스트(PROC-153, MT-007)의 근거.
- (2)~(3)만 모듈 사이를 본다. 모듈 사이 영향은 **의존성 실패 전파와 module_id 중복 두 가지뿐**이다(§4.2).
- 잠금 해제 조건이 다른 월드를 가리키는 것(예: W2 `world_completed: adventure_island`)은 의존성이 아니다(DATA_MODEL §8.4, PRD I-20) — 부팅 상태에 영향 없음, 대상이 없으면 경고 `REF_UNLOCK_TARGET_MISSING`(§3.4)과 "충족으로 간주"(§5.5).

### 1.5 단계별 실패 처리 요약

| 실패 위치 | 아이에게 | 보호자에게 | 개발자에게 | 저장 |
|---|---|---|---|---|
| 발견(소스 나열 실패) | 그 소스의 섬이 안 보임 | 설정 > 정보 > 콘텐츠 상태 | `module_report.json` `sources[].error`, 로그 `module` 범주 | 영향 없음 |
| 파싱·검증·해석 | 그 섬이 안 보이거나 "쉬는 중" | 같은 화면에 섬 이름(가능하면)·이유 분류 | 보고 파일의 `issues[]`(코드·파일·줄·JSON 경로), 디버그 빌드는 시작 토스트 + 디버그 오버레이 | 보존 |
| 등록 | 위와 같음 | 위와 같음 | 위와 같음 + 오류 로그(버그 신호) | 보존 |
| 로드(월드 진입) | 섬 전환 연출이 멈추고 월드맵으로 부드럽게 돌아옴 + "이 섬은 지금 쉬고 있어요" | 위와 같음 | `REF_ENTRY_SCENE_FAILED` 보고 추가 | 쓰지 않음 |
| 훅 실행(연출 스크립트) | 기본 연출로 계속(눈치채지 못함) | — | `HOOK_*` 보고·로그(§6) | 영향 없음 |

---

## 2. 디렉터리 규약과 4개 초기 모듈 배치

관련 REQ: REQ-MOD-002·011·014·017·021·024, REQ-WORLD-018, REQ-MOD-901, REQ-ARCH-011 · 정본: DATA_MODEL §9.4(트리), §1.6(AssetRef), §1.5(크기)

### 2.1 모듈 디렉터리 규약

DATA_MODEL §9.4의 트리를 따른다. 이 절은 검증기가 **강제하는 것**과 **권장하는 것**을 나눈다.

```text
modules/<module_id>/                 # 디렉터리 이름 = manifest.module_id (MANIFEST_ID_DIR_MISMATCH)
├── manifest.json                    # 필수 (MANIFEST_NOT_FOUND)
├── world.json                       # 필수 (manifest.world_file 기본값)
├── stages/<local_id>.json           # stage_list와 1:1 (REF_FILE_NOT_FOUND / FILE_ORPHAN_STAGE)
├── scenes/                          # 허브 씬(entry_scene)·스테이지 배경 씬. 스크립트도, 실행 가능한 데이터도 없음 (SECURITY_SCENE_HAS_SCRIPT, §3.6.2 씬 규칙)
│   ├── hub.tscn                     #   (권장 이름)
│   └── backdrops/*.tscn             #   (권장)
├── assets/                          # 이미지·모델·오디오·머티리얼
│   ├── ui/thumbnail.png             #   (권장) 512×288 PNG — manifest.thumbnail
│   ├── ui/world_icon.png            #   (권장) world.map.icon
│   ├── audio/  models/  textures/   #   (권장 하위 폴더, 강제 아님)
├── locales/<locale>.json            # supported_locales와 1:1 (REF_FILE_NOT_FOUND / FILE_UNDECLARED_LOCALE)
├── scripts/                         # (선택) builtin만, manifest.scripts에 선언한 Script Hook만 (§6)
├── third_party.md                   # (선택, v0.7.21) 모듈 자산 대장 — Core assets/THIRD_PARTY.md와 같은 표 꼴, 경로는 모듈 폴더 기준
└── readme.md                        # (선택) 제작 메모. 로더가 무시, 내보내기에 포함되지 않음 (v0.7.23 — 소문자, 아래 이름 규칙)
```

**최상위 허용 항목**: `manifest.json`, `world.json`(또는 `world_file`이 가리키는 루트의 `.json`), `stages/`, `scenes/`, `assets/`, `locales/`, `scripts/`, `readme.md`, `credits.md`, `license.txt`, `third_party.md` — 파일 이름은 모두 소문자다(아래 이름 규칙 `^[a-z0-9_][a-z0-9_.-]*$` · `third_party.md` v0.7.21 · 나머지 셋 v0.7.23 — BUG-0088: v0.7.22까지 이 목록에 적힌 대문자 `README.md` · `CREDITS.md` · `LICENSE.txt`는 이름 규칙에 걸려 `FILE_BAD_NAME`(오류 → 격리)이었다. 대문자 이름은 지금도 오류). 그 밖의 항목은 `FILE_UNEXPECTED`(경고, 무시·로드 안 함).

**모듈 자산 대장(v0.7.21 — Queen D-120 Q-F3-1, Core 0.3.1)**: 모듈 폴더의 배포 자산은 Core 대장 `assets/THIRD_PARTY.md` **또는** 그 모듈의 `third_party.md`(선택 — 같은 표 꼴: 표 행 = 서드파티, "자체 제작" 목록 = 직접 만든 것, 경로는 모듈 폴더 기준 · `/` · `res://` · `..`로 시작하는 행은 모듈 밖이라 실패)에 있으면 통과한다 — CI C4 자산 검사(`tools/development/asset_check_ledger.gd`)가 둘을 함께 읽는다(TEST_PLAN §3.10 PS-T08). 새 월드를 더할 때 Core 대장을 고치지 않게 하려는 것이다(§10.3 G-1 — 콘텐츠 병합 = `modules/<id>/**`만). 지금 네 월드의 행은 Core 대장에 그대로 있다. 예제 = `docs/module-system/examples/sky_garden/third_party.md`(G-3 리허설 다섯째 월드). **출시 고지 글**(v0.7.28 — BUG-0140): 서드파티 행이 없는 모듈 대장은 포장을 막지 않는다. 서드파티 행이나 모듈 `licenses/` 폴더가 있는 섬을 처음 출시할 때는 `tools/release/make_notices.py`가 그 행을 고지 글에 싣도록 먼저 넓혀야 한다 — 그전에는 고지를 빠뜨리지 않으려고 포장이 `module_ledger_not_handled`로 멈춘다.

**디렉터리별 허용 파일 종류** (`list_files()` 결과에 적용. 원본 트리에서는 Godot가 만든 `*.import`·`*.uid` 옆 파일을 함께 허용한다)

| 디렉터리 | 허용 확장자 | 비고 |
|---|---|---|
| `stages/` | `.json` | `stage_list`에 없는 파일은 `FILE_ORPHAN_STAGE`(경고) — 지운 스테이지를 깜빡 남긴 경우 |
| `scenes/` | `.tscn`, `.scn`, `.tres`, `.res` | 어느 것도 Script를 참조할 수 없고, **실행 가능한 데이터**(method 트랙·Expression 속성·`[connection]`·씬 루트 밖 NodePath)와 **허용 목록 밖 노드·리소스 타입**도 담을 수 없다(D-030 개정, §3.6.2 — 허용 목록 정본은 §3.6.2a). `.tres`/`.res`는 머티리얼·메시·애니메이션 라이브러리용. **v0.7.7**: CI C4 성능 검사(`scene_perf_check` — PERFORMANCE_PLAN §5.5)는 모듈 안 builtin 바이너리 `.scn`·`.res`를 **경고**(`BINARY_SCENE_UNCHECKED`)로 센다(Queen D-082 CR-K2) — 보안은 FULL 프로브(§3.6.2 ④), external은 B 거부(`SECURITY_EXTERNAL_BINARY_RESOURCE`). 텍스트(`.tscn`·`.tres`) 저장 권장은 그대로 |
| `assets/` | 이미지 `.png` `.webp` `.jpg` `.jpeg` `.svg` / 모델 `.glb` `.gltf` `.bin` / 오디오 `.ogg` `.wav` `.mp3` / 리소스 `.tres` `.res` | 폰트는 Core가 소유(D-013) — 모듈 폰트는 두지 않는다. 글꼴 파일은 어디에 있든 오류(아래 목록 — v0.7.27, Core 0.3.5. 전에는 `FILE_UNEXPECTED` 경고라 글꼴이 든 모듈이 적재됐다) |
| `locales/` | `<locale>.json` | 파일 이름의 로케일 = 문서의 `locale`(`LOC_LOCALE_FILE_MISMATCH`) |
| `scripts/` | `.gd` | builtin만(S-1), 선언된 것만(S-2) |

**어디에 있든 오류인 파일**(`SECURITY_FORBIDDEN_FILE_TYPE`): `.cs`, `.gdextension`, `.gdnlib`, `.dll`, `.so`, `.dylib`, `.framework`, `.exe`, `.app`, `.bat`, `.cmd`, `.sh`, `.ps1`, `.py`, `.js`, `.pck`, `.zip`, `.gdc`(컴파일된 스크립트), `.gdshader`, `.gdshaderinc`, `.shader`, **글꼴 `.ttf` · `.otf` · `.woff` · `.woff2` · `.ttc` · `.otc` · `.pfb` · `.pfm` · `.fnt`(v0.7.27 — PRD REQ-MOD-910)**, **`.remap`(v0.7.7 — 대소문자 무관)**, **심볼릭 링크(파일·폴더 — v0.7.14, `details.what = symlink`)**, 그리고 `scripts/` 밖의 `.gd`(`SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR`).
- 링크를 막는 이유(v0.7.14 — Core 0.2.2, R-α RA-08 · Queen D-103): 링크는 "검사한 글"과 "로드되는 글"을 따로 바꿀 수 있는 자리다(링크 대상은 모듈 밖에서 바뀐다). 전에는 CI C0b(`SYMLINK`)만 막고 런타임 관문(검증기 G0 — 부팅·FULL)은 링크 폴더 아래 파일을 `FILE_UNEXPECTED` **경고**로만 냈다 — builtin은 C0b가 지키지만 외부 모듈(v1 이후)에는 C0b가 없다. 이제 G0 인벤토리가 링크마다 이 코드(오류)를 내고, 링크와 그 아래 파일은 모듈 파일 목록에서 빼며, 로드 검사(F1·F2)도 하지 않는다. 출처 계약: `ModuleSourcePort.list_links(dir)`(링크를 따라가지 않음 — 원본 트리 `ResModuleSource`는 `DirAccess.is_link`, 링크를 만들 수 없는 출처(내보낸 PCK·메모리)는 빈 목록, 향후 `user://modules` 출처는 반드시 구현). 새 코드 없음(코드 수 157 그대로).
- `.remap`을 막는 이유(v0.7.7 — R-α RA-01, Queen D-086): 엔진은 `load(p)` 때 `p.remap`이 있으면 그 `path=`의 **다른 파일**을 로드한다(캐시 모드와 무관). 텍스트 검사기(C0b·S-4·씬 텍스트·프로브 관문)는 `p`의 글을 읽으므로 "검사한 글 ≠ 로드되는 글"이 된다 — 실측: 무해한 `scripts/x.gd` + `x.gd.remap` → 숨김 `.payload.gd`로 C0b·FULL·훅 로더·입구 프로브가 모두 통과한 채 정적 초기화가 실행됐다. 내보낸 빌드(PCK)의 `.remap`은 내보내기 도구가 만든 것이고 `ResourceLoader.list_directory()`가 원래 이름에 합쳐 보여 주므로 이 규칙에 걸리지 않는다(런타임 겹 방어는 내보내기 꼴만 받는다 — §6.3).
- 셰이더를 막는 이유: 셰이더는 GPU에서 도는 **코드**다(원문 §7 "데이터와 실행 코드 구분"). 월드 분위기는 `world.theme` 팔레트와 Core 머티리얼로 낸다(D-014). Compatibility 렌더러·저사양 성능을 Core가 한곳에서 보증하려는 뜻도 있다. 모듈 셰이더가 필요해지면 별도 ADR로 연다(§14 U-MS-03).
- 글꼴을 막는 이유(v0.7.27 — Core 0.3.5, PRD REQ-MOD-910 Must · D-033): 화면 글꼴은 Core 하나다 — 한글 글자 범위 · 이용 조건 고지 · 최소 글자 크기 검사를 Core가 한곳에서 지킨다. 새 코드 없음(`SECURITY_FORBIDDEN_FILE_TYPE` — 검증 코드 수 157 그대로). 가져오기 옆 파일(`x.ttf.import`)도 같은 오류.

**이름 규칙**(ARCHITECTURE §11.1 — 대소문자 구분 차이 제거): 모듈 안 모든 파일·디렉터리 이름은 `^[a-z0-9_][a-z0-9_.-]*$`(`FILE_BAD_NAME`), 같은 디렉터리에 대소문자만 다른 이름 금지(`FILE_CASE_CONFLICT`), **점(`.`)으로 시작하는 이름(숨김 파일·폴더 — `.gdignore` 같은 엔진 표지 포함)은 v0.7.7부터 무시하지 않고 `FILE_BAD_NAME`(오류 — R-α RA-09: 모든 검사기가 건너뛰던 자리가 RA-01 payload의 은신처였다)**. 그 파일은 모듈 파일 목록에서 빼고, 숨김·`.remap`·금지 파일이 있는 모듈은 FULL의 로드 검사(F1·F2)도 하지 않는다. **유일한 예외(v0.7.8 — Queen 결정 Q-FS1)**: 이름이 **정확히 `.DS_Store`인 파일**(macOS Finder 폴더 메타데이터)은 조용히 건너뛴다(문제·경고 0 — 엔진에 그 이름을 불러올 로더가 없어 payload가 될 수 없다). 대소문자 변형(`.DS_store`)·접두어(`._*` AppleDouble)·그 이름의 폴더·`.gdignore`는 그대로 `FILE_BAD_NAME`(C0b `HIDDEN_FILE`), `.remap` 규칙도 그대로. 한 줄 규칙 = `ModuleRemapRules.IGNORED_OS_FILE`·`has_hidden_segment`(G0 · 원본 트리 나열 · 훅 로더 · 프로브 공유, C0b는 같은 상수 — 대조 시험). 원본 트리 나열 = 원시 나열(숨김·`.import`·`.uid`·`.remap` 옆 파일을 있는 그대로 — `ResModuleSource`·CLI `--source raw` 같음), 내보낸 빌드 나열 = `ResourceLoader.list_directory()`(원래 이름). 모듈 안 파일 수 상한 4,096개(`SIZE_TOO_MANY_FILES`, §14.2 DMP-3).

**경계 규칙**(REQ-MOD-002·014):
- 모듈 데이터(JSON)의 AssetRef는 자기 모듈 루트 안 상대 경로 또는 Core 자산 키뿐(DATA_MODEL §1.6). `..`·`/`로 시작·`res://`·`user://` → `SECURITY_PATH_ESCAPE`.
- 모듈 **씬**의 외부 의존(`ResourceLoader.get_dependencies()`, E-4)은 자기 모듈 루트 안 경로이거나 **Core가 모듈 씬용으로 공개한 경로**(asset_keys 항목 중 `module_scene_dependency: true`, §14 DMP-4)여야 한다. 다른 모듈 경로·`res://core/`·`res://presentation/` → `SECURITY_SCENE_EXTERNAL_DEPENDENCY`. Godot는 씬의 `ext_resource`를 언제나 `res://` 절대 경로로 쓰므로 이 검사는 경로 접두로 한다.
- 다른 모듈의 NsId를 참조하려면 그 모듈을 `dependencies`에 선언해야 한다(DATA_MODEL §2.3) — 단 잠금 해제 조건은 예외(§1.4). 위반 `REF_UNDECLARED_DEPENDENCY`.

### 2.2 4개 초기 모듈 배치 (원문 §7 예시 + DATA_MODEL §9.4)

| 순서(`world.map.order`) | `module_id` = 디렉터리 | 월드(원문 §6) | 주 학습(`learning_categories`) | `dependencies` | 월드 잠금 해제(`world.json` `unlock`, D-030) | Optional Scripts | 만드는 Phase |
|---|---|---|---|---|---|---|---|
| 1 | `adventure_island` | Adventure Island | `sequencing` (+ `problem_solving` — s12 도전 L5, D-076) | `[]` | `requires: []`(처음부터 열림) | B3가 결정(예: 허브 연출 1개) | P4 |
| 2 | `robo_factory` | Robo Factory | `loops` (+ `problem_solving` — s10 도전, v0.7.13 P5-C2 모듈) | `[]` | GAME_DESIGN §7.1 — `stage_completed: adventure_island.s10`(v0.7.4 정정 — Queen D-074 E-13. 도전 s12·선택 s11은 필요 없음) | B3 결정 | P5 |
| 3 | `mystery_forest` | Mystery Forest | `conditionals` (+ `loops`·`problem_solving` — v0.7.13 P5-C3 모듈: 될 때까지 반복·s10 도전) | `[]` | GAME_DESIGN §7.1 — `stage_completed: robo_factory.s09` | B3 결정 | P5 |
| 4 | `space_adventure` | Space Adventure | `functions`, `variables` (+ `problem_solving`, D-019) | `[]` | GAME_DESIGN §7.1 — `stage_completed: mystery_forest.s09` | B3 결정 | P5 |

- 네 모듈은 서로 `dependencies`가 **없다**(PRD I-20 기본안). 월드 순서는 진행 조건(`unlock`)으로만 표현한다 → 한 모듈이 빠져도 나머지는 등록된다(독립성, REQ-MOD-014). 앞 월드가 빠지면 뒤 월드의 잠금 조건은 "충족으로 간주"(§5.5)되어 영영 잠기지 않는다.
- 4개 모두 `trust_level: builtin`(출처 `res://modules`). `.gd` 파일은 `scripts/`에 선언한 훅만 둘 수 있다(REQ-MOD-901의 "기본 4개 모듈 `.gd` 0개" 수용 기준은 D-008 개정과 충돌 — §14.5 PRD 정합 메모).
- 각 모듈의 `stage_list` 개수는 GAME_DESIGN의 스테이지 표와 같아야 한다(REQ-WORLD-902). 상한 64(DATA_MODEL §1.5).
- Phase 5 게이트 "4개 월드 정상 등록"(REQ-PROC-151)은 `validate_modules.gd --all --profile full` PASS + 부팅 보고서의 `loaded` 4개로 판정한다(§9.5).

---

## 3. 검증 파이프라인

관련 REQ: REQ-MOD-022·036~046·047·048·901~903·906, REQ-WORLD-903, REQ-L10N-001·002·902, REQ-TEST-013~018·902, REQ-SAFE-801 · 정본: DATA_MODEL §1(공통·저작 규칙·크기·AssetRef), §2(ID·중복 범위), §3(로케일), §6(메커닉), §7(스테이지), §8(월드), §9(manifest·호환성·디렉터리·ScriptDecl), §13(보고)

### 3.1 원칙

| # | 원칙 | 내용 |
|---|---|---|
| P-1 | **검증 코드는 하나** | 부팅(`ModuleService`), CLI(`tools/module_validator`), 테스트(`tests/module`)가 **같은** `ModuleValidator`(application)와 `core/domain/module/schema/*`(순수 규칙)를 부른다. 차이는 `ValidationOptions`(§5.2)뿐 — "CLI는 통과했는데 게임은 거부" 같은 어긋남을 구조로 막는다(ADR-0015). 패리티 테스트 MT-162 |
| P-2 | **두 프로필** | `BOOT`(부팅: 싸고 빠른 검사 — 파일 존재·스키마·ID·버전·참조 ID·보안 표면) / `FULL`(CLI·CI: BOOT 전부 + 씬 내부 마커·스크립트 로드 검사·풀이 가능성·로케일 심화·자산 예산). 어떤 검사가 어느 프로필인지는 §3.4 표의 "단계" 열이 정본 |
| P-3 | **조건부 부팅 검사(`B*`)** | 어휘 검사(중복 키·끝 쉼표·비표준 숫자·깊이), 스크립트 소스 정적 검사, 씬 내장 스크립트 텍스트 검사, 로케일 URL 검사는 부팅에서 **external이면 항상**, builtin이면 **디버그 빌드에서만**(또는 원본 텍스트를 읽을 수 있을 때만) 한다. 릴리스 builtin은 CI가 같은 코드로 이미 검사한 바이트가 PCK에 그대로 들어 있으므로 다시 할 이유가 없다(§3.5.4) |
| P-4 | **모듈 단위·독립** | 모듈 하나의 검증은 그 모듈의 파일과 Core 레지스트리(블록·메커닉·자산 키·Core 카탈로그 키)만 본다. 모듈 사이 검사는 §1.4 (2)·(3)과 CLI `--all`의 세트 검사(`set_mode`)뿐 |
| P-5 | **단락(short-circuit)** | 그룹 순서(§3.2)대로 진행한다. **manifest를 못 읽거나 신원 필드**(`format`·`schema_version`·`module_id`)가 틀리면 그 모듈 검증을 즉시 끝낸다(나머지를 해석할 기준이 없음). 그 밖에는 — `BOOT`: 오류가 처음 나온 **그룹을 끝까지 마친 뒤** 멈춘다(격리에는 오류 1개면 충분, 부팅 시간 절약) / `FULL`: 가능한 한 끝까지 모아 한 번에 보여 준다(작성자 편의) |
| P-6 | **결정적 보고** | 문제 목록은 (`file`, `line`, `json_path`, `code`) 순으로 정렬한다. 같은 입력 → 같은 보고 바이트(골든 테스트·CI diff 가능). 시간 값(`generated_at`)은 보고 머리에만 |
| P-7 | **위치를 반드시 준다** | 모든 문제에 `file`(모듈 루트 기준) + `json_path`(JSONPath `$.board.tiles[1]`) — 파일 수준 문제는 `$`. 줄 번호는 알 수 있을 때 1부터(DATA_MODEL §13) — 어휘 검사·`JSON_PARSE_ERROR`·스크립트 검사는 줄을 준다 |
| P-8 | **메시지는 개발자용 영어** | `message`는 아이에게 보이지 않는다(DATA_MODEL §13). 아이·보호자 화면은 코드 계열 → 로컬라이즈 키로 바꿔 보여 준다(§4.4) |
| P-9 | **로드 전에 검사** | 스크립트를 가진 씬·스크립트 파일은 로드만 해도 코드가 돈다(E-1~E-3). 그래서 보안 검사(§3.6)는 언제나 **텍스트·의존 목록 단계**에서 먼저 끝내고, 통과한 builtin만 FULL·런타임에서 로드한다 |

### 3.2 그룹 순서

```mermaid
flowchart TB
    G0["G0 인벤토리<br/>파일 나열·이름·종류·개수·금지 파일"] --> G1m["G1 어휘(manifest)<br/>크기→BOM→parse→(B*)중복 키·끝 쉼표"]
    G1m --> G2m["G2·G3 manifest 스키마·신원·버전<br/>(신원 오류면 즉시 종료)"]
    G2m --> G1o["G1 어휘(world·stages·locales)"]
    G1o --> G2o["G2 world·stage·locale 스키마<br/>정수·enum·정규식·null"]
    G2o --> G4["G4 ID 형식·네임스페이스·모듈 안 중복"]
    G4 --> G5["G5 참조<br/>파일·자산 존재, 자산 키, 모듈 안 NsId, 씬 의존(get_dependencies)"]
    G5 --> G6["G6 월드 일관성<br/>미션↔스테이지, 학습 목표"]
    G6 --> G7["G7 스테이지 규칙<br/>보드·메커닉·목표·팔레트·힌트·한도·프로그램 구조"]
    G7 --> G9["G9 로컬라이즈<br/>네임스페이스·완전성·자리표시자"]
    G9 --> G10["G10 보안<br/>S-1~S-4·S-7, 씬 스크립트, 경로 탈출, 신뢰 상승"]
    G10 --> X["모듈 간 X: module_id 중복 · 의존성 해석(§5.4)"]
    X -->|"FULL만"| F1["F1 씬 심화: 로드·마커·유일성·타입"]
    F1 --> F2["F2 스크립트 로드 검사 S-5·S-6(builtin)"]
    F2 --> F3["F3 풀이 가능성: 기준 해답 시뮬레이션(§3.7)"]
    F3 --> F4["F4 진행 도달성·로케일 심화·자산 예산"]
```

### 3.3 원문 §7 검증 7항목과 추가 항목 ↔ 검사 그룹

| 원문 §7 검증 항목 / 요청된 추가 항목 | REQ | 그룹 | 대표 코드 |
|---|---|---|---|
| Manifest 유효성 | MOD-036, MOD-025~035 | G1·G2·G3 | `MANIFEST_*`, `ID_BAD_MODULE_ID`, `VERSION_BAD_SEMVER`, `LOC_REQUIRED_LOCALE_MISSING` |
| 필수 리소스 존재 여부 | MOD-037, MOD-011·030 | G0·G5 | `MANIFEST_NOT_FOUND`, `REF_FILE_NOT_FOUND`, `REF_RESOURCE_NOT_FOUND`, `REF_SCENE_DEPENDENCY_MISSING` |
| 씬 참조 유효성 | MOD-038, MOD-006·031 | G5·F1 | `REF_BAD_ASSET_TYPE`, `REF_SCENE_LOAD_FAILED`, `REF_MARKER_MISSING`, `REF_MARKER_NOT_UNIQUE`, `REF_MARKER_WRONG_TYPE` |
| Stage ID 중복 여부 | MOD-039 | G4·X | `ID_DUPLICATE_STAGE`, `ID_STAGE_FILE_MISMATCH`, `ID_DUPLICATE`, `ID_DUPLICATE_MODULE`, `ID_FOREIGN_NAMESPACE`, `JSON_DUPLICATE_KEY` |
| 의존성 호환성 | MOD-040, MOD-033 | X | `DEP_*`, `REF_UNDECLARED_DEPENDENCY` |
| Core 버전 호환성 | MOD-041, MOD-027·906 | G3 | `VERSION_CORE_TOO_OLD`, `VERSION_CORE_MAJOR_MISMATCH`, `VERSION_SCHEMA_UNSUPPORTED`, `VERSION_FEATURE_TOO_NEW` |
| 잘못된 데이터 구조 여부 | MOD-042, MOD-004~010 | G2·G6·G7 | `{WORLD,STAGE,LOC}_*` 공통 7종, `WORLD_*`, `STAGE_*` |
| JSON 엄격성(중복 키·정수·끝 쉼표) | DATA_MODEL R-2·R-6·§1.3 | G1·G2 | `JSON_DUPLICATE_KEY`, `JSON_TRAILING_COMMA`, `JSON_NONSTANDARD_NUMBER`, `*_NOT_INTEGER` |
| 보안(D-008·D-030, S-1~S-9) | MOD-043~045·901·903 | G0·G5·G10·F2·R | `SECURITY_*`, `REF_UNKNOWN_SCRIPT_ID`, `REF_SCRIPT_HOOK_MISMATCH`, `HOOK_*` |
| 크기 한도 | DATA_MODEL §1.5 | G0·G1·G7 | `SIZE_*`, `STAGE_BAD_VALUE`(보드·엔티티 수) |
| 로컬라이즈 완전성(ko/en) | L10N-001·002·902, MOD-035 | G9·F4 | `LOC_MISSING_KEY`, `LOC_KEY_SET_MISMATCH`, `LOC_PLACEHOLDER_MISMATCH` |
| 스테이지 풀이 가능성(D-021) | WORLD-903, TEST-902 | G7·F3 | `STAGE_SOLUTION_*`, `STAGE_PAR_*`, `STAGE_NO_THREE_STAR_SOLUTION`, `STAGE_GOALS_PRESATISFIED` |
| 메커닉 ID 유효성 | MOD-902, MOD-045 | G7 | `STAGE_UNKNOWN_MECHANIC`, `STAGE_UNKNOWN_LEGEND_CHAR`, `STAGE_ENTITY_TILE_NOT_ALLOWED`, `VERSION_FEATURE_TOO_NEW` |

### 3.4 검사 표 (오류 코드 정본)

열: **심각도** E = 오류(모듈 격리) / W = 경고(통과) / `W→E` = 조건에 따라 오름(비고) · **단계** B / B* / F / R(§ 머리 "읽는 법") · **메시지** = `message` 영어 틀(`{}`는 값). 표 안에서 앞에 문서 이름이 없는 `§번호`는 **DATA_MODEL의 절**이고, 이 문서의 절은 "이 문서 §…"로 적는다.

코드 계열은 **14개** — DATA_MODEL v0.3 §13 `issues[].code`와 같다(이 문서의 DMP-1이 반영됨): `MANIFEST_` `WORLD_` `STAGE_` `REF_` `ID_` `DEP_` `VERSION_` `SECURITY_` `LOC_` `SIZE_` + `JSON_`(어휘)·`FILE_`(인벤토리)·`HOOK_`(런타임 훅)·`CORE_`(검증기 자신의 결함). 개별 코드의 정본은 이 표다(DATA_MODEL §13이 이 표를 가리킨다).

**심각도가 조건에 따라 갈리는 코드**(코드 이름은 하나 — 테스트·보고가 같은 키를 쓰게): `LOC_MISSING_KEY`(ko·en 오류 / 그 밖 로케일 경고), `LOC_URL_IN_TEXT`(builtin 경고 / external 오류), `LOC_BAD_VALUE`의 글 안 표시 꼴 규칙(builtin 경고 / external 오류 — v0.7.21 BUG-0083, 3.4.1 표), `REF_UNLOCK_TARGET_MISSING`(경고 / 세트 검사 오류), `STAGE_TUTORIAL_INVALID`(형식 오류 / 값 목록 밖 경고), 그리고 공통 `F_BAD_VALUE`의 **소프트 규칙 두 가지**(경고): ① 보드가 콘텐츠 기본안 12×12를 넘음(D-038, DATA_MODEL §1.5 "넘으면 모듈 검증 경고" — 스키마 상한 16×16 초과는 오류) ② `world.map.map_anchor`가 `presets.json` `map_anchor` 밖(자동 배치, DATA_MODEL §7.12). W1 전용 8×8 기본안은 월드마다 다른 콘텐츠 규칙이라 검증기가 알 수 없다(코드에 `module_id`를 쓰지 않는다 — ARCHITECTURE §2.4 R-8) → 콘텐츠 테스트가 본다(§14.4 B5).

#### 3.4.1 공통 스키마 코드 — 문서 종류 F ∈ {`MANIFEST`, `WORLD`, `STAGE`, `LOC`}마다 7개 (=28개)

| 코드 | 심각도 | 단계 | 검사(정본 절) | 메시지 |
|---|---|---|---|---|
| `F_BAD_FORMAT` | E | B | 최상위 `format`이 그 파일 종류의 값(`boko.manifest` …)이 아님(DATA_MODEL §1.1) | `format must be "{expected}", got "{actual}"` |
| `F_MISSING_FIELD` | E | B | 필수 필드 없음(각 필드 표의 "필수 Y") | `required field missing` |
| `F_WRONG_TYPE` | E | B | 타입 불일치(string/number/bool/array/object, §1.3) | `expected {expected}, got {actual}` |
| `F_NOT_INTEGER` | E | B | `int` 필드가 정수가 아니거나 ±2,147,483,647 밖(§1.3, F-1·F-2). `3.0`·`1e2`는 정수로 받아 `int()` 변환 | `expected integer, got {value}` |
| `F_BAD_VALUE` | E (W: 소프트 규칙 2가지 — 이 문서 §3.4 머리) | B | enum 밖·정규식 불일치·범위·길이·개수 위반(필드 표의 "검증"), `presets.json` 값 목록 밖(이 문서 §3.6.3 표). **`LOC_BAD_VALUE`(v0.7.21 — Queen D-119 · D-120 BUG-0083, Core 0.3.1)**: 로캘 값 안 태그 꼴(`<` 다음 `/` `!` `?` 하나와 영문자, 또는 `<!-` — 다음 `<` 전에 `>`로 닫힘) · 제어 문자(U+0000–U+001F 줄바꿈 포함 · U+007F–U+009F) · 양방향 제어(U+202A–U+202E · U+2066–U+2069)도 — builtin 경고 / external 오류(화면 · 읽어 주기에 표시 꼴이 새지 않게). 홑 「<」 「>」 「&」는 허용. 새 코드 아님 | `{rule} violated: {value}` |
| `F_NULL_NOT_ALLOWED` | E | B | null 허용이 아닌 필드에 `null`(R-7) | `null is not allowed here` |
| `F_UNKNOWN_FIELD` | W | B | 알 수 없는 키(R-5). `x_`로 시작하는 키는 경고 없이 무시(R-4) | `unknown field "{key}" ignored` |

#### 3.4.2 G0 인벤토리 · G1 어휘

| 코드 | 심각도 | 단계 | 검사 | 메시지 |
|---|---|---|---|---|
| `MANIFEST_NOT_FOUND` | E | B | 모듈 디렉터리에 `manifest.json` 없음. 보고의 `module_id`는 디렉터리 이름으로 채움 | `manifest.json not found in module directory` |
| `CORE_VALIDATOR_FAULT` | E | B | 이 모듈을 검증하는 동안 검증기 자신이 런타임 오류를 냄(Logger 오류 수 증가 — GDScript는 예외가 없어 함수가 조용히 멈춘다, TECH_SPIKE_REPORT §2). 모듈은 격리하고 **Core 버그**로 기록(이 문서 §4.2 I-8) | `validator fault while checking this module (Core bug)` |
| `FILE_BAD_NAME` | E | B | 파일·디렉터리 이름 규칙(이 문서 §2.1) 위반. **(v0.7.7 — RA-09)** 점으로 시작하는 숨김 이름(`.gdignore`·`.payload.gd`·`.cache/` 등)도 이 코드(`details.hidden = true`) — 예전엔 조용히 건너뛰었다. 런타임 겹 방어(훅 로더 `bad_path` · 프로브 로드 전 관문)도 숨김 마디를 거부한다 | `file name "{name}" must match ^[a-z0-9_][a-z0-9_.-]*$` |
| `FILE_CASE_CONFLICT` | E | B | 같은 디렉터리에 대소문자만 다른 두 이름 | `"{a}" and "{b}" differ only by letter case` |
| `FILE_UNEXPECTED` | W | B | 그 디렉터리에 허용되지 않은 파일 종류·최상위 항목(이 문서 §2.1) — 무시 | `"{path}" is not allowed in {dir}/ and is ignored` |
| `FILE_ORPHAN_STAGE` | W | B | `stages/`에 `stage_list`가 가리키지 않는 파일 | `stages/{file} is not listed in stage_list` |
| `FILE_UNDECLARED_LOCALE` | W | B | `locales/`에 `supported_locales`에 없는 로케일 파일 — 등록하지 않음 | `locale file {file} is not declared in supported_locales` |
| `SECURITY_FORBIDDEN_FILE_TYPE` | E | B | 금지 확장자(이 문서 §2.1)가 어디든 있음. **(v0.7.14 — RA-08)** 심볼릭 링크(파일·폴더 — `details.what = symlink`, 메시지 `symbolic link: {path}`)도. **(v0.7.7 — RA-01)** `.remap`(대소문자 무관)도 — 원본 트리에서 엔진이 다른 파일을 로드하게 하는 옆 파일. 프로브 로드 전 관문이 `<path>.remap`을 보면 같은 코드(`details.what = remap`)로 로드하지 않는다(내보낸 빌드는 내보내기 꼴만 통과 — §6.3) | `forbidden file type: {path}` |
| `SIZE_TOO_MANY_FILES` | E | B | 모듈 안 파일 수 > 4,096 | `module has {count} files (limit {limit})` |
| `SIZE_FILE_TOO_LARGE` | E | B | 파싱 **전에** 파일 크기 확인: manifest·world 256 KiB, 스테이지 512 KiB, 로케일 1 MiB(DATA_MODEL §1.5). 넘으면 읽지 않는다 | `{file} is {bytes} bytes (limit {limit})` |
| `JSON_BOM` | E | B | 파일이 UTF-8 BOM으로 시작(§1.1. Godot도 거부하지만 원인을 분명히, E-7). v0.7 실측 보충(P1-C·P1-D): Godot 4.7.2 `get_string_from_utf8()`·`get_as_text()`는 BOM 바이트를 **조용히 지워** `JSON.parse`가 거부할 기회가 없다 — 그래서 출처(`ResModuleSource.read_text`·`CoreDataLoader`)가 BOM을 글자 U+FEFF로 남겨 이 코드가 나게 한다 | `UTF-8 BOM is not allowed` |
| `JSON_PARSE_ERROR` | E | B · B* | Godot `JSON.parse` 실패(주석·잘못된 문법 등). 줄 = `get_error_line()+1`. **v0.7.1(Phase 1 수정 라운드 — 검토 A-13, Queen Q-FX2-1)**: 어휘 검사(B* — §3.5.4 표대로, FULL에서는 항상)도 이 코드로 낸다 — 문자열 안 **날 제어 문자** U+0000–U+001F, 문자열 밖 공백(스페이스·탭·LF·CR) 아닌 제어 문자. Godot 4.7.2는 받아 주지만(32 이하 바이트를 공백으로 건너뜀) RFC 8259 §7·§2가 거부한다(이식성). 문자열마다 첫 위치 하나, `details.detail` = `U+XXXX`. 표준 JSON 파서라면 파싱 실패인 같은 뜻이라 코드를 새로 만들지 않는다(코드 수·M6 불변) | `{godot_message}` · 제어 문자: `raw control character {U+XXXX} must be escaped (standard JSON rejects it)` |
| `JSON_NOT_OBJECT` | E | B | 최상위가 객체가 아님 | `top-level value must be an object` |
| `JSON_DUPLICATE_KEY` | E | B* · F | 한 객체 안 같은 키 2회 이상(R-6, F-5). 첫 위치와 중복 위치를 모두 보고 | `duplicate key "{key}" (first at line {first_line})` |
| `JSON_TRAILING_COMMA` | E | B* · F | `,` 바로 뒤가 `}` 또는 `]`(R-2, F-4) | `trailing comma before "{char}"` |
| `JSON_NONSTANDARD_NUMBER` | E | B* · F | 앞자리 0 숫자(`01`) 등 표준 JSON이 거부하는 숫자를 Godot가 받아 준 경우(E-7) | `non-standard number literal "{text}"` |
| `JSON_DEPTH_EXCEEDED` | E | B* · F | 중첩 깊이 > 64(자원 고갈 방지, 이 문서 §14.2 DMP-3) | `nesting depth {depth} exceeds {limit}` |

#### 3.4.3 G2·G3 manifest 신원·버전 · G4 ID

| 코드 | 심각도 | 단계 | 검사 | 메시지 |
|---|---|---|---|---|
| `ID_BAD_MODULE_ID` | E | B | `module_id` 정규식·예약어(DATA_MODEL §2.1) | `module_id "{value}" must match ^[a-z][a-z0-9_]{2,31}$ and not be reserved` |
| `MANIFEST_ID_DIR_MISMATCH` | E | B | `module_id` ≠ 디렉터리 이름(§9.2) | `module_id "{id}" does not match directory "{dir}"` |
| `VERSION_SCHEMA_UNSUPPORTED` | E | B | `schema_version`이 `CoreInfo.SUPPORTED_SCHEMAS` 범위 밖(manifest·world·stage·locale·내장 program) | `{format} schema_version {v} not supported (supported {min}..{max})` |
| `VERSION_BAD_SEMVER` | E | B | `module_version`·`minimum_core_version`·의존성 버전이 SemVer 형식 아님(§1.3) | `"{value}" is not MAJOR.MINOR.PATCH` |
| `VERSION_CORE_TOO_OLD` | E | B | 현재 Core `C` < `minimum_core_version` `M`(§9.3) | `requires Core >= {min}, running {core}` |
| `VERSION_CORE_MAJOR_MISMATCH` | E | B | Core 1.0.0 이후 `C.major ≠ M.major`(§9.3) | `requires Core {major}.x, running {core}` |
| `VERSION_FEATURE_TOO_NEW` | E | B | 쓰는 메커닉·블록의 `since_core` > `minimum_core_version`(§6.2·§4.3) — "최소 버전을 정직하게" | `{kind} "{id}" needs Core {since} but minimum_core_version is {min}` |
| `LOC_REQUIRED_LOCALE_MISSING` | E | B | `supported_locales`에 `ko` 또는 `en` 없음(REQ-MOD-035 — 신뢰 수준과 무관하게 오류, 이 문서 §14.5) | `supported_locales must include "{locale}"` |
| `SECURITY_TRUST_ESCALATION` | E | B | 선언 `trust_level`이 출처 신뢰보다 높음(external 출처 + `builtin` 선언) | `declared trust "{declared}" exceeds source trust "{actual}"` |
| `ID_BAD_NSID` | E | B | NsId 형식(점 1개, `local_id` 정규식, 길이 ≤ 72) | `"{value}" is not a valid <module_id>.<local_id>` |
| `ID_FOREIGN_NAMESPACE` | E | B | 이 모듈이 **정의하는** NsId(stage_list·npc·mission·objective·cosmetic·achievement · v0.7.18 허브 `collectibles[].collectible_id`)의 접두가 자기 `module_id`가 아님(§2.3) | `"{value}" must start with "{module_id}."` |
| `ID_DUPLICATE_STAGE` | E | B | `stage_list` 안 중복, 또는 두 스테이지 파일이 같은 `stage_id`(원문 "Stage ID 중복") | `stage "{stage_id}" is listed/defined more than once` |
| `ID_STAGE_FILE_MISMATCH` | E | B | 파일 이름 ≠ `<local_id>.json` 또는 문서 `stage_id` ≠ `stage_list` 항목 | `stages/{file} declares "{declared}", expected "{expected}"` |
| `ID_DUPLICATE` | E | B | 그 밖의 유일성: 모듈 안 NsId(종류 무관), 스테이지 안 엔티티 `id`·`solution_id`, `script_id`, 힌트 `level` 등(§2.3) | `duplicate id "{id}" in {scope}` |
| `ID_DUPLICATE_MODULE` | E | B | 같은 `module_id`가 두 디렉터리에서(§2.3: builtin끼리면 둘 다, external이 builtin과 겹치면 external만) | `module_id "{id}" also provided by {other_path}` |

#### 3.4.4 G5 참조

| 코드 | 심각도 | 단계 | 검사 | 메시지 |
|---|---|---|---|---|
| `REF_FILE_NOT_FOUND` | E | B | 원시 JSON 참조(`world_file`, `stages/<id>.json`, `locales/<l>.json`)가 없음 — `raw_file_exists` | `file not found: {path}` |
| `REF_RESOURCE_NOT_FOUND` | E | B | 가져오기 자산 참조(`thumbnail`, `entry_scene`, `map.icon`, `theme.music`·`ambience`, `presentation.backdrop_scene`·`music`, 꾸미기·업적 `icon`, 꾸미기 `visual.key`(scene))가 없음 — `resource_exists`(E-10) | `resource not found: {path}` |
| `REF_BAD_ASSET_TYPE` | E | B | 필드에 맞지 않는 확장자(예: `entry_scene`에 `.png`, `thumbnail`에 `.ogg`) | `{field} expects {kinds}, got "{path}"` |
| `REF_UNKNOWN_CORE_ASSET_KEY` | E | B | `core.*` 자산 키가 `asset_keys.json`에 없음(§1.6, "허용된 인터페이스만", REQ-MOD-045). **v0.7.20(Queen D-116 CR-I0-10 · BUG-0065 — 구현대로)**: world `theme.music`은 모듈 파일 대신 Core 키 종류 `music`(`core.music.<이름>`)도 받고 그 키를 이 표에서 확인한다 — 다른 종류의 Core 키(예: `core.mesh.*`)나 모듈 밖 경로는 전처럼 `WORLD_BAD_VALUE`(DATA_MODEL §1.6 · GAME_DESIGN §9.9) | `unknown Core asset key "{key}"` |
| `REF_UNKNOWN_ID` | E | B | 모듈 안에서 정의되지 않은 NsId 참조(mission `npc_id`, stage `mission_id`·`learning.objectives`, mission `stage_ids`, 보상 `items`, 모듈 안 `stage_completed` 조건 … · v0.7.10: 스테이지 `solve_together.npc_id` — 이 모듈 `npcs[]`여야 · 허브 `state_props[].hidden_when`의 모듈 안 조건 · v0.7.13: 스테이지 `presentation.fog_reveal`의 엔티티 id — 그 스테이지 `entities`여야) | `{kind} "{id}" is not defined in this module` |
| `REF_UNDECLARED_DEPENDENCY` | E | B | 다른 모듈의 NsId를 잠금 해제 조건 **밖**에서 참조하면서 그 모듈을 `dependencies`에 선언하지 않음(§2.3) | `references "{id}" of module "{other}" without declaring a dependency` |
| `REF_UNLOCK_TARGET_MISSING` | W→E | B | 잠금 해제 조건이 가리키는 다른 모듈이 이번 실행에 없음·격리됨 → "충족으로 간주"(이 문서 §5.5). **CLI `--all` 세트 검증에서 builtin 루트 대상이면 E**(출시 세트 안 오타 방지). v0.7.10: 허브 `state_props[].hidden_when`의 조건도 같은 잠금 조건(그 조건이 "충족 간주"면 그 소품은 숨는다). **P5-V(해금 사슬)**: 세트 검사는 대상 모듈이 **있는데** 그 대상이 없거나(`stage_id`가 그 모듈 `stage_list`에 없음 · `mission_id`가 그 모듈 `missions`에 없음 — `details.reason` = `not_defined`) 조건 수가 그 모듈로는 닿지 않을 때(`world_stars_at_least` > 별 3 × 그 모듈 스테이지 수 · `stages_completed_in_world` > 스테이지 수 · `stage_stars_at_least` > 3 — `out_of_range`, `details.needed`·`limit`)도 이 코드를 낸다(심각도 규칙 같음). 등록된 모듈을 가리키는 조건은 간주하지 않으므로(§5.5) 그 잠금은 **영영 풀리지 않는다** — 다음 섬이 막히는 오타. 간주 갈래는 `details.reason` = `not_loaded` | `unlock condition targets "{id}" which is not loaded; treated as satisfied` · (not_defined) `unlock condition targets "{id}" which is not defined in module "{module}"; it can never be met` · (out_of_range) `unlock condition on "{id}" needs {n} but module "{module}" allows at most {limit}; it can never be met` |
| `REF_SCENE_DEPENDENCY_MISSING` | E | B | 씬·리소스의 `get_dependencies()` 항목이 존재하지 않음(E-4·E-5) | `{scene} depends on missing "{dep}"` |
| `REF_SCENE_LOAD_FAILED` | E | F · R | `PackedScene` 로드 실패·`can_instantiate()==false`. 보안 검사(G10) 통과 뒤에만 로드 | `cannot load scene {path}` |
| `REF_MARKER_MISSING` | E | F · R | `HubSpec.player_spawn`·`stage_board_anchor`·NPC `hub_anchor` 이름의 노드가 `entry_scene`에 없음(DATA_MODEL §8.2.2). v0.7.18: `hub.collectibles[].marker` **경로**의 노드가 없음도 이 코드(R에서는 그 바람방울만 빼고 월드는 연다 — 3.4.11절 끝 "P6 새 선택 필드" 표) | `marker "{name}" not found in {scene}` |
| `REF_MARKER_NOT_UNIQUE` | E | F · R | 같은 마커 이름 노드가 씬에 2개 이상(E-5: Godot는 부모가 다르면 허용) | `marker "{name}" appears {count} times in {scene}` |
| `REF_MARKER_WRONG_TYPE` | E | F · R | `player_spawn`이 `Marker3D`가 아님(마커는 `Node3D` 계열이어야 함). v0.7.18: `hub.collectibles[].marker` 노드가 `Node3D` 계열이 아님 — v0.7.19(P6-EX N-EX-02): **R에서도** 이 코드(그 바람방울만 빼고 월드는 연다 — `REF_MARKER_MISSING`과 같은 처리) | `marker "{name}" must be {expected}, got {actual}` |
| `REF_UNKNOWN_SCRIPT_ID` | E | B | world.json의 훅 참조(S-7 대상 필드)가 manifest `scripts`에 없음 | `script_id "{id}" is not declared in manifest.scripts` |
| `REF_SCRIPT_HOOK_MISMATCH` | E | B | 참조 필드가 요구하는 훅 종류 ≠ 선언된 `hook`(예: `intro_cutscene`이 `hub_presentation` 스크립트) | `{field} needs hook "{expected}", "{id}" is "{actual}"` |
| `REF_UNUSED_SCRIPT` | W | B | 선언했지만 어디서도 참조하지 않는 스크립트 — 로드하지 않음 | `script "{id}" is declared but never referenced` |

#### 3.4.5 G6 월드 일관성

| 코드 | 심각도 | 단계 | 검사 | 메시지 |
|---|---|---|---|---|
| `WORLD_ID_MISMATCH` | E | B | `world_id` ≠ `module_id`(§8.2) | `world_id "{w}" must equal module_id "{m}"` |
| `WORLD_STAGE_IN_MULTIPLE_MISSIONS` | E | B | 한 스테이지가 미션 둘 이상에 속함(§8.3) | `stage "{s}" belongs to missions {list}` |
| `WORLD_MISSION_STAGE_MISMATCH` | E | B | 스테이지 `mission_id` ↔ `missions[].stage_ids` 불일치(§7.2) | `stage "{s}" says mission "{a}" but is listed in "{b}"` |
| `WORLD_OBJECTIVE_UNUSED` | W | B | 정의한 학습 목표를 어떤 스테이지도 쓰지 않음(REQ-WORLD-005 등 자동 검사의 보조) | `learning objective "{id}" is not used by any stage` |
| `WORLD_CATEGORY_NOT_COVERED` | W | B | manifest `learning_categories`의 분류를 다루는 스테이지가 없음, 또는 스테이지 `learning.concepts`가 manifest 분류 밖 | `category "{c}" is declared but not covered` |
| `WORLD_UNREACHABLE_CONTENT` | E | F | 새 저장에서 시작해 열린 스테이지를 모두 3별로 깬다고 가정하고 잠금 해제를 반복 계산해도 열리지 않는 스테이지·미션이 있음(잠금 순환·오타) — 아이가 막다른 길에 갇히지 않게 | `{kind} "{id}" can never be unlocked` |

#### 3.4.6 G7 스테이지 규칙 · 메커닉

| 코드 | 심각도 | 단계 | 검사(정본) | 메시지 |
|---|---|---|---|---|
| `STAGE_BOARD_SHAPE` | E | B | `tiles` 행 수 ≠ d, 행 길이 ≠ w, `heights` 모양·숫자(§7.3) | `board row {z} has length {len}, expected {w}` |
| `STAGE_UNKNOWN_LEGEND_CHAR` | E | B | `tiles` 글자가 병합된 legend에 없음, legend 키가 1글자·공백 아님 위반(§7.3) | `tile char "{c}" at [{x},{z}] is not in legend` |
| `STAGE_UNKNOWN_MECHANIC` | E | B | legend 값이 tile 메커닉이 아님, 엔티티 `type`이 entity 메커닉이 아님(MechanicRegistry, BRIEF §5, REQ-MOD-902) | `unknown {kind} mechanic "{id}"` |
| `STAGE_CELL_OUT_OF_BOARD` | E | B | 엔티티·액터 시작·목표 `cell`·힌트 `highlight_cells`가 보드 밖 | `cell [{x},{z}] is outside the {w}x{d} board` |
| `STAGE_ENTITY_TILE_NOT_ALLOWED` | E | B | 엔티티가 `allowed_tiles` 밖 타일 위(§6.2). 예: `timed_platform`은 `void` 위에만(§6.4) | `{type} cannot be placed on tile "{tile}"` |
| `STAGE_CELL_OCCUPIED` | E | B | 칸당 엔티티 1개(U-DM-05), 액터 시작 칸에 수집형이 아닌 엔티티, 시작 칸의 `coin`(자동 수집은 "들어갈 때"라 영영 수집되지 않음 — CODING_ENGINE §8.6·§2.8 제안) | `cell [{x},{z}] already holds "{id}"` |
| `STAGE_BAD_ENTITY_STATE` | E | B | `state`가 메커닉 `states` 밖. 또 `cycle` 메커닉(v1 `timed_platform`)에 `state`를 **주면** 오류 — 상태는 틱에서 계산하는 파생 상태다(§6.2 CycleSpec, §6.3 TP-6, §7.4) | `state "{s}" is not valid for {type}` |
| `STAGE_BAD_ENTITY_PARAM` | E | B | 메커닉 `params` 형식(없는 이름·타입·범위·필수 누락, `npc_id`·`line_key` 형식). `timed_platform`(D-031)은 **확정 범위**(§6.4 표·§6.2 CycleSpec): `period` 정수 2~8(기본 4), `solid_ticks` 1~`period`−1(기본 2), `phase` 0~`period`−1(기본 0) — 늘 있거나(`solid_ticks = period`) 늘 없는 퇴화 발판은 오류 | `param "{p}" of {type}: {rule}` |
| `STAGE_BAD_LINK` | E | B | `params.links` 대상이 없거나 `accepts_links`가 아님 | `link target "{id}" does not accept links` |
| `STAGE_ACTOR_START_INVALID` | E | B | 시작 칸이 `passable=false`이거나 `hazard≠none`, 또는 틱 0에 `gone`인 `timed_platform` 위(D-031 — 시작 칸에는 틱 0에 `solid`인 발판만, §6.3 TP-6) | `actor cannot start on {tile} at [{x},{z}]` |
| `STAGE_GOAL_INVALID` | E | B | 목표 종류 밖·파라미터 오류·대상 0개(`collect_all`)·`deliver` 대상이 NPC 아님·`resource_at_least`인데 `resource_rules` 없음·`collect_count` > 보드의 수(§7.5) | `goal[{i}] {type}: {rule}` |
| `STAGE_PALETTE_INVALID` | E | B | 없는 블록·비활성 블록(`BlockRegistry` — Phase 3의 `core/data/blocks/blocks.json`, 원본 `docs/coding-system/blocks.catalog.json` 30블록)·중복·`block_limits` 키 ⊄ `blocks`·`max_blocks` < `par.blocks`·함수/변수 상한(§7.6)·팔레트 블록의 최고 `level` > 스테이지 `learning.level`(`locked` 시작 블록 제외, REQ-PLAY-014, CODING_ENGINE §2.8) | `palette: {rule}` |
| `STAGE_PALETTE_INCONSISTENT` | W | B | `max_functions > 0`인데 `function_define`·`function_call`이 팔레트에 없음, `max_variables > 0`인데 변수 블록이 없음, `preset_variables` 수 > `max_variables`(CODING_ENGINE §2.8 — 경고) | `palette: {rule}` |
| `STAGE_HINTS_INVALID` | E | B | 레벨 1부터 빈틈없이 1~3개, `highlight_blocks` ⊆ 팔레트, `reveal_solution_prefix`는 레벨 3만·≤ ⌊par.blocks/2⌋(§7.8) | `hints: {rule}` |
| `STAGE_LIMITS_INVALID` | E | B | `execution_limits`가 범위 밖 — Core 상한·하한은 CODING_ENGINE §7.1 LIM-1(예: `max_steps` 1~20000, `max_run_ms` 1000~600000, `frame_step_budget` 10~2000). `ExecutionLimits.merge()`와 같은 규칙(§7.11) | `execution_limits.{k} {v} outside {min}..{max}` |
| `STAGE_RESOURCE_RULES_INVALID` | E | B | `resource_rules.fuel`이 있는데 액터 `resources.fuel` 없음, `fuel_cell`이 있는데 `resource_rules.fuel` 없음(CODING_ENGINE §8.6 제안) 등(§7.11) | `resource_rules: {rule}` |
| `STAGE_PROGRAM_INVALID` | E | B · F | `ProgramValidator.validate(program, ValidationContext.for_stage(stage, limits))`(CODING_ENGINE §4.1 — 게임과 같은 함수)가 `error`를 하나라도 냄. 대상: `starter_program`과 **첫 번째** 기준 해답(힌트 3단계가 앞부분을 보여 주므로 런타임에 쓰임) — B, 나머지 해답 전부 — F. `details.issue_code`는 CODING_ENGINE §4.2·§4.3의 검증 코드 34종(구조 22 + 의미 12) 중 하나. 해답의 `warning`(예: `unused_variable`)은 옮기지 않는다 | `{where}: program invalid ({issue_code} at {node_id})` |
| `STAGE_NO_THREE_STAR_SOLUTION` | E | B | `expect.success=true ∧ expect.stars=3`인 해답이 없음(§7.9 — 구조 검사라 싸다) | `no reference solution expects success with 3 stars` |
| `STAGE_GOALS_PRESATISFIED` | E | B | 시작 상태에서 `BoardSimulation.evaluate_goals()`가 이미 모두 충족 — 아무것도 안 해도 깨지는 스테이지(CODING_ENGINE §2.8 제안 코드를 그대로 채택). 보드를 만들기만 하고 실행하지 않으므로 싸다 | `all goals are already met at the start` |
| `STAGE_TUTORIAL_INVALID` | E / W | B | E: `tutorial` 단계 형식 — `advance_on` 값, `highlight.ui` 형식 `^[a-z_]+(:[a-z0-9_]+){0,2}$`, `cells` 보드 안(§7.12). W: `highlight.ui` 값이 `core/data/presentation/presets.json` `tutorial_targets`(값 정본 UI_UX_SPEC §5.12) 밖 — 강조 없이 말풍선만 보인다(§7.12 "모르는 값은 경고") | `tutorial[{i}]: {rule}` |

#### 3.4.7 F3 풀이 가능성 (§3.7)

| 코드 | 심각도 | 단계 | 검사 | 메시지 |
|---|---|---|---|---|
| `STAGE_SOLUTION_FAILED` | E | F | `expect.success=true`인데 실행 결과 실패(종료 실패·목표 미달·한도 초과). `details` = `RunReport.ended_by`·`failure.code`·`node_id`·`command_seq` | `solution "{id}" failed: {failure_code} at {node_id}` |
| `STAGE_SOLUTION_UNEXPECTED_SUCCESS` | E | F | `expect.success=false`인데 성공 | `solution "{id}" was expected to fail but succeeded` |
| `STAGE_SOLUTION_WRONG_FAILURE` | E | F | 실패는 했지만 `failure_code`가 `expect.failure_code`와 다름 | `solution "{id}" failed with {actual}, expected {expected}` |
| `STAGE_SOLUTION_STARS_MISMATCH` | E | F | `StarRater` 결과 ≠ `expect.stars` | `solution "{id}" earned {actual} stars, expected {expected}` |
| `STAGE_SOLUTION_COUNT_MISMATCH` | E | F | `blocks_used`·`commands_executed` ≠ `expect` | `solution "{id}" {field}={actual}, expected {expected}` |
| `STAGE_PAR_MISMATCH` | E | F | 성공한 해답 중 `blocks_used ≤ par.blocks`(그리고 `par.commands`가 있으면 `commands_executed ≤ par.commands`)인 것이 하나도 없음 → 3별이 불가능 | `no successful solution meets par ({blocks} blocks)` |
| `STAGE_PAR_LOOSE` | W | F | 성공 해답의 최소 `blocks_used` < `par.blocks` — par가 알려진 해답보다 느슨함(의도라면 무시) | `best known solution uses {best} blocks, par is {par}` |
| `STAGE_SOLUTION_NONDETERMINISTIC` | E | F | 같은 해답을 두 번 실행한 이벤트열이 다름(DATA_MODEL §6.3 결정성 — Core 버그 신호) | `solution "{id}" produced different events on re-run` |
| `STAGE_SOLUTION_FAULTED` | E | F | 실행기 내부 오류(VM 불변식 위반, `FAULTED`) — Core 버그 신호, 모듈 작성자 책임 아님을 메시지에 표시 | `engine fault while running "{id}" (Core bug?)` |

#### 3.4.8 G9 로컬라이즈 (§3.8)

| 코드 | 심각도 | 단계 | 검사(정본 §3) | 메시지 |
|---|---|---|---|---|
| `LOC_LOCALE_FILE_MISMATCH` | E | B | 문서 `locale` ≠ 파일 이름 로케일(§3.3) | `locale "{doc}" does not match file name "{file}"` |
| `LOC_NAMESPACE_MISMATCH` | E | B | `namespace` ≠ `module_id` | `namespace must be "{module_id}"` |
| `LOC_FOREIGN_KEY` | E | B | 다른 네임스페이스 키(`core.*`·다른 모듈) 정의 — Core 문구 덮어쓰기 시도(§3.1) | `key "{key}" is outside namespace "{module_id}"` |
| `LOC_BAD_KEY` | E | B | 키 정규식(§3.1 최소 3마디) | `"{key}" is not a valid localization key` |
| `LOC_EMPTY_MESSAGE` | E | B | 빈 문자열 값 | `message for "{key}" is empty` |
| `LOC_MESSAGE_TOO_LONG` | E | B | 2,000자 초과(§1.5) | `message for "{key}" has {n} chars (limit 2000)` |
| `LOC_BAD_PLACEHOLDER` | E | B | `{0}` 같은 숫자 자리표시자, 이름이 `[a-z_]+` 아님(§3.1) | `invalid placeholder "{p}" in "{key}"` |
| `LOC_MISSING_KEY` | E (ko·en) / W (그 밖 로케일) | B | 모듈 데이터가 참조하는 키(이 문서 §3.8 목록)가 그 로케일 카탈로그에 없음. `core.*` 참조는 Core 카탈로그에서 찾음 | `missing key {key} in {locale}` |
| `LOC_KEY_SET_MISMATCH` | E | B | `ko`와 `en`의 키 집합이 다름(REQ-L10N-002) — 참조되지 않은 여분 키 포함 | `key "{key}" exists in {a} but not in {b}` |
| `LOC_PLACEHOLDER_MISMATCH` | E | F | 같은 키의 자리표시자 이름 집합이 로케일마다 다름(`{count}` vs `{num}`) — 화면에 `{num}`이 그대로 보이는 버그 방지 | `placeholders differ for "{key}": {a} vs {b}` |
| `LOC_URL_IN_TEXT` | W(builtin) / E(external) | B* · F | 문장에 `http://`·`https://`·`www.` (R-8, D-023) | `message "{key}" contains a URL` |
| `LOC_UNUSED_KEY` | W | F | 어떤 데이터·훅 소스 문자열에서도 참조하지 않는 키 | `key "{key}" is never referenced` |
| `LOC_PLURAL_PAIR_INCOMPLETE` | W | F | `.one`만 있고 `.other`가 없음(또는 반대)(§3.1) | `plural key "{key}" lacks its pair` |

#### 3.4.9 G10 보안 (§3.6) · 크기

| 코드 | 심각도 | 단계 | 검사 | 메시지 |
|---|---|---|---|---|
| `SECURITY_PATH_ESCAPE` | E | B | AssetRef에 `..`, 앞 `/`, `res://`, `user://`, 드라이브 문자, `\`(§1.6) | `path "{path}" escapes the module root` |
| `SECURITY_SCRIPT_IN_EXTERNAL` | E | B | **S-1**: external 모듈에 `.gd`가 있거나 `scripts`가 비어 있지 않음. 그 파일은 `load()`하지 않는다 | `scripts are not allowed in external modules: {path}` |
| `SECURITY_UNDECLARED_SCRIPT` | E | B | **S-2**: 선언되지 않은 `.gd`(builtin) | `{path} is not declared in manifest.scripts` |
| `SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR` | E | B | **S-3**: `.gd`·`scripts[].path`가 `scripts/` 밖 | `script {path} must be under scripts/` |
| `SECURITY_UNKNOWN_HOOK` | E | B | `scripts[].hook`이 Core 훅 목록(`hub_presentation`·`cutscene`·`npc_dialogue`) 밖 | `unknown hook kind "{hook}"` |
| `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER` | E | B* · F | **S-4**: 정적 소스 검사(허용 식별자 목록, ARCHITECTURE §5.12.3 + 이 문서 §6.4 보강). 원본 `.gd` 텍스트를 읽을 수 있을 때 부팅에서도. **(v0.7.7 — R-α RA-02)** 멤버 변수 초기화식은 **상수 식만**(리터럴 · `const` 이름 · 값 타입 생성자(인수도 상수 식) · 그 연산): 자기·전역 함수 호출 · 메서드 호출 · `var` 멤버 참조는 `details.rule = member_init` — 초기화식은 `new()` 안에서 돈다(훅 메서드 호출이 아니라 HookHost 계측 밖이던 자리, 실측 1,841 ms 멈춤) | `{path}:{line} uses forbidden "{token}"` |
| `SECURITY_SCRIPT_PARSE_ERROR` | E | F · R | 스크립트 컴파일 실패(Logger 오류 수 증가 또는 `can_instantiate()==false`, A1: 깨진 스크립트도 `load()` non-null) | `script {path} failed to compile` |
| `SECURITY_SCRIPT_BAD_BASE` | E | F · R | **S-5**: `get_base_script()` 사슬에 그 `hook`의 Core 기반 클래스가 없음 | `{path} must extend {base}` |
| `SECURITY_SCRIPT_ABSTRACT` | E | F · R | **S-6**: `is_abstract()==true` 또는 `can_instantiate()==false` | `{path} is abstract or not instantiable` |
| `SECURITY_SCENE_HAS_SCRIPT` | E | B · B* · F | **D-030**: 씬·리소스가 Script를 참조 — 외부 스크립트는 `get_dependencies()`로 **B**(E-4), 내장 `[sub_resource type="GDScript"]`·`script = ` 속성은 텍스트로 **B*/F**(E-2). **(v0.7.6 — P4-K E-K1)** 값 안 `Resource("….gd")`(씬 로드 때 그 스크립트를 바로 로드한다 — `get_dependencies()`에 나오지 않음)·`[gd_resource … script_class=…]`도 이 코드 | `{scene} references a script ({how})` |
| `SECURITY_SCENE_EXTERNAL_DEPENDENCY` | E | B | 씬 의존이 모듈 밖이며 공개 Core 경로(이 문서 §2.1)도 아님 | `{scene} depends on "{dep}" outside the module` |
| `SECURITY_SCENE_UID_MISMATCH` | E | B · F · R | (v0.5, ARCH_REVIEW AR3-101 — E-14·E-15) 씬·리소스의 `ext_resource`에 `uid`가 있는데 ① 그 uid가 가리키는 파일(`ResourceUID`)이 `path`와 다르거나 ② 그 uid를 풀 수 없음(등록 안 됨 — 복사·삭제로 낡은 uid) ③ (v0.6, AR3-201) `path` 칸에 uid를 적은 한 조각 꼴(`path="uid://…"` — 손으로 쓴 꼴, 풀리든 안 풀리든). Godot는 uid를 우선해 path에 적힌 것과 **다른 파일**을 로드한다(E-14). B: `get_dependencies()`의 `"<uid>::<type>::<path>"`를 `ResourceUID`로 풀어 정수 id·경로로 비교(로드 없음 — §3.6.2 ①). F = FULL이 B를 포함, R = 월드 진입 재확인이 인스턴스 트리의 파일마다 ①을 다시 돈다(§3.6.2 ⑤). external 모듈의 uid는 게임의 uid 표에 없으므로 `uid=`가 있으면 언제나 ②(§3.6.2 ⑥) | `{scene}: ext_resource "{path}" has uid {uid} that {how}` (`how` = `points to "{target}"` 또는 `cannot be resolved`) |
| `SECURITY_SCENE_METHOD_TRACK` | E | B* · F · R | **D-030 개정(QD-14)**: Animation에 `type = "method"`(메서드 호출) 트랙이 있음 — 스크립트 없이 임의 메서드를 부른다(E-12). 텍스트 `tracks/<n>/type = "method"`(B*·F), 바이너리·런타임은 `Animation.track_get_type() == TYPE_METHOD`(F·R, E-13) | `{scene}: animation "{anim}" has a method track ({path})` |
| `SECURITY_SCENE_EXPRESSION` | E | B* · F · R | 식 문자열을 담는 속성이 비어 있지 않음 — `advance_expression`(AnimationTree 상태 기계 전이) 등 이 문서 §3.6.2a `forbidden_properties`의 이름. `Expression`은 노드 메서드 사슬을 실행한다(E-12) | `{scene}: property "{prop}" holds an expression` |
| `SECURITY_SCENE_CONNECTION` | E | B* · F · R | 씬에 신호 연결이 있음 — 텍스트 `[connection` 절, 바이너리·런타임 `SceneState.get_connection_count() > 0`. 모듈 씬은 연결을 하나도 갖지 않는다(동작은 Core가 마커에 붙인다, D-030) | `{scene}: signal connection {signal} -> {method} is not allowed` |
| `SECURITY_SCENE_PATH_ESCAPE` | E | B* · F · R | `NodePath` 값(노드 속성·애니메이션 트랙 경로·`root_node` 등)이 절대 경로(`/…`)이거나, 가진 노드 기준으로 풀었을 때 **씬 루트 밖**으로 나감(`..`가 깊이보다 많음). AnimationPlayer가 씬 루트이면 기본 `root_node = ..`가 밖을 가리키므로 같은 오류. 규칙은 이 문서 §3.6.2a | `{scene}: node path "{path}" on {node} leaves the scene` |
| `SECURITY_SCENE_FORBIDDEN_TYPE` | E | B* · F · R | 노드 타입(`[node … type=`)·내장/외부 리소스 타입(`[sub_resource type=`·`[ext_resource type=`)이 이 문서 §3.6.2a 허용 목록 밖 — 예: `AnimationTree`·`AnimationNode*`(식 운반체), `Shader`·`ShaderMaterial`·`VisualShader*`(GPU 코드, D-033), 내장 `PackedScene`(검사 밖 노드·연결을 숨김), `Camera3D`·`Timer`·`HTTPRequest`·`SubViewport`. **(v0.7.6 — P4-K E-K1)** 값 안 생성자가 §3.6.2a 값 생성자 허용 목록 밖(`Resource(…)`·`Object(…)`·`Callable()` 등 — 로드 때 리소스를 로드하거나 엔진 객체를 만든다) | `{scene}: type "{type}" is not allowed in module scenes` |
| `SECURITY_SCENE_FORBIDDEN_PROPERTY` | E | B* · F · R | 허용 목록 밖 애니메이션 트랙 종류, 값·베지어 트랙이 허용 목록 밖 속성을 씀(예: `:script`·`:process_mode`·`:owner`), 노드 머리의 `groups=`(Core가 그룹으로 부르는 노드가 되지 않게). **(v0.7.6 — P4-K)** 허용 목록 밖 노드 머리 키(`instance_placeholder` 등)·모르는 절·`BoneAttachment3D` 외부 뼈대 속성, 그리고 **텍스트 구조**(`what = syntax` — 한 줄에 값·절 머리가 둘 이상, 절 머리 뒤 같은 줄의 내용, `;` 로 시작하는 줄, 닫히지 않은 문자열: 엔진은 그 자리에서 새 절·키를 읽으므로 숨김 통로 — §3.6.2 ② -0) | `{scene}: {what} "{name}" is not allowed` |
| `SECURITY_EXTERNAL_BINARY_RESOURCE` | E | B | external 모듈의 `.scn`·`.res`(바이너리) — 로드 전 텍스트 검사가 불가능하므로 거부 | `binary resources are not allowed in external modules: {path}` |
| `SECURITY_IMPORT_SCRIPT` | E | F | 원본 트리의 `*.import` 파일이 가져오기 후처리 스크립트(`import_script/path`)나 루트 스크립트(`nodes/root_script`)를 지정 — 에디터·CI의 `--import`에서 코드가 돈다. `.import`는 **텍스트로만** 읽는다: `ModuleSourcePort.raw_file_exists()`·`read_text()`(ARCHITECTURE §5.5, 로드 없음 — `ModuleProbePort`를 쓰지 않는다). 내보낸 빌드에는 원본 `.import`가 없으므로 CI(FULL) 전용. **(v0.7.6 — P4-K)** 값(여러 줄 값의 안쪽 줄 포함)에 스크립트 경로·`Resource(`·`Object(`가 있어도 같은 코드(공백을 지우고 비교 — `.import`는 엔진이 ConfigFile로 읽을 때 그 자리에서 로드·생성한다) | `{file} sets an import script` |
| `SIZE_TOO_MANY_STAGES` | E | B | `stage_list` > 64(§1.5) | `stage_list has {n} stages (limit 64)` |
| `SIZE_ASSET_LARGE` | W | F | 자산 파일 > 8 MiB, 텍스처 > 2048 px(값은 PERFORMANCE_PLAN이 확정) | `{path} is {size} (budget {limit})` |
| `SIZE_MODULE_LARGE` | W | F | 모듈 전체 > 64 MiB(PERFORMANCE_PLAN 확정) | `module is {size} (budget {limit})` |
| `SIZE_THUMBNAIL` | W | F | 썸네일이 512×288이 아님(이 문서 §11.3) | `thumbnail is {w}x{h}, recommended 512x288` |

보드 크기(1×1~16×16)·높이(0~9)·엔티티 수(≤128)·프로그램 노드 수·깊이·함수/변수 수 한도(DATA_MODEL §1.5)는 해당 필드의 `STAGE_BAD_VALUE`(그리고 프로그램은 `STAGE_PROGRAM_INVALID` 안의 `too_many_nodes`·`too_deep`)로 보고한다. 보드가 스키마 상한 안이지만 콘텐츠 기본안 12×12를 넘으면 같은 `STAGE_BAD_VALUE`를 **경고**로 낸다(D-038, 이 문서 §3.4 머리의 소프트 규칙).

#### 3.4.10 모듈 간 X — 의존성 (§5.4)

| 코드 | 심각도 | 단계 | 검사(§9.3) | 메시지 |
|---|---|---|---|---|
| `DEP_MISSING` | E | B | 필수 의존 모듈이 어느 소스에도 없음 | `required dependency "{id}" is not installed` |
| `DEP_OPTIONAL_MISSING` | W | B | `optional: true` 의존이 없음 | `optional dependency "{id}" is not installed` |
| `DEP_VERSION_MISMATCH` | E | B | 대상 `module_version`이 `[min_version, max_version_exclusive)` 밖 | `"{id}" {found} is outside [{min}, {max})` |
| `DEP_OPTIONAL_MISMATCH` | W | B | 선택 의존이 범위 밖 → 없는 것으로 취급 | `optional "{id}" {found} is outside [{min}, {max}); ignored` |
| `DEP_BAD_RANGE` | E | B | `min_version ≥ max_version_exclusive` | `empty version range [{min}, {max})` |
| `DEP_SELF` | E | B | 자기 자신에 의존 | `module depends on itself` |
| `DEP_DUPLICATE` | E | B | 같은 `module_id`를 두 번 선언 | `dependency "{id}" listed twice` |
| `DEP_CYCLE` | E | B | 필수 의존 그래프의 순환(강한 연결 요소 크기 ≥ 2) — 고리의 모든 모듈 | `dependency cycle: {a} -> {b} -> … -> {a}` |
| `DEP_TRUST_MISMATCH` | E | B | builtin 모듈이 external 모듈에 의존(출시 콘텐츠가 사용자 콘텐츠에 묶이지 않게) | `builtin module cannot depend on external "{id}"` |
| `DEP_FAILED` | E | B | 필수 의존 대상이 `quarantined`·`disabled_dependency` → 상태 `disabled_dependency`(전파) | `required dependency "{id}" is not available ({status})` |

#### 3.4.11 런타임 보고 코드 (R) — 부팅 상태를 바꾸지 않고 `issues[]`에 덧붙인다(§4.1)

| 코드 | 심각도 | 언제 | 처리 | 메시지 |
|---|---|---|---|---|
| `REF_ENTRY_SCENE_FAILED` | E | 월드 진입 | 월드맵 복귀, 이번 실행 동안 그 월드 `unavailable`. `reason` ∈ {`load_failed`, `marker_missing`, `scene_rules`(§3.6.2 ⑤ — 인스턴스화 전 씬 규칙 위반, `details.codes`에 위반 코드)} | `entering world failed: {reason}` |
| `HOOK_LOAD_FAILED` | E | 훅 첫 생성(ModuleScriptLoader) | 그 훅만 끄고 기본 연출. S-5·S-6·컴파일 실패 포함(CI가 먼저 잡아야 정상) | `hook "{id}" could not be created: {reason}` |
| `HOOK_RUNTIME_ERROR` | E | 훅 호출(v0.7.7: 훅 생성 — 로더 instantiate의 load()·new()·멤버 초기화식 포함, RA-02) 전후 Logger 오류 수 증가(S-9) | 그 실행 동안 훅 끄기, 기본 연출 | `hook "{id}" raised {n} errors in {method}` |
| `HOOK_TIMEOUT` | E | 컷신이 제한 시간(기본 60 s) 안에 `finish()` 안 함 · **훅 호출 하나(또는 훅 생성 — v0.7.7 RA-02)가 500 ms를 넘어 그 훅을 끔**(H-6·S-9 — Q-H1. 50 ms 넘음은 코드 없는 WARN `hook call slow`) | 강제 종료·기본 흐름(**컷신 60 s 초과 = 대체 카드를 다시 틀지 않고 흐름을 잇는다** — Q-H2) | `cutscene "{id}" did not finish within {sec}s` |
| `HOOK_FACADE_REJECTED` | W | 파사드가 요청을 거부(남의 Callable, 예약 상한 초과 등, 이 문서 §6.4) | 그 호출만 무시 | `facade rejected {method}: {reason}` |

**개수 요약**(이 표의 정본 개수 — 스크래치 스크립트로 셈, §14.6): 공통 스키마 28 + G0·G1 17 + G3·G4 15 + G5 15 + G6 6 + G7 20 + F3 9 + G9 13 + G10·크기 **24** + X 10 = **검증 코드 157개**(중복 0), 런타임 코드 5개(+ **Core 카탈로그 전용 코드 5개** — 아래 §3.4.12, v0.7: 모듈 검증 코드가 아니므로 157·M6·MT-164 `--list-codes`에 세지 않는다). 가장 이른 단계 기준: **B 121**(부팅·CLI 모두) · **B* 12**(부팅 조건부: 어휘 4·`LOC_URL_IN_TEXT`·`SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER`·씬 실행 데이터 6, FULL에서는 항상) · **F 24**(CLI·CI 전용, 그중 7개 — 씬 로드·마커 4개, 스크립트 로드 3개 — 는 런타임 R에서도 다시 확인). 씬 실행 데이터 6종(`SECURITY_SCENE_METHOD_TRACK`·`_EXPRESSION`·`_CONNECTION`·`_PATH_ESCAPE`·`_FORBIDDEN_TYPE`·`_FORBIDDEN_PROPERTY`)은 바이너리 builtin(F)·월드 진입(R)에서도 다시 확인한다. `STAGE_PROGRAM_INVALID`·`SECURITY_SCENE_HAS_SCRIPT`처럼 단계가 둘 이상인 코드는 가장 이른 단계로 셌다. 셈: `<scratchpad>/B2/py/count_codes.py`(v0.4: +6 — 수정 라운드 2, Queen QD-14 / **v0.5: +1 `SECURITY_SCENE_UID_MISMATCH`(B) — 수정 라운드 2-보충, AR3-101**. 검증: R1 `check_ids`의 §3.4 코드 추출과 같은 규칙으로 157 — v0.7부터 §3.4.12 Core 전용 5개는 그 추출에 함께 잡히지만 이 합계에는 넣지 않는다).

**P5 새 선택 필드가 내는 코드**(v0.7.10 — Phase 5 착수 계약, Queen D-095. **새 코드 없음** — 157·M6·`--list-codes` 불변. 필드 정의는 DATA_MODEL, 검증 구현 P5-V):

| 필드(DATA_MODEL) | 단계 | 코드 |
|---|---|---|
| 허브 `state_props[].hidden_when`(§8.2.2) | B | 꼴 = UnlockSpec 공통 검사(`visible_when`과 같은 함수 — `WORLD_WRONG_TYPE`·`WORLD_BAD_VALUE`·`WORLD_MISSING_FIELD` …) · `visible_when`·`hidden_when` 둘 다 없음 = `WORLD_MISSING_FIELD`(`…visible_when` — 옛 "visible_when 필수"와 같은 자리) · 이 모듈 대상 없음 = `REF_UNKNOWN_ID` · 다른 모듈 대상 없음 = `REF_UNLOCK_TARGET_MISSING`(경고 / 세트 검사 오류) |
| 월드 `completion.finale`(§8.2) | B | bool이 아님 = `WORLD_WRONG_TYPE` |
| 스테이지 `solve_together`(§7.8) | B | 객체·null이 아님 = `STAGE_WRONG_TYPE` · `npc_id` 없음 = `STAGE_MISSING_FIELD` · NsId 꼴이 아님 = `ID_BAD_NSID` · 모르는 키 = `STAGE_UNKNOWN_FIELD`(경고) · 이 모듈 `npcs[]`에 없음 = `REF_UNKNOWN_ID` |
| 스테이지 `presentation.fog_radius`(§7.12) | B | 1~16 밖 = `STAGE_BAD_VALUE`(P4부터 그대로 — P5에 새로 생긴 것은 그리기뿐) |
| 스테이지 `presentation.fog_reveal`(§7.12 — v0.7.13, Queen D-098 CR-C3-5) | B | 배열·null이 아님 · 원소가 문자열이 아님 = `STAGE_WRONG_TYPE` · 이 스테이지 `entities`에 없는 id = `REF_UNKNOWN_ID`(G7 — 스테이지 안 참조) |
| 스테이지 `presentation` 안 모르는 키(§7.12 — v0.7.13) | B | `STAGE_UNKNOWN_FIELD`(경고 — DATA_MODEL R-5, `x_` 확장 키 제외. 전에는 경고 없이 지나갔다) |

**P6 새 선택 필드가 내는 코드**(v0.7.18 — Phase 6 착수 계약, Queen D-111 Q-PB-6. **새 코드 없음** — 157·M6·`--list-codes` 불변. 필드 정의 = DATA_MODEL §8.2.2 HubCollectible, 검증·스키마 내보내기 구현 = P6-PR):

| 필드(DATA_MODEL) | 단계 | 코드 |
|---|---|---|
| 허브 `collectibles`(§8.2.2) 배열 | B | 배열이 아님 = `WORLD_WRONG_TYPE` · 17개 이상 = `WORLD_BAD_VALUE` · 원소가 객체가 아님 = `WORLD_WRONG_TYPE` · 원소 안 모르는 키 = `WORLD_UNKNOWN_FIELD`(경고, `x_` 제외) |
| `collectibles[].collectible_id` | B | 없음 = `WORLD_MISSING_FIELD` · NsId 꼴 아님 = `ID_BAD_NSID` · 접두가 자기 `module_id`가 아님 = `ID_FOREIGN_NAMESPACE` · 모듈 안 다른 NsId와 같음 = `ID_DUPLICATE` |
| `collectibles[].marker` | B · F · R | 없음 = `WORLD_MISSING_FIELD` · 경로 꼴(마디 `^[A-Z][A-Za-z0-9]*$`, `/`로 1~4마디) 아님 = `WORLD_BAD_VALUE`(B) · 한 월드 안 같은 경로 둘 = `ID_DUPLICATE`(B, `scope` = `hub.collectibles.marker`) · 허브 씬에 그 경로 노드 없음 = `REF_MARKER_MISSING`(F — 오류) · `Node3D` 계열이 아님 = `REF_MARKER_WRONG_TYPE`(F). **런타임(R)**: 진입 때 경로 노드가 없으면 그 바람방울만 빼고 `REF_MARKER_MISSING`을, 노드가 `Node3D` 계열이 아니면 같은 처리로 `REF_MARKER_WRONG_TYPE`을(v0.7.19 — P6-EX N-EX-02) `issues[]`에 덧붙인다(phase `runtime` · 로그 WARN) — **월드는 그대로 열린다**(NPC·생성 지점 마커와 달리 진입 실패 `REF_ENTRY_SCENE_FAILED`로 올리지 않는다: 바람방울 하나 때문에 섬 전체를 닫지 않게) |
| `collectibles[].coins` | B | 없음 = `WORLD_MISSING_FIELD` · 정수 아님 = `WORLD_NOT_INTEGER` · 0~100 밖 = `WORLD_BAD_VALUE` |
| `collectibles[].visible_when` | B | 꼴 = UnlockSpec 공통 검사(StateProp `visible_when`과 같은 함수) · 이 모듈 대상 없음 = `REF_UNKNOWN_ID` · 다른 모듈 대상 없음 = `REF_UNLOCK_TARGET_MISSING`(경고 / 세트 검사 오류) |
| (Core 0.2.x가 0.3.0용 모듈을 읽을 때) | B | `WORLD_UNKNOWN_FIELD` 경고 후 무시(R-5) — 그래서 `collectibles`를 쓰는 모듈은 `minimum_core_version` 0.3.0(10.3절 "Phase 6" 줄) |

#### 3.4.12 Core 카탈로그 전용 코드 — 모듈 검증 코드가 아니다 (v0.7, Phase 1 구현 — P1-C N-C02)

Core 번역 카탈로그(`localization/<locale>/*.json`)는 모듈이 아니지만 같은 해석기(`JsonCatalogLoader` — application/localization)를 써서 **같은 코드 이름**(`JSON_*`·`F_*`→`LOC_*`·`VERSION_SCHEMA_UNSUPPORTED`·`SIZE_FILE_TOO_LARGE`·위 §3.4.8의 `LOC_*`)으로 문제를 낸다. 아래 5개는 Core에만 있는 규칙(ARCHITECTURE §5.14.8 LC-1)용이다 — 모듈 검증기(G9)는 이 코드를 내지 않고, 위 개수 요약·M6·`--list-codes`에 들어가지 않는다. 여기 두는 이유: 코드 이름의 정본이 이 표 하나여야 보고·테스트·로그가 같은 키를 쓴다(DATA_MODEL §13 `issues[].code`와 같은 계열 `LOC_`). Core 카탈로그 문제는 **Core 버그**라 부팅이 BOOT_ERROR로 간다(`LocalizationManager.load_core_catalogs()` → `BokoError.code = core_catalog_invalid`).

| 코드 | 심각도 | 단계 | 검사(정본 절) | 메시지 |
|---|---|---|---|---|
| `LOC_ASSET_KEY` | E | Core 부팅·CI(L10N-T01~T04) | 카탈로그 키가 Core 자산 키 접두(DATA_MODEL §3.2 예약 제외 행 — `core.mat.*` 등)를 씀(ARCHITECTURE §5.14.8 LC-1) | `key "{key}" uses a reserved asset-key prefix` |
| `LOC_DUPLICATE_KEY` | E | Core 부팅·CI | 같은 로케일의 두 파일에 같은 키(LC-1) | `key "{key}" is defined in two files ({file})` |
| `LOC_READ_FAILED` | E | Core 부팅 | 카탈로그 파일을 읽지 못함(`CoreDataPort.read_catalog` 상태가 `ok` 아님) | `cannot read catalog ({status})` |
| `LOC_NO_FILES` | E | Core 부팅 | 로케일 폴더에 카탈로그 파일이 없음 | `no catalog files for locale "{locale}"` |
| `LOC_BAD_LOCALE` | E | Core 부팅 | `localization/` 아래 폴더 이름이 로케일 꼴이 아님(DATA_MODEL §3.3) | `catalog folder "{name}" is not a locale` |

### 3.5 JSON 엄격성

관련 REQ: REQ-MOD-036·039·042 · 정본: DATA_MODEL §1.2 R-2·R-6, §1.3, F-1~F-5 · 결정 기록: ADR-0015

#### 3.5.1 왜 따로 검사하나

Godot `JSON`은 **끝 쉼표·중복 키·앞자리 0 숫자를 오류 없이 받아 준다**(F-4·F-5·E-7). 중복 키는 뒤 값이 조용히 이긴다 — 작성자는 `"par": {"blocks": 5}`를 고쳤다고 생각했는데 아래쪽 옛 값이 쓰이는 식의 버그가 생긴다. 끝 쉼표·`01`은 Python `json`·JSON Schema 도구·향후 Creator SDK가 거부한다(이식성). 그래서 **파싱과 별도로** 어휘(토큰) 검사를 한다.

#### 3.5.2 순서

```text
① 크기(파일을 읽기 전 — SIZE_FILE_TOO_LARGE)  ② 바이트 읽기  ③ BOM(앞 3바이트 — JSON_BOM)
④ Godot JSON.parse → 실패면 JSON_PARSE_ERROR(줄 +1) 후 그 파일 종료
⑤ (strict_lexical이 켜졌으면) StrictJsonScanner — 문법이 맞다는 전제에서 돌므로 단순하다
⑥ 최상위 객체 확인(JSON_NOT_OBJECT) → 스키마 변환(from_dict, 정수 검사 포함 — 항상)
```

#### 3.5.3 `StrictJsonScanner` (domain, `core/domain/module/schema/strict_json_scanner.gd`)

```gdscript
class_name StrictJsonScanner
extends RefCounted
## 문법이 맞는 JSON 바이트에서 Godot가 놓치는 것만 찾는다. 파일·엔진 API를 쓰지 않는다(domain).
const MAX_DEPTH := 64
static func scan(bytes: PackedByteArray, max_depth: int = MAX_DEPTH) -> Array[LexIssue]: ...

class_name LexIssue
extends RefCounted
var code: StringName          # &"JSON_DUPLICATE_KEY" | &"JSON_TRAILING_COMMA" | &"JSON_NONSTANDARD_NUMBER" | &"JSON_DEPTH_EXCEEDED" | &"JSON_PARSE_ERROR"(v0.7.1 날 제어 문자 — §3.4.2)
var offset: int               # 바이트 위치
var line: int                 # 1부터
var first_line: int           # 중복 키의 첫 위치(그 밖에는 0)
var detail: String            # 키·문자
var json_path: String = "$"   # v0.7(P1-D) — P-7 "모든 문제에 json_path". 문제가 있을 때만 계산
```

- 바이트를 한 번 훑는다. 문자열은 `PackedByteArray.find(0x22)`로 닫는 따옴표까지 건너뛰고(앞 백슬래시 개수가 짝수인지로 이스케이프 판정), 객체 프레임마다 키 집합(`Dictionary`)을 둔다. 키에 백슬래시가 있을 때만 이스케이프를 풀어 비교한다(`"a"`와 `"\u0061"`도 중복으로 잡음 — 시제품은 풀지 않았으므로 Phase 1 구현에서 추가. v0.7.1: **서로게이트 쌍 `"\uD83D\uDE00"`은 Godot처럼 한 글자로 합쳐** 리터럴 `"😀"`과도 중복으로 잡는다 — 짝 없는 반쪽은 글자로 만들지 않는다, 검토 A-09). 문자열 안 날 제어 문자(§3.4.2 `JSON_PARSE_ERROR`)는 값별 "다음 위치" 커서로 본다(파일 앞에서 다시 훑지 않음).
- 줄 번호·JSON 경로는 **문제가 있을 때만** 계산한다(v0.7.1: 줄 = 처음 문제가 날 때 만든 줄바꿈 위치 목록의 이분 탐색 — 값은 "그 위치까지의 `\n` 수 + 1" 그대로, 경로 = 쌓아 둔 객체·배열 프레임). 깨끗한 파일에는 추가 비용이 없다. **문제가 많아도 시간은 바이트 수 + 문제 수에 비례한다**(문제마다 앞부분을 다시 세지 않는다 — Phase 1 수정 라운드 검토 A-10, I-8). 파일당 기록 개수 상한은 두지 않았다 — 상한은 보고 형태를 바꾸므로 P4에서 정한다(§14.1 U-MS-19). **v0.7.4(Queen D-074 Q-P4-13)**: 파일당 처음 200개 + "나머지 n개 생략" 경고 1줄로 정했다(구현 P4-M).
- 시제품(`<scratchpad>/B2/godot/p/lex.gd`, 약 90줄)이 E-8의 함정을 모두 통과했다. 테스트 MT-100~106이 같은 사례를 고정한다.

#### 3.5.4 결정 — 어휘 검사를 부팅에서도 하는가 (DATA_MODEL U-DM-10)

| 실행 맥락 | 어휘 검사 | 근거 |
|---|---|---|
| CLI·CI(`validate_modules.gd`, 테스트) | **항상** | 품질 게이트. 출시되는 builtin 바이트는 반드시 여기를 지난다 |
| 부팅 · external 소스 | **항상** | CI 보증이 없는 콘텐츠 |
| 부팅 · builtin · 디버그 빌드(에디터 F5·개발 런처) | **항상** | 모듈을 고치는 개발자가 CI 전에 바로 본다 |
| 부팅 · builtin · **릴리스 빌드** | **생략** | ① PCK 안 builtin 파일은 CI가 같은 코드로 검사한 바이트 그대로이고 실행 중 바뀌지 않는다 → 다시 검사해도 얻는 안전이 0 ② 부팅 검사 중 가장 비싸다: 구조가 많은 파일에서 `JSON.parse`의 **5.4배**(E-9) ③ 생략해도 의미가 바뀌지 않는다(CI가 중복 키를 거부했으므로 런타임에 중복 키가 없다) |

- 구현: `ValidationOptions.strict_lexical: StrictMode = AUTO` — `AUTO`는 위 표대로 푼다(`trust == external or platform.is_debug_build()`). CLI 플래그 `--strict-lexical=always|auto|never`(기본 `always`).
- **정수 필드 검사(§1.3)는 언제나 한다** — 스키마 변환의 일부이고 비용이 거의 없다(값 하나당 비교 1회).
- 남는 위험과 대책: CI를 건너뛰고 만든 릴리스 빌드라면 builtin의 중복 키를 못 잡는다 → Phase 8 릴리스 절차에 "내보내기 직전 같은 소스 트리로 `validate_modules.gd --all --profile full` PASS" 를 게이트로 넣는다(§9.5, TEST_PLAN 전달). 같은 표를 `B*` 검사(스크립트 정적 검사·씬 내장 스크립트 텍스트 검사·URL 검사)에도 적용한다.

### 3.6 보안 검사 (D-008 개정 · D-030 · DATA_MODEL §9.5 S-1~S-9 · ARCHITECTURE §11.2)

관련 REQ: REQ-MOD-043·044·045·901·903, REQ-SAFE-801·901

#### 3.6.1 S-1~S-9를 언제 어디서 확인하나

| # | 조건 | 부팅(BOOT) | CLI·CI(FULL) | 런타임 | 코드 |
|---|---|---|---|---|---|
| S-1 | 실제 신뢰 = builtin | 파일 목록만 본다. external에 `.gd`·`scripts` 있으면 오류, **로드하지 않음** | 같음 | `ModuleScriptLoader`가 `trust != builtin`이면 `load()`를 부르지 않고 null | `SECURITY_SCRIPT_IN_EXTERNAL` |
| S-2 | 선언된 것만 | ✔ | ✔ | 로더는 등록된 manifest의 선언만 받는다 | `SECURITY_UNDECLARED_SCRIPT` |
| S-3 | `scripts/` 안 | ✔ | ✔ | 로더가 경로 접두를 다시 확인 | `SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR`, `SECURITY_PATH_ESCAPE` |
| S-4 | 정적 소스 검사 | `B*`: 원본 `.gd` 텍스트를 읽을 수 있을 때(디버그·원본 트리). 내보낸 빌드는 스크립트 원문을 담지 않는다(**v0.7.7 실측** — `script_export_mode=2`: `x.gdc` + 내보내기 `x.gd.remap`, §14 U-MS-04) → 못 읽으면 CI 보증에 기댐 | ✔ 항상 | (v0.7.7 — R-α RA-03, Queen D-086) 훅 로더가 첫 생성 때 원문을 읽을 수 있으면 검사(원본 트리 — 원문이 없으면 거부 `source_unreadable`) · **내보낸 빌드에서 원문이 없으면 건너뛰고 CI 보증**(S-5·S-6은 그대로). 판별 = `res://project.godot` 없음(PCK에는 `project.binary`만). 실측: 내보낸 릴리스 빌드에서 W1 오프닝 훅이 실제 훅으로 돈다(`tools/module_validator/check_export_hooks.sh` — 고치기 전 늘 대체 카드) | `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER` / `HOOK_LOAD_FAILED` |
| S-5 | 훅 기반 클래스 상속 | ✘ **로드하지 않는다**(E-3: 로드 = `_static_init` 실행) | ✔ builtin을 S-1~S-4 통과 뒤 로드해 `get_base_script()` 사슬 확인 | 첫 생성 때 같은 검사, 실패하면 훅만 끔 | `SECURITY_SCRIPT_BAD_BASE` / `HOOK_LOAD_FAILED` |
| S-6 | `is_abstract()==false`·`can_instantiate()` | ✘ | ✔ | 위와 같음 | `SECURITY_SCRIPT_ABSTRACT`, `SECURITY_SCRIPT_PARSE_ERROR` / `HOOK_LOAD_FAILED` |
| S-7 | world.json 참조 일치 | ✔ | ✔ | — | `REF_UNKNOWN_SCRIPT_ID`, `REF_SCRIPT_HOOK_MISMATCH` |
| S-8 | 훅 메서드만 호출·파사드만 전달·퍼즐 모드 호출 없음 | 설계 규칙(ARCHITECTURE §5.12) | 계층 검사(`module_scripts` → `module_hooks`만) | `HookHost` API가 파사드 타입만 받는다. MT-095 | — |
| S-9 | 런타임 오류·시간 초과 시 끄기 | — | — | Logger 오류 수 비교·호출 시간(50/500 ms — H-6)·컷신 60 s. **v0.7.7(RA-02)**: 훅 **생성**(로더 `instantiate` — `load()`·`new()`, `new()`가 멤버 초기화식을 돌린다)도 같은 계측. 시간 = 시계 − 트리 일시정지 동안(일시정지 중 예약·60 s가 흐르지 않음 — R28 시험) | `HOOK_RUNTIME_ERROR`, `HOOK_TIMEOUT` |

- **검사 시점(DATA_MODEL v0.3 §9.5·ARCHITECTURE v0.3 §5.12.4와 같음 — DMP-5 반영됨)**: E-1~E-3 실측(로드만 해도 코드가 돈다)에 따라 부팅은 스크립트를 로드하지 않고, S-5·S-6은 CI(FULL — `ModuleProbePort.probe_hook_script()`, ARCHITECTURE §5.13)와 훅 첫 생성 시(`ModuleScriptLoader`)에 확인한다. 런타임에서 실패하면 모듈을 격리하지 않고 **그 훅만 끈다**(이미 등록된 월드를 실행 도중 없애면 아이가 더 혼란스럽다). 출시 빌드에서는 CI가 먼저 잡으므로 일어나지 않아야 정상이다.

#### 3.6.2 씬·리소스 검사 (D-030 개정 "씬은 **실행할 수 없는** 데이터" — Queen QD-14)

> **스크립트 없음 ≠ 코드 없음**(E-12, R3 실측): Godot 씬은 스크립트가 하나도 없어도 AnimationPlayer **method 트랙**·AnimationTree **`advance_expression`**(Expression)·**`[connection]`** 신호 연결로 메서드를 부를 수 있고, 절대 `NodePath`(`/root/…`)로 씬 밖 `App`·`AppServices`까지 닿는다. 그래서 모듈 씬·리소스는 스크립트뿐 아니라 **실행 가능한 데이터도 금지**하고, 담을 수 있는 노드·리소스·트랙·속성을 **허용 목록**(§3.6.2a)으로 좁힌다. builtin·external 모두 같은 규칙이다(신뢰 수준이 바꾸는 것은 "언제 검사하나"뿐). HubFacade `play_scene_animation()`이 모듈 AnimationPlayer를 재생해도 안전한 이유가 이 규칙이다(재생할 수 있는 것은 허용 트랙뿐).

모듈 안 모든 `.tscn`·`.scn`·`.tres`·`.res`에 대해:

1. **(B) 의존 목록** `ResourceLoader.get_dependencies(path)` — 로드 없이 외부 의존을 준다(E-4). **(v0.5, AR3-101) 판정 대상 = uid를 먼저 푼 실제 파일**(E-14 — Godot는 `ext_resource`의 uid가 풀리면 path를 무시한다. path 글자만 보면 R3-E5처럼 모듈 안 파일로 보이는 Core 씬이 통과한다): 항목이 `"<uid>::<type>::<path>"`이면 `ResourceUID.text_to_id(uid)` → `has_id()` → `get_id_path()`로 푼다(구현 `ResModuleSource.inspect_scene()` — infrastructure, 로드 없음. 결과는 `SceneInspection.dependency_refs`). 비교는 정수 id와 정규화한 `res://` 경로로 한다(같은 id가 다른 글자로 적힐 수 있음 — E-14). **(v0.6, ARCH_REVIEW §7 AR3-201)** 항목이 **`uid://`로 시작하는 한 조각**(`path` 칸에 uid를 적은 꼴 — `::` 없음. Godot는 그 uid의 파일을 붙인다, ARCH_REVIEW V1-E1 #3)이면 같은 방법으로 풀고, 편집기가 쓰지 않는 손으로 쓴 꼴이므로 **언제나** `SECURITY_SCENE_UID_MISMATCH`를 낸 뒤 푼 실제 대상(못 풀면 그 글자 — 모듈 루트 밖)으로 아래 판정을 계속한다. 판정 재료는 언제나 엔진 출력이다 — 공백·여러 줄 태그·같은 칸 2개(뒤 값이 이김)·상대 `path`는 `get_dependencies()`가 실제 로드와 같게 처리해 주므로 파일 글자를 다시 읽어 판정하지 않는다(V1-E1 #4~#8, 견본 MT-195).
   - uid가 있는데 **풀 수 없거나**, 푼 경로 **≠ path** → `SECURITY_SCENE_UID_MISMATCH`. 모듈 폴더를 복사해 남은 낡은 uid(원본 모듈 파일을 가리킴 — 가져오기 뒤에는 원본이 복사본을 가리키기도 한다, E-15)가 대표 사례다. 아래 판정은 **실제 대상**(풀렸으면 푼 경로, 못 풀었으면 path)으로 계속해 함께 보고한다
   - 대상 확장자가 `.gd`·`.gdc`·`.cs` → `SECURITY_SCENE_HAS_SCRIPT`
   - 대상이 모듈 루트 밖이고 공개 Core 경로도 아님 → `SECURITY_SCENE_EXTERNAL_DEPENDENCY`
   - `ResourceLoader.exists(대상) == false` → `REF_SCENE_DEPENDENCY_MISSING`
   - **판정 자리 하나(v0.7.7 — ARCHITECTURE v0.9.13 §5.5와 같은 문장, Queen D-082 · P4-K CR-K3·N-K13 ↔ P4-M CR-M2·N-M05, 지금 코드 그대로)**: 제품 출처 `ResModuleSource.inspect_scene()`(로드 없음)이 사실(`dependencies`·`dependency_refs`)과 함께 위 B 판정을 `rule_issues`에 `details.stage = "B"`로 담는다(씬 텍스트 규칙 위반은 `"B*"`). ModuleValidator(G10)는 출처가 B를 냈으면 그것을 옮기고(파일 이름만 붙임), 사실만 주는 출처(시험 대역)면 같은 규칙으로 직접 판정한다. `B*`는 텍스트 검사가 켜졌을 때만 넣고(릴리스 builtin 부팅은 버린다), 같은 문제(코드·파일·`json_path`·메시지)는 한 번만 넣는다
   - `get_dependencies()`는 **직접 의존만** 준다. 인스턴스된 모듈 안 하위 씬은 그 자신도 "모듈 안 모든 씬·리소스"로서 같은 ①을 받으므로 여기서 따라가지 않는다. 가져온 `.glb`/`.gltf`는 의존 목록이 비어 있어(E-16) 속은 ④·⑤가 본다
2. **(B*/F) 텍스트 검사** — 원본이 텍스트(`.tscn`·`.tres`)이고 읽을 수 있을 때. 검사기 = `SceneTextScanner`(domain, `core/domain/module/schema/scene_text_scanner.gd` — 텍스트만, 엔진 API 없음, 규칙 = `module_script_rules.json` `scene_rules`, §6.4):
   - ② -0 구조·값(v0.7.6 — P4-K E-K1·N-K01): 텍스트 리소스 형식을 토큰으로 읽되 **한 줄에 절 머리 하나 또는 `키 = 값` 하나**만 받는다 (값·절 머리 뒤 같은 줄에 다른 것이 오면 엔진은 그 자리에서 새 절을 읽는다 — `… = Transform3D(…) [connection …]` 같은 숨김). `;` 주석은 해석하지 않고 거부한다(편집기는 쓰지 않는다 — 주석이라 믿고 건너뛰지 않는다). 여러 줄 절 머리는 받는다(공백). 위반 = `SECURITY_SCENE_FORBIDDEN_PROPERTY`(`what = syntax`). 값 안 생성자는 §3.6.2a 값 생성자 허용 목록만 — 밖이면 `SECURITY_SCENE_FORBIDDEN_TYPE`, `Resource("….gd")`처럼 스크립트를 가리키면 `SECURITY_SCENE_HAS_SCRIPT`. **E-K1(실측)**: 노드 속성 `metadata/x = Resource("res://….gd")` 하나로 씬 `load()` 때 그 스크립트의 `static` 초기화가 돌았다 — `get_dependencies()`는 `[]`였고 v0.7.5까지의 ② 규칙은 모두 통과했다.
   - ② -1 스크립트: `[sub_resource type="GDScript"`, `[ext_resource type="Script"`, 노드·리소스의 `script = ` 속성 줄 → `SECURITY_SCENE_HAS_SCRIPT`. 내장 스크립트는 1번 목록에 나오지 않으므로(E-4) 이 단계가 유일한 방어다.
   - ② -2 타입: 모든 `[node … type="X"`·`[sub_resource type="X"`·`[ext_resource type="X"`의 X가 §3.6.2a 허용 목록 밖 → `SECURITY_SCENE_FORBIDDEN_TYPE`. 인스턴스 노드(`instance=ExtResource(…)`)는 타입 대신 **그 `ext_resource`의 실제 대상**을 같은 규칙으로 검사한다(그 파일도 모듈 안이어야 한다 — 1번). **(v0.5, AR3-101) 실제 대상 = ①이 uid를 먼저 푼 파일**이다: `SceneTextScanner`(domain — 엔진 API 없음)는 `[ext_resource]` 줄의 `uid`·`path`를 **둘 다** 읽어 `id`별로 기록하고, 판정은 ①의 `dependency_refs`(푼 결과)와 맞대어 한다. 텍스트의 path만 보고 uid를 무시하면 E-14가 된다. 텍스트로 읽을 수 없는 가져온 씬(`.glb`)·바이너리 하위 씬은 ④·⑤의 재귀 검사가 본다(AR3-102).
   - ② -3 트랙: `tracks/<n>/type = "method"` → `SECURITY_SCENE_METHOD_TRACK`. 그 밖 허용 목록 밖 트랙 종류, 값·베지어 트랙 경로의 속성 부분(`NodePath("Mesh:visible")`의 `visible`)이 허용 목록 밖 → `SECURITY_SCENE_FORBIDDEN_PROPERTY`.
   - ② -4 식: `forbidden_properties`(§3.6.2a — `advance_expression` 등) 속성 줄의 값이 빈 문자열이 아님 → `SECURITY_SCENE_EXPRESSION`.
   - ② -5 연결: `[connection` 절이 하나라도 있음 → `SECURITY_SCENE_CONNECTION`. 노드 머리의 `groups=[…]` → `SECURITY_SCENE_FORBIDDEN_PROPERTY`.
   - ② -6 경로: 모든 `NodePath("…")` 값을 §3.6.2a의 경로 규칙으로 푼다 — 절대 경로·씬 루트 밖 → `SECURITY_SCENE_PATH_ESCAPE`.
   - 내보낸 빌드에서 텍스트 리소스가 바이너리로 바뀌어 읽을 수 없으면 ⑤(월드 진입 재확인)와 CI 보증에 기댄다(builtin).
3. **(F, + CI 사전 검사) 가져오기 설정** — 원본 트리의 `<asset>.import` 파일에서 `import_script/path`가 비어 있지 않거나 `nodes/root_script`가 지정되면 `SECURITY_IMPORT_SCRIPT`. 이 설정은 `--import`(에디터·CI) 때 코드를 실행하거나, 가져온 씬 루트에 스크립트를 붙인다. 읽는 길: 가져오기 자산 경로마다 `ModuleSourcePort.raw_file_exists(<asset>.import)` → `read_text()`로 **텍스트만** 읽어 두 키를 찾는다(로드 없음, ARCHITECTURE §5.5). 로드 검사 포트(`ModuleProbePort`)는 이 일을 하지 않는다. **CI는 이 검사와 ②의 씬 텍스트 규칙·`.gd` 위치·`@tool`·`static` 검사를 `--import`보다 먼저 엔진 밖에서 한 번 더 돌린다**(`tools/ci/pre_import_check.py` — §9.5, AR3-010): 이 검사의 존재 이유가 "`--import` 때 코드가 돈다"이므로 `--import` 뒤에만 있으면 순서가 뒤집힌다.
4. **(F) 로드 검사** — 1~3을 통과한 builtin 씬만 `ModuleProbePort.probe_scene(path) -> SceneInspection`(ARCHITECTURE §5.13)으로 로드해 `ok`(`can_instantiate()`·로드 중 Logger 오류 수)·`node_paths`·`node_types`로 마커 검사(`REF_MARKER_*`). `ok == false`면 `REF_SCENE_LOAD_FAILED`(E-5: 의존이 없어도 `load()`는 non-null이므로 Logger 오류 수로 판정). 부팅의 `ModuleSourcePort.inspect_scene()`(로드 없음)이 텍스트 `.tscn`에서 `node_paths`를 이미 얻었으면 FULL 결과와 같아야 한다. **같은 호출이 ②-2~②-6 규칙을 `SceneState`·`Animation` API로 다시 적용**해 `SceneInspection.rule_issues`에 담는다(E-13 — 로드만으로는 트랙·식·연결이 돌지 않음을 실측). **(v0.5, AR3-101 ②·AR3-102) 재귀**: `SceneState.get_node_instance(i)`가 null이 아닌 노드마다 그 PackedScene의 **실제 경로**(`resource_path` — uid가 이긴 결과, E-14·R3-E5)가 모듈 안 파일인지 확인하고(밖이면 `SECURITY_SCENE_EXTERNAL_DEPENDENCY`, `details.via = "instance"`), 그 PackedScene의 `get_state()`에 ②-2~②-6을 **같은 방식으로** 다시 적용한다. 하위 씬의 위반은 바깥 씬에서 본 노드 경로(`details.instance_path`, 예: `PropA`)를 붙여 같은 `rule_issues`에 넣는다. 가져온 `.glb`/`.gltf`도 PackedScene이므로 같은 길로 검사한다 — **가져온 모델 속(리그·카메라·빛·이름 접미사가 만든 노드)을 보는 유일한 단계**다(E-16). FULL은 모듈 안 `.glb`/`.gltf` 파일도 어느 씬이 인스턴스하든 **직접** 한 번 `probe_scene()`한다(진입 씬·배경 씬으로 바로 쓰여도 빠지지 않게). 노드 속성 값 중 외부 리소스(`resource_path`가 있고 `::` 없음)도 실제 경로가 모듈 안이거나 공개 Core 경로여야 한다(같은 코드). 이미 본 경로는 다시 보지 않고(방문 집합), 인스턴스 깊이가 8을 넘으면 멈추고 `SECURITY_SCENE_FORBIDDEN_PROPERTY`(`what = instance depth`)를 낸다(I-8 — 검증기는 멈추지 않는다). 텍스트를 읽을 수 없는 **바이너리 builtin 씬(`.scn`·`.res`)은 이 단계가 유일한 규칙 검사다** — 남는 위험: 바이너리 안 내장 GDScript는 로드 순간 `_static_init`이 돌 수 있다(E-2) → builtin 바이너리는 리뷰 규칙 H-2 대상이고, 가능하면 텍스트로 저장한다(권장). **(v0.7.6 — P4-K, U-MS-20 builtin 경고 · Queen 결정)** `GodotModuleProbe`는 **로드하기 전에** 스스로 한 번 더 막는다(포트 계약 "호출자 책임"에 더한 겹 방어): 스크립트는 S-4, 씬은 의존 닫힘(모듈 안)의 텍스트에서 로드 때 코드가 돌 수 있는 위반(스크립트 참조·값 생성자·구조)을 보고, 모듈 안 바이너리는 압축 안 된 바이트의 스크립트 흔적(`GDScript`·`CSharpScript`)·압축(`RSCC`) 여부를 본다 — 걸리면 로드하지 않고 `ok = false` + `rule_issues`(새 코드 없음 — Queen 결정 Q-K4). builtin 바이너리의 "경고"는 C0b(`PRE_IMPORT_WARNING`)·C4(`SCENE_PERF_WARNING`) 줄로만 남긴다(새 검사 코드 없음 — Queen 결정 Q-K3). **(v0.7.7 — R-α RA-01·RA-03·RA-09, Queen D-086)** 로드 전 관문은 "관문이 읽은 글 = 엔진이 로드할 글"도 확인한다: 의존 닫힘의 파일마다 ⓐ 모듈 안 숨김 마디 → `FILE_BAD_NAME` ⓑ 옆 `<path>.remap` → `SECURITY_FORBIDDEN_FILE_TYPE`(`details.what = remap` — 원본 트리에서는 언제나, 내보낸 빌드에서는 내보내기 꼴이 아니면: 스크립트 `x.gd` → 같은 폴더 `x.gdc` · 씬 `x.tscn`/`x.tres` → `res://.godot/exported/<숫자>/export-<md5>-x.scn|res`, 파일 전체가 `[remap]`·빈 줄·`path=` 한 줄 — 엔진은 첫 `path`를 쓰므로 꼴이 다르면 거부) ⓒ 텍스트(`.gd`·`.tscn`·`.tres`) 원문을 읽을 수 없음 → 원본 트리 = 로드하지 않음(빈 글을 "통과"로 세지 않는다 — 훅 로더와 같은 방향), 내보낸 빌드 + 내보내기 `.remap` = 텍스트 관문만 건너뛰고 CI 보증(로드 뒤 SceneState 규칙·S-5·S-6은 그대로). 걸리면 로드하지 않고 `ok = false` + `rule_issues`. 검증기 FULL은 G0이 숨김·`.remap`·금지 파일을 찾은 모듈의 F1·F2(로드 검사)를 아예 하지 않는다.
5. **(R) 월드 진입 재확인** — **(v0.7.7 — R-α RA-06: 순서 고침)** SceneManager가 진입 씬(`entry_scene`·`backdrop_scene`)을 **자원 관리자로 요청하기 전에**(§7.4 S3 앞 — `SceneManager.check_hub_entry_before_load`) `probe_scene()`을 불러 — 프로브는 자기 로드 전 관문(④ 끝 · ⓐ~ⓒ)을 지난 뒤에만 로드한다 — `ok == false`면 `details.reason = probe_failed`, `rule_issues`가 비어 있지 않으면 진입을 실패로 처리한다(걸리면 진입 씬은 요청조차 하지 않는다. 그래서 **로드 때 도는 코드(E-K1 `Resource("….gd")` 값)도 런타임 입구에서 막힌다** — 예전 순서는 S3가 먼저 로드하고 S5에서 프로브를 불러, 입구의 "로드 전 관문"이 실제로는 로드 뒤였다. 마커 확인은 S5에서 로드된 PackedScene의 SceneState로)(`REF_ENTRY_SCENE_FAILED`, `details.reason = scene_rules` + 위반 코드, 월드맵 복귀·이번 실행 `unavailable` — §3.4.11·ARCHITECTURE §7.4 S5). 릴리스 builtin 부팅은 ②(B*)를 건너뛰므로(§3.5.4 표), CI를 거치지 않은 바이트가 들어와도 **인스턴스화(= 트랙·식이 처음 돌 수 있는 순간) 전에** 막는 마지막 선이다. **(v0.5)** 재확인은 ④와 같은 **재귀**(인스턴스된 하위 씬·가져온 `.glb` 포함)이고, 인스턴스 트리에 나온 파일마다 ①(uid 풀기 포함 — 로드 없음)을 다시 돈다. 그래서 진입 씬이 깨끗해도 하위 씬의 method 트랙이나 uid로 끌어온 Core 씬은 인스턴스화 전에 걸린다(MT-192).
6. **external**(향후): `.scn`·`.res` 바이너리는 거부(`SECURITY_EXTERNAL_BINARY_RESOURCE`) — 로드 전에 들여다볼 수 없기 때문. 텍스트 씬도 ②(스크립트·실행 가능한 데이터 규칙 전부)를 통과하기 전에는 절대 로드하지 않는다(P-9). **(v0.5, AR3-101)** external 모듈 파일의 uid는 게임의 `ResourceUID` 표에 없으므로 `ext_resource`에 `uid=`가 있으면 언제나 `SECURITY_SCENE_UID_MISMATCH`(풀 수 없음)다 — 반대로 Core 파일의 uid를 적으면 그 Core 파일로 풀린다(E-14, 같은 코드). 향후 Creator SDK 포장 도구는 `uid=`를 지워 path만 남긴다(§13.2).

#### 3.6.2a 모듈 씬 허용 목록 (정본 — 데이터는 `module_script_rules.json` `scene_rules`)

허용 목록 밖이면 거부한다(금지 목록 열거가 아님). 목록을 넓히는 것은 **Core 데이터 변경**(`core/data/modules/module_script_rules.json` `scene_rules` + 이 표 + 통과·거부 견본 MT 한 쌍)이며 모듈이 스스로 넓힐 수 없다. 부팅 텍스트 검사(`SceneTextScanner`)·FULL/런타임 검사(`GodotModuleProbe`)·CI 사전 검사(`pre_import_check.py`)가 **같은 파일**을 읽는다(§6.4).

| 구분 | 허용 | 대표 거부(이유) |
|---|---|---|
| 노드 타입 | `Node3D`, `MeshInstance3D`, `MultiMeshInstance3D`, `Marker3D`, `StaticBody3D`, `CollisionShape3D`, `Path3D`, `PathFollow3D`, `Sprite3D`, `Decal`, `GPUParticles3D`, `CPUParticles3D`, `OmniLight3D`, `SpotLight3D`, `AudioStreamPlayer3D`, `AnimationPlayer`, **(v0.5, AR3-102) `Skeleton3D`·`BoneAttachment3D`**(리그 있는 소품·움직이는 장식 — 뼈 자세 데이터만 담고 실행할 것이 없다. `BoneAttachment3D`의 `use_external_skeleton`·`external_skeleton`은 기본값만) | `AnimationTree`(Expression 운반체), `Camera3D`(Core 카메라를 가로챔), `WorldEnvironment`·`DirectionalLight3D`(Core가 `world.theme`으로 둔다 — ARCHITECTURE §7.2), `Timer`·`Area3D`(신호·물리 동작), `SubViewport`·`Viewport`(성능), `HTTPRequest`·`Multiplayer*`(네트워크, D-023), `Control` 계열·`Label3D`(UI·하드코딩 문구는 Core), `RemoteTransform3D`(씬 밖 노드를 움직임), `Skeleton3D` 아래의 `SkeletonModifier3D` 계열(`SkeletonIK3D`·`LookAtModifier3D`·`PhysicalBoneSimulator3D` 등 — 실행 중 자세를 계산·물리), 가져오기 이름 접미사가 만드는 `RigidBody3D`·`NavigationRegion3D`·`VehicleBody3D`·`OccluderInstance3D`, 그 밖 전부 |
| 내장·외부 리소스 타입 | 메시(`ArrayMesh`, `BoxMesh`·`SphereMesh`·`CylinderMesh`·`PlaneMesh`·`PrismMesh`·`CapsuleMesh`·`TorusMesh`), `StandardMaterial3D`·`ORMMaterial3D`, `Texture2D` 계열(`CompressedTexture2D`·`ImageTexture`), `Curve3D`·`Curve`·`Gradient`·`GradientTexture1D`, 충돌 모양(`BoxShape3D`·`SphereShape3D`·`CapsuleShape3D`·`CylinderShape3D`·`ConvexPolygonShape3D`·`ConcavePolygonShape3D`), `ParticleProcessMaterial`, `MultiMesh`, `Animation`, `AnimationLibrary`, **(v0.5) `Skin`**(가져온 리그 메시 — E-16), 오디오 스트림(`AudioStreamOggVorbis`·`AudioStreamWAV`·`AudioStreamMP3`), `PackedScene`은 **`ext_resource`로 모듈 안 파일**(`.tscn`·가져온 `.glb`/`.gltf`)만 | `Script`·`GDScript`(D-030), `Shader`·`ShaderMaterial`·`VisualShader*`(GPU 코드, D-033), `AnimationNode*`·`AnimationNodeStateMachine*`(식 운반체), **내장** `PackedScene`(`[sub_resource type="PackedScene"]` — 검사 밖 노드·연결을 `_bundled`에 숨김), `Environment`·`Sky`(Core 소유), 그 밖 전부 |
| 애니메이션 트랙 종류 | `value`·`bezier`(속성 허용 목록 안), `position_3d`, `rotation_3d`, `scale_3d`(경로 `:` 뒤는 `Skeleton3D`의 **뼈 이름**일 수 있다 — 속성 규칙을 적용하지 않는다, E-16), `blend_shape`, `audio`, `animation`(같은 씬 안 AnimationPlayer만) | `method`(→ `SECURITY_SCENE_METHOD_TRACK`), 그 밖 전부 |
| 값·베지어 트랙이 쓸 수 있는 속성(경로 `:` 뒤 마지막 이름) | `visible`, `position`, `rotation`, `rotation_degrees`, `scale`, `transform`, `quaternion`, `transparency`, `modulate`, `light_energy`, `light_color`, `emitting`, `frame`, `albedo_color`, `emission_energy_multiplier` | `script`, `process_mode`, `owner`, `name`, `libraries`, `autoplay`, `root_node`, 리소스 통째 교체(`mesh`·`material_override` 등), 그 밖 전부 |
| 식 속성(`forbidden_properties`) — 값이 비어 있어야 함 | — | `advance_expression`, `advance_expression_base_node`, `expression`(→ `SECURITY_SCENE_EXPRESSION`) |
| 씬 절 | `[gd_scene]`·`[gd_resource]`·`[ext_resource]`·`[sub_resource]`·`[node]`·`[editable]`(모듈 안 인스턴스만)·`[resource]` | `[connection]`(→ `SECURITY_SCENE_CONNECTION`) |
| 값 안 생성자(v0.7.6 — P4-K E-K1) | `Vector2`·`Vector2i`·`Vector3`·`Vector3i`·`Vector4`·`Vector4i`·`Rect2`·`Rect2i`·`Transform2D`·`Transform3D`·`Basis`·`Quaternion`·`Plane`·`AABB`·`Projection`·`Color`·`NodePath`·`SubResource`·`ExtResource`·`Packed*Array`·`Array`·`Dictionary`(타입 있는 꼴 포함) — 데이터만 만든다 | `Resource("…")`(로드 때 그 경로를 바로 로드 — 스크립트면 `SECURITY_SCENE_HAS_SCRIPT`, 아니면 `SECURITY_SCENE_FORBIDDEN_TYPE`), `Object(…)`(로드 때 엔진 객체 생성)·`Callable(…)`·그 밖 전부(→ `SECURITY_SCENE_FORBIDDEN_TYPE`) |
| 노드 머리 속성 | `name`, `type`, `parent`, `instance`, `index`, `unique_id` | `groups=`(→ `SECURITY_SCENE_FORBIDDEN_PROPERTY`), `instance_placeholder`(실행 중 지연 인스턴스 — 검사 시점과 어긋남, 같은 코드) |
| AnimationPlayer 설정 | `autoplay`(허용 트랙만 담기므로), `root_node`는 기본값(`..`)만, **씬 루트가 아닐 것** | 씬 루트 AnimationPlayer(기본 `root_node = ..`가 씬 밖), `root_node` 지정(→ `SECURITY_SCENE_PATH_ESCAPE`) |
| 가져온 씬(`.glb`/`.gltf`, v0.5 — AR3-102) | 위 표 전부를 ④(F)·⑤(R)의 **재귀 `SceneState` 검사**로 적용한다(B·B*는 속을 못 본다 — E-16: 텍스트가 아니고 `get_dependencies()`가 빈다). `.import`는 ③이 텍스트로 본다(가져오기 스크립트·루트 스크립트). 리그(`Skeleton3D`·`Skin`·`BoneAttachment3D`)·`AnimationPlayer`(가져온 애니메이션 — 루트가 아님)·허용 빛(`OmniLight3D`·`SpotLight3D`)은 통과 | `Camera3D`·`DirectionalLight3D`(glTF 카메라·방향광 — Core 소유, 위 노드 행), 이름 접미사 노드(위). 작성 안내 = §10.1 5단계 |

**경로 규칙**(`SECURITY_SCENE_PATH_ESCAPE`): ① 모든 `NodePath` 값 중 `/`로 시작하는 것은 거부 ② 상대 경로는 **그 속성을 가진 노드**의 씬 안 경로(루트 = 깊이 0, 텍스트는 `parent=` 사슬로 계산)에서 `..`를 하나씩 풀고, 루트보다 위로 가면 거부 ③ 애니메이션 트랙 경로는 그 Animation을 쥔 AnimationPlayer의 `root_node`(= 그 플레이어의 부모) 기준으로 같은 규칙 — 그래서 트랙 경로에는 `..`를 쓸 수 없다(부모 위로 못 감) ④ `%이름`(씬 고유 이름)은 씬 안이므로 허용 ⑤ 같은 Animation 리소스를 여러 플레이어가 쓰면 가장 얕은 플레이어 기준.

검사 순서와 단락: ②-1(스크립트)이 오류면 그 파일의 나머지 규칙도 끝까지 검사해 모두 보고한다(FULL) — 보안 문제는 한 번에 보여 주는 편이 고치기 쉽다. 연쇄 오류(예: `AnimationTree` 타입 + 그 `advance_expression`)는 둘 다 나오며 MT 판정은 부분 집합 비교다(§12.1).

#### 3.6.3 "허용된 인터페이스만 Core와 연결" — Core가 모듈에 여는 표면 목록 (REQ-MOD-045 수용 기준)

| 인터페이스 | 모듈이 쓰는 방법 | 목록의 정본 | 목록 밖이면 |
|---|---|---|---|
| 메커닉 | `mechanic_id`(타일 legend 값, 엔티티 `type`) | `core/data/mechanics/mechanics.json`(DATA_MODEL §6, BRIEF §5) | `STAGE_UNKNOWN_MECHANIC` |
| 블록 | 팔레트 `block_id`, 프로그램 노드 | `core/data/blocks/blocks.json`(BRIEF §4 — Phase 3에 `docs/coding-system/blocks.catalog.json` 30블록에서 생성) | `STAGE_PALETTE_INVALID`, `STAGE_PROGRAM_INVALID` |
| 목표·잠금 조건·완료 조건 종류 | `type` 값 | DATA_MODEL §7.5·§8.4·§8.2 | `STAGE_GOAL_INVALID`, `WORLD_BAD_VALUE` |
| Core 자산 키 | `core.rig.*`, `core.mesh.*`, `core.fx.*`, `core.sfx.*` … · world `theme.music`만 `core.music.*`(v0.7.20 — CR-I0-10) | `core/data/assets/asset_keys.json`(DATA_MODEL §1.6) | `REF_UNKNOWN_CORE_ASSET_KEY`(그 자리가 받지 않는 종류의 Core 키 = `WORLD_BAD_VALUE`) |
| Core 번역 키(참조만) | `core.var.fuel` 같은 프리셋 라벨 | Core 카탈로그 `localization/*/` | `LOC_MISSING_KEY` |
| 표현 값 목록 | `camera_preset`(보드·허브), `tile_style`, `map_anchor`, 튜토리얼 `highlight.ui`, 훅의 emote | **`core/data/presentation/presets.json`**(`boko.presets`, DATA_MODEL §1.1·§7.12 — AP-3 반영됨). 뜻·추가는 UI_UX_SPEC·GAME_DESIGN, 런타임 정본은 이 파일 | 아래 표 |
| CharacterRig 상태 | 훅이 부르는 파사드 `play_actor_state(actor, state)`의 `state` | `CharacterRig.STATES`(ARCHITECTURE §9) | 파사드가 `false`를 돌려주고 `HOOK_FACADE_REJECTED`(경고) |
| 씬 마커 | `HubSpec` 이름의 `Marker3D` | DATA_MODEL §8.2.2 | `REF_MARKER_*` |
| Script Hook | 훅 3종 기반 클래스 + 파사드 3종 | ARCHITECTURE §5.12 | `SECURITY_*` |
| 씬 내용(노드·리소스 타입·애니메이션 트랙·속성·경로) | 모듈 씬·리소스 안 | **이 문서 §3.6.2a**(`module_script_rules.json` `scene_rules`) — 실행 가능한 데이터(method 트랙·Expression·`[connection]`·씬 밖 `NodePath`) 0 | `SECURITY_SCENE_METHOD_TRACK`·`SECURITY_SCENE_EXPRESSION`·`SECURITY_SCENE_CONNECTION`·`SECURITY_SCENE_PATH_ESCAPE`·`SECURITY_SCENE_FORBIDDEN_TYPE`·`SECURITY_SCENE_FORBIDDEN_PROPERTY` |
| 공개 Core 리소스(씬 의존) | 씬 `ext_resource` | asset_keys의 `module_scene_dependency: true` 항목(§14.2 DMP-4) | `SECURITY_SCENE_EXTERNAL_DEPENDENCY` |

이 표 밖의 연결(Core 파일 경로, Core 씬 경로, Core 클래스 이름, 다른 모듈 파일, **씬 트리 경로 `/root/…`**)은 없다. v0.3까지 이 표는 "스크립트가 없으면 씬은 Core에 닿지 못한다"고 가정했으나 E-12가 그 가정을 깼다 — 씬 내용 행(§3.6.2a)이 그 틈을 막는다.

**`presets.json` 값 목록 검사**(검증기는 문서가 아니라 이 데이터 파일을 읽는다 — 값을 늘려도 검증기 코드는 바뀌지 않는다. 처리 규칙은 DATA_MODEL §7.12 표 그대로):

| 모듈 필드 | `presets.json` 키 | 목록 밖이면 | 단계 |
|---|---|---|---|
| stage `presentation.camera_preset` | `board_camera` | `STAGE_BAD_VALUE`(오류) | B |
| world `hub.camera_preset` | `hub_camera` | `WORLD_BAD_VALUE`(오류) | B |
| world `theme.tile_style`, stage `presentation.theme_override.tile_style` | `tile_style` | `WORLD_BAD_VALUE` / `STAGE_BAD_VALUE`(오류) | B |
| world `map.map_anchor` | `map_anchor` | `WORLD_BAD_VALUE` **경고** — 빈 자리에 자동 배치 | B |
| stage `tutorial[].highlight.ui` | `tutorial_targets`(`*` = 그 자리의 ID) | `STAGE_TUTORIAL_INVALID` **경고** — 강조 없이 말풍선만 | B |
| 훅의 `DialogueFacade.set_emote()` 인수 | `emote` | 데이터 검사 없음(훅 인수) — 런타임 `neutral` + 경고 로그(ARCHITECTURE §5.12.2) | R |

`presets.json`을 못 읽으면 Core 데이터 결함이므로 검증을 시작하지 않는다(§3.9와 같음, CLI 종료 코드 3).

#### 3.6.4 데이터 안의 코드 문자열 (REQ-MOD-043)

모듈 데이터의 어떤 문자열도 **평가하지 않는다**. 모듈 로딩 코드(`core/application/module/**`, `core/infrastructure/module/**`)에서 `Expression`, `str_to_var`, `bytes_to_var_with_objects`, `JSON.to_native(..., true)`(객체 허용), `load(<모듈 데이터에서 온 문자열>)`(AssetRef 해석기 `AssetLoaderPort.resolve()` 경유 제외)를 금지한다 — 계층 검사 규칙 추가 제안(§14.3 AP-2). 테스트 MT-094: 로케일·`note`·`x_` 필드에 `OS.execute(...)`·`${...}`·`res://` 같은 문자열을 넣어도 아무 일도 일어나지 않고 그대로 표시용 문자열로만 남는다.

### 3.7 스테이지 풀이 가능성 (D-021 — FULL 전용)

관련 REQ: REQ-WORLD-903, REQ-TEST-902, REQ-PROC-142 · 정본: DATA_MODEL §7.7(별점), §7.9(ReferenceSolution), §10.8(RunReport), §10.9(StageResult) · **규칙·실행 계약: CODING_ENGINE(B1) §2.8(모듈 검증기와의 계약), §4(ProgramValidator), §6.7(tick 루프), §7.1(한도), §8(BoardSimulation 의미), §12(평가 입력)**

**계약 — 검증기는 규칙을 다시 구현하지 않고 게임과 같은 도메인·애플리케이션 코드를 그대로 부른다**(CODING_ENGINE §2.8 "구현 하나 — 규칙이 두 군데로 갈라지지 않게").

```gdscript
# core/application/module/stage_solution_checker.gd  (application: 엔진을 조립만 한다)
class_name StageSolutionChecker
extends RefCounted
## runner = 제품 HeadlessRunner(ARCHITECTURE §3.2). 테스트는 상속한 대역을 넣는다(MT-119, §12.2 tests/support)
func _init(blocks: BlockRegistry, mechanics: MechanicRegistry, core_limits: ExecutionLimits, runner: HeadlessRunner) -> void: ...
## 스테이지 하나의 모든 기준 해답을 실행·대조한다. 반환: ModuleIssue 목록(STAGE_PROGRAM_INVALID · STAGE_SOLUTION_* · STAGE_PAR_*)
func check(stage: StageDefinition) -> Array[ModuleIssue]: ...
```

해답마다:

1. **한도 병합**: `ExecutionLimits.merge(core_limits, stage.execution_limits) -> Result`(CODING_ENGINE §7.1 — 게임과 같은 병합. 실패면 이미 `STAGE_LIMITS_INVALID`로 보고됐으므로 실행하지 않음).
2. **검증**: 생성자 `_init(registry: BlockRegistry)`로 만든 `ProgramValidator`의 `validate(program, ValidationContext.for_stage(stage, limits)) -> Array[ValidationIssue]`(CODING_ENGINE §4.1, domain). `error`가 있으면 `STAGE_PROGRAM_INVALID`(`details.issue_code` = §4.2·§4.3의 34종 중 하나)로 보고하고 실행하지 않는다.
3. **실행**: `HeadlessRunner`(**application**, `core/application/coding/headless_runner.gd` — ARCHITECTURE §3.2 정본 시그니처 `run(stage: StageDefinition, program: ProgramModel, limits: ExecutionLimits) -> RunReport`). 안에서 CODING_ENGINE §6.7대로 `ExecutionController.tick()`을 루프로 돌리며 **제품 코드** `InstantPresenter`(CommandPresenterPort 구현) + `VirtualClock`(ClockPort 구현 — **v0.4(AR3-009)**: 루프마다 `advance(100)` + `InstantPresenter`가 명령마다 완료 직전에 명목 1배속 표현 시간(CODING_ENGINE §7.3 LIM-T6 표)만큼 `advance`, 시간 출처는 `ClockPort` 하나 — 그래서 headless에서 `time_limit` 없이 풀린 기준 해답은 화면에서도 `time_limit`으로 실패하지 않는다(LIM-T8). 스테이지가 `max_run_ms`를 너무 낮게 덮어쓰면 F3가 `STAGE_SOLUTION_FAILED`(`failure_code = time_limit`)로 잡는다)을 꽂는다 — 둘 다 `core/application/coding/`에 있고 테스트 대역이 아니다(ARCHITECTURE §3.2·§4.5, Queen QD-1). 실제 화면과 같은 VM·CommandDispatcher·`BoardSimulation` 경로이며(REQ-EXEC-008, DET-4) 시간 한도도 가상 시계 기준이라 결정적이다(프레임 시간 상한 `frame_time_cap_ms`는 이 경로에서 0 — 끔, CODING_ENGINE §6.7). 결과 = `RunReport`(DATA_MODEL §10.8). **실행할 수 없을 때**(v0.7.3 — Queen D-058 CR-E6, CODING_ENGINE §6.12): HeadlessRunner는 null 대신 `RunReport`(`ended_by = failed`, `failure.code = internal_error`, `failure.details` = `program_missing` | `world_unavailable: <이유>` | `program_invalid: <첫 오류 코드>` | `not_started`)를 돌려준다 — 그 보고서도 5번 대조에 그대로 들어간다(`expect.success = true`면 `STAGE_SOLUTION_FAILED`, `failure_code = internal_error`, `details` 그대로). ②에서 검증 오류는 이미 `STAGE_PROGRAM_INVALID`로 걸러지므로 정상 흐름에서 `program_invalid`는 나오지 않는다.
4. **평가**: `StageEvaluator`·`StarRater`(domain) → `StageResult` — 필드 출처는 CODING_ENGINE §12.1.
5. **대조**: `expect`의 `success` → `failure_code`(종료 실패 코드: `fell_void`·`fell_water`·`out_of_fuel`·`conveyor_loop`·`goals_not_met`·`step_limit`·`command_limit`·`call_depth_limit`·`time_limit`·`endless_loop`·`value_out_of_range` — CODING_ENGINE §7.2·§10, D-032) → `stars` → `blocks_used`·`commands_executed`.
6. **결정성**: 같은 해답을 한 번 더 실행해 `SimulationEvent.to_dict()` 열이 같은지 확인.

스테이지마다: 성공 해답들로 `STAGE_PAR_MISMATCH`·`STAGE_PAR_LOOSE` 판정. "아무것도 안 해도 깨지는" 스테이지는 실행 없이 시작 보드의 `evaluate_goals()`로 **부팅 단계에서** 잡는다(`STAGE_GOALS_PRESATISFIED`, CODING_ENGINE §2.8 제안 코드 채택).

- 블록이 무엇을 하는지(이동·점프·감지·반복·`wait`와 전역 `tick`), 목표가 언제 충족되는지, `repeat_forever` 종료, 무한 반복 감지(`endless_loop`)는 **CODING_ENGINE이 확정**했으며 이 문서는 참조만 한다. 규칙이 바뀌면 기준 해답이 깨질 수 있다 — 그것이 이 검사의 목적이다(회귀 감지).
- 계층: `StageSolutionChecker`(application/module)가 `HeadlessRunner`(application/coding)를 부르는 것은 같은 계층 안 의존이다. `tools/module_validator`는 이 둘을 조립만 한다(tools → application, ARCHITECTURE §2.2).
- 자동 테스트(REQ-TEST-902): `tests/module/test_reference_solutions.gd`가 `WorldRegistry`의 모든 스테이지를 열거해 같은 `StageSolutionChecker.check()`를 부른다 → **스테이지 하나 = 표준 출력 표식 줄 하나** `SOLVE_CASE <stage_id> PASS|FAIL`(시험 함수는 하나 — v0.7.5, Queen D-074 E-6: GdUnit 매개변수 시험의 testcase 이름 `func:i (…)`가 V6·R3 판정과 부딪혀, C7 `check_solvability.py`가 C6 로그에서 이 줄을 센다. V6·R3은 그대로), **새 스테이지는 저절로 포함**된다.
- 결정성(⑥)의 "이벤트 열"(v0.7.5 — P4-M): 제품 HeadlessRunner는 이벤트를 표현기로만 보내므로, 검사기는 실행마다 HeadlessRunner를 상속한 내부 실행기로 **받은 runner의 `_make_world(stage)`**(문서화된 상속 지점 — 대역도 여기만 덮어쓴다)에서 월드를 받아 감싸 명령 결과의 `SimulationEvent.to_dict()`를 받아 적는다. 비교 = 이벤트 열 + `RunReport.to_dict()`(실제 시간 `duration_ms` 제외). 실행할 수 없음(`internal_error` + details `program_missing`·`world_unavailable`·`program_invalid`·`not_started`)은 ⑤ 대조로, 그 밖의 `internal_error`는 `STAGE_SOLUTION_FAULTED`.
- 비용(추정): Core 기본 `max_steps` 10,000 단계 ≈ 31~60 ms CPU(CODING_ENGINE §7.1, M4 실측 근거)가 최악이고 보통 해답은 그보다 훨씬 짧다. 4개 월드 × 10 스테이지 × 해답 2~3개 × 2회(결정성) ≈ 200회 → CI에서 수 초 이내(추정, Phase 3 구현 후 측정).

### 3.8 로컬라이즈 완전성

관련 REQ: REQ-L10N-001·002·901·902, REQ-MOD-028·029·035 · 정본: DATA_MODEL §3

**참조 키 집합 R**(검증기가 모듈 데이터에서 모으는 LocKey 필드): manifest `display_name`·`description` / world `tagline_key`, `npcs[].name_key`·`idle_line_keys[]`, `missions[].title_key`·`intro_keys[]`·`outro_keys[]`, `learning_objectives[].title_key`·`description_key`, `achievements[].name_key`·`description_key`, `cosmetics[].name_key` / stage `title_key`·`briefing_key`·`success_key`, `hints[].text_key`, `goals.list[].label_key`, `tutorial[].text_key`, LocKey 타입 엔티티 파라미터(`npc.line_key`), `palette.preset_variables[].label_key`, 프로그램(`starter_program`·해답) 안 `label_key` / (F) builtin 훅 소스의 문자열 리터럴 중 `<module_id>.`로 시작하는 것.

| 규칙 | 코드 |
|---|---|
| R의 `<module_id>.*` 키가 `supported_locales`의 각 카탈로그에 있다 — `ko`·`en` 누락은 오류, 그 밖 로케일은 경고(런타임은 `en`으로 대체) | `LOC_MISSING_KEY` |
| R의 `core.*` 키가 Core 카탈로그(`ko`·`en`)에 있다 — 모듈은 Core 키를 **참조**할 수 있지만 **정의**할 수 없다 | `LOC_MISSING_KEY`, `LOC_FOREIGN_KEY` |
| `ko`와 `en`의 키 집합이 같다(참조되지 않는 여분 키 포함) | `LOC_KEY_SET_MISMATCH` |
| 같은 키의 자리표시자 이름 집합이 로케일마다 같다(F) | `LOC_PLACEHOLDER_MISMATCH` |
| 문장 값 안에 태그 꼴 · 제어 문자 · 양방향 제어가 없다(v0.7.21 — BUG-0083, 3.4.1 표) | `LOC_BAD_VALUE` |

- `ko`·`en` 누락을 오류로 두는 이유: A1 실측(TECH_SPIKE_REPORT §7.2) — `en`에 키가 없으면 `ko`로 가지 않고 **키 문자열이 화면에 그대로** 보인다. 아이에게 `sky_garden.stage.s02.hint.3` 같은 글자를 보여 주지 않기 위해서다. 신뢰 수준과 무관하다(DATA_MODEL v0.3 §3.1·§9.2, PRD REQ-MOD-035).
- DATA_MODEL v0.3 §13의 보고 예시도 같은 규칙이다(그 밖 로케일 `ja` 누락 = 경고, `ko`·`en` 누락 = 오류 — DMP-6 반영됨).

### 3.9 메커닉 ID 유효성 (D-008 "규칙은 Core 소유", REQ-MOD-902)

검증기는 부팅 순서상 `CoreDataLoader`가 만든 `MechanicRegistry`·`BlockRegistry`를 받은 뒤에 돈다(ARCHITECTURE §6.1). Core 데이터를 못 읽으면 모듈 탓이 아니라 Core 버그이므로 검증을 시작하지 않는다(CLI는 내부 오류 종료 코드 3, §9.4).

| 확인 | 코드 |
|---|---|
| legend 값(스테이지 legend ⊕ `default_legend`)은 `kind=tile` 메커닉 | `STAGE_UNKNOWN_MECHANIC` |
| `tiles`의 모든 글자가 legend에 있음 | `STAGE_UNKNOWN_LEGEND_CHAR` |
| 엔티티 `type`은 `kind=entity` 메커닉 | `STAGE_UNKNOWN_MECHANIC` |
| 쓰는 메커닉·블록의 `since_core` ≤ `minimum_core_version` | `VERSION_FEATURE_TOO_NEW` |
| `allowed_tiles`, `states`, `params`, 링크 수용 | `STAGE_ENTITY_TILE_NOT_ALLOWED`, `STAGE_BAD_ENTITY_STATE`, `STAGE_BAD_ENTITY_PARAM`, `STAGE_BAD_LINK` |
| 목표 `entity_type`이 그 목표 종류의 허용 집합(DATA_MODEL §7.5) 안이고 메커닉 `counts_for_goals`에 그 목표가 있음 | `STAGE_GOAL_INVALID` |

새 메커닉이 필요하면 모듈이 아니라 Core를 바꾼다(A2만 ID 추가, MINOR 상승). 그래서 Phase 5(W2~W4 데이터만)가 돌려면 BRIEF §5의 메커닉 **전부** — 타일 5 + 엔티티 13(D-031의 `timed_platform` 포함) = **18종** — 가 Phase 3에 구현돼 있어야 한다(ARCHITECTURE §13) — 양성 고정 견본 `mechanic_zoo`(MT-009)가 이를 확인한다.

**`timed_platform`(D-031, 화면 이름 "구름 발판")**: 전역 `tick`에 따라 `((tick + phase) mod period) < solid_ticks`일 때만 `solid`(밟을 수 있음)이고 아니면 `gone`(아래 `void` 그대로 — 떨어짐). 상태·파라미터의 정본은 DATA_MODEL v0.3 §6.2 CycleSpec·§6.3 TP-1~TP-8·§6.4 표(DMP-13 반영됨)이고, 판정 식은 domain 순수 함수 `TimedPlatformRule.is_solid(params, tick)` 하나뿐이다(TP-8 — 검증기는 이 식을 다시 구현하지 않고 시작 칸 검사에도 같은 함수를 부른다). 검증기가 보는 것:

| # | 확인 | 정본 | 코드 |
|---|---|---|---|
| TPV-1 | `mechanics.json`에 등록된 메커닉인가(`since_core` 0.1.0) | DATA_MODEL §6.4 | `STAGE_UNKNOWN_MECHANIC`, `VERSION_FEATURE_TOO_NEW` |
| TPV-2 | `period`·`solid_ticks`·`phase`가 정수이고 **확정 범위** 안인가: `period` 2~8, `solid_ticks` 1~`period`−1, `phase` 0~`period`−1(생략 시 기본 4·2·0) | DATA_MODEL §6.2 CycleSpec·§6.4 | `STAGE_NOT_INTEGER`, `STAGE_BAD_ENTITY_PARAM` |
| TPV-3 | 배치에 `state`를 주지 않았는가(파생 상태 — 틱에서 계산) | DATA_MODEL §6.3 TP-6·§7.4 | `STAGE_BAD_ENTITY_STATE` |
| TPV-4 | `void` 타일 위인가(`allowed_tiles = [void]`), 그 칸에 다른 엔티티가 없는가 | DATA_MODEL §6.4·TP-6 | `STAGE_ENTITY_TILE_NOT_ALLOWED`, `STAGE_CELL_OCCUPIED` |
| TPV-5 | 액터 시작 칸이면 틱 0에 `solid`인가 | DATA_MODEL §6.3 TP-6 | `STAGE_ACTOR_START_INVALID` |

시간에 따른 실제 통과 여부(사라지는 구름 위에서 `fell_void{vanish}`, `sense_blocked`의 `tick + 1` 기준 등)는 검증기가 판단하지 않고 기준 해답 실행(§3.7 — 같은 `BoardSimulation`)이 확인한다.

### 3.10 크기 한도 (DATA_MODEL §1.5 → 코드)

| 한도 | 코드 | 단계 |
|---|---|---|
| manifest·world 256 KiB, 스테이지 512 KiB, 로케일 1 MiB | `SIZE_FILE_TOO_LARGE`(읽기 전) | B |
| 메시지 2,000자 | `LOC_MESSAGE_TOO_LONG` | B |
| `stage_list` 64개 | `SIZE_TOO_MANY_STAGES` | B |
| 보드 1×1~16×16, 높이 0~9, 엔티티 128 | `STAGE_BAD_VALUE` | B |
| AST 노드 300, 깊이 12, 함수·변수 8 | `STAGE_PROGRAM_INVALID`(`too_many_nodes`·`too_deep`·`too_many_*`) | B(첫 해답·starter) · F(전체) |
| 모듈 파일 4,096개, JSON 깊이 64(DMP-3 반영됨 — DATA_MODEL §1.5) | `SIZE_TOO_MANY_FILES`, `JSON_DEPTH_EXCEEDED` | B · B* |
| 보드 콘텐츠 기본안 12×12 초과(D-038, DATA_MODEL §1.5) | `STAGE_BAD_VALUE` **경고**(§3.4 머리 소프트 규칙) | B |
| (예산, 값은 PERFORMANCE_PLAN) 자산 8 MiB·2048 px, 모듈 64 MiB, 썸네일 512×288 | `SIZE_ASSET_LARGE`, `SIZE_MODULE_LARGE`, `SIZE_THUMBNAIL` | F(경고) |

---

## 4. 오류 보고와 격리

관련 REQ: REQ-MOD-046·905, REQ-MOD-014, REQ-PROC-153·154, REQ-SAVE-901(보존), REQ-SAFE-801 · 정본: DATA_MODEL §13(`boko.module_report`), §12.3(보존 규칙)

### 4.1 보고 (`boko.module_report`)

| 항목 | 규칙 |
|---|---|
| 언제 쓰나 | 부팅의 모듈 단계가 끝날 때 1회(`user://logs/module_report.json`). 런타임 문제(`REF_ENTRY_SCENE_FAILED`, `HOOK_*`)가 생기면 그 모듈 항목의 `issues[]`에 덧붙여 **다시 쓴다**(같은 실행 안 최대 1초에 1회로 묶음). **v0.7.1(Queen D-046 Q-7)**: Phase 1은 런타임 문제마다 **바로** 다시 쓴다(`ModuleService.report_runtime_issue` — P1의 런타임 문제는 월드 진입 실패뿐이라 드물다). 1초 1회 묶음은 훅 문제(`HOOK_*`)가 생기는 **P4**에 넣는다 |
| 쓰기 실패 | 로그만 남기고 게임은 계속(보고는 진단용이지 진행 데이터가 아니다) |
| 모듈 순서 | 등록 순서(`load_order`) → 그다음 격리·비활성 모듈을 `module_id` 사전순 |
| 문제 순서 | P-6(§3.1): `file` → `line` → `json_path` → `code` |
| 경로 | `path`는 논리 경로(`res://modules/<id>`, `user://modules/<id>`) — OS 절대 경로·사용자 이름을 쓰지 않는다(개인정보, D-011) |
| 상한 | 모듈 하나당 문제 200개. 넘으면 앞의 200개 + `issues_truncated: true`(FULL에서 로케일 하나가 통째로 빠지면 수백 개가 나올 수 있음) |
| CLI 출력 | 같은 형식을 표준 출력(`--format json`) 또는 파일(`--out`)로(§9.3) |

보고 필드는 DATA_MODEL v0.3 §13이 정본이다(이 문서의 DMP-2가 반영됨): `issues[].phase`(`boot`|`entry`|`hook`|`ci`), `issues[].details`(기계용 값: `expected`·`actual`·`first_line`·`issue_code`·`failure_code`…), `modules[].issues_truncated`, `modules[].load_order`, 머리의 `profile`(`boot`|`full`)·`mode`(`single`|`set`)·`sources[]`(`source_id`, `root`, `error|null`), CLI 출력에만 `validator`(`{name, version}`). 모두 선택 필드 추가라 `schema_version` 1 그대로다.

### 4.2 격리 규칙 (원문 §7 "잘못된 모듈은 전체 게임에 영향을 주지 않도록 격리")

| # | 규칙 | 왜 | 확인 |
|---|---|---|---|
| I-1 | **독립 검증**: 모듈 하나의 검증은 자기 디렉터리 + Core 레지스트리만 읽는다 | 한 모듈의 고장이 다른 모듈 검증 결과를 바꾸지 않음 | MT-007(하나를 빼도 나머지 보고 동일) |
| I-2 | **부분 로드 금지**: 어느 파일이든 오류가 하나라도 있으면 **모듈 전체**를 격리한다. "멀쩡한 스테이지만 올리기"는 하지 않는다 | 미션 사슬·잠금 해제·진행 숫자가 서로 엮여 있어 일부만 올리면 "7번 다음이 갑자기 9번" 같은 혼란과 저장 불일치가 생긴다. 규칙이 단순해야 테스트할 수 있다 | MT-151 |
| I-3 | **원자적 등록**: 모든 모델을 먼저 다 만든 뒤 의존성 해석을 거쳐 한 번에 등록. 등록 중 실패하면 그 모듈 항목을 되돌린다 | 반쯤 등록된 월드가 없게 | MT-151 |
| I-4 | **번역 격리**: 등록된 모듈의 카탈로그만 TranslationServer에 넣는다 | 격리된 모듈의 문장이 다른 화면에 새어 나오지 않게 | MT-151(격리 모듈 키 → 키 문자열 그대로) |
| I-5 | **모듈 간 영향은 두 가지뿐**: `module_id` 중복, 필수 의존 실패 전파 | 영향 범위를 예측 가능하게 | MT-050, MT-075 |
| I-6 | **잠금 조건은 막지 않는다**: 없는 모듈을 가리키는 잠금 해제 조건은 충족으로 간주(§5.5) | 한 섬이 빠져 다른 섬이 영영 잠기는 일 방지 | MT-153 |
| I-7 | **런타임 실패는 그 자리에서 끝낸다**: 월드 진입 실패 → 월드맵 복귀 + 이번 실행 동안 `unavailable`, 훅 실패 → 그 훅만 끔. 앱을 멈추거나 저장을 건드리지 않는다 | 아이 플레이가 끊기지 않게 | MT-156, MT-095 |
| I-8 | **검증기는 어떤 입력에도 멈추지 않는다**: 모듈마다 Logger 오류 수(`logger.engine_error_count()` — 네이티브 `Logger`를 상속한 `EngineErrorCapture`가 센 엔진 오류, ARCHITECTURE v0.7 §5.10)를 앞뒤로 비교해 늘면 그 모듈을 `CORE_VALIDATOR_FAULT`로 격리하고 다음 모듈로 간다. 퍼즈 입력(무작위 바이트·깊은 중첩·거대 숫자)을 테스트에 넣는다 | GDScript 런타임 오류는 함수를 조용히 멈추게 한다(A1) — 다음 모듈까지 망가지지 않게 | MT-108·MT-158 |

### 4.3 저장 데이터와의 관계 (사라진 모듈의 진행 기록 보존)

| # | 규칙 | 담당 |
|---|---|---|
| SV-1 | 설치에 없거나 격리된 모듈의 `progress.worlds/stages/missions`, `drafts`, `inventory.cosmetics_owned`, `achievements`를 **지우지 않는다**(DATA_MODEL §12.3 보존 규칙). 부팅의 `progression.reconcile(registry)`는 "주인 없는 기록" 표시를 **메모리에만** 하고 파일에 쓰지 않는다 | SaveManager·ProgressionService |
| SV-2 | 진행 기록이 있는 미등록 월드는 월드맵에 "쉬는 중" 카드로 보인다(그 월드에서 모은 별 수는 저장에서 읽어 보여 줌). 진행 기록이 없으면 아무것도 보이지 않는다 | WorldManager → UI_UX_SPEC |
| SV-3 | **숫자가 줄지 않는다**: 전체 별 합·XP·업적 진행 같은 총계는 주인 없는 기록도 포함해 계산한다 — 모듈이 빠졌다고 아이의 별이 줄어 보이면 안 된다(D-026 정신). 잠금 해제 조건 `stars_total_at_least`도 같은 총계를 쓴다 | ProgressionService(B3·A2 확인 요청, §14.4) |
| SV-4 | **한 번 열린 월드는 닫히지 않는다**: `progress.worlds[].unlocked = true`는 다시 계산해도 false로 돌리지 않는다 | WorldManager |
| SV-5 | 모듈 새 버전에서 스테이지가 빠지면 그 기록은 주인 없는 기록으로 남는다. **출시한 `stage_id`의 local_id를 다른 퍼즐에 재사용하지 않는다**(콘텐츠 ID 안정성 — 리뷰 규칙, CLI `--baseline`으로 경고 가능, §9.2) | 모듈 작성자 |
| SV-6 | 팔레트가 바뀐 스테이지의 초안(`drafts`)이 이제 허용되지 않는 블록을 가지면 편집기가 검증 문제로 보여 줄 뿐 초안을 지우지 않는다 | StageManager·편집기 |
| SV-7 | 장착 꾸미기가 없는 모듈 것이면 표시만 기본값(데이터 보존, DATA_MODEL §12.3). `last_location`이 미등록 월드면 월드맵에서 시작 | SaveManager·GameManager |

### 4.4 사용자에게 보이는 방식 — 8~12세 아이 관점 (BRIEF §7-8)

> 질문: "섬 하나가 고장 나면 아이는 무엇을 겪나?" → 답: **무섭거나 자기 탓처럼 느껴지는 것은 하나도 보이지 않고**, 진행은 안전하다는 것만 전한다. 조치는 보호자가 한다.

| 누구 | 보이는 것 | 보이지 않는 것 |
|---|---|---|
| 아이 | ① 진행 기록이 없는 고장 섬: 월드맵에 아예 없음 ② 진행 기록이 있는 고장·삭제 섬: 구름에 덮여 잠든 섬 카드 — `core.module.resting.title` "이 섬은 지금 쉬고 있어요", `core.module.resting.body` "모은 별 {stars}개는 잘 보관하고 있어요. 어른에게 이 화면을 보여 주세요." + [확인] 하나 ③ 섬에 들어가다 실패: 전환 연출이 부드럽게 멈추고 월드맵으로 돌아와 같은 문구 ④ 섬이 하나도 없음: 보코가 "섬을 준비하고 있어요"라고 말하는 빈 월드맵 ⑤ 연출 스크립트 고장: 아무것도(기본 연출로 진행) | 오류 코드, 파일 이름, "오류·에러·실패·손상" 같은 단어, 빨간 X·경고 삼각형, 영어 개발자 메시지 |
| 보호자 | 설정 > 정보 > **콘텐츠 상태**: 섬마다 이름(번역이 있으면)·상태(정상 / 쉬는 중 / 다른 섬이 필요해요)·이유 분류(아래)·기록 파일 위치를 **글로** 표시(`PlatformPort.get_user_data_dir_display()` — 링크를 열지 않음, D-023). 할 수 있는 조치 안내: "게임을 최신 버전으로 업데이트", "다시 설치", (향후 external) "추가한 섬 폴더를 지우기" | 네트워크 기능·외부 링크 |
| 개발자(디버그 빌드) | 부팅 직후 토스트 "모듈 {n}개 격리 — F9" + DebugRoot 오버레이에 문제 목록, `module_report.json`, CLI | — |

**이유 분류** (코드 계열 → Core 로컬라이즈 키, 문구는 UI_UX_SPEC·B4가 확정):

| 계열 | 키 | 보호자 문구(ko 초안) |
|---|---|---|
| `MANIFEST_NOT_FOUND`, `REF_FILE_NOT_FOUND`, `REF_RESOURCE_NOT_FOUND`, `REF_SCENE_DEPENDENCY_MISSING`, `REF_ENTRY_SCENE_FAILED` | `core.module.reason.missing_file` | 섬에 필요한 파일이 빠져 있어요 |
| `JSON_*`, `*_BAD_*`, `*_MISSING_FIELD`, `*_WRONG_TYPE`, `*_NOT_INTEGER`, `ID_*`, `WORLD_*`, `STAGE_*`, `LOC_*`, `REF_*`(나머지) | `core.module.reason.bad_data` | 섬의 내용 형식이 맞지 않아요 |
| `VERSION_*` | `core.module.reason.needs_update` | 이 섬은 더 새로운 게임 버전이 필요해요 |
| `DEP_*` | `core.module.reason.needs_other` | 다른 섬이 먼저 있어야 해요 |
| `SECURITY_*` | `core.module.reason.safety` | 안전 규칙에 맞지 않아 쉬게 했어요 |
| `SIZE_*` | `core.module.reason.too_big` | 섬이 너무 커서 열 수 없어요 |
| `CORE_*` | `core.module.reason.internal` | 게임 안 문제로 열 수 없어요 |

---

## 5. ModuleService · WorldRegistry API와 의존성·버전 해석

관련 REQ: REQ-MOD-023·040·041·904·906, REQ-ARCH-014, REQ-TEST-010·017·018 · 정본: DATA_MODEL §9.2(Dependency)·§9.3(호환성)·§8.4(UnlockSpec)·§14(클래스 대응), ARCHITECTURE §3.3·§4.2

시그니처 규칙은 ARCHITECTURE §5를 따른다(정적 타입, RefCounted, 동기, 실패는 반환값). 이 절의 클래스 이름·계층·파일은 ARCHITECTURE v0.3 §3.3(모듈 장치 표와 "그 밖의 클래스" 목록)·§10.1에 반영됐다(AP-7 반영됨). **ARCHITECTURE가 시그니처까지 정한 것은 그쪽이 정본**이고 이 문서는 똑같이 옮겨 적을 뿐이다: `ModuleProbePort`·`HookScriptProbe`(§5.13), `ModuleSourcePort`·`SceneInspection`(§5.5), `HeadlessRunner.run()`(§3.2), `AppConfig` 단독 실행 필드(§4.2). 나머지(`ModuleService`·`ModuleRecord`·`ValidationOptions` 등)의 메서드 시그니처는 이 문서가 정한다. "ModuleRegistry"라는 별도 클래스는 두지 않는다 — 격리된 모듈까지 포함한 **모듈 기록 조회는 `ModuleService`**, 등록된 콘텐츠 조회는 **`WorldRegistry`**가 맡는다.

### 5.1 `ModuleService` (application, `core/application/module/module_service.gd`)

```gdscript
class_name ModuleService
extends RefCounted
## 발견 → 검증 → 의존성 해석 → 등록 → 보고(D-009). 부팅에 한 번 discover_all(), 이후 조회만.
signal report_updated(report: ModuleLoadReport)     # 부팅 1회 + 런타임 문제 추가 시. EventManager.module_report_ready로도 중계

func _init(sources: Array[ModuleSourcePort], validator: ModuleValidator, worlds: WorldRegistry,
		localization: LocalizationManager, report_sink: ModuleReportSink, logger: BokoLog,
		clock: ClockPort, options: ModuleServiceOptions) -> void: ...
func discover_all() -> ModuleLoadReport: ...                       # §1.4
func get_report() -> ModuleLoadReport: ...
func get_record(module_id: StringName) -> ModuleRecord: ...        # 없으면 null (격리 모듈도 기록은 있음)
## 등록 순서 → 격리·비활성(module_id 순). status_filter 예: [&"quarantined", &"disabled_dependency"]
func list_records(status_filter: PackedStringArray = PackedStringArray()) -> Array[ModuleRecord]: ...
func is_available(module_id: StringName) -> bool: ...              # registered이고 unavailable이 아님
## 런타임 문제 보고(월드 진입·훅). unavailable 표시까지 하려면 mark_unavailable도 부른다.
func report_runtime_issue(module_id: StringName, issue: ModuleIssue) -> void: ...
func mark_unavailable(module_id: StringName, issue: ModuleIssue) -> void: ...   # 이번 실행 동안만
```

```gdscript
class_name ModuleServiceOptions
extends RefCounted
var validation: ValidationOptions                    # 부팅은 BOOT 프로필
var module_filter: PackedStringArray = PackedStringArray()   # 비면 전부. 개발 런처 --only-module (§8.1)
var include_filter_dependencies: bool = true         # 필터한 모듈의 필수 의존도 함께 발견
var max_report_issues_per_module: int = 200
```

```gdscript
class_name ModuleRecord   # core/application/module/module_record.gd
extends RefCounted
enum State { DISCOVERED, PARSED, VALIDATED, RESOLVED, REGISTERED, ACTIVE, UNAVAILABLE, QUARANTINED, DISABLED_DEPENDENCY }
var module_id: StringName          # manifest를 못 읽으면 디렉터리 이름
var dir_name: String
var source_id: StringName          # &"builtin" | &"user" | 테스트 소스 이름
var trust_level: StringName        # 출처가 정한 실제 값
var root: String                   # 논리 경로
var state: State = State.DISCOVERED
var manifest: ModuleManifest       # 못 읽으면 null
var world: WorldDefinition         # 못 읽으면 null
var stages: Dictionary = {}        # StringName stage_id → StageDefinition
var catalogs: Dictionary = {}      # String locale → Dictionary(messages) — 검증 때 읽은 것을 등록에 재사용
var issues: Array[ModuleIssue] = []
var load_order: int = -1
func has_errors() -> bool: ...
func report_status() -> StringName: ...   # &"loaded" | &"quarantined" | &"disabled_dependency" (§1.3 표)
func is_registered() -> bool: ...         # v0.7 보조(P1-D) — state ∈ {REGISTERED, ACTIVE, UNAVAILABLE}
func sort_issues() -> void: ...           # v0.7 보조 — file → line → json_path → code 순(보고 결정성)
```

```gdscript
@abstract
class_name ModuleReportSink   # core/application/module/module_report_sink.gd (v0.7 — §1.4 (5) 보고 출구, P1-D 구현)
extends RefCounted
## 실구현 FileModuleReportSink(core/infrastructure/module/file_module_report_sink.gd): _init(path: String = "user://logs/module_report.json"), report_path().
## CompositionRoot가 저장 루트 기준 경로로 만든다. 잠금 held 인스턴스(LK-5)·테스트는 null을 넘긴다 = 쓰지 않음. 쓰기 실패는 로그만(게임 계속)
@abstract func write(report: ModuleLoadReport) -> Error
```

```gdscript
class_name ModuleIssue   # core/application/module/module_issue.gd (DATA_MODEL §14)
extends RefCounted
var severity: StringName      # &"error" | &"warning"
var code: StringName          # §3.4
var file: String              # 모듈 루트 기준, 모듈 수준 문제는 ""
var json_path: String         # "$..." 또는 "$"
var line: int = 0             # 1부터, 모르면 0 (보고 JSON에는 null)
var message: String           # 개발자용 영어
var details: Dictionary = {}  # 기계용 값 (DMP-2)
var phase: StringName = &"boot"
static func error(code: StringName, file: String, json_path: String, message: String, details: Dictionary = {}) -> ModuleIssue: ...
static func warning(code: StringName, file: String, json_path: String, message: String, details: Dictionary = {}) -> ModuleIssue: ...
func to_dict() -> Dictionary: ...
```

### 5.2 `ModuleValidator` (application) · `ValidationOptions` · `ModuleProbePort`

```gdscript
class_name ModuleValidator   # core/application/module/module_validator.gd
extends RefCounted
func _init(blocks: BlockRegistry, mechanics: MechanicRegistry, asset_keys: AssetKeyTable,
		core_catalogs: CoreCatalogIndex, script_rules: ModuleScriptRules,
		probe: ModuleProbePort, solutions: StageSolutionChecker, logger: BokoLog) -> void: ...
## 모듈 하나 — 그룹 G0~G10(+FULL이면 F1~F4). 다른 모듈을 보지 않는다(I-1).
func validate_module(dir: String, source: ModuleSourcePort, options: ValidationOptions) -> ModuleRecord: ...
## CLI --all 세트 검사: REF_UNLOCK_TARGET_MISSING 격상 등 모듈 간 데이터 검사(의존성 해석은 DependencyResolver)
func validate_set(records: Array[ModuleRecord], options: ValidationOptions) -> void: ...
```

- **Phase 1 구현 범위(v0.7 — P1-D, ARCHITECTURE §13 "ModuleService/Validator(manifest·world 수준)")**: 생성자는 `_init(blocks, mechanics, asset_keys: AssetKeyTable, probe, logger)` — `CoreCatalogIndex`·`ModuleScriptRules`·`StageSolutionChecker`는 P4 타입이라 P4에 위 계약 시그니처로 맞춘다(`asset_keys` 타입 이름은 DATA_MODEL §14 `AssetKeyTable` — v0.6까지의 `AssetKeyCatalog` 표기 정정). P1 검사 = G1(크기·BOM·parse·B* 어휘·객체) · G2/G3 manifest 전부(필드·형식·신원·SemVer·`minimum_core_version`·`schema_version`·신뢰 상승·S-1·S-3 경로·훅 종류) · world·stage·locale 머리와 필드 형식 · G4 ID · G5 필수 파일·가져오기 자산 존재(로드 없음)·확장자·경로 탈출·Core 자산 키·모듈 안 참조·S-7 · G6 미션 ↔ 스테이지 · I-8 · X(DependencyResolver). **P4로 남김**: G0 인벤토리(`list_files`·`FILE_*`·금지 파일·S-2), G7, G9, G10·S-4, FULL F1~F4, `validate_set()`(P1은 빈 메서드).
- **P4 단계 0(v0.7.4 — Queen D-074, 계약 변경 AD-4)**: 생성자를 위 계약 시그니처 8인수로 맞췄다(조립 루트·시험 6곳 같은 커밋 — 기존 시험 그대로 통과). `core_catalogs`·`script_rules`·`solutions`는 받아 두기만 하고(조립 루트는 단계 1까지 null) G9·G10·FULL F3 검사는 P4-M이 켠다. 타입 위치: `ModuleScriptRules`·`CoreCatalogIndex` = `core/domain/common/`(값 객체 — DATA_MODEL §14), `StageSolutionChecker` = `core/application/module/`(§3.7 시그니처 그대로). `CoreCatalogIndex`의 필드·질의는 정본에 없다 — P4-M이 G9 구현과 함께 정해 여기에 적는다. 텍스트 검사기 둘(domain — 로드보다 먼저, BRIEF §8 B2)의 시그니처:

```gdscript
# core/domain/module/schema/script_source_scanner.gd — S-4 허용 문법 부분집합(ARCHITECTURE §5.12.3)·H-3. 구현 P4-K
class_name ScriptSourceScanner
extends RefCounted
## 위반마다 SchemaIssue 하나(code = §3.4.9 SECURITY_SCRIPT_*, line = 1부터) — ModuleValidator가 파일 이름을 붙여 ModuleIssue로 옮긴다. 비면 통과
static func scan(text: String, rules: ModuleScriptRules) -> Array[SchemaIssue]: ...

# core/domain/module/schema/scene_text_scanner.gd — §3.6.2 ②(허용 목록 §3.6.2a = rules.scene_rules). 구현 P4-K
class_name SceneTextScanner
extends RefCounted
## path = 모듈 루트 기준 파일 경로. 결과를 SceneInspection.rule_issues(ModuleIssue)로 옮기는 것은 ModuleValidator — probe_scene과 같은 문제(패리티 MT-187)
static func scan(path: String, text: String, rules: ModuleScriptRules) -> Array[SchemaIssue]: ...
```

- **`CoreCatalogIndex`(v0.7.5 — P4-M, Queen D-075 CR-S3)** — `core/domain/common/core_catalog_index.gd`(값 객체, I/O 없음). 모듈 검증이 대조하는 Core 이름 목록: ① Core 번역 카탈로그 키(로케일마다 — 모듈 데이터의 `core.*` 참조, G9 `LOC_MISSING_KEY`) ② 표현 값 목록(`PresentationPresets` — `presets.json`, §3.6.3 표) ③ 학습 분류(`core/data/learning/categories.json`). 빈 칸 = "모름"(그 대조 생략 — Core 데이터 없이 도는 단위 시험). 만드는 길은 하나 — `CoreCatalogReader.read(core_data, presets)`(application, `core/application/module/core_catalog_reader.gd` → `{index, problems}`)를 부팅 조립 루트와 CLI가 같이 부른다(P-1).

```gdscript
class_name CoreCatalogIndex
extends RefCounted
static func make(messages_by_locale: Dictionary, p_presets: PresentationPresets = null,
		p_categories: PackedStringArray = PackedStringArray()) -> CoreCatalogIndex: ...   # locale → {key → 문장} 또는 키 목록
func locales() -> PackedStringArray: ...
func has_locale(locale: String) -> bool: ...
func has_key(locale: String, key: String) -> bool: ...
func key_count(locale: String) -> int: ...
func presets() -> PresentationPresets: ...                  # null = 표현 값 대조 생략
func learning_categories() -> PackedStringArray: ...
func is_learning_category(name: String) -> bool: ...        # 목록을 모르면 true
```

- **P5-V 구현 메모(Phase 5 단계 1a)**: `validate_set`이 보는 잠금 조건 = world·미션·스테이지 `unlock` · 허브 `state_props[]`의 `visible_when`·`hidden_when` · 꾸미기·업적 `unlock`. 다른 모듈 대상마다 ① 그 모듈 기록이 없거나 자기 오류가 있으면 "충족 간주"(`not_loaded`) ② 있으면 대상 존재·조건 수 대조(`not_defined`·`out_of_range` — §3.4.4 `REF_UNLOCK_TARGET_MISSING` 행). "있다" = 이 호출을 시작할 때 오류 없는 기록(같은 호출이 세트 오류로 격리한 기록도 그 호출 안에서는 있는 것으로 본다 — 한 번 실행으로 사슬의 오타를 모두 보이게). 새 선택 필드: `hidden_when`의 자기 모듈 대상 = `REF_UNKNOWN_ID`(G5 — `visible_when`과 같은 함수), 스테이지 `solve_together` 꼴은 스테이지 파서(G2 — 게임 실행 중 읽기와 같은 함수), 그 NPC가 이 모듈 `npcs[]`에 있는지는 G5. 시험(ID 없음) = `tests/module/test_p5_fields.gd`·`test_module_set.gd`(가짜 4모듈 — 진짜 사슬 대조는 Phase 5 단계 3 MT-007 원형).
- **P4-M 구현 메모(v0.7.5)**: G9 로컬라이즈는 `core_catalogs`가 주어질 때 돈다(인수 null = P1 범위 — 단위 시험 견본이 G9 이전 꼴). FULL F4 자산 예산(`SIZE_ASSET_LARGE`·`SIZE_MODULE_LARGE`·`SIZE_THUMBNAIL`)의 크기 출처는 `ValidationOptions.asset_stats: ModuleAssetStats`(CLI가 `FileAssetStats`를 넣는다 — `ModuleSourcePort`에 크기 질의가 없어서. null = 생략). CLI 표식 `checks` = 코드 표(`ModuleCodes` — §3.4 사본)에서 이번 실행이 켠 코드 수(B 언제나 · B* 텍스트 검사 · F는 FULL에서, F3 묶음은 풀이 실행, 로드 검사 7개는 probe, 예산 3개는 크기 출처가 있을 때). `ModuleRecord.solved_stages`(F3가 문제 없이 끝난 스테이지) → 표식 `stages_solved`. 어휘 문제 상한(U-MS-19) 생략 줄 = 그 파일 201번째 문제의 코드를 `warning`으로.

```gdscript
class_name ValidationOptions   # core/application/module/validation_options.gd
extends RefCounted
enum Profile { BOOT, FULL }
enum StrictMode { AUTO, ALWAYS, NEVER }
var profile: Profile = Profile.BOOT
var strict_lexical: StrictMode = StrictMode.AUTO     # §3.5.4
var source_text_checks: StrictMode = StrictMode.AUTO # B* 텍스트 검사(S-4·씬 내장 스크립트·URL)
var is_debug_build: bool = false                     # AUTO 해석(PlatformPort)
var core_version: SemVer                             # null이면 CoreInfo.CORE_VERSION. 테스트·CLI --core-version
var solve: bool = true                               # FULL의 F3
var inspect_scenes: bool = true                      # FULL의 F1
var probe_scripts: bool = true                       # FULL의 F2 (builtin만, external은 언제나 false)
var set_mode: bool = false
func resolves_strict(trust_level: StringName) -> bool: ...   # AUTO → external or is_debug_build or FULL
```

**`ModuleProbePort` — ARCHITECTURE v0.3 §5.13이 정본(이름·인자·반환·계층을 그대로 옮김)**. 포트 = application/ports, 구현 `GodotModuleProbe` = infrastructure.

```gdscript
# core/application/ports/module_probe_port.gd
@abstract
class_name ModuleProbePort
extends RefCounted
## 실구현: core/infrastructure/module/godot_module_probe.gd. FULL 프로필(CLI·CI)과 런타임(월드 진입 마커 확인)만 쓴다.
## 부팅(BOOT) 검증은 이 포트를 부르지 않는다 — 씬·스크립트는 load()만 해도 코드가 돈다(BRIEF §8 B2).
## 호출자 책임: 대상이 builtin이고 보안 검사(MODULE_SYSTEM §3.6 1~3단계)를 통과했다. external 경로면 즉시 실패를 돌려준다.

## 씬을 로드해 SceneState로 노드 경로·타입을 읽는다(마커 검사 REF_MARKER_*). 로드 중 Logger 오류가 늘면 ok = false.
## v0.5(AR3-101·102): 인스턴스된 PackedScene(가져온 .glb 포함)의 실제 경로·내용까지 재귀로 같은 씬 규칙을 적용한다(§3.6.2 ④).
@abstract func probe_scene(path: String) -> SceneInspection
## 스크립트를 로드해 훅 계약을 확인한다: get_base_script() 사슬에 base_path가 있는가, is_abstract(), can_instantiate().
@abstract func probe_hook_script(path: String, base_path: String) -> HookScriptProbe

# core/application/ports/hook_script_probe.gd
class_name HookScriptProbe
extends RefCounted
var loaded: bool            # 컴파일 성공(깨진 스크립트도 load()는 non-null — A1 실측 → Logger 오류 수·can_instantiate로 판정)
var extends_base: bool      # S-5
var is_abstract: bool       # S-6
var can_instantiate: bool   # S-6
var error: BokoError
```

- `probe_scene()`의 반환 `SceneInspection`은 `ModuleSourcePort.inspect_scene()`(로드 없음, ARCHITECTURE §5.5)과 **같은 타입**이다 — 필드 `ok`·`node_names`·`node_paths`·`node_types`·`has_script`·`script_paths`·`dependencies`·`dependency_refs`(v0.5 — `ext_resource`마다 `{uid, path, resolved}`, §3.6.2 ①)·`rule_issues`·`error`. 부팅은 `inspect_scene()`(의존 목록 + 텍스트 — `rule_issues`는 `SceneTextScanner`), FULL·월드 진입은 `probe_scene()`(로드 + `SceneState`·`Animation` API — §3.6.2 ④·⑤)으로 같은 구조를 채운다. 텍스트와 `SceneState`가 같은 씬에서 다른 `rule_issues`를 내면 검증기 결함이다(패리티 MT-187).
- 결과 → 코드: `probe_scene().ok == false` → `REF_SCENE_LOAD_FAILED`, 마커 이름·개수·타입 → `REF_MARKER_MISSING`·`REF_MARKER_NOT_UNIQUE`·`REF_MARKER_WRONG_TYPE`. `probe_hook_script()`: `loaded == false` → `SECURITY_SCRIPT_PARSE_ERROR`, `extends_base == false` → `SECURITY_SCRIPT_BAD_BASE`(S-5), `is_abstract or not can_instantiate` → `SECURITY_SCRIPT_ABSTRACT`(S-6).
- `base_path`는 훅 종류마다 Core 데이터 `core/data/modules/module_script_rules.json`의 `hook_bases`(§6.4, ARCHITECTURE §5.12.3)에서 꺼낸 **경로 문자열**이다. tools 계층은 presentation을 참조할 수 없고(ARCHITECTURE §2.3) `ModuleValidator`(application)는 `ResourceLoader`를 쓸 수 없으므로, 로드 검사는 이 포트 뒤 infrastructure에서 경로로 비교한다 — infrastructure도 presentation 클래스 이름을 참조하지 않는다. 런타임 `ModuleScriptLoader`(presentation)는 같은 검사를 직접 하고 실패하면 그 훅만 끈다(ARCHITECTURE §5.12.4).
- `.import` 가져오기 설정 검사(`SECURITY_IMPORT_SCRIPT`)는 로드가 필요 없으므로 이 포트가 아니라 `ModuleSourcePort.read_text()`로 한다(§3.6.2 3번).

### 5.3 `WorldRegistry` (domain, `core/domain/module/world_registry.gd`)

```gdscript
class_name WorldRegistry
extends RefCounted
## 등록된(검증·의존성 통과) 월드 콘텐츠의 읽기 전용 색인. I/O 없음. 부팅 때 ModuleService만 register(), 이후 freeze().

## --- 등록 (ModuleService 전용) ---
func register(entry: RegisteredWorld) -> Result: ...      # 같은 module_id·같은 NsId가 이미 있으면 실패, freeze 뒤 실패
func freeze() -> void: ...
func is_frozen() -> bool: ...

## --- 월드 ---
func has_world(world_id: StringName) -> bool: ...
func get_world(world_id: StringName) -> RegisteredWorld: ...                 # 없으면 null
## 정렬: world.map.order 오름차순 → 같으면 module_id 사전순(DATA_MODEL §8.2)
func list_worlds(filter: WorldFilter = null) -> Array[RegisteredWorld]: ...
func world_count() -> int: ...

## --- 스테이지·미션·NPC·학습 목표 ---
func get_stage(stage_id: StringName) -> StageDefinition: ...
func list_stages(world_id: StringName) -> Array[StageDefinition]: ...       # manifest.stage_list 순서
func get_stage_world_id(stage_id: StringName) -> StringName: ...
func get_stage_index(stage_id: StringName) -> int: ...                       # stage_list 안 위치(0부터), 기본 잠금 규칙 "바로 앞 스테이지"용
func get_mission(mission_id: StringName) -> MissionDefinition: ...
func list_missions(world_id: StringName) -> Array[MissionDefinition]: ...   # world.json 순서
func get_mission_for_stage(stage_id: StringName) -> MissionDefinition: ...   # 없으면 null
func get_npc(npc_id: StringName) -> NpcDefinition: ...
func get_objective(objective_id: StringName) -> LearningObjective: ...
func list_objectives(world_id: StringName) -> Array[LearningObjective]: ...
## v0.7: 아래 둘은 반환 타입(domain/progression)과 함께 P4에 더한다 — P1 코드에는 없다(P1 계약 ARCHITECTURE §5.14에 나오지 않음). NsId 중복 판정은 P1에도 world.json id로 한다
func get_cosmetic(cosmetic_id: StringName) -> CosmeticDefinition: ...       # 모듈 꾸미기만(Core 꾸미기는 ProgressionService)
func get_achievement(achievement_id: StringName) -> AchievementDefinition: ...

## --- NsId 소유 ---
static func owner_of(ns_id: StringName) -> StringName: ...    # 접두(module_id). 등록 여부와 무관
func is_registered_namespace(module_id: StringName) -> bool: ...
```

```gdscript
class_name RegisteredWorld   # 값 객체
extends RefCounted
var module_id: StringName
var manifest: ModuleManifest
var world: WorldDefinition
var root: String
var source_id: StringName
var trust_level: StringName
var load_order: int
var stages: Array[StageDefinition] = []   # v0.7(P1-D) — 검증된 스테이지(manifest.stage_list 순서). register(entry) 하나로 get_stage·list_stages를 채운다

class_name WorldFilter
extends RefCounted
var learning_category: StringName = &""     # 빈 값 = 전부
var trust_level: StringName = &""
```

- 잠금 해제·별 합·완료 여부처럼 **진행 저장이 필요한 질의는 WorldRegistry에 두지 않는다**(domain 레지스트리는 콘텐츠만 안다). 그런 질의는 `WorldManager`(application)가 `WorldRegistry` + 저장 진행으로 계산한다(§5.5).

### 5.4 의존성·버전 해석 (ADR-0016)

```gdscript
class_name SemVer   # core/domain/common/semver.gd
extends RefCounted
var major: int
var minor: int
var patch: int
static func parse(text: String) -> SemVer: ...            # DATA_MODEL §1.3 정규식. 아니면 null(pre-release·build 표기 없음)
func compare(other: SemVer) -> int: ...                   # -1 | 0 | 1 (major → minor → patch 숫자 비교)
func in_range(min_inclusive: SemVer, max_exclusive: SemVer) -> bool: ...   # max_exclusive == null → 상한 없음
## DATA_MODEL §9.3: 0.x 동안 core ≥ minimum, 1.0.0부터 major 일치 추가
static func core_compatibility(core: SemVer, minimum: SemVer) -> StringName: ...   # &"ok" | &"too_old" | &"major_mismatch"
func _to_string() -> String: ...
```

```gdscript
## v0.7 정정(P1-D N-D02): ModuleCandidate·ResolutionPlan·SchemaIssue는 domain(core/domain/module/, schema/) — domain DependencyResolver의 시그니처가 쓰므로
##   application에 두면 R-2 위반이던 내부 모순. ModuleService가 SchemaIssue에 파일 이름을 붙여 ModuleIssue로 옮긴다
class_name DependencyResolver   # core/domain/module/dependency_resolver.gd
extends RefCounted
static func resolve(candidates: Array[ModuleCandidate], core: SemVer) -> ResolutionPlan: ...

class_name ModuleCandidate      # 입력(값). 검증을 마친 모든 모듈(자기 오류가 있는 것도 "존재"는 한다)
extends RefCounted
var module_id: StringName
var version: SemVer             # 못 읽었으면 null
var trust_level: StringName
var dependencies: Array[ModuleDependency]
var has_own_errors: bool

class_name ResolutionPlan
extends RefCounted
var order: Array[StringName] = []        # 등록 순서(의존 대상 먼저). 상태 ok만
var status: Dictionary = {}              # module_id → &"ok" | &"quarantined" | &"disabled_dependency"
var issues: Dictionary = {}              # module_id → Array[SchemaIssue] (DEP_*) — v0.7 정정(옛 표기 ModuleIssue)
func issues_of(module_id: StringName) -> Array[SchemaIssue]: ...
func status_of(module_id: StringName) -> StringName: ...

class_name SchemaIssue   # core/domain/module/schema/schema_issue.gd (v0.7) — domain 문제 값(파일 이름 없음)
extends RefCounted
var severity: StringName = &"error"   # &"error" | &"warning"
var code: StringName                  # §3.4 이름
var json_path: String = "$"
var line: int = 0
var message: String
var details: Dictionary = {}
static func error(p_code: StringName, p_json_path: String, p_message: String, p_details: Dictionary = {}) -> SchemaIssue: ...
static func warning(p_code: StringName, p_json_path: String, p_message: String, p_details: Dictionary = {}) -> SchemaIssue: ...
static func to_result(value: Variant, issues: Array[SchemaIssue]) -> Result: ...   # from_dict 감싸개(DATA_MODEL §14)
```

**알고리즘**(입력 크기 V 모듈·E 의존, O(V+E), 결정적):

1. **선언 검사**(모듈마다): `DEP_SELF`, `DEP_DUPLICATE`, `DEP_BAD_RANGE`, 버전 문자열(`VERSION_BAD_SEMVER`는 G3에서 이미).
2. **대상 찾기**(전체 후보 — 자기 오류가 있는 모듈도 "설치는 된" 것으로 본다): 없음 → 필수 `DEP_MISSING` / 선택 `DEP_OPTIONAL_MISSING`(W). 있음 → `in_range` 아니면 필수 `DEP_VERSION_MISMATCH` / 선택 `DEP_OPTIONAL_MISMATCH`(W, 없는 것으로 취급). builtin → external이면 `DEP_TRUST_MISMATCH`.
3. **순환**: 필수 의존 간선만으로 그래프를 만들고 Tarjan 강한 연결 요소. 크기 ≥ 2인 요소의 모든 모듈에 `DEP_CYCLE`(메시지에 고리 경로). 선택 의존은 순환 판정·순서에 쓰지 않는다.
4. **순서**: 남은 비순환 그래프를 Kahn 위상 정렬. 동시에 나갈 수 있는 모듈은 `module_id` 사전순 → 같은 입력이면 같은 순서.
5. **전파**: 위상 순서대로 상태를 정한다 — 자기 오류(1~3 포함) → `quarantined` / 그렇지 않고 필수 의존 중 하나라도 `ok`가 아님 → `DEP_FAILED`, `disabled_dependency` / 그 밖 → `ok`. 선택 의존은 실패를 전파하지 않는다.

**버전 정책**(작성자 안내 — DATA_MODEL `Dependency`는 `min_version` + `max_version_exclusive`만 두며 `^`·`~` 같은 범위 문법을 두지 않는다. 명시적 두 값이 아이용 콘텐츠 도구에서 오해가 적다):

| 대상 버전대 | 권장 `max_version_exclusive` | 이유 |
|---|---|---|
| `0.y.z` | `0.(y+1).0` | 0.x는 MINOR에서 깨질 수 있음(semver 관례) |
| `x.y.z` (x ≥ 1) | `(x+1).0.0` | MAJOR = 호환 깨짐(ARCHITECTURE §12) |

**v1에서 의존성이 하는 일**: `content_kind`가 `world`뿐이고 모듈 간 파일 참조가 금지(§2.1)이므로 v1 의존성의 효과는 ① 존재·버전 보장 ② 등록 순서 ③ 다른 모듈 NsId 참조 허가(예: 보상으로 다른 월드의 꾸미기 지급) 셋뿐이다. 4개 기본 월드는 의존성이 없다(§2.2). 향후 `content_kind: asset_pack`(공유 자산 모듈)이 생기면 그때 "의존 모듈의 자산 키" 규칙을 ADR로 정한다(§13).

### 5.5 잠금 해제 질의 — 레지스트리에 기대는 부분 (DATA_MODEL U-DM-09 결정)

```gdscript
class_name UnlockEvaluator   # core/domain/progression/unlock_evaluator.gd (UnlockSpec 평가, DATA_MODEL §14)
extends RefCounted
static func evaluate(spec: UnlockSpec, context: UnlockContext) -> UnlockStatus: ...

class_name UnlockContext
extends RefCounted
var progress: ProgressView         # 저장 진행의 읽기 전용 보기(주인 없는 기록 포함 — SV-3)
var registry: WorldRegistry        # 대상이 등록됐는지

class_name UnlockStatus
extends RefCounted
var unlocked: bool
var unmet: Array[UnlockCondition] = []      # 남은 조건 — "모험의 섬을 끝내면 열려요" 안내용
var assumed: Array[UnlockCondition] = []    # 대상 모듈이 없어 충족으로 간주한 조건(보고·디버그용)
```

**U-DM-09 결정(모듈 시스템 쪽)**: 다른 모듈을 가리키는 조건(`world_completed`, `world_stars_at_least`, `stages_completed_in_world`, 다른 모듈의 `stage_completed`·`stage_stars_at_least`·`mission_completed`)은 대상 모듈이 **부팅에서 등록되지 않았으면**(없음·`quarantined`·`disabled_dependency`) 충족으로 간주하고 `assumed`에 넣는다. 세부:
- 런타임 `unavailable`(그 실행에서 진입만 실패)은 "없음"이 아니다 — 조건을 평소대로 계산한다(일시적 고장으로 커리큘럼을 건너뛰지 않게).
- 자기 모듈 안 대상은 반드시 있어야 한다(없으면 검증 오류 `REF_UNKNOWN_ID`) — 간주 규칙은 다른 모듈에만.
- 저장에 그 대상의 기록이 **있으면** 간주하지 않고 기록으로 판정한다(이미 W1을 깬 아이는 W1 모듈이 잠시 빠져도 같은 결과).
- B3(GAME_DESIGN)는 게임 흐름 쪽에서 이 결정을 확인한다(§14.1 U-MS-01).

`WorldManager`(application) 공개 질의 — ARCHITECTURE §3.1의 `list_world_cards()`를 구체화:

```gdscript
func list_world_cards() -> Array[WorldCard]: ...                 # 등록 월드(정렬 §5.3) + 진행 기록 있는 미등록 월드("resting") 끝에
func get_unlock_status(world_id: StringName) -> UnlockStatus: ...
func can_enter(world_id: StringName) -> bool: ...                # 등록 ∧ is_available ∧ unlocked

class_name WorldCard   # application 읽기 모델
extends RefCounted
var world_id: StringName
var display_name_key: String       # 미등록이면 ""(UI는 저장된 이름이 없으므로 일반 문구)
var description_key: String
var thumbnail_ref: String          # AssetLoaderPort.resolve 결과, 미등록이면 Core 기본 그림
var state: StringName              # &"locked" | &"open" | &"completed" | &"resting"
var stars_earned: int
var stars_total: int               # 미등록이면 저장 기록 기준
var unlock: UnlockStatus
```

---

## 6. 신뢰 수준과 Optional Scripts 실행 절차

관련 REQ: REQ-MOD-012·043·044·045·901·903, REQ-MODE-902, REQ-SAFE-801·901 · 정본: D-008 개정·D-030, DATA_MODEL §9.5, ARCHITECTURE §5.12·§11.2, ADR-0006

### 6.1 신뢰 수준별로 허용하는 것

| 항목 | builtin (`res://modules`, 게임과 함께 배포) | external (`user://modules`, **v1은 스캔하지 않음**) |
|---|---|---|
| JSON(manifest·world·stages·locales) | ✔ | ✔ |
| 이미지·모델·오디오 | ✔ (가져오기된 리소스) | 향후: 런타임 로더(`Image.load_from_file`, `GLTFDocument`, `AudioStreamOggVorbis.load_from_file`)로만 — `AssetLoaderPort` 확장 필요(§13) |
| 씬·리소스 | 텍스트·바이너리 모두(텍스트 권장), **스크립트도 실행 가능한 데이터도 없음** — §3.6.2a 허용 목록 안의 노드·리소스·트랙만. 텍스트 검사는 CI·디버그 부팅(B*), 바이너리는 CI(F), 진입 씬은 월드 진입 때 인스턴스화 전 재확인(R) | 텍스트만, 로드 전 텍스트 검사(스크립트 + 실행 가능한 데이터 규칙 §3.6.2 ② 전부) 통과분만(바이너리 거부). 진입 때 같은 재확인(R). 향후 정책 초안(§13.2 X-2)은 씬 의존을 Core 공개 리소스로 더 좁힌다 — v1 manifest 그대로 표현된다(§13.2.1). **v0.3의 "텍스트 검사 통과분만 로드" 정책은 스크립트만 보았으므로 E-12의 코드 실행 구멍이었다 — v0.4 규칙 전체를 통과해야 한다** |
| Optional Scripts | manifest `scripts`에 선언한 Script Hook만, S-1~S-9 | ✘ — `.gd`가 있으면 모듈 격리, 파일은 `load()`조차 안 함 |
| 부팅 어휘·텍스트 검사(`B*`) | 디버그 빌드에서만 | 항상 |
| CI 보증 | 있음(출시 전 FULL PASS 필수) | 없음 |
| 로케일 URL | 경고 | 오류 |
| 신뢰 결정 | 출처. manifest 선언은 출처보다 높을 수 없음 | 같음 |

### 6.2 HookHost가 무엇을 언제 부르나 (presentation/hook_host — ARCHITECTURE §5.12.4)

| 계기(Core 쪽) | 데이터 참조(world.json) | 훅 종류 | Core가 부르는 메서드 | 넘기는 것 | 실패·시간 초과 시 |
|---|---|---|---|---|---|
| 허브 씬이 트리에 붙고 Core가 마커에 플레이어·NPC·게시판을 붙인 직후(1회) | `hub.presentation_hook` | `hub_presentation` | `on_hub_entered(hub, progress)` | `HubFacade`, `HubProgressView` | 훅 끔, 연출 없이 허브 그대로 |
| 퍼즐에서 허브로 돌아왔고 진행이 바뀜 | 〃 | 〃 | `on_progress_changed(hub, progress)` | 〃 | 〃 |
| 허브를 떠나기 직전(1회) | 〃 | 〃 | `on_hub_exiting()` → Core가 파사드 무효화·예약 취소·참조 해제 | — | 무시하고 진행 |
| 월드 첫 진입(`progress.worlds[id].first_entered_at == null`) | `hub.intro_cutscene` | `cutscene` | `play(cutscene, context{trigger=world_intro})` | `CutsceneFacade`, `CutsceneContext` | 강제 종료(60 s)·건너뛰기 버튼은 언제나 |
| 미션 수락 직후 / 미션 완료 직후. **미션 시작 차례(v0.7.19 — Queen D-115 Q-EX-1, P6-EX N-EX-06)**: 수락(처음 받는 미션일 때만 컷신) → `intro_cutscene`(trigger `mission_intro`) → 끝나거나 건너뛰면 그 스테이지로 들어간다 — 허브가 미션 패널을 닫고 컷신을 튼다(UI_UX_SPEC WF-07). **미션 끝 차례(v0.7.20 — Queen D-116, P6-EX N-EX-08)**: 완료 대사 → `outro_cutscene`(trigger `mission_outro`) → (월드 완료 흐름이면) 완료 컷신. 미션 컷신이 끝나면 보코는 컷신 전 자리로 돌아온다(오프닝처럼 시작 지점이 아님) | `missions[].intro_cutscene` / `outro_cutscene` | `cutscene` | `play(...)`, 건너뛰면 `on_skipped()` | 〃 | 〃 |
| 월드 완료 조건을 처음 충족 | `completion.cutscene` | `cutscene` | `play(...)` | 〃 | 〃 |
| NPC 대사 한 줄을 보여 주기 직전 / 대화 끝 | `npcs[].dialogue_hook` | `npc_dialogue` | `on_line(dialogue, i, key)` / `on_dialogue_finished(dialogue)` | `DialogueFacade` | 기본 말풍선(대사 순서·내용은 데이터가 정함) |
| **퍼즐 모드 전체** | — | — | **아무것도 부르지 않는다**(S-8, REQ-MODE-902) | — | — |

- 생성 시점: 그 월드에 처음 필요할 때 `ModuleScriptLoader.instantiate()` → 성공한 훅 인스턴스는 그 월드에 있는 동안 재사용, 월드를 떠나면 `HookHost.release_all()`로 놓는다(스크립트 리소스는 `world:<id>` 범위 캐시, §11).
- 생성 실패(S-5·S-6·컴파일) → `HOOK_LOAD_FAILED` 보고 + 그 `script_id`를 이번 실행 동안 다시 시도하지 않음.

### 6.3 스크립트를 언제 로드하나 — "로드 = 코드 실행"(E-1~E-3)

| 시점 | 스크립트 로드 | 이유 |
|---|---|---|
| 부팅 | **하지 않는다**(텍스트·파일 목록 검사만) | 로드만 해도 `_static_init`이 돈다(E-3). 부팅 시간도 아낀다 |
| CLI·CI FULL | builtin만, S-1~S-4 통과 뒤 `ModuleProbePort.probe_hook_script(path, base_path)`(ARCHITECTURE §5.13) | S-5·S-6·컴파일을 출시 전에 확정 |
| 월드 진입 후 첫 필요 | builtin만, 부팅 검사 통과분만. **(v0.7.7)** 로더가 `load()` 전에 옆 `<path>.remap`을 본다(원본 트리 = 거부 `remapped` · 내보낸 빌드 = 내보내기 꼴 `x.gdc`만 — RA-01)·숨김 경로 거부(`bad_path`)·원문 정책(원문 있음 = S-4 · 내보낸 빌드 + 원문 없음 = CI 보증 · 그 밖 거부 — RA-03). 생성(`load()`·`new()`·멤버 초기화식)은 HookHost 계측 안(H-6·S-9 — RA-02) | 실제 사용 |
| external | **어느 시점에도 하지 않는다** | D-008 |

S-4 규칙이 `static`을 금지하므로(ARCHITECTURE §5.12.3) **검사를 통과한 스크립트는 `_static_init`을 가질 수 없다** → 로드 자체는 부작용이 없고, 코드는 Core가 훅 메서드를 부를 때만 돈다. E-1~E-3 실측이 이 규칙의 근거다.

### 6.4 샌드박스가 없다는 한계와 보완책

**한계(정직하게, ADR-0006 결정 7)**: GDScript에는 샌드박스가 없다. 로드된 스크립트는 원리상 엔진 API 전부를 부를 수 있고, 정적 검사(S-4)는 실수를 막지만 의도적인 우회를 완전히 막지 못한다. 또 GDScript 호출은 중간에 끊을 수 없다(선점 불가) — 오래 도는 훅 메서드는 그 프레임을 멈추게 한다. 그래서 **builtin 스크립트의 안전은 "출처(게임과 함께 배포) + 코드 리뷰"로 보장**하고, external 스크립트는 샌드박스(또는 동등한 격리)가 생기기 전까지 실행하지 않는다.

**보완책(겹겹이)**:

| # | 보완책 | 무엇을 막나 | 어디서 |
|---|---|---|---|
| H-1 | builtin만(S-1), 출처가 신뢰를 정함, 신뢰 상승 금지 | 사용자 콘텐츠의 코드 실행 | ModuleValidator, ModuleScriptLoader |
| H-2 | **리뷰 규칙**: `modules/*/scripts/**` 변경은 Core 담당자 1명 이상 승인 필수. 체크리스트: 파사드만 쓰는가·진행/판정에 영향 없는가·반복 상한·문자열 리소스 경로 없음 | 의도적 우회 | 저장소 리뷰 정책(Phase 4부터) |
| H-3 | 정적 검사(S-4) — ARCHITECTURE §5.12.3 목록 + **이 문서가 더하는 규칙**: ① 재귀 금지(자기 메서드 호출 그래프에 고리 없음 — 직접·간접) ② `for` 중첩 ≤ 2, `range()` 인수는 상수 ≤ 1,000 → 한 호출당 반복 상한 10⁶ ③ `str_to_var`·`bytes_to_var*`·`Object`·`ClassDB`·`Engine`·`JavaScriptBridge` 금지 ④ `_static_init`·`static` 금지(로드 부작용 0) ⑤ 문자열 리터럴에 `res://`·`user://` 금지 ⑥ **(v0.4, AR3-011) 허용 문법 부분집합 밖 금지** — 멤버 접근은 정적 타입이 파사드·값 타입인 수신자의 허용 메서드만, Object 메서드(`set_meta`·`emit_signal`·`notification`·`has_method`·`free` …)·람다·`$`/`%` 금지(정본 ARCHITECTURE §5.12.3 S4-G1~G5, 견본 MT-190) ⑦ **(v0.7.6 — P4-K N-K01~03)** 어휘 fail-closed — 삼중 따옴표·raw/접두 문자열·허용 밖 이스케이프·문자열 안 줄바꿈/줄 이음·외톨이 CR·제어 문자·ASCII 밖 이름·탭/공백 섞은 들여쓰기·`;`는 파일을 바로 거부(검사기와 엔진의 토큰화가 어긋나는 자리 = 숨긴 코드 — CI C0b 우회 E-K2 실측) · `range` 반복 횟수도 ≤ `max_range_constant` · 문자열 리터럴에 `uid://`도 금지 · 첨자는 값 타입 수신자만(객체 첨자 = get/set) · 선언 이름은 ASCII snake_case(상수는 UPPER_SNAKE)·GDScript 전역 함수·Object·엔진 가상 메서드 이름 금지. ⑧ **(v0.7.7 — R-α RA-02, Queen D-086)** 멤버 변수 초기화식 = **상수 식만**(리터럴 · `const` 이름 · 값 타입 생성자 · 그 연산 — 호출·메서드·`var` 참조 금지, `rule = member_init`): 초기화식은 `new()` 안에서 돈다(Core가 훅 메서드를 부르는 자리가 아님). 겹 방어로 HookHost가 생성(`instantiate`)도 H-6·S-9로 잰다. **알려진 한계(Queen 결정 Q-K2)**: 호출 사슬로 곱해지는 반복(함수마다 10⁶ × 호출)은 정적 상한이 없다 — H-6(500 ms)에 기댄다, R-α 재검토. **알려진 한계(v0.7.7 — R-α RA-05, Queen D-086 = Q-K2와 같은 결정: builtin 신뢰 범위)**: 반복 안 **자기 대입으로 크기가 지수로 느는 꼴**(`_s += _s` · `_a += _a` · `x = x + x` · `_s = _s.format([_s])` — 60회면 약 2⁶¹ 바이트)은 S-4를 통과하고, 반복 상한(10⁶)은 메모리를 막지 못한다 → 메모리 고갈로 프로세스가 끝날 수 있다(H-6은 호출이 돌아온 뒤에만 잰다). 호출 사슬 곱(위)보다 센 별도 꼴이다. builtin 리뷰 H-2 체크리스트 "반복 안 자기 대입 덧셈 없음"으로 막고, external 스크립트는 실행하지 않는다(D-008) | 실수, 무한 반복, 스택 넘침, 로드 시 실행, Object 메서드 우회 | `ScriptSourceScanner`(domain) — 부팅 `B*`·CLI·계층 검사 공통 |
| H-4 | 파사드만 전달, Node·AppServices·도메인 객체를 넘기지 않음(S-8). 파사드는 키만 받고 값만 돌려준다 | 판정·진행·저장·파일 접근 | ARCHITECTURE §5.12.2 |
| H-5 | **파사드 사용량 상한**(AP-5 반영됨 — ARCHITECTURE §5.12): `schedule()` 대기 32개·최소 간격 0.05 s, `spawn_effect` 동시 16개, `show_bubble` 대기열 8개, 남의 Callable 거부 → `HOOK_FACADE_REJECTED` | 자원 고갈·화면 도배 | `presentation/hook_host/*Impl` |
| H-6 | 훅 호출마다 `ClockPort`로 걸린 시간을 잰다: 50 ms 초과는 경고 로그, **500 ms 초과면 그 훅을 끈다**(이미 멈춘 프레임은 되돌릴 수 없지만 다음부터 반복되지 않게). Logger 오류 수 증가 → 끔(S-9). 컷신 60 s 제한·건너뛰기 상시. **(v0.7.7)** 훅 생성(로더 `instantiate` — `load()`·`new()`·멤버 초기화식)도 같은 계측(RA-02), 시간은 트리 일시정지 동안을 뺀다(R28) | 느린·고장 난 연출이 계속 방해 | HookHost |
| H-7 | 퍼즐 모드에서 어떤 훅도 부르지 않음 | 퍼즐 공정성(별점·해답 검증) | HookHost·GameManager |
| H-8 | 계층 검사: `module_scripts` 계층은 `module_hooks`만 참조(ARCHITECTURE §2.4 R-9) | Core 내부 클래스 직접 사용 | `layer_check.gd` |

**규칙 파일 위치 (AP-1 반영됨 — ARCHITECTURE v0.3 §5.12.3·§10.1, DATA_MODEL §1.1 `boko.module_script_rules`)**: 허용 식별자 목록은 **`core/data/modules/module_script_rules.json`**(Core 데이터, 내보내기 포함)에 둔다. `tools/**`는 내보내기에서 제외되므로(ARCHITECTURE §10.2) 부팅 검증(`B*`)·런타임 `ModuleScriptLoader`·계층 검사·CLI가 **같은 파일**을 읽으려면 Core 데이터여야 한다. 형식 요지(규칙 내용의 정본은 이 절과 ARCHITECTURE §5.12.3):

```json
{
  "format": "boko.module_script_rules",
  "schema_version": 1,
  "hook_bases": {
    "hub_presentation": "res://presentation/module_hooks/hooks/hub_presentation_hook.gd",
    "cutscene": "res://presentation/module_hooks/hooks/cutscene_hook.gd",
    "npc_dialogue": "res://presentation/module_hooks/hooks/npc_dialogue_hook.gd"
  },
  "allowed_identifiers": ["HubPresentationHook", "CutsceneHook", "NpcDialogueHook", "HubFacade", "CutsceneFacade",
                          "DialogueFacade", "HubProgressView", "CutsceneContext", "int", "float", "bool", "String",
                          "StringName", "Vector2", "Vector3", "Color", "Array", "Dictionary", "PackedStringArray",
                          "sin", "cos", "lerp", "clamp", "min", "max", "abs", "floor", "ceil", "round", "str", "len",
                          "range", "randf_range", "randi_range"],
  "forbidden_keywords": ["while", "await", "signal", "static", "class_name", "@tool", "preload", "load"],
  "limits": { "max_for_nesting": 2, "max_range_constant": 1000, "allow_recursion": false },
  "scene_rules": {
    "allowed_node_types": ["Node3D", "MeshInstance3D", "MultiMeshInstance3D", "Marker3D", "StaticBody3D", "CollisionShape3D",
                           "Path3D", "PathFollow3D", "Sprite3D", "Decal", "GPUParticles3D", "CPUParticles3D",
                           "OmniLight3D", "SpotLight3D", "AudioStreamPlayer3D", "AnimationPlayer", "Skeleton3D", "BoneAttachment3D"],
    "allowed_resource_types": ["ArrayMesh", "BoxMesh", "SphereMesh", "CylinderMesh", "PlaneMesh", "PrismMesh", "CapsuleMesh",
                               "TorusMesh", "StandardMaterial3D", "ORMMaterial3D", "Texture2D", "CompressedTexture2D", "ImageTexture",
                               "Curve3D", "Curve", "Gradient", "GradientTexture1D", "BoxShape3D", "SphereShape3D",
                               "CapsuleShape3D", "CylinderShape3D", "ConvexPolygonShape3D", "ConcavePolygonShape3D",
                               "ParticleProcessMaterial", "MultiMesh", "Animation", "AnimationLibrary", "Skin",
                               "AudioStreamOggVorbis", "AudioStreamWAV", "AudioStreamMP3"],
    "external_only_resource_types": ["PackedScene"],
    "allowed_track_types": ["value", "bezier", "position_3d", "rotation_3d", "scale_3d", "blend_shape", "audio", "animation"],
    "allowed_track_properties": ["visible", "position", "rotation", "rotation_degrees", "scale", "transform", "quaternion",
                                 "transparency", "modulate", "light_energy", "light_color", "emitting", "frame",
                                 "albedo_color", "emission_energy_multiplier"],
    "forbidden_properties": ["advance_expression", "advance_expression_base_node", "expression"],
    "allowed_sections": ["gd_scene", "gd_resource", "ext_resource", "sub_resource", "node", "editable", "resource"],
    "allowed_node_header_keys": ["name", "type", "parent", "instance", "index", "unique_id"],
    "animation_player": { "allow_as_scene_root": false, "allow_root_node_override": false }
  }
}
```

`scene_rules`의 뜻·이유는 §3.6.2a 표가 정본이고 이 JSON은 그 표를 그대로 옮긴다(Phase 4 구현 때 이 JSON을 만들고, MT-186의 통과 견본이 표의 허용 항목을 하나씩 모두 쓰므로 표·JSON 어긋남은 오탐으로 드러난다). **(v0.7.6 — P4-K, Queen 결정)** `scene_rules`가 있으면 9개 키가 모두 있어야 한다(`ModuleScriptRules.from_dict` 꼴 검사 — 틀리면 `script_rules_bad_value`). 같은 값이 `tools/ci/pre_import_check.py` 내장 기본값과 `ModuleScriptRules.CANONICAL`에도 있고 세 사본이 같은지 시험한다 — 규칙을 못 읽었거나(조립 루트의 빈 값 객체) 규칙 없이 만든 검증기면 스캐너·프로브는 **정본 기본값**으로 검사한다(빈 규칙 = 모두 거부가 아니다). `Texture2D`는 §3.6.2a 표("`Texture2D` 계열")대로 넣었다 — 편집기가 그림 `ext_resource`를 `type="Texture2D"`로 쓴다. 파일 이름이 `module_script_rules`인 채로 씬 규칙을 같은 파일에 둔 까닭: 부팅·런타임·CI·계층 검사가 이미 이 파일 하나를 읽으므로 새 문서 종류를 늘리지 않는다(`schema_version` 1 유지 — 선택 키 추가, DATA_MODEL §12.5 M-1과 같은 원칙).

---

## 7. 다국어 — 모듈 `locales/`

관련 REQ: REQ-L10N-001·002·004·005·901·902, REQ-MOD-028·029·035 · 정본: D-012, DATA_MODEL §3, ARCHITECTURE §5.7, ADR-0008 · 결정 기록: ADR-0017

### 7.1 로딩

1. **검증 때 이미 읽는다**: G1·G9가 `locales/<locale>.json`을 파싱·검증해 `ModuleRecord.catalogs`에 담는다(파일을 두 번 읽지 않음).
2. **등록 순서**: Core 카탈로그(`localization/<locale>/*.json`, 부팅 앞 단계) → 모듈 카탈로그를 등록 순서(`load_order`)대로. 격리된 모듈은 등록하지 않는다(I-4).
3. `LocalizationManager.register_module_catalogs(record)` → 로케일마다 `TranslationPort.add_catalog(module_id, locale, messages)` → `GodotTranslationAdapter`가 **(source_id, locale)마다 `Translation` 객체 하나**를 만들어 TranslationServer **메인 도메인**에 넣고 참조를 쥔다. `remove_catalogs(module_id)`는 그 객체들만 `remove_translation()`한다(E-6 실측).
4. v1은 등록된 모든 모듈 카탈로그를 **부팅 때 전부** 넣는다 — 월드맵이 모든 섬 이름이 필요하고, 언어 전환이 즉시여야 하며(REQ-L10N-005), 크기가 작다(추정: 월드당 로케일 하나 40~90 KB, 4개 월드 × 2 로케일 ≈ 0.3~0.7 MB 텍스트).
5. 언어 전환: `TranslationServer.set_locale()` + `locale_changed` 이벤트 → 자동 번역 Control이 갱신. 다시 읽을 것이 없다.

### 7.2 키 네임스페이스 충돌 방지 (네 겹)

| 겹 | 방법 | 막는 것 |
|---|---|---|
| 1 | 검증기: 모듈 카탈로그의 모든 키가 `<module_id>.`로 시작(`LOC_FOREIGN_KEY`), `namespace == module_id`(`LOC_NAMESPACE_MISMATCH`), 키 정규식(`LOC_BAD_KEY`) | Core·다른 모듈 문구 덮어쓰기 |
| 2 | `module_id` 전역 유일(`ID_DUPLICATE_MODULE`) + 예약어(`core`, `boko`, `test`, `tests`, `user`, `builtin`, `system`, `dev`, `studio`, DATA_MODEL §2.1) | 두 모듈이 같은 네임스페이스를 가짐 |
| 3 | 등록 순서 Core 먼저 — 실측상 같은 로케일·같은 키는 먼저 넣은 Translation이 이긴다(E-6) | 1·2를 빠져나간 덮어쓰기(방어 심화. 엔진 동작에 기대는 것이므로 1차 방어로 쓰지 않음) |
| 4 | `GodotTranslationAdapter.add_catalog()`가 `<source_id>.` 접두가 아닌 키를 버리고 오류 로그(디버그 빌드는 assert) | 검증기를 거치지 않은 경로(테스트·도구) |

모듈 데이터는 `core.*` 키를 **참조**할 수 있다(예: `core.var.fuel`) — 정의만 못 한다. 참조한 Core 키의 존재는 검증기가 Core 카탈로그 색인으로 확인한다(§3.8).

### 7.3 결정 — 모듈 번역을 별도 TranslationDomain에 둘까 (DATA_MODEL U-DM-16 / ARCHITECTURE U-AR-12)

| 기준 | A. 메인 도메인 + 출처별 `Translation` 객체 | B. 모듈마다 `TranslationDomain` |
|---|---|---|
| 모듈 단위로 내리기 | ✔ `remove_translation()`(E-6 실측) | ✔ `remove_domain()`(A1 실측) |
| 키 충돌 격리 | 접두 규칙 + 검증기로 보장(§7.2) | 도메인이 분리해 줌 |
| UI 연결 | 그대로 — Control 자동 번역이 메인 도메인을 본다 | 모듈 문장을 보여 주는 **모든 노드**에 `translation_domain` 지정 필요. 월드 카드(모듈 이름 + Core "잠김" 라벨)·미션 패널(모듈 제목 + Core 버튼)·코딩 화면(Core 블록 + 모듈 힌트)처럼 **한 화면·한 문장 안에 Core와 모듈 문장이 섞인다** → 노드마다 도메인을 골라야 하고 틀리기 쉽다. A1이 UI 연결을 실측하지 않았다 |
| 대체 로케일 | 엔진 fallback 하나(`internationalization/locale/fallback`) | 도메인별 동작 미실측 |
| 테스트 | `FakeTranslation` 하나로 충분 | 도메인 배선까지 가짜가 필요 |

**결정: A.** 키가 이미 `module_id` 접두로 전역 유일하므로 B가 주는 추가 격리가 거의 없고, B는 presentation 전체에 도메인 지정 책임을 퍼뜨린다. `TranslationPort.add_catalog(source_id, …)`/`remove_catalogs(source_id)` 시그니처는 어느 쪽이든 수용하므로, 다음 경우에 B로 재검토한다: ① 카탈로그가 커져 월드별로 메모리에서 내려야 할 때(PERFORMANCE_PLAN 측정), ② external 모듈에 접두 규칙 이상의 격리가 필요할 때.

### 7.4 대체 순서 메모

DATA_MODEL §3.1의 대체 순서는 "현재 → `en` → `ko` → 키"지만 TranslationServer의 자동 번역은 fallback 로케일 하나(기본 `en`)만 쓴다. builtin은 `ko`·`en` 완전성을 검증기가 보장하므로(§3.8) 실제 차이는 세 번째 로케일(예: 모듈이 `ja`를 추가로 지원)에서만 생기고, 그때도 `en`으로 간다. `GodotTranslationAdapter.translate()`(자리표시자 문장용)는 전체 순서를 구현할 수 있다. 설정의 언어 목록은 **Core 지원 로케일(`ko`, `en`)만** 보여 준다 — v1 모듈은 UI 언어를 늘릴 수 없다.

---

## 8. 월드별 독립 실행 및 콘텐츠 검증 (원문 §6 끝)

관련 REQ: REQ-MOD-014·015·016, REQ-PROC-153 · 해석: PRD I-05 기본안 (1) 개발용 단독 실행 + (2) 다른 월드 없이 동작

> **해석 — 원문 §6 끝 「월드별 독립 실행 및 콘텐츠 검증이 가능해야 한다」를 이렇게 충족한다**(Queen QD-10, R2-017):
> - **독립 실행** = ① **개발용 런처**(§8.1): 디버그 빌드에서 실행 인수로 월드 모듈 하나만 발견·등록해 바로 그 월드(허브·스테이지)를 플레이한다. 실제 부팅과 같은 코드 경로이고 다른 모듈 디렉터리는 읽지도 않는다. ② **다른 월드 없이 동작함의 자동 증명**: 같은 필터로 4개 월드를 하나씩 부팅하는 모듈 테스트 MT-006과, 하나씩 뺀 구성의 MT-007(REQ-MOD-014·015, REQ-PROC-153).
> - **콘텐츠 검증** = ③ **모듈 단독 검증 CLI**(§8.2·§9): `validate_modules.gd --module <dir>` — 게임 밖에서 headless로, 릴리스 여부와 무관하게 그 월드 하나의 검증 보고서를 만든다(REQ-MOD-016).
> - **하지 않는 것**: 릴리스 빌드(아이·보호자가 쓰는 제품)에서 월드 하나만 골라 시작하는 별도 기능·월드별 실행 파일(PRD I-05 해석 (3)). 제품에서 월드를 고르는 길은 월드맵(잠금 해제 규칙대로)뿐이다. 이유: 아이용 제품에 숨은 개발 기능·잠금 우회(`--unlock-all`)를 두지 않는다(ADR-0017).
> - 이것은 원문 문장의 **해석**이다(원문이 제품 기능으로도 읽힐 수 있다). 그래서 **PRD §6.2 변경 표의 "확인 권장" 항목**으로 사용자에게 묻는다(PRD는 수정자 F7 담당 — 이 문서는 표를 고치지 않는다). 사용자가 제품 기능을 원하면 §8.1의 인수 처리를 릴리스에서 `--only-module`만 허용하는 쪽으로 넓히는 것이 가장 작은 변경이다(Core 구조 변경 없음 — `AppConfig.module_filter` 그대로).

### 8.1 모듈 하나만 켜고 실행하는 개발용 런처

```bash
# 사람이 쓰는 실행(창 모드). "--" 뒤가 BoKo 인수(PlatformPort.get_user_args)
godot --path . -- --only-module=sky_garden
godot --path . -- --only-module=sky_garden --start=stage:sky_garden.s02 --unlock-all
godot --path . -- --module-root=res://tests/fixtures/modules/valid --only-module=alpha_world
# 감싸기: tools/development/run_world.sh <module_id> [stage_id]   (+ run_world.ps1)
```

인수 → `AppConfig` 필드 대응(필드 이름·타입·기본값의 정본은 ARCHITECTURE v0.3 §4.2 `AppConfig` — AP-6 반영됨. 이 표는 인수 문법만 정한다):

| 인수 | `AppConfig` 필드(ARCHITECTURE §4.2) | 뜻 | 기본 |
|---|---|---|---|
| `--only-module=<id>[,<id>…]` | `module_filter: PackedStringArray` | 그 디렉터리만 **발견**한다 — 나머지 모듈 디렉터리는 읽지도 않는다(숨은 결합이 있으면 바로 드러남). 필수 의존은 자동 포함하고 시작 로그에 적는다 | `[]`(전부) |
| `--no-deps` | `include_filter_dependencies = false` | 의존 자동 포함 끔(의존 누락 시 `DEP_MISSING` 확인용) | `true`(포함) |
| `--start=world_map\|hub\|stage:<stage_id>` | `start_route: StringName`(`&"world_map"`·`&"hub"`·`&"stage:<stage_id>"`) | 메인 메뉴를 건너뛰고 바로 그 화면으로 | `&""`(평소처럼 메인 메뉴부터) |
| `--dev-save` | `dev_save = true` → `save_root = "user://dev/"` | 개발 저장에 따로 쓴다 — 아이의 진짜 진행 기록(`user://saves/`)을 건드리지 않는다 | `--only-module`이 있으면 켜짐, 없으면 꺼짐 |
| `--unlock-all` | `dev_unlock_all = true` | 잠금 해제 조건 무시(개발 저장에서만 — `dev_save`가 꺼져 있으면 무시하고 경고 로그) | 꺼짐 |
| `--module-root=<dir>` | `module_roots: PackedStringArray` | 소스 루트 바꾸기(고정 견본 세트로 실행) | `["res://modules"]` |

- 메모리에만 저장하는 실행(`InMemorySaveStorage`)은 런처 인수가 아니라 테스트 조립(`AppConfig.profile = &"test"`, ARCHITECTURE §4.5)이 맡는다.
- **디버그 빌드에서만** 동작한다(`PlatformPort.is_debug_build()`). 릴리스 빌드는 이 인수들을 무시하고 경고 로그만 남긴다(ARCHITECTURE §4.2 `dev_unlock_all` 주석과 같음) — 아이용 제품에 숨은 개발 기능을 두지 않는다. 해석·사용자 확인 권장 여부는 이 절 머리 상자.
- 배선: `App`이 `PlatformPort.get_user_args()`(명령줄 `--` 뒤)를 `AppConfig`로 옮기고, Composition Root가 `ModuleServiceOptions`(`module_filter`·`include_filter_dependencies`를 그대로 넘김)·`SaveStoragePort` 구현을 고른다. 코드 경로는 실제 부팅과 같다(D-029).
- 씬 단독 실행(F6)은 ARCHITECTURE §4.3의 `App.dev_services()`를 그대로 쓴다.
- headless 연기 확인(제안, TEST_PLAN이 채택 여부 결정): `godot --headless --path . -- --only-module=<id> --start=hub --smoke` → 부팅·등록·허브 로드·마커 확인·허브 해제까지 하고 `WORLD_SMOKE RESULT: PASS|FAIL module=<id>` 표식 줄 출력 후 종료. 외부 타임아웃 필수.

### 8.2 모듈 하나만 검증하는 CLI

```bash
tools/ci/check_modules.sh --module res://modules/sky_garden          # FULL, 단독 모드(§9)
tools/ci/check_modules.sh --module res://modules/sky_garden --no-solve   # 빠른 확인
```

단독 모드는 다른 모듈을 읽지 않으므로(잠금 해제 대상 모듈이 없다는 경고 `REF_UNLOCK_TARGET_MISSING`은 경고로 남음) **그 월드만의 콘텐츠 검증 보고서**가 된다(REQ-MOD-016). 출시 세트 전체 확인은 `--all`(세트 모드).

### 8.3 독립성 판정 (REQ-MOD-014·015, REQ-PROC-153)

| 확인 | 방법 | 테스트 |
|---|---|---|
| 한 모듈만으로 부팅·플레이 | `--only-module=<id>`로 4개 월드 각각 부팅 → 그 월드만 등록, 오류 0 | MT-006 |
| 하나를 빼도 나머지 그대로 | 4개 중 하나씩 뺀 4가지 소스 구성으로 `discover_all()` → 남은 모듈들의 보고 항목이 전체 구성 때와 **같다**(`load_order` 제외) — 허용 차이는 **뺀 모듈을 가리키는 `REF_UNLOCK_TARGET_MISSING` 경고뿐**(다음 월드 해금이 앞 월드 스테이지를 가리키는 사슬 — 상태 `loaded` 그대로, v0.7.10 Queen D-095 E-1) | MT-007 |
| 콘텐츠 추가 시 기존 영향 없음 | 리허설 모듈을 넣기 전후 기존 4개 모듈 보고·테스트 결과 동일 | §10.3 G-3(게이트 실행의 리허설 단계) · MT-170(그 비교기의 시험 — v0.7.10 E-6) |

---

## 9. 모듈 검증 CLI — `tools/module_validator/`

관련 REQ: REQ-MOD-016·047·048, REQ-TEST-024·901, REQ-PROC-151·152 · 판정 방식: ADR-0002(V1~V7)와 같은 "종료 코드만 믿지 않는" 판정

### 9.1 구성

| 파일 | 역할 |
|---|---|
| `tools/module_validator/validate_modules.gd` | `extends SceneTree` 진입 스크립트. 인수 해석 → `CoreDataLoader`로 블록·메커닉·자산 키·Core 카탈로그 색인 → **게임과 같은** `ModuleValidator`·`DependencyResolver`·`StageSolutionChecker` 조립 → 보고 출력 → `quit(code)` |
| `tools/module_validator/raw_dir_module_source.gd` | `ModuleSourcePort` 구현(FileAccess 기반, `--source raw`) — `.gdignore` 폴더·`docs/module-system/examples/`처럼 가져오기 되지 않은 트리를 읽는다(자산 존재는 파일 존재로 대신) |
| `tools/ci/check_modules.sh` / `.ps1` | 외부 타임아웃 + 표식 줄·보고서 판정(§9.5) |

- 게임 클래스(`class_name`)를 쓰므로 **`--import` 뒤에만** 돈다(A1 G-5) — CI는 언제나 `--import` 먼저. 계층 규칙상 tools는 presentation을 참조하지 않는다(스크립트 상속 검사는 경로 비교, §5.2).
- 한 번에 검증기 하나: 모든 Godot 호출은 외부 타임아웃 안에서, `-d`(디버거) 없이.

### 9.2 명령 형식

```text
godot --headless --path . --script res://tools/module_validator/validate_modules.gd -- [옵션]

  --all                          (기본) --root 아래 모든 모듈 + 세트 검사(set_mode)
  --module <dir>                 모듈 하나(여러 번 가능) — 단독 검증(REQ-MOD-016)
  --root <dir>                   기본 res://modules
  --source res|raw               res = ResourceLoader 기반(가져오기된 프로젝트, 기본) / raw = FileAccess 기반
  --trust builtin|external       출처 신뢰(기본: res://modules → builtin, 그 밖 루트 → external)
  --profile full|boot            기본 full. boot = 게임 부팅과 똑같은 검사(패리티 확인, MT-162)
  --no-solve                     F3(기준 해답 실행) 생략
  --strict-lexical always|auto|never    기본 always (§3.5.4)
  --core-version X.Y.Z           Core 버전 가정(기본 CoreInfo.CORE_VERSION) — 호환성 리허설
  --format text|json             표준 출력 형식(기본 text)
  --out <file>                   보고서 파일(boko.module_report + validator 머리). CI는 항상 지정
  --warnings-as-errors           경고도 실패(릴리스 게이트 선택)
  --baseline <report.json>       이전 출시 보고서와 비교해 사라진 stage_id·바뀐 stage_list 순서를 경고(SV-5)
  --list-codes                   §3.4 코드 표를 출력하고 종료
  --export-schema <dir>          (v0.7.10 — P5, MT-165) manifest·world·stage·locale JSON Schema(draft 2020-12) 4파일을 <dir>에 쓰고 종료(§13.1 — 생성물).
                                 검증을 하지 않고 Core 데이터도 읽지 않는다. 표식 줄 = PASS(modules=0 … checks=0), 쓰기 실패 = ERROR reason=schema_write_failed(종료 3)
```

예: `godot --headless --path . --script res://tools/module_validator/validate_modules.gd -- --module res://modules/sky_garden --out build/reports/sky_garden.json`

### 9.3 출력

사람용(`text`):

```text
BoKo module validator (Core 0.1.0, profile=full, mode=set, root=res://modules, strict_lexical=always)
[adventure_island] loaded       builtin 1.0.0   errors=0 warnings=0  stages_solved=10
[sky_garden]       loaded       builtin 0.1.0   errors=0 warnings=1  stages_solved=2
  W  FILE_ORPHAN_STAGE          stages/s03.json                              stages/s03.json is not listed in stage_list
[broken_world]     quarantined  builtin ?       errors=2 warnings=0  stages_solved=0
  E  JSON_DUPLICATE_KEY         manifest.json:7  $.module_version            duplicate key "module_version" (first at line 4)
  E  VERSION_BAD_SEMVER         manifest.json:5  $.minimum_core_version      "0.1" is not MAJOR.MINOR.PATCH
MODULE_VALIDATOR RESULT: FAIL modules=3 loaded=2 quarantined=1 disabled=0 errors=2 warnings=1 stages_solved=12 checks=157
```

기계용(`json` 또는 `--out`): `boko.module_report` v1 그대로(DATA_MODEL v0.3 §13 — 머리 `core_version`·`generated_at`·`profile`·`mode`·`sources[]` + CLI 전용 `validator: { "name": "boko.module_validator", "version": <Core 버전> }`). 실행 통계(`checks`·`stages_solved`, 사람용 머리 줄의 `strict_lexical`·`root`)는 보고서 필드가 아니라 **표식 줄과 사람용 출력**에만 쓴다 — 판정 M5·M6은 보고서의 `modules`·`issues`와 표식 줄을 맞대어 본다(§9.5). `--format json`이고 `--out`이 없으면 JSON을 표준 출력에 쓰고 **그 다음 줄에** 표식 줄을 쓴다.

**표식 줄**(언제나 표준 출력의 마지막 줄, 정확히 1회): `MODULE_VALIDATOR RESULT: PASS|FAIL modules=<n> loaded=<a> quarantined=<q> disabled=<d> errors=<e> warnings=<w> stages_solved=<s> checks=<c>`. 내부 오류면 `MODULE_VALIDATOR RESULT: ERROR reason=<code>`.

### 9.4 종료 코드 (보조 신호)

| 코드 | 뜻 |
|---|---|
| 0 | PASS — 오류 0(그리고 `--warnings-as-errors`면 경고 0) |
| 1 | FAIL — 모듈 오류 1개 이상 |
| 2 | 사용법 오류(알 수 없는 옵션, 없는 루트) |
| 3 | 내부 오류 — Core 데이터를 못 읽음, 검증기 자신의 Logger 오류(`CORE_VALIDATOR_FAULT` 포함) |

### 9.5 판정 — `tools/ci/check_modules.sh` (M1~M7, ADR-0002 V1~V7과 같은 방식)

| # | 검사 | 잡는 함정 |
|---|---|---|
| M1 | 외부 타임아웃(기본 300 s, `--no-solve`는 120 s) 안에 끝남 | 진입 함수 런타임 오류로 끝나지 않음(A1) |
| M2 | 종료 코드 0 | 일반 실패 |
| M3 | 표준 출력 마지막 줄이 `MODULE_VALIDATOR RESULT: PASS …`이고 그 줄이 정확히 1개 | 실패했는데 exit 0(A1: 파싱 오류·push_error도 exit 0) |
| M4 | `--out` 보고서가 **이번 실행이 만든 것**(시작 시각 뒤 수정)이고 `boko.module_report` v1로 파싱됨 | 옛 보고서를 읽는 것, 쓰다 멈춘 것 |
| M5 | 보고서의 `modules` 수 = 루트의 디렉터리 수(조용히 건너뛴 모듈 없음), 보고서 오류 수 = 표식 줄 `errors` = 0 | 일부만 검사하고 PASS |
| M6 | 표식 줄 `checks` ≥ 코드 표 개수(157), FULL이면 `stages_solved` = 모든 `stage_list` 길이의 합 | 아무것도 안 하고 PASS, 풀이 검사를 건너뜀 |
| M7 | 로그에 `Parse Error:`·`Failed to load script`·`SCRIPT ERROR`가 없음 | 검증기 자체 로드 실패 |

**CI 연결**(ARCHITECTURE §2.4 순서에 그대로): `godot --version` → **`tools/ci/pre_import_check.py`**(v0.4, 엔진 밖 python `-I` — `modules/**`의 `.import` 두 키·`.gd` 위치(R-9)·`@tool`·`static`·씬 텍스트 규칙 §3.6.2 ② · **(v0.7.7 — RA-01·RA-09)** 이 검사가 읽은 글과 엔진이 로드하는 글이 달라질 수 있는 파일: `*.remap`(대소문자 무관) = `REMAP_FILE` · 숨김 이름(파일·폴더 — `.gdignore` 포함, 예외 `modules/.gitkeep`와 v0.7.9 기록 **정확히 `.DS_Store`인 파일** 하나 — Queen Q-FS1, 2.1절 이름 규칙과 같은 상수 `ModuleRemapRules.IGNORED_OS_FILE`) = `HIDDEN_FILE` · 심볼릭 링크(파일·폴더 — os.walk가 링크 폴더를 따라가지 않아 그 안 `static`을 못 보던 우회, 실측) = `SYMLINK`. 표식 `PRE_IMPORT_CHECK RESULT: PASS|FAIL violations=<n> files=<m>`, **FAIL이면 `--import`를 하지 않고 중단** — 가져오기 때 도는 코드보다 검사가 먼저, AR3-010) → `--import` → `check_scripts.gd` → `layer_check.gd` → **`check_modules.sh --all --profile full --out build/reports/module_report.json`** → GdUnit4(`tests/module/**` 포함) → V1~V7 판정. Phase 5부터 **리허설 작업**(§10.3 G-3)을 추가한다.

| 품질 게이트 | 이 도구로 판정하는 것 |
|---|---|
| P4 「처음부터 끝까지 플레이 가능」 전제(REQ-PROC-141) | `adventure_island` FULL PASS(모든 기준 해답 성공) |
| P5 「4개 월드 정상 등록」(REQ-PROC-151) | `--all` PASS + loaded 4 |
| P5 「모듈 검증 기능 정상」(REQ-PROC-152) | 모듈 테스트 MT 전체 PASS(§12) — 검증 7항목마다 오류 견본 존재 |
| P8 릴리스 | 내보내기 직전 같은 소스 트리로 `--all --profile full` PASS(§3.5.4 남는 위험 대책) |

---

## 10. 새 월드 추가 절차 (원문 §7 7단계) — 5번째 월드 `sky_garden` 따라 하기

관련 REQ: REQ-MOD-001·013·017~023·047, REQ-ARCH-001·009·010, REQ-PROC-154 · 예제 파일: `docs/module-system/examples/sky_garden/`(대조 결과 §13.3)

가상의 5번째 월드 **하늘 정원(`sky_garden`)** — 정원사 NPC 포피(`npc_poppy`)가 씨앗(보석)과 소포 배달을 부탁하는 순차 실행 복습 월드. 기존 메커닉(`gem`, `package`, `npc`, 타일 `ground`·`water`·`goal`)과 L1 블록만 쓴다.

### 10.1 7단계

| 원문 단계 | 할 일(파일·명령) | 확인 |
|---|---|---|
| 0 준비 | 저장소에서 `godot --headless --path . --import` 한 번 | `class_name` 해석(A1 G-5) |
| 1 새로운 World Module 디렉터리 생성 | `cp -R docs/module-system/examples/sky_garden modules/sky_garden` (예제를 템플릿으로) — 또는 `mkdir -p modules/sky_garden/{stages,scenes,assets/ui,locales}` | 이름이 `^[a-z][a-z0-9_]{2,31}$`·예약어 아님·기존 모듈과 겹치지 않음(`ID_BAD_MODULE_ID`·`ID_DUPLICATE_MODULE`) |
| 1-b (v0.5, AR3-101) **복사로 시작했다면 uid 끊기** | 다른 모듈 폴더를 복사해 시작했으면(예제 `sky_garden`은 uid가 없어 해당 없음) 복사본에서 `*.uid` 파일·`.import`의 `uid=` 줄·`.tscn`/`.tres`의 `uid="…"`(머리와 `[ext_resource]` 모두)를 지우고 경로 `res://modules/<원본>/` → `res://modules/sky_garden/`을 바꾼 뒤 `--import` — 한 번에: `python3 -I tools/development/strip_module_uids.py modules/sky_garden --rename-from <원본 id>`(지운 개수·바꾼 경로 수를 출력, 원본 폴더는 건드리지 않음). **이 단계를 빼면** 복사본 씬의 uid가 원본 모듈 파일을 가리키고(Godot는 uid를 path보다 우선 — E-14), 가져오기 뒤에는 겹친 uid를 스캔 순서상 뒤 경로가 가져가 **한쪽 모듈이 다른 쪽 파일을 가리킨다** — 원본이 복사본을 가리킬 수도 있다(E-15·V1-E3, v0.6 정정). **(v0.6, AR3-203) Core 자산을 모듈로 복사해 왔을 때도** 같은 uid 끊기를 한다(`res://assets/**` 등의 `.tscn`·`.tres`·`.glb`와 그 `.import`·`*.uid` — 같은 스크립트를 그 파일들에 돌린다). 안 하면 머리 uid가 겹쳐 **Core 씬의 참조가 모듈 파일로 넘어간다**(V1-E4: Core `presentation/main.tscn`의 `[ext_resource uid="U" path="res://assets/tree.tscn"]`이 모듈의 `tree.tscn`을 인스턴스). 모듈 자신의 의존은 깨끗하므로 모듈 검증기(§3.6.2 B ①·F·R)는 이 경우를 **볼 수 없고**, CI 계층 검사만 잡는다(ARCHITECTURE §2.4 알고리즘 2 `uid-duplicate` + 알고리즘 4 Core 씬의 `uid-mismatch`·presentation → modules — TEST_PLAN LC-T32) | `--import` 로그에 `UID duplicate detected` 0(**v0.7.7 — N-M16**: 이미 가져온 사본이면 끊은 뒤 **첫** `--import`는 가져온 자산의 옛 uid로 겹침 경고를 한 번 더 낸다 — 한 번 더 가져온 뒤 0), `check_modules.sh --all`에서 `SECURITY_SCENE_UID_MISMATCH` 0(두 모듈 모두), `layer_check` R-1 `uid-duplicate`·`uid-mismatch` 0(ARCHITECTURE §2.4 — Core 자산을 복사해 온 경우는 이 계층 검사가 유일한 확인) |
| 2 manifest.json 작성 | `modules/sky_garden/manifest.json` — `module_id`=디렉터리, `module_version` `0.1.0`, `minimum_core_version` = 쓰는 기능이 모두 있는 가장 낮은 Core(`VERSION_FEATURE_TOO_NEW`가 알려 줌), `stage_list`, `supported_locales: ["ko","en"]`, `dependencies: []`, `thumbnail`, `entry_scene` (DATA_MODEL §9.2) | G1~G3 오류 0 |
| 3 월드 메타데이터 등록 | `world.json` — `world_id`, `map.order: 5`, `unlock`(예: `world_completed: adventure_island`), `theme`, `hub` 마커 이름, `npcs`, `missions`, `learning_objectives` (DATA_MODEL §8) | G6 오류 0 |
| 4 스테이지 정의 추가 | `stages/s01.json`, `stages/s02.json` — 보드·엔티티(메커닉 ID만)·목표·팔레트·`par`·힌트 1~3·**3별 기준 해답 1개 이상** (DATA_MODEL §7) | G7·F3 오류 0 |
| 5 씬 및 리소스 추가 | Godot 에디터에서 `Node3D` 루트 씬을 만들고 바닥 `MeshInstance3D` + `Marker3D` `PlayerSpawn`·`NpcPoppy`·`MissionBoard`를 둔다. **어떤 노드에도 스크립트를 붙이지 않는다**(D-030) → `scenes/hub.tscn` 저장. `assets/ui/thumbnail.png`(512×288), `locales/ko.json`·`en.json`. 다시 `--import`(가져오기 부속 파일은 `modules/sky_garden/` 안에만 생김). **가져온 모델(`.glb`)**(v0.5, AR3-102): 리그(뼈)·애니메이션은 허용, **카메라·방향광은 빼고 내보낸다**(Blender glTF 내보내기 Include의 Cameras·Punctual Lights 해제, 또는 Godot 가져오기 고급 설정의 노드별 "Skip Import" — 정확한 설정 이름은 Phase 4 실측). 노드 이름 접미사(`-rigid`·`-navmesh` 등)를 쓰지 않는다(§3.6.2a) | G5·G9·G10·F1 오류 0 |
| 6 모듈 검증 | `tools/ci/check_modules.sh --module res://modules/sky_garden` → PASS. 이어서 `tools/ci/check_modules.sh --all` → PASS(ID 충돌·세트 문제 없음). 실패하면 코드·파일·줄을 보고 고친다(§3.4) | 표식 줄 PASS |
| 7 World Registry에 등록 | **할 일 없음** — 부팅이 자동으로 발견·검증·등록한다(D-009). 확인: `godot --path . -- --only-module=sky_garden`(단독, §8.1) → `godot --path .`(월드맵에 섬 5개) | 부팅 보고서 `sky_garden: loaded` |
| (기록) | 사람이 `git add modules/sky_garden` 후 커밋(이 문서 작업자는 커밋하지 않음) | §10.3 판정 |

### 10.2 "Core 코드 수정 0줄" 체크리스트

| # | 확인 | 명령 | 기대 |
|---|---|---|---|
| C-1 | 바뀐 파일이 모두 새 모듈 디렉터리 안 | `git status --porcelain` · `git diff --name-only --no-renames <base>...HEAD` | 모든 줄이 `modules/sky_garden/`로 시작 |
| C-2 | 기존 모듈 무변경 | 같은 목록 | 다른 `modules/<id>/` 경로 0 |
| C-3 | `core/` `presentation/` `localization/` `assets/` `tools/` `tests/` `addons/` `project.godot` 무변경 | 같은 목록 | 0 — 에디터가 `project.godot`을 건드렸다면 되돌린다 |
| C-4 | 코드에 새 `module_id` 문자열 리터럴 없음 | `layer_check.gd`(R-8) | PASS |
| C-5 | 모듈 검증 | `check_modules.sh --all --profile full` | PASS(M1~M7) |
| C-6 | 전체 자동 테스트 | CI 테스트 단계(V1~V7). 새 스테이지는 TEST-902 매개변수화로 저절로 포함 | PASS |
| C-7 | 기존 월드 영향 없음(REQ-PROC-154) | 추가 전후 기존 4개 모듈의 보고 항목·테스트 결과 비교 | 동일 |

> **경계(v0.5 명시 — ARCH_REVIEW AR3-006)**: 이 체크리스트의 "Core 코드 수정 0줄"은 **기존 규칙 어휘 안의 월드**에 대한 약속이다 — 새 월드가 이미 Core에 있는 메커닉(18종)·블록(30종)·목표 종류(7종)·Script Hook 종류(3종)·`tile_style`(`presets.json`)·Core 자산 키만 쓸 때. **새 규칙**(새 메커닉·새 블록 — 얼음 미끄러짐·순간이동·움직이는 발판·적 순찰 등)은 월드 추가가 아니라 **Core MINOR 릴리스**다(`mechanics.json`·BoardSimulation 판정 순서·`state_key` 정합·감지/실패 카탈로그·EntityView·Core 번역·`since_core` — ADR-0006 결정 2). 그런 월드는 Core MINOR PR을 먼저 내고, 모듈은 데이터만의 PR로 따로 낸다(G-1 판정 대상은 뒤 PR). 이 해석은 **사용자 승인(OPEN_DECISIONS OD-33 — BRIEF D-039, 2026-11-29)**이다(v0.7.10 — Queen D-095 E-12: 옛 문구 "확인 대기" 정정). **P5 적용(사용자 D-094)**: 같은 원칙을 새 아트 자산 키·월드 완료(엔딩) 흐름·힌트 화면까지 넓혀 — 새 섬에 필요한 Core 기능은 **Core 0.2.0**으로 먼저 넣고 동결한 뒤 세 월드는 데이터만 넣는다(§10.3 동결 규칙, 보고서에 0.2.0 내용을 이름으로). PRD REQ-ARCH-001·REQ-MOD-013 수용 기준 문구는 Queen이 맞춘다. 모듈이 기존 프리미티브만 조합한 파생 메커닉·블록 별칭을 데이터로 선언하는 값싼 확장은 **v1.1 후보 — 별도 ADR**(§14.1 U-MS-16, ARCHITECTURE U-AR-20). 플러그 리허설(`sky_garden`)은 기존 메커닉·L1 블록만 쓰므로 이 경계를 시험하지 않는다.

**전제 조건 — 이것들이 지켜져야 "0줄"이 가능하다**(다른 문서에 넘기는 요구):

| 전제 | 담당 |
|---|---|
| 새 월드가 쓰는 블록·메커닉·목표 종류가 이미 Core에 있다(BRIEF §4·§5 전부를 Phase 3에 구현) | B1·A2 (ARCHITECTURE §13) |
| 월드맵이 **섬 개수에 고정되지 않는다** — `map_anchor`가 없거나 자리가 모자라면 빈 자리에 자동 배치·스크롤(5번째 섬이 Core 수정 없이 보임) | B4 UI_UX_SPEC |
| 월드 목록·스테이지 번호를 코드에 쓰지 않는다(계층 검사 R-8) | 전원 |
| 저장 형식이 ID 키 사전이다(새 월드가 저장 스키마를 바꾸지 않음) | A2 DATA_MODEL §12 |
| 테스트가 모듈·스테이지를 열거해 자동 포함한다(하드코딩된 월드 목록 없음) | B5 TEST_PLAN |
| 업적·꾸미기·보상 기본값이 월드 수와 무관하다(예: "모든 월드 완료" 업적은 등록 월드 수로 계산) | B3 GAME_DESIGN |

### 10.3 Phase 5 게이트 "Core 코드 변경 불필요" 자동 판정 (REQ-MOD-013, REQ-PROC-154)

**판정 = 세 가지 모두 PASS**(G-1은 콘텐츠 **추가** PR마다 — 기존 모듈을 고치는 PR이 있으면 그 PR마다 G-1′도, v0.7.10).

| # | 판정 | 방법 | 표식 줄 |
|---|---|---|---|
| G-1 | **변경 범위 — 모듈 추가 PR**: 콘텐츠 PR의 diff가 새 모듈 폴더 밖을 건드리지 않고 기존 모듈도 건드리지 않음 | `tools/ci/check_core_untouched.sh <base> <head>` — `git diff --name-only --no-renames base...head`(세 점 = 갈라진 점 기준 · 이름 바꾸기는 삭제 + 추가로 잡힌다)의 **모든** 경로가 `^modules/[a-z][a-z0-9_]{2,31}/`이고, 등장하는 모듈 폴더가 모두 `base`에 없던 것(추가만)이며 `head`에 그 `manifest.json`이 있음. **바뀐 파일 0개 = FAIL**(공허 통과 금지). 이 저장소는 작업자 가지를 main에 no-ff로 병합하므로 콘텐츠 병합 커밋 M마다 **`base = M^1` · `head = M^2`**(가지가 main에서 갈라진 뒤 바뀐 것 전부 — v0.7.10 Queen D-095 E-7). **그리고 두 점 `M^1..M`**(main이 실제로 받은 변화 — 병합 커밋 안 손 편집·충돌 풀이)의 경로도 같은 규칙으로 본다(세 점 ∪ 두 점 · 새 모듈 manifest는 `M^2`와 `M` 둘 다 — v0.7.15 P5-I2 RA-04 · Queen D-105). `--list`는 `since` 뒤 HEAD first-parent 커밋 중 `modules/`를 바꾼 것이 **선언된 병합뿐**인지도 본다(일반 커밋으로 기존 모듈을 고친 꼴 = FAIL — 작업자 가지의 동기화 병합은 `modules/` 나무가 받아 온 부모와 같고 그쪽 줄도 이 규칙을 지킬 때만 통과) — 요약 줄 끝 `undeclared=<shas\|->`. 그래서 **콘텐츠 가지 자체**(아직 병합·선언 전)에서 돌린 CU1은 뜻대로 FAIL이다 — 콘텐츠 작업자는 임시 병합 가지에서 `--merge`(G-1·G-1′)로 확인하고, CU1은 Queen이 병합·목록 줄 추가 뒤 main에서 본다(Q-I2-1). **Core 경계 = 이 정의**(E-11): 위 정규식 밖은 전부 위반 — `core/` `presentation/` `localization/` `assets/` `tools/` `tests/` `addons/` `project.godot`(10.2절 C-3)에 더해 `docs/`·`README.md`·`CHANGELOG.md`·`.gitignore`·`export_presets.cfg`도. **게이트 판정 대상 = 콘텐츠 병합 목록 파일 `tools/ci/check_core_untouched.json`**(v0.7.12 — P5-T N-T02: Queen이 콘텐츠 병합마다 `{merge, mode: add\|modify, module, reason}` 한 줄 · `since` = P5 시작 커밋). CI `--phase ≥ 5`의 **CU 단계**가 `check_core_untouched.sh --list`로 목록의 병합마다 G-1(·G-1′)을 다시 돌리고 끝 줄 `CORE_UNTOUCHED_LIST RESULT: PASS\|FAIL merges= pass= fail= required= uncovered=`를 C9 **CU1**이 판정 — 목록이 비면 FAIL(공허 통과 금지), `since` 뒤 새로 생긴 `modules/` 폴더가 PASS인 add 병합에 하나라도 없으면(uncovered) FAIL. 병합 diff 모양으로 콘텐츠 병합을 자동으로 고르지 않는다(`tests/`를 건드린 콘텐츠 병합을 "Core 쪽"으로 잘못 빼서 G-1을 조용히 건너뛴다) | `CORE_UNTOUCHED RESULT: PASS\|FAIL mode=add changed=<n> violations=<v> modules_added=<ids>` |
| G-1′ | **변경 범위 — 기존 모듈 수정 PR**(v0.7.10 새 — Queen D-095 Q-P5-2·E-19: 병합 뒤 콘텐츠 결함 고침 등, 모듈 데이터만 고치는 PR) | `tools/ci/check_core_untouched.sh --modify <base> <head>`(base·head는 G-1과 같음 — 두 점 `M^1..M`도 같이, v0.7.15) — 모든 경로가 `^modules/<id>/`이고 그 `<id>`가 모두 `base`에 **있던** 모듈이며 `head`에도 그 `manifest.json`이 남아 있음(모듈 삭제 = FAIL, 새 모듈 추가 = FAIL — 그것은 G-1 PR). 바뀐 파일 0개 = FAIL. 이 PR은 보고서에 **사유와 함께** 나열한다(숨기지 않음) | `CORE_UNTOUCHED RESULT: PASS\|FAIL mode=modify changed=<n> violations=<v> modules_modified=<ids>` |
| G-2 | **전체 파이프라인**: `head`에서 CI 전 단계 PASS(C-4~C-6). 가지를 main 최신에서 갈라 중간에 main을 섞지 않으면 병합 커밋의 트리 = `M^2`의 트리라 그 CI가 곧 병합 커밋의 CI | CI | V1~V7, M1~M7 |
| G-3 | **리허설**(반복 가능한 증거, 커밋 불필요 — v0.7.10 E-6: **게이트 실행의 리허설 단계**가 돌고 표식을 C9가 판정) | 임시 작업 트리(`git worktree add`)에 **`docs/module-system/examples/sky_garden/`**(가져오기 부속 파일이 없는 원본 — 가져온 견본 사본을 복사하면 `.import` uid가 겹친다, v0.7.10 E-5)을 `modules/sky_garden/`로 복사 → `--import` → `check_modules --all` → 테스트(headless) → 비교: ① 월드 수 = 전 + 1 ② 기존 4개 모듈의 보고 항목이 전과 동일(`load_order` 제외) ③ 기존 테스트 케이스 결과 동일(GdUnit XML의 testcase 이름·결과, 새 케이스 제외) ④ 작업 트리 `git status --porcelain`이 `modules/sky_garden/`(+ 무시 파일)뿐. "전" = 같은 게이트 실행의 모듈 보고서·GdUnit XML. 비교기 자체의 시험 = MT-170(작은 입력 쌍). **실행 = CI `--rehearsal`의 PR 단계**(v0.7.12 — P5-T: `tools/ci/plug_rehearsal.py run` — 작업 트리 = 커밋된 HEAD `--detach`, 끝나면 그 작업 트리만 지운다 · 외부 한도 **11000 s**(v0.7.17 — Queen D-106: 조용한 기계 3표본 최대 2,006.7 s × 5 = 10,034 s, 안쪽 단계 한도 합 10,920 s ≤ 11,000 · 처음 값 6000 s = 첫 실측 1,192 s × 5 — TEST_PLAN §4.1) · 표식은 마지막 줄 · C9 **PR1**이 판정, `--phase ≥ 5`면 필수). 예제는 제작자가 베끼는 본보기라 콘텐츠 규칙(글자 수 표 등)을 지킨다 — 어기면 ③에서 기존 시험(UX-A07)이 바뀐다(v0.7.12 Queen Q-T1: 예제 문장 정정) | `PLUG_REHEARSAL RESULT: PASS\|FAIL worlds_before=<a> worlds_after=<b> diffs=<n>` |

- G-1은 실제 콘텐츠 **추가** PR마다(“콘텐츠 전용” PR은 이 검사를 필수로), G-1′은 기존 모듈 **수정** PR마다, G-3은 Phase 5 게이트 기록과 이후 매 릴리스 후보에서 돈다. 모두 외부 타임아웃 + 표식 줄 판정(ADR-0002 방식). 게이트 때 콘텐츠 병합 목록(`tools/ci/check_core_untouched.json`)마다 G-1(·G-1′)을 다시 돌려 증거로 남긴다(E-7 — CI CU 단계 · CU1). 게이트 명령 = `tools/development/run_windowed_gate.sh --phase 5`(= `run_ci.sh --phase 5 --windowed --w2 --rehearsal`).
- **하나의 범위(P5 시작..게이트)로 G-1을 판정하지 않는다** — 그 사이에 시험·문서·도구 커밋이 반드시 끼어 늘 FAIL이다. Core 쪽 변경(Core 0.2.0 PR·시험 준비·도구·문서)은 G-1 대상이 아니라 아래 동결 규칙과 보고서 "Core 쪽 변경 목록"(PR마다 이유와 "월드 추가가 Core를 요구했나")으로 다룬다.
- `tests/fixtures/modules/rehearsal/sky_garden/`은 `docs/module-system/examples/sky_garden/`과 **예제 쪽 파일 목록 기준으로 바이트 같아야 한다** — 견본 쪽에 더 있어도 되는 것은 Godot가 만든 `*.import`뿐(v0.7.10 E-5. docs는 `.gdignore`라 엔진이 못 읽으므로 사본을 둔다 — MT-002가 쓴다). 같은지 확인하는 테스트 MT-163.

**동결 규칙**(v0.7.10 — Phase 5, 사용자 D-094 · Queen D-095 Q-P5-1·Q-P5-2):

1. P5는 새 섬에 필요한 Core 기능을 **Core 0.2.0**으로 먼저 넣는다 — 새 자산 키 38(GAME_DESIGN §9.8 — 공장·숲·우주 소품 생성기 · NPC 액세서리 · 월드 모자 · 효과) · 월드 완료(엔딩) 흐름 · 힌트 2·3단계 표시 · 함께 풀기 · 선택 필드 `hidden_when`·`solve_together`·`completion.finale`과 `fog_radius` 그리기 · JSON Schema 내보내기. 순서 = 단계 1 Core PR들 → 통합 수정 → `CoreInfo.CORE_VERSION`·`project.godot`·CHANGELOG를 0.2.0으로(같은 커밋) → **동결 표지**. 세 월드 manifest의 `minimum_core_version` = `0.2.0`(동결 때 값). **지금 값**(v0.7.17): 동결 뒤 Core PATCH 0.2.1·0.2.2가 있어야 끝까지 풀리는 월드는 G-1′ 모듈 수정(P5-C5, Queen D-103 ②)으로 올렸다 — `robo_factory` `0.2.1` · `space_adventure` `0.2.2` · `mystery_forest` `0.2.0` 그대로(W1 `adventure_island` `0.1.0`).
2. 동결 뒤 세 월드는 **데이터만**(G-1 — 해금 순서대로 병합, 세트 검사 때문에 순서 고정).
3. 동결 뒤 `core/` `presentation/` `localization/` `assets/` `addons/` `project.godot`이 바뀌면 = **Core PATCH**(0.2.x)로 따로 PR하고 보고서에 이유와 함께 이름으로 적는다 — 숨기지 않는다(반박 검토 R-α 대상).
4. 동결 뒤 `tests/` `tools/` `docs/` 변경은 검증 확장으로 **허용**하되 보고서에 **전부 나열**한다. 콘텐츠 PR에는 넣지 않는다(G-1 FAIL).
5. 병합된 모듈을 고치는 일은 G-1′ PR로(그 모듈 폴더만).

**Phase 6**(v0.7.18 — 사용자 D-110 · Queen D-111 Q-PA-10, 계획 단계 0 목록 10):

1. **Core 0.3.0 MINOR 한 번**: P6 Core 일(꾸미기·업적 카탈로그 · 상점·장착 · 업적 평가 · 바람방울 `hub.collectibles` 읽기·검증·스키마 내보내기 · 소리·음악 · 새 화면 · 읽어 주기 · 접근성)을 모두 넣고 통합 수정한 뒤 `CoreInfo.CORE_VERSION`·`project.godot`·CHANGELOG를 **0.3.0**으로(같은 커밋) → `core-v0.3.0` 태그(v0.7.24 — 실제 태그 이름 꼴 `core-v<판>`, Q-S-12). 0.2.x 줄로 나눠 올리지 않는다.
2. **그 뒤 모듈 G-1′ 네 번**(월드마다 한 PR — 모듈 폴더만, P6-C): 바람방울 자리(`hub.collectibles` + 허브 씬 마커 — DATA_MODEL §8.2.2 경로 규칙) · `theme.music = "core.music.<이름>"`(GAME_DESIGN §9.9) · (W4) s12 다시 만들기 · `minimum_core_version` = **0.3.0**. **태그 전에 모듈에 넣지 않는다** — 0.2.x Core는 `collectibles`를 경고 후 무시해 바람방울이 조용히 안 보인다(3.4.11절 끝 표). 새 모듈 추가는 없다(G-1 대상 없음).
3. **태그 뒤** `core/` `presentation/` `localization/` `assets/` `addons/` `project.godot` 변경 = **Core PATCH 0.3.x**로 따로 PR하고 보고서에 이유와 함께 이름으로 적는다(동결 규칙 3과 같음). `tests/` `tools/` `docs/`는 허용하되 전부 나열(동결 규칙 4).
4. CU1(G-1·G-1′ 재판정)·PR1(G-3 리허설)은 `--phase 6`에서도 필수(TEST_PLAN — phase ≥ 5). 리허설 모듈 `sky_garden`의 `minimum_core_version`은 그대로 둔다(0.3.0 Core에서도 열린다 — 0.x는 "Core ≥ 최소").

**Phase 7**(v0.7.22 — Queen D-127 Q-PB-5 · 사용자 D-128, 계획 `docs/phase-reports/PHASE7_PLAN.md` 단계 0 목록 10):

1. **Core 0.3.3 PATCH 태그 한 번**: 단계 1 Core 고침(최적화 · 결함 — 작업자 P7-O1 · O2 · O3)은 작업마다 main에 병합하되 **판을 올리지 않는다**. 단계 3 통합(P7-I) 뒤 `CoreInfo.CORE_VERSION`·`project.godot`·CHANGELOG를 **0.3.3**으로(같은 커밋) → `core-v0.3.3` 태그 **한 번**(지금 태그 이름 꼴 `core-v<판>`). 0.3.2와 0.3.3 사이에 PATCH 태그를 더 만들지 않는다(Phase 6처럼 태그 뒤 PATCH가 여럿 생기지 않게). 기준 기기 1차 측정은 단계 1 병합 전의 깨끗한 커밋 = **Core 0.3.2 + 도구**로 한다(기준선).
2. **태그 뒤** `core/` `presentation/` `localization/` `assets/` `addons/` `project.godot` 변경 = **Core PATCH 0.3.x**로 따로 PR하고 보고서에 이유와 함께 이름으로 적는다(동결 규칙 3과 같음 — Phase 7 단계 6 수정도 여기). 판 줄(v0.7.24 — Queen D-155): 단계 3 뒤 `core-v0.3.3`(1번) → 단계 6 Core 고침(BUG-0098 ~ 0101 · 미리 그리기 방어 · 발자국 번호 대비 — 작업자 P7-F)을 모아 **0.3.4** PATCH 한 번(`CoreInfo.CORE_VERSION`·`project.godot`·CHANGELOG 같은 커밋) → `core-v0.3.4` 태그(Queen). 0.3.3과 0.3.4 사이에 PATCH 태그를 더 만들지 않는다. `tests/` `tools/` `docs/` · 측정 런처 · `export_presets.cfg`는 허용하되 전부 나열(동결 규칙 4).
3. **모듈 `minimum_core_version`은 0.3.0 그대로**: Phase 7 Core 고침은 성능 · 표시 고침이라 모듈이 새로 요구하는 Core 기능이 없다(새 G-1′ 없음 · 새 모듈 없음 — G-1 대상 없음). 리허설 모듈 `sky_garden`도 그대로.
4. 예외: OD-30 호환 그래픽 모드 칸이 설정 키를 더하게 되면(1차 측정에서 문제가 보였을 때만) 0.3.3 PATCH 규칙 밖이므로 그때 MINOR 여부를 Queen이 따로 정한다.
5. CU1 · PR1은 `--phase 7`에서도 필수(phase ≥ 5 — 위 Phase 6 4번과 같음).

**Phase 8**(v0.7.25 — Queen D-166 · 사용자 D-165 · D-167 U-P8-1, 계획 `docs/phase-reports/PHASE8_PLAN.md`):

1. **Core는 0.3.4로 얼린다**(`core-v0.3.4` 태그 그대로): 릴리스 판 = Core 판(D-167 U-P8-1 — 패키지 이름 · 내보내기 판 정보도 같은 값, ADR-0027 개정). 1.0.0은 하지 않는다 — Core 1.x는 §9.3대로 모듈 MAJOR 일치를 요구해 지금 네 모듈(`minimum_core_version` 0.3.0)이 `VERSION_CORE_MAJOR_MISMATCH`로 격리되고, 모듈 데이터 넷을 고쳐야 한다.
2. **Core PATCH는 꼭 필요할 때만, 모아서 0.3.5 한 번**: P8 중 `core/` `presentation/` `localization/` `assets/` `addons/` `project.godot` 변경이 생기면(예: Windows 차례의 고침 · 부팅 그림을 바꾸기로 하면 `project.godot`) 작업마다 main에 병합하되 판은 올리지 않고, 모은 뒤 `CoreInfo.CORE_VERSION` · `project.godot` · CHANGELOG를 **0.3.5**로(같은 커밋) → `core-v0.3.5` 태그 **한 번**(Queen) → 그 커밋에서 다시 포장한다. 0.3.4와 0.3.5 사이에 PATCH 태그를 더 만들지 않는다. 보고서에 이유와 함께 이름으로 적는다(동결 규칙 3과 같음). **→ 올렸다(v0.7.26 — D-170 · D-176)**: 까닭 = 앞 Phase가 옮긴다고 적고 만들지 않은 약속 14가지와 결함 BUG-0103 ~ 0110, 창 아이콘 · 부팅 그림(사용자 "모두 만들고 내기"). 월드 추가 때문이 아니다. 태그 `core-v0.3.5`는 게이트 PASS 뒤 게이트 커밋에(D-181). **→ 태그 전에 더 넣었다(D-178 ~ D-181)**: 요구사항 대조와 코드 검토에서 나온 채워지지 않은 약속 · 결함(BUG-0111 이후) — 목록은 CHANGELOG `[0.3.5]`. 태그를 붙인 뒤로는 0.3.5로 얼린다 — 더 고치려면 게이트를 막는 결함만, 이름을 적어서.
3. **모듈 데이터는 바꾸지 않는다**: `minimum_core_version` 0.3.0 그대로 · 새 G-1′ 없음 · 새 모듈 없음(G-1 대상 없음) · 리허설 모듈 `sky_garden`도 그대로.
4. `export_presets.cfg`(앱 ID · 저작권 · 아이콘 · 프리셋 칸 — ADR-0027 결정 7 · 9) · `tools/` · `tests/` · `docs/` 변경은 허용하되 보고서에 **전부 나열**한다(동결 규칙 4). 앱 아이콘은 프리셋에만 넣어 Core 변경 0(D-166 결정 10).
5. **릴리스 builtin 프로필(D-034 — §3.5.4 · 위 P8 릴리스 줄)**: 릴리스 빌드는 builtin 부팅의 어휘 검사를 생략하므로(REQ-MOD-911) 그 대가로 **같은 게이트 커밋**에서 내보내기 직전 `--all --profile full` PASS를 포장 도구가 결과 줄 그대로 manifest에 남기고, 출시 PCK 안 모듈 파일 바이트가 그 커밋의 저장소 바이트(= CI가 검사한 바이트)와 같음을 PCK 대조 도구가 확인한다(판정 TEST_PLAN §6.2 REQ-PROC-181 ① · ⑥). 둘 중 하나라도 어긋나면 그 패키지는 내보내지 않는다.
6. CU1 · PR1은 `--phase 8`에서도 필수(phase ≥ 5 — 위 Phase 6 4번과 같음).

**그림 다듬기(Core 0.5.0)**(v0.7.29 — Queen D-196 · D-198):

1. 네 모듈 PATCH 1.1.1(이야기 카메라와 배우 자리 · 엔딩 소품 · 친구와 게시판의 방향 · 섬 아이콘 · 배지 · 모자 그림). 스테이지 · 문장 · 해금 · 보상 불변, `minimum_core_version` 0.3.0 그대로 — 새 Core 기능을 요구하지 않는다.
2. G-1′ 병합 **한 번**(`c1e653f2` — 공개된 Core 0.4.0 위, 바뀐 파일 22개 모두 `modules/` 아래). 그림 다듬기 가지는 그 위에 병합한다.
3. 처음에는 모듈 변경이 Core 작업과 한 커밋에 섞여 CU1이 걸렸다. **모듈을 함께 고치는 큰 작업도 모듈 변경은 모듈만의 가지로 나눈다.** 창 게이트 전에 `check_core_untouched.sh --list`를 먼저 돌린다.

---

## 11. 성능·리소스

관련 REQ: REQ-PERF-005·008, REQ-TEST-019·020, REQ-ARCH-013·023 · 정본: ARCHITECTURE §6.1(부팅 원칙)·§7.3(리소스 수명)

### 11.1 부팅 — 메타데이터만

| 부팅에서 하는 것 | 하지 않는 것 |
|---|---|
| manifest·world·stages·locales JSON 읽기·파싱·도메인 모델 생성, 파일·자산 **존재** 확인(`exists`), 씬 **의존 목록**(`get_dependencies`), 번역 카탈로그 등록 | 씬·메시·텍스처·오디오·**스크립트 로드**, 기준 해답 실행, 씬 내부 마커 검사(FULL·월드 진입으로) |

- 실측 단가(E-9·E-10, M4): `JSON.parse` 약 **7.7 µs/KB**(443 KB 3.4 ms), `ResourceLoader.exists` 4.7 µs, `get_dependencies` 51 µs, 디렉터리 나열 230 µs. 어휘 검사(디버그 빌드·external만)는 구조형 파일에서 parse의 5.4배.
- 추정(4개 월드, 콘텐츠 0.8~1.8 MB, 릴리스 빌드): 파싱 6~14 ms + 스키마 변환(GDScript `from_dict`, 미측정 — parse의 2~4배로 가정) + 존재 확인 수백 회(≈ 1~2 ms) → **M4 50 ms 이하, 저사양 250 ms 이하**(추정, 저사양 3~5배 가정). 예산 제안: "모듈 발견~등록 ≤ 300 ms(기준 저사양 PC)" — PERFORMANCE_PLAN(B5)이 확정하고 Phase 1·4에 측정.
- 측정 지점: BokoLog `perf` 범주 `module.discover_ms`(전체), `module.validate_ms`(모듈별), `module.lexical_ms`, `module.register_ms`.
  - **현황(v0.7.16 · Queen D-106)**: 이 네 지점은 **아직 제품 계측이 아니다**(Core 0.2.2 — `core/`·`presentation/`에 이 이름의 로그 0줄. `ModuleService.discover_all()`은 개수만 "modules discovered"로 남긴다). P5 값(냉 59.5 ms 4모듈 · 63.8 ms 5모듈, M4 — `docs/release/perf/2026-12-12_M4-DEV_P5_worlds.md`)은 벤치가 제품 조립을 두 번째로 재현해 잰 값이다. `discover_all()` 끝(또는 `App.boot`)에 `module.discover_ms` 한 줄을 넣는 것은 **Phase 6 Core 후보**(P5-M 제안 — 릴리스 빌드 로그에서 바로 읽기).

### 11.2 월드 진입 — 그 월드의 자산만

1. `AssetLoaderPort.release_scope("world:<이전>")`(구현 `ResourceManager`) → 2. `request_async(entry_scene, "world:<id>")` + 월드 음악 + 허브가 쓰는 텍스처(씬 의존으로 함께) → 3. 로드 완료 후 `SceneState`로 마커 확인 **+ 씬 규칙 재확인**(`probe_scene().rule_issues`, §3.6.2 ⑤ — 로드된 PackedScene에서, 싸다. 위반이면 인스턴스화하지 않고 `REF_ENTRY_SCENE_FAILED`) → 4. 인스턴스화·마커에 Core 노드 부착 → 5. `HookHost`가 필요한 훅 생성(§6.2).
- 전환 연출 중 스레드 로딩(ARCHITECTURE §6.2 로딩 세대 토큰). 측정: `world.enter_ms`(REQ-TEST-019).

### 11.3 월드 전환 — 해제 (ARCHITECTURE §7.3과 같음)

| 범위 | 담는 것(모듈 관련) | 해제 시점 |
|---|---|---|
| `core` | 썸네일·월드 아이콘(월드맵용), 번역 카탈로그(문자열) | 앱 종료 |
| `world:<id>` | 허브 PackedScene, 모듈 텍스처·음악·모델, 훅 스크립트 리소스 | **다른 월드 진입·메인 메뉴** |
| (허브 인스턴스) | 캐시하지 않음 — 퍼즐 진입 때 해제, 복귀 때 `world` 범위 PackedScene으로 재인스턴스화 | 퍼즐 진입·다른 월드 |
| `stage` | 스테이지 `backdrop_scene`·스테이지 음악 | 스테이지 나감 |

**썸네일**: 월드맵이 처음 열릴 때 등록된 모든 월드의 썸네일을 **비동기로** `core` 범위에 로드하고 그동안 Core 기본 그림을 보여 준다. 512×288 권장(`SIZE_THUMBNAIL` 경고) → 압축하지 않은 RGBA8로도 장당 약 0.6 MB, 월드 4~10개면 6 MB 이하(추정). 월드 수가 16개를 넘는 시대(external)에는 `menu` 범위를 새로 두고 허브 진입 때 해제하는 안을 PERFORMANCE_PLAN에서 다룬다(§14 U-MS-06).

**검증 결과 캐시**: v1은 두지 않는다(릴리스 builtin 부팅 검증이 이미 싸다). external이 생기고 측정이 필요하다고 나오면 파일 해시 기반 캐시를 별도 ADR로.

---

## 12. 모듈 테스트 목록 (원문 §14 Module Test + 보안·JSON 엄격성·풀이 가능성)

관련 REQ: REQ-TEST-010·013~018·024·902, REQ-MOD-012·013·014·015·036~046·901~905, REQ-PROC-151~154 · 실행·판정: ADR-0002(GdUnit4 6.2.3, V1~V7), 케이스 채택·우선순위·자동화 여부는 TEST_PLAN(B5)이 확정

### 12.1 테스트 위치

| 종류 | 위치 | 대상 |
|---|---|---|
| 단위(domain) | `tests/unit/domain/module/` | `StrictJsonScanner`, `SemVer`, `DependencyResolver`, `ScriptSourceScanner`, 스키마 규칙(`schema/*`), `WorldRegistry`, `UnlockEvaluator`(간주 규칙) |
| 모듈 | `tests/module/` | `ModuleValidator`·`ModuleService`를 고정 견본 소스로 돌림(원문 §14 Module Test 6항목 + 아래) |
| 통합 | `tests/integration/module/` | 부팅→월드맵 표시→월드 진입·해제(REQ-TEST-010), 월드 진입 실패 복귀, 훅 S-9, 번역 등록 |
| 도구 | `tests/unit/tools/` + CI 작업 | CLI 출력·표식 줄·M1~M7 판정, 리허설(G-3) |

판정 방식: 기대 문제는 **(코드, 파일, json_path) 묶음의 부분 집합**으로 비교하고(연쇄 오류가 있어도 깨지지 않게), 케이스에 `"exact": true`가 있으면 오류 집합이 정확히 같아야 한다. 상태(`loaded`/`quarantined`/`disabled_dependency`)는 언제나 정확히 비교한다.

### 12.2 고정 견본(fixture) 디렉터리 설계

```text
tests/fixtures/modules/                    # 가져오기 대상(.gdignore 없음 — 씬·이미지가 import돼야 함, ARCHITECTURE §10.1)
│                                          #   규칙: class_name 금지, .gd는 문법상 올바르게(check_scripts.gd가 모두 로드함)
├── manifest_cases/                        # (v0.7.7 — Q-T1·CR-T2, 실제 자리) 기준 견본 + 표 구동기
│   ├── sky_garden_min/                    #   **기준 견본 하나** — 최소 정상 모듈(스테이지 2, 허브 씬, 썸네일, ko/en) — 모든 패치 사례의 바탕(`base/` 폴더는 없다)
│   ├── manifest_cases.json                #   패치 표(이 하위 디렉터리 몫). 다른 표는 각 하위 디렉터리의 `*_cases.json`(deps·dup_module·locale_cases·
│   │                                      #   resources_missing·solvability·structure_cases·version_cases)
│   └── module_case_table.gd               #   표 구동기(키·사례 읽기 — tests/module/module_case_runner.gd가 돌린다)
├── valid/                                 # 정상 세트 루트: alpha_world · beta_world · gamma_world (map.order 2·1·1 → 순서 검사)
├── valid_hooks/hook_demo/                 # builtin 훅 3종을 선언·참조하는 정상 모듈(파사드만 사용)
├── mechanic_zoo/zoo/                      # BRIEF §5 메커닉 18종(D-031 timed_platform 포함)을 모두 쓰는 스테이지 + 기준 해답(REQ-MOD-902 양성)
├── deps/                                  # 의존성 시나리오마다 하위 루트 하나
│   ├── missing/  version/  cycle/  propagation/  optional/  trust/  self/  bad_range/  undeclared_ref/
├── dup_module/                            # 같은 module_id를 가진 두 디렉터리(dir 이름은 다름) + external 루트 사본
├── resources_missing/                     # 썸네일·entry_scene·스테이지·로케일·world 파일이 실제로 없는 모듈들(패치로 못 만드는 "부재")
├── scenes_bad/                            # 마커 없음·마커 중복·Marker3D 아님·외부 스크립트 씬·내장 스크립트 씬·모듈 밖 의존 씬·의존 누락 씬
├── scenes_exec/                           # (v0.4, QD-14) 실행 가능한 데이터 — 가져오기 대상이지만 테스트는 **인스턴스화하지 않는다**
│   ├── exec_world/                        #   entry_scene = R3-E1 재현 씬(method 트랙 /root/BokoFixtureVictim · set_meta) — 월드 진입 재확인(R) 견본
│   └── binary/exec_method_track.scn       #   같은 내용의 바이너리(builtin FULL — SceneState·Animation API 검사 견본)
├── scenes_uid/                            # (v0.5, AR3-101) ext_resource uid ≠ path — 가져오기 대상(uid가 ResourceUID에 등록돼야 하므로 modules_text가 아님)
│   ├── uid_disguise/                      #   R3-E5 재현: scenes/hub.tscn의 PackedScene ext_resource uid = ../uid_victim/victim_screen.tscn의 uid, path = 자기 scenes/prop.tscn
│   ├── uid_ok/                            #   같은 구성, uid = 자기 prop.tscn의 uid(대조 — 통과)
│   ├── nested_exec/                       #   깨끗한 hub.tscn → 인스턴스 props/prop.tscn(method 트랙·/root 트랙 경로) + 깊이 9 인스턴스 사슬(재귀 검사, MT-192)
│   ├── text_variants/                     #   (v0.6, AR3-201) 손으로 쓴 ext_resource 글자 변형 6종이 uid_victim을 가리킴(path 칸 uid·상대 path·공백·여러 줄·uid 칸 2개·path 칸 2개 — MT-195)
│   └── text_variants_ok/                  #   같은 ②~⑥ 꼴이 모두 자기 prop.tscn을 가리킴(대조 — 통과)
├── uid_victim/victim_screen.tscn(+ .gd)   # (v0.5) "Core 씬" 대역 — 스크립트 _ready()가 /root/BokoFixtureVictim에 표지. 모듈 밖(tests/fixtures/) — 인스턴스되면 실패
├── scenes_glb/glb_world/assets/           # (v0.5, AR3-102) rigged.glb(Skeleton3D·Skin·회전 트랙 — E-16과 같은 구성) · camera_light.glb(Camera3D·DirectionalLight3D) — GLTFDocument로 생성해 커밋
├── hooks_bad/                             # 상속 안 함·@abstract·컴파일되는 금지 식별자 사용·참조 불일치
├── external_root/                         # 테스트가 trust=external로 읽는 루트: .gd 포함, 스크립트 씬, .scn 바이너리, URL 문장
│   └── side_effect_world/scripts/marker.gd   # 로드되면 _static_init에서 Engine.set_meta("boko_fixture_side_effect", true) — 실행되면 안 됨
├── progression/                           # 잠금 순환(WORLD_UNREACHABLE_CONTENT), 없는 모듈을 가리키는 unlock
├── solvability/                           # 해답 실패·별 불일치·par 불일치·빈 프로그램 성공·실패 기대 해답
└── rehearsal/sky_garden/                  # = docs/module-system/examples/sky_garden (바이트 동일, MT-163)

tests/fixtures/modules_text/               # .gdignore — 엔진이 가져오지 않는 텍스트 전용 사례(일부러 깨진 파일 포함 가능)
├── json/                                  # dup_key*.json, trailing_comma*.json, leading_zero.json, bom.json, comment.json,
│                                          #   deep_65.json, tricky_strings.json(오탐 금지), escaped_dup_key.json, not_object.json
├── scripts/                               # 파싱 오류 .gd, class_name 선언, while/await/load/OS.execute/재귀/for 3중첩 …(S-4 표 하나당 1개)
├── scenes/                                # 내장 GDScript sub_resource .tscn, script = 속성 .tres
│                                          #   (v0.4) exec_*.tscn — R3-E1 재현(method 트랙·advance_expression)·[connection]·씬 밖 NodePath·
│                                          #   허용 목록 밖 타입(AnimationTree·Camera3D·Shader·내장 PackedScene)·금지 트랙 속성·groups=, 허용 목록만 쓴 ok_*.tscn
├── imports/                               # import_script/path·nodes/root_script가 있는 *.import
├── remap_repo/modules/                    # (v0.7.7 — R-α RA-01·RA-09 통과·거부 견본 쌍) remap_ok(대조) · remap_script(무해한 intro.gd + intro.gd.remap →
│                                          #   숨김 .payload.gd — 정적 초기화 표지) · remap_scene(hub.tscn + .remap → 숨김 .evil.tscn) · hidden_marker(scenes/.gdignore)
└── entry_repo/                            # (v0.7.7 — RA-06) 릴리스 부팅을 통과하고 진입 씬 로드 때 코드가 도는 모듈(값 Resource("…load_victim.gd"))
                                           #   (패치 표는 여기 두지 않는다 — 각 견본 하위 디렉터리의 `*_cases.json`, v0.7.7 Q-T1)

tests/support/
├── in_memory_module_source.gd             # 경로 → 텍스트 사전 + trust 지정(ARCHITECTURE §4.5)
├── raw_dir_module_source.gd               # FileAccess 기반(modules_text·docs 예제) — tools의 것과 같은 구현 재사용
├── module_fixture_patcher.gd              # base 모듈 + 패치(RFC 6902 add/remove/replace + "raw_text" 전체 교체) → InMemoryModuleSource
├── fake_module_probe.gd                   # ModuleProbePort 가짜 — probe_scene()·probe_hook_script()가 돌려줄 SceneInspection·HookScriptProbe 주입(ARCHITECTURE §5.13)
└── flaky_headless_runner.gd               # HeadlessRunner(제품 코드)를 상속해 두 번째 run()에서 다른 이벤트를 내는 대역(MT-119). 제품 클래스와 다른 이름(Queen QD-1)
```

`InstantPresenter`·`VirtualClock`은 `tests/support/`에 두지 않는다 — 제품 코드(`core/application/coding/`)이며 모듈 테스트도 그것을 그대로 쓴다(ARCHITECTURE §3.2·§4.5). 테스트 전용 시계 `FakeClock`(`advance(ms)`)은 HookHost 시간 제한 같은 presentation 통합 테스트(MT-096·MT-099)에만 쓴다.

**패치 표 형식**(`manifest_cases/manifest_cases.json` 요지 — v0.7.7 실제 자리. 실제 표는 `"table"` 이름 키와 `text_replace` 패치도 쓴다) — manifest 11개 필드 × (누락·형식 오류)를 파일 22개 대신 표 한 장으로:

```json
{
  "base": "res://tests/fixtures/modules/manifest_cases/sky_garden_min",
  "cases": [
    { "case_id": "MT-011", "file": "manifest.json", "patch": [ { "op": "remove", "path": "/module_id" } ],
      "expect": { "status": "quarantined", "issues": [ { "code": "MANIFEST_MISSING_FIELD", "json_path": "$.module_id" } ] } },
    { "case_id": "MT-022", "file": "manifest.json", "patch": [ { "op": "replace", "path": "/module_id", "value": "Sky-Garden" } ],
      "expect": { "status": "quarantined", "issues": [ { "code": "ID_BAD_MODULE_ID", "json_path": "$.module_id" } ] } }
  ]
}
```

### 12.3 케이스 목록

**A. 정상 모듈 로딩** (원문 §14 「정상 모듈 로딩」, REQ-TEST-013·010)

| ID | 픽스처 | 절차 | 기대 |
|---|---|---|---|
| MT-001 | `manifest_cases/sky_garden_min` | BOOT·FULL 검증 + `discover_all()` | `loaded`, 오류·경고 0, WorldRegistry에 월드 1·스테이지 2(`stage_list` 순서) |
| MT-002 | 실제 `res://modules`(4개) + `rehearsal/` | `--all --profile full` | 4개(+1) 모두 `loaded`, 모든 기준 해답 통과. `rehearsal/` 루트의 `module_id`가 이미 `res://modules`에 있으면(G-3 리허설 실행 — 같은 `sky_garden`) 그 루트를 빼고 "열거한 모듈 모두 `loaded`"로 단언한다(평소 4 + 1 · 리허설 5 — 둘 다 builtin이라 같은 id 둘은 둘 다 격리된다, v0.7.10 Queen D-095 E-3) |
| MT-003 | `valid/` | `list_worlds()` | 순서 beta_world·gamma_world(order 1, id 순) → alpha_world(order 2) |
| MT-004 | `valid/`에서 디렉터리 하나를 뺀 소스(InMemory) | 두 번 부팅 | 등록 목록이 디렉터리 유무만큼 바뀜(REQ-MOD-904) |
| MT-005 | `manifest_cases/sky_garden_min` | 등록 후 `translate()` ko·en | 두 언어 문장, 격리 모듈 키는 키 그대로(REQ-L10N-901) |
| MT-006 | 실제 4개 모듈 | `module_filter=[x]` 4번 | 그 월드만 등록·다른 디렉터리는 `read_text` 호출 0(가짜 소스 호출 기록)(REQ-MOD-015) |
| MT-007 | 실제 4개 모듈 | 하나씩 뺀 4구성 | 남은 모듈 보고 항목이 전체 구성과 동일(`load_order` 제외) — **허용 차이 = 뺀 모듈을 가리키는 `REF_UNLOCK_TARGET_MISSING` 경고뿐**(다음 월드 해금이 앞 월드 스테이지를 가리키므로 하나를 빼면 다음 월드에 그 경고가 붙는다 — 경고를 무시하지 않고 그 경고만 허용, 상태 `loaded` 그대로, 그 밖 항목·코드 동일. v0.7.10 Queen D-095 E-1)(REQ-MOD-014, PROC-153) |
| MT-008 | `valid_hooks/hook_demo` | FULL + 통합: 허브 진입 | `loaded`, 훅 3종 S-5·S-6 통과, `on_hub_entered` 1회 호출(REQ-MOD-012 조건부 실행) |
| MT-009 | `mechanic_zoo/zoo` | FULL | `loaded`, 메커닉 18종 전부 사용·해답 성공(REQ-MOD-902) — `timed_platform`은 `wait`로 때를 맞추는 해답 포함 |

**B. 잘못된 Manifest** (원문 §14 「잘못된 Manifest」, REQ-TEST-014, REQ-MOD-025·026·027·028·029·030·031·032·033·034·035·036)

| ID | 픽스처(패치 표 `manifest_cases.json`) | 기대 코드(`json_path`) |
|---|---|---|
| MT-010 | `raw_text`: 4번째 줄 쉼표 빠짐 | `JSON_PARSE_ERROR`(line 4) |
| MT-011~021 | 11개 필드(`module_id` `module_version` `minimum_core_version` `display_name` `description` `thumbnail` `entry_scene` `stage_list` `dependencies` `learning_categories` `supported_locales`) 각각 제거 | `MANIFEST_MISSING_FIELD`(`$.<필드>`) — 11케이스 |
| MT-022 | `module_id: "Sky-Garden"` | `ID_BAD_MODULE_ID` |
| MT-023 | `module_version: "1.0"` | `VERSION_BAD_SEMVER` |
| MT-024 | `minimum_core_version: 1` | `MANIFEST_WRONG_TYPE` |
| MT-025 | `display_name: "하늘 정원"`(키가 아닌 문장) | `MANIFEST_BAD_VALUE` |
| MT-026 | `description: ""` | `MANIFEST_BAD_VALUE` |
| MT-027 | `thumbnail: "../robo_factory/assets/ui/thumbnail.png"` | `SECURITY_PATH_ESCAPE` |
| MT-028 | `entry_scene: "assets/ui/thumbnail.png"` | `REF_BAD_ASSET_TYPE` |
| MT-029 | `stage_list: []` | `MANIFEST_BAD_VALUE` |
| MT-030 | `dependencies: {}` | `MANIFEST_WRONG_TYPE` |
| MT-031 | `learning_categories: ["magic"]` | `MANIFEST_BAD_VALUE` |
| MT-032 | `supported_locales: ["ko"]` | `LOC_REQUIRED_LOCALE_MISSING` |
| MT-033 | `module_id: "robo_factory"`(디렉터리는 sky_garden_min) | `MANIFEST_ID_DIR_MISMATCH` |
| MT-034 | `module_id: "core"`(디렉터리도 core) | `ID_BAD_MODULE_ID`(예약어) |
| MT-035 | `format: "boko.world"` / `schema_version: 2` / 최상위 배열 | `MANIFEST_BAD_FORMAT` / `VERSION_SCHEMA_UNSUPPORTED` / `JSON_NOT_OBJECT` |
| MT-036 | 모르는 키 `"theme_song": 1`, `x_note` | `MANIFEST_UNKNOWN_FIELD` 경고 1개(x_는 무시), `loaded` |
| MT-037 | `trust_level: "builtin"`을 external 소스에서 | `SECURITY_TRUST_ESCALATION` |

**C. 누락된 리소스** (원문 §14 「누락된 리소스」, REQ-TEST-015, REQ-MOD-037·038)

| ID | 픽스처 `resources_missing/` · `scenes_bad/` | 기대 |
|---|---|---|
| MT-040 | 썸네일 파일 없음 | `REF_RESOURCE_NOT_FOUND` `$.thumbnail`, 메시지에 경로 |
| MT-041 | `entry_scene` 파일 없음 | `REF_RESOURCE_NOT_FOUND` `$.entry_scene` |
| MT-042 | `stages/s02.json` 없음 | `REF_FILE_NOT_FOUND` `$.stage_list[1]` |
| MT-043 | `locales/en.json` 없음 | `REF_FILE_NOT_FOUND` `$.supported_locales[1]` |
| MT-044 | `world.json` 없음 / `manifest.json` 없음 | `REF_FILE_NOT_FOUND` / `MANIFEST_NOT_FOUND` |
| MT-045 | 월드 음악·아이콘·배경 씬 없음 | `REF_RESOURCE_NOT_FOUND` × 3 |
| MT-046 | 허브 씬에 `NpcPoppy` 마커 없음 | BOOT `loaded`(부팅은 마커를 안 봄) / FULL `REF_MARKER_MISSING` / 통합: 진입 시 `REF_ENTRY_SCENE_FAILED`, 월드맵 복귀(MT-156) · (v0.7.18 P6 — 새 ID 아님) `hub.collectibles[2].marker: "WindBellSpots/B9"`(없는 경로) = FULL `REF_MARKER_MISSING`(`$.hub.collectibles[2].marker`) / 통합: 진입은 그대로(`loaded`·월드 열림), 그 바람방울만 빠지고 `issues[]`에 `REF_MARKER_MISSING` 하나 |
| MT-047 | 허브 씬이 없는 텍스처에 의존 | `REF_SCENE_DEPENDENCY_MISSING`(B) |
| MT-048 | 마커 중복(부모 다름) / `PlayerSpawn`이 `Node3D` | `REF_MARKER_NOT_UNIQUE` / `REF_MARKER_WRONG_TYPE`(F) · (v0.7.18) 바람방울 마커 노드가 `Node`(3D 아님) = `REF_MARKER_WRONG_TYPE`(F) · 묶음 아래 같은 이름(`SpotsA/B1`·`SpotsB/B1`)을 두 원소가 각각 가리킴 = 문제 0(경로가 다르다) |

**D. 중복 ID** (원문 §14 「중복 ID」, REQ-TEST-016, REQ-MOD-039)

| ID | 픽스처 | 기대 |
|---|---|---|
| MT-050 | `dup_module/`: builtin 두 디렉터리가 같은 `module_id` / external이 builtin과 같은 `module_id` | 둘 다 `quarantined`(`ID_DUPLICATE_MODULE`, 하나는 `MANIFEST_ID_DIR_MISMATCH`도) / external만 `quarantined` |
| MT-051 | `stage_list`에 `sky_garden_min.s01` 두 번 | `ID_DUPLICATE_STAGE` |
| MT-052 | `s02.json`이 `stage_id: sky_garden_min.s01` | `ID_STAGE_FILE_MISMATCH` + `ID_DUPLICATE_STAGE` |
| MT-053 | NPC와 미션이 같은 NsId | `ID_DUPLICATE` |
| MT-054 | `stage_list`에 `robo_factory.s01` | `ID_FOREIGN_NAMESPACE` · (v0.7.18) `hub.collectibles[0].collectible_id: robo_factory.bell_01` = `ID_FOREIGN_NAMESPACE` |
| MT-055 | 스테이지 안 엔티티 `gem_1` 두 개 / `solution_id` 중복 / `script_id` 중복 | `ID_DUPLICATE` × 3 · (v0.7.18) `hub.collectibles` 두 원소가 같은 `collectible_id` / 같은 `marker` = `ID_DUPLICATE` × 2 · `coins: -1` / 17개 / `marker: "bell/01"`(소문자 마디) = `WORLD_BAD_VALUE` × 3 |
| MT-056 | manifest에 `"module_version"` 키 두 번(Godot는 통과) | `JSON_DUPLICATE_KEY`(두 줄 번호) |
| MT-057 | 로케일 `messages` 안 같은 키 두 번 | `JSON_DUPLICATE_KEY` |

**E. 버전 불일치** (원문 §14 「버전 불일치」, REQ-TEST-017, REQ-MOD-026·027·041·906)

| ID | 픽스처·조건 | 기대 |
|---|---|---|
| MT-060 | `minimum_core_version: 0.2.0`, `--core-version 0.1.0` | `VERSION_CORE_TOO_OLD` |
| MT-061 | `0.1.0` / Core `0.1.0`(경계 같음), Core `0.1.1`·`0.9.0` | `loaded` |
| MT-062 | Core `1.2.0` & 최소 `2.0.0` / Core `2.0.0` & 최소 `1.4.0` | `VERSION_CORE_TOO_OLD` / `VERSION_CORE_MAJOR_MISMATCH` |
| MT-063 | 스테이지 `schema_version: 2` | `VERSION_SCHEMA_UNSUPPORTED`(`stages/s01.json`) |
| MT-064 | `since_core 0.2.0`인 가짜 메커닉을 쓰고 최소 `0.1.0`(테스트용 MechanicRegistry 주입) | `VERSION_FEATURE_TOO_NEW` |
| MT-065 | `module_version: "1.0.0-beta"`(pre-release 표기 없음) | `VERSION_BAD_SEMVER` |
| MT-066 | 의존 대상 `module_version` 범위 밖(→ MT-072) | `DEP_VERSION_MISMATCH` |
| MT-067 | `SemVer` 단위: `0.10.0 > 0.9.0`, `1.0.0 == 1.0.0`, `01.0.0` 거부, `in_range` 상한 배타 | 경계값 모두 기대대로(REQ-MOD-906) |

**F. 의존성 오류** (원문 §14 「의존성 오류」, REQ-TEST-018, REQ-MOD-033·040)

| ID | 픽스처 `deps/` | 기대 |
|---|---|---|
| MT-070 | `missing/`: a → (없음) | a `quarantined` `DEP_MISSING` |
| MT-071 | `optional/`: a → (없음, optional) | a `loaded` + `DEP_OPTIONAL_MISSING` 경고 |
| MT-072 | `version/`: a → b `[1.0.0, 2.0.0)`, b가 `0.9.0` / `2.0.0`(상한 배타) / `1.5.0` | `DEP_VERSION_MISMATCH` / `DEP_VERSION_MISMATCH` / `loaded` |
| MT-073 | `cycle/`: a ↔ b, c → a, 3-고리 x→y→z→x | a·b·x·y·z `DEP_CYCLE`, c `disabled_dependency`(`DEP_FAILED`) |
| MT-074 | `self/`: a → a | `DEP_SELF` |
| MT-075 | `propagation/`: a 자기 오류, b → a, c → b | a `quarantined`, b·c `disabled_dependency` |
| MT-076 | `trust/`: builtin a → external b | a `DEP_TRUST_MISMATCH` |
| MT-077 | `bad_range/`: min `2.0.0`, max `1.0.0` / 같은 의존 두 번 | `DEP_BAD_RANGE` / `DEP_DUPLICATE` |
| MT-078 | `undeclared_ref/`: 보상 `items`에 다른 모듈 꾸미기, 의존 선언 없음 | `REF_UNDECLARED_DEPENDENCY` |
| MT-079 | 위상 순서: 의존 없는 f·e·d(이 순서로 발견) + g → d | 등록 순서 = d, e, f, g(진입 차수 0인 것 중 `module_id` 사전순, 의존 대상 먼저), 두 번 실행해도 같음 |

**G. 보안** (REQ-MOD-043~045·901·903, D-008·D-030, S-1~S-9)

| ID | 픽스처 | 기대 |
|---|---|---|
| MT-080 | `valid_hooks/hook_demo` | 선언된 훅만 생성, 퍼즐 모드 진입 후 훅 호출 0(호출 기록) |
| MT-081 | 선언 안 된 `scripts/extra.gd` | `SECURITY_UNDECLARED_SCRIPT` |
| MT-082 | `assets/helper.gd` | `SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR` |
| MT-083 | `modules_text/scripts/*`(금지 식별자·키워드·재귀·for 3중첩·`res://` 문자열 … 표 1행당 1개) — `ScriptSourceScanner` 단위 | `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER`(줄 번호) 각 1개, 허용 목록만 쓴 파일은 0 |
| MT-084 | `hooks_bad/`: ① `extends RefCounted` 훅 ② S-4는 통과하지만 선언 종류와 기반이 다른 훅(`extends CutsceneHook`을 `hub_presentation`으로 선언 — 참조 불일치) | ① S-4 `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER`(extends) — **로드하지 않는다**(FULL도 S-5까지 가지 않음, v0.7.6 — Queen 결정 Q-K1) ② FULL `SECURITY_SCRIPT_BAD_BASE` / 런타임 `HOOK_LOAD_FAILED`·기본 연출 |
| MT-085 | `@abstract` 훅 | `SECURITY_SCRIPT_ABSTRACT` |
| MT-086 | world.json `hub.intro_cutscene: "nope"` / `hub_presentation` 스크립트를 컷신 자리에 | `REF_UNKNOWN_SCRIPT_ID` / `REF_SCRIPT_HOOK_MISMATCH` |
| MT-087 | `external_root/side_effect_world`(.gd 포함) | `SECURITY_SCRIPT_IN_EXTERNAL`, `quarantined`, 부팅·진입 시도 후 `Engine.has_meta("boko_fixture_side_effect") == false`(REQ-MOD-044 "부작용 표지 미발생") |
| MT-088 | `scenes_bad/`: 외부 스크립트 씬 / 내장 GDScript 씬 | `SECURITY_SCENE_HAS_SCRIPT`(B, `get_dependencies`) / `SECURITY_SCENE_HAS_SCRIPT`(텍스트, B*·F) — 둘 다 로드되지 않음(부작용 표지 0) |
| MT-089 | `external_root/`: 스크립트 씬·`.scn` 바이너리 | `SECURITY_SCENE_HAS_SCRIPT`, `SECURITY_EXTERNAL_BINARY_RESOURCE`, 부작용 표지 0(REQ-MOD-903) |
| MT-090 | 씬이 `res://core/...`·다른 모듈 경로에 의존 | `SECURITY_SCENE_EXTERNAL_DEPENDENCY` |
| MT-091 | AssetRef `res://core/x.png`, `/abs.png`, `a\\b.png`, `user://x.png` | `SECURITY_PATH_ESCAPE` × 4 |
| MT-092 | `.gdextension`, `.dll`, `.cs`, `.gdshader`, `.zip` | `SECURITY_FORBIDDEN_FILE_TYPE` × 5 |
| MT-093 | 로케일에 `core.ui.run` 키 | `LOC_FOREIGN_KEY`, 등록 후에도 `core.ui.run` = Core 문장 |
| MT-094 | 로케일·`note`·`x_` 필드에 `OS.execute("rm")`, `${HOME}`, `res://core/` 문자열 | `loaded`(R-4·R-8 외 문제 없음), 부작용 0, 문자열이 그대로 표시용으로만 남음(REQ-MOD-043) |
| MT-095 | 훅이 `on_hub_entered`에서 런타임 오류 | `HOOK_RUNTIME_ERROR`, 이후 같은 실행에서 호출 0, 허브 정상(S-9) |
| MT-096 | 컷신이 `finish()`를 부르지 않음(`FakeClock` 60 s 진행) | `HOOK_TIMEOUT`, 흐름 계속 |
| MT-097 | `modules_text/imports/*.import`(import_script·root_script) | `SECURITY_IMPORT_SCRIPT` × 2 |
| MT-098 | 파사드에 남의 Callable·예약 33개 | `HOOK_FACADE_REJECTED`(H-5) |
| MT-099 | 훅 호출 600 ms(가짜 시계) | 경고 후 훅 끔(H-6) |

**G′. 씬의 실행 가능한 데이터 · CI 사전 검사 · S-4 문법 · uid 우선 · 재귀** (v0.4 — Queen QD-14, ARCH_REVIEW AR3-001·010·011, R3-E1·E2 재현 / **v0.5 — R3 재검증 AR3-101·102, R3-E5·G3 E-14~E-16 재현: MT-191~194** / **v0.6 — 좁은 재검증 V1 AR3-201·203: MT-195(글자 변형), MT-194 기대값 정정**. REQ-MOD-014·043·044·045·903, D-030 개정)

공통: 표지 = 테스트가 트리에 붙여 둔 `/root/BokoFixtureVictim` 노드의 meta(`pwned_by_method_track`·`pwned_by_expression`) — **어느 케이스에서도 생기면 실패**. 텍스트 견본(`modules_text/scenes/`)은 가져오기 대상이 아니므로 엔진이 로드할 수 없고, 가져오기 견본(`scenes_exec/`)은 테스트가 인스턴스화하지 않는다.

| ID | 픽스처 | 기대 |
|---|---|---|
| MT-180 | **R3-E1 재현** `modules_text/scenes/exec_method_track.tscn`(R3 스크래치 `mod_scene.tscn` 그대로 — AnimationPlayer `autoplay` + `method` 트랙 `NodePath("/root/BokoFixtureVictim")`·`set_meta`, AnimationTree 전이 `advance_expression`) — `SceneTextScanner`(B*·F, builtin 디버그 부팅) | `SECURITY_SCENE_METHOD_TRACK`, `SECURITY_SCENE_PATH_ESCAPE`(트랙 경로), `SECURITY_SCENE_EXPRESSION`, `SECURITY_SCENE_FORBIDDEN_TYPE`(AnimationTree·AnimationNode*) — `quarantined`, 그 파일 `load()` 0회(가짜 소스 호출 기록), 표지 0. **v0.3 검사기로는 문제 0이었던 견본**(회귀 고정) |
| MT-181 | 같은 파일을 `trust=external` 루트로 | 같은 코드·`quarantined`, 부팅·진입 시도 어디서도 `load()` 0회, 표지 0(§6.1 external 정책) |
| MT-182 | `exec_connection.tscn`: `[connection signal="animation_finished" from="AP" to="." method="queue_free"]` | `SECURITY_SCENE_CONNECTION` |
| MT-183 | `exec_paths.tscn`: 노드 속성 `NodePath("/root/App")` / 값 트랙 `NodePath("../../X:visible")` / 씬 루트가 AnimationPlayer / `root_node` 지정 · 대조 `ok_paths.tscn`: `NodePath("%Door:visible")`, 깊이 2 노드의 `NodePath("../Sibling")` | `SECURITY_SCENE_PATH_ESCAPE` × 4 / 대조 0 |
| MT-184 | `exec_types.tscn`: 노드 `Camera3D`·`Timer`·`HTTPRequest`·`SubViewport`·`Label3D`, 리소스 `Shader`·`ShaderMaterial`·내장 `[sub_resource type="PackedScene"]` | `SECURITY_SCENE_FORBIDDEN_TYPE` × 8 |
| MT-185 | `exec_props.tscn`: 값 트랙 `Mesh:script`·`Mesh:process_mode`, 노드 머리 `groups=["boko"]`·`instance_placeholder` | `SECURITY_SCENE_FORBIDDEN_PROPERTY` × 4 |
| MT-186 | `ok_full_allowlist.tscn`: §3.6.2a 허용 노드 18종(v0.5 `Skeleton3D`·`BoneAttachment3D` 포함)·리소스 타입(`Skin` 포함)·트랙 종류 8종·트랙 속성 15개를 모두 한 번씩, `autoplay` 있는 허용 트랙 AnimationPlayer(루트 아님) | 문제 0(오탐 없음) — 표·`scene_rules` JSON 어긋남도 여기서 드러난다 |
| MT-187 | **패리티**: `scenes_exec/binary/exec_method_track.scn`(MT-180과 같은 내용의 바이너리, builtin) — FULL `ModuleProbePort.probe_scene()` | `rule_issues` 코드 집합 = MT-180 텍스트 결과 코드 집합, `load()` 뒤에도 표지 0(E-13), 인스턴스화 0 |
| MT-188 | **월드 진입 재확인(R)**: `release` 프로필(B* 생략) 부팅 + `scenes_exec/exec_world`(builtin, entry_scene = 같은 내용 `.tscn`) → 월드 진입 | 부팅 `loaded`(B만 통과), 진입 시 인스턴스화 **전** `REF_ENTRY_SCENE_FAILED`(`reason = scene_rules`, `details.codes` ⊇ {METHOD_TRACK, EXPRESSION}), 월드맵 복귀·`unavailable`, 표지 0, 허브 노드 잔존 0 |
| MT-189 | **CI 사전 검사**(AR3-010): `tools/ci/pre_import_check.py`(python `-I`, 엔진 없음)를 ① `modules_text/scenes/exec_*.tscn`·`modules_text/imports/*.import`·`@tool`/`static` `.gd`를 복사한 임시 모듈 루트 ② 정상 루트(실제 시험 = `valid_hooks/hook_demo` 사본 — 텍스트 씬·선언된 스크립트만)에 ③ **(v0.7.7 — RA-01·RA-09)** 통과·거부 견본 쌍 `modules_text/remap_repo`와 임시 변형 루트(대소문자 `.REMAP` · 숨김 폴더 · 모듈 안 `.gdignore` · 링크 폴더·링크 파일 · 모듈 밖 `modules/.gitkeep`)에 | ① `PRE_IMPORT_CHECK RESULT: FAIL`, 감싸기 로그에 `--import` 호출 0(실패 시 중단) ② `PASS`. 코드 집합이 `SceneTextScanner`·§3.6.2 ③과 같다(같은 `scene_rules` 파일) ③ `REMAP_FILE`·`HIDDEN_FILE`·`SYMLINK`가 그 파일·폴더에만(대조 `remap_ok`·`modules/.gitkeep` 위반 0) |
| MT-190 | **S-4 문법 견본 쌍**(AR3-011, ARCHITECTURE §5.12.3): `modules_text/scripts/grammar_ok_*.gd`(파사드 메서드 호출·지역 변수·자기 메서드·매개변수의 값 타입 내장 메서드 `size`·`append`·`has`) / `grammar_bad_*.gd`(`set_meta`·`emit_signal`·`notification`·`has_method`·`free`, 람다 `func():`, `Array.map(func…)`, 타입 없는 변수의 멤버 호출, `$Node`·`%Name`, `self.get(…)`) | ok 0 / bad 파일마다 `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER` 1개(줄 번호) |
| MT-191 | **R3-E5 재현(uid 위장 — AR3-101)** `scenes_uid/uid_disguise`(builtin): `scenes/hub.tscn`의 `[ext_resource type="PackedScene" uid="<uid_victim/victim_screen.tscn의 uid>" path="res://…/uid_disguise/scenes/prop.tscn"]` + 인스턴스 노드 — 텍스트·path로는 모듈 안 파일만 보임 / 대조 `scenes_uid/uid_ok`(uid = 자기 `prop.tscn`의 uid) — `release`·`debug` 프로필 부팅 각각 | `SECURITY_SCENE_UID_MISMATCH`(`how = points to "res://tests/fixtures/modules/uid_victim/victim_screen.tscn"`) + 실제 대상 기준 `SECURITY_SCENE_EXTERNAL_DEPENDENCY` → `quarantined`(두 프로필 모두 — ①은 B), 그 모듈 씬 `load()` 0회, 표지 0 / 대조 문제 0·`loaded`. **v0.4 검사기(path만 비교)로는 문제 0이었던 견본**(회귀 고정) |
| MT-192 | **재귀 검사(F·R — AR3-101 ②)** `scenes_uid/nested_exec`: ① `release` 프로필 부팅(B* 생략) 뒤 월드 진입 — 진입 씬은 깨끗하고 인스턴스된 `props/prop.tscn`에 method 트랙·`/root` 트랙 경로 ② FULL `probe_scene(hub)` ③ 인스턴스 사슬 깊이 9 | ① 부팅 `loaded`, 진입 시 인스턴스화 **전** `REF_ENTRY_SCENE_FAILED`(`reason = scene_rules`, `details.codes` ⊇ {METHOD_TRACK, PATH_ESCAPE}, `instance_path = PropA`), 표지 0, 허브 노드 잔존 0 ② 바깥 씬의 `rule_issues`에 하위 씬 위반이 `instance_path`와 함께 ③ 깊이 9에서 `SECURITY_SCENE_FORBIDDEN_PROPERTY`(`what = instance depth`), 멈춤 없음(I-8) |
| MT-193 | **가져온 모델(AR3-102, E-16)** `scenes_glb/glb_world` 허브가 ① `rigged.glb`(Skeleton3D·Skin·AnimationPlayer 회전 트랙 `Skeleton3D:<뼈>`) ② `camera_light.glb`(Camera3D·DirectionalLight3D)를 인스턴스 | ① B·B*·F·R 모두 문제 0(오탐 없음 — 뼈 이름 트랙 경로를 속성으로 보지 않음) ② B·B* 문제 0(속을 못 봄 — `get_dependencies() == []`), F `SECURITY_SCENE_FORBIDDEN_TYPE`(Camera3D·DirectionalLight3D — `camera_light.glb` 직접 검사 결과와 허브 재귀의 `instance_path` 결과 둘 다), R 진입 시 인스턴스화 전 `REF_ENTRY_SCENE_FAILED` |
| MT-194 | **모듈 폴더 복사(AR3-101 ③, E-15 재현)** — `tests/unit/tools/test_module_cli.gd`(하위 프로세스·외부 타임아웃): 임시 프로젝트에 `manifest_cases/sky_garden_min`(씬 머리·`ext_resource`에 uid 있음)을 두고 `cp -R` + 경로만 바꿔 `sky_copy`를 만든 뒤 `--import` → `check_modules.sh --all` / 이어서 `strip_module_uids.py modules/sky_copy --rename-from sky_garden_min` → `--import` → 다시 검사 | 복사 직후(**v0.6 기대값 정정 — ARCH_REVIEW §7 V1-E3·AR3-203**: v0.5의 "둘 다"는 실측과 달랐다): 가져오기 로그 `UID duplicate detected` ≥ 1(이 견본 2 — 머리 uid가 있는 씬 2개), **두 모듈 중 정확히 한쪽**에만 `SECURITY_SCENE_UID_MISMATCH`(겹친 uid는 스캔 순서상 뒤 경로가 가져가므로 **앞** 경로 모듈의 참조가 다른 쪽을 가리킴 — 이 견본 이름이면 복사본 `sky_copy`가 원본을 가리킴, V1-E3. 테스트는 "정확히 한 모듈"을 단언하고 어느 쪽인지는 기록만 — 스캔 순서가 플랫폼마다 다를 수 있다), `layer_check` `uid-duplicate` = 겹친 파일 수 × 2(**v0.7.7 — N-M16 실측**: 이 견본 6 = 머리 uid 씬 2 + 가져온 썸네일 1 → × 2. 정본 예 4는 겹친 파일이 둘일 때) / uid를 끊은 뒤: **이미 한 번 가져온 사본을 끊은 뒤 첫 `--import`는 가져온 자산에 대해 편집기 파일 캐시의 옛 uid로 겹침 경고를 한 번 더 내고 새 uid를 붙인다 — 그다음부터 0**(시험은 두 번 가져온 뒤) 경고 0, 두 모듈 문제 0·`loaded`, 원본의 uid가 원본 파일로 풀림 |
| MT-195 | **`ext_resource` 글자 변형 — 판정 재료 = 엔진 출력**(v0.6, ARCH_REVIEW §7 AR3-201 — V1-E1 #3~#8의 모듈 쪽 회귀 고정) `scenes_uid/text_variants`(builtin): 씬 6개가 각각 `uid_victim/victim_screen.tscn`을 다른 글자로 가리킴 — ① `path="uid://<victim uid>"`(uid 칸 없음) ② 상대 `path="../../../uid_victim/victim_screen.tscn"`(uid 없음) ③ 공백 `uid = "<victim>" path = "…/prop.tscn"` ④ 여러 줄 태그(uid = victim, path = 자기 `prop.tscn`) ⑤ uid 칸 2개(앞 = 자기 `prop.tscn`, 뒤 = victim) ⑥ path 칸 2개(uid 없음, 앞 = 자기, 뒤 = victim) / 대조 `scenes_uid/text_variants_ok`(②~⑥ 꼴이 모두 자기 `prop.tscn`) — `release`·`debug` 부팅 + FULL | 씬별 코드 집합(실제 대상 = victim — Godot가 실제로 인스턴스하는 파일): ① {`SECURITY_SCENE_UID_MISMATCH`(한 조각 꼴 — 언제나), `SECURITY_SCENE_EXTERNAL_DEPENDENCY`} ② {`EXTERNAL_DEPENDENCY`} ③·④·⑤ {`UID_MISMATCH`, `EXTERNAL_DEPENDENCY`} ⑥ {`EXTERNAL_DEPENDENCY`} → `quarantined`(두 프로필 — B ①), FULL F·R 재귀의 `instance_of`도 victim, 로드 0·표지 0 / 대조 문제 0·`loaded`(뒤 값·정규화를 엔진이 처리 — 오탐 0) |

**H. JSON 엄격성** (DATA_MODEL R-2·R-6·§1.3)

| ID | 픽스처 `modules_text/json/` | 기대 |
|---|---|---|
| MT-100 | 중복 키(최상위·중첩·배열 안 객체·이스케이프 `"g\"h"`·`"a"`/`"a"`) | `JSON_DUPLICATE_KEY`, 첫 줄·중복 줄(1부터) |
| MT-101 | 끝 쉼표(객체·배열) | `JSON_TRAILING_COMMA` × 2 |
| MT-102 | int 필드 `1.5` / `3.0` / `1e2` / `2147483648` | `*_NOT_INTEGER` / 통과(3) / 통과(100) / `*_NOT_INTEGER` |
| MT-103 | BOM | `JSON_BOM` |
| MT-104 | `//` 주석 | `JSON_PARSE_ERROR`(Godot 거부, E-7) |
| MT-105 | `tricky_strings.json`(문자열 안 `},]`, `\\`, `"`, 한글) | 문제 0(오탐 없음) |
| MT-106 | 깊이 65 / 앞자리 0 `01` | `JSON_DEPTH_EXCEEDED` / `JSON_NONSTANDARD_NUMBER` |
| MT-107 | 스테이지 513 KiB | `SIZE_FILE_TOO_LARGE`, 파서 호출 0(가짜 소스로 확인) |
| MT-108 | 프로필 행렬: (builtin·릴리스) 어휘 생략 / (builtin·디버그) 수행 / (external) 수행 / CLI 수행 | MT-056 픽스처의 `JSON_DUPLICATE_KEY`가 각각 없음/있음/있음/있음 |
| MT-109 | 퍼즈: 무작위 바이트 200개·잘린 파일·깊은 배열 | 검증기가 멈추지 않음, 모듈 `quarantined`, 다음 모듈 정상(I-8) |

**I. 풀이 가능성** (D-021, REQ-WORLD-903, REQ-TEST-902)

| ID | 픽스처 `solvability/` | 기대 |
|---|---|---|
| MT-110 | 정상 해답(성공 3별·실패 기대 해답 1개) | 문제 0 |
| MT-111 | `expect.success=true`인데 물에 빠짐 | `STAGE_SOLUTION_FAILED`(`details.failure_code = fell_water`) |
| MT-112 | 별 기대 3, 실제 2 | `STAGE_SOLUTION_STARS_MISMATCH` |
| MT-113 | 3별 기대 해답 없음 | `STAGE_NO_THREE_STAR_SOLUTION`(B) |
| MT-114 | 모든 성공 해답 블록 수 > `par.blocks` / 최선 해답 < par | `STAGE_PAR_MISMATCH` / `STAGE_PAR_LOOSE`(경고) |
| MT-115 | 실패 기대 해답의 `failure_code` 다름 / 실패 기대인데 성공 | `STAGE_SOLUTION_WRONG_FAILURE` / `STAGE_SOLUTION_UNEXPECTED_SUCCESS` |
| MT-116 | 해답이 팔레트 밖 블록 사용 | `STAGE_PROGRAM_INVALID`(`block_not_in_palette`), 실행 안 함 |
| MT-117 | 시작 칸이 `reach` 목표이고 다른 목표 없음 | `STAGE_GOALS_PRESATISFIED`(B, 실행 없이) |
| MT-118 | `repeat_forever` 해답이 목표 못 채우고 한도 도달 / 같은 자리를 맴돎 | `STAGE_SOLUTION_FAILED`(`step_limit`·`command_limit` / `endless_loop`, CODING_ENGINE §7.2) |
| MT-119 | `StageSolutionChecker`에 대역 러너(`tests/support/flaky_headless_runner.gd`)를 주입 — 두 번째 실행에서 다른 이벤트 | `STAGE_SOLUTION_NONDETERMINISTIC` |
| MT-120 | 실제 4개 모듈 | `test_reference_solutions.gd`의 케이스 수 = 전체 스테이지 수(새 스테이지 자동 포함) |

**J. 로컬라이즈 완전성** (REQ-L10N-001·002·901·902)

| ID | 픽스처(패치 `locale_cases.json`) | 기대 |
|---|---|---|
| MT-130 | `en`에서 `…stage.s02.hint.3` 제거 | `LOC_MISSING_KEY`(E) + `LOC_KEY_SET_MISMATCH` |
| MT-131 | `ko`에만 참조 안 되는 여분 키 | `LOC_KEY_SET_MISMATCH` |
| MT-132 | `{count}` vs `{num}` | `LOC_PLACEHOLDER_MISMATCH`(F) |
| MT-133 | 문장에 `https://` — builtin / external | `LOC_URL_IN_TEXT` 경고 / 오류 |
| MT-134 | `locales/en.json`의 `locale: "ko"` / `namespace: "core"` | `LOC_LOCALE_FILE_MISMATCH` / `LOC_NAMESPACE_MISMATCH` |
| MT-135 | 추가 로케일 `ja`(일부 키만) | `LOC_MISSING_KEY` 경고만, `loaded` |
| MT-136 | `{0}` 자리표시자, 빈 문장, 2,001자 | `LOC_BAD_PLACEHOLDER`, `LOC_EMPTY_MESSAGE`, `LOC_MESSAGE_TOO_LONG` |
| MT-137 | 프리셋 변수 `label_key: core.var.nope`(Core에 없음) | `LOC_MISSING_KEY`(core 키) |

**K. 메커닉·스테이지 구조** (REQ-MOD-042·902)

| ID | 픽스처(`stage_cases.json`) | 기대 |
|---|---|---|
| MT-140 | legend에 없는 글자 `L` / 엔티티 `type: "lava"` | `STAGE_UNKNOWN_LEGEND_CHAR` / `STAGE_UNKNOWN_MECHANIC` |
| MT-141 | `bridge`를 `ground` 위에 | `STAGE_ENTITY_TILE_NOT_ALLOWED` |
| MT-142 | 스위치 `links`가 `gem`을 가리킴 | `STAGE_BAD_LINK` |
| MT-143 | 행 길이 4(w=5), 엔티티 `[7,1]`(보드 밖), 한 칸에 둘 | `STAGE_BOARD_SHAPE`, `STAGE_CELL_OUT_OF_BOARD`, `STAGE_CELL_OCCUPIED` |
| MT-144 | `collect_all gem`인데 보석 0 / `deliver`가 문을 가리킴 | `STAGE_GOAL_INVALID` × 2 |
| MT-145 | 팔레트에 `teleport` / `max_blocks` < `par.blocks` / 힌트 레벨 1·3 | `STAGE_PALETTE_INVALID` × 2, `STAGE_HINTS_INVALID` |
| MT-146 | `timed_platform`(DATA_MODEL §6.4 확정 범위 `period` 2~8·`solid_ticks` 1~`period`−1·`phase` 0~`period`−1): `solid_ticks: 0` / `phase: -1` / **`period: 4, solid_ticks: 4`(늘 있음 — 퇴화 발판)** / **`state: "solid"` 지정(파생 상태)** / 시작 칸이 틱 0에 `gone`인 발판 | `STAGE_BAD_ENTITY_PARAM` × 3, `STAGE_BAD_ENTITY_STATE`, `STAGE_ACTOR_START_INVALID` (§3.9 TPV-2·3·5) |
| MT-147 | `learning.level: 1`인데 팔레트에 `repeat_times`(L2) / `max_functions: 1`인데 함수 블록 없음 | `STAGE_PALETTE_INVALID` / `STAGE_PALETTE_INCONSISTENT` 경고 |
| MT-148 | 액터 시작 칸에 `coin` | `STAGE_CELL_OCCUPIED` |
| MT-149 | `fuel_cell`이 있고 `resource_rules: null` / `execution_limits.max_steps: 30000` | `STAGE_RESOURCE_RULES_INVALID` / `STAGE_LIMITS_INVALID` |

**L. 격리·보고·저장** (REQ-MOD-046·905, SV-1~7)

| ID | 픽스처 | 기대 |
|---|---|---|
| MT-150 | 실제 4개 + `resources_missing/` 하나 | 4개 `loaded`, 1개 `quarantined`, 부팅이 메인 메뉴까지 감, 보고 파일 생성(REQ-MOD-046) |
| MT-151 | 10개 스테이지 중 1개만 깨진 모듈 | 모듈 전체 `quarantined`, 그 모듈 스테이지·키 등록 0(I-2·I-4) |
| MT-152 | 저장에 미설치 모듈 진행·초안·꾸미기 | 부팅 → 저장 왕복 후 바이트 보존, 월드맵 "resting" 카드, 별 총계 유지(SV-1~3) |
| MT-153 | W2가 `world_completed: adventure_island`, W1 없음 | W2 열림, `UnlockStatus.assumed`에 조건, `REF_UNLOCK_TARGET_MISSING` 경고 / 저장에 W1 기록 있으면 기록으로 판정 · (v0.7.18) `hub.collectibles[i].visible_when`이 없는 모듈의 스테이지를 가리킴 = 같은 `REF_UNLOCK_TARGET_MISSING` 경고(충족 간주 → 보임) |
| MT-154 | 보고서 | `boko.module_report` v1 스키마, 줄 번호 1부터, 정렬 규칙 P-6, 같은 입력 두 번 → 같은 바이트(시각 제외) |
| MT-155 | 빈 `modules/` | 부팅 성공, 월드 0, 월드맵 빈 상태 |
| MT-156 | 진입 시 마커 없음(MT-046) | 월드맵 복귀, `unavailable`, `REF_ENTRY_SCENE_FAILED` 보고 추가, 저장 쓰기 0 |
| MT-157 | `progression/`: 스테이지 잠금 순환 | `WORLD_UNREACHABLE_CONTENT`(F) |
| MT-158 | 검증 함수 안 강제 런타임 오류(테스트 훅) | `CORE_VALIDATOR_FAULT`, 다음 모듈 정상(I-8) |

**M. CLI·리허설** (REQ-MOD-016·047·048, REQ-PROC-154)

| ID | 절차 | 기대 |
|---|---|---|
| MT-160 | `--module manifest_cases/sky_garden_min --format text` / `--format json --out` | 사람용 출력·표식 줄 PASS / 보고서가 `boko.module_report`로 파싱 |
| MT-161 | 오류 모듈 / 강제 타임아웃(무한 대기 스크립트로 감싼 실행) | 종료 1·FAIL 표식 / 감싸기 판정 FAIL(M1·M3) |
| MT-162 | 같은 픽스처를 부팅(`BOOT`)과 CLI `--profile boot`로 | 문제 목록 동일(P-1 패리티) |
| MT-163 | `--source raw --trust builtin --module res://docs/module-system/examples/<예제>`(v0.7.10 Queen D-095 E-4 — raw 루트의 기본 출처 신뢰는 external이라 그대로면 예제 manifest의 `trust_level: builtin`이 `SECURITY_TRUST_ESCALATION`이 된다) + 사본 동일성 | `sky_garden` PASS, `invalid/*`가 §13.3 표의 코드로 실패(`LOC_URL_IN_TEXT`는 builtin 기준 경고), `rehearsal/sky_garden` = 예제(예제 쪽 파일 목록 기준 바이트 동일 — 견본 쪽에 더 있어도 되는 것은 `*.import`뿐, E-5) |
| MT-164 | `--list-codes` | §3.4 코드 157개 + 런타임 5개 |
| MT-165 | (v0.7.10 새 — 사용자 결정 OD-27 (c) D-093 · Queen D-095 E-16) `--export-schema <임시 폴더>` 두 번 + 저장소 사본 대조 + 구조 검사 | ① 두 번 낸 4파일(`manifest`·`world`·`stage`·`locale`의 `.schema.json`)이 바이트 같음(결정성 — 키 정렬·LF·끝 줄바꿈 하나) ② 저장소 `docs/module-system/schema/*.schema.json` = 다시 낸 결과와 바이트 같음(손 편집 0 — 생성물, §13.1) ③ `res://modules`를 열거한 모든 모듈(P5 게이트 = 4개) + 예제 `sky_garden`의 manifest·world·stages·locales 문서가 그 스키마의 구조 규칙(type·required·enum·pattern·properties — 시험 안의 최소 해석기)으로 위반 0 ④ 네 파일 머리 `$schema` = JSON Schema draft 2020-12 메타 스키마 |
| MT-170 | 리허설 **비교기** 시험(§10.3 G-3 — v0.7.10 Queen D-095 E-6: 시험 안에서 전체 시험을 다시 돌리지 않는다) — 작은 입력(전·후 모듈 보고서·GdUnit XML·작업 트리 상태의 쌍) | 같은 결과 + 월드 +1 = `PLUG_REHEARSAL RESULT: PASS` / 기존 모듈 보고 항목 하나 다름 = FAIL(`diffs` ≥ 1) / 월드 수가 +1이 아님 = FAIL / 기존 testcase 결과 하나 다름 = FAIL / 작업 트리에 `modules/sky_garden/` 밖 변경 = FAIL. **실제 리허설 = 게이트 실행의 리허설 단계**(그 표식 줄을 C9가 판정) |
| MT-171 | `check_core_untouched.sh`(G-1) — 모듈만 추가한 커밋 / `core/` 한 줄 바꾼 커밋 / 기존 모듈 수정 커밋 / 빈 diff · 같은 함수에 `--modify`(G-1′, v0.7.10 — 새 ID 아님) — 기존 모듈만 고친 커밋 / 새 모듈 추가 / 모듈 삭제 / `core/` 한 줄 | PASS / FAIL / FAIL / FAIL · PASS / FAIL / FAIL / FAIL · (v0.7.15 P5-I2 RA-04, 같은 함수 — 새 ID 아님) `--merge` 두 점: 깨끗한 병합 / 병합 커밋 안 core 편집 / 병합 커밋이 새 모듈 manifest 지움 / G-1′ 병합 커밋 안 docs 편집 = PASS / FAIL / FAIL / FAIL · `--list` first-parent: 선언된 add·modify 병합 + 작업자 동기화 병합 / 같은 고침을 일반 커밋으로 / 동기화 병합이 modules/를 따로 고침 / 선언 안 된 커밋을 실어 온 동기화 병합 = PASS / FAIL / FAIL / FAIL(임시 git 저장소의 견본 커밋 — 하위 프로세스·외부 타임아웃) |

**개수**: A 9 · B 28(MT-011~021의 11개 포함) · C 9 · D 8 · E 8 · F 10 · G 20 · **G′ 16** · H 10 · I 11 · J 8 · K 10 · L 9 · M 8 = **164케이스**. 원문 §14 Module Test 6항목은 A~F(72케이스)가 담당한다. (수정 라운드 1: 케이스 ID 추가 없음 — MT-146에 견본 2개(늘 있는 발판, `state` 지정)를 더했을 뿐 합계는 147 그대로. **수정 라운드 2(v0.4): G′ MT-180~MT-190 11개 추가 → 158** / **수정 라운드 2-보충(v0.5): G′ MT-191~MT-194 4개 추가 → 162**(AR3-101·102) / **좁은 재검증 V1(v0.6): G′ MT-195 1개 추가 → 163**(AR3-201) / **Phase 5 착수 계약(v0.7.10): M MT-165 1개 추가 → 164**(JSON Schema 내보내기 — OD-27 (c), Queen D-095 E-16) — TEST_PLAN §2.4·R4 합계가 이 값을 따른다.)

**P6 경우(v0.7.18 — Queen D-111, 새 ID 없음)**: `hub.collectibles`(DATA_MODEL §8.2.2) 검사는 **새 MT ID를 만들지 않고** 같은 코드를 보는 기존 행(MT-046·048·054·055·153)에 경우를 덧붙였다 — 계획 ID 추출기(`tools/ci/extract_planned_tests.py` `MT_P5 = range(160, 172)`)는 그 밖 MT 번호를 P4로 읽어 `--phase 5` 필수가 되기 때문이다(시험 = 각 행의 기존 시험 함수에 경우 추가 — P6-PR). 케이스 수 164 그대로.

---

## 13. BoKo Creator SDK로 가는 길 (원문 §7 끝)

관련 REQ: REQ-MOD-047, REQ-ARCH-001, REQ-SAFE-801·901·902

### 13.1 v1이 미리 깔아 두는 것

| 기반 | v1 산출물 | 위치 | Phase | 상태 |
|---|---|---|---|---|
| 스키마 문서 | 필드 표·예시(정본) + 규칙·오류 코드 | `DATA_MODEL.md` + 이 문서 §3.4 | P0 | 작성됨 |
| 검증 도구 | 게임과 같은 검증 코드의 headless CLI, 사람용·JSON 출력, 표식 줄 판정 | `tools/module_validator/` | P1(manifest·world) → P5(FULL) | 설계됨(§9) |
| 안정된 오류 코드 | 코드 이름·뜻을 바꾸지 않음, `--list-codes` | §3.4 | P5 | 설계됨 |
| 안정된 보고 형식 | `boko.module_report` v1(외부 도구가 읽음) | DATA_MODEL v0.3 §13(DMP-2 반영됨) | P1 | 정본 확정 |
| 외부 모듈 형식 | external 모듈을 **v1 manifest 그대로** 쓰는 법과 미래 확장 지점(R2-021) | 이 문서 §13.2.1 | P0 | 작성됨 |
| 예제·템플릿 | 정상 예제 1 + 잘못된 예 3(이유·기대 코드) | `docs/module-system/examples/` | P0 | **작성·대조됨(§13.3)** |
| 미리보기 | 한 월드만 켜고 실행 | `--only-module`(§8.1) | P4 | 설계됨 |
| **JSON Schema 내보내기** | **한다(Should, P5)** — `validate_modules.gd -- --export-schema <dir>`가 같은 규칙 표에서 manifest·world·stage·locale의 JSON Schema(draft 2020-12)를 **생성**. 구조(필드·타입·필수·enum·정규식)만 담고 파일 사이 규칙(참조·완전성·풀이 가능성)은 담지 못하므로 **정본은 검증기**이고 스키마는 편집기 자동 완성용 참고물. 손으로 고치지 않는다. 시험 = MT-165(v0.7.10 — 결정성·저장소 사본 = 재생성·모듈과 예제 구조 통과·draft 2020-12 머리). 도구(`tools/module_validator/**`)·생성물(`docs/`)이라 콘텐츠 PR이 아니라 Core 쪽 PR. **구현(P5-V)**: 생성기 = `tools/module_validator/module_schema_export.gd` — 필드 이름 = 각 파서의 알려진 키 목록, enum·범위 = 파서·규칙 상수, 정규식 = 식별자 판정 함수와 같은 규칙(셋 다 시험이 대조), `$defs` 공용 정의(NsId·로컬라이즈 키·SemVer·잠금 조건·보상·프로그램 …). **Core 데이터 파일(블록·메커닉·자산 키·presets 값 목록)과 Core 버전 글자는 넣지 않는다** — 다른 작업이 그 파일을 바꿔도 사본이 낡지 않게. 모르는 키는 검증기처럼 막지 않는다(경고 규칙 R-5) — 예외 = 검증기가 오류로 보는 `execution_limits`의 모르는 키·`resource_rules`의 모르는 자원. 다시 내기: `godot --headless --path . --script res://tools/module_validator/validate_modules.gd -- --export-schema res://docs/module-system/schema` | `docs/module-system/schema/*.schema.json`(생성물) | P5 | **결정 — 사용자 D-093**(OD-27 (c) "P5") · 구현됨(P5-V) |

v1은 **게임 안 콘텐츠 편집기를 만들지 않는다**(원문은 "기반"을 요구). SDK의 첫 형태는 "저장소를 열고 → 예제를 복사하고 → CLI로 검증하고 → `--only-module`로 미리 보는" 흐름이며, 이 문서 §10이 그 사용 설명서다.

### 13.2 향후 external 모듈 배포 정책 초안 (v1 범위 밖 — 결정 아님)

| # | 초안 | 이유 |
|---|---|---|
| X-1 | 위치는 `user://modules/<module_id>/`뿐. 게임 안 다운로드·스토어·링크 없음(D-023). 보호자가 폴더에 넣는다. 설정 > 보호자 > "추가 섬 허용"(기본 꺼짐)이 켜져 있을 때만 그 소스를 스캔 | 오프라인·보호자 통제 |
| X-2 | **데이터 + 스크립트 없는 텍스트 허브 씬 하나**: JSON + PNG/WebP/JPG + glTF/GLB + OGG/WAV(런타임 로더로 읽음 — `user://`에는 가져오기 단계가 없다). 씬은 manifest `entry_scene`이 가리키는 **텍스트 `.tscn`** 하나(필요하면 스테이지 배경 씬도 같은 규칙) — 스크립트·내장 스크립트 없음, 외부 의존은 Core 공개 리소스(`asset_keys` `module_scene_dependency: true`)뿐, 노드는 내장 메시·`Marker3D`. `.scn`·`.tres`·`.res`(바이너리·리소스 파일)·스크립트 금지. 모듈 그림·모델·소리는 씬 의존으로 쓰지 않고 데이터 필드(AssetRef)로 Core가 런타임 로더로 붙인다. 허브 씬은 Creator SDK가 배치 데이터에서 **생성**하는 것을 기본으로 한다(§13.2.1) | 로드 = 코드 실행 위험(E-1~E-3)을 텍스트 검사 + 의존 제한으로 차단하면서 **v1 manifest·검증 규칙을 그대로** 쓴다(R2-021) |
| X-3 | 더 엄격한 한도: 모듈 32 MiB·파일 512개·텍스처 1024 px·오디오 길이 상한 | 저사양·자원 고갈 |
| X-4 | 부팅 검증은 언제나 엄격 모드(`B*` 전부), 격리 규칙 동일. URL은 오류 | CI 보증 없음 |
| X-5 | `module_id` 충돌 방지: external은 제작자 접두(`<creator>_<name>`) 권장 — 나중에 같은 이름의 builtin이 나오면 external이 격리되기 때문(DATA_MODEL §2.3) | 업데이트 뒤 아이의 섬이 사라지는 일 줄이기 |
| X-6 | 무결성: 선택 파일 `files.sha256`(파일별 해시)로 복사 누락 감지. 서명·인증서는 네트워크·PKI가 필요해 v1 이후에도 보류 | 반쯤 복사된 모듈 |
| X-7 | 콘텐츠 적합성(REQ-SAFE-802 체크리스트)은 제작자가 manifest에 자기 선언(`content_review` 필드 — DATA_MODEL 후속), 보호자 화면에 표시 | 아이 안전 |
| X-8 | 진행 저장은 같은 슬롯·NsId 키. 모듈을 지워도 기록 보존(SV-1) | 다시 넣으면 돌아옴 |
| X-9 | 스크립트는 **샌드박스(또는 동등한 격리)가 생기기 전까지** 어떤 형태로도 실행하지 않는다(ADR-0006) | GDScript 샌드박스 없음 |

#### 13.2.1 external 모듈을 v1 manifest로 표현하기 — Creator SDK "기반"의 형식 (R2-021)

원문 §7 끝 「향후 BoKo Creator SDK 또는 외부 콘텐츠 제작 도구로 확장할 수 있는 기반」이 builtin 전용으로 굳지 않도록, **외부 제작자가 쓸 형식은 v1 스키마(DATA_MODEL v0.3 §7·§8·§9) 그대로**로 정한다. 새 필드 없이 다음 값으로 표현된다:

```json
{
  "format": "boko.manifest", "schema_version": 1,
  "module_id": "pip_starlake", "module_version": "1.0.0", "minimum_core_version": "0.1.0",
  "display_name": "pip_starlake.world.name", "description": "pip_starlake.world.description",
  "thumbnail": "assets/ui/thumbnail.png",
  "entry_scene": "scenes/hub.tscn",
  "stage_list": ["pip_starlake.s01"], "dependencies": [],
  "learning_categories": ["sequencing"], "supported_locales": ["ko", "en"],
  "content_kind": "world", "trust_level": "external", "scripts": []
}
```

| 필드 | external 값 | v1 검증기가 이미 하는 일(코드) |
|---|---|---|
| 원문 11필드 | builtin과 같다 | 같은 규칙 전부(§3.4) |
| `trust_level` | `"external"`(선언 — 생략해도 출처 `user://modules`가 external로 정함) | `builtin` 선언 → `SECURITY_TRUST_ESCALATION` |
| `scripts` | `[]`, `.gd` 0개 | 있으면 `SECURITY_SCRIPT_IN_EXTERNAL`, 파일은 `load()`조차 안 함(S-1) |
| `entry_scene` | 스크립트 없는 **텍스트** `.tscn`(X-2) | `.scn` → `SECURITY_EXTERNAL_BINARY_RESOURCE`, 스크립트 참조 → `SECURITY_SCENE_HAS_SCRIPT`(텍스트 검사가 로드보다 먼저, P-9), 모듈 밖 의존 → `SECURITY_SCENE_EXTERNAL_DEPENDENCY` |
| `content_kind` | `"world"` | v1은 `world`만(DATA_MODEL §9.2 — 이 필드가 "향후 `asset_pack` 등" 확장 자리) |
| 로케일 | `ko`·`en` 필수, URL 금지 | `LOC_REQUIRED_LOCALE_MISSING`, `LOC_URL_IN_TEXT`(external은 오류) |

검증 경로도 v1에 이미 있다: `validate_modules.gd -- --module <dir> --trust external --source raw`(§9.2)가 external 규칙으로 검사하고, 테스트 MT-037·MT-087·MT-089·MT-133이 external 쪽 규칙을 고정한다. 그래서 PRD 부록 D #12("향후 콘텐츠 제작 도구로 확장할 수 있는 구조")는 REQ-PROC-152(모듈 검증 테스트)에 더해 **"이 절의 external 형식이 v1 스키마·검증기로 표현·검사된다(리뷰)"**로 판정할 수 있다(§14.5 PRD 메모).

**미래 확장 지점**(v1 동작은 바꾸지 않는다 — 열 때 ADR·DATA_MODEL 개정):

| # | 지점 | 열면 생기는 것 | 호환 방식 |
|---|---|---|---|
| XP-1 | 모듈 소스 `UserModuleSource("user://modules")`(ARCHITECTURE §5.5 `ModuleSourcePort` 구현 하나 추가) | external 소스 스캔(X-1 보호자 설정) | Core 다른 코드 변경 없음 — 소스 목록에 하나 추가 |
| XP-2 | `AssetLoaderPort` 런타임 로더(`Image.load_from_file`·`GLTFDocument`·`AudioStreamOggVorbis.load_from_file`) | `user://` 자산을 가져오기 단계 없이 표시 | 포트 구현만 추가(ARCHITECTURE §5.9) |
| XP-3 | 데이터 허브 — `entry_scene` 대신 Core 공용 허브 템플릿 + 배치 데이터(`hub_layout`) | 씬 파일 없는 external 모듈 | manifest `schema_version` 2에서 `entry_scene` **또는** `hub_layout` 중 하나 필수로(§9.2 개정, 순차 마이그레이션 — 기존 v1 모듈은 그대로 유효). v1 동안은 SDK가 같은 배치 데이터에서 X-2 텍스트 씬을 **생성**하므로 형식이 갈라지지 않는다. DATA_MODEL에 자리 예약을 제안(DMP-14) |
| XP-4 | `content_kind: asset_pack` | 공유 자산 모듈 | DATA_MODEL §9.2가 이미 확장 자리로 둠, 의존 자산 키 규칙은 ADR(§5.4) |
| XP-5 | `content_review`(X-7)·`files.sha256`(X-6) | 보호자 표시·무결성 | 선택 필드 추가(`schema_version` 유지, R-5 알 수 없는 키는 경고라 옛 Core도 읽음) |

### 13.3 예제 모듈과 DATA_MODEL 대조 결과 (실행 기록)

**스크립트 대조** — `python3 -I <scratchpad>/B2/py/check_examples.py docs/architecture/DATA_MODEL.md docs/module-system/examples` (2026-11-28, Python 3.14.6). 스크립트는 DATA_MODEL의 필드 표(§9.2 manifest **19필드·필수 13**, §8.2 world **17·9**, §7.2 stage **25·13**, §3.3 locale **5·5**)를 **문서에서 직접 읽어** 필수 필드·타입(정수·null 허용 포함)을 대조하고, 그 위에 ID 규칙(§2.1), 어휘 검사(중복 키·끝 쉼표·비표준 숫자, `lex.gd`의 Python 이식), AssetRef·파일 존재, 미션↔스테이지, 보드·메커닉(BRIEF §5·DATA_MODEL §6.4), 팔레트·힌트·기준 해답 구조, 로케일 완전성(§3.8), 허브 씬 마커·스크립트 텍스트 검사를 한다. 블록 ID·레벨 기준은 B1의 `docs/coding-system/blocks.catalog.json`(30블록 — 스크립트가 BRIEF §4 목록과 **동일함을 확인**)이고, 팔레트 최고 레벨 ≤ `learning.level`(CODING_ENGINE §2.8)과 `STAGE_GOALS_PRESATISFIED`(단순형)도 본다.

| 대상 | 결과 | 기대 코드 적중 | 비고 |
|---|---|---|---|
| `sky_garden` | **오류 0**, 경고 1 | — | 경고 `REF_UNLOCK_TARGET_MISSING`(단독 검사라 `adventure_island`가 없음 — 정상) |
| `invalid/01_manifest_lexical` | 오류 4 | **4/4** (`JSON_TRAILING_COMMA` 줄 10, `JSON_DUPLICATE_KEY` 줄 5·14, `MANIFEST_MISSING_FIELD` `$.entry_scene`, `VERSION_BAD_SEMVER`) | 여분: 위 경고 |
| `invalid/02_stage_rules` | 오류 7 | **6/6** (B 단계 코드) | 여분: 연쇄 `STAGE_GOAL_INVALID`(보석이 보드 밖이라 목표 대상 0개 — 설계대로). `STAGE_SOLUTION_FAILED`는 실행 엔진이 필요해 **미실측**(재대조 RC-3: R1 독립 시뮬레이터로는 `fell_water` 확인 — 엔진 실측은 아직) |
| `invalid/03_locale_and_hooks` | 오류 7, 경고 2 | **7/7** | `LOC_URL_IN_TEXT`는 builtin 기준 경고로 셈 |
| 판정 | `CHECK_EXAMPLES RESULT: PASS` (exit 0) | | |

대조 중 발견해 고친 것: 첫 실행에서 스크립트가 DATA_MODEL 표의 `Program\|null` 같은 **이스케이프된 `|`**를 열 구분자로 잘못 읽어 null 허용 필드를 오류로 보고했다 → 파서를 고쳐 다시 돌렸다(예제 데이터는 바꾸지 않음). 또 `world.map.map_anchor`처럼 **타입 열에는 null이 없고 기본값이 `null`**인 필드가 있어 R-7("null 허용이 없는 필드에 null은 오류")과 충돌할 여지가 있다 → 스크립트는 "기본값 null = null 허용"으로 해석했고 DATA_MODEL 변경 제안 DMP-12로 올렸다(DATA_MODEL v0.3 §1.2 R-7에 반영됨).

**Godot 4.7.2 실측(E-11)** — 예제를 스크래치 프로젝트의 `res://modules/sky_garden/`으로 복사해 `--import` 후 `res://e6.gd` 실행:

| 확인 | 결과 |
|---|---|
| `ResourceLoader.list_directory("res://modules/sky_garden")` | `assets/`, `locales/`, `manifest.json`, `scenes/`, `stages/`, `world.json` |
| `get_dependencies("scenes/hub.tscn")` | `[]` — 외부 의존·스크립트 없음 |
| 허브 씬 | `can_instantiate()=true`, 노드 `SkyGardenHub:Node3D`, `Ground:MeshInstance3D`, `PlayerSpawn:Marker3D`, `NpcPoppy:Marker3D`, `MissionBoard:Marker3D` — world.json이 가리키는 마커 3개가 모두 있고 유일 |
| 썸네일 | `ResourceLoader.exists=true`, `CompressedTexture2D`로 가져와짐 |
| 정상 JSON 6개 | `JSON.parse` 오류 0, 어휘 검사(`lex.gd`) 문제 0 |
| `invalid/01` manifest | **`JSON.parse` 오류 0**(Godot가 받아 줌) — `module_version`은 조용히 `"0.2.0"`이 됨. 어휘 검사는 끝 쉼표(줄 10)·중복 키(줄 14)를 보고 → §3.5 별도 검사가 필요하다는 직접 증거 |

**대조하지 못한 것(정직하게, 최초 작성 때)**: Core 자산 키의 존재(`core.rig.npc_basic` — `asset_keys.json`이 아직 없어 형식만), 블록 파라미터 범위(`blocks.json` 값은 B1), 기준 해답의 실제 실행 결과·별점(실행 엔진 Phase 3), `camera_preset`·`tile_style` 목록(UI_UX_SPEC 미작성 — enum 형식만).

**재대조 — DATA_MODEL v0.3 기준 (수정 라운드 1, F5, 2026-11-28)**. 예제 파일은 **하나도 바꾸지 않았다**(바꿀 필요가 없었다).

| # | 실행 | 결과 |
|---|---|---|
| RC-1 | 원 작성자 스크립트 재실행: `python3 -I <scratchpad>/B2/py/check_examples.py docs/architecture/DATA_MODEL.md docs/module-system/examples` | `CHECK_EXAMPLES RESULT: PASS`. DATA_MODEL v0.3 표를 다시 읽은 필드 수는 위와 같음(manifest 19·13, world 17·9, stage 25·13, locale 5·5). `sky_garden` 오류 0·경고 1(`REF_UNLOCK_TARGET_MISSING`), `invalid/01` 4/4, `invalid/02` 6/6(B 단계), `invalid/03` 7/7 — 최초 결과와 같다 |
| RC-2 | v0.3에서 새로 생긴 규칙 대조(새 스크립트): `python3 -I <scratchpad>/F5/check_v03.py docs/architecture/DATA_MODEL.md docs/module-system/examples` — DATA_MODEL §7.12의 `presets.json` 블록을 문서에서 읽어 값 목록 대조, §9.2·§8.2·§8.2.2·§7.2·§7.6·§7.12 표 밖 키 검사, `timed_platform` 확정 범위 행·TP-6 문장 확인 | `CHECK_V03 RESULT: PASS`(24항목): 모든 키가 v0.3 표 안, `camera_preset: iso_default` ∈ `board_camera`, 허브 `follow_default` ∈ `hub_camera`, `tile_style: grass` ∈ `tile_style`, `map_anchor: null`(R-7 v0.3 "기본값 null 허용" — DMP-12 반영됨), ko·en 키 24개씩 같음, s01·s02 `max_blocks`(6·8) ≥ `par.blocks + 2`(Queen QD-7 개념 도입 규칙 — 참고), 힌트 `reveal_solution_prefix` ≤ ⌊par/2⌋. 예제는 `timed_platform`·`tutorial`을 쓰지 않는다 |
| RC-3 | R1 검토 스크립트: `python3 docs/_shared/review/r1/run_all.py schema` | `examples/sky_garden validates clean (DM field tables + simulator)`·키 영역(DATA_MODEL §3.2)·`invalid/01~03` 기대 코드 전부 검출·여분 오류 없음 — 모두 PASS. 이 스크립트의 **독립 L1 시뮬레이터**(Python, 게임 엔진이 아님 — `docs/_shared/review/r1/check_schema.py`)가 sky_garden 기준 해답 4개의 성공·별·블록 수·명령 수와 `invalid/02` `swim`의 `STAGE_SOLUTION_FAILED`(`fell_water`)를 확인했다. **Godot 실행 엔진으로 확인한 것은 아니다**(Phase 3 `HeadlessRunner` 이후 FULL 검증으로) |

남은 미대조: Core 자산 키 `core.rig.npc_basic`의 존재(`asset_keys.json` 초기 값은 GAME_DESIGN·UI_UX_SPEC이 채운다 — DATA_MODEL §1.6, W1 문서도 같은 키를 쓴다), 블록 파라미터 범위의 엔진 동작, 엔진에서의 기준 해답 실행.

---

## 14. 미결정 · 변경 제안 · 변경 이력

### 14.1 미결정 사항

| ID | 내용 | 이 문서의 기본안 | 결정 주체 |
|---|---|---|---|
| U-MS-01 | DATA_MODEL U-DM-09(없는 모듈을 가리키는 잠금 조건)의 세부 — 부팅 미등록일 때만 간주, 런타임 `unavailable`은 제외, 저장 기록 우선 | §5.5 | B3(게임 흐름 확인) |
| U-MS-02 | Script Hook 종류 3종(`hub_presentation`·`cutscene`·`npc_dialogue`) 유지 여부(U-DM-15, U-AR-10, PRD Q-05) | 3종 유지. 어느 월드가 쓸지는 B3 | B3·사용자 |
| U-MS-03 | 모듈 셰이더(`.gdshader`) 허용 | v1 금지(§2.1) | 사용자·A2 |
| U-MS-04 | 내보낸 빌드가 `.gd` 원문·`.tscn` 텍스트를 담는지(스크립트 내보내기 모드, 텍스트→바이너리 변환 기본값) — `B*` 텍스트 검사가 릴리스에서 가능한지 | 못 읽으면 CI 보증에 기댐(builtin). **v0.7.7 실측(P4-FS, `--export-pack macos`)**: 담지 않는다 — `scripts/x.gdc` + `x.gd.remap`(→ 같은 폴더 `.gdc`), `scenes/x.tscn.remap`(→ `res://.godot/exported/<n>/export-<md5>-x.scn`), 가져온 자산은 `.import`만, 프로젝트는 `project.binary`. 런타임 훅 로더·입구 프로브는 이 꼴의 `.remap`만 받고 원문 없이 CI 보증으로 로드한다(§3.6.1 S-4 · §6.3) | Phase 8 실측(릴리스 게이트에서 다시) |
| U-MS-05 | 실행 중 모듈 다시 읽기(개발용 핫 리로드) | v1 없음 — 재실행 | 사용자 |
| U-MS-06 | 월드가 많을 때 썸네일 범위(`core` → `menu`) | v1 `core` | B5 PERFORMANCE_PLAN |
| U-MS-07 | external `module_id` 이름 규칙·설치 UX | §13.2 초안 | 사용자(v1 이후) |
| U-MS-08 | ~~JSON Schema 내보내기를 P5에 넣을지~~ → **해소(사용자 D-093 — OD-27 (c) P5)**: 넣는다, 시험 MT-165(v0.7.10) | 넣는다(Should) | 사용자(완료) |
| U-MS-09 | 부팅 모듈 단계 시간 예산 값 | ≤ 300 ms(기준 저사양) 제안 | B5 |
| U-MS-10 | 자산 예산 값(`SIZE_ASSET_LARGE`·`SIZE_MODULE_LARGE`) | 8 MiB·2048 px·64 MiB 제안 | B5 |
| U-MS-11 | "쉬는 중" 카드·콘텐츠 상태 화면의 문구·그림 | §4.4 초안 | B4 UI_UX_SPEC |
| U-MS-12 | headless 연기 확인 모드(`--smoke`) 채택 | 제안 | B5 TEST_PLAN |
| U-MS-13 | 콘텐츠 ID 안정성(출시한 `stage_id` 재사용 금지)을 CI로 강제할지(`--baseline`) | 경고로 시작 | B3·B5 |
| U-MS-14 | 원문 §6 끝 "월드별 독립 실행"의 해석 — 개발용 런처(디버그) + 모듈 단독 검증 CLI로 충족, 제품(릴리스)에는 월드 단독 시작 기능 없음(§8 머리 상자, Queen QD-10) | 이 해석 | **사용자 확인 권장** — PRD §6.2 변경 표 항목(F7) |
| U-MS-16 (v0.4) | **값싼 확장 — v1.1 후보**(ARCH_REVIEW AR3-006): 기존 프리미티브만 조합한 **파생 메커닉**(예: `lava` = `void` 성질 + 모듈 메시)·같은 처리기의 **블록 별칭**을 모듈 데이터로 선언, 검증기가 프리미티브 조합만 허용 | v1 범위 밖 — **별도 ADR로 검토**(결정 아님). v1 경계 = §10.2 상자(OD-33) | 사용자(OD-33)·A2 |
| U-MS-17 (v0.4) | 모듈 씬 허용 목록(§3.6.2a)을 넓힐 요구(예: `AnimationTree` 상태 기계를 식 없이 쓰기, `Label3D`) | v1 목록 그대로. 넓히려면 Core 데이터 변경 + 통과·거부 견본 쌍(§3.6.2a 머리) | B3(허브 제작)·A2 |
| U-MS-18 (v0.5) | 내보낸 빌드(PCK)에서 `ResourceUID`가 모듈 파일 uid를 모두 아는지 — 릴리스 부팅 §3.6.2 ①의 uid 풀기 전제(모르면 "풀 수 없음"이 오탐 → 모든 모듈 격리) | 엔진이 uid 표(`.godot/uid_cache.bin`)를 내보내기에 넣는다고 보고 오류 유지. **실측 PASS**(P4-I2 2026-12-08: 실제 `macos` 프리셋 내보낸 릴리스 빌드에서 W1 uid 5/5 · 견본 포함 8/8 풀림, 릴리스 부팅 W1 REGISTERED, 대조 위장 = `SECURITY_SCENE_UID_MISMATCH` — `tools/development/check_export_uids.{gd,sh}`, 증거 `docs/release/perf/data/2026-12-08_M4-DEV_P4_w1_transitions/u_ms_18/`. v0.7.7 P4-FS 변경(원본 트리 원시 나열·숨김 거부) 뒤 다시 돌려 `U_MS_18 RESULT: PASS real=PASS fixture=PASS`) | 해소(실측) |
| U-MS-15 | external 데이터 허브(`hub_layout`)를 manifest `schema_version` 2로 열지, v1처럼 SDK가 텍스트 허브 씬을 생성하는 방식으로 갈지(§13.2.1 XP-3) | v1 이후 결정. v1 형식으로 이미 표현 가능 | 사용자·A2(v1 이후) |
| U-MS-20 (v0.7.2) | ~~**모듈 안 바이너리 씬·리소스**(Phase 2 수정 라운드 B-07·Q-FX2-2) — §3.1은 builtin `.scn`·`.res`를 허용, C4 `scene_perf_check`는 내용 확인 불가로 위반(`BINARY_SCENE_UNCHECKED`)~~ → **해소(v0.7.4 — Queen D-074 Q-P4-13)**: **builtin = 경고 · external = 거부**, W1은 텍스트 씬만. 구현 완료(D-082 CR-K2 · PERFORMANCE_PLAN v0.5.4 §5.5 · v0.7.7 §2.1 `scenes/` 행 문구 맞춤 — CR-K6) | — | Queen(완료) |
| U-MS-19 (v0.7.1) | ~~**파일당 어휘 문제 기록 상한**(Phase 1 수정 라운드 N-FX2-01·R-3 — 검토 A-10) — 최악 입력(스테이지 64개 × 512 KiB 모두 문제)은 선형이라도 수십 초~~ → **해소(v0.7.4 — Queen D-074 Q-P4-13)**: 파일당 처음 **200개** + "나머지 n개 생략" 경고 **1줄**(§3.5.3). 모듈 단위 보고 상한 200(§4.1)은 그대로. 구현 P4-M | — | Queen(완료) |

**이 문서가 결정한 것**: U-DM-10(어휘 검사 부팅 실행 → §3.5.4, BRIEF D-034로 승격), U-DM-16·U-AR-12(번역 도메인 → §7.3, D-034로 승격), U-DM-09의 모듈 시스템 쪽 세부(§5.5 — DATA_MODEL v0.3 §8.4·§15에서 해소, GAME_DESIGN 동의). 셋 다 DATA_MODEL·ARCHITECTURE v0.3의 미결정 표에서 "해소"로 바뀌었다.

### 14.2 DATA_MODEL 변경 제안 (A2에게 — 이 문서는 DATA_MODEL을 고치지 않는다)

이 표의 `제안` 열에 나오는 §번호는 **DATA_MODEL의 절**, `영향`·`사유` 열의 §번호는 이 문서의 절이다.

| # | 제안 | 사유 | 영향 | 처리(수정 라운드 1 확인) |
|---|---|---|---|---|
| DMP-1 | §13 `issues[].code` 계열에 `JSON_`(어휘)·`FILE_`(인벤토리)·`HOOK_`(런타임 훅)·`CORE_`(검증기 결함) 추가, 개별 코드 정본 = MODULE_SYSTEM §3.4 | 어휘·파일 종류·훅 실패·검증기 결함은 기존 10계열에 맞지 않음 | 보고서 소비자 | **반영됨**(DATA_MODEL v0.3 §13 — 계열 14개, 개별 코드 정본 = 이 문서 §3.4) |
| DMP-2 | §13 필드 추가: `issues[].phase`, `issues[].details`(object), `modules[].issues_truncated`, `modules[].load_order`, 머리 `profile`·`mode`·`sources[]`; CLI 출력의 `validator` 머리 | 런타임 문제 구분, 기계용 값, 결정적 정렬, CI 판정(M4~M6) | 보고서 형식(schema_version 1 유지 — 선택 필드 추가, M-1) | **반영됨**(DATA_MODEL v0.3 §13 — 단 CLI `validator` 머리는 `{name, version}`만. 실행 통계는 표식 줄에 — 이 문서 §9.3을 그에 맞춤) |
| DMP-3 | §1.5 한도 추가: 모듈 파일 수 4,096, JSON 중첩 깊이 64 | 자원 고갈·스택 방지 | 검증기 | **반영됨**(DATA_MODEL v0.3 §1.5) |
| DMP-4 | `asset_keys.json` 항목에 `module_scene_dependency: bool`(기본 false) — 모듈 씬이 `ext_resource`로 참조해도 되는 Core 공개 리소스 표시 | REQ-MOD-002 "Core 공용 자원 허용 목록". Godot 씬은 의존을 `res://` 절대 경로로 쓴다 | `boko.asset_keys` 형식 | **반영됨**(DATA_MODEL v0.3 §1.6 — `boko.asset_keys` 형식 표 신설) |
| DMP-5 | §9.5 S-5·S-6 "검사 시점"을 "부팅 검증(로드 후)" → **"CI(FULL) + 훅 첫 생성 시(ModuleScriptLoader). 부팅은 스크립트를 로드하지 않는다"**, 런타임 실패는 격리가 아니라 그 훅만 끔 | E-1~E-3: 로드만 해도 `_static_init` 실행. ARCHITECTURE §5.12.4와 일치 | DATA_MODEL §9.5 표 | **반영됨**(DATA_MODEL v0.3 §9.5 — S-1~S-9 시점 표·`load()` = 코드 실행 상자) |
| DMP-6 | §13 예시의 `LOC_MISSING_KEY` 심각도 `warning` → `error`(또는 예시를 ko·en이 아닌 로케일로) | §3.1 규칙과 충돌 | 예시만 | **반영됨**(DATA_MODEL v0.3 §13 예시 — `ja` 경고 + ko·en이면 오류) |
| DMP-7 | §3.1·§9.2 "ko·en 누락은 **builtin에서** 오류" → **신뢰 수준과 무관하게** 오류 | REQ-MOD-035 "ko·en 둘 다 필수"(구분 없음) — 원문 축소 방지 | external 정책 | **반영됨**(DATA_MODEL v0.3 §3.1·§9.2 `supported_locales`) |
| DMP-8 | §8.4 U-DM-09 문단에 세부 추가: 간주는 **부팅에서 미등록**일 때만, 런타임 진입 실패는 제외, 저장 기록이 있으면 기록 우선 | §5.5 | UnlockEvaluator | **반영됨**(DATA_MODEL v0.3 §8.4, U-DM-09 해소 §15) |
| DMP-9 | §1.1 표에 `boko.module_script_rules`(`core/data/modules/module_script_rules.json`) 추가 | §6.4 AP-1 — 부팅·런타임·CI가 같은 규칙 파일을 읽어야 함 | Core 데이터 | **반영됨**(DATA_MODEL v0.3 §1.1 `boko.module_script_rules`) |
| DMP-10 | §9.4 금지 파일 목록 보강: 셰이더(`.gdshader`·`.gdshaderinc`·`.shader`), `.gdc`, `.pck`, `.zip`, 실행 파일·셸 스크립트, 파일 이름 규칙 `^[a-z0-9_][a-z0-9_.-]*$` | §2.1 | 검증기 | **반영됨(변형)** — D-033에 따라 DATA_MODEL v0.3 §9.4는 목록을 다시 적지 않고 이 문서 §2.1을 정본으로 인용(요지: 셰이더·폰트·네이티브 코드 금지) |
| DMP-11 | (선택) SaveData `progress.worlds[id].module_version_seen: SemVer\|null` | 향후 콘텐츠 마이그레이션(스테이지 재배치) 대비 | 저장(선택 필드 — 버전 유지) | **반영됨**(DATA_MODEL v0.3 §12.3 `progress.worlds[].module_version_seen`, 선택) |
| DMP-12 | R-7 보충: "**기본값이 `null`인 선택 필드는 null 허용**으로 본다"를 명시하거나, 해당 필드 타입 열에 `\|null` 추가(예: `world.map.map_anchor`) | 대조 스크립트가 발견한 해석 모호성(§13.3) | 문서 명확화 | **반영됨**(DATA_MODEL v0.3 §1.2 R-7 보충) |
| DMP-13 | §6.4 기준 메커닉 표·`mechanics.json` 초기 값에 D-031 `timed_platform` 행 추가: `params`(`period`·`solid_ticks`·`phase` 정수 범위), `allowed_tiles`, 상태 없음(틱으로 계산), `sense_blocked` 규칙, `since_core` | D-031(Queen 결정)이 BRIEF에만 있고 DATA_MODEL·CODING_ENGINE에 형식이 없다 — 검증기의 `STAGE_BAD_ENTITY_PARAM`·`STAGE_ACTOR_START_INVALID`가 이 정의를 기준으로 삼는다(§3.9) | 메커닉 레지스트리·검증기 | **반영됨**(DATA_MODEL v0.3 §6.2 CycleSpec·§6.3 TP-1~TP-8·§6.4 행·§7.4) — 범위는 이 문서 추정보다 좁게 확정: `period` 2~8, `solid_ticks` 1~`period`−1, `phase` 0~`period`−1, `allowed_tiles [void]`, `state` 지정 금지. 이 문서 §3.4.6·§3.9·MT-146을 그에 맞춤 |
| DMP-14 (수정 라운드 1, R2-021) | §9.2 `entry_scene` 설명에 **예약 한 줄**: "향후 external 데이터 허브용 `hub_layout`(Core 공용 허브 템플릿 + 배치 데이터)이 manifest `schema_version` 2에서 `entry_scene` 대신 올 수 있다. v1은 `entry_scene` 필수 그대로" — 필드·검증 규칙은 v1에서 바꾸지 않는다 | Creator SDK 기반의 외부 모듈 형식이 v1 스키마와 갈라지지 않음을 정본에 남김(§13.2.1 XP-3) | 문서만(v1 동작 불변) | **반영됨(DATA_MODEL v0.4 §9.2, 수정 라운드 1 F6 — Queen 수용)** |

### 14.3 ARCHITECTURE 변경 제안 (A2에게)

`제안` 열의 §번호는 **ARCHITECTURE의 절**, `사유` 열의 §번호는 이 문서의 절이다.

| # | 제안 | 사유 | 처리(수정 라운드 1 확인) |
|---|---|---|---|
| AP-1 | 모듈 스크립트 허용 식별자 목록을 `tools/development/module_script_rules.json` → `core/data/modules/module_script_rules.json`로(§5.12.3) + `hook_bases` 경로 표 포함 | `tools/**`는 내보내기 제외라 부팅·런타임이 못 읽음 | **반영됨**(ARCHITECTURE v0.3 §5.12.3·§10.1·§2.4 항목 10, DATA_MODEL §1.1) |
| AP-2 | 계층 검사 규칙 추가: `core/application/module/**`·`core/infrastructure/module/**`에서 `Expression`, `str_to_var`, `bytes_to_var_with_objects`, `JSON.to_native(…, true)` 금지 | 데이터 안 코드 문자열 비실행(REQ-MOD-043, §3.6.4) | **반영됨**(ARCHITECTURE v0.3 §2.4 R-15·§11.2 3b) |
| AP-3 | `camera_preset`·`tile_style`·emote 목록을 Core 데이터 파일로(`core/data/presentation/presets.json` 등) | 검증기가 문서가 아닌 데이터로 검사(§3.6.3) | **반영됨**(`core/data/presentation/presets.json` — ARCHITECTURE v0.3 §10.1, DATA_MODEL v0.3 §1.1·§7.12. 이 문서 §3.6.3 값 목록 검사 표) |
| AP-4 | 새 포트 `ModuleProbePort`(+ `core/infrastructure/module/godot_module_probe.gd`) — FULL·런타임의 씬·스크립트 로드 검사. `SceneInspection`에 노드 경로·타입 추가 | tools는 presentation을 못 쓰고, application은 ResourceLoader를 못 씀(§5.2) | **반영됨, 시그니처는 ARCHITECTURE 정본으로**(v0.3 §5.13·§5.5·§3.3): `probe_scene(path) -> SceneInspection`, `probe_hook_script(path, base_path) -> HookScriptProbe`. 이 문서의 옛 제안 모양(`SceneProbe`·`probe_script`·`ScriptProbe`·`read_import_settings`)은 버렸다 — `.import` 검사는 `ModuleSourcePort.read_text()`(§3.6.2). 이 문서 §5.2를 정본과 똑같이 맞춤 |
| AP-5 | HookHost: 파사드 사용량 상한(H-5)과 훅 호출 시간 측정·500 ms 초과 시 끄기(H-6) | 샌드박스 부재 보완 | **반영됨**(ARCHITECTURE v0.3 §5.12 — H-5·H-6 표) |
| AP-6 | `AppConfig` 필드 추가: `module_filter`, `include_filter_dependencies`, `start_route`, `dev_save`, `dev_unlock_all`(디버그 빌드만) | 개발용 단독 실행(§8.1, REQ-MOD-015) | **반영됨**(ARCHITECTURE v0.3 §4.2 `AppConfig` — `dev_save`는 bool, `save_root = "user://dev/"`. 이 문서 §8.1 인수 표를 그 필드에 맞춤) |
| AP-7 | 새 클래스 목록 반영: `ModuleRecord`, `ValidationOptions`, `ModuleServiceOptions`, `StrictJsonScanner`·`LexIssue`, `ScriptSourceScanner`, `StageSolutionChecker`, `RegisteredWorld`·`WorldFilter`, `ModuleCandidate`·`ResolutionPlan`, `UnlockEvaluator`·`UnlockContext`·`UnlockStatus`, `WorldCard` 필드, `ModuleReportSink`, (tools) `RawDirModuleSource` | §5 | **반영됨**(ARCHITECTURE v0.3 §3.3 모듈 장치 표·"그 밖의 클래스" 목록) |
| AP-8 | U-AR-05(모듈 씬 로드가 스크립트 정적 초기화를 실행하는가)를 **실측으로 해결**(E-1: 실행된다)로 갱신, §11.2 방어선 2의 "추정"을 "실측"으로 | 근거 갱신 | **반영됨**(ARCHITECTURE v0.3 §15 U-AR-05 해결(실측)·§11.2) |
| AP-9 | CI에 콘텐츠 PR용 `check_core_untouched.sh`와 Phase 5+ 리허설 작업 추가(§10.3) | Phase 5 게이트 자동 판정 | **반영됨**(ARCHITECTURE v0.3 §10.1 `tools/ci/check_core_untouched.sh`·§13 Phase 5 플러그 리허설) |

### 14.4 다른 작업자에게 넘기는 요구

| 대상 | 요구 |
|---|---|
| B1 CODING_ENGINE | (CODING_ENGINE §2.8·§4·§6.7·§7.1·§8·§12를 이 문서가 그대로 씀 — 반영 완료) **해소됨(수정 라운드 1 확인)**: `HeadlessRunner` 시그니처 = ARCHITECTURE v0.3 §3.2 `run(stage: StageDefinition, program: ProgramModel, limits: ExecutionLimits) -> RunReport`(application, `InstantPresenter`·`VirtualClock`은 제품 코드), `timed_platform` 범위·`allowed_tiles [void]` = DATA_MODEL v0.3 §6.4. 남은 것: `SimulationEvent.to_dict()`를 결정성 비교에 쓸 수 있게 안정된 형식으로 고정(DATA_MODEL §10.3 형식 고정과 함께), 제안 코드 `STAGE_GOALS_PRESATISFIED`를 이 문서 이름 그대로 채택했음을 확인 |
| B3 GAME_DESIGN | U-MS-01 확인, SV-3(총계에 주인 없는 기록 포함) 확인, 월드 잠금 사슬 값(§2.2), 월드별 훅 사용 여부, 콘텐츠 ID 안정성 규칙(SV-5), "모든 월드 완료" 업적은 등록 월드 수 기준 |
| B4 UI_UX_SPEC | 섬 개수에 고정되지 않는 월드맵(§10.2 전제), "쉬는 중" 카드·보호자 "콘텐츠 상태" 화면·`core.module.*` 문구(§4.4), 링크 없는 저장 위치 표시 |
| B5 TEST_PLAN·PERFORMANCE_PLAN | §12 케이스·픽스처 채택, M1~M7·G-1~G-3 판정 스크립트, 부팅 모듈 단계·월드 진입 시간 측정과 예산(U-MS-09·10), 썸네일 범위(U-MS-06). (수정 라운드 1) 모듈 테스트 합계는 **147 그대로**(MT-146 견본만 2개 추가). **(수정 라운드 2) G′ MT-180~190 추가 → 158**, CI C0와 C1 사이 `pre_import_check.py`(ADR-0021·TEST_PLAN §4.1에 반영 요청), 검증 코드 156(M6). **(수정 라운드 2-보충) G′ MT-191~194 추가 → 162, 검증 코드 157**(`SECURITY_SCENE_UID_MISMATCH`) — ADR-0021 개정 줄 ⑤·Phase 0 보고서의 합계(158·156·643)도 같이 갱신 필요(이 문서 작업자 범위 밖). **(좁은 재검증 V1) G′ MT-195 추가 → 163, 검증 코드 157 그대로**(`UID_MISMATCH`에 ③ 한 조각 꼴만 더함) — TEST_PLAN §0.2·§2.4·계획 ID 총수에 반영. W1 보드 콘텐츠 기본안 8×8(D-038)은 검증기가 월드를 구분할 수 없으므로(R-8) 콘텐츠 테스트에서 확인(§3.4 머리). 대역 `tests/support/flaky_headless_runner.gd`(MT-119)·`fake_module_probe.gd`(ARCHITECTURE §5.13 모양) |

### 14.5 PRD 정합 메모 (A3·Queen에게)

| REQ | PRD 수용 기준 문구 | 개정 D-008 이후의 상태 | 제안 | 처리(수정 라운드 1 확인) |
|---|---|---|---|---|
| REQ-MOD-012 | "v1 처리(실행하지 않음·경고)", "스크립트를 가진 fixture 모듈이 스크립트 실행 없이 처리" | D-008 개정(2026-11-28)으로 **builtin은 S-1~S-9 조건부 실행** | 수용 기준을 "조건부 실행(S-1~S-9) + external·미선언 스크립트 미실행 fixture"로 — 이 문서는 MT-008·MT-080(조건부 실행)과 MT-087·MT-089(미실행)로 양쪽을 다 확인한다 | **반영됨**(PRD v0.2 REQ-MOD-012 수용 기준 ①②, MOD-907) |
| REQ-MOD-901 | "기본 4개 모듈에 `.gd` 파일 0개(검증기)" | builtin `scripts/`의 선언된 훅은 허용 | "기본 4개 모듈의 `.gd`는 `scripts/` 안 선언된 Script Hook뿐(검증기)"으로 | **반영됨**(PRD v0.2 REQ-MOD-901 수용 기준) |
| REQ-L10N-902 | 키 예시 `adventure_island.stage.01.title` | DATA_MODEL BP-DM-1·BRIEF는 `.s01` | 예시를 `.stage.s01.title`로 | **반영됨**(PRD v0.2 예시 `adventure_island.stage.s01.title`) |
| REQ-MOD-035 | ko·en 둘 다 필수(신뢰 구분 없음) | DATA_MODEL은 "builtin은" 필수 | 이 문서는 PRD를 따른다(DMP-7) | **해소** — DATA_MODEL v0.3이 PRD를 따르도록 바뀜(§3.1·§9.2 "신뢰 수준 무관"). PRD 쪽 조치 불필요 |
| REQ-MOD-015 | (기본안) 개발용 실행 인자로 지정한 월드 하나만 로드해 바로 플레이, 다른 월드 없이 동작(모듈 테스트) | 원문 §6 끝 "월드별 독립 실행"을 개발용 런처 + 모듈 단독 검증 CLI로 충족하는 **해석**(§8 머리 상자) — R2-017 | PRD §6.1 I-05를 "확인 불필요"에서 **§6.2 변경 표 "확인 권장" 항목**으로(Queen QD-10) | **PRD 담당(F7) 처리 대상** — 이 문서는 해석과 근거만 적음 |
| REQ-MOD-047 / 부록 D #12 | 스키마 문서·검증 도구 단독 실행·예시 모듈 통과 | external 모듈 형식이 v1 manifest로 표현된다(§13.2.1) — R2-021 | 부록 D #12 판정에 "외부 모듈 형식(MODULE_SYSTEM §13.2.1)이 v1 스키마·검증기로 표현·검사됨(리뷰)"을 더하기 | **PRD 담당(F7)에게 권장** |

### 14.6 브리프 변경 제안 (Queen에게)

| # | 제안 | 사유 | 영향 | 처리(수정 라운드 1 확인) |
|---|---|---|---|---|
| BP-MS-1 | BRIEF §8 함정에 추가: "**씬·스크립트는 `load()`만 해도 `_static_init`이 실행된다**(B2 실측 E-1~E-3, 인스턴스화 전) — 신뢰할 수 없는 리소스는 로드 전 텍스트·의존 목록 검사, 모듈 스크립트 규칙은 `static` 금지" | 모든 작업자가 "로드는 안전하다"고 가정하지 않게 | 전원 | **반영됨**(BRIEF §8 (B2 실측) "씬·스크립트는 `load()`만 해도 `_static_init` 등 코드가 실행된다") |
| BP-MS-2 | D-009 보충: "부팅 검증 = BOOT 프로필, 출시 전 CI = FULL 프로필(같은 코드). 릴리스 builtin은 어휘 검사(중복 키 등)를 생략하고 CI가 보증"(U-DM-10 결정의 승격) | 결정 공유 | B5·A2 | **반영됨(일부)** — BRIEF D-034(어휘 검사 단계: CI·external·디버그 부팅 항상, 릴리스 builtin 부팅만 생략, P8 FULL PASS). BOOT/FULL 프로필 이름은 BRIEF에 없고 정본은 이 문서 §3.1·ADR-0015 |
| BP-MS-3 | D-012 보충: "모듈 번역 = TranslationServer 메인 도메인 + 출처별 `Translation` 객체(TranslationDomain 쓰지 않음)" | U-DM-16 결정의 승격 | B4·A2 | **반영됨**(BRIEF D-034 "모듈 번역은 메인 TranslationDomain에 출처별 Translation 객체로", PRD REQ-L10N-903) |
| BP-MS-4 | 용어집 추가: 모듈 소스(Module Source), 모듈 기록(`ModuleRecord`), 격리됨(`quarantined`)·의존 비활성(`disabled_dependency`)·쉬는 중(`unavailable`/resting 카드), 검증 프로필(BOOT/FULL), 어휘 검사(Lexical Check), 기준 해답 검사(`StageSolutionChecker`), 플러그 리허설(Plug Rehearsal) | 여러 문서가 같은 이름을 써야 함 | 용어집 | **보류** — BRIEF §3 용어집에 아직 없음(Queen 판단). 그때까지 이 문서 §1.1·§1.3·§3.1이 뜻을 정한다 |
| BP-MS-5 | D-008 보충: 모듈 셰이더 금지(v1), 모듈 폰트 금지(Core 폰트, D-013) | 데이터와 코드 구분·저사양 보증 | B3·B4 | **반영됨**(BRIEF D-033 — 모듈은 셰이더·폰트·네이티브 코드를 들고 오지 않는다) |

### 14.7 변경 이력

| 날짜 | 버전 | 내용 | 작성 |
|---|---|---|---|
| 2026-11-28 | 0.1 | 최초 작성(Phase 0): 생명주기·상태 기계, 디렉터리 규약, 검증 파이프라인(코드 150 + 런타임 5), JSON 엄격성 결정(U-DM-10), 보안 S-1~S-9 시점 정리, 풀이 가능성 계약, 격리·저장 보존·아이 관점, API 시그니처, 의존성 해석, 신뢰 수준·훅 호출 표·보완책, 번역 도메인 결정(U-DM-16), 단독 실행·CLI·판정 M1~M7, 새 월드 7단계·Core 무수정 자동 판정, 성능, 모듈 테스트 143케이스·픽스처 설계, SDK 기반, 예제 4종 대조. 실측 E-1~E-11 | B2 |
| 2026-11-28 | 0.2 | B1 CODING_ENGINE 완성·Queen 통지 반영: 풀이 가능성 검사를 CE 계약(`ValidationContext.for_stage(stage, limits)`, 검증 코드 34종, `ExecutionLimits.merge`, `tick` 루프 + `InstantPresenter`·`FakeClock`, §12 평가)으로 다시 씀. `STAGE_TRIVIAL` → CE 제안 `STAGE_GOALS_PRESATISFIED`(B)로 교체, `STAGE_PALETTE_INCONSISTENT` 추가(코드 150), 시작 칸 코인·`fuel_cell` 규칙·팔레트 레벨·CE §7.1 한도 반영, `endless_loop`, D-031 `timed_platform`(메커닉 18종), 블록 기준 = `blocks.catalog.json` 30블록, 테스트 4케이스 추가(147) | B2 |
| 2026-11-28 | 0.3 | **수정 라운드 1(F5) — DATA_MODEL·ARCHITECTURE v0.3 역방향 정합**(KNOWN #1 MS 몫, R2-017·R2-021, Queen QD-1·QD-5·QD-10): `ModuleProbePort`를 ARCHITECTURE §5.13 정본과 똑같이(`probe_scene → SceneInspection`, `probe_hook_script(path, base_path) → HookScriptProbe`; 옛 `SceneProbe`·`probe_script`·`ScriptProbe`·`read_import_settings` 삭제 — `.import`는 `ModuleSourcePort.read_text`), `HeadlessRunner`(application, `run(stage, program, limits) -> RunReport`)+제품 코드 `InstantPresenter`·`VirtualClock`, `StageSolutionChecker`에 러너 주입, `ProgramValidator` 생성자 표기. `timed_platform` 확정 범위(`period` 2~8·`solid_ticks` 1~`period`−1·`phase` 0~`period`−1·`allowed_tiles [void]`)·`state` 지정 = `STAGE_BAD_ENTITY_STATE`(§3.4.6·§3.9 TPV-1~5), MT-146 견본 2개 추가(늘 있는 발판·`state` 지정 — 케이스 수 147 그대로). 값 목록 출처 `presets.json`(§3.6.3 표, `STAGE_TUTORIAL_INVALID` E/W, `map_anchor`·보드 12×12 소프트 규칙 경고 — 코드 수 150 그대로). §8 머리에 "월드별 독립 실행" 해석(개발용 런처 + 단독 검증 CLI, PRD §6.2 확인 권장), 런처 인수를 ARCHITECTURE §4.2 `AppConfig`에 맞춤(`--dev-save` bool, `start_route` 기본 `&""`). §9.3 보고서 `validator` 머리를 DATA_MODEL §13 `{name, version}`으로. §13.2 X-2 개정·§13.2.1 external 모듈의 v1 manifest 표현과 확장 지점 XP-1~5(R2-021), DMP-14 제안. 낡은 문장 삭제("DATA_MODEL 표에 행이 없다", "DATA_MODEL과의 차이", "HeadlessRunner 시그니처 없음", `LOC_MISSING_KEY` 예시 차이). §14.2·§14.3·§14.5·§14.6 제안 줄마다 처리 표시. 예제 재대조 RC-1~3(§13.3, 예제 파일 변경 없음). 부록 A REQ 추적표(Must 66개). 월드 자산 해제 호출을 `AssetLoaderPort.release_scope`로(구현 `ResourceManager`는 포트로만 본다 — ARCHITECTURE §5.14.6) | F5(수정 라운드 1) |
| 2026-11-29 | 0.4 | **수정 라운드 2 — 독립 아키텍처 검토(R3) 대응**(Queen `FIX_ROUND_2.md` QD-14, 수정자 G1): **AR3-001** — R3 실측(스크립트 없는 `.tscn`의 method 트랙·`advance_expression`이 `/root/…` 메서드 호출)을 §0 E-12로, `SceneState` 검사로 로드만으로는 트랙·식이 돌지 않음을 E-13으로(G1 실측). §3.6.2를 "실행할 수 없는 데이터"로 다시 씀(② 텍스트 규칙 6종, ④ 바이너리 builtin = `SceneState`·`Animation` API, ⑤ 월드 진입 때 인스턴스화 전 재확인 → `REF_ENTRY_SCENE_FAILED(scene_rules)`), **§3.6.2a 허용 노드·리소스·트랙·속성·경로 규칙 정본**, §6.4 `module_script_rules.json` `scene_rules`, 새 검증 코드 6개 `SECURITY_SCENE_METHOD_TRACK`·`SECURITY_SCENE_EXPRESSION`·`SECURITY_SCENE_CONNECTION`·`SECURITY_SCENE_PATH_ESCAPE`·`SECURITY_SCENE_FORBIDDEN_TYPE`·`SECURITY_SCENE_FORBIDDEN_PROPERTY`(코드 **150 → 156**, B* 6 → 12, M6·MT-164·§9.3 예시 갱신), §3.6.3 표면 표에 씬 내용 행, §6.1 external "텍스트 검사 통과분만" 정책을 규칙 전체로(v0.3 정책은 코드 실행 구멍이었다), `SceneInspection.rule_issues`, §11.2 진입 재확인. **AR3-010** §3.6.2 ③·§9.5 CI 연결 — `tools/ci/pre_import_check.py`를 `--import` 앞에(FAIL이면 중단). **AR3-011** §6.4 H-3 ⑥ 허용 문법 부분집합(정본 ARCHITECTURE §5.12.3 S4-G). **AR3-009(CODING_ENGINE AMP-12)** §3.7 ③ VirtualClock 진행 규칙(루프당 100 ms + 명령별 명목 1배속 표현 시간 LIM-T6). **AR3-006** §10.2 경계 상자(Core 무수정 = 기존 규칙 어휘 안의 월드, 새 규칙 = Core MINOR — OD-33 확인 대기), §14.1 U-MS-16(파생 메커닉·블록 별칭 = v1.1 후보, 별도 ADR)·U-MS-17(씬 허용 목록 확장). 고정 견본 `scenes_exec/`·`modules_text/scenes/exec_*`·`grammar_*`, **모듈 테스트 G′ MT-180~MT-190 11개 → 합계 147 → 158**(R3 재현 씬 = MT-180). 부록 A 보강 | G1(수정 라운드 2) |
| 2026-11-29 | 0.5 | **수정 라운드 2-보충 — AR3-101~104**(R3 재검증 `ARCH_REVIEW.md` §6, Queen 배정 수정자 G3. 이 문서 몫 = AR3-101·102): **AR3-101(MAJOR)** — R3-E4·E5 실측(`ext_resource`는 uid가 path보다 우선 — 텍스트·`get_dependencies()`에는 모듈 안 경로만 보이는데 Core 씬이 인스턴스되고 스크립트가 돈다)을 §0 E-14로, G3 실측(`get_dependencies()` = `"<uid>::<type>::<path>"`, `ResourceUID` API로 로드 없이 풀기, 등록 안 된 uid는 path로 대체, 같은 id의 다른 글자) 포함. §3.6.2 ① 판정 대상 = **uid를 먼저 푼 실제 파일**, uid ≠ path·풀 수 없는 uid = **새 코드 `SECURITY_SCENE_UID_MISMATCH`(B)**(코드 **156 → 157**, B 120 → 121, M6·MT-164·§9.3 예시), ②-2 텍스트 검사가 uid·path를 둘 다 읽음, ④·⑤ `probe_scene()`·월드 진입 재확인이 인스턴스된 PackedScene을 **재귀**로(실제 `resource_path`가 모듈 안인지 + 같은 규칙, `instance_path`, 방문 집합·깊이 8), ⑥ external의 `uid=`는 언제나 오류, `SceneInspection.dependency_refs`. 모듈 폴더 복사 실측 E-15(겹친 uid → 원본 모듈까지 복사본을 가리킴, uid를 지우고 다시 가져오면 해소) → §10.1 **1-b "uid 끊기" 단계**(`tools/development/strip_module_uids.py`). **AR3-102** — 가져온 `.glb` 실측 E-16(리그·카메라·빛 노드, `get_dependencies() == []`) → 가져온 씬·중첩 인스턴스는 F(④)·R(⑤) 재귀 `SceneState` 검사가 담당(B·B*는 속을 못 봄), §3.6.2a·`scene_rules`에 `Skeleton3D`·`BoneAttachment3D`·`Skin` 추가(노드 16 → 18종), 뼈 이름 트랙 경로, `SkeletonModifier3D` 계열·이름 접미사 노드·카메라·방향광 거부, §10.1 5단계 작성 안내. 고정 견본 `scenes_uid/`·`uid_victim/`·`scenes_glb/`, **모듈 테스트 G′ MT-191~MT-194 4개 → 합계 158 → 162**. §14.1 U-MS-18(내보낸 빌드의 uid 표 — Phase 4 실측). 부록 A 보강 | G3(수정 라운드 2-보충) |
| 2026-11-29 | 0.6 | **좁은 재검증 V1 대응 — AR3-201~205(V1)**(Queen 배정 수정자 G4. 이 문서 몫 = AR3-201·203·205): **AR3-201** — §3.6.2 ① `path` 칸에 uid를 적은 한 조각 꼴(`uid://…`, `::` 없음)도 풀어 실제 대상으로 판정하고 언제나 `SECURITY_SCENE_UID_MISMATCH`(§3.4.9 코드 설명 ③), 판정 재료 = 엔진 출력이라 글자 변형(공백·여러 줄·같은 칸 2개·상대 path)은 다시 읽지 않음을 명시. 새 **MT-195**(V1-E1 #3~#8 모듈 쪽 회귀 고정 — 6가지 꼴 모두 실제 대상 기준 거부, 대조 오탐 0)·픽스처 `scenes_uid/text_variants(_ok)/` → **G′ 16 · 163케이스**, 검증 코드 157 그대로 · **AR3-203** — §0 E-15 정정("원본·복사본 둘 다 오염" → 겹친 uid는 스캔 순서상 뒤 경로가 가져가 **한쪽** 모듈만 불일치, V1-E3), **MT-194 기대값 정정**(정확히 한 모듈에 `UID_MISMATCH` — 어느 쪽인지는 기록만, `uid-duplicate` = 겹친 파일 × 2), §10.1 1-b "한쪽이 다른 쪽을 가리킨다" + **Core 자산을 모듈로 복사했을 때도 uid 끊기**(Core 씬이 모듈 파일을 인스턴스 — 모듈 검증기는 못 보고 CI 계층 검사만 잡음, V1-E4 · TEST_PLAN LC-T32) · **AR3-205** — `ModuleService`·`ModuleValidator` 생성자 `logger: BokoLog`, §11 측정 지점 표기, I-8 "Logger 오류 수" = `logger.engine_error_count()`(네이티브 `Logger`를 상속한 `EngineErrorCapture`가 센 엔진 오류 — ARCHITECTURE v0.7 §5.10). 그 밖 "Logger 오류 수" 11곳은 네이티브 포착 뜻이라 그대로 | G4 |
| 2026-11-29 | 0.7 | **Phase 1 정본 동기화**(병합 코드 대조 — 코드 이름·케이스 수 불변, 모듈 검증 코드 157 그대로, 근거 `docs/phase-reports/PHASE1_DOCSYNC.md`): **§3.4.12 Core 카탈로그 전용 코드 5개**(`LOC_ASSET_KEY`·`LOC_DUPLICATE_KEY`·`LOC_READ_FAILED`·`LOC_NO_FILES`·`LOC_BAD_LOCALE` — 모듈 검증 코드가 아니므로 157·M6·`--list-codes`에 세지 않음, 개수 요약 문장 보충, P1-C N-C02) · §3.4.2 `JSON_BOM` 실측 보충(Godot UTF-8 해석이 BOM을 지움, N-D22) · §1.4 등록 순서·카탈로그 거부 = `CORE_VALIDATOR_FAULT`·되돌리기(N-D09) · §3.5.3 `LexIssue.json_path`(N-D03) · §5.1 `ModuleRecord.is_registered`·`sort_issues`, 새 `ModuleReportSink` 블록(N-D21·N-D28) · §5.2 `asset_keys: AssetKeyTable` 표기 정정·P1 생성자·검사 범위(N-D06) · §5.3 `RegisteredWorld.stages`·`get_cosmetic`/`get_achievement` = P4(N-D04·N-D05) · §5.4 `ModuleCandidate`·`ResolutionPlan`·`SchemaIssue` = domain, `issues` 원소 = `SchemaIssue`(내부 모순 정정, N-D02) | P1-F(Queen 배정) |
| 2026-11-29 | 0.7.1 | **Phase 1 수정 라운드 정본 반영**(병합 코드 대조 — 코드 이름·개수 157·케이스 수 불변, 근거 `docs/phase-reports/PHASE1_DOCSYNC.md` §4): §3.4.2 `JSON_PARSE_ERROR` = 어휘 검사의 날 제어 문자도(단계 `B · B*`, A-13·Queen Q-FX2-1 — 새 코드 없음) · §3.5.3 `LexIssue.code`·이스케이프 예 표기 정정(`"\u0061"`)·서로게이트 쌍 합치기(A-09)·선형 시간 줄 번호(A-10) · §4.1 런타임 보고 = P1 즉시 쓰기, 1초 묶음은 P4(Queen D-046 Q-7) · §14.1 새 **U-MS-19** 파일당 어휘 문제 상한 = P4 결정(Q-FX2-2) | P1-H(Queen 배정) |
| 2026-12-05 | 0.7.2 | **Phase 2 정본 동기화**(P2 병합 코드 `56f8472` 대조 — 코드 이름·개수 157·케이스 수 불변, 근거 `docs/phase-reports/PHASE2_DOCSYNC.md`): §3.1 `scenes/` 행에 C4 성능 검사가 모듈 안 바이너리를 위반으로 센다는 주의 · §14.1 새 **U-MS-20** 모듈 안 바이너리 씬 = P4 재결정(Queen Q-FX2-2, Phase 2 수정 라운드 B-07) | P2-H(Queen 배정) |
| 2026-12-08 | 0.7.3 | **Queen D-065 — Phase 3 단계 6 정본 맞춤**(반영 P3-L, 근거 `docs/phase-reports/PHASE3_STEP6_INVENTORY.md` #47 CR-E6): §3.7 ③ HeadlessRunner가 실행할 수 없을 때의 보고서(`internal_error` + `details` = `program_missing` · `world_unavailable: …` · `program_invalid: <code>` · `not_started` — CODING_ENGINE §6.12)와 headless 경로의 프레임 시간 상한 = 0(CODING_ENGINE §6.7, Queen D-065 C6-4). 검증 코드 이름·개수 157·케이스 수 불변 | P3-L |
| 2026-12-08 | 0.7.4 | **Phase 4 착수 계약**(Queen D-074 — `docs/phase-reports/PHASE4_PLAN.md` 부록 C·"단계 0 — 계약 목록", 반영 P4-S(Queen 배정) — 검증 코드 이름·개수 157·케이스 수 163 불변): §2.2 W2~W4 해금 = GAME_DESIGN §7.1(`stage_completed` s10·s09·s09 — 옛 기본안 `world_completed` 정정, E-13) · §5.2 생성자 8인수 = 계약 시그니처(계약 변경 AD-4 — P1 5인수 꼴 정정, 조립 루트·시험 같은 커밋)·타입 위치·`ScriptSourceScanner.scan(text, rules)`·`SceneTextScanner.scan(path, text, rules)` 시그니처(결과 `Array[SchemaIssue]`) · §3.5.3·§14.1 U-MS-19 해소(파일당 200 + 생략 1줄) · §14.1 U-MS-20 해소(builtin 경고·external 거부 — 구현·관련 문구 P4-K) | P4-S(Queen 배정) |
| 2026-12-08 | 0.7.5 | **P4-M 검증기 FULL·CLI**(PHASE4_PLAN 부록 C E-6 · D-075 CR-S3 · D-076 — 검증 코드 157·케이스 163 불변): §3.7 자동 테스트 = 스테이지마다 `SOLVE_CASE` 표식 줄(E-6, TEST_PLAN §2.2 X2·§4.2 S1과 같은 커밋) · 결정성 이벤트 열 받는 법 · §5.2 `CoreCatalogIndex` 필드·질의 + `CoreCatalogReader` + P4-M 구현 메모(G9 조건 · 자산 예산 크기 출처 · `checks` 셈 · `solved_stages` · U-MS-19 생략 줄) · §2.2 W1 학습 범주 `sequencing` (+ `problem_solving`)(D-076) | P4-M |
| 2026-12-08 | 0.7.6 | **P4-K 모듈 보안**(Queen 결정 — CR-K1 · Q-K1~K4 · CR-K5, 검증 코드 이름·개수 157·케이스 수 불변, 근거 `docs/phase-reports/PHASE4_NOTES_K.md`): §3.4.9 `SECURITY_SCENE_HAS_SCRIPT`·`_FORBIDDEN_TYPE`·`_FORBIDDEN_PROPERTY`·`SECURITY_IMPORT_SCRIPT` 설명 보강 · §3.6.2 ② -0 구조·값 생성자(E-K1) · ④ 프로브 로드 전 관문·U-MS-20 경고 줄 · §3.6.2a 값 생성자 행 · §6.4 H-3 ⑦(어휘 fail-closed·range 횟수·`uid://`·알려진 한계) · JSON `Texture2D`·`scene_rules` 꼴 검사·정본 기본값 · MT-084 행 정정 | P4-K(Queen 배정) |
| 2026-12-09 | 0.7.7 | **Phase 4 단계 6 — 반박 검토 R-α 보안·로드 경로 + P4-FD 문장 요청**(Queen D-086·D-087, 반영 P4-FS — **검증 코드 이름·개수 157·런타임 코드 5·케이스 수 163 불변**(새 코드 없음 — 기존 코드의 뜻을 넓힘), 근거 `docs/phase-reports/PHASE4_NOTES_FS.md`·`PHASE4_REVIEW.md` R-α·`PHASE4_NOTES_FD.md` 4절): **RA-01** §2.1 금지 확장자에 `.remap`(대소문자 무관 — `SECURITY_FORBIDDEN_FILE_TYPE`) · §3.6.2 ④ 프로브 로드 전 관문 ⓐ~ⓒ(숨김·`.remap`·원문 없음) · §6.3 로더 `remapped` · §9.5 C0b `REMAP_FILE`·`HIDDEN_FILE`·`SYMLINK` · **RA-09** §2.1·§3.4.2 숨김 이름 = `FILE_BAD_NAME`(무시하지 않음 — `.gdignore` 포함), 원본 트리 나열 = 원시 나열 · **RA-02** §3.4.9 S-4·§6.4 H-3 ⑧ 멤버 초기화식 = 상수 식만(`member_init`) · §3.4.11·§3.6.1 S-9·H-6 훅 생성도 계측 · **RA-03** §3.6.1 S-4 런타임 = 내보낸 빌드에서 원문이 없으면 CI 보증(S-5·S-6 그대로), §14.1 U-MS-04 실측 · **RA-05** §6.4 알려진 한계(반복 안 자기 대입 지수 증가 — builtin 신뢰 범위) · **RA-06** §3.6.2 ⑤ 입구 관문을 진입 씬 요청 **앞**으로(순서 고침) · **P4-FD 요청 6**: CR-K6 §2.1 `scenes/` 행·§14.1 U-MS-20(C4 builtin 바이너리 = 경고) · U-MS-18 실측 PASS · N-M16 §0 E-15·§10.1 1-b·MT-194(겹침 경고 6·첫 재가져오기 경고) · §3.6.2 ① 씬 의존 판정 자리 하나 · §3.4.11 `HOOK_TIMEOUT`(Q-H1 500 ms 끔 · Q-H2 60 s 뒤 대체 카드 다시 안 틂) · Q-T1·CR-T2 §12.2 기준 견본 = `manifest_cases/sky_garden_min`·표 자리·MT-001·005·160·189·194 | P4-FS(Queen 배정) |
| 2026-12-09 | 0.7.8 | **Queen 결정 Q-FS1(2026-12-09)** — 숨김 이름 거부(v0.7.7 RA-09)의 유일한 예외: 정확히 `.DS_Store`인 파일은 조용히 건너뜀(§2.1 이름 규칙 한 줄 · C0b·G0·원본 트리 나열·로더·프로브 같은 한 줄 규칙 `ModuleRemapRules`). 대소문자 변형·`._*`·그 이름의 폴더·`.gdignore`·`.remap`은 그대로 거부. 검증 코드 이름·개수 157·케이스 수 163 불변 | P4-FS(Queen 배정) |
| 2026-12-09 | 0.7.9 | **Phase 4 단계 6 마지막 정본 문구**(Queen D-088 — 이번 라운드 소유 P4-FD, 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md` 7절): 9.5절 CI 연결의 C0b 숨김 이름 예외에 `.DS_Store` 파일(v0.7.8 2.1절 Q-FS1과 같은 상수 — C0b 쪽 문장이 빠져 있었다). P4-FD 문장 요청 6건(v0.7.7)·RA-05·N-M16은 P4-FS가 넣은 것을 확인만. 검증 코드 이름·개수 157·런타임 코드 5·케이스 수 163 불변 | P4-FD(Queen 배정) |
| 2026-12-11 | 0.7.10 | **Phase 5 착수 계약**(Queen D-094·D-095 — `docs/phase-reports/PHASE5_PLAN.md` "단계 0 — 계약 목록" 2·5·6·9, 반영 P5-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`, **검증 코드 이름·개수 157·런타임 코드 5 불변, 케이스 수 163 → 164**): §10.3 G-1 = 콘텐츠 병합 `M^1 M^2`·빈 diff FAIL·Core 경계 = G-1 정의(E-7·E-11) · **새 G-1′**(기존 모듈 수정 PR — `--modify`, Q-P5-2·E-19) · G-3 = 게이트 리허설 단계 + 복사 원본 = docs 예제(E-5·E-6) · **동결 규칙**(Core 0.2.0 → 동결 → 데이터만, 동결 뒤 Core 변경 = Core PATCH 보고, `tests/ tools/ docs/` = 나열 — D-094·Q-P5-1·Q-P5-2) · §10.2 OD-33 = 승인(D-039) + P5 적용(D-094)(E-12) · §3.4 P5 새 선택 필드의 코드 표(`hidden_when`·`completion.finale`·`solve_together`·`fog_radius` — 새 코드 없음), `REF_UNKNOWN_ID`·`REF_UNLOCK_TARGET_MISSING` 설명 보충 · §8.3·§12.3 MT-007 허용 차이(E-1) · MT-002 리허설 중복 루트 빼기(E-3) · MT-163 `--trust builtin`·바이트 동일 = 예제 목록 기준(E-4·E-5) · **새 MT-165**(JSON Schema 내보내기 — OD-27 (c), E-16) · MT-170 = 비교기 시험(E-6) · MT-171 G-1′ 갈래 · §9.2 `--export-schema` · §13.1·§14.1 U-MS-08 해소 | P5-S(Queen 배정) |
| 2026-12-12 | 0.7.12 | **P5-T 단계 1a — G-1·G-3 실행 경로**(Queen 결정 Q-T1 · P5-T N-T02, 근거 `docs/phase-reports/PHASE5_NOTES_T.md` — 검증 코드 이름·개수 157·런타임 코드 5·케이스 수 164 불변): 10.3절 G-1 = 게이트 판정 대상 콘텐츠 병합 목록 `tools/ci/check_core_untouched.json`(Queen이 병합마다 한 줄 · `since`) + CI `--phase ≥ 5` CU 단계(`check_core_untouched.sh --list`, C9 CU1 — 목록 0·uncovered = FAIL) · G-3 = CI `--rehearsal` PR 단계(`tools/ci/plug_rehearsal.py run`, 한도 6000 s, C9 PR1) · 게이트 명령 줄 · 예제 `sky_garden` 문장(world.description ko·en)과 NPC 줄 키(`npc_poppy.thanks` → `board_line`, invalid/03 덮어쓰기 파일 포함)를 글자 수 규칙 안으로 — 사본 `tests/fixtures/modules/rehearsal/sky_garden` 같은 커밋(MT-163) | P5-T(Queen 배정) |
| 2026-12-12 | 0.7.13 | **Phase 5 단계 1.5 통합 수정 · Core 0.2.0**(Queen D-098 — 반영 P5-I0, 반영표 `docs/phase-reports/PHASE5_NOTES_I0.md` — **검증 코드 이름·개수 157·런타임 코드 5·케이스 수 164 불변**): §3.4 "P5 새 선택 필드" 표에 `presentation.fog_reveal`(`STAGE_WRONG_TYPE` · `REF_UNKNOWN_ID`) · `presentation` 모르는 키 경고(`STAGE_UNKNOWN_FIELD` — DATA_MODEL R-5와 코드를 맞춤) · `REF_UNKNOWN_ID` 설명 보충 · §2.2 표 W2·W3 `learning_categories`를 모듈 데이터와 맞춤(P5-C2·C3 요청). 데이터 결함(잠긴 함수 정의 + `max_functions` 기본 0 · 미리 만든 변수 선언 누락)은 기존 `STAGE_PROGRAM_INVALID`(부팅 G7 = 첫 해답 · FULL F3 = 모든 해답)로 잡힘을 시험으로 보임(Q-C4-1 — 보강 불필요). JSON Schema 사본 다시 냄(MT-165) | P5-I0 |
| 2026-12-12 | 0.7.14 | **Core PATCH 0.2.2 — 심볼릭 링크 런타임 관문**(Queen D-103 ④ — 반영 P5-F2, 근거 R-α RA-08 · 메모 `docs/phase-reports/PHASE5_NOTES_F2.md` 7번 — **검증 코드 이름·개수 157·런타임 코드 5 불변**): §2.1 어디에 있든 오류인 파일에 심볼릭 링크(`SECURITY_FORBIDDEN_FILE_TYPE` · `details.what = symlink`) + 까닭 · §3.4.2 표 행 · 출처 계약 `ModuleSourcePort.list_links` | P5-F2 |
| 2026-12-12 | 0.7.15 | **G-1 두 점 · first-parent**(Queen D-105 — 반영 Queen, 근거 R-α RA-04 · P5-I2 정본 요청 `docs/phase-reports/PHASE5_NOTES_I2.md` 5절 — **검증 코드 이름·개수 157·런타임 코드 5·케이스 수 164 불변**): 10.3절 G-1 = 세 점 `M^1...M^2`에 더해 두 점 `M^1..M`(병합 커밋 안 편집) · `--list` first-parent(선언 안 된 `modules/` 커밋 = FAIL, `undeclared=`) · 콘텐츠 가지 자체 CU1 FAIL = 뜻대로(임시 병합으로 G-1′, Q-I2-1) · G-1′도 두 점 · 12.3절 MT-171 새 사례 8(같은 ID) | Queen |
| 2026-12-13 | 0.7.16 | **부팅 측정 지점 현황**(Queen D-106 — 근거 P5-M `docs/phase-reports/PHASE5_NOTES_M.md` 8절 5번, **검증 코드·런타임 코드·케이스 수 불변**): 11.1절 측정 지점 네 개가 아직 제품 로그가 아님을 적고, P5 값은 벤치 재현임 · 제품 계측 한 줄 = Phase 6 Core 후보 | Queen |
| 2026-12-13 | 0.7.17 | **정본 맞춤**(Queen — Phase 5 단계 7 · 게이트 run `20261212T220128Z-4e99025-fzva` PASS 뒤 보고서와 같은 커밋 · 문서만, **검증 코드·런타임 코드·케이스 수 불변**): 10.3절 G-3 외부 한도 6000 → 11000 s(D-106에서 이미 바꾼 CI 값을 이 절에 반영) · 동결 규칙 1에 지금 `minimum_core_version`(W2 0.2.1 · W3 0.2.0 · W4 0.2.2 — P5-C5 G-1′, D-103 ②)을 덧붙임 | Queen |
| 2026-12-13 | 0.7.18 | **Phase 6 착수 계약**(Queen D-111·D-112 — `docs/phase-reports/PHASE6_PLAN.md` "단계 0 — 계약 목록" 5·10, 반영 P6-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_S.md`): 3.4.11절 끝 **"P6 새 선택 필드가 내는 코드" 표**(`hub.collectibles` — 꼴 = WORLD 공통 코드 · id = `ID_BAD_NSID`·`ID_FOREIGN_NAMESPACE`·`ID_DUPLICATE` · 마커 경로 = `REF_MARKER_MISSING`·`REF_MARKER_WRONG_TYPE`(F — 런타임은 그 바람방울만 빼고 월드를 연다) · `visible_when` = `REF_UNKNOWN_ID`·`REF_UNLOCK_TARGET_MISSING` · 옛 Core = `WORLD_UNKNOWN_FIELD`) · `ID_FOREIGN_NAMESPACE`·`REF_MARKER_MISSING`·`REF_MARKER_WRONG_TYPE` 행 보충 · **10.3절 "Phase 6" 줄**(Core 0.3.0 MINOR 한 번 → 태그 → 모듈 G-1′ 네 번 · 태그 전 모듈 금지 · 태그 뒤 = 0.3.x PATCH 보고 · `minimum_core_version` 0.3.0 · CU1·PR1 P6도 필수) · 12.3절 MT-046·048·054·055·153에 바람방울 경우 덧붙임(새 ID 없음 — 추출기 MT 번호 규칙). **새 코드 없음 — 157 · M6 · `--list-codes` 불변, 케이스 수 164 불변** | P6-S |
| 2026-12-13 | 0.7.19 | **Phase 6 단계 1.5 정본 동기화**(Queen D-115 — `docs/phase-reports/PHASE6_STEP15_BRIEF.md` 5절 7, 반영 P6-ID(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`): 3.4절 코드 표 `REF_MARKER_WRONG_TYPE` 행 · 3.4.11절 끝 "P6 새 선택 필드" 표 `collectibles[].marker` 런타임 문장 — 바람방울 마커가 `Node3D` 계열이 아니면 런타임에도 이 코드(그 방울만 빼고 월드는 연다 · 로그 WARN — P6-EX N-EX-02) · 6.2절 미션 시작 = 수락 → `intro_cutscene` → 스테이지(Q-EX-1 · N-EX-06). **새 코드 없음 — 157 · M6 · `--list-codes` 불변, 케이스 수 164 불변** | P6-ID |
| 2026-12-14 | 0.7.20 | **Phase 6 단계 6 정본 동기화 2**(Queen D-116 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 5절 2, 반영 P6-ID2(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`): 3.4절 `REF_UNKNOWN_CORE_ASSET_KEY` 행 · 3.6.3절 Core 자산 키 행 = world `theme.music`만 Core 키 `core.music.*`를 받고 자산 키 표에서 확인, 다른 종류 Core 키 · 모듈 밖 경로는 `WORLD_BAD_VALUE`(CR-I0-10 · BUG-0065 — 구현대로) · 6.2절 미션 끝 차례 = 완료 대사 → `mission_outro` 컷신 → (월드 완료면) 완료 컷신, 끝나면 보코는 컷신 전 자리(N-EX-08). 코드 이름 · 개수 157 · 케이스 수 164 불변 | P6-ID2 |
| 2026-12-18 | 0.7.21 | **Phase 6 단계 6 통합 정본 줄**(Queen D-120 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 8절 3 · 5, 반영 P6-I1(Queen 배정) — ID2 메모 5절 "I1 확인 요청" 3, F2 메모 5절 요청, F3 Q-F3-1): 2.1절 모듈 트리 · 최상위 허용 항목에 `third_party.md`(선택 — 모듈 자산 대장, Core 대장 또는 모듈 대장이면 C4 통과 · 예제 sky_garden 대장) · 3.4절 머리 "심각도가 조건에 따라 갈리는 코드"와 3.4.1 `F_BAD_VALUE` 행 · 3.8절 표에 `LOC_BAD_VALUE` 글 안 태그 꼴 · 제어 문자 · 양방향 제어(BUG-0083 — 기존 코드 재사용). 코드 이름 · 개수 157 · 케이스 수 164 불변 · M6 `checks ≥ 157` 그대로 | P6-I1 |
| 2026-12-19 | 0.7.22 | **Phase 7 착수 계약**(Queen D-127 Q-PB-5 · 사용자 D-128 — `docs/phase-reports/PHASE7_PLAN.md` "단계 0 — 계약 목록" 10, 반영 P7-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE7_NOTES_S.md`, **검증 코드·런타임 코드·코드 이름·개수 157 · 케이스 수 164 불변**): 10.3절 "Phase 7" 줄 — 단계 1 Core 고침은 main에 병합(판 그대로) · 단계 3 통합 뒤 **Core 0.3.3 PATCH 태그 한 번** · 태그 뒤는 0.3.x PATCH로 보고 · 모듈 `minimum_core_version` 0.3.0 그대로(새 요구 없음) · OD-30 설정 키가 생기면 MINOR 따로 판단 · CU1 · PR1 `--phase 7` 필수 | P7-S |
| 2026-12-19 | 0.7.23 | **Phase 7 단계 1 Core 고침 — BUG-0088**(Queen D-130 — `docs/phase-reports/PHASE7_STEP1_BRIEF.md` P7-O3, 반영 P7-O3(Queen 배정) — 메모 `docs/phase-reports/PHASE7_NOTES_O3.md` 4절): 2.1절 모듈 트리(`README.md` → `readme.md`) · **최상위 허용 항목** `README.md` · `CREDITS.md` · `LICENSE.txt` → `readme.md` · `credits.md` · `license.txt` — 같은 절 이름 규칙(`FILE_BAD_NAME` 오류)과 어긋나 문서대로 두면 격리되던 결함. 검증기 `ModuleValidator.TOP_FILES` 같이 고침(10.3절 "Phase 7" 1 — 단계 1 Core 고침이라 판은 그대로, 단계 3 뒤 0.3.3 PATCH 태그에 든다 · 모듈 `minimum_core_version` 0.3.0 그대로), 대문자 이름은 지금처럼 `FILE_BAD_NAME` · 회귀 `tests/module/test_module_top_files.gd`(`## @test-id BUG-0088`). **새 코드 없음 — 코드 이름 · 개수 157 · M6 · `--list-codes` 불변, 케이스 수 164 불변** | P7-O3 |
| 2026-12-21 | 0.7.24 | **Phase 7 단계 6 정본 맞춤 — 태그 이름**(Queen D-155 Q-S-12 — `docs/phase-reports/PHASE7_STEP6_BRIEF.md` P7-T2 5번, 반영 P7-T2(Queen 배정) — 메모 `docs/phase-reports/PHASE7_NOTES_T2.md`): 10.3절 "Phase 6" 1번의 "`v0.3.0` 태그" → 실제 태그 이름 꼴 `core-v0.3.0` · "Phase 7" 2번에 판 줄(`core-v0.3.3` → 단계 6 **0.3.4** PATCH 한 번 → `core-v0.3.4` 태그 — Queen). 규칙 · 코드 이름 · 개수 157 · M6 · 케이스 수 164 불변 | P7-T2 |
| 2026-12-22 | 0.7.25 | **Phase 8 판 규칙**(Queen D-166 · 사용자 D-165 · D-167 U-P8-1 — 계획 `docs/phase-reports/PHASE8_PLAN.md`, 반영 P8-S(Queen 배정) — 메모 `docs/phase-reports/PHASE8_NOTES_S.md`): 10.3절에 "Phase 8" 줄 — ① Core 0.3.4 동결 · 릴리스 판 = Core 판 · 1.0.0 안 함(MAJOR 일치 규칙 때문에 네 모듈 격리) ② Core PATCH는 꼭 필요할 때만 모아서 0.3.5 한 번(같은 커밋 · 태그 한 번 · 다시 포장) ③ 모듈 데이터 그대로 ④ 프리셋 · 도구 · 시험 · 문서는 허용하되 전부 나열 ⑤ 릴리스 builtin 프로필(D-034 — 같은 게이트 커밋 FULL PASS + 출시 PCK 모듈 바이트 = 커밋, TEST_PLAN 181) ⑥ CU1 · PR1 `--phase 8` 필수. 규칙 · 코드 이름 · 개수 157 · M6 · 케이스 수 164 불변 | P8-S |
| 2026-12-22 | 0.7.26 | **Core 0.3.5**(Queen D-176): 10.3절 "Phase 8" 2에 올린 까닭과 다시 얼림. 규칙 · 검증 코드 · 케이스 불변 |
| 2026-12-22 | 0.7.27 | **모듈 글꼴 = 오류**(Queen D-180 · P8-N — `docs/phase-reports/PHASE8_NOTES_N.md` 3절): §2.1 금지 파일에 글꼴 아홉 종류(전에는 `FILE_UNEXPECTED` 경고 — PRD REQ-MOD-910과 맞춤) · 10.3절 "Phase 8" 2에 태그 전 더 넣은 것. 검증 코드 이름 · 개수 157 불변 |
| 2026-12-22 | 0.7.28 | **모듈 대장과 출시 고지 글**(Queen D-182 · BUG-0140): §2.1 — 서드파티 행이 없는 모듈 대장은 포장을 막지 않음, 있으면 출시 도구를 먼저 넓힘. 검증 규칙 · 오류 코드 불변 |
| 2026-12-26 | 0.7.29 | **그림 다듬기**(Queen D-198): 10.3절에 네 모듈 1.1.1의 G-1′ 병합 한 번과 순서. 규칙 · 검증 코드 · 케이스 불변 |

---

## 부록 A. REQ 추적표 (Queen QD-5)

PRD v0.2의 Must REQ 중 담당 열에 MODULE_SYSTEM(MS)이 있는 것 **전부(66개)** — 근거 데이터 `docs/_shared/review/r2/out/req_coverage.json`(R2 검토 스크립트 출력). "주/부" = PRD 담당 열의 첫째가 MS인가. 다루는 절은 이 문서의 절이고, 대표 검증 코드·테스트를 함께 적는다.

| REQ | 요지 | 주/부 | 다루는 절 |
|---|---|---|---|
| REQ-WORLD-001 | 4개 월드 | 부(GD) | §2.2(4개 모듈 배치), §9.5(P5 게이트 "4개 월드 정상 등록") |
| REQ-MOD-001 | 모듈형 게임 아키텍처 | 주 | §1(개념·생명주기), §10(새 월드 추가) |
| REQ-MOD-002 | 월드 콘텐츠 독립 관리 | 주 | §2.1(디렉터리 규약·경계 규칙), §3.6.3(Core와 연결하는 표면) |
| REQ-MOD-003 | World Manifest | 주 | §3.3(Manifest 유효성), §3.4.1·§3.4.3(코드) — 필드 정본 DATA_MODEL §9.2 |
| REQ-MOD-006 | Stage Scenes | 부(DM) | §2.1(`scenes/`), §3.6.2(스크립트·실행 가능한 데이터 없는 씬 검사 — v0.4)·§3.6.2a(허용 목록), §11.3(`stage` 범위 해제) — MT-180~188 |
| REQ-MOD-011 | World Assets | 주 | §2.1(`assets/` 허용 확장자), §11.2·§11.3(월드 진입 로드·해제) |
| REQ-MOD-012 | Optional Scripts | 주 | §6(신뢰 수준·HookHost·로드 시점·보완책), §3.6.1(S-1~S-9) — MT-008·MT-080 |
| REQ-MOD-013 | Core 무수정 등록 | 주 | §10.2(0줄 체크리스트 + 경계 상자: 기존 규칙 어휘 안의 월드, 새 규칙 = Core MINOR — OD-33 승인 D-039 · P5 적용 D-094), §10.3(G-1·G-1′·G-3 자동 판정 · 동결 규칙) — MT-170·MT-171 |
| REQ-MOD-014 | 월드별 별도 모듈 | 주 | §2.2, §4.2(I-1·I-5), §8.3 — MT-007 |
| REQ-MOD-015 | 월드별 독립 실행 | 주 | §8 머리 상자(해석, 사용자 확인 권장), §8.1(개발용 런처), §8.3 — MT-006 |
| REQ-MOD-016 | 월드별 콘텐츠 검증 | 주 | §8.2(단독 검증), §9(CLI) — MT-160 |
| REQ-MOD-017 | 등록 절차 1 디렉터리 생성 | 주 | §10.1 1행 |
| REQ-MOD-018 | 등록 절차 2 manifest 작성 | 주 | §10.1 2행 |
| REQ-MOD-019 | 등록 절차 3 월드 메타데이터 | 주 | §10.1 3행 |
| REQ-MOD-020 | 등록 절차 4 스테이지 정의 | 주 | §10.1 4행 |
| REQ-MOD-021 | 등록 절차 5 씬·리소스 | 주 | §10.1 5행, §2.1 |
| REQ-MOD-022 | 등록 절차 6 모듈 검증 | 주 | §10.1 6행, §3(검증 파이프라인) |
| REQ-MOD-023 | 등록 절차 7 World Registry 등록 | 주 | §10.1 7행, §1.4(부팅 자동 등록), §5.3(`WorldRegistry`) |
| REQ-MOD-025 | manifest `module_id` | 주 | §3.4.3 `ID_BAD_MODULE_ID`·`MANIFEST_ID_DIR_MISMATCH`·`ID_DUPLICATE_MODULE` — MT-011·MT-022·MT-033·MT-034·MT-050 |
| REQ-MOD-026 | manifest `module_version` | 주 | §3.4.3 `VERSION_BAD_SEMVER`, §5.4 — MT-012·MT-023·MT-065 |
| REQ-MOD-027 | manifest `minimum_core_version` | 주 | §3.4.3 `VERSION_CORE_TOO_OLD`·`VERSION_CORE_MAJOR_MISMATCH`·`VERSION_FEATURE_TOO_NEW`, §5.4 — MT-013·MT-060~062·MT-064 |
| REQ-MOD-028 | manifest `display_name` | 주 | §3.4.1(`MANIFEST_BAD_VALUE` — 키가 아닌 문장), §3.8(`LOC_MISSING_KEY`) — MT-014·MT-025 |
| REQ-MOD-029 | manifest `description` | 주 | §3.4.1, §3.8 — MT-015·MT-026 |
| REQ-MOD-030 | manifest `thumbnail` | 주 | §3.4.4 `REF_RESOURCE_NOT_FOUND`·`REF_BAD_ASSET_TYPE`, §3.4.9 `SIZE_THUMBNAIL`, §11.3 — MT-016·MT-027·MT-040 |
| REQ-MOD-031 | manifest `entry_scene` | 주 | §3.4.4(`REF_*`·마커), §3.6.2(스크립트 없음), §5.2(`ModuleProbePort.probe_scene`), §13.2.1(external) — MT-017·MT-028·MT-041·MT-046 |
| REQ-MOD-032 | manifest `stage_list` | 주 | §3.4.3 `ID_DUPLICATE_STAGE`·`ID_STAGE_FILE_MISMATCH`, §3.4.4 `REF_FILE_NOT_FOUND`, §3.4.9 `SIZE_TOO_MANY_STAGES` — MT-018·MT-029·MT-042·MT-051·MT-052 |
| REQ-MOD-033 | manifest `dependencies` | 주 | §3.4.10(`DEP_*`), §5.4(해석 알고리즘) — MT-019·MT-030·MT-070~079 |
| REQ-MOD-034 | manifest `learning_categories` | 주 | §3.4.1(`MANIFEST_BAD_VALUE`), §3.4.5(`WORLD_CATEGORY_NOT_COVERED`) — MT-020·MT-031 |
| REQ-MOD-035 | manifest `supported_locales` | 주 | §3.4.3 `LOC_REQUIRED_LOCALE_MISSING`, §3.8(ko·en 신뢰 무관 필수), §2.1 `FILE_UNDECLARED_LOCALE` — MT-021·MT-032·MT-043 |
| REQ-MOD-036 | 검증 「Manifest 유효성」 | 주 | §3.3, §3.4.1~§3.4.3, §3.5 — MT-010~037 |
| REQ-MOD-037 | 검증 「필수 리소스 존재」 | 주 | §3.3, §3.4.2·§3.4.4 — MT-040~045 |
| REQ-MOD-038 | 검증 「씬 참조 유효성」 | 주 | §3.3, §3.4.4(마커), §3.6.2, §5.2 — MT-046~048 |
| REQ-MOD-039 | 검증 「Stage ID 중복」 | 주 | §3.3, §3.4.3, §3.4.2(`JSON_DUPLICATE_KEY`) — MT-050~057 |
| REQ-MOD-040 | 검증 「의존성 호환성」 | 주 | §3.3, §3.4.10, §5.4 — MT-070~079 |
| REQ-MOD-041 | 검증 「Core 버전 호환성」 | 주 | §3.3, §3.4.3, §5.4 — MT-060~067 |
| REQ-MOD-042 | 검증 「잘못된 데이터 구조」 | 주 | §3.3, §3.4.1·§3.4.5·§3.4.6, §3.5, §3.9 — MT-100~109·MT-140~149 |
| REQ-MOD-043 | 보안 「데이터와 실행 코드 구분」 | 주 | §3.6.4(코드 문자열 비실행), §2.1(셰이더·네이티브 금지), **§3.6.2·§3.6.2a(씬의 실행 가능한 데이터 금지 — v0.4, R3 실측 E-12 / uid 우선·재귀 — v0.5, E-14~E-16)**, §6 — MT-094·MT-180~194 |
| REQ-MOD-044 | 보안 「외부 스크립트 무조건 실행 안 함」 | 주 | §3.6.1(S-1), §6.1(external 씬도 실행 데이터 규칙 전체 통과 전 로드 안 함 — v0.4)·§6.3 — MT-087·MT-089·MT-181 |
| REQ-MOD-045 | 보안 「허용된 인터페이스만 연결」 | 주 | §3.6.3(표면 목록·`presets.json` 값 목록·씬 내용 행 — v0.4), §3.6.2a(씬 트리 경로 차단), §3.6.2 ①(uid를 푼 실제 대상 — v0.5) — MT-183·MT-188·MT-191 |
| REQ-MOD-046 | 보안 「잘못된 모듈 격리」 | 주 | §4.2(I-1~I-8), §1.3(상태), §4.4(아이·보호자) — MT-150·MT-151 |
| REQ-MOD-047 | Creator SDK 기반 | 주 | §13.1, §13.2.1(external 형식·확장 지점), §13.3, `examples/` |
| REQ-MOD-901 | 데이터 기본 모듈 | 주 | §2.1, §2.2, §6.1 — MT-081·MT-082 |
| REQ-MOD-902 | 메커닉 레지스트리 | 부(DM) | §3.9(메커닉 ID·`timed_platform` TPV-1~5) — MT-009·MT-140·MT-146 |
| REQ-MOD-904 | 자동 발견 | 주 | §1.2·§1.4 — MT-004 |
| REQ-MOD-905 | 실패 격리 방식 | 주 | §4.1(보고), §4.2, §4.4 — MT-150 |
| REQ-MOD-906 | 버전 체계 | 주 | §5.4(`SemVer`) — MT-067 |
| REQ-MOD-907 | Optional Script 실행 조건 ①~⑤ | 주 | §3.6.1(S-1~S-9), §6.2~§6.4 — ① MT-087 ② MT-081 ③ MT-082 ④ MT-084·MT-085 ⑤ MT-080, 다 채운 것 MT-008 |
| REQ-MOD-908 | 씬에는 스크립트 없음 | 주 | §3.6.2, §3.4.9 `SECURITY_SCENE_HAS_SCRIPT` — MT-088 |
| REQ-MOD-909 | 잠금 해제·표시 순서는 world.json | 부(DM) | §2.2, §1.4 끝, §5.5 — MT-003·MT-153 |
| REQ-MOD-910 | 모듈 파일 허용·금지 목록 | 주 | **§2.1(정본, D-033)** — MT-092 |
| REQ-MOD-911 | JSON 어휘 검사 단계 | 주 | §3.5.4, §9.5(P8 릴리스 게이트) — MT-108 |
| REQ-L10N-901 | 번역 파이프라인 | 부(ARC) | §7.1 — MT-005 |
| REQ-L10N-903 | 모듈 번역 등록 방식(메인 도메인) | 부(ARC) | §7.3, §7.1 3번 — MT-005·MT-151 |
| REQ-TEST-010 | Integration 「Module Registry 연동」 | 부(TP) | §12.1(통합), §12.3 A·L — MT-001·MT-004·MT-150 |
| REQ-TEST-013 | Module Test 「정상 모듈 로딩」 | 부(TP) | §12.3 A(MT-001~009) |
| REQ-TEST-014 | Module Test 「잘못된 Manifest」 | 부(TP) | §12.3 B(MT-010~037) |
| REQ-TEST-015 | Module Test 「누락된 리소스」 | 부(TP) | §12.3 C(MT-040~048) |
| REQ-TEST-016 | Module Test 「중복 ID」 | 부(TP) | §12.3 D(MT-050~057) |
| REQ-TEST-017 | Module Test 「버전 불일치」 | 부(TP) | §12.3 E(MT-060~067) |
| REQ-TEST-018 | Module Test 「의존성 오류」 | 부(TP) | §12.3 F(MT-070~079) |
| REQ-PROC-009 | Phase 0 산출물 MODULE_SYSTEM.md | 주 | 이 문서 전체, 머리 표(관련 REQ)·이 부록 |
| REQ-PROC-104 | P0 게이트 「모듈 확장 전략 확정」 | 주 | manifest 11필드 = 이 표의 manifest 필드 11행(MOD 025~035)(필드 정본 DATA_MODEL §9.2), 검증 7항목의 오류 코드 = §3.3·§3.4, 등록 7단계 = §10.1, 보안 4원칙 = §3.6·§6(REQ-MOD-043~046 행), 예시 모듈 = `examples/`·§13.3 |
| REQ-PROC-151 | P5 「4개 월드 정상 등록」 | 부(TP) | §2.2, §9.5 게이트 표 — MT-002 |
| REQ-PROC-152 | P5 「모듈 검증 기능 정상」 | 부(TP) | §9.5, §12(163케이스 — v0.4 G′ 11 추가, v0.5 G′ 4 추가, v0.6 G′ 1 추가) |
| REQ-PROC-153 | P5 「모듈 간 독립성」 | 부(TP) | §8.3, §4.2 I-1, §1.4 — MT-006·MT-007 |
| REQ-PROC-154 | P5 「콘텐츠 추가 시 기존 월드 영향 없음」 | 부(TP) | §10.3(G-1~G-3), §8.3 — MT-170·MT-171 |
