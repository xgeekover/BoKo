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
| 4 | BENCH 회귀(P2 · P3 · P4 · P5 대비 10 %) | **끝** — headless VM(4.1) · P5 headless 35번(4.2 — 전환 −0.3 ~ 0 %) · 창은 화면이 바뀌어 **같은 시각 A/B**(옛 P5 빌드 `9b62ee1` ↔ 지금, 72번 — 4.3) · 넘은 셋 원인 좁힘(4.4): **퍼즐 화면 여유 틀 ×2.2 = `da44ea1`(P6-ED 1b)** · **월드 허브 여유 틀 ×1.5 ~ 1.9 = 바람방울 반짝 입자(공장 `9d2c0f9`)** · discover +10 ~ 12 %(BUG-0083 글 검사 +2.65 ms 포함). 모두 MC-1 · MC-2 235/235 | 측정 기록 4절 · §9 Q-6M-5 ~ 7 |
| 5 | Windows 벤치 zip(MC-6) | **끝** — `BoKo_bench_windows_4f19a24.zip` 53,951,473 B · SHA-256 `f85cc64b…2a7705` · PCK = 잰 빌드와 같은 해시 · HOWTO P6 줄 | 측정 기록 5절 · HOWTO |
| 6 | BUG-0064 다시 재기(ΔE00 · INVALID · 카메라) | **끝** — 자가 시험 24/24 · 창 Compact · Regular 80행 INVALID 0 · 규칙 ② 후보 E1 80 · E2 75 · R1 76(옛 27). 도구 계약 시험에 걸려 도구를 고친 뒤(N-6M-12) 같은 시각 A/B로 결과 같음 확인 | 측정 기록 6절 · §9 Q-6M-1 · `data/…/boko_sep/tool_fix_ab.json` |
| 7 | CI 시간 3표본 → 한도 | **반만** — headless 3표본(P6-I1 `faac11c` · 내 실행 2) → C6 9900 → **15000** · PR 11000 → **16100** · SCN-06 1,500 → **2,200 s**, W1 · W2 그대로(창 표본 없음). 창 게이트는 주 모니터가 1920x1080이던 동안 못 돌리고(`WAITING reason=display_too_small`, N-6M-13) headless 3표본으로 정함. 22:24Z에 2560x1440으로 돌아와 **이 메모가 든 마지막 커밋 위에서 창 게이트 1번 = 이 단계 끝 CI**(결과 = 최종 응답) | §7 · §9 |
| 8 | 측정 기록 문서 + 줄인 원자료 | **끝** — `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` · `data/2026-12-18_M4-DEV_P6_polish/` | — |

## 2. 만든 것 (코드 — 커밋 `15fa4a3` · `4f19a24` · `050105e`의 `p6_regression.py` · 마지막 코드 커밋의 `boko_sep.gd` 고침 — N-6M-12)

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
- 회귀 비교: `tools/performance/p6_regression.py p5|summarize|pt01|runs <전> <후> --out <폴더> [--tag]` → `regression_<tag>.md/json`(열쇠마다 전후 중앙값 · 차 % · 나빠짐 > 10 % 표시 —
  ms · draw call · MiB는 클수록, fps는 작을수록 나쁨). `runs` = 같은 시각 A/B의 두 세션 폴더(설정 · 퍼즐 방식/구간 · 월드 → 측정 창 월드마다 측정 창 요약 · 전환 · 건너 들어간 뒤 RSS · boot_ms).
