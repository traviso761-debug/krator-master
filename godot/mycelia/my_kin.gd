extends RefCounted
## Mycelia's kin species: the Throne's fungoid trees and floor fungi and the SW Highlands' fungoid life, rebuilt in Godot
## from their designs (godot/mycelia/PLAN.md, M2). Each one's height range, colours and form follow its record in the
## HTML kit it came from (`biomes/throne/src/50-biome-throne-species.js`, `biomes/swhighlands/src/50-biome-swhighlands-species.js`;
## the line is named at each), drawn on Mycelia's own builders (`my_mesh.gd`), textured from the library, matte, and
## with its glowing parts on surfaces of their own. Where a species glows here and did not in its kit, the note says so:
## Mycelia is the Rift remixed as a glowing forest.
##
## `MySpecies.make` calls `build(id, r, form, k)`: r the species' seeded stream, form its stage (0..4) or variant
## (0..2), k the stage's size (MySpecies.STAGE_K) for a tree.

const MyMesh := preload("res://mycelia/my_mesh.gd")

const IDS := ["chalice_parasol", "gill_parasol", "stilt_parasol", "bone_bell", "rope_puff_tree", "lamp_cap",
		"gill_coral_tree", "cage_lantern", "medusa_cap", "braid_cap", "glow_cluster", "gold_pins", "trumpet_cluster",
		"teal_cushion", "bead_cone", "pillar_cap", "tube_shrub", "cushion_sponge"]


static func has(id: String) -> bool:
	return IDS.has(id)


static func build(id: String, r: RefCounted, form: int, k: float) -> Dictionary:
	match id:
		"chalice_parasol": return _chalice_parasol(r, k)
		"gill_parasol": return _gill_parasol(r, k)
		"stilt_parasol": return _stilt_parasol(r, k)
		"bone_bell": return _bone_bell(r, k)
		"rope_puff_tree": return _rope_puff_tree(r, k)
		"lamp_cap": return _lamp_cap(r, form)
		"gill_coral_tree": return _gill_coral_tree(r, k)
		"cage_lantern": return _cage_lantern(r, k)
		"medusa_cap": return _medusa_cap(r, k)
		"braid_cap": return _braid_cap(r, k)
		"glow_cluster": return _glow_cluster(r, form)
		"gold_pins": return _gold_pins(r, form)
		"trumpet_cluster": return _trumpet_cluster(r, form)
		"teal_cushion": return _teal_cushion(r, form)
		"bead_cone": return _bead_cone(r, k)
		"pillar_cap": return _pillar_cap(r, k)
		"tube_shrub": return _tube_shrub(r, form)
		"cushion_sponge": return _cushion_sponge(r, form)
	return {}


# ------------------------------------------------------------------------------------------------------------------
# Helpers
# ------------------------------------------------------------------------------------------------------------------

static func L(hex: String) -> Color:
	return MyMesh.lin(hex)


static func j(r: RefCounted, a: float, b: float) -> float:
	return float(r.call("range_f", a, b))


static func up_pts(h: float, n: int, lean: Vector2, base := Vector3.ZERO) -> Array:
	var out: Array = []
	for i in (n + 1):
		var t := float(i) / float(n)
		out.append(base + Vector3(lean.x * t * t, h * t, lean.y * t * t))
	return out


static func taper(n: int, r0: float, r1: float, flare := 0.0) -> Array:
	var out: Array = []
	for i in (n + 1):
		var t := float(i) / float(n)
		out.append(lerpf(r0, r1, t) + flare * pow(1.0 - t, 6.0))
	return out


static func grad(n: int, c0: Color, c1: Color) -> Array:
	var out: Array = []
	for i in (n + 1):
		out.append(c0.lerp(c1, float(i) / float(n)))
	return out


## A profile of Vector2(r, y) scaled by (sr, sy).
static func prof(pts: Array, sr: float, sy: float) -> Array:
	var out: Array = []
	for p: Array in pts:
		out.append(Vector2(float(p[0]) * sr, float(p[1]) * sy))
	return out


static func rep(n: int, c: Color) -> Array:
	var out: Array = []
	for i in n:
		out.append(c)
	return out


static func lean2(r: RefCounted, h: float, f: float) -> Vector2:
	return Vector2(j(r, -1.0, 1.0), j(r, -1.0, 1.0)) * h * f


# ------------------------------------------------------------------------------------------------------------------
# The Throne's fungoid trees (biomes/throne/src/50-biome-throne-species.js, the species table)
# ------------------------------------------------------------------------------------------------------------------

