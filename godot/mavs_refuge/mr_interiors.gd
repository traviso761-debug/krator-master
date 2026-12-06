class_name MavsRefugeInteriors
extends RefCounted
## Longsong-Grade Walkable Beast Rider Interiors, `catalog-props.glb` MultiMesh Batcher,
## Communal Core-Wall Kitchens, Council Amphitheatre, Silk Loft Dye/Reel Vaults, 109 Market Stalls,
## Bed Registry (`off_bed_sleepers == 0`), and `CARGO.md` Storage/Stall Anchor Registry for Mav's Refuge.

const CATALOG_GLB := "res://data/vehicles/catalog-props.glb"
const CATALOG_META := "res://data/vehicles/catalog-props.glb.json"

const NEEDED_PROPS: Array[String] = [
	"br_court_quetzal_council_throne#0",
	"br_court_trophy_skull_reliquary#0",
	"br_court_spider_silk_vertical_loom#0",
	"br_court_flyer_saddle_trestle#0",
	"br_court_saddle_stand#0",
	"br_court_tapestry#0",
	"br_court_carpet#0",
	"br_court_divan#0",
	"br_court_bed#0",
	"br_court_table#0",
	"br_court_candelabra#0",
	"br_court_bookcase#0",
	"br_court_desk#0",
	"br_court_scroll#0",
	"br_common_glow_fungus_cresset#0",
	"br_common_spider_reeling_basin#0",
	"br_common_girder_scrap_cold_anvil#0",
	"br_common_combtree_honey_press#0",
	"br_common_prism_resin_caulk_vat#0",
	"br_common_rockbottle_poison_mortar#0",
	"br_common_smoked_fish_drying_hurdle#0",
	"br_common_hammock_bough_berth#0",
	"br_common_bed#0",
	"br_common_hearth#0",
	"br_common_fire#0",
	"br_common_table#0",
	"br_common_low_table#0",
	"br_common_bench#0",
	"br_common_chair#0",
	"br_common_stool#0",
	"br_common_counter#0",
	"br_common_weapon_rack#0",
	"br_common_armour_stand#0",
	"br_common_workbench#0",
	"br_common_loom#0",
	"br_common_wall_shelves#0",
	"br_common_chest#0",
	"br_common_store#0",
	"br_common_rug#0",
	"br_common_banner#0",
	"br_h_winged_totem#0",
	"br_h_reviewing_dais#0",
	"br_h_viewing_stand#0",
	"br_h_guard_shelter#0",
	"br_h_nest#0",
]

var _loaded_protos: Dictionary = {} # pkey -> Array[{arrays, material, non_structural}]
var _placements_indoor: Dictionary = {}  # pkey -> Array[Transform3D] (layers = 3)
var _placements_outdoor: Dictionary = {} # pkey -> Array[Transform3D] (layers = 1)

# Sim registries consumed by `mr_sim_layer.gd`
var bed_slots: Array[Dictionary] = []         # {pos: Vector3, yaw: float, plat_id: int, tribe: String, indoor: bool}
var market_stalls: Array[Dictionary] = []     # {id: String, pos: Vector3, yaw: float, bed_node: Node3D, category: String, good: String, tribe: String}
var hold_anchors: Array[Dictionary] = []      # {id: String, kind: String, pos: Vector3, yaw: float, plat_id: int, node: Node3D, goods: Array[String]}
var workstation_slots: Array[Dictionary] = [] # {id: String, trade: String, pos: Vector3, yaw: float, plat_id: int}
var council_seats: Array[Dictionary] = []     # {pos: Vector3, yaw: float, tribe: String, role: String}

var stats: Dictionary = {
	"catalog_protos_loaded": 0,
	"props_placed": 0,
	"beds_registered": 0,
	"market_stalls": 0,
	"hold_anchors": 0,
	"workstations": 0,
}


func load_catalog(repo_root: String) -> void:
	if not _loaded_protos.is_empty():
		return
	if not FileAccess.file_exists(CATALOG_GLB) or not FileAccess.file_exists(CATALOG_META):
		return

	var meta_v: Variant = KData.read_json(CATALOG_META)
	if not (meta_v is Dictionary):
		return
	var meta_doc: Dictionary = meta_v

	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(CATALOG_GLB, state) != OK:
		return
	var scene: Node = doc.generate_scene(state)

	var tex_dirs: Array = [
		repo_root + "/kits/catalog/tex",
		repo_root + "/kits/beast-riders/tex",
		repo_root + "/settlements/mavs-refuge/tex",
	]
	KratorMultikitCity._upgrade_kit_scene_materials(scene, state, tex_dirs)

	var proto_table: Dictionary = meta_doc.get("prototypes", {})
	var wanted := {}
	for k: String in NEEDED_PROPS:
		wanted[k] = true

	for pkey_v: Variant in proto_table.keys():
		var pkey: String = str(pkey_v)
		if not wanted.has(pkey):
			continue
		var pmeta: Dictionary = proto_table[pkey]
		var node_name: String = str(pmeta.get("node", ""))
		var pnode: Node = scene.find_child(node_name.validate_node_name(), true, false)
		if pnode == null:
			pnode = scene.find_child(node_name, true, false)
		if pnode == null:
			continue
		var surfs: Array = []
		for ch: Node in pnode.get_children():
			if ch is MeshInstance3D and (ch as MeshInstance3D).mesh != null:
				var mi := ch as MeshInstance3D
				var msh: Mesh = mi.mesh
				for si: int in range(msh.get_surface_count()):
					var mat: Material = mi.material_override if mi.material_override != null else msh.surface_get_material(si)
					var arr: Array = msh.surface_get_arrays(si)
					if mat is ShaderMaterial and (mat as ShaderMaterial).has_meta("srgb_vcol") and arr[Mesh.ARRAY_COLOR] is PackedColorArray:
						var cols: PackedColorArray = (arr[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
						for ci: int in range(cols.size()):
							cols[ci] = cols[ci].srgb_to_linear()
						arr[Mesh.ARRAY_COLOR] = cols
					# Bake zero-triangle UV2 procedural edge bevels onto catalog furniture & workshop stations!
					if mat is ShaderMaterial and KratorKmat.is_lib((mat as ShaderMaterial).shader):
						if KratorKmat.bake_crease_uv2(arr):
							mat = KratorKmat.beveled(mat, 0.028)
					surfs.append({"arrays": arr, "material": mat})
		if not surfs.is_empty():
			_loaded_protos[pkey] = surfs

	scene.free()
	stats["catalog_protos_loaded"] = _loaded_protos.size()


func place_prop(pkey: String, pos: Vector3, yaw: float = 0.0, scale_f: float = 1.0, indoor: bool = true) -> void:
	var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale_f), pos)
	var dict_ref: Dictionary = _placements_indoor if indoor else _placements_outdoor
	if not dict_ref.has(pkey):
		dict_ref[pkey] = []
	(dict_ref[pkey] as Array).append(xf)
	stats["props_placed"] = int(stats["props_placed"]) + 1


