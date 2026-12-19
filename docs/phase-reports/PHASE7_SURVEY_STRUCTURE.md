# Phase 7 착수 조사 — 구조 · 성능 도구 · 측정 꾸러미 · 작업 분해 (P7-PB)

> **조사 원본**이다. 결정은 `docs/phase-reports/PHASE7_PLAN.md`가 정본이다(Queen이 P7-PA 조사와 대조해 쓴다). 줄 번호는 조사 시점 main `bd61e49` 기준.

| 항목 | 내용 |
|---|---|
| 작성 | P7-PB(읽기 전용 조사) · 2026-12-19 |
| 범위 | 측정 도구 현황 · 저사양 PC Claude Code 세션용 측정 꾸러미 · 최적화 후보와 원인 단서 · Core 변경 범위 · 작업 분해 · 위험. **게이트 · 시험 ID · CI 판정은 P7-PA 몫**이라 다루지 않는다(겹치는 곳은 "→ PA"로 표시) |
| 근거 표기 | `파일:줄`(main `bd61e49`). 확인하지 않은 판단에는 **(추정)** |
| 이미 정해진 것(다시 묻지 않음) | D-126(`docs/_shared/BRIEF.md:152`): **OD-05**는 사용자가 저사양 Windows PC에서 Claude Code 세션을 열어 실행한다(세션은 저장소만 본다 · 코드 수정 금지). **OD-29**는 무응답 기본값이다. 일반 PC는 `fps_avg ≥ 60 ∧ low1 ≥ 48`, 저사양은 `≥ 30 ∧ ≥ 24`, 58.8은 참고, 로딩은 (b1) 잠정값. **OD-30**은 (1)+(a)다. 호환 모드는 문제가 보일 때만 보호자 공간 「문제 해결」에 두고, 자동 품질은 없으며 기본은 '낮음'. **OD-31**은 (1)+(a)다(서명 없이 직접 전달) |
| 조사 사실 | Godot · 빌드 · export · CI는 실행하지 않았다. Windows 기기는 없다. 근거는 코드 · 문서 읽기와 `git log/show/diff`뿐이다 |
| 크기 표기 | S ≤ 반나절 · M 1~2일 · L 3일 이상(작업자 1명 기준 — 추정) |

---

## A. 측정 도구 현황

### A.1 도구별 현황

| 도구 | 무엇을 재나 | 어느 OS에서 | P6 화면 | 빠진 것 | 근거 |
|---|---|---|---|---|---|
| `tests/performance/bench/bench_runner.gd` | 벤치 디스패치: BENCH-00 · 01 · 02 · 03 · 05 · 08 · 09. 지표 묶음 ①~④, 결과 `boko.perf_result` v1 | 벤치 빌드(릴리스 템플릿 + `bench` 태그) — 세 OS | BENCH-05 `--p6=ui\|status\|music` | **BENCH-04 menu · BENCH-06 soak · BENCH-10 font_warmup 없음** | `bench_runner.gd:58` · `:239-247` · PERFORMANCE_PLAN `:490-496` |
| `bench_hub.gd`(BENCH-02) | 허브 틀 시간 | 〃 | ✘ — **P2 시험 허브**(`presentation/explore/test_hub/test_hub.tscn`) | 실제 4월드 허브 · 바람방울 · 효과음이 없다. 실제 허브 비용은 BENCH-05 머무름 창으로만 잰다 | `bench_hub.gd:4` · `:11` |
| `bench_transition.gd`(BENCH-05) | 전환 ms · 전후 `static/rss/resource/node/orphan/object` | 〃 | PT-01 정확 검사 | RSS는 Windows에서 `tasklist`(지역화된 출력 — 추정 위험) | `bench_transition.gd:26` · `:378-396` |
| `bench_p6.gd` | 모달 4 열기 · 보코 상태 10번 · 음악 바퀴 | macOS · Linux 런처만 | ✔ | **Windows 런처에 `-P6` 없음**(N-6M-03) | `PHASE6_NOTES_M.md:64` · HOWTO `:131` |
| `bench_boot.gd`(BENCH-08) | `discover_all` 냉/온 · 셸 `boot_ms` · `engine_ms_at_menu`(프로세스 안 시계) | 세 OS | — | 바깥 시계(T-4)와 릴리스 표식(T-2)이 없다 | PERFORMANCE_PLAN `:166` · `:183` |
| `tests/performance/launcher/run_bench.ps1` | Windows 런처: `-Plan all(p2+p3+p4)\|p5`, 장치 정보(CIM), MC-1/2, GPU 사용률(WMI) | Windows | ✘ | **p6 · 냉/온 시작 · medium/high · 배율 스윕 · 창 크기 지정(늘 `--fullscreen`) · soak 없음.** MC 주기가 사실상 20 s(CPU 10 s 재기 + 10 s 쉼 — D-065 Q18 (b)). **Windows에서 한 번도 실행된 적 없음** | `run_bench.ps1:93-121` · `:162` · `:224` · HOWTO `:10` · `:133` · `:219` |
| `run_bench.sh` · `run_matrix.sh` | macOS · Linux 런처 `--plan p2~p6`(p2 146회 = 냉/온 · 실사용 · 여유 · 스윕) | macOS · Linux | ✔ p6 25번 | soak 없음 | `run_matrix.sh:107-108` |
| `tools/development/build_windows_bench.sh` | 공식 4.7.2 템플릿 받기 · 검증 · 격리 HOME 설치 · export · zip · `build_info.json` | macOS · Linux(`bash`·`curl`·`unzip`·`shasum`) | — | **Windows에서 돌지 않는다**(템플릿 자리 분기가 Darwin과 그 밖 `~/.local/share`뿐 — Windows Godot는 `%APPDATA%`를 본다, 추정) | `build_windows_bench.sh:29` · `:127-131` |
| `tools/development/summarize_bench.py` | 실행 요약 · 편차 한도 · PT-AB Δ | 어디서나(`python3 -I`) | BENCH-05 행 | 판정 4값이 아니라 "측정 · 일부 측정"까지만 낸다 | `summarize_bench.py:45` · `:478` |
| `tools/performance/judge_perf.py` | **PT-01만**(정확 · 예산 · 반복 · 월드별 메모리) | 〃 | — | PT-02~06 판정 없음(→ PA와 계약) | `judge_perf.py:256` |
| `p5_tables.py` · `p6_tables.py` · `p6_regression.py` · `boko_sep_table.py` | 표 · 같은 시각 A/B · BUG-0064 색 차 | 〃 | ✔ | — | `tools/performance/` |
| `tests/performance/budgets.json` | 전환 예산 3000 / 1500 / 2000 ms · 폴리곤 예산 | — | — | 모달 · RSS 600 · discover ≤ 300 등 §5.8 다른 예산은 사본이 없다(추정) | `budgets.json` `transitions_ms` |
| T-2 `BOKO_MARK` 표식 | 부팅 · 진입 시각(정본은 "모든 빌드") | — | — | **제품에 구현이 없다**(`perf_sampler.gd:163`에만 있음) | PERFORMANCE_PLAN `:166` |
| 에디터 프로파일러 · `--gpu-profile` | 함수별 · GPU 패스 | 에디터 바이너리 | — | M4 Compatibility는 GPU 값이 없다. Windows는 미실측 | PERFORMANCE_PLAN `:143` · `:173` |

