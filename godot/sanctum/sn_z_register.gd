extends RefCounted
## THE REGISTER (the podium, sector S): what is behind the giant. Fifty-four desks in rows, each with its green lamp and its own
## brass tube from the ceiling; two floors of file boxes; the upper offices' frosted windows, some lit, someone passing. All the
## desks face the door one comes in by, so the first thing a petitioner sees is every clerk's covered face.
##   the light: nephrite and lamp oil. Green low, amber high.
## And when one turns round, the wall one came in by: a tag on a hook for every petition that has not been answered. They hang in the
## order they came, from the left; the oldest have gone green, the last are bright. The last of all is the visitor's.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Servant := preload("res://sanctum/sn_servant.gd")

const HX := 15.0
const HZ := -36.0
const GY := 4.8          # the gallery's floor
const GD := 3.2          # its depth
const TOP := 13.2

const KEYS := ["frost.r", "cream", "ash", "blk", "brz", "brzb", "brass", "brass.l", "wood", "parch", "velv", "blkc", "musl", "obs", "g.neph", "g.warm", "g.dim", "f.pale", "f.reg", "f.loz", "f.black", "carve", "gilt", "gilt.t", "rug", "dark", "g.shade", "woods", "mask", "tag0", "tag1", "tag2", "tag3", "tag4", "page.f"]
const TAGS := 4511
const COLS := 56
const ROWS := 41


