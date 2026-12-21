# Phase 7 단계 4 — P7-M2 메모 (M4 측정 2차 · 마지막 빌드) (작업자 메모, 정본 아님)

> 지시: Queen → P7-M2(2026-12-20 — PHASE7_PLAN 단계 4 맥 몫, D-149). 기준 = HEAD `0efcd3ef`(태그 `core-v0.3.3` = `f5306fc2` + 문서만 — BRIEF · PHASE7_PLAN).
> 화면 조건 바뀜: **사용자 결정 — 이하 "화면 결정"**(Queen 알림 2026-12-20 · 결정 번호는 Queen이 BRIEF에 매긴다 — 이 브랜치 BRIEF는 D-150까지라 R1 REF-D 때문에 번호를 적지 않음) — 2560x1440 대신 **1920x1080 @ 60 Hz · 모니터 하나**(C22F390). D-143 Q-M-1을 2차에서 바꾼다. 1차와 나란히 둔 값은 모두 **"화면 조건 다름 — 직접 비교 아님"**.
> 읽은 것: PERFORMANCE_PLAN v0.6.3 2.4 · 3 · 7.3 · 8절, BRIEF D-143 ~ D-150, PHASE7_NOTES_M(1차) · I1(2 · 3.2 · 8절), 1차 보고서 `docs/release/perf/2026-12-20_M4-DEV_P7_m1.md`,
> `tools/ci/check_required_tests.py` `EVIDENCE_SPEC[7]`, `tools/performance/p7m_archive.py` · `p7m_ab.sh` · `p7m_ab_table.py`, `tests/performance/launcher/run_matrix.sh` · `run_bench.sh`, 결함 BUG-0089 · BUG-0097.
> 기기 = 개발 맥 M4-DEV(등급 `ref_dev` — **기준 기기 아님**). 이 메모의 모든 맥 값은 **"참고(기준 기기 아님)" — 실측 M4**다. 보고서 = `docs/release/perf/2026-12-21_M4-DEV_P7_m2.md`.

## 0. 진행 표

| # | 할 일 | 상태 | 시각(UTC) | 근거 |
|---|---|---|---|---|
| 0 | 마지막 빌드 · 도구 고침 · 감시 · 관문 스크립트 | 끝 | 빌드 19:43:22Z | 1 · 3절 |
| 0a | 2560x1440 화면 기다림 | 화면 결정으로 멈춤 | 19:52:32Z ~ 20:34:50Z(42 min) | 1절 |
| 1 | I1 효과 A/B(`437af16` → `0efcd3e`, P6 + 네 월드 전환) | 끝 — 52/52 · 유효 52 | 20:35:21Z ~ 21:30:02Z(54 min 41 s) | 2절 |
| 2 | Phase 7 전체 A/B(`3f90687` → `0efcd3e`, 1차와 같은 72실행) | 끝 — 72/72 · 유효 69 · 무효 3(부하 통제 실패) | 21:30:12Z ~ 22:57:02Z(1 h 26 min 50 s) | 2절 |
| 3 | `p7`(마지막 빌드) | 끝 — 140/140 · `check=ok` · 부하 실패 0 | 22:57:12Z ~ 01:07:45Z(2 h 10 min 33 s) | 4절 |
| 4 | PT-05 soak 2 h | 끝 — `PT05_RESULT: MET`(macOS 몫) · 178바퀴 | 01:07:55Z ~ 03:09:12Z(2 h 1 min 17 s · 실행 7,202.7 s) | 5절 |
| 5 | PT-02 스테이지 패스 | 끝 — `PT02_OVERALL: MET` | 03:09:22Z ~ 03:17:23Z(8 min 1 s) | 5절 |
| 6 | 판정 · 보관 · 보고서 · 메모 · R1 · R2 · E 게이트 · 커밋 · CI | 끝 | 03:17Z ~ | 6 ~ 9절 |

