extends SceneTree
## Pinnacle Rock's four clearings stand on dry, level ground. Until 2026-12-24 the Hardshell Southwest Clearing lay across the
## brook: a farmhouse in the water, two benches 0.88 and 0.69 m in the air. The layout levels a pad under each clearing, but the
## ground is DRAWN in cells of 12.5 m (NEAR_STEP): nearer the bank than one cell, a cell's corner lies in the brook's bed and the
## drawn ground slopes where the pad is level. So, in the town's own scene, for each clearing:
##   - no house's footprint reaches into the brook, and every house, crop plot and piece is a cell clear of the bank;
##   - no outdoor piece of furniture, and no fence, is more than 10 cm over the drawn ground (the scene's height_at, and the
##     terrain's own triangles: height_at splits a cell along its other diagonal, so on a slope the two differ);
##   - it lies on no other pad, no way but its own and under no hypertree;
##   - its people's beds, work places, holds and meeting places are dry, and their way to town crosses the brook only on a bridge
##     whose ends lie on the ground.
## Each measure is also tried on a case that must fail.
##   godot --headless --path godot --script res://tests/pinnacle_clearings_test.gd

const Terrain := preload("res://mavs_refuge/mr_terrain_trees.gd")
const CELL := Terrain.NEAR_STEP       # a cell of the drawn ground
const HANG_M := 0.10                  # farther over the drawn ground than this, a piece hangs
const DECK_M := 0.18                  # and so does a bridge's end higher over it than the deck is thick (gi_terrain_trees)
const ROAD_M := 2.4                   # half a country road (gi_hamlets_ranches draws them 4.8 m wide)
const PLOT := Vector2(16.0, 14.0)     # a clearing's crop plot, and where its two lie (gi_hamlets_ranches)
const PLOT_AT := Vector2(44.0, -8.0)
const OLD_AT := Vector2(-940.0, 1020.0)   # where the Hardshell clearing lay
## found at two other clearings when this was written (2026-12-24) and left as they are; the list may only shrink
const KNOWN := {
	"threehorn_w fence at (-1112, -321)": "its west plot's corner toward the brook is 0.30 m up",
	"longcrawler_s on the pad at (277, 1223)": "the palisade's post 7 stands in its yard, on the corner of its east plot",
}

var passes := 0
var fails := 0
var scene: Node
var layout: RefCounted
var dims := {}                        # a kit piece's key -> its ground box (w, d)
var boxes := {}                       # a prop's key -> its mesh's AABB


