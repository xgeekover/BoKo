# Phase 7 단계 2 — P7-M 메모 (M4 측정 1차) (작업자 메모, 정본 아님)

> 지시: Queen → P7-M(2026-12-20 — PHASE7_PLAN 단계 2 · 4 행). 기준 커밋 `22c4af7e`(`git merge-base --is-ancestor 22c4af7e HEAD` 참 — 확인함).
> 읽은 것: PERFORMANCE_PLAN v0.6.3 1.2 · 2.2 ~ 2.4 · 3 · 7.1 ~ 7.3 · 8 · 10.2절, BRIEF D-127 ~ D-141, PHASE7_PLAN, PHASE7_NOTES_K · L(0 · 6절) · J(6.2절) · LK · O1 · O2 · O3,
> 앞 기록 `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md`, TEST_PLAN 5.6절 · `tools/ci/check_required_tests.py` `EVIDENCE_SPEC[7]`.
> 기기 = 개발 맥 M4-DEV(등급 `ref_dev` — **기준 기기 아님**). 이 메모의 모든 맥 값은 "실측 M4 — 기준 기기 아님"이다.
> 빌드(Queen이 메인 체크아웃에서 만든 공식 4.7.2 macOS 릴리스 템플릿 벤치 빌드 — 읽기 · 실행만): 전 `build/bench_builds/macos_3f90687`(커밋 `3f90687` ·
> `git_dirty: false` — 저사양 PC 1차 zip과 같은 커밋 · Core 0.3.2 + 측정 도구 · 최적화 전) · 후 `build/bench_builds/macos_437af16`(커밋 `437af16` · dirty false —
> O1 · O2 · O3 · LK · R 병합 뒤). 두 빌드의 `run_bench.sh` · `run_matrix.sh`는 바이트까지 같고 저장소 `tests/performance/launcher/`와도 같다.
> `tests/performance/` · 벤치 장면은 `3f90687..437af16` 사이에 바뀌지 않았다(바뀐 도구 = `tools/performance/judge_perf.py`뿐 — 빌드에 안 듦) → A/B 차는 제품 코드 몫.

## 0. 진행 표

| # | 할 일 | 상태 | 시각(UTC) | 근거 |
|---|---|---|---|---|
| 0 | 시작 확인 · 읽기 · 보조 스크립트 | 끝 | 19:21 ~ 19:40 | 1절 |
| 1 | 전후 A/B | 끝 — 72/72 실행 · 유효 65 · 무효 7(부하 통제 실패) | 요청 19:33:21Z · 화면 풀림 기다림 10,866 s · 22:34:27Z ~ 00:50:45Z(2 h 16 min) | 2 · 3절 |
| 1a | App Nap(Queen 알림) | A/B = 기본(켜짐) · 뒤 계획 = 벤치 도메인 끔 | 00:51:50Z 끔 | 3절 |
| 2 | `p7` 맥 리허설 | 끝 — 140/140 COMPLETED · `check=ok` | 00:52:11Z ~ 04:18:41Z(3 h 26 min 30 s) | 4절 |
| 3 | PT-05 soak 2 h | 끝 — `PT05_RESULT: MET`(macOS 몫) · 186바퀴 | 04:19:26Z ~ 06:20:50Z(2 h 1 min 24 s) | 5절 |
| 4 | PT-02 스테이지 패스 | 끝 — `PT02_OVERALL: MET` | 06:21:17Z ~ 06:29:01Z(실행 7.5 min) | 6절 |
| 5 | (선택) 에디터 프로파일러 | 하지 않음 | — | 7절 |
| 6 | App Nap 되돌림 · 보관 · 보고서 · E 게이트 · R1 · R2 · 커밋 | 끝 | 06:29Z ~ | 7 · 8절 |

## 1. 준비

- 화면 잠김: 19:22:30Z `ioreg -n Root -d1 -a` `CGSSessionScreenIsLocked` = true → 5분마다 확인하는 대기 고리(`wait_unlock.sh` — scratchpad, 커밋 안 함)를 19:22:59Z에 시작.
- 주 모니터 1920 × 1080 @ 60 Hz 하나 · 전원 AC(`pmset -g batt`) · 다른 Godot · BoKo 실행 파일 0.
- MC-2 예비 확인(`run_bench.sh --check-conditions`, 19:24Z): CPU 10 s 12 % ≤ 15 · `other_godot_processes` 0. **다른 프로젝트의 파이썬 시험 프로세스 하나가 코어 하나를 100 % 쓴다**
  (10코어의 10 % — P6 기록 때와 같은 꼴, Godot이 아니라 MC-1에 걸리지 않음 · 내 것이 아니라 건드리지 않음).
- 기준선 빌드에서 카드 닫힘 실행 확인(headless — 길만 확인, 값은 쓰지 않음): `macos_3f90687/run_bench.sh … --card closed --window-args --headless` →
  `BOKO_BENCH RESULT: COMPLETED … userdir=BoKo_bench card=closed:shut`. 창 실행 확인은 A/B 첫 묶음.
