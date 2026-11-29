# Phase 2 작업 메모 — P2-C 성능 계측·정적 성능 검사·측정(벤치) 빌드

> 작업자 P2-C(worktree). 범위 = `PHASE2_PLAN.md` 표 P2-C 행 + Queen 지시문. 공통 규칙 = `PHASE1_WAVE1_BRIEF.md` §2~§5.
> 이 메모는 단계마다 바로 갱신한다(사용량 한도로 끊길 수 있다).

## 진행 표

| # | 단계 | 상태 | 근거(실제 실행) |
|---|---|---|---|
| 0 | 기준선 `git log -1` = c2c48e9 · `run_ci.sh` | 완료 | `CI_VERDICT RESULT: PASS failed_checks=0`, testcase 424, T1 = `SCENE_PERF_CHECK:n/a(due P2); ASSET_CHECK:n/a(due P2)` |
| 1 | 공식 템플릿 내려받기·체크섬 대조 | 완료 | `build_windows_bench.sh --step fetch/verify/install` — 아래 "템플릿" 절 |
| 2 | `scene_perf_check.gd` + 견본 + PB-T03 | 완료 | 견본 bad 33 위반 / ok 0, 실제 프로젝트 PASS(files=161) |
| 3 | `asset_check.gd` + 견본 + PB-T02 | 완료 | 견본 bad 17 위반·경고 1 / ok 0·경고 1, 실제 프로젝트 PASS |
| 4 | PerfSource·GodotPerfSource·PerfSampler·FakePerfSource + PB-T08 | 완료 | GdUnit 단독 실행 PASS + 돌연변이 확인(아래) |
| 5 | 성능 오버레이 PB-T09 | 완료 | 〃 |
| 6 | 품질 프리셋 PB-T06 · 그림자 정책 PB-T04 | 완료 | 〃 |
| 7 | BENCH-00·01·02 씬·실행기 + 런처(Windows ps1/cmd, macOS·Linux sh) | 완료 | 에디터 창 모드 · macOS 공식 릴리스 템플릿 + 내보낸 PCK + override.cfg로 실행 확인 |
| 8 | Windows 벤치 빌드 내보내기 | 완료 | `WINDOWS_BENCH_BUILD RESULT: PASS exported` — 아래 "Windows 벤치 빌드" 절 |
| 9 | 사용자 안내·보고 양식(`docs/release/perf/`) | 완료 | `WINDOWS_BENCH_HOWTO.md`(보호자용 + 개발자 절), `MEASUREMENT_FORM.md`(§10.2 양식) |
| 10 | 전체 CI · `--phase 2` · `judge_ci.py --selftest` | 완료 | 아래 "끝 조건" 절 |

## 만든 것

