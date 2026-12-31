extends RefCounted
## THE FAIRGROUND AT PHĒR — WORKING CLUTTER (2026-12-30).
## Sacks, drums, rope, nets, planters, shade sails, trays, spills and soot, drawn through the zone's kit
## (merged by material, solid where a walker could bump them). Every placement is a fixed table: no draws.
## A zone calls its dress_<zone>(z) as the last line of its build().

const SACK_W := 0.62
const SACK_D := 0.42
const SACK_H := 0.30


static func _sk(z: Node3D) -> RefCounted:
	return (z.get("kit") as RefCounted).get("k")


## a box in the frame (p, yaw), local min/max corners; solid adds a collider; ch chamfers the edges
static func _lb(sk: RefCounted, key: String, a: Vector3, b: Vector3, solid := false, ch := 0.0) -> void:
	if solid:
		sk.call("sb", key, a.x, a.y, a.z, b.x, b.y, b.z, ch)
	else:
		sk.call("bx", key, a.x, a.y, a.z, b.x, b.y, b.z, ch)


static func _push(sk: RefCounted, p: Vector3, yaw := 0.0) -> void:
	sk.call("push", Transform3D(Basis(Vector3.UP, yaw), p))


## a vertical closed cylinder in the current frame (base at y0)
static func _vc(k: RefCounted, key: String, c: Vector3, r: float, h: float, segs := 12, solid := false) -> void:
	k.call("cyl", key, c + Vector3(0, h * 0.5, 0), r, h, segs, solid)


## ---- props (p = point on the floor) ----

static func sack_pile(z: Node3D, p: Vector3, yaw := 0.0, rows := 3) -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	for r in rows:
		var n := rows - r
		for i in n:
			var x0 := (float(i) - float(n) * 0.5) * (SACK_W + 0.03) + float(r) * 0.0
			var y0 := float(r) * (SACK_H - 0.03)
			var wob := 0.03 * float((i + r) % 3 - 1)
			_lb(sk, "pf.sack", Vector3(x0, y0, -SACK_D * 0.5 + wob), Vector3(x0 + SACK_W, y0 + SACK_H, SACK_D * 0.5 + wob), r == 0, 0.07)
			_lb(sk, "pf.reed", Vector3(x0 + SACK_W - 0.07, y0 + 0.08, -0.06 + wob), Vector3(x0 + SACK_W + 0.04, y0 + SACK_H - 0.08, 0.06 + wob), false, 0.02)
	sk.call("pop")


static func drum(z: Node3D, p: Vector3, stain := true) -> void:
	var k: RefCounted = z.get("kit")
	var b := p
	if stain:
		_vc(k, "pf.basalt.d", p + Vector3(0.12, 0.0, 0.08), 0.52, 0.012, 14, false)
		b = p + Vector3(0, 0.012, 0)
	_vc(k, "pf.engine", b, 0.30, 0.88, 16, true)
	for hy: float in [0.16, 0.70]:
		_vc(k, "pf.iron", b + Vector3(0, hy, 0), 0.312, 0.04, 16, false)
	_vc(k, "pf.brass", b + Vector3(0.14, 0.88, 0.0), 0.045, 0.03, 8, false)


static func drum_on_side(z: Node3D, p: Vector3, yaw := 0.0) -> void:
	var k: RefCounted = z.get("kit")
	var sk := _sk(z)
	sk.call("push", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3(0, 0, 1), PI * 0.5), p + Vector3(0, 0.30, 0)))
	k.call("cyl", "pf.engine", Vector3.ZERO, 0.30, 0.88, 16, true)
	for hy: float in [-0.27, 0.27]:
		k.call("cyl", "pf.iron", Vector3(0, hy, 0), 0.312, 0.04, 16, false)
	sk.call("pop")
	_vc(k, "pf.basalt.d", p + Vector3(0.3, 0.0, 0.4), 0.42, 0.012, 12, false)


static func rope_coil(z: Node3D, p: Vector3, r := 0.38) -> void:
	var k: RefCounted = z.get("kit")
	_vc(k, "pf.reed", p, r, 0.10, 16, true)
	_vc(k, "pf.leather", p + Vector3(0, 0.10, 0), r - 0.05, 0.07, 16, false)
	_vc(k, "pf.reed", p + Vector3(0, 0.17, 0), r - 0.11, 0.06, 14, false)
	var sk := _sk(z)
	sk.call("tube", "pf.reed", PackedVector3Array([p + Vector3(r * 0.7, 0.20, 0.0), p + Vector3(r + 0.25, 0.06, 0.18), p + Vector3(r + 0.70, 0.03, 0.10)]), 0.035, 6, true)


static func net_pile(z: Node3D, p: Vector3, yaw := 0.0) -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	_lb(sk, "pf.bark", Vector3(-0.85, 0.0, -0.45), Vector3(0.85, 0.16, 0.45), true, 0.06)
	_lb(sk, "pf.bark", Vector3(-0.55, 0.14, -0.30), Vector3(0.45, 0.30, 0.32), false, 0.07)
	sk.call("pop")
	var floats := [Vector3(-0.6, 0.20, 0.35), Vector3(-0.1, 0.34, 0.20), Vector3(0.5, 0.20, -0.30), Vector3(0.75, 0.20, 0.38), Vector3(0.2, 0.36, -0.12)]
	for i in floats.size():
		var fp: Vector3 = Basis(Vector3.UP, yaw) * (floats[i] as Vector3)
		sk.call("ball", "pf.lacquer" if i % 2 == 0 else "pf.gilt", p + fp, 0.075, 10)


static func bollard(z: Node3D, p: Vector3) -> void:
	var k: RefCounted = z.get("kit")
	_vc(k, "pf.iron", p, 0.17, 0.58, 12, true)
	_vc(k, "pf.iron", p + Vector3(0, 0.58, 0), 0.22, 0.07, 12, false)
	_vc(k, "pf.reed", p + Vector3(0, 0.30, 0), 0.19, 0.08, 12, false)


