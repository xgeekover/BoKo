# 성능 측정 기록 — M4-DEV · P3 퍼즐 3D 배치 A/B(PT-AB) · BENCH-01 실제 퍼즐 · 2026-12-07

> **양식** = `MEASUREMENT_FORM.md`(PERFORMANCE_PLAN §10.2 + 채우는 규칙 8개) + PT-AB A/B 표(§8). 작성 P3-M(`PHASE3_NOTES_M.md` §5). 표·품질 문장은
> `tools/development/summarize_bench.py` 출력 그대로(손으로 옮긴 숫자 없음 — 스크래치 생성기가 summary.json·tables.md에서 채움).
> **이 기록의 판정은 "판정 불가"다**: 기준 저사양 기기(RD-LOW, Windows) 측정이 없다 — M4 값은 모두 "(실측 M4, 기준 기기 아님)" 참고다(PERFORMANCE_PLAN §3.3·§8 PT-AB 기기 칸).
> PT-AB는 P3 보고 필수 **보고형** 항목(TEST_PLAN §6.4 — BENCH-09 A/B 표 + Δ 4값 판정 + 판정 불가면 해소 계획): 아래 "PT-AB 판정"이 그 행이다.
> **방식 B는 비교용 Mock**이다(전체 화면 3D + 카메라 투영 오프셋 — `tests/performance/bench/bench_puzzle.gd` `_make_layout_b`, 제품에 들어가지 않음, 원문 §16-5·6).
> **화면 잠김**: 측정 내내 `CGSSessionScreenIsLocked = Yes`였지만 **모든 실행에서 창이 실제로 그렸다**(결과 `frames_drawn` = 측정 프레임 — 요약 도구 "창 그리기 부족" 0).

| 항목 | 값 |
|---|---|
| 기기 | **M4 개발 머신**(device_id `M4-DEV`, class `ref_dev` — 기준 기기 아님) · Apple M4(10스레드 — 결과 `device.threads`) · RAM 16384 MiB · GPU Apple M4(드라이버 칸 빈 값) · 엔진 API 줄 `OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4` · rendering_driver `opengl3` · 화면 1920x1080@60, OS 배율 100 % · macOS 27.2.0 |
| 빌드 | Core 0.1.0 · 커밋 `faeb934`(git_dirty **false**) · **결과 `build.source` = build_info.json** · PCK SHA-256 `bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf` · Godot 4.7.2.stable.official.ed1daf0bf · 빌드 종류 **bench** · 프리셋 `bench_macos`(공식 4.7.2 macOS 릴리스 템플릿 + `--export-pack bench_macos` + 실행 파일 옆 `override.cfg`, `tools/development/build_windows_bench.sh --step macos-local`) · 템플릿 tpz SHA-512 공식 대조 일치(SHA-256 `f298490b…248011`) · **이 PCK = 같은 커밋 Windows 측정 zip `BoKo_bench_windows_faeb934.zip`의 PCK와 같은 해시** |
| 조건 | MC-1 다른 Godot·BoKo 실행 파일 0: 실행 50개 중 통과 50 · 실패 0 · 건너뜀 0 · 셈 방법 executable_name<br>MC-2 부하(macOS = 측정 전 10 s 시스템 CPU ≤ 15 %, Q-M1): 실행 50개 중 통과 50 · **부하 통제 실패 0** · 기다린 실행 50 · 값 최소 4 · 중앙값 6 · 최대 15 %<br>바깥 부하(이 작업과 무관한 다른 세션·가상 머신·브라우저 자동화)가 측정 사이사이 있었다 — 실행 앞 조건은 런처가 실행마다 기다려 맞췄다(`--mc-wait 60` — P2-M N-M-01과 같은 한도, `conditions.json mc_wait_limit_s`). 화면 잠김 Yes(그림 확인 — 위). 전원 AC. 측정자 P3-M. 실행 사이 10 s·설정 번갈아(MC-4) |
| 명령 | `tests/performance/launcher/run_matrix.sh --exe build/macos_bench_local/BoKo_bench --device-id M4-DEV --device-class ref_dev --plan p3 --windows 1920x1080 --ab-measurements headroom --reps-headroom 0 --mc-wait 60 --out build/perf/<UTC>_M4-DEV_P3M`(경로는 절대 경로로 넘김) · 이 세션의 계획(plan.json): `{"plan": "p3", "reps": {"real_use": 5, "headroom": 0, "pt_ab": 5}, "ab_modes": ["run", "edit"], "ab_measurements": ["headroom"], "windows": ["1920x1080"], "qualities": ["low", "medium"], "runs_planned": 50}` · 요약 `python3 -I tools/development/summarize_bench.py <세션> docs/release/perf/data/2026-12-07_M4-DEV_P3` |
| 원자료 | `docs/release/perf/data/2026-12-07_M4-DEV_P3/` — `conditions_session.txt`(229 B, SHA-256 `d4db1a4b7fa9b280…`) · `matrix.log`(11,889 B, SHA-256 `b83ab1e0e1828f41…`) · `plan.json`(695 B, SHA-256 `fa8943a0ecc9823d…`) · `runs_reduced.json`(2,220,472 B, SHA-256 `72fcc68d27c3dff5…`) · `summary.json`(310,757 B, SHA-256 `c7efc1db1f4de95d…`) · `tables.md`(18,796 B, SHA-256 `052304d6852b06b3…`) · 하위 `qg2/`(Q-G2 headless — BENCH-07 1,000회 · 층별 분해 · 시제품 · 실제 퍼즐 프레임 비용) · 실행별 원본 결과(`<run_id>.json`·`rss/cpu/gpu_util.csv`·`conditions.json`·`stdout.log`)는 `build/perf/`(git 제외) — 원본마다 SHA-256은 `summary.json runs[].sha256` · 판정 출력 `verdict_perf.json` = 없음(judge_perf.py 미구현 — P2-C N-C12) |
| 장면 내용 | **BENCH-01 퍼즐(실제)** = `scene:res://tests/performance/bench/bench_puzzle.tscn`(결과 `settings.content`) — 제품 셸(main.tscn + App.boot, 프로필 bench, 저장 루트 `user://bench/puzzle/`) + 견본 모듈 `perf_worst`(16×16 · 높이 0~9 · 엔티티 128, 메커닉 18종 — 컨베이어 연쇄·구름 포함) + 퍼즐 화면(CodingEditorScreen·BlockEditor·BoardFrame SubViewport·PuzzleStage·절차 보코 리그) + **300노드** 무한 반복 프로그램 **3배속**(명령 한도 300에서 끝나면 다시 실행 — `content_stats.reruns`). **BENCH-09** = 같은 장면, 방식 A(제품 SubViewport) / **방식 B(비교용 Mock)**, 구간 "실행 중"(위 프로그램) / "편집만"(실행 없이 — SV-2). 들어가는 길·계측 지점이 제품과 다른 곳 = `bench_puzzle.gd` 머리 주석 ①~④(P3-M N-M-01·02) |
| 기준 기기 측정 여부 | **없음 — M4만**(기준 저사양 Windows PC 측정은 사용자 일정 D-054 — 새 zip `BoKo_bench_windows_faeb934.zip` 준비, `WINDOWS_BENCH_HOWTO.md`) |
| 실행 결과 | 도구 "결과" 줄: `{"COMPLETED": 50}` · stdout·stderr ERROR 줄 합: 0 · 창 그림 확인(frames_drawn ≥ 90 %): 50 / 50 실행 |
| 측정 조건 위반 | 반복 수 미달 없음(도구) · 편차 초과 없음(도구) · 편차 판단 불가 0개 · MC-1 실패 0 · MC-2 부하 통제 실패 0 / 50 실행 · 판정 무효 설정 없음(도구) (규칙 2·3 — 이름 목록은 아래 "측정 품질 점검") |
| 설정 축소(계약 반복 수는 그대로) | PT-AB 절차(§8)의 창 1920×1080 + 1366×768(+ 4K·UI 배율 1.5)·품질 low·medium·실사용 + 여유 중 **1920×1080 창(실제 1920×940)·여유 측정만** — 1366×768 **미측정**(시간 — 기준 기기 화면에 따라 그 기기에서), **3840×2160·UI 배율 1.5 행 미측정**(이 Mac 화면이 1920×1080 — 화면보다 큰 창은 줄어든다, AP-5는 4K 화면 기기에서), **실사용 A/B 미측정**(이 Mac의 실사용 vsync 상한 — PERFORMANCE_PLAN §3.2 실측 주의 — 때문에 장면 비용이 아니다). BENCH-01 실제는 실사용 5회(low·medium) |

