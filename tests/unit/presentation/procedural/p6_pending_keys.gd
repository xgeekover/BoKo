extends RefCounted
## (P6-AR 임시 — PHASE6_NOTES_AR N-AR01) Core 0.3.0 자산 키 중 P6-AR 생성기 줄 10개(GAME_DESIGN §9.9 이름 그대로).
## `core/data/assets/asset_keys.json`의 메시·효과 줄은 **P6-SN 병합 뒤** 넣는다(브리프 §3.5 — 1a 그 파일 소유 = P6-SN). 그때까지:
##   ① 반대 방향 검사(생성기마다 키가 있다)는 **이 표에 있고 아직 파일에 없는** 생성기만 건너뛴다 — 키가 들어오면 아무것도 건너뛰지 않는다.
##   ② P6-AR 새 시험은 with_pending()(실제 파일 + 빠진 줄만 더한 표)으로 키 ↔ 생성기 ↔ 리그 길을 본다.
## 따라잡기(키 10줄을 넣는 커밋)에서 이 파일과 부르는 줄을 지운다(메모 4절).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const ENTRIES: Array[Dictionary] = [
	{"key": "core.mesh.outfit_bowtie", "kind": "mesh", "source": "procedural:outfit_bowtie"},
	{"key": "core.mesh.outfit_star_vest", "kind": "mesh", "source": "procedural:outfit_star_vest"},
	{"key": "core.mesh.acc_pinwheel", "kind": "mesh", "source": "procedural:acc_pinwheel"},
	{"key": "core.mesh.acc_lantern", "kind": "mesh", "source": "procedural:acc_lantern"},
	{"key": "core.mesh.acc_kite", "kind": "mesh", "source": "procedural:acc_kite"},
	{"key": "core.mesh.hat_crown", "kind": "mesh", "source": "procedural:hat_crown"},
	{"key": "core.mesh.acc_tangly", "kind": "mesh", "source": "procedural:acc_tangly"},
	{"key": "core.mesh.wind_bell", "kind": "mesh", "source": "procedural:wind_bell"},
	{"key": "core.fx.bell_glint", "kind": "fx", "source": "procedural:fx_bell_glint"},
	{"key": "core.fx.equip_twinkle", "kind": "fx", "source": "procedural:fx_equip_twinkle"},
]


## 실제 키 파일의 원본 사전
static func raw() -> Dictionary:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(KEYS_FILE)) != OK:
		return {}
	return j.data


## 실제 파일 + 아직 없는 위 줄(이미 있으면 파일 값 그대로)
static func with_pending() -> AssetKeyTable:
	var d: Dictionary = raw()
	var list: Array = (d.get("keys", []) as Array).duplicate(true)
	var have: Dictionary = {}
	for e: Variant in list:
		have[String((e as Dictionary).get("key", ""))] = true
	for e2: Dictionary in ENTRIES:
		if not have.has(String(e2["key"])):
			list.append(e2.duplicate())
	d["keys"] = list
	var r: Result = AssetKeyTable.from_dict(d)
	return r.value if r.ok else null


## 생성기(메시 또는 효과 이름)가 이 표에 있고 실제 파일에 아직 그 키가 없으면 참 — 반대 방향 검사가 건너뛴다
static func is_pending(generator: StringName, real: AssetKeyTable) -> bool:
	for e: Dictionary in ENTRIES:
		if ProceduralAssetLibrary.generator_of(String(e["source"])) == generator:
			return not real.has_key(String(e["key"]))
	return false