static func crate(z: Node3D, p: Vector3, s := 0.6, yaw := 0.0, key := "pf.oak") -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	var h := s * 0.5
	_lb(sk, key, Vector3(-h, 0, -h), Vector3(h, s, h), true, 0.015)
	_lb(sk, "pf.iron", Vector3(-h - 0.012, s * 0.18, -h - 0.012), Vector3(h + 0.012, s * 0.25, h + 0.012))
	_lb(sk, "pf.iron", Vector3(-h - 0.012, s * 0.75, -h - 0.012), Vector3(h + 0.012, s * 0.82, h + 0.012))
	sk.call("pop")


static func fish_basket(z: Node3D, p: Vector3) -> void:
	var k: RefCounted = z.get("kit")
	_vc(k, "pf.reed", p, 0.30, 0.42, 12, true)
	_vc(k, "pf.leather", p + Vector3(0, 0.40, 0), 0.315, 0.04, 12, false)
	var sk := _sk(z)
	for i in 4:
		var a := float(i) * 1.7
		sk.call("ball", "pf.glypt.shell", p + Vector3(cos(a) * 0.14, 0.44, sin(a) * 0.14), 0.07, 8, 0.45)


static func planter(z: Node3D, p: Vector3, w: float, d: float, yaw := 0.0, flower := "pf.awning.crim") -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	var hw := w * 0.5; var hd := d * 0.5
	_lb(sk, "pf.trav.d", Vector3(-hw, 0, -hd), Vector3(hw, 0.56, hd), true)
	_lb(sk, "pf.trav", Vector3(-hw - 0.05, 0.56, -hd - 0.05), Vector3(hw + 0.05, 0.64, hd + 0.05))
	_lb(sk, "pf.cacao.dark", Vector3(-hw + 0.06, 0.64, -hd + 0.06), Vector3(hw - 0.06, 0.68, hd - 0.06))
	_lb(sk, "pf.leaf.d", Vector3(-hw - 0.004, 0.02, -hd - 0.004), Vector3(hw + 0.004, 0.14, hd + 0.004))   # damp moss at the foot
	sk.call("pop")
	var n := maxi(2, int(w / 0.42))
	var bas := Basis(Vector3.UP, yaw)
	for i in n:
		var t := (float(i) + 0.5) / float(n) - 0.5
		var lp: Vector3 = p + bas * Vector3(t * (w - 0.3), 0.86, 0.04 * float(i % 3 - 1))
		sk.call("ball", "pf.leaf" if i % 2 == 0 else "pf.leaf.d", lp, 0.27 + 0.05 * float(i % 3), 12, 0.85)
		sk.call("ball", flower if i % 3 != 1 else "pf.saffron.c", lp + bas * Vector3(0.10, 0.20, 0.10 * float(i % 2 * 2 - 1)), 0.075, 8)
		sk.call("ball", "pf.azure.c" if i % 2 == 0 else flower, lp + bas * Vector3(-0.12, 0.16, -0.12), 0.06, 8)


static func potted_tree(z: Node3D, p: Vector3) -> void:
	var k: RefCounted = z.get("kit")
	var sk := _sk(z)
	_vc(k, "pf.terra", p, 0.36, 0.58, 14, true)
	_vc(k, "pf.terra", p + Vector3(0, 0.58, 0), 0.41, 0.08, 14, false)
	_vc(k, "pf.cacao.dark", p + Vector3(0, 0.62, 0), 0.33, 0.06, 14, false)
	_vc(k, "pf.bark", p + Vector3(0, 0.62, 0), 0.06, 1.25, 8, false)
	var crown := [Vector3(0, 2.05, 0), Vector3(0.38, 1.85, 0.12), Vector3(-0.34, 1.90, -0.16), Vector3(0.05, 1.82, 0.42), Vector3(-0.1, 2.25, -0.25)]
	for i in crown.size():
		sk.call("ball", "pf.leaf" if i % 2 == 0 else "pf.leaf.d", p + (crown[i] as Vector3), 0.46 - 0.04 * float(i), 12)
	for j in 7:
		var a := float(j) * 0.9
		sk.call("ball", "pf.saffron.c", p + Vector3(cos(a) * 0.52, 1.72 + 0.09 * float(j % 3), sin(a) * 0.52), 0.06, 8)


## a cloth shade on four poles; the cloth tilts to shed rain, its valance hangs at the low edge
static func shade_sail(z: Node3D, p: Vector3, w: float, d: float, mat: String, yaw := 0.0, h := 2.6) -> void:
	var k: RefCounted = z.get("kit")
	var sk := _sk(z)
	var bas := Basis(Vector3.UP, yaw)
	var hw := w * 0.5 - 0.1; var hd := d * 0.5 - 0.1
	for cx: float in [-hw, hw]:
		for cz: float in [-hd, hd]:
			var ph := h + (0.18 if cz < 0.0 else -0.18)
			_vc(k, "pf.walnut", p + bas * Vector3(cx, 0, cz), 0.055, ph, 8, true)
			_vc(k, "pf.trav.d", p + bas * Vector3(cx, 0, cz), 0.13, 0.12, 8, false)
	sk.call("push", Transform3D(bas * Basis(Vector3(1, 0, 0), atan2(0.36, 2.0 * hd)), p + Vector3(0, h + 0.03, 0)))
	_lb(sk, mat, Vector3(-w * 0.5, 0, -d * 0.5), Vector3(w * 0.5, 0.03, d * 0.5))
	sk.call("pop")
	_push(sk, p, yaw)
	_lb(sk, mat, Vector3(-w * 0.5, h - 0.48, d * 0.5 - 0.04), Vector3(w * 0.5, h - 0.16, d * 0.5 - 0.01))
	for vi in int(w / 0.5):
		var vx := -w * 0.5 + 0.25 + 0.5 * float(vi)
		_lb(sk, "pf.gilt", Vector3(vx - 0.03, h - 0.56, d * 0.5 - 0.035), Vector3(vx + 0.03, h - 0.47, d * 0.5 - 0.015))
	sk.call("pop")


static func jars(z: Node3D, p: Vector3, n := 3) -> void:
	var k: RefCounted = z.get("kit")
	var sk := _sk(z)
	for i in n:
		var jp := p + Vector3(float(i) * 0.46 - float(n - 1) * 0.23, 0, 0.12 * float(i % 2))
		_vc(k, "pf.terra", jp, 0.20, 0.52, 12, true)
		sk.call("ball", "pf.terra", jp + Vector3(0, 0.52, 0), 0.14, 10, 0.6)
		_vc(k, "pf.terra", jp + Vector3(0, 0.56, 0), 0.08, 0.10, 10, false)


