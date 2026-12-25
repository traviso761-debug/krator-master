class_name MavsRefugeCoterieVillage
extends Node3D
## 400-Person Quetzal-Assimilated Izani Palisaded Village (`Mav's Coterie` / `K'etsaal-Iziz Kįį`),
## Terraced Orchards & Irrigated Farms, Timber-and-Stone River Quays (`Coterie Quay`, `Yuni Oil Jetty`,
## `West Portage Landing`), and Live `KratorWatercraftSpline` Fishing & Cargo Canoe Traffic on Béesh Baatar.

signal fish_landed(kg: float)
signal river_cargo_docked(good: String, kg: float, is_import: bool)

const WatercraftSplineScript := preload("res://krator/watercraft_spline.gd")


static func _add_box(st: SurfaceTool, center: Vector3, b: Basis, sz: Vector3) -> void:
	MavsRefugeTerrainTrees._add_oriented_box_mesh(st, center, b.x.normalized(), b.z.normalized(), sz.x, sz.y, sz.z)

var layout: MavsRefugeLayout = null
var mat_lib: MavsRefugeMaterials = null
var interiors: MavsRefugeInteriors = null
var iziz_city_node: Node3D = null
var iziz_city_builder: KratorMultikitCity = null
var watercraft: Node3D = null
var village_lots: Array = []

var stats: Dictionary = {
	"iziz_buildings": 0,
	"orchard_trees": 0,
	"crop_beds": 0,
	"watercraft": 0,
	"fish_deliveries": 0,
	"cargo_dockings": 0,
}


func build_all(
	p_layout: MavsRefugeLayout,
	p_mat_lib: MavsRefugeMaterials,
	p_interiors: MavsRefugeInteriors,
	interiors_root: Node3D
) -> void:
	layout = p_layout
	mat_lib = p_mat_lib
	interiors = p_interiors
	if layout == null or layout.izani_village.is_empty():
		return

	var vd: Dictionary = layout.izani_village
	var vp: Vector3 = vd["pos"]
	var he: Vector2 = vd["half_extents"]

	_build_iziz_vernacular_lots(vp, interiors_root)
	_build_palisade_and_gates(vp, he)
	_build_orchards_and_farms(vd["orchard_pos"] as Vector3, vd["orchard_half"] as Vector2, interiors_root)
	_build_quays_and_watercraft(interiors_root)


