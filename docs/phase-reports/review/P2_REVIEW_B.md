# Phase 2 반박 검토 B — 성능 도구 · 측정 정직성 · 테스트 공백

> 검토자: 독립 반박 검토자 B(이 코드를 쓰지 않음) · 대상: main `d4d8a92` · 날짜 2026-12-05 · 저장소는 읽기만 — 실험은 사본
> `build/scratch/p2_review_b/repo/`(git 제외, `.godot`·`build`·`.git`·`.claude` 빼고 복사 + `build/.gdignore` 복원 + 사본 안 `git init`·커밋).
> 범위: ① 정적 성능 검사(`scene_perf_check`·`asset_check`·C4/T1 연결) ② 실행 중 측정(PerfSource·PerfSampler·QualityPresets·오버레이·벤치 실행기·런처·
> `summarize_bench.py`) ③ 측정 기록 `docs/release/perf/P2_M4_2026-11-30.md` ↔ 원자료 `docs/release/perf/data/2026-11-30_M4-DEV_P2/` ④ Phase 2 필수 ID 테스트 공백.
> 이미 알려진 것(PHASE2_PLAN "단계 1 진행 기록"·NOTES A~D)은 더 나쁘지 않으면 적지 않았다.

## 요약

| 심각도 | 개수 | ID |
|---|---|---|
| CRITICAL | 0 | — |
| MAJOR | 4 | B-01 · B-02 · B-03 · B-04 |
| MINOR | 6 | B-05 · B-06 · B-07 · B-08 · B-09 · B-10 |

- **결론**: "성능 측정 완료"(REQ-PROC-124 보고형)를 **글자 그대로** 무너뜨리는 거짓 초록은 찾지 못했다 — 기록의 표 숫자는 원자료와 일치한다. 그러나 기록의 **품질 문장 두 개가 원자료와 다르다**(B-01 편차 "없음", B-02 GPU 대체 지표 "40~83 %" — 실제로는 0 %가 섞인 무효 값). REQ-PERF-009 ③의 "대체 지표로 GPU 사용량을 봤다"는 M4에서는 성립하지 않는다(B-02).
  기준 기기(Windows) 측정 경로는 요약 단계에서 죽고, 고치면 CPU 사용률을 2.5배 작게 적는다(B-03). PB-T09는 계획이 겨냥한 "릴리스 앱에 오버레이 없음"을 보지 않는다(B-04 — 변이 생존).
- **변이 3개 모두 생존**(사본, 되돌림 확인): M1 App이 프로필 무시하고 오버레이 붙임(B-04) · M2 그림자 지도 크기 적용 삭제(B-05) · M3 GPU 타이머 자리에서 CPU 타이머 읽기(B-06). 스크립트 `build/scratch/p2_review_b/mutate.sh`, 로그 `build/scratch/p2_review_b/mut_*.log`.
- **확인했고 문제없던 것**: 기록의 "표 — 전체"가 `tables.md`와 한 줄도 다르지 않음 · `runs_reduced.json` 86실행에서 frames·fps_avg(±1 %)·p50·p99·원본 SHA-256·GPU 값 0·`gpu_timer_supported=false`를 다시 계산해 `summary.json`과 불일치 0 · 목표 대비 표·예산 대조 표의 손으로 쓴 값(36.9/23.3, 830/359/208, 221.1, node 362, 비디오 28.2/48.0/91.6, 끊김 75~146 ms, load ≤ 1.0 실행 1개)이 원자료와 일치 · 기록이 "달성"을 어디에도 주장하지 않음(판정 칸 판정 불가/미측정) · 기준 기기 없음·vsync 상한·부하 통제 실패·GPU 타이머 미지원·정적 메모리 0 = 미지원을 모두 밝힘 ·
  T1: 도구 없음 + `--phase 2` = fail(`judge_ci.py:352-359`, D-041), 표식 정확히 1개·PASS 요구 · PB-T02·T03 = 견본 위반 목록 **정확 일치** + 실제 프로젝트 `files > 0` + CLI 종료 코드 · PB-T08 = GPU 0/값 있음 두 갈래 · PB-T01 = 모든 생성기·리그·장착 조합, `budgets.json` 값 = §5.2 표 · SCN-01·02 = 계획 행 전 항목 + headless면 실패하는 가드 · W1 판정 = 종료 0·XML 1개·실패 0·suite별 수·skipped 0 · `test_hub_assembly.gd` = 실제 리그·자산 키·품질·고아 0(대역은 TestServices만).
