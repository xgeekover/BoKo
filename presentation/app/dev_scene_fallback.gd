class_name DevSceneFallback
extends RefCounted
## 씬 단독 실행(F6) 대체 경로(ARCHITECTURE §4.3-3, 수정 라운드 B-04). 화면 루트의 `_ready()`가 `setup`을 받지 못한 채
## 트리에 붙었을 때(`_services == null`) 부른다: `if _services == null and not DevSceneFallback.ensure(self): return`.
## - 디버그 빌드: Autoload App의 `dev_services()`(profile dev_scene, 저장 user://dev/ — 잠금 하트비트·해제는 App)로
##   `setup(services, {})`를 대신 부른다 → true(화면이 정상으로 뜬다).
## - 릴리스 빌드(또는 App 없음): 오류 로그 후, 부팅된 서비스가 있으면 메인 메뉴로(T12 `back_to_main_menu`) → false(화면은 비활성).
## `/root` 경로는 presentation/app 안에서만 쓸 수 있어(R-3) 이 도우미가 화면 대신 App을 찾는다.


static func ensure(screen: Node) -> bool:
	var app: Node = screen.get_node_or_null(^"/root/App")
	if OS.is_debug_build() and app != null and app.has_method(&"dev_services"):
		var s: AppServices = app.call(&"dev_services") as AppServices
		if s != null:
			screen.call(&"setup", s, {})
			return true
	push_error("%s was opened without setup() — returning to the main menu (ARCHITECTURE §4.3-3)" % screen.name)
	if app != null and app.has_method(&"get_services"):
		var booted: AppServices = app.call(&"get_services") as AppServices
		if booted != null and booted.game != null:
			booted.game.back_to_main_menu()
	return false