func register_bed(pos: Vector3, yaw: float, plat_id: int, tribe: String, use_hammock_or_court: String = "common", indoor: bool = true) -> void:
	bed_slots.append({"pos": pos, "yaw": yaw, "plat_id": plat_id, "tribe": tribe, "indoor": indoor})
	if use_hammock_or_court == "hammock":
		place_prop("br_common_hammock_bough_berth#0", pos, yaw, 1.0, indoor)
	elif use_hammock_or_court == "court":
		place_prop("br_court_bed#0", pos, yaw, 1.0, indoor)
	elif use_hammock_or_court != "tent_internal":
		place_prop("br_common_bed#0", pos, yaw, 1.0, indoor)
	stats["beds_registered"] = bed_slots.size()


func register_hold_anchor(parent: Node3D, id_s: String, kind_s: String, pos: Vector3, yaw: float, plat_id: int, goods: Array[String]) -> Node3D:
	var nd := Node3D.new()
	nd.name = ("Hold_" + id_s).validate_node_name()
	nd.position = pos
	nd.rotation.y = yaw
	parent.add_child(nd)
	hold_anchors.append({
		"id": id_s,
		"kind": kind_s,
		"pos": pos,
		"yaw": yaw,
		"plat_id": plat_id,
		"node": nd,
		"goods": goods,
	})
	stats["hold_anchors"] = hold_anchors.size()
	return nd


func register_workstation(id_s: String, trade_s: String, pos: Vector3, yaw: float, plat_id: int) -> void:
	workstation_slots.append({
		"id": id_s,
		"trade": trade_s,
		"pos": pos,
		"yaw": yaw,
		"plat_id": plat_id,
	})
	stats["workstations"] = workstation_slots.size()


