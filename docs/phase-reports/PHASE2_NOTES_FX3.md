# Phase 2 수정 라운드 2 메모 — FX3 탐험 카메라·경계·효과음·점검 도구 (작업자 메모, 정본 아님)

> 지시: `PHASE2_FIX_ROUND2_BRIEF.md`(F-1~F-9 · §2 소유 파일·도구 수정 제한 · §3 끝 조건·보고) + `PHASE1_WAVE1_BRIEF.md` §2~§5 + `PHASE1_FIX_ROUND_BRIEF.md` §1
> (실패 먼저 · 정본 안 고침 · 자기 suite는 예상 밖 ERROR에 실패). 입력 `PHASE2_NOTES_AUTO.md`(D-CAM-1·2·3 · D-VIS-1 · D-SND-1 · 13행 · Q-AUTO-1) · 정본 GAME_DESIGN v0.4.1
> §4.1.2·§4.1.3·§10.1(Queen D-053). 정본(GAME_DESIGN·TEST_PLAN·UI_UX_SPEC·ADR)·`project.godot`·`PHASE2_MANUAL_CHECKS.md`는 고치지 않았다 — 바꿀 문장은 "정본 변경 요청".
> 다시 실행 기록: `evidence/P2/AUTO-P2-02_2026-12-05b.md` · `AUTO-P2-03_2026-12-05b.md` · `AUTO-SND_2026-12-05b.md`(옛 기록은 그대로).

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `447211c`(지시 커밋) — 빨리 감기 불필요 |
| 0. 기준선 다시 실행 | 완료 | 고치기 전 `447211c`로 `run_playcheck.sh` 전체(`build/scratch/FX3/baseline_447211c/`) — 첫 실행 `20261205T085834Z-d1fe903`과 같은 수치(화면 이탈 351 · 여백 100 · 카메라 튐 207 · vm_house 1,029 · fx_jump 419 · 점프 소리 지연 131 ms). 행별 "전" 값은 이 실행 |
| 1. F-8 감싸기 시험 | 고침 | 파이썬 시험 하나를 일부러 깨면 감싸기 시험이 실패함을 확인 → 되돌림 → 통과 |
| 2. F-1·F-2·F-3 카메라 | 고침 | 실패 먼저 4/5 시험·7 실패(고치기 전 코드) → 6차례 고침(아래 N-FX3-01~07) → 카메라 suite 26/26 · 봇·대본 다시 실행 0 |
| 3. F-4 집 꾸밈 · F-5 울타리 막 | 고침 | 실패 먼저 4/5 시험·5 실패 → 꾸밈 벽면에 붙임 · 보이지 않는 막(새 층) → 5/5 |
| 4. F-6·F-7 효과음 표 | 고침 | 실패 먼저 2/3 시험 실패 → `AudioManager.SFX_TABLE`(재생 음량·시작 위치) → 3/3 |
| 5. F-9 · 13행 도구 | 완료 | 기록 전용 측정 bd/bvis + 고장 시험 M13 · 13행 판정(북·동) · 파이썬 시험 +2(20개) |
| 6. 판별력(변이) | 완료 | 복사 프로젝트(`build/scratch/FX3/mutproj`)에 변이를 하나씩 — 아래 표 |
| 7. 전체 다시 실행 | 완료 | 커밋 `ee8baa6` 깨끗한 트리 — 실행 `20261205T103649Z-ee8baa6`: **21행 모두 통과(문제 0)** · 고장 시험 19개 모두 검출 |
| 8. 실제 창 스크린샷 | 완료 | `docs/phase-reports/evidence/P2/auto/fx3_01~07_*.jpg`(1280×720, 26~40 KB) |
| 9. CI | 일부 | `run_ci.sh` PASS · 선택 시험 PASS · `--phase 2 --windowed`는 W1 창 그리기 4개가 잠긴 화면 때문에 FAIL(코드 무관 — 다시 실행 필요) |

## 결함별 표 (실패 먼저 → 고침 → 통과)