## PT-AB 판정 (보고형 — TEST_PLAN §6.4 · PERFORMANCE_PLAN §8 · REQ-UI-906 · D-037)

| 항목 | 판정 | 근거 | 해소 계획 |
|---|---|---|---|
| PT-AB 퍼즐 3D 배치 A(SubViewport) vs B(전체 화면 3D) — RD-LOW에서 Δ ≥ +10 %면 ADR-0020 다시 연다 | **판정 불가 — A 유지(기본안), 기준 저사양 기기 측정에서 재판정** | 기준 기기 RD-LOW 측정 없음(§3.3). M4 참고 Δ(여유 측정, 실행 중 low) = +1.4 % — 아래 A/B 표. REQ-UI-906 저사양 조건 = **미확인**(매 Phase 보고서 미해결 목록에 다시) | ① 사용자(D-054)가 기준 저사양 Windows PC에서 `BoKo_bench_windows_faeb934.zip` → `run_bench.cmd`(`-Plan p3`만이라도, 약 50분) → 결과 zip ② `summarize_bench.py` → PT-AB 표 → `docs/release/perf/<날짜>_RD-LOW-01_P3_puzzle_view_ab.md` ③ 시점: Phase 3 게이트 전 가능하면, 늦어도 P7 RD-LOW 측정(§10.1). 기기 화면이 1366×768이면 그 창으로, 4K 화면 기기가 있으면 AP-5 행도 |

### A/B 표 (BENCH-09 — 실측 M4, 기준 기기 아님; Δ = (A p50 − B p50) / B p50, 설정별 5회 실행 중앙값끼리)

