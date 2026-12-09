extends "res://xanadu/xa_scene_base.gd"
## Kōlḍ-Lōḍ, the Cold Lode — the Sultanate's gold mines (`res://koldlod.tscn`; settlements/xanadu/WORKS-PLAN.md section 1,
## settlements/xanadu/GOLD-PROPS-SCOPE.md, the owner's answer 4, 2026-12-07). `smgxtultfq`, px 911,1665, ~4,800 m, high
## tundra above the tree line: one work camp of 950 (`koldlod_miner`) laid as two camps on the one record:
##   - the adit camp (500) on the lode's outcrop: three adits with their `xa_mine_head`, the drainage adit with the
##     ventilation bellows and the rag-and-chain pump, the horse whim over the winze, the ore shed, the tally house, the
##     searching house, the bunkhouses and the cookhouse in the outcrop's lee, the miners' shrine;
##   - the mill camp (450) down the valley at the stream: the stamp mill (its wheel on the stream), the ore yard with the
##     stamp battery and the arrastra, the smithy, the stores, the muleteers' corral, the overseer's house and the Golden
##     Tears' watch; below it the stream washes the tailings through the placer sluice, the rocker and the long tom.
## The camps stand 0.95 km apart on the ore road (the plan's 2-3 km brought in: koldlod/kl_layout.gd says why). The ore
## train (koldlod/kl_ore_train.gd) carries the sealed concentrate north toward Strongwall.

const KlLayout := preload("res://koldlod/kl_layout.gd")
const KlProps := preload("res://koldlod/kl_props.gd")
const KlOreTrain := preload("res://koldlod/kl_ore_train.gd")
const KlFineGround := preload("res://koldlod/kl_fine_ground.gd")

const KIT_DIRS := {
	"xanadu": "res://data/koldlod/kits",
	"xanadu-citadel": "res://data/xanadu-marches/kits",
}
## the mine and mill furniture from the catalog (kits/catalog's xanadu_mine_* and xanadu_mill_*); each row falls back to a
## generic catalog piece when its key is not in the pack. Hut rows are [key, fallback, local x, local z, ry]: x across, z from
## the back wall (-) to the door (+); a piece faces +z
const HUT_FURNITURE := {
	"TallyHouse": [["xanadu_mine_tally_scale_bench", "generic_trade_display", 0.0, -1.82, 0.0],
		["xanadu_mine_lamp_niche_shelf", "generic_trade_bin", -2.3, -2.1, 0.0],
		["xanadu_mine_tool_rack", "", -2.7, 0.5, PI * 0.5], ["generic_trade_barrel", "", 2.3, 0.6, 0.0]],
	"SearchingHouse": [["xanadu_mine_searching_booth", "generic_trade_bin", 0.0, -1.45, 0.0],
		["xanadu_mill_sample_shelf", "", 2.25, -0.3, -PI * 0.5], ["generic_trade_barrel", "", -1.9, 0.9, 0.0]],
}
## outdoor pieces, [key, x, z, ry] on the pads: the ore offering by the drainage adit, the mill's ore bin and screen in the
## ore yard, the blanket strakes below the battery (the gold caught on blankets, no mercury)
const YARD_FURNITURE := [
	["xanadu_mine_shrine_ore_offering", 31.0, 579.0, PI],
	["xanadu_mill_ore_bin_chute", 64.0, -487.0, 0.0],
	["xanadu_mill_screen_rack", 64.0, -497.0, PI * 0.5],
	["xanadu_mill_blanket_strakes", 83.0, -474.0, PI * 0.5],
]

