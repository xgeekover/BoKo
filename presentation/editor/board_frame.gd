class_name BoardFrame
extends Panel
## [P3 단계 0 스텁 — 구현 P3-C] 퍼즐 화면의 보드 사각형(ARCHITECTURE v0.9.5 §7.2 — UI_UX_SPEC §4.3·§4.4 표의 "BoardView" 칸, Queen D-056 C-8).
## BoardTexture(TextureRect) + BoardViewport(SubViewport, own_world_3d) + BoardOverlay를 품고, SubViewport 물리 크기
## (사각형 논리 크기 × 캔버스 최종 배율 × render_scale)·PERFORMANCE_PLAN §5.10 SV-1 픽셀 상한·SV-2 갱신 빈도·100 ms 디바운스를 맡는다.
## `SubViewportContainer(stretch)`는 쓰지 않는다(BRIEF §8 B4). 공개 API = ARCHITECTURE v0.9.6 §7.2(Queen D-057 CR-9).


func get_board_viewport() -> SubViewport:
	return null


func get_overlay() -> BoardOverlay:
	return null


## SV-2 세 경우: &"running"(매 프레임) | &"editing"(low·medium 30 Hz / high 매 프레임) | &"suspended"(모달 아래·트리 일시정지 — 멈춤)
func set_render_state(_state: StringName) -> void:
	pass


## 지금 SubViewport 물리 크기(SV-1 상한 적용 뒤 — TEST_PLAN PB-T10)
func get_render_size() -> Vector2i:
	return Vector2i.ZERO
