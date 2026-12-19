class_name ShaderKeeper
extends RefCounted
## (BUG-0094 — P7-LK) 재질 셰이더 살려 두기. SceneManager가 앱 수명 동안 하나 쥐고, 전환 S2(떠나는 장면 teardown 앞)에서 retain_from을 부른다.
## **왜**: Godot 4.7은 BaseMaterial3D · ParticleProcessMaterial · CanvasItemMaterial의 셰이더를 "같은 설정(셰이더 키)의 재질이 하나라도 살아 있는
##   동안"만 둔다 — 그 키의 마지막 재질이 풀리면 셰이더(GL 프로그램)를 지우고, 같은 설정의 재질이 다시 생기면 셰이더를 새로 만들어 다시 컴파일한다.
##   허브 · 퍼즐 · 월드맵은 들어올 때마다 재질을 새로 만들고 떠날 때 모두 푼다(노드 트리는 캐시하지 않음 — ADR-0024 결정 5) → 들어올 때마다 같은
##   셰이더를 다시 컴파일한다. macOS 호환 렌더러(OpenGL → Metal 변환 층)는 지운 GL 프로그램의 Metal 함수 · 파이프라인 상태를 프로세스에 남겨
##   장면 진입마다 phys_footprint가 ≈ 2 MB 는다(soak 바퀴마다 +12 ~ 14 MB — Godot 정적 메모리 · 객체 · 자원 수는 그대로). 근거 = PHASE7_NOTES_LK.md.
## **무엇**: 떠나는 장면의 재질마다 셰이더 키 서명(signature — 클래스 + bool · int 속성 값 + 객체 속성 있음/없음 — Godot 셰이더 키와 같거나 더 잘게)을
##   만들고, 처음 보는 서명이면 그 키의 재질 하나를 끝까지 쥔다 → 그 키의 사용자가 남아 셰이더가 풀리지 않고, 다시 들어와도 컴파일하지 않는다.
##   - BaseMaterial3D = 얕은 사본(텍스처 비움 · next_pass 끊음 — 텍스처는 셰이더 키가 아니다(실측) · 떠난 장면 텍스처를 붙잡지 않게).
##   - ParticleProcessMaterial · CanvasItemMaterial = **원본 그대로**(고치지 않고 쥐기만). duplicate() 사본은 원본 셰이더를 잇지 못한다 —
##     실측: 곡선 · 램프 텍스처가 있는 ParticleProcessMaterial의 사본은 원본과 다른 셰이더 RID를 받아, 사본을 쥐어도 다음 허브 진입의 파티클 재질이
##     셰이더를 새로 만들었다(soak 바퀴마다 +4.9 MB 남음 — 메모 5절). ParticleProcessMaterial은 텍스처 있음/없음이 키라 사본도 텍스처를 그대로
##     가지므로 원본을 쥐어도 더 붙잡는 것이 없고(파티클 곡선 · 램프 — 작은 절차 텍스처), CanvasItemMaterial은 텍스처가 없다.
##   - ShaderMaterial = 파일 셰이더(resource_path 있음)만 그 Shader를 쥔다. 코드로 만든 Shader는 인스턴스마다 다른 셰이더라 쥐어도 다음 것은
##     새로 컴파일한다(그런 곳은 셰이더를 static으로 공유한다 — 예 board_fog.gd).
##   - 그 밖의 재질(하늘 · 안개 등 — 엔진이 셰이더를 따로 둔다)은 보지 않는다. 쥔 재질은 어디에도 붙이지 않고 바꾸지도 않으므로 그림 · 접근성 설정과 무관하다.
## **크기**: 서명 수만큼(출시 네 월드 + 메뉴 실측은 메모) · 상한 MAX_HELD — 넘으면 더 쥐지 않고 over_cap_count()로 센다(SceneManager가 WARN 한 번).
##   본 재질 instance id는 한 번 훑는 동안만 기억한다(전환마다 쌓이지 않게).

const MAX_HELD: int = 512
## 서명에서 뺄 속성 — 셰이더와 무관하거나(그리기 순서 · 장면 사본 표시) 따로 훑는 것(next_pass)
const SKIP_PROPS: Array[String] = ["resource_local_to_scene", "render_priority", "next_pass", "script"]

static var _sig_props: Dictionary = {}   # 클래스 이름 → Array[[속성 이름, 객체 속성인가]]

var _held: Dictionary = {}               # 서명 → Resource(BaseMaterial3D 사본 | 파티클 · 캔버스 재질 원본 | Shader)
var _over_cap: int = 0


## root 아래(내부 자식 포함) 모든 재질을 본다 → 새로 쥔 서명 수. null이면 0
func retain_from(root: Node) -> int:
	if root == null or not is_instance_valid(root):
		return 0
	var before: int = _held.size()
	_scan(root, {})
	return _held.size() - before


## 재질 하나(+ next_pass 사슬) → 새로 쥐었으면 true
func retain(m: Material) -> bool:
	return _take(m, {})


