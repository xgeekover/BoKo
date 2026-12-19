# AUTO-P4-01 실행 요약 — boko_sep

| 검출기 | 수 | 근거 |
|---|---|---|
| ① 크래시 | 0 | 결과 줄 DONE · 종료 코드 0 |
| ② BokoLog ERROR | 0 | `[BoKo ERROR]` 0 · `SCRIPT ERROR` 0 |
| ③ 전환 막힘 | 0 | — |
| ④ 누를 것 못 찾음 | 0 | — |
| ⑤ 빈 그림 | 0 | 판정 15장 |
| ⑥ 값·목적지 | 0 | — |
| ⑦ 화면 규칙 | 0 | 잰 상태 4 · 누를 것 28 |

- 걸음: 62 / 62 · 화면: coding_editor, explore_hud, main_menu, mission_panel, pause, stage_select, world_map
- 대본 표시(mark — 판정 아님): 0
- (P6-D) 월드 열거(데이터) vs 출시 월드 표: 데이터 adventure_island,robo_factory,mystery_forest,space_adventure · 표에 없는 월드(경고) 0 · 없는 출시 월드(경고) 0
- (P6-D) 그려진 알림: 보상 배지 0 · 레벨 업 배너 0 · 업적 토스트 0
- 창 밖 손길(판정 아님 — 대본 밖 입력은 점검 노드가 막음): 입력 0 · 마우스 움직임 0 · 포커스 변화 4
  - `bs_menu` focus window_out
  - `bs_menu` focus app_out
  - `bs_menu` focus window_in
  - `bs_menu` focus app_in
- 판정: **PASS**
- MAN-P4-01 사람 몫(작성자 아닌 사람 · 기준 해답을 보지 않고 · 헷갈린 곳 · 재미) — 사람 확인 대기(D-073)
