# Phase 7 단계 1 — P7-K 측정 꾸러미 메모 (작업자 메모, 정본 아님)

- 작업자: P7-K · 기준 커밋 `c998796`(브리프 D-130 — `git merge-base --is-ancestor c998796 HEAD` 참 확인) · 가지 = 이 worktree 가지(병합 · push 안 함 — Queen).
  중간에 Queen 지시(D-131)로 main `41ad507`(PERFORMANCE_PLAN 0.6.1)을 `git merge main`으로 받았다(문서만 — 겹친 파일 없음).
  검증 뒤 Queen 결정 D-134로 main `4b37c3d`(P7-T 병합 · D-132~134)를 다시 `git merge main`(병합 커밋 `def6689` — 겹친 파일 없음).
  P7-L 병합 알림으로 main `603c819`(BENCH-06 장면 `bench_soak` · `judge_perf.py` pt03~pt06)를 `git merge main`(병합 커밋 `3047d7c` — 겹친 파일 없음) → BENCH-06 연결(4.9절).
- 지시: `PHASE7_STEP1_BRIEF.md` 3.2절(전부) · 공통 규칙 `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE6_STEP1_BRIEF.md` 2절 · `PHASE7_PLAN.md` · `PHASE7_NOTES_S.md` 7절 ·
  `PHASE7_SURVEY_STRUCTURE.md` A · B절 · PERFORMANCE_PLAN v0.6.0(→ 0.6.1) 2.3 · 2.4 · 3 · 4.3 · 7.1 · 7.2 · 7.3절 · `RD_SESSION_GUIDE.md` v0.1 · `WINDOWS_BENCH_HOWTO.md` ·
  Queen 추가 지시 D-131(rss.csv `footprint_kib` 열) · Queen 결정 P7-O1 Q-O1-1(퍼즐 벤치 "카드 닫힘" 구간 — 이 일로 `bench_puzzle.gd`(+ `.tscn`)도 K 소유).
- 소유 = `tests/performance/launcher/**` · `tests/performance/bench/{bench_runner,bench_hub}.gd` · 새 `tests/performance/bench/bench_menu.gd`(+ 장면) ·
  `tools/development/{build_windows_bench.sh,summarize_bench.py}` · `docs/release/perf/{RD_SESSION_GUIDE,WINDOWS_BENCH_HOWTO}.md` · 그 시험 · 이 메모.
- K에게는 계획 ID가 없다(TEST_PLAN 665 그대로).

## 1. 진행 표

| # | 할 일 | 상태 | 근거 |
|---|---|---|---|
| 0 | 시작 확인 · 읽기 | 끝 | 기준 커밋 조상 확인 · 문서 · 코드 읽음 |
| 1 | 실행기: BENCH-04 `menu` · BENCH-02 실제 월드 허브 `robo_factory` · BENCH-06 등록 · `--redraw-counters` | 끝 | 4.1절 · 6.3절 |
| 2 | 런처 `run_matrix.sh` · `run_bench.sh` 계획 smoke · p7 · soak · compat · `RD_RESULT` | 끝 | 4.2절 · 6.1 · 6.2절 |
| 3 | 런처 `run_bench.ps1` 계획 넷 · 창 · 냉/온 · 배율 스윕 · P6 화면 · MC 주기 10 s · `RD_RESULT` · 동의 인수 · 사용자 폴더 격리 | 끝(컨테이너 마른 실행만) | 4.3절 · 6.4절 |
| 4 | `build_windows_bench.sh` · `summarize_bench.py` | 끝 | 4.4절 |
| 5 | 시험(런처 · 실행기) | 끝 | 6.3절 |
| 6 | ps1 확인(홈랩 Docker 샌드박스 — **Windows가 아니다**) | 끝 | 6.4절 |
| 7 | 맥 리허설 `run_matrix.sh --plan smoke` | 끝 — headless · 1280×720 창(부하 중 — 값은 참고). p7은 셈만(돌리지 않음) | 6.2 · 6.6절 |
| 8 | 지시서 `[P7-K]` 칸 · RS-1~3 · HOWTO "사람이 직접 · USB" 판 | 끝 | 4.5절 |
| 9 | BENCH-06 연결 — L 진입 꼴(`PHASE7_NOTES_L.md` 0절)대로 `--soak-s` · `--soak-laps` · `--soak-pass=stages` 넘김 · 맥 짧은 soak | 끝(맥 값은 참고) | 4.9절 · 6.10절 |
| 10 | D-131 `footprint_kib` 열(sh · ps1 · summarize · 시험 · 지시서) | 끝 | 4.6절 · 6.5절 |
| 10b | Q-O1-1 퍼즐 카드 `--card=open|closed` · p7 퍼즐 줄 둘 다(152번 → D-134로 140번) · 시험 · 지시서 | 끝 | 4.7절 · 6.8절 |
| 10c | D-134: Q-K-4(카드 닫힘 ① ④만 — 140번) · Q-K-5(smoke 8) · Q-K-1(벤치 `override.cfg` `BoKo_bench` + 맥 실측) · 끝 줄 `userdir=` · `card=` | 끝(Windows는 첫 smoke) | 4.8절 · 6.9절 |
| 11 | 끝 CI `--phase 6` · R1 · R2 · 추출기 | 9절(카드 작업까지) · D-134 뒤 R1 · R2 · 추출기는 6.9절, CI는 BENCH-06 확인 뒤 한 번 | 9절 · 6.9절 |
| 12 | 단계 1.5(zip 빌드) | **Queen이 다시 부를 때** | — |

## 2. 만든 것 · 바꾼 것

| 파일 | 무엇 |
|---|---|
| `tests/performance/bench/bench_runner.gd` | BENCH-02 + `--world` → 실제 월드 허브 장면 · BENCH-04 → `bench_menu.tscn` · BENCH-06 → `bench_soak.tscn`(P7-L 장면 — 등록만) · `RedrawCounter`(`--redraw-counters`) · `--k=v` 인수를 실행기 인수 사전으로(`-`→`_`) · 끝 줄에 `drawn=` · `driver=` · `device.model_recorded=false` · `settings.redraw_counters` · 배율 다시 적용 기록 `quality_applied.board_render_scale` |
| `tests/performance/bench/bench_menu.gd` · `.tscn` · `.gd.uid`(새) | BENCH-04 메인 메뉴 — 업적 토스트 정산 뒤 준비, stats `cycle` · `toasts_at_ready` · `quality_setting` · `top_screen_at_end` · `toasts_at_end` · `failed` |
| `tests/performance/bench/bench_puzzle.gd` | 인수 `card` = open(기본 — 옛 값)|closed(측정 전에 새 블록 카드를 「알았어!」 단추로 닫음) · 화면 열기 전에 그 스테이지 블록을 벤치 저장 "본 블록"에서 뺌 · stats `card` · `card_open_at_ready` · `card_blocks` · `card_close` · `seen_blocks_reset`(4.7절) |
| `tests/performance/bench/bench_hub.gd` | 월드 허브 모드(`robo_factory` 9점 경로 · 막힘 건너뛰기 · 종 수 기록) — 옛 시험 허브 모드는 그대로(A/B 기준) |
| `tests/performance/launcher/run_bench.sh` | kind `hub_<world>` · `menu` · `soak` · `--rendering-driver` · `--redraw-counters` · `--screenshot` · `--bench-args` · `run_env.json` · `footprint_kib` 열(4.6절) |
| `tests/performance/launcher/run_matrix.sh` | `--plan smoke|p7|soak|compat`(옛 계획 그대로) · 결과 이름 · `plan.json` · `RD_RESULT`(`rd_result.txt`) · `--p7-window` 등 인수 |
| `tests/performance/launcher/run_bench.ps1` | 전면 손질(UTF-8 BOM 유지) — 4.3절 |
| `tests/performance/launcher/run_bench_{smoke,p7,soak,compat}.cmd`(새) | 두 번 클릭 대안(ASCII만) — `-Plan <p> %*` 다음 `pause` |
| `tools/development/build_windows_bench.sh` | 새 .cmd 넷을 묶음에 · `읽어주세요.txt` P7 판 |
| `tools/development/summarize_bench.py` | 장면 키 `hub:<world>` · `menu` · `soak` · 묶음 키에 driver · redraw 실행은 판정 묶음에서 빼고 진단 표 · `gpu_bound_sweep_by_scene` · `footprint_peak_mib` 표 |
| `tests/unit/tools/test_bench_launcher_p7.gd` · `.uid`(새) | P7 계획 개수(카드 줄 포함) · smoke 세션 이름 · 폴더 · `RD_RESULT` · compat/soak 인수 · 실행기 인수 해석 · 퍼즐 카드 이름 · 인수 · 요약(5개) |
| `tests/unit/tools/test_bench_launcher.gd` | `test_rss_csv_has_footprint_column` 1개 더함(기존 시험은 그대로) |
| `tests/performance/test_bench_runner_p7.gd` · `.uid`(새) | 실제 실행기: BENCH-04 메뉴 · BENCH-02 월드 허브 · 다시 그리기 + 배율 0.5 · 퍼즐 카드 closed → open(4개) |
| `docs/release/perf/RD_SESSION_GUIDE.md` | v0.2 — `[P7-K]` 칸 · RS-1~3 · footprint 칸 · v0.3 — 5절 `p7` 152번(퍼즐 카드 열림 · 닫힘) |
| `docs/release/perf/WINDOWS_BENCH_HOWTO.md` | 맨 위를 "사람이 직접 · USB" Phase 7 판으로(Q-S-9) · 개발자 절 "Phase 7 P7-K" 더함 · P6 이하 개발자 절은 그대로 |

