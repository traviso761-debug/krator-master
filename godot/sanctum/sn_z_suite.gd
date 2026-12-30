extends RefCounted
## A GOLD SUITE (module G), drawn twice by one script: KEPT, where every lamp is lit and nobody is ever seen, and HELD, its mirror
## across the solar, where an Heir has not come in eleven years. Five rooms in a line along the light (PLAN-INTERIORS 5.1), and a
## second plan behind them that no Heir walks: the servitors' passage. The line is cut once, by the onyx screen of the audience
## room: what the petitioner sees on it is a giant, and what stands behind it is a lamp, a mask on a pole and an empty chair that
## faces the other way, down the gallery of the dead, to a gold figure at the end of the library with the sun on it.
## In the held suite the screen's five leaves stand edge-on and the whole line is open: 58 metres, one lamp. Ring, and it wakes
## room by room: shutters, sheets, lamps, and last the screen, which closes.
## Local axes: z = 0 is the solar's door, -z down the enfilade; the star's face is at +x in the kept suite, -x in the held (m).

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Servant := preload("res://sanctum/sn_servant.gd")
const Face := preload("res://sanctum/sn_face.gd")

const HX := 5.0
const TW := 1.4                    # the outer wall
const SCREEN := -16.5
const GIANT_Z := -19.3           # the chair of state behind it, and the robe in that, from its feet to its crown
const GIANT_H := 2.17
const VC := Vector2(0, -41.6)      # the visor room's middle
## the lancets: [z, w, y, h, steps in the head, rise]
const LANCETS := [[-3.75, 1.3, 1.0, 6.4, 3, 1.3], [-10.9, 1.3, 0.9, 10.8, 4, 2.0], [-13.9, 1.3, 0.9, 10.8, 4, 2.0], [-19.1, 1.3, 0.9, 10.8, 4, 2.0], [-22.1, 1.3, 0.9, 10.8, 4, 2.0],
	[-49.55, 1.3, 1.0, 6.4, 3, 1.3], [-52.75, 1.3, 1.0, 6.4, 3, 1.3], [-55.95, 1.3, 1.0, 6.4, 3, 1.3]]
const AUD_EAVE := 12.3
const BED := [-8.7, -17.0, -13.0, -24.5]
const JIB := -16.09                # the panel in the wall at the bed's head that is a door
const CHAIR := -20.6               # the one chair of the held suite's bedchamber, and how high its seat is
const SEAT := 0.56
const AJAR := 0.20                 # how far the panel stands open (a turn, in radians), and the lamp in the room behind it
const LAMP := Vector3(-15.42, 1.93, -10.42)

## the glass of eight birthdays, first to eighth: honey to amber, green, blue, smoke. (The ninth is on the steps, and black)
const VISORS := [Vector3(0.98, 0.86, 0.54), Vector3(0.98, 0.72, 0.26), Vector3(0.78, 0.70, 0.18), Vector3(0.38, 0.66, 0.26), Vector3(0.12, 0.52, 0.40), Vector3(0.07, 0.33, 0.52), Vector3(0.08, 0.13, 0.38), Vector3(0.05, 0.05, 0.09)]
const NEST := -52.75               # the library's window with somebody's cushions in it

const KEYS := ["bk.0", "bk.1", "bk.2", "bk.3", "bk.4", "bk.w", "bird", "vis.0", "vis.1", "vis.2", "vis.3", "vis.4", "vis.5", "vis.6", "vis.7", "g.shade", "pnl", "silk", "silk.w", "musl.day", "g.court", "night", "gold.star", "pile", "f.board", "l.tea", "bark", "cream", "ash", "blk", "ony", "alab", "neph", "obs", "carve", "plas", "brz", "brzb", "brass", "gilt", "iron", "anc", "ancd", "cal", "cel", "mask", "wood", "musl", "velv", "velv.dust", "felt", "blkc", "dam", "rug", "parch", "f.kept", "rib.0", "rib.1", "rib.2", "rib.3",
	"f.black", "f.blkloz", "f.pale", "g.bowl", "g.warm", "g.lamp", "g.dim", "g.off", "g.day", "g.cyan", "g.gold", "g.neph", "tube", "glass", "frost", "banner", "hd.b", "hd.w", "hd.c", "hd.k"]

## the held suite's lamps: one glass a room, so that a room can wake by itself
const GL := ["g.h0", "g.h1", "g.h2", "g.h3", "g.h4", "g.h5"]


static func materials(mats: Object) -> void:
	# (in the one a robe is sat before the lamp and a giant sits on the stone. In the other they left the chair as it was)
	for q: Array in [["onyx.kept", 1, 2.5, 0.12], ["onyx.held", 3, 2.5, 0.12]]:
		mats.call("add", q[0], {"s": "sn_onyx", "lib": "stone.onyx", "size": Vector2(7.0, 8.4), "slab": Vector2(1.4, 1.4), "tile": 3.0, "figure": q[1], "fig_h": 7.4, "energy": q[2], "dark": q[3], "skin": 0.10,
			"lamp": Vector4(0.0, 2.6, 4.6, 1.0), "thick": 1.4, "gi": Color(0.6, 0.36, 0.14), "emit": Color(1.0, 0.58, 0.24), "e": 0.5, "lit": 1.0})
	# ... and from the lamp's side, where the light lies on the stone's face: the same shadow
	for q: Array in [["onyx.kback", 0.7, 1], ["onyx.hback", 0.7, 3]]:
		mats.call("add", q[0], {"s": "sn_onyx", "lib": "stone.onyx", "size": Vector2(7.0, 8.4), "slab": Vector2(1.4, 1.4), "tile": 3.0, "figure": q[2], "fig_h": 7.4, "front": 1.0, "skin": 0.90, "energy": q[1], "dark": 0.12,
			"lamp": Vector4(0.0, 2.6, 4.6, 1.0), "thick": 1.4, "gi": Color(0.6, 0.36, 0.14), "emit": Color(1.0, 0.58, 0.24), "e": 0.4, "lit": 1.0})
	# (one lamp behind each, at the height of the visors before it: a pool of light in the stone and dusk at its corners. Lit evenly it was a white card)
	for q: Array in [["alab.kept", 0.46], ["alab.held", 0.46]]:
		mats.call("add", q[0], {"s": "sn_onyx", "lib": "stone.alabaster", "size": Vector2(3.4, 5.0), "slab": Vector2(0.85, 1.0), "tile": 2.0, "energy": q[1], "dark": 0.17,
			"lamp": Vector4(0.0, 1.35, 2.1, 1.15), "glow": Vector3(1.0, 0.82, 0.58), "thick": 1.25, "gi": Color(0.7, 0.6, 0.45), "emit": Color(1.0, 0.72, 0.42), "e": 0.5, "lit": 1.0})
	# what is behind a head in its niche (nk, nh) and behind the robe in the bedchamber's (bk, bh): one pair of slabs, opened like a book. (Two pairs, one
	# over the other, meet in a cross, and it stood behind every head)
	for q: Array in [["ony.nk", Vector2(1.25, 1.75), 0.70], ["ony.nh", Vector2(1.25, 1.75), 0.70], ["ony.bk", Vector2(1.5, 3.25), 1.20], ["ony.bh", Vector2(1.5, 3.25), 1.20]]:
		mats.call("add", q[0], {"s": "sn_onyx", "lib": "stone.onyx", "size": q[1], "slab": q[1], "tile": 1.7, "energy": 0.55, "dark": 0.05,
			"lamp": Vector4(0.0, q[2], float(q[2]) + 0.25, 1.0), "thick": 0.8, "gi": Color(0.6, 0.36, 0.14), "emit": Color(1.0, 0.60, 0.26), "e": 0.22, "lit": 1.0})
	# the bedchamber: panelling painted white, celadon silk, white silk, boards, a night in lacquer, the day in a muslin
	mats.call("add", "pnl", {"lib": "plaster", "tile": 2.4, "tint": "efe7d6", "gain": 1.75, "sat": 0.6, "calm": 0.85, "nscale": 0.05, "rough_mul": 0.75, "macro_k": 0.12})
	mats.call("add", "silk", {"lib": "cloth.silk", "tile": 1.5, "tint": "b2c8b6", "gain": 1.45, "sat": 0.5, "nscale": 0.35, "rough_mul": 0.85, "spec": 0.35, "macro_k": 0.1})
	mats.call("add", "silk.w", {"lib": "cloth.silk", "tile": 1.1, "tint": "f4efe2", "gain": 1.5, "sat": 0.5, "nscale": 0.30, "rough_mul": 0.9, "spec": 0.3, "macro_k": 0.05})
	mats.call("add", "pile", {"lib": "cloth.rug.pile", "tile": 0.8, "tint": "e6e2d2", "gain": 1.25, "sat": 0.4, "nscale": 0.9, "spec": 0.06, "macro_k": 0.25})
	mats.call("add", "night", {"lib": "plaster", "tile": 2.4, "tint": "1d3346", "gain": 1.3, "sat": 0.0, "calm": 0.9, "nscale": 0.04, "rough_mul": 0.55, "macro_k": 0.1})
	mats.call("add", "gold.star", {"lib": "metal.gilt.leaf", "tile": 0.5, "metal": 0.5, "gain": 1.5, "nscale": 0.1, "emit": Color(1.0, 0.8, 0.46), "e": 0.0})
	mats.call("add", "f.board", {"s": "sn_floor", "lib": "wood.softwood", "tile": 1.5, "slab": Vector2(0.22, 2.4), "grain": 1.0, "vary": 0.14, "sat": 0.62, "calm": 0.45, "tint": "b0ada4", "rough_mul": 0.9, "rough_add": 0.04, "spec": 0.4,
		"joint": 0.004, "joint_metal": 0.0, "joint_col": Vector3(0.03, 0.02, 0.012), "gi": Color(0.17, 0.145, 0.115)})
	# (where a rug has lain for a while the boards have kept their colour; and velvet that nobody has brushed for eleven years)
	mats.call("add", "f.kept", {"s": "sn_floor", "lib": "wood.softwood", "tile": 1.5, "slab": Vector2(0.22, 2.4), "grain": 1.0, "vary": 0.14, "sat": 0.85, "calm": 0.45, "tint": "7d7363", "rough_mul": 0.62, "rough_add": 0.02, "spec": 0.5,
		"joint": 0.004, "joint_metal": 0.0, "joint_col": Vector3(0.02, 0.014, 0.008), "gi": Color(0.12, 0.09, 0.06)})
	mats.call("add", "velv.dust", {"lib": "cloth.velvet", "tile": 1.4, "tint": "8d978c", "gain": 1.25, "sat": 0.2, "rough_add": 0.25, "spec": 0.08, "macro_k": 0.2})
	for q: Array in [["rib.0", "b59a66"], ["rib.1", "cbb584"], ["rib.2", "ded0ac"], ["rib.3", "f6f1e6"]]:      # silk, from eleven years old to new
		mats.call("add", q[0], {"lib": "cloth.silk", "tile": 0.6, "tint": q[1], "gain": 1.5, "sat": 0.4, "nscale": 0.25, "rough_mul": 0.9, "spec": 0.3, "macro_k": 0.05})
	# the library's leathers: calf, vellum, green, ink, black; and calf that has been in somebody's hands
	for q: Array in [["bk.0", "7a5535", 1.0], ["bk.1", "d8c8a2", 1.55], ["bk.2", "2f5440", 1.0], ["bk.3", "2b3d54", 1.0], ["bk.4", "2b2320", 0.9], ["bk.w", "a98a62", 1.2]]:
		mats.call("add", q[0], {"lib": "leather.polished", "tile": 0.42, "tint": q[1], "gain": 2.4 * float(q[2]), "nscale": 0.35, "rough_mul": 1.0 if q[0] != "bk.w" else 1.35, "spec": 0.35, "macro_k": 0.28})
	mats.call("add", "bird", {"s": "sn_glow", "lib": "paper.parchment", "glow": Vector3(1.0, 0.93, 0.80), "energy": 0.30, "tile": 0.4, "rim": 1.0, "lit": 1.0, "cast": true, "gi": Color(0.6, 0.56, 0.48)})
	# a visor for every birthday, each a shade darker than the last
	for j in VISORS.size():
		var tm := ShaderMaterial.new()
		tm.shader = preload("res://sanctum/shaders/sn_tint.gdshader")
		tm.set_shader_parameter("tint", VISORS[j])
		var sheen := ShaderMaterial.new()      # (and what it gives back: from above the first two were a wire with nothing in it)
		sheen.shader = preload("res://sanctum/shaders/sn_sheen.gdshader")
		sheen.set_shader_parameter("tint", VISORS[j].lerp(Vector3(0.5, 0.5, 0.5), 0.15))
		tm.next_pass = sheen
		mats.call("add", "vis.%d" % j, {"mat": tm, "gi": Color(0.2, 0.2, 0.2), "cast": false})
	mats.call("add", "g.court", {"s": "sn_glow", "lib": "stone.marble.ashlar", "glow": Vector3(0.88, 0.94, 1.0), "energy": 1.15, "tile": 2.4, "rim": 0.95, "fall": Vector3(0.2, 4.6, 0.16), "lit": 1.0, "gi": Color(0.6, 0.65, 0.7), "emit": Color(0.86, 0.93, 1.0), "e": 0.5})
	mats.call("add", "musl.day", {"s": "sn_glow", "lib": "cloth.cotton.muslin", "glow": Vector3(0.90, 0.95, 1.0), "energy": 0.52, "tile": 1.4, "rim": 0.22, "lit": 1.0, "gi": Color(0.7, 0.72, 0.74), "emit": Color(0.9, 0.95, 1.0), "e": 0.3})
	mats.call("add", "g.slit", {"s": "sn_glow", "glow": Vector3(0.50, 0.72, 1.0), "energy": 1.9, "lit": 1.0})
	for g: String in GL:
		mats.call("add", g, {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.62, 0.30), "energy": 2.6, "tile": 0.9, "lit": 1.0})


static func build(z: Node3D) -> void:
	var held: bool = z.get("id") == "suite_held"
	var m := -1.0 if held else 1.0
	var k: Kit = z.get("k")
	var c := {"k": k, "z": z, "m": m, "held": held, "wake": [], "rise": []}
	z.set_meta("start", [Vector3(0, 0.1, -0.9), 0.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"sky": true, "sun": true, "sun_out": true, "skyc": 0.0, "ambc": Color(0.62, 0.75, 1.0), "ambe": 0.10 if held else 0.05, "haze": 0.0, "fog": 3.4}, true)
	z.set("spec", sp)
	# (in the room with the light court the eye opens; and in the antechamber, which is dark wood to twice a man's height)
	z.set_meta("airs", ([] if held else [{"box": AABB(Vector3(-17.2, -0.5, -12.5), Vector3(2.7, 3.4, 3.4)), "exp": 1.0, "fog": 1.2, "gif": 0.04}]) + [{"box": AABB(Vector3(-17.1 if m > 0.0 else 8.5, -0.5, -24.6), Vector3(8.6, 6.0, 11.8)), "exp": 1.30, "fog": 3.0, "gif": 0.12},
		{"box": AABB(Vector3(-5.2, -0.5, -7.4), Vector3(10.4, 10.0, 7.6)), "exp": 1.42, "fog": 1.8, "gif": 0.08},
		{"box": AABB(Vector3(-5.2, -0.5, -24.8), Vector3(10.4, 16.0, 8.1)), "exp": 1.08, "fog": 1.2, "gif": 0.08},
		{"box": AABB(Vector3(-2.7, -0.5, -36.6), Vector3(5.4, 7.0, 11.8)), "exp": 1.45, "fog": 0.7, "gif": 0.04},
		{"box": AABB(Vector3(-4.8, -0.5, -46.4), Vector3(9.6, 9.0, 9.8)), "exp": 0.95, "fog": 0.7, "gif": 0.04},
		{"box": AABB(Vector3(-5.2, -0.5, -58.7), Vector3(10.4, 10.0, 12.3)), "exp": 1.12, "fog": 1.0, "gif": 0.06}])      # (and behind the screen, where the lit stone is a hand's breadth from one's face, the air is thin: in the public half's it was one brown glow)
	k.sol_box(-17.8 if m > 0.0 else -6.5, -0.8, -25.1 if held else -59.2, 6.5 if m > 0.0 else 17.8, 0.0, 0.6)
	_ante(c)
	_audience(c)
	_screen(c)
	if held:
		_tied(c)
	else:
		_heads(c)
		_visor(c)
		_library(c)
	_bed(c)
	_passage(c)
	_lancets(c)
	_light(c)
	_people(c)
	_uses(c)
	if held:
		_held(c)


# ------------------------------------------------------------------ the mirror
static func _b(c: Dictionary, key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, ch := 0.0, skip := "") -> void:
	if c["m"] > 0.0:
		(c["k"] as Kit).bx(key, x0, y0, z0, x1, y1, z1, ch, skip)
	else:
		(c["k"] as Kit).bx(key, -x1, y0, z0, -x0, y1, z1, ch, skip.replace("e", "q").replace("w", "e").replace("q", "w"))


