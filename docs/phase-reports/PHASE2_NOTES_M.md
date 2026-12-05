# Phase 2 메모 — P2-M 조용한 상태에서 M4 다시 측정 + Windows 측정 빌드 다시 만들기 (작업자 메모, 정본 아님)

> 지시: Queen → P2-M(2026-12-05). 읽은 것: `PHASE2_PLAN.md` "단계 1 진행 기록"(Q-D5 다시 측정 · FX2-1 요청 3 medium 그림자 필터 비용),
> `PHASE2_NOTES_FX2.md`(run_matrix.sh · 조건 기다림 · 요약 규칙), `docs/release/perf/MEASUREMENT_FORM.md`(채우는 규칙 8개),
> `docs/release/perf/P2_M4_2026-11-30.md`(부하 통제 실패), `review/P2_REVIEW_B.md`(B-01·B-02·B-09), PERFORMANCE_PLAN §1.3·§3·§7·§10.2,
> `WINDOWS_BENCH_HOWTO.md`, `PHASE1_WAVE1_BRIEF.md` §4~§5. 시각은 UTC(이 Mac 시계 = UTC+9).

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | 기준 커밋 `56f8472`(main). 첫 시작(약 23:15Z 12-04)은 문서만 읽은 뒤 사용량 한도로 끊김 — 그때 만든 파일·실행 없음, worktree는 변경이 없어 자동 정리됨 → 02:01Z 같은 경로·새 브랜치 `worktree-agent-a5f186a6baaf4c34a`(`56f8472`)로 다시 만듦. 다시 시작 때 Godot·run_matrix·빌드 프로세스 0 확인 |
| 1. 템플릿 재사용 + SHA-512 대조 | 완료 | 아래 "실행 기록" |
| 2. 벤치 빌드(macOS 측정용 · Windows zip) | 완료 | 깨끗한 커밋 `56f8472`, 측정 **전에** 만듦(측정 중 무거운 일 금지) |
| 3. M4 측정 행렬 | 진행 중 | |
| 4. 요약 · 보고서 · 원자료 | — | |
| 5. HOWTO 받을 파일 칸 · 옛 보고서 한 줄 · 커밋 | — | |

## 실행 기록

| 시각(UTC) | 명령 | 결과 |
|---|---|---|
| 02:01 | 이전 작업자 worktree의 `build/godot_templates/4.7.2-stable/download/Godot_v4.7.2-stable_export_templates.tpz`를 `cp -c`(APFS 복제 — 디스크 추가 사용 없음)로 이 worktree `build/godot_templates/4.7.2-stable/download/`에. **체크섬 파일은 복사하지 않음** | tpz 1,281,349,702 B |
| 02:01 | `tools/development/build_windows_bench.sh --step fetch` | tpz는 "already present — not downloading again", **`SHA512-SUMS.txt`(5,682 B)만 공식 GitHub 릴리스에서 새로 받음**(이전 worktree 사본과 바이트 같음 — `cmp`) |
| 02:01 | `… --step verify` | `sha512_match: true` — 공식 `ca4d71c4…84079` = 계산 값, SHA-256 `f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011`, 체크섬 파일 SHA-256 `b8bdff67…c7c0`(`build/godot_templates/4.7.2-stable/verify.json`) |
| 02:02 | `… --step macos-local` | PASS 8.5 s — `build/macos_bench_local/`: `BoKo_bench` 170,132,160 B · `BoKo_bench.pck` 4,430,780 B(SHA-256 `01121fcca9bea3888d279986cc83f9a27f99feee4e9acb2159ae6991b2bb8e64`) · build_info.json 커밋 `56f8472` dirty false untracked [] |
| 02:02 | `… --step install` → `… --step export` | PASS 7.0 s — `build/windows_bench/BoKo_bench_windows_56f8472.zip` **42,309,039 B, SHA-256 `43beedd83c68e053af3d917dde02757b0644af3dc3a3130caff7c9808499e254`**, build_info.json 커밋 `56f8472` · `git_dirty: false` · `git_untracked: []` · 알려진 무해 줄 6(빈 릴리스 프리셋 options — P8). zip 안 7파일(`testzip` 이상 없음), zip 안 `run_bench.ps1` = 저장소 파일(CRLF만 다름 — `cmp`) |
| 02:03 | `tests/performance/launcher/run_matrix.sh … --out build/perf/20261205_M4-DEV_P2M`(**상대 경로**) | 첫 실행이 MC-2 기다림 중일 때 **내가 멈춤**(02:04 — 실행 0개 완료, 결과 파일 없음): 상대 `--out`이면 런처가 `HOME`·`XDG_*_HOME`을 상대 경로로 넘긴다 → Godot macOS는 상대 `XDG_*_HOME`을 무시하고 상대 `HOME` 아래로 떨어져(엔진 동작) 냉시작 격리가 흔들릴 수 있다. 빈 세션은 `build/perf/ABORTED_relative_path_20261205T020330Z/`로 옮겨 둠(측정 행렬에 넣지 않음). run_matrix 기본값(`$PWD/build/perf/…`)은 절대 경로라 기본 사용에는 문제없음 — 도구 버그 아님, 메모만 |
| 02:04 | `tests/performance/launcher/run_matrix.sh --exe <절대>/build/macos_bench_local/BoKo_bench --device-id M4-DEV --device-class ref_dev --out <절대>/build/perf/20261205_M4-DEV_P2M`(계약 반복 수 기본값 — 146회) | 세션 시작 조건 `load_avg_1m=2.11` · `godot_processes=0` → 실행기가 실행마다 MC-2를 기다림(최대 300 s). 보조 기록: 세션 폴더 `system_cpu.log`(`iostat -C` 1 s 표본을 약 10 s마다 — 시스템 CPU us/sy/id + load 1·5·15분, 계약 지표 아님) |
| 02:09 | (1번 실행 BENCH-02 허브 r1 냉시작) | 300 s 기다린 뒤에도 load 5.22 → `LOAD_CONTROL_FAILED`로 측정됨(COMPLETED, fps 41.8). 02:07:17~47 시스템 CPU 0 % idle(40 s) — 이 Mac의 **다른 프로젝트 테스트 실행**(BoKo 아님, P2-H 아님) |
| 02:11~02:14 | (2번 실행 온시작 r1이 MC-2 기다림 중) | **Spotlight 색인(mds·mdworker_shared 11개) 폭주** — 시스템 CPU idle 0~13 %, load 1분 최대 **39.3**(`system_cpu.log`). 원인 폴더는 확인 못 함(색인 프로세스의 열린 파일을 볼 권한 없음 — 이 worktree 만들기·벤치 빌드 파일도 후보) |
| 02:14:42 | **내가 행렬을 멈춤**(run_matrix·run_bench 종료 — Godot은 시작 전) | 멈춘 이유: 실행기는 5분 기다린 뒤에도 측정을 계속하므로(부하 통제 실패 표시) 폭풍 동안 돌리면 무효 실행만 쌓인다. 2번 실행 폴더 `…020959Z-BENCH-02hub-r1-real_use-1920-low-warm1`은 **빈 채로 남김**(조건·결과 파일 없음 → 요약 도구가 `MISSING`으로 센다 — 숨기지 않음). `--resume`이 같은 실행을 다시 돈다 |
| 02:15~02:23 | 조용해질 때까지 기다림(load 1분 ≤ 1.0, 최대 45분 계획 — `system_cpu.log`에 표본 34개) | **한 번도 1.0 아래로 내려가지 않음**: load 1분 최소 1.73 · 최대 10.86, 시스템 CPU idle 평균 81 %(76~94 % — 다른 세션 작업이 몇십 초씩 끼어듦). 폭풍이 지난 뒤에도 바탕 load가 1.7 넘게 남는다 = 이 Mac의 MC-2(≤ 1.0)는 CPU가 거의 놀 때도 맞지 않는다 |
| 02:23 | `run_matrix.sh … --resume <세션> --mc-wait 60`(나머지 계약 반복 수 그대로) | N-M-01 — 기다림 한도만 300 → 60 s. 실행마다 `conditions.json mc_wait_limit_s`에 실제 한도가 남는다(1번 실행 300, 나머지 60). `plan.json`은 세션 시작 때 쓴 것(`mc.wait_s: 300`) 그대로 — 이어 쓰기는 덮어쓰지 않는다 |