- 보조 스크립트(새 — `tools/performance/` 아래, 내 소유):
  - `p7m_ab.sh` — 두 빌드의 `run_bench.sh`를 번갈아 부르는 A/B 실행기(계획 72번 — 머리 주석). `--dry-run` 72줄 확인.
  - `p7m_ab_table.py` — A/B 표(중앙값 · p95 · 1 % low · 차 % · 편차 한도 · P6 구간 · 부팅). headless 탐침 결과로 무효 판정(그림 안 그림) 확인.
  - `p7m_archive.py` — 보관본(§7.3 — 큰 결과 JSON은 frame_ms 그대로 · samples · 틀마다 CPU/GPU 배열 1/10 · 원본 SHA-256, 절대 경로 지움 · 사용자 폴더 뺌).
- 바깥 시계: `run_bench.sh`(macOS)는 `marks.jsonl`(바깥 시각)을 쓰지 않는다(탐침 실행에 없음 — §2.3 3단계). 그래서 BENCH-08은 실행기 값 `engine_ms_at_menu` · `boot_ms`로 본다.

## 2. 전후 A/B (할 일 1 — 실측 M4, 기준 기기 아님 · 같은 기기 같은 시각 상대 비교)

- 명령(그대로): `caffeinate -dimsu tools/performance/p7m_ab.sh --before build/bench_builds/macos_3f90687 --after build/bench_builds/macos_437af16 --out build/perf/2026-12-20_M4-DEV_P7_ab_437af16 --device-id M4-DEV --device-class ref_dev`
  (scratch 감싸개가 화면 풀림 · 다른 Godot 0을 기다린 뒤 시작) → 표 `python3 -I tools/performance/p7m_ab_table.py build/perf/2026-12-20_M4-DEV_P7_ab_437af16 --out <폴더>`.
- 순서: 묶음(여유 → P6 → 부팅) 안에서 반복 r마다 홀수 r = 전 → 후, 짝수 r = 후 → 전(ABAB). 여유 = BENCH-01 카드 열림 · 닫힘 · BENCH-02 실제 허브 · BENCH-04 메뉴 각 5회(전체 화면 · low · vsync 끔),
  P6 = BENCH-05 `ui` · `status` 각 3회(1280x720 · 실사용), 부팅 = BENCH-08 냉(새 사용자 폴더) → 온 각 5회. 실행 사이 10 s.
- 시각: 요청 19:33:21Z → **화면 잠김 기다림 10,866 s**(3 h 1 min — 19:22:30Z부터 잠김) → 22:34:27Z 시작 → 00:50:45Z 끝(**2 h 16 min 18 s**). 72/72 실행 · COMPLETED 72 · 크래시 0 · 외부 타임아웃 0.
- 화면 잠김 표본(30 s마다) — 잠김 0번. MC-1 72/72 맞음.
- **부하 통제 실패 7번**(MC-2 — 300 s 기다린 뒤 진행, 표에서 뺌 · 지우지 않음): 전 5(BENCH-04 r1 · BENCH-02 r5 · BENCH-04 r5 · P6 ui r1 · P6 status r1) · 후 2(BENCH-01 닫힘 r5 · BENCH-04 r5).
  CPU 10 s = 17 ~ 100 %. 까닭 = **다른 프로젝트의 파이썬 시험 프로세스(코어 하나 100 %)와 그 밖의 부하** — 내 것이 아니라 건드리지 않음. **연달아 3번**이 한 번 있었다(23:41:34Z 전 메뉴 r5 → 23:47:22Z 후 메뉴 r5 → 23:53:10Z 전 P6 ui r1 — Queen 알림 전).
- **측정 조건 어긋남 — 화면**: A/B 72번 모두 결과 `device.display = 2560x1440@144`(주 모니터). 지금 `system_profiler` = 주 2560x1440@144 + 둘째 1920x1080@60(모니터 둘).
  준비 때(19:24Z)는 1920x1080@60 하나였다 — 잠김이 풀린 뒤 사람 쪽에서 모니터가 바뀜(이 작업이 바꾸지 않음 · P6-M 기록의 화면 바뀜과 같은 두 모니터).
  전체 화면 여유 측정은 2560x1440으로 그렸다. 전 · 후가 같은 조건이라 상대 비교는 그대로 — 절대값은 1920x1080 값과 섞지 않는다. → Q-M-1.

### 2.1 결과 요약(유효 실행만 · 중앙값(최소–최대, n))

