class_name UpdateCard
extends PanelContainer
## 메인 메뉴 오른쪽 위 「새 버전이 나왔어!」 카드(0.6.0 — ADR-0033): 업데이트 | 나중에. 새 버전이 있을 때만 만들어진다(없으면 노드 0개).
## 초점을 빼앗지 않는다 — 아이가 「이어하기」를 누르려던 참일 수 있다. 「나중에」 = 이번에 켠 동안 보이지 않는다(보호자 공간에서는 언제든).

signal update_pressed()

const BUTTON := Vector2(168.0, 64.0)

var _services: AppServices = null


static func create(services: AppServices) -> UpdateCard:
	var c := UpdateCard.new()
	c._services = services
	c.name = "UpdateCard"
	c.theme_type_variation = &"SlimPanel"
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	c.add_child(row)
	var title: Label = UiBuild.label("core.ui.update.card", &"BodyLabel")       # 판 번호는 다음 화면에 — 카드는 한 줄(메뉴 그리기 한도 80)
	title.name = "Title"
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(title)
	var go: Button = UiBuild.button("core.ui.update.now", &"SecondaryButton", BUTTON)       # 주 행동은 「이어하기」 하나(UX-R01)
	go.name = "Now"
	UiBuild.set_icon(go, "download", 36)
	go.pressed.connect(c.update_pressed.emit)
	row.add_child(go)
	var later: Button = UiBuild.button("core.ui.update.later", &"SecondaryButton", BUTTON)
	later.name = "Later"
	UiBuild.set_icon(later, "back", 36)      # 미션 「나중에」와 같은 그림(하던 곳으로)
	later.pressed.connect(services.updates.put_off)
	row.add_child(later)
	return c