## 3. 계약 → 구현 대응 (PERFORMANCE_PLAN 2.4)

| 계획 | 실행 수 | 구성(계획 줄 `bench|kind|rep|meas|quality|window|tag|scale|home|driver|warmup|window_s`) |
|---|---|---|
| `smoke` | 8 | BENCH-00 · 01 `puzzleA_run` · 01 `puzzleA_run_closed`(D-134 Q-K-5) · 02 `hub_robo_factory` · 03 `worldmap` · 04 `menu` · 05 `transition_<첫 월드>` · 08 `boot_real` — 모두 워밍업 1 s + 창 5 s, low, 실사용, 전체 화면 |
| `p7` | 140 | **① BENCH-01 · ④ BENCH-09 줄은 카드 열림 · 닫힘 두 줄 — 112 + 28(4.7 · 4.8절, D-134 Q-K-4 — ② ③ ⑧은 열림만)**. ① 01 · 02 · 03 · 04 실사용 5(20) + 여유 3(12, 품질 기본 배율 = low 0.75) ② 01 · 02 여유 배율 1.0 · 0.5 × 3(12 — 0.75 점은 ①) ③ 01 · 02 medium 여유 3(6) ④ BENCH-09 A · B × low · medium × 5(20 — 여유) ⑤ BENCH-05 네 월드 × 5(20) ⑥ BENCH-08 냉 5 · 온 5(10 — 냉 = 새 사용자 폴더 `home_cold_r<r>`, 온 = 같은 폴더 바로 다음) ⑦ P6 `ui` · `status` × 3(6, 1280×720 창) ⑧ 01 · 02 1280×720 창 실사용 3(6). 반복 r마다 설정을 번갈아(MC-4) |
| `soak` | 1 | BENCH-06 `soak`(실행기 인수 `--soak-s=N`, 기본 7200 · 시간 제한 N + 600 s — 4.9절). `--soak-pass stages`(ps1 `-SoakPass stages`)면 대신 `soak_stages` 1번(`--soak-pass=stages` · 4200 s) |
| `compat` | 14 | r ≤ 3마다 `opengl3_angle` · `opengl3` 번갈아 01 · 02 실사용(12) + 끝에 08 한 번씩(2, 워밍업 1 + 창 5) |

- 결과 이름 = `<YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>`(같은 이름이 있으면 `-2`, `-3` …). 결과 폴더 = `{plan.json, summary.txt, rd_result.txt, runs/<stamp>/…}`, ps1은 `<이름>.zip`도.
- 끝 요약 줄(세션은 이 줄만 읽는다):
  `RD_RESULT: plan= name= runs= completed= failed= skipped= timeout= missing= load_failed= driver= gpu_timer=yes|no|mixed|none rss=ok|empty:n footprint=ok|empty:n drawn=ok|short:n errors= home=isolated|shared|mixed|none userdir=<이름들> card=ok|wrong:n|none zip= check=ok|<까닭,…>`
  (sh는 `zip=-`). check 까닭 = `failed` · `skipped` · `missing` · `driver`(compat 밖에서 opengl3이 아님) · `rss` · `footprint` · `drawn` · `home` · `userdir` · `card`(`userdir` · `card` = D-134, 4.8절).
- 실행기 끝 줄: `BOKO_BENCH RESULT: <ST> bench= rep= file= written= frames= fps_avg= gpu_timer=supported|unsupported drawn=<n> driver=<name> userdir=<이름> [card=<요청>:<open|shut>]` — 런처는 이 줄만 읽는다.

## 4. 구현 요지

### 4.1 실행기

- BENCH-04 `menu`: 메인 메뉴를 띄운 뒤 업적 토스트를 정산하고(`settle_achievements` — 처음 실행에 토스트 10개가 쌓여 측정 창을 덮었다) 준비. stats로 토스트 수 · 화면을 남긴다.
- BENCH-02 + 월드: 실제 월드 허브(`robo_factory`)를 9점 경로로 돌린다(바퀴 · 닿은 점 · 막혀 건너뛴 점 · 종 그려짐 · 주운 종 · 복구 수 기록). 옛 시험 허브는 `--world` 없이 그대로(A/B 기준).
- BENCH-06: `bench_soak.tscn`(P7-L). 실행기는 사용자 인수를 그대로 장면에 두고(장면이 `OS.get_cmdline_user_args()`를 스스로 읽음), 준비 상한은 장면 `bench_ready_max_s()`, 결과 최상위 `soak` = `bench_soak()`(4.9절).
- `--redraw-counters`: CanvasItem 다시 그리기 · 크기 바뀜을 1 s마다 세어 `content_stats.redraw` 위 N개 — **진단 전용**(측정 비용이 있어 판정 묶음에서 뺀다).

### 4.2 맥 · 리눅스 런처

- `run_matrix.sh --plan smoke|p7|soak|compat` + `--p7-window`(기본 `fs` = 전체 화면) · `--p7-small-window` · `--p7-p6-window` · `--p7-sweep` · `--hub-world` · `--soak-s` · `--soak-laps` · `--soak-pass` · `--drivers` · `--redraw-counters` · `--screenshots`. 옛 계획 개수 그대로(p2 146 · p3 192 · p4 5 · p5 66 · p6 25 — 시험으로 확인).
- 커밋 7자리 = `--project` git → 실행 파일 옆 `build_info.json` → `unknown`.

### 4.3 Windows 런처 `run_bench.ps1`

- 새 인수: `-Plan smoke|p7|soak|compat` · `-Window` · `-SmallWindow` · `-P6Window` · `-HubWorld` · `-SoakS` · `-SoakLaps` · `-SoakPass` · `-Drivers` · `-PauseS` · `-RecordModel` · `-Screenshots` · `-RedrawCounters` · `-KeepHome` · `-DryRun`. 옛 계획(`all` · `p2`~`p5`) 그대로.
- 계획 줄은 `run_matrix.sh`와 **같은 꼴**(DryRun 출력이 sh dry-run과 바이트까지 같음 — 6.4절).
- `Get-DeviceInfo`: 제조사 · 모델은 `-RecordModel`일 때만(`model_recorded`). OS 배율 = HKCU AppliedDPI(`os_scale_percent`).
- `Wait-Conditions`: 주기 = `-McPollS`(10 s) − 그 반복에 걸린 시간(잰 10 s CPU 표본 포함) — v0.6.0 §2.3 MC 10 s.
- 사용자 폴더 격리: 실행마다 자식 프로세스 `APPDATA` = `<exe 폴더>\bench_home\<결과 이름>\<home>`(냉 = 새 폴더). 계획이 끝나면 지운다(`-KeepHome`이면 남김). **Windows Godot이 APPDATA를 따른다는 것은 추정** — smoke `home=`으로 확인(9절 결정 요청).
- 옛 ps1 결함 둘(아래 N-K-9 · N-K-10)을 고쳤다.

### 4.4 묶음 · 요약

- `build_windows_bench.sh`: .cmd 넷 · `읽어주세요.txt`(smoke → `check=ok` 확인 → p7 → soak/compat → zip 보내기. 옛 계획은 부탁할 때만). `bash -n` 통과. **빌드는 돌리지 않았다**(단계 1.5).
- `summarize_bench.py`: 장면 이름(월드 허브 · 옛 시험 허브 "A/B 기준" · 메뉴 · soak · `[driver]`) · redraw 진단 표 · 장면별 배율 스윕 · footprint 표.

### 4.5 지시서 · HOWTO

- `RD_SESSION_GUIDE.md` v0.2: 1-6 격리 · 2절 zip 이름 꼴(크기 · SHA · 커밋 = `[단계 1.5 — Queen]`으로 남김) · 3절 `-RecordModel` · 4절 명령 · `-DryRun` · `RD_RESULT` 칸 표 · 멈춤 조건 ↔ check 까닭 · 5절 112번 구성 · 배경 실행 · .cmd 대안 · 6절 soak · 7절 compat · `-Screenshots` · 8절 결과 폴더 · RS-1~3.
- `WINDOWS_BENCH_HOWTO.md`: 맨 위 = "사람이 직접 · USB" 판(Q-S-9), 개발자 절에 P7-K 요약.

### 4.6 D-131 `footprint_kib`(PERFORMANCE_PLAN 0.6.1)

