# Phase 6 단계 4 — P6-M 측정 메모 (작업자 메모, 정본 아님)

- 작업자: P6-M · 기준 커밋 main `7b0c2ab`(Core 0.3.1 — 태그 `core-v0.3.1` 위 브리프 커밋) · 브랜치 = 이 worktree 가지(병합 · push · 태그 안 함 — Queen).
- 지시문: `PHASE6_STEP4_BRIEF.md`(할 일 1~8 · 소유 · 끝 조건) · 공통 규칙 `PHASE5_STEP4_BRIEF.md` 0절 · 3절 · PERFORMANCE_PLAN §3 · §5 · §7 · §8 · §10 · BRIEF D-118 · D-121 ·
  `PHASE6_NOTES_D.md` 5절(BUG-0064 방법 · 창 명령) · `MEASUREMENT_FORM.md` · `WINDOWS_BENCH_HOWTO.md` · P3 · P4 · P5 측정 기록(`docs/release/perf/2026-12-08_*` · `2026-12-12_M4-DEV_P5_worlds.md`).
- 소유 = `tests/performance/**` · `tools/performance/**` · `tools/development/{build_windows_bench.sh,summarize_bench.py}` · `tools/development/auto_playcheck/{boko_sep.gd,boko_sep_check.gd}`
  (+ `p6_plans.gd`의 `p6_boko` 대본 부분) · `tools/ci/ci_pipeline.py`(TIMEOUTS 줄 · 주석만) · `docs/quality/TEST_PLAN.md`(한도 줄만) · SCN-06 시험 파일(한도 상수 한 줄만) ·
  `docs/release/perf/**` · 이 메모. Core 경계 · `modules/**` · 남의 시험(`test_bench_launcher.gd` · `test_summarize_bench.gd` 등)은 고치지 않았다(실행만).
- 기계: Apple M4(10 스레드, 16 GiB) · macOS 27.2 · 주 화면 2560×1440 · Godot 4.7.2.stable.official.ed1daf0bf · 격리 HOME `build/scratch/m/home`.

## 1. 진행 표

| # | 브리프 할 일 | 상태 | 근거 |
|---|---|---|---|
| 0 | 시작 확인 · 읽기 · `--import` | 끝 | §4 |
| 1 | UI-016 끊김 기록(창 Compact · Regular × 5) | **끝** — `--plan p6` ui 10/10 COMPLETED, MC-1 10/10 · MC-2 10/10, 빌드 `15fa4a3` dirty=false · 덮개 밖 > 50 ms = 한 번씩 생기는 틀 다섯 곳(설정 열기 ~110 ms > 100 — §5.8 넘음) · 보코 동작 · 알림 0 | 측정 기록 1절 |
| 2 | E-14 보코 상태 미리보기(10번 × 월드맵 · 허브) | **끝** — status 9/10 표에(Regular r5 = 화면 바뀜으로 뺌), MC-1 · MC-2 맞음 · 닫으면 해제 90/90 · resource · node 처음 값 · RSS만 +3 ~ 5 MiB(판정 불가) · 월드맵 위 열기 틀 최대 196 ~ 206 ms | 측정 기록 2절 |
| 3 | 음악 메모리(OD-10) | **끝** — music 4/5 표에(r5 = 화면 바뀜으로 뺌) · 압축 패킷을 통째로 들고 재생하며 풂(스트리밍 아님) · 곡은 Core 범위 캐시(세션 내내) · 바퀴마다 RSS +13 MiB · resource 342 그대로 | 측정 기록 3절 |
| 4 | BENCH 회귀(P2 · P3 · P4 · P5 대비 10 %) | (작성 중) | 측정 기록 4절 |
| 5 | Windows 벤치 zip(MC-6) | **끝** — `BoKo_bench_windows_4f19a24.zip` 53,951,473 B · SHA-256 `f85cc64b…2a7705` · PCK = 잰 빌드와 같은 해시 · HOWTO P6 줄 | 측정 기록 5절 · HOWTO |
| 6 | BUG-0064 다시 재기(ΔE00 · INVALID · 카메라) | **끝** — 자가 시험 24/24 · 창 Compact · Regular 80행 INVALID 0 · 규칙 ② 후보 E1 80 · E2 75 · R1 76(옛 27) | 측정 기록 6절 · §9 Q-6M-1 |
| 7 | CI 시간 3표본 → 한도 | (작성 중) | §7 |
| 8 | 측정 기록 문서 + 줄인 원자료 | **끝** — `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` · `data/2026-12-18_M4-DEV_P6_polish/` | — |

