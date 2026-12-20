extends RefCounted
## THE LAKE TOWNS' PIERS (assets/third-party/INTAKE.md section 9: the Egypt City harbour kit, 3D Tudor, in the private
## submodule), laid out as the kit's own shop picture lays them: a stone landing block on the beach, a timber pier on its
## legs running out from it square to the shore, a T at its head (a cross course with an arm each side) and the pier's end
## beyond it, small boats moored along it. One beside each waterfront quay of a Xanadu lake town (xanadu_lake_town.gd).
## Every timber course stands on its own legs in the lakebed (they reach LEG below the deck: deeper water ends the pier);
## the landing stands on the land, so the pier is joined to the shore; the head stands in water a boat floats in. A pier
## keeps ROUTE_CLEAR from the lake's boat route (`route`, the vessels' waypoints) and CLEAR_LOT from every lot.
## Without the licensed packs it plans nothing and draws nothing.
##
##   var recs := XaLakeHarbour.plan(quays, lots, height_at, lake_y, route) # plain records {key, x, y, z, ry, role, pier, i}
##   XaLakeHarbour.build(root, recs)                                    # the kit's pieces, each with its trimesh collision
##   XaLakeHarbour.audit(recs, height_at, lake_y, route)               # {floating, decks_off, roots_wet, heads_dry, ...}

const KTP := preload("res://krator/kthirdparty.gd")
const SET := "egypt-harbour"
const DECK := 1.0          # the timber deck above the lake
const STEP := 2.0          # a course's depth along the pier
const LEG := 2.84          # the shortest timber legs below their deck (Dock_Wood_Pier_End's)
const ROUTE_CLEAR := 7.0   # metres from the boats' route
const MAX_COURSES := 9
const MIN_COURSES := 3     # the entrance, the T's cross course, the end
const HEAD_WET := 0.6       # the head's water at least this deep
const CLEAR_LOT := 1.5
const HALF_W := 1.7        # the timber pier's half width, its posts outside the 3 m deck
const ARM := 3.0           # an arm piece's width across the pier
## each dock piece's deck above the bottom of its box (tools/harbour_deck_meta.gd measured them)
const DECKS := {"Dock_Stone_Plain_4X2": 2.0, "Dock_Wooden_Entrance": 3.13, "Dock_Wooden_Walkway": 3.12,
	"Dock_Wood_Plain_3X2": 3.14, "Dock_Wood_Pier_End": 2.87}
## the head's piece turns this much to face out (the kit's front is its -Y in Blender, +Z here)
const HEAD_RY := PI
static var _dims := {}


static func available() -> bool:
	return KTP.set_present(SET)


## the piece's box in its own frame, from the kit's own mesh (cached)
static func dims(id: String) -> AABB:
	if _dims.has(id):
		return _dims[id]
	var n := KTP.piece(SET, id, false)
	var bb := AABB()
	if n != null:
		bb = KPkOutpost.aabb_of(n)
		n.free()
	_dims[id] = bb
	return bb


static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
	return p.distance_to(a + ab * t)


static func route_dist(p: Vector2, route: Array) -> float:
	var d := INF
	for i in route.size():
		var a: Vector3 = route[i]
		var b: Vector3 = route[(i + 1) % route.size()]
		d = minf(d, _seg_dist(p, Vector2(a.x, a.z), Vector2(b.x, b.z)))
	return d


## the lowest ground under a course's footprint: centre c, along the pier d (unit, xz), 2 x half_t across, STEP along
static func bed(height_at: Callable, c: Vector2, d: Vector2, half_t := HALF_W) -> float:
	var t := Vector2(-d.y, d.x)
	var lo := INF
	for a: float in [-half_t, 0.0, half_t]:
		for s: float in [-STEP * 0.5, 0.0, STEP * 0.5]:
			var p := c + t * a + d * s
			lo = minf(lo, float(height_at.call(p.x, p.y)))
	return lo


