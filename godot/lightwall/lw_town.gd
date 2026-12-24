extends RefCounted
## Lāitwāl ("The Light Wall") — Opal Valley Scarp, Glazier Glowing Moonglass Facades,
## Xanadui Bench, Sinter Lake Ferries, Great Potch Opal Adit & Assay Hall (`godot/lightwall/lw_town.gd`).
## Canonical `settlements/lightwall/PLAN.md` (`px 1028, 1653`, pop 5,000, Sinter Lake 1,290 m).

const WatercraftScript := preload("res://krator/watercraft_spline.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")

const LAKE_Y := 1290.0

var moonglass_mat: ShaderMaterial = null
var vessels: Array = []
## every lot the builder laid (the town's venues among them: their "venue" id), for the sim's places and the tests
var placed_lots: Array = []
var metrics := {"glazier_lots": 0, "xanadu_lots": 0, "moonglass_bays": 0, "watercraft_count": 0, "interiors": 0, "props": 0}


func _add_pbr_box(parent: Node3D, body: StaticBody3D, nm: String, pos: Vector3, sz: Vector3, mat: Material, collide := true) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	if collide and body != null:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		cs.position = pos
		body.add_child(cs)


func build(host: Node3D) -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var helper: RefCounted = XaPbrMaterials.get_helper()
	moonglass_mat = helper.call("make_moonglass_material", 1.15, 1.5) as ShaderMaterial

	var town_root: Node3D = host.get("town_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var water_root: Node3D = host.get("water_root")
	var static_body: StaticBody3D = host.get("static_body")

	# 1. Middle Terrace Opal Valley Sinter Lake (south of z = 140 m at +1,290 m)
	host.call("add_water_plane", "OpalSinterLake", Vector3(0.0, LAKE_Y, 620.0), Vector2(2200.0, 1080.0), Vector3(0.032, 0.145, 0.150), 0.04)

	# 2. Mixed Two-Halves Town: Upper Scarp Glaziers (`tungang.glb`) + Lower Bench Xanadui (`xanadu.glb`)
	var lots: Array = []
	var kit_dirs := {
		"tungang": "res://data/lightwall/kits",
		"xanadu": "res://data/erewhon/kits",
	}
	var add_lot := func(kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float, y_ov: float = INF) -> void:
		var hy := y_ov if y_ov < 999999.0 else (float(host.call("height_at", x, z)) - 0.12)
		lots.append({
			"id": "lw.lot.%d" % lots.size(),
			"kit": kit, "key": key, "v": 0, "x": x, "y": hy, "z": z, "ry": ry, "w": w, "d": d, "h": h,
		})
		if kit == "tungang":
			metrics["glazier_lots"] += 1
		else:
			metrics["xanadu_lots"] += 1

	# Upper Fault Scarp Glazier Cliff Tiers (z = -75, -135, -195, -255, facing south toward lake!)
	var gz_bands := [
		{"z": -74.0, "keys": ["gz-front", "gz-glass-shop", "gz-front", "gz-house", "gz-tea-hall", "gz-register-room", "gz-front", "gz-wheel-walk", "gz-cell"]},
		{"z": -134.0, "keys": ["gz-house", "gz-front", "gz-vein-gallery", "gz-front", "gz-monks-house", "gz-front", "gz-house", "gz-cell"]},
		{"z": -194.0, "keys": ["gz-cell", "gz-front", "gz-house", "gz-front", "gz-dark-adit", "gz-front", "gz-cell"]},
	]
	for bi in range(gz_bands.size()):
		var b: Dictionary = gz_bands[bi]
		var bz := float(b["z"])
		var keys: Array = b["keys"] as Array
		for xi in range(keys.size()):
			var gx := -150.0 + float(xi) * (300.0 / maxf(1.0, float(keys.size() - 1)))
			if absf(gx) < 16.0 and bi == 0:
				gx += 22.0   # leave center Stair Foot approach open
			add_lot.call("tungang", str(keys[xi]), gx, bz, 0.0, 12.0, 10.0, 10.0)
	add_lot.call("tungang", "gz-stair", 0.0, -52.0, 0.0, 14.0, 18.0, 16.0)
	add_lot.call("tungang", "gz-lotus-pond", 44.0, -34.0, 0.0, 14.0, 14.0, 4.0)
	add_lot.call("tungang", "gz-adit", -136.0, -64.0, 0.35, 14.0, 12.0, 9.0)

	# Glowing Light-Wall Cliff Arcades (carved stone cliff galleries + glowing moonglass panes on tiers 1-3)
	var wall_root := Node3D.new()
	wall_root.name = "GlazierLightWallArcades"
	town_root.add_child(wall_root)
	var m_slate := mats["slate_wall"] as Material
	var m_ashlar := mats["ashlar_plinth"] as Material
	var m_brass := mats["bronze_trim"] as Material
	for ti in range(3):
		var tz := -86.0 - float(ti) * 60.0
		var bay_y := float(host.call("height_at", 0.0, tz))
		# Continuous stone cliff gallery terrace deeply embedded into the scarp
		_add_pbr_box(wall_root, static_body, "LightWallTerrace_%d" % ti, Vector3(0.0, bay_y - 6.5, tz), Vector3(320.0, 18.0, 14.0), m_slate)
		for bay_i in range(11):
			var bx := -140.0 + float(bay_i) * 28.0
			var by := float(host.call("height_at", bx, tz))
			_add_pbr_box(wall_root, static_body, "FacadePier_%d_%d" % [ti, bay_i], Vector3(bx, by + 2.8, tz + 4.8), Vector3(11.0, 14.0, 3.6), m_ashlar)
			_add_pbr_box(wall_root, static_body, "FacadeLintel_%d_%d" % [ti, bay_i], Vector3(bx, by + 9.4, tz + 5.2), Vector3(12.2, 1.2, 4.2), m_brass)
			# Luminous Moonglass glowing casement bay (2.8 x 4.4 m tall glowing window wall)
			_add_pbr_box(wall_root, static_body, "MoonglassBay_%d_%d" % [ti, bay_i], Vector3(bx, by + 4.8, tz + 6.7), Vector3(6.8, 4.8, 0.30), moonglass_mat, false)
			metrics["moonglass_bays"] += 1

	# Lower Xanadui Lakeshore Bench (z = -8..+125) & Waterfront Quays at +1,292.2 m
	add_lot.call("xanadu", "xa_shops", -46.0, 26.0, 0.0, 22.0, 18.0, 8.0)
	add_lot.call("xanadu", "xa_caravanserai", -118.0, 48.0, PI * 0.5, 24.0, 20.0, 9.0)
	add_lot.call("xanadu", "xa_monastery", 118.0, 32.0, -PI * 0.5, 24.0, 20.0, 11.0)
	add_lot.call("xanadu", "xa_harbour_quay", 0.0, 134.0, 0.0, 22.0, 12.0, 6.0, LAKE_Y + 2.2)
	add_lot.call("xanadu", "xa_ghat", 52.0, 134.0, 0.0, 18.0, 12.0, 6.0, LAKE_Y + 2.2)
	var xkeys := ["xa_rich_a", "xa_mid_a", "xa_mid_b", "xa_poor_a", "xa_shop_turk_b", "xa_house_turk_a"]
	for xi in range(16):
		var lx := -165.0 + float(xi % 8) * 46.0
		var lz := 66.0 + float(int(xi / 8)) * 38.0
		if absf(lx) < 24.0 and lz < 86.0:
			continue
		add_lot.call("xanadu", xkeys[xi % xkeys.size()], lx, lz, (xi % 2) * PI, 11.0, 10.0, 7.0)

	# Systemic venue (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 no. 1: Laitwal's customs lock-house on the Potch Line; its sim
	# place: lightwall/lw_sim.gd VENUE_PLACES). No lock-house piece exists: Xanadu's own customs house stands as the Great Potch
	# Line Fifth-Opal Royal Customs Assay Gate on the bench between the Great Potch adit and the town, where the opal comes down
	# the line, its front to the bench road; clear of every lot's real footprint, the headframe and the cliff terraces.
	add_lot.call("xanadu", "xa_customs_house", -128.0, -24.0, 0.0, 22.0, 18.0, 10.0)
	lots[lots.size() - 1]["id"] = "lw.venue.customs_lock_house"
	lots[lots.size() - 1]["venue"] = "customs_lock_house"

	host.call("place_multidir_kit_lots", kit_dirs, lots, "LaitwalTown")
	placed_lots = lots

	# 3. Great Potch Line Headframe & Ore Sorting Works (x = -152, z = -42)
	var mx := -152.0
	var mz := -42.0
	var my := float(host.call("height_at", mx, mz))
	var m_beam := mats["raw_beam"] as Material
	_add_pbr_box(wall_root, static_body, "PotchHeadframeL", Vector3(mx - 2.6, my + 4.5, mz), Vector3(0.45, 9.0, 0.45), m_beam)
	_add_pbr_box(wall_root, static_body, "PotchHeadframeR", Vector3(mx + 2.6, my + 4.5, mz), Vector3(0.45, 9.0, 0.45), m_beam)
	_add_pbr_box(wall_root, static_body, "PotchHeadframeTop", Vector3(mx, my + 9.0, mz), Vector3(6.2, 0.65, 1.4), m_brass)

	# 4. Gap-Free World-PBR Glazier Glassworks & Opal Fifth Assay Hall (x = 28, z = 28)
	var ibody := StaticBody3D.new()
	ibody.name = "LaitwalInteriorColliders"
	interiors_root.add_child(ibody)

	var hall_x := 28.0
	var hall_z := 28.0
	var hall_y := float(host.call("height_at", hall_x, hall_z)) + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "GlazierGlassworksAssayHall",
		"origin": Vector3(hall_x, hall_y, hall_z),
		"w": 20.0, "d": 14.0, "h": 5.8, "plinth_depth": 5.4,
		"cols_x": 5, "cols_z": 4,
		"back_wall": "north", "step_sides": ["south"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "slate_wall", "pillar_mat": "alabaster",
		"wall_mat": "slate_wall", "mural_mat": "moonglass", "beam_mat": "timber_beam",
		"soffit_mat": "ganch_plaster", "roof_mat": "celadon_roof", "trim_mat": "bronze_trim",
		"dado_mat": "teal_tile", "carpet_mat": "azure_cloth",
	}, mats)
	metrics["interiors"] += 1

	# Opal Fifth Assay Scale + Glassworks Props flush on floor
	host.call("place_runtime_glb", interiors_root, "res://data/xanadu/gihon_fifth_bullion_scale.glb",
		"OpalFifthAssayScale", Vector3(hall_x - 3.6, hall_y + 0.03, hall_z - 1.8), 0.2, 1.0, Vector3(2.2, 2.2, 1.8), ibody)
	var pkeys := ["xanadu_court_council_table", "dasri_qishr_brazier_hearth", "generic_trade_display", "generic_trade_bin"]
	var prop_recs := [
		{"key": "xanadu_court_council_table", "x": hall_x + 3.2, "y": hall_y + 0.03, "z": hall_z - 1.4, "ry": 0.0},
		{"key": "generic_trade_display", "x": hall_x + 6.4, "y": hall_y + 0.03, "z": hall_z + 2.0, "ry": -1.57},
		{"key": "generic_trade_bin", "x": hall_x - 6.8, "y": hall_y + 0.03, "z": hall_z + 2.4, "ry": 0.0},
		{"key": "dasri_qishr_brazier_hearth", "x": hall_x, "y": hall_y + 0.03, "z": hall_z + 3.6, "ry": 0.0},
	]
	metrics["props"] = int(host.call("place_catalog_props", interiors_root, prop_recs, pkeys, ibody))

	# Wire built Lāitwāl hero trailside benches + Opal Valley trade cargo crates inside Assay Hall & Great Potch Adit
	host.call("place_runtime_glb_node", interiors_root, "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"Laitwal_VeinRegisterAndMoonglassLamp", "AssayVeinRegister", Vector3(hall_x - 6.8, hall_y + 0.03, hall_z - 2.2), 0.35, 1.0, Vector3(2.0, 2.2, 1.6), ibody)
	host.call("place_runtime_glb_node", town_root, "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"Laitwal_WetDrillAndPotchTable", "GreatPotchDrillTable", Vector3(mx + 6.0, float(host.call("height_at", mx + 6.0, mz + 6.0)), mz + 6.0), 0.15, 1.0, Vector3(2.4, 1.8, 1.8), static_body)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/crown_flint_lens_case.glb",
		"AssayLensCase", Vector3(hall_x + 6.6, hall_y + 0.03, hall_z - 2.0), -0.3, 1.0, Vector3(1.0, 0.8, 0.8), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/north_rim_amber_strongbox.glb",
		"AssayOpalStrongbox", Vector3(hall_x - 2.0, hall_y + 0.03, hall_z + 2.8), 0.1, 1.0, Vector3(1.0, 0.8, 0.8), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/guild_tool_chest.glb",
		"AssayGlazierTools", Vector3(hall_x + 3.4, hall_y + 0.03, hall_z + 2.8), 0.0, 1.0, Vector3(1.0, 0.8, 0.8), ibody)

	# Moonglass annealing kiln and treadle lapidary wheel against the hall's north wall (ASSETS-NEEDED A, B)
	for st_v: Variant in [["lightwall_moonglass_kiln", Vector3(hall_x + 6.0, hall_y + 0.03, hall_z - 4.6)],
			["lightwall_lapidary_wheel", Vector3(hall_x, hall_y + 0.03, hall_z - 4.4)]]:
		var st_a: Array = st_v as Array
		var rig: Node3D = KratorHeroStationRig.make(str(st_a[0]), Transform3D(Basis.IDENTITY, st_a[1] as Vector3))
		if rig != null:
			interiors_root.add_child(rig)

	# Wire rigged mule pack-train hauling ore/goods along the Stair Foot bench road
	var lw_pts := PackedVector3Array([
		Vector3(-125.0, float(host.call("height_at", -125.0, 10.0)), 10.0),
		Vector3(-55.0, float(host.call("height_at", -55.0, 14.0)), 14.0),
		Vector3(12.0, float(host.call("height_at", 12.0, 14.0)), 14.0),
		Vector3(85.0, float(host.call("height_at", 85.0, 18.0)), 18.0),
	])
	host.call("add_caravan_train", "mule", 4, 4.8, lw_pts, 1.25)

	# 5. Sinter Lake Ferries (`KratorWatercraftSpline`)
	vessels.clear()
	var boats := [
		{"key": "lake_cargo_barge", "speed": 2.4, "pts": [Vector3(-120, LAKE_Y, 190), Vector3(-20, LAKE_Y, 210), Vector3(110, LAKE_Y, 230), Vector3(-40, LAKE_Y, 280)]},
		{"key": "lake_reed_skiff", "speed": 3.0, "pts": [Vector3(70, LAKE_Y, 175), Vector3(180, LAKE_Y, 240), Vector3(95, LAKE_Y, 330), Vector3(15, LAKE_Y, 220)]},
		{"key": "lake_sail_junk", "speed": 2.8, "pts": [Vector3(-220, LAKE_Y, 260), Vector3(-80, LAKE_Y, 360), Vector3(160, LAKE_Y, 340), Vector3(20, LAKE_Y, 240)]},
	]
	for b_v: Variant in boats:
		var bd: Dictionary = b_v
		var wc := WatercraftScript.new()
		wc.auto_step = false
		water_root.add_child(wc)
		wc.setup({
			"vessel": str(bd["key"]),
			"water_y": LAKE_Y,
			"cruise_mps": float(bd["speed"]),
			"closed": true,
			"waypoints": bd["pts"],
		})
		vessels.append(wc)
	metrics["watercraft_count"] = vessels.size()

	# 6. Opal Valley Slope Cypresses & Lotus Shore Shrubs
	var tree_pts := []
	for i in range(44):
		var tx := -240.0 + float(i % 11) * 48.0
		var tz := 10.0 + float(int(i / 11)) * 28.0
		if absf(tx - hall_x) < 18.0 and absf(tz - hall_z) < 16.0:
			continue
		var ty := float(host.call("height_at", tx, tz))
		if ty > LAKE_Y + 2.0 and ty < LAKE_Y + 120.0:
			tree_pts.append({"pos": Vector3(tx, ty - 0.1, tz), "scale": 0.9 + float(i % 3) * 0.28, "ry": float(i) * 1.3})
	host.call("build_simple_trees", tree_pts)


func update_dusk_glow(hour: float) -> void:
	if moonglass_mat == null:
		return
	var dusk_k := clampf(1.0 - absf(hour - 19.2) / 5.5, 0.25, 1.0)
	if hour >= 18.0 or hour <= 5.5:
		dusk_k = 1.65
	moonglass_mat.set_shader_parameter("glow_strength", 0.55 + dusk_k * 1.15)