- **표본으로 연 것**: 필수 ID 9개 전부(PB-T01·T02·T03·T04·T06·T08·T09·SCN-01·SCN-02의 계획 행과 태그 시험) + `tests/integration/explore/test_hub_assembly.gd` · `tests/integration/app/test_explore_hub_shell.gd`(오버레이·프로필 부분) · `tests/performance/test_bench_runner_smoke.gd` · 판정기 T1·W1·R3 · 런처 sh/ps1 · `summarize_bench.py` 전체 · `build_windows_bench.sh`(검증·build_info·macos-local) · `export_presets.cfg` 벤치 프리셋.
- **CI**: 사본에서 `tools/ci/run_ci.sh --phase 2`(headless) — 창 모드 ID 미실행으로 R3 fail(예상대로, 게이트는 `--windowed` 필요). 창 모드 게이트 실행 결과는 맨 끝 "CI 실행 기록".

## 발견

### B-01 · MAJOR · CONFIRMED — 측정 기록의 "편차 초과 없음 · rss 10 % 넘은 설정 없음"이 보관 원자료와 다르다(요약 도구가 그 검사를 하지 않는다)

- **위치**: `docs/release/perf/P2_M4_2026-11-30.md:18`(실행 결과 칸 "편차 한도 … 넘은 설정 0") · `:43`("편차 한도(§3.2): fps_avg 15 % 넘은 설정 없음, **rss_peak 10 % 넘은 설정 없음(대표값 표의 최소–최대)**") · `:103`("편차 초과: 없음") ·
  원인 `tools/development/summarize_bench.py:328` — 편차 검사가 `rows`(실사용 측정 · 냉/온 제외)의 `fps_avg`만 본다. 여유 측정 표·`rss_peak_mib` 편차는 계산하지 않는데 기록 본문은 둘 다 "없음"이라고 쓴다.
- **계약**: PERFORMANCE_PLAN §3.2 편차 한도 "`(max − min) / median`이 `fps_avg` 15 %, `rss_peak_mib` 10 % 이하. 넘으면 '편차 초과' → 원인 확인 후 그 설정 5회 재측정" · 같은 §3.2 반복 "설정당 **5회**" · PT-06 ① "실사용 5회 + 여유 3회", ② 스윕 "각 3회" · §1.2 냉/온 "각각 따로 5회".
- **증거(보관본 `summary.json` configs의 `spread` — 도구가 직접 계산해 둔 값)**:
  `BENCH-02 hub headroom 1920 medium` fps 359.4 (328.2–390.5) **spread 0.173 > 0.15** ·
  `BENCH-02 standin headroom 1280 low` **rss spread 0.318 > 0.10**(run `…005953Z-BENCH-02-r2-headroom-1280-low` rss_peak 155.6 vs `…005102Z-…-r1-…` 214.5 MiB) ·
  `BENCH-02 standin headroom 1920 low` fps spread 0.149(경계). 재현: `python3 -I -c "import json;s=json.load(open('docs/release/perf/data/2026-11-30_M4-DEV_P2/summary.json'));[print(e['bench'],e['scene'],e['measurement'],e['resolution_req'],e['quality'],e['fps_avg']['spread'],e['rss_peak_mib']['spread']) for e in s['configs']]"`.
  반복 수도 계약에 못 미친다(실사용 n = 3, 여유 n = 2, 스윕 n = 2, 냉·온 n = 1) — 기록은 명령 칸에 "rep 1~3"을 적었을 뿐 §3.2·PT-06 **미준수로 표시하지 않는다**.
  공정하게 적으면: **실사용 표만 보면** fps 최대 spread 0.146·rss 최대 0.031로 문장이 맞는다(43행의 괄호 "대표값 표"를 실사용 표로 읽는 경우). 그러나 18행·103행은 범위 한정 없이 "설정 0"·"없음"이고,
  RSS spread는 도구가 `summary.json`에 숫자로 넣기만 하고 한도와 비교·출력하지 않는다(`tables.md`에 RSS 편차 줄 없음, 여유 표에는 RSS 열도 없다) — 기록의 RSS 문장은 검사 근거가 없다.