static func _s(c: Dictionary, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> void:
	if c["m"] > 0.0:
		(c["k"] as Kit).sol_box(x0, y0, z0, x1, y1, z1)
	else:
		(c["k"] as Kit).sol_box(-x1, y0, z0, -x0, y1, z1)


## a place on a wall across the room, facing dx (design's +x is the star's face): x, y, z and which way it looks
static func _at(c: Dictionary, x: float, y: float, z: float, face: float) -> Transform3D:
	var m: float = c["m"]
	return (c["k"] as Kit).at(Vector3(x * m, y, z), face * m * PI * 0.5)


static func _wall(c: Dictionary, key: String, x: float, z0: float, z1: float, t: float, y0: float, y1: float, ops: Array, o := {}) -> void:
	var m: float = c["m"]
	o["at"] = Vector2(0.0 if not o.has("in") else float(o["in"]) * m, (z0 + z1) * 0.5)
	(c["k"] as Kit).wall(key, Vector2(x * m, z0), Vector2(x * m, z1), t, y0, y1, ops, o)


static func _rect(c: Dictionary, x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	var m: float = c["m"]
	return Plan.rect(minf(x0 * m, x1 * m), minf(z0, z1), maxf(x0 * m, x1 * m), maxf(z0, z1))


## the lamp glass of a room: its own in the held suite
static func _g(c: Dictionary, room: int) -> String:
	return GL[room] if c["held"] else "g.warm"


## a lamp that belongs to a room; in the held suite it wakes with it
static func _lit(c: Dictionary, l: Light3D, at_z: float) -> Light3D:
	(c["wake"] as Array).append([l, at_z])
	return l


## where a lancet's opening is, as the walls want it: s from the wall's z0
static func _op(l: Array, z0: float) -> Dictionary:
	return {"s": z0 - float(l[0]), "w": l[1], "y": l[2], "h": l[3], "head": "step", "n": l[4], "rise": l[5]}


## a piece of the catalogue, and in the held suite the sheet over it: size its (w, h, d), yaw as the piece's own
static func _piece(c: Dictionary, key: String, p: Vector3, yaw: float, size: Vector3, sheeted := true, s := 1.0) -> void:
	var m: float = c["m"]
	var q := Vector3(p.x * m, p.y, p.z)
	(c["z"] as Node3D).call("prop", key, q, yaw * m, s)
	if sheeted and c["held"]:
		_sheet(c, q, yaw * m, size)


## a dust sheet over something w by h by d, on a cord from the ceiling: it goes up when the suite wakes
static func _sheet(c: Dictionary, p: Vector3, yaw: float, size: Vector3) -> void:
	if not c["held"]:
		return
	var k := Kit.new()
	var hw := size.x * 0.5 + 0.09
	var hd := size.z * 0.5 + 0.09
	var h := size.y + 0.04
	var rows: Array = []
	var n := 56
	var sd := p.x * 3.1 + p.z * 1.7
	for q: Array in [[0.012, 1.13, 0.050], [0.30, 1.07, 0.030], [0.70, 1.02, 0.014], [0.94, 1.0, 0.006], [1.0, 0.94, 0.0], [1.015, 0.62, 0.0], [1.02 + 0.10 / maxf(h, 0.5), 0.06, 0.0]]:
		var row := PackedVector3Array()
		for i in n + 1:
			var a := TAU * (i % n) / n
			var ca := cos(a)
			var sa := sin(a)
			var e := 0.30 if float(q[0]) < 0.99 else 0.42
			var x := signf(ca) * pow(absf(ca), e) * hw * float(q[1])
			var zz := signf(sa) * pow(absf(sa), e) * hd * float(q[1])
			var f := float(q[2]) * (sin(a * 13.0 + sd) + 0.5 * sin(a * 22.0 + sd * 2.0))
			row.append(Vector3(x + ca * f, h * float(q[0]) + (0.03 * sin(a * 3.0 + sd) if float(q[0]) < 0.02 else 0.0), zz + sa * f))
		rows.append(row)
	k.sheet("musl", rows, true, -1.0)
	k.tube("musl", PackedVector3Array([Vector3(0, h + 0.10, 0), Vector3(0, h + 9.0, 0)]), 0.006, 5)
	var node: Node3D = (c["z"] as Node3D).call("mover", "Sheet%d" % (c["rise"] as Array).size(), k, Transform3D(Basis(Vector3.UP, yaw), p))
	(c["rise"] as Array).append([node, p.z, p.y, absf(p.x) < HX and p.z < -8.5 and p.z > -24.5])


# ------------------------------------------------------------------ 1. the proxies' antechamber
static func _ante(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	k.flat("f.black", Plan.rect(-HX, -8.0, HX, 0.0), 0.0)
	k.bx("rug", -1.25, 0.0, -7.2, 1.25, 0.016, -0.5, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("gilt", s * 1.31 - 0.012, 0.0, -7.2, s * 1.31 + 0.012, 0.012, -0.5, 0.0, "b")
	var door := {"s": 5.0, "w": 2.4, "y": 0.0, "h": 4.4}
	var o := {"orders": 2, "od": 0.09, "os": 0.15, "revkey": "wood", "sillkey": "brz"}
	k.wall("wood", Vector2(-HX, 0), Vector2(HX, 0), 0.36, 0.0, 9.0, [door], o.merged({"at": Vector2(0, -4)}))
	k.wall("wood", Vector2(-HX, -7.5), Vector2(HX, -7.5), 0.5, 0.0, 9.0, [door], o.merged({"at": Vector2(0, -4)}))
	_wall(c, "wood", HX, 0.0, -7.5, TW, 0.0, 9.0, [_op(LANCETS[0], 0.0)], {"orders": 2, "od": 0.14, "os": 0.18, "revkey": "cream", "sillkey": "cal"})
	_wall(c, "wood", -HX, 0.0, -7.5, 1.3, 0.0, 9.0, [{"s": 1.25, "w": 1.0, "y": 0.0, "h": 2.3, "nosill": true}, {"s": 3.95, "w": 3.5, "y": 1.15, "h": 2.75, "head": "step", "n": 2, "rise": 0.4, "fill": "velv.dust" if c["held"] else "velv", "fill_d": 0.30, "metres": true, "shut": true},
		{"s": 6.72, "w": 1.15, "y": 0.0, "h": 2.75, "head": "step", "n": 3, "rise": 0.45, "fill": "obs", "fill_d": 1.05, "metres": true, "nosill": true}], {"orders": 1, "od": 0.05, "os": 0.10, "revkey": "gilt", "sillkey": "brz"})
	k.flat("f.black", _rect(c, -6.32, -1.90, -HX, -0.60), 0.0)      # (a floor goes on through every wall there is a way through: find_holes.gd)
	k.quad("f.black", Vector3(-m * 6.1, 0.0, -7.3), Vector3(-m * 5.0, 0.0, -7.3), Vector3(-m * 5.0, 0.0, -6.1), Vector3(-m * 6.1, 0.0, -6.1), Vector3.UP)
	# twenty-four pegs, twenty-three of the same face. In the held suite there is not one: they have gone out to look for whoever it is
	# the face of, and in the dust on the velvet each has left the shape of it
	for r in 3:
		for q in 8:
			if c["held"]:
				k.put(_peg(k), _at(c, -HX - 0.297, 1.62 + 0.80 * r, -2.36 - 0.455 * q, 1.0))
				continue
			if r == 1 and q == 5:
				k.put(Parts.mask(k, "obs"), _at(c, -HX - 0.285, 1.62 + 0.80 * r, -2.36 - 0.455 * q, 1.0) * Transform3D(Basis.from_scale(Vector3(0.16, 0.12, 0.3)), Vector3.ZERO))
				continue
			k.put(Parts.mask(k, "mask"), _at(c, -HX - 0.285, 1.62 + 0.80 * r, -2.36 - 0.455 * q, 1.0))
	# (and under them, at the height of a grown person's hip, two dozen for the cloaks: somebody a metre tall wished to hand them down)
	_b(c, "wood", -HX, 0.885, -5.64, -HX + 0.024, 0.985, -2.26, 0.007, "w")
	for j in 24:
		k.put(_low_peg(k), _at(c, -HX + 0.024, 0.93, -2.37 - 0.1375 * j, 1.0))
	_b(c, "brz", -HX - 0.02, 4.02, -5.6, -HX + 0.20, 4.10, -2.3, 0.01)
	_b(c, _g(c, 0), -HX + 0.05, 4.005, -5.5, -HX + 0.15, 4.02, -2.4, 0.0, "t")
	_b(c, _g(c, 0), -HX - 0.26, 2.735, -7.10, -HX - 0.16, 2.750, -6.34, 0.0, "t")      # (in the head of the niche the steward waits in: there stood a crown, and under it nothing)
	# the panelling: stiles with a gilt line, a rail at the height of the door, a stepped cornice, five beams
	for s: float in [-1.0, 1.0]:
		for zz: float in [-0.30, -5.95 if s * m < 0.0 else -5.4, -7.2] + ([-2.1] if s * m > 0.0 else [-1.98]):
			k.bx("wood", minf(s * HX, s * (HX - 0.10)), 0.0, zz - 0.13, maxf(s * HX, s * (HX - 0.10)), 8.0, zz + 0.13, 0.012, "b")
			k.bx("gilt", minf(s * (HX - 0.10), s * (HX - 0.106)), 0.8, zz - 0.012, maxf(s * (HX - 0.10), s * (HX - 0.106)), 7.6, zz + 0.012, 0.0, "tb")
	for zz: float in [0.0, -7.5]:
		var d := -1.0 if zz == 0.0 else 1.0
		for x: float in [-4.6, -1.95, 1.95, 4.6]:
			k.bx("wood", x - 0.13, 0.0, minf(zz, zz + d * 0.10), x + 0.13, 8.0, maxf(zz, zz + d * 0.10), 0.012, "b")
			k.bx("gilt", x - 0.012, 0.8, minf(zz + d * 0.10, zz + d * 0.106), x + 0.012, 7.6, maxf(zz + d * 0.10, zz + d * 0.106), 0.0, "tb")
	var r := Plan.rect(-HX, -7.5, HX, 0.0)
	k.sweep("wood", r, Kit.prof_steps(3, 0.13, 0.30, false), 8.1, {"closed": true})
	k.sweep("gilt", r, PackedVector2Array([Vector2(0.125, 0.0), Vector2(0.15, 0.0), Vector2(0.15, 0.035), Vector2(0.125, 0.035)]), 8.36, {"closed": true})
	for y: float in [4.78]:
		k.sweep("wood", PackedVector2Array([Vector2(-m * HX, 0.0), Vector2(-m * HX, -7.5)]), Kit.prof_string(0.30, 0.14), y, {"at": Vector2(0, -4)})
		k.sweep("wood", PackedVector2Array([Vector2(-HX, 0.0), Vector2(HX, 0.0)]), Kit.prof_string(0.30, 0.14), y, {"at": Vector2(0, -4)})
		k.sweep("wood", PackedVector2Array([Vector2(-HX, -7.5), Vector2(HX, -7.5)]), Kit.prof_string(0.30, 0.14), y, {"at": Vector2(0, -4)})
	# a dark room to the height of a man's reach twice over, and a pale lit one above it: fields in the wainscot, and over the rail white
	# lacquer washed by lamps that lie along the rail's top
	for zz: float in [0.0, -7.5]:
		var d := -1.0 if zz == 0.0 else 1.0
		for s: float in [-1.0, 1.0]:
			for q: Array in [[0.32, 0.98, 0.028], [1.16, 4.60, 0.028]]:
				k.bx("wood", minf(s * 2.20, s * 4.35), q[0], minf(zz, zz + d * float(q[2])), maxf(s * 2.20, s * 4.35), q[1], maxf(zz, zz + d * float(q[2])), 0.014, "s" if d < 0.0 else "n")
			k.bx("pnl", minf(s * 2.09, s * 4.46), 5.12, minf(zz, zz + d * 0.03), maxf(s * 2.09, s * 4.46), 8.06, maxf(zz, zz + d * 0.03), 0.01, "")
		k.bx("pnl", -1.81, 5.12, minf(zz, zz + d * 0.03), 1.81, 8.06, maxf(zz, zz + d * 0.03), 0.01, "")
	for s: float in [-1.0, 1.0]:
		var win := s * m > 0.0
		for q: Array in ([[-0.45, -1.95], [-2.25, -2.62], [-4.88, -5.25], [-5.55, -7.05]] if win else [[-0.45, -1.83], [-2.13, -5.80], [-6.10, -7.05]]):
			k.bx("pnl", minf(s * HX, s * (HX - 0.03)), 5.12, q[1], maxf(s * HX, s * (HX - 0.03)), 8.06, q[0], 0.01, "")
	for q: Array in [[Vector3(0, 0, -0.045), 9.6, 0.0], [Vector3(0, 0, -7.455), 9.6, 0.0], [Vector3(-m * 4.955, 0, -3.75), 0.0, 7.2]]:
		var p: Vector3 = q[0]
		k.bx(_g(c, 0), p.x - float(q[1]) * 0.5 - 0.02, 5.085, p.z - float(q[2]) * 0.5 - 0.02, p.x + float(q[1]) * 0.5 + 0.02, 5.10, p.z + float(q[2]) * 0.5 + 0.02, 0.0, "b")
	k.flat("wood", r, 9.0, false)
	for j in 4:
		var zz := -1.5 - 1.5 * j
		k.bx("wood", -HX, 8.62, zz - 0.14, HX, 9.0, zz + 0.14, 0.0, "tew")
		k.bx("gilt", -HX, 8.612, zz - 0.02, HX, 8.62, zz + 0.02, 0.0, "tew")
	# over each door, the Heir's own sign: a gold face in a stepped frame
	for q: Array in [[0.0, PI], [-7.5, 0.0]]:
		k.push(k.at(Vector3(0, 6.15, q[0]), q[1]))
		for j in 3:
			k.bx("gilt", -0.72 + 0.10 * j, -0.85 + 0.09 * j, 0.0, 0.72 - 0.10 * j, 0.85 - 0.09 * j, 0.05 + 0.03 * j, 0.01, "n")
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0.10)))
		Parts.face(k, "gilt", 0.44, 0.34, 24, 34)
		k.pop()
		k.pop()
	k.put(Parts.pendant(k, 2.7, 0.55, _g(c, 0), "brz.l"), k.at(Vector3(0, 9.0, -3.75)))
	for x: float in [-4.35, 4.35]:
		k.put(Parts.lamp(k, _g(c, 0)), k.at(Vector3(x, 0, -7.0 if x * m > 0.0 else -0.62)))
	_piece(c, "eternian_court_gallery_bench", Vector3(4.35, 0, -3.75), PI * 0.5, Vector3(1.8, 0.5, 0.5))
	for x: float in [-3.1, 3.1]:
		_piece(c, "eternian_court_gallery_bench", Vector3(x, 0, -7.08), 0.0, Vector3(1.8, 0.5, 0.5))
	z.call("bronze", "AudienceDoor", k.at(Vector3(0, 0, -8.0)), 2.4, 4.4, _leaves(c, -8.0))


static func _low_peg(k: Kit) -> String:
	if k.has_part("peg_low"):
		return "peg_low"
	var p := k.part("peg_low", 14.0)
	p.lathe_z("brass", Vector3.ZERO, 0.015, 0.005, 12)
	p.tube("brass", PackedVector3Array([Vector3(0, 0, 0.004), Vector3(0, 0.004, 0.058)]), 0.0055, 7)
	p.ball("brass", Vector3(0, 0.005, 0.062), 0.0095, 8)
	return "peg_low"


static func _peg(k: Kit) -> String:
	if k.has_part("peg_bare"):
		return "peg_bare"
	var p := k.part("peg_bare", 30.0)
	var pts := PackedVector3Array()
	for i in 21:
		var y := lerpf(-1.295, 1.255, i / 20.0)
		pts.append(Vector3(Face.outline(y) * 0.125, y * 0.125, 0.0))
	for i in 21:
		var y := lerpf(1.255, -1.295, i / 20.0)
		pts.append(Vector3(-Face.outline(y) * 0.125, y * 0.125, 0.0))
	p.face("velv", pts, Vector3.BACK)
	p.lathe_z("brass", Vector3(0, 0.045, 0.001), 0.020, 0.008, 14)
	p.tube("brass", PackedVector3Array([Vector3(0, 0.045, 0.004), Vector3(0, 0.050, 0.075)]), 0.0065, 8)
	p.ball("brass", Vector3(0, 0.051, 0.080), 0.012, 10)
	return "peg_bare"


## a door between two rooms: it opens to whoever comes, a little later in the suite that has forgotten how
static func _leaves(c: Dictionary, _z: float) -> Dictionary:
	if not c["held"]:
		return {"near": 5.5, "speed": 0.6}
	return {"near": 4.0, "speed": 0.5}


# ------------------------------------------------------------------ 2. the audience room
static func _audience(c: Dictionary) -> void:
	var held: bool = c["held"]
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var za := -8.5
	var zb := -24.5
	k.flat("f.blkloz", Plan.rect(-HX, zb - 0.5, HX, za + 0.5), 0.0)
	var door := {"s": 5.0, "w": 2.4, "y": 0.0, "h": 4.4}
	var o := {"orders": 3, "od": 0.10, "os": 0.17, "revkey": "cream", "sillkey": "brz"}
	k.wall("cream", Vector2(-HX, za), Vector2(HX, za), 0.5, 0.0, AUD_EAVE, [door], o.merged({"at": Vector2(0, -16)}))
	k.wall("cream", Vector2(-HX, zb), Vector2(HX, zb), 0.5, 0.0, AUD_EAVE, [door], o.merged({"at": Vector2(0, -16)}))
	var lo: Array = []
	for j in [1, 2, 3, 4]:
		lo.append(_op(LANCETS[j], za))
	_wall(c, "cream", HX, za, zb, TW, 0.0, AUD_EAVE, lo, {"orders": 2, "od": 0.16, "os": 0.19, "revkey": "cream", "sillkey": "cal"})
	# across from the windows the same windows, shut with nephrite; behind the screen the door to the bedchamber
	var bl: Array = []
	for j in [1, 2, 3]:
		var p := _op(LANCETS[j], za)
		if j == 3:
			p["s"] = 9.75
		p.merge({"fill": "neph", "fill_d": 0.42, "metres": true, "shut": true})
		bl.append(p)
	bl.append({"s": 12.0, "w": 1.6, "y": 0.0, "h": 3.0, "nosill": true})
	bl.append({"s": 14.45, "w": 1.3, "y": 0.9, "h": 10.8, "head": "step", "n": 4, "rise": 2.0, "fill": "neph", "fill_d": 0.42, "metres": true, "shut": true})
	_wall(c, "cream", -HX, za, zb, 1.3, 0.0, AUD_EAVE, bl, {"orders": 2, "od": 0.16, "os": 0.19, "revkey": "cream", "sillkey": "cal"})
	for q: float in [2.4, 5.4, 9.75, 14.45]:      # a gilt grid on the green, a face low in it
		k.push(_at(c, -HX - 0.40, 0.0, za - q, 1.0))
		Parts.tracery(k, "gilt", {"s": 0.0, "w": 1.3, "y": 0.9, "h": 10.8, "head": "step", "n": 4, "rise": 2.0}, 3, 1.35, 0.022, 0.03)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 2.95, 0.02)))
		Parts.face(k, "cel", 0.36, 0.30, 20, 30)
		k.pop()
		k.pop()
	# giant piers between them, foot to vault, a gilt line in each
	for q: Array in [[1.0, [0.55, 3.9, 8.0, 12.1, 15.45]], [-1.0, [0.55, 3.9, 8.0, 15.62]]]:
		for s: float in q[1]:
			k.pier("cream", Vector2(float(q[0]) * m * (HX + 0.02), za - s), 0.0, AUD_EAVE, 0.40, 0.42, 3, 0.09, {"base": 3, "head": 4, "hs": 0.09, "bh": 0.24, "bs": 0.07, "basekey": "blk"})
			var gx := float(q[0]) * m * (HX - 0.385)
			k.bx("gilt", minf(gx, gx + float(q[0]) * m * 0.012), 1.2, za - s - 0.025, maxf(gx, gx + float(q[0]) * m * 0.012), AUD_EAVE - 2.3, za - s + 0.025, 0.0, "tb")
	k.sweep("blk", PackedVector2Array([Vector2(-HX, za), Vector2(-1.75, za)]), Kit.prof_skirt(0.45, 0.08), 0.0, {"at": Vector2(0, -16)})
	k.sweep("blk", PackedVector2Array([Vector2(1.75, za), Vector2(HX, za)]), Kit.prof_skirt(0.45, 0.08), 0.0, {"at": Vector2(0, -16)})
	k.sweep("blk", PackedVector2Array([Vector2(-HX, zb), Vector2(-1.75, zb)]), Kit.prof_skirt(0.45, 0.08), 0.0, {"at": Vector2(0, -16)})
	k.sweep("blk", PackedVector2Array([Vector2(1.75, zb), Vector2(HX, zb)]), Kit.prof_skirt(0.45, 0.08), 0.0, {"at": Vector2(0, -16)})
	# the vault: five steps in, a gilt line on the lip of each
	var r := Plan.rect(-HX, zb, HX, za)
	k.sweep("cream", r, Kit.prof_coffer(5, 0.72, 0.42), AUD_EAVE, {"closed": true, "at": Vector2(0, -16.5)})
	k.lips("gilt", r, 5, 0.72, 0.42, AUD_EAVE, 0.045, 0.012, {"closed": true, "at": Vector2(0, -16.5)})
	k.flat("neph", Plan.rect(-HX + 3.6, zb + 3.6, HX - 3.6, za - 3.6), AUD_EAVE + 2.1, false)
	for zz: float in [-12.4, -20.6]:
		k.put(Parts.pendant(k, 5.6, 0.66, _g(c, 1)), k.at(Vector3(0, AUD_EAVE + 2.1, zz)))
	# the petitioner's side: two banners, two lamps, a stand for the paper and a place to kneel
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(s * 3.25, 10.6, za - 0.16), PI))
		Parts.banner(k, 1.5, 5.6)
		k.pop()
		k.put(Parts.lamp(k, _g(c, 1), 2.9), k.at(Vector3(s * 4.15, 0, -15.3)))
	k.bx("rug", -1.0, 0.0, -14.9, 1.0, 0.018, -9.0, 0.0, "b")
	k.bx("dam", -0.48, 0.018, -13.55, 0.48, 0.14, -12.95, 0.05, "b")
	_piece(c, "eternian_court_petition_stand", Vector3(0, 0, -15.0), 0.0, Vector3(0.9, 1.11, 0.88))
	# the Heir's side: a chair of state on its step, and in it a robe (or, where nobody has kept up appearances, not even that). Nobody is in the robe. The lamp that makes a giant of it stands on
	# the floor behind (three and four tenths times as far from the stone as it is from the chair)
	k.bx("rug", -1.75, 0.0, -20.3, 1.75, 0.018, -17.5, 0.0, "b")
	k.sb("blk", -0.92, 0.0, GIANT_Z - 0.52, 0.92, 0.065, GIANT_Z + 0.62, 0.012, "b")
	k.sb("brz", -0.82, 0.065, GIANT_Z - 0.44, 0.82, 0.13, GIANT_Z + 0.50, 0.010, "b")
	k.sol_box(-0.72, 0.13, GIANT_Z - 0.38, 0.72, 2.2, GIANT_Z + 0.40)
	var g := Kit.new()
	if held:
		Parts.empty_chair(g, GIANT_H)
		_sheet(c, Vector3(0, 0.13, GIANT_Z), 0.0, Vector3(1.36, 1.88, 0.80))
	else:
		Parts.giant(g, GIANT_H, {"cloth": "dam", "sash": "silk.w"})
	z.call("mover", "Robe", g, k.at(Vector3(0, 0.13, GIANT_Z)))
	_piece(c, "et_court_talking_head_niche", Vector3(3.0, 0, -24.02), 0.0, Vector3(1.22, 2.36, 0.54))
	_piece(c, "et_court_anker_horologium", Vector3(-3.0, 0, -24.02), 0.0, Vector3(1.16, 2.28, 0.57))
	# a small table at the chair's hand: the tea is for one
	k.push(k.at(Vector3(m * 1.42, 0, -19.5)))
	k.prism("blk", Plan.hexagon(0.27), 0.018, 0.06)
	k.prism("brz", Kit.cruci(0.05, 0.05, 2, 0.014), 0.06, 0.56, {"top": false})
	k.prism("wood", Plan.hexagon(0.33), 0.56, 0.60, {"bot": true})
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.05, 0.60, 0.03)))
	k.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.024, 0.0), Vector2(0.043, 0.058), Vector2(0.038, 0.058), Vector2(0.019, 0.010), Vector2(0.0, 0.010)]), 14)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.3, 0.6)
	k.pop()
	if c["held"]:
		_sheet(c, Vector3(m * 1.42, 0, -19.5), 0.0, Vector3(0.66, 0.68, 0.66))
	if not held:
		z.call("bronze", "HeadsDoor", k.at(Vector3(0, 0, -25.0)), 2.4, 4.4, _leaves(c, -25.0))


## THE WAY ON, IN THE HELD SUITE: tied shut. A ribbon of silk through the two handles for every year, the first of them gone the colour of
## tea, the last one white; and under the door, and in the lock, light
static func _tied(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var zz := -25.0
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(s * 1.2, 0.016, zz)))
		Parts.leaf(k, 1.197, 4.38, "brz", s > 0.0)
		k.pop()
	k.sol_box(-1.25, 0.0, zz - 0.07, 1.25, 4.4, zz + 0.07)
	k.bx("g.lamp", -1.19, 0.002, zz - 0.02, 1.19, 0.013, zz + 0.01, 0.0, "tb")
	# the lock
	k.bx("brass", 0.135, 0.98, zz + 0.06, 0.225, 1.20, zz + 0.066, 0.002, "n")
	k.lathe_z("g.lamp", Vector3(0.18, 1.105, zz + 0.0665), 0.0085, 0.0006, 14)
	k.bx("g.lamp", 0.1765, 1.066, zz + 0.0665, 0.1835, 1.10, zz + 0.0672, 0.0, "n")
	var g := RandomNumberGenerator.new()
	g.seed = 4015
	for j in 11:
		var key: String = ["rib.0", "rib.0", "rib.0", "rib.1", "rib.1", "rib.1", "rib.2", "rib.2", "rib.2", "rib.2", "rib.3"][j]
		var y := 1.44 + 0.066 * j
		var zf := zz + 0.137 + 0.003 * (j % 2)
		k.bx(key, -0.098, y - 0.014, zf - 0.0015, 0.098, y + 0.014, zf + 0.0015, 0.0, "")
		for s: float in [-1.0, 1.0]:
			k.bx(key, minf(s * 0.095, s * 0.098), y - 0.014, zz + 0.055, maxf(s * 0.095, s * 0.098), y + 0.014, zf, 0.0, "tbn")
		var kx := g.randf_range(-0.035, 0.035)
		k.ball(key, Vector3(kx, y, zf + 0.008), 0.017, 10, 0.75)
		for s: float in [-1.0, 1.0]:      # its two ends
			var L := g.randf_range(0.50, 0.92)
			var lean := s * g.randf_range(0.03, 0.10)
			var ph := g.randf() * TAU
			var rows: Array = []
			for i in 13:
				var t := i / 12.0
				var tw := (0.35 + 0.65 * t) * sin(ph + t * 4.2)
				var w := 0.0145
				var at := Vector3(kx + lean * (1.0 - pow(1.0 - t, 2.0)) + 0.010 * sin(ph + t * 7.0), y - L * t + (0.012 if t == 0.0 else 0.0), zf + 0.014 + 0.018 * sin(PI * minf(t * 3.0, 1.0)) + 0.003 * j * 0.4 + 0.008 * sin(ph * 2.0 + t * 5.0))
				var side := Vector3(cos(tw), 0.0, sin(tw)) * w
				var cut := 0.016 if i == 12 else 0.0       # (cut on the slant)
				rows.append(PackedVector3Array([at - side + Vector3(0, cut, 0), at + side]))
			k.sheet(key, rows, false, -1.0, true)
		# a disc of black glass over the knot, pressed with a face too small to see
		k.lathe_z("obs", Vector3(kx, y, zf + 0.020), 0.0135, 0.004, 14)