측정 전체 20:35:21Z ~ 03:17:23Z = **6 h 42 min 2 s**(266실행 · 다섯 계획을 사이 10 s로 이어 돌림).

## 1. 준비 · 화면 조건

- **마지막 빌드**: `tools/development/build_windows_bench.sh --step macos-local`(워크트리 `build/godot_templates/4.7.2-stable/` = 메인 저장소 템플릿 내려받기를 가리키는 링크 + `verify.json` 사본 — SHA-512 공식 값과 맞음) →
  `build/bench_builds/macos_0efcd3e/`(메인 저장소 — 있던 빌드는 건드리지 않음). `build_info.json`: 커밋 `0efcd3e` · `git_dirty: false` · 내보내기 로그 알려진 무해 줄 6. 실행 파일 `6135ad13…`
  · `override.cfg` · `run_bench.sh` · `run_matrix.sh`는 `macos_3f90687` · `macos_437af16`과 바이트가 같다 — 세 빌드는 PCK만 다르다. `tests/performance/`는 `3f90687` · `437af16` · HEAD에서 같다 → A/B 차는 제품 코드 몫.
- **화면 기다림(1차 지시 Q-M-1 = 2560x1440)**: 관문 스크립트가 19:52:32Z부터 화면 조건만 못 맞춰 기다렸다(연결 화면 = 1920x1080@60 하나). Queen 알림(기다리는 동안 보고하지 말 것) 뒤 조용히 기다리다가,
  **화면 결정**(사용자 — 1920x1080 C22F390으로 잰다)을 받고 20:34:50Z에 멈춘 뒤 관문 조건을 "주 1920x1080 · 다른 화면 없음"으로 바꿔 20:35:11Z에 다시 띄웠다. 기다리는 동안 측정 실행은 없었다.
- **화면 결정 반영**: ① 비교는 2차 안 같은 시각 A/B 둘만 ② BUG-0089 · 0097 재검증은 2차 A/B만으로(437af16이 이 해상도에서 재현하는지 먼저 봄 — 둘 다 재현, 보고서 5절) ③ 화면 조건을 결과(`device.display`) · 보고서 머리 · 이 메모에 적음 ④ 규칙 · 한도 · 예산 · 반복 수 그대로.

## 2. 방법 · 지킨 조건

- **같은 시각 A/B**: `tools/performance/p7m_ab.sh`(1차 도구) — 묶음 안에서 반복마다 홀수 = 전 → 후, 짝수 = 후 → 전, 실행 사이 10 s. Phase 7 전체 = 기본 묶음(1차와 같은 72실행 · 같은 순서 · 같은 쪽 — 마른 실행으로 1차 보관본 `ab_plan.json`과 같음을 확인).
  I1 효과 = `--only p6,transition`(P6 `ui` · `status` 각 3반복 + ④ BENCH-05 네 월드 전환 5반복 — 3절).
- **관문(측정 블록마다 — scratchpad 스크립트, 커밋 안 함)**: ① 화면 = 주 1920x1080 · 다른 화면 없음(`system_profiler -json SPDisplaysDataType`) ② 잠김 아님(`CGSSessionScreenIsLocked` 없음) ③ 다른 Godot · BoKo 프로세스 · 다른 CI · GdUnit 실행 0
  ④ **입력 없음 ≥ 90 s**(`ioreg -c IOHIDSystem` HIDIdleTime) ⑤ `run_bench.sh --check-conditions` CPU 10 s ≤ 15 % ⑥ 이 셸 nice 0. 다섯 블록 모두 첫 확인에서 통과(쉼 6,725 ~ 30,366 s · CPU 4 ~ 10 %).