static func trough(z: Node3D, p: Vector3, l: float, yaw := 0.0) -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	_lb(sk, "pf.trav.d", Vector3(-l * 0.5, 0, -0.32), Vector3(l * 0.5, 0.52, 0.32), true)
	_lb(sk, "pf.lake", Vector3(-l * 0.5 + 0.08, 0.40, -0.24), Vector3(l * 0.5 - 0.08, 0.53, 0.24))
	sk.call("pop")


static func tray_rack(z: Node3D, p: Vector3, l: float, yaw := 0.0) -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	for px: float in [-l * 0.5, l * 0.5]:
		for pz: float in [-0.36, 0.36]:
			_lb(sk, "pf.walnut", Vector3(px - 0.05, 0, pz - 0.05), Vector3(px + 0.05, 1.70, pz + 0.05), true)
	for si in 4:
		var sy := 0.30 + 0.42 * float(si)
		_lb(sk, "pf.walnut", Vector3(-l * 0.5, sy - 0.04, -0.40), Vector3(l * 0.5, sy, 0.40))
		var nt := int(l / 0.72)
		for ti in nt:
			var tx := -l * 0.5 + 0.06 + float(ti) * (l - 0.12) / float(nt)
			var tw := (l - 0.12) / float(nt) - 0.06
			_lb(sk, "pf.reed", Vector3(tx, sy, -0.34), Vector3(tx + tw, sy + 0.05, 0.34))
			_lb(sk, "pf.cacao.dark" if (si + ti) % 3 != 0 else "pf.terra", Vector3(tx + 0.04, sy + 0.05, -0.29), Vector3(tx + tw - 0.04, sy + 0.08, 0.29))
	sk.call("pop")


static func husk_spill(z: Node3D, p: Vector3, r := 0.8) -> void:
	var k: RefCounted = z.get("kit")
	var offs := [Vector3(0, 0, 0), Vector3(r * 0.55, 0, r * 0.25), Vector3(-r * 0.40, 0, r * 0.45), Vector3(r * 0.10, 0, -r * 0.55)]
	for i in offs.size():
		_vc(k, "pf.cacao.dark" if i % 2 == 0 else "pf.bark", p + (offs[i] as Vector3) + Vector3(0, 0.004 * float(i + 1), 0), r * (0.62 - 0.1 * float(i)), 0.012 + 0.006 * float(i), 12, false)
	var sk := _sk(z)
	sk.call("ball", "pf.cacao.dark", p + Vector3(0.1, 0.0, 0.05), r * 0.38, 12, 0.32)


static func log_pile(z: Node3D, p: Vector3, l: float, yaw := 0.0) -> void:
	var k: RefCounted = z.get("kit")
	var sk := _sk(z)
	var rows := [4, 3, 2]
	for ri in rows.size():
		var n: int = rows[ri]
		for i in n:
			var lx := (float(i) - float(n - 1) * 0.5) * 0.30
			sk.call("push", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3(1, 0, 0), PI * 0.5), p + Basis(Vector3.UP, yaw) * Vector3(lx, 0.15 + 0.26 * float(ri), 0.0)))
			k.call("cyl", "pf.bark", Vector3.ZERO, 0.14, l - 0.1 * float(i % 2), 10, false)
			sk.call("pop")
	_push(sk, p, yaw)
	sk.call("sol_box", -0.62, 0.0, -l * 0.5, 0.62, 0.80, l * 0.5)
	sk.call("pop")


## a tool board on a wall: n = the wall's outward normal (unit, horizontal)
static func tool_board(z: Node3D, p: Vector3, along: float, n: Vector3) -> void:
	var sk := _sk(z)
	var yaw := atan2(n.x, n.z)
	_push(sk, p, yaw)
	_lb(sk, "pf.walnut", Vector3(-along * 0.5, 0, 0), Vector3(along * 0.5, 1.30, 0.05))
	for ti in int(along / 0.36):
		var tx := -along * 0.5 + 0.22 + 0.36 * float(ti)
		var tl := 0.55 + 0.18 * float(ti % 3)
		_lb(sk, "pf.oak" if ti % 2 == 0 else "pf.iron", Vector3(tx - 0.025, 1.12 - tl, 0.05), Vector3(tx + 0.025, 1.12, 0.09))
		_lb(sk, "pf.iron", Vector3(tx - 0.08, 1.12 - tl - (0.10 if ti % 2 == 0 else 0.0), 0.05), Vector3(tx + 0.08, 1.12 - tl + 0.08, 0.10))
	sk.call("pop")


static func hand_cart(z: Node3D, p: Vector3, yaw := 0.0) -> void:
	var k: RefCounted = z.get("kit")
	var sk := _sk(z)
	_push(sk, p, yaw)
	_lb(sk, "pf.oak", Vector3(-0.55, 0.42, -0.42), Vector3(0.55, 0.50, 0.42), true)
	for sz: float in [-0.42, 0.42]:
		_lb(sk, "pf.oak", Vector3(-0.55, 0.50, sz - 0.03), Vector3(0.55, 0.78, sz + 0.03))
	for hz: float in [-0.30, 0.30]:
		_lb(sk, "pf.walnut", Vector3(0.55, 0.52, hz - 0.03), Vector3(1.55, 0.58, hz + 0.03))
	for ci in 3:
		_lb(sk, "pf.sack", Vector3(-0.48 + 0.33 * float(ci), 0.50, -0.30), Vector3(-0.20 + 0.33 * float(ci), 0.80, 0.30), false, 0.06)
	for wz: float in [-0.50, 0.50]:
		sk.call("push", Transform3D(Basis(Vector3(1, 0, 0), PI * 0.5), Vector3(-0.1, 0.36, wz)))
		k.call("cyl", "pf.walnut", Vector3.ZERO, 0.36, 0.07, 14, false)
		k.call("cyl", "pf.iron", Vector3.ZERO, 0.08, 0.12, 8, false)
		sk.call("pop")
	sk.call("pop")