| 구간 | 측정 | 창(요청 → 실제) | 품질 | A frame_ms p50 (최소–최대, n) | B(Mock) frame_ms p50 (최소–최대, n) | **Δ p50** | A p95 → B p95 (Δ p95, 같은 방향) | fps_avg A / B | low1_fps A / B | draw call A / B | 비디오 메모리 최대 MiB A / B | cpu_render_ms 중앙값 A / B | SubViewport px(A) · 갱신 프레임 비율(A) | 점검(도구) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 편집만 | headroom | 1920 → 1920x940 | low | 3.25 (3.18–3.30, 5) | 2.99 (2.93–3.04, 5) | **+8.8 %** | 5.13 → 3.59 (+43.1 %, 예) | 293.2 / 326.5 | 156.3 / 202.7 | 733 / 731 | 47.7 / 47.7 | 1.42 / 1.77 | 401,436 px(0.40 MP) · 0.50 | A: — / B: — |
| 편집만 | headroom | 1920 → 1920x940 | medium | 3.20 (3.18–3.27, 5) | 3.01 (2.97–3.02, 5) | **+6.3 %** | 4.59 → 3.56 (+29.0 %, 예) | 303.4 / 323.8 | 171.7 / 197.2 | 943 / 941 | 82.8 / 80.8 | 1.30 / 1.91 | 713,664 px(0.71 MP) · 0.50 | A: — / B: — |
| 실행 중 | headroom | 1920 → 1920x940 | low | 4.25 (4.21–4.28, 5) | 4.19 (4.11–4.24, 5) | **+1.4 %** | 5.98 → 6.29 (-4.9 %, 아니오) | 219.5 / 214.1 | 58.0 / 56.4 | 1128 / 1124 | 48.9 / 48.9 | 2.39 / 2.61 | 401,436 px(0.40 MP) · 1.00 | A: — / B: — |
| 실행 중 | headroom | 1920 → 1920x940 | medium | 4.47 (4.36–4.59, 5) | 4.20 (4.18–4.27, 5) | **+6.6 %** | 6.64 → 6.26 (+6.2 %, 예) | 204.5 / 215.8 | 56.0 / 56.0 | 1331 / 1329 | 81.9 / 81.9 | 2.72 / 2.74 | 713,664 px(0.71 MP) · 1.00 | A: — / B: — |
| 실행 중 · 편집만 | headroom | **1366×768** | low · medium | **미측정** — 시간(이 세션은 1920 창 하나 — N-M-06). 기준 기기 화면이 그 해상도면 그 기기에서 | **미측정** | — | — | — | — | — | — | — | — | — |
| 실행 중 · 편집만 | headroom | **3840×2160 · UI 배율 1.5**(AP-5) | low · medium | **미측정** — 이 Mac 화면이 1920×1080이라 화면보다 큰 창은 줄어든다. 4K 화면 기기에서(SV-1 상한이 실제로 걸리는 행 — 상한을 켠 A와 B 비교) | **미측정** | — | — | — | — | — | — | — | — | — |
| 실행 중 · 편집만 | **real_use**(실사용 A/B) | 1920 | low · medium | **미측정** — 이 Mac의 실사용은 vsync 상한(PERFORMANCE_PLAN §3.2 실측 주의)이라 A/B Δ가 장면 비용이 아니다. A 실사용은 BENCH-01로 5회씩 잼(아래 "프레임·draw call·메모리" 표) | **미측정** | — | — | — | — | — | — | — | — | — |

- **미측정 행(R-β B24 — P3-N이 2026-12-08 더함, PERFORMANCE_PLAN §10.2 "미측정 행을 지우지 않는다")**: 위 표의 마지막 세 행은 §8 PT-AB 절차의 창·측정 중 이번 M4 세션에서 재지 않은 것이다(설정 축소 — 머리 표 "설정 축소" 칸과 같은 이유). 기준 저사양 기기 측정(해소 계획 ①②)에서 채운다.
- **편집만 p95 Δ(R-β B24 — 판정 아님, P3-N이 2026-12-08 원자료에서 계산해 더한 줄)**: 편집만 구간은 p50 Δ(+8.8 % · +6.3 %)보다 **p95 Δ가 크다(low +43.1 % · medium +29.0 %, 같은 방향)**. 원자료 `runs_reduced.json`의 실행별 `frame_ms`를 짝·홀 프레임으로 나눠 보면 A(제품)는 두 무리의 중앙값이 실행마다 0.14~0.54 ms 갈리고(SV-2 "두 프레임에 한 번 그림" — 갱신 프레임 비율 0.50과 같은 꼴), B(Mock)는 ≤ 0.06 ms다. 다만 A의 빠른 쪽 프레임만 봐도 p95 3.69~4.76 ms로 B p95(3.49~3.73 ms)보다 길어 **그 갈림만으로는 다 설명되지 않는다 — 원인 미확인**. 판정 값은 p50 Δ(§8)이고 p95는 "같은 방향" 보고다 — RD-LOW 재판정 때 편집만 p95도 함께 본다(아이가 편집만 하는 동안 끊김으로 느끼는지). 계산 명령: `python3 -I` 짧은 스크립트로 `runs_reduced.json`의 편집만·여유 측정 실행 20개 `frame_ms` 배열을 짝·홀 인덱스로 나눠 중앙값·p95(가까운 순위) — 숫자는 `PHASE3_NOTES_N.md`에 실행별로 남김.
- **읽는 법(참고 — 판정 아님)**: 이 Mac(M4 — GPU가 빠르다)에서는 3D 픽셀 수(A 1920 창 low ≈ 0.40 MP vs B 전체 화면 × 3D 배율 0.75² ≈ 1.0 MP)가 프레임 시간을 거의 정하지 않는다 —
  A가 더하는 것(렌더 타깃 1개 + 그 텍스처를 화면에 그리기 + 뷰포트 한 번 더)의 고정 비용이 보인다. 저사양 내장 GPU는 채움률이 먼저 막힌다고 보아(ADR-0020 계산) A가 유리할 것으로
  예측했고 이것이 PT-AB가 RD-LOW에서 재야 하는 이유다 — **M4의 Δ로 D-037을 바꾸지 않는다**(판정 불가). 편집만 구간에서 A는 SV-2 "두 프레임에 한 번"인데, 여유 측정(상한 없음)에서는
  프레임이 수백 FPS라 30 Hz가 아니라 "프레임 두 개에 한 번"이다(갱신 프레임 비율 0.5) — 실사용(60 FPS 상한)에서만 30 Hz가 된다.
- **draw call**: 전체 값(`RENDER_TOTAL_DRAW_CALLS_IN_FRAME`)은 A·B 모두 SC-PUZZLE 예산(low ≤ 250 · medium ≤ 400)의 몇 배다 — 그런데 이 값에는 **2D UI(편집기 300블록 등)가 들어 있다**: 뷰포트·종류별로 나누면 3D 몫은 low 약 220(예산 안)·medium 약 430(조금 넘음) — 아래 "예산 대조"(U-PP-05 답). A·B의 차이는 2~4개(같은 장면 — B는 SubViewport 3D를 끄고 루트가 같은 월드를 그린다).
- **조명·그림자·안개(own_world_3d — ADR-0020 위험 항목)**: 같은 장면을 A·B로 찍은 그림 `docs/phase-reports/evidence/P3/m_ab_A_medium.jpg`·`m_ab_B_medium.jpg`(medium — 그림자 켬)에서 보드 색·그림자·하늘이 같게 보인다(사람 눈 비교 — P3-C 첫날 스파이크와 같음). B의 보드 자리·크기 = A(보코 투영 오차 0.1 px — `content_stats.b_projection_check`).

