extends "res://xanadu/xa_scene_base.gd"
## The Xanadu towns' quays, several to a scene, for pictures: each on its own town's ground (tests/xa_quays_plans.gd), its lots
## within REACH drawn by the town's own builder (xsphere/xs_lake_town_build.gd), side by side every BAND metres along x, the
## lake at -520 and the quay's laid spot at (k * BAND, 0). Most of these towns are drawn only in the open world, whose ground is
## git-ignored. Not headless:
##   godot --path godot res://tests/xa_quays_shots.tscn -- --hide-ui --quays=hive:1,ll.rid.quay --shot-batch=<cams.json>

const Plans := preload("res://tests/xa_quays_plans.gd")
const Build := preload("res://xsphere/xs_lake_town_build.gd")
const BAND := 200.0
const REACH := 75.0
const LAKE := -520.0

var set_q: Array = []


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(843.0, 1489.0), 1.68, 10.2, 200.0)
	_setup_player_and_camera()
	var want := PackedStringArray()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--quays="):
			want = a.substr(8).split(",")
	var P := Plans.new()
	P.gather()
	for id: String in want:
		for Q: Dictionary in P.quays:
			if str((Q["L"] as Dictionary)["id"]) == id:
				set_q.append(Q)
	build_heightfield_terrain(721, 2.0, Callable(self, "_ground"), "xanadu", LAKE, {
		"verdure": 0.78, "desert_variety": 0.10, "slope_soft": 3.6, "ground_tint": Vector3(0.84, 0.94, 0.78)})
	add_water_plane("Lake", Vector3(0.0, LAKE, 0.0), Vector2(1600.0, 1600.0))
	var man: Dictionary = (KData.read_json("res://data/erewhon/kits/xanadu.glb.json") as Dictionary)["prototypes"]
	var all: Array = []
	var near: Array = []
	for Q: Dictionary in set_q:
		var q: Dictionary = Q["L"]
		var lots: Array = []
		for L_v: Variant in (Q["lots"] as Array):
			var L: Dictionary = (L_v as Dictionary).duplicate()
			if str(L.get("kit", "")) != "xanadu" or not man.has(str(L["key"]) + "#0") or bool(L.get("garden", false)):
				continue
			if Vector2(float(L["x"]) - float(q["x"]), float(L["z"]) - float(q["z"])).length() < REACH:
				L["v"] = 0
				lots.append(L)
		near.append(lots)
		all.append_array(lots)
	XaPbrMaterials.get_palette()
	var city := Build.new_city("res://data/erewhon/kits", all)
	for k in set_q.size():
		var Q: Dictionary = set_q[k]
		var q: Dictionary = Q["L"]
		var nd := Node3D.new()
		nd.position = Vector3(k * BAND - float(q["x"]), LAKE - float(Q["level"]), -float(q["z"]))
		town_root.add_child(nd)
		if str(Q["town"]) == "south":
			var S: RefCounted = load("res://xanadu/xa_south_sites_town.gd").new()
			S.laid = KData.read_json("res://data/south-sites/east_isle-laid.json")
			S._build_custom_masonry(nd, Q["h"])
		var st: Dictionary = Build.build_buildings(nd, near[k], city, Q["h"])
		print("quay ", q["id"], ": ", (near[k] as Array).size(), " lots, slides ", st.get("quay_slides", "-"), " landings ", st.get("quay_landings", "-"))
	_setup_standard_hud([])
	_apply_cli_view_or_batch(Vector2(0.0, 0.0), 0.0)


func _ground(x: float, z: float) -> float:
	var k := clampi(int(round(x / BAND)), 0, maxi(0, set_q.size() - 1))
	if set_q.is_empty():
		return LAKE
	var Q: Dictionary = set_q[k]
	var q: Dictionary = Q["L"]
	return float((Q["h"] as Callable).call(x - k * BAND + float(q["x"]), z + float(q["z"]))) - float(Q["level"]) + LAKE


func _process(dt: float) -> void:
	_tick_shots_and_cam(dt, "Quays", "")
