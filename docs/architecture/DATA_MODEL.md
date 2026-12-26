# BoKo DATA_MODEL — 데이터 스키마 정본 (v0.7.19, 그림 다듬기 — `display.quality_auto`. 앞 판 v0.7.18, Phase 6 단계 6 — 통합 정본 줄)

| 항목 | 내용 |
|---|---|
| 목적 | BoKo의 모든 데이터 형식(콘텐츠 JSON, 프로그램 AST, 런타임 메시지, 저장 파일)을 **하나의 정본**으로 정의한다. 코딩 엔진(B1)·모듈 시스템(B2)·게임 디자인(B3)·UI/UX(B4)·품질(B5) 작업자는 이 문서를 계약으로 삼는다 |
| 범위 | 형식(필드·타입·필수·기본값·검증 규칙·버전)만 정한다. 블록별 속성 값과 명령·감지 의미는 `CODING_ENGINE.md`, 스테이지·보상 수치는 `GAME_DESIGN.md`, 검증 절차와 오류 코드 상세는 `MODULE_SYSTEM.md`, 화면 값 목록(카메라 프리셋·표정 등)은 `UI_UX_SPEC.md`가 채운다 |
| 작성 | A2 아키텍트 · 2026-11-28 · 상태 **Proposed** · v0.3 Stage B 제안 통합 I1(`docs/_shared/INTEGRATION_LOG_DM_AR.md`) · v0.4 수정 라운드 1(F6, 2026-11-29 — `docs/_shared/review/FIX_ROUND_1.md`) · **v0.5 수정 라운드 2**(G1, 2026-11-29 — `docs/_shared/review/ARCH_REVIEW.md` 대응, Queen `FIX_ROUND_2.md` QD-12~14) · **v0.6 수정 라운드 2-보충**(G3, 2026-11-29 — R3 재검증 `ARCH_REVIEW.md` §6 AR3-101·103, 문구 보충만 — 필드·버전 불변) · **v0.7 좁은 재검증 대응**(G4, 2026-11-29 — `ARCH_REVIEW.md` §7 AR3-202, 문구 보충만 — 필드·`schema_version` 불변) · v0.7.1 Queen 정정 · **v0.7.2 Phase 1 정본 동기화**(P1-F(Queen 배정), 2026-11-29 — 문구 보충만, `docs/phase-reports/PHASE1_DOCSYNC.md`) · **v0.7.3 Phase 1 수정 라운드 정본 반영**(P1-H(Queen 배정), 2026-11-29 — 필드·버전 불변, `PHASE1_DOCSYNC.md` §4) · v0.7.4 Phase 3 착수 계약(P3-S(Queen 배정), 2026-12-07 — Queen D-056 C-3: RunReport `exploration`·`started_by = instant`, U-DM-20 해소. 메모리 객체 필드라 저장 `schema_version` 불변) · v0.7.6 Phase 3 단계 6b 정본 마무리(P3-K(Queen 배정), 2026-12-08 — Queen D-066: CycleSpec `rule_params` · GoalStatus `message_args` · 보드 크기 칸 기준 — 파일 형식 불변) · v0.7.5 Phase 3 단계 6 정본 맞춤(P3-L, 2026-12-08 — Queen D-065: 메모리 객체·Core 상수·문구 규칙만 — 파일 형식·`schema_version` 불변, §17) · v0.7.7 Phase 4 착수 계약(P4-S(Queen 배정), 2026-12-08 — Queen D-074: HubSpec 선택 필드 `props`·허브 마커 규약 · 새 블록 카드 선택 키 · `presets.json` = 이름 목록 · 진행 클래스 위치 — 선택 필드만, `schema_version` 불변 M-1) · **v0.7.10 Phase 4 단계 6 정본 동기화**(P4-FD(Queen 배정), 2026-12-09 — Queen D-080·D-084·D-086: 보상 덮어쓰기 칸별 · 고정 마커 `WindRoadGate` · 잠긴 미션 진행 금지 · StageResult 선택 필드 자리(P6) · 안내 = 본 기록만 — 파일 형식·`schema_version` 불변, 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`) · **v0.7.11 Phase 5 착수 계약**(P5-S(Queen 배정), 2026-12-11 — Queen D-094·D-095 단계 0: 선택 필드 `hub.state_props[].hidden_when` · `completion.finale` · 스테이지 `solve_together` · RewardGrant `world_completed`(메모리 객체) · `fog_radius` 소비 계약 · Core 0.2.0 자산 키 이름 = GAME_DESIGN 9.8절 — 선택 필드만, 모든 `schema_version` 불변 M-1, 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`) · **v0.7.12 Phase 5 단계 1.5 통합 수정 · Core 0.2.0**(P5-I0, 2026-12-12 — Queen D-098: §7.12 선택 필드 `presentation.fog_reveal` · StagePresentation 모르는 키 = 경고(R-5) · §7.8 3단계 유령 = 첫 성공 기준 해답 · §7.6 `max_functions` 기본값 문구 — 선택 필드만, 모든 `schema_version` 불변 M-1, 반영표 `docs/phase-reports/PHASE5_NOTES_I0.md`) · **v0.7.13 Phase 5 단계 2 키 꼴 동기화**(P5-CQ(Queen 배정), 2026-12-12 — Queen D-099: §3.2 모듈 키 꼴 `<module_id>.stage.<local_id>.goal.<name>`(목표 칩 `label_key` — §7.5 · UI_UX_SPEC §1.3 · text_limits `goal_label`) 행 — 문구만, 모든 `schema_version` 불변 M-1, 반영표 `docs/phase-reports/PHASE5_NOTES_CQ.md`) · v0.7.14 Core PATCH 0.2.1(Queen D-101 — 7.6절 프리셋 변수 선언 규칙 한 줄, 구현 P5-F1) · **v0.7.15 Phase 6 착수 계약**(P6-S(Queen 배정), 2026-12-13 — Queen D-111·D-112: §11 Core 꾸미기·업적 카탈로그 꼴 · §11.3 조건 `hub_collectibles_total` · §8.2.2 `hub.collectibles`(U-DM-18 해소) · §12.3 저장 새 선택 필드 셋 — 선택 필드만, 모든 `schema_version` 불변 M-1, 반영표 `docs/phase-reports/PHASE6_NOTES_S.md`) · **v0.7.16 Phase 6 단계 1.5 정본 동기화**(P6-ID(Queen 배정), 2026-12-13 — Queen D-114·D-115: §8.2.2 바람방울 줍기 거리 · §10.8 `started_by` += `replay` · §11.2 둥근 안경 소켓 · §12.3 기본 꾸미기 입기 = 칸 null · 플레이 시간 멈출 때 더함 — 문구만, 모든 `schema_version` 불변 M-1, 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`) · **v0.7.17 Phase 6 단계 6 정본 동기화 2**(P6-ID2(Queen 배정), 2026-12-14 — Queen D-116 · D-119: §8.2.2 방울 보너스 지급 표시 · 줍기 판정 때 · §11.1 스테이지 밖 업적 XP · §11.3 「모든 월드」 = 설치된 모든 월드 · §12.3 선택 필드 `hub_collectibles_bonus` · 깨진 선택 키만 버림 — 선택 필드 · 문구만, 모든 `schema_version` 불변 M-1, 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`) · **v0.7.18 Phase 6 단계 6 통합 정본 줄**(P6-I1(Queen 배정), 2026-12-18 — Queen D-120: §12.3 `hub_collectibles_bonus` = bool · 쓰는 규칙 행 · 관대한 읽기 키마다 처리 · 누적 통계 상한 값 · §3.3 로캘 값 표시 꼴 — 선택 필드 · 문구만, 모든 `schema_version` 불변 M-1) |
| 관련 문서 | `docs/_shared/BRIEF.md`(D-001~D-038), `docs/_shared/ORIGINAL_SPEC.md`, `docs/architecture/ARCHITECTURE.md`, `docs/coding-system/CODING_ENGINE.md`, `docs/module-system/MODULE_SYSTEM.md`, `docs/game-design/GAME_DESIGN.md`, `docs/game-design/UI_UX_SPEC.md`, ADR-0005(AST·VM), ADR-0006(콘텐츠 모듈), ADR-0007(저장), ADR-0008(다국어) |
| 관련 요구(원문 절) | §4.1 B(ProgramModel·AST 예시), §4.1 C(World Module System 10요소), §5.1, §5.2(블록 속성 10종), §5.3, §6, §7(Manifest 11필드·검증 7항목·보안), §8(진행·보상·평가 기준), §11.1(저장 7항목), §11.2(다국어) |
| 관련 REQ ID (PRD §0.2) | **담당 Must REQ 전부와 다루는 절 = 부록 A REQ 추적표**. 요약 — 블록: REQ-BLOCK-027~036(속성 10종)·037~041·901~902 / 프로그램: REQ-EXEC-001·002·902·903 / 좌표: REQ-ARCH-902 / 모듈: REQ-MOD-003~012(구성요소)·025~035(manifest 필드)·036~046(검증·보안)·901~906 / 진행: REQ-PROG-002~016·901~903 / 저장: REQ-SAVE-001~011·901·902 / 다국어: REQ-L10N-003·006·901·902 |
| 반영한 BRIEF 개정 | D-008 개정(Optional Scripts 조건부 실행 → manifest `scripts`, §9.5), D-023(인앱 결제·외부 링크 없음 → R-8), D-026(실패 압박 완화 → §7.7·§11.1), D-027(`repeat_forever` → §4·§5), 용어 Reset/Restart·Challenge Stage·Script Hook, BRIEF §8 스파이크 함정 / v0.3: D-030(씬 = 데이터, §9.4), **D-031(전역 `tick`·`timed_platform`, §6.2·§6.3·§6.4·§10)**, D-032(경고/종료 실패, §10.6), D-033(모듈 파일 정본 = MODULE_SYSTEM §2.1, §9.4), D-034(어휘 검사 단계·번역 도메인, §1.2·§3), D-035(문구 톤, §3), D-036(UI 배율 자동, §12.4), D-038(보드·별점 기본안, §1.5·§7.7), BRIEF §8 B2(`load()` = 코드 실행, §9.5) / **v0.5**: D-030 개정(실행 가능한 데이터 금지 → §9.4·§9.5·§1.1 `scene_rules`), Queen QD-12(시도 ID → §10.9 `attempt_id`)·QD-13(단일 인스턴스 잠금·충돌 사본 → §1.1 `boko.instance_lock`·§12.1·§12.5) |

> **정본 규칙**: 이 문서와 다른 문서의 스키마가 다르면 이 문서가 이긴다. 바꾸려면 자기 문서의 "브리프 변경 제안"에 적어 A2(아키텍트)에게 넘긴다. 메커닉 ID 추가 권한은 A2에게만 있다(BRIEF §5).

---

## 0. 이 문서를 쓰기 위해 실측한 사실 (Godot 4.7.2.stable, 2026-11-28)

스크래치(`<scratchpad>/A2/p/`)의 headless 스크립트로 확인했다. 명령: `godot --headless --path . --script main4.gd`.

| # | 확인 내용 | 결과 | 이 문서에 준 영향 |
|---|---|---|---|
| F-1 | `JSON.parse_string('{"a": 1}')` 의 `a` 타입 | **`float`(1.0)** — 정수도 모두 float로 읽힌다 | 모든 `int` 필드는 로더가 "정수인지" 검사 후 `int()`로 변환(§1.3) |
| F-2 | `9007199254740993` 파싱 | `9007199254740992.0` (2^53 넘으면 정밀도 손실) | 정수 범위를 ±2^31−1로 제한 |
| F-3 | `JSON.stringify({"x": 3, "f": 3.0})` | `{"f":3.0,"x":3}` — int는 `3`, float는 `3.0`로 쓴다. 키는 정렬된다 | 저장 시 int 필드는 GDScript `int`로 들고 있어야 `3`으로 기록됨 |
| F-4 | `JSON.new().parse('{"a": 1,}')` (끝 쉼표) | **오류 아님**(err=0) | Godot JSON은 관대하다 → 끝 쉼표는 허용되는 것으로 간주, 저작 규칙으로만 금지 |
| F-5 | `parse('{"a": 1, "a": 2}')` (중복 키) | **오류 아님**, 마지막 값(2) 사용 | Godot `JSON`으로는 중복 키를 알 수 없다 → 모듈 검증기가 **별도 토큰 검사로 중복 키를 잡는다**(§1.2 R-6, A1 TECH_SPIKE_REPORT §6.3) |
| F-6 | 런타임 `Translation.new()` + `add_message` + `TranslationServer.add_translation` | `translate("core.ui.run")` → "실행" | 다국어 카탈로그를 JSON으로 두고 런타임 등록(D-012, ADR-0008) 가능 |

A1 스파이크(`docs/architecture/TECH_SPIKE_REPORT.md` §6, §8)가 따로 확인한 것 중 이 문서에 쓴 것: `JSON.get_error_line()`은 **0부터** 센다(사람에게 보일 땐 +1, §13) · 내보낸 빌드에서 `FileAccess.file_exists("icon.png")`는 false, `ResourceLoader.exists()`는 true · 디렉터리 나열은 `ResourceLoader.list_directory()`가 원래 이름을 준다(`DirAccess`는 `.import`/`.remap`) · `.json`은 필터 없이도 PCK에 들어간다 · `load(path).new()`는 추상 클래스도 만든다(→ §9.5 스크립트 검사).

---

## 1. 공통 규약

### 1.1 파일과 문서 머리

- 인코딩 UTF-8(BOM 없음), 줄바꿈 LF, 들여쓰기 2칸(권장). 파일 확장자 `.json`.
- **모든 JSON 문서의 최상위는 객체**이고, 다음 두 필드로 시작한다.

| 필드 | 타입 | 필수 | 설명 | 검증 |
|---|---|---|---|---|
| `format` | string | Y | 문서 종류 식별자 | 아래 표의 값 중 하나. 기대한 값과 다르면 오류 |
| `schema_version` | int | Y | 그 문서 종류의 형식 버전 | 1 이상. Core가 지원하는 범위 밖이면 오류(저장 파일은 §12.5) |

| `format` | 파일 위치 | 현재 `schema_version` | 정의 절 | 소유 |
|---|---|---|---|---|
| `boko.manifest` | `modules/<module_id>/manifest.json` | 1 | §9 | 모듈 |
| `boko.world` | `modules/<module_id>/world.json` | 1 | §8 | 모듈 |
| `boko.stage` | `modules/<module_id>/stages/<local_id>.json` | 1 | §7 | 모듈 |
| `boko.program` | 스테이지 안(`starter_program`, `reference_solutions[].program`), 저장 파일 안(`drafts`) | 1 | §5 | — |
| `boko.locale` | `localization/<locale>/*.json`(Core), `modules/<module_id>/locales/<locale>.json` | 1 | §3 | Core·모듈 |
| `boko.blocks` | `core/data/blocks/blocks.json` | 1 | §4 | Core(B1이 값 작성) |
| `boko.mechanics` | `core/data/mechanics/mechanics.json` | 1 | §6 | Core(A2) |
| `boko.progression` | `core/data/progression/*.json` | 1 | §11 | Core(B3가 값 작성) |
| `boko.learning` | `core/data/learning/categories.json` | 1 | §8.5 | Core |
| `boko.asset_keys` | `core/data/assets/asset_keys.json` | 1 | §1.6 | Core |
| `boko.module_script_rules` | `core/data/modules/module_script_rules.json` | 1 | §9.5 (규칙 내용 정본: MODULE_SYSTEM §6.4, ARCHITECTURE §5.12.3). v0.5: 선택 키 `scene_rules`(모듈 씬 허용 목록 — 정본 MODULE_SYSTEM §3.6.2a, 버전 불변) | Core(B2가 값 작성) |
| `boko.presets` | `core/data/presentation/presets.json` | 1 | §7.12 (값 정본: UI_UX_SPEC §4.7·§5.12, 와이어프레임 WF-03·WF-04, GAME_DESIGN) | Core(B4·B3가 값 작성) |
| `boko.save` | `user://saves/slot_1.json` | 1 | §12 | 런타임 |
| `boko.settings` | `user://settings.json` | 1 | §12.4 | 런타임 |
| `boko.module_report` | `user://logs/module_report.json` | 1 | §13 | 런타임 |
| `boko.update_feed` | `core/data/update/update_feed.json` | 1 | ADR-0033 | 새 버전을 묻는 곳 · 받는 곳 · 서명 확인용 공개 열쇠(0.6.0) |
| `boko.update` | GitHub 공개의 `BoKo-<버전>-update.json` 안 `payload` | 1 | ADR-0033 | `sign_update.py`가 만들고 서명 — 버전 · 꾸러미(이름 · 크기 · sha256) · 새로워진 것(언어마다 4줄 · 80자) |
| `boko.instance_lock` | `user://boko.lock/owner.json`(디렉터리 `boko.lock/` 자체가 잠금 — ARCHITECTURE §5.8 LK-1) | 1 | §12.1 | 런타임(v0.5, Queen QD-13) |

> `module_script_rules.json`·`presets.json`을 `tools/`가 아니라 `core/data/`에 두는 이유: `tools/**`는 내보내기에서 빠진다(ARCHITECTURE §10.2) — 부팅 검증·런타임(`ModuleScriptLoader`)·CI가 **같은 파일**을 읽어야 한다(MODULE_SYSTEM AP-1).

> `schema_version`은 **문서 종류별 정수**다(D-011, D-022). Core 버전(semver)과 별개다. 형식을 깨는 변경이면 올리고, Core는 문서 종류마다 "읽을 수 있는 최소~최대 버전"을 `CoreInfo.SUPPORTED_SCHEMAS`(ARCHITECTURE §12)로 선언한다.

### 1.2 JSON 저작 규칙 (R-1 ~ R-7)

| ID | 규칙 | 근거 |
|---|---|---|
| R-1 | 키는 `snake_case` 영어 소문자(D-003) | |
| R-2 | 끝 쉼표·주석 금지(표준 JSON). Godot는 끝 쉼표를 받아 주지만(F-4) 다른 도구가 거부한다 | 이식성 |
| R-3 | 사람이 보는 문장은 **넣지 않는다** — 모두 로컬라이즈 키(§3). 예외: `note`·`x_` 접두 필드(개발 메모, 게임에 표시 안 함) | 원문 §11.2 하드코딩 금지 |
| R-4 | `x_` 로 시작하는 키는 저작 메모용이며 로더가 경고 없이 무시한다 | 저작 편의 |
| R-5 | 그 밖의 **알 수 없는 키**: 콘텐츠 파일에서는 *경고*(무시하고 계속), 저장 파일에서는 **보존**(읽고 다시 쓸 때 그대로 둔다, §12.5) | 앞으로의 호환 |
| R-6 | 중복 키 금지. Godot `JSON`은 감지 못 하고 **뒤 값으로 조용히 덮는다**(F-5, BRIEF §8 B2) → 모듈 검증기가 파싱과 별도로 **어휘 검사**(중복 키·끝 쉼표·선행 0 숫자 — `StrictJsonScanner`, MODULE_SYSTEM §3.5)를 한다. 실행 맥락(D-034): CLI·CI·external 부팅·디버그 부팅 = **항상**, **릴리스 빌드의 builtin 부팅만 생략**(PCK 바이트 = CI 검사본, Phase 8 릴리스 게이트에서 FULL PASS 요구). 정수 필드 검사(§1.3)는 언제나 한다 | 원문 §14 "중복 ID", D-034 |
| R-7 | `null`은 "값 없음"을 뜻하며, 표에 "null 허용"이 없는 필드에 `null`을 쓰면 오류. 단 **기본값이 `null`인 선택 필드는 null 허용**으로 본다(타입 열에 `\|null`이 없어도 — 예: `world.map.map_anchor`, `hint.highlight_cells`는 기본 `[]`이므로 해당 없음) | MODULE_SYSTEM DMP-12 |
| R-8 | **URL을 담는 필드를 두지 않는다.** 모든 스키마에 웹 주소·외부 링크 필드가 없다. 로케일 문장에 `http://`·`https://`·`www.` 패턴이 있으면 검증 경고(builtin) / 오류(external) | D-023(외부 링크·인앱 결제 없음) |

### 1.3 타입 표기

| 표기 | JSON 실제 | 의미·검증 |
|---|---|---|
| `int` | number | 정수여야 한다: 로더는 `v == floorf(v)` 이고 `-2147483647 ≤ v ≤ 2147483647` 인지 확인 후 `int(v)`로 바꾼다(F-1, F-2). 소수면 오류 |
| `number` | number | 실수 |
| `bool` | true/false | |
| `string` | string | 길이 제한은 필드별 |
| `Cell` | `[x, z]` | int 2개 배열. 보드 범위 안(§7.2) |
| `Dir` | `"N"`,`"E"`,`"S"`,`"W"` | D-025. N = −Z(Godot 정면), E = +X, S = +Z, W = −X |
| `CoreId` | string | Core 소유 ID(블록·메커닉·목표 종류 등). `^[a-z][a-z0-9_]{0,31}$` |
| `NsId` | string | 모듈 네임스페이스 ID `<module_id>.<local_id>` (§2) |
| `LocKey` | string | 로컬라이즈 키(§3) |
| `AssetRef` | string | 자산 참조(§1.6) |
| `SemVer` | string | `^(0\|[1-9][0-9]*)\.(0\|[1-9][0-9]*)\.(0\|[1-9][0-9]*)$` (v1은 pre-release·build 표기 없음). 숫자 마디는 **최대 18자리**(int64 안전 범위 — 더 길면 형식 오류, Phase 1 `SemVer.parse` 실측 세부 v0.7.2) |
| `Color` | string | `^#[0-9a-fA-F]{6}$` |
| `UnixTime` | int | 1970-01-01 UTC 기준 초 |
| `Enum{a,b}` | string | 나열된 값 중 하나 |

### 1.4 좌표·방향 (D-025 형식화)

- 보드 칸 `Cell = [x, z]`. x는 서→동(+X), z는 북→남(+Z). 원점 `[0, 0]` = **북서쪽 모서리**. 칸 크기 1 m.
- 3D 위치(표현 계층): 칸 중심 = `Vector3(x + 0.5, h * HEIGHT_STEP, z + 0.5)`. `HEIGHT_STEP`의 값(권장 0.5 m)은 표현 계층 상수이며 도메인은 `h`(정수)만 안다.
- 보드 텍스트 행(§7.2 `tiles`)은 **첫 행이 z=0(북쪽)**, 행 안의 글자 순서가 x(서→동) — 지도를 읽는 방향과 같다.
- 회전: `turn_right` = 위에서 볼 때 시계 방향 N→E→S→W→N, `turn_left`는 반대.
- 방향 벡터: N=(0,−1), E=(1,0), S=(0,1), W=(−1,0) (x, z 증분).

### 1.5 크기 한도 (보안·성능 — D-008, 원문 §7·§10)

로더·검증기는 다음 한도를 넘으면 **오류**로 처리한다(파싱 전에 파일 크기부터 본다). 값은 Phase 0 제안이며 B1·B3가 줄일 수 있고 늘리려면 A2와 합의한다.

| 대상 | 한도 |
|---|---|
| `manifest.json`, `world.json` 파일 크기 | 각 256 KiB |
| 스테이지 JSON 파일 크기 | 512 KiB |
| 로케일 JSON 파일 크기 | 1 MiB, 메시지 하나 2,000자 |
| 저장 파일 크기 | 4 MiB |
| 모듈 하나의 `stage_list` | 64개 |
| 모듈 하나의 파일 수 | 4,096개 (`SIZE_TOO_MANY_FILES`) |
| JSON 중첩 깊이(객체·배열) | 64 (`JSON_DEPTH_EXCEEDED` — 파서 스택 보호) |
| 보드 크기 `size` | 1×1 ~ 16×16 (스키마 상한, U-DM-04 해소). **콘텐츠 기본안(D-038)**: W1 ≤ 8×8, 그 밖 ≤ 12×12 — 넘으면 모듈 검증 경고. 칸 크기 기준(v0.7.6 — Queen D-060·D-062, P3-N CR-N1) = UI_UX_SPEC §4.7·§11.2 UX-A10 **실측 기준**: ≤ 8×8 보드 가운데 칸 Regular ≥ 40 px · Compact ≥ 32 px(10×10~16×16·`iso_low`는 보고 줄 — 12×12 Compact는 위험, GAME_DESIGN §4.2.1 W1 설계 규칙·P5 재검토). v0.7.5까지의 "칸 크기 하한 40 px"(추정)를 대신한다 |
| 높이 `h` | 0 ~ 9 |
| 스테이지 엔티티 수 | 128 |
| 프로그램 AST 노드 수 | 300 (B1이 조정 가능, 상한) |
| 프로그램 중첩 깊이(슬롯 깊이) | 12 |
| 함수 수 / 변수 수 | 8 / 8 |

검증 코드 대응(`SIZE_*`·`STAGE_BAD_VALUE`·`STAGE_PROGRAM_INVALID`)과 자산 예산 경고(`SIZE_ASSET_LARGE` 등, 값은 PERFORMANCE_PLAN)는 MODULE_SYSTEM §3.10.

### 1.6 자산 참조 `AssetRef`

| 형태 | 예 | 쓰는 곳 | 검증 |
|---|---|---|---|
| 모듈 상대 경로 | `"assets/ui/thumbnail.png"`, `"scenes/hub.tscn"` | 모듈 데이터 | 앞 `/` 금지, `..` 금지, `res://`·`user://` 접두 금지, 모듈 루트 안으로 해석되어야 함. 존재 여부는 **`ResourceLoader.exists()`**(가져오기된 자산: png·glb·tscn·ogg 등) 또는 `FileAccess.file_exists()`(원시 JSON)로 확인, 나열은 `ResourceLoader.list_directory()` — 내보낸 빌드에서는 가져오기된 자산의 원본 이름이 `FileAccess`로 보이지 않기 때문(A1 실측, TECH_SPIKE_REPORT §6.2) |
| Core 자산 키 | `"core.mesh.tree_round"`, `"core.rig.boko"` | 모듈·Core 데이터 | `^core\.[a-z0-9_]+(\.[a-z0-9_]+)+$`, `core/data/assets/asset_keys.json`에 있어야 함. 절차적 메시처럼 파일이 아닌 자산도 키로 부른다(D-014) |
| `res://` 절대 경로 | `"res://assets/ui/icons/blocks/move_forward.svg"` | **Core 데이터 전용**(`core/data/**`) | 모듈 데이터에서 쓰면 오류 |

**`asset_keys.json`(`boko.asset_keys`) 형식**:

```json
{ "format": "boko.asset_keys", "schema_version": 1,
  "keys": [
    { "key": "core.rig.boko", "kind": "rig", "source": "procedural:boko" },
    { "key": "core.visual.timed_platform", "kind": "visual", "source": "procedural:cloud_platform" },
    { "key": "core.visual.npc", "kind": "visual", "source": "res://presentation/puzzle/entity_view.gd" },
    { "key": "core.mat.grass_top", "kind": "mat", "source": "res://assets/materials/grass_top.tres",
      "module_scene_dependency": true }
  ] }
```

| 필드 | 타입 | 필수 | 기본값 | 설명 · 검증 |
|---|---|---|---|---|
| `key` | string | Y | — | 위 정규식. 파일 안 유일 |
| `kind` | Enum{`mesh`,`rig`,`visual`,`mat`,`fx`,`sfx`,`music`,`tex`} | Y | — | 키의 둘째 마디와 같아야 함(`core.<kind>.*`). `visual` = 메시+애니메이션 묶음(타일·오브젝트 표현), `mat` = 머티리얼, `tex` = 텍스처 |
| `source` | string | Y | — | `procedural:<생성기 키>`(D-014) 또는 `res://` 경로(Core 자산). **`visual` 종류에서 메시 생성기가 없는 모습**(v0.7.5 — Queen D-065 Q14 (b), P3-G N-G07·CR-G1)은 그 모습을 만드는 **Core 스크립트의 `res://` 경로**를 적는다: 리그로 그리는 `core.visual.npc` = `res://presentation/puzzle/entity_view.gd`(`EntityView.SCRIPT_PATH` — 리그 `core.rig.npc_basic`), 그리지 않는 `core.visual.tile_void` = `res://presentation/puzzle/board_view.gd`. 그 밖 `visual`의 `procedural:` 키 = 그 종류의 대표 메시 생성기(`EntityView.primary_generator`·`BoardView` 타일 조각 — 시험이 표와 코드를 대조) |
| `module_scene_dependency` | bool | N | false | true면 **모듈 씬이 `ext_resource`로 직접 참조해도 되는** Core 공개 리소스(`source`가 `res://`일 때만). 모듈 씬의 그 밖 Core 경로 의존은 오류(`SECURITY_SCENE_EXTERNAL_DEPENDENCY`, MODULE_SYSTEM §2.1). Godot 씬은 의존을 `res://` 절대 경로로 쓰므로 이 표가 허용 목록이다(REQ-MOD-002, MODULE_SYSTEM DMP-4) |

초기 키 목록(값)은 GAME_DESIGN(NPC 리그 5종·`core.rig.tangly`·NPC 액세서리·꾸미기 메시·`core.visual.timed_platform` 등, DM-GD-11)과 UI_UX_SPEC이 채운다. **v0.7.11(Queen D-094)**: Core 0.2.0(P5)이 더하는 키 38개의 이름·모양 번호·크기 인수·예산 범주 = GAME_DESIGN §9.8 — 키는 그 생성기와 **같은 커밋**에 `asset_keys.json`에 넣는다(키가 있으면 생성기도 있다). 자산 키 첫 두 마디(`core.mesh`·`core.rig`·`core.visual`·`core.mat`·`core.fx`·`core.sfx`·`core.music`·`core.tex`)는 **번역 키가 아니다** — §3.2에서 예약 제외한다. **v0.7.15(P6 단계 0 — Queen D-111)**: Core 0.3.0(P6)이 더하는 키(꾸미기·바람방울 메시 · 효과 · 효과음 31 · 음악 6)의 이름·종류·예산 범주 = GAME_DESIGN §9.9 — 같은 규칙(키 = 생성기·파일과 **같은 커밋**). 음악 키 `core.music.*`는 모듈 `theme.music`이 Core 자산 키로 부른다(모듈 폴더에 음악 파일을 두지 않아도 된다).

---

## 2. ID 규칙

### 2.1 형식

| 종류 | 형식(정규식) | 예 | 비고 |
|---|---|---|---|
| `module_id` | `^[a-z][a-z0-9_]{2,31}$` | `adventure_island` | 디렉터리 이름과 같아야 한다. 예약어 금지: `core`, `boko`, `test`, `tests`, `user`, `builtin`, `system`, `dev`, `studio`(스튜디오 스테이지 — ADR-0029) |
| `local_id` | `^[a-z0-9][a-z0-9_]{0,39}$` | `s01`, `npc_pip` | |
| `NsId` | `<module_id>.<local_id>` (점 정확히 1개) | `adventure_island.s01` | 전체 길이 ≤ 72 |
| `CoreId` | `^[a-z][a-z0-9_]{0,31}$` | `move_forward`, `gem`, `reach` | 블록(BRIEF §4)·메커닉(BRIEF §5)·목표 종류·조건 종류 등 Core 어휘. 네임스페이스 없음 |
| Core 콘텐츠 ID | `core.<local_id>` | `core.ach_first_run`, `core.cos_red_scarf` | Core가 정의하는 업적·꾸미기 |
| 스테이지 안 엔티티 `id` | `^[a-z0-9][a-z0-9_]{0,31}$` | `gem_1`, `door_a` | 스테이지 안에서만 유일. `boko`는 액터 예약 |
| AST `node_id` | `^n[1-9][0-9]{0,5}$` | `n12` | 프로그램 안에서 유일, 재사용 금지(§5.2) |
| `function_id` / `variable_id` | `^f[1-9][0-9]{0,2}$` / `^v[1-9][0-9]{0,2}$` | `f1`, `v2` | 프로그램 안에서 유일 |
| `locale` | `^[a-z]{2}(_[A-Z]{2})?$` | `ko`, `en` | v1 필수 로케일: `ko`, `en` |

### 2.2 권장 local_id 접두 (모듈 안 모든 NsId는 종류를 가리지 않고 유일해야 하므로)

| 종류 | 접두 | 예 |
|---|---|---|
| 스테이지 | `s` + 두 자리 | `adventure_island.s01`, 도전 스테이지 `adventure_island.s10` |
| 미션 | `m` + 두 자리 | `adventure_island.m01` |
| NPC | `npc_` | `adventure_island.npc_pip` |
| 학습 목표 | `obj_` | `adventure_island.obj_sequence` |
| 꾸미기 | `cos_` | `adventure_island.cos_hat_leaf` |
| 업적 | `ach_` | `adventure_island.ach_all_gems` |

### 2.3 중복 판정 범위

| ID | 유일해야 하는 범위 | 중복 시 처리 |
|---|---|---|
| `module_id` | 모든 모듈 소스 전체(builtin + external) | builtin 둘이 겹치면 **둘 다 격리**(어느 쪽이 맞는지 모름) / external이 builtin과 겹치면 external만 격리 |
| `NsId` (모든 종류) | 모듈 하나 안에서 종류 무관 유일. 접두 `<module_id>.`가 모듈 간 유일성을 보장 | 해당 모듈 격리 |
| NsId의 네임스페이스 | 모듈은 **자기 `module_id` 접두의 ID만 정의**할 수 있다. 다른 모듈 ID는 *참조*만(의존성 선언 필요) | 오류 |
| `CoreId` | Core 레지스트리(블록·메커닉 각각) 안 | Core 부팅 실패(개발 버그) |
| 엔티티 `id` | 스테이지 하나 | 스테이지 오류 → 모듈 격리 |
| `node_id`·`function_id`·`variable_id` | 프로그램 하나 | 프로그램 검증 오류 |

비교는 대소문자를 구분하는 정확 일치다(모두 소문자이므로 실질적으로 같다).

---

## 3. 로컬라이즈 키와 카탈로그 (D-012, 원문 §11.2)

### 3.1 키 규칙

- 정규식: `^[a-z0-9_]+(\.[a-z0-9_]+){2,}$` — **최소 3마디**(`네임스페이스.영역.이름`).
- 첫 마디(네임스페이스) = `core` 또는 `module_id`. 모듈 카탈로그는 **자기 네임스페이스 키만** 넣을 수 있다(다른 네임스페이스 키가 있으면 오류 — Core 문구 덮어쓰기 방지).
- 자리표시자: `{name}` 형식, 이름은 `[a-z_]+`. 값은 `Dictionary`로 넘기고 `String.format()`으로 채운다. 숫자 자리표시자 `{0}` 금지.
- 복수형: 한국어는 없음. 영어가 필요하면 `.one` / `.other` 접미 키 쌍을 두고 표현 계층 도우미가 고른다.
- 없는 키 처리(대체 순서): 현재 로케일 → `en` → `ko` → 키 문자열 그대로. 디버그 빌드는 `【key】`로 감싸 눈에 띄게 한다(v0.7.2 표기 정정 — 동봉 글꼴에 `⟦⟧`가 없음, ADR-0008 정정 줄). 모듈 검증기는 `supported_locales` 전부에 키가 있는지 검사한다(없으면 경고, **`ko`·`en` 누락은 신뢰 수준과 무관하게 오류** — PRD REQ-MOD-035, `LOC_MISSING_KEY`, MODULE_SYSTEM §3.8). 이유: TranslationServer 자동 번역은 fallback 로케일 하나만 쓰므로 `en`에 키가 없으면 화면에 키 문자열이 그대로 보인다(MODULE_SYSTEM §7.4).
- 등록: Core·모듈 카탈로그 모두 **TranslationServer 메인 도메인**에 출처(`core` 또는 `module_id`)별 `Translation` 객체로 넣는다 — 별도 `TranslationDomain`을 쓰지 않는다(D-034, MODULE_SYSTEM §7.3, U-DM-16 해소). 모듈을 빼면 그 출처의 객체만 제거.
- **문구 톤(D-035)**: 보코·NPC 대사와 실행 피드백(실패·경고·힌트·격려) = 친근한 반말("아깝다! 다시 해 볼까?"), 화면 버튼·라벨 = 짧은 아이 말, 설정·보호자 공간 = 해요체. 키 이름은 용어집 그대로(`core.ui.stop`)이고 화면 문장만 아이 말로 쓴다. 글자 수 상한·용례·금지어는 UI_UX_SPEC §1.3·§1.4·§9.4, GAME_DESIGN §7.8.

### 3.2 키 영역 표 (예약)

