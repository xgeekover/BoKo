# P7-PA 조사 — Phase 7 게이트·시험·CI (2026-12-19, 읽기 전용 조사)

> **Phase 7 착수 조사 원본**(읽기 전용 조사 작업자 산출 — 게이트·시험·CI). Queen이 P7-PB(구조·성능 도구·측정 꾸러미·작업 분해)와 대조해 `PHASE7_PLAN.md`를 쓴다. **결정은 `PHASE7_PLAN.md`와 BRIEF가 정본**이다 — 이 문서의 권장안·추정이 그와 다르면 PLAN을 따른다. 줄 번호는 조사 시점(HEAD `bd61e49` — D-126 커밋) 기준이다.

- 범위: 시험·게이트·CI 관점만 본다. 저장소는 읽기만 했다(Godot 미실행 · git 쓰기 0 · `build/` 안 건드림 · 스크래치 출력만).
- 이미 정해진 것(다시 묻지 않음 — BRIEF D-124~D-126 L150~152)
  - Phase 6 승인(D-125)
  - OD-05 = 기준 저사양 Windows PC 측정은 사용자가 그 PC에서 Claude Code 세션을 열어 실행
  - OD-29 = 무응답 기본값(평균 60/30 원문 숫자 + 1 % low, 58.8은 참고)
  - OD-30 = (1)+(a) · OD-31 = (1)+(a)
  - W1 한도 3,500 s(`tools/ci/ci_pipeline.py` L41 — 이미 반영됨)
- 기계 근거
  - `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>/planned.json` → `PLANNED_TESTS RESULT: PASS total=664 r4=pass`(CE 241 · MS 164 · UX 11 · TP 248)
  - `check_required_tests.py <scratch>/run_p{6,7} --phase {6,7} --repo .`(스크래치 폴더에 `planned_tests.json`만 둠 — XML이 없어 R3·R5는 의미 없음) → 두 Phase 모두 `required=663 missing=0` · `removed_since_last_gate: []`(비교 대상 = `evidence/P6/…-yarq/planned_tests.json`)
  - 태그 위치: `check_required_tests.py`의 `scan_sources()`를 그대로 불러 셈(스크래치 스크립트)
  - 시험 시간: `build/ci/*/` 와 `.claude/worktrees/*/build/ci/*/` 의 `results.xml` 83개를 읽음(스크래치 스크립트 — 읽기만)
- 표기
  - **(추정)** = 코드·문서·실행 결과로 확인하지 않은 판단
  - "yarq" = P6 게이트 run `20261219T064745Z-f4182ea-yarq`
  - PP = `docs/quality/PERFORMANCE_PLAN.md` · TP = `docs/quality/TEST_PLAN.md`

---

## A. 게이트 판정표 — 행별(REQ-PROC-171~174)

정본은 다음 셋이다.
- 원문 §13 Phase 7 게이트 4줄
- TP §6.2 P7 행 L966~974 · §6.3 L981~994 · §6.4 L998~1009
- PRD L1044~1047 수용 기준

**P7 게이트 네 행의 증거 칸은 모두 측정 보고서(`docs/release/perf/`)다.** 171 · 173에는 CI 몫도 함께 든다(TP L967~970).

### A-1. 기준별로 있는 것 · 없는 것 · 판정 가능성