## 원문 §10 목표 대비 (REQ-PROC-174 형식)

| 원문 항목 | 목표 | 판정 지표 | 측정값(중앙값, 최소–최대, n) — (실측 M4, 기준 기기 아님) | 판정 | 근거 |
|---|---|---|---|---|---|
| 일반 PC | 60 FPS | fps_avg / low1_fps — BENCH-01 · BENCH-02 · BENCH-03 · BENCH-04 각각 | **BENCH-01 퍼즐(실제)** 실사용(vsync 켬) 1920 low 29.5 (27.1–30.1, 5) / low1 16.1 · medium 29.6 (29.5–30.1, 5) / low1 16.4 — 이 Mac 실사용은 vsync 상한(§3.2 실측 주의) 아래라 장면 비용은 여유 측정(BENCH-09 A 실행 중) 행에서 본다 · BENCH-02 허브 — 이 기록 범위 밖(`P2_M4_2026-12-05.md`) · BENCH-03 월드맵 **미측정** — P5 · BENCH-04 메뉴 **미측정** — 메뉴 벤치 장면 없음 | 판정 불가(기준 기기 없음 · M4 vsync 상한) | 아래 표 · `summary.json` |
| 저사양 PC | 30 FPS 이상 | 〃 | 기준 저사양 기기(Windows) 측정 없음 — **미측정**(BENCH-01~04 모두) | 미측정 | `WINDOWS_BENCH_HOWTO.md`(새 zip) |
| 메모리 | ≤ 1 GB 목표 측정 | rss_peak_mib | BENCH-01 퍼즐(실제) 1920 low 399.2 (396.9–399.8, 5) · medium 397.5 (395.1–403.0, 5) MiB | 측정 완료 · 판정 불가(M4) | 아래 표 |
| 초기 로딩 | 최소화 | boot_to_menu_ms 냉/온 | BENCH-08 — 이 기록 범위 밖 **미측정**(PERFORMANCE_PLAN §10.1 P3 행에 없음) | (목표 확정 전: "기록") | — |
| 월드 전환 | 재사용·정리 | world_enter_ms | P4~ — **미측정** | 미측정 | — |

## CPU/GPU 사용량 (원문 §10 핵심 목표 「CPU/GPU 사용량 모니터링」 — PERFORMANCE_PLAN §1.3, PT-06)

| 장면 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (vm_sim / editor) | cpu_render_ms | gpu_render_ms | proc_cpu_pct (norm ÷ 측정 기기 논리 코어 10) | gpu_util_pct (scope) | gpu_bound_sweep | 병목 판단 | 점검(도구) |
|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐 최악(실제) — 실사용 low | 34.91 / 39.67 / 41.49 | 0.07 / 0.10 / 0.13 | 0.01 / 3.96 / 6.74 (vm_sim 0.006 / 2.357 / 4.568 · editor 0.001 / 1.903 / 3.417) | 4.46 / 9.47 / 13.30 | 미지원 | 33.3 (3.3) | 6.0 / 8.0 (system) | 미측정(스윕 — PT-06 ②은 P7·기준 기기) | 판단 불가(M4 · GPU 타이머 미지원) | — |
| BENCH-01 퍼즐 최악(실제) — 실사용 medium | 34.16 / 40.00 / 41.28 | 0.07 / 0.09 / 0.10 | 0.01 / 3.43 / 6.40 (vm_sim 0.006 / 2.029 / 4.493 · editor 0.001 / 1.749 / 3.066) | 4.94 / 10.07 / 13.58 | 미지원 | 33.3 (3.3) | 8.0 / 10.0 (system) | 미측정(스윕 — PT-06 ②은 P7·기준 기기) | 판단 불가(M4 · GPU 타이머 미지원) | — |
| BENCH-09 A(제품) 실행 중 — 여유 low | 16.65 / 18.81 / 20.16 | 0.02 / 0.03 / 0.04 | 0.00 / 0.01 / 3.25 (vm_sim 0.001 / 0.004 / 2.520 · editor 0.000 / 0.001 / 1.032) | 2.39 / 3.08 / 6.59 | 미지원 | 73.1 (7.3) | 35.5 / 44.0 (system) | 미측정(스윕 — PT-06 ②은 P7·기준 기기) | 판단 불가(M4 · GPU 타이머 미지원) | — |
| BENCH-09 B(Mock) 실행 중 — 여유 low | 17.01 / 20.34 / 25.60 | 0.02 / 0.03 / 0.04 | 0.00 / 0.01 / 3.07 (vm_sim 0.002 / 0.004 / 2.365 · editor 0.000 / 0.001 / 1.229) | 2.61 / 3.33 / 10.68 | 미지원 | 77.1 (7.7) | 49.0 / 58.0 (system) | 미측정(스윕 — PT-06 ②은 P7·기준 기기) | 판단 불가(M4 · GPU 타이머 미지원) | — |
| BENCH-09 A(제품) 실행 중 — 여유 medium | 17.07 / 18.75 / 21.92 | 0.02 / 0.04 / 0.04 | 0.00 / 0.01 / 3.10 (vm_sim 0.002 / 0.004 / 2.397 · editor 0.000 / 0.001 / 1.077) | 2.72 / 3.46 / 6.22 | 미지원 | 76.2 (7.6) | 47.0 / 56.0 (system) | 미측정(스윕 — PT-06 ②은 P7·기준 기기) | 판단 불가(M4 · GPU 타이머 미지원) | — |
| BENCH-09 B(Mock) 실행 중 — 여유 medium | 17.06 / 20.52 / 21.00 | 0.02 / 0.04 / 0.04 | 0.00 / 0.01 / 3.07 (vm_sim 0.001 / 0.004 / 2.357 · editor 0.000 / 0.001 / 1.009) | 2.74 / 3.44 / 5.98 | 미지원 | 80.8 (8.1) | 55.0 / 66.0 (system) | 미측정(스윕 — PT-06 ②은 P7·기준 기기) | 판단 불가(M4 · GPU 타이머 미지원) | — |
| BENCH-00 · BENCH-02 · BENCH-03 · BENCH-04 | 이 기록 범위 밖(BENCH-00·02 = `P2_M4_2026-12-05.md`) · BENCH-03 **미측정** — P5 · BENCH-04 **미측정** — 메뉴 벤치 장면 없음 | | | | | | | | | |