| # | 결함 | 회귀 시험 파일:함수 | 고치기 전 실패 출력(고치기 전 코드 `447211c`) | 고친 뒤 통과 | 고친 파일 |
|---|---|---|---|---|---|
| F-1 | D-CAM-1 카메라 ↔ 가슴 0.19~0.9 m | `tests/unit/presentation/camera/test_camera_close_quarters.gd`: `test_back_to_the_house_wall_jumping_keeps_body_on_screen_and_chest_clear`(씨앗 22 — 집 북쪽 벽에 등·처마 밑 점프) · `test_narrow_gap_exit_keeps_the_camera_off_the_chest`(씨앗 33 — 좁은 틈 남쪽 출구) · `test_pushing_a_tree_and_jumping_keeps_the_camera_off_the_chest`(대본 — 나무5 북동쪽) · `test_rubbing_tight_spots_keeps_the_canon_camera_rules`(봇이 문제를 낸 11자리 비비기, 씨앗 고정) — 매 물리 프레임 |카메라 − (발 + 0.6 m)| ≥ 1.0 | `camera closer than 1.0 m to the chest in 93 frames (frames=765 min_chest=0.86 max_step=5.0), first: ["wall_jump_8.2 feet=(8.20,1.06,-6.33) pitch=89 arm=1.22 chest=0.98", …]` · 비비기 `… in 4 frames (… min_chest=0.93 …) "rub_9 … pitch=65 arm=1.06 chest=0.99"`(`5 test cases \| 0 errors \| 7 failures`) | 5/5 통과 · 다시 실행 **0틱 / 186,065**(최소 1.079 m) | `presentation/camera/camera_controller.gd` · `camera_tuning.gd` |
| F-2 | D-CAM-2 발이 화면 아래로 | 같은 파일(벽 쪽으로 걸으며 점프 · 울타리 앞 뒤돌기 · 비비기) — 몸 세 점 화면 가장자리 ≥ 화면 높이 2 % · `test_camera_follow.gd:test_view_correction_keeps_feet_chest_and_head_inside_the_margin`(기울이기 함수에 "발이 나간 구도"·"머리가 나간 구도"를 직접) · 고친 `test_camera_follow.gd:test_jump_with_a_short_arm_keeps_the_head_on_screen` | `body point off screen / inside the 2 % margin in 21 frames (…), first: ["wall_toward_jump_8.2 feet=(8.20,0.00,-7.11) pitch=37 arm=1.34 edge=0.013", "… edge=-0.008", "… edge=-0.018"]` · 비비기 `in 2 frames … edge=0.017` | 통과 · 다시 실행 화면 이탈 **0** · 여백 2 % 안 **0** | 같은 파일 |
| F-3 | D-CAM-3 한 틱 6~54° | 같은 파일 — 매 물리 프레임 카메라 방향 변화 ≤ 6°(자리 옮김 snap 직후 2틱 제외) | `camera turned more than 6 deg in one tick in 3 frames (frames=700 … max_step=40.0), first: ["gap_orbit_0 … pitch=75 arm=7.00 step=40.0", …]` · 나무5 `max_step=40.0` · 비비기 `in 7 frames (… max_step=54.0) "rub_4 … step=50.0", "rub_5 … step=54.0", "rub_6 … step=53.9"` | 통과 · 다시 실행 **0틱**(실행별 한 틱 최대 4.20·4.18·4.03·5.50°) | 같은 파일 |
| F-4 | D-VIS-1 문·창 꾸밈 겹침 | `tests/unit/presentation/explore/test_hub_boundaries.gd`: `test_house_trim_stays_on_the_wall_face`(벽 높이 안 꾸밈 꼭짓점이 벽 충돌 상자 밖 ≤ `TRIM_RELIEF` < 0.03 m) · `test_pushing_the_door_and_windows_never_overlaps_the_trim`(문·창 쪽 걷기·달리기·점프 밀기 1,200프레임, 3 cm 줄인 캡슐 ↔ 꾸밈 삼각형 — 자동 점검 vm_house와 같은 판정) | `Expecting to be less than: 0.030000 but was 0.080000` · `shrunk capsule overlapped the house trim in 744 frames, first: ["(4.5, 0.0, -3.5) run=false @(5.68667, 0.0, -3.5)", …]` | 통과 · 다시 실행 vm_house **0**(전 1,029틱) | `presentation/explore/test_hub/explore_test_hub.gd` |
| F-5 | 13행 울타리 넘기 | 같은 파일: `test_jumping_at_the_fence_never_crosses_it`(북쪽·동쪽 × 3자리 × 걷기·달리기, 0.6·0.9 m 앞 점프 — 발 최고 > 0.9 m 확인) · `test_invisible_fence_blocker_covers_the_fence_two_metres_above`(막 윗면 ≥ 울타리 + 2.0 m · 길이 ≥ 40 m · 보코 마스크 안 · LAYER_WORLD 밖 · 보이는 메시 없음) · `test_fence_blocker_does_not_pull_the_camera`(대조 — 울타리 1.2 m 앞 카메라 7 m·35° 그대로) | `FenceBlockerNorth missing` · `FenceBlockerEast missing` · `jumped over the fence: ["north along=-6 run=false @(-6.0, 1.1687, -20.04283)", …]`(12/12)(`5 test cases \| 0 errors \| 5 failures` — 대조 1개는 고치기 전에도 통과) | 통과 · 다시 실행 13행 **통과**(대본 4/4 막힘 · fx·fx_jump 0 · 봇 넘음 0 — 전 fx_jump 419틱) | `explore_test_hub.gd` · `presentation/explore/player_tuning.gd`(LAYER_BOUNDARY) · `player_controller.gd`(마스크) |
| F-6 | D-SND-1 점프 소리 앞 약 120 ms | `tests/unit/presentation/audio/test_sfx_levels.gd:test_every_core_sfx_is_audible_within_20_ms_of_its_start`(core.sfx.* 9키 소리 파일을 효과음 표 시작 위치부터 풀어 출력 수준 −40 dBFS 첫 샘플 ≤ 20 ms) · `test_play_sfx_applies_the_table_volume_and_start`(재생 경로) | `quiet lead-in longer than 20 ms: ["core.sfx.jump (phaseJump1.ogg from 0.000 s): first sample >= -40 dBFS at 111.2 ms"]` | 통과 · 다시 실행 Space → 들리는 시작 **23~24 ms**(전 131 ms) | `presentation/audio/audio_manager.gd` |
| F-7 | 효과음 피크 > −6 dBFS | 같은 파일 `test_every_core_sfx_peaks_at_or_below_minus_6_dbfs_at_default_volume`(기본 설정 음량 Master·Sfx 0.8 × 효과음 표 × 파일 피크, 발소리 무작위 +1.5 dB 포함 가장 큰 경우 ≤ −6 · 가장 작은 경우 ≥ −40) | `sfx output peaks at default volume: ["core.sfx.foot_grass peak -3.30 dBFS (volume_db 0.0)", "core.sfx.jump peak -5.12 …", "core.sfx.land peak -4.84 …", "core.sfx.interact peak -4.34 …", "core.sfx.ui_tap peak -5.23 …", "core.sfx.success_3 peak -4.68 …"]`(`3 test cases \| 0 errors \| 2 failures`) | 통과 · 다시 실행 모든 효과음 요청 118개 피크 최대 **−7.09 dBFS**(전 −3.52) · 118/118 들림 | 같은 파일 |
| F-8 | Q-AUTO-1 파이썬 시험 CI 밖 | `tests/unit/tools/test_auto_playcheck_python_suite.gd:test_playcheck_analyzer_python_tests_pass`(하위 프로세스 `python3 -I -m unittest discover` — 종료 0 · "OK" · ≥ 18개) | 파이썬 시험 하나를 일부러 깸(`test_teleport…` 기대 `[11]` → `[12]`): `python unittest exit 1: … FAIL: test_teleport_spike_nan_camsnap_detected_and_recovery_excluded … AssertionError: Lists differ: [11] != [12] … Ran 20 tests … FAILED (failures=1)` → 감싸기 시험 `FAILED` → 되돌림 | `1 test cases \| 0 errors \| 0 failures`(Ran 20 tests · OK) | 새 시험 파일 + 파이썬 시험 2개(`FixRound2Tests`) |
| F-9 | 보코 팔 침투 — 재서 기록 | 고장 시험 `M13_boko_mesh_in_wall`(보코 몸 가운데를 집 서쪽 벽면 위에 — 기대 bvis) · 파이썬 `FixRound2Tests.test_boko_visual_depth_is_recorded_but_never_judged`(bvis는 고장 판정에만, 행 판정·기준선 오탐에 안 씀) | (새 측정 — 전에는 측정이 없었다) | M13 검출(고장 구간 40틱·최대 0.621 m) · M0 기준선 울림 없음 · 기록 표는 `AUTO-P2-02_2026-12-05b.md` 끝 | `tools/development/auto_playcheck/pc_probe.gd` · `pc_mutations.gd` · `analyze_playcheck.py` |

