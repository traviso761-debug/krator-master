extends RefCounted
## THE LANTERN (sector N1's well, y 345): the roof, "where the light is caught". A square with a hole in it seventy storeys down gets
## no sun; so on the side away from the sun stand twenty-four mirrors in two tiers, like a choir, each turned so that it throws the
## noon to one place, a cone of mirrors held over the well by six ribs, which throws it down: the Sunfall, seen from above. Round it a
## garden nobody of the Forum has been in: tea in clipped rows, moss, ginkgos that have dropped the last of their gold, a black pool.
## The lift's corner looks straight at the noon sun: one comes up in the dark and steps out into it.
##   the light: the sun, twice.
## And here the white way ends. The stone only the Heirs may walk on, four metres wide on the forecourt, two lines in the floor of the
## Petitions, comes out from under the last rib, goes over the black water without touching it, through the one gap in the last
## parapet, and sixteen metres farther with nothing under it, till it is as wide as one person. The mirrors can find that place too.
## Local axes: the well's middle, -z out over the valley to the NNE, +z to the spire; the noon sun stands at -120 degrees.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Goods := preload("res://sanctum/sn_goods.gd")

const AP := 24.2487
const FACES := [30.0, 90.0, 150.0, 210.0, 270.0, 330.0]
const CORES := [0, 2, 5]
const CORE_X := -11.2
const LIFT_A := -2.0943951
const LIFT_R := 25.9
const T30 := 0.57735027
const TAU_8: Array[Vector3] = [Vector3(1, 0, 0), Vector3(0.7071, 0, 0.7071), Vector3(0, 0, 1), Vector3(-0.7071, 0, 0.7071), Vector3(-1, 0, 0), Vector3(-0.7071, 0, -0.7071), Vector3(0, 0, -1), Vector3(0.7071, 0, -0.7071)]
const NZ := -50.8                # the belvedere's parapet
const RING := [47.35 - 2.45, 47.35 + 2.45]      # the ring walk (corner radii; its middle 41 m from the axis on a face)
const SUN := Vector3(0.0, 0.4802, -0.8771)      # noon of the shortest day, toward the sun, in the world
const R1 := 52.5                 # the choir: the front row's radius, the back row's
const R2 := 62.0
const TER := 2.4                 # the back row's terrace
const CR := 13.0                 # the crown's ring
const CY := 22.0                 # ... its height
const WZ := -66.6                # where the white way stops
const WHEEL := Vector3(-10.4, 0.0, -26.05)      # what turns the choir
const TEA_F := Plan.TEA_F        # the tea room: its face, its table
const TEA := Plan.TEA
const MINE := Vector3(-0.100, 0.434, 0.112)      # on the tea tray, against the pot: where the visitor's own bird is put

const KEYS := ["cream", "ash", "ashd", "bas", "blk", "cal", "sand", "brz", "brzb", "brass", "gilt", "verd", "iron", "moss", "tea", "soil", "bark", "obs", "velv", "dam", "f.flag", "f.court", "f.loz", "f.way", "f.black", "anc", "ancd", "g.cyan", "g.dim", "l.late", "l.fallen", "l.tea", "l.fern", "l.vine0", "l.vine1", "l.vine4", "water", "port.k", "parch", "wood", "reed.mat", "straw", "cel", "mask", "felt", "musl", "hd.b", "hd.w", "hd.k"]


static func materials(mats: Object) -> void:
	var m := StandardMaterial3D.new()
	m.metallic = 1.0
	m.roughness = 0.035
	m.albedo_color = Color(0.93, 0.95, 0.97)
	m.metallic_specular = 0.9
	mats.call("add", "mir", {"mat": m, "gi": Color(0.6, 0.65, 0.7)})
	var mm := ShaderMaterial.new()
	mm.shader = load("res://sanctum/shaders/sn_mirror.gdshader")
	mm.set_shader_parameter("sun", SUN)
	mats.call("add", "straw", {"lib": "reed.mat.woven", "tile": 0.22, "tint": "c79a4e", "sat": 0.8, "macro_k": 0.2, "rough_add": 0.1, "nscale": 0.9, "spec": 0.15})
	mats.call("add", "mir.d", {"mat": mm, "gi": Color(0.6, 0.65, 0.7)})
	# (one of them lies on its back, to be cleaned. As one of the dish's it took itself for upright, and there was a lawn in it and no sky)
	var mu: ShaderMaterial = mm.duplicate()
	mu.set_shader_parameter("lying", Vector4(0.0, 0.957, 33.6, 1.0))
	mu.set_shader_parameter("thumb", Vector3(-0.52, 0.957, 34.44))
	mats.call("add", "mir.up", {"mat": mu, "gi": Color(0.6, 0.65, 0.7)})
	for q: String in ["mir.hot", "mir.far"]:
		var f := ShaderMaterial.new()
		f.shader = load("res://sanctum/shaders/sn_facet.gdshader")
		mats.call("add", q, {"mat": f, "gi": Color(0.6, 0.65, 0.7)})
	mats.call("add", "l.late", {"s": "sn_leaf", "lib": "card.ginkgo", "tint": "ffdf86", "back": 0.8, "sway": 0.02, "sat": 1.15})
	mats.call("add", "snow", {"lib": "ground.snow.drift", "tile": 1.7, "macro_k": 0.08, "rough_mul": 1.0, "rough_add": 0.05, "nscale": 0.55, "gi": Color(0.8, 0.84, 0.9)})
	mats.call("add", "l.fallen", {"s": "sn_leaf", "lib": "card.ginkgo", "tint": "f3cf74", "back": 0.1, "sway": 0.0, "sat": 1.1})
	# (none are drawn between the mirrors and the crown: twenty-four beams running together on a golden face are a sun with rays, and that is the
	# one sign nobody here may make. The light goes down the well as one column)
	for q: Array in [["beam.down", 0.050, 0.10]]:
		var b := ShaderMaterial.new()
		b.shader = load("res://sanctum/shaders/sn_beam.gdshader")
		b.set_shader_parameter("dens", q[1])
		b.set_shader_parameter("scale", q[2])
		b.set_shader_parameter("rise", 9.0)
		mats.call("add", q[0], {"mat": b, "cast": false, "gi": Color(0, 0, 0)})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("no_gi", true)
	z.set_meta("start", [Vector3(cos(LIFT_A), 0.0, sin(LIFT_A)) * 32.0 + Vector3(0, 0.1, 0), 150.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"sky": true, "sun": true, "skyc": 0.70, "ambc": Color(0.94, 0.86, 0.76), "ambe": 0.85, "haze": 0.00012, "fog": 0.35, "foglen": 120.0, "exp": 0.86, "sunfar": 230.0}, true)
	z.set("spec", sp)
	var c := {"k": k, "z": z, "keep": _keep(z)}
	_deck(c)
	_edge(c)
	_parapet(c)
	_ribs(k)
	_crown(k, "crown", "mir.hot")
	_crown(k, "crown_far", "mir.far")
	k.put("crown", Transform3D.IDENTITY)
	_choir(c)
	_beds(c)
	_belvedere(c)
	_white_way(c)
	_kiosks(c)
	_snow(c)
	_others(c)
	_light(c)
	_uses(c)


# ------------------------------------------------------------------ frames
## a face's frame: x along it, left to right for one at the middle, z toward the middle, the axis at the origin
static func fr(i: int) -> Transform3D:
	return Kit.facing_in(deg_to_rad(FACES[i]), 0.0, 0.0)


## what the residents' plan needs left bare, a face at a time: rectangles [x0, x1, ap0, ap1] in a face's own frame
static func _keep(z: Node3D) -> Array:
	var out: Array = [[], [], [], [], [], []]
	var pl: Dictionary = ((z.call("sim_plan") as Object).get("places") as Dictionary).get("roof.garden", {})
	var inv := z.transform.affine_inverse()
	for q: Vector3 in (pl.get("spots", []) as Array):
		var p := inv * q
		for i in 6:
			var l := fr(i).affine_inverse() * p
			if absf(l.x) < absf(l.z) * T30 and -l.z > 0.0:
				(out[i] as Array).append([l.x - 1.25, l.x + 1.25, minf(-l.z - 1.1, 40.0), maxf(-l.z + 1.1, 42.0)])
	for i: int in CORES:
		(out[i] as Array).append([CORE_X - 3.1, CORE_X + 3.1, 34.2, 42.0])
	(out[TEA_F] as Array).append([TEA.x - 2.3, TEA.x + 2.5, TEA.y - 1.85, 42.0])
	return out


static func _free(keep: Array, x: float, ap: float, r := 1.0) -> bool:
	for q: Array in keep:
		if x > float(q[0]) - r and x < float(q[1]) + r and ap > float(q[2]) - r * 0.5 and ap < float(q[3]) + r * 0.5:
			return false
	return true


# ------------------------------------------------------------------ the deck
static func outline() -> PackedVector2Array:
	return PackedVector2Array([Vector2(78, 0), Vector2(39, 67.55), Vector2(-39, 67.55), Vector2(-78, 0), Vector2(-48.7, NZ), Vector2(48.7, NZ)])


static func _deck(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var o := outline()
	var h := Plan.hexagon(28.0)
	k.band("f.flag", o, h, 0.0)
	for j in 6:
		k.sol_floor(PackedVector2Array([h[j], o[j], o[(j + 1) % 6], h[(j + 1) % 6]]), 0.0, 1.2)
	# the ring walk, between two lines of white; a white line each side of the six ways to it
	k.band("f.court", Plan.hexagon(RING[1]), Plan.hexagon(RING[0]), 0.004)
	for r: float in [RING[0], RING[1]]:
		k.band("cal", Plan.hexagon(r + 0.16), Plan.hexagon(r - 0.16), 0.007)
	k.band("f.loz", Plan.hexagon(33.6), Plan.hexagon(28.9), 0.004)
	k.band("cal", Plan.hexagon(33.8), Plan.hexagon(33.5), 0.007)
	for j in 6:
		k.push(Kit.radial(j * PI / 3.0))
		for s: float in [-1.0, 1.0]:
			k.flat("cal", Plan.rect(33.7, minf(s * 1.55, s * 1.75), RING[0] - 0.1, maxf(s * 1.55, s * 1.75)), 0.006)
		k.pop()
	# the noon line: brass, from the lift's corner through the well to the choir
	for s: float in [0.0, PI]:
		k.push(Kit.radial(LIFT_A + s))
		k.flat("brass", Plan.rect(28.4, -0.07, 54.6, 0.07), 0.010)
		# (its marks stand on one side of it only, as on a ruler: a mark that goes across a line is a cross)
		for j in 13:
			var w := 0.80 if j % 4 == 0 else 0.45
			k.flat("brass", Plan.rect(30.0 + 2.0 * j - 0.03, 0.07 if s == 0.0 else -w, 30.0 + 2.0 * j + 0.03, w if s == 0.0 else -0.07), 0.010)
		k.pop()
	# the sill of the lift, and a bronze hoop that ties its guides
	k.push(Kit.radial(LIFT_A))
	k.sb("brzb", LIFT_R + 1.30, -0.16, -0.95, 28.6, 0.007, 0.95, 0.0, "")
	k.pop()
	k.push(Kit.radial(LIFT_A, 0.0, LIFT_R))
	for q: Array in [[1.95, 5.62, 0.16, 0.30, "brz"], [2.0, 5.92, 0.20, 0.08, "gilt"]]:
		k.sweep(q[4], Plan.ngon(6, q[0], 30.0), PackedVector2Array([Vector2(0, 0), Vector2(q[2], 0), Vector2(q[2], q[3]), Vector2(0, q[3]), Vector2(0, 0)]), q[1], {"closed": true, "at": Vector2.ZERO})
	k.pop()


## the garden's outer edge: a clipped hedge taller than a man between stone piers; the star's roof goes on beyond it
static func _edge(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var o := outline()
	for j in 6:
		if j == 4:
			continue
		var a := o[j]
		var b := o[(j + 1) % 6]
		var L := a.distance_to(b)
		var m := (a + b) * 0.5
		var n := -m.normalized()
		var d := (b - a) / L
		n = Vector2(-d.y, d.x) if Vector2(-d.y, d.x).dot(n) > 0.0 else Vector2(d.y, -d.x)
		k.push(Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(m.x, 0, m.y)))
		k.sol_box(-L * 0.5, 0.0, -1.2, L * 0.5, 3.0, 0.1)
		# (its bed, behind a kerb: it stood a hand's breadth beyond the last flagstone with nothing under it)
		k.quad("soil", Vector3(-L * 0.5, -0.025, -1.45), Vector3(L * 0.5, -0.025, -1.45), Vector3(L * 0.5, -0.025, 0.01), Vector3(-L * 0.5, -0.025, 0.01), Vector3.UP)
		k.bx("ash", -L * 0.5, -0.10, -0.13, L * 0.5, 0.06, 0.03, 0.012, "bew")
		var N := maxi(1, int(roundf((L - 3.0) / 2.0)))
		for q in N:
			_plant(k, Transform3D(Basis.IDENTITY, Vector3(-(L - 3.0) * 0.5 + (L - 3.0) * (q + 0.5) / N, 0, -0.55)), 1.9, q)
		k.pop()
	# a pier at each corner, its face to the garden; where two hedges meet they share it
	for j in 6:
		var n := Vector2.ZERO
		for e: int in [(j + 5) % 6, j]:
			if e != 4:
				var d := (o[(e + 1) % 6] - o[e]).normalized()
				var q := Vector2(-d.y, d.x)
				n += q if q.dot(o[e]) < 0.0 else -q
		n = n.normalized()
		k.push(Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(o[j].x - n.x * 0.5, 0, o[j].y - n.y * 0.5)))
		k.prism("ash", Kit.cruci(0.85, 0.85, 3, 0.17), 0.0, 2.5)
		k.prism("gilt", Kit.cruci(0.87, 0.87, 3, 0.17), 2.2, 2.27, {"bot": true})
		k.prism("ash", Kit.cruci(1.00, 1.00, 3, 0.17), 2.5, 2.75, {"bot": true})
		k.sol_box(-0.85, 0.0, -0.85, 0.85, 2.7, 0.85)
		k.put(Parts.bust(k, ["hd.b", "hd.k", "hd.w"][j % 3], false, j % 4), Transform3D(Basis.from_scale(Vector3.ONE * 1.25), Vector3(0, 2.75, 0)))
		k.pop()


