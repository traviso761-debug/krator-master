extends RefCounted
## The Great Tree of Skyroost: one colossal hypertree (212 m) with the Wingclaw clan's town wound round it. Four ring
## decks on the trunk (34, 72, 110, 148 m) joined by a continuous spiral ramp from the ground; limbs from each tier
## with hut platforms on them and rope bridges out to them; a lift from the ground to every deck and the rookery;
## the rookery at 190 m on the crown limbs, open to the sky, with perch bars and launch spars; the mast above it.
##
## The plan (decks, platforms, bridges, ramps, lift stops) is plain data built first, so the tests read the same
## numbers the meshes and colliders were made from.
##
##   var t := SkTree.new(base_point)
##   t.build(parent)          # meshes, colliders, the lift
##   t.step(dt)               # the lift's travel

const MyMesh := preload("res://mycelia/my_mesh.gd")
const SB := preload("res://skyroost/sk_build.gd")

const H := 212.0
const TIERS := [34.0, 72.0, 110.0, 148.0]
const DECK_W := 6.0
const ROOK_Y := 190.0
const ROOK_R := 18.5
const RAMP_W := 2.4
const LIFT_A := PI            # the lift stands on the west side (towards the river)
const LIFT_R := 21.0
const JUNCTION_A := PI * 0.5  # where each ramp turn arrives at a deck (south)
const DEPART_A := PI * 1.5    # where the next turn leaves it (north)
const RAMP_GROUND_R := 36.0

var base: Vector3
var decks: Array = []        # {y, r_in, r_out}
var platforms: Array = []    # {ctr, r, limb}
var bridges: Array = []      # {a, b, w}
var ramps: Array = []        # [Array of points along the ramp's centre line]
var struts: Array = []       # [foot, top] of each strut from the trunk to a ramp (drawn by _ramps): some come up through the deck below it
var lift_stops: Array = []   # deck heights (world y) the lift serves
var limbs: Array = []        # {pts: [Vector3], rads: [float]}
var rookery: Dictionary = {}
var body: StaticBody3D
var lift_body: AnimatableBody3D
var lift_y := 0.0
var _lift_t := 0.0
var _lift_i := 0
var _lift_dir := 1
var _lift_wait := 3.0
var tris := 0
var clumps := 0


func _init(at: Vector3) -> void:
	base = at
	_plan()


## The trunk's radius at height y above the base (the buttresses are added on top of this).
static func trunk_r(y: float) -> float:
	var t := clampf(y / H, 0.0, 1.0)
	return lerpf(13.0, 1.2, pow(t, 0.8)) + 4.0 * exp(-y / 9.0)


func _ring(a: float, r: float, y: float) -> Vector3:
	return base + Vector3(cos(a) * r, y, sin(a) * r)


# ------------------------------------------------------------------------------------------------------------------
# The plan

