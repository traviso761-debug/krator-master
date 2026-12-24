extends RefCounted
## Mycelia's undergrowth (asked for 2026-12-16): the knee-high layer between the sward (`my_grass.gd`) and the
## stalk fungi. Three species, three variants each, built like the rest (`my_species.gd` calls `build`):
##   hyphal_tuft    a low cushion of white hyphae, fine threads fanning out over the ground from it
##   feather_fungus lilac fronds branching flat, a fern of fungal flesh, knee high
##   spore_bracken  olive fronds arching over the canyon floors, each ending in a curled crozier that glows mint

const MyMesh := preload("res://mycelia/my_mesh.gd")

const IDS := ["hyphal_tuft", "feather_fungus", "spore_bracken"]


static func has(id: String) -> bool:
	return IDS.has(id)


static func build(id: String, r: RefCounted, form: int) -> Dictionary:
	match id:
		"hyphal_tuft": return _hyphal_tuft(r, form)
		"feather_fungus": return _feather_fungus(r, form)
		"spore_bracken": return _spore_bracken(r, form)
	return {}


static func L(hex: String) -> Color:
	return MyMesh.lin(hex)


static func j(r: RefCounted, a: float, b: float) -> float:
	return float(r.call("range_f", a, b))


static func _hyphal_tuft(r: RefCounted, v: int) -> Dictionary:
	var mound := MyMesh.buf()
	var strands := MyMesh.buf()
	var rad := j(r, 0.22, 0.32) + 0.08 * float(v)
	MyMesh.patch(mound, Vector3(0, -0.02, 0), rad, 0.14 + 0.03 * float(v), L("#f7f4ee"), L("#d6cfc2"), 6, 0.22, 20, 4, 2.0)
	for i in 26 + v * 8:
		var a := j(r, 0.0, TAU)
		var out := Vector3(cos(a), 0.0, sin(a))
		var base := out * rad * j(r, 0.6, 0.95) + Vector3(0, j(r, 0.02, 0.07), 0)
		var ln := j(r, 0.2, 0.45) * (1.0 + 0.3 * float(v))
		var dir := (out + Vector3(0, 0.25, 0)).normalized()
		# each thread arcs out and lies down on the ground at its end
		var bend := Vector3(0, -ln * 0.35 - base.y, 0)
		MyMesh.blade(strands, base, dir, ln, j(r, 0.008, 0.014), out.rotated(Vector3.UP, PI * 0.5), bend,
				L("#e2dccf"), L("#f8f6f2"), 3)
	return {"mesh": MyMesh.build([[mound, MyMesh.body("ground.mycelium.pale", 0.9)],
			[strands, MyMesh.body("ground.mycelium.pale", 0.9, Vector2(4.0, 4.0), true)]]), "radius": rad + 0.4}