# ------------------------------------------------------------------ the well's edge
static func _parapet(c: Dictionary) -> void:
	var k: Kit = c["k"]
	for i in 6:
		k.push(Kit.facing_in(deg_to_rad(FACES[i]), 0.0, AP))
		var x0 := -12.4 if i != 4 else -12.7
		var x1 := 12.4 if i != 3 else 12.7
		k.bx("cream", x0, -0.6, -0.62, x1, 0.98, 0.02, 0.03, "b")
		k.bx("cream", x0, 0.98, -0.72, x1, 1.10, 0.10, 0.02, "")
		k.bx("gilt", x0 - 0.006, 0.90, -0.65, x1 + 0.006, 0.94, 0.05, 0.0, "tb")
		k.sol_box(x0, 0.0, -0.72, x1, 1.35, 0.10)
		for x: float in [-10.5, -5.5, 5.5, 10.5]:      # what has seeded itself there hangs down the inside
			if absf(x) < 12.0:
				k.put(Parts.vine(k, 1.8, 3.4, absi(int(x)) % 3), Transform3D(Basis.IDENTITY, Vector3(x, 0.95, 0.12)))
		k.pop()
		# a rib's foot, in the middle of a face
		k.push(Kit.radial(deg_to_rad(FACES[i])))
		k.prism("bas", Kit.cruci(1.7, 1.45, 3, 0.2, Vector2(26.1, 0)), 0.0, 0.5)
		k.prism("cream", Kit.cruci(1.5, 1.25, 3, 0.2, Vector2(26.1, 0)), 0.5, 1.7)
		k.prism("gilt", Kit.cruci(1.53, 1.28, 3, 0.2, Vector2(26.1, 0)), 1.5, 1.58, {"bot": true})
		k.sol_prism(Kit.cruci(1.7, 1.45, 3, 0.2, Vector2(26.1, 0)), 0.0, 4.0)
		k.pop()
		if i != 3:        # the corner after it (240 degrees is the lift's)
			# a bronze balcony on the head of the well's corner shaft: the one place from which one can look straight down
			var a := deg_to_rad(FACES[i] + 30.0)
			k.push(Kit.radial(a, 0.0, 26.45))
			for q: Array in [[1.95, -0.42, 0.006, "brzb"], [1.55, -0.95, -0.42, "cream"], [1.1, -1.6, -0.95, "cream"]]:
				k.prism(q[3], Plan.hexagon(q[0], 30.0), q[1], q[2], {"bot": true})
			k.prism("gilt", Plan.hexagon(1.98, 30.0), -0.16, -0.08, {"bot": true})
			k.sol_floor(Plan.hexagon(1.95, 30.0), 0.0, 0.4)
			var hx := Plan.hexagon(1.80, 30.0)
			for j in 5:
				Parts.rails(k, hx[j], hx[j + 1], 0.0, 1.8, "brz")
			k.pop()
			for s: float in [-1.0, 1.0]:      # the parapet's two ends beside it
				k.push(Kit.radial(a, 0.0, 28.0) * Transform3D(Basis.IDENTITY, Vector3(-0.35, 0, s * 1.75)))
				k.prism("bas", Kit.cruci(0.52, 0.52, 3, 0.1), 0.0, 0.3)
				k.prism("cream", Kit.cruci(0.43, 0.43, 3, 0.1), 0.3, 1.45)
				k.prism("gilt", Kit.cruci(0.52, 0.52, 3, 0.1), 1.45, 1.53, {"bot": true})
				k.ball("gilt", Vector3(0, 1.72, 0), 0.20, 12)
				k.sol_box(-0.5, 0.0, -0.5, 0.5, 1.6, 0.5)
				k.pop()
	for s: float in [-1.0, 1.0]:       # the lift's two posts
		k.push(Kit.radial(LIFT_A, 0.0, 28.1) * Transform3D(Basis.IDENTITY, Vector3(0, 0, s * 1.62)))
		k.prism("bas", Kit.cruci(0.62, 0.62, 3, 0.12), 0.0, 0.3)
		k.prism("cream", Kit.cruci(0.50, 0.50, 3, 0.12), 0.3, 2.5)
		k.prism("gilt", Kit.cruci(0.62, 0.62, 3, 0.12), 2.5, 2.6, {"bot": true})
		k.sol_box(-0.62, 0.0, -0.62, 0.62, 2.6, 0.62)
		k.pop()
		# ... and from each post to the gate, what does not open
		k.push(Kit.radial(LIFT_A, 0.0, LIFT_R) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(1.50, 0, s * 0.955)))
		for m in 3:
			k.bx("brz", -0.21 + 0.21 * m - 0.012, 0.03, -0.012, -0.21 + 0.21 * m + 0.012, 1.25, 0.012, 0.0, "tb")
		for y: float in [0.06, 0.66, 1.22]:
			k.bx("brass", -0.235, y - 0.02, -0.018, 0.235, y + 0.02, 0.018, 0.0, "")
		k.sol_box(-0.24, 0.0, -0.05, 0.24, 1.27, 0.05)
		k.pop()


# ------------------------------------------------------------------ the crown: six ribs, a cone of mirrors, a stepped roof over it
static func _rib(p: Kit, key: String, pts: PackedVector2Array, w: Array, d: Array) -> void:
	var rows: Array = []
	for i in pts.size():
		var t := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var n := Vector2(-t.y, t.x)
		var hw: float = float(w[0]) + (float(w[1]) - float(w[0])) * i / (pts.size() - 1.0)
		var hd: float = float(d[0]) + (float(d[1]) - float(d[0])) * i / (pts.size() - 1.0)
		var a := pts[i] - n * hd
		var b := pts[i] + n * hd
		rows.append([Vector3(a.x, a.y, -hw), Vector3(a.x, a.y, hw), Vector3(b.x, b.y, hw), Vector3(b.x, b.y, -hw), Vector3(n.x, n.y, 0)])
	for i in rows.size() - 1:
		var A: Array = rows[i]
		var B: Array = rows[i + 1]
		var n: Vector3 = ((A[4] as Vector3) + (B[4] as Vector3)).normalized()
		p.quad(key, A[0], A[1], B[1], B[0], -n)
		p.quad(key, A[3], A[2], B[2], B[3], n)
		p.quad(key, A[1], A[2], B[2], B[1], Vector3.BACK)
		p.quad(key, A[0], A[3], B[3], B[0], Vector3.FORWARD)


static func _bez(a: Vector2, b: Vector2, c: Vector2, d: Vector2, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		out.append(a.bezier_interpolate(b, c, d, float(i) / n))
	return out


static func _ribs(k: Kit) -> void:
	var r := k.part("rib", 0.0)
	var line := _bez(Vector2(26.1, 1.6), Vector2(26.4, 13.5), Vector2(22.0, 21.6), Vector2(12.6, CY + 0.7), 16)
	_rib(r, "brz", line, [0.72, 0.44], [1.05, 0.55])
	for s: float in [-1.0, 1.0]:      # gilt at its edges
		var q := PackedVector2Array()
		for i in line.size():
			q.append(line[i])
		r.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, s * 0.50)))
		_rib(r, "gilt", q, [0.05, 0.035], [1.11, 0.60])
		r.pop()
	for j in 5:                       # and bands
		var i := 2 + j * 3
		var t := (line[i + 1] - line[i - 1]).normalized()
		r.push(Transform3D(Basis(Vector3(t.y, -t.x, 0), Vector3(t.x, t.y, 0), Vector3.BACK), Vector3(line[i].x, line[i].y, 0)))
		var f := float(i) / (line.size() - 1)
		r.prism("brass", Kit.cruci(lerpf(1.18, 0.66, f), lerpf(0.84, 0.54, f), 2, 0.1), -0.14, 0.14, {"bot": true})
		r.pop()
	for i in 6:
		k.put("rib", Kit.radial(deg_to_rad(FACES[i])))


static func _crown(k: Kit, nm: String, hot: String) -> void:
	var p := k.part(nm, 0.0)
	var hx := func(rr: float) -> PackedVector2Array: return Plan.hexagon(rr, 30.0)
	p.flat("brzb", hx.call(CR - 0.2), CY, false)
	p.taper("brz", hx.call(CR - 0.2), CY, hx.call(CR + 0.5), CY + 0.9, {})
	p.prism("gilt", hx.call(CR + 0.65), CY + 0.9, CY + 1.08, {"bot": true})
	p.prism("brz", hx.call(CR + 0.3), CY + 1.08, CY + 2.4)
	p.prism("gilt", hx.call(CR + 0.55), CY + 2.4, CY + 2.55, {"bot": true})
	# the storey of faces: blind bronze, somebody gilt on each side with their back to all that light
	p.prism("brzb", hx.call(CR - 1.0), CY + 2.55, CY + 6.6, {"top": false})
	for j in 6:
		p.prism("brz", Plan.hexagon(0.55, 0.0, Vector2(cos(PI / 6.0 + j * PI / 3.0), sin(PI / 6.0 + j * PI / 3.0)) * (CR - 1.0)), CY + 2.55, CY + 6.6, {"top": false})
		var a := j * PI / 3.0
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a), 0, sin(a)) * ((CR - 1.0) * 0.866 - 0.1) + Vector3(0, CY + 4.75, 0)) * Transform3D(Basis.from_scale(Vector3.ONE * 11.5), Vector3.ZERO))
		Parts.face(p, "gilt", 0.125, 0.13, 20, 28)
		p.pop()
	var y := CY + 6.6
	for q: Array in [[CR + 0.2, 0.5, "gilt"], [CR - 0.8, 1.7, "verd"], [CR - 3.0, 1.6, "verd"], [CR - 5.2, 1.5, "verd"], [CR - 7.4, 1.4, "verd"], [CR - 9.4, 1.3, "verd"]]:
		if q[2] == "gilt":
			p.prism("gilt", hx.call(q[0]), y, y + 0.22, {"bot": true})
			y += 0.22
			continue
		p.taper(q[2], hx.call(q[0]), y, hx.call(float(q[0]) - 1.5), y + float(q[1]), {"top": true})
		p.prism("gilt", hx.call(float(q[0]) - 1.42), y + float(q[1]) - 0.10, y + float(q[1]) + 0.06, {"bot": true})
		y += float(q[1])
	p.lathe("gilt", PackedVector2Array([Vector2(1.9, y), Vector2(1.5, y + 0.9), Vector2(0.75, y + 1.5), Vector2(0.55, y + 2.6), Vector2(0.95, y + 3.3), Vector2(0.55, y + 4.0), Vector2(0.16, y + 5.6), Vector2(0.0, y + 9.0)]), 12)
	# the cone under it: three rings of forty-eight three-sided panes, bronze between, a knot where six bars meet. (Each ring stands half a pane
	# further round than the one above, so that no bar runs down to the point: straight ones made a sun with rays of it, and that is
	# another people's sign.)
	var N := 24
	var ring := [Vector2(CR - 1.5, CY - 0.05), Vector2(6.6, CY - 3.7), Vector2(2.9, CY - 5.9), Vector2(0.5, CY - 7.2)]
	var at := func(j: int, i: int, d := 0.0) -> Vector3:
		var t := TAU * (i + 0.5 * j) / N
		var q: Vector2 = ring[j]
		return Vector3(cos(t) * (q.x + d), q.y - d * 1.5, sin(t) * (q.x + d))
	for j in 3:
		for i in N:
			var a: Vector3 = at.call(j, i)
			var b: Vector3 = at.call(j, i + 1)
			var c: Vector3 = at.call(j + 1, i)
			var d: Vector3 = at.call(j + 1, i + 1)
			for q: PackedVector3Array in [PackedVector3Array([a, b, c]), PackedVector3Array([b, d, c])]:
				var n := (q[1] - q[0]).cross(q[2] - q[0]).normalized()
				p.face(hot if j < 2 else "mir", q, n if n.y < 0.0 else -n)
			for e: Vector3 in [a, b]:
				p.tube("brz", PackedVector3Array([e * 1.0 + Vector3(0, -0.03, 0), c + Vector3(0, -0.03, 0)]), [0.055, 0.05, 0.04][j], 5)
			if j > 0:
				p.ball("gilt", a + Vector3(0, -0.03, 0), [0.0, 0.13, 0.09][j], 6)
	for j in 3:
		var pts := PackedVector3Array()
		for i in N + 1:
			pts.append(at.call(j, i, 0.02))
		p.tube("gilt", pts, 0.09, 5)
	p.ball("gilt", Vector3(0, CY - 7.5, 0), 0.62, 14)


# ------------------------------------------------------------------ the choir
## seven mirrors in one: +z the way it looks
static func _dish(k: Kit) -> String:
	if k.has_part("dish"):
		return "dish"
	var p := k.part("dish", 0.0)
	var a := 1.42
	var lay := Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
	for j in 7:
		var c := Vector2.ZERO if j == 0 else Vector2(cos(PI / 6.0 + j * PI / 3.0), sin(PI / 6.0 + j * PI / 3.0)) * a * sqrt(3.0)
		var B := Basis.IDENTITY if j == 0 else Basis(Vector3(c.y, -c.x, 0).normalized(), 0.030)
		p.push(Transform3D(B, Vector3(c.x, c.y, 0.0 if j == 0 else 0.07)) * lay)
		p.prism("cel", Plan.hexagon(a * 0.985), -0.11, 0.004, {"bot": true, "top": false})      # (one sees more backs than faces up here: porcelain, not old bronze)
		p.prism("gilt", Plan.hexagon(a * 0.60), -0.135, -0.11, {"bot": true, "top": false})
		p.prism("brz", Plan.hexagon(a * 0.55), -0.17, -0.135, {"bot": true, "top": false})
		p.flat("mir.d", Plan.hexagon(a * 0.935), 0.002)
		p.band("gilt", Plan.hexagon(a * 0.985), Plan.hexagon(a * 0.935), 0.004)
		p.pop()
		if j > 0:
			p.tube("brz", PackedVector3Array([Vector3(0, 0, -0.95), Vector3(c.x * 0.6, c.y * 0.6, -0.55), Vector3(c.x, c.y, -0.08)]), 0.075, 6)
	var rim := PackedVector3Array()
	for j in 7:
		rim.append(Vector3(cos(PI / 6.0 + j * PI / 3.0) * 1.5, sin(PI / 6.0 + j * PI / 3.0) * 1.5, -0.54))
	p.tube("brz", rim, 0.06, 6)
	p.ball("brass", Vector3(0, 0, -0.95), 0.40, 12)
	p.tube("brz", PackedVector3Array([Vector3(0, 0, -0.95), Vector3(0, -0.35, -2.1)]), 0.09, 6)
	p.ball("gilt", Vector3(0, -0.40, -2.25), 0.34, 10)
	return "dish"


## what a mirror stands on, its joint h up
static func _yoke(k: Kit, h: float) -> String:
	var nm := "yoke_%d" % int(h * 10.0)
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.prism("bas", Kit.cruci(1.45, 1.45, 3, 0.28), 0.0, 0.32)
	p.prism("ash", Kit.cruci(1.10, 1.10, 3, 0.22), 0.32, 1.05)
	p.prism("gilt", Kit.cruci(1.13, 1.13, 3, 0.22), 0.88, 0.94, {"bot": true})
	p.prism("brz", Plan.hexagon(0.78), 1.05, 1.32)
	p.taper("brz", Plan.hexagon(0.44), 1.32, Plan.hexagon(0.27), h - 0.25, {})
	for f: float in [0.0, 0.34, 0.68]:
		var y := lerpf(1.32, h - 0.4, f)
		p.prism("brass", Plan.hexagon(0.52 - 0.16 * f), y, y + 0.12, {"bot": true})
	p.prism("brass", Plan.hexagon(0.42), h - 0.45, h - 0.18, {"bot": true})
	p.sol_prism(Kit.cruci(1.45, 1.45, 3, 0.28), 0.0, 1.05)
	p.sol_cyl(Vector3.ZERO, 0.45, h)
	return nm