### A.2 P7에 필요한데 없는 것

| # | 공백 | 막는 것 | 크기 |
|---|---|---|---|
| G-1 | Windows 런처 p6 · 냉/온 · 스윕 · 창 크기 · 계획 하나로 묶기 | PT-04 · PT-06(`gpu_bound_sweep`) · BENCH-08 · P6 화면 RD-LOW 값 | M |
| G-2 | BENCH-06 soak(대본 바퀴 반복 · 검사점 · L-1~L-6) | **REQ-PROC-171 · 173**(PT-05 2 h) | M~L |
| G-3 | BENCH-04 메뉴 | PT-04 장면 하나 · A/B(P6 기록 §4.3 "런처에 없음") | S |
| G-4 | 실제 월드 허브를 재는 BENCH-02 | 바람방울 비용 판단(지금은 BENCH-05 창만) | S~M |
| G-5 | 판정 스크립트 PT-04 · 05 · 06(4값) | 172 · 173 · 174 보고 표(→ PA와 계약) | M |
| G-6 | MC 주기 20 s → 10 s | 측정 시작 지연(정본 "P7 RD-LOW 측정 전에 고친다") | S |
| G-7 | ps1 첫 실행 확인(연기 시험 모드) | 꾸러미 전체 | S |
| G-8 | BUG-0090 진단 계수기(벤치 전용 `draw` · `resized` 횟수) | 원인 노드 확정 | S~M |
| G-9 | T-2 릴리스 표식 또는 정본 고침 | 초기 로딩 판정(PERFORMANCE_PLAN `:183` 벤치 ↔ 릴리스 5 %) | S |
| G-10 | BENCH-10 font_warmup | FN-1~3 판정(§5.10) — 미룸 후보 | M |

---

## B. 저사양 PC Claude Code 세션용 측정 꾸러미

### B.1 빌드를 어디서 만드나

| 안 | 내용 | 오프라인 · 무료 | 장점 | 단점 |
|---|---|---|---|---|
| **① 맥 zip + 세션은 지시서만 clone(권장)** | 깨끗한 커밋에서 `build_windows_bench.sh --step all` → zip 전달(USB). 세션은 저장소를 clone해 지시서를 읽고, zip SHA-256 · `build_info.json`을 대조하고, 실행 · 점검 · 묶음까지 한다 | 측정 자체는 오프라인이다. clone 1회와 세션의 API 통신만 네트워크를 쓴다 | P2~P6과 같은 도구 · 같은 빌드 출처(`git_dirty false` · 템플릿 SHA). M4 벤치 빌드와 PCK 해시가 같아 A/B가 된다(HOWTO `:16`). 그 PC에 템플릿 약 1.2 GB와 에디터가 필요 없다 | USB 전달 한 번이 필요하다. zip이 저장소에 없다(`build/`는 git 제외 — `.gitignore`) |
| ② 그 PC에서 clone + Godot 4.7.2 에디터 + 템플릿 → export | 세션이 받고 export | 내려받기 약 1.2 GB+(공식, 무료) | 전달이 필요 없다 | **빌드 스크립트가 Windows에서 돌지 않는다**(A.1). 서명 없는 exe 두 개가 생긴다. 출처가 맥 빌드와 달라 A/B가 흐려진다. 저사양 디스크 · 시간 부담 |
| ③ 에디터 바이너리로 직접 실행 | `--path .`(가져오기 필요) | 〃 | 전달이 필요 없다 | **판정에 쓰지 않는 빌드**(정본 §2.2 — 에디터 · 디버그는 비용이 다르다). 프로파일러 보조로만 쓴다 |
| ④ zip을 GitHub Release에 올림 | 세션이 받음 | 외부 서비스에 공개 배포 | USB가 필요 없다 | 공개 바이너리 배포가 된다(OD-31 "직접 전달"과 결이 다르다). 사용자 결정 대상 |

- **권장: ①.** 에디터 프로파일러(PERF-017 "상위 함수")는 M4에서만 하고 "기준 기기 아님"을 표시한다. RD-LOW는 PT-06 모니터 + 스윕으로 CPU · GPU 한계를 가른다(추정 — Q-PB-9).

### B.2 꾸러미 구성(새로 만들 것 — P7-K)