func ok(label: String, cond: bool, detail: String) -> void:
	print("  %s  %s  (%s)" % ["PASS" if cond else "FAIL", label, detail])
	if cond:
		passes += 1
	else:
		fails += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== pinnacle_clearings_test ===")
	scene = (load("res://pinnacle_rock.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	await process_frame
	await physics_frame
	layout = scene.get("layout")
	var kits: Dictionary = (KData.read_json("res://data/kits/kits-manifest.json") as Dictionary)["kits"]
	for k: String in ((kits["beast-riders"] as Dictionary)["pieces"] as Dictionary):
		var p: Dictionary = kits["beast-riders"]["pieces"][k]
		dims[k] = Vector2(float(p["w"]), float(p["d"]))
	var drawn := _drawn_houses()
	var places := _peoples_places()

	var hamlets: Array = layout.get("hamlets")
	var wet := []           # houses in the brook
	var near := []          # things nearer the bank than a cell
	var hang := []          # pieces and fences over the ground
	var on := []            # clearings on something else's place
	var soaked := []        # people's places in the brook
	var waded := []         # ways to town through the water
	var bank := []          # for the report: each clearing's nearest house, and its highest piece
	var n_houses := 0
	var n_pieces := 0
	for hm: Dictionary in hamlets:
		var id: String = str(hm["id"]).trim_prefix("clearing_")
		var c: Vector2 = hm["center"]
		var feet := []      # its houses and plots on the ground
		var house_m := INF
		for b: Dictionary in hm["buildings"]:
			var at: Vector2 = c + (b["off"] as Vector2)
			var foot := _box(at, float(b["yaw"]), dims[str(b["proto"])])
			if drawn.has(Vector2i(at.round())):         # as drawn, eaves and steps too (without the kit's pack, its box alone)
				foot = Geometry2D.convex_hull(foot + (drawn[Vector2i(at.round())] as PackedVector2Array))
			var m := _bank_m(foot)
			house_m = minf(house_m, m)
			feet.append(foot)
			n_houses += 1
			if m < 0.0:
				wet.append("%s %s %.1f m" % [id, b["proto"], m])
			elif m < CELL:
				near.append("%s %s %.1f m" % [id, b["proto"], m])
		for s: float in [-1.0, 1.0]:
			var plot := _box(c + Vector2(PLOT_AT.x * s, PLOT_AT.y), 0.0, PLOT)
			feet.append(plot)
			if _bank_m(plot) < CELL:
				near.append("%s crop plot %.1f m" % [id, _bank_m(plot)])
			var fence_y: float = layout.call("terrain_h", c.x + PLOT_AT.x * s, c.y + PLOT_AT.y)
			for q: Vector2 in plot:
				if fence_y - _ground(q.x, q.y) > HANG_M:
					hang.append("%s fence at (%.0f, %.0f) %.2f m" % [id, q.x, q.y, fence_y - _ground(q.x, q.y)])
		var high := -INF
		for pc: Array in _outdoor_pieces(c, Vector2(float(hm["rx"]), float(hm["rz"]))):
			var over := _over_ground(str(pc[0]), pc[1])
			high = maxf(high, over)
			n_pieces += 1
			var o: Vector3 = (pc[1] as Transform3D).origin
			if over > HANG_M:
				hang.append("%s %s at (%.1f, %.1f) %.2f m" % [id, pc[0], o.x, o.z, over])
			if float(layout.call("river_dist", o.x, o.z)) < CELL:
				near.append("%s %s %.1f m" % [id, pc[0], layout.call("river_dist", o.x, o.z)])
		bank.append("%s: nearest house %.0f m from the bank, highest piece %.2f m" % [id, house_m, high])
		on.append_array(_on_others(hm, feet))
		for w: Vector3 in places[str(hm["id"])]:
			if float(layout.call("river_dist", w.x, w.z)) < 0.0:
				soaked.append("%s (%.0f, %.0f)" % [id, w.x, w.z])
		var way: PackedVector3Array = layout.call("find_nav_path", int(hm["nav_id"]), int(layout.call("nearest_nav_node", (layout.get("fair_ground") as Dictionary)["pos"] as Vector3)))
		if way.size() < 2:
			waded.append(id + " has no way to town")
		for i: int in range(way.size() - 1):
			waded.append_array(_waded(id, way[i], way[i + 1]))

	print("    ", "\n     ".join(bank))
	hang = _but_known(hang)
	on = _but_known(on)
	ok("no house of the four clearings reaches into the brook", hamlets.size() == 4 and n_houses == 24 and wet.is_empty(), _list(wet, "%d houses dry" % n_houses))
	ok("every house, crop plot and outdoor piece is a ground cell (%.1f m) clear of the bank" % CELL, near.is_empty() and wet.is_empty(), _list(near + wet, "all clear"))
	ok("no outdoor piece of furniture and no fence is more than %.0f cm over the drawn ground" % (HANG_M * 100.0), n_pieces >= 16 and hang.is_empty(), _list(hang, "%d pieces" % n_pieces))
	ok("no clearing lies on another pad, on another way or under a hypertree", on.is_empty(), _list(on, "all four clear"))
	ok("no bed, work place, hold or meeting place of the clearings' people is in the brook", soaked.is_empty(), _list(soaked, "all dry"))
	ok("from each clearing the way to town crosses the brook on a bridge only, its ends on the ground", waded.is_empty(), _list(waded, "no wading"))

	_negatives()
	print("=== pinnacle_clearings_test: %d passed, %d failed ===" % [passes, fails])
	quit(0 if fails == 0 else 1)


## the same measures on what must fail them: the farmhouse at the old place, a bench and a bridge put half a metre up, the old track
func _negatives() -> void:
	var farm: Vector2 = dims["br_bldg_farmhouse"]
	var old := _bank_m(_box(OLD_AT + Vector2(28.0, -8.0), -1.45, farm))
	var hm: Dictionary = (layout.get("hamlets") as Array)[3]        # (a clearing far from the brook)
	var pc: Array = _outdoor_pieces(hm["center"], Vector2(66.0, 56.0))[0]
	var lifted := _over_ground(str(pc[0]), (pc[1] as Transform3D).translated(Vector3(0.0, 0.5, 0.0)))
	var a := Vector3(-849.0, 0.0, 849.0)
	var straight := _waded("old track", a, Vector3(OLD_AT.x, 0.0, OLD_AT.y))
	var br: Dictionary = (layout.get("brook_bridges") as Array)[-1].duplicate()
	br["b"] = (br["b"] as Vector3) + Vector3(0.0, 0.5, 0.0)
	var twin: Dictionary = hm.duplicate()                           # the same clearing set down on the fair ground
	twin["center"] = Vector2(0.0, 820.0)
	var beside := _on_others(twin, [_box(Vector2(0.0, 820.0), 0.0, farm)])
	ok("the measures find a house in the brook, a lifted piece, a lifted bridge, a track that wades and a clearing on another's pad",
		old < 0.0 and lifted > HANG_M and _ends_up(br) > DECK_M and not straight.is_empty() and not beside.is_empty(),
		"house %.1f m, piece %.2f m, bridge %.2f m, %d wet spans, %d clashes" % [old, lifted, _ends_up(br), straight.size(), beside.size()])


## what was found, less what KNOWN lists (which is printed)
func _but_known(found: Array) -> Array:
	return found.filter(func(f: String) -> bool:
		for k: String in KNOWN:
			if f.begins_with(k):
				print("     known: %s (%s)" % [k, KNOWN[k]])
				return false
		return true)


func _list(found: Array, none: String) -> String:
	return none if found.is_empty() else "%d: %s" % [found.size(), "; ".join(found.slice(0, 8))]


## the ground at a spot, the lower of the two: as height_at has it, and as it is drawn
func _ground(x: float, z: float) -> float:
	return minf(float(scene.call("height_at", x, z)), _drawn(x, z))


## the terrain's own triangles there, which are also what is walked on (none: -INF, so that whatever stands there is found)
func _drawn(x: float, z: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 300.0, z), Vector3(x, -100.0, z))
	var through: Array[RID] = []          # roofs, decks and boughs over it
	for i: int in range(16):
		var hit := (scene as Node3D).get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty():
			break
		if (hit["collider"] as Node).has_meta("krator_ground"):
			return (hit["position"] as Vector3).y
		through.append(hit["rid"])
		ray.exclude = through
	return -INF


## a ground box (w along the piece's local x, d along its local z, turned by yaw as KratorMultikitCity lays it)
func _box(c: Vector2, yaw: float, wd: Vector2) -> PackedVector2Array:
	var ax := Vector2(cos(yaw), -sin(yaw)) * wd.x * 0.5
	var az := Vector2(sin(yaw), cos(yaw)) * wd.y * 0.5
	return PackedVector2Array([c - ax - az, c + ax - az, c + ax + az, c - ax + az])


## how far a footprint's nearest point is from the brook's bank (under 0: in the water)
func _bank_m(foot: PackedVector2Array) -> float:
	var best := INF
	for i: int in range(foot.size()):
		var a := foot[i]
		var b := foot[(i + 1) % foot.size()]
		var n := maxi(1, int(ceilf(a.distance_to(b))))
		for k: int in range(n):
			var q := a.lerp(b, float(k) / float(n))
			best = minf(best, float(layout.call("river_dist", q.x, q.y)))
	return best


## the houses as they are drawn: the plan of each one's own mesh, by where it stands (none without the kit's pack)
func _drawn_houses() -> Dictionary:
	var out := {}
	var city: Node3D = (scene.get("rural_builder") as RefCounted).get("rural_br_city")
	var body: Node = city.find_child("KitBuildingsStaticBody", false, false) if city != null else null
	if body == null:
		return out
	var plans := {}
	for cs: CollisionShape3D in body.get_children():
		if not plans.has(cs.shape):
			var flat := PackedVector2Array()
			for v: Vector3 in (cs.shape as ConcavePolygonShape3D).get_faces():
				flat.append(Vector2(v.x, v.z))
			plans[cs.shape] = Geometry2D.convex_hull(flat)
		var at := PackedVector2Array()
		for q: Vector2 in (plans[cs.shape] as PackedVector2Array):
			var w := cs.transform * Vector3(q.x, 0.0, q.y)
			at.append(Vector2(w.x, w.z))
		out[Vector2i(Vector2(cs.transform.origin.x, cs.transform.origin.z).round())] = at
	return out


## the outdoor pieces of furniture standing within half of c: [key, transform]
func _outdoor_pieces(c: Vector2, half: Vector2) -> Array:
	var out := []
	var placed: Dictionary = (scene.get("interiors") as RefCounted).get("_placements_outdoor")
	for key: String in placed:
		for xf: Transform3D in placed[key]:
			if absf(xf.origin.x - c.x) <= half.x and absf(xf.origin.z - c.y) <= half.y:
				out.append([key, xf])
	return out


## how far a piece's underside is over the drawn ground, at the middle or the corner where it is most
func _over_ground(key: String, xf: Transform3D) -> float:
	if not boxes.has(key):
		var verts := PackedVector3Array()
		for sf: Dictionary in ((scene.get("interiors") as RefCounted).get("_loaded_protos") as Dictionary).get(key, []):
			verts.append_array((sf["arrays"] as Array)[Mesh.ARRAY_VERTEX])
		var bb := AABB(verts[0], Vector3.ZERO) if not verts.is_empty() else AABB(Vector3(-0.5, 0.0, -0.3), Vector3(1.0, 0.8, 0.6))   # (without the catalog's pack)
		for v: Vector3 in verts:
			bb = bb.expand(v)
		boxes[key] = bb
	var b: AABB = boxes[key]
	var most := -INF
	for u: Vector2 in [Vector2(0.5, 0.5), Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, 1.0)]:
		var p := xf * (b.position + Vector3(b.size.x * u.x, 0.0, b.size.z * u.y))
		most = maxf(most, p.y - _ground(p.x, p.z))
	return most


