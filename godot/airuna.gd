extends "res://guari.gd"
## Airuna ("the iron") & the Hill Talei upland (kits/hill-talei/PLAN.md; biomes/ehighlands/PLAN-PLATEAU.md section 4;
## settlements/airuna/PLAN.md). Scale model 5.1 px 1032,1050 (~2,660 m, Dsb, ~500 mm, mean +12 C) in the warm SW
## valley below the iron crest Furtxa and the painted sandstone cliffs Tumak.
## Stage A1: wrapped Guari ground bake (sedimentary sandstone, iron ore, granite), mountain-valley atmosphere,
## HtTown / HtMaterials / HtArch integration, and zero Guari llamas (ponies/sheep/goats follow in A4).

const HtMaterials := preload("res://hill_talei/ht_materials.gd")
const HtTown := preload("res://hill_talei/ht_town.gd")
const HtFauna := preload("res://hill_talei/ht_fauna.gd")
const HtHost := preload("res://hill_talei/ht_host.gd")
const KMegalith := preload("res://krator/kmegalith.gd")

const AIRUNA_DECK_M := 2150.0
const AIRUNA_AXES := {"warmth": 0.42, "aridity": 0.52, "pressure": 0.76}

var _want_ht_town := false


func _init() -> void:
	cloud_deck_m = AIRUNA_DECK_M
	wx_axes = AIRUNA_AXES
	wx_cold = false


func _parse_cli_args() -> void:
	super._parse_cli_args()
	_want_ht_town = build_town and FileAccess.file_exists(_site_data_dir() + _site_laid_file())
	build_town = false   # prevent GuariTown from loading in super._setup_world()


func _settlement_polity_id() -> String:
	return "airuna"


func _site_px() -> Vector2:
	return Vector2(1032.0, 1050.0)


func _site_pressure() -> float:
	return 1.15


func _site_data_dir() -> String:
	return "res://data/airuna/"


func _site_laid_file() -> String:
	return "airuna-laid.json"


func site_title() -> String:
	return "Airuna — the Ausari iron valley & Hill Talei upland"


func site_subtitle() -> String:
	return "Airuna, below Furtxa & Tumak · Dsb warm mountain valley, sedimentary sandstone & iron ore"


func _setup_world() -> void:
	super._setup_world()
	if not metrics.get("ground_loaded", false):
		return
	var mat: ShaderMaterial = ground.get("mat_ground")
	mat.set_shader_parameter("ground_tint", Vector3(0.92, 0.88, 0.78))
	mat.set_shader_parameter("desert_variety", 0.25)
	mat.set_shader_parameter("wet_tint", Vector3(0.42, 0.56, 0.26))
	mat.set_shader_parameter("wet_mix", 0.65)
	mat.set_shader_parameter("slope_soft", 2.6)
	mat.set_shader_parameter("strata_k", 1.0)
	mat.set_shader_parameter("rock_triplanar", 1.0)

	town = HtTown.new()
	metrics["town_loaded"] = false
	if _want_ht_town and town.call("load_data", _site_data_dir() + _site_laid_file()):
		var t1 := Time.get_ticks_msec()
		var mats: Dictionary = HtMaterials.new().build(repo_root)
		set_meta("town_mats", mats)
		metrics["town_mats_ms"] = Time.get_ticks_msec() - t1
		town.call("build", town_root, mats, func(x: float, z: float) -> float: return height_at(x, z))
		town.call("build_streets", town_root, repo_root, ground)
		_mount_ht_hero_stations()
		metrics["hero_stations"] = hero_stations.size()
		metrics["town_loaded"] = true
		var ts: Dictionary = town.get("stats") as Dictionary
		for k3: String in ts.keys():
			stats["town_" + k3] = ts[k3]


func _mount_ht_hero_stations() -> void:
	hero_stations = KratorHeroStationRig.place_world_stations(town_root, "hill-talei", Callable(self, "height_at"))
	# a station with a building drawn for it (the Burdinola forge in the smithy on the square's south side) sits on that
	# building's floor at its seat, not on the bare ground: HtTown.station_seats, from the laid record's "station"
	var seats: Dictionary = town.get("station_seats") if town != null else {}
	for r_v: Variant in hero_stations:
		var rig := r_v as Node3D
		if rig == null:
			continue
		var sid := str(rig.get("station_id"))
		if not seats.has(sid):
			continue
		var seat: Dictionary = seats[sid]
		var sp: Vector3 = seat["pos"]
		rig.position = sp
		rig.rotation = Vector3(0.0, float(seat["yaw"]), 0.0)
		rig.set_meta("region_pos", sp)
		rig.set_meta("use_terrain_y", false)
		rig.set_meta("housed_in", str(seat.get("building", "")))
		# lit indoors as well as by the sun (pitfalls 21: an open shed's back bay is in shadow)
		_set_layers_recursive(rig, 3)