| 무엇 | 자리 | 내용 |
|---|---|---|
| 세션 지시서 | `RD_SESSION_GUIDE.md`(새 — docs/release/perf 아래 · 이름 추정) | 세션이 따라 할 단계(B.3) · 할 일 · 하지 말 일(B.7) · 기대 zip 이름 · 크기 · SHA-256 · 결과 이름 규칙 · 점검 명령(PowerShell만). **저장소에는 루트 `CLAUDE.md`가 없다** → 사용자가 붙일 첫 문장 한 줄도 지시서 맨 위에 둔다 |
| 측정 zip | `BoKo_bench_windows_<commit>.zip`(전달) | exe · pck · `override.cfg` · `run_bench.ps1`(p7 계획) · `.cmd` · `build_info.json` · 읽어주세요 |
| ps1 새 계획 | `run_bench.ps1 -Plan smoke\|p7\|soak\|compat` | smoke = 장면마다 1회 · 짧은 창 → 드라이버 · GPU 타이머 · RSS 읽기 확인. p7 = PT-04(BENCH-01~04 low 실사용 5 · 여유 3) + 스윕 + BENCH-05 · 08 냉/온 + p6 + 창 1280×720. soak = PT-05. compat = `--rendering-driver opengl3_angle` 짧은 한 바퀴 |
| 결과 점검 | ps1 끝 요약 줄 | `RD_RESULT: runs=<n> completed=<k> failed=<j> driver=<…> gpu_timer=<…>`. 세션이 파이썬 없이 읽는다 |

### B.3 실행 순서

| 단계 | 세션이 하는 일 | 사람이 하는 일 | 시간(추정) | 산출 |
|---|---|---|---|---|
| 0 준비 | `git clone`(또는 pull) → 지시서 읽기 → zip `Get-FileHash` 대조 → `Unblock-File` → 짧은 경로(`C:\BoKo_bench`)에 압축 풀기 | USB로 zip 전달 · 전원선 · 다른 프로그램 닫기 | 15분 | — |
| 1 기기 기록 | ps1 장치 수집(CIM) 결과 확인 · 등급 판정 초안(§4.1) | 노트북 모델 · 구입 연도 · 화면 크기 · OS 배율 알려 주기 | 10분 | `device.json` + `device_notes.md` |
| 2 연기 시험 | `-Plan smoke` | 화면이 나오는지 눈으로 | 10~15분 | `rendering_driver` · `gpu_timer_supported`. **화면이 안 나오거나 ANGLE로 떨어지면 멈추고 기록** → OD-30 근거 |
| 3 본 측정 | `-Plan p7` 한 번 띄우고 **측정 중 도구 호출 없음**(끝 알림만) | 컴퓨터를 쓰지 않음 | 2.5~3.5 h | 결과 zip 1 |
| 4 장시간 | `-Plan soak`(2 h, 다른 날 또는 밤) | 절전 · 화면 보호기 끄기(사람이 직접) | 2 h 10분 | 결과 zip 2 |
| 5 (선택) 호환 | `-Plan compat` | — | 20분 | ANGLE ↔ 네이티브 비교 |
| 6 (선택) 해상도 · 배율 | 창 1280×720 · 패널 원래 해상도 · OS 배율 125/150 % 각 1회 | 배율 바꾸기 · 되돌리기 | 30분 | §9 "실기기 필요 항목" |
| 7 묶음 | 결과 zip 이름 바꾸기(B.5) · 해시 · `session_notes.md` | USB로 맥에 | 10분 | 전달 묶음 |

- 1차(기준선, Core 0.3.2)와 2차(최적화 뒤 0.3.3)에 **같은 순서**를 두 번 돈다. soak은 2차만 돌려도 된다(누수는 최종 코드로 판정 — 추정).

### B.4 기기 등급 기록

| 칸 | 어디서 | 비고 |
|---|---|---|
| CPU · 코어/스레드 · RAM · GPU 이름 · 드라이버 판 · 해상도 · 주사율 · 디스크 종류 · 노트북 여부 · 전원 | ps1 `Get-DeviceInfo`(CIM) | 컴퓨터 이름 · 사용자 이름은 적지 않는다(`run_bench.ps1:63-87`) |
| `rendering_driver` · `gpu_timer_supported` · OpenGL 판 | 게임 결과 `device` | 맨 먼저 본다(HOWTO `:241`) |
| 출시 연도 · 모델 · OS 배율 · 외장 화면 | 사람 → `device_notes.md` | §4.1 연도 기준 판정 |
| `device_id` · `device_class` | `-DeviceId RD-LOW-01 -DeviceClass low`(기본) | 사양이 RD-LOW 범위 밖이면 `RD-LOW` 대신 **근사(§4.4)**로 적고 판정 칸에 표시 |

### B.5 결과 파일 형식 · 이름

- 실행마다 `boko.perf_result` v1 폴더가 생긴다. 안에는 `<run_id>.json` · `rss.csv` · `cpu.csv` · `gpu_util.csv` · `conditions.json` · `device.json` · `marks.jsonl` · `plan.json` · `summary.txt`가 든다. 세션 묶음은 `results\BoKo_bench_results_<stamp>.zip`이다(`run_bench.ps1:275-276`).
- **제안 이름**: `<YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>.zip`. 정본 기록 자리 `docs/release/perf/data/<날짜>_<device_id>_<phase>/`(PERFORMANCE_PLAN §7.3)와 맞춘다. 맥 쪽에서 `build/perf/incoming/`에 풀고 → 표 도구 → `data/` 폴더 · 보고서로 옮긴다.
- 세션 메모 `session_notes.md`에는 단계별 시작 · 끝 시각, 멈춘 실행과 까닭, 사람이 본 화면 이상(깜박임 · 검은 화면 · 글자 깨짐)을 적는다. 이 메모는 측정값이 아니다(MEASUREMENT_FORM 규칙 — 도구 출력만 옮김).

### B.6 결과 회수 방법(장단점만)

| 방법 | 장점 | 단점 |
|---|---|---|
| **USB → 맥 `build/perf/incoming/`** | 네트워크 · 자격 증명이 없다. HOWTO 절차 그대로다(`:91` · `:231`) | 사람 손이 한 번 더 든다 |
| 세션이 가지(`perf/rd-low-<날짜>`)로 push | 자동이다. 기록이 바로 저장소에 남는다 | 아이 PC에 쓰기 자격 증명이 생긴다. 검토 전 커밋이 생긴다. 기기 사양이 공개된다(단 정본 기록 자리도 공개 저장소다) |
| 메일 · 클라우드 | 익숙하다 | 외부 서비스를 쓴다. 파일 크기 제한이 있을 수 있다(추정) |

