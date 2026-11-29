# BoKo – Coding Adventure · Phase 0 결과 보고 (STEP 3)

> 작성: Queen(총괄) · 2026-11-29 · 대상: 사용자(승인권자)
> 원문 §18 STEP 3이 요구한 8개 항목(전체 구조 · 핵심 기술 결정 · 주요 아키텍처 · 구현 순서 · 예상 리스크 · 미결정 사항 · 품질 게이트 기준 · Phase 1 착수 가능 여부)을 이 순서로 보고한다.
> **원문 §18 STEP 4에 따라 사용자 승인 전에는 Phase 1을 시작하지 않는다.** 승인 요청 목록은 §9.

---

## 0. 한눈에

| 항목 | 결과 |
|---|---|
| 환경(STEP 1) | 빈 디렉터리 → `git init`(커밋 없음). Godot **4.7.2-stable**(Homebrew cask 재설치 — 앱이 지워져 있었음), 내보내기 템플릿 4.7.2 있음. macOS 27.2 · Apple M4 · 16 GB. Blender 없음. 저사양 PC·Windows·Linux 실기기 없음 |
| 산출물(원문 §13 Phase 0) | PRD · ARCHITECTURE · GAME_DESIGN · CODING_ENGINE · MODULE_SYSTEM · UI_UX_SPEC · PERFORMANCE_PLAN · DATA_MODEL · ADR **28건** + TEST_PLAN · 기술 스파이크 보고서 — 모두 작성(색인 `docs/README.md`) |
| 요구사항 | REQ **498개**(Must 457) · 원문 열거 항목 477/477 대조 · 원문 44개 절 추적 누락 0 |
| 설계 규모 | 블록 30종 · 메커닉 18종 · 월드 4개 · 스테이지 44개(W1 12개 완전 명세) · 모듈 검증 코드 157개 · 테스트 계획 ID 656개(**모두 계획 — 구현·실행 전**) |
| 검증 | 반증 검토 3회(R1 계약 192검사 · R2 원문 반영 · R3 독립 아키텍처 검토) → 수정 2라운드. 결과는 이 보고서 아래 7.3절 |
| Phase 0 게이트 | 5항목 중 3 통과 · 2 **조건부**(사용자 결정 OD-33 하나에 걸림) — §7.2 |
| Phase 1 착수 | **조건부 가능** — 사용자 승인 4가지(§8) |

---

## 1. 프로젝트 전체 구조

저장소 루트 = Godot 프로젝트 루트(`res://`). 확정 트리 전체는 `docs/architecture/ARCHITECTURE.md` §10.1, 원문 §12와 다른 18곳과 사유는 §10.3(사용자 확인 OD-01).

```text
BoKo/
├── project.godot · README.md · CHANGELOG.md
├── addons/            # GdUnit4 6.2.3 (저장소 포함 — ADR-0002), 내보내기 제외
├── core/
│   ├── domain/        # 순수 규칙(Node 없음): coding · board · stage · progression · module · save · localization
│   ├── application/   # 유스케이스·포트: GameManager · SceneManager 계약 · World/Stage/Save/Localization Manager · ExecutionController · HeadlessRunner
│   ├── infrastructure/# 포트 구현: 원자적 저장 · 모듈 소스 · 번역 로더 · ResourceManager · platform(OS 분기 격리) · logging
│   └── data/          # Core 소유 JSON: blocks · mechanics · progression · module_script_rules · presets
├── presentation/      # app(셸·Autoload App·Composition Root) · ui · menus · editor · hud · characters · explore · puzzle · camera · input · audio · procedural · module_hooks · hook_host
├── modules/           # adventure_island · robo_factory · mystery_forest · space_adventure (데이터 중심 Plug & Play)
├── assets/ · localization/{ko,en}/ · tests/{unit,integration,module,performance,support,fixtures} · tools/{module_validator,development,ci}
├── docs/              # (.gdignore) 설계 문서 — 이 보고서
└── build/             # (.gdignore) windows · linux · macos
```

**세계와 게임 구조(GAME_DESIGN)**: 무대는 하늘 위 **블록바람 군도**. 바람이 "일"이 적힌 블록을 실어 나르는 세계라 블록 조립이 숙제가 아니라 세계의 일부다. 탐험 모드(섬 허브를 3D로 걷고 NPC에게 미션을 받음) ↔ 퍼즐 모드(떠 있는 타일 발판 격자 위에서 프로그램이 보코를 움직임). 4개 월드 = 순차(Adventure Island) · 반복(Robo Factory) · 조건(Mystery Forest) · 함수·변수(Space Adventure), 문제 해결(L5)은 각 월드 끝 도전 스테이지 + W4 후반.

