# Phase 7 단계 1 브리프 (Queen, 2026-12-19 — D-130)

> 계획 = `PHASE7_PLAN.md`(작업 분해 표 · 단계 0 계약 목록) · 계약 = 단계 0 병합 `7221a79`(PERFORMANCE_PLAN 0.6.0 · TEST_PLAN 0.7.29 · MODULE_SYSTEM 0.7.22 · `RD_SESSION_GUIDE.md` v0.1 뼈대 · `budgets.json` `runtime_budgets`, 메모 `PHASE7_NOTES_S.md`) · Queen 결정 BRIEF D-127~D-129. **기준 커밋 = 이 브리프를 담은 커밋**(지시문에 적는다).

## 1. 순서

| 묶음 | 작업자 | 언제 | 왜 |
|---|---|---|---|
| **1a** | **T** CI 도구 · **K** 측정 꾸러미 · **L** 장시간 · 누수 · 판정 · **O1** 퍼즐 화면 · **O2** 설정 · 보코 상태 · **O3** 허브 · 글 · 검증기 · 그림 | 지금 | 계약만 보고 시작할 수 있다 |
| **1b** | **R** 해상도 · 순회 시험 | T · K · L 병합 뒤(Queen이 띄움) | 시험 시간이 큰 일(UX-A08 · 창 UX-A03)이라 동시 부하를 줄인다 · 창 BUG 태그 도구(T) 뒤 |

- **병합 순서(Queen)**: T → L → K(K는 L의 `bench_soak.gd`를 런처 `soak` 계획에 잇는다 — L 병합 뒤 main을 따라잡고 끝낸다) → **단계 1.5 측정 zip**(이 시점 main = **Core 0.3.2 + 도구** — 1차 기준선, PLAN 위험 R-5) → O1 · O2 · O3 · R.
- **O1 · O2 · O3는 zip 커밋이 나올 때까지 main에 병합하지 않는다**(작업은 나란히 한다). 판(0.3.3)은 단계 3 P7-I가 올린다 — O 작업자는 `core_info.gd` · `project.godot` · CHANGELOG를 고치지 않는다(MODULE_SYSTEM 10.3절 "Phase 7").

## 2. 공통 규칙

- `PHASE4_STEP2_BRIEF.md` **2 · 3절 그대로**(P4 → P7로 읽는다) + `PHASE6_STEP1_BRIEF.md` 2절의 추가 규칙(zsh 루프 변수 `path` 금지 · 새 화면 규칙 · 끝 보고 7항목 40줄 이하)을 따른다: 자기 worktree에서만 · 기준 커밋 확인 · 임시 파일 `build/scratch/<글자>/` · 메모 `docs/phase-reports/PHASE7_NOTES_<글자>.md`를 단계마다 갱신 · 커밋 신원 · 끝 두 줄 · **push 금지** · 더한 줄에 로컬 절대 경로 · 컴퓨터 이름 · 개인 메일 0 · 새 `.gd`는 `.uid`와 함께 · 소유 밖 = "변경 요청" · `## @test-id` 태그 · 원문 16절(실행 안 한 시험을 통과라 쓰지 않음 · Mock/실물 구분 · 스텁은 스텁이라 적음).
- **CI**: 중간에는 자기 시험만. **끝낼 때 한 번** 깨끗한 커밋 트리에서 `tools/ci/run_ci.sh --phase 6`(**D-129 Q-S-3** — P7-L 병합 전까지 main 병합 검사는 `--phase 6`). FAIL이 정상인 것: 창 모드 ID `not_executed` · PR1 `not_run`. 확인할 것: ① `required_tests.json` `failed` = **0** · 자기 ID가 `missing_in_source` · `not_executed`에 없음 ② 그 밖 검사 PASS ③ 기존 testcase(P6 게이트 `yarq` C6 = 1,883)가 하나도 깨지지 않음. L만 `--phase 7`도 한 번(LK-T11이 실행 · 통과하는지).
- 문서를 고치면 R1 · R2 종료 0(R2 `out/`은 되돌림). 계획 ID 합계 불변: 추출기 마지막 줄 `total=665 r4=pass`.
- **결함 파일**: 고치는 작업자가 자기 `docs/quality/defects/BUG-NNNN.md`만 고친다 — 상태 `분석됨` → **`수정됨`**은 고침과 **회귀 시험(`## @test-id BUG-NNNN` — 실행 · 통과)을 같은 커밋**에(R5). `docs/quality/defects/INDEX.md`는 Queen만 고친다(병합 때). 새 결함을 찾으면 메모에 적고 Queen에게(번호는 Queen이 매긴다 — 다음 BUG-0094).
- **성능 주장**: "빨라졌다"는 **같은 시각 A/B**(같은 기계 · 번갈아 · P6-M 방식, PERFORMANCE_PLAN 3.2절)로만 쓴다. 여러 작업자가 시험을 돌리는 동안 잰 시간 값은 **판정 · 주장에 쓰지 않는다**(MC-1 위반) — 진단 방향만 메모에 "부하 중 · 참고"로. 확인 측정은 단계 2 · 4 P7-M이 조용한 기계에서 한다.
- **창 시험**: 화면이 잠겨 있으면 그리지 못한다 — "창 실행 대기"로 적고 실패로 고치지 않는다. Queen이 화면이 풀렸을 때 돌린다.
- **네트워크 0**. 예외는 K의 ps1 문법 확인뿐(3.2절).
- **접근성 회귀 금지**(PLAN 위험 R-8): 고대비 · 움직임 줄이기 · 읽어 주기 · `large` 글자 · xx 의사 로캘 · 키보드만 길을 깨뜨리지 않는다. 최적화로 그림이 바뀌면 `reduce_motion` 대체 규칙(UI_UX_SPEC 7.7절)을 지킨다.

