extends RefCounted
## THE ROOM OF WHAT WAS GIVEN (2026-12-28). *Eighteen kings heard of a man who will not stand if he can sit, and had the same idea.* So it is made as one makes a box for presents:
## cinnabar lacquer within, black lacquer for the lid, and a gilt edge wherever the two meet. In gold dust on the red are the roads by which the chairs have come, each going up from
## behind its own chair and over seven ranges of mountains. The lid is polished until the room hangs from it, and so there are twice as many chairs in it, and still nobody. In the middle
## the lid has a hole, and on the roof over it a mirror of bronze that throws the sun straight down: on a milking stool.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Thrones := preload("res://citadel/cd_thrones.gd")
const Twin := preload("res://citadel/cd_twin.gd")
const H := 5.0
const FOOT := 0.50               # so high is the black at the bottom
const EYE := 0.62
const HIGH := 14.0               # from here the mirror's sun comes (it stands on the roof: cd_shell_palace.gd _cups)
const DAY := Color(1.0, 0.965, 0.90)
const BOUNCE := Color(1.0, 0.97, 0.93)
const WARM := Color(1.0, 0.77, 0.49)
const KINGS := 18
const TRAY := 0.14
## who sent it (cd_thrones.gd), what its note is called, what its carpet is of
const CHAIRS := [
	["voth", "voth_court_sun_throne", "rd.plum"], ["iziz", "iziz_vassal_governor_throne", "ab.gold"], ["riders", "br_court_quetzal_council_throne", "kl.awayo"], ["kimr", "kimr_court_hawrog_skull_throne", "kl.hen"],
	["korona", "korona_court_tepui_whistle_throne", "ab.green"], ["tabisti", "tabisti_court_ahedman_throne_divan", "rd.madder"], ["ria", "ria_sovereign_throne", "rd.sea"], ["giants", "vrivolci_hero_council_throne", "kl.brown"],
	[], ["", "", "kl.cold"], ["mepe", "dv_throne_mepe", "ab.red"], ["sheet", "", "kl.hen"], ["coyote", "coyote_court_runnerbird_throne_bench", "kl.sadu"], ["guari", "guari_court_bench_throne", "kl.awayo"],
	["hykkousoi", "hykkousoi_court_nacre_throne", "rd.plum"], ["yuni", "yuni_court_hyperboloid_throne", "ab.blue"], ["yonni", "yonni_court_twin_throne", "ab.gold"], ["islander", "islander_buffalo_horn_chief_stool", "rd.sea"]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## where the j-th stands: [the middle of its tray, which way it lies from the stool, how far, how wide its tray is]
static func place(m: Vector2, j: int) -> Array:
	var a := PI * 0.5 + TAU * (j + 0.5) / KINGS
	var d := v2(cos(a), sin(a))
	var e := pow(pow(absf(d.x) / 6.1, 4.0) + pow(absf(d.y) / 7.5, 4.0), -0.25)
	if j == 9:      # (beside the door, for the way in has to stay free: the tray without a chair)
		d = v2(2.15, -7.25)
		e = d.length()
		d /= e
	return [m + d * e, d, e, 0.95 if j != 9 else 0.74]


## how far one has gone round the room to the right, at a point of its walls: from the north-western corner
static func round_(b: Rect2, q: Vector2) -> float:
	if q.y < b.position.y + 0.01:
		return q.x - b.position.x
	if q.x > b.end.x - 0.01:
		return b.size.x + q.y - b.position.y
	if q.y > b.end.y - 0.01:
		return b.size.x + b.size.y + b.end.x - q.x
	return 2.0 * b.size.x + b.size.y + b.end.y - q.y


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "cups.given")
	var m: Vector2 = r["c"]
	var b := Rect2((r["poly"] as PackedVector2Array)[0], Vector2.ZERO)
	for q in (r["poly"] as PackedVector2Array):
		b = b.expand(q)
	var each: Array = []
	var long := 2.0 * (b.size.x + b.size.y)
	var roads := PackedFloat32Array()
	for j in KINGS:
		var d: Vector2 = place(m, j)[1]
		var t := minf(b.size.x * 0.5 / maxf(absf(d.x), 1e-4), b.size.y * 0.5 / maxf(absf(d.y), 1e-4))
		roads.append(round_(b, m + d * t))
	# (a wall's stuff counts in the zone's metres along it: each has its own beginning)
	for q: Array in [[0, -b.position.x], [1, b.size.x - b.position.y], [2, b.size.x + b.size.y + b.end.x], [3, 2.0 * b.size.x + b.size.y + b.end.y]]:
		var nm := "makie.%d" % int(q[0])
		z.mats.call("like", nm, "makie", {"start": q[1], "round_": long, "foot": FOOT + 0.03})
		var sm: ShaderMaterial = z.mats.mat(nm)
		sm.set_shader_parameter("road", roads)
		sm.set_shader_parameter("roads", KINGS)
		each.append({"makie": nm})
	r = Rooms.dress(z, "cups.given", {"wall_h": H, "bands": [[0.0, FOOT, "lacq.k", 0.012], [FOOT, FOOT + 0.028, "gilt.2", 0.018], [FOOT + 0.028, 99.0, "makie"]], "each": each,
		"door": {"h": {"orders": [[0.030, -0.030, "gilt.2"], [0.16, 0.05, "lacq.k"], [0.022, 0.07, "gilt.2"]], "rev": "lacq.k"}}, "wall": []})
	_edges(k, r["poly"])
	_floor(k, r["poly"], m)
	_lid(z, k, r["poly"], m)
	for j in KINGS:
		if not (CHAIRS[j] as Array).is_empty():
			_given(z, k, m, j)
	_stool(z, k, m)
	z.thing({"id": "cups.box", "p": Vector3(4.55, 1.7, b.position.y + 0.1), "kind": "look", "reach": 3.0})
	# by day the sun from the roof, on one spot, and what comes back from it; the sky through the eye. By night an oil cup before every other chair
	z.spot(Vector3(m.x, HIGH, m.y), Vector3(m.x, 0.0, m.y), DAY, 4.4, 30.0, 2.9, {"role": "day", "shadow": true, "size": 0.0, "att": 0.0, "edge": 0.03, "fog": 1.6, "spec": 0.0, "name": "Helio", "gi": 1.0})
	z.omni(Vector3(m.x, 1.75, m.y), BOUNCE, 1.9, 12.0, {"role": "day", "shadow": true, "size": 0.30, "att": 0.9, "spec": 0.0, "gi": 0.6, "fog": 0.0, "name": "FromBelow"})
	z.area(Vector3(m.x, H - 0.02, m.y), Vector3.DOWN, 1.05, 1.05, Color(0.84, 0.92, 1.0), 2.4, 13.0, {"role": "day", "shadow": false, "spec": 0.0, "name": "EyeSky"})
	z.probe(Rooms.p3(r, 0, 2.3, 0), Vector3(b.size.x + 0.3, 5.2, b.size.y + 0.3), {"box": true, "interior": true, "off": Vector3(0, -0.5, 0)})