# ------------------------------------------------------------------ the screen: five leaves of onyx on pivots
static func _screen(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var z: Node3D = c["z"]
	var held: bool = c["held"]
	k.bx("blk", -3.95, 0.0, SCREEN - 0.46, 3.95, 0.09, SCREEN + 0.46, 0.012, "b")
	k.bx("blk", -3.85, 0.09, SCREEN - 0.34, 3.85, 0.18, SCREEN + 0.34, 0.012, "b")
	var ramp := PackedVector3Array()      # (two low steps up to the sill, a ramp to the feet)
	for q: Array in [[0.70, 0.0], [0.34, 0.18]]:
		for x: float in [-3.95, 3.95]:
			for e: float in [-1.0, 1.0]:
				ramp.append(Vector3(x, q[1], SCREEN + e * float(q[0])))
	k.sol_hull(ramp)
	for s: float in [-1.0, 1.0]:
		for q: Array in [[3.5, 3.80, 0.20], [3.62, 3.74, 0.27]]:
			k.bx("brz", minf(s * float(q[0]), s * float(q[1])), 0.18, SCREEN - float(q[2]), maxf(s * float(q[0]), s * float(q[1])), 8.68, SCREEN + float(q[2]), 0.012, "b")
		k.bx("gilt", s * 3.68 - 0.02, 0.5, SCREEN - 0.278, s * 3.68 + 0.02, 8.4, SCREEN + 0.278, 0.0, "tbew")
		k.sol_box(s * 3.65 - 0.17, 0.0, SCREEN - 0.25, s * 3.65 + 0.17, 8.7, SCREEN + 0.25)
	for q: Array in [[4.05, 8.62, 8.86, 0.24], [3.2, 8.86, 9.12, 0.20], [2.2, 9.12, 9.38, 0.16], [1.15, 9.38, 9.72, 0.12]]:
		k.bx("brz", -float(q[0]), q[1], SCREEN - float(q[3]), float(q[0]), q[2], SCREEN + float(q[3]), 0.012, "")
		k.bx("gilt", -float(q[0]) + 0.05, float(q[1]) + 0.05, SCREEN - float(q[3]) - 0.006, float(q[0]) - 0.05, float(q[1]) + 0.08, SCREEN + float(q[3]) + 0.006, 0.0, "tbew")
	k.push(k.at(Vector3(0, 9.95, SCREEN + 0.02)))
	Parts.face(k, "gilt", 0.24, 0.24, 20, 28)
	k.pop()
	k.push(k.at(Vector3(0, 9.95, SCREEN - 0.02), PI))
	Parts.face(k, "gilt", 0.24, 0.24, 20, 28)
	k.pop()
	var leaves: Array = []
	for j in 5:
		var q := Kit.new()
		var w := 0.70
		for s: float in [-1.0, 1.0]:
			q.bx("brz", s * (w - 0.030) - 0.030, 0.0, -0.055, s * (w - 0.030) + 0.030, 8.40, 0.055, 0.006)
		for y: float in [0.0, 2.80, 5.60, 8.34]:
			q.bx("brz", -w + 0.06, y, -0.05, w - 0.06, y + 0.06, 0.05, 0.0, "ew")
		var f0 := Vector2(j / 5.0, (j + 1) / 5.0)
		var f1 := Vector2((4 - j) / 5.0, (5 - j) / 5.0)
		q.panel("onyx.held" if held else "onyx.kept", Vector3(-w, 0.0, 0.03), Vector3(w, 0.0, 0.03), Vector3(w, 8.4, 0.03), Vector3(-w, 8.4, 0.03), Vector3.BACK, f0)
		q.panel("onyx.hback" if held else "onyx.kback", Vector3(w, 0.0, -0.03), Vector3(-w, 0.0, -0.03), Vector3(-w, 8.4, -0.03), Vector3(w, 8.4, -0.03), Vector3.FORWARD, f1)
		q.sol_box(-w, 0.0, -0.05, w, 8.4, 0.05)
		var n: Node3D = z.call("mover", "Leaf%d" % j, q, k.at(Vector3(-2.8 + 1.4 * j, 0.20, SCREEN), PI * 0.5 if held else 0.0), true)
		leaves.append(n)
	c["leaves"] = leaves
	# where each leaf stands (0 shut, 1 on edge to one), and the pair that gives when it is pushed: from either side, while one is near
	c["turn"] = [1.0, 1.0, 1.0, 1.0, 1.0] if held else [0.0, 0.0, 0.0, 0.0, 0.0]
	var m: float = c["m"]
	var pair: Array = [0, 1] if m > 0.0 else [3, 4]
	var gx := -2.1 * m
	var host: Node = z.get("host")
	var push := {"on": false, "k": 0.0}
	c["push"] = push
	z.set_meta("push", push)
	z.call("tick", func(dt: float) -> void:
		var v: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		if absf(v.z - SCREEN) > 5.0 or absf(v.y) > 3.0:
			push["on"] = false
		push["k"] = move_toward(float(push["k"]), 1.0 if push["on"] else 0.0, dt / 1.8)
		for j in 5:
			var open: float = c["turn"][j]
			if j in pair:
				open = maxf(open, smoothstep(0.0, 1.0, float(push["k"])))
			(leaves[j] as Node3D).rotation.y = PI * 0.5 * open)
	z.call("use", Vector3(gx, 1.3, SCREEN), "Push the screen", func(_c: Dictionary) -> bool:
		if not push["on"]:
			push["on"] = true
			host.call("sound", "door", (z as Node3D).transform * Vector3(gx, 1.5, SCREEN), 0.8)
		return true, {"sub": "It is on pivots. Nobody has been told that they may not", "reach": 2.3, "until": func() -> bool: return bool(push["on"]) or float(c["turn"][pair[0]]) > 0.8})
	# what throws the giant: a flame in a dish of brass, on the floor, with a leaf of brass behind it
	k.push(k.at(Vector3(0, 0, GIANT_Z - 1.15)))
	k.prism("blk", Plan.hexagon(0.24), 0.0, 0.03)
	k.lathe("brass", PackedVector2Array([Vector2(0.0, 0.03), Vector2(0.06, 0.03), Vector2(0.10, 0.045), Vector2(0.145, 0.078), Vector2(0.138, 0.080), Vector2(0.09, 0.052), Vector2(0.0, 0.045)]), 28)
	k.lathe("g.h1" if held else "g.lamp", PackedVector2Array([Vector2(0.0, 0.066), Vector2(0.013, 0.080), Vector2(0.015, 0.098), Vector2(0.008, 0.122), Vector2(0.0, 0.140)]), 12)
	var leaf: Array = []
	for j in 7:
		var row := PackedVector3Array()
		for i in 15:
			var a := lerpf(-1.15, 1.15, i / 14.0)
			row.append(Vector3(sin(a) * 0.20, 0.03 + 0.30 * j / 6.0 * (1.0 - 0.28 * a * a), -cos(a) * 0.20))
		leaf.append(row)
	k.sheet("gilt", leaf, false, 1.0, true)
	k.pop()
	k.sol_cyl(Vector3(0, 0, GIANT_Z - 1.20), 0.26, 0.4)


# ------------------------------------------------------------------ 3. the gallery of heads
static func _heads(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var za := -25.5
	var zb := -36.0
	var w := 2.2
	k.flat("f.black", Plan.rect(-w, zb - 0.9, w, za + 0.5), 0.0)
	k.bx("rug", -0.62, 0.0, zb + 0.2, 0.62, 0.016, za - 0.2, 0.0, "b")
	var door := {"s": w, "w": 2.4, "y": 0.0, "h": 4.4}
	for zz: float in [za, zb]:
		k.wall("blk", Vector2(-w, zz), Vector2(w, zz), 0.5 if zz == za else 0.81, 0.0, 5.0, [door], {"at": Vector2(0, -30), "orders": 2, "od": 0.10, "os": 0.14, "revkey": "blk", "sillkey": "gilt"})
	for s: float in [-1.0, 1.0]:
		var ops: Array = []
		for j in 4:
			var back := "ony.nh" if c["held"] else "ony.nk"
			ops.append({"s": 1.42 + 2.55 * j, "w": 1.45, "y": 1.05, "h": 1.75, "head": "step", "n": 3, "rise": 0.36, "fill": back, "fill_d": 0.62, "shut": true})
			# (with its two orders it has to end under the ceiling's first step, or one looks out over it)
			ops.append({"s": 1.42 + 2.55 * j, "w": 1.0, "y": 3.32, "h": 1.33, "head": "step", "n": 3, "rise": 0.32, "fill": back, "fill_d": 0.52, "shut": true})
		k.wall("blk", Vector2(s * w, za), Vector2(s * w, zb), 0.8, 0.0, 5.0, ops, {"at": Vector2(0, -30), "orders": 2, "od": 0.09, "os": 0.13, "revkey": "blk", "sillkey": "brz"})
		for j in 4:
			var zz := za - 1.42 - 2.55 * j
			for y: float in [3.10, 4.93]:
				k.put(Parts.piclamp(k, 0.46, 0.44, _g(c, 2)), k.at(Vector3(s * w, y, zz), -s * PI * 0.5))
			var last := j == 3 and s * m > 0.0
			var key: String = ["hd.b", "hd.c", "hd.w", "hd.k"][(j + (1 if s > 0.0 else 0)) % 4]
			# (each a little turned to whoever comes in: from the side a head is only a shape on a shelf)
			k.put(Parts.bust(k, key, last, (j * 3 + (1 if s > 0.0 else 0)) % 4), k.at(Vector3(s * (w + 0.21), 1.05, zz), -s * (PI * 0.5 - 0.74)))
			k.put(Parts.bust(k, ["hd.w", "hd.b", "hd.k", "hd.c"][(j + (2 if s > 0.0 else 0)) % 4], false, (j + (3 if s > 0.0 else 1)) % 4), k.at(Vector3(s * (w + 0.22), 3.32, zz), -s * (PI * 0.5 - 0.74)) * Transform3D(Basis.from_scale(Vector3.ONE * 0.9), Vector3.ZERO))
			var gl := _g(c, 2) if not last else "g.warm"
			for y: float in [1.055, 3.325]:
				k.bx(gl if y < 2.0 else _g(c, 2), minf(s * (w + 0.09), s * (w + 0.13)), y, zz - 0.42, maxf(s * (w + 0.09), s * (w + 0.13)), y + 0.02, zz + 0.42, 0.0, "b")
			# a name no longer than a hand, in the State's own letters, under each
			k.bx("gilt", minf(s * w, s * (w - 0.012)), 0.80, zz - 0.36, maxf(s * w, s * (w - 0.012)), 0.93, zz + 0.36, 0.0, "e" if s > 0.0 else "w")
	k.sweep("gilt", PackedVector2Array([Vector2(-w, za), Vector2(-w, zb)]), PackedVector2Array([Vector2(0, 0), Vector2(0.03, 0), Vector2(0.03, 0.03), Vector2(0, 0.03)]), 3.02, {"at": Vector2(0, -30)})
	k.sweep("gilt", PackedVector2Array([Vector2(w, za), Vector2(w, zb)]), PackedVector2Array([Vector2(0, 0), Vector2(0.03, 0), Vector2(0.03, 0.03), Vector2(0, 0.03)]), 3.02, {"at": Vector2(0, -30)})
	# and over the names, the length of the wall, a nosing, and in that the lamp they are read by; along the foot a line of gold, or a black
	# wall runs down into a black floor and there is no telling where
	for s: float in [-1.0, 1.0]:
		k.bx("gilt", minf(s * w, s * (w - 0.010)), 0.16, zb + 0.02, maxf(s * w, s * (w - 0.010)), 0.18, za - 0.02, 0.0, "e" if s > 0.0 else "w")
		k.bx("brz", minf(s * w, s * (w - 0.055)), 0.965, zb + 0.10, maxf(s * w, s * (w - 0.055)), 1.0, za - 0.10, 0.006, "e" if s > 0.0 else "w")
		k.bx(_g(c, 2), minf(s * (w - 0.012), s * (w - 0.040)), 0.9605, zb + 0.14, maxf(s * (w - 0.012), s * (w - 0.040)), 0.9660, za - 0.14, 0.0, "tnsew")      # (from above, its edge was a dotted line)
	var r := Plan.rect(-w, zb, w, za)
	k.sweep("cream", r, Kit.prof_coffer(4, 0.36, 0.25), 5.0, {"closed": true})
	k.lips("gilt", r, 4, 0.36, 0.25, 5.0, 0.022, 0.006, {"closed": true})
	k.flat("gilt", Plan.rect(-w + 1.44, zb + 1.44, w - 1.44, za - 1.44), 6.0, false)
	z.call("bronze", "VisorDoor", k.at(Vector3(0, 0, -36.81)), 2.4, 4.4, _leaves(c, -36.8))


# ------------------------------------------------------------------ 4. the visor room
static func _visor(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var z: Node3D = c["z"]
	var held: bool = c["held"]
	var hx := Plan.hexagon(4.6, 0.0, VC)
	var al := "alab.held" if held else "alab.kept"
	k.flat("f.black", Plan.hexagon(4.75, 0.0, VC), 0.0)
	k.band("gilt", Plan.hexagon(2.35, 0.0, VC), Plan.hexagon(2.27, 0.0, VC), 0.004)
	k.band("gilt", Plan.hexagon(3.75, 0.0, VC), Plan.hexagon(3.70, 0.0, VC), 0.004)
	for j in 6:
		var a := hx[j]
		var b := hx[(j + 1) % 6]
		var mid := (a + b) * 0.5
		var n := (VC - mid).normalized()
		if j == 1 or j == 4:
			k.wall("cream", a, b, 0.81 if j == 1 else 0.71, 0.0, 5.9, [{"s": 2.3, "w": 2.4, "y": 0.0, "h": 4.4}], {"at": VC, "orders": 2, "od": 0.10, "os": 0.14, "revkey": "cream", "sillkey": "gilt"})
			continue
		# a wall of alabaster with a lamp behind it, in a bronze grid; a case in front of it
		k.wall("cream", a, b, 0.7, 0.0, 5.9, [{"s": 2.3, "w": 3.4, "y": 0.45, "h": 5.0, "head": "step", "n": 3, "rise": 0.9, "shut": true, "fill": al, "fill_d": 0.34}], {"at": VC, "orders": 1, "od": 0.10, "os": 0.12, "revkey": "cream", "sillkey": "gilt"})
		k.push(Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x - n.x * 0.26, 0, mid.y - n.y * 0.26)))
		Parts.tracery(k, "brz", {"s": 0.0, "w": 3.4, "y": 0.45, "h": 5.0, "head": "step", "n": 3, "rise": 0.9}, 4, 1.0, 0.04, 0.05)
		k.pop()
		# before it, on a rod each, two visors: round the room, one for every birthday, as high as the eyes were that it was made for
		for q in 2:
			var y: int = int({2: 0, 3: 2, 5: 4, 0: 6}[j]) + q
			var out := Vector2(n.y, -n.x) * ((q - 0.5) * 1.45)
			k.push(k.at(Vector3(mid.x + n.x * 1.08 + out.x, 0, mid.y + n.y * 1.08 + out.y), atan2(n.x, n.y)))
			_birthday(k, y)
			k.pop()
	for j in 6:       # a pier in each corner
		var p := VC + (hx[j] - VC) * 0.965
		k.prism("cream", Kit.scaled(Plan.hexagon(0.42, 0.0, p), 1.0, p), 0.0, 5.9, {"top": false})
		k.prism("blk", Plan.hexagon(0.50, 0.0, p), 0.0, 0.40)
		k.prism("gilt", Plan.hexagon(0.45, 0.0, p), 5.3, 5.36, {"bot": true})
		k.sol_cyl(Vector3(p.x, 0, p.y), 0.48, 0.40)
		k.sol_cyl(Vector3(p.x, 0, p.y), 0.40, 5.0)
	# the ceiling closes in five hexagons on a round eye
	var y := 5.9
	for q in 5:
		var r0 := 4.6 - 0.68 * q
		var r1 := r0 - 0.68
		k.band("cream", Plan.hexagon(r0, 0.0, VC), Plan.hexagon(r1, 0.0, VC), y, false)
		var e := Plan.hexagon(r1, 0.0, VC)
		for j in 6:
			var a := e[j]
			var b := e[(j + 1) % 6]
			var n := (VC - (a + b) * 0.5).normalized()
			k.quad("cream", Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + 0.40, b.y), Vector3(a.x, y + 0.40, a.y), Vector3(n.x, 0, n.y))
			k.quad("gilt", Vector3(a.x + n.x * 0.004, y, a.y + n.y * 0.004), Vector3(b.x + n.x * 0.004, y, b.y + n.y * 0.004), Vector3(b.x + n.x * 0.004, y + 0.035, b.y + n.y * 0.004), Vector3(a.x + n.x * 0.004, y + 0.035, a.y + n.y * 0.004), Vector3(n.x, 0, n.y))
		y += 0.40
	k.flat("g.day", Plan.hexagon(1.22, 0.0, VC), y, false)
	# in the middle, three steps, a stand, the visor; over it the halo on its wires
	k.push(Transform3D(Basis.IDENTITY, Vector3(VC.x, 0, VC.y)))
	for q in 3:
		k.prism("blk", Plan.hexagon(1.30 - 0.30 * q), 0.13 * q, 0.13 * (q + 1))
		k.prism("gilt", Plan.hexagon(1.304 - 0.30 * q), 0.13 * (q + 1) - 0.024, 0.13 * (q + 1) - 0.004, {"bot": true})
		k.sol_cyl(Vector3(0, 0.13 * q, 0), 1.18 - 0.28 * q, 0.13)
	# (somebody nine years old, on the third step, looks a grown person in the eye. That is what the steps are for)
	k.prism("brz", Kit.cruci(0.10, 0.10, 3, 0.022), 0.39, 1.39, {"top": false})
	k.prism("gilt", Plan.hexagon(0.19), 1.39, 1.42, {"bot": true})
	k.sol_cyl(Vector3(0, 0.39, 0), 0.22, 1.3)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.61, 0)))
	_the_visor(k)
	k.pop()
	var ring := PackedVector3Array()
	for j in 49:
		var a := TAU * j / 48.0
		ring.append(Vector3(cos(a) * 0.92, 3.35, sin(a) * 0.92))
	k.tube("gilt", ring, 0.022, 8)
	for j in 12:
		var a := TAU * j / 12.0
		k.push(Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.92, 3.35, sin(a) * 0.92)))
		k.lathe("brass", PackedVector2Array([Vector2(0.026, 0.0), Vector2(0.030, 0.05), Vector2(0.018, 0.06)]), 8)
		k.ball(_g(c, 3), Vector3(0, 0.085, 0), 0.026, 10, 1.4)
		k.pop()
		if j % 4 == 0:
			k.tube("brass", PackedVector3Array([Vector3(cos(a) * 0.92, 3.37, sin(a) * 0.92), Vector3(cos(a) * 0.35, 7.9, sin(a) * 0.35)]), 0.004, 4)
	k.pop()
	if held:
		_sheet(c, Vector3(VC.x, 0.39, VC.y), 0.0, Vector3(0.62, 1.25, 0.62))
	z.call("bronze", "LibraryDoor", k.at(Vector3(0, 0, -46.29)), 2.4, 4.4, _leaves(c, -46.3))


## year y of eight: a foot of black stone, a rod, two arms to the temples, and between them the glass. +z is the way it looks
static func _birthday(k: Kit, y: int) -> void:
	var eye := lerpf(0.72, 1.24, y / 7.0)
	var s := lerpf(0.74, 0.94, y / 7.0)
	k.lathe("blk", PackedVector2Array([Vector2(0.150, 0.0), Vector2(0.150, 0.030), Vector2(0.142, 0.040), Vector2(0.060, 0.046), Vector2(0.0, 0.048)]), 28)
	k.lathe("gilt", PackedVector2Array([Vector2(0.153, 0.012), Vector2(0.153, 0.020), Vector2(0.149, 0.020)]), 28)
	k.sol_cyl(Vector3.ZERO, 0.13, eye + 0.06)
	var back := -0.060 * s
	k.tube("brass", PackedVector3Array([Vector3(0, 0.04, back), Vector3(0, eye - 0.055, back)]), 0.0065, 8)
	k.ball("brass", Vector3(0, eye - 0.055, back), 0.013, 10)
	k.push(Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3(0, eye, 0)))
	var top := PackedVector3Array()
	var bot := PackedVector3Array()
	for j in 29:
		var a := deg_to_rad(-104.0 + 208.0 * j / 28.0)
		var h := 0.058 - 0.026 * pow(absf(a) / 1.82, 2.0)
		top.append(Vector3(sin(a) * 0.142, h, cos(a) * 0.165))
		bot.append(Vector3(sin(a) * 0.142, -h, cos(a) * 0.165))
	k.sheet("vis.%d" % y, [bot, top], false, 1.0)
	k.tube("gilt", top, 0.0046, 6, true)
	k.tube("gilt", bot, 0.0046, 6, true)
	for q: float in [-1.0, 1.0]:      # (the arms: from behind the head's place out to the two ends of the band)
		var e := Vector3(q * sin(deg_to_rad(104.0)) * 0.142, 0, cos(deg_to_rad(104.0)) * 0.165)
		k.tube("gilt", PackedVector3Array([e + Vector3(0, 0.032, 0), e - Vector3(0, 0.032, 0)]), 0.0052, 6, true)
		k.tube("brass", Kit.bend(PackedVector3Array([Vector3(0, -0.055 / s, back / s), Vector3(q * 0.075, -0.045, -0.058), Vector3(q * 0.128, -0.012, -0.050), e]), 0.02, 3), 0.0040, 6)
	k.pop()