## the highest ground under a footprint (as bed, the other way)
static func top(height_at: Callable, c: Vector2, d: Vector2, half_t := HALF_W) -> float:
	var t := Vector2(-d.y, d.x)
	var hi := -INF
	for a: float in [-half_t, 0.0, half_t]:
		for s: float in [-STEP * 0.5, 0.0, STEP * 0.5]:
			var p := c + t * a + d * s
			hi = maxf(hi, float(height_at.call(p.x, p.y)))
	return hi


static func lot_corners(L: Dictionary, grow: float) -> Array:
	var ry := float(L.get("ry", 0.0))
	var c := cos(ry)
	var s := sin(ry)
	var hw := float(L.get("w", 8.0)) * 0.5 + grow
	var hd := float(L.get("d", 8.0)) * 0.5 + grow
	var out: Array = []
	for q: Array in [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]]:
		out.append(Vector2(float(L["x"]) + q[0] * c + q[1] * s, float(L["z"]) - q[0] * s + q[1] * c))
	return out


static func box(c: Vector2, d: Vector2, half_t: float, half_d: float) -> Array:
	var t := Vector2(-d.y, d.x)
	return [c - t * half_t - d * half_d, c + t * half_t - d * half_d, c + t * half_t + d * half_d, c - t * half_t + d * half_d]


static func _hits_lot(A: Array, lots: Array, grow: float) -> bool:
	for L: Dictionary in lots:
		if KModBuilder.overlaps(A, lot_corners(L, grow)):
			return true
	return false


## the lake's side of a lot: the unit direction (xz) down which the ground falls furthest, summed over 6 to 24 m out
## (in 24 directions); ZERO when no direction reaches the lake within 80 m
static func lake_dir(height_at: Callable, c: Vector2, lake_y: float) -> Vector2:
	var best := Vector2.ZERO
	var bs := INF
	for k in 24:
		var a := TAU * k / 24.0
		var d := Vector2(cos(a), sin(a))
		var s := 0.0
		var wet := false
		# the fall is judged near (6 to 24 m: the shore at hand, not the far bay); the water must be reached within 80 m
		for r in range(6, 82, 6):
			var p := c + d * float(r)
			var h := float(height_at.call(p.x, p.y))
			if r <= 24:
				s += h
			wet = wet or h < lake_y - 1.0
		if wet and s < bs:
			bs = s
			best = d
	return best

## why the last plan placed no pier at a quay, or where it tried: one line per try, for the town's log
static var why: Array = []


static func _courses(b: Vector2, d: Vector2, lots: Array, height_at: Callable, lake_y: float, route: Array, refined := false) -> Array:
	var p := b
	var guard := 0
	# to the waterline: back towards the land while the start is in the water, then out while it is on land; the first
	# course (the entrance) stands on the beach above the waterline and the landing behind it, so the pier is joined to the land
	while float(height_at.call(p.x, p.y)) < lake_y and guard < 120:
		p -= d * 0.5
		guard += 1
	guard = 0
	while float(height_at.call(p.x, p.y)) > lake_y and guard < 240:
		p += d * 0.5
		guard += 1
	if guard < 240:
		# square to the shore here: the fall line of the ground at the waterline (6 m across), if it heads lakewards
		var gx := float(height_at.call(p.x + 3.0, p.y)) - float(height_at.call(p.x - 3.0, p.y))
		var gz := float(height_at.call(p.x, p.y + 3.0)) - float(height_at.call(p.x, p.y - 3.0))
		var fall := -Vector2(gx, gz)
		if fall.length() > 0.05 and fall.normalized().dot(d) > 0.3 and not refined:
			return _courses(b, fall.normalized(), lots, height_at, lake_y, route, true)
	p -= d * STEP
	if guard >= 240:
		why.append("  %s: no waterline within 120 m" % [b])
		return []
	return _run(p, d, lots, height_at, lake_y, route, "shore %s" % [b])


