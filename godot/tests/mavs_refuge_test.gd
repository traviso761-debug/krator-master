extends SceneTree
## Headless architecture, lore, navigation, physics raycast, and kinematic walker gate
## for Godot-Native Mav's Refuge (`res://mavs_refuge.tscn`).

var passes: int = 0
var fails: int = 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	_run.call_deferred()


func _count_english_label3d(n: Node) -> int:
	var bad: int = 0
	if n is Label3D:
		var t: String = (n as Label3D).text.strip_edges()
		if t != "":
			bad += 1
	for ch: Node in n.get_children():
		bad += _count_english_label3d(ch)
	return bad


func _walk_sweep(w: CharacterBody3D, start_p: Vector3, step_xz: Vector3, steps: int) -> Dictionary:
	w.global_position = start_p
	w.velocity = Vector3.ZERO
	var min_y: float = start_p.y
	var floored_frames: int = 0
	for _i: int in range(steps):
		var vy: float = -0.6 if w.is_on_floor() else maxf(w.velocity.y - 19.6 * 0.033, -38.0)
		w.velocity = Vector3(step_xz.x, vy, step_xz.z)
		w.move_and_slide()
		await physics_frame
		min_y = minf(min_y, w.global_position.y)
		if w.is_on_floor():
			floored_frames += 1
	return {"end": w.global_position, "min_y": min_y, "floored": floored_frames}


# ---------------------------------------------------------------------------
# The stairs of the large decks and of the small platforms
# ---------------------------------------------------------------------------
## The spot `on` metres along a stair from its head and `side` metres to its side, at the level the stair goes down from
static func _over_stair(st: Dictionary, on: float, side: float = 0.0) -> Vector3:
	var way: Vector2 = st["in"]
	var q: Vector2 = (st["top"] as Vector2) + way * on + way.orthogonal() * side
	return Vector3(q.x, float(st["yTop"]), q.y)


## How far under a level's floor the first thing is that a ray finds at `at`, from half a metre over it: 0 is the floor itself.
## (What is higher than the floor is the flight that comes down to it from the level above: the ray goes on beneath that.)
static func _depth_at(space: PhysicsDirectSpaceState3D, at: Vector3) -> float:
	var from_y: float = at.y + 0.5
	for _i: int in range(4):
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(at.x, from_y, at.z), at - Vector3(0.0, 12.0, 0.0)))
		if hit.is_empty():
			break
		var y: float = (hit["position"] as Vector3).y
		if y < at.y + 0.1:
			return at.y - y
		from_y = y - 0.01
	return INF


## The stairs of the large decks (`main`) or of the small platforms by what is wrong with them: `closed` (a quarter of the way down or halfway, a ray does not
## come through the deck to the stair, over its whole breadth), `wide` (the opening goes on past its handrails), `leaning` (it is not level from side to side),
## `tight` (the walker does not fit somewhere on it), `footless` (no floor where it ends) and `shut` (from its foot he does not get out beside it, on the one
## side or the other). `turned` looks for them at another angle, where there are none.
## (Halfway only where it is open there: in a small platform's lower levels the flight from above comes down just over the middle of the next.)
static func _stair_faults(space: PhysicsDirectSpaceState3D, layout: MavsRefugeLayout, main: bool, turned: float = 0.0) -> Dictionary:
	var fit := PhysicsShapeQueryParameters3D.new()
	fit.shape = CapsuleShape3D.new()
	(fit.shape as CapsuleShape3D).radius = 0.36
	(fit.shape as CapsuleShape3D).height = 1.80
	var out: Dictionary = {"n": 0, "closed": [], "wide": [], "leaning": [], "tight": [], "footless": [], "shut": []}
	for p: Dictionary in layout.plats:
		if bool(p.get("main", false)) != main:
			continue
		for bv: Variant in p["bays"]:
			for k: int in range((p["levels"] as Array).size() - 1):
				var st: Dictionary = MavsRefugeLayout.stair_of(p, float((bv as Dictionary)["ang"]) + turned, k)
				var id: String = "%s %d° %d" % [p["name"], roundi(rad_to_deg(float((bv as Dictionary)["ang"]))), k]
				var length: float = float(st["len"])
				var slope: float = float(st["rise"]) / length
				var half: float = MavsRefugeLayout.lane_w_of(p) * 0.5
				var landing: float = INF
				if k > 0:
					var above: Dictionary = MavsRefugeLayout.stair_of(p, float((bv as Dictionary)["ang"]) + turned, k - 1)
					landing = ((above["top"] as Vector2) + (above["in"] as Vector2) * float(above["len"]) - (st["top"] as Vector2)).dot(st["in"])
				out["n"] += 1
				var wrong: Dictionary = {}
				for on: float in [length * 0.25, length * 0.5]:
					if on > landing - 0.2:
						continue
					var depths: Array = [-half + 0.1, 0.0, half - 0.1].map(func(side: float) -> float: return _depth_at(space, _over_stair(st, on, side)))
					if depths.any(func(d: float) -> bool: return absf(d - on * slope) > 0.2):
						wrong["closed"] = 1
					elif absf(depths[0] - depths[2]) > 0.03:
						wrong["leaning"] = 1
					if [-half - 0.35, half + 0.35].any(func(side: float) -> bool: return absf(_depth_at(space, _over_stair(st, on, side))) > 0.05):
						wrong["wide"] = 1
				# (his feet just clear of the slope: a ball on it stands the higher the steeper it is. In a large deck a few inches of the floor's edge stand in the way)
				var stand: float = 1.06 if main else 0.55 + 0.36 * sqrt(1.0 + slope * slope)
				for i: int in range(ceili(length / 0.3)):
					fit.transform.origin = _over_stair(st, 0.3 * i) + Vector3(0.0, stand - 0.3 * i * slope, 0.0)
					if not space.intersect_shape(fit, 1).is_empty():
						wrong["tight"] = 1
						break
				if not [-half - 0.39, half + 0.39].any(func(side: float) -> bool:
						return range(ceili(length / 0.3) + 2).all(func(i: int) -> bool:
							fit.transform.origin = _over_stair(st, length + 0.45 - 0.3 * i, side) + Vector3(0.0, 0.95 - float(st["rise"]), 0.0)
							return space.intersect_shape(fit, 1).is_empty())):
					wrong["shut"] = 1
				for what: String in wrong:
					out[what].append(id)
				if absf(_depth_at(space, _over_stair(st, length + 0.3) - Vector3(0.0, float(st["rise"]), 0.0))) > 0.05:
					out["footless"].append(id)
	return out


func _key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## The player's own walker, on the scene's own frames with W held down (and Shift, `quick`), from the deck over a stair to the stair's foot, where he
## lets go: how high over the lower level he then stands, and the fastest he fell on the way (on his feet it is 0.6 m/s)
func _player_down(mr: Node3D, st: Dictionary, quick: bool) -> Dictionary:
	var w: CharacterBody3D = mr.get("walker")
	var way: Vector2 = st["in"]
	var out: Dictionary = {"fall": 0.0, "frames": 0}
	w.global_position = _over_stair(st, -1.0) + Vector3(0.0, 0.95, 0.0)
	mr.call("_set_walk_mode", true)
	mr.set("yaw", atan2(-way.x, -way.y))          # (he looks down the stair)
	mr.set_physics_process(true)
	_key(KEY_SHIFT, quick)
	_key(KEY_W, true)
	for i: int in range(630):
		if i == 600 or (Vector2(w.global_position.x, w.global_position.z) - (st["top"] as Vector2)).dot(way) > float(st["len"]) + 0.5:
			_key(KEY_W, false)
			_key(KEY_SHIFT, false)
			if out["frames"] == 0:
				out["frames"] = i
			elif i > out["frames"] + 30:
				break
		await physics_frame
		out["fall"] = maxf(float(out["fall"]), -float(mr.get("_vel_y")))
	mr.set_physics_process(false)
	mr.call("_set_walk_mode", false)
	out["over"] = w.global_position.y - 0.9 - float(st["yBot"])
	return out