| 접두 | 뜻 | 예 |
|---|---|---|
| `core.ui.*` | 공용 UI(버튼·라벨·알림 `core.ui.notice.*`·토스트 `core.ui.toast.*`) | `core.ui.run`, `core.ui.step`, `core.ui.stop`, `core.ui.reset`, `core.ui.hint` |
| `core.block.<block_id>.name` / `.desc` / `.help` / `.input.<name>` | 블록 표시 이름·설명·도움말·입력칸 라벨 | `core.block.move_forward.name` |
| `core.fail.<code>` / `core.fail.<code>.hint` | 종료 실패 설명·다음에 해 볼 것(§10.6) | `core.fail.fell_void` |
| `core.fail.<code>.<variant>` | 실패 메시지 변형(§10.6 표): `core.fail.goals_not_met.<goal_type>`, `core.fail.fell_void.conveyor`, `core.fail.fell_void.vanish`, `core.fail.value_out_of_range.input` | `core.fail.goals_not_met.reach` |
| `core.fail.forever_limit` | `repeat_forever` 안에서 한도에 닿았을 때의 메시지(코드는 원래 한도 코드 그대로 — §7.5) | |
| `core.fail.<code>.<variant>.hint` · `core.fail.forever_limit.hint` | 변형 메시지의 "해 볼 것"(v0.7.5 — Queen D-058 CR-E2, CODING_ENGINE §10.2 `tip_key`): **변형 키 + `.hint`**. 변형이 아니면 `core.fail.<code>.hint` | `core.fail.fell_void.vanish.hint` |
| `core.fail.cheer.<name>` · `core.validate.cheer` | 설명 머리말(위로 한마디 — CODING_ENGINE §10.2 `cheer_key`): 종료 실패 = `core.fail.cheer.so_close`·`.almost`·`.its_ok`를 돌아가며, 검증 안내 = `core.validate.cheer`, 비종료 경고는 머리말 없음. **예약 이름(v0.7.5 — CR-E2)** — `cheer`는 실패 코드(§10.6)·검증 코드(§10.7)가 아니다(코드 목록 대조에서 뺀다) | `core.fail.cheer.so_close` |
| `core.warn.<code>` / `core.warn.<code>.<reason>` | 비종료 경고(§10.6) — `reason`은 `actor_blocked.reason`·`interacted_nothing.reason`·문 `needs` 값 | `core.warn.blocked.wall`, `core.warn.door_locked.needs_key` |
| `core.validate.<code>` | 프로그램 검증 메시지(§5.5, CODING_ENGINE §4.2·§4.3) | `core.validate.empty_slot` |
| `core.debug.*` | 디버거 조건 설명·한 단계 정보(CODING_ENGINE §9.3) | `core.debug.sense.blocked.void` |
| `core.editor.drop.<code>` / `core.editor.palette.<reason>` | 드롭 거절·팔레트 비활성 이유(CODING_ENGINE §3) | |
| `core.mechanic.<mechanic_id>.name` (+ `.pattern` 등) | 타일·오브젝트 이름(학습 가이드)·설명 | `core.mechanic.door.name`, `core.mechanic.timed_platform.pattern` |
| `core.goal.<goal_type>.summary` | 목표 요약 라벨(짧은 아이 말, D-035) | `core.goal.collect_all.summary` = "보석 {count}개 모두 모으기" |
| `core.unlock.<condition_type>` | 잠금 해제 조건 문장(§8.4) | `core.unlock.world_completed` |
| `core.brand.*` | 이름·제품명·메시지·슬로건 | |
| `core.parent.*` | 보호자 공간(해요체, D-035) | |
| `core.module.*` | 모듈 상태 안내("쉬는 중" 카드 등, MODULE_SYSTEM §4.4) | |
| `core.func.preset_<a~h>` / `core.var.<preset>` | 함수·변수 프리셋 이름(CODING_ENGINE §3, GAME_DESIGN §8.5) | `core.func.preset_a` |
| `core.learn.*`, `core.settings.*`, `core.dialog.*`, `core.ach.*`, `core.cos.*`, `core.lore.*` | 학습 가이드·설정·공용 대화·업적·꾸미기·세계관 낱말 | `core.dialog.npc_thanks` |
| `core.cos.<name>.name` · `core.ach.<name>.name` / `.desc` | (v0.7.15 — P6 단계 0) Core 꾸미기 이름(§11.2 `name_key`)·Core 업적 이름·설명(§11.3 `name_key`·`description_key`). `<name>` = id의 `cos_`·`ach_` 뒤 부분(모듈 꼴 `<module_id>.cos.<name>.name`과 같은 규칙). 글자 수 범주 = 꾸미기 이름 8/18 · 업적 이름 12/28 · 업적 설명 30/64 문장 규칙(UI_UX_SPEC §1.3) | `core.cos.hat_straw.name`, `core.ach.bells_all.desc` |
| `core.npc.<name>.name` / `.<이름>` | 특정 월드에 속하지 않는 Core 등장인물(세계관 공용 — 예: 아기 구름 탱글이, GAME_DESIGN §2) 이름·대사. 월드 NPC는 `<module_id>.npc.*` (R1-007) | `core.npc.tangly.name` |
| `core.tutorial.*` | Core 공용 코치 마크(어느 월드에도 속하지 않는 조작 안내 — UI_UX_SPEC §5.12). 스테이지 튜토리얼은 `<module_id>.tutorial.*` | `core.tutorial.drag_block` |
| (예약 제외) `core.mesh.*`, `core.rig.*`, `core.visual.*`, `core.mat.*`, `core.fx.*`, `core.sfx.*`, `core.music.*`, `core.tex.*` | **번역 키가 아니라 자산 키**(§1.6) — Core 카탈로그에 이 접두의 키가 있으면 Core 부팅 검사 오류(개발 버그). 모듈은 원래 `core.*`를 정의할 수 없다(`LOC_FOREIGN_KEY`) | `core.sfx.wind_bell` |
| `<module_id>.world.name` / `.description` / `.tagline` | 월드 이름·설명 | `adventure_island.world.name` |
| `<module_id>.stage.<local_id>.title` / `.briefing` / `.success` / `.hint.<1..3>` | 스테이지 문구 | `adventure_island.stage.s01.title` |
| `<module_id>.stage.<local_id>.new_block` | **선택 키**(v0.7.7 — Queen D-074 Q-P4-17): 그 스테이지의 새 블록 카드(UI_UX_SPEC §5.9) 문장. **있으면 우선**, 없으면 Core 블록 `description_key`(GAME_DESIGN §8.3). 스테이지 필드를 더하지 않는다(키가 있는지로만 고른다) | `adventure_island.stage.<local_id>.new_block` |
| `<module_id>.stage.<local_id>.goal.<name>` | **선택 키**(v0.7.13 — Queen D-099): 목표 칩 문장 — 그 스테이지 목표의 `label_key`(§7.5)가 부를 때만 쓴다(기본 요약 `core.goal.<goal_type>.summary` 대신, 상단 칩 툴팁·미션 패널 칩 글 — UI_UX_SPEC §1.3 「목표 요약」 행, 글자 수 범주 `goal_label`). `<name>` = 소문자·숫자·`_` | `robo_factory.stage.s04.goal.lamps` |
| `<module_id>.npc.<local_id>.name` / `.idle.<n>` | NPC | `adventure_island.npc.npc_pip.name` |
| `<module_id>.mission.<local_id>.title` / `.intro.<n>` / `.outro.<n>` | 미션 대사 | `adventure_island.mission.m01.intro.1` |
| `<module_id>.obj.<local_id>.title` / `.desc` | 학습 목표 | |
| `<module_id>.tutorial.<stage_local>.<n>` | 튜토리얼 말풍선(`TutorialStep.text_key`, §7.12) — **정본 형식**. `<module_id>.stage.<local>.tut.<n>` 같은 다른 모양은 쓰지 않는다(R1-007, GAME_DESIGN이 이 형식으로 맞춘다) | `adventure_island.tutorial.s01.1` |
| `<module_id>.cutscene.<script_id>.<n>` | 컷신 자막(`CutsceneFacade.show_line()`의 키, `<n>`은 1부터 연속). **훅을 쓸 수 없을 때**(OD-25 0종·`HOOK_LOAD_FAILED`·S-9 위반) Core HookHost가 같은 키를 1부터 차례로 그림 카드 위 자막으로 보여 준다 — 새 필드 없음(Queen 수용 DM-GD-14, 2026-11-29) | `adventure_island.cutscene.opening.1` |
| `<module_id>.ach.<name>.name` / `.desc` | 모듈 업적 이름·설명(`AchievementDefinition.name_key`·`description_key`, §11.3). `<name>` = `achievement_id`의 `ach_` 뒤 부분 | `adventure_island.ach.world_complete.name` |
| `<module_id>.cos.<name>.name` / `.desc` | 모듈 꾸미기 이름·설명(`CosmeticDefinition.name_key`, §11.2). `<name>` = `cosmetic_id`의 `cos_` 뒤 부분 | `adventure_island.cos.hat_leaf.name` |
| `<module_id>.npc.<local_id>.board_line` 등 `.npc.<local_id>.<이름>` | NPC 한 줄 문구(게시판 말 등) — `.name`·`.idle.<n>` 밖의 NPC 문구도 이 영역 | `adventure_island.npc.npc_lumi.board_line` |

키 이름의 *영역·이름* 부분은 권장이다. 검증기가 강제하는 것은 §3.1 정규식·네임스페이스·로케일 완전성이다.

### 3.3 카탈로그 파일 형식 `boko.locale`

```json
{
  "format": "boko.locale",
  "schema_version": 1,
  "locale": "ko",
  "namespace": "adventure_island",
  "messages": {
    "adventure_island.world.name": "모험의 섬",
    "adventure_island.stage.s01.title": "첫걸음",
    "adventure_island.stage.s01.briefing": "보석까지 걸어가 볼까?",
    "adventure_island.stage.s01.hint.1": "보코는 지금 어느 쪽을 보고 있어?"
  }
}
```

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 |
|---|---|---|---|---|---|
| `format` | string | Y | — | `"boko.locale"` | |
| `schema_version` | int | Y | — | 1 | |
| `locale` | string | Y | — | 로케일 | §2.1. 파일 경로의 로케일(`locales/ko.json`, `localization/ko/…`)과 같아야 함 |
| `namespace` | string | Y | — | `core` 또는 `module_id` | 모듈 파일은 자기 `module_id`만 |
| `messages` | object(LocKey→string) | Y | — | 키→문장 | 모든 키가 §3.1 규칙·네임스페이스 일치. 값은 빈 문자열 금지, 2,000자 이하. **값 안 표시 꼴(v0.7.18 — Queen D-119 · D-120 BUG-0083, Core 0.3.1)**: 태그 꼴(`<` 다음 `/` `!` `?` 하나와 영문자, 또는 `<!-` — 다음 `<` 전에 `>`로 닫힘) · 제어 문자(U+0000–U+001F 줄바꿈 포함 · U+007F–U+009F) · 양방향 제어(U+202A–U+202E · U+2066–U+2069)가 있으면 `LOC_BAD_VALUE`(builtin 경고 / external 오류 — MODULE_SYSTEM §3.4). 홑 「<」 「>」 「&」는 허용 |

- Core 카탈로그: `localization/ko/*.json`, `localization/en/*.json` — 파일을 영역별로 나눠도 된다(`ui.json`, `blocks.json`, `fail.json` …). 같은 키가 두 파일에 있으면 Core 부팅 시 오류.
- 모듈 카탈로그: `modules/<module_id>/locales/<locale>.json` 한 파일(로케일당).

---

## 4. BlockDefinition (`boko.blocks`, 원문 §5.2 속성 10종)

블록 정의는 Core 데이터 `core/data/blocks/blocks.json` 한 파일에 배열로 둔다. **형식은 여기서, 블록별 값은 CODING_ENGINE(B1)이 채운다.** 블록 ID 목록은 BRIEF §4가 기준이다. 실행 의미(VM이 하는 일)는 `execution.kind`+`execution.op`로 Core 코드의 처리기(handler)를 고른다 — 같은 처리기를 쓰는 새 블록은 데이터만으로 추가할 수 있고, 새 처리기가 필요하면 Core 코드 변경(Core 버전 MINOR 올림)이다(원문 §5.2 "Registry 기반").

### 4.1 원문 §5.2 속성 ↔ 필드 대응

| 원문 속성 | 필드 |
|---|---|
| 고유 ID | `block_id` |
| 표시 이름 | `name_key` |
| 설명 | `description_key` (+ 선택 `help_key`) |
| 아이콘 | `icon` |
| 블록 유형 | `block_type` (+ 팔레트 분류 `category`, 값 출력 `output`) |
| 입력 파라미터 | `inputs[]` |
| 허용되는 연결 관계 | `placement`(이 블록이 들어갈 수 있는 곳) + `slots[]`(이 블록이 품는 자식) |
| 실행 명령 | `execution` |
| 학습 난이도 | `level` (+ `concepts`) |
| 사용 가능 여부 | `availability` (전역) + 스테이지 `palette`(스테이지별, §7.6) |

### 4.2 파일 예시

```json
{
  "format": "boko.blocks",
  "schema_version": 1,
  "blocks": [
    {
      "block_id": "move_forward",
      "name_key": "core.block.move_forward.name",
      "description_key": "core.block.move_forward.desc",
      "help_key": "core.block.move_forward.help",
      "icon": "res://assets/ui/icons/blocks/move_forward.svg",
      "block_type": "command",
      "category": "motion",
      "output": "none",
      "inputs": [
        { "name": "steps", "type": "int", "default": 1, "min": 1, "max": 9,
          "accepts_expression": true, "expression_type": "number",
          "label_key": "core.block.move_forward.input.steps" }
      ],
      "slots": [],
      "placement": { "contexts": ["statement"] },
      "execution": { "kind": "command", "command": "move",
                     "args": { "direction": "forward" }, "repeat_input": "steps" },
      "level": 1,
      "concepts": ["sequencing"],
      "availability": { "enabled": true, "since_core": "0.1.0", "experimental": false },
      "counts_as_block": true,
      "ui": { "shape": "stack" }
    },
    {
      "block_id": "repeat_times",
      "name_key": "core.block.repeat_times.name",
      "description_key": "core.block.repeat_times.desc",
      "icon": "res://assets/ui/icons/blocks/repeat_times.svg",
      "block_type": "control",
      "category": "loop",
      "output": "none",
      "inputs": [
        { "name": "count", "type": "int", "default": 2, "min": 0, "max": 20,
          "accepts_expression": true, "expression_type": "number" }
      ],
      "slots": [
        { "name": "body", "kind": "statements", "required": false, "max_items": null,
          "accepts_block_types": ["command", "control", "function_call", "variable"] }
      ],
      "placement": { "contexts": ["statement"] },
      "execution": { "kind": "control", "op": "repeat_times" },
      "level": 2,
      "concepts": ["loops"],
      "availability": { "enabled": true, "since_core": "0.1.0", "experimental": false },
      "ui": { "shape": "c_block" }
    },
    {
      "block_id": "if_else",
      "name_key": "core.block.if_else.name",
      "description_key": "core.block.if_else.desc",
      "icon": "res://assets/ui/icons/blocks/if_else.svg",
      "block_type": "control",
      "category": "condition",
      "output": "none",
      "inputs": [],
      "slots": [
        { "name": "condition", "kind": "expression", "expects": "boolean", "required": true,
          "accepts_block_types": ["sensor", "compare", "logic"] },
        { "name": "then", "kind": "statements", "required": false,
          "accepts_block_types": ["command", "control", "function_call", "variable"] },
        { "name": "else", "kind": "statements", "required": false,
          "accepts_block_types": ["command", "control", "function_call", "variable"] }
      ],
      "placement": { "contexts": ["statement"] },
      "execution": { "kind": "control", "op": "if_else" },
      "level": 3,
      "concepts": ["conditionals"],
      "availability": { "enabled": true, "since_core": "0.1.0", "experimental": false },
      "ui": { "shape": "e_block" }
    },
    {
      "block_id": "sense_blocked",
      "name_key": "core.block.sense_blocked.name",
      "description_key": "core.block.sense_blocked.desc",
      "icon": "res://assets/ui/icons/blocks/sense_blocked.svg",
      "block_type": "sensor",
      "category": "condition",
      "output": "boolean",
      "inputs": [],
      "slots": [],
      "placement": { "contexts": ["expression"] },
      "execution": { "kind": "sensor", "sensor": "blocked" },
      "level": 3,
      "concepts": ["conditionals"],
      "availability": { "enabled": true, "since_core": "0.1.0", "experimental": false },
      "ui": { "shape": "hexagon" }
    },
    {
      "block_id": "op_add",
      "name_key": "core.block.op_add.name",
      "description_key": "core.block.op_add.desc",
      "icon": "res://assets/ui/icons/blocks/op_add.svg",
      "block_type": "operator",
      "category": "math",
      "output": "number",
      "inputs": [],
      "slots": [
        { "name": "left",  "kind": "expression", "expects": "number", "required": true,
          "accepts_block_types": ["value", "operator"] },
        { "name": "right", "kind": "expression", "expects": "number", "required": true,
          "accepts_block_types": ["value", "operator"] }
      ],
      "placement": { "contexts": ["expression"] },
      "execution": { "kind": "expression", "op": "add" },
      "level": 4,
      "concepts": ["variables"],
      "availability": { "enabled": true, "since_core": "0.1.0", "experimental": false },
      "counts_as_block": true,
      "ui": { "shape": "reporter" }
    }
  ]
}
```

