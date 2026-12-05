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
| 02:04 | `tests/performance/launcher/run_matrix.sh --exe <절대>/build/macos_bench_local/BoKo_bench --device-id M4-DEV --device-class ref_dev --out <절대>/build/perf/20261205_M4-DEV_P2M`(계약 반복 수 기본값 — 146회) | 세션 시작 조건 `load_avg_1m=2.11` · `godot_processes=0` → 실행기가 실행마다 MC-2를 기다림(최대 300 s) |