시험 하나는 고친 뒤에도 실패 먼저가 확인된다(같은 시험 파일을 고치기 전 카메라 코드에 다시 넣어 돌림 — 판별력 표 "고치기 전 카메라").

## 다시 실행 행별 표 (전 = `447211c` 같은 명령 · 후 = `20261205T103649Z-ee8baa6`)

| 행 | 전 | 후 | 바뀐 수치 |
|---|---|---|---|
| 02-1 북쪽 울타리 | 통과 | 통과 | 겹침 0 · 평면 0 · 붙음 0.301~0.318 → 0.300~0.317 m |
| 02-2 동쪽 울타리 | 통과 | 통과 | 겹침 0 · 평면 0 |
| 02-3 집 벽 | 문제(vm_house 320) | **통과** | 꾸밈 겹침 320 → 0 · 집 부피 0 · 붙음 0.301~0.317 m |
| 02-4 나무·바위 | 통과 | 통과 | 겹침 0 · 보이는 메시 0 |
| 02-5 끼임 | 통과 | 통과 | 끼임 0 · 2 s 못 움직임 76 → 84번 모두 빠짐 · 감시 개입 0 |
| 02-6·02-7 낙하 | 통과 | 통과 | 1.000 s · 1.600 s · 오차 0 · 구름 57/57틱 · 조작 1.017 s |
| 02-8 경사 · 02-9 계단 · 02-10 틈 · 02-11 턱 | 통과 | 통과 | 꼭대기 1.514/1.499·1.515 m · 미끄러짐 0 · 틈 4/4 · 턱 3/3 |
| 02-12 자유 이동 | 문제(vm_house 178) | **통과** | 꾸밈 178 → 0 · 순간 이동·튐·NaN·겹침·NPC 메시 0 · 두 NPC 모두(씨앗 11: 1·2 / 22: 5·3 / 33: 1·2) |
| 02-12a 옆걸음 | 통과 | 통과 | 0.000 m · 0.0° · 1.85 s · 4.53 s(같은 값) |
| 02-13 울타리 넘기 | 관찰(넘어감 2/2 · 봇 2번) | **통과**(새 기대 — 넘지 못함) | 대본 4/4 막힘(북·동 × 걷기·달리기 — 발 최고 1.17 m, 평면까지 −0.45~−0.46 m) · fx_jump 419 → 0 · 봇 넘음 0 |
| 03-1 화면 이탈 | 문제(이탈 351 · 여백 100) | **통과** | 이탈 0 · 여백 0 · 카메라 안 0 · **가슴 < 1.0 m 172 → 0**(최소 0.483 → 1.079 m) |
| 03-2 점프·전망대 | 통과 | 통과 | 이탈 0 |
| 03-3 떨어질 때 | 통과 | 통과 | 이탈 0 · 카메라 최저 3.70~3.75 m · 복귀 뒤 0.0° · (관찰) 섬에 가린 낙하 틱 45 % → 32 % |
| 03-4 벽에 가릴 때 | 문제(이탈 4) | **통과** | 이탈 4 → 0 · 완전 가림 최장 0.0 s |
| 03-5 나무에 가릴 때 | 문제(이탈 6) | **통과** | 이탈 6 → 0 · 완전 가림 0.0 s |
| 03-6 급회전(대리) | 대리 지표 · 튐 207틱(최대 54°) | 대리 지표 · **튐 0**(최대 5.50°) | 높이각 속도 최대 3,240 → 251°/s · yaw 최대 103°/s(상한 넘음 0) |
| 03-7 직접 돌리기 | 기능 통과 | 기능 통과 | 같은 값 |
| 소리 1·2 발소리 | 통과 | 통과 | 피크 최대 −3.60/−3.52 → −7.98/−7.52 dBFS · 간격 0.299/0.256 s |
| 소리 3 점프 | 문제(131 ms) | **통과** | 지연 131 → 24 ms · 피크 −5.08 → −7.09 |
| 소리 4·5·5a·6 | 통과 | 통과 | 피크 −4.84/−4.86/−4.84/−5.33 → −7.34/−7.86/−7.34/−7.33 · 지연 ≤ 8 ms |

- fixed-fps 확인(후): 고정 409/409 프레임 물리 1번 · 간격 0.016667 s 같음 · 같은 대본 위치 차이 0.000000 m.
- 실행: 모든 모드 DONE · 창 1280×720 · 다시 누른 키 0 · 대본 21.44 게임 분(13행이 4번이 되어 0.6분 늘어남) · 봇 10.10·10.00·10.14분.
- 가슴까지 거리 분포(대본 + 봇 — 낙하 복귀 제외): < 1.25 m 1,276 → 122틱 · < 1.5 m 4,844 → 206 · < 2.0 m 9,165 → 435.

### F-1 측정 식 (분석기 밖 — N-FX3-11)

`build/scratch/FX3/camstats.py`(같은 식이 `compare.py`에도) — 실행 폴더의 `scripts`·`bot_s*` 모드마다:
```
skip = analyze_playcheck.recovery_ticks(events)            # 복귀 신호 틱 −1~+2(분석기 cam_snap과 같은 제외)
for f in frames:
    if f.mut or bad(f) or f.rc or f.ch or f.i in skip: continue   # 고장 구간 · 낙하 복귀 중 · 카메라 멈춤 · 복귀 스냅
    d = |f.c − (f.p + (0, 0.6, 0))|                         # 카메라 위치 ↔ 발 + 0.6 m
    count d < 1.0
```
결과(후): `bot_s11 close<1.0=0 min_dist=1.079 · bot_s22 0 · 1.082 · bot_s33 0 · 1.080 · scripts 0 · 1.085 — TOTAL close<1.0 = 0 over 186065 frames`
(전: 172틱, 최소 0.483 m — AUTO 메모의 133틱과 다른 것은 AUTO가 쓴 정확한 식이 기록에 없어서. 이 식이 더 넓게 잡는다).