# ---------------------------------------------------------------------------
# 1. Furnish Quetzal High Council Chamber (`y = 269 m`, `K'etsaal Kįį-Chamba`)
# ---------------------------------------------------------------------------
func furnish_council_chamber(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	council_root: Node3D
) -> void:
	var cp: Dictionary = layout.council_plat
	var cx: float = float(cp["x"])
	var cz: float = float(cp["z"])
	var cy: float = float(cp["y"]) + 0.04
	var hall: Dictionary = cp["hall"]
	var r0: float = float(hall["r0"])
	var r1: float = float(hall["r1"])
	var doors: Array = hall["doors"]

	# Paramount Quetzal Throne Dais facing South-Southeast across the central trunk gallery (`r = (r0+r1)*0.5`)
	var throne_ang: float = float(doors[0]) + PI * 0.25
	var throne_r: float = lerpf(r0, r1, 0.52)
	var th_xz := Vector2(cx + cos(throne_ang) * throne_r, cz + sin(throne_ang) * throne_r)
	var th_yaw: float = atan2(-(cx - th_xz.x), -(cz - th_xz.y)) + PI

	# Stepped carved timber & emerald-rug dais
	var dais_m := CylinderMesh.new()
	dais_m.top_radius = 4.2
	dais_m.bottom_radius = 4.8
	dais_m.height = 0.48
	dais_m.radial_segments = 16
	var dais_mi := MeshInstance3D.new()
	dais_mi.name = "ParamountThroneDais"
	dais_mi.mesh = dais_m
	dais_mi.layers = 3
	dais_mi.position = Vector3(th_xz.x, cy + 0.24, th_xz.y)
	dais_mi.material_override = mat_lib.get_mat("timber_dark")
	council_root.add_child(dais_mi)

	var dais_sb := StaticBody3D.new()
	var dais_cs := CollisionShape3D.new()
	var dais_cyl := CylinderShape3D.new()
	dais_cyl.radius = 4.4
	dais_cyl.height = 0.48
	dais_cs.shape = dais_cyl
	dais_sb.add_child(dais_cs)
	dais_mi.add_child(dais_sb)

	place_prop("br_court_carpet#0", Vector3(th_xz.x, cy + 0.49, th_xz.y), th_yaw, 1.25, true)
	place_prop("br_court_quetzal_council_throne#0", Vector3(th_xz.x, cy + 0.50, th_xz.y), th_yaw, 1.15, true)
	place_prop("br_court_candelabra#0", Vector3(th_xz.x + cos(throne_ang + 0.16) * 2.8, cy + 0.50, th_xz.y + sin(throne_ang + 0.16) * 2.8), th_yaw, 1.0, true)
	place_prop("br_court_candelabra#0", Vector3(th_xz.x + cos(throne_ang - 0.16) * 2.8, cy + 0.50, th_xz.y + sin(throne_ang - 0.16) * 2.8), th_yaw, 1.0, true)
	place_prop("br_court_trophy_skull_reliquary#0", Vector3(cx + cos(throne_ang) * (r1 - 1.8), cy, cz + sin(throne_ang) * (r1 - 1.8)), th_yaw, 1.1, true)
	council_seats.append({"pos": Vector3(th_xz.x, cy + 0.50, th_xz.y), "yaw": th_yaw, "tribe": "quetzal", "role": "paramount"})

	# 44 Tribal Delegation Council Seats arranged around the annular hall, clear of the 4 doorway lanes!
	var tribe_keys: Array[String] = ["quetzal", "wingclaw", "dragonfly", "nightwing", "spider", "raptor", "staghorn", "threehorn", "tiger", "mammoth", "longcrawler"]
	var seat_idx: int = 0
	for row_i: int in range(2):
		var sr: float = lerpf(r0 + 2.6, r1 - 3.2, float(row_i) * 0.55 + 0.18)
		var n_ring: int = 24 if row_i == 0 else 28
		for si: int in range(n_ring):
			var sa: float = float(si) / float(n_ring) * TAU
			if MavsRefugeLayout.ang_dist(sa, throne_ang) < 0.34:
				continue
			var near_door: bool = false
			for da_v: Variant in doors:
				if MavsRefugeLayout.ang_dist(sa, float(da_v)) < 0.20:
					near_door = true
					break
			if near_door:
				continue
			var sx: float = cx + cos(sa) * sr
			var sz: float = cz + sin(sa) * sr
			var syaw: float = atan2(th_xz.x - sx, th_xz.y - sz)
			var tkey: String = tribe_keys[seat_idx % tribe_keys.size()]
			place_prop("br_common_chair#0", Vector3(sx, cy, sz), syaw, 1.0, true)
			if seat_idx % 3 == 0:
				place_prop("br_common_rug#0", Vector3(sx, cy + 0.01, sz), syaw, 1.05, true)
			council_seats.append({"pos": Vector3(sx, cy, sz), "yaw": syaw, "tribe": tkey, "role": "elder"})
			seat_idx += 1

	# Confederacy Tally Archive & Guard Post alcoves inside the hall
	var arch_a: float = throne_ang + PI * 0.65
	var guard_a: float = throne_ang - PI * 0.65
	for alc: Array in [[arch_a, "archive"], [guard_a, "guard"]]:
		var aa: float = float(alc[0])
		var ak: String = str(alc[1])
		var ax: float = cx + cos(aa) * (r1 - 2.1)
		var az: float = cz + sin(aa) * (r1 - 2.1)
		var ayaw: float = atan2(cx - ax, cz - az)
		if ak == "archive":
			place_prop("br_court_bookcase#0", Vector3(ax, cy, az), ayaw, 1.0, true)
			place_prop("br_court_desk#0", Vector3(cx + cos(aa) * (r1 - 4.0), cy, cz + sin(aa) * (r1 - 4.0)), ayaw, 1.0, true)
			place_prop("br_court_scroll#0", Vector3(cx + cos(aa) * (r1 - 4.0), cy + 0.80, cz + sin(aa) * (r1 - 4.0)), ayaw, 1.0, true)
		else:
			place_prop("br_common_weapon_rack#0", Vector3(ax, cy, az), ayaw, 1.0, true)
			place_prop("br_common_armour_stand#0", Vector3(cx + cos(aa + 0.08) * (r1 - 2.2), cy, cz + sin(aa + 0.08) * (r1 - 2.2)), ayaw, 1.0, true)

	# 4 Cardinal `Tł'aai` Carved Speakers' Stones around the inner trunk ambulatory
	var proverbs: Array[String] = ["Tł'aa erimembar", "Maabin Erepyuj", "K'etsaal Kįį", "Lǫtł'oolar Port'a"]
	for pi: int in range(4):
		var pa: float = float(doors[pi]) + 0.30
		var pr: float = r0 - 1.6
		var sp_pos := Vector3(cx + cos(pa) * pr, cy + 1.05, cz + sin(pa) * pr)
		var stele_mi := MeshInstance3D.new()
		stele_mi.name = "SpeakersStone_%d" % pi
		stele_mi.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(1.15, 2.10, 0.36), 0.042)
		stele_mi.layers = 3
		stele_mi.position = sp_pos
		stele_mi.rotation.y = atan2(cx - sp_pos.x, cz - sp_pos.z) + PI
		stele_mi.material_override = mat_lib.get_tlaai_plaque_mat(proverbs[pi], "quetzal")
		council_root.add_child(stele_mi)