## Chalice parasol (/*27*/ chalice: 18-42 m, a pale stalk, an orange chalice cap over glowing gills). Here 4 to 36 m.
static func _chalice_parasol(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(4.0, 36.0, k) * j(r, 0.9, 1.06)
	var R := lerpf(1.0, 8.0, k) * j(r, 0.9, 1.08)
	var r0 := lerpf(0.08, 0.55, k)
	var stalk := MyMesh.buf()
	var top := MyMesh.buf()
	var gill := MyMesh.buf()
	var pts := up_pts(h, 14, lean2(r, h, 0.03))
	MyMesh.tube(stalk, pts, taper(14, r0, r0 * 0.5, r0 * 1.4), grad(14, L("#8a8680"), L("#b4b0a8")), 16, 3.0, 0.2,
			6, 0.05, false)
	var at: Vector3 = pts[14]
	var cap_prof := prof([[0.0, 0.0], [0.2, 0.03], [0.5, 0.09], [0.8, 0.2], [0.95, 0.32], [1.0, 0.38]], R, R)
	MyMesh.lathe(top, cap_prof, grad(5, L("#a8521c"), L("#e2903e")), 40, at, Vector3.UP, true, true, 1, 0.5, 9, 0.03)
	MyMesh.lathe(top, prof([[0.97, 0.3], [1.0, 0.38]], R, R), [L("#d07a32"), L("#e2903e")], 40, at, Vector3.UP,
			false, false, 6.0, 1.0, 9, 0.03)
	MyMesh.lathe(gill, prof([[0.06, -0.05], [0.4, -0.02], [0.75, 0.1], [0.97, 0.3]], R, R),
			grad(3, L("#ffd8a0"), L("#ffb050")), 40, at, Vector3.UP, false, true, 1, 0.5, 9, 0.03)
	var g := L("#ffa040")
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk")], [top, MyMesh.body("organic.cap.orange")],
			[gill, MyMesh.glow("organic.fungus.gill", g, 2.6)]]), "radius": R,
			"glows": [{"at": at + Vector3(0, -0.4, 0), "colour": g, "energy": 0.8 + 1.8 * k}]}


## Gill-parasol (/*3*/ gillparasol: 10-22 m, a pale blue-grey trunk, an orange cracked cap on radial gills).
static func _gill_parasol(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(2.5, 20.0, k) * j(r, 0.9, 1.08)
	var R := lerpf(1.0, 6.5, k)
	var r0 := lerpf(0.08, 0.5, k)
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	var pts := up_pts(h, 10, lean2(r, h, 0.05))
	MyMesh.tube(stalk, pts, taper(10, r0, r0 * 0.62, r0 * 1.1), grad(10, L("#b4c2ca"), L("#d4dce2")), 16, 3.0, 0.25,
			5, 0.04, false)
	var at: Vector3 = pts[10]
	MyMesh.parasol(cap, gill, at, Vector3.UP, R, R * 0.18, R * 0.06, L("#c85a20"), L("#f09040"), L("#eadcc8"),
			L("#b49a7a"), 32, 6, 9, 0.05)
	MyMesh.stem_into_cap(stalk, at, Vector3.UP, r0 * 0.62, R * 0.18, L("#d4dce2"))
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk")], [cap, MyMesh.body("organic.cap.orange")],
			[gill, MyMesh.body("organic.fungus.gill")]]), "radius": R}


## Stilt parasol (/*4*/ stilt: 12-26 m on a stalk of 0.12-0.24 m, an orange cap): stilt roots brace the thin stalk.
static func _stilt_parasol(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(3.0, 24.0, k) * j(r, 0.9, 1.08)
	var R := lerpf(0.8, 4.6, k)
	var r0 := lerpf(0.04, 0.2, k)
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	var pts := up_pts(h, 12, lean2(r, h, 0.04))
	MyMesh.tube(stalk, pts, taper(12, r0, r0 * 0.7), grad(12, L("#8e9c94"), L("#a8b4aa")), 10, 2.0, 0.3, 0, 0.0, false)
	var hs := lerpf(0.5, 3.5, k)
	var reach := lerpf(0.5, 3.0, k)
	var n := 3 + int(round(k * 3.0))
	for i in n:
		var a := TAU * float(i) / float(n) + j(r, -0.25, 0.25)
		var d := Vector3(cos(a), 0, sin(a))
		MyMesh.tube(stalk, [Vector3(0, hs, 0), d * reach * 0.55 + Vector3(0, hs * 0.45, 0), d * reach + Vector3(0, -0.1, 0)],
				[r0 * 0.6, r0 * 0.5, r0 * 0.4], [L("#8e9c94"), L("#86948c"), L("#7a8880")], 8, 1.0, 0.5)
	var at: Vector3 = pts[12]
	MyMesh.parasol(cap, gill, at, Vector3.UP, R, R * 0.2, R * 0.08, L("#b85a24"), L("#d88a3a"), L("#e6d2b8"),
			L("#a48a6c"), 28, 6, 8, 0.05)
	MyMesh.stem_into_cap(stalk, at, Vector3.UP, r0 * 0.7, R * 0.2, L("#a8b4aa"))
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("bark.pillar")], [cap, MyMesh.body("organic.cap.orange")],
			[gill, MyMesh.body("organic.fungus.gill")]]), "radius": R}