func _build_iziz_vernacular_lots(vp: Vector3, interiors_root: Node3D) -> void:
	iziz_city_builder = KratorMultikitCity.new("res://data/kits", "iziz-vernacular")
	village_lots.clear()

	# 20 Iziz-vernacular village buildings arranged along N-S Coterie Quay Avenue & E-W Market Cross-Lane
	var specs: Array[Dictionary] = [
		# Civic & Market Center
		{"proto": "vern_shrine",       "dx": -14.0, "dz": -6.0,  "ry": PI * 0.5,  "trade": "shrine",    "beds": 2},
		{"proto": "vern_market",       "dx":  15.0, "dz": -5.0,  "ry": -PI * 0.5, "trade": "market",    "beds": 0},
		{"proto": "vern_tavern",       "dx": -15.0, "dz":  12.0, "ry": PI * 0.5,  "trade": "brewer",    "beds": 4},
		{"proto": "vern_scribe",       "dx":  15.0, "dz":  12.0, "ry": -PI * 0.5, "trade": "scribe",    "beds": 3},
		{"proto": "vern_warehouse",    "dx": -14.0, "dz":  28.0, "ry": PI * 0.5,  "trade": "store",     "beds": 0},
		{"proto": "vern_provisioner",  "dx":  14.0, "dz":  27.0, "ry": -PI * 0.5, "trade": "cook",      "beds": 3},
		# Craft & Guild Row
		{"proto": "vern_bakery",       "dx": -34.0, "dz": -8.0,  "ry": 0.0,       "trade": "cook",      "beds": 3},
		{"proto": "vern_brewery",      "dx": -34.0, "dz":  10.0, "ry": PI,        "trade": "brewer",    "beds": 3},
		{"proto": "vern_weaver",       "dx":  34.0, "dz": -8.0,  "ry": 0.0,       "trade": "silk_weaver","beds": 3},
		{"proto": "vern_tailor",       "dx":  34.0, "dz":  10.0, "ry": PI,        "trade": "dyer",      "beds": 3},
		{"proto": "vern_apothecary",   "dx": -34.0, "dz": -24.0, "ry": 0.0,       "trade": "resin_tapper","beds": 2},
		{"proto": "vern_barracks",     "dx":  34.0, "dz":  26.0, "ry": -PI * 0.5, "trade": "guard",     "beds": 6},
		# Residential Coterie Courtyard Lanes
		{"proto": "vern_house_rich_a", "dx": -15.0, "dz": -24.0, "ry": PI * 0.5,  "trade": "",          "beds": 5},
		{"proto": "vern_factor_house", "dx":  15.0, "dz": -24.0, "ry": -PI * 0.5, "trade": "",          "beds": 5},
		{"proto": "vern_house_mid_a",  "dx":  34.0, "dz": -25.0, "ry": 0.0,       "trade": "",          "beds": 4},
		{"proto": "vern_house_mid_b",  "dx": -44.0, "dz":  26.0, "ry": PI * 0.5,  "trade": "",          "beds": 4},
		{"proto": "vern_house_mid_c",  "dx": -46.0, "dz": -18.0, "ry": PI * 0.5,  "trade": "",          "beds": 4},
		{"proto": "vern_house_poor_a", "dx":  46.0, "dz": -16.0, "ry": -PI * 0.5, "trade": "",          "beds": 4},
		{"proto": "vern_house_poor_b", "dx":  46.0, "dz":   2.0, "ry": -PI * 0.5, "trade": "",          "beds": 4},
		{"proto": "vern_house_poor_c", "dx": -46.0, "dz":   2.0, "ry": PI * 0.5,  "trade": "",          "beds": 4},
	]

	for i: int in range(specs.size()):
		var sp: Dictionary = specs[i]
		var wx: float = vp.x + float(sp["dx"])
		var wz: float = vp.z + float(sp["dz"])
		var wy: float = layout.terrain_h(wx, wz)
		var ry: float = float(sp["ry"])
		var proto: String = str(sp["proto"])
		village_lots.append({
			"id": "izani_vil_%d" % i,
			"key": "iziz-vernacular:" + proto,
			"v": 0,
			"x": wx, "y": wy, "z": wz,
			"ry": ry,
		})
		var nb: int = int(sp["beds"])
		for bi: int in range(nb):
			var boff := Vector3(float(bi % 2 - 0.5) * 1.6, 0.12, float(bi / 2 - 0.5) * 1.6).rotated(Vector3.UP, ry)
			interiors.register_bed(Vector3(wx, wy, wz) + boff, ry, -30, "izani_quetzal", "tent_internal", true)
		var trd: String = str(sp["trade"])
		if trd != "" and trd != "shrine" and trd != "market" and trd != "store" and trd != "guard":
			var front := Vector3(wx + sin(ry) * 5.2, wy + 0.05, wz + cos(ry) * 5.2)
			interiors.register_workstation("coterie_ws_%d" % i, trd, front, ry, -30)
			interiors.register_hold_anchor(interiors_root, "coterie_hold_%d" % i, "ground_work", front + Vector3(cos(ry) * 2.4, 0.0, -sin(ry) * 2.4), ry, -30, ["grain", "dried_fish", "silk_cloth", "fungus_ale", "lamp_oil"])

	# Village central plaza benches, hearth & Quetzal-Izani Unity Totem
	var plz_y: float = layout.terrain_h(vp.x, vp.z + 2.0)
	interiors.place_prop("br_common_hearth#0", Vector3(vp.x, plz_y, vp.z + 2.0), 0.0, 1.2, false, "izani_plaza")
	for bi_p: int in range(4):
		var ba: float = float(bi_p) * PI * 0.5 + 0.4
		var bp := Vector3(vp.x + cos(ba) * 4.4, layout.terrain_h(vp.x + cos(ba) * 4.4, vp.z + 2.0 + sin(ba) * 4.4), vp.z + 2.0 + sin(ba) * 4.4)
		interiors.place_prop("br_common_bench#0", bp, atan2(vp.x - bp.x, vp.z + 2.0 - bp.z), 1.05, false, "izani_plaza")
	interiors.place_prop("br_h_winged_totem#0", Vector3(vp.x, layout.terrain_h(vp.x, vp.z - 15.0), vp.z - 15.0), 0.0, 1.15, false, "izani_plaza")

	iziz_city_node = iziz_city_builder.build_plan({"lots": village_lots})
	iziz_city_node.name = "IzaniCoterieVernacularVillage"
	add_child(iziz_city_node)
	_build_lot_colliders(iziz_city_builder, village_lots, iziz_city_node)
	KratorMultikitCity.update_lighting(iziz_city_node, Vector3.ZERO, 0.4, KratorKitLighting.MODE_TRADITIONAL, 0.0)
	stats["iziz_buildings"] = village_lots.size()


