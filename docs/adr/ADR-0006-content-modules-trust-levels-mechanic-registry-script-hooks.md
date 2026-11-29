# ADR-0006: 데이터 우선 콘텐츠 모듈 · 신뢰 수준 · 메커닉 레지스트리 · 조건부 Optional Scripts(Script Hook)

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A2 아키텍트
- **근거 자료**: BRIEF D-008(개정)·D-009, `DATA_MODEL.md` §1.5·§1.6·§6·§8·§9, `ARCHITECTURE.md` §3.3·§5.5·§5.12·§11.2, `TECH_SPIKE_REPORT.md` §6·§8

## 맥락

- 원문 §7은 Plug & Play 등록 7단계, manifest 11개 필드, 검증 7항목, 보안 원칙 4개("콘텐츠 데이터와 실행 가능한 코드를 구분", "외부 모듈의 스크립트를 무조건 실행하지 않는다", "허용된 인터페이스만 Core와 연결", "잘못된 모듈은 격리")를 요구한다. 원문 §4.1-C의 World Module System 요소에는 **Optional Scripts**가 있다. 원문 §3.2: 월드·스테이지를 추가하려고 Core 코드를 수정하는 구조를 만들지 않는다.
- BRIEF D-008 개정(PRD BP-2): Optional Scripts를 **유지**하되 조건부 실행 — builtin + manifest 선언 + 모듈 안 경로 + Core 허용 확장 지점 추상 클래스 상속(검증기 확인) + Core는 훅 메서드만 호출·제한된 파사드만 전달. 퍼즐 판정 규칙은 메커닉 레지스트리만. external 스크립트·스크립트 포함 씬은 로드조차 하지 않음.
- 실측(A1): `res://modules/*/manifest.json` 나열·읽기가 PCK·내보낸 앱에서도 같다. 내보낸 빌드의 `DirAccess`는 `.import`/`.remap` 이름을 주므로 `ResourceLoader.list_directory()`를 써야 한다. Godot `JSON`은 끝 쉼표·중복 키를 받아 주고 정수를 float로 읽는다. `load(path).new()`는 추상 클래스도 만든다.
- **GDScript에는 샌드박스가 없다.** 로드된 스크립트는 엔진 API 전체(파일·OS·씬 트리)를 부를 수 있다.

## 결정

1. **데이터 우선**: 월드 모듈의 기본은 JSON(manifest·world·stages·locales) + Godot 리소스(씬·메시·텍스처·오디오). 형식 정본은 DATA_MODEL.
2. **규칙은 Core가 소유**: 타일·오브젝트 동작은 `core/data/mechanics/mechanics.json` + `BoardSimulation` 코드(MechanicRegistry). 모듈은 `mechanic_id`로 참조만. 목표 종류·별점·보상 계산도 Core. 새 메커닉은 Core MINOR 변경이며 A2만 ID를 추가.
3. **발견·검증·등록**(D-009): 부팅 때 `ModuleSourcePort`(builtin = `ResModuleSource`)로 나열 → `ModuleValidator`(원문 §7 7항목 + ID·크기·경로 탈출·중복 키·정수·보안) → `DependencyResolver` → `WorldRegistry` 등록 → `module_report.json`. 실패 모듈은 격리하고 게임은 계속.
4. **신뢰 수준**: 출처가 정한다 — `res://modules` = `builtin`, (향후) `user://modules` = `external`. manifest `trust_level`은 선언일 뿐이며 출처보다 높으면 오류(신뢰 상승 금지).
5. **씬은 데이터**: 모듈 씬(`.tscn`/`.scn`)은 trust와 무관하게 Script 리소스를 참조할 수 없다 — **그리고 실행 가능한 데이터도 담을 수 없다**(2026-11-29 개정: AnimationPlayer method 트랙, AnimationTree `advance_expression` 등 Expression 속성, `[connection]` 신호 연결, 씬 루트 밖 `NodePath`, 허용 목록 밖 노드·리소스 타입 — 허용 목록 정본 MODULE_SYSTEM §3.6.2a). 허브 동작은 Core가 **이름 붙은 마커**(world.json `hub.*`, NPC `hub_anchor`)에 붙인다.
6. **Optional Scripts = Script Hook**(DATA_MODEL §9.5, ARCHITECTURE §5.12): manifest `scripts[] = {script_id, hook, path}`. 훅 종류 v1 = `hub_presentation`·`cutscene`·`npc_dialogue`(연출만). 실행 조건 S-1~S-9:
   - S-1 builtin만(external은 `.gd`가 있으면 오류, `load()`하지 않음) · S-2 선언된 것만 · S-3 `scripts/` 안 · S-4 정적 소스 검사(허용 식별자 목록; `load`·파일·OS·씬 트리·리플렉션·`while`·`await` 금지) · S-5 훅 추상 클래스 상속(`get_base_script()` 사슬) · S-6 `is_abstract()==false`·`can_instantiate()` · S-7 world.json 참조 일치 · S-8 Core는 훅 메서드만 부르고 **추상 파사드**(`HubFacade`·`CutsceneFacade`·`DialogueFacade`)만 넘김 · S-9 런타임 오류(Logger 오류 수 비교)나 시간 초과 시 훅을 끄고 기본 연출.
   - 퍼즐 모드에서는 어떤 훅도 부르지 않는다. 파사드에는 판정·진행·저장·보상·씬 전환·파일·네트워크·Node 참조가 없다.