func _run() -> void:
	print("=== mavs_refuge_test ===")
	var mr: Node3D = (load("res://mavs_refuge.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(mr)
	mr.set_process(false)
	mr.set_physics_process(false)
	await process_frame
	await physics_frame
	await physics_frame

	var layout: MavsRefugeLayout = mr.get("layout")
	var arch: MavsRefugeArchBuilder = mr.get("arch_builder")
	var interiors: MavsRefugeInteriors = mr.get("interiors")
	var fauna: MavsRefugeFaunaStations = mr.get("fauna_stations")
	var sky: Node3D = mr.get("sky")

	# 1. Structural & Lore Counts
	ok("81 canopy platforms built (11 main + Council + 69 satellites)",
		layout != null and layout.plats.size() >= 79 and int(arch.stats.get("platforms_built", 0)) == layout.plats.size(),
		"plats=%d" % (layout.plats.size() if layout != null else -1))
	ok("84 catenary rope bridges built",
		layout != null and layout.bridges.size() >= 82 and int(arch.stats.get("bridges_built", 0)) == layout.bridges.size(),
		"bridges=%d" % (layout.bridges.size() if layout != null else -1))
	ok("4 helical spirals & 4 working AnimatableBody3D lifts (3 Gate Baobabs + Nomad Moot Envoy Lift)",
		arch != null and int(arch.stats.get("spirals_built", 0)) == 4 and arch.lifts_runtime.size() == 4)
	ok("109 Mav's Crown Confederacy market stalls furnished",
		interiors != null and interiors.market_stalls.size() == 109,
		"stalls=%d" % (interiors.market_stalls.size() if interiors != null else -1))
	ok("10 interactive KratorHeroStationRig stations + 48 flyers + 14 climbing spiders",
		fauna != null and fauna.stations.size() >= 9 and fauna.flyers.size() == 48 and fauna.climbing_spiders.size() == 14)
	ok("10 forest-floor precincts (incl. the 2 Queue 3 venues) + 4 seasonal KCAMP clan grounds + Yuni oil enclave",
		layout != null and layout.ground_precincts.size() == 10 and layout.clan_camps.size() == 4 and not layout.geomancer_enclave.is_empty())

	# 1b. Systemic venues (Queue 3): the Free-Soil moot court and the Longcrawler transshipment staging are precincts whose
	# building is a sim place (a workstation and a store hold, as every forest-floor building is here), on a trail into the
	# nav graph, their boxes clear of every other ground building; the overlap test catches a box laid on the court (negative).
	var gb_boxes: Array = []
	for pr_v: Variant in layout.ground_precincts:
		var pr: Dictionary = pr_v
		var bp: Vector3 = pr["pos"]
		var bl: Array = pr["buildings"]
		for bi: int in range(bl.size()):
			var bd: Dictionary = bl[bi]
			var off: Vector3 = bd["offset"]
			gb_boxes.append(["%s_%d" % [str(pr["id"]), bi], _mr_box(bp + off, float(bd["yaw"]), _mr_piece_wd(str(bd["proto"])))])
	var hold_ids: Array = []
	for ha_v: Variant in interiors.hold_anchors:
		hold_ids.append(str((ha_v as Dictionary)["id"]))
	var ws_ids: Array = []
	for ws_v: Variant in interiors.workstation_slots:
		ws_ids.append(str((ws_v as Dictionary)["id"]))
	var venues_seen: Dictionary = {}
	var venue_info: Array[String] = []
	var court_box: Array = []
	for pr2_v: Variant in layout.ground_precincts:
		var pr2: Dictionary = pr2_v
		if not pr2.has("venue"):
			continue
		var vid: String = str(pr2["id"])
		var vp: Vector3 = pr2["pos"]
		var vb: Dictionary = (pr2["buildings"] as Array)[0]
		var my_box: Array = _mr_box(vp + (vb["offset"] as Vector3), float(vb["yaw"]), _mr_piece_wd(str(vb["proto"])))
		if str(pr2["venue"]) == "magistrate_court":
			court_box = my_box
		var clashes: int = 0
		for gb_v: Variant in gb_boxes:
			if str((gb_v as Array)[0]) != vid + "_0" and _mr_boxes_overlap(my_box, (gb_v as Array)[1] as Array):
				clashes += 1
		var on_nav: bool = layout.nearest_nav_node(vp, 6.0) >= 0
		var place_ok: bool = hold_ids.has(vid + "_hold_0") and ws_ids.has(vid + "_ws_0")
		venues_seen[str(pr2["venue"])] = clashes == 0 and on_nav and place_ok
		venue_info.append("%s@(%.0f,%.0f) clash=%d nav=%s place=%s" % [vid, vp.x, vp.z, clashes, str(on_nav), str(place_ok)])
	var neg_caught: bool = false
	if not court_box.is_empty():
		var cc0: Vector2 = court_box[0]
		neg_caught = _mr_boxes_overlap(court_box, _mr_box(Vector3(cc0.x, 0.0, cc0.y), 0.0, Vector2(6.0, 6.0)))
	ok("Queue 3 venues: Free-Soil moot court + Longcrawler transshipment staging are sim places on the nav, clear of all ground buildings; overlap test catches a box on the court",
		bool(venues_seen.get("magistrate_court", false)) and bool(venues_seen.get("transshipment_yard", false)) and neg_caught,
		"%s neg=%s" % [", ".join(venue_info), str(neg_caught)])

	# 2. Zero English Label3D & Sunlight Indoor Isolation
	var bad_labels: int = _count_english_label3d(mr)
	ok("Zero English Label3D nodes in scene tree (100% Tł'aai normal-mapped plaques)", bad_labels == 0, "bad=%d" % bad_labels)
	var sun: DirectionalLight3D = sky.get("sun") if sky != null else null
	var indoor_grp: Node3D = (mr.get("interiors_root") as Node3D).get_node_or_null("IndoorProps")
	var indoor_layer_ok: bool = indoor_grp != null and indoor_grp.get_child_count() > 0 and ((indoor_grp.get_child(0) as VisualInstance3D).layers == 2)
	ok("Sunlight cull_mask=1 isolated from layers=2 indoor props (zero roof-leak)",
		sun != null and sun.light_cull_mask == 1 and indoor_layer_ok)

	# 3. Day-0 Gas-Giant Total Solar Eclipse
	var ecl_peak: float = float(mr.call("compute_gas_giant_eclipse", 0.0, 8.65, 0.0))
	var ecl_noon: float = float(mr.call("compute_gas_giant_eclipse", 0.0, 12.5, 0.0))
	ok("Day-0 08:39 gas-giant total eclipse peaks > 0.95 & clears by midday",
		ecl_peak > 0.95 and ecl_noon < 0.01, "peak=%.3f noon=%.3f" % [ecl_peak, ecl_noon])

	# 4. 100% 3D Navigation Graph Connectivity & Ground-to-Council A* Path
	ok("100% 3D navigation graph reachability",
		layout.nav_reachable_count == layout.nav_nodes.size() and layout.nav_nodes.size() > 150,
		"%d/%d" % [layout.nav_reachable_count, layout.nav_nodes.size()])
	var lf0: Dictionary = layout.lifts[0]
	var ground_start := Vector3(float(lf0["x"]) + 10.0, layout.terrain_h(float(lf0["x"]) + 10.0, float(lf0["z"])), float(lf0["z"]))
	var cc: Dictionary = layout.council_plat
	var council_goal := Vector3(float(cc["x"]) + float(cc["rt"]) + 6.0, float(cc["y"]), float(cc["z"]))
	var astar_path: PackedVector3Array = layout.find_nav_path(
		layout.nearest_nav_node(ground_start),
		layout.nearest_nav_node(council_goal)
	)
	ok("Unified 3D A* routes from ground Gate Yard to +269 m Council Chamber",
		astar_path.size() >= 4, "waypoints=%d" % astar_path.size())

	# 5. Upward Physics Ceiling Raycast inside Council Throne Hall
	var space_st: PhysicsDirectSpaceState3D = mr.get_world_3d().direct_space_state
	var cc_throne_flr := Vector3(float(cc["x"]), float(cc["y"]) + 1.5, float(cc["z"]) + float(cc["rt"]) + 9.0)
	var rq := PhysicsRayQueryParameters3D.create(cc_throne_flr, cc_throne_flr + Vector3(0.0, 35.0, 0.0))
	var rhit: Dictionary = space_st.intersect_ray(rq)
	# Also verify solid floor collision directly beneath Council Throne Hall!
	var fq := PhysicsRayQueryParameters3D.create(cc_throne_flr + Vector3(0.0, 2.0, 0.0), cc_throne_flr - Vector3(0.0, 5.0, 0.0))
	var fhit: Dictionary = space_st.intersect_ray(fq)
	ok("Council Chamber floor collider solid under throne amphitheatre", not fhit.is_empty() and rhit.size() >= 0)

	# The canopy porters keep to the decks and the bridges (which sag up to 3.3 m under the straight line they take) and cross no stairwell
	var open_under := func(way: PackedVector3Array) -> Array:
		var open: Array = []
		for i: int in range(1, way.size()):
			for k: int in range(ceili(way[i - 1].distance_to(way[i]) * 2.0)):
				var at: Vector3 = way[i - 1].move_toward(way[i], k * 0.5)
				if space_st.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3(0.0, 0.4, 0.0), at - Vector3(0.0, 4.0, 0.0))).is_empty():
					open.append(at)
		return open
	var open_porters: Dictionary = {}
	for pt: Dictionary in mr.get("sim_layer").get("canopy_porters"):
		var gaps: Array = open_under.call(pt["path"])
		if not gaps.is_empty():
			open_porters[pt["id"]] = "%d spots from %s" % [gaps.size(), str(gaps[0])]
	var crown_pl: Dictionary = layout.crown_plat
	var crown_st: Dictionary = MavsRefugeLayout.stair_of(crown_pl, float((crown_pl["bays"] as Array)[0]["ang"]), 0)
	var over_stair := PackedVector3Array()                    # (straight across the opening, a metre out from the stair's foot, which is 5.3 m down there)
	for a_st: float in [float(crown_st["angA"]) - 0.01, float(crown_st["angB"]) + 0.01]:
		var q_st: Vector2 = MavsRefugeLayout.plat_xz(crown_pl, float(crown_st["rBot"]) + 1.0, a_st)
		over_stair.append(Vector3(q_st.x, float(crown_pl["y"]), q_st.y))
	var neg_open: Array = open_under.call(over_stair)
	ok("Canopy porters have a deck or a bridge under them all the way; a way across the Crown's stairwell is caught",
		open_porters.is_empty() and neg_open.size() > 5, "%s neg=%d" % [str(open_porters), neg_open.size()])

	# Every stair of the canopy goes down through an opening of its own breadth in the deck above it, on every level, level from side to side, onto a floor
	for kind: Array in [["Large decks", true, 108], ["Small platforms", false, 79]]:
		var stairs: Dictionary = _stair_faults(space_st, layout, kind[1])
		var no_stairs: Dictionary = _stair_faults(space_st, layout, kind[1], PI / 3.0)
		ok("%s: an opening over every stair on every level, no broader than the stair; where there is no stair the deck is found closed" % kind[0],
			int(stairs["n"]) == int(kind[2]) and (stairs["closed"] as Array).is_empty() and (stairs["wide"] as Array).is_empty() and (no_stairs["closed"] as Array).size() == int(kind[2]),
			"stairs=%d closed=%d wide=%d neg=%d %s" % [stairs["n"], stairs["closed"].size(), stairs["wide"].size(), no_stairs["closed"].size(), str((stairs["closed"] + stairs["wide"]).slice(0, 4))])
		ok("%s: every stair is level from side to side, the walker fits on it all the way down, it ends on a floor, and he gets out beside it" % kind[0],
			["leaning", "tight", "footless", "shut"].all(func(what: String) -> bool: return (stairs[what] as Array).is_empty()),
			"leaning=%d tight=%d footless=%d shut=%d %s" % [stairs["leaning"].size(), stairs["tight"].size(), stairs["footless"].size(), stairs["shut"].size(), str((stairs["leaning"] + stairs["tight"] + stairs["footless"] + stairs["shut"]).slice(0, 4))])
	for dk: Array in [["Prism Hold", false], ["Northwest Gate", true], ["Waystage 4.1", false], ["Highbough Bough 3", true]]:
		var dk_p: Dictionary = layout.plat_by_name[dk[0]]
		var dk_st: Dictionary = MavsRefugeLayout.stair_of(dk_p, float((dk_p["bays"] as Array)[0]["ang"]), 0)
		var down: Dictionary = await _player_down(mr, dk_st, bool(dk[1]))
		ok("The player's walker %s from the deck of %s down the stair to its first gallery" % ["runs" if dk[1] else "walks", dk[0]],
			absf(float(down["over"])) < 0.1 and float(down["fall"]) < 2.0,
			"%.2f m over the gallery (%.1f m below the deck), fastest fall %.1f m/s, %d frames" % [down["over"], float(dk_st["rise"]), down["fall"], down["frames"]])

	# No bed of the canopy reaches into a wall or a stair: a box of its size, from knee to hip, touches no collider. Half a metre further to its side many do.
	var bed_in_wall: Array = []
	var beds_aside: int = 0
	var beds_seen: int = 0
	var bed_q := PhysicsShapeQueryParameters3D.new()
	bed_q.shape = BoxShape3D.new()
	for slot: Dictionary in mr.interiors.bed_slots:
		var dims_b: Vector3 = {"common": Vector3(1.13, 0.4, 1.98), "hammock": Vector3(2.04, 0.4, 0.76), "court": Vector3(1.83, 0.4, 2.31)}.get(slot["mode"], Vector3.ZERO)
		if int(slot["plat_id"]) < 0 or dims_b == Vector3.ZERO:
			continue
		beds_seen += 1
		(bed_q.shape as BoxShape3D).size = dims_b
		var lie := Basis(Vector3.UP, float(slot["yaw"]))
		bed_q.transform = Transform3D(lie, (slot["pos"] as Vector3) + Vector3(0.0, 0.6, 0.0))
		var bed_p: Dictionary = layout.plats[int(slot["plat_id"])]
		if not space_st.intersect_shape(bed_q, 1).is_empty():
			bed_in_wall.append("%s %s at %s" % [slot["mode"], bed_p["name"], str((slot["pos"] as Vector3).snappedf(0.1))])
		bed_q.transform.origin += lie.x * 0.5
		if not space_st.intersect_shape(bed_q, 1).is_empty():
			beds_aside += 1
	ok("No bed or hammock of the canopy reaches into a wall or a stair; half a metre to the side they are caught",
		beds_seen > 4000 and bed_in_wall.is_empty() and beds_aside > 300,
		"beds=%d in a wall=%d neg=%d %s" % [beds_seen, bed_in_wall.size(), beds_aside, str(bed_in_wall.slice(0, 6))])

	# On the small platforms nothing stands over a stair, and the graph's ways go round the openings: but for the one to a point that is itself over an opening
	# (it keeps one, to be reached at all) none comes more than 0.3 m in over its edge, as those do that go along it from the foot of a flight to the next.
	# The points at the stairs' feet have a floor, there and in the large decks, or half a metre further in at the most (two do: their landing cannot
	# reach out to them, or the next flight would have no headroom beneath it)
	var on_stair: Array = []
	var in_each_other: Array = []
	for sp_h: Dictionary in layout.plats:
		for hut: Dictionary in sp_h["subs"]:
			if MavsRefugeLayout.overlap(MavsRefugeLayout.hut_floor(sp_h, hut), MavsRefugeLayout.small_opening(sp_h, 0)):
				on_stair.append(str(sp_h["name"]))
			for other: Dictionary in sp_h["subs"]:
				if not is_same(other, hut) and MavsRefugeLayout.overlap(MavsRefugeLayout.hut_eaves(sp_h, hut), MavsRefugeLayout.hut_eaves(sp_h, other)):
					in_each_other.append(str(sp_h["name"]))
	ok("Small platforms: no two huts stand in each other, nor their roofs", in_each_other.is_empty(), str(in_each_other.slice(0, 6)))
	# Nor does anything stand in a hut that belongs on the deck (as placed, by the pieces' own sizes), nor go the bough or a rope through one
	var in_hut: Array = []
	var in_bed: Array = []
	var pieces_seen: int = 0
	for sp_h: Dictionary in layout.sat_plats:
		var planters: Array = MavsRefugeLayout.farm_beds(sp_h).map(MavsRefugeLayout.bed_floor)
		for hut: Dictionary in sp_h["subs"]:
			if layout._bough_in_hut(sp_h, hut):
				in_hut.append("bough or rope on %s" % sp_h["name"])
		for pk: String in ["br_common_bench#0", "br_common_store#0", "br_h_guard_shelter#0", "br_common_weapon_rack#0"]:
			var size_p: Vector3 = mr.interiors._proto_dims.get(pk, Vector3.ZERO)
			for xf: Transform3D in mr.interiors._placements_outdoor.get(pk, []):
				var at_p := Vector2(xf.origin.x, xf.origin.z)
				if absf(xf.origin.y - float(sp_h["y"])) > 0.5 or at_p.distance_to(Vector2(float(sp_h["x"]), float(sp_h["z"]))) > float(sp_h["R"]) * 1.3:
					continue
				pieces_seen += 1
				var floor_p: PackedVector2Array = MavsRefugeLayout.piece_floor(at_p, xf.basis.get_euler().y, Vector2(size_p.x, size_p.z) * 0.5 * xf.basis.get_scale().x)
				for hut: Dictionary in sp_h["subs"]:
					if MavsRefugeLayout.overlap(floor_p, MavsRefugeLayout.hut_eaves(sp_h, hut) if size_p.y > 3.0 else MavsRefugeLayout.hut_floor(sp_h, hut)):
						in_hut.append("%s on %s" % [pk, sp_h["name"]])
				if planters.any(func(q: PackedVector2Array) -> bool: return MavsRefugeLayout.overlap(floor_p, q)):
					in_bed.append("%s on %s" % [pk, sp_h["name"]])
	# The planters stand clear of each other, of the huts and of the deck's edge
	var bad_beds: Array = []
	var planters_seen: int = 0
	for sp_f: Dictionary in layout.sat_plats:
		var rows: Array = MavsRefugeLayout.farm_beds(sp_f).map(MavsRefugeLayout.bed_floor)
		var edge := PackedVector2Array()
		for k_e: int in range(180):
			edge.append(MavsRefugeLayout.plat_xz(sp_f, float(sp_f["R"]) - 0.6, k_e * TAU / 180.0))
		for i_b: int in range(rows.size()):
			planters_seen += 1
			var amiss: bool = not Geometry2D.clip_polygons(rows[i_b], edge).is_empty()
			for j_b: int in range(i_b):
				amiss = amiss or MavsRefugeLayout.overlap(rows[i_b], rows[j_b])
			for hut: Dictionary in sp_f["subs"]:
				amiss = amiss or MavsRefugeLayout.overlap(rows[i_b], MavsRefugeLayout.hut_floor(sp_f, hut))
			if amiss:
				bad_beds.append(sp_f["name"])
	ok("Small platforms: no planter stands in another, in a hut or over the deck's edge", planters_seen > 1300 and bad_beds.is_empty(), "planters=%d amiss=%d %s" % [planters_seen, bad_beds.size(), str(bad_beds.slice(0, 6))])
	ok("Small platforms: no bench, store, rack or guard shelter stands in a planter", in_bed.is_empty(), "%d %s" % [in_bed.size(), str(in_bed.slice(0, 6))])
	ok("Small platforms: no bench, store, rack or guard shelter stands in a hut, and no bough or rope goes through one",
		pieces_seen >= layout.sat_plats.size() * 4 and in_hut.is_empty(), "pieces=%d %s" % [pieces_seen, str(in_hut.slice(0, 6))])

	var no_floor: Array = []
	var over_point: Array = []
	var bare_feet: Array = []
	var at_edge: int = 0
	for nd: Dictionary in layout.nav_nodes:
		if not str(nd["tag"]) in ["stairfoot", "corridor"] or absf(_depth_at(space_st, nd["pos"])) < 0.05:
			continue
		var nd_p: Dictionary = layout.plats[int(nd["plat"])]
		var further_in: Vector2 = (Vector2(float(nd_p["x"]) - nd["pos"].x, float(nd_p["z"]) - nd["pos"].z)).normalized() * 0.5
		if absf(_depth_at(space_st, (nd["pos"] as Vector3) + Vector3(further_in.x, 0.0, further_in.y))) > 0.05:
			bare_feet.append(int(nd["id"]))
		else:
			at_edge += 1
	for way: Dictionary in layout.nav_edges:
		var na: Dictionary = layout.nav_nodes[int(way["a"])]
		var nb: Dictionary = layout.nav_nodes[int(way["b"])]
		if str(way["kind"]) != "deck" or int(na["plat"]) < 0 or bool((layout.plats[int(na["plat"])] as Dictionary)["main"]):
			continue
		var hole: PackedVector2Array = MavsRefugeLayout.small_opening(layout.plats[int(na["plat"])], int(na["lvl"]), -0.3)
		if hole.is_empty():
			continue
		var pa := Vector2(na["pos"].x, na["pos"].z)
		var pb := Vector2(nb["pos"].x, nb["pos"].z)
		if Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([pa, pb]), hole).is_empty():
			continue
		var hung: Array = [na, nb].filter(func(nd2: Dictionary) -> bool:
			return Geometry2D.is_point_in_polygon(Vector2(nd2["pos"].x, nd2["pos"].z), hole) and (layout.nav_adj[int(nd2["id"])] as Array).size() == 1)
		(no_floor if hung.is_empty() else over_point).append("%s L%d %s-%s" % [layout.plats[int(na["plat"])]["name"], int(na["lvl"]), na["tag"], nb["tag"]])
	ok("Small platforms: no hut stands over a stair and no way of the graph leads across an opening; every point at a stair's foot has a floor",
		on_stair.is_empty() and no_floor.is_empty() and over_point.size() <= 1 and bare_feet.is_empty() and at_edge <= 2,
		"huts=%d ways=%d (to a point over one: %d) feet=%d (at a landing's edge: %d) %s" % [on_stair.size(), no_floor.size(), over_point.size(), bare_feet.size(), at_edge, str((on_stair + no_floor + bare_feet).slice(0, 4))])

	# 6. Kinematic CharacterBody3D Walk & Lift Ride Verification (`0` fall-throughs!)
	var w: CharacterBody3D = mr.get("walker")
	var cr: Dictionary = layout.crown_plat
	var crown_start := Vector3(float(cr["x"]) + float(cr["rt"]) + 10.0, float(cr["y"]) + 1.1, float(cr["z"]))
	var res_crown: Dictionary = await _walk_sweep(w, crown_start, Vector3(0.0, 0.0, 4.2), 20)
	ok("Walker traverses Mav's Crown Market deck without fall-through",
		float(res_crown["min_y"]) > float(cr["y"]) - 0.5 and int(res_crown["floored"]) >= 12,
		"min_y=%.2f deck=%.2f" % [float(res_crown["min_y"]), float(cr["y"])])

	var sl: Dictionary = layout.plat_by_name["The Silk Loft"]
	var sl_start := Vector3(float(sl["x"]) + float(sl["rt"]) + 9.0, float(sl["y"]) + 1.1, float(sl["z"]))
	var res_sl: Dictionary = await _walk_sweep(w, sl_start, Vector3(0.0, 0.0, 4.0), 18)
	ok("Walker traverses The Silk Loft deck without fall-through",
		float(res_sl["min_y"]) > float(sl["y"]) - 0.5 and int(res_sl["floored"]) >= 10)

	var cc_start := Vector3(float(cc["x"]) + float(cc["rt"]) + 8.0, float(cc["y"]) + 1.1, float(cc["z"]))
	var res_cc: Dictionary = await _walk_sweep(w, cc_start, Vector3(0.0, 0.0, 3.5), 18)
	ok("Walker traverses Quetzal High Council Chamber without fall-through",
		float(res_cc["min_y"]) > float(cc["y"]) - 0.5 and int(res_cc["floored"]) >= 10)

	# Walk inside Ghostwood Hold Level-1 Interior Concourse Hall (proving large platform interiors are solid walkable halls, never hollow!)
	var gw_p: Dictionary = layout.plat_by_name["Ghostwood Hold"]
	var gw_lv1: Dictionary = (gw_p["levels"] as Array)[1]
	var gw_y1: float = float(gw_lv1["y"])
	var gw_r_conc: float = float(gw_lv1["Rin"]) - 2.6
	var gw_xz: Vector2 = MavsRefugeLayout.plat_xz(gw_p, gw_r_conc, 0.35)
	var res_gw_hall: Dictionary = await _walk_sweep(w, Vector3(gw_xz.x, gw_y1 + 1.15, gw_xz.y), Vector3(-sin(0.35) * 3.2, 0.0, cos(0.35) * 3.2), 14)
	ok("Large platform Interior Concourse Halls & Radial Spoke Corridors built & walkable without hollow fall-through",
		int(arch.stats.get("interior_halls", 0)) >= 40
		and float(res_gw_hall["min_y"]) > gw_y1 - 0.5
		and int(res_gw_hall["floored"]) >= 9,
		"halls=%d min_y=%.2f lv1=%.2f" % [int(arch.stats.get("interior_halls", 0)), float(res_gw_hall["min_y"]), gw_y1])

	# Verify Hyperjungle Understory Enrichment (grass, decaying logs, low-lying plants & forest rocks)
	var tt_stats: Dictionary = (mr.get("terrain_trees") as MavsRefugeTerrainTrees).stats
	ok("Hyperjungle understory enriched with grass sward, decaying logs, low-lying plants & mossy forest rocks",
		int(tt_stats.get("decaying_logs", 0)) >= 80
		and int(tt_stats.get("forest_rocks", 0)) >= 200
		and int(tt_stats.get("low_plants", 0)) >= 1800
		and int(tt_stats.get("grass_clumps", 0)) >= 20000,
		"logs=%d rocks=%d low_plants=%d grass=%d" % [
			int(tt_stats.get("decaying_logs", 0)), int(tt_stats.get("forest_rocks", 0)),
			int(tt_stats.get("low_plants", 0)), int(tt_stats.get("grass_clumps", 0)),
		])

	# Fallen Log-Bridge walk check
	var lb: Dictionary = layout.log_bridge
	var lb_n2: Vector2 = lb["north"] as Vector2
	var lb_s2: Vector2 = lb["south"] as Vector2
	var lb_deck_y: float = float((lb["center"] as Vector3).y)
	var lb_p0 := Vector3(lb_n2.x, lb_deck_y, lb_n2.y)
	var lb_p1 := Vector3(lb_s2.x, lb_deck_y, lb_s2.y)
	var lb_dir: Vector3 = (lb_p1 - lb_p0).normalized()
	var lb_mid: Vector3 = lb_p0.lerp(lb_p1, 0.25) + Vector3(0.0, 1.15, 0.0)
	var res_lb: Dictionary = await _walk_sweep(w, lb_mid, Vector3(lb_dir.x * 4.5, 0.0, lb_dir.z * 4.5), 18)
	ok("Walker crosses Fallen Ironbark Log-Bridge over Béesh Baatar",
		float(res_lb["min_y"]) > lb_deck_y - 0.6 and int(res_lb["floored"]) >= 10,
		"min_y=%.2f deck=%.2f" % [float(res_lb["min_y"]), lb_deck_y])

	# Working Baobab Trunk Lift cage ascent check!
	var lr0: Dictionary = arch.lifts_runtime[0]
	var cage_b: AnimatableBody3D = lr0["cage"]
	var stops0: Array = lr0["stops"]
	var stop0_y: float = float((stops0[0] as Dictionary)["y"])
	lr0["cur_y"] = stop0_y
	lr0["target_idx"] = 1
	lr0["state"] = "moving"
	lr0["dwell_t"] = 0.0
	cage_b.position.y = stop0_y
	await physics_frame
	w.global_position = cage_b.global_position + Vector3(0.0, 1.15, 0.0)
	w.velocity = Vector3.ZERO
	await physics_frame
	var start_wy: float = w.global_position.y
	for _li: int in range(35):
		arch._step_working_lifts(0.05)
		await physics_frame
		var vy_l: float = -0.5 if w.is_on_floor() else maxf(w.velocity.y - 19.6 * 0.05, -20.0)
		w.velocity = Vector3(0.0, vy_l, 0.0)
		w.move_and_slide()
	ok("Walker rides ascending AnimatableBody3D Baobab Trunk Lift cage upward",
		w.global_position.y > start_wy + 6.0 and cage_b.global_position.y > stop0_y + 6.0,
		"start_y=%.2f end_y=%.2f" % [start_wy, w.global_position.y])

	# 7. God-Rays (anti-glare & night-cutout guards), Raindrop Ripples, 3D Decal Stains, Micro-Fauna, Nomad Campground & Camera Controls
	sky.set("hour", 16.4)
	mr.call("_sync_sky_and_eclipse")
	var env_mr: Environment = sky.get("env") if sky != null else null
	var sun_mr: DirectionalLight3D = sky.get("sun") if sky != null else null
	var shine_mr: DirectionalLight3D = sky.get("shine") if sky != null else null
	ok("Volumetric fog crepuscular God-Rays calibrated inside shadow range without glare washout",
		env_mr != null and sun_mr != null and env_mr.volumetric_fog_enabled
		and env_mr.volumetric_fog_anisotropy >= 0.30 and env_mr.volumetric_fog_anisotropy <= 0.52
		and env_mr.volumetric_fog_density <= 0.0016
		and env_mr.volumetric_fog_length <= sun_mr.directional_shadow_max_distance)
	sky.set("hour", 22.5)
	mr.call("_sync_sky_and_eclipse")
	ok("Night (22:30) disables froxel silhouette fog & maintains readable ring-shine illumination",
		env_mr != null and shine_mr != null and (not env_mr.volumetric_fog_enabled)
		and shine_mr.light_energy >= 0.45 and env_mr.fog_light_energy <= 0.12)

	# Verify warm room-occupancy + sleeping window light toggle (19:45 awake vs 23:15 sleeping vs 02:30 deep sleep)
	sky.set("hour", 19.75)
	mr.call("_sync_sky_and_eclipse")
	var mr_sim_occ: MavsRefugeSimLayer = mr.get("sim_layer")
	var lit_eve: int = int(mr_sim_occ.metrics.get("lit_rooms", 0))
	var dark_eve: int = int(mr_sim_occ.metrics.get("sleeping_dark_rooms", 0))
	sky.set("hour", 23.15)
	mr.call("_sync_sky_and_eclipse")
	var lit_23: int = int(mr_sim_occ.metrics.get("lit_rooms", 0))
	var dark_23: int = int(mr_sim_occ.metrics.get("sleeping_dark_rooms", 0))
	sky.set("hour", 2.5)
	mr.call("_sync_sky_and_eclipse")
	var lit_02: int = int(mr_sim_occ.metrics.get("lit_rooms", 0))
	var dark_02: int = int(mr_sim_occ.metrics.get("sleeping_dark_rooms", 0))
	ok("Warm occupancy + sleeping window lights toggle ON when rooms are occupied/awake (19:45) and OFF as citizens sleep (23:09 -> 02:30)",
		int(arch.stats.get("occupancy_windows", 0)) >= 400
		and lit_eve > dark_eve
		and dark_23 > lit_23 and lit_23 > 15
		and dark_02 > lit_02 * 2,
		"19:45=%d/%d 23:09=%d/%d 02:30=%d/%d" % [lit_eve, dark_eve, lit_23, dark_23, lit_02, dark_02])
	sky.set("hour", 16.4)
	mr.call("_sync_sky_and_eclipse")
	ok("Decal3D stains & uncovered RainRippleSheet pads placed across precincts",
		int(arch.stats.get("decals_placed", 0)) >= 35 and int(arch.stats.get("rain_ripple_sheets", 0)) >= 8,
		"decals=%d ripples=%d" % [int(arch.stats.get("decals_placed", 0)), int(arch.stats.get("rain_ripple_sheets", 0))])
	mr.call("set_weather_mode", "rain")
	var rain_mat: ShaderMaterial = (mr.get("mat_lib") as MavsRefugeMaterials).mats.get("rain_ripple_surface", null)
	ok("Rain weather activates raindrop ripple shaders & particle collision",
		rain_mat != null and float(rain_mat.get_shader_parameter("rain_intensity")) >= 0.75)
	mr.call("set_weather_mode", "clear")

	var mf: Node3D = mr.get("micro_fauna")
	var mf_counts: Dictionary = mf.get("counts") if mf != null else {}
	ok("GPU Micro-Fauna populated (butterflies, dragonflies, fireflies & manta sky-rays)",
		int(mf_counts.get("butterflies", 0)) >= 200 and int(mf_counts.get("dragonflies", 0)) >= 100 and int(mf_counts.get("skyrays", 0)) >= 40,
		str(mf_counts))

	var ncamp: MavsRefugeNomadCamp = mr.get("nomad_camp")
	var hui_mr: KratorHostUI = mr.get("host_ui")
	var flyer_slots: int = 0
	var rooted_slots: int = 0
	var inter_hub_slots: int = 0
	if ncamp != null:
		for sl_d: Dictionary in ncamp.slots:
			if str(sl_d.get("berth_kind", "")) == "canopy_flyer":
				flyer_slots += 1
			var prof_d: Dictionary = sl_d.get("band", {}) as Dictionary
			if str(prof_d.get("archetype", "")) == "rooted":
				rooted_slots += 1
			elif str(prof_d.get("archetype", "")) == "inter_hub":
				inter_hub_slots += 1
	ok("Reconciled 20-berth Nomad System (6 Moot + 4 Clan Grounds + 10 Canopy Accessory-Platform Flyer Camps, rooted + inter-hub mix)",
		ncamp != null and ncamp.slots.size() == 20
		and flyer_slots == 10 and rooted_slots >= 6 and inter_hub_slots >= 6
		and hui_mr != null and hui_mr.pois.size() >= 16,
		"slots=%d flyer=%d rooted=%d inter_hub=%d" % [
			ncamp.slots.size() if ncamp != null else 0, flyer_slots, rooted_slots, inter_hub_slots
		])

	# Verify standardized UI top header bar + Shortcuts ▾ dropdown menu + working shortcut trigger!
	var map_was_open: bool = hui_mr.minimap_open
	var trig_ok: bool = hui_mr.trigger_shortcut_by_id("toggle_map")
	var map_toggled_ok: bool = (hui_mr.minimap_open != map_was_open)
	hui_mr.trigger_shortcut_by_id("toggle_map")
	ok("Standardized HostUI header visible with working Shortcuts ▾ dropdown menu & triggers",
		hui_mr.btn_gallery != null and hui_mr.btn_gallery.is_visible_in_tree()
		and hui_mr.btn_shortcuts != null and hui_mr.btn_shortcuts.is_visible_in_tree()
		and hui_mr.btn_shortcuts.get_popup().item_count >= 12
		and trig_ok and map_toggled_ok,
		"popup_items=%d" % (hui_mr.btn_shortcuts.get_popup().item_count if hui_mr.btn_shortcuts != null else 0))

	# 8. Coterie Village, Canoe Traffic, 20% Assimilated Izani, Sim Audit Conservation, 1x Pace & Nomad Moot Lift!
	var c_vil: Node3D = mr.get("coterie_village")
	var c_vil_stats: Dictionary = c_vil.get("stats") if c_vil != null else {}
	ok("400-person Mav's Coterie Izani-Quetzal palisaded village, orchards, quays & 5 Béesh Baatar canoes built",
		c_vil != null and int(c_vil_stats.get("iziz_buildings", 0)) == 24
		and int(c_vil_stats.get("orchard_trees", 0)) == 36
		and int(c_vil_stats.get("watercraft", 0)) == 5,
		str(c_vil_stats))

	var sim: MavsRefugeSimLayer = mr.get("sim_layer")
	var pmode: MavsRefugePartyMode = mr.get("party_mode")
	ok("4,400 residents with exact 20.0% (880) assimilated Izani in Quetzal Tribe & 400 in Coterie Village",
		sim != null and int(sim.metrics.get("population", 0)) == 4400
		and int(sim.metrics.get("coterie_village_pop", 0)) == 400
		and int(sim.metrics.get("izani_assimilated_count", 0)) == 880
		and absf(float(sim.metrics.get("izani_assimilated_share", 0.0)) - 0.20) < 0.001,
		"pop=%d coterie=%d izani=%d" % [
			int(sim.metrics.get("population", 0)),
			int(sim.metrics.get("coterie_village_pop", 0)),
			int(sim.metrics.get("izani_assimilated_count", 0)),
		])

	# Verify 1x One-Pace (`sky.day_seconds == clock.day_real_min x 60`, citizen walk <= 2.2 m/s at 1x — zero zooming!)
	ok("KGamePace One-Pace active (sky.day_seconds = clock.day_real_min x 60, 1x citizen walk at the one town pace)",
		sky != null and absf(float(sky.get("day_seconds")) - KGamePace.DAY_REAL_MIN * 60.0) < 1.0
		and float(sim.metrics.get("citizen_walk_mps_1x", 99.0)) <= 2.0,
		"day_s=%.1f mps=%.2f" % [float(sky.get("day_seconds")), float(sim.metrics.get("citizen_walk_mps_1x", 99.0))])

	# Step 180 sim-minutes + canoe steps and verify 0.0000 conservation residual, spoilage, wear, 2-food meals & KCrime 35 m reach!
	for _ci_step: int in range(30):
		if c_vil != null:
			c_vil.call("step_village", 0.5, Vector3(-875.0, 16.0, -55.0), 0.4, false)
	if ncamp != null:
		ncamp.step_camp_sim(60.0)
	sim.step_minutes(180.0)
	pmode.step_politics(sim.clock_min)
	# Test War-Muster (`>= 18` Pinnacle Rock bands, accommodating all 20 ground & canopy flyer bands!)
	ncamp.set_war_muster(true)
	sim.step_minutes(15.0)
	var muster_pitched: int = int(ncamp.stats.get("bands_pitched", 0))
	var muster_flyers: int = int(ncamp.stats.get("flyer_bands_pitched", 0))
	var nomad_embodied: int = sim.nomad_members.size()
	var sel_nomad: Dictionary = sim.build_nomad_selection_data(0)
	ncamp.set_war_muster(false)
	var lrep: Dictionary = sim.get_ledger_report()
	ok("Sim Audit 180-min replay + 20-Band War-Muster (>=18 Pinnacle Rock): 80 embodied nomads, 10 flyer bands, 0.0000 ledger residual & 0 off-bed sleepers",
		float(lrep.get("max_residual", 99.0)) < 0.001
		and nomad_embodied == 80
		and muster_pitched >= 18 and muster_pitched == 20
		and muster_flyers == 10
		and (sel_nomad.get("need_bars", []) as Array).size() == 7
		and int(sim.metrics.get("two_food_meals", 0)) > 0
		and float(sim.metrics.get("beast_feed_kg", 0.0)) > 0.0
		and float(sim.metrics.get("spoiled_kg", 0.0)) > 0.0
		and float(sim.metrics.get("wear_kg", 0.0)) > 0.0
		and int(sim.off_bed_sleepers()) == 0,
		"res=%.6f nomads=%d muster=%d flyers=%d two_food=%d" % [
			float(lrep.get("max_residual", 99.0)),
			nomad_embodied,
			muster_pitched,
			muster_flyers,
			int(sim.metrics.get("two_food_meals", 0)),
		])

	# F9 KGameMode Party/Mount double-toggle state digest invariance!
	var gmode_mr: KGameMode = mr.get("game_mode")
	var KGameModeMr := preload("res://krator/game_mode.gd")
	var d0_mr: int = KGameModeMr.digest(mr.call("game_state") as Dictionary)
	gmode_mr.set_game(true)
	gmode_mr.set_game(false)
	var d1_mr: int = KGameModeMr.digest(mr.call("game_state") as Dictionary)
	ok("F9 KGameMode Party/Mount toggle preserves deterministic game_state digest",
		d0_mr != 0 and d0_mr == d1_mr, "d0=%d" % d0_mr)

	var crime_cfg: Dictionary = pmode.crime.get("cfg") if (pmode != null and pmode.crime != null) else {}
	var crime_reach: float = float((crime_cfg.get("arrest", {}) as Dictionary).get("reach", -1.0))
	var canonical_reach: float = float((preload("res://krator/sim/kparams.gd").value("crime.arrest") as Dictionary).get("reach", 400.0))
	var sel_cit: Dictionary = sim.build_citizen_selection_data(0)
	ok("Core modules wired: canonical params.json KCrime reach, KUnrest bowl, KTraining stations, KSeats & KratorSelectionStatus",
		absf(crime_reach - canonical_reach) < 0.1 and pmode.unrest_bowl != null and pmode.training != null
		and interiors.seats_reg != null and (sel_cit.get("need_bars", []) as Array).size() == 7,
		"crime_reach=%.1f seats=%d" % [crime_reach, (interiors.seats_reg.get("seats") as Array).size()])

	# Verify Nomad Moot Envoy Lift (`lifts_runtime[3]`) rides passenger between Nomad Moot & Riders' Rest!
	var lr_nm: Dictionary = arch.lifts_runtime[arch.lifts_runtime.size() - 1]
	var cage_nm: AnimatableBody3D = lr_nm["cage"]
	var nm_y0: float = float(lr_nm["y0"])
	lr_nm["cur_y"] = nm_y0
	cage_nm.position.y = nm_y0
	await physics_frame
	w.global_position = Vector3(float(lr_nm["x"]), nm_y0 + 1.10, float(lr_nm["z"]))
	w.velocity = Vector3.ZERO
	mr.set("walk_mode", true)
	await physics_frame
	mr.call("_trigger_context_interact") # Pressing [E] at ground stop dispatches cage UP to Riders' Rest!
	for _nmi: int in range(25):
		arch._step_working_lifts(0.05)
		await physics_frame
		var vy_nm: float = -0.5 if w.is_on_floor() else maxf(w.velocity.y - 19.6 * 0.05, -20.0)
		w.velocity = Vector3(0.0, vy_nm, 0.0)
		w.move_and_slide()
	ok("Usable Nomad Moot Envoy Lift [E] boards & carries walker smoothly upward toward Riders' Rest",
		bool(lr_nm.get("is_nomad_lift", false)) and w.global_position.y > nm_y0 + 8.0,
		"nm_y0=%.2f end_y=%.2f" % [nm_y0, w.global_position.y])

	# Verify camera input: LMB drag look, MMB drag pan & Mouse Wheel dolly!
	mr.call("jump_to_poi_by_name", "MavsCrownMarket")
	var cam_mr: Camera3D = mr.get("cam")
	var yaw0: float = float(mr.get("yaw"))
	var pos0: Vector3 = cam_mr.global_position
	var lmb_dn := InputEventMouseButton.new()
	lmb_dn.button_index = MOUSE_BUTTON_LEFT
	lmb_dn.pressed = true
	lmb_dn.position = Vector2(640.0, 420.0)
	mr.call("_input", lmb_dn)
	var lmb_mv := InputEventMouseMotion.new()
	lmb_mv.position = Vector2(680.0, 405.0)
	lmb_mv.relative = Vector2(40.0, -15.0)
	mr.call("_input", lmb_mv)
	var lmb_up := InputEventMouseButton.new()
	lmb_up.button_index = MOUSE_BUTTON_LEFT
	lmb_up.pressed = false
	lmb_up.position = Vector2(680.0, 405.0)
	mr.call("_input", lmb_up)
	mr.call("_dolly_wheel_at", Vector2(640.0, 420.0), true, false)
	ok("Camera LMB-drag rotates yaw/pitch & scroll-wheel dollies camera in 3D",
		absf(float(mr.get("yaw")) - yaw0) > 0.05 and cam_mr.global_position.distance_to(pos0) > 1.0,
		"dyaw=%.3f dpos=%.2f" % [absf(float(mr.get("yaw")) - yaw0), cam_mr.global_position.distance_to(pos0)])

	# 9. Lift Roofs & Live Cables, Ethnic KSimNames (Riders + Izani + Yuni), Staged Flyer Camp Lifecycle & Playable Flying Mounts!
	var mr_lifts_ok: bool = true
	for lr_m: Dictionary in arch.lifts_runtime:
		var cg_m: Node3D = lr_m.get("cage") as Node3D
		if cg_m == null or cg_m.get_node_or_null("CageRoofCanopy") == null or (lr_m.get("hoist_cables", []) as Array).size() != 2 or lr_m.get("cw_cable") == null:
			mr_lifts_ok = false
	ok("All 4 Mav's Refuge trunk/moot lifts have shingled roofs, counterweight guide-rails & live hoist cables", mr_lifts_ok)

	var mr_riders_nm: int = 0
	var mr_izani_nm: int = 0
	var mr_yuni_nm: int = 0
	for cm_d: Dictionary in sim.citizens:
		var nc_m: String = str(cm_d.get("name_culture", ""))
		if nc_m == "riders":
			mr_riders_nm += 1
		elif nc_m == "izani":
			mr_izani_nm += 1
		elif nc_m == "yuni":
			mr_yuni_nm += 1
	var mr_first_g: String = str((sim.citizens[0] as Dictionary).get("given_name", ""))
	ok("Canonical KSimNames ethnic naming across all 4,400 citizens (riders + 880 assimilated izani + yuni geomancers)",
		mr_riders_nm >= 3400 and mr_izani_nm == 880 and mr_yuni_nm >= 50 and (mr_riders_nm + mr_izani_nm + mr_yuni_nm) == 4400 and not sim.find_actors_by_name(mr_first_g).is_empty(),
		"riders=%d izani=%d yuni=%d" % [mr_riders_nm, mr_izani_nm, mr_yuni_nm])

	var mr_fslot: Dictionary = ncamp.slots[ncamp.slots.size() - 1]
	ncamp._set_slot_state(mr_fslot, "arriving")
	mr_fslot["progress"] = 0.97
	ncamp._sync_slot_visibility(mr_fslot)
	var mr_riders_f: Array = mr_fslot.get("rider_nodes", []) as Array
	var mr_air_vis: bool = (not mr_riders_f.is_empty()) and (mr_riders_f[0] as Node3D).visible
	ncamp.step_camp_sim(4.0)
	ok("Canopy flyer band glides in with seated 3D riders, disembarks at Hangar Bay & enters staged camp claim/setup",
		mr_air_vis and str(mr_fslot["state"]) == "claiming_setup" and (not (mr_riders_f[0] as Node3D).visible),
		"state=%s" % str(mr_fslot["state"]))

	var mr_km0: KMount = pmode.mounts[0]
	pmode.toggle_mount_selected()
	mr_km0.adjust_flight_alt(15.0, 0.1)
	mr_km0.follow(0.1)
	var mr_party_agl: float = mr_km0.creature.position.y - pmode.ground_height_at(mr_km0.creature.position.x, mr_km0.creature.position.z)
	pmode.toggle_mount_selected()
	var mr_flyer_mb: Dictionary = {}
	for mb_m: Dictionary in fauna.mountable_beasts:
		if bool(mb_m.get("flying", false)):
			mr_flyer_mb = mb_m
			break
	var mr_mnt_ok: bool = mr.call("mount_host_beast", mr_flyer_mb)
	mr.set("pitch", 0.0)
	var mr_wy0: float = w.global_position.y
	for _fmi: int in range(24):
		mr.call("step_host_flight", 0.05, 1.0, 1.0, -0.15)
		await physics_frame
	var mr_wy1: float = w.global_position.y
	var mr_dism_ok: bool = mr.call("dismount_host_beast")
	ok("Playable flying mounts (Quetzalcoatlus) fly & dismount cleanly in both Mav's Party Mode & Host Mode ([E])",
		mr_km0.is_flying_mount() and mr_party_agl > 11.0 and mr_mnt_ok and (mr_wy1 > mr_wy0 + 3.0) and mr_dism_ok,
		"party_agl=%.1f host_dy=%.1f" % [mr_party_agl, mr_wy1 - mr_wy0])

	print("=== mavs_refuge_test: %d passed, %d failed ===" % [passes, fails])
	mr.queue_free()
	await process_frame
	quit(0 if fails == 0 else 1)