## Bone bell (/*8*/ bonebell: 9-24 m on a thick trunk, a white bell of fungal flesh, ochre streaks).
static func _bone_bell(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(2.0, 22.0, k) * j(r, 0.92, 1.06)
	var R := lerpf(1.0, 7.0, k)
	var r0 := lerpf(0.15, 1.0, k)
	var trunk := MyMesh.buf()
	var bell := MyMesh.buf()
	var ht := h - 0.6 * R
	var pts := up_pts(ht, 8, lean2(r, ht, 0.02))
	MyMesh.tube(trunk, pts, taper(8, r0, r0 * 0.8, r0 * 0.8), grad(8, L("#c8a878"), L("#ddd6c6")), 14, 2.0, 0.3, 7,
			0.06, false)
	var apex: Vector3 = (pts[8] as Vector3) + Vector3(0, 0.6 * R, 0)
	var bp := [[1.06, -1.0], [1.0, -0.94], [0.93, -0.75], [0.82, -0.45], [0.66, -0.18], [0.45, -0.04], [0.2, 0.0],
			[0.0, 0.0]]
	var cols := [L("#b89868"), L("#d8cdb6"), L("#e8e2d4"), L("#f0ece2"), L("#f0ece2"), L("#e8e2d4"), L("#ddd6c6"),
			L("#ddd6c6")]
	MyMesh.lathe(bell, prof(bp, R, R * 1.05), cols, 36, apex, Vector3.UP, false, false, 3.0, 0.4, 7, 0.025, 14, 0.008)
	MyMesh.lathe(bell, prof(bp.slice(0, 7), R * 0.94, R * 1.0), rep(7, L("#c8b89a")), 36, apex + Vector3(0, -0.06 * R, 0),
			Vector3.UP, true, false, 3.0, 0.4, 7, 0.025)
	return {"mesh": MyMesh.build([[trunk, MyMesh.body("organic.flesh.cells")], [bell, MyMesh.body("organic.flesh.cells")]]),
			"radius": R * 1.06}


## Puffball rope-tree (/*9*/ ropepuff: 6-14 m, a trunk of grey rope strands with orange ones, grey puffball crowns).
static func _rope_puff_tree(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(1.6, 12.0, k) * j(r, 0.9, 1.08)
	var rb := lerpf(0.12, 0.6, k)
	var rope := MyMesh.buf()
	var puff := MyMesh.buf()
	var ns := 4
	for s in ns:
		var a0 := TAU * float(s) / float(ns)
		var pts: Array = []
		var rads: Array = []
		var n := 16
		for i in (n + 1):
			var t := float(i) / float(n)
			var a := a0 + t * TAU * 0.75
			var spread := rb * (1.0 + 1.6 * pow(1.0 - t, 4.0))
			pts.append(Vector3(cos(a) * spread, h * t - (0.12 if i == 0 else 0.0), sin(a) * spread))
			rads.append(rb * 0.42 * lerpf(1.0, 0.7, t))
		var c := L("#d0702a") if s % 2 == 1 else L("#6a7a80")
		MyMesh.tube(rope, pts, rads, rep(n + 1, c), 8, 1.0, 1.4, 0, 0.0, false)
	var Rc := lerpf(0.8, 4.2, k)
	var top := Vector3(0, h, 0)
	var nb := 5 + int(round(k * 4.0))
	for i in nb:
		var a := TAU * float(i) / float(nb) + j(r, -0.3, 0.3)
		var e := j(r, 0.15, 0.9)
		var dir := Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
		var rr := Rc * j(r, 0.3, 0.5)
		MyMesh.ellipsoid(puff, top + dir * Rc * 0.55, Vector3(rr, rr * 0.86, rr), L("#a4a8ac"), L("#7e868e"), 16, 10, 0,
				0.0, 1.5)
	MyMesh.ellipsoid(puff, top + Vector3(0, Rc * 0.25, 0), Vector3(Rc * 0.5, Rc * 0.45, Rc * 0.5), L("#a8acb0"),
			L("#848c94"), 16, 10, 0, 0.0, 1.5)
	return {"mesh": MyMesh.build([[rope, MyMesh.body("fibre.rope.twist")], [puff, MyMesh.body("organic.cap.porous")]]),
			"radius": Rc}


## Lamp cap (/*10*/ lampcap: 1.6-4.5 m, a thin green stem, a dish glowing blue, violet or cyan). 1 to 3 stems.
static func _lamp_cap(r: RefCounted, v: int) -> Dictionary:
	var stem := MyMesh.buf()
	var dish := MyMesh.buf()
	var under := MyMesh.buf()
	var g: Color = [L("#40d0ff"), L("#9a60ff"), L("#40ffd0")][v]
	var glows: Array = []
	for i in 1 + v:
		var a := j(r, 0.0, TAU)
		var base := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 0 else j(r, 0.3, 0.7))
		var h := j(r, 1.6, 4.5) * (1.0 if i == 0 else 0.7)
		var bend := Vector2(cos(a), sin(a)) * h * 0.12
		var pts := up_pts(h, 8, bend, base)
		MyMesh.tube(stem, pts, taper(8, 0.045, 0.028, 0.03), grad(8, L("#2e9450"), L("#48b870")), 8, 1.0, 0.6, 0, 0.0,
				false)
		var c := j(r, 0.3, 0.7)
		var at: Vector3 = pts[8]
		MyMesh.lathe(dish, prof([[0.0, 0.0], [0.4, 0.05], [0.8, 0.16], [1.0, 0.26]], c, c), grad(3, g.lightened(0.3), g),
				20, at, Vector3.UP, true, true, 1, 0.5, 6, 0.05)
		MyMesh.lathe(under, prof([[0.05, -0.03], [0.6, 0.06], [0.98, 0.24]], c, c), rep(3, L("#2a3a40")), 20, at,
				Vector3.UP, false, true, 1, 0.5, 6, 0.05)
		glows.append({"at": at + Vector3(0, 0.3, 0), "colour": g, "energy": 0.5})
	return {"mesh": MyMesh.build([[stem, MyMesh.body("organic.fungus.stalk")],
			[dish, MyMesh.glow("organic.fungus.gill", g, 2.8)], [under, MyMesh.body("organic.fungus.leather")]]),
			"radius": 0.9, "glows": glows}


## Gill-coral tree (/*24*/ gillcoral: 7-18 m, a few twisted stems streaked teal and dark red, each crowned with a broad
## salmon cap ridged like a plate coral on top, its rim curling under).
static func _gill_coral_tree(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(2.0, 15.0, k) * j(r, 0.9, 1.08)
	var stems := MyMesh.buf()
	var caps := MyMesh.buf()
	var under := MyMesh.buf()
	var n := 2 + int(round(k * 2.5))
	var Rmax := 0.0
	for s in n:
		var a := TAU * float(s) / float(n) + j(r, -0.4, 0.4)
		var hs := h * (1.0 if s == 0 else j(r, 0.6, 0.9))
		var out := Vector2(cos(a), sin(a)) * hs * j(r, 0.12, 0.25)
		var pts: Array = []
		var cols: Array = []
		var m := 12
		for i in (m + 1):
			var t := float(i) / float(m)
			var tw := sin(t * 7.0 + a * 3.0) * 0.06 * hs * t
			pts.append(Vector3(out.x * t * t + tw, hs * t, out.y * t * t - tw))
			cols.append(L("#3a8a9a") if (i / 2) % 2 == 0 else L("#6a3428"))
		var rs := lerpf(0.05, 0.3, k)
		MyMesh.tube(stems, pts, taper(m, rs, rs * 0.65, rs * 0.6), cols, 10, 1.0, 0.8, 0, 0.0, false)
		var Rc := lerpf(0.6, 3.5, k) * j(r, 0.7, 1.0) * (1.0 if s == 0 else 0.75)
		Rmax = maxf(Rmax, Rc + out.length())
		var at: Vector3 = pts[m]
		var cp := [[0.88, -0.12], [1.0, 0.0], [0.98, 0.08], [0.88, 0.2], [0.7, 0.3], [0.45, 0.36], [0.2, 0.38], [0.0, 0.38]]
		MyMesh.lathe(caps, prof(cp, Rc, Rc), grad(7, L("#e06048"), L("#f09a70")), 40, at + Vector3(0, -0.2 * Rc, 0),
				Vector3.UP, false, true, 1, 0.5, 9, 0.05)
		MyMesh.lathe(under, prof([[0.05, 0.1], [0.6, 0.05], [0.88, -0.12]], Rc, Rc), rep(3, L("#c86048")), 40,
				at + Vector3(0, -0.2 * Rc, 0), Vector3.UP, false, true, 1, 0.5, 9, 0.05)
	return {"mesh": MyMesh.build([[stems, MyMesh.body("bark.flesh.red")], [caps, MyMesh.body("organic.cap.gillcoral")],
			[under, MyMesh.body("organic.fungus.gill")]]), "radius": Rmax}


## Cage lantern (/*28*/ cagebulb: 6-16 m, dark red roots caging a red bulb with an orange core).
static func _cage_lantern(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(1.5, 13.0, k) * j(r, 0.9, 1.08)
	var Rb := lerpf(0.3, 2.2, k)
	var roots := MyMesh.buf()
	var bulb := MyMesh.buf()
	var yc := h - Rb * 1.6
	MyMesh.ellipsoid(bulb, Vector3(0, yc, 0), Vector3(Rb, Rb * 1.35, Rb), L("#d85a2a"), L("#a02818"), 20, 12, 8, 0.05)
	var n := 6 + int(round(k * 3.0))
	var rr := lerpf(0.04, 0.22, k)
	for i in n:
		var a := TAU * float(i) / float(n) + j(r, -0.15, 0.15)
		var d := Vector3(cos(a), 0, sin(a))
		var pts: Array = []
		var m := 14
		for q in (m + 1):
			var t := float(q) / float(m)
			# from the ground ring up round the bulb's waist and over its crown to the top
			var y := lerpf(-0.12, h, t)
			var rad: float
			if y < yc:
				rad = lerpf(Rb * 1.5, Rb * 1.15, smoothstep(0.0, maxf(0.01, yc), y))
			else:
				var u := clampf((y - yc) / maxf(0.01, h - yc), 0.0, 1.0)
				rad = Rb * 1.15 * sqrt(maxf(0.0, 1.0 - u * u)) + 0.02
			pts.append(d * rad + Vector3(0, y, 0))
		MyMesh.tube(roots, pts, taper(m, rr * 1.4, rr * 0.6), grad(m, L("#4a221a"), L("#6a3226")), 8, 1.0, 0.6, 0, 0.0,
				false)
	var g := L("#ff7a20")
	return {"mesh": MyMesh.build([[roots, MyMesh.body("bark.flesh.red")],
			[bulb, MyMesh.glow("organic.flesh.cells", g, 1.8)]]), "radius": Rb * 1.5,
			"glows": [{"at": Vector3(0, yc, 0), "colour": g, "energy": 0.6 + 1.2 * k}]}


## Medusa cap (/*29*/ medusa: 4-10 m, a dark red dome over a glowing underside, red tendrils hanging from its rim).
static func _medusa_cap(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(1.2, 9.0, k) * j(r, 0.9, 1.08)
	var Rd := lerpf(0.4, 3.0, k)
	var flesh := MyMesh.buf()
	var dome := MyMesh.buf()
	var under := MyMesh.buf()
	var pts: Array = []
	for i in 11:
		var t := float(i) / 10.0
		pts.append(Vector3(sin(t * 3.0) * 0.08 * h, h * t, cos(t * 2.3) * 0.05 * h - 0.05 * h))
	MyMesh.tube(flesh, pts, taper(10, lerpf(0.03, 0.15, k), lerpf(0.02, 0.1, k), 0.05), rep(11, L("#8a1a1a")), 8, 1.0,
			0.8, 0, 0.0, false)
	var at: Vector3 = pts[10]
	MyMesh.lathe(dome, prof([[1.0, 0.0], [0.95, 0.3], [0.8, 0.6], [0.5, 0.85], [0.0, 0.95]], Rd, Rd),
			grad(4, L("#3a0e14"), L("#5a1a20")), 32, at, Vector3.UP, false, true, 1, 0.5, 8, 0.05)
	MyMesh.lathe(under, prof([[0.0, 0.12], [0.6, 0.08], [0.98, 0.0]], Rd, Rd), grad(2, L("#ffb090"), L("#ff6a3a")), 32,
			at, Vector3.UP, false, true, 1, 0.5, 8, 0.05)
	var nt := 10 + int(round(k * 14.0))
	for i in nt:
		var a := TAU * float(i) / float(nt) + j(r, -0.1, 0.1)
		var rim := at + Vector3(cos(a), 0, sin(a)) * Rd * 0.92
		var len_t := minf(j(r, 0.4, 1.0) * h * 0.55, rim.y - 0.4)
		var tp: Array = []
		for q in 7:
			var t := float(q) / 6.0
			tp.append(rim + Vector3(sin(t * 4.0 + a) * 0.06 * len_t, -len_t * t, cos(t * 3.0 + a) * 0.06 * len_t))
		MyMesh.tube(flesh, tp, taper(6, Rd * 0.035, Rd * 0.01), grad(6, L("#a02020"), L("#7a1414")), 6, 1.0, 1.0, 0, 0.0,
				true)
	var g := L("#ff6a3a")
	return {"mesh": MyMesh.build([[flesh, MyMesh.body("bark.flesh.red")], [dome, MyMesh.body("organic.cap.medusa")],
			[under, MyMesh.glow("organic.fungus.gill", g, 2.4)]]), "radius": Rd,
			"glows": [{"at": at + Vector3(0, -0.4, 0), "colour": g, "energy": 0.4 + 0.8 * k}]}


## Braid cap (/*31*/ braidcap: 8-18 m, a lilac stem of braided strands, a violet cap).
static func _braid_cap(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(2.0, 16.0, k) * j(r, 0.9, 1.08)
	var R := lerpf(0.7, 3.8, k)
	var rb := lerpf(0.05, 0.25, k)
	var stem := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	var lean := lean2(r, h, 0.04)
	for s in 3:
		var a0 := TAU * float(s) / 3.0
		var pts: Array = []
		for i in 25:
			var t := float(i) / 24.0
			var a := a0 + t * TAU * 3.0
			var amp := rb * 1.1 * (1.0 + 0.8 * pow(1.0 - t, 5.0))
			pts.append(Vector3(lean.x * t * t + cos(a) * amp, h * t - (0.1 if i == 0 else 0.0), lean.y * t * t + sin(a) * amp))
		MyMesh.tube(stem, pts, taper(24, rb * 0.75, rb * 0.6), grad(24, L("#a890bc"), L("#c4acd4")), 8, 1.0, 1.0, 0, 0.0,
				false)
	var at := Vector3(lean.x, h, lean.y)
	MyMesh.parasol(cap, gill, at, Vector3.UP, R, R * 0.45, R * 0.12, L("#6a2e90"), L("#9a50c0"), L("#5a3a5a"),
			L("#3a2a3a"), 28, 6, 8, 0.05)
	MyMesh.stem_into_cap(stem, at, Vector3.UP, rb * 0.9, R * 0.45, L("#c4acd4"))
	return {"mesh": MyMesh.build([[stem, MyMesh.body("organic.fungus.stalk")], [cap, MyMesh.body("organic.cap.violet")],
			[gill, MyMesh.body("organic.fungus.gill")]]), "radius": R}


# ------------------------------------------------------------------------------------------------------------------
# The Throne's floor fungi (the PK records: glowshroom, pinshroom, trumpetfungi, cushion)
# ------------------------------------------------------------------------------------------------------------------

## Glow mushrooms (glowshroom: blue clusters in the dark places).
static func _glow_cluster(r: RefCounted, v: int) -> Dictionary:
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	for i in 6 + v * 4:
		var a := j(r, 0.0, TAU)
		var d := j(r, 0.0, 0.45)
		var base := Vector3(cos(a) * d, 0, sin(a) * d)
		var h := j(r, 0.08, 0.3)
		var cr := h * j(r, 0.35, 0.55)
		var pts := up_pts(h - cr * 0.2, 4, Vector2(cos(a), sin(a)) * h * 0.15, base)
		MyMesh.tube(stalk, pts, taper(4, cr * 0.2, cr * 0.14), rep(5, L("#d8e6ee")), 7, 1.0, 2.0, 0, 0.0, false)
		MyMesh.parasol(cap, gill, pts[4] as Vector3, Vector3.UP, cr, cr * 0.5, cr * 0.1, L("#bfe8ff"), L("#4fb8ff"),
				L("#2a4a5a"), L("#1a3040"), 16, 4, 6, 0.04)
		MyMesh.stem_into_cap(stalk, pts[4] as Vector3, Vector3.UP, cr * 0.14, cr * 0.5, L("#d8e6ee"))
	var g := L("#4fb8ff")
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk")],
			[cap, MyMesh.glow("ground.mushroom.glow", g, 2.4)], [gill, MyMesh.body("organic.fungus.gill")]]),
			"radius": 0.55, "glows": [{"at": Vector3(0, 0.3, 0), "colour": g, "energy": 0.3}]}


## Gold pins (pinshroom: clusters of tiny glowing gold mushrooms).
static func _gold_pins(r: RefCounted, v: int) -> Dictionary:
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	for i in 15 + v * 10:
		var a := j(r, 0.0, TAU)
		var d := j(r, 0.0, 0.3) * sqrt(j(r, 0.0, 1.0))
		var base := Vector3(cos(a) * d, 0, sin(a) * d)
		var h := j(r, 0.03, 0.09)
		MyMesh.tube(stalk, [base + Vector3(0, -0.01, 0), base + Vector3(0, h, 0)], [0.004, 0.003],
				[L("#e8dcc0"), L("#f0e6cc")], 5, 1.0, 4.0, 0, 0.0, false)
		var cr := h * j(r, 0.25, 0.4)
		MyMesh.ellipsoid(cap, base + Vector3(0, h, 0), Vector3(cr, cr * 0.7, cr), L("#ffe080"), L("#e4b434"), 8, 5)
	var g := L("#f0c040")
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk")],
			[cap, MyMesh.glow("organic.cap.porous", g, 2.6)]]), "radius": 0.35}


