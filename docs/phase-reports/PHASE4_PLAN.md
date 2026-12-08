# Phase 4 — First Playable World (Adventure Island) 착수 계획 (Queen, 2026-12-08)

- **원문 §13 Phase 4 목표**: Adventure Island를 실제로 플레이할 수 있는 첫 번째 월드로 — 월드 선택 · 스테이지 선택 · 미션 시스템 · 코딩 블록 · 3D 캐릭터 실행 · 목표 판정 · 보상 · 진행률 저장. **게이트**: 처음부터 끝까지 플레이 가능 · 핵심 미션 완료 가능 · 학습 목표 달성 여부 확인 · UI/UX 검증 · 통합 테스트 통과.
- **게이트 판정(TEST_PLAN §6.2)**: REQ-PROC-141(SCN-04 headless + 창 1회 · MAN-P4-01 · `adventure_island` FULL PASS · CT-T01~T08) · 142(W1 예시 미션 유형 스테이지 전부 TP-SOLVE) · 143(① SCN-05 + 완료 기록으로 달성 계산 ② 개념 퀴즈 — **미실시**, D-072) · 144(① UX-A01~A11 실패 0 ② 작성자 아닌 리뷰어 UX-H01~H14 ③ 어린이 확인 — **판정 불가**, D-072 ④ T1~T6을 막는 '상' 문제 0) · 145(IT-CE·IT-SM·IT-MR·IT-SL·IT-LO 실패 0 — R3 회귀 IT-CE-14·15·IT-MR-05·IT-SM-11·IT-SL-09·10 포함). 기준이 여럿인 행은 기준마다 판정하고 행 값은 가장 나쁜 값(G-RULE-7).
- **사람 몫(D-052 · D-073)**: MAN-P4-01(사람 1회 수동 플레이)과 UX-H01~H14(작성자 아닌 어른 리뷰)는 **자동 대리 점검으로 객관 몫을 확인**하고(AUTO-P4-01 · AUTO-UXH — 검출기마다 넣은 고장 시험 포함), 사람 몫은 "사람 확인 대기" 목록 → 게이트 때 **기준 이름을 지정한 승인**을 받는다. REQ-PROC-144 ③은 판정 불가 그대로 이름 지정 승인 대상(대리 점검으로 바꾸지 않음 — G-RULE-6).
- **필수 계획 ID(`--phase 4`)**: P1 118 + P2 9 + P3 301 + **P4 217**(RW-T08 포함 — D-073으로 `tests/plan_decisions.json` RW-T08 = adopted) = **645**. 창 모드 필수 9개는 모두 P1~P3 ID라 `--windowed` 없이는 R3 실패. P4 배정 = 부록 A(Queen이 `planned_tests.json`과 기계 대조 — 217개, 중복·누락 0).
- **변형 실행(TEST_PLAN §5.7)**: ① **P1·P3 변형의 원형 재실행 의무(VR-4)** 13건 — 부록 B-1, 단계 4 P4-I ② P4가 새로 만드는 변형(원형 P5) — 실제 모듈 4개·W2가 입력인 ID(부록 B-2). 견본은 `tests/fixtures/modules/p4_*/`, 공개 API만, 머리 주석 `P4 변형 — 원형은 P5`.
- **계약**: ARCHITECTURE §5.12(Script Hook)·§5.14(매니저 공개 API)·§6.5(평가·보상 흐름)·§7.3·§7.4(월드 범위 로드)·§13 P4 행 · DATA_MODEL §7~§9·§11·§12 · MODULE_SYSTEM §2·§3·§5·§6·§9·§12 · GAME_DESIGN §4·§7·§8 · `docs/game-design/worlds/adventure_island.md` · UI_UX_SPEC §2·§6.11·§6.12·§11 · TEST_PLAN §3·§4·§5.7·§6.2·§7. 단계 0이 고정한 시그니처를 바꿔야 하면 멈추고 메모에 "계약 변경 요청"(ARCHITECTURE §13.1).
- **조사 근거**: 착수 조사 작업자 둘(읽기 전용 — 게이트·시험 배정 / 구조·콘텐츠·계약)의 결과를 Queen이 코드·문서와 대조했다. 주요 사실은 아래 "착수 조사 요점".

## 사용자 결정 (2026-12-08 — 모두 권장안)

| 항목 | 결정 | 계획에 미치는 것 |
|---|---|---|
| OD-18 스테이지 수 (D-072) | 44개, 모험섬 12 · 변형 보드 v1.1 | W1 `stage_list` 12 · CT-T03 표 값 확정 |
| OD-19 별 기준 (D-072) | 성공 ★ · 블록 ≤ 기준+2 ★★ · 블록·움직임 ≤ 기준 ★★★, 힌트·한 단계·재도전 차감 없음 | StarRater(P4-A) = GAME_DESIGN §7.2 · ADR-0018 그대로 |
| OD-21 저장 칸·별명 (D-072) | 1칸 · 별명 선택 입력(건너뛰기 기본) | 첫 실행 화면(P4-U) · `ProgressionService.set_nickname` |
| OD-22 보호자 (D-072) | 보호자 공간 + 어른 설명 + 문 2초 꾹 누르기 | 보호자 공간·배움 노트 화면은 UI_UX_SPEC 일정대로 **P6**(부록 C Q-P4-4). P4 = 일시정지 "👪 어른과 함께" 상자 |
| OD-25 스크립트 훅 (D-072) | builtin 모듈 3종(섬 연출 · 컷신 · NPC 대화 연출) | 3종 기반 전부 + W1 오프닝 컷신 실사용(Q-P4-6) |
| OD-24 (D-072) | 해당 없음(OD-23 플레이테스트 못 함) | 익명 기록 기능 만들지 않음 |
| OD-08 이름 (D-073) | 모두 승인(블록바람 군도 · 보코 · 탱글이 · 루미 · 바우 · 솔 할머니 · 별항구) | W1 대사·자막 그대로 작성 |
| OD-11 클릭 이동 (D-073) | 넣음 — P4 후반 여유 시, 아니면 P6 | 게이트 항목 아님. 단계 3 P4-H 여유 몫, 못 하면 P6 |
| 끈기 보너스 (D-073) | 넣음(첫 성공 전 실패 ≥ 1이면 XP +5, 스테이지당 1회) | RW-T08 필수(`plan_decisions.json` adopted) — DATA_MODEL §11.1 규칙 9 그대로 |
| 사람만 할 수 있는 게이트 몫 (D-073) | 자동 대리 점검 + 나중에 확인 | MAN-P4-01 · UX-H 리뷰 · H03·H04·H12 · MAN-SAFE-01 · MAN-BRAND-01 → "사람 확인 대기" + 이름 지정 승인 |
| (D-054·D-071 이어짐) | P2·P3 사람 확인 · Windows 측정 = 나중 | P4 보고서 "사람 확인 대기"에 다시 적는다 |

## 착수 조사 요점 (코드·문서 대조)

