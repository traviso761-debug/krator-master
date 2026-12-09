extends "res://xanadu/xa_scene_base.gd"
## Parameterized Xanadu Marches Watch Fort & Frontier Post Host (`res://xanadu_march_post.tscn`, R2).
## Supports `--post=<key>` and live HUD switching across:
##   - `march-west`  (West Watch Fort — scarp bastion)
##   - `march-south` (South Watch Fort — Gold March road fortress)
##   - `beacon-fort` (Beacon Fort — precipitous Rift-edge signal tower)
##   - `strongwall`  (Strongwall — Master of Mines' gorge-slot fort & bullion assay, px 912, 1640)

const POST_CATALOG := {
	"march-west": {
		"title": "West Watch Fort",
		"px": Vector2(818.0, 1554.0),
		"elev": 1120.0,
		"pressure": 1.24,
		"landform": "ridge",
		"garrison": 110,
		"main_kit": "xa_fort_watch",
		"aux_kits": ["xa_fort_gate", "xa_slate_tower", "mr_cistern", "mr_wayside_shrine"],
		"signal_glb": "res://data/xanadu/flashing_eye_heliograph.glb",
	},
	"march-south": {
		"title": "South Watch Fort",
		"px": Vector2(920.0, 1665.0),
		"elev": 680.0,
		"pressure": 1.38,
		"landform": "saddle",
		"garrison": 140,
		"main_kit": "xa_fort_march",
		"aux_kits": ["xa_fort_post", "xa_slate_bastion", "mr_road", "mr_wayside_shrine"],
		"signal_glb": "res://data/xanadu/beacon_shutter_searchlight.glb",
	},
	"beacon-fort": {
		"title": "Beacon Fort over the Rift",
		"px": Vector2(898.0, 1622.0),
		"elev": 1480.0,
		"pressure": 1.14,
		"landform": "promontory",
		"garrison": 85,
		"main_kit": "xa_fort_beacon",
		"aux_kits": ["xa_slate_tower", "xa_fort_post", "mr_cistern"],
		"signal_glb": "res://data/xanadu/beacon_shutter_searchlight.glb",
	},
	"strongwall": {
		"title": "Strongwall — Gorge Fort & Bullion Assay",
		"px": Vector2(912.0, 1640.0),
		"elev": -980.0,
		"pressure": 1.72,
		"landform": "gorge",
		"garrison": 240,
		"main_kit": "xa_fort_march",
		"aux_kits": ["xa_cit_mines", "xa_slate_gate", "mr_cistern", "mr_road"],
		"signal_glb": "res://data/xanadu/flashing_eye_heliograph.glb",
	},
}

const POST_KEYS := ["march-west", "march-south", "beacon-fort", "strongwall"]

var current_key := "march-west"
var current_spec: Dictionary = {}
var beacon_node: Node3D = null
var money := {"crown_chest": 3400.0, "garrison_pay": 1200.0, "assay_fees": 650.0}
var initial_sum := 0.0
var signals_sent := 0
var _sim_acc := 0.0
var raid_party: KratorRaidParty = null
var cataphract_aps: Array = []    # the picketed cataphracts' AnimationPlayers, stepped by hand (their idle)


func _compute_post_height(x: float, z: float) -> float:
	var elev := float(current_spec.get("elev", 1120.0))
	var lf := str(current_spec.get("landform", "ridge"))
	var core_r := Vector2(x, z).length()
	var plateau := clampf(1.0 - smoothstep(46.0, 88.0, core_r), 0.0, 1.0)
	if lf == "gorge":
		# Steep canyon walls pinching East/West on x, flat gorge road floor along z!
		var walls := smoothstep(42.0, 125.0, absf(x)) * 185.0
		var slope_z := -z * 0.035
		return elev + lerpf(walls + slope_z, 0.0, plateau * 0.85)
	elif lf == "promontory":
		var drop_n := smoothstep(-32.0, -140.0, z) * -280.0
		var sides := smoothstep(54.0, 145.0, absf(x)) * -120.0
		return elev + lerpf(drop_n + sides + maxf(0.0, z - 60.0) * 0.14, 0.0, plateau)
	elif lf == "saddle":
		var hills := pow(absf(x) / 140.0, 1.6) * 55.0 + sin(x * 0.02 + z * 0.015) * 4.0
		return elev + lerpf(hills, 0.0, plateau)
	# Default ridge spur dropping down on north & west slopes
	var drop := smoothstep(65.0, 220.0, core_r) * -95.0
	return elev + lerpf(drop, 0.0, plateau)