- **실행 중 감시**: `caffeinate -dims`(관문 스크립트 수명 — 끝나고 멈춤 확인) · 5 s마다 관찰기(쉼 시간 · 잠김 · 맨 앞 앱 · 벤치 pid:nice:PRI, 30 s마다 화면) → 블록이 끝나면 실행마다
  기록 구간(`conditions.json` 시각 ~ `rss.csv` 끝)과 대조해 입력(쉼 시간 줄어듦) · 잠김 · nice ≠ 0 · 관찰 없음 · `device.display` ≠ 1920x1080 중 하나라도 있으면 무효로 옮기고 다시 돌리는 고리. **걸린 실행 0 → 옮김 0 · 다시 돌림 0.**
- **App Nap**: 측정 시작 때 `defaults write BoKo_bench NSAppSleepDisabled -bool YES`(1차와 같은 실행 파일 이름 도메인) → 다섯 블록 모두 끔. 끝나고 키 지움 + 값 없는 도메인 파일 `~/Library/Preferences/BoKo_bench.plist`도 지움(`{}`만 있던 것 — 1차가 남긴 것과 같은 꼴, `defaults read BoKo_bench` = Domain not found).
- **nice**: 하네스 배경 실행이라 zsh `BG_NICE`가 걸리지 않음(1차 Q-M-3의 nice 5 어긋남 없음). 관찰 벤치 표본 3,345개 모두 nice 0.

| 블록 | 관찰 표본 | 벤치 표본 · 맨 앞 | nice | 잠김 | 쉼 최소 s | 화면 표본 |
|---|---|---|---|---|---|---|
| i1 | 639 | 429 · 424 | 0 | 0 | 6,725 | 106 모두 1920x1080@60 하나 |
| ab | 1,010 | 465 · 458 | 0 | 0 | 10,018 | 168 〃 |
| p7 | 1,527 | 954 · 941 | 0 | 0 | 15,237 | 255 〃 |
| soak | 1,417 | 1,410 · 1,410 | 0 | 0 | 23,079 | 236 〃 |
| stages | 94 | 87 · 87 | 0 | 0 | 30,367 | 16 〃 |

맨 앞이 아닌 벤치 표본 25개는 모두 프로세스가 막 뜬 첫 표본(창이 앞에 오기 전 — 맨 앞 = SystemUIServer 등).

- **무효 실행(지우지 않음 · 표에서 뺌)**: 입력 · 잠김 · 화면 0. **부하 통제 실패(MC-2) 3** — ab 후 쪽 P6 `ui` r1(22:09:10Z) · P6 `status` r2(22:24:10Z) · BENCH-08 온 r1(22:41:03Z), CPU 10 s 65 · 69 · 67 %로 300 s 기다린 뒤 진행.
  무슨 프로세스인지 모른다(관찰기가 프로세스 목록을 적지 않음 · 내 것 아님 · 건드리지 않음). 1차 방식대로 다시 돌리지 않았다 → ab 후 쪽 P6 `ui` n = 2 · `status` 20열기 · 부팅 온 n = 4(Q-M2-5).
- **MC-1**: 모든 실행 다른 Godot · BoKo 실행 파일 0. CI · GdUnit은 측정 동안 돌리지 않았다(9절 CI는 측정 뒤).

## 3. 도구 고침(실행에 필요 — 설명)

- **`tools/performance/p7m_ab.sh`** — ④ 전환 묶음 더함: I1 효과(전환 2 ~ 3틀 길어짐 — I1 메모 8절 확인 요청)를 같은 시각 A/B로 보려면 BENCH-05 네 월드 전환이 묶음에 있어야 했다.
  `--only`가 쉼표 목록(headroom · p6 · boot · transition)을 받고, transition은 `--only`로만 켠다(기본 = 1차와 같은 72실행 · 같은 순서 — 마른 실행으로 1차 `ab_plan.json`과 같음 확인). 전환 실행 = `--world <id> --modules real --timeout 600`,
  반복 `--reps-transition`(기본 5 = §3.2 · `p7` ⑤와 같음). **실행 태그를 `fs`로 짧게** 했다(보관 경로 길이 — 6절). `ab_plan.json`에 `transition` 반복 수 · `groups` 칸.
