extends RefCounted
## WHAT CAN BE TAKEN IN THE SANCTUM, AND WHAT HOLDS IT (2026-12-24). Three tables and the hands that draw them:
##   ITEMS   a thing one can carry: its name, its weight, what the visitor says of it, what is written on it
##   LIES    where one of them lies in the open, by zone (each on something: --part=things in tests/sanctum_walk_test.gd looks)
##   HOLDS   chests, cases, cupboards, caskets and baskets, by zone, and what is in them
## A piece that opens is built of the nodes the party yard's drawers are known by (Slide_Drawer*, Pivot_Lid*, Pivot_DoorL*), so
## KratorFurnitureCompartments (krator/furniture_compartments.gd) moves it and gives every drawer an inventory of its own. What is in a drawer is
## drawn in it, on its own floor, at its own size, and is gone from there when it has been taken.
## The things are the State's (its records say so) and are outside the residents' books: nobody's bread comes out of a visitor's pocket. The stores
## the residents live on can be looked into, not taken from (`stock`).

const Kit := preload("res://sanctum/sn_kit.gd")
const P := preload("res://sanctum/sn_parts.gd")
const Things := preload("res://sanctum/sn_things.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const Text := preload("res://sanctum/sn_goods_text.gd")
const SimPlan := preload("res://sanctum/sn_sim_plan.gd")

const PRE := "sanctum_"
## the library stones the pieces and the things are made of, over what every zone has
const KEYS := ["wood", "woods", "blk.h", "obs", "brass", "brz", "gilt", "iron", "silv", "cel", "cer", "cal", "hd.w", "mask", "parch", "musl", "velv", "felt", "dam", "page.f", "page.h", "page.d", "brzb", "gd.wick", "gd.crust", "gd.leaf", "gd.pear", "gd.deal", "gd.baize"]
const TRAY := 0.12                     # metres under the rim of a drawer's sides
const TILL := 0.16                     # and of a chest's
const BEHIND := 0.09                   # as much of it as a front board hides from whoever stands before it
const HOLDS := Text.HOLDS
const LIES := Text.LIES
const BROUGHT := Text.BROUGHT
const STORES := Text.STORES
static var ITEMS := Text.items()

static var _mats: Object = null


static func materials(mats: Object) -> void:
	_mats = mats
	mats.call("add", "gd.wick", {"lib": "reed.mat.woven", "tile": 0.34, "tint": "c9bd9a", "sat": 0.6, "macro_k": 0.25, "rough_add": 0.1, "nscale": 1.0, "spec": 0.2})
	mats.call("add", "gd.crust", {"lib": "stone.travertine", "tile": 0.5, "tint": "c79a5e", "calm": 0.35, "nscale": 0.5, "rough_add": 0.2, "spec": 0.25})
	mats.call("add", "gd.leaf", {"both": true, "lib": "paper.parchment", "tile": 0.3, "tint": "cfa93f", "gain": 1.1, "nscale": 0.6, "spec": 0.2})
	mats.call("add", "gd.deal", {"lib": "wood.softwood", "tile": 1.1, "tint": "b9a27a", "sat": 0.55, "macro_k": 0.2, "rough_add": 0.15, "nscale": 0.4, "spec": 0.25})      # (what the inside of a drawer is made of)
	mats.call("add", "gd.baize", {"lib": "cloth.cotton.muslin", "tile": 0.5, "tint": "35503f", "sat": 0.3, "rough_add": 0.3, "macro_k": 0.2, "spec": 0.12})      # (and what it is lined with)
	mats.call("add", "gd.pear", {"lib": "paper.parchment", "tile": 0.4, "tint": "a8b055", "nscale": 0.15, "rough_mul": 0.6, "spec": 0.4})


static func register(mats: Object) -> void:
	_mats = mats
	for id: String in ITEMS:
		var q: Dictionary = ITEMS[id]
		KItems.register(id, {"n": q["n"], "kg": q["kg"], "cat": q.get("cat", "goods"), "mat": q.get("mat", "wood"), "stack": q.get("stack", 1), "say": q.get("say", "")})
		KItemModels.register(id, model.bind(id))


## one of them, on the ground, its footprint's middle at the origin, its front to +z
static func model(id: String) -> Node3D:
	var k := Kit.new()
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


# ------------------------------------------------------------------ the things
static func _ring(k: Kit, key: String, c: Vector3, R: float, r: float, n := 20, turn := Basis.IDENTITY) -> void:      # (lying flat, or turned)
	var pts := PackedVector3Array()
	for j in n + 1:
		var a := TAU * j / n
		pts.append(c + turn * Vector3(cos(a) * R, 0, sin(a) * R))
	k.tube(key, pts, r, 6)


## a sheet lying flat, w across and d deep, its foot to +z, h thick
static func _sheet(k: Kit, w: float, d: float, h: float, page := "") -> void:
	k.bx("parch", -w * 0.5, 0.0, -d * 0.5, w * 0.5, h, d * 0.5, 0.0, "" if page == "" else "t")
	if page != "":
		k.panel(page, Vector3(-w * 0.5, h, d * 0.5), Vector3(w * 0.5, h, d * 0.5), Vector3(w * 0.5, h, -d * 0.5), Vector3(-w * 0.5, h, -d * 0.5), Vector3.UP)


## a letter folded in three, sealed at its middle
static func _folded(k: Kit, w: float, d: float, h: float, seal: String, r := 0.012) -> void:
	k.bx("parch", -w * 0.5, 0.0, -d * 0.5, w * 0.5, h * 0.55, d * 0.5, 0.0006)
	k.quad("parch", Vector3(-w * 0.5, h * 0.56, -d * 0.5), Vector3(w * 0.5, h * 0.56, -d * 0.5), Vector3(w * 0.5, h, d * 0.14), Vector3(-w * 0.5, h, d * 0.14), Vector3(0, 1, -0.02))
	k.quad("parch", Vector3(-w * 0.5, h * 0.56, d * 0.14), Vector3(w * 0.5, h * 0.56, d * 0.14), Vector3(w * 0.5, h, d * 0.14), Vector3(-w * 0.5, h, d * 0.14), Vector3.BACK)
	if seal != "":
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, h * 0.94, d * 0.14)))
		k.lathe(seal, PackedVector2Array([Vector2(r * 1.1, 0.0), Vector2(r * 1.08, 0.0018), Vector2(r * 0.8, 0.0026), Vector2(r * 0.74, 0.0016), Vector2(0.0, 0.0016)]), 18)
		k.pop()


## a cord once round a packet each way
static func _cord(k: Kit, key: String, w: float, d: float, h: float, r := 0.0012) -> void:
	for x: bool in [true, false]:
		var a := w * 0.5 + r if x else 0.0
		var b := 0.0 if x else d * 0.5 + r
		var v := Vector3(a, 0, b)
		k.tube(key, PackedVector3Array([-v + Vector3(0, r, 0), -v + Vector3(0, h + r, 0), v + Vector3(0, h + r, 0), v + Vector3(0, r, 0)]), r, 5)
	k.ball(key, Vector3(0, h + r * 2.0, 0), r * 2.6, 8)


## something that lies along x with its middle at the origin: prof [(radius, along)] from one end to the other, r where it rests
static func _lying(k: Kit, key: String, prof: PackedVector2Array, y: float, seg := 14) -> void:
	k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(0, y, 0)))
	k.lathe(key, prof, seg)
	k.pop()


