extends RefCounted
## WHAT GROWS HERE, as parts of the kit (sanctum/sn_kit.gd): limbs of real wood that fork as an orchard tree's do, and on their twigs cards of blossom or leaves cut out of a picture.
## Nothing is one card on a stick: a pear has some forty twigs, and what is on them hides them.
##
##   pear(k, n)      white in flower: the avenue. n: which one (0..3), no two alike
##   apricot(k, n)   the Court of Open and Shut: pale, on black wood, an old one
##   cherry(k, n)    `held`: the Garden of Stillness's; nothing on it moves
##   poplar(k, n), juniper(k, n), grass(k, n) (two metres square of it), petals(k, n) (what lies under a pear)

const Kit := preload("res://sanctum/sn_kit.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const LEAVES := {
	"l.pear": ["card.blossom.white", {"tint": Vector3(0.86, 0.86, 0.84), "tint2": Vector3(0.80, 0.82, 0.78), "sat": 0.85, "through": 0.42, "high": 4.6, "under": 0.66}],
	"l.apricot": ["card.blossom", {"tint": Vector3(1.0, 0.90, 0.88), "tint2": Vector3(1.0, 0.86, 0.85), "sat": 0.75, "through": 0.45, "high": 4.6}],
	"l.cherry": ["card.blossom.cherry", {"tint": Vector3(0.95, 0.88, 0.90), "tint2": Vector3(0.95, 0.88, 0.90), "sat": 0.80, "through": 0.45, "high": 4.0, "hold": 1.0}],
	"l.poplar": ["card.poplar.euphrates", {"tint": Vector3(0.92, 1.0, 0.62), "tint2": Vector3(0.80, 0.95, 0.52), "sat": 1.0, "through": 0.55, "high": 13.0, "sway": 0.16, "under": 0.55}],
	"l.juniper": ["card.juniper", {"tint": Vector3(0.62, 0.68, 0.60), "tint2": Vector3(0.50, 0.58, 0.48), "sat": 0.85, "through": 0.15, "high": 5.0, "sway": 0.03, "under": 0.40}],
	"l.orchard": ["card.orchard.broad", {"tint": Vector3(0.30, 0.42, 0.13), "tint2": Vector3(0.25, 0.36, 0.10), "sat": 1.0, "through": 0.55, "high": 4.6, "under": 0.45}],
}


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	var added: Dictionary = m.get("added")
	for key: String in LEAVES:
		if added.has(key):
			LsMats.again(m, key)
			continue
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_leaf.gdshader")
		s.set_shader_parameter("alb", _card(LEAVES[key][0]))
		for q: String in LEAVES[key][1]:
			s.set_shader_parameter(q, LEAVES[key][1][q])
		var t: Vector3 = LEAVES[key][1]["tint"]
		m.call("add", key, {"mat": s, "gi": Color(t.x * 0.5, t.y * 0.5, t.z * 0.5), "lit": 1.0})
	for q: Array in [["l.grass", {}], ["l.long", {"tip": Vector3(0.20, 0.23, 0.065), "share_dry": 0.24, "sway": 0.10, "from": 24.0, "to": 44.0}]]:
		if added.has(q[0]):
			LsMats.again(m, q[0])
			continue
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_grass.gdshader")
		for p: String in q[1]:
			s.set_shader_parameter(p, q[1][p])
		m.call("add", q[0], {"mat": s, "gi": Color(0.10, 0.14, 0.04), "lit": 1.0, "cast": false})
	LsMats.variant(m, "m.bark", "t.bark", {"tint": Vector3(0.20, 0.175, 0.15), "tile": 0.8, "nscale": 1.2})
	LsMats.variant(m, "m.bark", "t.pale", {"tint": Vector3(0.36, 0.34, 0.28), "tile": 1.1, "nscale": 0.9})
	LsMats.variant(m, "m.bark", "t.red", {"tint": Vector3(0.25, 0.155, 0.105), "tile": 0.7, "nscale": 1.3})
	LsMats.variant(m, "m.white", "t.petal", {"tint": Vector3(0.80, 0.79, 0.76), "both": true, "cast": false})


static var _cards := {}