### B.7 세션이 하지 말 일

- 저장소 파일 수정 · 커밋 · push(사용자가 따로 허락하기 전까지) · 측정 도구 고치기. 오류가 나면 **기록하고 멈춘다**.
- 측정 중 다른 도구 호출 · 웹 검색 · 대용량 작업(MC-2 CPU ≤ 15 %를 흔든다).
- 품질 · 드라이버 · 해상도를 계획 밖에서 바꾸기. 아이 저장(`%APPDATA%\Godot\app_userdata\…`)을 건드리기 — 벤치는 측정 전용 프로필(MC-7)을 쓴다.
- Godot 에디터 · 템플릿 · 파이썬 · 패키지를 설치하기(① 안에는 필요 없다). 전원 · 절전 · 백신 설정을 직접 바꾸기(사람에게 부탁한다).
- 결과를 고쳐 쓰거나 실패 실행을 빼기. 판정(달성 · 미달)을 세션이 내리기 — 판정은 맥 쪽 도구와 사람이 한다.

### B.8 Windows 함정

| 함정 | 증상 | 대책 |
|---|---|---|
| Mark of the Web · SmartScreen | ps1 차단 · "추가 정보 → 실행" | `Unblock-File` · HOWTO 그대로 |
| ExecutionPolicy | ps1 실행 거부 | `.cmd`가 `-ExecutionPolicy Bypass`(`run_bench.cmd:6`) |
| 줄 끝 | 저장소는 모든 텍스트가 LF다(`.gitattributes:2`). `.cmd`도 LF로 나온다 | 라벨 없는 8줄이라 대개 동작한다(추정). 연기 시험에서 확인한다 |
| ps1 BOM | BOM이 없으면 한국어 문자열이 깨진다 | 지금 BOM이 있다. 새 계획을 더할 때도 지킨다 |
| 세션 셸이 Git Bash | `powershell.exe` 인수 경로 변환 · cp949 출력 깨짐 | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\…\run_bench.ps1"` · 경로는 백슬래시 절대 경로(추정) |
| `python3` 없음 · 스토어 별칭 | 실행하면 스토어가 열린다 | 세션에서 파이썬을 쓰지 않는다(표는 맥에서) |
| 경로 공백 · 한글 · OneDrive 바탕 화면 | 동기화 · 잠금 · 긴 경로 | `C:\BoKo_bench` 같은 짧은 로컬 경로 |
| OpenGL 3.3 미만 · 오래된 인텔 드라이버 | 화면이 안 나오거나 ANGLE로 대체 | 연기 시험 `rendering_driver` 확인. Godot 4 Windows는 GL 3.3이 없으면 ANGLE로 떨어진다(`fallback_to_angle`, 추정 — 확인 안 함) → OD-30 판단 자료 |
| `tasklist` 지역화 · 천 단위 쉼표 | RSS null | `bench_transition.gd:385-396`. 연기 시험에서 null 여부를 본다 |
| OS 배율 125/150 % | 창 크기 · `content_scale` 겹침 | 기록만 한다(§9 실기기 항목) |
| 전원 모드 · 배터리 · Windows Update · 백신 검사 | fps 흔들림 · MC-2 기다림 | 전원선 · MC 기다림 기록 · `conditions.json` |
| 화면 잠금 · 절전 · 보호기 | `frames_drawn` 부족 · soak 중단 | 사람이 설정 · soak 전 확인 |
| **Claude Code 자체** | node 프로세스 RAM(4 GB 기기에서 큼) · 대기 중 CPU | 측정 중 도구 호출 0. 또는 사람이 `.cmd`로 돌리고 세션은 끝난 뒤 묶음만 한다(추정 — 연기 시험에서 세션 켬/끔 한 번 비교) |

### B.9 `WINDOWS_BENCH_HOWTO.md`와의 차이

| 항목 | 지금 HOWTO | 새 꾸러미 |
|---|---|---|
| 독자 | 보호자(더블클릭) | Claude Code 세션 + 보호자 보조 |
| 계획 | p2+p3+p4 73번(약 80분) · p5 38번(약 40분) | smoke → p7(PT-04 · 스윕 · 냉/온 · p6 · 창) → soak → compat |
| 빠진 것 | medium · high · 스윕 · 냉/온 · P6(`:219` · `:131`) | 채움(G-1) |
| 기기 등급 | `-DeviceClass` 기본값뿐 | 등급 판정 · 근사 표시 · `device_notes.md` |
| 점검 | 사람이 결과 zip만 보냄 | 세션이 해시 · 완료 수 · 드라이버를 확인하고 기록 |
| 결과 이름 | `BoKo_bench_results_<stamp>.zip` | B.5 규칙 |
| 실행 이력 | Windows에서 한 번도 안 돔(`:10`) | 연기 시험이 첫 확인이 된다 |

- HOWTO는 지우지 않고 "사람이 직접 할 때" 판으로 남긴다(추정 권장).

### B.10 같은 꾸러미로 할 수 있는 것

| 무엇 | 정본 근거 | 꾸러미 몫 |
|---|---|---|
| 크래시 없음(Windows 몫) | REQ-PROC-171 · TEST_PLAN `:967` | soak의 안정성 판정(크래시 · 타임아웃 · ERROR 0) |
| 누수 확인(Windows 몫) | REQ-PROC-173 · `:969` · PT-05 L-1~L-6 | soak 검사점 |
| 다양한 해상도 · 실기기 | PERFORMANCE_PLAN §9 "실기기 필요 항목"(OS 배율 · 1366×768 · 멀티 모니터) | 단계 6 |
| OD-30 판단 자료 | OD-30 (1) "측정에서 문제가 보일 때만" | 연기 시험 드라이버 · compat 비교 · 화면 이상 메모 |
| 품질 프리셋 확정 | §6 · Queen Q-D3 | low 실사용 + medium 여유 + 스윕 |
| PT-AB 재판정 | §8 PT-AB(RD-LOW 대기) | p7 안 BENCH-09 짝 |
| 바람방울 결정 | D-122 Q-6M-6 | 실제 허브 창 값(G-4) |
| 읽어 주기 실기기(선택) | P6 사람 확인 대기 | 한국어 음성 유무만 기록(벤치 안 탐침이 필요하다 — 추정) |