## 2. 만든 것 (코드 — 커밋 `15fa4a3` · `4f19a24` · 이 메모와 같은 커밋의 `p6_regression.py`)

- **BENCH-05 P6 확장** `tests/performance/bench/bench_p6.gd`(+ `.tscn`) — 실행기 `--bench=BENCH-05 --p6=ui|status|music`가 인스턴스(`bench_runner.gd`
  `P6_SCENE` · 인수 `p6` · 결과 `settings.p6`). 셸 부팅은 `bench_worlds.gd`와 같은 제품 길(main.tscn + App.boot release · CompositionRoot 프로필 bench ·
  저장 `user://bench/p6/` 실행마다 비움 · 벤치 저장 = `bench_p5.gd`의 `seed_save`). **틀 기록** = 이 노드 `_process` 사이 간격을 구간마다 모으고, 틀마다
  그 틀이 시작될 때 전환 덮개(LoadingOverlay — 로딩 화면 포함)가 덮었는지(`covered`)를 함께 적는다 — 요약 = 최대 · p99 · > 33.3 ms · > 50 ms(덮개 밖 / 안 따로).
  검사점(RSS = `ps`)은 틀 기록 구간 밖에서만(프로세스를 띄우므로).
  - `ui`(할 일 1): ① 전환 6구간(main→map · map→hub · hub→stage · 실행(기준 해답, 제품 속도) · 보상 연출 끝까지 · reward→hub) + 기준 idle 2 ② 모달 4개 열기 1.5 s ·
    닫기 1.0 s(설정 = 제품 겹창 길 `set_overlay(SETTINGS)` · 나머지 = UIManager의 `push`/`open_modal` 같은 화면 id · 인수, 닫기 = UIManager의 `back`)
    ③ 보코 대기 · 걷기(InputMap `walk_forward` 2.5 s) · 점프 ×2 · 성공 · 실패(리그 `play_state`) ④ 업적 토스트 · 바람방울 줍기(마커 아래 `place_at` → HubBells `bell_picked`).
  - `status`(할 일 2): 월드맵 위 10번 + 허브 위 10번 보코 상태(`character_status {tab: wardrobe}`) 열기 2.0 s · 닫기 1.0 s — 검사점 처음 · 열림 · 닫힘마다
    `static_mib` · `rss_mib` · `resource_count` · `node_count` · `object_count` · `orphan_nodes` + 트리 SubViewport 수 + 미리보기 뷰포트 · 리그 약한 참조(닫은 뒤 풀렸나).
  - `music`(할 일 3): ① 월드맵에서 곡만 바꾸기(AudioManager의 `play_music` — 네 월드 곡 → 1.5 s → 타이틀 1.5 s) ② 흐름 **두 바퀴**(허브 → 첫 스테이지 → 허브 →
    월드맵, 지도 순서 네 월드) — 검사점마다 곡 캐시 · Core 범위 · 압축 패킷 바이트 · RSS · resource_count, `music_changed`마다 그 뒤 0.5 s 최대 틀.
- 런처: `run_bench.sh --p6 <part>`(종류 `p6_<part>`) · `run_matrix.sh --plan p6 [--p6-windows "1280x720 1920x1080"]` — 반복마다 ui × 창 2 · status × 창 2 ·
  music × 마지막 창 1 = 5번, × 5 = **25번**(워밍업 1 s · 측정 창 5 s · 품질 low · 실행 상한 600 s). 다른 계획 건수 그대로(dry-run p2 146 · p3 192 · p4 5 · p5 66).
- 표: `tools/performance/p6_tables.py <세션> --out <폴더>` → `p6_tables.md`(④ 조건 · ① UI-016 창 × 구간 · ② 보코 상태 · ③ 음악) · `p6_tables.json` · `p6_reduced.json`
  (실행마다 조건 · 빌드 · 설정 · 구간 요약 · 검사점, 틀 배열 없음).
- 회귀 비교: `tools/performance/p6_regression.py p5|summarize|pt01 <전> <후> --out <폴더> [--tag]` → `regression_<tag>.md/json`(열쇠마다 전후 중앙값 · 차 % · 나빠짐 > 10 % 표시 —
  ms · draw call · MiB는 클수록, fps는 작을수록 나쁨).