| 장면 · 지표 | 전 `3f90687` | 후 `437af16` | 차 | 같은 빌드 편차(§3.2 — fps 15 % · RSS 10 %) |
|---|---|---|---|---|
| BENCH-01 카드 열림 fps_avg | 120.2 (116.2–124.7, 5) | 190.2 (188.8–199.0, 5) | **+58.3 %** | fps 7.0 / 5.4 % 안 · **RSS 11.0 / 11.1 % 넘음**(아래 2.2) |
| BENCH-01 카드 열림 frame_ms p50 · p95 | 8.02 · 10.77 | 4.80 · 7.53 | −40.1 % · −30.1 % | |
| BENCH-01 카드 열림 1 % low | 65.6 (39.5–75.7) | 95.4 (91.1–99.3) | +45.5 % | |
| BENCH-01 카드 닫힘 fps_avg | 221.0 (218.7–228.7, 5) | 226.5 (211.8–232.5, 4) | +2.5 % | 4.5 / 9.1 % · RSS 0.6 / 0.1 % 안 |
| BENCH-02 허브 fps_avg | 198.0 (188.6–209.3, 4) | 226.4 (207.1–234.8, 5) | **+14.4 %** | 10.5 / 12.2 % · RSS 0.8 / 0.8 % 안 |
| BENCH-02 허브 frame_ms p50 · p95 | 4.92 · 8.03 | 4.32 · 7.50 | −12.1 % · −6.7 % | |
| BENCH-04 메뉴 fps_avg | 375.1 (358.1–397.2, 3) | 365.6 (351.0–398.9, 4) | −2.5 % | 10.4 / 13.1 % 안 — 차 = 편차 안(바뀌지 않음) |
| P6 설정 열기 최대 ms | 119.0 (114.4–123.7, 2) | **61.5** (58.2–65.0, 3) | −48.4 % | (P6 = 실사용 · vsync — 상대) |
| P6 보코 상태 열기(허브 — ui 대본) 최대 ms | 55.2 (2) | 33.5 (3) | −39.4 % · > 50 틀 2 → 0 | |
| P6 보코 상태 **월드맵 위** 열기 최대 ms | 185.8 (161.7–192.8, 20) | **184.1** (159.8–214.2, 30) | −0.9 % | **열 때마다 100 ms 넘는 틀 1개 — 전 20/20 · 후 30/30**(2.3) |
| P6 보코 상태 허브 위 열기 최대 ms | 40.8 (20) | 38.7 (30) | −5.1 % | 100 넘음 0 |
| BENCH-08 냉 engine_ms_at_menu | 1789 (1754–2006, 5) | 1806 (1744–1957, 5) | +1.0 % | 바뀌지 않음 |
| BENCH-08 온 engine_ms_at_menu | 1792 (1744–1803, 5) | 1737 (1734–1765, 5) | −3.1 % | |

- 카드 몫(열림 p50 − 닫힘 p50): 전 4.00 ms → 후 0.81 ms(**−80 %** — BUG-0090 · O1). 닫힘 화면은 그대로(+2.5 % — 편차 안) → 차는 카드 경로 몫.
- BENCH-02 허브 −12 % p50(O3 바람방울 재질 공유 · 화면 밖 멈춤). draw call 82 → 81.
- 표 전체 = 보관본 `ab/ab_table.md`(실행마다 = `ab_table.json`).

### 2.2 같은 빌드 반복 사이 편차 · 튀는 실행(Queen App Nap 알림 ①)

기준: 같은 빌드 · 같은 설정 중앙값에서 fps_avg · p50 ±7.5 %, 1 % low ±15 %, RSS 최대 ±5 %, 부팅 ±7.5 % 넘게 벗어난 실행(scratch `ab_outliers.py` — 커밋 안 함).

| 쪽 | 실행(시각 UTC) | 값 · 중앙값 · 벗어남 | 잠김 기록 · 맨 앞 앱 · 우선순위 |
|---|---|---|---|
| 전 · 후 | BENCH-01 열림 **r1**(22:34:27Z · 22:36:04Z) | RSS 최대 561.6 · 564.8 vs 507.2 · 511.7 MiB(+10.7 · +10.4 %) | 잠김 0 · 관찰 전(00:04Z부터 관찰) |
| 전 | BENCH-01 열림 r5(23:25:28Z) · r4(23:13:10Z) | 1 % low 39.5(−39.8 %) · 75.7(+15.4 %) | 잠김 0 · 관찰 전 |
| 전 | BENCH-02 r2(22:57:40Z) | 1 % low 57.8(−41.0 %) | 잠김 0 · 관찰 전 |
| 후 | BENCH-02 r1 · r3 · r5(22:42:22Z · 23:09:25Z · 23:40:15Z) | fps −8.5 % · 1 % low +15.7 % · −24.1 % | 잠김 0 · 관찰 전 |
| 전 · 후 | BENCH-04 r3 · r4(23:10 ~ 23:19Z) | 1 % low +15.8 · +17.9 · −22.3 %, fps +9.1 % | 잠김 0 · 관찰 전 |
| 전 · 후 | BENCH-08 냉 r5 전(00:45:39Z) · r1 후(00:33:43Z) | engine_ms_at_menu 2006(+12.1 %) · 1957(+8.4 %) | 잠김 0 · **벤치 맨 앞 · PRI 97** |