| 곳 | 어떻게 |
|---|---|
| `run_bench.sh`(→ `run_matrix.sh`도 이것을 부른다) | `rss.csv` = `t_s,rss_kib,footprint_kib`. macOS `footprint -f bytes -p <pid>`의 `Footprint: <n> B` → KiB · Linux `/proc/<pid>/status` `RssAnon + VmSwap`. 기본 **1 s마다**(`--footprint-every-s N`이면 N s마다 — 그 사이 줄은 빈 칸). 못 읽으면 빈 칸, 측정은 계속, 다음 표본에서 다시 |
| `run_bench.ps1` | `rss.csv` = `t_s,rss_kib,peak_kib,footprint_kib` — `(Get-Process).PrivateMemorySize64 / 1KB`, 1 s마다(같은 `$p` 객체 — `Refresh()` 뒤). 못 읽거나 0이면 빈 칸 |
| `RD_RESULT` (sh · ps1) | `footprint=ok|empty:<n>` — 실행의 footprint 칸이 모두 비면 1 · check 까닭 `footprint` |
| `summarize_bench.py` | 실행마다 `footprint_peak_mib`(없으면 None — 0으로 적지 않음) · 설정마다 중앙값 (최소–최대, n) · `runs_reduced.json` `outer.footprint_kib` · tables.md "메모리 — RSS · footprint 최대" 표 |
| 시험 | `test_bench_launcher.gd` `test_rss_csv_has_footprint_column`(열 머리 · 줄마다 세 칸 · 셋째 칸 = 빈 칸 또는 양의 정수 · 첫 표본은 채움 · 기본 = 모든 줄, `--footprint-every-s 5` = 2 s 실행에 1칸) · `test_bench_launcher_p7.gd` RD_RESULT `footprint=ok` · summarize `footprint_peak_mib > 0` · 표 머리 |
| 지시서 | 4절 끝 요약 줄 예 · 칸 표 · 멈춤 조건 "footprint 칸이 비어 있다" · 변경 이력 |

- `footprint` 비용(맥, 참고 — 다른 작업 부하 중): Godot 실행기 프로세스에 한 번 0.02 s(real). 대상 프로세스를 멈추게 하는지 본 시험 — 6초 바쁜 루프(200 MB 쥠)의 가장 긴 틈: footprint 없이 11.2 ms · 0.4 s마다 10번 부를 때 10.9 ms(3 ms 넘는 틈 1 → 2개). 멈춤은 보이지 않았다.
- **처음엔 macOS 기본을 15 s로 했다가 1 s로 바꿨다**(N-K-14): 창 smoke 리허설(6.6절 첫 회)에서 15 s 간격이면 10 s 안팎 실행은 시작 순간(t≈0) 한 점만 읽혀 footprint 최대가 8.6~8.8 MiB(같은 실행 RSS 최대 377~642 MiB)로 나왔다 — 값이 틀린 채 `footprint=ok`가 된다. 26 s짜리 BENCH-05만 두 점(최대 460 MiB). 정본 "1 s(macOS는 15 s까지 허용)"의 1 s 쪽.

### 4.7 Q-O1-1 퍼즐 "카드 닫힘"(Queen 결정 — P7-O1 BUG-0090 원인)

| 곳 | 어떻게 |
|---|---|
| `bench_puzzle.gd` | `--card=open|closed`(그 밖 값 = ABORTED `unknown card`). 퍼즐 길을 열기 전에 이 스테이지 팔레트 블록을 저장 `ui_state.seen_blocks`에서 뺀다(벤치 저장 루트 `user://bench/puzzle/`만 — 앞선 closed 실행이 "본 블록"을 남겨도 open 실행에서 카드가 사라지지 않게). 화면이 뜬 뒤 카드가 뜨기를 기다리고(최대 240틀), closed면 `screen.new_block_card.ok_button().pressed.emit()` — 「알았어!」를 누른 것과 같은 처리 길(`NewBlockCard.close` → 본 블록 기록 → `closed` → 편집기 `welcome_blocks`(팔레트로 날아가기 · "NEW" 리본) → `start_tutorial`) — 그 뒤 겹창(`has_blocking_overlay`)이 없어지기를 기다린다. 그다음 실행 중이면 「실행」. 카드가 안 닫히면 실패(측정하지 않음) |
| 결과 | `content_stats.card` · `card_open_at_ready`(측정 직전 카드가 떠 있나) · `card_blocks`(21) · `card_close`(`shown` · `frames_to_show` · `closed_by` = `ok_button` · `frames_to_close` · `overlay_after_close`) · `seen_blocks_reset` |
| 런처 sh | `run_bench.sh --card open|closed`(closed면 종류 조각 끝 `_closed` · 실행기 인수 `--card=closed`, open이면 인수 없음 — 옛 실행 인수 그대로). `run_matrix.sh --p7-cards`(기본 `"open closed"`) — p7의 BENCH-01 · 09 줄(① ② ③ ④ ⑧)마다 open 바로 뒤 같은 설정의 closed. p7 = 112 + 40 = **152번**(`--p7-cards open`이면 옛 112번). `plan.json` `puzzle_cards` · `card_note` |
| 런처 ps1 | `-Cards`(기본 `"open,closed"`) · 종류 `^puzzle([AB])_(run|edit)(_closed)?$` → `--card=closed`. DryRun 계획 줄이 sh와 바이트까지 같음(152 · open만 112 · closed만 112) |
| `summarize_bench.py` | `TAG_RE`에 `(?:_closed)?` → 장면 키 `puzzle:<A|B>:<run|edit>_closed`(따로 묶임 · 이름 "· 카드 닫힘" · PT-AB 짝도 같은 카드끼리 — 구간 이름 "실행 중 · 카드 닫힘"). 결과의 `card_open_at_ready`가 설정과 다르면 점검 칸 "카드 상태 다름 k/n(열림|닫힘이어야 함)" |
| 지시서 · HOWTO · 읽어주세요 · .cmd | p7 152번 · 약 3~4.5 h(추정) · "카드가 떴다가 저절로 닫히는 것이 정상" |

- smoke · compat에는 closed 줄을 넣지 않았다(지시 = p7). 시간: 더한 40번 × (덧붙는 26 s + 워밍업 3 + 창 30 s) ≈ **약 40분 더**(M4 셈 — 6.6절) → p7 M4 셈 약 2.5 h, 정본 추정 2.5~3.5 h → 약 3~4.5 h로 적었다.
- **D-134로 바뀜(4.8절)**: closed는 ① ④만(28줄 — 140번), smoke에 closed 1번(8번), 시간 약 3~4 h.

### 4.8 D-134 — 카드 줄 줄임 · smoke 8 · 벤치 사용자 폴더 `BoKo_bench`

| 곳 | 어떻게 |
|---|---|
| 계획(sh · ps1) | p7: ② 스윕 · ③ medium · ⑧ 작은 창 BENCH-01은 `p7`(열림만), ① 실사용 · 여유 BENCH-01과 ④ BENCH-09만 카드마다 — 112 + 28 = **140번**(`--p7-cards open`/`closed` = 112). smoke: BENCH-01 열림 바로 뒤 `puzzleA_run_closed` 1번 — **8번**. `plan.json` smoke `puzzle_cards` = `["open", "closed"]`, p7 `card_note`에 "sweep · medium · small window rows: open only" |
| `build_windows_bench.sh` | `write_override`(Windows zip · 맥 `macos-local` 공용)가 `[application]`에 `config/use_custom_user_dir=true` · `config/custom_user_dir_name="BoKo_bench"`를 더 쓴다(제품 `project.godot` = `BoKo`). 읽어주세요 문구 · p7 시간 약 3~4시간 |
| `bench_runner.gd` | 결과 JSON `user_dir` = `user_dir_info(OS.get_user_data_dir())` → {`name` = 마지막 조각, `path` = 앞부분을 `%APPDATA%` · `$XDG_DATA_HOME` · `~`(HOME · USERPROFILE)로 바꾼 경로}. 끝 줄 끝에 `userdir=<name>` + 퍼즐 벤치만 `card=<요청>:<open|shut>`(`card_token(content_stats)`) |
| 런처 sh · ps1 | 끝 줄에서 `userdir=` · `card=` 읽음(완료된 실행만). 끝 요약 줄에 `userdir=<이름들>`(쉼표) · `card=ok|wrong:<n>|none`을 `home=` 뒤에. `check` 까닭에 `userdir`(이름이 `BoKo_bench` 하나가 아님) · `card`(`open:open` · `closed:shut` 밖). 격리 확인(`home=`)은 격리 폴더 안 `BoKo_bench` 또는 `BoKo` |
| 지시서 v0.4 · HOWTO | 1-6 두 겹(① override · ② APPDATA) · 4절 smoke 8 · 칸 표 `userdir` · `card` · 멈춤 조건 둘(`userdir` · **카드 닫힘 실행이 카드를 실제로 닫지 못함 → `card`**) · 5절 140번 · ① ④만 · 약 3~4 h. HOWTO 계획 표 · 끝 요약 줄 꼴 · 사용자 폴더 1차/둘째 · 지울 때 `%APPDATA%\BoKo_bench` 안내 |