- **BUG-0064 도구**(할 일 6 — `boko_sep.gd` · `boko_sep_check.gd` · `p6_plans.gd` p6_boko 대본의 `timeout_s` 120 → 240만):
  - ① 카메라: 색마다 `_settle_camera`(카메라 변환이 10틀 멈출 때까지, 상한 8 s — 퍼즐 시작 소개 1.2 s 동안은 카메라가 틀마다 움직여 기다려진다) → 세 장(full · no_shadow · none) 앞마다 4틀 기다림 ·
    장마다 카메라 변환 기록 → `cam_same`. 보드(SubViewport) 안 보코는 **보드 카메라로 투영 → 보드 그림(그 뷰포트 그림을 그리는 TextureRect) 캔버스 변환 · 텍스처/뷰포트 배율 → 창 화소**(`box=board`),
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
- **N-6M-10 창 회귀 = 같은 시각 A/B(1280 창)** — 화면이 1920x1080@60이라 기록(2560x1440@144 · 1920 창) 조건을 다시 만들 수 없어 P5 기록 커밋 `9b62ee1`을 임시 작업 트리로 꺼내
  같은 도구로 벤치 빌드(dirty false)를 만들고 옛 → 지금 번갈아 쟀다(측정 기록 4.3). 원인 좁히기도 같은 방법(커밋마다 임시 작업 트리 빌드 — `git worktree remove`로 지움).
  빠진 것: P2 대리 장면 · BENCH-04(런처에 없음) · 1920/2560 창 · medium.
- **N-6M-11 진단 빌드(커밋 안 함)** — 원인 가르기에만 지금 커밋에 한 줄을 끈 임시 빌드 넷(무늬 띠 · 색 묶음 찾기 · 바람방울 반짝 · 블록 다시 그리기 횟수 찍기)과 macOS `sample` 5 s를 썼다.
  값은 원인 가르기 근거로만 적고(측정 기록 4.4 · `bisect.json` — build_info dirty true) 측정값 표에 넣지 않았다. presentation 파일은 이 가지에서 고치지 않았다.
- **N-6M-12 도구 계약 시험에 걸린 내 도구 고침(측정 뒤)** — 커밋 `15fa4a3`의 `boko_sep.gd`가 도구 계약 `pc_contract.gd`에 없는 제품 이름 셋
  (`is_intro_playing` · `get_camera_rig` — PuzzleStage, 노드 이름 `BoardTexture`)을 써서 C6 `test_playcheck_contract.gd::test_tool_uses_only_listed_names`가 실패했다(CI 1회차 — §7).
  커밋 전에 이 시험을 돌리지 않은 내 잘못. `pc_contract.gd`는 내 파일이 아니고 이름을 계약 검사에서 숨기는 것은 시험 뜻에 어긋나므로 **도구가 그 이름에 기대지 않게** 고쳤다:
  카메라 멈춤은 카메라 변환만 본다(소개 카메라 · 목표 반짝임은 같은 1.2 s로 함께 시작 — 소개 동안 카메라가 틀마다 움직인다), 보드 그림은 호스트 자식 중 그 뷰포트 그림을
  그리는 TextureRect로 찾는다. 사건 열쇠 `intro_at_start` → `cam_moved`. 측정값이 바뀌지 않는지 같은 시각 A/B(옛 도구 = 커밋 `050105e` 임시 작업 트리 ↔ 고친 도구, 창 1280x720,
  2회 번갈아 — `data/…/boko_sep/tool_fix_ab.json`): 네 실행 모두 대본 PASS · 40행 · INVALID 0 · **규칙 ② 후보 통과 수 같음**(E1 40 · E2 38 · R1 38 · R2 39 — 기록의 1280 절반과도 같음),
  옛 ↔ 새 숫자 차 중앙값 0(옛 ↔ 옛 흔들림과 같은 크기). 그래서 측정 기록 6절 값은 그대로 둔다.