| 파일 | 내용 |
|---|---|
| `tools/development/scene_perf_check.gd` | C4 도구(표식 `SCENE_PERF_CHECK RESULT:`) — §5.5 금지 목록(Environment 6·CameraAttributes 3·금지 노드·화면 읽기 셰이더·입자 충돌/끌개·입자 합 > 200) + §5.4 그림자(Omni·Spot 그림자, 저장된 Directional 그림자 = low 정책 위반) + `.gd` 리터럴 대입·금지 노드 `.new(`. 글자로만 읽는다(load 없음 — BRIEF §8 B2) |
| `tools/development/asset_check.gd` | C4 도구(표식 `ASSET_CHECK RESULT:`) — TX-1~3(크기·밉맵·VRAM 압축·무손실·SVG 배율·썸네일 512×288·`.import` 없음·풀 수 없는 그림·`process/size_limit` 반영), 프로젝트 `import_etc2_astc`, §5.2 메시 상한(glTF·GLB·OBJ·ArrayMesh — 경로 낱말 분류) |
| `tools/development/build_windows_bench.sh` | 단계 fetch → verify → install → export(→ 선택 macos-local). 템플릿 격리·체크섬·필요 파일만 꺼냄·`override.cfg`·런처 복사(CRLF)·`build_info.json`·전달용 zip |
| `presentation/app/perf/perf_source.gd` · `godot_perf_source.gd` | `PerfSource`(@abstract — `Performance`·`RenderingServer`·`Time` 읽기 경계) · 실물 `GodotPerfSource` |
| `presentation/app/perf/perf_sampler.gd` | `PerfSampler` — 워밍업/측정 창/30프레임 표본/1 s CPU 표본/프레임별 CPU·GPU 원자료/표식/중단 → `boko.perf_result` v1 사전·JSON, 실시간 `snapshot()`(오버레이) |
| `presentation/app/perf/quality_presets.gd` | `QualityPresets` — §6 표 low·medium·high 적용(뷰포트 MSAA·3D 배율, 주 방향광 1개만 그림자·모드·거리·지도 크기, Omni·Spot 그림자 0, glow high만, 소품 밀도·보이는 거리, 입자 양, 발밑 그림자 그룹), `--quality=` 인수 해석 |
| `presentation/app/debug/perf_overlay.gd` | `PerfOverlay` — 12행(FPS·프레임 ms·CPU 프로세스/물리/스크립트(VM·플레이어·편집기·훅)/렌더·GPU 렌더 또는 "GPU 타이머 미지원"·draw call·메모리·노드·VM 단계·OS 수준 안내), `create_if_allowed(profile)`(release·test = null), F3 `debug_overlay` |
| `tests/support/fake_perf_source.gd` | `FakePerfSource` 대역(값·시계 고정, 뷰포트 RID별 렌더 시간, 측정 켜기 기록) |
| `tests/performance/bench/bench_runner.{gd,tscn}` · `bench_scenes.gd` | 벤치 실행기(인수 `--bench=`·`--rep=`·`--quality=`·`--measurement=real_use|headroom`·`--warmup=`·`--window=`·`--bench-out=`·`--run-id=`·`--scene=`·`--render-scale=`·`--device-*`·`--build-*`) + BENCH-00·01·02 장면(01·02 = 대리 장면) |
| `tests/performance/launcher/run_bench.{ps1,cmd,sh}` | 기기 쪽 런처(조건·기기 기록, 1 s 바깥 표본 RSS·CPU·GPU 사용률, 외부 시간 제한, 계획 full/quick, zip) |
| `tests/fixtures/{scene_perf_check,asset_check}/**` | 검사기 자기 검증 견본(.gdignore) — bad·ok 쌍 + `expected_bad.txt` |
| `tests/unit/tools/test_scene_perf_check.gd` · `test_asset_check.gd` | PB-T03 · PB-T02 (+ ID 없는 경계 테스트 각 1) |
| `tests/unit/presentation/perf/test_perf_sampler.gd` · `test_perf_overlay.gd` · `test_quality_presets.gd` | PB-T08 · PB-T09 · PB-T06·PB-T04 (+ ID 없는 테스트 2) |
| `export_presets.cfg` | 벤치 프리셋 3개의 `[preset.N.options]` 채움(빈 섹션 → 내보내기 로그 ERROR), `bench_windows` export_path = `build/windows_bench/BoKo_bench.exe` |
| `docs/release/perf/WINDOWS_BENCH_HOWTO.md` · `MEASUREMENT_FORM.md` | 보호자용 실행 안내 초안(+ 개발자 절) · §10.2 측정 기록 양식 |

## 템플릿 (D-050 — 빌드 도구만 네트워크, 게임은 오프라인 그대로)

- 출처: godotengine 공식 GitHub 릴리스 `4.7.2-stable` — `https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz`
- 크기 1,281,349,702 바이트(약 1.2 GB). 공식 체크섬 파일 = 같은 릴리스의 `SHA512-SUMS.txt`(공식은 **SHA-512만** 낸다 — SHA-256 파일 없음).
- SHA-512 공식 = 계산 = `ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079` → **일치**.
- SHA-256(기록용, 계산) = `f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011`. `SHA512-SUMS.txt` 자체의 SHA-256 = `b8bdff6704f833e7a021df16ec08e1478edd5a285c1f894929b91a7f74a5c7c0`.
- 격리: 내려받기 `build/godot_templates/4.7.2-stable/download/`, 꺼낸 파일(windows_release_x86_64.exe · windows_debug_x86_64.exe · version.txt 만)은 격리 HOME `build/godot_templates/home/`의 엔진 템플릿 자리. 사용자 전역 Godot 폴더는 읽지도 쓰지도 않는다(`tools/ci/g`는 전역 템플릿을 링크하므로 이 스크립트는 쓰지 않는다).

