extends RefCounted
## ALONG THE WAY: what stands, hangs, lies, smokes, flies and waits between the bridge and the great door, and what one may do with it. The way itself is ls_avenue.gd's (bridge to
## forecourt) and ls_approach.gd's (stair, threshold, roof); its texts are ls_z_front.gd's.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")
const A := preload("res://longsong/ls_approach.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Valley := preload("res://longsong/ls_valley.gd")
const Script_ := preload("res://krator/kscript_plaques.gd")
const Flora := preload("res://longsong/ls_tree.gd")
const Smoke := preload("res://krator/chimney_smoke.gd")

const Y := -7.5
const DRUM := {"x": 6.42, "z": -189.0, "y": -7.06, "r": 1.10, "h": 3.5}
const LATE := Vector3(5.12, -7.08, -186.0)      # the basket that is let down for whoever comes late
const TRIAL := Vector3(36.0, -7.42, -143.0)     # the arch that was built to see whether it would stand
const LETTERS := Vector2(0.0, -58.4)            # under the long water, at its far end
const MINE := Vector3(3.84, -6.55, -239.6)      # a free place on the coping
const GAP := Vector3(3.84, -6.55, -235.2)       # and one that is kept
const NAILS := [[3.4, 8.6], [-9.2, 7.1], [-17.5, 10.2], [-28.0, 8.0], [-36.4, 6.2], [-47.0, 9.4], [-57.2, 8.2], [16.0, 3.2], [27.5, 8.8], [38.0, 1.4], [52.4, 8.0]]
const HOOKS := 19                               # one to a chapterhouse
const VOTH := 16                                # (this one's heap has not been called for)
const BOWLS := [Vector3(-33.1, 23.24, -2.95), Vector3(33.1, 7.874, -8.95), Vector3(5.6, 0.0, -15.2), Vector3(10.6, 31.0, 11.45)]
const SCALE := Vector3(65.4, 0.0, -2.2)
const POST4 := Vector3(-88.6, 0.0, -37.0)       # the fourth of the posts one strikes
const CLOTHS := [[67.4, -25.3, 0.02], [71.9, -25.2, -0.03], [76.4, -25.4, 0.01], [67.5, -20.1, -0.02], [71.8, -20.3, 0.03], [76.5, -20.2, 0.0]]      # the barley that airs, x z turned
const RINGED := 5                               # (raked round a stone)
const HALF := 3                                 # (somebody is still spreading it)
const FRAMES := [-79.0, 1.05, 9, -27.4, 2.4, 5]      # the paper that dries: x, each, how many; z, each, how many
const BARE := [2, 6]                            # (the frame with nothing on it: its row, its place)
const SHADE := Vector3(-64.4, 0.0, -4.4)        # the walnut where one waits for the lists


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	LsMats.variant(m, "m.wheel", "w.drum", {"tile": Vector2(2.304, 1.20)})
	LsMats.variant(m, "m.wheel", "w.drumn", {"tile": Vector2(2.304, 1.20), "tint": Vector3(0.62, 0.42, 0.26)})
	LsMats.variant(m, "m.bark", "w.mud", {"tint": Vector3(0.30, 0.235, 0.165), "tile": 0.22})
	if not (m.get("added") as Dictionary).has("w.sunk"):
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_sunk.gdshader")
		var t := Script_.order_sign_mat("Now turn round", "")
		s.set_shader_parameter("alb", t.albedo_texture)
		m.call("add", "w.sunk", {"mat": s, "gi": Color(0, 0, 0), "lit": 1.0, "cast": false})
	else:
		LsMats.again(m, "w.sunk")
	for q: Array in [["w.grain", Vector3.ZERO], ["w.grainr", Vector3(float(CLOTHS[RINGED][0]) + 0.35, float(CLOTHS[RINGED][1]) - 0.25, 1.0)]]:
		if (m.get("added") as Dictionary).has(q[0]):
			LsMats.again(m, q[0])
			continue
		var g := ShaderMaterial.new()
		g.shader = load("res://longsong/shaders/ls_grain.gdshader")
		g.set_shader_parameter("ring", q[1])
		m.call("add", q[0], {"mat": g, "gi": Color(0.55, 0.39, 0.19), "lit": 1.0, "cast": false})


static func build(z: Node3D, k: Kit, m: RefCounted) -> void:
	z.set_meta("lines", z.get_meta("lines", {}))
	drums(z, k)
	mine(z, k)
	nest(k)
	late(k)
	air(z)
	letters(k)
	tags(k)
	trial(k)
	fires(z, k)
	cups(z, k)
	nails(k)
	tithe_yard(k)
	airing(z, k)
	press_yard(k)
	shade(k)
	knock(z)
	posts(z, k)
	roof(z, k)
	cloth(z, m)
	drying(z)
	birds(z)


# ------------------------------------------------------------------ THE GATE
## the two great drums: the one at the right hand of whoever comes in, and the one at the right hand of whoever goes out. They were hung in one week
static func drums(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var by: Dictionary = z.get_meta("lines")
	for e: float in [-1.0, 1.0]:
		var old := e < 0.0
		var q := Kit.new()
		var r: float = DRUM["r"]
		var h: float = DRUM["h"]
		q.lathe("w.drum" if old else "w.drumn", PackedVector2Array([V(r, 0.55), V(r, 2.95)]), 64)
		for y: float in [0.13, 2.99]:
			q.lathe("m.glyphs", PackedVector2Array([V(r + 0.012, y), V(r + 0.012, y + 0.38)]), 64)
		for y: float in [0.10, 0.54, 2.96, 3.40]:
			q.lathe("m.gilt" if old else "m.gilt2", PackedVector2Array([V(r, y - 0.05), V(r + 0.055, y - 0.045), V(r + 0.075, y), V(r + 0.055, y + 0.045), V(r, y + 0.05)]), 64)
		q.lathe("m.maho", PackedVector2Array([V(0.0, 0.0), V(0.30, 0.0), V(0.98, 0.04), V(r + 0.02, 0.07)]), 48, 0.0, TAU, true)
		q.lathe("m.gilt" if old else "m.gilt2", PackedVector2Array([V(r + 0.03, h - 0.06), V(r - 0.08, h), V(r - 0.08, h), V(0.72, h + 0.08), V(0.44, h + 0.22), V(0.30, h + 0.40), V(0.30, h + 0.40), V(0.34, h + 0.44), V(0.20, h + 0.52), V(0.13, h + 0.66), V(0.0, h + 0.68)]), 48)
		if old:      # (eight generations of hands)
			q.lathe("m.brassl", PackedVector2Array([V(r + 0.004, 0.86), V(r + 0.013, 0.95), V(r + 0.013, 1.32), V(r + 0.004, 1.42)]), 64)
		for j in 8:
			var a := TAU * j / 8.0
			var u := Vector3(cos(a), 0, sin(a))
			for y: float in [0.80, 1.46]:
				q.tube("m.brz", PackedVector3Array([u * (r - 0.02) + Vector3(0, y, 0), u * (r + 0.17) + Vector3(0, y, 0)]), 0.022, 8, true)
			var g := u * (r + 0.155)
			q.tube("m.brassl" if old else "m.lacr", PackedVector3Array([g + Vector3(0, 0.76, 0), g + Vector3(0, 0.98, 0), g + Vector3(0, 1.13, 0), g + Vector3(0, 1.28, 0), g + Vector3(0, 1.50, 0)]), PackedFloat32Array([0.030, 0.026, 0.017, 0.026, 0.030]) if old else PackedFloat32Array([0.032, 0.032, 0.032, 0.032, 0.032]), 10, true)
		var c := Vector3(float(DRUM["x"]) * e, DRUM["y"], DRUM["z"])
		var nm := "DrumW" if old else "DrumE"
		var n: Node3D = z.call("mover", nm, q, Transform3D(Basis(Vector3.UP, 0.3), c))
		var st := {"a": 0.3, "w": 0.0, "bell": 0}
		z.call("tick", func(dt: float) -> void:
			if float(st["w"]) < 0.002:
				return
			st["w"] = maxf(0.0, float(st["w"]) - dt * (0.035 + 0.075 * float(st["w"])))
			st["a"] = float(st["a"]) - float(st["w"]) * dt
			n.transform.basis = Basis(Vector3.UP, st["a"])
			var b := int(floor(-float(st["a"]) / TAU))
			if b != int(st["bell"]):      # (a peg on its crown, and a bell over it: once a round)
				st["bell"] = b
				host.call("sound", "bell", c + Vector3(0, 4.4, 0), 0.35))
		by[nm] = [nm]
		var sd := "It takes two, or one who is in no hurry" if old else "It goes round at a touch"
		z.call("use", c + Vector3(-e * (r + 0.2), 1.15, 0.0), "Turn the great wheel", func(_c: Dictionary) -> bool:
			st["w"] = minf(1.5, float(st["w"]) + (0.62 if old else 0.95))
			host.call("sound", "wheel", c, 0.8)
			return true, {"id": nm, "name": "The great wheel", "sub": sd, "reach": 2.3, "lines": nm, "box": [c.x - 1.3, c.y, c.z - 1.3, c.x + 1.3, c.y + 2.2, c.z + 1.3]})
		# the bell over it, and what it hangs from
		k.push(k.at(c + Vector3(0, 4.86, 0)))
		k.bx("m.timb", -1.2 if e > 0.0 else -1.6, 0.0, -0.09, 1.6 if e > 0.0 else 1.2, 0.18, 0.09, 0.01, "")
		k.pop()
		k.push(k.at(c + Vector3(-e * 0.62, 4.84, 0)))
		P.bell(k, 0.13, 0.22)
		k.pop()


## on the leaf that has stood open the longest: a nest, and under it a board that somebody has put there
static func nest(k: Kit) -> void:
	k.push(k.at(Vector3(5.70, Y + 3.30, -190.80)))
	k.lathe("w.mud", PackedVector2Array([V(0.0, -0.075), V(0.045, -0.066), V(0.078, -0.035), V(0.092, 0.005), V(0.088, 0.018), V(0.088, 0.018), V(0.074, 0.012), V(0.058, -0.012), V(0.0, -0.020)]), 18)
	for j in 14:
		var a := j * 2.4
		k.tube("m.reed", PackedVector3Array([Vector3(cos(a) * 0.06, 0.004, sin(a) * 0.06), Vector3(cos(a + 0.3) * 0.088, 0.020, sin(a + 0.3) * 0.088), Vector3(cos(a + 0.5) * (0.11 + 0.03 * sin(j * 3.0)), 0.004 - 0.02 * (j % 3), sin(a + 0.5) * 0.12)]), 0.0014, 4)
	k.pop()
	k.bx("m.pale", 5.46, Y + 2.86, -190.86, 5.80, Y + 2.885, -190.52, 0.003, "")
	k.tube("m.iron", PackedVector3Array([Vector3(5.79, Y + 2.72, -190.69), Vector3(5.52, Y + 2.86, -190.69)]), 0.006, 5)
	for j in 9:
		var a := j * 1.9
		k.ball("m.white", Vector3(5.66 + 0.07 * cos(a), Y + 2.886, -190.72 + 0.08 * sin(a * 1.7)), 0.016 + 0.008 * (j % 3), 7, 0.18)


## a chute of boards out of the vault, a line, and a basket on a stone
static func late(k: Kit) -> void:
	k.sb("w.rim", LATE.x - 0.34, Y, LATE.z - 0.42, 5.79, LATE.y, LATE.z + 0.42, 0.04, "b")
	var y0 := 0.35
	for q: Array in [[-0.34, -0.34, -0.29, 0.34], [0.29, -0.34, 0.34, 0.34], [-0.29, -0.34, 0.29, -0.29], [-0.29, 0.29, 0.29, 0.34]]:
		k.bx("m.beamd", LATE.x + float(q[0]), y0, LATE.z + float(q[1]), LATE.x + float(q[2]), 4.6, LATE.z + float(q[3]), 0.0, "t")
	k.flat("o.black", F.box(LATE.x - 0.29, LATE.z - 0.29, LATE.x + 0.29, LATE.z + 0.29), y0 + 0.9, false)
	k.tube("m.rope", PackedVector3Array([Vector3(LATE.x, y0 + 1.0, LATE.z), Vector3(LATE.x, LATE.y + 0.42, LATE.z)]), 0.007, 5)
	for e: float in [-1.0, 1.0]:
		for f: float in [-1.0, 1.0]:
			k.tube("m.rope", PackedVector3Array([Vector3(LATE.x, LATE.y + 0.44, LATE.z), Vector3(LATE.x + 0.17 * e, LATE.y + 0.235, LATE.z + 0.23 * f)]), 0.005, 4)


## in the passage it is as dark as a passage is, and at the end of it the light is: the picture the mirrors have there, and nothing of the sky's own
static func air(z: Node3D) -> void:
	var host: Node = z.get("host")
	var p: ReflectionProbe = z.call("probe", Vector3(0, -2.6, -189.0), Vector3(17.6, 11.4, 16.6), {"ambc": Color(0.90, 0.86, 0.80), "ambe": 0.22, "blend": 1.6, "far": 60.0})
	var last := {"k": -1.0}
	z.call("tick", func(_dt: float) -> void:
		var s: float = snappedf(lerpf(0.012, 0.30, clampf(float(host.get("day_now")) * 0.35 + float(host.get("sun_k")) * 0.65, 0.0, 1.0)), 0.004)
		if s != float(last["k"]):
			last["k"] = s
			p.ambient_color_energy = s)
	z.call("lit", z.call("omni", Vector3(4.7, -4.9, -186.3), Color(1.0, 0.70, 0.40), 1.5, 6.0, {"att": 1.1, "fog": 0.5, "name": "Late"}), "night", 0.10)
	var k: Kit = z.get("k")
	k.put(P.sconce(k, "g.oil"), k.at(Vector3(5.79, -5.10, -186.72), -PI * 0.5))


# ------------------------------------------------------------------ THE BRIDGE
## the stone one has brought: one puts it down where nobody has put one yet
static func mine(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var q := Kit.new()
	q.ball("m.tuff", Vector3(0, 0.022, 0), 0.040, 12, 0.56)
	q.ball("m.white", Vector3(0.004, 0.0225, 0.0), 0.0402, 12, 0.10)
	var n: Node3D = z.call("mover", "Mine", q, Transform3D(Basis(Vector3.UP, 0.7), MINE))
	n.visible = false
	z.call("use", MINE + Vector3(-0.25, 0.25, 0), "Put down the stone from home", func(_c: Dictionary) -> bool:
		if not bool(host.call("hand_over", "pebble")):
			return false
		n.visible = true
		host.call("set_flag", "stone")
		host.call("sound", "stone", MINE, 0.6)
		host.call("toast", "It is one of them now", "The wind has been at the others for longer.", 6.0)
		return true, {"id": "mine", "name": "A free place on the wall", "sub": "Between other people's", "reach": 1.9, "when": func() -> bool: return bool(host.call("carries", "pebble")),
			"box": [MINE.x - 0.16, MINE.y - 0.002, MINE.z - 0.16, MINE.x + 0.16, MINE.y + 0.10, MINE.z + 0.16]})
	# the place that is kept: a red one, a grey one, and a slip under the red one
	k.push(k.at(GAP + Vector3(0.0, 0.0, -0.21), 0.4))
	k.ball("m.sand", Vector3(0, 0.030, 0), 0.062, 11, 0.62)
	k.pop()
	k.push(k.at(GAP + Vector3(0.02, 0.0, 0.23), 1.1))
	k.ball("m.bas", Vector3(0, 0.026, 0), 0.055, 11, 0.60)
	k.pop()
	k.push(k.at(GAP + Vector3(-0.02, 0.004, -0.165), 0.25))
	k.panel("page.f", Vector3(-0.035, 0, 0.055), Vector3(0.035, 0, 0.055), Vector3(0.035, 0, -0.055), Vector3(-0.035, 0, -0.055), Vector3.UP)
	k.pop()


# ------------------------------------------------------------------ THE LONG WATER, THE PEARS, THE SMALL GATE
static func letters(k: Kit) -> void:
	var t := Script_.order_sign_mat("Now turn round", "")
	var sz := t.albedo_texture.get_size()
	var w := 4.6
	var h := w * sz.y / sz.x
	k.push(k.at(Vector3(LETTERS.x, float(A.POOL[3]) + 0.006, LETTERS.y), PI))
	k.panel("w.sunk", Vector3(-w * 0.5, 0, h * 0.5), Vector3(w * 0.5, 0, h * 0.5), Vector3(w * 0.5, 0, -h * 0.5), Vector3(-w * 0.5, 0, -h * 0.5), Vector3.UP)
	k.pop()


## a tag of lead to every trunk
static func tags(k: Kit) -> void:
	var nm := "wy_tag"
	var q := k.part(nm, 26.0)
	q.bx("m.lead", -0.035, -0.026, 0.0, 0.035, 0.026, 0.003, 0.001, "")
	q.tube("m.iron", PackedVector3Array([Vector3(0, 0.020, 0.002), Vector3(0, 0.05, -0.02)]), 0.0012, 4)
	for e: float in [-1.0, 1.0]:
		for r in 2:
			for j in 12:
				var p := pear_at(e, r, j)
				k.put(nm, k.at(p + Vector3(-0.150 * e, 1.02, 0.0), -PI * 0.5 * e))


## where a pear stands (ls_avenue.gd, plant)
static func pear_at(e: float, r: int, j: int) -> Vector3:
	var x: float = ([21.0, 30.0][r] + 0.5 * (F.rnd(j, r + 3) - 0.5)) * e
	var zz := -160.5 + 8.9 * j + 0.6 * (F.rnd(j, r + 9) - 0.5)
	return Vector3(x, Y + 0.06, zz)


## the gate, a third of its size
static func trial(k: Kit) -> void:
	k.push(k.at(TRIAL, 0.22))
	var w := 2.4
	var h := 2.87
	var t := 0.46
	var d := 0.42
	var n := 26
	var a0 := PackedVector3Array()
	var a1 := PackedVector3Array()
	var a2 := PackedVector3Array()
	var a3 := PackedVector3Array()
	for j in n + 1:
		var u := -1.0 + 2.0 * j / n
		var p := V(u * w * 0.5, h * (1.0 - u * u))
		var o := V(u * (w * 0.5 + t), (h + t) * (1.0 - u * u))
		if absf(u) == 1.0:
			p.y = -0.2
			o.y = -0.2
		a0.append(Vector3(p.x, p.y, d))
		a1.append(Vector3(p.x, p.y, -d))
		a2.append(Vector3(o.x, o.y, d))
		a3.append(Vector3(o.x, o.y, -d))
	var a: Array = [a0, a1, a2, a3]
	k.sheet("w.arch", [a[0], a[1]], false, 1.0, true)
	k.sheet("w.arch", [a[2], a[3]], false, 1.0, true)
	k.sheet("w.arch", [a[0], a[2]], false, 1.0, true)
	k.sheet("w.arch", [a[1], a[3]], false, 1.0, true)
	for j in range(0, n, 2):
		k.sol_hull(PackedVector3Array([a[0][j], a[1][j], a[2][j], a[3][j], a[0][j + 2], a[1][j + 2], a[2][j + 2], a[3][j + 2]]))
	# a stone that was left over, and serves
	k.sb("w.rim", 1.95, 0.0, -0.10, 2.85, 0.40, 0.40, 0.05, "b")
	k.pop()


# ------------------------------------------------------------------ THE FORECOURT
## the two fires: smoke, a glow in the mouth, and a twig for whoever wants to have arrived
static func fires(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var rig := Smoke.create_rig(z, "Fires")
	for e: float in [-1.0, 1.0]:
		var c := Vector3(22.0 * e, 0.0, -20.0)
		var pl := Smoke.add_plume(rig, z, c + Vector3(0, 4.25, 0), "hearth", 8.5, 0.24, 2.3, 0.0)
		pl.layers = z.call("layers")
		var mat := pl.material_override as ShaderMaterial
		mat.set_shader_parameter("wind_world", Vector2(0.62, -0.34))
		mat.set_shader_parameter("smoke_day_col", Vector3(0.80, 0.80, 0.79))
		var st := {"puff": 0.0, "t": 3.0 * e}
		var glow: OmniLight3D = z.call("omni", c + Vector3(0, 1.10, -1.75), Color(1.0, 0.50, 0.20), 0.9, 4.2, {"att": 1.3, "fog": 0.4, "name": "Fire"})
		z.call("tick", func(dt: float) -> void:
			st["t"] = float(st["t"]) + dt
			st["puff"] = maxf(0.0, float(st["puff"]) - dt / 26.0)
			var t: float = st["t"]
			var u: float = smoothstep(0.0, 0.25, st["puff"])
			mat.set_shader_parameter("activity", clampf(0.52 + 0.08 * sin(t * 0.21) + 0.40 * u, 0.0, 1.0))
			mat.set_shader_parameter("night_k", 1.0 - float(host.get("day_now")))
			glow.light_energy = (0.75 + 0.9 * u) * (0.86 + 0.10 * sin(t * 7.3) + 0.08 * sin(t * 12.7 + 1.0)))
		z.call("use", c + Vector3(0, 1.15, -1.75), "Put a twig on the fire", func(_c: Dictionary) -> bool:
			st["puff"] = 1.0
			host.call("sound", "wood", c, 0.6)
			if not bool(host.call("has", "arrived")):
				host.call("set_flag", "arrived")
				host.call("toast", "Juniper", "It catches at once. Whoever has put a twig on is said to have arrived.", 7.0)
			return true, {"id": "fire%d" % int(e), "name": "A fire of juniper", "sub": "It has not been out", "reach": 2.2, "box": [c.x - 0.64, 0.72, -21.98, c.x + 0.64, 1.70, -21.05]})
	# the ring for a horse, and what the ring has done
	k.push(k.at(Vector3(9.905, 0.40, -24.45), PI * 0.5))
	k.lathe_z("m.iron", Vector3(0, 0.045, 0.0), 0.030, 0.03, 12)
	var p := PackedVector3Array()
	for j in 19:
		var a := TAU * j / 18.0
		p.append(Vector3(0.082 * sin(a), 0.045 - 0.082 - 0.082 * cos(a) + 0.082, 0.022))
	k.tube("m.iron", p, 0.009, 7)
	var g0 := PackedVector3Array()
	var g1 := PackedVector3Array()
	for j in 15:
		var a := lerpf(-1.9, 1.9, j / 14.0)
		g0.append(Vector3(0.070 * sin(a), 0.045 - 0.070 * cos(a), 0.0025))
		g1.append(Vector3(0.108 * sin(a), 0.045 - 0.108 * cos(a), 0.0025))
	k.sheet("m.bas", [g0, g1], false, 1.0, true)
	k.pop()


## at every bowl a cup on a chain. One of them has a dent
static func cups(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	for j in BOWLS.size():
		var c: Vector3 = BOWLS[j]
		var a := 0.9 if j != 2 else 2.4
		k.push(k.at(c + Vector3(cos(a) * 0.66, 0.735, sin(a) * 0.66), -a))
		var r := 0.043
		if j == 0:      # (it has been down the stair)
			k.push(Transform3D(Basis(Vector3.RIGHT, 0.20).scaled(Vector3(1.0, 0.86, 0.80)), Vector3.ZERO))
		k.lathe("m.brz2", PackedVector2Array([V(0.0, 0.0), V(0.020, 0.0), V(0.024, 0.006), V(0.037, 0.022), V(r, 0.055), V(r, 0.055), V(r - 0.004, 0.055), V(0.031, 0.022), V(0.0, 0.010)]), 18)
		if j == 0:
			k.pop()
		for i in 9:
			var u := i / 8.0
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * (i % 2)), Vector3(0.045 + 0.05 * sin(PI * u), 0.030 - 0.40 * u, 0.0)))
			k.tube("m.brz", PackedVector3Array([Vector3(-0.008, 0.018, 0), Vector3(0.008, 0.018, 0), Vector3(0.008, -0.018, 0), Vector3(-0.008, -0.018, 0), Vector3(-0.008, 0.018, 0)]), 0.0024, 4)
			k.pop()
		k.pop()
		z.call("use", c + Vector3(0, 0.9, 0), "Drink", func(_c: Dictionary) -> bool:
			host.call("sound", "water", c, 0.5)
			host.call("toast", "Cold", ["It tastes of slate.", "It tastes of tin, a little.", "It tastes of slate, and of the hand before.", "It tastes of nothing at all, which is said to be the roof."][j], 5.0)
			return true, {"id": "drink%d" % j, "name": "A bowl with a cup", "sub": "It runs over, day and night", "reach": 1.7, "box": [c.x - 0.72, c.y, c.z - 0.72, c.x + 0.72, c.y + 0.80, c.z + 0.72]})


## eleven nails of brass, let into the terrace
static func nails(k: Kit) -> void:
	for q: Array in NAILS:
		k.lathe_at("m.brass", V(q[0], q[1]), PackedVector2Array([V(0.034, 31.0), V(0.032, 31.005), V(0.020, 31.008), V(0.0, 31.009)]), 16)


# ------------------------------------------------------------------ THE YARDS
static func sack(k: Kit, key := "c.wool") -> String:
	var nm := "wy_sack_%s" % key.replace(".", "")
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 90.0)
	var rows: Array = []
	for r in 11:
		var u := -1.0 + r / 5.0
		var s := pow(1.0 - pow(absf(u), 3.2), 0.5)
		var hh := maxf(0.012, 0.118 * s)
		var ww := lerpf(0.150, 0.225, s)
		var row := PackedVector3Array()
		for j in 15:
			var a := TAU * j / 14.0
			row.append(Vector3(u * 0.40 + 0.012 * sin(a * 3.0 + r), 0.105 * lerpf(0.75, 1.0, s) + hh * signf(sin(a)) * pow(absf(sin(a)), 0.7), ww * signf(cos(a)) * pow(absf(cos(a)), 0.8)))
		rows.append(row)
	q.sheet(key, rows, false, 1.0, true)
	for e: float in [-1.0, 1.0]:      # (sewn up at both ends)
		q.tube("m.rope", PackedVector3Array([Vector3(0.40 * e, 0.078, -0.15), Vector3(0.405 * e, 0.080, 0.0), Vector3(0.40 * e, 0.078, 0.15)]), 0.006, 5)
	return nm


## sacks in a heap, laid as a mason lays: every second course the other way
static func heap(k: Kit, p: Vector3, yaw: float, along: int, high: int, key := "c.wool") -> void:
	var nm := sack(k, key)
	var T := Transform3D(Basis(Vector3.UP, yaw), p)
	for h in high:
		var n := along * 2 if h % 2 == 0 else along
		for i in n:
			var o: Transform3D
			if h % 2 == 0:
				o = Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.06 * sin(i * 2.7 + h)), Vector3(0.44 * i + 0.22, 0.205 * h, 0.0))
			else:
				for e: float in [-1.0, 1.0]:
					k.put(nm, T * Transform3D(Basis(Vector3.UP, 0.05 * sin(i * 3.1 + h + e)), Vector3(0.88 * i + 0.44, 0.205 * h, 0.21 * e)))
				continue
			k.put(nm, T * o)
	k.push(T)
	k.sol_box(-0.05, 0.0, -0.44, 0.88 * along + 0.05, 0.205 * high, 0.44)
	k.pop()