- **실패 시나리오**: 기록은 "장면 비용은 여유 측정 표에서 본다"(주의 1)고 하면서 그 표의 편차 초과(medium 17 %)와 RSS 32 % 흔들림을 "없음"으로 적는다. 읽는 사람(Queen·사용자)은 §3.2 품질 조건이 지켜졌다고 믿는다. 예정된 "조용한 재측정"(Q-D5)도 같은 도구를 쓰면 같은 거짓 "없음"이 다시 나온다.
- **고칠 것**: `summarize_bench.py`가 모든 설정(여유 포함)의 `fps_avg`·`rss_peak_mib` spread를 검사·출력하고, 기록은 반복 수 미달(§3.2·PT-06)을 "측정 조건 위반" 줄에 적는다. 이미 알려진 MC-2 실패와 별개 사항이다(부하 통제가 됐어도 이 문장은 틀렸다).

### B-02 · MAJOR · CONFIRMED — GPU 대체 지표 `gpu_util_pct`가 최고 처리량 설정에서 0 %인데 기록은 "여유 측정 40~83 %"로 요약한다(REQ-PERF-009 ③의 근거가 실제로는 측정 실패)

- **위치**: `docs/release/perf/P2_M4_2026-11-30.md:60`("② 대체 지표: `gpu_util_pct`(시스템 전체 — 실사용 6~15 %, **여유 측정 40~83 %**)") · 같은 파일 여유 측정 표 행 `BENCH-02 허브(실제) | 1280 | low | 1.0 | 1248.2 … | 0.0 / 26.0`(설명 없음).
- **계약**: TEST_PLAN REQ-PERF-009 ③ "GPU 시간을 잴 수 없으면 '미지원' 실측 기록 + **대체 지표**(OS GPU 사용률·해상도 스윕)" · PERFORMANCE_PLAN §1.2 `gpu_util_pct` 행 "시스템 전체 값은 **MC-1·MC-2 아래에서만 의미가 있다**".
- **증거**(`runs_reduced.json` → `outer.gpu_util_pct_system`): `20261130T004806Z-BENCH-02hub-r1-headroom-1280-low` 29표본 중 **28개가 0.0**(나머지 40.0), `…005656Z-…-r2-headroom-1280-low` 29개 중 **28개 0.0**, `…005315Z-…-r2-headroom-1920-low` 29개 중 14개 0.0 — 같은 실행의 프로세스 CPU는 49~56 %, 1,248 FPS로 GPU가 가장 바쁜 설정이다. 1,248 FPS로 그리는 동안 GPU 사용률 0 %가 28초 이어지는 것은 믿기 어렵다(같은 장면 1920 창은 40 %) → 샘플러(`run_bench.sh:86-91` `ioreg … | head -n 1`)가 이 조건에서 값을 못 읽는 것으로 보인다(원인은 추정 — 0이 거짓이라는 판단은 기록이 이 행을 설명 없이 둔 것과 무관하게 성립).
  MC-2는 86실행 중 85실행 실패(보관본 `load_avg_1m_before` ≤ 1.0인 실행 = cold 1개뿐)라 §1.2 문장대로 시스템 전체 GPU 값은 이 기록에서 의미가 없다. 두 번째 대체 지표 `gpu_bound_sweep`도 "판단 불가"(기록이 스스로 밝힘).