## Windows 벤치 빌드 (아래 "끝 조건" 절에 최종 실행 값)

- 명령: `tools/development/build_windows_bench.sh --step export`(fetch·verify·install은 위에서 한 번). 산출 `build/windows_bench/`(git 제외).
- 형식 확인: `BoKo_bench.exe` = `PE32+ executable (GUI) x86-64 … for MS Windows`(file). **Windows에서 실행해 보지 않았다**(기기 없음 — 사용자).
- 같은 내보내기 PCK를 **macOS 공식 릴리스 템플릿**(같은 tpz의 macos.zip → `godot_macos_release.universal`) 옆에 두고 `override.cfg`로 돌려
  실행기·결과 파일·`bench` 기능 태그·HANDOFF(인수 없으면 보통 게임 부팅 — 격리 HOME의 `logs/boko.log`에 `services assembled … profile release`)를 확인했다.

## 정본과 다르게 한 곳 · 실측 (N-C 번호)

- **N-C01 위치**: `PerfSampler`를 `presentation/app/perf/`에 두었다(Queen 지시문 소유 경로). PERFORMANCE_PLAN T-1 "위치(제안)"는 `presentation/app/debug/perf_sampler.gd`. 오버레이는 지시대로 `presentation/app/debug/`.
- **N-C02 결과 형식**: TEST_PLAN PB-T08 글의 `cpu_process_ms`·`cpu_physics_ms`는 §7.2 정본 이름 `cpu_process_ms_1s`·`cpu_physics_ms_1s`로 읽었다(테스트도 이 이름). §7.2 v1에 **더한 칸**(schema_version 1 유지 — 상위 집합): `samples_1s[]`(1 s CPU 표본 — 요약 근거), `summary{}`(기기 계산 참고 요약 — GPU 미지원이면 `gpu_render_ms: "미지원"`), `abort_reason`, `measurement_note`, `settings.content`(empty/standin/scene:…)·`settings.quality_applied`·`settings.display_server`. → PERFORMANCE_PLAN §7.2에 적어 달라는 **정본 반영 요청**.
- **N-C03 (실측) 공식 릴리스 템플릿은 명령줄 경로 덮어쓰기를 거부한다**: macOS 4.7.2 release 템플릿에 `--main-pack` → `ERROR: --main-pack was specified on the command line, but this Godot binary was compiled without support for path overrides`, 위치 인수 씬 경로 → `ERROR: Scene path was specified on the command line, but … without support for path overrides`(`disable_path_overrides`). 그래서 벤치 빌드의 시작 씬은 **실행 파일 옆 `override.cfg`**(`application/run/main_scene` = 벤치 실행기)로 정한다 — 같은 템플릿에서 동작 확인. `--bench` 없이 열면 실행기가 `main.tscn`으로 넘긴다. PERFORMANCE_PLAN §2.3 런처 명령(`<실행 파일> --fullscreen … -- --bench=…`)은 씬 경로 없이 그대로 맞다. **Queen 결정 요청 Q-C2**: `project.godot`에 기능 덮어쓰기 `application/run/main_scene.bench="res://tests/performance/bench/bench_runner.tscn"`를 둘지(override.cfg가 필요 없어짐 — project.godot은 내 소유 밖). BRIEF §8 함정 후보.
- **N-C04 오버레이와 벤치 빌드(정본 불일치)**: PERFORMANCE_PLAN §1.3 "릴리스·벤치 빌드에는 오버레이가 없다(벤치는 결과 파일만)" ↔ ADR-0026 정정 줄 "반응은 디버그·벤치 빌드에서만" ↔ ARCHITECTURE §7.1 DebugRoot "디버그·벤치 빌드만". 구현: `create_if_allowed`는 debug·dev_scene·**bench**에서 만들고(F3 확인용), **벤치 실행기는 측정 중 오버레이를 만들지 않는다**(결과 파일만). **Queen 결정 요청 Q-C1**. 또 `App._make_config()`(app.gd — 내 소유 밖)는 bench 프로필을 만들지 않는다(debug/release만) → 벤치 빌드 HANDOFF 실행은 profile release. P2-D가 DebugRoot에 오버레이를 붙일 때 `PerfOverlay.create_if_allowed(cfg.profile)`를 쓰고, bench 프로필이 필요하면 `platform.has_build_feature(&"bench")`로 정해 달라(계약 `AppConfig.profile`에 bench 값은 이미 있음).
- **N-C05 F3**: 오버레이가 기본으로 `_unhandled_input`에서 `debug_overlay`를 읽는다(`handle_toggle_input = true`). InputManager(P2-B)가 이 액션을 의도로 바꿔 넘기면 `handle_toggle_input = false` + `toggle()` 호출 — 한 곳만 처리하게 P2-B·P2-D가 고른다.
- **N-C06 그룹 약속(P2-A·P2-B·P2-D에게)**: 품질 적용 대상은 그룹으로 고른다 — `boko_sun`(그림자를 맡는 주 방향광, 없으면 트리 순서 첫 DirectionalLight3D) · `boko_prop`(허브 소품 MultiMeshInstance3D·GeometryInstance3D — **보드 타일·지형은 넣지 않는다**) · `boko_blob_shadow`(SH-4 발밑 원형 그림자 노드 — low에서만 보임). 발밑 그림자 노드 자체는 리그·탐험 쪽(P2-A/B) 몫.
- **N-C07 적용 범위**: vsync·max_fps는 품질과 무관(§6 "〃") — 설정 서비스 몫이라 적용하지 않는다. 퍼즐 SubViewport 값(render_scale·픽셀 상한·편집 중 Hz)은 표 값만(`values()`) — 적용은 P3(PB-T10).
- **N-C08 검사 규칙 해석**: ① PB-T04 "씬 기본값은 low 정책" = 저장된 `.tscn`의 `shadow_enabled = true`(Directional·타입 모르는 인스턴스 덮어쓰기)를 위반으로(SHADOW_SAVED_ON). medium·high 그림자는 `QualityPresets.apply`가 실행 중에만 켠다. ② §5.5는 `.tscn`/`.tres`만 적었지만 절차 생성(코드)도 같은 길이라 `.gd`의 **리터럴 true 대입**(`ssao_enabled = true`·`shadow_enabled = true` 등)과 금지 노드 `.new(`도 잡는다(식 대입은 통과 — 품질 적용 코드 `d.shadow_enabled = on`). ③ PointLight2D 등 2D 빛의 그림자는 대상 밖. **P2-A·P2-B**: 빛·환경은 그림자 끔·glow 끔으로 저장/생성하고 품질 적용에 맡겨 달라.
- **N-C09 메시 상한 사본**: asset_check는 §5.2 표를 자기 상수로 옮겼다(분류 = 경로 낱말, 없으면 unclassified 2,500). P2-A의 `tests/performance/budgets.json`(PB-T01)이 생기면 한 곳으로 합칠지 Queen이 정한다(지금은 두 사본 — 표를 바꿀 때 둘 다).
- **N-C10 SVG 배율**: TX-2 "아이콘은 SVG → 가져오기 배율 2.0"을 **위반**(UI_SVG_SCALE)으로 구현했다. UI_UX_SPEC §12.4는 "(추정)"이라 적었다 — 경고로 낮출지 **Queen 결정 요청 Q-C3**(지금 저장소에 SVG 0개라 영향 없음).
- **N-C11 대리 장면**: BENCH-01(퍼즐 — BoardView는 P3)·BENCH-02(허브 — 조립은 P2-D)는 예산 표 최악 조건을 흉내 낸 절차 장면이다(`settings.content = "standin"`). BENCH-02는 `--scene=res://…`로 조립된 허브를 넣을 수 있다(루트에 `bench_prepare(args)`·`bench_animate(t)`가 있으면 부른다). 실제 장면 측정과 섞지 않는다(보고 양식에 칸).
- **N-C12 런처 위치**: PERFORMANCE_PLAN T-4는 `tools/performance/run_bench.sh/.ps1` — `tools/performance/`는 내 소유 밖이고 `tools/**`는 벤치 내보내기에서 빠지므로 `tests/performance/launcher/`에 두고 빌드 스크립트가 실행 파일 옆에 복사한다. T-5 `judge_perf.py`는 만들지 않았다(범위 밖 — PerfSampler `summary`는 참고값). **Queen 결정 요청 Q-C4**(위치 정본 반영).
- **N-C13 W3 성능 스모크(선택) — 하지 않음**: 경고만으로 두려면 judge V1(단계 타임아웃)·SELF를 건드려야 하고, 지금은 대리 장면 + 다른 작업자 동시 부하라 "직전 M4 기록 대비 20 %" 비교가 뜻이 없다. 판정 규칙·SELF 무변경.
- **N-C14 벤치 PCK에 든 tests 루트 JSON**: `tests/expected_log_errors.json`·`plan_decisions.json`·`waivers.json`이 벤치 PCK에 들어간다(.json은 필터 없이도 포함 — A1 실측, 벤치 exclude에 `tests/*`를 쓸 수 없음 — PS-T07). 해롭지 않아 그대로 둔다.
- **N-C15 릴리스 프리셋 빈 options**: `[preset.0~2.options]`(windows·linux·macos 릴리스 — 내 소유 밖)가 비어 내보내기 로그에 `ERROR: Cannot get keys from nonexistent section "preset.N.options"`가 6줄 남는다(결과물 무관). 빌드 스크립트는 **이 줄만** 무해로 세고 그 밖 ERROR는 FAIL. P8(Queen)에서 릴리스 프리셋 options를 채워 달라.
- **N-C16** `presentation/characters/character_rig.gd.uid`는 `--import`가 만든 파일이지만 내 소유가 아니라 커밋하지 않았다(Queen·P2-A 몫).
- **N-C17 (실측) GdUnit4가 엔진 ERROR 줄을 테스트 오류로 센다**: `JSON.parse_string` 실패·깨진 PNG 디코드가 `ERROR:`를 남겨 테스트가 errors=1로 실패했다 → 검사기는 `JSON.new().parse()`(오류 값만)와 그림 머리 확인 뒤 디코드로 바꿨다. BRIEF §8 함정 후보.
- **N-C18 (실측 M4, 측정 아님)**: 창 모드 짧은 실행(1280×720, 3 s)에서 BENCH-00조차 프레임 간격 약 25 ms(≈ 40 FPS, vsync 60) — 같은 시각 load avg 1.8~1.9, 다른 Godot 프로세스 2(다른 작업자) → MC-1·MC-2 불충족이라 수치로 쓰지 않는다. GPU 타이머는 macOS M4 **릴리스 템플릿**에서도 0(`gpu_timer=unsupported`) — F4-E1이 릴리스 템플릿에도 해당. draw call 표본(창 모드): BENCH-01 대리 135, BENCH-02 대리(low) 37 — 렌더 모니터가 창 모드에서 값이 나온다는 확인용.

