extends RefCounted
## THE QUAY AT ITS WATER (kits/xanadu xa_quay; 2026-12-25). The piece is modelled at its own water: its origin is the lake's
## level, its paving 1.18 m over it, its mooring posts' feet, its block's face and its three boats in it. The Xanadu towns
## seated it by a deck they took to be at its origin, 1.05 to 2.4 m over their lakes, and its boats hung in the air.
##
## A town lays its quay's lot with `y` the lake's level, and its builder calls, in this order:
##   XaShore.seat_quays(lots, height)              # before the lots are drawn: each quay slid along its own axis to its berth
##   XaShore.add_quay_colliders(L, body)           # in place of one box over its frontage as high as its derrick
##   XaShore.build_landings(parent, lots, height)  # the steps from its deck to the land behind, its footing in deep water
## A lot with `land_y` and `land_d` lands on masonry the ground does not know of (a platform's top, that far behind the
## quay's back): it is not slid.

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const QUAY := "xa_quay"
const DECK := 1.18              # its paving over the water
const HALF_D := 3.6             # its block's half depth (z, the lake at +z)
const BOAT_Z := 8.2             # its boats' sterns
const KEEL := 0.35              # its boats' draught
const BLOCK_FOOT := -1.5        # its block's underside
const SLIDE := 30.0             # the furthest it is slid
const LAND_W := 5.0             # the landing's width
const LAND_MAX := 30.0          # the longest landing
const RISER := 0.16
const GRADES := [0.27, 0.5, 0.72]   # the landing's pitch, the gentlest that reaches the land


## the height a quay's lot is set at, for a lake at `level`
static func quay_y(level: float) -> float:
	return level


static func is_quay(L: Dictionary) -> bool:
	return str(L.get("key", "")) == QUAY


## the block's half length (the third variant is the long one)
static func half_l(L: Dictionary) -> float:
	return 16.0 if int(L.get("v", 0)) == 2 else 12.0


## the lot's own point (lx, lz) on the ground: its height over the quay's water
static func _over(L: Dictionary, height: Callable, lx: float, lz: float, slide := 0.0) -> float:
	var c := cos(float(L.get("ry", 0.0)))
	var s := sin(float(L.get("ry", 0.0)))
	var z := lz + slide
	return float(height.call(float(L["x"]) + lx * c + z * s, float(L["z"]) - lx * s + z * c)) - float(L["y"])


## how badly a quay slid so far out sits: {earth: the ground's highest over its paving, bed: the highest bed under its boats}
static func berth(L: Dictionary, height: Callable, slide := 0.0) -> Dictionary:
	var hl := half_l(L)
	var earth := -INF
	var bed := -INF
	for i in 9:
		var x := -hl + 2.0 * hl * float(i) / 8.0
		for z: float in [-HALF_D, -1.8, 0.0, 1.8, HALF_D]:
			earth = maxf(earth, _over(L, height, x, z, slide))
	for k in 3:
		for dx: float in [-0.9, 0.9]:
			for z: float in [4.0, 6.0, BOAT_Z]:
				bed = maxf(bed, _over(L, height, -hl + 5.0 + 7.0 * k + dx, z, slide))
	return {"earth": earth, "bed": bed}


static func _fault(B: Dictionary) -> float:
	return maxf(0.0, float(B["earth"]) - (DECK - 0.05)) + maxf(0.0, float(B["bed"]) + KEEL)


## each quay to its berth: out along its own axis until its boats have water under them and no ground stands over its
## paving; where the shore never gives both within SLIDE, where it is least wrong. The lots are moved in place (what is
## planned round them after, piers and docks, sees them where they stand) and marked `water`, so that no terrace is built
## under them. Returns the slides, in metres
static func seat_quays(lots: Array, height: Callable) -> Array:
	var out: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if not is_quay(L):
			continue
		L["water"] = true
		var best := 0.0
		if not L.has("land_y"):
			var bf := INF
			var s := 0.0
			while s <= SLIDE + 0.01:
				var f := _fault(berth(L, height, s))
				if f < bf - 0.02:
					bf = f
					best = s
				if f <= 0.0:
					break
				s += 0.5
			L["x"] = float(L["x"]) + sin(float(L.get("ry", 0.0))) * best
			L["z"] = float(L["z"]) + cos(float(L.get("ry", 0.0))) * best
		out.append(best)
	return out