7. **한계 명시**: GDScript 샌드박스가 없으므로 정적 검사(S-4)는 실수를 막을 뿐 의도적 우회(예: 우회 호출 기법)를 완전히 막지 못한다. **builtin 스크립트의 안전은 "게임과 함께 배포·코드 리뷰된 출처"로 보장**한다. 같은 이유로 external 모듈의 스크립트는 샌드박스(또는 동등한 격리)가 생기기 전까지 실행하지 않는다. 이 한계는 PRD·보호자 안내에서 숨기지 않는다.
8. 같은 검증기를 `tools/module_validator/`(headless CLI)로도 돌린다(월드별 단독 검증, Creator SDK 기반).

## 근거

- 데이터 우선 + Core 소유 규칙이면 새 월드 = 디렉터리 추가만으로 Core diff 0(REQ-MOD-013, REQ-ARCH-010).
- 출처 기반 신뢰는 모듈이 스스로를 builtin이라 주장해 권한을 얻는 길을 막는다.
- "씬 = 데이터, 동작 = 훅" 한 규칙이면 검증기가 단순하고, builtin 모듈을 나중에 external로 옮겨도 씬을 고칠 필요가 없다. 씬에 붙는 스크립트는 Node를 상속하므로 D-008 ④(Core 훅 상속)를 만족할 수 없기도 하다.
- 훅·파사드는 "허용된 인터페이스만 Core와 연결"(원문 §7)을 코드 구조로 표현한다. 연출만 열어 두면 퍼즐 공정성(별점·해답 검증)이 스크립트에 흔들리지 않는다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| Optional Scripts를 v1에서 아예 없앰(처음 D-008) | 원문 §4.1-C 요소를 빼는 축소 — PRD BP-2로 Queen이 개정 |
| 모듈 스크립트를 제한 없이 실행 | 원문 §7 "무조건 실행하지 않는다" 위반, 샌드박스 없음 |
| 모듈 씬에 스크립트 허용(builtin만) | Node 상속 스크립트는 훅 계약 밖에서 무엇이든 할 수 있고(`_process`, 트리 접근), 정적 검사 범위가 넓어진다 |
| 규칙(메커닉)을 모듈 데이터로 정의(스크립트 없이 규칙 언어) | 규칙 언어 설계·검증 비용이 크고 v1 메커닉 18종(타일 5 + 오브젝트 13)은 Core로 충분. 향후 확장 ADR |
| 모듈 목록 파일(`modules/_index.json`)을 수동 관리 | "등록만으로 사용"(원문 §7)에 반한다. A1 실측으로 자동 나열이 내보낸 앱에서도 동작 |

## 결과

- 장점: Plug & Play, 격리, 신뢰 상승 차단, 판정 공정성, Creator SDK로 이어지는 스키마·검증기.
- 단점: builtin 스크립트 안전이 리뷰에 의존(위 한계). 훅 3종 밖의 연출은 Core 변경이 필요. 부팅 검증 시간(중복 키 토큰 검사 등)을 측정해야 한다(U-DM-10).
- **"Core 무수정 확장"의 경계(2026-11-29 명시 — ARCH_REVIEW AR3-006)**: 결정 2(규칙은 Core 소유)의 결과로, Core 코드를 고치지 않고 추가할 수 있는 것은 **기존 규칙 어휘 안의 월드**다 — 이미 Core에 있는 메커닉(`mechanics.json` 18종)·블록(`blocks.json` 30종)·목표 종류(7종)·Script Hook 종류(3종)·`tile_style`(`presets.json`)만 쓰는 월드·스테이지·NPC·미션·자산·번역. **새 규칙**(새 메커닉·새 블록 — 예: 얼음 미끄러짐·순간이동·움직이는 발판)은 월드 추가가 아니라 **Core MINOR 릴리스**(mechanics.json·BoardSimulation 판정 순서·`state_key` 정합·감지/실패 카탈로그·EntityView·Core 번역·`since_core`)다. 이 해석은 결정성(D-005)·기준 해답 검증(D-021)·보안(D-008)을 지키는 경계이지만 PRD REQ-ARCH-001 수용 기준 문구와 맞춰야 하므로 **사용자 확인 대기(OPEN_DECISIONS OD-33)**. 값싼 확장(모듈이 기존 프리미티브만 조합한 **파생 메커닉**·같은 처리기의 **블록 별칭**을 데이터로 선언)은 **v1.1 후보 — 별도 ADR**로 기록만 한다(ARCHITECTURE §15 U-AR-20).
- 후속 작업: B2(MODULE_SYSTEM)가 오류 코드·검사 순서·모듈 추가 가이드·fixture 목록 작성, 정적 검사 규칙 파일(`module_script_rules.json`) 확정. B3가 훅 활용 여부(허브 연출·컷신) 결정. Phase 4에 훅 기반 구현, Phase 5에 모듈 독립성·Core diff 0 검사.

