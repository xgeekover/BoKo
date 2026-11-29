# 성능 측정 기록 — <device_id> · <phase> · <YYYY-MM-DD>

> **양식**(PERFORMANCE_PLAN §10.2 그대로 + Phase 2에 필요한 칸 — P2-C 작성, 실제 측정·작성은 P2-D). 이 파일을 복사해
> `docs/release/perf/<YYYY-MM-DD>_<device_id>_<phase>.md`로 저장하고 `<…>`를 채운다. **미측정 행을 지우지 않는다**("미측정"으로 남긴다).
> 판정 칸 규칙(§10.2·§3.3): "달성"은 기준 기기(§4) 벤치 빌드 원자료를 가리킬 때만. M4 값은 측정값 칸에 "(실측 M4, 기준 기기 아님)"을
> 붙이고 판정 칸은 "판정 불가". 판정 값은 달성 · 미달 · 판정 불가 · 미측정 넷뿐(판정 불가·미측정은 통과가 아니다).
> Phase 2 게이트(REQ-PROC-124)는 **보고형** — 이 기록이 빠짐없이 있으면 "측정 완료"다(달성 여부가 아님). 기준 기기 측정이 없으면 아래
> "기준 기기 측정 여부"에 명시한다.

| 항목 | 값 |
|---|---|
| 기기 | <device.json 요약: 등급(class — low/normal/ref_dev…), 제조사·모델, CPU(코어/스레드), GPU + 드라이버, **엔진 API 줄**(`stdout.log` 첫 줄 또는 결과 `device.video_api_line`), RAM, 저장 장치, 화면 해상도·주사율·OS 배율, OS> |
| 빌드 | Core <ver> · 커밋 <hash>(dirty 여부 — `build_info.json`) · Godot 4.7.2.stable.official.ed1daf0bf · 빌드 종류 bench · 프리셋 <bench_windows / bench_macos> · 템플릿 SHA-256 <…> |
| 조건 | load avg 또는 CPU 부하 10 s 평균 <…>, 다른 Godot 0(MC-1), 전원 <AC>, 측정자 <…>, MC-2 통과 여부 |
| 명령 | `<그대로 복사 — 예: run_bench.cmd (run_bench.ps1 -Rep 5) 또는 tests/performance/launcher/run_bench.sh --exe … --plan full --home …>` |
| 원자료 | `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_<phase>/` (원본 zip SHA-256: …) · 판정 출력 `verdict_perf.json`(judge_perf.py가 생기면) |
| 장면 내용 | BENCH-01·02 = <"대리 장면(standin)" 또는 "scene:<경로>"> — 결과 `settings.content` 그대로. 대리 장면 값은 실제 장면 측정과 섞지 않는다 |
| 기준 기기 측정 여부 | <있음(RD-LOW-01 …) / **없음 — M4만**(이유)> |

## 원문 §10 목표 대비 (REQ-PROC-174 형식)

| 원문 항목 | 목표 | 판정 지표 | 측정값(중앙값, 최소–최대, n) | 판정 | 근거 |
|---|---|---|---|---|---|
| 일반 PC | 60 FPS | fps_avg / low1_fps (BENCH-01~04) | <예: 59.7 (59.5–59.9, 5) / 52 (49–55)> | <달성 / 미달 / 판정 불가 / 미측정> | <링크> |
| 저사양 PC | 30 FPS 이상 | 〃 | | | |
| 메모리 | ≤ 1 GB 목표 측정 | rss_peak_mib (`rss.csv` 최대) | | <측정 완료 + 달성/미달> | |
| 초기 로딩 | 최소화 | boot_to_menu_ms 냉/온 | <BENCH-08 — Phase 2 범위 밖이면 "미측정"> | (목표 확정 전: "기록") | |
| 월드 전환 | 재사용·정리 | world_enter_ms + 정확 검사 3종 | <P4~ — "미측정"> | | |

- PF-1~PF-3(§1.1): 승인 전에는 계수 1.0(평균 ≥ 60 / ≥ 30) + 1 % low 조건으로 판정하고 58.8 기준 판정은 참고로 함께 적는다.
- 편차 한도(§3.2): `(max − min) / median` fps_avg 15 %, rss_peak 10 % — 넘으면 "편차 초과"와 재측정 기록.