---

## 2. 핵심 기술 결정 (ADR — 모두 `Proposed`, Phase 0 승인 시 `Accepted`)

| 결정 | 근거(실측 포함) | ADR |
|---|---|---|
| **Godot 4.7.2-stable 고정, GDScript 정적 타입, Compatibility 렌더러(macOS 기본 opengl3)** | 최신 안정판(4.8은 베타). M4 실측: opengl3가 ANGLE보다 10~20 % 빠름 | 0001 |
| **GdUnit4 6.2.3 + "종료 코드만 믿지 않는" 판정** | 실측: Godot headless는 파싱 오류·`push_error`에도 exit 0, 일부는 끝나지 않음. GUT은 깨진 테스트 파일을 조용히 건너뜀. GdUnit4는 fail-fast 기본값 함정 → `-c` 필수 | 0002·0021·0023 |
| **계층 아키텍처 + 자동 의존 검사**(domain ← application ← infrastructure/presentation, 규칙 R-1~R-17, 경로 풀어서 판정) | 원문 §3.2 Clean Architecture. 상대 경로·`uid://` 우회 실측(R3) → 보강 | 0003 |
| **시뮬레이션 우선**: 퍼즐 결과는 Node 없는 순수 BoardSimulation이 결정적으로 계산, 3D는 이벤트를 애니메이션으로 따라감 | headless 단위 테스트·정확한 실패 원인 설명·기준 해답 자동 검증 | 0004·0012 |
| **프로그램 = JSON AST + 명시적 스택 VM**(재귀·await 없음) | 실행·한 단계·중지·취소·한도·강조를 한 코드로. 시제품 VM headless 16/16 | 0005·0013·0014 |
| **데이터 중심 모듈 + 조건부 Optional Scripts**(builtin·선언·허용 확장 지점 3종·파사드만) / external은 스크립트·실행 가능한 씬 데이터 거부 | 원문 §7 보안 4원칙. 실측: `load()`만 해도 `_static_init` 실행, 스크립트 없는 씬도 method 트랙으로 코드 실행 → 텍스트 검사·허용 목록 | 0006·0015~0017 |
| **저장 = user:// JSON + schema_version 마이그레이션 + 원자적 쓰기 + 단일 인스턴스 잠금·쓰기 충돌 감지** | 원문 §11.1. 두 인스턴스 덮어쓰기(R3) 대응 | 0007 |
| **런타임 Translation 로딩(ko/en JSON)** — 모듈은 import 없이 꽂힘 | 실측 동작 확인. 하드코딩 금지 자동 검사 범위 정본 | 0008·0017 |
| **Autoload는 `App` 하나 + Composition Root** | 테스트 가능성·숨은 전역 상태 방지 | 0009 |
| **절차적 로우폴리 에셋 + 교체 가능한 CharacterRig** | Blender 없음. 최종 마스코트 GLB로 교체 가능(원문 §5.1) | 0010 |
| **퍼즐 화면 3D = 자기 사각형 안의 SubViewport** | 3D·코딩 영역이 구조적으로 겹치지 않음. 실측: `SubViewportContainer(stretch)`는 논리 크기로 렌더 → 직접 계산 | 0020 |
| 씬·리소스 수명 / OS 종속 코드 격리 / 입력 체계 / 배포 형식 / 오류·로깅 | 원문 §16-4 "모든 주요 결정은 ADR"(R2 지적으로 추가) | 0024~0028 |
| 별점·보상 경제 / 학습 곡선·도전 스테이지 / 성능 측정 방법·기준 기기 | GAME_DESIGN·PERFORMANCE_PLAN | 0018·0019·0022 |

---

## 3. 주요 아키텍처

```text
[Block Editor(presentation)] ──편집 연산──▶ ProgramModel(AST) ──▶ ProgramValidator
        ▲ 강조·실행 순서                                               │
        │                                                             ▼
 ExecutionDebugger ◀── ExecutionController(상태 기계·실행 세대·한도) ──▶ ProgramInterpreter(스택 VM)
                                   │ Command                               │ sense()
                                   ▼                                       ▼
                         CommandDispatcher ──apply──▶ BoardSimulation(domain, tick·메커닉 18종) ──▶ SimulationEvent
                                   │ play(events) / 완료 대기                       │
                                   ▼                                             ▼
                     CommandPresenterPort ──▶ BoardPresenter·CharacterRig(3D)   StageEvaluator·StarRater → 저장
```