- **N-6M-13 CI 시간 표본 = headless, 창 게이트는 못 함** — 브리프 7은 `run_windowed_gate.sh --phase 6` 2번인데 주 모니터가 1920x1080이라 게이트가 `WAITING reason=display_too_small`로
  멈춘다(D-108 — 2560×1440 미만이면 W2 큰 창이 줄어 버려짐). 모니터 설정은 사용자 것이라 바꾸지 않았고 게이트 검사를 우회하지 않았다. 대신 같은 깨끗한 트리에서
  `caffeinate -dimsu tools/ci/run_ci.sh --phase 6 --rehearsal`(headless — 게이트와 같은 C0 ~ C10 · CU · PR, 창 W1 · W2 없음)을 2번 — C6 · PR · SCN-06 표본은 브리프 셋째 표본과 같은 꼴.
  W1 · W2 한도는 표본이 없어 그대로, R3(창 시험 9개)은 headless에서 `not_executed=9`로 FAIL이 정상. 주 모니터가 22:24Z에 2560x1440으로 돌아와(Queen 알림 · preflight READY)
  이 메모가 든 마지막 커밋 위에서 `caffeinate -dimsu tools/development/run_windowed_gate.sh --phase 6`을 1번 돌린다 — 이 단계 끝 CI(R3 · W2 줄). 그 W1 · W2 시간은 표본 1개라 이 단계에서 한도를 바꾸지 않는다(§9 Q-6M-8).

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
| `run_matrix.sh --plan p5 --p5-windows headless --reps-map 0 … --out build/perf/p5h_m4`(35번 — 부하 통제 실패 1번은 빼고 `--resume`으로 다시) → `p5_tables.py` → `p6_regression.py p5` | 35/35 COMPLETED · MC-1 · MC-2 35/35 · `P6_REGRESSION[p5_headless] compared=45 worse_over_10pct=0` |
| 옛 빌드: `git worktree add --detach <임시> 9b62ee1` → 그 트리에서 `--import` · `build_windows_bench.sh --step macos-local` | PASS — build_info `9b62ee1` dirty false |
| 같은 시각 A/B: 각 빌드의 `run_bench.sh --exe <빌드>/BoKo_bench --bench <B> … --window-args "--windowed --resolution 1280x720"`를 옛 → 지금 번갈아(스크래치 `build/scratch/m/ab_win.sh` · `ab_win2.sh`) → `p6_regression.py runs build/perf/abw_old build/perf/abw_now` | 72/72 COMPLETED · MC-1 · MC-2 72/72 · `P6_REGRESSION[ab_window] compared=118 worse_over_10pct=24` |
| BENCH-08 A/B(headless 5회 번갈아) · 원인 좁히기(커밋 7 · 3회씩) | 20/20 · 42/42 COMPLETED · MC-1 · MC-2 모두 맞음 — 측정 기록 4.4 ③ |
| BENCH-09 퍼즐 · 월드 허브 원인 좁히기(커밋 5 · 4 — 3회 · 2회씩) + 진단 빌드 4 + `sample` | 모두 COMPLETED · MC-1 · MC-2 맞음(세션 합 235/235 — `regression/ab_conditions.json`) — 측정 기록 4.4 ① ② |
| `tools/ci/g --headless --path . --script <스크래치 locscan.gd>`(네 월드 번역 글에 BUG-0083 검사) | `LOCSCAN strings=1100 chars=29291 has_control_char_ms=2.65 has_markup_ms=0.14` |
| `tools/development/run_windowed_gate.sh --preflight`(18:06Z · 이후 60 s마다 화면 기록) | `WINDOWED_GATE RESULT: WAITING reason=display_too_small main=1920x1080 need=2560x1440` — 창 게이트 못 함(N-6M-13) |
| `caffeinate -dimsu tools/ci/run_ci.sh --phase 6 --rehearsal`(커밋 `050105e`, 깨끗한 트리, 18:06 ~ 19:42Z) | run `20261218T180657Z-050105e-x1cj` — `CI_VERDICT RESULT: FAIL failed_checks=3`(V2 · V5 = C6 · PR 안 `test_playcheck_contract` 1건 — N-6M-12, R3 = 창 시험 9개 not_executed) · testcase 1,880 · 시간 표본은 씀(§7) |
| `tools/ci/g … GdUnitCmdTool.gd --ignoreHeadlessMode -c -a res://tests/unit/tools/test_playcheck_contract.gd`(도구 고친 뒤) · `check_scripts.gd` · `boko_sep_check.gd` | 2 cases 0 failures · CHECK files=732 errors=0 · `BOKO_SEP_CHECK PASS 24/24` |
| 도구 고침 A/B: 옛(`050105e` 임시 작업 트리) ↔ 새 `run_p4_flow.sh --plan p6_boko --size 1280x720` 2회 번갈아(스크래치 `build/scratch/m/bs_ab.sh`) → `boko_sep_table.py` | 4/4 `AUTO_P4_01_VERDICT RESULT: PASS` · 모두 `rows=40 invalid=0 E1=40/40 E2=38/40 R1=38/40 R2=39/40`(old 12 · 13 · 12 · 12) · 잠김 0 |
| `caffeinate -dimsu tools/ci/run_ci.sh --phase 6 --rehearsal`(커밋 `ef726d2` — 도구 고침 + 표본 1 · 2 한도, 19:50 ~ 21:27Z) | run `20261218T195008Z-ef726d2-4hn4` — `CI_VERDICT RESULT: FAIL failed_checks=1`(R3 not_executed=9 — 창 시험) · testcase 1,880 · 실패 0(C6 · PR 안) · R1 missing 0 · PR1 · CU1 · M3 · S1 PASS · C6 2,995.8 s → 한도 다시(§7) |
| `caffeinate -dimsu tools/ci/run_ci.sh --phase 6 --rehearsal`(커밋 `464ce9a` — 3표본 한도, 21:28Z ~) | run `20261218T212838Z-464ce9a-tk6v` — `CI_VERDICT RESULT: FAIL failed_checks=1(R3 not_executed=9)` · testcase 1,880 · 실패 0(C6 · PR 안) · C6 2,763.3 s · PR 2,834.3 s · SCN-06 410.6 · 411.3 s(한도 표본 아님 — 끝 확인) |
| `tools/development/run_windowed_gate.sh --phase 6 --preflight`(22:2xZ) | `WINDOWED_GATE RESULT: READY phase=6 display=2560x1440>=2560x1440` → 마지막 커밋 위 창 게이트(결과 = 최종 응답) |

