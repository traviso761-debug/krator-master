extends RefCounted
## KDOCKS: a timber port laid along a stretch of shore from the Modular Wooden Docks pieces (set "docks", loafbrr, CC0;
## assets/third-party/INTAKE.md section 11). Plain records first, drawn second, audited third:
##
##   var recs := KDocks.plan(stretches, lots, height_at, lake_y, route)   # [{key, x, y, z, ry, role, run, i}]
##   KDocks.build(root, recs)                                            # one prototype per piece, duplicated
##   KDocks.audit(recs, height_at, lake_y, route, lots)                  # {floating, decks_off, detached, ...}
##
## A stretch {a, b: Vector2 (two points along the shore), lake: Vector2 (unit, toward the water)} gets:
## - a wharf two 4 m tiles deep, straight along the stretch, its landward row straddling the waterline (one row further in
##   where the shore recedes), every tile on the pack's 2 m support frames stacked down into the bed (a tile on land on the
##   frame's upper half, or none where the ground meets the deck);
## - finger piers out from its lake edge every FINGER_EVERY tiles, the pack's 2 m pier decks on pile posts driven into
##   the bed, as long as the piles reach (MAX_DEPTH) and the boats' route stays ROUTE_CLEAR off, ending in the pier's end;
## - boats moored along the fingers where the water floats them, bollards along the wharf's edge, barrels, crates and rope
##   on the wharf (props: empty, they hold no stock).
## A tile or pier keeps CLEAR_LOT from every lot, and a boatshed, ghat, quay or drydock's lot is kept clear out to FRONT_CLEAR into
## the water (their boats and steps come out that way). A run of tiles shorter than MIN_RUN, or one not touching the land,
## is dropped. Without the pack (assets/third-party/loafbrr-docks) nothing is planned.

const KTP := preload("res://krator/kthirdparty.gd")
const SET := "docks"
const TILE := 4.0
const DECK := 2.1            # the wharf's deck over the lake (Erehwon's stone quays stand at 2.2)
const FRAME := 2.0           # a support frame's height
const MAX_FRAMES := 3
const PILE := 2.0            # a pile post's length
const MAX_DEPTH := 6.0       # the deepest bed a pier's piles are driven to, below the deck
const ROUTE_CLEAR := 8.0
const CLEAR_LOT := 1.0
const FRONT_CLEAR := 14.0
const FRONT_KEYS := ["boatshed", "ghat", "quay", "drydock"]
const FINGER_EVERY := 6
const FINGER_MAX := 6        # 4 m pier pieces
const MIN_RUN := 3
const BOAT_KEYS := ["Boat_A_1", "Boat_B_2", "Boat_A_3", "Boat_B_1", "Boat_A_2", "Boat_B_3"]
const PROP_KEYS := ["Props_Barrel", "Props_Crate", "Props_Box", "Rope_Coil_001", "Props_Barrel", "Props_Box"]

static var why: Array = []


static func available() -> bool:
	return KTP.set_present(SET)