- **`tools/performance/p7m_ab_table.py`** — ④ 표(결과 최상위 `transitions[]`: 지표 · 월드 · 진입 · 스테이지마다 ms · 틀 수 · 전환 중 최대 틀 · 덮개 밖 > 100 합 · 실패)와 P6 표의 "> 100 표본"(§5.8 — 표본마다 덮개 밖 최대 틀이 100 ms를 넘은 수 / 표본 수) 열.
  `content_stats.transitions`는 정수(수)라 쓰지 않는다. 1차 보관본으로 회귀 확인: 65행 · 값 그대로 + 새 열(보코 상태 월드맵 위 20/20 → 30/30 · 메인 → 월드맵 2/2 · 3/3 — 1차 보고서 값과 맞음).
- 판정 도구 · 런처 · 제품 코드는 고치지 않았다. 도구 코드가 바뀌어 측정 뒤 `tools/ci/run_ci.sh --phase 7`을 돌렸다(9절).

## 4. 결과 요약(보고서가 정본 — 여기는 줄임)

- **판정**: PT-05 MET(macOS 몫 · 178바퀴 · footprint L-4 +4.58 MiB/h · L-5 +20.7 MiB) · PT-02 MET(`PT02_OVERALL: MET` · 줄어든 월드 1 — 1차와 같은 자리) · PT-01 `REFERENCE_ONLY exact=ok budget=ok reps=ok transitions=80` ·
  PT-03 `REFERENCE_ONLY scenes=13 over_design=0`(세 폴더 14 · 0) · PT-04 `REFERENCE_ONLY scenes=4 reps=ok` · PT-06 `COMPLETE over=2`(`vm_sim_ms_p95` 2.11 · 2.04 > 2 — 실사용). J2가 고친 J-1 · J-2 · J-3 표시는 이번 출력에 나오지 않았다.
- **Phase 7 전체 A/B**: 카드 열림 퍼즐 여유 fps +34.8 %(같은 행 **1 % low −10.7 %** — 단계 6 P7-P 보충, R-α M1) · 허브 +14.0 % · 메뉴 그대로 · 메인 → 월드맵 126.0 → 14.4 ms · 보코 상태 월드맵 위 100 넘음 30/30 → 0/20 · 설정 열기 164.8 → 93.0 ms(전 쪽 3실행 중 2실행은 MC-2를 100 s 기다린 뒤 — 깨끗한 1실행 130.2 대비 약 −29 %, 보고서 4.1절 · R-α M3) · 부팅 셸 `boot_ms` +20 %(예산 안).
- **I1 효과 A/B**(단계 6 바로잡음 — 이름과 달리 `437af16` → `0efcd3e` 범위 전체의 차이: I1 + D-142 발자국 숫자 + I2 판 글자, R-α L-M · 보고서 4.2절): 메인 → 월드맵 134.3 → 12.8 ms(3/3 → 0/3) · 보코 상태 월드맵 위 191.6 → 48.0 ms(30/30 → 0/30) · **배움 노트 열기 66.0 → 112.5 ms(0/3 → 3/3)** · 전환 처음 아닌 것 틀 +1 ~ +6 · +48 ~ +198 ms(최대 +23.9 % — stage_exit · I1 메모의 "2 ~ 3틀"보다 김 — 예산 안).
- **결함 재검증(화면 결정 ② — 2차 A/B만)**: BUG-0097 — 437af16 이 해상도에서 재현(3/3) → 마지막 0/8. **BUG-0089** — 보코 상태 몫 재현(30/30) → 0/80, **설정 몫 마지막 2/8 남음**(103.2 · 112.4 ms). 제안은 8절.

## 5. soak · 스테이지 패스 메모

