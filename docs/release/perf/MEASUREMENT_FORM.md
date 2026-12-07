# 성능 측정 기록 — <device_id> · <phase> · <YYYY-MM-DD>

> **양식**(PERFORMANCE_PLAN §10.2 그대로 + Phase 2에 필요한 칸 — P2-C 작성, P2-D 첫 사용, Phase 2 수정 라운드 FX2-2 고침 — B-01·B-02·B-09).
> 이 파일을 복사해 `docs/release/perf/<YYYY-MM-DD>_<device_id>_<phase>.md`로 저장하고 `<…>`를 채운다.
> 이 양식의 문서 이름 없는 `§`는 **PERFORMANCE_PLAN**의 절이다("원문 §" = ORIGINAL_SPEC). 판정 칸 규칙(§10.2·§3.3): "달성"은 기준 기기(§4) 벤치 빌드 원자료를 가리킬 때만. M4 값은 측정값 칸에 "(실측 M4, 기준 기기 아님)"을
> 붙이고 판정 칸은 "판정 불가". 판정 값은 달성 · 미달 · 판정 불가 · 미측정 넷뿐(판정 불가·미측정은 통과가 아니다).
> Phase 2 게이트(REQ-PROC-124)는 **보고형** — 이 기록이 빠짐없이 있으면 "측정 완료"다(달성 여부가 아님). 기준 기기 측정이 없으면 아래
> "기준 기기 측정 여부"에 명시한다.

## 채우는 규칙 (먼저 읽기 — 손으로 "없음"·"정상"이라 쓰지 않는다)

1. **표와 품질 문장은 요약 도구 출력에서 옮긴다**: `python3 -I tools/development/summarize_bench.py <세션> <출력>` → `tables.md`.
   특히 `tables.md`의 **"측정 품질 점검(자동)" 절은 아래 같은 이름의 절에 그대로 붙인다**(편차·반복 수·MC-1·MC-2·GPU 대체 지표·코어 수·빌드).
   그 절이 "편차 초과: 없음"이라고 하지 않았으면 기록 어디에도 "편차 초과 없음"을 쓰지 않는다(범위를 줄여 쓰지도 않는다 — "실사용 표만" 등).
2. **반복 수**(§3.2 실사용 설정당 5 · §1.2 냉/온 각 5 · PT-06 여유 3 · 배율 스윕 각 3): 도구가 "반복 수 미달"로 적은 설정은 머리 표
   "측정 조건 위반" 칸에 **개수와 설정 이름을 그대로** 적는다(명령 칸의 "rep 1~3" 같은 표기로 대신하지 않는다).
3. **조건이 맞지 않은 실행은 유효 측정처럼 쓰지 않는다**(§3.1, Queen E-7): 도구의 "판정 무효 설정" 목록(MC-2 부하 통제 실패·MC-1·반복 수
   미달·편차 초과·편차 판단 불가)에 든 설정 값은 표에 남기되 판정 칸은 "판정 불가(측정 조건 위반 — 이유)"로만 쓴다. 런처가 MC-1로 건너뛴
   실행(SKIPPED)은 실행 결과 칸에 개수로.
4. **GPU 대체 지표**: 도구의 "GPU 사용률 대체 지표" 줄이 **미측정**이면(샘플러가 0을 냄 · 시스템 전체 값인데 MC-1·MC-2 실패) 기록에 GPU 사용률
   범위(예: "40~83 %")를 쓰지 않고 **"GPU 사용량 = 미측정(대체 지표 무효 — 도구가 준 이유)"**로 쓴다. `gpu_bound_sweep`이 "판단 불가"면 그것도
   그렇게. 두 대체 지표가 다 무효면 REQ-PERF-009 ③ 칸은 "미지원(실측) + 대체 지표 미측정 — 사용자 확인 요청(U-PP-13)"이다.
5. **미측정 행을 지우지 않는다**(§10.2): `tables.md`의 "§10.2 장면 행" 표에서 **미측정**인 벤치(예: BENCH-03 월드맵·BENCH-04 메뉴)는 아래
   목표 대비 표·CPU/GPU 표에 **행으로 남기고** "미측정 — <이유>"(예: "P5 월드맵 전", "Phase 2 계획(§10.1)은 BENCH-02 축약판만")로 쓴다.
   냉/온시작이 없으면 그 표도 "미측정 — 이유" 한 줄.