- 시간: 카드 닫힘 28번 × 약 1분(4.7절 셈) ≈ 약 30분 더 → p7 M4 셈 약 2.3 h, 지시서 · HOWTO는 정본 추정 2.5~3.5 h + 30분 ≈ **약 3~4 h**. smoke는 1번(약 30 s) 더.
- **맥 실측(Q-K-1)**: 6.9절. 이 worktree에는 공식 릴리스 템플릿이 없어(내려받기 = 네트워크 금지) `--export-pack bench_macos`로 만든 PCK + `write_override`가 쓴 `override.cfg`를 같은 폴더에 두고 에디터 실행 파일 `--main-pack`으로 돌렸다(엔진은 `--main-pack` PCK 폴더의 `override.cfg`를 읽는다 — 실행 파일 옆 `override.cfg`와 같은 설정 덮어쓰기 길). `user://` = `~/Library/Application Support/BoKo_bench`, 대조(이름 줄을 뺀 옛 `override.cfg`) = `…/BoKo`. **된다 → 1차 방법으로 삼고 지시서에 그렇게 적었다**(APPDATA는 둘째 안전장치 · `home=shared` 멈춤 그대로 — N-K-21).

### 4.9 BENCH-06 연결 — P7-L 진입 꼴(`PHASE7_NOTES_L.md` 0절)

| 곳 | 어떻게 |
|---|---|
| `run_matrix.sh` | `--soak-minutes` → `--soak-s <초>`(기본 7200) · `--soak-laps <n>`(주면만) · `--soak-pass laps|stages`(기본 laps). soak 줄 실행기 인수 = `--soak-s=<초>`(+ `--soak-laps=<n>`), 시간 제한 = soak_s + 600. `stages`면 줄 `BENCH-06 soak_stages` · 인수 `--soak-pass=stages` · 4200 s. `plan.json` `soak_minutes` → `soak_s` · `soak_laps` · `soak_pass`. 잘못된 값은 exit 2 |
| `run_bench.sh` | `--bench-args`에 `--soak-pass=stages`가 있으면 종류 조각 `soak_stages` · 시간 제한 4200(그 밖의 BENCH-06은 그대로 `soak` · 7800) |
| `run_bench.ps1` | `-SoakMinutes` → `-SoakS`(7200) · `-SoakLaps`(0 = 안 넘김) · `-SoakPass laps|stages` — sh와 같은 줄 · 같은 인수 · 같은 시간 제한. 끝 알림 시간 `약 (soak_s/60 + 10)분`, stages = "최대 약 70분" |
| `bench_runner.gd` | 고칠 것 없음 — `--bench=BENCH-06` = `SOAK_SCENE`, `SCENE_BENCHES`에 BENCH-06, 준비 상한 = 장면 `bench_ready_max_s()`(soak_s + 540 + 180), 결과 `soak` = `bench_soak()`가 이미 있었다. 사용자 인수는 `parse_args`가 `soak_s` · `soak_pass`로도 넘기지만 장면은 명령 줄을 스스로 읽는다 |
| `summarize_bench.py` | 실행 이름 종류 `soak_stages`를 앎(장면 키 `soak_stages`, 이름 "BENCH-06 44스테이지 메모리 패스(실제 — PT-02)" — soak 바퀴와 따로 묶음). 판정은 하지 않음(`judge_perf.py pt05`가 결과 JSON `soak.mode`로 가름 — 이름에 기대지 않음) |
| 지시서 v0.5 · HOWTO · `run_bench_soak.cmd` | 6절 `--soak-s=7200` · `-SoakS` · `-SoakLaps`는 시험용 · 스테이지 패스는 부탁받은 때만. HOWTO 계획 표 인수 |

## 5. 정본과 다르게 한 곳 · 내가 정한 것 (N-K)

| # | 무엇 | 까닭 |
|---|---|---|
| N-K-1 | BENCH-04 메뉴: 준비 전에 업적 토스트를 정산한다 | 새 사용자 폴더 첫 실행에 토스트 10개가 측정 창을 덮었다 — 메뉴 비용이 아니라 토스트 비용을 재게 됨 |
| N-K-2 | BENCH-08(부팅)은 토스트 정산 없음 | 부팅 비용에 첫 실행 토스트도 들어가는 것이 아이가 겪는 그대로 |
| N-K-3 | p7 ② 배율 스윕 = 1.0 · 0.5만 더 돈다(0.75 점 = ① 여유 — low 품질 기본 배율) | 같은 설정을 두 번 돌리지 않으려고. 실행 수 계약(112)과 맞음 |
| N-K-4 | p7 ④ BENCH-09 A · B는 **여유 측정만** 5회 | PT-AB 판정 값이 여유 Δ(§8). 실사용까지 돌면 +20회 |
| N-K-5 | "기기 기본 해상도가 1920×1080보다 크면 1920×1080 전체 화면도"(§3.2)는 자동 행으로 만들지 않았다 — `-Window 1920x1080`(sh `--p7-window 1920x1080`)으로 p7을 한 번 더 | 기본 해상도를 런처가 미리 알 수 없고, 112번에 또 붙이면 시간이 두 배 |
| N-K-6 | `--redraw-counters` 결과의 칸 이름 `top_resized`(정본 7.2절에 칸 이름 없음) | 크기 바뀜이 많은 노드 목록 — 7.2절에 적어 달라(7절 변경 요청) |
| N-K-7 | 실행기가 `--render-scale`을 BoardFrame 3D 배율에도 다시 적용(`quality_applied.board_render_scale`) | 퍼즐 장면이 준비 때 품질 기본 배율로 덮어써서 스윕이 무효였다 |
| N-K-8 | smoke BENCH-05는 워밍업 1 + 창 5 s(대본 한 바퀴를 끝까지 보장하지 않음) | smoke는 "뜨고 끝나는지"만 본다. 한 바퀴 전체는 p7 ⑤ |
| N-K-9 | 옛 `run_bench.ps1` 결함: 계획 목록 변수 `$plan`이 PowerShell에서 매개변수 `$Plan`과 같은 변수라(대소문자 무시) `[string]` 제약에 List가 들어가 빈 문자열 → **어떤 계획이든 "-Plan 은 all, p2, p3, p4, p5 중 하나예요."로 끝났다** | 컨테이너에서 옛 파일로 재현(`-Plan p2 -Quick`). `$runPlan`으로 고침 → 같은 명령 4번 모두 COMPLETED(6.4절). P6까지 Windows에서 이 ps1이 실제로 돈 적이 없다는 뜻(추정) |
| N-K-10 | ps1 인수 붙음 결함(이번 손질 중 생긴 것 — 컨테이너에서 찾음): if 식이 원소 하나 배열을 문자열로 풀어 `--fullscreen--` · `--device-class=low--world=…` | `[string[]]` 제약으로 고침 → 인수가 모두 따로(6.4절) |
| N-K-11 | 사용자 폴더 격리는 `APPDATA`를 바꿔 자식에게 물려준다 | Windows Godot `user://` = `%APPDATA%\Godot\app_userdata\…` 또는 프로젝트 설정의 사용자 폴더 이름 — **추정**. smoke `home=isolated`가 그 확인 |
| N-K-12 | ~~BENCH-06은 등록만 — 인수 이름은 L 병합 뒤 확인~~ → **L 0절대로 맞춤**(4.9절): `--soak-minutes`(분)는 없앴고 별칭도 두지 않았다 | 장면이 읽는 이름은 `--soak-s`뿐이라 분 인수를 남기면 조용히 무시된다(기본 7200 s로 돎). 아직 기기에서 돈 적이 없어 옛 이름을 쓰는 곳이 없다 |
| N-K-23 | 44스테이지 메모리 패스 = 같은 계획 `soak` + `--soak-pass stages`(ps1 `-SoakPass stages`) — 새 계획 이름을 만들지 않음 | L 변경 요청 3의 두 안 중 런처 인수 쪽. 계획 넷(smoke · p7 · soak · compat)과 `.cmd` 넷을 그대로 둔다. 실행 이름 조각 `soak_stages`(요약 도구가 soak 바퀴와 따로 묶음), 실행기 인수는 `--soak-pass=stages` 하나(길이 인수 안 넘김), 시간 제한 4200 s(장면 상한 3600 + 600 — 바퀴와 같은 여유) |
| N-K-24 | `--soak-laps`(ps1 `-SoakLaps`)는 줬을 때만 `--soak-laps=`로 넘김 | 장면 기본 20바퀴가 계약(7.1절 `min_laps` 20). 짧은 시험 운전에서만 줄인다 |
| N-K-13 | 맥 창 smoke 리허설은 1280×720 창(전체 화면 아님) | 사용자가 이 Mac을 쓰고 있어 전체 화면이 방해 — 결과 값은 참고 |
| N-K-15 | 카드 닫기 = 단추의 `pressed` 신호를 낸다(마우스 · 키 입력 사건을 꾸며 넣지 않음) | 통합 시험(`test_break_reminder.gd`)과 같은 길 — 단추가 누름을 받으면 내는 신호라 그 뒤 처리(`close` → 본 블록 → 편집기)가 아이 클릭과 같다. 입력 사건은 창 · 초점 · 좌표에 기대 기기마다 흔들린다 |
| N-K-16 | open · closed 모두 화면을 열기 전에 그 스테이지 블록을 "본 블록"에서 뺀다 | closed 실행이 저장에 "본 블록"을 남기면(저장이 디스크에 쓰이면) 다음 open 실행에 카드가 안 떠 옛 값과 이어지지 않는다. 벤치 저장 루트만(MC-7) |
| N-K-17 | ~~② 배율 스윕 · ③ medium · ⑧ 작은 창의 BENCH-01도 closed를 돈다~~ → **D-134 Q-K-4로 ① ④만**(140번) | 처음엔 지시 글자 그대로 했고, Queen이 Q-K-4를 받아들임 |
| N-K-18 | smoke "카드를 실제로 닫았는지" 확인을 끝 요약 줄 칸 `card=ok|wrong:<n>|none`으로 | 세션은 끝 줄만 읽고 결과 JSON을 열지 않는다(지시서 4절). 실행기가 `content_stats.card` · `card_open_at_ready`를 끝 줄 `card=<요청>:<open|shut>`로 옮기고 런처가 센다. 열림 실행인데 카드가 없던 것도 `wrong`(옛 값과 이어지지 않음). `check` 까닭 `card` |
| N-K-19 | 사용자 폴더 1차 방법 확인도 끝 줄 칸 `userdir=`(실행기 끝 줄 `userdir=<OS.get_user_data_dir() 마지막 조각>`) — `BoKo_bench`가 아니면 `check=userdir` | Windows에서 override가 먹었는지 첫 smoke에서 바로 보게. 경로 대신 이름만(공개 저장소) |
| N-K-20 | 결과 JSON `user_dir` = {`name`, `path`} — `path` 앞부분을 `%APPDATA%` · `$XDG_DATA_HOME` · `~`(HOME · USERPROFILE)로 바꿈 | Queen 제안 "`OS.get_user_data_dir()`를 결과에" 그대로면 사용자 이름이 담긴 절대 경로가 공개 zip에 남는다 |
| N-K-21 | `home=shared`면 멈추는 규칙은 1차 방법이 된 뒤에도 그대로 | 아이 저장은 ①로 안전해도, `APPDATA`가 안 먹으면 냉시작(BENCH-08 cold)이 새 폴더가 아니어서 측정이 무효. Q-K-6 → Queen: 유지 |
| N-K-22 | 격리 확인(`home=`)은 `BoKo_bench` · `BoKo` 폴더 둘 다 셈 | 옛 빌드(override에 이름 줄 없음)로 돌려도 격리 판정은 그대로 — 이름 문제는 `userdir`가 따로 잡는다 |
| N-K-14 | footprint 기본 간격 = 모든 OS 1 s(macOS도 — 정본은 15 s까지 허용) · Windows PrivateMemorySize64 > 0만 채움 | 15 s면 짧은 실행이 시작 순간 한 점만 읽혀 최대가 틀어졌다(4.6절) · 한 번 0.02 s · 대상 멈춤 안 보임. 0은 읽기 실패로 본다 |