## the mirrors of a well, toward the sun `s` in its own axes: [where each one's middle is, its foot, the joint's height, its azimuth]
static func choir(s: Vector3) -> Array:
	var away := atan2(-s.z, -s.x)
	var out: Array = []
	for row in 2:
		for i in 12:
			var a := away + deg_to_rad(15.0 * (i - 5.5 + (0.5 if row == 1 else 0.0)))
			var r := R1 if row == 0 else R2
			var y0 := 0.0 if row == 0 else TER
			var C := Vector3(cos(a) * r, y0 + (5.5 if row == 0 else 6.9), sin(a) * r)
			var T := Vector3(cos(a) * 7.6, CY - 2.6, sin(a) * 7.6)
			var n := ((T - C).normalized() + s).normalized()
			out.append({"c": C, "n": n, "y0": y0, "a": a, "j": C - n * 0.95, "row": row})
	return out


static func aim(C: Vector3, n: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.98 else Vector3.FORWARD), C)


## the terrace of the back row: forty lengths of an arc, or those of them in `runs` [from, to]
const TER_A := [-87.0, 95.0]
static func _terrace(k: Kit, nm := "terrace", runs := [[0, 40]]) -> String:
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	for r: Array in runs:
		var a0 := deg_to_rad(lerpf(TER_A[0], TER_A[1], r[0] / 40.0))
		var a1 := deg_to_rad(lerpf(TER_A[0], TER_A[1], r[1] / 40.0))
		var m: int = int(r[1]) - int(r[0])
		p.arc("f.flag", Vector2.ZERO, 57.6, 66.6, a0, a1, TER, TER, m, {"edge": "ash", "under": "", "outer": true, "solid": false})
		for q: Array in [[0.0, 0.5, 0.16, "bas"], [TER - 0.22, TER + 0.05, 0.16, "ash"], [TER - 0.42, TER - 0.36, 0.07, "gilt"]]:
			# (the kerb is the only one of the three that lies on the floor: the others end in the wall's own face)
			p.arc(q[3], Vector2.ZERO, 57.6 - float(q[2]), 57.8 if float(q[1]) > TER else 57.601, a0, a1, q[1], float(q[1]) - float(q[0]), m, {"edge": q[3], "under": q[3] if float(q[0]) > 0.0 else "", "outer": float(q[1]) > TER, "solid": false})
		for q: Array in [[65.62, 66.2, 0.0, 0.38, "ash"], [65.5, 66.2, 0.38, 0.46, "cal"], [66.14, 66.6, 0.0, 0.96, "ash"], [66.10, 66.64, 0.96, 1.06, "cal"]]:      # the seat and its back
			p.arc(q[4], Vector2.ZERO, q[0], q[1], a0, a1, TER + float(q[3]), float(q[3]) - float(q[2]), m, {"edge": q[4], "under": q[4] if float(q[2]) > 0.0 else "", "outer": true, "solid": false})
	return nm


static func _choir(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var z: Node3D = c["z"]
	var s := (z.transform.basis.inverse() * SUN).normalized()
	var L := choir(s)
	c["sun"] = s
	((z.get("mats") as Object).call("mat", "mir.hot") as ShaderMaterial).set_shader_parameter("away", atan2(-s.z, -s.x))
	c["choir"] = L
	var kd := Kit.new()
	_dish(kd)
	var kb := Kit.new()
	var at0: Array = []
	var at1: Array = []
	var at2: Array = []
	var tip := Vector3(0, 1.5, WZ + 0.7)
	for q: Dictionary in L:
		var t := aim(q["c"], q["n"])
		at0.append(t)
		# put away: face up, turned a little from the sun, so that what it throws goes back to the sky
		var up: Vector3 = (Vector3.UP - s * 0.25).normalized()
		at1.append(aim((q["c"] as Vector3) + (up - (q["n"] as Vector3)) * 0.95, up))
		# ... and turned on whoever stands at the end of the white way
		var n2: Vector3 = ((tip - (q["c"] as Vector3)).normalized() + s).normalized()
		at2.append(aim((q["c"] as Vector3) + (n2 - (q["n"] as Vector3)) * 0.95, n2))
		kd.put("dish", t)
		k.put(_yoke(k, (q["j"] as Vector3).y - float(q["y0"])), Transform3D(Basis(Vector3.UP, -float(q["a"])), Vector3((q["j"] as Vector3).x, q["y0"], (q["j"] as Vector3).z)))
	# down the well: what they make together
	kb.pid = 0
	kb.tube("beam.down", PackedVector3Array([Vector3(0, CY - 5.0, 0), Vector3(0, -30.0, 0), Vector3(0, -120.0, 0), Vector3(0, -209.0, 0)]), [8.4, 9.0, 11.0, 13.0], 24)
	c["dishes"] = z.call("mover", "Choir", kd)
	c["beams"] = z.call("mover", "Beams", kb)
	c["at0"] = at0
	c["at1"] = at1
	c["at2"] = at2
	var away := atan2(-s.z, -s.x)
	c["away"] = away
	z.set_meta("away", away)
	k.put(_terrace(k), Transform3D(Basis(Vector3.UP, -away), Vector3.ZERO))
	for j in 26:      # its collider, coarser
		var a := away + deg_to_rad(-87.0 + 7.0 * j)
		var b := a + deg_to_rad(7.0)
		var pts := PackedVector3Array()
		for y: float in [0.0, TER]:
			for q: Vector2 in [Vector2(57.6, a), Vector2(66.7, a), Vector2(66.7, b), Vector2(57.6, b)]:
				pts.append(Vector3(cos(q.y) * q.x, y, sin(q.y) * q.x))
		k.sol_hull(pts)
	# the way up: fourteen risers between two stepped cheeks, a rail to each hand. (It was eight of thirty centimetres, which looked like a stair and
	# was a ladder: for two drafts nobody could get up to the place one of the two pictures this house is judged by is taken from)
	k.push(Kit.radial(away))
	var run := 0.32
	var up := TER / 14.0
	var foot := 57.6 - 14.0 * run
	for i in 14:
		var x := foot + run * i
		k.bx("ash", x, 0.0, -1.5, 57.7 if i == 13 else x + run + 0.03, up * (i + 1) - (0.008 if i == 13 else 0.0), 1.5, 0.0, "bens")
		k.bx("brass", x - 0.006, up * (i + 1) - 0.045, -1.44, x + 0.055, up * (i + 1) + 0.005, 1.44, 0.0, "be")
	k.sol_hull(PackedVector3Array([Vector3(foot - run * 0.5, 0, -1.5), Vector3(foot - run * 0.5, 0, 1.5), Vector3(57.7, 0, -1.5), Vector3(57.7, 0, 1.5),
		Vector3(57.7, TER, -1.5), Vector3(57.7, TER, 1.5), Vector3(57.6 - run * 0.5, TER, -1.5), Vector3(57.6 - run * 0.5, TER, 1.5)]))
	for t: float in [-1.0, 1.0]:
		for q: Array in [[foot - 0.12, 54.6, 0.92], [54.6, 56.1, 1.72], [56.1, 57.7, TER + 0.054]]:
			k.bx("ash", q[0], 0.0, minf(t * 1.5, t * 2.0), q[1], float(q[2]) - 0.09, maxf(t * 1.5, t * 2.0), 0.0, "be" if float(q[1]) < 57.0 else "b")
			k.bx("cal", float(q[0]) - 0.03, float(q[2]) - 0.09, minf(t * 1.47, t * 2.03), q[1], q[2], maxf(t * 1.47, t * 2.03), 0.015, "be" if float(q[1]) < 57.0 else "b")
		k.sol_box(foot - 0.12, 0.0, minf(t * 1.5, t * 2.0), 57.7, 0.92, maxf(t * 1.5, t * 2.0))
		k.sol_hull(PackedVector3Array([Vector3(foot, 0, t * 1.54), Vector3(foot, 0, t * 1.64), Vector3(57.7, 0, t * 1.54), Vector3(57.7, 0, t * 1.64),
			Vector3(foot, 1.0, t * 1.54), Vector3(foot, 1.0, t * 1.64), Vector3(57.7, TER + 1.0, t * 1.54), Vector3(57.7, TER + 1.0, t * 1.64)]))
		k.put(Parts.tub(k, 0.42, 0.5, "cal"), Transform3D(Basis.IDENTITY, Vector3(foot + 0.36, 0.92, t * 1.75)))
		k.put(_ball(k), Transform3D(Basis(Vector3.UP, t * 1.1), Vector3(foot + 0.36, 0.92 + 0.41, t * 1.75)))
		var hand := PackedVector3Array()
		for q: Vector2 in [Vector2(foot + 0.95, 0.92), Vector2(54.95, 1.72), Vector2(56.35, TER + 0.05), Vector2(57.5, TER + 0.05)]:
			var y := minf(TER, up * ((q.x - foot) / run + 0.5)) + 0.92
			hand.append(Vector3(q.x, y, t * 1.58))
			k.tube("brz", PackedVector3Array([Vector3(q.x, q.y - 0.02, t * 1.58), Vector3(q.x, y, t * 1.58)]), 0.014, 6)
		k.tube("brass", hand, 0.021, 8, true)
	k.pop()
	for t: float in [-1.0, 1.0]:      # a low hedge on its brink, from the stair's cheeks to either end
		for j in 60:
			var b := 2.0 / 58.9 + deg_to_rad(1.08 + 2.16 * j)
			if b > deg_to_rad(86.0 if t < 0.0 else 94.0):
				break
			_plant(k, Kit.radial(away + t * b, TER, 58.9) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO), 0.45, j + (0 if t < 0.0 else 41))
	# behind the back row a stone seat the whole way round, its back the terrace's own edge: whoever keeps the mirrors sits here between two hours
	for j in 26:
		var a := away + deg_to_rad(-87.0 + 7.0 * j)
		var b := a + deg_to_rad(7.0)
		for q: Array in [[65.5, 66.6, 0.46], [66.14, 66.6, 1.06]]:
			var pts := PackedVector3Array()
			for y: float in [TER, TER + float(q[2])]:
				for v: Vector2 in [Vector2(q[0], a), Vector2(q[1], a), Vector2(q[1], b), Vector2(q[0], b)]:
					pts.append(Vector3(cos(v.y) * v.x, y, sin(v.y) * v.x))
			k.sol_hull(pts)
	for t: Array in [[-87.0, 1.0], [95.0, -1.0]]:      # ... and across its two ends
		k.push(Kit.radial(away + deg_to_rad(float(t[0])), TER))
		k.sb("ash", 57.7, 0.0, minf(-0.004 * float(t[1]), float(t[1]) * 0.46), 66.5, 0.964, maxf(-0.004 * float(t[1]), float(t[1]) * 0.46), 0.02, "b")
		k.bx("cal", 57.66, 0.964, minf(-0.03 * float(t[1]), float(t[1]) * 0.49), 66.5, 1.064, maxf(-0.03 * float(t[1]), float(t[1]) * 0.49), 0.02, "")
		k.pop()
	# the steps of whoever keeps them, pushed aside between two, and what one does it with
	k.put(_steps(k), Transform3D(Basis(Vector3.UP, PI * 0.5 - away - deg_to_rad(15.0)), Vector3(cos(away + deg_to_rad(15.0)), 0, sin(away + deg_to_rad(15.0))) * 48.1))
	# raked gravel at their feet, a ring of moss round each foot
	k.arc("sand", Vector2.ZERO, 50.6, 57.5, away - deg_to_rad(87.0), away + deg_to_rad(95.0), 0.03, 0.05, 40, {"solid": false})
	for q: Dictionary in L:
		if int(q["row"]) == 0:
			k.flat("moss", Plan.ngon(18, 2.4, 0.0, Vector2((q["j"] as Vector3).x, (q["j"] as Vector3).z)), 0.05)


## a flight of steps on four wheels, a rail round its top, a pail and two cloths on it, a fleece on a long pole leaning there: up toward +z
static func _steps(k: Kit) -> String:
	if k.has_part("steps"):
		return "steps"
	var p := k.part("steps", 0.0)
	var n := 8
	var rise := 0.27
	var run := 0.21
	for s: float in [-1.0, 1.0]:
		var x := s * 0.46
		# the string, the post at the back, the rail
		p.tube("brz", PackedVector3Array([Vector3(x, 0.16, 0.0), Vector3(x, 0.16 + rise * n, run * n)]), 0.028, 8)
		p.tube("brz", PackedVector3Array([Vector3(x, 0.16, run * n + 0.62), Vector3(x, 0.16 + rise * n, run * n + 0.62)]), 0.028, 8)
		p.tube("brz", PackedVector3Array([Vector3(x, 0.16, 0.0), Vector3(x, 0.16, run * n + 0.62)]), 0.028, 8)
		p.tube("brz", PackedVector3Array([Vector3(x, 0.16 + rise * n, run * n), Vector3(x, 0.16 + rise * n, run * n + 0.62)]), 0.028, 8)
		p.tube("brz", PackedVector3Array([Vector3(x, 0.16, run * n + 0.60), Vector3(x, 0.16 + rise * (n - 1), run * (n - 1) + 0.05)]), 0.014, 6)
		p.tube("brass", Kit.bend(PackedVector3Array([Vector3(x, 0.25, 0.02), Vector3(x, 1.02, 0.02), Vector3(x, 1.02 + rise * n, run * n), Vector3(x, 1.02 + rise * n, run * n + 0.62), Vector3(x, 0.16 + rise * n, run * n + 0.62)]), 0.10, 4), 0.016, 8)
		p.tube("brass", PackedVector3Array([Vector3(x, 0.16 + rise * 4, run * 4), Vector3(x, 1.02 + rise * 4, run * 4)]), 0.012, 6)
		p.tube("brass", PackedVector3Array([Vector3(x, 0.16 + rise * n, run * n), Vector3(x, 1.02 + rise * n, run * n)]), 0.012, 6)
		for zz: float in [0.06, run * n + 0.56]:
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x + s * 0.045, 0.085, zz)))
			p.lathe_z("iron", Vector3(0, 0, -0.018), 0.085, 0.036, 18, true)
			p.lathe_z("brass", Vector3(0, 0, -0.026), 0.030, 0.052, 12, true)
			p.pop()
	p.tube("brass", PackedVector3Array([Vector3(-0.46, 1.02 + rise * n, run * n + 0.62), Vector3(0.46, 1.02 + rise * n, run * n + 0.62)]), 0.016, 8)
	for j in n:
		var y := 0.16 + rise * (j + 1)
		p.bx("wood", -0.45, y - 0.030, run * (j + 1) - 0.12, 0.45, y, run * (j + 1) + 0.12, 0.006, "")
	p.bx("wood", -0.45, 0.16 + rise * n - 0.030, run * n + 0.12, 0.45, 0.16 + rise * n, run * n + 0.62, 0.006, "")
	# up there: the pail, a cloth over the rail and one over the side
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.22, 0.16 + rise * n, run * n + 0.40)))
	p.lathe("verd", PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.135, 0.25), Vector2(0.142, 0.25), Vector2(0.128, 0.24), Vector2(0.10, 0.02)]), 18)
	p.flat("water", Plan.ngon(16, 0.122), 0.20)
	p.tube("iron", Kit.bend(PackedVector3Array([Vector3(-0.135, 0.24, 0), Vector3(-0.12, 0.10, 0.12), Vector3(0.12, 0.10, 0.12), Vector3(0.135, 0.24, 0)]), 0.05, 3), 0.004, 4)
	p.pop()
	for q: Array in [[-0.20, 0.0, 0.34], [0.30, 0.0, 0.26]]:
		var y := 1.02 + rise * n
		var rows: Array = []
		for j in 7:
			var row := PackedVector3Array()
			for i in 6:
				var u := i / 5.0
				var a := PI * clampf((j - 1.0) / 4.0, 0.0, 1.0)
				var dn: float = [0.38, 0.0, 0.0, 0.0, 0.0, 0.0, 0.22][j]
				row.append(Vector3(float(q[0]) + (u - 0.5) * float(q[2]), y + 0.020 * sin(a) - dn * (1.0 + 0.10 * sin(u * 9.0)), run * n + 0.62 - 0.022 * cos(a) + 0.012 * sin(u * 11.0) * (1.0 if dn > 0.0 else 0.0)))
			rows.append(row)
		p.sheet("musl", rows, false, 1.0, true)
	# the fleece on its pole
	p.tube("wood", PackedVector3Array([Vector3(0.70, 0.0, -0.10), Vector3(0.53, 2.05, run * n - 0.35), Vector3(0.46, 3.10, run * n + 0.10)]), 0.015, 6)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3(0.455, 3.16, run * n + 0.13)))
	p.lathe("musl", PackedVector2Array([Vector2(0.02, -0.14), Vector2(0.075, -0.10), Vector2(0.095, 0.02), Vector2(0.07, 0.14), Vector2(0.0, 0.19)]), 14)
	p.pop()
	p.sol_box(-0.50, 0.0, -0.05, 0.50, 2.4, run * n + 0.66)
	return "steps"