- 값의 출처: `cpu_*`·`vm_sim`·`editor` = 결과 원자료(`frame_cpu_gpu`·`samples_1s` — 도구가 다시 계산), `proc_cpu_pct` = 런처 `cpu.csv`, `gpu_util_pct` = 런처 `gpu_util.csv`(macOS `ioreg` — 시스템 전체).
- **GPU 칸 "미지원" — 실측 근거**: rendering_driver `opengl3`, API 줄 `OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4`, 모든 실행 `gpu_timer_supported = false`. 대체 지표(도구 판정 그대로): `gpu_util_pct` = 도구 "GPU 사용률 대체 지표" 줄(아래 점검), `gpu_bound_sweep` = 미측정. 원문 대비 변경 사용자 확인(U-PP-13): **확인 요청 중**.
- **실사용(vsync 켬) BENCH-01 29.5 FPS**는 장면 비용이 아니다: 같은 장면 여유 측정(BENCH-09 A 실행 중 low)이 프레임 p50 4.25 ms다 — 이 Mac의 창 vsync 동작(P2 빈 장면도 약 40 FPS — PERFORMANCE_PLAN §3.2 실측 주의, 이번에는 잠긴 화면)이 정한 상한이다. `cpu_process_ms_1s`(엔진 1 s 갱신 값 — §1.2 "최대값 성격")가 프레임 시간보다 큰 것도 같은 이유로 해석하지 않는다.
- **실제 퍼즐 프레임 비용(Q-G2 — headless, CPU만)**: 명령 없는 무한 반복으로 프레임마다 예산 200단계를 다 쓰는 프레임 `vm_sim_ms`(controller.tick 한 번) **중앙값 109.6 ms (107.7–111.2, 87프레임)** — 보드 엔티티 128의 무한 반복 열쇠 때문(`PHASE3_NOTES_M.md` §4.1, 고침 제안 VM-P1·P2). BENCH-01 300노드 프로그램(3배속)은 대부분 프레임이 표현 대기라 거의 0이고 **반복 머리(무한 반복 열쇠)가 든 프레임만 2 ms를 넘는다**(최대 4.13 ms, 2 ms 넘는 프레임 76개 / 20 s — 위 창 측정의 실행 최대 4.5 ms와 같은 꼴). 원자료 `qg2/puzzle_frame_cost_headless.json`.

## 측정 품질 점검 (자동 — `tables.md`의 같은 절을 그대로 붙인다, 규칙 1)

- 계약 반복 수: 실사용 설정당 5 · 냉/온 각 5 · 여유 측정 3 · 배율 스윕 각 3 (PERFORMANCE_PLAN §3.2(설정당 5) · §1.2(냉/온 각 5) · PT-06(여유 3 · 배율 스윕 각 3))
- 이 세션의 계획(plan.json): `{"real_use": 5, "headroom": 0, "pt_ab": 5}`
- 반복 수 미달: 없음
- 편차 초과: 없음(fps_avg 15 % · rss_peak_mib 10 % — 판단한 설정 10개 전부, 여유 측정 포함)
- 편차 판단 불가(n < 2): 없음
- MC-1 다른 Godot·BoKo 실행 파일 0: 실행 50개 중 통과 50 · 실패 0 · 기록 믿을 수 없음/없음 0(옛 런처 명령줄 셈 — N-D13) · 런처가 MC-1로 건너뜀(SKIPPED) 0 · 셈 방법 executable_name
- MC-2 부하(cpu_load_pct_10s_before; 기준 load_avg_1m_before ≤ 1.0 · cpu_load_pct_10s_before ≤ 15): 실행 50개 중 통과 50 · **부하 통제 실패 0** · 기록 없음 0 · 기다린 실행 50 · 값 최소 4.00 · 중앙값 6.00 · 최대 15.00
- GPU 사용률 대체 지표(gpu_util_pct): **측정** — 유효 설정 10/10 (규칙: 측정 창 표본 중 0이 25 % 넘거나 3번 이상 연속이면 샘플러 불량, 시스템 전체 값은 MC-1·MC-2 통과 실행만(§1.2))
- CPU 정규화: proc_cpu_pct_norm = proc_cpu_pct ÷ 측정 기기 논리 코어 10(결과 device.threads)
- 빌드(MC-6): faeb934 dirty=false source=build_info.json pck=bd511c995238
  - 세션 20261207T150126Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150244Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150349Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150445Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150550Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150646Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150742Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150838Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T150933Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151029Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151124Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151220Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151316Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151412Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151507Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151623Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151719Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151815Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T151910Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152016Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152112Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152208Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152304Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152400Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152455Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152551Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152647Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152742Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152838Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T152934Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153030Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153126Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153222Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153317Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153412Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153508Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153604Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153700Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153756Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153852Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T153948Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154043Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154139Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154234Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154329Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154425Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154521Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154617Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154713Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
  - 세션 20261207T154809Z build_info.json: 커밋 faeb934 · dirty False · PCK SHA-256 bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf
- 판정 무효 설정(위 점검 하나라도 걸림 — 유효 측정처럼 쓰지 않는다): 없음
- 결과: {"COMPLETED": 50}
- stdout·stderr ERROR 줄 합: 0

device: {"os": "macOS 27.2.0", "cpu": "Apple M4", "threads": 10, "ram_mib": 16384, "gpu": "Apple M4", "gpu_driver": "", "video_api_line": "OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4", "rendering_driver": "opengl3", "display": "1920x1080@60", "os_scale_percent": 100}
build: {"build_kind": "bench", "core_version": "0.1.0", "export_preset": "bench_macos", "git_commit": "faeb934", "git_dirty": false, "godot_version": "4.7.2.stable.official.ed1daf0bf", "pck_sha256": "bd511c99523858f66eab5d3612db5f566c614b464171f6206439f70f5013bcdf", "source": "build_info.json"}

## 예산 대조 (§5) · 미달 항목의 원인·대책 · 편차 초과 기록 · 근사 환경 결과(판정 불가 표시)

예산(경고 — P7 전까지)은 RD-LOW `low` 30 FPS 기준 — 아래 측정값은 모두 **(실측 M4, 기준 기기 아님 — 판정 불가)**, 대조는 참고다.

| 예산 항목(§5.1·§1.3·§5.7) | 예산(경고) | 측정값(BENCH-01 실제 1920 실사용 low / medium, 실행 중앙값) | 초과 여부 | 원인·대책 · 점검(도구) |
|---|---|---|---|---|
| SC-PUZZLE draw_calls_med low / med | ≤ 250 / ≤ 400 | 1125 / 1329 | **예(전체 값)** · 3D 몫은 low 아니오 · medium 조금 넘음 | 전체 값은 2D UI(300블록 편집기·경로 숫자)를 포함한다 — 뷰포트·종류별(같은 장면 A 실행 중 low, 여유, 에디터 바이너리 창 — 스크래치 탐침 중앙값): low 실행 중 전체 849 = 2D 캔버스(루트 — 편집기 300블록·경로 숫자·패널) 630 + 3D(SubViewport) 219 · low 편집만 = 2D 512 + 3D 221(3D는 두 프레임에 한 번) · medium 실행 중 전체 1,057 = 2D 630 + 3D 427 → **`RENDER_TOTAL_DRAW_CALLS_IN_FRAME`는 2D UI를 포함한다(U-PP-05 답 — Compatibility, M4 실측)**. 3D 몫만 보면 low 약 220(예산 250 안) · medium 약 430(예산 400을 조금 넘음) → 예산 뜻(3D만 / UI 포함)을 정하고 3D 몫이 넘는 medium은 엔티티 그리기 묶기(MM-3) — 변경 요청 CR-M4 |
| SC-PUZZLE primitives_med low / med | ≤ 80 k / ≤ 160 k | 80628 / 107265 | 예 | — |
| SC-PUZZLE node_count | ≤ 3,000 | 3209 / 3209 | 예 | 편집기 블록 위젯 포함 |
| SC-PUZZLE 비디오 메모리 | ≤ 192 MiB | 48.8 / 81.8 | 아니오 | — |
| vm_sim_ms p95 | ≤ 2.0 ms | 2.357 / 2.029(p95 중앙값) · 실행 최대의 중앙값 4.57 / 4.49 | 예(최대) | 반복 머리 프레임(열쇠) — 예산 200을 다 쓰는 프레임은 headless 109.6 ms(위) → VM-P1·P2 |
| cpu_script_ms p95 | ≤ 8 ms | 3.96 / 3.43 | 아니오 | — |
| cpu_render_ms p95 | ≤ 12 ms | 9.47 / 10.07 | 아니오 | — |
| gpu_render_ms p95(지원될 때, 여유) | ≤ 25 ms | 미지원 | — | GPU 타이머 미지원(M4) |
| proc_cpu_pct_norm 중앙값 | ≤ 70 % | 3.3 / 3.3 % | 아니오 | — |
| RSS 설계 상한 | ≤ 600 MiB | 399.2 / 397.5 MiB | 아니오 | — |

- 측정 조건 위반이 있었던 설정은 도구의 "판정 무효 설정" 목록 그대로이고 판정에 쓰지 않는다(규칙 3). 근사 환경(§4.4) 결과: 해당 없음.
- §5.10 SV-1 픽셀 상한: 1920 창에서 A의 SubViewport = low 401,436 px · medium 713,664 px — 상한(low 1.0 · medium 2.1 MP) 아래라 상한이 걸리지 않았다(4K 행에서 걸린다 — 미측정).
- BENCH-07(§5.7 `frame_step_budget` 근거, headless): `qg2/vm_microbench_1000.json` — no_command_loop 12.08 · sense_worst 17.42 · maze 33.99 · nested_12 33.12 µs/단계 → `frame_step_budget_low` 58(짧은 프로그램의 조립 비용에 끌린 값 — VM-P5).

## 정본과 다르게 한 곳 · 보충 (자세히는 `PHASE3_NOTES_M.md` §5.2)

- N-M-01 들어가는 길(SceneManager 직접) · N-M-02 계측 지점(벤치가 tick·refresh_run_view를 대신 부름 — CR-M1) · N-M-03 방식 B 구현 · N-M-04 연달아 돌 때 초안 변수(첫 행렬은 버림) · N-M-05 frames_drawn · N-M-06 설정 축소.
- 첫 M4 행렬(`…145603Z_M4-DEV_P3M`, 빌드 `75dabdd`)은 3번째 실행에서 벤치 결함(N-M-04)으로 멈추고 버렸다 — 이 기록에 섞지 않았다.

## 표 — 전체 (`summarize_bench.py`가 만든 `tables.md` 그대로)

### 여유 측정(vsync 끔·상한 없음 — 장면 비용; 값 = 중앙값 (최소–최대, n))