## 실제로 돌린 명령과 결과 (요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, c2c48e9) | `CI_VERDICT RESULT: PASS failed_checks=0` · 424 testcases |
| `tools/development/build_windows_bench.sh --step fetch / verify / install` | `PASS fetched` · `PASS verified`(sha512_match true) · `PASS installed`(version.txt 4.7.2.stable) |
| GdUnit 단독: `tests/unit/tools/test_scene_perf_check.gd`·`test_asset_check.gd` | 4 testcases PASS(첫 실행 1 error = N-C17 → 수정 후 PASS) |
| GdUnit 단독: `tests/unit/presentation/perf/` | 6 testcases PASS · 0 orphans |
| 돌연변이 확인(일부러 고장): low `scaling_3d_scale` 0.8 · 보조 방향광에도 그림자 · GPU 미지원 요약을 수치로 | PB-T06·PB-T04·PB-T08 **FAILED**(잡음) → 원복 확인 |
| 창 모드(에디터 바이너리) BENCH-00·01·02 3 s | COMPLETED 3/3, `gpu_timer=unsupported` |
| macOS 릴리스 템플릿 + 벤치 PCK + override.cfg(`--step macos-local` + `run_bench.sh --plan quick --home …`) | COMPLETED 3/3, `build_kind: bench`, `export_preset: bench_macos` |