## 5. 측정 결과 (숫자는 측정 기록이 정본)

- **UI-016**: 덮개 밖 50 ms 넘는 틀은 "한 번 생기는 틀"뿐 — 메인 → 월드맵 첫 틀 ~97 ms · 보상 ~52 ms · 설정 열기 **~110 ms(> 100 — §5.8 넘음)** · 보코 상태 열기 52 ~ 59 ms · 배움 노트 열기 ~67 ms.
  보코 걷기 · 점프 · 성공 · 실패 · 대기 · 업적 토스트 · 바람방울 · 모달 닫기 · 쉬어 가기 카드 = 0. 덮개 안 300 ~ 460 ms(장면 바꿈).
- **E-14**: 닫으면 해제 — 미리보기 뷰포트 · 리그 90/90 풀림 · resource_count · node 처음 값으로. RSS는 첫 열기 +4 ~ 10 MiB, 10번 동안 +0.4 ~ +4.9 MiB 더(자원 수 그대로 — 판정 불가).
  월드맵 위에서 열 때 거의 매번 > 50 ms 틀 1개(최대 196 ~ 206 ms).
- **음악**: OggVorbis 압축 패킷(합 7.5 MB)을 통째로 메모리에 — 디스크 스트리밍 아님. 곡은 처음 틀 때 읽혀 Core 범위 캐시에 세션 내내. 곡만 바꿀 때 틀 최대 32 ~ 41 ms(50 넘음 0).
  두 바퀴: resource_count 342 그대로 · RSS 바퀴마다 +13 MiB(장면 쪽 — 판정 불가). RSS 최대 413.6 MiB(예산 600 안).