## 판별력 확인 — 변이를 하나씩(복사 프로젝트 `build/scratch/FX3/mutproj`, `build/scratch/FX3/run_mutations.py`, 되돌림 = 원본 다시 쓰기)

| # | 결함 | 변이 | 돌린 suite | 결과 |
|---|---|---|---|---|
| 고치기 전 카메라 | F-1·2·3 | 카메라 두 파일을 `447211c` 것으로(시험은 최종판) | 카메라 suite 3개 | `22 test cases \| 0 errors \| 10 failures` — close_quarters 4/5 실패(`camera closer than 1.0 m to the chest in 105 frames (… min_chest=0.85 …)` · `body point off screen … in 24 frames` · `turned more than 6 deg … max_step=54.0`) · follow 2개(`test_jump_with_a_short_arm…` · `test_view_correction…`) 실패 · walls_in_hub 4/4 통과(예전 A-01 보장) |
| MF1 | F-1 | ② 지키기 끔(높이각 강제 올림·지난 거리 지키기 판정 + 팔 하한) | close_quarters | `5 test cases \| 0 errors \| 3 failures` — `camera closer than 1.0 m to the chest in 33 frames (… min_chest=0.43 …)` |
| MF2 | F-3 | 높이각 올림 감쇠·속도 상한 끔(바라는 높이각으로 바로) | close_quarters | 방향 거름 있음: `4 failures`(① 때문에 거름이 다 못 막음 — 13.5~27.1°) · 거름 넣기 전: `5 failures`(최대 45°) |
| MF2b | F-3 | MF2 + 마지막 방향 거름 끔 | close_quarters | `5 test cases \| 0 errors \| 5 failures` |
| MF3 | F-3 | 지난 거리 지키기 끔(`PERSIST_MAX_SEC` 0) | close_quarters | `1 failures` — `rub_4 … pitch=73 arm=0.81 forced=1 step=26.0`(거름 있어도) |
| MF3b | F-3 | MF3 + 거름 끔 | close_quarters | `1 failures` |
| MF4 · MF4b | F-2 | 화면 안 기울이기를 머리 점만(예전 A-03) | close_quarters + follow | 허브 시험은 **살아남음**(새 카메라는 가까이 낮게 가지 않아 머리가 늘 바깥 점) → 단위 시험 `test_view_correction_keeps_feet_chest_and_head_inside_the_margin` 추가 → `13 test cases \| 0 errors \| 1 failures` |
| MF5 | F-3 | 앞날 보기 끔(지금 자리·yaw만) | close_quarters | **살아남음**(`0 failures`) — 지난 거리 지키기·거름이 같은 규칙을 지킨다. 앞날 보기는 강제 올림 횟수를 줄이는 장치(시험 진단 `forced_raises` 10 → 5) |
| MF9 | F-3 | 마지막 방향 거름 끔(단독) | close_quarters | **살아남음**(`0 failures`) — 시험 자리에서는 앞의 장치로 ≤ 6°. 거름은 드문 경우의 마지막 방어(다시 실행 초안 `iter3` 씨앗 33 틱 23345 6.08° → 거름 뒤 0) |
| MF6 | F-5 | 보이지 않는 막을 LAYER_WORLD에 | boundaries | `5 test cases \| 0 errors \| 3 failures`(막 층 단언 · 카메라 대조 `get_distance` 7 m 아님) |
| MF7 | F-5 | 막 윗면을 울타리 + 0.05 m로 | boundaries | `3 failures`(윗면 단언 · 점프로 넘음) |
| MF8 | F-6·F-7 | 재생 경로가 효과음 표 무시(0 dB · 처음부터) | sfx_levels | `3 test cases \| 0 errors \| 4 failures`(재생 경로 단언) |
| F-8 | F-8 | 파이썬 시험 하나 깸 | 감싸기 시험 | `test_playcheck_analyzer_python_tests_pass FAILED`(위 결함 표) |
| M13 | F-9 | (자동 점검 고장 시험) 몸 절반 벽 속 | mutation 모드 | bvis 검출 40틱 · 0.621 m |

변이 뒤: 원본 worktree 파일 변경 없음(변이는 복사 프로젝트에만 — `git status` 깨끗).

## 도구 diff 요약 (`git diff 447211c -- tools/` — 문턱 값 불변)

| 파일 | 바꾼 것 | 허용 종류 |
|---|---|---|
| `pc_scripts.gd` | `fence_jump_row`: "관찰" → **넘지 못함** 판정(북쪽·동쪽 × 걷기·달리기 4번 — check `<side>_<mode>_jump_blocked`(뛰었고 발 > 0.9 m · 평면 안 넘음) · `_stayed_on_island`(낙하 복귀 없음)) | ① |
| `analyze_playcheck.py` | `ROW_DETECTORS["02-13"]` = fx·fx_jump(전 없음) · 13행 "관찰" 상태 분기 삭제(일반 판정) + 봇이 점프로 넘은 묶음 > 0이면 문제 · `SEVERITY_HINT["fx_jump"]` "" → "중" | ① |
| `pc_probe.gd` | 기록 `bd` = 보코 보이는 메시(부분 22개 볼록 껍질) ↔ World·NPC 접촉 점 쌍 최대 거리(5 mm 아래·바닥 접촉 제외 — 새 상수 `BD_MIN` 0.005 · `BD_NEAR_PAD` 0.05 · `BD_FLOOR_SKIP` 0.08 · `BD_FLOOR_NORMAL` 0.7), `meta.boko_depth_parts` | ② |
| `analyze_playcheck.py` | `bvis` 검출기(bd > 0) — `RECORD_ONLY`(행 판정·기준선 오탐에 넣지 않음) · `boko_visual_penetration` 요약 표(깊이 구간 0.05·0.10·0.163 m) · summary.md 표 | ② |
| `pc_mutations.gd` | 고장 시험 `M13_boko_mesh_in_wall`(기대 bvis) 추가 | ② |