## 3. 작업자별 범위 · 소유 · 계획 ID

### 3.1 P7-T CI 도구 (1a — 먼저 병합 · S~M)

- `tools/ci/check_required_tests.py`: 파일이 `tests/ui/` 아래인 `BUG-*` 태그는 R3 · R5를 **창 결과(`gdunit_wnd`)**에서 찾는다(TEST_PLAN 5.6절 계약 — 지금은 headless XML만 봐서 창 BUG 태그가 늘 실패) · 자기 검증 견본(SELF) 한 줄.
- `--evidence` 최소판(TEST_PLAN 5.6절 — P7 보고서 · 측정 기록 파일과 필수 칸의 **존재만** 본다. 판정은 사람).
- `tools/development/run_windowed_gate.sh --preflight`(와 게이트 시작)에 **"다른 Godot · CI 프로세스 0"** 검사(자기 프로세스 제외 · 걸리면 `WAITING reason=other_godot` 꼴 — 조사 PA E-4 ①).
- 소유: `tools/ci/check_required_tests.py` · `tools/ci/judge_ci.py`(필요할 때만) · `tools/development/run_windowed_gate.sh` · 그 자기 시험(`tests/unit/tools/**` 중 새 파일 또는 CI 자기 시험 견본 `tests/fixtures/ci_selftest/**`).
- 계획 ID: 없음(SELF 견본만).

### 3.2 P7-K 측정 꾸러미 (1a — L)

