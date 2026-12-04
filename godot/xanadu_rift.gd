extends "res://xanadu/xa_scene_base.gd"
## East Rift & Xanadu Province Overworld (`res://xanadu_rift.tscn`, R2).
## Modeled on `catch_bowl.gd`: macro terrain spanning Lake Erehwon (-520 m), Qiblai Vale (-1,900 m),
## Lower Xanadu Lake & Gihon (-1,685 m), Opal Valley & Lāitwāl (+1,330 m), Strongbow Scarp (+1,400 m),
## the Marches watch forts, and the Catch-Bowl Gateway linking directly into `res://catch_bowl.tscn`.
## Live moving pack-glyptodont Great Caravans + balanced regional toll/Fifth accounting.

const CENTER_PX := Vector2(930.0, 1585.0)
const PX_TO_WORLD := 9.2
const H_SCALE := 0.055
const BASE_WORLD_Y := 0.0

const SETTLEMENTS := [
	{"key": "erewhon", "title": "Erehwon (Lake Erehwon, -520 m)", "px": Vector2(841.0, 1507.9), "elev": -520.0, "kind": "capital", "scene": "res://erewhon.tscn"},
	{"key": "great-isle", "title": "Grēt-Āil (Great Isle, -520 m)", "px": Vector2(852.0, 1492.0), "elev": -512.0, "kind": "monastery", "scene": "res://xanadu_lake_town.tscn"},
	{"key": "qiblai", "title": "Qiblai (Mandala of Decree, -1,900 m)", "px": Vector2(922.0, 1595.0), "elev": -1900.0, "kind": "mandala", "scene": "res://qiblai.tscn"},
	{"key": "strongbow", "title": "Strongbow (Scarp Arcology, 760..1,400 m)", "px": Vector2(1001.0, 1596.0), "elev": 1220.0, "kind": "arcology", "scene": "res://strongbow.tscn"},
	{"key": "lightwall", "title": "Lāitwāl (Opal Valley Light Wall, 1,330 m)", "px": Vector2(1028.0, 1653.0), "elev": 1330.0, "kind": "lightwall", "scene": "res://lightwall.tscn"},
	{"key": "gihon", "title": "Gihon (Lower Lake Mint, -1,685 m)", "px": Vector2(955.0, 1607.0), "elev": -1658.0, "kind": "fortress", "scene": "res://gihon.tscn"},
	{"key": "march-west", "title": "West Watch Fort (Marches, 1,120 m)", "px": Vector2(818.0, 1554.0), "elev": 1120.0, "kind": "fort", "scene": "res://xanadu_march_post.tscn", "post": "march-west"},
	{"key": "march-south", "title": "South Watch Fort (Gold March, 680 m)", "px": Vector2(920.0, 1665.0), "elev": 680.0, "kind": "fort", "scene": "res://xanadu_march_post.tscn", "post": "march-south"},
	{"key": "beacon-fort", "title": "Beacon Fort (Rift Rim, 1,480 m)", "px": Vector2(898.0, 1622.0), "elev": 1480.0, "kind": "fort", "scene": "res://xanadu_march_post.tscn", "post": "beacon-fort"},
	{"key": "strongwall", "title": "Strongwall (Gorge Assay Fort, -980 m)", "px": Vector2(912.0, 1640.0), "elev": -980.0, "kind": "fort", "scene": "res://xanadu_march_post.tscn", "post": "strongwall"},
	{"key": "catch-bowl-gateway", "title": "Catch-Bowl Gateway (Oidong / Stair -> Catch-Bowl)", "px": Vector2(1042.0, 1588.0), "elev": 1450.0, "kind": "gateway", "scene": "res://catch_bowl.tscn"},
]

var south_sim_meta := {}
var caravans: Array = []          # [{"root": Node3D, "pts": Array, "u": float, "speed": float}]
var money := {"citadel_treasury": 24000.0, "qiblai_waqf": 6500.0, "gihon_mint": 9200.0, "caravan_guild": 5800.0}
var initial_sum := 0.0
var caravan_tons := 0.0
var fifth_collected := 0.0
var lift_tolls := 0.0
var _sim_acc := 0.0