## Trumpet fungi (trumpetfungi: clusters of trumpet-capped stalks from one knotted base).
static func _trumpet_cluster(r: RefCounted, v: int) -> Dictionary:
	var body := MyMesh.buf()
	var horns := MyMesh.buf()
	for q in 3:
		var a := TAU * float(q) / 3.0
		MyMesh.ellipsoid(body, Vector3(cos(a), 0, sin(a)) * 0.08 + Vector3(0, 0.04, 0), Vector3(0.12, 0.09, 0.12),
				L("#746450"), L("#5e5040"), 10, 6)
	for i in 5 + v * 3:
		var a := j(r, 0.0, TAU)
		var h := j(r, 0.4, 1.4)
		var out := Vector2(cos(a), sin(a)) * h * j(r, 0.15, 0.35)
		var pts := up_pts(h, 6, out, Vector3(cos(a), 0, sin(a)) * 0.06)
		MyMesh.tube(body, pts, taper(6, 0.04, 0.025), grad(6, L("#6a5a48"), L("#98a85e")), 7, 1.0, 1.0, 0, 0.0, false)
		var c := j(r, 0.1, 0.22)
		var dir := ((pts[6] as Vector3) - (pts[5] as Vector3)).normalized()
		MyMesh.lathe(horns, prof([[0.12, 0.0], [0.3, 0.35], [0.62, 0.78], [1.0, 1.0]], c, c),
				grad(3, L("#98a85e"), L("#c0b870")), 16, pts[6] as Vector3, dir, true, false, 2.0, 1.5, 5, 0.06)
	return {"mesh": MyMesh.build([[body, MyMesh.body("organic.fungus.stalk")],
			[horns, MyMesh.body("organic.chalicecap", 0.84, Vector2.ONE, true)]]), "radius": 0.6}