- **실패 시나리오**: REQ-PERF-009 ③은 "미지원 + 대체 지표"로 GPU 사용량 모니터링을 대신 충족하는 길이다. 대체 지표 둘이 모두 쓸 수 없는데 기록은 하나를 "40~83 %"라는 정상 범위로 요약해 **GPU 사용량이 대체 지표로 측정됐다**는 인상을 준다. 실제로는 M4에서 GPU 사용량은 측정되지 않았다(타이머 미지원 · 사용률 샘플러 불량 · 스윕 판단 불가).
- **고칠 것**: 기록에 "M4 GPU 사용량 = 미측정(대체 지표 둘 다 무효 — 이유)"으로 적고, 런처의 GPU 샘플러가 0을 연속으로 내면 "미측정"으로 표시(0을 값으로 쓰지 않음 — `gpu_render_ms`의 "0이면 미지원" 규칙과 같은 원리).

### B-03 · MAJOR · CONFIRMED — 기준 기기(Windows) 결과를 요약할 도구가 CPU 사용률을 **분석하는 Mac의 코어 수**로 나누고, Windows 조건 파일에서는 죽는다

- **위치**: `tools/development/summarize_bench.py:15`(`CORES = os.cpu_count() or 10`) · `:147`(`proc_cpu_pct_norm_med = median(cpu) / CORES`) · `:330-332`(`loads`가 비면 `min()` 예외) ·
  `tests/performance/launcher/run_bench.ps1:78`(Windows 조건 키 = `cpu_load_pct_10s_before` — `load_avg_1m_before` 없음) · 사용 지시 `docs/release/perf/WINDOWS_BENCH_HOWTO.md:124`("⑤ 요약 = `summarize_bench.py` … M4 기록과 같은 도구").
- **계약**: PERFORMANCE_PLAN §1.2 `proc_cpu_pct_norm` = "÷ **논리 코어 수**"(측정한 기기의 것) · §1.3 예산 "`proc_cpu_pct_norm` 중앙값 ≤ 70 %" · §3.1 MC-2(Windows: 측정 전 10 s 평균 CPU ≤ 15 %)를 결과에 남김.
- **재현**(사본 `build/scratch/p2_review_b/winsess/` — `run_bench.ps1`이 쓰는 모양 그대로 만든 Windows 세션 2실행, 결과 `device.threads = 4`, `cpu.csv` 280 %):
  `python3 -I tools/development/summarize_bench.py s out` →
  `ValueError: min() iterable argument is empty`(`tables()` 332행 — tables.md 미완성) · 그 전에 쓴 `summary.json`: `cores 10 device threads 4 proc_cpu_pct {'med': 280.0} norm 28.0`.
  올바른 값은 280 ÷ 4 = **70 %**(예산 경계)인데 도구는 **28 %**로 적는다.
- **실패 시나리오**: 사용자가 RD-LOW(2코어 4스레드)에서 돌린 zip을 개발 Mac(10코어)에서 요약하면 CPU 사용률이 2.5배 작게 나오고 §1.3 예산 대조가 "초과 아님"이 된다. 도구가 죽는 부분을 고쳐(빈 load 목록 처리) 돌리면 바로 이 거짓 값이 보고서로 간다. Windows MC-2 값도 요약에 실리지 않아 부하 통제 여부가 기록에서 빠진다.
- **고칠 것**: 정규화는 실행 결과의 `device.threads`(또는 `device.json`)로, Windows 조건 키를 읽어 요약에 싣고, 조건이 비면 "기록 없음"으로 적는다. M4 기록은 분석기 = 측정기라 값이 우연히 맞았다(영향 없음).

### B-04 · MAJOR · CONFIRMED — PB-T09의 "릴리스 프로필에서는 오버레이가 만들어지지 않음"은 정적 함수만 본다: App이 모든 프로필에 오버레이를 붙여도 통과

- **위치**: 시험 `tests/unit/presentation/perf/test_perf_overlay.gd:61-62`(`PerfOverlay.create_if_allowed(&"release")` = null만 확인) · `tests/integration/app/test_explore_hub_shell.gd:128`(같은 정적 호출) ·
  유일한 호출 지점 `presentation/app/app.gd:74`(`_attach_debug_overlay(main, profile)`) · 같은 함수 `:226`(`input.debug_reactions = true`).
