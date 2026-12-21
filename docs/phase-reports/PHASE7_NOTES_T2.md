# Phase 7 메모 — P7-T2 단계 6 (도구 · 시험 · 정본) (작업자 메모, 정본 아님)

> 지시: Queen → P7-T2(2026-12-21, 브리프 `PHASE7_STEP6_BRIEF.md` 3.3절 1 ~ 8). 기준 커밋 `ac7d1001`(D-155 + 자물쇠 고침) — 작업 트리 HEAD = 그 커밋 확인.
> 읽은 것: 브리프 1 · 2 · 3.3절 · 부록 A, `PHASE7_STEP1_BRIEF.md` 2절(→ `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE6_STEP1_BRIEF.md` 2절), `PHASE7_NOTES_I2.md` 5절 ② · 9절 Q-I2-3,
> `PHASE7_NOTES_O3.md` 4 · 7절(README 대문자 · 미리보기 옛 색), `PHASE7_NOTES_S.md` Q-S-12, `PHASE7_NOTES_L.md` 변경 요청 4, `PHASE7_NOTES_J2.md` O-4, BRIEF D-145 · D-147 · D-155,
> 코드(`run_windowed_gate.sh` · `test_puzzle_layout_windowed.gd` · `ci_pipeline.py` · `judge_ci.py` · `check_export_uids.sh` · `scene_manager.gd` · `shader_keeper.gd` · `app.gd`).
> 임시 파일 = `build/scratch/t2/`(git 무시). 격리 HOME `build/scratch/t2/home`. **push 하지 않는다.** 소유 밖은 고치지 않았다(아래 6절 변경 요청).

## 1. 진행

| 할 일 | 상태 | 바꾼 파일 |
|---|---|---|
| 1. 게이트 사전 검사(모니터) | 완료 | `tools/development/run_windowed_gate.sh` |
| 2. UX-A03 창 크기(건너뜀(창 조건)) | 완료 · 창 실행 PASS(5절) | `tests/ui/test_puzzle_layout_windowed.gd` |
| 3. 저장소 경로 길이 검사 | 완료(경고 검사 — 지금 WARN) | `tools/ci/check_path_length.py`(새) · `tools/ci/ci_pipeline.py` · `tools/ci/judge_ci.py` |
| 4. README 대문자 잔재 | 완료 · 내보내기 결과 같음 확인 | `export_presets.cfg` · `tools/development/check_export_uids.sh` · ARCHITECTURE §10.2 |
| 5. MODULE_SYSTEM 10.3절 태그 이름 | 완료(v0.7.24) | `docs/module-system/MODULE_SYSTEM.md` |
| 6. ARCHITECTURE · ADR-0024 계약 | 완료(ARCHITECTURE v0.9.21 · ADR 개정 줄) | `docs/architecture/ARCHITECTURE.md` · `docs/adr/ADR-0024-scene-and-resource-lifecycle.md` |
| 7. 미리보기 캡처 옛 색 | 완료 | `tests/unit/presentation/characters/preview/rig_preview_capture.gd` |
| 8. 남은 변경 요청 | L 4 = 이미 반영됨(바꿀 것 없음) · J2 O-4 = v1.1 | — |

## 2. 할 일별

### 2.1 게이트 사전 검사 — `run_windowed_gate.sh` 1b) (Q-I2-3 ②)

- 예전: 주 모니터 논리 크기가 2560×1440 **미만**이면 `WAITING reason=display_too_small`. 더 큰 모니터 · 둘째 모니터는 지나갔다(P7-I2 5절 ② — 2560 + 1920 두 대 → 실행 중 2560이 빠짐).
- 이제: 켜진 모니터 수(`spdisplays_online`이 no가 아닌 것)와 주 모니터 논리 크기가 **모니터 하나 · 정확히 2560×1440**이 아니면
  `WINDOWED_GATE RESULT: WAITING reason=monitor main=<W>x<H> displays=<n> need=single 2560x1440 source=…` · 종료 5(예전 모니터 종료 코드 그대로 — 실패가 아니라 "창 실행 대기").
  못 읽으면 `display_unknown`(그대로). 게이트 실행 뒤 같은 값을 다시 읽어 바뀌었으면 `WINDOWED_GATE WARNING monitor_changed before=… after=…` 한 줄(종료 코드 그대로 — Queen이 봄).
- 크기 줄을 `read -r`로 나눈다(예전 꼴과 같이 `?`가 파일 이름 글롭으로 펼쳐지지 않게).
- (후속 — 사용자 D-158) 기대 크기는 `--monitor <W>x<H>`로 바꿀 수 있다(기본 2560×1440 그대로, Phase 7 = `--monitor 1920x1080`) — 9.3절.
- 확인(가짜 프로필 `BOKO_DISPLAY_PROFILE_JSON` + 조용한 가짜 프로세스 목록 `BOKO_PS_SNAPSHOT_JSON`, `--preflight --allow-dirty --phase 7`):

| 프로필 | 결과 |
|---|---|
| 하나 2560×1440(기존 자기 시험 `test_ci_tools_p7.gd`와 같은 꼴) | `READY … display=single 2560x1440` 종료 0 |
| 하나 1920×1080 | `WAITING reason=monitor main=1920x1080 displays=1` 종료 5 |
| 2560×1440 + 1920×1080 | `WAITING reason=monitor main=2560x1440 displays=2` 종료 5 |
| 하나 3840×2160 · 화소만 5120×2880 | `WAITING reason=monitor` 종료 5 |
| 둘째가 꺼짐(`spdisplays_online=no`) | `READY` 종료 0 |
| 주 모니터 없음 · 깨진 JSON | `WAITING reason=display_unknown` 종료 5 |
| **이 기계 실제**(system_profiler) | `WAITING reason=monitor main=1920x1080 displays=1` 종료 5 |