static func draw(id: String, k: Kit) -> void:
	match id:
		"dispensation":
			_folded(k, 0.236, 0.112, 0.0055, "")
			k.bx("dam", -0.080, 0.0052, 0.004, 0.080, 0.0066, 0.028, 0.0)
			for q: Array in [[-0.055, "cel"], [0.0, "obs"], [0.055, "gilt"]]:
				k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], 0.0064, 0.016)))
				k.lathe(q[1], PackedVector2Array([Vector2(0.0145, 0.0), Vector2(0.0142, 0.0022), Vector2(0.0108, 0.0030), Vector2(0.0100, 0.0018), Vector2(0.0, 0.0018)]), 20)
				k.pop()
		"tablet":
			var out := PackedVector2Array()
			for j in 9:
				var a := PI * j / 8.0
				out.append(Vector2(-cos(a) * 0.030, -0.150 - sin(a) * 0.018))
			out.append_array([Vector2(0.036, 0.165), Vector2(-0.036, 0.165)])
			k.prism("hd.w", out, 0.0, 0.007, {"bot": true})
			k.bx("gilt", -0.0375, 0.0, 0.140, 0.0375, 0.0085, 0.167, 0.001)
			_ring(k, "dam", Vector3(0.0, 0.004, 0.176), 0.010, 0.0018, 12)
		"petition":
			_folded(k, 0.098, 0.066, 0.008, "")
			_cord(k, "velv", 0.098, 0.066, 0.008)
		"check":
			k.prism("brass", Kit.cruci(0.018, 0.026, 1, 0.004), 0.0, 0.0024, {"bot": true})
			_ring(k, "brass", Vector3(0, 0.0018, -0.033), 0.007, 0.0012, 14)
			k.bx("obs", -0.008, 0.0024, -0.004, 0.008, 0.0027, 0.000)
			k.bx("obs", -0.008, 0.0024, 0.006, 0.008, 0.0027, 0.010)
		"bun":
			k.lathe("gd.crust", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.040, 0.0), Vector2(0.049, 0.012), Vector2(0.047, 0.028), Vector2(0.032, 0.043), Vector2(0.012, 0.049), Vector2(0.0, 0.050)]), 18)
		"cup":
			k.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.020, 0.0), Vector2(0.020, 0.005), Vector2(0.031, 0.016), Vector2(0.038, 0.034), Vector2(0.041, 0.054), Vector2(0.0395, 0.0555), Vector2(0.0375, 0.052), Vector2(0.034, 0.032), Vector2(0.026, 0.016), Vector2(0.0, 0.010)]), 24)
		"leaf":
			for s: float in [-1.0, 1.0]:
				var fan := PackedVector3Array([Vector3(0, 0.0016, 0.004)])
				for j in 8:
					var a := s * (0.06 + 1.02 * j / 7.0)
					var r := 0.052 + 0.004 * sin(j * 2.3 + s)
					fan.append(Vector3(sin(a) * r, 0.0016 + 0.006 * absf(sin(a)), -cos(a) * r + 0.004))
				k.face("gd.leaf", fan, Vector3.UP)
				k.face("gd.leaf", fan, Vector3.DOWN)
			k.tube("gd.leaf", PackedVector3Array([Vector3(0, 0.0016, 0.004), Vector3(0.002, 0.0016, 0.026), Vector3(0.008, 0.0016, 0.050)]), 0.0010, 5)
		"chip":
			var a0 := PackedVector2Array([Vector2(-0.020, -0.011), Vector2(0.007, -0.017), Vector2(0.023, -0.003), Vector2(0.010, 0.015), Vector2(-0.014, 0.012)])
			var a1 := PackedVector2Array([Vector2(-0.011, -0.006), Vector2(0.004, -0.010), Vector2(0.010, -0.002), Vector2(0.005, 0.006), Vector2(-0.008, 0.005)])
			k.taper("cal", a0, 0.0, a1, 0.014, {"bot": true})
		"begun":
			_sheet(k, 0.210, 0.289, 0.0012, "page.f")
			for j in 3:      # (a line and a half of ink, and then nothing)
				k.bx("obs", -0.072, 0.0012, -0.052 + 0.012 * j, [0.066, 0.058, -0.022][j], 0.00135, -0.0502 + 0.012 * j, 0.0, "b")
		"number":
			k.prism("brass", PackedVector2Array([Vector2(-0.026, -0.011), Vector2(-0.019, -0.017), Vector2(0.019, -0.017), Vector2(0.026, -0.011), Vector2(0.026, 0.011), Vector2(0.019, 0.017), Vector2(-0.019, 0.017), Vector2(-0.026, 0.011)]), 0.0, 0.0030, {})
			for j in 4:      # (four figures, struck into it)
				k.bx("brzb", -0.0165 + 0.0088 * j, 0.0030, -0.0065, -0.0125 + 0.0088 * j, 0.00325, 0.0065 - 0.0022 * (j % 2), 0.0, "b")
		"form":
			_sheet(k, 0.210, 0.289, 0.0012, "page.f")
		"brush":
			_lying(k, "wood", PackedVector2Array([Vector2(0.0, -0.100), Vector2(0.0030, -0.099), Vector2(0.0036, -0.092), Vector2(0.0042, 0.050)]), 0.0056)
			_lying(k, "brass", PackedVector2Array([Vector2(0.0050, 0.050), Vector2(0.0054, 0.066)]), 0.0056)
			_lying(k, "obs", PackedVector2Array([Vector2(0.0052, 0.066), Vector2(0.0056, 0.074), Vector2(0.0034, 0.086), Vector2(0.0, 0.098)]), 0.0056)
		"ink":
			k.bx("obs", -0.044, 0.0, -0.011, 0.044, 0.011, 0.011, 0.0014)
			k.bx("gilt", -0.030, 0.011, -0.005, 0.012, 0.0113, 0.005)
		"stamp":
			k.bx("cer", -0.026, 0.0, -0.017, 0.026, 0.005, 0.017)
			k.bx("wood", -0.028, 0.005, -0.019, 0.028, 0.020, 0.019, 0.002, "b")
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.020, 0)))
			k.lathe("brass", PackedVector2Array([Vector2(0.013, 0.0), Vector2(0.013, 0.003), Vector2(0.0065, 0.008), Vector2(0.0065, 0.028), Vector2(0.013, 0.038), Vector2(0.0135, 0.046), Vector2(0.009, 0.053), Vector2(0.0, 0.055)]), 18)
			k.pop()
		"capsule":
			for s: float in [-1.0, 1.0]:
				_lying(k, "brass", PackedVector2Array([Vector2(0.0, -0.090), Vector2(0.022, -0.090), Vector2(0.026, -0.084), Vector2(0.026, -0.050), Vector2(0.0, -0.050)]) if s < 0.0 else PackedVector2Array([Vector2(0.0, 0.050), Vector2(0.026, 0.050), Vector2(0.026, 0.084), Vector2(0.022, 0.090), Vector2(0.0, 0.090)]), 0.031, 20)
				_lying(k, "felt", PackedVector2Array([Vector2(0.026, s * 0.068 - 0.008), Vector2(0.031, s * 0.068 - 0.007), Vector2(0.031, s * 0.068 + 0.007), Vector2(0.026, s * 0.068 + 0.008)]), 0.031, 20)
			_lying(k, "parch", PackedVector2Array([Vector2(0.019, -0.050), Vector2(0.019, 0.050)]), 0.031, 20)
			for a: float in [0.6, 2.2, 3.8, 5.4]:
				k.tube("brass", PackedVector3Array([Vector3(-0.050, 0.031 + sin(a) * 0.0235, cos(a) * 0.0235), Vector3(0.050, 0.031 + sin(a) * 0.0235, cos(a) * 0.0235)]), 0.0016, 5)
		"fuse":
			_lying(k, "cer", PackedVector2Array([Vector2(0.0, -0.030), Vector2(0.0095, -0.030), Vector2(0.0095, 0.030), Vector2(0.0, 0.030)]), 0.0115, 18)
			for s: float in [-1.0, 1.0]:
				_lying(k, "silv", PackedVector2Array([Vector2(0.0, -0.040), Vector2(0.0110, -0.040), Vector2(0.0115, -0.038), Vector2(0.0115, -0.022), Vector2(0.0095, -0.022)]) if s < 0.0 else PackedVector2Array([Vector2(0.0095, 0.022), Vector2(0.0115, 0.022), Vector2(0.0115, 0.038), Vector2(0.0110, 0.040), Vector2(0.0, 0.040)]), 0.0115, 18)
		"tile":
			k.bx("cer", -0.050, 0.0, -0.050, 0.050, 0.009, 0.050, 0.0012)
			k.bx("g.off", -0.050, 0.0091, -0.004, 0.050, 0.0094, 0.004)
		"mask":
			k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO))
			P.face(k, "mask", 0.088, 0.080, 22, 32)
			k.pop()
		"plate":
			k.bx("silv", -0.066, 0.0, -0.022, 0.066, 0.0028, 0.022, 0.0008)
			for s: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis.IDENTITY, Vector3(s * 0.058, 0.0028, 0)))
				k.lathe("obs", PackedVector2Array([Vector2(0.0022, 0.0002), Vector2(0.0, 0.0002)]), 10)
				k.pop()
		"graver":
			k.ball("wood", Vector3(-0.045, 0.013, 0), 0.013, 14, 0.9)
			_lying(k, "iron", PackedVector2Array([Vector2(0.0030, -0.036), Vector2(0.0022, 0.040), Vector2(0.0, 0.052)]), 0.010, 8)
		"bird":
			k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.0205, 0)))
			P.bird(k, "parch")
			k.pop()
		"glasses":
			for s: float in [-1.0, 1.0]:
				_ring(k, "obs", Vector3(s * 0.029, 0.0024, 0.0), 0.0205, 0.0022, 24)
				k.face("glass", _disc(Vector3(s * 0.029, 0.0024, 0.0), 0.0190), Vector3.UP)
				k.tube("obs", PackedVector3Array([Vector3(s * 0.052, 0.0024, -0.006), Vector3(s * 0.054, 0.0040, -0.012), Vector3(-s * 0.046, 0.0040 + (0.003 if s > 0.0 else 0.0), -0.030)]), 0.0014, 6, true)
			k.tube("obs", PackedVector3Array([Vector3(-0.0095, 0.0024, -0.006), Vector3(0.0, 0.0040, -0.010), Vector3(0.0095, 0.0024, -0.006)]), 0.0018, 6)
		"thread":
			k.lathe("wood", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0185, 0.0), Vector2(0.0185, 0.0045), Vector2(0.010, 0.008), Vector2(0.010, 0.046), Vector2(0.0185, 0.0495), Vector2(0.0185, 0.054), Vector2(0.004, 0.054), Vector2(0.004, 0.050), Vector2(0.0, 0.050)]), 18)
			k.lathe("velv", PackedVector2Array([Vector2(0.010, 0.009), Vector2(0.0155, 0.011), Vector2(0.0165, 0.027), Vector2(0.0155, 0.043), Vector2(0.010, 0.045)]), 18)
		"pear":
			k.lathe("gd.pear", PackedVector2Array([Vector2(0.0, 0.003), Vector2(0.012, 0.0), Vector2(0.027, 0.008), Vector2(0.0345, 0.026), Vector2(0.031, 0.044), Vector2(0.019, 0.060), Vector2(0.012, 0.073), Vector2(0.006, 0.078), Vector2(0.0, 0.077)]), 20)
			k.tube("wood", PackedVector3Array([Vector3(0, 0.074, 0), Vector3(0.002, 0.086, 0.001), Vector3(0.007, 0.096, 0.002)]), 0.0014, 6, true)
		"spoon":
			k.push(Transform3D(Basis.from_scale(Vector3(1.40, 1.0, 1.0)), Vector3(-0.060, 0.0, 0)))
			k.lathe("gd.deal", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.009, 0.0006), Vector2(0.017, 0.0050), Vector2(0.0215, 0.0125), Vector2(0.0195, 0.0130), Vector2(0.0150, 0.0070), Vector2(0.0080, 0.0036), Vector2(0.0, 0.0030)]), 22)
			k.pop()
			k.tube("gd.deal", PackedVector3Array([Vector3(-0.034, 0.0112, 0), Vector3(0.0, 0.014, 0), Vector3(0.050, 0.010, 0), Vector3(0.086, 0.0050, 0)]), [0.0052, 0.0040, 0.0040, 0.0050], 8, true)
			for x: float in [0.055, 0.066]:      # (two notches, cut across the handle and darkened with a hot wire)
				k.bx("wood", x - 0.0013, 0.0088, -0.0043, x + 0.0013, 0.0128 - 0.0040 * (x - 0.055) / 0.011 * 0.25, 0.0043, 0.0, "b")
		"ribbon":
			var lo := PackedVector3Array()
			var hi := PackedVector3Array()
			for j in 60:
				var a := j * 0.29
				var r := 0.018 + 0.0011 * a * 1.6
				var p := Vector3(cos(a) * r, 0.0006, sin(a) * r)
				lo.append(p)
				hi.append(p + Vector3(0, 0.017, 0))
			for j in 9:
				var p := lo[59] + Vector3(-0.012 * (j + 1), 0, 0.004 * sin(j * 0.9))
				lo.append(p)
				hi.append(p + Vector3(0, 0.017 * cos(minf(j * 0.18, 1.45)) + 0.0004, 0.017 * sin(minf(j * 0.18, 1.45))))
			k.sheet("dam", [lo, hi], false, 1.0, true)
		"peg":
			k.bx("brass", -0.014, 0.0, -0.030, 0.014, 0.005, 0.030, 0.0012)
			k.lathe("brass", PackedVector2Array([Vector2(0.010, 0.005), Vector2(0.0055, 0.010), Vector2(0.0050, 0.036), Vector2(0.0125, 0.046), Vector2(0.0135, 0.053), Vector2(0.008, 0.059), Vector2(0.0, 0.060)]), 16)
		"comb":
			k.bx("silv", -0.052, 0.0, -0.022, 0.052, 0.0042, -0.004, 0.0012)
			for j in 26:
				var x := -0.0495 + j * 0.00396
				k.bx("silv", x - 0.0011, 0.0006, -0.004, x + 0.0011, 0.0032, 0.024 - 0.004 * absf(j - 12.5) / 12.5)
		"pictures":
			k.bx("dam", -0.090, 0.0, -0.066, 0.090, 0.0022, 0.066)
			k.bx("parch", -0.086, 0.0022, -0.062, 0.087, 0.0150, 0.062, 0.0, "tb")
			k.bx("dam", -0.090, 0.0150, -0.066, 0.090, 0.0172, 0.066)
			k.bx("dam", -0.0915, 0.0, -0.066, -0.0895, 0.0172, 0.066)
			k.bx("parch", -0.035, 0.0172, -0.034, 0.055, 0.0175, 0.014)
		"letter":
			_folded(k, 0.165, 0.082, 0.0048, "obs")
		"letters":
			for j in 7:
				k.push(Transform3D(Basis(Vector3.UP, 0.035 * sin(j * 2.1)), Vector3(0.0015 * sin(j * 3.7), 0.0056 * j, 0.0012 * cos(j * 2.9))))
				if j < 6:
					k.bx("parch", -0.084, 0.0, -0.043, 0.084, 0.0053, 0.043, 0.0006)
				else:
					_folded(k, 0.168, 0.086, 0.0050, "")
				k.pop()
			_cord(k, "velv", 0.174, 0.090, 0.0400, 0.0014)
		"oil":
			k.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.022, 0.0), Vector2(0.027, 0.006), Vector2(0.030, 0.030), Vector2(0.026, 0.052), Vector2(0.011, 0.068), Vector2(0.009, 0.084), Vector2(0.0125, 0.090), Vector2(0.0, 0.090)]), 22)
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.090, 0)))
			k.lathe("wood", PackedVector2Array([Vector2(0.0080, 0.0), Vector2(0.0090, 0.010), Vector2(0.0, 0.012)]), 12)
			k.pop()
		"wick":
			var pts := PackedVector3Array()
			for j in 74:
				var a := j * 0.30
				pts.append(Vector3(cos(a) * (0.014 + 0.0010 * a), 0.0028, sin(a) * (0.014 + 0.0010 * a)))
			pts.append(pts[73] + Vector3(0.018, 0.0, 0.012))
			pts.append(pts[73] + Vector3(0.040, 0.0, 0.014))
			k.tube("musl", pts, 0.0028, 6, true)
		"wax":
			k.bx("obs", -0.056, 0.0, -0.0065, 0.048, 0.013, 0.0065, 0.0012)
			k.bx("gilt", 0.026, 0.0006, -0.0068, 0.040, 0.0133, 0.0068)
			_lying(k, "obs", PackedVector2Array([Vector2(0.0060, 0.046), Vector2(0.0052, 0.052), Vector2(0.0, 0.055)]), 0.0065, 10)
		"seeds":
			_folded(k, 0.070, 0.048, 0.009, "")
			_cord(k, "musl", 0.070, 0.048, 0.009, 0.0009)
		"shears":
			for s: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis(Vector3.UP, s * 0.10), Vector3(0, 0.0012 + 0.0022 * (0.5 + 0.5 * s), 0)))
				k.prism("silv", PackedVector2Array([Vector2(-0.006, -0.012), Vector2(0.006, -0.012), Vector2(0.0074, 0.016), Vector2(0.0015 * s, 0.108), Vector2(-0.0074, 0.016)]), 0.0, 0.0020, {"bot": true})
				k.tube("iron", PackedVector3Array([Vector3(0, 0.0010, -0.010), Vector3(s * 0.006, 0.0010, -0.030), Vector3(s * 0.016, 0.0010, -0.040)]), 0.0032, 7)
				k.pop()
				_ring(k, "iron", Vector3(s * 0.022, 0.0038, -0.057), 0.0165, 0.0030, 18)
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0054, 0)))
			k.lathe("brass", PackedVector2Array([Vector2(0.0048, 0.0), Vector2(0.0042, 0.0016), Vector2(0.0, 0.0020)]), 12)
			k.pop()
		"tea":
			k.lathe("musl", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.030, 0.0), Vector2(0.039, 0.010), Vector2(0.041, 0.028), Vector2(0.031, 0.047), Vector2(0.0115, 0.058), Vector2(0.0115, 0.063), Vector2(0.021, 0.074), Vector2(0.026, 0.084), Vector2(0.018, 0.079), Vector2(0.0, 0.070)]), 16)
			_ring(k, "velv", Vector3(0, 0.0605, 0), 0.0122, 0.0020, 14)
		"key":
			_ring(k, "brz", Vector3(-0.040, 0.0030, 0), 0.0125, 0.0026, 18)
			k.tube("brz", PackedVector3Array([Vector3(-0.027, 0.0034, 0), Vector3(0.044, 0.0034, 0)]), 0.0033, 8, true)
			k.bx("brz", 0.028, 0.0016, 0.0, 0.034, 0.0050, 0.014)
			k.bx("brz", 0.037, 0.0016, 0.0, 0.042, 0.0050, 0.018)
			k.ball("brz", Vector3(-0.025, 0.0036, 0), 0.0048, 10)
		"mirror":
			k.push(Transform3D(Basis.IDENTITY, Vector3(-0.030, 0, 0)))
			k.lathe("brz", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.048, 0.0), Vector2(0.050, 0.003), Vector2(0.048, 0.0056), Vector2(0.041, 0.0056), Vector2(0.040, 0.0040), Vector2(0.016, 0.0044), Vector2(0.013, 0.0070), Vector2(0.0, 0.0078)]), 30)
			k.pop()
			k.tube("brz", PackedVector3Array([Vector3(0.017, 0.0032, 0), Vector3(0.036, 0.0032, 0), Vector3(0.084, 0.0040, 0)]), [0.0060, 0.0036, 0.0052], 8, true)
		"doll":
			k.push(Transform3D(Basis.from_scale(Vector3(1.0, 0.50, 1.0)), Vector3(0, 0.0135, 0.012)))
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			k.lathe("felt", PackedVector2Array([Vector2(0.0, -0.046), Vector2(0.011, -0.044), Vector2(0.024, -0.024), Vector2(0.028, 0.030), Vector2(0.034, 0.066), Vector2(0.0, 0.066)]), 16)
			k.pop()
			k.pop()
			k.ball("musl", Vector3(0, 0.0170, -0.054), 0.0190, 16, 0.85)
			for s: float in [-1.0, 1.0]:
				k.tube("obs", PackedVector3Array([Vector3(s * 0.0035, 0.0320, -0.0530), Vector3(s * 0.0070, 0.0312, -0.0512), Vector3(s * 0.0110, 0.0290, -0.0530)]), 0.0008, 4)
				k.tube("felt", PackedVector3Array([Vector3(s * 0.018, 0.012, -0.022), Vector3(s * 0.038, 0.007, 0.004), Vector3(s * 0.044, 0.006, 0.020)]), [0.0085, 0.0070, 0.0055], 8, true)
		"boat":
			var lo2 := PackedVector2Array([Vector2(-0.056, 0.0), Vector2(-0.036, -0.013), Vector2(0.030, -0.013), Vector2(0.050, 0.0), Vector2(0.030, 0.013), Vector2(-0.036, 0.013)])
			var hi2 := PackedVector2Array([Vector2(-0.078, 0.0), Vector2(-0.044, -0.024), Vector2(0.040, -0.023), Vector2(0.066, 0.0), Vector2(0.040, 0.023), Vector2(-0.044, 0.024)])
			k.taper("woods", lo2, 0.0, hi2, 0.030, {"bot": true})
			k.bx("wood", -0.020, 0.030, -0.014, 0.030, 0.043, 0.014, 0.002, "b")
			k.tube("wood", PackedVector3Array([Vector3(-0.026, 0.030, 0), Vector3(-0.026, 0.120, 0)]), 0.0018, 6, true)
			k.quad("parch", Vector3(-0.0275, 0.046, -0.030), Vector3(-0.0275, 0.046, 0.030), Vector3(-0.0275, 0.114, 0.024), Vector3(-0.0275, 0.114, -0.024), Vector3.LEFT)
			k.quad("parch", Vector3(-0.0245, 0.046, -0.030), Vector3(-0.0245, 0.046, 0.030), Vector3(-0.0245, 0.114, 0.024), Vector3(-0.0245, 0.114, -0.024), Vector3.RIGHT)
		"cog":
			var g := PackedVector2Array()
			for j in 48:
				var a := TAU * j / 48.0
				g.append(Vector2(cos(a), sin(a)) * (0.038 if (j / 2) % 2 == 0 else 0.0325))
			k.prism("brz", g, 0.0, 0.0050, {"bot": true})
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0050, 0)))
			k.lathe("brz", PackedVector2Array([Vector2(0.012, 0.0), Vector2(0.012, 0.0060), Vector2(0.006, 0.0060), Vector2(0.006, 0.0008), Vector2(0.0, 0.0008)]), 18)
			k.pop()
		"finger":
			k.tube("hd.w", PackedVector3Array([Vector3(-0.044, 0.0095, 0), Vector3(-0.012, 0.0110, 0), Vector3(-0.010, 0.0112, 0), Vector3(0.016, 0.0100, 0), Vector3(0.018, 0.0098, 0), Vector3(0.036, 0.0072, 0), Vector3(0.042, 0.0062, 0)]), [0.0095, 0.0088, 0.0086, 0.0080, 0.0078, 0.0068, 0.0030], 14, true)
			for x: float in [-0.044, -0.011, 0.017]:
				_ring(k, "brass", Vector3(x, 0.0100, 0), 0.0092 if x < -0.02 else 0.0086, 0.0010, 16, Basis(Vector3.BACK, PI * 0.5))
		"tin":
			k.lathe("brass", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0290, 0.0), Vector2(0.0300, 0.0010), Vector2(0.0300, 0.0080), Vector2(0.0312, 0.0084), Vector2(0.0312, 0.0140), Vector2(0.0300, 0.0152), Vector2(0.0230, 0.0152), Vector2(0.0220, 0.0142), Vector2(0.0, 0.0142)]), 28)
		"blanket":
			for j in 4:
				k.bx("felt", -0.200 + 0.004 * (j % 2), 0.018 * j, -0.140 + 0.003 * j, 0.200 - 0.003 * j, 0.018 * j + 0.0176, 0.140 - 0.004 * (j % 2), 0.007)
			k.bx("velv", -0.2005, 0.0, 0.060, 0.2005, 0.0726, 0.072, 0.0)
		"tally":
			for s: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis(Vector3.UP, s * 0.05), Vector3(0, 0, s * 0.011)))
				k.bx("woods", -0.082, 0.0, -0.0060, 0.082, 0.0075, 0.0060, 0.0010)
				for j in 9:
					k.bx("obs", -0.064 + 0.013 * j, 0.0070, -0.0063, -0.061 + 0.013 * j, 0.0078, 0.0063)
				k.pop()
		_:
			push_error("nothing drawn for " + id)
			k.bx("parch", -0.05, 0.0, -0.05, 0.05, 0.05, 0.05)