## a cable run on the floor: a low timber trough with three cables (not solid: a walker steps over it)
static func cable_run(z: Node3D, a: Vector3, b: Vector3) -> void:
	var sk := _sk(z)
	var d := b - a
	var yaw := atan2(d.x, d.z)
	var l := Vector2(d.x, d.z).length()
	_push(sk, a, yaw)
	_lb(sk, "pf.walnut", Vector3(-0.17, 0, 0), Vector3(-0.13, 0.10, l))
	_lb(sk, "pf.walnut", Vector3(0.13, 0, 0), Vector3(0.17, 0.10, l))
	_lb(sk, "pf.walnut", Vector3(-0.13, 0, 0), Vector3(0.13, 0.02, l))
	sk.call("pop")
	var side := Vector3(d.z, 0, -d.x).normalized()
	for ci in 3:
		var o := side * (-0.07 + 0.07 * float(ci)) + Vector3(0, 0.055, 0)
		sk.call("tube", "pf.bronze.d" if ci != 1 else "pf.lacquer.b", PackedVector3Array([a + o, b + o]), 0.03, 6, true)


static func bucket(z: Node3D, p: Vector3, key := "pf.copper", fill := "pf.sand") -> void:
	var k: RefCounted = z.get("kit")
	_vc(k, key, p, 0.17, 0.32, 12, true)
	_vc(k, fill, p + Vector3(0, 0.30, 0), 0.15, 0.025, 12, false)


static func cake_pallet(z: Node3D, p: Vector3, yaw := 0.0) -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	_lb(sk, "pf.pine", Vector3(-0.6, 0, -0.5), Vector3(0.6, 0.14, 0.5), true)
	for li in 4:
		var ly := 0.14 + 0.15 * float(li)
		var key := "pf.cacao.dark" if li % 2 == 0 else "pf.cacao.but"
		for ci in 3:
			var cx := -0.55 + 0.37 * float(ci)
			_lb(sk, key, Vector3(cx, ly, -0.45), Vector3(cx + 0.35, ly + 0.14, 0.45))
	_lb(sk, "pf.linen", Vector3(-0.58, 0.74, -0.47), Vector3(0.58, 0.76, 0.47))
	sk.call("pop")


static func scale_stand(z: Node3D, p: Vector3) -> void:
	var k: RefCounted = z.get("kit")
	var sk := _sk(z)
	_vc(k, "pf.walnut", p, 0.22, 0.10, 10, true)
	_vc(k, "pf.brass", p + Vector3(0, 0.10, 0), 0.04, 1.30, 8, false)
	_lb(sk, "pf.brass", p + Vector3(-0.50, 1.38, -0.025), p + Vector3(0.50, 1.43, 0.025))
	for sx: float in [-0.46, 0.46]:
		sk.call("tube", "pf.brass", PackedVector3Array([p + Vector3(sx, 1.38, 0), p + Vector3(sx, 0.98, 0)]), 0.008, 4, false)
		_vc(k, "pf.brass", p + Vector3(sx, 0.94, 0), 0.16, 0.04, 12, false)


static func basket(z: Node3D, p: Vector3, fill := "pf.cacao.dark") -> void:
	var k: RefCounted = z.get("kit")
	_vc(k, "pf.reed", p, 0.26, 0.34, 12, true)
	_vc(k, fill, p + Vector3(0, 0.30, 0), 0.23, 0.05, 12, false)


static func shovel(z: Node3D, p: Vector3, lean_x := 0.24) -> void:
	var sk := _sk(z)
	sk.call("push", Transform3D(Basis(Vector3(0, 0, 1), lean_x), p))
	_lb(sk, "pf.oak", Vector3(-0.02, 0.30, -0.02), Vector3(0.02, 1.40, 0.02))
	_lb(sk, "pf.iron", Vector3(-0.13, 0.0, -0.02), Vector3(0.13, 0.32, 0.01))
	sk.call("pop")


static func soot(z: Node3D, c: Vector3, s: Vector3) -> void:
	(z.get("kit") as RefCounted).call("bx", "pf.poche", c, s, false)


static func hay_bale(z: Node3D, p: Vector3, yaw := 0.0) -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	_lb(sk, "pf.reed", Vector3(-0.50, 0, -0.30), Vector3(0.50, 0.42, 0.30), true, 0.04)
	for bx_: float in [-0.25, 0.25]:
		_lb(sk, "pf.leather", Vector3(bx_ - 0.02, -0.005, -0.305), Vector3(bx_ + 0.02, 0.425, 0.305))
	sk.call("pop")


static func straw(z: Node3D, p: Vector3, r := 0.9) -> void:
	var k: RefCounted = z.get("kit")
	_vc(k, "pf.reed", p + Vector3(0, 0.004, 0), r, 0.012, 12, false)
	_vc(k, "pf.reed", p + Vector3(r * 0.6, 0.009, -r * 0.3), r * 0.55, 0.02, 10, false)


## a cacao drying trestle: four legs, a reed tray, a layer of beans raked into ridges (solid)
static func drying_trestle(z: Node3D, p: Vector3, yaw := 0.0, fill := "pf.cacao.dark") -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	for lx: float in [-0.72, 0.72]:
		for lz: float in [-0.42, 0.42]:
			_lb(sk, "pf.walnut", Vector3(lx - 0.04, 0.0, lz - 0.04), Vector3(lx + 0.04, 0.62, lz + 0.04))
	for lz2: float in [-0.42, 0.42]:
		_lb(sk, "pf.walnut", Vector3(-0.72, 0.22, lz2 - 0.025), Vector3(0.72, 0.27, lz2 + 0.025))
	_lb(sk, "pf.oak", Vector3(-0.80, 0.62, -0.50), Vector3(0.80, 0.66, 0.50))
	_lb(sk, "pf.reed", Vector3(-0.76, 0.66, -0.46), Vector3(0.76, 0.69, 0.46))
	for ri in 5:
		var rz := -0.36 + 0.18 * float(ri)
		_lb(sk, fill, Vector3(-0.70, 0.69, rz - 0.06), Vector3(0.70, 0.73 + 0.012 * float(ri % 2), rz + 0.06), false, 0.02)
	_lb(sk, "pf.oak", Vector3(0.80, 0.70, -0.04), Vector3(1.30, 0.73, 0.04))   # a wooden rake left across the tray
	_lb(sk, "pf.oak", Vector3(0.62, 0.697, -0.20), Vector3(0.70, 0.755, 0.20))
	sk.call("sol_box", -0.80, 0.0, -0.50, 0.80, 0.75, 0.50)
	sk.call("pop")


