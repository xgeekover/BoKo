# Phase 3 단계 4 지시 (Queen → P3-H 조립, 그다음 P3-M 측정, 2026-12-07)

> 입력: `PHASE3_PLAN.md`(단계 4 행 · 부록 A P3-H 행 · 부록 C) · BRIEF D-055~D-062 · 단계 2·3 메모 `PHASE3_NOTES_{S,A,B,C,D,E,F,V,G}.md` ·
> 공통 규칙 = `PHASE3_STEP2_BRIEF.md` §1~§4와 `PHASE3_STEP3_BRIEF.md` §2(검증 기준 — headless R1·R3(창 모드만), 창 모드 ID는 `--windowed`, 화면 잠김 확인).
> **단계 4를 둘로 나눈다**(계획의 P3-H 한 행 → 조립 H, 측정 M): 측정은 다른 작업자·CI가 없는 조용한 때 해야 해서 조립이 메인에 들어간 뒤 따로 돈다.

## 1. 메인 상태 (7b68721 — 단계 3까지 병합)

- 합친 실행 `20261207T115327Z-7b68721-aubm`(headless `--phase 3`): R1 missing 12 = **ES-T01~T11 · UX-A09**(P3-H 몫), R3 = 창 모드 7개 실행 안 됨 + **UX-A10 실패 1줄**(아래 D-062), 그 밖 pass, G1 깨끗.
- 화면·편집기·오버레이·세션·컨트롤러·어댑터·보드는 각각 있다. **화면 ↔ 세션 ↔ 컨트롤러 ↔ 어댑터 ↔ 오버레이 ↔ 편집기 연결**이 아직 없다(V 그림의 빈 블록 상자·보코 없음 = 대역).

## 2. P3-H 조립 (worktree) — 소유: `presentation/**`·`core/**`·`localization/**`·`tests/**`(남이 이 단계에 없음 — 계획 ID 태그는 아래 자기 ID만) · `docs/phase-reports/PHASE3_NOTES_H.md` · `docs/phase-reports/evidence/P3/h_*`