- **BUG-0064**: 80행 모두 유효(INVALID 0) · 카메라 고정 확인 · 규칙 ② 후보 통과 수 = §9 Q-6M-1.
- **회귀**(측정 기록 4절): VM · P5 headless 전환 · BENCH-00 · BENCH-02 허브 실제 · BENCH-03 월드맵 · W1 한 바퀴 전환 = 10 % 안. **넘음**: ① 퍼즐 화면(BENCH-09 A 편집만 · 실행 중) 여유 틀
  1.98 → 4.51 · 2.44 → 5.30 ms(+117 ~ +128 %) — `da44ea1`(P6-ED 1b)부터, 무늬 띠 · 색 묶음 찾기 · 블록 다시 그리기는 원인 아님, `sample`에 틀마다 GL 버퍼 만들기 · 지우기
  ② 월드 허브 여유 틀 +45 ~ +94 % · draw call +13 ~ 21 % — 공장 허브는 `9d2c0f9`(G-1′ W2 바람방울 8)부터, **반짝 입자(GPUParticles3D)를 끄면 1.80 ms로 돌아옴**
  ③ discover +10 ~ 12 %(66 ms — 예산 300의 22 %) — 두 계단, 뒤 계단 = BUG-0083 글 검사(직접 잰 2.65 ms).

## 6. 측정 조건 사건 (숨기지 않는다)

- **다른 프로젝트 시험 프로세스**: 이 단계 내내 파이썬 시험 프로세스 하나가 코어 하나를 ~100 % 썼다(이름이 바뀌며 다시 뜸 — 내 것이 아니라 끄지 않음). 시스템 CPU 10 s = 13 ~ 15 %로 MC-2 한도(≤ 15 %)
  바로 아래 — 런처가 실행마다 기다렸다 시작했다(중앙값 20 s · 최대 301 s, 부하 통제 실패 0).
- **화면 바뀜(14:18Z쯤)**: 주 모니터 2560x1440@144 → 1920x1080@60(N-6M-08). 창 측정 · 창 게이트(주 모니터 ≥ 2560x1440 필요 — `run_windowed_gate.sh` 1b)가 막혔다.
- **다른 작업 부하(14:36Z쯤부터)**: 브라우저 시험 · 빌드 프로세스가 들어와 1분 load 8 ~ 14 — 그 동안 잰 A/B 둘째 쌍은 쓰지 않았다(측정 기록 4.1).
- **P5 headless 한 번 부하 통제 실패**(15:05Z `robo_factory` r2 — CPU 77 % · 303 s 기다림): 빼고(`build/perf/p5h_m4_excluded/`) `--resume`으로 그 한 번만 다시 쟀다.
- **화면은 18:05Z까지 1920x1080@60 그대로**(`build/perf/display.log` — 14:50Z 뒤 60 s마다 기록이 모두 같음). 창 A/B는 이 화면에서 1280 창으로(N-6M-10).
- **CI 1회차가 내 도구의 계약 위반을 잡음**(18:54Z): 위 N-6M-12 — 고친 뒤 마지막 CI를 다시 돌렸다(§7).
- **주 모니터 돌아옴(22:24Z)**: `build/perf/display.log`에 2560x1440@144(주) + 1920x1080@60 — 창 게이트 preflight READY.
- 화면 잠김: 30 s마다 기록(`build/perf/screen_lock.log`) — 측정 동안 0번.

## 7. CI 시간 3표본 → 한도 (할 일 7)

headless `--phase 6 --rehearsal`(N-6M-13 — 창 게이트는 주 모니터가 작아 못 함). 시간은 `run.json` 단계 시간, SCN-06 = `test_full_game_autoplay` testcase 시간(C6 · PR 안 리허설 둘 다).
모두 깨끗한 트리(dirty false) · 다른 프로젝트 파이썬 시험 프로세스가 코어 하나를 쓰던 같은 기계 상태(§6).

| 표본 | run_id(커밋) | C6 s | PR s | SCN-06 s(C6 · PR 안) | testcase · 실패 | 판정 |
|---|---|---|---|---|---|---|
| 1(브리프 셋째) | `20261218T111417Z-faac11c-zwle`(P6-I1) | 2,800.5 | 2,835.5 | 410.7 · 411.6 | 1,880 · 0 | (P6-I1 실행) |
| 2 | `20261218T180657Z-050105e-x1cj` | 2,791.7 | 2,881.7 | 410.6 · 427.1 | 1,880 · 1(N-6M-12 — 0.08 s짜리 시험, 시간에 영향 없음) | FAIL 3(V2 · V5 · R3) |
| 3 | `20261218T195008Z-ef726d2-4hn4` | **2,995.8** | 2,811.2 | 410.6 · 410.5 | 1,880 · 0 | FAIL 1(R3 not_executed=9 — 창 시험) · R1 0 · PR1 · CU1 · M3 · S1 · G1 PASS |

