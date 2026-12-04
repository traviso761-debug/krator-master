extends RefCounted
## Hitching a ride (the owner, 2026-12-03, D12: "'fast travel' = speeding up the game clock +/- hitching a ride on a
## ship or other transport"). A transport the party can board at a town that has one, ridden along its route under the
## game clock (krator/game_clock.gd), got off at a stop. Built on core/simulation/ride (PLAN-RIDING.md): a ride source
## in KRide's own export shape ({id, kind, track, timeline, cars, stops, doorLag, doorClose}, as SIM.rideExportMotion
## writes it), posed by KRide.car_pose and its dwells read by KRide.dwell_at, the ride sim's own GDScript twin, so the
## ship here and a rider the sim plans aboard it (SIM.journey, when 03 and 04 take it up) are the same ship.
##
## The first transport is the lake ferry (ships from the lake towns first): Lake Erehwon's towns with a quay, from 01's
## town table (towns.json: the lake towns, kind "lake-town") or, without it, the stand-in's towns on the lake shore.
##   XsRide.lake_ferry(sphere, towns, lake)   -> an XsRide, or null when fewer than two towns have a quay
##   ride.stop_of(row)    -> the stop id of a town (its id), "" when no ship calls there
##   ride.pose(t)         -> {x, y, z, yaw, pitch, roll}: the ship at t (seconds of the game's time: the sim's clock)
##   ride.dwell_at(t)     -> {stop, t0, t1, open, ...} or {}: the stop it stands at
##   ride.next_call(stop, t) -> the start of its next stand at `stop` after t
## The route: the lake's water (the sphere's coast field, coast_c < WET_C) as cells of CELL_M, the largest wet body the
## lake's frame holds; each quay the nearest of its cells within QUAY_M of the town's pin; the stops in a round from
## the city, each way between them the shortest by the cells (8-way), straightened where the water allows.
## PROPOSED to the Sim master (HANDOFF-06): SPEED_MPS, DWELL_GAME_S, ACCEL_S. Missing (content gaps, 09): a lake ferry's hull (the
## Godot-native Xanadu long-tail ferry, after the owner's Thai long-tail references; the carrack stood in before it), its crew, its quays and piers, its cue; the Lake Gihon ferry; caravans and the Ancient
## Transit as rides (their routes exist: the sphere's caravans, KTRANSIT; not wired as rides in this pass).
class_name XsRide

## the ride's times are the WORLD's seconds (what the walkers move in; KGamePace), the dwell given in game time
static var SPEED_MPS: float = float(KGamePace.RIDE.get("fallback_ms", 7.0))   # travel.ride.fallback_ms: an engine's, for a hull with no speed_mps
## the Sim master (2026-12-04): a ride goes at its vessel's own speed (RideCars.WATERCRAFT_SPECS speed_mps: the
## sculled long-tail 3 m/s), no registry constant; SPEED_MPS only the fallback. Off: SPEED_MPS for every hull
static var hull_speed := true
## the ride's time follows the foot's rule (the coordinator and the Sim master, 2026-12-04): the ship covers the DRAWN
## track at its speed in real (world) seconds, as the party walks the drawn ground; on 01's 1:30 ground a drawn metre
## is 30 world metres, so a world km takes a thirtieth as long, ride or foot alike (xs_world_sim.compress scales the
## speed for the encounter rule, never the time). The game clock runs 30 game s a real s at 1x
const DWELL_GAME_S := 1800.0     # half a game hour at each stop (60 world seconds at a day in 48 minutes)
const ACCEL_S := 20.0           # world seconds to gather way leaving a stop, and to take it off coming in
const CELL_M := 1000.0
const WET_C := -150.0           # a cell is open water where the coast field is this far out (metres, negative: water)
const QUAY_M := 4000.0          # a town with open water this near its pin has a quay
## the owner (2026-12-04): the long-tail's drive is the stern sweep (sculled), not the salvaged engine
## ("xanadu_longtail_ferry", the props session's default build)
const HULL := "xanadu_longtail_ferry_sweep"
## the deck the party stands on (metres in the ship's frame: x across, z along; y its floor): the long-tail's open
## mid-deck between its benches (krator/xa_longtail_ferry.gd, the props session 2f1a51067). The carrack, the stand-in
## before it: "xanaduCarrack", {"x": 4.0, "z": 4.0, "y": 2.86}
const DECK := {"x": 0.95, "z": 2.25, "y": 0.10}