1. **조립**: CodingEditorScreen이 열린 세션(StageSession)의 컨트롤러·디버거·팔레트·한도를 BlockEditor(`bind`·`bind_services`·`set_locked`·`highlight`·`show_run_counts`·`show_issues`·**`show_step_info`** — AR 0.9.8 §7.2, D-061)와 BoardOverlay·제어 바에 연결, BoardFrame SubViewport에 PuzzleStage(실제 절차 보코 리그) 호스트(`get_3d_host`). 실행·한 단계·멈춤·처음 자리로·다시 실행·해 보기·기록하기·힌트가 화면에서 끝까지 동작. 일시정지 중계는 PuzzleStage 한 곳(D-061).
2. **일시정지 메뉴 목적지(D-061)**: 목적지 화면이 없는 항목(P3 = 섬으로·월드맵)은 보이지 않는다 — `leave_stage`가 T18 연쇄로 BOOT_ERROR·월드 unavailable이 되는 길을 막는다. 시험 포함.
3. **계획 ID(12)**: ES-T01·T02·T03ⓥ·T04·T05ⓦ(`tests/ui/test_puzzle_windowed.gd`)·T06~T09·T10◐·T11(`tests/integration/coding/test_execution_safety.gd`) · UX-A09ⓦ(`tests/ui/`, 입력 지연). ES-T03·ES-T10의 섬·월드맵 행 변형 목적지 = 메인 메뉴(원형 P4, D-061) — 파일 머리 주석·메모 "변형 실행" 행. P3-G의 `tests/integration/coding/puzzle_rig_harness.gd`를 다시 쓴다.
4. **P1 변형의 원형 재실행(VR-4 — 이 Phase 게이트 조건)**: IT-LO-03(실행 중 언어 전환 — 실제 코딩 엔진 실행) · IT-SL-03(초안이 있는 스테이지 진입 → 퍼즐 화면에 블록으로 보임) · IT-LO-06(화면 순회 ko·en에 퍼즐 상태 — 준비·실행·실패·둘러보기). 같은 함수 본문을 원형 입력으로 바꾸고 머리 주석 `P1 변형`을 지운다(TEST_PLAN §5.7 VR-4). 퍼즐 상태를 UX-A 화면 순회(`tests/integration/ui/screen_tour.gd`)에도 더한다(Q-D2).
5. **D-062 — UX-A10 `hills_8x8`(높이 0~3) Compact 깊이 31.9 < 32**: 카메라는 이미 여백 6 % 한도까지 채운다(P3-G 88 %) → 카메라 결함이 아니라 **콘텐츠 한계**. 기준(32)·다른 판정은 그대로 두고, 이 보드를 시험 안에서 "Compact 읽기 한계 탐침"으로 표시해 **판정기가 이 보드를 잡아내는 것을 단언**(음성 시험 — 잡지 못하면 실패)하고, 콘텐츠로 쓰는 견본 보드들은 계속 통과해야 한다. 메모에 정본 요청 "GAME_DESIGN §4.2.1 — 8×8 + 높이 차 ≥ 3인 `iso_default` 보드는 Compact 칸 깊이 기준 미달 → `top_down`·더 작은 보드·높이 차 줄이기(P4 W1 설계 규칙)".
6. **ShellFixture 벽시계 대기(Q-D4)**: 프레임 수 대기(600)를 벽시계 한도로 — 부하에서 깨지던 셸 시험. 기존 시험 기대는 그대로.
7. **P3-D `NOTHING_TO_PRESS`의 낡은 `coding_editor` 줄 제거**(퍼즐 화면에는 누를 것이 있다) — 지우고 UX-A06이 퍼즐 화면을 실제로 판정하는지 확인.
8. **시연 기록**: 실제 창(잠금 확인)에서 퍼즐 준비 → 블록 끌어 놓기 → 실행(강조·발자국) → 한 단계(정보) → 실패 패널 → 경고 "앗!" → 해 보기 배너 → 일시정지 메뉴, 그림 `docs/phase-reports/evidence/P3/h_*.png`(장당 ≤ 300 KB) + 메모의 시연 표. 창이 그리지 못하면 "창 실행 대기"로.
9. 검증: headless `tools/ci/run_ci.sh --phase 3` → 실패는 R3(창 모드 실행 안 됨)뿐이어야 한다(R1 missing 0 — 모든 P3 ID가 소스에 있음). 화면이 그릴 수 있으면 `--phase 3 --windowed`(ES-T05·UX-A09·SCN-03·UX-A03·P1·P2 창 ID).

## 3. P3-M 측정 (H 병합 뒤, 조용한 때 — 다른 Godot 실행 없음)

1. **C6·W1 실측**(조용한 상태 3회) → TEST_PLAN "실측 × 5" 규칙의 새 타임아웃 값 제안(개정은 단계 6 — C-15).
2. **Q-G2 VM 단계 비용**: BENCH-07 1,000회(C-14) + 원인 분석(시제품 3~6 µs vs 지금 12~18 µs — 프로파일·핫스팟), 실제 퍼즐에서 `frame_step_budget` 200의 프레임 비용. 고칠 것은 제안만(고침은 단계 6).
3. **BENCH-01 실제 퍼즐 장면 + BENCH-09 A/B → PT-AB 보고서** `docs/release/perf/<날짜>_<device_id>_P3_puzzle_view_ab.md`(PERFORMANCE_PLAN §8 형식, B = 비교용 임시 코드·Mock 표시): M4 값은 참고, 기준 저사양(Windows) 없음 → **"판정 불가" + 해소 계획**(TEST_PLAN §6.4 보고형, REQ-UI-906·D-037).
4. **Windows 측정 zip 갱신**(BENCH-09 포함) + `docs/release/perf/WINDOWS_BENCH_HOWTO.md` — 사용자 일정(D-054).
5. **자동 점검 도구 창 실행 확인(Q-D3)**: 화면이 그릴 수 있으면 `tools/development/auto_playcheck/run_playcheck.sh --modes "mutation scripts bot"` → M14·`cam_close` 실제 확인. 못 하면 "창 실행 대기".