func _plan() -> void:
	for y: float in TIERS:
		var ri := trunk_r(y)
		decks.append({"y": base.y + y, "r_in": ri - 0.6, "r_out": ri + DECK_W})
	# the spiral ramp: from the ground outside the buttresses, a turn and a fifth to the first deck; then a turn and a
	# half a tier, leaving each deck on the far side (DEPART_A) and arriving at JUNCTION_A, just outside the rim (a
	# single turn a tier would climb at 26 degrees where the trunk is thin)
	var prev_y := 0.0
	var prev_r := RAMP_GROUND_R
	for k in TIERS.size():
		var y1: float = TIERS[k]
		var r1: float = (decks[k]["r_out"] as float) + RAMP_W * 0.5 + 0.15
		var turns := 1.2 if k == 0 else 1.5
		var r0 := prev_r
		var pts: Array = []
		var n := int(48.0 * turns)
		for i in n + 1:
			var t := float(i) / float(n)
			var a := JUNCTION_A - TAU * turns * (1.0 - t)
			var r := lerpf(r0, r1, t)
			var y := lerpf(prev_y, y1, t)
			pts.append(_ring(a, r, y))
		ramps.append(pts)
		prev_y = y1
		prev_r = r1
	# limbs: five a tier, kept out of the ramp's junction and the lift's side
	var rng := RandomNumberGenerator.new()
	rng.seed = 4401
	for k in TIERS.size():
		# under the deck: the limb's top must clear the deck's planks where it passes beneath the rim
		var y: float = TIERS[k] - 4.6
		var allowed := _allowed_angles(5, k * 0.37)
		for j in allowed.size():
			var a: float = allowed[j]
			var L := rng.randf_range(48.0, 64.0) * lerpf(1.0, 0.7, float(k) / 3.0)
			var rise := rng.randf_range(10.0, 16.0)
			var limb := _limb(a, y, L, rise, lerpf(2.8, 2.0, float(k) / 3.0))
			limbs.append(limb)
			# a hut platform on two or three of each tier's limbs
			if j % 2 == 0:
				var s := 0.64
				var idx := int(s * float((limb["pts"] as Array).size() - 1))
				var p: Vector3 = limb["pts"][idx]
				var rr: float = limb["rads"][idx]
				var pr := 6.0
				var ctr := p + Vector3(0, rr + 0.25, 0)
				platforms.append({"ctr": ctr, "r": pr, "tier": k, "a": a})
				# the bridge from the ring deck's rim out to the platform's rim
				var d: Dictionary = decks[k]
				var from := _ring(a, float(d["r_out"]) - 0.3, TIERS[k])
				var dir := Vector3(ctr.x - from.x, 0.0, ctr.z - from.z).normalized()
				var to := ctr - dir * (pr - 0.3)
				bridges.append({"a": from, "b": to, "w": 1.6, "sag": 0.6})
	# bridges between neighbouring platforms of one tier, when close enough
	for i in platforms.size():
		for j in range(i + 1, platforms.size()):
			var pa: Dictionary = platforms[i]
			var pb: Dictionary = platforms[j]
			if int(pa["tier"]) != int(pb["tier"]):
				continue
			var ca: Vector3 = pa["ctr"]
			var cb: Vector3 = pb["ctr"]
			var dist := Vector2(ca.x - cb.x, ca.z - cb.z).length()
			if dist < 52.0:
				var dir := Vector3(cb.x - ca.x, 0.0, cb.z - ca.z).normalized()
				bridges.append({"a": ca + dir * (float(pa["r"]) - 0.3), "b": cb - dir * (float(pb["r"]) - 0.3), "w": 1.4,
						"sag": 1.2})
	# the crown limbs carrying the rookery
	for j in 7:
		var a := LIFT_A + TAU * (float(j) + 0.5) / 7.0
		# leaving the trunk 9 m under the rookery, passing just under its rim, rising on beyond it
		var limb := _limb(a, ROOK_Y - 9.4, 30.0, 18.0, 2.2)
		limbs.append(limb)
	rookery = {"y": base.y + ROOK_Y, "r_in": trunk_r(ROOK_Y) - 0.4, "r_out": ROOK_R}
	lift_stops = [base.y + 0.0]
	for d: Dictionary in decks:
		lift_stops.append(float(d["y"]))
	lift_stops.append(base.y + ROOK_Y)


## Up to n angles spread over the arcs the ramp leaves free. A turn and a half a tier means the arriving ramp passes
## within a walker's height of the limbs for the last 112 degrees before JUNCTION_A, so limbs keep to
## [JUNCTION_A + 15, JUNCTION_A + 248]; within that, not by the lift (26 either side) nor over the next turn's low
## start beyond DEPART_A (-14 to +52).
func _allowed_angles(n: int, phase: float) -> Array:
	var cands: Array = []
	var a0 := JUNCTION_A + deg_to_rad(15.0)
	var a1 := JUNCTION_A + deg_to_rad(248.0)
	var steps := 72
	for k in steps + 1:
		var aa := lerpf(a0, a1, float(k) / float(steps))
		if absf(wrapf(aa - LIFT_A, -PI, PI)) < deg_to_rad(26.0):
			continue
		var dd := wrapf(aa - DEPART_A, -PI, PI)
		if dd > deg_to_rad(-14.0) and dd < deg_to_rad(52.0):
			continue
		cands.append(aa)
	# n picks spread evenly through the free candidates, shifted a little a tier
	var out: Array = []
	for j in n:
		var f := (float(j) + 0.5 + (phase - 0.5) * 0.5) / float(n)
		out.append(cands[clampi(int(f * float(cands.size())), 0, cands.size() - 1)])
	return out


## A limb from the trunk's surface at angle a and height y: out L metres, rising `rise`, tapering from r0.
func _limb(a: float, y: float, L: float, rise: float, r0: float) -> Dictionary:
	var out := Vector3(cos(a), 0.0, sin(a))
	var start := base + out * (trunk_r(y) - 1.5) + Vector3(0, y, 0)
	var pts: Array = []
	var rads: Array = []
	var n := 12
	for i in n + 1:
		var t := float(i) / float(n)
		var s := L * t
		var side := out.cross(Vector3.UP) * sin(t * 2.6 + a * 3.0) * 2.0 * t
		pts.append(start + out * s + Vector3(0, rise * pow(t, 1.4), 0) + side)
		rads.append(lerpf(r0, 0.45, pow(t, 0.8)))
	return {"pts": pts, "rads": rads, "a": a}


# ------------------------------------------------------------------------------------------------------------------
# Building