---

## C. 최적화 후보와 원인 단서

| # | 후보 | M4 증상 | 원인 단서 | 고칠 안(추정) | 파일 | 크기 |
|---|---|---|---|---|---|---|
| **C-1** | **BUG-0090 퍼즐 화면 틀 비용** | 여유 틀 1.98 → 4.51 · 2.44 → 5.30 ms(+117~128 %, `da44ea1`부터)(PHASE6_REPORT `:167`) | 편집만 상태에서도 늘었다. SubViewport 비율은 0.50 그대로이고 블록 다시 그리기는 0번이다. `sample`에서 `glBufferData` · vm 할당 5 → 444 · `memmove` 19 → 220 · sin/cos가 보인다 → **2D 노드가 틀마다 다각형 · 호를 다시 올린다**(polish `:186-191`) | ① `board_overlay.gd:211-238`: `_notification`(RESIZED · THEME_CHANGED · TRANSLATION_CHANGED)에서 레이아웃 + `queue_redraw`, `_draw`가 cos/sin 9점 모서리 · **그릴 때마다 `StyleBoxFlat.new()`** → 레이아웃 · 테마 핑퐁이면 틀마다(1순위 의심). ② FitLabel `base_size()`의 font_size override 지우기 · 다시 걸기 → THEME_CHANGED 고리(`block_view.gd:323-420`, `_busy` 가드 있음). ③ `overlay_marks.gd` 점선 · 띠 링. ④ HintDots `draw_arc`(`control_bar.gd`). ⑤ `new_block_art.gd:128-130`(카드가 열렸을 때만 틀마다 `queue_redraw`) | 벤치 전용 계수기(G-8)로 노드를 확정한다 → 핑퐁 끊기 · StyleBox 캐시 · 기하 캐시 | `presentation/hud/{board_overlay,overlay_marks}.gd` · `presentation/editor/{block_view,control_bar}.gd` | M~L |
| **C-2** | **바람방울 반짝 입자** | 허브 틀 +45~94 % · draw +13~21 %. 진단에서 끄면 3.51 → 1.80 ms · draw +7(polish `:201`) | 방울마다 GPUParticles3D 둘 · 늘 emitting · **방출기마다 새 `ParticleProcessMaterial`** · `visibility_aabb` 8 m · 30 fps 고정(`procedural_fx.gd:25` · `:41` · `:236-250`). 허브 8개 × 2 | 재질 공유 · 화면 밖이면 멈춤(`VisibleOnScreenEnabler3D` · `visibility_range`) · low에서 비율 0(멈춘 반짝 = 움직임 줄이기 대체와 같은 꼴) · `set_fx_ratio`(`hub_bells.gd:85`) 연결 확인 | `presentation/explore/hub_bells.gd` · `presentation/procedural/procedural_fx.gd` | S~M |
| **C-3** | **보코 상태 열기**(BUG-0089) | 월드맵 위 196.6 · 206.3 ms, 허브 위 52~59 ms(PHASE6_REPORT `:165`) | 열 때마다 SubViewport(own_world_3d) · Environment · 빛 · `RigFactory.from_assets` 새 리그(`character_status_screen.gd:431-498`). 월드맵 위에서만 큰 것은 **첫 셰이더 · 재질 컴파일**(Compatibility는 매 실행 냉 셰이더 — P5 기록 `:101`)로 보인다(추정) | 미리보기를 다음 틀로 미룬다(결함 파일 안). 리그 · 재질 미리 데우기(부팅 뒤 빈 틀) · ADR-0024 "닫으면 해제"는 유지 | `presentation/menus/character_status/character_status_screen.gd` | M |
| **C-4** | **설정 열기**(BUG-0089) | 107~119 ms | `setup`이 탭 7개를 한 틀에 만든다(`settings_screen.gd:92-150`). 라이선스만 이미 지연(`:245` · `:510`) | 보이는 탭 먼저, 나머지는 탭을 누를 때(또는 다음 틀). BUG-0093 HFlow 고침과 같은 파일 | `presentation/menus/settings/settings_screen.gd` | S~M |
| **C-5** | **`discover_all` 글 검사** | 59.5(P5) → 65.9 ms(P6). 계단 둘: `d0596e4..794107d` ~+3 ms(원인 못 찾음) · `6edd434..d5f9085` ~+3.4 ms(polish `:207-209`) | `LocKey.has_control_char` GDScript 글자 반복 — 1,100개 · 29,291자에 2.65 ms(`loc_key.gd:124`, 호출 `json_catalog_loader.gd:167`). `has_markup` 0.14 ms | 빠른 길(바이트 범위 검사 · `String.find`류 한 번)로 바꾼다. RegEx를 쓰면 domain 층 규칙을 확인한다(추정). 첫 계단은 진단 빌드로 | `core/domain/localization/loc_key.gd` | S |
| C-6 | 로딩 경로(냉 셰이더) | 엔진 → 메뉴 1463 ms · `world_enter` 첫 917~961 · 교차 859~874 ms · boot_ms 487.9(P5 기록) | 셰이더 캐시 파일이 매 실행 0개 → 첫 진입마다 컴파일. 안개 셰이더도 첫 진입 +50 ms(P5 `:98-113`) | OPT-6d 셰이더 미리 데우기(덮개 뒤) · RD-LOW 값을 본 뒤 결정. 예산 3 s(`budgets.json`) 대조 | `presentation/app/**`(셸) · 전환 덮개 | M |
| C-7 | RSS 추이 | 음악 바퀴마다 +13 MiB · 최대 413.6. OggVorbis 7.5 MB 통째 메모리(PHASE6_REPORT `:166`). 보코 상태 10번에 +3~5 MiB | 곡 스트림 해제 시점 · 리그 · 재질 캐시(추정) | 먼저 PT-05로 **누수인지 평탄해지는지** 본다 → 넘으면 곡 해제 · 범위 캐시(ADR-0024 RM 규칙) | `presentation/audio/**` · `core/infrastructure/resource/resource_manager.gd` | S~M |
| C-8 | 월드 전환 정리 | PT-01 정확 검사는 P4~P6 통과 | `stale_cached` · `core_reloads` 검사는 이미 있다(`judge_perf.py` 머리) | soak의 L-1~L-6로 남은 것만 | — | S |
| C-9 | BUG-0088 · BUG-0064 그림(성능 아님 — Core 판 묶음용) | — | 0088 `module_validator.gd` `TOP_FILES` ↔ `FILE_BAD_NAME`. 0064는 4칸 색 차 미달(`BUG-0064.md:12`) | 0088 = 다음 Core PATCH + MODULE_SYSTEM 2.1 · 0064 = 색 · 바닥 · 윤곽선 중 하나 | `core/application/module/module_validator.gd` · 팔레트 | S · S~M |