## a hand cart with two wheels (part), its shafts to +z
static func cart(k: Kit) -> String:
	var nm := "wy_cart"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 160.0)
	for e: float in [-1.0, 1.0]:
		q.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.68 * e, 0.56, 0)))
		P.wheel(q, 0.56, {"key": "m.timb", "spoke": "m.timb", "hub": "m.iron", "d": 0.045, "rim": 0.09, "n": 10, "both": true, "glass": false, "hubr": 0.16, "lobes": false})
		q.pop()
		q.bx("m.timb", 0.50 * e - 0.035, 0.60, -0.95, 0.50 * e + 0.035, 0.68, 1.00, 0.006, "")
		q.tube("m.timb", PackedVector3Array([Vector3(0.50 * e, 0.64, 0.92), Vector3(0.42 * e, 0.72, 1.55), Vector3(0.30 * e, 0.84, 2.15)]), PackedFloat32Array([0.036, 0.030, 0.024]), 8, true)
		for zz: float in [-0.80, 0.0, 0.80]:
			q.bx("m.timb", 0.55 * e - 0.02, 0.66, zz - 0.02, 0.55 * e + 0.02, 1.02, zz + 0.02, 0.004, "")
		q.bx("m.plank", 0.56 * e - 0.012, 0.88, -0.90, 0.56 * e + 0.012, 1.00, 0.90, 0.003, "")
	for j in 6:
		q.bx("m.plank", -0.53 + 0.177 * j, 0.68, -0.90, -0.53 + 0.177 * (j + 1) - 0.007, 0.705, 0.90, 0.003, "")
	q.bx("m.timb", -0.60, 0.68, -0.95, 0.60, 1.02, -0.91, 0.004, "")
	q.tube("m.iron", PackedVector3Array([Vector3(-0.76, 0.56, 0), Vector3(0.76, 0.56, 0)]), 0.024, 8, true)
	q.tube("m.timb", PackedVector3Array([Vector3(-0.33, 0.84, 2.10), Vector3(0.33, 0.84, 2.10)]), 0.022, 8, true)
	q.tube("m.timb", PackedVector3Array([Vector3(0.0, 0.66, 0.98), Vector3(0.0, 0.0, 1.12)]), 0.026, 6, true)
	return nm


