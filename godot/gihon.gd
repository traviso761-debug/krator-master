extends "res://xanadu/xa_scene_base.gd"
## Gihon — Domain of the Sultan's Heir, Lower Xanadu Lake Garrison City & Sultan's Mint (`res://gihon.tscn`, R2).
## Canonical `settlements/gihon/PLAN.md` (`px 955, 1607`, Lower Lake `-1,685 m`, pop 8,500; 2026-12-29: Heir's domain):
## Outer walled irregular-square city, inner "Forbidden City" fortress housing the Palace Audience Pavilion
## of the Sultan's Heir, Sultan's Mint & Fifth Hall (`gihon_fifth_bullion_scale.glb` + `gihon_qud_coin_press.glb`),
## Golden Tears head house, and Lower Lake / Opal River watercraft.

const GhCity := preload("res://gihon/gh_city.gd")
const GhSim := preload("res://gihon/gh_sim.gd")

var gh_city: RefCounted = null
var sim: Node = null


func _compute_gihon_height(x: float, z: float) -> float:
	# North waterfront z < -250 slopes smoothly down to Lower Xanadu Lake (-1,685 m);
	# East bank x > 320 drops into the Opal River channel (-1,685 m);
	# City square centered at (0, 40) sits flat at -1,658 m (+27 m above lake).
	var lake_t := smoothstep(-225.0, -290.0, z)
	var river_t := smoothstep(300.0, 365.0, x)
	var drop_t := maxf(lake_t, river_t)
	var city_h := -1658.0 + maxf(0.0, z - 290.0) * 0.14 + maxf(0.0, -295.0 - x) * 0.14
	return lerpf(city_h, -1689.0, drop_t)


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(955.0, 1607.0), 1.98, 13.4, 320.0)
	_setup_player_and_camera()

	build_heightfield_terrain(129, 16.0, Callable(self, "_compute_gihon_height"), "xanadu", -1685.0, {
		"verdure": 0.76,
		"desert_variety": 0.12,
		"ground_tint": Vector3(0.82, 0.92, 0.76),
	})

	gh_city = GhCity.new()
	gh_city.build(self)
	stats["interior_halls"] = int(gh_city.get("metrics")["interiors"])
	stats["watercraft_count"] = int(gh_city.get("metrics")["watercraft_count"])
	_place_gold_mint_stations()

	sim = GhSim.new()
	sim.name = "GihonSim"
	people_root.add_child(sim)
	sim.setup(self, -1658.0)

	var pois := [
		{"label": "Sultan's Mint & Coin Press Interior (walk)", "walk": true, "walk_pos": Vector3(0.0, height_at(0.0, 41.0) + 0.45, 41.0), "yaw_deg": 0.0},
		{"label": "Heir's Audience Pavilion — Forbidden City (walk)", "walk": true, "walk_pos": Vector3(0.0, height_at(0.0, 72.5) + 0.45, 72.5), "yaw_deg": 180.0},
		{"label": "Golden Tears Head House (walk)", "walk": true, "walk_pos": Vector3(-35.0, height_at(-35.0, 72.0) + 0.45, 72.0), "yaw_deg": 90.0},
		{"label": "Forbidden City North Gate (walk)", "walk": true, "walk_pos": Vector3(0.0, height_at(0.0, -45.0) + 0.45, -45.0), "yaw_deg": 180.0},
		{"label": "Lake Gate Quays & Barges (walk)", "walk": true, "walk_pos": Vector3(0.0, -1682.4, -258.0), "yaw_deg": 0.0},
		{"label": "Forbidden City & Harbour Overview", "eye": Vector3(210.0, -1535.0, -290.0), "target": Vector3(0.0, -1652.0, 30.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(0.0, 44.0), 0.0)


## the Mint's working stations (settlements/xanadu/GOLD-PROPS-SCOPE.md 6.1; godot/tools/build_xanadu_gold_stations.py) on the
## floor of the Sultan's Mint & Fifth Hall (gihon/gh_city.gd: origin (0, h + 0.42, 28), 22 x 16 m, back wall north) round the
## two qud coin presses at (4.2, 25.6) and (4.2, 29.8): the rolling mill and the blank cutter by the back wall, the annealing
## furnace against the east wall, its mouth to the hall, the blanching vats in the south-west corner. [station, x, z, yaw]
const GOLD_MINT_STATIONS := [
	["xau_mint_rolling_mill", 1.6, 23.2, 0.0],
	["xau_mint_blank_cutter", -1.6, 22.6, 0.0],
	["xau_mint_annealing_furnace", 8.9, 27.8, -PI * 0.5],
	["xau_mint_blanching_vats", -7.6, 33.6, 0.0],
]


func _place_gold_mint_stations() -> void:
	var floor_y := height_at(0.0, 28.0) + 0.42 + 0.03
	for g_v: Variant in GOLD_MINT_STATIONS:
		var g: Array = g_v
		var rig: Node3D = KratorHeroStationRig.make(str(g[0]), Transform3D(Basis(Vector3.UP, float(g[3])),
			Vector3(float(g[1]), floor_y, float(g[2]))))
		if rig != null:
			interiors_root.add_child(rig)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if gh_city != null:
		for v_v: Variant in (gh_city.get("vessels") as Array):
			(v_v as Node3D).call("step", dt)
	step_caravan_trains(dt)


func _process(dt: float) -> void:
	if sim != null and sky != null:
		sim.call("tick_frame", dt, float(sky.day), float(sky.hour), cam.global_position if cam != null else Vector3.ZERO)
	var gm: Dictionary = gh_city.get("metrics") if gh_city != null else {}
	var rep: Dictionary = sim.call("get_ledger_report") if sim != null else {"ok": true}
	var cits_n: int = (sim.get("citizens") as Array).size() if sim != null else 0
	var extra := "Gihon · Domain of the Sultan's Heir (-1,685 m) · %d citizens\nLots: %d kit (%d Forbidden City) · Vessels: %d\nQud struck: %d · Bullion: %.1f kg · Ledger %s" % [
		cits_n, int(stats["kit_lots"]), int(gm.get("forbidden_lots", 0)), int(gm.get("watercraft_count", 0)),
		int(sim.get("qud_struck")) if sim != null else 0,
		float(sim.get("gold_bullion_kg")) if sim != null else 0.0,
		"closed" if bool(rep.get("ok", false)) else "OFF"]
	_tick_shots_and_cam(dt, "GIHON · Domain of the Sultan's Heir & Sultan's Mint", extra)