- **상위 5(효과 ÷ 위험 — 추정)**: C-1(퍼즐 = 아이가 가장 오래 보는 화면, +120 %) > C-2(허브 +45~94 %, 고치기 쉬움) > C-3(모달 > 100 ms 예산 2배) > C-5(작고 안전함) > C-4(예산 바로 위 · 0093과 묶음).
- **BUG-0090 진단 순서**: ① 벤치 기능 태그일 때만 모든 CanvasItem의 `draw` · `resized` 신호에 계수기를 달아 노드 경로별 초당 횟수 상위 10을 결과 JSON에 넣는다 → ② 상위 노드의 `_notification` 이유를 기록 → ③ 하나씩 끈 진단 빌드로 같은 시각 A/B(P6-M 방식). `da44ea1`은 한 커밋이라 bisect로 더 좁힐 수 없다 — 파일 단위로 되돌려 본다(추정).

---

## D. Core 변경 범위 예측

### D.1 묶음 후보(0.3.3 PATCH 한 번 — 추정)

| 항목 | Core 파일 | 분류(추정) | 비고 |
|---|---|---|---|
| BUG-0090(C-1) | `presentation/hud/*` · `presentation/editor/*` 중 원인 파일 | PATCH(동작 같음) | 원인 확정 뒤 범위가 정해진다 |
| BUG-0089(C-3 · C-4) | `settings_screen.gd` · `character_status_screen.gd` | PATCH | ADR-0024 수명 규칙 유지 |
| BUG-0093 | `settings_screen.gd` `_choice_row()` | PATCH | **0089와 같은 파일** |
| 바람방울(C-2) | `hub_bells.gd` · `procedural_fx.gd` | PATCH(low 끔이면 GAME_DESIGN §9.9 문장도) | RD-LOW 값 뒤 결정 |
| discover(C-5) | `loc_key.gd` | PATCH | domain 층 |
| BUG-0088 | `module_validator.gd` + MODULE_SYSTEM 2.1 | PATCH | 결함 파일이 "다음 Core PATCH" |
| BUG-0064 그림 | 팔레트 · 타일 | PATCH | 결함 파일 `:12` "Core 다음 판" |
| 셰이더 미리 데우기(C-6) | 셸 · 덮개 | PATCH | 선택 |
| T-2 표식(G-9) | `presentation/app/**` · `core/infrastructure/logging` | PATCH | Queen 결정 |
| OD-30 호환 모드 칸 | `presentation/menus/parent/**` + 실행 인수나 `override.cfg` 쓰기 | **설정 키를 더하면 MINOR일 수 있음**(추정) | 측정에서 문제가 보일 때만 |

- 측정 도구(`tests/performance/**` · `tools/**` · `export_presets.cfg` · 런처)는 Core 경계 밖이다(PHASE6_REPORT `:72` 경계 정의). 동결 규칙 4에 따라 나열만 한다.
- **원칙**: P6처럼 태그 뒤 PATCH가 둘 셋 생기지 않게, 최적화 묶음을 **통합(I) 한 번 → 0.3.3 한 번**으로 낸다. 기준 기기 2차 측정이 그 태그 커밋을 잰다.

### D.2 파일 겹침

| 파일 | 닿는 일 | 한 명에게 |
|---|---|---|
| `presentation/menus/settings/settings_screen.gd` | BUG-0093 · BUG-0089 · (OD-30이면) 설정 노출 | P7-O2 |
| `presentation/editor/coding_editor_screen.gd`(1,563줄) | C-1 진단 · 고침 | P7-O1 |
| `presentation/procedural/procedural_fx.gd` | 바람방울 · 다른 fx(입기 반짝 등) | P7-O3 |
| `tests/performance/bench/bench_runner.gd` | 꾸러미 계획 · BENCH-04 · 06 · 진단 계수기 · 실제 허브 | P7-K(다른 작업자는 요청 메모) |
| `tests/performance/launcher/run_bench.ps1` · `run_matrix.sh` | 계획 p7 · soak · compat | P7-K |
| `docs/quality/PERFORMANCE_PLAN.md` · `tests/performance/budgets.json` | 예산 확정 · 실패 기준 · 계획 이름 | Queen(단계 0 · 6) |
| `core_info.gd` · `project.godot` · `CHANGELOG.md` | 0.3.3 | P7-I |

---

## E. 작업 분해 초안

### E.1 원칙

1. **측정 꾸러미가 먼저다** — 기준 기기 1차는 **최적화 전 0.3.2**(기준선)를 잰다. 그래야 "로딩 개선 전후"(PERF-019)와 바람방울 결정이 데이터로 선다.
2. **사용자 PC 시간이 임계 자원이다** — 세션은 두 번(1차 · 2차)으로 묶고 soak은 밤에 돈다. 맥에서 같은 계획을 먼저 리허설한다(`run_matrix.sh --plan p7`).
3. 최적화는 같은 시각 A/B(P6-M 방식, §3.2)로만 주장한다. RD-LOW 값은 2차에서 확인한다.
4. Core는 통합 한 번 → 0.3.3 한 번이다(D.1). 같은 단계에서 같은 파일을 두 작업자가 맡지 않는다(D.2).

### E.2 단계 · 작업자 · 범위 · 소유