## the lakes a ferry plies (the sphere's scale-model px): their frame, and their name
const LAKES := {
	"erehwon": {"name": "Lake Erehwon", "px0": [806.0, 1480.0], "px1": [888.0, 1518.0], "city": "s57bkv9741"},
}

var S: Dictionary = {}            # the ride source (KRide's export shape)
var lake := ""
var stops: Array = []             # [{id, name, row, pier: Vector2, s}] in the order called at
var period := 0.0


static func lake_ferry(sphere: Node, towns: Array, lake_id: String = "erehwon") -> XsRide:
	var L: Dictionary = LAKES.get(lake_id, {})
	if L.is_empty():
		return null
	var p0: Vector2 = sphere.call("px_to_world", float(L["px0"][0]), float(L["px0"][1]))
	var p1: Vector2 = sphere.call("px_to_world", float(L["px1"][0]), float(L["px1"][1]))
	var nx := int(ceil((p1.x - p0.x) / CELL_M)) + 1
	var nz := int(ceil((p1.y - p0.y) / CELL_M)) + 1
	var wet := PackedByteArray()
	wet.resize(nx * nz)
	for j in nz:
		for i in nx:
			var w := p0 + Vector2(float(i), float(j)) * CELL_M
			wet[j * nx + i] = 1 if float(sphere.call("coast_c_at", w.x, w.y)) < WET_C else 0
	# the lake: the largest wet body in its frame
	var comp := PackedInt32Array()
	comp.resize(nx * nz)
	comp.fill(-1)
	var best := -1
	var best_n := 0
	var nc := 0
	for start in nx * nz:
		if wet[start] == 0 or comp[start] >= 0:
			continue
		var q: Array = [start]
		comp[start] = nc
		var n := 0
		while not q.is_empty():
			var c: int = q.pop_back()
			n += 1
			for nb: int in _nbrs(c, nx, nz):
				if wet[nb] == 1 and comp[nb] < 0:
					comp[nb] = nc
					q.append(nb)
		if n > best_n:
			best_n = n
			best = nc
		nc += 1
	if best < 0:
		return null
	var cell_w := func(c: int) -> Vector2: return p0 + Vector2(float(c % nx), float(c / nx)) * CELL_M
	# the quays: each town in the lake's frame with the lake's water within QUAY_M of its pin
	var quays: Array = []
	for r_v: Variant in towns:
		var r: Dictionary = r_v
		var pin: Vector2 = r["pin"]
		if pin.x < p0.x - QUAY_M or pin.x > p1.x + QUAY_M or pin.y < p0.y - QUAY_M or pin.y > p1.y + QUAY_M:
			continue
		var bc := -1
		var bd := QUAY_M
		for c in nx * nz:
			if comp[c] != best:
				continue
			var d: float = (cell_w.call(c) as Vector2).distance_to(pin)
			if d < bd:
				bd = d
				bc = c
		if bc >= 0:
			quays.append({"id": str(r["id"]), "name": str(r["name"]), "row": r, "cell": bc, "pier": cell_w.call(bc)})
	if quays.size() < 2:
		return null
	# the round: from the city (or the first), each time the nearest not yet called at
	var order: Array = []
	var first := 0
	for i in quays.size():
		if str(quays[i]["id"]) == str(L.get("city", "")):
			first = i
	order.append(quays[first])
	var left: Array = quays.duplicate()
	left.remove_at(first)
	while not left.is_empty():
		var last: Vector2 = (order[-1] as Dictionary)["pier"]
		var bi := 0
		for i in left.size():
			if ((left[i] as Dictionary)["pier"] as Vector2).distance_to(last) < ((left[bi] as Dictionary)["pier"] as Vector2).distance_to(last):
				bi = i
		order.append(left[bi])
		left.remove_at(bi)
	# (a round untangled: two of its ways crossing are swapped for the two that do not, 2-opt, the city kept first)
	var better := true
	var guard := 0
	while better and guard < 200:
		better = false
		guard += 1
		for i in range(1, order.size() - 1):
			for j in range(i + 1, order.size()):
				var a0: Vector2 = order[i - 1]["pier"]
				var a1: Vector2 = order[i]["pier"]
				var b0: Vector2 = order[j]["pier"]
				var b1: Vector2 = order[(j + 1) % order.size()]["pier"]
				if a0.distance_to(b0) + a1.distance_to(b1) < a0.distance_to(a1) + b0.distance_to(b1) - 1.0:
					var mid := order.slice(i, j + 1)
					mid.reverse()
					for k in mid.size():
						order[i + k] = mid[k]
					better = true
	# the track: each way by the cells, straightened, the round closed back to the first stop
	var pts: Array = []
	var stop_pt: Array = []
	for k in order.size() + 1:
		var a: Dictionary = order[k % order.size()]
		if k == 0:
			pts.append(a["pier"])
			stop_pt.append(0)
			continue
		var b: Dictionary = order[(k - 1) % order.size()]
		var path := _cells_path(int(b["cell"]), int(a["cell"]), comp, best, nx, nz)
		var way: Array = []
		for c: int in path:
			way.append(cell_w.call(c))
		way = _straighten(way, sphere)
		for wi in range(1, way.size()):
			pts.append(way[wi])
		if k < order.size():
			stop_pt.append(pts.size() - 1)
	var R := XsRide.new()
	R.lake = lake_id
	var tpts: Array = []
	var cum: Array = []
	var total := 0.0
	for i in pts.size():
		var p: Vector2 = pts[i]
		if i > 0:
			total += (pts[i - 1] as Vector2).distance_to(p)
		cum.append(total)
		tpts.append([p.x, float(sphere.call("water_y_at", p.x, p.y)), p.y])
	var segs: Array = []
	var stops_d := {}
	var v := speed_mps()   # drawn m a real second, as the party walks
	for k in order.size():
		var q: Dictionary = order[k]
		var s0: float = cum[int(stop_pt[k])]
		var s1: float = cum[int(stop_pt[k + 1])] if k + 1 < stop_pt.size() else total
		segs.append({"dur": KGamePace.world_s(DWELL_GAME_S), "from": s0, "to": s0, "ease": "smooth", "name": "stop:" + str(q["id"])})
		# under way: a minute gathering way ("in", ending at the run's speed), the run at a steady speed, a minute taking
		# it off ("out"); a single "smooth" over the whole leg had the ship creep for its first quarter hour
		var acc := v * ACCEL_S * 0.5
		if s1 - s0 > acc * 3.0:
			segs.append({"dur": ACCEL_S, "from": s0, "to": s0 + acc, "ease": "in", "name": "run"})
			segs.append({"dur": (s1 - s0 - acc * 2.0) / v, "from": s0 + acc, "to": s1 - acc, "ease": "linear", "name": "run"})
			segs.append({"dur": ACCEL_S, "from": s1 - acc, "to": s1, "ease": "out", "name": "run"})
		else:
			segs.append({"dur": maxf((s1 - s0) / v, 1.0), "from": s0, "to": s1, "ease": "smooth", "name": "run"})
		stops_d[str(q["id"])] = {"place": str(q["id"]), "side": 0, "gap": 0.5, "wait": [[(q["pier"] as Vector2).x, 0.0, (q["pier"] as Vector2).y]]}
		R.stops.append({"id": str(q["id"]), "name": str(q["name"]), "row": q["row"], "pier": q["pier"], "s": s0})
	R.period = 0.0
	for sg: Dictionary in segs:
		R.period += float(sg["dur"])
	R.S = {"id": "ferry." + lake_id, "kind": "ferry", "name": "the %s ferry" % str(L["name"]),
		"track": {"pts": tpts, "cum": cum, "len": total},
		"timeline": {"period": R.period, "phase": 0.0, "segments": segs},
		"cars": [{"k": 0, "off": 0.0, "b": 4.0, "cap": {"seats": 8, "stand": 12}, "sealed": false, "hull": HULL,
			"doors": [{"id": "gang", "side": 1, "at": [0.0, float(DECK["y"]), 0.0]}],   # (starboard: the long-tail's gangway and its gap in the rail, |z| < 0.5)
			"seats": [], "stand": [[-0.6, float(DECK["y"]), -1.8], [0.6, float(DECK["y"]), -1.8], [0.0, float(DECK["y"]), -0.6],
				[-0.6, float(DECK["y"]), 0.6], [0.6, float(DECK["y"]), 0.6], [0.0, float(DECK["y"]), 1.8]]}],
		"stops": stops_d,
		"doorLag": KGamePace.world_s(DWELL_GAME_S) * 0.1, "doorClose": KGamePace.world_s(DWELL_GAME_S) * 0.1}   # (the gangway: down a tenth into the dwell, up a tenth before it ends; fixed seconds outlasted a shorter dwell and the ship never opened)
	return R