## what one runs into where a cart stands: its wheels and its shafts
static func _cart_firm(k: Kit, p: Vector3, yaw: float) -> void:
	k.sol_hull(_turned(PackedVector2Array([V(-0.76, -0.95), V(0.76, -0.95), V(0.76, 0.6), V(0.36, 2.2), V(-0.36, 2.2), V(-0.76, 0.6)]), p, yaw, 1.05))


## a waggon with four wheels (part), its pole to +z, for two oxen and a long road
static func waggon(k: Kit) -> String:
	var nm := "wy_waggon"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 220.0)
	for w: Array in [[-1.05, 0.62], [1.15, 0.48]]:
		for e: float in [-1.0, 1.0]:
			q.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.86 * e, w[1], w[0])))
			P.wheel(q, w[1], {"key": "m.timb", "spoke": "m.timb", "hub": "m.iron", "d": 0.055, "rim": 0.10, "n": 12, "both": true, "glass": false, "hubr": 0.17, "lobes": false})
			q.pop()
		q.tube("m.iron", PackedVector3Array([Vector3(-0.96, w[1], w[0]), Vector3(0.96, w[1], w[0])]), 0.03, 8, true)
		q.bx("m.timb", -0.62, float(w[1]) - 0.06, float(w[0]) - 0.08, 0.62, 0.80, float(w[0]) + 0.08, 0.01, "")
	for j in 8:
		q.bx("m.plank", -0.72 + 0.18 * j, 0.80, -1.80, -0.72 + 0.18 * (j + 1) - 0.008, 0.835, 1.80, 0.003, "")
	for e: float in [-1.0, 1.0]:
		q.bx("m.timb", 0.70 * e - 0.04, 0.70, -1.82, 0.70 * e + 0.04, 0.80, 1.82, 0.006, "")
		for j in 6:
			q.bx("m.timb", 0.735 * e - 0.02, 0.78, -1.70 + 0.68 * j - 0.025, 0.735 * e + 0.02, 1.34, -1.70 + 0.68 * j + 0.025, 0.004, "")
		for y: float in [0.94, 1.22]:
			q.bx("m.plank", 0.765 * e - 0.012, y, -1.80, 0.765 * e + 0.012, y + 0.11, 1.80, 0.003, "")
	q.bx("m.plank", -0.76, 0.84, -1.80, 0.76, 1.30, -1.77, 0.003, "")
	q.tube("m.timb", PackedVector3Array([Vector3(0, 0.55, 1.2), Vector3(0, 0.62, 2.4), Vector3(0, 0.80, 4.3)]), PackedFloat32Array([0.055, 0.045, 0.034]), 8, true)
	q.bx("m.timb", -0.75, 0.80, 4.02, 0.75, 0.90, 4.13, 0.02, "")
	return nm