- 원문 §4.1 흐름(Block Editor → Program Model → Validator → Interpreter → Command Dispatcher → 3D Character Controller)을 그대로 지키고, 블록 UI를 바꿔도 엔진이 영향받지 않는다.
- 원문 §4.1 컴포넌트 전부(Core 13 · Coding Engine 9 · World Module 요소 · UI 화면 10)가 계층·폴더·책임에 매핑돼 있다(ARCHITECTURE §3). Phase 1 매니저 7개의 공개 API 시그니처는 §5.14.
- **실행 안전**: 최대 스텝 10,000 · 명령 300 · 호출 깊이 16 · 시간 240 s(1배속 환산), 무한 반복은 (VM 상태, 보드 상태, `tick mod L`) 반복을 감지해 즉시 멈춤. 일시정지는 GameManager 소유, 목표 달성 즉시 결과 저장(연출 중 종료해도 남음).
- **Plug & Play**: 부팅 시 `res://modules/*/manifest.json` 발견 → 검증(157개 코드: 원문 7항목 + JSON 엄격성 + 보안 + 번역 + 풀이 가능성) → 등록. 잘못된 모듈은 격리하고 게임은 계속. 5번째 월드 예제(`sky_garden`)로 "Core 무수정" 절차를 걸어 보였고 자동 판정 G-1~G-3을 설계.

---

## 4. 구현 순서 (원문 §13 Phase 1~8)

| Phase | 만드는 것 | 게이트 핵심 |
|---|---|---|
| 1 Core Foundation | 프로젝트 뼈대, App·Composition Root, Game/Scene/World/Stage/Resource/Save/Localization Manager, 원자적 저장·마이그레이션, ko/en 런타임 번역, CI 스크립트(`--import` → 스크립트 검사 → 계층 검사 → GdUnit4 → 엔진 밖 판정), GdUnit4 포함 | 실행·씬 전환·저장/불러오기·다국어 전환·자동 테스트(판정 V1~V11) |
| 2 3D Character Adventure | 절차적 보코·NPC 리그(8상태), 탐험 이동·카메라·충돌, 허브 섬 | 이동·충돌·카메라 + 성능 측정 기록(M4, CPU/GPU 지표) |
| 3 Coding Engine | 블록 레지스트리·편집기(드래그+탭)·Validator·스택 VM·실행 제어·디버거·시뮬레이션, 퍼즐 화면 | 단위 테스트 241개 계획분, 실행 중단·초기화·오류 처리, 퍼즐 3D 방식 A/B 측정 |
| 4 First Playable World | Adventure Island 12스테이지, 미션·보상·진행 저장, 오프닝 이야기 | 처음부터 끝까지 플레이, UX 자동 검사 11종 + 독립 점검(+어린이 플레이테스트는 동의 시) |
| 5 World Module Expansion | Robo Factory · Mystery Forest · Space Adventure | 4개 월드 등록·모듈 검증·독립성, Core 무수정 판정 G-1~G-3 |
| 6 Progression & Polish | 업적 24·꾸미기 23·사운드·튜토리얼·힌트 | 전체 흐름·진행 저장·UX·예외 |
| 7 Optimization & QA | 기준 기기 프로파일링·장시간·해상도 | 크래시 0·누수·목표 성능 보고 |
| 8 Release | Windows·Linux·macOS 빌드·패키지·가이드 | 플랫폼별 빌드·실행 |

---

## 5. 예상 리스크 (상위)