6. **명령 칸은 저장소 안 스크립트를 그대로 복사**: `tests/performance/launcher/run_matrix.sh …`(macOS·Linux 측정 행렬) 또는
   `run_bench.cmd`/`run_bench.ps1 …`(Windows), 그리고 세션의 `plan.json` `reps`. git 밖 스크래치 스크립트를 가리키지 않는다 — 다시 돌릴 수
   없는 절차는 기록이 아니다. 이어 쓴 세션(`--resume`)이면 그 사실과 `conditions_session.txt`의 `== … resumed` 줄을 적는다.
7. **빌드 칸은 손으로 쓰지 않는다**: 결과 `build`(실행기가 실행 파일 옆 `build_info.json`에서 읽음 — `source: build_info.json`, 커밋·dirty·
   PCK SHA-256)를 옮긴다. `source`가 `args`·`none`이거나 도구가 "빌드 섞임"·"빌드 모름"을 적었으면 그대로 적고 판정 칸은 판정 불가(MC-6).
8. **CPU 사용률 정규화**: `proc_cpu_pct_norm`은 측정한 기기의 논리 코어 수로 나눈 값이다(도구의 "CPU 정규화" 줄 — 결과 `device.threads`).
   그 줄이 "코어 수 기록 없음"이면 norm 칸은 "—(코어 수 기록 없음)".
9. **조건 칸 이름·런처 인수**(v0.5.2 PERFORMANCE_PLAN §2.3 — Queen D-058, P3-D 요청 4): MC-2 줄은 `conditions.json`의 칸을 그대로 옮긴다 —
   macOS·Linux(`run_bench.sh`) `mc2_metric`(`cpu_pct_10s` | `load_1m`) + macOS `cpu_load_pct_10s_before`·`load_max_pct`·`cpu_sample_s`(기록만 `load_avg_1m_record`)
   · Linux `load_avg_1m_before`·`load_max` / Windows(`run_bench.ps1`) `cpu_load_pct_10s_before`·`load_max_pct`·`load_ok`. 명령 칸의 런처 인수 이름:
   `--cpu-max-pct`·`--cpu-sample-s`(macOS)·`--load-max`(Linux)·`-LoadMaxPct`·`-McWaitS`·`-McPollS`(Windows). 시험 전용 `--cpu-override`·`--load-override`·
   `--mc2-metric`·`--process-list-file`이 명령에 있으면 **측정 기록이 아니다**(시험 실행). P3 퍼즐 측정은 `--layout`·`--puzzle-mode`(+ 실행기 `--puzzle-program`)·
   `run_matrix.sh --plan p3`·`run_bench.ps1 -Plan p3`를 그대로 적고, 창 모드 값은 도구의 "창 그리기 부족"(결과 `frames_drawn` < 측정 프레임 90 %) 줄을 확인한다.

| 항목 | 값 |
|---|---|
| 기기 | <device.json 요약: 등급(class — low/normal/ref_dev…), 제조사·모델, CPU(코어/스레드), GPU + 드라이버, **엔진 API 줄**(`stdout.log` 첫 줄 또는 결과 `device.video_api_line`), RAM, 저장 장치, 화면 해상도·주사율·OS 배율, OS> |
| 빌드 | Core <ver> · 커밋 <hash>(dirty 여부) — **결과 `build.source` = <build_info.json / args / none>**, PCK SHA-256 <…> (규칙 7) · Godot 4.7.2.stable.official.ed1daf0bf · 빌드 종류 bench · 프리셋 <bench_windows / bench_macos> · 템플릿 SHA-256 <…> |
| 조건 | 도구 "측정 품질 점검"의 MC-1 줄 · MC-2 줄을 그대로(규칙 1·3) — 전원 <AC>, 측정자 <…> |
| 명령 | `<그대로 복사 — tests/performance/launcher/run_matrix.sh --exe … --device-id … 또는 run_bench.cmd (run_bench.ps1 -Rep 5)>` · `plan.json` reps `<…>` (규칙 6) |
| 원자료 | `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_<phase>/` (원본 zip SHA-256: …) · 요약 `summary.json`·`tables.md`(summarize_bench.py) · 판정 출력 `verdict_perf.json`(judge_perf.py가 생기면) |
| 장면 내용 | BENCH-01·02 = <"대리 장면(standin)" 또는 "scene:<경로>"> — 결과 `settings.content` 그대로. 대리 장면 값은 실제 장면 측정과 섞지 않는다 |
| 기준 기기 측정 여부 | <있음(RD-LOW-01 …) / **없음 — M4만**(이유)> |
| 실행 결과 | <COMPLETED n · SKIPPED(MC-1) n · TIMEOUT n · stdout·stderr ERROR 줄 n — 도구 "결과" 줄> |
| 측정 조건 위반 | <도구 "반복 수 미달" · "판정 무효 설정" 개수와 이름 — 없으면 도구가 "없음"이라 쓴 경우에만 "없음"> (규칙 2·3) |