## a timber course at c (half width half_t) may stand: clear of the route and every lot, its legs reaching the bed
static func _why_not(c: Vector2, d: Vector2, half_t: float, lots: Array, height_at: Callable, lake_y: float, route: Array) -> String:
	if route_dist(c, route) < ROUTE_CLEAR + half_t:
		return "route"
	if _hits_lot(box(c, d, half_t, STEP * 0.5), lots, CLEAR_LOT):
		return "lot"
	var bb := bed(height_at, c, d, half_t)
	if bb < lake_y + DECK - LEG + 0.05:
		return "deep (bed %.1f)" % (bb - lake_y)
	return ""


## the courses from p (the first course's back edge, on the beach) out along d; the landing behind p, on the land
static func _run(p: Vector2, d: Vector2, lots: Array, height_at: Callable, lake_y: float, route: Array, label: String) -> Array:
	var landing := p - d * (STEP * 0.5)
	if _hits_lot(box(landing, d, 2.0, STEP * 0.5), lots, CLEAR_LOT) or float(height_at.call(landing.x, landing.y)) < lake_y + 0.05:
		why.append("  %s from %s: no land for the landing" % [label, p])
		return []
	var courses: Array = []
	var stop := "max"
	for i in MAX_COURSES:
		var c := p + d * (STEP * (i + 0.5))
		var w := _why_not(c, d, HALF_W, lots, height_at, lake_y, route)
		if w != "":
			stop = w
			break
		courses.append({"c": c, "d": d, "landing": landing})
	# the head stands in water a boat can float in; too short a pier is none
	var head_h := float(height_at.call(courses[-1]["c"].x, courses[-1]["c"].y)) - lake_y if not courses.is_empty() else INF
	why.append("  %s from %s: %d courses, stop %s, head ground %.2f m" % [label, p, courses.size(), stop, head_h])
	if courses.size() < MIN_COURSES or head_h > -HEAD_WET:
		return []
	return courses


## quays: the waterfront quays' lots; lots: every lot of the town; returns the pieces as records
static func plan(quays: Array, lots: Array, height_at: Callable, lake_y: float, route: Array) -> Array:
	var recs: Array = []
	why.clear()
	if not available():
		return recs
	var deck := lake_y + DECK
	var taken: Array = []
	for qi in quays.size():
		var Q: Dictionary = quays[qi]
		var qc := Vector2(float(Q["x"]), float(Q["z"]))
		var d := lake_dir(height_at, qc, lake_y)
		why.append("quay %s at %s: lake side %s, ground %.2f m" % [Q.get("key", "?"), qc, d, float(height_at.call(qc.x, qc.y)) - lake_y])
		if d == Vector2.ZERO:
			continue
		# a pier from the shore beside the quay, square to the shore, its landing on the beach
		var t := Vector2(-d.y, d.x)
		var qw := maxf(float(Q.get("w", 8.0)), float(Q.get("d", 8.0))) * 0.5
		var courses: Array = []
		for off: float in [qw + 6.0, -(qw + 6.0), qw + 13.0, -(qw + 13.0), qw + 21.0, -(qw + 21.0)]:
			var b := qc + t * off
			var far := true
			for tb: Vector2 in taken:
				far = far and tb.distance_to(b) > 18.0
			if not far:
				continue
			var cs := _courses(b, d, lots, height_at, lake_y, route)
			if not cs.is_empty():
				courses = cs
				taken.append(b)
				break
		if courses.is_empty():
			continue
		var ai := qi
		d = courses[0]["d"]
		t = Vector2(-d.y, d.x)
		var ry0 := atan2(-d.x, -d.y)    # the kit's pier runs along its -z: turned onto d
		var base := {"pier": ai, "dx": d.x, "dz": d.y}
		var L: Vector2 = courses[0]["landing"]
		recs.append(_rec(base, "Dock_Stone_Plain_4X2", L, deck, ry0, "landing", -1))
		var last := courses.size() - 1
		for i in courses.size():
			var c: Vector2 = courses[i]["c"]
			var key := "Dock_Wooden_Walkway"
			var ry := ry0
			if i == 0:
				key = "Dock_Wooden_Entrance"
			elif i == last:
				key = "Dock_Wood_Pier_End"
				ry = ry0 + HEAD_RY
			elif i == last - 1:
				key = "Dock_Wood_Plain_3X2"
			recs.append(_rec(base, key, c, deck, ry, "course", i))
		# the T: an arm each side of the cross course, as far as two pieces go where each may stand
		var cx: Vector2 = courses[last - 1]["c"]
		var reach := {-1.0: 0, 1.0: 0}
		# (a short pier is a plain stage: its T would lie along the shore)
		for side: float in ([-1.0, 1.0] if last >= 3 else []):
			for k in 2:
				var ac := cx + t * (side * (HALF_W - 0.2 + ARM * (k + 0.5)))
				# an arm reaches out over the water only (not back over the beach)
				if _why_not(ac, d, ARM * 0.5, lots, height_at, lake_y, route) != "" or top(height_at, ac, d, ARM * 0.5) > lake_y - 0.3:
					break
				recs.append(_rec(base, "Dock_Wood_Plain_3X2", ac, deck, ry0, "arm", last - 1))
				reach[side] = k + 1
		# boats: one off each arm's lake side, one along the walkway; each in water deep enough and clear of every lot
		var spots: Array = []
		for side: float in [-1.0, 1.0]:
			if int(reach[side]) > 0:
				spots.append(cx + t * (side * (HALF_W - 0.2 + ARM * (float(reach[side]) - 0.5))) + d * (STEP * 0.5 + 2.7))
		if last >= 3:
			spots.append(courses[last - 2]["c"] + t * (HALF_W + 1.1))
		for bp: Vector2 in spots:
			if _hits_lot(box(bp, d, 0.8, 2.5), lots, 0.5) or bed(height_at, bp, d, 0.7) > lake_y - 0.8:
				continue
			var R := _rec(base, "BoatSimple", bp, deck, ry0, "boat", last - 1)
			R["y"] = lake_y - 0.45
			recs.append(R)
	return recs