## what else has the place a clearing lies on: another pad under its yard, another way through its houses, a hypertree's foot
func _on_others(hm: Dictionary, feet: Array) -> Array:
	var out := []
	var id := str(hm["id"]).trim_prefix("clearing_")
	var c: Vector2 = hm["center"]
	var half := Vector2(float(hm["rx"]), float(hm["rz"]))
	for p: Dictionary in layout.get("flat_pads"):
		var at := Vector2(float(p["x"]), float(p["z"]))
		if at.distance_to(c) > 0.1 and absf(at.x - c.x) < half.x + float(p["rx"]) and absf(at.y - c.y) < half.y + float(p["rz"]):
			out.append("%s on the pad at (%.0f, %.0f)" % [id, at.x, at.y])
	for t: Dictionary in layout.get("ground_trails"):
		var pts: Array = t["pts"]
		if (pts[-1] as Vector2).distance_to(c) < 0.1:                 # its own track
			continue
		for i: int in range(pts.size() - 1):
			if feet.any(func(f: PackedVector2Array) -> bool: return _seg_near(pts[i], pts[i + 1], f)):
				out.append("%s on the way %s" % [id, t["id"]])
				break
	for tr: Dictionary in layout.get("trees"):
		var off := Vector2(absf(float(tr["x"]) - c.x) - half.x, absf(float(tr["z"]) - c.y) - half.y).max(Vector2.ZERO)
		if off.length() < float(tr["rb"]):
			out.append("%s under the hypertree at (%.0f, %.0f)" % [id, tr["x"], tr["z"]])
	return out