- PERFORMANCE_PLAN 2.3 · 2.4 · 7.1 · 7.2 · 7.3절 계약을 구현: 런처 `run_bench.ps1 -Plan smoke|p7|soak|compat` · `run_matrix.sh --plan smoke|p7|soak|compat`(옛 계획 그대로) — Windows에 없던 것(P6 화면 · 냉/온 · 배율 스윕 · 창 크기 지정 · N-6M-03) 포함 · MC 기다림 주기 10 s · 끝 요약 줄 `RD_RESULT` · BENCH-04 `menu`(새 `bench_menu.gd`) · BENCH-02 = 실제 월드 허브 `robo_factory`(Q-S-11 — 옛 시험 허브는 A/B 기준만) · BENCH-06 등록(장면은 L) · **벤치 전용 다시 그리기 계수기**(7.2절 칸 — BUG-0090 진단용, `bench` 기능 태그일 때만 · 제품 빌드에 비용 0).
- `run_bench.ps1` `Get-DeviceInfo`: 제조사 · 모델은 **동의 인수가 있을 때만** 적는다(D-129 넘김 — 기본은 안 적음).
- `RD_SESSION_GUIDE.md`의 `[P7-K]` 칸을 모두 채운다(zip 이름 · 크기 · SHA-256 자리 · 런처 명령 줄 · `RD_RESULT` 형식 · 동의 인수). `WINDOWS_BENCH_HOWTO.md`는 "사람이 직접 · USB" 판으로 손질(Q-S-9).
- **ps1 문법 확인**: 이 맥에는 PowerShell이 없다. 홈랩 Docker 샌드박스에서만 확인한다 — 공식 이미지 `mcr.microsoft.com/powershell`, 컨테이너 이름 `sbx-boko-pwsh`, `--label sandbox=claude --memory 2g --cpus 2`, 파일은 `docker cp`로 넣고(바인드 마운트 안 됨) 끝나면 지운다. 할 일 = 파서로 구문 오류 0(`[System.Management.Automation.Language.Parser]::ParseFile`) + Windows 전용 cmdlet을 가짜로 바꾼 짧은 마른 실행(계획 목록 · 이름 규칙 · 요약 줄). 운영 컨테이너는 건드리지 않는다. Docker Desktop은 쓰지 않는다. 이 확인은 "Windows에서 돌았다"가 아니다 — 메모에 그렇게 적는다(첫 실제 실행 = 1차 세션 `smoke`).
- **맥 리허설**: `run_matrix.sh --plan smoke`(필수) · `--plan p7`(시간이 되면 일부)를 macOS 벤치 빌드로 — 부하 중이면 값은 참고, 확인하는 것은 **흐름 · 결과 폴더 꼴 · 요약 줄**. 결과로 PERFORMANCE_PLAN 2.4절 예상 시간을 고칠 값은 메모에(정본은 Queen).
- 단계 1.5(Queen이 다시 부른다): 깨끗한 main 커밋에서 `build_windows_bench.sh --step all` → zip · SHA-256 · `build_info.json`(`git_dirty false`) → 지시서 칸 채움.
- 소유: `tests/performance/launcher/**` · `tests/performance/bench/{bench_runner,bench_hub}.gd` · 새 `tests/performance/bench/bench_menu.gd`(+ 장면) · `tools/development/{build_windows_bench.sh,summarize_bench.py}` · `docs/release/perf/{RD_SESSION_GUIDE,WINDOWS_BENCH_HOWTO}.md` · 그 시험(`tests/unit/tools/test_bench_launcher*.gd` 등 기존 런처 시험 포함).

### 3.3 P7-L 장시간 · 누수 · 판정 (1a — M~L)

- BENCH-06 `soak` 장면(새 `bench_soak.gd` — PERFORMANCE_PLAN 7.1절 대본 · 바퀴 끝 월드맵 idle 검사점 · EventManager 연결 수(L-3) 기록 · 결과 7.2절 칸). 런처 연결은 K(진입 함수 꼴을 메모 맨 위에 먼저 적어 K가 맞추게 한다 — 기존 `bench_worlds.gd` 꼴을 따른다).
- `tools/performance/judge_perf.py`: pt03 · pt04 · pt05(L-1~L-6 + 안정성) · pt06 표(PERFORMANCE_PLAN 8절 머리 입출력 계약 — 4값 · OD-29 무응답 기본값 식 · "판정 불가(참고)" Q-S-1 · RD-NORMAL 없음 = 일반 PC 행 계획된 판정 불가) + 시험.
- SCN-06 3회 스크립트(새 `tools/performance/run_scn06_repeat.sh` — TEST_PLAN 171 행 꼴: 같은 커밋 · 새 프로세스 3번 · 시험 루트 매번 새로 · run_id · XML SHA-256 · 시간).
- **LK-T11**(TEST_PLAN 3.9절 — 파일 · 함수 이름 · 한도 그대로, headless, L-6 정확 일치로 시작 Q-S-10) — 실행 · 통과.
- **M4 짧은 soak 시험 운전**(30분 안팎 — 벤치 빌드 · 창): 목적은 도구 흐름과 **RSS가 바퀴마다 늘어나는지 평탄해지는지**(P6 기록 +13 MiB/바퀴 — PLAN 위험 R-4). 부하 중이라 시간 값은 참고. 늘어나면 원인 후보(곡 스트림 · 리그 · 재질 캐시 — 조사 PB C-7)를 메모에 적고 Queen에게 바로 알린다(고침은 Queen이 배정 — 소유가 O · Core라서).
- 소유: 새 `tests/performance/bench/bench_soak.gd`(+ 장면) · `tools/performance/judge_perf.py` · 새 `tools/performance/run_scn06_repeat.sh` · LK-T11 시험 파일(TEST_PLAN이 정한 경로) · `tests/unit/tools/test_judge_perf.gd`.
- 계획 ID: **LK-T11**.