## 6. 실제로 돌린 명령과 결과

### 6.1 dry-run 개수(맥)

- `tests/performance/launcher/run_matrix.sh --plan <p> --dry-run` → smoke 7 · p7 112 · soak 1 · compat 14 · 옛 p2 146 · p3 192 · p4 5 · p5 66 · p6 25(시험 `test_p7_plans_have_the_contract_counts_and_old_plans_stay`로도).

### 6.2 맥 리허설(M4 개발 머신 — 기준 기기 아님, 값은 참고)

- **headless smoke**: `run_matrix.sh --exe <godot 4.7.2 편집기> --project . --plan smoke --p7-window headless --out build/scratch/K/smoke_headless …`
  - 첫 시도: 다른 worktree 작업의 Godot 프로세스 때문에 MC-1 → 7개 모두 SKIPPED, 끝 줄 `check=skipped`(멈춤 조건이 동작함을 확인).
  - 프로세스 목록 주입(`--process-list-file` 빈 목록 — **MC-1을 일부러 비운 것**)으로 다시: `RD_RESULT: plan=smoke name=smoke_headless runs=7 completed=7 failed=0 skipped=0 timeout=0 missing=0 load_failed=7 driver=opengl3 gpu_timer=no rss=ok drawn=short:7 errors=0 home=isolated zip=- check=drawn`(footprint 열을 넣기 전 실행). `drawn=short` = headless라 그리지 않음 — 예상대로.
  - 결과 `runs` 크기 5.7 MB(실행마다 0.3~1.7 MB). `summarize_bench.py`: 장면 이름 · §10.2 BENCH-04 "측정(실제 장면)" 정상, Traceback 없음.
- **창 smoke(1280×720)**: 첫 시도는 BENCH-00이 MC-1 대기(다른 worktree들의 gdUnit Godot 6개)로 4분 넘게 멈춰 있어 내가 끊었다(폴더 = `build/scratch/K/smoke_win_aborted_mc1` — device.json만). 다시 돌린 결과는 6.6절.

### 6.3 시험(headless GdUnit — 격리 HOME `build/scratch/K/home`)

- `test_bench_launcher_p7.gd` 4/4 PASS(footprint 단언을 넣기 전). `test_bench_launcher.gd` + `test_summarize_bench.gd` 15 cases 0 failures(footprint 시험을 넣기 전).
- footprint 뒤 다시 돌린 결과는 6.6절.

### 6.4 ps1 — 홈랩 Docker 샌드박스(**Linux 컨테이너 PowerShell 7.4.2 — Windows에서 돈 것이 아니다**)

- 컨테이너 `sbx-boko-pwsh`(`--label sandbox=claude --memory 2g --cpus 2`, 이미지 `mcr.microsoft.com/powershell:latest`, 바인드 마운트 없음 — `docker cp`). 끝나면 `docker rm -f`(두 번 모두). 이미지는 라벨이 없어 지우지 않았다. 다른 프로젝트 샌드박스 컨테이너는 건드리지 않았다.
- 파서: `[System.Management.Automation.Language.Parser]::ParseFile` — 새 파일 · 옛 파일 모두 errors=0.
- `-DryRun` 넷: smoke 7 · p7 112 · soak 1 · compat 14 — 계획 줄이 `run_matrix.sh --dry-run`과 **바이트까지 같음**(`diff`).
- 가짜 실행(스텁 — 6.7절):
  - smoke → `check=ok home=isolated`, zip 69 항목, `bench_home` 지워짐.
  - compat `-RecordModel -RedrawCounters -KeepHome` → `driver=opengl3_angle,opengl3 check=ok`, 모델 기록됨, `bench_home` 남음.
  - 두 번째 smoke → 이름 끝 `-2`. BENCH-04 크래시 가짜 → `completed=6 failed=1 errors=1 check=failed`. soak → `--soak-minutes=1`.
  - 옛 파일 `-Plan p2 -Quick` → "-Plan 은 … 중 하나예요."로 끝(N-K-9 재현). 새 파일 같은 명령 → 4번 COMPLETED.
- footprint 뒤(새 컨테이너): 파서 errors=0 · DryRun 넷 계획 줄 다시 같음 · 가짜 smoke `RD_RESULT: … rss=ok footprint=ok drawn=ok errors=0 home=isolated … check=ok`, `rss.csv` 머리 `t_s,rss_kib,peak_kib,footprint_kib`, 줄 예 `0.00,3868,3868,436`(Linux .NET의 PrivateMemorySize64 — Windows 값의 뜻과 같다고 보지 않는다).

### 6.5 D-131 확인(맥)

- `footprint -f bytes -p <pid>` 출력 꼴 `… Footprint: 183059584 B (16384 bytes per page)` 확인 · 걸린 시간 0.02 s · 대상 멈춤 시험(4.6절).

### 6.6 footprint 뒤 시험 · 창 리허설

- 시험(`tools/ci/run_tests.sh --add` 5개 묶음 — `test_bench_launcher` · `test_bench_launcher_p7` · `test_summarize_bench` · `test_bench_runner_p7` · `test_bench_runner_smoke`):
  첫 실행 30 cases 중 `test_smoke_session_name_folder_and_rd_result` 1개 실패 — 결과 이름이 `…_abcdef1-4`였다. 원인 = 앞선 실행이 남긴 폴더:
  `SubprocessRunner.remove_tree`가 숨은 폴더(격리 HOME의 `.config` · `.local`)를 못 지워(`DirAccess.get_directories_at`은 숨은 폴더를 뺀다) 세션 폴더가 남았다.
  내 시험 파일에서 `rm -rf`(시험 폴더 밑만)로 지우게 고쳤다 → 같은 묶음을 두 번 잇달아 돌려 8 cases 0 failures(두 번째도 이름 `-2` 없이 맞음).
  나머지 26 cases(런처 9 — footprint 시험 포함 · summarize 7 · 실행기 P7 3 · 실행기 smoke 7) 0 failures. 공용 도우미 고침은 7절 변경 요청 6.