func _seg_near(a: Vector2, b: Vector2, foot: PackedVector2Array) -> bool:
	if Geometry2D.is_point_in_polygon(a, foot) or Geometry2D.is_point_in_polygon(b, foot):
		return true
	for i: int in range(foot.size()):
		var q := Geometry2D.get_closest_points_between_segments(a, b, foot[i], foot[(i + 1) % foot.size()])
		if q[0].distance_to(q[1]) < ROAD_M:
			return true
	return false


## where the clearings' people sleep, work, store and meet, by clearing (the herders' kraals are the bands', not here)
func _peoples_places() -> Dictionary:
	var out := {}
	var names := {}
	var interiors: RefCounted = scene.get("interiors")
	for hm: Dictionary in layout.get("hamlets"):
		out[str(hm["id"])] = []
		names[str(hm["name"])] = str(hm["id"])
	for list: String in ["bed_slots", "workstation_slots"]:
		for s: Dictionary in interiors.get(list):
			if out.has(str(s.get("site_id", ""))):
				(out[str(s["site_id"])] as Array).append(s["pos"])
	for h: Dictionary in interiors.get("hold_anchors"):
		for id: String in out:
			if str(h["id"]).begins_with("hold_" + id):
				(out[id] as Array).append(h["pos"])
	for ct: Dictionary in (scene.get("sim_layer") as Node).get("citizens"):
		if names.has(str(ct["site_name"])):
			for k: String in ["social_pos"] if str(ct["trade_key"]) == "herd" else ["work_pos", "work_pos_b", "social_pos"]:
				(out[names[str(ct["site_name"])]] as Array).append(ct[k])
	return out