### 3.4 P7-O1 퍼즐 화면 — BUG-0090 (1a — M~L)

- 원인 노드 확정(조사 PB C-1 후보 순서: ① `presentation/hud/board_overlay.gd` `_notification`(RESIZED · THEME_CHANGED · TRANSLATION_CHANGED) → 레이아웃 + `queue_redraw` 핑퐁 · 그릴 때마다 `StyleBoxFlat.new()` ② FitLabel `base_size()` 글자 크기 덮어쓰기 지우기 · 다시 걸기 → THEME_CHANGED 고리(`block_view.gd`) ③ `overlay_marks.gd` ④ HintDots `draw_arc`(`control_bar.gd`) ⑤ `new_block_art.gd`). 진단 계측은 자기 worktree 안에서만(병합하는 코드에 남기지 않음 — 벤치 계수기는 K 소유). `da44ea1`은 한 커밋이라 파일 단위로 되돌려 본다.
- 고침(핑퐁 끊기 · StyleBox · 기하 캐시) + **headless 회귀 `## @test-id BUG-0090`**("편집만 상태에서 틀마다 다시 그리거나 레이아웃하지 않는다" — 계수로 판별, 고치기 전 코드에서 **실패하는 것**을 확인) · BENCH-09 같은 시각 A/B는 조용할 때 가능하면(아니면 P7-M 몫으로 메모).
- 소유: `presentation/editor/**` · `presentation/hud/{board_overlay,overlay_marks}.gd` · `presentation/procedural/new_block_art.gd` · `docs/quality/defects/BUG-0090.md` · 그 시험(새 파일).

### 3.5 P7-O2 설정 · 보코 상태 — BUG-0089 · BUG-0093 (1a — M)

- **설정**: 처음 보이는 탭만 첫 틀에 만들고 나머지는 탭을 고를 때(라이선스 지연과 같은 꼴) · **선택 줄이 넘치지 않게**(BUG-0093 — 고정 폭 선택 줄이 줄바꿈되게, 큰 글자 · 1280×720 영어 포함) · `tests/integration/ui/screen_tour.gd` `states_of(&"settings")`에 **display · gameplay · accessibility · parent 탭 넷을 고침과 같은 커밋**에(PLAN 부록 A — 고침보다 먼저 넣으면 창 게이트가 실패한다).
- **보코 상태**: 3D 미리보기를 다음 틀로 미룸 · 리그 · 재질 미리 데우기 검토(ADR-0024 "닫으면 해제" 유지).
- 회귀: **headless `## @test-id BUG-0089`**(예: 설정 첫 틀에 만든 탭 수 = 1 · 보코 상태 첫 틀에 미리보기 없음 — 대리 판별) · **`## @test-id BUG-0093`**(BUG-0091 꼴 — 설정 모든 탭 × 창 7 × 배율 3 × 언어 3 × 글자 2, 넘침 0). 화면 순회가 늘어나므로 창 레이아웃 suite는 화면이 풀리면 Queen이 먼저 돌린다(창 실행 대기로 적어도 됨).
- 소유: `presentation/menus/{settings,character_status}/**` · `tests/integration/ui/screen_tour.gd`(settings 상태만) · `docs/quality/defects/{BUG-0089,BUG-0093}.md` · 그 시험(새 파일).

### 3.6 P7-O3 허브 · 글 · 검증기 · 그림 (1a — M)

