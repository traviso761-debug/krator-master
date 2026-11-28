extends RefCounted
## Builds Skywatch's Outer-Gate Service & Caravan Town (`Karavan-Peṭ`, z = +166..+296 m, y = +2.8 m)
## using AUTHENTIC PACKED JIMJAM KIT BUILDINGS (`res://data/kits/jimjam.glb` via `KratorMultikitCity` + `KratorKmat`):
## - Monumental 57x72 m Jimjam Courtyard Caravanserai (`jj_caravanserai#0`, 149k tris, 16 operable doors + courtyard furnishings!)
## - Multi-storey Jimjam Chai & Caravan Inn (`jj_tavern#0`), Bonded Granary (`jj_granary#0`), & Grain Windmill (`jj_windmill#0`)
## - Full Bazaar Row of 8 bespoke Jimjam Trade Shops (`jj_shop_alchemy`, `spice`, `textiles`, `food`, `general`, `weapons`, `armor`, `jeweler`)
## - Walkable Calamine Brass & Telescope-Optics Wind-Furnace Guild (`Birāsu Giḷāsu Kiḷnu.`)
## - Authentic Jimjam Havelis & Townhouses (`jj_house_rich_b`, `jj_house_mid_a/b/c`, `jj_house_poor_a/b/c`)
## - Outer Caravan Gatehouse flanked by genuine `jj_wall_tower` & `jj_wall_seg` fortifications + 12 `jj_furn_market_stall` stalls!

const KitLighting := preload("res://krator/kit_lighting.gd")

var citadel: RefCounted = null
var mat_lib: RefCounted = null
var interiors: RefCounted = null
var kit_builder: KratorMultikitCity = null
var town_light_rig: Dictionary = {}

var stats: Dictionary = {
	"town_buildings": 0,
	"bazaar_stalls": 0,
	"townsfolk": 0,
	"kit_tris": 0,
}


const NEEDED_PROTOS: Array[String] = [
	"jj_wall_tower", "jj_wall_seg", "jj_caravanserai", "jj_shop_jeweler", "jj_granary",
	"jj_shop_alchemy", "jj_shop_spice", "jj_shop_textiles", "jj_tavern", "jj_shop_food",
	"jj_shop_general", "jj_shop_weapons", "jj_shop_armor", "jj_house_rich_b", "jj_house_mid_a",
	"jj_house_mid_b", "jj_house_mid_c", "jj_house_poor_a", "jj_house_poor_b", "jj_house_poor_c",
	"jj_windmill", "jj_furn_market_stall",
]


