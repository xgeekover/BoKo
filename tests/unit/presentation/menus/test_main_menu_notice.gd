extends GdUnitTestSuite
## 메인 메뉴 저장 상태 안내 문구가 원인별로 골라지는지(Phase 1 수정 F-20). 회귀: 충돌 모드에서도 "새 버전 — 업데이트해 주세요"
## (`core.ui.notice.read_only`)를 띄우던 결함 — SaveManager.is_read_only()가 충돌에서도 참이기 때문. 실물 함수만(대역 없음).

const MainMenuScreen = preload("res://presentation/menus/main_menu/main_menu_screen.gd")


func test_conflict_shows_conflict_notice_not_update_notice() -> void:
	# 충돌이면 is_read_only()도 참이다(SaveManager) — 그래도 충돌 안내여야 한다
	assert_str(MainMenuScreen.save_state_notice_key(true, false, true)).is_equal("core.parent.save_conflict")


func test_unavailable_shows_unavailable_notice() -> void:
	assert_str(MainMenuScreen.save_state_notice_key(false, true, false)).is_equal("core.ui.notice.save_unavailable")


func test_newer_version_shows_update_notice() -> void:
	assert_str(MainMenuScreen.save_state_notice_key(false, false, true)).is_equal("core.ui.notice.read_only")


func test_normal_save_shows_nothing() -> void:
	assert_str(MainMenuScreen.save_state_notice_key(false, false, false)).is_equal("")