- **RSS 편차 초과(BENCH-01 열림)는 두 쪽 모두 그 쪽 세션의 첫 실행(r1)**이다 — 사용자 폴더(세션 공용 `home`)가 처음 쓰일 때 생기는 몫으로 보인다(추정 — 확인 안 함). App Nap과 관계없는 체계적 꼴. r1을 빼면 RSS 편차 = 전 0.4 % · 후 0.8 %.
- **1 % low는 느린 틀 몇 개로 움직이는 지표**(여유 측정 30 s = 3,487 ~ 11,967틀의 가장 느린 1 %)라 실행마다 ±20 ~ 40 % 흔들렸다. fps_avg · p50은 모두 편차 안(최대 9.1 %).
- **App Nap 흔적 없음(관찰한 구간)**: 00:04:46Z부터 10 s마다 관찰(맨 앞 앱 · 벤치 PRI — scratch `nap_observer.sh`, 관찰만): 벤치가 떠 있던 83표본 중 **맨 앞 = 벤치 81**,
  나머지 2 = 프로세스가 막 뜬 순간(창이 앞으로 오기 전). PRI는 늘 97(앞 앱 높임 그대로). 그 전(22:34 ~ 00:04Z — 여유 묶음 전부 · P6 r1)은 관찰하지 않았다 — 맨 앞이었는지 모른다.
  다만 튀는 값이 두 쪽에 고르게 흩어지고(전 6 · 후 7) fps_avg 벗어남이 모두 ±10 % 안이라, 2.9 → 7.6 s 같은 큰 흔들림(App Nap 꼴)은 보이지 않는다.

### 2.3 BUG-0089 재검증(D-130 · 결함 "재검증" 칸 — M4 참고)

- **설정 열기**: 119 ms → 61.5 ms — 100 ms 아래(M4). 고침 효과 있음.
- **보코 상태 — 월드맵 위**: 열 때마다 100 ms 넘는 틀 1개가 **그대로**다(전 20/20 · 후 30/30, 최대 159.8 ~ 214.2 ms). 고치기 전에는 연 뒤 둘째 틀, 고친 뒤에는 넷째 틀(3D 미리보기를 만든 다음 틀 — 3D 첫 그리기)에 있다.
  O2 메모 6절이 예상한 꼴("연 틀에서 다음 틀로 옮길 뿐 — 월드맵 위 둘째 틀이 여전히 100 ms를 넘을 수 있다"). 허브 위는 100 넘음 0(전 · 후). → **Q-M-2**(Q-O2-2 리그 미리 데우기 결정의 근거 — M4 참고).

## 3. App Nap(Queen 알림 — A/B를 끊지 않고 마친 뒤 처리)

- **A/B 72번 = App Nap 기본(켜짐)** 조건이다(알림 전에 시작 · 끊지 않음). 같은 조건끼리만 비교한다 — A/B 전후 비교는 둘 다 켜짐이라 그대로 쓴다.
- ② 번들 id(읽기만): 벤치 빌드 `BoKo_bench`는 **.app이 아닌 맨 실행 파일**(Mach-O universal x86_64 · arm64)이다 — `codesign -dv` = `Info.plist=not bound` ·
  `Identifier=godot.macos.template_release.arm64`(Godot 공식 템플릿의 서명 이름 — 게임 이름 아님). 실행 중 `lsappinfo info` = `bundleID=[ NULL ]` · `ApplicationType=Foreground`.
  `export_presets.cfg`의 `bench_macos` · 제품 `macos` 프리셋 모두 `application/bundle_identifier`가 없다(옵션 칸 비어 있음) → **제품 번들 id와 같지 않다**(벤치는 번들 id 자체가 없다).
- ③ 그래서 번들 id 대신 **번들 없는 앱의 기본값 도메인 = 실행 파일 이름 `BoKo_bench`**(CFPreferences 규칙 — 추정, 효과를 직접 확인할 도구가 없다)에 걸었다:
  `defaults write BoKo_bench NSAppSleepDisabled -bool YES`(**00:51:50Z** · 읽어 보니 1). 그 전에는 `BoKo_bench` · BoKo · Godot 도메인이 없었다. 제품 BoKo 설정은 건드리지 않음.
  뒤 계획(`p7` · `soak` · `stages`)이 끝나면 `defaults delete BoKo_bench NSAppSleepDisabled`로 되돌린다(아래 끝 시각).
- 관찰(효과 대신): 계획마다 10 s 간격 관찰 기록(맨 앞 앱이 벤치인지 · 벤치 PRI · 잠김 — scratch `nap_observer.sh`, 측정에 손대지 않음)을 남긴다. 요약은 각 계획 절.
- ④ 보고서 측정 조건 칸: A/B = "App Nap 켜짐(기본)", p7 · soak · stages = "App Nap 끔(`BoKo_bench` 도메인 `NSAppSleepDisabled` — 번들 없는 실행 파일, 효과 직접 확인 못 함)".

## 4. `p7` 맥 리허설 (할 일 2 — 실측 M4, 기준 기기 아님)