| 게이트 · 기준 | 있는 것 | 없는 것 | M4 자동 판정 | 기준 기기 · OS | 사람 |
|---|---|---|---|---|---|
| **171 ①** PT-05 안정성 — 2 h 동안 크래시 0 · 외부 타임아웃 0 · ERROR 0 · `presentation_timeout` 0 · `HOOK_*` 0(PP L609) | 런처가 `stdout.log`·`result`(COMPLETED/TIMEOUT)를 남긴다(PP L204~206 · L548). BENCH-05 한 바퀴 장면(`tests/performance/bench/bench_worlds.gd` · `bench_p6.gd`)도 있다 | **BENCH-06 `soak` 장면이 없다**(grep `BENCH-06`·`soak` = 0, `bench_runner.gd` L11 인수 = BENCH-00·01·02·03·05·08·09). 2 h 반복 대본(PP L492 — Run/Stop/Reset 50회 · 언어 전환 · 일시정지 · 저장)도 없다. 안정성 판정 스크립트도 없다(`tools/performance/judge_perf.py` L256 = `pt01`만) | 도구를 만들면 **가능**하다(macOS 판정 가능 — TP L967 · L1008) | Windows 몫 = RD-LOW 세션(D-126)으로 가능. Linux = 판정 불가(D-040 사용자 지정 연기) | 기기 위 시작 = 사용자(Windows) |
| **171 ②** 전체 흐름 반복 SCN-06 3회 | SCN-06 `tests/scenario/test_full_game_playthrough.gd` L71(태그) · L73(함수, 한도 2,200 s). yarq C6에서 410.9 s로 통과했다. 머리 주석 L20 "되풀이(P7 SCN-06 3회): 시험 루트를 매번 새로" | **"3회"의 형태가 정해지지 않았다**(한 프로세스 안 3바퀴인지, 새 프로세스 3번인지 · 어디에 기록하는지). 증거 칸은 `docs/release/perf/`다(TP L967) | **가능**(headless · GdUnit) | macOS만. Windows에는 에디터·GdUnit이 없다(벤치 빌드만 있음 — 추정) → Windows 몫은 ①뿐 | 없음 |
| **172 ①** PT-04 FPS — PF-1~3. OD-29 기본값 = RD-NORMAL `fps_avg ≥ 60 ∧ low1 ≥ 48`, RD-LOW `≥ 30 ∧ ≥ 24`, 58.8은 참고(PP L88) | BENCH-01(실제 퍼즐 `bench_puzzle.tscn`) · BENCH-02(`bench_hub.tscn`) · BENCH-03(`bench_worldmap.tscn`). 런처 sh·ps1 · `run_matrix.sh` · 요약 `tools/development/summarize_bench.py`(판정 안 함 — PP L169) | **BENCH-04 `menu` 장면이 없다** — `bench_runner.gd` L58 `SCENE_BENCHES`에 없고, summarize_bench 표에서는 늘 "미측정"(L742). PP PT-04는 "4개 장면 모두"를 요구한다(L597). PF 판정 스크립트도 없다 | **판정 불가**(M4 = 기준 기기 아님, PP L258 · L720) | **RD-LOW = 저사양 행만.** RD-NORMAL이 없으면 일반 PC 행은 판정 불가 → 행 전체가 판정 불가(TP L968 ⛔). D-126은 저사양 PC만 말한다 | 기기 위 시작 = 사용자 |
| 172 ② 원인 칸 = PT-06(CPU 한계 / GPU 한계) | 런처의 `cpu.csv` · `gpu_util.csv`, `run_matrix.sh` 배율 스윕(PP L208), PerfSampler CPU/GPU 필드(PB-T08) | 병목 목록을 내는 도구가 없다. 에디터 프로파일러 상위 함수(PP L621 ③)는 수동이다 | 참고값만(M4 GPU 타이머 미지원 — PP L120) | 기준 기기 | 프로파일러 조작(작성자) |
| **173 ①** PT-05 누수 L-1~L-6(PP L608 — 정확 3 · 추세 1 · 경계 2) | 검사점 지표(node · object · resource · orphan · static · rss)를 PerfSampler와 표 도구가 이미 잰다(`tools/performance/p6_tables.py` L22 L-6 ±2) | BENCH-06 · 바퀴 끝 월드맵 idle 검사점 대본 · **EventManager 연결 수(L-3)** 기록 · L-4 최소제곱 기울기 판정이 모두 없다 | 도구를 만들면 **가능** | Windows 몫 = RD-LOW. Linux = 판정 불가 | 없음 |
| **173 ②** PT-01 정확 검사 | `judge_perf.py pt01`(L151~ · 시험 `tests/unit/tools/test_judge_perf.gd`) + BENCH-05 네 월드(P5 · P6 M4 기록) | 없음. 다만 **검사하는 월드 경로가 전환마다 1개뿐**이다("0/1 × 60" — PP L573, D-106) → 근거가 얇다 | **가능**(M4 기록이 이미 있음) | 같은 절차를 RD-LOW에서도 | 없음 |
| **173 ③** LK 스위트 | LK-T01~T10 10개 모두 태그가 있다(C-2). yarq R3에서 통과, 합 약 3.7 s | 없음 | **가능**(C6) | — | 없음 |
| **174** 보고형(TP §6.4 L1006 — 원문 §10 표 5행 + PT-06 CPU/GPU 표, 각각 값 · 4값 · 원자료 링크) | 형식 PP §10.2 L689~722 · 양식 `docs/release/perf/MEASUREMENT_FORM.md` · M4 기록 P2~P6 | 5행 중 **일반 PC · 저사양 FPS 행은 BENCH-04가 없어 4장면을 채우지 못한다.** 메모리 행은 PT-03 판정이 없다. PT-06 병목 목록 도구도 없다 | **가능**(판정 칸은 "판정 불가"여도 보고가 완전하면 통과 — TP L970) | 기준 기기 값이 있으면 같은 보고서에 넣는다 | 리뷰(TP L970 "측정 + 리뷰") |

### A-2. 행 판정 예상(G-RULE-7 — 가장 나쁜 기준 값)

| 행 | M4만으로 | + RD-LOW(사용자 세션) | 막는 것 |
|---|---|---|---|
| 171 | macOS 통과 가능 | Windows 몫 판정 가능 · Linux 판정 불가(D-040) | BENCH-06 · 안정성 판정 · SCN-06 3회 형태 |
| 172 | **판정 불가** | 저사양 행만 판정 · 일반 PC 행 판정 불가(RD-NORMAL이 없으면) → **행 = 판정 불가** | RD-NORMAL 기기 · BENCH-04 · PF 판정 스크립트 |
| 173 | macOS 통과 가능(도구를 만든 뒤) | Windows 몫 판정 가능 | BENCH-06 · L-1~L-6 판정 · **RSS 증가 위험(G-1 ③)** |
| 174 | 보고가 완전하면 통과 | 판정 칸이 기준 기기 값으로 채워짐 | 5행 모두 측정(특히 BENCH-04 · PT-03 · PT-06) |

- **사람 몫**: 게이트 행 안에 MAN-P7 체크리스트는 없다(TP §7.2 L1068~1080에 MAN-P7 행 없음). 사람이 하는 일은 기기 위 실행(OD-05 — 사용자)과 174 "리뷰"뿐이다.
- OD-29 기본값의 결과(추정): 60 Hz vsync 화면에서는 평균 59.x가 정상값이라(PP L78) **RD-NORMAL 평균 ≥ 60을 글자 그대로 넘기 어렵다.** 172 일반 PC 행은 "미달 + 원인 · 대책 + 58.8 참고 판정"으로 끝날 가능성이 크다. 이것은 다시 묻지 않는다. 보고서 꼴만 미리 정해 둔다.
- 172가 판정 불가나 미달이면 P8로 가려면 사용자의 이름 지정 승인이 필요하다(TP L988).

### A-3. E 게이트 — P7은 거의 모두 증거형

- TP §5.6 L847~850: 성능 측정 보고서(PT-01~06 · PT-AB · BENCH, CPU/GPU 표)가 `docs/release/perf/`에 있는지, 실행자 · 일시 · 빌드 · 결과가 있는지 확인한다. 없으면 그 게이트는 "미실행"이다.
- `check_required_tests.py --evidence`는 **여전히 코드에 없다**(인수 `--phase` · `--repo`만 — L144~158). **P7 게이트 네 행이 모두 이 증거에 기대는데, 확인은 Queen 수작업이다.**