func _build_palisade_and_gates(vp: Vector3, he: Vector2) -> void:
	var pal_root := Node3D.new()
	pal_root.name = "CoteriePalisade"
	add_child(pal_root)

	var st_log := SurfaceTool.new()
	st_log.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_trim := SurfaceTool.new()
	st_trim.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_roof := SurfaceTool.new()
	st_roof.begin(Mesh.PRIMITIVE_TRIANGLES)

	var col_sb := StaticBody3D.new()
	col_sb.name = "PalisadeColliders"
	pal_root.add_child(col_sb)

	var gate_half_w: float = 4.6
	var wall_h: float = 3.8
	# 4 perimeter walls with central 9.2 m open gate portals on N (Orchards), S (Quay), W (Geomancers), E (Forest Road)
	var edges: Array = [
		[Vector2(vp.x - he.x, vp.z - he.y), Vector2(vp.x + he.x, vp.z - he.y), "N"],
		[Vector2(vp.x + he.x, vp.z - he.y), Vector2(vp.x + he.x, vp.z + he.y), "E"],
		[Vector2(vp.x + he.x, vp.z + he.y), Vector2(vp.x - he.x, vp.z + he.y), "S"],
		[Vector2(vp.x - he.x, vp.z + he.y), Vector2(vp.x - he.x, vp.z - he.y), "W"],
	]

	for ed_v: Variant in edges:
		var ed: Array = ed_v
		var p0: Vector2 = ed[0]
		var p1: Vector2 = ed[1]
		var total_l: float = p0.distance_to(p1)
		var dir2: Vector2 = (p1 - p0) / maxf(total_l, 0.01)
		var yaw: float = atan2(dir2.x, dir2.y)
		var mid_d: float = total_l * 0.5

		# Palisade stakes along both halves outside the central gate opening
		var step_s: float = 0.58
		var n_stakes: int = int(floorf(total_l / step_s))
		for si: int in range(n_stakes + 1):
			var dist_s: float = float(si) * step_s
			if absf(dist_s - mid_d) < gate_half_w:
				continue
			var sx: float = p0.x + dir2.x * dist_s
			var sz: float = p0.y + dir2.y * dist_s
			var sy: float = layout.terrain_h(sx, sz)
			var h_var: float = wall_h + 0.28 * sin(float(si) * 1.7)
			_add_box(
				st_log,
				Vector3(sx, sy + h_var * 0.5 - 0.2, sz),
				Basis(Vector3.UP, yaw),
				Vector3(0.46, h_var + 0.4, 0.54)
			)
		# Horizontal binding stringers & wall colliders for both wing segments
		for seg_pair: Array in [[0.0, mid_d - gate_half_w], [mid_d + gate_half_w, total_l]]:
			var s_a: float = float(seg_pair[0])
			var s_b: float = float(seg_pair[1])
			var seg_len: float = s_b - s_a
			if seg_len <= 1.0:
				continue
			var smid: float = 0.5 * (s_a + s_b)
			var mx: float = p0.x + dir2.x * smid
			var mz: float = p0.y + dir2.y * smid
			var my: float = layout.terrain_h(mx, mz)
			_add_box(
				st_trim,
				Vector3(mx, my + wall_h * 0.72, mz),
				Basis(Vector3.UP, yaw),
				Vector3(0.62, 0.28, seg_len)
			)
			var cs := CollisionShape3D.new()
			var bx := BoxShape3D.new()
			bx.size = Vector3(0.65, wall_h, seg_len)
			cs.shape = bx
			cs.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(mx, my + wall_h * 0.5, mz))
			col_sb.add_child(cs)

		# Timber Gatehouse Arch & Mahogany-Shingled Hood over each of the 4 gates
		var gx: float = p0.x + dir2.x * mid_d
		var gz: float = p0.y + dir2.y * mid_d
		var gy: float = layout.terrain_h(gx, gz)
		var g_basis := Basis(Vector3.UP, yaw)
		for sgn: float in [-1.0, 1.0]:
			var post_p := Vector3(gx, gy + 2.6, gz) + g_basis.z * (sgn * gate_half_w)
			_add_box(st_trim, post_p, g_basis, Vector3(0.75, 5.4, 0.75))
		_add_box(st_trim, Vector3(gx, gy + 4.85, gz), g_basis, Vector3(1.1, 0.65, gate_half_w * 2.0 + 1.8))
		_add_box(st_roof, Vector3(gx, gy + 5.55, gz), g_basis, Vector3(3.4, 0.75, gate_half_w * 2.0 + 2.8))

		# Carved Tł'aai Plaque & Assimilated Izani-Quetzal Banners on South Quay & West Enclave Gates
		if str(ed[2]) in ["S", "W"]:
			var plq := MeshInstance3D.new()
			plq.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(3.2, 0.68, 0.14), 0.022)
			plq.position = Vector3(gx, gy + 4.85, gz) + g_basis.x * (0.62 if str(ed[2]) == "S" else -0.62)
			plq.rotation.y = yaw + (PI * 0.5 if str(ed[2]) == "S" else -PI * 0.5)
			plq.material_override = mat_lib.get_tlaai_plaque_mat("K'etsaal-Iziz Kįį", "quetzal")
			pal_root.add_child(plq)
			for bsgn: float in [-1.0, 1.0]:
				var b_mi := MeshInstance3D.new()
				var qm := QuadMesh.new()
				qm.size = Vector2(0.95, 2.6)
				b_mi.mesh = qm
				b_mi.position = Vector3(gx, gy + 3.2, gz) + g_basis.z * (bsgn * (gate_half_w + 0.55)) + g_basis.x * 0.52
				b_mi.rotation.y = yaw + PI * 0.5
				b_mi.material_override = mat_lib.get_mat("banner_izani_quetzal" if bsgn < 0.0 else "banner_quetzal")
				pal_root.add_child(b_mi)

	# 4 Corner Palisade Watch-Towers
	for cx_s: float in [-1.0, 1.0]:
		for cz_s: float in [-1.0, 1.0]:
			var tx: float = vp.x + cx_s * he.x
			var tz: float = vp.z + cz_s * he.y
			var ty: float = layout.terrain_h(tx, tz)
			_add_box(st_trim, Vector3(tx, ty + 4.6, tz), Basis.IDENTITY, Vector3(4.2, 0.35, 4.2))
			for px_s: float in [-1.7, 1.7]:
				for pz_s: float in [-1.7, 1.7]:
					_add_box(st_log, Vector3(tx + px_s, ty + 3.7, tz + pz_s), Basis.IDENTITY, Vector3(0.36, 7.4, 0.36))
			_add_box(st_roof, Vector3(tx, ty + 7.6, tz), Basis.IDENTITY, Vector3(5.2, 0.9, 5.2))

	var m_log := MeshInstance3D.new(); m_log.name = "PalisadeStakes"; m_log.mesh = st_log.commit(); m_log.material_override = mat_lib.get_mat("bark_mahogany"); pal_root.add_child(m_log)
	var m_trm := MeshInstance3D.new(); m_trm.name = "PalisadeGates"; m_trm.mesh = st_trim.commit(); m_trm.material_override = mat_lib.get_mat("mahogany_rich"); pal_root.add_child(m_trm)
	var m_rf  := MeshInstance3D.new(); m_rf.name  = "PalisadeRoofs"; m_rf.mesh  = st_roof.commit(); m_rf.material_override = mat_lib.get_mat("shingle_mahogany"); pal_root.add_child(m_rf)