- **바꾸지 않은 것**: `TEMP`·`CANON` 표 전부(teleport 0.5 · spike +0.25/+0.5/+0.5 · margin 0.02 · occlusion 0.5 s · cam_snap 6° · sound 100 ms · audible −40 · clip −1 · 발소리 ±0.05 s) ·
  `FX_FALL_Y`·`FX_JUMP_Y`·`OVERLAP_FRAMES`·`TICK_HZ` · `pc_probe.gd`의 `TOL` 0.03·`CAM_NEAR_R` 0.1·세 점 높이 · `pc_core.gd`(바뀐 줄 없음) · 다른 대본 행·봇 · 기존 고장 시험 16 + 오디오 2.
  확인 명령: `git diff 447211c -- tools/development/auto_playcheck/analyze_playcheck.py | grep -E '^[-+]' | grep -E 'TEMP|CANON|= [0-9]|DEG|FX_|OVERLAP|TICK_HZ'` → 바뀐 줄은 머리 주석 한 줄뿐.
- 대본 경로가 깨진 곳 없음(허용 ③ 쓰지 않음) — 대본 check 160 → 164개(13행 4 → 8), 실패 0.

## 정본과 다르게 한 곳 · 고른 방식 (N-FX3-xx)

- **N-FX3-01 (F-1·F-3 — 카메라 수평 따라가기 감쇠를 뺐다)** — 예전에는 바라보는 점(감쇠 피벗, 수평 10/s·뒤처짐 최대 2.5 m)으로 쓸기 시작점을 옮기고
  그 점을 바라봤다. 실측 원인 셋: ① 시작점이 가슴에서 떨어져 있으면(달리기 뒤처짐 약 0.55 m·점프 수직 뒤처짐) 팔 길이가 1.0 m여도 카메라 ↔ 가슴은 그보다
  짧았다(D-CAM-1) ② 모서리에서 가슴 → 피벗 쓸기가 막히는 순간 시작점이 한 틱에 수십 cm 튀었다 ③ 팔이 당겨질 때 팔 선 밖의 피벗을 바라보던 시차로
  방향이 한 틱 8~55° 바뀌었다(headless 재현 — `test_camera_close_quarters` 고치는 중 실패 출력 "wall_along_11.6 … pitch=87 arm=1.86 step=8.5").
  → 시작점 = 바라보는 점 = 대상 가슴 높이 축(수평은 대상과 같이), **수직 감쇠(5/s)·자동 정렬·회전 감쇠는 그대로**. GAME_DESIGN §4.1.3 P2 구현 값
  "따라가기 감쇠 수평 10/s"가 바뀐다 → 정본 변경 요청 1. 체감(카메라가 수평으로 보코에 딱 붙어 따라옴)은 사람 확인.
- **N-FX3-02 (F-1·F-3 — 높이각을 미리 올린다)** — 정본 문장 "팔이 1.0 m보다 짧아지면 높이각을 올려"를 그대로 하면 1.0 m에 닿은 틱에 올려야 해서
  ④(한 틱 ≤ 6°)를 지킬 수 없다(D-CAM-3 원인). → 가슴까지 닿을 수 있는 거리가 `COMFORT_DISTANCE` 2.0 m보다 짧아질 것 같으면(지금 자리 · 지금 회전
  속도로 0.3 s 뒤 yaw · 지금 속도로 0.3 s 뒤 자리 · 앞·뒤·옆 0.45 m 옮긴 자리의 구 쓸기 가운데 가장 짧은 것) 감쇠(8/s) + 속도 상한 240°/s(한 틱 4°)로
  올린다. 내릴 때는 2.5 m가 닿을 때만 천천히(2.5/s). 그래도 지금 높이각에서 ②가 깨지면 그 틱에 필요한 만큼 바로(우선순위 ② > ④). → 정본 변경 요청 2.
- **N-FX3-03 (F-1 — 89° 너머)** — 집 처마 밑(벽 0.33 m 앞)에서 점프하면 89°(머리 바로 위)도 처마에 막혀 가슴과 0.93~0.98 m였다(D-CAM-1 ③ 재현 —
  `test_back_to_the_house_wall_jumping…` 고치기 전 "pitch=89 arm=1.14 chest=0.93"). → 높이각 후보를 120°까지(머리 위를 넘어 조금 앞쪽에서 내려다봄).
  화면 위 = 대상 앞쪽(60° 위에서는 위 방향을 대상 앞쪽으로 — 90° 아래에서는 같은 화면이라 바꾸는 순간 화면이 돌지 않는다), 이동 기준 yaw는 그대로.
  89°로 되는 곳에서는 쓰지 않는다. → 정본 변경 요청 2.
- **N-FX3-04 (F-3 — 스친 팔은 0.3 s까지 지난 거리를 지킨다)** — 팔(반지름 0.25 m 구 쓸기)이 모서리를 스치는 자리는 몇 cm 움직임에 열림/막힘이 바뀌어
  (좁은 틈 입구 — "rub_4 … pitch=39 arm=7.00 → pitch=73 arm=0.81 step 34°") 미리 보기만으로는 못 막는다. → 지금 높이각에서 ②가 깨질 때, 지난 틱
  거리를 지금 높이각에 둔 자리가 **비어 있고**(카메라 둘레 0.15 m 구가 World·NPC와 겹치지 않음 — 충돌 지형 안 아님) 가슴과 ② 거리면 그 자리를
  `PERSIST_MAX_SEC` 0.3 s까지 지킨다(그동안 높이각은 속도 상한으로 오름). 시선이 그동안 막혀도 정본 ③(≤ 0.5 s) 안. 정본 "가리면 즉시 당기고"와
  다르다 → 정본 변경 요청 2.