---

## B. 필수 ID 수(`--phase 7`) — `check_required_tests.py` 방식으로 셈

| 구분 | 수 | 근거 |
|---|---|---|
| 계획 ID 전체 | 664 | Phase별: P1 118(창 3) · P2 9(창 2) · P3 301(창 4) · P4 217 · P5 9 · P6 9 · **P7 0** · P8 1(SD-T24) |
| `--phase 6` required | 663 | yarq R1과 같음 |
| **`--phase 7` required** | **663**(창 9) | phase ≤ 7 = phase ≤ 6과 같은 집합(`check_required_tests.py` L177) |
| **`--phase 7`에서 소스에 없는 필수 ID** | **0** | `missing_in_source: []` |
| 조건부 보류 · 면제 · 사라진 ID | 0 · 0 · 0 | `conditional_pending: []` · `tests/waivers.json` · yarq 계획과 같음 |
| 태그된 ID | 689(계획 663 + BUG-* · TP-SOLVE) | 스크래치 스캔 |

- **R 게이트는 P7 일을 하나도 보지 않는다.**
  - PT-01~06 · PT-AB · BENCH-00~10은 추출 대상이 아니다. `extract_planned_tests.py` L22~23 TP id 꼴에 `PT-` · `BENCH-`가 없다.
  - 이것은 설계대로다 — 성능 시험은 측정 보고서로 판정한다(TP L70 · L147~151 · L184).
  - 그래서 `--phase 7` 게이트의 `CI_VERDICT PASS`는 **회귀 막이일 뿐이다.** P7 기준 통과의 근거가 되지 않는다.
- LK-T01~T10(TP L435~444)은 P1·P3·P4 ID로 이미 필수다. P7에 새로 들어오는 LK ID는 없다.

## C. P7 관련 계획 ID — 코드 위치 · 빈 것

### C-1. 성능 ID(측정 — R 게이트 밖)

| ID | 정의 | 코드(장면 · 런처) | 판정 도구 | 상태 |
|---|---|---|---|---|
| PT-01 | PP L566~573 | `tests/performance/bench/bench_transition.gd` · `bench_worlds.gd` · 런처 sh·ps1 `p4`·`p5` | `tools/performance/judge_perf.py pt01` | **있음**(M4 P4 · P5 · P6). 정확 검사 경로 수가 얇다 |
| PT-02 | L575~581 | BENCH-05 같은 실행 | 표 `tools/performance/p5_tables.py`만 | 부분(판정 스크립트 없음) |
| PT-03 | L583~590 | 런처 `rss.csv` · BENCH-05 허브 체류 | 없음 | 부분 |
| PT-04 | L592~599 | BENCH-01 · 02 · 03 | `summarize_bench.py`(요약) | **BENCH-04 없음** |
| PT-05 | L601~613 | **없음**(BENCH-06) | **없음** | 없음 |
| PT-06 | L615~625 | 런처 CPU/GPU 표본 · `run_matrix.sh` 스윕 | `summarize_bench.py`(지표) | 병목 목록 = 수동 |
| PT-AB | L627~639 | `bench_puzzle.tscn` · `--plan p3` · ps1 `-Plan p3` | `summarize_bench.py` | 있음 — **RD-LOW 재판정 대기**(P3에서 넘어옴, TP L986) |
| BENCH-08 | PP L494 | `bench_boot.gd` | `p5_tables.py` · `p6_regression.py` | 있음(냉 · 온 — PERF-019 전후 비교에 씀) |
| BENCH-10 | PP L496(`font_warmup`) | **없음**(grep 0) | — | P1·P2 예정이던 측정 — P7 게이트 직접 몫은 아님(추정) |

- Windows 런처 `run_bench.ps1` L224: `-Plan`이 `all|p2|p3|p4|p5`뿐이다. P6 · P7 계획이 없다(N-6M-03).
- MC-2 기다림 주기가 20 s다 → "P7 RD-LOW 측정 전에 함께 고친다"(PP L209, D-065 Q18 (b)). 이 부분은 PB 몫이다.

### C-2. LK(태그 줄 — 모두 yarq C6 통과)

| ID | 파일:태그 줄 | ID | 파일:태그 줄 |
|---|---|---|---|
| LK-T01 | tests/integration/scene/test_scene_transition_leaks.gd:71 | LK-T06 | tests/integration/scene/test_puzzle_leaks.gd:18 |
| LK-T02 | 〃:226(허브↔퍼즐 10회) | LK-T07 | 〃 test_scene_transition_leaks.gd:291 |
| LK-T03 | 〃:102(연결 수) | LK-T08 | tests/unit/infrastructure/resource/test_resource_manager.gd:39 |
| LK-T04 | 〃:261(월드 전환 범위 해제) | LK-T09 | 〃:65 |
| LK-T05 | 〃:158 | LK-T10 | tests/unit/application/event/test_event_manager.gd:92 |

- LK는 모두 합쳐 약 3.7 s다(yarq XML). PT-05의 정확 판정 몫(L-1 orphan · L-2 노드 수 · L-3 연결 수 · L-6 자원 수)은 headless로도 잴 수 있다(PP §1.2 L101~112 "✔").
- 그래서 **짧은 headless 긴 반복을 CI에 두는 비용은 작다**(추정).

---

## D. Phase 6에서 넘어온 시험 몫

