class_name BoardView
extends Node3D
## [P3 단계 0 스텁 — 구현 P3-C] 퍼즐 보드 3D 타일 노드(ARCHITECTURE v0.9.5 §7.2 — 타일 종류별 MultiMeshInstance3D, 절차적 로우폴리,
## TEST_PLAN PB-T05). 화면의 보드 사각형(SubViewport 크기 계산)은 이것이 아니라 BoardFrame(presentation/editor) — Queen D-056 C-8.

## 보드 → 3D 규약(Queen D-056 C-10, ARCHITECTURE §7.2): 칸 한 변(m)
const CELL_SIZE: float = 1.0
## 높이 한 단(m) — 높이 h 칸 위의 y = h × HEIGHT_STEP(TEST_PLAN IT-CE-05)
const HEIGHT_STEP: float = 0.5
