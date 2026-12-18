# Phase 6 단계 4 작업자 브리프 — P6-M 측정 (Queen, 2026-12-18)

> PLAN 작업 분해 "4 P6-M" 행 + PLAN E-14 + D-121(BUG-0064 다시 재기). 단계 4는 단계 5·6(반박 검토 · 수정 · Core 0.3.1) 뒤로 밀렸다(D-118) — **측정 대상 = Core 0.3.1 main(`core-v0.3.1`)**.
> 공통 규칙 · 보고 꼴 = `PHASE5_STEP4_BRIEF.md` 0절 · 3절과 같다(메모 `docs/phase-reports/PHASE6_NOTES_M.md` · 커밋 신원 xgeekover noreply · 끝 줄 두 개 · 추가 줄 개인 경로 0).
> 결정 = `docs/_shared/BRIEF.md` D-118 · D-121. 측정 정본 = `docs/quality/PERFORMANCE_PLAN.md`(§3 MC-1~MC-8 · §5 예산 · §7 BENCH · §8 PT · §10). 이 브리프와 PLAN이 어긋나면 이 브리프가 이긴다.

## 0. 조건

- **혼자 돈다**: 이 단계 동안 같은 기계에서 다른 작업자 · CI가 Godot을 돌리지 않는다(Queen 보장). 벤치는 **런처**(`tests/performance/launcher/run_bench.sh` · `run_matrix.sh`)로만 — MC-1 · MC-2를 실행마다 기록한다. SKIPPED면 기다렸다 다시(PLAN §3.1), 끝까지 안 되면 적고 Queen에게.
- **깨끗한 빌드(MC-6)**: 벤치 빌드 · 창 CI는 **커밋된 깨끗한 트리**에서만. 벤치 장면 · 도구를 고쳤으면 먼저 커밋. 표마다 빌드 커밋.
- **가져오기 캐시**: 작업 트리에서 Godot을 처음 돌리기 전에, 그리고 새 `class_name` 파일을 더한 뒤에 `godot --headless --path . --import`(D-121 — 낡은 `.godot/` 클래스 캐시로 대리 점검이 전부 시작 실패한 일이 있었다. CI는 C1에서 스스로 한다).
- **창**: 지금 화면이 풀려 있다(주 모니터 2560×1440). 창 측정 전마다 `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`(줄이 없거나 No = 풀림). 잠기면 잠긴 채 잰 값을 쓰지 않는다 — 10분 상한 기다림 루프, 계속 잠기면 headless로 할 수 있는 몫을 먼저 하고 Queen에게 한 줄. 모두 `caffeinate -dimsu`.
- **기준 기기 아님**: 이 Mac(M4-DEV) 값은 "실측 M4, 기준 기기 아님 — 참고"(PLAN §10.2). 예산 대조는 경고로. RD-LOW(Windows)는 사람 몫 — zip(5번)으로 넘긴다.
- **Core 동결**: `core/ presentation/ localization/ assets/ addons/ project.godot export_presets.cfg` · `modules/**`를 고치지 않는다. Core 계측이 꼭 필요하면 **멈추고 Queen에게**(Core PATCH는 Queen 결정).

## 1. 할 일