func held_count() -> int:
	return _held.size()


func over_cap_count() -> int:
	return _over_cap


func has_signature(m: Material) -> bool:
	if m is ShaderMaterial:
		var sh: Shader = (m as ShaderMaterial).shader
		return sh != null and _held.has("shader:" + sh.resource_path)
	return _held.has(signature(m))


## 쥔 것 전부(시험 · 진단 — 재질 · Shader)
func held() -> Array[Resource]:
	var out: Array[Resource] = []
	for v: Variant in _held.values():
		out.append(v as Resource)
	return out


## 셰이더 키 서명: "클래스|값|값…"(속성 순서 = 그 클래스의 속성 목록 순서). bool · int = 값, 객체 = 있음 1 / 없음 0 —
## 단 BaseMaterial3D는 객체(텍스처)를 넣지 않는다(텍스처는 그 셰이더 키가 아니다 — 실측: 텍스처 있음/없음 재질의 셰이더 RID가 같다)
static func signature(m: Material) -> String:
	var parts := PackedStringArray([m.get_class()])
	var textures_in_key: bool = not (m is BaseMaterial3D)
	for p: Array in _props(m):
		var v: Variant = m.get(String(p[0]))
		if bool(p[1]):
			if textures_in_key:
				parts.append("1" if v != null else "0")
		else:
			parts.append(str(v))
	return "|".join(parts)


# ------------------------------------------------------------------------------------------------
func _scan(n: Node, seen: Dictionary) -> void:
	if n is GeometryInstance3D:
		var g := n as GeometryInstance3D
		_take(g.material_override, seen)
		_take(g.material_overlay, seen)
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			_take_mesh(mi.mesh, seen)
			for i: int in range(mi.get_surface_override_material_count()):
				_take(mi.get_surface_override_material(i), seen)
		elif n is MultiMeshInstance3D:
			var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh
			if mm != null:
				_take_mesh(mm.mesh, seen)
		elif n is GPUParticles3D:
			var gp := n as GPUParticles3D
			_take(gp.process_material, seen)
			for k: int in range(gp.draw_passes):
				_take_mesh(gp.get_draw_pass_mesh(k), seen)
		elif n is CPUParticles3D:
			_take_mesh((n as CPUParticles3D).mesh, seen)
	elif n is CanvasItem:
		_take((n as CanvasItem).material, seen)
		if n is GPUParticles2D:
			_take((n as GPUParticles2D).process_material, seen)
	for c: Node in n.get_children(true):
		_scan(c, seen)


func _take_mesh(mesh: Mesh, seen: Dictionary) -> void:
	if mesh == null:
		return
	for i: int in range(mesh.get_surface_count()):
		_take(mesh.surface_get_material(i), seen)


func _take(m: Material, seen: Dictionary) -> bool:
	if m == null or seen.has(m.get_instance_id()):
		return false
	seen[m.get_instance_id()] = true
	var added: bool = _hold(m)
	if m.next_pass != null:
		added = _take(m.next_pass, seen) or added
	return added


func _hold(m: Material) -> bool:
	var key: String = ""
	var keep: Resource = null
	if m is ShaderMaterial:
		var sh: Shader = (m as ShaderMaterial).shader
		if sh == null or sh.resource_path.is_empty():
			return false
		key = "shader:" + sh.resource_path
		if _held.has(key):
			return false
		keep = sh
	elif m is BaseMaterial3D or m is ParticleProcessMaterial or m is CanvasItemMaterial:
		key = signature(m)
		if _held.has(key):
			return false
		keep = _copy(m) if m is BaseMaterial3D else m
	else:
		return false
	if _held.size() >= MAX_HELD:
		_over_cap += 1
		return false
	_held[key] = keep
	return true


## BaseMaterial3D 얕은 사본(하위 자원은 같은 것을 가리킴) — next_pass 끊음 · 텍스처 비움 → get_rid()로 지금 그 셰이더 키의 사용자가 된다
## (원본이 같은 틀 안에 풀려도 셰이더가 남는다 — 실측)
static func _copy(m: Material) -> Material:
	var c: Material = m.duplicate() as Material
	c.next_pass = null
	for p: Array in _props(c):
		if bool(p[1]) and c.get(String(p[0])) is Texture:
			c.set(String(p[0]), null)
	c.get_rid()
	return c


## 서명에 쓰는 속성(클래스마다 한 번 — 값의 형만 보고 고른다: bool · int · 객체, SKIP_PROPS 뺌)
static func _props(m: Material) -> Array:
	var cls: String = m.get_class()
	if _sig_props.has(cls):
		return _sig_props[cls] as Array
	var out: Array = []
	for pr: Dictionary in m.get_property_list():
		var pname: String = String(pr["name"])
		if SKIP_PROPS.has(pname):
			continue
		var t: int = int(pr["type"])
		if t == TYPE_BOOL or t == TYPE_INT:
			out.append([pname, false])
		elif t == TYPE_OBJECT:
			out.append([pname, true])
	_sig_props[cls] = out
	return out