### 4.3 BlockDefinition 필드

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `block_id` | CoreId | Y | — | 고유 ID | BRIEF §4 목록에 있어야 함(추가는 B1만, 브리프 변경 제안). 파일 안 유일 |
| `name_key` | LocKey | Y | — | 표시 이름 | `core.block.<block_id>.name` 권장. `ko`·`en`에 존재 |
| `description_key` | LocKey | Y | — | 한 줄 설명(팔레트 툴팁·학습 가이드) | 존재 |
| `help_key` | LocKey | N | null | 학습 가이드 긴 설명 | 존재 |
| `icon` | AssetRef(res://) | Y | — | 아이콘(SVG/PNG) | `ResourceLoader.exists` |
| `block_type` | Enum{`command`,`control`,`sensor`,`function_define`,`function_call`,`variable`,`value`,`operator`,`compare`,`logic`} | Y | — | 블록 유형 | 표 4.5와 `output`·`placement` 조합이 맞아야 함 |
| `category` | Enum{`motion`,`action`,`loop`,`condition`,`function`,`variable`,`math`,`logic`} | Y | — | 팔레트 분류·색(UI_UX_SPEC이 색 지정) | |
| `output` | Enum{`none`,`boolean`,`number`} | Y | — | 값을 내놓는가 | `command`·`control`·`function_*`·`variable` = `none` / `sensor`·`compare`·`logic` = `boolean` / `value`·`operator` = `number` |
| `inputs` | Array[InputParam] | N | `[]` | 입력 파라미터(§4.4) | `name` 유일 |
| `slots` | Array[SlotDef] | N | `[]` | 자식 슬롯 = 허용 연결 관계(§4.4) | `name`은 §5.3 슬롯 이름 중 하나, 유일 |
| `placement.contexts` | Array[Enum{`statement`,`expression`,`top_level`}] | Y | — | 이 블록이 놓일 수 있는 곳 | `output`이 `none`이면 `statement`/`top_level`만, 아니면 `expression`만. `function_define`만 `top_level` |
| `execution` | ExecutionSpec | Y | — | 실행 명령(§4.4) | `kind`·`op`·`command`·`sensor`가 Core 처리기 표(CODING_ENGINE)에 있어야 함 |
| `level` | int | Y | — | 학습 난이도 1~5(원문 §5.2 Level 1~5) | 1 ≤ level ≤ 5 |
| `concepts` | Array[학습 분류] | N | `[]` | 학습 개념 태그 | §8.5 분류 값 |
| `availability.enabled` | bool | Y | — | 전역 사용 가능 여부. false면 어떤 팔레트에도 나오지 않고 검증기가 거부 | |
| `availability.since_core` | SemVer | Y | — | 처음 들어간 Core 버전 | ≤ 현재 Core |
| `availability.experimental` | bool | N | false | 실험 블록(디버그 빌드에서만 팔레트 허용) | |
| `counts_as_block` | bool | N | true | 블록 수(별점·`max_blocks`) 집계 포함 여부 | |
| `ui.shape` | Enum{`stack`,`c_block`,`e_block`,`reporter`,`hexagon`,`hat`} | N | 유형별 기본 | 편집기 모양 힌트(UI만) | |

### 4.4 하위 구조

**InputParam** — 블록의 입력 파라미터

| 필드 | 타입 | 필수 | 기본값 | 설명 · 검증 |
|---|---|---|---|---|
| `name` | string `^[a-z][a-z0-9_]*$` | Y | — | 파라미터 이름(AST `params` 키) |
| `type` | Enum{`int`,`bool`,`enum`,`text`,`function_ref`,`variable_ref`} | Y | — | 리터럴 타입. `function_ref`=`function_id`, `variable_ref`=`variable_id`, `text` = 표시용 문자열(예: `function_define.label` — 실행 의미 없음, CODING_ENGINE DMP-1) |
| `default` | 타입에 맞는 값 | 조건 | — | `int`·`bool`·`enum`은 필수. `text`는 선택(없으면 `""`) |
| `min` / `max` | int | N | null | `int`일 때 범위(리터럴과 식 결과 모두에 적용 — 범위를 벗어난 식 결과는 런타임 실패 `value_out_of_range`). 스테이지 `palette.input_limits`(§7.6)가 이 범위 **안에서만** 더 좁힐 수 있다 |
| `max_length` | int | 조건 | — | `text`일 때 필수(1~32). 넘으면 `bad_param`. `accepts_expression`은 false여야 함 |
| `values` | Array[string] | 조건 | — | `enum`일 때 필수 |
| `accepts_expression` | bool | N | false | true면 리터럴 대신 식 노드를 꽂을 수 있음(L4 변수 활용) |
| `expression_type` | Enum{`number`,`boolean`} | 조건 | — | `accepts_expression`이 true면 필수 |
| `label_key` | LocKey | N | null | 입력칸 라벨 |

**SlotDef** — 자식 슬롯(허용 연결 관계)

| 필드 | 타입 | 필수 | 기본값 | 설명 · 검증 |
|---|---|---|---|---|
| `name` | Enum{`body`,`then`,`else`,`condition`,`value`,`left`,`right`,`operand`} | Y | — | §5.3 |
| `kind` | Enum{`statements`,`expression`} | Y | — | `statements` = 노드 배열, `expression` = 노드 1개 |
| `expects` | Enum{`boolean`,`number`} | 조건 | — | `expression`이면 필수. 꽂힌 노드의 `output`과 같아야 함 |
| `required` | bool | N | true(expression) / false(statements) | 비어 있으면 검증 오류(`empty_slot`)인가 |
| `min_items` / `max_items` | int / int\|null | N | 0 / null | `statements` 길이 제한 |
| `accepts_block_types` | Array[block_type] | Y | — | 들어올 수 있는 블록 유형 |

**ExecutionSpec** — 실행 명령

| `kind` | 추가 필드 | 의미 |
|---|---|---|
| `command` | `command`: Enum{`move`,`turn`,`jump`,`interact`,`wait`}, `args`: object(고정 인수, 예 `{"direction":"forward"}`, `{"turn":"right"}`), `repeat_input`: 입력 이름\|null | 단위 Command(§10.1)를 내보낸다. `repeat_input`이 있으면 그 값만큼 **단위 명령을 반복**해 내보낸다(`move_forward(3)` → `move` 3개) |
| `control` | `op`: Enum{`repeat_times`,`repeat_until`,`repeat_forever`,`if`,`if_else`} | 제어 흐름. `repeat_forever`는 끝나지 않는 반복이며 실행은 **목표 달성·종료 실패·실행 한도** 중 먼저 오는 것에서 끝난다(D-027, §7.5) |
| `sensor` | `sensor`: Enum{`blocked`,`item`,`goal`} | `ProgramWorldPort.sense()` 호출(ARCHITECTURE §5) |
| `function` | `op`: Enum{`define`,`call`} | 함수 정의(최상위 컨테이너)·호출 |
| `variable` | `op`: Enum{`set`,`change`} | 변수 대입·증감 |
| `expression` | `op`: Enum{`literal`,`variable`,`add`,`subtract`,`multiply`,`less`,`equal`,`greater`,`and`,`or`,`not`} | 값 계산 |

### 4.5 블록 유형별 연결 규칙 요약 (검증기가 강제)

| block_type | output | placement | 들어갈 수 있는 슬롯 | BRIEF §4 블록 |
|---|---|---|---|---|
| `command` | none | statement | `main`, `body`, `then`, `else`, 함수 `body` | move_forward, move_backward, turn_left, turn_right, jump, wait, interact |
| `control` | none | statement | 위와 같음 | repeat_times, repeat_until, repeat_forever, if, if_else |
| `function_define` | none | top_level | 프로그램 `functions` 배열만 | function_define |
| `function_call` | none | statement | 위와 같음 | function_call |
| `variable` | none | statement | 위와 같음 | variable_set, variable_change |
| `sensor` | boolean | expression | `condition`, `operand`, boolean 입력 | sense_blocked, sense_item, sense_goal |
| `compare` | boolean | expression | 위와 같음 | compare_less, compare_equal, compare_greater |
| `logic` | boolean | expression | 위와 같음 | logic_and, logic_or, logic_not |
| `value` | number | expression | `value`, `left`, `right`, number 입력 | value_number, value_variable |
| `operator` | number | expression | 위와 같음 | op_add, op_subtract, op_multiply |

---

## 5. Program — AST (`boko.program`, D-006, 원문 §4.1)

### 5.1 원문 §4.1 예시를 이 형식으로 옮긴 것

원문:
```text
START
  MOVE_FORWARD(2)
  TURN_RIGHT
  JUMP
  REPEAT(3)
    MOVE_FORWARD(1)
  END_REPEAT
END
```
AST(JSON):
```json
{
  "format": "boko.program",
  "schema_version": 1,
  "next_node_seq": 6,
  "variables": [],
  "functions": [],
  "main": [
    { "node_id": "n1", "block_id": "move_forward", "params": { "steps": 2 } },
    { "node_id": "n2", "block_id": "turn_right" },
    { "node_id": "n3", "block_id": "jump" },
    { "node_id": "n4", "block_id": "repeat_times", "params": { "count": 3 },
      "body": [
        { "node_id": "n5", "block_id": "move_forward", "params": { "steps": 1 } }
      ] }
  ]
}
```
- `START … END`는 블록이 아니라 **`main` 배열 자체**다(프로그램 영역의 시작·끝). 팔레트에 START 블록은 없다.
- `END_REPEAT`처럼 닫는 표시는 AST에 없다 — 슬롯(`body`)이 범위를 나타낸다.

### 5.2 최상위 필드

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `format` | string | Y | — | `"boko.program"` | |
| `schema_version` | int | Y | — | 1 | |
| `next_node_seq` | int | Y | — | 다음에 줄 `node_id` 번호. 편집기는 `"n" + next_node_seq`를 주고 1 올린다. **지운 노드의 번호는 재사용하지 않는다** → 실행 강조·추적·힌트가 가리키는 `node_id`가 편집 후에도 흔들리지 않는다 | 모든 `node_id` 번호보다 커야 함 |
| `variables` | Array[VariableDecl] | Y | `[]` | 변수 선언(원문 §5.2 L4 "변수 선언") | §1.5 개수 한도, `variable_id` 유일 |
| `functions` | Array[Node] | Y | `[]` | 함수 정의(`block_id`=`function_define`만) | §1.5 개수 한도 |
| `main` | Array[Node] | Y | `[]` | 주 프로그램(문장 목록) | 문장 노드만 |
| `meta` | object | N | `{}` | 편집기·저장 메타(`stage_id`, `created_core_version`) — 인터프리터·검증기는 무시 | |

**VariableDecl**

| 필드 | 타입 | 필수 | 기본값 | 설명 · 검증 |
|---|---|---|---|---|
| `variable_id` | string | Y | — | §2.1 |
| `label` | string | N | null | 아이가 붙인 이름 또는 프리셋 라벨 키. 표시 전용(1~12자). 프리셋을 쓰면 `label_key` |
| `label_key` | LocKey | N | null | 프리셋 이름(예: `core.var.fuel`) |
| `initial` | int | N | 0 | 실행 시작 시 값. 블록 입력 범위와 별개로 v1 정수 범위 −9999~9999(U-DM-07) |

### 5.3 노드 공통 필드

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `node_id` | string | Y | — | 고정 노드 ID(D-006). 실행 중 강조·추적·실패 위치·힌트가 이 값을 가리킨다 | §2.1, 프로그램 안 유일 |
| `block_id` | CoreId | Y | — | 블록 종류 | BlockRegistry에 있고 `availability.enabled` |
| `params` | object | N | `{}` | 입력 파라미터. 값은 **리터럴**(int/bool/string) 또는 **식 노드(object)**. 객체면 식 노드로 해석한다(리터럴은 객체가 될 수 없음) | 키는 블록 `inputs[].name`에 있어야 함. 없는 키는 `default` 적용. 식 노드는 `accepts_expression` 입력에만, `output`=`expression_type` |
| `body` | Array[Node] | 슬롯 | — | 반복·함수 몸체 | 블록 `slots`에 있는 슬롯만 쓸 수 있다 |
| `then` / `else` | Array[Node] | 슬롯 | — | 조건 분기 | 〃 |
| `condition` | Node | 슬롯 | — | 조건식(boolean) | 〃 |
| `value` | Node | 슬롯 | — | 대입·증감 값(number) | 〃 |
| `left` / `right` | Node | 슬롯 | — | 이항 연산·비교 피연산자 | 〃 |
| `operand` | Node | 슬롯 | — | `logic_not` 피연산자 | 〃 |
| `locked` | bool | N | false | 스테이지 `starter_program`에서 아이가 지우거나 바꿀 수 없는 노드(튜토리얼). **편집기만** 해석 | |
| `ui` | object | N | `{}` | 편집기 전용(`collapsed` 등). 인터프리터·검증기는 무시 | |

블록별 `params` 키(블록 값은 B1이 확정, 이름은 이 표로 고정):

| block_id | params | 슬롯 |
|---|---|---|
| `move_forward`, `move_backward` | `steps`: int(기본 1) \| number 식 | — |
| `turn_left`, `turn_right`, `jump`, `wait`, `interact` | — | — |
| `repeat_times` | `count`: int \| number 식 | `body` |
| `repeat_until` | — | `condition`, `body` |
| `repeat_forever` | — | `body` (D-027) |
| `if` | — | `condition`, `then` |
| `if_else` | — | `condition`, `then`, `else` |
| `sense_blocked`, `sense_item`, `sense_goal` | — | — |
| `function_define` | `function_id`: function_ref, `label_key`: enum(프리셋 `core.func.preset_a~h`), `label`: text(≤ 12자, v1 편집기는 프리셋만 — CODING_ENGINE BD-4) | `body` |
| `function_call` | `function_id`: function_ref | — (v1 매개변수 없음, U-DM-06) |
| `variable_set` | `variable_id`: variable_ref | `value` |
| `variable_change` | `variable_id`: variable_ref | `value`(더할 값, 음수면 감소) |
| `value_number` | `value`: int | — |
| `value_variable` | `variable_id`: variable_ref | — |
| `op_add`, `op_subtract`, `op_multiply` | — | `left`, `right` |
| `compare_less`, `compare_equal`, `compare_greater` | — | `left`, `right` |
| `logic_and`, `logic_or` | — | `left`, `right` |
| `logic_not` | — | `operand` |

### 5.4 함수·변수가 들어간 예 (World 4 스타일)

```json
{
  "format": "boko.program",
  "schema_version": 1,
  "next_node_seq": 15,
  "variables": [ { "variable_id": "v1", "label_key": "core.var.fuel", "initial": 0 } ],
  "functions": [
    { "node_id": "n1", "block_id": "function_define",
      "params": { "function_id": "f1", "label_key": "core.func.preset_a" },
      "body": [
        { "node_id": "n2", "block_id": "move_forward", "params": { "steps": 1 } },
        { "node_id": "n3", "block_id": "if", 
          "condition": { "node_id": "n4", "block_id": "sense_item" },
          "then": [ { "node_id": "n5", "block_id": "interact" } ] }
      ] }
  ],
  "main": [
    { "node_id": "n6", "block_id": "variable_set", "params": { "variable_id": "v1" },
      "value": { "node_id": "n7", "block_id": "op_multiply",
                 "left":  { "node_id": "n8", "block_id": "value_number", "params": { "value": 2 } },
                 "right": { "node_id": "n9", "block_id": "value_number", "params": { "value": 3 } } } },
    { "node_id": "n10", "block_id": "repeat_times",
      "params": { "count": { "node_id": "n11", "block_id": "value_variable", "params": { "variable_id": "v1" } } },
      "body": [ { "node_id": "n12", "block_id": "function_call", "params": { "function_id": "f1" } } ] },
    { "node_id": "n13", "block_id": "if_else",
      "condition": { "node_id": "n14", "block_id": "sense_goal" },
      "then": [], "else": [] }
  ]
}
```

### 5.5 구조 검증 규칙 (ProgramValidator의 최소 계약 — 의미 규칙은 B1이 추가)

| 코드 | 규칙 |
|---|---|
| `bad_format` | `format`·`schema_version`·필수 최상위 필드 |
| `duplicate_node_id` / `bad_node_id` | §2.1, 유일 |
| `unknown_block` / `disabled_block` | BlockRegistry 조회 |
| `block_not_in_palette` | 스테이지 팔레트(§7.6)에 없는 블록(스테이지 문맥이 있을 때, `locked` 시작 블록은 예외) |
| `block_limit_exceeded` / `max_blocks_exceeded` | `palette.block_limits` / `palette.max_blocks` 초과 |
| `bad_slot` | 블록이 정의하지 않은 슬롯 사용 |
| `wrong_context` | 슬롯·문맥에 맞지 않는 블록(표 4.5) |
| `type_mismatch` | 식 노드 `output` ≠ 슬롯 `expects`/입력 `expression_type` |
| `empty_slot` | `required` 슬롯이 비었음 |
| `bad_param` / `param_out_of_range` | 파라미터 타입·범위(블록 `min`/`max`, 스테이지 `palette.input_limits`, 변수 `initial` ±9999) |
| `unknown_function` / `unknown_variable` | 참조 대상 없음 |
| `too_many_nodes` / `too_deep` / `too_many_functions` / `too_many_variables` | §1.5, `palette.max_functions`/`max_variables` |
| `unused_function` (경고) / `empty_program` (경고) | |

위 22개(오류 20 + 경고 2)가 **구조 규칙**이고, **의미 규칙의 정본은 CODING_ENGINE §4.3**(`bad_node_seq`, `missing_param`, `duplicate_function_id`, `duplicate_variable_id`, `recursive_call`, `loop_body_required`, 경고 `empty_loop_body`·`repeat_zero_times`·`empty_branch`·`empty_function_body`·`unreachable_after_forever`·`unused_variable` — 12개)이다. 두 표를 합친 34개가 `ValidationCodes.ALL`이고 메시지 키는 `core.validate.<code>`, 검사 순서는 CODING_ENGINE §4.4(결정적). 모듈 검증기는 이 함수를 그대로 불러 `STAGE_PROGRAM_INVALID`(`details.issue_code`)로 보고한다(MODULE_SYSTEM §3.4.6).

검증 결과는 `ValidationIssue`(§10.7) 목록이다. 오류가 하나라도 있으면 실행하지 않는다.

### 5.6 블록 수 집계 (`blocks_used`)

`blocks_used` = 프로그램의 모든 노드(`functions`·`main`·식 노드 포함) 중 `counts_as_block`이 true인 블록의 개수. 리터럴 파라미터(`params.steps = 2`)는 노드가 아니므로 세지 않는다. 별점(§7.7)과 `max_blocks`(§7.6)가 이 값을 쓴다.
- `value_number`(숫자 칸)는 `counts_as_block = false` — 리터럴과 같은 취급(CODING_ENGINE BD-3). 그 밖 29개 블록은 센다.
- 실행되지 않은 블록(도달 불가·부르지 않은 함수)과 **잠긴 시작 블록도 센다** → 스테이지 `par.blocks`는 시작 블록을 포함해 정한다(CODING_ENGINE §12 EV-1).

---

## 6. MechanicRegistry 항목 (`boko.mechanics`, D-008, BRIEF §5)

게임 규칙(타일·오브젝트가 어떻게 동작하는가)은 **Core가 소유**한다. 모듈은 `mechanic_id`로 참조만 한다(D-008). 메커닉 정의는 `core/data/mechanics/mechanics.json`에 있으며, 그 속성 값의 **의미는 BoardSimulation 코드가 구현**한다(아래 §6.3 의미 표). 새 메커닉은 Core 변경(MINOR)이며 A2만 ID를 추가한다.

### 6.1 예시

```json
{
  "format": "boko.mechanics",
  "schema_version": 1,
  "default_legend": { ".": "ground", "#": "wall", "_": "void", "~": "water", "G": "goal" },
  "tiles": [
    { "mechanic_id": "ground", "kind": "tile", "name_key": "core.mechanic.ground.name", "since_core": "0.1.0",
      "properties": { "passable": true, "hazard": "none", "sense_blocked": false, "sense_item": false, "sense_goal": false },
      "visual_key": "core.visual.tile_ground" },
    { "mechanic_id": "void", "kind": "tile", "name_key": "core.mechanic.void.name", "since_core": "0.1.0",
      "properties": { "passable": true, "hazard": "fall", "sense_blocked": true, "sense_item": false, "sense_goal": false },
      "visual_key": "core.visual.tile_void" }
  ],
  "entities": [
    { "mechanic_id": "door", "kind": "entity", "name_key": "core.mechanic.door.name", "since_core": "0.1.0",
      "states": ["closed", "open"], "default_state": "closed",
      "params": [
        { "name": "requires_item", "type": "enum", "values": ["key", "none"], "default": "key" }
      ],
      "properties_by_state": {
        "closed": { "passable": false, "sense_blocked": true },
        "open":   { "passable": true,  "sense_blocked": false }
      },
      "interaction": { "reach": "front", "rules": [
        { "when_state": "closed", "requires_param": { "requires_item": "key" },
          "requires_inventory": { "key": 1 }, "consume_inventory": { "key": 1 },
          "set_state": "open" }
      ] },
      "link": { "accepts_links": true, "state_when_on": "open", "state_when_off": "closed" },
      "allowed_tiles": ["ground", "goal"],
      "visual_key": "core.visual.door" },
    { "mechanic_id": "timed_platform", "kind": "entity", "name_key": "core.mechanic.timed_platform.name", "since_core": "0.1.0",
      "states": ["solid", "gone"], "default_state": "solid",
      "params": [
        { "name": "period",      "type": "int", "default": 4, "min": 2, "max": 8 },
        { "name": "solid_ticks", "type": "int", "default": 2, "min": 1, "max": 7 },
        { "name": "phase",       "type": "int", "default": 0, "min": 0, "max": 7 }
      ],
      "cycle": { "period_param": "period", "on_param": "solid_ticks", "phase_param": "phase",
                 "state_on": "solid", "state_off": "gone" },
      "properties_by_state": {
        "solid": { "passable": true, "hazard": "none", "sense_blocked": false },
        "gone":  {}
      },
      "allowed_tiles": ["void"],
      "visual_key": "core.visual.timed_platform" }
  ]
}
```

### 6.2 MechanicDefinition 필드

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 |
|---|---|---|---|---|---|
| `mechanic_id` | CoreId | Y | — | BRIEF §5의 tile_type/entity_type | tiles·entities 합쳐 유일 |
| `kind` | Enum{`tile`,`entity`} | Y | — | 타일(칸의 지형)인지 오브젝트(칸 위 요소)인지 | |
| `name_key` | LocKey | Y | — | 학습 가이드·실패 설명에 쓰는 이름 | |
| `since_core` | SemVer | Y | — | 도입 Core 버전 | 모듈의 `minimum_core_version`이 이보다 낮은데 이 메커닉을 쓰면 검증 오류 |
| `properties` | MechanicProps | tile: Y | — | 상태가 없는 메커닉의 속성 | |
| `states` | Array[string] | entity: N | `[]` | 상태 목록(예: `closed`/`open`) | 비었으면 상태 없음 |
| `default_state` | string | 조건 | — | `states`가 있으면 필수 | `states` 안 |
| `properties_by_state` | object(state→MechanicProps) | 조건 | — | 상태별 속성. 빠진 키는 `properties` → 타일 속성 순으로 물려받음 | 키 ⊆ `states` |
| `params` | Array[InputParam 형식] | N | `[]` | 스테이지 배치 때 줄 수 있는 파라미터(§4.4 InputParam과 같은 형식, `accepts_expression` 없음). **파라미터 타입**(v0.7.5 — Queen D-058 CR-B4, P3-B N-B02): InputParam의 `int`·`bool`·`enum`·`text`에 더해 메커닉 전용 넷 — `entity_list`(엔티티 id 배열 — 스위치 `links`) · `item_list`(아이템 값 배열 — NPC `accepts`, **`values` 필수** = 고를 수 있는 아이템) · `ns_id`(NsId — NPC `npc_id`) · `loc_key`(LocKey — NPC `line_key`) | 배치 값 검사 = MODULE_SYSTEM(모르는 파라미터 = `STAGE_BAD_ENTITY_PARAM`) |
| `interaction` | Interaction\|null | N | null | `interact` 명령에 대한 반응 | |
| `on_enter` | OnEnter\|null | N | null | 액터가 칸에 들어왔을 때 효과 | |
| `collect` | Collect\|null | N | null | 수집형(보석·열쇠·소포·연료) | |
| `link` | Link\|null | N | null | 스위치 연결(보내는 쪽/받는 쪽) | |
| `cycle` | CycleSpec\|null | N | null | 상태를 **전역 `tick`에서 계산**하는 메커닉(D-031). 있으면 상태는 저장·전이되지 않고 매 틱 계산된다 | `states`가 정확히 2개(`state_on`·`state_off`), `interaction`·`link`·`collect`·`on_enter`와 함께 쓸 수 없음 |
| `allowed_tiles` | Array[tile id] | entity: Y | — | 이 오브젝트를 놓을 수 있는 타일 | |
| `counts_for_goals` | Array[goal type] | N | `[]` | 이 오브젝트를 대상으로 삼을 수 있는 목표 종류(§7.5) — 검증용 | |
| `visual_key` | Core 자산 키 | Y | — | 표현 계층이 쓸 메시·애니메이션 묶음 키 | asset_keys에 존재 |

**MechanicProps** (칸 속성. 오브젝트가 있으면 오브젝트 속성이 타일 속성을 **덮어쓴다**)

| 필드 | 타입 | 기본값 | 의미 |
|---|---|---|---|
| `passable` | bool | true | false면 그 칸으로 이동·점프가 **막힌다**(`actor_blocked`) |
| `hazard` | Enum{`none`,`fall`,`water`} | `none` | 그 칸에 들어가면 **실패**(`fell_void`/`fell_water`). 보드 밖으로 나가는 것은 `fall`과 같다 |
| `sense_blocked` | bool | false | 액터 **앞 칸**이 이 속성을 가지면 `sense_blocked`가 참(높이 차 규칙은 §6.3) |
| `sense_item` | bool | false | 액터가 **선 칸**에 이 속성을 가진 오브젝트가 있으면 `sense_item`이 참 |
| `sense_goal` | bool | false | 액터가 선 칸이 이 속성을 가지면 `sense_goal`이 참 |

**Interaction**

| 필드 | 타입 | 설명 |
|---|---|---|
| `reach` | Enum{`here`,`front`} | `here` = 액터가 선 칸의 오브젝트, `front` = 앞 칸의 오브젝트 |
| `rules` | Array[InteractionRule] | 위에서부터 처음 맞는 규칙 하나를 적용 |

**InteractionRule**: `when_state`(string\|null), `requires_param`(object: 파라미터 값 조건), `requires_inventory`(object item→int), `consume_inventory`(object), `give_inventory`(object), `set_state`(string\|null), `toggle_state`(bool, 두 상태 오브젝트만), `deliver`(bool: 액터 인벤토리의 `accepts` 아이템을 전달), `speak_key_param`(string: 말하기 대사 키를 담은 파라미터 이름), `event`(이벤트 종류 강제, 기본은 결과에 따라 자동). 맞는 규칙이 없으면 `interacted_nothing` 경고(§10.6).

**OnEnter**: `when_state`(string\|null), `effect`: Enum{`convey`,`add_resource`,`none`}, `direction_param`(convey: 방향 파라미터 이름), `resource`(add_resource), `amount_param`(add_resource 양 파라미터 이름).

**Collect**: `mode`: Enum{`interact`,`enter`} (`interact` = `interact` 명령으로 줍기, `enter` = 들어가면 자동), `item`: string(인벤토리 항목 이름. `gem`,`coin`,`key`,`package` 또는 자원 `fuel`), `amount_param`(string\|null), `to`: Enum{`inventory`,`resource`}.

**Link**: `emits_links`(bool: 이 오브젝트 상태가 바뀌면 `params.links`의 대상들에 on/off 신호), `accepts_links`(bool), `state_when_on` / `state_when_off`(받는 쪽 상태).

**CycleSpec**(D-031): `period_param`·`on_param`·`phase_param`(각각 그 메커닉 `params`의 int 파라미터 이름), `state_on`·`state_off`(`states`의 두 값). 틱 `t`에서의 상태 = `((t + phase) mod period) < on` 이면 `state_on`, 아니면 `state_off`. 파라미터 사이 규칙: `1 ≤ on ≤ period − 1`, `0 ≤ phase ≤ period − 1`(어기면 `STAGE_BAD_ENTITY_PARAM`) — 늘 있거나 늘 없는 퇴화 발판을 막는다. v1에서 `cycle`을 쓰는 메커닉은 `timed_platform` 하나다(새 시간 메커닉은 Core 변경 — BRIEF §5). **보조 `rule_params(params) -> {period, solid_ticks, phase}`**(v0.7.6 — Queen D-066, P3-I R-α A11·변경 요청 ②): 엔티티 `params`(메커닉 기본값 위에 배치 값)를 이 정의의 `*_param` 이름으로 읽어 `TimedPlatformRule` 입력으로 바꾼다(TP-8 대응) — BoardSimulation과 `StageSession.cloud_params()`(한 단계 "다음 박자" 예고 — ARCHITECTURE §5.14.5 SS-2)가 **같은 함수**를 쓴다(키 이름을 따로 고정해 다시 조립하지 않는다). 메모리 보조 — `to_dict` 꼴 불변.

### 6.3 의미 규칙 (BoardSimulation이 구현 — 판정 순서·이벤트 순서의 정본은 CODING_ENGINE §8)

아래 표는 형식에 묶인 요지다. "**[CE 확정]**"은 CODING_ENGINE §8이 확정한 규칙이고, 세부 판정 순서(M1~M6, J1~J6, SIM-I1, ENTER)는 그 절이 정본이다.

| 규칙 | 내용 |
|---|---|
| 이동(`move` forward/backward 1칸, 방향 그대로) | 보드 안 `passable=false` → `actor_blocked`(제자리, 경고 `blocked`). 보드 안 `hazard=none`인데 높이 차 ≠ 0 → `actor_blocked(reason=height)`(오르내리려면 `jump`). 연료 규칙이 있고 모자라면 `out_of_fuel`(종료). 보드 밖·`hazard=fall`·`water` → **높이와 무관하게** 떨어짐(종료). 그 밖 → 이동 → 들어감 처리(`on_enter` → `collect(mode=enter)`) **[CE 확정 §8.4]** |
| 점프(`jump`) | 언제나 앞 **1칸**, 높이 차 −1·0·+1만(틈 건너기 없음). \|Δh\| ≥ 2 → `actor_blocked(reason=height)` + 경고 `too_high`. 그 밖 판정은 이동과 같은 순서 **[CE 확정 §8.4, K-3]** |
| `sense_blocked` | 앞 칸이 (보드 밖 ∨ `passable=false` ∨ `hazard≠none` ∨ `sense_blocked=true` ∨ 높이 차 ≠ 0)이면 참 — "`move_forward` 하면 제대로 한 칸 가지 못하는가"(`void`·`water`·접힌 다리·**다음 틱에 없을** 구름 발판도 참 — TP-5). `reason` 순서표는 CODING_ENGINE §8.3 **[U-DM-01 해소]** |
| `sense_item` | 선 칸에 `sense_item=true`이고 아직 수집되지 않은 오브젝트가 있으면 참(코인은 자동 수집이라 제외) |
| `sense_goal` | 선 칸이 목표 칸(`goal` 타일 ∪ `reach` 목표의 `cell`)이면 참(`on_goal`), 아니면 스테이지 목표가 **1개 이상이고 모두** 이뤄졌으면 참(`goals_met` — v0.7.5 Queen D-058 Q-E3: 빈 목록은 참이 아니다) **[CE 확정 §8.3]** |
| `interact` 대상 고르기 | 후보 = 선 칸(`reach=here`·`collect.mode=interact`) → 앞 칸(`reach=front`). **조건이 맞는 규칙이 있는 첫 후보**에 적용. 어디에도 맞는 규칙이 없으면 첫 후보 기준 경고(`interacted_nothing` 또는 `door_locked`), 후보가 없으면 `interacted_nothing{reason: nothing_here}` **[CE 확정 §8.5]** |
| 막힘·높이 초과·빈손·잠긴 문 | **비종료 경고**(보코 제자리, 프로그램 계속, 같은 블록의 남은 단위 명령은 건너뜀) **[D-032, U-DM-02 해소]** |
| 낙하·물·연료 소진·컨베이어 고리 | **종료 실패**(그 명령의 나머지 처리 중단) **[D-032]** |
| 컨베이어 | `on` 칸에 들어가면 `dir` 쪽으로 1칸 실려 감(연쇄). **한 명령 안에서 같은 컨베이어 칸을 다시 지나가면 즉시 `conveyor_loop`**(상한 w×d는 방어용으로 유지). 실려 갈 칸이 막혔거나 높이가 다르면 그 자리에서 멈춤(경고 없음) **[CE 확정 §8.6]** |
| 연료 | 스테이지 `resource_rules.fuel`이 있을 때만: `move`·`jump`가 **실제로 움직일 때만** 비용 차감, 모자라면 움직이지 않고 `out_of_fuel` 종료 실패. 회전·기다리기·상호작용·컨베이어는 비용 없음 **[CE 확정 §8.6]** |
| 한 칸 한 오브젝트 | v1은 칸마다 오브젝트 최대 1개(U-DM-05) |
| 결정성 | 같은 스테이지 + 같은 명령열 → 항상 같은 이벤트열. 난수·시간 사용 금지. 순회 순서 = `entities` 배열 순서, 스위치 신호 = `links` 순서, `goal_progress` = 목표 순서(CODING_ENGINE §8.9) |

**전역 틱과 구름 발판 `timed_platform` (D-031)** — 원문 §5.2 L1 "대기"(`wait`)에 퍼즐 안의 쓸모를 주는 Core 규칙이다.

| ID | 규칙 |
|---|---|
| TP-1 | 보드는 전역 정수 `tick`을 가진다. 실행 시작(IDLE·Reset 직후) `tick = 0`. **단위 명령 1개 = 1틱**: `move`·`turn`·`jump`·`interact`·`wait` 모두, 명령 처리의 **맨 처음에 `tick += 1`**(CODING_ENGINE SIM-G1). 감지(`sense_*`)·계산·반복 머리·막힌 명령 뒤 건너뛴 단위는 틱을 쓰지 않는다(막힌 단위 자신은 1틱) |
| TP-2 | `cycle` 메커닉의 상태는 저장하지 않고 **현재 `tick`에서 계산**한다(§6.2 CycleSpec). 구름 발판: `solid` = `passable=true`·`hazard=none`·`sense_blocked=false` / `gone` = 아래 타일(`void`) 속성 그대로(떨어짐·막힘 감지 참). 높이 = 그 칸 `heights` 값 |
| TP-3 | **틱이 넘어가는 순간의 판정**(D-031 "서 있는 동안 사라지면 떨어진다", GAME_DESIGN DM-GD-01 "다음 명령 시작 때"와 같은 순간): `tick += 1` 직후 ① 상태가 바뀐 `cycle` 엔티티마다 `entity_state_changed{from_state, to_state, cause: tick}`(엔티티 배열 순서) ② 액터가 선 칸의 구름 발판이 이제 `gone`이면 → `actor_fell{into: 선 칸, hazard: fall, by_command: vanish}` + **종료 실패 `fell_void`**(`message_args.cause = vanish`), 그 명령은 실행하지 않는다 ③ 아니면 명령을 실행(CODING_ENGINE §8.4·§8.5)하며, 이동·점프·컨베이어로 **들어가는 칸의 속성은 새 `tick` 기준** |
| TP-4 | 프로그램이 끝나면(또는 `goals_met`으로 끝나면) 틱이 더 넘어가지 않으므로 그 뒤에 발판이 사라져도 떨어지지 않는다. 목표 판정은 끝난 순간의 상태로 한다 |
| TP-5 | **감지 시점(D-031, U-DM-17 해소)**: `sense_blocked`는 "지금 앞으로 가면 괜찮나?"를 답하므로 **다음 이동이 판정될 틱(`tick + 1`) 기준**으로 앞 칸의 `cycle` 엔티티 상태를 본다(그 틱에 `gone`인 발판 = `reason: void`, `entity_id` = 그 발판) → 감지 결과와 바로 다음 `move_forward`의 결과가 **늘 일치**한다. 감지 자체는 틱을 올리지 않는다. `sense_item`·`sense_goal`은 **현재 상태** 기준(발밑·목표는 지금 이미 정해져 있다). 화면의 "곧 사라짐" 예고(UI_UX_SPEC §6.15)와 같은 정보다 |
| TP-6 | 배치: `allowed_tiles = [void]`, 칸당 1개(그 칸에 다른 엔티티 없음), `state`를 주면 오류(`STAGE_BAD_ENTITY_STATE` — 파생 상태). 액터 시작 칸에 둘 수 있는 것은 **틱 0에 `solid`인** 발판뿐(`STAGE_ACTOR_START_INVALID`). 시간에 따른 실제 통과 여부는 기준 해답 실행(D-021)이 확인한다 |
| TP-7 | **무한 반복 감지 열쇠**(CODING_ENGINE §5.9 `endless_loop`): 보드 부분 = `BoardSnapshot`에서 `tick`을 빼고 **`tick mod L`**을 넣은 것. `L` = 그 스테이지 모든 `cycle` 엔티티 `period`의 최소공배수(없으면 1, 최대 lcm(2..8) = 840). 다음 동작이 (VM 상태, 보드 상태, `tick mod L`)로만 정해지므로 같은 열쇠의 재등장 = 끝나지 않음의 증명이 그대로 성립한다. 열쇠는 `ProgramWorldPort.state_key()`가 만든다(L은 보드만 안다 — ARCHITECTURE §5.2). **정의(v0.5, AR3-020)**: `state_key()` = `BoardSnapshot.to_dict()`에서 `tick` 값만 `tick mod L`로 바꾼 정규 직렬화(키 정렬) — 스냅숏과 **따로 만든 직렬화를 쓰지 않는다**. 그래서 증명의 전제("열쇠가 다음 동작을 정하는 상태를 빠짐없이 담는다")가 §10.5의 스냅숏 완전성 하나로 모인다. **캐시(v0.7.5 — Queen D-065 C6-5·Q1 (a), 정의 불변)**: BoardSimulation은 상태를 바꾸는 모든 경로에서 오르는 **상태 세대**를 두고, 같은 세대·같은 `L`이면 지난 열쇠 문자열을 재사용한다 — 같은 직렬화의 재사용일 뿐 별도 직렬화가 아니다(CODING_ENGINE §5.9 VM-E2e) |
| TP-8 | 판정 식은 domain 순수 함수 하나(`TimedPlatformRule.is_solid(params: Dictionary, tick: int) -> bool`, `core/domain/board/rules/`)에만 있다. BoardSimulation과 화면의 박자 구슬(UI_UX_SPEC §6.15)이 같은 함수를 부른다(규칙 중복 금지) |

### 6.4 기준 메커닉 표 (BRIEF §5 전부 — `mechanics.json`의 초기 값, 타일 5 + 오브젝트 13 = 18종)

타일:

| mechanic_id | passable | hazard | sense_blocked | sense_goal | 비고 |
|---|---|---|---|---|---|
| `ground` | true | none | false | false | 기본 발판 |
| `void` | true | fall | true | false | 떨어짐 |
| `water` | true | water | true | false | 떨어짐과 같은 실패, 표현만 다름 |
| `wall` | false | none | true | false | 통과 불가 |
| `goal` | true | none | false | true | 목표 칸 |

오브젝트:

| mechanic_id | states(기본) | 상태별 passable / sense_blocked | sense_item | interaction | on_enter / collect | link | params | allowed_tiles |
|---|---|---|---|---|---|---|---|---|
| `gem` | present(→수집 시 제거) | true / false | true | — | collect: interact, item `gem`, inventory | — | — | ground, goal |
| `coin` | present | true / false | false | — | collect: **enter**(자동), item `coin` **[U-DM-03]** | — | — | ground, goal |
| `key` | present | true / false | true | — | collect: interact, item `key` | — | — | ground |
| `package` | present | true / false | true | — | collect: interact, item `package` | — | — | ground |
| `switch` | off / on | true / false | false | here: `toggle_state` | — | emits_links | `links`: Array[entity id] | ground |
| `door` | closed / open | closed F/T · open T/F | false | front: 열쇠 소비 → open (`requires_item=none`이면 스위치로만) | — | accepts (on=open) | `requires_item` | ground, goal |
| `bridge` | retracted / extended | retracted: 아래 타일(void/water) 속성 그대로 · extended: T/F, hazard none | false | — | — | accepts (on=extended) | `orientation`: Enum{NS,EW} (표현용) | void, water |
| `npc` | idle / served | F / T | false | front: 인벤토리에 `accepts` 아이템이 있으면 `deliver` → served, 없으면 말하기 | — | — | `npc_id`: NsId, `accepts`: Array[item], `line_key`: LocKey | ground |
| `obstacle` | — | F / T | false | `{reach: front, rules: []}`(v0.7.5 — Queen D-058 CR-B5: 앞 칸 후보는 되지만 맞는 규칙이 없다 → 앞 장애물에 손 쓰기 = 경고 `interacted_nothing{reason: not_usable}`, CODING_ENGINE §8.5. v1 밀기 없음) | — | — | `variant`: Enum{rock,crate} (표현용) | ground |
| `conveyor` | on / off | true / false | false | — | on_enter(on): convey `dir` | accepts (on=on) | `dir`: Dir | ground |
| `device` | off / on | true / false | false | here: off→on (끄기 없음) | — | — | — | ground |
| `fuel_cell` | present | true / false | true | — | collect: interact, to resource `fuel`, `amount` | — | `amount`: int(기본 3, 1~9) | ground |
| `timed_platform` (D-031, 화면 이름 "구름 발판") | solid / gone — **틱에서 계산**(`cycle`, 시작 상태를 주지 않음) | solid: T / F, hazard none · gone: 아래 `void` 그대로(떨어짐, 막힘 감지 참) | false | — | — | — | `period`: int(기본 4, 2~8), `solid_ticks`: int(기본 2, 1~`period`−1), `phase`: int(기본 0, 0~`period`−1) | void |

- 모든 메커닉의 `since_core` = `0.1.0`(Phase 3에 18종 전부 구현 — Phase 5 "Core 변경 없음"을 지키기 위해, ARCHITECTURE §13). `visual_key` = `core.visual.<mechanic_id>`(타일은 `core.visual.tile_<id>`).
- `timed_platform` 규칙은 §6.3 TP-1~TP-8. W1 s10(GAME_DESIGN, `period 4 · solid_ticks 2 · phase 1`)이 첫 사용처.

---

## 7. StageDefinition (`boko.stage`)

### 7.1 예시 (Adventure Island 가상 스테이지 — 값은 형식 설명용, 실제 수치는 GAME_DESIGN)

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s03",
  "mission_id": "adventure_island.m02",
  "kind": "normal",
  "title_key": "adventure_island.stage.s03.title",
  "briefing_key": "adventure_island.stage.s03.briefing",
  "success_key": "adventure_island.stage.s03.success",
  "learning": { "objectives": ["adventure_island.obj_sequence"], "concepts": ["sequencing"], "level": 1 },
  "board": {
    "size": [5, 4],
    "tiles": [
      "...#.",
      "._..G",
      "..~..",
      "....."
    ],
    "heights": [
      "00000",
      "00110",
      "00000",
      "00000"
    ]
  },
  "entities": [
    { "id": "gem_1", "type": "gem", "cell": [4, 0] },
    { "id": "sw_1", "type": "switch", "cell": [0, 3], "params": { "links": ["br_1"] } },
    { "id": "br_1", "type": "bridge", "cell": [2, 2], "state": "retracted", "params": { "orientation": "EW" } }
  ],
  "actor": { "start": { "cell": [0, 0], "facing": "E" }, "inventory": {}, "resources": {} },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      { "type": "reach", "cell": [4, 1] },
      { "type": "collect_all", "entity_type": "gem" }
    ]
  },
  "palette": {
    "blocks": ["move_forward", "turn_left", "turn_right", "jump", "interact"],
    "max_blocks": 12,
    "block_limits": { "jump": 2 },
    "max_functions": 0,
    "max_variables": 0
  },
  "starter_program": null,
  "par": { "blocks": 7, "commands": 11 },
  "stars": { "two_star_block_slack": 2 },
  "hints": [
    { "level": 1, "text_key": "adventure_island.stage.s03.hint.1" },
    { "level": 2, "text_key": "adventure_island.stage.s03.hint.2", "highlight_cells": [[2, 1], [3, 1]] },
    { "level": 3, "text_key": "adventure_island.stage.s03.hint.3", "highlight_blocks": ["jump"], "reveal_solution_prefix": 2 }
  ],
  "reference_solutions": [
    { "solution_id": "par", "expect": { "success": true, "stars": 3, "blocks_used": 7 },
      "program": { "format": "boko.program", "schema_version": 1, "next_node_seq": 8,
                   "variables": [], "functions": [], "main": [ "…생략…" ] },
      "note": "par 해답" }
  ],
  "rewards": {
    "first_clear": { "coins": 10, "xp": 20, "items": [] },
    "per_new_star": { "coins": 5, "xp": 5 },
    "replay": { "coins": 0, "xp": 2 }
  },
  "unlock": null,
  "execution_limits": { "max_steps": 2000 },
  "resource_rules": null,
  "presentation": { "camera_preset": "iso_default", "backdrop_scene": null, "music": null },
  "tutorial": null
}
```

### 7.2 최상위 필드

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `format` / `schema_version` | | Y | | `"boko.stage"` / 1 | |
| `stage_id` | NsId | Y | — | 스테이지 ID | manifest `stage_list`에 있고, 파일 이름 = `<local_id>.json` |
| `mission_id` | NsId\|null | N | null | 이 스테이지를 감싸는 미션(§8.3) | world.json `missions[].stage_ids`와 서로 일치해야 함 |
| `kind` | Enum{`normal`,`tutorial`,`challenge`} | N | `normal` | `challenge` = 원문 L5 도전 스테이지(D-019) | |
| `title_key` / `briefing_key` | LocKey | Y | — | 제목 / 미션 패널 설명(원문 §2.2-3 "미션을 이해") | 로케일 완전성 |
| `success_key` | LocKey | N | null | 성공 말풍선 | |
| `learning` | Learning | Y | — | 학습 목표(원문 §4.1 C Learning Objectives) | §7.3 |
| `board` | Board | Y | — | 격자 보드 | §7.3 |
| `entities` | Array[EntityPlacement] | N | `[]` | 오브젝트 배치 | §7.4 |
| `actor` | ActorSetup | Y | — | 액터 시작 상태 | §7.4 |
| `goals` | GoalSet | Y | — | 완료 조건 | §7.5 |
| `palette` | Palette | Y | — | 허용 블록·블록 수 제한 | §7.6 |
| `starter_program` | Program\|null | N | null | 처음부터 놓여 있는 프로그램(튜토리얼). `locked` 노드 가능 | §5 검증 통과, 팔레트 밖 블록은 `locked`일 때만 허용 |
| `par` | Par | Y | — | 기준 블록 수(D-021) | §7.7 |
| `stars` | StarRules | N | 기본 규칙 | 별점 규칙 | §7.7 |
| `hints` | Array[Hint] | Y | — | 힌트 1~3단계(원문 §8 "힌트와 단계별 설명") | §7.8 |
| `reference_solutions` | Array[ReferenceSolution] | Y | — | 기준 해답(D-021) | §7.9 |
| `rewards` | StageRewards | N | Core 기본(§11.1) | 보상 | §7.10 |
| `unlock` | UnlockSpec\|null | N | null(= `stage_list`의 바로 앞 스테이지 완료) | 잠금 해제 조건(원문 §8) | §8.4 |
| `execution_limits` | ExecutionLimits(부분) | N | Core 기본 | 실행 한도 덮어쓰기(원문 §5.3) | §7.11 |
| `resource_rules` | ResourceRules\|null | N | null | 연료 등 자원 규칙(W4) | §7.11 |
| `presentation` | StagePresentation | N | 기본 | 카메라·배경 씬·음악 | §7.12 |
| `tutorial` | Array[TutorialStep]\|null | N | null | 튜토리얼 단계(형식만; 내용은 GAME_DESIGN·UI_UX_SPEC) | §7.12 |
| `solve_together` | SolveTogether\|null | N | null | (v0.7.11 — P5, OD-26 · Queen D-095 Q-P5-4) **함께 풀기**: 이 스테이지에서 실패가 쌓이면 NPC가 힌트를 차례로 함께 보자고 권한다(정답 공개 아님 — 원문 §8). null = 이 스테이지엔 없음 | §7.8 아래 SolveTogether |

### 7.3 Learning · Board

**Learning**: `objectives`(Array[NsId] — world.json `learning_objectives`에 있어야 함, 1개 이상), `concepts`(Array[학습 분류], §8.5), `level`(int 1~5 — 원문 §5.2 Level).

**Board**

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `size` | `[w, d]` int | Y | — | 가로(x)·세로(z) 칸 수 | 1~16(§1.5) |
| `legend` | object(char→tile id) | N | `mechanics.json`의 `default_legend` | 글자→타일 대응. 스테이지가 일부만 덮어써도 된다(병합) | 키는 1글자, 값은 tile 메커닉, 공백 문자 금지 |
| `tiles` | Array[string] | Y | — | 행 = z(첫 행 z=0, 북쪽), 글자 = x | 행 수 = d, 각 행 길이 = w, 모든 글자가 legend에 있음 |
| `heights` | Array[string]\|null | N | null(모두 0) | 같은 모양의 숫자 행(`0`~`9`) | 크기 일치, 숫자만 |

> 텍스트 격자를 쓰는 이유: 사람이 JSON을 직접 읽고 고치기 쉽고(지도처럼 보임), 향후 BoKo Creator SDK(원문 §7)의 내보내기 형식으로도 단순하다.

### 7.4 EntityPlacement · ActorSetup

**EntityPlacement**

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `id` | string | Y | — | 스테이지 안 엔티티 ID | §2.1, 유일 |
| `type` | CoreId | Y | — | `entity` 메커닉 ID(BRIEF §5) | MechanicRegistry에 있음, `since_core` ≤ `minimum_core_version` |
| `cell` | Cell | Y | — | 위치 | 보드 안, 그 칸 타일이 `allowed_tiles` 안, 칸당 1개(U-DM-05), 액터 시작 칸과 겹치면 안 됨(예외: `passable=true` 수집형 — 단 자동 수집 `coin`은 시작 칸 금지, CODING_ENGINE §8.6 / 틱 0에 `solid`인 `timed_platform`, §6.3 TP-6) |
| `state` | string | N | `default_state` | 시작 상태 | 메커닉 `states` 안. `cycle` 메커닉(`timed_platform`)에는 쓰지 않는다(쓰면 오류 — 상태는 틱에서 계산) |
| `params` | object | N | `{}` | 메커닉 파라미터 | 메커닉 `params` 형식. `links`의 대상은 같은 스테이지의 `accepts_links` 엔티티 |

**ActorSetup**

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `start.cell` | Cell | Y | — | 시작 칸 | 보드 안, **틱 0의 유효 속성**이 `passable=true`, `hazard=none`(`STAGE_ACTOR_START_INVALID`) |
| `start.facing` | Dir | Y | — | 시작 방향 | |
| `inventory` | object(item→int) | N | `{}` | 처음 들고 있는 아이템 | item ∈ {gem, coin, key, package}, 값 ≥ 0 |
| `resources` | object(resource→int) | N | `{}` | 자원 초기값(`fuel`) | `resource_rules`에 정의된 자원만 |

v1은 액터 1명(`actor_id` = `boko`)이다.

### 7.5 GoalSet · Goal (목표 종류)

**GoalSet**: `mode`: Enum{`all`} (v1은 모든 목표 충족), `evaluate`: Enum{`on_program_end`,`on_goals_met`} (기본 `on_program_end` — 프로그램이 정상 종료됐을 때 판정 / `on_goals_met` — 모든 목표가 채워지는 순간 성공으로 끝냄. 기본값 확정 = CODING_ENGINE EC-G4·GAME_DESIGN, U-DM-12 해소. W1은 모든 스테이지에 명시), `list`: Array[Goal] (1개 이상).

> `repeat_forever`(D-027)는 스스로 끝나지 않으므로, **실행이 `repeat_forever` 안에 있는 동안에는 `evaluate` 값과 관계없이** 목표를 확인해 모두 채워지면 성공으로 끝낸다(`RunReport.ended_by = goals_met`). 확인 시점(U-DM-14 해소, CODING_ENGINE §5.10·EC-G1): ① 명령 결과(`ok`·`blocked`) 직후 ② `repeat_forever` 머리 단계 직후. 종료 실패가 난 명령에서는 확인하지 않는다(EC-G3). 목표를 채우지 못한 채 한도에 닿으면 원래 한도 코드(`step_limit`/`command_limit`/`time_limit`)의 종료 실패이고 메시지 키만 `core.fail.forever_limit`("'계속 반복'이 멈추지 않았어. 목표에 닿으면 저절로 끝나")로 바뀐다. 같은 동작이 되풀이되면 한도 전에 `endless_loop`로 끝난다(§10.6).

| `type` | 파라미터 | 충족 조건 | 사용 월드 예 |
|---|---|---|---|
| `reach` | `cell`: Cell\|null | 판정 시점에 액터가 `cell`(null이면 아무 `goal` 타일) 위 | 전 월드("목적지에 도착") |
| `collect_all` | `entity_type`: {gem, coin, key, package, fuel_cell} | 그 종류 오브젝트가 모두 수집됨 | W1 "보물을 찾아라" |
| `collect_count` | `entity_type`, `count`: int | 그 종류를 `count`개 이상 수집 | |
| `deliver` | `item`: {package, gem, key}, `to_entity_id`: string | 해당 NPC 엔티티에 아이템 전달(상태 `served`) | W1 "NPC에게 아이템을 전달하라" |
| `activate_all` | `entity_type`: {device, switch}, `state`: string(기본 `on`) | 그 종류가 모두 해당 상태 | W2 "여러 장치를 활성화하라" |
| `entity_state` | `entity_id`, `state` | 특정 엔티티가 해당 상태 | W3 "특정 조건에서만 문을 열어라" |
| `resource_at_least` | `resource`: `fuel`, `amount`: int | 판정 시점 자원 ≥ amount | W4 "연료를 계산해 목적지에 도착하라" |

공통 선택 필드: `label_key`(LocKey — 기본 요약 `core.goal.<type>.summary` 대신, 모듈 키 꼴 = §3.2 `<module_id>.stage.<local_id>.goal.<name>`). 검증: 대상 오브젝트가 보드에 실제로 있어야 한다(`collect_all`에 대상 0개면 오류).

### 7.6 Palette

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `blocks` | Array[block_id] | Y | — | 팔레트에 보일 블록(스테이지별 "사용 가능 여부") | BlockRegistry·enabled, 중복 없음, 1개 이상 |
| `max_blocks` | int\|null | N | null | 프로그램 전체 블록 수 상한(W2 "제한된 블록으로") — 편집기가 막고 검증기도 거부 | ≥ `par.blocks` |
| `block_limits` | object(block_id→int) | N | `{}` | 블록별 개수 상한 | 키 ⊆ `blocks` |
| `max_functions` | int | N | 팔레트 `blocks`에 `function_define`이 있으면 1, 없으면 0(v0.7.12 — Q-C4-1: `function_call`만 있는 팔레트도 0 — 정의를 잠긴 시작 블록으로만 주는 스테이지는 이 값을 **명시**한다. 안 쓰면 기준 해답이 `too_many_functions`로 모듈 오류 `STAGE_PROGRAM_INVALID` — MODULE_SYSTEM §3.4. 팔레트에 정의 블록이 없는데 값이 > 0이면 `STAGE_PALETTE_INCONSISTENT` 경고 — 의도면 그대로 둔다) | 함수 정의 개수 상한 | ≤ 8 |
| `max_variables` | int | N | 변수 블록이 있으면 2, 없으면 0 | 변수 개수 상한 | ≤ 8 |
| `preset_variables` | Array[VariableDecl] | N | `[]` | 스테이지가 미리 만들어 둔 변수(예: `fuel`). (v0.7.14) **스테이지를 열 때 프로그램에 선언된다**: 초안·`starter_program`이 없으면 빈 프로그램 = `ProgramModel.empty(preset_variables)`(CODING_ENGINE 3.9절), 있으면 같은 `variable_id` 선언이 없는 프리셋만 `variables` 끝에 더한다(있으면 그 선언 그대로 — 아이 것·옛 초안 호환, 아이 블록은 건드리지 않음). 지우기·이름 바꾸기 불가(CODING_ENGINE ED-VAR `locked`). 처음 값을 바꾸는 화면 길은 없다(편집 연산만 있음 — 처음 값은 스테이지가 정한다) | §5.2 |
| `input_limits` | object(`"<block_id>.<input>"` → `{min:int, max:int}`) | N | `{}` | 이 스테이지에서 블록 입력 리터럴의 범위를 **좁힌다**(예: 튜토리얼 `"move_forward.steps": {"min":1,"max":1}`). `min == max`이면 편집기는 숫자 칩을 숨기고 그 값을 고정 표시한다(GAME_DESIGN DM-GD-10 — W1 s01~s03의 `x_input_limits` 대체) | 키의 `block_id` ∈ `blocks`, `input`은 그 블록의 `int` 입력, 블록 `min`/`max` 범위 안, `min ≤ max`. 위반하는 리터럴은 `param_out_of_range`. 식이 꽂힌 입력은 런타임에 같은 범위로 `value_out_of_range` |

### 7.7 Par · StarRules (원문 §8 평가 기준)

**Par**: `blocks`(int ≥ 1, 필수 — 3별 기준 블록 수), `commands`(int\|null — 3별 기준 명령 실행 수. null이면 명령 수는 별점에 안 씀).

**StarRules**: `two_star_block_slack`(int, 기본 2), `two_star_command_slack`(int\|null, 기본 null).

**별점 기본 공식** (StarRater, 도메인) — 성공하면 최소 1개(BRIEF 용어집):

| 별 | 조건 |
|---|---|
| ★ | 목표 달성(성공) |
| ★★ | 성공 ∧ `blocks_used ≤ par.blocks + two_star_block_slack` ∧ (`par.commands`가 null ∨ `commands_executed ≤ par.commands + (two_star_command_slack ?? ∞)`) |
| ★★★ | 성공 ∧ `blocks_used ≤ par.blocks` ∧ (`par.commands`가 null ∨ `commands_executed ≤ par.commands`) |

기본 규칙(`two_star_block_slack = 2`, `two_star_command_slack = null`)으로 이 공식은 **D-038 별점 기본안과 같다**: ★ 성공 / ★★ 블록 ≤ par+2 / ★★★ 블록 ≤ par ∧ 명령 ≤ `par.commands`. 부딪힌 명령도 `commands_executed`에 들어가므로 ★★★(명령 기준)에 영향을 줄 수 있다(CODING_ENGINE EV-2, GAME_DESIGN U-CE-10 결정).

원문 §8의 다섯 기준과의 연결: 목표 달성 = 성공 판정 / 사용한 블록 수 = `blocks_used` / 명령 실행 횟수 = `commands_executed` / 효율성 = par 대비 / 문제 해결 과정 = `StageResult`의 `attempt_index`·`hints_used_max_level`·`step_mode_used`(§10.9)를 기록해 업적·학습 가이드에 쓰되 **별점을 깎는 데 쓰지 않는다**(D-026 실패 압박 완화). 저장된 `best_stars`는 내려가지 않는다(다시 해서 별이 적게 나와도 최고 기록 유지). 재시도 횟수 제한 없음(D-026).

### 7.8 Hint

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `level` | int | Y | — | 1~3 | 배열 안 유일, 1부터 빈틈없이 오름차순(1개 이상 3개 이하) |
| `text_key` | LocKey | Y | — | 힌트 문장 | 로케일 완전성 |
| `highlight_cells` | Array[Cell] | N | `[]` | 보드에서 빛낼 칸 | 보드 안 |
| `highlight_blocks` | Array[block_id] | N | `[]` | 팔레트에서 빛낼 블록 | ⊆ `palette.blocks` |
| `reveal_solution_prefix` | int | N | 0 | 3단계에서만: 첫 번째 **성공** 기준 해답(`expect.success`가 참인 첫 해답 — 없으면 맨 앞. v0.7.12 — Queen D-098 Q-E2-2: 실패 예시가 앞에 오면 틀린 앞부분을 보이게 되므로)의 앞 n개 문장을 "흐린 블록"으로 보여 줌. v0.7.11(P5): n의 단위 = 블록 수 집계(§5.6)와 같은 블록 — `main`을 전위 순서로 센 앞 n개(감싸는 블록 1개 + 안쪽은 다음 차례, 숫자 칩 제외), 화면 규칙 UI_UX_SPEC §6.10 | level 3만, ≤ `floor(par.blocks / 2)` — 정답 전체를 바로 보여주지 않는다(원문 §8) |
| `for_failure_codes` | Array[실패 코드] | N | `[]` | (Could) 직전 실행이 이 코드들 중 하나로 끝났으면 힌트 패널이 이 단계를 먼저 권한다(예: 강에 빠짐 → 다리 힌트). 힌트를 자동으로 열지는 않는다(D-026) | 값 ∈ §10.6 코드(종료·경고 모두). CODING_ENGINE DMP-9 · GAME_DESIGN DM-GD-12 |

**SolveTogether**(v0.7.11 — P5 단계 0: OD-26 "3번 실패하면 노바와 함께 풀기"를 **범용 선택 필드**로 — Queen D-095 Q-P5-4. 스테이지가 켜고, 없거나 null이면 그 스테이지에는 함께 풀기가 없다. module_id를 Core에 쓰지 않는다 — R-8)

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `npc_id` | NsId | Y | — | 함께 풀자고 권하고 힌트 카드에 이름·몸 색으로 나오는 NPC | **이 모듈** world.json `npcs[]`의 `npc_id`(아니면 `REF_UNKNOWN_ID`) |

- 권하는 때 = 그 스테이지의 **실패 횟수가 3 이상**이 되는 종료 실패 직후(3 = Core 상수 — 데이터 필드가 아니다). **실패 횟수 = 시도 기록**: 저장 `progress.stages[<stage_id>].attempts`를 그 스테이지 첫 성공 전까지 센 값(§12.3 — Stop·즉시 실행은 시도가 아니다, §10.9). 화면 규칙 = UI_UX_SPEC §6.10.
- 힌트 단계(`hints`)를 바꾸지 않는다 — 함께 풀기는 **있는 힌트를 차례로** 연다(새 문장 없음, 기준 해답 공개 없음 — 3단계 `reveal_solution_prefix` 상한 그대로). 별·보상에 영향 없음(힌트 기록 `hints_used_max_level`만 — §7.7).
- 검증 코드(MODULE_SYSTEM §3.4 — **새 코드 없음**): 객체·null이 아님 `STAGE_WRONG_TYPE` · `npc_id` 없음 `STAGE_MISSING_FIELD` · NsId 꼴이 아님 `ID_BAD_NSID` · 모르는 키 `STAGE_UNKNOWN_FIELD`(경고) · 이 모듈 NPC가 아님 `REF_UNKNOWN_ID`. 선택 필드라 `schema_version` 불변(M-1).

### 7.9 ReferenceSolution (D-021)

| 필드 | 타입 | 필수 | 설명 | 검증 규칙 |
|---|---|---|---|---|
| `solution_id` | string `^[a-z0-9_]+$` | Y | 해답 이름 | 스테이지 안 유일 |
| `program` | Program | Y | 해답 프로그램 | 이 스테이지 팔레트·한도로 §5.5 검증 통과 |
| `expect.success` | bool | Y | 기대 성공 여부(실패 예시 해답도 둘 수 있음 — 실패 원인 설명 테스트용) | |
| `expect.stars` | int\|null | N | 기대 별 수 | |
| `expect.blocks_used` / `expect.commands_executed` | int\|null | N | 기대 집계 | |
| `expect.failure_code` | string\|null | N | `success=false`일 때 기대 실패 코드(§10.6) | |
| `note` | string | N | 개발 메모(표시 안 함) | |

스테이지마다 `expect.success=true ∧ expect.stars=3`인 해답이 **최소 1개** 있어야 한다(3별 달성 가능 증명). 자동 테스트(TEST_PLAN)가 모든 스테이지의 모든 해답을 headless로 실행해 `expect`와 대조한다.

### 7.10 StageRewards

| 필드 | 타입 | 필수 | 기본값 | 설명 |
|---|---|---|---|---|
| `first_clear` | Reward | N | Core 기본 | 처음 성공 시 |
| `per_new_star` | `{coins:int, xp:int}` | N | Core 기본 | 지금까지 최고 별보다 새로 얻은 별 1개당 |
| `replay` | `{coins:int, xp:int}` | N | Core 기본 | 이미 깬 스테이지를 다시 성공했을 때(새 별 없음) |

**Reward**: `coins`(int ≥ 0), `xp`(int ≥ 0), `items`(Array[NsId] — 꾸미기 ID, §11.2). 계산 규칙은 §11.1.

**덮어쓰기 = 칸별**(v0.7.10 — P4-A N-A04, Queen D-080 기록): 스테이지 `rewards`의 한 칸(예: `first_clear`)을 주면 그 칸의 **준 키만** 바꾸고 빠진 키는 Core 기본(`rewards.json` — 도전 스테이지는 `*_challenge` 값)이다. 예 `first_clear: {"coins": 15}` = 코인 15 · XP Core 기본. 미션 `rewards`·월드 `rewards.world_complete`·업적 `reward`도 같은 합치기(구현 `RewardCalculator.merge_reward` — ARCHITECTURE §6.5 보조 표).

### 7.11 ExecutionLimits · ResourceRules

**ExecutionLimits** (원문 §5.3 실행 횟수·시간 제한) — 값은 **CODING_ENGINE §7.1(LIM-1)이 확정**(U-DM-13 해소). 스테이지는 아래 범위 안에서만 덮어쓸 수 있다(빠진 필드 = Core 기본, 병합 `ExecutionLimits.merge(core, stage) -> Result`, 범위 밖 = `STAGE_LIMITS_INVALID`).

| 필드 | 타입 | Core 기본 | 스테이지 덮어쓰기 범위(하한~Core 상한) | 의미 |
|---|---|---|---|---|
| `max_steps` | int | **10000** | 1 ~ 20000 | VM 세는 단계(노드 평가) 수 — 명령 없는 무한 반복 방지 |
| `max_commands` | int | 300 | 1 ~ 1000 | 단위 명령 수. GAME_DESIGN 권고: 스테이지 값 `max(50, 3 × par.commands)` |
| `max_call_depth` | int | 16 | 1 ~ 32 | 함수 호출 깊이(재귀는 검증이 먼저 막는다 — 방어선) |
| `max_run_ms` | int | **240000** | 1000 ~ 600000 | **1배속 환산** 실행 시간 = Σ(프레임 사이 실제 시간, 최대 250 ms로 자름) × 현재 속도. RUNNING·STEPPING·WAITING_PRESENTATION에서만 누적(일시정지·연출·끝 상태 제외). 느린 속도로 보는 아이가 손해 보지 않는다(CODING_ENGINE §7.3 LIM-T4). `RunReport.duration_ms`는 실제 시간 |
| `frame_step_budget` | int | 200 | **10** ~ 2000 | 한 프레임에 처리할 VM 단계 수(화면 멈춤 방지 — M4 실측 1.1~1.2 ms/프레임, 저사양 값은 PERFORMANCE_PLAN이 조정) |

덮어쓸 수 **없는** Core 상수(CODING_ENGINE LIM-2): 무한 반복 감지 항상 켬(`endless_loop`), 표현 감시 `max(8000, 8000/속도)` ms(명령 표현 EC-W1·결과 연출 EC-W3 같은 값), 실행 기록 2,000개(§10.8), 프로그램 노드 300·깊이 12·함수 8·변수 8(§1.5), 정수 범위 ±9999. 코드 상수 이름(v0.7.5 기록 — Queen D-057 Q-6): `ExecutionLimits.MAX_NODES`·`MAX_DEPTH`·`MAX_FUNCTIONS`·`MAX_VARIABLES`·`TRACE_MAX`·`INT_MIN`·`INT_MAX`·`WATCHDOG_MIN_MS`, 스테이지 범위 표 = `ExecutionLimits.FIELDS`(필드 → [Core 기본, 하한, 상한]).

**Core 전용 필드 `frame_time_cap_ms`**(v0.7.5 — Queen D-065 C6-4, CODING_ENGINE §6.7·§7.1): `float`, **제품 기본 2.0**(ms), 0 = 끔 — 한 `tick()` 안 VM 실행 시간 상한. **스테이지 `execution_limits`의 필드가 아니다**(위 표·`FIELDS`에 없다 — 스테이지 JSON에 쓰면 모르는 키 = `STAGE_LIMITS_INVALID`). `ExecutionLimits.merge(core, stage)`는 이 값을 `core`에서 그대로 옮긴다. HeadlessRunner(`VirtualClock`) 경로는 한도 사본에 0을 넣는다. 저장 형식이 아니므로(메모리 객체) `schema_version` 불변.

**ResourceRules**: `fuel`: `{ "cost_per_move": int(기본 1), "cost_per_jump": int(기본 1), "max": int\|null }`. 있으면 액터 `resources.fuel` 필수.

### 7.12 StagePresentation · TutorialStep

**StagePresentation**: `camera_preset`(string — `presets.json`의 `board_camera` 값, 기본 `iso_default`), `backdrop_scene`(AssetRef\|null — 모듈의 **스크립트 없는** 장식 씬, D-008·D-030), `music`(AssetRef\|null — 없으면 월드 음악), `theme_override`(Theme 부분, §8.2), `fog_radius`(int\|null, 기본 null — **표현 전용** 안개: 보코에서 맨해튼 거리 `fog_radius` 칸 밖은 흐리게 그린다. 시뮬레이션·감지·목표 판정과 무관, 1~16. W3 "조건문이 필요해 보이게" — GAME_DESIGN DM-GD-06). **v0.7.11 소비 계약**(P5 — Queen D-095 Q-P5-16 "넣음"): 퍼즐 보드 표현(BoardPresenter — 구현 P5-P)이 보코의 **표현 기준 칸**(그려진 보코가 서 있는 칸 — 명령 연출이 끝날 때마다 다시)에서 맨해튼 거리가 `fog_radius`보다 큰 칸의 타일을 흐리게 그리고 그 칸의 엔티티·목표 깃발은 그리지 않는다(다가가면 나타난다 — 시뮬레이션의 엔티티는 그대로). 그림 규칙 = UI_UX_SPEC §6.16. 실행·감지·목표·실패 판정과 힌트 칸 고리·실패 표시는 안개와 무관하다(표현 전용 그대로 — 접근자 `fog_radius` 0 = 안개 없음). **v0.7.12** `fog_reveal`(Array[string]\|null, 기본 null — Queen D-098 CR-C3-5, P5-I0): 이 스테이지 `entities`의 id 목록 — 그 엔티티는 안개 칸에 있어도 **그린다**(타일은 안개 그대로, 깃발·다른 엔티티는 규칙 그대로). 덫처럼 처음부터 보여야 공정한 것에만 쓴다(그림 규칙 UI_UX_SPEC §6.16·§6.17). 표현 전용 — 시뮬레이션·감지·판정과 무관. 검증(MODULE_SYSTEM §3.4 — 새 코드 없음): 배열·null이 아님·원소가 문자열이 아님 = `STAGE_WRONG_TYPE` · 이 스테이지에 없는 id = `REF_UNKNOWN_ID`. 접근자 `StageDefinition.fog_reveal()`(없음 = 빈 목록). **StagePresentation 알려진 키** = `camera_preset`·`backdrop_scene`·`music`·`theme_override`·`fog_radius`·`fog_reveal` — 그 밖의 키는 R-5대로 **경고** `STAGE_UNKNOWN_FIELD`(무시하고 계속, `x_` 확장 키는 조용히 허용 — v0.7.12: 전에는 경고 없이 지나갔다).

**TutorialStep**(형식만, 내용은 GAME_DESIGN): `step_id`(string), `text_key`(LocKey), `highlight`(`{ "ui": string|null, "cells": [Cell] }` — `ui` 형식 `^[a-z_]+(:[a-z0-9_]+){0,2}$`, 값 목록은 `presets.json` `tutorial_targets` = UI_UX_SPEC §5.12. 모르는 값은 경고 + 강조 없이 말풍선만), `advance_on`: Enum{`tap`,`block_added`,`run_started`,`run_finished`,`stage_succeeded`}.

**표현 값 목록 `presets.json`(`boko.presets`)** — 모듈 검증기가 문서가 아니라 데이터로 검사하도록(MODULE_SYSTEM AP-3, UI_UX_SPEC DM-UX-12). 값의 뜻·추가는 UI_UX_SPEC·GAME_DESIGN이 정하고 이 파일이 런타임 정본이다. **v0.7.7(Queen D-074 Q-P4-12)**: 이 파일은 **이름 목록**이다 — 각 이름의 수치(카메라 거리·각도·높이 등)는 코드 상수 표(예: `presentation/camera/camera_tuning.gd`)에 그대로 두고, 이름 집합이 이 파일과 같은지를 시험이 대조한다(값을 두 곳에 두지 않는다).

```json
{ "format": "boko.presets", "schema_version": 1,
  "board_camera":     ["iso_default", "iso_low", "wide", "top_down"],
  "hub_camera":       ["follow_default"],
  "tile_style":       ["grass", "metal", "forest", "space"],
  "emote":            ["neutral", "happy", "excited", "surprised", "thinking", "proud", "worried", "sad"],
  "map_anchor":       ["island_1", "island_2", "island_3", "island_4", "island_5", "island_6", "island_7", "island_8"],
  "tutorial_targets": ["palette", "palette_block:*", "program_area", "program_start", "program_end", "insert_cursor",
                       "program_node:*", "param_chip:*:*", "block_counter", "undo_button", "trash",
                       "run_button", "step_button", "stop_button", "reset_button", "speed_toggle", "hint_button",
                       "mission_button", "guide_button", "goal_chips", "pause_button",
                       "board", "board_actor", "camera_buttons"] }