func _build_orchards_and_farms(op: Vector3, oh: Vector2, interiors_root: Node3D) -> void:
	var orch_root := Node3D.new()
	orch_root.name = "CoterieOrchardsAndFarms"
	add_child(orch_root)

	# Agricultural buildings in Iziz vernacular style (`vern_farmhouse`, `vern_silos`, `vern_mill`, `vern_byre`)
	var ag_lots: Array = [
		{"id": "izani_farmhouse", "key": "iziz-vernacular:vern_farmhouse", "v": 0, "x": op.x - 42.0, "y": layout.terrain_h(op.x - 42.0, op.z + 12.0), "z": op.z + 12.0, "ry": PI * 0.5},
		{"id": "izani_silos",     "key": "iziz-vernacular:vern_silos",     "v": 0, "x": op.x - 42.0, "y": layout.terrain_h(op.x - 42.0, op.z - 8.0),  "z": op.z - 8.0,  "ry": 0.0},
		{"id": "izani_mill",      "key": "iziz-vernacular:vern_mill",      "v": 0, "x": op.x + 42.0, "y": layout.terrain_h(op.x + 42.0, op.z + 10.0), "z": op.z + 10.0, "ry": -PI * 0.5},
		{"id": "izani_byre",      "key": "iziz-vernacular:vern_byre",      "v": 0, "x": op.x + 42.0, "y": layout.terrain_h(op.x + 42.0, op.z - 12.0), "z": op.z - 12.0, "ry": -PI * 0.5},
	]
	if iziz_city_builder != null:
		var ag_node: Node3D = iziz_city_builder.build_plan({"lots": ag_lots})
		ag_node.name = "OrchardFarmBuildings"
		orch_root.add_child(ag_node)
		_build_lot_colliders(iziz_city_builder, ag_lots, ag_node)
		KratorMultikitCity.update_lighting(ag_node, Vector3.ZERO, 0.4, KratorKitLighting.MODE_TRADITIONAL, 0.0)
		stats["iziz_buildings"] = int(stats["iziz_buildings"]) + ag_lots.size()

	interiors.register_workstation("coterie_orchard_ws_0", "orchard_farmer", Vector3(op.x - 32.0, layout.terrain_h(op.x - 32.0, op.z + 10.0), op.z + 10.0), 0.0, -30)
	interiors.register_workstation("coterie_orchard_ws_1", "orchard_farmer", Vector3(op.x + 32.0, layout.terrain_h(op.x + 32.0, op.z + 10.0), op.z + 10.0), 0.0, -30)
	interiors.register_hold_anchor(interiors_root, "coterie_village_granary", "farm", Vector3(op.x - 35.0, layout.terrain_h(op.x - 35.0, op.z - 6.0), op.z - 6.0), 0.0, -30, ["grain", "glow_fungus"])

	# West half (`x = op.x - 28 .. op.x - 4`): 36 Fruiting Tropical Orchard Trees in 4 terraced rows
	var st_trunk := SurfaceTool.new(); st_trunk.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_crown := SurfaceTool.new(); st_crown.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_fruit := SurfaceTool.new(); st_fruit.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_bed   := SurfaceTool.new(); st_bed.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_crop  := SurfaceTool.new(); st_crop.begin(Mesh.PRIMITIVE_TRIANGLES)

	var tree_cnt: int = 0
	for r_i: int in range(4):
		for c_i: int in range(9):
			var tx: float = op.x - 29.0 + float(r_i) * 7.2
			var tz: float = op.z - oh.y + 5.0 + float(c_i) * 6.4
			var ty: float = layout.terrain_h(tx, tz)
			var th: float = 4.6 + 0.7 * fposmod(float(r_i * 7 + c_i * 3), 3.0) * 0.4
			_add_box(st_trunk, Vector3(tx, ty + th * 0.45, tz), Basis(Vector3.UP, float(c_i) * 0.5), Vector3(0.42, th, 0.42))
			interiors.places.block(Vector3(tx, ty, tz), float(c_i) * 0.5, Vector3(0.42, th, 0.42))
			for br_k: int in range(3):
				var ba: float = float(br_k) * TAU / 3.0 + float(c_i) * 0.7
				var bp := Vector3(tx + cos(ba) * 1.15, ty + th + 0.35 + float(br_k % 2) * 0.35, tz + sin(ba) * 1.15)
				_add_box(st_crown, bp, Basis(Vector3.UP, ba), Vector3(2.8, 1.55, 2.8))
				_add_box(st_fruit, bp + Vector3(cos(ba) * 0.65, -0.58, sin(ba) * 0.65), Basis.IDENTITY, Vector3(0.32, 0.38, 0.32))
			_add_box(st_crown, Vector3(tx, ty + th + 1.1, tz), Basis.IDENTITY, Vector3(2.6, 1.35, 2.6))
			tree_cnt += 1

	# East half (`x = op.x + 5 .. op.x + 30`): 24 Irrigated Raised Stone/Timber Crop Beds
	var bed_cnt: int = 0
	for br_i: int in range(4):
		for bc_i: int in range(6):
			var bx: float = op.x + 6.5 + float(br_i) * 6.4
			var bz: float = op.z - oh.y + 6.0 + float(bc_i) * 8.6
			var by: float = layout.terrain_h(bx, bz)
			_add_box(st_bed, Vector3(bx, by + 0.24, bz), Basis.IDENTITY, Vector3(4.2, 0.48, 6.8))
			_add_box(st_crop, Vector3(bx, by + 0.72, bz), Basis.IDENTITY, Vector3(3.6, 0.56, 6.2))
			interiors.places.block(Vector3(bx, by, bz), 0.0, Vector3(4.2, 1.0, 6.8))
			bed_cnt += 1

	var mt := MeshInstance3D.new(); mt.mesh = st_trunk.commit(); mt.material_override = mat_lib.get_mat("bark_mahogany"); orch_root.add_child(mt)
	var mc := MeshInstance3D.new(); mc.mesh = st_crown.commit(); mc.material_override = mat_lib.get_mat("crop_leaf"); orch_root.add_child(mc)
	var mf := MeshInstance3D.new(); mf.mesh = st_fruit.commit(); mf.material_override = mat_lib.get_mat("lacquer_crimson"); orch_root.add_child(mf)
	var mb := MeshInstance3D.new(); mb.mesh = st_bed.commit();   mb.material_override = mat_lib.get_mat("plank_dark"); orch_root.add_child(mb)
	var mp := MeshInstance3D.new(); mp.mesh = st_crop.commit();  mp.material_override = mat_lib.get_mat("crop_leaf"); orch_root.add_child(mp)
	stats["orchard_trees"] = tree_cnt
	stats["crop_beds"] = bed_cnt