func _ready() -> void:
	_parse_base_cli()
	var start_key := _cli_post if POST_CATALOG.has(_cli_post) else "march-west"
	if KratorGalleryNav.pending_entry.has("post"):
		var pk := str(KratorGalleryNav.pending_entry["post"])
		if POST_CATALOG.has(pk):
			start_key = pk
	_setup_sky_and_roots(Vector2(818.0, 1554.0), 1.24, 10.6, 260.0)
	_setup_player_and_camera()

	var cases: Array = []
	for k: String in POST_KEYS:
		cases.append({"label": str((POST_CATALOG[k] as Dictionary)["title"]), "path": k})
	var pois := [
		{"label": "Garrison Keep & Watch Hall Interior (walk)", "walk": true, "walk_pos": Vector3(0.0, 0.0, 32.0), "yaw_deg": 0.0},
		{"label": "Watch Bastion Courtyard (walk)", "walk": true, "walk_pos": Vector3(0.0, 0.0, 56.0), "yaw_deg": 0.0},
		{"label": "Signal Tower & Heliograph", "walk": true, "walk_pos": Vector3(18.0, 0.0, -24.0), "yaw_deg": 45.0},
		{"label": "Fort & Scarp Overview", "eye": Vector3(115.0, 62.0, 130.0), "target": Vector3(0.0, 4.0, -8.0)},
	]
	_setup_standard_hud(pois, cases, start_key)
	ui.case_selected.connect(func(new_key: String) -> void: load_post(new_key))
	load_post(start_key)
	_apply_cli_view_or_batch(Vector2(0.0, 34.0), 0.0)