- **평가 사슬이 아직 없다**: StarRater는 0만 돌려주고(`core/domain/stage/star_rater.gd`), StageManager는 `run_concluded`를 구독하지 않으며 `stage_evaluated`를 보내지 않는다. MissionService·ProgressionService·RewardGrant는 빈 스텁, RewardCalculator·UnlockEvaluator는 없다. 받는 쪽(GameManager T8)은 있다.
- **저장 형식은 바꾸지 않아도 된다**: 저장 스키마 v1에 P4 필드(지갑·XP·미션·`first_entered_at`·`ui_state` 등)가 이미 있다. 위험은 내용 — P1~P3 개발 저장의 견본 모듈 기록·시험 허브 위치(주인 없는 기록 처리 SV-3로 확인).
- **모듈 검증 CLI가 P4 게이트에서 필수다**: `judge_ci.py`가 `--phase ≥ 4`이거나 `modules/`에 모듈이 하나라도 있으면 CLI 표식 줄(M1~M7)·풀이 가능성(S1)을 요구한다. 지금 `tools/module_validator/`와 `modules/`는 비어 있다 → **W1 모듈은 CLI 병합 뒤에 main에 넣는다**(Q-P4-15).
- **W1 콘텐츠 초안은 거의 다 있다**: `adventure_island.md`에 스테이지 JSON 12개 · 기준 해답 30개(성공 18 · 실패 예시 12) · world.json · NPC 3 · 미션 5 · 오프닝 컷신 6컷. **새 메커닉 0개.** 다만 기준 해답은 Phase 0 Python 시뮬레이터로만 검증됐다 → P4-C 첫날 제품 HeadlessRunner로 다시 대조. 영어 문장 약 120개 · 한국어 빈칸 약 30개는 새로 쓴다. s12 도착 칸이 ground라 깃발이 그려지지 않는다(→ goal 타일, 결과 불변 확인).
- **허브 아트를 모듈에 넣을 규약이 없다**: 모듈 씬은 스크립트·`groups=` 금지(D-030), Core 코드는 `adventure_island` 문자열 금지(R-8) → Q-P4-3(데이터 규약 `props`).
- **풀이 가능성 판정 도구끼리 충돌**: C7 S1은 `test_reference_solutions` suite의 통과 testcase 수 = 스테이지 수를 요구하고, V6은 suite의 testcase 수 = 정적 `func test_` 수를 요구한다. 매개변수 시험은 이름이 `func:i (…)`라 V6·R3에 모두 걸린다(애드온 소스 확인) → E-6.
- **W2가 있어야 하는 P4 ID**: RW-T16 · IT-SM-08 · IT-MR-02·03 · LK-T04 · SCN-04 "W2 열림" · CT-T07·T08 · MT-002·006·007·150(실제 모듈 4개) → 부록 B-2(P4 변형, 원형 P5).
- **시간**: 추정으로 C6 640~1,050 s · W1 390~830 s → 실측 × 5 규칙이면 지금 한도(C6 2,400 s · W1 1,200 s)를 넘을 수 있다. SCN-04 창 짝 시험은 GdUnit 시험 하나 기본 한도 300 s를 넘을 수 있다 → 단계 4 실측 → 단계 6 개정.

## 작업 분해 (같은 단계에서 같은 파일을 두 작업자가 고치지 않는다 — 공통 규칙은 `PHASE1_WAVE1_BRIEF.md` §2~§5, 단계마다 메인 `run_ci.sh` PASS 뒤 다음 단계)