- 명령(그대로): `caffeinate -dimsu build/bench_builds/macos_437af16/run_matrix.sh --exe build/bench_builds/macos_437af16/BoKo_bench --plan p7 --device-id M4-DEV --device-class ref_dev --out build/perf/2026-12-20_M4-DEV_P7_p7_437af16`
- 시각: 00:52:11Z ~ 04:18:41Z = **3 h 26 min 30 s** — PERFORMANCE_PLAN 2.4 추정 "3~4 h"(P7-K) 안. 화면 잠김 0 · 다른 Godot 기다림 0.
- 끝 줄(그대로): `RD_RESULT: plan=p7 name=2026-12-20_M4-DEV_P7_p7_437af16 runs=140 completed=140 failed=0 skipped=0 timeout=0 missing=0 load_failed=6 driver=opengl3 gpu_timer=no rss=ok footprint=ok drawn=ok errors=0 home=isolated userdir=BoKo_bench card=ok zip=- check=ok`
- 부하 통제 실패 6/140(연달아 최대 2 — 3번 연달아 없음). 크래시 0.
- **조건 — App Nap 끔**(3절) · 관찰 00:52:11Z ~ 04:19:22Z: 벤치가 떠 있던 484표본 중 맨 앞 = 벤치 476, 나머지 8 = 프로세스가 막 뜬 순간(다음 표본에서 맨 앞). 잠김 0.
- **조건 어긋남 — nice 5**: `p7`(과 지금 도는 `soak`)은 내 셸(zsh)의 `nohup … &`로 띄워 **zsh 기본 `BG_NICE` 때문에 벤치 프로세스가 nice 5**로 돌았다(관찰 기록 `nice=5` — A/B는 도구의 배경 실행으로 띄워 nice 0).
  PRI는 대부분 97(앞 앱 높임)이고 37 · 58은 프로세스가 막 뜬 순간 5표본. 같은 빌드 `437af16`의 여유 값을 A/B 후 쪽(nice 0 · App Nap 켜짐)과 대 보면:
  BENCH-01 열림 p50 4.86 vs 4.80 ms · 닫힘 4.01 vs 3.99 · BENCH-02 4.45 vs 4.32 · BENCH-04 2.13 vs 2.16 — **±3 % 안**. 다음 계획(stages)은 `setopt NO_BG_NICE`로 nice 0. → Q-M-3.
- 판정(scratch에서 돌리고 보관본에 복사 — 명령 그대로): `python3 -I tools/performance/judge_perf.py pt01|pt03|pt04|pt06 build/perf/2026-12-20_M4-DEV_P7_p7_437af16 --out <폴더>` ·
  `python3 -I tools/development/summarize_bench.py build/perf/2026-12-20_M4-DEV_P7_p7_437af16 <폴더>`
  - `PT01_RESULT: REFERENCE_ONLY exact=unknown budget=ok reps=ok device=ref_dev transitions=100` · `TRANSITION_BUDGETS: ok rows=31 over=0`
  - `PT03_RESULT: REFERENCE_ONLY device=ref_dev scenes=13 over_design=1 id=M4-DEV`(설계 상한 600 MiB 넘음 1 = BENCH-01 카드 열림 전체 화면 2560x1440 footprint 608.2 MiB — 경고)
  - `PT04_RESULT: REFERENCE_ONLY device=ref_dev scenes=6 reps=short id=M4-DEV`(reps=short · card_missing=closed = ⑧ 1280x720 작은 창 행 — 아래 J-2)
  - `PT06_RESULT: COMPLETE device=ref_dev scenes=4 over=0 id=M4-DEV`
  - PT-AB(summarize — BENCH-09 여유 Δ p50 = (A − B)/B): low 열림 −6.0 % · 닫힘 −4.0 % · medium 열림 +7.4 % · 닫힘 +3.0 % — **모두 재검토 문턱 +10 % 아래**. 다만 A · B 모두 여유 fps 편차 18 ~ 32 %(§3.2 15 % 넘음).

### 4.1 판정 도구에서 본 것(결함 후보 — 고치지 않음, Queen 배정 몫)

- **J-1 PT-01 `exact=unknown`이 `p7` 세션 전체를 넣으면 늘 나온다**: `judge_perf.py pt01`은 BENCH-05가 아닌 결과도 읽는다 — BENCH-02 실제 허브 실행 20번(실사용 · 여유 · 스윕 · medium · 작은 창)의
  `marks` 짝 `world_enter_request → hub_interactive`를 `robo_factory first` 진입으로 세고(그래서 그 행 실행 25 · 최대 1147 ms), 정확 검사 칸이 없어 `exact_unknown_transitions=20`.
  BENCH-05 실행 폴더만 넣으면(`… pt01 build/perf/…_p7_437af16/runs/*/*BENCH-05transition*`) `PT01_RESULT: REFERENCE_ONLY exact=ok budget=ok reps=ok … transitions=80`.
  기준 기기 세션도 같은 꼴이 된다(같은 계획). 제안: pt01이 `bench == BENCH-05`(또는 `transitions[]`가 있는 결과)만 읽기 — 재현 = 위 두 명령.
- **J-2 PT-04 `reps=short` · `card_missing=closed`가 `p7` 세션에 늘 붙는다**: ⑧ 작은 창(1280x720 · r ≤ 3 · 카드 열림만 — "§9 P 열 참고")의 BENCH-01 · 02 실사용 행을 판정 행으로 세어
  반복 3/5 · 카드 닫힘 빠짐으로 표시한다. 기기 판정 값(REFERENCE_ONLY)은 바뀌지 않았지만, 기준 기기(class low)에서 이 표시가 MET/NOT_MET에 어떻게 들어가는지는 확인하지 않았다. 제안: 판정 행 = 기본 창(fs)만, ⑧ = 참고 행.
