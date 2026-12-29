extends SceneTree
## Whether people can walk every way Battered Port's sim sends them by, headless:
##   godot --headless --path godot --script res://tests/battered_port_ways_test.gd
## The streets, lanes, stairs and quays between the nodes of the sim's ways, and the ways looked up between those and the doors and
## standing places (battered_port/bp_legs.gd): along each there is a dry floor, no step higher than KTownFooting.STEP and nothing
## solid across it, by the town as it is built; and so along the rides on the hoists, from their platforms up their beds, and before
## the hand carts, from the hoists' heads to every store, works and shop. The cart itself is its model, whole, and cuts into nothing where it is led and
## turned, nor rolls through a basin. No tree stands on a way. The ways looked up belong to the town that is laid now, and every place somebody
## goes to has one. Where the check must fail (the line that ran over the sea, a kiln, a wall, a cart led too far or in a basin) it is shown to.
## Over the bolt-hole under the town a cart stands on the street.
const Legs := preload("res://battered_port/bp_legs.gd")
const Ships := preload("res://battered_port/bp_ships.gd")

var fails := 0
var passes := 0
var F: RefCounted
var led: Array = []                     # the stretches a cart is led over, [from, to] each
const COMES := 10.0                     # m a cart is led before it is looked at


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


## can one walk straight from one point to another
func _clear(a: Vector2, b: Vector2, ya: float = NAN, yb: float = NAN) -> bool:
	return F.call("clear", a, b, ya, yb, 0.0, F.STEP)