# ------------------------------------------------------------------ the planting
## two metres of tea, h high, clipped to a round back by somebody who does it by eye: swells and hollows that come to nothing at the ends, so
## that one length runs into the next, and a fur of new leaf a hand's breadth long, over the joints too. v: which of three
static func _hedge(k: Kit, h: float, w := 1.0, v := 0) -> String:
	var nm := "hedge_%d_%d_%d" % [int(h * 100.0), int(w * 100.0), v]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var g := RandomNumberGenerator.new()
	g.seed = 515 + int(h * 100.0) + v * 71
	var n := FastNoiseLite.new()
	n.seed = 77 + v * 13
	n.frequency = 1.15
	# its section, from the ground on one side over the top to the ground on the other
	var r := minf(0.24, h * 0.34)
	var sec := PackedVector2Array([Vector2(-w * 0.5 + 0.05, 0.0), Vector2(-w * 0.5 + 0.01, h * 0.30), Vector2(-w * 0.5, h * 0.62), Vector2(-w * 0.5 + 0.015, h - r)])
	for i in range(1, 5):
		var a := PI * 0.5 * i / 5.0
		sec.append(Vector2(-w * 0.5 + 0.015 + r * (1.0 - cos(a)), h - r + r * sin(a) * 0.96))
	sec.append(Vector2(-w * 0.16, h))
	sec.append(Vector2(0.0, h + 0.012))
	for i in range(sec.size() - 2, -1, -1):
		sec.append(Vector2(-sec[i].x, sec[i].y))
	var mid := Vector2(0, h * 0.45)
	var at := func(x: float, i: int) -> Vector3:
		var q := sec[i]
		var win := pow(maxf(1.0 - pow(absf(x) / 1.02, 4.0), 0.0), 0.7)
		var out := (q - mid).normalized()
		var f := (n.get_noise_3d(x, q.y * 1.3, q.x * 1.3) * 0.105 + n.get_noise_3d(x * 3.1, q.y * 3.0 + 7.0, q.x * 3.0) * 0.045) * win * smoothstep(0.0, 0.3, q.y)
		return Vector3(x, q.y + out.y * f, q.x + out.x * f)
	var rows: Array = []
	for j in 15:
		var row := PackedVector3Array()
		for i in sec.size():
			row.append(at.call(-1.02 + 2.04 * j / 14.0, i))
		rows.append(row)
	p.sheet("tea", rows, false, 1.0)
	for s: float in [-1.0, 1.0]:
		var end := PackedVector3Array()
		for i in sec.size():
			end.append(at.call(s * 1.02, i))
		p.face("tea", end, Vector3(s, 0, 0))
	p.sol_box(-1.02, 0.0, -w * 0.5, 1.02, h, w * 0.5)
	var fur := nm + "_fur"
	var f := k.part(fur, 46.0)
	k.shadeless(fur)
	var last := sec.size() - 1
	for j in int(230 * (0.6 + 0.5 * h)):
		var x := g.randf_range(-1.07, 1.07)
		var t := g.randf()
		var u := lerpf(2.0, last - 2.0, 0.5 + 0.5 * signf(t - 0.5) * pow(absf(t - 0.5) * 2.0, 0.8))      # (thickest on the back of it)
		var i := int(u)
		var a: Vector3 = at.call(clampf(x, -1.02, 1.02), i)
		var b: Vector3 = at.call(clampf(x, -1.02, 1.02), i + 1)
		var q := a.lerp(b, u - i)
		q.x = x
		var up := Vector3(0, (b.z - a.z), -(b.y - a.y)).normalized()
		var nn := (up + Vector3(g.randf_range(-0.55, 0.55), g.randf_range(-0.1, 0.6), g.randf_range(-0.55, 0.55))).normalized()
		var l := g.randf_range(0.085, 0.145)
		Parts.card(f, "l.tea", q + up * 0.010, nn, Vector3(cos(j * 2.4), 0.25, sin(j * 2.4)), l, l * 0.86, nn)
	return nm


## and where it stands: its body, and the leaf on it
static func _plant(k: Kit, t: Transform3D, h: float, j: int, w := 1.0) -> void:
	var nm := _hedge(k, h, w, absi(j) % 3)
	var q := t * Transform3D(Basis(Vector3.UP, PI if (absi(j) / 3) % 2 == 1 else 0.0), Vector3.ZERO)
	k.put(nm, q)
	k.put(nm + "_fur", q)


## a clipped ball for a tub, the hedge's own leaf on a round body: its foot at the origin
static func _ball(k: Kit) -> String:
	if k.has_part("ball"):
		return "ball"
	var p := k.part("ball", 60.0)
	var r := 0.40
	var rows: Array = []
	for j in 11:
		var b := lerpf(-1.1, PI * 0.5, j / 10.0)
		var row := PackedVector3Array()
		for i in 19:
			var a := TAU * (i % 18) / 18.0
			var rr := r * (1.0 + 0.045 * sin(a * 3.0 + b * 4.0) * cos(b))
			row.append(Vector3(cos(a) * cos(b) * rr, r * 0.86 + sin(b) * rr, sin(a) * cos(b) * rr))
		rows.append(row)
	p.sheet("tea", rows, true, -1.0)
	var g := RandomNumberGenerator.new()
	g.seed = 907
	for j in 150:
		var a := g.randf() * TAU
		var b := asin(g.randf_range(-0.7, 1.0))
		var n := Vector3(cos(a) * cos(b), sin(b), sin(a) * cos(b))
		var side := n.cross(Vector3(g.randf_range(-1, 1), g.randf_range(-1, 1), g.randf_range(-1, 1))).normalized()
		var d := (n * 0.55 + side.cross(n) * g.randf_range(0.5, 1.0)).normalized()
		var h := g.randf_range(0.07, 0.11)
		Parts.card(p, "l.tea", Vector3(0, r * 0.86, 0) + n * r * 0.97, d, side, h * 0.8, h, n)
	return "ball"


## what a tree has let go of, each leaf as long as a finger: thick at its foot, thinning out to where the tea begins. ok: where they may lie
static func _litter(k: Kit, nm := "litter", n := 620, r1 := 2.5, ok := Callable()) -> String:
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	k.shadeless(nm)
	var g := RandomNumberGenerator.new()
	g.seed = 808 + n
	for j in n:
		var r := r1 * pow(g.randf(), 0.72)
		var a := g.randf() * TAU
		var t := g.randf() * TAU
		var at := Vector3(cos(a) * r, 0.008 + 0.012 * g.randf(), sin(a) * r)
		if ok.is_valid() and not bool(ok.call(at)):
			continue
		var tip := Vector3(cos(t), g.randf_range(-0.05, 0.42), sin(t))
		var l := g.randf_range(0.075, 0.115)
		Parts.card(p, "l.fallen", at, tip, Vector3(-sin(t), g.randf_range(-0.25, 0.25), cos(t)), l, l, Vector3.UP)
	return nm


static func _trap(ap0: float, ap1: float, m: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-(ap0 * T30 - m), -ap0), Vector2(ap0 * T30 - m, -ap0), Vector2(ap1 * T30 - m, -ap1), Vector2(-(ap1 * T30 - m), -ap1)])


## a bed in a face's frame: moss in a kerb, cut back round what must stay bare
static func _bed(k: Kit, poly: PackedVector2Array, keep: Array, top := "moss") -> void:
	var ps: Array = [poly]
	for q: Array in keep:
		var r := Plan.rect(q[0], -float(q[3]), q[1], -float(q[2]))
		var nx: Array = []
		for p: PackedVector2Array in ps:
			for u: PackedVector2Array in Geometry2D.clip_polygons(p, r):
				nx.append(u)
		ps = nx
	for p: PackedVector2Array in ps:
		k.prism("bas", p, 0.0, 0.17, {"top": false})
		var ins := Geometry2D.offset_polygon(p, -0.20)
		k.flat("bas", p, 0.17)
		for q: PackedVector2Array in ins:
			k.flat(top, q, 0.185)


## one face of a mirror on two trestles, turned up, and what it is cleaned with: the middle of it at the height of a table
static func _facet(k: Kit) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.30), Vector3(0.0, 0.0, -33.6)))
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.tube("wood", PackedVector3Array([Vector3(s * 0.62 - 0.17, 0.0, t * 0.52), Vector3(s * 0.62, 0.70, t * 0.44)]), 0.024, 6)
			k.tube("wood", PackedVector3Array([Vector3(s * 0.62 + 0.17, 0.0, t * 0.52), Vector3(s * 0.62, 0.70, t * 0.44)]), 0.024, 6)
			k.tube("wood", PackedVector3Array([Vector3(s * 0.62 - 0.12, 0.21, t * 0.50), Vector3(s * 0.62 + 0.12, 0.21, t * 0.50)]), 0.012, 5)
		k.bx("wood", s * 0.62 - 0.045, 0.68, -0.72, s * 0.62 + 0.045, 0.755, 0.72, 0.008, "")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.955, 0)))
	k.prism("cel", Plan.hexagon(1.40), -0.11, 0.004, {"bot": true, "top": false})
	k.prism("gilt", Plan.hexagon(0.85), -0.135, -0.11, {"bot": true, "top": false})
	k.prism("brz", Plan.hexagon(0.78), -0.20, -0.135, {"bot": true, "top": false})
	k.flat("mir.up", Plan.hexagon(1.33), 0.002)
	k.band("gilt", Plan.hexagon(1.40), Plan.hexagon(1.33), 0.004)
	# a cloth, where it was put down
	var rows: Array = []
	for j in 7:
		var row := PackedVector3Array()
		for i in 8:
			var u := i / 7.0 - 0.5
			var v := j / 6.0 - 0.5
			row.append(Vector3(0.66 + u * 0.44 + 0.05 * v, 0.012 + 0.020 * absf(sin(u * 9.0 + v * 5.0)) * (1.0 - 3.0 * v * v), 0.52 + v * 0.30 + 0.04 * u))
		rows.append(row)
	k.sheet("musl", rows, false, 1.0, true)
	k.pop()
	k.push(k.at(Vector3(1.55, 0.0, 0.55)))
	k.lathe("verd", PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.135, 0.25), Vector2(0.142, 0.25), Vector2(0.128, 0.24), Vector2(0.10, 0.02)]), 18)
	k.flat("water", Plan.ngon(16, 0.122), 0.20)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 1.30, 0.96)
	k.pop()


static func _beds(c: Dictionary) -> void:
	var k: Kit = c["k"]
	for i in 6:
		var keep: Array = c["keep"][i]
		k.push(fr(i))
		match i:
			4:      # over the valley: black water between two hedges
				_pool(k)
			1:      # toward the spire: paved, and one of the mirrors' hundred and sixty-eight faces taken down to be cleaned
				_facet(k)
				k.flat("f.loz", _trap(29.4, 38.4, 2.1), 0.006)
				for x: float in [-13.5, 13.5]:
					_bed(k, Plan.rect(x - 3.4, -37.6, x + 3.4, -31.0), [])
					k.put(Parts.tree(k, "l.late", 7.5, 3.0, 1 if x < 0.0 else 2, 0.30, 0.92), Transform3D(Basis(Vector3.UP, x), Vector3(x, 0.15, -34.3)))
					k.put(_litter(k), Transform3D(Basis(Vector3.UP, x * 2.0), Vector3(x, 0.19, -34.3)))
			_:
				_bed(k, _trap(29.6, 38.4, 2.1), keep)
				for ap: float in [30.7, 32.6, 34.5, 36.4]:
					var L := ap * T30 - 3.3
					var n := int(L)
					for j in n:
						var x := -L + 2.0 * L * (j + 0.5) / n
						if _free(keep, x, ap) and Vector2(x - 3.0, ap - 33.5).length() > 2.1 and Vector2(x + 7.0, ap - 33.5).length() > (2.1 if i == 3 or i == 5 else 0.0):
							# (knee-high beside a walk, a hand higher behind: at the height of a chest they hid the garden from whoever walks round it)
							_plant(k, Transform3D(Basis.IDENTITY, Vector3(x, 0.15, -ap)), 0.62 if ap > 32.0 and ap < 36.0 else 0.45, j + int(ap * 7.0) + i)
				k.put(Parts.tree(k, "l.late", 7.5, 3.0, i % 3, 0.30, 0.92), Transform3D(Basis(Vector3.UP, i * 1.7), Vector3(3.0, 0.15, -33.5)))
				if i == TEA_F:
					# (on its own moss; and what the wind has carried over the kerb lies on the stones of the tea room)
					k.put(_litter(k, "litter_moss", 760, 2.7, func(q: Vector3) -> bool: return q.x < TEA.x - 2.3 - 3.0 - 0.24), Transform3D(Basis.IDENTITY, Vector3(3.0, 0.19, -33.5)))
					k.put(_litter(k, "litter_stone", 210, 4.6, func(q: Vector3) -> bool: return q.x > TEA.x - 2.3 - 3.0 + 0.08 and q.x < TEA.x + 2.4 - 3.0 and absf(q.z + 0.2) < 1.7), Transform3D(Basis.IDENTITY, Vector3(3.0, 0.035, -33.5)))
					_tea_room(c)
				else:
					k.put(_litter(k), Transform3D(Basis(Vector3.UP, i * 1.1), Vector3(3.0, 0.19, -33.5)))
				if i == 3 or i == 5:
					k.put(Parts.tree(k, "l.late", 6.6, 2.7, (i + 1) % 3, 0.28, 0.92), Transform3D(Basis(Vector3.UP, i * 2.9), Vector3(-7.0, 0.15, -33.5)))
					k.put(_litter(k), Transform3D(Basis(Vector3.UP, i * 0.7), Vector3(-7.0, 0.19, -33.5)))
		# the outer beds
		if i == 3 or i == 5:
			_bed(k, PackedVector2Array([Vector2(-22.0, -44.6), Vector2(22.0, -44.6), Vector2(26.0, -56.0), Vector2(-26.0, -56.0)]), keep)
			for q: Array in [[-14.0, 50.4, 8.2, 0], [0.5, 51.6, 8.8, 1], [13.0, 50.0, 7.8, 2]]:
				k.put(Parts.tree(k, "l.late", q[2], 3.3, q[3], 0.32, 0.92), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 0.15, -float(q[1]))))
				k.put(_litter(k), Transform3D(Basis(Vector3.UP, float(q[0]) * 0.3), Vector3(q[0], 0.19, -float(q[1]))))
			for j in 12:
				_plant(k, Transform3D(Basis.IDENTITY, Vector3(-23.0 + 4.2 * j, 0.15, -54.9)), 1.25, j + i)
		elif i != 4:
			for j in 18:
				var x := -18.9 + 2.1 * j
				if _free(keep, x, 44.9) and absf(x) > 2.0:
					_plant(k, Transform3D(Basis.IDENTITY, Vector3(x, 0.0, -45.2)), 0.6, j * 2 + i)
		# seats on the inner walk, their backs to the tea
		for x: float in [-9.0, 9.0]:
			if i != 4 or x > 0.0:      # (there somebody stands who turns the wheel)
				k.put(Parts.bench(k, 2.6, "bas", "ash"), Transform3D(Basis.IDENTITY, Vector3(x, 0, -28.75)))
		k.pop()