## the east yard: what the valley sends. The signs of those who send it stand over the door, in the order in which they come
static func tithe_yard(k: Kit) -> void:
	var rows := Valley.by_road()
	var yy := 5.10
	var zz := 7.0 - 0.07 * (14.5 - yy) - 0.012
	for j in rows.size():
		var nm := P.sigil(k, int(rows[j]["sign"]), "o.terra", true)
		var x := 80.6 - 1.36 * j      # (read as one reads, from the left: whoever stands before it faces south)
		k.put(nm, Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.07).scaled(Vector3(0.70, 0.70, 0.70)), Vector3(x, yy, zz)))
	# the beam scale: a post, an arm, a board on three chains, a weight that is pushed along
	var c := SCALE
	k.push(k.at(c))
	k.bx("m.grand", -0.38, 0, -0.38, 0.38, 0.22, 0.38, 0.03, "b")
	k.bx("m.timb", -0.10, 0.2, -0.10, 0.10, 3.05, 0.10, 0.012, "b")
	k.bx("m.timb", -0.09, 2.86, -0.09, 0.09, 3.02, 1.20, 0.012, "")
	k.tube("m.timb", PackedVector3Array([Vector3(0, 2.05, 0.06), Vector3(0, 2.88, 0.95)]), 0.045, 8)
	k.tube("m.iron", PackedVector3Array([Vector3(0, 2.88, 1.10), Vector3(0, 2.38, 1.10)]), 0.012, 6)
	k.push(Transform3D(Basis(Vector3.BACK, 0.055), Vector3(0, 2.34, 1.10)))
	k.tube("m.brass2", PackedVector3Array([Vector3(-0.42, 0, 0), Vector3(0.0, 0, 0), Vector3(1.45, 0, 0)]), PackedFloat32Array([0.030, 0.036, 0.020]), 10, true)
	for j in 14:
		k.bx("m.lack", 0.16 + 0.09 * j, 0.022, -0.005, 0.166 + 0.09 * j, 0.040, 0.005, 0.0, "")
	k.tube("m.iron", PackedVector3Array([Vector3(0.86, -0.02, 0), Vector3(0.86, -0.20, 0)]), 0.008, 5)
	k.ball("m.iron", Vector3(0.86, -0.29, 0), 0.10, 14)
	k.lathe_z("m.brassl", Vector3(-0.34, 0.034, 0.0), 0.018, 0.034, 12, true)      # (where a thumb goes)
	k.pop()
	var top := Vector3(-0.41, 2.31, 1.10)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		k.tube("m.iron", PackedVector3Array([top, top + Vector3(cos(a) * 0.42, -1.86, sin(a) * 0.42)]), 0.006, 5)
	k.lathe_at("m.plank", V(top.x, top.z), PackedVector2Array([V(0.0, 0.40), V(0.50, 0.40), V(0.50, 0.40), V(0.50, 0.44), V(0.50, 0.44), V(0.0, 0.44)]), 22)
	k.put(sack(k), k.at(Vector3(top.x, 0.44, top.z), 0.5))
	k.pop()
	k.sol_box(c.x - 0.4, 0, c.z - 0.4, c.x + 0.4, 3.0, c.z + 0.4)
	k.sol_box(c.x - 0.95, 0.0, c.z + 0.6, c.x + 0.12, 0.75, c.z + 1.6)
	# what is waiting for it
	heap(k, Vector3(61.7, 0, -9.0), 0.0, 3, 5)
	heap(k, Vector3(61.9, 0, -11.4), 0.06, 2, 4, "c.white")
	heap(k, Vector3(77.2, 0, 3.6), -0.03, 3, 4)
	k.put(cart(k), k.at(Vector3(67.8, 0, -8.6), 2.2))
	_cart_firm(k, Vector3(67.8, 0, -8.6), 2.2)
	k.push(k.at(Vector3(67.8, 0.705, -8.6), 2.2))
	for q: Array in [[-0.25, 0.0, -0.38, 0.1], [0.24, 0.0, -0.36, -0.1], [0.0, 0.0, 0.40, 1.5], [0.02, 0.205, -0.30, 1.6]]:
		k.put(sack(k), k.at(Vector3(q[0], q[1], q[2]), float(q[3]) + PI * 0.5))
	k.pop()
	k.put(cart(k), k.at(Vector3(80.8, 0, -16.8), -0.5))
	_cart_firm(k, Vector3(80.8, 0, -16.8), -0.5)
	for q: Array in [[79.4, -9.0, 0.34, 0.40], [80.3, -9.5, 0.30, 0.36], [79.8, -8.2, 0.28, 0.44], [80.7, -8.5, 0.34, 0.40], [81.4, -9.2, 0.30, 0.36]]:
		k.put(P.basket(k, q[2], q[3]), k.at(Vector3(q[0], 0, q[1]), float(q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), q[2], q[3])
	for q: Array in [[82.2, -4.6, 0.26, 0.66], [82.4, -3.9, 0.26, 0.66], [81.7, -4.1, 0.22, 0.52], [82.1, -3.2, 0.26, 0.66]]:
		k.put(P.jar(k, q[2], q[3]), k.at(Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), q[2], q[3])
	# a roof along the outer wall, for beasts to stand under, and a trough
	shed(k, 1.0)
	k.bx("w.rim", 82.6, 0, -26.4, 83.3, 0.62, -20.6, 0.03, "bt")
	k.flat("w.still", F.box(82.68, -26.3, 83.22, -20.7), 0.52)
	for q: Array in [[82.6, -26.4, 82.72, -20.6], [83.18, -26.4, 83.3, -20.6], [82.6, -26.4, 83.3, -26.28], [82.6, -20.72, 83.3, -20.6]]:
		k.bx("w.rim", q[0], 0.50, q[1], q[2], 0.63, q[3], 0.01, "b")
	k.sol_box(82.6, 0, -26.4, 83.3, 0.62, -20.6)


## a lean-to along a yard's outer wall
static func shed(k: Kit, e: float) -> void:
	for j in 7:
		var zz := -28.6 + 5.1 * j
		k.bx("m.grand", minf(81.1 * e, 81.5 * e), 0, zz - 0.2, maxf(81.1 * e, 81.5 * e), 0.16, zz + 0.2, 0.02, "b")
		k.bx("m.timb", minf(81.2 * e, 81.4 * e), 0.16, zz - 0.09, maxf(81.2 * e, 81.4 * e), 2.55, zz + 0.09, 0.012, "b")
		k.sol_box(minf(81.15 * e, 81.45 * e), 0, zz - 0.15, maxf(81.15 * e, 81.45 * e), 2.6, zz + 0.15)
		k.tube("m.beam", PackedVector3Array([Vector3(80.8 * e, 2.62, zz), Vector3(83.75 * e, 3.02, zz)]), 0.065, 8, true)
	k.bx("m.timb", minf(81.2 * e, 81.4 * e), 2.44, -29.2, maxf(81.2 * e, 81.4 * e), 2.60, 2.6, 0.012, "")
	for e2: float in [0.0, 1.0]:
		k.quad("m.lead" if e2 > 0.0 else "m.plank", Vector3(80.7 * e, 2.68 + 0.05 * e2, -29.3), Vector3(80.7 * e, 2.68 + 0.05 * e2, 2.7), Vector3(83.8 * e, 3.10 + 0.05 * e2, 2.7), Vector3(83.8 * e, 3.10 + 0.05 * e2, -29.3), Vector3(-0.13 * e, 0.99, 0) * (1.0 if e2 > 0.0 else -1.0))
	k.bx("m.timb", minf(80.66 * e, 80.72 * e), 2.62, -29.3, maxf(80.66 * e, 80.72 * e), 2.75, 2.7, 0.0, "")


## six cloths of barley, a hand's breadth deep, turned with a rake as often as somebody walks past. Seen from the stair they are the left hand's gold, as the paper is the right hand's white
static func airing(z: Node3D, k: Kit) -> void:
	for j in CLOTHS.size():
		var q: Array = CLOTHS[j]
		k.push(k.at(Vector3(q[0], 0.0, q[1]), q[2]))
		var w := 3.7
		var l := 4.4
		var rows: Array = []
		for b in 12:
			var row := PackedVector3Array()
			for a in 10:
				var x := (float(a) / 9.0 - 0.5) * w
				var zz := (float(b) / 11.0 - 0.5) * l
				var rim := a == 0 or a == 9 or b == 0 or b == 11
				row.append(Vector3(x + 0.05 * (F.rnd(a + 20 * j, b) - 0.5), 0.010 + (0.030 * F.rnd(a, b + 9 * j) if rim else 0.0), zz + 0.05 * (F.rnd(b, a + 13 * j) - 0.5)))
			rows.append(row)
		k.sheet("c.wool", rows, false, 1.0, true)
		# the grain itself: thin at its edge, and the edge is nobody's straight line
		var part := 0.52 if j == HALF else 1.0
		var nx := 34
		var nz := int(40 * part)
		var gr: Array = []
		for b in nz + 1:
			var row := PackedVector3Array()
			for a in nx + 1:
				var u := float(a) / nx
				var v := float(b) / nz
				var x := (u - 0.5) * (w - 0.46)
				var zz := -(l - 0.46) * 0.5 + v * (l - 0.46) * part
				var edge := minf(minf(u, 1.0 - u) * (w - 0.46), minf(v, 1.0 - v) * (l - 0.46) * part) - 0.07 * F.rnd(int(a / 3.0) + 50 * j, int(b / 3.0))
				row.append(Vector3(x, 0.004 + 0.046 * smoothstep(-0.02, 0.24, edge) + 0.006 * F.rnd(a + 7 * j, b), zz))
			gr.append(row)
		k.sheet("w.grainr" if j == RINGED else "w.grain", gr, false, 1.0)
		if j == HALF:
			k.lathe_at("w.grain", V(0.25, 1.05), PackedVector2Array([V(0.0, 0.50), V(0.16, 0.44), V(0.42, 0.25), V(0.70, 0.08), V(0.86, 0.01)]), 26)
			k.sol_cyl(Vector3(0.25, 0, 1.05), 0.45, 0.4)
			k.put(sack(k, "c.white"), k.at(Vector3(-1.05, 0.0, 1.30), 0.7))
			k.put(rake(k), Transform3D(Basis(Vector3.UP, 2.2), Vector3(-0.55, 0.060, -0.35)))
		if j == RINGED:
			k.ball("m.gran", Vector3(0.35, 0.055, -0.25), 0.11, 12, 0.62)
		k.pop()
	var host: Node = z.get("host")
	z.call("snare", Vector3(71.9, 0.0, -22.7), Vector3(6.2, 1.2, 4.7), func() -> void:
		host.call("toast", "Round it, please", "Nobody says so. Somebody with a rake waits until the feet are off the cloth, and rakes over them.", 6.0))


## a rake (part): it lies on its back, its teeth up, along +x
static func rake(k: Kit) -> String:
	var nm := "wy_rake"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 60.0)
	q.tube("m.timb", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(1.0, 0.025, 0.01), Vector3(2.05, 0.02, 0)]), PackedFloat32Array([0.017, 0.015, 0.014]), 7, true)
	q.bx("m.timb", -0.035, 0.0, -0.47, 0.035, 0.035, 0.47, 0.006, "")
	for j in 11:
		q.tube("m.timb", PackedVector3Array([Vector3(0, 0.03, -0.425 + 0.085 * j), Vector3(0.01, 0.115, -0.425 + 0.085 * j)]), PackedFloat32Array([0.008, 0.005]), 5, true)
	return nm