| 단계 | 작업자 | 범위 | 작업 공간 |
|---|---|---|---|
| 0 | Queen + **P4-S** | Queen: 계약 결정 D-074(부록 C). P4-S: 아래 "단계 0 — 계약 목록" 1~8 반영 → **Queen이 diff를 직접 검토한 뒤** 메인 병합 | worktree |
| 1 | **P4-S 척추**(이어서) | Core 데이터 5종 실제 값(`core/data/progression/{rewards,xp_levels}.json` = GAME_DESIGN §7.3·§7.4 · `core/data/presentation/presets.json`(이름 목록 — Q-P4-12) · `core/data/modules/module_script_rules.json`(허용 식별자·`hook_bases`·`scene_rules` = MODULE_SYSTEM §6) · `core/data/learning/categories.json`) + 값 객체 읽기(`RewardTable`·`XpTable`·`PresentationPresets`·`ModuleScriptRules` from_dict) · `UnlockSpec`·`UnlockCondition` from_dict/to_dict · `StageDefinition` 읽기 접근자 · `presentation/module_hooks/**` 추상 3종·파사드 3종·뷰 2종 **완성본**(ARCHITECTURE §5.12.1·§5.12.2 — 스텁 아님) · 조립 루트에서 새 데이터 읽기·새 서비스 생성(스텁 주입) · `tests/support/` 새 대역(`module_fixture_patcher`·`raw_dir_module_source`·`fake_module_probe`·`flaky_headless_runner`·`ScenarioDriver` 시그니처 — 구현은 쓰는 작업자) · 값 객체 왕복 시험(ID 없음). **화면 ID를 UIManager에 등록하지 않는다**(등록 순간 일시정지 목적지·첫 실행 경로가 바뀐다 — 등록은 단계 3 소유자가 시험과 같은 커밋에서) | worktree |
| 2 | **P4-A 진행·평가 사슬** | `StarRater`(ST-T) · `RewardCalculator`(`RewardInput` — DATA_MODEL §11.1 규칙 1~10, 끈기 보너스 포함) · `UnlockEvaluator`(미등록 모듈 = 충족 간주, 저장 기록 우선) · `ProgressionService`(성공 적용·시도 기록·별명·첫 진입·`ui_state`·학습 목표 달성 계산) · `MissionService`(오퍼·수락·진행·완료·NPC 표시·다음 스테이지·허브 앵커) · `StageOutcomeService`(Q-P4-1) + StageManager ST-1·ST-5 연결 · WorldManager P4 카드(`unmet`·`assumed`·`completed`·별 합) · StageManager 잠금 평가 · GameManager P4분(next_stage 미션 흐름) — 39개 | worktree |
| 2 | **P4-M 검증기 FULL·CLI** | ModuleValidator G0·G7·G9·FULL F1·F2·F4(생성자 `core_catalogs`·`script_rules`·`solutions` — 계약 변경 AD-4) · `StageSolutionChecker`(F3 — 제품 HeadlessRunner, 2회 결정성) · `validate_set` · WorldRegistry P4 질의 · `tools/module_validator/**`(CLI · `RawDirModuleSource` · 표식 줄 MODULE_SYSTEM §9.3) · `check_solvability.py` SOLVE_CASE 셈(E-6) · MT-160~162 앞당겨 구현(E-10) · U-MS-19 — 46개. **임계 경로** — 단계 3까지 계속 | worktree |
| 2 | **P4-T 모듈 오류 견본·표 시험** | MODULE_SYSTEM §12.3 A~F군 오류 표 시험과 견본 트리(`tests/fixtures/modules/{base,deps,dup_module,resources_missing,…}` 중 이 군 몫) — 제품 검증기 수정이 필요하면 P4-M에 변경 요청(검증기 코드는 M 소유) — 61개 | worktree |
| 2 | **P4-K 모듈 보안·로드 검사** | `ScriptSourceScanner`(S-4 문법 부분집합·H-3) · `SceneTextScanner` · `GodotModuleProbe`(ModuleProbePort 실구현 — SceneState 재귀·`hook_bases` 상속 사슬) · U-MS-20(builtin 경고 · external 거부) · `pre_import_check.py`를 규칙 파일과 일치 · 통과·거부 견본 쌍 · JSON 엄격 파싱 시험 — 41개. **로드 전에 텍스트 검사**(`load()`만 해도 정적 초기화가 돈다 — BRIEF §8 B2) | worktree |
| 2 | **P4-C W1 콘텐츠** | `modules/adventure_island/{manifest.json,world.json,stages/**,locales/**,assets/ui/**}` · **첫날 기준 해답 30개 제품 엔진 재대조**(결과표 — 어긋나면 엔진 결함인지 콘텐츠인지 Queen이 가름, 정본 = CODING_ENGINE §8) · s12 goal 타일 · 문장 ko·en 약 280 · 2D 아이콘 4 · CT 콘텐츠 규칙 시험(`content_rules.json` W1 행 — E-5) · `adventure_island.md` 정정. **main 병합은 P4-M CLI 병합 뒤** — 8개 | worktree |
| 2 | **P4-W 허브 아트·절차 에셋** | W1 허브 씬(약 48×48 m, 마커 + `RecoveryPoints`·`FallLimit` 규약) · Q-P4-3 데이터 규약 `props` 배치기(`presentation/explore/hub_props.gd` 새 파일) · 새 생성기(지도탑·모험 게시판·바람길 정거장·바람 리본·보코 동상·끊긴 다리 등) · `core.fx.*` 최소 키 · 메시 예산 · 보드 NPC 겉모습(world.json `appearance`) — 0개(ID 없는 생성기·예산 시험) | worktree |
| 2 | **P4-D 도구·착수 묶음** | P3에서 넘어온 도구 일 4건(부록 C E-14) · `judge_perf.py`(PT-01 첫 판정) · BENCH-05 W1 축약 장면 · **AUTO-P4-01**(창 모드 GUI 봇: 메뉴→월드맵→허브→NPC→미션→퍼즐(블록을 실제 입력으로)→실행→보상→다음 — `auto_playcheck` 재사용 + 퍼즐 GUI 대본, 고장 시험) · **AUTO-UXH**(UX-H 객관 몫 검출기) · W2 화면 순회·기준 그림 단계(E-7) · `ui_check.gd` 새 화면 대응 — 0개 | worktree |
| 3 | **P4-H 허브·훅·컷신·대화** | `HookHost`·`ModuleScriptLoader`·파사드 구현 3종(사용량 상한 H-5 · 50/500 ms H-6 · 오류 수 S-9 · 컷신 60 s · 무효화) · WorldHubController P4(world.json NPC `hub_anchor`·`state_props`·게시판·NPC 머리 위 표시·바람길 정거장·HookHost 연결) · 탐험 HUD(화면 ID `explore_hud`) · 대화 상자 · 컷신 오버레이(자막·건너뛰기·대체 카드 — Q-P4-9) · `modules/adventure_island/scripts/opening_cutscene.gd`(`while`·`await` 없이 `schedule` 사슬) · 첫 진입 길 안내 · (여유 시) OD-11 클릭 이동 — 4개 | worktree |
| 3 | **P4-U 메뉴 흐름 화면** | 월드맵(3D 절차 섬, 등록 월드만 — Q-P4-8) · 스테이지 선택 · 첫 실행(언어 → 별명, ProgressionService 경유) · 메인 메뉴 P4(🗺 · 이어하기) · 설정 P4 탭(WF-11) · 일시정지 원형(어른과 함께 상자) · UIManager 화면 표 등록 · **화면 기능 시험(ID 없음 — E-8)**: 스테이지 선택 잠김·별·진입, 월드맵 카드 상태 — 0개 | worktree |
| 3 | **P4-R 퍼즐 위 P4** | 미션 패널(오퍼·📜 다시 보기·보상 미리보기·"도전" 한 줄) · 보상 화면 P4분(UI_UX_SPEC §6.11·§6.12 — 별 차례·기준 문장·코인·XP·🔓·🌱 끈기 +5·다음 단계/섬으로/다시 하기) · 코치 마크(`tutorial[]`·`advance_on` — Q-P4-5·Q-P4-16) · 새 블록 카드(Q-P4-17) · 한 단계 첫 코치 말풍선 · 편집기 소리 · 퍼즐 화면 연결(📜 · 실행 끝 → 보상) · 모듈 backdrop·테마 팔레트 · **화면 기능 시험(ID 없음 — E-8)**: 보상 화면 = RewardGrant 값 표시, 미션 패널 상태 — 0개 | worktree |
| 3 | **P4-G 흐름 연결·앱 조립** | SceneManager 경로 WORLD_MAP·HUB(모듈 `entry_scene` world 범위 로드·해제 ARCHITECTURE §7.3·§7.4) · 조립 루트(HookHost·ModuleScriptLoader·GodotModuleProbe 주입) · 첫 실행 → 오프닝 → 허브 · 이어하기 · `last_location` 앵커 · 개발용 월드 런처(OD-14 ⑥) · `kill_harness.sh` — 15개 | worktree |
| 3(계속) | P4-M · P4-K · P4-C · P4-T | 단계 2 파일 그대로 계속(단계 3 소유자와 겹치지 않음) | 단계 2와 같음 |
| 4 | **P4-I 조립·시연·측정** | 연결 마무리 · SCN-04(headless — SceneManager 실제 화면 전이를 지나가게, E-11) + **창 짝 시험**(ID 없음, 실제 GUI 입력 — E-4, AUTO-P4-01과 겸함) · SCN-05 · IT-LO-02 · **VR-4 원형 재실행 13건**(부록 B-1) · BENCH-05 W1 축약(M4 참고) + Windows 벤치 zip 갱신 · U-MS-18 내보낸 빌드 uid 실측 · AUTO-P4-01·AUTO-UXH 실행 기록 · 시연 기록(첫 실행 → 오프닝 → s01 → 보상 → 허브 변화 → W2 해금 견본 카드) · C6·W1 시간 실측 — 3개 | 메인(단계 3 병합 뒤) |
| 5 | 반박 검토 2명 | **R-α 정확성·계약·보안**: 평가 사슬 멱등(ST-5) · 보상 규칙 1~10 경계 · 잠금 간주(U-DM-09) · 저장 원자성 · **훅 보안 D-008 ①~⑤ 우회 시도**(문법 견본 밖 우회 · 로드 시 정적 초기화 · 파사드 밖 호출 · 시간 초과) · R-8 · 변형 정직성(VR-2) / **R-β UI·3D·판별력·IP**: 새 화면 · 튜토리얼 흐름 · 일부러 고장 낸 변이 · 창 모드 · 접근성 · 독자 IP(허브 소품 · 월드맵 · 보상 화면) · AUTO-UXH 검출기 판별력 | 읽기 전용 |
| 6 | 수정 라운드 + 정본 반영 | 검토 지적 + 메모의 "정본 변경 요청" → ARCHITECTURE · DATA_MODEL · MODULE_SYSTEM · UI_UX_SPEC · GAME_DESIGN · TEST_PLAN · PERFORMANCE_PLAN(계획 ID·합계 불변 — R4) · **C6·W1 타임아웃 = 실측 × 5**(문서·`ci_pipeline.py`·`run_tests.sh` 같은 커밋) | worktree |
| 7 | Queen + 사용자 | 커밋된 깨끗한 트리에서 `run_ci.sh --phase 4 --windowed`(화면 잠금 풀린 때) → `evidence/P4/` → PHASE4_REPORT(변형 실행 표 · 미구현(스텁) 표 · Mock/실제 구분 · 사람 확인 대기 · 판정 불가 기준 이름 지정 승인 요청) → 승인 대기 | — |

- 작업자: 구현 13명(S·A·M·T·K·C·W·D·H·U·R·G·I) + 반박 검토 2명. 동시 최대 = 단계 2의 7명(A·M·T·K·C·W·D — S 병합 뒤). 단계 2는 두 묶음으로 나눠 띄울 수 있다(2a = A·M·K·C, 2b = T·W·D — 사용량 한도에 따라 Queen이 정함).
- **임계 경로**: `S → M(검증기 FULL · StageSolutionChecker · CLI) → [C 병합] → I(C5·C7 판정 · SCN-04)`. 두 번째 줄: `S → A → G·H(허브 경로 + 오프닝) → I(SCN-04 창)`.
- 문장 카탈로그(Core) 소유 — 새 화면 문장은 새 파일에 둔다(파일 단위로 읽음): `ui`·`settings`·`save`·`brand` = U · `puzzle`·`editor`·`coding`·`reward`(새)·`mission`(새) = R · `explore`(새) = H. 모듈 문장 `modules/adventure_island/locales/**` = C. 표에 없는 파일은 그 단계에 소유자 없음 — 필요하면 Queen에게 요청.