- soak: 1차와 같은 계획(`--plan soak`) · 7,202.7 s · 바퀴 중앙값 37.9 s · Run/Stop/Reset 8,900 · 언어 전환 356 · 일시정지 178 · ERROR · WARN 0. footprint L-5 +20.7은 기준점(3바퀴 495.6 MiB)이 낮은 값이라 커진 몫 — 검사점 범위 490.9 ~ 518.1, 90바퀴 뒤 기울기 +1.15 MiB/h.
  RSS는 1차처럼 크게 떨어진다(471 → 158 MiB — macOS 압축 몫으로 봄).
- stages: 44스테이지 + 허브 4 · 줄 50. adventure_island 허브 s03 뒤 −1 · s05 뒤 −5(1차와 같은 자리 · 같은 수 — 1차 Q-M-5의 노드 목록 계측이 없어 무엇인지 여전히 모름). footprint 최대 528.6 MiB(설계 상한 아래).

## 6. 보관(§7.3)

- `python3 -I tools/performance/p7m_archive.py build/perf/<결과 이름> docs/release/perf/data/2026-12-21_M4-DEV_P7/<결과 이름> --repo .` × 5:
  i1 523파일 · 줄임 0 / ab 723 · 40 / `p7` 1,404 · 73 / soak 15 · 0 / stages 15 · 0 — 절대 경로 바꿈 0(결과 · `device.json` · `stdout.log`에 사용자 경로 없음 — 아래 grep으로 다시 확인).
  + 판정 출력(pt01 · pt03 · pt04 · pt06 · i1 쪽마다 pt01 · pt05 · pt02) · A/B 표 둘 · summarize `tables.md` · `summary.json`(`runs_reduced.json`은 뺌 — 다시 만들 수 있음) + `pt03_p7_soak/`.
- 합 **20,505,784 바이트 · 2,709파일**(30 MB 아래) · 파일 목록 SHA-256 `e3015912ad401af7e7bfe7d8654fbfcf68646614cd768846ef6f1416ae09ca13` · `ARCHIVE_MANIFEST.json` SHA-256은 보고서 머리 표.
  `ab.log` · `matrix.log` · `home*/`는 보관본에 없다(도구 규칙). 원본 = 메인 저장소 `build/perf/2026-12-21_M4-DEV_P7_*`(git 밖 — 지우지 않음). 무효로 옮긴 폴더 없음(`build/perf/_m2_invalid` 비어 있음).
- **보관 폴더 이름 · 255자 점검(Queen 승인 — 선택 a)**: 처음 지시 이름 `docs/release/perf/data/2026-12-21_M4-DEV_P7_r2/`로 보관하자 `git` 경로 최대가 **256자**였다(i1 전 쪽 `before_437af16` 아래 BENCH-05 `transition_adventure_island` r1 ~ r5 결과 JSON 5개 —
  실행 폴더 · 파일 이름을 런처가 월드 id로 짓는다. 미리 셈한 254는 2자 틀렸다). 결과 이름 · 실행 이름 · 원본과의 대응을 바꾸지 않으려고 Queen에게 물었고, **`_r2`를 뺀 `2026-12-21_M4-DEV_P7/`**(1차 `2026-12-20_M4-DEV_P7/`와 같은 꼴 · 날짜로 갈림)로 정했다 → 최대 **253자**.
  보관본 안의 결과 이름은 모두 `_P7_<계획>_<commit7>` 그대로(§7.3 · PERF-DATA `_P7`).
- **개인정보**: 보관본 · 판정 출력 전부에서 사용자 홈 · 외부 볼륨 · 임시 폴더 절대 경로 꼴 · 사용자 이름 · 컴퓨터 이름 0건(커밋 전 grep). `device.json`은 모델 · 컴퓨터 이름을 적지 않는다(`model_recorded: false`).

## 7. 그 밖 · 관찰