func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "GreatTree"
	parent.add_child(root)
	body = StaticBody3D.new()
	body.name = "TreeBody"
	root.add_child(body)
	var bark := MyMesh.buf()
	var wood := MyMesh.buf()
	var plank := MyMesh.buf()
	var rope := MyMesh.buf()
	var thatch := MyMesh.buf()
	var hut_wall := MyMesh.buf()
	var totem := MyMesh.buf()
	_trunk_and_roots(bark, totem)
	_limbs(bark)
	_decks(plank, wood, rope)
	_ramps(plank, wood, rope)
	_platforms(plank, wood, rope, thatch, hut_wall)
	_bridges(plank, rope)
	_rookery(plank, wood, rope, thatch)
	_lift_frame(wood, rope)
	var mesh := MyMesh.build([
			[bark, MyMesh.body("bark.kapok", 0.9, Vector2(1, 1))],
			[totem, MyMesh.body("wood.totem.adzed", 0.86)],
			[wood, MyMesh.body("wood.log.carved", 0.86)],
			[plank, MyMesh.body("wood.weathered_brown_planks", 0.86)],
			[rope, MyMesh.body("wood.lash", 0.9)],
			[thatch, MyMesh.body("roof.thatch", 0.92)],
			[hut_wall, MyMesh.body("reed.mat.woven", 0.9)]])
	var mi := MeshInstance3D.new()
	mi.name = "TreeMesh"
	mi.mesh = mesh
	root.add_child(mi)
	for s in mesh.get_surface_count():
		tris += mesh.surface_get_array_index_len(s) / 3
	_canopy(root)
	_lift(root)


func _trunk_and_roots(bark: Dictionary, totem: Dictionary) -> void:
	var pts: Array = []
	var rads: Array = []
	var cols: Array = []
	var n := 44
	for i in n + 1:
		var y := -3.0 + (H + 3.0) * float(i) / float(n)
		# a slight sway in the trunk's line, so it is not a turned post
		# straight: the decks, the ramp and the lift are all centred on this axis
		pts.append(base + Vector3(0, y, 0))
		rads.append(trunk_r(maxf(0.0, y)))
		cols.append(MyMesh.lin("#8a7a66").lerp(MyMesh.lin("#b3a58e"), float(i) / float(n)))
	MyMesh.tube(bark, pts, rads, cols, 40, 6.0, 0.08, 13, 0.07, true)
	# buttress roots: tall fins from the flare out over the ground
	var nb := 11
	for i in nb:
		var a := TAU * float(i) / float(nb) + 0.21 * sin(float(i) * 3.7)
		var out := Vector3(cos(a), 0.0, sin(a))
		var reach := 26.0 + 6.0 * sin(float(i) * 5.1)
		var top_y := 14.0 + 4.0 * cos(float(i) * 2.3)
		var fin_pts: Array = []
		var fin_r: Array = []
		var fin_c: Array = []
		for k in 9:
			var t := float(k) / 8.0
			var r := lerpf(trunk_r(top_y) - 2.0, reach, t)
			var y := top_y * pow(1.0 - t, 1.6) - 1.2 * t
			fin_pts.append(base + out * r + Vector3(0, y, 0))
			fin_r.append(lerpf(3.2, 0.7, t))
			fin_c.append(MyMesh.lin("#7d6e5a"))
		MyMesh.tube(bark, fin_pts, fin_r, fin_c, 12, 2.0, 0.1, 0, 0.0, true)
		for k in fin_pts.size() - 1:
			SB.beam_collider(body, fin_pts[k], fin_pts[k + 1], float(fin_r[k]) * 1.4, float(fin_r[k]) * 1.4)
	# the totem band on the mast above the rookery
	var tp: Array = []
	var tr: Array = []
	var tc: Array = []
	for i in 6:
		var y := ROOK_Y + 3.0 + float(i) * 3.0
		tp.append(base + Vector3(0, y, 0))
		tr.append(trunk_r(y) + 0.15)
		tc.append(MyMesh.lin("#d8c8a8"))
	MyMesh.tube(totem, tp, tr, tc, 24, 2.0, 0.25, 0, 0.0, false)
	# trunk colliders: cylinders a segment
	var seg := 8.0
	var y0 := -2.0
	while y0 < H:
		var r := trunk_r(y0 + seg * 0.5)
		SB.cyl_collider(body, base + Vector3(0, y0 + seg * 0.5, 0), r, seg)
		y0 += seg