| 항목 | 지금 | P7 할 일 | CI 제약 · 주의 |
|---|---|---|---|
| **BUG-0093** 설정 「화면」·「게임」 탭 넘침(`docs/quality/defects/BUG-0093.md` L12~13) | `tests/integration/ui/screen_tour.gd` L92~95 `states_of(&"settings")` = sound · language · info · info_licenses. 설정 탭은 7개다(`presentation/menus/settings/settings_screen.gd` L42): sound · display · language · **accessibility** · gameplay · **parent** · info | 고침과 **같은 커밋**에서 display · gameplay를 순회에 더한다. 지금 더하면 창 게이트가 실패한다(PHASE6_REPORT L212). `@test-id BUG-0093`(headless — BUG-0091 꼴, 설정 모든 탭 × 7 × 3 × 3 × 2). **accessibility · parent 탭도 순회에 없다** — 넘침 여부는 확인 못 함 | 순회 표는 UX-A03(W1) · UX-A01·A02·A06(headless `run()` — table 포함) · AUTO-UXH가 함께 쓴다. +2~4 멈춤 × 126조합 ≈ W1 +12~25 s(추정). BUG-0093이 `수정됨`이 되면 R5가 headless 태그를 요구한다 |
| **BUG-0064** 그림 몫 + 회귀(`BUG-0064.md` L12~13 "창 시험 — `## @test-id BUG-0064`") | 측정 도구 `boko_sep`(시험 아님) | 4칸을 고치고 회귀 시험을 둔다 | **창 BUG 태그는 지금 도구로 반드시 실패한다.** R3 · R5는 BUG-* 태그를 headless XML(`gdunit/`)에서만 찾는다 — `check_required_tests.py` L188~195(계획에 없는 ID → `xml_headless` → 없으면 `not_executed`) · L220(R5 = `xml_headless`). `tests/ui`에 BUG 태그를 단 선례는 0이다. 그림 판정은 headless에서 못 한다(렌더 없음). **도구 변경(창 폴더 BUG 태그는 `gdunit_wnd`로)이 먼저다.** 고침이 모듈 바닥색을 건드리면 G-1′ 따로 병합(CU1 — 추정) |
| **BUG-0058** 보상 모달 Backspace | 고침 완료(`검증됨` — `docs/quality/defects/INDEX.md` L84). 시험은 확인 상자 모달로만 한다(`tests/integration/ui/test_character_status_keys.gd` L117) | 보상 모달 경우 하나를 더한다(D-124 권장). `@test-id BUG-0058`은 선택 | 결함 **파일이 없어**(INDEX 표 줄만) R5가 요구하지 않는다(L210~218은 `BUG-XXXX.md` 파일만 본다) |
| **BUG-0088** 모듈 허용 파일 이름(`BUG-0088.md` L12~13) | 분석됨 | 소문자 허용 셋 → 경고 · 오류 0 · 로드 / 대문자 `README.md` → `FILE_BAD_NAME` — headless `@test-id BUG-0088` | 리허설 예제 `sky_garden`은 영향 없음(추정) |
| **BUG-0089** 모달 첫 틀 > 100 ms(`BUG-0089.md` L13) | 회귀는 "측정 항목 · 태그는 고칠 때 정한다" | 측정(BENCH-05 `--p6=ui|status`, 기준 기기) + **headless 대리 시험**(예: 설정은 보이는 탭만 첫 틀에 만든다) | **측정만으로는 R5를 못 넘는다** — `수정됨`이 되는 순간 headless 태그 함수가 있어야 한다 |
| **BUG-0090** 퍼즐 여유 틀 ×2.2(`BUG-0090.md` L13) | P7 첫 최적화 | "틀마다 다시 그리지 않음" headless 시험 + BENCH-09 같은 시각 A/B | 위와 같음(R5) |
| `tests/ui/test_shell_windowed.gd` L15 · L199 "P6 몫 … 화면 19종의 나머지" | **낡은 주석이 아니다.** IT-LO-06 · IT-LO-08은 P1 순회 15 + `tour.walk(…, ["w1"])`만 돈다(L184 · L224). 화면 표 부분(`"table"` — P5 끝 화면 · P6 넷 · 설정 정보 탭 · coach 등 약 35 멈춤)을 **돌지 않는다**. UX-A03만 두 부분을 다 돈다(`test_puzzle_layout_windowed.gd` L227 · yarq `UX_A03_STOPS 61`) | IT-LO-06 · 08이 `walk(sh, at_stop)`(두 부분)을 돌게 한다 → VR-4 원형(IT-LO-06 "P3·P4·P6" — TP L872)이 끝난다. 그 뒤 주석을 지운다 | PHASE6_REPORT L125의 "IT-LO-06 · IT-LO-08이 도는 화면 순회의 states_of에 P6 새 화면 넷"은 **코드와 다르다**. W1 +60~100 s(추정). xx 기하는 UX-A03 xx 축이 같은 몸통(`clip_problems`)으로 이미 재므로, 진짜 빈 곳은 **IT-LO-06 키 모양 검사(창)** 다 |
| VR-4 원형 run_id 표 | P6 표 없음(PHASE6_REPORT L126) · `--evidence` 없음 | P7 몫의 새 변형은 0이다(grep `변형 — 원형은 P` = 0 · `원형은 P7` = 0). P7 보고서에 P6 잔여만 한 표로: UX-A01·A02·A06 원형(P6 화면 포함 — `run()`이 table을 돈다) = yarq C6 run_id · IT-LO-06 원형 = 위 고침 뒤 run_id | 도구가 없으면 Queen 수작업 |

---

## E. CI — `--phase 7`에서 무엇이 바뀌나

### E-1. 코드가 `--phase`로 하는 일(바뀌는 것 없음)