1. **UI-016 끊김 기록**(REQ-UI-016 "UI 전환 · 캐릭터 동작에 애니메이션이 있고 목표 프레임에서 끊김이 없다(성능 측정 기록)"): 창 모드 Compact 1280×720 · Regular 1920×1080에서 프레임 시간 기록 — ① 화면 전환(메인 → 월드맵 → 허브 → 스테이지 → 보상 → 허브) ② 모달 열고 닫기(설정 · 보코 상태 · 배움 노트 · 쉬어 가기 카드) ③ 보코 동작(걷기 · 점프 · 성공 · 실패 · 대기) ④ 알림(업적 토스트 · 바람방울 줍기). 실행마다 새 프로세스 × 5. 표: 최대 · p99 · 33.3 ms 넘는 틀 수 · 50 ms 넘는 틀 수(덮개 · 로딩 화면 안은 따로). 기존 벤치 장면 · 런처로 안 되면 `tests/performance/bench/`에 새 장면(대리 점검 대본 `run_p4_flow.sh --plan p6_full` 창 실행에서 틀 시간을 뽑는 길도 된다 — 어느 길인지 메모에).
2. **E-14 보코 상태 3D 미리보기 비용**(ADR-0024 "닫으면 해제"): 보코 상태 화면을 10번 열고 닫음 — 전후 `static_mem_mib` · `rss_mib` · `resource_count` · 노드 수(닫은 뒤 처음 값으로 돌아오는지 = 누수 판정) · 열려 있는 동안 프레임 시간(허브 위 · 월드맵 위).
3. **음악 메모리**(OD-10 합성 + CC0): 월드마다 허브 음악 · 퍼즐 음악 · 메뉴 음악 — 들어가고 나올 때 메모리 차 · 네 월드를 한 바퀴 돈 뒤 처음 값과 차(누수) · 음악 바뀔 때 틀 시간. 스트리밍인지 통째 로드인지 메모에.
4. **BENCH 회귀(P3 · P4 · P5 대비 10 %)**: 지금 있는 BENCH 장면 전부를 0.3.1 빌드로 다시(PLAN §7) — `docs/release/perf/2026-12-08_*` · `2026-12-12_M4-DEV_P5_worlds.md` 값과 같은 조건으로 대조. 10 % 넘게 나빠진 것은 원인(어느 커밋 · 어느 기능 — P6 꾸미기 · 소리 · 접근성 · 새 화면)을 찾아 적는다. 고치지는 않는다(Core 동결 — 메모 "Queen 결정 요청").
5. **Windows 벤치 zip(MC-6)**: 커밋된 깨끗한 트리에서 `tools/development/build_windows_bench.sh --step all` → zip(커밋 안 함 — `build/`) · 크기 · SHA-256을 메모와 `docs/release/perf/WINDOWS_BENCH_HOWTO.md`에 · HOWTO에 P6 한 줄 · "PowerShell이 없는 Mac — 첫 Windows 실행이 첫 시험" 그대로.
6. **BUG-0064 다시 재기(D-121)**: 도구 `tools/development/auto_playcheck/boko_sep.gd`를 고친다 — ① 보드 카메라가 색 사이에 다시 맞춰져 몸 가면이 0이 된 12개(W2 · W4 퍼즐 바다 · 산딸기 · 금빛): 색마다 카메라가 멈춘 뒤 재거나, 세 장(full · no_shadow · none)을 같은 카메라로 찍는지 확인 ② 몸 가면이 0이거나 너무 작으면 `INVALID`(PASS · FAIL이 아님)로 내고 대본이 실패로 센다 ③ **색 차 ΔE00(CIEDE2000)** 지표를 더한다 — 가장자리 쌍 ΔE00 중앙값 · 10번째 백분위, 그리고 몸 영역 평균색 ↔ 둘레 바닥 평균색 ΔE00(안티에일리어싱에 덜 흔들리는 지표). 자가 시험 `boko_sep_check.gd`에 ② · ③ 경우를 더한다(합성 그림 — 같은 명도 다른 색상 = ΔL\* 작고 ΔE00 큼). 그 뒤 `p6_boko` 창 Compact · Regular 다시(명령은 `PHASE6_NOTES_D.md` 5절) → 월드 × 자리 × 색 표 + 몇 장은 직접 열어 봄. **규칙 ② 제안**: 숫자로 재는 꼴(어느 지표 · 문턱 · 그 문턱이면 지금 몇 개 통과)을 2~3안으로 — 정하는 것은 Queen. 결함 파일은 고치지 않는다(Queen 몫).
7. **CI 시간 3표본 → 한도(최대 × 5)**: 위 측정이 **끝난 뒤**(벤치와 겹치지 않게) 깨끗한 트리에서 `caffeinate -dimsu tools/development/run_windowed_gate.sh --phase 6`을 **2번**(창 · W2 · 리허설 — 한 번 ~2시간). 셋째 표본 = P6-I1 리허설 `20261218T111417Z-faac11c-zwle`(headless — C6 · PR만). 단계마다(C6 · PR · W1 · W2) 3표본 최대 × 5와 지금 `tools/ci/ci_pipeline.py` `TIMEOUTS`를 대조 — 바꿀 때만 그 줄과 주석을 고친다(TEST_PLAN 한도 줄도 같이). **SCN-06 1,500 s 한도(D-117 Q-T-6)**: 세 실행의 SCN-06 시험 시간 최대 × 5와 대조 — 모자라면 그 시험 파일의 한도 상수 한 줄만 고친다. 두 번째 실행이 마지막 커밋 위라면 그것이 이 단계 끝 CI다.
8. **측정 기록 문서**: `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md`(`MEASUREMENT_FORM.md` 꼴 — 조건 · 빌드 · 명령 · 원자료 경로 · 표 · 위반 숨기지 않기) + 원자료 축약 JSON `docs/release/perf/data/2026-12-18_M4-DEV_P6_polish/`(프레임 원자료는 `build/`). PERFORMANCE_PLAN 본문 숫자는 고치지 않는다 — 정본에 넣을 값은 메모 "정본 요청"으로.

## 2. 소유 (혼자지만 경계는 지킨다)

- `tests/performance/**` · `tools/performance/**` · `tools/development/{build_windows_bench.sh,summarize_bench.py}` · `tools/development/auto_playcheck/{boko_sep.gd,boko_sep_check.gd}`(+ `p6_plans.gd`의 `p6_boko` 대본 부분만) · `tools/ci/ci_pipeline.py`(**`TIMEOUTS` 줄과 그 주석만**) · `docs/quality/TEST_PLAN.md`(**한도 줄만**) · SCN-06 시험 파일(**한도 상수 한 줄만**) · `docs/release/perf/**` · `docs/phase-reports/PHASE6_NOTES_M.md`.
- 시험 견본이 더 필요하면 `tests/fixtures/modules/perf_*`(새 디렉터리)만. 다른 대본 · 시험은 **실행만**(고칠 것은 메모 요청).
- 금지: Core 경계 · `modules/**` · `tools/ci/check_core_untouched.*` · BRIEF · PLAN · 정본 본문 · `docs/quality/defects/**`. **push · 태그 금지.**

## 3. 끝 조건 · 보고

- 1~8 각각 "끝 / 못 함(까닭)". 측정마다 MC-1 · MC-2 결과(몇 번 중 몇 번 맞음) · 빌드 커밋 · dirty 여부.
- 마지막 커밋 위 창 게이트 실행(7번 둘째): 시험 실패 0 · R1 missing 0 · PR1 · CU1 · M3 · S1 PASS · **R3 PASS**(창 시험 9개 실행) · W2 결과 줄(기준 그림 후보 — Queen 몫). 실패가 있으면 원인 · 고친 곳 · 다시 실행.
- 문서 검사: R1 · R2 종료 0(R2 뒤 `git checkout docs/_shared/review/r2/out/`) · 계획 시험 추출 `r4=pass`.
- 최종 응답 40줄 이하: 표(항목 · 결과 · 근거 파일) + 예산을 넘은 것 + BUG-0064 규칙 ② 안 + Queen 결정 요청 + 마지막 커밋. 개인 경로 없이.