func _load_selected_jimjam_protos() -> void:
	kit_builder = KratorMultikitCity.new("res://data/kits", "jimjam")
	var glb_path: String = "res://data/kits/jimjam.glb"
	var meta_path: String = "res://data/kits/jimjam.glb.json"
	if not FileAccess.file_exists(glb_path) or not FileAccess.file_exists(meta_path):
		return
	var meta_doc: Dictionary = KData.read_json(meta_path) as Dictionary
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(glb_path, state) != OK:
		return
	var scene: Node = doc.generate_scene(state)
	var tex_dirs: Array = kit_builder._resolve_tex_dirs("jimjam", str(meta_doc.get("texDir", "")))
	KratorMultikitCity._upgrade_kit_scene_materials(scene, state, tex_dirs)

	var needed_set: Dictionary = {}
	for nk: String in NEEDED_PROTOS:
		needed_set[nk + "#0"] = true

	var proto_table: Dictionary = meta_doc.get("prototypes", {}) as Dictionary
	for pkey_v: Variant in proto_table.keys():
		var pkey: String = str(pkey_v)
		if not needed_set.has(pkey):
			continue
		var pmeta: Dictionary = proto_table[pkey] as Dictionary
		var node_name: String = str(pmeta.get("node", ""))
		var pnode: Node = scene.find_child(node_name.validate_node_name(), true, false)
		if pnode == null:
			pnode = scene.find_child(node_name, true, false)
		if pnode == null:
			continue
		var surfaces: Array = []
		var surf_summaries: Array = pmeta.get("surfaces", []) as Array
		var s_idx: int = 0
		for child: Node in pnode.get_children():
			if child is MeshInstance3D and (child as MeshInstance3D).mesh != null:
				var mi := child as MeshInstance3D
				var msh: Mesh = mi.mesh
				for si: int in msh.get_surface_count():
					var s_meta: Dictionary = surf_summaries[s_idx] as Dictionary if s_idx < surf_summaries.size() else {}
					var mat: Material = msh.surface_get_material(si)
					if mi.material_override != null:
						mat = mi.material_override
					var arrays: Array = msh.surface_get_arrays(si)
					if mat is ShaderMaterial and (mat as ShaderMaterial).has_meta("srgb_vcol") and arrays[Mesh.ARRAY_COLOR] is PackedColorArray:
						var cols: PackedColorArray = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
						for ci: int in cols.size():
							cols[ci] = cols[ci].srgb_to_linear()
						arrays[Mesh.ARRAY_COLOR] = cols
					var skip_bevel: bool = bool(s_meta.get("glass", false)) or bool(s_meta.get("emissive", false))
					if not skip_bevel and mat is ShaderMaterial and KratorKmat.is_lib((mat as ShaderMaterial).shader) and (mat as ShaderMaterial).shader != KratorKmat.LIB_CUTOUT:
						KratorKmat.bake_crease_uv2(arrays)
					var idx_arr: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] as PackedInt32Array if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
					var tri_cnt: int = int(idx_arr.size() / 3) if idx_arr.size() > 0 else int((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3)
					surfaces.append({
						"arrays": arrays,
						"mesh": msh,
						"surface_index": si,
						"material": mat,
						"tris": tri_cnt,
						"fam": s_meta.get("fam", null),
						"lib": s_meta.get("lib", null),
						"glass": bool(s_meta.get("glass", false)),
						"emissive": bool(s_meta.get("emissive", false)),
						"non_structural": bool(s_meta.get("nonStructural", false)),
						"quantiles": s_meta.get("quantiles", [])
					})
					s_idx += 1
		if not surfaces.is_empty():
			kit_builder.protos["jimjam:" + pkey] = {"surfaces": surfaces, "meta": pmeta}
	scene.free()


func build_town(town_root: Node3D, people_root: Node3D, placards_root: Node3D, p_citadel: RefCounted, p_mats: RefCounted) -> void:
	citadel = p_citadel
	mat_lib = p_mats
	interiors = citadel.interiors
	var y0: float = 2.8

	# Configure global `library.gdshader` surface detail & warm highland weathering for `jimjam.glb` kit materials!
	KratorWeather.apply({"weather": 0.45, "wet": 0.0, "aridity": 0.25})
	KratorDetail.apply({"detail": 0.55, "tangents": true})

	_load_selected_jimjam_protos()
	town_light_rig = KitLighting.create_rig(town_root, "TownKitLights")

	# 1. Southern Outer Caravan Gate (`z = +294 m`): Wide `10.0 m` open highway arch with Jamṭōkku frieze,
	# flanked by genuine 25 m `jj_wall_tower` bastions & `jj_wall_seg` curtain walls!
	var gate: Node3D = citadel._make_record_group(town_root, "sw_town_caravan_gate", "Karavan Mirkeṭṭu Gēṭṭu (Outer Caravan Gate)", "jj_caravan_gate", Vector3(0.0, y0, 294.0), 22.0, 8.0, 14.0, 0, true) as Node3D
	citadel._add_box(gate, Vector3(-7.6, 5.4, 0.0), Vector3(4.8, 10.8, 5.8), "band_brick", true)
	citadel._add_box(gate, Vector3(7.6, 5.4, 0.0), Vector3(4.8, 10.8, 5.8), "band_brick", true)
	citadel._add_box(gate, Vector3(0.0, 9.5, 0.0), Vector3(20.4, 2.6, 6.0), "brick_deep", true)
	citadel._add_box(gate, Vector3(0.0, 11.0, 0.0), Vector3(21.4, 0.60, 6.6), "marble", true)
	citadel._add_dome(gate, Vector3(-7.6, 11.3, 0.0), 2.1, 2.5, "domeTerracotta")
	citadel._add_dome(gate, Vector3(7.6, 11.3, 0.0), 2.1, 2.5, "domeTerracotta")
	citadel._spawn_sign_board(gate, "Karavan Mirkeṭṭu Gēṭṭu.", Vector3(0.0, 8.9, 3.15), 0.0)
	citadel._spawn_lantern(gate, Vector3(-4.8, 4.2, 3.1), true)
	citadel._spawn_lantern(gate, Vector3(4.8, 4.2, 3.1), true)
	stats["town_buildings"] = int(stats["town_buildings"]) + 1

	_spawn_jimjam_kit_piece(town_root, "sw_gate_tower_w", "West Gate Bastion Tower", "jj_wall_tower", Vector3(-15.5, y0, 294.0), 0.0, false)
	_spawn_jimjam_kit_piece(town_root, "sw_gate_tower_e", "East Gate Bastion Tower", "jj_wall_tower", Vector3(15.5, y0, 294.0), 0.0, false)
	_spawn_jimjam_kit_piece(town_root, "sw_gate_wall_w1", "West Caravan Curtain Wall", "jj_wall_seg", Vector3(-26.5, y0, 294.0), 0.0, false)
	_spawn_jimjam_kit_piece(town_root, "sw_gate_wall_w2", "Outer West Curtain Wall", "jj_wall_seg", Vector3(-38.5, y0, 294.0), 0.0, false)
	_spawn_jimjam_kit_piece(town_root, "sw_gate_wall_e1", "East Caravan Curtain Wall", "jj_wall_seg", Vector3(26.5, y0, 294.0), 0.0, false)
	_spawn_jimjam_kit_piece(town_root, "sw_gate_wall_e2", "Outer East Curtain Wall", "jj_wall_seg", Vector3(38.5, y0, 294.0), 0.0, false)

	# 2. Authentic 57x72 m Jimjam Courtyard Caravanserai (`jj_caravanserai#0`, 149k tris!) on East Side of Bazaar Avenue!
	# Rotated `-PI * 0.5` so `+Z` front portal (`+37.3 m` local -> `x = 53.0 - 37.3 = +15.7 m`) opens straight West onto the Bazaar Highway!
	var serai_node: Node3D = _spawn_jimjam_kit_piece(
		town_root,
		"sw_caravanserai",
		"Raja-Pāsu Karavan-Hōḷ (Royal Courtyard Caravanserai)",
		"jj_caravanserai",
		Vector3(53.0, y0, 234.0),
		-PI * 0.5,
		true,
		[Vector3(0.0, 0.0, 36.0), Vector3(0.0, 0.0, 31.0), Vector3(0.0, 0.0, 26.5), Vector3(0.0, 0.0, 21.0)]
	)
	if serai_node != null:
		citadel._spawn_sign_board(serai_node, "Raja-Pāsu Karavan-Hōḷ.", Vector3(0.0, 7.6, 37.45), 0.0)
		# Furnish the sunlit central courtyard (`local z ~ +6.5`) with woven rugs, takht divans & water jars!
		interiors.add_bordered_rug(serai_node, Vector3(-8.5, 0.08, 6.5), 2.8, 4.4, 0.0, "rug_crimson")
		interiors.add_bordered_rug(serai_node, Vector3(8.5, 0.08, 6.5), 2.8, 4.4, 0.0, "rug_saffron")
		interiors.build_takht_divan(serai_node, Vector3(-8.5, 0.08, 6.5), PI * 0.5)
		interiors.build_takht_divan(serai_node, Vector3(8.5, 0.08, 6.5), -PI * 0.5)
		interiors.build_water_jars_stand(serai_node, Vector3(-6.0, 0.08, 18.0), 0.0)
	citadel._spawn_placard(placards_root, "Raja-Pāsu Karavan-Hōḷ", "Authentic Jimjam Courtyard Caravanserai", Vector3(46.0, y0 + 25.5, 234.0))

	# 3. Walkable Calamine Brass & Telescope-Optics Wind-Furnace Guild (`Birāsu Giḷāsu Kiḷnu.`) + East Trade Buildings!
	_build_optics_smithy(town_root, Vector3(23.0, y0, 182.0))
	_spawn_jimjam_kit_piece(town_root, "sw_shop_jeweler", "Astrolabe & Precision Brass Jeweler", "jj_shop_jeweler", Vector3(19.5, y0, 196.5), -PI * 0.5, false)
	_spawn_jimjam_kit_piece(town_root, "sw_town_granary", "Bonded Caravan Granary", "jj_granary", Vector3(25.5, y0, 278.0), -PI * 0.5, false)

	# 4. West Side of Main Bazaar Avenue (`facing +PI * 0.5` East onto the cobbled street!):
	# Full Row of Authentic Jimjam Kit Bazaar Shops + Multi-Storey Domed Chai Tavern (`jj_tavern#0`)!
	var west_avenue_lots: Array = [
		["sw_apothecary", "Goḷḍu-Rūṭṭu Hausu (Goldroot Apothecary)", "jj_shop_alchemy", Vector3(-18.5, y0, 173.5), PI * 0.5],
		["sw_shop_spice", "Saffron & Star-Anise Spice Vault", "jj_shop_spice", Vector3(-18.5, y0, 184.5), PI * 0.5],
		["sw_shop_textiles", "Silk & Dome-Velvet Weavers", "jj_shop_textiles", Vector3(-19.0, y0, 196.0), PI * 0.5],
		["sw_chai_tavern", "Chai Karavan Hausu (Chai & Caravan Inn)", "jj_tavern", Vector3(-26.5, y0, 214.0), PI * 0.5],
		["sw_shop_food", "Tandoor Flatbread & Chai Kitchen", "jj_shop_food", Vector3(-19.0, y0, 233.5), PI * 0.5],
		["sw_shop_general", "High-Pass Expedition Provisioner", "jj_shop_general", Vector3(-19.0, y0, 245.5), PI * 0.5],
		["sw_shop_weapons", "Caravan Escort Bladesmith", "jj_shop_weapons", Vector3(-19.0, y0, 257.5), PI * 0.5],
		["sw_shop_armor", "Calamine Brass & Leather Outfitter", "jj_shop_armor", Vector3(-19.0, y0, 270.0), PI * 0.5],
	]
	for wl_v: Variant in west_avenue_lots:
		var wl: Array = wl_v as Array
		var w_id: String = str(wl[0])
		var w_node: Node3D = _spawn_jimjam_kit_piece(town_root, w_id, str(wl[1]), str(wl[2]), wl[3] as Vector3, float(wl[4]), w_id == "sw_chai_tavern")
		if w_node != null and w_id == "sw_chai_tavern":
			citadel._spawn_sign_board(w_node, "Chai Karavan Hausu.", Vector3(0.0, 5.2, 8.2), 0.0)
		elif w_node != null and w_id == "sw_apothecary":
			citadel._spawn_sign_board(w_node, "Goḷḍu-Rūṭṭu Hausu.", Vector3(0.0, 4.4, 4.2), 0.0)

	# 5. Authentic Jimjam Havelis, Tower-Houses, Artisan Cottages & Grain Windmill along the Outer Residential Lanes!
	var residential_lots: Array = [
		["sw_townhouse_0", "Chief Ephemeris-Factor's Haveli", "jj_house_rich_b", Vector3(-50.0, y0, 200.0), PI * 0.5],
		["sw_townhouse_1", "Master Lens-Grinder's House", "jj_house_mid_c", Vector3(-43.0, y0, 176.0), PI * 0.5],
		["sw_townhouse_2", "Synodical Scribe's Townhouse", "jj_house_mid_a", Vector3(-43.0, y0, 228.0), PI * 0.5],
		["sw_townhouse_3", "Caravan Dragoman's Tower-House", "jj_house_mid_b", Vector3(-42.0, y0, 244.0), PI * 0.5],
		["sw_townhouse_4", "Copper-Brazier Artisan House", "jj_house_mid_a", Vector3(-42.0, y0, 260.0), PI * 0.5],
		["sw_townhouse_5", "Muleteer's Ochre Cottage", "jj_house_poor_a", Vector3(-40.0, y0, 275.0), PI * 0.5],
		["sw_townhouse_6", "Mountain Guide's Dwelling", "jj_house_poor_b", Vector3(-20.0, y0, 282.0), 0.0],
		["sw_townhouse_7", "Spring-Keeper's Terracotta House", "jj_house_poor_c", Vector3(40.0, y0, 176.0), -PI * 0.5],
		["sw_townhouse_8", "Lamp-Oil & Wax Chandler's House", "jj_house_mid_b", Vector3(42.0, y0, 191.0), -PI * 0.5],
		["sw_town_windmill", "Karavan-Peṭ Grain Windmill", "jj_windmill", Vector3(-66.0, y0, 242.0), 0.35],
	]
	for rl_v: Variant in residential_lots:
		var rl: Array = rl_v as Array
		_spawn_jimjam_kit_piece(town_root, str(rl[0]), str(rl[1]), str(rl[2]), rl[3] as Vector3, float(rl[4]), false)

	# 6. Twelve Authentic Jimjam Kit Market Stalls (`jj_furn_market_stall#0`) along both sides (`z = 234` Caravanserai forecourt kept wide open!)
	var west_stall_zs: Array = [174.0, 190.0, 206.0, 232.0, 250.0, 270.0]
	var east_stall_zs: Array = [172.0, 192.0, 206.0, 217.0, 256.0, 272.0]
	for si: int in 6:
		_build_bazaar_stall(town_root, Vector3(-8.8, y0, float(west_stall_zs[si])), PI * 0.5, si % 2 == 0, si)
		_build_bazaar_stall(town_root, Vector3(8.8, y0, float(east_stall_zs[si])), -PI * 0.5, si % 2 == 1, si + 3)

	# 7. Warm Bazaar Street Lanterns & Strolling Merchants / Caravan Drovers
	for lz: float in [168.0, 188.0, 208.0, 228.0, 248.0, 268.0, 284.0]:
		citadel._spawn_lantern(town_root, Vector3(-6.4, y0, lz), lz == 188.0 or lz == 228.0 or lz == 268.0)
		citadel._spawn_lantern(town_root, Vector3(6.4, y0, lz), lz == 208.0 or lz == 248.0)

	var folk_spots: Array = [
		[Vector3(-2.5, y0, 178.0), 0.2, "robe_saffron"],
		[Vector3(2.8, y0, 194.0), 3.1, "robe_ivory"],
		[Vector3(-3.2, y0, 214.0), 1.4, "robe_indigo"],
		[Vector3(1.8, y0, 234.0), -1.5, "robe_crimson"],
		[Vector3(-1.5, y0, 248.0), 0.0, "robe_saffron"],
		[Vector3(3.4, y0, 266.0), 2.8, "robe_ivory"],
		[Vector3(-7.4, y0, 192.0), 1.6, "robe_indigo"],
		[Vector3(7.4, y0, 238.0), -1.6, "robe_saffron"],
		[Vector3(42.0, y0, 234.0), 0.8, "robe_ivory"],
		[Vector3(48.0, y0, 230.0), -2.1, "robe_crimson"],
	]
	for fs_v: Variant in folk_spots:
		var fs: Array = fs_v as Array
		citadel._spawn_priest_figure(people_root, fs[0] as Vector3, float(fs[1]), str(fs[2]), false)
		stats["townsfolk"] = int(stats["townsfolk"]) + 1

	KitLighting.update_rig(town_light_rig, Vector3(0.0, 12.0, 220.0), 0.35, KitLighting.MODE_AUTO, 0.0)
	citadel._spawn_placard(placards_root, "Karavan-Peṭ · Mirkeṭṭu-Mārkeṭṭu", "Jimjam Kit Caravanserai, Bazaar & Optics Guilds", Vector3(0.0, y0 + 16.0, 222.0))


func update_lighting(cam_pos: Vector3, sun_alt_rad: float, lighting_mode: String, clock_sec: float) -> int:
	if town_light_rig.is_empty():
		return 0
	var rep: Dictionary = KitLighting.update_rig(town_light_rig, cam_pos, sun_alt_rad, lighting_mode, clock_sec)
	return int(rep.get("active_lights", 0))


func _spawn_jimjam_kit_piece(
	parent: Node3D,
	lot_id: String,
	display_name: String,
	piece_key: String,
	pos: Vector3,
	yaw_r: float,
	is_landmark: bool,
	extra_gate_clears: Array = []
) -> Node3D:
	var pid: String = "jimjam:" + piece_key + "#0"
	if kit_builder == null or not kit_builder.protos.has(pid):
		return null

	var P: Dictionary = kit_builder.protos[pid] as Dictionary
	var pmeta: Dictionary = P.get("meta", {}) as Dictionary
	var lmeta: Dictionary = pmeta.get("lighting", {}) as Dictionary
	var surfs: Array = P.get("surfaces", []) as Array
	var pw: float = float(pmeta.get("w", 10.0))
	var pd: float = float(pmeta.get("d", 10.0))
	var ph: float = float(pmeta.get("h", 10.0))

	var lot_xf := Transform3D(Basis(Vector3.UP, yaw_r), pos)
	var lot_node := Node3D.new()
	lot_node.name = lot_id.validate_node_name()
	lot_node.transform = lot_xf
	parent.add_child(lot_node)

	var rec: Dictionary = {
		"id": lot_id,
		"name": display_name,
		"key": piece_key,
		"kit_id": "jimjam",
		"family": "Caravan Town (Jimjam Kit)",
		"culture": "jimjam",
		"landmark": is_landmark,
		"tier": 0,
		"w": pw,
		"d": pd,
		"h": ph,
		"pos": pos,
	}
	lot_node.set_meta("krator_piece_record", rec)
	citadel.placed_records.append(rec)

	var col_faces := PackedVector3Array()
	var tri_sum: int = 0
	for si: int in surfs.size():
		var surf: Dictionary = surfs[si] as Dictionary
		tri_sum += int(surf.get("tris", 0))
		var split: Dictionary = KitLighting.split_indoor_surface(surf, lmeta, town_light_rig, false)
		var ext_m: ArrayMesh = split.get("exterior_mesh", null) as ArrayMesh
		var ind_m: ArrayMesh = split.get("indoor_mesh", null) as ArrayMesh
		var non_struct: bool = bool(surf.get("non_structural", false))
		var fam_str: String = str(surf.get("fam", ""))

		if ext_m != null and ext_m.get_surface_count() > 0:
			var mi := MeshInstance3D.new()
			mi.name = "ext_%d" % si
			mi.layers = 1
			mi.mesh = ext_m
			if not non_struct:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			lot_node.add_child(mi)

		if ind_m != null and ind_m.get_surface_count() > 0:
			var imi := MeshInstance3D.new()
			imi.name = "ind_%d" % si
			imi.layers = KitLighting.INDOOR_LAYER
			imi.mesh = ind_m
			imi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lot_node.add_child(imi)

		var fam_low: String = fam_str.to_lower()
		var skip_col: bool = non_struct or fam_low.contains("door") or fam_low.contains("water") or fam_low.contains("valance") or fam_low.contains("curtain") or fam_low.contains("rope")
		if not skip_col:
			_append_kit_collision_faces(col_faces, surf.get("arrays", []) as Array, lmeta, extra_gate_clears)

	if col_faces.size() >= 3:
		var sb := StaticBody3D.new()
		sb.name = "Body"
		sb.set_meta("krator_piece_record", rec)
		var cs := CollisionShape3D.new()
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(col_faces)
		cs.shape = shape
		sb.add_child(cs)
		lot_node.add_child(sb)

	var fnt_list: Array = lmeta.get("fountains", []) as Array if lmeta.get("fountains") is Array else []
	if not fnt_list.is_empty():
		var fnt_node: Node3D = KratorKitFountains.build_fountains_for_proto(fnt_list, 150.0)
		if fnt_node != null:
			lot_node.add_child(fnt_node)

	if not lmeta.is_empty() and ((lmeta.get("fixtures", []) as Array).size() > 0 or bool(lmeta.get("enclosed", false))):
		KitLighting.add_building_lights(town_light_rig, {
			"id": lot_id,
			"kit_id": "jimjam",
			"culture": "jimjam",
			"piece_key": piece_key,
			"transform": lot_xf,
			"lighting": lmeta,
		})

	if not lmeta.is_empty() and citadel.door_rig != null and not citadel.door_rig.is_empty():
		var door_lmeta: Dictionary = lmeta.duplicate(true)
		if door_lmeta.get("portals") is Array:
			var fixed_portals: Array = []
			for pv: Variant in (door_lmeta["portals"] as Array):
				if pv is Dictionary:
					var pd_fix: Dictionary = (pv as Dictionary).duplicate(true)
					# In `jj_caravanserai`, `kit_pack` captured the 2.88x3.95 m cell alcove card instead of `jjDoor(..., 1.1, 2.3)`!
					if piece_key == "jj_caravanserai" and float(pd_fix.get("w", 1.1)) > 2.0:
						var pos_a: Array = pd_fix.get("pos", [0.0, 0.0, 0.0]) as Array
						var pyaw: float = float(pd_fix.get("yaw", 0.0))
						var pu := Vector3(cos(pyaw), 0.0, -sin(pyaw))
						pd_fix["w"] = 1.12
						pd_fix["h"] = 2.32
						pd_fix["pair"] = false
						pd_fix["hinge"] = [float(pos_a[0]) - pu.x * 0.56, float(pos_a[1]), float(pos_a[2]) - pu.z * 0.56]
					fixed_portals.append(pd_fix)
			door_lmeta["portals"] = fixed_portals
		var added_d: Array = KratorKitDoors.add_building_doors(citadel.door_rig, {
			"id": lot_id,
			"kit_id": "jimjam",
			"culture": "jimjam",
			"piece_key": piece_key,
			"building_name": display_name,
			"transform": lot_xf,
			"lighting": door_lmeta,
		}, true)
		citadel.stats["doors"] = int(citadel.stats.get("doors", 0)) + added_d.size()

	stats["town_buildings"] = int(stats["town_buildings"]) + 1
	stats["kit_tris"] = int(stats["kit_tris"]) + tri_sum
	return lot_node


static func _append_kit_collision_faces(out_faces: PackedVector3Array, arrays: Array, lmeta: Dictionary, extra_clears: Array) -> void:
	if arrays.is_empty() or not (arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var IDX: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] as PackedInt32Array if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var n_tri: int = int(IDX.size() / 3) if IDX.size() > 0 else int(V.size() / 3)
	if n_tri <= 0 or n_tri > 45000:
		return

	var doors: Array = []
	for p_v: Variant in (lmeta.get("portals", []) as Array):
		var pd: Dictionary = p_v as Dictionary
		if str(pd.get("kind", "")) == "door" and (pd.get("pos") is Array) and (pd["pos"] as Array).size() >= 3:
			var pa: Array = pd["pos"] as Array
			var clear_r: float = maxf(0.90, float(pd.get("w", 1.3)) * 0.56)
			doors.append([Vector3(float(pa[0]), float(pa[1]), float(pa[2])), maxf(2.0, float(pd.get("h", 2.3))), clear_r, false])
	for ec_v: Variant in extra_clears:
		if ec_v is Vector3:
			doors.append([ec_v as Vector3, 6.5, 4.2, true])

	for ti: int in n_tri:
		var i0: int = IDX[ti * 3] if IDX.size() > 0 else ti * 3
		var i1: int = IDX[ti * 3 + 1] if IDX.size() > 0 else ti * 3 + 1
		var i2: int = IDX[ti * 3 + 2] if IDX.size() > 0 else ti * 3 + 2
		var va: Vector3 = V[i0]
		var vb: Vector3 = V[i1]
		var vc: Vector3 = V[i2]
		if not doors.is_empty():
			var nrm: Vector3 = (vb - va).cross(vc - va)
			var nlen: float = nrm.length()
			if nlen > 1e-6:
				var abs_ny: float = absf(nrm.y / nlen)
				var tri_area: float = nlen * 0.5
				var ty0: float = minf(va.y, minf(vb.y, vc.y))
				var ty1: float = maxf(va.y, maxf(vb.y, vc.y))
				var tx0: float = minf(va.x, minf(vb.x, vc.x))
				var tx1: float = maxf(va.x, maxf(vb.x, vc.x))
				var tz0: float = minf(va.z, minf(vb.z, vc.z))
				var tz1: float = maxf(va.z, maxf(vb.z, vc.z))
				var is_wall_or_lip: bool = abs_ny < 0.68
				var is_thin_trim: bool = (abs_ny >= 0.68 and tri_area < 0.65)
				var skip_tri: bool = false
				for dv: Variant in doors:
					var da: Array = dv as Array
					var dp_v: Vector3 = da[0] as Vector3
					var dh_v: float = float(da[1])
					var dr_v: float = float(da[2])
					var is_gate_tunnel: bool = bool(da[3])
					var d_aabb_xz: float = Vector2(clampf(dp_v.x, tx0, tx1) - dp_v.x, clampf(dp_v.z, tz0, tz1) - dp_v.z).length()
					if is_gate_tunnel:
						if ty1 > dp_v.y + 0.14 and ty0 < dp_v.y + dh_v - 0.04 and d_aabb_xz < dr_v:
							skip_tri = true
							break
					elif is_wall_or_lip:
						if ty1 > dp_v.y + 0.06 and ty0 < dp_v.y + dh_v - 0.04 and d_aabb_xz < dr_v:
							skip_tri = true
							break
					elif is_thin_trim:
						if ty0 > dp_v.y - 0.08 and ty1 < dp_v.y + 0.55 and d_aabb_xz < dr_v:
							skip_tri = true
							break
				if skip_tri:
					continue
		out_faces.append(va)
		out_faces.append(vb)
		out_faces.append(vc)


func _build_optics_smithy(parent: Node3D, pos: Vector3) -> void:
	# Walkable Open-Arcade Calamine Brass & Telescope-Lens Wind-Furnace Guild (`Birāsu Giḷāsu Kiḷnu`)!
	var grp: Node3D = citadel._make_record_group(parent, "sw_optics_smithy", "Birāsu Giḷāsu Kiḷnu (Brass & Optics Wind-Furnace)", "jj_smithy", pos, 13.0, 12.0, 9.5, 0, true) as Node3D
	citadel._add_box(grp, Vector3(0.0, 0.10, 0.0), Vector3(12.2, 0.20, 11.2), "interior_paving", true)
	citadel._add_box(grp, Vector3(5.5, 2.8, 0.0), Vector3(1.0, 5.6, 9.0), "brick_dark", true)
	citadel._add_box(grp, Vector3(0.0, 2.8, -5.0), Vector3(12.0, 5.6, 1.0), "brick_dark", true)
	citadel._add_box(grp, Vector3(0.0, 2.8, 5.0), Vector3(12.0, 5.6, 1.0), "brick_dark", true)
	citadel._add_box(grp, Vector3(-5.5, 2.8, -3.35), Vector3(1.0, 5.6, 2.3), "band_brick", true)
	citadel._add_box(grp, Vector3(-5.5, 2.8, 3.35), Vector3(1.0, 5.6, 2.3), "band_brick", true)
	citadel._add_box(grp, Vector3(-5.5, 4.9, 0.0), Vector3(0.98, 1.4, 4.4), "marble", true)
	citadel._add_box(grp, Vector3(0.0, 5.8, 0.0), Vector3(12.6, 0.45, 11.6), "marble", true)
	citadel._add_cyl(grp, Vector3(3.4, 8.2, -2.4), 0.62, 0.95, 5.2, 12, "band_brick", true)
	citadel._add_cyl(grp, Vector3(3.4, 8.2, 2.4), 0.62, 0.95, 5.2, 12, "band_brick", true)

	interiors.build_banded_brick_hearth(grp, Vector3(4.5, 0.20, -1.8), -PI * 0.5, 5.4, citadel.dynamic_fire_lights)
	interiors._box(grp, Vector3(0.6, 0.96, 2.4), Vector3(3.2, 0.08, 1.2), "timber_warm", true)
	for lx: float in [-0.8, 2.0]:
		interiors._box(grp, Vector3(lx, 0.56, 2.4), Vector3(0.12, 0.76, 1.05), "timber_dark")
	interiors._cyl(grp, Vector3(0.1, 1.06, 2.4), 0.34, 0.34, 0.07, 18, "lens_glass")
	interiors._cyl(grp, Vector3(1.2, 1.16, 2.3), 0.14, 0.11, 1.85, 14, "brass", Vector3(0.0, 0.25, PI * 0.5))

	var awn: MeshInstance3D = citadel._add_box(grp, Vector3(-7.5, 3.45, 0.0), Vector3(3.4, 0.12, 9.6), "awning_teal", false) as MeshInstance3D
	awn.rotation.z = 0.22
	for pz2: float in [-4.4, 4.4]:
		citadel._add_cyl(grp, Vector3(-9.0, 1.52, pz2), 0.07, 0.08, 3.04, 8, "timber_dark", false)
	citadel._spawn_sign_board(grp, "Birāsu Giḷāsu Kiḷnu.", Vector3(-6.2, 4.65, 0.0), -PI * 0.5)
	stats["town_buildings"] = int(stats["town_buildings"]) + 1


func _build_bazaar_stall(parent: Node3D, pos: Vector3, yaw_r: float, red_stripe: bool, seed_i: int) -> void:
	# Uses the genuine packed `jj_furn_market_stall#0` Jimjam kit market stall (`jimjam.glb`), stocked with Priestly & Caravan wares!
	var st: Node3D = _spawn_jimjam_kit_piece(parent, "sw_stall_%d" % seed_i, "Jimjam Bazaar Stall", "jj_furn_market_stall", pos, yaw_r, false)
	if st == null:
		st = Node3D.new()
		st.position = pos
		st.rotation.y = yaw_r
		parent.add_child(st)
		citadel._add_box(st, Vector3(0.0, 0.86, 0.0), Vector3(4.2, 0.07, 1.55), "timber_warm", true)
		var roof: MeshInstance3D = citadel._add_box(st, Vector3(0.0, 2.88, 0.05), Vector3(4.5, 0.10, 2.4), "awning_red" if red_stripe else "awning_teal", false) as MeshInstance3D
		roof.rotation.x = 0.19
	else:
		# Don't double-count market stalls as full buildings
		stats["town_buildings"] = int(stats["town_buildings"]) - 1

	# Stock counter with Palm-Leaf Almanacs, Brass Astrolabes, Saffron Spice Bowls & Silk Bolts!
	if seed_i % 3 == 0:
		for ax: float in [-1.1, -0.35, 0.35, 1.1]:
			interiors._box(st, Vector3(ax, 0.96, 0.0), Vector3(0.36, 0.08, 0.28), "palm_paper")
	elif seed_i % 3 == 1:
		for bx: float in [-1.0, 0.0, 1.0]:
			interiors._cyl(st, Vector3(bx, 0.98, 0.0), 0.20, 0.13, 0.12, 12, "terracotta_pot")
			interiors._sphere(st, Vector3(bx, 1.06, 0.0), 0.16, "robe_saffron" if bx <= 0.0 else "robe_crimson", Vector3(1.0, 0.55, 1.0))
	else:
		interiors._torus(st, Vector3(-0.85, 1.12, 0.0), 0.15, 0.18, "brass", Vector3(0.0, 0.3, PI * 0.5))
		interiors._box(st, Vector3(0.4, 0.98, 0.0), Vector3(0.80, 0.12, 0.50), "silk_turquoise")
		interiors._box(st, Vector3(1.15, 0.98, 0.0), Vector3(0.60, 0.12, 0.50), "silk_rose")

	stats["bazaar_stalls"] = int(stats["bazaar_stalls"]) + 1
