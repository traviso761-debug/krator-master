extends RefCounted
## Strongbow Cliff Arcology, Multi-Stop Girder Lifts, Derelict Rift-Line & Foot/Lip Town (`godot/strongbow/sb_arcology.gd`).
## Canonical `settlements/strongbow/PLAN.md` (`px 1001, 1596`, scarp dropping from +1,400 m lip
## down to +760 m foot plateau). Uses reusable `KratorCliffLift`, `KratorLineTrainSpline` (derelict),
## `XaPbrMaterials` + `XaInteriorBuilder`, and packed `xanadu.glb` / `xanadu-citadel.glb` kits.

const CliffLiftScript := preload("res://krator/cliff_lift.gd")
const LineTrainScript := preload("res://krator/line_train_spline.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")

const FOOT_Y := 760.0
const LIP_Y := 1400.0   # +640 m above foot terrace (strongbow.gd's own ground)
## the lip's height in this frame: LIP_Y on the scene's own ground; a host that seats this stand-in on another cliff sets sb_lip_y
## (the Xanadu sphere's mount did until 2026-12-22; it stands the full design up now, not this one: strongbow/sb_seat.gd)
var lip_y := LIP_Y

var lifts: Array = []
var primary_lift: Node3D = null
var derelict_train: Node3D = null
## every lot the builder laid (the town's venues among them: their "venue" id), for the sim's places and the tests
var placed_lots: Array = []
var metrics := {"lifts": 0, "spine_drums": 0, "interiors": 0, "props": 0}


func _add_pbr_box(parent: Node3D, body: StaticBody3D, nm: String, pos: Vector3, sz: Vector3, mat: Material, rot_z: float = 0.0, collide := true) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.z = rot_z
	parent.add_child(mi)
	if collide and body != null:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.FORWARD, rot_z), pos)
		body.add_child(cs)
	return mi


func _add_pbr_cyl(parent: Node3D, body: StaticBody3D, nm: String, pos: Vector3, rad: float, h: float, mat: Material, rot_z: float = 0.0) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = rad * 0.96
	cm.bottom_radius = rad
	cm.height = h
	cm.radial_segments = 16
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.z = rot_z
	parent.add_child(mi)
	if body != null:
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = rad
		cyl.height = h
		cs.shape = cyl
		cs.transform = Transform3D(Basis(Vector3.FORWARD, rot_z), pos)
		body.add_child(cs)
	return mi


