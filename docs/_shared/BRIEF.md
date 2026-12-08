# BoKo Phase 0 — 공통 브리프 (Queen 결정 · 용어집 · 작업 규칙)

> 모든 Phase 0 작업자가 **작업 전에 끝까지 읽는다.** 요구사항 정본은 `docs/_shared/ORIGINAL_SPEC.md`(수정 금지).
> 이 문서는 Queen(총괄)만 고친다. 바꾸고 싶은 점은 자기 문서의 "브리프 변경 제안" 절에 적는다.
> 작성일 2026-11-28 · 프로젝트 루트 = 저장소 루트 (= Godot 프로젝트 루트)

---

## 1. 환경 조사 결과 (STEP 1, Queen 실측)

| 항목 | 결과 |
|---|---|
| 작업 디렉터리 | 빈 디렉터리였다 (기존 파일 없음) |
| Git | 저장소 없음 → `git init`. **2026-11-29 사용자 결정 OD-02: 커밋 허용 + GitHub 원격 사용**(Phase 0 산출물이 첫 커밋, 기본 브랜치 `main`) |
| Godot | Homebrew cask 기록만 있고 앱이 지워져 있었다 → `brew reinstall --cask godot` → **4.7.2.stable.official.ed1daf0bf** (`/opt/homebrew/bin/godot`) |
| Godot 내보내기 템플릿 | `~/Library/Application Support/Godot/export_templates/4.7.2.stable` 있음 |
| 최신 안정판 | 4.7.2 (2026-08-18). 4.8은 베타(2026-11 기준) |
| 개발 머신 | macOS 27.2 · Apple M4 · RAM 16 GB · arm64 (저사양 기준 기기 아님) |
| 기타 도구 | Python 3.14.6, git 2.54, gh, Homebrew, Xcode CLT. **Blender 없음** |
| 테스트 프레임워크 후보 | GUT 9.7.1 (godot_4_7 브랜치, Godot 4.7.x용) / GdUnit4 — 스파이크로 확정 |
| 알려진 함정 | Godot 4 headless 실행은 스크립트가 실패해도 **exit 0** 으로 끝나는 경우가 보고됨 → 테스트 판정은 종료 코드만 믿지 않는다 (스파이크가 실측) |

## 2. Queen 결정 (D-번호) — 작업자는 이 결정을 전제로 쓴다