static func px_to_xz(px: Vector2) -> Vector2:
	return Vector2((px.x - CENTER_PX.x) * PX_TO_WORLD, (px.y - CENTER_PX.y) * PX_TO_WORLD)


func _compute_rift_height(x: float, z: float) -> float:
	# Blend iconic East Rift macro-basins in display height units (elev_m * H_SCALE):
	# Lake Erehwon (-520 m) NW, Lower Xanadu Lake (-1,685 m) center-south, Qiblai on west terrace,
	# Strongbow + Catch-Bowl scarp (+1,400 m) east, Opal Valley (+1,330 m) SE, Marches rim SW.
	var px_x := CENTER_PX.x + x / PX_TO_WORLD
	var px_y := CENTER_PX.y + z / PX_TO_WORLD
	var d_er := Vector2(px_x - 846.0, px_y - 1496.0).length()
	var d_low := Vector2(px_x - 956.0, px_y - 1585.0).length()
	var d_opal := Vector2(px_x - 1028.0, px_y - 1653.0).length()

	var h := 420.0
	# East Strongbow / Oidong scarp wall rising east of px 976
	h += smoothstep(970.0, 1004.0, px_x) * 1020.0
	# Western & Southern Marches highlands ridge
	h += clampf(smoothstep(862.0, 800.0, px_x), 0.0, 1.0) * 680.0
	h += clampf(smoothstep(1635.0, 1685.0, px_y), 0.0, 1.0) * 340.0
	# Opal Valley bench around (1028, 1653)
	h = lerpf(h, 1340.0, exp(-pow(d_opal / 26.0, 2.0)) * 0.85)
	# Vale of Qiblai + Lower Xanadu Lake deep rift trough (basin center at px 956, 1585)
	h = lerpf(h, -1580.0, exp(-pow(d_low / 48.0, 2.0)) * 0.90)
	h = lerpf(h, -1820.0, (1.0 - smoothstep(14.0, 26.0, d_low)))
	# Lake Erehwon caldera basin (center at px 846, 1496)
	h = lerpf(h, -660.0, (1.0 - smoothstep(16.0, 30.0, d_er)))
	return h * H_SCALE


func _ready() -> void:
	_parse_base_cli()
	var sdoc: Variant = KData.read_json("res://data/sim/south_integration_sim.json")
	if sdoc is Dictionary:
		south_sim_meta = (sdoc as Dictionary).get("counts", {}) as Dictionary

	initial_sum = 0.0
	for v: Variant in money.values():
		initial_sum += float(v)

	_setup_sky_and_roots(CENTER_PX, 1.45, 10.8, 900.0)
	_setup_player_and_camera()

	build_heightfield_terrain(161, 18.0, Callable(self, "_compute_rift_height"), "xanadu", -525.0 * H_SCALE, {
		"verdure": 0.66,
		"desert_variety": 0.20,
		"ground_tint": Vector3(0.82, 0.86, 0.74),
	})

	_build_waters()
	_build_settlement_monuments()
	_build_routes_and_caravans()

	var pois := []
	for s_v: Variant in SETTLEMENTS:
		var s: Dictionary = s_v
		var xz := px_to_xz(s["px"] as Vector2)
		var hy := height_at(xz.x, xz.y)
		pois.append({
			"label": str(s["title"]),
			"eye": Vector3(xz.x + 85.0, hy + 68.0, xz.y + 95.0),
			"target": Vector3(xz.x, hy + 4.0, xz.y),
		})
	pois.push_front({
		"label": "East Rift Macro Overview",
		"eye": Vector3(260.0, 320.0, 620.0),
		"target": Vector3(-20.0, -15.0, 40.0),
	})

	var cases: Array = []
	for s_v: Variant in SETTLEMENTS:
		var s: Dictionary = s_v
		cases.append({"label": "Enter: " + str(s["title"]), "path": str(s["key"])})

	_setup_standard_hud(pois, cases, "erewhon")
	ui.case_selected.connect(func(key: String) -> void: jump_to_settlement(key))
	_apply_cli_view_or_batch(Vector2(-120.0, 80.0), 0.0)
	if not _cli_has_eye and _batch_jobs.is_empty() and _shot_path == "":
		walk_mode = false
		_look_from(Vector3(260.0, 320.0, 620.0), Vector3(-20.0, -15.0, 40.0))