## the gilt edges: under the lid, down the corners, and the fittings that hold a box together
static func _edges(k: Cd, poly: PackedVector2Array) -> void:
	k.sweep("gilt.2", poly, PackedVector2Array([v2(0.0, -0.150), v2(0.016, -0.144), v2(0.020, -0.120), v2(0.012, -0.108), v2(0.016, -0.060), v2(0.034, -0.048), v2(0.040, -0.020), v2(0.040, 0.0)]), H, {"closed": true})
	for j in 4:
		var a := poly[j]
		var c := poly[(j + 1) % 4]
		var fr := Cd.wall_frame(a, c, (poly[0] + poly[2]) * 0.5, 0.0)
		var L := a.distance_to(c)
		k.push(fr)
		for s in 2:
			var x := 0.0 if s == 0 else L
			var w := 1.0 if s == 0 else -1.0
			k.bx("gilt.2", minf(x, x + w * 0.050), FOOT, 0.0, maxf(x, x + w * 0.050), H - 0.14, 0.010, 0.002, "n")
			for y: float in [FOOT + 0.03, 2.60, H - 0.15]:
				var up := 1.0 if y < 2.0 else -1.0
				var l := PackedVector2Array()
				if y > 2.0 and y < 3.0:
					for q: Array in [[0.0, -0.20], [0.05, -0.20], [0.075, -0.11], [0.20, -0.085], [0.27, -0.03], [0.34, 0.0], [0.27, 0.03], [0.20, 0.085], [0.075, 0.11], [0.05, 0.20], [0.0, 0.20]]:
						l.append(v2(x + w * float(q[0]), y + float(q[1])))
				else:
					for q: Array in [[0.0, 0.0], [0.34, 0.0], [0.41, 0.045], [0.33, 0.085], [0.20, 0.105], [0.105, 0.20], [0.085, 0.33], [0.045, 0.41], [0.0, 0.34]]:
						l.append(v2(x + w * float(q[0]), y + up * float(q[1])))
				k.plate("gbeat", l, 0.0125)
				var rim := PackedVector3Array()
				for q in l:
					rim.append(Vector3(q.x, q.y, 0.0125))
				k.tube("gilt.2", rim, 0.0045, 5)
				for q: Array in [[0.055, 0.09], [0.09, 0.05], [0.24, 0.045], [0.045, 0.24]]:
					var c0 := v2(x + w * float(q[0]), y + up * float(q[1])) if y < 2.0 or y > 3.0 else v2(x + w * float(q[0]), y + (float(q[1]) - 0.05) * 0.8)
					k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(c0.x, c0.y, 0.012)))
					k.lathe("gilt.2", PackedVector2Array([v2(0.011, 0.0), v2(0.009, 0.006), v2(0.0, 0.009)]), 10)
					k.pop()
		k.pop()