- **BUG-0064 도구**(할 일 6 — `boko_sep.gd` · `boko_sep_check.gd` · `p6_plans.gd` p6_boko 대본의 `timeout_s` 120 → 240만):
  - ① 카메라: 색마다 `_settle_camera`(퍼즐 카메라 소개가 끝나고 카메라 변환이 10틀 멈출 때까지, 상한 8 s) → 세 장(full · no_shadow · none) 앞마다 4틀 기다림 ·
    장마다 카메라 변환 기록 → `cam_same`. 보드(SubViewport) 안 보코는 **보드 카메라로 투영 → BoardTexture 캔버스 변환 · 텍스처/뷰포트 배율 → 창 화소**(`box=board`),
    허브는 루트 카메라(`box=root`) — 예전 "루트 카메라 0 상자"(가면 0의 원인) 대신.
  - ② `INVALID` = body_px < 300 · 가장자리 쌍 < 40 · 카메라 움직임 · 상자 대체(fallback) — PASS · FAIL이 아니고 대본이 실패로 센다(`boko_sep:invalid` 찾기 — N-6M-05).
  - ③ ΔE00(CIEDE2000, Sharma 2005): 가장자리 쌍 ΔE00 중앙값 · p10(`de_med` · `de_p10`) · **영역 ΔE00**(몸 평균 Lab ↔ 몸 둘레 3~10 px 고리(몸 · 그림자 빼고) 평균 Lab — `region_de`)
    · 그림자 뒤 `behind_de` · 그림자 없는 장의 `de_median_no_shadow`. 그림 위 덧그림(몸 윤곽 자홍 · 상자 노랑).
  - 자가 시험 `boko_sep_check.gd` **24/24 PASS** — 더한 것: Sharma 표 짝(1 · 7 · 17 · 19 · 25 — 2.0425 · 2.3669 · 27.1492 · 1.0 · 1.2644)과 대칭 · 흰색 Lab,
    **같은 명도 · 다른 색상**(주황 바닥 위 명도를 맞춘 파랑 — 명도 지표는 낮고 ΔE00은 높아야), INVALID 5경우, 팽창(dilate).
  - 표: `tools/performance/boko_sep_table.py 1280x720=<stdout.log> 1920x1080=<stdout.log> --out <폴더>` → 월드 × 자리 × 색 표 + 규칙 후보 통과 수.
- 측정 기록 · 줄인 원자료: `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` · `docs/release/perf/data/2026-12-18_M4-DEV_P6_polish/`.

## 3. 정본과 다르게 한 곳 (N-6M-nn)

- **N-6M-01 P6 측정을 BENCH-05 우산 아래에** — PERFORMANCE_PLAN §7에 UI 끊김 · 보코 상태 · 음악용 BENCH 번호가 없다. 새 번호를 만들지 않고 BENCH-05(전환) 실행기 길에
  `--p6`을 더했다(결과 `bench_id` = BENCH-05 · 종류 `p6_<part>`로 갈림). → 정본 요청 1(따로 BENCH 번호).
- **N-6M-02 제품 길과 다른 점**(`bench_p6.gd` 머리 주석 그대로): ① 저장 = `seed_save`(끝낸 저장 — 첫 실행 · 오프닝 · 안내 없음) ② 미션 수락 · NPC 대화 대신 `enter_stage` 직접
  ③ 모달을 단추 대신 UIManager 공개 API로(같은 화면 id · 인수 — 설정만 제품 겹창 길) ④ 성공 · 실패 동작을 허브 리그에서 `play_state`로(퍼즐 실행 끝 성공은 `puzzle_run`에 실제로 있음)
  ⑤ 바람방울을 걸어가지 않고 `place_at`으로 ⑥ 곡 바꾸기 ①은 흐름 없이 `play_music` 직접(②는 흐름 그대로).
- **N-6M-03 Windows `-P6` 없음** — `run_bench.ps1`/`.cmd`는 고치지 않았다(P6 실행은 macOS · Linux `run_bench.sh`/`run_matrix.sh`만). Windows zip은 P5 런처 그대로 —
  기준 기기 P6 측정이 필요하면 따로 요청(HOWTO 개발자 절에 적음).