func load_post(key: String) -> bool:
	if not POST_CATALOG.has(key):
		return false
	current_key = key
	current_spec = POST_CATALOG[key] as Dictionary
	stats["kit_lots"] = 0
	stats["massing_lots"] = 0
	stats["box_colliders"] = 0
	stats["interior_halls"] = 0
	stats["trees"] = 0
	beacon_node = null

	money = {"crown_chest": 3400.0, "garrison_pay": 1200.0, "assay_fees": 650.0}
	initial_sum = 5250.0
	signals_sent = 0
	_sim_acc = 0.0

	_clear_world_children()
	var px_v: Vector2 = current_spec["px"]
	if sky != null:
		sky.site_px = px_v
		sky.pressure = float(current_spec["pressure"])
		sky._update()

	build_heightfield_terrain(105, 12.0, Callable(self, "_compute_post_height"), "riftrim", -99999.0, {
		"verdure": 0.36 if key != "strongwall" else 0.54,
		"desert_variety": 0.28,
		"ground_tint": Vector3(0.76, 0.72, 0.64),
	})

	var kit_dirs := {
		"xanadu-citadel": "res://data/xanadu-marches/kits",
		"marches": "res://data/xanadu-marches/kits",
	}
	var lots: Array = []
	var add_lot := func(kit: String, pkey: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
		var hy := height_at(x, z) - 0.1
		lots.append({
			"id": "mp.%s.%d" % [key, lots.size()],
			"kit": kit, "key": pkey, "v": 0, "x": x, "y": hy, "z": z, "ry": ry, "w": w, "d": d, "h": h,
		})

	var main_k := str(current_spec["main_kit"])
	var aux: Array = current_spec["aux_kits"] as Array
	# Fort main citadel keep behind the courtyard + perimeter slate walls & bastions
	add_lot.call("xanadu-citadel", main_k, -28.0, -24.0, 0.0, 22.0, 18.0, 14.0)
	add_lot.call("xanadu-citadel", str(aux[0]), 28.0, -24.0, 0.0, 18.0, 16.0, 12.0)
	add_lot.call("xanadu-citadel", "xa_slate_gate", 0.0, 48.0, PI, 16.0, 10.0, 12.0)
	for wx: float in [-42.0, -22.0, 22.0, 42.0]:
		add_lot.call("xanadu-citadel", "xa_slate_wall", wx, 48.0, 0.0, 18.0, 4.0, 8.0)
	for sx: float in [-46.0, 46.0]:
		add_lot.call("xanadu-citadel", "xa_slate_wall", sx, 16.0, PI * 0.5, 22.0, 4.0, 8.0)
		add_lot.call("xanadu-citadel", "xa_slate_wall", sx, -18.0, PI * 0.5, 22.0, 4.0, 8.0)
		add_lot.call("xanadu-citadel", "xa_slate_bastion", sx, 46.0, 0.0, 12.0, 12.0, 11.0)
	add_lot.call("marches", "mr_cistern", -24.0, 24.0, 0.0, 10.0, 10.0, 4.0)
	add_lot.call("marches", "mr_wayside_shrine", 24.0, 26.0, 0.0, 6.0, 6.0, 5.0)
	add_lot.call("marches", "mr_road", 0.0, 72.0, 0.0, 12.0, 24.0, 1.0)
	if key == "strongwall":
		add_lot.call("xanadu-citadel", "xa_cit_mines", -28.0, -4.0, PI * 0.5, 16.0, 14.0, 10.0)
	place_multidir_kit_lots(kit_dirs, lots, "MarchPost_" + key)

	# Signal Searchlight / Heliograph mounted on a solid Ashlar Signal Plinth (18, -28)
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var sx0 := 18.0
	var sz0 := -28.0
	var sy0 := height_at(sx0, sz0) + 1.8
	var ped_bm := BoxMesh.new()
	ped_bm.size = Vector3(3.6, 3.6, 3.6)
	var ped_mi := MeshInstance3D.new()
	ped_mi.name = "SignalTowerPlinth"
	ped_mi.mesh = ped_bm
	ped_mi.material_override = mats["ashlar_plinth"] as Material
	ped_mi.position = Vector3(sx0, sy0 - 1.8, sz0)
	town_root.add_child(ped_mi)
	add_box_collider(Vector3(sx0, sy0 - 1.8, sz0), Vector3(3.6, 3.6, 3.6))
	beacon_node = place_runtime_glb(town_root, str(current_spec["signal_glb"]), "SignalRig",
		Vector3(sx0, sy0, sz0), 0.3, 1.0, Vector3(2.4, 3.0, 2.4))

	# Gap-Free World-PBR Garrison Keep & Watch Hall Interior (0, 14)
	var ibody := StaticBody3D.new()
	ibody.name = "MarchPostInteriorColliders"
	interiors_root.add_child(ibody)
	var hy := height_at(0.0, 14.0) + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "GarrisonWatchHall",
		"origin": Vector3(0.0, hy, 14.0),
		"w": 16.0, "d": 12.0, "h": 5.2, "plinth_depth": 4.8,
		"cols_x": 4, "cols_z": 3,
		"back_wall": "north", "step_sides": ["south"], "side_wainscot": true, "roof_tiers": 1,
		"floor_mat": "flagstone", "plinth_mat": "slate_wall", "pillar_mat": "sandstone_ashlar",
		"wall_mat": "slate_wall", "mural_mat": "yeseria_trim", "beam_mat": "raw_beam",
		"soffit_mat": "timber_beam", "roof_mat": "celadon_roof", "trim_mat": "bronze_trim",
		"dado_mat": "sandstone_ashlar", "carpet_mat": "crimson_carpet",
	}, mats)
	stats["interior_halls"] = 1

	var pkeys := ["xanadu_court_council_table", "generic_trade_bunk", "generic_trade_barrel", "generic_trade_bin", "dasri_qishr_brazier_hearth"]
	var precs := [
		{"key": "xanadu_court_council_table", "x": 0.0, "y": hy + 0.03, "z": 12.6, "ry": 0.0},
		{"key": "generic_trade_bunk", "x": -5.6, "y": hy + 0.03, "z": 11.4, "ry": 1.57},
		{"key": "generic_trade_bunk", "x": -5.6, "y": hy + 0.03, "z": 14.6, "ry": 1.57},
		{"key": "generic_trade_barrel", "x": 5.4, "y": hy + 0.03, "z": 11.8, "ry": 0.2},
		{"key": "generic_trade_bin", "x": 5.4, "y": hy + 0.03, "z": 14.8, "ry": 0.0},
		{"key": "dasri_qishr_brazier_hearth", "x": 0.0, "y": hy + 0.03, "z": 16.5, "ry": 0.0},
	]
	place_catalog_props(interiors_root, precs, pkeys, ibody)
	place_runtime_glb_node(town_root, "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"Oidong_CourierRelayStele", "PostCourierStele", Vector3(-14.0, height_at(-14.0, 38.0), 38.0), 0.25, 1.0, Vector3(1.8, 2.8, 1.8))
	place_runtime_glb(interiors_root, "res://data/props/trade/guild_tool_chest.glb",
		"WatchArmorersChest", Vector3(-5.2, hy + 0.03, 17.2), 0.1, 1.0, Vector3(1.0, 0.8, 0.8), ibody)
	place_runtime_glb(interiors_root, "res://data/props/trade/birch_tar_cask.glb",
		"WatchPitchCask", Vector3(5.2, hy + 0.03, 17.2), -0.3, 1.0, Vector3(0.8, 0.9, 0.8), ibody)
	# the hired musketeers' matchlock rack on the watch hall's back wall (ASSETS-NEEDED B)
	place_runtime_glb_node(interiors_root, "res://data/props/world/xanadu_frontier_props_kit.glb",
		"Marches_MatchlockArmoryRack", "WatchMatchlockRack", Vector3(3.0, hy + 0.03, 9.2), 0.0, 1.0, Vector3(2.2, 1.5, 0.7), ibody)
	if key == "strongwall":
		place_runtime_glb(interiors_root, "res://data/xanadu/gihon_fifth_bullion_scale.glb",
			"StrongwallAssayScale", Vector3(4.2, hy + 0.03, 13.5), 0.0, 1.0, Vector3(2.0, 2.0, 1.6), ibody)
		# the assay house's muffle furnace in the yard between the mines hall and the cistern, its mouth to the court
		var assay: Node3D = KratorHeroStationRig.make("xg_strongwall_assay_furnace_rig",
			Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-30.0, height_at(-30.0, 11.0) - 0.02, 11.0)))
		if assay != null:
			town_root.add_child(assay)
	_place_field_guns(key)
	_place_cataphracts(key)
	_place_gold_stations(key, hy)
	# the garrison's gear (XaFurnish's hall program): bows, saddles, arrows and the fletcher's bench round the pieces above
	var xa_furnish: GDScript = load("res://xanadu/xa_furnish.gd")
	var taken := [[3.0, 9.2, 1.2, 0.4], [0.0, 12.6, 2.3, 2.3], [-5.6, 11.4, 1.1, 0.6], [-5.6, 14.6, 1.1, 0.6], [5.4, 11.8, 1.0, 0.5],
		[5.4, 14.8, 0.9, 0.4], [0.0, 16.5, 0.9, 0.9], [-5.2, 17.2, 0.6, 0.5], [5.2, 17.2, 0.5, 0.5]]
	if key == "strongwall":
		taken.append([4.2, 13.5, 1.1, 0.9])
		taken.append([-5.3, 9.25, 0.7, 0.6])     # the Sultan's assay balance case (GOLD_STATIONS below)
	var gp: Dictionary = xa_furnish.call("plan_hall", "garrison", {"name": "GarrisonWatchHall", "origin": Vector3(0.0, hy, 14.0),
		"w": 16.0, "d": 12.0, "h": 5.2, "back_wall": "north"}, taken)
	for r_v: Variant in (gp["records"] as Array):
		(r_v as Dictionary)["y"] = hy + 0.03
	var gfz: RefCounted = xa_furnish.new()
	gfz.call("draw", interiors_root, gp["records"], "GarrisonGear", false, 60.0)
	stats["garrison_gear"] = int((gfz.get("stats") as Dictionary)["pieces"])

	# Sparse hardy scrub trees around post outside perimeter
	var tree_pts := []
	for ti in range(28):
		var a := float(ti) * TAU / 28.0
		var r := 68.0 + float(ti % 4) * 18.0
		var tx := cos(a) * r
		var tz := 10.0 + sin(a) * r
		tree_pts.append({"pos": Vector3(tx, height_at(tx, tz) - 0.1, tz), "scale": 0.8 + float(ti % 3) * 0.2, "ry": a})
	build_simple_trees(tree_pts)

	var cits: Array = []
	var y_g := height_at(0.0, 28.0)
	for ci in range(18):
		var a := float(ci) * TAU / 18.0
		var p0 := Vector3(cos(a) * 18.0, y_g, 20.0 + sin(a) * 16.0)
		var p1 := Vector3(-cos(a) * 16.0, y_g, 20.0 - sin(a) * 14.0)
		cits.append({
			"tier": "askari" if ci % 2 == 0 else "hired_musketeer",
			"home": p0, "work": p1,
		})
	spawn_xanadu_crowd(cits, "MP_" + key)

	# a Lizardmen raid of the sim, drawn (godot/krator/raid_party.gd): core/region/52-region-raid.js's record of a raid on the
	# Marches' villages (res://data/sim/marches_raid_demo.json): the herd it drove off crossing the slope under the west fort,
	# its plunder on the stolen yaks and horses, the Violet Storm's riders on the Tempest's horses behind
	raid_party = null
	if key == "march-west":
		_place_raid_demo()

	if walker != null:
		_place_walker(0.0, 32.0)
	if ui != null:
		var e_y := float(current_spec.get("elev", 1120.0))
		ui.set_custom_pois([
			{"label": "Garrison Watch Hall Interior (walk)", "walk": true, "walk_pos": Vector3(0.0, height_at(0.0, 24.0) + 0.45, 24.0), "yaw_deg": 0.0},
			{"label": "Watch Gate Courtyard (walk)", "walk": true, "walk_pos": Vector3(0.0, height_at(0.0, 38.0) + 0.45, 38.0), "yaw_deg": 180.0},
			{"label": "Fort & Scarp Overview", "eye": Vector3(115.0, e_y + 62.0, 130.0), "target": Vector3(0.0, e_y + 4.0, -8.0)},
		] + ([{"label": "Lizardmen Raid Driving the Vale's Herd (sim record)", "eye": Vector3(48.0, height_at(48.0, 160.0) + 14.0, 168.0),
			"target": Vector3(10.0, height_at(10.0, 132.0) + 1.5, 132.0)}] if raid_party != null else []))
	return true