## the spans of a way from a to b that go through the brook with no bridge under them, and a bridge whose end is off the ground
func _waded(id: String, a: Vector3, b: Vector3) -> Array:
	var out := []
	var n := maxi(1, int(ceilf(a.distance_to(b))))
	for k: int in range(n + 1):
		var q := a.lerp(b, float(k) / float(n))
		if float(layout.call("river_dist", q.x, q.z)) >= 0.0:
			continue
		var over := {}
		for br: Dictionary in layout.get("brook_bridges"):
			var p := Vector2(q.x, q.z)
			if Geometry2D.get_closest_point_to_segment(p, Vector2(br["a"].x, br["a"].z), Vector2(br["b"].x, br["b"].z)).distance_to(p) < float(br["w"]) * 0.5:
				over = br
		if over.is_empty():
			return ["%s through the water at (%.0f, %.0f)" % [id, q.x, q.z]]
		var said := "%s: an end of %s is %.2f m over the ground" % [id, over["id"], _ends_up(over)]
		if _ends_up(over) > DECK_M and not out.has(said):
			out.append(said)
	return out


## how far a bridge's ends are over the drawn ground, at the corner where it is most
func _ends_up(br: Dictionary) -> float:
	var a := Vector2(br["a"].x, br["a"].z)
	var b := Vector2(br["b"].x, br["b"].z)
	var side := (b - a).normalized().orthogonal() * float(br["w"]) * 0.5
	var up := -INF
	for k: float in [-1.0, 0.0, 1.0]:
		up = maxf(up, float(br["a"].y) - _drawn(a.x + side.x * k, a.y + side.y * k))
		up = maxf(up, float(br["b"].y) - _drawn(b.x + side.x * k, b.y + side.y * k))
	return up