static func _card(lib: String) -> Texture2D:
	if _cards.has(lib):
		return _cards[lib]
	var p := ProjectSettings.globalize_path("res://").path_join("../core/materials/library/%s/albedo.png" % lib).simplify_path()
	var im := Image.new()
	if im.load(p) != OK or im.get_width() < 8:
		push_error("ls_tree: no picture %s" % p)
		im = Image.create(8, 8, false, Image.FORMAT_RGBA8)
		im.fill(Color(0.5, 0.5, 0.5, 1))
	im.convert(Image.FORMAT_RGBA8)
	im.fix_alpha_edges()
	im.generate_mipmaps()
	_cards[lib] = ImageTexture.create_from_image(im)
	return _cards[lib]


# ------------------------------------------------------------------ cards
## one card: its stem's end at p, along d, w wide and h long, turned by `roll` about d and folded a little down its middle. cell: which of the picture's 3 x 3 (-1: the whole of it).
## Its light comes from where it is in the crown: `mid` is the crown's middle
static func leaf(q: Kit, key: String, p: Vector3, d: Vector3, w: float, h: float, roll: float, cell: int, mid: Vector3, cells := 3) -> void:
	var a := d.cross(Vector3.UP if absf(d.y) < 0.93 else Vector3.RIGHT).normalized()
	a = a.rotated(d, roll)
	var f := a.cross(d).normalized()
	var u0 := 0.0
	var v0 := 0.0
	var s := 1.0
	if cell >= 0:
		s = 1.0 / cells
		u0 = (cell % cells) * s
		v0 = (cell / cells) * s
	var e := 0.012 * s
	var b := q.buf(key)
	var base := b.v.size()
	for r in 2:
		for c in 3:
			var x := (c - 1) * 0.5 * w
			var pos := p + a * x + d * (h * r) + f * (0.16 * w if c == 1 else 0.0) * (0.4 + 0.6 * r)
			var n := (pos - mid).normalized() * 0.85 + Vector3(0, 0.38, 0) + f * 0.12
			b.v.append(q.xf * pos)
			b.n.append((q.xf.basis * n).normalized())
			b.t.append_array(PackedFloat32Array([a.x, a.y, a.z, 1.0]))
			b.u.append(Vector2(u0 + e + (s - 2.0 * e) * c * 0.5, v0 + s - e - (s - 2.0 * e) * r))
	for c in 2:
		b.i.append_array(PackedInt32Array([base + c, base + c + 1, base + c + 3, base + c + 1, base + c + 4, base + c + 3]))


## a limb and all that comes out of it. Every twig's end goes into `tips` [where, which way], and what lies along the younger wood into `along`
static func _grow(q: Kit, bark: String, p: Vector3, d: Vector3, L: float, r: float, depth: int, o: Dictionary, g: RandomNumberGenerator, tips: Array, along: Array) -> void:
	var pts := PackedVector3Array([p])
	var rs := [r]
	var dd := d
	var n := 3
	for i in n:
		dd = (dd + Vector3(g.randf_range(-1, 1), g.randf_range(-0.6, 1), g.randf_range(-1, 1)) * float(o.get("wild", 0.24)) + Vector3.UP * float(o.get("lift", 0.10))).normalized()
		p += dd * L / n
		pts.append(p)
		rs.append(r * (1.0 - 0.32 * (i + 1) / n))
	q.tube(bark, pts, rs, 9 if r > 0.09 else (6 if r > 0.03 else 4), depth == 0)
	if depth <= 1:
		for i in range(1, n + (1 if depth > 0 else 0)):
			along.append([pts[i], (pts[i] - pts[i - 1]).normalized(), depth])
	if depth == 0:
		tips.append([p, dd])
		return
	var kids: int = 2 + (1 if g.randf() < float(o.get("three", 0.55)) else 0)
	var side := dd.cross(Vector3.UP if absf(dd.y) < 0.9 else Vector3.RIGHT).normalized()
	var a0 := g.randf_range(0, TAU)
	for j in kids:
		var spread := g.randf_range(0.42, 0.80) * float(o.get("spread", 1.0)) * (0.5 if j == 0 else 1.0)
		var c := dd.rotated(side.rotated(dd, a0 + TAU * j / kids + g.randf_range(-0.4, 0.4)), spread)
		_grow(q, bark, p, c.normalized(), L * g.randf_range(0.62, 0.86), r * 0.68 * g.randf_range(0.72, 0.95), depth - 1, o, g, tips, along)