static func materials(mats: Object) -> void:
	for q: Array in [["tag0", "metal.bronze.verdigris", "c4e0d2", 0.10, 1.0, 1.5], ["tag1", "metal.bronze.verdigris", "c9bd9c", 0.20, 0.9, 1.3], ["tag2", "metal.bronze.cast", "cdb384", 0.40, 0.9, 1.7],
		["tag3", "metal.brass.burnished", "e8cf98", 0.50, 0.8, 1.3], ["tag4", "metal.brass.burnished", "fff0cc", 0.55, 0.7, 1.6]]:
		mats.call("add", q[0], {"lib": q[1], "tint": q[2], "metal": q[3], "rough_mul": q[4], "gain": q[5], "tile": 0.6, "macro_k": 0.5})
	# the high windows: one colour to a room, and no brighter than glass with a lamp some way behind it (at full strength they were white cards)
	var fr := (mats.call("mat", "frost") as ShaderMaterial).duplicate() as ShaderMaterial
	for q: Array in [["glow", Vector3(1.0, 0.80, 0.55)], ["mixk", 0.0], ["energy", 0.55], ["lit_share", 0.86], ["size", Vector2(2.4, 2.7)]]:
		fr.set_shader_parameter(q[0], q[1])
	mats.call("add", "frost.r", {"mat": fr, "lit": 1.0, "gi": Color(0.3, 0.3, 0.3), "emit": Color(1.0, 0.80, 0.55), "e": 0.5})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, -1.6), 0.0])
	# (one grid from wall to wall: slabs of 1.25 by 1, five small tiles by four of the runner's lozenges to each)
	k.flat("f.loz", Plan.rect(-2.5, HZ, 2.5, 0), 0.0)
	for s: float in [-1.0, 1.0]:
		k.flat("f.reg", Plan.rect(s * 2.5, HZ, s * HX, 0), 0.0)
	k.sol_box(-HX - 1, -1, -37.5, HX + 1, 0, 0.5)
	k.sol_box(-3.6, -1, -52, 3.6, 0, -37)      # (no farther than the wall it ends in: on the other side of that a stair goes down)
	# the walls: cream stone, frosted windows high up, the door out under the clock
	var win := func(n: int, L: float) -> Array:
		var a: Array = []
		for j in n:
			a.append({"s": L * (j + 0.5) / n, "w": 2.4, "y": 9.75, "h": 2.7, "head": "step", "n": 3, "rise": 0.6, "fill": "frost.r", "fill_d": 0.45, "shut": true})
		return a
	for s: float in [-1.0, 1.0]:
		k.wall("cream", Vector2(s * HX, 0), Vector2(s * HX, HZ), 0.6, 0.0, TOP, win.call(8, 36.0), {"at": Vector2(0, -18), "orders": 2, "od": 0.14, "os": 0.12, "sillkey": "brass"})
	var no: Array = win.call(5, 30.0)
	no.append({"s": HX, "w": 3.0, "h": 4.4, "head": "flat"})
	k.wall("cream", Vector2(-HX, HZ), Vector2(HX, HZ), 0.8, 0.0, TOP, no, {"at": Vector2(0, -18), "orders": 2, "od": 0.2, "os": 0.16, "sillkey": "blk", "back": true, "backkey": "ash"})      # (its back is the Paper Gate's end wall)
	k.wall("cream", Vector2(-HX, 0), Vector2(HX, 0), 0.3, 0.0, TOP, [{"s": HX, "w": 2.2, "h": 5.0}], {"at": Vector2(0, -18), "orders": 1, "od": 0.12, "os": 0.2, "sillkey": "blk"})
	# the ceiling: beams a desk row apart, and down the middle a trough of alabaster
	for s: float in [-1.0, 1.0]:
		k.flat("cream", Plan.rect(s * 4.0, HZ, s * HX, 0), TOP, false)
	var tr := Plan.rect(-4.0, HZ, 4.0, 0)
	k.sweep("cream", tr, Kit.prof_coffer(4, 0.5, 0.34), TOP, {"closed": true})
	k.flat("g.dim", Kit.inset(tr, 2.0), TOP + 1.36, false)
	for i in 8:
		var zc := -2.25 - 4.5 * i
		for s: float in [-1.0, 1.0]:
			k.bx("cream", minf(s * 3.9, s * HX), TOP - 0.62, zc - 0.28, maxf(s * 3.9, s * HX), TOP, zc + 0.28, 0.0, "t")
			k.bx("cream", minf(s * 3.9, s * HX), TOP - 0.86, zc - 0.14, maxf(s * 3.9, s * HX), TOP - 0.62, zc + 0.14, 0.0, "t")
		k.bx("brz", -2.05, TOP + 1.2, zc - 0.05, 2.05, TOP + 1.36, zc + 0.05)
	k.bx("brz", -0.05, TOP + 1.24, HZ + 2.0, 0.05, TOP + 1.36, -2.0)
	# the gallery on its bronze posts, all round but the door's side
	var slab := func(x0: float, z0: float, x1: float, z1: float) -> void:
		k.sb("ash", x0, GY - 0.34, z0, x1, GY, z1, 0.0)
		k.flat("f.reg", Plan.rect(x0, z0, x1, z1), GY + 0.006)
	slab.call(-HX, HZ, -HX + GD, -3.4)
	slab.call(HX - GD, HZ, HX, -3.4)
	slab.call(-HX + GD, HZ, HX - GD, HZ + GD)
	var edge := PackedVector2Array([Vector2(-HX + GD, -3.4), Vector2(-HX + GD, HZ + GD), Vector2(HX - GD, HZ + GD), Vector2(HX - GD, -3.4)])
	# (it hangs a hand lower than the floor's underside, and is seen from under there: so it has a back that far up, and its ends)
	k.sweep("brz", edge, PackedVector2Array([Vector2(0.0, -0.33), Vector2(0.0, -0.42), Vector2(0.10, -0.42), Vector2(0.10, -0.06), Vector2(0.16, -0.06), Vector2(0.16, 0.02), Vector2(0, 0.02)]), GY, {"at": Vector2(0, -12), "caps": true})
	Parts.rails(k, Vector2(-HX + GD - 0.06, -3.5), Vector2(-HX + GD - 0.06, HZ + GD), GY, 2.0)
	Parts.rails(k, Vector2(-HX + GD, HZ + GD - 0.06), Vector2(HX - GD, HZ + GD - 0.06), GY, 2.0)
	Parts.rails(k, Vector2(HX - GD + 0.06, HZ + GD), Vector2(HX - GD + 0.06, -3.5), GY, 2.0)
	for s: float in [-1.0, 1.0]:
		for i in 8:
			var zc := -3.7 - 4.2 * i
			k.pier("brz", Vector2(s * (HX - GD + 0.05), zc), 0.0, GY - 0.34, 0.13, 0.13, 2, 0.035, {"base": 2, "bs": 0.05, "bh": 0.12, "head": 3, "hs": 0.06, "hh": 0.10})
	for x: float in [-7.6, -3.4, 3.4, 7.6]:
		k.pier("brz", Vector2(x, HZ + GD - 0.05), 0.0, GY - 0.34, 0.13, 0.13, 2, 0.035, {"base": 2, "bs": 0.05, "bh": 0.12, "head": 3, "hs": 0.06, "hh": 0.10})
	# two winding stairs up to it, by the entrance
	for s: float in [-1.0, 1.0]:
		var c := Vector2(s * (HX - 1.55), -1.85)
		k.lathe_at("brz", c, PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.10, 6.0), Vector2(0.14, 6.0), Vector2(0.0, 6.2)]), 12)
		# a turn and a half: up from the entrance's side, off on the gallery's
		var dth := -s * TAU * 1.5 / 26.0
		k.helix("brz", c, 0.10, 1.25, -0.004, PI * 0.5, dth, GY / 26.0, 26, {"thick": 0.05, "nose": "brass", "per": 1})
		k.helix_wall("brass", c, 1.22, 0.035, 0.05, PI * 0.5, PI * 0.5 + dth * 24.0, 48, func(a: float) -> float: return absf(a - PI * 0.5) / (TAU * 1.5) * GY + 1.02, {"solid": false})
		k.helix_wall("brz", c, 1.22, 0.02, 0.03, PI * 0.5, PI * 0.5 + dth * 24.0, 48, func(a: float) -> float: return absf(a - PI * 0.5) / (TAU * 1.5) * GY + 0.32, {"solid": false})
		for j in 24:
			var a := PI * 0.5 + dth * (j + 0.5)
			var y := GY / 26.0 * (j + 1)
			var p := Vector3(c.x + cos(a) * 1.22, y, c.y + sin(a) * 1.22)
			k.tube("brz", PackedVector3Array([p, p + Vector3(0, 0.98, 0)]), 0.013, 5)
		k.helix_guard(c, 1.22, 1.0, 0.0, PI * 0.5, dth, GY / 26.0, 0, 24)
		k.sb("ash", c.x - 0.72, GY - 0.12, -3.44, c.x + 0.72, GY, -2.92, 0.0, "s")
		k.flat("f.pale", Plan.rect(c.x - 0.72, -3.4, c.x + 0.72, -2.92), GY + 0.006)
		k.bx("brass", c.x - 0.72, GY - 0.12, -2.92, c.x + 0.72, GY + 0.008, -2.90, 0.0, "n")
		# ... and a place to arrive on, out to the newel: the last tread ended at a corner with nothing beyond it, and one step too many went down
		# the stair's own well (the flood found it, once it was asked to begin up here)
		var h0 := minf(c.x, c.x - s * 0.72)
		var h1 := maxf(c.x, c.x - s * 0.72)
		k.sb("ash", h0, GY - 0.12, -2.90, h1, GY, -1.95, 0.0, "n")
		k.flat("f.pale", Plan.rect(h0, -2.90, h1, -1.95), GY + 0.006)
		Parts.rails(k, Vector2(c.x - s * 0.14, -1.99), Vector2(c.x - s * 0.68, -1.99), GY, 1.0)
		Parts.rails(k, Vector2(c.x - s * 0.68, -1.99), Vector2(c.x - s * 0.68, -3.46), GY, 1.0)
		for q: Array in [[HX - GD, c.x * s - 0.72], [c.x * s + 0.72, HX]]:
			Parts.rails(k, Vector2(s * float(q[0]), -3.46), Vector2(s * float(q[1]), -3.46), GY, 1.0)
	# the shelves: two floors of boxes
	for s: float in [-1.0, 1.0]:
		for i in 10:
			var zc := -5.2 - 3.06 * i
			k.put(Parts.shelf(k, 3.0, 4.1, (i * 3 + (1 if s > 0 else 0)) % 5), k.at(Vector3(s * HX, 0, zc), -s * PI * 0.5))
			k.put(Parts.shelf(k, 3.0, 4.1, (i * 2 + (2 if s > 0 else 0)) % 5), k.at(Vector3(s * HX, GY, zc), -s * PI * 0.5))
	for x: float in [-10.0, -6.9, -3.6, 3.6, 6.9, 10.0]:
		k.put(Parts.shelf(k, 3.0, 4.1, int(absf(x)) % 5), k.at(Vector3(x, GY, HZ), 0.0))
		if absf(x) > 4.0:
			k.put(Parts.shelf(k, 3.0, 4.1, int(absf(x) + 2) % 5), k.at(Vector3(x, 0, HZ), 0.0))
	# ladders on rails
	for q: Array in [[-1.0, -14.0, 0.0], [1.0, -15.4, 0.0], [1.0, -10.0, GY]]:
		var s: float = q[0]
		for dz: float in [-0.24, 0.24]:
			k.tube("wood", PackedVector3Array([Vector3(s * (HX - 1.25), q[2], float(q[1]) + dz), Vector3(s * (HX - 0.55), float(q[2]) + 4.0, float(q[1]) + dz)]), 0.026, 6)
		for j in 11:
			var t := (j + 0.7) / 11.6
			k.bx("wood", s * (HX - 1.25 + 0.70 * t) - 0.03, float(q[2]) + 4.0 * t - 0.012, float(q[1]) - 0.24, s * (HX - 1.25 + 0.70 * t) + 0.03, float(q[2]) + 4.0 * t + 0.012, float(q[1]) + 0.24)
		var leans := PackedVector3Array()
		for e: float in [-0.27, 0.27]:
			for d: float in [-0.03, 0.03]:
				leans.append(Vector3(s * (HX - 1.25) + d, q[2], float(q[1]) + e))
				leans.append(Vector3(s * (HX - 0.55) + d, float(q[2]) + 4.0, float(q[1]) + e))
		k.sol_hull(leans)
	_shelver(k, z)
	# the desks, and over every one its tube: one main comes down to four of them
	for s: float in [-1.0, 1.0]:
		for c in 3:
			var x := s * (4.0 + 2.55 * c)
			for j in 9:
				var zd := -7.0 - 2.7 * j
				k.put(Parts.desk(k, (j * 3 + c * 5 + (7 if s > 0 else 0)) % 7), k.at(Vector3(x, 0, zd)))
		for pair: bool in [true, false]:      # (the inner two rows of desks have a main between them, the outer one has its own beside it)
			var x := s * (5.275 if pair else 9.82)
			k.tube("tube", PackedVector3Array([Vector3(x, 11.0, -1.0), Vector3(x, 11.0, HZ + 0.2)]), 0.11, 10)
			for i in 8:
				k.bx("brz", x - 0.02, 11.1, -2.25 - 4.5 * i - 0.02, x + 0.02, TOP - 0.8, -2.25 - 4.5 * i + 0.02)
			for j in 5:
				var last := j == 4
				var to: Array = []
				for dx: float in ([-0.555, 0.555] if pair else [0.0]):
					for dz: float in ([0.0] if last else [-1.35, 1.35]):
						to.append(Vector2(dx, dz))
				k.put(_branch(k, "drop%d%d" % [int(pair), int(last)], to), k.at(Vector3(x, 0, -7.0 - 5.4 * j + 0.1 - (0.0 if last else 1.35))))
	z.call("portieres", k, {"ward": ["port.s", "brass", 0.14, Vector2.ZERO, "cream", 0.02]})
	# the Paper Gate's passage
	# (as far as -51, where the metre of the Undercroft's wall begins: that brings its own sill, jambs and head)
	k.flat("f.black", Plan.rect(-2.5, -51, 2.5, HZ - 0.8), 0.0)
	for s: float in [-1.0, 1.0]:
		k.wall("ash", Vector2(s * 2.5, HZ - 0.8), Vector2(s * 2.5, -51), 0.5, 0.0, 5.0, [], {"at": Vector2(0, -44)})
		k.sweep("blk", PackedVector2Array([Vector2(s * 2.5, HZ - 0.8), Vector2(s * 2.5, -51)]), Kit.prof_skirt(0.4, 0.1), 0.0, {"at": Vector2(0, -44)})
		k.bx("blk", minf(s * 2.5, s * 2.36), 0.0, -51.0, maxf(s * 2.5, s * 2.36), 0.44, -50.82, 0.012, "b" + ("e" if s > 0.0 else "w"))      # (the skirting's stop)
		for i in 5:      # (a line of metal along its foot, from pier to pier: a black skirting on a black floor is no edge at all)
			var za := HZ - 0.8 if i == 0 else HZ - 2.4 - 4.0 * (i - 1) - 0.35
			var zb := -50.82 if i == 4 else HZ - 2.4 - 4.0 * i + 0.35
			k.bx("gilt.t", minf(s * 2.395, s * 2.375), 0.0, zb, maxf(s * 2.395, s * 2.375), 0.022, za, 0.0, "bns" + ("e" if s > 0.0 else "w"))
		for j in 3:
			k.tube("tube", PackedVector3Array([Vector3(s * (2.25 - 0.3 * j), 4.6, HZ - 0.6), Vector3(s * (2.25 - 0.3 * j), 4.6, -52.0)]), 0.11, 10)
		for i in 4:
			var zc := HZ - 2.4 - 4.0 * i
			k.bx("ash", minf(s * 2.5, s * 2.16), 0.0, zc - 0.35, maxf(s * 2.5, s * 2.16), 5.0, zc + 0.35, 0.02, "tb")
			if i < 3:
				k.put(Parts.sconce(k), k.at(Vector3(s * 2.5, 1.9, zc - 2.0), -s * PI * 0.5))
	k.flat("ash", Plan.rect(-2.5, -51, 2.5, HZ - 0.8), 5.0, false)
	z.call("bronze", "PaperGate", k.at(Vector3(0, 0, HZ - 0.5)), 3.0, 4.4)
	# the door's list, on the wall beside it: a board with the day's sheet under a clip, a brush on a cord
	k.push(Transform3D(Basis.IDENTITY, Vector3(2.62, 1.18, HZ)))
	k.bx("wood", -0.215, 0.0, 0.0, 0.215, 0.60, 0.018, 0.004, "n")
	k.panel("page.f", Vector3(-0.180, 0.030, 0.0195), Vector3(0.180, 0.030, 0.0195), Vector3(0.180, 0.525, 0.0195), Vector3(-0.180, 0.525, 0.0195), Vector3.BACK)
	k.bx("brass", -0.090, 0.515, 0.018, 0.090, 0.572, 0.030, 0.004, "n")
	k.tube("brass", PackedVector3Array([Vector3(-0.070, 0.560, 0.030), Vector3(0.0, 0.592, 0.040), Vector3(0.070, 0.560, 0.030)]), 0.0045, 6)
	k.tube("wood", PackedVector3Array([Vector3(0.252, 0.13, 0.016), Vector3(0.250, 0.33, 0.014)]), 0.0055, 7, true)
	k.tube("musl", PackedVector3Array([Vector3(0.250, 0.33, 0.014), Vector3(0.258, 0.46, 0.022), Vector3(0.205, 0.575, 0.020)]), 0.0014, 4)
	k.pop()
	_tallies(k, z)
	# the engines of the place
	for s: float in [-1.0, 1.0]:
		z.call("figure", "res://data/stations/eternian_state/eternian_pneumatic_tube_dispatch_rig.glb", Vector3(s * 5.6, 0, HZ + 4.6), 0.0, 2.7, {"solid": true})
		_came_down(k, z, Vector3(s * 5.6, 1.1034, HZ + 4.6), s < 0.0)      # (its top is a slab of eight centimetres, on a body one metre high)
	z.call("figure", "res://data/stations/eternian_state/eternian_anker_clock_parade_rig.glb", Vector3(0, GY, HZ + 0.80), 0.0, 3.4, {"solid": true})      # (against the wall, with a body: up there one walked through it)
	z.call("figure", "res://data/stations/eternian_state/eternian_talking_head_terminal_rig.glb", Vector3(3.4, 0, -3.2), -0.82, 2.2, {"solid": true})
	_spine(k)
	z.call("use", Vector3(3.4, 1.2, -3.2), "Ask the ancestor", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("toast", "A recorded precedent", "“In the matter of a person asking who hears petitions: petitions are heard.” The jaw shut. It has said this eleven thousand times. My office keeps the count, in case somebody should petition to know it. It is not a lie, and it is not the head's fault. Somebody once taught it the question and the answer on the same day.")
		return true, {"sub": "It answers from what was said before"})
	z.call("use", Vector3(-5.6, 1.2, HZ + 5.4), "Read the top capsule", func(_c: Dictionary) -> bool:
		if (z.get("host") as Node).call("has", "tally"):
			(z.get("host") as Node).call("toast", "Number 4,511", "It is mine. Received at the screen, sorted, copied twice, and marked for a floor higher than any on our board. It has been in the house for less than an hour, and six people have handled it, every one of them correctly. As I put it back the tube took it out of my hand.", 11.0)
			(z.get("host") as Node).call("sound", "capsule", (z as Node3D).transform * Vector3(-5.6, 1.6, HZ + 4.6), 1.2)
			return true
		(z.get("host") as Node).call("toast", "Routing slip", "Received at the screen. Sorted. Copied twice. Sent up. At the foot is a line for the reply, with a date to be filled in. I went through the tray. Whatever had gone to a ministry was back within the month, granted or refused, and dated. For whatever had gone higher than the ninth floor the line was ruled, and empty. In my returns I put “not yet on file”.", 11.0)
		return true, {"sub": "Dispatch bank"})
	_light(z)