## 끝 조건 (실제 실행 — 커밋 fd1b326, 추적 안 되는 파일 = 남의 `character_rig.gd.uid` 하나 → G1 dirty)

| 조건 | 결과 |
|---|---|
| `tools/ci/run_ci.sh` | run `20261129T224217Z-fd1b326-3gso` — `CI_VERDICT RESULT: PASS failed_checks=0`, testcase 434(기준선 424 + 이 작업 10), orphans 0, **T1 = `BRAND_CHECK:PASS; I18N_CHECK:PASS; SCENE_PERF_CHECK:PASS; ASSET_CHECK:PASS`**, G1 warn(dirty — phase 0). verdict.json SHA-256 `468b9049…d8a4c` |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=37 mismatches=0`(tools/ci 무변경 — `git diff c2c48e9 -- tools/ci` 비어 있음) |
| `tools/ci/run_ci.sh --phase 2` | run `20261129T224356Z-fd1b326-lug5` — 전체 FAIL(failed_checks=3: R1·R3·G1). `required_tests.json`: missing_in_source = PB-T01(P2-A)·SCN-01·SCN-02(P2-B), not_executed = IT-LO-06·IT-LO-08·IT-SL-04(창 모드 — `--windowed` 필요), failed = 없음. **PB-T02·T03·T04·T06·T08·T09는 세 목록 어디에도 없다**(XML에서 10 testcase 모두 pass). PS-T11(phase 2에 tests/performance suite ≥ 1)은 `tests/performance/test_bench_runner_smoke.gd`로 통과 |
| Windows 벤치 빌드 | `tools/development/build_windows_bench.sh --step export` → `WINDOWS_BENCH_BUILD RESULT: PASS exported`(exit 0, 무해 줄 6 = N-C15). `BoKo_bench.exe` 109,268,480 B(PE32+ GUI x86-64, SHA-256 `d34d36f3…0562`) · `BoKo_bench.pck` 4,058,068 B(`8528fcd7…5af1`) · `override.cfg` 201 B · 전달용 `BoKo_bench_windows_fd1b326.zip` 42,029,190 B(SHA-256 `1608827d5b05bd0fc62addc0b6744dc5b09ca921d95be6c56e165437fb5eace0`). `build_info.json`: git_dirty false, git_untracked = [`presentation/characters/character_rig.gd.uid`] |
| 같은 PCK 실행 확인(macOS 릴리스 템플릿 + override.cfg, 격리 HOME) | BENCH-01 COMPLETED, build_kind bench, rendering_driver opengl3, gpu_timer_supported false → 요약 "미지원". (결과 `build.export_preset`은 실행 OS 기능 태그로 정한다 — macOS에서 돌렸으므로 bench_macos로 적힘. Windows에서는 bench_windows) |
| 성능 suite(C6 밖) | `tools/ci/run_tests.sh --report-dir … --add res://tests/performance` → 2 testcases PASS(headless BENCH-00·01·02 결과 파일·REFUSED) |