- **J-3 PT-06 스윕 1.0 점에 medium 여유 실행이 섞인다**: 스윕 표 `실행 수 {"1.0": 6, …}` = low `s1.0` 3번 + ③ medium 여유 3번(medium 기본 배율 1.0). 그래서 BENCH-01 p50 1.0 = 5.194(섞인 6개 중앙값),
  low만이면 4.725 · BENCH-02 4.48 → low만 3.776. 병목 칸 "혼합(경계 사이)"는 같지만 감소율이 달라진다(BENCH-01 low만: 1.0 4.725 → 0.75 4.857 → 0.5 4.730 = 감소 −2.8 % · 0 %,
  BENCH-02 low만: 3.776 → 4.453 → 4.137 = 배율을 낮춰도 빨라지지 않음). summarize_bench.py 스윕은 low만이라 맞다(1.0 = 3.776). PT-04 여유 행도 배율을 가르지 않는다(BENCH-01 low 여유 9번 = 세 배율 — 편차 48.9 %, 판정 칸 "-"라 판정엔 안 듦). 제안: pt04 · pt06 행 열쇠에 배율 · 품질.

## 5. PT-05 soak 2 h (할 일 3 — macOS 몫은 M4로 판정, D-128)

- 명령(그대로): `caffeinate -dimsu build/bench_builds/macos_437af16/run_matrix.sh --exe build/bench_builds/macos_437af16/BoKo_bench --plan soak --device-id M4-DEV --device-class ref_dev --out build/perf/2026-12-20_M4-DEV_P7_soak_437af16`
  → `python3 -I tools/performance/judge_perf.py pt05 build/perf/2026-12-20_M4-DEV_P7_soak_437af16 --out <폴더>`
- 시각: 04:19:26Z ~ 06:20:50Z(실행 7,217.5 s + 시작 · 끝). 조건: App Nap 끔 · **nice 5**(4절 — 메모리 판정에는 상관없다고 봄) · 관찰 720표본 모두 맨 앞 = 벤치 · PRI 97 · 잠김 0 · MC-2 맞음.
- 끝 줄(그대로): `RD_RESULT: plan=soak name=2026-12-20_M4-DEV_P7_soak_437af16 runs=1 completed=1 failed=0 skipped=0 timeout=0 missing=0 load_failed=0 driver=opengl3 gpu_timer=no rss=ok footprint=ok drawn=ok errors=0 home=isolated userdir=BoKo_bench card=none zip=- check=ok`
- 판정: `PT05_RESULT: MET device=ref_dev laps=186 leak=ok stability=ok id=M4-DEV`. 대본: 186바퀴(바퀴 중앙값 38.3 s) · Run/Stop/Reset 9,300 · 언어 전환 372 · 일시정지 메뉴 186 · 실패 0 · `stopped=done`.
  `rss.csv` `footprint_kib` 6,601행 모두 채움(빈 칸 0 — 표본 간격 ≈ 1.1 s).
- 누수 L-1 orphan 0 · L-2 node 127 = 기준 127 · L-3 연결 9 = 9 · **L-4 RSS −121.97 MiB/h · footprint +8.95 MiB/h(한도 10)** · object −0.022 %/h · **L-5 RSS −205.3 MiB · footprint −4.3 MiB(한도 +32)** · L-6 자원 0.
  정적 메모리 L-4 · L-5 칸 = `UNDECIDABLE static_unavailable`(릴리스 템플릿 — D-135 ①). 안정성: 크래시 0 · 외부 타임아웃 0 · ERROR 0.
- **BUG-0094 고침 판정(M4 릴리스 벤치 빌드 — 재검증 칸 "M4 PT-05 2 h")**: footprint 기준(3바퀴) 600.3 → 끝(186바퀴) 596.0 MiB, 3바퀴 이후 최소 568.4 · 최대 601.5.
  고치기 전 +12 ~ 14 MB/바퀴(≈ 39 s 바퀴 — 2 h면 +2 GB 꼴)였던 것이 **평탄** → macOS 몫 고침 확인(Windows 몫은 RD-LOW 2차 세션).
- 눈여겨볼 것: footprint L-4 +8.95 MiB/h는 한도의 90 %다. 다만 꾸준히 는 것이 아니라 **앞쪽 출렁임** 몫 — 9 ~ 33바퀴에 568 ~ 585로 내려갔다가 90바퀴쯤 595 안팎으로 돌아온 뒤 평탄
  (93 ~ 186바퀴만 맞추면 footprint +0.52 · RSS +0.76 MiB/h). RSS는 482 → 275 MiB로 떨어진다(macOS 압축 몫 — BUG-0094 기록과 같은 꼴, RSS만으로는 누수를 못 본다). → Q-M-4.
- PERFORMANCE_PLAN PT-05 "바퀴당 3~5분 추정 → 24~40바퀴"와 달리 M4 바퀴는 38 s(186바퀴). 문서 숫자 고침은 내 몫 아님 — 메모만.