static func _nbrs(c: int, nx: int, nz: int) -> Array:
	var out: Array = []
	var i := c % nx
	var j := c / nx
	for dj in [-1, 0, 1]:
		for di in [-1, 0, 1]:
			if di == 0 and dj == 0:
				continue
			var a: int = i + di
			var b: int = j + dj
			if a >= 0 and b >= 0 and a < nx and b < nz:
				out.append(b * nx + a)
	return out


## the shortest way between two cells of the lake (breadth first, 8-way): the cells in order
static func _cells_path(a: int, b: int, comp: PackedInt32Array, lake: int, nx: int, nz: int) -> Array:
	if a == b:
		return [a]
	var prev := {a: -1}
	var q: Array = [a]
	var head := 0
	while head < q.size():
		var c: int = q[head]
		head += 1
		if c == b:
			break
		for nb: int in _nbrs(c, nx, nz):
			if comp[nb] == lake and not prev.has(nb):
				prev[nb] = c
				q.append(nb)
	if not prev.has(b):
		return [a, b]
	var path: Array = [b]
	while int(path[-1]) != a:
		path.append(prev[int(path[-1])])
	path.reverse()
	return path


## the way with every corner dropped that open water lets it skip (sampled every 200 m)
static func _straighten(way: Array, sphere: Node) -> Array:
	if way.size() <= 2:
		return way
	var out: Array = [way[0]]
	var i := 0
	while i < way.size() - 1:
		var j := way.size() - 1
		while j > i + 1 and not _open(way[i], way[j], sphere):
			j -= 1
		out.append(way[j])
		i = j
	return out