- **계약**: TEST_PLAN PB-T09 "디버그 빌드 성능 오버레이 … 릴리스 프로필(**`AppConfig.profile = release`**)에서는 오버레이가 만들어지지 않음" · PERFORMANCE_PLAN §1.3·T-10 "릴리스·벤치 빌드에는 오버레이가 없다(디버그 빌드만)".
- **변이(사본, 되돌림 확인)**: `app.gd:74` `_attach_debug_overlay(main, profile)` → `_attach_debug_overlay(main, &"debug")`(프로필 무시 — 릴리스에도 붙임).
  `build/scratch/p2_review_b/mutate.sh m1_overlay_any_profile … res://tests/unit/presentation/perf res://tests/integration/app` →
  `Overall Summary: 22 test cases | 0 errors | 0 failures`(PB-T09 포함 **전부 통과**, 로그 `build/scratch/p2_review_b/mut_m1_overlay_any_profile.log`).
- **실패 시나리오**: 누군가 App 조립을 고치다 프로필 인수를 잘못 넘기면 **릴리스 빌드**(아이용)에 성능 오버레이 + 매 프레임 PerfSampler 구동 + `input.debug_reactions = true`(디버그 키 반응 — ADR-0026은 디버그·벤치 빌드만)가 들어가는데 PB-T09·셸 통합 시험이 모두 초록이다. 계획 행이 겨냥한 것은 `AppConfig.profile = release`로 **조립한 앱**에 오버레이가 없는 것이다.
- **고칠 것**: ShellFixture/App 부팅을 release 프로필(FakePlatform debug_build = false, bench 태그 없음)로 한 번 돌려 `App.get_debug_overlay() == null`·`InputManager.debug_reactions == false`를 단언(PB-T09 태그 시험 안에서).

### B-05 · MINOR · CONFIRMED — PB-T06은 그림자 지도 크기(2048/4096)를 **자기 보고 값**으로만 본다: 실제 적용 호출을 지워도 통과

- **위치**: `presentation/app/perf/quality_presets.gd:104-106`(`RenderingServer.directional_shadow_atlas_set_size(...)` + `report["shadow_map_size"] = …`) · 시험 `tests/unit/presentation/perf/test_quality_presets.gd:108`(`rep["shadow_map_size"]`를 단언 — 같은 사전의 숫자).
- **계약**: TEST_PLAN PB-T06 "`low`·`medium`·`high` 적용 시 빛·뷰포트·Environment·MultiMesh 값이 PERFORMANCE_PLAN §6 표와 같음" — §6 표 그림자 칸 "Directional 1개, 30 m, **2048**" / "PSSM 2분할, 50 m, **4096**".
- **변이**: `RenderingServer.directional_shadow_atlas_set_size(int(v["shadow_map_size"]), true)` → `pass`(보고 줄은 그대로). `mutate.sh m2_no_shadow_atlas … res://tests/unit/presentation/perf` → `6 test cases | 0 failures`(PB-T04·PB-T06 통과).
- **실패 시나리오**: high가 4096 지도를 실제로는 쓰지 않거나(또는 반대로 low/medium에서 4096이 남거나) 해도 시험은 "적용 기록"만 본다. 측정 기록의 high 비디오 메모리 91.6 MiB("high = 그림자 지도 4096")를 해석하는 근거가 시험으로는 보장되지 않는다. 엔진에 읽기 함수가 없으므로 적용 지점을 주입 가능한 호출(시험에서 기록)로 바꾸거나 PB-T06 문서 칸에 "지도 크기는 자기 보고만"을 명시할 것.

### B-06 · MINOR · CONFIRMED — 실제 계측 어댑터 `GodotPerfSource`를 보는 시험이 없다(GPU↔CPU 타이머를 바꿔 읽어도 전부 통과) · 벤치 실행기 시험은 게이트 CI 밖