| 단계 | 작업자 | 범위 | 소유 | 크기 |
|---|---|---|---|---|
| 0 | Queen + **P7-S 계약** | 계획 이름(smoke · p7 · soak · compat) · 결과 이름 규칙 · 판정 스크립트 입출력(→ PA와) · 진단 계수기 칸 · PERFORMANCE_PLAN 판 올림 · 지시서 뼈대 | `docs/quality/PERFORMANCE_PLAN.md` · `RD_SESSION_GUIDE.md`(새 — docs/release/perf 아래)(뼈대) | S |
| 1 | **P7-K 측정 꾸러미** | G-1 · G-3 · G-4 · G-6 · G-7 · G-8(계수기 틀) · ps1 새 계획 · 요약 줄 · 지시서 완성 · HOWTO 손질 · 맥 리허설 | `tests/performance/launcher/**` · `tests/performance/bench/{bench_runner,bench_hub}.gd` · `tools/development/{build_windows_bench.sh,summarize_bench.py}` · `docs/release/perf/{RD_SESSION_GUIDE,WINDOWS_BENCH_HOWTO}.md` | L |
| 1 | **P7-L 장시간 · 누수** | G-2 BENCH-06 soak(새 `bench_soak.gd`) · 검사점 · L-1~L-6 · PT-05 판정 스크립트 | `tests/performance/bench/bench_soak.gd`(새) · `tools/performance/judge_perf.py`(pt05 절) | M~L |
| 1 | **P7-O1 퍼즐 화면** | C-1 진단(계수기 사용) → 원인 확정 → 고침 · 회귀 시험 | `presentation/editor/**` · `presentation/hud/{board_overlay,overlay_marks}.gd` · `presentation/procedural/new_block_art.gd` | M~L |
| 1 | **P7-O2 설정 · 보코 상태** | C-3 · C-4 · BUG-0093(+ 화면 순회에 display · gameplay 탭) | `presentation/menus/{settings,character_status}/**` | M |
| 1 | **P7-O3 허브 · 로딩 · 글** | C-5 · C-9(0088 · 0064 그림) · C-2 **구현만**(비율 · 공유 재질 · 화면 밖 멈춤 — low 끔 여부는 1차 값 뒤) · C-6 후보 시제품 | `presentation/explore/hub_bells.gd` · `presentation/procedural/procedural_fx.gd` · `core/domain/localization/**` · `core/application/module/module_validator.gd` | M |
| 1.5 | P7-K | 깨끗한 커밋(0.3.2 코드 + 도구) → zip · SHA-256 → 사용자 전달 | 위와 같음 | S |
| 2 | **P7-W1 기준 기기 1차**(사용자 + 세션) | B.3 단계 0~3 · 5 · 6 → 결과 회수 → 맥에서 표 · 기록(`data/<날짜>_RD-LOW-01_P7/`) | `docs/release/perf/**`(기록 작업자) | (사용자 반나절) |
| 2 | P7-R 해상도(→ PA와 나눔) | §9 G · S(M4 창) · P 참고 측정 | PA가 정함 | M |
| 3 | **P7-I 통합 · 0.3.3** | O1~O3 병합 · 바람방울 low 규칙 확정(1차 값) · headless + 창 + 대리 점검 · 0.3.3 태그 · 새 zip | O 소유 전부(이 단계 단독) · `core_info.gd` · `project.godot` · `CHANGELOG.md` | M |
| 4 | **P7-W2 기준 기기 2차** · **P7-M M4 재측정** | 같은 꾸러미 + soak(Windows) + compat / M4 PT-01~06 · PT-05 2 h(macOS 판정) · 전후 비교 · PT-06 병목 목록 · 에디터 프로파일러 | `docs/release/perf/**` · `tools/performance/**` | M |
| 5 | 반박 검토 R-α · R-β | R-α: 측정 정직성 · 4값 · 기기 등급 · 근사 표시 · 빌드 출처. R-β: 최적화가 고대비 · 움직임 줄이기 · 읽어 주기 · 창 배치를 깨뜨렸나 | 읽기 전용 | — |
| 6 | 수정 + 정본 동기화 | 예산 확정(§5.8 경고 → 실패) · 품질 프리셋(Q-D3) · OD-30 결론 · 0.3.x PATCH(보고) | 지적별 · Queen | — |
| 7 | Queen + 사용자 | 게이트(→ PA 판정표) → PHASE7_REPORT | — | — |

- **작업자 수**: 구현 6(S · K · L · O1 · O2 · O3) + 통합 1 + 측정 2(W · M) + 반박 2. 단계 1 동시 최대는 5다.
- **합칠 수 있는 것**: L → K(같은 bench 폴더, 대신 K가 L이 된다), O2 → O3(작으면). **뺄 수 있는 것**: BENCH-10 · 셰이더 미리 데우기(C-6) · compat 단계 · 읽어 주기 탐침.

### E.3 임계 경로

`S(계약)` → `K(꾸러미 · 리허설 · zip)` → **사용자 1차 세션** → `I(바람방울 규칙 · 0.3.3)` → `새 zip` → **사용자 2차 세션 + soak** → `M 표 · 보고` → 반박 → 게이트.

- O1~O3는 K와 나란히 간다. 다만 **C-2 low 규칙만 1차 값을 기다린다**. 사용자 세션 두 번이 일정을 정한다(각 반나절 + 밤 2 h — 추정).

---

## F. 위험