## where one main serves several desks: a bulb of brass a head above the clerks' heads, a branch from it over the corner of each desk, an
## elbow, and the bell the capsule falls out of. (Every desk had a pipe of its own from the ceiling. There were fifty-four, and whoever
## stood on the gallery saw the room through a fence.) to: where the desks' corners are, from the middle of the main
static func _branch(k: Kit, nm: String, to: Array) -> String:
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 90.0)
	var y := 2.74
	var straight: bool = to.size() == 1 and (to[0] as Vector2).length() < 0.01
	p.tube("tube", PackedVector3Array([Vector3(0, 11.0, 0), Vector3(0, 1.18 if straight else y + 0.16, 0)]), 0.042 if straight else 0.055, 9)
	if not straight:
		p.lathe("brass", PackedVector2Array([Vector2(0.0, y - 0.22), Vector2(0.05, y - 0.20), Vector2(0.125, y - 0.10), Vector2(0.150, y), Vector2(0.125, y + 0.10), Vector2(0.078, y + 0.16), Vector2(0.078, y + 0.20), Vector2(0.058, y + 0.24)]), 20)
		p.lathe("gilt", PackedVector2Array([Vector2(0.146, y - 0.018), Vector2(0.158, y), Vector2(0.146, y + 0.018)]), 20)
	for v: Vector2 in to:
		if not straight:
			var d := v.normalized() * 0.12
			p.tube("tube", Kit.bend(PackedVector3Array([Vector3(d.x, y, d.y), Vector3(v.x, y - 0.05, v.y), Vector3(v.x, 1.18, v.y)]), 0.24, 6), 0.036, 8)
		p.push(Transform3D(Basis.IDENTITY, Vector3(v.x, 0, v.y)))
		for inn: bool in [false, true]:
			p.lathe("brass", PackedVector2Array([Vector2(0.10, 1.04), Vector2(0.055, 1.12), Vector2(0.042, 1.2)]), 14, 0.0, TAU, inn)
		p.pop()
	return nm


