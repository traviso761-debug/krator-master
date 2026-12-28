extends "res://esper.gd"
## Native Godot Erehwon (`res://erewhon.tscn`, R1): South-shore caldera capital on Lake Erehwon (-520 m)
## at reconciled Edit-7 pin px 841.0, 1507.9 (legacy 841, 1517). Citadel plateau, Pleasure Dome & Bay Islet,
## Caves of Ice, Great Caravan pack-glyptodont trains, Lake Erehwon watercraft, and embodied Xanadu sim.

const ErewhonWorks := preload("res://erewhon/er_works.gd")
const ErewhonInteriors := preload("res://erewhon/er_interiors.gd")
const ErewhonSim := preload("res://erewhon/er_sim_layer.gd")
const ErewhonHost := preload("res://erewhon/er_host.gd")
const ErewhonTown := preload("res://erewhon/er_town.gd")
const KKitSolids := preload("res://krator/kit_solids.gd")
const XaFurnishS := preload("res://xanadu/xa_furnish.gd")

var works: RefCounted = null
var works_root: Node3D = null


func _site_px() -> Vector2:
	return Vector2(841.0, 1507.9)


func _site_pressure() -> float:
	return 1.48


func _site_data_dir() -> String:
	return "res://data/erewhon/"


func _site_laid_file() -> String:
	return "erewhon-laid.json"


## the floor at a point: the town's own where it stands over the ground (the golden way and its terrace, the rill's bridges
## and walks: er_town.gd deck_at), the ground elsewhere
func height_at(x: float, z: float) -> float:
	if town != null and town.has_method("deck_at"):
		var y: float = town.call("deck_at", x, z)
		if not is_nan(y):
			return y
	return super.height_at(x, z)


## under those floors there are others (the golden way's court under its balcony), so what lifts a walker or a camera out of
## the ground goes by the ground alone
func _min_walker_y(x: float, z: float) -> float:
	return super.height_at(x, z) - 2.0


func _min_fly_y(x: float, z: float) -> float:
	return super.height_at(x, z) + 0.8


func site_title() -> String:
	return "Erehwon — the Jewel of Lake Erehwon"


func site_subtitle() -> String:
	return "South-shore caldera capital (-518 m) · Citadel, Pleasure Dome of the Bay & Caves of Ice"


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	return [
		{"label": "Waterfront Quays & Market (walk)", "walk": true, "walk_pos": Vector3(0.0, 0.0, -48.0), "yaw_deg": 0.0},
		{"label": "Citadel Peacock Throne Hall (walk)", "walk": true, "walk_pos": Vector3(-14.0, 0.0, 316.0), "yaw_deg": 0.0},
		{"label": "Pleasure Dome Court (walk)", "walk": true, "walk_pos": Vector3(14.0, 0.0, 316.0), "yaw_deg": 0.0},
		{"label": "Pleasure Dome of the Bay Islet (walk)", "walk": true, "walk_pos": Vector3(32.0, 0.0, -604.0), "yaw_deg": 0.0},
		{"label": "Great Caravan Halt (walk)", "walk": true, "walk_pos": Vector3(-308.0, 0.0, 145.0), "yaw_deg": 240.0},
		{"label": "Caves of Ice Sanctuary (walk)", "walk": true, "walk_pos": Vector3(252.0, 0.0, 290.0), "yaw_deg": -35.0},
		{"label": "Erehwon Bay & City Overview", "eye": Vector3(240.0, -410.0, -320.0), "target": Vector3(-10.0, y.call(-10.0, 80.0), 80.0)},
		{"label": "Citadel & Great Isle Horizon", "eye": Vector3(-260.0, -395.0, 480.0), "target": Vector3(10.0, -505.0, -180.0)},
	]


func _make_town() -> RefCounted:
	var t := ErewhonTown.new()
	t.default_kit = "xanadu"
	t.preload_camel_protos = false
	t.kit_order = ["xanadu", "xanadu-citadel"]
	t.laid_down = []                    # (the sim stands its people on the streets as they are drawn)
	return t


func _make_ground() -> RefCounted:
	var g := super._make_ground()
	g.set("laid_down", [])              # (and out of the rill)
	return g


## the open-sided kit pieces whose ground is levelled under them (EsperGround.level_pads): a pavilion on columns shows
## the uphill half of its floor buried where the town digs it into a slope (the teahouses, 2026-12-17), and so does a walled
## forecourt (the governor's house, 2026-12-26: its paving lay up to 2.5 m under the hill)
const OPEN_LOT_KEYS := ["xa_teahouse", "xa_governor"]


## the lots seated as the town will seat them (its own _plan_lots on the ground as loaded), a pad under each open one at
## its seat plus the 5 cm the town sinks it by, so the town's lowest-ground seat finds the same level after the cut
func _ground_pads() -> Array:
	var t: RefCounted = _make_town()
	t.set("repo_root", repo_root)
	t.set("data_dir", _site_data_dir())
	t.set("laid_file", _site_laid_file())
	t.set("ground", ground)
	if not bool(t.call("load_data")):
		return []
	var pads: Array = []
	for L_v: Variant in (t.call("_plan_lots") as Array):
		var L: Dictionary = L_v
		if str(L.get("key", "")) in OPEN_LOT_KEYS:
			pads.append({"x": float(L["x"]), "z": float(L["z"]), "ry": float(L.get("ry", 0.0)),
				"w": float(L["w"]), "d": float(L["d"]), "y": float(L["y"]) + 0.05})
	pads.append_array(t.call("shore_cuts"))
	return pads


func _setup_sky() -> void:
	super._setup_sky()
	sky.cover = 0.22
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000028
	sky._constants()
	sky._update()