- **N-FX3-05 (F-3 — 마지막 방향 거름)** — 회전·높이각·화면 안 기울이기가 같은 틱에 겹치거나 팔이 갑자기 당겨져 기울이기가 바뀌면 드물게 6°를
  넘었다(다시 실행 초안 `iter3` 씨앗 33 틱 23345 — 틈 옆에서 떨어지며 6.08°). → 마지막에 지난 틱 방향에서 5.5°만큼만 돌리되 몸 세 점이 여백 2.2 % 안에
  남을 때만(①이 먼저 — 아니면 ①을 지키는 데 필요한 만큼). 자리는 바꾸지 않는다(E-1·②는 자리로 지킨다). 모드를 바꾼 직후(컷)·snap에서는 하지 않는다.
- **N-FX3-06 (② "가슴" = 발밑 + 0.6 m)** — 정본 ①이 몸 세 점을 발 0.1·가슴 0.6·머리 1.2 m로 적었으므로 ②의 가슴도 0.6 m로 잰다(자동 점검 D-CAM-1과
  같은 점). 카메라 안전 여유 0.08 m를 더해 1.08 m로 지킨다. 카메라가 바라보는 점(0.9 m)과는 다르다. → 정본 변경 요청 3.
- **N-FX3-07 (F-2 — 화면 안 기울이기 = 몸 세 점)** — A-03의 머리 점 기울이기를 발·가슴·머리 세 점으로(위·아래 + 옆), 여백 3.5 %(정본 2 % + 관찰
  반올림 여유). 세 점이 시야보다 크면 가운데. 떨어지는 동안(hold)도 자리·바라보는 점을 멈춘 채 이 기울이기만(예전에는 hold 첫 틱에 가슴 쪽으로 바로
  돌려 15~28° 튐 — `iter1` 봇에서 실측).
- **N-FX3-08 (F-4 — 꾸밈을 벽면에 붙임)** — 충돌로 덮는 대신 문·창 꾸밈이 벽면 밖으로 `TRIM_RELIEF` 0.01 m만 나오게 했다(꾸밈 상자 0.08 m 가운데 0.07 m는
  벽 속). 충돌을 더하면 고장 시험 M1(집 벽 모양을 끄고 문 쪽으로 걸어 들어감)이 문 충돌에 막혀 판별력을 잃는다. 1 cm는 캡슐 안전 여유 0.02 m보다 작고
  깊이 버퍼에서 벽과 깜빡이지 않는 두께(카메라 near 0.1 m — 섬 안 거리에서).
- **N-FX3-09 (F-5 — 보이지 않는 막의 층)** — 막 FenceBlockerNorth·East(울타리 줄 위, 땅 ~ 3.2 m = 울타리 위 2.2 m, 줄 양 끝 0.5 m 더)를 **새 층
  `PlayerTuning.LAYER_BOUNDARY` = 5**에 두고 보코 마스크에만 넣었다. LAYER_WORLD에 두면 카메라 팔이 3.2 m 막에 걸려 울타리에 등을 대기만 해도 높이각이
  오른다(고장 시험 MF6로 확인 — `test_fence_blocker_does_not_pull_the_camera` 실패). `project.godot` 층 이름(5번)은 Queen 파일이라 비워 뒀다 → 계약 변경 요청.
  자동 점검 검출기(ci·cn·pen — World·NPC 마스크)는 막을 보지 않는다(보이지 않는 것).
- **N-FX3-10 (F-6·F-7 — 효과음 표)** — `AudioManager.SFX_TABLE`(키 → 재생 음량 dB·시작 위치 s). 값 = 소리 파일을 `AudioStreamPlayback.mix_audio`로 풀어
  잰 피크로 기본 음량(Master·Sfx 0.8 = −3.88 dB) 출력이 ≈ −7 dBFS(정본 −6보다 1 dB 여유)가 되게: 발소리 −4.0(무작위 +1.5 dB 포함) · 점프 −2.0 · 착지 −2.5 ·
  말 걸기 −3.0 · 단추 −2.0 · 성공 3 −2.5 · 나머지 0. 시작 위치: 점프 0.10 s(phaseJump1.ogg 앞 111 ms가 −40 dBFS 아래 — 0.10 s부터 −40 dBFS까지 11 ms,
  본 소리 19 ms) · 성공 3 0.005 s(출력 −40 dBFS까지 20.3 ms → 15 ms). 자산 파일은 그대로(다른 소리로 바꾸지 않음 — THIRD_PARTY 변경 없음).
- **N-FX3-11 (F-1 측정)** — 분석기에 "카메라 ↔ 가슴 < 1.0 m" 검출기가 없다(AUTO의 133틱은 손 계산). 도구 수정은 지시 §2의 세 가지만 허용이라 검출기를
  더하지 않고 다시 실행 기록에서 따로 쟀다(아래 "F-1 측정 식" — 같은 기준선 기록에서 172틱: AUTO의 133과 다른 것은 AUTO가 쓴 정확한 식을 모르기 때문,
  이 식이 더 넓다). → 도구 변경 요청 1.
- **N-FX3-12 (13행 — 동쪽 울타리도)** — 13행 대본을 북쪽만에서 북쪽·동쪽 × 걷기·달리기 4번으로(정본 "울타리는 넘을 수 없는 경계" — 끝 기준 "북쪽·동쪽").
  허용 ① "13행 기대를 넘지 못함으로" 범위로 봤다. 판정: 대본 check(뛰었고 발 > 0.9 m · 울타리 평면을 넘지 않음 · 낙하 복귀 없음) + 검출기 fx·fx_jump(대본 13행
  구간) + 봇이 점프로 넘은 묶음 수 > 0이면 문제.

## 정본 변경 요청 (고치지 않았다 — 문서 작업자·Queen)

1. **GAME_DESIGN §4.1.3 "P2 구현 값"** — 전 "따라가기 감쇠 수평 10/s·수직 5/s(점프로 화면이 출렁이지 않게) · 뒤처짐 한계 2.5 m" → 후 "따라가기 감쇠 수직
   5/s(점프로 화면이 출렁이지 않게) — 수평은 대상과 같이(카메라 자리·바라보는 점 모두, 수정 라운드 2 F-1·F-3) · 수직 뒤처짐 한계 2.5 m". 같은 줄 "가림 구
   반지름 0.25 m·최소 거리 1.0 m·복귀 감쇠 2.5/s" 뒤에 "· 가슴까지 2.0 m가 닿지 않을 것 같으면(0.3 s 앞날 보기) 높이각을 미리 감쇠 8/s·한 틱 4° 상한으로
   올림 · 머리 위가 막히면 89° 너머 최대 120° · 팔이 모서리를 스쳐 막히면 빈 자리일 때 지난 거리를 0.3 s까지 지킴 · 한 틱 방향 변화 5.5° 거름(몸 여백 2.2 % 안일 때)".
