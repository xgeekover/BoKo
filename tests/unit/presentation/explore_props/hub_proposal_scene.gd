extends RefCounted
## [시험 도우미 — 계획 ID 없음, suite 아님] P4-W W1 허브 배치 제안(w1_hub_proposal.json — PHASE4_NOTES_W §6)을 마커 트리로 만든다.
## markers[] = {name, pos [x,y,z] m, yaw 도, scale(선택 — 균일), children[](같은 꼴 — 그 마커 아래 Marker3D)}. 시험·미리보기 캡처가 같은 함수를 쓴다.
## 단계 3 P4-H가 실제 허브 씬(.tscn — 스크립트 없는 Marker3D)에 옮길 때도 이 표가 기준이다.

const PROPOSAL: String = "res://tests/unit/presentation/explore_props/w1_hub_proposal.json"
## 허브 변화(state_props) 노드 — world.json hub.state_props(정본 5) + 제안 1(BakerySmoke)
const STATE_NODES: Array[String] = ["FlagWaving", "LumiMapOnTower", "BridgeFixed", "WindRoadRibbon", "BokoStatue", "BakerySmoke"]


static func load_doc(path: String = PROPOSAL) -> Dictionary:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or not (j.data is Dictionary):
		return {}
	return j.data


## 뿌리 Node3D("HubScene") + 마커 트리
static func build_markers(doc: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "HubScene"
	for m: Variant in doc.get("markers", []):
		root.add_child(_marker(m as Dictionary))
	return root


static func _marker(d: Dictionary) -> Marker3D:
	var m := Marker3D.new()
	m.name = String(d.get("name", "Marker"))
	var p: Array = d.get("pos", [0, 0, 0])
	var s: float = float(d.get("scale", 1.0))
	m.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(d.get("yaw", 0.0)))).scaled(Vector3.ONE * s),
			Vector3(float(p[0]), float(p[1]), float(p[2])))
	for c: Variant in d.get("children", []):
		m.add_child(_marker(c as Dictionary))
	return m


## 마커 이름 → 제안 사전(자식 제외 위치 확인용)
static func marker_entry(doc: Dictionary, marker_name: String) -> Dictionary:
	for m: Variant in doc.get("markers", []):
		if String((m as Dictionary).get("name", "")) == marker_name:
			return m
	return {}