## the way off the deck: {d: the landing's length (0: the ground meets the deck), y: the land's height over the water
## there, ok}. The walk is the higher of the landing and the ground, so a bank that rises through the steps is walked on
static func landing(L: Dictionary, height: Callable) -> Dictionary:
	if L.has("land_y"):
		return {"d": float(L["land_d"]), "y": float(L["land_y"]) - float(L["y"]), "ok": true}
	var edge := _over(L, height, 0.0, -HALF_D - 0.1) - DECK
	if edge >= -0.05 and edge <= 0.25:      # flush, or a step down onto it (a step up needs its tread)
		return {"d": 0.0, "y": DECK, "ok": true}
	for g: float in GRADES:
		var d := 0.5
		while d <= LAND_MAX:
			var y := _over(L, height, 0.0, -HALF_D - d)
			if absf(y - DECK) <= g * d and y > 0.05:
				if _bank_ok(L, height, d, y):
					return {"d": d, "y": y, "ok": true}
			d += 0.5
	return {"d": 0.0, "y": DECK, "ok": false}


static func _bank_ok(L: Dictionary, height: Callable, d: float, y: float) -> bool:
	var prev := DECK
	var t := 0.25
	while t <= d:
		var w := maxf(lerpf(DECK, y, t / d), _over(L, height, 0.0, -HALF_D - t))
		if absf(w - prev) > 0.25:
			return false
		prev = w
		t += 0.25
	return true


static func _box(st: SurfaceTool, xf: Transform3D, lo: Vector3, hi: Vector3) -> void:
	var bm := BoxMesh.new()
	bm.size = hi - lo
	st.append_from(bm, 0, xf * Transform3D(Basis.IDENTITY, (lo + hi) * 0.5))


static func _frame(L: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))


## the stone steps from each quay's deck to the land behind it, a walking ramp under them, and a footing under a block that
## stands clear of the bed: {quays, landings, unreached: ids}
static func build_landings(parent: Node3D, lots: Array, height: Callable) -> Dictionary:
	var rep := {"quays": 0, "landings": 0, "unreached": []}
	var wall := SurfaceTool.new()
	var tread := SurfaceTool.new()
	wall.begin(Mesh.PRIMITIVE_TRIANGLES)
	tread.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new()
	body.name = "QuayLandingColliders"
	var n_wall := 0
	var n_tread := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if not is_quay(L):
			continue
		rep["quays"] = int(rep["quays"]) + 1
		var xf := _frame(L)
		var hl := half_l(L)
		var lo := INF
		for i in 5:
			for z: float in [-HALF_D, 0.0, HALF_D]:
				lo = minf(lo, _over(L, height, -hl + hl * 0.5 * i, z))
		if lo < BLOCK_FOOT:
			_box(wall, xf, Vector3(-hl + 0.15, lo - 0.6, -HALF_D + 0.25), Vector3(hl - 0.15, BLOCK_FOOT + 0.1, HALF_D - 0.25))
			n_wall += 1
		var A := landing(L, height)
		if not bool(A["ok"]):
			(rep["unreached"] as Array).append(str(L.get("id", "")))
			continue
		var d := float(A["d"])
		if d <= 0.0:
			continue
		rep["landings"] = int(rep["landings"]) + 1
		var dy := float(A["y"]) - DECK
		var hw := LAND_W * 0.5
		var n := maxi(1, int(ceil(absf(dy) / RISER)))
		var foot := INF
		for i in n:
			var t0 := d * i / n
			var t1 := d * (i + 1) / n
			var top := DECK + dy * (float(i) + 0.5) / n
			var g := top
			for x: float in [-hw, 0.0, hw]:
				g = minf(g, minf(_over(L, height, x, -HALF_D - t0), _over(L, height, x, -HALF_D - t1)))
			foot = minf(foot, g - 0.5)
			# each tread's paving a hand wider than the wall under it, its nose over the next one down
			_box(wall, xf, Vector3(-hw, g - 0.5, -HALF_D - t1), Vector3(hw, top - 0.08, -HALF_D - t0))
			_box(tread, xf, Vector3(-hw - 0.05, top - 0.08, -HALF_D - t1 - (0.03 if dy < 0.0 else 0.0)),
				Vector3(hw + 0.05, top, -HALF_D - t0 + (0.03 if dy > 0.0 and i > 0 else 0.0)))
			n_wall += 1
			n_tread += 1
		var cv := ConvexPolygonShape3D.new()
		var pts := PackedVector3Array()
		for x: float in [-hw, hw]:
			for q: Vector2 in [Vector2(-HALF_D, DECK - 0.03), Vector2(-HALF_D - d, float(A["y"])), Vector2(-HALF_D, foot), Vector2(-HALF_D - d, foot)]:
				pts.append(Vector3(x, q.y, q.x))
		cv.points = pts
		var cs := CollisionShape3D.new()
		cs.shape = cv
		cs.transform = xf
		body.add_child(cs)
	var pal := {} if n_wall == 0 else XaPbrMaterials.get_palette()
	for s: Array in [[wall, n_wall, "terrace_stone"], [tread, n_tread, "flagstone"]]:
		if int(s[1]) > 0:
			var mi := MeshInstance3D.new()
			mi.name = "QuayLanding_" + str(s[2])
			mi.mesh = (s[0] as SurfaceTool).commit()
			mi.material_override = pal[str(s[2])] as Material
			parent.add_child(mi)
	if body.get_child_count() > 0:
		parent.add_child(body)
	else:
		body.free()
	return rep