func _limbs(bark: Dictionary) -> void:
	for limb: Dictionary in limbs:
		var pts: Array = limb["pts"]
		var rads: Array = limb["rads"]
		var cols: Array = []
		for i in pts.size():
			cols.append(MyMesh.lin("#8a7b66").lerp(MyMesh.lin("#a39580"), float(i) / float(pts.size())))
		MyMesh.tube(bark, pts, rads, cols, 14, 3.0, 0.12, 0, 0.0, true)
		for i in pts.size() - 1:
			SB.beam_collider(body, pts[i], pts[i + 1], float(rads[i]) * 1.5, float(rads[i]) * 1.5)
		# side branches near the tip, and the twigs the leaves hang on
		var a: float = limb["a"]
		var out := Vector3(cos(a), 0.0, sin(a))
		var side := out.cross(Vector3.UP)
		for f: float in [0.45, 0.82]:
			for s: float in [-1.0, 1.0]:
				var i0 := int(float(pts.size() - 1) * f)
				var p0: Vector3 = pts[i0]
				var dir := (out * 0.6 + side * s * 0.8 + Vector3(0, 0.45, 0)).normalized()
				var bl := 10.0 + 6.0 * f
				var bp := [p0, p0 + dir * bl * 0.5 + Vector3(0, 1.0, 0), p0 + dir * bl + Vector3(0, 2.5, 0)]
				var r0: float = float(rads[i0]) * 0.55
				MyMesh.tube(bark, bp, [r0, r0 * 0.6, r0 * 0.25], [cols[i0], cols[i0], cols[i0]], 8, 1.0, 0.15, 0, 0.0, true)
				limb.get_or_add("tips", []).append(bp[2])
				(limb["tips"] as Array).append(bp[1])
		(limb.get_or_add("tips", []) as Array).append(pts[pts.size() - 1])


func _decks(plank: Dictionary, wood: Dictionary, rope: Dictionary) -> void:
	var col := MyMesh.lin("#b49a78")
	for k in decks.size():
		var d: Dictionary = decks[k]
		var c := Vector3(base.x, float(d["y"]), base.z)
		SB.disc_deck(plank, c, float(d["r_in"]), float(d["r_out"]), 0.35, col)
		# brackets under the deck, into the trunk
		for i in 12:
			var a := TAU * float(i) / 12.0
			var o := Vector3(cos(a), 0, sin(a))
			SB.beam(wood, c + o * (float(d["r_in"]) - 0.5) + Vector3(0, -3.6, 0), c + o * (float(d["r_out"]) - 0.4) + Vector3(0, -0.4, 0),
					0.35, 0.35, MyMesh.lin("#8a7458"))
		var gaps := [JUNCTION_A, LIFT_A]
		if k < decks.size() - 1:
			gaps.append(DEPART_A)
		for p: Dictionary in platforms:
			if int(p["tier"]) == k:
				gaps.append(float(p["a"]))
		SB.rail(wood, rope, c, float(d["r_out"]) - 0.15, gaps, MyMesh.lin("#8a7458"), MyMesh.lin("#c8b48a"))
		SB.cyl_collider(body, c - Vector3(0, 0.2, 0), float(d["r_out"]), 0.4)
		_rail_colliders(c, float(d["r_out"]) - 0.15, gaps)


func _rail_colliders(c: Vector3, r: float, gaps: Array) -> void:
	var n := maxi(8, int(TAU * r / 2.4))
	for i in n:
		var a0 := TAU * float(i) / float(n)
		var a1 := TAU * float(i + 1) / float(n)
		var mid := (a0 + a1) * 0.5
		var blocked := false
		for g: float in gaps:
			if absf(wrapf(mid - g, -PI, PI)) * r < 1.7:
				blocked = true
		if blocked:
			continue
		SB.beam_collider(body, c + Vector3(cos(a0) * r, 0.6, sin(a0) * r), c + Vector3(cos(a1) * r, 0.6, sin(a1) * r), 0.15, 1.2)