func _build_waters() -> void:
	# Lake Erehwon caldera water disc & Lower Xanadu Lake water disc contoured inside carved basins
	var er_xz := px_to_xz(Vector2(846.0, 1496.0))
	add_water_plane("MacroLakeErehwon", Vector3(er_xz.x, -520.0 * H_SCALE, er_xz.y), Vector2(560.0, 520.0), Vector3(0.022, 0.072, 0.115), 0.05)
	var low_xz := px_to_xz(Vector2(956.0, 1585.0))
	add_water_plane("MacroLowerLake", Vector3(low_xz.x, -1685.0 * H_SCALE, low_xz.y), Vector2(460.0, 440.0), Vector3(0.020, 0.088, 0.105), 0.05)
	var opal_xz := px_to_xz(Vector2(1028.0, 1662.0))
	add_water_plane("MacroOpalSinterLake", Vector3(opal_xz.x, 1290.0 * H_SCALE, opal_xz.y), Vector2(180.0, 140.0), Vector3(0.032, 0.145, 0.150), 0.04)


func _add_token_box(parent: Node3D, nm: String, pos: Vector3, sz: Vector3, m: Material, ry: float = 0.0) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	mi.rotation.y = ry
	parent.add_child(mi)
	add_box_collider(pos, sz, ry)


func _build_settlement_monuments() -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var helper: RefCounted = XaPbrMaterials.get_helper()
	var m_moonglass: Material = helper.call("make_moonglass_material", 1.25, 1.4) as Material
	var root := Node3D.new()
	root.name = "SettlementTokens"
	town_root.add_child(root)

	for s_v: Variant in SETTLEMENTS:
		var s: Dictionary = s_v
		var k := str(s["key"])
		var kind := str(s["kind"])
		var xz := px_to_xz(s["px"] as Vector2)
		var hy := height_at(xz.x, xz.y)
		if kind == "monastery":
			hy = maxf(hy, -512.0 * H_SCALE)
		# World-PBR plinth + distinct cultural monument beacon per site (0 untextured surfaces!)
		_add_token_box(root, "TokenBase_" + k, Vector3(xz.x, hy + 2.0, xz.y), Vector3(26.0, 8.0, 26.0), mats["ashlar_plinth"] as Material)
		if kind == "gateway":
			# Twin Archway Gateway into Catch-Bowl (`res://catch_bowl.tscn`)
			_add_token_box(root, "GatewayPillarL", Vector3(xz.x - 10.0, hy + 16.0, xz.y), Vector3(6.0, 28.0, 8.0), mats["gold_trim"] as Material)
			_add_token_box(root, "GatewayPillarR", Vector3(xz.x + 10.0, hy + 16.0, xz.y), Vector3(6.0, 28.0, 8.0), mats["gold_trim"] as Material)
			_add_token_box(root, "GatewayLintel", Vector3(xz.x, hy + 30.0, xz.y), Vector3(30.0, 6.0, 9.0), mats["azure_roof"] as Material)
		elif kind == "lightwall":
			_add_token_box(root, "TokenGlowWall", Vector3(xz.x, hy + 14.0, xz.y), Vector3(28.0, 18.0, 8.0), m_moonglass)
			_add_token_box(root, "TokenCrown_" + k, Vector3(xz.x, hy + 24.0, xz.y), Vector3(30.0, 3.0, 10.0), mats["bronze_trim"] as Material)
		elif kind == "arcology":
			_add_token_box(root, "TokenSpine_" + k, Vector3(xz.x, hy + 22.0, xz.y), Vector3(14.0, 36.0, 14.0), mats["ancient_white"] as Material)
			_add_token_box(root, "TokenShaft_" + k, Vector3(xz.x + 11.0, hy + 16.0, xz.y), Vector3(4.0, 28.0, 4.0), mats["bronze_trim"] as Material)
		elif kind == "mandala":
			_add_token_box(root, "TokenInner_" + k, Vector3(xz.x, hy + 10.0, xz.y), Vector3(18.0, 10.0, 18.0), mats["temple_mural"] as Material)
			_add_token_box(root, "TokenSpire_" + k, Vector3(xz.x, hy + 20.0, xz.y), Vector3(9.0, 12.0, 9.0), mats["gold_trim"] as Material)
		elif kind == "capital" or kind == "monastery":
			_add_token_box(root, "TokenKeep_" + k, Vector3(xz.x, hy + 12.0, xz.y), Vector3(18.0, 14.0, 18.0), mats["marble_wall"] as Material)
			_add_token_box(root, "TokenDome_" + k, Vector3(xz.x, hy + 21.0, xz.y), Vector3(14.0, 6.0, 14.0), mats["azure_roof"] as Material)
		else:
			_add_token_box(root, "TokenFort_" + k, Vector3(xz.x, hy + 11.0, xz.y), Vector3(18.0, 12.0, 18.0), mats["slate_wall"] as Material)
			_add_token_box(root, "TokenBastion_" + k, Vector3(xz.x, hy + 18.0, xz.y), Vector3(10.0, 5.0, 10.0), mats["gold_trim"] as Material)