## the shelves go up to four metres, and what is asked for is always at the top: a stair on wheels, seven steps and a stage with a rail
## round it, and on the stage a servitor with its arms up, taking a box down
static func _shelver(k: Kit, z: Node3D) -> void:
	var f := k.at(Vector3(HX, 0, -21.2), -PI * 0.5)      # (its z from the wall into the room, its x back to the door; clear of the two places where people stand and read)
	var top := 1.89
	k.push(f)
	k.bx("wood", -0.44, top - 0.05, 0.50, 0.44, top, 1.24, 0.008, "")
	k.bx("brass", -0.445, top - 0.036, 1.235, 0.445, top - 0.014, 1.246, 0.0, "n")
	for x: float in [-0.41, 0.41]:
		for zz: float in [0.54, 1.20]:
			k.bx("wood", x - 0.026, 0.10, zz - 0.026, x + 0.026, top - 0.05, zz + 0.026, 0.004, "tb")
			k.tube("brass", PackedVector3Array([Vector3(x - 0.018, 0.05, zz), Vector3(x + 0.018, 0.05, zz)]), 0.05, 16, true)
			k.bx("brass", x - 0.030, 0.085, zz - 0.030, x + 0.030, 0.12, zz + 0.030, 0.0, "t")
	for zz: float in [0.54, 1.20]:      # a brace either side, corner to corner
		k.tube("wood", PackedVector3Array([Vector3(-0.41, 0.24, zz), Vector3(0.41, top - 0.12, zz)]), 0.016, 6)
		k.bx("wood", -0.41, 0.20, zz - 0.018, 0.41, 0.25, zz + 0.018, 0.004, "ew")
	var rise := top / 7.0
	for i in 6:
		var x := 0.44 + 0.25 * i
		var y := top - rise * (i + 1)
		k.bx("wood", x - 0.01, y - 0.03, 0.55, x + 0.26, y, 1.19, 0.004, "")
		k.bx("brass", x + 0.252, y - 0.012, 0.55, x + 0.264, y + 0.002, 1.19, 0.0, "w")
	var ang := atan2(top, 1.75)
	for zz: float in [0.53, 1.21]:
		k.push(Transform3D(Basis(Vector3.BACK, -ang), Vector3(0.42, top - 0.02, zz)))
		k.bx("wood", 0.0, -0.12, -0.02, Vector2(top, 1.75).length() - 0.03, 0.05, 0.02, 0.004, "")
		k.pop()
	# the rail: round the stage on the three sides that are not the shelf's, and down the steps
	var rh := top + 0.94
	k.tube("brass", Kit.bend(PackedVector3Array([Vector3(-0.41, top, 0.56), Vector3(-0.41, rh, 0.56), Vector3(-0.41, rh, 1.20), Vector3(0.41, rh, 1.20), Vector3(2.10, 0.98, 1.20), Vector3(2.10, 0.0, 1.20)]), 0.09, 5), 0.016, 9)
	k.tube("brass", PackedVector3Array([Vector3(-0.41, top + 0.48, 0.56), Vector3(-0.41, top + 0.48, 1.20), Vector3(0.41, top + 0.48, 1.20)]), 0.010, 7)
	for q: Array in [[-0.41, top, rh], [0.41, top, rh], [1.25, 0.95, 1.92]]:
		k.tube("brass", PackedVector3Array([Vector3(q[0], q[1], 1.20), Vector3(q[0], q[2], 1.20)]), 0.013, 8)
	# a lamp of its own, hooked over the rail's corner: up there between the desks' light and the clerestory's it is night all day
	var bulb := Vector3(-0.22, rh + 0.60, 1.04)
	k.tube("brass", Kit.bend(PackedVector3Array([Vector3(-0.41, rh - 0.10, 1.22), Vector3(-0.41, rh + 0.70, 1.22), Vector3(-0.22, rh + 0.72, 1.04), bulb + Vector3(0, 0.05, 0)]), 0.10, 5), 0.009, 7)
	k.lathe_at("brass.l", Vector2(bulb.x, bulb.z), PackedVector2Array([Vector2(0.105, bulb.y - 0.05), Vector2(0.095, bulb.y), Vector2(0.045, bulb.y + 0.05), Vector2(0.018, bulb.y + 0.08)]), 16)
	k.lathe_at("g.warm", Vector2(bulb.x, bulb.z), PackedVector2Array([Vector2(0.0, bulb.y - 0.055), Vector2(0.034, bulb.y - 0.03), Vector2(0.034, bulb.y), Vector2(0.0, bulb.y + 0.02)]), 12)
	z.call("spot", f * (bulb + Vector3(0, -0.06, 0)), f * Vector3(0.10, top + 0.95, 0.42), Color(1.0, 0.78, 0.50), 2.2, 4.2, 62.0, {"nogi": true, "shadow": false, "fog": 0.2, "spec": 0.5, "att": 1.0, "far": 45.0})
	k.sol_box(-0.46, 0.0, 0.46, 0.46, top, 1.26)
	k.sol_hull(PackedVector3Array([Vector3(0.44, 0, 0.5), Vector3(2.16, 0, 0.5), Vector3(0.44, top, 0.5), Vector3(0.44, 0, 1.24), Vector3(2.16, 0, 1.24), Vector3(0.44, top, 1.24), Vector3(2.16, 0.98, 1.24), Vector3(2.16, 0.98, 0.5)]))
	# the box, already off its board
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.16), Vector3(0, 3.46, 0.44)))
	k.bx("parch", -0.075, 0.0, -0.04, 0.075, 0.31, 0.27, 0.004, "")
	k.bx("brass", -0.04, 0.17, 0.27, 0.04, 0.23, 0.273, 0.0, "n")
	k.pop()
	k.pop()
	Servant.stand(z, Servant.steward(z, "Shelver", f * k.at(Vector3(0, top, 0.86), PI), {"s": 0.90, "reach": true, "cloth": "velv"}))