## what the presses made in the night, on frames that lean to the sun. They are carried out when it is over the ridge, in before the Dark, out again, and in
static func drying(z: Node3D) -> void:
	var q := Kit.new()
	var nm := "wy_frame"
	for full in 2:
		var p := q.part("%s%d" % [nm, full], 200.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, 0.60), Vector3.ZERO))
		for x: float in [-0.43, 0.39]:
			p.bx("m.timb", x, 0.0, -0.02, x + 0.04, 1.14, 0.02, 0.004, "")
		for y: float in [0.05, 1.08]:
			p.bx("m.timb", -0.39, y, -0.018, 0.39, y + 0.04, 0.018, 0.003, "ew")
		p.quad("c.grey", Vector3(-0.39, 0.09, -0.004), Vector3(0.39, 0.09, -0.004), Vector3(0.39, 1.08, -0.004), Vector3(-0.39, 1.08, -0.004), Vector3(0, 0, -1))
		p.quad("c.grey", Vector3(-0.39, 0.09, 0.004), Vector3(0.39, 0.09, 0.004), Vector3(0.39, 1.08, 0.004), Vector3(-0.39, 1.08, 0.004), Vector3(0, 0, 1))
		if full == 1:
			var leaf := PackedVector3Array()
			for e: Array in [[-1, -1, 1, -1], [1, -1, 1, 1], [1, 1, -1, 1], [-1, 1, -1, -1]]:
				for j in 7:
					var u := j / 7.0
					var r := 0.010 * (F.rnd(j, int(e[0]) * 3 + int(e[1]) + 5) - 0.5)
					leaf.append(Vector3(lerpf(e[0], e[2], u) * 0.345 + r, 0.585 + lerpf(e[1], e[3], u) * 0.445 + r, -0.010 - 0.004 * F.rnd(j, 3)))
			p.face("m.parch", leaf, Vector3(0, 0, -1))
		p.pop()
		p.bx("m.timb", -0.02, 0.0, 0.92, 0.02, 0.045, 0.96, 0.0, "b")
		p.tube("m.timb", PackedVector3Array([Vector3(0, 0.90, 0.625), Vector3(0, 0.02, 0.94)]), 0.014, 6)
	for r in int(FRAMES[5]):
		var zz: float = FRAMES[3] + FRAMES[4] * r
		for j in int(FRAMES[2]):
			var x: float = FRAMES[0] + FRAMES[1] * j
			q.put(nm + ("0" if r == BARE[0] and j == BARE[1] else "1"), q.at(Vector3(x + 0.03 * (F.rnd(j, r) - 0.5), 0, zz + 0.05 * (F.rnd(r, j) - 0.5)), 0.05 * (F.rnd(j + 9, r) - 0.5)))
		q.sol_box(float(FRAMES[0]) - 0.5, 0.0, zz - 0.05, float(FRAMES[0]) + float(FRAMES[1]) * (int(FRAMES[2]) - 1) + 0.5, 0.95, zz + 0.95)
	var n: Node3D = z.call("mover", "Paper", q, Transform3D.IDENTITY, true)
	var host: Node = z.get("host")
	var st := {"on": true}
	z.set_meta("dry", func(_day: int, _hour: float) -> void:
		var on := float(host.get("sun_k")) > 0.10
		if on == bool(st["on"]):
			return
		st["on"] = on
		n.visible = on
		for c in n.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = not on)


