extends RefCounted
## THE THINGS ONE CAN CARRY IN THE CITADEL, AND WHAT THEY ARE KEPT IN (2026-12-25; PLAN.md 9). What they are called and what is said of them is in cd_wares_text.gd; this is
## the hand that draws them, that stands our own chests (cd_holds.gd) where a builder had asked for one of the catalogue's, and that fills them. It is the table `wares` of the
## Sanctum's touch (sanctum/sn_touch.gd), whose bag, whose Ctrl and whose drawers these are.
##
##   furnish(zone)          the catalogue's closed chests out of the zone's list, ours in their place: shut ones as one shared part, those of Text.HOLDS to be opened
##   open_up(zones, wood)   once every zone is finished: whatever opens gets an inventory, and what is written in the tables goes into it
##   lay(zone, id, n, at)   one of them on a table or a floor, to be picked up
##   draw(id, kit)          one of them, about as large as it is, on the ground

const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Holds := preload("res://citadel/cd_holds.gd")
const Text := preload("res://citadel/cd_wares_text.gd")
const Words := preload("res://citadel/cd_words.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const Mint := preload("res://citadel/cd_z_mint.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const KInventory := preload("res://krator/items/kinventory.gd")

const PRE := Text.PRE
const BROUGHT := Text.BROUGHT
static var ITEMS := Text.items()
static var _mats: Object = null

const PAPER := "pp.cm"
const INK := "pt.#24211d"
const BONE := "food.egg"


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the table's side
static func register(mats: Object) -> void:
	_mats = mats
	for id: String in ITEMS:
		var q: Dictionary = ITEMS[id]
		KItems.register(id, {"n": q["n"], "kg": q["kg"], "cat": q["cat"], "mat": q["mat"], "stack": q["stack"], "say": q["say"]})
		KItemModels.register(id, model.bind(id))


## every stuff that they are made of, to be loaded with the zones' own
static func keys() -> Array:
	var k := Cd.new()
	for id: String in ITEMS:
		draw(id.trim_prefix(PRE), k)
	var out: Array = k.bufs.keys()
	out.append_array(Holds.KEYS)
	return out


## one of them, on the ground, its middle at the origin, its front to +z
static func model(id: String) -> Node3D:
	var k := Cd.new()
	draw(id.trim_prefix(PRE), k)
	var n := Node3D.new()
	n.name = id
	if _mats != null:
		k.build(n, _mats, null, 1)
	var foot := KItemThumbs.bounds(n).position.y
	for c: Node in n.get_children():
		(c as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		(c as Node3D).position.y -= foot
	return n


static func lay(z: Node3D, item: String, n: int, at: Vector3, yaw: float, sub := "", up := Vector3.UP) -> Dictionary:
	return Goods.lay(z, item, n, at, yaw, sub, up)


# ------------------------------------------------------------------ what they are kept in
## which of ours stands for which of the catalogue's: [what it is, how deep the catalogue's is (their backs keep to one line), its measures]
const SWAP := {
	"xanadu_common_chest": ["chest", 0.616, {"w": 1.12, "d": 0.56, "h": 0.60}],
	"xanadu_court_dowry_chest": ["chest", 0.644, {"w": 1.20, "d": 0.60, "h": 0.64, "of": "hide.#4a3527", "look": "hide", "trim": "brass", "lined": "vt.#4a1f1b"}],
	"xanadu_court_strongbox": ["chest", 0.558, {"w": 0.90, "d": 0.55, "h": 0.58, "of": "iron", "trim": "fe", "look": "iron", "keys": 3, "lined": "vt.#2e392b"}],
	"xanadu_mint_die_chest": ["chest", 0.584, {"w": 0.88, "d": 0.56, "h": 0.62, "of": "iron", "trim": "fe", "look": "iron", "keys": 2, "lined": "vt.#2e392b"}],
	"xanadu_court_ledger_chest": ["press", 0.638, {"w": 1.36, "d": 0.58, "h": 1.28, "shelves": 3, "of": "wal", "trim": "brass", "field": "lac:la.#24473a"}],
	"xanadu_court_cabinet": ["press", 0.596, {"w": 1.30, "d": 0.56, "h": 1.96, "shelves": 4, "field": "lattice", "of": "wal", "trim": "brass"}],
	"xanadu_mint_pyx_cabinet": ["press", 0.540, {"w": 0.96, "d": 0.52, "h": 1.86, "shelves": 5}],
	"xanadu_common_apothecary_chest": ["drawers", 0.560, {"w": 1.72, "d": 0.52, "h": 1.92, "cols": 7, "rows": 8, "of": "wal"}],
	"xanadu_court_card_cabinet": ["drawers", 0.550, {"w": 1.36, "d": 0.50, "h": 1.66, "cols": 5, "rows": 7}],
	"xanadu_expat_sample_vitrine_cabinet": ["drawers", 0.576, {"w": 1.28, "d": 0.54, "h": 1.20, "cols": 4, "rows": 4, "trim": "silv", "lined": "wo.#cfc6b2"}],
}
## and of what wood a place has its own (over the measures above, but for what is of iron or in a skin)
const WOODS := {"harem": {"of": "blkw", "trim": "brass"}, "seals": {"of": "oak", "trim": "bron"}, "mint": {"of": "oak", "trim": "bron"}, "temple": {"of": "wal", "trim": "brass"},
	"yard": {"of": "wal", "trim": "brass"}, "court": {"of": "oak", "trim": "bron"}, "decree": {"of": "blkw", "trim": "brass"}}
const PROMPT := {"chest": "Lift the lid", "casket": "Lift the lid", "drawers": "Pull out the drawer", "press": "Open the press"}


static func furnish(z: Node3D) -> void:
	var id: String = z.get("id")
	var holds: Array = Text.HOLDS.get(id, [])
	var found := {}
	var rest: Array = []
	for q: Dictionary in (z.get("props") as Array):
		if not SWAP.has(q["key"]):
			rest.append(q)
			continue
		var s: Array = SWAP[q["key"]]
		var kind: String = s[0]
		var o: Dictionary = s[2].duplicate()
		var f: float = q["s"]
		for m: String in ["w", "d", "h"]:
			o[m] = float(o[m]) * f
		if not o.get("look", "wood") in ["iron", "hide"]:
			o.merge(WOODS.get(id, {}), true)
		var at: Vector3 = q["p"]
		var bs := Basis(Vector3.UP, float(q["ry"]))
		var xf := Transform3D(bs, at + bs * Vector3(0, 0, (float(o["d"]) - float(s[1]) * f) * 0.5))
		var mine := -1
		for j in holds.size():
			if holds[j].has("at") and v2(holds[j]["at"][0], holds[j]["at"][1]).distance_to(v2(at.x, at.z)) < 0.30:
				mine = j
		if mine < 0:
			var k: Cd = z.get("k")
			k.put(Holds.shut(k, kind, o), xf)
			k.push(xf)
			k.sol_box(-float(o["w"]) * 0.5, 0.0, -float(o["d"]) * 0.5, float(o["w"]) * 0.5, o["h"], float(o["d"]) * 0.5)
			k.pop()
		else:
			found[mine] = true
			_stand(z, mine, kind, xf, o, holds[mine])
	z.set("props", rest)
	for j in holds.size():
		var h: Dictionary = holds[j]
		if h.has("p"):
			_stand(z, j, h["is"], Transform3D(Basis(Vector3.UP, deg_to_rad(float(h["yaw"]))), Vector3(h["p"][0], h["p"][1], h["p"][2])), h.get("o", {}), h)
		elif not found.has(j):
			push_error("citadel: no chest stands in %s at %s" % [id, h["at"]])


## one of them that opens, and what is said of it and of what is in it
static func _stand(z: Node3D, j: int, kind: String, xf: Transform3D, o: Dictionary, h: Dictionary) -> void:
	var id: String = z.get("id")
	var nm := "Hold_%s_%d" % [id, j]
	if h.has("real"):
		o = o.merged({"real": h["real"]}, true)
	var parts: Array = []
	match kind:
		"chest": parts = Holds.chest(z, nm, xf, o)
		"casket": parts = Holds.casket(z, nm, xf, o)
		"drawers": parts = Holds.drawers(z, nm, xf, o)
		"press": parts = Holds.press(z, nm, xf, o)
	for i in parts.size():
		var c: Dictionary = parts[i]
		var e: Dictionary = h["in"][i] if h.has("in") else h
		if e.has("words"):      # (written in the zone's own table)
			var w: Array = Words.entry(id, e["words"])
			e = {"name": w[0], "says": w[1], "with": w[2]}
		var uid := "hold.%d.%d" % [j, i]
		z.call("use", xf * (c["at"] as Vector3), PROMPT[kind], Goods._open.bind(z, uid), {"kind": "store", "id": uid, "name": e["name"], "sub": "", "says": e["says"], "reach": 2.3, "shapes": c["shapes"],
			"part": c["node"], "root": (c["node"] as Node3D).get_parent(), "floors": c["floors"], "with": e["with"], "places": 8, "show": 12, "sealed": false})


## (once every zone is finished) what opens by a lid, a door or a drawer is the yard's to move; what only stands there to be looked into gets its places here
static func open_up(zones: Dictionary, wood: Node) -> void:
	Goods.open_up(zones, wood, PRE)
	for id: String in zones:
		for u: Dictionary in ((zones[id] as Node3D).get("uses") as Array):
			if not u.has("with") or u.has("part"):
				continue
			var inv := KInventory.new(0.0)
			inv.body.resize(int(u.get("places", 8)))
			inv.body.fill(null)
			for q: Array in u["with"]:
				inv.add(PRE + str(q[0]).replace(" ", "_"), int(q[1]))
			u["inv"] = inv


# ------------------------------------------------------------------ the hands that draw them
## a length of ribbon, flat on its edge in a coil, and the end of it let go
static func _coil(k: Cd, key: String, turns: float, r0: float, gap: float, w: float, tail := 9) -> void:
	var lo := PackedVector3Array()
	var hi := PackedVector3Array()
	var n := int(turns * 22.0)
	for j in n:
		var a := TAU * turns * j / n
		var r := r0 + gap * a / TAU
		lo.append(Vector3(cos(a) * r, 0.0005, sin(a) * r))
		hi.append(lo[j] + Vector3(0, w, 0))
	var e := lo[n - 1]
	var out := Vector3(-e.z, 0, e.x).normalized()
	for j in tail:
		var t := minf(j * 0.2, 1.5)
		var p := e + out * 0.013 * (j + 1) + Vector3(0, 0, 0.004 * sin(j * 0.9))
		lo.append(p)
		hi.append(p + Vector3(0, w * cos(t) + 0.0004, 0) + Vector3(out.z, 0, -out.x) * w * sin(t))
	k.sheet(key, [lo, hi], false, 1.0, true)


## n lines of somebody's hand on a sheet that lies flat at y: words, not letters
static func _lines(k: Cd, x0: float, x1: float, z0: float, n: int, step: float, y: float, seed_ := 1) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = seed_ * 7919
	for j in n:
		var x := x0
		var to := x1 if j < n - 1 else lerpf(x0, x1, 0.55)
		while x < to:
			var w := r.randf_range(0.004, 0.015)
			k.bx(INK, x, y, z0 + step * j - 0.0009, minf(x + w, to), y + 0.0002, z0 + step * j + 0.0009, 0.0, "bnews")
			x += w + r.randf_range(0.0022, 0.0038)


## something round that lies along x: [(radius, along)], and what it is filled with; a paper that has been rolled, with the dark in its middle
static func _rolled(k: Cd, key: String, L: float, r: float, hole: float) -> void:
	var h := L * 0.5
	Goods._lying(k, key, PackedVector2Array([v2(hole, -h), v2(r, -h), v2(r, h), v2(hole, h)]), r, 22)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * (h + 0.0003), r, 0)))
		k.lathe_z("void", Vector3.ZERO, hole * 1.02, 0.0002, 14)
		k.pop()
	k.bx(key, -h, r * 0.5, r * 0.86, h, r * 0.5 + 0.0012, r * 1.22, 0.0)      # (the edge of the sheet)