```

| 키 | 쓰는 필드 | 값 정의 | 모르는 값 |
|---|---|---|---|
| `board_camera` | `StagePresentation.camera_preset` | UI_UX_SPEC §4.7(GAME_DESIGN §4.2.2와 같음) | 검증 오류 |
| `hub_camera` | `HubSpec.camera_preset` | GAME_DESIGN | 검증 오류 |
| `tile_style` | `Theme.tile_style`(§8.2.1) | GAME_DESIGN·UI_UX_SPEC | 검증 오류 |
| `emote` | `DialogueFacade.set_emote()`(ARCHITECTURE §5.12.2) | WF-04 — `sad`·`worried`는 아이의 실패에 반응해 쓰지 않는다(D-026) | 런타임 `neutral` + 경고 |
| `map_anchor` | `world.map.map_anchor`(§8.2) | WF-03 — 1~4 기본 월드, 5~8 확장 | 자동 배치 + 경고 |
| `tutorial_targets` | `TutorialStep.highlight.ui` | UI_UX_SPEC §5.12(`*` = 그 자리의 ID) | 경고 |

---

## 8. WorldDefinition (`boko.world`) — NPC·미션·학습 목표

v1은 **모듈 하나 = 월드 하나**(BRIEF 용어집)이므로 `world_id` = `module_id`다. 월드 이름·설명은 manifest의 `display_name`·`description`이 정본이다(중복 금지).

### 8.1 예시

```json
{
  "format": "boko.world",
  "schema_version": 1,
  "world_id": "adventure_island",
  "tagline_key": "adventure_island.world.tagline",
  "map": { "order": 1, "map_anchor": "island_1", "icon": "assets/ui/world_icon.png" },
  "unlock": { "mode": "all", "requires": [] },
  "completion": { "type": "all_stages" },
  "theme": {
    "palette": { "sky_top": "#8fd3ff", "sky_bottom": "#e9f8ff", "tile_top": "#7bd36a",
                 "tile_side": "#b07d4f", "accent": "#ffcf4a", "fog": "#dff3ff" },
    "tile_style": "grass",
    "music": "assets/audio/music_island.ogg",
    "ambience": null
  },
  "hub": { "player_spawn": "PlayerSpawn", "camera_preset": "follow_default", "stage_board_anchor": "MissionBoard" },
  "npcs": [
    { "npc_id": "adventure_island.npc_pip", "name_key": "adventure_island.npc.npc_pip.name",
      "rig": "core.rig.npc_basic", "appearance": { "body_color": "#ff9e6d", "accessory": "core.mesh.acc_scarf" },
      "hub_anchor": "NpcPip", "idle_line_keys": ["adventure_island.npc.npc_pip.idle.1"] }
  ],
  "missions": [
    { "mission_id": "adventure_island.m01", "npc_id": "adventure_island.npc_pip",
      "title_key": "adventure_island.mission.m01.title",
      "intro_keys": ["adventure_island.mission.m01.intro.1", "adventure_island.mission.m01.intro.2"],
      "outro_keys": ["adventure_island.mission.m01.outro.1"],
      "stage_ids": ["adventure_island.s01", "adventure_island.s02"],
      "unlock": null,
      "rewards": { "coins": 20, "xp": 30, "items": [] } }
  ],
  "learning_objectives": [
    { "objective_id": "adventure_island.obj_sequence", "category": "sequencing", "level": 1,
      "title_key": "adventure_island.obj.obj_sequence.title",
      "description_key": "adventure_island.obj.obj_sequence.desc" }
  ],
  "achievements": [],
  "cosmetics": [],
  "rewards": { "world_complete": { "coins": 100, "xp": 150, "items": ["adventure_island.cos_hat_leaf"] } }
}
```

### 8.2 WorldDefinition 필드

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `format` / `schema_version` | | Y | | `"boko.world"` / 1 | |
| `world_id` | string | Y | — | = `module_id` | 같지 않으면 오류 |
| `tagline_key` | LocKey | N | null | 월드맵 한 줄 소개 | |
| `map.order` | int | Y | — | 월드맵 표시 순서(작을수록 앞) | 같은 값이면 `module_id` 사전순 |
| `map.map_anchor` | string | N | null | 월드맵 씬의 섬 자리 이름. 없거나 겹치면 `map.order` 순서로 빈 자리에 자동 배치 | `presets.json` `map_anchor`(§7.12, WF-03 `island_1`~`island_8`) |
| `map.icon` | AssetRef | N | manifest `thumbnail` | 월드맵 아이콘 | 존재 |
| `unlock` | UnlockSpec | Y | — | 월드 잠금 해제(원문 §8) | §8.4. W1은 `requires: []`(처음부터 열림) |
| `completion` | Completion | N | `{ "type": "all_stages" }` | 월드 "완료" 판정(원문 §11.1 완료한 월드) | `type` ∈ {`all_stages`, `stages_count`(+`count`), `all_missions`}. 선택 `cutscene`: `script_id`\|null — 월드 완료 컷신(`hook=cutscene`, §9.5 S-7 — 그 월드 완료 조건을 **처음** 충족한 결과의 보상 화면 뒤 1회, trigger `world_complete`). 선택 `finale`(v0.7.11 — P5): bool, 기본 false — 이 월드 완료가 **이야기의 마지막**(엔딩)이다: 월드 완료 흐름이 컷신 뒤 **끝 화면**을 보인 다음 월드맵으로(흐름 정본 UI_UX_SPEC §2.4 — 출시 세트는 별항구만 true, GAME_DESIGN §7.1). 값은 데이터에만 둔다(Core는 "마지막 월드"를 module_id나 순서로 알지 않는다 — R-8). bool이 아니면 `WORLD_WRONG_TYPE` |
| `theme` | Theme | Y | — | 색·타일 스타일·음악 | §8.2.1 |
| `hub` | HubSpec | Y | — | 탐험 모드 허브(manifest `entry_scene`) 안 마커 이름 | §8.2.2 |
| `npcs` | Array[NpcDefinition] | N | `[]` | NPC(원문 §4.1 C NPC Definitions) | §8.3 |
| `missions` | Array[MissionDefinition] | Y | — | 미션(원문 §4.1 C Mission Definitions) | §8.3 |
| `learning_objectives` | Array[LearningObjective] | Y | — | 학습 목표(원문 §4.1 C Learning Objectives) | 1개 이상 |
| `achievements` | Array[AchievementDefinition] | N | `[]` | 월드 전용 업적(§11.3) | |
| `cosmetics` | Array[CosmeticDefinition] | N | `[]` | 월드 보상 꾸미기(§11.2) | |
| `rewards.world_complete` | Reward | N | Core 기본 | 월드 완료 보상(원문 §4.1 C Rewards) | |

#### 8.2.1 Theme
`palette`(object: `sky_top`,`sky_bottom`,`tile_top`,`tile_side`,`accent`,`fog` — 모두 Color, 필수. 절차적 로우폴리 색 팔레트, D-014. 모듈은 셰이더를 가져오지 않으므로 분위기는 이 팔레트와 Core 머티리얼로만 낸다 — D-033), `tile_style`(string — `presets.json` `tile_style` 값(§7.12), v1 `grass`·`metal`·`forest`·`space`. 표현 계층이 고를 타일 메시 변형), `music`(AssetRef\|null), `ambience`(AssetRef\|null).

#### 8.2.2 HubSpec (모듈 씬 ↔ Core 연결 규약)
모듈 씬에는 스크립트가 없으므로(D-008) Core가 **이름 붙은 마커 노드**를 찾아 동작을 붙인다.

| 필드 | 타입 | 필수 | 설명 | 검증 |
|---|---|---|---|---|
| `player_spawn` | string | Y | `entry_scene` 안 `Marker3D` 노드 이름(플레이어 시작) | 씬에 그 이름의 노드가 있어야 함(씬 참조 유효성, 원문 §7) |
| `camera_preset` | string | N | 탐험 카메라 프리셋(기본 `follow_default`) | `presets.json` `hub_camera`(§7.12) |
| `stage_board_anchor` | string\|null | N | 미션 게시판(스테이지 선택 진입점) 마커 | 있으면 노드 존재 |
| `presentation_hook` | string\|null | N | 허브 연출 Script Hook의 `script_id`(`hook=hub_presentation`). 없으면 데이터만으로 동작 | §9.5 S-7 |
| `intro_cutscene` | string\|null | N | 월드 첫 진입 컷신 `script_id`(`hook=cutscene`) | §9.5 S-7 |
| `state_props` | Array[StateProp] | N | 진행에 따라 보였다 숨는 허브 소품 — 미션 완료 → "끊긴 다리가 이어짐" 같은 허브 변화를 **스크립트 없이 데이터로**(D-030, GAME_DESIGN DM-GD-05). 기본 `[]` | 아래 |
| `props` | Array[HubProp] | N | (v0.7.7 — Queen D-074 Q-P4-3) Core가 마커 자리에 붙이는 **절차 아트·충돌** — 모듈 씬은 스크립트·`groups=`를 쓸 수 없고(D-030) Core 코드는 모듈 이름을 쓸 수 없어서(R-8) 허브 소품을 데이터로 적는다. 기본 `[]`. 선택 필드라 `schema_version` 불변(M-1) | 아래 |
| `collectibles` | Array[HubCollectible] | N | (v0.7.15 — P6 단계 0, U-DM-18 해소 · Queen D-111 Q-PB-6) 허브에서 줍는 바람방울(GAME_DESIGN §4.1.5·§7.9). 기본 `[]`(없음 — 그 월드에는 바람방울이 없다). 선택 필드라 `schema_version` 불변(M-1) | 아래 |
| (NPC 위치) | — | — | 각 NPC의 `hub_anchor` | 노드 존재 |

**StateProp**: `node`(string — 허브 씬 안 노드 이름, 마커 이름 규칙과 같음, 씬에 존재), `visible_when`(UnlockSpec, §8.4 — 충족이면 보임, 아니면 숨김), **`hidden_when`**(v0.7.11 — P5 선택 필드, UnlockSpec\|null: 충족이면 **숨김** — 어지러운 선반이 정리되거나 안개가 걷히는 "사라지는" 허브 변화. Queen D-095 Q-P5-6: 부정 조건이 없는 UnlockSpec을 고치지 않고 따로 둔다). **보임 = (`visible_when`이 없거나 충족) ∧ (`hidden_when`이 없거나 미충족)**. 둘 중 하나는 있어야 한다 — 둘 다 없으면 `WORLD_MISSING_FIELD`(`$.hub.state_props[i].visible_when` — v0.7.10까지의 "`visible_when` 필수"와 같은 코드·자리), `hidden_when`이 있으면 `visible_when`은 생략할 수 있다. 조건 꼴 검사·대상 참조 검사는 `visible_when`과 같다(MODULE_SYSTEM §3.4 — 새 코드 없음: 꼴 = WORLD 공통 코드, 이 모듈 대상 = `REF_UNKNOWN_ID`, 다른 모듈 대상 = `REF_UNLOCK_TARGET_MISSING`). 선택 필드라 `schema_version` 불변(M-1). WorldHubController가 허브 진입·복귀 때 평가해 `visible`만 바꾼다(충돌·물리 노드는 함께 켜고 끈다). 진행 변화 연출(파티클·소리)은 `hub_presentation` 훅이 맡을 수 있다.

**HubProp**(v0.7.7 — Q-P4-3): `marker`(string — 허브 씬 안 마커(`Marker3D`) 이름, 마커 이름 규칙, 씬에 존재), `asset`(Core 자산 키 — `core.mesh.*`·`core.visual.*` 등 §1.6 asset_keys에 있는 절차 메시 키, 그리고 늘 도는 효과 `core.fx.*`(충돌 없음 — v0.7.9)), `variant`(string\|null — 그 자산의 변형·크기 인수. 꼴 = `null` \| `"<모양>"` \| `"<모양>/<크기>"`(모양 = 0~999 정수, 크기 = 양수 m — 길이·높이·반지름), 크기를 받는 키와 뜻·범위는 Core 생성기 표가 정한다 — v0.7.9, Queen D-077 CR-W2), `collide`(bool, 기본 false — Core가 충돌 모양을 함께 붙인다). Core 배치기(presentation)가 마커마다 절차 메시·MultiMesh·충돌·품질 그룹을 붙인다. 섬 바닥처럼 유일한 지형도 우선 Core 자산 키(크기 인수 = `variant`)로, 안 되면 개발 도구로 구운 `.tres` 메시를 모듈 `assets/`에 둔다(Queen D-074 Q-P4-3). 원소 규칙 검사는 모듈 검증(G5·G7 — P4)이다.

**HubCollectible**(v0.7.15 — P6 단계 0, U-DM-18 해소 · Queen D-111 Q-PB-6·Q-PB-19):

| 필드 | 타입 | 필수 | 기본값 | 설명 · 검증 |
|---|---|---|---|---|
| `collectible_id` | NsId | Y | — | 이 모듈의 id(`<module_id>.<local_id>` — 접두가 자기 `module_id`가 아니면 `ID_FOREIGN_NAMESPACE`). 모듈 안 NsId 유일(종류 무관 — `ID_DUPLICATE`). 저장 `progress.worlds[id].hub_collectibles`에 이 값이 들어간다 |
| `marker` | string | Y | — | **허브 씬(`entry_scene`) 루트에서 본 노드 경로**. 마디 = 마커 이름 규칙 `^[A-Z][A-Za-z0-9]*$`, 마디 사이 `/`, 1~4마디. 앞 `/`·`..`·`.`·`%` 금지. 예: 루트 바로 아래 `Bell01` · 묶음 노드 아래 `WindBellSpots/B1` — 둘 다 같은 규칙의 경로다. 노드는 `Node3D` 계열(줍는 자리 = 그 노드의 전역 위치). 한 월드 안에서 같은 `marker`를 두 원소가 쓰면 `ID_DUPLICATE` |
| `coins` | int | Y | — | 처음 주울 때 지갑에 더하는 코인(0~100). GAME_DESIGN §7.4 값 = 5 |
| `visible_when` | UnlockSpec\|null | N | null | 충족일 때만 보이고 주울 수 있다(예: 안개가 걷힌 구역 · 다리가 이어져야 가는 섬). null = 늘 보임. 꼴·대상 검사는 StateProp `visible_when`과 같다(이 모듈 대상 = `REF_UNKNOWN_ID`, 다른 모듈 대상 = `REF_UNLOCK_TARGET_MISSING`) |

- **개수**: 배열 0~16개(넘으면 `WORLD_BAD_VALUE`). 월드마다 8개는 콘텐츠 규칙(GAME_DESIGN §7.9)이지 검증 규칙이 아니다.
- **보상**: 한 개를 처음 주우면 `coins`. 그 월드 `collectibles`를 **모두** 주우면(개수는 그 월드 배열 길이) Core 값 `rewards.json` `hub_collectibles_complete.coins`(GAME_DESIGN §7.4 값 30)를 **월드마다 한 번** 더한다. 꾸미기는 주지 않는다(Q-PB-19). **한 번의 근거(v0.7.17 — Queen D-119 BUG-0081, Core 0.3.1)**: 지급 표시 = 선택 필드 `progress.worlds.<id>.hub_collectibles_bonus`(§12.3) — 목록 길이만으로 다시 판정하지 않는다. 모듈이 판을 올려 방울을 **더해도** 다시 주지 않고, 방울을 **빼서** 줍지 못하게 된 것 때문에 영영 못 받는 일도 없다. 표시가 없는 옛 저장(0.3.0)에서 이미 다 모았으면 불러올 때 한 번 보충 지급한다. 바람방울 전체 수는 업적 조건 `hub_collectibles_total`(§11.3)이 센다 — `core.ach_bells_all` = 32.
- **처리 길**: 줍기·저장·통계·업적 평가 = `ProgressionService.pick_collectible`(ARCHITECTURE §5.14.10 PS-5·PS-6) — 화면·허브 컨트롤러는 저장을 직접 고치지 않는다. 읽기 전용 저장(§12.5 M-5)이면 줍지 않는다(바람방울이 그 자리에 남는다). 쓰기가 실패하면 그 줍기에서 바꾼 것을 모두 되돌린다(`save_write_failed` — v0.7.16). **줍기 판정 때(v0.7.17 — Queen D-116, P6-EX N-EX-01)**: 플레이어 입력이 켜진 동안만 판정한다(대화 · 컷신 · 떨어짐 복귀 중 아님). 거절된 줍기(읽기 전용 등)는 그 자리를 벗어났다 다시 들어올 때까지 다시 묻지 않는다 — 매 프레임 시도 · 로그가 쌓이지 않게.
- **줍는 거리**(v0.7.16 — Queen D-114 Q-C-2, P6-EX): 보코와 마커 노드 전역 위치의 **수평 거리 ≤ 0.8 m**이고 **높이 차 0.3~1.8 m**(마커가 보코 발보다 그만큼 위)일 때 줍는다. 마커 높이는 땅 위 약 1.3 m가 기준(GAME_DESIGN §4.1.5 · §7.9 — 콘텐츠 규칙, 검증 규칙 아님) — 그래서 점프 없이 걸어 지나가도 주워지고, 아래층·위층의 다른 방울은 주워지지 않는다.
- **마커가 없거나 Node3D가 아님**(런타임, v0.7.16 — P6-EX N-EX-02): 그 방울만 빼고 월드는 연다 — 문제 기록 `REF_MARKER_MISSING` / `REF_MARKER_WRONG_TYPE`(MODULE_SYSTEM 코드 표). 분모(전부 모음 보너스·HUD 「방울 n/m」)는 빠진 것까지 **정의된 수**다(Queen D-115 Q-EX-4).
- **옛 Core와의 관계**: Core 0.2.x는 이 필드를 모른다 → `WORLD_UNKNOWN_FIELD` 경고 후 무시(R-5 — 바람방울이 조용히 안 보인다). 그래서 이 필드를 쓰는 모듈은 `minimum_core_version` = **0.3.0**(MODULE_SYSTEM §10.3 "Phase 6" 줄).

**고정 마커 이름**(v0.7.7 — Q-P4-3, 필드 없음): 낙하 복귀 지점 = 마커 `RecoveryPoints` 아래의 `Marker3D`들(없으면 생성 지점 `player_spawn`), 섬 밖 높이 = 마커 `FallLimit`의 높이(없으면 생성 지점보다 4 m 아래 — ARCHITECTURE §5.15 낙하 복귀). **바람길 정거장**(v0.7.10 — Queen D-084 CR-H5 · P4-H N-H09, 필드 없음): 다음 섬으로 가는 정거장 = 고정 마커 `WindRoadGate`(없으면 정거장 없음 — 컷신 카메라·허브 연출이 가리킬 자리). **NPC 자리**: 모듈 허브의 NPC는 world.json `npcs[].hub_anchor`가 **우선**한다 — 마커에 단 메타(시험 허브의 `NpcAnchors/*` 리그·겉모습 메타, ARCHITECTURE §7.2)는 world.json NPC가 없는 시험 허브의 대체로만 쓴다.

마커 노드는 씬 어디에 있어도 되며 이름이 씬 안에서 유일해야 한다. 이름 규칙: `^[A-Z][A-Za-z0-9]*$`. 예외(v0.7.15): `hub.collectibles[].marker`는 이름이 아니라 **루트에서 본 경로**다(위 HubCollectible — 마디마다 같은 이름 규칙, 경로가 다르면 같은 이름 `B1`이 두 묶음에 있어도 된다).

### 8.3 NpcDefinition · MissionDefinition

**NpcDefinition**

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 |
|---|---|---|---|---|---|
| `npc_id` | NsId | Y | — | NPC ID | 유일 |
| `name_key` | LocKey | Y | — | 이름 | |
| `rig` | Core 자산 키 | Y | — | NPC 모델 리그(`core.rig.*`) | asset_keys |
| `appearance` | object | N | `{}` | 색·액세서리(`body_color`: Color, `accessory`: Core 자산 키\|null) | |
| `hub_anchor` | string | Y | — | 허브 씬 마커 이름 | 씬에 존재 |
| `idle_line_keys` | Array[LocKey] | N | `[]` | 미션이 없을 때 말 | |
| `dialogue_hook` | string\|null | N | null | NPC 대화 연출 Script Hook `script_id`(`hook=npc_dialogue`). 없으면 기본 말풍선 순서대로 | §9.5 S-7 |

**MissionDefinition** — 미션 = 스테이지(들)를 이야기로 감싼 과제(원문 §2.2 진행 방식 2·6)

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 |
|---|---|---|---|---|---|
| `mission_id` | NsId | Y | — | 미션 ID | 유일 |
| `npc_id` | NsId | Y | — | 미션을 주는 NPC | `npcs` 안 |
| `title_key` | LocKey | Y | — | 미션 제목 | |
| `intro_keys` | Array[LocKey] | Y | — | 수락 전 대사(순서대로 말풍선) | 1개 이상 |
| `outro_keys` | Array[LocKey] | N | `[]` | 완료 후 대사 | |
| `stage_ids` | Array[NsId] | Y | — | 이 미션의 스테이지(순서대로) | 1개 이상, 모두 manifest `stage_list` 안, 한 스테이지는 미션 하나에만 속함 |
| `unlock` | UnlockSpec\|null | N | null(= 첫 스테이지가 열리면 열림) | 미션 잠금 해제 | |
| `rewards` | Reward\|null | N | null | 미션 완료 보너스 | |
| `intro_cutscene` / `outro_cutscene` | string\|null | N | null | 미션 시작·완료 컷신 `script_id`(`hook=cutscene`). 컷신은 언제나 건너뛸 수 있다 | §9.5 S-7 |

미션 상태 기계(저장 §12): `locked` → `available`(조건 충족) → `accepted`(NPC 대사 후 수락) → `completed`(모든 `stage_ids` 성공). 완료한 미션도 다시 할 수 있다(스테이지 재도전). **v0.7.10(Queen D-086 RA-08)**: 스테이지 완료가 이 기계를 건너뛰지 않는다 — **`locked` 미션은 그 미션의 스테이지를 깨도 진행하지 않는다**(기록 없음 — 스테이지 진행·보상은 그대로). `available` 미션의 스테이지를 수락 없이(스테이지 선택으로) 깨면 `accepted`(`accepted_at` = 그때)로 올리고 진행을 잇는다(P4-A N-A13). 미션 완료 보상(§11.1 규칙 5)은 "`stage_ids`를 모두 처음 완료"일 때 1회(수락 여부와 무관). 구현 = MissionService(P4-FH 단계 6 고침 — ARCHITECTURE §5.14.10)

### 8.4 UnlockSpec · UnlockCondition (월드·스테이지·미션·꾸미기 공용)

**UnlockSpec**: `mode`: Enum{`all`,`any`}, `requires`: Array[UnlockCondition] (비면 항상 열림).

| `type` | 파라미터 | 충족 |
|---|---|---|
| `always` | — | 항상 |
| `stage_completed` | `stage_id` | 해당 스테이지 성공 1회 이상 |
| `stage_stars_at_least` | `stage_id`, `stars` | 최고 별 ≥ stars |
| `mission_completed` | `mission_id` | 미션 완료 |
| `world_completed` | `world_id` | 월드 완료(§8.2 completion) |
| `world_stars_at_least` | `world_id`, `stars` | 그 월드 최고 별 합 ≥ stars |
| `stages_completed_in_world` | `world_id`, `count` | 그 월드에서 성공한 스테이지 수 ≥ count |
| `stars_total_at_least` | `stars` | 전체 별 합 ≥ stars |
| `xp_at_least` | `xp` | 누적 XP ≥ xp |

다른 모듈의 ID를 가리키는 조건(예: W2가 `world_completed: adventure_island`)은 그 모듈을 manifest `dependencies`에 **선언할 필요는 없다**(진행 조건일 뿐 코드·자산 의존이 아님). 대상 모듈이 없거나 격리되면 그 조건은 **충족된 것으로 본다**(모듈 하나가 빠져도 다른 월드가 영영 잠기지 않게 — 원문 §7 격리). U-DM-09 해소(MODULE_SYSTEM §5.5, GAME_DESIGN 동의) — 세부:
- "충족 간주"는 대상 모듈이 **부팅에서 등록되지 않았을 때만**(없음·`quarantined`·`disabled_dependency`). 런타임 `unavailable`(그 실행에서 진입만 실패)은 없음이 아니다 — 평소대로 계산한다.
- **저장에 그 대상의 기록이 있으면** 간주하지 않고 기록으로 판정한다(이미 W1을 깬 아이는 W1 모듈이 잠시 빠져도 같은 결과).
- 자기 모듈 안 대상은 반드시 있어야 한다(없으면 검증 오류 `REF_UNKNOWN_ID`) — 간주 규칙은 다른 모듈에만.
- 평가 결과(`UnlockStatus`)는 `unlocked`, 남은 조건 `unmet`, 간주한 조건 `assumed`를 담는다(MODULE_SYSTEM §5.5). 남은 조건 문장 키 = `core.unlock.<type>`(§3.2).

### 8.5 LearningObjective · 학습 분류(`boko.learning`)

**LearningObjective**: `objective_id`(NsId), `category`(학습 분류), `level`(int 1~5), `title_key`, `description_key`(LocKey).

**학습 분류**(Core 고정, `core/data/learning/categories.json`): `sequencing`(순차), `loops`(반복), `conditionals`(조건), `functions`(함수), `variables`(변수), `problem_solving`(문제 해결, L5). manifest `learning_categories`, 블록 `concepts`, 스테이지 `learning.concepts`가 이 값을 쓴다.

---

## 9. Manifest (`boko.manifest`, 원문 §7)

### 9.1 예시

```json
{
  "format": "boko.manifest",
  "schema_version": 1,
  "module_id": "adventure_island",
  "module_version": "1.0.0",
  "minimum_core_version": "0.1.0",
  "display_name": "adventure_island.world.name",
  "description": "adventure_island.world.description",
  "thumbnail": "assets/ui/thumbnail.png",
  "entry_scene": "scenes/hub.tscn",
  "stage_list": ["adventure_island.s01", "adventure_island.s02", "adventure_island.s03"],
  "dependencies": [],
  "learning_categories": ["sequencing"],
  "supported_locales": ["ko", "en"],
  "content_kind": "world",
  "world_file": "world.json",
  "trust_level": "builtin",
  "scripts": [
    { "script_id": "hub_birds", "hook": "hub_presentation", "path": "scripts/hub_birds.gd" },
    { "script_id": "intro_cutscene", "hook": "cutscene", "path": "scripts/intro_cutscene.gd" }
  ],
  "authors": ["BoKo Team"],
  "license": "proprietary"
}
```

### 9.2 필드 (원문 §7의 11개 + 추가)

| 필드 | 원문 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙(원문 §7 검증 항목) |
|---|---|---|---|---|---|---|
| `format` | 추가 | string | Y | — | `"boko.manifest"` | Manifest 유효성 |
| `schema_version` | 추가 | int | Y | — | manifest 형식 버전 | Core 지원 범위 |
| `module_id` | ✔ | string | Y | — | 모듈 ID | §2.1, 디렉터리 이름과 같음, 전체 유일(Stage ID 중복 여부와 함께 검사) |
| `module_version` | ✔ | SemVer | Y | — | 모듈 버전 | semver |
| `minimum_core_version` | ✔ | SemVer | Y | — | 필요한 최소 Core 버전 | Core 버전 호환성(§9.3) |
| `display_name` | ✔ | LocKey | Y | — | 월드 이름 | `supported_locales` 전부에 키 존재 |
| `description` | ✔ | LocKey | Y | — | 월드 설명 | 〃 |
| `thumbnail` | ✔ | AssetRef | Y | — | 월드 선택 화면 그림(권장 512×288 PNG) | 필수 리소스 존재 |
| `entry_scene` | ✔ | AssetRef(.tscn/.scn) | Y | — | 탐험 모드 허브 씬. **(예약, DMP-14)** 향후 external 데이터 허브용 `hub_layout`(Core 공용 허브 템플릿 + 배치 데이터)이 manifest `schema_version` 2에서 `entry_scene` 대신 올 수 있다 — v1은 `entry_scene` 필수 그대로(MODULE_SYSTEM §13.2.1 XP-3) | 씬 참조 유효성 + **스크립트 없음**(§9.4) |
| `stage_list` | ✔ | Array[NsId] | Y | — | 스테이지 목록(진행 순서) | 1~64개, 중복 없음, 각 `stages/<local_id>.json` 존재·`stage_id` 일치 |
| `dependencies` | ✔ | Array[Dependency] | Y | `[]` | 다른 모듈 의존 | 의존성 호환성(§9.3) |
| `learning_categories` | ✔ | Array[학습 분류] | Y | — | 이 월드가 다루는 개념 | §8.5 값, 1개 이상 |
| `supported_locales` | ✔ | Array[locale] | Y | — | 지원 로케일 | 각 `locales/<locale>.json` 존재. **`ko`·`en` 필수(신뢰 수준 무관 — PRD REQ-MOD-035)** |
| `content_kind` | 추가 | Enum{`world`} | N | `world` | 모듈 종류(향후 `asset_pack` 등 확장 자리) | v1은 `world`만 |
| `world_file` | 추가 | AssetRef(.json) | N | `world.json` | 월드 정의 파일 | 존재 · **모듈 루트의 파일 이름만**(`/` 없음, `manifest.json` 아님 — 위반 `MANIFEST_BAD_VALUE`, v0.7.3 Phase 1 수정 라운드 검토 A-11. MODULE_SYSTEM §2.1 최상위 허용 항목 "`world_file`이 가리키는 루트의 `.json`"과 같게) |
| `trust_level` | 추가 | Enum{`builtin`,`external`} | N | 출처 기본 | **선언값**. 실제 신뢰 수준은 로더가 출처로 정한다(`res://modules` = builtin, `user://modules` = external, D-008). 선언이 출처보다 높으면(external 출처가 builtin 선언) 오류 | 신뢰 상승 금지 |
| `scripts` | 추가(원문 §4.1-C **Optional Scripts**) | Array[ScriptDecl] | N | `[]` | 선택 스크립트 선언(D-008 개정). 선언된 스크립트만, 조건을 모두 통과할 때만 Core가 훅으로 부른다(§9.5) | §9.5 규칙 S-1~S-9 |
| `authors` | 추가 | Array[string] | N | `[]` | 제작자(표시용 아님, 개인정보 넣지 않음) | |
| `license` | 추가 | string | N | null | 자산 라이선스 식별자 | |

**Dependency**: `module_id`(string, 필수), `min_version`(SemVer, 필수), `max_version_exclusive`(SemVer\|null), `optional`(bool, 기본 false — true면 없을 때 경고만).

### 9.3 호환성 판정 (D-022)

| 판정 | 규칙 |
|---|---|
| Core 호환 | `C` = 현재 Core 버전, `M` = `minimum_core_version`. **0.x 동안**: `C ≥ M`. **1.0.0부터**: `C ≥ M` ∧ `C.major == M.major`. 그리고 manifest·world·stage의 `schema_version`이 Core 지원 범위 안 |
| 의존 모듈 호환 | 의존 대상 모듈이 로드 성공 상태이고 `min_version ≤ 대상.module_version < max_version_exclusive`(없으면 상한 없음) |
| 순환 의존 | 모두 격리(`dep_cycle`) |
| 의존 실패 전파 | 필수 의존이 격리되면 의존하는 모듈도 `disabled_dependency` |
| 비교 | semver 숫자 비교(major → minor → patch) |

### 9.4 모듈 디렉터리 규약 (원문 §7 예시 + D-012 `locales/`)

```text
modules/<module_id>/
├── manifest.json
├── world.json
├── stages/<local_id>.json      # stage_list와 1:1
├── scenes/                     # 허브 씬(entry_scene), 스테이지 배경 씬 — 씬에 스크립트를 붙이지 않는다
├── assets/                     # 메시·텍스처·오디오·썸네일
├── locales/<locale>.json       # boko.locale
└── scripts/                    # (선택, builtin만) Optional Scripts — manifest `scripts`에 선언한 Script Hook 구현만 (§9.5)
```
**모듈 파일 허용·금지 목록의 정본은 MODULE_SYSTEM §2.1**(D-033 — 여기서 다시 적지 않는다: 디렉터리별 허용 확장자, 어디에 있든 오류인 확장자, 파일 이름 규칙 `^[a-z0-9_][a-z0-9_.-]*$`, 대소문자 충돌 금지). 이 문서가 고정하는 원칙:
- 모듈에 들어갈 수 있는 것 = **데이터(JSON)·이미지·모델·오디오·스크립트도 실행 가능한 데이터도 없는 씬·리소스, 그리고 선언된 Optional Script(§9.5)**뿐이다.
- **씬 파일**(`.tscn`/`.scn`)과 리소스(`.tres`/`.res`)는 trust와 관계없이 `Script`/`GDScript` 리소스를 참조할 수 없다(D-030 "씬은 데이터"). **v0.5(D-030 개정, Queen QD-14)**: 스크립트가 없어도 실행되는 데이터 — AnimationPlayer method(call) 트랙, AnimationTree `advance_expression` 등 Expression 속성, `[connection]` 신호 연결, 씬 루트 밖 `NodePath`(`/root/…`·루트 위 `..`) — 와 허용 목록 밖 노드·리소스 타입도 담을 수 없다. 허용 노드·리소스·트랙·속성 목록의 정본은 MODULE_SYSTEM §3.6.2a(데이터: `module_script_rules.json`의 선택 키 `scene_rules` — §1.1, 버전 불변). 동작은 Core가 마커(§8.2.2)에 붙이거나, 선언된 Script Hook(§9.5)이 파사드를 통해 요청한다. 씬의 외부 의존은 자기 모듈 안 경로이거나 `asset_keys.json`의 `module_scene_dependency: true` 경로(§1.6)뿐이다. **v0.6(AR3-101)**: 여기서 "의존"은 `ext_resource`의 **uid를 먼저 푼 실제 파일**이다 — Godot는 uid가 풀리면 `path`를 무시하므로(MODULE_SYSTEM E-14) `uid`와 `path`가 다른 파일을 가리키거나 uid를 풀 수 없으면 오류(`SECURITY_SCENE_UID_MISMATCH`, MODULE_SYSTEM §3.6.2 ①). 인스턴스된 하위 씬·가져온 `.glb`의 내용도 같은 규칙을 받는다(재귀, §3.6.2 ④·⑤).
- `.gd` 파일은 **builtin 모듈의 `scripts/` 안에서, manifest `scripts`에 선언된 것만** 허용.
- 모듈은 **셰이더·폰트·네이티브 코드를 가져오지 않는다**(D-033): 재질·셰이더는 Core 머티리얼(`core.mat.*`)과 `world.theme` 팔레트로, 폰트는 Core 폰트(D-013)로만. 이유: 셰이더는 GPU에서 도는 코드이고(원문 §7 "데이터와 실행 코드 구분"), 저사양 성능·보안·일관성을 Core가 한곳에서 보증한다. 모듈 셰이더는 v1에서 열지 않는다(MODULE_SYSTEM U-MS-03).
- 모듈은 다른 모듈의 파일을 경로로 참조할 수 없다(AssetRef 규칙). Core 자산은 키로만.

### 9.5 ScriptDecl — Optional Scripts (원문 §4.1-C, D-008 개정)

원문의 "Optional Scripts"는 유지하되 **"무조건 실행하지 않는다"**(원문 §7 보안 원칙). 퍼즐 판정 규칙(타일·오브젝트 동작, 목표·별점·보상)은 스크립트로 바꿀 수 없다 — 그것은 MechanicRegistry와 도메인 코드만 정한다. 스크립트는 **연출**(허브 분위기·컷신·NPC 대화 연출)만 맡는다.

| 필드 | 타입 | 필수 | 설명 | 검증 |
|---|---|---|---|---|
| `script_id` | string `^[a-z0-9][a-z0-9_]{0,31}$` | Y | 모듈 안 스크립트 이름(world.json이 이 이름으로 참조) | 모듈 안 유일 |
| `hook` | Enum{`hub_presentation`,`cutscene`,`npc_dialogue`} | Y | Core가 정의한 **허용 확장 지점(Script Hook)** 종류 — 추상 클래스 대응은 ARCHITECTURE §5.12 | Core 훅 목록에 있음 |
| `path` | AssetRef(`.gd`) | Y | 스크립트 경로 | `scripts/` 아래, 모듈 안(경로 탈출 금지) |

**실행 조건과 검사 (S-1 ~ S-9)** — 부팅·CI 단계에서 어기면 그 모듈은 격리(오류). **런타임 실패(훅 첫 생성 때의 S-5·S-6 실패, S-9)는 격리가 아니라 그 훅만 끄고 기본 연출로 대체**(이미 등록된 월드를 실행 도중 없애면 아이가 더 혼란스럽다 — MODULE_SYSTEM §3.6.1).

> **`load()` = 코드 실행**(BRIEF §8 B2 실측, MODULE_SYSTEM E-1~E-3): 스크립트·스크립트를 가질 수 있는 씬은 `load()`만 해도 `_static_init` 등 코드가 돈다(인스턴스화 전). **그리고 스크립트가 없는 씬도 인스턴스화되면 method 트랙·Expression으로 코드를 부른다**(R3 실측, MODULE_SYSTEM E-12) — 그래서 씬은 S-1~S-9와 별개로 §9.4의 "실행 가능한 데이터 금지" 규칙을 인스턴스화 전에 통과해야 한다(MODULE_SYSTEM §3.6.2). 그래서 **부팅은 모듈 스크립트를 로드하지 않는다** — S-1~S-4·S-7은 파일 목록·소스 **텍스트**로만 보고, 로드가 필요한 S-5·S-6은 CI(FULL 프로필)와 훅 첫 생성 시(`ModuleScriptLoader`)에만 본다. external은 끝까지 로드하지 않는다. 정적 검사는 `static`·`_static_init`을 금지해 로드 부작용을 0으로 만든다(S-4).

| # | 조건 | 부팅(BOOT) | CI·CLI(FULL) | 런타임(훅 첫 생성·호출) | 코드(MODULE_SYSTEM §3.4.9·§3.4.11) |
|---|---|---|---|---|---|
| S-1 | 모듈의 실제 신뢰 수준(출처로 결정)이 `builtin`. **external이면 `scripts`가 비어 있어야 하고 `.gd`가 하나도 없어야 한다** — 있으면 오류이며 그 파일은 `load()`조차 하지 않는다(D-008) | 파일 목록 | 같음 | 로더가 `trust != builtin`이면 `load()` 안 함 | `SECURITY_SCRIPT_IN_EXTERNAL` |
| S-2 | manifest `scripts`에 선언됨. 선언 안 된 `.gd`가 모듈에 있으면 오류 | ✔ | ✔ | 로더는 등록된 선언만 받음 | `SECURITY_UNDECLARED_SCRIPT` |
| S-3 | `path`가 모듈의 `scripts/` 디렉터리 안 | ✔ | ✔ | 경로 접두 재확인 | `SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR`, `SECURITY_PATH_ESCAPE` |
| S-4 | 정적 소스 검사: `module_script_rules.json`(§1.1)의 허용 식별자 목록 밖(파일·OS·엔진 싱글톤·씬 트리·`load`/`preload`·리플렉션·`while`·`await`·`static` 등 — ARCHITECTURE §5.12.3, MODULE_SYSTEM §6.4 H-3)을 쓰지 않음 | 원본 텍스트를 읽을 수 있을 때(디버그·원본 트리; D-034와 같은 표) | ✔ 항상 + 계층 검사 | — | `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER` |
| S-5 | 스크립트가 `hook`에 대응하는 Core 추상 클래스를 **상속**(`get_base_script()` 사슬에 `module_script_rules.json` `hook_bases`의 경로가 있음) | ✘ 로드 안 함 | ✔ S-1~S-4 통과 뒤 로드 | 같은 검사, 실패 = 그 훅만 끔 | `SECURITY_SCRIPT_BAD_BASE` / `HOOK_LOAD_FAILED` |
| S-6 | `is_abstract() == false` 이고 훅의 모든 추상 메서드를 구현(구현 누락은 파싱 오류 — ARCHITECTURE G-2), `can_instantiate() == true`(A1 실측: 추상 클래스도 `new()`가 되고 깨진 스크립트 `load()`도 non-null이므로 반드시 검사) | ✘ | ✔ | 같은 검사, 실패 = 그 훅만 끔 | `SECURITY_SCRIPT_ABSTRACT`, `SECURITY_SCRIPT_PARSE_ERROR` / `HOOK_LOAD_FAILED` |
| S-7 | world.json의 참조(`hub.presentation_hook`, `hub.intro_cutscene`, `completion.cutscene`, `missions[].intro_cutscene`/`outro_cutscene`, `npcs[].dialogue_hook`)가 선언된 `script_id`이고 `hook` 종류가 맞음 | ✔ | ✔ | — | `REF_UNKNOWN_SCRIPT_ID`, `REF_SCRIPT_HOOK_MISMATCH` |
| S-8 | Core는 훅 메서드만 부르고, 인수로 **제한된 파사드 객체**만 넘긴다(ARCHITECTURE §5.12.2). 퍼즐 모드에서는 어떤 훅도 부르지 않는다 | 설계 규칙 | 계층 검사(`module_scripts` → `module_hooks`만) | HookHost API가 파사드 타입만 받음 | — |
| S-9 | 훅이 런타임 오류를 내거나(Logger 오류 수 증가), 한 호출이 500 ms를 넘거나, 컷신이 제한 시간(기본 60 s) 안에 `finish()`하지 않으면 그 훅을 그 세션 동안 끄고 기본 연출로 진행(진행이 막히지 않음) + 보고 | — | — | ✔ | `HOOK_RUNTIME_ERROR`, `HOOK_TIMEOUT` |

> **한계(정직하게)**: GDScript에는 샌드박스가 없다. 정적 검사(S-4)는 실수를 막지만 의도적인 우회(예: 문자열로 만든 메서드 이름 호출)를 완전히 막지 못한다. 그래서 builtin 스크립트의 안전은 **출처(게임과 함께 배포)와 코드 리뷰**로 보장한다(ADR-0006). 이 때문에 external 모듈의 스크립트는 v1뿐 아니라 샌드박스가 생기기 전까지 실행하지 않는다.

---

## 10. 런타임 메시지 형식 (메모리 객체 — 로그·테스트·디버거를 위해 `to_dict()` 형식을 고정)

여기의 형식은 파일로 배포되지 않는다. 도메인 클래스(RefCounted)의 필드이며, `to_dict()` 결과가 아래 표와 같아야 한다(테스트·실행 기록·버그 리포트에서 비교). 클래스 대응은 §14.

**비교 규칙(결정성 검사용 — MODULE_SYSTEM §3.7·CODING_ENGINE DET 요청)**: `to_dict()`는 정수 필드를 GDScript `int`로, Cell을 `[x, z]` int 배열로, 열거 값을 소문자 `String`으로 담고, **값이 null인 선택 필드는 넣지 않는다**. 두 실행 결과의 같음 = `to_dict()` 열을 키 정렬 JSON 문자열(`JSON.stringify(d, "", true)`)로 바꾼 값이 같음.

### 10.1 Command — 인터프리터가 내보내는 단위 동작 요청

```json
{ "seq": 12, "command": "move", "args": { "direction": "forward" },
  "node_id": "n5", "unit_index": 1, "unit_count": 3, "call_stack": ["main", "f1"], "generation": 4 }
```

| 필드 | 타입 | 설명 |
|---|---|---|
| `seq` | int | 실행 세션 안 명령 순번(1부터) |
| `command` | Enum{`move`,`turn`,`jump`,`interact`,`wait`} | 단위 동작(BRIEF 용어집 Command) |
| `args` | object | `move`: `{direction: forward\|backward}` / `turn`: `{turn: left\|right}` / 그 밖: `{}` |
| `node_id` | string | 이 명령을 만든 블록(강조·실패 위치) |
| `unit_index` / `unit_count` | int | `move_forward(3)`의 몇 번째 단위인가(1/3, 2/3, 3/3) |
| `call_stack` | Array[string] | `"main"` 또는 `function_id` 목록(바깥→안) |
| `generation` | int | 실행 세대 번호(ARCHITECTURE §6.4 — 늦게 도착한 결과 버리기) |

### 10.2 SenseResult — 감지 결과 (디버거가 "왜 참/거짓이었나"를 설명)

| 필드 | 타입 | 설명 |
|---|---|---|
| `sensor` | Enum{`blocked`,`item`,`goal`} | |
| `value` | bool | 결과 |
| `checked_cell` | Cell\|null | 검사한 칸(앞 칸 / 선 칸) |
| `reason` | string | `blocked`: `edge`·`wall`·`obstacle`·`npc`·`door_closed`·`void`·`water`·(메커닉 데이터가 `sense_blocked`를 켠 타일의 ID)·`height`·`clear` / `item`: `item_here`·`no_item` / `goal`: `on_goal`·`goals_met`·`not_goal`. 판정 순서는 CODING_ENGINE §8.3 |
| `entity_id` | string\|null | 원인 엔티티(접힌 다리·다음 걸음 때 없을 구름 발판이면 그 엔티티 — 디버거가 "앞으로 가면 구름이 없어서 '예'"로 설명) |
| `tick` | int | 이 감지가 **기준으로 삼은 틱**(D-031, §6.3 TP-5): `blocked` = 현재 `tick + 1`(다음 이동이 판정될 틱), `item`·`goal` = 현재 `tick` |

### 10.3 SimulationEvent — 명령을 보드에 적용한 결과

공통 필드:

| 필드 | 타입 | 설명 |
|---|---|---|
| `seq` | int | 세션 안 이벤트 순번 |
| `type` | string | 아래 종류 |
| `command_seq` | int\|null | 원인 명령(`Command.seq`). 연쇄 효과도 원 명령을 가리킴 |
| `node_id` | string\|null | 원인 블록 |
| `actor_id` | string | `boko` |

종류별 필드:

| `type` | 필드 | 표현 계층(애니메이션 상태, ARCHITECTURE §9) |
|---|---|---|
| `actor_moved` | `from`: Cell, `to`: Cell, `from_h`, `to_h`: int, `facing`: Dir, `direction`: forward\|backward | walk |
| `actor_turned` | `from_facing`, `to_facing`: Dir, `turn`: left\|right | turn |
| `actor_jumped` | `from`, `to`: Cell, `from_h`, `to_h`: int, `facing`: Dir | jump |
| `actor_blocked` | `at`: Cell(막힌 앞 칸), `reason`: SenseResult.reason 값(`wall`·`obstacle`·`npc`·`door_closed`·`height`), `entity_id`: string\|null, `by_command`: move\|jump | 부딪힘(walk 일부 + `{bump: true}`, 꾸짖지 않는 표정) |
| `actor_fell` | `into`: Cell, `hazard`: fall\|water, `by_command`: Enum{`move`,`jump`,`convey`,`vanish`} — 걷다가 / 뛰다가 / 컨베이어에 실려 가다가 / 서 있던 구름 발판이 사라져서(§6.3 TP-3) | fail(`{kind: fall\|water}`) |
| `actor_waited` | `ticks`: int(1) | idle 1박자 |
| `actor_conveyed` | `from`, `to`: Cell, `entity_id` | 미끄러짐(트윈, 리그는 idle) |
| `out_of_fuel` | `cell`: Cell(움직이려던 자리), `needed`, `have`: int | fail(`{kind: fuel}`) + HUD 연료 깜빡 |
| `item_collected` | `entity_id`, `entity_type`, `cell`, `inventory`: object(수집 후 인벤토리) | interact(코인은 자동 — 짧은 반짝) |
| `item_used` | `item`: string(v1은 `key`), `inventory`: object(사용 후) | interact |
| `item_delivered` | `item`, `to_entity_id`, `inventory` | interact |
| `entity_state_changed` | `entity_id`, `entity_type`, `from_state`, `to_state`, `cause`: Enum{`interact`,`link`,`enter`,`tick`} — `tick` = `cycle` 메커닉(구름 발판 `solid`↔`gone`)이 틱이 넘어가며 바뀜(§6.3 TP-3) | 오브젝트 애니메이션(구름 0.25 s 부풂/흩어짐 — UI_UX_SPEC §6.15) |
| `interacted_nothing` | `cell_checked`: Cell, `entity_id`: string\|null(첫 후보), `reason`: Enum{`nothing_here`,`already_on`,`already_open`,`not_usable`,`needs_key`,`needs_switch`} | interact(빈손·"갸웃") |
| `npc_spoke` | `entity_id`, `line_key`: LocKey | interact |
| `resource_changed` | `resource`: fuel, `from`, `to`, `delta`: int | (HUD) |
| `goal_progress` | `goal_index`: int, `goal_type`, `satisfied`: bool, `current`, `required`: int | (HUD) |

- 이벤트 종류는 위 **16개**가 전부다(`SimulationEventTypes.ALL`). 명령별 이벤트 순서의 정본은 CODING_ENGINE §8.8 총괄표이며, 모든 단위 명령은 이벤트를 1개 이상 만든다(표현 계층이 언제나 완료 신호를 보낼 수 있게).
- 구름 발판이 있는 보드에서는 각 명령의 이벤트 열 **맨 앞**에 그 틱에 상태가 바뀐 발판의 `entity_state_changed{cause: tick}`가 온다(§6.3 TP-3).
- 이벤트 → CharacterRig 상태 대응은 CODING_ENGINE §8.10, ARCHITECTURE §9.1.

### 10.4 CommandOutcome — `ProgramWorldPort.apply_command()`의 반환

| 필드 | 타입 | 설명 |
|---|---|---|
| `status` | Enum{`ok`,`blocked`,`failed`} | `failed`면 실행 종료 |
| `events` | Array[SimulationEvent] | 적용 순서대로 |
| `failure` | FailureInfo\|null | `failed`일 때 |
| `warning` | FailureInfo\|null | `blocked`·`interacted_nothing` 등 비종료 경고(`terminal=false`) |

### 10.5 BoardSnapshot

보드 상태 전체(초기화·표현 동기화·테스트 비교용): `actor`(`cell`, `h`, `facing`, `inventory`, `resources`), `entities`(Array: `id`, `type`, `cell`, `state`, `collected`: bool, `received`: Array[item] — NPC가 전달받은 아이템), `tick`(int — §6.3 TP-1, 실행 시작 0). 타일은 바뀌지 않으므로 스냅숏에 넣지 않는다(StageDefinition에서 다시 읽음).
- `cycle` 메커닉(`timed_platform`)의 `state`는 **그 스냅숏 `tick`에서 계산한 값**이다(저장된 상태가 아님). `restore()`는 `tick`을 되돌리고 이 상태를 다시 계산한다 → 화면의 박자 표시(UI_UX_SPEC §6.15)는 `tick`과 엔티티 `params`만으로 그린다.
- 무한 반복 감지 열쇠는 `ProgramWorldPort.state_key()`(§6.3 TP-7)로 만든다 — **스냅숏의 `to_dict()`에서 `tick`만 `tick mod L`로 바꾼 정규 직렬화**(v0.5 정의, 따로 만들지 않는다). **계산 자리(v0.7.5 기록 — Queen D-057 Q-6, P3 척추)**: `BoardSnapshot.canonical_string() -> String`(이 스냅숏의 정규 직렬화) · `BoardSnapshot.state_key(cycle_lcm: int) -> String`(TP-7 정의 그대로 — `BoardSimulation.state_key()`는 자기 스냅숏의 이것을 돌려주므로 "별도 직렬화 금지"가 코드로 지켜진다) · 정규 직렬화 자체 = `MsgCodec.canonical(v)`(§14 — 키 정렬·정수 그대로). BoardSimulation의 상태 세대 캐시(TP-7)는 이 결과를 재사용할 뿐이다.
- **완전성 계약**(v0.5, AR3-020): `BoardSnapshot`은 **다음 동작을 정하는 보드 상태를 빠짐없이** 담는다 — `restore(snapshot())` 뒤 이어 실행한 결과 == 끊지 않고 실행한 결과. BoardSimulation에 동작에 영향을 주는 필드를 더하면 이 표에도 더한다(빠뜨리면 무한 반복 감지가 거짓 양성을 낼 수 있다). 속성 테스트는 CODING_ENGINE §13.

### 10.6 FailureInfo — 실패·경고 설명 ("어디서·왜", 원문 §2.3 방식 B·§5.3)

```json
{ "code": "fell_void", "terminal": true, "node_id": "n4", "command_seq": 7,
  "cell": [1, 1], "h": 0, "facing": "S", "entity_id": null,
  "message_key": "core.fail.fell_void", "message_args": { "x": 1, "z": 1 },
  "hint_key": "core.fail.fell_void.hint", "details": "" }
```

| 필드 | 타입 | 설명 |
|---|---|---|
| `code` | string | 아래 표 |
| `terminal` | bool | true = 실행 종료(실패), false = 경고(계속) |
| `node_id` | string\|null | **어디서**: 원인 블록(편집기가 그 블록을 흔들어 보여 줌) |
| `command_seq` | int\|null | 몇 번째 명령에서 |
| `cell` / `h` / `facing` | Cell\|null / int / Dir | **어디서**: 보드 위 위치(보드가 그 칸을 표시) |
| `entity_id` | string\|null | 원인 오브젝트 |
| `message_key` / `message_args` | LocKey / object | **왜**: 아이용 설명(`core.fail.<code>`) |
| `hint_key` | LocKey\|null | 다음에 해 볼 것(정답 아님) |
| `details` | string | 개발용(표시 안 함, 로그만) |

| `code` | terminal | 원인 | 만드는 곳 |
|---|---|---|---|
| `fell_void` | ✔ | 빈 곳·보드 밖으로 이동·점프, 컨베이어가 구멍으로 옮김(`message_args.cause = conveyor`), 서 있던 구름 발판이 사라짐(`cause = vanish`, D-031) | BoardSimulation |
| `fell_water` | ✔ | 물로 이동(컨베이어 포함) | BoardSimulation |
| `out_of_fuel` | ✔ | 연료 부족 | BoardSimulation |
| `conveyor_loop` | ✔ | 한 명령 안에서 같은 컨베이어 칸을 다시 지남 | BoardSimulation |
| `goals_not_met` | ✔ | 프로그램이 끝났는데 목표 미달 — 첫 미달 목표 기준 `message_args` = `goal_index`·`goal_type`·`current`·`required`·`left`(+ `resource_at_least`는 `need`·`have`, v0.7.5: `reach`는 **`n`** = 끝 스냅숏의 보코 칸 ↔ 목표 칸 맨해튼 거리(`cell` null이면 가장 가까운 `goal` 타일 — Queen D-065 Q6 (a)), `collect_all`·`collect_count`는 **`item`** = 대상 `entity_type`(R-β ⑤ — 문장 `{item}`)). `node_id` = 마지막 보이는 단계의 문장, `command_seq` = 마지막 명령(없으면 null — 코드 값 −1) — 컨트롤러가 채운다(CODING_ENGINE EC-G2·§10.3) | StageEvaluator(`goals_not_met_failure()`) |
| `step_limit` / `command_limit` / `call_depth_limit` / `time_limit` | ✔ | 실행 한도 초과(§7.11) | ProgramInterpreter / ExecutionController(`time_limit`) |
| `endless_loop` | ✔ | 반복 머리에서 같은 전체 상태(VM + 보드 `state_key()`)가 다시 나타남 — 끝나지 않음이 증명된 프로그램을 한도 전에 멈춤(CODING_ENGINE §5.9, §6.3 TP-7) | ProgramInterpreter |
| `value_out_of_range` | ✔ | 계산 결과가 입력 범위·정수 범위(±9999) 밖 | ProgramInterpreter |
| `internal_error` | ✔ | 엔진 내부 불변식 위반(정상 흐름에서는 없음 — 그 실행만 끝내고 보드를 처음으로, 상세는 `details`·로그) | ProgramInterpreter / ExecutionController |
| `blocked` | ✘ | 벽·장애물·NPC·닫힌 문·높이 차에 부딪힘(U-DM-02 해소) | BoardSimulation |
| `too_high` | ✘ | 점프 높이 차 2 이상(위·아래) | BoardSimulation |
| `interacted_nothing` | ✘ | 손 쓸 대상 없음·이미 켜짐·이미 열림·쓸 수 없는 것 | BoardSimulation |
| `door_locked` | ✘ | 열쇠 없이 문 / 스위치 전용 문(`message_args.needs = key\|switch`) | BoardSimulation |

- 종료 12개 + 경고 4개 = **16개**(`FailureCodes.ALL`, D-032). 표시 규칙·문구·보드/블록 표시는 CODING_ENGINE §10.3·§10.4, 최종 문장은 UI_UX_SPEC(톤 D-035).
- **메시지 키 규칙**: 기본 `message_key = core.fail.<code>`(종료) / `core.warn.<code>`(경고), `hint_key = core.fail.<code>.hint` — **변형 키면 화면의 "해 볼 것" = 변형 키 + `.hint`**(v0.7.5 — CR-E2, CODING_ENGINE §10.2 `tip_key`). 머리말 키 `core.fail.cheer.*`·`core.validate.cheer`는 예약 이름(§3.2 — 코드가 아니다). 변형 키(코드는 그대로, 키만 바뀜): `core.fail.goals_not_met.<goal_type>`, `core.fail.fell_void.conveyor`, `core.fail.fell_void.vanish`, `core.fail.value_out_of_range.input`, `core.fail.forever_limit`(한도 코드가 `repeat_forever` 안에서 났을 때, §7.5), `core.warn.<code>.<reason>`(`blocked`·`interacted_nothing`의 reason, `door_locked`의 `needs`). 테스트(CODING_ENGINE DBG-T06)가 모든 코드·변형 키가 `ko`·`en` Core 카탈로그에 있는지 검사한다.

사용자의 **중지(Stop)**는 실패가 아니다(`RunReport.ended_by = stopped`, FailureInfo 없음).

### 10.7 ValidationIssue — 프로그램 검증 결과

| 필드 | 타입 | 설명 |
|---|---|---|
| `severity` | Enum{`error`,`warning`} | |
| `code` | string | §5.5 표(구조 22) + CODING_ENGINE §4.3(의미 12) |
| `node_id` | string\|null | 문제 노드 |
| `slot` | string\|null | 문제 슬롯 |
| `block_id` | string\|null | |
| `message_key` / `message_args` | LocKey / object | `core.validate.<code>` |

### 10.8 RunReport — 실행 한 번의 결과 (ExecutionController가 만든다)

| 필드 | 타입 | 설명 |
|---|---|---|
| `generation` | int | 실행 세대 |
| `ended_by` | Enum{`finished`,`failed`,`stopped`,`goals_met`} | `finished` = END까지 실행(성공이든 `goals_not_met`이든 — `failure`로 구분), `failed` = 종료 실패·한도·`endless_loop`, `goals_met` = 중간 목표 확인으로 성공(§7.5) |
| `failure` | FailureInfo\|null | 종료 실패 또는 `goals_not_met`. 성공·stopped면 null |
| `warnings` | Array[FailureInfo] | 비종료 경고들(순서대로) |
| `blocks_used` | int | §5.6 (`prepare()` 때의 프로그램 복사본 기준) |
| `commands_executed` | int | 단위 명령 수(원문 §8 명령 실행 횟수) — 막힌 명령 1회는 셈, 막힘 뒤 건너뛴 단위는 안 셈, `goals_met`이면 그 순간까지(CODING_ENGINE EV-2) |
| `steps_executed` | int | VM 세는 단계 수(정보용) |
| `trace` | Array[TraceEntry] | 실행 순서(원문 §5.3 실행 순서 표시) — 상한 2,000개(넘으면 앞을 버리고 `trace_truncated=true`) |
| `trace_truncated` | bool | |
| `goal_status` | Array[`{goal_index, type, satisfied, current, required}`] | 종료 시점 목표 상태 |
| `final_snapshot` | BoardSnapshot | |
| `duration_ms` | int | 실제 경과(일시정지 제외). 한도 판정은 별도의 1배속 환산 값(§7.11) |
| `mode` | Enum{`run`,`step`,`mixed`} | 한 단계 실행을 썼는가 |
| `started_by` | Enum{`run`,`step`,`restart`,`instant`,`replay`} | 어떻게 시작했나. **Restart** = 초기화 후 곧바로 처음부터 다시 실행(원문 §5.3 재시작). **Reset**(보드·캐릭터만 되돌림, 실행 안 함)은 RunReport를 만들지 않는다(BRIEF 용어집). `instant` = 즉시 실행(D-018 — v0.7.4, D-055 OD-15 채택·Queen D-056 C-3, CODING_ENGINE §11). `replay` = 다시 보여 주기(v0.7.16 — 보상 화면 🎬, 처음 자리에서 탐색 실행 · `exploration = true`, CODING_ENGINE 11.3절 끝 · ARCHITECTURE §5.11 — 메모리 객체라 `schema_version` 불변) |
| `exploration` | bool | v0.7.4: 즉시 실행 보고서면 `true`(v0.7.16: 다시 보여 주기도 `true` — 그 밖 `false`). 평가·`attempts`·`runs_total`에 쓰지 않는다(ARCHITECTURE §5.14.5 ST-2, CODING_ENGINE §12.3) |

**TraceEntry**(CODING_ENGINE §9.2 — 필수 4 + 선택 11, 선택 필드는 값이 있을 때만):

| 필드 | 타입 | 필수 | 뜻 |
|---|---|---|---|
| `seq` | int | Y | 기록 순번 |
| `node_id` | string | Y | 평가한 노드 |
| `kind` | Enum{`enter`,`command`,`sense`} | Y | `enter` = 문장·반복 머리 단계, `command` = 단위 명령, `sense` = 감지 식 |
| `sense_value` | bool\|null | Y | `kind = sense`일 때 값 |
| `visible_index` | int | N | 아이에게 보이는 단계 번호(1부터, 식은 자기 문장의 번호) |
| `statement_id` | string | N | 그 단계가 속한 문장 블록(강조 대상) |
| `phase` | Enum{`stmt`,`loop_head`,`unit`,`expr`} | N | |
| `value` | int\|bool | N | 조건 값·변수의 새 값 |
| `branch` | Enum{`then`,`else`,`none`,`enter`,`exit`} | N | 분기·반복 결정 |
| `iteration` / `iteration_total` | int | N | 반복 몇 번째 / 전체(모르면 −1) |
| `unit_index` / `unit_count` | int | N | 명령 단위 k/n |
| `call_stack` | Array[string] | N | `["main", "f1"]` |
| `outcome` | Enum{`ok`,`blocked`,`failed`} | N | 명령 결과(경고 코드는 `warnings`에) |

산술 식(`value_*`·`op_*`·`compare_*`·`logic_*`)은 trace에 넣지 않는다(디버거 조건 설명 트리에만 — 상한 보호).

### 10.9 StageResult — 평가 결과 (StageEvaluator·StarRater)

| 필드 | 타입 | 설명 |
|---|---|---|
| `stage_id` | NsId | |
| `attempt_id` | string | (v0.5, Queen QD-12) 시도 ID `"<session_serial>:<generation>"` — 보상 멱등 키(ARCHITECTURE §5.14.5 ST-5). 메모리 객체 필드(저장하지 않음) |
| `success` | bool | `report.failure == null` ∧ `ended_by ∈ {finished, goals_met}` ∧ 모든 목표 충족 |
| `stars` | int | 0(실패) 또는 1~3 |
| `blocks_used` / `commands_executed` / `steps_executed` | int | RunReport에서 |
| `attempt_index` | int | 이 스테이지 몇 번째 실행인가(저장의 `attempts`+1). `attempts`는 `ended_by ∈ {finished, failed, goals_met}`인 실행만 센다 — **Stop은 시도가 아니다**(GAME_DESIGN U-CE-08 결정) |
| `hints_used_max_level` | int | 이번 도전에서 연 최고 힌트 단계(0~3) |
| `step_mode_used` | bool | `mode ≠ run` |
| `fixed_after_failure` | bool | 같은 세션에서 직전 실행(Stop 제외)이 실패였고 이번이 성공(CODING_ENGINE §12.2) — 업적 `retry_success_total`·탐험 일지 도장 |
| `coins_collected` | Array[엔티티 id] | 이번 실행 `final_snapshot`에서 수집된 `coin` 엔티티(성공한 실행만 지갑에 반영 — §11.1 규칙 8) |
| `failure_code` | string\|null | |
| `goal_status` | RunReport와 같음 | |
| (선택, **P6**) `gems_collected` | Array[엔티티 id] | (v0.7.10 — Queen D-080 Q-A2: 자리만 정함, 구현 P6) 이번 실행 `final_snapshot`에서 수집된 `gem` 엔티티(`coins_collected`와 같은 꼴) — 저장 `stages[].gems_collected`·`stats.gems_collected_total`(업적 `gems_collected_total`)의 근거 |
| (선택, **P6**) `blocks_used_ids` | Array[block_id] | (v0.7.10 — 같은 결정) 이번 프로그램에 쓴 블록 종류(중복 없음, 정렬) — `stats.blocks_succeeded_with`(업적 `first_success_with_block`)의 근거 |

> **v0.7.10 — P4에서 비는 칸**(Queen D-080 Q-A2): 위 두 선택 필드는 업적 카탈로그(P6)와 함께 구현한다. 그때까지 평가 사슬은 저장 `stages[].gems_collected`·`stats.gems_collected_total`·`stats.blocks_succeeded_with`를 채우지 않는다(보고서 미구현 표) — P4 게이트 무관(모험섬 업적은 월드 완료 하나). 선택 필드라 메모리 객체 꼴만 넓힌다(저장 `schema_version` 불변).

---

## 11. 진행·보상 데이터 (`boko.progression`, 원문 §8)

Core 데이터 파일(값은 GAME_DESIGN(B3)이 채운다):

| 파일 | 내용 |
|---|---|
| `core/data/progression/rewards.json` | Core 기본 보상(`first_clear`·`per_new_star`·`replay`·`mission_complete`·`world_complete` 기본값, 도전 스테이지용 `first_clear_challenge`·`per_new_star_challenge`) + `persistence_bonus: { "xp": int }`(끈기 보너스, GAME_DESIGN 값 5) + `stage_coin_value: int`(스테이지 `coin` 엔티티 1개의 지갑 코인, GAME_DESIGN 값 1) + (v0.7.15 — P6 단계 0, 선택) `hub_collectibles_complete: { "coins": int }`(한 월드의 바람방울을 모두 주웠을 때 월드마다 1회 — GAME_DESIGN §7.4 값 30, §8.2.2 HubCollectible. 없으면 0) |
| `core/data/progression/xp_levels.json` | `levels: [{ "level": 1, "xp_required": 0 }, { "level": 2, "xp_required": 16, "reward": { "coins": 10, "items": [] }, "title_key": "core.ui.rank.<name>.title" }, …]`(값은 GAME_DESIGN §7.3 정본 `8·L·(L−1)` — 예시도 같은 값) — `xp_required` 엄격 증가. `reward`(Reward\|null, 선택 — 그 레벨에 처음 닿을 때 1회), `title_key`(LocKey\|null, 선택 — 칭호, GAME_DESIGN DM-GD-07. 키 꼴 `core.ui.rank.<name>.title` — v0.7.8, Queen D-076: 칭호는 버튼 길이 범주가 아니라 제목 범주로 잰다) |
| `core/data/progression/cosmetics.json` | Core 꾸미기 카탈로그(§11.2) — 꼴 아래 |
| `core/data/progression/achievements.json` | Core 업적(§11.3) — 꼴 아래 |

**Core 카탈로그 꼴**(v0.7.15 — P6 단계 0, Queen D-110·D-111 Q-PB-19 · 계획 단계 0 목록 1):

```json
{ "format": "boko.progression", "schema_version": 1,
  "cosmetics": [
    { "cosmetic_id": "core.cos_hat_straw", "slot": "hat", "name_key": "core.cos.hat_straw.name",
      "icon": "res://assets/ui/cosmetics/hat_straw.png",
      "visual": { "kind": "procedural", "key": "core.mesh.hat_straw", "color": null, "socket": null },
      "price_coins": 80, "unlock": null, "source": "shop" } ] }
```

```json
{ "format": "boko.progression", "schema_version": 1,
  "achievements": [
    { "achievement_id": "core.ach_bells_all", "name_key": "core.ach.bells_all.name", "description_key": "core.ach.bells_all.desc",
      "icon": "res://assets/ui/icons/achievements/bells_all.svg", "hidden": false,
      "condition": { "type": "hub_collectibles_total", "count": 32 }, "reward": { "coins": 50, "xp": 0, "items": [] } } ] }
```

- 원소 꼴 = §11.2·§11.3 정의 그대로(모듈 `world.json`의 `cosmetics[]`·`achievements[]`와 같은 읽기 — `CosmeticDefinition.from_dict`·`AchievementDefinition.from_dict`). 최상위 키는 `cosmetics` 또는 `achievements` 하나뿐(모르는 키 = Core 부팅 검사 오류 — 개발 버그).
- id = `core.cos_<name>` · `core.ach_<name>`(Core 네임스페이스만 — 모듈 id를 넣지 않는다, R-8). 문장 키 = §3.2 `core.cos.<name>.name` · `core.ach.<name>.name`/`.desc`. `icon` = `res://assets/ui/cosmetics/<name>.png`(v0.7.19 — 입는 3D 물건을 찍은 그림. 전에는 `icons/cosmetics/<name>.svg`) · `res://assets/ui/icons/achievements/<name>.svg`(Core 데이터라 `res://` 허용 — §1.6, 자체 제작 SVG). 꾸미기 `visual.key` = Core 자산 키(`core.mesh.*` — GAME_DESIGN §9.9). **몸 색**(`slot: body_color`)은 메시가 없다 → `visual.key = "core.rig.boko"` + `color`(그 색). 금빛 보코의 금속성(GAME_DESIGN §7.6)은 표현 규칙 — 새 필드 없음.
- **개수**(GAME_DESIGN §7.6·§7.7 — Q-PB-19): `cosmetics.json` = **Core 19**(기본 2 · 상점 11 · Core 보상 6). 모듈 4개(월드 완료 모자 — 각 모듈 `world.json`)와 합쳐 **23**. `achievements.json` = **Core 21**(§7.7 Core 20 + `core.ach_bells_all`). 모듈 4개(월드 완주)와 합쳐 **25**.
- **콘텐츠에 따라 정하는 값**: `core.ach_gems_all` `count` = 출시 콘텐츠의 `gem` 엔티티 총수 = **44**(W1 7 · W2 0 · W3 16 · W4 21 — 2026-12-13 실측). `core.ach_three_stars_all` `count` = 출시 스테이지 수 44. 스테이지가 바뀌면(예: W4 s12 다시 만들기) 다시 센다 — 내용 시험이 카탈로그 값과 콘텐츠를 맞춰 본다(TEST_PLAN RW-T19).
- 업적을 새로 정의해도 저장 꼴은 그대로다. 이미 조건을 채운 옛 저장은 다음 평가 시점(§11.1 규칙 11 — 불러온 직후 포함)에 그 업적을 한 번 받는다.

### 11.1 보상 계산 규칙 (RewardCalculator, 도메인 — 결정적·순수 함수)

입력: `StageResult`, 이전 최고 기록(저장 §12 `stages[stage_id]`), StageRewards(+Core 기본). 출력: **RewardGrant**. **v0.7.7(Queen D-074 단계 0 목록 1)**: 위 입력과 규칙 5·6·8·9·10에 필요한 것(미션·월드·업적 정의·이전 진행·레벨 표)을 값 객체 **`RewardInput`** 하나로 받는다 — `RewardCalculator.calculate(input: RewardInput) -> RewardGrant`(ARCHITECTURE §6.5).

1. 실패(`success=false`) → 새로 주는 보상 0. **이미 가진 코인·별·XP·아이템은 절대 깎지 않는다**(D-026). **실패에는 XP도 주지 않는다**(GAME_DESIGN U-DM-08 결정 — "Run 연타"를 부추기지 않게). `RewardGrant`의 모든 수치는 0 이상이다(음수 필드 없음 — 검증 규칙). 힌트·Step·재시도는 별·보상을 깎지 않는다(D-038).
2. 첫 성공 → `first_clear` + `per_new_star × stars`.
3. 재성공, 새 별 있음 → `per_new_star × (stars − 이전 best_stars)`.
4. 재성공, 새 별 없음 → `replay`.
5. 미션의 마지막 스테이지까지 처음 완료 → 미션 `rewards` 추가. 월드 완료 조건을 처음 충족 → `world_complete` 추가.
6. 업적 조건 새로 충족 → 업적 `reward` 추가(§11.3).
7. 꾸미기 `items`는 이미 가진 것이면 중복 지급하지 않는다(대신 지급 없음 — 코인 환산 안 함).
8. **스테이지 코인**(U-CE-07·DM-GD-02): 성공한 실행의 `StageResult.coins_collected` 중 저장 `StageProgress.coins_collected`에 **없는 엔티티만** `stage_coin_value`씩 지급하고 그 id를 기록에 더한다(엔티티당 평생 1회 — 반복 파밍 방지). 실패한 실행의 코인은 보여 주기만 한다.
9. **끈기 보너스**(DM-GD-04): 첫 성공(규칙 2)일 때, 이전 기록이 `attempts ≥ 1 ∧ completed = false`(= 첫 성공 전에 실패가 1회 이상 — Stop은 `attempts`에 안 들어감)이면 `persistence_bonus.xp`를 더한다. 스테이지당 한 번뿐.
10. **레벨 업**: XP를 더한 뒤 새로 닿은 레벨마다 `xp_levels.levels[].reward`를 1회 지급(DM-GD-07). v0.7.10(P4-A N-A05 기록): 레벨 보상은 **코인·꾸미기만** 쓴다(`xp_breakdown`에 레벨 칸이 없다 — 지금 표의 레벨 보상 xp는 모두 0). 새 칭호 = 새로 닿은 레벨 중 가장 높은 칭호. Core 꾸미기(Lv 5·10·15·20)도 정의가 없어도 지급 기록(Queen D-076 Q-S7). **스테이지 밖 업적의 XP(v0.7.17 — Queen D-116, P6-PR N-PR-08 — 구현대로)**: 스테이지 밖 업적 판정(`evaluate_achievements` — ARCHITECTURE §5.14.10 PS-5)이 주는 XP로 레벨 문턱을 넘어도 이 규칙의 레벨 보상은 주지 않는다. 지금 Core · 모듈 업적에는 XP 보상이 없어 영향이 없다 — XP 업적이 생기면 다시 본다.
11. **업적 판정 — 한 함수 · 한 기록**(v0.7.15 — P6 단계 0): 조건 판정 함수는 `RewardCalculator.achievement_met` **하나**다(규칙 6과 같은 함수). 판정하는 때 = ① 스테이지 성공 평가(규칙 6 — `RewardGrant.achievements`, 보상 화면에 함께) ② 그 밖은 `ProgressionService.evaluate_achievements(trigger)` 한 곳(ARCHITECTURE §5.14.10 PS-5): 실행 시작(`runs_total`·`step_mode_runs_total`이 오른 뒤) · 바람방울 줍기 · 저장을 불러온 직후(새로 정의된 업적을 옛 저장에 한 번). **이중 지급 없음**: 저장 `achievements`에 이미 있는 id는 판정하지 않는다 — 기록이 열쇠다. 업적 보상(`reward`)은 기록과 같은 쓰기에서 한 번 더한다. 판정 대상 = Core 카탈로그(`achievements.json`) + 등록된 모듈 업적.
12. **바람방울**(v0.7.15 — 스테이지 밖, §8.2.2 HubCollectible): 처음 줍는 한 개마다 그 원소의 `coins`, 그 월드 배열을 모두 주우면 `hub_collectibles_complete.coins`(월드마다 1회). XP 없음. 결과는 `RewardGrant`가 아니라 `pick_collectible`의 값(ARCHITECTURE §5.14.10)이다 — 보상 화면을 거치지 않고 허브 토스트로 보인다.

**RewardGrant**

| 필드 | 타입 | 설명 |
|---|---|---|
| `coins` / `xp` | int | 이번에 얻은 양(아래 내역의 합) |
| `coins_breakdown` | `{ stage, stage_coins, mission, world, achievement, level_up }` (int, 0 이상) | 코인 내역 — 보상 화면이 줄마다 보여 준다 |
| `xp_breakdown` | `{ stage, persistence, mission, world, achievement }` (int, 0 이상) | XP 내역 — "🌱 끈기 +5"를 따로 보여 주기(UI_UX_SPEC DM-UX-10·GAME_DESIGN DM-GD-04) |
| `items` | Array[NsId] | 새로 얻은 꾸미기 |
| `achievements` | Array[NsId] | 새로 달성한 업적 |
| `first_clear` | bool | |
| `new_stars` | int | 새로 얻은 별 수 |
| `new_coin_entities` | Array[엔티티 id] | 규칙 8로 이번에 처음 적립한 코인 엔티티(저장 갱신용) |
| `unlocked` | `{ stages: [], missions: [], worlds: [], cosmetics: [] }` | 이번 결과로 새로 열린 것(보상 화면 연출) |
| `level_before` / `level_after` | int | XP 레벨 변화 |
| `new_title_key` | LocKey\|null | 새로 얻은 칭호(레벨 `title_key`) |
| `world_completed` | world_id(string)\|null | (v0.7.11 — P5 단계 0) 이번 결과로 **처음** 완료한 월드(규칙 5의 `world_complete` 지급과 같은 조건 — 그 보상이 0이어도). 없으면 null. 월드 완료 흐름(UI_UX_SPEC §2.4 · ARCHITECTURE GameManager 규칙 GM-8)이 이것으로 컷신·끝 화면을 정한다. 메모리 객체라 저장 형식 불변 |

### 11.2 CosmeticDefinition (캐릭터 꾸미기, 원문 §8)

| 필드 | 타입 | 필수 | 기본값 | 설명 · 검증 |
|---|---|---|---|---|
| `cosmetic_id` | NsId(`core.` 또는 module) | Y | — | 유일 |
| `slot` | Enum{`hat`,`outfit`,`body_color`,`accessory`} | Y | — | 장착 자리(장착 칸 — 한 칸에 하나, ARCHITECTURE §9) |
| `name_key` | LocKey | Y | — | |
| `icon` | AssetRef | Y | — | |
| `visual` | `{ "kind": "procedural"\|"scene", "key": Core 자산 키 또는 AssetRef, "color": Color\|null, "socket": Enum{head,back,hand_r,face}\|null }` | Y | — | 절차적 메시 키 또는 스크립트 없는 씬. `socket`(선택)은 메시를 붙일 CharacterRig 소켓 — 없으면 슬롯 기본(`hat`→`head`, `outfit`→몸 전체, `accessory`→`back`, `body_color`→없음). 안경 같은 얼굴 장식은 `accessory` + `socket: face`(GAME_DESIGN DM-GD-09). Core 둥근 안경 `core.cos_outfit_glasses`는 `outfit` 칸 + `socket: face`(v0.7.16 — P6-PR N-PR-03, GAME_DESIGN §7.6 — 칸과 소켓은 따로 고른다) |
| `price_coins` | int\|null | N | null | 게임 안 상점 가격(**게임 코인만** — 실제 돈·인앱 결제 없음, D-023). null = 구매 불가(보상 전용) |
| `unlock` | UnlockSpec\|null | N | null | 구매·장착 가능 조건 |
| `source` | Enum{`shop`,`reward`,`achievement`,`default`} | Y | — | 얻는 방법(표시용) |

### 11.3 AchievementDefinition (업적, 원문 §8)

| 필드 | 타입 | 필수 | 기본값 | 설명 · 검증 |
|---|---|---|---|---|
| `achievement_id` | NsId | Y | — | 유일 |
| `name_key` / `description_key` | LocKey | Y | — | |
| `icon` | AssetRef | Y | — | |
| `hidden` | bool | N | false | 달성 전 숨김 |
| `condition` | AchievementCondition | Y | — | 아래 표 |
| `reward` | Reward\|null | N | null | |

| `condition.type` | 파라미터 | 계산 근거(저장 §12) |
|---|---|---|
| `stages_completed_total` | `count` | `progress.stages` 중 completed 수 |
| `stage_completed` | `stage_id` | |
| `world_completed` | `world_id` | |
| `stars_total` | `count` | best_stars 합 |
| `three_stars_total` | `count` | best_stars=3 수 |
| `gems_collected_total` | `count` | `stats.gems_collected_total` |
| `first_success_with_block` | `block_id` | 그 블록을 쓴 프로그램으로 처음 성공 (`stats.blocks_succeeded_with`) |
| `par_clears_total` | `count` | 3별 달성 횟수(최초 기준) |
| `no_hint_clears_total` | `count` | 힌트 없이 성공한 스테이지 수 |
| `step_mode_runs_total` | `count` | 한 단계 실행을 쓴 실행 수(디버깅 습관 칭찬) |
| `runs_total` | `count` | 실행 버튼 누른 횟수 |
| `retry_success_total` | `count` | 실패 후 고쳐서 성공한 횟수(원문 §2.3 "직접 수정하고 다시 실행") |
| `hub_collectibles_total` | `count` | (v0.7.15 — P6 단계 0, U-DM-18 해소) `stats.hub_collectibles_total` — 모든 월드에서 처음 주운 바람방울 수(§8.2.2). 조건 종류 12 → **13** |

**「모든 월드」의 뜻(v0.7.17 — Queen D-119, 단계 5 R-α RA-08 = 결함 아님)**: 위 셈 조건(`hub_collectibles_total` · `three_stars_total` · `gems_collected_total` 등)과 Core 「모두」 업적(`core.ach_bells_all` · `core.ach_three_stars_all` · `core.ach_gems_all`)이 세는 범위 = **설치된 모든 월드**다. 출시 월드 목록은 시험 도구의 개념이고 Core는 모듈 id를 가려 세지 않는다(Plug & Play — ARCHITECTURE R-8). 그래서 제3자 모듈의 방울 · 별 · 보석도 함께 센다.

---

## 12. SaveData v1 · Settings v1 · 마이그레이션 (D-011, 원문 §11.1)

### 12.1 파일 배치 (`user://` — 실제 경로는 OS별, ARCHITECTURE §11)

```text
user://
├── settings.json                 # boko.settings (+ .bak, .tmp)
├── saves/
│   ├── slot_1.json               # boko.save (현재본)
│   ├── slot_1.json.bak           # 직전 정상본 1개
│   ├── slot_1.json.tmp           # 쓰는 중 임시 파일(정상이면 남지 않음)
│   ├── slot_1.v1.premigrate.bak  # 마이그레이션 직전 원본(가장 최근 것 1개)
│   ├── slot_1.reset-<unix>.json  # 보호자 "진행 처음부터" 직전 기록(가장 최근 것 1개 — UI_UX_SPEC §10.2)
│   ├── slot_1.corrupt-<unix>.json# 읽었지만 쓸 수 없던 파일 보관(삭제하지 않음) — PRIMARY. TEMP·BACKUP은 slot_1.corrupt-<unix>-tmp.json·-bak.json(v0.7.3)
│   └── slot_1.conflict-<unix>.json # (v0.5) 쓰기 직전 다른 인스턴스가 바꾼 것을 알아챘을 때 이 실행의 진행(최근 3개 — ARCHITECTURE §5.14.7 SM-8)
├── studio/                       # (Core 0.4.0 — ADR-0029) 스튜디오 스테이지 `st_<8 hex>.json`(+ .bak · .tmp) · trash/(최근 10개). 형식 = STUDIO.md 5절
├── boko.lock/                    # (v0.5) 단일 인스턴스 잠금 디렉터리 — 만들기 = 배타 생성(ARCHITECTURE §5.8 LK-1, G-12)
│   └── owner.json                # boko.instance_lock — 아래 표(하트비트 rename이 끝내 실패하면 owner.json.tmp가 소유 기록 — ARCHITECTURE §5.8 LK-2, v0.7.3)
└── logs/
    ├── boko.log                  # 앱 로그(회전 3개)
    └── module_report.json        # boko.module_report (§13)
```
**놀이 친구(0.6.0 — ADR-0031 · 사용자 결정 U-DM-11 · OD-21)**: 한 컴퓨터에서 아이마다 자기 기록. 첫 친구 `p1`의 자리는 위 그림 그대로(0.5까지의 기록이 옮기지 않고 이어진다). `p2` ~ `p6`은 `profiles/<id>/` 아래에 같은 꼴이다:
```text
user://
├── settings.json                 # 컴퓨터에 하나: display · parental. (첫 친구의 언어 · 소리 · 보기 편하게 · 놀이도 여기)
├── saves/ · studio/              # 첫 친구 p1
└── profiles/
    ├── p2/ … p6/
    │   ├── saves/slot_1.json …   # 문서 이름과 보관 규칙은 p1과 같다
    │   ├── studio/st_….json …
    │   └── settings.json         # 그 친구의 locale · audio · accessibility · gameplay(display · parental은 적혀 있어도 읽지 않는다 — 루트의 값)
    └── removed_<id>_<unix>/      # 보호자가 뺀 친구(최근 3개)
```
목록 파일은 없다 — 저장(원본 · 임시 · 백업 가운데 하나라도)이 있는 자리가 곧 친구다. 마지막으로 논 친구 = `updated_at`이 가장 새것. 문서 이름 `slot_id`는 모두 `slot_1`이다. 저장 형식은 그대로(`boko.save` v1 · `boko.settings` v1).

**`boko.instance_lock`**(`owner.json`, v0.5 — Queen QD-13, ARCH_REVIEW AR3-005): 게임을 두 번 띄우면 두 인스턴스가 같은 `slot_1.json`을 서로 덮어쓰는 것을 막는 1층. 판정·회수 규칙 LK-1~LK-7의 정본은 ARCHITECTURE §5.8.

| 필드 | 타입 | 필수 | 설명 |
|---|---|---|---|
| `format` / `schema_version` | | Y | `"boko.instance_lock"` / 1 |
| `token` | string `^[0-9a-f]{32}$` | Y | 시작할 때 만든 무작위 16바이트(hex). 갱신·해제·회수는 이 값이 자기 것일 때만 |
| `pid` | int | Y | 정보용(로그). **생존 판정에 쓰지 않는다**(Godot 4.7.2 `OS.is_process_running()`은 자식 프로세스만 — ARCHITECTURE G-11) |
| `started_unix` | UnixTime | Y | 이 인스턴스 시작 시각 |
| `refreshed_unix` | UnixTime | Y | 하트비트(5 s마다). `now − refreshed_unix > 15 s`(또는 60 s 넘게 미래)면 오래된 잠금 |

개인정보 없음(닉네임·경로를 넣지 않는다). 이 파일은 저장 파일이 아니므로 마이그레이션·보존 규칙(§12.5)의 대상이 아니다 — 형식이 다르거나 깨졌으면 "오래된 잠금"으로 본다(LK-3).

**`slot_1.conflict-<unix>.json`**(v0.5, SM-8): 내용은 `boko.save` 그대로(이 실행의 메모리 진행). SaveManager가 쓰기 직전 `slot_1.json`의 지문(크기·수정 시각·해시)이 마지막으로 읽거나 쓴 때와 다르면 덮어쓰지 않고 여기에 쓴다. **v0.6(AR3-103)**: 지문이 비어 있거나 "없음"(`absent`)이면 "파일이 없을 때만 만든다"로 다루므로, 그때 `slot_1.json`이 있으면 역시 덮어쓰지 않고 여기에 쓴다. 저장 파일을 읽지 않은 실행(단일 인스턴스 잠금 `held` 등)은 `slot_1.json`·이 파일 어느 쪽도 쓰지 않는다(ARCHITECTURE §5.14.7 SM-10). **복구 후보가 아니다**(§12.5 순서에 없음 — 어느 진행을 살릴지는 보호자가 고른다. v1은 파일을 바꿔 넣는 방식, 화면 없음 — reset 보관본과 같음).

**"진행 처음부터"(보호자 공간에서만)**: SaveManager가 현재 `slot_1.json`을 `slot_1.reset-<unix>.json`으로 **보관한 뒤**(`SaveStoragePort.preserve_copy`, 이전 reset 보관본은 지움 — 최근 1개) 새 SaveData를 원자적으로 쓴다. 아이가 되돌릴 수 없는 유일한 동작의 안전망이며, 복구는 보호자가 파일을 바꿔 넣는 방식(v1 화면 없음). 손상 파일 보관(`corrupt-`)과 같은 규칙으로 개인정보는 닉네임뿐이다(UI_UX_SPEC DM-UX-09).

### 12.2 SaveData v1 예시

```json
{
  "format": "boko.save",
  "schema_version": 1,
  "slot_id": "slot_1",
  "core_version": "0.1.0",
  "created_at": 1795833600,
  "updated_at": 1795837200,
  "profile": { "nickname": "보코친구" },
  "character": {
    "rig_id": "core.rig.boko",
    "equipped": { "hat": "adventure_island.cos_hat_leaf", "outfit": null, "body_color": "core.cos_color_sky", "accessory": null }
  },
  "wallet": { "coins": 120 },
  "xp_total": 340,
  "inventory": { "cosmetics_owned": ["core.cos_color_sky", "adventure_island.cos_hat_leaf"] },
  "progress": {
    "worlds": {
      "adventure_island": { "unlocked": true, "completed": false, "completed_at": null, "first_entered_at": 1795833700,
                            "module_version_seen": "1.0.0" }
    },
    "stages": {
      "adventure_island.s01": { "completed": true, "best_stars": 3, "best_blocks": 4, "best_commands": 6,
                                "attempts": 3, "first_cleared_at": 1795834000, "gems_collected": ["gem_1"],
                                "coins_collected": ["coin_1"], "hints_used_max_level": 1,
                                "process_stamps": ["fixed_after_failure"] }
    },
    "missions": {
      "adventure_island.m01": { "state": "accepted", "accepted_at": 1795833800, "completed_at": null,
                                "current_stage_id": "adventure_island.s02", "intro_seen": true }
    },
    "last_location": { "world_id": "adventure_island", "anchor": "NpcPip" }
  },
  "drafts": {
    "adventure_island.s02": { "saved_at": 1795837100, "program": { "format": "boko.program", "schema_version": 1,
      "next_node_seq": 3, "variables": [], "functions": [],
      "main": [ { "node_id": "n1", "block_id": "move_forward", "params": { "steps": 2 } },
                { "node_id": "n2", "block_id": "turn_left" } ] } }
  },
  "achievements": { "core.ach_first_run": { "unlocked_at": 1795833900 } },
  "ui_state": { "seen_blocks": ["move_forward", "turn_left"], "seen_tips": ["tip_drag"], "tutorial_done": false },
  "stats": {
    "runs_total": 12, "step_mode_runs_total": 2, "gems_collected_total": 5, "no_hint_clears_total": 1,
    "retry_success_total": 2, "par_clears_total": 1, "blocks_succeeded_with": ["move_forward", "turn_left"],
    "play_time_sec": 1800
  }
}
```

### 12.3 SaveData 필드 · 원문 §11.1 저장 항목 대응

| 원문 §11.1 항목 | 저장 위치 |
|---|---|
| 플레이어 설정 | `settings.json`(SettingsData, §12.4) + `profile.nickname` |
| 완료한 월드 | `progress.worlds[world_id].completed` |
| 완료한 스테이지 | `progress.stages[stage_id]` (`completed`, `best_stars`, 최고 기록) |
| 획득 보상 | `wallet.coins`, `inventory.cosmetics_owned`, `achievements`, `progress.stages[].gems_collected`(수집 아이템) |
| 경험치 | `xp_total` (레벨은 저장하지 않고 `xp_levels`로 계산) |
| 캐릭터 설정 | `character` |
| 진행 중인 미션 상태 | `progress.missions` + `progress.last_location` + **`drafts`(진행 중인 프로그램 초안 — 포함한다)** |

| 필드 | 타입 | 필수 | 기본값 | 설명 | 검증 규칙 |
|---|---|---|---|---|---|
| `format` / `schema_version` | | Y | | `"boko.save"` / 1 | §12.5 |
| `slot_id` | string | Y | — | `slot_1` | |
| `core_version` | SemVer | Y | — | 마지막으로 쓴 Core 버전(진단용) | |
| `created_at` / `updated_at` | UnixTime | Y | — | | |
| `profile.nickname` | string | N | `""` | 닉네임(유일한 개인 항목, D-011). 0~12자, 실명 입력 유도 금지 | 길이 |
| `character.rig_id` | Core 자산 키 | Y | `core.rig.boko` | | |
| `character.equipped` | object(slot→cosmetic_id\|null) | Y | 모두 null | slot ∈ §11.2 | 장착 아이템은 `cosmetics_owned` 안. 모듈이 없어져 해석 불가하면 표시만 기본값(데이터는 보존). 기본 꾸미기(`source = default` — 소유 목록에 쓰지 않음)를 입으면 그 칸은 **null**로 쓴다(보이는 모습 = 그 칸 기본 — v0.7.16 P6-PR N-PR-07, ARCHITECTURE §5.14.10) |
| `wallet.coins` | int | Y | 0 | | ≥ 0, ≤ 9,999,999 |
| `xp_total` | int | Y | 0 | | ≥ 0 |
| `inventory.cosmetics_owned` | Array[NsId] | Y | `[]` | | 중복 없음 |
| `progress.worlds` | object(world_id→WorldProgress) | Y | `{}` | `unlocked`, `completed`, `completed_at`, `first_entered_at`, (선택) `module_version_seen`(SemVer\|null — 마지막으로 진행을 쓴 모듈 버전. 향후 스테이지 재배치 같은 콘텐츠 마이그레이션 대비, MODULE_SYSTEM DMP-11), (선택, v0.7.15 — P6) `hub_collectibles`(Array[collectible_id] — 그 월드에서 처음 주운 바람방울, §8.2.2. 없으면 `[]`), (선택, v0.7.17 — Queen D-119 BUG-0081, Core 0.3.1) `hub_collectibles_bonus`(bool — v0.7.18 D-120: 그 월드 바람방울 보너스 지급 표시. `true`면 다시 주지 않음, §8.2.2. 없거나 `false`면 아직 안 줌 — 쓰는 규칙은 아래 표) | id 목록 중복 없음 |
| `progress.stages` | object(stage_id→StageProgress) | Y | `{}` | `completed`, `best_stars`(0~3), `best_blocks`, `best_commands`(int\|null), `attempts`(Stop 제외 — §10.9), `first_cleared_at`, `gems_collected`(Array[엔티티 id]), `hints_used_max_level`, (선택) `coins_collected`(Array[엔티티 id] — 지갑에 적립한 스테이지 코인, §11.1 규칙 8), (선택) `process_stamps`(Array[Enum{`fixed_after_failure`,`used_step`,`used_hint`}] — 탐험 일지 도장, 중복 없음, 성공한 실행의 `StageResult`(`fixed_after_failure`·`step_mode_used`·`hints_used_max_level > 0`)에서 더한다 — GAME_DESIGN DM-GD-13) | id 목록 중복 없음 |
| `progress.missions` | object(mission_id→MissionProgress) | Y | `{}` | `state`(§8.3 상태), `accepted_at`, `completed_at`, `current_stage_id`, `intro_seen` | |
| `progress.last_location` | `{world_id, anchor, stage_id?}`\|null | N | null | 탐험 모드 재개 위치(좌표 대신 마커 이름 — 허브 씬이 바뀌어도 안전). (선택, v0.4) `stage_id`(NsId\|null) = 퍼즐 중에 끝냈으면 그 스테이지 — 「이어하기」가 그 퍼즐(초안)로 간다(ARCHITECTURE §5.14.2 T3·GM-5, UI_UX_SPEC §2.4). 허브로 돌아오면 null. 선택 필드라 `schema_version` 불변(M-1) | `stage_id`는 등록되지 않았거나 열 수 없으면 무시(허브로) |
| `drafts` | object(stage_id→Draft) | Y | `{}` | 스테이지당 최신 초안 1개: `saved_at`, `program`(§5) | 초안 하나 ≤ 노드 300, 합계 ≤ 200개(오래된 것부터 버림) |
| `achievements` | object(achievement_id→`{unlocked_at}`) | Y | `{}` | | |
| `stats` | object | Y | `{}` | 업적 계산용 누적 통계(§11.3 표의 키). `runs_total`은 실행 시작마다(ExecutionController `run_started` 신호 — Stop한 실행도 셈). (v0.7.15 — P6) `hub_collectibles_total`(int — 처음 주운 바람방울마다 +1, 다시 주워도 그대로) · `play_time_sec`(int — 아래 "P6 새 선택 필드") | 값은 int ≥ 0(목록 제외) |
| `ui_state` | object | N | `{}` | 프로필(슬롯)마다 다른 화면 상태: `seen_blocks`(Array[block_id] — 새 블록 카드를 1번만, UI_UX_SPEC §5.9), `seen_tips`(Array[string] — 코치 마크 1번만), `tutorial_done`(bool). 설정이 아니라 저장에 두는 이유: 프로필마다 달라야 한다(UI_UX_SPEC DM-UX-04). **v0.7.10 기록**: `seen_tips` 값 꼴(P4-R N-R08) = 스테이지 튜토리얼 `"tutorial:<stage_id>"`(끝내거나 건너뛸 때) · 한 단계 첫 말풍선 `"step_mode"`. 쓰는 길 = `ProgressionService.mark_seen`(kind `block`·`tip`). **안내를 띄울지는 이 본 기록만으로 정한다**(새 블록 카드 = `seen_blocks` · 튜토리얼 코치·첫 한 단계 말풍선 = `seen_tips`) — 섬 첫 진입 기록(`progress.worlds.<id>.first_entered_at`)과 무관(Queen D-086 RB-03 — P4의 Q-R1 "첫 진입 기록이 있을 때만"을 되돌림, UI_UX_SPEC §5.9) | 목록 중복 없음, 각 ≤ 256개 |

**P6 새 선택 필드 — 쓰는 규칙**(v0.7.15 — P6 단계 0, 계획 단계 0 목록 4 · U-DM-18 해소). **`boko.save`는 v1 그대로다 — 이전(마이그레이션) 함수 없음**(M-1: 선택 필드 추가는 `schema_version`을 올리지 않는다). 없는 필드는 기본값으로 읽는다.

| 필드 | 쓰는 곳(유일) | 언제 | 저장 쓰기 |
|---|---|---|---|
| `progress.worlds[id].hub_collectibles` | `ProgressionService.pick_collectible` | 처음 줍는 바람방울 id를 더한다(이미 있으면 아무것도 안 함) | `save_now(&"collectible_picked")` 한 번(코인·통계·업적과 같은 쓰기) |
| `stats.hub_collectibles_total` | 같은 함수 | 위와 같은 때 +1 | 같은 쓰기 |
| `progress.worlds[id].hub_collectibles_bonus`(v0.7.18 — Queen D-120, BUG-0081 Core 0.3.1) | `ProgressionService.pick_collectible` · `ProgressionService.evaluate_achievements_after_load` | 줍기: 지금 목록을 다 모았고 표시가 `true`가 아니면 보너스 + `true` · 불러온 직후: 등록된 월드 중 "다 모았는데 표시 없음"이면 한 번 보충 + `true`(옛 0.3.0 저장이 0.3.1 첫 불러오기에서 한 번 더 받는 것은 받아들임 — D-120 Q-F2-1, 0.3.0은 배포한 적 없음) | 줍기 = 위 줍기와 같은 쓰기 · 보충 = `save_now` 한 번(이유 `collectible_bonus` — 새 업적도 있으면 `achievement`) |
| `stats.play_time_sec` | `ProgressionService.add_play_time` | 메인 메뉴 밖에서 창이 앞에 있고 일시정지가 아닐 때 흐른 초를 셸(App)이 60초마다·종료 때 더한다 — v0.7.16(P6-PR N-PR-09): 시계가 **멈출 때**(메인 메뉴로·일시정지·창 떠남)도 쌓인 정수 초를 더하고 밀리초 나머지는 다음 번으로. 줄지 않는다 | `mark_dirty(&"play_time")` — 따로 쓰지 않고 다음 저장에 함께 |

- **읽기 전용 저장**(§12.5 M-5 · 충돌): 위 셋을 바꾸지 않는다 — 줍기·사기·입기가 결과 코드 `save_read_only`로 끝나고 화면은 그대로 둔다(ARCHITECTURE §5.14.10 PS-6).
- **옛 빌드 보존(R-5)**: Core 0.2.x의 SaveData는 월드 기록 안 모르는 키와 `stats`의 모든 정수·목록 값을 그대로 다시 쓴다 → 0.2.x가 0.3.0 저장을 열고 저장해도 세 필드가 남는다. 견본 = `tests/fixtures/saves/v1/p6_optional_fields.json`(P6-T — 왕복 바이트 보존 시험, M-6). **v0.7.18(Queen D-120)**: 0.3.1의 `hub_collectibles_bonus`도 남는다 — Core 0.2.2가 읽고 다시 써도 지우지 않음(P6-F2 왕복 실측 — `docs/phase-reports/PHASE6_NOTES_F2.md` 4절. 견본 파일은 세 필드 그대로).

**불러올 때의 관대한 읽기(v0.7.2 — Phase 1 SaveData 구현 세부)**: 위 표의 검증 열 그대로이고, 레코드 안에서 빠진 필드는 기본값으로 채운다. `best_blocks`·`best_commands`·`first_cleared_at`·`completed_at` 같은 기록·시각 필드는 int\|null. 모르는 장착 칸은 보존한다(앞으로의 호환). 레코드 키(world_id·NsId)의 형식은 보지 않는다(아래 보존 규칙이 우선). 노드 300을 넘는 초안은 그 초안만 버리고 경고(`draft_too_large`), 초안이 200개를 넘으면 오래된 것부터 버리고 경고(`draft_trimmed`) — 파일 전체를 손상으로 보지 않는다. **선택 필드도 같다(v0.7.17 — Queen D-119 BUG-0085, Core 0.3.1)**: 선택 키 하나(예: `hub_collectibles` · `stats`의 P6 키)의 값이 깨졌으면 그 키만 버리고 WARN — 저장 전체를 손상으로 보지 않는다(아이가 새 저장을 보는 일 없음). 누적 통계(`stats.play_time_sec` 등 더해 가는 정수 stat)는 **2,147,483,647**(§1.3 int 상한 = 2^31−1)에서 멈춘다(쓰기 실패 대신 고정 — v0.7.18 D-120). **키마다(v0.7.18 — Queen D-120, Core 0.3.1 구현)**: 월드 `module_version_seen` = SemVer · null이 아니면 버림 · `hub_collectibles` · 스테이지 `coins_collected` · `process_stamps` = 목록이 아니면 버림, 맞지 않는 원소(문자열 아님 · 도장 값 목록 밖) · 중복은 빼고 읽음 · `hub_collectibles_bonus` = bool이 아니면 버림 · `stats.<키>` = 0 이상 정수 · 목록이 아니면 버림, int 상한을 넘는 정수는 상한으로 고쳐 읽음. 버리거나 고칠 때마다 경고 `save_optional_repaired`(필드 경로와 함께 WARN). 필수 필드 · 옛 규칙(지갑 · XP · 장착 · 별 · 닉네임 …)은 그대로 `save_invalid`.

**보존 규칙**: 현재 설치에 없는 모듈의 진행·초안·꾸미기 항목도 **지우지 않는다**(모듈을 다시 넣으면 돌아온다 — 원문 Phase 5 "기존 월드 영향 없음"). 알 수 없는 최상위 키도 그대로 다시 쓴다(R-5).

### 12.4 Settings v1 (`boko.settings`)

```json
{
  "format": "boko.settings",
  "schema_version": 1,
  "locale": "ko",
  "audio": { "master": 0.8, "music": 0.6, "sfx": 0.8, "voice": 0.8, "mute_when_unfocused": true },
  "display": { "window_mode": "windowed", "vsync": true, "max_fps": 60, "ui_scale_auto": true, "ui_scale": 1.0, "quality_auto": true, "quality": "low" },
  "accessibility": { "reduce_motion": false, "text_size": "normal", "high_contrast": false,
                     "color_patterns": false, "read_aloud": false, "sticky_drag": false },
  "gameplay": { "execution_speed": 1.0, "show_step_numbers": true, "auto_pause_on_focus_loss": true, "offer_hints_after_failures": 2,
                "allow_camera_rotate": false, "show_trail": true },
  "parental": { "break_reminder_min": 0, "check_updates": true }
}
```

| 필드 | 타입 | 기본값 | 검증 |
|---|---|---|---|
| `locale` | locale | OS 언어가 `ko`면 `ko`, 아니면 `en` | 지원 로케일 |
| `audio.*` (master/music/sfx/voice) | number | 0.8/0.6/0.8/0.8 | 0.0~1.0 |
| `audio.mute_when_unfocused` | bool | true | |
| `display.window_mode` | Enum{`windowed`,`fullscreen`,`exclusive_fullscreen`} | `windowed` | |
| `display.vsync` | bool | true | |
| `display.max_fps` | int | 60 | 0(무제한) 또는 30~240 |
| `display.ui_scale_auto` | bool | **true** | true면 `ui_scale`을 무시하고 **자동 배율** `clamp(1 / min(창W/1920, 창H/1080), 1.0, 1.5)`을 루트 `content_scale_factor`로 쓴다 — 1280×720 창에서도 64 px 버튼이 실제 64 px(D-036, UI_UX_SPEC §4.2, ADR-0020). 편집기 보조 대상(삽입 지점·숫자 칩 등)의 히트 하한 48 px은 UI_UX_SPEC |
| `display.ui_scale` | number | 1.0 | **1.0~1.5**(D-017 UI 배율 — 수동일 때만 쓰임. **하한 1.0, D-036**). 화면 선택지는 1.0·1.25·1.5(+ "자동"). 수동 값은 자동 배율보다 작게 만들 수 없다: 실제 배율 = `max(자동 배율, ui_scale)` → 지원 해상도(≥ 1280×720)에서 버튼이 늘 실제 64 px 이상(64 px = 1080p 기준 논리 px), 최대 1.5라 논리 화면은 늘 ≥ 1280×720. 범위 밖 값(예: v0.2 이전 0.75)은 읽을 때 1.0으로 자른다 |
| `display.quality_auto` | bool | **true** | (0.5.0 — D-194) true면 `quality`를 무시하고 그래픽 칩을 보고 고른다(PERFORMANCE_PLAN §6). 화질을 직접 고르면(같은 값이라도) false. **이 키가 없는 옛 설정**: `quality`가 `medium`·`high`면 false(고른 것을 지킴), 그 밖 true. `schema_version`은 그대로 1(더한 키 — 옛 앱은 모르는 키로 지킨다) |
| `display.quality` | Enum{`low`,`medium`,`high`} | `low`(자동이 꺼졌을 때만 쓰임) | 값마다의 뜻(그림자·`render_scale`·MSAA 등)은 **PERFORMANCE_PLAN §6**이 정본 |
| `accessibility.reduce_motion` | bool | false | |
| `accessibility.text_size` | Enum{`normal`,`large`} | `normal` | `large` = 글자 ×1.2 |
| `accessibility.high_contrast` | bool | false | |
| `accessibility.color_patterns` | bool | false | 색각 보조 무늬(블록 왼쪽 띠·목표 칩, UI_UX_SPEC §7.2·§8) |
| `accessibility.read_aloud` | bool | false | (Could, REQ-UI-809) OS 음성으로 읽어 주기 — 오프라인, 음량은 `audio.voice`. OS 음성이 없으면 설정 항목을 숨긴다(UI_UX_SPEC U-UX-14) |
| `accessibility.sticky_drag` | bool | false | (Could) 클릭으로 집고 클릭으로 놓기 — 누른 채 끌기가 어려운 아이·터치패드 |
| `gameplay.execution_speed` | number | 1.0 | 0.5~3.0(퍼즐 토글은 0.5·1·2, 3배속은 설정에서만 — GAME_DESIGN·UI_UX_SPEC U-UX-05) |
| `gameplay.show_step_numbers` | bool | true | 실행 순서 번호 표시(원문 §5.3) |
| `gameplay.auto_pause_on_focus_loss` | bool | true | |
| `gameplay.offer_hints_after_failures` | int | 2 | 0(끔)~5. 연속 실패 n회 뒤 힌트 버튼 강조(자동으로 열지 않음) |
| `gameplay.allow_camera_rotate` | bool | **false** | 퍼즐 보드 90° 돌려 보기 버튼 표시(기본 숨김 — 좌우 회전 학습 혼동 방지, GAME_DESIGN §4.2.2·UI_UX_SPEC §4.7) |
| `gameplay.show_trail` | bool | true | 보드 발자국(지나간 길) 표시 |
| `parental.break_reminder_min` | int | 0 | (Could, REQ-SAFE-803) 쉬어 가기 카드 간격(분): 0 = 끔, 20·30·45. 강제 종료 아님, 퍼즐 실행 중엔 미룸. 보호자 공간에서만 바꾼다 |
| `parental.check_updates` | bool | true | (0.6.0 — ADR-0033) 켤 때 새 버전이 있는지 인터넷으로 확인. 보호자 공간에서만 바꾼다. 컴퓨터에 하나 |

선택 필드 추가(위 v0.3 항목 전부)는 `schema_version`을 올리지 않는다 — 없는 필드는 기본값으로 채운다(§12.5 M-1).

설정 파일이 없거나 손상되면 기본값으로 시작하고 진행 저장(slot)에는 영향이 없다(파일을 나눈 이유).

**읽기 세부(v0.7.2 — Phase 1 SettingsService 구현, 위 규칙의 정확화)**: `settings.json` → (`settings.json`이 **없을 때만** `.tmp` — 원자적 쓰기 5단계 중단 흔적) → 기본값. 손상이면 `.bak`으로 내려가지 않고 기본값으로 시작하며, 읽지 못한 파일은 `settings.corrupt-<그 파일의 수정 시각>.json`으로 보관한다(SettingsService 생성자에 시계가 없다 — ARCHITECTURE §5.14.8). 필드 하나가 틀리면 **그 필드만** 기본값(WARN `setting_reset`), `display.ui_scale`만 범위로 자른다(`setting_clamped`). 손상·마이그레이션·`.tmp` 복구 뒤에는 정상 파일로 다시 쓴다. 더 새 버전이 쓴 파일(M-5 ← M-8)은 읽기 전용 — 바꾼 값은 메모리에만. 읽으려던 파일(`settings.json`, 없으면 `.tmp`)이 있는데 **열리지 않으면**(I/O 오류 — 손상이 아니다, v0.7.3 수정 라운드 C-2) 기본값을 메모리에서만 쓰고 그 실행엔 설정 파일을 쓰지 않는다(보관·다시 쓰기·바꾼 값 저장 0, WARN `settings_unavailable` 1회 — ARCHITECTURE §5.14.8).

### 12.5 버전·마이그레이션 규칙

| # | 규칙 |
|---|---|
| M-1 | `schema_version`은 정수이며 **형식을 깨는 변경**(필드 이름·의미·구조 변경, 필수 필드 추가)마다 1 올린다. 선택 필드 추가는 버전을 올리지 않는다(기본값으로 채움) |
| M-2 | 마이그레이션은 `SaveMigrator`(도메인)의 **순수 함수 사슬**이다: `migrate_1_to_2(data: Dictionary) -> Dictionary`, `migrate_2_to_3` … 읽은 버전부터 현재까지 차례로 적용 |
| M-3 | 각 단계 함수는 I/O·시간·난수를 쓰지 않는다. 시각이 필요하면 인수로 받는다 |
| M-4 | 마이그레이션 전 원본을 `slot_1.v<old>.premigrate.bak`로 보관(가장 최근 1개). 마이그레이션 결과를 검증(§12.3)한 뒤에만 원자적 쓰기. 이 쓰기는 SaveManager가 **PRIMARY를 읽은 직후 기억한 지문**으로 하고, 성공하면 **그 결과의 지문을 다시 기억**해 이어지는 일반 저장이 PRIMARY에 쓰이게 한다(v0.7 — ARCHITECTURE §5.14.7 SM-7 ①②, ARCH_REVIEW AR3-202: 지문을 불러오기 끝에만 기억하면 마이그레이션 쓰기가 빈 지문 = "없을 때만 만들기"로 불려 모든 저장이 충돌 사본으로 갔다) |
| M-5 | 파일 버전 > Core가 아는 최대 버전(더 새 게임이 쓴 파일): **덮어쓰지 않는다**. 읽기 전용 모드로 진행하고 아이·보호자에게 "게임을 업데이트해 주세요" 안내 |
| M-6 | 버전마다 `tests/fixtures/saves/v<N>/*.json` 고정 견본을 두고, 모든 견본 → 현재 버전 마이그레이션 테스트를 영구 유지한다 |
| M-7 | 알 수 없는 키 보존(R-5). 마이그레이션이 지운 키는 그 단계 함수가 명시적으로 지운 것만 |
| M-8 | 설정 파일도 같은 규칙(`SettingsMigrator`) |

**손상 복구 순서**(SaveManager): `slot_1.json` 읽기·파싱·검증 → 실패하면 `slot_1.json.tmp`(남아 있고 정상이면) → `slot_1.json.bak` → 모두 실패하면 새 저장으로 시작하고 알린다(보호자에게 해요체 안내, 코드·경로를 아이 화면에 띄우지 않음 — UI_UX_SPEC §10.3). **읽어 봤지만 쓸 수 없던**(크기·파싱·형식·마이그레이션·검증 실패) 사본은 되살렸든 새로 시작했든 **전부** 보관한다 — PRIMARY `slot_1.corrupt-<unix>.json`, TEMP `slot_1.corrupt-<unix>-tmp.json`, BACKUP `slot_1.corrupt-<unix>-bak.json`(되살리기 쓰기가 TEMP를 덮고 옛 BACKUP을 지우기 전에 — v0.7.3 수정 라운드 F-01, Queen D-046 Q-4). 순서상 읽지 않은 사본(앞에서 정상본을 찾음)은 보관 대상이 아니다. **열 수 없는(I/O 오류) 사본은 손상이 아니다**(v0.7.3, Queen D-048 C-2): 순서상 정상본보다 앞에 있는 사본이 있는데 열리지 않으면(또는 PRIMARY 지문을 읽지 못하면) 읽을 수 있는 최선본(없으면 기본값)으로 플레이하되 그 실행은 저장하지 않는다(쓰기·충돌 사본·보관·정리 0, 보호자 안내 `core.ui.notice.save_unavailable` 1회 — ARCHITECTURE §5.14.7 SM-11). 원자적 쓰기 절차는 ADR-0007. `slot_1.reset-<unix>.json`(§12.1)은 복구 후보가 아니다(보호자의 의도적 초기화 기록). `slot_1.conflict-<unix>.json`(v0.5)도 복구 후보가 아니다(두 인스턴스 충돌 — 보호자가 고른다). 보장 범위(v0.5, AR3-012 정확화): 어느 단계에서 끊겨도 **직전 정상 저장 이상**이 남는다 — 단계별 상태는 ARCHITECTURE §5.4 표.

---

## 13. ModuleLoadReport (`boko.module_report`) — 모듈 발견·검증 결과

부팅 때마다 `user://logs/module_report.json`에 쓰고, 디버그 빌드에서는 화면 알림, `tools/module_validator`는 같은 형식을 표준 출력에 JSON으로 낸다. 오류 코드 목록·검사 순서의 상세는 MODULE_SYSTEM(B2).

```json
{
  "format": "boko.module_report",
  "schema_version": 1,
  "core_version": "0.1.0",
  "generated_at": 1795833600,
  "profile": "boot",
  "mode": "set",
  "sources": [ { "source_id": "builtin", "root": "res://modules", "error": null } ],
  "modules": [
    { "module_id": "adventure_island", "source": "builtin", "path": "res://modules/adventure_island",
      "trust_level": "builtin", "module_version": "1.0.0", "status": "loaded", "load_order": 1,
      "issues_truncated": false,
      "issues": [ { "severity": "warning", "code": "LOC_MISSING_KEY", "phase": "boot", "file": "locales/ja.json",
                    "json_path": "$.messages", "line": null,
                    "message": "missing key adventure_island.stage.s03.hint.3 in ja",
                    "details": { "key": "adventure_island.stage.s03.hint.3", "locale": "ja" } } ] },
    { "module_id": "broken_world", "source": "builtin", "path": "res://modules/broken_world",
      "trust_level": "builtin", "module_version": null, "status": "quarantined", "load_order": null,
      "issues_truncated": false,
      "issues": [ { "severity": "error", "code": "MANIFEST_MISSING_FIELD", "phase": "boot", "file": "manifest.json",
                    "json_path": "$.entry_scene", "line": null, "message": "required field missing", "details": {} } ] }
  ]
}
```

(예시: 그 밖 로케일 `ja`의 누락은 경고다. `ko`·`en`의 누락이었다면 신뢰 수준과 무관하게 `severity: error` → 그 모듈은 `quarantined` — §3.1, MODULE_SYSTEM DMP-6.)

| 필드 | 타입 | 설명 |
|---|---|---|
| `profile` | Enum{`boot`,`full`} | 검증 프로필 — 부팅 = BOOT(가벼운 검사, 스크립트·씬 로드 없음), CLI·CI = FULL(같은 코드 + 로드 검사·풀이 가능성, MODULE_SYSTEM §3.2) |
| `mode` | Enum{`single`,`set`} | 모듈 하나만 / 전체 세트 검사 |
| `sources[]` | `{source_id, root, error: string\|null}` | 모듈 소스별 나열 결과(소스 자체를 못 읽으면 `error`) |
| `validator` | `{name, version}` | (CLI 출력에만) 검증기 이름·Core 버전 |
| `modules[].status` | Enum{`loaded`,`quarantined`,`disabled_dependency`} | 격리된 모듈은 월드 목록에서 빠지고 게임은 계속(D-009). 실행 중 진입 실패(`unavailable`)는 `loaded` + 런타임 문제로 표시(MODULE_SYSTEM §1.3) |
| `modules[].load_order` | int\|null | 등록 순서(1부터, 의존성 위상 정렬). 격리·비활성은 null. 보고 정렬 = 등록 순서 → 그다음 격리·비활성을 `module_id` 사전순 |
| `modules[].issues_truncated` | bool | 모듈 하나당 문제 200개 상한을 넘었는가(앞 200개만 남김) |
| `issues[].severity` | Enum{`error`,`warning`} | error가 하나라도 있으면 `quarantined`(자기 오류가 `DEP_FAILED`뿐이면 `disabled_dependency`) |
| `issues[].code` | string | 접두 계열 14개: 공통 스키마 `<F>_*`(F ∈ `MANIFEST`·`WORLD`·`STAGE`·`LOC` — `_BAD_FORMAT`·`_MISSING_FIELD`·`_WRONG_TYPE`·`_NOT_INTEGER`·`_BAD_VALUE`·`_NULL_NOT_ALLOWED`·`_UNKNOWN_FIELD`)와 `MANIFEST_*`, `WORLD_*`, `STAGE_*`, `REF_*`(파일·씬·마커·스크립트 참조), `ID_*`(형식·중복), `DEP_*`, `VERSION_*`, `SECURITY_*`(스크립트·씬·경로 탈출·금지 파일), `LOC_*`, `SIZE_*`, **`JSON_*`**(어휘·파싱 — 중복 키·BOM·깊이), **`FILE_*`**(인벤토리 — 이름·대소문자·예상 밖 파일), **`HOOK_*`**(런타임 훅 — 생성 실패·오류·시간 초과·파사드 거부), **`CORE_*`**(검증기 자신의 결함 — Core 버그로 기록). **개별 코드의 정본은 MODULE_SYSTEM §3.4**(검증 150 + 런타임 5) |
| `issues[].phase` | Enum{`boot`,`entry`,`hook`,`ci`} | 어느 단계에서 났나 — `entry`(월드 진입)·`hook`(훅 생성·호출)은 부팅 뒤 덧붙인 런타임 문제(같은 실행 안 최대 1초에 1회로 묶어 다시 씀) |
| `issues[].file` / `json_path` | string | 모듈 루트 기준 파일, JSONPath 형식 위치 |
| `issues[].line` | int\|null | 사람 기준 **1부터** 센 줄 번호(Godot `JSON.get_error_line()`은 0부터이므로 +1 — A1 실측) |
| `issues[].message` | string | 개발자용 영어 문장(아이에게 보이지 않음 — 그래서 로컬라이즈하지 않는다) |
| `issues[].details` | object | 기계용 값(`expected`·`actual`·`first_line`·`issue_code`·`failure_code` …) — CI 판정(MODULE_SYSTEM §9.5 M4~M6)이 쓴다 |

- `path`는 논리 경로(`res://modules/<id>`, `user://modules/<id>`) — OS 절대 경로·사용자 이름을 쓰지 않는다(개인정보, D-011).
- 위 v0.3 필드는 모두 선택 필드 추가라 `schema_version` 1 유지(M-1).

---

## 14. 스키마 ↔ 도메인 클래스 대응 (Phase 1~3 구현 계약)

모든 도메인 클래스는 `RefCounted`이고 `static func from_dict(d: Dictionary) -> Result` 와 `func to_dict() -> Dictionary` 를 가진다(`Result`는 ARCHITECTURE §5.1). JSON 텍스트 ↔ Dictionary 변환은 도메인 밖(application/infrastructure)에서 한다.

**Phase 1 구현 세부(v0.7.2 — 계약 불변, P1-D)**: 검증은 문제를 **모두** 모아야 하므로 모듈 문서 클래스(`ModuleManifest`·`WorldDefinition`·`StageDefinition`)는 `static func parse(d: Dictionary, issues: Array[SchemaIssue], …)`를 두고 `from_dict()`는 그 감싸개다 — 오류가 있으면 `failure(첫 오류)` + 나머지 문제를 `warnings`(각 `args.severity`로 오류/경고 구별, `args.json_path`·`line`·`details`), 없으면 `success(value)` + 경고(`SchemaIssue.to_result` — MODULE_SYSTEM §5.4). 조회 보조(더하기만): `ModuleManifest.find_script(script_id)`·`required_dependency_ids()`·정적 `stage_file_of(stage_id)`, `WorldDefinition.script_refs()`·`find_mission(id)`·`find_npc(id)`, `StageDefinition.goal_evaluate()`, `ModuleLoadReport.from_records(records, core_version, generated_at, sources = [], profile = &"boot", mode = &"set", max_issues = 200)`·`module_count()`·`count_status(status)`·`get_module(module_id)`·`issue_codes(module_id)`.

| 스키마 | class_name | 파일 (ARCHITECTURE §10 디렉터리) |
|---|---|---|
| §4 BlockDefinition | `BlockDefinition` (+ `BlockInputParam`, `BlockSlotDef`) | `core/domain/coding/block_definition.gd` |
| §4 블록 모음 | `BlockRegistry` | `core/domain/coding/block_registry.gd` |
| §5 Program | `ProgramModel`, `ProgramNode`, `VariableDecl` | `core/domain/coding/program_model.gd`, `program_node.gd` |
| §6 Mechanic | `MechanicDefinition`, `MechanicRegistry`, `CycleSpec` | `core/domain/board/mechanic_definition.gd`, `mechanic_registry.gd` |
| §6.3 TP-8 | `TimedPlatformRule`(정적 순수 함수 `is_solid(params, tick)`·`state_at(params, tick)`·`cycle_lcm(stage)`) | `core/domain/board/rules/timed_platform_rule.gd` |
| §7 Stage | `StageDefinition`, `BoardLayout`, `EntityPlacement`, `GoalDefinition`, `PaletteSpec`, `ExecutionLimits`, `HintDefinition`(§7.8 — `StageSession.request_hint()`의 값, ARCHITECTURE §5.14.5) | `core/domain/stage/*.gd` (`ExecutionLimits`는 `core/domain/coding/`) |
| §8 World | `WorldDefinition`, `NpcDefinition`, `MissionDefinition`, `LearningObjective` (+ v0.7.15 P6 `HubCollectible` — §8.2.2, 구현 P6-PR) | `core/domain/module/*.gd` |
| §8.4 잠금 해제 (v0.7.7 위치 정정 — Queen D-074 단계 0) | `UnlockSpec`, `UnlockCondition` + 평가 `UnlockEvaluator`·`UnlockContext`·`UnlockStatus`(MODULE_SYSTEM §5.5) | `core/domain/progression/*.gd` — 모듈 문서 클래스(`WorldDefinition.unlock`·`StageDefinition.unlock`·`MissionDefinition.unlock`·StateProp `visible_when`)는 원본 Dictionary를 보관하고 읽는 쪽이 `UnlockSpec.from_dict`로 바꾼다 |
| §9 Manifest | `ModuleManifest`, `ModuleDependency`, `ModuleScriptDecl`, `SemVer` | `core/domain/module/`, `core/domain/common/semver.gd` |
| §7.5 목표 상태 | `GoalStatus`(`goal_index`·`type`·`satisfied`·`current`·`required` + **선택 필드 `message_args`**(v0.7.6 — Queen D-066, P3-I N-B14·변경 요청 ②: 못 이뤘을 때 `goals_not_met` 문장 인수 — `reach` → `n`, `collect_all`·`collect_count` → `item`, `deliver` → `item`·`npc`, 값 `item`·`npc` = 메커닉 id. **메모리 전용** — `to_dict`(RunReport·StageResult `goal_status` 원소, §10.8) 꼴 불변, `StageEvaluator.goals_not_met_failure`가 합친다) — `ProgramWorldPort.evaluate_goals()`의 원소, 화면 목표 칩 = 표현 기준 질의 `ExecutionDebugger.get_goal_status()` — v0.7.5 C6-1, CODING_ENGINE §9.6) | `core/domain/stage/goal_status.gd` |
| §10.1 | `Command` | `core/domain/coding/command.gd` |
| §10.2 | `SenseResult` | `core/domain/coding/sense_result.gd` |
| §10.3–10.5 | `SimulationEvent`, `CommandOutcome`, `BoardSnapshot` | `core/domain/board/*.gd` |
| §10.6–10.7 | `FailureInfo`, `ValidationIssue`, 코드 상수 `FailureCodes`·`ValidationCodes`·`SimulationEventTypes` | `core/domain/coding/*.gd`(이벤트 종류 상수는 `core/domain/board/`) |
| §10 공용 변환 (v0.7.5 기록 — Queen D-057 Q-6) | `MsgCodec`(정적 — Cell `[x, z]` ↔ `Vector2i`·정수·null인 선택 필드 빼기·**정규 직렬화 `canonical(v)`** = 키 정렬·정수 그대로의 결정적 문자열. domain은 `JSON` 클래스를 쓸 수 없어 직접 만든다) | `core/domain/coding/msg_codec.gd` |
| §10.8–10.9 | `RunReport`, `TraceEntry`, `StageResult`(+ v0.7.4 평가 입력 `AttemptFacts` — ARCHITECTURE v0.9.5 §5.14.5, 메모리 값 객체) | `core/domain/coding/run_report.gd`, `trace_entry.gd`, `core/domain/stage/stage_result.gd`, `attempt_facts.gd` |
| §11 | `RewardGrant`, `CosmeticDefinition`, `AchievementDefinition`, `XpTable`, `RewardTable`(rewards.json — v0.7.7) + 계산 `RewardCalculator`·입력 `RewardInput`(ARCHITECTURE §6.5 — v0.7.7) | `core/domain/progression/*.gd` |
| §12 | `SaveData`, `SettingsData`, `SaveMigrator`, `SettingsMigrator` | `core/domain/save/*.gd` |
| §13 | `ModuleLoadReport`, `ModuleIssue` | `core/application/module/*.gd` |
| §1.6 · §7.12 · §9.5 Core 데이터 | `AssetKeyTable`, `PresentationPresets`, `ModuleScriptRules` | `core/domain/common/`(값 객체) — 읽기는 `CoreDataLoader`(infrastructure). v0.7.7: 같은 자리에 ModuleValidator 생성자 인수 타입 `CoreCatalogIndex`(MODULE_SYSTEM §5.2 — 공개 API는 P4-M) |

**Phase 3 구현 보조(v0.7.5 기록 — Queen D-057 Q-6, P3 척추 — 계약 불변, 더하기만)**: 값 객체 생성 보조 `FailureInfo.make(code, node_id = "")`·`ValidationIssue.make(code, node_id = "", args = {})`·`VariableDecl.make(variable_id, label_key = "", initial = 0)` · `BlockDefinition.handler_key()`(CODING_ENGINE §2.4 처리기 키) · `PaletteSpec.has_block(block_id)` · `BoardSnapshot.canonical_string()`·`state_key(cycle_lcm)`(§10.5) · `ExecutionLimits` LIM-2 상수·`FIELDS`(§7.11) · `ExecutionLimits.frame_time_cap_ms`(Core 전용 — §7.11, v0.7.5 C6-4). 조회·편집 보조는 CODING_ENGINE §2.2·§3.9(`ProgramModel.get_main()`·`get_functions()`·`get_variables()` 등).

실행 결과(`RunReport`)를 화면 없이 만드는 `HeadlessRunner`는 **application** 계층(`core/application/coding/headless_runner.gd`)이다 — ExecutionController·InstantPresenter·VirtualClock을 조립하므로 domain에 둘 수 없다(ARCHITECTURE §3.2). `InstantPresenter`·`VirtualClock`은 **제품 코드**(제품 대체 구현)이고 Mock(`Fake*`·`InMemory*` …)과 다르다(ARCHITECTURE §4.5, Queen QD-1).

---

## 15. 미결정 사항

| ID | 내용 | 기본안(이 문서가 쓴 값) | 결정 주체 |
|---|---|---|---|
| U-DM-01 | ~~`sense_blocked` 범위~~ → **해소**: 참(`void`·`water`·높이 차 포함) — CODING_ENGINE §8.3 K-1 | — | B1(완료) |
| U-DM-02 | ~~부딪힘 = 실패/경고~~ → **해소**: 비종료 경고 — CODING_ENGINE SIM-M6, D-032 | — | B1·B3(완료) |
| U-DM-03 | ~~`coin` 수집 방식~~ → **해소**: `enter`(자동), 지갑은 엔티티당 1회(§11.1 규칙 8) — CODING_ENGINE §8.6, GAME_DESIGN §7.5 | — | B3(완료) |
| U-DM-04 | ~~보드 최대 크기~~ → **해소**: 스키마 16×16, 콘텐츠 W1 ≤ 8×8·그 밖 ≤ 12×12(D-038, §1.5) | — | B3·B4(완료) |
| U-DM-05 | 칸당 오브젝트 1개 제한 | 1개 | B3(필요하면 A2에 변경 요청) |
| U-DM-06 | 함수 매개변수 | v1 없음(BRIEF §4, CODING_ENGINE U-CE-01) | B1·사용자 |
| U-DM-07 | ~~정수 범위~~ → **해소**: −9999~9999, 나눗셈 없음 — CODING_ENGINE §5.8 K-10 | — | B1(완료) |
| U-DM-08 | ~~힌트·실패의 영향~~ → **해소**: 별 영향 없음, 실패 XP 없음·차감 없음, 끈기 보너스 XP(§11.1 규칙 9) — GAME_DESIGN §12.1, D-038 | — | B3(완료) |
| U-DM-09 | ~~없는 모듈을 가리키는 잠금 조건~~ → **해소**: 부팅 미등록일 때만 충족 간주, 저장 기록 우선(§8.4) — MODULE_SYSTEM §5.5 | — | B2·B3(완료) |
| U-DM-10 | ~~JSON 중복 키 검사 시점~~ → **해소**: 릴리스 builtin 부팅만 생략, 그 밖 항상(§1.2 R-6) — MODULE_SYSTEM §3.5.4, D-034 | — | B2(완료) |
| U-DM-11 | 저장 슬롯(프로필) 여러 개 | **정함(2026-12-26, 0.6.0 — ADR-0031)**: 여섯까지, 비밀번호 없음 | 사용자 |
| U-DM-12 | ~~`goals.evaluate` 기본값~~ → **해소**: `on_program_end` — CODING_ENGINE EC-G4 | — | B1·B3(완료) |
| U-DM-13 | ~~기본 실행 한도 값~~ → **해소**: §7.11(CODING_ENGINE §7.1) | — | B1(완료) |
| U-DM-14 | ~~`repeat_forever` 목표 확인 시점~~ → **해소**: 명령마다 + 반복 머리마다(§7.5) — CODING_ENGINE §5.10 | — | B1(완료) |
| U-DM-15 | Script Hook 종류 목록(v1: `hub_presentation`·`cutscene`·`npc_dialogue`)의 추가·축소 | 3종(MODULE_SYSTEM U-MS-02) | B2·B3·사용자(Q-05) |
| U-DM-16 | ~~모듈 번역 도메인~~ → **해소**: 메인 도메인 + 출처별 `Translation`(§3.1) — MODULE_SYSTEM §7.3, D-034 | — | B2(완료) |
| U-DM-17 | ~~구름 발판 감지 시점~~ → **해소(Queen, BRIEF D-031 갱신)**: `sense_blocked`는 다음 이동이 판정될 틱(`tick + 1`) 기준 — 감지 결과와 다음 이동 결과가 늘 일치. `sense_item`·`sense_goal`은 현재 상태 기준(§6.3 TP-5, §10.2) | — | Queen(완료) |
| U-DM-18 | ~~허브 수집품(바람방울) 스키마~~ → **해소(v0.7.15 — 사용자 D-110·Queen D-111 Q-PB-6·Q-PB-19, P6 단계 0)**: 제안 그대로 `HubSpec.collectibles[{collectible_id, marker, coins}]` + 선택 `visible_when`(§8.2.2 — `marker` = 허브 씬 루트에서 본 노드 경로), 월드 전부 보너스 `rewards.json` `hub_collectibles_complete`(30 — §11), 업적 조건 `hub_collectibles_total`(§11.3), 저장 `progress.worlds[id].hub_collectibles`·`stats.hub_collectibles_total`(§12.3 — 선택 필드, `boko.save` v1 그대로) | — | 사용자·Queen(완료) |
| U-DM-19 | 보드 변형 `StageDefinition.variants`(같은 프로그램이 모든 변형에서 성공) — GAME_DESIGN DM-GD-08 **보류** | v1 범위 밖. v1.1에서 별도 ADR(평가·별점·UI·기준 해답 검증 모두 영향) | 사용자·Queen |
| U-DM-20 | ~~즉시 실행(D-018) 기록~~ → **해소(D-055 OD-15 채택, Queen D-056 C-3 — v0.7.4)**: `RunReport.started_by`에 `instant`, 필드 `exploration: bool`(§10.8 — 평가·`attempts`·`runs_total` 제외) | — | 사용자(완료) |

## 16. 브리프 변경 제안

| # | 제안 | 사유 | 영향 | 상태(v0.3) |
|---|---|---|---|---|
| BP-DM-1 | BRIEF D-012의 키 예시 `adventure_island.stage.01.title` → `adventure_island.stage.s01.title` | 스테이지 local_id를 `s01`로 권장(§2.2) — ID와 키의 마디가 같아져 검색·검증이 쉬움. `01`도 형식상 허용되므로 필수 변경은 아님 | 문서 예시만 | 채택됨(BRIEF D-012 예시 `.s01`) |
| BP-DM-2 | 월드 `unlock`·표시 순서(`map.order`)는 manifest가 아니라 **world.json**에 둔다 | BRIEF 용어집이 "world.json = 잠금 해제 조건 포함"으로 정의. manifest는 신원·버전·호환성·목록만(외부 도구·향후 SDK가 읽는 포장 정보) | B2 MODULE_SYSTEM이 같은 배치를 따라야 함 | 채택됨(D-030) |
| BP-DM-3 | D-008(개정) 보충: Optional Scripts는 **씬에 붙이지 않고** manifest `scripts` + `scripts/` 폴더 + Script Hook으로만 둔다 — builtin 씬도 스크립트 참조 금지 | 씬에 붙은 스크립트는 Node를 상속하므로 D-008 ④(Core 추상 클래스 상속)를 만족할 수 없다. 규칙을 "씬 = 데이터, 동작 = 훅"으로 하나로 하면 검증기가 단순해지고 external 전환 때 씬을 고칠 필요가 없다 | B2, B3(허브 씬 제작 방식) | 채택됨(D-030) |
| BP-DM-4 | 용어집 추가: `ProgramWorldPort`, `CommandPresenterPort`, 실행 세대(generation), `AppServices`, Composition Root, `RunReport`, `StageResult`, `FailureInfo` | 여러 문서가 같은 이름을 써야 함 | 용어집 | 일부 채택(용어집 6개) |
| BP-DM-5 | 메커닉 ID 추가 없음. 단 `coin`은 "자동 수집"(U-DM-03)으로 `sense_item` 대상에서 뺐다 | `sense_item` 의미를 "주워야 하는 것이 여기 있나"로 맞춤 | B1 | v0.3: `timed_platform`(D-031)이 Queen 결정으로 추가됨 — 이 문서가 형식화(§6) |
| BP-DM-6 | 용어집에 Script Hook 종류 이름(`hub_presentation`, `cutscene`, `npc_dialogue`)과 파사드(Facade) 추가 | D-008 개정의 "허용 확장 지점"을 구체 이름으로 고정 | B2·B3 | 일부 채택(용어집 "훅 호스트·파사드") |
| BP-DM-7 (v0.3) | 용어집 추가: **전역 틱**(`tick` — 단위 명령 1개 = 1틱), **파생 상태**(틱에서 계산하는 `cycle` 메커닉 상태), **표현 값 목록**(`presets.json`) | D-031 형식화 뒤 여러 문서가 같은 말을 써야 함 | 용어집 | 제안 |
| BP-DM-8 (v0.3) | D-031 보충: 감지 시점과 다음 이동 판정 시점을 일치시킬 것 | §15 U-DM-17 | B1·B3·B4 | **채택됨**(BRIEF D-031 갱신 — `sense_blocked` = `tick + 1` 기준) |

## 17. 변경 이력

| 날짜 | 버전 | 내용 | 작성 |
|---|---|---|---|
| 2026-11-28 | 0.1 | 최초 작성(Phase 0). 실측 F-1~F-6 반영 | A2 |
| 2026-11-28 | 0.2 | BRIEF 개정 반영: D-008 개정(`optional_scripts` → `scripts` + §9.5 S-1~S-9, world.json 훅 참조 필드), D-027 `repeat_forever`, D-026 차감 없음·best_stars 유지, D-023 URL 필드 금지(R-8)·코인만, Restart(`started_by`), A1 실측(중복 키 별도 검사, `list_directory`, 0 기준 줄 번호), REQ ID 연결 | A2 |
| 2026-11-28 | 0.3 | **Stage B 제안 통합 — 수용 77·기각 0·보류 3**(DM·AR·ADR 합계, 이 문서 대상 수용 47·보류 3, 처리 기록 `docs/_shared/INTEGRATION_LOG_DM_AR.md`). D-031 형식화: 전역 `tick`, `timed_platform`(CycleSpec·파생 상태 `solid`/`gone`·범위 `period` 2~8·`solid_ticks` 1~`period`−1·`phase` 0~`period`−1·`allowed_tiles [void]`·사라지면 `fell_void{vanish}`·무한 반복 열쇠 `tick mod L`, §6.2~§6.4·§7.4·§10). CODING_ENGINE 확정 반영: 실패 코드 16개(`endless_loop`·`internal_error` 추가), 이벤트 16개(`out_of_fuel`·`item_used` 추가, `actor_fell.by_command`·`interacted_nothing.reason`), SenseResult `goals_met`·`tick`, TraceEntry 선택 필드, 한도 10000/300/16/240000(1배속 환산)/200, 검증 코드 34 = 구조 22 + 의미 12, InputParam `text`. MODULE_SYSTEM 반영: 보고 코드 계열 14·필드, 크기 한도(파일 4,096·JSON 깊이 64), `asset_keys` 형식·`module_scene_dependency`, S-1~S-9 검사 시점(부팅은 스크립트 로드 안 함), D-033 인용, ko·en 신뢰 무관 필수, U-DM-09 세부, `module_script_rules.json` 위치, R-7 null 보충. UI_UX_SPEC 반영: Settings(`ui_scale_auto` D-036·`ui_scale` 하한 1.0·접근성 3·`allow_camera_rotate`·`show_trail`·`parental`), `ui_state`, reset 보관 파일, 키 영역 예약, `presets.json`. GAME_DESIGN 반영: 스테이지 코인 엔티티당 1회, 끈기 보너스·내역, `state_props`, `fog_radius`, 레벨 보상·칭호, `visual.socket`, `input_limits`, `for_failure_codes`, `process_stamps`. 보류: 즉시 실행 기록(U-DM-20)·허브 수집품(U-DM-18)·보드 변형(U-DM-19). 미결정 U-DM-01·02·03·04·07·08·09·10·12·13·14·16 해소, U-DM-17(구름 발판 감지 시점)을 올려 Queen 결정으로 해소(`sense_blocked` = `tick + 1` 기준, D-031 갱신). D-036 갱신 반영: `display.ui_scale` 범위 1.0~1.5(하한 1.0), 수동 배율 = max(자동, 수동) | I1(통합) |
| 2026-11-29 | 0.4 | **수정 라운드 1**(Queen `FIX_ROUND_1.md`, 수정자 F6): ① R1-005 — 예시 값 표류 3곳을 값 정본에 맞춤: §4.2 `repeat_times.count.min` 1 → **0**(CODING_ENGINE BD-2·catalog), §11 `xp_levels` 예시 레벨 2 `xp_required` 100 → **16**(GAME_DESIGN §7.3 `8·L·(L−1)`), §8.1 `world_complete` 100/200 → **100/150**(GAME_DESIGN §7.4·W1 world.json). 같은 김에 꾸미기 ID 예시 `cos_leaf_hat` → W1 정본 `cos_hat_leaf`(§2.2·§8.1·§12.2) ② R1-007 — §3.2 예약 영역 추가: `<module_id>.ach.*`·`<module_id>.cos.*`·`<module_id>.npc.<id>.<이름>`(`board_line` 등)·`core.npc.*`·`core.tutorial.*`, 튜토리얼 정본 형식 `<module_id>.tutorial.<stage_local>.<n>` 명시(GAME_DESIGN이 맞춘다) ③ ARCHITECTURE §5.14 API 연동: `progress.last_location.stage_id`(선택 — 이어하기 T3, 버전 불변 M-1), §14 `HintDefinition`, `InstantPresenter`·`VirtualClock` 제품 코드 표기(R2-003·QD-1) ④ **MODULE_SYSTEM DMP-14 수용**(수용 원칙 1 — BRIEF와 모순 없음, 선택 필드 예약·v1 동작 불변): §9.2 `entry_scene` 설명에 향후 external 데이터 허브 `hub_layout`(manifest `schema_version` 2) 예약 한 줄 ⑤ QD-5 — 부록 A REQ 추적표(39행) | F6(수정 라운드 1) |
| 2026-11-29 | 0.5 | **수정 라운드 2 — 독립 아키텍처 검토(R3) 대응**(Queen `FIX_ROUND_2.md`, 수정자 G1): ① **AR3-001**(QD-14) §9.4·§9.5 — 스크립트 없는 씬도 실행 가능한 데이터(method 트랙·Expression·`[connection]`·씬 밖 `NodePath`·허용 목록 밖 타입)를 담을 수 없다(R3 실측), 허용 목록 정본 MODULE_SYSTEM §3.6.2a, §1.1 `boko.module_script_rules`에 선택 키 `scene_rules`(버전 불변) ② **AR3-005**(QD-13) §1.1 새 문서 종류 `boko.instance_lock`(`user://boko.lock/owner.json` — token·pid·started_unix·refreshed_unix), §12.1 `boko.lock/`·`slot_1.conflict-<unix>.json`(복구 후보 아님) ③ **AR3-012** §12.5 보장 문구 "직전 정상 저장 이상" ④ **AR3-004**(QD-12) §10.9 `StageResult.attempt_id`(보상 멱등 키, 메모리 필드) ⑤ **AR3-020** §6.3 TP-7·§10.5 — `state_key()` = 스냅숏 정규 직렬화에서 `tick`만 `tick mod L`로(별도 직렬화 금지), `BoardSnapshot` 완전성 계약. SaveData 스키마 변경 없음(`schema_version` 1 그대로) | G1(수정 라운드 2) |
| 2026-11-29 | 0.6 | **수정 라운드 2-보충 — AR3-101~104**(R3 재검증 `ARCH_REVIEW.md` §6, 수정자 G3 — 이 문서 몫은 문구 보충, 필드·`schema_version` 불변): §9.5 씬 의존 = `ext_resource`의 uid를 먼저 푼 실제 파일, uid ≠ path = `SECURITY_SCENE_UID_MISMATCH`(AR3-101 — MODULE_SYSTEM v0.5 §3.6.2) · §12.1 충돌 사본 — 빈·`absent` 지문 = 없을 때만 만들기, 읽지 않은 실행은 쓰지 않음(AR3-103 — ARCHITECTURE v0.6 SM-10) | G3(수정 라운드 2-보충) |
| 2026-11-29 | 0.7 | **좁은 재검증 V1 대응 — AR3-201~205(V1)**(수정자 G4 — 이 문서 몫 = AR3-202, 문구 보충만, 필드·`schema_version` 불변): §12.5 M-4 — 마이그레이션 쓰기는 PRIMARY를 읽은 직후 기억한 지문으로 하고, 성공하면 그 결과의 지문을 다시 기억해 이어지는 일반 저장이 PRIMARY에 쓰이게 한다(ARCHITECTURE v0.7 §5.14.7 SM-7 ①②). v0.6 글자대로면 빈 지문 = "없을 때만 만들기"로 불려 스키마를 올린 첫 업데이트 뒤 모든 저장이 충돌 사본으로 갔다. 회귀 TEST_PLAN SD-T29 | G4 |
| 2026-11-29 | 0.7.1 | Queen(Phase 1): §1.6 asset_keys 예시 `kind`를 필드 표 값 `mat`으로 정정(예시와 표의 모순, P1-A N-21) — 스키마 불변 | Queen |
| 2026-11-29 | 0.7.2 | **Phase 1 정본 동기화**(병합 코드 대조 — 문구 보충만, 필드·`schema_version` 불변, 근거 `docs/phase-reports/PHASE1_DOCSYNC.md`): §1.3 SemVer 숫자 마디 최대 18자리(N-04) · §3.1 디버그 꺾쇠 `【key】` 표기 정정(N-C05) · §12.3 불러올 때의 관대한 읽기(초안 `draft_too_large`·`draft_trimmed` 등, N-B17) · §12.4 설정 읽기 세부(PRIMARY → 없을 때만 TEMP → 기본값, `settings.corrupt-<mtime>.json`, 필드별 기본값, N-B15) · §14 `parse(d, issues)` + `from_dict` 감싸개·조회 보조(N-D26·N-D28) | P1-F(Queen 배정) |
| 2026-11-29 | 0.7.3 | **Phase 1 수정 라운드 정본 반영**(병합 코드 대조 — 필드·`schema_version` 불변, 근거 `docs/phase-reports/PHASE1_DOCSYNC.md` §4): §12.1 트리 `owner.json`(tmp가 소유 기록일 수 있음, C-3)·`corrupt` 이름 3가지(F-01) · §12.4 설정 파일 열 수 없음 = 기본값 메모리 전용·쓰기 0(C-2) · §12.5 손상 복구 순서 — 읽어 봤지만 못 쓴 사본 전부 보관(되살렸든 새로 시작했든, F-01)·열 수 없는 사본 ≠ 손상 → 저장 안 하는 실행(C-2) · §9.2 `world_file` = 모듈 루트 파일 이름만(A-11 — MODULE_SYSTEM §2.1과 같게) | P1-H(Queen 배정) |
| 2026-12-07 | 0.7.4 | **Phase 3 착수 계약**(Queen D-056 C-3 — `docs/phase-reports/PHASE3_PLAN.md` 부록 C): 즉시 실행 채택(D-055 OD-15)에 따라 §10.8 RunReport `started_by`에 `instant`, 필드 `exploration: bool` · §15 U-DM-20 해소 · §14 `AttemptFacts`(StageEvaluator 입력 — C-5) 줄. 메모리 객체만 — 저장·콘텐츠 `schema_version` 불변 | P3-S(Queen 배정) |
| 2026-12-08 | 0.7.5 | **Queen D-065 — Phase 3 단계 6 정본 맞춤**(반영 P3-L, 근거 `docs/phase-reports/PHASE3_STEP6_BRIEF.md` §2·§3 · `PHASE3_STEP6_INVENTORY.md` W4 — 파일 형식·`schema_version` 불변: 메모리 객체·Core 상수·문구 규칙만). **C6-4** §7.11 Core 전용 필드 `frame_time_cap_ms`(2.0, 0 = 끔 — 스테이지 필드 아님, merge가 core 값을 옮김, headless 0) · **C6-5** §6.3 TP-7 상태 세대 캐시(열쇠 정의 불변) · **C6-1** §14 GoalStatus 행(표현 기준 질의). **Q-6** §10.5 `BoardSnapshot.canonical_string()`·`state_key(cycle_lcm)` · §14 `MsgCodec`·값 객체 생성 보조·`PaletteSpec.has_block`·`BlockDefinition.handler_key` · §7.11 LIM-2 상수 이름·`FIELDS`. **CR-B4** §6.2 메커닉 파라미터 타입(`entity_list`·`item_list`(`values` 필수)·`ns_id`·`loc_key`) · **CR-B5** §6.4 obstacle `interaction` = `{reach: front, rules: []}` · **CR-E2(DM 몫)** §3.2 `core.fail.cheer.*`·`core.validate.cheer` 예약·변형 힌트 키 = 변형 키 + `.hint`, §10.6 같은 규칙 · **Q-E3** §6.3 `sense_goal` `goals_met`은 목표 ≥ 1 · **§10.6 goals_not_met** 인수(`reach` `n` = 맨해튼 거리 — Q6 (a) · `collect_*` `item` — R-β ⑤ · `node_id`·`command_seq` 출처 — CR-G4) · **Q14 (b)** §1.6 `visual` 종류에서 메시 생성기가 없는 모습의 source = Core 스크립트 `res://`(npc·void) + 예 한 줄 | P3-L |
| 2026-12-08 | 0.7.6 | **Queen D-066 — Phase 3 단계 6b 정본 마무리**(반영 P3-K(Queen 배정), 근거 `docs/phase-reports/PHASE3_NOTES_I.md` 변경 요청 ② · `PHASE3_NOTES_N.md` CR-N1 · `PHASE3_NOTES_K.md` — 파일 형식·`schema_version` 불변: 메모리 보조만): §6.2 CycleSpec 보조 `rule_params(params)`(엔티티 params → {period, solid_ticks, phase} — BoardSimulation·StageSession이 같이, R-α A11) · §14 GoalStatus 선택 필드 `message_args`(goals_not_met 문장 인수 — 메모리 전용, `to_dict` 불변, Q6·R-β ⑤ — CE §10.3) · §1.5 보드 크기 행 칸 크기 기준 = UI_UX_SPEC 실측 기준("40 px" 추정 대신 — D-060·D-062, CR-N1) | P3-K(Queen 배정) |
| 2026-12-08 | 0.7.7 | **Phase 4 착수 계약**(Queen D-074 — `docs/phase-reports/PHASE4_PLAN.md` 부록 C·"단계 0 — 계약 목록" 6·8, 반영 P4-S(Queen 배정) — 선택 필드·문구만, 모든 `schema_version` 불변 M-1): §8.2.2 HubSpec 선택 필드 **`props`**(HubProp `marker`·`asset`·`variant`·`collide` — Q-P4-3) · 고정 마커 이름 `RecoveryPoints`·`FallLimit`(없으면 생성 지점·생성 지점 − 4 m) · 모듈 허브 NPC = world.json `npcs[].hub_anchor` 우선(마커 메타는 시험 허브 대체로만) · §3.2 새 블록 카드 선택 키 `<module_id>.stage.<local>.new_block`(Q-P4-17) · §7.12 `presets.json` = 이름 목록, 수치는 코드 상수(Q-P4-12) · §11.1 입력 = `RewardInput`(ARCHITECTURE §6.5) · §14 진행 클래스 위치(§8.4 행 분리 — `UnlockSpec`·`UnlockCondition`·평가 3종 = `core/domain/progression/`, §11 행 `RewardTable`·`RewardCalculator`·`RewardInput`, Core 데이터 행 `CoreCatalogIndex`) | P4-S(Queen 배정) |
| 2026-12-08 | 0.7.8 | Queen D-076(P4-S Q-S9): §11 `xp_levels.json` 칭호 키 예시 `core.ui.title.lv2` → 꼴 `core.ui.rank.<name>.title`(실제 데이터와 같게 — 8자 칭호가 UX-A07 버튼 범주(≤ 6자)에 잡히지 않게). 스키마 불변 | Queen |
| 2026-12-08 | 0.7.9 | Queen D-077(P4-W CR-W2): §8.2.2 HubProp `variant` 꼴(`null`·`"<모양>"`·`"<모양>/<크기>"`)과 `asset` 허용에 늘 도는 효과 `core.fx.*` — 모듈 검증 G7이 같은 꼴로 검사. 스키마 불변 | Queen |
| 2026-12-09 | 0.7.10 | **Phase 4 단계 6 정본 동기화**(반영 P4-FD(Queen 배정) — 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`, 파일 형식·모든 `schema_version` 불변(M-1), 문구·선택 칸만): §7.10 보상 덮어쓰기 = **칸별**(P4-A N-A04 — 미션·월드·업적 보상도) · §8.2.2 고정 마커 **`WindRoadGate`**(Queen D-084 CR-H5 — P4-H N-H09) · §8.3 **locked 미션은 스테이지 완료로 진행하지 않는다**(Queen D-086 RA-08 — 구현 P4-FH) + 수락 없이 깬 available 미션 = accepted(N-A13) · §10.9 StageResult 선택 필드 자리 `gems_collected`·`blocks_used_ids` = **P6**(Queen D-080 Q-A2 — P4는 해당 저장 칸이 빔, 보고서 미구현 표) · §11.1 규칙 10 레벨 보상 = 코인·꾸미기만(N-A05)·Core 꾸미기 지급 기록(D-076 Q-S7) · §12.3 `seen_tips` 값 꼴 `tutorial:<stage_id>`·`step_mode`(N-R08) + **안내 = 본 기록만**(Queen D-086 RB-03 — Q-R1 되돌림) | P4-FD(Queen 배정) |
| 2026-12-11 | 0.7.11 | **Phase 5 착수 계약**(Queen D-094·D-095 — `docs/phase-reports/PHASE5_PLAN.md` "단계 0 — 계약 목록" 1·2·3, 반영 P5-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`, **선택 필드·메모리 필드만 — 모든 `schema_version` 불변(M-1)**): §8.2.2 StateProp 선택 **`hidden_when`**(충족이면 숨김 — 보임 = visible_when 충족 ∧ ¬hidden_when 충족, 둘 중 하나 필수 — Q-P5-6) · §8.2 `completion.finale`(이야기의 마지막 월드 → 끝 화면) · §7.2·§7.8 스테이지 선택 **`solve_together`**(`npc_id` — 함께 풀기, OD-26 · Q-P5-4, 실패 횟수 = 시도 기록) · §11.1 RewardGrant `world_completed`(처음 완료한 월드 — 월드 완료 흐름) · §7.12 `fog_radius` 소비 계약(BoardPresenter — Q-P5-16) · §1.6 Core 0.2.0 자산 키 = GAME_DESIGN §9.8. 검증 코드 새 이름 없음(MODULE_SYSTEM 157 그대로) | P5-S(Queen 배정) |
| 2026-12-12 | 0.7.12 | **Phase 5 단계 1.5 통합 수정 · Core 0.2.0**(Queen D-098 — `docs/phase-reports/PHASE5_STEP15_BRIEF.md`, 반영 P5-I0 — 반영표 `docs/phase-reports/PHASE5_NOTES_I0.md`, **선택 필드·문구만 — 모든 `schema_version` 불변(M-1)**): §7.12 StagePresentation 선택 **`fog_reveal`**(안개 안에서도 그리는 엔티티 id — CR-C3-5) · StagePresentation 모르는 키 = `STAGE_UNKNOWN_FIELD` 경고(R-5 — 코드가 정책과 어긋나 조용히 지나가던 것을 맞춤) · §7.8 `reveal_solution_prefix` 기준 = 첫 **성공** 기준 해답(Q-E2-2) · §7.6 `max_functions` 기본값 = `function_define`이 있을 때만 1(CR-C4-5 · Q-C4-1). 검증 코드 새 이름 없음(MODULE_SYSTEM 157 그대로) | P5-I0 |
| 2026-12-12 | 0.7.13 | **Phase 5 단계 2 키 꼴 동기화**(Queen D-099 Q-CQ-5 — 반영 P5-CQ, 반영표 `docs/phase-reports/PHASE5_NOTES_CQ.md`, **문구만 — 모든 `schema_version` 불변(M-1)**): §3.2 모듈 키 표에 목표 칩 키 꼴 `<module_id>.stage.<local_id>.goal.<name>` 행 (단계 1.5가 UI_UX_SPEC §1.3·text_limits `goal_label`에만 넣어 R1 키 꼴 검사가 콘텐츠 짝 문서의 실제 키를 막던 빈칸) · §7.5 `label_key`에 그 꼴 참조. R1 `check_lockeys.py` `MOD_FORMS` 같은 줄 | P5-CQ |
| 2026-12-12 | 0.7.14 | **Core PATCH 0.2.1**(Queen D-101 — 반영 P5-F1, 반영표 `docs/phase-reports/PHASE5_NOTES_F1.md` CD-1, **문구만 — 모든 `schema_version` 불변(M-1)**): 7.6절 `preset_variables` 행에 열 때의 선언 규칙(빈 프로그램 = 프리셋 · 초안·시작 프로그램에 같은 id가 없으면 더함 · 있으면 그대로) · 처음 값 화면 길 없음(편집 연산만). 검증 코드 새 이름 없음(MODULE_SYSTEM 157 그대로) | P5-F1 |
| 2026-12-13 | 0.7.15 | **Phase 6 착수 계약**(Queen D-111·D-112 — `docs/phase-reports/PHASE6_PLAN.md` "단계 0 — 계약 목록" 1·4·5·14, 반영 P6-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_S.md`, **선택 필드만 — 모든 `schema_version` 불변(M-1), `boko.save` 이전 함수 없음**): §8.2.2 HubSpec 선택 **`collectibles`**(HubCollectible `collectible_id`·`marker`(허브 씬 루트에서 본 노드 경로 — `Bell01`·`WindBellSpots/B1`)·`coins`·선택 `visible_when`, 0~16개) — U-DM-18 해소 · §11 `rewards.json` 선택 `hub_collectibles_complete`(30) · Core 카탈로그 꼴(`cosmetics.json` Core 19 + 모듈 4 = 23 · `achievements.json` Core 21 + 모듈 4 = 25 · `core.ach_gems_all` 44 · `core.ach_bells_all` 32 — Q-PB-19) · §11.1 규칙 11(업적 판정 = 한 함수·한 기록, 판정 때 셋) · 규칙 12(바람방울 보상) · §11.3 조건 `hub_collectibles_total`(12 → 13종) · §12.3 저장 `progress.worlds[id].hub_collectibles`·`stats.hub_collectibles_total`·`stats.play_time_sec` 쓰는 규칙 표 · 읽기 전용 · 옛 빌드 보존(R-5) 견본 이름 · §3.2 Core 꾸미기·업적 키 꼴 행 · §1.6 0.3.0 자산 키 = GAME_DESIGN §9.9. 검증 코드 새 이름 없음(MODULE_SYSTEM 157 그대로) | P6-S |
| 2026-12-13 | 0.7.16 | **Phase 6 단계 1.5 정본 동기화**(Queen D-114·D-115 — `docs/phase-reports/PHASE6_STEP15_BRIEF.md` 5절 1·3·7, 반영 P6-ID(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`, **문구만 — 모든 `schema_version` 불변(M-1), 새 필드·검증 코드 없음**): §8.2.2 HubCollectible 줍는 거리 = 수평 ≤ 0.8 m · 높이 차 0.3~1.8 m(마커 약 1.3 m — Q-C-2) · 런타임 마커 없음·Node3D 아님 = 그 방울만 빼고 월드 연다(N-EX-02) · 분모 = 정의된 수(Q-EX-4) · 줍기 쓰기 실패 = 되돌림(Q-PR-2) · §10.8 `started_by` += `replay`·`exploration` 다시 보여 주기도 참(CR-ED-5 — 메모리 객체) · §11.2 둥근 안경 = `outfit` + `socket: face`(N-PR-03) · §12 `character.equipped` 기본 꾸미기 입기 = 그 칸 null(N-PR-07) · §12.3 `stats.play_time_sec` 멈출 때도 더함(N-PR-09) | P6-ID |
| 2026-12-14 | 0.7.17 | **Phase 6 단계 6 정본 동기화 2**(Queen D-116 · D-119 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 5절, 반영 P6-ID2(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`, **선택 필드 · 문구만 — 모든 `schema_version` 불변(M-1)**): §8.2.2 바람방울 보너스 = 지급 표시로 월드마다 한 번 · 더한 방울로 다시 안 줌 · 뺀 방울로 못 받는 일 없음 · 옛 저장 보충 지급(BUG-0081 — Core 0.3.1) · 줍기 판정은 입력이 켜진 동안만 · 거절은 벗어났다 들어올 때까지 안 물음(N-EX-01) · §11.1 규칙 10 스테이지 밖 업적 XP로는 레벨 보상 없음(N-PR-08 — 지금 영향 없음) · §11.3 「모든 월드」 = 설치된 모든 월드(RA-08 결함 아님) · §12.3 `progress.worlds` 선택 필드 `hub_collectibles_bonus`(BUG-0081) · 관대한 읽기 = 깨진 선택 키만 버리고 WARN · `play_time_sec` 상한 고정(BUG-0085 — Core 0.3.1) | P6-ID2 |
| 2026-12-18 | 0.7.18 | **Phase 6 단계 6 통합 정본 줄**(Queen D-120 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 8절 5, 반영 P6-I1(Queen 배정) — ID2 메모 5절 "I1 확인 요청" 4 · 5 · 7, F2 메모 5절 요청): §3.3 `messages` 값 안 태그 꼴 · 제어 문자 · 양방향 제어 = `LOC_BAD_VALUE`(BUG-0083 — 새 코드 없음) · §12.3 `hub_collectibles_bonus` = bool · "P6 새 선택 필드 — 쓰는 규칙" 표에 그 행(줍기 · 불러온 직후 보충 — BUG-0081, 0.3.0 저장의 한 번 더 지급 = Q-F2-1) · R-5 — 0.2.2가 이 키도 지우지 않음(F2 왕복 실측) · 관대한 읽기 키마다 처리 · 누적 통계 상한 2,147,483,647(BUG-0085). 필드 추가 없음 · 모든 `schema_version` 불변(M-1) | P6-I1 |
| 2026-12-25 | 0.7.19 | **그림 다듬기**(Queen D-194): §12.4 `display.quality_auto`(bool, 기본 참) 더함 · 11절 꾸미기 `icon` = PNG · `visual.color`는 스스로 색을 지닌 메시(정점 색)에는 곱하지 않음. `schema_version` 1 그대로 |

---

## 부록 A. REQ 추적표 (QD-5 — PRD에서 이 문서가 담당인 Must REQ 전부, 39행)

근거 데이터: `docs/_shared/review/r2/out/req_coverage.json`(PRD v0.2 §4·§8.2 담당 열). "주 담당" = PRD 담당 열의 첫 문서, "공동" = 함께 담당. **보강** = R2-011에서 "부분 반영"으로 판정돼 수정 라운드 1에서 내용을 더한 행. 절 번호는 이 문서의 절(다른 문서는 이름을 붙임).

| REQ ID | 요구 | 역할 | Phase | 다루는 절 |
|---|---|---|---|---|
| REQ-BLOCK-027 | 블록 속성 「고유 ID」 | 공동 | P3 | §4.3 `block_id` |
| REQ-BLOCK-039 | 「BlockDefinition」 | 공동 | P3 | §4 · §14 |
| REQ-EXEC-001 | 「ProgramModel」 | 공동 | P3 | §5 · §14 |
| REQ-EXEC-902 | JSON AST | 공동 | P3 | §5 |
| REQ-EXEC-904 | 보드 전역 틱 | 공동 | P3 | §6.2·§6.3(전역 tick) · §10.5 |
| REQ-EXEC-906 | 구름 발판(`timed_platform`) | 공동 | P4 | §6.3(TP-1~TP-8) · §6.4 · §7.4 |
| REQ-WORLD-903 | 기준 해답과 par | 공동 | P4 | §7.9 · §7.7 |
| REQ-MOD-003 | 구성요소 「World Manifest」 | 공동 | P4 | §9 |
| REQ-MOD-004 | 구성요소 「World Metadata」 | 주 담당 | P4 | §8 |
| REQ-MOD-005 | 구성요소 「Stage Definitions」 | 주 담당 | P4 | §7 |
| REQ-MOD-006 | 구성요소 「Stage Scenes」 | 주 담당 | P4 | §7.12(`backdrop_scene`) · §8.2.2 · §9.2 `entry_scene` · §9.4(실행 가능한 데이터 금지 — v0.5, MODULE_SYSTEM §3.6.2a) |
| REQ-MOD-007 | 구성요소 「NPC Definitions」 | 주 담당 | P4 | §8.3 |
| REQ-MOD-008 | 구성요소 「Mission Definitions」(Phase 4 목표 「미션 시스템」) | 주 담당 | P4 | §8.3 |
| REQ-MOD-009 | 구성요소 「Rewards」 | 주 담당 | P4 | §7.10 · §8.1 · §11 |
| REQ-MOD-010 | 구성요소 「Learning Objectives」 | 주 담당 | P4 | §8.5 |
| REQ-MOD-902 | 메커닉 레지스트리 | 주 담당 | P4 | §6 |
| REQ-MOD-906 | 버전 체계 | 공동 | P1 | §1.1 · §9.3 · §12.5 |
| REQ-MOD-909 | 잠금 해제·표시 순서는 world.json | 주 담당 | P4 | §8.2(`unlock`·`map.order`) |
| REQ-SAVE-001 | 로컬 저장 | 주 담당 | P1 | §12.1(v0.5: 단일 인스턴스 잠금 `boko.lock/`·충돌 사본 — QD-13) |
| REQ-SAVE-002 | 저장 항목 「플레이어 설정」 | 주 담당 | P1 | §12.3 표 · §12.4 |
| REQ-SAVE-003 | 저장 항목 「완료한 월드」(Phase 4 목표 「진행률 저장」) | 주 담당 | P4 | §12.3 `progress.worlds` |
| REQ-SAVE-004 | 저장 항목 「완료한 스테이지」(별점·최고 기록 포함) | 주 담당 | P4 | §12.3 `progress.stages` |
| REQ-SAVE-005 | 저장 항목 「획득 보상」 | 주 담당 | P4 | §12.3 `wallet`·`inventory`·`achievements` |
| REQ-SAVE-006 | 저장 항목 「경험치」 | 주 담당 | P4 | §12.3 `xp_total` |
| REQ-SAVE-007 | 저장 항목 「캐릭터 설정」 | 주 담당 | P6 | §12.3 `character` |
| REQ-SAVE-008 | 저장 항목 「진행 중인 미션 상태」 | 주 담당 | P4 | §12.3 `progress.missions`·`last_location`·`drafts` |
| REQ-SAVE-009 | 업데이트 후 호환 | 주 담당 | P1 | §12.5 M-1~M-7 |
| REQ-SAVE-010 | 버전 관리 | 주 담당 | P1 | §12.5 M-1 |
| REQ-SAVE-011 | 마이그레이션 | 주 담당 | P1 | §12.5 M-2~M-6 |
| REQ-SAVE-901 | 저장 형식 | 주 담당 | P1 | §12 · §12.2 |
| REQ-SAVE-902 | 원자적 쓰기와 백업 | 주 담당 | P1 | §12.1 · §12.5 손상 복구 순서(보장 = 직전 정상 저장 이상, 충돌 사본은 복구 후보 아님 — v0.5) · ADR-0007 · ARCHITECTURE §5.4 단계별 실패 상태 |
| REQ-ARCH-005 | 설계 원칙 「데이터 중심 콘텐츠 설계」 | 공동 | P4 | 머리 "정본 규칙" · §14 |
| REQ-ARCH-021 | Core 「SaveManager」 | 공동 | P1 | §12.5 손상 복구 순서(정책 정본) · ARCHITECTURE §5.14.7 |
| REQ-ARCH-902 | 좌표 규약 | 주 담당 | P3 | §1.4 |
| REQ-TEST-007 | Unit Test 「Save Data」 | 공동 | P1 | §12.5 M-6(고정 견본) · §14 |
| REQ-TEST-011 | Integration Test 「Save/Load 연동」 | 공동 | P1 | §12(저장 형식·복구 — TEST_PLAN IT-SL이 사용) |
| REQ-PROC-012 | Phase 0 산출물 「DATA_MODEL.md」(목표 「핵심 도메인 정의」) | 주 담당 | P0 | 이 문서 전체 |
| REQ-SAFE-001 | 규칙 13 「개인정보 수집이나 계정 가입을 기본 필수 기능으로 만들지 않는다」 | 주 담당 | 상시 | §12.3 `profile.nickname`(유일한 개인 항목) |
| REQ-SAFE-905 | 닉네임만 저장 | 주 담당 | P1 | §12.3 `profile.nickname` · §13 경로 규칙 |
| 2026-11-29 | 0.4.1 | Queen: §3.2에 `<module_id>.cutscene.<script_id>.<n>` 영역과 훅 불가 시 그림 카드 자막 대체 규칙(GAME_DESIGN DM-GD-14 수용, U-UX-20 해소 후보) | Queen |