| # | 리스크 | 영향 | 완화 |
|---|---|---|---|
| 1 | **저사양 PC·Windows·Linux 실기기가 없다** | P7(성능 달성)·P8(플랫폼 실행) 게이트를 판정할 수 없음 — "판정 불가"는 통과가 아니다 | OD-05·OD-06(기기 마련 또는 VM 인정 여부) — Phase 1 중 답 권장. 기준 기기 정의안(RD-LOW: 2016~18 보급형 노트북, Intel HD/UHD 620급) |
| 2 | 실행·표현·화면 수명의 타이밍 경계(일시정지·전환·결과 연출·종료 겹침) | 멈춤·결과 유실 | QD-11·12로 설계 보강, Phase 3 회귀 테스트(TEST_PLAN §3.17) |
| 3 | 콘텐츠 신뢰 경계(스크립트 없는 씬의 실행 가능한 데이터) | external 모듈·Creator SDK 개방 시 보안 구멍 | 씬 허용 목록·텍스트 검사(QD-14), external은 v1에서 열지 않음 |
| 4 | Compatibility 렌더러에서 GPU 시간 타이머가 0(M4 실측) | 원문 "GPU 사용량 모니터링"을 다른 지표로 재야 함 | 대체 지표 + 확인(OD-32), Windows·Linux는 Phase 2 실측 |
| 5 | 아트 완성도 — Blender 없이 절차적 로우폴리 | "완성도 높은 3D" 기대와 차이 | CharacterRig 교체 구조, CC0 자산 혼용 여부(OD-10), 최종 마스코트 계획(OD-09) |
| 6 | 콘텐츠 설계 잔여 결함 | W3 s05·s07이 앞 월드 전략으로도 풀림, W4 일부 미점검 | Phase 5 재설계 대상으로 기록, 모든 스테이지 기준 해답 자동 검증(D-021) |
| 7 | 어린이 플레이테스트 가능 여부 | "재미·직관·학습 효과"를 확인 못 함 | OD-23 — 못 하면 해당 게이트 항목 "판정 불가"(대리 점검으로 통과시키지 않음) |
| 8 | 다중 작업자 운영 비용 | Phase 0 중 사용량 한도로 4회 중단·재개 | 결과를 파일에 바로 쓰는 규칙으로 손실 0. Phase 1부터는 작업자 수를 줄여 진행 권장 |

---

## 6. 미결정 사항

전체 33개는 `docs/_shared/OPEN_DECISIONS.md`(비개발자도 읽을 수 있게 질문·선택지·권장안·결정하지 않으면 생기는 일·필요 시점). **답하지 않으면 원문이 축소되는 항목은 0개**다(무응답 = 멈춤·판정 불가·원문 그대로).

**Phase 0 승인 때 필요한 것**

| ID | 질문 | 권장안 |
|---|---|---|
| OD-01 | 프로젝트 폴더를 원문 §12 예시 대신 설계 검토 뒤 확정안(18곳 변경, 구성요소 누락 0)으로 | 확정안 승인 |
| OD-02 | Phase 1부터 이 컴퓨터의 git에 커밋해도 되나(원격·외부 CI는?) | 로컬 커밋만 허용 |
| OD-33 | "Core 코드 수정 없이 월드 추가" = 지금 있는 규칙(장치 18·블록 30·목표 7·연출 훅 3) 안에서 만든 월드. 새 장치·블록은 엔진 소규모 업데이트로 본다 | 승인(규칙을 Core가 가져야 결정성·자동 검증·보안 유지) |

**Phase 1 진행 중에 답을 받으면 좋은 것**: OD-03 글꼴(Jua + Pretendard), OD-05 기준 컴퓨터, OD-06 Windows·Linux 기기, OD-23 어린이 플레이테스트.
**그 밖**: 세계관·이름(OD-08), 보코 디자인(OD-09), 스테이지 44개(OD-18), 별점 기준(OD-19) 등은 해당 Phase 전에.

### 6.1 원문과 다르게 설계한 곳 (원문 §18 — 사유·영향을 밝히고 승인받는다)
`docs/PRD.md` §6.2 CHG-01~19. 그중 승인이 필요한 것:
- **CHG-01** 퍼즐 화면 오른쪽 영역: 블록 팔레트·프로그램 영역을 위아래 → **나란히**(보이는 코드 7줄 → 10줄) — OD-13
- **CHG-03** 디렉터리 구조 확정안 — OD-01
- **CHG-12** "판정 불가" 게이트를 사용자가 이름 지정 승인하면 진행(원문 §16-10 완화 성격) — OD-07
- **CHG-13** 60 FPS 판정 경계 58.8(측정 오차 2 %) — OD-29(무응답이면 원문 숫자 그대로)
- **CHG-19** Core 무수정 범위 — OD-33
- 그 밖 "확인 권장": 일시정지 메뉴 "다시 실행", 월드별 독립 실행 = 개발용 런처 + 단독 검증 CLI, 보고형 게이트 해석, GPU 대체 지표(CHG-18) 등

---

## 7. 품질 게이트 기준과 Phase 0 판정