## 6. PT-02 스테이지 패스 (할 일 4 — M4 1회, D-139)

- 명령(그대로): `caffeinate -dimsu build/bench_builds/macos_437af16/run_matrix.sh --exe build/bench_builds/macos_437af16/BoKo_bench --plan soak --soak-pass stages --device-id M4-DEV --device-class ref_dev --out build/perf/2026-12-20_M4-DEV_P7_soak_437af16-2`
  (결과 이름 = 런처 규칙 "같은 날 같은 계획이면 끝에 -2") → `python3 -I tools/performance/judge_perf.py pt02 build/perf/2026-12-20_M4-DEV_P7_soak_437af16-2 --out <폴더>`
- 시각 06:21:17Z ~ 06:29:01Z — 44스테이지 한 바퀴가 7.5 min(외부 시간 제한 4,200 s의 11 %). 조건: App Nap 끔 · **nice 0**(`setopt NO_BG_NICE` — 관찰 `nice=0` 42표본) · 맨 앞 42/42 · 잠김 0.
- 끝 줄: `RD_RESULT: plan=soak name=2026-12-20_M4-DEV_P7_soak_437af16-2 runs=1 completed=1 failed=0 skipped=0 timeout=0 missing=0 load_failed=0 driver=opengl3 gpu_timer=no rss=ok footprint=ok drawn=ok errors=0 home=isolated userdir=BoKo_bench card=none zip=- check=ok`
- 판정: `PT02_RESULT: MET device=ref_dev worlds=4 increased=0 decreased=1 id=M4-DEV` · **`PT02_OVERALL: MET devices=ref_dev`**. 허브 재진입 44 · orphan 0 · 늘어남 0.
- **줄어듦**: adventure_island 허브만 s03 · s04 뒤 574 → 573, s05 ~ s12 뒤 569(−5). 다른 세 월드 그대로 · 연결 12 · orphan 0 그대로. 검사점은 수만 적어 **어떤 노드인지 모른다**(임무 m01 = s01 ~ s02 · m02 = s03 ~ s05 경계 근처 — 추정).
  확인하려면 검사점에 허브 자식 이름 목록을 남기는 벤치 계측이 필요하다(테스트 · 벤치 코드는 내 몫 아님) → Q-M-5.
- 메모리(참고): 지도 RSS 406.7 → 506.9 MiB · 자원 333 → 375 · footprint 최대 633.6 MiB(설계 상한 600 넘음 — 경고). 처음 들어가는 스테이지 44개의 첫 적재 몫이 섞여 있다.

## 7. 그 밖

- **(선택) 에디터 프로파일러 — 하지 않음**: 원격 디버거 프로파일러는 에디터 창 조작(프로파일러 켜기 · 상위 함수 읽기)이 필요하고, 계획 넷이 끝난 뒤 시간은 기록 · 보관에 썼다. 보고서 2절의 "드라이버 · 표시 몫" 추정은 확인되지 않은 채다.
- **App Nap 되돌림**: 06:29:22Z `defaults delete BoKo_bench NSAppSleepDisabled` — 키 지움(읽으면 `{}`). 도메인 자체 지우기(`defaults delete BoKo_bench`)는 "Domain not found"라 값 없는 파일 `~/Library/Preferences/BoKo_bench.plist`가 남았다(설정 값 없음 — 지우려면 사람이).
- **summarize_bench.py(J-4)**: `p7` 세션 표 "냉시작 / 온시작"이 "미측정 — 이 세션에 냉/온 실행 없음"으로 나온다. `p7` ⑥은 BENCH-08 `boot_real` 냉 5 · 온 5를 돌렸다(이 표는 옛 BENCH-02 냉/온만 본다). 보고서 1절 초기 로딩 값은 결과 JSON `content_stats.engine_ms_at_menu`에서 직접 읽었다(냉 1762 (1724–1780) · 온 1744 (1675–2033) ms). `tools/development/` — 내 몫 아님.
- **새 결함 후보(번호는 Queen — 다음 BUG-0097)**:
  - **C-M-1 메인 → 월드맵 첫 틀이 100 ms 안팎**(§5.8 덮개 밖 `frame_ms > 100` 0회): P6 `ui` 9실행(A/B 전 3 · 후 3 · `p7` 3) 98.7 ~ 116.3 ms, 6/9가 100 넘음(전 빌드 100.2 ~ 112.8 · 후 100.8 ~ 116.3 · `p7` 98.7 ~ 101.4).
    P6-M(2026-12-18) 96 ~ 99 ms "한도 바로 아래"였던 것. 덮개가 걷힌 뒤 지도 장면 첫 그리기(추정). 이번 화면은 2560x1440 주 모니터(창은 1280x720 같음). 심각도 하(추정 — 한 번의 멈칫).
  - (BUG-0089 재열기 후보 — 결함 파일은 내 몫 아님) 보코 상태 월드맵 위 열기 100 ms 넘는 틀 30/30 · 30/30 그대로(2.3절) — 결함 "재검증" 칸이 정한 Q-O2-2 결정으로 넘김(Q-M-2).