func _build_routes_and_caravans() -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var route_root := Node3D.new()
	route_root.name = "GreatCaravanRoutes"
	town_root.add_child(route_root)

	var way_specs := [
		{
			"name": "GrandRiftTrunk",
			"speed": 0.045,
			"pxs": [Vector2(841, 1508), Vector2(880, 1552), Vector2(922, 1595), Vector2(955, 1607), Vector2(986, 1604), Vector2(1001, 1596), Vector2(1042, 1588)],
		},
		{
			"name": "OpalBullionRoad",
			"speed": 0.052,
			"pxs": [Vector2(1028, 1653), Vector2(995, 1626), Vector2(955, 1607), Vector2(912, 1640), Vector2(920, 1665)],
		},
		{
			"name": "WestMarchesCircuit",
			"speed": 0.048,
			"pxs": [Vector2(841, 1508), Vector2(818, 1554), Vector2(898, 1622), Vector2(922, 1595)],
		},
	]
	caravans.clear()
	for wi in range(way_specs.size()):
		var ws: Dictionary = way_specs[wi]
		var pts: Array = []
		var pxs: Array = ws["pxs"] as Array
		for p_v: Variant in pxs:
			var xz := px_to_xz(p_v as Vector2)
			pts.append(Vector3(xz.x, height_at(xz.x, xz.y) + 2.2, xz.y))
		# Draw terrain-hugging multi-segment paved road markers along route
		for si in range(pts.size() - 1):
			var p0: Vector3 = pts[si]
			var p1: Vector3 = pts[si + 1]
			var subs := 6
			for k in range(subs):
				var t0 := float(k) / float(subs)
				var t1 := float(k + 1) / float(subs)
				var a := p0.lerp(p1, t0)
				var b := p0.lerp(p1, t1)
				a.y = height_at(a.x, a.z) + 1.0
				b.y = height_at(b.x, b.z) + 1.0
				var seg_len := a.distance_to(b) + 0.6
				var mid := (a + b) * 0.5
				var d := b - a
				var ry := atan2(d.x, d.z)
				var pitch_r := -atan2(d.y, Vector2(d.x, d.z).length())
				var bm := BoxMesh.new()
				bm.size = Vector3(7.5, 1.4, seg_len)
				var mi := MeshInstance3D.new()
				mi.name = "RoadSeg_%d_%d_%d" % [wi, si, k]
				mi.mesh = bm
				mi.material_override = mats["flagstone"] as Material
				mi.position = mid
				mi.rotation = Vector3(pitch_r, ry, 0.0)
				route_root.add_child(mi)
		# Moving multi-wagon pack-glyptodont Great Caravan convoy (1 lead + 2 wagons)
		var conv := Node3D.new()
		conv.name = "GreatCaravan_%s" % str(ws["name"])
		route_root.add_child(conv)
		for ci in range(3):
			_add_token_box(conv, "PackUnit_%d" % ci, Vector3(0.0, 2.6, -float(ci) * 11.0),
				Vector3(5.6, 4.4, 8.2), mats["gold_trim" if ci == 0 else "carved_wood"] as Material)
		caravans.append({"root": conv, "pts": pts, "u": float(wi) * 0.25, "speed": float(ws["speed"])})