## a heap of beans tipped on a linen sheet (solid low mound)
static func bean_heap(z: Node3D, p: Vector3, w := 1.6, d := 1.2, yaw := 0.0, key := "pf.cacao.dark") -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	_lb(sk, "pf.linen", Vector3(-w * 0.5, 0.004, -d * 0.5), Vector3(w * 0.5, 0.014, d * 0.5))
	_lb(sk, key, Vector3(-w * 0.36, 0.014, -d * 0.34), Vector3(w * 0.36, 0.20, d * 0.34), true, 0.08)
	_lb(sk, key, Vector3(-w * 0.22, 0.20, -d * 0.20), Vector3(w * 0.20, 0.34, d * 0.22), false, 0.07)
	sk.call("pop")
	var bas := Basis(Vector3.UP, yaw)
	var bumps := [Vector3(-0.30, 0.30, 0.10), Vector3(0.22, 0.34, -0.08), Vector3(0.0, 0.40, 0.0), Vector3(0.40, 0.18, 0.26), Vector3(-0.48, 0.15, -0.24)]
	for i in bumps.size():
		var b: Vector3 = bumps[i]
		sk.call("ball", key if i % 2 == 0 else "pf.bark", p + bas * Vector3(b.x * w, b.y, b.z * d), 0.20 + 0.03 * float(i % 3), 10, 0.55)
	sk.call("tube", "pf.oak", PackedVector3Array([p + bas * Vector3(w * 0.42, 0.02, -d * 0.40), p + bas * Vector3(w * 0.10, 0.62, -d * 0.12)]), 0.025, 6, false)


## a cable reel on its end: two iron cheeks and a drum wound in cable (solid)
static func cable_reel(z: Node3D, p: Vector3, r := 0.5) -> void:
	var k: RefCounted = z.get("kit")
	_vc(k, "pf.walnut", p, r, 0.06, 16, true)
	_vc(k, "pf.bronze.d", p + Vector3(0, 0.06, 0), r * 0.82, 0.44, 16, true)
	_vc(k, "pf.lacquer.b", p + Vector3(0, 0.22, 0), r * 0.84, 0.05, 16, false)
	_vc(k, "pf.walnut", p + Vector3(0, 0.50, 0), r, 0.06, 16, false)
	_vc(k, "pf.iron", p + Vector3(0, 0.56, 0), 0.08, 0.06, 8, false)
	var sk := _sk(z)
	sk.call("tube", "pf.bronze.d", PackedVector3Array([p + Vector3(r * 0.84, 0.40, 0.0), p + Vector3(r + 0.30, 0.10, 0.25), p + Vector3(r + 0.90, 0.03, 0.40)]), 0.03, 6, false)


## a dark stain on the floor (oil, butter, soot); i keeps stacked stains at distinct heights
static func floor_stain(z: Node3D, p: Vector3, r: float, key := "pf.basalt.d", i := 0) -> void:
	var k: RefCounted = z.get("kit")
	_vc(k, key, p + Vector3(0, 0.003 + 0.0035 * float(i), 0), r, 0.004, 14, false)
	_vc(k, key, p + Vector3(r * 1.40, 0.0045 + 0.0035 * float(i), r * 0.56), r * 0.46, 0.004, 12, false)


## steam or smoke: soft translucent puffs rising from p (no collision, no shadow)
static func steam(z: Node3D, p: Vector3, n := 5, col := Color(0.92, 0.90, 0.86, 0.22)) -> void:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	m.cull_mode = BaseMaterial3D.CULL_BACK
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var lm: int = int(z.call("layers")) if z.has_method("layers") else 1
	for i in n:
		var t := float(i) / float(maxi(1, n - 1))
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		var r := 0.18 + 0.32 * t
		sm.radius = r; sm.height = r * 1.6; sm.radial_segments = 12; sm.rings = 6
		mi.mesh = sm
		mi.position = p + Vector3(0.10 * sin(float(i) * 1.9), 0.30 * float(i) + 0.15 * t * t, 0.10 * cos(float(i) * 2.3))
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = lm
		mi.name = "Steam"
		z.add_child(mi)


## a timber work bench with a vice, a hammer and a coil of wire (solid)
static func work_bench(z: Node3D, p: Vector3, l := 2.0, yaw := 0.0) -> void:
	var sk := _sk(z)
	_push(sk, p, yaw)
	for lx: float in [-l * 0.5 + 0.08, l * 0.5 - 0.08]:
		for lz: float in [-0.30, 0.30]:
			_lb(sk, "pf.walnut", Vector3(lx - 0.05, 0, lz - 0.05), Vector3(lx + 0.05, 0.86, lz + 0.05))
	_lb(sk, "pf.oak", Vector3(-l * 0.5, 0.86, -0.38), Vector3(l * 0.5, 0.94, 0.38))
	_lb(sk, "pf.walnut", Vector3(-l * 0.5 + 0.1, 0.18, -0.30), Vector3(l * 0.5 - 0.1, 0.22, 0.30))
	_lb(sk, "pf.iron", Vector3(l * 0.5 - 0.40, 0.94, -0.12), Vector3(l * 0.5 - 0.16, 1.08, 0.12))
	_lb(sk, "pf.iron", Vector3(l * 0.5 - 0.44, 1.02, -0.04), Vector3(l * 0.5 - 0.12, 1.12, 0.04))
	_lb(sk, "pf.oak", Vector3(-0.30, 0.95, -0.03), Vector3(0.10, 0.98, 0.0))
	_lb(sk, "pf.iron", Vector3(0.08, 0.94, -0.06), Vector3(0.16, 1.00, 0.06))
	_lb(sk, "pf.engine", Vector3(-l * 0.5 + 0.2, 0.22, -0.26), Vector3(-l * 0.5 + 0.7, 0.52, 0.22), false, 0.02)
	sk.call("sol_box", -l * 0.5, 0.0, -0.38, l * 0.5, 0.94, 0.38)
	sk.call("pop")
	var k: RefCounted = z.get("kit")
	_vc(k, "pf.copper", p + Basis(Vector3.UP, yaw) * Vector3(-0.6, 0.94, 0.12), 0.12, 0.06, 12, false)


