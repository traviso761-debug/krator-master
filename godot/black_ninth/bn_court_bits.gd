extends RefCounted
## WHAT STANDS IN THE TWO COURTS MORE THAN ONCE (bn_z_court.gd): red lanterns on their lines, the band of small niches with a light in every other one, snow
## where the wind has left it, curtains of black felt with the wheel on them, the larches, the kilns juniper is burnt in, carts, troughs, bridles.
## Parts, unless it says otherwise: put them. Those that lie along something are drawn straight in.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Herbs := preload("res://black_ninth/bn_herbs.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")

const SIDE := Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0))      # an outline drawn in (z, y), thick along x


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func circle(r: float, n: int, c := Vector2.ZERO, first := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in n:
		var a := first + TAU * j / n
		out.append(c + V(cos(a), sin(a)) * r)
	return out


## a wall seen from its end: an outline of (z, y), from x0 to x1
static func cheek(k: Kit, key: String, x0: float, x1: float, poly: PackedVector2Array, o := {}) -> void:
	k.push(Transform3D(SIDE, Vector3.ZERO))
	O.slab(k, key, poly, -x1, -x0, o)
	k.pop()


## where people go in the two courts (from x, z to x, z; how wide), and where the wind has left the snow (middle x, z; half sizes): the paving's shader draws both
const WAYS_LOW := [[0.0, 45.0, 0.0, 26.6, 2.4], [0.0, 26.6, 2.6, 24.2, 1.8], [2.6, 24.2, 0.0, 21.4, 1.8], [0.0, 21.4, 0.0, 13.0, 2.4], [0.0, 16.0, -17.0, 3.6, 1.7], [-17.0, 3.6, -17.0, 0.0, 1.9], [0.0, 16.0, 17.0, 3.6, 1.8],
	[17.0, 3.6, 17.0, 0.0, 2.0], [0.0, 17.0, -40.0, 17.0, 1.3], [0.0, 17.0, 40.0, 17.0, 1.7], [17.0, 3.6, 40.0, 17.0, 1.2], [-38.4, 3.0, -38.4, 31.0, 1.5], [17.0, 3.6, 25.0, 8.6, 1.9], [38.3, 4.0, 38.3, 30.0, 1.7]]
const SNOW_LOW := [[-26.0, 0.4, 5.0, 0.5], [26.8, 0.3, 6.0, 0.3], [36.5, 0.8, 3.2, 1.0], [-34.6, 0.8, 5.0, 1.2], [-9.6, 0.4, 3.6, 0.5], [9.6, 0.4, 3.6, 0.5], [-24.0, 33.6, 12.0, 0.4], [24.0, 33.6, 11.0, 0.3], [-34.0, 31.6, 2.6, 1.6],
	[33.8, 32.4, 3.0, 0.9], [-24.0, 10.0, 3.4, 1.2], [-29.4, 24.6, 3.0, 1.3], [21.0, 26.0, 3.6, 1.0], [30.0, 22.0, 2.4, 0.8]]
const WAYS_UP := [[0.0, 0.0, 0.0, -10.4, 2.6], [0.0, -10.4, 5.8, -14.6, 1.8], [5.8, -14.6, 6.1, -20.4, 1.8], [6.1, -20.4, 2.2, -25.4, 1.8], [2.2, -25.4, 0.0, -36.0, 2.6], [0.0, -5.0, -28.0, -13.0, 1.5], [0.0, -5.0, 28.0, -6.2, 1.5],
	[-6.2, -17.0, -28.0, -13.0, 1.0], [0.0, -30.0, -28.0, -31.0, 1.2], [-26.4, -4.0, -26.4, -34.0, 1.1], [26.4, -3.0, 26.4, -33.0, 1.0], [-5.4, -20.6, -4.6, -14.2, 1.2],
	[-17.0, -13.1, -17.0, -12.9, 1.7]]      # (the last: nobody walks there; it is warm)
const SNOW_UP := [[-24.0, -0.9, 3.4, 0.6], [21.0, -0.9, 5.4, 0.6], [-17.6, -36.0, 7.0, 0.5], [18.0, -36.0, 8.0, 0.6], [-25.4, -35.0, 2.0, 1.2], [25.2, -34.8, 2.0, 1.4], [-20.0, -6.0, 3.0, 1.2], [18.0, -13.0, 3.0, 1.0], [20.0, -24.0, 3.4, 1.0],
	[-12.0, -28.4, 3.0, 0.9]]
const WHEEL := Vector2(0.0, -18.0)      # the wheel in the upper court's ground, and its radius
const WHEEL_R := 4.5
const LARCH := [Vector2(-17.0, -22.5), Vector2(15.6, -27.0)]
const SWEPT := Vector4(-17.0, -22.5, 5.6, 0.85)      # what he has pushed together: how far from the tree
const SWEPT_TO := Vector4(0.55, 0.84, 1.15, 0.98)


## the stuffs only the courts have
static func materials(m: RefCounted) -> void:
	m.call("add", "ct.bark", {"lib": "bark.larch", "tile": 0.8, "tint": "8f7f74", "sat": 0.7, "nscale": 1.3, "macro_k": 0.3})
	BnMats.variant(m, "n.white", "ct.pale", {"tint": "b4a994", "gain": 0.9})      # (the wheel in the upper court's ground: it has been walked round, not on)
	BnMats.variant(m, "n.lime", "ct.lime", {"tint": "8e8172", "sat": 0.45, "gain": 0.82, "calm": 0.2, "nscale": 0.8, "macro_k": 0.55})      # (whitewash, over black, by men who are not masons, and eight mules' breath on it)
	m.call("add", "ct.straw", {"lib": "straw.bedding", "tile": 1.1, "tint": "9c8a68", "gain": 0.46, "nscale": 1.2, "spec": 0.12, "macro_k": 0.5})
	BnMats.variant(m, "n.straw", "hl.muck", {"tint": Vector3(0.20, 0.145, 0.105), "tile": 1.3, "nscale": 1.3})      # (the same in bn_hill.gd: n.dung is cakes of it, stacked to dry, and a heap of that was a roof of scales)
	m.call("add", "ct.needles", {"lib": "ground.needles", "tile": 0.55, "tint": "ffbe50", "gain": 2.7, "sat": 0.5, "nscale": 1.4, "spec": 0.10, "rough_add": 0.2})
	m.call("add", "ct.nich", BnMats.paper(m, W(1.0, 0.24, 0.060), 0.36, W(0.085, 0.022, 0.010), {"flick": 1.6}))
	m.call("add", "ct.out", BnMats.paper(m, W(0.35, 0.42, 0.62), 0.03, W(0.105, 0.088, 0.070), {"ribs": 0.075}))      # (the ninth lamp's, that is not lit)
	m.call("add", "ct.pane", BnMats.paper(m, W(1.0, 0.40, 0.14), 0.46, W(0.42, 0.26, 0.14), {"flick": 0.5}))      # (somebody is in)
	m.call("add", "ct.mail", {"both": true, "lib": "armor.mail.hamata", "tile": 0.16, "metal": 0.8, "tint": "a09c9c", "gain": 1.15, "nscale": 1.4, "rough_add": -0.05, "macro_k": 0.2})
	m.call("add", "ct.under", {"mat": _under(), "gi": Color(0.02, 0.02, 0.02), "cast": false})
	BnMats.variant(m, "n.blk", "ct.pool", {"rough_mul": 0.0, "rough_add": 0.04, "nscale": 0.0, "tint": W(0.010, 0.013, 0.017), "spec": 0.6})
	for q: Array in [["lf.larch", 0.90, 1.3, 0.80], ["lf.larch.d", 0.28, 0.7, 0.30]]:      # (what stands up on a bough, and what hangs under it and next to the stem: with one stuff for both the tree was one flat gold with no boughs in it, and glowed)
		m.call("add", q[0], Herbs.leaf(m, ["lf.larch", "spruce", 2.0, 3, 0.94, "ffffff", q[2], 1.0], {"dye": W(7.4, 5.3, 0.32) * float(q[1]), "cut": 0.30, "pull": 0.94}))      # (its own pull: the garden's plants keep most of their own green, bn_herbs.gd, and with as little as they get this one was brown. The only warm thing out here that is not red)
		((m.get("added") as Dictionary)[q[0]] as Dictionary)["gi"] = Color(0.30, 0.17, 0.03) * float(q[3])
	_yard(m, "yd.low", WAYS_LOW, SNOW_LOW, "straw.bedding", {"pool": [[-22.4, 25.3, 3.2, 1.35], [-30.7, 19.2, 3.0, 1.0], [-15.1, 17.9, 1.8, 0.85]], "walls": Vector4(40.0, 0.0, 34.0, 1.0), "tops": Vector4(9.0, 9.6, 9.6, 0.030), "tower": Vector4(-74.0, 12.0, 78.0, 0.0),
		"heap": [[36.4, 17.0, 3.0, 0.62], [37.6, 11.0, 2.0, 0.50], [22.0, 5.0, 1.8, 0.36], [36.8, 24.5, 1.8, 0.45]], "bits_c": W(0.27, 0.205, 0.105), "bits_tile": 1.2})
	# what is lit in the west front, for the water before it: the eight paper windows, the red ones over the roof that are not dark, four lanterns and the door (bn_court_low.gd _owed)
	var pane := PackedVector4Array()
	var glow := PackedVector3Array()
	for j: int in [-4, -3, -2, -1, 1, 2, 3, 4]:
		pane.append(Vector4(17.72 - 3.3333 * j, 0.45, 1.10, 2.10))
		glow.append(W(0.62, 0.40, 0.19))
		if h1(j + 9, 11) > 0.62:
			pane.append(Vector4(17.0 - 3.3333 * j + 1.6667 * signf(j), 0.31, 4.95, 6.10))
			glow.append(W(0.75, 0.045, 0.03))
	for q: Array in [[7.0, 0.27, 2.0, 2.66], [27.0, 0.27, 2.0, 2.66], [15.25, 0.18, 2.2, 2.74], [18.75, 0.18, 2.2, 2.74], [17.0, 0.86, 0.0, 2.55]]:
		if pane.size() < 16:
			pane.append(Vector4(q[0], q[1], q[2], q[3]))
			glow.append(W(0.95, 0.06, 0.035) if float(q[1]) < 0.5 else W(0.085, 0.010, 0.008))
	var low: ShaderMaterial = m.call("mat", "yd.low")
	low.set_shader_parameter("panes", pane.size())
	while pane.size() < 16:
		pane.append(Vector4.ZERO)
		glow.append(Vector3.ZERO)
	low.set_shader_parameter("pane", pane)
	low.set_shader_parameter("pane_c", glow)
	_yard(m, "yd.mul", [[46.6, 1.9, 46.6, 31.0, 1.5], [41.0, 17.0, 48.4, 17.0, 1.4], [46.6, 14.8, 51.3, 14.8, 0.9]], [], "straw.bedding", {"lane": Vector4.ZERO, "flag": 0.66, "powder": 0.0, "pools": 0.10, "wet": 0.22, "bits_c": W(0.21, 0.160, 0.085), "bits_tile": 1.2,
		"heap": [[43.0, 6.4, 3.4, 0.62], [43.0, 12.6, 3.4, 0.62], [43.0, 21.4, 3.4, 0.62], [43.0, 27.6, 3.4, 0.62], [50.6, 17.0, 2.0, 0.70], [47.4, 29.6, 2.6, 0.55]]})
	_yard(m, "yd.up", WAYS_UP, SNOW_UP, "ground.needles", {"heap": [[LARCH[0].x, LARCH[0].y, 3.4, 0.45], [LARCH[1].x, LARCH[1].y, 4.2, 0.62], [LARCH[1].x + 3.0, LARCH[1].y + 3.6, 3.0, 0.42]], "bits_c": W(0.62, 0.33, 0.055), "bits_tile": 1.1,
		"dressed": 1.0, "lane": Vector4.ZERO, "slab": V(1.7, 1.1), "arc": SWEPT, "arc_to": SWEPT_TO, "ring": Vector4(WHEEL.x, WHEEL.y, WHEEL_R + 0.55, 1.0), "powder": 0.28, "pools": 0.34,
		"walls": Vector4(28.0, -45.6, 0.0, 1.0), "tops": Vector4(17.0, 1.6, 9.6, 0.030), "tower": Vector4(-74.0, 12.0, 71.0, 0.0)})


## the dark under a beast's belly: it darkens what it lies on, and nothing else (a plane under the beast, long in z)
static func _under() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, shadows_disabled, fog_disabled;
void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float feet = exp(-(q.x * q.x * 14.0 + pow(abs(q.y) - 0.42, 2.0) * 22.0));
	float a = (0.52 * exp(-(q.x * q.x * 5.0 + q.y * q.y * 2.4)) + 0.26 * feet) * smoothstep(1.0, 0.65, length(q));
	ALBEDO = vec3(1.0 - a);
}
"""
	var s := ShaderMaterial.new()
	s.shader = sh
	s.render_priority = -18
	return s


static func _yard(m: RefCounted, name: String, ways: Array, snow: Array, bits: String, o: Dictionary) -> void:
	var s := ShaderMaterial.new()
	s.shader = load("res://black_ninth/shaders/bn_yard.gdshader")
	for q: Array in [["alb", "stone.basalt.polished", "albedo"], ["nrm", "stone.chiselled", "normal"], ["snow", "ground.snow.drift", "albedo"], ["snow_n", "ground.snow.drift", "normal"], ["tread", "ground.snow011", "albedo"], ["bits", bits, "albedo"]]:
		s.set_shader_parameter(q[0], m.call("tex", q[1], q[2]))
	var a := PackedVector4Array()
	var w := PackedFloat32Array()
	for q: Array in ways:
		a.append(Vector4(q[0], q[1], q[2], q[3]))
		w.append(q[4])
	while a.size() < 16:
		a.append(Vector4.ZERO)
		w.append(1.0)
	var d := PackedVector4Array()
	for q: Array in snow:
		d.append(Vector4(q[0], q[1], q[2], q[3]))
	while d.size() < 16:
		d.append(Vector4.ZERO)
	var hp := PackedVector4Array()
	for q: Array in o.get("heap", []):
		hp.append(Vector4(q[0], q[1], q[2], q[3]))
	var n := hp.size()
	while hp.size() < 6:
		hp.append(Vector4.ZERO)
	var pl := PackedVector4Array()
	for q: Array in o.get("pool", []):
		pl.append(Vector4(q[0], q[1], q[2], q[3]))
	var np := pl.size()
	while pl.size() < 6:
		pl.append(Vector4.ZERO)
	var mean: Color = m.call("avg", bits)
	var all := {"way": a, "wide": w, "ways": ways.size(), "drift": d, "drifts": snow.size(), "heaps": n, "bits_mean": (mean.r + mean.g + mean.b) / 3.0, "tint": W(1.05, 1.02, 1.00), "pale": W(3.4, 3.2, 3.0)}
	all.merge(o, true)
	all["heap"] = hp
	all["pool"] = pl
	all["pooled"] = np
	for q: String in all:
		s.set_shader_parameter(q, all[q])
	m.call("add", name, {"mat": s, "gi": Color(0.09, 0.09, 0.10)})


# ------------------------------------------------------------------ light
## a red lantern of the kind there are eighty of: twelve sides, no more than one sees from the ground (hangs from its origin)
static func lant(k: Kit, drop := 0.30, key := "p.lant.out") -> String:
	var nm := "ct_lant_%d_%s" % [roundi(drop * 100.0), key.replace(".", "_")]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		k.shadeless(nm)
		var r := 0.25
		var y1 := -drop
		var y0 := y1 - 0.58
		var prof := PackedVector2Array()
		for j in 7:
			var t := j / 6.0
			prof.append(V(r * (0.60 + 0.40 * pow(maxf(sin(PI * t), 0.0), 0.6)), lerpf(y0, y1, t)))
		p.lathe(key, prof, 12)
		p.lathe("n.lac2", PackedVector2Array([V(0.0, y0 - 0.045), V(r * 0.52, y0 - 0.045), V(r * 0.68, y0 - 0.02), V(r * 0.68, y0 + 0.025)]), 10)
		p.lathe("n.lac2", PackedVector2Array([V(r * 0.68, y1 - 0.025), V(r * 0.68, y1 + 0.02), V(r * 0.52, y1 + 0.045), V(0.0, y1 + 0.045)]), 10)
		p.lathe("c.crimson", PackedVector2Array([V(0.0, y0 - 0.32), V(0.024, y0 - 0.31), V(0.015, y0 - 0.12), V(0.0, y0 - 0.05)]), 5)
		p.tube("n.ropek", PackedVector3Array([W(0, 0, 0), W(0, y1 + 0.03, 0)]), 0.007, 4)
	return nm


## a line with lanterns on it, hung out like washing: from a to b, sagging; one every `gap` metres. Returns where they hang
static func line(k: Kit, a: Vector3, b: Vector3, sag: float, gap := 3.0, o := {}) -> Array:
	var L := a.distance_to(b)
	var pts := PackedVector3Array()
	for j in 15:
		var t := j / 14.0
		pts.append(a.lerp(b, t) - W(0, 4.0 * sag * t * (1.0 - t), 0))
	k.tube("n.ropek", pts, 0.011, 4)
	var n := maxi(1, int(L / gap))
	var out: Array = []
	for j in n:
		if j in o.get("skip", []):
			continue
		var t := (j + 0.5) / n
		var p := a.lerp(b, t) - W(0, 4.0 * sag * t * (1.0 - t), 0)
		k.put(lant(k, 0.22 + 0.10 * float(j % 2), o.get("key", "p.lant.out") if not j in o.get("out", []) else "ct.out"), k.at(p, h1(j, 5) * TAU))
		out.append(p)
	return out


## a cup of butter, for where nobody comes nearer than four metres
static func cup(k: Kit) -> String:
	if not k.has_part("ct_cup"):
		var p := k.part("ct_cup", 40.0)
		k.shadeless("ct_cup")
		p.lathe("n.gilt2", PackedVector2Array([V(0.036, 0.0), V(0.014, 0.022), V(0.016, 0.040), V(0.044, 0.060), V(0.050, 0.092)]), 8)
		p.lathe("n.wax", PackedVector2Array([V(0.049, 0.088), V(0.0, 0.092)]), 8)
	return "ct_cup"


## one stone of the band of niches, 0.56 wide and 0.92 high, thirty centimetres proud of its wall; there is a light in it or there is none
static func niche(k: Kit, lit := true) -> String:
	var nm := "ct_nb%d" % int(lit)
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.wall("n.cut", V(-0.28, 0.30), V(0.28, 0.30), 0.26, 0.0, 0.92, [{"s": 0.28, "w": 0.33, "h": 0.60, "y": 0.15, "head": "step", "n": 3, "rise": 0.20, "fill": "ct.nich" if lit else "n.ox", "fill_d": 0.24}],
			{"at": V(0, 10), "revkey": "n.lac", "solid": false})
	return nm


## the whole band along a wall's face (x from x0 to x1 at z 0, looking to +z), its foot at y; every so many have their lamp
static func niches(k: Kit, x0: float, x1: float, y: float, seed := 0, share := 0.55) -> void:
	var n := maxi(1, int((x1 - x0) / 0.56))
	var w := (x1 - x0) / n
	for j in n:
		var lit := h1(j, seed) < share
		var x := x0 + w * (j + 0.5)
		k.put(niche(k, lit), Transform3D(Basis.IDENTITY.scaled(W(w / 0.56, 1, 1)), W(x, y, 0)))
		if lit:
			k.put(cup(k), k.at(W(x, y + 0.15, 0.19)))
			k.put(O.flame(k, 0.024, 0.085), k.at(W(x, y + 0.235, 0.19)))
	k.bx("n.bas.b", x0, y - 0.10, 0.0, x1, y, 0.37, 0.012, "new")      # (their undersides are what one sees of them from the yard)
	k.bx("n.bas.b", x0, y + 0.916, 0.0, x1, y + 1.02, 0.39, 0.012, "new")      # (a hair under the foot of the eave: with it in one plane the two flickered)
	k.bx("n.giltb", x0, y + 0.95, 0.38, x1, y + 0.985, 0.397, 0.0, "nbew")


# ------------------------------------------------------------------ snow
static func _swell(s: float, seed: int) -> float:
	return 0.5 + 0.24 * sin(s * 1.7 + seed * 2.1) + 0.16 * sin(s * 4.3 + seed * 5.3) + 0.10 * sin(s * 9.1 + seed)


## snow against the foot of a wall, from a to b (x, z), lying out toward `to`: d deep, h high where it is highest
static func bank(k: Kit, a: Vector2, b: Vector2, to: Vector2, y: float, d: float, h: float, seed := 1) -> void:
	var L := a.distance_to(b)
	var n := maxi(4, int(L / 0.40))
	var u := (b - a) / L
	var rows: Array = []
	for r in 6:
		var t := r / 5.0
		var row := PackedVector3Array()
		for c in n + 1:
			var s := L * c / n
			var e := pow(maxf(sin(PI * float(c) / n), 0.0), 0.45)
			var out := d * (0.55 + 0.75 * _swell(s, seed)) * (0.25 + 0.75 * e)
			var up := h * (0.35 + 0.95 * _swell(s * 0.8 + 3.0, seed + 4)) * e
			var p := a + u * s + to * (out * t - 0.04)
			row.append(W(p.x, y - 0.035 * t * t + up * pow(1.0 - t, 1.7) + 0.012 * sin(s * 6.0 + r * 2.0) * (1.0 - t), p.y))
		rows.append(row)
	k.sheet("n.snow", rows, false, 1.0 if u.y * to.x - u.x * to.y > 0.0 else -1.0)


## a heap: snow, hay, ash
static func heap(k: Kit, key: String, c: Vector3, rx: float, rz: float, h: float, seed := 1) -> void:
	var rows: Array = []
	for r in 6:
		var t := maxf(r / 5.0, 0.012)
		var row := PackedVector3Array()
		for q in 17:
			var a := TAU * (q % 16) / 16.0
			var g := 0.86 + 0.20 * sin(a * 2.0 + seed) + 0.10 * sin(a * 5.0 + seed * 3.0)
			row.append(c + W(cos(a) * rx * g * t, h * (cos(t * PI) * 0.5 + 0.5) * (1.0 + 0.12 * sin(a * 3.0 + seed) * t) - 0.03 * t, sin(a) * rz * g * t))
		rows.append(row)
	k.sheet(key, rows, true, 1.0)
	P.from_above(k, key, 6 * 17)


# ------------------------------------------------------------------ cloth
## a curtain of black felt, the wheel sewn on it in bone (hangs from its head; looks to +z)
static func felt(k: Kit, w: float, h: float) -> String:
	var nm := "ct_felt_%d_%d" % [roundi(w * 100.0), roundi(h * 100.0)]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var n := maxi(10, int(w / 0.10))
		var rows: Array = []
		for r in 7:
			var t := r / 6.0
			var row := PackedVector3Array()
			for c in n + 1:
				var u := float(c) / n
				row.append(W(w * (u - 0.5) * (1.0 - 0.02 * sin(t * PI)), -h * t, 0.05 + (0.018 + 0.030 * t) * sin(u * w * 13.0 + 0.7 * sin(t * 3.0)) + 0.05 * sin(t * PI)))
			rows.append(row)
		p.sheet("c.black", rows, false, 1.0, true)
		p.bx("n.lac", -w * 0.5 - 0.05, -0.03, -0.01, w * 0.5 + 0.05, 0.05, 0.10, 0.006, "n")
		p.push(p.at(W(0, -h * 0.50, 0.150)))
		O.wheel(p, minf(w, h) * 0.27, {"rim": "n.bone", "spoke": "n.bone", "iron": "n.iron", "grip": "n.iron", "thick": 0.05, "beads": 0, "seg": 30})
		p.pop()
		for s: float in [-1.0, 1.0]:      # (its hem: a strip of the dyers' red, weighted)
			p.bx("c.crimson", s * w * 0.5 - (0.05 if s > 0.0 else 0.0), -h, 0.03, s * w * 0.5 + (0.0 if s > 0.0 else 0.05), 0.0, 0.10, 0.0, "tb")
		p.bx("c.crimson", -w * 0.5, -h - 0.01, 0.015, w * 0.5, -h + 0.07, 0.125, 0.0, "")
	return nm


## strips of black yak hair, w across and h long, hung close: one goes through them face first (part; hangs from its head, about z 0)
static func strips(k: Kit, w: float, h: float, seed := 0, key := "c.fur", ninth := "") -> String:      # (ninth: another stuff for the ninth of every nine)
	var nm := "ct_strips_%d_%d_%d" % [roundi(w * 100.0), roundi(h * 100.0), seed]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var n := int(w / 0.085)
		for j in n:
			var x := -w * 0.5 + w * (j + 0.5) / n
			var L := h * (0.80 + 0.24 * h1(j, seed))
			var z := 0.05 * (h1(j, seed + 1) - 0.5)
			var tw := (h1(j, seed + 2) - 0.5) * 1.1
			var rows: Array = []
			for r in 6:
				var t := r / 5.0
				var a := tw * t
				var c := W(x + 0.03 * sin(t * 4.0 + j), -L * t, z + 0.025 * sin(t * 5.0 + j * 1.7))
				var d := W(cos(a), 0, sin(a)) * (0.047 - 0.018 * t)
				rows.append(PackedVector3Array([c - d, c + d]))
			p.sheet(ninth if ninth != "" and j % 9 == 4 else key, rows, false, 1.0, true)
	return nm


# ------------------------------------------------------------------ what a front is made of
const STORE := 17.0       # the middles of the doors in the courts' walls (bn_plan.gd LINKS; the undercroft, the quarters and the dojo build to the same)
const FORGE := -17.0
const CHANT := -13.0
const COMB := -31.0
const DOJO := -6.2


static func west(up := false) -> Transform3D:      # a front's own axes: x along it, from its left as one sees it, y up, z out into the court
	return Transform3D(Basis(Vector3.UP, PI * 0.5), W(-28, 7, 0) if up else W(-40, 0, 17))


static func east(up := false) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -PI * 0.5), W(28, 7, 0) if up else W(40, 0, 17))


static func south() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI), W(0, 0, 34))


## A FRONT from x0 to x1, up to y1, its face at z 0: black plaster on a foot of battered basalt. ops as Kit.wall's, but `x` for the middle instead of `s`.
## o: t (thick), back (the stuff of its other face), foot (how high the basalt is)
static func front(k: Kit, x0: float, x1: float, y1: float, ops: Array, o := {}) -> void:
	var rows: Array = []
	var cuts: Array = []
	for op: Dictionary in ops:
		var q := op.duplicate()
		q["s"] = float(op["x"]) - x0
		rows.append(q)
		if float(op.get("y", 0.0)) < 0.5:
			var hw := float(op["w"]) * 0.5 + float(op.get("jamb", 0.47))
			cuts.append(V(float(op["x"]) - hw, float(op["x"]) + hw))
	var wo := {"at": V((x0 + x1) * 0.5, 50.0), "revkey": o.get("rev", "n.bas.b")}
	if o.has("back"):
		wo["back"] = true
		wo["backkey"] = o["back"]
	k.wall(o.get("key", "n.wall"), V(x0, 0), V(x1, 0), o.get("t", 0.5), 0.0, y1, rows, wo)
	var f: float = o.get("foot", 1.05)
	if f <= 0.0:
		return
	cuts.sort()
	var at := x0
	cuts.append(V(x1, x1))
	for c: Vector2 in cuts:
		if c.x - at > 0.05:
			k.taper("n.stone", rect(at, -0.02, c.x, 0.26), 0.0, rect(at, -0.02, c.x, 0.12), f, {"top": false})
			k.bx("n.bas.b", at, f, 0.0, c.x, f + 0.10, 0.17, 0.015, "nb")
		at = maxf(at, c.y)


## the body of a battered pilaster on a wall's face: hw wide each way and d deep at its foot, hw1 and d1 at the height h
static func pier_body(k: Kit, x: float, hw: float, d: float, hw1: float, d1: float, h: float) -> void:
	k.sol_hull(PackedVector3Array([W(x - hw, 0, 0), W(x + hw, 0, 0), W(x - hw, 0, d), W(x + hw, 0, d), W(x - hw1, h, 0), W(x + hw1, h, 0), W(x - hw1, h, d1), W(x + hw1, h, d1)]))


## a post of a gallery: a leg on a stone, a drawn bow over it to carry the beam (part; h to the beam's underside)
static func post(k: Kit, h: float, span := 1.7) -> String:
	var nm := "ct_post_%d_%d" % [roundi(h * 100.0), roundi(span * 100.0)]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.bx("n.bas", -0.23, 0.0, -0.23, 0.23, 0.16, 0.23, 0.02, "b")
		p.taper("n.lac", Kit.cruci(0.135, 0.135, 1, 0.026), 0.16, Kit.cruci(0.112, 0.112, 1, 0.022), h - 0.50)
		p.bx("n.giltb", -0.15, 0.40, -0.15, 0.15, 0.425, 0.15, 0.0, "")
		p.taper("n.lac", Kit.cruci(0.115, 0.115, 1, 0.02), h - 0.54, Kit.cruci(0.18, 0.18, 1, 0.03), h - 0.42, {"top": true})
		p.bx("n.giltb", -0.19, h - 0.42, -0.19, 0.19, h - 0.395, 0.19, 0.0, "")
		O.bow(p, h - 0.395, span * 0.52, 0.165, 0.10, "n.lac", "l.crimson")
		O.bow(p, h - 0.225, span, 0.225, 0.115, "n.lac", "l.crimson")
		p.sol_box(-0.16, 0.0, -0.16, 0.16, h, 0.16)
	return nm


## A LEAN-TO against a front, from x0 to x1: its boards leave the wall at yw and come down to ye at d; slates on it, and what has snowed
static func lean_to(k: Kit, x0: float, x1: float, yw: float, ye: float, d: float, o := {}) -> void:
	var L := sqrt(d * d + (yw - ye) * (yw - ye))
	k.push(Transform3D(Basis(Vector3.RIGHT, atan2(yw - ye, d)), W(0, yw, 0)))
	k.bx("n.plank", x0, -0.05, -0.04, x1, 0.0, L, 0.0, "tn")
	var n := maxi(2, int((x1 - x0) / 0.84))
	for j in n + 1:
		var x := lerpf(x0 + 0.07, x1 - 0.07, float(j) / n)
		k.bx("n.lac", x - 0.055, -0.20, 0.0, x + 0.055, -0.05, L + 0.10, 0.008, "nt")
		k.bx("n.giltb", x - 0.036, -0.185, L + 0.10, x + 0.036, -0.065, L + 0.108, 0.0, "n")
	k.bx("n.slate", x0 - 0.10, 0.0, -0.05, x1 + 0.10, 0.055, L + 0.16, 0.012, "n")
	if o.get("snow", true):
		var seed: int = o.get("seed", 3)
		var m := maxi(6, int((x1 - x0) / 0.45))
		var rows: Array = []
		for r in 7:
			var t := r / 6.0
			var row := PackedVector3Array()
			for c in m + 1:
				var u := float(c) / m
				var x := lerpf(x0 - 0.06, x1 + 0.06, u)
				var thick := 0.12 * (0.55 + 0.9 * _swell(x * 0.7, seed)) * pow(maxf(sin(PI * clampf(t * 1.02, 0.0, 1.0)), 0.0), 0.35) * pow(maxf(sin(PI * u), 0.0), 0.12)
				var z := lerpf(0.02, L * (0.80 + 0.22 * _swell(x * 0.55, seed + 2)) + 0.05, t)
				var bare := smoothstep(0.50, 0.78, 0.62 * _swell(x * 0.95 + t * 1.6, seed + 7) + 0.48 * _swell(t * 2.6 - x * 0.41, seed + 11))      # (where the wind gets at it the slates come through: whole, it was a sheet of paper on the roof)
				row.append(W(x, 0.045 + thick - 0.15 * bare, z))
			rows.append(row)
		k.sheet("n.snow", rows, false, -1.0)
	k.pop()
	if o.has("cloth"):
		O.valance(k, o["cloth"], x0, x1, ye - 0.17, 0.30, d + 0.03)


## A CARVED FIGURE WITH FEWER POINTS (part): the sculptor's lion has eighty-two thousand triangles, which is right where one can put a hand on it. Out here, two
## heads higher than one's own, a seventh of them shows the same
static func thin(k: Kit, name: String, keys: Dictionary, to: int) -> String:
	var nm := "ct_%s" % name
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var sh := S.shells(name)
	var all := 0
	for s: String in keys:
		all += (sh[s][3] as PackedInt32Array).size() / 3
	for s: String in keys:
		var q: Array = sh[s]
		var v: PackedVector3Array = q[0]
		var n: PackedVector3Array = q[1]
		var u: PackedVector2Array = q[2]
		var i: PackedInt32Array = q[3]
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_TEX_UV] = u
		arr[Mesh.ARRAY_INDEX] = i
		var st := SurfaceTool.new()
		st.create_from_arrays(arr)
		var few := st.generate_lod(0.2, maxi(300, int(i.size() * float(to) / all)))
		if few.is_empty():
			few = i
		var b: Variant = p.buf(keys[s])
		var to_new := PackedInt32Array()
		to_new.resize(v.size())
		to_new.fill(-1)
		for c: int in few:
			if to_new[c] < 0:
				to_new[c] = b.v.size()
				b.v.append(v[c])
				b.n.append(n[c])
				b.u.append(u[c])
				b.t.append_array(PackedFloat32Array([0.5, 0.5, 0.5, 0.5]))
			b.i.append(to_new[c])
	return nm


static func lion(k: Kit) -> String:
	return k.stands(thin(k, "lion", {"body": "s.basalt", "mane": "s.giltd"}, 8000))


## lighter takes of small things that stand here by the hundred: their makers (bn_relics.gd, bn_orn.gd) ask first whether there is a part of that name
static func light(k: Kit) -> void:
	if not k.has_part("tally"):
		var p := k.part("tally", 22.0)
		p.bx("n.tar", -0.013, -0.17, 0.0, 0.011, -0.004, 0.010, 0.0, "n")
		p.quad("n.pale", W(0.0114, -0.168, 0.0), W(0.0114, -0.006, 0.0), W(0.0114, -0.006, 0.0096), W(0.0114, -0.168, 0.0096), Vector3.RIGHT)
		for y: float in [-0.150, -0.138, -0.126, -0.10]:
			p.quad("n.pale", W(-0.009, y, 0.0105), W(0.0112, y, 0.0105), W(0.0112, y + 0.004, 0.0105), W(-0.009, y + 0.004, 0.0105), Vector3.BACK)
		p.tube("n.ropek", PackedVector3Array([W(0, 0.018, 0.0), W(-0.002, -0.012, 0.011)]), 0.0024, 3)
	if not k.has_part("boss_170"):
		var p := k.part("boss_170", 90.0)
		var r := 0.17
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe("n.gilt", PackedVector2Array([V(r, 0.0), V(r, 0.03), V(r, 0.03), V(r * 0.83, 0.043), V(r * 0.80, 0.022), V(r * 0.26, 0.024), V(0.0, 0.056)]), 12)
		p.pop()
		for j in 8:
			p.push(Transform3D(Basis(Vector3.BACK, TAU * (j + 0.5) / 8.0 - PI * 0.5), Vector3.ZERO))
			p.bx("n.gilt", -r * 0.05, r * 0.2, 0.02, r * 0.05, r * 0.84, 0.042, 0.0, "ntb")
			p.pop()
		p.bx("n.iron", -r * 0.055, -r * 1.12, 0.03, r * 0.055, r * 1.12, 0.056, 0.0, "n")
	for q: Array in [[46, 66], [46, 57], [80, 114], [80, 99], [82, 117], [82, 101]]:      # (rafter ends, bn_orn.gd: two and a half thousand of them, high up)
		for tip: String in ["n.giltb", "n.lacr"]:
			var nm := "raf_n.lac_%s_%d_%d" % [tip, q[0], q[1]]
			if k.has_part(nm):
				continue
			var p := k.part(nm, 46.0)
			var w: float = q[0] * 0.001
			var d: float = q[1] * 0.001
			p.bx("n.lac", -w * 0.5, -w * 0.5, -0.02, w * 0.5, w * 0.5, d, 0.0, "n")
			p.quad(tip, W(-w * 0.36, -w * 0.36, d + 0.004), W(w * 0.36, -w * 0.36, d + 0.004), W(w * 0.36, w * 0.36, d + 0.004), W(-w * 0.36, w * 0.36, d + 0.004), Vector3.BACK)
	for j in 3:
		if not k.has_part("oldkey%d" % j):
			var p := k.part("oldkey%d" % j, 14.0)
			var l: float = [0.13, 0.17, 0.10][j]
			var key: String = ["n.iron2", "n.iron", "n.brz"][j]
			var bow := PackedVector3Array()
			for q in 9:
				var a := TAU * q / 8.0
				bow.append(W(sin(a) * 0.020, -0.034 + cos(a) * 0.022, 0))
			p.tube(key, bow, 0.0038, 3)
			p.tube(key, PackedVector3Array([W(0, -0.055, 0), W(0, -l, 0)]), 0.0048, 4)
			p.bx(key, 0.0, -l + 0.004, -0.0022, 0.026 + 0.006 * j, -l + 0.026, 0.0022, 0.0, "w")
			p.bx(key, 0.0, -l + 0.032, -0.0022, 0.018, -l + 0.044, 0.0022, 0.0, "w")


## THE HARNESS OF THE SULTAN'S ROAD on its stand (part; on y 0, looking to +z, 1.76 m): a coat of mail to the knee, four plates one can see one's face in, a cap
## with a curtain of rings and a cloth wound round it. v 0: as it is worn; 1: the breastplate is off, and stands at its foot to be polished; 2: the cloth on the
## cap has been wound again, half of it black
static func warden(k: Kit, v := 0) -> String:
	var nm := "ct_warden%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.lathe("n.lac", PackedVector2Array([V(0.0, 0.0), V(0.23, 0.0), V(0.23, 0.035), V(0.18, 0.055), V(0.04, 0.075), V(0.026, 0.12), V(0.026, 1.50)]), 12)
	var ring := func(y: float, rx: float, rz: float, wave: float, n := 24) -> PackedVector3Array:
		var row := PackedVector3Array()
		for c in n + 1:
			var a := TAU * c / n
			var g := 1.0 + wave * sin(a * 7.0 + y * 3.0)
			row.append(W(sin(a) * rx * g, y - 0.02 * wave * cos(a * 5.0) * 8.0, cos(a) * rz * g))
		return row
	var mail: Array = []
	for q: Array in [[1.415, 0.066, 0.064, 0.0], [1.392, 0.120, 0.090, 0.0], [1.335, 0.196, 0.120, 0.0], [1.22, 0.214, 0.140, 0.004], [1.08, 0.204, 0.136, 0.010], [0.955, 0.188, 0.128, 0.018], [0.80, 0.214, 0.150, 0.034], [0.63, 0.246, 0.176, 0.055]]:
		mail.append(ring.call(q[0], q[1], q[2], q[3]))
	p.sheet("ct.mail", mail, true, -1.0)
	p.sheet("n.brz", [ring.call(0.655, 0.2445, 0.1745, 0.052), ring.call(0.628, 0.2500, 0.1800, 0.055)], true, -1.0)
	p.sheet("c.stripe", [ring.call(0.70, 0.222, 0.156, 0.04), ring.call(0.46, 0.256, 0.186, 0.070)], true, -1.0)
	for s: float in [-1.0, 1.0]:
		p.tube("ct.mail", PackedVector3Array([W(s * 0.150, 1.345, 0.0), W(s * 0.232, 1.30, 0.005), W(s * 0.282, 1.19, 0.015), W(s * 0.298, 1.05, 0.03)]), PackedFloat32Array([0.070, 0.077, 0.080, 0.090]), 10)
		# what goes over the forearm hangs at the belt
		p.push(Transform3D(Basis(Vector3.BACK, s * 0.10), W(s * 0.205, 0.93, 0.075)))
		p.tube("n.blade2", PackedVector3Array([W(0, 0, 0), W(0, -0.13, 0.006), W(0, -0.25, 0)]), PackedFloat32Array([0.040, 0.036, 0.027]), 9, true)
		p.lathe("n.giltb", PackedVector2Array([V(0.0415, -0.016), V(0.0425, -0.004), V(0.0405, 0.003)]), 9)
		p.pop()
		p.tube("n.hide", PackedVector3Array([W(s * 0.074, 1.27, 0.150), W(s * 0.088, 1.375, 0.112), W(s * 0.092, 1.412, 0.0), W(s * 0.088, 1.375, -0.112), W(s * 0.074, 1.27, -0.150)]), 0.010, 4)
	p.sheet("n.hide", [ring.call(0.990, 0.202, 0.141, 0.004), ring.call(0.945, 0.201, 0.141, 0.004)], true, -1.0)
	p.bx("n.giltb", -0.026, 0.94, 0.140, 0.026, 0.995, 0.152, 0.004, "n")
	# four plates: before, behind, and one under either arm
	var plate := func(w: float, h: float, cut: float) -> PackedVector2Array:
		return PackedVector2Array([V(-w + cut, -h), V(w - cut, -h), V(w, -h + cut), V(w, h - cut), V(w - cut, h), V(-w + cut, h), V(-w, h - cut), V(-w, -h + cut)])
	for q: Array in [[0.0, 0.146, 1.165, 0.118, 0.128], [PI, 0.146, 1.165, 0.118, 0.128], [PI * 0.5, 0.222, 1.110, 0.070, 0.092], [-PI * 0.5, 0.222, 1.110, 0.070, 0.092]]:
		var a: float = q[0]
		if a == 0.0 and v == 1:
			p.push(Transform3D(Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, -0.22), W(0.05, 0.165, 0.235)))
		else:
			p.push(Transform3D(Basis(Vector3.UP, a), W(sin(a) * float(q[1]), q[2], cos(a) * float(q[1]))))
		O.slab(p, "n.giltb", plate.call(q[3], q[4], 0.038), 0.0, 0.007, {"bot": false})
		O.slab(p, "n.blade2", plate.call(float(q[3]) - 0.013, float(q[4]) - 0.013, 0.033), 0.007, 0.013, {"bot": false})
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(0, 0, 0.013)))
		p.lathe("n.giltb", PackedVector2Array([V(0.030, 0.0), V(0.026, 0.007), V(0.0, 0.012)]), 10)
		p.pop()
		p.pop()
	# the cap
	p.push(p.at(W(0.0, 1.50, 0.0)))
	p.lathe("c.sack", PackedVector2Array([V(0.0, -0.115), V(0.050, -0.110), V(0.078, -0.075), V(0.094, -0.020), V(0.098, 0.030)]), 12)
	p.lathe("n.blade2", PackedVector2Array([V(0.108, 0.0), V(0.110, 0.03), V(0.100, 0.085), V(0.070, 0.135), V(0.030, 0.165), V(0.013, 0.180), V(0.011, 0.20), V(0.004, 0.25), V(0.0, 0.262)]), 16)
	p.lathe("n.giltb", PackedVector2Array([V(0.112, -0.004), V(0.117, 0.004), V(0.117, 0.022), V(0.1105, 0.030)]), 16)
	p.bx("n.giltb", -0.004, -0.075, 0.112, 0.004, 0.045, 0.118, 0.0, "n")
	var curtain: Array = []
	for r in 4:
		var t := r / 3.0
		var row := PackedVector3Array()
		for c in 19:
			var a := lerpf(0.72, TAU - 0.72, c / 18.0)
			row.append(W(sin(a) * (0.108 + 0.045 * t), -0.005 - (0.130 + 0.022 * absf(sin(a * 4.5))) * t, cos(a) * (0.108 + 0.030 * t)))
		curtain.append(row)
	p.sheet("ct.mail", curtain, false, -1.0)
	for j in 3:
		var pts := PackedVector3Array()
		for c in 15:
			var a := TAU * c / 14.0
			pts.append(W(sin(a) * (0.123 + 0.006 * sin(j * 2.0)), 0.022 + 0.021 * j + 0.018 * sin(a + j * 1.9), cos(a) * (0.121 + 0.006 * sin(j * 2.0))))
		p.tube("c.black" if v == 2 and j > 0 else "c.sack", pts, 0.020, 6)
	p.pop()
	return nm


# ------------------------------------------------------------------ what grows here
## a larch in the ten days of the year when it is gold: the only colour in the upper court that nobody has dyed (part; its foot at the origin)
static func larch(k: Kit, h: float, seed := 0) -> String:
	var nm := "ct_larch_%d_%d" % [roundi(h * 10.0), seed]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var lean := W(h1(seed, 1) - 0.5, 0, h1(seed, 2) - 0.5) * 0.05 * h
	var axis := func(t: float) -> Vector3:
		return W(0, h * t, 0) + lean * t * t + W(0.05 * sin(t * 7.0 + seed), 0, 0.05 * cos(t * 6.0 + seed)) * t
	var trunk := PackedVector3Array()
	var rr := PackedFloat32Array()
	for j in 11:
		var t := j / 10.0
		trunk.append(axis.call(t))
		rr.append(lerpf(0.022 * h, 0.012, pow(t, 0.8)) * (1.35 if j == 0 else 1.0))
	p.tube("ct.bark", trunk, rr, 9)
	for j in 5:      # (its roots, in the hole the paving leaves it)
		var a := TAU * j / 5.0 + seed
		p.tube("ct.bark", PackedVector3Array([W(0, 0.16, 0), W(cos(a) * 0.30, 0.05, sin(a) * 0.30), W(cos(a) * 0.62, -0.05, sin(a) * 0.62)]), PackedFloat32Array([0.10, 0.07, 0.03]), 5)
	var whorls := roundi(0.80 * h / 0.60) + 1      # (sixty centimetres apart: closer, and from the gate there are none)
	for i in whorls:
		var t := lerpf(maxf(0.17, 2.4 / h), 0.97, pow(i / float(whorls - 1), 0.94))      # (its lowest boughs over the heads of those who walk under it)
		var base: Vector3 = axis.call(t)
		var R := (0.27 * h * pow(1.0 - t, 0.80) + 0.22) * (0.80 + 0.35 * h1(i, seed + 3))
		var m := 6 + int(h1(i, seed + 4) * 2.4)
		for j in m:
			var a := TAU * (j + 0.7 * h1(i * 9 + j, seed + 5)) / m + i * 2.4
			var d := W(cos(a), 0, sin(a))
			var L := R * (0.72 + 0.45 * h1(i * 9 + j, seed + 6))
			var mid := base + d * L * 0.52 + W(0, -L * 0.10, 0)
			var tip := base + d * L + W(0, -L * 0.03 + 0.05, 0)
			p.tube("ct.bark", PackedVector3Array([base, mid, tip]), PackedFloat32Array([0.012 + 0.012 * L, 0.008 + 0.005 * L, 0.004]), 4)
			var n := maxi(4, int(L / 0.115))
			for c in n:
				var s := lerpf(0.16, 1.02, (c + h1(c, i * 31 + j)) / n)
				var q := base.lerp(mid, s / 0.52) if s < 0.52 else mid.lerp(tip, (s - 0.52) / 0.48)
				var ya := h1(c * 7 + j, i + seed) * PI
				var sd := W(cos(ya), 0, sin(ya))
				var top := c % 3 != 0 and s > 0.34      # (two on the bough for one that hangs under it)
				var hh := 0.27 + 0.17 * h1(c, i + j * 3) if top else 0.32 + 0.20 * h1(c, i + j * 3)
				var off := W(-d.z, 0, d.x) * (h1(c, j + 40) - 0.5) * 0.36 * L * (1.0 - 0.5 * s)
				var up := (W(0, 1, 0) - d * 0.35 * h1(c, 90 + i)).normalized()
				if top:      # (it grows up and outward from the bough: its foot is where the hanging one has its head)
					var gr := (W(0, 0.8, 0) + d * 0.7 + sd * (h1(c, 60 + i) - 0.5)).normalized() * hh
					p.panel("lf.larch", q + off - sd * hh * 0.62 + gr, q + off + sd * hh * 0.62 + gr, q + off + sd * hh * 0.62 - W(0, 0.05, 0), q + off - sd * hh * 0.62 - W(0, 0.05, 0), (W(-sd.z * 0.6, 1.0, sd.x * 0.6)).normalized())
					continue
				p.panel("lf.larch.d", q + off - sd * hh * 0.52 - up * hh, q + off + sd * hh * 0.52 - up * hh, q + off + sd * hh * 0.52 + W(0, 0.04, 0), q + off - sd * hh * 0.52 + W(0, 0.04, 0), (W(-sd.z, 0.1, sd.x)).normalized())
	return nm


# ------------------------------------------------------------------ fire
## a kiln for burning juniper: lime-white, shaped like a bottle, black at its two mouths (part; the lower mouth looks to +z)
static func kiln(k: Kit, h := 2.5) -> String:
	var nm := "ct_kiln_%d" % roundi(h * 10.0)
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var s := h / 2.5
		p.bx("n.cut", -0.92 * s, 0.0, -0.92 * s, 0.92 * s, 0.20, 0.92 * s, 0.03, "b")
		p.bx("n.bas.b", -0.80 * s, 0.20, -0.80 * s, 0.80 * s, 0.36, 0.80 * s, 0.02, "b")
		var prof := PackedVector2Array([V(0.66, 0.36), V(0.72, 0.60), V(0.70, 1.00), V(0.58, 1.36), V(0.38, 1.66), V(0.29, 1.90), V(0.29, 2.12), V(0.35, 2.22), V(0.35, 2.30)])
		for j in prof.size():
			prof[j] = prof[j] * s
		p.lathe("ct.lime", prof.slice(0, 5), 22)      # (whitewashed, as far up as the smoke lets it be)
		p.lathe("n.stone", prof.slice(4), 22)
		p.lathe("n.dry", PackedVector2Array([V(0.35, 2.30) * s, V(0.40, 2.33) * s, V(0.40, 2.40) * s, V(0.30, 2.42) * s]), 16)
		p.lathe("n.tar", PackedVector2Array([V(0.30, 2.42) * s, V(0.26, 2.20) * s, V(0.0, 2.10) * s]), 16)
		# the mouth it is fed by: a black wedge of a frame, coals in it
		p.push(p.at(W(0, 0.40 * s, 0.68 * s)))
		O.slab(p, "n.lac", PackedVector2Array([V(-0.30, 0), V(-0.17, 0), V(-0.13, 0.42), V(0.13, 0.42), V(0.17, 0), V(0.30, 0), V(0.22, 0.54), V(-0.22, 0.54)]), -0.16, 0.075, {"bot": false})
		p.quad("n.tar", W(-0.17, 0.0, -0.10), W(0.17, 0.0, -0.10), W(0.13, 0.42, -0.12), W(-0.13, 0.42, -0.12), Vector3.BACK)
		p.quad("g.ember", W(-0.16, 0.015, 0.05), W(0.16, 0.015, 0.05), W(0.15, 0.08, -0.09), W(-0.15, 0.08, -0.09), W(0, 1, 0.4).normalized())
		p.pop()
		p.lathe("l.crimson", PackedVector2Array([V(0.715, 0.70) * s, V(0.735, 0.72) * s, V(0.735, 0.78) * s, V(0.715, 0.80) * s]), 22)
		p.sol_cyl(W(0, 0, 0), 0.86 * s, 2.0 * s)
	return nm


# ------------------------------------------------------------------ the stable's things
## a wheel for a cart, r high in the middle (part; its axle along x)
static func cartwheel(k: Kit, r := 0.62) -> String:
	var nm := "ct_whl_%d" % roundi(r * 100.0)
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))      # (turned about x)
		p.lathe("n.plank", PackedVector2Array([V(r * 0.86, 0.035), V(r * 0.86, -0.035), V(r * 0.86, -0.035), V(r * 0.985, -0.035), V(r * 0.985, 0.035), V(r * 0.985, 0.035), V(r * 0.86, 0.035)]), 26)
		p.lathe("n.iron2", PackedVector2Array([V(r * 0.985, -0.038), V(r, -0.038), V(r, -0.038), V(r, 0.038), V(r, 0.038), V(r * 0.985, 0.038)]), 26)
		p.lathe("n.plank", PackedVector2Array([V(0.0, -0.10), V(0.055, -0.10), V(0.085, -0.05), V(0.085, 0.05), V(0.055, 0.10), V(0.0, 0.10)]), 12)
		for j in 8:
			var a := TAU * (j + 0.5) / 8.0
			p.tube("n.plank", PackedVector3Array([W(cos(a) * 0.07, 0, sin(a) * 0.07), W(cos(a) * r * 0.88, 0, sin(a) * r * 0.88)]), 0.020, 5)
		p.pop()
	return nm


## a two-wheeled cart, its shafts to -z, propped level: a bed of 1.15 by 2.0, its floor at 0.80 (part)
static func cart(k: Kit) -> String:
	if not k.has_part("ct_cart"):
		var p := k.part("ct_cart", 0.0)
		for s: float in [-1.0, 1.0]:
			p.tube("n.plank", PackedVector3Array([W(s * 0.42, 0.72, 1.05), W(s * 0.42, 0.72, -1.0), W(s * 0.36, 0.76, -1.9), W(s * 0.34, 0.86, -2.7)]), PackedFloat32Array([0.045, 0.045, 0.038, 0.028]), 6, true)
			p.tube("n.plank", PackedVector3Array([W(s * 0.40, 0.70, -1.35), W(s * 0.42, 0.0, -1.42)]), 0.026, 5)      # (what it leans on while nobody is between the shafts)
			p.bx("n.plank", minf(s * 0.58, s * 0.54), 0.80, -1.0, maxf(s * 0.58, s * 0.54), 1.12, 1.0, 0.006, "b")
			for j in 3:
				p.bx("n.plank", minf(s * 0.62, s * 0.57), 0.68, -0.86 + 0.84 * j, maxf(s * 0.62, s * 0.57), 1.16, -0.80 + 0.84 * j, 0.004, "b")
		for j in 6:
			p.bx("n.plank", -0.55, 0.765, -1.0 + j * 0.335, 0.55, 0.80, -1.0 + j * 0.335 + 0.325, 0.004, "")
		p.bx("n.plank", -0.55, 0.80, -1.02, 0.55, 1.12, -0.98, 0.005, "b")
		p.tube("n.iron", PackedVector3Array([W(-0.78, 0.62, 0.10), W(0.78, 0.62, 0.10)]), 0.028, 6, true)
		p.bx("n.plank", -0.50, 0.62, 0.04, 0.50, 0.72, 0.16, 0.005, "")
		p.sol_box(-0.80, 0.0, -1.05, 0.80, 1.12, 1.05)
		p.sol_box(-0.47, 0.0, -2.72, 0.47, 0.88, -1.05)      # (nobody stands between the shafts)
	return "ct_cart"


## put it with its two wheels
static func a_cart(k: Kit, p: Vector3, yaw: float) -> void:
	var t := k.at(p, yaw)
	k.put(cart(k), t)
	for s: float in [-1.0, 1.0]:
		k.put(cartwheel(k), t * Transform3D(Basis(Vector3.RIGHT, h1(int(p.x * 7.0), int(s) + 3)), W(s * 0.70, 0.62, 0.10)))


## a stone trough, L long, water in it with a skin of ice at the edge (drawn straight in, along x, its middle at the origin)
static func trough(k: Kit, L: float, h := 0.62) -> void:
	var hw := L * 0.5
	k.bx("n.bas", -hw - 0.10, 0.0, -0.36, hw + 0.10, 0.10, 0.36, 0.02, "b")
	k.taper("n.stone", rect(-hw, -0.30, hw, 0.30), 0.10, rect(-hw - 0.05, -0.35, hw + 0.05, 0.35), h, {"top": false})
	k.band("n.bas.b", rect(-hw - 0.05, -0.35, hw + 0.05, 0.35), rect(-hw + 0.10, -0.22, hw - 0.10, 0.22), h)
	k.taper("n.stone", rect(-hw + 0.14, -0.18, hw - 0.14, 0.18), h - 0.22, rect(-hw + 0.10, -0.22, hw - 0.10, 0.22), h, {"in": true, "top": false})
	k.flat("ct.pool", rect(-hw + 0.10, -0.22, hw - 0.10, 0.22), h - 0.075)
	k.sol_box(-hw - 0.05, 0.0, -0.35, hw + 0.05, h, 0.35)


## a stone with a ring in it, for a halter
static func tether(k: Kit) -> String:
	if not k.has_part("ct_teth"):
		var p := k.part("ct_teth", 0.0)
		p.taper("n.stone", Kit.cruci(0.24, 0.24, 1, 0.06), 0.0, Kit.cruci(0.17, 0.17, 1, 0.05), 0.46)
		p.lathe("n.iron", PackedVector2Array([V(0.045, 0.46), V(0.045, 0.50), V(0.0, 0.52)]), 8)
		var pts := PackedVector3Array()
		for j in 13:
			var a := TAU * j / 12.0
			pts.append(W(sin(a) * 0.075, 0.44 + cos(a) * 0.075, 0.19))
		p.tube("n.iron", pts, 0.011, 5)
		p.sol_cyl(W(0, 0, 0), 0.22, 0.5)
	return "ct_teth"


## a bridle on its hook (hangs from the origin, looks to +z)
static func bridle(k: Kit, v := 0) -> String:
	var nm := "ct_bridle%d" % v
	if not k.has_part(nm):
		var p := k.part(nm, 26.0)
		var key := "n.hide" if v == 0 else "c.black"
		var loop := func(c: Vector3, rx: float, ry: float, z: float, r: float) -> void:
			var pts := PackedVector3Array()
			for j in 15:
				var a := TAU * j / 14.0
				pts.append(c + W(sin(a) * rx, cos(a) * ry - ry, z + 0.02 * cos(a * 2.0)))
			p.tube(key, pts, r, 5)
		loop.call(W(0, 0.03, 0), 0.085, 0.26, 0.055, 0.010)
		loop.call(W(0.01, 0.0, 0), 0.115, 0.20, 0.075, 0.009)
		loop.call(W(0, -0.36, 0), 0.095, 0.045, 0.075, 0.009)
		loop.call(W(-0.02, 0.02, 0), 0.15, 0.44, 0.040, 0.008)
		for s: float in [-1.0, 1.0]:
			var ring := PackedVector3Array()
			for j in 11:
				var a := TAU * j / 10.0
				ring.append(W(s * 0.092 + 0.008 * sin(a), -0.43 + 0.032 * cos(a), 0.078 + 0.032 * sin(a)))
			p.tube("n.gilt2", ring, 0.0055, 4)
		p.tube("n.iron", PackedVector3Array([W(-0.09, -0.44, 0.075), W(0.09, -0.44, 0.075)]), 0.007, 5)
		for j in 3:
			p.lathe_z("n.gilt2", W(-0.05 + 0.05 * j, -0.115 - 0.012 * absf(j - 1.0), 0.085), 0.014, 0.008, 7)
		p.tube("c.crimson", PackedVector3Array([W(0.0, -0.13, 0.09), W(0.01, -0.22, 0.095), W(0.0, -0.30, 0.09)]), PackedFloat32Array([0.010, 0.022, 0.006]), 6)
	return nm


## a wooden peg out of a wall (part; along +z)
static func peg(k: Kit, l := 0.13) -> String:
	var nm := "ct_peg_%d" % roundi(l * 100.0)
	if not k.has_part(nm):
		var p := k.part(nm, 26.0)
		p.tube("n.tar", PackedVector3Array([W(0, -0.01, 0), W(0, 0.0, l * 0.7), W(0, 0.022, l)]), PackedFloat32Array([0.014, 0.012, 0.015]), 6, true)
	return nm


## a stool to sit at a table on (part; h: its seat): four legs that lean, a board with a hollow in it, wound with cord to the left
static func stool(k: Kit, h := 0.45) -> String:
	var nm := "ct_stool_%d" % roundi(h * 100.0)
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.taper("n.tar", Kit.cruci(0.175, 0.125, 1, 0.03), h - 0.042, Kit.cruci(0.190, 0.138, 1, 0.03), h - 0.012, {})
		p.taper("n.tar", Kit.cruci(0.190, 0.138, 1, 0.03), h - 0.012, Kit.cruci(0.178, 0.126, 1, 0.03), h, {"top": true})
		var foot := 0.150 + 0.075 * h
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				p.tube("n.tar", PackedVector3Array([W(x * 0.128, h - 0.03, z * 0.085), W(x * foot, 0.0, z * foot * 0.72)]), PackedFloat32Array([0.019, 0.015]), 7, true)
		for y: float in ([0.34 * h] if h < 0.6 else [0.26 * h, 0.56 * h]):
			var t := 1.0 - y / h
			var a := lerpf(0.128, foot, t)
			var b := lerpf(0.085, foot * 0.72, t)
			for s: float in [-1.0, 1.0]:
				p.tube("n.tar", PackedVector3Array([W(-a, y, s * b), W(a, y, s * b)]), 0.010, 6, true)
			p.tube("n.tar", PackedVector3Array([W(0, y, -b), W(0, y, b)]), 0.010, 6, true)
			p.lathe_at("n.rope", V(-a, b), PackedVector2Array([V(0.018, y - 0.035), V(0.024, y - 0.02), V(0.024, y + 0.02), V(0.018, y + 0.035)]), 7)
		p.sol_cyl(W(0, 0, 0), 0.17, minf(h, 0.44))      # (a high one is a clerk's: his knees are where the rest of it is)
	return nm


## a bundle of hay, tied twice (part; 0.9 long along x, its foot at y 0)
static func hay(k: Kit) -> String:
	if not k.has_part("ct_hay"):
		var p := k.part("ct_hay", 0.0)
		var rows: Array = []
		for r in 7:
			var t := r / 6.0
			var x := lerpf(-0.48, 0.48, t)
			var q: float = [0.236, 0.206, 0.182, 0.216, 0.182, 0.206, 0.236][r]
			var row := PackedVector3Array()
			for c in 11:
				var a := TAU * (c % 10) / 10.0
				var g := 1.0 + 0.09 * sin(a * 4.0 + r)
				row.append(W(x + 0.02 * sin(a * 3.0), 0.19 + sin(a) * q * 0.90 * g, cos(a) * q * 1.12 * g))
			rows.append(row)
		p.sheet("ct.straw", rows, true, -1.0)
		for x: float in [-0.48, 0.48]:
			p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5 * signf(-x)), W(x, 0.19, 0)))
			p.lathe("ct.straw", PackedVector2Array([V(0.235, -0.006), V(0.0, 0.03)]), 10)
			p.pop()
		for x: float in [-0.16, 0.16]:
			p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), W(x, 0.19, 0)))
			p.lathe("n.rope", PackedVector2Array([V(0.190, -0.016), V(0.212, 0.0), V(0.190, 0.016)]), 10)
			p.pop()
	return "ct_hay"


## the print of a left hand, palm to the wall: its thumb is on one's right (part, on what faces +z). `other`: a right one
static func hand(k: Kit, key := "n.lime", other := false) -> String:
	var nm := "ct_hand_%s%d" % [key.replace(".", "_"), int(other)]
	if not k.has_part(nm):
		var p := k.part(nm, 26.0)
		k.shadeless(nm)
		var m := -1.0 if other else 1.0
		var blob := func(c: Vector2, r: Vector2, tilt: float, n: int) -> void:
			var q := PackedVector3Array()
			for j in n:
				var e := V(cos(TAU * j / n) * r.x, sin(TAU * j / n) * r.y).rotated(tilt)
				q.append(W((c.x + e.x) * m, c.y + e.y, 0.0))
			p.face(key, q, Vector3.BACK)
		blob.call(V(-0.012, 0.004), V(0.022, 0.044), 0.12, 10)
		blob.call(V(0.024, -0.004), V(0.018, 0.040), -0.25, 10)
		blob.call(V(0.004, 0.040), V(0.042, 0.013), 0.05, 10)
		for q: Array in [[-0.040, 0.078, 0.0085, 0.026, 0.20], [-0.015, 0.098, 0.0090, 0.033, 0.06], [0.010, 0.100, 0.0092, 0.034, -0.04], [0.034, 0.088, 0.0088, 0.030, -0.16], [0.066, 0.020, 0.0105, 0.030, -0.95]]:
			blob.call(V(q[0], q[1]), V(q[2], q[3]), q[4], 8)
	return nm


# ------------------------------------------------------------------ for the turntable
static func sample(k: Kit) -> void:
	k.flat("n.flag", rect(-7, -3, 7, 4), 0.0)
	k.put(larch(k, 5.0, 1), k.at(W(-5.0, 0, -0.6)))
	k.put(kiln(k), k.at(W(-2.4, 0, 0)))
	a_cart(k, W(0.4, 0, 0.6), 0.5)
	k.push(k.at(W(3.2, 0, 1.4)))
	trough(k, 1.8)
	k.pop()
	k.put(tether(k), k.at(W(2.0, 0, 2.2)))
	k.bx("n.stone", 2.0, 0.0, -1.6, 7.0, 4.0, -1.2, 0.0, "b")
	k.push(k.at(W(4.5, 0, -1.2)))
	niches(k, -2.4, 2.4, 2.6, 3)
	k.put(felt(k, 1.6, 2.2), k.at(W(-1.4, 2.4, 0)))
	k.put(strips(k, 1.0, 2.0), k.at(W(0.3, 2.3, 0.15)))
	for j in 3:
		k.put(bridle(k, j % 2), k.at(W(1.2 + 0.4 * j, 1.8, 0)))
		k.put(peg(k), k.at(W(1.2 + 0.4 * j, 1.8, 0)))
		k.put(hand(k), k.at(W(1.2 + 0.4 * j, 0.8, 0.003)))
	k.pop()
	k.put(hay(k), k.at(W(0.2, 0, 2.6), 0.4))
	bank(k, V(2.0, -1.2), V(7.0, -1.2), V(0, 1), 0.0, 1.1, 0.35, 3)
	heap(k, "n.snow", W(-3.6, 0, 2.6), 1.0, 0.7, 0.3, 2)
	line(k, W(-6.5, 4.4, 2.0), W(6.5, 4.4, 1.0), 0.9, 2.4)