## 원문 §10 목표 대비 (REQ-PROC-174 형식)

| 원문 항목 | 목표 | 판정 지표 | 측정값(중앙값, 최소–최대, n) | 판정 | 근거 |
|---|---|---|---|---|---|
| 일반 PC | 60 FPS | fps_avg / low1_fps — BENCH-01 · BENCH-02 · BENCH-03 · BENCH-04 **각각**(미측정 벤치는 "BENCH-03 미측정 — 이유") | <예: BENCH-02 59.7 (59.5–59.9, 5) / 52 (49–55) · BENCH-03 미측정 — P5 · BENCH-04 미측정 — …> | <달성 / 미달 / 판정 불가 / 미측정> | <링크> |
| 저사양 PC | 30 FPS 이상 | 〃 | | | |
| 메모리 | ≤ 1 GB 목표 측정 | rss_peak_mib (`rss.csv` 최대) — 편차 10 % 넘는 설정은 도구가 표시 | | <측정 완료 + 달성/미달> | |
| 초기 로딩 | 최소화 | boot_to_menu_ms 냉/온 | <BENCH-08 — Phase 2 범위 밖이면 "미측정 — 이유"> | (목표 확정 전: "기록") | |
| 월드 전환 | 재사용·정리 | world_enter_ms + 정확 검사 3종 | <P4~ — "미측정 — 이유"> | | |

- PF-1~PF-3(§1.1): 승인 전에는 계수 1.0(평균 ≥ 60 / ≥ 30) + 1 % low 조건으로 판정하고 58.8 기준 판정은 참고로 함께 적는다.
- 편차 한도(§3.2): `(max − min) / median` fps_avg 15 %, rss_peak 10 % — **모든 설정**(여유 측정 포함)에 도구가 검사한다. 넘으면 "편차 초과"와
  재측정 기록. n < 2인 설정은 "편차 판단 불가"(통과가 아니다).

## CPU/GPU 사용량 (원문 §10 핵심 목표 「CPU/GPU 사용량 모니터링」 — PERFORMANCE_PLAN §1.3, PT-06)

| 장면 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (vm_sim / player / editor / hook) | cpu_render_ms | gpu_render_ms | proc_cpu_pct (norm ÷ 측정 기기 논리 코어) | gpu_util_pct (scope) | gpu_bound_sweep | 병목 판단 |
|---|---|---|---|---|---|---|---|---|---|
| BENCH-00 빈 장면(계측 비용 기준선) | 중앙값 / p95 / 최대 | | | | <값 또는 "미지원"> | | <값 또는 "미측정 — 이유"> | — | — |
| BENCH-01 퍼즐 최악 <(대리)> | | | | | | | | <감소율 % 또는 "미측정"·"판단 불가"> | <CPU(스크립트·렌더) / GPU / 판단 불가> |
| BENCH-02 허브 <(대리) / (실제)> | | | | | | | | | |
| BENCH-03 월드맵 | <측정값 또는 "미측정 — 이유"(행을 지우지 않는다)> | | | | | | | | |
| BENCH-04 메뉴 | <측정값 또는 "미측정 — 이유"> | | | | | | | | |

- 값의 출처: `cpu_*`·`gpu_render_ms` = 결과 JSON `summary`(기기 계산 참고값 — 판정은 원자료 `frame_cpu_gpu`·`samples_1s`로 다시 계산),
  `proc_cpu_pct` = `cpu.csv`(코어 1개 = 100 %, `_norm` = ÷ **측정한 기기의** 논리 코어 수 — 결과 `device.threads`), `gpu_util_pct` = `gpu_util.csv`
  (scope: Windows = process, macOS·Linux = system).
