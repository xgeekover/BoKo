class_name LowPolySky
extends RefCounted
## 구름 모양(그림 다듬기 — D-193): 납작한 바닥 + 봉우리 여럿. 면이 보이는 로우폴리지만 법선을 위로 눕히고 아래쪽에 하늘빛을 섞어 폭신하게.

const SOFT: float = 0.45          # 법선을 위로 눕히는 정도


## 구름 한 덩어리를 b에 더한다: center = 바닥 가운데, size = 폭의 절반(m), lobes = 봉우리 수. 봉우리끼리 깊이 겹치고 바닥은 납작하다
static func puff_cluster(b: LowPolyMeshBuilder, p: LowPolyPalette, center: Vector3, size: float, rng: RandomNumberGenerator, lobes: int = 5) -> void:
	var from: int = b.vertex_count()
	b.color = p.cloud()
	var top: float = 0.0
	for k: int in range(lobes):
		var u: float = 0.0 if lobes <= 1 else float(k) / float(lobes - 1) * 2.0 - 1.0            # -1 ~ 1
		u += rng.randf_range(-0.08, 0.08)
		var hump: float = 1.0 - u * u * 0.36
		var r: float = size * 0.54 * hump * rng.randf_range(0.86, 1.14)
		var at := center + Vector3(u * size * 0.56, r * 0.34, rng.randf_range(-0.16, 0.16) * size)
		b.add_blob(Vector3(r * 1.06, r * 0.82, r * 0.86), 9, 6, at, 0.045, rng)
		top = maxf(top, r * 1.16)
	b.flatten_below(from, center.y - size * 0.10)
	b.soften_normals(from, Vector3.UP, SOFT)
	b.grade_height(from, center.y - size * 0.10, center.y + top, shade(p), Color.WHITE)


## 구름 밑면에 곱하는 색(하늘빛 그늘)
static func shade(p: LowPolyPalette) -> Color:
	return Color.WHITE.lerp(p.sky_top.lightened(0.35), 0.62)