## ======================= zone dressings =======================

static func dress_cacao(z: Node3D) -> void:
	var y := 5.20
	# north roast hall: green-bean sacks, drying racks, husk underfoot, firewood, baskets, scale
	sack_pile(z, Vector3(39.6, y, -17.8), 0.0, 3)
	sack_pile(z, Vector3(37.6, y, -18.2), 0.12, 2)
	sack_pile(z, Vector3(35.0, y, -8.4), PI * 0.5, 3)
	tray_rack(z, Vector3(40.6, y, -3.4), 3.0, 0.0)
	husk_spill(z, Vector3(41.5, y, -12.6), 0.9)
	husk_spill(z, Vector3(41.3, y, -5.9), 0.7)
	husk_spill(z, Vector3(37.8, y, -9.5), 0.6)
	log_pile(z, Vector3(46.4, y, -17.2), 2.2, PI * 0.5)
	for bp: Vector3 in [Vector3(40.2, y, -14.6), Vector3(39.5, y, -15.3), Vector3(40.6, y, -15.6)]:
		basket(z, bp)
	shovel(z, Vector3(46.9, y, -15.2), 0.20)
	shovel(z, Vector3(47.2, y, -15.6), 0.26)
	scale_stand(z, Vector3(36.4, y, -6.8))
	bucket(z, Vector3(36.0, y, -15.8), "pf.copper", "pf.cacao.dark")
	# south press hall: cake pallets, sacks, a porter's cart, tray shelves, butter-spill, buckets
	cake_pallet(z, Vector3(39.4, y, 12.4))
	cake_pallet(z, Vector3(41.0, y, 14.4), 0.2)
	sack_pile(z, Vector3(35.4, y, 9.2), 0.0, 3)
	hand_cart(z, Vector3(36.2, y, 2.2), -0.4)
	tray_rack(z, Vector3(33.4, y, -1.2), 3.0, 0.0)
	husk_spill(z, Vector3(41.2, y, 4.6), 0.6)
	husk_spill(z, Vector3(41.0, y, 11.0), 0.55)
	bucket(z, Vector3(46.9, y, 1.2), "pf.copper", "pf.cacao.but")
	bucket(z, Vector3(47.3, y, 1.6), "pf.copper", "pf.cacao.but")
	crate(z, Vector3(46.8, y, 14.4), 0.62, 0.3)
	crate(z, Vector3(46.9, y + 0.62, 14.4), 0.50, 0.7)
	# (2026-12-31) the roast floor worked edge to edge: drying trestles, a tipped heap, fuel and sacks behind the drums
	drying_trestle(z, Vector3(34.4, y, -6.0), 0.0, "pf.cacao.dark")
	drying_trestle(z, Vector3(34.4, y, -4.0), 0.0, "pf.cacao.but")
	bean_heap(z, Vector3(43.4, y, -17.8), 1.4, 1.0, 0.1)
	sack_pile(z, Vector3(45.8, y, -10.7), PI * 0.5, 2)
	log_pile(z, Vector3(47.8, y, -10.7), 2.4, 0.0)
	sack_pile(z, Vector3(47.4, y, -3.6), PI * 0.5, 3)
	tray_rack(z, Vector3(47.6, y, -6.8), 2.4, PI * 0.5)
	basket(z, Vector3(41.6, y, -4.6), "pf.cacao.but")
	basket(z, Vector3(42.2, y, -4.2))
	floor_stain(z, Vector3(41.8, y, -14.6), 0.5, "pf.poche", 0)
	floor_stain(z, Vector3(41.8, y, -7.6), 0.5, "pf.poche", 0)
	steam(z, Vector3(43.16, 9.0, -14.2), 5, Color(0.80, 0.76, 0.70, 0.20))
	steam(z, Vector3(43.16, 9.0, -7.2), 5, Color(0.80, 0.76, 0.70, 0.20))
	# the press floor: beans drying for the next pressing, cake waiting for the moulds, butter dripped round the presses
	drying_trestle(z, Vector3(36.8, y, 13.8), 0.0, "pf.cacao.dark")
	drying_trestle(z, Vector3(42.6, y, 12.0), PI * 0.5, "pf.cacao.but")
	cake_pallet(z, Vector3(43.0, y, 5.8), PI * 0.5)
	bean_heap(z, Vector3(31.6, y, 9.6), 1.6, 1.2, -0.3)
	hand_cart(z, Vector3(30.4, y, 12.0), PI * 0.5)
	floor_stain(z, Vector3(41.2, y, 2.2), 0.45, "pf.cacao.but", 1)
	floor_stain(z, Vector3(41.2, y, 8.6), 0.45, "pf.cacao.but", 1)
	sack_pile(z, Vector3(44.6, y, 13.4), 0.0, 2)
	jars(z, Vector3(44.8, y, -0.6), 2)
	basket(z, Vector3(40.4, y, 6.6))
	bucket(z, Vector3(40.9, y, 7.1), "pf.copper", "pf.cacao.but")
	steam(z, Vector3(47.0, 7.1, -0.55), 4, Color(0.95, 0.88, 0.74, 0.18))