func _build_quays_and_watercraft(interiors_root: Node3D) -> void:
	if layout.river_quays.is_empty():
		return
	var rq: Dictionary = layout.river_quays
	var q_coterie: Vector3 = rq["coterie_quay"]
	var q_oil: Vector3 = rq["oil_jetty"]
	var q_portage: Vector3 = rq["west_portage"]
	var wy: float = float(rq["water_y"])

	var quay_root := Node3D.new()
	quay_root.name = "CoterieRiverQuays"
	add_child(quay_root)

	var st_stone := SurfaceTool.new(); st_stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_deck  := SurfaceTool.new(); st_deck.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_post  := SurfaceTool.new(); st_post.begin(Mesh.PRIMITIVE_TRIANGLES)
	var q_sb := StaticBody3D.new(); q_sb.name = "QuayColliders"; quay_root.add_child(q_sb)

	var quays_cfg: Array = [
		[q_coterie, Vector2(26.0, 12.0), "CoterieQuay"],
		[q_oil,     Vector2(16.0, 10.0), "YuniOilJetty"],
		[q_portage, Vector2(18.0, 10.0), "WestPortageQuay"],
	]
	for qcfg_v: Variant in quays_cfg:
		var qcfg: Array = qcfg_v
		var qp: Vector3 = qcfg[0]
		var qsz: Vector2 = qcfg[1]
		# Masonry seawall + timber pier projecting 6.5 m out over the river channel
		var pier_z: float = qp.z + 3.2
		var deck_top: float = wy + 1.35
		_add_box(st_stone, Vector3(qp.x, wy + 0.25, qp.z - 2.5), Basis.IDENTITY, Vector3(qsz.x, 2.2, qsz.y * 0.6))
		_add_box(st_deck, Vector3(qp.x, deck_top - 0.18, pier_z), Basis.IDENTITY, Vector3(qsz.x, 0.36, qsz.y))
		var qcs := CollisionShape3D.new()
		var qbx := BoxShape3D.new()
		qbx.size = Vector3(qsz.x, 0.5, qsz.y + 4.0)
		qcs.shape = qbx
		qcs.position = Vector3(qp.x, deck_top - 0.25, pier_z - 1.5)
		q_sb.add_child(qcs)
		for bi: int in range(-2, 3):
			var bx_p: float = qp.x + float(bi) * (qsz.x * 0.21)
			_add_box(st_post, Vector3(bx_p, wy - 0.4, pier_z + qsz.y * 0.44), Basis.IDENTITY, Vector3(0.42, 4.4, 0.42))
			interiors.places.block(Vector3(bx_p, wy, pier_z + qsz.y * 0.44), 0.0, Vector3(0.42, 1.8, 0.42))

	# Timber Cargo Derrick Crane & Fish-Drying Hurdles on Coterie Quay
	var cq_top: float = wy + 1.35
	_add_box(st_post, Vector3(q_coterie.x - 8.5, cq_top + 2.6, q_coterie.z + 5.5), Basis.IDENTITY, Vector3(0.55, 5.2, 0.55))
	_add_box(st_post, Vector3(q_coterie.x - 8.5, cq_top + 4.8, q_coterie.z + 7.2), Basis(Vector3.RIGHT, -0.35), Vector3(0.36, 0.36, 4.6))
	for fi: int in range(4):
		interiors.place_prop("br_common_smoked_fish_drying_hurdle#0", Vector3(q_coterie.x + 4.5 + float(fi) * 2.4, cq_top, q_coterie.z + 2.0), 0.15, 1.05, false, "coterie_quay")
	interiors.register_workstation("coterie_quay_fish_ws", "fish_curer", Vector3(q_coterie.x + 6.5, cq_top + 0.02, q_coterie.z + 1.0), 0.0, -30)
	interiors.register_hold_anchor(interiors_root, "coterie_quay_fish_hold", "quay", Vector3(q_coterie.x - 4.0, cq_top + 0.02, q_coterie.z + 2.5), 0.0, -30, ["dried_fish", "grain", "lamp_oil", "silk_cloth"])
	interiors.register_hold_anchor(interiors_root, "west_portage_hold", "quay", Vector3(q_portage.x, cq_top + 0.02, q_portage.z + 1.5), 0.0, -30, ["dried_fish", "grain", "lamp_oil"])

	var ms := MeshInstance3D.new(); ms.mesh = st_stone.commit(); ms.material_override = mat_lib.get_mat("rock_gorge"); quay_root.add_child(ms)
	var md := MeshInstance3D.new(); md.mesh = st_deck.commit();  md.material_override = mat_lib.get_mat("plank"); quay_root.add_child(md)
	var mp := MeshInstance3D.new(); mp.mesh = st_post.commit();  mp.material_override = mat_lib.get_mat("mahogany_rich"); quay_root.add_child(mp)

	# Live Béesh Baatar Fishing & Cargo Canoes (`KratorWatercraftSpline`)
	var wps: PackedVector3Array = rq["canoe_waypoints"]
	watercraft = WatercraftSplineScript.new()
	watercraft.name = "BeeshBaatarCanoeTraffic"
	watercraft.auto_step = false
	add_child(watercraft)

	var stops: Array = [
		{"t": 0.31, "dwell_s": 7.0, "name": "Yuni Oil Jetty"},
		{"t": 0.56, "dwell_s": 9.0, "name": "Coterie Quay"},
		{"t": 0.94, "dwell_s": 7.0, "name": "West Portage"},
	]
	var fish_stops: Array = [
		{"t": 0.16, "dwell_s": 6.0, "name": "Lower Fishing Reach"},
		{"t": 0.56, "dwell_s": 8.0, "name": "Coterie Quay"},
		{"t": 0.78, "dwell_s": 5.0, "name": "Catfish Bend"},
	]
	watercraft.setup({
		"closed": false,
		"water_y": wy,
		"waypoints": wps,
		"vessels": [
			{"id": "coterie_fisher_1", "hull_id": "liz_fen_harpoon_skiff", "speed_mps": 2.6, "start_t": 0.18, "quay_stops": fish_stops},
			{"id": "coterie_fisher_2", "hull_id": "bp_delta_skiff",        "speed_mps": 2.9, "start_t": 0.48, "quay_stops": fish_stops},
			{"id": "coterie_fisher_3", "hull_id": "xanadu_fishing_boat",   "speed_mps": 3.1, "start_t": 0.72, "quay_stops": fish_stops},
			{"id": "coterie_cargo_1",  "hull_id": "xanadu_cargo_ferry",    "speed_mps": 3.4, "start_t": 0.34, "quay_stops": stops},
			{"id": "coterie_cargo_2",  "hull_id": "dalab_ledge_sail_barge","speed_mps": 3.2, "start_t": 0.84, "quay_stops": stops},
		],
	})
	watercraft.connect("docked", _on_vessel_docked)
	stats["watercraft"] = watercraft.vessels.size()