## A frond: a rachis arching from base along heading yaw (rising by rise, reaching length), leaflets in pairs along
## it, shrinking toward the tip; with curl > 0 the tip rolls forward and down into a crozier of that radius.
## Returns the crozier's last point (the tip).
static func _frond(R: Dictionary, P: Dictionary, r: RefCounted, base: Vector3, yaw: float, length: float, rise: float,
		rach_r: float, pin_len: float, pin_w: float, n_pin: int, c0: Color, c1: Color, curl := 0.0) -> Vector3:
	var hd := Vector3(cos(yaw), 0.0, sin(yaw))
	var pts: Array = []
	for i in 9:
		var t := float(i) / 8.0
		pts.append(base + hd * length * t + Vector3(0, rise * sin(t * PI * 0.62), 0))
	var main_n := pts.size()
	if curl > 0.0:
		var last: Vector3 = pts[main_n - 1]
		var tng := (last - (pts[main_n - 2] as Vector3)).normalized()
		var axis := hd.cross(Vector3.UP).normalized()
		var n := (Vector3.DOWN - tng * tng.dot(Vector3.DOWN)).normalized()
		var c := last + n * curl
		# turn the spiral the way that carries it on along the rachis
		var sgn := 1.0 if (-(axis.cross(-n))).dot(tng) >= 0.0 else -1.0
		for k in range(1, 9):
			var th := float(k) * 0.5 * sgn
			var rho := curl * (1.0 - 0.08 * float(k))
			pts.append(c + (-n).rotated(axis, th) * rho)
	var rads: Array = []
	var cols: Array = []
	for i in pts.size():
		var t := float(i) / float(pts.size() - 1)
		rads.append(rach_r * lerpf(1.0, 0.35, t))
		cols.append(c0.lerp(c1, t))
	MyMesh.tube(R, pts, rads, cols, 5, 1.0, 1.5, 0, 0.0, true)
	for jn in n_pin:
		var t := 0.18 + 0.72 * float(jn) / float(maxi(1, n_pin - 1))
		var f := t * 8.0
		var i0 := mini(int(f), 7)
		var p: Vector3 = (pts[i0] as Vector3).lerp(pts[i0 + 1], f - float(i0))
		var tg := ((pts[i0 + 1] as Vector3) - (pts[i0] as Vector3)).normalized()
		var side := tg.cross(Vector3.UP).normalized()
		for s: float in [-1.0, 1.0]:
			var d := (side * s * 0.85 + tg * 0.4 + Vector3.UP * 0.12).normalized()
			var ln := pin_len * (1.0 - 0.55 * t) * (0.7 + 0.3 * sin(t * PI)) * j(r, 0.85, 1.15)
			MyMesh.blade(P, p, d, ln, pin_w * (1.0 - 0.35 * t), tg, Vector3(0, -ln * 0.25, 0), c0.lerp(c1, t), c1, 2)
	return pts[pts.size() - 1]


static func _feather_fungus(r: RefCounted, v: int) -> Dictionary:
	var R := MyMesh.buf()
	var P := MyMesh.buf()
	var n := 5 + v * 2
	var a0 := j(r, 0.0, TAU)
	for i in n:
		var yaw := a0 + TAU * float(i) / float(n) + j(r, -0.3, 0.3)
		var base := Vector3(cos(yaw), 0.0, sin(yaw)) * 0.05 + Vector3(0, -0.03, 0)
		_frond(R, P, r, base, yaw, j(r, 0.45, 0.8), j(r, 0.25, 0.45), 0.012, 0.13, 0.05, 9,
				L("#b9a2e0"), L("#f3ebff"))
	return {"mesh": MyMesh.build([[R, MyMesh.body("organic.fungus.stalk", 0.86)],
			[P, MyMesh.body("organic.fungus.stalk", 0.84, Vector2.ONE, true)]]), "radius": 0.75}


static func _spore_bracken(r: RefCounted, v: int) -> Dictionary:
	var R := MyMesh.buf()
	var P := MyMesh.buf()
	var T := MyMesh.buf()
	var g := L("#8fffd0")
	var n := 3 + v
	var a0 := j(r, 0.0, TAU)
	for i in n:
		var yaw := a0 + TAU * float(i) / float(n) + j(r, -0.4, 0.4)
		var base := Vector3(cos(yaw), 0.0, sin(yaw)) * 0.06 + Vector3(0, -0.04, 0)
		var tip := _frond(R, P, r, base, yaw, j(r, 0.6, 1.0), j(r, 0.7, 1.1), 0.018, 0.2, 0.07, 11,
				L("#4f5a32"), L("#b8c27a"), j(r, 0.06, 0.09))
		MyMesh.ellipsoid(T, tip, Vector3(0.035, 0.035, 0.035), Color.WHITE, Color.WHITE, 8, 5)
	return {"mesh": MyMesh.build([[R, MyMesh.body("organic.fungus.stalk", 0.86)],
			[P, MyMesh.body("organic.fungus.gill", 0.84, Vector2.ONE, true)],
			[T, MyMesh.glow("organic.tube.waxy", g, 1.8)]]), "radius": 1.1,
			"glows": [{"at": Vector3(0, 0.8, 0), "colour": g, "energy": 0.12}]}