func _ramps(plank: Dictionary, wood: Dictionary, rope: Dictionary) -> void:
	var col := MyMesh.lin("#a88e6c")
	for pts: Array in ramps:
		for i in pts.size() - 1:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			# treads: three slats a segment, laid across the ramp
			var dir := (b - a).normalized()
			var out := Vector3(a.x - base.x, 0, a.z - base.z).normalized()
			for s in 3:
				var p := a.lerp(b, (float(s) + 0.5) / 3.0)
				# x across the ramp, z along it, y = z x x (flipped across when that points down)
				var bx := out
				var by := dir.cross(bx).normalized()
				if by.y < 0.0:
					bx = -out
					by = dir.cross(bx).normalized()
				var basis := Basis(bx, by, dir)
				SB.box(plank, Transform3D(basis, p), Vector3(RAMP_W, 0.1, a.distance_to(b) / 3.0 - 0.05), col, 0.6)
			SB.beam_collider(body, a - Vector3(0, 0.08, 0), b - Vector3(0, 0.08, 0), RAMP_W, 0.18)
			# the outer rail (rope on posts) and its collider; the inner side is open to the trunk's brackets
			var pa := a + out * (RAMP_W * 0.5)
			var pb := b + out * (RAMP_W * 0.5)
			SB.box(wood, Transform3D(Basis(Vector3.UP, 0.0), pa + Vector3(0, 0.55, 0)), Vector3(0.12, 1.1, 0.12), MyMesh.lin("#8a7458"))
			MyMesh.tube(rope, [pa + Vector3(0, 1.0, 0), pb + Vector3(0, 1.0, 0)], [0.035, 0.035],
					[MyMesh.lin("#c8b48a"), MyMesh.lin("#c8b48a")], 5, 1.0, 1.0, 0, 0.0, false)
			SB.beam_collider(body, pa + Vector3(0, 0.6, 0), pb + Vector3(0, 0.6, 0), 0.15, 1.2)
			# stringers: a beam under each edge, so the walk reads as a built structure, not a ribbon
			var inn := out * (RAMP_W * 0.5 - 0.15)
			for e: Vector3 in [inn, -inn]:
				SB.beam(wood, a + e - Vector3(0, 0.3, 0), b + e - Vector3(0, 0.3, 0), 0.22, 0.4, MyMesh.lin("#7d6850"))
			# supports every other segment: near the trunk a strut down to it; out over the roots (the ground turn) a
			# post to the ground with a knee brace, and a collider for it
			if i % 2 == 0:
				var tr := trunk_r(a.y - base.y)
				var radial := Vector2(a.x - base.x, a.z - base.z).length()
				var gap_to_trunk := radial - tr
				var under := a - Vector3(0, 0.45, 0)
				if gap_to_trunk < 11.0:
					var anchor := Vector3(base.x, a.y - 3.0 - gap_to_trunk * 0.7, base.z) + out * (tr - 0.4)
					SB.beam(wood, anchor, under - out * (RAMP_W * 0.5 - 0.2), 0.3, 0.3, MyMesh.lin("#8a7458"))
					SB.beam(wood, anchor, under + out * (RAMP_W * 0.5 - 0.2), 0.22, 0.22, MyMesh.lin("#8a7458"))
					struts.append([anchor, under - out * (RAMP_W * 0.5 - 0.2)])
					struts.append([anchor, under + out * (RAMP_W * 0.5 - 0.2)])
				else:
					var foot := Vector3(under.x, base.y - 0.5, under.z) + out * (RAMP_W * 0.5 - 0.3)
					var top := under + out * (RAMP_W * 0.5 - 0.3)
					SB.beam(wood, foot, top, 0.34, 0.34, MyMesh.lin("#7d6850"))
					SB.beam_collider(body, foot, top, 0.34, 0.34)
					var foot2 := Vector3(under.x, base.y - 0.5, under.z) - out * (RAMP_W * 0.5 - 0.3)
					var top2 := under - out * (RAMP_W * 0.5 - 0.3)
					SB.beam(wood, foot2, top2, 0.3, 0.3, MyMesh.lin("#7d6850"))
					SB.beam_collider(body, foot2, top2, 0.3, 0.3)
					# cross-brace between the pair, and a cross-tie under the walk
					if top.y - foot.y > 3.0:
						SB.beam(wood, foot + Vector3(0, 0.5, 0), top2 - Vector3(0, 0.6, 0), 0.16, 0.16, MyMesh.lin("#8a7458"))
					SB.beam(wood, top - Vector3(0, 0.2, 0), top2 - Vector3(0, 0.2, 0), 0.25, 0.3, MyMesh.lin("#7d6850"))


func _platforms(plank: Dictionary, wood: Dictionary, rope: Dictionary, thatch: Dictionary, hut_wall: Dictionary) -> void:
	for p: Dictionary in platforms:
		var c: Vector3 = p["ctr"]
		var r: float = p["r"]
		SB.disc_deck(plank, c, 0.0, r, 0.3, MyMesh.lin("#b49a78"))
		SB.cyl_collider(body, c - Vector3(0, 0.2, 0), r, 0.4)
		# the hut, its door facing the bridge from the trunk
		var to_trunk := atan2(base.z - c.z, base.x - c.x)
		SB.hut(hut_wall, thatch, c, 3.0, 2.5, to_trunk, MyMesh.lin("#c9b48c"), MyMesh.lin("#b89c66"))
		_hut_colliders(c, 3.0, 2.5, to_trunk)
		# the rail, open towards the trunk's bridge and the neighbours'
		var gaps := [to_trunk]
		for b: Dictionary in bridges:
			for end: Vector3 in [b["a"], b["b"]]:
				if Vector2(end.x - c.x, end.z - c.z).length() < r + 0.5 and absf(end.y - c.y) < 1.0:
					gaps.append(atan2(end.z - c.z, end.x - c.x))
		SB.rail(wood, rope, c, r - 0.15, gaps, MyMesh.lin("#8a7458"), MyMesh.lin("#c8b48a"))
		_rail_colliders(c, r - 0.15, gaps)