## the raid's road: across the slope under the gate, west to east (the raiders' way home to the Rift)
func _place_raid_demo() -> void:
	var doc := KratorRaidParty.load_demo()
	if doc.is_empty():
		return
	var pts := PackedVector3Array()
	var chase := PackedVector3Array()
	for i in 14:
		var x := -110.0 + 20.0 * float(i)
		var z := 128.0 + 10.0 * sin(float(i) * 0.6)
		pts.append(Vector3(x, height_at(x, z), z))
		chase.append(Vector3(x, height_at(x, z + 9.0), z + 9.0))
	raid_party = KratorRaidParty.new()
	raid_party.name = "LizardmenRaid_" + str((doc["raid"] as Dictionary).get("id", ""))
	town_root.add_child(raid_party)
	var st: Dictionary = raid_party.build(doc, pts, chase, {"max_beasts": 27, "max_raiders": 12, "max_riders": 8,
		"ground": Callable(self, "height_at"), "speed": 0.9, "start": 120.0, "chase_start": 76.0, "chase_speed": 2.4})
	stats["raid_beasts"] = int(st["beasts"])
	stats["raid_cargo_kg"] = float(st["cargo_kg"])
	stats["raid_overflow_kg"] = float(st["overflow_kg"])


## the bronze field guns on their carriages (settlements/marches/RIFT-WAR-PROPS-SCOPE.md 3.3, godot/tools/build_rift_war_stations.py):
## each on a real deck of the main fort kit (lot at (-28, -24), ry 0), [kit-local x, deck y, axle z, yaw]; the decks measured
## from the kit's mesh: xa_fort_watch's west gate tower (deck 11.0, parapets z 20.75 / 24.75), xa_fort_march's gorge-wall
## gatehouse flanks (deck 14.0, laid down the gorge road, -z) and its Qiblai Gate flank (deck 14.0, +z); each barrel in a crenel.
## march-west's tower deck is x -7.75 .. -3.75 inside its parapets, its crenels centred at x -7.4, -6.3, -5.2 and -4.1, the gate
## pavilion's gilt roof east of x -3.5: the gun stands in the -6.3 crenel, clear of the roof's eave (at -5.0 its east wheel sat
## under it)
const FIELD_GUNS := {
	"march-west": [[-6.3, 11.0, 24.0, 0.0]],
	"march-south": [[-7.5, 14.0, -81.3, PI]],
	"strongwall": [[-7.5, 14.0, -81.3, PI], [7.5, 14.0, -81.3, PI], [-7.5, 14.0, 75.4, 0.0]],
}