static func _rec(base: Dictionary, key: String, c: Vector2, deck: float, ry: float, role: String, i: int) -> Dictionary:
	var R := base.duplicate()
	R.merge({"key": key, "x": c.x, "y": deck - float(DECKS.get(key, 0.0)), "z": c.y, "ry": ry, "role": role, "i": i})
	return R
## draws the records under root: each piece seated by its own box (its foot at y, centred on x, z)
static func build(root: Node3D, recs: Array) -> int:
	var n := 0
	for R: Dictionary in recs:
		var p := KTP.piece(SET, String(R["key"]), false)
		if p == null:
			continue
		var bb := dims(String(R["key"]))
		var holder := Node3D.new()
		holder.name = "Harbour_%s_%d" % [String(R["key"]), n]
		holder.position = Vector3(float(R["x"]), float(R["y"]), float(R["z"]))
		holder.rotation.y = float(R["ry"])
		p.position = Vector3(-bb.get_center().x, -bb.position.y, -bb.get_center().z)
		holder.add_child(p)
		holder.set_meta("krator_record", R)
		root.add_child(holder)
		n += 1
	return n


## every timber piece stands on its legs in the bed and the landing on the land (nothing floats); every deck is at DECK; every
## pier's landing stands on land and its head in water; every boat floats; nothing nearer the route than ROUTE_CLEAR
static func audit(recs: Array, height_at: Callable, lake_y: float, route: Array) -> Dictionary:
	var out := {"pieces": recs.size(), "floating": 0, "worst_gap_m": 0.0, "decks_off": 0, "route_min_m": INF, "boats_dry": 0,
		"heads_dry": 0, "roots_wet": 0, "landings": 0}
	for R: Dictionary in recs:
		var role := String(R["role"])
		var c := Vector2(float(R["x"]), float(R["z"]))
		var d := Vector2(float(R["dx"]), float(R["dz"]))
		var g := float(height_at.call(c.x, c.y))
		if role in ["course", "arm", "landing"]:
			var gap := float(R["y"]) - bed(height_at, c, d, ARM * 0.5 if role == "arm" else HALF_W)
			out["worst_gap_m"] = maxf(float(out["worst_gap_m"]), gap)
			if gap > 0.05:
				out["floating"] = int(out["floating"]) + 1
			if absf(float(R["y"]) + float(DECKS.get(String(R["key"]), -99.0)) - (lake_y + DECK)) > 0.02:
				out["decks_off"] = int(out["decks_off"]) + 1
			out["route_min_m"] = minf(float(out["route_min_m"]), route_dist(c, route))
		if role == "landing":
			out["landings"] = int(out["landings"]) + 1
			if g < lake_y + 0.05:
				out["roots_wet"] = int(out["roots_wet"]) + 1
		if String(R["key"]) == "Dock_Wood_Pier_End" and g > lake_y - HEAD_WET:
			out["heads_dry"] = int(out["heads_dry"]) + 1
		if role == "boat" and bed(height_at, c, d, 0.7) > lake_y - 0.6:
			out["boats_dry"] = int(out["boats_dry"]) + 1
	return out