static func _disc(c: Vector3, r: float, n := 20) -> PackedVector3Array:
	var out := PackedVector3Array()
	for j in n:
		out.append(c + Vector3(cos(TAU * j / n) * r, 0, sin(TAU * j / n) * r))
	return out


# ------------------------------------------------------------------ what opens
## a node of its own under a piece: a drawer, a lid, a door
static func _sub(z: Node3D, root: Node3D, nm: String, k: Kit, xf: Transform3D) -> Node3D:
	var n := Node3D.new()
	n.name = nm
	n.transform = xf
	root.add_child(n)
	k.build(n, z.get("mats"), null, z.call("layers"))
	for c: Node in n.get_children():
		(c as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return n


## a closed eye, the house's sign for "shut": a lid's low arc with its corners drawn up. On what faces +z at `c`, w wide
static func _eye(k: Kit, key: String, c: Vector3, w: float, r := 0.0022) -> void:
	var a := PackedVector3Array()
	for j in 11:
		var t := j / 5.0 - 1.0
		a.append(c + Vector3(t * w * 0.5, w * 0.16 * (t * t) - w * 0.08, 0))
	k.tube(key, a, r, 6, true)
	k.tube(key, PackedVector3Array([c + Vector3(-w * 0.40, w * 0.20, 0), c + Vector3(0, w * 0.27, 0), c + Vector3(w * 0.40, w * 0.20, 0)]), r * 0.7, 6, true)


## a case of drawers against a wall. of: what it is made of; n: how many drawers
static func _case(z: Node3D, nm: String, xf: Transform3D, o: Dictionary) -> Array:
	var w: float = o.get("w", 0.92)
	var d: float = o.get("d", 0.48)
	var h: float = o.get("h", 0.80)
	var n: int = o.get("n", 2)
	var m: String = o.get("of", "wood")
	var t: String = o.get("trim", "brass")
	var T := 0.024
	var k := Kit.new()
	var hw := w * 0.5
	var hd := d * 0.5
	k.bx("blk.h", -hw - 0.016, 0.0, -hd, hw + 0.016, 0.060, hd + 0.016, 0.006, "b")
	for s: float in [-1.0, 1.0]:
		k.bx(m, minf(s * hw, s * (hw - T)), 0.060, -hd, maxf(s * hw, s * (hw - T)), h - 0.030, hd, 0.003, "bt")
		k.bx(t, s * (hw - T * 0.5) - 0.003, 0.064, hd, s * (hw - T * 0.5) + 0.003, h - 0.034, hd + 0.0022, 0.0, "n")
	k.bx(m, -hw + T, 0.060, -hd, hw - T, h - 0.030, -hd + 0.012, 0.0, "btew")
	k.bx(m, -hw + T, 0.060, -hd + 0.012, hw - T, 0.074, hd - 0.002, 0.0, "bnew")
	k.bx("blk.h" if m != "blk.h" else "obs", -hw - 0.016, h - 0.030, -hd, hw + 0.016, h, hd + 0.016, 0.008)
	k.sol_box(-hw - 0.016, 0.0, -hd, hw + 0.016, h, hd + 0.016)
	var lo := 0.074
	var each := (h - 0.030 - lo) / n
	for j in range(1, n):
		k.bx(m, -hw + T, lo + each * j - 0.007, -hd + 0.012, hw - T, lo + each * j + 0.007, hd - 0.002, 0.0, "new")
	var root: Node3D = z.call("mover", nm, k, xf, true)
	var out: Array = []
	for j in n:      # (from the top)
		var y0 := lo + each * (n - 1 - j) + (0.010 if j < n - 1 else 0.003)
		var y1 := lo + each * (n - j) - (0.010 if j > 0 else 0.003)
		var q := Kit.new()
		var x := hw - T - 0.003
		var H := y1 - y0
		var F := hd - 0.004
		q.bx(m, -x, 0.0, F - 0.020, x, H, F, 0.003)
		var bz := -hd + 0.030
		var hs := H * 0.72
		for s: float in [-1.0, 1.0]:
			q.bx("gd.deal", minf(s * (x - 0.004), s * (x - 0.014)), 0.004, bz, maxf(s * (x - 0.004), s * (x - 0.014)), hs, F - 0.020, 0.0, "s")
		q.bx("gd.deal", -x + 0.014, 0.004, bz, x - 0.014, hs, bz + 0.010, 0.0, "ew")
		q.bx("gd.deal", -x + 0.014, 0.004, bz + 0.010, x - 0.014, 0.012, F - 0.020, 0.0, "new")
		# a drawer is a forearm deep, and what lies on its floor cannot be seen by whoever stands before it: it has a tray in it, lined, a hand under the rim
		var tray := maxf(0.0122, hs - TRAY)
		if tray > 0.02:
			q.bx("gd.deal", -x + 0.014, tray - 0.010, bz + 0.010, x - 0.014, tray - 0.0022, F - 0.020, 0.0, "new")
			q.bx("gd.baize", -x + 0.015, tray - 0.0022, bz + 0.011, x - 0.015, tray, F - 0.021, 0.0, "bnew")
		# its face: a frame of brass thread, a ring to pull it by, a slip that says what is in it
		for s: float in [-1.0, 1.0]:
			q.bx(t, s * (x - 0.028) - 0.0014, 0.026, F, s * (x - 0.028) + 0.0014, H - 0.026, F + 0.0012, 0.0, "n")
			q.bx(t, -x + 0.028, H * 0.5 + s * (H * 0.5 - 0.027) - 0.0014, F, x - 0.028, H * 0.5 + s * (H * 0.5 - 0.027) + 0.0014, F + 0.0012, 0.0, "n")
		q.lathe_z(t, Vector3(0, H * 0.52, F), 0.018, 0.008)
		_ring(q, t, Vector3(0, H * 0.52 - 0.026, F + 0.008), 0.024, 0.0032, 20, Basis(Vector3.RIGHT, PI * 0.5 - 0.10))
		q.bx(t, -x * 0.62 - 0.040, H * 0.52 - 0.016, F, -x * 0.62 + 0.040, H * 0.52 + 0.016, F + 0.0024, 0.0, "n")
		q.bx("parch", -x * 0.62 - 0.035, H * 0.52 - 0.011, F + 0.0024, -x * 0.62 + 0.035, H * 0.52 + 0.011, F + 0.0030, 0.0, "n")
		var part := _sub(z, root, "Slide_Drawer" + (["Top", "Bottom"][j] if n == 2 else ("Mid%d" % j if j > 0 and j < n - 1 else ("Top" if j == 0 else "Bottom"))), q, Transform3D(Basis.IDENTITY, Vector3(0, y0, 0)))
		out.append({"node": part, "at": Vector3(0, y0 + H * 0.5, hd), "shapes": [part], "floors": [[part, AABB(Vector3(-x + 0.020, tray, bz + 0.016), Vector3((x - 0.020) * 2.0, H - 0.006 - tray, F - 0.026 - bz - 0.016))]]})
	return out


## a coffer: its lid turns on a line three fingers before its back, so it can stand against a wall
static func _coffer(z: Node3D, nm: String, xf: Transform3D, o: Dictionary) -> Array:
	var w: float = o.get("w", 0.96)
	var d: float = o.get("d", 0.50)
	var hb: float = o.get("h", 0.42)
	var m: String = o.get("of", "wood")
	var t: String = o.get("trim", "brass")
	var small: bool = w < 0.5
	var T := 0.010 if small else 0.026
	var foot := 0.012 if small else 0.050
	var lid := 0.030 if small else 0.056
	var bk := lid + 0.006
	var hw := w * 0.5
	var hd := d * 0.5
	var k := Kit.new()
	if small:
		for s: float in [-1.0, 1.0]:
			for s2: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis.IDENTITY, Vector3(s * (hw - 0.022), 0, s2 * (hd - 0.022))))
				k.lathe(t, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.008, 0.0), Vector2(0.012, 0.006), Vector2(0.009, foot), Vector2(0.0, foot)]), 12)
				k.pop()
	else:
		k.bx("blk.h", -hw - 0.012, 0.0, -hd, hw + 0.012, foot, hd + 0.012, 0.006, "b")
	k.bx(m, -hw, foot, -hd, hw, hb, -hd + T, 0.002, "b")
	k.bx(m, -hw, foot, hd - T, hw, hb, hd, 0.002, "b")
	for s: float in [-1.0, 1.0]:
		k.bx(m, minf(s * hw, s * (hw - T)), foot, -hd + T, maxf(s * hw, s * (hw - T)), hb, hd - T, 0.0, "bns")
	k.bx(m, -hw + T, foot, -hd + T, hw - T, foot + 0.010, hd - T, 0.0, "newst" if small else "news")
	if small:      # (black stone inside and out would swallow a key: it is lined with undyed stuff)
		var li := 0.0010
		k.bx("musl", -hw + T, foot + 0.0095, -hd + T, hw - T, foot + 0.0102, hd - T, 0.0, "bnews")
		k.bx("musl", -hw + T, foot + 0.0102, -hd + T, hw - T, hb - 0.004, -hd + T + li, 0.0, "bnew")
		k.bx("musl", -hw + T, foot + 0.0102, hd - T - li, hw - T, hb - 0.004, hd - T, 0.0, "bsew")
		for s: float in [-1.0, 1.0]:
			k.bx("musl", minf(s * (hw - T), s * (hw - T - li)), foot + 0.0102, -hd + T + li, maxf(s * (hw - T), s * (hw - T - li)), hb - 0.004, hd - T - li, 0.0, "bns")
	k.bx(m, -hw, hb, -hd, hw, hb + lid, -hd + bk, 0.003, "b")
	var y0 := foot + 0.010
	var rim := 0.0
	if not small and hb - TILL - y0 > 0.06:      # (a chest is deeper still: what one wants at hand lies in the tray at the top of it, of light wood, and lined)
		y0 = hb - TILL
		rim = 0.008
		k.bx("musl", -hw + T, y0 - 0.002, -hd + T, hw - T, y0, hd - T, 0.0, "bnews")
		for s: float in [-1.0, 1.0]:
			k.bx("gd.deal", -hw + T, y0, minf(s * (hd - T), s * (hd - T - rim)), hw - T, y0 + 0.052, maxf(s * (hd - T), s * (hd - T - rim)), 0.0, "bew" + ("s" if s > 0.0 else "n"))
			k.bx("gd.deal", minf(s * (hw - T), s * (hw - T - rim)), y0, -hd + T + rim, maxf(s * (hw - T), s * (hw - T - rim)), y0 + 0.052, hd - T - rim, 0.0, "bns" + ("e" if s > 0.0 else "w"))
	var sx := hw * 0.60
	if small:      # threads of gold round it, and an eye
		for y: float in [foot + 0.010, hb - 0.008]:
			k.bx(t, -hw + 0.006, y - 0.0008, hd, hw - 0.006, y + 0.0008, hd + 0.0008, 0.0, "n")
			for s: float in [-1.0, 1.0]:
				k.bx(t, s * (hw + 0.0004) - 0.0004, y - 0.0008, -hd + 0.006, s * (hw + 0.0004) + 0.0004, y + 0.0008, hd - 0.006)
		_eye(k, t, Vector3(0, (foot + hb) * 0.5, hd + 0.001), 0.070, 0.0013)
	else:
		for s: float in [-1.0, 1.0]:
			k.bx(t, s * sx - 0.018, foot + 0.004, hd, s * sx + 0.018, hb - 0.004, hd + 0.0026, 0.0, "n")
			for y: float in [0.24, 0.76]:
				k.lathe_z(t, Vector3(s * sx, lerpf(foot, hb, y), hd + 0.0026), 0.007, 0.004, 10)
		k.bx(t, -0.045, hb - 0.090, hd, 0.045, hb - 0.004, hd + 0.0030, 0.0, "n")
		_eye(k, "gilt", Vector3(0, hb - 0.046, hd + 0.0040), 0.060, 0.0018)
	k.sol_box(-hw - 0.012, 0.0, -hd, hw + 0.012, hb + lid, hd + 0.012)
	var root: Node3D = z.call("mover", nm, k, xf, not small)
	var q := Kit.new()
	var D := d - bk
	q.bx(m, -hw - 0.004, 0.0015, 0.001, hw + 0.004, lid, D + 0.006, 0.004 if small else 0.010)
	if small:
		for a: Array in [[-hw + 0.014, 0.012, hw - 0.014, 0.0136], [-hw + 0.014, D - 0.010, hw - 0.014, D - 0.0084]]:
			q.bx(t, a[0], lid, a[1], a[2], lid + 0.0008, a[3], 0.0, "b")
		for s: float in [-1.0, 1.0]:
			q.bx(t, s * (hw - 0.0148) - 0.0008, lid, 0.012, s * (hw - 0.0148) + 0.0008, lid + 0.0008, D - 0.0084, 0.0, "b")
	else:
		for s: float in [-1.0, 1.0]:
			q.bx(t, s * sx - 0.018, lid, 0.006, s * sx + 0.018, lid + 0.0026, D - 0.004, 0.0, "b")
			q.bx(t, s * sx - 0.018, 0.010, D + 0.006, s * sx + 0.018, lid - 0.010, D + 0.0086, 0.0, "n")
		q.bx(t, -0.022, -0.030, D + 0.006, 0.022, lid - 0.010, D + 0.0100, 0.0, "n")
	var part := _sub(z, root, "Pivot_Lid", q, Transform3D(Basis.IDENTITY, Vector3(0, hb, -hd + bk)))
	return [{"node": part, "at": Vector3(0, hb + lid * 0.5, 0.05), "shapes": [root], "floors": [[root, AABB(Vector3(-hw + T + rim + 0.006, y0 + 0.0002, -hd + T + rim + 0.006), Vector3((hw - T - rim - 0.006) * 2.0, hb - 0.002 - y0, (hd - T - rim - 0.006) * 2.0))]]}]