func _initialize() -> void:
	var scene: Node3D = (load("res://battered_port.tscn") as PackedScene).instantiate()
	scene.set("enable_crowd", false)
	root.add_child(scene)
	while scene.get("sim") == null:
		await process_frame
	await process_frame
	scene.set_process(false)
	scene.set_physics_process(false)
	var sim: Node3D = scene.get("sim")
	F = sim.get("footing")
	_streets(sim)
	_rides(sim)
	_ways(sim)
	_cart_model()
	_carts(sim)
	_by_hand(sim)
	_trees(sim, scene.get("flora"))
	_faults(sim)
	print("battered_port_ways_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _streets(sim: Node3D) -> void:
	var walk: RefCounted = sim.get("walk")
	var ys: PackedFloat32Array = sim.get("nav_y")
	var laid: Array = sim.get("laid")["ways"]
	var way: PackedInt32Array = sim.get("nav_way")
	var bad: Array = []
	var n := 0
	for i in int(walk.call("size")):
		var a: Vector2 = sim.call("nav_pt", i)
		for e: Array in walk.get("adj")[i]:
			var j: int = e[0]
			if j < i or str(e[2]).begins_with("hoist"):
				continue                    # (_rides)
			n += 1
			var b: Vector2 = sim.call("nav_pt", j)
			if not _clear(a, b, ys[i], ys[j]):
				bad.append("%s %s to %s" % [laid[way[i]]["id"] if way[i] >= 0 else str(e[2]), a, b])
	ok("every stretch of the streets can be walked", bad.is_empty() and n > 900, "%d of %d not%s" % [bad.size(), n, "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])
	ok("the ways of the cove hang together on foot", str(sim.get("metrics")["cove_gaps"]) == " none", str(sim.get("metrics")["cove_gaps"]))


## the first and the last of each of a hoist's files, and the last who stands in its gaps, going up and going down: from its platform's node to their place on it, along the
## bed (a metre at a time) and off it to the node at the head. Nothing stands across them, and what is under them is the bed the sim has them
## on: its sleepers and the treads of the stair across it lie up to 0.45 m over its line. (Nobody climbs there: it is 2 m up a metre)
func _rides(sim: Node3D) -> void:
	var bad: Array = []
	var n := 0
	for h: Dictionary in sim.get("hoists"):
		var laid: Dictionary = sim.get("laid")["extras"]["hoists"][h["i"]]
		var on: Array = laid["boardWay"][0]
		for up: bool in [true, false]:
			for j in 3 * (sim.get("FILE_SIDE") as Array).size():
				var k: int = [0, int(sim.get("FILE_LONG")) - 1, int(sim.get("HOIST_PEOPLE")) - 1][j % 3]
				var a: Vector2 = sim.call("_in_file", h, k, up, false, j / 3)
				var b: Vector2 = sim.call("_in_file", h, k, up, true, j / 3)
				var line: Array = [[Vector2(on[0], on[1]), float(on[2])]]
				for i in ceili(a.distance_to(b)) + 1:
					var q := a.move_toward(b, i)
					line.append([q, sim.call("_bed_y", h, q.y)])
				line.append([h["top"], float(laid["top"]["y"])])
				for i in line.size() - 1:
					n += 1
					if absf(float(F.call("floor_at", line[i][0], line[i][1])) - line[i][1]) > 0.45 or not F.call("clear", line[i][0], line[i + 1][0], line[i][1], line[i + 1][1], 0.0, 1.0):
						bad.append("%s %s %d in lane %d, %s to %s" % [h["id"], "up" if up else "down", k, j / 3, line[i][0], line[i + 1][0]])
	ok("who rides a hoist stands on its platform and its bed all the way", bad.is_empty() and n > 8000, "%d of %d metres not%s" % [bad.size(), n, "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])


func _ways(sim: Node3D) -> void:
	var legs: RefCounted = sim.get("legs")
	ok("the ways to the doors and standing places were looked up in the town as it is laid", not legs.get("stale"), "else run tools/bake_battered_port_legs.gd")
	var P: Dictionary = sim.get("places")
	var bad: Array = []
	var off: Array = []                 # those that end at no node
	var none: Array = []                # places without: a way from the door for all, from their standing places for those out of doors
	var n := 0
	for id: String in P:
		var p: Dictionary = P[id]
		var y := float(p["y"])
		var lines: Array = p.get("ways", []) + ([p["way"]] if p.has("way") else [])
		var to: Array = p.get("ways_to", []) + ([p["way_to"]] if p.has("way") else [])
		if str(p["kind"]) != "raid" and (not p.has("way") or (bool(p["outdoor"]) and not (p["spots"] as Array).is_empty() and not p.has("ways"))):
			none.append(id)
		for k in lines.size():
			var line: PackedVector2Array = lines[k]
			n += 1
			if (sim.call("nav_pt", to[k]) as Vector2).distance_to(line[-1]) > 0.01:
				off.append(id)
			for i in line.size() - 1:
				if not _clear(line[i], line[i + 1], y, y):
					bad.append("%s %s, %s to %s" % [id, p["key"], line[i], line[i + 1]])
					break
	ok("every way to a door or a standing place can be walked", bad.is_empty() and n > 2000, "%d of %d not%s" % [bad.size(), n, "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])
	ok("each ends on a street", off.is_empty(), "%d not: %s" % [off.size(), ", ".join(off.slice(0, 8))])
	ok("every place has one", none.is_empty(), "%d not: %s" % [none.size(), ", ".join(none.slice(0, 8))])


## the hand cart as it is drawn is its model taken apart: no triangle of it lost, twice there or moved, and with a wheel turns nothing but the wheel
func _cart_model() -> void:
	var proto: Dictionary = Ships.cart_proto()
	if proto.is_empty():
		print("SKIP  the hand cart as it is drawn: no data/vehicles/carts-sleds.glb in this checkout (git lfs pull)")
		return
	var mids := func(A: Array) -> Array:             # (the middle of each triangle)
		var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]
		return range(0, I.size(), 3).map(func(i: int) -> Vector3: return (V[I[i]] + V[I[i + 1]] + V[I[i + 2]]) / 3.0)
	var whole: Array = []
	var parts: Array = []
	var off := 0                                     # what turns with a wheel and is not in it
	for s: Dictionary in proto["surfaces"]:
		whole.append_array(mids.call(s["arrays"]))
	var cart: Node3D = Ships.cart_node(proto)
	for part: Node3D in cart.get_children():
		for mi: Node in part.get_children():
			if mi is MeshInstance3D:
				for p: Vector3 in mids.call((mi as MeshInstance3D).mesh.surface_get_arrays(0)):
					off += int(part.name != "Body" and (absf(p.x) > 0.08 or Vector2(p.y, p.z).length() > Ships.CART_HUB.y))
					parts.append(p + part.position)
	cart.free()
	var lost := whole.filter(func(w: Vector3) -> bool: return not parts.any(func(p: Vector3) -> bool: return p.distance_to(w) < 0.001))
	ok("the hand cart as it is drawn is its model, whole, and with a wheel turns nothing but the wheel",
		parts.size() == whole.size() and whole.size() > 100 and lost.is_empty() and off == 0,
		"%d triangles of %d, %d not where they were, %d on a wheel and not of it" % [parts.size(), whole.size(), lost.size(), off])


## the carters' ways: from every store, works and shop of the rim to every hoist's head and every cart's bay and back, as their carts are led
## there, laid down, turned about and led on
func _carts(sim: Node3D) -> void:
	var P: Dictionary = sim.get("places")
	var bay: Vector2 = sim.get("carts")[0]["bay"]
	var ends: Array = (sim.get("carts") as Array).map(func(c: Dictionary) -> Array: return [c["bay"], c["bay"]])        # [where a cart stands, the point it is sent to to come there]
	for h: Dictionary in sim.get("hoists"):
		var head: Vector2 = P[h["head"]]["door"]
		ends.append([sim.call("_cart_leg", bay, head, 0.0)["end"], head])
	var seen := {}
	var bad: Array = []
	var lots := {}
	var cuts := {}
	var looks := [0]
	for id: String in P:
		if not sim.call("_cart_door", P[id]):
			continue
		var door: Vector2 = P[id]["door"]
		var stop: Vector2 = sim.call("_cart_leg", bay, door, 0.0).get("end", door)
		for e: Array in ends:
			for by: Array in [[e[0], door, e[1]], [stop, e[1], door]]:       # (to the store and back, and from the store and back)
				var trip: Array = Ships.there_and_on(sim, by[0], by[1], by[2])
				if trip.is_empty():
					bad.append("%s: no way from %s to %s and on to %s" % [id, by[0], by[1], by[2]])
					continue
				var new: Array = []             # from when till when the cart is where none was looked at before
				var t := 0.0
				for leg: Dictionary in trip:
					var pts: Array = leg["pts"] + [leg["hand"]]
					var s := 0.0
					for i in pts.size() - 1:
						var step: Array = [pts[i], pts[i + 1]] + ([trip[0]["hand"]] if leg.has("turn") and i == 0 else [])      # (and how it stood)
						var on := t
						s += (pts[i] as Vector2).distance_to(pts[i + 1])
						t = minf(float(leg["t0"]) + s / float(sim.CART_M_MIN), leg["t1"]) if i < pts.size() - 2 else float(leg["t1"]) + Ships.LAID_MIN
						if seen.has(step):
							continue
						seen[step] = true
						if new.is_empty() or new[-1][1] < on:
							new.append([on, t])
						new[-1][1] = t
						if not _clear(pts[i], pts[i + 1]):
							bad.append("%s, %s to %s" % [id, pts[i], pts[i + 1]])
					var lot: String = sim.call("building_clip_lot", leg["end"])
					if lot != "":
						lots[leg["end"]] = lot
				for w: Array in new:
					var hand: Array = [null]
					# (it comes to where nobody has looked yet the way it does come: its wheels cut the last corner behind its carter)
					Ships.walk_cart(sim, trip, maxf(0.0, w[0] - COMES / float(sim.CART_M_MIN)), w[1], 0.5, func(at: Transform3D, cp: Dictionary) -> bool:
						if cp["at"] < w[0]:
							return false
						looks[0] += 1
						if Ships.cart_cuts(at, F):
							cuts.get_or_add(id, []).append(at.origin)
						if not cp["moving"] and hand[0] != null and not _clear(hand[0], cp["hand"]):
							bad.append("%s, round the cart at %s" % [id, cp["pos"]])
						hand[0] = null if cp["moving"] else cp["hand"]
						return false)
	led = seen.keys()
	ok("a carter can walk every way a cart goes, and round it where it is turned", bad.is_empty() and seen.size() > 1000, "%d of %d stretches not%s" % [bad.size(), seen.size(), "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])
	ok("a cart stops outside the lots", lots.is_empty(), "%s" % lots)
	ok("a cart that is led there, laid down, turned about and led on cuts into nothing, and no wheel of it is in water", cuts.is_empty() and looks[0] > 5000, "looked at in %d places; into something on the way to %s" % [looks[0], cuts.keys().map(func(k: String) -> String: return "%s at %s, %d looks" % [k, cuts[k][0], cuts[k].size()])])


## from where a cart stops to the door it serves its carter carries the load by hand: every stretch of that can be walked. (Straight to the door
## it could not, at some)
func _by_hand(sim: Node3D) -> void:
	var P: Dictionary = sim.get("places")
	var bay: Vector2 = sim.get("carts")[0]["bay"]
	var bad: Array = []
	var shut: Array = []
	var n := 0
	var far := [0.0, ""]
	for id: String in P:
		if not sim.call("_cart_door", P[id]):
			continue
		var trip: Array = Ships.there_and_on(sim, bay, P[id]["door"], bay)
		if trip.is_empty():
			continue
		var way: Dictionary = sim.call("_carry_way", trip[0]["hand"], P[id])
		if way.is_empty():
			continue                        # (the door is at hand)
		n += 1
		var y := float(P[id]["y"])
		var pts: Array = way["pts"]
		if float(way["min"]) > far[0]:
			far = [way["min"], id]
		for i in pts.size() - (2 if way["in"] else 1):              # (from the doorstep on he is indoors)
			if not _clear(pts[i], pts[i + 1], y, y) and not _clear(pts[i], pts[i + 1]):
				bad.append("%s, %s to %s" % [id, pts[i], pts[i + 1]])
				break
		if not _clear(pts[0], pts[-2 if way["in"] else -1], y, y):
			shut.append(id)
	ok("what a carter carries by hand between his cart and a door goes by a way that can be walked", bad.is_empty() and n > 20 and not shut.is_empty(), "%d ways, the longest %.0f minutes (%s), %d round by the streets; straight to the door something stands at %d; %d not%s" % [n, far[0], far[1],
		int((sim.get("metrics") as Dictionary).get("carry_round", 0)), shut.size(), bad.size(), "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])


## the trees of the isle, which the footing does not know: no bark on a way between the ankles and the head of who walks there
func _trees(sim: Node3D, flora: Node) -> void:
	var bark := {}                      # 0.25 m cells of the plan -> how high the corners of the trunks in them are
	for n: Node in flora.get_children():
		if str(n.name).begins_with("Trunks"):
			for p: Vector3 in (n as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				bark.get_or_add(Vector2i((Vector2(p.x, p.z) * 4.0).floor()), []).append(p.y)
	var lines: Array = []               # [whose way, the way, about how high it lies]
	for p: Dictionary in (sim.get("places") as Dictionary).values():
		for line: PackedVector2Array in p.get("ways", []) + ([p["way"]] if p.has("way") else []):
			lines.append([p["id"], line, float(p["y"])])
	for s: Array in led:                # (a cart is as wide as the sim keeps clear for it)
		var by: Vector2 = (s[1] - s[0]).orthogonal().normalized() * float(sim.CART_HALF_W)
		for k: float in [-1.0, 0.0, 1.0]:
			lines.append(["a cart", PackedVector2Array([s[0] + by * k, s[1] + by * k]), NAN])
	var bad := {}
	for l: Array in lines:
		var line: PackedVector2Array = l[1]
		for i in line.size() - 1:
			for k in ceili(line[i].distance_to(line[i + 1]) / 0.2) + 1:
				var q := line[i].move_toward(line[i + 1], k * 0.2)
				var up: Array = bark.get(Vector2i((q * 4.0).floor()), [])
				if up.is_empty() or bad.has(l[0]):
					continue
				var y: float = F.call("floor_at", q, l[2])
				if up.any(func(b: float) -> bool: return b > y + 0.1 and b < y + F.HEAD):
					bad[l[0]] = q
	ok("no tree stands on a way", bad.is_empty() and bark.size() > 10000 and led.size() > 1000, "%d cells of bark, on the ways of %d %s" % [bark.size(), bad.size(), bad])


## what must not pass: the old straight line from the west boom tower over the harbour, the old passage to the vault over open water,
## a line through a pottery kiln, and through a villa's wall; a cart that is led on from where it stops to a hoist's platform, and one that
## stands in the water by a granary
func _faults(sim: Node3D) -> void:
	var P: Dictionary = sim.get("places")
	var L := {}
	for l: Dictionary in (sim.get("town") as RefCounted).call("_plan_lots"):
		L[l["id"]] = l
	var through := func(id: String) -> bool:
		var half := Vector2(0.0, float(L[id]["d"]) * 0.5 + 1.0)
		return _clear(sim.call("_lot_local", L[id], 0.0, half.y), sim.call("_lot_local", L[id], 0.0, -half.y))
	ok("a line over the harbour, one over the cave's water, one through a kiln and one through a villa are not",
		not _clear(Vector2(-57.0, 392.0), Vector2(-160.0, -120.0)) and not _clear(Vector2(-200.0, -60.0), Vector2(-245.0, -5.0)) and
		not through.call("rim:206") and not through.call("rim:10"), "rim:206 is an %s, rim:10 an %s" % [P["rim:206"]["key"], P["rim:10"]["key"]])
	var into := 0
	for h: Dictionary in sim.get("hoists"):
		var door: Vector2 = P[h["head"]]["door"]
		var end: Array = sim.call("_cart_end", door)
		sim.get("_cart_ends").erase(door)       # (as if nobody had looked up where it must stop)
		var leg: Dictionary = sim.call("_cart_leg", sim.get("carts")[0]["bay"], door, 0.0)
		sim.get("_cart_ends")[door] = end
		var hit := [0]
		Ships.walk_cart(sim, [leg], float(leg["t1"]) - 38.0 / float(sim.CART_M_MIN), leg["t1"], 0.25, func(at: Transform3D, _cp: Dictionary) -> bool:
			hit[0] = int(Ships.cart_cuts(at, F))
			return hit[0] == 1)
		into += hit[0]
	ok("a cart led on to the platform of a hoist cuts into the winding house", into == 4, "at %d of 4" % into)
	var pool: Vector2 = sim.call("_lot_local", L["rim:36"], 7.2, 0.0)
	ok("nor may one stand in the basin of a granary", Ships.cart_cuts(Transform3D(Basis.IDENTITY, Vector3(pool.x, F.floor_at(pool), pool.y)), F), "rim:36 is an %s" % P["rim:36"]["key"])
	# (the bolt-hole runs under the west of the town: one at rim:383's door stood 14 cm in the street with a wheel over its edge, 2026-12-29)
	var under: Array = sim.get("town").get("bolt")["pts"]
	var over := range(11).map(func(i: int) -> Vector2: return Vector2(under[1][0], under[1][1]).lerp(Vector2(under[2][0], under[2][1]), i / 10.0))
	ok("over the bolt-hole a cart has the town under it, and only who is down there the tunnel's floor", over.all(func(q: Vector2) -> bool:
		return absf(float(sim.call("rim_y", q.x, q.y)) - F.floor_at(q)) < 0.3 and F.floor_at(q) > 50.0 and float(sim.call("foot_y", q.x, q.y)) < 5.0),
		"%s" % [over.map(func(q: Vector2) -> String: return "%.1f/%.1f" % [sim.call("rim_y", q.x, q.y), sim.call("foot_y", q.x, q.y)])])