| 장면 | 창 | 품질 | render_scale | fps_avg | frame_ms p50 / p95 / p99 | cpu_process_ms_1s | cpu_render_ms | cpu_script_ms (player) | proc_cpu_pct 중앙값 (norm) | gpu_util_pct 중앙값 / 최대 (scope) | draw call | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | 1920 | low | 0.75 | 214.1 (204.9–217.8, 5) | 4.19 / 6.29 / 16.68 | 17.01 / 20.34 / 25.60 | 2.61 / 3.33 / 10.68 | 0.00 / 0.01 / 3.07 (0.000 / 0.000 / 0.000) | 77.1 (7.7) | 49.0 / 58.0 (system) | 1124 | 406.4 (393.5–406.6, 5) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | 1920 | medium | 1.0 | 215.8 (212.7–217.3, 5) | 4.20 / 6.26 / 16.79 | 17.06 / 20.52 / 21.00 | 2.74 / 3.44 / 5.98 | 0.00 / 0.01 / 3.07 (0.000 / 0.000 / 0.000) | 80.8 (8.1) | 55.0 / 66.0 (system) | 1329 | 402.0 (399.3–406.3, 5) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 편집만 | 1920 | low | 0.75 | 326.5 (320.4–332.0, 5) | 2.99 / 3.59 / 4.17 | 4.93 / 7.42 / 8.67 | 1.77 / 2.20 / 4.91 | 0.00 / 0.00 / 0.02 (0.000 / 0.000 / 0.000) | 74.0 (7.4) | 61.0 / 64.0 (system) | 731 | 389.2 (388.0–392.3, 5) | — |
| BENCH-09 퍼즐 B(Mock 비교용) 편집만 | 1920 | medium | 1.0 | 323.8 (322.6–327.6, 5) | 3.01 / 3.56 / 4.16 | 5.01 / 6.96 / 8.36 | 1.91 / 2.31 / 6.83 | 0.00 / 0.00 / 0.01 (0.000 / 0.000 / 0.000) | 77.1 (7.7) | 71.0 / 73.0 (system) | 941 | 390.0 (388.0–391.6, 5) | — |
| BENCH-09 퍼즐(실제) A 실행 중 | 1920 | low | 0.75 | 219.5 (216.3–222.0, 5) | 4.25 / 5.98 / 16.30 | 16.65 / 18.81 / 20.16 | 2.39 / 3.08 / 6.59 | 0.00 / 0.01 / 3.25 (0.000 / 0.000 / 0.000) | 73.1 (7.3) | 35.5 / 44.0 (system) | 1128 | 402.9 (399.1–403.8, 5) | — |
| BENCH-09 퍼즐(실제) A 실행 중 | 1920 | medium | 1.0 | 204.5 (202.4–207.3, 5) | 4.47 / 6.64 / 16.89 | 17.07 / 18.75 / 21.92 | 2.72 / 3.46 / 6.22 | 0.00 / 0.01 / 3.10 (0.000 / 0.000 / 0.000) | 76.2 (7.6) | 47.0 / 56.0 (system) | 1331 | 401.1 (390.4–404.1, 5) | — |
| BENCH-09 퍼즐(실제) A 편집만 | 1920 | low | 0.75 | 293.2 (287.7–305.3, 5) | 3.25 / 5.13 / 5.98 | 5.89 / 8.35 / 12.16 | 1.42 / 2.44 / 5.03 | 0.00 / 0.00 / 0.01 (0.000 / 0.000 / 0.000) | 66.3 (6.6) | 42.0 / 46.0 (system) | 733 | 388.7 (376.2–389.1, 5) | — |
| BENCH-09 퍼즐(실제) A 편집만 | 1920 | medium | 1.0 | 303.4 (295.8–311.9, 5) | 3.20 / 4.59 / 5.21 | 5.82 / 8.30 / 8.98 | 1.30 / 1.97 / 3.20 | 0.00 / 0.00 / 0.01 (0.000 / 0.000 / 0.000) | 69.2 (6.9) | 49.0 / 53.0 (system) | 943 | 389.2 (367.9–390.8, 5) | — |

gpu_bound_sweep: {}

### 프레임·draw call·메모리 (실사용 측정 — vsync 켬, max_fps 60; 값 = 중앙값 (최소–최대, n))

| 장면 | 창(요청 → 실제) | 품질 | fps_avg | frame_ms p50 / p95 / p99 | low1_fps | 50 ms 넘는 프레임 | draw call | primitives | 정적 메모리 최대 MiB | RSS 최대 MiB | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐(실제) A 실행 중 | 1920 → 1920x940 | low | 29.5 (27.1–30.1, 5) | 31.1 / 52.2 / 60.3 | 16.1 (3.1–16.2, 5) | 59 | 1125 | 80628 | 0.0 | 399.2 (396.9–399.8, 5) | — |
| BENCH-01 퍼즐(실제) A 실행 중 | 1920 → 1920x940 | medium | 29.6 (29.5–30.1, 5) | 31.4 / 51.6 / 58.7 | 16.4 (15.8–16.6, 5) | 56 | 1329 | 107265 | 0.0 | 397.5 (395.1–403.0, 5) | — |

### CPU/GPU 사용량 (실사용 측정; ms = 실행별 중앙값 / p95 / 최대의 중앙값)

| 장면 | 창 | 품질 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (player) | cpu_render_ms | gpu_render_ms | proc_cpu_pct 중앙값 (norm ÷ 측정 기기 논리 코어 10) | gpu_util_pct 중앙값 / 최대 (scope) |
|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐(실제) A 실행 중 | 1920 | low | 34.91 / 39.67 / 41.49 | 0.07 / 0.10 / 0.13 | 0.01 / 3.96 / 6.74 (0.000 / 0.000 / 0.000) | 4.46 / 9.47 / 13.30 | 미지원 | 33.3 (3.3) | 6.0 / 8.0 (system) |
| BENCH-01 퍼즐(실제) A 실행 중 | 1920 | medium | 34.16 / 40.00 / 41.28 | 0.07 / 0.09 / 0.10 | 0.01 / 3.43 / 6.40 (0.000 / 0.000 / 0.000) | 4.94 / 10.07 / 13.58 | 미지원 | 33.3 (3.3) | 8.0 / 10.0 (system) |

