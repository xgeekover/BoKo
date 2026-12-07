class_name BoardFrame
extends Panel
## [P3 단계 0 스텁 — 구현 P3-C] 퍼즐 화면의 보드 사각형(ARCHITECTURE v0.9.5 §7.2 — UI_UX_SPEC §4.3·§4.4 표의 "BoardView" 칸, Queen D-056 C-8).
## BoardTexture(TextureRect) + BoardViewport(SubViewport, own_world_3d) + BoardOverlay를 품고, SubViewport 물리 크기
## (사각형 논리 크기 × 캔버스 최종 배율 × render_scale)·PERFORMANCE_PLAN §5.10 SV-1 픽셀 상한·SV-2 갱신 빈도·100 ms 디바운스를 맡는다.
## `SubViewportContainer(stretch)`는 쓰지 않는다(BRIEF §8 B4). 공개 API(3D 호스트 얻기·SV-2 상태 알림 등)는 정본에 없다 →
## PHASE3_NOTES_S "계약 변경 요청" CR-9.