## 관련 REQ·문서

- REQ-MOD-001~048·901~906, REQ-ARCH-001·009·010·011, REQ-MODE-902, REQ-SAFE-901·801(파사드·스크립트에 네트워크·외부 링크 없음)
- BRIEF D-008(개정)·D-009·D-023, DATA_MODEL §6·§8·§9, ARCHITECTURE §3.3·§5.5·§5.12·§11.2, TECH_SPIKE_REPORT §6·§8, MODULE_SYSTEM(B2)

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): D-030 — builtin 모듈의 씬·리소스도 스크립트를 참조할 수 없다(씬 = 데이터), 월드 잠금 해제·표시 순서는 `world.json`.
- 개정(2026-11-28): **실측 — 씬·스크립트는 `load()`만 해도 `_static_init` 등 코드가 실행된다**(MODULE_SYSTEM E-1~E-3, BRIEF §8 B2). 따라서 결정 6의 S-5·S-6(상속·추상 검사)은 "부팅 검증"이 아니라 **CI(FULL 프로필, `ModuleProbePort`) + 훅 첫 생성 시(`ModuleScriptLoader`)** 에만 하고, 부팅은 모듈 스크립트·스크립트 가능 씬을 로드하지 않고 텍스트로만 검사한다. 런타임 생성 실패는 모듈 격리가 아니라 **그 훅만 끄고** 기본 연출(`HOOK_LOAD_FAILED`). 정적 검사는 `static`·`_static_init` 금지로 로드 부작용 0(ARCHITECTURE §5.12.3, DATA_MODEL §9.5).
- 개정(2026-11-28): D-033 — 모듈 파일 허용·금지 목록 정본은 MODULE_SYSTEM §2.1. 모듈은 **셰이더·폰트·네이티브 코드를 가져오지 않는다**(재질·폰트는 Core). D-034 — 어휘 검사(중복 키 등)는 CI·external·디버그 부팅에서 항상, 릴리스 builtin 부팅에서만 생략(Phase 8 릴리스 게이트 FULL PASS로 보증).
- 개정(2026-11-28): 대안 표의 "v1 메커닉 17종" → **18종**(타일 5 + 오브젝트 13, D-031 `timed_platform` 추가). 정적 검사 규칙 파일 위치 = `core/data/modules/module_script_rules.json`(훅 기반 경로표 `hook_bases` 포함). 런타임 보완: 파사드 사용량 상한, 훅 호출 500 ms 초과 시 끔(ARCHITECTURE §5.12).
- 개정(2026-11-29, 수정 라운드 1 — 결정 유지): R1-004 — 대안 표 본문에 남아 있던 옛 메커닉 개수를 앞 개정 줄대로 **18종**으로 고쳤다(BRIEF §5·DATA_MODEL §6.4).
- 개정(2026-11-29, 수정 라운드 2 — 결정 유지·범위 강화, Queen QD-14·ARCH_REVIEW AR3-001): **R3 실측(R3-E1·E2, MODULE_SYSTEM E-12)** — 스크립트가 하나도 없는 `.tscn`의 AnimationPlayer method 트랙·AnimationTree `advance_expression`이 씬 밖 `/root/…` 노드 메서드를 호출했다. 결정 5 "씬은 데이터"를 "**실행할 수 없는 데이터**"로 강화: method(call) 트랙·Expression 속성·`[connection]`·씬 루트 밖 `NodePath`·허용 목록 밖 노드·리소스 타입을 builtin·external 모두 거부(새 검증 코드 `SECURITY_SCENE_METHOD_TRACK`·`_EXPRESSION`·`_CONNECTION`·`_PATH_ESCAPE`·`_FORBIDDEN_TYPE`·`_FORBIDDEN_PROPERTY`, 코드 150 → 156). 검사 시점: 텍스트 = 부팅 B*·CI, 바이너리 builtin = CI(로드 후 `SceneState`·`Animation` API — 로드만으로는 트랙·식이 돌지 않음 실측 E-13), **월드 진입 때 인스턴스화 전 재확인**(릴리스 builtin 부팅이 B*를 건너뛰어도 막는 마지막 선), CI는 `--import` 전 엔진 밖 사전 검사(AR3-010). 허용 목록 정본 = MODULE_SYSTEM §3.6.2a(데이터 `module_script_rules.json` `scene_rules`), 회귀 MT-180~MT-188(R3 재현 씬 = MT-180 견본). 결과 절에 "Core 무수정 = 기존 규칙 어휘 안의 월드, 새 규칙 = Core MINOR(OD-33 확인 대기)" 경계를 명시(AR3-006).
- 개정(2026-11-29, 수정 라운드 2-보충 — 결정 유지·검사 보강, ARCH_REVIEW §6 AR3-101·AR3-102): 결정 5 "실행할 수 없는 데이터"의 판정 대상을 **uid를 먼저 푼 실제 파일**로 바꾼다 — Godot는 `ext_resource`의 uid가 풀리면 path를 무시하므로(R3-E4·E5, MODULE_SYSTEM E-14) path만 보던 모듈 의존 검사는 텍스트·의존 목록에 모듈 안 파일만 보이게 하고 Core 씬을 인스턴스해 그 스크립트를 돌리는 길을 남겼다. 새 검증 코드 `SECURITY_SCENE_UID_MISMATCH`(uid ≠ path 또는 풀 수 없는 uid — 부팅 B, `get_dependencies()`의 `"<uid>::<type>::<path>"` + `ResourceUID`로 로드 없이, 코드 156 → 157), FULL·월드 진입 검사는 인스턴스된 하위 씬·가져온 `.glb`까지 **재귀**(`SceneState` — 실제 `resource_path`가 모듈 안인지 + 같은 규칙). external의 `uid=`는 언제나 오류(엔진 uid 표에 없음 — 향후 SDK 포장 도구가 지운다). 모듈 폴더를 복사해 새 월드를 만들면 겹친 uid가 원본·복사본을 서로 가리키므로(E-15) 새 월드 절차에 "uid 끊기" 단계(MODULE_SYSTEM §10.1 1-b, `tools/development/strip_module_uids.py`). AR3-102: 가져온 모델 속은 F·R 재귀 검사만 본다(B·B*는 못 봄 — E-16 `get_dependencies() == []`). 허용 목록에 `Skeleton3D`·`BoneAttachment3D`·`Skin`을 넣는다(리그 있는 소품·움직이는 장식 — 뼈 자세 데이터뿐), 카메라·방향광·`SkeletonModifier3D` 계열·가져오기 이름 접미사 노드는 계속 거부(작성 안내 §10.1 5단계). 회귀 MT-191~MT-194. 정본 MODULE_SYSTEM v0.5 §3.6.2·§3.6.2a.
- 개정(2026-11-29, 좁은 재검증 V1 대응 — 결정 유지·정정, ARCH_REVIEW §7 AR3-201·AR3-203): ① **정정(AR3-203)** — 위 개정 줄의 "겹친 uid가 원본·복사본을 **서로** 가리키므로"는 실측과 다르다. 겹친 uid는 가져오기 스캔 순서상 뒤 경로가 가져가고, **한쪽** 모듈의 참조만 다른 쪽 파일을 가리킨다(어느 쪽인지는 스캔 순서 — V1-E3은 복사본, G3 E-15는 원본). 결론(uid 끊기 단계)은 그대로이고 MODULE_SYSTEM MT-194 기대값을 "정확히 한쪽"으로 고쳤다. ② **Core 자산 복사(AR3-203, V1-E4)** — Core 자산(`res://assets/**` 등)을 모듈로 복사하면 머리 uid가 겹쳐 Core 씬의 참조가 모듈 파일로 넘어간다. 모듈 검증기는 모듈 자신의 의존만 보므로 이 경우를 볼 수 없다 → 같은 uid 끊기를 하고(MODULE_SYSTEM §10.1 1-b), 확인은 CI 계층 검사(ADR-0003 개정 — `uid-duplicate`·Core 씬 `uid-mismatch`, TEST_PLAN LC-T32)가 한다. ③ **글자 변형(AR3-201)** — `ext_resource`의 `path` 칸에 `uid://`를 적은 한 조각 꼴은 언제나 `SECURITY_SCENE_UID_MISMATCH`, 그 밖 글자 변형(상대 path·공백·여러 줄·같은 칸 2개)은 판정 재료가 엔진 출력(`get_dependencies()`)이라 실제 대상으로 판정된다(V1-E1 — 12종 모두 거부, MODULE_SYSTEM MT-195로 고정).