### 2.2 UX-A03 창 크기 — `tests/ui/test_puzzle_layout_windowed.gd` (Q-I2-3 ①)

- 줄인 창 계산을 `fits_screen` · `shrunk_window`(정적 — `set_window`와 같은 식, IT-LO-08도 그대로 씀)로 떼고, `window_condition(target)`이 **목표가 모니터에 안 들어가고 같은 비율로 줄인 창이
  제품 최소 창 `App.MIN_WINDOW_SIZE`(1280×720 — `presentation/app/app.gd`를 preload해 같은 값) 아래로 계산되면** 까닭 한 줄을 준다.
- 그 창은 멈춤마다 조합 18(배율 3 × 언어 3 × 글자 2)을 재지 않고 "건너뜀(창 조건)"으로 센다: 결과 줄 `UX_A03_WINDOW_SKIP <창> combos_per_stop=18 stops=<n> reason=<까닭>` ·
  `UX_A03_STOPS … skipped_window_combos=<합> (windows [...] — 창 조건)` · `UX_A03_WINDOWS`의 그 창 = `skipped(window condition)`.
- **느슨하게 하지 않은 것**: 잰 조합의 판정(보이는 화면 = 논리 화면 · 잘림 · 겹침 · 글자 넘침 · 배치 · 비가림 · 띠 번갈아 켜짐)은 한 줄도 안 바뀜. 계산이 최소 이상인데 창이 목표와 다르면
  예전처럼 "창 조건 어긋남" 실패. 단언 = 멈춤마다 잰 조합 + 건너뜀 = 306(건너뜀은 18 단위로만 생김) · **제품 최소 창 1280×720 자신을 건너뛰면 실패**(그 모니터는 최소 화면도 못 보임 — 공허 통과 막기).
  전체 화면 두 크기는 그대로.
- 창 실행 결과 = 5절(1920×1080 모니터 — 창 3개 건너뜀 · 나머지 통과).

### 2.3 저장소 경로 길이 — `tools/ci/check_path_length.py` · CI `C4_paths` · 판정 PL1 (D-145)