func _place_field_guns(key: String) -> void:
	var lot_y := height_at(-28.0, -24.0) - 0.1
	var i := 0
	for g_v: Variant in (FIELD_GUNS.get(key, []) as Array):
		var g: Array = g_v
		var b := Basis(Vector3.UP, float(g[3]))
		var p := Vector3(-28.0 + float(g[0]), lot_y + float(g[1]), -24.0 + float(g[2]))
		var gun: Node3D = KratorHeroStationRig.make("xw_bronze_field_gun_carriage", Transform3D(b, p))
		if gun == null:
			continue
		gun.name = "Station_xw_bronze_field_gun_carriage_%d" % i
		town_root.add_child(gun)
		# the kit's deck has no collider of its own: a slab under the gun's footprint, its top the deck
		add_box_collider(p + b * Vector3(0.0, -0.15, -1.2), Vector3(2.4, 0.3, 4.0), float(g[3]))
		i += 1


## the post's heavy horse (settlements/marches/PLAN.md section 3: the mounted men with their horses in the yard;
## RIFT-WAR-PROPS-SCOPE.md 3.5: the round cataphract's lamellar barding, Slot_Tack_XanaduCataphract): barded horses on a picket
## line along the east curtain's inner foot, heads to the rope, the hay racks against the wall behind it, a trough at its end and
## the barding stand for the spare harness. [count, first z]; the line runs north (+z) at 2 m a horse
const CATAPHRACTS := {"march-west": [4, 9.0], "march-south": [4, 9.0], "strongwall": [6, 9.0]}
const PICKET_X := 41.6          # the picket rope (the curtain's inner face is at x 44)
const CATAPHRACT_ROOT_X := 39.8 # each horse's root: its head (1.34 m forward of the root) short of the rope
const CATAPHRACT_STEP := 2.0