- **위치**: `presentation/app/perf/godot_perf_source.gd:83-84` · PB-T08·T09는 계획대로 FakePerfSource만 쓴다 · 실물을 쓰는 시험은 headless(렌더 값 0)뿐 · `tests/performance/test_bench_runner_smoke.gd`는 C6 기본 묶음 밖(`tools/ci/run_tests.sh` 기본 `--add` 네 폴더, 파일 머리 주석 4행).
- **변이**: `viewport_render_gpu_ms`가 `viewport_get_measured_render_time_cpu`를 읽게 바꿈 → `mutate.sh m3_gpu_reads_cpu … res://tests/unit/presentation/perf res://tests/integration/explore res://tests/performance` → `13 test cases | 0 failures`.
- **실패 시나리오**: 이 바꿔치기가 들어가면 M4·Windows 모두 `gpu_timer_supported = true`가 되고 GPU 칸에 CPU 렌더 시간이 실린다 — Phase 2가 Windows 측정으로 답하려는 질문(U-PP-14 "Windows opengl3에서 GPU 타이머가 되나")의 답이 거짓 "지원"이 된다. 같은 이유로 N-D11(첫 측정 빌드에 `player_ms` 계측이 빠짐)은 CI가 아니라 사람이 측정 중에 발견했다 — 벤치 실행기·벤치 허브의 회귀는 `--phase 2` 게이트가 잡지 못한다.
- **고칠 것**: W1(창 모드)에 짧은 BENCH-00 하나(실물 GodotPerfSource — `cpu_render_ms` > 0, GPU 값 ≠ CPU 값 또는 0)와 `tests/performance` 연기 시험을 게이트 단계에 넣는 것을 검토.

### B-07 · MINOR · CONFIRMED — C4 정적 검사가 모듈에 허용된 바이너리 씬·리소스(`.scn`·`.res`)를 **경고도 없이** 건너뛴다 · `.gd` 세터 호출은 못 잡는다

- **위치**: `tools/development/scene_perf_check.gd:89-91`(`is_target` = tscn·tres·gdshader·gdshaderinc·gd) · `tools/development/asset_check.gd:27`(`UNPARSED_MODEL_EXTS = ["fbx","dae","blend","mesh"]` — `res` 없음) ↔ 같은 파일 머리 `:22` "바이너리 .mesh/**.res**는 풀지 않는다(ASSET_WARNING MESH_NOT_PARSED)" — 실제로는 `.res`에 경고가 나오지 않는다.
- **계약**: PERFORMANCE_PLAN §5.5 검사 "Core 씬·**모듈 씬 모두**" · §5.2 "모듈 자산(GLB 등)도 같은 상한" · MODULE_SYSTEM §3.1 표(183·184행) — builtin 모듈 `scenes/`에 `.scn`·`.res`, `assets/`에 `.res` **허용**.
- **증거(사본에서 도구 본체를 직접 불러 확인, `build/scratch/p2_review_b/probe/spc.log`)**: `SPC is_target scn = false` · `res = false` · `AC is_target scn = false` · `res = false`(`mesh = true`). 같은 실행에서 `scan_gd`에
  `e.set_ssao_enabled(true)` · `e.set("sdfgi_enabled", true)` · `l.set_shadow(true)` · `ClassDB.instantiate("ReflectionProbe")` · `e.glow_enabled = true`를 주면 **마지막 1건만** 잡힌다(`SCAN_GD hits=1`).
- **실패 시나리오**: P4 이후 builtin 모듈이 `scenes/hub.scn`(바이너리 — 허용 형식)에 SDFGI·SSR을 켠 Environment나 4096 그림자 Directional을 넣으면 C4는 `files` 수에도 넣지 않고 PASS를 낸다(T1 PASS). 지금은 모듈 0개라 실제 영향은 없다 — 도입 Phase(D-041) 기준으로 "도구 있음 = PASS"가 앞으로의 모듈 씬을 덮지 못한다는 점, 그리고 asset_check 머리 주석이 하지 않는 경고를 한다고 적은 점이 문제.
- **고칠 것**: 대상 밖 형식(`.scn`·`.res`)은 최소한 경고로 세고(모듈 안이면 위반 — 텍스트 저장 권장과 일치), `.gd` 규칙에 `set_<prop>(true)`·`set("<prop>", true)`·`set_shadow(true)` 꼴을 더하거나 한계 줄에 명시.