- `gpu_util_pct` 칸은 도구가 준 값 또는 "미측정(이유)"을 그대로(규칙 4): 샘플러가 0을 내는 실행(측정 창 표본 중 0이 25 % 넘거나 3번 이상 연속)·
  시스템 전체 값인데 MC-1·MC-2를 통과하지 못한 실행이 하나라도 있으면 그 설정은 "미측정"이다.
- `gpu_bound_sweep`(PT-06 ②): 여유 측정으로 `--render-scale=1.0 / 0.75 / 0.5` 각 3회 → `frame_ms_p50` 감소율.
- **GPU 칸이 "미지원"이면**(`gpu_timer_supported = false`) 표 아래에 적는다: ① 실측 근거 — 렌더러·드라이버·API 줄(`device.rendering_driver`·
  `video_api_line`), ② 대체 지표 `gpu_util_pct`·`gpu_bound_sweep`의 **도구 판정**(값 또는 "미측정(이유)" — 무효면 범위를 쓰지 않는다),
  ③ 원문 대비 변경에 대한 사용자 확인 상태(U-PP-13 — 답이 없으면 "확인 요청 중", GPU 행을 빼지 않는다).
- Windows 기기에서는 **GPU 타이머 지원 여부 자체가 Phase 2 실측 항목**이다(U-PP-14 — F4-E1 후속): <supported / unsupported + 드라이버>.

## 측정 품질 점검 (자동 — `tables.md`의 같은 절을 그대로 붙인다, 규칙 1)

<붙이기: 계약 반복 수 · 이 세션의 계획 · 반복 수 미달 · 편차 초과 · 편차 판단 불가 · MC-1 · MC-2 · GPU 사용률 대체 지표 · CPU 정규화 · 빌드 ·
판정 무효 설정 · 결과 · ERROR 줄>

## Phase 2 확인 항목 (PERFORMANCE_PLAN §10.1 P2 행)

| 항목 | 결과 | 근거 |
|---|---|---|
| draw call 정의 — UI(2D) 그리기 포함 여부(U-PP-05) | <UI 숨김 / 보임 값> | |
| 품질 설정 동작(U-PP-07) — `scaling_3d_scale`·MSAA가 Compatibility에서 기대대로인가 | <low / medium / high 측정값, 스크린샷> | |
| 성능 오버레이 CPU·GPU 행(PB-T08·T09 — CI) | <run_id · PASS> | `required_tests.json` |
| GPU 타이머 지원 여부 | M4: <미지원(실측)> · Windows: <…> | |
| GPU 사용량(대체 지표) | <도구 "GPU 사용률 대체 지표" 줄 — 측정 / 일부 측정 / **미측정(이유)**> | `tables.md` |

## 예산 대조 (§5) · 미달 항목의 원인·대책 · 편차 초과 기록 · 근사 환경 결과(판정 불가 표시)

| 예산 항목(§5.1·§1.3) | 예산(경고 — P7 전까지) | 측정값 | 초과 여부 | 원인·대책 |
|---|---|---|---|---|
| SC-HUB draw_calls_med low / med | ≤ 150 / ≤ 300 | | | |
| SC-HUB primitives_med low / med | ≤ 150 k / ≤ 300 k | | | |
| SC-PUZZLE draw_calls_med low / med | ≤ 250 / ≤ 400 | | | |
| cpu_script_ms p95 | ≤ 8 ms | | | |
| cpu_render_ms p95 | ≤ 12 ms | | | |
| gpu_render_ms p95(지원될 때, 여유 측정) | ≤ 25 ms | | | |
| proc_cpu_pct_norm 중앙값(÷ 측정 기기 논리 코어) | ≤ 70 % | | | |
| RSS 설계 상한 | ≤ 600 MiB | | | |

- 근사 환경(§4.4 AP-1~5) 결과는 "판정 불가(근사 AP-n)"로 적고 수치는 참고로만.
- 측정 조건 위반(MC-1·MC-2·반복 수 미달·편차 초과)이 있었던 설정은 도구의 "판정 무효 설정" 목록 그대로 표시하고, 판정에 쓰지 않는다(규칙 3).
- 편차 초과 기록: 도구의 "편차 초과" 줄 그대로 + 원인 확인·재측정 여부(§3.2 — 두 번째도 넘으면 "판정 불가(측정 불안정)").