func _place_cataphracts(key: String) -> void:
	cataphract_aps.clear()
	stats["cataphracts"] = 0
	if not CATAPHRACTS.has(key):
		return
	var n := int((CATAPHRACTS[key] as Array)[0])
	var z0 := float((CATAPHRACTS[key] as Array)[1])
	var z1 := z0 + CATAPHRACT_STEP * float(n - 1)
	var line := Node3D.new()
	line.name = "CataphractPicketLine"
	town_root.add_child(line)
	var sp := KratorCaravanSpawner.make() as KratorCaravanSpawner
	sp.name = "CataphractHorses"
	line.add_child(sp)
	for i in n:
		var z := z0 + CATAPHRACT_STEP * float(i)
		var x := CATAPHRACT_ROOT_X
		var rec := sp.spawn_hitched_rig("xanadu_cataphract_horse")
		if rec.is_empty():
			continue
		var root := rec["beast_root"] as Node3D
		root.name = "Cataphract_%d" % i
		# grounded on the lowest ground under its four hooves (none floats; on the yard's flat it is the same)
		var y := height_at(x, z)
		for o: Vector2 in [Vector2(-0.2, -0.85), Vector2(0.2, -0.85), Vector2(-0.2, 0.95), Vector2(0.2, 0.95)]:
			y = minf(y, height_at(x + o.y, z + o.x))
		var yaw := PI * 0.5 + (0.07 if i % 2 == 0 else -0.05)
		root.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z))
		var ap := (rec["beast"] as Dictionary).get("anim_player") as AnimationPlayer
		if ap != null:
			var clip := "m2m/idle_stand" if ap.has_animation("m2m/idle_stand") else str((rec["beast"] as Dictionary)["idle_clip"])
			if ap.has_animation(clip):
				ap.play(clip)
				ap.advance(0.37 * float(i))
			cataphract_aps.append(ap)
		stats["cataphracts"] = int(stats["cataphracts"]) + 1
	# the picket: two posts and the rope between them, at the horses' heads
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var pz := [z0 - 1.3, z1 + 1.3]
	for pi in 2:
		var zp := float(pz[pi])
		var py := height_at(PICKET_X, zp)
		var post := MeshInstance3D.new()
		post.name = "PicketPost_%d" % pi
		var cm := CylinderMesh.new()
		cm.top_radius = 0.08
		cm.bottom_radius = 0.10
		cm.height = 1.75
		post.mesh = cm
		post.material_override = mats["raw_beam"] as Material
		post.position = Vector3(PICKET_X, py + 0.85, zp)
		line.add_child(post)
		add_box_collider(Vector3(PICKET_X, py + 0.85, zp), Vector3(0.2, 1.75, 0.2))
	var rope := MeshInstance3D.new()
	rope.name = "PicketRope"
	var rm := CylinderMesh.new()
	rm.top_radius = 0.018
	rm.bottom_radius = 0.018
	rm.height = pz[1] - pz[0]
	rm.radial_segments = 6
	rope.mesh = rm
	rope.material_override = mats["raw_beam"] as Material
	rope.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(PICKET_X, height_at(PICKET_X, (z0 + z1) * 0.5) + 1.45, (z0 + z1) * 0.5))
	line.add_child(rope)
	# hay racks against the curtain behind the rope (one to two horses), a trough past the line's north post, the barding stand
	var precs: Array = []
	var hz := z0 + 1.0
	while hz < z1:
		precs.append({"key": "generic_trade_hayrack", "x": 43.15, "y": height_at(43.15, hz), "z": hz, "ry": PI * 0.5})
		hz += 4.0
	precs.append({"key": "generic_trade_trough", "x": 40.0, "y": height_at(40.0, z1 + 2.6), "z": z1 + 2.6, "ry": 0.0})
	precs.append({"key": "xanadu_war_barding_stand", "x": 35.2, "y": height_at(35.2, z0 + 3.0), "z": z0 + 3.0, "ry": 0.0})
	place_catalog_props(line, precs, ["generic_trade_hayrack", "generic_trade_trough", "xanadu_war_barding_stand"])