2. **GAME_DESIGN §4.1.3 둘째 줄** — 전 "가리면 즉시 당기고(구 쓸기), 벽에 등을 대 팔이 1.0 m보다 짧아지면 높이각을 올려 벽 위에서 내려다본다" → 후 "가리면 즉시
   당기되 가슴과 1.0 m보다 가까이는 당기지 않고, 가슴까지 2.0 m가 닿지 않을 것 같으면 높이각을 미리(감쇠) 올려 벽 위에서 내려다본다(머리 위가 막히면 머리
   위를 넘어 조금 앞에서). 팔이 모서리를 스쳐 갑자기 막혀도 카메라 자리가 비어 있으면 0.3 s까지 그 자리를 지킨다(③ 안)".
3. **GAME_DESIGN §4.1.3 v0.4.1 ②** — "카메라 ↔ 보코 가슴 거리" 뒤에 "(가슴 = 발밑 + 0.6 m — ①의 가슴 점)".
4. **GAME_DESIGN §10.1 v0.4.1** — 끝에 "재생 음량·시작 위치는 `presentation/audio/audio_manager.gd` 효과음 표 `SFX_TABLE` 한 곳(자산 파일은 그대로)"
   한 구절. §10.2 `core.sfx.jump` 행 "뿅" 뒤에 "(phaseJump1.ogg를 0.10 s부터 — 앞 111 ms가 거의 무음)".
5. **`docs/phase-reports/PHASE2_MANUAL_CHECKS.md` 13행** — 전 "(관찰) 울타리 넘기 · 울타리 앞에서 점프해 넘어가 보기 · 정해진 기대 없음 — 넘어가지는지만
   적어 주세요(넘어가면 떨어졌다가 돌아와야 함)" → 후 "울타리 넘기(못 넘음) · 북쪽·동쪽 울타리 앞에서 걷거나 달려 점프해 보기 · 넘어가지 않고 섬 안에
   남는다(울타리 위가 보이지 않게 막혀 있음 — GAME_DESIGN §4.1.2 v0.4.1)". 65행 "떨어지면 1초쯤 뒤" 설명은 그대로.
6. **TEST_PLAN §4(C6)** — Q-AUTO-1 결과 한 줄: "`tests/unit/tools/test_auto_playcheck_python_suite.gd`가 분석기 파이썬 시험(`test_auto_playcheck*.py`, 지금 20개)을
   하위 프로세스로 돌린다 — 18개 아래로 줄면 실패".

## 계약·도구 변경 요청 (Queen 전용 파일)

1. **도구 — `analyze_playcheck.py`에 F-1 검출기**(제안 이름 `cam_close`): 틱마다 |카메라 − (발 + 0.6 m)| < 1.0 m(낙하 복귀 중·복귀 스냅 틱 제외) → 03-1 행
   판정. 고장 시험: 카메라 컨트롤러를 멈추고 카메라를 가슴 0.5 m에. 이번에는 허용 범위 밖이라 더하지 않고 아래 식으로 따로 쟀다.
2. **`project.godot` `[layer_names]`** — `3d_physics/layer_5="Boundary"`(보이지 않는 경계 — 보코만 막음). `test_audio_manager.gd:test_physics_layer_names_match_player_tuning`
   의 표에 `PlayerTuning.LAYER_BOUNDARY: "Boundary"`를 더하는 것도 그때(그 시험은 층 1~4만 본다 — 지금 통과).

## 사람 확인 대기 (자동으로 판정하지 않은 것)

| 무엇 | 왜 |
|---|---|
| 카메라가 수평으로 보코와 딱 붙어 따라오는 느낌(수평 감쇠를 뺌 — N-FX3-01) · 좁은 곳·벽 앞에서 높이각이 일찍 오르는 것 · 처마 밑에서 머리 위를 넘어 앞쪽에서 내려다보는 구도(`fx3_01`·`fx3_04` — 보코 얼굴이 보인다)가 헷갈리지 않는지 | 체감·이해 — 자동은 거리·각도만 |
| 드물게(대본 틱 0.1 %) 나무 바로 옆에서 머리 위 약 1.1 m로 내려다보는 순간(`fx3_07`) | ②(≥ 1.0 m)는 지키지만 보기에 가까운지 |
| 보코 팔·손이 나무·벽 속으로 들어가 보이는지(기록: 최대 0.396 m — `AUTO-P2-02_2026-12-05b.md` 끝) | 정본 — 관례로 수용, 느낌은 사람 |
| 문·창 꾸밈이 1 cm 두께로 보이는 것(벽에 그린 듯) | 겉모양 |
| 모든 효과음이 2~4 dB 작아진 것 · 점프 소리 앞 0.10 s를 건너뛴 시작 | 귀 |

## CI · 검증 (실제로 돌린 명령과 결과)