## a band of smoked glass in gold, eyes shut in it: its middle at the origin, +z its face
static func _the_visor(k: Kit) -> void:
	var top := PackedVector3Array()
	var bot := PackedVector3Array()
	var t2 := PackedVector3Array()
	for j in 25:
		var a := deg_to_rad(-104.0 + 208.0 * j / 24.0)
		var h := 0.052 - 0.024 * pow(absf(a) / 1.82, 2.0)
		top.append(Vector3(sin(a) * 0.142, h, cos(a) * 0.165))
		bot.append(Vector3(sin(a) * 0.142, -h, cos(a) * 0.165))
		t2.append(Vector3(sin(a) * 0.146, 0.0, cos(a) * 0.169))
	k.sheet("obs", [bot, top], false, 1.0, true)
	k.tube("gilt", top, 0.0058, 6, true)
	k.tube("gilt", bot, 0.0058, 6, true)
	k.tube("gilt", t2, 0.0032, 5, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.10, 0)))
	k.lathe("brz", PackedVector2Array([Vector2(0.0, -0.09), Vector2(0.05, -0.09), Vector2(0.03, -0.05), Vector2(0.045, 0.02), Vector2(0.085, 0.07), Vector2(0.095, 0.16), Vector2(0.06, 0.24), Vector2(0.0, 0.27)]), 20)
	k.pop()


# ------------------------------------------------------------------ 5. the library
static func _library(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var za := -47.0
	var zb := -58.5
	k.flat("f.pale", Plan.rect(-HX, zb, HX, za + 0.8), 0.0)
	k.bx("rug", -2.3, 0.0, -56.6, 2.3, 0.018, -48.9, 0.0, "b")
	k.wall("wood", Vector2(-HX, za), Vector2(HX, za), 0.71, 0.0, 8.2, [{"s": 5.0, "w": 2.4, "y": 0.0, "h": 4.4}], {"at": Vector2(0, -52), "orders": 2, "od": 0.10, "os": 0.15, "revkey": "wood", "sillkey": "brz"})
	k.wall("wood", Vector2(-HX, zb), Vector2(HX, zb), 1.6, 0.0, 8.2, [{"s": 5.0, "w": 2.7, "y": 0.0, "h": 6.6, "head": "step", "n": 4, "rise": 1.3, "fill": "neph", "fill_d": 1.35, "metres": true, "nosill": true}], {"at": Vector2(0, -52), "orders": 3, "od": 0.13, "os": 0.17, "revkey": "gilt", "sillkey": "brz"})
	k.flat("blk", Plan.rect(-1.90, zb - 1.50, 1.90, zb), 0.0)      # (the floor goes on into the niche: either side of the plinth one saw the sky)
	k.flat("f.pale", _rect(c, -6.32, -48.60, -HX, -47.40), 0.0)
	var lo: Array = []
	for j in [5, 6, 7]:
		lo.append(_op(LANCETS[j], za))
	_wall(c, "wood", HX, za, zb, TW, 0.0, 8.2, lo, {"orders": 2, "od": 0.14, "os": 0.17, "revkey": "cream", "sillkey": "cal"})
	_wall(c, "wood", -HX, za, zb, 1.3, 0.0, 8.2, [{"s": 1.0, "w": 1.0, "y": 0.0, "h": 2.3, "nosill": true}], {"revkey": "wood", "sillkey": "brz"})
	# two storeys of shelves down the inner side and a gallery between, a winding stair at its end
	# (bound books. As high as somebody of nine can reach they have been read to pieces; above that line not one has been opened)
	for q: Array in [[-50.25, 3.0], [-53.30, 3.0], [-56.10, 2.5]]:
		Parts.bookcase(k, _at(c, -HX, 0.0, q[0], 1.0), q[1], 4.1, int(-float(q[0])), 1.40)
	for j in 3:
		Parts.bookcase(k, _at(c, -HX, 4.5, -49.0 - 3.05 * j, 1.0), 3.0, 3.3, 4 + j)
	_b(c, "wood", -HX, 4.22, -57.6, -3.75, 4.44, za, 0.0, "w")
	_b(c, "brz", -3.77, 4.18, -57.6, -3.72, 4.47, za, 0.0, "w")
	_s(c, -HX, 4.2, -57.6, -3.75, 4.44, za)
	k.quad("rug", Vector3(-m * 4.48, 4.446, -57.4), Vector3(-m * 3.85, 4.446, -57.4), Vector3(-m * 3.85, 4.446, -47.1), Vector3(-m * 4.48, 4.446, -47.1), Vector3.UP)
	Parts.rails(k, Vector2(-m * 3.80, -47.05), Vector2(-m * 3.80, -55.7), 4.44, 1.73, "brz")
	for zz: float in [-48.74, -51.78, -54.75]:       # brackets under it
		for q in 3:
			_b(c, "wood", -HX, 4.22 - 0.16 * (q + 1), zz - 0.05, -4.05 - 0.26 * q, 4.22 - 0.16 * q, zz + 0.05, 0.0, "wt")
	var sc := Vector2(-m * 2.85, -57.05)
	k.helix("brz", sc, 0.07, 0.95, 0.0, PI if m > 0.0 else 0.0, -m * TAU * 0.98 / 20.0, 4.44 / 20.0, 20, {"thick": 0.045, "nose": "brass", "per": 2})
	k.push(k.at(Vector3(sc.x, 0, sc.y)))
	k.lathe("brz", PackedVector2Array([Vector2(0.08, 0.0), Vector2(0.075, 5.3), Vector2(0.0, 5.42)]), 12)
	k.sol_cyl(Vector3.ZERO, 0.09, 5.4)
	k.pop()
	# shelves between the lancets, and either side of the figure
	for zz: float in [-48.05, -51.15, -54.35, -57.35]:
		Parts.bookcase(k, _at(c, HX, 0.0, zz, -1.0), 1.36, 4.1, 8 + int(absf(zz)) % 5, 1.40)
	for x: float in [-2.55, 2.75]:
		if x * m > 0.0:
			Parts.bookcase(k, k.at(Vector3(signf(x) * 3.1, 0, zb)), 1.9, 5.4, 20)
	_nest(c)
	# the ceiling: a timber coffer, two bowls of light
	var r := Plan.rect(-HX, zb, HX, za)
	k.sweep("wood", r, Kit.prof_coffer(2, 0.55, 0.40), 8.2, {"closed": true})
	k.lips("gilt", r, 2, 0.55, 0.40, 8.2, 0.032, 0.009, {"closed": true})
	k.flat("wood", Plan.rect(-HX + 1.1, zb + 1.1, HX - 1.1, za - 1.1), 9.0, false)
	for j in 5:
		var zz := za - 1.1 - 1.55 * (j + 1)
		k.bx("wood", -HX + 1.1, 8.76, zz - 0.09, HX - 1.1, 9.0, zz + 0.09, 0.0, "tew")
	for zz: float in [-49.3, -56.2]:
		k.put(Parts.bowl(k, 2.6, 0.46), k.at(Vector3(0.55 * m, 9.0, zz)))
	k.put(Parts.bar(k, 6.95, 2.0, _g(c, 4)), k.at(Vector3(0.55 * m, 9.0, -52.6)))      # (a green shade the length of the table)
	# the table, and on it the Sanctum: a hand to a hundred metres, one window lit
	k.push(k.at(Vector3(0.55 * m, 0, -52.6)))
	k.bx("wood", -0.95, 0.70, -1.75, 0.95, 0.79, 1.75, 0.02)
	k.bx("gilt", -0.955, 0.735, -1.755, 0.955, 0.75, 1.755, 0.0, "tb")
	for q: Array in [[-0.62, -1.2], [0.62, -1.2], [-0.62, 1.2], [0.62, 1.2]]:
		k.prism("wood", Kit.cruci(0.10, 0.10, 3, 0.022, Vector2(q[0], q[1])), 0.018, 0.70, {"top": false})
	k.sol_box(-0.95, 0.0, -1.75, 0.95, 0.79, 1.75)
	_model(c, Vector3(0, 0.79, -0.35), 1.0 / 640.0)
	k.put(Parts.desk_lamp(k), k.at(Vector3(0.0, 0.79, 1.45)))
	k.push(Transform3D(Basis(Vector3.UP, 0.18), Vector3(0.15, 0.792, 1.05)))
	k.bx("parch", -0.15, 0.0, -0.21, 0.15, 0.004, 0.21, 0.0, "bt")
	k.panel("page.l", Vector3(-0.15, 0.004, 0.21), Vector3(0.15, 0.004, 0.21), Vector3(0.15, 0.004, -0.21), Vector3(-0.15, 0.004, -0.21), Vector3.UP)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 1.2), Vector3(-0.42, 0.82, 1.15)))      # the capsule it came in, unopened
	k.tube("brass", PackedVector3Array([Vector3(-0.13, 0, 0), Vector3(0.13, 0, 0)]), 0.030, 12, true)
	k.tube("velv", PackedVector3Array([Vector3(-0.145, 0, 0), Vector3(-0.115, 0, 0)]), 0.036, 12, true)
	k.tube("velv", PackedVector3Array([Vector3(0.115, 0, 0), Vector3(0.145, 0, 0)]), 0.036, 12, true)
	k.pop()
	k.pop()
	if c["held"]:
		_sheet(c, Vector3(0.55 * m, 0, -52.6), 0.0, Vector3(1.95, 1.34, 3.55))
	for q: Array in [[0.55, -50.2, PI], [0.55, -55.05, 0.0]]:
		_piece(c, "et_court_censorate_chair", Vector3(q[0], 0.018, q[1]), q[2], Vector3(0.76, 1.34, 0.69))
	# the end of the line: an ancestor, praying, in a green niche with the last of the windows on her
	k.prism("blk", Kit.cruci(1.15, 0.62, 3, 0.10, Vector2(0, zb - 0.55)), 0.0, 0.42)
	k.prism("gilt", Kit.cruci(1.17, 0.64, 3, 0.10, Vector2(0, zb - 0.55)), 0.30, 0.34, {"bot": true})
	k.sol_box(-1.2, 0.0, zb - 1.3, 1.2, 4.0, zb + 0.05)
	z.call("figure", "res://data/statues/eternian/et_statue_orans_gold.glb", Vector3(0, 0.42, zb - 0.62), 0.0, 4.2, {"solid": true, "body": "hd.b", "foot": "blk"})


## one window of the library is deep enough to sit in, and somebody did: a cushion, two pillows, a blanket, what was being read; three
## steps to climb up by; and over it, where the sun is, birds folded out of petitions, on a child's idea of a mobile. They turn, and their
## shadows go over the floor
static func _nest(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var host: Node = z.get("host")
	for j in 3:
		_b(c, "wood", 4.16 + 0.27 * j, 0.0 if j == 0 else 0.25 * j, NEST - 0.31, 4.99, 0.25 * (j + 1), NEST + 0.31, 0.006, "b")
		_b(c, "brass", 4.155 + 0.27 * j, 0.25 * (j + 1) - 0.012, NEST - 0.30, 4.20 + 0.27 * j, 0.25 * (j + 1) + 0.002, NEST + 0.30, 0.0, "b")
	_s(c, 4.16, 0.0, NEST - 0.31, 5.0, 0.75, NEST + 0.31)
	k.push(_at(c, 5.62, 1.0, NEST, -1.0))      # (x along the sill, +z into the room)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.02)))
	_soft(k, "velv", 0.60, 0.46, 0.09, [[0.03, 0.006, 0.0], [0.0, 0.03, 0.0], [0.0, 0.075, 0.0], [0.025, 0.10, 0.0], [0.09, 0.112, 0.0]])
	k.pop()
	for q: Array in [["silk", -0.50, 0.30, 0.10, 0.27, 0.22, 1.10], ["silk.w", -0.34, 0.24, 0.06, 0.24, 0.20, 0.72]]:      # against the jamb
		k.push(Transform3D(Basis(Vector3.BACK, -float(q[6])) * Basis(Vector3.UP, PI * 0.5), Vector3(q[1], q[2], q[3])))
		_soft(k, q[0], q[4], q[5], 0.06, [[0.13, -0.052, 0.0], [0.03, -0.028, 0.0], [0.0, 0.0, 0.0], [0.03, 0.040, 0.0], [0.09, 0.062, 0.0], [0.18, 0.074, 0.0]])
		k.pop()
	# the blanket: thrown off toward the foot, one end over the edge of the sill
	var rows: Array = []
	for i in 25:
		var t := i / 24.0
		var row := PackedVector3Array()
		var zz := lerpf(-0.30, 0.60, minf(t / 0.72, 1.0))
		var drop := maxf(t - 0.72, 0.0) / 0.28 * 0.42
		for j in 31:
			var u := j / 30.0
			var lift := 0.030 * absf(sin(u * 9.4 + t * 3.1)) + 0.016 * sin(u * 23.0 - t * 7.0) + 0.012
			var on := 0.118 if zz < 0.44 else lerpf(0.118, 0.010, clampf((zz - 0.44) / 0.10, 0.0, 1.0))
			var x := 0.06 + u * (0.50 + 0.05 * sin(t * 5.0))
			row.append(Vector3(x, on + lift * (1.0 - clampf(drop * 6.0, 0.0, 1.0)) - drop, zz + (0.012 + lift * 0.7) * clampf(drop * 9.0, 0.0, 1.0)))
		rows.append(row)
	k.sheet("felt", rows, false, -1.0, true)
	# what was being read, face up; and four that were next
	k.push(Transform3D(Basis(Vector3.UP, 0.35), Vector3(-0.10, 0.116, 0.16)))
	k.bx("bk.2", -0.150, 0.0, -0.105, 0.150, 0.005, 0.105, 0.0)
	for s: float in [-1.0, 1.0]:
		var leaf: Array = []
		for r in 2:
			var row := PackedVector3Array()
			for i in 7:
				var u := (6 - i if s < 0.0 else i) / 6.0      # (from the page's own left to its right)
				row.append(Vector3(s * u * 0.143, 0.010 + 0.016 * sin(PI * minf(u * 1.15, 1.0)) * (1.0 - 0.55 * u), -0.099 + 0.198 * r))
			leaf.append(row)
		k.sheet("page.n", leaf, false, -1.0)
	k.pop()
	var yy := 0.108      # (on the cushion, at the glass; and not in it, where they lay for two drafts)
	for q: Array in [["bk.3", 0.27, 0.20, 0.034, 0.2], ["bk.w", 0.24, 0.18, 0.028, -0.15], ["bk.1", 0.22, 0.165, 0.022, 0.4], ["bk.2", 0.19, 0.13, 0.030, 0.1]]:
		k.push(Transform3D(Basis(Vector3.UP, q[4]), Vector3(0.36, yy, -0.34)))
		k.bx(q[0], -float(q[1]) * 0.5, 0.0, -float(q[2]) * 0.5, float(q[1]) * 0.5, q[3], float(q[2]) * 0.5, 0.003, "b")
		k.quad("parch", Vector3(-float(q[1]) * 0.5 + 0.004, 0.004, float(q[2]) * 0.5 + 0.0006), Vector3(float(q[1]) * 0.5 - 0.004, 0.004, float(q[2]) * 0.5 + 0.0006), Vector3(float(q[1]) * 0.5 - 0.004, float(q[3]) - 0.004, float(q[2]) * 0.5 + 0.0006), Vector3(-float(q[1]) * 0.5 + 0.004, float(q[3]) - 0.004, float(q[2]) * 0.5 + 0.0006), Vector3.BACK)
		k.pop()
		yy += float(q[3])
	k.pop()
	# the birds, nine of them. (The Register has eleven empty hooks. One is on the chair across the solar, and one under the pot in the tea garden)
	var g := RandomNumberGenerator.new()
	g.seed = 909
	var ax := Vector3(5.62 * m, 0, NEST)
	k.tube("brass", PackedVector3Array([ax + Vector3(0, 7.30, 0), ax + Vector3(0, 2.62, 0)]), 0.0014, 4)
	var turning: Array = []
	for j in 5:
		var q := Kit.new()
		var r: float = [0.46, 0.40, 0.47, 0.38, 0.0][j]
		var y: float = [6.25, 5.30, 4.40, 3.52, 2.72][j]
		if r > 0.0:
			q.tube("brass", PackedVector3Array([Vector3(-r, -0.02, 0), Vector3(0, 0.012, 0), Vector3(r, -0.02, 0)]), 0.0024, 5, true)
		for i in (2 if r > 0.0 else 1):      # (and the last at the end of the cord, by itself)
			var x: float = [-r, r][i]
			var dn := g.randf_range(0.16, 0.42) if r > 0.0 else 0.12
			q.tube("parch", PackedVector3Array([Vector3(x, -0.02 if r > 0.0 else 0.0, 0), Vector3(x, -dn, 0)]), 0.0011, 3)
			q.push(Transform3D(Basis(Vector3.UP, g.randf() * TAU) * Basis(Vector3.BACK, g.randf_range(-0.2, 0.2)).scaled(Vector3.ONE * g.randf_range(0.9, 1.15)), Vector3(x, -dn, 0)))
			Parts.bird(q, "bird")
			q.pop()
		var n: Node3D = z.call("mover", "Birds%d" % j, q, Transform3D(Basis.IDENTITY, ax + Vector3(0, y, 0)))
		turning.append([n, g.randf() * TAU, g.randf_range(0.10, 0.19) * (1.0 if j % 2 == 0 else -1.0), g.randf() * TAU])
	var st := {"t": 0.0}
	z.call("tick", func(dt: float) -> void:
		var e: Vector3 = z.to_local(host.call("eye_feet"))
		if e.z > -36.0:
			return      # (nobody is there to see them, and a thing that turns in the sun costs a shadow map)
		st["t"] = float(st["t"]) + dt
		for q: Array in turning:
			(q[0] as Node3D).rotation.y = float(q[1]) + float(st["t"]) * float(q[2]) + 0.7 * sin(float(st["t"]) * 0.21 + float(q[3])))
	z.call("use", Vector3(4.75 * m, 1.75, NEST), "Unfold one", func(_c: Dictionary) -> bool:
		host.call("set_flag", "birds", true)
		host.call("toast", "It is a petition", "“My grandmother is not in the Register. Could she be put back?” Underneath, in pencil, there is one word, in the letters that we are not taught. There are two words of theirs which every clerk knows by sight, and has never admitted to knowing. One of them stands under everything that is refused. This is the other. It stands under all nine.", 13.0)
		return true, {"sub": "Nine paper birds, hung where the sun is", "reach": 2.6, "like": "Birds", "seek": Vector3(5.62 * m, 4.5, NEST), "r": 3.2})
	z.call("use", Vector3(-4.45 * m, 1.45, -51.8), "Run a hand along the backs", func(_c: Dictionary) -> bool:
		host.call("toast", "Up to here", "Below my chest every spine is cracked. Above it not one of them has been opened. It is as high as somebody of nine can reach. At that age, I suppose, one is given reports instead.", 9.0)
		return true, {"sub": "Four thousand books, dusted every morning", "reach": 2.6})


## the building, on a table: s its scale; the light in it is where one stands
static func _model(c: Dictionary, p: Vector3, s: float) -> void:
	var k: Kit = c["k"]
	k.push(Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * s), p))
	k.prism("blk", Plan.hexagon(455.0), 0.0, 6.0)
	k.prism("alab", Plan.hexagon(400.0), 6.0, 35.0)
	for a in 6:
		var q := Vector2(cos(PI / 3.0 * a), sin(PI / 3.0 * a)) * 340.0
		k.prism("cal", Plan.hexagon(34.0, 0.0, q), 36.0, 74.0)
		k.prism("gilt", Plan.hexagon(24.0, 0.0, q), 74.0, 88.0)
	k.prism("alab", Kit.scaled(Plan.outline(0), 0.30), 36.0, 81.0, {"top": false})
	for t in 3:
		var tr: Array = Plan.TIERS[t]
		k.prism("alab", Plan.outline(t), float(tr[1]) + 6.0, float(tr[2]) + 6.0, {"bot": true, "top": false})
		k.prism("gilt", Plan.outline(t, 1.6), float(tr[2]) + 3.0, float(tr[2]) + 6.5, {"bot": true})
	k.prism("alab", Kit.scaled(Plan.outline(2), 0.42), 351.0, 470.0)
	k.prism("alab", Kit.scaled(Plan.outline(2), 0.24), 470.0, 610.0)
	k.prism("gilt", Kit.scaled(Plan.outline(2), 0.10), 610.0, 760.0)
	var fr: Transform3D = (Plan.frames() as Dictionary)[(c["z"] as Node3D).get("id")]
	k.ball("g.lamp", fr * Vector3(float(c["m"]) * 9.0, 12.0, -52.0), 7.0, 8)
	k.pop()


# ------------------------------------------------------------------ the bedchamber, across the servitors' passage
## a fall of cloth from a crown to a bed's foot: q rows of [middle of the cloth there, its width, how deep its folds are]; across: which
## way its width runs. Two skins, so that it has a back
static func _fall(k: Kit, key: String, q: Array, across: Vector3, folds: int, sd: float) -> void:
	var out := across.cross(Vector3.UP).normalized()
	var skins: Array = []
	for s: float in [1.0, -1.0]:
		var rows: Array = []
		for r: Array in q:
			var row := PackedVector3Array()
			for i in folds * 6 + 1:
				var u := float(i) / (folds * 6)
				var f := float(r[2]) * sin(u * TAU * folds + sd + 0.6 * u)
				row.append((r[0] as Vector3) + across * ((u - 0.5) * float(r[1])) + out * (f - (0.0 if s > 0.0 else 0.010)))
			rows.append(row)
		k.sheet(key, rows, false, -s)
		skins.append(rows)
	Parts.hem(k, key, skins[0], skins[1], -1.0)


## One axis: the bed under its crown at one end, the window of its own light court at the other. One comes in across it, by a door
## that has a niche facing it. In the kept suite the niche holds the only thing in it that is small; and in the wall beside the great
## bed one panel of silk stands a hand's breadth open. In the held suite all of it has been taken away but a mattress and a chair
static func _bed(c: Dictionary) -> void:
	_chamber(c)
	if c["held"]:
		_bare(c)
	else:
		_made(c)
		_cell(c)
	_lobby(c)