static func _hash01(a: int, b: int, c: int) -> float:
	var h := (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ 0x5bd1e995
	h = (h ^ (h >> 13)) * 0x27d4eb2d
	h = h ^ (h >> 15)
	return float(h & 0xFFFFFF) / float(0x1000000)


## the lowest and highest ground over a square (or along x half_t by z half_l) footprint at c, its axes t (along) and n
static func ground_span(height_at: Callable, c: Vector2, t: Vector2, n: Vector2, half_t: float, half_n: float) -> Vector2:
	var lo := INF
	var hi := -INF
	for a: float in [-half_t, 0.0, half_t]:
		for b: float in [-half_n, 0.0, half_n]:
			var p := c + t * a + n * b
			var g := float(height_at.call(p.x, p.y))
			lo = minf(lo, g)
			hi = maxf(hi, g)
	return Vector2(lo, hi)


static func route_dist(p: Vector2, route: Array) -> float:
	var best := INF
	for i in route.size() - 1:
		var a: Vector3 = route[i]
		var b: Vector3 = route[i + 1]
		var a2 := Vector2(a.x, a.z)
		var ab := Vector2(b.x, b.z) - a2
		var u := clampf((p - a2).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
		best = minf(best, p.distance_to(a2 + ab * u))
	return best


## a lot's corners grown by grow; a lot whose key is a boatshed, ghat or quay grown FRONT_CLEAR toward the water too
static func lot_poly(L: Dictionary, grow: float, lake: Vector2) -> PackedVector2Array:
	var c := Vector2(float(L["x"]), float(L["z"]))
	var ry := float(L.get("ry", 0.0))
	var ax := Vector2(cos(ry), -sin(ry))
	var az := Vector2(sin(ry), cos(ry))
	var hw := float(L.get("w", 8.0)) * 0.5 + grow
	var hd := float(L.get("d", 8.0)) * 0.5 + grow
	var pts := PackedVector2Array([c - ax * hw - az * hd, c + ax * hw - az * hd, c + ax * hw + az * hd, c - ax * hw + az * hd])
	var k := str(L.get("key", ""))
	for f: String in FRONT_KEYS:
		if k.contains(f):
			var ext := PackedVector2Array()
			for p: Vector2 in pts:
				ext.append(p)
				ext.append(p + lake * FRONT_CLEAR)
			return Geometry2D.convex_hull(ext)
	return pts


static func _box(c: Vector2, t: Vector2, n: Vector2, half_t: float, half_n: float) -> PackedVector2Array:
	return PackedVector2Array([c - t * half_t - n * half_n, c + t * half_t - n * half_n, c + t * half_t + n * half_n, c - t * half_t + n * half_n])


static func _hits(poly: PackedVector2Array, polys: Array) -> bool:
	for q: PackedVector2Array in polys:
		if not Geometry2D.intersect_polygons(poly, q).is_empty():
			return true
	return false


## the waterline's offset along n from p (the first point toward the water whose ground is under the lake), or NAN
static func waterline(height_at: Callable, p: Vector2, n: Vector2, lake_y: float) -> float:
	var s := -40.0
	var was_land := false
	while s < 90.0:
		var q := p + n * s
		var wet := float(height_at.call(q.x, q.y)) < lake_y
		if was_land and wet:
			return s
		was_land = not wet
		s += 0.5
	return NAN


static func plan(stretches: Array, lots: Array, height_at: Callable, lake_y: float, route: Array) -> Array:
	why.clear()
	var recs: Array = []
	if not available():
		return recs
	var deck := lake_y + DECK
	for si in stretches.size():
		var S: Dictionary = stretches[si]
		var a: Vector2 = S["a"]
		var b: Vector2 = S["b"]
		var n: Vector2 = (S["lake"] as Vector2).normalized()
		var t := (b - a).normalized()
		t = (t - n * t.dot(n)).normalized()
		var ry := atan2(n.x, n.y)          # a piece's local +z along n (toward the water)
		var polys: Array = []
		for L: Dictionary in lots:
			polys.append(lot_poly(L, CLEAR_LOT, n))
		var cols := int(floor((b - a).dot(t) / TILE))
		var offs: Array = []
		for i in cols:
			var w := waterline(height_at, a + t * (TILE * (i + 0.5)), n, lake_y)
			if not is_nan(w):
				offs.append(w)
		if offs.size() < MIN_RUN:
			why.append("stretch %d: no shore found" % si)
			continue
		offs.sort()
		var m0: float = offs[offs.size() / 2]
		why.append("stretch %d: %d columns, waterline at %.1f m along the lake side" % [si, cols, m0])
		# the wharf's tiles, rows -1 (only where the shore recedes), 0 and 1
		var tiles := {}
		for i in cols:
			for r: int in [-1, 0, 1]:
				var c := a + t * (TILE * (i + 0.5)) + n * (m0 + TILE * r)
				var tile := _tile(c, t, n, deck, height_at, lake_y, route, polys)
				if r == -1:
					# a landward tile only where the row-0 tile's back edge is in the water
					var back := a + t * (TILE * (i + 0.5)) + n * (m0 - TILE * 0.5)
					if float(height_at.call(back.x, back.y)) >= lake_y + 0.2:
						continue
				if not tile.is_empty():
					tiles[Vector2i(i, r)] = tile
		# runs: columns with a row-1 tile and a row-0 tile, consecutive, touching the land
		var i := 0
		var run := 0
		while i < cols:
			if not (tiles.has(Vector2i(i, 0)) and tiles.has(Vector2i(i, 1))):
				i += 1
				continue
			var j := i
			while j < cols and tiles.has(Vector2i(j, 0)) and tiles.has(Vector2i(j, 1)):
				j += 1
			var landed := false
			for k in range(i, j):
				for r: int in [-1, 0]:
					var T: Dictionary = tiles.get(Vector2i(k, r), {})
					if not T.is_empty() and bool(T["land"]):
						landed = true
			if j - i >= MIN_RUN and landed:
				_emit_run(recs, tiles, i, j, si * 100 + run, a, t, n, m0, ry, deck, height_at, lake_y, route, polys)
				run += 1
			else:
				why.append("  stretch %d columns %d-%d dropped (%s)" % [si, i, j - 1, "short" if j - i < MIN_RUN else "not on land"])
			i = j
	return recs


## one wharf tile at c: its frames down to the bed, or {} where it may not stand
static func _tile(c: Vector2, t: Vector2, n: Vector2, deck: float, height_at: Callable, lake_y: float, route: Array, polys: Array) -> Dictionary:
	if route_dist(c, route) < ROUTE_CLEAR + TILE * 0.7:
		return {}
	if _hits(_box(c, t, n, TILE * 0.5, TILE * 0.5), polys):
		return {}
	var g := ground_span(height_at, c, t, n, TILE * 0.5 - 0.1, TILE * 0.5 - 0.1)
	var top := deck - 0.05      # the frames' top: the floor's underside
	if g.y > top - 0.05:
		return {}               # the ground meets the deck: no wharf here
	var frames: Array = []
	if g.x > top - FRAME * 0.5:
		frames.append(["Floor_Support_VHalf", top - FRAME])   # the frame's upper half, its foot on the ground's lowest point or in it
	else:
		var k := 1
		while top - FRAME * k > g.x and k < MAX_FRAMES + 1:
			k += 1
		if top - FRAME * k > g.x:
			return {}            # too deep for the frames
		for f: int in k:
			frames.append(["Floor_Support", top - FRAME * (f + 1)])
	return {"c": c, "frames": frames, "land": g.y >= lake_y + 0.2}


static func _rec(key: String, c: Vector2, y: float, ry: float, role: String, run: int, i: int) -> Dictionary:
	return {"key": key, "x": c.x, "y": y, "z": c.y, "ry": ry, "role": role, "run": run, "i": i}


static func _emit_run(recs: Array, tiles: Dictionary, i0: int, i1: int, run: int, a: Vector2, t: Vector2, n: Vector2, m0: float,
		ry: float, deck: float, height_at: Callable, lake_y: float, route: Array, polys: Array) -> void:
	var fingers := 0
	var boats := 0
	for i in range(i0, i1):
		for r: int in [-1, 0, 1]:
			var T: Dictionary = tiles.get(Vector2i(i, r), {})
			if T.is_empty() or (r == -1 and not (tiles.has(Vector2i(i, 0)))):
				continue
			var c: Vector2 = T["c"]
			var R := _rec("Floor_Floor", c, deck, ry, "deck", run, i)
			R["dx"] = n.x
			R["dz"] = n.y
			recs.append(R)
			for f: Array in T["frames"]:
				var F := _rec(str(f[0]), c, float(f[1]), ry, "frame", run, i)
				F["dx"] = n.x
				F["dz"] = n.y
				recs.append(F)
		var edge := a + t * (TILE * (i + 0.5)) + n * (m0 + TILE * 1.5)      # the wharf's lake edge at this column
		var k := i - i0
		var is_finger := k % FINGER_EVERY == 2 and i < i1 - 1
		if not is_finger and k % 2 == 1:
			var B := _rec("Dock_Bollard_1" if (k / 2) % 2 == 0 else "Dock_Bollard_2", edge - n * 0.35, deck + 0.05, ry, "bollard", run, i)
			recs.append(B)
		if k % 3 == 1:
			# a stack of props on the landward row
			var pc := a + t * (TILE * (i + 0.5)) + n * (m0 - 0.6)
			for q: int in 3:
				var key: String = PROP_KEYS[int(_hash01(run, i, q) * PROP_KEYS.size()) % PROP_KEYS.size()]
				var off := t * (-1.0 + q * 0.95) + n * ((_hash01(run, i, q + 7) - 0.5) * 0.8)
				recs.append(_rec(key, pc + off, deck + 0.05, ry + _hash01(run, i, q + 11) * TAU, "prop", run, i))
		if is_finger:
			var got := _finger(recs, edge, t, n, ry, deck, height_at, lake_y, route, polys, run, i)
			if got > 0:
				fingers += 1
				boats += got - 1
	why.append("  run %d: columns %d-%d, %d fingers" % [run, i0, i1 - 1, fingers])


## a finger pier from the wharf's lake edge at e out along n: pieces while their piles reach and the route stays clear;
## returns 1 + boats moored, or 0 for none
static func _finger(recs: Array, e: Vector2, t: Vector2, n: Vector2, ry: float, deck: float, height_at: Callable, lake_y: float,
		route: Array, polys: Array, run: int, col: int) -> int:
	var pieces: Array = []
	for j in FINGER_MAX:
		var c := e + n * (TILE * (j + 0.5))
		if route_dist(c, route) < ROUTE_CLEAR + 3.0 or _hits(_box(c, t, n, 1.0, TILE * 0.5), polys):
			break
		var g := ground_span(height_at, c, t, n, 1.0, TILE * 0.5)
		if g.x < deck - MAX_DEPTH:
			break
		pieces.append(c)
	if pieces.size() < 2:
		return 0
	var out := 1
	for j in pieces.size():
		var c: Vector2 = pieces[j]
		var key := "Floor_Dock_End" if j == pieces.size() - 1 else "Floor_Dock"
		var P := _rec(key, c, deck - 0.05, ry, "pier", run, col)
		P["dx"] = n.x
		P["dz"] = n.y
		recs.append(P)
		# piles at the piece's far end, either side, from under the stringers down into the bed
		for s: float in [-0.86, 0.86]:
			var pp := c + t * s + n * (TILE * 0.5 - 0.2)
			var top := deck - 0.05 - 0.36
			var bed := float(height_at.call(pp.x, pp.y))
			var m := int(ceil((top - bed) / PILE + 0.05))
			for q: int in maxi(m, 0):
				recs.append(_rec("Support_Post", pp, top - PILE * (q + 1), ry, "pile", run, col))
		# boats along it, either side, where the water floats them
		if j >= 1:
			for s: float in [-1.0, 1.0]:
				var bc := c + t * (s * 2.1)
				var bb := ground_span(height_at, bc, t, n, 0.9, 2.6)
				if bb.y > lake_y - 0.6 or _hits(_box(bc, t, n, 0.9, 2.8), polys) or route_dist(bc, route) < ROUTE_CLEAR:
					continue
				if _hash01(run, col * 7 + j, int(s)) < 0.3:
					continue
				var key2: String = BOAT_KEYS[int(_hash01(run, col, j * 2 + int(s > 0.0)) * BOAT_KEYS.size()) % BOAT_KEYS.size()]
				recs.append(_rec(key2, bc, lake_y - 0.18, ry + (PI if s > 0.0 else 0.0), "boat", run, col))
				out += 1
	return out


## draws the records under root: one prototype per piece, duplicated (its meshes and collision shared)
static func build(root: Node3D, recs: Array) -> int:
	var protos := {}
	var n := 0
	for R: Dictionary in recs:
		var key := str(R["key"])
		if not protos.has(key):
			protos[key] = KTP.piece(SET, key)
		var P: Node3D = protos[key]
		if P == null:
			continue
		var node := P.duplicate() as Node3D
		node.name = "%s_%d" % [key, n]
		root.add_child(node)
		node.transform = Transform3D(Basis(Vector3.UP, float(R["ry"])), Vector3(float(R["x"]), float(R["y"]), float(R["z"])))
		n += 1
	for P: Variant in protos.values():
		if P != null:
			(P as Node).free()
	return n


## every frame's and pile's foot in the bed (nothing floats), every deck at DECK, every run touching the land, every boat
## afloat, nothing on a lot or nearer the route than ROUTE_CLEAR
static func audit(recs: Array, height_at: Callable, lake_y: float, route: Array, lots: Array) -> Dictionary:
	var out := {"pieces": recs.size(), "decks": 0, "fingers": 0, "boats": 0, "floating": 0, "worst_gap_m": 0.0,
		"decks_off": 0, "detached": 0, "boats_dry": 0, "on_lots": 0, "route_min_m": INF}
	var deck := lake_y + DECK
	var lowest := {}      # (role key, x, z) -> lowest foot
	var runs_land := {}
	for R: Dictionary in recs:
		var role := str(R["role"])
		var c := Vector2(float(R["x"]), float(R["z"]))
		var y := float(R["y"])
		var key := str(R["key"])
		if role in ["deck", "pier"]:
			if role == "deck":
				out["decks"] = int(out["decks"]) + 1
			elif key == "Floor_Dock_End":
				out["fingers"] = int(out["fingers"]) + 1
			# a wharf tile's centre at the deck (its top 5 cm over), a pier piece's 5 cm under (its top at the deck)
			if absf(y - (deck if role == "deck" else deck - 0.05)) > 0.02:
				out["decks_off"] = int(out["decks_off"]) + 1
			out["route_min_m"] = minf(float(out["route_min_m"]), route_dist(c, route))
			var n := Vector2(float(R.get("dx", 0.0)), float(R.get("dz", 1.0)))
			var t := Vector2(n.y, -n.x)
			var poly := _box(c, t, n, TILE * 0.5 - 0.2 if role == "deck" else 0.9, TILE * 0.5 - 0.2)
			for L: Dictionary in lots:
				if not Geometry2D.intersect_polygons(poly, lot_poly(L, 0.0, n)).is_empty():
					out["on_lots"] = int(out["on_lots"]) + 1
					break
			if role == "deck":
				var g := ground_span(height_at, c, t, n, TILE * 0.5 - 0.1, TILE * 0.5 - 0.1)
				if g.y >= lake_y + 0.2:
					runs_land[int(R["run"])] = true
				elif not runs_land.has(int(R["run"])):
					runs_land[int(R["run"])] = false
		elif role in ["frame", "pile"]:
			var k := "%s|%.2f|%.2f" % [role, c.x, c.y]
			lowest[k] = minf(float(lowest.get(k, INF)), y + (1.0 if key == "Floor_Support_VHalf" else 0.0))
		elif role == "boat":
			out["boats"] = int(out["boats"]) + 1
			if float(height_at.call(c.x, c.y)) > lake_y - 0.5:
				out["boats_dry"] = int(out["boats_dry"]) + 1
	for k: String in lowest:
		var parts := k.split("|")
		var px := float(parts[1])
		var pz := float(parts[2])
		var bed := float(height_at.call(px, pz))
		if parts[0] == "frame":
			# the frame's lowest corner: its foot must reach the lowest ground under it
			bed = INF
			for a: float in [-1.8, 0.0, 1.8]:
				for b: float in [-1.8, 0.0, 1.8]:
					bed = minf(bed, float(height_at.call(px + a, pz + b)))
		var gap := float(lowest[k]) - bed
		out["worst_gap_m"] = maxf(float(out["worst_gap_m"]), gap)
		if gap > 0.05:
			out["floating"] = int(out["floating"]) + 1
	for r: int in runs_land:
		if not bool(runs_land[r]):
			out["detached"] = int(out["detached"]) + 1
	return out