## an orchard tree: a short trunk, limbs that open like a hand. o: name, leaf, bark, h (of its trunk), r, limbs, open (how flat they go), L (the limbs'), depth, card [w, h], each (cards to a twig), far
static func fruit(k: Kit, seed: int, o: Dictionary) -> String:
	var nm := "tr_%s_%d" % [o["name"], seed]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, float(o.get("far", 420.0)))
	var g := RandomNumberGenerator.new()
	g.seed = 7001 + seed * 97 + (o["name"] as String).hash() % 1000
	var bark: String = o["bark"]
	var r: float = o["r"]
	var h: float = o["h"]
	var lean := Vector3(g.randf_range(-0.10, 0.10), 1, g.randf_range(-0.10, 0.10)).normalized()
	var foot := PackedVector3Array([Vector3(0, -0.25, 0), Vector3(0, 0.05, 0), Vector3(0, 0.0, 0) + lean * h * 0.35, lean * h * 0.72, lean * h])
	q.tube(bark, foot, [r * 1.75, r * 1.40, r * 1.02, r * 0.95, r * 1.08], 12)
	for j in 5:      # its roots, as far as they show
		var a := TAU * j / 5.0 + g.randf_range(-0.3, 0.3)
		q.tube(bark, PackedVector3Array([Vector3(0, 0.16, 0), Vector3(cos(a) * r * 1.5, 0.05, sin(a) * r * 1.5), Vector3(cos(a) * r * 3.0, -0.10, sin(a) * r * 3.0)]), [r * 0.6, r * 0.42, r * 0.16], 6)
	var tips: Array = []
	var along: Array = []
	var limbs: int = o.get("limbs", 5)
	var a0 := g.randf_range(0, TAU)
	for j in limbs:
		var a := a0 + TAU * j / limbs + g.randf_range(-0.25, 0.25)
		var fl := float(o.get("open", 0.75)) * g.randf_range(0.8, 1.2) * (0.25 if j == limbs - 1 and limbs > 4 else 1.0)
		_grow(q, bark, lean * h * g.randf_range(0.88, 1.0), Vector3(cos(a) * sin(fl), cos(fl), sin(a) * sin(fl)), float(o["L"]) * g.randf_range(0.85, 1.15), r * 0.62, int(o.get("depth", 2)), o, g, tips, along)
	var mid := Vector3.ZERO
	for t: Array in tips:
		mid += (t[0] as Vector3) / tips.size()
	mid.y -= 0.5
	var w: float = o["card"][0]
	var l: float = o["card"][1]
	var cells: int = o.get("cells", 9)
	var each: int = o.get("each", 4)
	for t: Array in tips:
		for j in each:
			var d: Vector3 = (t[1] as Vector3).rotated(Vector3(g.randf_range(-1, 1), g.randf_range(-1, 1), g.randf_range(-1, 1)).normalized(), g.randf_range(0.0, 0.75))
			var s := g.randf_range(0.8, 1.2)
			leaf(q, o["leaf"], (t[0] as Vector3) - d * l * 0.22, d, w * s, l * s, g.randf_range(0, TAU), g.randi() % cells if cells > 1 else -1, mid)
	for t: Array in along:
		for j in int(o.get("spurs", 2)):
			var d: Vector3 = (t[1] as Vector3).rotated((t[1] as Vector3).cross(Vector3.UP).normalized().rotated(t[1], g.randf_range(0, TAU)), g.randf_range(0.6, 1.3))
			var s := g.randf_range(0.6, 0.95)
			leaf(q, o["leaf"], (t[0] as Vector3) - d * l * 0.10, d, w * s, l * s, g.randf_range(0, TAU), g.randi() % cells if cells > 1 else -1, mid)
	return nm


static func pear(k: Kit, n: int) -> String:
	return fruit(k, n, {"name": "pear", "leaf": "l.pear", "bark": "t.bark", "h": 1.15, "r": 0.115, "limbs": 5, "open": 0.62, "L": 1.25, "depth": 2, "lift": 0.16, "wild": 0.24, "card": [0.62, 0.62], "each": 4, "spurs": 2})