## a cupboard with one door, hung on its left, and shelves
static func _press(z: Node3D, nm: String, xf: Transform3D, o: Dictionary) -> Array:
	var w: float = o.get("w", 0.68)
	var d: float = o.get("d", 0.40)
	var h: float = o.get("h", 1.74)
	var n: int = o.get("n", 3)
	var m: String = o.get("of", "wood")
	var t: String = o.get("trim", "brass")
	var T := 0.024
	var hw := w * 0.5
	var hd := d * 0.5
	var k := Kit.new()
	k.bx("blk.h", -hw - 0.014, 0.0, -hd, hw + 0.014, 0.080, hd + 0.012, 0.006, "b")
	for s: float in [-1.0, 1.0]:
		k.bx(m, minf(s * hw, s * (hw - T)), 0.080, -hd, maxf(s * hw, s * (hw - T)), h - 0.060, hd - 0.024, 0.0, "bt")
	k.bx(m, -hw + T, 0.080, -hd, hw - T, h - 0.060, -hd + 0.012, 0.0, "btew")
	k.bx(m, -hw - 0.010, h - 0.060, -hd, hw + 0.010, h - 0.030, hd + 0.006, 0.004)
	k.bx(m, -hw - 0.024, h - 0.030, -hd, hw + 0.024, h, hd + 0.020, 0.008, "b")
	k.bx(t, -hw - 0.010, h - 0.0325, hd + 0.006, hw + 0.010, h - 0.0300, hd + 0.010, 0.0, "nt")
	k.sol_box(-hw - 0.014, 0.0, -hd, hw + 0.014, h, hd + 0.012)
	var floors: Array = []
	var each := (h - 0.060 - 0.080) / n
	for j in n:
		var y := 0.080 + each * j
		k.bx(m, -hw + T, y, -hd + 0.012, hw - T, y + 0.016, hd - 0.030, 0.0, "newb" if j == 0 else "new")
		floors.append(AABB(Vector3(-hw + T + 0.010, y + 0.0162, -hd + 0.020), Vector3((hw - T - 0.010) * 2.0, each - 0.05, d - 0.060)))
	var root: Node3D = z.call("mover", nm, k, xf, true)
	var q := Kit.new()
	var W := w - 0.004
	var H := h - 0.060 - 0.080 - 0.006
	q.bx(m, 0.0, 0.0, -0.022, W, H, 0.0, 0.003)
	for a: Array in [[0.05, H - 0.62], [H - 0.56, H - 0.05]]:      # two fields, a thread of brass round each
		q.bx(m, 0.050, a[0], 0.0, W - 0.050, a[1], 0.006, 0.006, "n")
		for y: float in [float(a[0]) + 0.018, float(a[1]) - 0.018]:
			q.bx(t, 0.068, y - 0.0012, 0.006, W - 0.068, y + 0.0012, 0.0070, 0.0, "n")
		for x: float in [0.068, W - 0.068]:
			q.bx(t, x - 0.0012, float(a[0]) + 0.018, 0.006, x + 0.0012, float(a[1]) - 0.018, 0.0070, 0.0, "n")
	q.lathe_z("cel", Vector3(W * 0.5, H - 0.305, 0.006), 0.090, 0.008, 28)
	_eye(q, t, Vector3(W * 0.5, H - 0.312, 0.0150), 0.105, 0.0024)
	q.lathe_z(t, Vector3(W - 0.030, H * 0.52, 0.0), 0.013, 0.020, 14)
	var part := _sub(z, root, "Pivot_DoorL", q, Transform3D(Basis.IDENTITY, Vector3(-hw + 0.002, 0.083, hd)))
	floors.sort_custom(func(a: AABB, b: AABB) -> bool: return absf(a.position.y - 0.95) < absf(b.position.y - 0.95))      # (the shelf at one's hand first)
	return [{"node": part, "at": Vector3(0, h * 0.56, hd), "shapes": [root], "floors": floors.map(func(b: AABB) -> Array: return [root, b])}]