# ---------------------------------------------------------------------------
# 2. Furnish Mav's Crown (`109` Market Stalls, Mustering Ground & Totem Plaza)
# ---------------------------------------------------------------------------
func build_crown_market_and_plaza(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	crown_root: Node3D
) -> void:
	var cp: Dictionary = layout.crown_plat
	var cx: float = float(cp["x"])
	var cz: float = float(cp["z"])
	var cy: float = float(cp["y"]) + 0.02
	var pid: int = int(cp["id"])

	# Public Plaza (`Totem of the First Mount` + `Tł'aai` Queen Mav Pedestal) & Mustering Ground
	var plaza_a: float = 1.15
	var muster_a: float = -1.95
	var totem_xz := Vector2(cx + cos(plaza_a) * 44.0, cz + sin(plaza_a) * 44.0)
	place_prop("br_h_winged_totem#0", Vector3(totem_xz.x, cy, totem_xz.y), -plaza_a, 1.35, false)

	var ped_mi := MeshInstance3D.new()
	ped_mi.name = "TotemFirstMountPlaque"
	ped_mi.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(2.2, 0.85, 0.14), 0.032)
	ped_mi.position = Vector3(totem_xz.x + cos(plaza_a) * 1.6, cy + 0.65, totem_xz.y + sin(plaza_a) * 1.6)
	ped_mi.rotation.y = atan2(cos(plaza_a), sin(plaza_a))
	ped_mi.material_override = mat_lib.get_tlaai_plaque_mat("Kiin Maab - Tł'aa erimembar", "quetzal")
	crown_root.add_child(ped_mi)

	var dais_xz := Vector2(cx + cos(muster_a) * 92.0, cz + sin(muster_a) * 92.0)
	var dais_yaw: float = atan2(cx - dais_xz.x, cz - dais_xz.y)
	place_prop("br_h_reviewing_dais#0", Vector3(dais_xz.x, cy, dais_xz.y), dais_yaw, 1.15, false)
	for wi: int in range(-2, 3):
		if wi == 0:
			continue
		var wa: float = muster_a + float(wi) * 0.06
		place_prop("br_common_weapon_rack#0", Vector3(cx + cos(wa) * 96.0, cy, cz + sin(wa) * 96.0), dais_yaw, 1.0, false)

	# 109 City Market Stalls arranged along two concentric trade rings (`r = 60 m` & `r = 80 m`)
	var awning_sts: Dictionary = {}
	var post_st := SurfaceTool.new()
	post_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var stall_cats: Array[Dictionary] = [
		{"cat": "provisions", "good": "grain",       "tribe": "longcrawler", "mat": "banner_longcrawler"},
		{"cat": "meat_fish",  "good": "dried_fish",  "tribe": "dragonfly",   "mat": "banner_dragonfly"},
		{"cat": "silk_cloth", "good": "silk_cloth",  "tribe": "spider",      "mat": "banner_spider"},
		{"cat": "saddlery",   "good": "leather_tack","tribe": "wingclaw",    "mat": "banner_wingclaw"},
		{"cat": "weapons",    "good": "bone_spears", "tribe": "raptor",      "mat": "banner_raptor"},
		{"cat": "lamps_oil",  "good": "lamp_oil",    "tribe": "nightwing",   "mat": "banner_nightwing"},
		{"cat": "ale_honey",  "good": "fungus_ale",  "tribe": "staghorn",    "mat": "banner_staghorn"},
	]

	var rings_cfg: Array = [[58.0, 49], [78.0, 60]] # 49 + 60 = 109 exact market stalls!
	var stall_n: int = 0
	for rc_v: Variant in rings_cfg:
		var rc: Array = rc_v
		var sr: float = float(rc[0])
		var want_n: int = int(rc[1])
		var step_i: int = 0
		var guard_t: int = 0
		while step_i < want_n and guard_t < 240:
			var a: float = (float(guard_t) / float(want_n + 14)) * TAU + (0.04 if sr > 68.0 else 0.0)
			guard_t += 1
			# Keep radial stair bays, bridgehead streets, Totem Plaza & Mustering Ground open!
			if MavsRefugeLayout.ang_dist(a, plaza_a) < 0.22 and sr < 66.0:
				continue
			if MavsRefugeLayout.ang_dist(a, muster_a) < 0.24 and sr > 68.0:
				continue
			var blocked: bool = false
			for bv: Variant in cp["bays"]:
				if MavsRefugeLayout.ang_dist(a, float((bv as Dictionary)["ang"])) < 0.10:
					blocked = true
					break
			if blocked:
				continue

			var sx: float = cx + cos(a) * sr
			var sz: float = cz + sin(a) * sr
			var syaw: float = atan2(-sin(a), cos(a))
			var scfg: Dictionary = stall_cats[stall_n % stall_cats.size()]
			var amat_k: String = str(scfg["mat"])
			if not awning_sts.has(amat_k):
				var ast := SurfaceTool.new()
				ast.begin(Mesh.PRIMITIVE_TRIANGLES)
				awning_sts[amat_k] = ast
			var ast_cur: SurfaceTool = awning_sts[amat_k]

			var fwd := Vector3(cos(syaw), 0.0, sin(syaw))
			var side := Vector3(-fwd.z, 0.0, fwd.x)
			var cpos := Vector3(sx, cy, sz)

			# 4 bamboo/ironwood corner poles + pitched tribal woven awning
			for px_s: float in [-1.45, 1.45]:
				for pz_s: float in [-1.05, 1.05]:
					var ph: float = 2.65 if pz_s < 0.0 else 2.25
					MavsRefugeTerrainTrees._add_oriented_box_mesh(post_st, cpos + side * px_s + fwd * pz_s + Vector3(0.0, ph * 0.5, 0.0), Vector3.UP, side, ph, 0.11, 0.11)
			var roof_dir: Vector3 = (fwd * 2.35 - Vector3(0.0, 0.40, 0.0)).normalized()
			MavsRefugeTerrainTrees._add_oriented_box_mesh(ast_cur, cpos + Vector3(0.0, 2.48, 0.0), roof_dir, side, 2.55, 0.08, 3.25)

			place_prop("br_common_counter#0", cpos, syaw, 1.0, false)
			var bed_nd := Node3D.new()
			bed_nd.name = "MarketStallBed_%03d" % stall_n
			bed_nd.position = cpos + Vector3(0.0, 0.88, 0.0)
			bed_nd.rotation.y = syaw
			crown_root.add_child(bed_nd)

			market_stalls.append({
				"id": "mr_stall_%03d" % stall_n,
				"pos": cpos,
				"yaw": syaw,
				"plat_id": pid,
				"bed_node": bed_nd,
				"category": str(scfg["cat"]),
				"good": str(scfg["good"]),
				"tribe": str(scfg["tribe"]),
			})
			stall_n += 1
			step_i += 1

	var post_mi := MeshInstance3D.new()
	post_mi.name = "CrownMarketPoles"
	post_mi.mesh = post_st.commit()
	post_mi.material_override = mat_lib.get_mat("timber")
	crown_root.add_child(post_mi)

	for mkey_v: Variant in awning_sts.keys():
		var mkey: String = str(mkey_v)
		var ami := MeshInstance3D.new()
		ami.name = "CrownMarketAwnings_" + mkey
		ami.mesh = (awning_sts[mkey] as SurfaceTool).commit()
		ami.material_override = mat_lib.get_mat(mkey)
		crown_root.add_child(ami)

	stats["market_stalls"] = market_stalls.size()