func _hut_colliders(c: Vector3, r: float, wh: float, door: float) -> void:
	var n := 10
	for i in n:
		var a0 := TAU * float(i) / float(n)
		var a1 := TAU * float(i + 1) / float(n)
		if absf(wrapf((a0 + a1) * 0.5 - door, -PI, PI)) < 0.45:
			continue
		SB.beam_collider(body, c + Vector3(cos(a0) * r, wh * 0.5, sin(a0) * r), c + Vector3(cos(a1) * r, wh * 0.5, sin(a1) * r), 0.2, wh)


func _bridges(plank: Dictionary, rope: Dictionary) -> void:
	for b: Dictionary in bridges:
		var walk := SB.rope_bridge(plank, rope, b["a"], b["b"], float(b["w"]), float(b["sag"]), MyMesh.lin("#b0946e"),
				MyMesh.lin("#c8b48a"))
		b["walk"] = walk
		var fwd := ((b["b"] as Vector3) - (b["a"] as Vector3)).normalized()
		var side := fwd.cross(Vector3.UP).normalized()
		for i in walk.size() - 1:
			var p: Vector3 = walk[i]
			var q: Vector3 = walk[i + 1]
			SB.beam_collider(body, p - Vector3(0, 0.06, 0), q - Vector3(0, 0.06, 0), float(b["w"]), 0.12)
			for s: float in [-1.0, 1.0]:
				var off := side * (float(b["w"]) * 0.5 + 0.08) * s
				SB.beam_collider(body, p + off + Vector3(0, 0.6, 0), q + off + Vector3(0, 0.6, 0), 0.1, 1.1)


func _rookery(plank: Dictionary, wood: Dictionary, rope: Dictionary, thatch: Dictionary) -> void:
	var c := Vector3(base.x, float(rookery["y"]), base.z)
	var ri: float = rookery["r_in"]
	SB.disc_deck(plank, c, ri, ROOK_R, 0.5, MyMesh.lin("#b8a07c"))
	SB.cyl_collider(body, c - Vector3(0, 0.25, 0), ROOK_R, 0.5)
	# joists out to the crown limbs below
	for i in 14:
		var a := TAU * float(i) / 14.0
		var o := Vector3(cos(a), 0, sin(a))
		SB.beam(wood, c + o * (ri + 0.3) + Vector3(0, -0.8, 0), c + o * (ROOK_R - 0.3) + Vector3(0, -0.8, 0), 0.45, 0.6,
				MyMesh.lin("#7d6850"))
	# perch bars: thick logs on low trestles round the rim, eight bays between the spars
	var spar_as: Array = []
	for i in 4:
		spar_as.append(LIFT_A + PI * 0.25 + TAU * float(i) / 4.0)
	rookery["spars"] = []
	for a: float in spar_as:
		var o := Vector3(cos(a), 0, sin(a))
		var root_p := c + o * (ROOK_R - 3.0) + Vector3(0, 0.3, 0)
		var tip := c + o * (ROOK_R + 13.0) + Vector3(0, 1.6, 0)
		SB.beam(wood, root_p, tip, 0.9, 0.7, MyMesh.lin("#8a7050"))
		# a brace under the spar back to the deck's edge
		SB.beam(wood, c + o * (ROOK_R - 0.5) + Vector3(0, -2.5, 0), c + o * (ROOK_R + 6.0) + Vector3(0, 0.6, 0), 0.4, 0.4,
				MyMesh.lin("#7d6850"))
		SB.beam_collider(body, root_p, tip, 1.0, 0.8)
		(rookery["spars"] as Array).append(tip)
	var perches: Array = []
	for i in 8:
		var a := LIFT_A + TAU * (float(i) + 0.5) / 8.0
		var o := Vector3(cos(a), 0, sin(a))
		var side := o.cross(Vector3.UP)
		var p := c + o * (ROOK_R - 3.5)
		for s: float in [-1.0, 1.0]:
			SB.beam(wood, p + side * 2.2 * s, p + side * 2.2 * s + Vector3(0, 1.2, 0), 0.3, 0.3, MyMesh.lin("#7d6850"))
		var bar_a := p - side * 2.6 + Vector3(0, 1.25, 0)
		var bar_b := p + side * 2.6 + Vector3(0, 1.25, 0)
		MyMesh.tube(wood, [bar_a, bar_b], [0.22, 0.22], [MyMesh.lin("#8a7050"), MyMesh.lin("#8a7050")], 10, 1.0, 0.5, 0, 0.0, true)
		perches.append({"at": p, "yaw": atan2(o.x, o.z)})
	rookery["perches"] = perches
	# a thatched ring roof round the trunk: shade for the keepers, 5 m up on posts
	var roof_y := c.y + 5.0
	for i in 10:
		var a := TAU * float(i) / 10.0
		SB.beam(wood, c + Vector3(cos(a) * 7.5, 0.0, sin(a) * 7.5), c + Vector3(cos(a) * 7.5, 5.0, sin(a) * 7.5), 0.3, 0.3,
				MyMesh.lin("#7d6850"))
		SB.cyl_collider(body, c + Vector3(cos(a) * 7.5, 2.5, sin(a) * 7.5), 0.18, 5.0)
	var tr := trunk_r(ROOK_Y + 6.0)
	MyMesh.lathe(thatch, [Vector2(9.5, roof_y - c.y - 0.4), Vector2(tr + 0.3, roof_y - c.y + 2.6)],
			[MyMesh.lin("#b0945e"), MyMesh.lin("#c0a46c")], 40, c, Vector3.UP, false, false, 6.0, 0.6)
	MyMesh.lathe(thatch, [Vector2(9.5, roof_y - c.y - 0.4), Vector2(tr + 0.3, roof_y - c.y + 2.2)],
			[MyMesh.lin("#6a5838"), MyMesh.lin("#6a5838")], 40, c, Vector3.UP, true, false, 6.0, 0.6)
	var gaps := [LIFT_A]
	for a: float in spar_as:
		gaps.append(a)
	SB.rail(wood, rope, c, ROOK_R - 0.15, gaps, MyMesh.lin("#8a7458"), MyMesh.lin("#c8b48a"), 3.0)
	_rail_colliders(c, ROOK_R - 0.15, gaps)