| ID | 결정 | 비고 |
|---|---|---|
| D-001 | 엔진 **Godot 4.7.2-stable 고정**, 언어 **GDScript(정적 타입 사용)**, 렌더러 **Compatibility(gl_compatibility)** 를 모든 데스크톱 플랫폼에 적용 | 4.8은 stable + 패치 1회 후 별도 ADR로 평가 |
| D-002 | 저장소 루트 = Godot 프로젝트 루트(원문 §12 구조). `docs/`·`build/`에는 `.gdignore`를 두어 Godot가 가져오지 않게 한다 | `tools/module_validator`는 GDScript이므로 gdignore 하지 않는다 |
| D-003 | 문서는 **한국어 본문 + 영어 식별자**(클래스·ID·JSON 키·파일명). 코드 식별자는 영어 | |
| D-004 | 플레이는 두 모드: **탐험 모드(Explore Mode)** — 월드 섬 허브를 3D로 자유 이동(물리, CharacterBody3D), NPC에게 미션을 받음 / **퍼즐 모드(Puzzle Mode)** — 스테이지 = 격자 보드, 프로그램이 캐릭터를 움직임. 두 모드는 같은 캐릭터 모델·애니메이션 계층(CharacterRig)을 쓴다 | 원문 §2.2 진행 방식 + §5.1 걷기·달리기 + §5.2 블록 |
| D-005 | **시뮬레이션 우선**: 퍼즐 결과는 Node가 없는 순수 도메인 모델(BoardSimulation)이 결정적으로 계산하고, 3D 표현은 그 결과 이벤트를 애니메이션으로 따라간다. 인터프리터는 포트(인터페이스)로만 월드를 본다 → headless 단위 테스트·정확한 실패 원인 설명이 가능 | 원문 흐름 "Interpreter → CommandDispatcher → 3D Character Controller"를 유지: Dispatcher가 명령을 시뮬레이션에 적용하고, 나온 이벤트를 표현 계층에 넘겨 애니메이션 완료를 기다린다 |
| D-006 | 프로그램 = **JSON 직렬화 가능한 AST**. 노드마다 고정 `node_id`(블록 강조 표시용). 블록 ID 는 아래 §4 목록이 기준 | |
| D-007 | 인터프리터 = **명시적 스택 기반 단계 실행 VM**(재귀·await 없음). `step()` 단위로 진행 → 전체 실행·한 단계 실행·중지·취소·한도(최대 스텝·호출 깊이·실행 시간)를 같은 코드로 | |
| D-008 (개정 2026-11-28, PRD BP-2 반영) | 콘텐츠 모듈의 **기본은 데이터**(JSON + Godot 리소스). 게임 규칙(타일·오브젝트 동작, 퍼즐 판정)은 Core의 **메커닉 레지스트리**만 제공하고 모듈은 ID로 참조한다 — 스크립트로 판정 규칙을 바꿀 수 없다. 원문 §4.1-C **Optional Scripts는 유지**하되 "무조건 실행하지 않는다": 실행 조건 = ① `trust_level=builtin`(게임과 함께 배포·검토된 모듈) ② manifest `scripts` 목록에 선언 ③ 모듈 디렉터리 안 경로 ④ Core가 정의한 **허용 확장 지점 추상 클래스**(예: 월드 허브 연출·컷신·NPC 대화 연출 훅)를 상속 — 검증기가 확인 ⑤ Core는 그 훅 메서드만 부르고, 스크립트에는 제한된 파사드 객체만 넘긴다. `external` 모듈(향후 user://)의 스크립트·스크립트 포함 씬은 **실행·로드하지 않는다**(JSON·이미지·모델·오디오만). GDScript에는 샌드박스가 없으므로 builtin 신뢰는 "출처·검토"로 보장한다는 한계를 ADR에 적는다 | 원문 §4.1-C, §7 보안 원칙 4개 |
| D-009 | 모듈 발견 = 부팅 시 `res://modules/*/manifest.json` 스캔 → 검증 → WorldRegistry 등록. 검증 실패 모듈은 격리(목록에서 빠지고 오류 보고)하고 게임은 계속 | "Core 코드 수정 없이 등록" 충족 |
| D-010 | 테스트 프레임워크·exit code 처리 방식은 **스파이크 결과로 ADR-0002에서 확정** | |
| D-011 | 저장 = `user://` 아래 JSON, `schema_version` 정수 + 순차 마이그레이션, 원자적 쓰기(임시 파일 → 교체) + 직전 백업 1개. 개인정보 없음(닉네임만) | |
| D-012 | 다국어 = Godot `TranslationServer` 사용. 원문 텍스트는 `localization/ko/*.json`, `localization/en/*.json`(Core) + 모듈별 `locales/ko.json`·`en.json` → 런타임에 `Translation` 객체로 만들어 등록(모듈은 import 단계 없이 꽂힘). 키는 네임스페이스형: `core.ui.run`, `adventure_island.stage.s01.title` (형식 정본은 DATA_MODEL §3) | 원문 §11.2 |
| D-013 | 폰트 = 한글 지원 OFL 폰트, Phase 1에서 라이선스 확인 후 확정(후보: Jua, Pretendard, NanumSquareRound, Noto Sans KR). 모든 서드파티 자산은 `assets/THIRD_PARTY.md` 대장에 기록 | |
| D-014 | 아트 = BoKo 독자 IP. Blender가 없으므로 v1 3D 자산은 **Godot 안에서 절차적으로 만든 로우폴리**(플랫 셰이딩, 팔레트 색). 캐릭터는 `CharacterRig` 인터페이스 뒤에 두어 최종 마스코트 GLB로 교체 가능. CC0 에셋 팩 사용 여부는 사용자 결정(미결정) | 원문 §5.1 "교체할 수 있도록" |
| D-015 | 참고 이미지 = 분위기 참고만(밝은 로우폴리, 떠 있는 하늘 섬, 타일 발판, 섬 전경 월드맵). `docs/reference/moodboard/README.md` 규칙 준수 | |
| D-016 | 입력 = 마우스+키보드 기본. 버튼은 어린이용 큰 터치 타깃(1080p 기준 최소 64px 권장). 게임패드는 v1 범위 밖(미결정으로 표기) | |
| D-017 | 기준 해상도 1920×1080, 최소 1280×720, `stretch_mode=canvas_items`, `aspect=expand`, 설정에서 UI 배율 | 원문 §9.2 |
| D-018 | 원문 §2.3 "방식 A(블록 조립) + 방식 B(명령 실행)" 해석: A = 프로그램 작성(드래그 또는 탭으로 추가), B = 같은 엔진으로 실행·시각화·실패 원인·수정 후 재실행. **두 방식 모두 동일한 ProgramModel → Interpreter 를 통과**한다. 추가 제안 "즉시 실행(블록 하나를 바로 실행해 보기)"도 같은 엔진(노드 1개짜리 프로그램)으로 — 제안으로 표기, 사용자 확인 대상 | |
| D-019 | 레벨 5(문제 해결)는 새 블록이 아니라 조합 과제 → 각 월드 끝의 **도전 스테이지** + World 4 마지막 구간에 배치하는 안을 기본으로 한다(사용자 확인 대상) | |
| D-020 | 스테이지 수(기본안): 월드당 **10개 내외**(W1은 튜토리얼 포함). GAME_DESIGN이 확정안을 제시, 사용자 확인 대상 | |
| D-021 | 모든 스테이지 JSON에 **기준 해답 프로그램(reference_solutions)과 기준 블록 수(par)** 를 넣는다 → 자동 테스트가 모든 스테이지의 풀이 가능 여부·별점 기준을 검증 | |
| D-022 | 버전: Core 버전 semver(Phase 1 시작 시 `0.1.0`), manifest `minimum_core_version` semver, 저장 `schema_version` 정수 | |
| D-023 | 네트워크 기능 없음(v1). 텔레메트리·광고·계정·**인앱 결제 없음**, 게임 안에서 **외부 링크·브라우저를 열지 않음**. 오프라인 전용 | 원문 §16-11~14, PRD BP-6 |
| D-024 | 요구사항 ID는 PRD가 `REQ-<영역>-<3자리>` 형식으로 정의. 다른 문서는 이 ID를 인용. **번호 대역**: 001~099 원문 · `REQ-PROC-1PN` 품질 게이트(P=Phase) · 8xx PRD 제안(승인 전 Should/Could) · 9xx Queen 결정. ID는 재번호·재사용 금지 (PRD §0.2) | PRD BP-1 |
| D-025 | 좌표 규약: 격자 칸 `cell: Vector2i(x, z)`, x → +X(동), z → +Z(남), 높이 `h: int`. 방향 enum `N,E,S,W`, **N = -Z**(Godot 정면). turn_right = 위에서 볼 때 시계 방향(N→E→S→W). 칸 크기 1 m | |
| D-026 | **실패 압박 완화 기본 원칙**: 실패해도 코인·별·XP 차감 없음, 재시도 무제한, 꾸짖는 문구 없음("아깝다! 다시 해 볼까?" 톤), 실패 직후 정답을 보여 주지 않고 원인 설명 → 힌트 1~3단계 순으로. 성공하면 별 최소 1개 | 원문 §8, PRD BP-8 |
| D-027 | 원문 "Repeat"는 두 해석을 모두 담는다: `repeat_until`(~할 때까지)과 `repeat_forever`(계속 반복 — 목표 달성·실패·실행 한도 중 먼저 오는 것에서 실행 종료). 축소 없이 해석 차이를 해소 | 원문 §5.2 L2, PRD BP-5·I-02 |
| D-028 | 환경 리스크: 저사양 기준 기기·Windows·Linux 실기기가 **현재 없다**(macOS M4만). Linux·Windows 실행 파일 내보내기는 macOS에서 성공(A1 실측)했으나 실행 검증은 불가 → Phase 7·8 게이트 판정에 사용자 기기/VM 결정 필요(미결정). **판정 값은 통과/불통과/판정 불가/미실행 4종이며 "판정 불가"는 통과가 아니다** — 판정 불가 게이트를 둔 채 다음 Phase로 가려면 사용자가 그 게이트를 이름으로 지정해 승인(ADR-0023) | PRD BP-7, B5 |
| D-029 | **유일한 Autoload = `App`**. 나머지 Core 컴포넌트는 `AppServices` 필드 또는 `Main` 셸의 자식 노드이며 씬에는 `setup(services, args)`로 주입. 구체 클래스 생성은 `presentation/app/composition/`(Composition Root) 한 곳 | A2 제안, ADR-0009 |
| D-030 | D-008 보충: **builtin 모듈의 씬(.tscn)도 스크립트를 가질 수 없다** — 씬은 데이터, 동작은 Script Hook으로만. **(개정 11-29, QD-14 — R3 실측: 스크립트 없는 씬도 AnimationPlayer method 트랙·AnimationTree `advance_expression`으로 씬 밖 메서드를 호출) 실행 가능한 데이터도 금지**: method(call) 트랙, Expression 속성, `[connection]` 신호 연결, 씬 루트 밖 NodePath, 허용 목록 밖 노드 타입 — builtin·external 모두 텍스트 검사로 거부. 월드 잠금 해제(`unlock`)·표시 순서는 manifest가 아니라 `world.json`에 둔다 | A2 제안, DATA_MODEL §8·§9 |
| D-031 | **시간 메커닉 추가 — `wait` 블록을 의미 있게**(원문 §5.2 L1 "대기"를 살린다, CODING_ENGINE BP-CE-2): 보드에 전역 `tick`(단위 명령 1개 = 1틱, wait 포함)을 둔다. 새 entity_type **`timed_platform`**(구름 발판: `period`·`solid_ticks`·`phase` 파라미터, `((tick+phase) mod period) < solid_ticks`일 때만 밟을 수 있고 아니면 void와 같다). **감지(`sense_blocked`)는 "지금 앞으로 가면 괜찮나?"를 답하므로 다음 이동이 판정될 틱(`tick+1`) 기준으로 앞 칸을 본다**(U-DM-17 해소 — 감지 결과와 다음 이동 결과가 늘 일치). `sense_item`·`sense_goal`은 현재 상태 기준. 무한 반복 감지 열쇠에 `tick mod 주기`를 넣는다. W1에서 wait를 가르치는 스테이지에 쓴다. **보코가 서 있는 동안 구름이 사라지면 떨어진다**(`fell_void`, 종료 실패 — 틱이 넘어가는 시점에 판정; GAME_DESIGN 제안, 꼼수 풀이 방지). 다른 시간 메커닉은 제안으로 | B1 BP-CE-2, Queen 결정 |
| D-032 | **경고와 실패 구분**: 부딪힘(`blocked`)·너무 높음(`too_high`)·빈손 상호작용·잠긴 문은 **비종료 경고**(보코 제자리, 프로그램 계속). 떨어짐·연료 소진·컨베이어 고리·목표 미달·한도 초과·무한 반복 감지는 **종료 실패** | B1 CODING_ENGINE §8·§10 |
| D-033 | 모듈 파일 허용·금지 목록의 **정본은 MODULE_SYSTEM §2.1**(여기서 다시 적지 않는다). 요지: 데이터·이미지·모델·오디오·스크립트 없는 씬·선언된 Optional Script(D-008 조건)만, **모듈이 셰이더·폰트·네이티브 코드를 들고 오지 않는다** — 재질·폰트는 Core가 제공(저사양 성능·보안·일관성) | B2 제안 |
| D-034 | 모듈 JSON 어휘 검사(중복 키·끝 쉼표·선행 0 숫자)는 CI·external·디버그 부팅에서 항상, **릴리스 builtin 부팅에서만 생략**(PCK 바이트는 CI 검사본과 동일, Phase 8 릴리스 게이트에서 FULL PASS 요구). 모듈 번역은 **메인 TranslationDomain에 출처별 Translation 객체**로 | B2 결정, ADR-0015·0017 |
| D-035 | **문구 톤**: 보코·NPC 대사와 실행 피드백(실패·힌트·격려) = 친근한 반말("아깝다! 다시 해 볼까?"), 화면 버튼·라벨 = 짧은 아이 말(예: Stop → "멈춤", Reset → "처음 자리로", Restart → "다시 실행"), 설정·보호자 공간 = 해요체. **블록 설명(툴팁 `core.block.*.desc`)·학습 가이드 설명문 = 해요체 허용**(실행 피드백이 아닌 설명문, U-CE-16 해소). 실패 표시는 빨강 대신 주황. 정확한 글자 수 상한·용례는 UI_UX_SPEC | B4 BP-UX-1·5 |
| D-036 | **UI 배율 자동**: 기본 `clamp(1/기준배율, 1.0, 1.5)`(1280×720에서도 실제 64 px 버튼), 설정에서 덮어쓰기 — **UI 배율 하한 1.0**(사용자가 1.0 밑으로 내릴 수 없음). 터치 타깃 64 px은 1080p 기준 논리 px이며, 위 규칙으로 지원 해상도(≥1280×720)에서 **실제 화면 픽셀도 64 이상**이 된다. 편집기 보조 대상(작은 핸들 등)의 하한 48 px은 UI_UX_SPEC | B4 BP-UX-2·3 실측 |
| D-037 | **퍼즐 화면 3D 뷰 = 자기 사각형 안의 SubViewport**(TextureRect + 물리 해상도 직접 계산 — `SubViewportContainer(stretch)`는 논리 크기로 렌더하는 함정 실측). 3D와 코딩 영역이 구조적으로 겹치지 않음. Phase 3 저사양 측정에서 10% 이상 불리하면 재검토 | B4 ADR-0020 |
| D-038 | 콘텐츠 기본안(사용자 승인 대상): 세계관 **블록바람 군도(Blockwind Isles)**, 주인공 보코 디자인, 스테이지 **44개**(W1 12 · W2 10 · W3 10 · W4 12), 보드 스키마 최대 16×16·콘텐츠는 W1 8×8, 그 외 12×12. 별점 = ★성공 / ★★ 블록 ≤ par+2 / ★★★ 블록 ≤ par 이고 명령 ≤ par.commands. 힌트·Step·재시도는 별을 깎지 않음. 실패 XP 없음·차감 없음 | GAME_DESIGN, ADR-0018·0019 |
| D-039 | **Phase 0 승인(2026-11-29, 사용자)**: ADR-0001~0028 Accepted, CHG-01~19 권장안, OD-01 확정 디렉터리, OD-02 git 커밋 + GitHub 원격, OD-33 Core 무수정 = 기존 규칙 어휘 안의 월드(새 규칙 = Core MINOR). Phase 1 착수 | `docs/phase-reports/PHASE0_REPORT.md` 10절 |
| D-040 | **Phase 1 중 사용자 결정(2026-11-29)**: 글꼴 Jua(제목·버튼·블록) + Pretendard(본문·숫자) 동봉(OD-03), 기준 저사양 기기 마련(OD-05, Phase 3 전), Windows 실기기 있음 · **Linux 실행 확인은 사용자 지시로 연기**(빌드는 유지, P8 Linux 실행 항목 = 판정 불가·사용자 지정 연기), 어린이 플레이테스트 불가(OD-23 — P4·P6 어린이 확인 항목 판정 불가, 대리 점검 통과 금지) | OPEN_DECISIONS 결정 기록 |
| D-041 | **아직 없는 도구의 판정(Phase 1, P1-A N-15)**: 도구별 도입 Phase(모듈 CLI P4 · i18n_check P1 · scene_perf·asset P2). 도입 전 부재 = `not_applicable`(PASS로 세지 않고 보고서에 이름을 적음, M1~M7·S1은 모듈 0개일 때만), 도입 이후 부재 = FAIL. 원문 §13 P1 게이트를 줄이지 않는다(모듈 CLI는 P4~P5 산출물) | TEST_PLAN v0.6 §4.1 |
| D-042 | **CoreDataLoader R-11 예외(P1-A N-22)**: `core_data_loader.gd`의 `ResourceLoader.list_directory`(변수 인수) 한 기호만 예외 — `load`는 포함 안 함. ARCHITECTURE §5.14.8 포트가 locale별 폴더 나열을 요구하는데 예외가 없던 정본 내부 모순 해소 | ARCHITECTURE v0.8 §2.4·RM-8, `layer_rules.json` |
| D-043 | **Phase 1 정본 표기 정정**: `Result.failure_code` 등 보조 함수(N-03), PS-T03 GdUnit4 키(N-09), LC-T20 통과 예 R-1 기준(N-12), DATA_MODEL asset_keys 예시 `mat`(N-21). 창 모드 W1(`run_ci.sh --windowed`)은 P1-E 담당(IT-SL-04·IT-LO-06), `.ps1` 짝은 TEST_PLAN대로 P8 | ARCHITECTURE v0.8 · TEST_PLAN v0.6 · DATA_MODEL v0.7.1 · PHASE1_PLAN |
| D-044 | **Phase 1 단계 1 결정 요청 처리**: 불러오기 안내 표시 경로 하나(`SaveLoadResult.notice_key`만, 메인 메뉴 뒤 셸이 표시 — 부팅 중 `toast_requested` 안 보냄) · SD-T26 → P1-E · 저장 견본 `tests/fixtures/saves/` · IT-LO-08 = 부분 통과(실제 화면 검사 P1-E가 보강) · 테마 글꼴 Jua → Pretendard 대체 사슬, `allow_system_fallback=false` · EventManager 구독은 메서드 Callable만(람다 금지 실측 확인) · ProgressSnapshot↔ProgressView·JsonCatalogLoader↔StrictJsonScanner 통합은 정리 대상 | `docs/phase-reports/PHASE1_STEP2_BRIEF.md` §1 |
| D-045 | **뒤 Phase 산출물을 전제로 하는 P1 계획 ID**: P1에서는 같은 공개 계약 경로를 테스트 견본 모듈로 실행하는 변형(이름·태그 그대로, 공개 API만, 내부 우회·저장 파일 직접 조작 금지)으로 시험하고 Phase 보고서 "변형 실행" 표에 적는다. 원래 전제가 생기는 Phase에서 원형으로 다시 실행. 변형도 불가능하면 "전제 없음" 보고 | PHASE1_STEP2_BRIEF §1 · TEST_PLAN(P1-F가 기록) |
| D-046 | **정본 동기화 (나) 11건 결정(P1-F `PHASE1_DOCSYNC.md`)**: 코드 수정 = 손상본 보관을 읽지 못한 파일 전부로(정본보다 좁은 구현 = 조용한 축소, Q-4) · 충돌 사본 쓰기 실패 시 그 호출에서 바로 보호자 안내(Q-3) · T10 실패 코드 그대로·`world_unavailable` 확인(Q-9) · `ModuleSourcePort.get_root()` 추가(Q-10) · 토스트 ko 24자(Q-6). 정본 표기 = Q-1·2·5·6·7·8·11 추천안. 처리는 수정 라운드에서 한 번에 | `docs/phase-reports/PHASE1_FIX_LIST.md` |
| D-047 | **gdlint·gdformat은 Phase 1 게이트에 켜지 않는다**: TEST_PLAN T1은 "게이트로 켠 뒤"라는 조건만 있고 켜는 Phase가 없었다(검토 B-13). 도구 사슬을 늘리지 않는 ADR-0003 방향, 정적 타입 경고 = 오류와 계층 검사가 정확성을 맡는다. **P3 착수 때 다시 정한다**(코드량 증가) — 조용히 빼지 않고 결정으로 남긴다 | 검토 `P1_REVIEW_B.md` B-13 |
| D-048 | **Phase 1 수정 라운드 사전 승인 계약 변경 C-1~C-6**: SM-7 ④ 지문 재기억은 디스크 = 내가 쓰려던 바이트일 때만 · "열 수 없음" ≠ "깨짐" ≠ "충돌"(저장 안 하는 실행 + 보호자 안내) · 잠금 하트비트 일시 실패가 owner.json 없는 상태를 남기지 않음·해제 시 잠금 폴더 안 파일 전부 삭제 · R-18/R-19 정적 검사 강화 · `--phase N` 게이트는 커밋된 깨끗한 트리에서만 PASS · `ModuleSourcePort.get_root()` 구현 | `docs/phase-reports/PHASE1_FIX_ROUND_BRIEF.md` §2 |
| D-049 | **Phase 1 승인(2026-11-29, 사용자)**: Phase 1 결과 승인 → Phase 2 시작. 변형 실행 5건(D-045)·M1~M7·S1 "해당 없음"(D-041) 수용. OD-20 공식 영어 슬로건 = "Build with code, learn through adventure!"(영어 화면에서도 표시) | `docs/phase-reports/PHASE1_REPORT.md` 10절 |
| D-050 | **Phase 2 착수 사용자 결정(2026-11-30)**: MAN-P2-02·03(작성자 아닌 사람 수동 점검)은 사용자가 게이트 때 직접 · 기본 효과음 = **CC0 효과음 팩**(ADR-0010 결정 7 해소 — 공식 출처·라이선스 확인·THIRD_PARTY 기록) · 기준 저사양 PC = **Windows**(측정용 Windows 빌드, 공식 내보내기 템플릿 사용) | `docs/phase-reports/PHASE2_PLAN.md` |
| D-051 | **Phase 2 수정 라운드 사전 승인 결정 E-1~E-7**: 카메라는 충돌 지형 안에 절대 들어가지 않음(당김·투명화) · 섬 밖 낙하 = GAME_DESIGN "구름 퐁" · 경사 한계 46° 실제 동작 · medium·high도 low와 같은 색감·그림자 계단 줄임 · 울타리 너머 흰 띠 제거 · 디버그 오버레이가 release·test에 붙지 않음을 App 조립 경로로 시험 · 측정 실행기는 조용한 조건이 안 맞으면 기다리거나 "조건 불충족" 표시 | `docs/phase-reports/PHASE2_FIX_ROUND_BRIEF.md` |
| D-052 | **사용자 결정(2026-12-05) — 수동 점검 → 자동 대리 점검**: 사용자가 PC를 직접 조작할 수 없어 MAN-P2-02·03·효과음 점검의 **객관적으로 잴 수 있는 부분은 자동 봇(창 모드·실제 입력 경로·실제 물리)으로** 확인하고, 사람만 판단할 수 있는 부분(작성자 아닌 사람 조건·멀미/부드러움 체감·소리 어울림)은 "사람 확인 대기" 목록으로 남겨 Phase 2 보고 때 알린다. 자동 점검은 "작성자 아닌 사람" 조건을 채우지 않는다 — REQ-PROC-122·123의 수동 부분은 그 목록이 남아 있는 동안 "사람 확인 대기"로 보고 | `docs/phase-reports/PHASE2_AUTO_CHECK_BRIEF.md` |
| D-053 | **P2-AUTO 결과에 따른 Queen 결정(2026-12-05)**: 탐험 카메라 판정 수치(몸 전체 화면 안·여백 2 % · 카메라↔가슴 ≥ 1.0 m · 가림 ≤ 0.5 s · 한 틱 ≤ 6°, 우선순위 지형 안 금지 > 거리 > 화면 안 > 튐) · 낙하 1.0 s는 낙하 한계부터 · 벽에서 튀어나온 꾸밈도 충돌로 덮음 · **울타리는 못 넘는 경계**(보이지 않는 충돌 2.0 m 이상) · 보코 팔이 벽에 살짝 묻혀 보이는 것은 관례로 수용(깊이 측정·기록, 체감은 사람) · 효과음 피크 −6 dBFS 유지·입력→들림 ≤ 100 ms·앞쪽 약한 구간 ≤ 20 ms · 자동 대리 점검 기록 종류를 TEST_PLAN §7.2에(사람 점검을 대신하지 않음) · 분석기 파이썬 시험을 GdUnit 감싸기로 CI에 · 도구가 기대는 노드 이름은 도구 쪽 목록으로 두고 못 찾으면 실패(P3에 다시 봄) · 결함 D-CAM-1·2·3·D-VIS-1·D-SND-1은 수정 라운드 2(FX3)에서 고치고 자동 점검을 다시 돌린다 | `docs/phase-reports/PHASE2_FIX_ROUND2_BRIEF.md` |
| D-054 | **Phase 2 승인(2026-12-07, 사용자)**: Phase 2 결과 승인 → Phase 3 시작. 게이트 PASS run `20261206T061719Z-dd9728e-v974`. **사람이 직접 볼 항목은 나중에 확인**(이름 지정 승인 — PHASE2_REPORT §7의 1~6: 작성자 아닌 사람의 MAN-P2-02·03 점검 · 카메라 느낌 · 보코 팔이 벽에 묻혀 보임 · 구름 퐁 연출 · 이상한 움직임 · 효과음 느낌. REQ-PROC-122·123의 사람 몫은 "사람 확인 대기"로 남고 통과로 세지 않는다) · Windows 기준 기기 측정도 사람이 하는 일로 나중에(PHASE2_REPORT §8) | `docs/phase-reports/PHASE2_REPORT.md` 10절 |
| D-055 | **Phase 3 착수 사용자 결정(2026-12-07) — 모두 권장안**: OD-13 퍼즐 화면 블록 상자·내 코드 **나란히**(CHG-01 승인) · OD-14 원문 해석·변경 6건 **모두 승인**(CHG-02·08·09·10·11·17) · OD-15 **해 보기·기록하기 넣음**(다시 보여 주기는 P6 여유 시) → 조건부 INST-T01·T02 채택(`tests/plan_decisions.json` `INST: adopted`) · OD-16 함수 **매개변수·재귀 넣지 않음** · OD-17 **Should 전부 + 단축키·움직임 줄이기**(읽어 주기·쉬어 가기는 P6 전에 다시) | `docs/_shared/OPEN_DECISIONS.md` · `docs/phase-reports/PHASE3_PLAN.md` |
| D-056 | **Phase 3 착수 Queen 계약 결정(2026-12-07)**: C-1 SCN-03 이름 칸 `(창 모드)` · C-2 UX-A01~A11 이름 칸 추가(headless는 `tests/integration/ui/`, A03·A09만 `tests/ui/`) · C-3 즉시 실행 계약(`instant_run`·`State.EXPLORED` 맨 뒤·`exploration_goals_reached`·RunReport `exploration`·`started_by=instant`) · C-4 T7 출발에 TEST_SCENE(디버그·시험 프로필 한정), 허브·월드맵 목적지 행은 변형(원형 P4) · C-5 StageEvaluator 입력 = domain `AttemptFacts`, stopped → null · C-6 P3 = StageEvaluator + 실제 StageResult, StarRater 시그니처만(ST-T = P4) · C-7 HeadlessRunner `_init(blocks, mechanics)` · C-8 BoardView(3D)·BoardFrame(화면 사각형) · C-9 SV-2 정본 · C-10 `CELL_SIZE 1.0`·`HEIGHT_STEP 0.5` · C-11 UX-A03 P3·P4 = P4 부분집합 · C-12 ScriptedWorld 목표 기본 없음 · C-13 PS-T08 `assets/**` + 자체 제작 목록 · C-14 PB-T07 C6 100회 · C-15 타임아웃 단계 6 · C-16 주석 · **D-047 재결정: gdlint·gdformat 켜지 않음 유지(P7에 경고 전용 재검토)** · Q-AUTO-2 도구 쪽 이름 목록 + 존재 시험 | `docs/phase-reports/PHASE3_PLAN.md` 부록 C |
| D-057 | **Phase 3 단계 0·1 계약 변경 요청 처리(Queen, 2026-12-07)**: CR-1 `EditOp` = 한 클래스 + `kind` 14종(함수 삭제 = `remove_function`) + 종류별 정적 생성자, CE §3.2 전부가 계약 · CR-2~6·8~17 작업자 제안대로(ProgramChange·DragSource·ConditionExplanation·StepInfo·InstantPresenter `_init(clock)`·BoardPresenterAdapter `_init(presenter)`+BoardPresenter·BoardFrame API·대역 대본 API·MechanicRegistry API) · CR-7 `PuzzleStage.setup(services, args)` 정본 유지(args = `{session}` + 선택 `rig`) · CR-16 `RecordingRig extends FakeRig` · CR-18 StarRater `static rate(stage, result) -> int` 스텁(구현 P4) · 실패한 즉시 실행 = 보통 ENDING → FAILED + `run_concluded(exploration=true)`, ST-2가 건너뜀(CE IX-R6) · T7 시험 씬 출발의 다른 프로필 = `not_allowed` · UI_UX_SPEC 화면 사각형 뜻의 BoardView → BoardFrame · CR-19 블록 이름 "될 때까지 반복"·"목표에 왔나?"(UX-R12 8자), 한 줄 설명 `desc` = 첫 문장·`help` = 전문(CE §1.5) — P3-A · CR-20 `preload` 꼴 | `docs/phase-reports/PHASE3_PLAN.md` 단계 진행 기록 · `PHASE3_NOTES_S.md` |
| D-058 | **Phase 3 단계 2 결정 요청 처리(Queen, 2026-12-07)**: 작업자 검증 기준 = headless `--phase 3`에서 R1(남의 ID) + R3(창 모드 ID 실행 안 됨만), 창 모드 ID는 `--windowed`로 · CR-A1 `EditOp.duplicate_node`가 정본 이름(GDScript `duplicate` 충돌) · Q-A1 변수 그림 이름 키 `core.var.preset_a~h` = P3-F · CR-B1·B2 수용(`localization/*/board.json` · L10N-T03 데이터 걷기에서 자산 키 제외 — 코드 리터럴 쪽과 같은 `LocKey.is_asset_key`) · CR-B3 `core.visual.*` 18개 = P3-G · Q-C1 퍼즐 그림자 거리 = 카메라 맞춤(20 m로는 0.19 %), 퍼즐 SubViewport glow 끔(high에서 80.6 % 순백) — 정본 반영 단계 6 · Q-D2 화면 순회에 퍼즐 상태 = P3-H · Q-D3 `cam_close`·M14 창 실행 확인 = 잠금 풀린 때 · Q-D4 ShellFixture 벽시계 대기 = P3-H · CR-E3 StageSession `set_cloud_params`·`logger` = P3-G · Q-E1 그림과 전이 표가 다르면 **전이 표**(REQ-EXEC-004 시험 기준), 그림은 단계 6 · Q-E2 세대 규칙(reset·close +1, restart +2) 수용 · Q-E3 목표 판정은 목표 1개 이상일 때만 수용 · **CR-E2·CR-E4는 지금 정본에**(CE 0.4.3 §10.2 `cheer_key` = `core.fail.cheer.*`·`core.validate.cheer` 예약 이름 · AR 0.9.7 §5.11 `set_input_limits`·`get_innermost_loop_id`) + R1 문서 검사기: `cheer` 예약 이름을 코드 목록 대조에서 제외 · 작업자 메모의 변이 표는 D-031 옛 규칙 검사에서 건너뜀(일부러 고장 낸 코드의 설명) · 그 밖 정본 반영 요청(CR-A2·A3, CR-B4~B6, Q-C2, Q-D1, CR-E1·E5~E7, P3-D 문서 요청 6건) = 단계 6 | `docs/phase-reports/PHASE3_PLAN.md` 단계 진행 기록 · `PHASE3_STEP3_BRIEF.md` |
| D-059 | **UX-A03·A08 의사 언어 `xx` 길이 스트레스(Queen, 2026-12-07 — P3-V 요청)**: ① Compact(논리 폭 < 1760)의 **제어 바(상태·살펴볼 것 칩 포함) 넘침, 언어 `xx`만** = 시험이 "사람 확인 요청 — xx 길이 스트레스" 보고 줄로 세고 실패로 치지 않는다(ko·en 전 조합·`xx` Regular·다른 모든 요소·IT-LO-08은 그대로 엄격, 예외가 ko 넘침을 가리지 않는다는 자기 검사 포함). 근거: 원문 언어 ko·en은 전부 통과, 남은 넘침은 쪼갤 수 없는 `xx` 레이블 합 ≈ 659 px라 Compact 재설계(보드 공간 손해)로만 풀림. 새 실제 언어를 들이기 전 P6·P7에 Compact 두 줄 제어 바 재검토 · ② 실패 패널 넘침(`xx` + large + Compact) = 예외 없이 고침(본문 스크롤, 머리말·주요 단추는 늘 보임) | `docs/phase-reports/PHASE3_NOTES_V.md` · UI_UX_SPEC §11.2 반영 = 단계 6 |
| D-060 | **UX-A10 칸 크기 기준(Queen, 2026-12-07 — P3-V 실측)**: UI_UX_SPEC §4.7의 "칸 한 변 ≥ 40 px"은 어림(15° 요·55° 피치·원근·보코 키 상자를 빼고 계산) — 실측으로 바꾼다. 8꼭짓점이 BoardFrame 안 = 모든 보드·해상도 엄격 유지 · **보드 ≤ 8×8(W1 한도)**: 가운데 칸 투영 너비·깊이 ≥ **40 px(Regular)·32 px(Compact)**, 먼 줄 최소 변은 보고 줄 · 10×10~16×16 = 보고 줄(12×12 콘텐츠 Compact 위험 → P5 스테이지 설계 때 재검토) · `iso_low` ≤ 8×8 = 보고 줄(피치 40° 깊이 축소 — P4 W1 점프 스테이지 설계 때 보드 크기·각도 재검토) · 기준을 카메라에 맞춰 더 낮추지 않는다 — 고칠 것은 카메라(P3-G `frame_board`를 투영 상자 가운데로: 높이 채움 79 → 88 %) · 사람 확인 대기에 "Compact에서 보석·화살표가 읽히는가" | `docs/phase-reports/PHASE3_NOTES_V.md`·`PHASE3_NOTES_G.md` N-G23 · 정본 반영 = 단계 6 |
| D-061 | **Phase 3 단계 3 결정 요청 처리(Queen, 2026-12-07)**: Q-G3 P3에는 섬·월드맵 화면이 없다 → 일시정지 메뉴는 **목적지 화면이 있는 항목만 보인다**(P3 = 메인 메뉴·다시 실행·처음 자리로 등) — 없는 목적지로 `leave_stage`가 T18 연쇄로 BOOT_ERROR·월드 unavailable이 되던 길을 막는다(P3-H). ES-T03·ES-T10의 섬·월드맵 행 변형 목적지 = 메인 메뉴(원형 P4) · Q-G2 VM 단계 비용 12~18 µs(시제품 3~6 µs) → `frame_step_budget` 200이면 2.0 ms 예산 초과 가능 — P3-H가 BENCH-07·실제 퍼즐 측정으로 원인 확인, 고침은 단계 6 · Q-F2 편집기 실행 표시 메서드 = `BlockEditor.show_step_info(info: StepInfo)`(P3-H 연결) · 퍼즐 화면 일시정지 중계는 PuzzleStage 한 곳(P3-G) — 화면·오버레이에 두 번째 중계 금지 · CR-F1~F4·CR-G1~G4·P3-V 정본 요청·P3-D `NOTHING_TO_PRESS`의 낡은 `coding_editor` 줄 = 단계 6 | `docs/phase-reports/PHASE3_PLAN.md` 단계 진행 기록 |
| D-062 | **UX-A10 `hills_8x8` = 콘텐츠 한계 탐침(Queen, 2026-12-07)**: 카메라 가운데 맞춤 뒤 합친 실행(`20261207T115327Z-7b68721-aubm`)에서 UX-A10 문제는 1줄 — 높이 0~3 견본 8×8 보드의 Compact 1280×720 가운데 칸 깊이 31.9 < 32. 카메라는 이미 여백 6 % 한도까지 채운다(88 %) → 카메라 결함이 아니라 콘텐츠 한계. **기준 32 px 그대로**, 이 보드는 시험 안에서 "Compact 읽기 한계 탐침"으로 표시해 판정기가 잡아내는 것을 단언(음성 시험), 콘텐츠용 견본 보드는 계속 통과해야 한다. 정본 요청: GAME_DESIGN §4.2.1 W1 설계 규칙(8×8 + 높이 차 ≥ 3 `iso_default` → `top_down`·더 작은 보드·높이 차 줄이기) — P4에서 실제 W1 스테이지로 다시 잰다 | `docs/phase-reports/PHASE3_STEP4_BRIEF.md` §2-5 |
| D-063 | **Phase 3 단계 4 조립(P3-H) 병합·결정 요청 처리(Queen, 2026-12-07)**: 병합 0036039(ff). Queen 대조 — headless `20261207T125126Z-dfba032-3dmj`: R1 required 428 missing 0 · R3 `not_executed` 9 = 창 모드 ID만 · `failed` 0 · G1 깨끗 · 창 `20261207T131732Z-06b4929-4zgm`(화면 잠김 Yes): R1·R2·R3 pass(428/428 실행·통과) · W1 실패 = P2 그리기 측정 suite의 testcase 4개(`test_perf_windowed` 2 · `test_explore_visuals` 2, P2 잠김 때와 같은 현상)뿐. **N-H14 수용**: UX-A03 판정 = 자르는 조상(clip_contents)까지 적용한 보이는 사각형 — 스크롤로 다 가려진 타일은 판정 밖(CR-F4와 같은 규칙, 자르기를 모두 끈 변이 W-m7은 여전히 실패) → 정본 반영은 단계 6(UI_UX_SPEC §11.2 UX-A03 행 · `ui_check.gd` `hit_controls`). **N-H09 수용**: ES-T09의 "입력 처리 지연 1프레임 이내"는 계획 행 그대로 프레임 수로 판정([멈춤]이 같은 프레임에 STOPPED) — 프레임 tick 벽시계 단언은 계획 행에 없던 덧붙임이라 기록 전용으로 돌려도 요구 축소가 아니다. 시간 판정은 P3-M(Q-G2). **Q-H2**: SCN-03의 고정 0.15 s 벽시계 기다림 → 단계 6에서 "유령 0이 될 때까지(상한)"로(시험 기대 그대로). **Q-H1**: 창 ID 판정은 게이트(단계 7)에서 잠금이 풀린 화면으로 다시 돌린다 — 이번 창 실행은 참고. **검토(R-β)로 넘김**(시연 그림 Queen 관찰): ① 해 보기로 깃발에 닿으면 목표 칩이 1/1로 보이나 성공은 아님(h_08 — 아이 혼동 가능) ② 한 단계 꼬리표가 "내 코드" 머리·「시작」 블록을 가림(h_04). CR-H1~H3·GAME_DESIGN §4.2.1(D-062)·UI_UX_SPEC §5.6·§6.3·§6.4 = 단계 6 | `docs/phase-reports/PHASE3_NOTES_H.md` |
| D-064 | **Phase 3 단계 4 측정(P3-M) 병합 · 단계 5 R-α 결과(Queen, 2026-12-08)**: 병합 579a855(ff). Queen 대조 — 검증 run `20261207T155810Z-11bd64d-mg9w`: R1 required 428 missing 0 · R3 `not_executed` 9 = 창 모드 ID만 · `failed` 0 · G1 깨끗 · 바뀐 파일 모두 P3-M 소유 경로 · 더한 줄 개인 경로 0. **Q-G2 → 결함 승격(M1)**: 최악 보드에서 명령 없는 끝나지 않는 반복이 단계 예산 200을 다 쓰는 프레임 = 109.6 ms(원인 = 반복 머리마다 보드 전체 정규 JSON 열쇠 1,562 µs + 단계마다 할당 + 디버거) — 단계 예산만으로 프레임을 묶지 못한다. 아이가 흔히 만드는 프로그램이라 제안이 아니라 **단계 6 필수**: VM-P1(열쇠 = 바뀌는 상태만 + 세대 캐시) + VM-P2(tick 시간 상한 2.0 ms, `ClockPort`, PERFORMANCE_PLAN §5.7 AP-PP-3 채택) + 전·후 측정(같은 벤치 명령), VM-P3·P4 권장, VM-P5·CR-M1(퍼즐 계측 지점) 단계 6. **Q-M1**: M4 창 값은 "잠김 Yes(그림 확인 — frames_drawn = frames)" 표시로 참고 수용(PT-AB는 어차피 판정 불가). **Q-M2**: C6 한도 2,100 → **2,400 s**(조용하게 시작한 실행 최대 476.2 s × 5, 잠정 — 단계 6에서 TEST_PLAN·`ci_pipeline.py`·`run_tests.sh` 같은 커밋), W1은 잠금 풀린 때 3회 → 최대 × 5. **Q-M3**: Windows zip 실행 = 사람 몫(D-052·D-054) → 사람 확인 목록, PT-AB = "판정 불가(A 유지) + 해소 계획"(TEST_PLAN §6.4 보고형). **Q-M4**: 잠금 풀린 때 W1을 돌려 P2 그리기 suite가 그래도 실패하면 그 suite의 창 크기·앞으로 가져오기를 단계 6·7에서 확인. CR-M4(SC-PUZZLE draw call 예산 뜻 — 3D 몫 low 약 220·medium 약 430) = 단계 6 결정. **R-α**: important 3(A1 한 단계 + 포커스 → 저절로 한 단계 더 · A2 prepare가 디버거를 안 지워 지난 표시 다시 그림 · A3 편집기 화면이 월드 포트 직접 질의 — R-14 뜻 우회, 목표 칩 1/1 원인) 모두 Queen이 코드로 확인 + nit 9 + 정본 어긋남 7 → `docs/phase-reports/PHASE3_REVIEW.md` · 단계 6 | `docs/phase-reports/PHASE3_NOTES_M.md` · `PHASE3_REVIEW.md` |
| D-065 | **Phase 3 단계 5 R-β 결과 · 단계 6 수정 라운드 결정(Queen, 2026-12-08)**: R-β(worktree, 화면 잠김으로 headless만) — 변이 23개 중 **18개 살아남음**(화면 쪽 시험 판별력 약함), important = 키보드 덫 · Run 중 변수 값 안 보임 · 한 단계 꼬리표가 블록을 가림 · 「모두 지우기」 없음(REQ-UI-811 Should P3) · 실패 패널 높이 상한 미적용 · 3D 퍼즐 움직임 줄이기 없음 · 구름 박자 구슬(UI_UX_SPEC §6.15) 없음 + 판별력 구멍 4묶음 — Queen이 1·2·4·5·6을 코드로 확인 → `PHASE3_REVIEW.md` §3. **변경 요청 목록**(읽기 전용 조사 — 111항목 = 완료 25 + 남음 86) → `PHASE3_STEP6_INVENTORY.md`. **결정**: 목록 §5 Q1~Q18 권장안 채택(VM-P1 = 열쇠 정의 유지 + 상태 세대 캐시, VM-P2 = `ExecutionLimits.frame_time_cap_ms` 제품 2.0·headless 0 등) · 실행 시각화(UI_UX_SPEC §6.2~§6.4) 이번 범위 = 실행 중 변수 띠 · 강조 최소 표시 250 ms(표시 전용) · 단위 진행 "2/3" · 반복 꼬리 · 고른 분기 ✔/✘, **P6로 옮김** = 몸통 흐림 · "⤵ 함수 실행 중" · "다음" 점선 · 식 값 말풍선(보고서 미구현 표에 적음) · 「모두 지우기」 = 기존 묶음 연산 ED-BATCH(새 연산 종류 없음) · 박자 구슬 이번 범위 · Compact 브리핑 말줄임은 전문 팝오버가 있을 때만 · 블록 범주 색은 유지하고 사람 확인 UX-H12 + 승인 때 알림 · 완료 조건에 "R-β 살아남은 변이가 다시 돌리면 잡힘". **계약 C6-1~C6-7**(`PHASE3_STEP6_BRIEF.md` §3 — 목표 진행·박자는 표현 기준 디버거 질의, ENDING 감시, 프레임 시간 상한, 열쇠 캐시, 변수 값 표시, 화면의 월드 포트 직접 질의 금지). 계약 이름 셋은 Queen이 정본 선언 블록에 먼저 넣음(CE §9.6 · AR StageSession·BlockEditor — 본문·판 올림은 P3-L). **작업자**: 6a 동시 = P3-I 엔진 · P3-J 화면 · P3-L 엔진 정본 · P3-N UX·성능 정본, 6b = P3-K 도구·측정(P3-I·J 병합 뒤 조용한 때) | `docs/phase-reports/PHASE3_STEP6_BRIEF.md` · `PHASE3_STEP6_INVENTORY.md` · `PHASE3_REVIEW.md` |
| D-066 | **Phase 3 단계 6a 병합 · 결정 요청 처리(Queen, 2026-12-08)**: 병합 순서 P3-N 355240a(ff) → P3-L f0f6f4b → P3-I f7353ad → P3-J 8e950f9. Queen 대조(작업자마다): 바뀐 파일 = 소유 경로만 · 더한 줄 개인 경로 0 · 병합 뒤 main 문서 R1 ALL PASS(P3-L 뒤 R2도 0) · P3-I CI `20261207T172848Z-9881a7d-0aei`(R1 missing 0 · R3 창 모드 9만 · failed 0 · G1 깨끗) · P3-J headless `20261207T174030Z-c4c64c6-h72p`(같은 기대) + 창 `20261207T174859Z-c4c64c6-1y0h`(화면 잠김 Yes — R3 pass 428/428, W1은 P2 그리기 시험 4개만 실패 = 창 실행 대기) · P3-J 새 그림 6장 Queen 확인 · 편집기·HUD의 `get_world` 호출 0. **M1 결과**: 최악 보드 단계 비용 549.67 → 20.82 µs(`vm_profile` L2, load 약 2), 무한 반복 열쇠 1,563 → 0.95 µs — 실제 퍼즐 프레임 전·후는 P3-K. **결정**: Q-N1 = 조건 블록 누르면 설명·직접 스크롤 3초 쉼 → P6, 한 단계 첫 코치 말풍선 → P4 · Q-N2 = 「모두 지우기」 묶음에서 잠긴 노드는 뺀다 · Q-N3 = 2D UI draw call 예산 숫자 없음(기록만) · Q-L1 = 이름 인수(`item`·`npc` = 메커닉 id, `name` = 그림 이름)는 화면이 아이가 읽는 이름으로 번역 · Q-L2 = MODULE_SYSTEM 0.7.3 승인 · VM-P1 (b) 안 함(P3-K 측정 뒤 재검토) · VM-P4 나머지 → P6 · P3-J D1 = ⋯ 단추는 "내 코드" 제목 줄 끝 · D2 = Compact 실패 패널 상한 = max(176, 첫 문장까지) — 아이가 원인 문장을 보는 것이 숫자보다 먼저 · D3 = 예외 줄 대신 검사 도구 규칙(초점만 받는 스크롤 글 영역은 누를 것이 아님 — CR-J5) · D4 = 구름 툴팁·⏳ 통통·3D 엷어짐 → P6(박자 구슬·다음 박자 표시는 이번에 들어감) · CR-J3(tick 단계 수 질의) → P7. **6b P3-K 범위에 정본 마무리를 더함**(6b는 작업자 하나 — 겹침 없음): CE·AR 디버거 선택 인수(`exploration`·`presented`)·CycleSpec `rule_params`·GoalStatus `message_args` · UI_UX_SPEC 한 줄씩(이름 인수 번역 · D1 · D2 · D4 P6 표시 · "∞ n번째") · PERFORMANCE_PLAN AP-PP-3 문구(1 ms 해상도 · 스테이지가 덮어쓰지 않음) · CR-N1·N2·N3·N5 남은 것 · BENCH-07·고친 뒤 수치(#24·#25) | `docs/phase-reports/PHASE3_NOTES_{I,J,L,N}.md` |
| D-067 | **Phase 3 단계 6b 병합 · 결정 요청 처리(Queen, 2026-12-08)**: 병합 3ebf38e(P3-K 096e771, no-ff). Queen 대조 — 바뀐 파일 = 도구·시험·측정·정본 마무리(제품 코드 `core/**`·`presentation/**` 0) · 더한 줄 개인 경로 0 · 커밋 16개 공개 신원·끝 두 줄 · 문서 R1 ALL PASS(192/192) · R2 0 · headless `20261207T185321Z-da827ce-q7zc`(required 428 · missing 0 · `not_executed` 9 = 창 모드 ID만 · failed 0 · 계획 ID 656) · 창 `20261207T190155Z-da827ce-ep1m`(화면 잠김 — executed_passed 428/428, 창 게이트 검사는 P2 그리기 suite 4개만 실패 = 창 실행 대기). **M1 고친 뒤 실측**(M4 headless — 판정 불가, 기준 기기 아님): 실제 퍼즐 VM 프레임 busy 109.6 → 1.42 ms · 548 → 22.6 µs/단계 · 무한 반복 열쇠 1,562 → 0.95 µs. **R-β 살아남은 변이 18/18 잡힘.** **결정**: K-Q1 = (a) 명령 있는 반복의 열쇠 다시 만들기(최악 견본 보드 2.26 ms > 상한 2 ms)는 P3 그대로 — 실제 섬 보드 ≤ 8×8(열쇠 ≈ 17 µs), 기준 기기 측정 뒤 P6 성능 다듬기에서 VM-P1 (b) 재검토 · K-Q2 = (a) **결함 K-D1**(Compact 1280×720 실행 중 「편집 잠김」 칩이 ↷를 프로그램 영역 밖으로 밀어 보이는 폭 ko 54 · en 11 px)은 **게이트 전에 고친다** — 결함을 예외 줄로 가린 채 게이트를 통과시키지 않는다(UX-A01 크기 예외 목록의 K-D1 줄은 고침과 같은 커밋에서 지움) · K-Q3 = (a) **실제 퍼즐 창 프레임 회귀**(실행 중 p50 low 4.25 → 5.20 ms +22 % · medium 4.47 → 5.69 ms +27 % · p95 6 → 15 ms · 2D draw call +475)는 **게이트 전에 원인을 가르고(벤치 방법 변경 ↔ 6a 화면 코드) 화면 쪽 몫을 줄인 뒤 같은 명령으로 다시 잰다** — 저사양 기준 기기(30 FPS)에서 커질 수 있는 몫, PT-AB 재판정 전에 · CR-K1(UX-A07이 `text_limits.json`을 직접 읽음)은 같은 화면 작업자 몫 · CR-K2 = K-D1 고침 · CR-K3 = Phase 3 보고서 미구현 표(Queen). **단계 7 앞 수정 라운드 = 작업자 P3-J2 하나**(화면 코드 `presentation/**` + 화면 시험 `tests/integration/ui/**` — 측정 도구는 고치지 않는다, 필요하면 변경 요청) | `docs/phase-reports/PHASE3_NOTES_K.md` · `docs/release/perf/2026-12-08_M4-DEV_P3_vm_cost.md` |
| D-068 | **Phase 3 게이트 전 수정(P3-J2) 병합(Queen, 2026-12-08)**: 병합 f2c22dc(P3-J2 31f94f4, no-ff). Queen 대조 — 바뀐 파일 = 소유 경로만(`presentation/**` · `tests/integration/ui/**` · UI_UX_SPEC 0.4.7 · `docs/release/perf/**` · 그림 `j2_*` · 메모) · 제품 `core/**` 0 · 더한 줄 개인 경로 0 · 커밋 10개 공개 신원·끝 두 줄 · 문서 R1 ALL PASS(192/192) · R2 0 · headless `20261207T210924Z-0e175d9-wk6f`(required 428 · missing 0 · `not_executed` 9 = 창 모드 ID만 · failed 0) · 창 `20261207T211736Z-0e175d9-c0jk`(화면 잠김 Yes — executed_passed 428/428, W1 실패 = 알려진 P2 그리기 testcase 4개뿐) · 그림 두 장을 열어 봄(Compact 실행 중 🔒·↶·↷ 모두 영역 안, ko·en — 제목 줄의 키 글은 시험 견본 스테이지 몫) · **Queen 변이 1개**(Compact에서도 🔒 칩 글을 보이게) → UX-A01 실패(ko ↷ 42 px · en ↷ 영역 밖) — 되돌린 뒤 트리 깨끗. **결과**: 결함 K-D1 고침(Compact 🔒 칩 = 기록하기 자리에 아이콘만, 폭 64 · UX-A01 크기 예외 목록 0줄 · 머리줄 단추가 영역 안에 다 드는지 따로 단언) · **K-Q3 원인 = 단계 6a 화면 코드 전부**(벤치 방법 몫 없음 — 칸 표시를 모양마다 그려 draw call +475, 반영마다 머리 300·레일 150 전부 다시 그림) → 바뀐 것만 다시 그림 · 작은 모양 묶어 그리기(`CanvasBatch`) — 같은 명령 다시 잼(M4 참고 — 기준 기기 아님): 실행 중 p50 low 3.270 · medium 3.353 ms(P3-M 4.246 · 4.474 대비 −23 · −25 %, 완료 기준 ≤ 4.67 · ≤ 4.92 맞음) · 10 ms 넘는 프레임 0.1 · 0.0 % · draw call 452 · 659 · 표시 뺀 것 없음. CR-K1 끝(UX-A07이 `text_limits.json`을 직접 읽음). 새 Windows 측정 zip `BoKo_bench_windows_0e175d9.zip`(커밋하지 않음 — HOWTO에 이름·크기·SHA-256). **변경 요청 처리**: CR-J2-3(UI_UX_SPEC L-3·UX-A07 행) = 이 커밋에서 Queen이 맞춤 · CR-J2-1(대조 시험·사본 지우기) · CR-J2-2(`ui_check` — 스크롤 아닌 영역에 다 가려진 누를 것을 실패로) · CR-J2-4(벤치 요약에 10 ms 넘는 프레임 칸) = **P4 도구 작업**(게이트 판정과 무관 — 지금 시험이 같은 몫을 지킨다). 다음 = 단계 7 창 게이트(main HEAD) |
| D-069 | **단계 7 게이트 1·2회차 FAIL — 시험 하네스 결함(Queen, 2026-12-08)**: main `8df99da` 창 게이트 2회(`20261207T224925Z-8df99da-5pgg` · `20261207T231024Z-8df99da-iajy`, 화면 풀림) 모두 **FAIL = R3 · W1**: P3 창 ID UX-A03 · UX-A09 둘이 "창이 그릴 수 없음"(창 실행 대기 단언)으로 실패, 나머지 필수 426개 · 게이트 6행(REQ-PROC-131~135) 시험 · P2 그리기 suite 4개는 통과. **원인**: GdUnit 명령줄 도구는 시작할 때와 suite마다 창을 최소화한다(도구 `GdUnitCmdTool` 9행 · suite 뒤 단계) — 최소화된 창은 그리지 않는다. P2 그리기 suite는 시험마다 창을 되살리지만 P3 창 suite 둘(`tests/ui/test_puzzle_layout_windowed.gd` · `test_puzzle_windowed.gd`)은 되살리지 않았다. 이전 P3 창 실행(D-063~D-068)은 모두 잠긴 화면이었고 거기서는 두 시험이 그릴 수 있음 = 참으로 통과했다(잠긴 화면에서는 최소화가 먹지 않은 것으로 보임 — 관찰). 1회차 뒤 "앞 창에 가림"을 의심해 2회차는 보이는 앱을 잠시 숨기고 돌렸으나(끝나고 되돌림) 같은 실패 → 같은 조건 단독 재현(실패, 맨 앞 앱 = SystemUIServer) → 원인 확인. **고침(Queen, 시험 2파일)**: 시험마다 창을 창 모드로 되살리고 앞으로 · 끝나면 다시 최소화(P2 suite와 같은 꼴). **판별**: 같은 조건(화면 풀림)에서 고치기 전 두 suite 실패 → 고친 뒤 통과(UX-A09 눌림 4.8~5.1 ms · 첫 이동 10.8~11.8 ms · 맨 앞 앱 = Godot). 제품 코드 변화 0. 실패한 1·2회차는 보고서에 그대로 적는다(통과로 세지 않음). 시험 쪽 개선 후보(P4 도구): 창 시험 시작에서 그릴 수 없으면 5분 기다리지 말고 바로 끝내기 |
| D-070 | **단계 7 게이트 3회차 PASS · ES-T05 시간 하한 흔들림 고침(Queen, 2026-12-08)**: 3회차 `20261207T234023Z-e02fb8f-wpr6`(화면 풀림) = **CI_VERDICT PASS**(필수 428/428 · 창 testcase 14/14 — P2 그리기 4 포함 · G1 깨끗, 증거 `evidence/P3/20261207T234023Z-e02fb8f-wpr6/`). 이어 W1 타임아웃 실측(D-064 Q-M2 — 풀린 화면 3회)을 위해 W1만 2번 더 돌렸더니 1번에서 **ES-T05가 한 번 실패**: "SubViewport가 창 크기 변경 88 ms 뒤 다시 계산(하한 90)". 원인 = 시험 하한: 제품 디바운스는 Godot Timer(프레임 delta를 빼 가며 셈)라 시작한 프레임이 통째로 들어가 벽시계로는 한 프레임까지 일찍 울리고, 풀린 화면의 실제 창 크기 바꾸기는 프레임이 13~30 ms까지 늘어난다 — 하한 여유 10 ms가 좁았다(제품 결함 아님 — 끄는 동안 프레임마다 다시 계산하지 않는다는 뜻은 그대로). **고침(Queen, 시험 1파일)**: 하한 = 명세 100 ms(ADR-0020 — 제품 상수를 읽지 않음) − 기다리는 동안 본 가장 긴 프레임 − 2 ms, 그리고 바로 다음 프레임에 다시 계산하면 실패. **판별**: 변이 ① 디바운스 없앰 → "다음 프레임 — 디바운스 없음" 실패 ② 디바운스 30 ms → 38~46 ms < 하한 83 ms 실패 · 고친 시험 9회 연속 통과(측정 27개, 가장 빠른 값 89 ms). (처음 고친 꼴은 하한을 제품 상수에서 읽어 ②를 하한으로 못 잡았다 → 명세 상수로 바꿈.) W1 실측 표본: 3회차 171.1 s · 171.5 s · 170.8 s(풀린 화면) → 최대 × 5 = 858 s ≤ 지금 W1 타임아웃 1,200 s → **1,200 s 그대로**(D-064 Q-M2 해소). 다음 = 고친 커밋에서 4회차 게이트 |
| D-071 | **Phase 3 승인(2026-12-08, 사용자)**: Phase 3 결과 승인 → Phase 4 시작. 게이트 PASS run `20261208T000521Z-7bd5c34-l6fe`(4회차 — 1·2회차 FAIL은 D-069, 3회차 뒤 흔들림 고침은 D-070). **사람 확인 대기는 나중에**(이름 지정 승인 — PHASE3_REPORT §9의 1~12: 블록 끌기 느낌 · 문구 톤 · Compact 보석·화살표 읽힘 · UX-H12 블록 범주 색 · Windows 측정 zip 실행 · 퍼즐 그림자·살펴볼 것 칩 · Phase 2에서 넘어온 1~6 — 통과로 세지 않는다) · **§7 미룸 목록 수용**(실행 시각화 일부 P6 · 별 계산·평가 사슬·보상·미션·한 단계 첫 코치 말풍선 P4 등) · PT-AB = 판정 불가(A 유지), Windows 기준 기기 측정은 사용자 일정 | `docs/phase-reports/PHASE3_REPORT.md` 7·9·12절 |
| D-072 | **Phase 4 착수 사용자 결정(2026-12-08) — 모두 권장안**: OD-18 스테이지 44개(모험섬 12 · 로보 공장섬 10 · 신비의 숲섬 10 · 별항구 12), L5 문제 해결 = 각 월드 마지막 도전 + 별항구 s09~s12, **변형 보드는 v1.1** · OD-19 별 = 성공 ★ · 블록 ≤ 기준+2 ★★ · 블록·움직임 ≤ 기준 ★★★(힌트·한 단계·재도전은 깎지 않음, 최고 기록 유지) · OD-21 저장 칸 1개 · 별명 선택 입력(건너뛰기 기본) · OD-22 보호자 공간 + 어른 설명 + 문 2초 꾹 누르기 · OD-25 builtin 모듈 스크립트 3종(섬 연출 · 컷신 · NPC 대화 연출) · **OD-24 해당 없음**(OD-23 = 어린이 플레이테스트 못 함 → 익명 기록 기능을 만들지 않음). **OD-23 결과 그대로**: REQ-PROC-144 ③ 어린이 확인 = 판정 불가(대리 점검으로 바꾸지 않음 — 게이트 때 이름 지정 승인이 있어야 P5로) · REQ-PROC-143 ② 개념 퀴즈 = 미실시(REQ-PLAY-019 미확인) | `docs/_shared/OPEN_DECISIONS.md` 0.4 |
| D-073 | **Phase 4 착수 사용자 결정 2(2026-12-08) — 모두 권장안**: OD-08 이름 **모두 승인**(블록바람 군도 · 보코 · 탱글이 · 루미 · 바우 · 솔 할머니 · 별항구) · OD-11 섬 탐험 **마우스 클릭 이동 넣음 — P4 후반 여유 시, 아니면 P6**(게이트 항목 아님) · **끈기 보너스 넣음**(첫 성공 전 실패 ≥ 1이면 XP +5, 스테이지당 1회 — DATA_MODEL §11.1 규칙 9 → `tests/plan_decisions.json` RW-T08 = adopted, `--phase 4` 필수 645) · **사람만 할 수 있는 P4 게이트 몫**(MAN-P4-01 사람 1회 수동 플레이 · UX-H01~H14 작성자 아닌 리뷰어) = 자동 대리 점검(AUTO-P4-01 · AUTO-UXH)으로 객관 몫 확인 + "사람 확인 대기" → 게이트 때 기준 이름 지정 승인(D-052·D-054·D-071과 같은 방식) | `docs/_shared/OPEN_DECISIONS.md` 0.5 · `docs/phase-reports/PHASE4_PLAN.md` |
| D-074 | **Phase 4 착수 계획 · Queen 계약 결정(2026-12-08)**: 착수 조사 두 건(읽기 전용 — 게이트·시험 배정 / 구조·콘텐츠·계약)을 Queen이 코드·문서와 대조 → `PHASE4_PLAN.md`. 작업자 구현 13(S·A·M·T·K·C·W·D·H·U·R·G·I) + 반박 검토 2, 임계 경로 S → M(검증기 FULL·CLI) → C 병합 → I. P4 계획 ID 217 배정(부록 A — 기계 대조, M 46 · T 61 · K 41 · A 39 · C 8 · G 15 · H 4 · I 3). 결정(부록 C): Q-P4-1 평가 사슬 = StageOutcomeService로 뗌(StageManager 생성자·신호 불변) · Q-P4-3 모듈 허브 아트 = HubSpec 선택 필드 `props` + Core 배치기 · Q-P4-4 보호자 공간 화면 P6 유지(UX-H14 해당 없음) · Q-P4-5 튜토리얼·새 블록 카드·첫 코치 말풍선 P4 · Q-P4-6 훅 3종 기반 전부 + 오프닝 컷신 실사용 · Q-P4-7 모듈 검증 CLI·FULL·보안 P4(`judge_ci.py`가 P4부터 필수) · Q-P4-8 월드맵 3D 절차 섬, 등록 월드만 · Q-P4-11 음악 null(임시 곡 없음) · Q-P4-15 W1 모듈은 CLI 병합 뒤 main · E-2·E-3 실제 모듈 4개·W2가 입력인 ID = P4 변형(원형 P5, `PHASE_EXCEPTIONS`로 옮기지 않음) · E-4 SCN-04 창 몫 = ID 없는 짝 시험(실제 GUI 입력) · E-6 풀이 가능성 셈 = C6 로그 `SOLVE_CASE` 줄 · E-7 W2 화면 순회·기준 그림 P4에 만듦 · E-9 UX-A07·A11이 모듈 문장도 · E-10 MT-160~162 앞당김 · VR-4 원형 재실행 13건(부록 B-1) | `docs/phase-reports/PHASE4_PLAN.md` 부록 A·B·C |
| D-075 | **Phase 4 단계 0 병합 · 계약 변경 요청 처리(Queen, 2026-12-08)**: 병합 23855b8(P4-S 9942f70, no-ff). Queen 대조 — 바뀐 파일 = 단계 0 스텁(새 .gd 31 + .uid 31 · 고친 .gd 14 = 제품 9 + 시험 5, 생성자 인수만) · 정본 정정(ARCHITECTURE 0.9.11 · DATA_MODEL 0.7.7 · MODULE_SYSTEM 0.7.4 · UI_UX_SPEC 0.4.8 · TEST_PLAN 0.7.10) · 메모 · 더한 줄 개인 경로 0 · 커밋 4개 공개 신원·끝 두 줄 · headless `20261208T091646Z-caf2395-vpqf`(required 428 · missing 0 · `not_executed` 9 = 창 모드 ID만 · failed 0 · testcase 1,064 그대로 · L1 위반 0 · G1 깨끗) · R1·R2 0 · 계획 ID 656 그대로(이름 1개 — CT-T07). 스텁이 통과처럼 보이지 않게 한 것(RewardCalculator = null, 모듈 probe = 실패 결과) 수용. **결정**: CR-S1(U-AR-27) = (a) ProgressionService에 질의 `reward_input`(stage, result → RewardInput) + 생성자에 `rewards: RewardTable`(진행 표·저장 진행·레지스트리를 쥔 쪽이 입력을 만든다 — StageManager 생성자 불변 유지) · CR-S2 = 정본 꼴 유지(`StageSolutionChecker._init(…, runner)` + `check(stage)`) · CR-S3 = `CoreCatalogIndex`는 `core/domain/common/`, 필드·질의는 P4-M이 G9와 함께 정해 MODULE_SYSTEM §5.2에 적는다 · CR-S4 = 정본 이름 `get_profile_summary` 유지(계획 문구 정정) · CR-S5 = 코치 `{stage_id}` · 새 블록 카드 `{block_id, stage_id}`(P4-R이 확정 가능) · CR-S6 = R1 모듈 키 꼴에 `stage.<local>.new_block` 추가(Queen, 이 커밋) · CR-S7·CR-S8 = 생성자 의존·값 모양 승인(NPC 표식 값 = 뜻 이름 new·in_progress·done·none, 기호는 화면 몫) · Q-S6 = TEST_PLAN §6.2 REQ-PROC-144 줄에도 "UX-H14 = P4 해당 없음"(단계 1 P4-S) · N-S01~N-S13 수용(N-S11: `scene_rules`는 P4-K가 `pre_import_check.py` 내장 기본값과 같은 값으로 채운다). 다음 = 단계 1 척추(P4-S 이어서) | `docs/phase-reports/PHASE4_NOTES_S.md` |
| D-076 | **Phase 4 단계 1 병합 · 2b 결과 · 결정 요청 처리(Queen, 2026-12-08)**: 병합 c521962(P4-S ba3232f, no-ff). Queen 대조 — 바뀐 파일 = 척추 소유(Core 데이터 5종 실제 값 · 값 객체 읽기 · `module_hooks` 기반 완성 · 조립 루트 · 시험 도우미 · 시험 14 · ARCHITECTURE 0.9.12 · TEST_PLAN 0.7.11) · 더한 줄 개인 경로 0 · 커밋 3개 공개 신원·끝 두 줄 · headless `20261208T094958Z-7668508-kvu9`(required 428 · missing 0 · `not_executed` 9 = 창 모드 ID만 · failed 0 · testcase 1,078) · R1·R2 0 · 계획 ID 656 그대로. **결정**: Q-S7 = 레벨 보상 꾸미기(Lv 5·10·15·20, Core 카탈로그는 P6)는 **P4에서도 규칙대로 지급 기록**(저장 `inventory`·RewardGrant `items` — P6에 소급 지급 로직이 필요 없게). 정의가 아직 없는 항목은 보상 화면에서 아이콘 카드를 그리지 않고 보고서 미구현 표에 적는다(레벨 업 연출은 원래 P6) · Q-S8 = 시험 도우미 raw 소스와 P4-M의 `RawDirModuleSource`는 P4 동안 둘 다 두고, 중복이면 단계 6에서 합친다 · Q-S9 = 칭호 키 꼴 `core.ui.rank.<name>.title` 승인, DATA_MODEL 0.7.8 예시 정정(Queen) · Q-S10 = presets 이름 목록의 나머지(emote · tutorial_targets · map_anchor · tile_style)는 **그 코드 상수를 만드는 작업자가 이름 일치 시험을 같은 커밋에** 더한다(R 코치 대상 · U 월드맵 앵커 · H 표정 · M 타일 양식 검사). **2b P4-C 끝**(main 병합은 P4-M CLI 뒤): 기준 해답 30개를 제품 HeadlessRunner로 다시 돌려 **30/30 일치**(성공·실패 코드·블록·명령·끝 칸·경고), 모듈을 넣어도 P1~P3 시험 깨짐 0, CT-T01~T08 통과, 데이터 변이 10건 모두 해당 시험만 실패. P4-C 변경 요청 처리: 오프닝 컷신 연결(스크립트 · world.json `intro_cutscene` · manifest `scripts`)은 **단계 3 P4-H가 한 커밋에**(그때 manifest 한 줄도 H에게 넘김) · `text_limits.json` 모듈 키 범주는 P4-D(UI_UX_SPEC §1.3 새 행은 Queen 확인 — D가 제안) · MODULE_SYSTEM §2.2 W1 학습 범주 `problem_solving` 추가는 P4-M | `docs/phase-reports/PHASE4_NOTES_S.md` · `PHASE4_NOTES_C.md`(C 가지) |
| D-077 | **Phase 4 2b P4-W 병합(Queen, 2026-12-08)**: 병합 9823822(P4-W 9aaca47, no-ff). Queen 대조 — 바뀐 파일 = 소유 경로만(생성기 · `core.fx.*` 4종 · 배치기 `hub_props.gd` · RigFactory NPC 겉모습 표 · `entity_view.gd` · asset_keys 18키 · budgets 14행 · 시험 3 suite 25 testcase · 메모) · 더한 줄 개인 경로 0 · 커밋 2개 공개 신원·끝 두 줄 · run `20261208T100526Z-9b8ba46-b4p5`(`--phase 4`): testcase 1,089(기존 + 25) · failed 1 = PS-T11(`--phase 4`는 `tests/module`에 suite ≥ 1 요구 — main엔 아직 없음, P4-C·M·T·K 병합 때 풀림, W 몫 아님) · L1 위반 0 · R4 656. 창 캡처 26장(작업자 확인 — 아트 리뷰는 사람 확인 대기). **결정**: N-W01~N-W08 수용(N-W02 끊긴/고친 다리 겹치지 않는 둘 · N-W08 움직임 줄이기 때 효과 건너뛰기는 부르는 쪽 = P4-H, UX-R20) · CR-W2 = DATA_MODEL 0.7.9(Queen, 이 기록) · CR-W1(퍼즐 화면이 NPC 겉모습 표를 거는 한 줄) = 단계 3 P4-R · CR-W3(world.json `state_props` BakerySmoke — m04) · CR-W4(허브 컨트롤러가 씬 직후 배치기 호출, 허브 변화는 `set_subtree_enabled`) = 단계 3 P4-H · Q-W1 땅 덮개 무더기 예산 = `hub_building` 수용 · W1 허브 배치 제안 = `tests/unit/presentation/explore_props/w1_hub_proposal.json`(마커 33 · props 28 — P4-H가 world.json·허브 씬에 넣는다) | `docs/phase-reports/PHASE4_NOTES_W.md` |
| D-078 | **Phase 4 2a P4-T 병합(Queen, 2026-12-08)**: 병합 4faf540(P4-T d2dd0ef, no-ff). Queen 대조 — 바뀐 파일 = 소유 경로만(`tests/module/test_{manifest_errors,missing_resources,duplicate_ids,version_mismatch,dependency_errors}.gd` · 견본 `tests/fixtures/modules/{manifest_cases,resources_missing,dup_module,version_cases,deps}/**` · 메모) · 더한 줄 개인 경로 0 · 커밋 2개 공개 신원·끝 두 줄 · run `20261208T101653Z-a66a60f-m1sb`(`--phase 4`): MT 61개 실행·통과 · failed 0 · testcase 1,084 · 기존 시험 깨짐 0 · 표마다 틀린 기대 변이 5건 모두 해당 시험만 실패. **검증기 대기 7건**(MT-045·047·048×2·055×2·064 — 지금 검증기가 기대 코드를 내지 않음): 표에 `"pending"` 표시 + 출력 `MT_TABLE … PENDING` 줄(숨기지 않음) → **CR-T1을 P4-M에 넘김**(구현 뒤 `"pending"` 키 지우기까지 M 소유). **게이트 조건: PENDING 0**(남으면 그 ID는 통과로 세지 않는다). N-T01~T10 수용(기준 견본 = `manifest_cases/` · a·b·c 모듈 이름 → `mod_a`(id 3자 이상)). Q-T1(기준 견본 합치기)·CR-T2(표 구동기를 `tests/support`로) = 단계 6 | `docs/phase-reports/PHASE4_NOTES_T.md` |
| D-079 | **Phase 4 2b P4-D 병합(Queen, 2026-12-08)**: 병합 63452e0(P4-D dced28c, no-ff). Queen 대조 — 바뀐 파일 = 소유 경로만(도구 · `tests/ui/*` 창 지킴이 적용 · `tests/support/window_draw_guard.gd` · UX-A07·A01 소비자 · `ui_tour.gd` · `ci_pipeline.py`·`judge_ci.py` 선택 W2 단계 · UI_UX_SPEC §11 줄) · 더한 줄 개인 경로 0 · 커밋 13개 공개 신원·끝 두 줄 · run `20261208T102108Z-0cac976-l1a4`(`--phase 4`): testcase 1,095 · failed 1 = PS-T11(그때 `tests/module` 비어 있음 — main은 P4-T 병합으로 해소) · L1·T1·PI·V3·R4·G1 pass · CI 자기 시험 41/41(기존 판정 37 불변 + W2 견본 4) · 고장 시험: AUTO-P4-01 8/8(실제 셸 끝까지 — 고장 5종 각자 검출기에서 FAIL) · AUTO-UXH 7/7 · judge_perf 3/3 · W2 비교 4/4 · 창 지킴이 = 잠긴 화면에서 창 시험 14개가 15 s 안에 "창 실행 대기"로 끝남(전에는 300 s). **결정**: D-Q1(의사 로케일 xx에서만 프로그램 영역 머리줄 ↷가 영역 밖으로 다 밀림 — 208줄, 지금 창 시험의 "결함 대기" 표) = **(a) 제품 고침 — 단계 3 P4-R**(블록 수 칩 줄이기·머리줄 폭 상한 등), 고친 커밋에서 결함 대기 표를 지운다 — **게이트 조건: 결함 대기 표 0**(D-067과 같은 원칙 — 번역이 길어지면 진짜 언어에서 같은 결함) · D-Q2 = W2 기준 그림은 게이트 실행 후보를 사람이 보고 승인한 뒤 Queen이 커밋(사람 확인 대기 항목) · D-Q3 = UX-H02 화면끼리 자리 차이(설정 ← vs 퍼즐 ☰ 57 px)는 보고 줄 + 사람 확인, R-β 점검 · CR-D1 = UI_UX_SPEC 0.4.9(Queen, 이 기록) · CR-D2(전환 예산 `world_enter_ms` 3000·`stage_enter_ms` 1500·`stage_exit_ms` 2000을 budgets.json에 · PERFORMANCE_PLAN §7.2 결과 `transitions[]`) · CR-D3(AUTO-P4-01 W1 전체 대본 · AUTO-UXH 실제 W1 실행 · BENCH-05 실행기) · **모듈 문장 글자 수 범주**(P4-C 요청 — `text_limits.json` 모듈 키 행, E-9) = 모두 **단계 4 P4-I** | `docs/phase-reports/PHASE4_NOTES_D.md` |
| D-080 | **Phase 4 2a P4-A 병합(Queen, 2026-12-08)**: 병합 653ac30(P4-A 91bfe0f, no-ff). Queen 대조 — 바뀐 파일 = 소유 경로만(StarRater · UnlockEvaluator · RewardCalculator · RewardGrant · 꾸미기·업적 정의 읽기 · ProgressionService · MissionService · StageOutcomeService · StageManager 사슬 연결(생성자·`stage_evaluated` 불변) · WorldManager P4 카드 · GameManager 미션 흐름 · 조립 루트 · 시험 3 · 견본 도우미 · 메모) · 더한 줄 개인 경로 0 · 커밋 4개 공개 신원·끝 두 줄 · run `20261208T104356Z-031ab20-s3kk`(`--phase 4`): ST-T01~10 · RW-T01~18 · IT-SM-01~11 = 39개 실행·통과 · testcase 1,117 · failed 1 = PS-T11(그 가지에 `tests/module` 없음 — main은 해소) · 부하 평균 16~17 첫 실행의 벽시계 4개 실패는 같은 suite 재실행 36/36(재현 안 됨) · 규칙 변이 8건 모두 해당 시험이 잡음. 대역 = InMemory 저장·모듈 원본(W1 대역 + W2 견본) — **실제 W1 데이터로 다시 돌기는 단계 4 P4-I**. main 통합 확인(이 병합 직전) run `20261208T103738Z-375d06f-tqbb`: testcase 1,140 · failed 0 · 필수 645 중 실행·통과 480 · missing 156 = 남은 작업자 몫과 정확히 같음. **결정**: CR-A1 = MissionService 마지막 선택 인수 `clock` 승인(application은 `Time` 금지) · CR-A2(정본에 없는 보조 이름) = 단계 6 정본 동기화 때 ARCHITECTURE §5.14.10·§6.5 "보조" 줄 · Q-A2(보석 id·사용 블록 기록 — StageResult에 칸 없음) = **StageResult에 선택 필드를 더하는 쪽**(DATA_MODEL §10.9), 구현은 **P6**(업적 카탈로그와 함께 — P4 게이트 무관, W1 업적은 월드 완료 하나). P4에서 저장 `gems_collected`·`blocks_succeeded_with`가 비는 것은 보고서 미구현 표에 · P4-M에: `get_achievement`·`get_cosmetic`은 P4-A의 `from_dict`를 쓴다 | `docs/phase-reports/PHASE4_NOTES_A.md` |
| D-081 | **Phase 4 P4-C 병합 · 단계 3 착수(Queen, 2026-12-08)**: **Q-P4-15 수정** — W1 모듈을 P4-M CLI보다 **먼저** main에 넣는다(병합 88ad4c2, P4-C 9725de0). 사유: 단계 2부터 모든 작업자가 `--phase 4`로 돌리고, 그 판정에서는 모듈이 있든 없든 CLI가 없으면 M1~M7·S1이 fail이라 먼저 넣어도 새 실패가 없다. 반면 늦추면 단계 3 P4-H(허브·오프닝 — 모듈 파일 소유)·P4-G(IT-MR 실제 W1)가 막힌다. Queen 대조 — 바뀐 파일 = P4-C 소유만 · 개인 경로 0 · 커밋 4개 공개 신원·끝 두 줄 · 병합 충돌 0 · main 확인 run `20261208T105410Z-88ad4c2-bmip`(`--phase 4`): testcase 1,187 · **failed 0** · 필수 645 중 실행·통과 527 · missing 109 = 남은 몫(M 46 · K 41 · G 15 · H 4 · I 3)과 정확히 같음 · fail 판정 = M1~M7·S1(CLI 없음)·R1·R3(창 모드 9 미실행)뿐 · core·presentation 코드에 `adventure_island` 문자열 0(R-8). **단계 3 착수**: 브리프 `PHASE4_STEP3_BRIEF.md` — P4-H(허브·훅·컷신·대화 + 단계 3 동안 `modules/adventure_island/**` 전부) · P4-U(메뉴 화면 + 새 화면 10종 UIManager 등록) · P4-R(퍼즐 위 화면 + xx 머리줄 고침 D-079) · P4-G(경로·조립·흐름 + ES-T03·T10 원형 재실행). `asset_keys.json` 단계 3 소유 = P4-R(효과음·편집기 키 — H는 요청). P4-M·P4-K는 단계 2 파일 그대로 계속 | `docs/phase-reports/PHASE4_STEP3_BRIEF.md` |
| D-082 | **Phase 4 P4-K · P4-M 병합 · W1 FULL PASS(Queen, 2026-12-08)**: 병합 66d8526(P4-K e00b676) → 02d0bc2(P4-M f4c5197), 둘 다 no-ff · 충돌 0. Queen 대조 — 바뀐 파일 = 소유 경로 + 승인한 소유 밖 수정(K N-K10: 스텁 단언 시험 2줄 · M Q-M2: P1 어휘 문제 시험 단언 1개(U-MS-19) · Q-M3: 성능 견본 `perf_worst` 정본 꼴 3곳) · 개인 경로 0 · 공개 신원·끝 두 줄. **main run `20261208T111100Z-02d0bc2-a4vy`(`--phase 4`): M1~M7·S1 처음 PASS — `adventure_island` FULL PASS · stages_solved 12 = stage_list 12 = SOLVE_CASE 12** · testcase 1,256 · 필수 645 중 실행·통과 606 · missing 29 · **시험 실패 4 = 통합 어긋남**(K의 실제 스캐너가 P1 견본 `valid/alpha_world`의 평범한 씬·재질을 거부 3 · M의 훅 견본 스크립트 거부 → MT-008 1) → K·M에게 돌려보냄("병합 가능 지점"을 먼저 병합). K가 찾은 실제 빈틈 둘을 막음: E-K1 씬 값 `Resource("x.gd")`만으로 로드 때 정적 초기화 실행 · E-K2 옛 C0b를 여러 줄 문자열 뒤 `static var`로 지나 C2에서 실행. **결정**: Q-K1 MT-084 문구 정정 수용 · Q-K2 호출 그래프 반복 상한 = 지금 안 넣음(builtin 신뢰 범위 안의 성능 한계 — 알려진 한계로 기록, R-α 재검토) · Q-K3 builtin 바이너리 경고 = 새 코드 없이 C0b·C4 경고 줄 · Q-K4 프로브 거절 = 새 코드 없이 `ok = false` + `rule_issues` · CR-K1(정본 §3.4.9·§3.6·§6)·CR-K2(`scene_perf_check` builtin 바이너리 경고)·CR-K4(`text_gate` 계층 규칙)·CR-K5(`scene_rules` 꼴 검사) = P4-K · inspect_scene 판정 자리(M CR-M2 ↔ K CR-K3) = 단계 6에서 하나로(지금 W1 FULL 통과) · CR-M1(조립 루트 CoreCatalogIndex) = 단계 3 P4-G · CR-M3 = P4-A 구현 완료 · CR-M4 `strip_module_uids.py` + MT-194 = P4-M · Q-M1(자산 크기 질의 정본 포트) = 단계 6 | `docs/phase-reports/PHASE4_NOTES_K.md` · `PHASE4_NOTES_M.md` |
| D-083 | **Phase 4 P4-M·P4-K 2차 병합 · main 녹색(Queen, 2026-12-08)**: 병합 cf3300a(P4-M 6b3753e — MT-008을 K의 실제 훅 견본 `valid_hooks/hook_demo`로: 원인 = M 대역 스크립트 `extends RefCounted`가 S-4 밖, 스캐너는 옳았음 · MT-194 + `tools/development/strip_module_uids.py` · K 스캐너 7코드 대기 0 · 꾸미기·업적 색인 켬) → 6bfac76(P4-K 49a5b89 — **거짓 양성 원인**: 규칙 없이 만든 검증기가 빈 허용 목록을 넘겨 스캐너가 "모두 거부" → `ModuleScriptRules` 정본 기본값·`effective`, 견본은 손대지 않음 · MODULE_SYSTEM 0.7.6(E-K1 값 생성자 행 · 프로브 로드 전 검사 · H-3 알려진 한계 · MT-084) · C4 builtin 바이너리 경고(소유 밖 견본·기대 2파일 — 승인) · 시험 전용 프로브 `without_text_gate()` + 계층 규칙 R-15 · MT-081·082·092·093). 개인 경로 0 · 충돌 0. **main run `20261208T115045Z-6bfac76-467a`(`--phase 4`): testcase 1,263 · 시험 실패 0 · V·M1~M7·S1·L1·T1·G1 PASS · 필수 645 중 실행·통과 612 · missing 24 = 단계 3·4 몫(G 15 · H 4 · I 3 · K의 MT-080·188 — H·G 병합 뒤) · fail 판정 = R1(missing)·R3(창 모드 9 미실행)뿐**. 남은 정본 문구(K CR-K6: MODULE_SYSTEM §2.1·§14.1 U-MS-20 · PERFORMANCE_PLAN §5.5 "C4 = 위반" → 경고 · M N-M16: §0 E-15·§10.1·MT-194 uid 겹침 6·첫 재가져오기 경고) = 단계 6 | `docs/phase-reports/PHASE4_NOTES_K.md` · `PHASE4_NOTES_M.md` |
| D-084 | **Phase 4 단계 3 병합 · 통합 라운드(Queen, 2026-12-08)**: 병합 7beb81a(P4-R) · 151d8f7(P4-G — 그 앞에 소유자 없던 `test_puzzle_assembly` 일시정지 기대를 P4 원형으로 맞춤, Q-G1) · c0d4981(P4-H) · 37b2351(P4-U), 모두 no-ff · 충돌 0 · 개인 경로 0 · 공개 신원·끝 두 줄 · core·presentation 코드에 module_id 문자열 0. 각 가지 실행: R `20261208T115821Z-8ca85fc-cmcm`(C6 실패 0 — xx 머리줄 결함 고침 + `XX_PENDING` 표 지움, 되돌림 변이 816줄 잡힘 · 창 시험은 화면 잠김으로 미판정) · G `20261208T120337Z-1d56e0e-km8k`(실패 0, 15 ID + ES-T03·T10 원형) · H `20261208T121232Z-0c2556e-5eyz`(실패 0, MT-095·096·098·099, 실제 스캐너로 W1 CLI PASS) · U `20261208T123156Z-efccd1b-u0nz`(main + U — 실패 13, 모두 남의 몫). main(H 병합 뒤) `20261208T122611Z-c0d4981-g9b1`: testcase 1,342 · M1~M7·S1 PASS · missing 5(IT-LO-02 · SCN-04 · SCN-05 = 단계 4 · MT-080 · MT-188 = P4-K). **화면이 처음 서로 붙어 생긴 실패**(첫 실행 화면 등록 · 안내 카드 · 허브 화면 배치 · LK-T02 객체 수 −1 · PENDING OFF-2) → **통합 수정 작업자 P4-I1**(`PHASE4_STEP4_BRIEF.md` §1 — 판정: 첫 실행·Esc 카드 닫기 = 제품이 맞고 시험 준비를 고침, 허브 화면 배치 = 제품 고침, LK-T02 = 원인 찾기(허용 오차는 Queen 승인), PENDING 0이 게이트 조건). P4-K는 MT-080·188을 이어서. **결정**: Q-R1 안내(카드·코치·첫 말풍선) = 그 섬 첫 진입 기록이 있을 때만 — 실제 흐름은 늘 허브를 거침(R-β 재검토) · Q-H1 500 ms 초과로 훅을 끌 때 코드 = `HOOK_TIMEOUT` · Q-H2 컷신 60 s 초과 뒤 대체 카드를 다시 틀지 않고 흐름을 잇는다(N-H04) · Q-H3 NPC 머리 위 기호 = UI_UX_SPEC WF-04(`!`·`?`·`…`), GAME_DESIGN 표는 단계 6에 맞춤 · Q-G2·Q-G3 = 단계 6 정리 · CR-U1(이야기 다시 보기 흐름)·CR-U2(`set_content_provider`)·text_limits 범주(CR-U3·CR-H4·모듈 키) = P4-I1 · CR-R1~R3(키 이름·별 기준 읽기·소리 키 이름 정본) = 단계 6 | `docs/phase-reports/PHASE4_STEP4_BRIEF.md` · `PHASE4_NOTES_{R,G,H,U}.md` |

## 3. 용어집 (한국어 ↔ 영어 식별자) — 모든 문서가 이 표기를 쓴다

| 한국어 | 영어 / 식별자 | 뜻 |
|---|---|---|
| 보코 | `Boko` | 브랜드명이자 주인공 캐릭터 이름 |
| 월드 | World | 학습 주제가 하나인 섬. 모듈 하나 = 월드 하나 |
| 월드 모듈 | World Module (`module_id`) | `modules/<module_id>/` 디렉터리 단위 콘텐츠 패키지 |
| 매니페스트 | `manifest.json` | 모듈 신원·버전·호환성·목록 |
| 월드 정의 | `world.json` | 월드 메타데이터(표시 이름, 테마, 잠금 해제 조건, NPC 등) |
| 스테이지 | Stage (`stage_id`) | 퍼즐 하나(격자 보드 + 목표 + 허용 블록) |
| 미션 | Mission | 스테이지를 이야기로 감싼 과제(누가 무엇을 부탁하나) |
| 허브 / 월드맵 | Hub (월드 섬, 탐험 모드) / World Map (전체 섬 지도, 월드 선택) | |
| 탐험 모드 / 퍼즐 모드 | Explore Mode / Puzzle Mode | D-004 |
| 보드 | Board | 퍼즐 모드의 격자 판 |
| 칸 · 타일 | Cell · Tile (`tile_type`) | 격자 위치 · 그 칸의 지형 종류 |
| 오브젝트 | Entity (`entity_type`) | 칸 위의 동작 요소(보석, 스위치, 문, NPC 등) |
| 메커닉 레지스트리 | MechanicRegistry | Core가 제공하는 tile/entity 타입과 규칙 목록 |
| 액터 | Actor | 보드 위에서 프로그램이 움직이는 캐릭터(보코) |
| 블록 | Block (`block_id`) | 팔레트에서 고르는 명령·제어·조건·값 단위 |
| 블록 정의 | BlockDefinition | 블록 하나의 메타데이터(원문 §5.2 속성 10종) |
| 블록 팔레트 | Palette | 스테이지가 허용한 블록 목록 |
| 프로그램 영역 | Program Area | 블록을 조립하는 작업 영역 |
| 프로그램 | Program / ProgramModel | 조립 결과(AST) |
| 노드 | Node (`node_id`) | AST의 한 원소 (Godot Node와 구분: 문서에서는 "AST 노드"라고 쓴다) |
| 검증기 | ProgramValidator | 실행 전 구조·규칙 검사 |
| 인터프리터 | ProgramInterpreter | AST를 단계 실행하는 VM |
| 실행 세션 | ExecutionSession | 한 번의 실행(토큰·한도·상태) |
| 명령 | Command | 인터프리터가 내보내는 동작 요청(move, turn, jump, interact, wait) |
| 시뮬레이션 이벤트 | SimulationEvent | 명령을 보드에 적용한 결과(이동함, 막힘, 떨어짐, 수집함 …) |
| 실행 / 한 단계 / 중지 / 초기화 / 힌트 | Run / Step / Stop / Reset / Hint | 하단 제어 버튼 |
| 초기화 | Reset | 보드·캐릭터만 처음 상태로 되돌린다. 실행하지 않는다. 프로그램(블록)은 그대로 |
| 재시작 | Restart | 초기화 후 곧바로 처음부터 다시 실행 (원문 §5.3 "재시작") |
| 도전 스테이지 | Challenge Stage | 레벨 5(문제 해결) 조합 과제 스테이지 (D-019) |
| 허용 확장 지점 | Script Hook (추상 클래스) | builtin 모듈 Optional Script가 상속해야 하는 Core 정의 기반 클래스 (D-008) |
| 앱 서비스 | AppServices | Composition Root가 만든 서비스 묶음 (D-029) |
| 구성 루트 | Composition Root | `presentation/app/composition/` — 구체 클래스를 생성·주입하는 유일한 곳 |
| 월드 포트 | ProgramWorldPort | 인터프리터가 보드를 감지·명령 적용하는 domain 포트 |
| 표현 포트 | CommandPresenterPort | 시뮬레이션 이벤트를 애니메이션으로 재생·완료 대기 |
| 실행 세대 | Run Generation | 실행마다 올라가는 번호. 늦게 도착한 콜백을 버리는 기준 |
| 훅 호스트 · 파사드 | HookHost · Facade(3종) | builtin 모듈 Script Hook을 로드·호출하는 presentation 구성요소와 훅에 넘기는 제한 API |
| 보이는 단계 | Visible Step | Step 1회 단위 — 문장 블록 하나 진입 또는 단위 명령 하나 (CODING_ENGINE) |
| 단위 명령 | Unit Command | 보드에 적용되는 최소 명령. `move_forward(3)` = move 3개, 각 1틱 |
| 무한 반복 감지 | Endless-loop Detection (`endless_loop`) | 반복 머리에서 (VM 상태, 보드 상태, `tick mod L`)이 되풀이되면 즉시 종료 실패 |
| 경고 | Warning | 비종료 실패 설명(D-032) — 보코 제자리, 프로그램 계속, 노랑 표시 |
| 목표 | Goal | 스테이지 완료 조건 |
| 별점 | Stars (1–3) | 성공 시 평가. 성공하면 최소 1개 |
| 기준 블록 수 | Par | 3별 기준 블록 수 |
| 코인 | Coin | 보상 화폐(꾸미기 구매) |
| 경험치 | XP | 누적 성장 지표 |
| 보석 | Gem | 스테이지 안 수집 아이템 |
| 꾸미기 | Cosmetic | 보코 외형 아이템 |
| 업적 | Achievement | 조건 달성 배지 |
| 힌트 단계 | Hint Level 1–3 | 단계적 힌트 |
| 캐릭터 리그 | CharacterRig | 캐릭터 모델·애니메이션 교체 경계 |

## 4. 블록 ID 기준 목록 (CODING_ENGINE이 속성을 채우고, GAME_DESIGN은 이 ID만 쓴다)

새 블록이 필요하면 CODING_ENGINE 작성자만 추가하고 "브리프 변경 제안"에 적는다.

| 레벨 | block_id | 표시(ko) | 비고 |
|---|---|---|---|
| L1 | `move_forward` | 앞으로 가기 | 파라미터 `steps` (기본 1) |
| L1 | `move_backward` | 뒤로 가기 | `steps` |
| L1 | `turn_left` / `turn_right` | 왼쪽/오른쪽으로 돌기 | |
| L1 | `jump` | 점프 | 앞 칸으로 높이 차 ±1 이동(세부는 CODING_ENGINE) |
| L1 | `wait` | 기다리기 | |
| L1 | `interact` | 상호작용(손) | 칸·앞의 대상에 따라: 줍기 / 스위치 켜기 / NPC에게 주기·말하기 — 원문 §5.1 상호작용 |
| L2 | `repeat_times` | N번 반복 | 중첩 허용 |
| L2 | `repeat_until` | ~할 때까지 반복 | 원문 "Repeat" 해석 1. 무한 루프는 한도로 방지 |
| L2 | `repeat_forever` | 계속 반복 | 원문 "Repeat" 해석 2 (D-027). 목표 달성·실패·한도에서 종료 |
| L3 | `if` / `if_else` | 만약 / 만약-아니면 | |
| L3 | `sense_blocked` | 앞이 막혔나? | 장애물 확인 |
| L3 | `sense_item` | 아이템 위인가? | 아이템 확인 |
| L3 | `sense_goal` | 목표에 도착했나? | 목표 도달 여부 |
| L4 | `function_define` / `function_call` | 함수 만들기 / 함수 부르기 | v1 함수는 매개변수 없음(미결정으로 표기) |
| L4 | `variable_set` / `variable_change` | 변수 정하기 / 변수 바꾸기 | |
| L4 | `value_number`, `value_variable`, `op_add`, `op_subtract`, `op_multiply`, `compare_less`, `compare_equal`, `compare_greater` | 값·계산·비교 | 간단한 계산 |
| L5 | `logic_and`, `logic_or`, `logic_not` | 그리고/또는/아니다 | 복합 조건 |

## 5. 메커닉 기준 목록 (DATA_MODEL이 형식화, MODULE_SYSTEM이 검증, GAME_DESIGN이 사용)

- tile_type: `ground`, `void`(떨어짐), `water`(떨어짐과 같은 실패, 표현만 다름), `wall`(통과 불가), `goal`
- entity_type: `gem`, `coin`, `key`, `package`(배달 물건), `switch`, `door`, `bridge`(스위치로 펼침), `npc`, `obstacle`(바위·상자), `conveyor`, `device`(W2 활성화 장치), `fuel_cell`(W4), **`timed_platform`(D-031, 주기적으로 나타나는 구름 발판)**
- 추가가 필요하면 DATA_MODEL 작성자(아키텍트)에게만 권한이 있고, 다른 작성자는 "브리프 변경 제안"에 적는다.

## 6. 파일 담당 (같은 파일을 두 작업자가 쓰지 않는다)

| 작업자 | 쓰는 파일 | ADR 번호 대역 |
|---|---|---|
| Queen | `docs/_shared/*`, `docs/README.md`, `docs/phase-reports/*`, `docs/reference/*`, 루트 `README.md`·`CHANGELOG.md`·`.gitignore` | — |
| A1 기술 스파이크 | `docs/architecture/TECH_SPIKE_REPORT.md`, `docs/architecture/spike/**` | ADR-0001, ADR-0002 |
| A2 아키텍트 | `docs/architecture/ARCHITECTURE.md`, `docs/architecture/DATA_MODEL.md` | ADR-0003 ~ ADR-0011 |
| A3 PRD | `docs/PRD.md` | (없음) |
| B1 코딩 엔진 | `docs/coding-system/CODING_ENGINE.md` (+ `docs/coding-system/*`) | ADR-0012 ~ ADR-0014 |
| B2 모듈 시스템 | `docs/module-system/MODULE_SYSTEM.md` (+ `docs/module-system/examples/*`) | ADR-0015 ~ ADR-0017 |
| B3 게임 디자인 | `docs/game-design/GAME_DESIGN.md` (+ `docs/game-design/worlds/*`) | ADR-0018 ~ ADR-0019 |
| B4 UI/UX | `docs/game-design/UI_UX_SPEC.md` (+ `docs/game-design/wireframes/*`) | ADR-0020 |
| B5 품질 (B1·B2 완료 후) | `docs/quality/TEST_PLAN.md`, `docs/quality/PERFORMANCE_PLAN.md` | ADR-0021 ~ ADR-0023 |
| 공통 | `DATA_MODEL.md`·`ARCHITECTURE.md`는 A2 소유 — 다른 작업자는 **고치지 않고** 자기 문서의 "DATA_MODEL 변경 제안" 절에 적는다(Queen이 모아 반영) | |

ADR 파일명: `docs/adr/ADR-00NN-<kebab-case-title>.md`. 대역을 다 쓰지 않아도 된다(번호 공백 허용).

## 7. 문서 작성 규칙

1. **원문 축소 금지**: 원문 요구를 빼거나 약하게 바꾸지 않는다. 바꿔야 하면 "변경 제안(사유·영향)"으로 적고 미결정에 올린다 (원문 §18).
2. **사실과 추정 구분**: 측정·확인한 것은 출처(명령·파일·URL)를 붙이고, 추정은 "추정"이라고 쓴다. 실행하지 않은 것을 통과했다고 쓰지 않는다.
3. **Mock/임시와 실제 구분** (원문 §16-5,6).
4. 각 문서 첫머리: 목적, 범위, 관련 문서, 관련 REQ ID. 끝머리: 미결정 사항, 브리프 변경 제안(있으면), 변경 이력.
5. 인터페이스는 GDScript 시그니처로 적는다(정적 타입). JSON 스키마는 예시 JSON + 필드 표(이름·타입·필수·설명·검증 규칙).
6. 다이어그램은 Mermaid 또는 ASCII.
7. ADR 형식: 제목 / 상태(Proposed — Phase 0 승인 시 Accepted) / 날짜 / 맥락 / 결정 / 근거 / 대안과 기각 이유 / 결과(장단점·후속 작업) / 관련 REQ·문서.
8. 어린이 관점 확인: 기능마다 "8~12세 아이가 이걸 어떻게 겪나?"를 한 번 묻는다 (원문 최종 지시).
9. 외부 서비스·유료 API·네트워크 의존을 넣지 않는다.
10. vault(옵시디언) 등 저장소 밖 경로에 쓰지 않는다. 임시 파일은 각자 스크래치 하위 폴더 `<scratchpad>/<작업자ID>/`.

## 7.5 수정 라운드 1 Queen 결정 (QD-1~10)
`docs/_shared/review/FIX_ROUND_1.md`의 QD-1~10은 **D-번호와 같은 효력의 Queen 결정**이다(새 D-번호로 다시 매기지 않는다 — PRD는 해당 REQ 문구로 이미 반영, PRD BP-12). 요지: QD-1 InstantPresenter·VirtualClock = application 제품 코드 / QD-2 CPU·GPU 사용량 모니터링 축소 금지 / QD-3 무응답 결정은 원문 축소 쪽 기본값 금지(판정 불가 → 이름 지정 승인) / QD-4 주요 기술 결정 = ADR(ADR-0024~0026 추가) / QD-5 설계 문서마다 REQ 추적표 / QD-6 아키텍처 검토 = 독립 검토자 체크리스트 + `review/ARCH_REVIEW.md` / QD-7 W2 해금을 급경사 스테이지에 묶지 않음·도입 스테이지 max_blocks ≥ par+2·새 블록 1개 원칙·s01·s02 즉시 성공 / QD-8 일시정지 메뉴에 "다시 실행" / QD-9 표시 색: 종료 실패·블록 수 한도 도달/초과 = 주황, 실행이 계속되는 비종료 경고(D-032) = 노랑(빨강 쓰지 않음, F3 제안 확정) / QD-10 월드별 독립 실행 = 개발용 런처 + 모듈 단독 검증 CLI(확인 권장). 보고형 게이트(PROC-124·174)는 원문 문장의 직역 해석으로 본다(축소 아님, PRD CHG-15 b1).

## 8. A1 기술 스파이크가 실측한 함정 (모든 작업자 필독 — 근거: `docs/architecture/TECH_SPIKE_REPORT.md`)
- Godot headless는 파싱 오류·`push_error`·호출 함수 런타임 오류에도 **exit 0**, 일부 오류는 **끝나지 않음** → 모든 Godot 호출에 외부 타임아웃, 판정은 ADR-0002의 V1~V7(Logger·XML `<failure>/<error>` 수·testcase 수)로.
- `--import` 전에는 `class_name`이 해석되지 않는다 → CI·테스트는 항상 `--import` 먼저.
- 테스트 프레임워크 = **GdUnit4 6.2.3**(ADR-0002, `report/godot/push_error=true`).
- 내보낸 빌드의 `DirAccess`는 `.import`/`.remap` 이름을 준다 → 모듈 나열은 `ResourceLoader.list_directory()`, 존재 확인은 `ResourceLoader.exists()`.
- Godot `JSON`은 끝 쉼표·중복 키를 허용하고 정수를 float로 읽는다 → 모듈 검증기가 중복 키·정수 필드를 별도 검사. `get_error_line()`은 0부터.
- `load(path).new()`는 추상 클래스도 만들고 추상 메서드 호출은 조용히 null → 동적 생성 전 `is_abstract()` 검사. 깨진 스크립트 `load()`도 non-null.
- GDScript 4.7: `@abstract` 클래스·메서드, typed Array/Dictionary, 가변 인자 가능. `interface`/`trait` 키워드 없음. 경고→오류는 항목별 `debug/gdscript/warnings/<이름>=2`.
- Compatibility 렌더러는 자동 배칭이 없다 → 반복 타일·소품은 **MultiMesh**(draw call 1,176→32 실측). 색감이 Forward+보다 밝고 채도 낮음 → 아트 값은 Compatibility에서 맞춘다.
- 기본 폰트에 한글 없음 → 한글 OFL 폰트 동봉 필수(D-013). 폰트를 얕게 `duplicate()`하면 글리프 깨짐.
- **(B5 실측) GdUnit4 CLI 기본값은 fail-fast** — `-c` 없이 돌리면 실패한 suite의 나머지 테스트가 실행되지 않는데 XML은 `skipped="0"`·루트 `tests`를 그대로 둔다 → `-c` 필수, testcase 수는 suite별 `<testcase>` 요소로 센다(TEST_PLAN, ADR-0021).
- (B5 실측) headless에서는 렌더 모니터(draw call 등)가 0 → 렌더 성능은 창 모드 벤치 빌드로만. 초기 로딩은 엔진 밖 시계로 잰다. 첫 실행이 약 5배 느렸다 → 냉시작/온시작을 분리 측정.
- **(R3 실측) 스크립트 없는 `.tscn`도 코드를 실행한다** — 자동 재생 AnimationPlayer method 트랙·AnimationTree `advance_expression`이 `/root/…` 노드 메서드를 호출(D-030 개정). **`preload("../x.gd")` 상대 경로·`load("uid://…")`는 경로 문자열 검사를 우회**한다 → 계층 검사는 경로를 풀어서 판정(QD-15).
- **(R3·G3 실측) `.tscn` `ext_resource`는 uid가 path보다 우선**한다 — path는 모듈 안, uid는 Core 씬이면 실제로 Core 씬이 인스턴스화된다. 모듈 폴더를 복사하면 uid가 겹쳐 **원본이 복사본을 인스턴스**한다 → uid를 먼저 풀고 path와 다르면 오류(`SECURITY_SCENE_UID_MISMATCH`), 복사 뒤 uid 끊기. 엔진 파일 로그를 끄려면 `enable_file_logging`과 `.pc` 키를 **둘 다** false(하나만이면 무시됨, 켜 두면 두 번째 인스턴스가 첫 인스턴스 로그 이름을 바꾼다).
- **(V1 실측) Godot 4.7에는 네이티브 `Logger` 클래스가 있다**(4.5+ `OS.add_logger`용) — `class_name Logger`는 `Parse Error: Class "Logger" hides a native class` → BoKo 로거는 `BokoLog`. `ProjectSettings.get_setting()`은 기능 덮어쓰기(`.pc` 등)를 반영하지 않는다 → 설정 고정값 검사는 `get_setting_with_override()`.
- **(B4 실측) `SubViewportContainer(stretch=true)`는 논리 크기로 렌더한다** → 고해상도에서 흐림. TextureRect + 물리 픽셀 크기 계산(ADR-0020). 또 1280×720 창에서 64 px 버튼이 실제 43 px로 줄어든다 → D-036 자동 배율.
- **(B2 실측) 씬·스크립트는 `load()`만 해도 `_static_init` 등 코드가 실행된다** → 부팅 시 모듈 스크립트·스크립트 포함 가능 씬을 로드해 "검사"하면 이미 늦다. 텍스트 수준 검사 → 조건 충족 시에만 로드(MODULE_SYSTEM). external은 끝까지 로드하지 않는다.
- (B2 실측) Godot JSON은 중복 키를 오류 없이 받아 **뒤 값으로 조용히 덮는다**(예: `module_version`) → 어휘 검사는 CI·external·디버그 부팅에서 필수(ADR-0015).

## 9. 변경 이력
| 날짜 | 내용 |
|---|---|
| 2026-11-28 | 최초 작성 (D-001~D-025) |
| 2026-11-28 | PRD BP-1~8 반영: D-008 개정(Optional Scripts 유지·조건부 실행), D-023·D-024 보완, D-026(실패 압박 완화), D-027(`repeat_forever` 추가), D-028(기기 리스크), 용어 4개 추가(Reset/Restart/Challenge Stage/Script Hook), §8 스파이크 함정 |
| 2026-11-28 | A2 제안 반영: D-029(Autoload=App 하나), D-030(builtin 씬도 스크립트 금지, unlock·순서는 world.json), 로컬라이즈 키 예시 `.s01`, 용어 6개 |
| 2026-11-28 | B1 반영: D-031(tick + `timed_platform`으로 wait 의미 부여), D-032(경고 vs 종료 실패 구분) |
| 2026-11-28 | B2 반영: §8 함정 2개(load 시 코드 실행, JSON 중복 키 덮어쓰기), D-033(모듈 자산 허용 목록, 셰이더·폰트 금지), D-034(어휘 검사 단계·번역 도메인) |
| 2026-11-28 | B4 반영: D-035(문구 톤), D-036(UI 배율 자동), D-037(퍼즐 3D = SubViewport), §8 함정 1개 |
| 2026-11-28 | B3 반영: D-031 보충(사라지는 구름 위 → 떨어짐), D-038(세계관·스테이지 44·별점 규칙 기본안) |
| 2026-11-28 | B5 반영: §8 함정 2개(GdUnit4 fail-fast `-c`, headless 렌더 모니터 0·냉/온시작), D-028 보충(판정 값 4종, 판정 불가 ≠ 통과) |
| 2026-11-28 | I2 모순 보고 처리: D-031 감지 시점 = tick+1(U-DM-17 해소), D-012 키 예시 `.stage.s01` 로 정정(DATA_MODEL 정본), D-036 64 px 기준 통일(논리 px + 배율 하한 1.0 → 실제 px ≥ 64) |
| 2026-11-29 | §7.5 수정 라운드 1 결정 QD-1~10 편입(PRD BP-12), 보고형 게이트 해석 확정 |
| 2026-11-29 | F1 반영: 용어 4개(BP-CE-1 수용), D-035 보충(블록 설명·학습 가이드 해요체 허용, U-CE-16) |
| 2026-11-29 | R3 독립 아키텍처 검토 반영: D-030 개정(실행 가능한 데이터 금지), §8 함정 1개, 수정 라운드 2 결정 QD-11~15(`review/FIX_ROUND_2.md`) — QD와 같은 효력 |
| 2026-11-29 | G3 반영: §8 함정(uid 우선·폴더 복사 uid 중복·엔진 파일 로그 `.pc` 키) |
| 2026-11-29 | V1 반영: §8 함정(네이티브 `Logger` 이름 충돌 → `BokoLog`, `get_setting_with_override`) |
| 2026-11-29 | D-039 Phase 0 승인 기록, §1 Git 줄 갱신 |
| 2026-11-29 | D-040 Phase 1 중 사용자 결정(OD-03·05·06·23) |
| 2026-11-29 | D-041~D-043 Phase 1 P1-A 검토 결정(도구 도입 Phase·CoreDataLoader 예외·표기 정정) |
| 2026-11-29 | D-044·D-045 Phase 1 단계 1 결정 요청 처리·뒤 Phase 전제 계획 ID 변형 규칙 |
| 2026-11-29 | D-046 정본 동기화 (나) 11건 결정 |
| 2026-11-29 | D-047 gdlint 미적용 결정, D-048 수정 라운드 사전 승인 계약 변경 |
| 2026-11-29 | D-049 Phase 1 승인·OD-20 결정 |
| 2026-11-30 | D-050 Phase 2 착수 사용자 결정 |
| 2026-12-05 | D-051 Phase 2 수정 라운드 사전 승인 결정 |
| 2026-12-05 | D-052 사용자 결정: MAN-P2-02·03·효과음 = 자동 대리 점검, 사람만 할 수 있는 항목은 목록으로 남겨 나중에 알림 |
| 2026-12-05 | D-053 P2-AUTO 결과에 따른 Queen 결정(카메라 판정 수치·울타리·꾸밈 충돌·효과음 기준·수정 라운드 2) |
| 2026-12-07 | D-054 Phase 2 승인(사람 확인 항목·Windows 측정은 나중에) · D-055 Phase 3 착수 사용자 결정(OD-13~17 권장안) |
| 2026-12-07 | D-056 Phase 3 착수 Queen 계약 결정(C-1~C-16·D-047 재결정·Q-AUTO-2) |
| 2026-12-07 | D-057 Phase 3 단계 0·1 계약 변경 요청 처리(CR-1~20) |
| 2026-12-07 | D-058 Phase 3 단계 2 결정 요청 처리 |
| 2026-12-07 | D-059 xx 길이 스트레스(Compact 제어 바 보고 줄·실패 패널은 고침) · D-060 UX-A10 칸 크기 실측 기준 · D-061 단계 3 결정 요청 처리 |
| 2026-12-07 | D-062 UX-A10 hills_8x8 = 콘텐츠 한계 탐침(기준 유지) · 단계 4를 조립 H·측정 M으로 나눔 |
| 2026-12-07 | D-063 Phase 3 단계 4 조립 병합(UX-A03 보이는 사각형 판정·ES-T09 벽시계 기록 전용 수용) |
| 2026-12-08 | D-064 Phase 3 측정 병합(VM 프레임 비용 결함 승격 · C6 2,400 s 잠정 · Windows zip 사람 몫) · R-α 결과 |
| 2026-12-08 | D-065 R-β 결과 · 단계 6 결정(목록 Q1~Q18 · 실행 시각화 범위 · 계약 C6-1~C6-7 · 작업자 P3-I·J·K·L·N) |
| 2026-12-08 | D-066 단계 6a 병합(P3-N·L·I·J) · M1 549.67 → 20.82 µs/단계 · 결정 요청 처리 · 6b P3-K 범위 |
| 2026-12-08 | D-067 단계 6b 병합(P3-K) · M1 실제 프레임 109.6 → 1.42 ms · 변이 18/18 · 게이트 전 수정 K-D1·창 프레임 회귀(P3-J2) · 열쇠 정의 변경은 P6 |
| 2026-12-08 | D-068 게이트 전 수정 병합(P3-J2) · K-D1 고침 · 창 프레임 회귀 원인 = 6a 화면 코드 → 실행 중 p50 −23 · −25 % · CR-J2-3 반영, 나머지 CR-J2 = P4 |
| 2026-12-08 | D-069 게이트 1·2회차 FAIL(UX-A03 · UX-A09 창 그릴 수 없음) 원인 = GdUnit 도구의 창 최소화를 P3 창 suite가 되살리지 않음 → 시험 2파일 고침 |
| 2026-12-08 | D-070 게이트 3회차 PASS · ES-T05 시간 하한 흔들림(88 ms < 90) 고침 — 명세 100 ms − 가장 긴 프레임 · W1 타임아웃 1,200 s 그대로(실측 최대 171.5 s × 5) |
| 2026-12-08 | D-071 Phase 3 승인(사람 확인 1~12는 나중에 · §7 미룸 수용) · D-072 Phase 4 착수 사용자 결정(OD-18·19·21·22·25 권장안 · OD-24 해당 없음) |
| 2026-12-08 | D-073 Phase 4 착수 사용자 결정 2(OD-08 · OD-11 · 끈기 보너스 · 사람 몫 처리 — 모두 권장안) · D-074 Phase 4 착수 계획 · Queen 계약 결정(PHASE4_PLAN 부록 A·B·C) |
| 2026-12-08 | D-075 Phase 4 단계 0 병합(P4-S) · 계약 변경 요청 CR-S1~S8 처리(평가 사슬 표 경로 = ProgressionService 질의 `reward_input`) |
| 2026-12-08 | D-076 Phase 4 단계 1 병합(P4-S 척추) · 결정 Q-S7~S10(레벨 보상 꾸미기 P4부터 지급 기록) · 2b P4-C 끝(기준 해답 30/30 일치) |
| 2026-12-08 | D-077 Phase 4 2b P4-W 병합(허브 생성기·효과·배치기) · CR-W2 DATA_MODEL 0.7.9 · CR-W1·W3·W4 = 단계 3 |
| 2026-12-08 | D-078 Phase 4 2a P4-T 병합(MT B~F군 61) · 검증기 대기 7건 → P4-M(CR-T1), 게이트 조건 PENDING 0 |
| 2026-12-08 | D-079 Phase 4 2b P4-D 병합(도구·자동 점검 틀·W2) · xx 머리줄 ↷ 밀림 = 단계 3 P4-R 제품 고침(게이트 조건 결함 대기 0) |
| 2026-12-08 | D-080 Phase 4 2a P4-A 병합(진행·평가 사슬 39 ID) · main 통합 확인 failed 0 · 보석·사용 블록 기록 = StageResult 선택 필드(P6) |
| 2026-12-08 | D-081 P4-C 병합(W1 모듈 — CLI보다 먼저, Q-P4-15 수정) · main failed 0 · 단계 3 착수(H·U·R·G) |
| 2026-12-08 | D-082 P4-K·P4-M 병합 — W1 FULL PASS(M1~M7·S1 처음 PASS) · 통합 어긋남 시험 4개는 K·M이 고침 |
| 2026-12-08 | D-083 P4-M·P4-K 2차 병합 — main 시험 실패 0 · missing 24 = 단계 3·4 몫 |
| 2026-12-08 | D-084 단계 3 병합(R·G·H·U) · 화면 통합 실패는 통합 수정 P4-I1 · 결정 Q-R1·Q-H1~H3 |