- footprint 기본 1 s로 바꾼 뒤(N-K-14) 런처 · summarize 묶음 다시: `test_bench_launcher` 9 · `test_bench_launcher_p7` 4 · `test_summarize_bench` 7 = 20 cases 0 failures.
- 리눅스 `/proc/<pid>/status` 읽기는 **리눅스에서 돌리지 않았다** — 같은 awk 식을 예시 status 글(RssAnon 250000 + VmSwap 1234 → 251234 · RssAnon 없음 → 빈 칸)로만 확인.
- **창 smoke 리허설(1280×720 창, 프로세스 목록 주입 · `--mc-wait 0` — 다른 worktree 작업 부하 중이라 값은 참고)**:
  `run_matrix.sh --exe <godot 4.7.2> --project . --plan smoke --p7-window 1280x720 --device-id M4-DEV --device-class ref_dev --process-list-file <빈 목록> --mc-wait 0 --out build/scratch/K/smoke_win3`
  - 첫 회(`smoke_win2`, footprint 15 s 간격): `RD_RESULT … completed=7 … load_failed=7 … rss=ok footprint=ok drawn=ok errors=0 home=isolated zip=- check=ok` —
    그러나 footprint 최대가 틀렸다(4.6절) · 로그에 `line 418: @]}: command not found` · `syntax error near unexpected token 'done'` 두 줄 = **실행 중에 내가
    `run_bench.sh`를 고쳐** 돌고 있던 bash가 밀린 위치를 읽은 것(1번째 실행 직후). 그래서 고친 뒤 다시 돌렸다.
  - 둘째 회(`smoke_win3`, 마지막 런처): 20:21:51 → 20:25:53 = **4분 2초**(실행 7번, 실행마다 MC-2 10 s 표본 + 쉼 10 s 포함, 대기 없음).
    `RD_RESULT: plan=smoke name=smoke_win3 runs=7 completed=7 failed=0 skipped=0 timeout=0 missing=0 load_failed=7 driver=opengl3 gpu_timer=no rss=ok footprint=ok drawn=ok errors=0 home=isolated zip=- check=ok`.
    오류 줄 0. 결과 폴더 0.66 MB(`runs` 0.38 MB — 실행마다 약 50~60 KB).
  - 실행별(표본 줄 수 = footprint 채운 줄 수): RSS 최대 / footprint 최대 MiB — BENCH-00 377 / 356 · 01 퍼즐 644 / 611 · 02 월드 허브 453 / 431 · 03 월드맵 426 / 408 ·
    04 메뉴 410 / 391 · 05 섬 오가기(25 s) 481 / 463 · 08 부팅 420 / 401. `summarize_bench.py` Traceback 0, 메모리 표에 footprint 열.
  - `load_failed=7` = MC-2(CPU ≤ 15 %)가 다른 작업 부하로 맞지 않음 — 예상대로 기록만.
- **p7 시간 셈(추정 — 돌리지 않음)**: 위 리허설에서 실행마다 덧붙는 시간 ≈ 26 s(조건 확인 10 s + 쉼 10 s + 뜨고 닫기). p7 = 112 × 26 s(약 49분) +
  워밍업 3 + 창 30 s × 76번(약 42분) + BENCH-05 20번(약 12분 — 한 바퀴 25~40 s 가정) + P6 6번 · 부팅 10번(약 6분) ≈ **1.8 h(M4, 조용할 때)**.
  기준 기기(저사양)는 뜨는 시간 · 조건 대기가 늘어 §2.4 "2.5~3.5 h"를 바꾸지 않았다(HOWTO는 "3~4시간"으로 넉넉히).

### 6.8 Q-O1-1 확인

- 실행기 직접(headless, 에디터 바이너리 — **값은 참고**): closed → `card_open_at_ready false · card_blocks 21 · card_close {shown, closed_by ok_button, frames_to_close 0, overlay_after_close false}`,
  이어서 같은 저장으로 open → `card_open_at_ready true · card_blocks 21`. 1 s 창 fps(headless — 그리지 않음) closed 6321 · open 1484.
- 창(M4 1280×720, 여유 측정, 워밍업 3 + 창 10 s, 다른 작업 부하 중 — `load_failed` · **참고**): `run_bench.sh … --card open|closed` → open p50 5.67 ms(149 fps) · closed p50 2.44 ms(284 fps).
  카드가 열린 화면이 퍼즐 프레임 비용을 두 배 넘게 만든다 — BUG-0090 원인 설명(P7-O1)과 같은 방향. 판정은 기준 기기에서.
- 시험: `test_bench_runner_p7.gd` `test_bench_01_card_closed_then_open_again`(closed → open 같은 저장 · 잘못된 값 ABORTED) — 4/4 PASS.
  `test_bench_launcher_p7.gd` 계획 수 152 · 범주별 수 · closed 40줄이 open 쌍 바로 뒤 · `--p7-cards open|closed` 112 · 잘못된 값 2 + `test_card_closed_runs_are_named_passed_and_summarized_apart`
  (이름 `_closed` · 인수 `--card=closed` · open은 인수 없음 · 요약 장면 키 · "카드 상태 다름") — 5/5 PASS. 기존 `test_bench_launcher` 9 · `test_summarize_bench` 7 PASS.
- ps1(홈랩 Docker 리눅스 컨테이너 — **Windows 아님**): 파서 errors=0 · DryRun 계획 줄 smoke 7 · p7 152 · soak 1 · compat 14가 sh와 같음 · `-Cards open` · `-Cards closed`도 같음 ·
  `-Cards half` → exit 2. 가짜 p7 전체(152번, 스텁) 1분 42초 → `RD_RESULT: plan=p7 … runs=152 completed=152 … footprint=ok … home=isolated … check=ok`, closed 실행 40개 ·
  `args.txt`에 `--card=closed`(open 실행에는 없음). 컨테이너는 지웠다.

### 6.9 D-134 확인

- 맥 Q-K-1(M4 · `--export-pack bench_macos` PCK 17,489,656 B — export.log 알려진 무해 줄 6 · `check-log` PASS · 격리 HOME):
  - 새 `override.cfg`(이름 줄 있음) + headless BENCH-00 → `BOKO_BENCH RESULT: COMPLETED … driver=opengl3 userdir=BoKo_bench`, 결과 `user_dir` =
    `{'name': 'BoKo_bench', 'path': '~/Library/Application Support/BoKo_bench'}`, 격리 HOME 안에 `Library/Application Support/BoKo_bench`만 생김.
  - 대조(옛 `override.cfg` — 이름 줄 없음) → `userdir=BoKo`, `…/Application Support/BoKo`만 생김. → **override.cfg의 `custom_user_dir_name`이 `user://`를 바꾼다**(맥 · 에디터 실행 파일 `--main-pack` 길).
  - 같은 대역(감싸개 `exec godot --main-pack <PCK>`)으로 `run_matrix.sh --plan smoke --p7-window 1280x720`(22:03:11 → 22:06:47): BENCH-00 · 03 · 04 · 08 COMPLETED(`userdir=BoKo_bench`),
    BENCH-01 열림 · 닫힘 · 02 · 05는 ABORTED — 모듈 4개가 `SECURITY_FORBIDDEN_FILE_TYPE`로 격리(에디터 실행 파일이 PCK의 내보낸 파일을 원본 트리처럼 보는 것으로 추정 — 대역 한계, 공식 템플릿에서는 확인 안 함).
    끝 줄 `RD_RESULT: plan=smoke name=smoke_ud runs=8 completed=4 failed=4 … home=isolated userdir=BoKo_bench card=none zip=- check=failed`.
  - 처음 대역(에디터 실행 파일을 복사해 이름만 바꿈)은 macOS가 띄우지 못했다(서명 깨짐 → 137, 다시 서명해도 `_dyld_start`에서 멈춤) — 그 길은 버렸다.
- 맥 창 smoke(에디터 실행 파일 `--project` — 카드 길 · 끝 줄 칸 확인, 부하 중 — **참고**, 22:07:06 → 22:11:35 = 4분 29초):
  `RD_RESULT: plan=smoke name=smoke_ed runs=8 completed=8 failed=0 skipped=0 timeout=0 missing=0 load_failed=8 driver=opengl3 gpu_timer=no rss=ok footprint=ok drawn=ok errors=0 home=isolated userdir=BoKo card=ok zip=- check=userdir`
  (에디터 실행이라 `userdir=BoKo` → `check=userdir`가 맞다). 끝 줄 `card=open:open` · `card=closed:shut`. 요약 도구 장면 `puzzle:A:run` · `puzzle:A:run_closed` 따로, "카드 상태 다름" 없음. 결과 폴더 0.66 MB.
- ps1(홈랩 Docker 리눅스 컨테이너 — **Windows 아님**, 새 컨테이너 · 끝나고 지움): 파서 errors=0 · DryRun 계획 줄 smoke 8 · p7 140 · soak 1 · compat 14 · `-Cards open` · `-Cards closed`(112)가 sh와 바이트까지 같음 ·
  smoke `plan.json` `puzzle_cards` = open · closed. 가짜 smoke → `… home=isolated userdir=BoKo_bench card=ok … check=ok`, `wrong_dir` + `card_stuck` 가짜 → `userdir=BoKo card=wrong:1 … check=userdir,card`,
  가짜 p7 → `runs=140 completed=140 … userdir=BoKo_bench card=ok … check=ok`, closed 실행 28개(BENCH-01 실사용 5 · 여유 3 + BENCH-09 20).