## the gold stations (settlements/xanadu/GOLD-PROPS-SCOPE.md 4.1 and 5.1; godot/tools/build_xanadu_gold_stations.py):
## [station, x, z, yaw, half-extent, indoor]. Strongwall's assay court: the parting still, the cementation kiln and the tilting
## crucible furnace in the yard beside the assay house's muffle furnace (-30, 11), their mouths to the court (+x); the Sultan's
## balance in its case against the watch hall's back wall between two pillars, on the hall's floor. South Watch Fort: a rocker
## and a long tom on the cistern's east side, where the placer crews draw their water. An outdoor station is set on the lowest
## ground under its footprint, so no corner floats.
const GOLD_STATIONS := {
	"strongwall": [
		["xau_parting_still", -30.0, 7.0, PI * 0.5, 1.3, false],
		["xau_cementation_kiln", -30.0, 15.2, PI * 0.5, 1.4, false],
		["xau_crucible_tilting_furnace", -35.5, 11.0, PI * 0.5, 1.7, false],
		["xau_sultans_assay_balance_case", -5.3, 9.25, 0.0, 0.6, true],
	],
	"march-south": [
		["xau_rocker_cradle", -16.0, 25.0, 0.0, 1.8, false],
		["xau_long_tom", -16.0, 32.5, 0.0, 3.9, false],
	],
}