## where the ones who grow it drink it: a room cut out of the tea at the end of its path, open to the ring walk, the tree leaning over it. Five
## cushions, a low table, the pot still warm; and under the pot, where the wind cannot have it, a bird (*proposed*: the answer to a petition)
static func _tea_room(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var g := RandomNumberGenerator.new()
	g.seed = 2207
	var x0 := TEA.x - 2.3
	var x1 := TEA.x + 2.5
	var z1 := -(TEA.y - 1.85)
	# raked gravel, five stones to walk on, a flat one to sit round
	k.flat("sand", Plan.rect(x0, -38.32, x1, z1), 0.022)
	k.sb("bas", x0, 0.0, -38.40, x1, 0.030, -38.28, 0.0, "b")
	for q: Array in [[0.10, -5.3, 0.46], [-0.16, -4.45, 0.40], [0.14, -3.55, 0.47], [-0.10, -2.72, 0.42]]:
		k.prism("bas", Plan.ngon(7, q[2], g.randf() * 50.0, Vector2(TEA.x + float(q[0]), -TEA.y + float(q[1]))), 0.0, 0.05 + 0.01 * g.randf(), {})
	k.prism("ashd", Plan.hexagon(1.72, 0.0, Vector2(TEA.x, -TEA.y)), 0.0, 0.09, {"top": false})
	k.flat("ash", Plan.hexagon(1.72, 0.0, Vector2(TEA.x, -TEA.y)), 0.09)
	k.sol_floor(Plan.hexagon(1.72, 0.0, Vector2(TEA.x, -TEA.y)), 0.09, 0.09)
	k.flat("reed.mat", Plan.hexagon(1.46, 0.0, Vector2(TEA.x, -TEA.y)), 0.098)
	k.band("velv", Plan.hexagon(1.46, 0.0, Vector2(TEA.x, -TEA.y)), Plan.hexagon(1.40, 0.0, Vector2(TEA.x, -TEA.y)), 0.100)
	k.push(k.at(Vector3(TEA.x, 0.098, -TEA.y)))
	# the table, a hand and a half high
	k.prism("wood", Plan.hexagon(0.52), 0.285, 0.325, {"bot": true})
	k.prism("wood", Plan.hexagon(0.47), 0.262, 0.285, {"bot": true, "top": false})
	for j in 3:
		var a := j * TAU / 3.0 + 0.52
		k.bx("wood", cos(a) * 0.32 - 0.035, 0.0, sin(a) * 0.32 - 0.035, cos(a) * 0.32 + 0.035, 0.27, sin(a) * 0.32 + 0.035, 0.008, "tb")
	k.sol_cyl(Vector3.ZERO, 0.50, 0.33)
	for j in Plan.TEA_SEATS.size():
		var a := deg_to_rad(float(Plan.TEA_SEATS[j]))
		k.put(_cushion(k, ["velv", "felt", "velv", "velv", "felt"][j]), k.at(Vector3(sin(a), 0, -cos(a)) * Plan.TEA_R, atan2(-sin(a), cos(a)) + g.randf_range(-0.12, 0.12)))
	# on it: a tray, the pot, cups where hands have left them, a dish of something dried, one leaf
	k.put(_tea_things(k), k.at(Vector3(0, 0.325, 0)))
	k.pop()
	# at the back, out of the way of the knees: a fire bowl with the kettle over it, two baskets of what was picked this morning
	k.put(_kettle(k), k.at(Vector3(TEA.x + 1.95, 0.022, z1 - 0.62), 0.4))
	for q: Array in [[x0 + 0.42, z1 - 0.42, 0.2, 1.0], [x0 + 1.00, z1 - 0.30, 1.9, 0.86]]:
		k.put(_basket(k), Transform3D(Basis(Vector3.UP, q[2]).scaled(Vector3.ONE * float(q[3])), Vector3(q[0], 0.022, q[1])))
	k.sol_box(x0 + 0.05, 0.0, z1 - 0.75, x0 + 1.3, 0.45, z1)
	# two hats: one on the trunk, one on the gravel, as one puts it down
	k.put(_hat(k), Transform3D(Basis(Vector3.BACK, -1.22), Vector3(3.27, 1.62, -33.46)))
	k.put(_hat(k), Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -0.95), Vector3(x0 + 1.52, 0.225, z1 - 0.26)))
	# a rake against the tea
	k.tube("wood", PackedVector3Array([Vector3(x1 - 0.55, 0.06, z1 - 0.35), Vector3(x1 + 0.10, 1.30, z1 + 0.30), Vector3(x1 + 0.30, 1.68, z1 + 0.50)]), 0.015, 6)
	for j in 7:
		var t := (j - 3) * 0.055
		k.tube("wood", PackedVector3Array([Vector3(x1 - 0.55 + t * 0.7, 0.10, z1 - 0.35 - t * 0.7), Vector3(x1 - 0.60 + t * 0.7, 0.026, z1 - 0.40 - t * 0.7)]), 0.005, 4)
	k.tube("wood", PackedVector3Array([Vector3(x1 - 0.55 - 0.17 * 0.7, 0.10, z1 - 0.35 + 0.17 * 0.7), Vector3(x1 - 0.55 + 0.17 * 0.7, 0.10, z1 - 0.35 - 0.17 * 0.7)]), 0.010, 5)


static func _cushion(k: Kit, key: String) -> String:
	var nm := "cushion_" + key.replace(".", "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	# a square of cloth filled by hand: thick in the middle, thin at the hem, its corners drawn out
	var rows: Array = []
	for j in 9:
		var v := j / 8.0 * 2.0 - 1.0
		var row := PackedVector3Array()
		for i in 9:
			var u := i / 8.0 * 2.0 - 1.0
			var e := (1.0 - pow(absf(u), 3.0)) * (1.0 - pow(absf(v), 3.0))
			var f := 1.0 - 0.045 * (1.0 - absf(u)) * absf(v) - 0.045 * (1.0 - absf(v)) * absf(u)
			row.append(Vector3(u * 0.27 * f, 0.012 + 0.062 * pow(e, 0.45) - 0.014 * exp(-(u * u + v * v) * 5.0), v * 0.27 * f))
		rows.append(row)
	p.sheet(key, rows, false, -1.0)
	p.prism(key, Plan.rect(-0.262, -0.262, 0.262, 0.262), 0.0, 0.014, {"top": false})
	return nm


static func _tea_things(k: Kit) -> String:
	if k.has_part("tea_things"):
		return "tea_things"
	var p := k.part("tea_things", 45.0)
	var tray := Vector2(0.02, 0.05)
	p.lathe_at("brz", tray, PackedVector2Array([Vector2(0.0, 0.004), Vector2(0.185, 0.004), Vector2(0.20, 0.018), Vector2(0.206, 0.018), Vector2(0.192, 0.0)]), 28)
	# the pot, its lid, a cane handle over it
	var o := Vector3(tray.x - 0.05, 0.006, tray.y - 0.03)
	p.push(k.at(o, 0.7))
	p.lathe("cel", PackedVector2Array([Vector2(0.048, 0.0), Vector2(0.078, 0.022), Vector2(0.088, 0.052), Vector2(0.076, 0.088), Vector2(0.046, 0.104)]), 22)
	p.lathe("cel", PackedVector2Array([Vector2(0.050, 0.103), Vector2(0.030, 0.114), Vector2(0.010, 0.118), Vector2(0.013, 0.130), Vector2(0.0, 0.136)]), 18)
	p.tube("cel", PackedVector3Array([Vector3(0.070, 0.038, 0), Vector3(0.112, 0.058, 0), Vector3(0.132, 0.098, 0)]), [0.019, 0.012, 0.008], 8)
	p.tube("reed.mat", Kit.bend(PackedVector3Array([Vector3(-0.060, 0.090, 0), Vector3(-0.062, 0.178, 0), Vector3(0.062, 0.178, 0), Vector3(0.060, 0.090, 0)]), 0.05, 4), 0.006, 6)
	p.pop()
	# the bird, a wing under the foot of the pot
	p.push(Transform3D(Basis(Vector3.UP, -0.9) * Basis(Vector3.BACK, 0.10), Vector3(tray.x + 0.075, 0.040, tray.y + 0.045)) * Transform3D(Basis.from_scale(Vector3.ONE * 0.92), Vector3.ZERO))
	Parts.bird(p, "parch")
	p.pop()
	# five cups: four of the garden's own green, and a white one
	for q: Array in [[-0.31, -0.13, "cel"], [0.16, -0.36, "cel"], [0.36, 0.02, "cel"], [0.21, 0.30, "hd.w"], [-0.24, 0.26, "cel"]]:
		var at := Vector2(q[0], q[1])
		p.lathe_at(q[2], at, PackedVector2Array([Vector2(0.018, 0.0), Vector2(0.030, 0.010), Vector2(0.036, 0.046), Vector2(0.033, 0.046), Vector2(0.027, 0.012), Vector2(0.0, 0.010)]), 16)
		p.flat("moss", Plan.ngon(12, 0.0325, 0.0, at), 0.036)
	# a dish of dried fruit, a knife's length of cane, three leaves somebody has laid side by side to compare
	p.lathe_at("mask", Vector2(-0.06, 0.38), PackedVector2Array([Vector2(0.03, 0.0), Vector2(0.066, 0.016), Vector2(0.063, 0.018), Vector2(0.0, 0.008)]), 18)
	for j in 6:
		var a := j * 1.05
		p.ball("gilt", Vector3(-0.06 + cos(a) * 0.030, 0.020, 0.38 + sin(a) * 0.030), 0.012, 6, 0.6)
	for j in 3:
		p.push(k.at(Vector3(-0.38 + 0.06 * j, 0.003, 0.08), 0.1 * j))
		Parts.card(p, "l.tea", Vector3(0, 0, 0.05), Vector3(0, 0.04, -1), Vector3.RIGHT, 0.055, 0.10 - 0.015 * j, Vector3.UP)
		p.pop()
	return "tea_things"


static func _kettle(k: Kit) -> String:
	if k.has_part("kettle"):
		return "kettle"
	var p := k.part("kettle", 60.0)
	p.lathe("bas", PackedVector2Array([Vector2(0.16, 0.0), Vector2(0.27, 0.05), Vector2(0.30, 0.20), Vector2(0.27, 0.20), Vector2(0.23, 0.12), Vector2(0.0, 0.10)]), 20)
	p.flat("soil", Plan.ngon(14, 0.24), 0.135)
	p.flat("g.dim", Plan.ngon(9, 0.11), 0.140)
	for j in 3:
		var a := j * TAU / 3.0
		p.tube("wood", PackedVector3Array([Vector3(cos(a) * 0.40, 0.0, sin(a) * 0.40), Vector3(-cos(a) * 0.03, 1.12, -sin(a) * 0.03)]), 0.014, 6)
	p.tube("iron", PackedVector3Array([Vector3(0, 1.04, 0), Vector3(0, 0.56, 0)]), 0.004, 4)
	p.push(k.at(Vector3(0, 0.30, 0)))
	p.lathe("iron", PackedVector2Array([Vector2(0.04, 0.0), Vector2(0.105, 0.020), Vector2(0.120, 0.075), Vector2(0.085, 0.125), Vector2(0.03, 0.140), Vector2(0.012, 0.155), Vector2(0.0, 0.165)]), 20)
	p.tube("iron", PackedVector3Array([Vector3(0.10, 0.06, 0), Vector3(0.150, 0.085, 0), Vector3(0.172, 0.13, 0)]), [0.020, 0.013, 0.009], 8)
	p.tube("iron", Kit.bend(PackedVector3Array([Vector3(-0.09, 0.115, 0), Vector3(-0.08, 0.255, 0), Vector3(0.08, 0.255, 0), Vector3(0.09, 0.115, 0)]), 0.06, 4), 0.005, 5)
	p.pop()
	p.sol_cyl(Vector3.ZERO, 0.36, 0.7)
	return "kettle"


## a picker's basket, heaped
static func _basket(k: Kit) -> String:
	if k.has_part("basket"):
		return "basket"
	var p := k.part("basket", 60.0)
	p.lathe("reed.mat", PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.20, 0.03), Vector2(0.255, 0.30), Vector2(0.27, 0.32), Vector2(0.255, 0.335), Vector2(0.235, 0.32), Vector2(0.225, 0.27)]), 22)
	p.lathe("tea", PackedVector2Array([Vector2(0.24, 0.285), Vector2(0.17, 0.355), Vector2(0.08, 0.385), Vector2(0.0, 0.392)]), 16)
	var g := RandomNumberGenerator.new()
	g.seed = 91
	for j in 90:
		var r := 0.235 * sqrt(g.randf())
		var a := g.randf() * TAU
		var n := Vector3(cos(a) * r * 2.4 + g.randf_range(-0.4, 0.4), 1.0, sin(a) * r * 2.4 + g.randf_range(-0.4, 0.4)).normalized()
		Parts.card(p, "l.tea", Vector3(cos(a) * r, 0.385 - 1.5 * r * r, sin(a) * r), n, Vector3(cos(j * 2.4), 0.3, sin(j * 2.4)), 0.075, 0.075, n)
	for s: float in [-1.0, 1.0]:
		p.tube("reed.mat", Kit.bend(PackedVector3Array([Vector3(-0.07, 0.30, s * 0.262), Vector3(-0.06, 0.41, s * 0.275), Vector3(0.06, 0.41, s * 0.275), Vector3(0.07, 0.30, s * 0.262)]), 0.03, 3), 0.008, 5)
	return "basket"


static func _hat(k: Kit) -> String:
	if k.has_part("hat"):
		return "hat"
	var p := k.part("hat", 60.0)
	p.lathe("straw", PackedVector2Array([Vector2(0.255, 0.0), Vector2(0.250, 0.008), Vector2(0.13, 0.075), Vector2(0.05, 0.125), Vector2(0.0, 0.140)]), 26)
	p.lathe("straw", PackedVector2Array([Vector2(0.0, 0.130), Vector2(0.05, 0.115), Vector2(0.13, 0.066), Vector2(0.255, 0.0)]), 26, 0.0, TAU, true)
	p.lathe("velv", PackedVector2Array([Vector2(0.138, 0.071), Vector2(0.136, 0.078), Vector2(0.098, 0.099), Vector2(0.094, 0.096)]), 26)
	return "hat"