- **문턱 제안 = 230자**(브리프 값 그대로 — 근거): Windows MAX_PATH 260(끝 NUL 포함 → 경로 259자). 230이면 clone 폴더(드라이브 · 구분자 포함)에 259 − 1 − 230 = **28자**가 남는다 —
  `C:\Users\<이름 14자 안쪽>\BoKo` 정도까지는 `core.longpaths` 없이 받는다. D-145 예시값 200은 지금 612파일이 넘어(모두 성능 보관본 — 그 밖 최장 140자) 보관본 이름을 줄여도 경고가 남기 쉽고,
  253(= 259 − `C:\bk\` 6자)은 지시서의 짧은 폴더만 지키는 값이라 사용자 폴더 clone을 지키지 못한다.
- **지금 값**: 추적 11,354파일 · 최장 **255자**(`docs/release/perf/data/2026-12-20_RD-LOW-01_P7/…/…-BENCH-05transition_adventure_island-r1-real_use-fs-low.json`) · 230 넘는 파일 **255개** —
  전부 성능 보관본 셋(`2026-12-21_M4-DEV_P7` 116 · 최장 253 / `2026-12-20_M4-DEV_P7` 76 · 246 / `2026-12-20_RD-LOW-01_P7` 63 · 255). 보관본 밖 최장 = 140자.
  지금 최장으로 남는 clone 폴더 = 3자(`clone_root_budget=3`) — 지시서의 `C:\bk` + `core.longpaths`가 있어야 받는다(D-145 그대로).
- **판정 = 경고**: 도구는 PASS · WARN 모두 종료 0(그래서 V2 그대로) · 판정기 PL1 = `warn` + `verdict.json` `warnings` 한 줄(failed에 세지 않음 — 예상 FAIL 셋 그대로).
  표식이 없거나 `FAIL`(목록을 못 읽음 · 파일 0)이면 PL1 fail. 단계 기록이 없는 옛 실행 · 자기 검증 견본에는 검사를 만들지 않는다(`judge_ci.py --selftest` 55건 그대로 PASS).
- **git 밖 사본**: CI 실제 실행 자기 검증(`selftest_live.py`)은 `.git` 없는 사본에서 파이프라인을 돈다 — 그대로 두면 `git ls-files`가 실패해 C4_paths 종료 1 → V2 · PL1 fail로 기대 판정이 깨진다. 그래서 `--repo`가 git 작업 트리의 맨 위가 아니면 폴더를 직접 훑는다(`.git` · `.godot` · `build` · `__pycache__` 폴더 뺌 — 그 사본을 만들 때 빼는 이름과 같음) · 표식 `source=walk`. 확인: 같은 꼴 사본에서 `WARN max=255 … files=11355 source=walk`(git 11,356 — 차이 1 = 추적되는 `build/.gdignore`) · 없는 폴더 = `FAIL reason=list_failed` 종료 1.
- **이름 줄이기 제안**(Queen 결정 — 보관본은 매니페스트 · 보고서 인용이 걸림): 계산(지금 추적 경로에 이름 규칙만 바꿔 셈):
  - A. 결과 폴더 이름의 보관본 이름 되풀이 빼기(`data/<A>/<A>_smoke_3f90687/` → `data/<A>/smoke_3f90687/`) → 최장 232 · 넘는 파일 11(혼자로는 모자람).
  - B. (v1.1 — 런처 · 벤치 실행기 · `judge_perf.py`가 함께 바뀜) 실행 폴더 안 결과 JSON 이름이 실행 폴더 이름을 되풀이하지 않게(`<run>/<run>.json` → `<run>/result.json`) → 최장 196 · 넘는 파일 0.
  - A + B → 175. 앞으로의 보관(`p7m_archive.py` — P 소유)은 옮기기 전에 230을 넘는지 보는 줄을 더하면 좋다(변경 요청 6절 3).

### 2.4 README 대문자 잔재 (O3 변경 요청 2)

- 실제 이름 규칙 = 소문자 `readme.md`(MODULE_SYSTEM 2.1절 v0.7.23 — 대문자는 `FILE_BAD_NAME`). `git ls-files modules | grep -i readme` = **0개**(지금 모듈에 제작 메모 없음).
- 바꿈: `export_presets.cfg` 프리셋 6개 `exclude_filter`의 `modules/*/README.md` → `modules/*/readme.md` · `check_export_uids.sh` 91줄(목록에서 뺄 이름) · 188줄(점검 프리셋 제외) · ARCHITECTURE §10.2 표.
- **내보내기 결과 같음 확인**(`check_export_uids.sh` — 템플릿은 주 checkout `build/godot_templates/4.7.2-stable/download` 링크 + 이 작업 트리에서 `build_windows_bench.sh --step verify` 다시 = `PASS verified`(SHA-512 일치), 앞 작업자와 같은 방식):
  - 전(기준 파일 둘로 되돌려서) `U_MS_18 RESULT: PASS real=PASS fixture=PASS` · 뒤 `U_MS_18 RESULT: PASS real=PASS fixture=PASS`(둘 다 `resolved=22/22 files_present=101/101 scenes_clean=8/8 boot=started modules_registered=true`).
  - PCK 목차 비교(저장소 밖 파이썬 — PCK 형식 3 목차): **real PCK = 바이트까지 같음**(SHA-256 같음 · 1,398항목). fixture PCK = 1,422항목 같음 · 크기 모두 같음 · 다른 것 41개 = 모두
    `.godot/exported/…/*.scn`(내보낼 때 씬을 바이너리로 바꾼 것 — fixture는 실행마다 새 사본을 새로 가져오기 때문, 필터와 무관). `.md` 항목 = 전 · 뒤 모두 0.

### 2.5 MODULE_SYSTEM 10.3절 (Q-S-12) — v0.7.24

- "Phase 6" 1번 "`v0.3.0` 태그" → `core-v0.3.0`(실제 태그 꼴 `core-v<판>` — `git tag` = core-v0.2.0 ~ core-v0.3.3). "Phase 7" 2번에 판 줄: `core-v0.3.3` → 단계 6 Core 고침을 모아 **0.3.4** PATCH 한 번 → `core-v0.3.4` 태그(Queen).
  머리 · 작성 칸 · 변경 이력 0.7.24. 규칙 · 코드 157 · 케이스 164 불변.

### 2.6 ARCHITECTURE v0.9.21 · ADR-0024 개정 줄

- §5.14.3 SceneManager 블록에 지금 코드 그대로의 보조: `GROUP` · `WARMUP_METHOD` · `get_shader_keeper` · `keep_shaders_from(root) -> int` · `get_warmup_log` · `is_holding_cover` + **화면 계약 `make_warmup() -> Node`**
  (브리프 3.1절 3번 그대로: ① 새로 만든 · 부모 없는 노드(또는 null) — 소유는 SceneManager로, 덮개 아래 붙였다가 해제 ② 위반(부모 있음 · 같은 노드 다시) = 경고 + 건너뜀 · 해제 안 함
  ③ "데워짐"은 그 노드가 한 틀 그려진 뒤에만 — 안 그려졌으면 다음 전환에 다시). 새 gdscript 블록 `ShaderKeeper`(상한 `MAX_HELD` 512 · 앱 수명 · 공개 함수 9개 — 코드 그대로).
  §7.4 SC-9(셰이더 살려 두기) · SC-10(덮개 틀 차례 · 미리 그리기). §10.2 `readme.md` · 저장소 경로 길이 문단. 머리 · 작성 칸 · 변경 이력 0.9.21.
- ADR-0024: 개정 줄(2026-12-21) — 미리 그리기 계약 ①~③ · 정본 선언 위치. 결정 1 ~ 8은 그대로.
- R1 API-USE: 문서에 나오는 `SceneManager.<이름>(` · `ShaderKeeper.<이름>(`(`ShaderKeeper.held(` 2곳 — P7-I1 메모)이 모두 선언됨 → R1 통과(8절).
- **P7-F와 맞춤**: 계약 글은 브리프 문구대로 썼다 — P7-F 구현이 다른 이름 · 동작(예: 경고 코드 이름)을 쓰면 병합 때 이 두 줄만 맞추면 된다(시그니처는 지금 코드 그대로라 바뀌지 않음).

### 2.7 미리보기 캡처 옛 색

- `rig_preview_capture.gd` 212줄 바다 `#4D8BFF` → `#0096D6` · 213줄 라벤더 `#B69CFF` → `#A7B1FE`(`core/data/progression/cosmetics.json` · GAME_DESIGN 7.6절 v0.4.15와 같음). 베리 `#E05A8A` · 잎 모자 `#5FBF4A`는 원래 같음.
  개발용 SceneTree 스크립트(시험 아님) — 전수 로드(C2 `check_scripts.gd`) `CHECK files=751 errors=0`로 확인.

### 2.8 남은 변경 요청

- `PHASE7_NOTES_L.md` 변경 요청 4(macOS `rss.csv` footprint 열): **이미 반영됨** — 런처 `run_bench.sh` 머리말 · `rss.csv` 머리 `t_s,rss_kib,footprint_kib`(P7-K · D-131 · PERFORMANCE_PLAN 0.6.1), 판정 P7-L N-L12. 바꿀 것 없음.
- `PHASE7_NOTES_J2.md` O-4(⑧ 실행 이름 구분 조각): **v1.1** — 런처 실행 이름을 바꾸면 `judge_perf.py`(P 소유 · 이번에 P가 고치는 중) 가르기와 RD-LOW 지시서(P 소유)가 함께 바뀌어야 하고,
  이름이 길어져 경로 길이(2.3절)도 늘어난다. 새 세션은 `plan.json`이 ①과 ⑧을 이미 가른다(J2 6절) — 옛 세션 · 손으로 모은 폴더만 남은 빈틈. 이번에 고치지 않음.

## 3. 정본과 다르게 한 곳

- N-T2-01: 판정 PL1은 정본(TEST_PLAN §4.2 검사 표)에 아직 없다 — TEST_PLAN은 P 소유라 변경 요청(6절 1). 정의는 ARCHITECTURE §10.2 문단 · `judge_ci.py` 머리말.

## 4. 새 결함

- 없음.

## 5. 창 실행 (자물쇠)

- 자물쇠 = 공유 git 폴더 `boko_windowed.lock`(`mkdir` → 끝나고 `rmdir` — 확인함). 시작 전: 화면 풀림(`CGSSessionScreenIsLocked` 없음) · 입력 없음 39,266 s(≥ 90 s) · 다른 Godot 0.
  실행 중 입력 감시(HIDIdleTime 5 s마다 — 실행 내내 시작 값 + 경과와 같음 → **입력 없음**, 버린 실행 없음). `caffeinate -dimsu`. 격리 HOME `build/scratch/t2/home`.
- 명령: `BOKO_CI_PHASE=7 BOKO_GODOT_HOME=<격리 HOME> tools/ci/run_tests.sh --windowed --add res://tests/ui/test_puzzle_layout_windowed.gd --report-dir res://build/scratch/t2/a03_r1/gd --timeout 3000`
- 모니터: **하나 · 1920×1080**(C22F390 — 게이트 조건 아님, 2.1절 사전 검사는 이 모니터에 `WAITING reason=monitor`). 쓸 수 있는 영역 1920×972.
- 결과: `test_no_clipping_or_overlap_matrix` **PASSED**(10분 31초) · `1 test cases | 0 errors | 0 failures`. 멈춤 65 · 멈춤마다 306 = 잰 조합 252(창 12 × 18 + 전체 화면 2 × 18) + 건너뜀 54.
  - 건너뜀(창 조건) 3창 × 18 × 65 멈춤 = **3,510 조합**: `3840x1080`(→ 1920×540) · `1600x1200`(→ 1242×931) · `1280x1024`(→ 1165×932) — 모두 줄인 창이 1280×720 아래(가로 또는 세로).
    결과 줄 `UX_A03_WINDOW_SKIP <창> combos_per_stop=18 stops=65 reason=…`에 까닭이 남음.
  - 잰 창: `real` 5(1280×720 · 1366×768 · 1600×900 · 1280×800 · 1440×900) · `scaled` 7(1920×1080 · 2560×1440 · 3840×2160 · 1920×1200 · 2560×1600 · 2560×1080 · 3440×1440) · 전체 화면 2 — 실패 0.
  - 멈춤 건너뜀 `coding_editor:default`(예전과 같음 — 시험 자체 규칙) · `fullscreen_visited=66`.
- 실행 뒤 시험 머리 주석의 예시 크기만 실측값으로 고침(동작 변화 없음).
- 게이트 모니터(2560×1440 하나)에서는 건너뜀 0이 기대값 — 확인은 다음 창 게이트 때(이 기계에 그 모니터가 없음).

## 6. 변경 요청

1. **TEST_PLAN(P 소유)**: ⓐ §4.1 "창 모드 게이트 한 번 실행" 줄(724줄 근처)의 ② 모니터 확인 — "주 모니터 논리 크기 2560×1440 **이상** · `display_too_small`" → "켜진 모니터 **하나** · 주 모니터 논리 크기 **정확히 2560×1440** · 아니면 `WAITING reason=monitor main= displays= need=single 2560x1440`(종료 5 그대로) · 실행 뒤 바뀌면 `WINDOWED_GATE WARNING monitor_changed`"(2.1절) ⓑ §4.1 C4 행에 `python3 -I tools/ci/check_path_length.py`(`C4_paths` — 경고 검사) · §4.2 검사 표에 PL1 행(PASS = pass · WARN = warn(실패로 세지 않음) · 표식 없음 · FAIL = fail · 단계 기록 없으면 검사 없음) · C9 행 검사 목록에 PL1.
2. **`tests/unit/tools/test_ci_tools_p7.gd`(소유 없음 — P7-T 자기 시험)**: `reason=monitor` 견본 셋(1920×1080 하나 · 2560 + 1920 둘 · 3840×2160 하나 → 종료 5) + `check_path_length.py` 견본(작은 git 저장소 — 한도 안 PASS · 넘으면 WARN 종료 0 · 저장소 아님 FAIL 종료 1) + PL1 판정 견본. 이번에는 2.1절 · 8절 손 확인만.
3. **`tools/performance/p7m_archive.py`(P 소유)**: 보관하기 전에 옮길 경로가 230자를 넘는지 보고 넘으면 멈추는 줄(M2 메모 6절 255자 점검을 도구로).

## 7. Queen 결정 요청

- **Q-T2-1 성능 보관본 이름**: 230 넘는 255파일은 모두 보관본 셋 — 2.3절 A(결과 폴더 이름의 보관본 이름 되풀이 빼기 · 매니페스트 · 보고서 인용 함께 고침)를 할지, 보관본은 그대로 두고 PL1 경고 + 지시서 `C:\bk` · `core.longpaths`(D-145)로 갈지.
  A만으로는 최장 232(11파일)라 경고가 남는다 — 0으로 만들려면 v1.1 런처 결과 이름(B)까지 필요.
- **Q-T2-2 PL1 등급**: 지금 경고(실패로 세지 않음). 보관본 이름이 정리되면 fail로 올릴지(같은 230 · 또는 "지시서 폴더만 지키는" 253을 넘으면 fail 두 단계).
- **Q-T2-3 게이트 모니터 조건**: 1b)를 "정확히 2560×1440 하나"로 좁혔다(브리프 3.3절 1). Retina 등 다른 모니터에서 W2 · UX-A03 통과를 한 번 확인하면 넓힐지 — TEST_PLAN 줄(6절 1 ⓐ)과 함께 정해 주세요.

## 8. 실행한 명령 · 결과

| 명령 | 결과 |
|---|---|
| `python3 docs/_shared/review/r1/run_all.py` | 종료 0 · `R1 ALL PASS`(첫 실행 = 이 메모가 아직 없어 REF-PATH MINOR 1 → 메모를 만든 뒤 0) |
| `python3 docs/_shared/review/r2/run_all.py` → `git checkout docs/_shared/review/r2/out/` | 종료 0 |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>` | `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |
| `python3 -I tools/ci/check_required_tests.py --evidence --phase 7` | `REQUIRED_EVIDENCE RESULT: INCOMPLETE phase=7 items=10 present=7 incomplete=0 not_run=3`(기준과 같음) |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=55 mismatches=0` |
| `python3 -I tools/ci/check_path_length.py` | `WARN max=255 limit=230 over=255 files=11356 clone_root_budget=3 source=git` 종료 0 · `--max 255` PASS · 없는 폴더 FAIL 종료 1 · 잘못된 인수 종료 2 |
| PL1 판정 손 확인(지난 CI 실행 사본에 `C4_paths` 단계를 심어서 — 저장소 밖) | PASS 표식 → pass · WARN → warn + warnings 줄 · 표식 없음 → fail · FAIL 표식 → fail(+ V2) |
| `tools/ci/g --headless --script res://tools/ci/check_scripts.gd`(격리 HOME) | `CHECK files=751 errors=0` |
| `check_export_uids.sh --out <scratch>` 전 · 뒤 | 둘 다 `U_MS_18 RESULT: PASS real=PASS fixture=PASS`(2.4절) |
| `run_windowed_gate.sh --preflight --allow-dirty --phase 7`(가짜 프로필 9가지 · 실제) | 2.1절 표 |

**끝 CI**(한 번) — `caffeinate -dimsu tools/ci/to 10800 tools/ci/run_ci.sh --phase 7`, 깨끗한 커밋 트리 `d64521ca`(G1 `dirty=False phase=7`) · 내 Godot 다른 것 없음:
run_id `20261221T054918Z-d64521c-wovs` · `CI_VERDICT RESULT: FAIL failed_checks=3` = **예상한 셋만**: PR1 `PR:not_run` · R3 `not_executed=10 failed=0`(창 시험 10 — UX-A03(windowed) 포함) · R5 `BUG-0064(windowed)`.
V2 `all 0`(새 단계 `C4_paths` 종료 0 포함) · **PL1 `warn`**(`WARN max=255 limit=230 over=255 files=11356 clone_root_budget=3 source=git` + 경고 줄 한 개 — 실패로 세지 않음) ·
V5 실패 · 오류 0 · V6 `xml=1947 static=1947` · R1 `required=664 missing=0` · R4 `planned_total=665` · `required_tests.json` `failed` = [] · M3 · M6 `checks=157` · S1 44 · CU1 PASS.

## 9. 후속 (Queen → P7-T2 — 병합 `fc4ac381` 뒤, D-157)

> 지시: Queen(D-157 — Q-T2-1 · 2 = 보관본 이름 그대로 · PL1은 경고 유지(v1.1에서 결과 파일 이름을 줄인 뒤 fail), Q-T2-3 = 사용자에게 물음). 같은 작업 트리에서
> `git merge --ff-only main`(→ `dcb026b0`, P7-P 병합 `d90bdaee` 포함). **Godot 규칙**: P7-F 동시 A/B(MC-1) 중이라 Godot 프로세스(headless 시험 · CI 포함)는 모두
> 공유 자물쇠(`boko_windowed.lock`) 안에서만 — 기다렸다가 잡고 끝나면 놓음(저장소 밖 감싸개 스크립트).

### 9.1 PT-02 `overall.verdict` E 게이트 필수 (Q-P-3 — `PHASE7_NOTES_P.md` 3절 패치)

- `tools/ci/check_required_tests.py`: EVIDENCE_SPEC[7] PT02에 `keys: {"overall.verdict": [MET, NOT_MET, UNDECIDABLE, NO_DATA]}`(값 = `judge_perf.py` pt02가 쓰는 넷 —
  자료 없으면 NO_DATA) · json 가지에 점 경로 검사(칸이 없거나 · 사전이 아니거나 · 값이 넷 밖이면 빠진 칸 `overall.verdict`). 머리말 · 항목 설명 한 줄.
- 실제 자료(main): `REQUIRED_EVIDENCE RESULT: INCOMPLETE phase=7 items=10 present=7 incomplete=0 not_run=3` 그대로 — pt02.json 둘 다 `overall.verdict = MET`.
  견본 `ev_p7_complete`(pt02.json에 overall 있음) = COMPLETE 그대로 · `judge_ci.py --selftest` 55/55.
- TEST_PLAN §5.6 문구는 P7-P가 맞춤(고치지 않음).

### 9.2 CI 도구 자기 시험 (내 변경 요청 6절 2 — `tests/unit/tools/test_ci_tools_p7.gd`, 계획 표 밖 · ID 태그 없음 · 합계 665 불변)

- `test_evidence_pt02_item`에 더함: overall 없음 → INCOMPLETE · `missing_fields == ["overall.verdict"]` · 값 `PASS` · overall이 글(사전 아님) → 같은 빠진 칸 · `NO_DATA` → PRESENT.
- `test_windowed_gate_monitor_must_be_single_2560x1440`: 2560×1440 하나 READY 0 · 1920×1080 · 3840×2160 하나 · 2560 + 1920 둘 → `reason=monitor` 종료 5 · 둘째 꺼짐 READY 0 ·
  주 모니터 없음 `display_unknown` 5 · 잠금 시험 값 locked → `screen_locked` 3.
  - 이를 위해 `run_windowed_gate.sh`에 시험용 `BOKO_SCREEN_LOCK_STATE=locked|unlocked` — **`--preflight`일 때만** 1)이 ioreg 대신 씀(게이트 실행에서는 무시 —
    잠금 확인을 건너뛰는 길이 아님). 없으면 예전처럼 화면이 잠긴 CI에서 모니터 시험이 1)에서 멈춰(종료 3) 공허해진다.
- `test_path_length_check_marks_and_exit_codes`: 임시 git 저장소(추적 2 · 추적 안 한 긴 파일 1) — `--max 18` PASS · `--max 17` WARN 종료 0 + OVER · GROUP 줄 ·
  git 밖 폴더 = `source=walk`(build 폴더 뺌) · 없는 폴더 FAIL 1 · `--max 0` · `260` 사용법 2.
- `test_pl1_judges_path_length_marker`: 견본 `self_12/run`을 임시 폴더에 복사하고 C4_paths 단계를 심어(재생 문맥 mtimes 포함) `judge_ci.py --replay` —
  단계 없음 = PL1 없음 · PASS → pass · WARN → warn + 경고 줄 · 판정 PASS(failed_checks=0) · 표식 없음 · 끝 줄 아님 → fail · FAIL 표식 종료 1 → PL1 fail + V2 fail.
  자기 검증 견본(`tests/fixtures/ci_selftest`)은 더하지 않음(55 그대로 — Queen 지시). 견본 심기 스크립트는 임시 폴더에 파일로 써서 넘긴다 —
  Godot `OS.execute`(출력 읽기)는 인수를 큰따옴표로 감싼 명령 줄로 돌려 `python3 -c "<큰따옴표가 든 코드>"`가 깨졌다(첫 headless 실행에서 이 시험만 실패 → 고침).

### 9.3 게이트 모니터 = 단일 1920×1080 (사용자 D-158) — `run_windowed_gate.sh --monitor <W>x<H>`

- 옵션 `--monitor <W>x<H>`(환경 변수가 아니라 옵션 — 게이트 명령 한 줄에 조건이 보이게): 1b)의 기대 크기만 바꾼다. 모니터 **하나**는 그대로 요구 — 크기가 다르거나
  둘 이상이면 같은 `WAITING reason=monitor`(종료 5). 기본 = 2560×1440(`need_from=default`). 꼴이 틀리면(`1920` · `x1080` · `1920x` · `1920x1080x2` · 글자) 사용법 종료 2.
  **Phase 7 게이트 명령 = `tools/development/run_windowed_gate.sh --phase 7 --monitor 1920x1080`**.
- 기대 · 실제 모니터 기록: READY 줄 `display=single <실제>(source=…) need=single <기대>(from=default|option)` · WAITING 줄 `… need=single <기대> source=… need_from=…` ·
  게이트 끝 요약 `WINDOWED_GATE MONITOR need=single <기대>(from=…) got=<실제> displays=<n> after=same|changed(…)` · 마지막 줄 `WINDOWED_GATE RESULT: … monitor=<실제>(need <기대>) ux_a03=<상태>(skipped <n>) …`.
  요약 줄은 `build/windowed_gate_last.log`에도 덧붙는다(그 파일 = 실행 출력 tee).
- **UX-A03 건너뜀은 통과로 세지 않는다**: 게이트 끝에 W1 로그(`logs/W1_gdunit_wnd.log`)의 `UX_A03_WINDOW_SKIP` · `UX_A03_STOPS` 줄과 창 XML(`gdunit_wnd`)의 `test_no_clipping_or_overlap_matrix` 결과를 읽어
  `WINDOWED_GATE UX_A03 status=PASS_WITH_SKIPS stops=… combos_per_stop=306 measured=… skipped=… skipped_windows=…` + 창마다 `WINDOWED_GATE UX_A03_SKIP <창> combos=<18 × 멈춤> reason=<까닭>`.
  상태 = PASS(건너뜀 0) · PASS_WITH_SKIPS · FAIL · SKIPPED · NOT_RUN. CI 판정(W1 · R3)은 그대로 — 시험 함수는 통과로 기록되므로 게이트 요약이 건너뜀을 따로 드러낸다.
- 확인(가짜 프로필 · 잠금 시험 값 · 조용한 프로세스 목록): `--monitor 1920x1080` + 1920×1080 하나 = READY 0 · + 2560×1440 = monitor 5 · + 2560 + 1920 = displays=2 5 · + 3840×2160 = 5 ·
  옵션 없음 + 1920×1080 = monitor 5(기본 그대로) · 틀린 꼴 6가지 = 2. **이 기계 실제**: `--monitor 1920x1080` = `READY … display=single 1920x1080(source=system_profiler) need=single 1920x1080(from=option)`
  (다른 프로세스 확인은 가짜 목록 — 그때 P7-F A/B가 돌고 있어 실제 목록은 `other_godot` 6). 끝 요약 스크립트는 5절 창 실행 로그 · XML을 가짜 실행 폴더에 넣어 돌림:
  `WINDOWED_GATE UX_A03 status=PASS_WITH_SKIPS stops=65 combos_per_stop=306 measured=16380 skipped=3510 skipped_windows=3840x1080,1600x1200,1280x1024` + `UX_A03_SKIP` 세 줄(까닭 포함) ·
  `RESULT: PASS … monitor=1920x1080(need 1920x1080) ux_a03=PASS_WITH_SKIPS(skipped 3510)`. W1 로그가 없으면 `NOT_RUN`.
- GdUnit: `test_windowed_gate_monitor_must_be_single_2560x1440`에 `--monitor` 세 경우 + 틀린 꼴 다섯(종료 2) 더함.
- ARCHITECTURE에는 게이트 모니터 글이 없다(사전 검사는 이 메모 2.1절 · 스크립트 머리말에만) — 정본 문구는 TEST_PLAN §4.1(P7-P가 D-158대로).
- **Queen 확인 필요 — W2 위험**: W2(`ui_w2.sh` 기본 크기 1280×720 · 1920×1080 · 2560×1080 · 1920×1200)는 창을 그 크기로 띄워 찍은 그림 크기가 다르면 `size_mismatch` → `W2_RESULT: FAIL` → 판정 W2 fail.
  1920×1080 모니터(쓸 수 있는 높이 972)에서는 1920×1080 · 2560×1080 · 1920×1200 세 크기가 줄어 W2가 실패할 것으로 본다(D-101 · D-108 1회차와 같은 까닭 — 이번에 실행하지는 않음).
  게이트 전에 정할 것: W2를 이 모니터에서 맞는 크기(1280×720)만 돌릴지(`ui_w2.sh --sizes` — CI 단계 인수) · 줄어든 크기를 UX-A03처럼 "건너뜀(창 조건)"으로 셀지 · W2 fail을 예상 FAIL로 둘지.
  `ui_w2.sh` · `ui_baseline.gd`는 이번 지시 범위 밖이라 고치지 않았다.

### 9.4 후속 끝 CI · P7-F 구현 정본 맞춤 (Queen — D-159 · CR-F-4 · Q-F-1)

- **끝 CI**(9.1 ~ 9.3 커밋 `83d41247` — 깨끗한 트리 · 공유 자물쇠 안 · 다른 Godot 없음): run_id `20261221T080126Z-83d4124-2tg1` · `CI_VERDICT RESULT: FAIL failed_checks=3` = **예상한 셋만**
  (PR1 `PR:not_run` · R3 `not_executed=10 failed=0` · R5 `BUG-0064(windowed)`) · PL1 warn(max 255) · V2 `all 0` · V5 0 · V6 `xml=1951 static=1951` · R1 `required=664 missing=0` · R4 665 · G1 `dirty=False`.
  CI 도구 suite(자물쇠 안 headless) `test_ci_tools_p7.gd` 10 testcase 실패 0.
- `git merge main`(P7-F `01345ecb` · D-159 `51925637` — 충돌 없음, 병합 커밋 `6f15d2b5`).
- ARCHITECTURE **v0.9.22**: §5.14.3 SceneManager 블록에 코드(Core 0.3.4) 그대로 — `WARM_SCREENS` · `frames_drawn_source`(시험 손잡이) · `get_warmed_screens()` · 진단 기록 칸
  (`attached` · `drawn` · `skipped`) · 위반 원인 다섯(`has_parent` · `in_tree` · `reused` · `freed` · `not_a_node`, 경고 code `warmup_contract`) · ③ "그려진 뒤에만 데워짐"의 **headless 예외**
  (그린 틀 0 = 그린 것 — Q-F-1 받음) · ④ **메뉴 화면 미리 읽기**(앱에서 처음 덮개 연출이 있는 전환의 미리 그리기 차례에 한 번 · core 범위 스레드 로딩 · 노드 없음 · 기다리지 않음 ·
  배움 노트 탭 쪽은 처음 고를 때 짓기 — ADR-0024 "닫으면 해제"와 부딪히지 않음: 리소스만 core 범위) · §7.4 SC-10 ④ · 머리 · 작성 칸 · 변경 이력 0.9.22.
- ADR-0024: 개정 줄(2026-12-21, P7-F 병합 뒤) ① 메뉴 화면 미리 읽기 ② headless 예외 · `frames_drawn_source`. 결정 1 ~ 8 그대로.
- MODULE_SYSTEM 10.3절 Phase 7 줄은 이미 `core-v0.3.3` → 0.3.4 PATCH → `core-v0.3.4`(v0.7.24 — CR-F-3 반영됨, 바꿀 것 없음).
- 확인: R1 종료 0(`R1 ALL PASS` — API-USE 포함) · R2 종료 0(out 되돌림) · 추출기 `total=665 r4=pass`. 문서만 바뀌어 CI는 다시 돌리지 않음(Queen 지시).

### 9.5 W2 건너뜀(창 조건) (Queen D-160 — 선택 2, 9.3절 "W2 위험"의 답)

- 규칙: W2 해상도 창이 모니터의 **쓸 수 있는 영역**에 안 들어가고(가로 > W 또는 세로 > H − 제목 막대 40 — UX-A03 `window_condition`과 같은 규칙 · 같은 값 40) **찍힌 그림이 목표보다 작으면**
  (창 관리자가 줄임 — 예전 `size_mismatch`) 그 해상도는 실패가 아니라 **건너뜀** — 까닭을 남기고 통과로 세지 않는다. 들어가는 해상도는 예전 그대로 판정(크기 다름 · 앱 실패 · 그림 빠짐 = FAIL).
  안 들어가는데 그림이 제 크기면(창이 줄지 않음) 예전 그대로 판정. 모든 해상도를 건너뛰면 FAIL(잴 것 없음 — 공허 통과 막기). 화면을 모르면(macOS 밖) 건너뜀 없음 = 예전 그대로.
- 쓸 수 있는 영역: `ui_w2.sh`가 macOS 주 모니터 `NSScreen.visibleFrame`(메뉴 막대 · Dock 뺌 — Godot `screen_get_usable_rect`와 같은 값)을 `osascript -l JavaScript`로 읽는다
  (이 Mac: `1920x972` — 9.3절 "쓸 수 있는 높이 972"와 같음). `--screen <W>x<H>`로 줄 수도 있다(시험 · 다른 모니터). 로그 첫 줄 `[w2] screen=<W>x<H> source=…`.
  ui_tour는 화면 정보를 찍지 않아(소유 밖) 바깥에서 읽었다.
- 출력: `ui_baseline.gd`(`--screen=`) — 해상도마다 `W2_SKIP <W>x<H> got=<찍힌 크기> reason=…` · 마지막 줄 `W2_RESULT: PASS|PASS_WITH_SKIPS|FAIL … missing=… judged=<건너뛰지 않은 그림 수> skipped=<해상도,…|none>`
  (앞부분은 그대로 — 옛 정규식이 읽음) · 보고 `w2_report.json`에 `skipped`(size · got · reason) · `screen`, 줄 상태 `skipped_window` · `w2_report.md`에 건너뜀 줄. 종료 0 = PASS · PASS_WITH_SKIPS.
- 판정 `judge_ci.py` W2: `PASS_WITH_SKIPS` + 단계 종료 0 → **warn**(failed에 세지 않음 · 통과로 세지 않음 · `warnings` 한 줄 `W2 건너뜀(창 조건 — 통과 아님, D-160) — 해상도 …`).
  `PASS` → 예전 그대로 pass · `FAIL` · 종료 ≠ 0 → fail. 자기 검증 견본은 그대로(55/55).
- 게이트 요약 `run_windowed_gate.sh`: `WINDOWED_GATE W2 status=PASS_WITH_SKIPS screen=… skipped=… …` + 해상도마다 `WINDOWED_GATE W2_SKIP <W>x<H> got=… reason=…` ·
  마지막 줄에 `w2=<status>(skipped N)`(UX-A03 줄 옆). W2 로그가 없으면 `status=NOT_RUN`.
- 시험(계획 표 밖 · ID 태그 없음 · 합계 665 불변): `test_ui_baseline.gd` +2 — `test_sizes_the_screen_cannot_hold_are_skipped_not_passed`(화면 100×80: 안 들어가 줄어든 128x72 = 건너뜀 ·
  64x36은 판정 · 화면 모름 = FAIL · 들어가는데 줄면 FAIL · 안 들어가도 제 크기면 판정 · 모두 건너뜀 = FAIL) · `test_cli_prints_skip_lines_and_exits_zero_with_skips`(CLI `W2_SKIP` 줄 · 종료 0).
  `test_ci_tools_p7.gd` +1 — `test_w2_skips_are_judged_warn_not_pass`(견본 `self_w2_pass` 복사본의 W2 로그를 바꿔 warn · 종료 1이면 fail · 건너뜀 없으면 pass).
- TEST_PLAN **v0.7.34**(이제 내 몫 — P7-P 끝): §4.1 W2 행 · 창 게이트 줄(W2 건너뜀 요약 · 게이트 명령 `--monitor 1920x1080`) · 머리 · 작성 칸 · 변경 이력. 계획 ID · 합계 665 불변.
- **실제 W2 한 번**(이 Mac — 단일 1920×1080 · 공유 자물쇠 안 · 화면 풀림 · 입력 없음(시작 idle 15 h · 실행 중 입력 없음) · 다른 Godot 없음 · 2026-12-21 09:48 ~ 09:51 UTC, 200 s ·
  `ui_w2.sh --out build/scratch/t2/w2_real --timeout 300` 기본 크기 넷): `[w2] screen=1920x972 source=NSScreen.visibleFrame` · 네 크기 모두 `UI_TOUR RESULT: PASS shots=12` ·
  `W2_SKIP 1920x1080 got=1900x920` · `W2_SKIP 2560x1080 got=1900x920` · `W2_SKIP 1920x1200 got=1900x920`(셋 다 까닭 줄) ·
  `W2_RESULT: PASS_WITH_SKIPS shots=48 expected=48 review=0 candidates=12 waiting=none missing=none judged=12 skipped=1920x1080,2560x1080,1920x1200` = **1280×720 12장 판정 · 3 크기 건너뜀**.
  이 로그를 견본 run에 넣어 `judge_ci --replay`: W2 **warn** + 경고 둘(후보 12 — 사람 확인 대기 · 건너뜀 3) · `CI_VERDICT PASS`. 게이트 요약 스크립트: `WINDOWED_GATE W2 status=PASS_WITH_SKIPS` + `W2_SKIP` 3줄 · `w2=PASS_WITH_SKIPS(skipped 3)`.
  참고: 1280×720 기준 그림이 `tests/baselines/ui`에 없어 12장이 후보(사람 확인 대기 — 예전부터 · 자동 실패 아님). 기준 승인은 내 범위 밖.
- 자물쇠 안 headless: `check_scripts.gd` `CHECK files=756 errors=0` · GdUnit `test_ci_tools_p7.gd` + `test_ui_baseline.gd` **17 testcase 실패 0**(11 + 6). 자물쇠 밖: `judge_ci --selftest` 55/55 ·
  추출기 `total=665 r4=pass` · R2 종료 0(out 되돌림) · R1 종료 0(`R1 ALL PASS` — D-160이 BRIEF에 적힌 `19423f91`로 `git merge --ff-only main` 뒤. 그 전에는 REF-D 하나뿐).
  자물쇠를 놓은 뒤 게이트 요약의 W2 줄에서 `skipped=` 겹침만 덜어냄(요약 스크립트를 실제 로그로 다시 돌려 확인 — Godot 안 씀). 새 전체 CI는 돌리지 않음(도구 · 시험 · 문서만 — Queen 지시).