- **C6**: 3표본 최대 × 5 = 2,995.8 × 5 = 14,979 > 9,900 → **15,000 s**(`TIMEOUTS["C6"]` · TEST_PLAN C6 줄). 이전 9,900 = P5-M 1,974.7 s × 5 — testcase 1,656 → 1,880 · 네 월드 SCN-06(~411 s) 따위로 ~1.5배.
- **PR**: 최대 × 5 = 2,881.7 × 5 = 14,409 → 14,500보다 **안쪽 한도 합**(worktree 120 + pre_import 60 + import 300 + modules 300 + tests 15,000 + status 120 + cleanup 120 = 16,020)이 커서 **16,100 s**.
- **SCN-06**: 최대 × 5 = 427.1 × 5 = 2,135 > 1,500 → **2,200 s**(`tests/scenario/test_full_game_playthrough.gd` 한도 상수 한 줄 — 그 줄 끝 주석에 근거).
- **W1 · W2**: 이 단계 창 표본 없음 → 그대로(3000 · 1500).
- 고친 차례: 표본 1 · 2로 C6 14,100 · PR 15,200을 넣은 커밋 `ef726d2` 위에서 표본 3을 쟀더니 C6이 2,995.8 s(× 5 = 14,979 > 14,100) → 3표본으로 다시 정해 이 메모와 같은 커밋에 넣었다.
  그 커밋(`464ce9a`) 위 headless CI는 한도 표본이 아니라 확인이다: run `20261218T212838Z-464ce9a-tk6v` — C6 2,763.3 s · PR 2,834.3 s(한도 15,000 · 16,100 안) · testcase 1,880 · 실패 0 · `CI_VERDICT RESULT: FAIL failed_checks=1(R3 not_executed=9)`.
  이 단계 끝 CI = 이 메모가 든 마지막 커밋 위 창 게이트(N-6M-13 — 결과는 최종 응답).
- `tools/ci/run_tests.sh` 기본 `TIMEOUT=9900` · `tools/ci/plug_rehearsal.py` 안쪽 `"tests": 9900`은 내 파일이 아님 → §8 정본 요청 6(CI는 `--timeout`을 넘겨 쓰므로 C6에는 영향 없음, PR 안쪽 시험 실행은 9,900 s가 상한으로 남는다 — 실측 ~2,900 s).

## 8. 정본 요청 (Queen이 반영 — 이 단계에서 PLAN · PERFORMANCE_PLAN · TEST_PLAN 본문은 고치지 않았다)

1. **PERFORMANCE_PLAN §7 — P6 측정의 BENCH 번호**: UI 끊김(전환 · 모달 · 보코 동작 · 알림) · 보코 상태 열고 닫기 · 음악 메모리를 BENCH-05 우산(`--p6`) 밑에 두었다(N-6M-01). 따로 번호(예: BENCH-10 UI 끊김)를 주거나 BENCH-05 정의에 P6 부분을 적어 달라.
2. **PERFORMANCE_PLAN §5.8 — 모달 열기 끊김**: "전환 중 끊김 — 덮개 밖 > 100 ms 0회"가 모달 열기에도 걸리는지 적어 달라(이번 설정 열기 107 ~ 119 ms · 보코 상태 월드맵 위 196 ~ 206 ms — M4 참고).
3. **PERFORMANCE_PLAN §10.1 P6 행 · §3.2**: 10 % 회귀 잣대는 M4에서 **같은 시각 A/B**(옛 커밋 작업 트리 ↔ 지금)로만 판단할 수 있다 — 같은 코드끼리도 몇 분 사이에 12 % 흔들림(N-6M-09). 회귀 조사 절차에 "10 % 넘으면 옛 커밋과 같은 시각 A/B"를 더해 달라.
4. **PERFORMANCE_PLAN §10.1 P6 행 기록 값**: 측정 기록 1 · 2 · 3 · 4절(M4 참고 — 판정 불가).
5. **REQ-UI-016 증거 줄**: "성능 측정 기록" = 이 측정 기록 1절(M4) — 기준 기기 측정은 아직 없음(Windows P6 런처 없음 — N-6M-03).
6. **CI 한도(§7)**: TEST_PLAN 고친 이력 줄(새 판 — "P6-M CI 시간 3표본 → C6 15000 · PR 16100 · SCN-06 2,200 s, W1 · W2 그대로") · `tools/ci/run_tests.sh` 기본 `TIMEOUT` 15000(4줄 주석 포함) ·
   `tools/ci/plug_rehearsal.py` `TIMEOUTS["tests"]` 15000(32줄 주석 포함)을 소유자에게 — 이 단계는 TIMEOUTS 줄 · TEST_PLAN 한도 칸 · SCN-06 상수 줄만 고쳤다.