# ---------------------------------------------------------------------------
# 3. Furnish Deck Buildings (`mp["slots"]`) & Lower Rooms (`mp["rooms"]`)
# ---------------------------------------------------------------------------
func furnish_deck_slot(
	p: Dictionary,
	slot: Dictionary,
	interiors_parent: Node3D
) -> void:
	var pid: int = int(p["id"])
	var am: float = 0.5 * (float(slot["a0"]) + float(slot["a1"]))
	var rm: float = 0.5 * (float(slot["r0"]) + float(slot["r1"]))
	var xz: Vector2 = MavsRefugeLayout.plat_xz(p, rm, am)
	var out_d: Vector2 = MavsRefugeLayout.plat_out_dir(p, am)
	var yaw: float = atan2(out_d.x, out_d.y)
	var fy: float = float(slot["y"]) + 0.06
	var kind_s: String = str(slot["kind"])
	var tribe: String = str(slot["tribe"])
	var cpos := Vector3(xz.x, fy, xz.y)
	var right_v := Vector3(out_d.y, 0.0, -out_d.x)
	var back_v := Vector3(-out_d.x, 0.0, -out_d.y)

	match kind_s:
		"home", "fancy":
			var bmode: String = "court" if kind_s == "fancy" else "common"
			register_bed(cpos + back_v * 1.8 + right_v * 2.1, yaw, pid, tribe, bmode, true)
			register_bed(cpos + back_v * 1.8 - right_v * 2.1, yaw, pid, tribe, bmode, true)
			if int(slot.get("floors", 1)) >= 2:
				var y2: float = fy + 3.85
				register_bed(cpos + Vector3(0.0, y2 - fy, 0.0) + back_v * 1.6 + right_v * 2.0, yaw, pid, tribe, bmode, true)
				register_bed(cpos + Vector3(0.0, y2 - fy, 0.0) + back_v * 1.6 - right_v * 2.0, yaw, pid, tribe, bmode, true)
			place_prop("br_common_table#0", cpos, yaw, 1.0, true)
			place_prop("br_common_rug#0", cpos + Vector3(0.0, 0.01, 0.0), yaw, 1.0, true)
			place_prop("br_common_chest#0", cpos + back_v * 2.4, yaw, 1.0, true)
		"barracks", "inn":
			for bi: int in [-1, 0, 1]:
				register_bed(cpos + back_v * 1.8 + right_v * (float(bi) * 2.2), yaw, pid, tribe, "common", true)
				if int(slot.get("floors", 1)) >= 2:
					register_bed(cpos + Vector3(0.0, 3.85, 0.0) + back_v * 1.8 + right_v * (float(bi) * 2.2), yaw, pid, tribe, "common", true)
			place_prop("br_common_weapon_rack#0", cpos - back_v * 1.5 + right_v * 2.4, yaw + PI, 1.0, true)
			place_prop("br_common_table#0", cpos - back_v * 0.4, yaw, 1.0, true)
		"tavern", "mess":
			place_prop("br_common_hearth#0", cpos + back_v * 2.3, yaw, 1.0, true)
			place_prop("br_common_counter#0", cpos + right_v * 2.2, yaw - PI * 0.5, 1.0, true)
			place_prop("br_common_table#0", cpos - right_v * 1.4, yaw, 1.0, true)
			place_prop("br_common_bench#0", cpos - right_v * 1.4 + back_v * 1.1, yaw, 1.0, true)
			register_hold_anchor(interiors_parent, str(slot["id"]) + "_ale", "tavern", cpos + back_v * 1.8 + right_v * 2.2, yaw, pid, ["fungus_ale", "roasted_meat"])
		"silkhouse":
			place_prop("br_court_spider_silk_vertical_loom#0", cpos + back_v * 1.6 + right_v * 1.6, yaw, 1.0, true)
			place_prop("br_common_spider_reeling_basin#0", cpos - right_v * 1.8, yaw, 1.0, true)
			place_prop("br_common_glow_fungus_cresset#0", cpos + back_v * 2.2, yaw, 1.0, true)
			register_workstation(str(slot["id"]) + "_loom", "silk_weaver", cpos + back_v * 0.8 + right_v * 1.6, yaw, pid)
			register_hold_anchor(interiors_parent, str(slot["id"]) + "_silk", "workshop", cpos + back_v * 2.0 - right_v * 2.0, yaw, pid, ["raw_silk", "silk_cloth"])
		"dyeworks":
			place_prop("br_common_prism_resin_caulk_vat#0", cpos + right_v * 1.8, yaw, 1.0, true)
			place_prop("br_common_prism_resin_caulk_vat#0", cpos - right_v * 1.8, yaw, 1.0, true)
			register_workstation(str(slot["id"]) + "_dye", "dyer", cpos, yaw, pid)
			register_hold_anchor(interiors_parent, str(slot["id"]) + "_dye_hold", "workshop", cpos + back_v * 2.0, yaw, pid, ["silk_cloth", "dyed_silk"])
		"armoury":
			place_prop("br_common_weapon_rack#0", cpos + back_v * 1.8 + right_v * 1.8, yaw, 1.0, true)
			place_prop("br_common_armour_stand#0", cpos + back_v * 1.8 - right_v * 1.8, yaw, 1.0, true)
			place_prop("br_court_saddle_stand#0", cpos, yaw, 1.0, true)
			register_hold_anchor(interiors_parent, str(slot["id"]) + "_arms", "storehouse", cpos + back_v * 2.0, yaw, pid, ["bone_spears", "leather_tack"])
		"shrine":
			place_prop("br_court_trophy_skull_reliquary#0", cpos + back_v * 1.8, yaw, 1.0, true)
			place_prop("br_common_glow_fungus_cresset#0", cpos + right_v * 1.6, yaw, 1.0, true)
			place_prop("br_common_rug#0", cpos, yaw, 1.0, true)
		_:
			# Shop / Store / Toll house
			place_prop("br_common_counter#0", cpos - back_v * 0.6, yaw, 1.0, true)
			place_prop("br_common_wall_shelves#0", cpos + back_v * 2.2, yaw, 1.0, true)
			register_hold_anchor(interiors_parent, str(slot["id"]) + "_store", "storehouse", cpos + back_v * 1.6 + right_v * 1.8, yaw, pid, ["grain", "lamp_oil", "silk_cloth"])


