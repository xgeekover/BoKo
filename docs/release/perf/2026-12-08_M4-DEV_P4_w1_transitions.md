# 성능 측정 기록 — M4-DEV · P4 W1 축약 전환(BENCH-05) · PT-01 첫 판정 · U-MS-18 · 2026-12-08

> `MEASUREMENT_FORM.md` 형식 **축약**(P4-I2 할 일 6 — PERFORMANCE_PLAN §10.1 P4 행 "W1로 BENCH-05 축약(월드 1개) — `world_enter_ms`·`stage_enter_ms` 첫 값,
> 예산 대조(경고)"). 문서 이름 없는 `§`는 PERFORMANCE_PLAN의 절이다. **M4-DEV = 참고값 — 판정 불가(기준 기기 Windows RD-LOW 아님)**(§10.2·§3.3):
> 아래 모든 판정 칸은 "판정 불가"이고, `judge_perf.py`의 판정도 REFERENCE_ONLY다. **P4 게이트에 성능 항목은 없다**(§10.1 — 기록).
> 원문 §10 목표 대비 표 중 월드 전환 행만 이 기록의 범위다(FPS·메모리·초기 로딩 행 = "범위 밖 — P2·P3 기록", 측정한 것처럼 쓰지 않는다).
> **측정 조건 위반을 숨기지 않는다**: 같은 Mac에서 다른 작업자가 Godot을 돌리고 있어(MC-1 실패 10/10 · MC-2 부하 통제 실패 10/10) 런처
> `run_bench.sh`는 실행을 시작하지 않는다(§3.1 SKIPPED) — 그래서 벤치 빌드를 **직접** 띄우고 런처와 같은 셈으로 조건을 실행마다 기록만 했다(아래 "조건").
> 이 값은 "측정 조건 위반 — 참고"이고, 같은 명령을 조용한 기계에서 런처로 다시 돌리는 것이 다음 할 일이다(7절).

| 항목 | 값 |
|---|---|
| 실행자 · 일시 | P4-I2 하위 작업자 `perf` · 2026-12-08 14:21:35 ~ 14:30:35Z(창 5회 → headless 5회) · U-MS-18 14:31 ~ 14:33Z |
| 기기 | 개발 머신 M4-DEV(등급 `ref_dev` — **기준 기기 아님**): Apple M4(10스레드 — 결과 `device.threads`) · RAM 16384 MiB · GPU Apple M4 · 엔진 API 줄 `OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4` · macOS 27.2.0 · 화면 2560x1440@144(창 1920×1080) |
| 빌드 | **macOS 로컬 벤치 빌드**(`tools/development/build_windows_bench.sh --step macos-local` — 공식 4.7.2 macOS **릴리스** 템플릿 + `--export-pack bench_macos` + `override.cfg`) · 결과 `build.source = build_info.json` · 커밋 **`e987625`** · **`git_dirty: true`**(커밋 전 작업 트리 — 이 단계의 새 벤치 장면 `bench_transition.*`와 다른 작업자가 고치는 중인 파일이 들어감 — MC-6: 판정 칸 = 판정 불가) · PCK SHA-256 `c6432ec456a87f73c5a409aeab9ebada3f436b89a09b60482e7ca4a928f1dc26`(= 같은 날 만든 Windows zip의 PCK — 6절) · Godot 4.7.2.stable.official.ed1daf0bf · 프리셋 `bench_macos` · 템플릿 tpz SHA-256 `f298490b…248011`(공식 SHA-512 대조 일치) |
| 조건 | `data/2026-12-08_M4-DEV_P4_w1_transitions/conditions.txt`(실행마다 직전 — `run_bench.sh`와 같은 셈): **MC-1 다른 Godot·BoKo 실행 파일 2 ~ 4개 — 실패 10/10**(같은 기계의 다른 작업자 — 끌 수 없음) · **MC-2 10 s 시스템 CPU 23 ~ 61 % — 부하 통제 실패 10/10**(기준 ≤ 15 %) · 1분 load 3.7 ~ 8.7 · 화면 잠김 Yes(창은 그렸다 — 창 실행 `frames_drawn` = 측정 프레임 5/5) · 전원 AC |
| 명령 | 실행마다(`r` = 1~5, 격리 HOME): `build/macos_bench_local/BoKo_bench --windowed --resolution 1920x1080 -- --bench=BENCH-05 --rep=<r> --quality=low --measurement=real_use --bench-out=<폴더> --run-id=<id> --device-id=M4-DEV --device-class=ref_dev`(창) · 같은 인수에 `--headless`(창 대신 — 렌더 없음). 실행 사이 5 s. 판정 `python3 -I tools/performance/judge_perf.py pt01 <세션> --out <폴더>`. **조용한 기계에서의 정식 명령**(MC-1·MC-2를 런처가 기다림) = `build/macos_bench_local/run_matrix.sh --plan p4 --exe build/macos_bench_local/BoKo_bench --device-id M4-DEV --device-class ref_dev` |
| 원자료 | `docs/release/perf/data/2026-12-08_M4-DEV_P4_w1_transitions/` — `runs_reduced_windowed.json`·`runs_reduced_headless.json`(실행마다 `transitions[]`·`content_stats`·표식·측정 창 요약·원본 결과 SHA-256 — 프레임 원자료(headless 18만~31만 프레임)는 `build/`(git 제외)) · `pt01_windowed/`·`pt01_headless/`(`judge_perf.py` 출력 pt01.json·pt01.md) · `conditions.txt` · `build_info_macos_bench.json` · `build_info_windows_bench.json` · `u_ms_18/`(5절) |
| 장면 내용 | `settings.content = scene:res://tests/performance/bench/bench_transition.tscn` — 제품 셸(main.tscn + App.boot, 셸 프로필 release, 서비스 프로필 bench, 저장 `user://bench/transition/` 실행마다 비움) + **실제 W1 모듈**(`res://modules` adventure_island) · 품질 low · 전환 연출 길이 = 제품 1.0 · 대본 = 메인 메뉴 → 월드맵(idle 30프레임) → ① 허브(`world_enter_ms` 첫) → 1 s → ② 퍼즐 s01(`stage_enter_ms` 첫) → 기준 해답 3배속 → 보상(RESULT 5/5) → ③ 허브(`stage_exit_ms` — PT-01 ② 돌아온 재진입) → 실행기 측정 창 = 허브 체류 3 s + 30 s. 벤치 준비로 W1 첫 진입 기록·s01 안내 본 기록을 공개 서비스로 남긴다(오프닝 컷신·안내 카드는 이야기·안내 시간이지 로딩이 아니다 — 머리 주석 ①) |
| 기준 기기 측정 여부 | **없음 — M4만**(기준 저사양 Windows PC 측정은 사람 몫 — 새 zip 6절, `WINDOWS_BENCH_HOWTO.md` `-Plan p4`) |
| 실행 결과 | 창 COMPLETED 5/5 · headless COMPLETED 5/5 · 전환 30/30 ok · 표준 출력 `SCRIPT ERROR`·`ERROR:` 줄 0 |
| 측정 조건 위반 | MC-1 실패 10/10 · MC-2 부하 통제 실패 10/10(위 조건) · 빌드 dirty(MC-6) · 런처 아닌 직접 실행 → **모든 값 = "판정 불가(측정 조건 위반 — MC-1·MC-2·MC-6, 기준 기기 아님)"** |

## 1. 전환 첫 값 (실측 M4, 기준 기기 아님 — 측정 조건 위반, 참고)

**창 모드**(벤치 빌드, 1920×1080, 실사용 = vsync 켬 + max_fps 60, low) — 중앙값(최소–최대, n). 시작 = GameManager 요청 호출 직전, 끝 = 도착 조건이 처음 참인 프레임의
**다음 프레임**(§1.2 — `hub_interactive` = 전환 끝 ∧ Flow HUB ∧ PlayerController 입력 켜짐, `puzzle_interactive` = 전환 끝 ∧ Flow PUZZLE ∧ 맨 위 화면 = 퍼즐 화면).

| 지표 | 진입 | ms | 예산(§5.8, RD-LOW 추정) | 덮개 연출 명목(덮기+걷기) | 전환 중 최대 프레임 ms | 100 ms 넘는 프레임(덮개 밖) | 판정 |
|---|---|---|---|---|---|---|---|
| `world_enter_ms` | first(세션 첫) | **988.0** (969.3–1054.5, 5) | ≤ 3000 | 600(구름 와이프) | 494.4 (491.4–519.6) | 5 — 실행마다 1개(**0**) | 판정 불가(M4 참고) |
| `stage_enter_ms` | first | **1027.4** (987.4–1239.3, 5) | ≤ 1500 | 800(타일 뒤집기) | 331.6 (313.7–542.3) | 5(**0**) | 판정 불가(M4 참고) |
| `stage_exit_ms` | return(퍼즐 → 허브) | **1115.8** (1060.8–1160.0, 5) | ≤ 2000 | 800 | 425.6 (403.4–459.6) | 5(**0**) | 판정 불가(M4 참고) |

**headless**(같은 벤치 빌드 `--headless` — 렌더 없음, 그 밖 같음. macOS headless는 `max_fps`가 걸리지 않아 프레임이 무제한으로 돈다 — 실측):

| 지표 | 진입 | ms | 전환 중 최대 프레임 ms | 100 ms 넘는 프레임 |
|---|---|---|---|---|
| `world_enter_ms` | first | 594.7 (592.8–594.8, 5) | 27.2 (26.1–27.7) | 0 |
| `stage_enter_ms` | first | 794.6 (794.1–794.8, 5) | 34.7 (32.5–35.1) | 0 |
| `stage_exit_ms` | return | 794.1 (793.9–794.6, 5) | 26.4 (24.8–28.8) | 0 |

- **읽는 법**: headless 값 = 덮개 연출 명목 시간(600·800 ms)과 같다 — 자원 읽기·허브 조립(CPU 몫)이 덮개가 다 덮인 동안의 프레임들에 들어가 더 길어지지
  않는다(최대 프레임 ≤ 35 ms). 창 값은 그보다 **약 230 ~ 390 ms 길고**(중앙값끼리 ① +393 · ② +233 · ③ +322), 차이는 실행마다 **덮개가 다 덮인 직후 프레임 하나**(요청 뒤 약 700 ~ 960 ms에 끝나는
  320 ~ 540 ms 프레임 — `slow_frames[].at_ms`)다. 같은 대본에서 headless에는 없으므로 **렌더 쪽 첫 그리기**(새 허브·퍼즐의 메시·텍스처 GPU 올리기 또는
  셰이더 준비 — 추정, 나누어 재지 않음) 몫으로 본다. 두 번째 허브 진입(③)에서도 ≈ 425 ms라 셰이더 첫 컴파일만은 아니다(추정).
- **PHASE4_PLAN 위험 "성능"(U-AR-26 첫 진입 끊김 약 240 ms)**: M4 창에서 **약 490 ms**(첫 진입) · 425 ms(돌아온 재진입) — 예상보다 크다. 다만 **모두 덮개가 다 덮은 동안**
  이다(`slow_frames_uncovered` = 0, 30/30 전환 — §5.8 "페이드 가림 구간 밖에서 `frame_ms > 100` 0회"는 M4 참고로 맞음). RD-LOW에서는 이 한 프레임이 몇 배가 될 수
  있어 `world_enter_ms` ≤ 3 s 예산의 가장 큰 위험이다 — 기준 기기 측정(6절 zip)에서 이 칸을 먼저 본다. 기준 기기에서 넘으면 "앞당긴다"(PHASE4_PLAN — 허브 조립을
  여러 프레임에 나누기·덮개 아래 미리 그리기 등은 제품 결정, 이 기록은 숫자만).
- 한 바퀴(부팅 → ③ 끝) 창 6,996 ms (6,905.8–7,012.5) · headless 4,739.6 ms · 셸 부팅(`boot_ms` — 셸 조립·App.boot·첫 메인 메뉴까지) 창 568.9 ms · headless 462.0 ms.

## 2. PT-01 첫 판정 (`judge_perf.py pt01` — 게이트 아님)

`python3 -I tools/performance/judge_perf.py pt01 <세션> --out <폴더>` — 예산 = `tests/performance/budgets.json` `transitions_ms`(이 단계에서 더함 — §5.8 그대로,
P4-D CR-D2). 판정 줄(창 · headless 같음):

```
TRANSITION_BUDGETS: ok rows=3 over=0 device=ref_dev
PT01_RESULT: REFERENCE_ONLY exact=ok budget=ok reps=ok device=ref_dev transitions=10
```

| PT-01 항목(§8) | M4 참고 값 | 판정 |
|---|---|---|
| (정확) 이전 월드 전용 경로 `has_cached` = false 전부 | 검사 대상 **0개**(`stale_checked` 0 — 월드가 하나라 앞 월드가 없다: 첫 진입은 월드맵에서, 재진입은 같은 월드) — **공허하게 참**. 교차 진입(②)이 생기는 P5에 처음으로 뜻이 있다 | 판정 불가(대상 없음) |
| (정확) Core 범위 재로드 0 | 0 / 30 전환(전환마다 core 범위 경로 2 ~ 4개의 디스크 로드 횟수 증가 합 — ResourceManager 계측) | 판정 불가(M4 참고) |
| (정확) 진입 실패 0 | 0(ok 30/30 · 결과 COMPLETED 10/10) | 판정 불가(M4 참고) |
| (예산) `world_enter_ms` 중앙값 ≤ 3 s | first 988.0 · return(`stage_exit_ms`) 1,115.8 — 창 | 판정 불가(M4 참고) |
| 반복 각 5회(새 프로세스) | first 5 · return 5 · cross **0(미측정 — 월드 1개)** | — |
| 월드별 메모리 표(PERF-018) | 아래 | 기록 |

**진입 전후 검사점**(창, 중앙값 — `before` = 요청 직전, `after` = 도착 다음 프레임 뒤. `static_mib`은 **릴리스 템플릿에서 늘 0** — 엔진이 정적 메모리를 세지 않는다,
그래서 RSS를 본다):

| 전환 | RSS MiB 전 → 후 | resource_count 전 → 후 | node_count 전 → 후 | orphan_nodes 후 |
|---|---|---|---|---|
| ① 월드맵 → 허브(first) | 310.6 → 273.1 | 298 → 294 | 73 → 520 | 0 |
| ② 허브 → 퍼즐 | 272.9 → 269.5 | 294 → 339 | 520 → 329 | 0 |
| ③ 퍼즐 → 허브(return) | 270.2 → 278.4 | 340 → 296 | 341 → **520** | 0 |

- PT-02 정확 기준(참고 — PT-02는 P4 판정 대상 아님): "허브로 돌아온 검사점의 `node_count` = 같은 허브 첫 진입 검사점 값" → 520 = 520(5/5 실행), `orphan_nodes` 0.
  stage 범위는 돌아온 뒤 비었다(`stage_scope_after` 0 — 5/5). resource_count는 첫 진입 뒤 294 · 돌아온 뒤 296(+2 — 기준 없음, 기록만).
- **전환 예산 대조(§5.8 · §10.1 "예산 대조(경고)")**: 세 지표 모두 예산 안(over 0) — M4 참고. 원자료 `pt01_windowed/pt01.md`·`pt01_headless/pt01.md`.

## 3. CPU/GPU 사용량 (§1.3 · PT-06 — 허브 체류 측정 창, 창 모드 5회)

| 장면 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (vm_sim / player / editor / hook) | cpu_render_ms | gpu_render_ms | proc_cpu_pct (norm) | gpu_util_pct | 병목 판단 |
|---|---|---|---|---|---|---|---|---|
| BENCH-05 W1 허브 체류(③ 뒤 30 s, 보코 가만히) | 중앙값 4.1 (3.7–6.0) / 최대 19.3 | 0.6 (0.5–1.0) | 0.0 / 0.0 / — / 0.0(보코를 움직이지 않는 창 — 스크립트 구간 0) | 0.8 (0.7–0.9) / p95 2.1 | **미지원**(GPU 타이머 0 — F4-E1과 같은 M4 Compatibility, 5/5) | **미측정**(직접 실행 — 런처 바깥 표본 없음) | **미측정**(같음) | 판단 불가(M4 vsync 상한 — fps_avg 40.4, frame p50 24.7 ms · p95 28.5 · low1 26.4 FPS — §3.2 실측 주의: M4 실사용은 vsync 상한이 장면 비용이 아니다) |

- 허브 체류 창 그 밖: draw call 중앙값 66 · 비디오 메모리 42.9 MiB · `frames_drawn` = 측정 프레임(5/5). headless 창은 렌더 0이라 표에 넣지 않는다(원자료에 있음).
- BENCH-01~04 행은 이 기록의 범위 밖(P2·P3 기록 — `P2_M4_2026-12-05.md`·`2026-12-07_M4-DEV_P3_puzzle_view_ab.md`).

## 4. 원문 §10 목표 대비 (REQ-PROC-174 형식 — 이 기록의 범위 행만)

| 원문 항목 | 목표 | 판정 지표 | 측정값(중앙값, 최소–최대, n) | 판정 | 근거 |
|---|---|---|---|---|---|
| 월드 전환 | 재사용·정리 | `world_enter_ms` + 정확 검사 3종 | 988.0 (969.3–1054.5, 5) ms(실측 M4, 기준 기기 아님 — 창) · Core 재로드 0 · 진입 실패 0 · 이전 월드 캐시 검사 대상 0(월드 1개) | 판정 불가(기준 기기 아님 · 측정 조건 위반 · 교차 진입 미측정) | 1·2절, `data/…/pt01_windowed/` |
| 일반 PC · 저사양 PC · 메모리 · 초기 로딩 | — | — | 범위 밖(P2·P3 기록) | — | — |

## 5. U-MS-18 실측 — 내보낸 릴리스 빌드에서 `ResourceUID`가 모듈 파일 uid를 아는가 (MODULE_SYSTEM §14.1 · §3.6.2 ① · MT-191)

명령: `tools/development/check_export_uids.sh --out build/uid_check`(새 — 머리 주석). 원본 트리에서 uid 목록(`.uid` 옆 파일 · `.import` [remap] uid · 씬 머리 uid ·
`[ext_resource uid path]`)을 모으고, 내보낸 PCK를 **공식 macOS 릴리스 템플릿 실행 파일**로 띄워(격리 HOME, `--headless`) 그 안에서 점검 스크립트
`tools/development/check_export_uids.gd`(빌드 밖 파일 — 실행 파일 옆 `override.cfg`의 `[autoload]`)가 uid마다 `ResourceUID.text_to_id` → `has_id` →
`get_id_path` == 원본 경로, 씬마다 부팅 ①(`ResModuleSource.inspect_scene` B 단계 — 로드 없음), 그리고 **같은 프로세스의 진짜 릴리스 부팅**(main.tscn ·
App.boot · 셸 프로필 release)의 모듈 보고를 본다. 결과 `data/…/u_ms_18/uid_check_{real,fixture}.json`.

| 변형 | 내보내기 | uid 풀림 | 파일 보임 | 부팅 ① B 단계 | 릴리스 부팅 | 결과 줄 |
|---|---|---|---|---|---|---|
| **real** — 실제 릴리스 프리셋 `macos`(export_presets.cfg 그대로) | `--export-pack macos` | **W1 5/5**(png `.import` 4 · 훅 스크립트 `.uid` 1) | W1 22/22 | W1 `hub.tscn` 문제 0(1/1) | `started` · **adventure_island REGISTERED, 문제 0**(격리 아님) | `EXPORT_UID_CHECK RESULT: PASS resolved=5/5 files_present=22/22 scenes_clean=1/1 boot=started modules_registered=true` |
| **fixture** — 같은 트리 사본 + 사본에만 점검 프리셋 `uidcheck_macos`(= macos + MT-191 견본 `uid_ok`·`uid_disguise` 폴더) | `--export-pack uidcheck_macos` | **8/8**(W1 5 + **uid_ok 3**: 씬 머리 uid · `ext_resource` uid · png) | 40/40 | 5/5 — `uid_ok/hub.tscn`의 `ext_resource` uid가 자기 `prop.tscn`으로 풀림(문제 0) · **대조 `uid_disguise/hub.tscn` = `SECURITY_SCENE_UID_MISMATCH`(풀 수 없음) + `SECURITY_SCENE_EXTERNAL_DEPENDENCY` — 나와야 통과(판별력)** | `started` · W1 REGISTERED | `EXPORT_UID_CHECK RESULT: PASS resolved=8/8 files_present=40/40 scenes_clean=5/5 boot=started modules_registered=true` |

끝 줄 `U_MS_18 RESULT: PASS real=PASS fixture=PASS`. 확인된 사실(실측 — 공식 4.7.2 macOS 릴리스 템플릿):

- **내보낸 빌드의 uid 표는 내보낸 파일의 uid를 모두 안다**(W1 5/5 · uid_ok 3/3 — `has_id` 참, `get_id_path` = 원본 `res://` 경로). → MODULE_SYSTEM §14.1 U-MS-18의 전제
  ("엔진이 uid 표를 내보내기에 넣는다")는 **맞다** — 릴리스 builtin 부팅 §3.6.2 ①의 uid 풀기가 오탐으로 W1을 격리하지 않는다(실제 릴리스 부팅 REGISTERED 확인).
  "풀 수 없음"을 W로 낮출 필요가 없다(U-MS-18의 "틀리면" 갈래 해당 없음).
- **내보내지 않은 파일의 uid는 표에 없다**: real 빌드에서 `tests/`의 uid_ok·uid_disguise uid 5개 = `has_id` 거짓(참고 줄 `info_rows`). 그래서 fixture 빌드의 위장 견본은
  dev(MT-191 — "points to <Core 씬>")와 달리 **"cannot be resolved"**로 걸린다(대상 victim 씬을 내보내지 않음) — 같은 코드 `SECURITY_SCENE_UID_MISMATCH`로 격리 쪽이다.
- 내보내기는 텍스트 씬을 바이너리로 바꾼다(모든 `.tscn`이 `raw_file` 거짓 · `ResourceLoader.exists` 참) → 릴리스에서 ②(B*) 텍스트 검사는 읽을 글이 없다 — §3.6.2 ②
  끝 문장("내보낸 빌드에서 … 읽을 수 없으면 ⑤와 CI 보증에 기댄다")대로. W1 `hub.tscn`은 머리 uid가 없다(§10.1 1-b uid 끊기 — 의도) — 그 파일의 `get_resource_uid` = 없음.
- 한계: W1 씬에는 `ext_resource` uid가 하나도 없어 W1만으로는 "씬 의존 uid 풀기"를 실측할 수 없었다 — 그 몫은 fixture 빌드의 uid_ok가 보였다. 저장소의
  `export_presets.cfg`는 고치지 않았다(fixture 프리셋은 `build/uid_check/fixture_project/` 사본에만).

## 6. Windows 벤치 zip (`tools/development/build_windows_bench.sh --step all`)

| 항목 | 값 |
|---|---|
| 파일 | `build/windows_bench/BoKo_bench_windows_e987625.zip`(git 제외 — 커밋하지 않음) |
| 크기 · SHA-256 | **43,747,960 B** · **`1e20a19edfeab5d613caeb9951c16b09c56ba9058296c4482abc797b48702def`** · `unzip -t` 이상 없음 |
| 안 `build_info.json` | 커밋 `e987625` · **`git_dirty: true`** · `git_untracked` 10개(새 벤치 장면·U-MS-18 점검 파일·이 기록의 원자료) · 프리셋 `bench_windows` · 템플릿 tpz SHA-512 공식 대조 일치 · `BoKo_bench.exe` `d34d36f3…0562`(공식 템플릿 그대로 — 이전 zip과 같은 바이트) · `BoKo_bench.pck` 6,257,292 B `c6432ec4…dc26`(= 1절 macOS 벤치 빌드 PCK) |
| 새 것 | `run_bench.ps1 -Plan p4`(BENCH-05 × Rep — 기본 `-Plan all`의 끝 5번, 시간 제한 600 s) · `읽어주세요.txt` 약 80분 |
| 주의 | dirty 트리에서 만든 zip — **측정에 쓰려면 P4-I2 커밋 뒤 깨끗한 트리에서 같은 명령으로 다시 만든다**(MC-6). `WINDOWS_BENCH_HOWTO.md` 머리에 같은 말 |

## 7. 못 한 것 · 다음

- **런처·조건을 지킨 측정 없음**: 다른 작업자의 Godot이 도는 동안 MC-1을 맞출 수 없었다 — 조용한 때 `run_matrix.sh --plan p4`(위 명령 칸)로 다시 재면 이 기록의 숫자를 바꾼다.
- **교차 진입(PT-01 ③) 미측정** — 월드가 하나(P5에 W2 이후). 그때 이전 월드 캐시 정확 검사가 처음 뜻을 갖는다.
- **창 측정은 잠긴 화면에서**: 엔진은 그렸다고 보고했다(`frames_drawn` = 측정 프레임) — 화면이 보이는 상태와 GPU 일이 같은지는 확인하지 못했다.
- 렌더 쪽 첫 그리기 프레임(1절)의 안을 나누어 재지 않았다(메시 올리기·셰이더·텍스처 — 에디터 프로파일러 T-7 몫, P7).
- `proc_cpu_pct`·`gpu_util_pct`(바깥 표본)는 런처 없이 돌려 없다.