## honey-coloured stone and grey, in rings and rays about the stool, every slab whole and with its own cloud in it
static func _floor(k: Cd, poly: PackedVector2Array, m: Vector2) -> void:
	k.flat("giv.j", poly, -0.012, true)
	k.sol_floor(poly, 0.0, 0.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5907
	k.flat("giv.p", Cd.ring(48, 0.945, m), 0.0, true)
	var inn := Cd.inset(poly, 0.002)
	var a := 0.95
	var i := 0
	while a < 12.3:
		var b: float = a + [0.86, 0.94, 0.80, 0.98][i % 4]
		var n := roundi(TAU * (a + b) * 0.5 / (1.18 if i % 4 != 1 else 0.82))
		var from := rng.randf() * TAU
		for j in n:
			var a0 := from + TAU * j / n
			var a1 := from + TAU * (j + 1) / n
			var gap := 0.0026
			var l := PackedVector2Array()
			var seg := maxi(2, ceili((a1 - a0) / 0.10))
			for q in seg + 1:
				var t := lerpf(a0 + gap / b, a1 - gap / b, float(q) / seg)
				l.append(m + v2(cos(t), sin(t)) * (b - gap))
			for q in seg + 1:
				var t := lerpf(a1 - gap / a, a0 + gap / a, float(q) / seg)
				l.append(m + v2(cos(t), sin(t)) * (a + gap))
			var key: String = "giv.g" if i % 4 == 1 else ["giv.h0", "giv.h1", "giv.h0", "giv.h2"][rng.randi() % 4]
			var uo := v2(rng.randf(), rng.randf()) * 7.0
			for part: PackedVector2Array in Geometry2D.intersect_polygons(l, inn):
				if absf(Cd.area2(part)) > 0.0008:
					k.flat(key, part, 0.0, true, uo)
		a = b
		i += 1


## the lid, its hole with a gilt ring, and the shaft that goes up from it
static func _lid(z: Node3D, k: Cd, poly: PackedVector2Array, m: Vector2) -> void:
	Twin.lid(z, "Lid", "lacq.k", Rooms.cut(poly, [Cd.ring(40, EYE, m)]), poly, H, ["cups"])
	k.push(Transform3D(Basis.IDENTITY, Vector3(m.x, 0, m.y)))
	k.lathe("gilt.2", PackedVector2Array([v2(EYE + 0.11, H + 0.002), v2(EYE + 0.105, H - 0.012), v2(EYE + 0.080, H - 0.022), v2(EYE + 0.055, H - 0.016), v2(EYE + 0.030, H - 0.030), v2(EYE, H - 0.022), v2(EYE - 0.006, H + 0.01)]), 48)
	k.lathe("leafg.t", PackedVector2Array([v2(EYE, H), v2(EYE, H + 1.0)]), 40, 0.0, TAU, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, H + 0.98, 0)))
	k.plate("gl.frost", Cd.ring(40, EYE + 0.02), 0.0)
	k.pop()
	k.pop()
	for q: PackedVector2Array in Rooms.cut(Cd.inset(poly, -0.52), [Cd.ring(20, EYE + 0.12, m)]):
		(z.sh as Cd).flat("shade", q, H + 0.10, true)