static func _open(a: Vector2, b: Vector2, sphere: Node) -> bool:
	var n := int(ceil(a.distance_to(b) / 200.0))
	for k in range(1, n):
		var p := a.lerp(b, float(k) / float(n))
		if float(sphere.call("coast_c_at", p.x, p.y)) >= WET_C * 0.5:
			return false
	return true


## the ferry's way through the water (m per world second): SPEED_MPS, or its hull's own with hull_speed on
static func speed_mps() -> float:
	if hull_speed and RideCars.WATERCRAFT_SPECS.has(HULL):
		return float((RideCars.WATERCRAFT_SPECS[HULL] as Dictionary).get("speed_mps", SPEED_MPS))
	return SPEED_MPS


## a passenger's needs while aboard (KPartyCombat.pass_hours' ctx): near rest, travel.labour.ride. The sphere advances
## no needs yet, on foot or aboard: this is the context its caller passes for the hours spent on the ride
## a leg's real seconds under way over `drawn_m` of track at `v` (m a real second): the run at v, plus ACCEL_S for
## gathering way and taking it off (half the leg's accel time each lost against a steady run). The foot's rule:
## drawn_m / v, the same ground at the same speed
static func leg_s(drawn_m: float, v: float) -> float:
	var acc := v * ACCEL_S * 0.5
	if drawn_m > acc * 3.0:
		return drawn_m / v + ACCEL_S
	return maxf(drawn_m / v, 1.0)


static func needs_ctx() -> Dictionary:
	return {"act": "ROAD", "labour": KGamePace.RIDE_LABOUR}


func stop_of(row: Dictionary) -> String:
	for s_v: Variant in stops:
		if str((s_v as Dictionary)["id"]) == str(row.get("id", "")):
			return str(row["id"])
	return ""


func stop(id: String) -> Dictionary:
	for s_v: Variant in stops:
		if str((s_v as Dictionary)["id"]) == id:
			return s_v
	return {}


func pose(t: float) -> Dictionary:
	return KRide.car_pose(S, 0, t)


func dwell_at(t: float) -> Dictionary:
	return KRide.dwell_at(S, t)


## a point of the ship's frame (x across, y up, z along) in the world, at pose P
static func deck_world(P: Dictionary, local: Vector3) -> Vector3:
	var w := KRide.to_world(P, [local.x, local.y, local.z])
	return Vector3(float(w[0]), float(w[1]), float(w[2]))


## the start of the ship's next stand at `stop_id` that has not ended by t
func next_call(stop_id: String, t: float) -> float:
	var n := stops.size()
	var g := (int(floor(t / period)) - 1) * n
	for k in 4 * n + 2:
		var d := KRide.dwell(S, g + k)
		if str(d["stop"]) == stop_id and float(d["t1"]) > t:
			return float(d["t0"])
	return INF