var layout: KlLayout = null
var props: KlProps = null
var fine: KlFineGround = null          # the fine ground along the stream and at the cuts (koldlod/kl_fine_ground.gd)
var mine_hills_hidden := 0             # the kit's mine-head hill blocks not drawn (the terrain's scarp is the rock)
var ore_train: Node3D = null
var lots: Array = []
var huts: Dictionary = {}
var stations: Dictionary = {}          # id -> Node3D (placed)
var stations_missing: Array = []       # ids whose GLB or spec does not exist yet
var hut_pieces := 0
var drain_mouth := Vector3.ZERO
var launder_pts: Array = []            # [x, z, level] intake to the wheel's flume
var launder: Dictionary = {}
var tailrace_pts: Array = []


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(911.0, 1665.0), 0.56, 10.4, 300.0)
	_setup_player_and_camera()
	# at 4,700-4,850 m the default 1 mm margin is below float32's step on the heightmap's contacts: the capsule wedges on a
	# crease of the ground and stops (seen in tests/koldlod_test.gd's walk); 2 cm walks it
	walker.safe_margin = 0.02

	layout = KlLayout.new()
	layout.call("build_pads")
	build_heightfield_terrain(KlLayout.GRID_N, KlLayout.CELL, Callable(layout, "height"), "riftrim", -99999.0, {
		"verdure": 0.22,
		"desert_variety": 0.30,
		"slope_soft": 2.6,
		"ground_tint": Vector3(0.74, 0.72, 0.68),
	})
	props = KlProps.new(self, layout)
	# the stream's channel and the cuts drawn fine (the rest of the valley on its 8 m cells)
	var tmi := terrain_root.get_node("TerrainMesh") as MeshInstance3D
	fine = KlFineGround.new(self, layout)
	var fs: Dictionary = fine.build(terrain_root, tmi, tmi.material_override, props.mats["crag"])
	stats["fine_cells"] = int(fs["cells"])
	stats["fine_tris"] = int(fs["tris"])
	stats["crag_cells"] = props.crag_overlay(terrain_root)
	stats["far_cells"] = props.far_ring(terrain_root, (terrain_root.get_node("TerrainMesh") as MeshInstance3D).material_override)

	_build_water_and_roads()
	_build_camps()
	_build_scatter()
	place_stations()
	_build_ore_train()
	_spawn_crowd()

	var ad: Vector2 = KlLayout.ADIT_CAMP
	var ml: Vector2 = KlLayout.MILL_CAMP
	var pois := [
		{"label": "Adit Camp: the Ore Shed & Adits (walk)", "walk": true, "walk_pos": Vector3(-120.0, 0.0, 512.0), "yaw_deg": 180.0},
		{"label": "Drainage Adit: Bellows & Pump (walk)", "walk": true, "walk_pos": Vector3(49.0, 0.0, 570.0), "yaw_deg": 180.0},
		{"label": "Mill Camp Lane (walk)", "walk": true, "walk_pos": Vector3(42.0, 0.0, -400.0), "yaw_deg": 180.0},
		{"label": "Stamp Mill & Ore Yard (walk)", "walk": true, "walk_pos": Vector3(46.0, 0.0, -470.0), "yaw_deg": -90.0},
		{"label": "Placer Sluice on the Stream (walk)", "walk": true, "walk_pos": Vector3(96.0, 0.0, -618.0), "yaw_deg": 160.0},
		{"label": "Adit Camp Overview", "eye": Vector3(ad.x + 90.0, height_at(ad.x, ad.y) + 70.0, ad.y - 170.0), "target": Vector3(ad.x, height_at(ad.x, ad.y) + 6.0, ad.y + 40.0)},
		{"label": "Mill Camp Overview", "eye": Vector3(ml.x + 170.0, height_at(ml.x, ml.y) + 60.0, ml.y - 120.0), "target": Vector3(ml.x + 40.0, height_at(ml.x, ml.y), ml.y)},
		{"label": "The Valley from the Cirque", "eye": Vector3(140.0, height_at(140.0, 900.0) + 60.0, 900.0), "target": Vector3(40.0, height_at(40.0, -200.0), -200.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(42.0, -400.0), 180.0)


## the drawn ground: the fine patch's where it has one (the stream, the cuts), else the heightfield's
func height_at(x: float, z: float) -> float:
	if fine != null:
		var h := fine.height(x, z)
		if not is_nan(h):
			return h
	return super.height_at(x, z)


func _build_water_and_roads() -> void:
	var line: Array = layout.call("stream_line", 6.0)
	stats["stream_m"] = float(props.call("stream", water_root, line, 7.8))
	# the stamp mill's head race (a launder on trestles from upstream onto its overshot wheel) and its tail race back
	launder_pts = layout.call("launder_line", line)
	launder = props.call("launder", town_root, water_root, launder_pts)
	tailrace_pts = props.call("tailrace", water_root, layout.call("tailrace_line", line))
	var tc: Vector2 = KlLayout.tarn_centre()
	var level := float(layout.call("raw_h", tc.x + 60.0, tc.y)) - 3.4
	level = minf(level, height_at(tc.x, tc.y) + 3.2)
	props.call("tarn", water_root, tc, 34.0, level)
	var road: PackedVector3Array = layout.call("road_points", KlLayout.ROAD, 4.0)
	stats["road_m"] = float(props.call("ground_ribbon", terrain_root, "OreRoad", road, 3.6, "road"))
	var spur: PackedVector3Array = layout.call("road_points", KlLayout.ADIT_SPUR, 4.0)
	stats["road_m"] = float(stats["road_m"]) + float(props.call("ground_ribbon", terrain_root, "AditSpur", spur, 2.6, "road"))


func _build_camps() -> void:
	lots = layout.call("kit_lots")
	place_multidir_kit_lots(KIT_DIRS, lots, "KoldLod")
	_dress_mine_heads()
	# the native huts and their furniture (the catalog's mine pieces when they exist, a generic piece until then)
	var have: Dictionary = _catalog_keys()
	var recs: Array = []
	var keys := {}
	for h_v: Variant in KlLayout.HUTS:
		var h: Array = h_v
		var hr: Dictionary = props.call("hut", town_root, str(h[0]), float(h[1]), float(h[2]), float(h[3]), float(h[4]), float(h[5]))
		huts[str(h[0])] = hr
		for f_v: Variant in (HUT_FURNITURE.get(str(h[0]), []) as Array):
			var f: Array = f_v
			var k := str(f[0]) if have.has(str(f[0])) else str(f[1])
			if k == "" or not have.has(k):
				continue
			var b: Basis = hr["basis"]
			var p: Vector3 = (hr["origin"] as Vector3) + b * Vector3(float(f[2]), 0.0, float(f[3]))
			recs.append({"key": k, "x": p.x, "y": float(hr["floor_y"]) + 0.01, "z": p.z, "ry": float(h[3]) + float(f[4])})
			keys[k] = true
	for f_v: Variant in YARD_FURNITURE:
		var f: Array = f_v
		if not have.has(str(f[0])):
			continue
		recs.append({"key": str(f[0]), "x": float(f[1]), "y": height_at(float(f[1]), float(f[2])), "z": float(f[2]), "ry": float(f[3])})
		keys[str(f[0])] = true
	if not recs.is_empty():
		hut_pieces = place_catalog_props(interiors_root, recs, keys.keys())
	drain_mouth = props.call("drain_adit", town_root, KlLayout.DRAIN_ADIT.x, KlLayout.DRAIN_ADIT.z)


## the adits cut into the scarp: the kit's mine head carries a hill behind its adit (a boxy rock block, local z -4 to -10,
## 9.4 m tall) for a flat site; here its pad stops at the adit's face and the outcrop's own rock rises from it
## (kl_layout CUT_BACK_AT), so the block is not drawn. The mouth gets a dark heading driven back into the rock, and the
## prayer-flag line, which the kit ties to the block's top, a pole of its own at the face's foot
func _dress_mine_heads() -> void:
	for n: Node in town_root.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := n as MultiMeshInstance3D
		if not str(mmi.get_meta("krator_proto", "")).contains("xa_mine_head") or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var bb := mmi.multimesh.mesh.get_aabb()
		if bb.end.z < -3.5 and bb.size.y > 8.0 and bb.size.x > 15.0:
			mmi.visible = false
			mine_hills_hidden += 1
	for L_v: Variant in lots:
		var Lr: Dictionary = L_v
		if str(Lr["key"]) != "xa_mine_head":
			continue
		var b := Basis(Vector3.UP, float(Lr["ry"]))
		var o := Vector3(float(Lr["x"]), float(Lr["y"]), float(Lr["z"]))
		var root := Node3D.new()
		root.name = "AditHeading_" + str(Lr["role"])
		town_root.add_child(root)
		# the heading: dark, 2 m wide and 2.3 m high like the kit's mouth, 3 m back into the rock
		var hd := MeshInstance3D.new()
		hd.name = "Heading"
		var bm := BoxMesh.new()
		bm.size = Vector3(2.0, 2.3, 3.0)
		hd.mesh = bm
		hd.material_override = props.mats["adit_dark"]
		hd.transform = Transform3D(b, o + b * Vector3(-2.0, 1.15, -4.0 - 1.5))
		root.add_child(hd)
		# the flag line's far end (local 1.6, 7.0, -4.1): a pole at the face's foot
		var pole := MeshInstance3D.new()
		pole.name = "FlagPole"
		var cm := CylinderMesh.new()
		cm.top_radius = 0.06
		cm.bottom_radius = 0.08
		cm.height = 7.4
		cm.radial_segments = 8
		pole.mesh = cm
		pole.material_override = props.mats["beam"]
		pole.transform = Transform3D(b, o + b * Vector3(1.6, 3.55, -4.0))
		root.add_child(pole)


func _catalog_keys() -> Dictionary:
	var out := {}
	var p := "res://data/vehicles/catalog-props.glb.json"
	if not FileAccess.file_exists(p):
		return out
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if j is Dictionary:
		for k_v: Variant in ((j as Dictionary).get("prototypes", {}) as Dictionary).keys():
			out[str(k_v).split("#")[0]] = true
	return out


## tailings and spoil, the lode's reef, boulders, snow in the lee, dung-cake stacks: each placed by (world, index, salt)
func _build_scatter() -> void:
	var sc := Node3D.new()
	sc.name = "Scatter"
	town_root.add_child(sc)
	# the mill's tailings along the stream's west bank between the mill and the sluice (washed below), pale crushed quartz
	var tails := [[100.0, -467.0, 6.5, 5.0, 2.4], [100.0, -522.0, 9.0, 7.0, 3.2], [102.0, -574.0, 8.0, 7.0, 2.8], [94.0, -602.0, 6.0, 5.0, 2.0]]
	for i in range(tails.size()):
		var t: Array = tails[i]
		props.call("heap", sc, "Tailings_%d" % i, t[0], t[1], t[2], t[3], t[4], "tailings", 300 + i, 0.3 * float(i))
	# the adits' spoil tipped west of the adits and below the outcrop's west end; the ore heaps by the ore shed
	var spoil := [[-262.0, 566.0, 14.0, 10.0, 5.0], [-250.0, 528.0, 10.0, 8.0, 3.4], [-168.0, 556.0, 6.0, 5.0, 2.2], [-74.0, 566.0, 6.0, 5.0, 2.0]]
	for i in range(spoil.size()):
		var s: Array = spoil[i]
		props.call("heap", sc, "Spoil_%d" % i, s[0], s[1], s[2], s[3], s[4], "spoil", 400 + i, 0.5 * float(i))
	for i in range(3):
		props.call("heap", sc, "OreHeap_%d" % i, -150.0 + 30.0 * float(i), 522.0, 3.2, 2.4, 1.3, "gossan", 450 + i)
	# the mill's ore yard: the ore come down from the adits, heaped for the battery
	props.call("heap", sc, "YardOre_0", 60.0, -446.0, 4.0, 3.0, 1.6, "gossan", 460)
	props.call("heap", sc, "YardOre_1", 84.0, -488.0, 3.0, 2.6, 1.3, "gossan", 461)
	# the lode's reef: white quartz stones along the outcrop's crest
	for i in range(18):
		var x := -330.0 + 21.0 * float(i) + 8.0 * KlLayout.hash01(i, 71)
		var z := KlLayout.scarp_z(x) + 28.0 + 6.0 * KlLayout.hash01(i, 72)
		props.call("heap", sc, "Reef_%d" % i, x, z, 2.0 + 2.5 * KlLayout.hash01(i, 73), 1.4 + KlLayout.hash01(i, 74), 1.2 + 1.6 * KlLayout.hash01(i, 75), "quartz", 500 + i, KlLayout.hash01(i, 76) * TAU)
		props.stats["reef_stones"] = int(props.stats["reef_stones"]) + 1
	# frost-shattered boulders over the tundra, clear of the camps, the road and the stream
	var nb := 0
	for i in range(220):
		if nb >= 60:
			break
		var x := -700.0 + 1400.0 * KlLayout.hash01(i, 81)
		var z := -1000.0 + 1900.0 * KlLayout.hash01(i, 82)
		if not bool(layout.call("clear_ground", x, z, 8.0, 8.0)):
			continue
		var r := 0.8 + 2.2 * pow(KlLayout.hash01(i, 83), 2.0)
		props.call("heap", sc, "Boulder_%d" % nb, x, z, r, r * (0.7 + 0.4 * KlLayout.hash01(i, 84)), r * 0.9, "spoil", 600 + i, KlLayout.hash01(i, 85) * TAU)
		nb += 1
	props.stats["boulders"] = nb
	# snow: in the outcrop's lee and the hollows, and frost at each adit mouth
	var ns := 0
	for i in range(400):
		if ns >= 46:
			break
		var x := -650.0 + 1300.0 * KlLayout.hash01(i, 91)
		var z := -900.0 + 1700.0 * KlLayout.hash01(i, 92)
		if not bool(layout.call("clear_ground", x, z, 3.0, 4.0)):
			continue
		# snow lies on the gentler ground only (a patch on a steep face would stand off it)
		var sl := absf(height_at(x + 4.0, z) - height_at(x - 4.0, z)) + absf(height_at(x, z + 4.0) - height_at(x, z - 4.0))
		if sl > 3.2:
			continue
		# more snow high up and on the cold (north) faces of the outcrop and the walls
		var keep := 0.25 + 0.6 * smoothstep(4700.0, 4900.0, height_at(x, z))
		if KlLayout.hash01(i, 93) > keep:
			continue
		props.call("snow_patch", sc, "Snow_%d" % ns, x, z, 7.0 + 12.0 * KlLayout.hash01(i, 94), 900 + i, "snow" if i % 3 else "drift")
		ns += 1
	for L_v: Variant in lots:
		var Lr: Dictionary = L_v
		if str(Lr["key"]) == "xa_mine_head":
			# at the foot of the face beside the mouth (the kit's adit at local x -2, its face at local z -4), clear of the rails
			var fp := Vector3(float(Lr["x"]), 0.0, float(Lr["z"])) + Basis(Vector3.UP, float(Lr["ry"])) * Vector3(-5.6, 0.0, -2.4)
			props.call("snow_patch", sc, "AditFrost_" + str(Lr["role"]), fp.x, fp.z, 2.2, 950 + int(float(Lr["x"])), "drift")
	# dung-cake stacks against the bunkhouses' and the cookhouses' gable ends
	var nd := 0
	for L_v: Variant in lots:
		var Lr: Dictionary = L_v
		if str(Lr["role"]) not in ["bunkhouse", "cookhouse"]:
			continue
		var b := Basis(Vector3.UP, float(Lr["ry"]))
		var p := Vector3(float(Lr["x"]), 0.0, float(Lr["z"])) + b * Vector3(float(Lr["w"]) * 0.5 + 1.4, 0.0, 1.5)
		props.call("dung_stack", sc, "DungStack_%d" % nd, p.x, p.z, float(Lr["ry"]), 1.0, 2.6, 1.3)
		nd += 1


## the gold works' stations (godot/data/stations/xanadu_gold/): each placed when its GLB and its STATION_SPECS entry exist
func place_stations() -> void:
	stations_missing.clear()
	for id: String in KlLayout.STATIONS:
		if stations.has(id):
			continue
		var s: Array = KlLayout.STATIONS[id]
		var spec: Dictionary = KratorHeroStationRig.STATION_SPECS.get(id, {}) as Dictionary
		if spec.is_empty() or not FileAccess.file_exists(str(spec.get("glb_path", ""))):
			stations_missing.append(id)
			continue
		var x := float(s[0])
		var z := float(s[1])
		var rig: Node3D = KratorHeroStationRig.make(id, Transform3D(Basis(Vector3.UP, float(s[2])), Vector3(x, height_at(x, z) - 0.02, z)))
		if rig == null or rig.get_child_count() == 0:
			if rig != null:
				rig.free()
			stations_missing.append(id)
			continue
		town_root.add_child(rig)
		stations[id] = rig
	stats["stations"] = stations.size()


func _build_ore_train() -> void:
	# from the mill camp's lane north out of the valley toward Strongwall
	var line: Array = []
	for p_v: Variant in KlLayout.ROAD:
		var p: Vector2 = p_v
		if p.y <= -430.0:
			line.append(p)
	var pts: PackedVector3Array = layout.call("road_points", line, 4.0)
	ore_train = KlOreTrain.new()
	ore_train.name = "OreTrain"
	people_root.add_child(ore_train)
	var st: Dictionary = ore_train.call("build", pts, Callable(self, "height_at"))
	stats["caravan_beasts"] = int(st.get("mules", 0))


## the camps' people: miners (`koldlod_miner`) between their bunkhouses and the adits or the mill, the Tears at their watch.
## Drawn only when the character pieces are on disk (spawn_xanadu_crowd checks): never a stand-in
func _spawn_crowd() -> void:
	var items: Array = []
	var homes := {"adit": [], "mill": []}
	var works := {"adit": [], "mill": []}
	for L_v: Variant in lots:
		var Lr: Dictionary = L_v
		var b := Basis(Vector3.UP, float(Lr["ry"]))
		var front := Vector3(float(Lr["x"]), 0.0, float(Lr["z"])) + b * Vector3(0.0, 0.0, float(Lr["d"]) * 0.5 + 3.0)
		front.y = height_at(front.x, front.z)
		if str(Lr["role"]) in ["bunkhouse", "cookhouse"]:
			(homes[str(Lr["camp"])] as Array).append(front)
		elif str(Lr["role"]).begins_with("adit") or str(Lr["role"]) in ["ore_shed", "stamp_mill", "smithy", "workshop", "placer_sluice"]:
			(works[str(Lr["camp"])] as Array).append(front)
	for camp: String in ["adit", "mill"]:
		var H: Array = homes[camp]
		var W: Array = works[camp]
		if H.is_empty() or W.is_empty():
			continue
		for i in range(14 if camp == "adit" else 10):
			items.append({"tier": "koldlod_miner", "home": H[i % H.size()], "work": W[(i * 3 + 1) % W.size()]})
	var gate := Vector3(30.0, height_at(30.0, -560.0), -560.0)
	for i in range(4):
		items.append({"tier": "tears_escort", "home": gate + Vector3(0.0, 0.0, 4.0 * float(i)), "work": gate + Vector3(6.0, 0.0, -20.0 - 6.0 * float(i))})
	stats["crowd_planned"] = items.size()
	spawn_xanadu_crowd(items, "KL")


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	var tr: Dictionary = ore_train.get("stats") if ore_train != null else {}
	var extra := "Kold-Lod, the Cold Lode (px 911,1665 · %.0f m)\nAdit camp 500 · Mill camp 450 · Stations %d/%d\nOre train: %d mules · %.0f kg concentrate for Strongwall" % [
		height_at(cam.global_position.x, cam.global_position.z), stations.size(), KlLayout.STATIONS.size(),
		int(tr.get("mules", 0)), float(tr.get("cargo_kg", 0.0))]
	_tick_shots_and_cam(dt, "KOLD-LOD · The Cold Lode", extra)