static func _pool(k: Kit) -> void:
	var p := Plan.rect(-13.0, -37.6, 13.0, -31.0)
	k.prism("bas", Plan.rect(-13.6, -38.2, 13.6, -30.4), 0.0, 0.34, {"top": false})
	k.band("bas", Plan.rect(-13.6, -38.2, 13.6, -30.4), p, 0.34)
	k.band("gilt", Plan.rect(-13.04, -37.64, 13.04, -30.96), p, 0.344)
	for q: Array in [[Vector2(-13, -37.6), Vector2(13, -37.6), Vector3.BACK], [Vector2(-13, -31), Vector2(13, -31), Vector3.FORWARD], [Vector2(-13, -37.6), Vector2(-13, -31), Vector3.RIGHT], [Vector2(13, -37.6), Vector2(13, -31), Vector3.LEFT]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		k.quad("blk", Vector3(a.x, -0.25, a.y), Vector3(b.x, -0.25, b.y), Vector3(b.x, 0.34, b.y), Vector3(a.x, 0.34, a.y), q[2])
	# (three fingers of water over black stone: whoever steps down off the slab wades, and does not walk on it)
	k.flat("blk", p, 0.25)
	k.flat("water", p, 0.28)
	k.sol_box(-13.6, 0.0, -38.2, 13.6, 0.25, -30.4)
	for q: Array in [[-13.6, -38.2, 13.6, -37.6], [-13.6, -31.0, 13.6, -30.4], [-13.6, -37.6, -13.0, -31.0], [13.0, -37.6, 13.6, -31.0]]:
		k.sol_box(q[0], 0.25, q[1], q[2], 0.34, q[3])
	for x: float in [-9.0, -3.0, 3.0, 9.0]:      # four stones in it, a small face looking up out of each
		k.prism("bas", Kit.cruci(0.42, 0.42, 3, 0.08, Vector2(x, -34.3)), 0.0, 0.52)
		k.sol_box(x - 0.38, 0.0, -34.68, x + 0.38, 0.95, -33.92)
		k.put(Parts.mask(k, "brz"), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.25), Vector3(x, 0.60, -34.3)) * Transform3D(Basis.from_scale(Vector3.ONE * 1.7), Vector3.ZERO))


# ------------------------------------------------------------------ the belvedere: a deck across the head of the valley
static func _belvedere(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var z: Node3D = c["z"]
	k.prism("cream", PackedVector2Array([Vector2(-37.0, NZ - 0.4), Vector2(37.0, NZ - 0.4), Vector2(4.0, -39.6), Vector2(-4.0, -39.6)]), -1.5, 0.0, {"bot": true, "top": false})
	for i in 7:      # what carries it
		var x := -21.0 + 7.0 * i
		for q: Array in [[NZ + 0.2, -2.4], [NZ + 2.6, -3.5], [NZ + 5.2, -4.8]]:
			if float(q[0]) < -40.0 - (absf(x) - 4.0) * 0.33:
				k.bx("cream", x - 0.5, q[1], q[0], x + 0.5, -1.5, -38.5, 0.0, "t")
	k.flat("f.court", PackedVector2Array([Vector2(-26.0, NZ + 0.6), Vector2(26.0, NZ + 0.6), Vector2(25.0, -44.0), Vector2(-25.0, -44.0)]), 0.004)
	k.flat("cream", Plan.rect(-1.86, NZ - 0.4, 1.86, NZ + 0.62), -0.006)      # (in the gap of the parapet, a hand to either side of the bridge)
	for s: float in [-1.0, 1.0]:      # (with one gap in it, as wide as a door)
		var a := minf(s * 1.8, s * 48.4)
		var b := maxf(s * 1.8, s * 48.4)
		k.bx("cream", a, 0.0, NZ - 0.4, b, 0.86, NZ + 0.14, 0.03, "b")
		k.bx("cream", a, 0.86, NZ - 0.52, b, 0.98, NZ + 0.24, 0.02, "")
		k.bx("gilt", a - 0.006, 0.78, NZ - 0.434, b + 0.006, 0.82, NZ + 0.174, 0.0, "tb")
		k.tube("brz", PackedVector3Array([Vector3(s * 1.8, 1.14, NZ - 0.13), Vector3(s * 48.0, 1.14, NZ - 0.13)]), 0.045, 8)
		k.sol_box(minf(s * 1.4, s * 48.7), 0.0, NZ - 0.5, maxf(s * 1.4, s * 48.7), 1.4, NZ + 0.2)
	k.bx("cream", -48.4, -0.7, NZ - 0.62, 48.4, 0.0, NZ - 0.3, 0.03, "")
	for i in 17:
		var x := -48.0 + 6.0 * i
		if i == 8:
			continue
		k.prism("cream", Kit.cruci(0.50, 0.50, 3, 0.10, Vector2(x, NZ - 0.13)), 0.0, 1.22)
		k.prism("gilt", Kit.cruci(0.52, 0.52, 3, 0.10, Vector2(x, NZ - 0.13)), 1.22, 1.29, {"bot": true})
		if i % 2 == 0:
			k.put(Parts.bust(k, ["hd.b", "hd.k", "hd.w"][(i / 2) % 3], false, (i / 2) % 4), Transform3D(Basis(Vector3.UP, PI), Vector3(x, 1.29, NZ - 0.13)))
	for s: float in [-1.0, 1.0]:
		for x: float in [9.0, 21.0]:
			k.put(Parts.bench(k, 3.0, "bas", "ash"), Transform3D(Basis(Vector3.UP, PI), Vector3(s * x, 0, -46.8)))
		# the State's cloth, on poles, in whatever wind there is
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * 27.0, 0, -48.6)))
		k.prism("bas", Kit.cruci(0.7, 0.7, 3, 0.14), 0.0, 0.6)
		k.taper("brz", Plan.hexagon(0.16), 0.6, Plan.hexagon(0.09), 12.0, {})
		k.ball("gilt", Vector3(0, 12.2, 0), 0.26, 12)
		k.bx("brz", -1.25, 11.3, 0.10, 1.25, 11.44, 0.24, 0.02)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 11.3, 0.17)))
		Parts.banner(k, 2.1, 7.5)
		k.pop()
		k.sol_cyl(Vector3.ZERO, 0.7, 3.0)
		k.pop()
		# somebody's bronze face on a post, at the height of one's own, looking out
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * 5.6, 0, NZ + 0.95)))
		k.prism("bas", Kit.cruci(0.30, 0.30, 3, 0.06), 0.0, 0.25)
		k.taper("brz", Plan.hexagon(0.11), 0.25, Plan.hexagon(0.07), 1.38, {})
		for t: float in [0.0, PI]:      # (two faces, back to back)
			k.put(Parts.mask(k, "brz"), Transform3D(Basis(Vector3.UP, t), Vector3(0, 1.56, 0.0)) * Transform3D(Basis.from_scale(Vector3.ONE * 1.35), Vector3(0, 0, -0.073)))
		k.sol_cyl(Vector3.ZERO, 0.28, 1.6)
		k.pop()
	# the table of what can be seen; and on the other side of the way something to hold one's hands over
	z.call("prop", "et_common_tea_brazier", Vector3(15.0, 0.42, -47.2), 0.0)
	k.prism("bas", Plan.hexagon(0.62, 30.0, Vector2(15.0, -47.2)), 0.0, 0.16)
	k.prism("ash", Plan.hexagon(0.46, 30.0, Vector2(15.0, -47.2)), 0.16, 0.42)
	k.sol_cyl(Vector3(15.0, 0, -47.2), 0.6, 1.2)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-15.0, 0, -47.4)))
	k.prism("bas", Plan.hexagon(1.0), 0.0, 0.2)
	k.prism("ash", Plan.hexagon(0.72), 0.2, 0.86)
	k.prism("bas", Plan.hexagon(1.25), 0.86, 0.95, {"bot": true})
	k.flat("brzb", Plan.hexagon(1.16), 0.955)
	k.band("brass", Plan.hexagon(1.16), Plan.hexagon(1.12), 0.958)
	for j in 6:       # the star and the six Ministries, a hand high
		var a := j * PI / 3.0 + PI / 6.0
		for q: Array in [[0.085, 0.0, 0.10], [0.055, 0.10, 0.17], [0.02, 0.17, 0.22]]:
			k.prism("brass", Plan.hexagon(q[0], 0.0, Vector2(cos(a), sin(a)) * 0.88), 0.955 + float(q[1]), 0.955 + float(q[2]))
	var star := PackedVector2Array()
	for j in 12:
		var a := j * PI / 6.0
		star.append(Vector2(cos(a), sin(a)) * (0.55 if j % 2 == 0 else 0.36))
	k.prism("gilt", star, 0.955, 1.10)
	k.prism("gilt", Plan.hexagon(0.13), 1.10, 1.30)
	k.sol_cyl(Vector3.ZERO, 1.2, 1.0)
	k.pop()


# ------------------------------------------------------------------ the end of the white way
static func _white_way(c: Dictionary) -> void:
	var k: Kit = c["k"]
	# over the water: one slab, up from the deck, level, and down again
	var P := [Vector2(-28.95, 0.0), Vector2(-30.35, 0.42), Vector2(-38.25, 0.42), Vector2(-39.65, 0.0)]      # (z, y)
	for i in 3:
		var a: Vector2 = P[i]
		var b: Vector2 = P[i + 1]
		var n := Vector3(0, a.x - b.x, b.y - a.y).normalized()      # (up, and back along the slope)
		k.quad("f.way", Vector3(-0.88, a.y + 0.012, a.x), Vector3(0.88, a.y + 0.012, a.x), Vector3(0.88, b.y + 0.012, b.x), Vector3(-0.88, b.y + 0.012, b.x), n)
		for s: float in [-1.0, 1.0]:
			k.quad("cal", Vector3(s * 0.88, a.y - 0.15, a.x), Vector3(s * 0.88, b.y - 0.15, b.x), Vector3(s * 0.88, b.y + 0.012, b.x), Vector3(s * 0.88, a.y + 0.012, a.x), Vector3(s, 0, 0))
	k.quad("cal", Vector3(-0.88, 0.27, -30.35), Vector3(0.88, 0.27, -30.35), Vector3(0.88, 0.27, -38.25), Vector3(-0.88, 0.27, -38.25), Vector3.DOWN)
	k.sol_box(-0.88, 0.0, -38.25, 0.88, 0.42, -30.35)
	for q: Array in [[-28.95, -30.35], [-39.65, -38.25]]:
		k.sol_hull(PackedVector3Array([Vector3(-0.88, -0.3, q[0]), Vector3(0.88, -0.3, q[0]), Vector3(-0.88, 0.0, q[0]), Vector3(0.88, 0.0, q[0]),
			Vector3(-0.88, -0.3, q[1]), Vector3(0.88, -0.3, q[1]), Vector3(-0.88, 0.42, q[1]), Vector3(0.88, 0.42, q[1])]))
	# across the ring walk, and on a field of black to the gap, where a face looks out from either post
	k.flat("f.way", Plan.rect(-0.88, NZ + 0.2, 0.88, -39.65), 0.012)
	k.flat("f.black", Plan.rect(-2.62, NZ + 0.14, 2.62, -43.5), 0.009)
	for s: float in [-1.0, 1.0]:
		k.flat("gilt", Plan.rect(minf(s * 2.62, s * 2.67), NZ + 0.14, maxf(s * 2.62, s * 2.67), -43.5), 0.009)
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * 1.96, 0, NZ - 0.13)))
		k.prism("bas", Kit.cruci(0.62, 0.62, 3, 0.12), 0.0, 0.3)
		k.prism("cream", Kit.cruci(0.50, 0.50, 3, 0.12), 0.3, 2.5)
		k.prism("gilt", Kit.cruci(0.62, 0.62, 3, 0.12), 2.5, 2.6, {"bot": true})
		k.put(Parts.bust(k, "hd.k", s > 0.0, 0), Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * 1.3), Vector3(0, 2.6, 0)))
		k.sol_box(-0.62, 0.0, -0.62, 0.62, 2.6, 0.62)
		k.pop()
	# and on: a keel of the old white, deep at the root and gone at the tip
	var z0 := NZ + 0.2
	var hw := func(t: float) -> float: return lerpf(1.0, 0.68, t)
	var deep := func(t: float) -> float: return 0.10 + 1.55 * pow(1.0 - t, 1.5)
	var at_z := func(t: float) -> float: return lerpf(z0, WZ, t)
	var top := PackedVector2Array([Vector2(-1.0, z0), Vector2(1.0, z0), Vector2(0.68, WZ), Vector2(-0.68, WZ)])
	k.flat("brass", top, 0.006)
	k.flat("f.way", PackedVector2Array([Vector2(-0.88, z0), Vector2(0.88, z0), Vector2(0.56, WZ + 0.12), Vector2(-0.56, WZ + 0.12)]), 0.012)
	k.flat("gilt", Plan.hexagon(0.30, 30.0, Vector2(0, WZ + 0.72)), 0.016)
	k.flat("f.way", Plan.hexagon(0.26, 30.0, Vector2(0, WZ + 0.72)), 0.020)
	var N := 12
	for i in N:
		var t0 := float(i) / N
		var t1 := float(i + 1) / N
		var za: float = at_z.call(t0)
		var zb: float = at_z.call(t1)
		var wa: float = hw.call(t0)
		var wb: float = hw.call(t1)
		var da: float = deep.call(t0)
		var db: float = deep.call(t1)
		for s: float in [-1.0, 1.0]:
			k.quad("cal", Vector3(s * wa, -0.13, za), Vector3(s * wb, -0.13, zb), Vector3(s * wb, 0.006, zb), Vector3(s * wa, 0.006, za), Vector3(s, 0, 0))
			k.quad("anc", Vector3(s * wa * 0.86, -0.13 - da * 0.34, za), Vector3(s * wb * 0.86, -0.13 - db * 0.34, zb), Vector3(s * (wb - 0.05), -0.13, zb), Vector3(s * (wa - 0.05), -0.13, za), Vector3(s, -0.25, 0).normalized())
			k.quad("ancd", Vector3(s * wa * 0.20, -0.13 - da, za), Vector3(s * wb * 0.20, -0.13 - db, zb), Vector3(s * wb * 0.86, -0.13 - db * 0.34, zb), Vector3(s * wa * 0.86, -0.13 - da * 0.34, za), Vector3(s * 0.7, -0.7, 0).normalized())
			k.quad("cal", Vector3(s * (wa - 0.05), -0.13, za), Vector3(s * (wb - 0.05), -0.13, zb), Vector3(s * wb, -0.13, zb), Vector3(s * wa, -0.13, za), Vector3.DOWN)
		k.quad("anc", Vector3(-wa * 0.20, -0.13 - da, za), Vector3(wa * 0.20, -0.13 - da, za), Vector3(wb * 0.20, -0.13 - db, zb), Vector3(-wb * 0.20, -0.13 - db, zb), Vector3(0, -1, -0.15).normalized())
		if i in [8, 9, 10]:      # (a run of the old light still alive in it, on one side)
			k.quad("g.cyan", Vector3(-wa * 0.955, -0.19, za), Vector3(-wb * 0.955, -0.19, zb), Vector3(-wb * 0.955, -0.165, zb), Vector3(-wa * 0.955, -0.165, za), Vector3(-1, 0, 0))
	k.quad("cal", Vector3(-0.68, -0.13, WZ), Vector3(0.68, -0.13, WZ), Vector3(0.68, 0.006, WZ), Vector3(-0.68, 0.006, WZ), Vector3.FORWARD)
	k.quad("anc", Vector3(-0.585, -0.164, WZ), Vector3(0.585, -0.164, WZ), Vector3(0.63, -0.13, WZ), Vector3(-0.63, -0.13, WZ), Vector3.FORWARD)
	# a rail, because someone was afraid once
	if not k.has_part("wpost"):
		var p := k.part("wpost", 0.0)
		p.taper("brass", Plan.rect(-0.020, -0.030, 0.020, 0.030), 0.0, Plan.rect(-0.012, -0.018, 0.012, 0.018), 1.0, {})
		p.bx("brass", -0.030, 0.0, -0.045, 0.030, 0.03, 0.045, 0.004, "b")
	var mid := Vector3(0, 0, (z0 + WZ) * 0.5)
	for q: Array in [[1.02, 0.024, "brass"], [0.68, 0.009, "brz"], [0.36, 0.009, "brz"]]:
		var thin: bool = float(q[1]) < 0.02
		var r := PackedVector3Array()
		for e: Array in [[-1.0, 0.03], [-1.0, 1.0], [1.0, 1.0], [1.0, 0.03]]:
			r.append(Vector3(float(e[0]) * (float(hw.call(e[1])) - 0.045), q[0], float(at_z.call(e[1])) + (0.045 if float(e[1]) > 0.5 else 0.0)) - (mid if thin else Vector3.ZERO))
		if not thin:
			k.tube(q[2], Kit.bend(r, 0.10, 4), q[1], 8)
			continue
		var nm := "wrod%d" % int(float(q[0]) * 100.0)      # (thinner than a texel of the sun's shadow map: their shadows were a dotted line on the white)
		if not k.has_part(nm):
			k.part(nm, 0.0).tube(q[2], Kit.bend(r, 0.10, 4), q[1], 8)
			k.shadeless(nm)
		k.put(nm, Transform3D(Basis.IDENTITY, mid))
	for i in 11:
		var t := 0.03 + 0.97 * i / 10.0
		for s: float in [-1.0, 1.0]:
			k.put("wpost", Transform3D(Basis.IDENTITY, Vector3(s * (float(hw.call(t)) - 0.045), 0.0, float(at_z.call(t)) + (0.045 if i == 10 else 0.0))))
	k.sol_hull(PackedVector3Array([Vector3(-1.0, 0.0, z0 + 0.6), Vector3(1.0, 0.0, z0 + 0.6), Vector3(-1.0, -0.6, z0 + 0.6), Vector3(1.0, -0.6, z0 + 0.6),
		Vector3(-0.68, 0.0, WZ), Vector3(0.68, 0.0, WZ), Vector3(-0.68, -0.6, WZ), Vector3(0.68, -0.6, WZ)]))
	for s: float in [-1.0, 1.0]:
		k.sol_hull(PackedVector3Array([Vector3(s * 0.93, 0.0, z0), Vector3(s * 1.02, 0.0, z0), Vector3(s * 0.93, 1.2, z0), Vector3(s * 1.02, 1.2, z0),
			Vector3(s * 0.61, 0.0, WZ), Vector3(s * 0.70, 0.0, WZ), Vector3(s * 0.61, 1.2, WZ), Vector3(s * 0.70, 1.2, WZ)]))
	k.sol_box(-0.70, 0.0, WZ - 0.03, 0.70, 1.2, WZ + 0.06)