func step_overworld(dt: float) -> void:
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		var pts: Array = cv["pts"] as Array
		if pts.size() < 2:
			continue
		var u := fposmod(float(cv["u"]) + dt * float(cv["speed"]), 1.0)
		cv["u"] = u
		var ping := u * 2.0 if u <= 0.5 else (2.0 - u * 2.0)
		var fidx := ping * float(pts.size() - 1)
		var i0 := clampi(int(floor(fidx)), 0, pts.size() - 2)
		var frac := fidx - float(i0)
		var p0: Vector3 = pts[i0]
		var p1: Vector3 = pts[i0 + 1]
		var pos := p0.lerp(p1, frac)
		pos.y = height_at(pos.x, pos.z) + 2.4
		var node := cv["root"] as Node3D
		node.position = pos
		var dir := p1 - p0
		if dir.length_squared() > 0.01:
			node.rotation.y = atan2(dir.x, dir.z)

	_sim_acc += dt
	if _sim_acc >= 2.0:
		_sim_acc -= 2.0
		caravan_tons += 6.2
		var fifth := 38.0
		var toll := 16.0
		var waqf := 14.0
		var mint_share := 24.0
		fifth_collected += fifth
		lift_tolls += toll
		money["caravan_guild"] = float(money["caravan_guild"]) - (fifth + toll)
		money["citadel_treasury"] = float(money["citadel_treasury"]) + (fifth + toll) - waqf - mint_share
		money["qiblai_waqf"] = float(money["qiblai_waqf"]) + waqf
		money["gihon_mint"] = float(money["gihon_mint"]) + mint_share


func jump_to_settlement(key: String) -> Dictionary:
	for s_v: Variant in SETTLEMENTS:
		var s: Dictionary = s_v
		if str(s["key"]) == key:
			var scene_path := str(s["scene"])
			var entry := {"scene": scene_path, "name": str(s["title"])}
			if s.has("post"):
				entry["post"] = str(s["post"])
			if key == "great-isle":
				entry["town"] = "great-isle"
			KratorGalleryNav.pending_entry = entry
			if is_inside_tree() and get_tree() != null:
				var packed := load(scene_path)
				if packed is PackedScene:
					get_tree().change_scene_to_packed(packed as PackedScene)
			return entry
	return {}


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in money.values():
		s += float(v)
	var err := absf(s - initial_sum)
	return {"ok": err <= 0.05, "max_err": err, "sum": s, "initial": initial_sum}


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	step_overworld(dt)


func _process(dt: float) -> void:
	var rep := get_ledger_report()
	var s_cnt := int(south_sim_meta.get("settlements", 373))
	var r_cnt := int(south_sim_meta.get("roads", 371))
	var extra := "EAST RIFT PROVINCE · %d regional nodes / %d roads (R0 South Sim)\nCaravans: %d active convoys · %.1f tons · Fifth %.0f · Tolls %.0f\nCatch-Bowl Gateway linked -> res://catch_bowl.tscn · Ledger %s" % [
		s_cnt, r_cnt, caravans.size(), caravan_tons, fifth_collected, lift_tolls,
		"closed" if bool(rep.get("ok", false)) else "OFF"]
	_tick_shots_and_cam(dt, "XANADU · East Rift Overworld", extra)
