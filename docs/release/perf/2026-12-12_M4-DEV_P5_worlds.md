# 성능 측정 기록 — M4-DEV · P5 네 월드(BENCH-05 · PT-01 · PT-02) · 부팅 `module_discover_ms`(BENCH-08) · 월드맵 섬 8개(BENCH-03) · 2026-12-12

> `MEASUREMENT_FORM.md` 형식 **축약**(P5-M 할 일 1·2·3·5·8 — PERFORMANCE_PLAN §10.1 P5 행 "4개 월드 부팅 `module_discover_ms` ≤ 300 ms 확인(예산), BENCH-03 월드맵,
> 리허설 모듈 추가 전후 부팅 시간 비교" + 브리프 1번 PT-01 ①②③ · PT-02 일부). 문서 이름 없는 `§`는 PERFORMANCE_PLAN의 절이다.
> **M4-DEV = 참고값 — 판정 불가(기준 기기 Windows RD-LOW 아님)**(§10.2 · §3.3): 아래 판정 칸은 모두 "판정 불가"이고 `judge_perf.py`의 판정도 REFERENCE_ONLY다.
> **P5 게이트에 성능 달성 항목은 없다**(§10.1 — 기록 · 예산 대조 경고). 원문 §10 목표 대비 표는 이 기록이 잰 행만 채운다(나머지 행 = "범위 밖", 측정한 것처럼 쓰지 않는다).
> P4 기록(`2026-12-08_M4-DEV_P4_w1_transitions.md`)이 "측정 조건 위반 — 참고"로 끝난 까닭(다른 작업자의 Godot · dirty 빌드 · 런처 밖 직접 실행)은 이번에 **모두 없다**:
> 혼자 도는 기계(Queen 보장) · 커밋된 깨끗한 빌드 · 66번 모두 런처(`run_matrix.sh --plan p5`)가 MC-1·MC-2를 실행마다 보고 기록.

| 항목 | 값 |
|---|---|
| 실행자 · 일시 | P5-M · 2026-12-12 11:10:34Z ~ 12:06:32Z(66번 — 56분) · 화면 풀림(30 s마다 `ioreg … CGSSessionScreenIsLocked` 기록 — 측정 동안 잠김 0번) · `caffeinate -dimsu` |
| 기기 | 개발 머신 M4-DEV(등급 `ref_dev` — **기준 기기 아님**): Apple M4(10스레드 — 결과 `device.threads`) · RAM 16384 MiB · GPU Apple M4 · 엔진 API 줄 `OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4`(창 실행 — headless는 렌더러 없음) · macOS 27.2.0 · 화면 2560x1440@144 · 배율 100 % · 전원 AC |
| 빌드 | **macOS 로컬 벤치 빌드**(`tools/development/build_windows_bench.sh --step macos-local` — 공식 4.7.2 macOS **릴리스** 템플릿 + `--export-pack bench_macos` + `override.cfg`) · 결과 `build.source = build_info.json` · 커밋 **`9b62ee1`**(main `b5ffee6` = Core 0.2.2 + 이 단계의 벤치 코드만) · **`git_dirty: false`** · `git_untracked` 없음 · PCK SHA-256 `73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a`(66/66 같은 빌드 — 같은 커밋 Windows zip의 PCK와 같은 해시, 6절) · Godot 4.7.2.stable.official.ed1daf0bf · 프리셋 `bench_macos` · 템플릿 tpz SHA-256 `f298490b…248011`(공식 SHA-512 대조 일치) · 결과 `build.core_version` 0.2.2 |
| 조건 | 런처 `conditions.json`(실행마다 직전): **MC-1 다른 Godot·BoKo 실행 파일 0 — 66/66 맞음**(셈 방법 executable_name) · **MC-2 10 s 시스템 CPU ≤ 15 % — 66/66 맞음, 부하 통제 실패 0**(값 1 ~ 14 %, 중앙값 2 %) · 기다린 시간 최대 11 s(한 번 보기 = 표본 10 s) · SKIPPED 0 · 표: 데이터 `p5_tables.md` "조건" 절 |
| 명령 | `tools/development/build_windows_bench.sh --step macos-local` → `caffeinate -dimsu tools/ci/to 9000 build/macos_bench_local/run_matrix.sh --exe build/macos_bench_local/BoKo_bench --plan p5 --device-id M4-DEV --device-class ref_dev --out build/perf/p5_m4`(외부 상한 150분 — 56분에 끝남) · `plan.json` reps `{"real_use": 5, "map": 3}` · 창 `1920x1080` + `headless`(BENCH-05) · 월드맵 창 `1280x720` + `1920x1080` · 품질 low · 실사용(vsync 켬 + max_fps 60) → 정리 `python3 -I tools/performance/p5_tables.py build/perf/p5_m4 --out <폴더>`(PT-01 판정 = 안에서 `judge_perf.judge_pt01`을 묶음 × 창마다) · BENCH-03 프레임 표 `python3 -I tools/development/summarize_bench.py build/perf/p5_m4 <폴더>` |
| 원자료 | `docs/release/perf/data/2026-12-12_M4-DEV_P5_worlds/` — `p5_reduced.json`(66번 — 실행마다 조건 · 빌드 · 설정 · `content_stats` · `transitions[]` · 측정 창 요약 · 원본 결과 SHA-256·크기, 프레임 배열 없음 — 한 줄 JSON) · `p5_tables.md`·`p5_summary.json` · `pt01_{real,rehearsal}_{windowed,headless}/`(pt01.json·pt01.md) · `bench03_tables.md`·`bench03_summary.json`(summarize_bench) · `plan.json` · `conditions_session.txt` · `build_info_macos_bench.json` · `build_info_windows_bench.json`. 프레임 원자료(headless 실행마다 수십만 프레임)는 `build/perf/p5_m4/`(git 제외) |
| 장면 내용 | BENCH-05 = `settings.content = scene:res://tests/performance/bench/bench_worlds.tscn`(`settings.world` · `settings.modules`) · BENCH-08 = `bench_boot.tscn` · BENCH-03 = `bench_worldmap.tscn` — 모두 제품 셸(main.tscn + App.boot, 셸 프로필 release, 서비스 프로필 bench, 벤치 저장 `user://bench/<이름>/` 실행마다 비움) + **실제 모듈**(`res://modules` 네 월드). 리허설 견본 `sky_garden` = `tests/performance/fixtures/rehearsal/`(예제와 같은 바이트 — 메모 N-5M-01) · 지도 견본 4 = `tests/performance/fixtures/map_samples/`(sky_garden에서 생성 — N-5M-02). 상세: 1절 머리 |
| 기준 기기 측정 여부 | **없음 — M4만**(기준 저사양 Windows PC 측정은 사람 몫 — 새 zip 6절, `WINDOWS_BENCH_HOWTO.md` `run_bench_p5.cmd`) |
| 실행 결과 | COMPLETED **66/66**(BENCH-05 50 · BENCH-08 10 · BENCH-03 6) · SKIPPED 0 · TIMEOUT 0 · 전환 **410/410 ok**(BENCH-05 — 창 205 · headless 205, 실행마다 `all_ok`) · 창 실행 `frames_drawn` = 측정 프레임 41/41 · 표준 출력 `ERROR` 줄 0(summarize_bench "ERROR 줄 합: 0") |
| 측정 조건 위반 | MC-1 · MC-2 · MC-6 위반 **없음**. summarize_bench "판정 무효 설정" **2개 — BENCH-03 두 창 모두 "반복 수 미달 3/5"(브리프 3번이 창 3회로 정함 — PT-04 계약 5회와 다름, N-5M-08) + "편차 초과 fps_avg 16.1 % · 19.9 % > 15 %"**(M4 실사용 vsync 상한 흔들림 — 4절) → 그 두 설정의 FPS 값은 "판정 불가(측정 조건 위반 — 반복 수 미달 · 편차 초과)" |

## 1. PT-01 월드 로딩 — 네 월드 × ① 세션 첫 진입 ② 퍼즐에서 돌아온 재진입 ③ 다른 월드에서 넘어온 교차 진입 (실측 M4, 기준 기기 아님 — 참고)

**대본**(`bench_worlds.gd` 머리 주석 — 한 프로세스 = 대상 월드 k 한 바퀴, 실행마다 새 프로세스): 벤치 저장 = 묶음의 모든 월드를 ★3으로 끝낸 저장(N-5M-04 — 큰 보드는 새 저장에서
잠겨 있고 릴리스 벤치 빌드는 `--unlock-all`이 듣지 않음) → 메인 메뉴 → 월드맵 → **① k 허브**(`world_enter_ms` first) → 1 s → 가장 큰 보드(`stage_enter_ms` first) → 기준 해답
3배속 → 보상(RESULT) → **② 허브**(`stage_exit_ms` return) → 가장 작은 보드(entry hub) → 기준 해답 → 같은 미션에 다음이 있으면 T10 다음 스테이지(entry next) → ② 허브 →
월드맵(`map_enter_ms` — 예산 없음, 앞 월드 경로 검사) → **③ 지도 순서 다음 월드 허브**(`world_enter_ms` cross, prev_world = k) → 실행기 측정 창 3 s + 10 s(그 허브 체류).
그래서 월드 X의 ③ 값은 지도 순서 **앞** 월드 실행에서 나온다(W2 ← W1 · W3 ← W2 · W4 ← W3 · W1 ← W4). 시작 = GameManager 요청 호출 직전, 끝 = 도착 조건이 처음 참인 프레임의
**다음 프레임**(§1.2 — P4와 같은 정의). 전환 연출 길이 = 제품 1.0(덮개 명목: 월드 600 ms 구름 · 스테이지 800 ms 타일).

**창**(1920×1080, 실사용 low) — 중앙값(최소–최대, n). 예산 §5.8(RD-LOW 추정): `world_enter_ms` ≤ 3000 · `stage_exit_ms` ≤ 2000.

| 월드 | ① first `world_enter_ms` | ② return `stage_exit_ms` | ③ cross `world_enter_ms`(앞 월드) | 전환 중 최대 프레임 ms ① / ③ (중앙값) | 덮개 밖 > 100 ms | 판정 |
|---|---|---|---|---|---|---|
| W1 adventure_island | **961.3** (922.5–1005.2, 5) | 1056.3 (993.9–1132.6, 10) | 873.6 (841.0–884.3, 5) ← W4 | 445.7 · 389.9 (네 월드 묶음) | **0** | 판정 불가(M4 참고) |
| W2 robo_factory | **917.3** (871.7–923.3, 5) | 1083.2 (1058.8–1100.5, 10) | 863.9 (839.3–896.1, 5) ← W1 | 〃 | **0** | 판정 불가(M4 참고) |
| W3 mystery_forest | **926.8** (918.8–971.9, 5) | 1053.7 (933.6–1116.1, 10) | 870.5 (817.1–924.4, 5) ← W2 | 〃 | **0** | 판정 불가(M4 참고) |
| W4 space_adventure | **932.5** (905.4–973.6, 5) | 1059.9 (1011.6–1129.1, 10) | 858.8 (813.6–905.8, 5) ← W3 | 〃 | **0** | 판정 불가(M4 참고) |

**리허설 견본 — 실제 4개와 따로**(같은 대본, 모듈 묶음 `rehearsal` = 실제 4 + `sky_garden` — 지도 순서 끝이라 교차 = sky_garden → W1 → sky_garden):

| 월드 | ① first | ② return | ③ cross | 판정 |
|---|---|---|---|---|
| sky_garden(리허설) | 896.7 (880.5–930.8, 5) | 999.5 (943.2–1033.3, 10) | 864.8 (811.1–895.5, 5) ← W1 | 판정 불가(M4 참고 · 견본) |
| W1 adventure_island(5모듈 실행 안의 교차) | — | — | 850.1 (822.3–876.3, 5) ← sky_garden | 〃 |

**headless**(같은 벤치 빌드 `--headless` — 렌더 없음): 네 월드 · 리허설 모두 ① 595.7 ~ 596.7 · ③ 595.9 ~ 597.1 · ② 790.5 ~ 796.0 ms(덮개 명목 600 · 800 ms와 같다 — 최대 프레임 ≤ 34 ms,
> 100 ms 0). 표: 데이터 `p5_tables.md` "PT-01 표".

```
PT01_RESULT[real_windowed]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=80 · TRANSITION_BUDGETS: ok rows=31 over=0
PT01_RESULT[real_headless]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=80 · TRANSITION_BUDGETS: ok rows=31 over=0
PT01_RESULT[rehearsal_windowed]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=25 · TRANSITION_BUDGETS: ok rows=9 over=0
PT01_RESULT[rehearsal_headless]: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=25 · TRANSITION_BUDGETS: ok rows=9 over=0
```

| PT-01 항목(§8) | M4 참고 값(창 + headless) | 판정 |
|---|---|---|
| (정확) 이전 월드 전용 경로 `has_cached` = false 전부 | 교차 진입 **60/60**(실제 40 · 리허설 20)에서 앞 월드 경로 `stale_cached` **0** — 검사한 경로 = 전환마다 **1개**(그 월드 범위에 든 것 = 허브 씬 하나, `world_scope_after` 1). 월드맵 도착 때도 60/60 0. **P4에서 대상 0이던 검사가 처음으로 뜻을 가졌다** — 다만 월드 범위에 허브 씬만 들므로(소품·스크립트는 Core 범위 또는 씬 안 하위 자원) 얇은 검사다 | 판정 불가(M4 참고) |
| (정확) Core 범위 재로드 0 | 0 / 410 전환(창 205 · headless 205) — 전환마다 Core 경로 2 ~ 4개 디스크 로드 증가 합 | 판정 불가(M4 참고) |
| (정확) 진입 실패 0 | 0(전환 410/410 ok · COMPLETED 50/50) | 판정 불가(M4 참고) |
| (예산) `world_enter_ms` 중앙값 ≤ 3 s | 최대 중앙값 961.3(W1 first, 창) — 예산의 32 % | 판정 불가(M4 참고) |
| 반복 각 5회(새 프로세스) | first 5 · cross 5 · return 10(큰 보드 + 작은 보드 뒤) — 월드마다 | — |

**진입 전후 검사점**(창, 중앙값 — `static_mib`은 **릴리스 템플릿에서 늘 0**(엔진이 세지 않음 — P4와 같음), 그래서 RSS를 본다):

| 전환 | RSS MiB 전 → 후 | resource_count 전 → 후 | orphan_nodes 후 |
|---|---|---|---|
| ① 월드맵 → 허브 first(네 월드 20) | 324.4 → 353.3 | 306 → 301 | 0 |
| ③ 월드맵 → 허브 cross(네 월드 20) | 376.5 → 379.6 | 310 → 303 | 0 |
| ② 퍼즐 → 허브 return(네 월드 40) | 370.9 ~ 377.1 → 369.7 ~ 379.2(월드별) | 353 ~ 360.5 → 302 ~ 305 | 0 |

- 교차 진입 뒤 RSS 증가 = +3 MiB 안쪽(앞 월드 허브를 놓고 새 허브를 올림) · resource_count는 진입마다 301 ~ 305로 돌아온다(퍼즐 자원 놓음). 실행 전체 RSS 최대(런처 `rss.csv`)
  창 368 ~ 383 MiB(실행 중앙값 — 최대 386) · headless 286 ~ 299 MiB — 설계 상한 600 MiB 안(경고 없음).
- **창 값이 headless보다 약 260 ~ 370 ms 긴 까닭**: P4와 같다 — 덮개가 다 덮인 직후 **프레임 하나**(월드 첫 진입 445 ms 안팎 · 스테이지 진입 280 ~ 400 ms, `slow_frames[].at_ms`
  650 ~ 850 ms)가 렌더 쪽 첫 그리기 몫(추정 — 나누어 재지 않음). 창 205/205 전환에서 모두 **덮개 안**(`slow_frames_uncovered` 0 — §5.8 "가림 구간 밖 `frame_ms > 100` 0회"는 M4 참고로 맞음).
  교차 진입 ③은 첫 진입 ①보다 50 ~ 90 ms 짧다(같은 프로세스에서 공용 자원 · 셰이더가 이미 올라 있음 — 추정).

## 2. PT-02 스테이지 진입·나감 — 월드마다 가장 큰 보드 1 + 가장 작은 보드 1 (+ 같은 미션 다음 스테이지) (실측 M4, 창)

고르는 규칙(`bench_p5.pick_stages`): 보드 칸 수(`board.size` 가로 × 세로) 가장 큰 것 · 가장 작은 것, 같으면 엔티티 수 → 앞 순서. 기준 해답(스테이지 JSON `reference.blocks`)을
실제 퍼즐 화면 · 절차 보코 리그로 3배속 실행 → RESULT(모두 ★3 — `reference_runs` 기록). 예산 `stage_enter_ms` ≤ 1500 · `stage_exit_ms` ≤ 2000(§5.8).

| 월드 | 큰 보드(칸 · 안개) | `stage_enter_ms` first | 나감 return | 작은 보드(칸 · 안개) | `stage_enter_ms` hub | 다음(T10) | 전환 중 최대 프레임 ms(최대) | 덮개 밖 | 판정 |
|---|---|---|---|---|---|---|---|---|---|
| W1 | s11(42 · -) | 1002.4 (969.6–1012.3) | 1073.8 | s01(9 · -) | 993.5 (939.2–1030.5) | s02 1020.0 · 나감 1008.3 | 407.2 | 0 | 판정 불가(M4 참고) |
| W2 | s10(42 · -) | 1066.4 (1040.3–1093.2) | 1078.2 | s09(15 · -) | 1066.1 (1036.3–1109.0) | — (미션 끝) · 나감 1091.6 | 407.3 | 0 | 〃 |
| W3 | s05(49 · **안개**) | 1056.4 (1027.0–1071.3) | 1090.7 | s07(27 · **안개**) | 996.7 (967.9–1025.1) | s08 1028.1 · 나감 1017.7 | 400.4 | 0 | 〃 |
| W4 | s05(63 · -) | 996.3 (979.9–1021.9) | 1024.9 | s01(24 · -) | 1093.6 (1069.0–1128.1) | s02 1015.5 · 나감 1105.4 | 402.7 | 0 | 〃 |
| sky_garden(리허설) | s02(15 · -) | 1001.5 (983.4–1018.5) | 1010.5 | s01(15 · -) | 1035.4 (989.7–1056.0) | s02 981.1 · 나감 958.5 | 319.4 | 0 | 〃(견본) |

- 모두 n = 5(실패 0). headless는 모두 790.5 ~ 796.0 ms(덮개 명목 800 ms) · 최대 프레임 ≤ 33.1 ms. **보드 크기와 진입 시간 사이에 뚜렷한 관계가 없다**(W4 63칸 996 ms <
  W4 24칸 1094 ms) — 창 값은 덮개 직후 첫 그리기 프레임 하나가 정한다(1절). PT-02 정확 기준(허브로 돌아온 `node_count` = 첫 진입 값 · `orphan_nodes` 0 · stage 범위 비움)은
  `p5_reduced.json` `transitions[].after`에 있다 — 돌아온 `node_count` = 같은 실행 첫 진입 값 **100/100** · `orphan_nodes` 0 / 410 · `stage_scope_after` 0 — return 100/100.
- 남은 PT-02 몫(브리프 "일부"): 메모리 누수 장기 반복(LK-T*) · 스테이지 50개 연속은 이 기록 밖.

## 3. 안개 셰이더 첫 컴파일 끊김 (BRIEF D-098 · P5-P N-P06 — 1번 BENCH-05 결과에서 따로)

W3 mystery_forest만 안개(`presentation.fog_radius` > 0) 스테이지가 있다. 큰 보드 s05 = **프로세스 첫 안개**(그 실행에서 안개 셰이더를 처음 씀), 작은 보드 s07 = 두 번째.
Compatibility(OpenGL) 렌더러라 `user://shader_cache` 파일은 실행 시작 때 0개(`shader_cache_files_at_start` — 66/66) — 매 실행이 냉 셰이더다.

| 창 | 스테이지 | 진입 | 프로세스 첫 안개 | 실행 | 전환 ms 중앙값 (최소–최대) | 최대 프레임 ms 중앙값 (최소–최대) | > 100 ms 프레임 합 | 그중 덮개 밖 |
|---|---|---|---|---|---|---|---|---|
| 창 | W3 s05 | first | 예 | 5 | 1056.4 (1027.0–1071.3) | **354.3** (350.7–395.3) | 5(실행마다 1) | **0** |
| 창 | W3 s07 | hub | 아니오 | 5 | 996.7 (967.9–1025.1) | 305.4 (278.3–308.9) | 5 | **0** |
| headless | W3 s05 | first | 예 | 5 | 794.7 (794.1–795.0) | 29.0 (28.7–30.3) | 0 | 0 |
| headless | W3 s07 | hub | 아니오 | 5 | 795.8 (794.8–796.0) | 28.1 (27.7–33.1) | 0 | 0 |

**견줄 값**(창, 안개 없는 첫 스테이지 진입 — 최대 프레임 중앙값): W1 s11 304.1 · W2 s10 361.2 · W4 s05 298.7 · sky_garden s02 284.8 ms · 같은 W3의 안개 없는 s08(next) 319.3 ms.

- 읽는 법(추정 — 셰이더 컴파일을 나누어 재지 않음): 안개 첫 진입의 끊김 프레임은 안개 없는 첫 진입보다 **약 +50 ms**(W1·W4 대비) 크지만 W2 s10(361 ms)과 같은 범위다 —
  M4에서 안개 셰이더 첫 컴파일이 **따로 튀는 끊김은 보이지 않는다**. 두 번째 안개(s07)는 305 ms로 보통 진입과 같다. **덮개 밖 100 ms 넘는 프레임 0**(10/10) — D-098의 걱정
  ("안개 첫 컴파일이 덮개 밖에서 보인다")은 M4 참고로 나타나지 않았다. RD-LOW(Windows · 약한 GPU)에서는 셰이더 컴파일이 몇 배일 수 있어 기준 기기 측정에서 이 표를 다시 본다.

## 4. 월드맵 섬 8개 (BENCH-03 — PT-04 일부 · SC-MAP, 창 3회씩)

모듈 묶음 `map` = 실제 4(★3으로 끝냄) + 견본 4(`perf_map_a~d`, map.order 6~9, 열림 — `map_anchor` 없음 → **자동 배치**). 메인 메뉴 → T5 월드맵(`map_enter_ms`) → 30프레임 →
측정 창 3 s + 30 s 동안 2 s마다 지도 순서 다음 섬 `select_world`(이름표 누름과 같은 공개 길 — 다른 쪽 섬이면 쪽을 넘긴다). 썸네일 = 벤치가 카드 8장의 `thumbnail_ref`를 측정 창
앞에 load해 쥠(제품 월드맵은 썸네일을 그리지 않는다 — N-5M-03).

| 창(요청 → 실제) | 실행 | 섬 | 배치 · 쪽 크기 · 쪽 수 | 쪽 넘김 | `map_enter_ms` | fps_avg | frame p50 / p95 / p99 ms | 50 ms 끊김 | draw call | primitives | 비디오 / 텍스처 MiB | RSS 최대 MiB | 판정 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1280x720 | 3 | 8/8 | **Compact** · 4 · 2 | 5 · 5 · 4 | 651.5 (631.0–665.8) | 36.2 (36.2–42.1) | 27.8 / 31.2 / 31.3 | 0 | 55 | 5,112 | 28.1 / 19.6 | 333.2 | 판정 불가(측정 조건 위반 — 반복 수 미달 3/5 · 편차 초과 16.1 %) |
| 1920x1080 | 3 | 8/8 | **Regular** · 6 · 2 | 3 · 3 · 4 | 658.4 (655.1–669.1) | 34.9 (34.7–41.7) | 27.8 / 31.3 / 34.2 | 0 | 80 | 9,818 | 41.9 / 33.4 | 333.0 | 판정 불가(같음 — 편차 19.9 %) |

- 섬 8개 모두 `Island_<id>` 노드로 그려짐(8/8 — 실패 조건), 썸네일 8/8 로드. 쪽 크기 = 0.2.0 규칙(논리 크기 < 1760×900 → Compact 4개/쪽, 아니면 Regular 6개/쪽 — 결과 `compact`).
- **SC-MAP 예산 대조(§5.1 — 경고)**: draw call 55 / 80 ≤ 120(low) · primitives 5.1 k / 9.8 k ≤ 100 k · 텍스처 19.6 / 33.4 MiB ≤ 96 MiB(썸네일 포함) · 비디오 28.1 / 41.9 MiB ≤ 160 MiB ·
  RSS 333 MiB ≤ 600 — **넘은 것 없음**(M4 참고). node_count는 결과 `objects_med` 180 / 246(오브젝트 수 — node 수 아님, 예산 ≤ 800과 직접 비교 불가 — 기록만).
- **FPS 칸**: M4 실사용(vsync 켬 · 144 Hz 화면 · max_fps 60)은 frame p50 27.8 ms에 붙는다 — 장면 비용이 아니라 상한 흔들림(P2 · P4 기록 §3.2 실측 주의와 같음). cpu_process 7.3 ~ 7.6 ms ·
  cpu_render 3.0 ~ 3.4 ms(중앙값) · GPU 타이머 미지원(Compatibility — F4-E1과 같음) · `gpu_util_pct` 10 ~ 11 %(system, 도구 "측정"). FPS 편차 초과는 두 번째 반복(r2)만 두 창 모두 42 FPS로 높았던 탓
  (r1 · r3 = 34.7 ~ 36.2) — 원인 미상, 재측정 안 함(브리프가 정한 3회).

## 5. 부팅 · `module_discover_ms` (BENCH-08 — §10.1 P5 행 예산 ≤ 300 ms · 리허설 모듈 추가 전후)

`bench_boot.gd`: 프로세스 맨 처음 **제품 조립 `CompositionRoot.build(cfg)` 그대로**(ResModuleSource 루트마다 · ModuleValidator · 옵션 · 보고서 싱크 — Core 변경 없음)로 만든 새 ModuleService에
App.boot와 같은 순서로 `load_core_catalogs()` 뒤 **`discover_all()` 한 번**을 `Time.get_ticks_usec`로 잼(냉) → 놓고 → 셸 부팅(main.tscn + App.boot, "끝낸" 저장 — 메인 메뉴 입력
가능까지 `boot_ms`) → 같은 조립으로 한 번 더(온 — 참고). 제품은 아직 `module.discover_ms`를 내지 않는다(메모 Phase 6 Core 후보).

| 묶음(모듈 수) | 실행 | `discover_all` 냉 ms | 온 ms | 셸 `boot_ms` | 엔진 시작 → 메뉴 ms | 등록 | 예산 | 판정 |
|---|---|---|---|---|---|---|---|---|
| real(4 — 네 월드) | 5 | **59.5** (57.7–63.5) | 58.1 (57.5–61.3) | 487.9 (482.4–504.0) | 1463.0 (1446–1530) | 4/4 | `module_discover_ms` ≤ 300 | 판정 불가(M4 참고 — 예산의 20 %) |
| rehearsal(5 — + sky_garden) | 5 | **63.8** (60.6–72.3) | 60.9 (60.5–65.1) | 482.0 (464.7–552.5) | 1465.0 (1451–1502) | 5/5 | 〃 | 판정 불가(M4 참고) |

- **리허설 모듈 추가 전후**: discover 냉 +4.3 ms(+7 %, 모듈 하나) · 셸 `boot_ms` −5.9 ms · 엔진 시작 → 메뉴 +2 ms — 부팅 전체에서는 **잡음 범위 안**(범위가 서로 겹침).
  같은 비교를 BENCH-05 실행의 냉 `boot_ms`(같은 셸 부팅)로 다시 보면 창 508.5(4) vs 521.1(5) · headless 458.6 vs 457.7 ms.
- 창 1920×1080(측정 창 = 메인 메뉴 6 s). discover는 화면과 무관한 CPU 일이라 headless 행은 두지 않았다(계획 — 4개·5개 각 5회).

## 6. Windows 벤치 zip (`tools/development/build_windows_bench.sh --step all` — 깨끗한 커밋)

| 항목 | 값 |
|---|---|
| 파일 | `build/windows_bench/BoKo_bench_windows_9b62ee1.zip`(git 제외 — 커밋하지 않음 · 저장소 루트 `build/bench_zips/`에도 사본) |
| 크기 · SHA-256 | **44,078,930 B** · **`e73c315abf079c544d07ad7c8629c7ca40457201f8e1c928ef258c651cebd14e`** · `unzip -t` 이상 없음(8파일) |
| 안 `build_info.json` | 커밋 `9b62ee1` · **`git_dirty: false`** · `git_untracked` 없음 · 프리셋 `bench_windows` · 템플릿 tpz SHA-512 공식 대조 일치 · `BoKo_bench.exe` `d34d36f3…`(공식 템플릿 그대로 — 이전 zip과 같은 바이트) · `BoKo_bench.pck` 7,047,420 B **`73d1edc0…fb92a` = 이 기록이 잰 macOS 벤치 빌드 PCK와 같은 해시** |
| 새 것 | `run_bench.ps1 -Plan p5`(38번 — 네 월드 + 리허설 BENCH-05 × 5 · BENCH-08 4/5모듈 × 5 · BENCH-03 × 3, 약 40분) · `run_bench_p5.cmd`(두 번 클릭) · `읽어주세요.txt` 4번(개발자가 부탁할 때만) · 기본 `-Plan all`(73번)은 그대로 |
| 확인하지 못한 것 | **PowerShell이 없는 Mac — 첫 Windows 실행이 첫 시험**(`-Plan p5` · `run_bench_p5.cmd`는 사람이 문법만 봄). 같은 논리의 `run_matrix.sh --plan p5`로 같은 PCK를 이 Mac에서 66번 돌렸다 |

## 7. 원문 §10 목표 대비 (REQ-PROC-174 형식 — 이 기록이 잰 행만)

| 원문 항목 | 목표 | 판정 지표 | 측정값(중앙값, 최소–최대, n) | 판정 | 근거 |
|---|---|---|---|---|---|
| 월드 전환 | 재사용·정리 | `world_enter_ms` + 정확 검사 3종 | first 917.3 ~ 961.3 · cross 858.8 ~ 873.6 ms(창, 월드별 n = 5 — 실측 M4, 기준 기기 아님) · 앞 월드 캐시 잔존 0/60 · Core 재로드 0/410 · 진입 실패 0/410 | 판정 불가(기준 기기 아님) | 1절, `data/…/pt01_real_windowed/` |
| 초기 로딩 | 최소화 | `module_discover_ms` · 셸 `boot_ms` · 엔진 시작 → 메뉴 | discover 냉 59.5 (57.7–63.5, 5) ms · boot_ms 487.9 · 엔진 → 메뉴 1463 ms(4모듈, 창 — 실측 M4) | 판정 불가(M4 — 목표 확정 전 "기록") | 5절 |
| 일반 PC · 저사양 PC(FPS) | 60 / 30 FPS | fps_avg — BENCH-03 | BENCH-03 34.9 ~ 36.2(M4 vsync 상한 — 반복 수 미달 · 편차 초과) · BENCH-01 · 02 · 04 = 범위 밖(P2 · P3 기록) | 판정 불가(측정 조건 위반) | 4절 |
| 메모리 | ≤ 1 GB | rss_peak_mib | BENCH-05 창 368 ~ 383(최대 386) · BENCH-03 333 · BENCH-08 324 MiB(런처 `rss.csv` 실행별 최대의 중앙값) | 판정 불가(M4 참고) | 1·4절 |

## 8. 예산 대조 (§5 — 경고, P7 전까지)

| 예산 항목 | 예산 | 측정값(M4 참고) | 초과 |
|---|---|---|---|
| `world_enter_ms` 중앙값(§5.8) | ≤ 3000 | 최대 961.3 | 없음 |
| `stage_enter_ms` 중앙값 | ≤ 1500 | 최대 1093.6(W4 s01) | 없음 |
| `stage_exit_ms` 중앙값 | ≤ 2000 | 최대 1105.4(W4 s02) | 없음 |
| 덮개 밖 `frame_ms > 100` | 0회 | 0 / 410 전환 | 없음 |
| `module_discover_ms`(MODULE_SYSTEM §11.1) | ≤ 300 | 59.5(4) · 63.8(5) | 없음 |
| SC-MAP draw call low · primitives · 텍스처 · 비디오 · RSS | ≤ 120 · ≤ 100 k · ≤ 96 · ≤ 160 · ≤ 600 MiB | 55 ~ 80 · 5.1 ~ 9.8 k · 19.6 ~ 33.4 · 28.1 ~ 41.9 · 333 | 없음 |
| SC-HUB draw call low(BENCH-05 측정 창 = 교차 진입 뒤 허브) | ≤ 150 | 69 ~ 99(월드별 중앙값) | 없음 |
| RSS 설계 상한 | ≤ 600 MiB | 최대 386 | 없음 |

**예산을 넘은 것: 없음**(M4 참고 — 기준 기기 아님).

## 9. 측정 품질 점검 (자동 — summarize_bench `tables.md` 같은 절 · BENCH-03만 · 데이터 `bench03_tables.md`)

- 계약 반복 수: 실사용 설정당 5 · 이 세션의 계획(plan.json): `{"real_use": 5, "map": 3}`
- 반복 수 미달: 2개 설정 — BENCH-03 월드맵(실제 — 섬 8개) real_use 1280 low 배율 0.75 n=3/5 · BENCH-03 월드맵(실제 — 섬 8개) real_use 1920 low 배율 0.75 n=3/5
- 편차 초과(fps_avg > 15 % · rss_peak_mib > 10 %): 2개 설정 — 1280 low fps_avg 16.1 % · 1920 low fps_avg 19.9 %
- 편차 판단 불가(n < 2): 없음
- MC-1: 실행 6개 중 통과 6 · 실패 0 · SKIPPED 0 · 셈 방법 executable_name
- MC-2(cpu_load_pct_10s_before ≤ 15 %): 실행 6개 중 통과 6 · **부하 통제 실패 0** · 값 최소 1.00 · 중앙값 2.00 · 최대 3.00
- GPU 사용률 대체 지표(gpu_util_pct): **측정** — 유효 설정 2/2(system)
- CPU 정규화: proc_cpu_pct_norm = proc_cpu_pct ÷ 측정 기기 논리 코어 10(결과 device.threads)
- 빌드(MC-6): 9b62ee1 dirty=false source=build_info.json pck=73d1edc05c6a
- 판정 무효 설정: 2개 — 위 두 BENCH-03 설정(반복 수 미달 · 편차 초과)
- 결과: {"COMPLETED": 6} · stdout·stderr ERROR 줄 합: 0
- BENCH-05 · BENCH-08(이 도구가 세지 않는 실행 — `transition_*` · `boot_*`)의 조건은 `p5_tables.md` "조건" 절: BENCH-05 50/50 · BENCH-08 10/10 MC-1·MC-2 맞음.

## 10. 못 한 것 · 다음

- **기준 기기(RD-LOW) 측정 없음** — zip(6절)으로 넘긴다. 첫 진입 끊김 프레임(창 445 ms 안팎 — 1절)과 안개 첫 진입(3절)이 RD-LOW의 가장 큰 위험 칸이다.
- BENCH-03은 브리프대로 창 3회(PT-04 계약 5회 아님 — 반복 수 미달로 표시) · 품질 low만 · 여유 측정(vsync 끔) 없음.
- `module_discover_ms`는 벤치 쪽 재현 값이다 — 제품 부팅 안의 `discover_all` 시간 자체는 제품이 내지 않는다(Phase 6 Core 후보 — 메모).
- PT-01 정확 검사의 대상 경로는 전환마다 1개(허브 씬)뿐이다 — 월드 범위에 더 많은 자원을 두는 제품 변경이 생기면 검사가 두꺼워진다(지금 값은 "0/1 × 60").