## the walnut in the west yard, and the stones round its foot, on which one waits for the lists to be read
static func shade(k: Kit) -> void:
	var nm := Flora.fruit(k, 3, {"name": "wal", "leaf": "l.orchard", "bark": "t.bark", "h": 2.3, "r": 0.27, "limbs": 6, "open": 0.80, "L": 2.2, "depth": 3, "lift": 0.10, "wild": 0.26, "card": [0.95, 1.05], "each": 5, "spurs": 2, "far": 0.0})
	k.put(nm, k.at(SHADE + Vector3(0, 0.05, 0), 0.6))
	k.sol_cyl(SHADE, 0.42, 3.0)
	k.flat("m.turf", _ngon(V(SHADE.x, SHADE.z), 1.05, 20), 0.30)
	for j in 8:
		var a0 := TAU * j / 8.0 + 0.02
		var a1 := TAU * (j + 1) / 8.0 - 0.02
		var c := V(SHADE.x, SHADE.z)
		var poly := PackedVector2Array([c + V(cos(a0), sin(a0)) * 0.98, c + V(cos(a0), sin(a0)) * 1.52, c + V(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5)) * 1.56, c + V(cos(a1), sin(a1)) * 1.52, c + V(cos(a1), sin(a1)) * 0.98])
		k.prism("w.rim", poly, 0.0, 0.44 + 0.012 * F.rnd(j, 5), {})
	k.sol_cyl(SHADE, 1.52, 0.45)