static func _given(z: Node3D, k: Cd, m: Vector2, j: int) -> void:
	var it: Array = CHAIRS[j]
	var q := place(m, j)
	var p: Vector2 = q[0]
	var d: Vector2 = q[1]
	var e: float = q[2]
	var w: float = q[3]
	if j == 1:      # (somebody here can read furniture)
		e += 0.24
		p += d * 0.24
	var yaw := atan2(-d.x, -d.y)
	k.push(Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)), Vector3(m.x, 0, m.y)))      # (+z runs from the stool to the wall)
	var deep := 0.85 if w > 0.9 else 0.70
	var far := e - deep - 0.012
	k.put(Parts.rug(k, it[2], 0.58, far - 2.0, "wo.#1c1512", "wo.#8f8468"), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, (far + 2.0) * 0.5)))
	# a tray of black lacquer with a gilt edge, and in the edge a pin for every king up to this one
	k.bx("lacq.k", -w, 0.0, e - deep, w, TRAY - 0.012, e + deep, 0.006, "b")
	k.bx("lacq.k", -w + 0.012, TRAY - 0.012, e - deep + 0.012, w - 0.012, TRAY, e + deep - 0.012, 0.002, "b")
	k.sweep("gilt.2", PackedVector2Array([v2(-w, e - deep), v2(w, e - deep), v2(w, e + deep), v2(-w, e + deep)]), PackedVector2Array([v2(0.0, -0.022), v2(0.004, -0.018), v2(0.004, -0.004), v2(0.0, 0.0)]), TRAY - 0.004, {"closed": true})
	for i in j + 1:
		var c := i % 6
		var row := i / 6
		var n := mini(6, j + 1 - row * 6)
		k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(((c - (n - 1) * 0.5) * 0.034), 0.092 - 0.028 * row, e - deep)))
		k.lathe("gilt.2", PackedVector2Array([v2(0.0065, 0.0), v2(0.0050, 0.0042), v2(0.0, 0.0058)]), 8)
		k.pop()
	k.sol_box(-w, 0.0, e - deep, w, TRAY if w < 0.9 else 1.1, e + deep)
	if j != 9:      # an oil cup on the corner of the tray
		var c := Vector3(0.66 * w, TRAY + 0.112, e - deep + 0.10)
		k.lathe_at("bron", v2(c.x, c.z), PackedVector2Array([v2(0.044, TRAY), v2(0.040, TRAY + 0.006), v2(0.012, TRAY + 0.014), v2(0.0, TRAY + 0.016)]), 14)
		Parts.oil_cup(k, c, 1.0)
		var at := (k.xf as Transform3D) * (c + Vector3(0, 0.10, -0.06))
		z.omni(at, WARM, 1.15, 4.4, {"role": "eve", "by": 0.0, "gi": 0.7, "fog": 0.0, "spec": 0.0, "att": 1.0})
	k.pop()
	if str(it[0]) == "":
		return
	k.put(Thrones.throne(k, it[0]), Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, TRAY, p.y)))
	if str(it[0]) == "sheet":
		z.thing({"id": "cups.sheet", "p": Vector3(p.x, 1.2, p.y), "kind": "look"})
	else:
		z.thing({"id": "cups.chair." + str(it[1]), "p": Vector3(p.x, 1.0, p.y), "kind": "look", "reach": 2.2})


## and what they all look at
static func _stool(z: Node3D, k: Cd, m: Vector2) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(m.x, 0, m.y)))
	k.lathe("scrub", PackedVector2Array([v2(0.0, 0.33), v2(0.135, 0.33), v2(0.150, 0.340), v2(0.154, 0.356), v2(0.148, 0.370), v2(0.120, 0.374), v2(0.06, 0.366), v2(0.0, 0.363)]), 28)
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("scrub", PackedVector3Array([Vector3(cos(a) * 0.178, 0.0, sin(a) * 0.178), Vector3(cos(a) * 0.080, 0.338, sin(a) * 0.080)]), [0.014, 0.018], 9, true)
	k.pop()
	z.thing({"id": "cups.stool", "p": Vector3(m.x, 0.4, m.y), "kind": "sit"})
