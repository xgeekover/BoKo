# BoKo PERFORMANCE_PLAN — 성능 목표·측정·검증 계획 (v0.6.10, 0.6.0 첫 화면 한도 지킴. 앞 판 v0.6.9, 그림 다듬기 — draw call 한도를 다시 맞춤(MM-8 · MM-9) · v0.6.8 — 낮음 화질을 또렷하게 · 자동 화질(D-194) · v0.6.7, Phase 8 단계 0 — 릴리스 스모크 표식 = `override.cfg` 하네스(제품 표식 아님) · P8 성능 판정 없음(D-166 · D-164))

| 항목 | 내용 |
|---|---|
| 목적 | 원문 §10 저사양 최적화 목표를 **측정 가능한 지표·예산·절차**로 바꾸고, "목표 달성" 주장을 할 수 있는 조건(측정 기록 형식·기준 기기·판정 규칙)을 정한다. 원문: 「성능 목표를 달성했다고 주장하려면 반드시 측정 결과를 남긴다」 |
| 범위 | 성능 지표 정의, 측정 도구·방법론, 기준 기기 정의안, 씬별 성능 예산, 품질 설정 값, 벤치마크 씬, 성능 테스트 5종(원문 §14), 해상도 매트릭스(Phase 7), Phase별 측정 시점·보고 형식, 최적화 기법 백로그. 테스트 파이프라인·게이트 판정 전체는 `TEST_PLAN.md` |
| 작성 | B5 품질(QA) 설계자 · 2026-11-28 · 상태 **Proposed** · v0.5 Phase 2 정본 동기화(P2-H(Queen 배정), 2026-12-05 — 지표·예산·반복 수·판정 규칙 불변, `docs/phase-reports/PHASE2_DOCSYNC.md`) · v0.5.1 Phase 3 착수 계약(P3-S(Queen 배정), 2026-12-07 — Queen Q-M1(macOS MC-2)·D-056 C-9·C-14, 지표·예산·반복 수 불변) · v0.5.3 Phase 3 단계 6b 측정·정본 마무리(P3-K(Queen 배정), 2026-12-08 — Queen D-066: M1 고친 뒤 실측·BENCH-07 방법 v2·AP-PP-3 문구) · v0.5.2 Phase 3 단계 6 정본 맞춤(P3-N(Queen 배정), 2026-12-08 — Queen D-058·D-061·D-063~D-065: AP-PP-3 채택, SC-PUZZLE draw call 뜻, 퍼즐 그림자·glow 실측 반영, `docs/phase-reports/PHASE3_NOTES_N.md`) · **v0.5.4 Phase 4 단계 6 정본 동기화**(P4-FD(Queen 배정), 2026-12-09 — Queen D-077 Q-W1 · D-079 CR-D2 · D-083 CR-K6: 모듈 안 builtin 바이너리 = 경고 · 땅 덮개 예산 행 · `transitions[]` 기록, 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`) · **v0.5.5 Phase 5 단계 1.5**(P5-I0, 2026-12-12 — Queen D-098: TX-1·MM-6 안개 보드 Core 셰이더 하나 예외, 반영표 `docs/phase-reports/PHASE5_NOTES_I0.md`) · **v0.5.7 Phase 6 단계 4 — P6 측정 기록**(Queen, 2026-12-19 — D-122: BENCH-05 P6 부분 · 모달 열기 끊김 · 같은 시각 A/B, `docs/phase-reports/PHASE6_NOTES_M.md` 8절) · **v0.6.0 Phase 7 착수 계약**(P7-S(Queen 배정), 2026-12-19 — Queen D-127 · 사용자 D-128: 측정 계획 `smoke` · `p7` · `soak` · `compat`(§2.4) · BENCH-02 실제 월드 허브 · BENCH-04 · BENCH-06 대본 · 다시 그리기 계수기 칸 · 결과 이름 · 측정 전용 가지 회수 · 판정 스크립트 pt03~pt06 계약 · 기기 등급 기록 · T-2 릴리스 표식 미룸 · P7 실패 예산 규칙 — 지표 정의 · 예산 값 · 반복 수 불변, 반영표 `docs/phase-reports/PHASE7_NOTES_S.md`) · v0.6.1(Queen D-131 — `footprint_mib`) · **v0.6.2 Phase 7 단계 1 정본 줄**(Queen, 2026-12-19 — D-134 · D-135 · P7-K · P7-L · P7-T 변경 요청: 계획 횟수 · 카드 인수 · soak 인수 · 결과 칸 · PT-02 · PT-04 · PT-05 판정 규칙 · 보고서 머리 — 지표 정의 · 예산 값 · 반복 수 계약(§3.2) 불변) · v0.6.3(Queen D-139 — `judge_perf.py pt02` · 자료 없는 등급 값 · 카드 상태 다른 실행 빼기 · 새 JSON 칸) · v0.6.4(P7-J2 — D-143 Q-M-6: 판정 도구가 정본 입력대로 읽게 — `pt01` BENCH-05만 · `pt04` ⑧ 참고 행 · `pt06` 스윕 low만, 판정 규칙 불변) · v0.6.5(P7-P, 2026-12-21 — D-155: D-149 · D-154로 하지 않기로 한 약속 표시(지우지 않음) · §3.1 알려진 한계 Windows 검사점 `tasklist` · §8 `pt04` 부하 통제 실패 실행 무효(있던 §3.1 규칙을 도구에 맞춤) — 지표 정의 · 예산 값 · 반복 수 · 판정 기준 불변) · v0.6.6(P7-P, 2026-12-21 — Queen D-157: §5.8 · §1.3 예산 10행 확정(경고 → 실패 · 값 그대로) · 확정 표 · `judge_perf.py` 확정 예산 대조 — PT 판정 · 지표 정의 · 예산 값 불변) · v0.6.7(P8-S, 2026-12-22 — Queen D-166 결정 2 · 사용자 D-164 · D-165: T-2 · §2.2 릴리스 빌드 · §10.1 P8 · U-PP-14 행에 P8 줄 — 릴리스 스모크 표식은 `override.cfg` 하네스 · 제품 `--perf-marks` 릴리스 표식 안 만듦 · P8 성능 판정 없음(P7 행 그대로) — 지표 정의 · 예산 값 · 반복 수 · 판정 기준 불변, 반영표 `docs/phase-reports/PHASE8_NOTES_S.md`) |
| 관련 문서 | `docs/_shared/BRIEF.md`(D-001·D-005·D-017·D-028·D-031·D-033·D-036·D-037), `docs/_shared/ORIGINAL_SPEC.md` §10·§13 P2·P7·§14, `docs/PRD.md` §4.15 PERF·§5.1·§6 I-21~I-25·§8.2, `docs/architecture/TECH_SPIKE_REPORT.md` §4·§12, `docs/architecture/ARCHITECTURE.md` §6.1·§7·§13, `docs/architecture/DATA_MODEL.md` §1.5·§12.4, `docs/coding-system/CODING_ENGINE.md` §5.12·§6.7·§7.1, `docs/module-system/MODULE_SYSTEM.md` §11, `docs/game-design/GAME_DESIGN.md` §4.2.1, `docs/game-design/UI_UX_SPEC.md` §4.5·§4.6, ADR-0001, ADR-0020, **ADR-0022**(이 문서의 방법론 결정), `docs/quality/TEST_PLAN.md` |
| 관련 REQ ID (PRD §0.2) | **주 담당**: REQ-PERF 전부(원문 §10 · §13 P7 — 특히 REQ-PERF-009 「CPU/GPU 사용량 모니터링」·REQ-PERF-017 「CPU/GPU 프로파일링」 — §1.3, 개별 ID는 부록 A), REQ-PLAT-007·008, REQ-PROC-011·124·172·173·174 / 공동: REQ-TEST-019~023·026·027, REQ-PLAT-006·902, REQ-WORLD-017, REQ-UI-906(PT-AB), REQ-ARCH-013·023, REQ-EXEC-020, REQ-UI-020. 개별 목록은 **부록 A REQ 추적표** |

> **읽는 법.** 이 문서의 모든 수치에는 출처가 붙는다. **(실측 M4)** = 개발 머신 Apple M4에서 잰 값이며 **기준 기기가 아니다** — 저사양 목표 달성의 근거로 쓰지 않는다. **(추정)** = 측정 전 가정, 첫 측정 후 바꾼다(REQ-PERF-015). **(제안)** = 이 문서가 정한 기본안, 사용자·Queen 확인 대상.

---

## 0. 이 문서를 쓰기 위해 확인한 사실

### 0.1 B5가 직접 실행한 확인 (Godot 4.7.2.stable.official.ed1daf0bf 에디터 바이너리, macOS 27.2 · Apple M4, 2026-11-28)

모든 실행은 격리 HOME(`docs/architecture/spike/tools/g`)과 외부 타임아웃(`spike/tools/to`)으로 했다. 스크립트: `<scratchpad>/B5/p1/probe.gd`·`probe2.gd`·`main.tscn`, `<scratchpad>/B5/startup_timer.py`, `<scratchpad>/B5/p_gd/` (`<scratchpad>` = `<scratchpad>`).

| # | 확인 | 결과 | 이 문서에서의 쓰임 |
|---|---|---|---|
| B5-E1 | headless에서 `Performance` 렌더 모니터 | `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`·`…OBJECTS…`·`…PRIMITIVES…`·`RENDER_VIDEO_MEM_USED`·`RENDER_TEXTURE_MEM_USED`·`RENDER_BUFFER_MEM_USED` **모두 0**, `RenderingServer.get_video_adapter_name()` = `""`. `MEMORY_STATIC`은 동작(빈 프로젝트 24.1 MB) | 렌더·GPU 지표는 **창 모드(실제 디스플레이)에서만** 잰다. headless는 CPU·노드·객체·정적 메모리 지표만 |
| B5-E2 | 누수 판정용 모니터·API 존재 | `OBJECT_ORPHAN_NODE_COUNT`, `OBJECT_RESOURCE_COUNT`, `OBJECT_NODE_COUNT`, `OBJECT_COUNT`, `MEMORY_STATIC_MAX` 상수 있음. `Node.get_orphan_node_ids()`, `Node.print_orphan_nodes()` 있음 | §8 PT-05 누수 판정 |
| B5-E3 | `OS.get_memory_info()` | `physical`·`free`·`available`·`stack`만 준다(이 머신 physical 16 GiB). **프로세스 상주 메모리(RSS)는 엔진 API로 얻을 수 없다** | RSS는 OS 도구로 바깥에서 잰다(§2.3) |
| B5-E4 | `--benchmark` / `--benchmark-file <절대 경로>` | `godot --help`에 **E(에디터 전용)** 표시. 에디터 바이너리로 실행하면 시작 단계별 시간(초)을 JSON으로 저장: `[Startup] Main::Setup`, `Main::Setup2`, `Load Game`, `Main::Start`, `[Shutdown] Main::Cleanup` 등 | 개발 중 초기 로딩 분해용. 내보낸 릴리스 빌드에서는 못 쓴다 |
| B5-E5 | 시작 시간 — 엔진 안 시계 vs 바깥 시계(빈 프로젝트, 메인 씬 첫 `_process`까지, 3회) | headless: 엔진 안 `Time.get_ticks_msec()` **92~93 ms** / 바깥(프로세스 생성 → 표준 출력 줄) **106~107 ms**. 창 모드 opengl3 1280×720: 1회차 **2,168 / 2,282 ms**, 2·3회차 **329~332 / 427~428 ms** | ① 엔진 안 시계는 프로세스 생성·창 생성 일부를 빠뜨린다(이번 차이 14~114 ms) → **초기 로딩의 정본은 바깥 시계**. ② 새 HOME의 첫 실행이 5배 느렸다(원인 추정: 셰이더 캐시·설정 파일 생성) → **냉시작(cold)·온시작(warm)을 따로 잰다** |
| B5-E6 | `ResourceLoader.has_cached(path)` | 로드한 PackedScene을 쥐고 있을 때 `true`, 마지막 참조를 놓은 직후 `false` | "이전 월드 전용 리소스 참조 0"(REQ-PERF-008)을 경로별로 확인 |
| B5-E7 | 측정에 쓸 실행 옵션 | `--fixed-fps`, `--max-fps`, `--frame-delay <ms>`(CPU 부하 흉내), `--disable-vsync`, `--time-scale`, `--print-fps`, `--write-movie`, `--quit-after`, `--gpu-profile`, `--log-file`, `--rendering-driver` 모두 있음 | §2·§4.4 |

### 0.1a 수정 라운드 1 실측 — CPU/GPU 측정 API (F4, Godot 4.7.2.stable.official.ed1daf0bf 에디터 바이너리, macOS 27.2 · Apple M4, 2026-11-28, 격리 HOME·외부 타임아웃)

시험 프로젝트: `<scratchpad>/F4/proj/`(gl_compatibility, Camera3D + 그림자 켠 DirectionalLight3D + 상자 2,000개 MultiMesh + 640×360 SubViewport(`own_world_3d`, `UPDATE_ALWAYS`)), 400프레임 뒤 종료. 측정 켜기 `RenderingServer.viewport_set_measure_render_time(rid, true)`를 루트 뷰포트·SubViewport 둘 다에. API 이름은 같은 바이너리의 `--doctool` 클래스 목록으로 확인했고, 뜻은 Godot 4.7 공식 클래스 문서(`doc/classes/RenderingServer.xml`, 4.7 브랜치)·Performance 문서(docs.godotengine.org 4.7) 문구로 확인했다.

| # | 확인 | 결과 | 이 문서에서의 쓰임 |
|---|---|---|---|
| F4-E1 | **GPU 렌더 시간** `RenderingServer.viewport_get_measured_render_time_gpu(rid)` (창 모드 1280×720, vsync 켬/끔, 드라이버 `opengl3`(API 줄 "4.1 Metal")·`opengl3_angle`) | 루트·SubViewport 모두 **0.0 ms**(모든 조합). 엔진 소스(4.7 `drivers/gles3/storage/utilities.cpp` `capture_timestamp`)는 **데스크톱 GL(`gles_over_gl`)일 때만** `glQueryCounter(GL_TIMESTAMP)`를 낸다 → ANGLE(GLES)은 설계상 0, macOS opengl3은 질의를 내지만 값이 0(드라이버 쪽 — 추정). **Windows·Linux 네이티브 opengl3에서는 값이 나올 것으로 추정 — Phase 2 실측 예정**(그 OS 기기, 없으면 P8) | `gpu_render_ms`에 `gpu_timer_supported` 표시(§1.2·§1.3). 0을 "GPU 부하 0"으로 읽지 않는다 |
| F4-E2 | **CPU 렌더 시간** `viewport_get_measured_render_time_cpu(rid)` + `get_frame_setup_time_cpu()` | 동작. 루트 0.11~1.29 ms, SubViewport 0.04~1.05 ms, frame setup 0.001~0.052 ms(실행마다 — 실측 M4, 기준 기기 아님). SubViewport는 실제로 그려질 때만 값이 있음(기본 업데이트 모드에서 표시하지 않으면 0) | `cpu_render_ms` = 그려지는 모든 뷰포트 합 + frame setup(공식 문서가 정한 합산법) |
| F4-E3 | `Performance.TIME_PROCESS`·`TIME_PHYSICS_PROCESS` 갱신 주기 | 4.36 s 동안 `TIME_PROCESS` 값이 **6번만** 바뀜(약 1초에 1번). 같은 실행 프레임 간격 ≈ 10.5 ms(95 FPS)인데 값 평균 36 ms → 1초 구간의 **최대값 성격**으로 추정(공식 문서: "Time it took to complete one frame", "일부 내장 모니터는 성능 때문에 실시간 갱신되지 않아 최대 1초 늦을 수 있다") | 프레임 평균으로 쓰지 않고 1 s 표본·최대로 기록(`cpu_process_ms_1s`). 프레임별 스크립트 시간은 PerfSampler가 직접 잰다(`cpu_script_ms`) |
| F4-E4 | OS 수준 프로세스 CPU — macOS `ps -o %cpu=,time= -p <pid>` (sudo 없이) | 동작. `time`(누적 CPU 시간, 0.01 s 단위) 차분으로 % 계산 가능(vsync 장면 안정 구간 ≈ 9 %/코어 1개, `%cpu` 열 8.7~9.6과 일치). `%cpu` 열은 감쇠 평균이라 시작 직후 값이 큼(43 %) | `proc_cpu_pct` = 누적 CPU 시간 차분(§1.2) |
| F4-E5 | OS 수준 GPU 사용률 — macOS `ioreg -r -d 1 -w 0 -c IOAccelerator`의 `"Device Utilization %"` (sudo 없이) | 동작, **시스템 전체** 값: 쉴 때 0, vsync 장면 18~19, 제한 없음 65~84 | `gpu_util_pct`(보조·대체 지표 — 다른 프로세스 0 조건 MC-1 필요) |
| F4-E6 | `--gpu-profile`(Compatibility) | 출력 "GPU PROFILE (total 0.0ms)" — 값 없음 | T-9는 Compatibility에서 쓸모없음(§2.1) — 병목 조사는 T-7·해상도 스윕 |
| F4-E7 | headless 같은 프로젝트 | GPU·CPU 렌더 시간 모두 0, 어댑터 이름 빈 문자열(B5-E1과 같음) | CPU/GPU 렌더 지표는 창 모드에서만 |

### 0.2 다른 문서에서 가져온 사실 (출처 그대로)

| # | 사실 | 출처 |
|---|---|---|
| F-1 | 로우폴리 테스트 씬(타일 576 + MultiMesh 나무 1,500 + 그림자 + UI), 1280×720, vsync 끔, 설정당 3회 중앙값: opengl3 그림자 끔 219 FPS / 켬 167 FPS / 켬+타일 MultiMesh 287 FPS, ANGLE 182 / 151 / 265 FPS. draw call 노드 타일 597(그림자 켜면 1,176) → MultiMesh **32**. 정적 메모리 약 90 MB, 비디오 메모리 약 14 MB, RSS 188~278 MB **(실측 M4, 기준 기기 아님)** | TECH_SPIKE_REPORT §4.3 |
| F-2 | 그림자 1개(DirectionalLight)가 draw call·프리미티브를 약 2배로(그림자 패스) | TECH_SPIKE_REPORT §4.4-3 |
| F-3 | 실행 간 편차 최대 ±30 %(다른 작업자의 동시 부하, load average 2.7~4.9). 같은 스크립트의 첫 1회 측정(310/201 FPS)이 반복 중앙값과 크게 달랐다 → "한 번 잰 값은 믿지 않는다" | TECH_SPIKE_REPORT §1·§4.3 |
| F-4 | VM 단계당 3.1 µs(감지 없음) / 4.1 µs(감지 최악) / 5.5~6.1 µs(미로, 시뮬레이션 포함) → `frame_step_budget` 200 ≈ **1.1~1.2 ms/프레임 (실측 M4, 기준 기기 아님)**. 저사양 3~5배 가정 시 3.5~6 ms (추정). **v0.5.2 — 이 값은 Phase 0 시제품(`vm_proto.gd`)이다.** 제품 VM 실측(P3-M, M4 headless, 고치기 전 코드 `65518e5`, `docs/phase-reports/PHASE3_NOTES_M.md` §4): BENCH-07 1,000회 단계당 12.08(명령 없는 반복)·17.42(감지 최악)·33.99(미로)·33.12(12겹) µs(미로·12겹은 짧은 실행의 조립 비용 포함 — tick 루프만이면 31.05·15.08) · 최악 보드(16×16·엔티티 128) 명령 없는 끝나지 않는 반복 **548 µs/단계 → 예산 200단계 프레임 109.6 ms**(107.7–111.2) — 원인 = 반복 머리마다 보드 전체 정규 직렬화 열쇠(1,562 µs). **고친 뒤(v0.5.3 — P3-K 측정 `docs/release/perf/2026-12-08_M4-DEV_P3_vm_cost.md`, M4 headless, load 1.7~2.3, 다른 Godot 0 — 판정 불가·기준 기기 아님)**: 같은 벤치 명령으로 최악 보드 명령 없는 반복 **548 → 22.6 µs/단계**(열쇠 1,562 → 0.95 µs — C6-5 세대 캐시) · 그 프레임 **109.6 → 1.42 ms**(VM이 돈 프레임 중앙값, 최대 3.5 ms — C6-4 시간 상한, 1 ms 해상도라 실제 끊김 1~2 ms) · 작은 보드 tick 루프만(BENCH-07 방법 v2 — §7.1) 미로 31.4 · 감지 최악 15.9 · 명령 없는 반복 10.9 · 12겹 14.6 · 최악 보드 forever 20.3 µs/단계. **명령이 있는 반복은 그대로**(BENCH-01 300노드 3배속 — 반복 머리가 든 프레임 2.26 ms, 명령마다 보드가 바뀌어 열쇠를 다시 직렬화하고 상한은 단계 하나를 나누지 못한다 — P3-K 결정 요청 K-Q1) | CODING_ENGINE §5.12·§7.1 · PHASE3_NOTES_M · PHASE3_NOTES_K |
| F-5 | 모듈 부팅 단가: `JSON.parse` 약 7.7 µs/KB, `ResourceLoader.exists` 4.7 µs, `get_dependencies` 51 µs, 디렉터리 나열 230 µs **(실측 M4)**. 4개 월드 부팅 검증 추정 M4 ≤ 50 ms, 저사양 ≤ 250 ms(추정). 예산 제안 "모듈 발견~등록 ≤ 300 ms(기준 저사양 PC)" — PERFORMANCE_PLAN이 확정 | MODULE_SYSTEM §11.1 |
| F-6 | 퍼즐 화면 3D = BoardView 사각형의 SubViewport(TextureRect + 물리 해상도 직접 계산). 1920×1080에서 3D가 그리는 픽셀 0.85 MP(전체 화면 방식은 2.07 MP) — 계산값. Phase 3 저사양 측정에서 10 % 이상 불리하면 재검토 | UI_UX_SPEC §4.6, ADR-0020, BRIEF D-037 |
| F-7 | 보드 한도: 스키마 1×1~16×16, 높이 0~9, 엔티티 128개 / 콘텐츠: W1 ≤ 8×8(높이 0~2), W2~W4 ≤ 12×12(높이 0~4). "성능 시험은 16×16 최악 경우로" | DATA_MODEL §1.5, GAME_DESIGN §4.2.1 |
| F-8 | 스테이지 수(v1 기본안): W1 12 · W2 10 · W3 10 · W4 12 = **44** | GAME_DESIGN §6 |
| F-9 | 설정 기본값: `display.vsync=true`, `display.max_fps=60`, `display.quality="low"`(첫 실행 — 저사양 우선, "값은 PERFORMANCE_PLAN"), `gameplay.execution_speed` 0.5~3.0 | DATA_MODEL §12.4 |
| F-10 | 리소스 범위 `core` / `world:<id>` / (허브 인스턴스 캐시 안 함) / `stage`, 부팅에서 씬·메시·텍스처 로드 금지(존재 확인만) | ARCHITECTURE §6.1·§7.3, MODULE_SYSTEM §11 |
| F-11 | 모듈은 셰이더·폰트·네이티브 코드를 들고 오지 않는다 — 재질·폰트는 Core가 제공 | BRIEF D-033 |
| F-12 | 원문 §10 「위 수치는 초기 목표이며 실제 하드웨어에서 프로파일링한 결과를 바탕으로 조정한다」, PRD I-22(메모리 측정 대상은 PP가 정함 — 프로세스 상주 메모리를 주 지표로 하는 안), I-23(초기 로딩 목표는 측정 후 제안) | ORIGINAL_SPEC §10, PRD §6 |

---

## 1. 원문 §10 목표 → 측정 가능한 지표

### 1.1 목표 표 5행의 지표화

| 원문 항목 | 원문 목표 | REQ | 판정 지표(정본 정의는 §1.2) | 판정 기준 (초기 — REQ-PERF-015로 조정) | 같이 기록하는 보조 지표 |
|---|---|---|---|---|---|
| 일반 PC | 60 FPS | PERF-010 | `fps_avg`, `low1_fps` | 기준 기기 RD-NORMAL, 권장 품질(§6 `medium`), 대표 장면 4종(§7 BENCH-01~04) 각각: **`fps_avg ≥ 58.8`(= 60 × 0.98) ∧ `low1_fps ≥ 48`(= 60 × 0.8)** (제안) | `frame_ms_p50/p95/p99/max`, `hitches_50ms`, draw call·프리미티브, 여유 측정(vsync 끔) FPS |
| 저사양 PC | 30 FPS 이상 | PERF-011 | `fps_avg`, `low1_fps` | 기준 기기 RD-LOW, 품질 `low`, 같은 4종: **`fps_avg ≥ 30` ∧ `low1_fps ≥ 24`(= 30 × 0.8)** (제안) | 위와 같음 |
| 메모리 | 가능한 한 1 GB 이내를 목표로 **측정** | PERF-012 | `rss_peak_mib` (프로세스 상주 메모리 최대값, OS 측정) | **측정 기록이 있으면 요구(측정)는 충족.** 달성 판정: 모든 기준 기기·모든 대표 장면·장시간 실행에서 `rss_peak_mib ≤ 1024` → "달성", 넘으면 "미달 + 원인·대책 보고"(PRD 수용 기준) | `static_mem_peak_mib`(`MEMORY_STATIC_MAX`), `video_mem_peak_mib`, `texture_mem_mib`, `rss + video`(보수 합 — 내장 GPU는 시스템 메모리를 나눠 쓰므로) |
| 초기 로딩 | 최소화 | PERF-013 | `boot_to_menu_ms` (실행 → 메인 메뉴 입력 가능, §1.2) — 냉·온 따로 | **수치 목표는 첫 측정(P1·P4) 뒤 확정**(PRD I-23). 잠정 목표 (추정): RD-LOW 온시작 ≤ 5 s · 냉시작 ≤ 10 s, RD-NORMAL 온시작 ≤ 3 s. P7 「로딩 성능 개선」(PERF-019)은 개선 전후 비교 기록으로 판정 | 엔진 안 시계 값, `--benchmark-file` 단계 분해(에디터 빌드), `module.discover_ms` |
| 월드 전환 | 불필요한 리소스 재사용 및 정리 | PERF-014, PERF-008 | ① `world_enter_ms` ② 전환 뒤 이전 월드 전용 리소스 캐시 잔존 수 ③ 공용(`core`) 리소스 재로드 수 ④ 전환 10회 왕복 뒤 메모리 증가 | ② = **0**(정확히) ③ = **0**(정확히) ④ `static_mem` 증가 ≤ 8 MiB ∧ `rss` 증가 ≤ 32 MiB (제안) ① 잠정 목표 RD-LOW ≤ 3 s (추정) | 노드·객체·리소스 수 복귀(§1.2 `*_delta`), `stage_enter_ms` |

- **"측정 결과 의무"(PERF-016)**: 위 표의 어떤 행이든 "달성"이라고 쓰려면 §10.2 형식의 측정 기록 링크가 있어야 한다. 기록이 없으면 "미측정", 기준 기기가 없으면 "판정 불가"이고 **둘 다 통과·달성이 아니다**(ADR-0022, ADR-0023).
- 1 GB는 **1,024 MiB(2³⁰ 바이트)** 로 해석한다(제안 — PRD I-22의 "PP가 정함"). 설계 경고선(예산)은 §5.1의 600 MiB.
- `fps_avg` 판정 경계를 60이 아니라 58.8로 둔 이유: vsync·60 Hz 화면에서는 측정 창 경계·타이머 정밀도 때문에 59.x가 정상값이다(추정 — Phase 2 첫 측정에서 확인). `low1_fps` 경계 80 %는 "가끔 끊김"을 잡기 위한 B5 제안이며 원문에는 없다 → 사용자 확인 대상(U-PP-03).

**FPS 판정식 — 정본(수정 라운드 1, R1-009).** 일반 PC와 저사양 PC를 **한 식 체계**로 판정한다. PRD CHG-13·REQ-PERF-010·011, ADR-0022 결정 2, TEST_PLAN §6.2는 이 식을 다시 쓰지 않고 "PERFORMANCE_PLAN §1.1 PF-1~PF-3"을 인용한다.

| # | 식 | 뜻 |
|---|---|---|
| PF-1 | `cap` = 판정 설정의 프레임 상한 = min(화면 주사율(vsync 켬), `display.max_fps`) — 판정 설정 기본값에서 **60** | 실사용 측정(§3.2)의 상한 |
| PF-2 | `T_avg(목표) = 목표 × 0.98` (목표 ≥ `cap`일 때) · `T_avg(목표) = 목표` (목표 < `cap`일 때) | 목표가 상한과 같으면 측정 창 경계·타이머 오차로 평균이 상한에 정확히 닿을 수 없어 2 % 여유를 둔다. 목표가 상한보다 낮으면(원문 「30 FPS **이상**」) 여유가 필요 없고 **원문 숫자 그대로** |
| PF-3 | **달성 ⇔ `fps_avg ≥ T_avg(목표)` ∧ `low1_fps ≥ 목표 × 0.8`**, 대표 장면 4종(BENCH-01~04) 모두, 편차 한도(§3.2) 안 | 평균 + 끊김 |

적용 결과: RD-NORMAL(목표 60 = `cap`) → `fps_avg ≥ 58.8` ∧ `low1_fps ≥ 48` · RD-LOW(목표 30 < `cap`) → `fps_avg ≥ 30` ∧ `low1_fps ≥ 24`. 위 표 1·2행과 같다. "일반식 평균 ≥ 목표 × 0.98을 저사양에도 적용(29.4)"은 **틀린 읽기**다 — PF-2의 조건이 저사양에서는 성립하지 않는다. 58.8 경계(원문 축소 성격)와 1 % low(강화)는 사용자 확인 대상(PRD CHG-13, OD-29). **승인 전(무응답)에는 PF-2의 계수를 1.0으로** — 평균 ≥ 60 / ≥ 30(원문 숫자 그대로) + 1 % low 조건으로 판정하고, 58.8 기준 판정은 참고로 함께 적는다(PRD CHG-13과 같음. 무응답을 축소 승인으로 읽지 않음 — TEST_PLAN §6.1 G-RULE-6).

### 1.2 지표 정의 (정본 — 모든 측정 스크립트·보고서가 이 정의를 쓴다)

| 지표 ID | 정의 | 단위 | 측정 위치 | headless 가능 |
|---|---|---|---|---|
| `frames` | 측정 창(워밍업 제외) 안에서 `_process`가 불린 횟수 | 개 | PerfSampler | — |
| `fps_avg` | `frames / 측정 창 실제 경과 초` (순간 FPS의 평균이 아니다) | FPS | PerfSampler | ✘(렌더 없음 — 수치는 나오지만 의미 없음) |
| `frame_ms[]` | 연속한 두 `_process` 사이 `Time.get_ticks_usec()` 차이(스파이크와 같은 방법 — 메인 루프 주기 = 렌더·표시 포함) | ms | PerfSampler | ✘ |
| `frame_ms_p50/p95/p99/max` | `frame_ms[]`의 백분위수(최근접 순위법: 정렬 후 `ceil(p × n)`번째) | ms | 판정 스크립트 | ✘ |
| `low1_fps` | `1000 / (frame_ms[] 중 가장 느린 1 %의 평균)`. 프레임 수가 100 미만이면 계산하지 않고 "표본 부족" | FPS | 판정 스크립트 | ✘ |
| `hitches_50ms` | 측정 창 안 `frame_ms > 50`인 프레임 수(전환 연출 구간 제외) | 개 | 판정 스크립트 | ✘ |
| `draw_calls_med` / `primitives_med` / `objects_med` | `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` / `…PRIMITIVES…` / `…OBJECTS…`를 30프레임마다 표본, 중앙값. **그림자 패스 포함 값**(F-2) | 개 | PerfSampler | ✘(B5-E1: 0) |
| `static_mem_peak_mib` | `MEMORY_STATIC_MAX` / 2²⁰ (엔진 할당기가 아는 최대 정적 메모리) | MiB | PerfSampler | ✔ |
| `static_mem_mib` | `MEMORY_STATIC` / 2²⁰ (순간값 — 누수 추세용) | MiB | PerfSampler | ✔ |
| `video_mem_peak_mib` / `texture_mem_mib` / `buffer_mem_mib` | `RENDER_VIDEO_MEM_USED` / `RENDER_TEXTURE_MEM_USED` / `RENDER_BUFFER_MEM_USED` (최대) | MiB | PerfSampler | ✘ |
| `rss_peak_mib` / `rss_med_mib` | 프로세스 상주 메모리, 1 s 간격 바깥 표본의 최대·중앙값. macOS·Linux `ps -o rss= -p <pid>`(KiB), Linux 보조 `/proc/<pid>/status`의 `VmRSS`·`VmHWM`, Windows `(Get-Process -Id <pid>).WorkingSet64` · `PeakWorkingSet64` | MiB | OS 샘플러(§2.3) | ✔ |
| `footprint_mib` / `footprint_peak_mib`(v0.6.1 — Queen D-131) | 프로세스가 **혼자 쥔 메모리**(압축 · 스왑으로 내보낸 몫 포함) — 1 s(macOS는 15 s까지 허용) 간격 바깥 표본. macOS `footprint -p <pid>`의 phys_footprint, Windows `(Get-Process -Id <pid>).PrivateMemorySize64`(Private Bytes), Linux `/proc/<pid>/status`의 `RssAnon + VmSwap`. **까닭**: macOS RSS는 메모리 압축 · 스왑된 몫을 빼서 압박이 생기면 **떨어진다**(P7-L M4 soak 시험 운전 — 같은 순간 RSS 252 MiB · phys_footprint 902 MB, BUG-0094) — 누수 추세를 가린다. Windows `WorkingSet64`도 OS가 잘라 낸다(추정) | MiB | OS 샘플러(§2.3) | ✔ |
| `node_count` / `object_count` / `resource_count` / `orphan_nodes` | `OBJECT_NODE_COUNT` / `OBJECT_COUNT` / `OBJECT_RESOURCE_COUNT` / `OBJECT_ORPHAN_NODE_COUNT` (B5-E2) | 개 | PerfSampler·누수 테스트 | ✔ |
| `boot_to_menu_ms` | **바깥 시계**: 런처가 프로세스를 만들기 직전 시각 → 표준 출력에 `BOKO_MARK menu_interactive` 줄이 나온 시각. 표식은 메인 메뉴가 `setup()`을 끝내고 입력 처리를 켠 뒤 **첫 프레임이 그려진 다음 프레임**(`RenderingServer.frame_post_draw` 1회 뒤)에 1회 출력한다 | ms | 런처(§2.3) + 표식 | ✔(렌더 제외 시간만) |
| `boot_to_menu_internal_ms` | 같은 표식 줄에 실린 `Time.get_ticks_msec()` 값(엔진 시작 기준 — B5-E5처럼 프로세스 생성 일부가 빠짐) | ms | 표식 | ✔ |
| 냉시작 / 온시작 | 냉 = 사용자 데이터 폴더의 셰이더 캐시를 지운 뒤(또는 새 `user://` 프로필) 첫 실행 · 온 = 같은 조건 바로 다음 실행. 각각 따로 5회 | — | 런처 | — |
| `world_enter_ms` | 월드맵에서 섬을 고른 입력(GameManager `enter_world` 호출) → 허브 씬이 트리에 붙고 **PlayerController 입력이 켜진 뒤 첫 프레임** 표식 `BOKO_MARK hub_interactive world=<id>` | ms | 표식(엔진 안 시계 차이) | ✔(렌더 제외) |
| `stage_enter_ms` | 미션 수락(`enter_stage`) → 퍼즐 화면 첫 입력 가능 프레임 `BOKO_MARK puzzle_interactive stage=<id>` | ms | 표식 | ✔ |
| `stage_exit_ms` | 퍼즐에서 허브 복귀 요청 → `hub_interactive` | ms | 표식 | ✔ |
| `*_delta` | 같은 화면·같은 상태 검사점(예: 월드맵 idle)에서 잰 `node_count`·`object_count`·`resource_count`·`static_mem_mib`·`rss_mib`의 (현재 − 기준 검사점) 차이 | 개 / MiB | 누수 테스트·PT-05 | ✔ |
| `vm_us_per_step` | `HeadlessRunner`로 고정 프로그램 묶음을 돌린 총 CPU 시간 / 총 VM 단계 수(CODING_ENGINE §5.12 방식) | µs | 마이크로 벤치 | ✔ |
| `module_discover_ms` | BokoLog `perf` 범주 `module.discover_ms`(MODULE_SYSTEM §11.1) | ms | BokoLog | ✔ |
| **CPU/GPU 사용량** (원문 §10 핵심 목표 「CPU/GPU 사용량 모니터링」, REQ-PERF-009 — 수정 라운드 1, 측정법·쓰임은 §1.3) | | | | |
| `cpu_process_ms_1s` | **프로세스 CPU 시간**: `Performance.get_monitor(Performance.TIME_PROCESS) × 1000`. 엔진 정의 "한 프레임을 끝내는 데 걸린 시간"이지만 **약 1초마다 갱신되는 구간 대표값**(F4-E3 — 최대값 성격으로 추정, Phase 2 확인) → 1 s마다 표본, 보고는 중앙값·최대. 프레임 평균으로 쓰지 않는다 | ms | PerfSampler | ✘(창 모드 기준) |
| `cpu_physics_ms_1s` | **물리 CPU 시간**: `Performance.TIME_PHYSICS_PROCESS × 1000`, 위와 같은 표본 규칙 | ms | PerfSampler | ✘ |
| `cpu_script_ms` (+ `vm_sim_ms`·`player_ms`·`editor_ms`·`hook_ms`) | **스크립트 CPU 시간**(프레임별): PerfSampler 계측 구간 합 — presentation이 프레임마다 부르는 BoKo 스크립트 진입점을 `Time.get_ticks_usec()`로 감싼 시간. `vm_sim_ms` = 퍼즐 화면이 부르는 `ExecutionController.tick()` 한 번(VM + BoardSimulation + 디스패치), `player_ms` = 탐험 PlayerController 물리 처리(v0.5 — P2 구현: `PlayerController.script_timer`가 물리 처리 한 번의 µs를 넘기고 WorldHubController가 `PerfSampler.add_script_usec(&"player", usec)`로 잇는다 — 셸은 디버그 오버레이의 표본기(SceneManager args `perf_sampler`), 벤치는 실행기의 표본기, P2-D N-D11), `editor_ms` = 블록 편집기 끌기·배치 갱신, `hook_ms` = HookHost 훅 호출(HookHost 시간 제한과 같은 지점). 감싸기는 **호출하는 presentation 쪽**에서만(application·domain에 시계를 넣지 않음 — DT-1). 엔진·애드온 내부 함수별 시간은 에디터 프로파일러(T-7)가 맡는다 | ms | PerfSampler | ✘(headless는 `vm_us_per_step`만) |
| `cpu_render_ms` | **렌더 CPU 시간**(프레임별): Σ(그려지는 뷰포트 v) `RenderingServer.viewport_get_measured_render_time_cpu(v)` + `RenderingServer.get_frame_setup_time_cpu()` — 공식 문서의 "장면 렌더 CPU 시간 전체" 합산법(스크립트 `_process`는 들어가지 않음). 측정 켜기 `RenderingServer.viewport_set_measure_render_time(v.get_viewport_rid(), true)`를 루트 뷰포트·퍼즐 SubViewport(D-037)·그 밖의 SubViewport에 | ms | PerfSampler | ✘(F4-E7: 0) |
| `gpu_render_ms` · `gpu_timer_supported` | **GPU 시간**(프레임별): Σ(그려지는 뷰포트 v) `RenderingServer.viewport_get_measured_render_time_gpu(v)`. 측정 창 전체에서 값이 모두 0이면 `gpu_timer_supported = false`이고 요약은 **"미지원"**(0이라고 쓰지 않음). F4-E1: macOS M4 Compatibility에서 0 — Windows·Linux opengl3는 Phase 2 실측 예정. vsync·프레임 제한 때 GPU 절전으로 값이 커질 수 있다(공식 문서 주의) → 여유 측정(vsync 끔)에서도 기록 | ms | PerfSampler | ✘ |
| `proc_cpu_pct` / `proc_cpu_pct_norm` | **OS 수준 프로세스 CPU 사용률**: 1 s 간격 바깥 표본의 Δ(프로세스 누적 CPU 시간 user+sys) / Δ(벽시계) × 100(코어 1개 = 100 %). `_norm` = ÷ 논리 코어 수. macOS·Linux `ps -o time= -p <pid>`(F4-E4), Linux 보조 `/proc/<pid>/stat`의 utime+stime ÷ `getconf CLK_TCK`, Windows `(Get-Process -Id <pid>).TotalProcessorTime`(Phase 2 실측 예정). macOS `%cpu` 열은 감쇠 평균이라 참고만 | % | OS 샘플러(§2.3) | ✔ |
| `gpu_util_pct` | **OS 수준 GPU 사용률**(보조, `gpu_timer_supported = false`일 때 GPU 쪽 대체 지표): macOS `ioreg -r -d 1 -w 0 -c IOAccelerator`의 `"Device Utilization %"`(시스템 전체 — F4-E5), Windows `Get-Counter '\GPU Engine(pid_<pid>_*engtype_3D)\Utilization Percentage'` 합(프로세스별 — Phase 2 실측 예정), Linux AMD `/sys/class/drm/card*/device/gpu_busy_percent`·Intel `intel_gpu_top -J`(권한이 없으면 "미측정"). 시스템 전체 값은 MC-1(다른 Godot 0)·MC-2(부하 통제) 아래에서만 의미가 있다(그 밖 실행은 요약에서 "미측정"). **v0.5(P2 수정 라운드 B-02·N-FX2-01) 샘플러가 0을 내면 값이 아니다**: 측정 창 표본의 0이 25 % 넘거나 3번 이상 연속이면 그 실행은 "미측정(샘플러 0)"(문턱은 M4 첫 측정 실측 — 정상 실행 0 비율 0~14 %·연속 최대 2, 불량 48~97 %·연속 3~28 — 추정, Windows 실측 뒤 조정), 한 설정의 실행 중 하나라도 무효면 그 설정 칸은 "미측정(무효 k/n)"(`tools/development/summarize_bench.py` `GPU_ZERO_SHARE_MAX`·`GPU_ZERO_RUN_MAX`) | % | OS 샘플러 | ✔ |
| `gpu_bound_sweep` | **GPU 한계 판단**(PT-06 절차): 여유 측정(vsync 끔)에서 3D 해상도 배율(`scaling_3d_scale`/퍼즐 `render_scale`) 1.0 → 0.75 → 0.5로 낮출 때 `frame_ms_p50` 감소율. 감소율 ≥ 25 %면 "GPU(픽셀) 한계 가능성 높음", ≤ 5 %면 "CPU 한계"(경계는 추정 — 첫 측정 뒤 조정) | % | 판정 스크립트 | ✘ |

### 1.3 CPU/GPU 사용량 모니터링 — 원문 §10 핵심 목표 10 · §13 P7 「CPU/GPU 프로파일링」 (REQ-PERF-009·017, 수정 라운드 1 Queen QD-2)

원문은 "CPU/GPU 사용량 모니터링"을 요구한다. 프레임 시간·draw call은 결과(얼마나 느린가)이고, **CPU와 GPU 중 어디가 얼마나 쓰였는가**는 따로 재야 한다(R2-001 — v0.1은 이것을 프레임 시간·draw call로 조용히 바꿨다). 그래서 아래 묶음을 **축소 없이** 재고, 개발용 성능 오버레이와 벤치 보고서에 **둘 다** 낸다. 지표 정의는 §1.2가 정본.

| 묶음 | 지표 | 어디서 재나 | 오버레이(디버그 빌드) | 벤치 결과·보고서 |
|---|---|---|---|---|
| ① CPU 시간 | `cpu_process_ms_1s`(프로세스) · `cpu_physics_ms_1s`(물리) · `cpu_script_ms`(스크립트 — `vm_sim_ms`·`player_ms`·`editor_ms`·`hook_ms`) · `cpu_render_ms`(렌더 CPU) | 엔진 안 PerfSampler(`Performance`·`RenderingServer`·계측 구간) | ✔ 4행(ms) | ✔ `samples[]` + 요약(중앙값·p95·최대) |
| ② GPU 시간 | `gpu_render_ms`(+ `gpu_timer_supported`) | 엔진 안 PerfSampler(`RenderingServer.viewport_get_measured_render_time_gpu`) | ✔ 1행 — 미지원이면 "GPU 타이머 미지원(이 렌더러·드라이버)" | ✔ + 미지원이면 대체 지표 ④⑤ |
| ③ OS 수준 프로세스 CPU % | `proc_cpu_pct`·`proc_cpu_pct_norm` | 엔진 **밖** OS 샘플러(런처 `run_bench`) | ✘ — 게임 안에서 외부 명령을 실행할 수 없다(`OS.execute` 금지 — ARCHITECTURE §2.4 R-12). 오버레이에는 "OS CPU %는 벤치 보고서" 안내만 | ✔ `cpu.csv` + 요약 |
| ④ OS 수준 GPU 사용률(보조·대체) | `gpu_util_pct` | 엔진 밖 OS 샘플러 | ✘(③과 같은 이유) | ✔ `gpu_util.csv` + 요약 |
| ⑤ GPU 한계 판단(대체) | `gpu_bound_sweep` | 판정 스크립트(PT-06 해상도 스윕) | ✘ | ✔ PT-06 표 |

**측정 방법** (Godot 4.7.2 API — 이름은 이 바이너리의 클래스 목록과 4.7 공식 문서로 확인, F4-E1~E7)

1. PerfSampler(T-1)는 측정 시작 때 그려질 모든 뷰포트에 `RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)`를 켜고(루트 + 퍼즐 SubViewport + 월드맵 썸네일 등 — 목록은 화면이 PerfSampler에 등록), 프레임마다 `viewport_get_measured_render_time_cpu/gpu(rid)`와 `get_frame_setup_time_cpu()`를 읽어 합한다. 측정 켜기 자체의 비용은 BENCH-00 기준선에 포함해 보고한다.
2. `Performance.TIME_PROCESS`·`TIME_PHYSICS_PROCESS`는 1 s마다 표본(F4-E3 — 1초 갱신). `cpu_script_ms`는 계측 구간(`PerfScope` — presentation 내부 도우미, 제안)이 프레임마다 합을 낸다.
3. OS 샘플러(T-4)는 RSS와 같은 1 s 주기로 `proc_cpu_pct`·`gpu_util_pct`를 바깥에서 잰다(§2.3 4단계).
4. 렌더 지표는 **창 모드에서만**(headless는 0 — F4-E7·B5-E1). CPU 마이크로 벤치(`vm_us_per_step`)만 headless 허용.
5. **GPU 타이머가 안 되는 기기·렌더러**(현재 확인: macOS M4 opengl3·ANGLE): `gpu_render_ms`를 "미지원"으로 적고 ④ `gpu_util_pct` + ⑤ `gpu_bound_sweep`으로 GPU 사용을 본다. 원문 「GPU 사용량 모니터링」을 다른 지표로 재는 것이므로 **Phase 2 보고서에 실측 사실을 남기고 원문 대비 변경으로 사용자 확인을 받는다**(U-PP-13, PRD REQ-PERF-009 — 승인 전에 GPU 행을 조용히 빼지 않는다). Windows·Linux 네이티브 opengl3에서 GPU 타이머가 되는지는 **Phase 2 실측 예정**(그 OS 기기가 없으면 P8 — 엔진 소스상 데스크톱 GL에서는 타임스탬프 질의를 낸다, F4-E1).

**개발용 성능 오버레이**(T-10, 디버그 빌드만 — `presentation/app/debug/`, `DebugRoot` 자식): FPS · 프레임 ms(p50·최근 최대) · **CPU: 프로세스 / 물리 / 스크립트(VM·플레이어·편집기·훅) / 렌더 ms** · **GPU: 렌더 ms 또는 "미지원"** · draw call · 정적/비디오 메모리 · 노드 수 · VM 단계/프레임. **v0.5(Queen Q-C1 — P2-C N-C04, ARCHITECTURE §4.1·§7.1·ADR-0026 정정 줄과 맞춤)**: 릴리스 빌드에는 오버레이가 없다. 벤치 빌드(셸 프로필 `bench`)에는 F3 확인용으로 붙지만 **벤치 실행기는 측정 중 오버레이를 만들지 않는다**(측정 값은 결과 파일만). 붙는 프로필 = `debug`·`dev_scene`·`bench`(`PerfOverlay.create_if_allowed` — `presentation/app/debug/perf_overlay.gd`), F3는 셸 InputManager가 받아 App이 `toggle()`을 부른다(한 곳 처리). 자동 검사: TEST_PLAN PB-T08(결과 파일 필드)·PB-T09(오버레이 행 + App 조립 경로에서 release·test는 오버레이 없음 — E-6).

**예산(경고 — §5.8 규칙, 모두 추정)**: RD-LOW `low` 30 FPS(33.3 ms) 기준 `cpu_script_ms` p95 ≤ 8 ms(§5.1과 같은 값), `vm_sim_ms` p95 ≤ 2.0 ms(§5.7), `cpu_render_ms` p95 ≤ 12 ms, `gpu_render_ms` p95 ≤ 25 ms(지원될 때, 여유 측정 값), `proc_cpu_pct_norm` 중앙값 ≤ 70 %(아이 PC에서 다른 프로그램·발열 여유). P7에서 기준 기기 측정으로 확정한다(REQ-PERF-015). **v0.6.6 — 확정(D-157)**: `cpu_script_ms` · `cpu_render_ms` · `gpu_render_ms` · `proc_cpu_pct_norm` = 실패 기준(저사양 기준선 달성 — 값 그대로), `vm_sim_ms` = 경고 그대로(보류 — M4 마지막 빌드 2.11 > 2). 행마다 근거 · 확정 값 · 이력은 §5.8 확정 표.

**게이트 연결**

| Phase | 무엇을 | 게이트 / 판정 |
|---|---|---|
| P2 | 오버레이 구현(CPU·GPU 행) + PB-T08·T09 + 첫 측정(시험 허브, BENCH-02 축약)의 CPU/GPU 표 + GPU 타이머 지원 여부 실측 | TEST_PLAN §6.2 (P2 목표) REQ-PERF-009 행, REQ-PROC-124 「성능 측정 완료」(보고형 — 기록에 CPU/GPU 표 포함) |
| P3 | BENCH-01·09에서 `vm_sim_ms`·`cpu_render_ms`(SubViewport 포함)·GPU 값 — PT-AB A/B 비교의 원인 해석 | P3 보고 필수 PT-AB(TEST_PLAN §6.2·§6.4) |
| P7 | **PT-06**(§8): 대표 장면별 CPU/GPU 프로파일 + 병목 목록 | TEST_PLAN §6.2 (P7 목표) REQ-PERF-017, REQ-PROC-172 원인 칸, REQ-PROC-174 보고 표 |

---

## 2. 측정 도구와 계측 지점

### 2.1 도구 목록

| # | 도구 | 위치 (제안) | 무엇을 | 어디서 | 비고 |
|---|---|---|---|---|---|
| T-1 | **PerfSampler** (엔진 안 표본기) | `presentation/app/perf/perf_sampler.gd`(v0.5 — P2 구현 위치, P2-C N-C01. 엔진 읽기 경계 `PerfSource`(@abstract)·실물 `GodotPerfSource`·품질 적용 `QualityPresets`도 같은 폴더, 시험 대역 `tests/support/fake_perf_source.gd`) (RefCounted — 디버그 오버레이 또는 벤치 실행기가 `_process`에서 구동) — 처음 제안 위치 `presentation/app/debug/`(ARCHITECTURE v0.3 §7.1·§10.1, AP-PP-1)에는 오버레이만 둔다 | 프레임 시간 배열, 30프레임마다 `Performance` 모니터 표본, **CPU/GPU 시간**(§1.3 — 프레임마다 `RenderingServer` 뷰포트 렌더 시간 CPU/GPU, 1 s마다 `TIME_PROCESS`·`TIME_PHYSICS_PROCESS`, 계측 구간 `cpu_script_ms`), 측정 창 관리(워밍업 → 측정 → JSON 저장) | 벤치 빌드·디버그 빌드 | 릴리스 빌드에서는 생성하지 않는다(벤치 빌드만 — §2.2) |
| T-2 | **표식 줄(perf marks)** `BOKO_MARK <name> t=<ticks_ms> [k=v…]` | `BokoLog` `perf` 범주가 표준 출력에도 쓴다 | 부팅·월드 진입·스테이지 진입·복귀 시각, 모듈 발견 시간 | **모든 빌드**(릴리스 포함), 사용자 인수 `--perf-marks`가 있을 때만 표준 출력 | 동작을 바꾸지 않고 줄만 찍으므로 릴리스에 둬도 안전(제안 AP-PP-2 — MODULE_SYSTEM §8.1의 "릴리스는 개발 인수 무시" 규칙의 예외로 등록). **v0.6.0(Queen D-127 Q-PB-6)**: 릴리스 빌드 표식은 **미룬다**(P8 — 제품이 아직 이 줄을 내지 않는다). P7 초기 로딩 판정 = 벤치 빌드 BENCH-08 `bench_boot` 값(§2.2). **v0.6.7(P8 — Queen D-166 결정 2)**: 제품 릴리스 표식(`--perf-marks`를 릴리스 빌드에서 켜기)은 **만들지 않는다** — 넣으면 Core 변경이라 판(0.3.4 동결 — MODULE_SYSTEM §10.3 Phase 8 줄)과 패키지가 바뀐다. 릴리스 스모크(TEST_PLAN §6.2 REQ-PROC-182 ⓐ)는 출시 바이트를 그대로 두고 `override.cfg` 자동 실행 하네스로 부팅해 **로그 파일**(모듈 적재 · 격리 · 부팅 끝 줄 · 오류 줄)을 읽는다. 이 줄은 표식이 아니고 시간 판정에 쓰지 않는다 |
| T-3 | **벤치 씬** | `tests/performance/bench/*.tscn` + 고정 견본 `tests/performance/fixtures/` | §7 BENCH-01~08 | 창 모드 | 결정적 대본(카메라·캐릭터 경로 고정) |
| T-4 | **런처·OS 샘플러** | `tests/performance/launcher/run_bench.sh` / `run_bench.ps1` / `run_bench.cmd`(v0.5 — Queen Q-C4, P2-C N-C12: `tools/**`는 벤치 내보내기에서 빠지므로 `tests/performance/`에 두고 빌드 스크립트 `tools/development/build_windows_bench.sh`가 실행 파일 옆에 복사) + 측정 행렬 `run_matrix.sh`(같은 폴더 — 계약 반복 수, §2.3) | 프로세스 실행, 바깥 시계(부팅 시간), 1 s 간격 RSS·**프로세스 CPU 시간(`proc_cpu_pct`)·GPU 사용률(`gpu_util_pct`)** 표본, 결과 폴더 정리, 외부 타임아웃 | 기기 쪽 | 기준 기기에는 **내보낸 벤치 빌드 + 이 스크립트 하나**만 필요(Python·Godot 에디터 불필요) |
| T-5 | **판정 스크립트** | `tools/performance/judge_perf.py` (Python 3 표준 라이브러리만, `python3 -I`) — v0.5: **아직 없다**(첫 판정 PT-01 = P4). P2에는 요약 도구 `tools/development/summarize_bench.py`(세션 → `summary.json`·`runs_reduced.json`·`tables.md` + "측정 품질 점검(자동)" — 편차·반복 수 미달·GPU 사용률 무효·부하 통제 실패를 설정마다 센다. 판정은 하지 않는다)가 있다. **v0.6.0**: `pt01`(P4~) + **`pt03` · `pt04` · `pt05` · `pt06`**(P7 — 입출력 계약 §8 머리, 구현 단계 1 P7-L) | `boko.perf_result` JSON 모아 지표 계산(백분위·1 % low·기울기)·예산 대조·보고서 표 생성 | 개발 머신 | 기기에서 가져온 결과 폴더를 입력으로 |
| T-6 | **VM 마이크로 벤치** | `tests/performance/test_vm_step_cost.gd` | `vm_us_per_step`, `frame_step_budget` 조정 근거(U-CE-06) | headless(CPU만) | 기준 기기에서도 실행 가능하도록 벤치 빌드에 포함 |
| T-7 | **Godot 에디터 프로파일러·모니터** | 에디터 원격 디버거 | 함수별 CPU 시간, 물리·스크립트 시간, 비주얼 프로파일러(GPU 패스별 — Compatibility·macOS에서는 GPU 값이 0일 수 있다: F4-E1과 같은 타이머를 쓴다고 추정, Phase 2 확인) | P7 프로파일링(수동, PT-06) | 결과는 스크린샷 + 병목 목록으로 기록(PERF-017) |
| T-8 | `--benchmark-file` (B5-E4) | 에디터 바이너리 전용 | 시작 단계별 시간 | 개발 머신 | 릴리스 빌드에는 없음 → 초기 로딩 판정에는 T-2·T-4(v0.6.0: P7은 벤치 빌드 `bench_boot` + T-4 — §2.2) |
| T-9 | `--gpu-profile` (B5-E7) | — | 프레임에서 GPU 시간이 큰 작업 출력 | 창 모드 | **Compatibility에서는 값 없음**(F4-E6: 출력 "GPU PROFILE (total 0.0ms)", macOS M4) — Windows·Linux opengl3에서 값이 나오는지 Phase 2 실측 예정, 안 나오면 GPU 병목 조사는 `gpu_bound_sweep`·`gpu_util_pct`(§1.3) |
| T-10 | 개발용 성능 오버레이(REQ-PERF-009) | `presentation/app/debug/perf_overlay.gd`(`PerfOverlay`) — `DebugRoot` 자식(ARCHITECTURE §7.1·§4.1 — v0.5: 디버그·`dev_scene`·벤치 프로필, §1.3) | FPS·프레임 ms · **CPU 시간(프로세스·물리·스크립트·렌더 ms)** · **GPU 시간(렌더 ms 또는 "미지원")** · draw call·정적/비디오 메모리·노드 수·VM 단계/프레임(§1.3 표 — OS 수준 CPU %·GPU 사용률은 엔진 밖이라 벤치 보고서에만) | 디버그·벤치 빌드 | F3 키로 켜고 끔(셸 InputManager `debug_overlay` → App이 `toggle()` — ARCHITECTURE §4.1). 검사 TEST_PLAN PB-T09 |

### 2.2 빌드 종류 — 무엇으로 잰 값을 판정에 쓰나

| 빌드 | 만드는 법 | 판정에 쓰나 |
|---|---|---|
| 에디터 바이너리(`godot --path .`) | 개발 중 | **쓰지 않는다**(참고값). 에디터 빌드는 디버그 코드·`assert`가 남아 있다(TECH_SPIKE §2.2 f) |
| 디버그 내보내기 | `--export-debug` | 쓰지 않는다 |
| **벤치 빌드** | 내보내기 프리셋 `bench_<os>`(이름 `bench_windows`·`bench_linux`·`bench_macos` — ARCHITECTURE v0.3 §10.2와 같음 확인, AP-PP-5·U-PP-12 반영됨): **릴리스 템플릿** + 사용자 기능 태그 `bench` + `tests/performance/**` 포함(나머지 `tests/**`·`tools/**`는 제외). `OS.has_feature("bench")`일 때만 PerfSampler·벤치 씬 경로가 켜진다(v0.5 — 셸 프로필 `bench` = `CompositionRoot.build_profile()`, ARCHITECTURE §4.1). **시작 씬 = 실행 파일 옆 `override.cfg`**(`application/run/main_scene` = `tests/performance/bench/bench_runner.tscn` — 공식 릴리스 템플릿은 `--main-pack`·명령줄 씬 경로를 거부한다: `disable_path_overrides`, P2-C N-C03 실측. Queen Q-C2: P2는 `override.cfg` 유지, `project.godot` 기능 태그 덮어쓰기는 P8에 재검토). `--bench` 인수가 없으면 실행기가 보통 게임 부팅(`main.tscn`)으로 넘긴다. 빌드 출처는 빌드 스크립트가 쓰는 `build_info.json`(커밋·dirty·파일별 SHA-256 — §7.2 `build.source`) | **판정에 쓴다**(FPS·메모리·전환 시간) |
| 릴리스 빌드 | `--export-release` | 부팅 시간(T-2 표식 + T-4 바깥 시계)과 RSS만 확인 — 벤치 빌드와 차이가 5 % 넘으면 벤치 빌드 결과를 쓰지 않고 원인 조사. **v0.6.0(Queen D-127 Q-PB-6 · 단계 0 계약 목록 5)**: 벤치 빌드가 이미 **릴리스 템플릿 + `bench` 태그**라 **P7 초기 로딩 판정 = 벤치 빌드 BENCH-08 `bench_boot` 값**(`boot_ms` · `engine_ms_at_menu` + 런처 바깥 시계 — §7.1). 릴리스 빌드 대조(5 %)는 T-2 릴리스 표식과 함께 미룬다(§10.1 P8 행). **v0.6.7(P8)**: 릴리스 표식은 만들지 않으므로(T-2 행) 5 % 대조는 **판정하지 않는다** — 맥에서 릴리스 앱의 부팅 시간(바깥 시계)과 RSS를 재면 "M4 참고 — 기준 기기 아님"으로만 적는다(판정 값 칸 없음) |

> 벤치 빌드에만 있는 코드(PerfSampler·대본)는 측정 대상 장면에 노드 1개·프레임당 수 µs를 더한다(추정). 이 비용을 측정해 보고서에 적는다(BENCH-00 "빈 대본" 기준선).

### 2.3 바깥 측정 — RSS와 바깥 시계

```text
run_bench.sh <build_dir> <bench_id> <rep> <out_dir>      # macOS·Linux
run_bench.ps1 -Build <dir> -Bench <id> -Rep <n> -Out <dir>  # Windows

1) 측정 조건 확인·기록(v0.5 — P2 수정 라운드 E-7·B-10·N-D13): 시스템 부하(v0.5.1 — macOS·Windows: 10 s 평균 CPU 사용률, Linux: 1분 load — MC-2), 다른 Godot·BoKo **실행 파일** 수
   (실행 파일 이름 — 명령줄 아님: 저장소 경로 …/Boko/…가 든 셸을 세지 않게), 전원(AC/배터리), 화면 해상도·주사율, OS 버전
   → MC-1·MC-2가 맞을 때까지 10 s마다 다시 보며 최대 5분 기다림 → conditions.json(`mc1_ok`·`load_control_failed`·`mc_waited_s`·`logical_cpus`)
   MC-1이 끝까지 안 맞으면 측정 시작 안 함(skipped.json `result: SKIPPED`), MC-2만 안 맞으면 측정하되 `load_control_failed: true`(§3.1)
2) t_launch = 단조 시계(ms)  →  실행:  <BoKo 실행 파일> --fullscreen|--windowed --resolution WxH -- --perf-marks --bench=<bench_id> --bench-out=<out_dir>/<run_id>.json
3) 표준 출력을 한 줄씩 읽어 BOKO_MARK 줄마다 (바깥 시각 − t_launch)를 marks.jsonl에 기록
4) 1 s마다 RSS 표본 → rss.csv  (macOS/Linux: ps -o rss= -p PID · Windows: Get-Process -Id PID 의 WorkingSet64, 끝에 PeakWorkingSet64)
   + (v0.6.1 — D-131) 같은 표본에 footprint_kib 열(macOS footprint -p PID phys_footprint — 느리면 15 s마다 · Windows PrivateMemorySize64 · Linux RssAnon+VmSwap)
4b) 같은 1 s마다 CPU·GPU 사용 표본 → cpu.csv(t_s, proc_cpu_time_s, proc_cpu_pct) · gpu_util.csv(t_s, gpu_util_pct, scope=process|system)
    CPU: macOS/Linux "ps -o time= -p PID" 차분, Linux 보조 /proc/PID/stat · Windows (Get-Process -Id PID).TotalProcessorTime 차분
    GPU: macOS ioreg IOAccelerator "Device Utilization %"(system) · Windows Get-Counter GPU Engine pid_PID *engtype_3D(process)
         · Linux gpu_busy_percent / intel_gpu_top(없으면 생략, 보고서에 "미측정")
5) 외부 타임아웃(벤치별 §7 표) 넘으면 강제 종료 → 결과 "TIMEOUT"(실패)
6) 끝나면 PerfSampler JSON + marks.jsonl + rss.csv + conditions.json + stdout.log 를 한 폴더로
```

- **v0.5 실제 런처(P2)**: `tests/performance/launcher/run_bench.sh`(macOS·Linux)·`run_bench.ps1`(Windows — 같은 논리, 이 Mac에 PowerShell이 없어 **첫 Windows 실행이 첫 시험**)·`run_bench.cmd`. 더한 인수: `--scene res://…`(BENCH-02 실제 장면 — 예 `res://tests/performance/bench/bench_hub.tscn`) · `--render-scale` · `--tag`(sh) · `--home`(측정 전용 사용자 폴더 — MC-7, 냉시작 = 새 폴더) · `--mc-wait`·`--mc-poll`·`--load-max` · `--pause-s` · `--commit`·`--dirty`(빌드 출처 덮어쓰기) · `--check-conditions`. `--plan full` = (BENCH-00 · BENCH-02 허브 실제 장면 · BENCH-01 · BENCH-02 대리 번갈아) × 5 + BENCH-02 허브 여유 측정 3회 = 23회, `quick` = 각 1회(반복 수 미달 — 요약이 표시). **계약 반복 수를 다 도는 측정 행렬** = `run_matrix.sh`(냉/온시작 각 5 · 실사용 5 · 여유 3 · 배율 스윕 3 — 기본 146회, 설정을 번갈아(MC-4), `plan.json`·`--resume`·`--dry-run`. 허브 여유 측정은 `--render-scale 1.0`을 **명시**한다 — low 품질 기본 배율이 0.75라 명시하지 않으면 PT-06 ② 스윕의 1.0 기준점이 0.75가 된다, N-FX2-05). 요약 `python3 -I tools/development/summarize_bench.py <세션> <출력>`(T-5 행).
- **v0.5.2 런처 인수·조건 칸 정리(Queen D-058 — P3-D 요청 4, P3-M이 더한 것 포함)**: MC-2 = `run_bench.sh`·`run_matrix.sh` `--cpu-max-pct`(기본 15)·`--cpu-sample-s`(기본 10 — macOS `iostat` 10 s 평균), Linux는 `--load-max`(1.0). 시험 전용 덮어쓰기 `--cpu-override`·`--load-override`·`--mc2-metric`·`--process-list-file`(측정에 쓰지 않음). Windows `run_bench.ps1 -LoadMaxPct 15 -McWaitS 300 -McPollS 10`. **conditions.json MC-2 칸**: macOS·Linux(`run_bench.sh`) `mc2_metric`(`cpu_pct_10s` | `load_1m`) — macOS `cpu_load_pct_10s_before`·`load_max_pct`·`cpu_sample_s`(+ 기록만 `load_avg_1m_record` — 판정 안 함) · Linux `load_avg_1m_before`·`load_max` / Windows(`run_bench.ps1` — `mc2_metric` 칸 없이 늘 CPU 10 s) `cpu_load_pct_10s_before`·`load_max_pct`·`load_ok`. 요약 도구는 `cpu_load_pct_10s_before` ≤ 15를 읽는다. **P3 퍼즐 측정(P3-M)**: `run_bench.sh --layout A|B --puzzle-mode run|edit` · `run_matrix.sh --plan p2|p3 [--reps-ab --ab-modes --ab-measurements --windows --qualities]` · `run_bench.ps1 -Plan all|p2|p3` · 실행기 인수 `--layout=`·`--puzzle-mode=`·`--puzzle-program=worst|busy`(busy = 명령 없는 끝나지 않는 반복 — VM 프레임 비용 측정용)·`--screenshot=` · 결과 `frames_drawn`(측정 창 동안 창이 실제로 그린 프레임 — 요약이 90 % 아래를 "창 그리기 부족"(판정 무효)으로 센다, 잠긴 화면 확인). **Windows 기다림 주기**: `run_bench.ps1`은 표본 10 s + 쉼 `McPollS` 10 s = 주기 20 s로 §3.1 "10 s마다"와 다르다 — Queen D-065 Q18 (b): 이미 만든 Windows zip을 다시 만들지 않게 그대로, P7 RD-LOW 측정 전에 함께 고친다(macOS `run_bench.sh`는 잰 10 s를 쉼에서 빼 주기 10 s).
- macOS에는 `timeout` 명령이 없다(TECH_SPIKE §1) → 스파이크의 perl 래퍼(`spike/tools/to`)를 `tools/performance/`·`tools/ci/`에 옮겨 쓴다(TEST_PLAN §4).
- Windows의 `WorkingSet64`는 RSS와 정의가 조금 다르다(공유 페이지 포함 방식 — 추정). 플랫폼 사이 메모리 비교는 하지 않고, **같은 플랫폼 안의 추세·한도 판정**에만 쓴다.
- **v0.6.0 — Windows 기다림 주기 10 s(Queen D-127 · D-065 Q18 (b) 이행, 구현 단계 1 P7-K)**: `run_bench.ps1`도 잰 10 s 표본을 쉼에서 빼 **주기 10 s**로 고친다(§3.1 MC-1 · MC-2 "10 s마다"와 같게 — macOS `run_bench.sh`와 같은 꼴). 기준 기기에 줄 새 zip은 이 고침 뒤에만 만든다.

### 2.4 측정 계획 `smoke` · `p7` · `soak` · `compat` (v0.6.0 — Phase 7, Queen D-127 Q-PB-2 · 단계 0 계약 목록 1)

기준 기기 세션(사용자 D-128 — 지시서 `docs/release/perf/RD_SESSION_GUIDE.md`)과 M4 리허설이 **같은 이름**의 계획을 돈다: Windows `run_bench.ps1 -Plan smoke|p7|soak|compat` · macOS · Linux `run_matrix.sh --plan smoke|p7|soak|compat`(옛 계획 `all` · `p2`~`p6`은 그대로 둔다). 계획 한 번 = 결과 폴더 하나(이름 §7.3) + `plan.json`(계획 이름 · 실행 목록 · 반복 수). 구현 = 단계 1 P7-K. 아래 반복 수 · 시간은 **추정**이다 — 맥 리허설(`run_matrix.sh --plan p7`) 실측으로 이 표를 고친다(반복 수 계약 §3.2는 줄이지 않는다).

| 계획 | 장면 · 반복 | 품질 · 측정 · 창 | 예상 시간(추정) | 보는 것 · 판정 |
|---|---|---|---|---|
| `smoke` | BENCH-00 · 01 · 02 · 03 · 04 · 08(온) 각 1회(워밍업 1 s + 창 5 s) + BENCH-05 1회(창 5 s — 대본 한 바퀴를 끝까지 보장하지 않는다, 한 바퀴 전체는 `p7` ⑤ — P7-K N-K-8) + **BENCH-01 카드 닫힘 1회**(v0.6.2 — D-134 Q-K-5: 카드 닫기 길이 기준 기기에서 도는지 `p7` 전에 본다) = **8번** | `low` · 실사용 · 기기 기본 해상도 전체 화면 | 10~15분 | 실행 파일이 뜨고 끝나는지 · 결과 `device.rendering_driver`(opengl3인지, 호환 경로로 떨어졌는지) · `gpu_timer_supported` · RSS 칸이 비지 않았는지(`tasklist` 지역화) · `frames_drawn` · (v0.6.2) 끝 요약 줄 `home=isolated` · `userdir=BoKo_bench`(아이 저장과 다른 폴더 — D-134 Q-K-1) · `card=ok`(카드 닫힘 실행이 카드를 실제로 닫았나 — Q-K-5). 아니면 `check=` 까닭과 함께 멈춘다(`home=shared`도 멈춤 — Q-K-6: 냉시작 측정이 무효). **판정에 쓰지 않는다**(반복 수 미달) — 이상이 보이면 세션은 기록하고 멈춘다 |
| `p7` | ① BENCH-01 · 02 · 03 · 04 실사용 5 + 여유 3(PT-04 · PT-06 ① — 설정 번갈아, MC-4). **BENCH-01은 카드 열림 실행 바로 뒤에 같은 설정의 카드 닫힘(`--card=closed`) 실행**(v0.6.2 — D-134) ② BENCH-01 · 02 여유 × 3D 배율 1.0 · 0.75 · 0.5 × 3(PT-06 ② 스윕 — 0.75 점은 ① 여유 실행을 같이 쓴다(`low` 기본 배율), P7-K N-K-3 · 카드 열림만) ③ BENCH-01 · 02 `medium` 여유 3(품질 프리셋 자료 — 참고 · 카드 열림만) ④ BENCH-09 방식 A · B 번갈아 5씩 × `low` · `medium`(PT-AB 재판정 — 여유 측정만, P7-K N-K-4 · 카드 열림 뒤 닫힘도, v0.6.2) ⑤ BENCH-05 네 월드 × 5(PT-01 · PT-02 · PT-03 월드별 — 실행마다 새 프로세스) ⑥ BENCH-08 냉 5 · 온 5(초기 로딩 — §2.2) ⑦ BENCH-05 P6 부분 `ui` · `status` 각 3(모달 열기 끊김 — §5.8, BUG-0089 전후) ⑧ 최소 창 1280×720으로 BENCH-01 · 02 실사용 3(§9 P 열 — 참고 · 카드 열림만). **모두 140번**(카드 닫힘 28번 = ① BENCH-01 8 + ④ 20 — v0.6.2, D-134 Q-K-4) | ①~⑥ `low`(RD-LOW 판정 품질 — PT-04) · 기기 기본 해상도 전체 화면(1920×1080보다 크면 1920×1080 전체 화면도 — §3.2) · ⑦ ⑧ 창 | 3~4 h(v0.6.2 추정 — P7-K) | PT-01 · 02 · 03 · 04 · 06 · PT-AB 원자료. 판정은 맥에서 `judge_perf.py`(§8). 측정 중 세션 도구 호출 0 |
| `soak` | BENCH-06 1회(§7.1 대본 — 2 h, 최소 20바퀴 — 실행기 인수 `--soak-s=7200`(초) · `--soak-laps=20`. 런처 `--soak-s`(ps1 `-SoakS`)는 시험 · 리허설 전용, v0.6.2). **스테이지 패스**(PT-02 44스테이지 메모리 — 같은 계획 + 런처 `--soak-pass stages`(ps1 `-SoakPass stages`) → 실행기 `--soak-pass=stages`, 실행 이름 조각 `soak_stages`, 외부 시간 제한 4200 s)는 M4(P7-M)에서 1회 — 기준 기기에서는 Queen이 부탁할 때만(v0.6.2 — P7-K N-K-23 · P7-L N-L07) | `low` · 실사용 · 전체 화면 | 2 h 10분 | PT-05 누수 L-1~L-6 · 안정성(§8). 절전 · 화면 보호기 · 업데이트 재부팅은 사람이 미리 끈다 |
| `compat` | 호환 그래픽 경로(`--rendering-driver opengl3_angle`)와 기본 경로(`opengl3`)를 번갈아: BENCH-08 온 1 + BENCH-01 · 02 실사용 3씩 | `low` · 전체 화면 | 20분 | 두 경로의 FPS · 오류 비교(U-PP-10 판단 자료 — 참고) + REQ-PLAT-007 구동 기록(부팅 · 퍼즐 1개 · 종료 오류 0 — 기기의 GL 판이 3.3 전용이 아니면 "근사", §4.4). 선택 계획 |

- 시간이 모자라면 계획을 나눠 다른 날 돈다 — 반복 수를 줄이지 않는다. `soak`는 2차 세션(Core 0.3.3 뒤)에 돈다(누수는 마지막 코드로 판정 — D-127) — **D-149/D-154로 하지 않음**(v0.6.5): 영향 = 기준 기기 `soak`(Windows PT-05) · `compat` 미측정 — 누수 판정은 M4 soak(macOS 몫)만, Windows 몫은 판정 불가로 남고 `compat`(ANGLE)은 Phase 8 Windows 실행 확인에서 본다.
- 계획 끝에 런처가 한 줄 요약(완료 · 실패 수 · 드라이버 · GPU 타이머 — 이름 `RD_RESULT`, 형식은 P7-K)을 낸다. 세션은 파이썬 없이 이 줄만 읽는다. **v0.6.2 — 칸 표 정본 = 지시서 `docs/release/perf/RD_SESSION_GUIDE.md` 4절**(P7-K): `plan` · `name` · `runs` · `completed` · `failed` · `skipped` · `timeout` · `missing` · `load_failed` · `driver` · `gpu_timer` · `rss` · `footprint` · `drawn` · `errors` · `home` · `userdir` · `card` · `zip` · `check`(`ok` 또는 까닭 목록 — `userdir` · `card` 포함).
- `plan.json`(v0.6.2): 계획 이름 · 실행 목록 · 반복 수 + `puzzle_cards` · `card_note` · (soak) `soak_s` · `soak_laps` · `soak_pass`.

---

## 3. 측정 규칙 — 횟수 · 중앙값 · 편차 · 부하 통제 · 판정

스파이크 교훈(F-3): 동시 부하 아래 3회 측정에서도 편차가 ±30 %였고, 1회 측정값은 반복 중앙값과 크게 달랐다. 그래서 아래 규칙을 **모든 판정용 측정**에 적용한다(ADR-0022).

### 3.1 측정 조건 (측정 전에 확인하고 `conditions.json`에 남긴다)

| # | 조건 | 기준 | 어기면 |
|---|---|---|---|
| MC-1 | 다른 Godot·BoKo 프로세스 | 0개 — v0.5: **실행 파일 이름**으로 센다(macOS·Linux `ps -A -o comm=`의 마지막 조각이 `godot*`·`boko*`, Windows `Get-Process` 이름 — 명령줄을 보는 `pgrep -f`는 저장소 경로가 든 작업 셸까지 셌다, P2-D N-D13) | 5분까지 10 s마다 다시 본 뒤에도 있으면 측정 시작 안 함(결과 `SKIPPED`) |
| MC-2 | 시스템 부하 | **macOS·Windows: 측정 전 10 s 평균 시스템 CPU 사용률 ≤ 15 %**(v0.5.1 Queen Q-M1 — macOS 1분 load average는 CPU가 대부분 놀 때도 1을 넘어 P2 측정 146회 중 한 번도 맞지 않았다, `docs/release/perf/P2_M4_2026-12-05.md`) · Linux: 1분 load average ≤ 1.0 | 기다렸다 재확인(최대 5분, 10 s마다 — CPU 사용률은 매번 10 s 평균을 다시 잰다), 그래도 높으면 결과에 "부하 통제 실패" 표시 → 판정 무효(`conditions.json` `load_control_failed: true` — 요약 도구가 설정별로 센다). 값을 못 읽으면 −1로 적고 통과로 치지 않는다 |
| MC-3 | 전원 | 노트북은 AC 전원 연결, OS 전원 모드 "균형/기본"(최고 성능 모드로 바꾸지 않는다 — 아이 집의 기본 상태를 잰다) | 기록만 하고 진행, 보고서에 표시 |
| MC-4 | 열 | 측정 사이 10 s 쉼, 같은 설정을 연달아 돌리지 않고 **설정을 번갈아**(스파이크 `bench_reps.sh` 방식) | — |
| MC-5 | 화면 | 기기 기본 해상도·주사율, 다른 창 최소화, 화면 보호기·알림 끔 | 기록 |
| MC-6 | 빌드 | §2.2 벤치 빌드, 커밋 해시·Core 버전 고정 | 다른 빌드 결과를 한 표에 섞지 않는다 |
| MC-7 | 사용자 데이터 | 측정 전용 프로필(`user://` 아래 `bench/` — 진짜 아이 저장을 건드리지 않음), 냉시작 측정 전 셰이더 캐시 삭제 | — |
| MC-8 | 네트워크 | 상관없음(게임은 오프라인 — D-023). 단 OS 업데이트·백신 검사가 도는 중이면 MC-2로 걸러진다 | — |

- **v0.6.5 — MC-2 판정 무효의 도구 몫(P7-P · D-155)**: `judge_perf.py`는 `conditions.json` `load_control_failed: true`(또는 `load_ok: false`) 실행을 `pt04`에서 무효(`invalid_runs` — 따로 `load_failed_runs`로 셈)로 빼고, `pt06`은 `gpu_util_pct` 칸에서만 뺀다. `pt01` · `pt03` · `pt05` · `pt06` 나머지 칸은 아직 빼지 않는다 — 넓힐지는 Queen 결정(P 메모). RD-LOW-01 1차 · M4 2차 `p7`은 부하 통제 실패 0이라 판정 값이 같다.
- **알려진 한계(v0.6.5 — 사용자 D-154)**: Windows 벤치 검사점의 메모리 읽기(`bench_transition.gd` — Windows는 `tasklist`를 `OS.execute`로 부르는 막히는 호출, `bench_p6.gd` `_cp()`가 구간마다 부름)가 그 바로 뒤 구간 틀을 흐린다 — RD-LOW 1차의 월드맵 위 보코 상태 열기 · 닫기 284 ~ 353 ms는 닫기(`back()`만)에도 같은 값이 나와 측정 도구 몫으로 보고 **판정 불가**로 적었다(`docs/release/perf/2026-12-20_RD-LOW-01_P7_r1.md` 2절). macOS · Linux는 `ps`라 영향이 작다. **v1.1 — 다음 저사양 측정 전에 고침**(이번에는 코드를 고치지 않고 기록만 — D-154). 고치기 전까지 Windows 결과의 검사점 바로 뒤 구간 값은 판정에 쓰지 않는다.

### 3.2 반복·워밍업·창

| 항목 | 규칙 | 근거 |
|---|---|---|
| 워밍업 | 장면 진입 후 **3 s 버림**(셰이더 첫 컴파일·캐시 채움). 워밍업 구간 최대 프레임 시간은 따로 `first_entry_hitch_ms`로 기록(아이가 실제로 겪는 끊김) | 스파이크 2 s → 셰이더 컴파일 여유를 더함(추정) |
| 측정 창 | **30 s**(BENCH-01~04). 30 FPS에서도 900프레임 → 1 % low 표본 9프레임 | 스파이크 5 s는 1 % low를 계산하기에 짧음 |
| 반복 | 설정당 **5회**, 실행마다 프로세스를 새로 띄운다 | 스파이크 3회에서 중앙값이 흔들림 |
| 대표값 | 실행별 지표를 구한 뒤 **5회 중앙값**을 대표값으로, 최소–최대를 함께 적는다 | |
| 편차 한도 | `(max − min) / median` 이 `fps_avg` 15 %, `rss_peak_mib` 10 % 이하. 넘으면 "편차 초과" → 원인(부하·열·백그라운드) 확인 후 그 설정 5회 재측정. 두 번째도 넘으면 대표값은 적되 판정은 "판정 불가(측정 불안정)" | |
| 판정 | 대표값(중앙값)이 §1.1 기준을 넘는가. **가장 나쁜 실행도 함께 보고**하고, 가장 나쁜 실행이 기준의 90 % 미만이면 "달성(불안정)"으로 표시 | |
| 실사용 측정 / 여유 측정 | **판정 = 실사용 측정**: 설정 기본값(`vsync` 켬, `max_fps` 60). **여유 측정**: `--disable-vsync --max-fps 0` — 판정에 쓰지 않고 회귀 감지·예산 비교에만 | 아이는 기본 설정으로 논다. 여유 값은 "얼마나 남았나" |
| 해상도 | 기기 기본 해상도 전체 화면. 1920×1080보다 크면 1920×1080 전체 화면도 함께 | |

- **실측 주의(v0.5 — P2-D N-D12, M4 개발 머신)**: macOS M4 벤치 빌드(opengl3 = "OpenGL API 4.1 Metal")를 창 모드 vsync 켬으로 돌리면 **빈 장면(BENCH-00)도 약 39.6 FPS**(프레임 간격 20~32 ms로 고르게 퍼짐 — 16.7 ms 계단이 아님, 화면 1920×1080@60), vsync 끔이면 같은 장면 747 FPS. 그래서 이 기기의 실사용 측정 값은 장면 비용이 아니라 **기기·드라이버의 vsync 동작이 정한 상한**이다 — 장면 비용은 여유 측정 행으로 보고, 측정 보고서에 두 표를 나눠 적는다. 판정은 기준 기기(§4)에서. 또 이 Mac에서 `--windowed --resolution 1920x1080` 창은 작업 영역에 맞춰 줄어든다(1900×920·1920×940 실측 — 결과 `settings.resolution`에 실제 크기, Queen Q-D2: 기록으로 수용).
- **회귀 비교는 같은 시각 A/B로(v0.5.7 — P6-M N-6M-09 · Queen D-122)**: M4에서는 같은 코드끼리도 몇 분 사이에 여유 틀이 12 % 흔들렸다(`docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` 4.3절). 그래서 §10.1 "10 % 넘게 나빠지면 조사"는 옛 기록의 숫자와 바로 견주지 않는다 — 10 %를 넘어 보이면 **옛 커밋 작업 트리와 지금을 같은 시각에 번갈아**(같은 화면 · 같은 창 · 같은 부하 조건) 다시 재고, 그 A/B 차로 판단한다. 원인 좁히기도 같은 꼴(커밋 사이 이등분).
- **실사용 틀 시간은 화면 주사율에 매인다(v0.5.7 — P6-M 정본 요청 8)**: M4 실사용(vsync 켬 · `max_fps` 60) 틀은 144 Hz 화면에서 ~28 ms, 60 Hz 화면에서 ~25 ms이고 16.7 · 33.3 ms가 섞인다 — 장면 비용이 아니다. 회귀 비교의 틀 비용은 **여유 측정**으로 보고, 실사용 틀은 "한 번 튀는 끊김(> 50 · > 100 ms)이 있나"를 보는 데만 쓴다. 측정 보고서에 `device.display`(해상도 · 주사율)를 적고, 측정 중 화면이 바뀐 실행은 표에서 뺀다(P6 기록 "화면 바뀜").

### 3.3 판정 값 네 가지 (ADR-0022·ADR-0023)

| 값 | 뜻 | 통과로 치나 |
|---|---|---|
| **달성** | 기준 기기(§4)의 벤치 빌드 측정 대표값이 기준을 만족, 편차 한도 안 | ✔ |
| **미달** | 같은 조건에서 기준을 못 넘음 → 원인·대책 기록 필수 | ✘ |
| **판정 불가** | 기준 기기가 없거나(근사 환경만), 측정 불안정, 기록 형식 불충분 | **✘ — 통과가 아니다** |
| **미측정** | 측정하지 않음 | ✘ |

- 근사 환경(§4.4)에서 잰 값은 언제나 "판정 불가(근사)"로 적고 수치는 참고로만 남긴다. M4 값은 "(실측 M4, 기준 기기 아님)" 꼬리표를 붙인다.
- **판정 스크립트의 값(v0.6.0 — §8 머리)**: 달성 `MET` · 미달 `NOT_MET` · 판정 불가 `UNDECIDABLE`(측정 불안정 · 반복 수 미달 · 기록 불충분 · 그 등급 기기 없음) · 미측정 `NO_DATA`에 **참고 `REFERENCE_ONLY`**(값은 있으나 기준 기기가 아님 — M4 · 근사)를 더한다. 참고는 넷째 값이 아니다 — 보고서 판정 칸에는 "판정 불가(기준 기기 아님 — 값은 참고)" 또는 "판정 불가(근사)"로 적는다(통과가 아니다). §1.1의 58.8 경계 판정(OD-29 승인 전)은 판정 칸이 아니라 **참고 열**에 적는다.

---

## 4. 기준 기기 정의안 (PRD Q-01·Q-21 — **사용자 확정 대상**)

원문은 "일반 PC"·"저사양 PC"의 사양을 정하지 않았다(PRD I-21). 아래는 B5 초안이며 모두 **(제안)**이다. 개발 머신(Apple M4 · 16 GB)은 어느 등급의 기준 기기도 아니다(BRIEF §1, D-028).

### 4.1 기기 등급

| 등급 ID | 이름 | 사양 초안 | 대표 예(참고 — 특정 제품 권장 아님) | 판정 목표 |
|---|---|---|---|---|
| **RD-LOW** | 저사양 PC | 2016~2018년 보급형 노트북급. CPU 2코어 4스레드(또는 저전력 4코어), 기본 클럭 2.0~2.5 GHz · **내장 GPU**(Intel HD/UHD 620급), 드라이버가 **OpenGL 3.3 이상**을 제공 · RAM **4~8 GB**(4 GB를 하한으로 판정) · 저장 장치 eMMC/HDD 허용 · 화면 1366×768 또는 1920×1080 60 Hz · Windows 10/11 64비트 | Intel Core i3-7100U / i5-7200U + HD 620, 4 GB | 30 FPS 이상(PERF-011), 메모리 측정(PERF-012), 초기 로딩·월드 전환 측정 |
| **RD-NORMAL** | 일반 PC | 2020~2023년 일반 가정용 노트북·데스크톱. CPU 4코어 8스레드 · 내장 GPU Intel Iris Xe / AMD Radeon(Vega 7~8)급 또는 보급형 외장 · RAM 8 GB · SSD · 1920×1080 60 Hz · Windows 10/11 또는 Ubuntu 22.04+ | Core i5-1135G7 + Iris Xe, 8 GB | 60 FPS(PERF-010), 메모리 측정 |
| RD-FLOOR | 최저 지원선(기능 확인) | OpenGL 3.3 Core만 제공하는 환경(Compatibility 렌더러 최소 요구, 원문 §3.1) | 오래된 내장 GPU, 또는 §4.4 소프트웨어 렌더러 근사 | **구동 확인만**(REQ-PLAT-007): 부팅·메뉴·퍼즐 1개 진행·종료가 오류 없이. FPS 판정 없음 |
| RD-MAC-LOW | macOS 저사양 참고(선택) | Intel 내장 GPU Mac(2015~2017년) | MacBook Air 2017 | 있으면 측정해 ADR-0001 후속(macOS 기본 드라이버 opengl3 vs ANGLE) 근거로 |
| REF-DEV | 개발 머신(기준 아님) | Apple M4 · 16 GB · macOS 27.2 | — | 회귀 감지·예산 조기 확인만. 결과에 언제나 "(실측 M4, 기준 기기 아님)" |

- 등급은 **기기 하나가 아니라 사양 범위**다. 실제로 쓰는 기기마다 `device_id`(예: `RD-LOW-01`)를 붙이고 사양 기록(§10.2 `device`)을 남긴다. 같은 등급에 기기가 둘 이상이면 **더 나쁜 결과로 판정**한다.
- 사양을 정할 때 고려한 것(추정): 8~12세 아이가 쓰는 가정 PC는 형제·부모와 함께 쓰는 오래된 노트북이 흔하다 — 그래서 저사양을 "최신 저가형"이 아니라 "5~8년 된 보급형"으로 잡았다. 사용자가 실제 대상 기기를 알려 주면 그 기기를 RD-LOW로 바꾼다(U-PP-01).
- **v0.6.0 — Phase 7 기준 기기(사용자 결정 D-128)**: 기준 기기 = 사용자의 **저사양 PC 한 대**(`device_id` `RD-LOW-01`), 두 세션(1차 = Core 0.3.2 기준선 · 2차 = 0.3.3 뒤 + `soak`) — 2차는 **D-149/D-154로 하지 않음**(v0.6.5): 영향 = 저사양 행은 1차 기준선 값으로만 남고(D-148 근사), 고친 빌드는 저사양 미측정 — 그 행을 두고 다음 Phase로 가려면 게이트에서 사용자가 행 이름을 지정해 승인(ADR-0023). RD-NORMAL · RD-FLOOR 기기는 없다 → REQ-PERF-010 · REQ-PROC-172 일반 PC 행은 **계획된 판정 불가**(그 행을 두고 다음 Phase로 가려면 사용자가 그 행 이름을 지정해 승인 — ADR-0023), REQ-PLAT-007은 근사 기록이거나 판정 불가(§4.4 · TEST_PLAN §6.3).
- **등급 기록 규칙(v0.6.0 — 단계 0 계약 목록 4)**: 세션은 `device.json`(런처 수집)과 사람 메모 `device_notes.md`(출시 연도 · 화면 크기 · OS 배율 · 외장 화면 · 노트북 여부)를 위 표 사양 범위와 항목마다 대조한 **초안**만 쓴다(판정하지 않는다). 등급은 맥 쪽(Queen · 측정 기록 작업자)이 정한다 — 모든 항목이 범위 안이면 `class: low`(RD-LOW), 하나라도 범위 밖이면 **근사**(`class: approx` — 보고서 판정 칸 "판정 불가(근사)"). 범위 밖 기기를 RD-LOW로 쓰려면 사용자가 그 기기를 "합의한 대체 환경"(PRD Q-01 · REQ-TEST-027)으로 이름 지정해 승인해야 하고, 그 결정 번호를 `device_notes.md`와 보고서 기기 칸에 적는다.

### 4.2 결정이 필요한 것 (사용자에게)

| # | 질문 | 기본안 |
|---|---|---|
| Q-PP-1 (= PRD Q-01) | RD-LOW 실기기를 마련할 수 있나? 사양은? | 위 초안. 기기가 없으면 §4.4 근사 + "판정 불가" |
| Q-PP-2 (= PRD Q-21) | "일반 PC" 기준 사양을 정해 줄 것인가? | 위 RD-NORMAL 초안 |
| Q-PP-3 | 기기를 빌리거나 중고로 살 수 있는가(비용 발생 — 원문 §16-11과 무관한 개발 비용) | 사용자 결정 |
| Q-PP-4 (= PRD Q-02 일부) | Windows·Linux 실행 확인용 기기·VM을 성능 측정에도 쓸 수 있나 | VM은 성능 판정에 쓰지 않는다(§4.4) |

### 4.3 기기마다 남기는 사양 기록

`device.json`: `device_id`, `class`(low/normal/floor/mac_low/ref_dev/approx), 제조사·모델, CPU 모델·코어/스레드·기본/최대 클럭, GPU 모델·드라이버 버전·**엔진이 출력한 API 줄**(예: `OpenGL API 4.6 … Compatibility - Using Device: …` — TECH_SPIKE §4.2처럼 실행 로그 첫 줄), RAM 용량, 저장 장치 종류, 화면 해상도·주사율·OS 배율(Windows 125 % 등), OS 이름·빌드, 전원 모드, 측정자, 기록 일자.

**v0.6.0 기록 규칙(Queen D-127 · 단계 0 계약 목록 4 — 개인 정보)**: 컴퓨터 이름 · 사용자 이름 · 사용자 폴더 경로(`C:\Users\…`) · 메일 주소는 **어느 결과 파일에도 적지 않는다**(Windows 런처는 이미 컴퓨터 · 사용자 이름을 적지 않는다 — `note` 칸). **제조사 · 모델명은 사용자가 동의할 때만** 적는다 — 동의가 없으면 그 두 칸을 비우고 `model_recorded: false`로 적으며, 등급 판정에는 CPU · GPU · RAM · 출시 연도만 쓴다(런처 기본 = 적지 않음, 동의 때만 켜는 인수 — 구현 P7-K). 측정자 칸은 사람 이름이 아니라 역할(`보호자` · `세션`)로 적는다.

### 4.4 실기기가 없을 때 — 근사 방법과 한계 (판정에 쓰지 않는다)

| # | 근사 방법 | 무엇을 알 수 있나 | 한계 | 결과 표기 |
|---|---|---|---|---|
| AP-1 | M4에서 `--frame-delay <ms>`로 프레임마다 CPU 지연 주입(B5-E7) + `render_scale`·해상도 낮춤 | CPU 예산 여유("프레임에 X ms가 더 걸려도 30 FPS를 지키나"), 지연이 생길 때 VM·UI가 멈추지 않는지 | GPU(내장 GPU의 채우기 속도·드라이버 품질)·메모리 대역폭·열 제한은 전혀 흉내 내지 못함 | "판정 불가(근사 AP-1)" |
| AP-2 | Linux에서 Mesa 소프트웨어 렌더러(`LIBGL_ALWAYS_SOFTWARE=1`, 필요하면 `MESA_GL_VERSION_OVERRIDE=3.3`) — 실기기 Linux 또는 GPU 없는 VM | **OpenGL 3.3급에서 렌더러가 뜨고 셰이더가 컴파일되는지**(REQ-PLAT-007 구동 확인의 근사) | CPU 렌더라 FPS는 의미 없음. 실제 3.3 드라이버의 버그는 못 잡음. Linux x86_64 실행 환경이 필요(현재 없음, D-028) | 구동: "근사 통과/실패", FPS: 기록 안 함 |
| AP-3 | GPU 가속 없는 가상 머신(Windows·Linux) | 실행 파일이 뜨는지, 저장 경로·파일 rename 동작(ARCHITECTURE U-AR-03) | 성능 무의미. Apple 실리콘에서 x86_64 게스트는 에뮬레이션이라 더 느림(추정) | 기능만 |
| AP-4 | 외부 CI 러너(예: 공개 CI 서비스의 Windows/Ubuntu 러너) | 내보내기·실행·자동 테스트가 그 OS에서 도는지 | 외부 서비스 의존(BRIEF §7-9) → **선택 사항, 사용자 승인 시만**. GPU 없음 | 기능만 |
| AP-5 | M4에서 해상도를 3840×2160·render_scale 1.0으로 올려 GPU 부하를 키움 | 픽셀 비용 증가 추세(SubViewport 방식 A vs 전체 화면 B 비교 등 **상대 비교**) | 절대 FPS는 저사양과 무관 | "상대 비교(M4)" |

**규칙**: 근사 결과로 "30 FPS 달성"·"60 FPS 달성"을 쓰지 않는다. P7 게이트 보고서의 해당 행은 "판정 불가 — 기준 기기 없음(근사 AP-n 결과 참고)"으로 남기고, 판정 불가 행이 있는 게이트의 처리는 TEST_PLAN §6.3·ADR-0023을 따른다.

---

## 5. 성능 예산

예산은 "RD-LOW에서 `low` 품질로 30 FPS"를 지키도록 잡은 **설계 상한**이다. 모든 수치는 **(추정)** 이며, Phase 2(허브 시험 씬)·Phase 3(퍼즐 씬) 첫 측정 뒤 이 표를 고치고 변경 이력에 근거 측정 파일을 링크한다(REQ-PERF-015). 예산 초과는 그 자체로 실패가 아니라 **조사 대상**이다(자동 검사는 경고 → P7에서 실패로 올림, §5.8).

### 5.1 장면별 예산

| 장면 | `draw_calls_med` low / med·high | `primitives_med`(그림자 패스 포함) low / med·high | `node_count` | 텍스처 메모리 | 비디오 메모리 | RSS 설계 상한 |
|---|---|---|---|---|---|---|
| SC-MENU 메인 메뉴(3D 배경 + UI) | ≤ 80 / ≤ 150 | ≤ 60 k / ≤ 120 k | ≤ 600 | ≤ 64 MiB | ≤ 128 MiB | ≤ 600 MiB |
| SC-MAP 월드맵(섬 4~8개 3D 전경 — UI_UX U-UX-09) | ≤ 120 / ≤ 220 | ≤ 100 k / ≤ 200 k | ≤ 800 | ≤ 96 MiB(썸네일 포함) | ≤ 160 MiB | ≤ 600 MiB |
| SC-HUB 허브(탐험 모드) | ≤ 150 / ≤ 300 | ≤ 150 k / ≤ 300 k | ≤ 1,200 | ≤ 128 MiB | ≤ 192 MiB | ≤ 600 MiB |
| SC-PUZZLE 퍼즐(SubViewport 3D + 편집기, 프로그램 300노드·보드 16×16·엔티티 128 최악) — **draw call 칸 = 3D 몫(퍼즐 SubViewport)만**(v0.5.2 Queen D-065 Q5 (a)) | ≤ 250 / ≤ 400 | ≤ 80 k / ≤ 160 k | ≤ 3,000(편집기 블록 위젯 포함) | ≤ 96 MiB | ≤ 192 MiB(렌더 타깃 1개 추가 포함 — ADR-0020 "색+깊이 약 7 MB" 추정) | ≤ 600 MiB |
| SC-PUZZLE 2D UI(루트 캔버스 — 편집기 블록·경로 숫자·오버레이·패널, v0.5.2 Q5 (a)) | **기록만(예산 미정)** — 실측 M4 low 실행 중 630 · 편집만 512(같은 장면 300블록, 아래 근거) | — | (SC-PUZZLE 행에 포함) | — | — | — |
| SC-REWARD 보상 화면(퍼즐 위 겹침) | SC-PUZZLE + 50 | SC-PUZZLE + 20 k | SC-PUZZLE + 300 | 〃 | 〃 | 〃 |

- 근거(참고): 스파이크 테스트 씬(타일 576 + 나무 1,500 + 그림자)이 MultiMesh로 draw call 32·프리미티브 227 k였다(F-1, 실측 M4) — 위 예산은 그 씬보다 draw call은 넉넉하고(엔티티·UI 몫) 프리미티브는 비슷하거나 적다.
- `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`에 2D(UI) 그리기가 들어가는지는 확인하지 못했다(미확인) → Phase 2 첫 측정에서 UI를 숨긴 값과 보인 값을 둘 다 재서 이 표의 뜻을 확정한다(U-PP-05).
- **v0.5.2 답(U-PP-05 해소 — Compatibility, M4 실측, P3-M 스크래치 탐침: 벤치 퍼즐 장면의 루트·SubViewport render info를 종류별로, `docs/release/perf/2026-12-07_M4-DEV_P3_puzzle_view_ab.md` 예산 대조 행)**: **포함한다**. low 실행 중 전체 849 = 2D 캔버스 630 + 3D 219 · low 편집만 = 2D 512 + 3D 221 · medium 실행 중 1,057 = 630 + 427. 그래서 SC-PUZZLE draw call 예산은 **3D 몫(SubViewport)**으로 읽고(Queen D-065 Q5 (a)), 2D UI는 위 따로 한 행에 기록한다. 3D 몫 대조(M4 참고): low 약 220 ≤ 250(안) · **medium 약 430 > 400**(조금 넘음) → 엔티티 그리기 묶기(§5.6 MM-3) 검토 — 기준 저사양 기기 측정 뒤(P3 필수 아님). 실측 장면 = BENCH-01 실제 퍼즐(16×16·엔티티 128·300노드, 1920 창). 벤치 결과 JSON의 `draw_calls_med`는 지금 전체 값이라 예산 대조 때 3D 몫을 따로 적는다(나눈 값을 도구가 내게 하는 것은 변경 요청 — `PHASE3_NOTES_N.md`).
- 프레임 CPU 예산(RD-LOW 30 FPS = 33.3 ms): 스크립트(`cpu_script_ms`) ≤ 8 ms, VM+시뮬레이션(`vm_sim_ms`) ≤ 2 ms(§5.7), 렌더 CPU(`cpu_render_ms`) ≤ 12 ms, 나머지는 드라이버·OS 몫(추정 배분 — 지표 정의 §1.2, 예산 대조 §1.3).

### 5.2 자산 폴리곤 예산 (REQ-PLAT-008 「Low Poly」 — 자산 검사 스크립트 대상)

| 자산 | 삼각형 상한 | 검사 방법 |
|---|---|---|
| 보코(CharacterRig 절차적, 꾸미기 장착 제외) | 3,000 | 절차 생성기 출력 삼각형 수 단위 테스트(TEST_PLAN PB-T01) |
| 꾸미기 아이템 1개 | 600 (장착 합계 +1,000 이하) | 〃 |
| NPC 1명 | 2,000 | 〃 |
| 보드 타일 1칸(윗면·옆면·모서리 깎기 포함) | 60 | 〃 — 16×16 = 256칸 × 60 = 15.4 k |
| 퍼즐 엔티티 1개 | 400 (door·device·npc 800) | 〃 |
| 허브 소품: 나무 / 바위 / 풀·꽃 / 울타리 1칸 / 건물(v0.5.4 — Queen D-077 Q-W1: 허브 **땅 덮개 무더기**(`ground_cover` — 원 안 풀·꽃을 메시 하나로, MultiMesh)도 이 "건물" 행 `hub_building`에 든다. 최대 크기 1,856 이하 · 디자인 목표 2,000은 시험이 본다 — 따로 행을 두지 않음) | 300 / 150 / 50 / 80 / 2,500 | 〃 + 모듈 씬 메시(가져온 자산) 검사 `tools/development/asset_check.gd` |
| 허브 섬 지형 전체 | 40,000 | 〃 |
| 월드맵 섬 1개(축소 모델) | 8,000 | 〃 |

- 모듈 자산(GLB 등)도 같은 상한을 쓴다. 모듈 검증기의 경고로도 넣을 것을 제안(MODULE_SYSTEM 변경 제안 MSP-PP-1, §12.3).
- **두 예산 표의 역할(v0.5 — P2-A N-A02)**: 이 표 = **검사 상한**(CI가 실패시키는 값 — PB-T01이 `tests/performance/budgets.json`으로 읽는다. 리그는 숨긴 효과 메시까지 센다), GAME_DESIGN §9.5 = **디자인 목표**(더 낮은 값 — 아트 방향). P2 실측(PB-T01): 보코 599 · NPC 266~400 · 나무 79/49 · 바위 24/62 · 보드 타일 36 · 허브 섬 지형 556 · 작은 섬 218 · 집 100 · 꾸미기 30~104 — 모두 이 표 안, 바위 62·보드 타일 36은 디자인 목표(60·24)를 조금 넘는다(GAME_DESIGN §9.5 표 아래). 가져온 메시(glTF·GLB·OBJ·ArrayMesh 리소스)는 C4 `asset_check`가 같은 표를 **자기 상수로 옮겨** 경로 낱말로 분류해 본다(분류 낱말 없음 = `unclassified` 2,500) — 표가 바뀌면 `budgets.json`과 `asset_check.gd` 두 곳을 같이 고친다(한 곳으로 합칠지는 Queen — `PHASE2_DOCSYNC.md` (나)).

### 5.3 텍스처 (REQ-PERF-002 「가벼운 텍스처」)

| 규칙 | 값 |
|---|---|
| TX-1 3D 재질 | **기본은 텍스처 없음** — 정점 색 또는 알베도 색(팔레트, D-014 플랫 셰이딩). 텍스처를 쓰면 ≤ 512×512, 밉맵 켬, VRAM 압축(데스크톱 S3TC/BPTC + macOS용 ETC2/ASTC — ADR-0001 `import_etc2_astc=true`). **예외 하나(v0.5.5 — Queen D-098)**: 퍼즐 보드 안개(UI_UX_SPEC §6.16 — `presentation.fog_radius` > 0인 보드에만)는 Core 셰이더 하나(`BoardFog` — 코드 문자열 `ShaderMaterial`, 텍스처·화면 읽기·TIME 없음, 맑은 칸 빛 = 공유 정점 색 재질과 같은 값). 이유: 칸마다 밝은 안개 색으로 섞으려면 같은 MultiMesh의 인스턴스 값을 재질이 읽어야 하는데 StandardMaterial3D 인스턴스 색은 곱하기라 어두워지기만 한다(REQ-SAFE-802 밝기). 모듈 셰이더 금지(D-033 · OD-27 (a))와는 다른 문제 — 모듈은 여전히 셰이더를 들고 오지 않는다. 저사양 첫 컴파일 끊김은 단계 4 측정(OPT-6d 미리 데우기 후보) |
| TX-2 UI | 아이콘은 SVG → 가져오기 배율 2.0(UI_UX_SPEC §12.4), 아틀라스 1장 ≤ 2048×2048, 개별 UI 텍스처 ≤ 1024×1024, 무손실 — v0.5(Queen Q-C3 — P2-C N-C10): C4 `asset_check`는 SVG `svg/scale` ≠ 2.0을 **위반**(`UI_SVG_SCALE`)으로 센다(이름에 `atlas`면 2048 상한) |
| TX-3 썸네일 | 512×288(MODULE_SYSTEM `SIZE_THUMBNAIL` 경고), 월드맵이 열릴 때 비동기 로드 |
| TX-4 하늘·배경 | `ProceduralSkyMaterial`(텍스처 없음), 반사광(radiance) 해상도 최소값 |
| TX-5 장면 텍스처 메모리 | §5.1 표 열 |
| TX-6 폰트 | 한글 OFL 2종(UI_UX U-UX-01 — Jua + Pretendard 기본안). 폰트 파일 크기·메모리·**첫 글리프 지연** `first_glyph_ms`(한글 동적 글리프 생성)를 Phase 1에 측정. 지연이 1프레임(16.7 ms)을 넘으면 자주 쓰는 글자 미리 굽기(백로그 OPT-6c) |
| TX-7 모듈 | 모듈은 셰이더·폰트를 들고 오지 않는다(D-033). 모듈 텍스처도 TX-1~3 상한 |

### 5.4 그림자·조명 정책 (REQ-PERF-003 「복잡한 실시간 그림자 최소화」)

| 규칙 | low | medium | high |
|---|---|---|---|
| SH-1 그림자를 만드는 광원 수(장면당) | **0** | 1 (DirectionalLight3D) | 1 |
| SH-2 Omni·Spot 그림자 | 0 | 0 | 0 |
| SH-3 Directional 그림자 | 끔 | ORTHOGONAL, 최대 거리 30 m(퍼즐 = **max(20 m, 카메라 → 맞춤 상자 가장 먼 꼭짓점 + 2 m)** — v0.5.2), 그림자 지도 2048 | PSSM 2분할, 최대 거리 50 m(퍼즐 = max(50 m, 같은 맞춤 거리)), 4096 |
| SH-4 가짜 그림자 | **보코·NPC 발밑 원형 그림자**(반투명 원 1장, 그림자 대신 — 점프 높이·서 있는 칸을 읽게 해 줌) | 끔(실제 그림자) | 끔 |
| SH-5 그림자 없는 Omni·Spot | 화면 안 ≤ 2 | ≤ 4 | ≤ 4 |
| SH-6 환경광 | 색 또는 ProceduralSky 환경광, 반사광 갱신 없음(정적 하늘) | 〃 | 〃 |

- 근거: 그림자 1개 = draw call·프리미티브 약 2배(F-2). 기본 품질 `low`(F-9)에서 그림자를 끄면 그 비용이 없다.
- **퍼즐 그림자 거리 = 카메라 맞춤(v0.5.2 — Queen D-058 Q-C1, P3-C 스파이크 실측 2026-12-07 M4 창 모드 `PHASE3_NOTES_C.md` §2·N-C15)**: 퍼즐 카메라는 보드를 3D 영역에 맞추느라 멀리 선다(8×8 `iso_default` 카메라 ↔ 보드 가운데 23.9 m, 큰 보드일수록 더) → 표 값 20 m로는 그림자가 거의 안 보였다(그림자 끔과 비교해 어두워진 화소 0.19 %). 거리 = max(표 값, 카메라 → 맞춤 상자 가장 먼 꼭짓점 + 2 m)(그 보드 31 m에서 1.80 %, high 1.87 %). 거리는 카메라를 맞춘 뒤 계산하고, **카메라 맞춤이 바뀔 때(위에서 보기·창 크기) 다시 계산한다**(R-β B23). 지도 2048이 31 m를 덮어 그림자가 부드럽다(사람 확인 대기 후보).
- 검사: 씬·리소스 정적 검사(TEST_PLAN PB-T04) + 품질 적용 테스트(PB-T06).
- **적용 대상을 고르는 그룹(v0.5 — P2-C N-C06, P2 구현 `presentation/app/perf/quality_presets.gd`)**: `boko_sun` = 그림자를 맡는 주 방향광(없으면 트리 순서 첫 DirectionalLight3D — SH-1 "최대 1개"는 이것만 켠다) · `boko_prop` = 허브 소품 MultiMeshInstance3D·GeometryInstance3D(§6 밀도·보이는 거리 — **보드 타일·지형·충돌이 있는 나무·바위는 넣지 않는다**: 밀도로 숨기면 보이지 않는 충돌이 남는다) · `boko_blob_shadow` = SH-4 발밑 원형 그림자 노드(리그가 넣는다 — ARCHITECTURE §9.1, low에서만 보임).
- **PB-T04 "씬 기본값은 low 정책"의 판정(v0.5 — P2-C N-C08 ①)**: 저장된 `.tscn`의 Directional(또는 타입을 모르는 인스턴스 덮어쓰기) `shadow_enabled = true` = 위반(`SHADOW_SAVED_ON`), `.gd`의 **리터럴 true** 대입·세터(`shadow_enabled = true`·`set_shadow(true)`)도 위반. medium·high 그림자는 `QualityPresets.apply`가 **실행 중에만** 켠다(식 대입 `d.shadow_enabled = on`은 통과). 빛·환경은 그림자·glow 끔으로 저장·생성한다.
- **Compatibility 렌더러의 그림자 광원 합성(v0.5 — P2 수정 라운드 V-1, 실측 2026-12-05 `PHASE2_NOTES_FX1.md` N-FX1-07·08)**: Compatibility는 그림자를 켠 광원을 덧그리기 패스로 따로 그려 **패스마다 sRGB로 바꾼 뒤 더한다**(선형 합이 아님 — 같은 장면 땅 한 점: 환경광만 (95,167,110) + 햇빛 패스 (104,170,104) = (199,337,214) → 255로 잘려 화면이 하얗게 바램·풀 주변 번짐, HDR·MSAA·배율·glow를 바꿔도 같음). 그래서 그림자를 켜는 품질(medium·high)은 **주 방향광 색을 채널마다 줄여** 위를 보는 면이 low와 같은 색이 되게 맞춘다(`QualityPresets._match_sun_color` — 반사율 0.5에서 sRGB(ρ·a) + sRGB(ρ·k·s·NL) = sRGB(ρ·(a + s·NL))를 푼 k, 다른 반사율·면 방향 오차 ≤ 7/255. low로 돌아가면 원래 색. Compatibility에서만). 실측 결과 땅 색 low (138,230,148) · medium (133,232,144) · high (131,227,142). 그림자 필터 = 부드러운 그림자 높음(SOFT_HIGH — 가장자리 계단이 가장 덜 보임), 바이어스 medium 0.2 / 법선 2.0 · high 0.3 / 3.0, PSSM 첫 분할 40 %(기본 10 % — 가까운 그림자 계단이 잘아짐). 땅 덮개(풀·꽃 MultiMesh)는 그림자를 만들지 않는다. SH-3 표 값(모드·거리·지도 크기)은 그대로. SOFT_HIGH 필터 비용은 다시 측정의 medium 행에서 확인한다(FX2-1 요청 3).

### 5.5 후처리 금지 목록 (REQ-PERF-004 「무거운 후처리 효과 사용 금지」)

| 분류 | 금지(어떤 품질에서도) | 허용 |
|---|---|---|
| Environment | `ssao_enabled`, `ssil_enabled`, `ssr_enabled`, `sdfgi_enabled`, `volumetric_fog_enabled`, `glow_enabled`(**high에서만 허용 — 제안**, low·medium 금지) | 톤매핑, 깊이 안개(비볼류메트릭 `fog_enabled`), 배경 색·하늘 |
| CameraAttributes | `dof_blur_far_enabled`, `dof_blur_near_enabled`, `auto_exposure_enabled` | 노출 고정값 |
| 전역 조명·반사 노드 | `VoxelGI`, `LightmapGI`(v1 사용 안 함), `ReflectionProbe` | — |
| 화면 읽기 | 셰이더의 `hint_screen_texture`·`hint_depth_texture`, UI 흐림용 `BackBufferCopy` | — |
| 입자 | 한 화면 입자 합계 > 200, `GPUParticles3D`의 충돌·끌개 | `CPUParticles3D`/`GPUParticles3D` 소량(성공 연출 등) |
| 안티에일리어싱 | — | MSAA: low 2×(v0.6.8 — 가벼운 낮음은 끔), medium 2×, high 4× (Compatibility 지원 범위 안에서 — Phase 2 확인) |

- SSAO·SSR·SDFGI·볼류메트릭 안개는 Compatibility 렌더러에서 원래 동작하지 않는다(추정 — Godot 렌더러 기능 비교 문서 기준). 그래도 **켜 둔 채 저장하면 안 된다**: 렌더러를 바꾸는 순간 무거워지고, 검사 규칙이 단순해진다.
- 검사: `tools/development/scene_perf_check.gd`가 `.tscn`/`.tres`의 Environment·CameraAttributes·노드 종류를 읽어 위반 0(TEST_PLAN PB-T03). Core 씬·모듈 씬 모두.
- **검사 범위 세부(v0.5 — P2-C N-C08 ② · P2 수정 라운드 B-07)**: C4 `scene_perf_check`는 글 형식(`.tscn`·`.tres`·`.gdshader`·`.gd`)만 읽는다(load 없음). 절차 생성(코드)도 같은 길이라 `.gd`는 리터럴 true로 켜는 대입·세터(`set_ssao_enabled(true)`·`set_shadow(true)`)·이름 쓰기(`set("…", true)`·`set_deferred`·`set_indexed`)와 금지 노드 만들기(`VoxelGI.new(`·`ClassDB.instantiate("ReflectionProbe")`)를 본다 — 식으로 만든 값·문자열 조립은 못 잡으므로 PB-T04·T06이 실행 결과로 본다. 바이너리 `.scn`·`.res`는 내용을 볼 수 없어 경고(`BINARY_SCENE_UNCHECKED`, 표식 줄 `warnings=<w>` — 위반 수에 세지 않음). **v0.5.4(Queen D-082 CR-K2 · D-083 CR-K6 — U-MS-20 해소, 지금 `scene_perf_check.gd` 그대로)**: 모듈 안(`res://modules` = builtin) 바이너리도 **경고**다 — 옛 "모듈 안이면 위반"(Queen Q-FX2-2, 모듈 0개 때 잠정)은 지웠다. 보안 규칙은 FULL `GodotModuleProbe`가 SceneState로 보고, **external** 바이너리는 여기 오지 않고 모듈 검증기 B가 거부한다(`SECURITY_EXTERNAL_BINARY_RESOURCE`). "텍스트로 저장" 권장(MODULE_SYSTEM §3.6.2 ④)은 그대로.

### 5.6 MultiMesh 사용 규칙 (스파이크 실측 draw call 1,176 → 32, F-1)

| # | 규칙 |
|---|---|
| MM-1 | 같은 메시 + 같은 재질이 한 장면에 **8번 이상** 나오면 MultiMesh(또는 메시 병합)로 그린다 |
| MM-2 | 보드 타일: (타일 모양, 재질) 조합마다 MultiMesh 1개(ARCHITECTURE §7.2 BoardView). 타일 노드(`MeshInstance3D`)를 칸마다 만들지 않는다 — 검사 PB-T05 |
| MM-3 | 상태가 없는 반복 엔티티(`gem`·`coin`·`key`·`package`·`fuel_cell`·`obstacle`)는 종류별 MultiMesh를 쓸 수 있다(회전 등은 인스턴스 변환 갱신 — 엔티티 ≤ 128). 상태가 바뀌는 엔티티(`door`·`switch`·`bridge`·`npc`·`conveyor`·`device`·`timed_platform`)는 개별 `EntityView` 노드 |
| MM-4 | 허브 소품(나무·바위·풀·울타리)은 종류별 MultiMesh로 하되 **공간 덩어리(16 m × 16 m 제안)로 나눠** 덩어리마다 절두체 컬링이 되게 한다(MultiMesh 하나는 통째로 컬링된다 — Godot 동작) |
| MM-5 | 색만 다른 인스턴스는 재질을 복제하지 않고 MultiMesh `use_colors`(인스턴스 색) |
| MM-6 | 팔레트 재질은 리소스 하나를 공유한다. 장면당 고유 재질 수 ≤ 32(제안). **예외(v0.5.5 — Queen D-098)**: 안개를 켠 퍼즐 보드는 조각 MultiMesh에 안개 재질 하나를 더 건다(보드마다 하나 — 노드·MultiMesh·draw call 수 불변, P5-P 12×12 창 측정 `PHASE5_NOTES_P.md` 6절). 안개 없는 보드는 예전 그대로 |
| MM-7 | 먼 소품은 `visibility_range_end`(품질별 거리 — §6)로 끈다 |
| MM-8 | **(v0.6.9)** 나눠도 이득이 없는 것은 나누지 않는다: 삼각형 합 3,000 아래의 흩뿌림은 덩어리로 쪼개지 않고(밀도로 솎지도 않는다), 스스로 움직이지 않는 먼 꾸밈(곁섬 + 그 위 나무 · 먼 섬의 나무)은 `PropScatter.fuse`로 메시 하나로 굳히고, 늘 있는 소품의 접지 그림자는 섬에 메시 하나로 모은다(`HubDecor` ContactShadows — 허브 변화로 숨는 소품만 제 것을 가진다) |
| MM-9 | **(v0.6.9)** 2D도 센다(§5.1은 화면 전체 부름): 직접 그리는 그림은 같은 글자 텍스처끼리 이어서 그리고(BrandLogo — 테두리를 몰아서, 속을 몰아서), 작은 다각형은 `CanvasBatch`로 묶는다 |

### 5.7 인터프리터·시뮬레이션 프레임 예산 (REQ-EXEC-020, CODING_ENGINE §6.7·§7.1)

| 항목 | 값 |
|---|---|
| 현재 기본 | `frame_step_budget` = 200단계/프레임 **+ 시간 상한 `frame_time_cap_ms` = 2.0**(v0.5.2 — 아래 AP-PP-3 채택, 둘 중 먼저 닿는 쪽에서 그 tick을 끝냄). v0.5.1의 "200단계 ≈ 1.1~1.2 ms"는 시제품 값이다(F-4). 제품 VM 실측(P3-M, M4 headless, 고치기 전): 작은 보드 단계당 약 12~20 µs → 200단계 ≈ 2.4~4 ms(계산 — 실측 단가 × 200), 최악 보드 명령 없는 반복 **109.6 ms/프레임**(F-4) — 단계 비용이 보드에 따라 30배 넘게 달라(11.7~548 µs) **단계 수만으로는 프레임 시간을 묶을 수 없다**(Queen D-064 M1 결함 승격). **고친 뒤(v0.5.3 — P3-K, M4 headless, 판정 불가)**: 최악 보드 명령 없는 반복 프레임 **1.42 ms**(전 109.6 — 프레임당 단계 최대 82~93, 22.6 µs/단계) · 작은 보드 10.9~31.4 µs/단계(BENCH-07 v2) — 상한 2.0이 프레임을 묶는다. 남은 것: 명령 있는 반복이 큰 보드에서 반복 머리 한 단계 ≈ 1.6~2.3 ms(상한이 단계를 나누지 못함 — 위 F-4, 결정 요청 K-Q1) |
| 예산 | 실행 중 VM + BoardSimulation CPU ≤ **2.0 ms/프레임**(RD-LOW 30 FPS 프레임의 6 %) |
| 저사양 조정식 | RD-LOW에서 `vm_us_per_step`(최악 묶음 — 감지·시뮬레이션 포함)을 재고 `frame_step_budget_low = clamp(floor(2000 / vm_us_per_step), 50, 200)`. 이 값이 200보다 작으면 Core 기본값 변경을 B1에 제안(U-CE-06 해소) |
| **시간 상한(AP-PP-3 — v0.5.2 채택, Queen D-064 M1 · D-065 Q2 (a) · 계약 C6-4)** | `ExecutionLimits.frame_time_cap_ms: float` = 한 `tick()` 안의 VM 실행 시간 상한. **제품 기본 2.0**, 0 = 끔. `ClockPort`로 tick 안 경과를 재고 넘으면 그 tick을 끝낸다 — 다음 프레임에 이어 간다(결과·단계 순서 불변 — CODING_ENGINE DET-4). HeadlessRunner·InstantPresenter 경로는 0(끔 — headless 결과·EC-T38·IT-CE 기대 불변: InstantPresenter가 VirtualClock을 명목 표현 시간만큼 앞당기므로 켜면 명령마다 tick이 끊긴다). **해상도(v0.5.3 — Queen D-066, P3-L N-L-6)**: 시간원 `ClockPort.now_msec()`는 1 ms 단위다 — 정수 ms로 잰 경과가 2가 되는 때 끊으므로 실제 경과는 1 ms 넘고 3 ms 안(그 뒤 한 단계가 끝날 때까지 — 실측 VM 프레임 중앙값 1.42 ms·최대 3.5 ms, F-4). 마이크로초 질의를 따로 두지 않는다(D-065 Q2 (a) — 시간원 하나). **스테이지가 덮어쓰지 않는다**: core 기본값만 — 스테이지 `execution_limits`의 필드가 아니어서 모듈 JSON에 쓰면 `STAGE_LIMITS_INVALID`, `ExecutionLimits.merge`는 바탕 한도의 값을 그대로 옮긴다(DATA_MODEL §7.11). 계약 본문·한도 표 행은 CODING_ENGINE §6.7·§7.1 |
| 무한 반복 감지 비용 | 최악 +32 %(CODING_ENGINE §14.1 — 시제품) — 위 측정 묶음에 포함. **v0.5.2 제품 실측**: 열쇠 = 반복 머리마다 보드 정규 직렬화(6×6 빈 보드 21 µs · 최악 보드 1,562 µs — P3-M) → **상태 세대 캐시**(Queen D-065 Q1 (a) · 계약 C6-5: 같은 세대·같은 `L`이면 지난 열쇠 문자열 재사용 — 열쇠 정의·SIM-T52 기대 불변). 명령 없는 반복은 보드가 안 바뀌어 열쇠 비용 ≈ 0 — **실측(v0.5.3 — P3-K)**: 최악 보드 `world.state_key()` 1,562 → **0.95 µs**(같은 세대 재사용), 6×6 16.7 → 0.14 µs. 명령이 있는 반복은 명령마다 세대가 올라 반복 머리마다 다시 직렬화한다(최악 보드 ≈ 1.6 ms — F-4) |
| 화면 몫(v0.5.2 — Queen D-063 CR-H3) | 화면은 디버거 `step_info_changed`를 구독하지 않고 **프레임마다 `get_step_info()`를 한 번** 당겨 쓴다 — 구독하면 디버거가 VM 단계마다 StepInfo(스냅숏 복사)를 만들어 **+4.5~6 µs/단계**(P3-M 측정 `PHASE3_NOTES_M.md` §4.1 ④; `get_step_info` 1번 = 4.5 µs). 실행 번호·발자국도 신호마다가 아니라 프레임마다 한 번 다시 그린다(P3-H N-H05) |
| 측정 | T-6 마이크로 벤치(headless, CPU만이라 headless 결과도 유효) + BENCH-01 실행 중 프레임 시간(실제 퍼즐 장면 — 제품 PuzzleStage·화면이 `vm_sim`·`editor`를 잰다, CR-M1). **v0.5.3 — VM-P5 반영(Queen D-064, P3-K 전·후 측정 뒤)**: BENCH-07 = **방법 v2**(tick 루프만 — 조립·prepare·검증 비용은 따로 `setup_usec_per_run` + 묶음에 최악 보드 forever — §7.1). 첫 값(M4, 1,000회 — 최악 보드 10회): 미로 31.37 · 감지 최악 15.93 · 명령 없는 반복 10.89 · 12겹 14.64 · 최악 보드 forever 20.32 µs/단계 → worst 31.37 → `frame_step_budget_low` 63(v1 마지막 값 34.76 → 57은 조립 비용에 끌린 값 — 비교하지 않음). TEST_PLAN PB-T07 직전 값 비교는 같은 방법끼리만(이력 새로 시작) |

### 5.8 부팅·전환·메모리 예산

| 항목 | 예산(RD-LOW, 추정 — v0.6.6: 확정 여부 · 심각도는 아래 확정 표) | 근거 |
|---|---|---|
| `module_discover_ms`(4개 월드) | ≤ 300 ms | MODULE_SYSTEM §11.1 제안 채택(F-5) |
| `boot_to_menu_ms` 온시작 / 냉시작 | ≤ 5 s / ≤ 10 s | 추정(§1.1). 부팅에서 씬·메시·텍스처를 읽지 않는 원칙(ARCHITECTURE §6.1) |
| `world_enter_ms` | ≤ 3 s(전환 연출이 가림, 스레드 로딩 `ResourceLoader.load_threaded_request` — 존재 확인 B5 probe2) | 추정 |
| `stage_enter_ms` / `stage_exit_ms` | ≤ 1.5 s / ≤ 2 s | 추정 |
| 전환 중 끊김 | 페이드 가림 구간 밖에서 `frame_ms > 100` 0회, 입력 유실 0. **모달 열기도 든다**(v0.5.7 — Queen D-122 Q-6M-2·3): 화면 위에 덮어 여는 창(설정 · 보코 상태 · 배움 노트 · 쉬어 가기 카드 등)은 덮개가 없으므로 여는 틀부터 이 한도를 지킨다. P6 실측(M4) 넘음 = 설정 열기 107~119 ms · 보코 상태(월드맵 위) 196.6~206.3 ms → BUG-0089(Phase 7) | 제안 |
| RSS 설계 상한 | 모든 장면 ≤ 600 MiB(4 GB 기기에서 OS·브라우저와 함께 쓰는 여유 — 추정). 판정 목표는 1,024 MiB(§1.1) | 스파이크 RSS 188~278 MiB(실측 M4) |
| 비디오 메모리 | ≤ 256 MiB | 내장 GPU 공유 메모리 고려(추정) |

**예산 위반 처리**: P2~P6에서는 자동 검사 **경고**(보고서에 목록) — 측정이 쌓이기 전 수치라서. P7 게이트에서는 기준 기기 측정으로 확정한 예산을 **실패 기준**으로 올린다. 예산을 고치려면 근거 측정 파일 링크와 변경 이력이 필요하다(REQ-PERF-015).

**v0.6.0 — P7에서 실패로 올리는 범위(Queen D-127 · 단계 0 계약 목록 6)**: 실패로 올리는 것은 **기준 기기(RD-LOW) 측정값으로 확정한 예산만**이다. 확정은 Phase 7 단계 6(수정 + 정본 동기화)에서 하고, 확정한 행마다 근거 측정 파일 링크 · 확정 값 · 변경 이력을 적는다. 확정하지 않은 예산과 **M4 값에 기댄 대조는 경고 그대로**다. 기계 판독본 = `tests/performance/budgets.json` — `transitions_ms`(위 전환 세 행) · `runtime_budgets`(이 표의 나머지 + §1.3 CPU/GPU 예산, 항목마다 `severity: warn`). 확정한 항목만 그 파일에서 `fail`로 바꾼다(`transitions_ms`는 확정 때 심각도 칸을 더한다 — 지금은 없음 = 경고). 대조 코드 = `judge_perf.py`(§8).

**v0.6.6 — 확정(Queen D-157 Q-P-5 · REQ-PERF-015 · Phase 7 단계 6 P7-P)**: 근거 = RD-LOW-01 1차 세션(**최적화 전 기준선 `3f90687`** · Core 0.3.2 · 한 세션 · 근사 D-148 — 등급 표시 [`DEVICE_CLASS_D148.md`](../release/perf/data/2026-12-20_RD-LOW-01_P7/DEVICE_CLASS_D148.md)) 판정 파일 [`pt01.json`](../release/perf/data/2026-12-20_RD-LOW-01_P7/2026-12-20_RD-LOW-01_P7_p7_3f90687/pt01.json) · [`pt03.json`](../release/perf/data/2026-12-20_RD-LOW-01_P7/2026-12-20_RD-LOW-01_P7_p7_3f90687/pt03.json) · [`pt06.json`](../release/perf/data/2026-12-20_RD-LOW-01_P7/2026-12-20_RD-LOW-01_P7_p7_3f90687/pt06.json) · BENCH-08 결과(같은 폴더 `runs/20261220T083720Z/…-BENCH-08boot_real-r1~5-real_use-fs-low-cold` · `-warm1` `content_stats`) · 보고서 [`2026-12-20_RD-LOW-01_P7_r1.md`](../release/perf/2026-12-20_RD-LOW-01_P7_r1.md) 2.4절. 기준선에서 달성한 **10행 = `fail`**(값 그대로) · 미달 5행 · 보류 1행 = `warn` 그대로. 마지막 측정 빌드(`0efcd3e`) · 단계 6 고침(0.3.4)의 저사양 값은 없다(D-149 · D-154) — 게이트에서 확정 예산은 **기준선 근거만** 있다. 기계 판독본: `budgets.json` `transitions_severity`(전환 세 행 — `transitions_ms`는 수만 두는 표라 옆 표로 더함) · `runtime_budgets.items[].severity`. 대조 = `judge_perf.py`가 `fail` 예산을 **기준 기기 등급(low · normal) 실행에서만** 따로 낸다(`BUDGET_CHECK:` 줄 · `budget_check` 칸 — PT 판정 · 종료 코드 밖, §8 머리) — M4(`ref_dev`) · 근사 등급 실행은 대조하지 않고 경고 열 그대로. 값 = 그 기기 행들 가운데 가장 나쁜 값(품질 · 측정 · 배율을 가리지 않는 경고 열과 같은 범위).

| # | 예산(`budgets.json`) | 확정 값 | 심각도 | 기준선 값 | 근거 | 대조 | 변경 이력 |
|---|---|---|---|---|---|---|---|
| 1 | `world_enter_ms` | ≤ 3,000 ms | **fail** | 중앙값 최대 518.9 ms(우주 첫 진입) | `pt01.json` 전환 예산 표 | `pt01` | 2026-12-21 경고(칸 없음) → fail · D-157 |
| 2 | `stage_enter_ms` | ≤ 1,500 ms | **fail** | 중앙값 최대 752.5 ms(숲 s05 — 한 실행 최대 1,571.0, 판정은 중앙값) | `pt01.json` | `pt01` | 〃 |
| 3 | `stage_exit_ms` | ≤ 2,000 ms | **fail** | 중앙값 최대 725.6 ms(모험 섬 s11 돌아오기) | `pt01.json` | `pt01` | 〃 |
| 4 | `module_discover_ms` | ≤ 300 ms | **fail** | `discover_cold.ms` 중앙값 냉 197.2 · 온 194.0 | BENCH-08 결과 | `pt01`(BENCH-08 — 냉 · 온 중앙값 중 나쁜 쪽 · PT-01 입력 밖) | 2026-12-21 warn → fail · D-157 |
| 5 | `boot_to_menu_ms_warm` | ≤ 5 s | warn | **6,055 ms**(5,944 ~ 6,121 · 5) — 넘음 | BENCH-08 결과 | (`pt01`이 값을 세지만 warn이라 줄 없음) | **확정 안 함 — 기준선 미달 · P7 게이트 이름 지정 승인 목록(D-157)** · [BUG-0102](defects/BUG-0102.md) |
| 6 | `boot_to_menu_ms_cold` | ≤ 10 s | **fail** | 7,696 ms(7,646 ~ 7,836 · 5) | BENCH-08 결과 | `pt01`(`engine_ms_at_menu` — 엔진 시계. §1.2 정의는 바깥 시계인데 런처 기록이 없어 엔진 시작 전 몫이 빠진다 · 단서) | 2026-12-21 warn → fail · D-157 |
| 7 | `hitch_frame_ms` | ≤ 100 ms | warn | P6 구간 넘음(설정 140 ~ 148 · 배움 노트 309 ~ 332 · 메인 → 월드맵 덮개 밖 109.5 ~ 134.7 ms) | 보고서 2절 · 2.4절 | 없음 — 사람 대조(보고서) | **확정 안 함 — 기준선 미달 · P7 게이트 이름 지정 승인 목록(D-157)** · [BUG-0097](defects/BUG-0097.md) · [0098](defects/BUG-0098.md) · [0099](defects/BUG-0099.md) |
| 8 | `hitch_count_outside_cover` | 0회 | warn | 네 월드 전환 0 · P6 구간 넘음 | `pt01.json` 전환 표 덮개 밖 칸 · 보고서 2.4절 | 없음 — 사람 대조(보고서 · `pt01` 칸은 판정 밖) | 〃 |
| 9 | `modal_open_first_frame_ms` | ≤ 100 ms | warn | 설정 140 ~ 148 · 배움 노트 309 ~ 332 ms(월드맵 위 보코 상태 = 판정 불가 — §3.1 알려진 한계) | 보고서 2절 · 2.4절 | 없음 — 사람 대조(보고서) | 〃 |
| 10 | `rss_design_cap_mib` | ≤ 600 MiB | warn | BENCH-01 시험용 최악 퍼즐 3행 642.1 ~ 761.7(실제 장면 최대 573.1) | `pt03.json` | `pt03`(경고 열) | **확정 안 함 — 기준선 미달 · P7 게이트 이름 지정 승인 목록(D-157)** |
| 11 | `video_mem_mib` | ≤ 256 MiB | **fail** | 최대 72.85 MiB | `pt03.json` | `pt03` | 2026-12-21 warn → fail · D-157 |
| 12 | `cpu_script_ms_p95` | ≤ 8 ms | **fail** | 최대 2.949 ms | `pt06.json` | `pt06` | 〃 |
| 13 | `vm_sim_ms_p95` | ≤ 2.0 ms | warn | 기준선 최대 1.491 ms(안) · M4 마지막 빌드 2.109 · 2.043 > 2(참고) | `pt06.json` · M4 측정 기록 m2 PT-06 | `pt06`(경고 열) | **확정 안 함 — 보류 · P7 게이트 이름 지정 승인 목록(D-157)** |
| 14 | `cpu_render_ms_p95` | ≤ 12 ms | **fail** | 최대 7.274 ms | `pt06.json` | `pt06` | 2026-12-21 warn → fail · D-157 |
| 15 | `gpu_render_ms_p95` | ≤ 25 ms | **fail** | 최대 14.83 ms(이 기기 GPU 타이머 지원) | `pt06.json` | `pt06` | 〃 |
| 16 | `proc_cpu_pct_norm_median` | ≤ 70 % | **fail** | 최대 12.5 %(논리 CPU 8로 나눈 값 — 메인 스레드가 다 차도 12.5 %라 무딘 예산) | `pt06.json` | `pt06` | 〃 |

- 다시 판정(P7-P — 메모 `docs/phase-reports/PHASE7_NOTES_P.md` 9절): 위 세 판정 파일의 입력으로 `BUDGET_CHECK` 10줄 모두 MET(NOT_MET 0) · M4 보관본 두 개는 대조 줄 없음(`ref_dev` — 경고 그대로) · PT 판정 줄 · 판정 JSON(`budget_check` 칸 밖) 차이 0.
- `triangles`(§5.2 — 자산 검사 PB-T01, 이미 CI 실패 기준)는 런타임 측정과 무관해 이 확정의 대상이 아니다.

### 5.9 "필요 없는 오브젝트 비활성화" · "불필요한 노드 생성 최소화" 정책 (REQ-PERF-006·007)

| # | 정책 | 확인 |
|---|---|---|
| OFF-1 | UI 스택에서 가려진 화면은 `process_mode = DISABLED`, 보이지 않는 화면의 애니메이션 정지 | TEST_PLAN LK-T07 |
| OFF-2 | 허브의 NPC·장식 애니메이션은 화면 밖이면 처리 중지(`VisibleOnScreenEnabler3D`) | LK-T07, BENCH-02 비교 |
| OFF-3 | 퍼즐 진입 시 허브 인스턴스 해제(ARCHITECTURE §7.3 — 탐험 PlayerController 없음) | LK-T02 |
| OFF-4 | 일시정지 메뉴·보호자 공간에서 3D 처리 정지(`get_tree().paused` — 소유자 GameManager, 적용은 Main 하나: ARCHITECTURE §5.14.2 GM-7, QD-11) + 퍼즐 SubViewport 갱신 멈춤(§5.10 SV-2 ③) | ES-T01·ES-T12, PB-T10 |
| OFF-5 | 창이 포커스를 잃으면 `Engine.max_fps` 10으로 낮춤(노트북 배터리·열 — 제안, 설정 `audio.mute_when_unfocused`처럼 켬/끔) | 수동 확인 |
| OFF-6 | 정적인 메뉴 화면에서 `OS.low_processor_usage_mode`(존재 확인 B5 probe2) 사용 검토 — 3D 배경이 움직이면 해당 없음 | P7 측정 후 |
| NODE-1 | 칸마다·소품마다 노드를 만들지 않는다(MM-1~4) | PB-T05 |
| NODE-2 | 블록 편집기는 블록 위젯을 재사용(풀)하고 화면 밖 줄은 그리지 않는 방식을 검토(300노드 프로그램 기준 `node_count` 예산 안이면 불필요) | BENCH-01 |
| NODE-3 | 장시간 실행 중 노드 수가 늘지 않는다 | PT-05 |

### 5.10 퍼즐 SubViewport · 한글 동적 폰트의 숨은 비용 — 상한과 정책 (수정 라운드 2 — R3 AR3-017)

**왜**: 퍼즐 3D는 BoardView 사각형의 SubViewport다(D-037, ADR-0020). 그 물리 크기 = 사각형 논리 크기 × 캔버스 최종 배율 × `render_scale`이라 **고해상도 화면에서 상한 없이 커진다** — 4K(3840×2160)·UI 배율 1.5에서 3D 타깃이 약 2000×1700 px(≈ 3.4 MP)를 넘는다(R3 계산, 미실측). 저사양 내장 GPU는 채움률이 먼저 막힌다. 또 v0.2는 편집만 하는 동안·보상 모달 아래에서도 매 프레임 다시 그렸다. 한글 OFL 동적 폰트는 처음 보는 글자를 그 자리에서 래스터화하고 UI 배율이 바뀌면 다시 래스터화한다 → 끊김(추정 — 미실측). 아래 값은 **제안**이며 수치는 Phase 2·3 측정(BENCH-09·BENCH-10)과 RD-LOW 결과로 확정한다(U-PP-15·16).

| # | 정책 | 값(제안) | 확인 |
|---|---|---|---|
| SV-1 | **SubViewport 물리 픽셀 상한**(품질 프리셋별, §6 표): 계산한 크기 `w × h`가 상한 `P_max`를 넘으면 `render_scale_eff = render_scale × √(P_max ÷ (w × h))`로 **가로·세로를 같은 비율로** 줄인다(TextureRect가 늘려 보여 줌 — 4K에서 3D만 조금 부드러워지고 UI 글자는 물리 해상도 그대로). 상한은 창 크기·UI 배율·화면 배율이 바뀔 때마다(ADR-0020 100 ms 디바운스) 다시 계산 | `low` **1.0 MP** · `medium` **2.1 MP**(1920×1080 전체와 같은 양) · `high` **3.7 MP**(2560×1440). **셈(v0.5.2 — Queen D-058 Q-C2c, P3-C N-C05)**: 1 MP = 10⁶ px(10진 — 2.1 MP ≈ 1920×1080 = 2,073,600). 상한을 넘으면 같은 비율로 줄인 뒤 **내림**(상한을 넘지 않게), 넘지 않으면 반올림, 한 변 ≥ 64 | PB-T10, PT-AB(4K·배율 1.5 행) |
| SV-2 | **갱신 빈도**: ① 실행 중(RUNNING·STEPPING·WAITING·ENDING)·카메라 이동·보드 애니메이션 중 = 매 프레임(`UPDATE_ALWAYS`) ② 편집만 하는 동안(IDLE·끝 상태 — 보코 숨쉬기·구름 박자 표시만) = **30 Hz**(두 프레임에 한 번 `UPDATE_ONCE`. 품질 `high`는 편집 중에도 매 프레임 — §6 표, v0.5.1 Queen D-056 C-9: 이 줄이 정본이고 UI_UX_SPEC §4.6의 갱신 모드도 이것을 따른다), `reduce_motion`이면 상태가 바뀔 때만 — **그리고 크기 변경·퍼즐 3D 씬이 들어올 때·카메라가 바뀔 때(위에서 보기)도 한 번**(v0.5.2 — Queen D-061, P3-V N-V16: 상태 변화만이면 빈 회색이 남았다) ③ 화면을 덮는 모달(보상·설정·보호자 공간) 아래이거나 **트리 일시정지 중** = **갱신 멈춤**(`UPDATE_DISABLED` — 마지막 그림 유지. 일시정지 중엔 트윈도 멈춰 같은 그림이다, QD-11). **구현 해석(v0.5.2 — Queen D-058 Q-C2c, P3-C N-C04)**: "30 Hz" = 60 FPS의 두 프레임에 한 번 `UPDATE_ONCE`, 사이 프레임은 `UPDATE_DISABLED`로 **명시**(ONCE가 한 번 그린 뒤 스스로 꺼지는 엔진 동작에 기대지 않음 — headless에서 시험 가능). 트리 일시정지 = `NOTIFICATION_PAUSED`와 프레임마다 `get_tree().paused` 읽기 둘 다. ①의 "카메라 이동"에는 스테이지 시작 소개(1.2 s)도 든다(R-β B22) | 위 | PB-T10, BENCH-01 편집 구간 `cpu_render_ms`·`gpu_util_pct` 비교 |
| FN-1 | **한글 글리프 사전 워밍**: 부팅 직후(메인 메뉴 뒤, 입력 가능 표식 뒤라 초기 로딩 시간에 넣지 않음) Core 카탈로그 현재 로케일 문장의 글자 집합 + 자주 쓰는 한글 음절(목록 = Phase 1에 카탈로그에서 뽑음)을 UI 글꼴 크기 단계별로 한 번 그려 글리프 캐시를 채운다. 모듈 문장은 월드 진입 로딩 화면에서 같은 방식 | 첫 글리프 지연 `first_glyph_ms` ≤ 16.7 ms(TX-6 기준 그대로) — 넘으면 OPT-6c(미리 굽기) | BENCH-10 |
| FN-2 | **UI 배율 변경은 설정 화면에서만**(실행·전환 중에는 바꾸지 않음) + 바꾼 직후 FN-1 워밍을 다시 한다 — 재래스터 끊김이 아이가 보는 장면(퍼즐 실행·허브 이동)에서 나지 않게 | 배율 변경 직후 프레임 시간 스파이크 ≤ 2프레임 | BENCH-10 |
| FN-3 | **MSDF(다채널 거리장) 검토**: `FontFile` MSDF는 크기와 무관하게 한 번 굽기라 배율 변경 재래스터가 없다 — 대신 작은 글자 선명도·한글 복잡 글자 모양·첫 생성 비용이 문제일 수 있다. FN-1·2로 기준을 못 맞추면 MSDF를 BENCH-10에서 비트맵과 비교해 채택 여부를 정한다(사용자 승인 대상 아님 — 성능 기법) | 비교 지표: `first_glyph_ms`, 글꼴 메모리, 48 px 이하 글자 스크린샷 사람 확인 | BENCH-10, U-PP-16 |

- 이 절의 비용은 예산 표(§5.1 SC-PUZZLE `≤ 192 MiB(렌더 타깃 1개 추가 포함)`)와 PT-AB 판정을 바꾸지 않는다 — **상한이 있는 상태로** PT-AB를 잰다(상한 없는 A와 B를 비교하면 4K에서 A가 근거 없이 불리해진다).
- SubViewport 갱신을 멈춰도 시뮬레이션·VM은 영향 없다(D-005 — 3D는 결과를 따라갈 뿐). 실행이 시작되면 ①로 돌아간다.

---

## 6. 품질 설정 값 (`settings.display.quality` — DATA_MODEL §12.4 "값은 PERFORMANCE_PLAN")

| 항목 | `low` | `medium` (RD-NORMAL 권장) | `high` |
|---|---|---|---|
| 실시간 그림자 | 끔 + 발밑 원형 그림자(SH-4) | Directional 1개, 30 m(퍼즐 = 카메라 맞춤 거리 — §5.4 SH-3), 2048 | PSSM 2분할, 50 m(퍼즐 = 같은 규칙), 4096 |
| 3D MSAA | 2×(v0.6.8 — 전에는 끔) | 2× | 4× |
| 퍼즐 SubViewport `render_scale`(ADR-0020) | 1.0(v0.6.8 — 전에는 0.75) | 1.0 | 1.0 |
| 퍼즐 SubViewport **물리 픽셀 상한**(§5.10 SV-1 — 넘으면 같은 비율로 축소, 수정 라운드 2) | 1.6 MP(v0.6.8 — 전에는 1.0) | 2.1 MP | 3.7 MP |
| 퍼즐 SubViewport **편집 중 갱신**(§5.10 SV-2 — 실행 중은 언제나 매 프레임, 모달 아래·트리 일시정지 중은 멈춤) | 30 Hz | 30 Hz | 매 프레임 |
| 허브·메뉴 3D 해상도 배율(`Viewport.scaling_3d_scale`) | 1.0(v0.6.8 — 전에는 0.75) | 1.0 | 1.0 |
| 허브 소품 밀도(MultiMesh `visible_instance_count` 비율) | 75 %(v0.6.8 — 전에는 60 %) | 100 % | 100 % |
| 소품 보이는 거리(`visibility_range_end`) | 40 m | 60 m | 80 m |
| glow | 끔 | 끔 | 켬(약하게) — **퍼즐 SubViewport는 품질과 상관없이 끔**(v0.5.2 — Queen D-058 Q-C1: P3-C 실측 high에서 퍼즐 화소 80.6 %가 순백, 같은 장면 glow 끔 = 0 %. 원인은 Compatibility SubViewport의 glow 합성으로 추정 — 더 파지 않음. 허브·메뉴(루트 뷰포트)는 그대로) |
| 입자 양 | 50 % | 100 % | 100 % |
| 프레임 제한 | vsync 켬 + `max_fps` 60 | 〃 | 〃 |
| UI | 품질과 무관(글자 선명도 유지 — UI는 언제나 물리 해상도) | 〃 | 〃 |

- **v0.6.8 — 첫 실행 기본 = 자동(D-194, U-PP-06을 앞당김)**: `display.quality_auto`(기본 참)면 `QualityAdvisor`가 그래픽 칩 이름으로 시작 화질을 고른다 — Apple · 새 외장 그래픽 = `high` · 그 밖 외장과 새 내장(Iris Xe · Radeon Graphics) = `medium` · Intel HD/UHD와 모르는 칩 = `low`. 고른 뒤 느리면 `QualityGuard`가 내린다: 3초 동안의 틀 시간 가운데값 > 26 ms가 두 번 잇따르면 한 단계(높음 → 보통 → 낮음 → **가벼운 낮음** = MSAA 끔 · 퍼즐 배율 0.75와 1.0 MP · 소품 60 %). 다시 올리지 않고 저장하지 않는다. 직접 고른 보통 · 높음은 건드리지 않는다.
- **v0.6.8 — `low`를 또렷하게 한 근거**: 저사양 기준 PC(Intel UHD 620, Core 0.3.2의 그림)에서 허브 여유 틀 p50은 배율 0.75 = 7.0 ms · 1.0 = 4.6 ms로 줄여 그리는 쪽이 더 느렸고(M4도 같은 방향), `medium`(MSAA 2× · 그림자 · 배율 1.0)의 GPU p95가 허브 12.1 · 최악 퍼즐 14.8 ms로 예산 25 ms 안이었다(`docs/release/perf/data/2026-12-20_RD-LOW-01_P7`의 pt06). 새 `low`는 그 `medium`보다 가볍다(그림자 없음). **다만 0.5.0의 늘어난 그림으로 저사양 PC에서 다시 재지는 않았다** — 판정 불가로 적는다.
- (v0.6.7까지) 기본값이 `low`였던 이유: 첫 실행에서 저사양 PC가 버벅이면 아이가 바로 지친다. 일반 PC 사용자는 설정(보호자 공간)에서 올린다. **자동 품질 감지**(첫 실행에서 몇 초 측정해 권장값 제안)는 v1 범위 밖 제안(U-PP-06).
- `Viewport.scaling_3d_scale`·MSAA가 Compatibility 렌더러에서 기대대로 동작하는지는 미확인 → Phase 2 첫 주에 확인하고, 안 되면 이 표의 해당 칸을 지운다(U-PP-07). **v0.5 P2 실측(M4 — `docs/release/perf/P2_M4_2026-11-30.md`, P2-D N-D17)**: 둘 다 값이 적용된다(결과 `settings.quality_applied`) — 칸을 지우지 않는다. 다만 여유 측정 허브 1920 low에서 배율 1.0 830 FPS · **0.75(low 값) 378** · 0.5 407로 0.75가 더 느렸다(Compatibility의 배율 < 1은 중간 렌더 타깃 + 확대 복사를 더한다고 추정 — M4에서는 `gpu_bound_sweep` 판단 불가). Queen Q-D3: **Windows 기준 기기 측정 뒤 low의 `scaling_3d_scale`을 정한다 — 그때까지 0.75 유지**. 그림자를 켜는 품질의 화면 바램은 §5.4 "Compatibility 렌더러의 그림자 광원 합성"으로 고쳤다(Queen Q-D1 → 수정 라운드 V-1).
- **적용 범위(v0.5 — P2-C N-C07)**: `QualityPresets.apply(quality, content_root, viewport)`가 이 표의 3D 칸(MSAA·`scaling_3d_scale`·그림자·소품 밀도·보이는 거리·glow·입자 양·발밑 그림자)을 그룹(§5.4)으로 적용한다. 프레임 제한(vsync·`max_fps`)은 품질과 무관하게 설정 서비스 몫이고, 퍼즐 SubViewport 칸(`render_scale`·픽셀 상한·편집 중 Hz)은 표 값만(`values()`) — 적용은 P3(PB-T10).
- 판정 설정: RD-LOW는 `low`, RD-NORMAL은 `medium`에서 §1.1 기준을 판정한다. 다른 품질 값은 참고로 기록한다.

---

## 7. 벤치마크 씬과 자동 측정

### 7.1 벤치마크 목록

| ID | 이름 | 내용(최악 장면) | 실행 방식 | 길이 · 외부 타임아웃 | 쓰는 곳 |
|---|---|---|---|---|---|
| BENCH-00 | `empty_baseline` | 빈 3D 장면 + PerfSampler만 | 창 모드 | 33 s · 90 s | 계측 비용 기준선 |
| BENCH-01 | `worst_puzzle` | 퍼즐 화면 최악: **16×16 보드**(스키마 상한, F-7), 높이 0~9 섞음, **엔티티 128개**(BRIEF §5 메커닉 전부 — 컨베이어 연쇄·`timed_platform` 포함), 프로그램 영역에 **300노드** 프로그램 표시, `repeat_forever` 실행을 **3배속**으로 돌리는 중, 21:9가 아니면 기기 기본 해상도 전체 화면. **v0.6.2 — 카드 인수(D-134 · BUG-0090, 구현 P7-K)**: 실제 장면 `bench_puzzle`은 `--card=open|closed`(기본 `open` — 새 블록 카드가 떠 있는 화면, Phase 3~6 기록과 이어진다 · `closed` = 측정 창 전에 카드의 「알았어!」 단추로 닫은 화면 — 아이가 오래 보는 화면). 두 설정 모두 화면을 열기 전에 그 스테이지 블록을 벤치 저장의 "본 블록"에서 뺀다(카드가 늘 같은 조건으로 뜨게). 실행 이름 종류 조각 끝 `_closed` · 결과 `content_stats.card*`(§7.2) | 창 모드 | 워밍업 3 s + 30 s · 120 s | PT-04, 예산 SC-PUZZLE, ADR-0020 A/B 비교 |
| BENCH-02 | `worst_hub` | 4개 허브 중 가장 큰 섬 + 소품 25 % 더 많게 만든 견본, NPC 전원, 보코가 정해진 경로를 달리기·점프로 한 바퀴(결정적 대본), 카메라 고정 경로, 바람 깃발 등 연출 켬. **v0.5 P2 실제 장면** = `tests/performance/bench/bench_hub.tscn`(조립된 시험 허브 — 보코·NPC 2 절차 리그·P2-A 소품·카메라, 섬 한 바퀴 달리기 + 2.5 s마다 점프 대본, 제품 InputMap 액션, `--scene=`, 결과 `settings.content = "scene:…"`, P2-D). **v0.6.0 — 실제 월드 허브(Queen D-127 Q-PB-8, 구현 단계 1 P7-K)**: 제품 셸(main.tscn + App.boot, 프로필 bench)로 실제 출시 모듈 허브 하나에 들어가 잰다. 허브 = **가장 무거운 허브** — P6 M4 기록에서 draw call · 여유 틀이 가장 큰 공장 `robo_factory` 허브(바람방울 8개 `hub.collectibles` 포함, `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` 4절). 1차 RD-LOW 값에서 다른 허브가 더 무거우면 그 허브로 바꾸고 이 칸에 적는다. 대본 = 보코가 정해진 경로로 허브를 한 바퀴(달리기 · 점프 — 결정적), NPC · 바람방울 반짝 · 효과음 그대로. 옛 시험 허브 장면 `bench_hub.tscn`은 **A/B 기준으로만** 남긴다(P2~P6 기록과 같은 장면끼리 비교 — 결과 `settings.content`로 가린다) | 창 모드 | 3 s + 30 s · 120 s | PT-04, 예산 SC-HUB |
| BENCH-03 | `world_map_full` | 월드맵에 섬 8개(4 + 견본 4) — 자리 자동 배치까지(MODULE_SYSTEM §10.2 전제), 카드 썸네일 자원 모두 로드(v0.5.6 — 제품 월드맵 0.2.x는 썸네일을 그리지 않고 `WorldCard.thumbnail_ref`만 푼다 · 섬 = 절차 메시. 그래서 벤치가 자원을 로드해 쥔다 — 제품이 그리게 되면 그 장면으로 잰다, Queen D-106) | 창 모드 | 3 s + 30 s · 120 s | PT-04, SC-MAP |
| BENCH-04 | `menu` | 메인 메뉴(3D 배경 섬). **v0.6.0 정의(Queen D-127, 구현 단계 1 P7-K — 새 장면 `tests/performance/bench/bench_menu.tscn`)**: 제품 셸(main.tscn + App.boot, 프로필 bench)로 부팅해 **메인 메뉴가 입력 가능해진 뒤** 그 화면에 머문다 — 배경 섬 연출 그대로, 입력 · 커서 움직임 없음(결정적). 저장 = 돌아온 사용자(네 월드를 연 저장 — 첫 실행 화면 없이 메인 메뉴, BENCH-08과 같은 저장). 결과 `settings.content = "scene:…/bench_menu.tscn"` | 창 모드 | 3 s + 30 s · 120 s | PT-04 · PT-06, SC-MENU |
| BENCH-05 | `transition_cycle` | 대본 한 바퀴: 메인 메뉴 → 월드맵 → 월드 k 허브 → 미션 수락 → 스테이지(기준 해답을 3배속으로 실제 표현과 함께 실행) → 보상 → 허브 → 월드맵 → 다음 월드 … 4개 월드. 전환마다 표식·검사점(월드맵 idle 상태) | 창 모드(벤치 빌드) | 1바퀴 약 3~5분(추정) · 바퀴당 600 s | PT-01·02·03 |
| BENCH-06 | `soak` | BENCH-05를 정해진 시간 동안 반복 + 퍼즐에서 Run/Stop/Reset 50회 묶음, 언어 전환, 일시정지 메뉴 열고 닫기, 저장(전용 프로필). **v0.6.0 대본 · 검사점(Queen D-127, 구현 단계 1 P7-L — 새 장면 `tests/performance/bench/bench_soak.tscn`)**: **1바퀴** = 월드맵 → 지도 순서 네 월드마다 [허브 → 미션 수락 → 그 월드의 **고정 스테이지 1개** 진입 → (첫 월드에서) Run/Stop/Reset 50회 묶음 → 기준 해답 실행(3배속 · 실제 표현) → 보상 → 허브 → 월드맵] → 언어 ko → en → ko 한 번 · 일시정지 메뉴 열고 닫기 한 번 → **검사점**. 스테이지를 바퀴마다 바꾸지 않는다(바퀴 끝 상태가 같아야 L-2 정확 판정이 선다 — 보상 · 업적은 첫 바퀴에만 생기고 그 뒤 상태가 같다. 처음 2바퀴 예열이 이것을 덮는다). 저장 = 제품 저장 흐름 그대로, 측정 전용 프로필(MC-7). **검사점** = 바퀴 끝 월드맵 대기(전환 끝 + 2 s): `node_count` · `object_count` · `resource_count` · `orphan_nodes` · `static_mem_mib` · `video_mem_mib` · EventManager 연결 수 합 · BokoLog ERROR 줄 수 + 표식 `BOKO_MARK soak_checkpoint lap=<n>`(런처 RSS 표본을 이 시각에 맞춘다 — 엔진에 RSS API가 없다, B5-E3). 검사점은 그때마다 결과 폴더에 덧붙여 쓴다(크래시가 나도 앞 검사점이 남게). 길이 = 2 h(인수로 바꿈), 2 h에 20바퀴가 안 되면 20바퀴까지(상한 = 길이 + 540 s). **v0.6.2** — 장면 인수(`--soak-s` · `--soak-laps` · `--soak-pass=stages`) · 장면 함수 · 검사점 파일 · 표준 출력 표식의 정본 = `docs/phase-reports/PHASE7_NOTES_L.md` 0절(P7-L), 실행기 연결 = P7-K. 스테이지 패스(`--soak-pass=stages`)는 soak 바퀴와 다른 실행이고 pt03 · pt04 · pt05 · pt06 어디에도 넣지 않는다(PT-02 자료) | 창 모드(벤치 빌드) | 2 h(§8 PT-05) · 2 h + 10 min | PT-05(`judge_perf.py pt05`) |
| BENCH-07 | `vm_microbench` | CODING_ENGINE §5.12 시험 프로그램 묶음(미로·감지 최악·명령 없는 반복·12겹 중첩) **+ 최악 보드 forever**(v0.5.3 — `forever{v1 += 1}`을 BENCH-01 최악 견본 16×16·엔티티 128에서, 반복 상한 10)을 HeadlessRunner와 같은 조립(한도 사본 `frame_time_cap_ms` 0)으로 각 1,000회(측정 실행. CI C6 안의 TEST_PLAN PB-T07은 같은 묶음 각 100회 기록 전용 — v0.5.1 Queen D-056 C-14). **방법 v2(v0.5.3 — VM-P5, Queen D-064)**: `vm_us_per_step` = **tick 루프만**의 µs ÷ 단계(조립·prepare·검증은 `setup_usec_per_run`으로 따로 — v1은 빈 프로그램 조립 평균을 빼는 방식이라 짧은 실행이 조립 비용에 끌렸다), 결과 `method: tick_loop`·`schema_version` 2 — v1 값과 비교하지 않는다 | **headless**(CPU만 — 결과 유효) | 60 s · 180 s | §5.7 |
| BENCH-08 | `boot` | 실행 → 메인 메뉴 입력 가능(표식) → 종료. 냉시작 5회 + 온시작 5회. v0.6.0: P7 초기 로딩 판정 값(벤치 빌드 `bench_boot` — §2.2) | 런처(바깥 시계) | 회당 60 s 타임아웃 | PERF-013·019 |
| BENCH-09 | `puzzle_view_ab` (**Phase 3**) | 퍼즐 3D 배치 방식 비교(ADR-0020·BRIEF D-037): **방식 A** = BoardView 사각형의 SubViewport(`own_world_3d`, TextureRect, 물리 해상도 직접 계산) / **방식 B** = 전체 화면 3D + 카메라 투영 오프셋, 코딩 패널이 위를 덮음. 같은 BENCH-01 보드·프로그램·카메라, 품질 `low`·`medium` 각각(v0.6.2 — 같은 `--card` 인수) | 창 모드 | A·B 각 5회 × 3 s + 30 s · 회당 120 s | §8 PT-AB, ADR-0020 재검토 조건 |
| BENCH-10 | `font_warmup` (**Phase 1 첫 측정 · Phase 2 확정**, 수정 라운드 2 — AR3-017) | 한글 동적 폰트 비용: ① 냉시작·온시작 각각 메인 메뉴 → 처음 보는 문장 화면 10종(보호자 공간·도움말 등 긴 문장) 순회, 화면마다 첫 프레임 `frame_ms`·`first_glyph_ms` ② 설정에서 UI 배율 1.0 → 1.25 → 1.5 바꾼 직후 120프레임 `frame_ms` ③ FN-1 워밍 켬/끔 ④ (FN-3 필요 시) 비트맵 vs MSDF | 창 모드 | 화면당 3 s · 전체 180 s | §5.10 FN-1~3, TX-6 |

- **대리 장면(v0.5 — P2-C N-C11)**: 퍼즐(BoardView = P3)·허브 견본 모듈(P4)이 없는 동안 BENCH-01·BENCH-02는 예산 표 최악 조건을 흉내 낸 절차 장면(`tests/performance/bench/bench_scenes.gd`, 결과 `settings.content = "standin"`)으로도 돈다 — **실제 장면 결과와 한 표에 섞지 않는다**(보고 양식에 칸). BENCH-00 빈 장면은 `content = "empty"`. 실행기 `tests/performance/bench/bench_runner.{gd,tscn}` 인수: `--bench=`·`--rep=`·`--quality=`·`--measurement=real_use|headroom`·`--warmup=`·`--window=`·`--bench-out=`·`--run-id=`·`--scene=`·`--render-scale=`·`--device-*`·`--build-*`. 장면 루트에 `bench_prepare(args)`·`bench_animate(t)`가 있으면 부른다.
- **v0.5.2 퍼즐 실제 장면(P3-M — `PHASE3_NOTES_M.md` §5)**: BENCH-01 `--scene=res://tests/performance/bench/bench_puzzle.tscn` = 제품 셸(main.tscn + App.boot, 프로필 bench) + 견본 모듈 `perf_worst`(16×16·높이 0~9·엔티티 128, 메커닉 18종) + 퍼즐 화면(CodingEditorScreen·BlockEditor·BoardFrame SubViewport·PuzzleStage·절차 보코 리그) + 300노드 무한 반복 3배속(결과 `settings.content = "scene:…/bench_puzzle.tscn"`). BENCH-09 = 같은 장면의 방식 A(제품) / **방식 B(비교용 Mock** — 루트 뷰포트가 퍼즐 세계를 그리고 SubViewport 3D를 끔, 제품에 들어가지 않음). 제품 퍼즐에는 `vm_sim`·`editor` 계측 지점이 아직 없어 벤치가 `_process`를 끄고 같은 일을 대신 부른다(변경 요청 CR-M1 — 제품 계측 지점은 P3-J 몫).
- **v0.5.7 BENCH-05 P6 부분(P6-M — `PHASE6_NOTES_M.md` N-6M-01 · Queen D-122)**: Phase 6 다듬기 측정 셋은 따로 번호를 주지 않고 BENCH-05 우산 밑에 둔다(BENCH-10은 `font_warmup`이 쓴다). 실행기 인수 `--p6=ui|status|music` → 장면 `tests/performance/bench/bench_p6.tscn`, 결과 `bench_id` = BENCH-05 · `settings.p6` = 부분 이름. **ui** = 메인 → 월드맵 → 허브 → 첫 스테이지 → 기준 해답 실행 → 보상 → 허브 · 모달 넷 열고 닫기 · 보코 동작 · 알림, 틀마다 전환 덮개 안팎을 함께 적음(REQ-UI-016 끊김 기록 — §5.8 전환 중 끊김 대조) · **status** = 보코 상태 열고 닫기 10번(월드맵 위 · 허브 위 — 미리보기 해제와 자원 · 노드 · RSS) · **music** = 곡만 바꾸기 + 흐름 두 바퀴(곡 캐시 · RSS). 첫 기록 `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` 1~3절. Windows 런처에는 P6 부분이 아직 없다(N-6M-03).
- **BENCH-05 네 월드 런의 측정 창 읽는 법(v0.5.7 — P6-M 정본 요청 7)**: `bench_worlds` 런의 측정 창(허브 체류)은 **그 런이 마지막에 건너 들어간 다음 월드의 허브**다(결과 `content_stats.window_world` — 예: 모험 섬 런의 측정 창 = 공장 허브). P5 기록의 "허브 draw call" 줄은 측정 창 월드 이름으로 읽는다(P6 회귀 표는 `런>측정 창` 꼴로 적음).
- 최악 견본 데이터는 `tests/performance/fixtures/modules/perf_worst/`(모듈 형식 그대로, **모듈 검증 FULL을 통과**해야 한다 — 비현실적인 데이터로 재지 않게). 벤치 빌드에만 들어간다(§2.2).
- 대본 결정성: 카메라·보코 경로는 "측정 창 시작 뒤 경과 시간"의 함수로 정하고, 난수는 고정 시드(`AppConfig` 시드 — TEST_PLAN §1.3). `--fixed-fps`는 **쓰지 않는다**(실시간 동기화를 꺼서 FPS 측정을 망친다 — B5-E7 도움말 문구).
- **v0.6.0 — 벤치 전용 다시 그리기 계수기(BUG-0090 진단, Queen D-127 — 구현 단계 1 P7-K, 쓰는 쪽 P7-O1)**: 실행기 인수 `--redraw-counters`를 줄 때만(벤치 기능 태그 빌드의 벤치 코드 — 제품 코드에는 넣지 않는다) 측정 창 동안 장면의 모든 CanvasItem `draw` 신호와 Control `resized` 신호 횟수를 노드마다 센다. 세는 일 자체가 틀 시간을 늘리므로 **이 인수를 준 실행은 진단 전용**이다(결과 `settings.redraw_counters = true` — 요약 · 판정 도구는 판정 표에서 뺀다). 결과 칸은 §7.2.

### 7.2 결과 JSON 형식 `boko.perf_result` v1 (PerfSampler가 쓴다 — 실행 1회 = 파일 1개)

```json
{
  "format": "boko.perf_result",
  "schema_version": 1,
  "run_id": "20261128T043000Z-BENCH-02-r3-9f2c",
  "bench_id": "BENCH-02",
  "rep": 3,
  "started_at_unix": 1795833600,
  "warmup_s": 3.0,
  "window_s": 30.0,
  "build": { "core_version": "0.1.0", "git_commit": "abc1234", "git_dirty": false, "source": "build_info.json", "pck_sha256": "…",
             "godot_version": "4.7.2.stable.official.ed1daf0bf", "build_kind": "bench", "export_preset": "bench_windows" },
  "device": { "device_id": "RD-LOW-01", "class": "low", "os": "Windows 10 22H2", "cpu": "Intel Core i5-7200U", "threads": 4,
              "ram_mib": 4096, "gpu": "Intel(R) HD Graphics 620", "gpu_driver": "…",
              "video_api_line": "OpenGL API 4.6 … - Compatibility - Using Device: Intel - Intel(R) HD Graphics 620",
              "rendering_driver": "opengl3", "display": "1920x1080@60", "os_scale_percent": 125 },
  "settings": { "quality": "low", "resolution": "1920x1080", "window_mode": "fullscreen", "vsync": true, "max_fps": 60,
                "ui_scale": 1.0, "render_scale": 0.75, "measurement": "real_use" },
  "conditions": { "load_avg_1m_before": 0.4, "other_godot_processes": 0, "power": "ac", "notes": "" },
  "gpu_timer_supported": false,
  "frames": 905,
  "frame_ms": [33.1, 33.4, "…(측정 창의 모든 프레임)"],
  "first_entry_hitch_ms": 210.0,
  "samples": [ { "t_s": 0.0, "draw_calls": 118, "primitives": 71000, "objects": 260, "static_mib": 95.1, "video_mib": 61.0,
                 "texture_mib": 22.4, "buffer_mib": 9.8, "nodes": 812, "objects_total": 4100, "resources": 351, "orphans": 0,
                 "cpu_process_ms_1s": 3.9, "cpu_physics_ms_1s": 0.8 } ],
  "frame_cpu_gpu": { "cpu_script_ms": [1.2, 1.3, "…(프레임마다)"], "vm_sim_ms": [0.9, "…"], "player_ms": [0.0, "…"],
                     "editor_ms": [0.1, "…"], "hook_ms": [0.0, "…"],
                     "cpu_render_ms": [4.1, 4.3, "…"], "gpu_render_ms": [0.0, 0.0, "…"],
                     "measured_viewports": ["root", "puzzle_board"] },
  "marks": [ { "name": "hub_interactive", "t_ms": 5321, "args": { "world": "adventure_island" } } ],
  "result": "COMPLETED"
}
```

- `frame_ms` 원자료를 모두 남긴다(판정 스크립트가 백분위·1 % low를 다시 계산 — 기기에서 계산한 요약을 믿지 않는다).
- 런처가 같은 폴더에 `rss.csv`(`t_s,rss_kib`), **`cpu.csv`(`t_s,proc_cpu_time_s,proc_cpu_pct`)·`gpu_util.csv`(`t_s,gpu_util_pct,scope`)**, `marks.jsonl`(바깥 시각), `conditions.json`, `device.json`, `stdout.log`를 둔다. 판정 스크립트 출력은 `verdict_perf.json` + 표 `summary.md`.
- **CPU/GPU 필드**(수정 라운드 1, §1.2·§1.3): `samples[]`의 `cpu_process_ms_1s`·`cpu_physics_ms_1s`(1 s 표본 — 예전 이름 `process_ms`·`physics_ms`), `frame_cpu_gpu`의 프레임별 `cpu_script_ms`(+ 구간 4종)·`cpu_render_ms`·`gpu_render_ms`, 머리 `gpu_timer_supported`. 판정 스크립트 요약: 각 지표의 중앙값·p95·최대, `proc_cpu_pct`·`proc_cpu_pct_norm`·`gpu_util_pct`의 중앙값·최대, `gpu_timer_supported = false`면 GPU 칸 "미지원". 필드가 하나라도 없으면 그 실행 결과는 불완전(TEST_PLAN PB-T08이 형식을 검사).
- **v0.5에 더한 칸(Queen Q-C4 — P2-C N-C02, `schema_version` 1 유지 — 위 견본의 상위 집합)**: `samples_1s[]`(1 s CPU 표본 — 요약의 근거) · `summary{}`(기기에서 계산한 참고 요약 — GPU 미지원이면 `gpu_render_ms: "미지원"`. 판정·요약 도구는 원자료로 다시 계산한다) · `abort_reason` · `measurement_note` · `settings.content`(`empty`·`standin`·`scene:<경로>`)·`settings.quality_applied`(QualityPresets 적용 보고)·`settings.display_server`. TEST_PLAN PB-T08 글의 `cpu_process_ms`·`cpu_physics_ms` = 이 절의 `cpu_process_ms_1s`·`cpu_physics_ms_1s`.
- **빌드 출처(v0.5 — P2 수정 라운드 B-08·N-FX2-03, MC-6)**: 실행기가 정한다 — `--build-commit`·`--build-dirty` 인수(`source: "args"`) > 실행 파일 옆 `build_info.json`(벤치 빌드 — 빌드 스크립트가 커밋·dirty·파일별 SHA-256을 쓴다, `source: "build_info.json"`, `pck_sha256`) > 모름(`source: "none"`, `git_commit: "unknown"`, `git_dirty: null` — **false로 적지 않는다**). macOS 로컬 벤치 빌드도 `build_info.json`을 쓴다. 런처는 그 파일을 결과 폴더에 복사한다.
- **`transitions[]`(P4 — BENCH-05, P4-D N-D08 · P4-I2, `schema_version` 1 상위 집합)**: 전환마다 `{kind: world_enter|stage_enter, metric: world_enter_ms|stage_enter_ms|stage_exit_ms, world, stage, entry: first|return|cross, ms, ok, stale_cached[](이전 월드 전용 경로 중 `has_cached` 참), stale_checked, core_reloads, before·after{static_mib, rss_mib, resource_count, node_count, orphan_nodes}, max_frame_ms}` — 퍼즐에서 돌아온 재진입 = `kind world_enter · entry return · metric stage_exit_ms`, 측정 창 앞 전환 표식(`world_enter_request`→`hub_interactive` 등)은 `marks` 앞에. 판정 `tools/performance/judge_perf.py pt01`(PT-01 + `tests/performance/budgets.json` `transitions_ms` 예산 대조 — §5.8).
- `result` ∈ {`COMPLETED`, `ABORTED`(대본 오류), `TIMEOUT`(런처가 기록)} — `COMPLETED`가 아니면 그 실행은 판정에 쓰지 않고 실패로 센다.
- **v0.6.0 더한 칸(`schema_version` 1 상위 집합 — Queen D-127 단계 0, 이름 확정은 구현 작업자 P7-K · P7-L이 이 줄을 고친다)**: ① `redraw_counters`(§7.1 계수기 — `--redraw-counters` 실행만): `{window_s, nodes_counted, total_draw_per_s, total_resized_per_s, top: [{path, class, draw_per_s, resized_per_s}]}` — `top`은 `draw_per_s` 큰 순 최대 10개, `path` = 장면 루트 기준 노드 경로(파일 경로 · 사용자 경로가 아니다) ② `soak`(BENCH-06): `{laps, duration_s, checkpoints: [{lap, t_ms, node_count, object_count, resource_count, orphan_nodes, static_mib, video_mib, event_connections, error_lines}]}` — 검사점 줄은 실행 중에도 같은 폴더 `soak_checkpoints.jsonl`에 바로 덧붙인다 ③ 기기 칸 `model_recorded`(§4.3 — 제조사 · 모델은 동의 때만).
- **v0.6.2 확정 이름(구현 P7-K · P7-L — 위 v0.6.0 줄의 ① ②를 이 줄이 대신한다, `schema_version` 1 상위 집합)**: ① 다시 그리기 계수기 = `content_stats.redraw` {`nodes_counted` · `total_redraw_per_s` · `total_resized_per_s` · `top`(draw 많은 순) · `top_resized`(크기 바뀜 많은 순)} + `settings.redraw_counters = true`(진단 전용 — 판정 표에서 뺀다) ② `soak` = {`format: "boko.soak"` · `mode: "laps"|"stages"` · `laps` · `duration_s` · `soak_s_requested` · `laps_min` · `stopped: "done"|"time_cap"|"failed"|"stage_pass"` · `world_order` · `stages` · `checkpoint_file` · `checkpoints[]`}(+ 스테이지 패스면 `stage_pass_file` · `stage_pass[]`), 검사점 = {`format: "boko.soak_checkpoint"` · `lap` · `t_ms` · `wall_s` · `lap_ms` · `node_count` · `object_count` · `resource_count` · `orphan_nodes` · `static_mib` · `video_mib` · `rss_mib`(참고) · `event_connections` · `error_lines` · `warn_lines` · `presentation_timeouts` · `hook_errors` · `locale` · `stable` · `stable_wait_ms`} — 파일 `soak_checkpoints.jsonl` · `soak_stage_pass.jsonl` ④ 퍼즐 카드 = `content_stats.card`(요청 값) · `card_open_at_ready`(측정 직전 카드가 떠 있었나) · `card_blocks` · `card_close`{`shown` · `frames_to_show` · `closed_by` · `frames_to_close` · `overlay_after_close`} · `seen_blocks_reset` ⑤ `user_dir` = {`name`(마지막 조각 — 벤치 빌드는 `BoKo_bench`) · `path`(앞부분을 `%APPDATA%` · `$XDG_DATA_HOME` · `~`로 바꾼 경로 — 사용자 이름을 남기지 않는다)} · 실행기 끝 줄 끝 `userdir=<name>` + 퍼즐 벤치만 `card=<요청>:<open|shut>` ⑥ 런처 `rss.csv` = `t_s,rss_kib[,peak_kib][,footprint_kib]`(footprint 기본 1 s 표본 — D-134 Q-K-2, 빈 칸 = 못 읽음). **footprint 값은 결과 JSON에 없고 `rss.csv`에만 있다** — 판정 도구가 그 열을 읽는다.

### 7.3 기록 위치

| 무엇 | 어디 | 커밋 |
|---|---|---|
| 벤치 씬·대본·최악 견본·예산 표 기계 판독본 | `tests/performance/bench/`, `tests/performance/fixtures/`, `tests/performance/budgets.json`(§5 표를 옮긴 것 — 판정 스크립트 입력) | ✔ |
| 원자료(실행 폴더 전체) | `build/perf/<run_id>/` | ✘ (`build/`는 `.gdignore`·git 제외) |
| 판정용 원자료 보관본 | `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_<phase>/` — 판정에 쓴 실행 폴더를 압축 없이 복사(파일 크기가 크면 `frame_ms`만 남기고 `samples`는 1/10로 줄인 사본 + 원본 SHA-256). P7 기준 기기 결과 = `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_P7/<결과 이름>/`(아래 행) | ✔ |
| **기준 기기 결과 이름(v0.6.0 — Queen D-127 · 단계 0 계약 목록 2)** | `<YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>` — 날짜 = 그 계획을 시작한 날, `plan` = §2.4 이름, `commit7` = 벤치 빌드 `build_info.json` 커밋 앞 7자리. 같은 날 같은 계획을 다시 돌리면 끝에 `-2` · `-3`. 결과 폴더와 묶음(zip) 이름이 같다. 세션 메모 `session_notes.md`(단계별 시각 · 멈춘 까닭 · 사람이 본 화면 이상)를 그 폴더에 함께 둔다 — **측정값이 아니다** | — |
| **기준 기기 결과 회수(v0.6.0 — 사용자 D-128)** | 세션이 **측정 전용 가지** `perf/rd-low-<YYYYMMDD>-<n>`(그날 n번째 push)를 만들고, 그 가지에는 결과 폴더 하나만 `docs/release/perf/incoming/<결과 이름>/`으로 더해(다른 파일 0) 커밋 · push한다 — 개인 정보 검사(§4.3 규칙 — 지시서의 PowerShell 검사)가 0건일 때만. Queen이 맥에서 가지를 받아 검토한 뒤 위 보관본 자리로 옮긴다. **가지는 병합하지 않는다**. 검사에 걸리거나 push를 못 하면 USB로 맥 `build/perf/incoming/`(옛 방식 — `docs/release/perf/WINDOWS_BENCH_HOWTO.md`). SHA-256은 맥에서 가지 내용으로 계산한다(커밋 때 `.gitattributes`가 Windows 줄 끝을 LF로 바꿔 Windows 쪽 해시와 다를 수 있다) | 측정 전용 가지만(main ✘) |
| **기준 기기 벤치 zip(v0.6.2)** | `BoKo_bench_windows_<commit7>.zip` — `tools/development/build_windows_bench.sh --step all`로 깨끗한 `main`에서 만든다(Queen). 이름 · 크기 · SHA-256 · 커밋은 지시서 `docs/release/perf/RD_SESSION_GUIDE.md` 2절 표. 벤치 `override.cfg`는 사용자 폴더 이름을 `BoKo_bench`로 둔다(제품 `BoKo` — D-134 Q-K-1) | zip ✘(`build/`) · 표 ✔ |
| 측정 보고서 | `docs/release/perf/<YYYY-MM-DD>_<device_id>_<phase>.md` (§10.2 형식) | ✔ |
| Phase 게이트 증거 링크 | Phase 보고서(`docs/phase-reports/`)가 위 보고서를 링크(Queen) | — |

---

## 8. 성능 테스트 5종 (원문 §14 Performance Test — REQ-TEST-019~023)

모든 PT는 **벤치 빌드 + 기준 기기**에서 돈 것만 "달성/미달" 판정에 쓴다. 같은 절차를 M4에서 먼저 돌려 절차 자체를 검증하고(결과 꼬리표 "실측 M4, 기준 기기 아님"), headless로 돌 수 있는 누수 부분은 매 CI에서 회귀 테스트로 돈다(TEST_PLAN LK-T* — v0.6.0: 긴 반복 누수 정확 판정 LK-T11, TEST_PLAN §3.9).

**판정 스크립트 입출력(v0.6.0 — Queen D-127 · 단계 0 계약 목록 3, 구현 단계 1 P7-L — `tools/performance/judge_perf.py`)**:

- **명령**: `python3 -I tools/performance/judge_perf.py pt02|pt03|pt04|pt05|pt06 <결과 폴더…> [--out <폴더>] [--budgets <budgets.json>]`(`pt01`은 그대로 — v0.6.4: 입력 = BENCH-05 월드 전환 대본 결과만(PT-01 절차), 같은 폴더의 다른 벤치 · BENCH-05 P6 부분(`settings.p6`)은 빼고 `pt01.json` `excluded_runs`로 셈 · `pt02`는 v0.6.3 — P7-J). 입력 = 결과 폴더들 — 재귀로 찾고 `format`으로 가린다(파일 이름 무관). 기기 · 계획이 섞여 있어도 되고, 기기(`device.device_id` · `class`)마다 따로 판정한다.
- **출력**: `<out>/pt0N.json`(`format` = `boko.pt0N_verdict`) · `<out>/pt0N.md`(사람용 표) · 표준 출력 마지막 줄 `PT0N_RESULT: <값> device=<class> …`(아래 표). 종료 코드 0(판정을 냄 — 미달도 0) · 2(사용법 오류) — `pt01`과 같다.
- **판정 값(§3.3)**: 행마다 `MET` · `NOT_MET` · `UNDECIDABLE` · `REFERENCE_ONLY` · `NO_DATA` + 까닭 `reason`(예: `reps_short` · `unstable` · `not_reference_device` · `approx` · `no_reference_device` · `laps_short`). 행마다 **근거 경로** `evidence[]` = 입력 폴더 기준 상대 경로(결과 JSON · CSV — 절대 경로 · 사용자 경로를 쓰지 않는다).
- **기준 기기 규칙**: 달성 · 미달은 기준 기기 행만 — Phase 7은 `class: low`(RD-LOW — §4.1 D-128). 결과가 없는 등급(`normal`)은 그 행을 `UNDECIDABLE`(`no_reference_device` — 계획된 판정 불가)로 **남긴다**(지우지 않는다). M4(`ref_dev`) · 근사(`approx`)는 `REFERENCE_ONLY`. 예외: PT-05 누수 · 안정성은 그 OS 몫을 그 OS 기기로 판정한다(M4 = macOS 몫 — PT-05 기기 행).
- **판정 줄 꼴(v0.6.2 — P7-L N-L04)**: 기기 등급 행마다 표준 출력에 한 줄씩 내고, **마지막 줄 = `device=low`**(RD-LOW — Phase 7 판정 기기). 자료가 없는 등급도 줄을 낸다. **v0.6.3 — 자료 없는 등급 값**: pt03 · pt04 `normal` = `UNDECIDABLE`(`no_reference_device` — 계획된 판정 불가, D-128) · pt02 · pt05 · pt06 = `NO_DATA`.
- **카드 상태가 다른 실행(v0.6.3 — D-139)**: 결과 `content_stats.card_open_at_ready`가 요청한 카드 설정과 다른 퍼즐 실행은 pt03 · pt04 · pt06 어느 표에도 넣지 않고 `card_mismatch_runs`로 센다(설정 이름이 틀린 실행).
- **JSON 칸(v0.6.3)**: pt02 · pt03 · pt04 · pt05 · pt06이 더한 칸(`card` · `scene_key` · `card_mismatch_runs` · pt04 `role` · `worst_card` · `by_card` · `card_missing` · `base_verdict` · pt05 `static_memory` · `cells_undecidable` · pt02 `overall` · `exact_device_independent` 등) 정본 = `docs/phase-reports/PHASE7_NOTES_J.md` 6.2절 표. v0.6.4 칸(pt01 `results_read` · `excluded_runs` · pt04 `plan_part` · `planned_reps` · `small_window_rows` · pt06 스윕 `quality` · `other_quality_runs`) = `docs/phase-reports/PHASE7_NOTES_J2.md`.
- **예산 대조(경고)**: `budgets.json` `transitions_ms` · `runtime_budgets`를 읽어 `budget: ok|over|-` 열로 적는다 — 판정 값에 들지 않는다. **v0.6.6 — 확정 예산 대조(Queen D-157)**: `severity: fail`로 확정한 예산(§5.8 확정 표)도 PT 판정 값 · 종료 코드에는 넣지 않고, **기준 기기 등급(low · normal) 실행에서만** 따로 낸다 — `<cmd>.json` `budget_check`(`items[]` = 예산 × 기기: `status` MET · NOT_MET · NO_DATA · `value`(그 기기 행들 가운데 가장 나쁜 값) · `max` · `source`(가장 나쁜 행) · `evidence[]` · `over_rows`) · `.md` 절 · 표준 출력 PT 줄 **앞** `BUDGET_CHECK: <상태> budget=<이름> value=<값> max=<한도> unit=<단위> device=<class> id=<device_id> source=<행>`. 대조 코드가 있는 명령만: `pt01`(전환 세 행 + BENCH-08 `boot_to_menu_ms_cold|warm` · `module_discover_ms` — BENCH-08은 PT-01 입력 밖 그대로) · `pt03`(`rss_design_cap_mib` · `video_mem_mib`) · `pt06`(§1.3 다섯). `warn` 예산 · M4(`ref_dev`) · 근사 등급 실행은 줄이 없다(`skipped_devices`). P7 게이트의 예산 실패 기준 = 이 대조(§5.8 v0.6.0 "확정한 예산을 실패 기준으로").

| 명령 | 입력(계획 — §2.4) | 행 | 판정식 | 표준 출력 마지막 줄 |
|---|---|---|---|---|
| `pt02`(v0.6.3) | `soak` + `--soak-pass stages`(스테이지 패스 — §2.4) | 월드 × 허브 진입 | PT-02 정확 기준: 월드마다 기준 = 허브 **두 번째 진입** `nodes` — 그 뒤 진입이 크면 `NOT_MET`(`increased`), 작으면 통과 + `decreased` 표시 · 값, `orphans` = 0. **정확 기준이라 기기 등급과 무관 — 자료가 있는 기기 행을 모두 MET · NOT_MET으로 판정**하고 `overall` = 자료가 있는 행 가운데 가장 나쁜 값(NO_DATA 뺌) — **게이트는 이 값을 읽는다**(D-139) | `PT02_OVERALL: <값> devices=<등급,…>` 다음 마지막 줄 `PT02_RESULT: <값> device=<class> worlds=<n> increased=<k> decreased=<m>` |
| `pt03` | `p7`(BENCH-01~05) · `soak` | 장면 · 월드 × {RSS 최대 · footprint 최대(v0.6.1) · 정적 · 비디오 · 텍스처} | `max(rss_peak_mib, footprint_peak_mib) ≤ 1024` → 달성(v0.6.1 — D-131: 둘 중 큰 값 · footprint가 없으면 rss만 쓰고 표에 적음)(판정 목표 §1.1), 설계 상한 600 MiB 넘음 = 경고 열 | `PT03_RESULT: <값> device=<class> scenes=<n> over_design=<k>` |
| `pt04` | `p7` ①(v0.6.4 — ⑧ 최소 창 실행은 세션 `plan.json` `p7_small_window` · 실행 이름 창 태그로 가려 참고 행 `reference_small_window`로만 적는다: 판정 · 장면 수 · 반복 수에 들지 않고, 반복 수는 그 행 계획 `reps.small_window`와 대조 — 모자라면 `reps_below_plan`. `plan.json`이 없으면 가르지 않는다. v0.6.5 — 부하 통제 실패(MC-2 · §3.1) 실행은 무효(`invalid_runs` · `load_failed_runs`) — 반복 수에 들지 않는다) | BENCH-01~04 × 기기 등급(normal · low) | §1.1 PF-1~PF-3 — **OD-29 승인 전 기본값**: 일반 `fps_avg ≥ 60 ∧ low1_fps ≥ 48` · 저사양 `fps_avg ≥ 30 ∧ low1_fps ≥ 24`, 네 장면 모두 + 편차 한도(§3.2). **58.8 판정은 참고 열**(`reference_0_98`) — 판정 칸에 쓰지 않는다. 가장 나쁜 실행이 기준의 90 % 미만이면 `unstable_worst` 표시("달성(불안정)" — §3.2). **v0.6.2 — BENCH-01 퍼즐은 카드 열림 · 닫힘 두 설정 중 나쁜 값**으로 판정(D-134 — 둘 다 표에 적음, 장면 키 `puzzle:A:run` · `puzzle:A:run_closed`) | `PT04_RESULT: <값> device=<class> scenes=<n> reps=ok\|short` |
| `pt05` | `soak` | L-1 · L-2 · L-3 · L-4(기울기 셋) · L-5(둘) · L-6 · 안정성(크래시 · 타임아웃 · ERROR · `presentation_timeout` · `HOOK_*`) · 바퀴 수 | PT-05 표 그대로(20바퀴 미만 → `UNDECIDABLE` `laps_short`. v0.6.2 — 정적 메모리 칸이 0인 릴리스 템플릿 실행은 정적 기준 = `UNDECIDABLE` `static_unavailable`, D-135) | `PT05_RESULT: <값> device=<class> laps=<n> leak=ok\|fail\|unknown stability=ok\|fail` |
| `pt06` | `p7` ① ②(v0.6.4 — 스윕 ② 세 점 = 품질 low만 — ③ medium 여유는 섞지 않고 `other_quality_runs`로 셈) | 장면 × §1.3 지표 묶음(중앙값 · p95 · 최대) + 스윕 감소율 + 병목 판단(§1.2 `gpu_bound_sweep` 경계) | **보고형**(TEST_PLAN §6.4): 표가 빠짐없으면 `COMPLETE`, 빠진 칸이 있으면 `INCOMPLETE`(어느 칸인지 적음). §1.3 예산 = 경고 열 | `PT06_RESULT: COMPLETE\|INCOMPLETE\|NO_DATA device=<class> scenes=<n> over=<k>` |

### PT-01 월드 로딩 (REQ-TEST-019 · PERF-014 · PERF-008)

| 항목 | 내용 |
|---|---|
| 절차 | BENCH-05 대본에서 월드마다(4개 + Phase 5부터 리허설 `sky_garden`) ① 부팅 뒤 처음 진입(`world_enter_ms` 세션 첫) ② 퍼즐에서 돌아온 재진입(`stage_exit_ms`) ③ 다른 월드에서 넘어온 진입. 각 5회(실행마다 새 프로세스). 진입 전후 검사점에서 `static_mem_mib`·`rss_mib`·`resource_count`, ResourceManager 범위 내용, 이전 월드 전용 경로들의 `ResourceLoader.has_cached()`(B5-E6), Core 범위 리소스 로드 횟수 계측(ResourceManager 카운터) |
| 통과 기준 | **(정확)** 이전 월드 전용 경로 `has_cached` = false 전부 · Core 범위 재로드 0 · 진입 실패 0 / **(예산)** `world_enter_ms` 중앙값 ≤ 3 s (RD-LOW — v0.6.6 확정 · 실패 기준, §5.8 확정 표 · D-157) · 월드별 메모리 측정표 작성(PERF-018) |
| 자동화 | 자동(대본 + 판정 스크립트). 기기 위 실행은 사람이 런처를 한 번 시작 |
| 결과 | 월드 × (첫·재·교차 진입) 표: 중앙값(최소–최대), 전후 메모리, 정확 검사 결과 — **정확 검사는 검사한 경로 수를 함께 적는다**(v0.5.6 · Queen D-106: P5에서 월드 범위 `world:<id>` 경로가 허브 씬 1개뿐이라 "이전 월드 경로 `has_cached` 전부 false"가 전환마다 1경로 검사였다 — 0/1 × 60) |

### PT-02 스테이지 전환 (REQ-TEST-020)

| 항목 | 내용 |
|---|---|
| 절차 | 월드마다 가장 큰 보드 스테이지 1개 + 가장 작은 스테이지 1개 × (허브 → 스테이지 진입, 스테이지 → 허브 복귀, 보상 → 다음 스테이지) × 5회. 메모리 변화는 **모든 스테이지(44개, F-8)** 를 BENCH-06 한 바퀴에서 한 번씩 거쳐 잰다(v0.6.0: BENCH-06 `soak` 바퀴는 고정 스테이지 — 44스테이지 한 번씩 메모리 패스는 soak 바퀴가 아니라 따로 한 번 돈다, v0.6.2 — P7-L N-L07: **BENCH-06 장면 `--soak-pass=stages` 실행 1회**(soak 바퀴와 다른 실행) · 자료 `soak_stage_pass.jsonl`(표식 `soak_stage kind=map_start|hub_first|hub_after_stage|map_end`) · M4(P7-M)에서 1회) |
| 통과 기준 | **(정확)** 허브로 돌아온 검사점의 `node_count` = 같은 허브 **두 번째 진입** 검사점 값(v0.6.2 — D-135: 첫 진입에만 생기는 안내 · 처음 만드는 캐시를 기준에서 뺀다 — PT-05 워밍업 제외와 같은 꼴. **늘면 실패**, 줄면 실패는 아니되 무엇이 사라졌는지 측정 보고서에 적는다) · `orphan_nodes` = 0 / **(예산)** `stage_enter_ms` ≤ 1.5 s, `stage_exit_ms` ≤ 2 s(RD-LOW, 추정) · 전환 중 입력 유실 0 |
| 자동화 | 자동 — 노드 · orphan = `judge_perf.py pt02`(v0.6.3 — 게이트 값 `PT02_OVERALL`, 자료가 있는 기기 행 가운데 가장 나쁜 값 · D-139), 시간 예산 = `pt01`(`transitions_ms`) |

### PT-03 메모리 사용량 (REQ-TEST-021 · PERF-012 · PERF-018)

| 항목 | 내용 |
|---|---|
| 절차 | BENCH-01~04 실행 중 RSS(1 s 표본)·정적·비디오 메모리 최대값, BENCH-05 월드별 허브 체류 30 s 동안 최대값(월드별 측정표), BENCH-06 전 구간 최대값 |
| 통과 기준 | **요구(측정)**: 기준 기기별 대표 장면 최대 메모리가 기록됨 → 측정 요구 충족. **달성 판정**: `rss_peak_mib ≤ 1024` → 달성 / 넘으면 미달 + 원인(어느 장면·어느 자원)·대책 보고. 설계 상한 600 MiB 초과는 경고 |
| 자동화 | 자동 |
| 표 | 장면·월드 × {RSS 최대, 정적 최대, 비디오 최대, 텍스처, RSS+비디오}. v0.6.0 판정 출력 `judge_perf.py pt03`(이 절 머리 표) |

### PT-04 프레임 레이트 (REQ-TEST-022 · PERF-010 · PERF-011)

| 항목 | 내용 |
|---|---|
| 절차 | 기준 기기마다 BENCH-01~04를 판정 품질(RD-LOW `low`, RD-NORMAL `medium`)·실사용 측정(vsync 켬)으로 5회씩, 설정 순서를 번갈아. 같은 장면을 여유 측정(vsync 끔)으로 3회(참고) |
| 통과 기준 | §1.1: RD-NORMAL `fps_avg ≥ 58.8 ∧ low1_fps ≥ 48`, RD-LOW `fps_avg ≥ 30 ∧ low1_fps ≥ 24`, 4개 장면 모두. 편차 한도(§3.2) 안. **v0.6.0**: OD-29 승인 전에는 §1.1 계수 1.0(RD-NORMAL 평균 ≥ 60)으로 판정하고 58.8은 참고 열 — 판정 출력 `judge_perf.py pt04`(이 절 머리 표). D-128: RD-NORMAL 행 = 계획된 판정 불가. **v0.6.2 — D-134**: BENCH-01(퍼즐)은 카드 열림 · 닫힘(§7.1) 두 설정 각각 5 + 3회, 판정 = **둘 중 나쁜 값**(새 블록 카드도 아이가 실제로 보는 화면 — 기준을 줄이지 않는다), 보고서에 둘 다 |
| 자동화 | 자동(판정), 실행 시작은 수동 |
| 함께 보고 | `frame_ms_p95/p99/max`, `hitches_50ms`, draw call·프리미티브 vs 예산(§5.1), `first_entry_hitch_ms` |

### PT-05 장시간 실행 (REQ-TEST-023 · PERF-006 · REQ-PROC-171·173)

| 항목 | 내용 |
|---|---|
| 시간 · 반복 | **2시간**(PRD 예시값 채택, 추정 — 아이 한 세션 15~40분(PRD A-4)의 3배 이상 여유) · BENCH-05 바퀴를 끝없이 반복(바퀴당 3~5분 추정 → **24~40바퀴**). 바퀴마다 퍼즐 Run/Stop/Reset 묶음 50회, 언어 ko↔en 1회, 일시정지 메뉴 1회, 저장 여러 번. **최소 20바퀴**가 안 되면 시간을 늘린다 |
| 검사점 | 바퀴 끝 **월드맵 idle**(같은 화면·같은 상태)에서: `node_count`, `object_count`, `resource_count`, `orphan_nodes`, `static_mem_mib`, `rss_mib`, `video_mem_mib`, EventManager 시그널 연결 수 합계, BokoLog ERROR 줄 수 |
| 워밍업 제외 | 처음 2바퀴(캐시·셰이더가 채워지는 구간)는 기준선 계산에서 뺀다. 기준 검사점 = 3번째 바퀴 |
| 누수 판정 (모두 만족해야 "누수 없음") | **L-1 (정확)** 모든 검사점 `orphan_nodes` = 0 · **L-2 (정확)** 3바퀴 이후 모든 검사점의 `node_count` = 기준 검사점 값 · **L-3 (정확)** EventManager 연결 수 = 기준값 · **L-4 (추세)** 3바퀴~끝 검사점에 최소제곱 직선을 맞춘 `static_mem_mib` 기울기 ≤ **2 MiB/시간**, `rss_mib` 기울기 ≤ **10 MiB/시간**(v0.6.1 — D-131: **`footprint_mib`에도 같은 한도**를 걸고 둘 다 만족해야 한다. `footprint_mib`가 없는 실행은 L-4 · L-5 = 판정 불가), `object_count` 기울기 ≤ **1 %/시간**(기준값 대비) · **L-5 (경계)** 끝 검사점 − 기준 검사점: `static_mem` ≤ +8 MiB, `rss` ≤ +32 MiB · `footprint` ≤ +32 MiB(v0.6.1 — D-131)(PERF-008 "10회 전환 뒤 허용치"와 같은 값) · **L-6** `resource_count` 끝 − 기준 ≤ 2 (제안 — Godot 내부 캐시 흔들림 여유, 추정). **v0.6.2 — D-135**: ① 릴리스 템플릿 벤치 빌드는 `static_mem_mib`(`Performance.MEMORY_STATIC`)를 0으로 낸다 → 그 실행의 정적 메모리 L-4 · L-5 칸 = **판정 불가(측정 불가)**로 적고 RSS · footprint로 판정한다. 정적 메모리는 M4 headless 디버그 실행 값을 참고로 붙인다 ② 20바퀴 또는 2 h 미만 실행의 L-4 기울기는 참고만(판정 칸에 쓰지 않는다) ③ M4 PT-05는 다른 작업자 · Godot 프로세스가 없을 때만 돈다(MC-1) |
| 안정성 판정 (REQ-PROC-171) | 크래시 0(프로세스가 `result: COMPLETED`로 끝남), 외부 타임아웃 0, BokoLog ERROR 0, `presentation_timeout` 경고 0, `HOOK_*` 런타임 오류 0 |
| 자동화 | 자동. 결과 그래프(검사점별 메모리·노드 수)는 판정 스크립트가 CSV + 표로 낸다(그림은 선택) |
| 기기 | 기준 기기 각각. 기기가 없으면 M4에서만 → **macOS 누수 판정은 가능**(엔진·게임 코드의 누수는 대부분 플랫폼과 무관 — 추정), Windows·Linux는 "판정 불가"(드라이버 메모리는 플랫폼마다 다름). **v0.6.0 — D-128**: Windows 몫 = RD-LOW 2차 세션 `soak`(§2.4) — **D-149/D-154로 하지 않음**(v0.6.5): 영향 = Windows 몫은 판정 불가(미측정), macOS 몫 = M4(Windows 세션보다 먼저 시험 운전 — PHASE7_PLAN), Linux = 판정 불가. 판정 출력 `judge_perf.py pt05` |

- 기울기 기준의 근거: 2시간 동안 정적 메모리가 4 MiB 넘게 꾸준히 는다면 아이가 하루 몇 시간씩 쓸 때 문제가 커진다(추정). 측정 잡음(RSS는 OS 페이지 관리로 흔들림)을 고려해 RSS 기준을 정적 메모리보다 느슨하게 했다. 첫 측정 뒤 잡음 크기를 보고 조정한다(REQ-PERF-015).

### PT-06 CPU/GPU 사용량 프로파일 (원문 §10 핵심 목표 「CPU/GPU 사용량 모니터링」 · §13 P7 「CPU/GPU 프로파일링」 — REQ-PERF-009·017, 수정 라운드 1)

원문 §14의 5종에 들지 않는 **원문 §10·§13 P7 측정**이다(TEST_PLAN §2.2 X14).

| 항목 | 내용 |
|---|---|
| 절차 | ① 기준 기기마다 BENCH-01~04를 PT-04와 **같은 실행**에서(따로 돌리지 않음) §1.3 지표 묶음 ①~④를 수집 — 실사용 측정 5회 + 여유 측정(vsync 끔) 3회 ② **`gpu_bound_sweep`**: 여유 측정으로 BENCH-01·02를 3D 해상도 배율 1.0 / 0.75 / 0.5 각 3회(설정 번갈아 — MC-4) ③ P7: 에디터 바이너리 + 원격 디버거 프로파일러(T-7)로 BENCH-01·02 대표 30 s의 상위 함수 10개(스크립트·물리·렌더) 스크린샷·표(참고값 — 에디터 빌드는 판정에 쓰지 않음, §2.2) |
| 결과 | 장면 × {`cpu_process_ms_1s`·`cpu_physics_ms_1s`·`cpu_script_ms`(구간 4종)·`cpu_render_ms`·`gpu_render_ms` 또는 "미지원"·`proc_cpu_pct(_norm)`·`gpu_util_pct`} 중앙값·p95·최대 + 스윕 감소율 + **병목 목록**(장면마다 "CPU 한계: 스크립트/렌더 CPU" 또는 "GPU 한계" 판단과 근거 수치) |
| 판정 | **보고형**(TEST_PLAN §6.4): P2 REQ-PERF-009 = 지표가 오버레이·결과 파일·보고서에 값으로 있음, P7 REQ-PERF-017 = 대표 장면별 프로파일 + 병목 목록 있음. §1.3 예산은 P7 전까지 경고, P7에 실패 기준으로 올림(§5.8) |
| 기기 | 기준 기기 각각. M4 값은 "(실측 M4, 기준 기기 아님)". GPU 타이머 "미지원" 기기는 ④·⑤로 — 대체 사용은 사용자 확인(U-PP-13) |
| 기록 | §10.2 보고서의 "CPU/GPU 사용량" 표. v0.6.0 판정 출력 `judge_perf.py pt06`(이 절 머리 표). 에디터 프로파일러 ③은 M4만("기준 기기 아님" — D-127 Q-PB-9) |

### PT-AB 퍼즐 3D 배치 방식 A/B 프레임 시간 비교 (Phase 3 측정 항목 — ADR-0020 후속 1, BRIEF D-037)

원문 §14의 5종에 들지 않는 **설계 검증 측정**이다. 결과가 퍼즐 화면 구조(D-037)를 유지할지 다시 열지를 정한다.

| 항목 | 내용 |
|---|---|
| 목적 | 방식 A(SubViewport, 채택안)가 방식 B(전체 화면 3D + 투영 오프셋)보다 저사양에서 **프레임 시간 10 % 이상 불리하지 않은지** 확인. ADR-0020 계산값(1920×1080에서 3D 픽셀 A 0.85 MP vs B 2.07 MP)은 A가 유리하다고 예측하지만 렌더 타깃 1개 추가 비용(VRAM·복사)은 미측정 |
| 준비 | Phase 3 첫 주 스파이크로 B를 최소 구현(같은 BoardPresenter, 카메라 `frustum_offset`·`h_offset`만 다름 — 비교용 임시 코드이며 Mock으로 표시, 원문 §16-5·6). A는 실제 구현 |
| 절차 | BENCH-09: 같은 보드(BENCH-01 최악 견본)·같은 프로그램 실행(3배속)·같은 해상도에서 A·B를 **번갈아** 5회씩(§3.1 MC-4), 품질 `low`·`medium`. 해상도는 1920×1080 + 1366×768(+ 기기에 있으면 2560×1080 — 3D 영역이 가장 넓은 경우) + **3840×2160·UI 배율 1.5**(AP-5 — M4 상대 비교, §5.10 SV-1 상한을 켠 A와 B를 비교하고 상한을 끈 A는 참고로만). 편집 구간(실행 없이 10 s — SV-2 ② 30 Hz)과 실행 구간을 나눠 잰다(수정 라운드 2 — AR3-017) |
| 지표 | `frame_ms_p50`·`frame_ms_p95`·`fps_avg`·`low1_fps`(실사용 측정) + 여유 측정 `frame_ms_p50`(vsync 끔), `video_mem_peak_mib`, `draw_calls_med`, `subviewport_px`(실제 렌더 타깃 물리 크기 — SV-1 상한 적용 확인)·`subviewport_update_hz`(SV-2), `own_world_3d`에서 조명·그림자·안개가 기대대로인지 스크린샷 비교(ADR-0020 위험 항목) |
| 판정 | `Δ = (A의 frame_ms_p50 − B의 frame_ms_p50) / B의 frame_ms_p50`(여유 측정, 5회 중앙값끼리). **RD-LOW에서 Δ ≥ +10 %이면 ADR-0020을 다시 연다**(재검토 조건 그대로). Δ < +10 %이면 A 유지. p95도 같은 방향인지 함께 보고 |
| 기기 | **판정은 RD-LOW**(또는 사용자가 합의한 대체 환경 — PRD Q-01). M4에서도 같은 절차를 돌려 절차를 검증하고 값은 "(실측 M4, 기준 기기 아님)"으로 남긴다. RD-LOW가 없으면 Phase 3 보고서의 이 항목은 **"판정 불가 — A 유지(기본안), P7 RD-LOW 측정에서 재판정"** 으로 적고 해소 계획(어느 기기로 언제)을 함께 적는다. 이 항목은 **P3 보고서 필수 항목**(보고형 — TEST_PLAN §6.2 P3 행·§6.4, PRD CHG-16): 행이 4값 판정과 함께 있으면 보고 의무는 다한 것이고 그 안의 판정 불가는 REQ-UI-906 저사양 조건을 "미확인"으로 남겨 매 Phase 보고서의 미해결 목록에 다시 나온다. 행이 없으면 미실행 — 조용히 건너뛰지 않는다(R2-022) |
| 기록 | `docs/release/perf/<날짜>_<device_id>_P3_puzzle_view_ab.md` (§10.2 형식 + A/B 표). **v0.5.2 지금 기록**: M4 참고 `2026-12-07_M4-DEV_P3_puzzle_view_ab.md` — **판정 불가, A 유지(기본안), 기준 저사양 기기에서 재판정**(Queen D-064 Q-M3 — Windows zip 실행은 사람 몫). M4 Δ p50(여유 측정, 1920 창) = 실행 중 low +1.4 % · medium +6.6 % · 편집만 low +8.8 % · medium +6.3 %. 1366×768·3840×2160 UI 배율 1.5·실사용 A/B는 **미측정**(보고서 A/B 표에 행으로 남김) |

---

## 9. 해상도·화면 비율 테스트 매트릭스 (Phase 7 「다양한 해상도 테스트」 — REQ-TEST-026)

UI_UX_SPEC §4.5 표 + 확장. 검사 종류: **G** = 기하 검사(UX-A03 잘림·겹침, UX-A08 퍼즐 비가림, UX-A10 보드 맞춤 — UI_UX_SPEC §11.2), **S** = 기준 그림 비교(UI_UX_SPEC 기준 그림 48장 조합), **P** = 성능 참고 측정(BENCH-01 10 s, 1회 — 판정 아님, 해상도에 따른 비용 추세).

| 창(물리) | 비율 | UI 배율(자동) | 모드 | G | S | P | 실행 환경 |
|---|---|---|---|---|---|---|---|
| 1280×720 (최소, D-017) | 16:9 | 1.5 | Compact | ✔ | ✔ | ✔ | M4 창 모드 |
| 1366×768 | 16:9 | 1.406 | C | ✔ | — | ✔ | 〃 (RD-LOW 화면 흔함) |
| 1600×900 | 16:9 | 1.2 | C | ✔ | — | — | 〃 |
| 1920×1080 (기준) | 16:9 | 1.0 | Regular | ✔ | ✔ | ✔ | 〃 |
| 2560×1440 | 16:9 | 1.0 | R | ✔ | — | ✔ | 〃 |
| 3840×2160 | 16:9 | 1.0 | R | ✔ | — | ✔ | 〃 (M4 외장 화면 또는 창 크기만) |
| 1280×800 | 16:10 | 1.5 | C | ✔ | — | — | 〃 |
| 1440×900 | 16:10 | 1.333 | C | ✔ | — | — | 〃 |
| 1920×1200 | 16:10 | 1.0 | R | ✔ | ✔ | — | 〃 |
| 2560×1600 | 16:10 | 1.0 | R | ✔ | — | — | 〃 |
| 2560×1080 | 21:9 | 1.0 | R | ✔ | ✔ | ✔ | 〃 |
| 3440×1440 | 21:9 | 1.0 | R | ✔ | — | — | 〃 |
| 3840×1080 | 32:9 | 1.0 | R | ✔ | — | — | 〃 (UI_UX §4.5 문장 — 표 밖 사례) |
| 1600×1200 | 4:3 | 1.2 | C | ✔ | — | — | 〃 |
| 1280×1024 | 5:4 | 1.5 | C | ✔ | — | — | 〃 |

**곱하는 축**(G 검사에만, 모든 조합): UI 배율 {자동, 1.0, 1.5} × 언어 {ko, en, `xx`(의사 로캘 — 문장 1.4배 길이, TEST_PLAN IT-LO-08)} × 글자 크기 {normal, large} × 창 모드 {창, 전체 화면}. 조합 수 = 15 해상도 × 3 × 3 × 2 × 2 = **540**(화면 19종 각각) → 기하 검사는 그리지 않고 Control 사각형만 계산하므로 headless 가능 여부를 Phase 1에 확인(UI_UX U-UX-12). 안 되면 창 모드에서 해상도별로 묶어 돈다.

**실기기 필요 항목**: Windows OS 배율 125 %·150 %(DPI 확대가 `content_scale` 계산과 겹치는지), 실제 노트북 1366×768 화면, 멀티 모니터 이동 — **Windows 기기 없음 → 판정 불가**(D-028).

**통과 기준**(UI_UX_SPEC §11.5 P7 행과 같음): 전 조합 G 실패 0, S는 차이 > 기준이면 사람 확인 기록, 창 크기 실시간 변경(드래그) 중 오류 0·SubViewport 크기 갱신(디바운스 100 ms) 확인.

---

## 10. Phase별 측정 시점과 보고 형식

### 10.1 측정 시점

| Phase | 측정 | 판정·게이트 연결 | 기기 |
|---|---|---|---|
| P0 | (이 문서) 방법론·기준 기기 정의안·예산 초안. B5 실측 B5-E1~E7 | REQ-PROC-011 | M4 |
| P1 | BENCH-08 부팅(빈 메뉴 단계) 냉·온 기준선, `module_discover_ms`(골격), 첫 글리프 지연(TX-6) + **BENCH-10 첫 측정**(한글 글리프 워밍·UI 배율 변경 스파이크 — §5.10 FN-1~3, 수정 라운드 2), ResourceManager 캐시 단위 테스트(PERF-005), 누수 회귀 테스트(LK-T*) headless 시작, PerfSampler·표식·런처·판정 스크립트 구현과 **자기 검증**(BENCH-00으로 계측 비용 측정) | PERF-005 / P1 게이트에는 성능 항목 없음(기록만) | M4 (+ 있으면 RD-*) |
| P2 | **게이트 REQ-PROC-124 「성능 측정 완료」**: 기본 환경 씬(시험 허브) BENCH-02 축약판(시험 허브로) FPS·메모리 측정 기록 — §10.2 형식. 품질 설정 동작 확인(U-PP-07), draw call 정의 확인(U-PP-05), 정적 검사 PB-T01~T06 시작(PERF-002~004, PLAT-008), **개발용 성능 오버레이의 CPU·GPU 행 + PB-T08·T09 + 첫 CPU/GPU 사용량 표 + GPU 타이머 지원 여부 실측(F4-E1 후속 — 그 OS 기기가 있으면 Windows·Linux도)**(PERF-009, §1.3) | REQ-PROC-124(보고형 — TEST_PLAN §6.4, PRD CHG-15): 기록이 빠짐없이 있으면 통과(게이트는 "측정 완료" — 달성 여부 아님). M4만 있으면 M4 기록으로 통과하되 "기준 기기 측정 없음"을 보고서에 명시. TEST_PLAN (P2 목표) REQ-PERF-009 행 | M4 필수, RD-LOW 있으면 함께 |
| P3 | BENCH-01(퍼즐 최악), **PT-AB 퍼즐 3D 배치 A/B 비교(BENCH-09 — SubViewport vs 전체 화면, 프레임 시간·VRAM·조명 확인, RD-LOW에서 A가 10 % 이상 불리하면 ADR-0020 재검토, D-037 — §5.10 SV-1 상한·SV-2 갱신 빈도를 켠 채로, 4K·배율 1.5 행 포함)**, BENCH-07 VM 마이크로 벤치 → `frame_step_budget` 근거 | ADR-0020 후속, U-CE-06, **P3 보고 필수 PT-AB**(보고형 4값 — TEST_PLAN §6.2 P3 행, PRD CHG-16) | M4 + (가능하면 RD-LOW) |
| P4 | W1로 BENCH-05 축약(월드 1개) — `world_enter_ms`·`stage_enter_ms` 첫 값, 예산 대조(경고) | (P4 게이트에 성능 항목 없음 — 기록) | M4 |
| P5 | 4개 월드 부팅 `module_discover_ms` ≤ 300 ms 확인(예산), BENCH-03 월드맵, 리허설 모듈 추가 전후 부팅 시간 비교 — **기록 [`docs/release/perf/2026-12-12_M4-DEV_P5_worlds.md`](../release/perf/2026-12-12_M4-DEV_P5_worlds.md)**(v0.5.6 · Queen D-106 — M4 참고, 기준 기기 아님 · 66번 MC-1·MC-2 모두 맞음): `module_discover_ms` 냉 59.5 ms(4모듈) · 63.8 ms(5모듈) — 예산의 20 %(제품은 이 값을 로그로 내지 않아 벤치가 제품 조립을 재현해 잼 — 제품 계측 한 줄은 Phase 6 Core 후보, MODULE_SYSTEM §11.1) · BENCH-05 PT-01·PT-02 네 월드 + `sky_garden` 예산 넘음 0 · BENCH-03 섬 8개 Compact 4개/쪽 · Regular 6개/쪽, 2쪽 — **창 3회(브리프)라 PT-04 반복 수 5에 모자람 → "판정 무효(반복 수 미달)"로 기록, P7 PT-04 전체 측정에서 5회** | MODULE_SYSTEM §11.1 예산 | M4 (+RD-LOW) |
| P6 | 다듬기(사운드·효과·튜토리얼) 뒤 BENCH-01~04 회귀 비교(P3·P4 값 대비 10 % 넘게 나빠지면 조사 — v0.5.7: 넘어 보이면 같은 시각 A/B, §3.2) — **기록 [`docs/release/perf/2026-12-18_M4-DEV_P6_polish.md`](../release/perf/2026-12-18_M4-DEV_P6_polish.md)**(v0.5.7 · Queen D-122 — M4 참고, 기준 기기 아님 · 판정 불가 · Core 0.3.1): ① **REQ-UI-016 끊김**(BENCH-05 P6 `ui`) — 보코 동작 · 알림 · 모달 닫기는 덮개 밖 50 ms 넘는 틀 0, 한 번 튀는 틀 다섯 군데(메인 → 월드맵 첫 틀 ~97 ms · 보상 연출 ~52 · 설정 열기 **107~119 ms > 100** · 보코 상태 열기 52~59 · 배움 노트 열기 ~67) → §5.8 넘음 = BUG-0089 ② **보코 상태 미리보기**(`status`) — 닫으면 해제 90/90 · 자원 · 노드 수 처음 값으로, RSS만 10번에 +3~5 MiB(판정 불가) · 월드맵 위 열기 196.6~206.3 ms(BUG-0089) ③ **음악**(`music`) — 곡 = 압축 OggVorbis 통째(7.5 MB) · 세션 캐시, 최대 RSS 413.6 MiB(≤ 600), 흐름 바퀴마다 RSS +13 MiB(자원 수 그대로 — 판정 불가, P7 PT-05에서 긴 놀이 추이) ④ **회귀(같은 시각 A/B)** — VM(BENCH-07 · L2) −1.6~+2.4 % 회귀 아님 · BENCH-05 전환 40칸 −0.3~0.0 % · **퍼즐 화면 여유 틀 ×2.2(+117~+128 %, `da44ea1`부터) = BUG-0090(중 · Phase 7 첫 최적화)** · 월드 허브 여유 틀 +45~+94 %(바람방울 반짝 GPUParticles3D 방울마다 둘 — 설계대로 더한 콘텐츠의 비용, P7 RD-LOW 측정으로 판단) · `discover_all` +10~12 %(65.9 ms — 예산 300의 22 %, 그대로) | — (기록 · 경고) | M4 |
| P7 | **전체 프로파일링**: 기준 기기마다 PT-01~06 전부(PT-06 = CPU/GPU 사용량 프로파일·병목 목록 — PERF-017), BENCH-08 냉·온, 에디터 프로파일러로 대표 장면별 병목 목록(PERF-017), 월드별 메모리표(PERF-018), 로딩 개선 전후 비교(PERF-019), 해상도 매트릭스(§9), RD-FLOOR 구동 확인(PLAT-007), 예산 확정(경고 → 실패). **v0.6.0**: 측정 계획 `smoke` · `p7` · `soak` · `compat`(§2.4), 1차 = Core 0.3.2 기준선 · 2차 = 0.3.3 뒤 + `soak`(2차는 **D-149/D-154로 하지 않음** — 영향: 저사양 값 = 1차 기준선, Windows `soak` · `compat` 미측정, v0.6.5), 판정 `judge_perf.py` pt01 · pt03~pt06(§8), 예산 확정은 단계 6 — 기준 기기 값으로 확정한 것만 실패(§5.8) | **게이트 REQ-PROC-171~174** | **v0.6.0 — D-128: RD-LOW 한 대(두 세션) · M4** — 두 번째 세션은 **D-149/D-154로 하지 않음**(v0.6.5 — 한 세션 · 근사 D-148). RD-NORMAL · RD-FLOOR 없음 → 일반 PC 행(PERF-010 · PROC-172) = 계획된 판정 불가, PLAT-007 = 근사 또는 판정 불가(§4.1) |
| P8 | 플랫폼별 **릴리스 빌드**로 BENCH-08 부팅·RSS 스모크(벤치 빌드와 5 % 이내인지), 각 OS에서 PT-04 축약(BENCH-02 10 s). **v0.6.7(Queen D-166 · 사용자 D-164 · D-165)**: **P8 성능 판정 없음** — P7 성능 행(PROC-172 · 173 · 174 · PERF-017 · TEST-027 · PLAT-007)은 사용자 승인(D-164) 그대로 서고 P8에서 다시 재지 않는다. 릴리스 빌드 부팅 · RSS는 맥에서 재면 M4 참고로만(§2.2 릴리스 빌드 행 — 판정 없음). Windows · Linux PT-04 축약은 하지 않음(D-165 ① 미룸 · ② 연기) → 그 몫은 P7 판정 불가 행 그대로 릴리스 노트 알려진 문제에(D-163 ③). 릴리스 스모크 표식 = `override.cfg` 하네스(T-2 행 — 제품 표식 아님) | PROC-182·183 보조 — v0.6.7: 판정에 쓰지 않음 | 각 OS 기기(없으면 판정 불가) — v0.6.7: Windows 미룸 · Linux 연기 |

### 10.2 측정 보고서 형식 (`docs/release/perf/<YYYY-MM-DD>_<device_id>_<phase>.md`) — REQ-PERF-016 "기기 사양·OS·빌드·장면·명령·수치·일시"

```markdown
# 성능 측정 보고 — <device_id> · <phase> · <YYYY-MM-DD>

| 항목 | 값 |
|---|---|
| 기기 | <device.json 요약: 등급(class), CPU, GPU+드라이버, 엔진 API 줄, RAM, 화면, OS> |
| 빌드 | Core <ver> · 커밋 <hash>(dirty 여부) · Godot 4.7.2.stable.official.ed1daf0bf · 빌드 종류 bench · 프리셋 <name> |
| 실행자 · 일시 | <역할(예: RD-LOW 세션 · P7-M)> · <YYYY-MM-DD>(측정 시작 날짜 — 여러 날이면 모두) |
| 조건 | load avg <…>, 다른 Godot 0, 전원 <AC>, 측정자 <…> |
| 명령 | `tools/performance/run_bench.ps1 -Build … -Bench BENCH-02 -Rep 5 -Out …` (그대로 복사) |
| 원자료 | `docs/release/perf/data/<…>/` (SHA-256: <64자 그대로 — v0.6.2, 앞뒤를 줄인 꼴은 E 게이트 `--evidence`가 칸으로 세지 않는다>) · 판정 출력 `verdict_perf.json` |

## 원문 §10 목표 대비 (REQ-PROC-174 형식)
| 원문 항목 | 목표 | 판정 지표 | 측정값(중앙값, 최소–최대, n) | 판정 | 근거 |
|---|---|---|---|---|---|
| 일반 PC | 60 FPS | fps_avg / low1_fps (BENCH-01~04) | 예: 59.7 (59.5–59.9, 5) / 52 (49–55) | 달성 / 미달 / 판정 불가 / 미측정 | 링크 |
| 저사양 PC | 30 FPS 이상 | 〃 | | | |
| 메모리 | ≤ 1 GB 목표 측정 | rss_peak_mib | | 측정 완료 + 달성/미달 | |
| 초기 로딩 | 최소화 | boot_to_menu_ms 냉/온 | | (목표 확정 전: "기록") | |
| 월드 전환 | 재사용·정리 | world_enter_ms + 정확 검사 3종 | | | |

## CPU/GPU 사용량 (원문 §10 핵심 목표 「CPU/GPU 사용량 모니터링」 — §1.3, PT-06)
| 장면 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (vm_sim / player / editor / hook) | cpu_render_ms | gpu_render_ms | proc_cpu_pct (norm) | gpu_util_pct (scope) | gpu_bound_sweep | 병목 판단 |
|---|---|---|---|---|---|---|---|---|---|
| BENCH-01 퍼즐 최악 | 중앙값 / p95 / 최대 | | | | 값 또는 "미지원" | | 값 또는 "미측정" | 감소율 % | CPU(스크립트·렌더) / GPU / 판단 불가 |
| BENCH-02 허브 · 03 월드맵 · 04 메뉴 | | | | | | | | | |

## 예산 대조 (§5) · 미달 항목의 원인·대책 · 편차 초과 기록 · 근사 환경 결과(판정 불가 표시)
```

- 표의 **판정 칸에 "달성"을 쓰려면** 그 행의 근거 링크가 기준 기기 벤치 빌드 원자료를 가리켜야 한다. M4 값은 "(실측 M4, 기준 기기 아님)"과 함께 측정값 칸에만 쓰고 판정 칸은 "판정 불가".
- 미측정 행을 지우지 않는다 — "미측정"으로 남긴다.
- **v0.6.0 — D-128 P7 보고서**: "일반 PC" 행의 판정 칸 = "판정 불가(계획 — RD-NORMAL 없음, D-128)". 행을 지우지 않는다. 이 행을 두고 다음 Phase로 가려면 사용자가 "REQ-PROC-172 일반 PC 행"을 이름으로 지정해 승인한다(ADR-0023). 저사양 · 메모리 · 초기 로딩 · 월드 전환 행은 RD-LOW 값으로 판정하고 기기 칸에 등급(RD-LOW 또는 근사 — §4.1)을 적는다. 원자료 자리 · 결과 이름은 §7.3, 판정 값 · 참고 열은 §3.3 · §8.
- CPU/GPU 표의 GPU 칸이 "미지원"이면 표 아래에 **실측 근거**(렌더러·드라이버·API 줄, F4-E1과 같은 확인)와 대체 지표(`gpu_util_pct`·`gpu_bound_sweep`)를 쓰고, 대체 사용에 대한 사용자 확인 상태(U-PP-13)를 적는다.

---

## 11. 최적화 기법 백로그 (원문 §10 핵심 목표 10개 → 구체 기법)

| # | 원문 핵심 목표 | 기법 (ID) | 적용 Phase | 확인 방법 |
|---|---|---|---|---|
| 1 | Compatibility Renderer 사용 | OPT-1a 모든 플랫폼 `gl_compatibility`, 플랫폼별 덮어쓰기 금지(ADR-0001) · OPT-1b macOS 드라이버 opengl3 유지, RD-MAC-LOW 측정 뒤 ANGLE 재평가 | P1 / P7 | TEST_PLAN PS-T02 / P7 측정 |
| 2 | Low Poly 모델 사용 | OPT-2a 자산 삼각형 상한(§5.2) · OPT-2b 플랫 셰이딩(정점 법선 분리 대신 면 법선 — 정점 수와 균형) · OPT-2c 먼 소품 `visibility_range_end`(MM-7) · OPT-2d 월드맵 섬은 축소 전용 메시 | P2 | PB-T01, asset_check |
| 3 | 가벼운 텍스처 사용 | OPT-3a 3D는 텍스처 없이 팔레트 색(TX-1) · OPT-3b VRAM 압축·밉맵 · OPT-3c UI 아틀라스·SVG 굽기 배율 2.0 · OPT-3d 썸네일 512×288 비동기 로드 | P2 / P4 | PB-T02 |
| 4 | 복잡한 실시간 그림자 최소화 | OPT-4a 품질별 그림자(§5.4), `low` 기본 끔 · OPT-4b 발밑 원형 가짜 그림자 · OPT-4c 그림자 거리 최소, 퍼즐 = 카메라 맞춤 거리(v0.5.2 — §5.4 SH-3) | P2 | PB-T04·T06, BENCH-01·02 low/medium 비교 |
| 5 | 무거운 후처리 효과 사용 금지 | OPT-5a 금지 목록(§5.5) 정적 검사 · OPT-5b glow는 high만(퍼즐 SubViewport는 끔 — v0.5.2 §6) | P2 | PB-T03 |
| 6 | 리소스 캐싱 | OPT-6a ResourceManager 범위 캐시(`core`/`world`/`stage`, ARCHITECTURE §7.3) — 같은 경로 두 번 요청 = 같은 인스턴스 · OPT-6b 월드 진입은 스레드 로딩(`load_threaded_request`) + 전환 연출로 가림 · OPT-6c 자주 쓰는 한글 글리프 미리 굽기(첫 글리프 지연이 클 때) · OPT-6d **셰이더 미리 데우기**: 부팅 직후 메뉴 뒤에서 주요 재질을 한 번씩 그려 셰이더 캐시를 채움(냉시작 첫 진입 끊김이 클 때 — B5-E5 냉/온 5배 차이 참고) · OPT-6e Core 공용 자산은 메인 메뉴 표시 **뒤** 배경으로 로드(초기 로딩 단축) | P1 / P4 / P7 | LK-T08·T09, PT-01, BENCH-08 냉/온 |
| 7 | 불필요한 노드 생성 최소화 | OPT-7a 보드 타일·반복 엔티티·허브 소품 MultiMesh(MM-1~5) · OPT-7b 블록 위젯 재사용 풀(NODE-2, 필요 시) · OPT-7c 칸마다 충돌체 만들지 않음(퍼즐은 시뮬레이션이 판정 — D-005, 물리 없음) | P3 / P7 | PB-T05, `node_count` 예산 |
| 8 | 필요 없는 오브젝트 비활성화 | OPT-8a 가려진 UI 화면 처리 중지(OFF-1) · OPT-8b 화면 밖 NPC·장식 처리 중지(OFF-2) · OPT-8c 퍼즐 진입 시 허브 해제(OFF-3) · OPT-8d 포커스 잃으면 프레임 낮춤(OFF-5) · OPT-8e 정적 메뉴 저전력 모드 검토(OFF-6) | P2 / P6 / P7 | LK-T07, 수동 확인 |
| 9 | 월드 전환 시 리소스 정리 | OPT-9a `release_scope("world:<이전>")` + `queue_free` · OPT-9b 트윈은 노드에 묶음(ARCHITECTURE §6.4) · OPT-9c 이벤트 구독은 메서드 Callable만(ARCHITECTURE §4.4) · OPT-9d `has_cached` 기반 잔존 검사(B5-E6) | P1(구조) / P7(측정) | LK-T01~T06, PT-01·05 |
| 10 | CPU/GPU 사용량 모니터링 | OPT-10a 개발용 성능 오버레이(T-10) — **CPU 시간(프로세스·물리·스크립트·렌더)·GPU 시간** 행 · OPT-10b BokoLog `perf` 범주 + 표식 줄(T-2) · OPT-10c 벤치 JSON(§7.2) **CPU/GPU 필드** + OS 샘플러 `proc_cpu_pct`·`gpu_util_pct` + 판정 스크립트 · OPT-10d PT-06 프로파일·병목 목록(에디터 프로파일러 T-7, `gpu_bound_sweep` — Compatibility에서 `--gpu-profile`은 값 없음, F4-E6)(PERF-017) | P2 / P7 | PB-T08·T09, PT-06, §1.3 게이트 연결(REQ-PERF-009·017) |
| + | (원문 외 — 실행 엔진) | OPT-11a `frame_step_budget` 기기 측정 조정(§5.7) · OPT-11b 시간 상한 병행(AP-PP-3 — **v0.5.2 채택**: `frame_time_cap_ms` 2.0, P3) + 무한 반복 열쇠 상태 세대 캐시(C6-5, P3) · OPT-11c 퍼즐 SubViewport `render_scale` 품질 손잡이(ADR-0020) · **OPT-11d SubViewport 물리 픽셀 상한·편집 중 30 Hz·모달 아래 멈춤(§5.10 SV-1·2)** · **OPT-11e 한글 글리프 워밍·배율 변경 위치 제한·MSDF 검토(§5.10 FN-1~3)** | P1(FN) · P3 / P7 | BENCH-07, BENCH-01, BENCH-09, BENCH-10, PB-T10 |

---

## 12. 미결정 · 변경 제안 · 변경 이력

### 12.1 미결정 사항

| ID | 내용 | 기본안 | 결정 주체 |
|---|---|---|---|
| U-PP-01 | 저사양 기준 기기(RD-LOW) 실기기 확보와 사양(PRD Q-01) | §4.1 초안, 없으면 근사 + "판정 불가". **v0.6.0 — 사용자 D-128**: 사용자 저사양 PC 한 대(`RD-LOW-01`)로 두 세션(2차는 **D-149/D-154로 하지 않음** — v0.6.5) — 등급은 §4.1 규칙(범위 밖이면 근사, 또는 사용자가 합의 대체 환경으로 승인) | **사용자** |
| U-PP-02 | 일반 PC 기준 사양(PRD Q-21) | §4.1 RD-NORMAL 초안. **v0.6.0 — 사용자 D-128**: Phase 7에 일반 PC를 두지 않음 → REQ-PERF-010 · REQ-PROC-172 일반 PC 행 = 계획된 판정 불가(이름 지정 승인 필요) | **사용자** |
| U-PP-03 | FPS 판정에 `low1_fps ≥ 0.8 × 목표`를 더하는가(원문은 평균 FPS만 — 더 엄격한 해석) | 더한다(끊김이 아이 경험을 해침). 사용자가 원하면 `fps_avg`만으로 판정하고 `low1_fps`는 보고만 | 사용자 |
| U-PP-04 | 초기 로딩·월드 전환 수치 목표(PRD I-23) | 잠정 추정값(§1.1·§5.8) → P1·P4 첫 측정 뒤 확정 제안 | B5(측정 후) · 사용자 |
| U-PP-05 | `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`에 UI(2D) 그리기가 포함되는가 | Phase 2에 UI 숨김/보임 둘 다 재서 확정 — **v0.5.2 해소: 포함한다**(P3-M 실측 M4 Compatibility — 퍼즐 low 실행 중 849 = 2D 630 + 3D 219). SC-PUZZLE draw call 예산 = 3D 몫(Queen D-065 Q5 (a)), 2D UI는 따로 한 행(§5.1) | P3 실측(완료) |
| U-PP-06 | 첫 실행 자동 품질 감지 | v1 범위 밖(기본 `low`, 보호자가 올림) | 사용자 |
| U-PP-07 | Compatibility에서 `scaling_3d_scale`·MSAA 동작 | §6 표 그대로, 안 되면 칸 제거 — **v0.5 부분 해소**: 둘 다 적용됨(P2 M4 실측) → 칸 유지. low 배율 0.75가 M4에서 1.0보다 느림 → low 값은 Windows 기준 기기 측정 뒤(Queen Q-D3, §6 표 아래) | Phase 2 실측(완료) · 기준 기기 측정 |
| U-PP-08 | 장시간 실행 시간(2 h)과 누수 기울기 기준 | §8 PT-05 값, 첫 측정 잡음 보고 조정 | B5 |
| U-PP-09 | 외부 CI 러너(AP-4) 사용 | 쓰지 않음(외부 서비스) — 사용자가 원하면 선택 | 사용자 |
| U-PP-10 | 보호자 공간에 "호환 그래픽 모드(ANGLE)" 노출(UI_UX U-UX-17) | P7 측정 전까지 노출 안 함 | P7 측정 → B4·사용자 |
| U-PP-11 | `frame_step_budget` 저사양 값(CODING_ENGINE U-CE-06) | §5.7 조정식. v0.5.2: 시간 상한 2.0 ms(AP-PP-3 채택)가 저사양에서도 프레임을 묶으므로 이 값은 "한 프레임에 보이는 단계 수" 조정으로만 남는다 | P3·P7 실측 → B1 |
| U-PP-12 | 벤치 빌드에 `tests/performance/` 포함·`bench` 기능 태그 방식(§2.2) | 채택 — **해소**(ARCHITECTURE v0.3 §10.2에 반영됨) | A2(ARCHITECTURE 내보내기 규칙) |
| U-PP-13 | **GPU 시간을 잴 수 없는 기기·렌더러의 GPU 모니터링 방법**(원문 §10 「CPU/GPU 사용량 모니터링」) — F4-E1: Compatibility(macOS M4, opengl3·ANGLE)에서 `viewport_get_measured_render_time_gpu` = 0 | GPU 칸 "미지원" + 대체 지표 OS GPU 사용률(`gpu_util_pct`)·해상도 스윕(`gpu_bound_sweep`)으로 GPU 사용을 본다. 지표를 바꾸는 것이므로 Phase 2 실측 보고와 함께 **원문 대비 변경으로 사용자 확인**(PRD REQ-PERF-009 — PRD §6.2 변경 표 등록은 PRD 작성자·Queen). 답이 없으면 대체 지표를 **추가로** 적되 GPU 행을 빼지 않는다(축소 기본값 금지) | **확인됨** — Phase 0 승인의 CHG-18 권장안(D-039). 그 뒤에도 "확인 요청 중"으로 남아 있던 것을 D-180에서 고침 |
| U-PP-14 | Windows·Linux 네이티브 opengl3에서 GPU 타이머·`--gpu-profile`·OS GPU 사용률 카운터가 실제로 값을 주는가 | 엔진 소스상 데스크톱 GL은 타임스탬프 질의를 낸다(F4-E1) → 값이 나올 것으로 추정 | Phase 2(그 OS 기기가 있으면) / P8 실측 — v0.6.7: P8에서 재지 않음(D-165 ① ② — 미해결로 남김, GPU 시간 행은 TEST_PLAN §6.3 그대로 판정 불가) |
| U-PP-15 | 퍼즐 SubViewport 물리 픽셀 상한 값(§5.10 SV-1 — `low` 1.0 · `medium` 2.1 · `high` 3.7 MP)과 편집 중 갱신 30 Hz | 제안값으로 시작 → PT-AB(P3)·RD-LOW(P7)로 확정. v0.5.2: M4 1920 창에서 A의 SubViewport = low 0.40 MP · medium 0.71 MP — 상한이 걸리지 않음(4K 행 미측정), 편집만 갱신 프레임 비율 0.50(여유 측정 — 실사용 60 FPS 상한에서 30 Hz) | P3·P7 실측 → B5 |
| U-PP-16 | 한글 폰트 MSDF 채택(§5.10 FN-3) | 비트맵 + 워밍(FN-1·2)으로 시작, 기준(`first_glyph_ms` ≤ 16.7 ms·배율 변경 스파이크 ≤ 2프레임)을 못 맞추면 BENCH-10 비교로 결정 | P1·P2 실측 → B5·B4(글자 선명도 확인) |

### 12.2 브리프 변경 제안 (Queen 검토)

| # | 제안 | 사유 | 영향 | 상태(수정 라운드 1 확인) |
|---|---|---|---|---|
| BP-PP-1 | 용어집 추가: **기준 기기**(RD-LOW·RD-NORMAL·RD-FLOOR, 개발 머신은 기준 아님), **판정 값 4종**(달성·미달·판정 불가·미측정 — 판정 불가·미측정은 통과가 아님), **벤치 빌드**(릴리스 템플릿 + `bench` 태그), **냉시작/온시작**, **실사용 측정/여유 측정** | 성능·품질 보고서가 같은 말을 쓰게 | 용어집 | 미반영(BRIEF §3에 없음) — Queen 검토 대기 |
| BP-PP-2 | D-028 보충: "근사 환경(AP-1~5) 결과로 성능 목표 '달성'을 쓰지 않는다. 판정 불가 게이트를 둔 채 다음 Phase로 가려면 사용자의 명시적 예외 승인이 필요하다(ADR-0023)" | 원문 §13 「테스트 실패 시 진행 금지」·§10 「측정 결과 의무」를 기기 부재 상황에도 지키기 | 모든 Phase 보고 | 부분 반영(BRIEF D-028 보충 — 판정 불가 ≠ 통과·이름 지정 승인. "근사 결과로 달성 금지"는 PRD REQ-PLAT-902에 있음) |
| BP-PP-3 | BRIEF §8 함정 추가(B5 실측): ① **headless에서는 렌더 모니터가 0**(draw call·비디오 메모리) — 성능 측정은 창 모드에서만 ② **엔진 시계는 프로세스 시작을 다 못 잰다** — 초기 로딩은 바깥 시계 ③ **첫 실행(빈 셰이더 캐시)이 5배 느렸다** — 냉·온 분리 | 다른 작업자가 headless 성능 수치를 근거로 쓰지 않게 | 전원 | **반영됨**(BRIEF §8 B5 실측 줄) |

### 12.3 다른 문서 변경 제안 (해당 작업자·A2 검토 — 이 문서는 고치지 않았다. 상태 = 수정 라운드 1에 대상 문서에서 확인)

| # | 대상 | 제안 | 사유 | 상태 |
|---|---|---|---|---|
| AP-PP-1 | ARCHITECTURE §10.1 | `presentation/app/debug/` 폴더(PerfSampler·성능 표시 오버레이 — `DebugRoot` 자식)를 디렉터리 표에 추가 | 계측 코드의 자리. presentation이라 `Performance`·`Time` 사용 허용 | **반영됨**(ARCHITECTURE v0.3 §7.1 `DebugRoot`·§10.1 `presentation/app/debug/`) |
| AP-PP-2 | ARCHITECTURE §8 BokoLog · MODULE_SYSTEM §8.1 | 사용자 인수 `--perf-marks`(표식 줄을 표준 출력에도 씀)는 **릴리스 빌드에서도 허용**(동작 변화 없음). `--bench=<id>`·`--bench-out=<path>`는 `bench` 기능 태그 빌드에서만 | 릴리스 빌드 부팅 시간 측정(§2.2) | **반영됨**(ARCHITECTURE v0.3 §8 성능 표식·벤치 인수) |
| AP-PP-3 | CODING_ENGINE §6.7 (B1) | `tick()` 단계 예산에 **시간 상한**(기본 2.0 ms, `ClockPort`) 병행 — 결정성 영향 없음(DET-4) | 저사양에서 프레임 예산 보장 | ~~보류~~ → **채택**(v0.5.2 — Queen D-064 M1: P3-M 측정에서 단계 예산만으로 부족(최악 109.6 ms/프레임) · D-065 Q2 (a)·계약 C6-4 `ExecutionLimits.frame_time_cap_ms` 제품 2.0, headless 0. CODING_ENGINE §6.7·K-19·§14.4 본문은 P3-L) |
| AP-PP-4 | ARCHITECTURE §7.3 · ResourceManager | 범위별 로드 횟수 카운터·`list_scope(scope)` 조회(테스트·PT-01 계측용, 디버그·벤치 빌드) | "Core 리소스 재로드 0", "이전 월드 참조 0" 판정 | **반영됨**(ARCHITECTURE v0.3 §5.9 `list_scope()`·`get_load_counts()`, §7.3) |
| AP-PP-5 | ARCHITECTURE §10.2 내보내기 | 프리셋 `bench_windows`·`bench_linux`·`bench_macos`(릴리스 템플릿 + `custom_features="bench"` + `tests/performance/*` 포함) | §2.2 | **반영됨**(ARCHITECTURE v0.3 §10.2 — 이름 같음 확인) |
| AP-PP-6 | DATA_MODEL §12.4 Settings | `display.quality` 값의 뜻 = 이 문서 §6 표로 링크 | 정본 위치 | **반영됨**(DATA_MODEL v0.3 §12.4) |
| MSP-PP-1 | MODULE_SYSTEM §3.10 (B2) | 모듈 메시 삼각형 수·텍스처 크기가 §5.2·§5.3 상한을 넘으면 **경고** 코드(예: `SIZE_MESH_TRIANGLES`, `SIZE_TEXTURE_DIMENSIONS`) | 모듈 작가에게 저사양 예산 알림(D-033과 같은 정신) | 미반영(MODULE_SYSTEM에 경고 코드 없음 — 해당 작성자 검토 대기) |

### 12.4 변경 이력

| 날짜 | 버전 | 내용 | 작성 |
|---|---|---|---|
| 2026-11-28 | 0.1 | 최초 작성(Phase 0): 원문 §10 지표화·지표 정의, 도구·빌드 종류·바깥 측정, 측정 규칙(5회·30 s·편차 한도·부하 통제)·판정 값 4종, 기준 기기 정의안(RD-LOW·NORMAL·FLOOR)·근사 방법과 한계, 장면·자산·텍스처·그림자·후처리·MultiMesh·VM·부팅·전환·메모리 예산(모두 추정), 품질 설정 값, 벤치 BENCH-00~08·결과 JSON, PT-01~05, 해상도 매트릭스, Phase별 측정·보고 형식, 최적화 백로그. B5 실측 B5-E1~E7(headless 렌더 모니터 0, 누수 모니터 존재, RSS 엔진 API 없음, `--benchmark` 에디터 전용, 시작 시간 엔진 시계 vs 바깥 시계·냉/온, `has_cached`, 실행 옵션) | B5 |
| 2026-11-28 | 0.1 | Queen 추가 입력 반영: 퍼즐 3D 배치 A/B(SubViewport vs 전체 화면) 프레임 시간 비교를 Phase 3 측정 항목 **PT-AB**·**BENCH-09**로 추가(§7.1·§8·§10.1), 해상도 매트릭스를 UI_UX_SPEC 완성본 §4.5·§11.5와 대조 | B5 |
| 2026-11-29 | 0.2 | **수정 라운드 1**(F4, Queen QD-2·5 — R2-001·022, R1-009, INTEGRATION_LOG §5): **CPU/GPU 사용량 모니터링 복원**(원문 §10 — v0.1은 프레임 시간·draw call로 바꿨음): §1.2 지표 9개(`cpu_process_ms_1s`·`cpu_physics_ms_1s`·`cpu_script_ms`(+구간 4)·`cpu_render_ms`·`gpu_render_ms`/`gpu_timer_supported`·`proc_cpu_pct`(+norm)·`gpu_util_pct`·`gpu_bound_sweep`), §1.3 측정법·오버레이·예산·게이트 연결, §2.1 T-1·T-4·T-7·T-9·T-10, §2.3 4b, §7.2 JSON 필드, §8 **PT-06**, §10.1·§10.2 CPU/GPU 표, §11 OPT-10 · §0.1a 실측 F4-E1~E7(Compatibility GPU 타이머 0 — macOS M4 opengl3·ANGLE, 엔진 GLES3 소스 확인, CPU 렌더 시간 동작, `TIME_PROCESS` 1초 갱신, `ps`·`ioreg` 샘플러 동작, `--gpu-profile` 값 없음) · §1.1 **FPS 판정식 PF-1~PF-3**(일반 58.8 · 저사양 30을 한 식으로, PRD CHG-13이 인용, 무응답 시 계수 1.0) · PT-AB를 P3 보고 필수(보고형) 항목으로 · §5.1 예산 참조 §5.6 → §5.7 정정 · §12 U-PP-12 해소, U-PP-13·14 추가, 제안 표 상태 열 · 부록 A REQ 추적표(37행) | F4 |
| 2026-11-29 | 0.3 | **수정 라운드 2 — AR3-017**(수정자 G2, Queen `docs/_shared/review/FIX_ROUND_2.md` — R3 독립 아키텍처 검토 `ARCH_REVIEW.md`): 새 §5.10 퍼즐 SubViewport·한글 동적 폰트 비용 상한·정책 — SV-1 물리 픽셀 상한(`low` 1.0 · `medium` 2.1 · `high` 3.7 MP, 넘으면 같은 비율 축소), SV-2 갱신 빈도(실행 중 매 프레임 · 편집 중 30 Hz · 모달 아래·트리 일시정지 중 멈춤), FN-1 한글 글리프 사전 워밍, FN-2 UI 배율 변경은 설정 화면에서만 + 다시 워밍, FN-3 MSDF 검토. §6 품질 표 2행, OFF-4 보충(트리 일시정지 소유 = GameManager — QD-11), 새 BENCH-10 `font_warmup`, PT-AB에 4K·UI 배율 1.5 행·편집/실행 구간 분리·`subviewport_px`·`subviewport_update_hz` 지표, 백로그 OPT-11d·11e, U-PP-15·16. 확인 테스트 TEST_PLAN PB-T10 | G2 |
| 2026-11-29 | 0.4 | **좁은 재검증 V1 대응 — AR3-201~205(V1)**(수정자 G4 — 이 문서 몫 = AR3-205 표기만): BoKo 로거 이름 `Logger` → **`BokoLog`**(Godot 4.5+ 네이티브 `Logger`와 겹쳐 `class_name Logger`는 파싱 오류 — ARCHITECTURE v0.7 §5.10). `perf` 범주·표식 줄·ERROR 줄 수를 말하는 7곳을 고침. 지표·예산·절차 변경 없음 | G4 |
| 2026-12-05 | 0.5 | **Phase 2 정본 동기화**(P2 병합 코드 `56f8472` 대조 — 지표 정의·예산 값·반복 수·판정 규칙 불변, 구현 세부·실측·Queen 결정 기록, 항목별 근거 `docs/phase-reports/PHASE2_DOCSYNC.md`): §1.2 `player_ms` 연결(N-D11)·`gpu_util_pct` 샘플러 0 = 미측정(B-02) · §1.3 오버레이 = 디버그·벤치 프로필, 측정 중엔 없음(Q-C1) · §2.1 T-1 위치 `presentation/app/perf/`(N-C01)·T-4 `tests/performance/launcher/`(Q-C4)·T-5 = P2 요약 도구·T-10 위치 · §2.2 벤치 빌드 시작 씬 = `override.cfg`(Q-C2) · §2.3 조건 기다림·실행 파일 이름 셈·런처 인수·`--plan full` 23회·측정 행렬 `run_matrix.sh` 146회·허브 여유 배율 1.0 명시(E-7·B-09·B-10·N-D13·N-FX2-05) · §3.1 MC-1·MC-2 어기면 칸 · §3.2 M4 vsync 상한 약 40 FPS·창 크기 실측(N-D12·Q-D2) · §5.2 검사 상한 ↔ GAME_DESIGN 디자인 목표·P2 실측·asset_check 사본(N-A02·N-C09) · §5.3 TX-2 SVG 위반(Q-C3) · §5.4 적용 그룹·PB-T04 판정·Compatibility sRGB 패스 합성과 햇빛 색 맞추기·필터·바이어스·분할(N-C06·N-C08·V-1) · §5.5 검사 범위·바이너리 씬(B-07·Q-FX2-2) · §6 U-PP-07 결과·low 배율(Q-D3)·적용 범위(N-C07) · §7.1 BENCH-02 실제 장면·대리 장면·실행기 인수(N-C11·P2-D) · §7.2 더한 칸·빌드 출처(Q-C4·B-08) · §12.1 U-PP-07 부분 해소 | P2-H(Queen 배정) |
| 2026-12-07 | 0.5.1 | **Phase 3 착수 계약**(반영 P3-S(Queen 배정) — `docs/phase-reports/PHASE3_PLAN.md`): **Q-M1** §3.1 MC-2 — macOS도 Windows처럼 측정 전 10 s 평균 시스템 CPU 사용률 ≤ 15 %(Linux는 1분 load 그대로)·§2 절차 1) 문구 · **Queen D-056 C-9** §5.10 SV-2 ② 품질 `high`는 편집 중 매 프레임(§6 표와 일치 — SV-2가 정본) · **C-14** §7 BENCH-07 = 측정 실행 1,000회, C6의 PB-T07 = 100회 기록 전용. 지표·예산·반복 수·판정 규칙 불변. 런처 구현은 P3-D | P3-S(Queen 배정) |
| 2026-12-08 | 0.5.2 | **Queen D-065**(Phase 3 단계 6 정본 맞춤 — 결정 D-058·D-061·D-063·D-064·D-065, 반영 P3-N(Queen 배정), 항목별 처리 `docs/phase-reports/PHASE3_NOTES_N.md`): **§5.7 AP-PP-3 채택**(계약 C6-4 `ExecutionLimits.frame_time_cap_ms` 제품 2.0·headless 0 — D-064 M1 결함 승격의 근거 P3-M 실측 109.6 ms/프레임)·현재 기본 행을 제품 실측으로·무한 반복 열쇠 세대 캐시(C6-5)·화면 몫 = 프레임마다 `get_step_info()` 1번(CR-H3)·VM-P5 BENCH-07 방법 변경 = P3-K 전·후 측정 뒤(대기) · §0.2 F-4 = 시제품 값 표시 + 제품 실측 · **§5.1 SC-PUZZLE draw call = 3D 몫 + 2D UI 따로 한 행**(Q5 (a))·U-PP-05 해소(2D 포함 — M4 실측 630 + 219) · §5.4 SH-3·§6·§11 OPT-4c 퍼즐 그림자 거리 = 카메라 맞춤·재계산(Q-C1·R-β B23)·§6 glow 퍼즐 SubViewport 끔·OPT-5b · §5.10 SV-1 셈(10⁶·내림·한 변 ≥ 64)·SV-2 30 Hz 구현 해석·움직임 줄이기 ONCE 조건(크기·씬·카메라 — N-V16)·소개 카메라 = ①(Q-C2c·D-061·R-β B22) · §2.3 런처 인수·conditions.json MC-2 칸·P3 퍼즐 인수·`frames_drawn`·Windows 주기 20 s(Q18 b)(D-058 P3-D 요청 4) · §7.1 퍼즐 실제 장면·방식 B Mock · §8 PT-AB 지금 기록(판정 불가 — A 유지) · §12.1 U-PP-11·15 · §12.3 AP-PP-3 상태. 예산 값·반복 수·판정 규칙 불변(SC-PUZZLE은 뜻만 정함) | P3-N(Queen 배정) |
| 2026-12-08 | 0.5.3 | **Queen D-066**(Phase 3 단계 6b — 측정·정본 마무리, 반영 P3-K(Queen 배정), 항목별 처리 `docs/phase-reports/PHASE3_NOTES_K.md`): §0.2 F-4·§5.7 "현재 기본"·"무한 반복 감지 비용" 행에 **M1 고친 뒤 실측**(같은 벤치 명령 — 최악 보드 명령 없는 반복 548 → 22.6 µs/단계·109.6 → 1.42 ms/프레임, 열쇠 1,562 → 0.95 µs, 명령 있는 반복은 그대로 2.26 ms — 기록 `docs/release/perf/2026-12-08_M4-DEV_P3_vm_cost.md`, 판정 불가) · §5.7 AP-PP-3 문구(1 ms 해상도 — 실제 끊김 1~3 ms · 스테이지가 덮어쓰지 않음 — P3-L N-L-6·N-L-7) · **VM-P5**: §5.7 측정 행·§7.1 BENCH-07 = 방법 v2(tick 루프만 + 최악 보드 forever, `method: tick_loop` — v1과 비교하지 않음)·첫 값. 지표·예산·반복 수·판정 규칙 불변 | P3-K(Queen 배정) |
| 2026-12-09 | 0.5.4 | **Phase 4 단계 6 정본 동기화**(반영 P4-FD(Queen 배정) — 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`, 지표 정의·예산 값·판정 규칙 불변): §5.5 모듈 안 builtin 바이너리 = **경고**(Queen D-082 CR-K2 · D-083 CR-K6 — U-MS-20 해소, external은 검증기 B 거부) · §5.2 땅 덮개 무더기 = `hub_building` 행(Q-W1 기본안 수용) · **판 올림 기록**: §7.2 결과 칸 `transitions[]` 한 줄과 `tests/performance/budgets.json` `transitions_ms` 3000/1500/2000(Queen D-079 CR-D2)은 P4-I2(커밋 `ecdf46b`)가 넣었고 이 판에 기록한다. 제품 전환 표식 줄(`hub_interactive` — CR-I2-4)은 P7 | P4-FD(Queen 배정) |
| 2026-12-12 | 0.5.5 | **Phase 5 단계 1.5**(Queen D-098 — 반영 P5-I0, 반영표 `docs/phase-reports/PHASE5_NOTES_I0.md`, 지표 정의·예산 값·판정 규칙 불변): §5 TX-1·MM-6에 **안개 보드 Core 셰이더 하나 예외**(P5-P N-P06 · CR-P2 — 모듈 셰이더 금지 D-033과 다른 문제, 첫 컴파일 끊김은 단계 4 측정) | P5-I0 |
| 2026-12-13 | 0.5.6 | **Phase 5 단계 4 — P5 측정 기록**(Queen D-106 — 측정 P5-M, 메모 `docs/phase-reports/PHASE5_NOTES_M.md` 8절 정본 요청, 지표 정의·예산 값·판정 규칙 불변): §10.1 P5 행에 측정 기록 링크와 첫 값(REQ-PERF-015) · §7.1 BENCH-03 "썸네일 모두 로드" → 카드 썸네일 자원을 벤치가 로드해 쥠(제품 월드맵이 그리지 않음 — N-5M-03) · §8 PT-01 결과에 "검사 경로 수를 함께 적는다" · P5 BENCH-03 창 3회 = PT-04 반복 수 미달로 기록(P7에 5회) | Queen |
| 2026-12-19 | 0.5.7 | **Phase 6 단계 4 — P6 측정 기록**(Queen D-122 — 측정 P6-M, 메모 `docs/phase-reports/PHASE6_NOTES_M.md` 8절 정본 요청 1~8, 지표 정의 · 예산 값 · 반복 수 · 판정 규칙 불변): §10.1 P6 행에 측정 기록 링크와 값(REQ-PERF-015) · §7.1 BENCH-05 P6 부분 `--p6=ui|status|music`(따로 번호 없음 — BENCH-10은 `font_warmup`) · BENCH-05 네 월드 런 측정 창 = 다음 월드 허브(`content_stats.window_world`) · §5.8 "전환 중 끊김"에 모달 열기가 든다(P6 넘음 = BUG-0089) · §3.2 회귀는 같은 시각 A/B로 판단 · 실사용 틀 시간은 화면 주사율에 매임 — 틀 비용은 여유 측정으로 | Queen |
| 2026-12-19 | 0.6.0 | **Phase 7 착수 계약**(Queen D-127 · 사용자 D-128 — `docs/phase-reports/PHASE7_PLAN.md` 단계 0 계약 목록 1~6, 반영 P7-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE7_NOTES_S.md`, **지표 정의 · 예산 값 · 반복 수 · 판정 기준 불변**): 새 §2.4 **측정 계획 `smoke` · `p7` · `soak` · `compat`**(sh · ps1 같은 이름, 반복 수 · 시간 추정) · §2.3 Windows 기다림 주기 20 → **10 s**(D-065 Q18 (b) 이행) · §2.1 T-2 · §2.2 **초기 로딩 판정 = 벤치 빌드 `bench_boot`**, 릴리스 표식 미룸(Q-PB-6) · §3.3 판정 스크립트 값(`MET` · `NOT_MET` · `UNDECIDABLE` · `NO_DATA` + 참고 `REFERENCE_ONLY`, 58.8 = 참고 열) · §4.1 **D-128 기준 기기 = 저사양 PC 한 대**(일반 PC 행 · PERF-010 = 계획된 판정 불가, PLAT-007 = 근사 또는 판정 불가)와 등급 기록 규칙(근사 표시) · §4.3 개인 정보 규칙(컴퓨터 · 사용자 이름 안 적음, 모델명은 동의 때만) · §5.8 **P7 실패 = 기준 기기 값으로 확정한 예산만**(단계 6, M4 대조는 경고), 기계 판독본 `budgets.json` `runtime_budgets` · §7.1 **BENCH-02 실제 월드 허브**(가장 무거운 허브 — 옛 시험 허브는 A/B 기준만, Q-PB-8) · **BENCH-04 `menu` 정의** · **BENCH-06 대본 · 검사점** · 다시 그리기 계수기(BUG-0090 진단) · §7.2 칸 `redraw_counters` · `soak` · `model_recorded` · §7.3 **결과 이름 `<YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>`** · 측정 전용 가지 회수(D-128) · §8 **판정 스크립트 pt03 · pt04 · pt05 · pt06 입출력 계약** · PT-02 · PT-03 · PT-04 · PT-05 · PT-06 칸 · §10.1 P7 행 · §10.2 일반 PC 행 · §12.1 U-PP-01 · 02 | P7-S |
| 2026-12-19 | 0.6.1 | **누수 추세 지표 `footprint_mib`**(Queen D-131 — P7-L M4 soak 시험 운전: macOS RSS는 압축 · 스왑 몫을 빼서 바퀴마다 떨어지는데 phys_footprint는 바퀴마다 약 +12~14 MB, BUG-0094): 1.2절 지표 행 · 2.3절 표본 `footprint_kib` 열(macOS `footprint -p` · Windows `PrivateMemorySize64` · Linux `RssAnon + VmSwap`) · PT-05 L-4 · L-5에 footprint도 같은 한도(없으면 판정 불가) · `pt03` = RSS · footprint 중 큰 값. 구현 = P7-K(런처) · P7-L(판정) | Queen |
| 2026-12-19 | 0.6.2 | **Phase 7 단계 1 정본 줄**(Queen D-134 · D-135 — 변경 요청 P7-K 메모 7절 · P7-L 메모 3절 · P7-T C-T-4, **지표 정의 · 예산 값 · 반복 수 계약 불변**): §2.4 `smoke` 8번(BENCH-01 카드 닫힘 1 · BENCH-05 창 5 s) · 끝 요약 줄 `home` · `userdir` · `card` 확인과 멈춤 · `p7` 140번(카드 닫힘 = ① BENCH-01 · ④ BENCH-09만, ② 0.75 점 = ① 여유 · ④ 여유만) · 시간 추정 3~4 h · `soak` 인수 `--soak-s` · `--soak-laps` · 스테이지 패스 `--soak-pass stages`(M4 1회) · `RD_RESULT` 칸 표 = 지시서 4절 · `plan.json` 칸 / §7.1 BENCH-01 · 09 `--card` · BENCH-06 인수 정본 = P7-L 메모 0절 / §7.2 확정 이름(`content_stats.redraw` · `soak` · 검사점 · `content_stats.card*` · `user_dir` · `rss.csv` `footprint_kib`) / §7.3 벤치 zip 행 / §8 판정 줄 꼴(마지막 줄 low) · pt04 퍼즐 = 카드 두 설정 중 나쁜 값 · pt05 `static_unavailable` / PT-02 스테이지 패스 자리 · 기준 = 두 번째 진입 / PT-04 D-134 / PT-05 D-135(릴리스 정적 메모리 판정 불가 · 20바퀴 미만 기울기 참고 · M4는 조용할 때만) / §10.2 `실행자 · 일시` 줄 · 원자료 SHA-256 64자 | Queen |
| 2026-12-20 | 0.6.3 | **판정 도구 후속**(Queen D-139 — P7-J 메모 3절 · 6.2절, **지표 정의 · 예산 값 · 반복 수 불변**): §8 명령 `pt02` · 판정 표 `pt02` 행(두 번째 진입 기준 · 기기 등급 무관 정확 판정 · 게이트 = `overall` 가장 나쁜 값 · `PT02_OVERALL` 줄) · 자료 없는 등급 값(pt03 · pt04 normal UNDECIDABLE · 나머지 NO_DATA) · 카드 상태 다른 실행은 pt03 · pt04 · pt06에서 뺌 · 새 JSON 칸 정본 = J 메모 6.2절 / PT-02 자동화 칸 | Queen |
| 2026-12-20 | 0.6.4 | **판정 도구 입력 줄**(D-143 Q-M-6 — P7-M 메모 4.1절 J-1 ~ J-3, 고침 P7-J2 · 메모 `docs/phase-reports/PHASE7_NOTES_J2.md`, **지표 정의 · 예산 값 · 반복 수 · 판정 규칙 불변** — 도구를 §2.4 · PT-01 정본 입력에 맞춤): §8 명령 `pt01` 입력 = BENCH-05 대본 결과만 · 판정 표 `pt04` 입력 ⑧ 참고 행(`plan.json`) · `pt06` 스윕 low만 · v0.6.4 JSON 칸 | P7-J2(Queen 배정) |
| 2026-12-21 | 0.6.5 | **Phase 7 단계 6 — 측정 문서 정리**(D-155 — 배정 P7-P, 메모 `docs/phase-reports/PHASE7_NOTES_P.md`, 반박 검토 R-α M4 · L, **지표 정의 · 예산 값 · 반복 수 · 판정 기준 불변**): D-149 · D-154로 하지 않기로 한 약속(RD-LOW 2차 세션 · Windows `soak` · `compat`)을 §2.4 · §4.1 · §8 PT-05 · §10.1 P7 · §12.1 U-PP-01에 "D-149/D-154로 하지 않음 — 영향"으로 표시(문장은 지우지 않음) · §3.1 MC-2 무효의 도구 몫(`pt04` 부하 통제 실패 실행 무효 — `judge_perf.py` P7-P) · §3.1 **알려진 한계** Windows 검사점 `tasklist`(v1.1 — 다음 저사양 측정 전에 고침, D-154) · §8 `pt04` 행 무효 문구. `tests/performance/budgets.json` 심각도는 바꾸지 않음(확정 제안만 — P 메모 4절) | P7-P(Queen 배정) |
| 2026-12-21 | 0.6.6 | **Phase 7 단계 6 후속 — 예산 확정**(Queen D-157 Q-P-5 · REQ-PERF-015 — 배정 P7-P, 메모 `docs/phase-reports/PHASE7_NOTES_P.md` 9절, **지표 정의 · 예산 값 · PT 판정 기준 불변**): §5.8 확정 표(16행 — 행마다 근거 파일 · 확정 값 · 심각도 · 변경 이력) — 저사양 기준선에서 달성한 10행(전환 세 · `module_discover_ms` · 냉시작 부팅 · 비디오 메모리 · `cpu_script` · `cpu_render` · `gpu_render` · `proc_cpu_pct_norm`) 경고 → **실패**, 미달 5행(온시작 부팅 — BUG-0102 · 끊김 둘 · 모달 — BUG-0097 · 0098 · 0099 · RSS 설계 상한)과 보류 1행(`vm_sim`)은 경고 그대로(P7 게이트 이름 지정 승인 목록). §1.3 예산 문단 확정 줄. §8 머리 "예산 대조" — 확정 예산은 PT 판정 밖 따로 대조(`BUDGET_CHECK` · `budget_check`, 기준 기기 등급만 — 옛 문구 "fail 항목만 판정에 든다"를 D-157대로 바꿈). `budgets.json` `transitions_severity` 새 표 · `runtime_budgets` 7행 `severity: fail` · `judge_perf.py` 확정 예산 대조(같은 커밋) |
| 2026-12-22 | 0.6.7 | **Phase 8 단계 0 — 릴리스 스모크 표식 · P8 성능 판정 없음**(Queen D-166 결정 2 · 사용자 D-164 · D-165 — 배정 P8-S, 메모 `docs/phase-reports/PHASE8_NOTES_S.md`): T-2 행 — 제품 `--perf-marks` 릴리스 표식은 만들지 않음(Core 변경 · 판 동결) · 릴리스 스모크는 `override.cfg` 하네스가 로그 파일을 읽음 / §2.2 릴리스 빌드 행 — 5 % 대조 판정 안 함 · 맥 부팅 · RSS는 M4 참고만 / §10.1 P8 행 — P8 성능 판정 없음(P7 행 D-164 그대로) · Windows · Linux PT-04 축약 안 함 / U-PP-14 — P8에서 재지 않음. 지표 정의 · 예산 값 · 반복 수 · 판정 기준 불변 | P8-S(Queen 배정) |
| 2026-12-25 | 0.6.8 | **그림 다듬기 — 자동 화질 · 낮음을 또렷하게**(Queen D-194): §6 `low` 칸 다섯(MSAA 2× · 퍼즐 배율 1.0 · 상한 1.6 MP · 허브 배율 1.0 · 소품 75 %) · 첫 실행 기본 = 자동(QualityAdvisor · QualityGuard) · 가벼운 낮음. 지표 · 예산 · 판정 규칙은 그대로. 저사양 PC 재측정 없음 = 판정 불가 |
| 2026-12-25 | 0.6.9 | **그림 다듬기 — draw call 한도 되찾음**: 새 그림을 재 보니 §5.1 화질 낮음의 한도를 셋이 넘었다(메뉴 265 > 80 · 공장섬 166 · 숲섬 153 > 150, 높음 허브 319 > 300). MM-8 · MM-9로 줄임 → 메뉴 82(개발 빌드 — 출시판에 없는 단추 둘을 빼면 78) · 월드맵 95 · 허브 96 ~ 146, 높음 허브 207 ~ 293(M4, 창 없이, 광장에 선 카메라). 예산 값은 그대로. 지키는 시험 `test_the_island_and_its_decor_stay_within_the_draw_budget` |
| 2026-12-26 | 0.6.10 | **0.6.0 — 첫 화면 한도 지킴**: 친구 단추(3)와 새 버전 카드(8)가 늘어 다시 재고 줄였다 — 슬로건 한 줄 10 → 3(`BrandMessage`), 로고의 투명한 원래 글 그리지 않음, 리본 앞면을 꼬리와 한 번에, 카드는 글 한 줄. **배포판(맥 · 화질 낮음 · 인터넷 막음) 실측 72, 새 버전 카드가 떠 있으면 80**(한도 80 — 여유 없음: 첫 화면에 무엇을 더하려면 먼저 줄인다). 예산 값은 그대로 |