## Teal cushions (cushion: dense blue-green cushions round the gill-coral trees' feet).
static func _teal_cushion(r: RefCounted, v: int) -> Dictionary:
	var c := MyMesh.buf()
	for i in 3 + v * 2:
		var a := j(r, 0.0, TAU)
		var d := j(r, 0.0, 0.5) * (0.0 if i == 0 else 1.0)
		var rr := j(r, 0.2, 0.45) * (1.3 if i == 0 else 1.0)
		MyMesh.ellipsoid(c, Vector3(cos(a) * d, rr * 0.15, sin(a) * d), Vector3(rr, rr * 0.5, rr), L("#4a8a8a"),
				L("#22585e"), 14, 8, 0, 0.0, rr * 2.0)
	return {"mesh": MyMesh.build([[c, MyMesh.body("organic.cushion.fur", 0.9)]]), "radius": 0.8}


# ------------------------------------------------------------------------------------------------------------------
# The SW Highlands' fungoid life (biomes/swhighlands/src/50-biome-swhighlands-species.js, the header and the kit items)
# ------------------------------------------------------------------------------------------------------------------

## Bead cone (8-15 m: a spongy cone-topped tree-mushroom hung with strings of gold eggs, an insect's nursery).
static func _bead_cone(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(2.0, 14.0, k) * j(r, 0.9, 1.08)
	var R := lerpf(0.7, 4.0, k)
	var r0 := lerpf(0.08, 0.5, k)
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	var eggs := MyMesh.buf()
	var pts := up_pts(h, 10, lean2(r, h, 0.03))
	MyMesh.tube(stalk, pts, taper(10, r0, r0 * 0.6, r0 * 0.8), grad(10, L("#ccbf9e"), L("#e0d6bc")), 14, 2.0, 0.3, 6,
			0.08, false)
	var at: Vector3 = pts[10]
	MyMesh.lathe(cap, prof([[1.0, 0.0], [0.92, 0.25], [0.75, 0.6], [0.5, 0.95], [0.25, 1.25], [0.0, 1.45]], R, R * 0.9),
			grad(5, L("#b49a72"), L("#d2bf98")), 36, at, Vector3.UP, false, true, 1, 0.5, 7, 0.03, 7, 0.02)
	MyMesh.lathe(gill, prof([[0.08, 0.05], [0.5, 0.03], [0.98, 0.0]], R, R), rep(3, L("#8a7a60")), 36, at, Vector3.UP,
			false, true, 1, 0.5, 7, 0.03)
	var n := 6 + int(round(k * 6.0))
	for i in n:
		var a := TAU * float(i) / float(n) + j(r, -0.2, 0.2)
		var rim := at + Vector3(cos(a), 0, sin(a)) * R * j(r, 0.55, 0.9)
		var len_s := minf(j(r, 0.3, 0.7) * h * 0.4, rim.y - 0.5)
		var nb := 4 + int(round(len_s / 0.35))
		MyMesh.tube(eggs, [rim, rim + Vector3(0, -len_s, 0)], [0.008, 0.008], [L("#b89a40"), L("#b89a40")], 4, 1.0, 1.0,
				0, 0.0, true)
		for q in nb:
			var y := rim.y - len_s * (float(q) + 0.5) / float(nb)
			var er := j(r, 0.05, 0.09) * lerpf(0.6, 1.0, k)
			MyMesh.ellipsoid(eggs, Vector3(rim.x, y, rim.z), Vector3(er, er * 1.3, er), L("#f0c440"), L("#dcaa28"), 8, 5)
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk")], [cap, MyMesh.body("organic.cap.porous")],
			[gill, MyMesh.body("organic.fungus.gill")], [eggs, MyMesh.body("organic.cap.glossy")]]), "radius": R}


