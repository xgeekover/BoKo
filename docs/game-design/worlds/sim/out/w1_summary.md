| # | stage_id | 제목 (ko / en) | 종류 | 미션 | 개념 · 새 블록 | 보드 | 목표 | par 블록/명령 | 도전 |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `s01` | 첫 걸음 / First Steps | tutorial | `m01` | 순서대로 실행 · 앞으로 가기 · `move_forward` | 3×3 | 도착 | 2 / 2 |  |
| 2 | `s02` | 빙글 돌아서 / Turn Around | tutorial | `m01` | 방향 전환(오른쪽) · `turn_right`, `turn_left`(팔레트 등장) | 3×3 | 도착 | 5 / 5 |  |
| 3 | `s03` | 보물을 찾아라 / Find the Treasure | normal | `m02` | 상호작용(줍기) · 왼쪽으로 돌기 · `interact` | 4×3 | 보석 모두 | 6 / 6 |  |
| 4 | `s04` | 한 번에 쭉! / All the Way | normal | `m02` | 블록 줄이기 — `steps` 숫자 바꾸기(최적화의 첫걸음) · `move_forward`의 `steps` | 6×5 | 도착 | 3 / 10 |  |
| 5 | `s05` | 뒷걸음 동굴 / Backstep Cave | normal | `m02` | 뒤로 가기(돌아서지 않고 나오기) · `move_backward` | 6×3 | 보석 모두 + 도착 | 7 / 12 |  |
| 6 | `s06` | 폴짝 언덕 / Hop Hill | normal | `m03` | 점프(높이 한 칸 오르내리기) · `jump` | 7×3 | 보석 모두 + 도착 | 7 / 7 |  |
| 7 | `s07` | 다리를 건너라 / Cross the Bridge | normal | `m03` | 순서가 중요해(스위치 먼저) · 상호작용(스위치) · (새 블록 없음) `interact`의 두 번째 쓰임 | 7×3 | 도착 | 7 / 11 |  |
| 8 | `s08` | 바위를 피해서 / Around the Rocks | normal | `m03` | 간단한 경로 찾기 · — | 7×6 | 도착 | 7 / 14 |  |
| 9 | `s09` | 할머니께 빵 배달 / Bread for Grandma | normal | `m04` | 상호작용(전달) · 들고 가기 · (새 블록 없음) `interact`의 세 번째 쓰임 | 5×4 | 전달 | 6 / 8 |  |
| 10 | `s10` | 숨쉬는 구름 발판 / Breathing Clouds | normal | `m04` | 기다리기(때 맞추기) · `wait` — 구름 발판 `timed_platform`(D-031) | 7×3 | 도착 | 4 / 8 |  |
| 11 | `s11` | 섬 한 바퀴 / Around the Island | normal | `m05` | 종합 응용(줍기·점프·스위치·전달) — 선택 종합 · — | 7×6 | 전달 + 보석 모두 | 12 / 14 |  |
| 12 | `s12` | 보물섬 대모험 / Treasure Island Quest | challenge | `m05` | 최적화된 명령 작성(L5) · 경로 순서 정하기 · —(도전) | 6×6 | 보석 모두 + 도착 | 13 / 23 | ★ 도전 |