7. **PERFORMANCE_PLAN §7 BENCH-05 · P5 기록 읽는 법**: `bench_worlds` 런의 측정 창(허브 체류)은 **마지막에 건너 들어간 다음 월드의 허브**다(결과 `content_stats.window_world` — 런 모험 섬 → 공장 허브).
   P5 기록 표의 "허브 draw call" 줄을 읽을 때 월드 이름을 측정 창 월드로 적어 달라(이번 회귀 표는 `런>측정 창` 꼴로 적음).
8. **PERFORMANCE_PLAN §3.2 실측 주의**: M4 실사용(vsync 켬 + max_fps 60) 틀 시간은 화면 주사율에 매인다(144 Hz ~28 ms · 60 Hz ~25 ms, 16.7/33.3 섞임) — 회귀 비교의 틀 비용은 여유 측정으로 본다고 적어 달라.

## 9. Queen 결정 요청 · 확인 요청

- **Q-6M-1 BUG-0064 규칙 ②**(측정 기록 6절 — 80행, Compact · Regular 각 40): 옛 제안(ΔL* 중앙값 ≥ 15 ∧ p10 ≥ 5) = 27/80 — 명도만 보는 잣대는 색상으로 갈리는 퍼즐 짝을 거의 다 떨어뜨린다.
  - **(가) E1** 가장자리 ΔE00 중앙값 ≥ 20 ∧ p10 ≥ 10 → **80/80**. 다 통과 — 눈으로 갈림이 약한 공장 허브 라벤더(회색 바닥)도 통과해 잣대 노릇을 못 한다.
  - **(나) E2** 가장자리 ΔE00 중앙값 ≥ 25 ∧ p10 ≥ 13 → **75/80**. 떨어짐: 모험 섬 허브 금빛(두 창 — ΔE00 20.8 · 21.4) · 숲 허브 라벤더(두 창 — 20.0) · 숲 퍼즐 라벤더(Regular — p10 10.7).
  - **(다) R1** 가장자리 ΔE00 p10 ≥ 13 ∧ 영역 ΔE00(몸 ↔ 둘레 바닥) ≥ 12 → **76/80**. 떨어짐: 공장 허브 라벤더(두 창 — 영역 8.5 · 7.2, 눈으로도 약함) · 숲 퍼즐 바다(Compact — 영역 10.1) · 숲 퍼즐 라벤더(Regular — p10 10.7).
  - 제안: **(다) R1** — 눈으로 약하다고 본 칸(공장 허브 라벤더)을 떨어뜨리는 유일한 후보이고, 영역 지표는 안티에일리어싱에 덜 흔들린다. 어느 쪽이든 떨어진 칸의 처리(색 · 바닥 · 윤곽선)는 결함 소유자 몫 — 결함 파일은 고치지 않았다.