## the ancestor's other side: it faces whoever comes in, so the clerks see this. What it says comes down a pipe
static func _spine(k: Kit) -> void:
	k.push(k.at(Vector3(3.4, 0, -3.2), -0.82))
	k.bx("brz", -0.40, 0.30, -0.80, 0.40, 1.72, -0.40, 0.03, "")
	k.bx("brzb", -0.33, 0.40, -0.815, 0.33, 1.62, -0.80, 0.008, "s")
	for j in 9:
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.55), Vector3(0, 0.50 + 0.075 * j, -0.822)))
		k.bx("brass", -0.27, -0.020, -0.018, 0.27, 0.020, 0.0, 0.0, "s")
		k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 1.38, -0.80)))
	k.lathe("brass", PackedVector2Array([Vector2(0.125, 0.0), Vector2(0.125, 0.045), Vector2(0.104, 0.045)]), 22)
	k.lathe("g.neph", PackedVector2Array([Vector2(0.104, 0.030), Vector2(0.0, 0.034)]), 22)
	k.pop()
	k.lathe_at("brass", Vector2(0, -0.60), PackedVector2Array([Vector2(0.17, 1.72), Vector2(0.17, 1.80), Vector2(0.11, 1.90)]), 18)
	k.tube("brz", PackedVector3Array([Vector3(0, 1.80, -0.60), Vector3(0, 13.4, -0.60)]), 0.085, 14)
	for y: float in [3.4, 6.6, 9.8]:
		k.lathe_at("brass", Vector2(0, -0.60), PackedVector2Array([Vector2(0.085, y), Vector2(0.115, y + 0.01), Vector2(0.115, y + 0.10), Vector2(0.085, y + 0.11)]), 16)
	k.sol_box(-0.40, 0.0, -0.80, 0.40, 2.2, -0.40)
	k.pop()