| # | 위험 | 근거 | 대책 |
|---|---|---|---|
| F-1 | ps1이 Windows에서 처음 돈다 — 문법 · WMI · 인코딩 오류로 1차 세션이 날아간다 | HOWTO `:10` · `:133` | smoke 계획 · 맥 리허설 · 실패하면 세션이 멈추고 기록(고치지 않음) → 맥에서 고쳐 새 zip |
| F-2 | **Claude Code 세션이 측정을 흔든다**(node RAM · 대기 CPU) | 4 GB 기기 가정 · MC-2 | 측정 중 도구 호출 0 · 대안: 사람이 `.cmd`로 돌림 · smoke에서 켬/끔 1회 비교 |
| F-3 | 집 PC가 RD-LOW 범위 밖(너무 새것 · 너무 낡음) | §4.1 · OD-05 (2) | 등급 판정 규칙 · "근사" 표시 · 판정 칸에 이유 |
| F-4 | RD-NORMAL이 없다 → 일반 PC 60 fps 행이 판정 불가 | TEST_PLAN `:968` | → PA · 사용자 질문 U-1 |
| F-5 | GL 3.3 미지원 · ANGLE 대체 · 검은 화면 | ADR-0001 `:35` | smoke에서 드라이버 확인 → OD-30 (1) 자료 |
| F-6 | 1차 전에 최적화가 들어가 "전후"가 사라진다 | PERF-019 | 1차 = 0.3.2 고정(E.1-1) |
| F-7 | 결과가 섞이거나 빠진다(두 세션 · 여러 zip) | — | B.5 이름 규칙 · `build_info` 커밋 · SHA-256 · `session_notes.md` |
| F-8 | BUG-0090 원인을 못 찾는다(릴리스 템플릿에 기호 없음) | polish `:191` | 계수기 먼저 · 기한을 넘기면 미룸 목록에 이름으로 |
| F-9 | 바람방울 low 끔이 아트 · 정본을 바꾼다 | GAME_DESIGN §9.9 | 데이터로 결정 · 사람 확인(U-4) |
| F-10 | 최적화가 접근성 · 움직임 줄이기 · 고대비를 깨뜨린다 | P6 기능 | R-β 과녁 · 회귀 시험 |
| F-11 | Core 태그 뒤 PATCH가 늘어난다(P6는 0.3.1 · 0.3.2) | PHASE6_REPORT §2.2 | 통합 한 번 · 2차 측정 전 동결 |
| F-12 | 공개 저장소에 기기 사양이 올라간다 | §7.3 기록 자리가 저장소 안 | 이름 · 사용자 칸 없음(`run_bench.ps1:63-87`) · 모델명은 사람 동의 |
| F-13 | soak 중 절전 · 업데이트 재부팅 | Windows | 사람이 설정 · `conditions.json` · 실패는 판정 불가로 |
| F-14 | `tasklist` RSS null → 메모리 판정 불가 | `bench_transition.gd:385-396` | smoke에서 확인 · 안 되면 ps1 쪽 `Get-Process` 값으로 보충 |

---

## G. 질문

### G.1 Queen 결정 질문

| ID | 질문 | 권장안 | 근거 |
|---|---|---|---|
| Q-PB-1 | 측정 빌드 출처 | **① 맥 zip + USB**, 세션은 clone으로 지시서만 | B.1 · A.1(스크립트가 Windows에서 못 돎) |
| Q-PB-2 | 꾸러미 계획 꼴 | ps1 `-Plan smoke \| p7 \| soak \| compat` 넷 · `run_matrix.sh --plan p7` 짝 | G-1 · HOWTO `:219` |
| Q-PB-3 | 지시서 자리 · 시작 방법 | `RD_SESSION_GUIDE.md`(새 — docs/release/perf 아래) + 첫 문장 한 줄. 루트 `CLAUDE.md`는 만들지 않음(맥 세션에도 닿는다) | 저장소에 루트 `CLAUDE.md`가 없다 |
| Q-PB-4 | 1차 측정 코드 | Core 0.3.2 그대로(기준선) | E.1-1 · PERF-019 |
| Q-PB-5 | Core 판 | 최적화 · 결함 묶어 **0.3.3 PATCH 한 번**. OD-30 칸이 설정 키를 더하면 그때 MINOR를 따로 판단 | D.1 |
| Q-PB-6 | T-2 표식 | 벤치 빌드가 이미 릴리스 템플릿이다 → 정본 `:183`을 "벤치 빌드 = 릴리스 템플릿 + 측정 파일"로 고치고 T-2는 미룸 — 또는 셸에 한 줄 | G-9 |
| Q-PB-7 | 바람방울 결정 규칙 | RD-LOW 실제 허브 `fps_avg`/`low1`이 저사양 기준을 못 넘고 반짝을 끈 진단에서 넘으면 → low에서 멈춘 반짝. 넘으면 공유 재질 · 화면 밖 멈춤만 | D-122 Q-6M-6 · C-2 |
| Q-PB-8 | BENCH-02 장면 | 시험 허브 → 실제 월드 허브(가장 무거운 허브 · 방울 8)로 바꾸고 옛 장면은 A/B 기준으로만 | `bench_hub.gd:11` |
| Q-PB-9 | 에디터 프로파일러 | M4에서만("기준 기기 아님"). RD-LOW는 PT-06 모니터 + 스윕 | B.1 · PERFORMANCE_PLAN `:173` |
| Q-PB-10 | 결과 회수 | USB 기본 · push는 사용자가 원할 때 가지로만 | B.6 |
| Q-PB-11 | BENCH-10 · 셰이더 미리 데우기 | 미룸 후보(RD-LOW에서 첫 진입 끊김이 예산을 넘을 때만) | G-10 · C-6 |

### G.2 사용자에게 물을 것(꼭 필요한 것만)

- **U-1 기준 PC가 몇 대인가요?** 저사양 한 대뿐이면 일반 PC(60 fps) 행은 "판정 불가"로 남는다(REQ-PROC-172 — PA와 같이 묻는다). 그 PC의 대략적인 사양(구입 연도 · RAM · 그래픽)을 미리 알면 등급 판정이 빨라진다.
- **U-2 측정에 그 PC를 두 번 쓸 수 있나요?** 각 반나절 + 밤 2시간(장시간 시험)이 든다. 안 되면 1차만 하고 2차는 축약(PT-05 30분 — TEST_PLAN `:990` 꼴)으로 한다.
- **U-3 결과 회수**: USB로 맥에 옮기는 것(권장)으로 할까요, 세션이 저장소에 올리는 것을 허락할까요?
- (조건부) **U-4** 저사양 측정에서 허브가 느리면, '낮음' 품질에서 바람방울 반짝을 멈춘 그림으로 바꿔도 될까요?