## a round-cornered outline, for what is woven
static func _round(hw: float, hd: float, r: float, y: float, n := 5) -> PackedVector3Array:
	var out := PackedVector3Array()
	for c in 4:
		var cx := (hw - r) * (1.0 if c in [0, 3] else -1.0)
		var cz := (hd - r) * (1.0 if c in [0, 1] else -1.0)
		for j in n + 1:
			var a := PI * 0.5 * (c + float(j) / n)
			out.append(Vector3(cx + cos(a) * r, y, cz + sin(a) * r))
	out.append(out[0])
	return out


## a traveller's basket with a lid, and the cloth it is carried by
static func _basket(z: Node3D, nm: String, xf: Transform3D, o: Dictionary) -> Array:
	var hw: float = float(o.get("w", 0.50)) * 0.5
	var hd: float = float(o.get("d", 0.34)) * 0.5
	var h: float = o.get("h", 0.28)
	var k := Kit.new()
	var out: Array = []
	var ins: Array = []
	for j in 6:
		var u := j / 5.0
		var b := 0.86 + 0.14 * sin(u * PI * 0.5) + 0.02 * sin(u * PI)
		out.append(_round(hw * b, hd * b, 0.055, 0.006 + (h - 0.006) * u))
		ins.append(_round(hw * b - 0.010, hd * b - 0.010, 0.046, 0.016 + (h - 0.016) * u))
	k.sheet("gd.wick", out, true, -1.0, true)
	k.sheet("gd.wick", ins, true, 1.0, true)
	var bot := _round(hw * 0.86 - 0.010, hd * 0.86 - 0.010, 0.046, 0.016)
	bot.remove_at(bot.size() - 1)
	k.face("gd.wick", bot, Vector3.UP)
	var under := _round(hw * 0.86, hd * 0.86, 0.055, 0.004)
	k.tube("gd.deal", under, 0.0060, 6)
	k.tube("gd.deal", _round(hw + 0.001, hd + 0.001, 0.056, h), 0.0075, 7)
	k.sol_box(-hw, 0.0, -hd, hw, h + 0.05, hd)
	var root: Node3D = z.call("mover", nm, k, xf, true)
	var q := Kit.new()
	var top: Array = []
	for j in 6:
		var u := j / 5.0
		var s := cos(u * PI * 0.5)
		top.append(_round(maxf(hw * s, 0.012), maxf(hd * s, 0.012), maxf(0.055 * s, 0.006), 0.010 + 0.042 * sin(u * PI * 0.5)))
	for r in top.size():      # (into the frame of its hinge)
		var row: PackedVector3Array = top[r]
		for j in row.size():
			row[j] = row[j] + Vector3(0, 0, hd)
		top[r] = row
	q.sheet("gd.wick", top, true, -1.0, true)
	var crown: PackedVector3Array = top[top.size() - 1]
	crown.remove_at(crown.size() - 1)
	q.face("gd.wick", crown, Vector3.UP)
	q.face("gd.wick", crown, Vector3.DOWN)
	var rim: PackedVector3Array = _round(hw + 0.002, hd + 0.002, 0.057, 0.012)
	for j in rim.size():
		rim[j] = rim[j] + Vector3(0, 0, hd)
	q.tube("gd.deal", rim, 0.0075, 7)
	var cloth: String = o.get("cloth", "velv")
	for s: float in [-1.0, 1.0]:
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for j in 13:
			var t := PI * j / 12.0
			var y := 0.014 + 0.046 * sin(t)
			var zz := hd - cos(t) * (hd + 0.004)
			a.append(Vector3(s * hw * 0.52 - 0.018, y * (1.0 - 0.08), zz))
			b.append(Vector3(s * hw * 0.52 + 0.018, y * (1.0 - 0.08), zz))
		q.sheet(cloth, [a, b], false, 1.0, true)
	var part := _sub(z, root, "Pivot_Lid", q, Transform3D(Basis.IDENTITY, Vector3(0, h, -hd)))
	return [{"node": part, "at": Vector3(0, h + 0.03, 0), "shapes": [root], "floors": [[root, AABB(Vector3(-hw * 0.80, 0.0162, -hd * 0.76), Vector3(hw * 1.60, h, hd * 1.52))]]}]