static func _ngon(c: Vector2, r: float, n: int) -> PackedVector2Array:
	var o := PackedVector2Array()
	for j in n:
		o.append(c + V(cos(TAU * j / n), sin(TAU * j / n)) * r)
	return o


## the two doors into the ward are shut from the ward's side
static func knock(z: Node3D) -> void:
	var host: Node = z.get("host")
	for e: float in [-1.0, 1.0]:
		z.call("use", Vector3(39.3 * e, -6.0, -112.0), "Knock", func(_c: Dictionary) -> bool:
			host.call("sound", "knock", Vector3(40.6 * e, -6.2, -112.0), 1.0)
			host.call("toast", "The ward is open", "It is said from the other side, and kindly. It is open from the other side: one goes round by the road.", 7.0)
			return true, {"id": "ward%d" % int(e), "name": "A door into the ward", "sub": "The market is behind it" if e > 0.0 else "The library is behind it", "reach": 2.2, "toward": Vector3(40.75 * e, -6.1, -112.0), "wide": 0.9,
				"box": [minf(40.5 * e, 41.2 * e), -7.5, -113.2, maxf(40.5 * e, 41.2 * e), -4.4, -110.8]})


## the west yard: what the house makes. A hook for every chapterhouse, and under it what goes there with the next carts
static func press_yard(k: Kit) -> void:
	shed(k, -1.0)
	var bale := "wy_bale"
	var q := k.part(bale, 90.0)
	q.bx("c.felt", -0.36, 0.0, -0.25, 0.36, 0.40, 0.25, 0.07, "")
	for x: float in [-0.16, 0.16]:
		q.bx("m.rope", x - 0.012, -0.004, -0.256, x + 0.012, 0.408, 0.256, 0.06, "")
	q.bx("m.rope", -0.366, 0.19, -0.256, 0.366, 0.21, 0.256, 0.06, "tb")
	var tag := "wy_hook"
	q = k.part(tag, 60.0)
	q.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, 0, 0.09), Vector3(0, 0.05, 0.09)]), 0.03, 4), 0.006, 6)
	q.panel("page.f", Vector3(-0.055, -0.20, 0.05), Vector3(0.055, -0.20, 0.05), Vector3(0.055, -0.03, 0.05), Vector3(-0.055, -0.03, 0.05), Vector3.BACK)
	q.tube("m.rope", PackedVector3Array([Vector3(0, 0.01, 0.075), Vector3(0, -0.035, 0.051)]), 0.0015, 4)
	for j in HOOKS:
		var zz := hook_z(j)
		k.put(tag, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-83.72, 1.72, zz)))
		var n := 1 + int(F.rnd(j, 71) * 2.6)
		if j == VOTH:
			n = 0
		for i in n:
			if F.rnd(j, 80 + i) < 0.55:
				k.put(P.crate(k, 0.8, 0.55, 0.5), k.at(Vector3(-83.25, 0.50 * i, zz + 0.05 * (F.rnd(j, i) - 0.5)), PI * 0.5 + 0.08 * (F.rnd(j, i + 4) - 0.5)))
			else:
				k.put(bale, k.at(Vector3(-83.25, 0.50 * i, zz), PI * 0.5 + 0.1 * (F.rnd(j, i + 7) - 0.5)))
		if n > 0:
			k.sol_box(-83.75, 0, zz - 0.45, -82.95, 0.5 * n, zz + 0.45)
	# the seventeenth has been added to at every quarter
	var zz := hook_z(VOTH)
	for q2: Array in [[-83.25, 0.0, -0.40, 0], [-83.25, 0.0, 0.42, 1], [-82.55, 0.0, -0.35, 1], [-82.50, 0.0, 0.45, 0], [-83.25, 0.5, -0.36, 1], [-83.22, 0.5, 0.40, 0], [-82.60, 0.5, 0.02, 1], [-83.25, 1.0, 0.0, 0], [-83.25, 1.5, 0.05, 1], [-81.85, 0.0, 0.1, 0]]:
		if int(q2[3]) == 0:
			k.put(P.crate(k, 0.8, 0.55, 0.5), k.at(Vector3(q2[0], q2[1], zz + float(q2[2])), PI * 0.5 + 0.12 * sin(float(q2[2]) * 9.0)))
		else:
			k.put(bale, k.at(Vector3(q2[0], q2[1], zz + float(q2[2])), PI * 0.5 + 0.12 * sin(float(q2[2]) * 7.0 + 1.0)))
	k.sol_box(-83.75, 0, zz - 0.85, -82.1, 1.5, zz + 0.90)
	k.sol_box(-82.3, 0, zz - 0.35, -81.45, 0.5, zz + 0.55)
	# a waggon half full, and the bench where the lists are read out
	k.put(waggon(k), k.at(Vector3(-66.4, 0, -15.0), 2.72))
	k.sol_hull(_turned(PackedVector2Array([V(-0.95, -1.9), V(0.95, -1.9), V(0.95, 1.9), V(-0.95, 1.9)]), Vector3(-66.4, 0, -15.0), 2.72, 1.3))
	k.sol_hull(_turned(PackedVector2Array([V(-0.14, 1.8), V(0.14, 1.8), V(0.14, 4.1), V(-0.14, 4.1)]), Vector3(-66.4, 0, -15.0), 2.72, 1.0))      # (its pole, and the yoke)
	k.sol_hull(_turned(PackedVector2Array([V(-0.78, 3.96), V(0.78, 3.96), V(0.78, 4.18), V(-0.78, 4.18)]), Vector3(-66.4, 0, -15.0), 2.72, 1.0))
	k.push(k.at(Vector3(-66.4, 0.836, -15.0), 2.72))
	for q2: Array in [[-0.34, 0.0, -1.42, 0.0], [0.36, 0.0, -1.40, 0.05], [-0.34, 0.0, -0.76, 0.0], [0.35, 0.0, -0.72, -0.04], [-0.33, 0.5, -1.38, 0.03], [0.30, 0.0, 0.05, 0.1]]:
		k.put(P.crate(k, 0.66, 0.55, 0.5), k.at(Vector3(q2[0], q2[1], q2[2]), q2[3]))
	k.pop()
	for q2: Array in [[-78.4, -7.4, 0.2], [-77.5, -8.2, -0.1], [-78.6, -8.4, 0.05]]:
		k.put(P.crate(k), k.at(Vector3(q2[0], 0, q2[1]), q2[2]))
	k.put(P.crate(k), k.at(Vector3(-78.4, 0.60, -7.9), 0.3))
	k.sol_box(-79.2, 0, -8.8, -76.9, 1.2, -7.0)
	k.put(P.table(k, 2.2, 0.8), k.at(Vector3(-63.2, 0, -0.12), PI))      # (at the foot of the great prop, which stands out as far as z 0.3 down here)
	k.sol_box(-64.3, 0, -0.52, -62.1, 0.8, 0.28)
	k.put(P.open_book(k), k.at(Vector3(-63.0, 0.761, -0.18), PI))


static func hook_z(j: int) -> float:
	return -28.3 + 1.66 * j


## the corners of a thing that stands turned, from the ground up to h
static func _turned(poly: PackedVector2Array, p: Vector3, yaw: float, h: float) -> PackedVector3Array:
	var o := PackedVector3Array()
	var b := Basis(Vector3.UP, yaw)
	for y: float in [0.0, h]:
		for q in poly:
			o.append(p + b * Vector3(q.x, y, q.y))
	return o