## where the tag of petition i hangs (0 the oldest). One who faces the wall has the east on his left, and reads from there
static func tag_at(i: int) -> Vector3:
	var q := i % (COLS * ROWS)
	var x := (8.78 if i < COLS * ROWS else -2.06) - 0.12 * (q % COLS + 0.5)
	return Vector3(x, 0.98 + 0.19 * (ROWS - 1 - q / COLS), -0.075)


static func _tallies(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	for s: float in [-1.0, 1.0]:
		k.bx("wood", minf(s * 2.0, s * 8.84), 0.70, -0.05, maxf(s * 2.0, s * 8.84), 8.92, 0.0, 0.0, "s")
		for q: Array in [[1.93, 2.02, 0.62, 9.0], [8.82, 8.91, 0.62, 9.0]]:
			k.bx("brzb", minf(s * float(q[0]), s * float(q[1])), q[2], -0.09, maxf(s * float(q[0]), s * float(q[1])), q[3], 0.0, 0.01, "s")
		for y: float in [0.62, 8.91]:
			k.bx("brzb", minf(s * 1.93, s * 8.91), y, -0.10, maxf(s * 1.93, s * 8.91), y + 0.09, 0.0, 0.01, "s")
		k.sweep("blk", PackedVector2Array([Vector2(s * 1.45, 0.0), Vector2(s * 9.0, 0.0)]), Kit.prof_skirt(0.34, 0.07), 0.0, {"at": Vector2(0, -18)})
		for r in ROWS:      # (the rails the hooks stand in)
			k.bx("brass", minf(s * 2.04, s * 8.80), 1.052 + 0.19 * r, -0.060, maxf(s * 2.04, s * 8.80), 1.064 + 0.19 * r, -0.048, 0.0, "sew")
		# a trough of light along the top of it, on three brackets
		k.bx("brass", minf(s * 2.1, s * 8.74), 9.36, -0.72, maxf(s * 2.1, s * 8.74), 9.50, -0.50, 0.02, "")
		k.quad("g.warm", Vector3(s * 2.2, 9.357, -0.70), Vector3(s * 8.64, 9.357, -0.70), Vector3(s * 8.64, 9.357, -0.52), Vector3(s * 2.2, 9.357, -0.52), Vector3.DOWN)
		for x: float in [2.6, 5.42, 8.24]:
			k.tube("brass", Kit.bend(PackedVector3Array([Vector3(s * x, 9.20, -0.02), Vector3(s * x, 9.72, -0.12), Vector3(s * x, 9.72, -0.61), Vector3(s * x, 9.48, -0.61)]), 0.16), 0.018, 7)
		z.call("area", Vector3(s * 5.42, 9.33, -0.62), Vector3(0, -1.0, 0.30), 6.4, 0.18, Color(1.0, 0.86, 0.62), 5.5, 14.0, {"fog": 0.3, "spec": 1.0, "att": 0.7, "name": "TagLight"})
	var hook := k.part("taghook", 14.0)
	hook.tube("brass", PackedVector3Array([Vector3(0, 0.0, 0.02), Vector3(0, 0.0, -0.012), Vector3(0, 0.016, -0.016)]), 0.0030, 5)
	for g in 5:
		var t := k.part("tag%d" % g, 0.0)
		t.bx("tag%d" % g, -0.038, -0.128, -0.003, 0.038, -0.022, 0.003, 0.0, "s")
		t.bx("tag%d" % g, -0.018, -0.022, -0.003, 0.018, 0.006, 0.003, 0.0, "sb")
		t.quad("brzb", Vector3(-0.024, -0.090, -0.0036), Vector3(0.024, -0.090, -0.0036), Vector3(0.024, -0.052, -0.0036), Vector3(-0.024, -0.052, -0.0036), Vector3.FORWARD)
	var rng := RandomNumberGenerator.new()
	rng.seed = TAGS
	var gone := {}
	while gone.size() < 11:
		gone[rng.randi_range(240, TAGS - 420)] = true
	for i in COLS * ROWS * 2:
		var p := tag_at(i)
		if i >= TAGS - 1 or gone.has(i):
			k.put("taghook", k.at(p))
			if gone.has(i):      # (the wood is paler where it hung)
				k.quad("woods", p + Vector3(-0.040, -0.130, 0.020), p + Vector3(0.040, -0.130, 0.020), p + Vector3(0.040, 0.004, 0.020), p + Vector3(-0.040, 0.004, 0.020), Vector3.FORWARD)
			continue
		var age := 1.0 - float(i) / TAGS + rng.randf_range(-0.09, 0.09)
		var b := Basis(Vector3.BACK, rng.randf_range(-0.055, 0.055)) * Basis(Vector3.UP, rng.randf_range(-0.10, 0.10))
		k.put("tag%d" % clampi(4 - int(age * 5.0), 0, 4), Transform3D(b, p))
	# the visitor's, when there is one; and a lamp on an arm, pulled down to the row the clerks have got to
	var mine := tag_at(TAGS - 1)
	const KS := preload("res://krator/kscript_plaques.gd")
	(z.get("mats") as Object).call("add", "sign.tag", {"mat": KS.eternian_plaque_mat(["n4", "n5", "n1", "n1"], "v", "heir"), "gi": Color(0.4, 0.3, 0.1), "cast": false})
	var tg := Kit.new()
	tg.bx("gilt", -0.040, -0.150, -0.004, 0.040, -0.022, 0.004, 0.002, "")
	tg.bx("gilt", -0.018, -0.022, -0.004, 0.018, 0.006, 0.004, 0.0, "b")
	tg.panel("sign.tag", Vector3(0.030, -0.144, -0.0055), Vector3(-0.030, -0.144, -0.0055), Vector3(-0.030, -0.030, -0.0055), Vector3(0.030, -0.030, -0.0055), Vector3.FORWARD)
	var mn: Node3D = z.call("mover", "MyTally", tg, Transform3D(Basis.IDENTITY, mine))
	var sway := [0.0]
	z.call("tick", func(dt: float) -> void:
		mn.visible = host.call("has", "tally")
		sway[0] = float(sway[0]) + dt
		mn.rotation.z = 0.03 * sin(float(sway[0]) * 1.7) * exp(-fmod(float(sway[0]), 14.0) * 0.4))
	k.tube("brass", PackedVector3Array([mine + Vector3(-0.62, 0.85, 0.03), mine + Vector3(-0.62, 0.85, -0.10), mine + Vector3(-0.50, 0.62, -0.42), mine + Vector3(-0.12, 0.60, -0.46)]), 0.010, 7)
	for q: Vector3 in [Vector3(-0.62, 0.85, -0.10), Vector3(-0.50, 0.62, -0.42)]:
		k.ball("brass", mine + q, 0.020, 10)
	k.push(k.at(mine + Vector3(-0.02, 0.24, -0.46), 0.0))
	Parts.shade(k, 0.28)
	k.pop()
	z.call("omni", mine + Vector3(0.0, 0.34, -0.50), Color(1.0, 0.90, 0.66), 0.30, 2.4, {"att": 1.0, "fog": 0.2, "far": 30.0})
	z.call("use", mine + Vector3(0, 0.1, -0.05), "Find the last one", func(_c: Dictionary) -> bool:
		if host.call("has", "tally"):
			host.call("toast", "Number 4,511", "It is there already, at the end of the last row, and it is the only bright one. The first on the wall is green all over. Between the two of them eleven hooks are empty, and the wood behind them is paler. I have reported this wall every year as a number, and the number was right. I had thought of it as a drawer.", 12.0)
		else:
			host.call("toast", "Four thousand five hundred and ten", "They hang in the order in which they came. The first is green all over. Eleven hooks are empty, and the wood behind them is paler. I have reported this wall every year as a number, and the number was right. I had thought of it as a drawer.", 11.0)
		return true, {"sub": "A tag for every petition that is still being considered", "reach": 2.6})


## what has come down last, on the bench of a dispatch: three capsules in a tray under a lamp of the desks' kind, and the one on top is open, with its
## paper looking out. (One was asked to read the top capsule, and there was none to be seen)
static func _came_down(k: Kit, z: Node3D, at: Vector3, open: bool) -> void:
	k.push(Transform3D(Basis.IDENTITY, at))
	k.bx("wood", -0.29, 0.0, 0.185, 0.09, 0.010, 0.375, 0.002, "b")
	for q: Array in [[-0.29, 0.185, 0.09, 0.193], [-0.29, 0.367, 0.09, 0.375], [-0.29, 0.193, -0.282, 0.367], [0.082, 0.193, 0.09, 0.367]]:
		k.bx("brass", q[0], 0.010, q[1], q[2], 0.024, q[3], 0.0, "b")
	for q: Array in [[0.244, 0.046, 0.0], [0.318, 0.046, 0.7], [0.281, 0.110, 0.3]]:
		var top: bool = q[1] > 0.1
		k.push(Transform3D(Basis(Vector3.RIGHT, q[2]), Vector3(-0.10, q[1], q[0])))
		k.tube("brass", PackedVector3Array([Vector3(-0.112, 0, 0), Vector3(0.112, 0, 0)]), 0.0315, 20, true)
		k.tube("parch", PackedVector3Array([Vector3(-0.050, 0, 0), Vector3(0.050, 0, 0)]), 0.0320, 20)
		for e: float in [-1.0, 1.0]:
			if top and open and e > 0.0:
				k.tube("parch", PackedVector3Array([Vector3(0.100, 0, 0), Vector3(0.176, 0, 0)]), 0.0225, 16, true)
				k.tube("parch", PackedVector3Array([Vector3(0.100, 0, 0), Vector3(0.171, 0, 0)]), 0.0150, 12, true)
				continue
			k.tube("velv", PackedVector3Array([Vector3(e * 0.094, 0, 0), Vector3(e * 0.108, 0, 0)]), 0.0365, 20, true)
			k.tube("brass", PackedVector3Array([Vector3(e * 0.108, 0, 0), Vector3(e * 0.130, 0, 0)]), 0.0345, 20, true)
		k.pop()
	if open:      # (its lid)
		k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.16, 0.0, 0.40)))
		k.lathe("brass", PackedVector2Array([Vector2(0.0365, 0.0), Vector2(0.0365, 0.012), Vector2(0.0345, 0.012), Vector2(0.0345, 0.034), Vector2(0.030, 0.038), Vector2(0.0, 0.038)]), 20)
		k.pop()
	k.put(Parts.desk_lamp(k), Transform3D(Basis(Vector3.UP, 0.12), Vector3(0.06, 0.0, 0.06)))
	k.pop()
	z.call("omni", at + Vector3(0.0, 0.30, 0.22), Color(1.0, 0.72, 0.42).lerp(Color(0.62, 1.0, 0.72), 0.25), 0.24, 1.9, {"att": 1.0, "fog": 0.0, "far": 34.0, "spec": 0.15, "name": "Bench"})