## a pointed or a blunt seed: L long, w wide, h high, lying along x
static func _seed(k: Cd, key: String, L: float, w: float, h: float, at := Vector3.ZERO, turn := 0.0, point := 0.0) -> void:
	k.push(Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(1.0, h / w, 1.0)), at + Vector3(0, h * 0.5, 0)))
	var prof := PackedVector2Array()
	for j in 9:
		var t := j / 8.0
		var r := pow(maxf(sin(PI * t), 0.0), 0.62 + 0.75 * point * t) * w * 0.5
		prof.append(v2(0.0 if j == 0 or j == 8 else r, (t - 0.5) * L))
	k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
	k.lathe(key, prof, 10)
	k.pop()
	k.pop()


## a leaf from `at` toward `d`, L long and w wide, folded a little along its middle; both its sides
static func _leaf(k: Cd, key: String, at: Vector3, d: Vector3, L: float, w: float, fold := 0.25) -> void:
	var u := d.normalized()
	var s := u.cross(Vector3.UP).normalized()
	var n := s.cross(u).normalized()
	var mid: Array = []
	for j in 5:
		var t := j / 4.0
		mid.append(at + u * L * t + n * (0.10 * L * sin(PI * t)))
	for e: float in [-1.0, 1.0]:
		for j in 4:
			var a: float = w * 0.5 * sin(PI * pow(j / 4.0, 0.8))
			var b: float = w * 0.5 * sin(PI * pow((j + 1) / 4.0, 0.8))
			var p0: Vector3 = mid[j]
			var p1: Vector3 = mid[j + 1]
			var q0 := p0 + s * e * a + n * a * fold
			var q1 := p1 + s * e * b + n * b * fold
			k.quad(key, p0, p1, q1, q0, n)
			k.quad(key, p0, p1, q1, q0, -n)


## a lamp of the thousand: a bronze foot, dark glass, a mouth for the wick
static func _lamp(k: Cd) -> void:
	k.lathe("bron", PackedVector2Array([v2(0.0, 0.0), v2(0.054, 0.0), v2(0.056, 0.006), v2(0.026, 0.018), v2(0.024, 0.034), v2(0.034, 0.042)]), 24)
	k.lathe("smoky", PackedVector2Array([v2(0.034, 0.042), v2(0.066, 0.075), v2(0.076, 0.115), v2(0.062, 0.158), v2(0.036, 0.190), v2(0.030, 0.225), v2(0.036, 0.262), v2(0.030, 0.262), v2(0.026, 0.250), v2(0.0, 0.250)]), 28)
	k.tube("bron", PackedVector3Array([Vector3(0, 0.249, 0), Vector3(0, 0.268, 0)]), 0.0055, 8)
	k.tube("gd.wick", PackedVector3Array([Vector3(0, 0.262, 0), Vector3(0.001, 0.279, 0.001)]), 0.0034, 6, true)


## a small round pot with something in it, and a cork
static func _pot(k: Cd, clay: String, r: float, h: float, stain := "") -> void:
	k.lathe(clay, PackedVector2Array([v2(0.0, 0.0), v2(r * 0.80, 0.0), v2(r, h * 0.20), v2(r * 1.02, h * 0.52), v2(r * 0.78, h * 0.80), v2(r * 0.52, h * 0.89), v2(r * 0.60, h), v2(r * 0.42, h)]), 24)
	if stain != "":      # (where it has run down, every time that the pen was wiped)
		k.lathe(stain, PackedVector2Array([v2(r * 0.79, h * 0.80), v2(r * 0.53, h * 0.893), v2(r * 0.61, h * 1.004), v2(r * 0.42, h * 1.004)]), 24)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, h * 0.94, 0)))
	k.lathe("wd.#8a6d4a", PackedVector2Array([v2(r * 0.42, 0.0), v2(r * 0.45, h * 0.16), v2(r * 0.38, h * 0.19), v2(0.0, h * 0.195)]), 14)
	k.pop()


static func _spoon(k: Cd, sun: bool) -> void:
	var L := 0.118
	k.push(Transform3D(Basis.from_scale(Vector3(1.42, 1.0, 1.0)), Vector3(-0.062, 0.0, 0)))
	k.lathe("silv", PackedVector2Array([v2(0.0, 0.0), v2(0.008, 0.0005), v2(0.0155, 0.0042), v2(0.0192, 0.0098), v2(0.0184, 0.0104), v2(0.0146, 0.0056), v2(0.0078, 0.0020), v2(0.0, 0.0014)]), 24)
	k.pop()
	k.tube("silv", PackedVector3Array([Vector3(-0.036, 0.0092, 0), Vector3(-0.018, 0.0118, 0), Vector3(0.020, 0.0100, 0), Vector3(L - 0.046, 0.0056, 0)]), [0.0040, 0.0026, 0.0024, 0.0030], 8)
	if sun:      # a disc with sixteen short rays, struck, on the end of the handle
		var pts := PackedVector2Array()
		for j in 32:
			var a := TAU * j / 32.0
			pts.append(v2(cos(a), sin(a)) * (0.0125 if j % 2 == 0 else 0.0098))
		k.push(Transform3D(Basis.IDENTITY, Vector3(L - 0.036, 0.0036, 0)))
		k.prism("silv", pts, 0.0, 0.0030, {"bot": true})
		k.lathe("silv", PackedVector2Array([v2(0.0070, 0.0030), v2(0.0062, 0.0044), v2(0.0, 0.0050)]), 18)
		k.pop()
	else:
		k.push(Transform3D(Basis.from_scale(Vector3(1.9, 1.0, 1.0)), Vector3(L - 0.038, 0.0030, 0)))
		k.lathe("silv", PackedVector2Array([v2(0.0, 0.0), v2(0.0056, 0.0006), v2(0.0066, 0.0020), v2(0.0056, 0.0034), v2(0.0, 0.0040)]), 14)
		k.pop()