## Pillar cap (alone on the crests: a magenta-violet cap on three to six leaning pillars, green bulb fruits hanging from
## its gills). The bulbs glow faintly here (they do not in the SW Highlands).
static func _pillar_cap(r: RefCounted, k: float) -> Dictionary:
	var h := lerpf(1.5, 10.0, k) * j(r, 0.9, 1.08)
	var R := lerpf(1.2, 7.0, k)
	var spread := lerpf(0.4, 2.5, k)
	var rp := lerpf(0.05, 0.32, k)
	var pil := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	var bulbs := MyMesh.buf()
	var n := 3 + int(round(k * 3.0))
	for i in n:
		var a := TAU * float(i) / float(n) + j(r, -0.3, 0.3)
		var foot := Vector3(cos(a), 0, sin(a)) * spread * j(r, 0.85, 1.15)
		var head := Vector3(cos(a + 0.4), 0, sin(a + 0.4)) * spread * 0.3 + Vector3(0, h, 0)
		var mid := foot.lerp(head, 0.5) + Vector3(cos(a), 0, sin(a)) * spread * 0.12
		MyMesh.tube(pil, [foot + Vector3(0, -0.12, 0), mid, head], [rp * 1.2, rp, rp * 0.9],
				[L("#bcb4a4"), L("#d8d0c0"), L("#e0d8c8")], 10, 1.0, 0.5, 5, 0.06, false)
		MyMesh.tube(pil, [head + Vector3(0, -0.05, 0), head + Vector3(0, R * 0.3 * 0.8, 0)], [rp * 0.9, rp * 0.8], [L("#e0d8c8"), L("#e0d8c8")], 10, 1.0, 0.5, 0, 0.0, false)
	var at := Vector3(0, h, 0)
	MyMesh.parasol(cap, gill, at, Vector3.UP, R, R * 0.3, R * 0.1, L("#b0306a"), L("#8a3090"), L("#5a2a48"),
			L("#4a2240"), 32, 7, 9, 0.05)
	var nb := 5 + int(round(k * 8.0))
	for i in nb:
		var a := j(r, 0.0, TAU)
		var rr := R * j(r, 0.3, 0.8)
		var br := lerpf(0.06, 0.28, k) * j(r, 0.7, 1.1)
		var top := at + Vector3(cos(a) * rr, -R * 0.12 - 0.25, sin(a) * rr)
		MyMesh.ellipsoid(bulbs, top + Vector3(0, -br * 1.4, 0), Vector3(br, br * 1.5, br), L("#8ad04a"), L("#6ab036"),
				10, 7)
	var g := L("#8ad04a")
	return {"mesh": MyMesh.build([[pil, MyMesh.body("bark.pillar")], [cap, MyMesh.body("organic.cap.violet")],
			[gill, MyMesh.body("organic.fungus.gill")], [bulbs, MyMesh.glow("organic.cap.glossy", g, 1.2)]]), "radius": R,
			"glows": [{"at": at + Vector3(0, -R * 0.2 - 0.6, 0), "colour": g, "energy": 0.3 + 0.6 * k}]}