| 곳 | `--phase 7`일 때 | 근거 |
|---|---|---|
| `ci_pipeline.py` | `BOKO_CI_PHASE=7`(L110) · CU(`phase ≥ 5` — L42 · L149) · C8 `--phase 7`(L186) · G1 경고(L221). **phase ≥ 7 분기 없음** | grep |
| `judge_ci.py` | `DUE_PHASE`(L34~35) 최댓값 5 · CU1 · PR1 필수(L386 · L423) · G1(L543). **P7 항목 없음** | grep |
| `check_required_tests.py` | required 663(P6와 같음) | B절 |
| `BOKO_CI_PHASE` 소비처 | `tests/unit/tools/test_project_settings.gd` L17 · L201(폴더 시작 Phase ≤ 4)뿐 | grep |
| `run_windowed_gate.sh` | `--phase 7` → `--rehearsal`(L38) · 모니터 2560×1440(L27) | — |
| 예산 "P7부터 실패"(PP L423 · TP L743) | **이 전환을 하는 코드가 없다.** C4 정적 예산은 이미 위반 = 실패이고, 실행 예산(§5.1 · §1.3 · 전환 ms)은 `judge_perf.py`에서 경고만 한다(L25~27) | 측정 판정 도구 몫(PB) |

**결론**: `--phase 7`은 `--phase 6`과 판정이 같다. 새 판정 검사가 **꼭 필요한 것은 없다.** 다만 아래 둘은 P7 안에서 정해야 한다(G-2).
- 창 BUG 태그 지원(BUG-0064)
- E 게이트(`--evidence`)

### E-2. PT-05(2 h)를 CI 단계로 넣을까 — **넣지 않는다(권장)**

| 근거 | 내용 |
|---|---|
| 빌드 종류 | PT 판정은 **벤치 빌드(릴리스 템플릿 + `bench` 태그)** 로만 한다. CI는 에디터 바이너리 headless다 = "판정에 쓰지 않는다"(PP L180 · L182) |
| 창 · 렌더 | BENCH-06은 창 모드다(PP L492). `video_mem` · 렌더 지표는 headless에서 0이다(PP L103 · L142) |
| 기기 | 판정 기기 = RD-LOW(Windows — 사용자 세션)다. `ci_pipeline.py`는 macOS 전용이다(`run_ci.ps1` = P8, TP L977) |
| 측정 조건 | MC-1 "다른 Godot 0"(PP L223) — CI 안에서 다른 단계와 겹치면 깨진다 |
| 시간 | 게이트는 지금도 117.2 분(yarq `run.json`)이다. +2 h 10 m이면 약 4 시간 → 실패 한 번 = 4 시간 다시 |
| 증거 칸 | TP L967 · L969 = `docs/release/perf/` |

- **권장 모양**
  - PT-05 = 런처 계획(`run_bench.sh` · `.ps1`에 P7 계획) + `judge_perf.py pt05`(L-1~L-6 + 안정성) → 보고서. 실행은 M4 1회 + RD-LOW 1회다.
  - CI에는 **headless 짧은 반복** 하나만 둔다. 예: 허브↔퍼즐 · 월드 전환 N회 뒤 orphan 0 · 노드 · 연결 · 자원 수 복귀 — PT-05 L-1·L-2·L-3·L-6의 정확 몫이다.
  - 그 시험은 P7 계획 ID(예: LK-T11)로 넣어야 R 게이트가 P7 일을 하나라도 본다(Q-PA7-3).
- SCN-06 3회도 같은 이유로 **CI 밖 스크립트**를 권장한다(Q-PA7-2).
  - 게이트 C6와 PR이 이미 SCN-06을 한 번씩 돈다.
  - CI 안에서 3회로 늘리면 C6 +822 s · PR +822 s가 든다(추정 — 410.9 s × 2 × 2).

### E-3. CI 시간 한도 — 지금 쓰는 양(yarq)

| 단계 | 실측 | 한도 | 비율 |
|---|---|---|---|
| C6 | 2,830.1 s | 15,000 | 18.9 % |
| PR | 3,276.5 s(안쪽 시험 합 3,252.3) | 16,100 | 20.4 % |
| W1 | 684.4 s(UX-A03 357.2 · SCN-04 창 182.1) | 3,500 | 19.6 % |
| W2 | 200.6 s | 1,500 | 13.4 % |
| SCN-06(시험 한도) | 410.9 s | 2,200 | 18.7 % |
| **UX-A08 `test_puzzle_board_not_covered`(시험 한도)** | **C6 337.4 · PR 701.8 s** | **1,500**(`tests/integration/ui/test_puzzle_layout.gd` L500) | **22.5 · 46.8 %** |

### E-4. `test_puzzle_board_not_covered`(UX-A08) 시간 분포 · 원인 후보

- 무엇을 하나: 등록된 모든 월드 스테이지 × 창 7 × UI 배율 3 × 언어 3 × 글자 2 × 상태 8 = 스테이지마다 1,008 방문 + 미션 패널 12. C6 = 44 스테이지 · 44,352 방문, PR = 46 스테이지(+`sky_garden` 2) · 46,368 방문이다(yarq `rehearsal/R4_tests.log` L5183 `UX_A08_WORLDS`).
- 같은 함수 · 44 스테이지 시대(2026-12-12~) 표본은 65개다.

| 묶음 | n | 중앙값 | 범위 |
|---|---|---|---|
| C6 | 47 | 328.2 | 304.4 ~ 636.2 |
| PR | 18 | 343.8 | 318.4 ~ **701.8**(yarq) |
| P6 기간(12-18~) | 19 | 337.4 | 309.3 ~ 701.8(그다음 큰 값 444.0 — `4hn4` C6) |
| 같은 시각 다른 CI 없음 | 45 | 332.4 | 304.4 ~ 701.8 |
| 같은 시각 다른 CI 1~4개(작업 트리) | 20 | 362.5 | 318.4 ~ 636.2 |