## its stone block, its landward step, and what stands on it, measured on the pack's mesh (kits/xanadu.glb xa_quay__v0);
## the boats are walked onto from its edge: their decks lie 0.7 m under it. The long variant's block, posts, derrick,
## barrels, step and boats stand from its ends as the short one's do (87c-xa-erewhon.js buildXaQuay)
static func add_quay_colliders(L: Dictionary, body: StaticBody3D) -> int:
	var xf := _frame(L)
	var e := half_l(L) - 12.0
	var n0 := body.get_child_count()
	var s := func(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(x1 - x0, y1 - y0, z1 - z0)
		cs.shape = b
		cs.transform = xf * Transform3D(Basis.IDENTITY, Vector3(x0 + x1, y0 + y1, z0 + z1) * 0.5)
		body.add_child(cs)
	s.call(-12.1 - e, 12.1 + e, -4.0, DECK - 0.03, -3.6, 3.6)
	for k in int(half_l(L) / 2.0):
		var x := -10.0 - e + 4.0 * k
		s.call(x - 0.16, x + 0.16, DECK - 0.1, 1.7, 2.74, 3.06)          # a bollard
		s.call(x - 0.14, x + 0.14, -1.0, 2.2, 3.76, 4.04)                # a mooring post
	s.call(-8.2 - e, -7.8 - e, DECK - 0.1, 8.1, -1.7, -1.3)              # the derrick's mast, and the bale on its hook
	s.call(-6.05 - e, -4.95 - e, 1.8, 2.85, 2.95, 4.05)
	s.call(-4.36 - e, -0.34 - e, DECK - 0.1, 2.0, -2.16, -1.44)          # the barrels, the sacks, the crates
	s.call(1.05, 2.95, DECK - 0.1, 2.0, -2.33, -0.66)
	s.call(5.4, 6.6, DECK - 0.1, 2.9, -1.8, -0.6)
	s.call(7.9 + e, 10.9 + e, DECK - 0.1, 1.5, -2.1, -1.5)               # the step at its back
	for x: float in [-7.0 - e, -e, 7.0 - e]:
		s.call(x - 0.95, x + 0.95, -0.35, 0.46, 3.6, 8.2)                # a boat, from its bow at the quay
	return body.get_child_count() - n0