# ------------------------------------------------------------------ into the zones
static func _v(q: Array) -> Vector3:
	return Vector3(q[0], q[1], q[2])


static func furnish(z: Node3D) -> void:
	var id: String = z.get("id")
	furnish_list(z, HOLDS.get(id, []))
	for q: Array in LIES.get(id, []):      # [what, x, y, z, yaw]
		lay(z, PRE + str(q[0]), 1, Vector3(q[1], q[2], q[3]), deg_to_rad(float(q[4])), str(q[5]) if q.size() > 5 else "")


static func furnish_list(z: Node3D, list: Array) -> void:
	for q: Dictionary in list:
		var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(float(q.get("yaw", 0.0)))), _v(q["p"]))
		var parts: Array
		match str(q["is"]):
			"case": parts = _case(z, "Hold_" + str(q["id"]), xf, q)
			"coffer", "casket": parts = _coffer(z, "Hold_" + str(q["id"]), xf, ({"w": 0.34, "d": 0.22, "h": 0.112, "of": "obs", "trim": "gilt"} if str(q["is"]) == "casket" else {}).merged(q, true))
			"press": parts = _press(z, "Hold_" + str(q["id"]), xf, q)
			"basket": parts = _basket(z, "Hold_" + str(q["id"]), xf, q)
		for j in parts.size():
			var c: Dictionary = parts[j]
			var h: Dictionary = (q["in"] as Array)[j] if q.has("in") else q
			z.call("use", xf * (c["at"] as Vector3), str(h.get("prompt", {"case": "Pull out the drawer", "coffer": "Open the coffer", "casket": "Open the casket", "press": "Open the cupboard", "basket": "Open the basket"}[q["is"]])),
				_open.bind(z, "%s.%d" % [q["id"], j]), {"kind": "store", "id": "%s.%d" % [q["id"], j], "name": h.get("name", q.get("name", "")), "sub": h.get("sub", q.get("sub", "")), "says": h.get("says", q.get("says", "")),
				"reach": 2.3, "shapes": c["shapes"], "part": c["node"], "root": (c["node"] as Node3D).get_parent(), "floors": c["floors"], "with": h.get("with", []), "places": int(h.get("places", 8)), "sealed": bool(h.get("sealed", false))})