### B-08 · MINOR · CONFIRMED — 측정한 빌드의 "커밋·git_dirty false"는 도구가 잰 값이 아니라 실행 인수의 메아리다(기본값도 false)

- **위치**: `tests/performance/bench/bench_runner.gd:196`(`"git_dirty": String(_args.get("build_dirty", "false")) == "true"` — 인수가 없으면 **깨끗함**, `git_commit` 기본 `""`) · `tools/development/build_windows_bench.sh:238-262` `step_macos_local` — M4 측정에 쓴 macOS 벤치 빌드는 `build_info.json`(커밋·dirty·PCK SHA-256)을 **쓰지 않는다**(Windows `export` 단계만 쓴다) · 측정 기록 `P2_M4_2026-11-30.md:11`("커밋 `f225c56`(git_dirty **false**)") — 값의 출처는 측정자가 손으로 넘긴 `--commit f225c56 --dirty false`(같은 기록 14행 명령).
- **계약**: PERFORMANCE_PLAN §3.1 MC-6 "벤치 빌드, 커밋 해시·Core 버전 고정 — 다른 빌드 결과를 한 표에 섞지 않는다" · §10.2 빌드 칸 "커밋 <hash>(dirty 여부)".
- **실패 시나리오**: `macos-local`은 작업 트리에서 바로 `--import`·`--export-pack` 한다(추적 안 된 파일·고치던 파일 포함). PCK 해시가 남지 않으니 측정 대상이 f225c56과 같은지 검증할 방법이 없고, `--dirty`를 빼먹은 실행도 결과 JSON에는 `git_dirty: false`로 남는다. N-D11(측정 중 계측 누락 → 다시 빌드)처럼 빌드를 여러 번 만든 세션에서 다른 빌드 결과가 섞여도 기록으로는 구별되지 않는다.
- **고칠 것**: `macos-local`도 `build_info.json`(commit·dirty·untracked·PCK SHA-256)을 쓰고, 런처가 실행마다 그 파일의 commit·dirty·PCK 해시를 결과 폴더에 복사(인수 기본값 = "모름", false 아님).

### B-09 · MINOR · CONFIRMED — §10.2 형식에서 빠진 것: BENCH-03·04 "미측정" 행이 없고, "명령" 칸이 재현 불가능한 스크래치 스크립트를 가리킨다

- **위치**: `docs/release/perf/P2_M4_2026-11-30.md` CPU/GPU 표(49~54행 — BENCH-00·01 대리·02 대리·02 실제만) · 목표 대비 표 "일반 PC … (BENCH-01~04)" 행(38행 — 03·04에 대한 말 없음) · 명령 칸(14행 — "스크래치 오케스트레이터(git 제외 `build/scratch/P2-D/measure.sh`)").
- **계약**: PERFORMANCE_PLAN §10.2 CPU/GPU 표 행 "BENCH-01 · BENCH-02 · 03 월드맵 · 04 메뉴" + "**미측정 행을 지우지 않는다 — '미측정'으로 남긴다**" · 명령 칸 "(그대로 복사)" · REQ-PROC-124 "§10.2 형식으로 **빠짐없이**".
- **실패 시나리오**: 보고형 게이트는 "기록이 빠짐없이 있는가"만 본다 — 행을 지우면 읽는 사람이 BENCH-04(메인 메뉴 — 3D 배경 `presentation/menus/main_menu/menu_backdrop.tscn`이 이미 있어 잴 수 있었다)를 일부러 안 잰 것인지 알 수 없다(§10.1 P2 행이 요구하는 것은 BENCH-02 축약판뿐이라 "미측정"이면 충분하다 — 빠진 것은 측정이 아니라 행이다). 측정 순서(MC-4 번갈아)·기다림(MC-2)·이어 쓰기(첫 세션이 bash 3.2 버그로 멈춘 뒤 같은 세션에 이어 씀 — NOTES_D 122행)를 정한 스크립트가 git 밖에 있어 기록만으로는 절차를 다시 돌릴 수 없다.
- **고칠 것**: BENCH-03·04 행을 "미측정(이유)"으로 넣고, 오케스트레이터를 `tests/performance/launcher/`에 넣거나 기록에 그 내용을 그대로 붙인다.