func build(host: Node3D) -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var town_root: Node3D = host.get("town_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var static_body: StaticBody3D = host.get("static_body")
	if host.get("sb_lip_y") != null:
		lip_y = float(host.get("sb_lip_y"))

	var arco := Node3D.new()
	arco.name = "StrongbowArcology"
	town_root.add_child(arco)

	var m_anc := mats["ancient_white"] as Material
	var m_slate := mats["slate_wall"] as Material
	var m_ashlar := mats["ashlar_plinth"] as Material
	var m_brass := mats["bronze_trim"] as Material
	var m_gold := mats["gold_trim"] as Material
	var m_roof := mats["azure_roof"] as Material

	# 1. Ancients' Foot Podium & Spine of Stacked Drums rising solidly from +760 m floor toward scarp
	_add_pbr_box(arco, static_body, "FootPodium", Vector3(0.0, FOOT_Y - 1.5, -18.0), Vector3(76.0, 5.0, 58.0), m_ashlar)
	_add_pbr_box(arco, static_body, "TerminusRuinWallW", Vector3(-62.0, FOOT_Y + 4.5, 42.0), Vector3(6.0, 9.0, 34.0), m_slate)
	_add_pbr_box(arco, static_body, "TerminusRuinWallE", Vector3(-34.0, FOOT_Y + 4.5, 42.0), Vector3(6.0, 9.0, 34.0), m_slate)

	# Spine drums anchored squarely onto FootPodium and into cliff bedrock (0 overhang gap)
	var drum_levels := [
		{"y": FOOT_Y + 56.0, "r": 22.0, "h": 116.0, "z": -32.0},
		{"y": FOOT_Y + 138.0, "r": 18.0, "h": 92.0, "z": -48.0},
		{"y": FOOT_Y + 215.0, "r": 16.0, "h": 76.0, "z": -64.0},
		{"y": FOOT_Y + 320.0, "r": 14.0, "h": 140.0, "z": -80.0},
	]
	for dl: Dictionary in drum_levels:
		_add_pbr_cyl(arco, static_body, "SpineDrum_%d" % metrics["spine_drums"],
			Vector3(0.0, float(dl["y"]), float(dl["z"])), float(dl["r"]), float(dl["h"]), m_anc)
		metrics["spine_drums"] += 1

	# Terrace Cantilevered Decks (T1 = +109.6 m, T2 = +171.6 m, T3 = +231.6 m above FOOT_Y)
	var t_elevs: Array[float] = [109.6, 171.6, 231.6]
	for ti: int in range(3):
		var rel_y: float = t_elevs[ti]
		var tw := 52.0 - float(ti) * 4.0
		var tz := -38.0 - float(ti) * 8.0
		_add_pbr_box(arco, static_body, "Terrace_T%d" % (ti + 1),
			Vector3(10.0, FOOT_Y + rel_y - 1.2, tz), Vector3(tw, 2.4, 34.0), m_anc)
		_add_pbr_box(arco, static_body, "TerraceRim_T%d" % (ti + 1),
			Vector3(10.0, FOOT_Y + rel_y + 0.55, tz + 16.5), Vector3(tw, 1.1, 0.5), m_brass)

	# The Nock Deck (+520 m above foot = 1,280 m) & Leaning Order Tower rising above (+498..+700 rel)
	var nock_y := FOOT_Y + 520.0
	_add_pbr_box(arco, static_body, "NockDeck", Vector3(-78.0, nock_y - 1.5, -18.0), Vector3(62.0, 3.0, 36.0), m_anc)
	_add_pbr_box(arco, static_body, "NockBalloonPad", Vector3(-62.0, nock_y + 0.2, -16.0), Vector3(24.0, 0.4, 24.0), m_gold)
	# Moored signal balloon on the pad (ASSETS-NEEDED A: godot/tools/build_xanadu_frontier_assets.py)
	var balloon: Node3D = KratorHeroStationRig.make("strongbow_nock_balloon_rig",
		Transform3D(Basis(Vector3.UP, 0.4), Vector3(-62.0, nock_y + 0.4, -16.0)))
	if balloon != null:
		arco.add_child(balloon)
	_add_pbr_cyl(arco, static_body, "LeaningOrderTower", Vector3(-52.0, nock_y + 92.0, -34.0), 11.5, 195.0, m_anc, 0.065)
	_add_pbr_cyl(arco, static_body, "TowerCrown", Vector3(-64.0, nock_y + 194.0, -34.0), 12.8, 12.0, m_roof, 0.065)

	# Upper Rim Gallery & Road Bridge on the +1,400 m Scarp Lip (z = -240)
	_add_pbr_box(arco, static_body, "ScarpLipGallery", Vector3(-55.0, lip_y - 1.2, -210.0), Vector3(130.0, 3.2, 32.0), m_ashlar)
	# Fallen Lower Hull salvage fragments in scree west of plaza
	_add_pbr_box(arco, static_body, "FallenHull_A", Vector3(-135.0, FOOT_Y + 4.0, -18.0), Vector3(26.0, 11.0, 14.0), m_anc, 0.24)
	_add_pbr_box(arco, static_body, "FallenHull_B", Vector3(-156.0, FOOT_Y + 2.5, 12.0), Vector3(22.0, 8.0, 12.0), m_brass, -0.18)

	# 2. Live Multi-Stop Cliff-Lifts seeded from res://data/strongbow/lifts.json
	var lift_specs: Array = []
	var ldoc: Variant = KData.read_json("res://data/strongbow/lifts.json")
	if ldoc is Dictionary and (ldoc as Dictionary).get("lifts") is Array:
		lift_specs = (ldoc as Dictionary)["lifts"] as Array

	# Place the 3 main scenic lifts (L1 Foot->T1, L2a+L2b T1->T2->T3, W1 T3->Upper Wall + W2->Nock/Lip)
	var placed_offsets := {
		"L1": Vector3(0.0, FOOT_Y, -6.0),
		"L2a+L2b": Vector3(32.0, FOOT_Y, -34.0),
		"W1": Vector3(-78.0, FOOT_Y, -12.0),
	}
	for ls_v: Variant in lift_specs:
		var ls: Dictionary = ls_v
		var lid := str(ls.get("id", ""))
		if not placed_offsets.has(lid):
			continue
		var base_p: Vector3 = placed_offsets[lid]
		var stops_cfg: Array = []
		for st_v: Variant in (ls.get("stops", []) as Array):
			var sd: Dictionary = st_v
			var sy := float(sd.get("y", 0.0))
			if lid == "L1" and sy < 1.0:
				sy = 0.25
			stops_cfg.append({"y": sy, "label": str(sd.get("gate", lid))})
		var lift := CliffLiftScript.new()
		lift.name = "CliffLift_%s" % lid.replace("+", "_")
		lift.position = Vector3(base_p.x, FOOT_Y, base_p.z)
		arco.add_child(lift)
		lift.setup({
			"id": lid,
			"stops": stops_cfg,
			"deck_size": Vector3(7.0, 0.36, 6.0),
			"speed_mps": 16.0,
			"dwell_s": 3.0,
			"initial_dwell_s": 0.4,
			"gate_side": 1,
		}, mats)
		lifts.append(lift)
		if lid == "L1":
			primary_lift = lift
		metrics["lifts"] += 1

	# 3. Abandoned Rift-Line Terminus Bay (`state = "derelict"`) coming in from south upland road
	derelict_train = LineTrainScript.new()
	derelict_train.name = "AbandonedRiftLine"
	derelict_train.auto_step = false
	arco.add_child(derelict_train)
	derelict_train.setup({
		"state": "derelict",
		"closed": false,
		"build_track": true,
		"car_count": 2,
		"start_dist_m": 92.0,
		"waypoints": [
			Vector3(-48.0, FOOT_Y + 0.45, 220.0),
			Vector3(-48.0, FOOT_Y + 0.45, 130.0),
			Vector3(-48.0, FOOT_Y + 0.45, 58.0),
		],
		"stations": [{"dist_m": 92.0, "dwell_s": 999.0, "name": "Foot Terminus"}],
	})

	# 4. Xanadu Town at the Foot & Customs Fort on the +1,400 m Scarp Lip
	var lots: Array = []
	var kit_dirs := {
		"xanadu": "res://data/erewhon/kits",
		"xanadu-citadel": "res://data/xanadu-marches/kits",
	}
	var add_lot := func(kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
		var hy := float(host.call("height_at", x, z)) - 0.1
		lots.append({
			"id": "sb.lot.%d" % lots.size(),
			"kit": kit, "key": key, "v": 0, "x": x, "y": hy, "z": z, "ry": ry, "w": w, "d": d, "h": h,
		})

	# Radial bazaar & foot town rings in front of the Spine podium (z = +55..+190)
	add_lot.call("xanadu", "xa_caravanserai", 56.0, 96.0, -PI * 0.5, 24.0, 20.0, 9.0)
	add_lot.call("xanadu", "xa_shops", -4.0, 128.0, 0.0, 22.0, 18.0, 8.0)
	add_lot.call("xanadu", "xa_palace_gate", 0.0, 185.0, PI, 16.0, 8.0, 11.0)
	var foot_keys := ["xa_mid_a", "xa_mid_b", "xa_poor_a", "xa_poor_b", "xa_shop_turk_b", "xa_house_turk_a"]
	for ri in range(14):
		var ang := -0.85 * PI + float(ri) * (1.70 * PI / 13.0)
		var rad := 82.0 + float(ri % 2) * 34.0
		var lx := cos(ang) * rad
		var lz := 92.0 + sin(ang) * rad * 0.72
		if lz < 32.0 or absf(lx + 48.0) < 18.0:
			continue
		add_lot.call("xanadu", foot_keys[ri % foot_keys.size()], lx, lz, -ang + PI * 0.5, 11.0, 10.0, 7.0)

	# Upper Scarp Lip Customs Post & Caravan Yard (z = -245, y = 1400 m)
	add_lot.call("xanadu-citadel", "xa_fort_watch", -25.0, -250.0, 0.0, 18.0, 18.0, 12.0)
	add_lot.call("xanadu-citadel", "xa_fort_gate", 18.0, -242.0, 0.0, 14.0, 10.0, 10.0)
	add_lot.call("xanadu-citadel", "xa_slate_wall", -68.0, -244.0, 0.0, 18.0, 4.0, 7.0)
	add_lot.call("xanadu-citadel", "xa_slate_wall", 60.0, -244.0, 0.0, 18.0, 4.0, 7.0)
	# Systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3; their sim places: strongbow/sb_sim.gd VENUE_PLACES). The
	# Lip fort above is the Lift-Head customshouse; new: the Two Horns Muster Court (Mercenary Bourse #6,
	# core/region/MERCENARIES-SCOPE.md 3 no. 6, shared with Qiblai) on the foot bazaar, its front to the caravanserai and the
	# shops (the Highlands pack's free-company tolbooth bourse, res://data/kits, drawn in its own batch; no Xanadu bourse piece);
	# clear of every lot's real footprint and of the yak road by >= 10 m, on the flat foot.
	for L_v: Variant in lots:
		if str((L_v as Dictionary)["key"]) == "xa_fort_watch":
			(L_v as Dictionary)["venue"] = "lift_head_customs"
	add_lot.call("highlands-rustic", "hl_rus_mercenary_bourse", 40.0, 146.0, PI, 19.0, 16.0, 23.0)
	var bourse: Dictionary = lots.pop_back()
	bourse["id"] = "sb.venue.mercenary_bourse"
	bourse["venue"] = "mercenary_bourse"

	host.call("place_multidir_kit_lots", kit_dirs, lots, "StrongbowTown")
	host.call("place_multidir_kit_lots", {"highlands-rustic": "res://data/kits"}, [bourse], "StrongbowVenues")
	placed_lots = lots + [bourse]

	# 5. Gap-Free World-PBR Interiors (Grand Arcology Lobby + Lip Customs Hall)
	var ibody := StaticBody3D.new()
	ibody.name = "StrongbowInteriorColliders"
	interiors_root.add_child(ibody)

	# Foot Grand Arcology Lobby directly facing Lift L1 boarding apron (z = +26)
	var lobby_y := FOOT_Y + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "ArcologyGrandLobby",
		"origin": Vector3(0.0, lobby_y, 28.0),
		"w": 24.0, "d": 16.0, "h": 6.8, "plinth_depth": 4.8,
		"cols_x": 5, "cols_z": 4,
		"back_wall": "west", "step_sides": ["south", "north"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "ashlar_plinth", "pillar_mat": "ancient_white",
		"wall_mat": "marble_wall", "mural_mat": "temple_mural", "beam_mat": "bronze_trim",
		"soffit_mat": "ganch_plaster", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "teal_tile", "carpet_mat": "crimson_carpet",
	}, mats)
	metrics["interiors"] += 1

	# Upper Scarp Lip Customs & Lift Dispatch Hall (y = 1400.42, z = -275)
	var lip_hall_y := lip_y + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "ScarpLipCustomsHall",
		"origin": Vector3(0.0, lip_hall_y, -276.0),
		"w": 16.0, "d": 12.0, "h": 5.0, "plinth_depth": 5.2,
		"cols_x": 4, "cols_z": 3,
		"back_wall": "north", "step_sides": ["south"], "side_wainscot": true, "roof_tiers": 1,
		"floor_mat": "flagstone", "plinth_mat": "slate_wall", "pillar_mat": "sandstone_ashlar",
		"wall_mat": "slate_wall", "mural_mat": "yeseria_trim", "beam_mat": "raw_beam",
		"soffit_mat": "timber_beam", "roof_mat": "celadon_roof", "trim_mat": "bronze_trim",
		"dado_mat": "sandstone_ashlar",
	}, mats)
	metrics["interiors"] += 1

	# Place catalog props inside Lobby & Customs Hall
	var pkeys := [
		"xanadu_court_council_table", "xanadu_court_great_wheel", "dasri_qishr_brazier_hearth",
		"generic_trade_display", "generic_trade_barrel", "generic_trade_bin",
	]
	var prop_recs := [
		{"key": "xanadu_court_council_table", "x": -3.2, "y": lobby_y + 0.03, "z": 28.0, "ry": 0.0},
		{"key": "xanadu_court_great_wheel", "x": -7.8, "y": lobby_y + 0.03, "z": 24.5, "ry": 0.4},
		{"key": "dasri_qishr_brazier_hearth", "x": 6.5, "y": lobby_y + 0.03, "z": 24.5, "ry": 0.0},
		{"key": "generic_trade_display", "x": 7.4, "y": lobby_y + 0.03, "z": 31.2, "ry": -1.57},
		{"key": "generic_trade_barrel", "x": -4.6, "y": lip_hall_y + 0.03, "z": -277.0, "ry": 0.3},
		{"key": "generic_trade_bin", "x": 4.2, "y": lip_hall_y + 0.03, "z": -278.0, "ry": 0.0},
		{"key": "xanadu_court_council_table", "x": 0.0, "y": lip_hall_y + 0.03, "z": -275.5, "ry": 0.0},
	]
	metrics["props"] = int(host.call("place_catalog_props", interiors_root, prop_recs, pkeys, ibody))
	host.call("place_runtime_glb", interiors_root, "res://data/xanadu/gihon_fifth_bullion_scale.glb",
		"LipTollScale", Vector3(4.5, lip_hall_y + 0.03, -273.5), 0.0, 1.0, Vector3(2.0, 2.0, 1.6), ibody)

	# Wire existing Oidong courier relay stele & regional trade cargo props
	host.call("place_runtime_glb_node", town_root, "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"Oidong_CourierRelayStele", "LipCourierRelayStele", Vector3(-16.0, lip_y, -258.0), 0.25, 1.0, Vector3(1.8, 2.8, 1.8), static_body)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/ancient_salvage_crate.glb",
		"LobbySalvageCrate", Vector3(-7.6, lobby_y + 0.03, 30.8), 0.3, 1.0, Vector3(1.1, 0.9, 1.0), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/container_slatted_crate.glb",
		"LobbySlattedCrate", Vector3(7.4, lobby_y + 0.03, 25.4), -0.2, 1.0, Vector3(1.0, 0.9, 1.0), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/spiced_arrack_keg.glb",
		"LipArrackKeg", Vector3(-4.6, lip_hall_y + 0.03, -273.5), 0.4, 1.0, Vector3(0.8, 0.9, 0.8), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/birch_tar_cask.glb",
		"LipTarCask", Vector3(-3.4, lip_hall_y + 0.03, -273.5), -0.2, 1.0, Vector3(0.8, 0.9, 0.8), ibody)

	# Wire rigged yak & mule pack-train along Foot Plaza -> Caravanserai road
	var sb_pts := PackedVector3Array([
		Vector3(-90.0, FOOT_Y, 152.0),
		Vector3(-25.0, FOOT_Y, 108.0),
		Vector3(38.0, FOOT_Y, 96.0),
		Vector3(88.0, FOOT_Y, 138.0),
	])
	host.call("add_caravan_train", "yak", 3, 5.2, sb_pts, 1.15, ["Slot_Tack_Oidong"])

	# Trees scattered on lower foot amphitheatre and lip rim
	var tree_pts := []
	for ti in range(48):
		var a := float(ti) * 2.39996
		var r := 125.0 + float(ti % 9) * 22.0
		var tx := cos(a) * r
		var tz := 85.0 + sin(a) * r
		var ty := float(host.call("height_at", tx, tz))
		if ty < FOOT_Y + 45.0:
			tree_pts.append({"pos": Vector3(tx, ty - 0.1, tz), "scale": 0.9 + float(ti % 3) * 0.25, "ry": a})
	host.call("build_simple_trees", tree_pts)