## the shell of it: panelling painted white, silk between the pilasters, a cornice with the light lying in it, a night over that
static func _chamber(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var held: bool = c["held"]
	var x0: float = BED[0]
	var x1: float = BED[1]
	var za: float = BED[2]
	var zb: float = BED[3]
	var dz := -20.5
	var cx := (x0 + x1) * 0.5
	var mid := Vector2(cx * m, -18.75)
	var glow := "g.h5" if held else "g.warm"
	k.flat("f.board", _rect(c, x1, zb, x0, za), 0.0)
	_wall(c, "pnl", x0, za, zb, 0.7, 0.0, 5.0, [{"s": za - dz, "w": 1.6, "y": 0.0, "h": 3.0}], {"in": -13.0, "orders": 1, "od": 0.10, "os": 0.14, "revkey": "wood", "sillkey": "brz"})
	_wall(c, "pnl", x1, za, zb, 0.8, 0.0, 5.0, [{"s": za - dz, "w": 1.5, "y": 0.34, "h": 2.75, "head": "step", "n": 3, "rise": 0.5, "fill": "ony.bh" if held else "ony.bk", "fill_d": 0.62, "shut": true}], {"in": -13.0, "orders": 2, "od": 0.09, "os": 0.12, "revkey": "pnl", "sillkey": "gilt"})
	for zz: float in [za, zb]:
		var ops: Array = [] if zz == za else [{"s": 4.15, "w": 3.6, "y": 0.5, "h": 3.6, "head": "step", "n": 3, "rise": 0.6, "shut": true}]
		if zz == za and not held:
			ops.append({"s": x0 - JIB, "w": 0.94, "y": 0.0, "h": 2.42, "nosill": true})
		k.wall("pnl", Vector2(x0 * m, zz), Vector2(x1 * m, zz), 0.8, 0.0, 5.0, ops, {"at": mid, "orders": 0 if zz == za else 1, "od": 0.12, "os": 0.14, "revkey": "pnl", "sillkey": "cal"})
	var bays := [[-13.30, -16.30], [-16.30, -19.05], [-21.95, -24.20]]
	for s: float in [-1.0, 1.0]:       # s 1: the wall with the door in it
		var wx := x0 if s > 0.0 else x1
		for zz: float in [-13.24, -16.30, -19.05, -21.95, -24.26]:
			_b(c, "pnl", minf(wx, wx - s * 0.10), 0.0, zz - 0.20, maxf(wx, wx - s * 0.10), 4.16, zz + 0.20, 0.012, "b")
			_b(c, "pnl", minf(wx, wx - s * 0.14), 0.0, zz - 0.24, maxf(wx, wx - s * 0.14), 0.42, zz + 0.24, 0.012, "b")
			_b(c, "pnl", minf(wx, wx - s * 0.14), 3.92, zz - 0.24, maxf(wx, wx - s * 0.14), 4.16, zz + 0.24, 0.012)
			for q: float in [-0.09, 0.0, 0.09]:
				_b(c, "gilt", minf(wx - s * 0.10, wx - s * 0.106), 0.60, zz + q - 0.008, maxf(wx - s * 0.10, wx - s * 0.106), 3.76, zz + q + 0.008, 0.0, "tb")
		for q: Array in bays:
			var a := float(q[0]) - 0.24
			var b := float(q[1]) + 0.24
			if not held:
				_b(c, "silk", minf(wx, wx - s * 0.018), 1.10, b + 0.05, maxf(wx, wx - s * 0.018), 3.80, a - 0.05, 0.0, "tb")
			for y: Array in [[1.02, 1.07], [3.83, 3.88]]:
				_b(c, "gilt", minf(wx, wx - s * 0.035), y[0], b, maxf(wx, wx - s * 0.035), y[1], a, 0.004)
			for zz: float in [a - 0.02, b + 0.02]:
				_b(c, "gilt", minf(wx, wx - s * 0.03), 1.07, zz - 0.02, maxf(wx, wx - s * 0.03), 3.83, zz + 0.02, 0.004)
			_b(c, "pnl", minf(wx, wx - s * 0.03), 0.42, b + 0.12, maxf(wx, wx - s * 0.03), 0.92, a - 0.12, 0.012)
	for zz: float in [za, zb]:
		var d := -1.0 if zz == za else 1.0
		for x: float in [x0 - 0.20, x0 - 1.62, x1 + 1.62, x1 + 0.20]:
			_b(c, "pnl", x - 0.20, 0.0, minf(zz, zz + d * 0.10), x + 0.20, 4.16, maxf(zz, zz + d * 0.10), 0.012, "b")
			for q: float in [-0.09, 0.0, 0.09]:
				_b(c, "gilt", x + q - 0.008, 0.60, minf(zz + d * 0.10, zz + d * 0.106), x + q + 0.008, 3.76, maxf(zz + d * 0.10, zz + d * 0.106), 0.0, "tb")
		for x: float in [x0 - 0.91, x1 + 0.91]:
			# (the pair at the bed's end are cut across at the height of a door, both of them: only one is one)
			var cut := zz == za
			if not held:
				if not cut or x > JIB + 0.1:
					_b(c, "silk", x - 0.46, 1.10, minf(zz, zz + d * 0.018), x + 0.46, 2.38 if cut else 3.80, maxf(zz, zz + d * 0.018), 0.0, "tb")
				if cut:
					_b(c, "silk", x - 0.46, 2.50, minf(zz, zz + d * 0.018), x + 0.46, 3.80, maxf(zz, zz + d * 0.018), 0.0, "tb")
			for y: Array in [[1.02, 1.07], [3.83, 3.88]] + ([[2.42, 2.47]] if cut else []):
				if cut and x < JIB + 0.1 and not held and float(y[0]) < 1.1:
					continue
				_b(c, "gilt", x - 0.50, y[0], minf(zz, zz + d * 0.035), x + 0.50, y[1], maxf(zz, zz + d * 0.035), 0.004)
	var r := _rect(c, x1, zb, x0, za)
	k.sweep("pnl", r, Kit.prof_steps(3, 0.12, 0.14, false), 4.16, {"closed": true})
	k.sweep("gilt", r, PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.135, 0.0), Vector2(0.135, 0.03), Vector2(0.10, 0.03)]), 4.27, {"closed": true})
	k.sweep(glow, r, PackedVector2Array([Vector2(0.03, 0.0), Vector2(0.21, 0.0), Vector2(0.21, 0.02), Vector2(0.03, 0.02)]), 4.584, {"closed": true})      # (it lies ON the third step, for two drafts it lay in it; and a hand behind the lip, or its edge is a row of sparks from across the room)
	k.sweep("pnl", r, Kit.prof_coffer(3, 0.34, 0.12), 4.66, {"closed": true})
	k.sweep("gilt", _rect(c, x1 + 1.04, zb + 1.04, x0 - 1.04, za - 1.04), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.05, 0.0), Vector2(0.05, 0.05), Vector2(0.0, 0.05)]), 4.965, {"closed": true})
	k.flat("night", _rect(c, x1 + 1.0, zb + 1.0, x0 - 1.0, za - 1.0), 5.02, false)
	var star := k.part("star_g", 60.0)
	star.prism("gold.star", Plan.ngon(6, 1.0, 0.0, Vector2.ZERO), -0.5, 0.0, {"bot": true, "top": false})
	var g := RandomNumberGenerator.new()
	g.seed = 2771 if held else 1409
	var giant := Vector2(cx + 1.15, -22.0)
	for j in 210:
		var t := g.randf()
		var p := Vector2(cx + g.randf_range(-2.95, 2.95), g.randf_range(-23.2, -14.3))
		if j % 3 > 0:       # two in three of them lie along the ring, seen on edge
			p = Vector2(lerpf(cx - 2.9, cx + 2.9, t), lerpf(-15.6, -20.4, t) + 0.55 * g.randfn() * (0.35 + 0.65 * sin(PI * t)))
		if p.distance_to(giant) < 0.86 or absf(p.x - cx) > 2.98 or p.y > -14.2 or p.y < -23.3:
			continue
		var sz := 0.008 + 0.022 * pow(g.randf(), 4.0)
		k.put("star_g", Transform3D(Basis.from_scale(Vector3(sz, 0.012, sz)), Vector3(p.x * m, 5.02, p.y)))
	k.push(Transform3D(Basis.IDENTITY, Vector3(giant.x * m, 5.02, giant.y)))
	k.lathe("cal", PackedVector2Array([Vector2(0.0, -0.10), Vector2(0.30, -0.085), Vector2(0.52, -0.05), Vector2(0.62, 0.0)]), 40, 0.0, TAU)
	for q: Array in [[0.63, 0.66], [0.70, 0.71]]:
		k.lathe("gilt", PackedVector2Array([Vector2(q[0], 0.0), Vector2(q[0], -0.03), Vector2(q[1], -0.03), Vector2(q[1], 0.0)]), 40, 0.0, TAU)
	k.pop()
	# its own light court: a white shaft, a floor of pebbles, the one tree the suite has. In the kept suite somebody clips it
	var ze := zb - 0.8
	var zw := zb - 2.05
	k.quad("g.court", Vector3((cx + 2.3) * m, -0.2, zw), Vector3((cx - 2.3) * m, -0.2, zw), Vector3((cx - 2.3) * m, 5.2, zw), Vector3((cx + 2.3) * m, 5.2, zw), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.quad("g.court", Vector3((cx + s * 2.3) * m, -0.2, ze), Vector3((cx + s * 2.3) * m, -0.2, zw), Vector3((cx + s * 2.3) * m, 5.2, zw), Vector3((cx + s * 2.3) * m, 5.2, ze), Vector3(-s * m, 0, 0))
	k.flat("cal", _rect(c, cx - 2.3, zw, cx + 2.3, ze), 0.30)
	k.flat("g.court", _rect(c, cx - 2.3, zw, cx + 2.3, zb - 0.6), 5.2, false)      # (whoever stands at the sill looks up in it, and found it open on nothing)
	if held:
		k.put(Parts.tree(k, "l.tea", 3.9, 1.45, 5, 0.36, 0.95), Transform3D(Basis(Vector3.UP, 1.9).scaled(Vector3(1.0, 1.0, 0.66)), Vector3((cx - 0.35) * m, 0.30, zb - 1.42)))
	else:
		k.put(Parts.tree(k, "l.tea", 3.3, 1.05, 2, 0.42, 0.8), Transform3D(Basis(Vector3.UP, 0.7), Vector3((cx - 0.55) * m, 0.30, zb - 1.42)))
	k.push(k.at(Vector3(cx * m, 0, zb - 0.5)))
	Parts.tracery(k, "brz", {"s": 0.0, "w": 3.6, "y": 0.5, "h": 3.6, "head": "step", "n": 3, "rise": 0.6}, 4, 0.9, 0.030, 0.05)
	k.pop()
	_b(c, "pnl", cx - 2.66, 4.14, zb, cx + 2.66, 4.34, zb + 0.44, 0.012)
	_b(c, "gilt", cx - 2.67, 4.17, zb + 0.43, cx + 2.67, 4.20, zb + 0.452, 0.0)
	for q: Array in [[x0 - 0.10, -1.0], [x1 + 0.10, 1.0]]:
		for zz: float in [-19.05, -21.95]:
			k.put(Parts.sconce(k, glow), _at(c, q[0], 1.95, zz, q[1]))
	# the dais, two steps of white marble with a gilt line in each
	for q: Array in [[2.20, -16.55, 0.0, 0.12], [1.88, -16.20, 0.12, 0.24]]:
		_b(c, "cal", cx - float(q[0]), q[2], q[1], cx + float(q[0]), q[3], za, 0.02, "bs")
		_b(c, "gilt", cx - float(q[0]) - 0.006, float(q[2]) + 0.045, float(q[1]) - 0.006, cx + float(q[0]) + 0.006, float(q[2]) + 0.058, za, 0.0, "bts")
		_s(c, cx - float(q[0]), float(q[2]) - 0.1, q[1], cx + float(q[0]), q[3], za)
	# in the niche, what a small robe hangs on
	k.push(_at(c, x1 - 0.30, 0.34, dz, 1.0))
	k.prism("blk", Kit.cruci(0.42, 0.24, 2, 0.05), 0.0, 0.10)
	k.prism("gilt", Kit.cruci(0.31, 0.17, 2, 0.04), 0.10, 0.12)
	if held:
		Parts.form(k, "musl", "brass", "blkc", 1.46, 0.132, 0.12)
	else:      # (under the robe nobody sees it, and the form came out through the front)
		k.tube("brass", PackedVector3Array([Vector3(0, 0.12, 0), Vector3(0, 1.58, 0)]), 0.012, 8)
		Parts.yoke(k, "brass", 1.572, 0.12, Vector2(0.042, 0.052))
	k.pop()


## a ring round a block with rounded corners, `wave` the folds in its hem
static func _round(hw: float, hd: float, r: float, y: float, wave := 0.0, folds := 9.0) -> PackedVector3Array:
	var out := PackedVector3Array()
	var side := func(a: Vector2, b: Vector2, n: Vector2, m: int) -> void:
		for i in m:
			var t := float(i) / m
			var p := a.lerp(b, t)
			var f := wave * sin(t * TAU * roundf(folds * a.distance_to(b) / 2.4)) * sin(PI * t)
			out.append(Vector3(p.x + n.x * f, y, p.y + n.y * f))
	var turn := func(o: Vector2, a0: float) -> void:
		for i in 6:
			var a := a0 + PI * 0.5 * i / 6.0
			out.append(Vector3(o.x + cos(a) * r, y, o.y + sin(a) * r))
	side.call(Vector2(hw, -hd + r), Vector2(hw, hd - r), Vector2(1, 0), 48)
	turn.call(Vector2(hw - r, hd - r), 0.0)
	side.call(Vector2(hw - r, hd), Vector2(-hw + r, hd), Vector2(0, 1), 48)
	turn.call(Vector2(-hw + r, hd - r), PI * 0.5)
	side.call(Vector2(-hw, hd - r), Vector2(-hw, -hd + r), Vector2(-1, 0), 48)
	turn.call(Vector2(-hw + r, -hd + r), PI)
	side.call(Vector2(-hw + r, -hd), Vector2(hw - r, -hd), Vector2(0, -1), 48)
	turn.call(Vector2(hw - r, -hd + r), PI * 1.5)
	out.append(out[0])
	return out


## something soft with its cover drawn over it: rings [how far in, how high, the wave in it], closed on top
static func _soft(k: Kit, key: String, hw: float, hd: float, r: float, rings: Array) -> void:
	var rows: Array = []
	for q: Array in rings:
		var g := float(q[0])
		rows.append(_round(maxf(hw - g, 0.01), maxf(hd - g, 0.01), maxf(r - g, 0.008), q[1], q[2]))
	k.sheet(key, rows, true, -1.0)
	var top := PackedVector2Array()
	for v: Vector3 in rows[-1]:
		top.append(Vector2(v.x, v.z))
	top.remove_at(top.size() - 1)
	k.flat(key, top, float(rings[-1][1]))


## THE BED OF STATE, 2.4 m by 2.2, its foot to the window. It is made every morning
static func _made(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var x0: float = BED[0]
	var x1: float = BED[1]
	var za: float = BED[2]
	var zb: float = BED[3]
	var dz := -20.5
	var cx := (x0 + x1) * 0.5
	for s: float in [-1.0, 1.0]:       # muslin, half drawn, with the day in it; and a fall of silk at each side to close the room with
		k.push(k.at(Vector3((cx + s * 1.42) * m, 4.28, zb + 0.20)))
		Parts.curtain(k, "musl.day", 1.15, 4.24, 7, 0.050, s * 2.0)
		k.pop()
		k.push(k.at(Vector3((cx + s * 2.24) * m, 4.28, zb + 0.30)))
		Parts.curtain(k, "silk", 0.62, 4.25, 5, 0.075, s * 5.0)
		k.pop()
	_s(c, cx - 2.6, 0.0, zb, cx + 2.6, 4.2, zb + 0.27)      # (they hang before the glass: one stands before them, not in them)
	for s: float in [-1.0, 1.0]:
		_s(c, cx + minf(s * 1.9, s * 2.6), 0.0, zb, cx + maxf(s * 1.9, s * 2.6), 4.2, zb + 0.38)
	# the rug: a pale field, a dark border between two threads
	_b(c, "velv", cx - 2.45, 0.0, -22.6, cx + 2.45, 0.014, -16.95, 0.0, "b")
	_b(c, "pile", cx - 2.05, 0.013, -22.2, cx + 2.05, 0.022, -17.35, 0.0, "b")
	for q: Array in [[2.05, -22.2, -17.35], [2.36, -22.51, -17.04]]:
		for s: float in [-1.0, 1.0]:
			_b(c, "gilt", cx + s * float(q[0]) - 0.014, 0.012, q[1], cx + s * float(q[0]) + 0.014, 0.024, q[2], 0.0, "b")
		for zz: float in [q[1], q[2]]:
			_b(c, "gilt", cx - float(q[0]), 0.012, zz - 0.014, cx + float(q[0]), 0.024, zz + 0.014, 0.0, "b")
	# (from here the middle of the bed is the middle: x across it, z from its head, -z to the window)
	const BY := 0.24
	var bz := za - 0.32
	k.push(Transform3D(Basis.IDENTITY, Vector3(cx * m, BY, bz)))
	k.bx("obs", -1.12, 0.0, -2.12, 1.12, 0.09, -0.02, 0.0, "tb")
	k.bx("wood", -1.27, 0.09, -2.30, 1.27, 0.30, 0.0, 0.018)
	for y: float in [0.115, 0.265]:
		k.bx("gilt", -1.274, y, -2.304, 1.274, y + 0.010, 0.0, 0.0, "tbs")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -1.13)))
	_soft(k, "silk.w", 1.17, 1.08, 0.10, [[0.02, 0.29, 0.0], [0.0, 0.36, 0.0], [0.0, 0.50, 0.0], [0.05, 0.545, 0.0], [0.12, 0.552, 0.0]])
	# the cover hangs to a hand's breadth from the step at three sides, in folds that somebody has counted
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.22)))
	_soft(k, "silk", 1.275, 0.95, 0.12, [[-0.022, 0.13, 0.014], [-0.014, 0.30, 0.011], [-0.004, 0.46, 0.005], [0.0, 0.545, 0.0], [0.018, 0.580, 0.0], [0.055, 0.600, 0.0], [0.14, 0.606, 0.0]])
	k.pop()
	# the sheet turned down over it, one line of gold in it; two bolsters and four square pillows, not one of them leaned on
	_b_local(k, "silk.w", -1.262, 0.606, 0.44, 1.262, 0.616, 0.76, 0.004)
	k.bx("gilt", -1.262, 0.616, 0.475, 1.262, 0.6175, 0.487, 0.0, "b")
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(s * 0.60 - 0.55, 0.64, -0.17)))
		k.lathe("silk.w", PackedVector2Array([Vector2(0.0, -0.01), Vector2(0.05, -0.005), Vector2(0.088, 0.02), Vector2(0.096, 0.08), Vector2(0.098, 0.55), Vector2(0.096, 1.02), Vector2(0.088, 1.08), Vector2(0.05, 1.105), Vector2(0.0, 1.11)]), 20)
		k.pop()
		for q: Array in [["silk", 0.62, 0.30, 0.31, 0.28], ["silk.w", 0.60, 0.44, 0.25, 0.24]]:
			k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.42), Vector3(s * float(q[1]), 0.70 + 0.10 * (0.31 - float(q[3])), -float(q[2]))))
			_soft(k, q[0], q[3], q[4], 0.06, [[0.13, -0.052, 0.0], [0.03, -0.028, 0.0], [0.0, 0.0, 0.0], [0.03, 0.040, 0.0], [0.09, 0.062, 0.0], [0.18, 0.074, 0.0]])
			k.pop()
	# the board at its head: three steps, a field of silk in each, the closed face in gold over the middle
	for q: Array in [[1.34, 1.22, 0.10], [1.02, 1.42, 0.12], [0.62, 1.62, 0.14]]:
		k.bx("wood", -float(q[0]), 0.30, 0.0, float(q[0]), q[1], q[2], 0.014, "b")
		k.bx("gilt", -float(q[0]) - 0.004, float(q[1]) - 0.05, -0.004, float(q[0]) + 0.004, float(q[1]) - 0.038, q[2], 0.0, "tbs")
	k.bx("silk", -1.18, 0.62, -0.03, 1.18, 1.10, 0.0, 0.016, "s")
	k.push(k.at(Vector3(0, 1.38, 0.0), PI))
	Parts.face(k, "gilt", 0.16, 0.17, 18, 26)
	k.pop()
	k.pop()
	_s(c, cx - 1.27, BY, bz - 2.30, cx + 1.27, BY + 0.62, za)
	# a cloth of honour on the wall, a crown of three steps on a rod, four falls of silk from it, tied to where posts would be
	k.push(k.at(Vector3(cx * m, 3.98, za - 0.12), PI))
	Parts.curtain(k, "dam", 2.9, 3.72, 15, 0.040, 0.7)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(cx * m, 0, bz - 1.10)))
	for q: Array in [["gilt", 1.28, 0.86, 3.62, 3.68], ["pnl", 1.24, 0.82, 3.68, 3.82], ["gilt", 1.00, 0.66, 3.82, 3.86], ["pnl", 0.96, 0.62, 3.86, 4.00], ["gilt", 0.70, 0.46, 4.00, 4.04], ["pnl", 0.66, 0.42, 4.04, 4.18]]:
		k.bx(q[0], -float(q[1]), q[3], -float(q[2]), q[1], q[4], q[2], 0.010)
	k.tube("brass", PackedVector3Array([Vector3(0, 4.18, 0), Vector3(0, 5.0, 0)]), 0.022, 8)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var d := Vector3(sx, 0, sz * 0.45).normalized()
			var ac := Vector3.UP.cross(d).normalized()
			_fall(k, "silk.w", [[Vector3(sx * 1.08, 3.64, sz * 0.66), 0.66, 0.030], [Vector3(sx * 1.19, 3.20, sz * 0.82), 0.60, 0.036], [Vector3(sx * 1.31, 2.62, sz * 1.02 - 0.06), 0.42, 0.040], [Vector3(sx * 1.38, 1.98, sz * 1.10 - 0.06), 0.31, 0.036],
				[Vector3(sx * 1.40, 1.44, sz * 1.13 - 0.06), 0.15, 0.022], [Vector3(sx * 1.43, 1.02, sz * 1.15 - 0.06), 0.27, 0.036], [Vector3(sx * 1.47, BY + 0.012, sz * 1.18 - 0.06), 0.40, 0.050]], ac, 5, sx + sz * 2.0)
			k.sol_cyl(Vector3(sx * 1.42, 0.0, sz * 1.15 - 0.06), 0.16, 2.4)      # (four falls of silk where posts would be: they stop one as posts would)
			k.tube("gilt", PackedVector3Array([Vector3(sx * 1.40, 1.40, sz * 1.13 - 0.06) + ac * 0.085, Vector3(sx * 1.40, 1.43, sz * 1.13 - 0.06) + d * 0.05, Vector3(sx * 1.40, 1.46, sz * 1.13 - 0.06) - ac * 0.085]), 0.014, 6, true)
	k.pop()
	for s: float in [-1.0, 1.0]:
		z.call("prop", "eternian_court_alabaster_lamp", Vector3((cx + s * 1.70) * m, BY, -13.42), 0.0)
	# against the wall across from the door: a blanket chest of black glass, a stepped moon of porcelain let into its front, under a mirror
	# that shows nothing; and by the window the visor's case
	var oz := -17.68
	for q: Array in [["gilt", 0.10, 0.66, 0.0, 0.05, 0.56], ["obs", 0.06, 0.70, 0.05, 0.545, 0.62], ["gilt", 0.075, 0.685, 0.545, 0.560, 0.605], ["obs", 0.04, 0.72, 0.560, 0.625, 0.64], ["velv", 0.16, 0.60, 0.625, 0.685, 0.40]]:
		_b(c, q[0], x1 + float(q[1]), q[3], oz - float(q[5]), x1 + float(q[2]), q[4], oz + float(q[5]), 0.0 if q[0] == "gilt" else 0.014)
	for q: Array in [[0.40, 0.040], [0.29, 0.085], [0.18, 0.130], [0.07, 0.165]]:
		_b(c, "mask", x1 + 0.70, 0.31 - float(q[1]), oz - float(q[0]), x1 + 0.703 + 0.004 * float(q[1]), 0.31 + float(q[1]), oz + float(q[0]))
	k.sol_box(minf(m * (x1 + 0.04), m * (x1 + 0.72)), 0.0, oz - 0.64, maxf(m * (x1 + 0.04), m * (x1 + 0.72)), 0.66, oz + 0.64)
	for q: Array in [["gilt", 0.62, 1.16, 2.86, 0.020, 0.052], ["obs", 0.54, 1.24, 2.78, 0.052, 0.060]]:
		_b(c, q[0], x1 + float(q[4]), q[2], oz - float(q[1]), x1 + float(q[5]), q[3], oz + float(q[1]), 0.0, "w")
	for j in 3:
		_b(c, "gilt", x1 + 0.02, 2.86 + 0.10 * j, oz - 0.46 + 0.14 * j, x1 + 0.052, 2.96 + 0.10 * j, oz + 0.46 - 0.14 * j, 0.0, "wb")
	_piece(c, "eternian_court_visor_case", Vector3(x1 + 0.38, 0, -23.08), PI * 0.5, Vector3(0.9, 1.8, 0.45))
	_piece(c, "eternian_court_gallery_bench", Vector3(cx, 0.022, -21.55), PI, Vector3(1.8, 0.5, 0.5))
	# in the niche: a robe on its stand, cut for somebody nine years old
	# (deeper than it is wide: one on a peg lies against its wall, one on a stand stands out)
	k.put(Parts.cape(k, "musl", 0, false), _at(c, x1 - 0.30, 0.34 + 0.42, dz, 1.0) * Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3(0.62, 0.62, 0.82)), Vector3.ZERO))