## 정본과 다르게 한 곳 · 보충 (N-M-xx — "정본 §… — 무엇 — 이유 — 제안")

- **N-M-01 MC-2 기다림 한도 60 s(이어 쓴 실행)** — PERFORMANCE_PLAN §3.1 MC-2 "기다렸다 재확인(**최대** 5분)" · 런처 기본 `--mc-wait 300`(FX2-2 N-FX2-04 —
  최대값을 기본으로). 이 Mac은 다른 프로젝트 세션·Spotlight·가상 머신 때문에 **CPU idle 80~94 %에서도 1분 load가 1.7 아래로 내려가지 않았다**(8분
  관찰 + 1번 실행 300 s 기다림 — 5.22). 300 s를 지키면 146회 × 약 5.8분 ≈ 14시간인데 판정 결과(부하 통제 실패 표시)는 같다 → 이어 쓴 실행은
  `--mc-wait 60`(5분 "이하" — 문장 범위 안, 기본값과 다름). 표시는 그대로 남는다(load > 1.0이면 `load_control_failed: true`, 요약 도구가 센다).
  제안: §3.1 MC-2에 "공유 개발 기기(M4)는 바탕 load가 1을 넘을 수 있다 — M4 기록은 판정 불가가 기본이므로 기다림 한도는 측정자가 정하고 실행마다
  `mc_wait_limit_s`로 남긴다" 또는 macOS MC-2 지표를 load average 대신 측정 전 10 s 시스템 CPU 사용률(Windows와 같은 ≤ 15 %)로 — Queen 결정 요청 Q-M1.
- **N-M-02 상대 `--out`** — `run_matrix.sh --out <상대 경로>`면 실행마다 `HOME`·`XDG_DATA_HOME`·`XDG_CONFIG_HOME`이 상대 경로로 넘어간다.
  Godot macOS는 상대 `XDG_*_HOME`을 무시(경고)하고 `HOME/Library/Application Support`로 가는데 그 `HOME`도 상대 경로다 → 냉시작 격리가 프로세스 작업
  폴더에 기대게 된다. 기본값(`$PWD/build/perf/…`)은 절대 경로라 영향 없음. 측정은 절대 경로로 다시 시작했다(위 02:03 줄). 제안(도구 소유자):
  `run_matrix.sh`가 `--out`·`--resume`을 절대 경로로 바꾸기(`cd … && pwd`) — 사소하지만 내 소유가 아니라 고치지 않았다.
- **N-M-03 macOS 벤치 빌드 build_info의 무해 줄 수** — `build_windows_bench.sh --step macos-local`은 `export_log_known_harmless_lines`를 늘 0으로 쓴다
  (함수 호출에 0 고정). 실제 `build/macos_bench_local/export.log`에는 Windows export와 같은 무해 줄 6개(빈 릴리스 프리셋 options — P8)가 있고, macos-local은
  그 밖의 오류 줄을 검사하지 않는다. 측정에는 영향 없음(PCK 해시가 Windows zip의 PCK와 같다 — `01121fcc…8e64`). 제안: macos-local도 export와 같은
  오류 줄 검사·무해 줄 셈.