### 공유 파일 소유자 (단계마다 한 명)

| 파일 | 단계 1 | 단계 2 | 단계 3 | 단계 4 |
|---|---|---|---|---|
| `presentation/app/composition/composition_root.gd` | S | A(그 밖 작업자는 메모로 요청) | G | I |
| `presentation/app/scene_manager.gd` | — | — | G | I |
| `core/application/game/game_manager.gd` | — | A | G | I |
| `core/application/stage/stage_manager.gd` | — | A | G | I |
| `presentation/ui/ui_manager.gd` | — | — | U | I |
| `core/data/assets/asset_keys.json` | — | W | R(효과음·편집기 키 — H는 요청) | I |
| `presentation/{procedural,characters}/**`(계약 `character_rig.gd` 제외) | — | W | H | I |
| `modules/adventure_island/scenes/**` | — | C(마커만 있는 자리 씬) | H | I |
| `modules/adventure_island/scripts/**` | — | — | H | I |
| `modules/adventure_island/world.json` | — | C | H(허브 `props`·NPC 앵커 — C는 요청) | I |
| `modules/adventure_island/{manifest.json,stages,locales,assets/ui}` | — | C | H(P4-C 끝 — 단계 3은 모듈 전체 H) | I |
| `core/data/modules/module_script_rules.json` · `tools/ci/pre_import_check.py` | S | K | K | I |
| `core/application/module/**` · `core/domain/module/**`(보안 스캐너 파일 제외) · `tools/module_validator/**` · `tools/ci/{check_modules.sh,check_solvability.py}` | S(스텁) | M | M | I |
| `core/domain/module/schema/{script_source_scanner,scene_text_scanner}.gd` · `core/infrastructure/module/**` | S(스텁) | K | K | I |
| `tests/fixtures/modules/**` | S | M(`p4_*`·A~F군 견본 디렉터리는 T, 보안 견본은 K — 하위 디렉터리로 나눔) | M·T·K 같음 · `p4_*` W2 견본 = G | I |
| `core/domain/stage/stage_definition.gd` | S | M(G7 — 접근자 불변) | M | I |
| `tests/support/**`(기존 대역) | S | A | G | I |
| `tests/integration/coding/test_execution_safety.gd` · `tests/integration/save/test_save_load_flow.gd` | — | — | G | I |
| `presentation/app/debug/ui_tour.gd` | — | D | U | I |
| `tests/integration/coding/test_execution_safety.gd`의 ES-T03·ES-T10 원형 재실행 | — | — | G(같은 파일 소유) | — |

- `adventure_island` 문자열은 `core/**`·`presentation/**`에 쓰지 않는다(R-8 — LC-T08). W1 전용 배치·연출은 모듈 데이터·모듈 스크립트·tools·tests에만.

### 단계 0 — 계약 목록 (ARCHITECTURE §13.1 "Phase 착수 계약")

1. **domain/progression 시그니처 스텁**(필드·`from_dict`/`to_dict`, 본문 `not_implemented`): `UnlockSpec`(mode·requires — DATA_MODEL §8.4) · `UnlockCondition.from_dict` · `UnlockContext` · `UnlockEvaluator.evaluate(spec, context) -> UnlockStatus` · **`RewardInput`(새 값 객체)** + `RewardCalculator.calculate(input: RewardInput) -> RewardGrant`(ARCHITECTURE §6.5의 4인수로는 규칙 5·6·8·9·10 입력이 모자람) · `RewardGrant` 필드 전부(DATA_MODEL §11.1) · `RewardTable` · `XpTable`(`level_for`·`reward_for`·`title_key_for`) · `CosmeticDefinition`·`AchievementDefinition`(필드만 — Q-P4-10) · `StarRater.rate(stage, result) -> int`(불변).
2. **StageDefinition 읽기 접근자(더하기만)**: `par_blocks()`·`par_commands()`·`star_rules()`·`stage_rewards()`·`tutorial_steps()`·`presentation()`·`reference_solutions()` — StarRater·보상·코치 마크·미션 카드가 같은 값을 읽는다.
3. **application 서비스 공개 API**(ARCHITECTURE §5.14에 새 절 — MissionService·ProgressionService·StageOutcomeService): `ProgressionService.apply_success(stage, result, grant)` · `record_attempt(stage, result)` · `set_nickname(nick) -> Result` · `mark_world_entered(world_id) -> bool` · `mark_seen(kind, id)` · `learning_progress(world_id) -> Dictionary` · `get_profile_summary()` · `reward_input(stage, result) -> RewardInput`(D-075 CR-S1) / `MissionService.get_offer(npc_id) -> MissionOffer` · `npc_indicator(npc_id) -> StringName` · `accept(mission_id) -> Result` · `mark_intro_seen` · `on_stage_completed(stage_id)` · `mission_for_stage` · `next_stage_in_mission` · `hub_anchor_for_stage` + 값 객체 `MissionOffer` / `StageOutcomeService.conclude(session, report) -> Dictionary{result, grant}`(StageManager가 만들고 `stage_evaluated`는 StageManager에 그대로). 이름은 P4-S가 정본에 먼저 선언(D-065 방식), 화면·HookHost는 이 API로만 진행을 바꾼다(SM-3 · R-19).
4. **표현 경계 스텁**: `HookHost`(`setup`·`run_hub_entered`·`run_cutscene`·`run_dialogue_line`·`release_all`·`cutscene_finished`) · `ModuleScriptLoader.instantiate` · 화면 스텁 `.tscn/.gd`(정본 `setup(services, args)`): `world_map {}` · `stage_select {world_id}` · `mission_panel {offer, mode, stage_id}` · `reward {stage_id}` · `first_run {}` · `explore_hud {world_id}` · `dialogue {npc_id, line_keys, mission_id}` · `cutscene {world_id, script_id, context}` · 퍼즐 위 `coach`·`new_block_card`. WorldHubController args 추가: `world_id`·`anchor`·`hook_host`·`world`. 화면 ID 표(UI_UX_SPEC §2.1) 확정 — 탐험 HUD 화면 ID = `explore_hud`(Route `HUB`와 이름 충돌 해소).
5. **검증기 경계**: ModuleValidator 생성자에 `core_catalogs`·`script_rules`·`solutions`(MODULE_SYSTEM §5.2 — 계약 변경 AD-4 기록, 조립 루트·시험 대역 같은 커밋) · `ScriptSourceScanner.scan(text, rules)` · `SceneTextScanner.scan(path, text, rules)` · `StageSolutionChecker.check(stage)`(runner는 생성자 — 정본 MODULE_SYSTEM §3.7, D-075 CR-S2) · `GodotModuleProbe`(ModuleProbePort 그대로).
6. **허브 데이터 규약(Q-P4-3)**: DATA_MODEL §8.2.2 HubSpec 선택 필드 `props: [{marker, asset, variant, collide}]`(스키마 버전 불변 — M-1) · 복귀·낙하 마커 고정 이름 `RecoveryPoints`·`FallLimit`(없으면 기본값) · 모듈 허브 NPC = world.json `npcs[].hub_anchor`(마커 메타는 시험 허브 대체로만).
7. **Core 데이터 파일 뼈대**: `rewards.json`·`xp_levels.json`·`presets.json`·`module_script_rules.json`·`learning/categories.json`(스키마 이름은 `core_info.gd`에 있음).
8. **정본 정정(계약 먼저)**: 부록 C의 정정 줄 전부를 각 문서 변경 이력 줄과 함께. 계획 ID 수 불변(R4) — 문구·Phase 표기만.