- **N-6M-04 `p6_boko` 대본 `timeout_s` 120 → 240** — 색마다 카메라 멈춤 기다림(최대 8 s × 5색)을 더해 한 단계가 길어졌다. 대본의 다른 줄은 그대로.
- **N-6M-05 INVALID를 대본 실패로 세는 길** = 기존 찾기 종류 `mismatch`(`check: boko_sep:invalid`) — 분석기 `analyze_p4_flow`의 DETECTORS 목록은 내 소유가 아니라 새 종류를
  만들지 않았다. 이번 두 실행은 INVALID 0이라 실제로 쓰이지 않았다.
- **N-6M-06 `boko_sep.gd`의 창 얻기** = 리그의 `get_window`(층 검사 R-3이 트리 루트 문자열을 막는다 — 처음 쓴 줄이 C3에서 걸려 고치고 두 창 실행을 다시 했다).
- **N-6M-07 MC-2 판단** — 다른 프로젝트의 시험 프로세스(파이썬, 코어 하나 ~100 %)가 이 단계 동안 계속 돌았다(내 것이 아니라 끄지 않음). 런처가 실행마다 10 s 시스템 CPU를 재
  ≤ 15 %일 때만 시작하고, 넘으면 `--mc-wait`까지 기다렸다 "부하 통제 실패"로 표시한다 — 실행마다 MC-2 줄을 그대로 옮긴다(숨기지 않음).

- **N-6M-08 화면 바뀜 — 실행 2번 뺌** — 14:18Z쯤 주 모니터가 2560x1440@144 → 1920x1080@60으로 바뀌었다(이 작업이 바꾸지 않음 — 결과 `device.display`). 그 뒤 실행 `p6_status` r5 Regular · `p6_music` r5는
  창이 1920x940으로 줄어 표에서 뺐다(`build/perf/p6_m4_excluded/`). 막 시작한 P5 회귀 행렬(1/66)은 멈추고 버렸다(`build/perf/p5_m4_aborted_display`). 그 뒤 화면 기록 = `build/perf/display.log`(60 s마다).
- **N-6M-09 VM 회귀는 같은 시각 A/B로 판단** — P3 기록과 같은 명령의 첫 값이 10 % 넘게 나빴으나(maze L2 +16 %) P3 코드(`9459ef8`)를 임시 작업 트리로 꺼내 번갈아 돌리니 차 −1.6 ~ +2.4 %(같은 코드끼리도 8분 사이 12 % 흔들림).
  임시 작업 트리는 지웠다(`git worktree remove`).