- 시험(`tools/ci/run_tests.sh --add` 5개 묶음 — D-134 반영 뒤): `test_bench_launcher` 9 · `test_bench_launcher_p7` 5(계획 수 smoke 8 · p7 140 · 범주별 수 ·
  closed 28줄이 ① ④에만 · 쌍 순서 · `--p7-cards open|closed` 112 + smoke 흐름 8번 · `userdir=BoKo_bench` · `card=ok` · 셋째 smoke `check=failed,userdir,card` +
  `user_dir_info` · `card_token`) · `test_summarize_bench` 7 · `test_bench_runner_p7` 4(끝 줄 `userdir=` · `card=closed:shut` · `card=open:open` · 결과 `user_dir` 경로가 `~` 등으로 시작) ·
  `test_bench_runner_smoke` 7 = **32 cases 실패 0**. R1 exit 0 `R1 ALL PASS` · R2 exit 0(out 되돌림) · 추출기 `PLANNED_TESTS RESULT: PASS total=665 r4=pass`.
  CI 전체(`--phase 6`)는 Queen 지시대로 BENCH-06 확인(L 병합) 뒤 한 번만 돌린다.

### 6.10 BENCH-06 연결 확인(L 병합 `603c819` 뒤)

- 맥 짧은 soak(M4 · 에디터 실행 파일 `--project` · 1280×720 창 · low · 격리 HOME · 다른 작업자 Godot이 도는 중 — **값은 참고**, 13:27:17 → 13:30:27 UTC = 3분 10초):
  `run_matrix.sh --exe <godot> --project <저장소> --plan soak --soak-s 120 --soak-laps 3 --p7-window 1280x720 --device-id M4-DEV --device-class ref_dev --process-list-file <빈 목록> --mc-wait 0`
  - 끝 줄 `RD_RESULT: plan=soak name=soak_mac runs=1 completed=1 failed=0 skipped=0 timeout=0 missing=0 load_failed=1 driver=opengl3 gpu_timer=no rss=ok footprint=ok drawn=ok errors=0 home=isolated userdir=BoKo card=none zip=- check=userdir`
    (에디터 실행이라 `userdir=BoKo` → `check=userdir`가 맞다 · `load_failed=1` = MC-2 부하 cpu 41 %).
  - 장면이 인수를 받음: `BOKO_MARK soak_start … soak_s=120 laps_min=3 worlds=4` → `soak_end laps=3 stopped=done duration_s=121`. 결과 `settings.content` = `scene:…/bench_soak.tscn`,
    최상위 `soak` = `{mode: laps, laps: 3, soak_s_requested: 120.0, laps_min: 3, stopped: done, duration_s: 121.8}`, 실행 폴더 `soak_checkpoints.jsonl` 3줄. `plan.json` `soak_s` 120 · `soak_laps` 3 · `soak_pass` laps · `timeout_s` 720.
  - **`rss.csv` `footprint_kib` 열이 참**: 146줄(1 s) 모두 값 있음(최대 596,465 KiB — 참고). 요약 도구 장면 행 "BENCH-06 장시간(실제)".
  - `judge_perf.py pt05 <세션>` → `PT05_RESULT: UNDECIDABLE device=ref_dev laps=3 leak=unknown stability=ok id=M4-DEV`(사유 `laps_short` — 3바퀴라 당연), L-5 footprint 출처 = `rss.csv:footprint_kib`(판정 도구가 이 열을 읽음).
  - 그 전에 실행기만 headless 1초 · 1바퀴(`--soak-s=1 --soak-laps=1`): COMPLETED, 28.8 s, 오류 줄 0.
- ps1(홈랩 Docker 리눅스 컨테이너 — **Windows 아님**, 새 컨테이너 · 끝나고 지움): 파서 errors=0 · DryRun smoke 8 · p7 140 · soak 1 · compat 14 · `-SoakPass stages` 1이 sh와 바이트까지 같음 ·
  `-SoakS 0` · `-SoakPass half` · `-SoakLaps -1` → exit 2. 가짜 `-SoakS 60 -SoakLaps 2` → 실행기 인수 `--soak-s=60` · `--soak-laps=2`, `plan.json` `soak_s` 60 · `soak_laps` 2 · `soak_pass` laps, `RD_RESULT … check=ok`.
  가짜 `-SoakPass stages` → 실행 `BENCH-06soak_stages-r1-real_use-fs-low` · 인수 `--soak-pass=stages`만 · `soak_pass` stages · `check=ok`(같은 날 둘째라 이름 끝 `-2`).
- 시험(5개 묶음): `test_bench_launcher` 9 · `test_bench_launcher_p7` 5(soak 잘못된 값 셋 exit 2 · dry 종류 `soak` / `soak_stages` · 가짜 soak `--soak-s=60` · `--soak-laps=2` · `--soak-pass` 없음 ·
  `plan.json` · `timeout_s` 660 · 스테이지 패스 `--soak-pass=stages`만 · `timeout_s` 4200 · 요약 표 "BENCH-06 44스테이지 메모리 패스" · `parse_args` `soak_s` · `soak_pass`) · `test_summarize_bench` 7 ·
  `test_bench_runner_p7` 5(새 `test_bench_06_soak_takes_launcher_arguments` — 실물 장면 1초 · 1바퀴: `soak_s=1 laps_min=1` 표시 · `soak` 칸 · 검사점 파일) · `test_bench_runner_smoke` 7 = **33 cases 실패 0**.

### 6.7 Mock · 스텁 목록

| 무엇 | 어디 | 대신하는 것 |
|---|---|---|
| 가짜 실행 파일(bash 스크립트) | `test_bench_launcher*.gd`(HOME에 `bench_launcher_p7`이 있을 때만 BoKo 폴더를 만들고, 옆에 `fail_menu`가 있으면 BENCH-04를 FAILED로) | 실제 BoKo 벤치 빌드 |
| 가짜 `BoKo_bench.exe`(bash) · `build_info.json`(커밋 `abcdef1…`) | Docker 컨테이너 | Windows 벤치 빌드 |
| `stub.ps1`(`Get-CimInstance` · `Start-Sleep` 가짜) | Docker 컨테이너 | Windows WMI · 실제 대기 |
| 프로세스 목록 주입 `--process-list-file`(빈 목록) | 맥 headless · 창 리허설 | MC-1(다른 작업의 Godot을 세지 않게) — 그래서 그 결과 값은 부하 중 참고 |
| 가짜 실행 파일의 `wrong_dir` · `card_stuck` 표시 파일(D-134) | `test_bench_launcher_p7.gd` · Docker 가짜 `BoKo_bench.exe` | override가 안 먹은 빌드(`userdir=BoKo`) · 닫혀야 할 카드가 열린 채(`card=closed:open`) |
| 에디터 실행 파일 + `--main-pack` 감싸개(scratch bash, 커밋 안 함) | 맥 Q-K-1 실측 · 대역 smoke(6.9절) | 맥 공식 템플릿 벤치 빌드(`macos-local`) — 사용자 폴더 계산은 같은 엔진 설정 길, 모듈 적재는 다름(6.9절) |

## 7. 변경 요청 (내 소유가 아닌 곳)

1. **PERFORMANCE_PLAN §7.2**(무엇) `content_stats.redraw` 칸(`total_redraw_per_s` · `total_resized_per_s` · `top` · `top_resized` · `nodes_counted`)과 BENCH-04 · 월드 허브 stats 칸 이름을 적어 달라. (왜) 판정 · 요약 도구가 읽는 칸인데 정본에 없다. (제안) 4.1절 칸 이름 그대로.
2. **PERFORMANCE_PLAN §2.4**(무엇) 예상 시간 · smoke "BENCH-05 한 바퀴" 문구. (왜) smoke는 창 5 s라 한 바퀴를 보장하지 않는다(N-K-8) · 시간은 리허설 값으로. (제안) 6.6절 실측과 "BENCH-05 1회(5 s)".
3. **PERFORMANCE_PLAN §2.4 p7 ② ④**(무엇) 0.75 점 = ① 여유, ④ = 여유만(N-K-3 · N-K-4)을 표에 적어 달라.
4. **기록**(무엇) 옛 `run_bench.ps1`이 어떤 계획도 돌지 못했다(N-K-9). (왜) P2~P6 HOWTO가 이 ps1을 안내했다. (제안) BUG 등록 여부는 Queen.
5. **`export_presets.cfg` · ANGLE**(무엇) Windows 벤치 빌드에 ANGLE 라이브러리가 들어가는지(compat `opengl3_angle`) 확인하지 못했다. (제안) 단계 1.5 빌드 때 확인.
6. **`tests/support/subprocess_runner.gd` `remove_tree`**(무엇) 숨은 파일 · 폴더를 지우지 못한다(`DirAccess.get_files_at` · `get_directories_at`은 숨은 것을 뺀다).
   (왜) 격리 HOME(`.config` · `.local`)을 쓰는 런처 시험이 폴더를 남겨, 이름에 기대는 시험이 다음 실행에서 틀린다(6.6절). (제안) `DirAccess.open(dir)` +
   `include_hidden = true`로 돌거나 `rm -rf`. 지금은 내 시험 파일만 피해 갔다.
7. **P7-L 판정(`judge_perf.py`) · `p5_tables.py`**(무엇) footprint 값은 런처 `rss.csv` 셋째 열 `footprint_kib`(KiB, 빈 칸 = 못 읽음, 기본 1 s마다 — sh는
   `--footprint-every-s`로 늘릴 수 있음)에만 있다 — 실행기 결과 JSON에는 없다. `summarize_bench.py`는 BENCH-05 · 08 실행을 세지 않고(옛 규칙) 실행마다 최대만 내므로, 월드별(BENCH-05) footprint와 soak 추세
   (L-4 기울기 · L-5 차)는 판정 도구가 `rss.csv`(또는 `runs_reduced.json` `outer.footprint_kib`)를 읽어야 한다. (제안) L-4 · L-5 · pt03이 이 열 이름 그대로.