static func _open(_c: Variant, z: Node3D, id: String) -> bool:
	for u: Dictionary in (z.get("uses") as Array):
		if str(u.get("id", "")) == id:
			return bool(((z.get("host") as Node).get("touch") as Node).call("open", z, u))
	return false


static func _take(_c: Variant, z: Node3D, id: String) -> bool:
	for u: Dictionary in (z.get("uses") as Array):
		if str(u.get("id", "")) == id:
			return bool(((z.get("host") as Node).get("touch") as Node).call("take", z, u))
	return false


static var _laid := 0
## n of a thing on a floor or a table, `at` in the zone's own axes. (A tool or a test without the host's table still gets the use)
static func lay(z: Node3D, item: String, n: int, at: Vector3, yaw: float, sub := "", up := Vector3.UP) -> Dictionary:
	_laid += 1
	var one := KItemThumbs.model(item) if KItemThumbs.has_model(item) else model(item)      # (asked for a thing nobody has registered yet, its table keeps "none" for good)
	var bb := KItemThumbs.bounds(one)
	var nodes: Array = []
	var many := clampi(n, 1, 5)
	for j in many:
		var m: Node3D = one if j == 0 else (one.duplicate() as Node3D)
		m.name = "Lies_%d_%d" % [_laid, j]
		var off := Vector3.ZERO if j == 0 else Vector3(cos(TAU * j / 5.0 + 0.7), 0, sin(TAU * j / 5.0 + 0.7)) * (maxf(bb.size.x, bb.size.z) * 0.72 + 0.01)
		m.transform = Transform3D((Basis.IDENTITY if up == Vector3.UP else Basis(Quaternion(Vector3.UP, up))) * Basis(Vector3.UP, yaw + 0.9 * j), at + off)
		m.set_meta("moves", true)
		for c: Node in ([m] + m.find_children("*", "GeometryInstance3D", true, false)):
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).layers = z.call("layers")
		z.add_child(m)
		nodes.append(m)
	var nm := KItems.label(item) if KItems.has_item(item) else str((ITEMS.get(item, {}) as Dictionary).get("n", item))
	var id := "lies.%d" % _laid
	return z.call("use", at + Vector3(0, maxf(bb.size.y * 0.5, 0.01), 0), "Take the " + nm, _take.bind(z, id), {"kind": "take", "id": id, "name": nm, "item": item, "n": n, "reach": 2.2, "sub": sub, "shapes": nodes, "on": at})