## Tube shrub (the treeline's understorey: a clump of open fungoid tubes, teal to ochre).
static func _tube_shrub(r: RefCounted, v: int) -> Dictionary:
	var t := MyMesh.buf()
	for i in 4 + v * 2:
		var a := j(r, 0.0, TAU)
		var d := j(r, 0.0, 0.25)
		var base := Vector3(cos(a) * d, -0.03, sin(a) * d)
		var h := j(r, 0.4, 1.2)
		var rr := j(r, 0.06, 0.15)
		var pts := up_pts(h, 5, Vector2(cos(a), sin(a)) * h * 0.25, base)
		MyMesh.tube(t, pts, taper(5, rr * 0.8, rr * 1.15), grad(5, L("#3a8a80"), L("#c89a40")), 12, 1.0, 1.2, 0, 0.0,
				false)
	return {"mesh": MyMesh.build([[t, MyMesh.body("organic.sponge", 0.86, Vector2.ONE, true)]]), "radius": 0.5}


## Cushion sponge (dark green lumpy mounds of a spongy fungoid with its green partner).
static func _cushion_sponge(r: RefCounted, v: int) -> Dictionary:
	var c := MyMesh.buf()
	for i in 5 + v * 3:
		var a := j(r, 0.0, TAU)
		var d := j(r, 0.0, 0.6) * (0.0 if i == 0 else 1.0)
		var rr := j(r, 0.18, 0.42) * (1.4 if i == 0 else 1.0)
		MyMesh.ellipsoid(c, Vector3(cos(a) * d, rr * 0.3, sin(a) * d), Vector3(rr, rr * 0.72, rr), L("#4a803a"),
				L("#2e5a2a"), 14, 9, 5, 0.08, rr * 2.0)
	return {"mesh": MyMesh.build([[c, MyMesh.body("organic.mossball", 0.9)]]), "radius": 0.9}