func _setup_sim() -> void:
	if not metrics.get("town_loaded", false):
		return
	# Configure lush Xanadu caldera ground material & deep Lake Erehwon turquoise tint
	if ground != null:
		ground.set("lake_colour", Vector3(0.022, 0.072, 0.115))
		var gm: ShaderMaterial = ground.get("mat_ground")
		if gm != null:
			gm.set_shader_parameter("verdure", 0.72)
			gm.set_shader_parameter("desert_variety", 0.12)
			gm.set_shader_parameter("wet_color", Vector3(0.08, 0.22, 0.06))
			gm.set_shader_parameter("wet_mix", 0.65)
	works_root = Node3D.new()
	works_root.name = "WorksRoot"
	world_root.add_child(works_root)
	works = ErewhonWorks.new()
	works.build(town, ground, works_root, flora_root)
	stats["works_trees"] = works.get("stats")["trees"]
	stats["works_hero_props"] = works.get("stats")["hero_props"]

	var t2 := Time.get_ticks_msec()
	if enable_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
		crowd.name = "ErewhonSimCrowd"
		crowd.mode = "erewhon"
		crowd.ground_fn = Callable(self, "height_at")
		crowd.set("cloth_hero_dist", 0.0)
	sim = ErewhonSim.new()
	sim.name = "ErewhonSim"
	people_root.add_child(sim)
	var d0: float = _cli_day if _cli_day >= 0.0 else float(sky.day)
	var h0: float = _cli_hour if _cli_hour >= 0.0 else 10.5
	if _cli_hour < 0.0:
		sky.hour = h0
		sky._update()
	sim.setup_simulation(town, ground, d0, h0, crowd, water_root)
	if crowd != null:
		people_root.add_child(crowd)
	metrics["sim_ms"] = Time.get_ticks_msec() - t2

	var t3 := Time.get_ticks_msec()
	interiors = ErewhonInteriors.new()
	# the dressed street: the laid ways it runs on, and the sim whose shops' hours and stock it shows (Job C)
	var laid_v: Variant = town.get("laid")
	interiors.set("ways", (laid_v as Dictionary).get("ways", []) if laid_v is Dictionary else [])
	interiors.set("sim", sim)
	# the town's drawn lots (their heights the footings the kit pieces stand on); the sim took its beds from the same
	# furnishing plan (XaFurnish.plan_lot, cached by lot id)
	interiors.build(town_root, ground, town.call("_plan_lots"))
	metrics["interiors_ms"] = Time.get_ticks_msec() - t3
	_make_seats()


## the furnished rooms' seats (krator/kseats.gd), as Esper's: every bench, chair, stool and divan the Xanadu furnishing
## laid in a lot (its records' room the lot's id, the sim's place id), each seat's height read off its mesh, linked to the
## room's tables and hearths; the sim sits its eaters, drinkers, talkers and loungers on them (RECONCILE step 7b, C10)
func _make_seats() -> void:
	if interiors == null or sim == null or not interiors.stats.has("records"):
		return
	var ld: KratorVehiclesLoader = XaFurnishS._shared_loader
	if ld == null:
		return
	var S: RefCounted = KSeats.new()
	var heights := {}
	var places: Dictionary = sim.get("places")
	var room_place := {}
	for r_v: Variant in (interiors.stats["records"] as Array):
		var r: Dictionary = r_v
		var key := str(r["key"])
		if KSeats.kind_of(key) == "" or not r.has("room"):
			continue
		# a walkable house's rooms are "<lot id>.<kit key>.<room>": the seat goes to its lot, the sim's place (the place
		# is where a citizen eats or rests; KSeats keeps one room a place)
		var room := str(r["room"])
		if not room_place.has(room):
			var pl := room
			while pl != "" and not places.has(pl) and pl.contains("."):
				pl = pl.substr(0, pl.rfind("."))
			room_place[room] = pl if places.has(pl) else room
		r = r.duplicate()
		r["room"] = room_place[room]
		var P: Dictionary = ld.get_proto(XaFurnishS.COL, key, 0)
		if P.is_empty():
			continue
		var m: Dictionary = P["meta"]
		if not heights.has(key):
			var arrs: Array = []
			for s_v: Variant in (P["surfaces"] as Array):
				arrs.append((s_v as Dictionary)["arrays"])
			heights[key] = KSeats.seat_height(arrs) if KSeats.kind_of(key) == "seat" else NAN
		S.call("add_piece", key, Vector3(float(r["x"]), float(r["y"]), float(r["z"])), float(r["ry"]),
			Vector3(float(m.get("w", 1.0)), float(m.get("h", 1.0)), float(m.get("d", 1.0))), str(r["room"]), float(heights[key]))
	S.call("link")
	sim.set("seats", S)
	metrics["seated_at_start"] = sim.call("seat_present")
	metrics["seats"] = S.call("report")


## Lush caldera site: do not spawn Basin desert scrub/cacti
func _setup_desert() -> void:
	metrics["desert_ms"] = 0


## the talk window over the crowd. Esper's heroes and their raid are not Erehwon's
func _setup_talk() -> void:
	if crowd == null or sim == null:
		return
	talk = KratorNpcTalk.new()
	talk.name = "Talk"
	add_child(talk)
	talk.call("setup", crowd, cam, null)
	talk.set("sim_layer", sim)


func _setup_hud() -> void:
	host = ErewhonHost.new()
	host.name = "ErewhonHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


func _place_walker(x: float, z: float) -> void:
	super._place_walker(x, z)
	if town != null and is_inside_tree():
		KKitSolids.set_down(walker, town.call("_plan_lots"), town.get("LANDINGS"), x, z)


func _apply_initial_view() -> void:
	if _cli_walk.x == INF:
		_cli_walk = Vector2(0.0, -48.0)
	super._apply_initial_view()