## 위험

- **범위·임계 경로**: 원문 P4 목표 8 + 검증기 FULL·CLI·보안 + 콘텐츠 12 + 화면 9종 + 훅 기반 — P3보다 넓다. 완화: M·T·K로 검증기 쪽을 셋으로 나누고, C는 첫날 엔진 재대조로 콘텐츠 위험을 앞당긴다.
- **콘텐츠 ↔ 엔진 불일치**: 기준선은 Phase 0 Python 시뮬레이터(11-28 규칙)다. 어긋나면 par·별·힌트·문장이 연쇄로 바뀐다. 완화: C 첫날 30개 대조, 가름은 Queen(정본 = CODING_ENGINE).
- **스크립트 훅 보안(D-008 ①~⑤)**: GDScript에는 샌드박스가 없어 **문법 부분집합 스캐너의 빈틈 = 실제 코드 실행**이다. `load()`만 해도 정적 초기화가 돈다. 완화: 텍스트 검사가 로드보다 먼저(부팅 S-4 · CI C0b가 `--import`보다 먼저), 통과·거부 견본 쌍 확장, R-α 우회 시도 전담, `modules/*/scripts/**` 변경은 Queen 승인.
- **CI 판정 전환 순서**: `modules/`에 모듈이 생기는 순간 M1~M7·S1이 필수 → 병합 순서 M → C(같은 날 연속).
- **계약 변경 연쇄**: SceneManager에 HUB·WORLD_MAP 경로가 생기면 일시정지 메뉴 항목이 저절로 나타나 P3 시험 기대(ES-T03·T10 변형)가 바뀐다. 화면 ID 등록은 첫 실행 경로를 켠다. 완화: 등록·경로 추가는 단계 3 소유자가 그 시험과 같은 커밋에서.
- **저장 내용**: 개발 저장의 견본 모듈 기록·시험 허브 위치 → 주인 없는 기록(SV-3)·이어하기 대체 경로(월드맵) 확인. `tests/fixtures/saves/v1/`에 "P3 모양" 견본을 더한다(G).
- **성능**: W1 허브(약 48×48 m)가 시험 허브보다 크고, 허브마다 절차 메시를 다시 만드는 첫 진입 끊김(U-AR-26 약 240 ms)이 `world_enter_ms` 첫 측정에 드러날 수 있다 — 보이면 앞당긴다. 기준 기기(Windows) 측정은 사람 몫.
- **시간·창 모드**: C6·W1 한도 초과 추정(착수 조사 요점) — 단계 4 실측, 단계 6 개정. 창 게이트는 화면 잠금이 풀린 때만(D-069 — GdUnit 창 최소화 되살리기 유지).
- **독자 IP**: 허브 소품·월드맵·보상 화면·코치 마크가 참고 서비스 구도와 닮을 위험(REQ-BRAND-016·017) — R-β 점검 항목, MAN-BRAND-01은 사람 확인 대기.
- **R-8 유혹**: W1 전용 배치·연출을 Core·presentation 코드에 쓰고 싶어진다 — 계층 검사가 잡지만 늦으면 재작업. 브리프에 미리 적는다.
- **P5 경계**: P5 게이트 "Core diff = 0"을 위해 W2~W4가 쓸 Core 기능(꾸미기·업적 정의 처리 경로 등)은 P4에서 완성한다(Q-P4-10).
- **사람 몫**: MAN-P4-01 · UX-H 리뷰 · 어린이 확인 · 개념 퀴즈 · 대사 약 280개 톤 · 아트 리뷰 · Windows 측정 — 자동 대리 점검 + 사람 확인 대기 + 이름 지정 승인(D-073).

## 부록 A — 계획 ID 배정 (P4 217개, 각 1회 — Queen 기계 대조 완료)

모든 ID는 headless. 변형(부록 B-2)은 ID 옆이 아니라 B-2 표에 적는다.

| 작업자 | 시험 파일 | ID | 수 |
|---|---|---|---|
| P4-M | `tests/module/test_module_loading.gd` | MT-001~004 · MT-007 · MT-009 | 6 |
| P4-M | `tests/integration/module/test_module_discovery.gd` | MT-005~006 · MT-008 · MT-046 | 4 |
| P4-M | `tests/unit/tools/test_module_cli.gd` | MT-194 | 1 |
| P4-M | `tests/module/test_solvability.gd` | MT-110~119 | 10 |
| P4-M | `tests/module/test_reference_solutions.gd`(`## @test-id MT-120, TP-SOLVE`) | MT-120 | 1 |
| P4-M | `tests/module/test_locale_completeness.gd` | MT-130~137 | 8 |
| P4-M | `tests/module/test_stage_structure.gd` | MT-140~149 | 10 |
| P4-M | `tests/module/test_isolation_report.gd` | MT-151~154 · MT-157~158 | 6 |
| P4-T | `tests/module/test_manifest_errors.gd`(표 구동 — 범위 태그 `MT-010..MT-037`) | MT-010~037 | 28 |
| P4-T | `tests/module/test_missing_resources.gd` | MT-040~045 · MT-047~048 | 8 |
| P4-T | `tests/module/test_duplicate_ids.gd` | MT-050~057 | 8 |
| P4-T | `tests/module/test_version_mismatch.gd` | MT-060~066 | 7 |
| P4-T | `tests/module/test_dependency_errors.gd` | MT-070~079 | 10 |
| P4-K | `tests/integration/module/test_scene_security_flow.gd` | MT-080 · MT-188 · MT-192 | 3 |
| P4-K | `tests/module/test_security.gd` | MT-081~094 · MT-097 · MT-180~187 · MT-190~191 · MT-193 · MT-195 | 27 |
| P4-K | `tests/unit/tools/test_pre_import_check.gd` | MT-189 | 1 |
| P4-K | `tests/module/test_json_strict.gd` | MT-100~109 | 10 |
| P4-A | `tests/unit/stage/test_star_rater.gd` | ST-T01~10 | 10 |
| P4-A | `tests/unit/progression/test_reward_calculator.gd` | RW-T01~18 | 18 |
| P4-A | `tests/integration/stage/test_stage_mission_flow.gd` | IT-SM-01~11 | 11 |
| P4-C | `tests/module/test_content_rules.gd` + `tests/module/content_rules.json` | CT-T01~08 | 8 |
| P4-G | `tests/integration/module/test_module_registry_flow.gd` | MT-150 · MT-155~156 · IT-MR-01~05 | 8 |
| P4-G | `tests/integration/save/test_save_load_flow.gd` | IT-SL-09~10 | 2 |
| P4-G | `tests/integration/scene/test_scene_transition_leaks.gd` | LK-T02 · LK-T04 · LK-T07 | 3 |
| P4-G | `tests/integration/coding/test_execution_safety.gd` | ES-T13~14 | 2 |
| P4-H | `tests/integration/module/test_hook_host.gd` | MT-095~096 · MT-098~099 | 4 |
| P4-I | `tests/integration/localization/test_localization_screens.gd` | IT-LO-02 | 1 |
| P4-I | `tests/scenario/test_w1_playthrough.gd` | SCN-04 | 1 |
| P4-I | `tests/scenario/test_learning_objectives.gd` | SCN-05 | 1 |
| **합** | | | **217** |

- MT-110~119는 `test_reference_solutions`와 **다른 suite**(S1 셈에 섞이지 않게).
- ID 하나 = `## @test-id` 하나. MT 계획 표에는 이름 칸이 없다 — 함수 이름은 작업자가 정하고, 표 구동 함수는 범위 태그(`check_required_tests.py`가 같은 접두·같은 자리수 연속을 펼친다).
- 작업자별 수: M 46 · T 61 · K 41 · A 39 · C 8 · G 15 · H 4 · I 3.