- **튄 값(> 중앙값 × 1.25 = 421 s) 10개**
  - **7개는 다른 CI가 동시에 돌았다**: 12-13 01:43~02:54 작업 트리 3개 겹침 — `ugys` 582 · `df32` 586 · `zas8` 588 · `b9us` 636 · `nngr` 480 · `9iix` 446, 그리고 `qsra` 494.
  - **3개는 저장소 안에서 동시 활동을 찾지 못했다**: `rcai` PR 564.2(같은 run C6 309.3) · `4hn4` C6 444.0 · `yarq` PR 701.8. 저장소 밖 프로세스는 보이지 않는다.
  - P6-M 때 "다른 프로젝트 시험 프로세스가 코어 하나를 ~100 %" 쓴 기록이 있다(PHASE6_REPORT L171).
  - "앞 PR 11회 320~414 s"는 main 기준이다. 작업 트리 포함 앞 PR 17회는 318.4~564.2 s이고, `rcai`가 **같은 꼴의 앞 사례**다.
- **이 시험만 튄다**
  - 튄 run 10개에서 다른 suite 합은 같은 코드 기준 run 대비 −2.0 ~ +10.9 %다. 이 시험은 +37 ~ +108 %다.
  - yarq PR의 늘어난 433 s 중 364.6 s(84 %)가 이 suite다. 다음은 `test_bench_launcher` +14.3 · `test_auto_p4_01` +12.3 s(하위 프로세스를 띄우는 시험 — 추정).
  - 이 시험이 돈 12분(07:50:24~08:02:14Z)에는 다른 suite가 돌지 않았다. 그래서 그 구간만 외부 부하였는지 시험 고유 문제인지는 **가를 수 없다.**
- 원인 후보
  1. 기계 부하(동시 CI · 저장소 밖 프로세스) — 7/10은 시각으로 확인했다.
  2. 이 시험이 부하에 가장 민감하다 — 한 함수가 5~12분 쉬지 않고 프레임 대기 루프를 4.6만 번 돈다. 짧은 시험은 평균에 묻힌다(추정).
  3. 메모리 압박 — 16 GB 기기 · macOS 압축 · 긴 시험의 큰 상주 메모리(추정, 확인 안 함).
  4. PR 고유 차이 — 스테이지 +2(+4.5 %)는 PR 중앙값이 +4.8 % 높은 것을 설명한다. 두 배는 설명하지 못한다.
  5. 코드 회귀 — **아니다**(같은 커밋 C6 337.4 s).
- 권장(CI 쪽 — 읽기만 해서 고치지 않음)
  - ① `run_windowed_gate.sh --preflight`에 "다른 godot · CI 프로세스 0" 확인을 넣는다(MC-1과 같은 꼴 — 경고 또는 기다림). 게이트 중에는 작업 트리 CI를 돌리지 않는다.
  - ② UX-A08이 월드마다 진행 줄을 시각과 함께 찍게 한다(다음 튐의 구간을 좁힌다).
  - ③ 해상도를 넓히기(F-1) **전에** 같은 논리 화면 중복을 없앤다.
    - 1280×720 · 1280×800은 자동 배율 1.5 = max 규칙(D-036)으로 세 배율이 같다.
    - 1366×768은 두 개만 다르다.
    - 7창 × 3배율 21 중 약 16만 다르다 → 약 −24 %(추정).
  - ④ C6 · PR 한도는 지금 값으로 충분하다. D-124대로 P7 첫 CI 표본 3개로 다시 본다. 시험 한도 1,500 s는 F-1 확장을 하면 함께 올린다.

### E-5. 고쳐야 할 것 · 하면 좋은 것(도구 — 시험 · CI 관점)

| 무엇 | 필수? | 내용 |
|---|---|---|
| `check_required_tests.py` 창 BUG 태그 | **필수(BUG-0064를 창 시험으로 하면)** | 파일이 `tests/ui/` 아래인 BUG-* 태그는 R3 · R5를 `gdunit_wnd`에서 찾는다. 자기 검증 견본(SELF) 한 줄 |
| BENCH-04 `menu` · BENCH-06 `soak` · `judge_perf.py pt04/pt05`(+ PT-03 · PT-06 표) | 필수(172 · 173 · 174) | 도구 몫 — **P7-PB와 맞출 것** |
| SCN-06 3회 실행 스크립트 | 필수(171 ②) | 같은 커밋에서 SCN-06 suite를 새 프로세스로 3번 → run_id · XML SHA-256 · 시간 → `docs/release/perf/` 기록 |
| P7 계획 ID(headless 긴 반복 누수) | 권장(Q-PA7-3) | TP §3.9 행 + §3.0 합계 + R4(합계 = 추출 수) 같은 커밋 |
| `--evidence`(E 게이트 최소판) | 권장(Q-PA7-6) | P7 보고서 · 측정 보고서 파일 · 필수 칸(기기 등급 · 커밋 · 원자료 SHA · 4값) 존재만 |
| 게이트 사전 검사 "다른 Godot 0" | 권장 | E-4 ① |
| UX-A08 · UX-A03 해상도 확장 · 중복 제거 · 시험 한도 | Q-PA7-5에 따름 | F-1 |

---

## F. 원문 Phase 7 목표 ↔ ID · 도구

| 원문 목표 | REQ | ID · 도구 | 빠진 것 |
|---|---|---|---|
| CPU/GPU 프로파일링 | PERF-017(TP L971) | PT-06 · 에디터 프로파일러(T-7) | 병목 목록 도구 · 기준 기기 값 |
| 메모리 사용량 측정 | PERF-012 · 018 | PT-03(월드별 표) | PT-03 판정 · 표 도구 |
| 로딩 성능 개선 | PERF-019(PRD L613 "개선 전후 비교 기록") | BENCH-08 냉 · 온 · PT-01 `world_enter_ms` | "개선 전" 기준값을 P7 첫 측정에서 박아 둘 것(추정) |
| 리소스 정리 | PERF-008 · 014 | PT-01 정확 · LK-T04 · T09 | 정확 검사 경로 수(1/전환) |
| 장시간 실행 테스트 | TEST-023 | PT-05 · BENCH-06 | 장면 · 대본 · 판정 모두 |
| **다양한 해상도 테스트** | **TEST-026**(TP L972 · PRD L646 · UI_UX_SPEC L1491) | PP §9 행렬 L643~669: G = UX-A03(W1) · UX-A08(C6) · UX-A10(C6), S = W2, P = BENCH-01 10 s | F-1 |
| **저사양 환경 테스트** | **TEST-027**(TP L973 · L188 "PT-01~05 on RD-LOW") | 벤치 zip · `run_bench.ps1` · `docs/release/perf/WINDOWS_BENCH_HOWTO.md` | F-2 |
| (P7) OpenGL 3.3 구동 | PLAT-007(TP L974) | RD-FLOOR 또는 근사 AP-2 | 기기 없음 → 판정 불가 |