---

## 부록 A. REQ 추적표 (수정 라운드 1, Queen QD-5)

PRD에서 담당 열에 PERFORMANCE_PLAN(PP)이 있는 **Must REQ 전부**(37개 — 근거 `docs/_shared/review/r2/out/req_coverage.json`, 2026-11-28 생성분). 게이트 판정 방법(4값·보고형/달성형)은 TEST_PLAN §6이 정본이고, 이 표는 측정·지표·절차의 자리를 가리킨다.

| REQ | 제목(PRD) | 다루는 절(이 문서) |
|---|---|---|
| REQ-WORLD-017 | 기본 게임 환경 | §5.4 · §5.5 · §10.1 P2 |
| REQ-UI-906 | 퍼즐 화면 3D 뷰 = 자기 사각형 안의 SubViewport | §7.1 BENCH-09 · §8 PT-AB · §10.1 P3 |
| REQ-ARCH-023 | Core 「ResourceManager」 | §5.9 · §8 PT-01 · §11 OPT-6 |
| REQ-PLAT-006 | 「Rendering: Compatibility Renderer」 | §0.1a · §11 OPT-1 |
| REQ-PLAT-007 | OpenGL 3.3 | §4.1 RD-FLOOR · §4.4 AP-2 · §10.1 P7 |
| REQ-PLAT-008 | 「Graphics: Low Poly 3D」 | §5.2 |
| REQ-PLAT-902 | 실기기 없는 판정의 처리 | §3.3 · §4.4 |
| REQ-PERF-001 | 저사양 실행 | §1.1 · §4.1 |
| REQ-PERF-002 | 핵심 목표 「가벼운 텍스처 사용」 | §5.3 |
| REQ-PERF-003 | 핵심 목표 「복잡한 실시간 그림자 최소화」 | §5.4 · §6 |
| REQ-PERF-004 | 핵심 목표 「무거운 후처리 효과 사용 금지」 | §5.5 |
| REQ-PERF-005 | 핵심 목표 「리소스 캐싱」 | §8 PT-01 · §11 OPT-6 |
| REQ-PERF-006 | 핵심 목표 「불필요한 노드 생성 최소화」 | §5.6 · §5.9 |
| REQ-PERF-007 | 핵심 목표 「필요 없는 오브젝트 비활성화」 | §5.9 · §6 |
| REQ-PERF-008 | 핵심 목표 「월드 전환 시 리소스 정리」(Phase 7 목표 「리소스 정리」) | §1.1 · §8 PT-01 |
| REQ-PERF-009 | 핵심 목표 「CPU/GPU 사용량 모니터링」 | §1.2 · §1.3 · §2.1 T-10 · §7.2 · §8 PT-06 |
| REQ-PERF-010 | 성능 목표 「일반 PC」 | §1.1 PF-1~PF-3 · §8 PT-04 |
| REQ-PERF-011 | 성능 목표 「저사양 PC」 | §1.1 PF-1~PF-3 · §8 PT-04 |
| REQ-PERF-012 | 성능 목표 「메모리」 | §1.1 · §8 PT-03 |
| REQ-PERF-013 | 성능 목표 「초기 로딩」 | §1.1 · §7.1 BENCH-08 |
| REQ-PERF-014 | 성능 목표 「월드 전환」 | §1.1 · §8 PT-01 |
| REQ-PERF-015 | 목표 조정 | §5 · §12.1 |
| REQ-PERF-016 | 측정 결과 의무 | §1.1 · §10.2 |
| REQ-PERF-017 | 「CPU/GPU 프로파일링」 | §1.3 · §8 PT-06 |
| REQ-PERF-018 | 「메모리 사용량 측정」 | §8 PT-03 |
| REQ-PERF-019 | 「로딩 성능 개선」 | §1.1 · §10.1 P7 |
| REQ-TEST-019 | Performance Test 「월드 로딩」 | §8 PT-01 |
| REQ-TEST-020 | Performance Test 「스테이지 전환」 | §8 PT-02 |
| REQ-TEST-021 | Performance Test 「메모리 사용량」 | §8 PT-03 |
| REQ-TEST-022 | Performance Test 「프레임 레이트」 | §8 PT-04 |
| REQ-TEST-023 | Performance Test 「장시간 실행」(Phase 7 목표 「장시간 실행 테스트」) | §8 PT-05 |
| REQ-TEST-027 | 「저사양 환경 테스트」 | §4 · §10.1 P7 |
| REQ-PROC-011 | Phase 0 산출물 「PERFORMANCE_PLAN.md」(목표 「성능 목표 및 검증 계획」) | 문서 전체(§1~§11) |
| REQ-PROC-124 | P2 게이트 「성능 측정 완료」 | §1.3 · §10.1 P2 · §10.2 |
| REQ-PROC-172 | P7 게이트 「심각한 성능 문제 없음」 | §8 PT-04 · §10.1 P7 |
| REQ-PROC-173 | P7 게이트 「메모리 누수 확인」 | §8 PT-05 |
| REQ-PROC-174 | P7 게이트 「목표 성능 달성 여부 보고」 | §10.1 P7 · §10.2 |