static func apricot(k: Kit, n: int) -> String:
	return fruit(k, n, {"name": "apri", "leaf": "l.apricot", "bark": "t.bark", "h": 1.25, "r": 0.19, "limbs": 5, "open": 0.95, "L": 1.55, "depth": 3, "lift": 0.08, "wild": 0.42, "spread": 1.05, "card": [0.66, 0.62], "cells": 6, "each": 3, "spurs": 1})


static func cherry(k: Kit, n: int) -> String:
	return fruit(k, n, {"name": "cher", "leaf": "l.cherry", "bark": "t.bark", "h": 1.0, "r": 0.17, "limbs": 5, "open": 0.95, "L": 1.45, "depth": 3, "lift": 0.10, "wild": 0.38, "card": [0.80, 0.80], "cells": 1, "each": 2, "spurs": 1})


static func orchard(k: Kit, n: int) -> String:
	return fruit(k, n, {"name": "orch", "leaf": "l.orchard", "bark": "t.bark", "h": 1.0, "r": 0.12, "limbs": 5, "open": 0.75, "L": 1.3, "depth": 2, "lift": 0.12, "wild": 0.28, "card": [0.55, 0.60], "each": 5, "spurs": 2})


## a poplar: all of it goes up. h: 10 to 15 m
static func poplar(k: Kit, n: int, h := 13.0) -> String:
	var nm := "tr_popl_%d_%d" % [n, roundi(h)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 900.0)
	var g := RandomNumberGenerator.new()
	g.seed = 5003 + n * 31
	var pts := PackedVector3Array()
	var rs := []
	for j in 9:
		var u := j / 8.0
		pts.append(Vector3(0.16 * sin(u * 5.0 + n), h * u - (0.3 if j == 0 else 0.0), 0.16 * cos(u * 4.0 + n * 2.0) - 0.16 * cos(n * 2.0)))
		rs.append(lerpf(0.21, 0.02, pow(u, 0.8)))
	q.tube("t.pale", pts, rs, 9)
	var m := int(h * 5.2)
	for j in m:
		var u := lerpf(0.13, 0.985, float(j) / m)
		var a := j * 2.39996 + g.randf_range(-0.3, 0.3)
		var p := pts[0].lerp(pts[8], u)
		p.x = 0.16 * sin(u * 5.0 + n)
		p.z = 0.16 * cos(u * 4.0 + n * 2.0) - 0.16 * cos(n * 2.0)
		p.y = h * u
		var L := (0.62 + 1.35 * sin(PI * pow(u, 0.62))) * g.randf_range(0.8, 1.15)
		var d := Vector3(cos(a) * 0.36, 0.93, sin(a) * 0.36).normalized()
		q.tube("t.pale", PackedVector3Array([p, p + d * L * 0.55 + Vector3(cos(a), 0, sin(a)) * 0.10, p + d * L + Vector3(cos(a), 0, sin(a)) * 0.06]), [0.028, 0.018, 0.006], 4)
		for c in 5:
			var at := p + d * L * lerpf(0.25, 1.0, (c + g.randf()) / 5.0) + Vector3(cos(a), 0, sin(a)) * 0.09
			var dd := (d + Vector3(g.randf_range(-1, 1), g.randf_range(-0.3, 0.5), g.randf_range(-1, 1)) * 0.65).normalized()
			leaf(q, "l.poplar", at - dd * 0.12, dd, 0.62, 0.70, g.randf_range(0, TAU), g.randi() % 6, Vector3(0, p.y - 0.8, 0))
	return nm