# ------------------------------------------------------------------ THE DRILL GROUND
static func posts(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	# the one that has been struck in one place
	k.lathe_at("m.pale", V(POST4.x, POST4.z), PackedVector2Array([V(0.122, 1.06), V(0.116, 1.10), V(0.078, 1.15), V(0.074, 1.18), V(0.082, 1.21), V(0.118, 1.26), V(0.122, 1.30)]), 14)
	for y: float in [1.00, 1.38]:
		k.lathe_at("m.rope", V(POST4.x, POST4.z), PackedVector2Array([V(0.122, y - 0.055), V(0.146, y - 0.045), V(0.148, y + 0.035), V(0.122, y + 0.05)]), 14)
	for j in 5:      # (what is left of the rope that was between)
		var a := 0.6 * j - 0.4
		k.tube("m.rope", PackedVector3Array([POST4 + Vector3(cos(a) * 0.14, 1.34, sin(a) * 0.14), POST4 + Vector3(cos(a) * 0.155, 1.24, sin(a) * 0.155), POST4 + Vector3(cos(a + 0.2) * 0.165, 1.14 + 0.03 * (j % 3), sin(a + 0.2) * 0.165)]), 0.004, 4)
	z.call("use", POST4 + Vector3(0.4, 1.2, 0), "Strike it in the same place", func(_c: Dictionary) -> bool:
		host.call("sound", "clack", POST4 + Vector3(0, 1.2, 0), 0.9)
		if not bool(host.call("has", "struck")):
			host.call("set_flag", "struck")
			host.call("toast", "The fourth post", "It gives a little. It has got used to it.", 5.0)
		return true, {"id": "strike", "name": "The fourth post", "sub": "Worn through at one height", "reach": 1.8, "first": 0.0, "box": [POST4.x - 0.17, 0.0, POST4.z - 0.17, POST4.x + 0.17, 0.98, POST4.z + 0.17]})
	z.call("use", Vector3(-79.5, 1.25, -56.8), "Beat the drum", func(_c: Dictionary) -> bool:
		host.call("sound", "drum", Vector3(-79.5, 1.25, -57.4), 1.0)
		return true, {"id": "drum", "name": "A drum", "sub": "It is allowed. It is noted", "reach": 2.0, "box": [-80.3, 0.4, -57.8, -78.7, 2.05, -56.9]})


# ------------------------------------------------------------------ OVER THE HALL
static func roof(z: Node3D, _k: Kit) -> void:
	var host: Node = z.get("host")
	for e: float in [-1.0, 1.0]:
		z.call("use", Vector3(2.9 * e, 50.0, 32.4), "Blow the horn", func(_c: Dictionary) -> bool:
			host.call("sound", "horn", Vector3(2.9 * e, 50.1, 28.3), 1.0)
			host.call("toast", "It is neither five nor seven", "In the ward somebody has put down a spoon, and is counting.", 6.0)
			return true, {"id": "horn%d" % int(e), "name": "A long horn", "sub": "Twice as long as whoever blows it", "reach": 2.0, "box": [2.9 * e - 0.3, 49.0, 28.2, 2.9 * e + 0.3, 50.4, 32.8]})


## what hangs from the threshold on the seventh day, for as long as the sun is on it
static func cloth(z: Node3D, m: RefCounted) -> void:
	var q := Kit.new()
	P.hanging(q, m, "h.brok", 13.4, 17.6, {"p": Vector3(0, 0, 0.0), "rod": ""})
	P.hanging(q, m, "h.than", 10.6, 15.6, {"p": Vector3(0, -0.8, 0.06), "rod": ""})
	q.tube("m.lacr", PackedVector3Array([Vector3(-7.0, 0.05, 0.0), Vector3(7.0, 0.05, 0.0)]), 0.11, 12, true)
	for e: float in [-1.0, 1.0]:
		q.ball("m.gilt", Vector3(7.08 * e, 0.05, 0), 0.17, 14)
		q.tube("m.rope", PackedVector3Array([Vector3(5.6 * e, 0.10, 0.0), Vector3(5.6 * e, 0.62, -0.45), Vector3(5.6 * e, 0.72, -1.2)]), 0.02, 6)
	var n: Node3D = z.call("mover", "Seventh", q, Transform3D(Basis(Vector3.UP, PI), Vector3(20.2, 31.9, -3.25)))
	n.visible = false
	z.set_meta("week", func(day: int, hour: float) -> void:
		n.visible = day == 6 and hour > 7.5 and hour < 16.5
		if z.has_meta("dry"):
			(z.get_meta("dry") as Callable).call(day, hour))


# ------------------------------------------------------------------ WHAT FLIES
static func birds(z: Node3D) -> void:
	var host: Node = z.get("host")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri := func(a: Vector3, b: Vector3, c: Vector3) -> void:
		for p: Vector3 in [a, b, c]:
			st.set_normal(Vector3.UP)
			st.add_vertex(p)
	for e: float in [-1.0, 1.0]:
		var r := Vector3(0.045 * e, 0, 0.10)
		var q := Vector3(0.050 * e, 0, -0.10)
		var a := Vector3(0.27 * e, 0, 0.13)
		var b := Vector3(0.25 * e, 0, -0.07)
		var t := Vector3(0.50 * e, 0, -0.06)
		tri.call(r, a, q)
		tri.call(a, b, q)
		tri.call(a, t, b)
		tri.call(Vector3(0, 0.02, 0.25), r, Vector3(0, 0.03, 0.0))
		tri.call(r, q, Vector3(0, 0.03, 0.0))
		tri.call(q, Vector3(0.055 * e, 0, -0.36), Vector3(0, 0.02, -0.12))
		tri.call(q, Vector3(0, 0.02, -0.12), Vector3(0, 0.03, 0.0))
		tri.call(Vector3(0.055 * e, 0, -0.36), Vector3(0, 0.0, -0.27), Vector3(0, 0.02, -0.12))
	var mesh := st.commit()
	var groups := [
		# the choughs of the west tower, and those that would rather have the Assembly's roof
		{"at": Vector3(-96.0, 66.0, 60.0), "n": 17, "kind": 0, "span": 0.82, "flaps": 1.9, "r": [16.0, 44.0], "w": [0.16, 0.30], "h": [-6.0, 14.0], "box": 90.0},
		{"at": Vector3(30.0, 88.0, 92.0), "n": 9, "kind": 0, "span": 0.82, "flaps": 1.9, "r": [22.0, 50.0], "w": [0.14, 0.24], "h": [-4.0, 12.0], "box": 90.0},
		# the swallows of the gate
		{"at": Vector3(0.0, Y, -189.0), "n": 8, "kind": 1, "span": 0.34, "flaps": 3.4, "r": [24.0, 40.0], "w": [0.34, 0.52], "h": [3.4, 4.9], "box": 60.0}]
	var all: Array = []
	for g: Dictionary in groups:
		var mat := ShaderMaterial.new()
		mat.shader = load("res://longsong/shaders/ls_birds.gdshader")
		for p: String in ["kind", "span", "flaps"]:
			mat.set_shader_parameter(p, g[p])
		if int(g["kind"]) == 1:
			mat.set_shader_parameter("belly", Vector3(0.62, 0.56, 0.50))
			mat.set_shader_parameter("back", Vector3(0.010, 0.014, 0.040))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = int(g["n"])
		for j in int(g["n"]):
			mm.set_instance_transform(j, Transform3D.IDENTITY)
			var s := int(absf((g["at"] as Vector3).x)) + 7
			mm.set_instance_custom_data(j, Color((j + 0.5 * F.rnd(j, s)) / float(g["n"]), lerpf(g["r"][0], g["r"][1], F.rnd(j, s + 1)), lerpf(g["w"][0], g["w"][1], F.rnd(j, s + 2)) * (1.0 if F.rnd(j, s + 3) < 0.7 else -1.0), lerpf(g["h"][0], g["h"][1], F.rnd(j, s + 4))))
		var n := MultiMeshInstance3D.new()
		n.name = "Birds%d" % all.size()
		n.multimesh = mm
		n.material_override = mat
		n.position = g["at"]
		n.layers = z.call("layers")
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		n.set_meta("moves", true)
		var b: float = g["box"]
		n.custom_aabb = AABB(Vector3(-b, -20, -b), Vector3(b * 2.0, 60, b * 2.0))
		z.add_child(n)
		all.append(n)
	z.call("tick", func(_dt: float) -> void:
		var up: bool = float(host.get("day_now")) > 0.35      # (in the Dark they think that it is evening)
		for n: Node3D in all:
			n.visible = up)