# ------------------------------------------------------------------ what the sun has not found
## snow against the foot of something, a to b, going out into its shade: w how far, h how deep where it leans
static func _drift(k: Kit, a: Vector2, b: Vector2, out: Vector2, w: float, h: float, sd: float) -> void:
	var L := a.distance_to(b)
	var n := maxi(4, int(L / 0.11))      # (six steps to the noise's smallest wave: at two its edge was sawn, not melted)
	var g := FastNoiseLite.new()
	g.seed = 40 + int(sd * 10.0)
	g.frequency = 0.40
	g.fractal_octaves = 3
	var rows: Array = []
	for i in n + 1:
		var s := L * i / n
		var p := a.lerp(b, float(i) / n)
		var e := sqrt(clampf(minf(s, L - s) / 0.8, 0.0, 1.0))
		var ww := w * clampf(0.76 + 0.62 * g.get_noise_1d(s), 0.32, 1.25) * (0.25 + 0.75 * e)
		var hh := h * clampf(0.80 + 0.70 * g.get_noise_1d(s * 0.8 + 60.0), 0.30, 1.25) * e
		var row := PackedVector3Array()
		for j in 11:      # (deep where it leans, and at its edge a lip as thick as three fingers: as a sheet of no thickness it was a blue card)
			var v := 1.0 - pow(1.0 - j / 10.0, 1.7)
			var q := p + out * ww * v
			row.append(Vector3(q.x, hh * pow(1.0 - v, 1.6) + e * (0.052 * sqrt(maxf(1.0 - pow(v, 5.0), 0.0)) + 0.010 * g.get_noise_2d(s * 5.0, v * 6.0)) if j < 10 else -0.02, q.y))
		rows.append(row)
	var up := (Vector3(out.x, 0, out.y)).cross(Vector3(b.x - a.x, 0, b.y - a.y)).y
	k.sheet("snow", rows, false, 1.0 if up > 0.0 else -1.0)
	# (and what it has left behind as it drew back)
	for j in int(L / 0.8):
		var s := (j + 0.5 + 0.9 * g.get_noise_1d(j * 7.3 + 200.0)) * 0.8
		var o := g.get_noise_1d(j * 11.7 + 400.0)
		if o < -0.05 or s < 0.8 or s > L - 0.8:
			continue
		var ww := w * clampf(0.76 + 0.62 * g.get_noise_1d(s), 0.32, 1.25)
		var r := 0.045 + 0.20 * o
		var q := a + (b - a) / L * s + out * (ww + r * 1.3 + 0.03)
		k.push(Transform3D(Basis(Vector3.UP, atan2(-(b - a).y, (b - a).x) + o * 2.0) * Basis.from_scale(Vector3(1.0 + 1.6 * absf(o), 1.0, 0.75)), Vector3(q.x, 0, q.y)))
		k.lathe("snow", PackedVector2Array([Vector2(r, -0.012), Vector2(r * 0.93, 0.006), Vector2(r * 0.66, 0.016), Vector2(r * 0.3, 0.022), Vector2(0.0, 0.024)]), 11)
		k.pop()


## it lies where nothing north of it lets the sun in: under the last parapet all winter, behind the wells' walls, behind the tea
static func _snow(c: Dictionary) -> void:
	var k: Kit = c["k"]
	for q: Array in [[-47.6, -29.6, 1.35, 0.40, 0.3], [-25.6, -8.4, 1.15, 0.27, 2.0], [8.6, 24.8, 1.25, 0.31, 3.1], [29.0, 47.4, 1.4, 0.42, 5.2]]:
		_drift(k, Vector2(q[0], NZ + 0.13), Vector2(q[1], NZ + 0.13), Vector2(0, 1), q[2], q[3], q[4])
	for i in 6:
		var lee := cos(deg_to_rad(FACES[i] - 60.0))       # (noon's shadows fall toward sixty degrees)
		if lee > 0.5:
			k.push(Kit.facing_in(deg_to_rad(FACES[i]), 0.0, AP))
			for s: float in [-1.0, 1.0]:
				_drift(k, Vector2(s * 2.2, -0.61), Vector2(s * 12.0, -0.61), Vector2(0, -1), 0.95, 0.20, i * 1.3 + s)
			k.pop()
		if absf(lee) < 0.5 or i == 4:
			continue
		k.push(fr(i))      # (-z is out)
		var o := -1.0 if lee > 0.0 else 1.0
		var keep: Array = c["keep"][i]
		for x0: float in [-18.0, -6.0, 6.0]:
			if _free(keep, x0 + 6.0, 44.9, 5.0):
				_drift(k, Vector2(x0, -45.2 + o * 0.42), Vector2(x0 + 11.4, -45.2 + o * 0.42), Vector2(0, o), 0.85, 0.15, x0 + i)
		k.pop()
	# somebody has begun on it
	k.push(Transform3D(Basis.IDENTITY, Vector3(26.9, 0, NZ + 1.05)))
	k.lathe("snow", PackedVector2Array([Vector2(0.70, -0.02), Vector2(0.58, 0.07), Vector2(0.34, 0.25), Vector2(0.12, 0.40), Vector2(0.0, 0.42)]), 20)
	k.pop()
	k.tube("wood", PackedVector3Array([Vector3(25.9, 0.10, NZ + 0.75), Vector3(25.62, 1.42, NZ + 0.20)]), 0.016, 7, true)
	k.push(Transform3D(Basis.looking_at(Vector3(-0.28, 1.32, -0.55).normalized(), Vector3.RIGHT) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(25.93, 0.0, NZ + 0.80)))
	k.taper("parch", Plan.rect(-0.16, -0.035, 0.16, 0.035), 0.0, Plan.rect(-0.045, -0.03, 0.045, 0.03), 0.34, {})
	k.pop()


# ------------------------------------------------------------------ the heads of the cores
static func _kiosks(c: Dictionary) -> void:
	var k: Kit = c["k"]
	if not k.has_part("kiosk"):
		var p := k.part("kiosk", 0.0)
		p.prism("bas", Plan.rect(-2.5, -2.25, 2.5, 2.25), 0.0, 0.18)
		p.bx("cream", -2.35, 0.0, -2.1, 2.35, 3.7, 1.55, 0.03, "b")
		for s: float in [-1.0, 1.0]:
			p.bx("cream", minf(s * 1.9, s * 2.35), 0.0, 1.5, maxf(s * 1.9, s * 2.35), 3.7, 2.13, 0.02, "bn")
			for zz: float in [-1.4, -0.3, 0.8]:
				p.bx("brzb", minf(s * 2.33, s * 2.38), 0.7, zz - 0.32, maxf(s * 2.33, s * 2.38), 3.0, zz + 0.32, 0.0, "")
		p.bx("cream", -2.35, 3.2, 1.5, 2.35, 3.7, 2.13, 0.02, "n")
		p.bx("gilt", -2.55, 3.7, -2.3, 2.55, 3.82, 2.33, 0.0, "")
		for j in 4:
			var f := 1.0 - 0.24 * j
			p.bx("verd", -2.45 * f, 3.82 + 0.42 * j, -2.2 * f, 2.45 * f, 4.24 + 0.42 * j, 2.23 * f, 0.02, "b")
			p.bx("gilt", -2.45 * f - 0.03, 4.16 + 0.42 * j, -2.2 * f - 0.03, 2.45 * f + 0.03, 4.22 + 0.42 * j, 2.23 * f + 0.03, 0.0, "tb")
		p.lathe("gilt", PackedVector2Array([Vector2(0.30, 5.5), Vector2(0.18, 5.9), Vector2(0.26, 6.15), Vector2(0.0, 6.9)]), 10)
		p.sol_box(-2.5, 0.0, -2.25, 2.5, 4.0, 2.2)
	for i: int in CORES:
		k.put("kiosk", fr(i) * Transform3D(Basis(Vector3.UP, PI), Vector3(CORE_X, 0, -37.2)))
	(c["z"] as Node3D).call("portieres", k, {"core": ["port.k", "brass", 0.16, Vector2(3.8, 3.3), "cream", 0.04]})