## 부록 B — 변형 실행

### B-1. 원형 재실행 의무(VR-4) — 단계 4 P4-I (보고서 "변형 실행" 표에 행마다 원형 run_id)

| ID | 지금 변형 | P4 원형 |
|---|---|---|
| IT-SL-01 (P1) | 견본 모듈 흐름 — 진행을 바꾸는 공개 경로 없음 | W1 s01~s03 기준 해답으로 진행 → 다시 조립 뒤 별·코인·XP·미션·통계 같음 |
| IT-SL-02 (P1) | 견본 `last_location` | 「이어하기」 → `adventure_island` 허브 NPC 마커로 실제 이동(계획 표 입력 `NpcPip` → W1 마커 이름으로 정정 — E-13) |
| IT-SL-03 (P1·P3) | 퍼즐 화면 블록 표시까지 | 허브·스테이지 선택 → 퍼즐 진입 경로로 초안 복원 |
| IT-LO-06 (P1, 창) | P1 화면 13 + P3 퍼즐 5상태 | P4 새 화면 순회 추가(월드맵·스테이지 선택·미션 패널·보상·첫 실행·탐험 HUD·대화·컷신 자막·일시정지 전체) |
| IT-LO-08 (P1, 창) | P1 화면 13 상태 | 같은 순회에 P4 새 화면(TEST_PLAN §3.8 "화면이 생기는 Phase에 더한다") |
| UX-A01·A02·A06 (P3) | 지금 화면 + 퍼즐 4상태 | P4 새 화면(화면 표에서 자동) |
| UX-A03 (P3, 창) | 지금 화면 + 견본 퍼즐 8상태 × 126조합 | P4 화면 × 같은 조합 + 실제 W1 스테이지 |
| UX-A08 (P3) | 견본 8×8 + 8상태 | 실제 W1 12 스테이지(보상 미리보기 자리 포함) |
| UX-A10 (P3) | 견본 보드 7 × 해상도 17 | W1 12 스테이지 × 해상도 17(D-060 `iso_low` 점프 스테이지 재측정 · D-062) |
| IT-CE-01·IT-CE-15 (P3) | `engine_lab` 8 스테이지 | W1 스테이지 × ★3 기준 해답(IT-CE-15는 속도 1.0·3.0, 30 FPS) |
| INST-T02◐ (P3) | "StageResult 없음"이 사슬 부재로 자명 | 실제 평가 사슬에서 즉시 실행이 StageResult·보상·진행을 만들지 않음 |
| ES-T03 (P3) | 목적지 = 메인 메뉴(D-061) | 목적지 = 실제 허브(「섬으로」) |
| ES-T10◐ (P3) | 섬·월드맵 행 → 메인 메뉴 | 「섬으로」·「월드맵」 실제 목적지 + 허브 일시정지 → 메인 메뉴 행 |

### B-2. P4가 새로 만드는 변형(원형 P5 — 요구 축소 아님, 머리 주석 `P4 변형 — 원형은 P5`)

| ID | 원형 입력 | P4 변형 입력 |
|---|---|---|
| MT-002 · MT-006 · MT-007 · MT-150 | 실제 모듈 4개(`module_filter` 4번 · 하나씩 뺀 4구성) | 실제 W1 + `tests/fixtures/modules/valid/*`를 더한 루트, 같은 공개 경로 |
| RW-T16 · IT-SM-08 | `robo_factory` world.json 해금 조건 | 견본 `tests/fixtures/modules/p4_*/robo_factory`(world.json 해금 = GAME_DESIGN §7.1 그대로, 스테이지 1~2) |
| IT-MR-02 · IT-MR-03 · LK-T04 | W1 ↔ W2 진입·왕복 | 실제 W1 ↔ 견본 robo_factory |
| SCN-04◐ | 새 저장 → W1 12 → 월드 완료 · W2 열림 | W1 12 스테이지 = 원형, "W2 열림"만 견본 robo_factory 카드 상태로 |
| CT-T07 · CT-T08 | W2~W4 world.json · 출시 4개 월드 모두 표에 | CT-T07 = 견본 robo_factory 해금 조건(공허 통과 금지), CT-T08 "4개 월드 모두 표에" 부분 = 변형(W1 행만) |

- MT-120은 "케이스 수 = 전체 스테이지 수" 열거 규칙이라 P4에서 W1 12로 같은 단언이 성립 — 변형 표시 없음(P5에 저절로 늘어난다).

## 부록 C — 단계 0 Queen 결정 (D-074, 착수 조사 두 건 → Queen 원본 대조)