## CPU/GPU 사용량 (원문 §10 핵심 목표 「CPU/GPU 사용량 모니터링」 — §1.3, PT-06)

| 장면 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (vm_sim / player / editor / hook) | cpu_render_ms | gpu_render_ms | proc_cpu_pct (norm) | gpu_util_pct (scope) | gpu_bound_sweep | 병목 판단 |
|---|---|---|---|---|---|---|---|---|---|
| BENCH-00 빈 장면(계측 비용 기준선) | 중앙값 / p95 / 최대 | | | | <값 또는 "미지원"> | | <값 또는 "미측정"> | — | — |
| BENCH-01 퍼즐 최악 <(대리)> | | | | | | | | <감소율 % 또는 "미측정"> | <CPU(스크립트·렌더) / GPU / 판단 불가> |
| BENCH-02 허브 <(대리)> | | | | | | | | | |

- 값의 출처: `cpu_*`·`gpu_render_ms` = 결과 JSON `summary`(기기 계산 참고값 — 판정은 원자료 `frame_cpu_gpu`·`samples_1s`로 다시 계산),
  `proc_cpu_pct` = `cpu.csv`(코어 1개 = 100 %, `_norm` = ÷ 논리 코어 수), `gpu_util_pct` = `gpu_util.csv`(scope: Windows = process, macOS = system).
- `gpu_bound_sweep`(PT-06 ②): 여유 측정으로 `--render-scale=1.0 / 0.75 / 0.5` 각 3회 → `frame_ms_p50` 감소율.
- **GPU 칸이 "미지원"이면**(`gpu_timer_supported = false`) 표 아래에 적는다: ① 실측 근거 — 렌더러·드라이버·API 줄(`device.rendering_driver`·
  `video_api_line`), ② 대체 지표 `gpu_util_pct`·`gpu_bound_sweep` 값, ③ 원문 대비 변경에 대한 사용자 확인 상태(U-PP-13 — 답이 없으면
  "확인 요청 중", GPU 행을 빼지 않는다).
- Windows 기기에서는 **GPU 타이머 지원 여부 자체가 Phase 2 실측 항목**이다(U-PP-14 — F4-E1 후속): <supported / unsupported + 드라이버>.

## Phase 2 확인 항목 (PERFORMANCE_PLAN §10.1 P2 행)

| 항목 | 결과 | 근거 |
|---|---|---|
| draw call 정의 — UI(2D) 그리기 포함 여부(U-PP-05) | <UI 숨김 / 보임 값> | |
| 품질 설정 동작(U-PP-07) — `scaling_3d_scale`·MSAA가 Compatibility에서 기대대로인가 | <low / medium / high 측정값, 스크린샷> | |
| 성능 오버레이 CPU·GPU 행(PB-T08·T09 — CI) | <run_id · PASS> | `required_tests.json` |
| GPU 타이머 지원 여부 | M4: <미지원(실측)> · Windows: <…> | |

## 예산 대조 (§5) · 미달 항목의 원인·대책 · 편차 초과 기록 · 근사 환경 결과(판정 불가 표시)

| 예산 항목(§5.1·§1.3) | 예산(경고 — P7 전까지) | 측정값 | 초과 여부 | 원인·대책 |
|---|---|---|---|---|
| SC-HUB draw_calls_med low / med | ≤ 150 / ≤ 300 | | | |
| SC-HUB primitives_med low / med | ≤ 150 k / ≤ 300 k | | | |
| SC-PUZZLE draw_calls_med low / med | ≤ 250 / ≤ 400 | | | |
| cpu_script_ms p95 | ≤ 8 ms | | | |
| cpu_render_ms p95 | ≤ 12 ms | | | |
| gpu_render_ms p95(지원될 때, 여유 측정) | ≤ 25 ms | | | |
| proc_cpu_pct_norm 중앙값 | ≤ 70 % | | | |
| RSS 설계 상한 | ≤ 600 MiB | | | |

- 근사 환경(§4.4 AP-1~5) 결과는 "판정 불가(근사 AP-n)"로 적고 수치는 참고로만.
- 측정 조건 위반(MC-2 부하 등)이 있었던 실행은 표시하고, 판정에 썼는지 적는다.