| 명령 | 결과 |
|---|---|
| `tools/development/auto_playcheck/run_playcheck.sh`(커밋 `ee8baa6`, 깨끗한 트리) | 모든 모드 `AUTO_PLAYCHECK RESULT: DONE` · `AUTO_PLAYCHECK_ANALYSIS rows=21 problems=0 trusted=bvis,cam_snap,ci,cn,fx,fx_jump,hv,margin,nan,nm,occlusion,occlusion_vis,offscreen,pen,spike,stuck,teleport,vm,vm_house` — 실행 `build/evidence/P2/auto/20261205T103649Z-ee8baa6/` |
| 같은 명령(고치기 전 `447211c` — 기준선) | `AUTO_PLAYCHECK_ANALYSIS rows=21 problems=5 trusted=cam_snap,ci,cn,fx,fx_jump,hv,margin,nan,nm,occlusion,occlusion_vis,offscreen,pen,spike,stuck,teleport,vm,vm_house` |
| `python3 -I -m unittest discover -s tests/unit/tools -p 'test_auto_playcheck*.py'` | `Ran 20 tests` · `OK` |
| `tools/ci/run_tests.sh --add res://tests/unit/presentation/explore --add res://tests/integration/explore --add res://tests/unit/presentation/camera --add res://tests/unit/presentation/procedural` | `92 test cases \| 0 errors \| 0 failures`(방향 거름 넣기 전) → 거름 뒤 카메라 suite `13 + 5 + 4 + 4(test_explore_camera_input)` 모두 통과 |
| `tools/ci/run_tests.sh --add res://tests/unit/presentation/audio` | `8 test cases \| 0 errors \| 0 failures` |
| `tools/ci/run_ci.sh`(커밋 `54f2525`, 깨끗한 트리) | `CI_VERDICT RESULT: PASS failed_checks=0` — run `20261205T104736Z-54f2525-zbe3` · GdUnit4 testcase **587**(전 AUTO 때 572) · C2 `CHECK files=312 errors=0` · C3 `LAYER_CHECK RESULT: PASS violations=0 files=333` · C6 409 s(제한 1500 s) · C5 모듈 CLI = not_applicable(P4 산출물 — 원래 그렇다) |
| `tools/ci/run_ci.sh --phase 2 --windowed`(커밋한 깨끗한 트리) | **`CI_VERDICT RESULT: FAIL failed_checks=1` — W1만**(run `20261205T212246Z-7cc9585-2qkq`, 커밋 `7cc9585` 깨끗한 트리 — G1 `dirty=False phase=2` 통과 · C6 headless 587 testcase 통과 · L1·V7 통과). W1 창 모드 10개 중 **탐험 SCN-01·SCN-02 2/2 · 셸 4/4 통과**, 실패 4개(`test_perf_windowed` 2 · `test_explore_visuals` 2)는 모두 **창이 한 프레임도 그리지 못함**(`the W1 window did not draw` · `window never drew a frame (can_draw=false)` · 화면 값 `(0, 0, 0)`). 원인 = 실행 시각(2026-12-06 06:2x) macOS 세션이 **잠겨 있음**(`ioreg` `CGSSessionScreenIsLocked=Yes` — 잠긴 화면에서는 창 그리기가 멈춘다). `caffeinate -u`로 화면을 깨워 `test_perf_windowed.gd`만 다시 돌려도 같은 실패. 이 두 파일과 그들이 쓰는 코드는 이번 라운드에서 바꾸지 않았다(`git diff 447211c -- tests/ui/ presentation/app/` 비어 있음 — 상자 하나 그리기·고정 카메라 화면 색). → **화면이 풀린 상태에서 같은 명령을 다시 돌려야 한다**(작업자가 잠금을 풀 수 없음 — Queen 결정 요청 Q-FX3-4) |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=37 mismatches=0` |

## 볼 스크린샷 (실제 창 1280×720 — 실제 셸 부팅 → 메인 메뉴 클릭 → 시험 허브, `build/scratch/FX3/capture_driver.gd`로 자리만 잡고 입력은 키 이벤트)

| 파일 | 자리(옛 스크린샷) | 무엇이 보여야 하나 |
|---|---|---|
| `docs/phase-reports/evidence/P2/auto/fx3_01_house_wall_jump.jpg` | 집 북쪽 벽에 등(카메라 = 벽 쪽), 처마 밑 점프 꼭대기(옛 `auto_06`) | 화면이 머리로 가득 차지 않음 — 머리 위를 넘어 내려다보며 보코 전체가 작게 |
| `fx3_02_gap_south_exit.jpg` | 좁은 틈 안에서 카메라를 어긋나게(Q) 한 뒤 남쪽 출구로 걸어 나온 순간(옛 `auto_07`) | 머리 위 높이에서 틈과 보코 전체 |
| `fx3_03_tree5_push_jump.jpg` | 나무5 북동쪽에서 나무를 밀며 점프(옛 `auto_09`) | 발이 잘리지 않고 보코 전체 |
| `fx3_04_behind_house.jpg` | 집 뒤 벽 0.3 m 앞, 북쪽을 봄 — 카메라와 보코 사이에 집(옛 `auto_05`) | 벽 위에서 내려다봄, 카메라가 벽·지붕 속 아님 |
| `fx3_05_fence_jump_peak.jpg` | 북쪽 울타리 0.9 m 앞 달리기 점프 꼭대기 | 울타리 위에서 막혀 섬 안에 남음 |
| `fx3_06_door_push.jpg` | 문(서쪽 면)을 걸어서 밀기 | 문 꾸밈이 벽에 붙어 보코와 겹치지 않음 |
| `fx3_07_closest_overhead_tree2.jpg` | 다시 실행 대본 틱 41780(나무2 밀며 달리기) — 이번 실행에서 카메라가 가슴에 가장 가까웠던 순간(1.08 m, 높이각 86.7°) | 가장 나쁜 경우가 어떻게 보이는지 |

## Queen 결정 요청

- **Q-FX3-1** 정본 변경 요청 1~6 반영(특히 §4.1.3 수평 감쇠 제거 · 미리 올림 2.0 m · 89° 너머 · 0.3 s 지키기 — 체감 조정 대상).
- **Q-FX3-2** 도구 변경 요청 1(F-1 검출기 `cam_close`)을 다음 도구 작업에 — 지금은 다시 실행 기록에서 따로 잰다.
- **Q-FX3-3** `project.godot` 층 5 이름(`Boundary`) — 계약 변경 요청 2.
- **Q-FX3-4** 끝 조건 "커밋한 깨끗한 트리에서 `run_ci.sh --phase 2 --windowed` PASS"가 W1 창 그리기(잠긴 화면)로 막혔다 — 화면을 푼 뒤 같은 커밋에서 다시 실행이 필요하다(headless 전체·탐험 창 시험은 통과).

## 마지막 커밋 · 브랜치

브랜치 `worktree-agent-ad66d12e4a9808c17` · 코드·도구·시험 마지막 커밋 `7cc9585`(게이트 실행 대상) · 이 메모를 채운 커밋은 그 뒤(문서만). push 하지 않음.