- **Q-6M-2 설정 열기 ~110 ms**(측정 기록 1절 — §5.8 "덮개 밖 > 100 ms 0회" 넘음, M4 참고 · 5/5회 두 창): 원인 추정 = 탭 7개를 한 틀에 다 만듦(코드 읽기 — 확인 안 함). Core 동결이라 고치지 않았다 — 고칠지(보이는 탭만 먼저 · 나머지는 다음 틀) · 예산 대상인지(정본 요청 2) 결정.
- **Q-6M-3 보코 상태 월드맵 위 열기 196 ~ 206 ms**(측정 기록 2절 — 열 때마다 > 50 ms 틀 1개, 허브 위보다 잦음): 3D 미리보기 뷰포트 · 리그를 열 때마다 새로 만드는 값(ADR-0024 "닫으면 해제"의 대가) — 그대로 둘지(해제 우선) 결정.
- **Q-6M-4 RSS가 처음 값으로 돌아오지 않음**(보코 상태 10번 +3 ~ 5 MiB · 음악 흐름 바퀴마다 +13 MiB — 자원 · 노드 수는 그대로): 누수 판정 불가(macOS RSS). P7 기준 기기에서 긴 놀이 RSS 추이를 재는 항목으로 둘지.
- **Q-6M-5 퍼즐 화면 여유 틀 ×2.2**(측정 기록 4.3 · 4.4 ① — 편집만 1.98 → 4.51 ms · 실행 중 2.44 → 5.30 ms, M4 1280 창 low; 실사용 p95 +13.8 % · fps_avg −22 %): `da44ea1`(P6-ED 1b — 코드 `e3a61dc`)에서 들어옴.
  무늬 띠 · 색 묶음 찾기 · 블록 다시 그리기는 원인 아님(진단 빌드), `sample`에 틀마다 GL 버퍼 만들기 · 지우기 · 가상 메모리 할당 — 어떤 2D 노드가 틀마다 그리기 명령을 새로 만드는 것으로 추정.
  RD-LOW에서 퍼즐 화면 예산(§5)을 위협할 수 있다 — **P6-ED(또는 다음 Phase 편집기 몫)에게 기호 있는 빌드로 원인 노드 찾기 · 고치기를 맡길지**, P7 기준 기기 측정까지 둘지 결정.
- **Q-6M-6 바람방울 반짝 입자 비용**(4.4 ② — 공장 허브 여유 틀 1.78 → 3.45 ms, 반짝을 끄면 1.80): 방울마다 GPUParticles3D 둘이 늘 돈다(허브당 방울 8 → 입자 이미터 16, Compatibility 렌더러).
  설계대로 더한 콘텐츠의 새 비용이다(D-110 OD-28) — 그대로 둘지, 반짝을 가까울 때만 · 화면에 보일 때만 켜거나 CPUParticles · 한 이미터로 묶는 고치기를 P6-AR 몫으로 줄지 결정(P7 RD-LOW 측정으로 판단해도 됨).
- **Q-6M-7 discover +10 ~ 12 %**(4.4 ③ — 66 ms, 예산 300 ms의 22 %): 뒤 계단은 BUG-0083 글 검사(GDScript 글자마다 — 네 월드 2.65 ms 직접 잼). 예산 안이라 그대로 둬도 된다고 본다 —
  줄이려면 Core(LocKey의 has_control_char — 정규식 한 번 또는 PackedByteArray 검사)라 Core 동결 뒤 다음 Core 판에서. 첫 계단(`d0596e4..794107d` ~+3 ms)은 원인 못 찾음.
- **Q-6M-8 창 게이트(R3 · W2) · W1 · W2 한도**: 주 모니터가 1920x1080이던 동안 창 표본을 못 모아 W1 · W2 한도는 그대로 두었다(N-6M-13). 마지막 커밋 위 창 게이트 1번(결과 = 최종 응답)의
  W1 · W2 시간은 표본 1개 — 한도(3000 · 1500)를 다시 정할 표본 셋은 다음 창 게이트들에서 모아 달라(P5-M 최대 580.3 s · 160.4 s × 5 = 2,902 · 802 — W1이 testcase 증가로 늘었을 수 있다). W2 기준 그림 후보는 Queen 몫.