- **바람방울 반짝**(조사 PB C-2 — **구현만**): 반짝 재질 공유(방출기마다 새 `ParticleProcessMaterial` 금지) · 화면 밖이면 멈춤 · `set_fx_ratio` 연결 확인. **'낮음'에서 끌지는 정하지 않는다**(1차 측정 값 뒤 단계 3 — Q-PB-7). 그림 · 움직임 줄이기 대체가 그대로인지 시험.
- **`LocKey.has_control_char` 빠른 길**(조사 PB C-5 — `core/domain/localization/loc_key.gd`): 같은 판정 · 더 빠름(domain 층 규칙 확인 — RegEx를 쓰면 계층 검사 L1 통과 확인). 판정이 같다는 것을 기존 시험 + 경계 견본으로.
- **BUG-0088**: 모듈 최상위 허용 파일 이름 — 소문자 허용 셋 → 오류 0 · 로드 / 대문자 `README.md` → `FILE_BAD_NAME`(결함 파일 12~13줄) + MODULE_SYSTEM 2.1절 문장 + headless `## @test-id BUG-0088`. 코드 이름 · 개수 157 불변.
- **BUG-0064 그림 몫**(결함 파일 "수정" 칸 — 떨어지는 4칸): 색 · 바닥 · 윤곽선 중 하나로 GAME_DESIGN 7.6절 규칙 ②(가장자리 ΔE00 p10 ≥ 13 · 영역 ΔE00 ≥ 12)를 80칸 모두 넘게. **모듈 파일(`modules/**`)을 고쳐야 하면 멈추고 변경 요청**(모듈 변경은 G-1′ 따로 병합 — Queen이 정한다). Core 쪽(꾸미기 몸 색 · 윤곽 등)으로 되면 그쪽. 측정 도구 `boko_sep`(P6-M) 재사용 · 창이 필요하다. 회귀 = **창 시험 `## @test-id BUG-0064`**(`tests/ui/` — T 병합 뒤 R3 · R5가 창 결과를 본다). 화면이 잠겨 있으면 그 부분은 창 실행 대기.
- 소유: `presentation/explore/hub_bells.gd` · `presentation/procedural/procedural_fx.gd` · `core/domain/localization/**` · `core/application/module/module_validator.gd` · `docs/module-system/MODULE_SYSTEM.md` 2.1절(+ 머리 · 이력) · BUG-0064가 닿는 Core 색 데이터 파일(메모에 먼저 적고 시작) · `docs/quality/defects/{BUG-0088,BUG-0064}.md` · 그 시험(새 파일).

### 3.7 1b P7-R 해상도 · 순회 시험 (T · K · L 병합 뒤 — Queen이 기준 커밋을 알려 줌 · M)

- REQ-TEST-026(TEST_PLAN 0.7.29 계약): UX-A08 논리 화면 중복 제거 → PERFORMANCE_PLAN 9절 15해상도 · 월드마다 진행 줄(시각) · 시험 한도 다시 / UX-A03 15해상도 + 전체 화면 두 크기(1280×720 · 1920×1080) / IT-LO-06 · 08이 화면 표 부분까지(`screen_tour.walk` 두 부분 — 읽기만) → `test_shell_windowed.gd` 15 · 199줄 주석 지움 / BUG-0058 보상 모달 Backspace 시험 하나(INDEX 줄만 있는 결함 — 태그 선택).
- 소유: `tests/integration/ui/test_puzzle_layout.gd` · `tests/ui/test_puzzle_layout_windowed.gd` · `tests/ui/test_shell_windowed.gd` · `tests/integration/ui/test_character_status_keys.gd`(시험 하나 더함).

## 4. 지금 아무도 고치지 않는 것

- `core_info.gd` · `project.godot` · `CHANGELOG.md`(단계 3 P7-I) · `docs/quality/defects/INDEX.md` · `docs/_shared/**` · README · `PHASE7_PLAN.md`(Queen) · `docs/quality/{PERFORMANCE_PLAN,TEST_PLAN}.md`(정본 고칠 점은 변경 요청 → 단계 6 정본 동기화) · `modules/**`(모듈 변경은 G-1′ — Queen 결정 뒤) · 음악 · 오디오 · 리소스 매니저(RSS가 늘어나면 L 보고 뒤 Queen이 배정).