| # | 문제(근거) | 결정 |
|---|---|---|
| Q-P4-1 | 평가·보상·저장 사슬(ST-1·ST-5)을 StageManager에 둘지(ARCHITECTURE U-AR-18) | **뗀다** — `core/application/stage/stage_outcome_service.gd`(RefCounted). StageManager가 이미 받는 의존으로 자기가 만든다 → StageManager 생성자·`stage_evaluated` 신호 불변, 사슬 단독 시험 가능. U-AR-18 해소 |
| Q-P4-2 | StageManager에 WorldManager 의존을 더할지(U-AR-23) | **더하지 않는다**(분담 유지 — 스테이지 선택 화면은 `WorldManager.check_enter`도 보고, GameManager T7은 이미 확인). U-AR-23 해소 |
| Q-P4-3 | 모듈 허브 씬의 절차 아트(모듈 씬 스크립트·`groups=` 금지 + R-8) | **데이터 규약**: HubSpec 선택 필드 `props`(마커 + Core 에셋 키 + 변형 + 충돌) → Core 배치기가 마커에 절차 메시·MultiMesh·충돌·품질 그룹을 붙인다. 섬 바닥처럼 유일한 지형도 우선 Core 에셋 키(크기 인수)로, 안 되면 `tools/development/` 굽기 도구로 `.tres` 메시를 만들어 모듈 `assets/`에 둔다 |
| Q-P4-4 | 보호자 공간 화면 Phase(OD-22 "Phase 4 전"은 설계 결정 시점, UI_UX_SPEC §2.1·§11.5는 P6) | **P6 유지**(일정 — 요구 축소 아님). P4 = 일시정지 "👪 어른과 함께" 상자. P4 게이트 UX-H14(보호자 공간) = "해당 없음 — P6 화면" |
| Q-P4-5 | 튜토리얼(ARCHITECTURE §13 P6 행) ↔ GAME_DESIGN §8.4·PHASE3_REPORT §7 P4 몫 | **P4** = W1 `tutorial[]` 진행(`advance_on` 4종)·코치 마크·새 블록 카드·한 단계 첫 코치 말풍선. P6 = 다시 보기·연출 다듬기. ARCHITECTURE §13 P6 행 정정 |
| Q-P4-6 | Script Hook P4 범위(ARCHITECTURE §13 P4 "허브 연출 훅부터" ↔ OD-25 3종 · W1 `presentation_hook null` · 오프닝 컷신) | 3종 **기반 전부**(추상·파사드·HookHost·로더·정적 검사·견본 모듈 시험) + W1 **cutscene 실사용**(오프닝). `hub_presentation`은 견본 모듈로만, `npc_dialogue` 실사용은 P6. ARCHITECTURE §13 행 정정 |
| Q-P4-7 | 모듈 검증 CLI·FULL·StageSolutionChecker·보안 G10의 Phase(ARCHITECTURE §13 P5 행 ↔ `judge_ci.py` P4부터 필수) | **모두 P4**. P5 = 4모듈 세트·독립성·플러그 리허설. ARCHITECTURE §13 P4·P5 행 정정 |
| Q-P4-8 | 월드맵 표현(UI_UX_SPEC U-UX-09) · 등록 월드가 1개일 때 | **3D 절차 섬**(메뉴 배경 자산 재사용) + **등록된 월드만 그린다**(미등록 자리 표시 없음 — 섬 개수에 고정되지 않는 월드맵). "새 섬이 열렸어!"는 등록된 다음 월드가 있을 때만. 비용은 BENCH 기록 |
| Q-P4-9 | 컷신 훅이 없거나 실패할 때(ARCHITECTURE §5.12.4 "그림 카드 + 자막" ↔ UI_UX_SPEC §2.4 "바로 허브" · U-UX-20) | ARCHITECTURE 쪽(Core 기본 카드 + 자막 키 차례) — 실패 경로 전용. UI_UX_SPEC §2.4·U-UX-20 "해소" |
| Q-P4-10 | 꾸미기·업적 P4 범위(W1 월드 완료가 `cos_hat_leaf`·`ach_world_complete`를 줌) | P4 = 정의 파싱·검증 + **모듈 정의분 지급 기록**(저장 `inventory`·`achievements`, RewardGrant `items`·`achievements`), 보상 화면은 아이콘 카드만. Core 카탈로그(꾸미기 23·업적 24)·상점·장착·업적 토스트 = P6 |
| Q-P4-11 | W1 음악·앰비언스 | world.json `theme.music`·`ambience` = **null**, 보고서 "미구현(P6 소리)" 표. 임시 곡을 넣지 않는다(임시 구현을 완료처럼 보이게 하지 않음) |
| Q-P4-12 | `presets.json` 정본(DATA_MODEL §7.12) ↔ 코드 상수(`camera_tuning.gd`) | 파일 = 이름 목록(board_camera·hub_camera·tile_style·map_anchor·tutorial_targets·emote), 수치는 코드 유지 + 이름 집합 일치 시험 |
| Q-P4-13 | U-MS-19(어휘 문제 기록 상한) · U-MS-20(모듈 바이너리 씬) | U-MS-19 = 파일당 200개 + "나머지 n개 생략" 경고 1줄. U-MS-20 = builtin 경고 · external 거부, W1은 텍스트 씬만 |
| Q-P4-14 | 검증기 쪽 작업 크기(MT 155 + CLI + FULL) | 셋으로 나눈다 — M(제품 검증기·CLI·풀이 가능성) · T(A~F군 오류 표 시험·견본) · K(보안). 파일 경계 = 스캐너 시그니처 · 견본 하위 디렉터리 |
| Q-P4-15 | W1 모듈을 main에 넣는 시점 | ~~P4-M CLI 병합 뒤~~ → **D-081로 수정: CLI보다 먼저**(`--phase 4` 판정에서는 어차피 M1~M7·S1이 CLI 전까지 fail — 늦추면 단계 3이 막힌다) |
| Q-P4-16 | s02 튜토리얼 t1의 일부러 못 가는 실행(Q-W1-06) | **코치 마크** — 튜토리얼 단계가 실행 끝을 기다리는 동안은 실패 패널을 띄우지 않는다(GAME_DESIGN §8.4). UI_UX_SPEC에 규칙 한 줄 |
| Q-P4-17 | 새 블록 카드 문장 출처(GAME_DESIGN §8.3 "블록 설명 키" ↔ 스테이지 맥락 문장) | 기본 = Core 블록 `description_key`. 스테이지 맥락 문장은 **선택 키 규약** `<module>.stage.<local>.new_block`(있으면 우선 — 필드 추가 없음, DATA_MODEL §3.2에 한 줄) |
| Q-P4-18 | 탱글이(컷신 배우, world.json `npcs`에 없음 — `hub_anchor` 필수라 넣으면 허브에 상시 선다) | CutsceneFacade의 actor 해석을 넓힌다: `&"boko"` · npc_id · Core 리그 키 `core.rig.*`(컷신 동안만 Core가 만들고 끝나면 지움). ARCHITECTURE §5.12.2 주석 한 줄 |
| E-1 | RW-T14 표기: TEST_PLAN 이름 칸·U-TP-11 "조건부" ↔ 추출기 필수 · DATA_MODEL 규칙 8 반영됨 | **필수 유지**, TEST_PLAN 문구에서 "조건부" 삭제(문서 정리 — 축소 아님). RW-T08 = D-073 adopted |
| E-2 | 실제 모듈 4개가 입력인 MT(MT-002·006·007·150) | **P4 변형(원형 P5)** — 부록 B-2. `PHASE_EXCEPTIONS`로 P5에 옮기지 않는다(그것은 P4 요구 축소) |
| E-3 | W2가 있어야 하는 P4 ID | 견본 `p4_*` robo_factory로 변형(원형 P5) — 부록 B-2 |
| E-4 | SCN-04 "headless + 창 1회"의 창 몫(추출기는 headless만 요구, ID 하나 = 함수 하나) | 창 몫 = **ID 없는 짝 시험** `tests/ui/test_w1_playthrough_windowed.gd`(실제 GUI 입력 — AUTO-P4-01·UX-H08·H09 겸함, 함수 `timeout` 인수). REQ-PROC-141 판정 줄에 testcase 이름·run_id |
| E-5 | CT-T03·T04·T07·T08 | `content_rules.json`엔 W1 행만(값 확정). CT-T03 문구 "OD-18 결정 전까지" 정리. CT-T04 `intro_stages`는 W1 표 "종류"·"개념·새 블록" 열로 C가 목록을 정하고 GAME_DESIGN에 근거 한 줄(TEST_PLAN "역할 열" 문구 정정). CT-T07 = 견본 robo_factory, CT-T07 이름 "특정 스테이지 하나에 묶이지 않는다" → "표 `unlock_rule`과 같음 · 도전 스테이지 참조 0"(GAME_DESIGN §7.1 s10 단일 해금과 맞춤). CT-T08 = 부록 B-2 |
| E-6 | 풀이 가능성 3자 대조(S1) ↔ V6 ↔ R3 | **C7이 C6 로그의 `SOLVE_CASE <stage_id> PASS|FAIL` 줄을 센다** — `test_reference_solutions.gd`가 스테이지마다 한 줄. V6·R3 판정기 무변경. TEST_PLAN §4.2 S1·§2.2 X2 · MODULE_SYSTEM §3.7 "스테이지 하나 = 테스트 케이스 하나" 문구를 같은 커밋에서(P4-M) |
| E-7 | REQ-PROC-144 증거 "CI·W1·W2"의 W2(화면 순회·기준 그림 48장 — TEST-026 "P4 일부") | **P4에 만든다**(P4-D): 대표 화면 6 × 해상도 4 × 언어 2 순회 → 처음 실행이 기준 그림을 만들고(사람 확인 대기 — 기준으로 승인), 이후 차이는 "사람 확인 요청"(자동 실패 아님). 게이트 실행에 한 번 |
| E-8 | 스테이지 선택·보상 화면·미션 패널 동작을 보는 계획 ID가 없음, REQ-PROC-142 근거가 TP-SOLVE뿐 | 계획 ID는 늘리지 않고 **ID 없는 화면 기능 시험**을 P4-U·P4-R 범위에 명시. 142 판정 줄에 W1 예시 미션 ↔ 스테이지 ↔ 미션 표(보물 s03/m02 · 다리 s07/m03 · 장애물 s08/m03 · 전달 s09/m04)와 IT-SM-04·SCN-04 run을 보조 근거로 |
| E-9 | 모듈 문장 글자 수·글꼴(UI_UX_SPEC §9.3 L-3) — 실제 W1 문장 상한을 지키는 ID가 사실상 없음 | **UX-A07·UX-A11이 P4부터 `res://modules/*/locales`도 열거**(같은 ID — 요구 확장, P4-I가 원형 재실행과 함께). L-3 문구 정정 |
| E-10 | 모듈 CLI 자체 시험(MT-160~164)은 P5인데 CLI는 P4 필수 | MT-160~162를 P4-M이 **앞당겨 구현**(요구 Phase는 P5 그대로 — 축소 아님) |
| E-11 | SCN-04가 화면 경로를 지나가는지 | headless SCN-04도 GameManager 흐름 요청 + SceneManager 실제 화면 전이를 지나간다(입력은 공개 신호) |
| E-12 | C6·W1 타임아웃 · "전체 상한 45분"(TEST_PLAN §4.1) | 단계 4 실측 → 단계 6에서 한도 = 실측 × 5(같은 커밋). "전체 상한"은 그때 실측 합 기준으로 다시 적는다 |
| E-13 | 정본 문구 어긋남 | TEST_PLAN §5 머리 "MODULE_SYSTEM 12.3절의 162개" → 163 · IT-SL-02·변형 표 입력 `NpcPip` → W1 마커 이름 · CT-T03·T04·T07 문구(E-5) · RW-T14(E-1) · MODULE_SYSTEM §2.2 W2 해금 기본안 → GAME_DESIGN §7.1(`stage_completed` s10) · 단계 0 P4-S |
| E-14 | P3에서 넘어온 도구 일(PHASE3_REPORT §11 ③) | P4-D: ① 글자 수 대조 시험 지우기(CR-J2-1 — 대조 함수 → 사본 순서) ② 잘림 검사가 스크롤 아닌 영역에 다 가려진 누를 것을 실패로(CR-J2-2, 변이 J01 재현 견본) ③ 벤치 요약 "10 ms 넘는 프레임" 칸(CR-J2-4) ④ 창 시험이 그릴 수 없으면 suite를 바로 실패("창 실행 대기" — 5분 기다리지 않음, D-069) |
| E-15 | `check_required_tests.py --evidence`(TEST_PLAN §5.6)가 코드에 없음 | P4 게이트 E 증거 대조는 Queen 수작업으로 하고 보고서에 적는다. 도구 추가는 P4-D 여유 시(게이트 판정 무관) |