### 7.1 게이트 판정 규칙 (TEST_PLAN §6, ADR-0023)
- 판정 값 4종: **통과 / 불통과 / 판정 불가 / 미실행**. "판정 불가"·"미실행"은 통과가 아니다. 판정 불가 게이트를 둔 채 다음 Phase로 가려면 사용자가 그 항목을 **이름으로 지정해 승인**해야 한다(침묵 ≠ 승인).
- 테스트 통과는 **엔진 밖 판정**(외부 타임아웃 · 새 JUnit XML 1개 · `<failure>/<error>` 0 · testcase 수 ≥ 테스트 함수 수 · 로드 실패 로그 0 · 건너뜀 0 · 결과 신선도)과 "있어야 할 테스트가 있는가"(계획 ID ↔ 테스트 소스 `@test-id` 대조, R1~R5)를 함께 본다.
- Phase별 게이트 41개 각각의 판정 방법·통과 기준·증거 위치·실기기 의존도: TEST_PLAN §6.

### 7.2 Phase 0 게이트 판정 (원문 §13 Phase 0)

| 게이트 | 판정 | 근거 |
|---|---|---|
| ① 핵심 요구사항 누락 없음 | **통과** | PRD REQ 498(원문 열거 477/477, 원문 44절 추적 누락 0). Must 457 중 456이 담당 설계 문서에 개별 인용(남은 1개는 PRD 자기 항목). R2가 찾은 "조용한 축소" 3건(CPU/GPU 모니터링, 플레이테스트 무응답 기본값, ADR 규칙 완화)을 원문대로 복원. 원문과 다른 설계는 CHG-01~19로 공개 |
| ② 아키텍처 검토 완료 | **조건부 통과** | 설계를 쓰지 않은 독립 검토자(R3)가 9항목 체크리스트로 검토(`docs/_shared/review/ARCH_REVIEW.md` §1~5): CRITICAL 0 · MAJOR 6 · MINOR 15 → 수정 라운드 2 → **R3 반증 재검증**(§6: AR3-001·003·004·005 해소 확인, 새 MAJOR AR3-101 — `.tscn` uid가 path보다 우선해 Core 씬이 몰래 실행됨, 실측) → 수정 → **좁은 재검증 V1**(§7: AR3-101 해소 — 변형 견본 12종 Godot 실측 거부). 새 MINOR 5건(AR3-201~205)도 문서에서 처리. **남은 MAJOR = AR3-006 1건 — 사용자 수용 필요(OD-33)** |
| ③ 의존성 방향 명확 | **통과** | ARCHITECTURE §2 계층 규칙 + 자동 검사 R-1~R-17(경로 풀기·허용 목록 방식) |
| ④ 모듈 확장 전략 확정 | **조건부 통과** | MODULE_SYSTEM: manifest 11필드 · 등록 7단계 · 검증 7항목(+보안·엄격 JSON·풀이 가능성) · 보안 4원칙 · 5번째 월드 예제 · Core 무수정 자동 판정. "확정"은 경계 해석 승인(OD-33)에 걸림 |
| ⑤ 테스트 전략 수립 | **통과** | TEST_PLAN: 원문 §14 23항목 매핑(누락 0), 계획 ID 656, CI 파이프라인 C0~C10, 엔진 밖 판정 V1~V11, Phase 0~8 게이트 판정표 |

→ **OD-33을 승인하면 Phase 0 게이트 5항목 모두 통과.**

### 7.3 Phase 0에서 실제로 실행한 검증 (실행하지 않은 것은 통과라고 쓰지 않는다)

| 검증 | 결과 | 재실행 |
|---|---|---|
| 기술 스파이크(Godot 4.7.2 실측 9항목) | 종료 코드·import·렌더(M4)·테스트 프레임워크·PCK 안 JSON·런타임 번역·GDScript 4.7 문법·린트·Linux/Windows 내보내기(실행은 불가) | `docs/architecture/spike/` |
| VM 시제품(headless) | 16/16 | `docs/coding-system/prototype/` |
| W1 기준 해답 Python 임시 검증 | 기준 해답 30개 일치, **237검사 실패 0**(`ALL OK`), par = 탐색으로 확인한 최소, W2~W4 스케치 24개 의도 해답 성공 | `python3 docs/game-design/worlds/sim/verify.py` |
| R1 계약·데이터 일관성(스크립트) | **192/192 통과**(`R1 ALL PASS`, 첫 검토 때 발견 10 → 0). 알려진 예외 1건 = 섬 수집품 필드(사용자 결정 OD-28 대기로 의도적 보류) | `python3 docs/_shared/review/r1/run_all.py` |
| R2 원문 반영(스크립트) | Must 457 중 456 담당 문서 개별 인용(1 = PRD 자기 항목), 아이 문구 길이 위반 0, ADR 28건 필수 절 누락 0 | `python3 docs/_shared/review/r2/run_all.py` |
| 모듈 예제 대조 | 정상 예제 오류 0, 잘못된 예 3개가 기대 코드를 모두 냄 | MODULE_SYSTEM §13.3 |