func furnish_lower_room(
	p: Dictionary,
	rm_d: Dictionary,
	interiors_parent: Node3D
) -> void:
	var pid: int = int(p["id"])
	var am: float = 0.5 * (float(rm_d["a0"]) + float(rm_d["a1"]))
	var rad_m: float = 0.5 * (float(rm_d["r0"]) + float(rm_d["r1"]))
	var xz: Vector2 = MavsRefugeLayout.plat_xz(p, rad_m, am)
	var out_d: Vector2 = MavsRefugeLayout.plat_out_dir(p, am)
	var yaw: float = atan2(out_d.x, out_d.y)
	var fy: float = float(rm_d["y"]) + 0.04
	var cpos := Vector3(xz.x, fy, xz.y)
	var right_v := Vector3(out_d.y, 0.0, -out_d.x)
	var back_v := Vector3(-out_d.x, 0.0, -out_d.y)
	var use_s: String = str(rm_d["use"])
	var tribe: String = str(rm_d["tribe"])

	match use_s:
		"apt":
			# 3-bed family apartment compartment (`off_bed_sleepers == 0`!)
			register_bed(cpos + back_v * 1.5 + right_v * 1.8, yaw, pid, tribe, "common", true)
			register_bed(cpos + back_v * 1.5 - right_v * 1.8, yaw, pid, tribe, "common", true)
			register_bed(cpos - back_v * 1.2 + right_v * 1.8, yaw + PI, pid, tribe, "hammock", true)
			place_prop("br_common_low_table#0", cpos, yaw, 1.0, true)
		"communal_kitchen":
			# Fixes `KNOWN_ISSUES.md:124`: shared sandstone core-wall kitchen with hearth, drying hurdles & dining benches!
			place_prop("br_common_hearth#0", cpos + back_v * 2.2, yaw, 1.15, true)
			place_prop("br_common_smoked_fish_drying_hurdle#0", cpos + back_v * 1.8 + right_v * 2.2, yaw, 1.0, true)
			place_prop("br_common_counter#0", cpos - right_v * 2.0, yaw + PI * 0.5, 1.0, true)
			place_prop("br_common_table#0", cpos - back_v * 0.8, yaw, 1.0, true)
			place_prop("br_common_bench#0", cpos - back_v * 1.8, yaw, 1.0, true)
			register_workstation(str(rm_d["id"]) + "_cook", "cook", cpos + back_v * 1.2, yaw, pid)
			register_hold_anchor(interiors_parent, str(rm_d["id"]) + "_pantry", "kitchen", cpos + back_v * 1.8 - right_v * 2.2, yaw, pid, ["grain", "dried_fish", "roasted_meat"])
		"store":
			place_prop("br_common_wall_shelves#0", cpos + back_v * 2.6, yaw, 1.1, true)
			place_prop("br_common_store#0", cpos + back_v * 1.8 + right_v * 2.2, yaw, 1.0, true)
			register_hold_anchor(interiors_parent, str(rm_d["id"]) + "_vault", "storehouse", cpos, yaw, pid, ["grain", "dried_fish", "lamp_oil", "silk_cloth", "leather_tack", "iron_scrap"])
		"work":
			var widx: int = int(str(rm_d["id"]).hash()) & 0x7FFFFFFF
			match widx % 5:
				0:
					place_prop("br_common_girder_scrap_cold_anvil#0", cpos, yaw, 1.0, true)
					place_prop("br_common_workbench#0", cpos + right_v * 2.2, yaw, 1.0, true)
					register_workstation(str(rm_d["id"]) + "_smith", "cold_smith", cpos - back_v * 0.8, yaw, pid)
					register_hold_anchor(interiors_parent, str(rm_d["id"]) + "_work", "workshop", cpos + back_v * 2.2, yaw, pid, ["iron_scrap", "bone_spears"])
				1:
					place_prop("br_court_flyer_saddle_trestle#0", cpos, yaw, 1.0, true)
					place_prop("br_court_saddle_stand#0", cpos + right_v * 2.2, yaw, 1.0, true)
					register_workstation(str(rm_d["id"]) + "_saddler", "saddler", cpos - back_v * 0.8, yaw, pid)
					register_hold_anchor(interiors_parent, str(rm_d["id"]) + "_work", "workshop", cpos + back_v * 2.2, yaw, pid, ["cured_hides", "leather_tack"])
				2:
					place_prop("br_common_combtree_honey_press#0", cpos, yaw, 1.0, true)
					register_workstation(str(rm_d["id"]) + "_brewer", "brewer", cpos - back_v * 0.8, yaw, pid)
					register_hold_anchor(interiors_parent, str(rm_d["id"]) + "_work", "workshop", cpos + back_v * 2.2, yaw, pid, ["glow_fungus", "fungus_ale"])
				3:
					place_prop("br_common_prism_resin_caulk_vat#0", cpos, yaw, 1.0, true)
					register_workstation(str(rm_d["id"]) + "_caulker", "resin_tapper", cpos - back_v * 0.8, yaw, pid)
					register_hold_anchor(interiors_parent, str(rm_d["id"]) + "_work", "workshop", cpos + back_v * 2.2, yaw, pid, ["prism_resin", "lamp_oil"])
				_:
					place_prop("br_common_loom#0", cpos, yaw, 1.0, true)
					place_prop("br_common_rockbottle_poison_mortar#0", cpos + right_v * 2.2, yaw, 1.0, true)
					register_workstation(str(rm_d["id"]) + "_fletcher", "fletcher", cpos - back_v * 0.8, yaw, pid)
					register_hold_anchor(interiors_parent, str(rm_d["id"]) + "_work", "workshop", cpos + back_v * 2.2, yaw, pid, ["raw_silk", "cordage"])
		"web_reel":
			place_prop("br_common_spider_reeling_basin#0", cpos + right_v * 1.6, yaw, 1.0, true)
			place_prop("br_common_spider_reeling_basin#0", cpos - right_v * 1.6, yaw, 1.0, true)
			place_prop("br_common_glow_fungus_cresset#0", cpos + back_v * 2.2, yaw, 1.0, true)
			register_workstation(str(rm_d["id"]) + "_reeler", "silk_reeler", cpos, yaw, pid)
			register_hold_anchor(interiors_parent, str(rm_d["id"]) + "_silk_hold", "workshop", cpos + back_v * 2.2 - right_v * 2.0, yaw, pid, ["spider_feed", "raw_silk"])
		"web_nursery":
			place_prop("br_h_nest#0", cpos + right_v * 1.8, yaw, 0.85, true)
			place_prop("br_common_glow_fungus_cresset#0", cpos, yaw, 1.0, true)
		"web_larder":
			place_prop("br_common_smoked_fish_drying_hurdle#0", cpos, yaw, 1.1, true)
			register_hold_anchor(interiors_parent, str(rm_d["id"]) + "_prey", "storehouse", cpos + back_v * 1.8, yaw, pid, ["spider_feed", "dried_fish"])
		"web_bunks":
			register_bed(cpos + right_v * 1.8, yaw, pid, "spider", "hammock", true)
			register_bed(cpos - right_v * 1.8, yaw, pid, "spider", "hammock", true)
			place_prop("br_common_glow_fungus_cresset#0", cpos + back_v * 2.0, yaw, 1.0, true)
		"roost", "hangar":
			# Open-sided sunlit roost/hangar galleries (`indoor = false` so directional sunlight & sky ambient illuminate them!)
			var big_h: bool = use_s == "hangar"
			place_prop("br_h_nest#0", cpos + back_v * 0.8, yaw, 1.55 if big_h else 1.15, false)
			place_prop("br_court_saddle_stand#0", cpos + back_v * 2.2 + right_v * 2.4, yaw + PI * 0.5, 1.05, false)
			place_prop("br_court_flyer_saddle_trestle#0", cpos + back_v * 2.2 - right_v * 2.4, yaw - PI * 0.5, 1.05, false)
			place_prop("br_common_smoked_fish_drying_hurdle#0", cpos - back_v * 0.6 + right_v * 3.1, yaw, 1.05, false)
			place_prop("br_common_store#0", cpos + back_v * 2.8, yaw, 1.0, false)
			if big_h:
				place_prop("br_common_weapon_rack#0", cpos + back_v * 2.6 - right_v * 3.8, yaw, 1.0, false)
				place_prop("br_common_chest#0", cpos + back_v * 1.4 + right_v * 3.8, yaw, 1.05, false)