### F-1. 다양한 해상도(REQ-TEST-026) — PP §9 대비

| 축 · 항목 | §9 요구 | 지금 | 빠진 것 |
|---|---|---|---|
| G 해상도 | 15개(L649~663) · UI_UX_SPEC L1491 "§4.5 + 2560×1440 · 3840×2160" | UX-A10 **17개**(`test_puzzle_board_fit.gd` L43~47 — 충족). UX-A03 · UX-A08 **7개**(C-11 — `test_puzzle_layout.gd` L41~42) | UX-A03 · A08에 1600×900 · 2560×1440 · 3840×2160 · 1440×900 · 2560×1600 · 3840×1080 · 1600×1200 · 1280×1024(8개) |
| G 곱하는 축 | UI 배율 3 × 언어 3 × 글자 2 × **창 모드 2(창 · 전체 화면)**(L665) | 배율 {자동 · 1.25 · 1.5} × 언어 3 × 글자 2 — 전체 화면 축 없음 | 전체 화면 축 |
| G 화면 범위 | 화면 19종 각각 | UX-A03 61 멈춤(두 부분) · UX-A08 퍼즐만 | — |
| S 기준 그림 | 1280×720 · 1920×1080 · 1920×1200 · 2560×1080(L649~659 ✔ 열) | W2 같은 4크기(`tools/development/ui_w2.sh` L16) · 48장 · **기준 승인 0**(사람 §9-8) | 사람 승인 — PRD L646 "모든 화면 스크린샷 검사"는 W2 대표 6화면보다 넓게 읽힌다(해석 — 추정) |
| P 성능 참고 | BENCH-01 10 s × 6해상도 | 없음 | 측정 몫(PB) |
| 드래그 크기 변경 | 오류 0 · 디바운스 100 ms(L669) | ES-T05 3크기(`tests/ui/test_puzzle_windowed.gd` L12) | — |
| 실기기 | Windows OS 배율 125 · 150 % · 노트북 1366×768 · 멀티 모니터(L667) | 없음 | RD-LOW 세션에서 사람이 스크린샷을 찍을지(Q-PA7-7), 아니면 판정 불가 |

- 비용(추정, 선형)
  - UX-A08: 창 하나 ≈ 48 s → +8창 = C6 +385 s · PR +385 s.
  - 다만 headless는 논리 화면만 잰다. 2560×1440 · 3840×2160은 1920×1080과, 2560×1600은 1920×1200과 **논리 화면이 같다**(UI_UX_SPEC §4.5 L462~477 "논리" 열). 중복을 지우면 새 논리 배치가 0이다.
  - UX-A03(창): 357 s × 15/7 ≈ 765 s → W1 약 1,090 s(한도 3,500 안).
  - 창이 모니터보다 크면 `scaled` 덮어쓰기다(`test_puzzle_layout_windowed.gd` L64~78). 그래서 2560×1440 모니터에서 3840×2160 "실제 창"은 못 연다.
  - 전체 화면 축은 창에서 ×2다.

### F-2. 저사양 환경(REQ-TEST-027) — RD-LOW에서 할 것(시험 관점 요약, 꾸러미는 PB)

| 측정 | 게이트 연결 | 있는가 |
|---|---|---|
| PT-04(BENCH-01~04 low · 실사용 5 + 여유 3) | 172 · 174 | BENCH-04 없음 |
| PT-06(같은 실행 + 배율 스윕) | 172 원인 · 174 | 부분 |
| PT-01 · 02 · 03(BENCH-05 네 월드) | 173 · 174 | ps1 `-Plan p5` 있음 |
| PT-05(2 h 10 m) | 171 · 173 Windows 몫 | 없음 |
| BENCH-08 냉 · 온 | 174 초기 로딩 · PERF-019 | 있음 |
| PT-AB 재판정(REQ-UI-906 — P3에서 넘어옴) | 보고형(TP L986) | ps1 `-Plan p3` 있음 |
| P6 몫(모달 틀 · 보코 상태 · 음악 — BUG-0089 기준 기기 값) | BUG-0089 · 0090 | Windows `-P6` 없음(N-6M-03) |

- 세션 길이(추정): p2 · p3 · p4 약 80분 + p5 약 40분(`run_bench.ps1` L217) + PT-05 2 h 10 m + 새 PT-04 · BENCH-04 몫 → **4~5 시간**. 사용자 일정 위험이다.

---

## G. 위험 · 물을 것

### G-1. 위험

1. **R 게이트 · CI가 P7 기준을 하나도 보지 않는다**(B절). P7 기준은 측정 보고서와 Queen 수작업 E 게이트에만 기댄다. 자동 PASS가 P7 통과처럼 읽힐 수 있다.
2. **172는 RD-NORMAL이 없으면 판정 불가로 끝난다.** 있더라도 OD-29 기본값(평균 ≥ 60)에서는 60 Hz 화면의 59.x 때문에 "미달" 가능성이 크다(추정). 어느 쪽이든 P8로 가려면 이름 지정 승인이 필요하다(TP L988).
3. **RSS 증가** — P6 M4 기록에서 흐름 한 바퀴마다 RSS +13 MiB였다(자원 수는 그대로 — `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` L95).
   - 2 h(24~40바퀴)를 이대로 가면 L-4(rss ≤ 10 MiB/h) · L-5(≤ +32 MiB)를 넘는다(추정).
   - **M4 PT-05 시험 운전을 Windows 세션보다 먼저** 해야 한다.