## a juniper: dark, close, its skirt on the ground. h: 2 to 6 m
static func juniper(k: Kit, n: int, h := 4.0) -> String:
	var nm := "tr_juni_%d_%d" % [n, roundi(h * 10.0)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 600.0)
	var g := RandomNumberGenerator.new()
	g.seed = 9007 + n * 53
	q.tube("t.red", PackedVector3Array([Vector3(0, -0.2, 0), Vector3(0.05, h * 0.3, 0.03), Vector3(-0.03, h * 0.7, 0), Vector3(0, h * 0.95, 0)]), [0.055 * h * 0.62, 0.04 * h * 0.6, 0.02 * h * 0.6, 0.01], 9)
	var m := int(46 * h)
	for j in m:
		var u := pow((j + 0.5) / m, 1.35)
		var a := j * 2.39996 + g.randf_range(-0.4, 0.4)
		var R := h * 0.27 * pow(1.0 - u, 0.72) * (0.55 + 0.45 * smoothstep(0.0, 0.10, u)) * (0.86 + 0.22 * sin(a * 3.0 + n + u * 9.0))
		var s := lerpf(0.78, 0.42, u) * g.randf_range(0.85, 1.2) * clampf(h / 4.0, 0.7, 1.25)
		var d := Vector3(cos(a), 0.55 + 0.9 * u + g.randf_range(-0.25, 0.25), sin(a)).normalized()
		var p := Vector3(cos(a) * R, h * lerpf(0.03, 0.97, u), sin(a) * R)
		leaf(q, "l.juniper", p - d * s * 0.55, d, s * 0.92, s, g.randf_range(-0.7, 0.7) + PI * (j % 2), g.randi() % 9, Vector3(0, p.y - h * 0.10, 0))
	return nm


# ------------------------------------------------------------------ on the ground
## two metres square of grass; h: how high it stands, n: which (0..3), many: tufts
static func grass(k: Kit, n: int, h := 0.10, many := 34, key := "l.grass", far := 36.0) -> String:
	var nm := "tr_%s_%d_%d_%d" % [key.replace(".", ""), n, roundi(h * 100.0), many]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, far)
	k.shadeless(nm)
	var g := RandomNumberGenerator.new()
	g.seed = 311 + n * 17
	var b := q.buf(key)
	for j in many:
		var c := Vector3(g.randf_range(-1.05, 1.05), -0.015, g.randf_range(-1.05, 1.05))
		var tall := h * g.randf_range(0.7, 1.35)
		for i in 7:
			var a := g.randf_range(0, TAU)
			var out := Vector3(cos(a), 0, sin(a))
			var p := c + out * g.randf_range(0.0, 0.10)
			var l := tall * g.randf_range(0.7, 1.15)
			var w := (0.0042 + 0.010 * h) * g.randf_range(0.8, 1.3)
			var side := Vector3(-out.z, 0, out.x) * w
			var bow := out * l * g.randf_range(0.10, 0.55)
			var base := b.v.size()
			var id := g.randf()
			var nn := (out + Vector3(0, 0.5, 0)).normalized()
			for r: Array in [[p - side, 0.0], [p + side, 0.0], [p + bow * 0.35 + Vector3(0, l * 0.62, 0) - side * 0.75, 0.6], [p + bow * 0.35 + Vector3(0, l * 0.62, 0) + side * 0.75, 0.6], [p + bow + Vector3(0, l, 0), 1.0]]:
				b.v.append(r[0])
				b.n.append(nn)
				b.t.append_array(PackedFloat32Array([side.x / w, 0.0, side.z / w, 1.0]))
				b.u.append(Vector2(id, r[1]))
			b.i.append_array(PackedInt32Array([base, base + 1, base + 2, base + 1, base + 3, base + 2, base + 2, base + 3, base + 4]))
	return nm


## what has come down from a pear: r metres round it
static func petals(k: Kit, n: int, r := 2.6, many := 150) -> String:
	var nm := "tr_petal_%d_%d" % [n, many]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 30.0)
	k.shadeless(nm)
	var g := RandomNumberGenerator.new()
	g.seed = 77 + n * 13
	for j in many:
		var a := g.randf_range(0, TAU)
		var d := r * sqrt(g.randf()) * (0.6 + 0.4 * g.randf())
		var c := Vector3(cos(a) * d, 0.012 + 0.03 * g.randf(), sin(a) * d)
		var u := Vector3(cos(a * 7.0), g.randf_range(-0.3, 0.3), sin(a * 7.0)).normalized() * 0.011
		var v := Vector3(-u.z, g.randf_range(-0.004, 0.004), u.x) * 0.8
		var nn := u.cross(v).normalized()
		q.quad("t.petal", c - u, c - v, c + u, c + v, nn if nn.y > 0.0 else -nn)
	return nm