### 퍼즐 실제 장면 — 프레임당 스크립트 비용 (ms = 실행별 중앙값 / p95 / 최대의 중앙값; VM 단계 = 실행별 p95·최대의 중앙값)

| 장면 | 측정 | 창 | 품질 | vm_sim_ms (tick) | editor_ms (refresh_run_view) | cpu_script_ms | cpu_render_ms | VM 단계/프레임 p95 / 최대 | 예산(200) 찬 프레임 | 다시 실행 | SubViewport px | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 1920 | low | 0.006 / 2.357 / 4.568 | 0.001 / 1.903 / 3.417 | 0.01 / 3.96 / 6.74 | 4.46 / 9.47 / 13.30 | 3 / 8 | 0 | 0 | 401436 | — |
| BENCH-01 퍼즐(실제) A 실행 중 | real_use | 1920 | medium | 0.006 / 2.029 / 4.493 | 0.001 / 1.749 / 3.066 | 0.01 / 3.43 / 6.40 | 4.94 / 10.07 / 13.58 | 3 / 8 | 0 | 0 | 713664 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 1920 | low | 0.002 / 0.004 / 2.365 | 0.000 / 0.001 / 1.229 | 0.00 / 0.01 / 3.07 | 2.61 / 3.33 / 10.68 | 0 / 8 | 0 | 0 | 401436 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 실행 중 | headroom | 1920 | medium | 0.001 / 0.004 / 2.357 | 0.000 / 0.001 / 1.009 | 0.00 / 0.01 / 3.07 | 2.74 / 3.44 / 5.98 | 0 / 8 | 0 | 0 | 713664 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 편집만 | headroom | 1920 | low | 0.000 / 0.001 / 0.005 | 0.000 / 0.001 / 0.007 | 0.00 / 0.00 / 0.02 | 1.77 / 2.20 / 4.91 | 0 / 0 | 0 | 0 | 401436 | — |
| BENCH-09 퍼즐 B(Mock 비교용) 편집만 | headroom | 1920 | medium | 0.000 / 0.001 / 0.008 | 0.000 / 0.001 / 0.010 | 0.00 / 0.00 / 0.01 | 1.91 / 2.31 / 6.83 | 0 / 0 | 0 | 0 | 713664 | — |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 1920 | low | 0.001 / 0.004 / 2.520 | 0.000 / 0.001 / 1.032 | 0.00 / 0.01 / 3.25 | 2.39 / 3.08 / 6.59 | 0 / 8 | 0 | 0 | 401436 | — |
| BENCH-09 퍼즐(실제) A 실행 중 | headroom | 1920 | medium | 0.002 / 0.004 / 2.397 | 0.000 / 0.001 / 1.077 | 0.00 / 0.01 / 3.10 | 2.72 / 3.46 / 6.22 | 0 / 8 | 0 | 0 | 713664 | — |
| BENCH-09 퍼즐(실제) A 편집만 | headroom | 1920 | low | 0.000 / 0.001 / 0.006 | 0.000 / 0.001 / 0.005 | 0.00 / 0.00 / 0.01 | 1.42 / 2.44 / 5.03 | 0 / 0 | 0 | 0 | 401436 | — |
| BENCH-09 퍼즐(실제) A 편집만 | headroom | 1920 | medium | 0.000 / 0.001 / 0.009 | 0.000 / 0.001 / 0.007 | 0.00 / 0.00 / 0.01 | 1.30 / 1.97 / 3.20 | 0 / 0 | 0 | 0 | 713664 | — |

### PT-AB 퍼즐 3D 배치 A/B (BENCH-09 — Δ = (A p50 − B p50) / B p50, 설정별 실행 중앙값끼리; 판정 값 = 여유 측정, 재검토 문턱 +10 %)

| 구간 | 측정 | 창 | 품질 | A p50 ms (n) | B(Mock) p50 ms (n) | Δ p50 | A p95 | B p95 | Δ p95 | 같은 방향 | 점검 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 편집만 | headroom | 1920 | low | 3.252 (5) | 2.99 (5) | +8.8 % | 5.133 | 3.588 | +43.1 % | 예 | — |
| 편집만 | headroom | 1920 | medium | 3.203 (5) | 3.012 (5) | +6.3 % | 4.595 | 3.562 | +29.0 % | 예 | — |
| 실행 중 | headroom | 1920 | low | 4.246 (5) | 4.189 (5) | +1.4 % | 5.978 | 6.288 | -4.9 % | 아니오 | — |
| 실행 중 | headroom | 1920 | medium | 4.474 (5) | 4.196 (5) | +6.6 % | 6.643 | 6.258 | +6.2 % | 예 | — |

### §10.2 장면 행 (미측정 행을 지우지 않는다 — 보고서 CPU/GPU 표·목표 대비 표에 그대로)

| 벤치 | 이름 | 이 세션 | 설정 수 · 실행 수 |
|---|---|---|---|
| BENCH-00 | 빈 장면(계측 비용 기준선) | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-01 | 퍼즐 최악 | 측정(실제 장면) | 2 · 10 |
| BENCH-02 | 허브 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-03 | 월드맵 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-04 | 메뉴 | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 "BENCH-03 월드맵 = P5", "BENCH-04 메뉴 = P2 범위 밖") | 0 · 0 |
| BENCH-09 | 퍼즐 3D 배치 A/B(PT-AB) | 측정(비교용 Mock(방식 B), 실제 장면) | 8 · 40 |