4. **창 BUG 태그는 지금 도구로 늘 실패한다**(D절 BUG-0064). 성능 BUG(0089 · 0090)도 `수정됨`이 되는 순간 headless 태그 함수가 없으면 R5 FAIL이다.
5. **IT-LO-06 · 08이 화면 표를 돌지 않는다.** P6 보고서의 서술과 다르고, P6 새 화면의 창 키 모양 검사 원형이 비어 있다(D절).
6. **UX-A08 시간 튐** — 동시 부하에 가장 민감한 시험이다. 해상도 확장(F-1)과 겹치면 시험 한도 1,500 s에 닿을 수 있다(추정).
7. **도구 공백이 게이트 직전에 몰릴 수 있다**: BENCH-04 · BENCH-06 · pt04/pt05 판정 · SCN-06 3회 스크립트. 모두 기준 기기 세션 **전에** 있어야 한다(세션은 한 번에 4~5 시간 — 추정).
8. PT-01 정확 검사가 전환마다 경로 1개만 본다(PP L573). 173 ② "통과"의 근거가 얇다.
9. BUG-0093 순회 추가를 고침보다 먼저 넣으면 창 게이트가 실패한다(PHASE6_REPORT L212). 같은 커밋이어야 한다.

### G-2. 질문(이미 정해진 것 빼고 — 각각 권장안)

| # | 누구 | 질문 | 권장안 |
|---|---|---|---|
| **Q-PA7-1** | **사용자** | 일반 PC 기준 기기(RD-NORMAL)도 있나? (D-126은 저사양 PC만 말한다.) 덧붙여 OpenGL 3.3 바닥 기기(RD-FLOOR — PLAT-007)는? | **묻는다.** 없으면 172 일반 PC 행 · PERF-010 · PLAT-007 = 판정 불가로 계획에 적고, 게이트 때 이름 지정 승인을 받는다 |
| **Q-PA7-2** | Queen | PT-05 · SCN-06 3회를 CI 단계로 넣나? | **넣지 않는다**(E-2). PT-05 = 런처 계획 + `judge_perf.py pt05` → 보고서(M4 1 · RD-LOW 1). SCN-06 3회 = 게이트 커밋에서 새 프로세스 3번 스크립트 → `docs/release/perf/` |
| **Q-PA7-3** | Queen | P7 계획 ID를 더하나?(지금 0 — R 게이트가 P7을 안 봄) | **작게 더한다**: headless 긴 반복 누수 1개(예: LK-T11 — 허브↔퍼즐 · 월드 전환 N회 뒤 L-1 · L-2 · L-3 · L-6 정확 판정, 수십 s — 추정). P6 선례(IT-SL-13 · 14 · RW-T19 · 20 등 P6 9개). PB와 맞출 것 |
| **Q-PA7-4** | Queen | BUG-0064 회귀를 창 시험으로 하려면 R3 · R5 도구를 고치나? | **고친다**(작음 — `tests/ui/` BUG 태그 → `gdunit_wnd`, SELF 견본 1). 성능 BUG(0089 · 0090)는 headless 대리 시험 + 측정 둘 다로 |
| **Q-PA7-5** | Queen(줄이면 사용자) | TEST-026 범위: UX-A03 · A08을 §9 15해상도 + 전체 화면 축까지 넓히나? | **넓힌다.** headless(UX-A08)는 논리 화면 중복을 없애 비용을 거의 그대로 두고, 창(UX-A03)은 15해상도 + 전체 화면은 1280×720 · 1920×1080 두 개만(추정 비용 W1 +400~500 s). UX-A08 시험 한도를 올린다. §9보다 줄이면 축소 = 사용자 승인 |
| Q-PA7-6 | Queen | E 게이트 `--evidence` 최소판을 만드나? | P7 게이트 네 행이 모두 증거형이니 **만든다**(파일 · 칸 존재만 — 판정은 사람). 못 하면 P7 보고서에 E 게이트 대조표를 수작업으로 |
| Q-PA7-7 | 사용자(사람 몫) | Windows OS 배율 125 · 150 % 화면 확인을 그 세션에서 할까? | 측정 지시서에 **선택 항목**으로 넣는다(스크린샷 몇 장 → 사람 확인). 안 하면 TEST-026의 그 칸 = 판정 불가 |
| Q-PA7-8 | Queen | IT-LO-06 · 08을 화면 표까지 돌게 하나? | **돌게 한다**(VR-4 원형 마감 — W1 +60~100 s, 추정). 주석 L15 · L199는 그 뒤 지운다 |

---

## 부록 — 이번 조사에서 돌린 명령(모두 읽기 전용 · 스크래치 출력)

- `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>/planned.json`
- `python3 -I tools/ci/check_required_tests.py <scratch>/run_p{6,7} --phase {6,7} --repo .`(스크래치 폴더에 `planned_tests.json` 사본만)
- 스크래치 스크립트
  - `check_required_tests.scan_sources()`를 불러 태그 위치를 셈
  - `results.xml` 83개(`build/ci/*` · `.claude/worktrees/*/build/ci/*` — C6 · 리허설)에서 `test_puzzle_board_not_covered` 시간 · suite 시각을 뽑음
  - run 폴더 시각으로 동시 실행을 셈 · 튄 run과 기준 run의 suite별 차를 셈
- `git log --oneline` · `git worktree list` · `find … -newermt`(시각 창 안 파일 활동 — 읽기만)
- 읽은 증거: yarq `run.json` · `logs/W1_gdunit_wnd.log`(`UX_A03_STOPS`) · `rehearsal/R4_tests.log`(`UX_A08_WORLDS`)