func _set_layers_recursive(n: Node, layers: int) -> void:
	if n is VisualInstance3D:
		(n as VisualInstance3D).layers = layers
	for c in n.get_children():
		_set_layers_recursive(c, layers)


func _setup_hud() -> void:
	host = HtHost.new()
	host.name = "HtHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


func _setup_fauna() -> void:
	# Hill Talei upland pasture fauna (sheep, goats, mountain ponies, ibex, cliff-sheep, crag eagles — zero llamas).
	fauna = HtFauna.new()
	fauna.call("build", self, ground, flora_root)


func _process(dt: float) -> void:
	super._process(dt)
	KMegalith.update_lunar_phase(get_meta("town_mats", {}), sky)
	for sp_v: Variant in get_tree().get_nodes_in_group("kspin"):
		if sp_v is Node3D and sp_v.is_inside_tree():
			var sp := sp_v as Node3D
			var ax: Vector3 = sp.get_meta("spin_axis", Vector3.RIGHT)
			var spd := float(sp.get_meta("spin", -0.85))
			sp.rotate_object_local(ax, spd * dt)


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var y0: float = y.call(0.0, 0.0)
	var out: Array = [
		{"label": "Morning over Airuna's valley town", "hour": 8.2, "eye": Vector3(-280.0, y.call(-280.0, -250.0) + 135.0, -250.0), "target": Vector3(0.0, y0 + 2.0, 0.0)},
		{"label": "Autumn fairground, ox-hide sanctuary & North Ridge Twins", "hour": 14.0, "eye": Vector3(-22.0, y.call(-22.0, 34.0) + 2.6, 34.0), "target": Vector3(16.0, y.call(0.0, -78.0) + 8.0, -110.0)},
		{"label": "Painted pre-IE baserri lanes & stelae", "hour": 15.0, "eye": Vector3(-118.0, y.call(-118.0, -26.0) + 3.2, -26.0), "target": Vector3(-68.0, y.call(-68.0, -22.0) + 3.8, -22.0)},
		{"label": "The rare Hill Talei Megalith Stone Circle", "hour": 15.5, "eye": Vector3(-452.0, y.call(-452.0, -158.0) + 12.0, -158.0), "target": Vector3(-486.4, y.call(-486.4, -183.8) + 6.5, -183.8)},
		{"label": "Identical Triplet Megaliths glowing amber at twilight", "hour": 19.1, "eye": Vector3(776.0, y.call(776.0, 196.0) + 9.0, 196.0), "target": Vector3(812.3, y.call(812.3, 213.8) + 8.5, 213.8)},
		{"label": "Shattered & toppled countryside Megaliths", "hour": 11.0, "eye": Vector3(-1566.0, y.call(-1566.0, 444.0) + 7.5, 444.0), "target": Vector3(-1542.0, y.call(-1542.0, 462.9) + 2.0, 462.9)},
		{"label": "Burdinola waterwheel forges below town", "hour": 16.0, "eye": Vector3(322.0, y.call(322.0, 236.0) + 14.0, 236.0), "target": Vector3(382.0, y.call(382.0, 190.0) + 2.5, 190.0)},
		{"label": "Airuna Txalaparta and Burdinola Hero Stations", "hour": 12.6, "eye": Vector3(2.0, y.call(2.0, 14.0) + 5.2, 14.0), "target": Vector3(-16.0, y.call(-16.0, 14.0) + 1.4, 14.0)},
	]
	var flocks: Array = get_meta("ht_flocks", []) as Array
	if not flocks.is_empty():
		var fp: Vector2 = flocks[0] as Vector2
		out.append({"label": "Ausari Valley Pasture Flocks and Ponies", "hour": 10.2, "eye": Vector3(fp.x + 28.0, y.call(fp.x + 28.0, fp.y + 24.0) + 6.5, fp.y + 24.0), "target": Vector3(fp.x, y.call(fp.x, fp.y) + 1.2, fp.y)})
	var lip_x := -6000.0
	while lip_x > -34000.0 and y.call(lip_x, 0.0) > cloud_deck_m + 400.0:
		lip_x -= 200.0
	var lx2 := lip_x + 1200.0
	out.append({"label": "West off the scarp toward the Izani lowlands", "eye": Vector3(lx2, y.call(lx2, 0.0) + 35.0, 0.0), "target": Vector3(lip_x - 10000.0, cloud_deck_m, 1200.0)})
	return out