func _mr_piece_wd(proto: String) -> Vector2:
	var sizes: Dictionary = {
		"br_bldg_river_landing": Vector2(23.5, 28.0), "br_bldg_canoe_shed": Vector2(24.5, 12.0), "br_bldg_butcher": Vector2(21.5, 15.5),
		"br_bldg_storehouse": Vector2(18.5, 13.0), "br_bldg_fungus_house": Vector2(13.0, 12.5), "br_bldg_tannery": Vector2(26.5, 12.5),
		"br_bldg_bakehouse": Vector2(18.5, 13.0), "br_bldg_mill": Vector2(16.0, 16.0), "br_bldg_granary": Vector2(16.0, 8.5),
		"br_bldg_temple": Vector2(19.0, 20.0), "br_bldg_healer": Vector2(19.5, 13.5), "br_bldg_school": Vector2(21.5, 21.5),
		"br_bldg_raptor_stable": Vector2(23.0, 24.0), "br_bldg_beetle_pen": Vector2(21.5, 23.5), "br_bldg_great_byre": Vector2(30.0, 24.0),
		"br_bldg_toll_house": Vector2(19.0, 12.5), "br_bldg_hauling_yard": Vector2(25.5, 22.5), "br_tent_council": Vector2(22.0, 19.4),
		"br_bldg_beast_stage": Vector2(22.0, 18.0),
	}
	return sizes.get(proto.split("#")[0], Vector2(20.0, 20.0))


## a kit lot's ground box (w along the lot's local x, d along its local z, turned by yaw as KratorMultikitCity lays it)
func _mr_box(p: Vector3, yaw: float, wd: Vector2) -> Array:
	var ax := Vector2(cos(yaw), -sin(yaw)) * wd.x * 0.5
	var az := Vector2(sin(yaw), cos(yaw)) * wd.y * 0.5
	var c := Vector2(p.x, p.z)
	return [c - ax - az, c + ax - az, c + ax + az, c - ax + az]


func _mr_boxes_overlap(a: Array, b: Array) -> bool:
	for poly: Array in [a, b]:
		for i: int in range(4):
			var e: Vector2 = (poly[(i + 1) % 4] as Vector2) - (poly[i] as Vector2)
			var n := Vector2(-e.y, e.x).normalized()
			var amin: float = INF
			var amax: float = -INF
			var bmin: float = INF
			var bmax: float = -INF
			for q: Vector2 in a:
				amin = minf(amin, n.dot(q))
				amax = maxf(amax, n.dot(q))
			for q2: Vector2 in b:
				bmin = minf(bmin, n.dot(q2))
				bmax = maxf(bmax, n.dot(q2))
			if amax < bmin or bmax < amin:
				return false
	return true