## 단계 진행 기록 (Queen)

- 2026-12-08 착수: 사용자 결정 D-072·D-073, Queen 결정 D-074(부록 C). 다음 = 단계 0·1 P4-S.
- 2026-12-08 단계 0 병합 23855b8(P4-S 9942f70) — 스텁 · 검증기 생성자 AD-4 · 허브 `props` 자리 · 정본 정정. 계약 변경 요청 처리 D-075. 착수 조사 원본 보관(`PHASE4_SURVEY_*` — 결정은 이 문서 부록 C가 정본). 다음 = 단계 1 척추(P4-S 이어서).
- 2026-12-08 단계 2 브리프 `PHASE4_STEP2_BRIEF.md` — 순서를 두 묶음으로: **2b(C·W·D)는 P4-S 단계 1과 동시에**, 2a(A·M·T·K)는 단계 1 병합 뒤. 허브 자리 씬·world.json은 단계 2 = C(W는 배치기·생성기·배치 제안만), 단계 3 = H. CT-T07·W2 견본 `tests/fixtures/modules/p4_w2/**` = C.
- 2026-12-08 단계 1 병합 c521962(P4-S ba3232f) — D-076. 2b: P4-C 끝(가지에 대기 — M CLI 뒤 병합), P4-W·P4-D 진행 중. 다음 = 2a(A·M·T·K) 띄움(기준 커밋 = 이 기록 커밋).
- 2026-12-08 2b P4-W 병합 9823822(D-077) · 2a P4-T 병합 4faf540(D-078 — **게이트 전 확인 목록에 "MT 표 PENDING 0"**). 진행 중: D · A · M · K. P4-C 가지 대기(M CLI 뒤).
- 2026-12-08 2b P4-D 병합 63452e0(D-079). **게이트 전 확인 목록**: MT 표 PENDING 0(D-078) · 창 시험 xx 결함 대기 표 0(D-079 — P4-R 고침) · W2 기준 그림 사람 승인(D-079). 진행 중: A · M · K. P4-C 가지 대기(M CLI 뒤).
- 2026-12-08 2a P4-A 병합 653ac30(D-080). 진행 중: M · K. P4-C 가지 대기(M CLI 뒤). 다음 = 단계 3 브리프(H · U · R · G).
- 2026-12-08 P4-C 병합 88ad4c2(D-081 — CLI보다 먼저). main 확인 run `20261208T105410Z-88ad4c2-bmip` failed 0 · missing 109. 단계 3 착수 — 브리프 `PHASE4_STEP3_BRIEF.md`(H · U · R · G), M · K 계속.
- 2026-12-08 P4-K 66d8526 · P4-M 02d0bc2 병합(D-082) — **W1 FULL PASS**(M1~M7·S1). main 시험 실패 4(통합 어긋남 — K 3 · M 1) 고치는 중. 진행 중: H · U · R · G(단계 3) · K · M(이어서).
- 2026-12-08 P4-M 2차 cf3300a · P4-K 2차 6bfac76(D-083) — main 녹색(시험 실패 0, missing 24 = 단계 3·4 몫). M 끝(46/46). K 39/41(MT-080·188은 H·G 병합 뒤). 진행 중: H · U · R · G.
- 2026-12-08 단계 3 병합: P4-R 7beb81a · P4-G 151d8f7 · P4-H c0d4981 · P4-U 37b2351(D-084). 화면이 처음 붙으며 생긴 시험 실패 → 단계 4를 둘로: **P4-I1 통합 수정**(main 녹색 · PENDING 0) → P4-I2 조립·시연·측정(`PHASE4_STEP4_BRIEF.md`). P4-K MT-080·188 이어서.
- 2026-12-08 P4-K 3차 b17cdff · P4-I1 73ecd8f(D-085) — **main 녹색**: 실패 0 · PENDING 0 · missing 3(P4-I2). 다음 = P4-I2 조립·시연·측정 + 단계 5 반박 검토 R-α·R-β(동시, 고정 커밋 기준).
- 2026-12-09 P4-I2 병합 276e1e0(D-086) — **필수 645 전부 실행·통과**(headless). 단계 5 반박 검토 `PHASE4_REVIEW.md` → 단계 6 수정 라운드 `PHASE4_STEP6_BRIEF.md`(FS · FP · FH · FT · FD). 창 모드(W1·W2)는 풀린 화면에서 Queen이 `tools/development/run_windowed_gate.sh`.
- 2026-12-09 단계 6 병합: P4-FD ba352fc · P4-FT cd01907 · P4-FH 0fab4d2 · P4-FS cafd2fe · P4-FP 7436e32 · P4-FS Q-FS1 1b99227(D-087·D-088). 남은 것 = FT 후속(시험 2 준비 줄·LK-T02 예열) · FD 후속(정본 문구) → 단계 7 게이트(풀린 화면 — W1 실측 · 창 게이트 · W2 기준 그림 후보 · Windows zip 깨끗한 트리 재생성).
- 2026-12-09 단계 6 끝(D-089): FD 마지막 문구 fa7b52a · FT 후속 cb556f3. main 게이트 직전 run `20261208T175322Z-cb556f3-jis7` — 실패 0 · 필수 missing 0 · R3 창 모드 9만. 다음 = 단계 7(화면 잠금 풀린 때 — W1 실측 → 타임아웃 → 창 게이트).