## a slab in whatever frame is pushed (`_b` is the mirror's)
static func _b_local(k: Kit, key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, ch: float) -> void:
	k.bx(key, x0, y0, z0, x1, y1, z1, ch, "b")


## THE ROOM THAT IS USED: behind one panel of the silk, which stands a hand's breadth open. An ancestors' ward bed that nobody has made
## yet, a lamp on a cord somebody has shortened with a knot, a cup; and over the bed, on a hook, the twenty-fourth face, whose peg is
## empty in the antechamber
static func _cell(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var z: Node3D = c["z"]
	var x0 := -14.7
	var x1 := -17.0
	var za := -9.3          # its far wall
	var zb := -12.2         # the back of the panelling
	var h := 2.5
	var mid := Vector2(-15.85, -10.75)
	k.flat("f.board", Plan.rect(x1, zb, x0, za), 0.0)
	k.flat("f.board", Plan.rect(JIB - 0.47, zb - 0.8, JIB + 0.47, zb), 0.0)
	k.flat("pnl", Plan.rect(x1, zb, x0, za), h, false)
	k.wall("pnl", Vector2(x1, za), Vector2(x0, za), 0.15, 0.0, h, [], {"at": mid})
	k.wall("pnl", Vector2(x0, za), Vector2(x0, zb), 0.15, 0.0, h, [], {"at": mid})
	k.wall("pnl", Vector2(x1, za), Vector2(x1, zb), 0.15, 0.0, h, [], {"at": mid})
	k.wall("pnl", Vector2(x1, zb), Vector2(x0, zb), 0.10, 0.0, h, [{"s": JIB - x1, "w": 0.94, "y": 0.0, "h": 2.42, "nosill": true}], {"at": mid, "revkey": "pnl", "solid": false})
	k.sweep("wood", PackedVector2Array([Vector2(JIB - 0.47, zb), Vector2(x1, zb), Vector2(x1, za), Vector2(x0, za), Vector2(x0, zb), Vector2(JIB + 0.47, zb)]), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.014, 0.0), Vector2(0.014, 0.09), Vector2(0.0, 0.10)]), 0.0, {"at": mid})
	z.call("prop", "ancients_med_bed", Vector3(-15.86, 0, -9.88), -PI * 0.5)
	# at its head a shelf within reach: a cup, two books that have been read
	k.bx("wood", x0 - 0.24, 1.02, -11.22, x0, 1.045, -10.50, 0.004, "e")
	k.sol_box(x0 - 0.24, 0.0, -11.22, x0, 1.2, -10.50)
	for zz: float in [-11.10, -10.62]:
		k.bx("brz", x0 - 0.19, 0.92, zz - 0.010, x0, 1.02, zz + 0.010, 0.0, "e")
	k.push(Transform3D(Basis.IDENTITY, Vector3(x0 - 0.12, 1.045, -10.68)))
	k.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.024, 0.0), Vector2(0.043, 0.058), Vector2(0.038, 0.058), Vector2(0.019, 0.010), Vector2(0.0, 0.010)]), 14)
	k.pop()
	for q: Array in [["velv", 0.0, 0.16, 0.030, 0.10], ["wood", 0.030, 0.15, 0.026, -0.14]]:
		k.push(Transform3D(Basis(Vector3.UP, q[4]), Vector3(x0 - 0.12, 1.045 + float(q[1]), -10.98)))
		k.bx(q[0], -0.11, 0.0, -float(q[2]) * 0.5, 0.11, q[3], float(q[2]) * 0.5, 0.004, "b")
		k.bx("parch", -0.112, 0.003, -float(q[2]) * 0.5 + 0.004, 0.104, float(q[3]) - 0.003, float(q[2]) * 0.5 + 0.001, 0.0, "tb")
		k.pop()
	# the lamp: a porcelain dish on a cord with a knot in it, over whoever reads
	k.push(Transform3D(Basis.IDENTITY, Vector3(LAMP.x, LAMP.y, LAMP.z)))
	k.tube("blkc", PackedVector3Array([Vector3(0, 0.09, 0), Vector3(0, h - LAMP.y, 0)]), 0.004, 5)
	for j in 3:
		k.ball("blkc", Vector3(0.006 * (j - 1), 0.250 + 0.013 * j, 0.004 * (1 - j)), 0.013, 8, 0.8)
	k.lathe("brass", PackedVector2Array([Vector2(0.0, 0.055), Vector2(0.018, 0.055), Vector2(0.018, 0.090), Vector2(0.0, 0.095)]), 12)
	k.lathe("mask", PackedVector2Array([Vector2(0.135, 0.010), Vector2(0.100, 0.034), Vector2(0.040, 0.056), Vector2(0.0, 0.060)]), 28)
	k.lathe("mask", PackedVector2Array([Vector2(0.0, 0.054), Vector2(0.040, 0.050), Vector2(0.098, 0.029), Vector2(0.135, 0.010)]), 28)
	k.ball("g.day", Vector3(0, 0.022, 0), 0.026, 12)
	k.pop()
	# over the bed one hook, and on it the face
	k.bx("brz", JIB - 0.022, 1.755, za - 0.012, JIB + 0.022, 1.835, za, 0.004, "s")
	k.tube("brass", PackedVector3Array([Vector3(JIB, 1.80, za - 0.01), Vector3(JIB, 1.785, za - 0.062), Vector3(JIB, 1.812, za - 0.080)]), 0.006, 6, true)
	k.push(k.at(Vector3(JIB, 1.565, za - 0.045), PI))
	Parts.face(k, "mask", 0.125, 0.13, 26, 38)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.tube("blkc", PackedVector3Array([Vector3(JIB + s * 0.092, 1.615, za - 0.05), Vector3(JIB + s * 0.050, 1.735, za - 0.062), Vector3(JIB, 1.796, za - 0.068)]), 0.0045, 5)
	# by the door a rail with two hooks: a plain robe, a towel
	k.bx("wood", x1, 1.62, -11.98, x1 + 0.022, 1.70, -10.92, 0.004, "w")
	for zz: float in [-11.10, -11.72]:
		k.tube("brass", PackedVector3Array([Vector3(x1 + 0.02, 1.655, zz), Vector3(x1 + 0.075, 1.640, zz), Vector3(x1 + 0.095, 1.665, zz)]), 0.006, 6, true)
	k.put(Parts.cape(k, "felt", 1), k.at(Vector3(x1 + 0.10, -0.40, -11.10), 0.0))
	k.push(k.at(Vector3(x1 + 0.075, 1.64, -11.72), PI * 0.5))
	Parts.curtain(k, "musl", 0.17, 0.62, 2, 0.022, 1.3)
	k.pop()
	# a pair of felt shoes before the bed, side by side, their toes to the door
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, 0.06 * s), Vector3(-15.30 + 0.075 * s, 0.0, -10.72 - 0.02 * s)))
		k.prism("felt", PackedVector2Array([Vector2(-0.038, 0.10), Vector2(-0.046, -0.04), Vector2(-0.040, -0.12), Vector2(-0.018, -0.155), Vector2(0.018, -0.155), Vector2(0.040, -0.12), Vector2(0.046, -0.04), Vector2(0.038, 0.10)]), 0.0, 0.045, {"smooth": true})
		k.pop()
	# the panel itself, on hinges at its far side: a hand's breadth open, and out of the way of whoever comes to it
	var p := Kit.new()
	const W := 0.93
	p.bx("pnl", 0.0, 0.012, 0.0, W, 2.41, 0.035, 0.0)
	p.bx("pnl", 0.06, 0.42, -0.030, W - 0.06, 0.92, 0.0, 0.012, "s")
	p.bx("silk", 0.008, 1.10, -0.018, W - 0.008, 2.38, 0.0, 0.0, "tbs")
	p.bx("gilt", 0.0, 1.02, -0.035, W, 1.07, 0.0, 0.004, "s")
	var hinge := Transform3D(Basis.IDENTITY, Vector3(JIB - 0.465, 0.0, BED[2]))
	var leaf: Node3D = z.call("mover", "JibDoor", p, hinge)
	var st := {"k": 0.0}
	var host: Node = z.get("host")
	leaf.rotation.y = AJAR
	z.call("tick", func(dt: float) -> void:
		var v: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var near: bool = absf(v.y) < 3.0 and v.x < -14.6 and v.x > -17.2 and v.z > -15.4 and v.z < -9.2
		var was: float = st["k"]
		st["k"] = move_toward(was, 1.0 if near else 0.0, dt / 1.5)
		if was != float(st["k"]):
			if was == 0.0:
				host.call("sound", "door", (z as Node3D).transform * Vector3(JIB, 1.2, BED[2]), 0.35)
			leaf.rotation.y = lerpf(AJAR, 1.66, smoothstep(0.0, 1.0, float(st["k"]))))


## THE SAME ROOM, HELD: what could be rolled up has been, and what could be carried has been carried off. A mattress, a chair, and on
## the chair the letter. The tree in the court has had eleven years to itself
static func _bare(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var za: float = BED[2]
	var zb: float = BED[3]
	var cx := (float(BED[0]) + float(BED[1])) * 0.5
	# the rod over the window with its rings, and no curtain
	k.tube("brass", PackedVector3Array([Vector3((cx - 2.5) * m, 4.06, zb + 0.22), Vector3((cx + 2.5) * m, 4.06, zb + 0.22)]), 0.014, 8, true)
	for j in 14:
		var x := cx + (-2.42 + 0.045 * j if j < 9 else 2.42 - 0.05 * (j - 9))
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.12 * sin(j * 2.3)), Vector3(x * m, 4.036, zb + 0.22)))
		var ring := PackedVector3Array()
		for i in 13:
			ring.append(Vector3(cos(TAU * i / 12.0) * 0.032, sin(TAU * i / 12.0) * 0.032, 0))
		k.tube("brass", ring, 0.0035, 5)
		k.pop()
	# where the rug lay the boards have kept their colour
	k.quad("f.kept", Vector3((cx - 2.45) * m, 0.003, -22.6), Vector3((cx + 2.45) * m, 0.003, -22.6), Vector3((cx + 2.45) * m, 0.003, -16.95), Vector3((cx - 2.45) * m, 0.003, -16.95), Vector3.UP)
	# on the dais the four sockets of the bed, and against the wall its mattress, rolled round itself and tied twice
	for sx: float in [-1.0, 1.0]:
		for zz: float in [-13.42, -15.50]:
			_b(c, "brz", cx + sx * 1.18 - 0.055, 0.24, zz - 0.055, cx + sx * 1.18 + 0.055, 0.246, zz + 0.055, 0.0, "b")
			_b(c, "obs", cx + sx * 1.18 - 0.035, 0.246, zz - 0.035, cx + sx * 1.18 + 0.035, 0.2465, zz + 0.035, 0.0, "b")
	var spiral: Array = []
	for e: float in [-0.80, 0.80]:
		var row := PackedVector3Array()
		for i in 97:
			var t := i / 96.0
			var a := -PI * 0.5 + TAU * 2.6 * (1.0 - t)
			var r := lerpf(0.075, 0.285, 1.0 - t)
			row.append(Vector3(e, cos(a + PI) * r, sin(a + PI) * r))
		spiral.append(row)
	k.push(Transform3D(Basis(Vector3.UP, 0.07), Vector3((cx + 0.15) * m, 0.24 + 0.285, -13.55)))
	k.sheet("musl", spiral, false, 1.0, true)
	for s: float in [-1.0, 1.0]:      # its ends: the wool between the windings, a finger's breadth in (its outline the outermost winding)
		var wool := PackedVector2Array()
		for i in 38:
			var t := i / 96.0
			var a := -PI * 0.5 + TAU * 2.6 * (1.0 - t)
			var r := lerpf(0.075, 0.285, 1.0 - t) - 0.002
			wool.append(Vector2(-s * cos(a + PI) * r, sin(a + PI) * r))
		k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5 * s), Vector3(s * 0.785, 0, 0)))
		k.flat("felt", wool, 0.0)
		k.pop()
	for x: float in [-0.44, 0.46]:
		var cord := PackedVector3Array()
		for i in 29:
			var a := TAU * i / 28.0
			cord.append(Vector3(x + 0.02 * sin(a), cos(a) * 0.289, sin(a) * 0.289))
		k.tube("blkc", cord, 0.007, 6)
	k.sol_box(-0.8, -0.28, -0.28, 0.8, 0.28, 0.28)
	k.pop()
	# one chair, its back to the bed; a letter on the seat
	z.call("prop", "et_court_censorate_chair", Vector3(cx * m, 0.004, CHAIR), PI)
	k.push(Transform3D(Basis(Vector3.UP, 0.22), Vector3((cx + 0.04) * m, SEAT + 0.004, CHAIR - 0.06)))
	k.bx("parch", -0.10, 0.0, -0.15, 0.10, 0.003, 0.15, 0.0, "b")
	k.bx("obs", -0.018, 0.003, -0.018, 0.018, 0.007, 0.018, 0.0, "b")
	k.pop()