func furnish_roost_bays_and_courtyards(layout: MavsRefugeLayout) -> void:
	# 1. Furnish every individual `layout.roosts` bay (`56-levels.js:425-456` `lvlRoost` parity!)
	for ri: int in range(layout.roosts.size()):
		var ro: Dictionary = layout.roosts[ri]
		var p_ro: Dictionary = layout.plats[int(ro["plat_id"])]
		var is_main_r: bool = bool(p_ro.get("main", false))
		var is_big_r: bool = bool(ro["big"])
		var rim_p := Vector3(float(ro["x"]), float(ro["y"]) + 0.03, float(ro["z"]))
		var out_v := Vector3(float(ro["ox"]), 0.0, float(ro["oz"])).normalized()
		var in_v: Vector3 = -out_v
		var tan_v := Vector3(-out_v.z, 0.0, out_v.x)
		var yaw_out: float = atan2(out_v.x, out_v.z)
		var yaw_tan: float = atan2(tan_v.x, tan_v.z)
		var sg: float = 1.0 if (ri % 2 == 1) else -1.0

		if not is_main_r:
			place_prop("br_h_nest#0", rim_p + in_v * 3.2, yaw_out, 0.95, false)
			place_prop("br_court_saddle_stand#0", rim_p + in_v * 3.4 + tan_v * 1.9, yaw_tan, 0.95, false)
			continue

		var u_in: float = 3.8
		place_prop("br_h_nest#0", rim_p + in_v * (u_in + (2.0 if is_big_r else 1.4)), yaw_out, 1.45 if is_big_r else 1.10, false)
		place_prop("br_court_flyer_saddle_trestle#0", rim_p + in_v * (u_in + 0.8) - tan_v * (sg * 3.2), yaw_tan, 1.0, false)
		place_prop("br_common_smoked_fish_drying_hurdle#0", rim_p + in_v * (u_in + 0.6) + tan_v * (sg * 3.1), yaw_tan, 1.0, false)
		if ri % 2 == 0:
			place_prop("br_common_store#0", rim_p + in_v * (u_in + 2.4) + tan_v * (sg * 2.2), yaw_out, 0.95, false)
		if is_big_r:
			place_prop("br_court_saddle_stand#0", rim_p + in_v * (u_in + 2.6) - tan_v * (sg * 4.4), yaw_tan, 1.05, false)
			place_prop("br_common_weapon_rack#0", rim_p + in_v * (u_in + 1.2) + tan_v * (sg * 4.6), yaw_out, 1.0, false)

	# 2. Furnish Main Platform Open Courtyards & The Rookery Proving Ground (`55-arch.js:440-541` parity!)
	for p: Dictionary in layout.plats:
		if not bool(p.get("main", false)) or str(p["kind"]) == "crown":
			continue
		var slots: Array = p["slots"]
		if slots.is_empty():
			continue
		var r_a: float = float(p["rt"]) + 9.2
		var r_b: float = 1e9
		for sl_v: Variant in slots:
			r_b = minf(r_b, float((sl_v as Dictionary)["r0"]))
		r_b -= 3.2
		if r_b - r_a < 4.5:
			continue
		var py: float = float(p["y"]) + 0.03
		var pid_m: int = int(p["id"])
		var p_kind: String = str(p["kind"])

		if p_kind == "rook":
			# The Rookery: Viewing Stand, Reviewing Dais, Saddle Trestles, Weapon Racks & Guard Shelters!
			var r_mid: float = 0.5 * (r_a + r_b)
			var vs_xz: Vector2 = MavsRefugeLayout.plat_xz(p, r_b - 1.4, 0.85)
			place_prop("br_h_viewing_stand#0", Vector3(vs_xz.x, py, vs_xz.y), atan2(float(p["x"]) - vs_xz.x, float(p["z"]) - vs_xz.y), 1.1, false)
			var rd_xz: Vector2 = MavsRefugeLayout.plat_xz(p, r_b - 1.4, -2.25)
			place_prop("br_h_reviewing_dais#0", Vector3(rd_xz.x, py, rd_xz.y), atan2(float(p["x"]) - rd_xz.x, float(p["z"]) - rd_xz.y), 1.0, false)
			for qi: int in range(6):
				var qa: float = float(qi) / 6.0 * TAU + 0.42
				var qxz: Vector2 = MavsRefugeLayout.plat_xz(p, r_mid + (2.2 if qi % 2 == 0 else -2.0), qa)
				var qyaw: float = qa + PI * 0.5
				if qi % 2 == 0:
					place_prop("br_court_flyer_saddle_trestle#0", Vector3(qxz.x, py, qxz.y), qyaw, 1.05, false)
				else:
					place_prop("br_common_weapon_rack#0", Vector3(qxz.x, py, qxz.y), qyaw, 1.05, false)

		if p_kind == "gate":
			# Gate Platform bridgehead guard shelters (`55-arch.js:490-495`)
			for hd_v: Variant in p["heads"]:
				var hd: Dictionary = hd_v
				var ga: float = float(hd["ang"]) + 0.16
				var gxz: Vector2 = MavsRefugeLayout.plat_xz(p, r_b - 1.2, ga)
				place_prop("br_h_guard_shelter#0", Vector3(gxz.x, py, gxz.y), ga + PI, 1.0, false)

		var n_court: int = 20
		for ci_m: int in range(n_court):
			var h1: float = MavsRefugeLayout.hash2_i(pid_m * 71 + ci_m, 317)
			var h2: float = MavsRefugeLayout.hash2_i(pid_m * 71 + ci_m, 419)
			var ca: float = h1 * TAU
			var cr: float = lerpf(r_a + 1.2, r_b - 1.2, h2)
			# Keep stair bays & bridgehead streets clear!
			var near_lane: bool = false
			for bv: Variant in p["bays"]:
				if MavsRefugeLayout.ang_dist(ca, float((bv as Dictionary)["ang"])) * cr < 4.5:
					near_lane = true
			for hv: Variant in p["heads"]:
				if MavsRefugeLayout.ang_dist(ca, float((hv as Dictionary)["ang"])) * cr < 5.0:
					near_lane = true
			if near_lane:
				continue
			var cxz: Vector2 = MavsRefugeLayout.plat_xz(p, cr, ca)
			var cyaw: float = ca + PI * 0.5
			var cpos_m := Vector3(cxz.x, py, cxz.y)
			match ci_m % 6:
				0: place_prop("br_common_bench#0", cpos_m, cyaw, 1.05, false)
				1: place_prop("br_common_store#0", cpos_m, cyaw, 1.0, false)
				2: place_prop("br_common_smoked_fish_drying_hurdle#0", cpos_m, cyaw, 1.05, false)
				3: place_prop("br_common_table#0", cpos_m, cyaw, 1.0, false)
				4: place_prop("br_common_banner#0", cpos_m, cyaw, 1.15, false)
				_:
					if p_kind == "spider":
						place_prop("br_common_spider_reeling_basin#0", cpos_m, cyaw, 1.05, false)
					else:
						place_prop("br_common_glow_fungus_cresset#0", cpos_m, cyaw, 1.05, false)

	# 3. Furnish Satellite Platforms (`55-arch.js:861-909`: benches, stores, drying hurdles, waypost guard shelters!)
	for ps: Dictionary in layout.plats:
		if bool(ps.get("main", false)) or str(ps["kind"]) == "council":
			continue
		var sy: float = float(ps["y"]) + 0.03
		var suse: String = str(ps.get("use", ""))
		var sr_max: float = maxf(3.8, float(ps["R"]) - 2.6)
		if suse == "waypost":
			var wxz: Vector2 = MavsRefugeLayout.plat_xz(ps, sr_max * 0.55, 0.8)
			place_prop("br_h_guard_shelter#0", Vector3(wxz.x, sy, wxz.y), -0.8, 1.0, false)
			place_prop("br_common_weapon_rack#0", Vector3(float(ps["x"]), sy, float(ps["z"])) + Vector3(2.2, 0.0, -1.8), 0.4, 1.0, false)
		for si_p: int in range(4):
			var sa_p: float = float(si_p) / 4.0 * TAU + 0.55
			var sxz_p: Vector2 = MavsRefugeLayout.plat_xz(ps, sr_max * 0.62, sa_p)
			if si_p % 2 == 0:
				place_prop("br_common_bench#0", Vector3(sxz_p.x, sy, sxz_p.y), sa_p + PI, 1.0, false)
			else:
				place_prop("br_common_store#0", Vector3(sxz_p.x, sy, sxz_p.y), sa_p, 0.95, false)