8. **PERFORMANCE_PLAN §2.4 · §7.1 · §7.2**(무엇) p7 = 152번(퍼즐 카드 열림 · 닫힘), 시간 추정, BENCH-01 · 09 인수 `card`, 결과 `content_stats.card*` 칸, 실행 이름 `…_closed`.
   (왜) Q-O1-1 구현이 정본 표와 달라졌다. PT-04 퍼즐 FPS가 어느 쪽을 쓰는지는 Queen이 정본에서(지시대로 둘 다 기록만).
9. **P7-L 판정 도구**(무엇) 실행 이름 종류 `puzzle<A|B>_<run|edit>_closed`를 알아야 한다(`summarize_bench.py`는 장면 키 `puzzle:A:run_closed`로 따로 묶음).
   D-134 PT-04 = 열림 · 닫힘 중 나쁜 값 — `puzzle:A:run` · `puzzle:A:run_closed` 두 설정을 같이 읽어야 한다.
10. **PERFORMANCE_PLAN §7.3 · §7.2**(무엇) 끝 요약 줄에 `userdir=` · `card=` 칸(그리고 `check` 까닭 `userdir` · `card`), 실행기 끝 줄 `userdir=` · `card=`, 결과 JSON `user_dir` {`name`, `path`}.
    (왜) D-134 Q-K-1 · Q-K-5 확인을 세션이 끝 줄만으로 하게 하려고 더했다(N-K-18~20). §2.4 · §7.1 · §7.2의 140번 · 카드 인수 · smoke 8은 Queen이 고친다고 했다 — 이 두 칸도 같이.
11. **PERFORMANCE_PLAN §2.4 · §7.3**(무엇) `soak` 인수 이름 `--soak-s`(초 — 분 아님) · `--soak-laps` · `--soak-pass stages`(실행 이름 `soak_stages`, 시간 제한 4200 s), `plan.json` `soak_s` · `soak_laps` · `soak_pass`.
    (왜) L 진입 꼴(0절)과 맞추면서 정본 §2.4 "2 h" 문구 밖의 인수가 생겼다. 스테이지 패스를 기준 기기에서도 돌릴지(지시서는 "부탁받은 때만")는 Queen.
- L 변경 요청 3(`--soak-s` 넘김 · 스테이지 패스 칸)은 4.9절로 처리 — N-K-23.
- 8번은 D-134에서 Queen이 고친다(140번 · smoke 8). 6번 `remove_tree` = **`tests/support/subprocess_runner.gd` 41~48행**(소유 밖 — 변경 요청 그대로).

## 8. 못 한 것

- Windows 실물에서 ps1을 돌리지 않았다(컨테이너 마른 실행뿐). Windows의 `APPDATA` 격리 · `PrivateMemorySize64` · `Get-Counter` GPU 표본 · 전체 화면은 smoke로 처음 확인된다.
- 맥 **공식 릴리스 템플릿** 벤치 빌드(`build_windows_bench.sh --step macos-local`)로는 `BoKo_bench` 폴더를 확인하지 못했다 — 이 worktree에 템플릿이 없고 내려받기(네트워크)는 금지.
  같은 PCK · 같은 `override.cfg`를 에디터 실행 파일 `--main-pack`으로 돌려 확인했다(4.8절 — 엔진은 PCK 폴더의 `override.cfg`를 읽는다). 공식 템플릿 실측 = 단계 1.5 맥 빌드 또는 Windows 첫 smoke.
- 맥 p7 리허설(140번, 수 시간)은 돌리지 않았다 — 이 Mac에 다른 worktree 작업이 늘 돌아 MC-1/MC-2가 맞지 않고, 사용자가 화면을 쓰고 있다. 그래서 §2.4 시간 추정은 그대로 두었다.
- 44스테이지 메모리 패스(`--soak-pass stages`, 최대 약 1 h)는 실물로 돌리지 않았다 — 인수 전달은 가짜 실행 파일 시험(6.10절)으로만 확인. 2 h soak도 돌리지 않았다(맥은 짧은 것 1번).
- 단계 1.5 zip 빌드는 Queen(메인 체크아웃 공식 템플릿).

## 9. Queen 결정 요청 · 끝 결과

- **D-134로 닫힘**: Q-K-1(벤치 `override.cfg` `BoKo_bench` = 1차, 맥 실측 4.8절 · APPDATA = 둘째) · Q-K-2(1 s) · Q-K-3(1920×1080보다 클 때만) · Q-K-4(① ④만 — 140) · Q-K-5(smoke 8). 아래 다섯 줄은 기록으로 둔다.
- **Q-K-6 → Queen: 멈춤 유지**(냉시작 무효 막기 — 구현 그대로). 변경 요청 10(§7.2 · §7.3 `userdir=` · `card=` · `user_dir`) · 6(`remove_tree`)은 Queen이 받음. 단계 1.5 zip은 Queen이 메인 체크아웃 공식 템플릿으로(K는 템플릿을 받지 않음).
- (기록) **Q-K-6** 1차 방법(`userdir=BoKo_bench`)이 확인된 뒤에도 `home=shared`면 멈출지(N-K-21 — 지금은 멈춤: 냉시작 무효). 냉시작을 다른 길(예: 냉시작 전에 런처가 `BoKo_bench` 폴더만 비움)로 새로 만들면 풀 수 있다.
- **Q-K-1** Windows `APPDATA` 격리 추정이 틀리면(smoke `home=shared`) 세션을 멈추게 해 두었다 — 그때 대안(`--user-data-dir` 같은 실행 인수 · 프로젝트 설정 `use_custom_user_dir`)을 정해 달라.
- **Q-K-2** footprint 간격 기본 1 s(macOS 포함 — N-K-14)로 둔 것을 받아 줄지. 15 s가 필요하면 `--footprint-every-s 15`(그때 짧은 실행 최대는 믿을 수 없다).
- **Q-K-4** 퍼즐 카드 closed를 ① ④만 돌고 ② 스윕 · ③ medium · ⑧ 작은 창은 open만 둘지(그러면 152 → 140, 약 12분 덜). 지금은 지시 글자대로 모두(N-K-17).
- **Q-K-5** smoke에 BENCH-01 closed 1번을 더할지(7 → 8) — 카드 닫기 길이 기준 기기에서 도는지 p7 전에 볼 수 있다. 지금은 계약(smoke 7)대로 넣지 않았다.
- **Q-K-3** "1920×1080보다 크면 1920×1080도"(N-K-5)를 p7 두 번으로 처리하는 것 — 기준 기기 기본 해상도가 1920×1080이면 필요 없다.
- **끝 결과 — BENCH-06 연결 뒤**(커밋 `bd67409` 깨끗한 트리 — 그 뒤 커밋은 이 메모뿐):
  - `tools/ci/run_ci.sh --phase 6` run_id `20261219T133147Z-bd67409-onft`(13:31:47 → 14:25:56 UTC) — 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=2`
    = PR1 `not_run` · R3 `not_executed=9 failed=0`(창 모드 ID 9개 — 앞과 같은, 정상으로 보는 FAIL). testcase 1,908(앞 1,893 + K 새 1 `test_bench_06_soak_takes_launcher_arguments` + P7-L 병합분),
    XML 실패 0, `REQUIRED_TESTS RESULT: FAIL phase=6 required=663 missing=0 failed=0`, G1 `dirty=False`. 내 묶음: `test_bench_launcher` 9 · `_p7` 5 · `test_summarize_bench` 7 ·
    `test_bench_runner_p7` 5 · `_smoke` 7 실패 0(L의 `test_judge_perf` 12 · `test_long_cycle_leaks` 1도 실패 0).
  - R1 exit 0 `R1 ALL PASS` · R2 exit 0(out 되돌림) · 추출기 `PLANNED_TESTS RESULT: PASS total=665 r4=pass`.
- **끝 결과**(커밋 `9110235` 깨끗한 트리 — 카드 작업까지):
  - `tools/ci/run_ci.sh --phase 6` run_id `20261219T114954Z-9110235-59t3`(20:49:54 → 21:43:29) — 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=2`
    = PR1 `not_run` · R3 `not_executed=9 failed=0`(창 모드 ID 9개 — 정상으로 보는 FAIL). testcase 1,893(기존 1,883 + 새 10 — `test_bench_launcher_p7` 5 ·
    `test_bench_runner_p7` 4 · `test_bench_launcher` footprint 1), `REQUIRED_TESTS RESULT: FAIL phase=6 required=663 missing=0 failed=0`, G1 dirty=False.
    내 시험 묶음 5개 = 32 cases 실패 0(CI XML). K에게는 계획 ID가 없다.
  - R1 exit 0 `checks=192 passed=192 findings=0 … R1 ALL PASS` · R2 exit 0(out 되돌림) · 추출기 `PLANNED_TESTS RESULT: PASS total=665 r4=pass`.