## 4. 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `godot --headless --path . --import`(처음 · `bench_p6.gd` 더한 뒤) | 끝(오류 0) |
| `tools/development/build_windows_bench.sh --step macos-local`(커밋 `15fa4a3`, 깨끗한 트리) | PASS — `build_info` git_dirty false · untracked [] · PCK `7931d4a4…7fd34` |
| `tools/development/build_windows_bench.sh --step all`(커밋 `4f19a24`, 깨끗한 트리) | PASS — zip 53,951,473 B · SHA-256 `f85cc64b…2a7705` · PCK 같은 해시 |
| `tools/ci/g --headless --path . --script res://tools/development/auto_playcheck/boko_sep_check.gd` | `BOKO_SEP_CHECK PASS 24/24` |
| `tools/development/auto_playcheck/run_p4_flow.sh --plan p6_boko --out build/evidence/P6M/boko_sep` · `--size 1920x1080 --out …/boko_sep_regular`(창) | 둘 다 `AUTO_P4_01_VERDICT RESULT: PASS`(찾기 0) · 80행 · INVALID 0 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` · `tools/ci/check_layers.sh` · `tools/ci/check_brand.sh` | CHECK files=732 errors=0 · LAYER_CHECK PASS(`get_window`로 고친 뒤 — N-6M-06) · BRAND PASS |
| GdUnit `tests/unit/tools/test_bench_launcher.gd` · `tests/unit/tools/test_summarize_bench.gd` | 15 cases 0 failures(남의 시험 — 실행만) |
| `run_matrix.sh --plan p6 …`(25번) → `p6_tables.py` | 25/25 COMPLETED · MC-1 · MC-2 25/25 맞음 · 표에 23(N-6M-08) |
| headless VM(BENCH-07 · vm_profile · BENCH-01 busy/worst × 3) · A/B(옛 `9459ef8` ↔ 지금) | 측정 기록 4.1 — 회귀 없음 |
| `python3 -I tools/performance/boko_sep_table.py …` | `BOKO_SEP_TABLE rows=80 invalid=0 old=27/80 E1=80/80 E2=75/80 R1=76/80 R2=78/80` |

## 5. 측정 결과 (숫자는 측정 기록이 정본)

- **UI-016**: 덮개 밖 50 ms 넘는 틀은 "한 번 생기는 틀"뿐 — 메인 → 월드맵 첫 틀 ~97 ms · 보상 ~52 ms · 설정 열기 **~110 ms(> 100 — §5.8 넘음)** · 보코 상태 열기 52 ~ 59 ms · 배움 노트 열기 ~67 ms.
  보코 걷기 · 점프 · 성공 · 실패 · 대기 · 업적 토스트 · 바람방울 · 모달 닫기 · 쉬어 가기 카드 = 0. 덮개 안 300 ~ 460 ms(장면 바꿈).
- **E-14**: 닫으면 해제 — 미리보기 뷰포트 · 리그 90/90 풀림 · resource_count · node 처음 값으로. RSS는 첫 열기 +4 ~ 10 MiB, 10번 동안 +0.4 ~ +4.9 MiB 더(자원 수 그대로 — 판정 불가).
  월드맵 위에서 열 때 거의 매번 > 50 ms 틀 1개(최대 196 ~ 206 ms).
- **음악**: OggVorbis 압축 패킷(합 7.5 MB)을 통째로 메모리에 — 디스크 스트리밍 아님. 곡은 처음 틀 때 읽혀 Core 범위 캐시에 세션 내내. 곡만 바꿀 때 틀 최대 32 ~ 41 ms(50 넘음 0).
  두 바퀴: resource_count 342 그대로 · RSS 바퀴마다 +13 MiB(장면 쪽 — 판정 불가). RSS 최대 413.6 MiB(예산 600 안).
- **BUG-0064**: 80행 모두 유효(INVALID 0) · 카메라 고정 확인 · 규칙 ② 후보 통과 수 = §9 Q-6M-1.

## 6. 측정 조건 사건 (숨기지 않는다)

- **다른 프로젝트 시험 프로세스**: 이 단계 내내 파이썬 시험 프로세스 하나가 코어 하나를 ~100 % 썼다(이름이 바뀌며 다시 뜸 — 내 것이 아니라 끄지 않음). 시스템 CPU 10 s = 13 ~ 15 %로 MC-2 한도(≤ 15 %)
  바로 아래 — 런처가 실행마다 기다렸다 시작했다(중앙값 20 s · 최대 301 s, 부하 통제 실패 0).
- **화면 바뀜(14:18Z쯤)**: 주 모니터 2560x1440@144 → 1920x1080@60(N-6M-08). 창 측정 · 창 게이트(주 모니터 ≥ 2560x1440 필요 — `run_windowed_gate.sh` 1b)가 막혔다.
- **다른 작업 부하(14:36Z쯤부터)**: 브라우저 시험 · 빌드 프로세스가 들어와 1분 load 8 ~ 14 — 그 동안 잰 A/B 둘째 쌍은 쓰지 않았다(측정 기록 4.1).
- 화면 잠김: 30 s마다 기록(`build/perf/screen_lock.log`) — 측정 동안 0번.

## 7. CI 시간 3표본 → 한도 (할 일 7)

(작성 중 — 창 게이트 두 번은 할 일 1~6이 끝나고 커밋된 뒤)

- 셋째 표본 = P6-I1 리허설 `20261218T111417Z-faac11c-zwle`(headless — `run.json` 단계 시간): **C6 2,800.5 s · PR 2,835.5 s** · testcase 1,880 · SCN-06 `test_full_game_autoplay` 410.7 s(C6) · 411.6 s(PR 안).

## 8. 정본 요청 (Queen이 반영 — 이 단계에서 PLAN · PERFORMANCE_PLAN · TEST_PLAN 본문은 고치지 않았다)

1. **PERFORMANCE_PLAN §7 — P6 측정의 BENCH 번호**: UI 끊김(전환 · 모달 · 보코 동작 · 알림) · 보코 상태 열고 닫기 · 음악 메모리를 BENCH-05 우산(`--p6`) 밑에 두었다(N-6M-01). 따로 번호(예: BENCH-10 UI 끊김)를 주거나 BENCH-05 정의에 P6 부분을 적어 달라.
2. **PERFORMANCE_PLAN §5.8 — 모달 열기 끊김**: "전환 중 끊김 — 덮개 밖 > 100 ms 0회"가 모달 열기에도 걸리는지 적어 달라(이번 설정 열기 107 ~ 119 ms · 보코 상태 월드맵 위 196 ~ 206 ms — M4 참고).
3. **PERFORMANCE_PLAN §10.1 P6 행 · §3.2**: 10 % 회귀 잣대는 M4에서 **같은 시각 A/B**(옛 커밋 작업 트리 ↔ 지금)로만 판단할 수 있다 — 같은 코드끼리도 몇 분 사이에 12 % 흔들림(N-6M-09). 회귀 조사 절차에 "10 % 넘으면 옛 커밋과 같은 시각 A/B"를 더해 달라.
4. **PERFORMANCE_PLAN §10.1 P6 행 기록 값**: 측정 기록 1 · 2 · 3 · 4절(M4 참고 — 판정 불가).
5. **REQ-UI-016 증거 줄**: "성능 측정 기록" = 이 측정 기록 1절(M4) — 기준 기기 측정은 아직 없음(Windows P6 런처 없음 — N-6M-03).
6. (CI 한도 — §7에 따라 채움)

## 9. Queen 결정 요청 · 확인 요청

- **Q-6M-1 BUG-0064 규칙 ②**(측정 기록 6절 — 80행, Compact · Regular 각 40): 옛 제안(ΔL* 중앙값 ≥ 15 ∧ p10 ≥ 5) = 27/80 — 명도만 보는 잣대는 색상으로 갈리는 퍼즐 짝을 거의 다 떨어뜨린다.
  - **(가) E1** 가장자리 ΔE00 중앙값 ≥ 20 ∧ p10 ≥ 10 → **80/80**. 다 통과 — 눈으로 갈림이 약한 공장 허브 라벤더(회색 바닥)도 통과해 잣대 노릇을 못 한다.
  - **(나) E2** 가장자리 ΔE00 중앙값 ≥ 25 ∧ p10 ≥ 13 → **75/80**. 떨어짐: 모험 섬 허브 금빛(두 창 — ΔE00 20.8 · 21.4) · 숲 허브 라벤더(두 창 — 20.0) · 숲 퍼즐 라벤더(Regular — p10 10.7).
  - **(다) R1** 가장자리 ΔE00 p10 ≥ 13 ∧ 영역 ΔE00(몸 ↔ 둘레 바닥) ≥ 12 → **76/80**. 떨어짐: 공장 허브 라벤더(두 창 — 영역 8.5 · 7.2, 눈으로도 약함) · 숲 퍼즐 바다(Compact — 영역 10.1) · 숲 퍼즐 라벤더(Regular — p10 10.7).
  - 제안: **(다) R1** — 눈으로 약하다고 본 칸(공장 허브 라벤더)을 떨어뜨리는 유일한 후보이고, 영역 지표는 안티에일리어싱에 덜 흔들린다. 어느 쪽이든 떨어진 칸의 처리(색 · 바닥 · 윤곽선)는 결함 소유자 몫 — 결함 파일은 고치지 않았다.
- **Q-6M-2 설정 열기 ~110 ms**(측정 기록 1절 — §5.8 "덮개 밖 > 100 ms 0회" 넘음, M4 참고 · 5/5회 두 창): 원인 추정 = 탭 7개를 한 틀에 다 만듦(코드 읽기 — 확인 안 함). Core 동결이라 고치지 않았다 — 고칠지(보이는 탭만 먼저 · 나머지는 다음 틀) · 예산 대상인지(정본 요청 2) 결정.
- **Q-6M-3 보코 상태 월드맵 위 열기 196 ~ 206 ms**(측정 기록 2절 — 열 때마다 > 50 ms 틀 1개, 허브 위보다 잦음): 3D 미리보기 뷰포트 · 리그를 열 때마다 새로 만드는 값(ADR-0024 "닫으면 해제"의 대가) — 그대로 둘지(해제 우선) 결정.
- **Q-6M-4 RSS가 처음 값으로 돌아오지 않음**(보코 상태 10번 +3 ~ 5 MiB · 음악 흐름 바퀴마다 +13 MiB — 자원 · 노드 수는 그대로): 누수 판정 불가(macOS RSS). P7 기준 기기에서 긴 놀이 RSS 추이를 재는 항목으로 둘지.
- (창 회귀 · CI — 채움)