- **보관(§7.3)**: `python3 -I tools/performance/p7m_archive.py build/perf/<결과 이름> docs/release/perf/data/2026-12-20_M4-DEV_P7/<결과 이름> --repo .` × 4(A/B 파일 723 · 줄임 40 / `p7` 1,404 · 72 / soak 15 · 0 / stages 15 · 0 — 절대 경로 바꿈 0: 결과 · `device.json` · `stdout.log`에 사용자 경로가 없었다)
  + 판정 출력 · A/B 표 · summarize `tables.md` · `summary.json`(`runs_reduced.json` 3.7 MB는 뺌 — 다시 만들 수 있음) + `pt03_p7_soak/`. 합 16,566,142 바이트 · 2,181파일(30 MB 아래) · 파일 목록 SHA-256 `8440d13a52d720a0de4d7643f41edca6078bfd297ee766e30499e605ef3a2f75`.
  `ab.log` · `matrix.log`는 보관본에 없다(실행마다 줄은 세션 `summary.txt`에 같음). 원본 = `build/perf/`(git 밖 — 지우지 않음).

## 8. Queen 결정 요청

- **Q-M-1 화면 조건**: 측정 동안 주 모니터가 2560x1440@144(+ 둘째 1920x1080@60)였다 — 지시 "1920x1080 주 모니터 하나"와 다르다. 모든 계획이 같은 화면이라 A/B 상대 비교 · PT-05 · PT-02 판정에는 영향이 없다고 보나,
  `p7` 리허설의 장면 값(전체 화면 2560x1440 — 설계 상한 넘음 3곳 포함)을 1920x1080으로 다시 잴지 결정 바란다.
- **Q-M-2 보코 상태 월드맵 위 100 ms 넘는 틀(BUG-0089 보코 상태 몫)**: 고친 뒤에도 30/30(160 ~ 214 ms — 3D 첫 그리기 틀). 결함 재검증 칸의 조건("월드맵 위 둘째 틀이 100 ms를 넘으면 리그 미리 데우기 결정 Q-O2-2")에 M4에서 걸렸다 — 기준 기기 값 전에 단계 3 결정을 할지.
- **Q-M-3 nice 5 · App Nap 끔 조건의 `p7`**: `p7`(과 soak)이 nice 5로 돌았다(zsh `BG_NICE`). 여유 값이 A/B 후 쪽과 ±3 % 안이라 다시 돌리지 않았다 — 다시 잴 필요가 있으면 지시 바란다(3.5 h).
- **Q-M-4 PT-05 footprint L-4 여유**: +8.95 MiB/h(한도 10의 90 %)가 앞쪽 출렁임 몫(뒤 절반 +0.52). 기준 기기 · 다른 M4 실행에서 같은 출렁임이 한도를 넘을 수 있다 — 기울기 구간(예: 워밍업 바퀴 늘림)을 정본에서 다룰지.
- **Q-M-5 PT-02 줄어듦 확인 방법**: adventure_island 허브 −1 · −5가 무엇인지 보려면 검사점에 노드 목록(이름 · 종류)을 남기는 계측이 필요하다(벤치 코드 몫 배정).
- **Q-M-6 판정 도구 결함 후보 J-1 ~ J-4**(4.1 · 7절): PT-01 `exact=unknown`(BENCH-02 marks를 진입으로 셈) · PT-04 `reps=short`(⑧ 작은 창 행) · PT-06 스윕 1.0 점에 medium 섞임 · summarize 냉/온 표가 BENCH-08을 안 봄 — 기준 기기 세션 전에 고칠지 배정 바란다(J-1 · J-2는 RD-LOW `p7`에서도 같은 표시가 난다).

## 9. E 게이트 · R1 · R2

- `python3 -I tools/ci/check_required_tests.py --evidence --phase 7 --repo .` → **PERF-REPORT · PERF-DATA · PT03 · PT04 · PT05 · PT06 = PRESENT**(`REQUIRED_EVIDENCE RESULT: INCOMPLETE phase=7 items=9 present=6 incomplete=0 not_run=3` — 나머지 SCN06-3RUN · GATE-RUN · PHASE-REPORT는 내 몫 아님).
  **PT02는 `EVIDENCE_SPEC[7]`에 항목이 없다**(코드에 `PT02` 없음 — D-139 "게이트 값 `PT02_OVERALL`"을 읽는 줄이 아직 없음). `pt02.json`은 `data/2026-12-20_M4-DEV_P7/2026-12-20_M4-DEV_P7_soak_437af16-2/`에 있다.
- 개인정보 점검(커밋 전): 더한 파일 전부(보관본 JSON · CSV 포함)에서 사용자 홈 · 외부 볼륨 · 임시 폴더 절대 경로 꼴 · 사용자 이름 0건. `p7m_archive.py`의 경로 지우기 정규식은 그 글자 그대로를 쓰지 않게 이어 붙인 꼴로 바꿨다(보관 뒤 — 동작 같음, 시험 문자열로 확인).
  기기 모델명 · 컴퓨터 이름 0건(§4.3).