# ------------------------------------------------------------------ the other five, and the star's six arms
static func _others(c: Dictionary) -> void:
	var k: Kit = c["k"]
	var z: Node3D = c["z"]
	var inv := z.transform.affine_inverse()
	var w := k.part("wellfar", 0.0)
	for i in 6:
		w.push(Kit.facing_in(deg_to_rad(FACES[i]), 0.0, AP))
		w.bx("cream", -14.0, -1.2, -0.62, 14.0, 1.1, 0.02, 0.0, "b")
		# its inside, as deep as a look from this garden goes: eight storeys, and the dark under them. (Without it one saw through the next well's
		# mouth, out under the whole tower, to the sea)
		for q in 8:
			var y := -1.2 - 5.0 * q
			w.quad("blk", Vector3(-14.52, y - 3.4, -0.9), Vector3(14.52, y - 3.4, -0.9), Vector3(14.52, y, -0.9), Vector3(-14.52, y, -0.9), Vector3.BACK)
			w.bx("cream", -14.0, y - 5.0, -0.9, 14.0, y - 3.4, 0.0, 0.0, "bnew")
		w.pop()
		w.push(Kit.radial(deg_to_rad(FACES[i])))
		w.prism("cream", Kit.cruci(1.6, 1.35, 3, 0.2, Vector2(26.1, 0)), 0.0, 1.7)
		w.pop()
		w.push(fr(i))
		for ap: float in [31.0, 34.0, 37.0]:
			w.bx("tea", -ap * T30 + 2.4, 0.0, -ap - 0.6, ap * T30 - 2.4, 0.9, -ap + 0.6, 0.1, "b")
		w.pop()
	w.band("f.court", Plan.hexagon(RING[1]), Plan.hexagon(RING[0]), 0.01)
	w.flat("blk", Plan.hexagon(28.0), -41.2)
	_dish(k)
	# this garden is broader than its sixth of the star by a strip along the arm to either side: what is drawn for the neighbours, and the arms' own
	# paved ways, end at our hedge. (The next garden's terrace lay across it, two and a half metres high, with nothing solid in it)
	var mine: PackedVector2Array = Geometry2D.offset_polygon(outline(), 1.6, Geometry2D.JOIN_MITER)[0]
	var ours := func(v: Vector3) -> bool: return Geometry2D.is_point_in_polygon(Vector2(v.x, v.z), mine)
	var feet: Array = []      # (on the line between two wells their choirs meet: one mirror stands there, not two in each other)
	for q: Dictionary in c["choir"]:
		feet.append(Vector2((q["j"] as Vector3).x, (q["j"] as Vector3).z))
	for j in 6:
		var a := j * PI / 3.0
		var cw := Plan.well_centre(j)
		if cw.distance_to(Vector2(z.transform.origin.x, z.transform.origin.z)) < 5.0:
			continue
		var F := inv * Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), Vector3(cw.x, 345.0, cw.y))
		var s := (F.basis.inverse() * (z.transform.basis.inverse() * SUN)).normalized()
		k.put("wellfar", F)
		k.put("crown_far", F)
		for i in 6:
			k.put("rib", F * Kit.radial(deg_to_rad(FACES[i])))
		var away := atan2(-s.z, -s.x)
		var T := F * Transform3D(Basis(Vector3.UP, -away).scaled(Vector3(1.0 + 0.0008 * (j % 2), 1.0, 1.0 + 0.0008 * (j % 2))), Vector3(0, -0.02 * (1 + j % 2), 0))
		var runs: Array = []
		for q in 40:
			var meets := false
			for e in 9:
				var an := deg_to_rad(lerpf(TER_A[0], TER_A[1], (q + 0.5 * (e % 3)) / 40.0))
				meets = meets or ours.call(T * (Vector3(cos(an), 0, sin(an)) * [57.4, 62.0, 66.7][e / 3]))
			if meets:
				continue
			if not runs.is_empty() and runs[-1][1] == q:
				runs[-1][1] = q + 1
			else:
				runs.append([q, q + 1])
		if not runs.is_empty():
			k.put(_terrace(k, "terrace" if runs == [[0, 40]] else "terrace_%d" % j, runs), T)
		for q: Dictionary in choir(s):
			var ft := F * (q["j"] as Vector3)
			if feet.any(func(e: Vector2) -> bool: return e.distance_to(Vector2(ft.x, ft.z)) < 6.8) or ours.call(ft) or TAU_8.any(func(d: Vector3) -> bool: return ours.call(ft + d * 3.4)):
				continue
			feet.append(Vector2(ft.x, ft.z))
			k.put("dish", F * aim(q["c"], q["n"]))
			k.put(_yoke(k, (q["j"] as Vector3).y - float(q["y0"])), F * Transform3D(Basis(Vector3.UP, -float(q["a"])), Vector3((q["j"] as Vector3).x, q["y0"], (q["j"] as Vector3).z)))
	# the arms: a paved way down each, clipped cones either side of it, to the corner tower's door
	var cone := k.part("cone", 0.0)
	cone.prism("bas", Plan.hexagon(1.05), 0.0, 0.5)
	cone.taper("tea", Plan.ngon(10, 1.15), 0.5, Plan.ngon(10, 0.16), 4.4, {"top": true})
	cone.sol_cyl(Vector3.ZERO, 0.95, 3.0)
	var walk: PackedVector2Array = Geometry2D.offset_polygon(outline(), -6.0, Geometry2D.JOIN_MITER)[0]
	for j in 6:
		var a := PI / 6.0 + j * PI / 3.0
		var A := inv * Transform3D(Basis(Vector3.UP, -a), Vector3(0, 345.0, 0))
		var there := func(key: String, r: PackedVector2Array, y: float) -> void:
			var l := PackedVector2Array(Array(r).map(func(v: Vector2) -> Vector2:
				var w3 := A * Vector3(v.x, 0, v.y)
				return Vector2(w3.x, w3.z)))
			for g: PackedVector2Array in Geometry2D.clip_polygons(l, mine):
				k.flat(key, g, y)
		there.call("f.flag", Plan.rect(64.0, -5.0, 178.0, 5.0), -0.26)
		for s: float in [-1.0, 1.0]:
			there.call("moss", Plan.rect(66.0, minf(s * 6.0, s * 12.0), 170.0, maxf(s * 6.0, s * 12.0)), -0.255)
			var from := 66.0
			for q in 200:
				if ours.call(A * Vector3(66.0 + 0.5 * q, 0, s * 5.7)):
					from = 66.5 + 0.5 * q
			k.push(A)
			k.bx("cream", from, -0.3, minf(s * 5.4, s * 6.0), 170.0, 0.1, maxf(s * 5.4, s * 6.0), 0.0, "b")
			k.pop()
			for q in 12:      # (in this garden the row on its own side of the way stands: it makes a walk of the strip along the hedge)
				var p := Vector3(70.0 + 9.0 * q, -0.28, s * 9.0)
				var g := A * p
				var kept := absf(Vector2(g.x, g.z).length() - 50.6) < 2.0 and g.z > 18.0      # (along there walk those who keep the choir's glass)
				if not ours.call(g) or Geometry2D.is_point_in_polygon(Vector2(g.x, g.z), walk) and not kept:
					k.put("cone", A * Transform3D(Basis.IDENTITY, p))


# ------------------------------------------------------------------ the light
static func _light(c: Dictionary) -> void:
	var z: Node3D = c["z"]
	# what twenty-four suns do to the underside of the crown, the ribs and the walk under it
	z.call("omni", Vector3(0, CY - 8.6, 0), Color(1.0, 0.88, 0.66), 2.4, 34.0, {"att": 0.8, "fog": 0.0, "spec": 0.5, "name": "OnTheCone", "shadow": false})
	z.call("probe", Vector3(0, 16.0, 10.0), Vector3(170.0, 70.0, 150.0), {"off": Vector3(0, -9.0, 30.0), "interior": false, "far": 4000.0, "box": false, "shadow": false, "blend": 8.0})
	z.call("dust", Vector3(0, 9.0, -6.0), Vector3(90.0, 20.0, 84.0), 900, Color(1.0, 0.97, 0.90), 0.018)


# ------------------------------------------------------------------ what one can do here
static func _uses(c: Dictionary) -> void:
	var z: Node3D = c["z"]
	var host: Node = z.get("host")
	var mats: Object = z.get("mats")
	# the wheel
	# (against the well's parapet by the lift's gate, so it is the first thing beside whoever comes up; and whoever turns it has the crown and the
	# whole choir before him. It stood behind the well, sixty metres from the door, and from there one saw no mirror move)
	z.call("figure", "res://data/stations/eternian_state/eternian_canal_miter_lock_winch_rig.glb", WHEEL, PI, 0.0, {"solid": true, "live": true})
	var st := {"t": -1.0, "k": 0.0, "show": false, "told": false}
	z.set_meta("turn", st)
	# what all twenty-four together make of one person
	var s0: Vector3 = c["sun"]
	var from := Vector3(-s0.x, 0.0, -s0.z).normalized() * 57.0 + Vector3(0, 12.0, 0)
	var shown: Light3D = z.call("spot", from, Vector3(0, 0.9, WZ + 0.7), Color(1.0, 0.93, 0.80), 0.0, 160.0, 2.1, {"shadow": true, "fog": 0.0, "att": 0.0, "edge": 0.35, "size": 0.3, "live": true, "name": "Shown"})
	shown.visible = false
	var mms: Array = []
	for n: Node in (c["dishes"] as Node3D).get_children():
		if n is MultiMeshInstance3D:
			mms.append((n as MultiMeshInstance3D).multimesh)
			(n as MultiMeshInstance3D).custom_aabb = AABB(Vector3(-80, -4, -80), Vector3(160, 40, 160))
	var at0: Array = c["at0"]
	var at1: Array = c["at1"]
	var at2: Array = c["at2"]
	var set_ := func(e: float) -> void:
		var show: bool = st["show"]
		var thrown := 1.0 - smoothstep(0.02, 0.30, e)
		for i in at0.size():
			var ei := smoothstep(0.0, 1.0, clampf(e * 1.35 - 0.35 * absf(float(i % 12) - 5.5) / 5.5, 0.0, 1.0))
			var t: Transform3D = (at0[i] as Transform3D).interpolate_with(at2[i] if show else at1[i], ei)
			for m: MultiMesh in mms:
				m.set_instance_transform(i, t)
		(mats.call("mat", "beam.down") as ShaderMaterial).set_shader_parameter("k", thrown)
		(mats.call("mat", "mir.hot") as ShaderMaterial).set_shader_parameter("k", thrown)
		var sh := smoothstep(0.80, 1.0, e) if show else 0.0
		shown.visible = sh > 0.002
		shown.light_energy = 7.0 * sh
		var l := z.find_child("OnTheCone", true, false) as Light3D
		if l != null:
			l.light_energy = 2.4 * thrown
		if (host.get("zones") as Dictionary).has("well"):
			((host.get("zones") as Dictionary)["well"] as Node3D).get_meta("noon").call(thrown)
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		set_.call(smoothstep(0.8, 6.0, t) * (1.0 - smoothstep(17.0, 23.0, t)))
		if bool(st["show"]) and not bool(st["told"]) and t > 5.6:
			st["told"] = true
			host.call("sound", "bell", z.transform * Vector3(0, 6, 0), 1.0)
			var sim: Object = host.get("sim")
			if sim != null and sim.has_method("hush"):
				sim.call("hush", 5.0)
			host.call("toast", "They have found me", "Every mirror on the roof, all at once. Behind me, on every floor, whatever was moving has stopped. Under the cloud a city is looking up at a mask.", 10.0)
		if t > 23.5:
			st["t"] = -1.0
			set_.call(0.0)
			if bool(st["show"]):
				host.call("toast", "That was all of it", "The light has gone back down the well. Nobody will ask who it was. By tonight it will lie on my desk: “an Elder, seen standing”. I shall pass it.", 9.0)
			else:
				host.call("toast", "It is noon again", "Two of the gardeners have turned it back between them. They did not look at me, either of them.", 8.0))
	var be_seen := func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			return true
		if not bool(host.call("has", "mask")):
			host.call("toast", "Nothing turns", "Somebody is expected here at noon today, and is expected to have a face of porcelain. I was taken for one of the gardeners.", 8.0)
			return true
		st["t"] = 0.0
		st["show"] = true
		st["told"] = false
		host.call("set_flag", "seen", true)
		host.call("sound", "choir", z.transform * Vector3(20, 6, 40), 1.0)
		host.call("toast", "The last of the white stone", "It is noon, on the shortest day. A long way behind me something heavy has begun to turn.", 6.0)
		return true
	z.set_meta("show", be_seen)
	z.call("use", Vector3(0, 1.0, WZ + 0.9), "Stand where it ends", be_seen, {"sub": "It has gone on for as long as anyone can walk on it, and stops", "reach": 2.2, "until": func() -> bool: return float(st["t"]) >= 0.0})
	var turn := func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			return true
		st["t"] = 0.0
		st["show"] = false
		host.call("set_flag", "sunfall_turned", true)
		host.call("sound", "choir", z.transform * Vector3(0, 6, 40), 1.0)
		host.call("toast", "I put my weight on the wheel", "Twenty-four mirrors look away. Two hundred and ten metres down, a square full of people looks up.", 9.0)
		return true
	z.set_meta("ring", turn)
	z.call("use", Vector3(0.0, 1.0, 33.6), "Look into the mirror", func(_c: Dictionary) -> bool:
		host.call("toast", "One of a hundred and sixty-eight", "Down to be cleaned. There is all the sky in it, and somebody in a hood leaning over the edge. Whoever has polished it left one print of a thumb, where it does not count.", 9.0)
		return true, {"sub": "It has been taken down, and will be put back before noon", "reach": 2.3})
	z.call("use", WHEEL + Vector3(0, 1.1, -1.5), "Turn the wheel", turn, {"sub": "Every mirror in the choir is on it. One hand is enough", "reach": 2.8, "until": func() -> bool: return float(st["t"]) >= 0.0})
	z.call("use", Vector3(-15.0, 1.1, -47.0), "Read the table", func(_c: Dictionary) -> bool:
		host.call("toast", "What can be seen from here", "The six Ministries, by their spires; the mountains, by number. The bronze is worn in one place only: under the cloud, where the city is. So they do look.", 10.0)
		return true, {"sub": "Bronze, a hand high, and warm on the side toward the sun", "reach": 2.6})
	for s: float in [-1.0, 1.0]:
		z.call("use", Vector3(s * 5.6, 1.5, NZ + 1.4), "Look through the ancestor's eyes", func(_c: Dictionary) -> bool:
			host.call("toast", "I put my face to the bronze", "The eyes are shut. That, it seems, is the view.", 7.0)
			return true, {"sub": "It has been set at exactly my height. It is always exactly one's height", "reach": 1.9})
	z.call("use", fr(3) * Vector3(0.0, 1.0, -29.4), "Take a leaf of the tea", func(_c: Dictionary) -> bool:
		host.call("set_flag", "tea_leaf", true)
		host.call("toast", "Cold, and then bitter", "It is weighed every spring to the gram. Somebody will be asked about this, and I know who does the asking.", 7.0)
		return true, {"sub": "The Administration's own", "reach": 2.2})
	z.call("use", fr(TEA_F) * Vector3(TEA.x + 0.42, 0.45, -TEA.y), "Leave mine beside it", func(_c: Dictionary) -> bool:
		var q: Node3D = Goods.model("sanctum_bird")      # (it is not a petition any more)
		for g: Node in q.get_children():
			(g as GeometryInstance3D).layers = z.call("layers")
		q.transform = fr(TEA_F) * Transform3D(Basis(Vector3.UP, 1.9) * Basis(Vector3.BACK, -0.16), Vector3(TEA.x, 0.0, -TEA.y) + MINE)
		z.add_child(q)
		host.call("hand_over", "petition")
		host.call("sound", "paper", (z as Node3D).transform * q.position, 0.5)
		host.call("toast", "I folded it", "I do not fold well. It has one wing higher than the other. I put it under the foot of the pot, next to the one that was answered, and came away before I could see whether anybody would take it.", 11.0)
		return true, {"sub": "The petition I have carried for twenty-five years", "reach": 2.3, "until": func() -> bool: return not host.call("carries", "petition")})
	z.call("use", fr(TEA_F) * Vector3(TEA.x, 0.45, -TEA.y), "Unfold the bird", func(_c: Dictionary) -> bool:
		host.call("set_flag", "bird_read", true)
		host.call("toast", "“May those who grow the tea drink it?”", "Eleven seals, one of them mine, and no answer in any. Underneath, in a round hand, each letter standing by itself: yes. I know now where I have seen that hand before. It is on sheet nine." + (" Nine over the window, one on the chair, and this. I have been carrying a number about with me since the Register, and it has come out." if host.call("has", "birds") and host.call("has", "bird_chair") else ""), 11.0)
		return true, {"sub": "It is under the foot of the pot, where the wind cannot have it", "reach": 2.3})
	var az := float(c["away"]) - deg_to_rad(7.5)
	var turning := func() -> bool: return float(st["t"]) >= 0.0      # (the choir is looking elsewhere)
	z.call("use", Vector3(cos(az), 0.0, sin(az)) * 50.6 + Vector3(0, 1.4, 0), "Look into the mirrors", func(_c: Dictionary) -> bool:
		host.call("toast", "Sky, seven times over", "Each piece is a different blue. It is set to look at the sun and at the crown, and at nothing lower: one would have to be carried up here on somebody's shoulders.", 10.0)
		return true, {"sub": "Seven mirrors in one frame, each trimmed by hand", "reach": 3.0, "until": turning})
	for a: float in [-PI / 3.0, PI]:
		var out := Vector3(cos(a), 0.0, sin(a))
		z.call("lean", out * 25.2 + Vector3(0, 1.0, 0), out * 24.2 + Vector3(0, 1.75, 0), out * 2.9 + Vector3(0, -34.0, 0), "Look down", "Lean out over the rail",
			"Two hundred and ten metres", "Six rings of alabaster leaf, and at the bottom of them a coin of light with people on it. None of them is looking up. It would be like looking at the sun.")
	# the head of the terrace's stair, and the back of the mirror that stands there
	z.call("use", Vector3(cos(c["away"]), 0.0, sin(c["away"])) * (R2 - 0.05) + Vector3(0, TER + 1.2, 0), "Lay a hand on its back", func(_c: Dictionary) -> bool:
		host.call("toast", "Cold", "The other side of it is holding the sun. Through the bronze comes a slow ticking, as of a ship at anchor: the metal, growing on one side and not on the other.", 11.0)
		return true, {"sub": "From up here one sees the whole choir from behind", "reach": 2.4, "until": turning})