## the lake vessels' loop in a lake town's page frame (xanadu_lake_town.gd's watercraft; the piers keep clear of it)
const TOWN_ROUTE := [Vector3(-90.0, -520.0, -38.0), Vector3(0.0, -520.0, -28.0), Vector3(110.0, -520.0, -42.0),
	Vector3(160.0, -520.0, -145.0), Vector3(-140.0, -520.0, -145.0)]


## a lot's kit model's own box, in the lot's frame (ZERO when the city has no such prototype)
static func proto_box(city: KratorMultikitCity, L: Dictionary) -> AABB:
	if city == null:
		return AABB()
	var parsed := KratorKits.parse_key(String(L.get("key", "")), String(L.get("kit", "xanadu")))
	var P: Dictionary = city.protos.get(str(parsed["qkey"]) + "#" + str(int(L.get("v", 0))), city.protos.get(str(parsed["qkey"]) + "#0", {}))
	var box := AABB()
	var first := true
	for s: Dictionary in P.get("surfaces", []):
		var sb := AABB()
		var m: Mesh = s.get("mesh")
		if m != null:
			sb = m.get_aabb()
		elif s.get("arrays") is Array and (s["arrays"] as Array).size() > Mesh.ARRAY_VERTEX \
				and (s["arrays"] as Array)[Mesh.ARRAY_VERTEX] is PackedVector3Array:
			var vs: PackedVector3Array = (s["arrays"] as Array)[Mesh.ARRAY_VERTEX]
			if vs.is_empty():
				continue
			sb = AABB(vs[0], Vector3.ZERO)
			for v: Vector3 in vs:
				sb = sb.expand(v)
		else:
			continue
		box = sb if first else box.merge(sb)
		first = false
	return box


## a lake town's piers from its lots: each waterfront quay taken as drawn (its model's own box, the kit's origin need not
## be its middle), the plan beside it. The page (xanadu_lake_town.gd) and the open world's mount (xsphere/
## xs_lake_towns_mount.gd) both call this, in the town's frame
static func town_plan(lots: Array, city: KratorMultikitCity, height_at: Callable, lake_y: float, route: Array) -> Array:
	var anchors: Array = []
	var hlots: Array = lots.duplicate()
	for L: Dictionary in lots:
		if String(L.get("key", "")) in ["xa_harbour_quay", "xa_quay"]:
			var box := proto_box(city, L)
			var Q2 := L.duplicate()
			if box.size != Vector3.ZERO:
				var off := Basis(Vector3.UP, float(L.get("ry", 0.0))) * Vector3(box.get_center().x, 0.0, box.get_center().z)
				Q2["x"] = float(L["x"]) + off.x
				Q2["z"] = float(L["z"]) + off.z
				Q2["w"] = box.size.x
				Q2["d"] = box.size.z
			hlots[hlots.find(L)] = Q2
			anchors.append(Q2)
	return plan(anchors, hlots, height_at, lake_y, route)