static func dress_dynamo(z: Node3D) -> void:
	var y := 5.20
	drum(z, Vector3(-31.4, y, -4.6))
	drum(z, Vector3(-30.7, y, -4.6), false)
	drum(z, Vector3(-31.4, y, -3.9), false)
	drum(z, Vector3(-30.7, y, -3.9), false)
	drum_on_side(z, Vector3(-32.4, y, -6.4), 0.3)
	cable_run(z, Vector3(-35.4, y, 1.7), Vector3(-35.4, y, 2.4))
	cable_run(z, Vector3(-35.4, y, 2.4), Vector3(-29.6, y, 2.4))
	tool_board(z, Vector3(-28.42, y + 1.0, 6.0), 3.2, Vector3(-1, 0, 0))
	bucket(z, Vector3(-33.8, y, 11.2), "pf.lacquer", "pf.sand")
	bucket(z, Vector3(-33.3, y, 11.4), "pf.lacquer", "pf.sand")
	crate(z, Vector3(-30.0, y, 11.6), 0.66, 0.2)
	crate(z, Vector3(-30.8, y, 11.8), 0.56, -0.3, "pf.pine")
	sack_pile(z, Vector3(-29.6, y, 9.4), PI * 0.5, 2)
	# (2026-12-31) the engine floor worked edge to edge: the fuel drums racked by the west wall, cable reels, spares, oil underfoot
	for dx: float in [-47.4, -46.76, -46.12]:
		for dz: float in [3.6, 4.24]:
			drum(z, Vector3(dx, y, dz), false)
	floor_stain(z, Vector3(-46.6, y, 5.0), 0.7, "pf.basalt.d", 0)
	drum_on_side(z, Vector3(-44.6, y, 6.0), 0.3)
	cable_reel(z, Vector3(-43.2, y, 6.6), 0.55)
	cable_reel(z, Vector3(-41.6, y, 6.4), 0.45)
	crate(z, Vector3(-31.6, y, 6.4), 0.7, 0.15)
	crate(z, Vector3(-31.6, y + 0.7, 6.4), 0.55, 0.5, "pf.pine")
	crate(z, Vector3(-32.5, y, 7.0), 0.6, -0.2)
	cable_run(z, Vector3(-35.0, y, -2.2), Vector3(-29.2, y, -2.2))
	floor_stain(z, Vector3(-37.0, y, 7.0), 0.7, "pf.basalt.d", 1)
	floor_stain(z, Vector3(-33.0, y, 5.0), 0.5, "pf.basalt.d", 2)
	floor_stain(z, Vector3(-36.6, y, -3.0), 0.6, "pf.basalt.d", 1)
	work_bench(z, Vector3(-45.0, y, -12.6), 2.2, 0.0)
	bucket(z, Vector3(-33.6, y, 4.6), "pf.lacquer", "pf.sand")
	bucket(z, Vector3(-38.0, y, -3.0), "pf.iron", "pf.basalt.d")


static func dress_quays(z: Node3D) -> void:
	var y := 0.80
	for pp: Array in [[-11.1, 35.3, "pf.awning.crim"], [-8.0, 35.3, "pf.saffron.c"], [11.1, 35.3, "pf.awning.crim"], [8.0, 35.3, "pf.azure.c"]]:
		planter(z, Vector3(float(pp[0]), y, float(pp[1])), 1.6, 0.7, 0.0, String(pp[2]))
	for rx: float in [3.0, 8.8, -10.8, -17.2]:
		rope_coil(z, Vector3(rx, y, 46.6))
	net_pile(z, Vector3(10.6, y, 45.9), 0.2)
	net_pile(z, Vector3(-12.6, y, 45.9), -0.3)
	fish_basket(z, Vector3(12.4, y, 45.0))
	fish_basket(z, Vector3(13.1, y, 45.6))
	crate(z, Vector3(-15.6, y, 45.4), 0.62, 0.2)
	crate(z, Vector3(-15.6, y + 0.62, 45.4), 0.5, 0.6)
	shade_sail(z, Vector3(6.6, y, 42.2), 3.2, 2.6, "pf.awning.crim", 0.0, 2.6)
	jars(z, Vector3(6.6, y, 42.2), 3)
	shade_sail(z, Vector3(-6.6, y, 42.2), 3.0, 2.4, "pf.saffron.c", 0.0, 2.5)
	sack_pile(z, Vector3(-6.6, y, 42.2), 0.0, 2)
	# (2026-12-31) the working quay: fish sold under an indigo cloth, nets and floats drying, rope, crates, trees in tubs, wet grime
	shade_sail(z, Vector3(3.6, y, 43.6), 3.0, 2.4, "pf.azure.c", 0.0, 2.6)
	for fb: Vector3 in [Vector3(2.9, y, 44.1), Vector3(3.6, y, 44.3), Vector3(4.3, y, 44.0)]:
		fish_basket(z, fb)
	trough(z, Vector3(3.6, y, 43.1), 1.8)
	shade_sail(z, Vector3(-10.4, y, 38.0), 2.8, 2.0, "pf.awning.ind", 0.0, 2.6)
	net_pile(z, Vector3(-10.4, y, 38.0), 0.4)
	crate(z, Vector3(-9.6, y, 38.5), 0.6, 0.2)
	for tx: float in [-4.8, 4.8]:
		potted_tree(z, Vector3(tx, y, 36.0))
	potted_tree(z, Vector3(-11.6, y, 41.6))
	for rx2: float in [-2.6, 6.0, 12.6]:
		rope_coil(z, Vector3(rx2, y, 46.9), 0.34)
	net_pile(z, Vector3(-2.2, y, 45.6), -0.1)
	crate(z, Vector3(6.8, y, 45.4), 0.62, 0.1)
	crate(z, Vector3(7.5, y, 45.5), 0.55, -0.25, "pf.pine")
	crate(z, Vector3(6.8, y + 0.62, 45.4), 0.48, 0.5)
	drum_on_side(z, Vector3(9.0, y, 44.9), 1.2)
	for gp: Array in [[3.0, 44.2, 1.0, 5], [8.4, 46.2, 0.8, 1], [-1.6, 39.6, 0.9, 2], [-9.4, 44.8, 0.9, 0], [10.2, 38.6, 0.8, 1]]:
		floor_stain(z, Vector3(float(gp[0]), y, float(gp[1])), float(gp[2]), "pf.basalt.d", int(gp[3]))