## the way across the passage: a lobby of its own between two doors, a cloth at either side for those who cross it at right angles
static func _lobby(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var dz := -20.5
	var h := 3.0
	k.flat("f.black", _rect(c, -8.75, dz - 0.8, -4.95, dz + 0.8), 0.009)      # (over the two sills)
	k.flat("f.black", _rect(c, -5.36, dz - 1.2, -5.0, dz + 1.2), 0.0)
	k.flat("wood", _rect(c, -8.05, dz - 0.8, -6.30, dz + 0.8), h, false)
	_b(c, _g(c, 5) if c["held"] else "g.warm", -7.42, h - 0.02, dz - 0.27, -6.88, h - 0.004, dz + 0.27, 0.0, "t")
	for s: float in [-1.0, 1.0]:
		var through: bool = s > 0.0 or not c["held"]
		k.wall("wood", Vector2(-6.30 * m, dz + s * 0.8), Vector2(-8.05 * m, dz + s * 0.8), 0.15, 0.0, h, [{"s": 0.70, "w": 1.0, "y": 0.0, "h": 2.2, "nosill": true}] if through else [], {"at": Vector2(-7.0 * m, dz), "revkey": "wood", "back": true, "backkey": "ancd"})
		if through:
			k.flat("ancd", _rect(c, -7.55, dz + s * 0.60, -6.45, dz + s * 0.96), 0.0)      # (it runs on under the lobby's own floor, which lies a finger higher)
			var cu := "curtain_l%d" % int(s)      # (a part of its own by that name: the walk's audit lets one through a curtain)
			Parts.curtain(k.part(cu, 0.0), "felt", 1.02, 2.18, 4, 0.035, s)      # (it was black velvet, and the passage ended in a hole)
			k.put(cu, k.at(Vector3(-7.0 * m, 2.2, dz + s * 0.86), 0.0))
	_lit(c, z.call("spot", Vector3(-7.15 * m, h - 0.05, dz), Vector3(-7.15 * m, 0, dz), Color(1.0, 0.84, 0.62), 1.7, 4.6, 66.0, {"far": 40.0, "shadow": true, "size": 0.04, "att": 0.8, "edge": 0.8, "fog": 0.2, "spec": 0.05, "nogi": true, "name": "LobbyLamp"}), dz)
	for q: Array in [["LobbyDoor", -5.95], ["BedDoor", -8.36]]:
		z.call("bronze", q[0], k.at(Vector3(float(q[1]) * m, 0.004, dz), PI * 0.5), 1.6, 3.0, {"key": "wood", "near": 2.2, "speed": 0.8})


# ------------------------------------------------------------------ the servitors' passage
static func _passage(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var x0 := -6.3
	var x1 := -7.7
	var h := 2.5
	var za := -0.6
	var zb := -58.5
	var dz := -20.5
	var held: bool = c["held"]
	for seg: Array in ([[za, dz + 0.95]] if held else [[za, dz + 0.95], [dz - 0.95, zb]]):
		k.flat("anc", _rect(c, x1, seg[1], x0, seg[0]), 0.002)
		k.flat("anc", _rect(c, x1, seg[1], x0, seg[0]), h, false)
		var ops: Array = []
		if seg[0] == za:
			ops.append({"s": 0.65, "w": 1.0, "y": 0.0, "h": 2.3, "nosill": true})
		else:
			ops.append({"s": float(seg[0]) + 48.0, "w": 1.0, "y": 0.0, "h": 2.3, "nosill": true})
		_wall(c, "anc", x0, seg[0], seg[1], 0.003, 0.0, h, ops, {"in": -7.0})      # (a skin on the rooms' own wall: thicker, and its reveals lie in theirs)
		var ops2: Array = []
		if seg[0] != za:
			for q in 3:
				ops2.append({"s": 6.5 + 2.3 * q, "w": 1.3, "y": 0.0, "h": 2.2, "fill": "anc", "fill_d": 0.95, "metres": true, "nosill": true})
				k.flat("anc", _rect(c, x1 - 0.96, float(seg[0]) - 6.5 - 2.3 * q - 0.65, x1, float(seg[0]) - 6.5 - 2.3 * q + 0.65), 0.002)
		_wall(c, "anc", x1, seg[0], seg[1], 1.0, 0.0, h, ops2, {"in": -7.0, "revkey": "anc"})
		# pipes in two rows, a tube for the letters, ribs every 2.4 m, and one strip that still burns
		for q: Array in [[0.10, 2.36, 0.045, "brass.s"], [0.21, 2.38, 0.030, "brass.s"], [0.30, 2.40, 0.022, "brass.s"]]:
			k.tube(q[3], PackedVector3Array([Vector3((x1 + float(q[0])) * m, q[1], seg[0]), Vector3((x1 + float(q[0])) * m, q[1], seg[1])]), q[2], 8)
		k.tube("tube", PackedVector3Array([Vector3((x0 - 0.14) * m, 2.34, seg[0]), Vector3((x0 - 0.14) * m, 2.34, seg[1])]), 0.060, 12)
		var zz: float = float(seg[0]) - 1.6
		while zz > float(seg[1]) + 0.3:
			if not ops2.any(func(e: Dictionary) -> bool: return absf(float(seg[0]) - float(e["s"]) - zz) < 0.75):      # (three of them stood across the cradles' mouths)
				_b(c, "anc", x1, 0.0, zz - 0.05, x1 + 0.05, h, zz + 0.05, 0.0, "bwt")
			_b(c, "anc", x0 - 0.05, 0.0, zz - 0.05, x0, h, zz + 0.05, 0.0, "bet")
			_b(c, "anc", x1, h - 0.05, zz - 0.05, x0, h, zz + 0.05, 0.0, "tew")
			zz -= 2.4
		for ze: float in [seg[0], seg[1]]:
			if ze == za or (held and ze == zb):
				k.quad("anc", Vector3(x1 * m, 0, ze), Vector3(x0 * m, 0, ze), Vector3(x0 * m, h, ze), Vector3(x1 * m, h, ze), Vector3(0, 0, -1 if ze == za else 1))
				_s(c, x1 - 0.3, 0.0, ze if ze == za else ze - 0.4, x0 + 0.3, h, ze + 0.4 if ze == za else ze)      # (an end that is drawn is not an end: here one walked out of the house)
	_b(c, "g.cyan", x0 - 0.012, 0.30, -14.6, x0, 0.345, -6.4, 0.0, "e")
	for zz: float in ([-9.0] if held else [-9.0, -29.4, -52.0]):
		z.call("omni", Vector3(-7.0 * m, 2.1, zz), Color(0.86, 0.94, 1.0), 0.34 if not held else 0.12, 5.5, {"att": 1.0, "fog": 0.2, "spec": 0.4, "shadow": true, "cube": true, "size": 0.05})
		_b(c, "g.day", -7.06, 2.43, zz - 0.3, -6.94, 2.445, zz + 0.3, 0.0, "t")
	# (jib doors: a cloth on the passage's side, the panelling on the rooms')
	for zz: float in ([-1.25] if held else [-1.25, -48.0]):
		var cu := "curtain_j%d" % int(-zz)
		Parts.curtain(k.part(cu, 0.0), "blkc", 1.04, 2.28, 4, 0.03, zz)
		k.put(cu, _at(c, x0 + 0.65, 2.3, zz, -1.0))
	if held:
		return
	# (at the head of it, before the jib door, a lamp of the house's own: whoever carries a tray has light to turn the handle by)
	k.put(Parts.bowl(k, 0.24, 0.10), k.at(Vector3(-7.0 * m, h - 0.02, -3.20)))
	k.shadeless(Parts.bowl(k, 0.24, 0.10))      # (its lamp hangs below it, clear of the glass: the rim drew a dotted ring on the ceiling)
	z.call("omni", Vector3(-7.0 * m, h - 0.46, -3.20), Color(1.0, 0.82, 0.56), 1.0, 6.0, {"att": 1.0, "fog": 0.3, "spec": 0.12, "shadow": true, "cube": true, "size": 0.05, "name": "HeadLamp"})
	_lamp_room(c, x1, x0, h, zb)
	_b(c, "g.cyan", x0 - 0.012, 0.30, -44.0, x0, 0.345, -36.4, 0.0, "e")
	_b(c, "ancd", x1 + 0.45, 0.002, zb, x1 + 0.50, 0.010, dz - 0.95, 0.0, "b")
	_b(c, "ancd", x1 + 0.90, 0.002, zb, x1 + 0.95, 0.010, dz - 0.95, 0.0, "b")
	for q in 3:       # the cradles: a clamp, a lead, a small lamp that says asleep
		var zz := dz - 0.95 - 6.5 - 2.3 * q
		_b(c, "brzb", x1 - 0.90, 1.30, zz - 0.45, x1 - 0.70, 1.42, zz + 0.45, 0.01)
		_s(c, x1 - 1.30, 0.0, zz - 0.66, x1 - 0.70, 2.3, zz + 0.66)      # (its back had nothing to it: one stepped into a cradle, and on, out of the house)
		_b(c, "g.neph" if q != 1 else "g.off", x1 - 0.90, 1.80, zz - 0.05, x1 - 0.86, 1.86, zz + 0.05, 0.0)
		k.tube("blkc", Kit.bend(PackedVector3Array([Vector3((x1 - 0.85) * m, 1.36, zz + 0.3), Vector3((x1 - 0.62) * m, 0.8, zz + 0.35), Vector3((x1 - 0.85) * m, 0.12, zz + 0.4)]), 0.2), 0.016, 6)


## what there is at the end of a way for servants: another servant's room, no deeper than a cupboard, its door ajar and its lamp lit
static func _lamp_room(c: Dictionary, x1: float, x0: float, h: float, zb: float) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var a := -7.44
	var b := -6.56
	var y := 2.12
	for q: Array in [[x1, 0.0, a, h], [b, 0.0, x0, h], [a, y, b, h]]:
		k.quad("anc", Vector3(float(q[0]) * m, q[1], zb), Vector3(float(q[2]) * m, q[1], zb), Vector3(float(q[2]) * m, q[3], zb), Vector3(float(q[0]) * m, q[3], zb), Vector3(0, 0, 1))
	_b(c, "brzb", a - 0.06, 0.0, zb - 0.10, a + 0.015, y + 0.06, zb + 0.05, 0.006, "b")
	_b(c, "brzb", b - 0.015, 0.0, zb - 0.10, b + 0.06, y + 0.06, zb + 0.05, 0.006, "b")
	_b(c, "brzb", a + 0.015, y - 0.015, zb - 0.10, b - 0.015, y + 0.06, zb + 0.05, 0.006, "ew")
	# inside: a shelf with three folded cloths, a hook with nobody's cape on it, a stool
	var d := zb - 0.62
	k.quad("cream", Vector3((a - 0.1) * m, 0, d), Vector3((b + 0.1) * m, 0, d), Vector3((b + 0.1) * m, h, d), Vector3((a - 0.1) * m, h, d), Vector3(0, 0, 1))
	for s: Array in [[a - 0.1, 1.0], [b + 0.1, -1.0]]:
		k.quad("cream", Vector3(float(s[0]) * m, 0, d), Vector3(float(s[0]) * m, 0, zb - 0.02), Vector3(float(s[0]) * m, h, zb - 0.02), Vector3(float(s[0]) * m, h, d), Vector3(float(s[1]) * m, 0, 0))
	k.flat("anc", _rect(c, a - 0.1, d, b + 0.1, zb), 0.001)
	k.flat("cream", _rect(c, a - 0.1, d, b + 0.1, zb), h - 0.02, false)
	_b(c, "wood", a - 0.1, 1.46, d, b + 0.1, 1.49, d + 0.24, 0.0, "n")
	for j in 3:
		_b(c, ["felt", "musl", "felt"][j], -7.36 + 0.27 * j, 1.49, d + 0.03, -7.13 + 0.27 * j, 1.555 + 0.02 * (j % 2), d + 0.21, 0.012, "b")
	k.lathe_z("brass", Vector3(-6.72 * m, 1.36, d), 0.012, 0.09, 8)
	# the leaf, forty-eight degrees open, toward whoever comes
	k.push(Transform3D(Basis(Vector3.UP, deg_to_rad(-48.0) * m), Vector3(a * m, 0, zb + 0.03)))
	var w := b - a - 0.02
	var lx := [minf(0.0, w * m), maxf(0.0, w * m)]
	k.bx("wood", lx[0], 0.012, -0.045, lx[1], y - 0.02, 0.0, 0.006, "")
	for q: Array in [[0.16, 0.92], [1.06, 1.94]]:
		k.bx("woods", float(lx[0]) + 0.13, q[0], -0.052, float(lx[1]) - 0.13, q[1], 0.007, 0.004, "")
	k.ball("brass", Vector3((w - 0.07) * m, 1.02, 0.035), 0.026, 10)
	k.pop()
	k.sol_box(minf(a * m, -6.84 * m), 0.0, zb, maxf(a * m, -6.84 * m), y, zb + 0.70)
	_s(c, x1 - 0.3, 0.0, zb - 0.9, x0 + 0.3, h, zb)
	k.put(Parts.bowl(k, 0.24, 0.10), k.at(Vector3(-7.0 * m, h - 0.02, zb - 0.34)))
	z.call("omni", Vector3(-7.0 * m, h - 0.46, zb - 0.30), Color(1.0, 0.82, 0.56), 1.5, 6.5, {"att": 1.0, "fog": 0.5, "spec": 0.15, "shadow": true, "cube": true, "size": 0.05})


## the windows of the rooms one can come to
static func _windows(c: Dictionary) -> Array:
	return LANCETS.filter(func(l: Array) -> bool: return not c["held"] or float(l[0]) > -25.0)


# ------------------------------------------------------------------ glass, grids and shutters in the lancets
static func _lancets(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var m: float = c["m"]
	var z: Node3D = c["z"]
	var held: bool = c["held"]
	var sh: Array = []
	for l: Array in _windows(c):
		var zz: float = l[0]
		var w: float = l[1]
		var y: float = l[2]
		var h: float = l[3]
		var op := {"s": 0.0, "w": w, "y": y, "h": h, "head": "step", "n": l[4], "rise": l[5]}
		k.push(_at(c, HX + 1.22, 0.0, zz, -1.0))
		Parts.tracery(k, "brz", op, 3, 0.95, 0.045, 0.09)
		k.quad("glass", Vector3(-w * 0.5, y, -0.06), Vector3(w * 0.5, y, -0.06), Vector3(w * 0.5, y + h, -0.06), Vector3(-w * 0.5, y + h, -0.06), Vector3.BACK)
		k.pop()
		for s: float in [-1.0, 1.0]:      # a leaf each side, hinged at the jamb, folded back into the reveal by day
			var q := Kit.new()
			var lw := w * 0.5 - 0.045       # (shut, they leave a slit of nine centimetres)
			var n := int(h / 1.35)
			q.bx("wood", 0.0, 0.0, -0.02, 0.06, h, 0.02, 0.0)
			q.bx("wood", lw - 0.06, 0.0, -0.02, lw, h, 0.02, 0.0)
			for j in n + 1:
				q.bx("wood", 0.06, (h - 0.08) * j / n, -0.02, lw - 0.06, (h - 0.08) * j / n + 0.08, 0.02, 0.0, "ew")
			q.bx("velv", 0.05, 0.03, -0.008, lw - 0.05, h - 0.03, 0.008, 0.0, "tbew")
			var hinge: Transform3D = _at(c, HX + 0.50, y, zz, -1.0) * Transform3D(Basis(Vector3.UP, 0.0 if s < 0.0 else PI), Vector3(s * w * 0.5, 0, 0))
			var node: Node3D = z.call("mover", "Shutter%d" % sh.size(), q, hinge)
			sh.append([node, zz, hinge, s])
			if not held:
				node.transform = hinge * Transform3D(Basis(Vector3.UP, s * PI * 0.49), Vector3.ZERO)
	c["shutters"] = sh


## the wall the sun may not pass, and the sun
static func _light(c: Dictionary) -> void:
	var z: Node3D = c["z"]
	var m: float = c["m"]
	var held: bool = c["held"]
	var co: Array = z.get("cast_only")
	var box := func(z0: float, z1: float, y0: float, y1: float) -> void:
		co.append([Transform3D(Basis.IDENTITY, Vector3(m * (HX + TW * 0.5 + 0.06), (y0 + y1) * 0.5, (z0 + z1) * 0.5)), Vector3(TW - 0.10, y1 - y0, absf(z1 - z0))])
	var prev := 14.0
	for l: Array in _windows(c):
		var zz: float = l[0]
		var hw: float = float(l[1]) * 0.5
		box.call(prev, zz + hw, -1.0, 26.0)
		box.call(zz + hw, zz - hw, -1.0, l[2])
		box.call(zz + hw, zz - hw, float(l[2]) + float(l[3]), 26.0)
		for r: Array in Kit._op_rows({"s": 0.0, "w": l[1], "y": l[2], "h": l[3], "head": "step", "n": l[4], "rise": l[5]}, 0.0):
			if float(r[2]) < hw - 0.01:
				box.call(zz + hw, zz + float(r[2]), r[0], r[1])
				box.call(zz - float(r[2]), zz - hw, r[0], r[1])
		prev = zz - hw
	box.call(prev, -74.0, -1.0, 26.0)
	var S := Vector3(m * 0.8769, 0.3827, -0.2910)
	# (one lamp over the whole suite laid its shadow map across 67 m, 65 mm a point, and every edge of the light was a staircase. So there
	# are two, each as wide as the windows it is for)
	for q: Array in ([["Ten", -13.0, 6.3, 4.6]] if held else [["Ten", -13.0, 6.3, 4.6], ["TenOn", -52.75, 4.6, 2.75]]):
		var to := Vector3(m * HX, q[2], q[1])
		var sun: Light3D = z.call("spot", to + S * 150.0, to, Color(1.0, 0.80, 0.50), 6.4, 230.0, q[3], {"shadow": true, "fog": 0.0, "att": 0.0, "edge": 0.12, "size": 1.3, "soft": 0.035, "gi": 0.6, "spec": 0.35, "bias": 0.03, "nbias": 0.8, "blur": 0.8, "name": q[0]})
		# what it lights in the air: in the antechamber and in the audience room, or in the library. (The two windows behind the screen light
		# what is behind the screen)
		var fr := Transform3D(Basis(Vector3(0, 0, -m), Vector3.UP, Vector3(m, 0, 0)), Vector3(m * HX, 0, 0))
		for r: Array in ([["AirOn", [5, 6, 7], -58.5, -47.0, 8.2]] if q[0] == "TenOn" else [["AirIn", [0], -7.5, 0.0, 8.5], ["Air", [1, 2, 3, 4], -24.5, -8.5, 14.4]]):
			var ws := []
			for j: int in r[1]:
				var l: Array = LANCETS[j]
				ws.append([-m * float(l[0]), l[1], l[2], l[3], l[5], l[4]] + ([-m * -24.5, -m * SCREEN] if float(l[0]) < SCREEN and j < 5 else []))
			# (in the antechamber one stands in it, and it lies between the eye and the masks: a third)
			var air: MeshInstance3D = z.call("shafts", r[0], fr, ws, sun, Vector3(-HX, 0, r[2]), Vector3(HX, r[4], r[3]), {"thick": TW, "k": 0.0012 if r[0] == "AirIn" else 0.0036})
			if air != null and held:
				(c.get_or_add("air", []) as Array).append(air.material_override)
	var warm := Color(1.0, 0.76, 0.48)
	# the antechamber
	_lit(c, z.call("omni", Vector3(0, 5.6, -3.75), warm, 1.7, 10.5, {"att": 1.0, "fog": 0.5, "spec": 0.4, "shadow": true, "size": 0.1, "cube": true}), -3.0)
	for q: Array in [[Vector3(0, 5.14, -0.13), Vector3(0, 1, 0.32), 9.4], [Vector3(0, 5.14, -7.37), Vector3(0, 1, -0.32), 9.4], [Vector3(-m * 4.87, 5.14, -3.75), Vector3(-m * 0.32, 1, 0), 7.0], [Vector3(m * 4.87, 5.14, -3.75), Vector3(m * 0.32, 1, 0), 7.0]]:
		_lit(c, z.call("area", q[0], q[1], q[2], 0.10, Color(1.0, 0.83, 0.58), 5.2, 5.0, {"spec": 0.1, "fog": 0.2, "far": 30.0}), -3.6)
	_lit(c, z.call("area", Vector3(-m * 4.72, 4.0, -3.95), Vector3(-m * 0.22, -1, 0), 3.2, 0.10, warm, 9.0, 4.2, {"spec": 0.4, "fog": 0.3}), -4.0)
	for x: float in [-4.35, 4.35]:
		_lit(c, z.call("omni", Vector3(x, 2.05, -7.0 if x * m > 0.0 else -0.62), warm, 1.5, 6.4, {"att": 1.0, "fog": 0.2, "spec": 0.2, "shadow": true, "cube": true, "size": 0.06}), -3.5)      # (without a shadow it lit the servants' passage, through the wall)
	_lit(c, z.call("spot", Vector3(-m * (HX + 0.21), 2.70, -6.72), Vector3(-m * (HX - 0.75), 0.2, -6.35), Color(1.0, 0.84, 0.60), 2.8, 4.4, 50.0, {"shadow": true, "size": 0.04, "fog": 0.2, "spec": 0.2, "att": 0.8, "edge": 0.9, "name": "Niche"}), -4.5)
	# (and down through the foot of the lantern: its own bottom plate, a hand under the lamp in it, kept the whole floor in shadow)
	_lit(c, z.call("spot", Vector3(0, 5.36, -3.75), Vector3(0, 0.0, -3.76), Color(1.0, 0.84, 0.60), 2.0, 9.5, 58.0, {"shadow": true, "fog": 0.3, "spec": 0.12, "att": 0.8, "edge": 1.3, "size": 0.12, "blur": 1.4, "name": "Under"}), -3.5)
	# (on the leaves of the door one goes on by, from the beam before it: where to)
	_lit(c, z.call("spot", Vector3(0, 7.9, -4.6), Vector3(0, 2.0, -7.5), Color(1.0, 0.82, 0.56), 5.0, 9.0, 21.0, {"shadow": true, "fog": 0.2, "spec": 0.8, "att": 0.7, "edge": 0.9, "size": 0.06, "name": "OnDoor"}), -3.5)
	# the audience room: the lit stone in front, the bare lamp behind it
	_lit(c, z.call("area", Vector3(0, 3.6, SCREEN + 0.10), Vector3(0, 0, 1), 6.0, 5.5, Color(1.0, 0.64, 0.33), 0.16, 14.0, {"fog": 0.7, "spec": 0.3}), -15.0)
	_lit(c, z.call("spot", Vector3(0, 0.10, GIANT_Z - 1.15), Vector3(0, 0.10 + 0.574, GIANT_Z - 1.15 + 0.819), Color(1.0, 0.78, 0.50), 5.5, 15.0, 74.0, {"att": 0.5, "edge": 0.3, "fog": 1.2, "spec": 0.0, "shadow": true, "size": 0.015, "blur": 1.3, "name": "BareLamp"}), -17.0)
	_lit(c, z.call("area", Vector3(0, 3.8, SCREEN - 0.12), Vector3(0, 0, -1), 6.0, 5.5, Color(1.0, 0.78, 0.54), 0.13, 12.0, {"fog": 0.2, "spec": 0.12}), -17.0)
	for zz: float in [-12.4, -20.6]:
		_lit(c, z.call("omni", Vector3(0, 8.4, zz), warm, 0.8, 9.6, {"att": 1.0, "fog": 0.4, "spec": 0.0}), zz)      # (no lamp hangs there, so the lit stone has none to show)
	# (on the robe, from the head of the screen: a white light, so that leaf is seen to be leaf and damask green)
	_lit(c, z.call("spot", Vector3(m * 0.85, 4.5, SCREEN - 0.35), Vector3(0, 1.42, GIANT_Z), Color(1.0, 0.94, 0.86), 3.4, 7.5, 19.0, {"shadow": true, "fog": 0.2, "att": 0.6, "edge": 0.6, "size": 0.05, "spec": 0.6, "name": "OnTheRobe"}), -17.0)
	for s: float in [-1.0, 1.0]:
		_lit(c, z.call("omni", Vector3(s * 4.15, 2.45, -15.3), warm, 0.5, 4.2, {"att": 1.2, "fog": 0.4, "spec": 0.3}), -14.0)
	if held:
		# (what comes from under the door that is tied: it is there whether the suite is awake or not)
		z.call("area", Vector3(0, 0.030, -24.93), Vector3(0, 0.10, 1), 2.3, 0.03, Color(1.0, 0.80, 0.50), 9.0, 2.6, {"fog": 0.6, "spec": 0.10, "nogi": true, "name": "Under"})
		z.call("omni", Vector3(0.18, 1.10, -24.86), Color(1.0, 0.82, 0.54), 0.05, 0.7, {"att": 1.0, "fog": 0.0, "spec": 0.0, "nogi": true})
	else:
		_light_on(c)
	# the bedchamber
	# (the day in its own court does not wait for anybody to wake)
	z.call("area", Vector3(-12.85 * m, 2.35, -24.28), Vector3(0, -0.12, 1), 3.3, 3.4, Color(0.80, 0.90, 1.0), 0.50, 13.0, {"fog": 0.7, "spec": 0.5, "shadow": true, "blur": 3.0, "name": "Court"})      # (a window's shadows are soft: at 1 every pilaster it grazes had teeth)
	if held:      # (what white panelling gives back to the wall the window is in: a third of what the others have. The grid of the bounce is too coarse for it, and it was a black wall in a white room)
		z.call("area", Vector3(-12.85 * m, 2.6, -13.1), Vector3(0, 0, -1), 7.4, 4.4, Color(0.80, 0.90, 1.0), 0.055, 11.9, {"fog": 0.0, "spec": 0.0, "nogi": true, "name": "WhiteWalls"})
	z.call("omni", Vector3(-12.85 * m, 4.4, -25.7), Color(0.88, 0.94, 1.0), 1.1, 4.0, {"att": 0.8, "fog": 0.0, "spec": 0.0})
	for x: float in [-9.02, -16.68]:
		_lit(c, z.call("area", Vector3(x * m, 4.56, -18.75), Vector3((-0.55 if x > -12.0 else 0.55) * m, 1, 0), 10.4, 0.12, warm, 5.0, 6.0, {"spec": 0.1, "fog": 0.2}), -19.0)
	_lit(c, z.call("spot", Vector3(-17.05 * m, 3.02, -20.5), Vector3(-17.34 * m, 1.0, -20.5), Color(1.0, 0.86, 0.66), 5.0, 3.4, 34.0, {"fog": 0.4, "spec": 0.3, "name": "Robe"}), -20.0)
	for x: float in [-9.15, -16.55]:
		for zz: float in [-19.05, -21.95]:
			_lit(c, z.call("omni", Vector3(x * m, 2.35, zz), warm, 0.30, 3.2, {"att": 1.1, "fog": 0.2, "spec": 0.3}), -20.0)
	if not held:
		for x: float in [-11.15, -14.55]:
			z.call("omni", Vector3(x, 1.80, -13.72), warm, 0.55, 5.0, {"att": 1.1, "fog": 0.3, "spec": 0.3, "shadow": true, "cube": true, "size": 0.05})
		z.call("spot", Vector3(-12.85, 3.55, -14.42), Vector3(-12.85, 0.7, -14.75), Color(1.0, 0.84, 0.62), 2.6, 5.0, 44.0, {"fog": 0.6, "spec": 0.2, "edge": 0.8, "name": "Crown"})
		# the room behind the panel: one lamp, whiter than any in the suite; and the line of it that falls out along the wall
		z.call("spot", LAMP + Vector3(0, -0.01, 0), LAMP - Vector3(0, 1, 0), Color(1.0, 0.955, 0.89), 1.30, 4.6, 77.0, {"att": 0.8, "edge": 0.55, "fog": 0.1, "spec": 0.3, "shadow": true, "size": 0.02, "name": "Cell"})
		z.call("omni", LAMP + Vector3(0, 0.16, 0), Color(1.0, 0.93, 0.85), 0.24, 3.4, {"att": 0.9, "fog": 0.0, "spec": 0.0})      # (what comes through the porcelain)
		var gap := Vector3(JIB + 0.47, 1.22, float(BED[2]) - 0.10)
		z.call("area", gap, Vector3(0.80, 0, -0.60), 0.13, 2.3, Color(1.0, 0.955, 0.89), 1.1, 3.4, {"fog": 0.5, "spec": 0.2, "shadow": true, "name": "Ajar"})
	z.call("bounce", Vector3(-m * 6.0, 7.0, -12.4 if held else -29.2), Vector3(26.5, 17.0, 29.4 if held else 63.0), {"interior": true, "energy": 0.52 if held else 0.40, "prop": 0.55, "sub": VoxelGI.SUBDIV_128})
	var rooms: Array = [[Vector3(0, 4.4, -3.75), Vector3(10.6, 9.4, 8.6), -2.6], [Vector3(0, 7.0, -16.5), Vector3(10.6, 15.0, 16.8), -5.2], [Vector3(-12.85 * m, 2.6, -18.75), Vector3(8.6, 5.4, 11.8), -0.9]]
	if not held:
		rooms.append_array([[Vector3(0, 3.0, -30.75), Vector3(5.4, 6.4, 11.4), -1.3], [Vector3(0, 4.0, -41.6), Vector3(9.4, 8.6, 9.2), -2.2], [Vector3(0, 4.4, -52.75), Vector3(10.6, 9.4, 12.4), -2.6], [Vector3(-15.85, 1.25, -10.75), Vector3(2.5, 2.7, 3.1), 0.2]])
	for q: Array in rooms:
		z.call("probe", q[0], q[1], {"off": Vector3(0, q[2], 1.2 if (q[1] as Vector3).z > 4.0 else 0.0), "far": 40.0, "blend": 0.5 if (q[1] as Vector3).z > 4.0 else 0.2})
	z.call("dust", Vector3(0, 4.0, -16.0), Vector3(9.0, 9.0, 16.0), 300 if held else 160, Color(1.0, 0.92, 0.74), 0.014)
	if not held:
		z.call("dust", Vector3(0, 3.0, -52.7), Vector3(9.0, 7.0, 11.0), 140, Color(1.0, 0.92, 0.74), 0.012)


## the lamps of the three rooms beyond the audience room, which only the kept suite can be walked into
static func _light_on(c: Dictionary) -> void:
	var z: Node3D = c["z"]
	var m: float = c["m"]
	var warm := Color(1.0, 0.76, 0.48)
	# the heads
	# (from an arm over each, before it and above: a bare lamp beside a niche stood in the polished stone as a white egg, eight to a side)
	for j in 4:
		var zz := -26.92 - 2.55 * j
		for s: float in [-1.0, 1.0]:
			z.call("spot", Vector3(s * 1.70, 3.14, zz), Vector3(s * 2.55, 1.66, zz), Color(1.0, 0.86, 0.66), 4.2, 3.2, 36.0, {"att": 0.9, "fog": 0.3, "spec": 0.35, "edge": 0.7})
			z.call("spot", Vector3(s * 1.70, 4.97, zz), Vector3(s * 2.50, 3.80, zz), Color(1.0, 0.86, 0.66), 2.6, 2.8, 36.0, {"att": 0.9, "fog": 0.2, "spec": 0.3, "edge": 0.7})
	# and the ceiling, lit from behind its lowest step, so that there is something over all this black, and something for it to give back;
	# the names, and with them the foot of the wall and the brass in the floor
	for s: float in [-1.0, 1.0]:
		z.call("area", Vector3(s * 2.17, 0.955, -30.75), Vector3(-s * 0.45, -1, 0), 10.2, 0.03, Color(1.0, 0.84, 0.60), 6.5, 3.2, {"spec": 0.10, "fog": 0.2, "far": 30.0, "name": "Names"})
		z.call("area", Vector3(s * 2.12, 5.10, -30.75), Vector3(-s * 0.42, 1, 0), 10.0, 0.10, Color(1.0, 0.84, 0.60), 6.0, 5.0, {"spec": 0.05, "fog": 0.1, "far": 40.0})
	z.call("area", Vector3(0, 4.92, -30.75), Vector3.DOWN, 2.6, 9.4, Color(1.0, 0.86, 0.66), 0.55, 6.5, {"spec": 0.0, "fog": 0.1, "far": 40.0, "nogi": true, "name": "Wash"})      # (no gloss: it is what the ceiling gives back)
	# the visor's room
	_lit(c, z.call("spot", Vector3(VC.x, 7.8, VC.y), Vector3(VC.x, 0.0, VC.y), Color(0.95, 0.97, 1.0), 4.0, 10.0, 24.0, {"shadow": true, "fog": 2.2, "att": 0.6, "edge": 0.6, "size": 0.2, "name": "Eye"}), -40.0)
	_lit(c, z.call("omni", Vector3(VC.x, 3.3, VC.y), Color(1.0, 0.74, 0.46), 0.5, 7.0, {"att": 1.0, "fog": 0.4, "spec": 0.5}), -41.0)
	# the library
	for zz: float in [-49.3, -56.2]:
		_lit(c, z.call("omni", Vector3(0.55 * m, 6.7, zz), warm, 0.95, 9.0, {"att": 1.0, "fog": 0.2, "spec": 0.3, "shadow": true, "cube": true, "size": 0.12}), zz)
	_lit(c, z.call("area", Vector3(0.55 * m, 2.03, -52.6), Vector3.DOWN, 0.28, 1.9, Color(1.0, 0.86, 0.62), 5.0, 4.6, {"fog": 0.3, "spec": 0.3, "name": "OverTheTable"}), -52.0)
	# (under the edge of the gallery, on the backs of the books; and on those above from its rail)
	_lit(c, z.call("area", Vector3(-m * 3.80, 4.12, -52.3), Vector3(-m * 0.62, -1, 0), 10.0, 0.08, Color(1.0, 0.84, 0.60), 5.0, 5.0, {"fog": 0.1, "spec": 0.15, "far": 40.0}), -52.0)
	_lit(c, z.call("area", Vector3(-m * 3.85, 7.90, -52.0), Vector3(-m * 0.75, -1, 0), 9.0, 0.08, Color(1.0, 0.84, 0.60), 3.4, 4.4, {"fog": 0.1, "spec": 0.15, "far": 40.0}), -52.0)
	_lit(c, z.call("spot", Vector3(-m * 2.4, 6.4, -54.6), Vector3(0, 2.4, -59.1), Color(1.0, 0.80, 0.52), 5.0, 9.0, 24.0, {"fog": 0.6, "spec": 0.8, "name": "Orans"}), -57.0)
	_lit(c, z.call("omni", Vector3(0.55 * m, 1.35, -51.2), Color(0.8, 1.0, 0.85), 0.35, 2.6, {"att": 1.2, "fog": 0.2, "spec": 0.3}), -52.0)


# ------------------------------------------------------------------ who keeps it
static func _people(c: Dictionary) -> void:
	var z: Node3D = c["z"]
	var m: float = c["m"]
	var k: Kit = c["k"]
	if c["held"]:
		var a := Servant.steward(z, "Steward", _at(c, -HX - 0.55, 0.0, -6.72, 1.0), {"cloth": "dam", "glow": "g.h0"})
		a["bow"] = 1.0
		c["steward"] = a
	else:
		Servant.beat(z, Servant.steward(z, "Steward", k.at(Vector3(m * 3.2, 0, -10.5)), {"cloth": "dam", "holds": "tea"}), PackedVector3Array([Vector3(-m * 3.4, 0, -5.9), Vector3(-m * 1.9, 0, -4.6), Vector3(0, 0, -5.4), Vector3(0, 0, -9.6), Vector3(m * 4.25, 0, -13.4), Vector3(m * 4.30, 0, -18.0), Vector3(m * 1.9, 0, -19.6)]), 0.5, 14.0, 0.5)
		Servant.stand(z, Servant.steward(z, "Librarian", k.at(Vector3(m * 3.1, 0, -57.0), -m * 0.5), {"cloth": "velv", "sash": "dam", "holds": "lamp", "s": 0.95}))
		# in its cradle in the passage, one that is always asleep
		var s := Servant.steward(z, "Cradled", _at(c, -8.2, 0.0, -27.95, 1.0), {"cloth": "blkc", "sash": "velv", "glow": "g.off", "s": 0.93})
		(s["head"] as Node3D).rotation = Vector3(0.42, 0.0, 0.0)


static func _uses(c: Dictionary) -> void:
	var z: Node3D = c["z"]
	var m: float = c["m"]
	var held: bool = c["held"]
	var host: Node = z.get("host")
	z.call("use", Vector3(-m * 4.8, 1.7, -3.95), "Look along the pegs" if held else "Look along the faces", func(_c: Dictionary) -> bool:
		if held:
			host.call("toast", "Twenty-four bare pegs", "Behind each of them the velvet is clean, in the shape of a face. They went out on one morning, all twenty-four, to look for somebody; and they were wearing what they were looking for. It reached my desk as twenty-four pairs of winter boots. I queried the boots.", 10.0)
		else:
			host.call("toast", "Twenty-three are the same face", "The proxies of this suite all wear their Heir's, and so there it hangs, twenty-three times. It is a young face. One peg is empty, and it is at my height. I stood before it for longer than I had meant to.", 8.0)
		return true, {"sub": "Twenty-four pegs", "reach": 3.0, "box": [minf(-m * 5.36, -m * 4.90), 1.30, -5.75, maxf(-m * 5.36, -m * 4.90), 3.65, -2.15]})
	z.call("use", Vector3(0, 1.1, -14.7), "Address the Heir", func(_c: Dictionary) -> bool:
		if held and not host.call("has", "held_awake"):
			host.call("toast", "Nobody", "The screen stands open. Behind the chair there is a door that has been tied shut, and there is light under it.", 7.0)
		else:
			host.call("toast", "“It is in hand.”", "What the lamp throws on the stone is a chair. The voice is kind all the same, and comes from everywhere. It has been in hand for eleven years, whatever it is." if held else "The voice is kind, and comes from everywhere. The giant on the stone did not move. I had not asked for anything.", 9.0)
		return true, {"sub": "One kneels, and looks at the lower edge of the screen", "reach": 2.8})
	z.call("use", Vector3(0, 1.45, GIANT_Z + 0.5), "Look at the giant", func(_c: Dictionary) -> bool:
		if held and host.call("has", "held_awake"):
			host.call("set_flag", "bird_chair", true)
			host.call("toast", "Nobody is on it", "A chair, and on the seat a bird folded out of a petition, no longer than my hand. On the floor behind it there is a lamp. There was never any more to the giant than that, and here they have not troubled to pretend. I left the bird folded. It had not been put there for me.", 11.0)
			return true
		host.call("toast", "Nobody is in it", "A robe on a frame, two gloves, a face. On the floor behind it there is a lamp. I put a hand up one of the sleeves, and there is nothing in there as far as the elbow. The frame is one of ours. I passed it as “clothes-horse, large”." if not held else "Under the sheet there is a chair. There is something on the seat, too small to be a cushion.", 9.0)
		return true, {"sub": "It is this high", "reach": 2.6})
	if held:
		z.call("use", Vector3(0.18, 1.2, -24.9), "Look through the keyhole", func(_c: Dictionary) -> bool:
			host.call("toast", "One lamp", "It burns at the far end of a gallery, in front of one covered head. There is oil in a lamp like that for a single night. The oldest of the ribbons is eleven years old.", 11.0)
			return true, {"sub": "Eleven ribbons through the handles: ten of them yellowed, one white", "reach": 2.4})
		z.call("use", Vector3(-12.85 * m, 0.9, CHAIR), "Read the letter", func(_c: Dictionary) -> bool:
			host.call("toast", "To whoever opens this", "“The suite is ready.” It is dated the day after the Heir left, and every day since; this is the last of four thousand. Whoever puts it here each morning sits down to look at the tree. The seat is worn.", 11.0)
			return true, {"sub": "One chair, with its back to where the bed was", "reach": 2.4})
		z.call("use", Vector3(-17.0 * m, 1.3, -20.5), "Look at the stand", func(_c: Dictionary) -> bool:
			host.call("toast", "The only thing that was taken", "The rug has been rolled up and numbered, and the bed, and the curtains. What hung here was gone before anybody came to put it away. It would have fitted somebody nine years old.", 10.0)
			return true, {"sub": "A stand for a small robe", "reach": 2.8})
		return
	z.call("use", Vector3(VC.x - 2.9 * m, 1.0, VC.y + 1.7), "Look along the stands", func(_c: Dictionary) -> bool:
		host.call("toast", "Eight birthdays", "Every stand is as high as somebody's eyes were that year. The glass is wider each time, and each time a shade darker. I bent down to the first. It is the colour of honey, and through it the room looks as one would wish it to. The ninth is on the steps.", 10.0)
		return true, {"sub": "The first comes up to my hip", "reach": 2.8})
	z.call("use", Vector3(VC.x, 1.6, VC.y), "Look through the visor", func(_c: Dictionary) -> bool:
		host.call("set_flag", "visor", not bool(host.call("has", "visor")))
		host.call("toast", "Behind the glass" if host.call("has", "visor") else "Without it", "Everybody in the building is a number and a colour of light. The ones without a number are not shown. I looked down at my own hands, and they were not there." if host.call("has", "visor") else "They are there again, and so are my hands.", 8.0)
		return true, {"sub": "It has been made for one head", "reach": 2.6})
	z.call("use", Vector3(-17.0, 1.3, -20.5), "Look at the robe", func(_c: Dictionary) -> bool:
		host.call("toast", "Cut for somebody nine years old", "It was pressed this morning, as it has been every morning for eleven years. Under the iron the cloth has grown so thin that one can see the stand through it.", 8.0)
		return true, {"sub": "It is the smallest thing in the suite", "reach": 2.8})
	z.call("use", Vector3(-15.86, 1.0, -10.2), "Lay a hand on it", func(_c: Dictionary) -> bool:
		host.call("toast", "It is warm", "The great bed is made every morning, and nobody has had to unmake it. On the hook is the twenty-fourth face. Whoever slept here has gone out without it.", 10.0)
		return true, {"sub": "An ancestors' ward bed, in a room that is on no plan", "reach": 2.6})
	z.call("use", Vector3(m * 0.55, 1.0, -51.4), "Read the letter", func(_c: Dictionary) -> bool:
		host.call("toast", "To the occupant", "“Honoured Heir: the petition you sent us in your ninth year is in hand.” It is signed by this suite's own proxy. So they answer one another in the same way. I had always thought that it was only us.", 10.0)
		return true, {"sub": "The capsule beside it has not been opened", "reach": 2.6})
	z.call("use", Vector3(m * 0.55, 1.1, -53.0), "Look at the model", func(_c: Dictionary) -> bool:
		host.call("toast", "One to six hundred and forty", "One window is lit, the size of a grain, two thirds of the way up the north-east point. The rest is dark, which is not a mistake of the model's. I looked for my own window, out beyond the edge of the table, and found that I was looking at the floor.", 8.0)
		return true, {"sub": "The Sanctum, in alabaster", "reach": 2.4})


# ------------------------------------------------------------------ the held suite, and its waking
static func _held(c: Dictionary) -> void:
	var z: Node3D = c["z"]
	var m: float = c["m"]
	var host: Node = z.get("host")
	var mats: Object = z.get("mats")
	var st := {"t": -1.0}
	var span := 16.0
	var rate := 58.0 / span
	for w: Array in c["wake"]:
		(w[0] as Light3D).light_energy = 0.0
	var glass: Array = []
	for j in GL.size():
		glass.append([mats.call("mat", GL[j]), [-3.5, -14.0, -30.0, -41.0, -52.0, -20.0][j], 2.6])
	for q: Array in [["onyx.held", 2.5], ["onyx.hback", 0.7]]:
		glass.append([mats.call("mat", q[0]), -60.0, q[1]])
	for q: String in ["ony.nh", "ony.bh"]:
		glass.append([mats.call("mat", q), -30.0, 0.55])
	for g: Array in glass:
		(g[0] as ShaderMaterial).set_shader_parameter("energy", 0.0)
	# asleep, all there is comes round the edges of the shutters: the sky, cold, a blade of it at every window
	var slits: Array = []
	var line := Kit.new()
	for l: Array in _windows(c):
		var a: Light3D = z.call("area", Vector3(m * (HX + 0.40), float(l[2]) + float(l[3]) * 0.5, l[0]), Vector3(-m, -0.12, 0.0), 0.16, float(l[3]), Color(0.52, 0.72, 1.0), 1.0, 13.0, {"fog": 2.4, "spec": 0.0, "live": true, "nogi": true})
		slits.append([a, 4.2])
		# (what one sees of it is the gap between the leaves, the height of the window; and what the floor shows is that)
		line.quad("g.slit", Vector3(m * (HX + 0.47), l[2], float(l[0]) - 0.045), Vector3(m * (HX + 0.47), l[2], float(l[0]) + 0.045), Vector3(m * (HX + 0.47), float(l[2]) + float(l[3]) - 0.02, float(l[0]) + 0.045), Vector3(m * (HX + 0.47), float(l[2]) + float(l[3]) - 0.02, float(l[0]) - 0.045), Vector3(-m, 0, 0))
	var gaps: Node3D = z.call("mover", "Gaps", line, Transform3D.IDENTITY)
	# ... and what little of it crosses the antechamber to the wall of pegs, or nobody would see where the masks have hung: the cloth is darker there
	slits.append([z.call("area", Vector3(m * (HX - 0.30), 2.6, -3.95), Vector3(-m, -0.05, 0.0), 1.2, 3.0, Color(0.55, 0.74, 1.0), 0.0, 12.0, {"fog": 0.0, "spec": 0.0, "live": true, "nogi": true, "name": "Pegs"}), 1.7])
	# (a gap a finger wide lets a thirtieth of the sun's disc through: spread over the sheets that is not a light but a grain of dots, one here, one
	# there. While the shutters are shut the sun is a point, and draws a line)
	var ten: Light3D = z.get_node("Ten")
	var broad := ten.light_size
	# the bounce was baked with the lamps lit: asleep, there is none to speak of, in the rooms or in their dust
	var air := func(k: float) -> void:
		var gi: VoxelGI = z.get("gi")
		if gi != null and gi.data != null:
			gi.data.energy = float((z.get("gi_spec") as Dictionary)["energy"]) * k
		var sp: Dictionary = z.get("spec")
		sp["ambe"] = lerpf(0.20, 0.05, k)
		sp["gif"] = 0.6 * k
		sp["eye"] = lerpf(1.6, 1.0, k)      # (it opens in the dark: as one sees in the lit suite, half of the sleeping one was black)
		for a: Array in slits:
			(a[0] as Light3D).light_energy = float(a[1]) * (1.0 - k)          # (a slit is there only while the leaves are shut)
		gaps.visible = k < 0.02
		ten.light_size = broad * smoothstep(0.15, 0.6, k)
		for q: ShaderMaterial in c.get("air", []):      # (while they are shut a blade of light still stands in each gap)
			q.set_shader_parameter("open", lerpf(0.016, 1.0, 1.0 - cos(k * PI * 0.5)))
	var ease_ := func(at_z: float, dur: float, t: float) -> float:
		return smoothstep(0.0, 1.0, clampf((t - 2.2 - absf(at_z) / rate) / dur, 0.0, 1.0))
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			air.call(0.0)
			Servant.look(z, c["steward"], 0.0)
			return
		if float(st["t"]) > span + 14.0:
			Servant.look(z, c["steward"], dt)
			return
		var was: float = st["t"]
		st["t"] = was + dt
		var t: float = st["t"]
		air.call(smoothstep(3.0, span + 2.0, t))
		# the black floor showed the sleeping room; as the light goes down the suite it is made to look again
		for at_t: float in [5.0, 8.0, 11.0, 14.0, 18.0, 24.0, span + 13.9]:
			if was < at_t and t >= at_t:
				z.call("look_again")
		for w: Array in c["wake"]:
			var k: float = ease_.call(w[1], 2.6, t - 1.6)
			(w[0] as Light3D).light_energy = float((w[0] as Light3D).get_meta("e")) * k
		for g: Array in glass:
			(g[0] as ShaderMaterial).set_shader_parameter("energy", float(g[2]) * float(ease_.call(minf(float(g[1]), -1.0), 2.6, t - 1.6)))
		for s: Array in c["shutters"]:
			var k: float = ease_.call(s[1], 3.0, t)
			(s[0] as Node3D).transform = (s[2] as Transform3D) * Transform3D(Basis(Vector3.UP, float(s[3]) * PI * 0.49 * k), Vector3.ZERO)
		for r: Array in c["rise"]:
			var k: float = ease_.call(r[1], 5.0, t - 0.8)
			var n: Node3D = r[0]
			n.position.y = float(r[2]) + 9.0 * k * k
			n.scale = Vector3(1.0 - 0.62 * k, 1.0 + 0.35 * k, 1.0 - 0.62 * k)
			n.visible = k < 0.98 or bool(r[3])      # (in the audience room there is height enough: they hang in a row under the vault, gathered, like people who have been asked to wait outside)
		for j in (c["leaves"] as Array).size():
			var k := smoothstep(0.0, 1.0, clampf((t - span - 4.0 - 0.5 * j) / 4.0, 0.0, 1.0))
			c["turn"][j] = 1.0 - k
		var a: Dictionary = c["steward"]
		a["bow"] = 1.0 - smoothstep(0.4, 2.4, t)
		var out := smoothstep(2.0, 6.0, t)
		(a["root"] as Node3D).position.x = -m * (HX + 0.55 - 1.9 * out)
		Servant.look(z, a, dt))
	# the bell, by the door
	var k: Kit = c["k"]
	k.push(_at(c, -HX + 0.10, 1.35, -2.0, 1.0))
	k.bx("brz", -0.09, -0.16, 0.0, 0.09, 0.16, 0.03, 0.008, "n")
	k.tube("brass", PackedVector3Array([Vector3(0, 0.08, 0.03), Vector3(0, 0.08, 0.08), Vector3(0, -0.02, 0.085)]), 0.012, 8, true)
	k.ball("mask", Vector3(0, -0.05, 0.085), 0.030, 12)
	k.sol_box(-0.09, -0.16, -0.05, 0.09, 0.16, 0.11)
	k.pop()
	var ring := func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			host.call("toast", "“Welcome home.”", "The steward bows to exactly the depth to which it bowed eleven years ago. I said that there had been a mistake. It bowed again." if float(st["t"]) > 6.0 else "Somewhere behind the panelling, a great many small things are starting.", 8.0)
			return true
		st["t"] = 0.0
		host.call("set_flag", "held_awake", true)
		host.call("sound", "bell", (z as Node3D).transform * Vector3(-m * 4.9, 1.4, -2.0), 1.0)
		host.call("toast", "I rang", "For a moment nothing happened. Then something in the wall lifted its head.", 6.0)
		return true
	z.call("use", Vector3(-m * 4.8, 1.35, -2.0), "Ring for the steward", ring, {"sub": "A porcelain pull. It has not been touched in eleven years", "reach": 2.6})
	z.set_meta("ring", ring)
	z.set_meta("wake", st)