### B-10 · MINOR · CONFIRMED — 런처가 MC-1·MC-2를 기록만 하고 지키게 하지 않는다(재측정·Windows 측정에도 같은 구멍)

- **위치**: `tests/performance/launcher/run_bench.sh:72-84`(`load_ok`·`other_godot_processes`를 `conditions.json`에 적을 뿐 — 기다림·거부·결과 표시 없음) · `run_bench.ps1:65-79, 92-97`(같음 — 측정 전 10 s CPU 부하를 재고 그대로 실행) · 결과 JSON `conditions`는 실행기가 늘 `-1`/빈 값으로 채운다(`bench_runner.gd:213-214`).
- **계약**: PERFORMANCE_PLAN §3.1 MC-1 "다른 Godot·BoKo 0개 — 어기면 **측정 시작 안 함**" · MC-2 "어기면 **기다렸다 재확인(최대 5분)**, 그래도 높으면 결과에 '부하 통제 실패' 표시 → 판정 무효" · §2.3 런처 1)·5).
- **실패 시나리오**: 첫 M4 측정의 부하 통제 실패(알려진 것)는 스크래치 오케스트레이터가 기다림을 대신했기 때문에 "1개만 통과"로라도 드러났다. 저장소 런처만 쓰는 사용자 Windows 측정(무인 약 20분)과 예정된 "조용한 재측정"은 부하가 높아도 그대로 돌고, 결과 폴더·요약(B-03 — Windows 조건 키를 읽지 않음)에 실패 표시가 남지 않는다. 판정 무효여야 할 기록이 보통 기록과 구별되지 않는다.
- **고칠 것**: 런처가 MC-1이면 실행을 건너뛰고(이유 기록), MC-2면 5분까지 기다린 뒤 결과 폴더에 `load_control_failed: true`를 쓰고, 요약 도구가 그 값을 설정별로 센다.

## CI 실행 기록 (사본 — 저장소는 건드리지 않음)

| 명령(사본 `build/scratch/p2_review_b/repo/`, 내용 = main `d4d8a92` + `build/.gdignore`, 사본 안 커밋 `251b727`) | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 2`(headless) | `CI_VERDICT RESULT: FAIL` — R3 `not_executed=5`(창 모드 ID — 예상대로). 첫 실행은 사본에 `build/.gdignore`가 없어 V5·V10도 실패 → 복원 뒤 다시 돌림(사본 탓, 저장소 문제 아님) |
| `tools/ci/run_ci.sh --phase 2 --windowed` | run `20261204T210856Z-251b727-ygfb` — **`CI_VERDICT RESULT: PASS failed_checks=0`** · W1 testcases 6 · T1 `SCENE_PERF_CHECK:PASS; ASSET_CHECK:PASS`(C4 로그 `files=195` · `files=18 textures=0 meshes=0`) · R1 required 127 missing 0 · R3 not_executed 0 · G1 dirty False |
| 변이 M1~M3(`mutate.sh` — 변이 → 해당 suite → `git checkout`) | 세 변이 모두 0 failures(B-04·B-05·B-06). 끝난 뒤 사본 `git status` 깨끗 |

자동 게이트는 이 커밋에서 초록이다 — 위 발견들은 그 초록이 **덮지 못하는 것**(측정 기록 문장·Windows 요약 경로·릴리스 앱 오버레이·실제 계측 어댑터)이다.