- **배율 1.0 허브가 0.75보다 빠름**: `p7` BENCH-02 여유 p50 1.0 = 2.44 · 0.75 = 3.53 · 0.5 = 3.39 ms, draw call 62 · 85 · 85. 배율 1.0 실행에서 draw call이 적다(까닭 확인 안 함 — 3D 배율 경로 차이로 보임, 추정). PT-06 병목 판단("GPU 채움 한계 아님")은 그대로.
- **부팅 +6.7 % · 셸 `boot_ms` +20 %**(Phase 7 전체 A/B): 예산 안. 2차 I1 A/B에 부팅 묶음이 없어 437af16 → 마지막 몫인지 가르지 못한다(Q-M2-4).
- **SCN06-3RUN**: 돌리지 않음 — TEST_PLAN이 게이트 커밋(단계 7 · Queen)에서 요구하는 GdUnit 세 번 실행이고, 측정 중 GdUnit 금지(MC-1)와 겹친다.
- **E 게이트 PERF-REPORT INCOMPLETE 까닭**(측정 전 확인 · 내 몫 아님): Queen의 `2026-12-20_RD-LOW-01_P7_r1.md`에 executor · datetime · build · raw_sha256 · 판정 열이 없어 `incomplete=1`. m1 · m2 보고서는 칸을 다 갖췄다(9절).

## 8. Queen 결정 요청

- **Q-M2-1 BUG-0097 상태**: 437af16이 1920x1080에서도 재현(3/3 · 132.8 ~ 136.0 ms)하고 마지막 빌드는 0/8(≤ 21.7 ms) · 전환 160개 덮개 밖 100 넘음 0 → **측정 근거 충족, `검증됨` 제안**(M4 참고 · INDEX 1절 뜻대로 게이트 CI 통과 뒤 Queen이 바꿈).
- **Q-M2-2 BUG-0089 상태**: 보코 상태 몫은 재현(30/30) → 0/80으로 고침 확인. **설정 몫은 마지막 빌드에서 2/8이 100 ms를 넘는다**(103.2 · 112.4 — 437af16 3/3 · 3f90687 3/3) → **`검증됨` 제안 안 함**.
  ⓐ `분석됨`으로 되돌리고(D-143 선례) 설정 몫을 남은 일로 적기 또는 ⓑ 설정 몫을 새 결함으로 떼고 BUG-0089를 보코 상태 몫으로 좁혀 `검증됨` — 결정 바란다. 1차(2560x1440)의 437af16 설정 58 ~ 65 ms와의 차는 화면 조건 다름 — 직접 비교 아님(결론 없음).
- **Q-M2-3 새 결함 후보 C-M2-1 — 배움 노트(`learning_guide` 블록 탭 · 허브 위) 열기 첫 틀 > 100 ms**: 같은 시각 A/B 437af16 0/3(62.9 ~ 69.3) → 마지막 3/3(108.1 ~ 113.1, +70.6 %) · `p7` 3/3(102.9 ~ 119.5) · ab 유효 0/2(71.1 · 93.8).
  마지막 유효 8실행 중 6번 · 열린 첫 틀 하나만. 437af16 → 0efcd3e 사이(I1 · D-142 · 0.3.3) 회귀 후보 — 원인 분석 안 함 · 심각도 추정 하. 번호 · 배정은 Queen.
- **Q-M2-4 부팅 셸 `boot_ms` +20 %**(3f90687 → 마지막 · 예산 안): 어느 바뀜 몫인지 볼지(`p7m_ab.sh --only boot`로 437af16 대 마지막 — 약 25 min).
- **Q-M2-5 ab 후 쪽 부하 통제 실패 3**: 1차처럼 다시 돌리지 않았다(P6 `ui` n = 2 · 부팅 온 n = 4). 근거가 되는 결함 재검증 값은 I1 A/B(유효 52/52)와 `p7`(부하 실패 0)에 있어 판정에 빠짐이 없다고 보나, 채울지 결정 바란다.
- **Q-M2-6 PT-06 `vm_sim_ms_p95` 넘음 2**(실사용 2.11 · 2.04 > 2 — 경고): 실사용 틀이 길어 한 틀에 VM 단계가 몰리는 몫(추정). 기준 기기 RD-LOW 값과 함께 볼지.

