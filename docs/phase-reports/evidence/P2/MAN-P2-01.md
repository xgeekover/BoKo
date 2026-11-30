# MAN-P2-01 캐릭터 이동 시연 — 걷기·달리기·회전·점프·상호작용 (작성자 시연 기록)

> TEST_PLAN §7.1 양식 · §7.2 MAN-P2-01("걷기·달리기·회전·점프·상호작용 각각 시연 영상(또는 연속 스크린샷), 애니메이션 상태가 동작과 맞음 —
> 작성자 가능"). 게이트 REQ-PROC-121의 작성자 시연 몫(창 모드 SCN-01과 함께). 기록 P2-D, 2026-11-30.

| 항목 | 값 |
|---|---|
| 빌드 | 커밋 `f225c56`(시연 캡처 때 코드 — 그 뒤 코드 변경은 F3 오버레이 연결 `71fcdcb`뿐, 이동·리그·소리 무관) · Core 0.1.0 · Godot 4.7.2.stable.official.ed1daf0bf 에디터 바이너리(디버그) · 창 모드 실행 `tools/ci/g --windowed --resolution 1920x1080 --audio-driver Dummy --path . --script res://build/scratch/P2-D/capture.gd -- --mode=demo …`(스크래치 캡처 스크립트 — **실제 셸 main.tscn → App.boot → 메인 메뉴 「탐험 시험」 단추 → 조립된 시험 허브**, 입력 = 실제 키 이벤트 W·Shift·S·Space·E가 InputMap → 셸 InputManager → PlayerController) |
| 기기 | M4 개발 머신 · macOS 27.2 · 화면 1920×1080@60(배율 1.0). **창 = 1900×920**(1920×1080 요청을 macOS가 메뉴 막대·Dock을 뺀 작업 영역에 맞춰 줄임 — PHASE2_NOTES_D N-D09) |
| 실행자 | 작성자(P2-D) — 이 항목은 작성자 가능 |
| 일시 | 2026-11-30 10:05 (UTC 01:05) |
| 같이 돈 CI | run_id `20261130T011533Z-f9d0c72-fgt1`(커밋 `f9d0c72`, `run_ci.sh --phase 2 --windowed` → `CI_VERDICT RESULT: PASS failed_checks=0` — SCN-01 10.5 s·SCN-02 34.3 s 창 모드 통과) |
| 효과음 | 캡처는 `--audio-driver Dummy`(스피커로 내지 않음) — 재생 **요청**은 AudioManager 기록으로 셌다. 사람 귀 확인은 사용자 점검(PHASE2_MANUAL_CHECKS §6) |

| # | 확인 | 절차 | 기대 | 결과(통과 / 문제[심각도] / 해당 없음) | 증거(스크린샷) |
|---|---|---|---|---|---|
| 1 | 걷기 | 생성 지점에서 `W`를 누른 채 0.6 s 뒤부터 0.25 s 간격 3장 | 북쪽으로 이동, 수평 속도 3.0 m/s, 리그 `walk`(바운스·팔다리 흔들기), 발소리 | **통과** — 리그 `walk` 3/3장, 3.00 m/s, z 6.31 → 5.51 → 4.76, 발소리 재생 | `demo/walk_1~3.jpg` |
| 2 | 달리기 | `W` + `Shift` 0.6 s 뒤 0.2 s 간격 3장 | 5.5 m/s, 리그 `run`(앞으로 숙임·깃발 눕기), 발소리 간격 짧아짐 | **통과** — 리그 `run` 3/3장, 5.50 m/s | `demo/run_1~3.jpg` |
| 3 | 멈춤 | 손 떼고 0.8 s | 곧 멈춤, 리그 `idle` | **통과** — 0.00 m/s, `idle` | `build/evidence/P2/demo/stop.png` |
| 4 | 회전 | 멈춘 채 `S`를 톡(4 물리 프레임) → 3 프레임 간격 4장 | 제자리에서 뒤로 돎(위치 그대로), 리그 `turn` | **통과** — 리그 `turn` 4/4장, 위치 (0.00, 0.00, −2.95) 그대로, 옆모습 → 뒤돌아봄 | `demo/turn_1·2·4.jpg` |
| 5 | 점프 | 북쪽을 다시 본 뒤 `Space` → 6 프레임 간격 5장 | 떠올랐다 내려옴(정점 ≈ 1.1 m), 리그 `jump`, 점프·착지 소리 | **통과** — 리그 `jump` 5/5장, 발 높이 0.43 → 0.87 → 1.14 → 1.15 → 0.92 m, 점프 소리 1·착지 소리 1 | `demo/jump_1·3·5.jpg` |
| 6 | 상호작용(NPC) | 원기둥 NPC(test_guide) 서쪽 1.3 m로 걸어가 머리 위 표시 확인 → `E` → 6 프레임 간격 4장 → 0.8 s 뒤 1장 | 대상 표시(노란 삼각형), 보코 리그 `interact`(팔 뻗기·주머니 덮개), NPC가 보코 쪽으로 돌아봄, 상호작용 소리 | **통과** — 대상 `test_guide`, 보코 리그 `interact` 4/4장 → 끝나고 `idle`, NPC가 보코를 봄, 상호작용 소리 1 | `demo/interact_0_focus·1·3·after.jpg` |
| 7 | 애니메이션 상태 = 동작 | 1~6의 리그 상태 기록(아래 표) | 계약 상태 8종 안, 동작마다 맞는 상태 | **통과** — 대기 `idle`·걷기 `walk`·달리기 `run`·회전 `turn`·점프 `jump`·상호작용 `interact`, 계약 밖 상태 0 | 아래 표 |

문제 목록: 없음(관찰 — 효과음은 사람 귀로 듣지 않았다: 사용자 점검 몫).

## 장별 기록 (캡처 스크립트가 셸·리그에서 직접 읽은 값 — `build/evidence/P2/demo/index_demo_1920.md` 그대로)

| 장 | 동작 | 리그 상태 | 수평 속도 m/s | 위치 | 바닥 | 직전 효과음(최근 3) |
|---|---|---|---|---|---|---|
| `00_spawn` | 생성 지점(대기) | idle | 0.00 | (0.00, 0.00, 8.00) | 예 | ui_tap(「탐험 시험」 단추) |
| `walk_1` | 걷기(W) | walk | 3.00 | (0.00, 0.00, 6.31) | 예 | foot_grass ×3 |
| `walk_2` | 걷기(W) | walk | 3.00 | (0.00, 0.00, 5.51) | 예 | foot_grass ×3 |
| `walk_3` | 걷기(W) | walk | 3.00 | (0.00, 0.00, 4.76) | 예 | foot_grass ×3 |
| `run_1` | 달리기(Shift + W) | run | 5.50 | (0.00, 0.00, 0.69) | 예 | foot_grass ×3 |
| `run_2` | 달리기 | run | 5.50 | (0.00, 0.00, −0.41) | 예 | foot_grass ×3 |
| `run_3` | 달리기 | run | 5.50 | (0.00, 0.00, −1.51) | 예 | foot_grass ×3 |
| `stop` | 멈춤 | idle | 0.00 | (0.00, 0.00, −2.95) | 예 | — |
| `turn_1`~`turn_4` | 제자리 회전(S) | turn | 0.00 | (0.00, 0.00, −2.95) | 예 | — |
| `jump_1` | 점프(Space) | jump | 0.00 | (0.00, 0.43, −3.30) | 아니오 | …, jump |
| `jump_2` | 점프 | jump | 0.00 | (0.00, 0.87, −3.30) | 아니오 | …, jump |
| `jump_3` | 점프 | jump | 0.00 | (0.00, 1.14, −3.30) | 아니오 | …, jump |
| `jump_4` | 점프 | jump | 0.00 | (0.00, 1.15, −3.30) | 아니오 | …, jump |
| `jump_5` | 점프 | jump | 0.00 | (0.00, 0.92, −3.30) | 아니오 | …, jump |
| `interact_0_focus` | NPC 앞(대상 test_guide) | idle | 0.00 | (2.30, 0.00, −13.90) | 예 | foot_grass |
| `interact_1`~`4` | 상호작용(E) | interact | 0.00 | (2.30, 0.00, −13.90) | 예 | …, interact |
| `interact_after` | 상호작용 뒤 | idle | 0.00 | (2.30, 0.00, −13.90) | 예 | …, interact |

효과음 누계(이 시연 전체, AudioManager 재생 요청): 발소리 28 · 점프 1 · 착지 1 · 상호작용 1 · 단추 1.

## 증거 파일

- 저장소(축소 JPEG 950 px, 17장, 합계 약 0.6 MB): `docs/phase-reports/evidence/P2/demo/` — `00_spawn` · `walk_1~3` · `run_1~3` · `turn_1·2·4` ·
  `jump_1·3·5` · `interact_0_focus·1·3·after`.
- 원본(PNG 1900×920, 25장 + 기록 표, git 제외): `build/evidence/P2/demo/`(`menu_1920.png` 포함).
- 같은 경로의 자동 시험: SCN-01(창 모드, FakeRig) · `tests/integration/explore/test_hub_assembly.gd`(실제 리그·소리, headless — 계획 ID 없음).