static func _light(z: Node3D) -> void:
	var gr := Color(0.62, 1.0, 0.72)
	var am := Color(1.0, 0.72, 0.42)
	for s: float in [-1.0, 1.0]:
		for c in 3:
			for j in 5:
				z.call("omni", Vector3(s * (4.0 + 2.55 * c), 1.15, -7.0 - 5.4 * j), am.lerp(gr, 0.55), 0.42, 3.8, {"att": 1.0, "fog": 0.5, "far": 45.0, "spec": 0.05})
	z.call("area", Vector3(0, TOP + 1.1, -18.0), Vector3(0, -1, 0), 3.6, 31.0, am, 0.045, 22.0, {"shadow": true, "fog": 0.8, "spec": 0.0})
	# what the high windows give: a long soft light behind each row of them, down across the hall onto the shelves on the other side
	var wn := Color(1.0, 0.83, 0.61)
	for s: float in [-1.0, 1.0]:
		z.call("area", Vector3(s * (HX - 0.35), 11.3, -18.0), Vector3(-s, -0.28, 0), 33.0, 2.0, wn, 0.075, 30.0, {"fog": 0.5, "spec": 0.0, "name": "Windows"})
	z.call("area", Vector3(0, 11.3, HZ + 0.35), Vector3(0, -0.28, 1), 27.0, 2.0, wn, 0.06, 34.0, {"fog": 0.5, "spec": 0.0, "name": "Windows"})
	# the way on: two lamps under the gallery, close against the leaves of the Paper Gate, so that its panels stand out of the dark
	for s: float in [-1.0, 1.0]:
		z.call("spot", Vector3(s * 1.15, 4.38, HZ + 1.15), Vector3(s * 0.75, 0.2, HZ - 0.35), am, 3.0, 6.5, 40.0, {"fog": 0.6, "spec": 0.35, "name": "OnTheGate"})
	for s: float in [-1.0, 1.0]:
		for i in 3:
			z.call("omni", Vector3(s * (HX - 1.6), 3.6, -7.5 - 10.5 * i), am, 0.26, 7.0, {"att": 1.2, "fog": 0.4, "far": 50.0})
			z.call("omni", Vector3(s * (HX - 1.6), GY + 3.4, -7.5 - 10.5 * i), am, 0.22, 7.0, {"att": 1.2, "fog": 0.4, "far": 50.0})
	z.call("spot", Vector3(0, 10.5, HZ + 7.0), Vector3(0, GY + 1.6, HZ + 0.8), am, 2.4, 12.0, 26.0, {"shadow": true, "fog": 0.6})
	for i in 3:
		z.call("omni", Vector3(0, 3.4, HZ - 4.4 - 4.0 * i), am, 0.5, 5.0, {"far": 40.0})
	z.call("omni", Vector3(0, 1.3, HZ - 8.0), am.lerp(Color.WHITE, 0.35), 0.30, 13.0, {"att": 0.5, "fog": 0.0, "far": 40.0, "spec": 0.0, "nogi": true, "name": "Passage"})      # (what its six lamps throw back between two pale walls)
	z.call("bounce", Vector3(0, 7.2, -18.0), Vector3(31.5, 16.0, 37.0), {"interior": true, "energy": 0.30, "prop": 0.4})
	z.call("probe", Vector3(0, 7.0, -18.0), Vector3(30.0, 14.0, 36.0), {"off": Vector3(0, -3.0, 4.0)})
	z.call("dust", Vector3(0, 5.0, -18.0), Vector3(26, 9, 32), 240, Color(1.0, 0.85, 0.6))