## The lift: a timber tower on the west side from the ground to the rookery, landings to every deck.
func _lift_frame(wood: Dictionary, rope: Dictionary) -> void:
	var o := Vector3(cos(LIFT_A), 0, sin(LIFT_A))
	var side := o.cross(Vector3.UP)
	var c0 := base + o * LIFT_R
	var top := ROOK_Y + 8.0
	for s: float in [-1.0, 1.0]:
		for f: float in [-1.0, 1.0]:
			var p := c0 + side * 1.9 * s + o * 1.9 * f
			SB.beam(wood, p + Vector3(0, -1.0, 0), p + Vector3(0, top, 0), 0.4, 0.4, MyMesh.lin("#7d6850"))
			SB.beam_collider(body, p + Vector3(0, -1.0, 0), p + Vector3(0, top, 0), 0.4, 0.4)
	# cross-bracing every 12 m, and the head beam with its sheave
	var y := 6.0
	while y < top:
		# on the two side faces only: the inner face takes the landings, the outer is the cage's door
		for s: float in [-1.0, 1.0]:
			SB.beam(wood, c0 + side * 1.9 * s + o * 1.9 + Vector3(0, y, 0), c0 + side * 1.9 * s - o * 1.9 + Vector3(0, y + 8.0, 0),
					0.18, 0.18, MyMesh.lin("#7d6850"))
		y += 12.0
	SB.beam(wood, c0 - side * 2.2 + Vector3(0, top, 0), c0 + side * 2.2 + Vector3(0, top, 0), 0.6, 0.6, MyMesh.lin("#7d6850"))
	MyMesh.tube(rope, [c0 + Vector3(0, top, 0), c0 + Vector3(0, 1.0, 0)], [0.06, 0.06], [MyMesh.lin("#c8b48a"), MyMesh.lin("#c8b48a")],
			6, 1.0, 0.5, 0, 0.0, false)
	# landings: a plank stub from each deck's rim (and the rookery's) to the tower's inner face
	var stops := []
	for d: Dictionary in decks:
		stops.append([float(d["y"]), float(d["r_out"])])
	stops.append([float(rookery["y"]), ROOK_R])
	for st: Array in stops:
		var yy: float = st[0]
		var r_out: float = st[1]
		var a := Vector3(base.x, yy, base.z) + o * (r_out - 0.5)
		var b := Vector3(base.x, yy, base.z) + o * (LIFT_R - 1.75)
		if a.distance_to(b) > 0.3:
			SB.beam(wood, a - Vector3(0, 0.15, 0), b - Vector3(0, 0.15, 0), 2.4, 0.3, MyMesh.lin("#a88e6c"))
			SB.beam_collider(body, a - Vector3(0, 0.15, 0), b - Vector3(0, 0.15, 0), 2.4, 0.3)
	var g := Vector3(c0.x, base.y, c0.z)
	SB.box(wood, Transform3D(Basis(), g + Vector3(0, -0.3, 0)), Vector3(5.0, 0.6, 5.0), MyMesh.lin("#8a7458"))