func _place_gold_stations(key: String, hall_y: float) -> void:
	for g_v: Variant in (GOLD_STATIONS.get(key, []) as Array):
		var g: Array = g_v
		var x := float(g[1])
		var z := float(g[2])
		var e := float(g[4])
		var y := hall_y + 0.03
		if not bool(g[5]):
			y = height_at(x, z)
			for o: Vector2 in [Vector2(-e, -e), Vector2(e, -e), Vector2(e, e), Vector2(-e, e)]:
				y = minf(y, height_at(x + o.x, z + o.y))
			y -= 0.02
		var rig: Node3D = KratorHeroStationRig.make(str(g[0]), Transform3D(Basis(Vector3.UP, float(g[3])), Vector3(x, y, z)))
		if rig == null:
			continue
		(interiors_root if bool(g[5]) else town_root).add_child(rig)


func _on_batch_hook(job: Dictionary) -> void:
	if job.has("post"):
		load_post(str(job["post"]))


func step_post_sim(dt: float) -> void:
	if beacon_node != null:
		beacon_node.rotation.y = fposmod(beacon_node.rotation.y + dt * 0.28, TAU)
	_sim_acc += dt
	if _sim_acc >= 4.0:
		_sim_acc -= 4.0
		signals_sent += 1
		var fee := 14.0
		money["assay_fees"] = float(money["assay_fees"]) - fee + 14.0
		money["crown_chest"] = float(money["crown_chest"]) + fee - 14.0
		money["garrison_pay"] = float(money["garrison_pay"]) + 14.0 - 14.0


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in money.values():
		s += float(v)
	var err := absf(s - initial_sum)
	return {"ok": err <= 0.05, "max_err": err, "sum": s, "initial": initial_sum}


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	step_post_sim(dt)
	for ap_v: Variant in cataphract_aps:
		if is_instance_valid(ap_v):
			(ap_v as AnimationPlayer).advance(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	var title := str(current_spec.get("title", "Marches Watch Fort"))
	var rep := get_ledger_report()
	var extra := "%s (%s)\nLots: %d kit · Signals: %d · Garrison: %d\nCrown Chest: %.0f qud · Ledger %s" % [
		title, current_key, int(stats["kit_lots"]), signals_sent, int(current_spec.get("garrison", 0)),
		float(money["crown_chest"]), "closed" if bool(rep.get("ok", false)) else "OFF"]
	_tick_shots_and_cam(dt, "MARCHES · " + title.to_upper(), extra)