## (once every zone is finished) every drawer, lid and door under the yard's hand, and filled
static func open_up(zones: Dictionary, wood: Node, pre := PRE) -> void:
	for id: String in zones:
		var by := {}
		for u: Dictionary in ((zones[id] as Node3D).get("uses") as Array):
			if u.has("part"):
				by.get_or_add(u["root"], []).append(u)
		for root: Node3D in by:
			for cid: String in (wood.call("register_furniture", root, str(by[root][0]["name"])) as Array):
				var c: Dictionary = (wood.get("compartments") as Dictionary)[cid]
				for u: Dictionary in by[root]:
					if u["part"] == c["node"]:
						u["comp"] = cid
						var inv: RefCounted = c["inv"]
						inv.body.resize(int(u["places"]))
						inv.body.fill(null)
						for q: Variant in (u["with"] as Array):
							inv.call("add", pre + str(q[0] if q is Array else q), int(q[1]) if q is Array else 1)
						u["inv"] = inv
						inv.connect("changed", show_in.bind(u, zones[id]))
						show_in(u, zones[id])


## what is in a drawer lies in it: on its floors, row by row, nothing over an edge, and at its own size
static func show_in(u: Dictionary, z: Node3D) -> void:
	for n: Node3D in u.get("inside", []):
		n.queue_free()
	var inside: Array = []
	var rows: Array = []      # [floor, how wide, how deep, z, [[thing, x, its box, turned], ...]]
	var fl := 0
	var x := 0.0
	var zz := 0.0
	var deep := 0.0
	var floors: Array = u["floors"]
	var seq := 0
	for st: Variant in (u["inv"].body as Array):
		if st == null:
			continue
		for j in mini(int(st["n"]), int(u.get("show", 4))):      # (of a heap, so many are seen)
			seq += 1
			var m := KItemThumbs.model(str(st["id"]))
			if m == null:
				continue
			var bb := KItemThumbs.bounds(m)
			var turn := 0.0
			var b: AABB = floors[fl][1]
			if bb.size.x > b.size.x or (bb.size.z > b.size.z and bb.size.x <= b.size.z):
				turn = PI * 0.5
			var sx := bb.size.z if turn > 0.0 else bb.size.x
			var sz := bb.size.x if turn > 0.0 else bb.size.z
			if x + sx > b.size.x:
				x = 0.0
				zz += deep + 0.012
				deep = 0.0
			while zz + sz > b.size.z and fl < floors.size() - 1:
				fl += 1
				b = floors[fl][1]
				x = 0.0
				zz = 0.0
				deep = 0.0
			if zz + sz > b.size.z or x + sx > b.size.x or bb.size.y > b.size.y:
				m.free()
				continue
			if x == 0.0:
				rows.append([fl, 0.0, 0.0, zz, []])
			(rows[-1][4] as Array).append([m, x + sx * 0.5, bb, turn])
			rows[-1][1] = x + sx
			rows[-1][2] = maxf(float(rows[-1][2]), sz)
			x += sx + 0.018 + 0.006 * (seq * 7 % 4)
			deep = maxf(deep, sz)
	for r: Array in rows:
		var b: AABB = floors[r[0]][1]
		var used := 0.0
		for q: Array in rows:
			if q[0] == r[0]:
				used = maxf(used, float(q[3]) + float(q[2]))
		var slides := str((u["part"] as Node3D).name).begins_with("Slide")      # (a drawer is never all the way out, and the first hand's breadth of it is behind its own front)
		var hid := BEHIND if slides or (str((u["part"] as Node3D).name).begins_with("Pivot_Lid") and b.size.z > 0.30) else 0.0
		var front := b.end.z - minf(hid + maxf((b.size.z * (0.70 if slides else 1.0) - hid - used) * 0.5, 0.0), b.size.z - used)
		for q: Array in r[4]:
			var m: Node3D = q[0]
			var bs := Basis(Vector3.UP, q[3])
			var ctr := (q[2] as AABB).get_center()
			m.transform = Transform3D(bs, Vector3(b.get_center().x - float(r[1]) * 0.5 + float(q[1]), b.position.y, front - float(r[3]) - float(r[2]) * 0.5) - bs * Vector3(ctr.x, 0, ctr.z))
			for g: Node in m.find_children("*", "GeometryInstance3D", true, false):
				(g as GeometryInstance3D).layers = z.call("layers")
				g.set_meta("no_outline", true)
			(floors[r[0]][0] as Node3D).add_child(m)
			inside.append(m)
	u["inside"] = inside