static func draw(id: String, k: Cd) -> void:
	match id:
		# -------------------------------------------------------------- what the Valuer has with them
		"warrant":
			Goods._folded(k, 0.236, 0.112, 0.0055, "")
			for s: float in [-1.0, 1.0]:      # the ribbon that the seal is on, its two ends
				k.push(Transform3D(Basis(Vector3.UP, s * 0.10), Vector3(s * 0.008, 0, 0)))
				k.bx("sk.ox", -0.006, 0.0046, 0.012, 0.006, 0.0056, 0.074, 0.0, "b")
				k.pop()
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0052, 0.016)))
			k.lathe("wax", PackedVector2Array([v2(0.0205, 0.0), v2(0.0200, 0.0024), v2(0.0160, 0.0034), v2(0.0148, 0.0020), v2(0.0, 0.0020)]), 26)
			for j in 8:
				var a := TAU * j / 8.0
				k.bx("wax", cos(a) * 0.0085 - 0.0009, 0.0020, sin(a) * 0.0085 - 0.0009, cos(a) * 0.0085 + 0.0009, 0.0028, sin(a) * 0.0085 + 0.0009, 0.0003, "b")
			k.pop()
		"long_form":      # a board, a finger's breadth of long sheets, a bar of brass that holds them
			k.bx("le.#33251a", -0.108, 0.0, -0.215, 0.108, 0.005, 0.215, 0.0012)
			for j in 5:
				k.bx(PAPER, -0.100 + 0.0008 * sin(j * 3.1), 0.005 + 0.0022 * j, -0.206 + 0.0012 * cos(j * 2.3), 0.100 + 0.0008 * sin(j * 1.7), 0.0072 + 0.0022 * j, 0.206 + 0.0014 * sin(j * 2.9), 0.0, "" if j == 4 else "b")
			k.bx("brass", -0.104, 0.0158, -0.206, 0.104, 0.0186, -0.190, 0.0008)
			for s: float in [-1.0, 1.0]:
				k.lathe_at("brass", v2(s * 0.080, -0.198), PackedVector2Array([v2(0.0052, 0.0186), v2(0.0048, 0.0212), v2(0.0, 0.0220)]), 12)
			for x: float in [0.030, 0.062]:      # two rules for the figures; what has been filled in, and what has not
				k.bx(INK, x - 0.0004, 0.0160, -0.176, x + 0.0004, 0.01615, 0.196, 0.0, "bnews")
			_lines(k, -0.090, 0.024, -0.168, 14, 0.0128, 0.0160, 3)
			_lines(k, 0.036, 0.057, -0.168, 14, 0.0128, 0.0160, 4)
		"pencil":
			Goods._lying(k, "wd.#4a2c1a", PackedVector2Array([v2(0.0, -0.052), v2(0.0038, -0.052), v2(0.0038, 0.034)]), 0.0038, 6)
			Goods._lying(k, "wd.#a98a5e", PackedVector2Array([v2(0.0038, 0.034), v2(0.0012, 0.052)]), 0.0038, 8)
			Goods._lying(k, "pt.#1d1c1b", PackedVector2Array([v2(0.0012, 0.052), v2(0.0, 0.0585)]), 0.0038, 8)
		"lamp_417", "oil_lamp":
			_lamp(k)
		# -------------------------------------------------------------- from the gate and the court
		"blade":
			k.push(Transform3D(Basis.from_scale(Vector3(1.0, 0.42, 1.0)), Vector3(0, 0.0, 0)))
			Goods._lying(k, "le.#3a2618", PackedVector2Array([v2(0.0, -0.140), v2(0.0075, -0.137), v2(0.0175, -0.080), v2(0.0195, 0.036), v2(0.0, 0.036)]), 0.0215, 14)
			Goods._lying(k, "horn", PackedVector2Array([v2(0.0, 0.036), v2(0.0130, 0.037), v2(0.0145, 0.060), v2(0.0128, 0.090), v2(0.0165, 0.128), v2(0.0170, 0.138)]), 0.0215, 14)
			Goods._lying(k, "bron", PackedVector2Array([v2(0.0170, 0.138), v2(0.0178, 0.141), v2(0.0150, 0.149), v2(0.0, 0.152)]), 0.0215, 14)
			for q: Array in [[0.024, 0.037], [-0.140, -0.118]]:
				Goods._lying(k, "bron", PackedVector2Array([v2(0.0, float(q[0])), v2(0.0204 if q[0] > 0.0 else 0.0090, float(q[0]) + 0.0002), v2(0.0204 if q[0] > 0.0 else 0.0128, float(q[1])), v2(0.0, float(q[1]))]), 0.0215, 14)
			k.pop()
			Goods._ring(k, "bron", Vector3(0.030, 0.0040, 0.0290), 0.0095, 0.0018, 14)
		"tally":
			k.bx("horn", -0.058, 0.0, -0.0075, 0.058, 0.0085, 0.0055, 0.0016)
			k.bx(BONE, -0.0575, 0.0006, 0.0050, 0.0575, 0.0079, 0.0060, 0.0, "n")      # (the split side is paler)
			for j in 5:
				k.bx("void", -0.034 + 0.0125 * j, 0.0068, -0.0010, -0.0316 + 0.0125 * j, 0.0087, 0.0062, 0.0, "b")
			k.bx("void", 0.044, 0.0084, -0.0022, 0.0484, 0.0086, 0.0022, 0.0, "b")
		"token":
			k.lathe("ad.#7d5a41", PackedVector2Array([v2(0.0, 0.0), v2(0.0185, 0.0), v2(0.0200, 0.0024), v2(0.0190, 0.0056), v2(0.0160, 0.0062), v2(0.0, 0.0058)]), 24)
			for q: Array in [[-0.0062, -0.0050], [0.0, -0.0050], [0.0062, -0.0050], [-0.0031, 0.0010], [0.0031, 0.0010], [0.0, 0.0070]]:
				k.lathe_at("void", v2(q[0], q[1]), PackedVector2Array([v2(0.0014, 0.0061), v2(0.0, 0.0062)]), 8)
		"thread":
			for j in 9:      # a skein, twisted once and tucked into itself
				var a := TAU * j / 9.0
				var pts := PackedVector3Array()
				for i in 17:
					var t := i / 16.0 * 2.0 - 1.0
					var w := a + t * 4.4
					var r := 0.0112 * sqrt(maxf(1.0 - pow(absf(t), 6.0), 0.0)) + 0.0014
					pts.append(Vector3(t * 0.078, 0.0168 + sin(w) * r, cos(w) * r))
				k.tube("wo.#6e1510" if j % 3 != 1 else "wo.#5c110d", pts, 0.0052, 6, true)
			Goods._ring(k, "wo.#6e1510", Vector3(0.077, 0.0168, 0.0), 0.0085, 0.0046, 16, Basis(Vector3.BACK, PI * 0.5))
			for x: float in [-0.045, -0.040]:
				Goods._ring(k, "wo.#6e1510", Vector3(x, 0.0168, 0.0), 0.0165, 0.0016, 18, Basis(Vector3.BACK, PI * 0.5))
		"bead":
			k.lathe("gz.bl", PackedVector2Array([v2(0.0020, 0.0020), v2(0.0045, 0.0), v2(0.0078, 0.0026), v2(0.0088, 0.0068), v2(0.0078, 0.0110), v2(0.0045, 0.0136), v2(0.0020, 0.0116)]), 20)
			k.lathe("void", PackedVector2Array([v2(0.0021, 0.0118), v2(0.0, 0.0117)]), 8)
		"oil":
			Goods.draw("oil", k)
		"wick":
			Goods.draw("wick", k)
		# -------------------------------------------------------------- to eat
		"lozenge":
			var lo := PackedVector2Array([v2(-0.0125, 0.0), v2(0.0, -0.0078), v2(0.0125, 0.0), v2(0.0, 0.0078)])
			var hi := PackedVector2Array([v2(-0.0095, 0.0), v2(0.0, -0.0058), v2(0.0095, 0.0), v2(0.0, 0.0058)])
			k.taper("food.date", lo, 0.0, hi, 0.0052, {"bot": true})
			k.lathe("food.date", PackedVector2Array([v2(0.0030, 0.0052), v2(0.0024, 0.0060), v2(0.0, 0.0060)]), 10)
		"syrup":
			k.lathe("gz.#25060a", PackedVector2Array([v2(0.0, 0.0), v2(0.034, 0.0), v2(0.041, 0.010), v2(0.043, 0.050), v2(0.038, 0.080), v2(0.018, 0.106), v2(0.0135, 0.122), v2(0.0, 0.122)]), 26)
			k.lathe("glass", PackedVector2Array([v2(0.0136, 0.118), v2(0.0130, 0.150), v2(0.0175, 0.158), v2(0.0170, 0.164), v2(0.0110, 0.164)]), 22)
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.150, 0)))
			k.lathe("wd.#8a6d4a", PackedVector2Array([v2(0.0108, 0.0), v2(0.0122, 0.024), v2(0.0, 0.026)]), 14)
			k.pop()
			k.bx(PAPER, -0.0165, 0.030, 0.0405, 0.0165, 0.058, 0.0440, 0.0, "n")
		"pistachio":
			for s: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis(Vector3.RIGHT, s * 0.36), Vector3(0, 0.0002, s * 0.0012)))
				_seed(k, "food.egg", 0.0190, 0.0092, 0.0102, Vector3(0, 0, s * 0.0016), 0.0, 0.5)
				k.pop()
			_seed(k, "food.pist", 0.0140, 0.0072, 0.0088, Vector3(0.0022, 0.0026, 0))
		"bean":
			var pts := PackedVector3Array()
			var rs: Array = []
			for j in 19:
				var t := j / 18.0
				pts.append(Vector3(-0.060 + 0.120 * t, 0.0082 + 0.0006 * sin(t * 9.0), 0.011 * sin(PI * t)))
				rs.append(maxf(0.0012, (0.0062 + 0.0017 * absf(sin(TAU * 2.05 * t))) * sqrt(sin(PI * clampf(t * 0.96 + 0.02, 0.0, 1.0)))))
			k.tube("food.rind", pts, rs, 9, true)
			k.tube("food.leaf", PackedVector3Array([Vector3(-0.060, 0.0082, 0.0), Vector3(-0.066, 0.0090, -0.002), Vector3(-0.071, 0.0104, -0.005)]), 0.0014, 5, true)
		"biscuit":
			k.lathe("food.bread", PackedVector2Array([v2(0.0, 0.0), v2(0.034, 0.0), v2(0.0375, 0.003), v2(0.0375, 0.008), v2(0.0345, 0.0110), v2(0.0, 0.0112)]), 26)
			for q: Array in [[0.0, 1], [0.013, 6], [0.026, 12]]:
				for j in int(q[1]):
					var a := TAU * j / float(q[1])
					k.lathe_at("food.date", v2(cos(a), sin(a)) * float(q[0]), PackedVector2Array([v2(0.0012, 0.01115), v2(0.0, 0.0113)]), 6)
		"bread":
			k.lathe("food.bread", PackedVector2Array([v2(0.0, 0.0), v2(0.110, 0.0), v2(0.128, 0.010), v2(0.130, 0.022), v2(0.118, 0.033), v2(0.096, 0.029), v2(0.040, 0.025), v2(0.0, 0.026)]), 36)
			for q: Array in [[0.018, 7], [0.040, 14], [0.062, 21], [0.084, 28]]:
				for j in int(q[1]):
					var a := TAU * j / float(q[1]) + float(q[0]) * 9.0
					k.lathe_at("food.crust", v2(cos(a), sin(a)) * float(q[0]), PackedVector2Array([v2(0.0032, 0.0288), v2(0.0, 0.0260 + 0.031 * float(q[0]))]), 6)
			for j in 46:
				var a := j * 2.399
				var r := 0.012 + 0.112 * sqrt(j / 46.0)
				_seed(k, "pt.#1d1a16", 0.0052, 0.0030, 0.0018, Vector3(cos(a) * r, 0.0252 + 0.0070 * smoothstep(0.075, 0.110, r) + 0.0018 * smoothstep(0.02, 0.09, r), sin(a) * r), a * 3.0, 0.6)
		"egg":
			var prof := PackedVector2Array()
			for j in 19:
				var a := PI * j / 18.0
				prof.append(v2(maxf(sin(a) * 0.0212 * (1.0 + 0.13 * cos(a)), 0.0), -cos(a) * 0.0275))      # (blunt at one end)
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.0212, 0)))
			k.lathe("food.egg", prof, 28)
			k.pop()
		"herbs":
			for j in 9:
				var a := (j - 4) * 0.075
				var y := 0.006 + 0.0065 * (j % 3)
				var d := Vector3(cos(a), 0.10 * sin(j * 2.0), sin(a)).normalized()
				var p0 := Vector3(-0.075, y, (j - 4) * 0.0022)
				var L := 0.150 + 0.022 * sin(j * 3.7)
				k.tube("food.rind", PackedVector3Array([p0, p0 + d * L * 0.5, p0 + d * L]), [0.0014, 0.0012, 0.0006], 5)
				for i in 9:
					var t := 0.38 + 0.62 * i / 8.0
					for s: float in [-1.0, 1.0]:
						_leaf(k, "food.leaf" if (i + j) % 3 != 0 else "food.rind", p0 + d * L * t, (d * 0.75 + Vector3(0, 0.30 + 0.2 * sin(i + j * 2.0), 0) + d.cross(Vector3.UP).normalized() * s), 0.017 - 0.006 * t, 0.0065, 0.3)
			for j in 3:
				Goods._ring(k, "rope", Vector3(-0.044 + 0.003 * j, 0.0128, 0.0), 0.0125, 0.0012, 14, Basis(Vector3.BACK, PI * 0.5))
		"sugared_violet":
			for j in 5:
				var a := TAU * j / 5.0 + 0.3
				k.push(Transform3D(Basis(Vector3.UP, -a) * Basis.from_scale(Vector3(1.25, 0.42, 1.0)), Vector3(cos(a) * 0.0068, 0.0026 + 0.0006 * (j % 2), sin(a) * 0.0068)))
				k.ball("sk.#3a2350", Vector3.ZERO, 0.0054, 10)
				k.pop()
				for i in 5:
					k.bx("food.white", cos(a + i * 0.21 - 0.42) * (0.005 + 0.0014 * i) - 0.0005, 0.0046, sin(a + i * 0.21 - 0.42) * (0.005 + 0.0014 * i) - 0.0005, cos(a + i * 0.21 - 0.42) * (0.005 + 0.0014 * i) + 0.0005, 0.0056, sin(a + i * 0.21 - 0.42) * (0.005 + 0.0014 * i) + 0.0005, 0.0)
			k.ball("food.saff", Vector3(0, 0.0048, 0), 0.0021, 8)
		"dates":
			_seed(k, "food.date", 0.0360, 0.0175, 0.0160)
			k.ball(BONE, Vector3(-0.0178, 0.0082, 0), 0.0026, 8, 0.8)
		"almond":
			_seed(k, "cu.#8a5f36", 0.0330, 0.0190, 0.0125, Vector3.ZERO, 0.0, 1.0)
		"rice":
			k.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.72)), Vector3.ZERO))
			k.lathe("mu.#c9bfa6", PackedVector2Array([v2(0.0, 0.0), v2(0.050, 0.0), v2(0.064, 0.016), v2(0.066, 0.050), v2(0.058, 0.090), v2(0.046, 0.112)]), 26)
			k.pop()
			var a0 := PackedVector3Array()
			var a1 := PackedVector3Array()
			for j in 25:      # the mouth of it, drawn flat and sewn
				var a := TAU * j / 24.0
				a0.append(Vector3(cos(a) * 0.046, 0.112, sin(a) * 0.0331))
				a1.append(Vector3(cos(a) * 0.053, 0.140, sin(a) * 0.0022))
			k.sheet("mu.#c9bfa6", [a0, a1], true, -1.0, true)
			for j in 15:
				var x := -0.046 + 0.0066 * j
				k.tube("wo.#6e1510", PackedVector3Array([Vector3(x, 0.133, 0.0052), Vector3(x + 0.0032, 0.1425, 0.0), Vector3(x + 0.0036, 0.133, -0.0052)]), 0.0008, 4)
		"dried_chili":
			var pts := PackedVector3Array()
			var rs: Array = []
			for j in 15:
				var t := j / 14.0
				pts.append(Vector3(-0.042 + 0.092 * t, 0.0074 - 0.0030 * t + 0.0010 * sin(t * 11.0), 0.018 * t * t))
				rs.append(maxf(0.0007, 0.0074 * pow(1.0 - t, 0.62) * (1.0 + 0.10 * sin(t * 17.0)) * minf(1.0, 0.45 + t * 5.0)))
			k.tube("gz.#4c0c08", pts, rs, 7, true)
			k.tube("food.leaf", PackedVector3Array([Vector3(-0.041, 0.0074, 0.0), Vector3(-0.048, 0.0080, -0.002), Vector3(-0.060, 0.0100, -0.008)]), [0.0042, 0.0016, 0.0013], 6, true)
		"salt":
			var ring := PackedVector2Array()
			var top := PackedVector2Array()
			for j in 40:      # round; and on one side a hollow, where a tongue has been
				var a := TAU * j / 40.0
				var r := 0.058 - 0.013 * exp(-pow((a - PI * 0.42) / 0.42, 2.0)) + 0.0008 * sin(a * 7.0)
				ring.append(v2(cos(a), sin(a)) * r)
				top.append(v2(cos(a), sin(a)) * (r - 0.004))
			k.prism("food.white", ring, 0.0, 0.029, {"bot": true, "top": false})
			k.taper("food.white", ring, 0.029, top, 0.034, {})
			for j in 8:
				var a := TAU * j / 8.0
				k.push(Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO))
				k.bx("sd.#8d8577", 0.012, 0.0339, -0.0016, 0.034, 0.0342, 0.0016, 0.0, "b")
				k.pop()
		"barley":
			k.lathe("sd.#a5854a", PackedVector2Array([v2(0.050, 0.0), v2(0.036, 0.009), v2(0.016, 0.017), v2(0.0, 0.019)]), 18)
			for j in 74:
				var a := j * 2.399
				var r := 0.056 * sqrt((j + 0.5) / 74.0)
				_seed(k, "food.nut" if j % 4 != 0 else "sd.#b99a5e", 0.0088, 0.0036, 0.0030, Vector3(cos(a) * r, 0.0170 * (1.0 - pow(r / 0.056, 1.5)), sin(a) * r), a * 5.0, 0.4)
		"honey":
			k.lathe("jar", PackedVector2Array([v2(0.0, 0.0), v2(0.040, 0.0), v2(0.050, 0.012), v2(0.054, 0.046), v2(0.046, 0.082), v2(0.036, 0.092), v2(0.041, 0.099)]), 26)
			var lo := PackedVector3Array()
			var hi := PackedVector3Array()
			for j in 49:      # a cloth over its mouth, and a string
				var a := TAU * j / 48.0
				lo.append(Vector3(cos(a), 0, sin(a)) * (0.052 + 0.0042 * sin(a * 12.0)) + Vector3(0, 0.080 + 0.003 * sin(a * 5.0), 0))
				hi.append(Vector3(cos(a), 0, sin(a)) * (0.0400 + 0.0008 * sin(a * 12.0)) + Vector3(0, 0.0935, 0))
			k.sheet("mu.#c9bfa6", [lo, hi], true, -1.0, true)
			k.lathe("mu.#c9bfa6", PackedVector2Array([v2(0.0400, 0.0935), v2(0.0425, 0.099), v2(0.038, 0.1045), v2(0.0, 0.1060)]), 24)
			Goods._ring(k, "rope", Vector3(0, 0.0935, 0), 0.0415, 0.0015, 26)
		"ham":
			k.push(Transform3D(Basis.from_scale(Vector3(1.0, 0.72, 1.0)), Vector3(0, 0, 0)))
			Goods._lying(k, "lq.#2a140d", PackedVector2Array([v2(0.0, -0.160), v2(0.034, -0.158), v2(0.062, -0.128), v2(0.070, -0.080), v2(0.058, -0.020), v2(0.036, 0.036), v2(0.021, 0.082), v2(0.018, 0.108), v2(0.0, 0.112)]), 0.070, 22)
			k.pop()
			Goods._lying(k, BONE, PackedVector2Array([v2(0.0085, 0.106), v2(0.0090, 0.128), v2(0.0120, 0.137), v2(0.0, 0.140)]), 0.0504, 10)
			k.tube("rope", PackedVector3Array([Vector3(0.098, 0.066, 0.0), Vector3(0.140, 0.052, 0.012), Vector3(0.166, 0.004, 0.026), Vector3(0.140, 0.003, 0.046), Vector3(0.100, 0.006, 0.032)]), 0.0022, 5)
		"orange":
			k.ball("food.orange", Vector3(0, 0.0345, 0), 0.0360, 24, 0.96)
			k.tube("wd.#4a3a22", PackedVector3Array([Vector3(0, 0.0680, 0), Vector3(0.002, 0.0760, 0.001)]), 0.0017, 6, true)
			_leaf(k, "food.rind", Vector3(0.001, 0.0730, 0), Vector3(1.0, 0.10, 0.25), 0.052, 0.021)
			_leaf(k, "food.leaf", Vector3(0.001, 0.0735, 0), Vector3(-0.35, 0.30, 1.0), 0.045, 0.019)
		"brick":      # a kilo, pressed: its paper open at one end, a cord, and the gate printed on it
			k.bx("wd.#241a11", -0.110, 0.0, -0.070, 0.110, 0.034, 0.070, 0.005, "")
			for j in 6:      # (scored, to be broken along)
				k.bx("wd.#120c07", 0.052 + 0.011 * j, 0.0338, -0.066, 0.0535 + 0.011 * j, 0.0344, 0.066, 0.0, "b")
			k.bx("pp.#a8956c", -0.1125, -0.001, -0.0725, 0.046, 0.0362, 0.0725, 0.003, "")
			for s: float in [-0.060, 0.010]:
				k.bx("rope", s - 0.0013, -0.002, -0.0740, s + 0.0013, 0.0378, 0.0740, 0.0, "")
			var gate := PackedVector2Array([v2(-0.014, 0.016), v2(-0.014, -0.004)])
			for j in 7:
				gate.append(v2(-0.014 + 0.028 * (j + 0.5) / 7.0, -0.004 - 0.012 * sin(PI * (j + 0.5) / 7.0)))
			gate.append_array(PackedVector2Array([v2(0.014, -0.004), v2(0.014, 0.016)]))
			var on := PackedVector3Array()
			for p: Vector2 in gate:
				on.append(Vector3(-0.025 + p.x, 0.0366, p.y))
			k.face("pt.#2f3b2a", on, Vector3.UP)
		"tea":
			k.lathe("pp.#ab9a74", PackedVector2Array([v2(0.0, 0.0), v2(0.078, 0.0), v2(0.094, 0.006), v2(0.097, 0.013), v2(0.090, 0.021), v2(0.066, 0.027), v2(0.026, 0.028), v2(0.0, 0.0255)]), 36)
			for j in 22:      # the paper, turned in all round
				var a := TAU * j / 22.0
				k.push(Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO))
				k.bx("pp.#7d6d4a", 0.070, 0.0236, -0.0004, 0.0905, 0.0243, 0.0004, 0.0, "b")
				k.pop()
			k.lathe("pt.#2f3b2a", PackedVector2Array([v2(0.0215, 0.02835), v2(0.0200, 0.02845)]), 30)
			var hill := PackedVector3Array()
			for j in 13:
				var t := j / 12.0
				hill.append(Vector3(-0.017 + 0.034 * t, 0.0284, 0.009 - 0.019 * pow(sin(PI * t), 1.6)))
			k.face("pt.#2f3b2a", hill, Vector3.UP)
		"saffron":
			Goods._folded(k, 0.052, 0.040, 0.006, "")
			for j in 11:
				var a := j * 1.7
				k.tube("sk.#8c2408", PackedVector3Array([Vector3(0.012 + 0.004 * sin(a), 0.0062, 0.006 + 0.0015 * j), Vector3(0.022 + 0.003 * cos(a), 0.0068, 0.010 + 0.0012 * j), Vector3(0.034, 0.0012 + 0.0002 * j, 0.012 + 0.0015 * j + 0.003 * sin(a))]), 0.0005, 4)
		# -------------------------------------------------------------- linen, wool and skins
		"linen":
			Goods._lying(k, "mu.#c9bfa6", PackedVector2Array([v2(0.0, -0.150), v2(0.040, -0.150), v2(0.0440, -0.146), v2(0.0440, 0.146), v2(0.040, 0.150), v2(0.0, 0.150)]), 0.0440, 24)
			k.bx("mu.#c9bfa6", -0.1495, 0.0800, -0.020, 0.1495, 0.0895, 0.024, 0.0035)
			for s: float in [-1.0, 1.0]:      # the turns of it, seen from the end
				var pts := PackedVector3Array()
				for j in 60:
					var a := TAU * 3.6 * j / 59.0
					var r := 0.006 + 0.0088 * a / TAU
					pts.append(Vector3(s * 0.1504, 0.0440 + cos(a) * r, sin(a) * r))
				k.tube("wo.#8a8272", pts, 0.0007, 3)
			for x: float in [-0.055, 0.055]:
				Goods._ring(k, "wo.#8a8272", Vector3(x, 0.0445, 0.001), 0.0462, 0.0016, 24, Basis(Vector3.BACK, PI * 0.5))
		"handkerchief":
			for j in 4:
				k.bx("mu.#d8d2c4", -0.056 + 0.0005 * (j % 2), 0.0018 * j, -0.056 + 0.0006 * j, 0.056 - 0.0004 * (j % 3), 0.0018 * j + 0.0017, 0.056 - 0.0005 * (j % 2), 0.0006)
			for q: Array in [[-0.050, -0.0500, 0.050, -0.0494], [-0.050, 0.0494, 0.050, 0.0500], [-0.0500, -0.050, -0.0494, 0.050], [0.0494, -0.050, 0.0500, 0.050]]:
				k.bx("wo.#a59c88", q[0], 0.0070, q[1], q[2], 0.0073, q[3], 0.0, "b")
		"felt_slippers":
			k.put_flat(Homes._shoes(k, 0, "wo.#77736b"), Transform3D(Basis.IDENTITY, Vector3.ZERO), k)
		"child_shoe":
			k.put_flat(Homes._shoes(k, 0, "le.#4e321f"), Transform3D(Basis.from_scale(Vector3(0.50, 0.50, 0.46)), Vector3.ZERO), k)
		"clogs":
			k.put_flat(Bath.clogs(k), Transform3D.IDENTITY, k)
		"cushion":
			Parts._puff(k, "wo.#4b2a22", 0.30, 0.30, 0.10, "wo.#3a1f19")
		"coat":
			for j in 3:
				k.bx("wo.#23262a", -0.215 + 0.004 * j, 0.024 * j, -0.155 + 0.003 * (j % 2), 0.215 - 0.003 * j, 0.024 * j + 0.0236, 0.155 - 0.004 * (j % 2), 0.010)
			for s: float in [-1.0, 1.0]:      # its collar, and the front with a row of buttons
				k.push(Transform3D(Basis(Vector3.UP, s * 0.55), Vector3(s * 0.034, 0.0716, -0.110)))
				k.bx("wo.#1a1c1f", -0.022, 0.0, -0.036, 0.022, 0.007, 0.050, 0.003, "b")
				k.pop()
			k.bx("wo.#1c1f22", -0.0012, 0.0716, -0.070, 0.0012, 0.0726, 0.150, 0.0, "b")
			for j in 4:
				k.lathe_at("cu.#3a3128", v2(0.014, -0.040 + 0.052 * j), PackedVector2Array([v2(0.0085, 0.0716), v2(0.0085, 0.0742), v2(0.0066, 0.0748), v2(0.0, 0.0738)]), 14)
		"shirt":
			for j in 3:
				k.bx("mu.#d3cbb8", -0.155 + 0.003 * j, 0.010 * j, -0.120 + 0.002 * j, 0.155 - 0.002 * j, 0.010 * j + 0.0098, 0.120 - 0.003 * (j % 2), 0.0042)
			for s: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis(Vector3.UP, s * 0.5), Vector3(s * 0.020, 0.0298, -0.088)))
				k.bx("mu.#d3cbb8", -0.013, 0.0, -0.026, 0.013, 0.0042, 0.034, 0.0016, "b")
				k.pop()
			for q: Array in [[0.082, 0.050, 0.020], [-0.060, 0.074, 0.014], [0.030, 0.006, 0.011]]:      # darned, and the darning darned
				for j in 7:
					var o: float = lerpf(-1.0, 1.0, j / 6.0) * float(q[2])
					k.bx("wo.#8f836c", q[0] + o - 0.0005, 0.0300, q[1] - q[2], q[0] + o + 0.0005, 0.0305, q[1] + q[2], 0.0, "b")
					k.bx("wo.#756a55", q[0] - q[2], 0.0302, q[1] + o - 0.0005, q[0] + q[2], 0.0307, q[1] + o + 0.0005, 0.0, "b")
		"small_shirt":
			var t := PackedVector2Array([v2(-0.018, -0.052), v2(0.018, -0.052), v2(0.036, -0.047), v2(0.077, -0.018), v2(0.063, 0.006), v2(0.040, -0.010), v2(0.043, 0.060), v2(-0.043, 0.060), v2(-0.040, -0.010), v2(-0.063, 0.006), v2(-0.077, -0.018), v2(-0.036, -0.047)])
			k.prism("mu.#d3cbb8", t, 0.0, 0.0044, {"bot": true})
			k.lathe_at("wo.#8a8272", v2(0.0, -0.052), PackedVector2Array([v2(0.0170, 0.0044), v2(0.0170, 0.0047), v2(0.0, 0.0047)]), 16)
			for q: Array in [[-0.042, 0.056, 0.042, 0.0566], [-0.042, 0.0530, 0.042, 0.0536], [-0.0006, -0.034, 0.0006, -0.002]]:
				k.bx("wo.#6e1510", q[0], 0.0044, q[1], q[2], 0.0047, q[3], 0.0, "b")
		"glove":
			k.push(Transform3D(Basis.from_scale(Vector3(1.0, 0.40, 1.0)), Vector3.ZERO))
			for q: Array in [[-0.0280, -0.012, -0.0370, -0.072, 0.0086], [-0.0095, -0.020, -0.0120, -0.092, 0.0092], [0.0090, -0.020, 0.0120, -0.090, 0.0092], [0.0265, -0.010, 0.0350, -0.072, 0.0084], [0.0330, 0.034, 0.0610, -0.006, 0.0094]]:
				var p0 := Vector3(q[0], 0.014, q[1])
				var p1 := Vector3(q[2], 0.010, q[3])
				k.tube("le.wh", PackedVector3Array([p0, p0.lerp(p1, 0.5) + Vector3(0, 0.002, 0), p0.lerp(p1, 0.90), p1]), [float(q[4]) * 1.05, q[4], float(q[4]) * 0.86, float(q[4]) * 0.32], 10, true)
			k.pop()
			var rows: Array = []
			for j in 8:
				var u := j / 7.0
				var w := lerpf(0.0370, 0.0310, smoothstep(0.35, 0.75, u)) + 0.006 * smoothstep(0.8, 1.0, u)
				var row := PackedVector3Array()
				for i in 17:
					var a := TAU * i / 16.0
					row.append(Vector3(cos(a) * w, 0.0062 + sin(a) * 0.0060, lerpf(-0.026, 0.108, u)))
				rows.append(row)
			k.sheet("le.wh", rows, true, 1.0, true)
			for x: float in [-0.013, 0.0, 0.013]:      # three lines of stitching on the back
				k.bx("le.#a89f8d", x - 0.0005, 0.0119, 0.004, x + 0.0005, 0.0126, 0.046, 0.0, "b")
		"collar":
			var rg := RandomNumberGenerator.new()      # a fox: hair, row on row, along a thing that has gone round somebody's neck
			rg.seed = 41
			var fat := func(t: float) -> float: return 0.50 + 0.50 * sin(PI * clampf(t * 1.1 - 0.05, 0.0, 1.0))
			for i in 1500:
				var t := i / 1499.0
				var a := lerpf(-2.55, 2.55, t)
				var ph := rg.randf_range(-0.35, PI + 0.35)
				var o := Vector3(sin(a), 0, -cos(a))
				var u := Vector3(cos(a), 0, sin(a))
				var n := o * cos(ph) + Vector3.UP * sin(ph)
				var p := o * 0.105 + Vector3(0, 0.022, 0) + n * 0.019 * float(fat.call(t))
				var tip := p + (n * rg.randf_range(0.008, 0.015) + u * rg.randf_range(0.018, 0.030)) * float(fat.call(t)) + Vector3(rg.randf_range(-0.003, 0.003), -0.003, rg.randf_range(-0.003, 0.003))
				tip.y = maxf(tip.y, 0.001)
				var s := u.cross(n).normalized() * 0.0021
				var top := sin(ph) + rg.randf_range(-0.25, 0.25)
				var key := "wo.#2a1a11" if t > 0.90 or top > 0.86 else ("wo.#5a3119" if top > 0.35 else ("wo.#74492a" if top > 0.0 else "wo.#a8957b"))
				var up := (n + Vector3(rg.randf_range(-0.4, 0.4), 0.3, rg.randf_range(-0.4, 0.4))).normalized()
				k.quad(key, p - s, p + s, tip + s * 0.1, tip - s * 0.1, up)
				k.quad(key, p - s, p + s, tip + s * 0.1, tip - s * 0.1, -up)
			var cr := PackedVector3Array()
			var rr: Array = []
			for j in 24:
				var t := j / 23.0
				var a := lerpf(-2.55, 2.55, t)
				cr.append(Vector3(sin(a) * 0.105, 0.022, -cos(a) * 0.105))
				rr.append(0.0195 * float(fat.call(t)))
			k.tube("wo.#4a2c18", cr, rr, 10, true)
			k.ball("bron", Vector3(sin(2.55) * 0.105, 0.022, -cos(2.55) * 0.105), 0.007, 10)
		# -------------------------------------------------------------- paper
		"paper":
			Goods._folded(k, 0.046, 0.030, 0.0070, "")
		"slip":
			k.bx(PAPER, -0.060, 0.0, -0.036, 0.060, 0.0011, 0.036, 0.0)
			k.lathe_at("void", v2(0.0, 0.030), PackedVector2Array([v2(0.0026, 0.0011), v2(0.0, 0.0012)]), 10)
			_lines(k, -0.050, 0.050, -0.022, 3, 0.013, 0.0011, 11)
		"card":
			var c := PackedVector2Array([v2(-0.043, -0.025), v2(0.030, -0.025), v2(0.043, -0.012), v2(0.043, 0.025), v2(-0.043, 0.025)])
			k.prism(PAPER, c, 0.0, 0.0010, {"bot": true})
			k.face(PAPER, PackedVector3Array([Vector3(0.030, 0.0011, -0.025), Vector3(0.043, 0.0011, -0.012), Vector3(0.0325, 0.0052, -0.0145)]), Vector3.UP)
			k.face(PAPER, PackedVector3Array([Vector3(0.030, 0.0011, -0.025), Vector3(0.043, 0.0011, -0.012), Vector3(0.0325, 0.0052, -0.0145)]), Vector3.DOWN)
			_lines(k, -0.020, 0.018, 0.0, 1, 0.01, 0.0010, 5)
		"ticket":
			var pts := PackedVector2Array()
			for j in 13:
				pts.append(v2(-0.039 + 0.0065 * j, -0.0235 if j % 2 == 0 else -0.0215))
			for j in 13:
				pts.append(v2(0.039 - 0.0065 * j, 0.0235 if j % 2 == 0 else 0.0215))
			k.prism("pp.#b39e70", pts, 0.0, 0.0009, {"bot": true})
			k.lathe_at("pt.#54201a", v2(-0.024, 0.0), PackedVector2Array([v2(0.0112, 0.0009), v2(0.0112, 0.0011), v2(0.0096, 0.0011)]), 22)
			k.bx("pt.#54201a", -0.0292, 0.0009, -0.0008, -0.0188, 0.0011, 0.0008, 0.0, "b")
			_lines(k, -0.006, 0.033, -0.010, 3, 0.0085, 0.0009, 17)
		"old_note":
			k.bx("pp.#9b8a5c", -0.074, 0.0, -0.040, 0.074, 0.0007, 0.040, 0.0)
			for q: Array in [[-0.068, -0.034, 0.068, -0.0325], [-0.068, 0.0325, 0.068, 0.034], [-0.068, -0.034, -0.0665, 0.034], [0.0665, -0.034, 0.068, 0.034]]:
				k.bx("pt.#28402f", q[0], 0.0007, q[1], q[2], 0.0009, q[3], 0.0, "b")
			for r: float in [0.0225, 0.0175, 0.0125]:
				k.lathe("pt.#28402f", PackedVector2Array([v2(r, 0.0007), v2(r, 0.0009), v2(r - 0.0014, 0.0009)]), 34)
			_lines(k, -0.058, -0.030, -0.018, 4, 0.012, 0.0007, 21)
			_lines(k, 0.030, 0.058, -0.018, 4, 0.012, 0.0007, 22)
		"bill", "bill_sand":
			Goods._sheet(k, 0.150, 0.205, 0.0010)
			_lines(k, -0.052, 0.040, -0.080, 2, 0.013, 0.0010, 31 if id == "bill" else 41)
			_lines(k, -0.058, 0.058, -0.040, 5, 0.013, 0.0010, 32 if id == "bill" else 42)
			k.bx(INK, 0.020, 0.0010, 0.052, 0.060, 0.0012, 0.0532, 0.0, "b")
		"sewn_letter":
			Goods._sheet(k, 0.150, 0.205, 0.0010)
			_lines(k, -0.060, 0.060, -0.090, 14, 0.0132, 0.0010, 51)
			for z: float in [-0.034, 0.034]:
				k.bx("pp.#a8925f", -0.075, 0.0010, z - 0.0006, 0.075, 0.0012, z + 0.0006, 0.0, "b")
				for j in 23:
					k.bx("wo.#6e1510", -0.072 + 0.0064 * j, 0.0011, z - 0.0030, -0.0708 + 0.0064 * j, 0.0019, z + 0.0030, 0.0, "b")
		"letter":
			Goods._folded(k, 0.165, 0.082, 0.0050, "wax", 0.013)
		"papers":
			for j in 9:
				k.push(Transform3D(Basis(Vector3.UP, 0.030 * sin(j * 2.7)), Vector3(0.0022 * sin(j * 3.3), 0.0040 * j, 0.0020 * cos(j * 1.9))))
				k.bx([PAPER, "pp.#c2ae82", "pp.#cdbb92"][j % 3], -0.105, 0.0, -0.074, 0.105, 0.0039, 0.074, 0.0)
				k.pop()
			for q: Array in [[0.0070, 0.0772], [0.1082, 0.0070]]:
				k.bx("sk.ox", -q[0], 0.0, -q[1], q[0], 0.0374, q[1], 0.0)
			for s: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis(Vector3.UP, s * 0.75), Vector3(0, 0.0374, 0)))
				k.bx("sk.ox", -0.0050 + s * 0.004, 0.0, -0.002, 0.0050 + s * 0.004, 0.0014, 0.050, 0.0, "b")
				k.pop()
			k.ball("sk.ox", Vector3(0, 0.0395, 0), 0.0075, 10, 0.55)
		"chart", "plan":
			_rolled(k, PAPER, 0.44, 0.0215, 0.0095)
			for x: float in [-0.030, 0.030]:
				Goods._ring(k, "sk.#2f4a5c" if id == "chart" else "sk.ox", Vector3(x, 0.0215, 0), 0.0224, 0.0012, 24, Basis(Vector3.BACK, PI * 0.5))
		"account_roll":
			_rolled(k, "pp.#b9a475", 0.21, 0.0175, 0.0065)
			for x: float in [-0.004, 0.0, 0.004]:
				Goods._ring(k, "rope", Vector3(x, 0.0175, 0), 0.0184, 0.0010, 22, Basis(Vector3.BACK, PI * 0.5))
		"cartridge":
			Goods._lying(k, "pp.#b9a475", PackedVector2Array([v2(0.0, -0.046), v2(0.0056, -0.045), v2(0.0032, -0.036), v2(0.0084, -0.031), v2(0.0088, 0.020), v2(0.0072, 0.026), v2(0.0092, 0.031), v2(0.0078, 0.039), v2(0.0, 0.042)]), 0.0092, 14)
			Goods._lying(k, "pt.#54201a", PackedVector2Array([v2(0.0090, -0.010), v2(0.0091, -0.007), v2(0.0090, -0.004)]), 0.0092, 14)
		"seeds":
			Goods.draw("seeds", k)
		"cut_ribbon":
			var a0 := PackedVector3Array()
			var a1 := PackedVector3Array()
			for j in 23:
				var t := j / 22.0
				var p := Vector3(-0.070 + 0.140 * t, 0.0008 + 0.010 * pow(maxf(sin(t * 7.4), 0.0), 2.0), 0.014 * sin(t * 5.2))
				a0.append(p + Vector3(0.003 if j == 0 else 0.0, 0, -0.0065))
				a1.append(p + Vector3(0, 0, 0.0065))
			k.sheet("sk.ox", [a0, a1], false, 1.0, true)
		"silk_ribbon":
			_coil(k, "sk.#2f4a5c", 5.0, 0.011, 0.0021, 0.019)
		# -------------------------------------------------------------- for writing and counting
		"stick_of_wax":
			k.bx("wax", -0.058, 0.0, -0.0066, 0.050, 0.0125, 0.0066, 0.0022)
			Goods._lying(k, "wax", PackedVector2Array([v2(0.0060, 0.048), v2(0.0066, 0.053), v2(0.0045, 0.059), v2(0.0, 0.061)]), 0.0064, 12)
			k.lathe_at("wax", v2(-0.034, 0.0), PackedVector2Array([v2(0.0050, 0.0125), v2(0.0044, 0.0119), v2(0.0, 0.0119)]), 12)
		"ink":
			_pot(k, "gz.#1c1a19", 0.0310, 0.052)
		"red_ink":
			_pot(k, "gz.#c2b492", 0.0310, 0.052, "gz.#5a120e")
		"quill":
			k.tube(BONE, PackedVector3Array([Vector3(-0.132, 0.0022, 0.010), Vector3(-0.050, 0.0030, 0.0), Vector3(0.050, 0.0034, -0.004), Vector3(0.128, 0.0040, 0.004)]), [0.0021, 0.0022, 0.0014, 0.0005], 7, true)
			for s: float in [-1.0, 1.0]:
				var lo := PackedVector3Array()
				var hi := PackedVector3Array()
				for j in 15:
					var t := j / 14.0
					var x := lerpf(-0.052, 0.134, t)
					var c := Vector3(x, 0.0036, 0.010 * pow((x + 0.05) / 0.18, 2.0) - 0.0035)
					lo.append(c)
					hi.append(c + Vector3(0.012, 0.0022, s * (0.0145 if s > 0.0 else 0.0095) * pow(maxf(sin(PI * clampf(t * 0.97 + 0.03, 0.0, 1.0)), 0.0), 0.5)))
				k.sheet("sk.#1b4a63" if s > 0.0 else "sk.#173a55", [lo, hi], false, 1.0, true)
		"die", "bone_die":
			k.bx(BONE, -0.0062, 0.0, -0.0062, 0.0062, 0.0124, 0.0062, 0.0012)
			var up: Array = [[0.0, 0.0]] if id == "die" else [[-0.0032, -0.0032], [0.0032, -0.0032], [0.0, 0.0], [-0.0032, 0.0032], [0.0032, 0.0032]]
			for q: Array in up:
				k.lathe_at("void", v2(q[0], q[1]), PackedVector2Array([v2(0.0012, 0.0124), v2(0.0, 0.01255)]), 9)
			var side: Array = [[0.0, 0.0]] if id == "die" else [[-0.003, 0.003], [0.003, -0.003]]      # (whoever owns the first one had a second one drilled where the six was)
			for q: Array in side:
				k.lathe_z("void", Vector3(q[0], 0.0062 + float(q[1]), 0.0062), 0.0012, 0.00015, 9)
			for q: float in [-0.0032, 0.0, 0.0032]:
				k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.0062, 0.0062, 0)))
				k.lathe_z("void", Vector3(q, q, 0.0), 0.0012, 0.00015, 9)
				k.pop()
		"qud":
			k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.0005, 0)))
			Mint.coin(k, "coin.w", "coin.d", "coin.m", 0.0112, 0.0010, 40)
			k.pop()
		"foreign_coin":
			var o := 0.0115
			var h := 0.0034
			k.bx("bron", -o, 0.0, -o, o, 0.0022, -h, 0.0004)
			k.bx("bron", -o, 0.0, h, o, 0.0022, o, 0.0004)
			k.bx("bron", -o, 0.0, -h, -h, 0.0022, h, 0.0, "ns")
			k.bx("bron", h, 0.0, -h, o, 0.0022, h, 0.0, "ns")
		"button":
			k.lathe("gilt", PackedVector2Array([v2(0.0, 0.0), v2(0.0092, 0.0), v2(0.0112, 0.0010), v2(0.0108, 0.0024), v2(0.0092, 0.0020), v2(0.0, 0.0034)]), 24)
			k.prism("gilt", PackedVector2Array([v2(-0.0040, -0.0045), v2(0.0040, -0.0045), v2(0.0040, 0.0010), v2(0.0, 0.0054), v2(-0.0040, 0.0010)]), 0.0024, 0.0042, {})
		"black_pebble":
			k.ball("noir", Vector3(0, 0.0084, 0), 0.0125, 26, 0.66)
		"white_pebble":
			k.ball("marm", Vector3(0, 0.0048, 0), 0.0072, 24, 0.66)
		"pebble":
			k.push(Transform3D(Basis.from_scale(Vector3(1.25, 1.0, 0.92)), Vector3.ZERO))
			k.ball("river", Vector3(0, 0.0095, 0), 0.0165, 24, 0.58)
			k.pop()
		"marble":
			k.ball("ony", Vector3(0, 0.0098, 0), 0.0098, 26)
		"opal":
			k.push(Transform3D(Basis.from_scale(Vector3(1.28, 1.0, 1.0)), Vector3.ZERO))
			k.lathe("gz.#b9c0c0", PackedVector2Array([v2(0.0, 0.0), v2(0.0092, 0.0), v2(0.0110, 0.0016), v2(0.0098, 0.0048), v2(0.0062, 0.0074), v2(0.0, 0.0084)]), 24)
			k.pop()
		# -------------------------------------------------------------- of iron, wood and glass
		"key":
			Goods._ring(k, "iron", Vector3(-0.036, 0.0040, 0), 0.0140, 0.0030, 20)
			Goods._ring(k, "iron", Vector3(-0.019, 0.0040, 0), 0.0046, 0.0018, 12, Basis(Vector3.BACK, PI * 0.5))
			k.tube("iron", PackedVector3Array([Vector3(-0.022, 0.0040, 0), Vector3(0.050, 0.0040, 0)]), 0.0038, 9, true)
			for j in 4:
				k.bx("iron", 0.0245 + 0.0062 * j, 0.0024, 0.0, 0.0285 + 0.0062 * j, 0.0056, [0.014, 0.018, 0.011, 0.018][j], 0.0004)
		"stick":
			Goods._lying(k, "wd.#a08558", PackedVector2Array([v2(0.0, -0.390), v2(0.0090, -0.388), v2(0.0148, -0.340), v2(0.0158, 0.180)]), 0.0170, 12)
			Goods._lying(k, "wd.#7d6440", PackedVector2Array([v2(0.0158, 0.180), v2(0.0136, 0.200), v2(0.0128, 0.260), v2(0.0136, 0.330), v2(0.0160, 0.352), v2(0.0, 0.358)]), 0.0170, 12)
			Goods._lying(k, "le.#2d2016", PackedVector2Array([v2(0.0158, 0.172), v2(0.0330, 0.173), v2(0.0330, 0.181), v2(0.0158, 0.182)]), 0.0170, 16)
		"comb":
			k.bx("wd.#a8854f", -0.050, 0.0, -0.0075, 0.050, 0.0060, 0.0075, 0.0016)
			for s: float in [-1.0, 1.0]:
				var n := 34 if s < 0.0 else 18      # (fine on the one side)
				for j in n:
					if s > 0.0 and (j == 11 or j == 12):
						continue
					var x := lerpf(-0.0455, 0.0455, j / float(n - 1))
					var w := 0.0007 if s < 0.0 else 0.0014
					k.bx("wd.#a8854f", x - w, 0.0012, minf(s * 0.0075, s * 0.030), x + w, 0.0048, maxf(s * 0.0075, s * 0.030), 0.0)
				for x: float in [-0.0484, 0.0484]:
					k.bx("wd.#a8854f", x - 0.0016, 0.0004, minf(s * 0.0075, s * 0.030), x + 0.0016, 0.0056, maxf(s * 0.0075, s * 0.030), 0.0)
		"flute":
			Goods._lying(k, "wd.#8a5f34", PackedVector2Array([v2(0.0052, -0.170), v2(0.0098, -0.169), v2(0.0100, 0.158), v2(0.0086, 0.170), v2(0.0052, 0.170)]), 0.0112, 16)
			for q: Array in [[-0.168, -0.156], [-0.004, 0.006], [0.150, 0.160]]:
				Goods._lying(k, "horn", PackedVector2Array([v2(0.0098, q[0]), v2(0.0112, float(q[0]) + 0.001), v2(0.0112, float(q[1]) - 0.001), v2(0.0098, q[1])]), 0.0112, 16)
			for j in 6:
				k.lathe_at("void", v2(-0.128 + 0.0210 * j + (0.004 if j > 2 else 0.0), 0.0), PackedVector2Array([v2(0.0030 if j == 1 or j == 4 else 0.0024, 0.0212), v2(0.0, 0.0214)]), 10)
			for s: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 0.1702, 0.0112, 0)))
				k.lathe_z("void", Vector3.ZERO, 0.0053, 0.0001, 12)
				k.pop()
		"candlestick":
			k.lathe("tin", PackedVector2Array([v2(0.0, 0.0), v2(0.054, 0.0), v2(0.056, 0.004), v2(0.050, 0.011), v2(0.022, 0.018), v2(0.012, 0.028), v2(0.015, 0.040), v2(0.010, 0.052), v2(0.0085, 0.104), v2(0.013, 0.118), v2(0.010, 0.128), v2(0.017, 0.146), v2(0.0275, 0.150), v2(0.0275, 0.153), v2(0.0135, 0.155), v2(0.0130, 0.164), v2(0.0112, 0.164), v2(0.0112, 0.150), v2(0.0, 0.150)]), 28)
		"candle":
			k.lathe("soap", PackedVector2Array([v2(0.0, 0.0), v2(0.0118, 0.0), v2(0.0112, 0.040), v2(0.0098, 0.046), v2(0.0060, 0.043), v2(0.0, 0.042)]), 18)
			k.tube("soap", PackedVector3Array([Vector3(0.0104, 0.044, 0.002), Vector3(0.0120, 0.034, 0.003), Vector3(0.0124, 0.022, 0.003)]), [0.0022, 0.0020, 0.0028], 7, true)
			k.tube("pt.#1b1917", PackedVector3Array([Vector3(0, 0.041, 0), Vector3(0.0008, 0.050, 0.0), Vector3(0.0036, 0.054, 0.001)]), 0.0011, 5, true)
		"hem_weight":
			k.lathe("wo.#5a2a22", PackedVector2Array([v2(0.0, 0.0), v2(0.0205, 0.0), v2(0.0225, 0.0030), v2(0.0190, 0.0068), v2(0.0, 0.0074)]), 8)
			k.lathe("pipe", PackedVector2Array([v2(0.0140, 0.0070), v2(0.0134, 0.0098), v2(0.0112, 0.0106), v2(0.0, 0.0104)]), 22)
		"coin_die":
			k.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.0190, 0.0), v2(0.0205, 0.0020), v2(0.0205, 0.0220), v2(0.0170, 0.0270), v2(0.0150, 0.0480), v2(0.0140, 0.0490), v2(0.0, 0.0490)]), 28)
			for r: float in [0.0122, 0.0102]:
				k.lathe("void", PackedVector2Array([v2(r, 0.0490), v2(r, 0.04912), v2(r - 0.0006, 0.04912)]), 30)
			for j in 8:
				k.push(Transform3D(Basis(Vector3.UP, TAU * j / 8.0), Vector3.ZERO))
				k.bx("void", 0.0026, 0.0490, -0.0004, 0.0088, 0.04912, 0.0004, 0.0, "b")
				k.pop()
			k.push(Transform3D(Basis(Vector3.UP, 0.62), Vector3.ZERO))
			k.bx("silv", -0.0136, 0.0490, -0.0009, 0.0136, 0.04922, 0.0009, 0.0, "b")
			k.pop()
		"tuning_key":
			k.tube("iron", PackedVector3Array([Vector3(-0.062, 0.0052, 0), Vector3(0.034, 0.0052, 0)]), 0.0036, 9)
			k.bx("iron", -0.076, 0.0, -0.0052, -0.058, 0.0104, 0.0052, 0.0012)
			k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-0.0761, 0.0052, 0)))
			k.bx("void", -0.0030, -0.0030, 0.0, 0.0030, 0.0030, 0.0001, 0.0, "n")
			k.pop()
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.040, 0, 0)))
			Goods._lying(k, "wd.#4a2f1b", PackedVector2Array([v2(0.0, -0.034), v2(0.0058, -0.033), v2(0.0072, -0.020), v2(0.0064, 0.0), v2(0.0072, 0.020), v2(0.0058, 0.033), v2(0.0, 0.034)]), 0.0072, 12)
			k.pop()
		"spectacles":
			Goods.draw("glasses", k)
		"mirror":
			Goods.draw("mirror", k)
		"spoon":
			_spoon(k, false)
		"voth_spoon":
			_spoon(k, true)
		"ring":
			Goods._ring(k, "goldm", Vector3(0, 0.0012, 0), 0.0096, 0.0012, 28)
		"tooth":
			k.push(Transform3D(Basis(Vector3.UP, 0.25), Vector3.ZERO))
			k.bx("wo.#5a2a22", -0.024, 0.0, -0.022, 0.024, 0.0016, 0.022, 0.0004)
			k.pop()
			k.push(Transform3D(Basis(Vector3.UP, 0.7), Vector3(0, 0.0016, 0)))
			_seed(k, "food.white", 0.0092, 0.0058, 0.0050)
			k.pop()
		"cup":
			k.lathe("gz.#cfd3cd", PackedVector2Array([v2(0.0, 0.0), v2(0.0185, 0.0), v2(0.0190, 0.0040), v2(0.0290, 0.0130), v2(0.0355, 0.0300), v2(0.0385, 0.0500), v2(0.0372, 0.0512), v2(0.0352, 0.0480), v2(0.0320, 0.0300), v2(0.0250, 0.0150), v2(0.0, 0.0095)]), 28)
			k.lathe("gz.nv", PackedVector2Array([v2(0.0384, 0.0484), v2(0.0388, 0.0502), v2(0.0374, 0.0515), v2(0.0362, 0.0502)]), 28)
			k.lathe("gz.nv", PackedVector2Array([v2(0.0193, 0.0040), v2(0.0212, 0.0058)]), 28)
		"phial":
			k.lathe("glass", PackedVector2Array([v2(0.0, 0.0), v2(0.0128, 0.0), v2(0.0140, 0.0030), v2(0.0140, 0.0760), v2(0.0080, 0.0880), v2(0.0076, 0.1000), v2(0.0094, 0.1030)]), 20)
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0960, 0)))
			k.lathe("wax", PackedVector2Array([v2(0.0098, 0.0), v2(0.0102, 0.0100), v2(0.0076, 0.0150), v2(0.0, 0.0165)]), 16)
			k.pop()
			k.tube("rope", PackedVector3Array([Vector3(0.0082, 0.0935, 0), Vector3(0.0160, 0.0800, 0.0060), Vector3(0.0165, 0.0660, 0.0075)]), 0.0006, 4)
			k.push(Transform3D(Basis(Vector3.UP, 1.1), Vector3(0.0165, 0.040, 0.0075)))
			k.bx(PAPER, -0.0075, 0.0, -0.0003, 0.0075, 0.0260, 0.0003, 0.0)
			k.pop()
		"soap":
			k.bx("soap.g", -0.037, 0.0, -0.025, 0.037, 0.026, 0.025, 0.0052)
			k.lathe("soap.g", PackedVector2Array([v2(0.0150, 0.0258), v2(0.0145, 0.0272), v2(0.0122, 0.0272), v2(0.0118, 0.0262), v2(0.0, 0.0262)]), 24)
		"cut_flower":
			k.tube("food.rind", PackedVector3Array([Vector3(-0.150, 0.0030, 0.010), Vector3(-0.050, 0.0045, 0.0), Vector3(0.060, 0.0120, -0.002), Vector3(0.106, 0.0200, 0.0)]), [0.0021, 0.0020, 0.0018, 0.0022], 7, true)
			_leaf(k, "food.rind", Vector3(-0.070, 0.0044, 0.001), Vector3(0.8, 0.05, 0.6), 0.070, 0.021)
			_leaf(k, "food.leaf", Vector3(-0.020, 0.0060, 0.0), Vector3(0.8, 0.10, -0.6), 0.058, 0.018)
			var ax := Vector3(0.80, 0.60, 0.0).normalized()
			var sx := Vector3(0, 0, 1)
			var sy := sx.cross(ax).normalized()
			var c := Vector3(0.106, 0.0205, 0)
			for ring in 2:
				for j in 7:
					var a := TAU * (j + 0.5 * ring) / 7.0
					var side := sx * cos(a) + sy * sin(a)
					_leaf(k, "food.white", c + side * 0.0024, (side + ax * (0.45 + 0.75 * ring)).normalized(), 0.030 - 0.006 * ring, 0.0165 - 0.002 * ring, 0.45)
			k.ball("food.saff", c + ax * 0.0050, 0.0034, 9)
		_:
			push_error("nothing drawn for " + id)
			k.bx(PAPER, -0.05, 0.0, -0.05, 0.05, 0.05, 0.05)