**아직 실행하지 않은 것**: 게임 코드·자동 테스트 656개(모두 Phase 1 이후 구현), 저사양·Windows·Linux 실측, 어린이 플레이테스트. W1 검증은 Python 임시 시뮬레이터이며 정식 검증은 Phase 4 GdUnit4 테스트다.

---

## 8. Phase 1 착수 가능 여부

**조건부 가능.** 계약(매니저 API·포트·스키마·CI 순서)은 Phase 1을 시작하기에 충분하다(R3 체크리스트 9: 조건부 통과). 시작 전에 사용자로부터 필요한 것:

1. **Phase 0 결과 승인**(이 보고서) — ADR-0001~0028을 `Accepted`로 전환
2. **OD-01** 디렉터리 구조 확정안
3. **OD-02** git 로컬 커밋 허용 여부(현재 저장소에 커밋 0개 — 승인되면 Phase 0 산출물을 첫 커밋으로 남길 것을 권장)
4. **OD-33** Core 무수정 범위(게이트 ② 마지막 조건)

Phase 1 첫 작업(승인 후): 프로젝트 생성·설정 고정값 → GdUnit4 6.2.3 포함 → CI 스크립트(엔진 밖 판정) → App·Composition Root → Save/Localization/Scene/Game Manager 순. Phase 1 게이트를 통과하기 전에는 Phase 2로 가지 않는다.

---

## 9. 사용자에게 요청하는 승인 (STEP 4)

- [ ] Phase 0 산출물 승인 및 ADR 28건 Accepted 전환
- [ ] OD-01 · OD-02 · OD-33 답변
- [ ] 원문과 다른 설계(CHG-01·03·12·13·19 + 확인 권장 항목) 확인 — 한꺼번에 "권장안대로"도 가능
- [ ] (권장, Phase 1 중) OD-03 · OD-05 · OD-06 · OD-23

---

## 부록 — Phase 0 진행 방식

- Queen(총괄) + 작업자 방식: 기술 스파이크 1 · 설계 작성 8 · 통합 2 · 반증 검토 3 · 수정 9 (수정 라운드 1: 7명, 라운드 2: 2명). 모든 작업자는 공통 기준 `docs/_shared/BRIEF.md`(Queen 결정 D-001~D-038, QD-1~15, 용어집, 실측 함정)를 따랐다.
- 진행 기록: `docs/_shared/PHASE0_LOG.md` · 통합 기록: `docs/_shared/INTEGRATION_LOG_DM_AR.md` · 검토: `docs/_shared/review/`(R1·R2·ARCH_REVIEW, 수정 배정 FIX_ROUND_1·2).
- 참고 이미지 3장은 분위기 원칙(밝은 로우폴리·떠 있는 섬·타일 발판·섬 전경 월드맵)만 뽑아 썼고 게임에 넣지 않는다(`docs/reference/moodboard/`).

---

## 10. 승인 기록 (STEP 4 — 2026-11-29)

사용자 답변(Claude Code 질문 창):

| 항목 | 사용자 결정 |
|---|---|
| Phase 0 결과 | **승인 — Phase 1 시작**. ADR-0001~0028 → Accepted, 원문과 다른 설계(PRD §6.2 CHG-01~19)는 권장안대로 |
| OD-01 디렉터리 구조 | **확정안 승인**(ARCHITECTURE §10.1) |
| OD-02 git | **GitHub 원격 저장소까지 사용** — 저장소 이름·공개 여부는 별도 확인 |
| OD-33 Core 무수정 범위 | **승인** — 기존 규칙 어휘 안의 월드 = Core 무수정, 새 규칙(메커닉·블록) = Core MINOR 릴리스 |

→ AR3-006 사용자 수용으로 **Phase 0 게이트 5항목 모두 통과**(①③⑤ 통과, ②④ 조건 충족). Phase 1 착수.