func _on_vessel_docked(vessel_id: String, stop_name: String) -> void:
	if stop_name == "Coterie Quay" and vessel_id.begins_with("coterie_fisher"):
		stats["fish_deliveries"] = int(stats["fish_deliveries"]) + 1
		fish_landed.emit(6.5)
	elif vessel_id.begins_with("coterie_cargo"):
		stats["cargo_dockings"] = int(stats["cargo_dockings"]) + 1
		if stop_name == "Yuni Oil Jetty":
			river_cargo_docked.emit("lamp_oil", 8.0, true)
		elif stop_name == "Coterie Quay":
			river_cargo_docked.emit("grain", 6.0, true)
		else:
			river_cargo_docked.emit("silk_cloth", 4.0, false)


func step_village(dt: float, viewer_pos: Vector3, sun_alt_rad: float, lighting_off: bool) -> void:
	if watercraft != null and watercraft.has_method("step"):
		watercraft.call("step", dt)
	if iziz_city_node != null:
		KratorMultikitCity.update_doors(iziz_city_node, dt)
		var mode_l: String = KratorKitLighting.MODE_OFF if lighting_off else KratorKitLighting.MODE_TRADITIONAL
		KratorMultikitCity.update_lighting(iziz_city_node, viewer_pos, sun_alt_rad, mode_l, 0.0)


func _build_lot_colliders(city: KratorMultikitCity, lots: Array, parent_node: Node3D) -> void:
	MavsRefugeArchBuilder._build_kit_lot_colliders(city, lots, parent_node, interiors.places)