## 9. 검사 · CI

(모두 측정이 끝난 뒤 — 측정 중 CI · GdUnit 없음)

- **R1** `python3 docs/_shared/review/r1/run_all.py` → exit 0 `R1 ALL PASS checks=192 passed=192 findings=0`. 처음 돌렸을 때 `REF-D` MAJOR 1(이 메모 · 보고서의 화면 결정 번호 — 이 브랜치 BRIEF는 D-150까지) → 번호 대신 "화면 결정"으로 적고 다시 돌려 통과.
- **R2** `python3 docs/_shared/review/r2/run_all.py` → exit 0(출력 `docs/_shared/review/r2/out/`을 다시 써서 `git checkout docs/_shared/review/r2/out/`로 되돌림).
- **R4** `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>` → `R4 ALL declared=665 extracted=665 ok` · `PLANNED_TESTS RESULT: PASS total=665 r4=pass`.
- **E 게이트** `python3 -I tools/ci/check_required_tests.py --evidence --phase 7 --repo .` → `REQUIRED_EVIDENCE RESULT: INCOMPLETE phase=7 items=10 present=6 incomplete=1 not_run=3`(측정 전과 같음).
  PERF-DATA · PT02 · PT03 · PT04 · PT05 · PT06 = PRESENT. **PERF-REPORT INCOMPLETE = `2026-12-20_RD-LOW-01_P7_r1.md` 몫**(그 파일만 executor · datetime · build · raw_sha256 · verdict_column 빠짐 — 판정기 함수로 파일마다 확인: m1 · m2 빠짐 0). SCN06-3RUN · GATE-RUN · PHASE-REPORT = NOT_RUN(게이트 몫).
- **개인정보 · 경로**: 커밋 전 더한 줄 전부(`git diff --cached -U0`의 `+` 줄)에서 사용자 홈 · 외부 볼륨 · 임시 폴더 절대 경로 꼴 · 사용자 이름 · 컴퓨터 이름 grep 0줄(지시의 grep 그대로 — 패턴 글자는 이 메모에 적지 않음) · 스테이징한 보관본 파일 목록 대조(`ARCHIVE_MANIFEST.json`의 보관본 SHA-256 = `git show :<경로> | shasum -a 256`) · `git ls-files` 경로 최대 길이 — 아래 커밋 기록.
- **커밋** `e047929d`(도구 고침 둘 · 보관본 · 보고서 · 이 메모) — 스테이징한 보관본 2,680파일을 `ARCHIVE_MANIFEST.json` 다섯과 대조(`git show :<경로>` SHA-256 = 목록 값, 어긋남 0 · 빠짐 0) · 더한 경로 최대 253자(저장소 전체 최대 255 = 앞선 RD-LOW 보관본 파일).
- **CI**(도구 코드가 바뀌어서 — 측정이 모두 끝난 뒤, 커밋한 깨끗한 트리) `tools/ci/run_ci.sh --phase 7` → run `20261221T033224Z-e047929-2gv5` · `CI_VERDICT RESULT: FAIL failed_checks=3` —
  **예상한 FAIL 3만**: PR1 `not_run` · R3 `not_executed=10 failed=0` · R5 BUG-0064(`gdunit_wnd` — 창 몫). 나머지 판정 통과(G1 `commit=e047929dc434 dirty=False phase=7` · R1 `required=664 missing=0` · R2 `dup=0 orphan=0 placement=0` · R4 `planned_total=665` · S1 44/44 · GdUnit4 testcase 1947).
- 이 줄과 절 번호 몇 개(보고서 · 메모의 교차 참조)는 CI 뒤 문서만 고친 둘째 커밋으로 더했다(R1 다시 통과 확인).