## 다른 작업자·Queen에게

- **P2-D(조립)**: 오버레이 = `PerfOverlay.create_if_allowed(profile)` → `main.debug_root().add_child(o)`(null이면 붙이지 않음). 탐험 PlayerController 물리 처리 시간은 `sampler.add_script_usec(&"player", usec)`로(호출하는 presentation 쪽에서만 감싼다 — §1.2). 허브에 품질 적용 = `QualityPresets.apply(settings.display.quality, hub_root, get_viewport())`(+ 설정이 바뀔 때 다시). 조립된 허브 측정 = `--scene=res://…`(BENCH-02). M4 측정 = `tools/development/build_windows_bench.sh --step macos-local` → `build/macos_bench_local/run_bench.sh --exe build/macos_bench_local/BoKo_bench --plan full --home <새 폴더>` (다른 작업자 부하가 없을 때 — MC-1·MC-2). 기록 양식 `docs/release/perf/MEASUREMENT_FORM.md`.
- **P2-A**: 그룹 `boko_prop`·`boko_blob_shadow`(N-C06), 저장·생성 시 그림자·glow 끔(N-C08). 가져온 메시를 쓰면 경로 낱말로 분류된다(N-C09).
- **P2-B**: 주 방향광 그룹 `boko_sun`(선택), F3 처리 한 곳(N-C05).
- **Queen 결정 요청**: Q-C1(N-C04 벤치 빌드 오버레이) · Q-C2(N-C03 `run/main_scene.bench` 덮어쓰기) · Q-C3(N-C10 SVG 배율 위반/경고) · Q-C4(N-C12 런처 위치·N-C02 형식 상위 집합 정본 반영) · N-C15(릴리스 프리셋 options, P8).