func _lift(root: Node3D) -> void:
	var o := Vector3(cos(LIFT_A), 0, sin(LIFT_A))
	lift_body = AnimatableBody3D.new()
	lift_body.name = "LiftCage"
	lift_body.sync_to_physics = true
	root.add_child(lift_body)
	lift_y = float(lift_stops[0])
	lift_body.global_position = base + o * LIFT_R + Vector3(0, lift_y - base.y, 0)
	var B := MyMesh.buf()
	var Br := MyMesh.buf()
	var col := MyMesh.lin("#a88e6c")
	SB.box(B, Transform3D(Basis(), Vector3(0, -0.15, 0)), Vector3(3.2, 0.3, 3.2), col)
	for s: float in [-1.0, 1.0]:
		for f: float in [-1.0, 1.0]:
			SB.box(B, Transform3D(Basis(), Vector3(1.5 * s, 1.2, 1.5 * f)), Vector3(0.15, 2.4, 0.15), MyMesh.lin("#7d6850"))
	SB.box(B, Transform3D(Basis(), Vector3(0, 2.45, 0)), Vector3(3.2, 0.12, 3.2), MyMesh.lin("#7d6850"))
	var mi := MeshInstance3D.new()
	mi.mesh = MyMesh.build([[B, MyMesh.body("wood.weathered_brown_planks", 0.86)], [Br, MyMesh.body("wood.lash", 0.9)]])
	lift_body.add_child(mi)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(3.2, 0.3, 3.2)
	cs.shape = bs
	cs.position = Vector3(0, -0.15, 0)
	lift_body.add_child(cs)


## The lift: waits at each stop, then travels to the next (up to the rookery, then back down), 2.5 m/s.
func step(dt: float) -> void:
	if lift_body == null:
		return
	if _lift_wait > 0.0:
		_lift_wait -= dt
		return
	var target: float = lift_stops[_lift_i + _lift_dir]
	var dy := target - lift_y
	var v := 2.5 * dt
	if absf(dy) <= v:
		lift_y = target
		_lift_i += _lift_dir
		if _lift_i == lift_stops.size() - 1 or _lift_i == 0:
			_lift_dir = -_lift_dir
		_lift_wait = 6.0
	else:
		lift_y += signf(dy) * v
	var p := lift_body.global_position
	p.y = lift_y
	lift_body.global_position = p


## The canopy: leaf clumps on every limb's tips and outer half, one MultiMesh.
func _canopy(root: Node3D) -> void:
	var clump := SB.leaf_clump(16, Vector3(4.2, 2.6, 4.2), 3.4, 77)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = clump
	var xf: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 991
	for limb: Dictionary in limbs:
		var pts: Array = limb["pts"]
		var at: Array = []
		for i in range(int(pts.size() * 0.5), pts.size()):
			at.append(pts[i])
		at.append_array(limb.get("tips", []))
		for p: Vector3 in at:
			for k in 3:
				var off := Vector3(rng.randf_range(-4, 4), rng.randf_range(0.5, 4.5), rng.randf_range(-4, 4))
				var q := p + off
				if _clear_of_walks(q, 5.0):
					var s := rng.randf_range(1.3, 2.3)
					xf.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(s, s, s)), q))
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Canopy"
	mmi.multimesh = mm
	mmi.material_override = SB.leaf_mat("card.broadleaf", Color(0.62, 0.78, 0.48))
	root.add_child(mmi)
	clumps = xf.size()


## True when p is clear of every deck, platform and bridge by `pad` metres (leaves must not fill the walks).
func _clear_of_walks(p: Vector3, pad: float) -> bool:
	for d: Dictionary in decks:
		var dy := p.y - float(d["y"])
		if dy > -2.0 and dy < 4.0 + pad and Vector2(p.x - base.x, p.z - base.z).length() < float(d["r_out"]) + pad:
			return false
	var rc := Vector2(p.x - base.x, p.z - base.z).length()
	# the rookery stays open to the sky: no leaves on or over it, nor in the flyers' way out past the spars
	if p.y > float(rookery["y"]) - 14.0 and rc < ROOK_R + 26.0:
		return false
	for pl: Dictionary in platforms:
		var c: Vector3 = pl["ctr"]
		if p.y > c.y - 2.0 and p.y < c.y + 6.0 + pad and Vector2(p.x - c.x, p.z - c.z).length() < float(pl["r"]) + pad:
			return false
	for b: Dictionary in bridges:
		var a: Vector3 = b["a"]
		var bb: Vector3 = b["b"]
		var ab := bb - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		if p.distance_to(a + ab * t) < pad + 1.0:
			return false
	for pts: Array in ramps:
		for i in range(0, pts.size(), 2):
			if p.distance_to(pts[i]) < pad + 1.5:
				return false
	return true