static func dress_fair(z: Node3D) -> void:
	var y := 5.20
	for px: float in [-7.6, 7.6]:
		planter(z, Vector3(px, y, 11.45), 1.4, 0.7, 0.0, "pf.awning.crim" if px > 0.0 else "pf.saffron.c")
	jars(z, Vector3(8.0, y, 6.0), 3)
	sack_pile(z, Vector3(-8.4, y, 5.9), 0.0, 2)
	# (2026-12-31) the fair's edges lived in: a sherbet seller's blue cloth, trees in tubs, fodder for the show beasts, worn paving
	shade_sail(z, Vector3(10.6, y, 3.4), 3.0, 2.4, "pf.azure.c", PI * 0.5, 2.6)
	jars(z, Vector3(10.6, y, 3.4), 3)
	basket(z, Vector3(9.8, y, 2.2), "pf.saffron.c")
	basket(z, Vector3(11.4, y, 2.3), "pf.awning.crim")
	shade_sail(z, Vector3(-10.6, y, 3.4), 3.0, 2.4, "pf.awning.crim", PI * 0.5, 2.6)
	hay_bale(z, Vector3(-10.6, y, 3.0), 0.0)
	hay_bale(z, Vector3(-10.4, y, 4.0), 0.3)
	trough(z, Vector3(-11.6, y, 3.4), 1.6, PI * 0.5)
	for tp: Vector3 in [Vector3(12.2, y, 10.6), Vector3(-12.2, y, 10.6), Vector3(12.0, y, -12.6), Vector3(-12.0, y, -12.6)]:
		potted_tree(z, tp)
	for gp: Array in [[4.2, 5.0, 1.1, 0], [9.6, 9.6, 0.9, 1], [-3.4, 10.8, 1.0, 5], [-9.6, 8.8, 0.8, 1]]:
		floor_stain(z, Vector3(float(gp[0]), y, float(gp[1])), float(gp[2]), "pf.trav.d", int(gp[3]))
	crate(z, Vector3(16.2, y, 6.2), 0.62, 0.3)
	crate(z, Vector3(16.3, y + 0.62, 6.2), 0.5, 0.7)
	sack_pile(z, Vector3(-16.2, y, -0.6), PI * 0.5, 2)


## the fair warehouse floor (customs_horns): goods waiting to be shelved, clear of the walk to the rack slots
static func dress_warehouse(z: Node3D) -> void:
	var y := 2.40
	sack_pile(z, Vector3(-27.4, y, 24.7), PI * 0.5, 2)
	crate(z, Vector3(-27.9, y, 23.0), 0.6, 0.2)
	crate(z, Vector3(-27.9, y + 0.6, 23.0), 0.5, 0.6, "pf.pine")
	crate(z, Vector3(-23.7, y, 24.9), 0.56, -0.3)
	basket(z, Vector3(-23.0, y, 25.1), "pf.cacao.dark")


static func dress_caravan(z: Node3D) -> void:
	var y := 5.80
	shade_sail(z, Vector3(-4.6, y, -26.6), 3.0, 2.4, "pf.awning.crim", 0.0, 2.6)
	jars(z, Vector3(-4.6, y, -26.9), 2)
	trough(z, Vector3(-4.6, y, -25.9), 1.8)
	for tx: float in [-6.8, 6.8]:
		potted_tree(z, Vector3(tx, y, -42.8))
	hay_bale(z, Vector3(-15.5, y, -41.8), 0.1)
	hay_bale(z, Vector3(-14.4, y, -41.6), -0.2)
	hay_bale(z, Vector3(-15.0, y + 0.42, -41.7), 0.4)
	straw(z, Vector3(-13.2, y, -40.4), 1.0)
	straw(z, Vector3(-9.6, y, -36.8), 0.8)
	shade_sail(z, Vector3(19.2, y, -27.5), 3.2, 2.6, "pf.saffron.c", 0.0, 2.6)
	sack_pile(z, Vector3(19.2, y, -27.5), 0.0, 3)
	husk_spill(z, Vector3(23.0, y, -35.6), 0.7)
	planter(z, Vector3(34.6, y, -23.2), 1.6, 0.7, 0.0, "pf.awning.crim")
	# (2026-12-31) the gate court and wagon yard in use: a fodder shade, hay, crates, tubs of trees, rope, straw and trodden muck
	shade_sail(z, Vector3(-10.8, y, -26.8), 3.0, 2.4, "pf.awning.ind", 0.0, 2.6)
	hay_bale(z, Vector3(-11.3, y, -26.6), 0.1)
	hay_bale(z, Vector3(-10.2, y, -26.9), -0.2)
	hay_bale(z, Vector3(-10.8, y + 0.42, -26.7), 0.3)
	sack_pile(z, Vector3(-10.6, y, -27.7), 0.0, 2)
	crate(z, Vector3(3.2, y, -26.0), 0.66, 0.2)
	crate(z, Vector3(3.95, y, -26.2), 0.56, -0.3, "pf.pine")
	crate(z, Vector3(3.3, y + 0.66, -26.0), 0.5, 0.6)
	for tp: Vector3 in [Vector3(-13.6, y, -23.4), Vector3(13.6, y, -23.4), Vector3(17.2, y, -23.2)]:
		potted_tree(z, tp)
	for gp: Array in [[-3.4, -30.2, 0.8, 0], [3.4, -34.6, 0.9, 1], [-8.2, -38.6, 0.8, 5], [6.4, -28.6, 0.7, 0]]:
		floor_stain(z, Vector3(float(gp[0]), y, float(gp[1])), float(gp[2]), "pf.sand", int(gp[3]))
	# wagon yard
	hay_bale(z, Vector3(33.4, y, -40.6), 0.1)
	hay_bale(z, Vector3(34.4, y, -40.2), -0.2)
	hay_bale(z, Vector3(33.9, y + 0.42, -40.4), 0.4)
	shade_sail(z, Vector3(32.4, y, -35.4), 3.0, 2.6, "pf.awning.crim", 0.0, 2.6)
	trough(z, Vector3(32.4, y, -35.4), 1.8)
	straw(z, Vector3(31.0, y, -38.4), 1.0)
	straw(z, Vector3(21.6, y, -33.0), 0.8)
	rope_coil(z, Vector3(17.4, y, -34.4), 0.36)
	crate(z, Vector3(17.6, y, -40.6), 0.62, 0.2)
	crate(z, Vector3(18.3, y, -41.0), 0.55, -0.3, "pf.pine")
	for gp2: Array in [[21.0, -35.4, 0.6, 0], [27.0, -29.0, 0.8, 1]]:
		floor_stain(z, Vector3(float(gp2[0]), y, float(gp2[1])), float(gp2[2]), "pf.bark", int(gp2[3]))