# ---------------------------------------------------------------------------
# 4. Commit All Placed `catalog-props.glb` Furniture into MultiMeshes
# ---------------------------------------------------------------------------
func commit_batches(interiors_root: Node3D) -> void:
	_emit_dict_multimeshes(_placements_indoor, interiors_root, "IndoorProps", 2)
	_emit_dict_multimeshes(_placements_outdoor, interiors_root, "OutdoorPlazaProps", 1)


func _emit_dict_multimeshes(placements: Dictionary, root_p: Node3D, grp_name: String, layer_mask: int) -> void:
	var grp := Node3D.new()
	grp.name = grp_name
	root_p.add_child(grp)

	var sector_m: float = 520.0
	var vis_end: float = 420.0 if layer_mask == 2 else 660.0

	var keys: Array = placements.keys()
	keys.sort()
	for pkey_v: Variant in keys:
		var pkey: String = str(pkey_v)
		if not _loaded_protos.has(pkey):
			continue
		var xfs_all: Array = placements[pkey]
		if xfs_all.is_empty():
			continue
		# Partition across `520 m` spatial sectors so outer platforms (`r = 450..850 m` from origin) are never AABB-culled!
		var buckets: Dictionary = {}
		for xf_v: Variant in xfs_all:
			var xf: Transform3D = xf_v as Transform3D
			var sk := Vector2i(int(floorf(xf.origin.x / sector_m)), int(floorf(xf.origin.z / sector_m)))
			if not buckets.has(sk):
				buckets[sk] = []
			(buckets[sk] as Array).append(xf)

		var surfs: Array = _loaded_protos[pkey]
		for sk_v: Variant in buckets.keys():
			var sk: Vector2i = sk_v as Vector2i
			var xfs: Array = buckets[sk]
			for si: int in range(surfs.size()):
				var sf: Dictionary = surfs[si]
				var am := ArrayMesh.new()
				am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sf["arrays"])
				if sf["material"] != null:
					am.surface_set_material(0, sf["material"])
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = am
				mm.instance_count = xfs.size()
				for xi: int in range(xfs.size()):
					mm.set_instance_transform(xi, xfs[xi] as Transform3D)
				var mmi := MultiMeshInstance3D.new()
				mmi.name = ("%s_s%d_%d_%d" % [pkey.split("#")[0], si, sk.x, sk.y]).validate_node_name()
				mmi.multimesh = mm
				mmi.layers = layer_mask
				if layer_mask == 2:
					mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mmi.visibility_range_end = vis_end
				mmi.visibility_range_end_margin = 36.0
				mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
				grp.add_child(mmi)
