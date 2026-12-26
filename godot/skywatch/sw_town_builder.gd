extends RefCounted
## Builds Skywatch's Expanded, Fully-Walled Caravan Town (`Karavan-Peṭ`, `192 x 168 m`, `x = -96..+96, z = +168..+336 m`),
## the Sweeping Royal Jimjam Pass Highway (`z = +336..+530 m`), and Outlying Irrigated Alpine Farms & Orchards
## using AUTHENTIC PACKED JIMJAM KIT BUILDINGS (`res://data/kits/jimjam.glb` via `KratorMultikitCity` + `KratorKmat`):
## - Complete 4-Sided Modular Town Wall (`4` `jj_wall_corner`s, `4` walkable twin-spire `jj_wall_gate`s, `8` `jj_wall_tower`s, `52` `jj_wall_seg`s)
## - Monumental 57x72 m Jimjam Courtyard Caravanserai (`jj_caravanserai#0`), Coaching Inn (`jj_inn#0`), Customs Warehouse (`jj_warehouse_a#0`), & Kacheri Court (`jj_court#0`)
## - Multi-storey Chai & Caravan Inn (`jj_tavern#0`), Bonded Granaries (`jj_granary#0`), & 3 Grain Windmills (`jj_windmill#0`)
## - Full Bazaar Row of 8 bespoke Jimjam Trade Shops + Walkable Calamine Brass & Telescope-Optics Wind-Furnace Guild (`Birāsu Giḷāsu Kiḷnu.`)
## - Grand Courtyard Havelis (`jj_house_rich_a/b/c`) & Townhouses (`jj_house_mid_a/b/c`, `jj_house_poor_a/b/c`) + 16 `jj_furn_market_stall` stalls
## - Outlying West, East & South-Highway Farmsteads (`6` `jj_farmhouse_a/b`s + `15` irrigated `jj_farm_field` plots) planted with MultiMesh Frostoat, Goldroot & Snowpotato crops!

const KitLighting := preload("res://krator/kit_lighting.gd")
const SkywatchTerrainFlora := preload("res://skywatch/sw_terrain_flora.gd")

var citadel: RefCounted = null
var mat_lib: RefCounted = null
var interiors: RefCounted = null
var kit_builder: KratorMultikitCity = null
var town_light_rig: Dictionary = {}
var town_smoke_rig: Dictionary = {}
var _proto_build_cache: Dictionary = {}
var _mmi_batches: Dictionary = {}
var moot_dressing_node: Node3D = null
var moot_cairn_nodes: Array = [] # [{idx, root, body, north_mount, south_mount, pos}]

const BATCHED_KIT_KEYS: Array[String] = [
	"jj_wall_seg", "jj_wall_tower", "jj_wall_corner", "jj_wall_gate", "jj_wall_watergate",
	"jj_farm_field", "jj_furn_market_stall",
]

var stats: Dictionary = {
	"town_buildings": 0,
	"wall_pieces": 0,
	"bazaar_stalls": 0,
	"farmsteads": 0,
	"farm_fields": 0,
	"crop_clumps": 0,
	"moot_cairns": 0,
	"townsfolk": 0,
	"kit_tris": 0,
}

const WALL_X_W := -108.0
const WALL_X_E := 108.0
const WALL_Z_N := 168.0
const WALL_Z_S := 336.0
const WALL_SEG := 12.0

const NEEDED_PROTOS: Array[String] = [
	"jj_wall_corner", "jj_wall_gate", "jj_wall_tower", "jj_wall_seg", "jj_wall_watergate",
	"jj_caravanserai", "jj_inn", "jj_warehouse_a", "jj_court",
	"jj_shop_jeweler", "jj_granary", "jj_shop_alchemy", "jj_shop_spice",
	"jj_shop_textiles", "jj_tavern", "jj_shop_food", "jj_shop_general",
	"jj_shop_weapons", "jj_shop_armor", "jj_house_rich_a", "jj_house_rich_b",
	"jj_house_rich_c", "jj_house_mid_a", "jj_house_mid_b", "jj_house_mid_c",
	"jj_house_poor_a", "jj_house_poor_b", "jj_house_poor_c", "jj_windmill",
	"jj_farmhouse_a", "jj_farmhouse_b", "jj_farm_field", "jj_furn_market_stall",
]


## the few pieces the town borrows from other packs, loaded into the same builder under their own kit's key: the Queue 3
## transshipment yard's yak & pony draft-switch stables from the highland-rustic pack (the town is three parts rustic)
const EXTRA_KIT_PROTOS: Array[String] = ["highlands-rustic:hl_rus_caravan_stables"]


func _load_extra_kit_protos() -> void:
	if kit_builder == null:
		return
	var want: Dictionary = {}
	for ek: String in EXTRA_KIT_PROTOS:
		want[ek + "#0"] = true
	kit_builder.only_protos = want
	for ek2: String in EXTRA_KIT_PROTOS:
		kit_builder.ensure_kit(ek2.get_slice(":", 0))
	kit_builder.only_protos = {}


var piece_marks: Dictionary = {}      # "piece#variant" -> what its kit says of it (tools/kit_pack.py, `marks`)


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
		piece_marks[pkey] = pmeta.get("marks", [])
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
					var m_rname: String = mat.resource_name.to_lower() if mat != null else ""
					# Skip legacy baked sphere-puff smoke meshes (`jimjam.mat` BLEND); replaced by `KratorChimneySmoke` shader!
					if m_rname.ends_with(".mat") or m_rname.contains("smoke"):
						s_idx += 1
						continue
					if (pkey == "jj_shop_food#0" or pkey == "jj_shop_alchemy#0") and bool(s_meta.get("glass", false)) and s_meta.get("fam", null) == null:
						s_idx += 1
						continue
					var arrays: Array = msh.surface_get_arrays(si)
					if mat is ShaderMaterial and (mat as ShaderMaterial).has_meta("srgb_vcol") and arrays[Mesh.ARRAY_COLOR] is PackedColorArray:
						var cols: PackedColorArray = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
						for ci: int in cols.size():
							cols[ci] = cols[ci].srgb_to_linear()
						arrays[Mesh.ARRAY_COLOR] = cols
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
	_load_extra_kit_protos()
	town_light_rig = KitLighting.create_rig(town_root, "TownKitLights")
	town_smoke_rig = KratorChimneySmoke.create_rig(town_root, "TownChimneySmoke")

	# 1. Complete 4-Sided Modular Town Wall (`192 x 168 m`, `x = -96..+96, z = +168..+336`) + 4 Walkable Twin-Spire Gates!
	var wall_grp := Node3D.new()
	wall_grp.name = "TownFortifications"
	town_root.add_child(wall_grp)
	_build_full_perimeter_walls(wall_grp, placards_root, y0)

	# 2. Authentic 57x72 m Jimjam Courtyard Caravanserai (`jj_caravanserai#0`, 149k tris!) on East Side of Bazaar Avenue!
	# Rotated `-PI * 0.5` so `+Z` front portal (`+37.3 m` local -> `x = 53.0 - 37.3 = +15.7 m`) opens straight West onto the Bazaar Highway!
	var serai_node: Node3D = _spawn_jimjam_kit_piece(
		town_root,
		"sw_caravanserai",
		"Raja-Pāsu Karavan-Hōlh (Royal Courtyard Caravanserai)",
		"jj_caravanserai",
		Vector3(53.0, y0, 234.0),
		-PI * 0.5,
		true,
		[Vector3(0.0, 0.0, 36.0), Vector3(0.0, 0.0, 31.0), Vector3(0.0, 0.0, 26.5), Vector3(0.0, 0.0, 21.0)]
	)
	if serai_node != null:
		citadel._spawn_sign_board(serai_node, "Raja-Pāsu Karavan-Hōlh.", Vector3(0.0, 7.6, 37.45), 0.0)
		interiors.add_bordered_rug(serai_node, Vector3(-8.5, 0.08, 6.5), 2.8, 4.4, 0.0, "rug_crimson")
		interiors.add_bordered_rug(serai_node, Vector3(8.5, 0.08, 6.5), 2.8, 4.4, 0.0, "rug_saffron")
		interiors.build_takht_divan(serai_node, Vector3(-8.5, 0.08, 6.5), PI * 0.5)
		interiors.build_takht_divan(serai_node, Vector3(8.5, 0.08, 6.5), -PI * 0.5)
		interiors.build_water_jars_stand(serai_node, Vector3(-6.0, 0.08, 18.0), 0.0)
	citadel._spawn_placard(placards_root, "Raja-Pāsu Karavan-Hōlh", "Authentic Jimjam Courtyard Caravanserai", Vector3(46.0, y0 + 25.5, 234.0))
	_build_serai_cart_yard_dressing(town_root, y0)

	# 3. East-North Optics Guild, Spring Hammam & Mansion Ward + East-South Magistracy, Rivet & Yak Tavern, Telegraph & Customs Ward
	# (`x = +96` East Ring Road & `z = 276` East Gate Boulevard kept 100% unobstructed!)
	_build_optics_smithy(town_root, Vector3(23.0, y0, 183.0))
	_build_spring_hammam(town_root, Vector3(56.0, y0, 183.5))
	_spawn_jimjam_kit_piece(town_root, "sw_shop_jeweler", "Astrolabe & Precision Brass Jeweler", "jj_shop_jeweler", Vector3(19.5, y0, 197.0), -PI * 0.5, false)
	var ry_node: Node3D = _spawn_jimjam_kit_piece(town_root, "sw_rivet_yak_tavern", "Rivettu Yākku Hausu (The Rivet & Yak — BF-01 Salvage Tavern)", "jj_tavern", Vector3(24.5, y0, 294.0), -PI * 0.5, true)
	if ry_node != null:
		citadel._spawn_sign_board(ry_node, "Rivettu Yākku Hausu.", Vector3(0.0, 5.2, 8.2), 0.0)
		interiors.build_takht_divan(ry_node, Vector3(4.2, 0.63, -5.0), PI * 0.5)
		interiors.build_takht_divan(ry_node, Vector3(2.0, 0.63, -5.0), PI * 0.5)
	var tg_node: Node3D = _spawn_jimjam_kit_piece(town_root, "sw_bronze_telegraph_hall", "Pāsu Tanti Hōlh (PN-08 Pioneers Telegraph & Dispatch Hall)", "jj_shop_general", Vector3(46.0, y0, 291.5), PI, true)
	if tg_node != null:
		citadel._spawn_sign_board(tg_node, "Pāsu Tanti Hōlh.", Vector3(0.0, 4.4, 4.4), 0.0)
		citadel._add_cyl(tg_node, Vector3(0.0, 7.8, 0.0), 0.10, 0.14, 4.6, 8, "brass_dark", false)
	var court_node: Node3D = _spawn_jimjam_kit_piece(town_root, "sw_magistrate_court", "Pass-Magistrate's Kacheri Court", "jj_court", Vector3(31.0, y0, 313.5), -PI * 0.5, true)
	if court_node != null:
		citadel._spawn_sign_board(court_node, "Raja-Pāsu Kachēri.", Vector3(0.0, 6.4, 13.2), 0.0)
	_spawn_jimjam_kit_piece(town_root, "sw_customs_warehouse", "Royal Pass Bonded Customs Warehouse", "jj_warehouse_a", Vector3(68.0, y0, 299.0), PI, false)

	# 4. West Side of Main Bazaar Avenue (`facing +PI * 0.5` East onto the cobbled street; `z = 266.5..285.5` kept wide open for West Gate Boulevard!):
	var west_avenue_lots: Array = [
		["sw_apothecary", "Golhdu-Rūttu Hausu (Goldroot Apothecary)", "jj_shop_alchemy", Vector3(-18.5, y0, 179.0), PI * 0.5],
		["sw_shop_spice", "Saffron & Star-Anise Spice Vault", "jj_shop_spice", Vector3(-18.5, y0, 189.0), PI * 0.5],
		["sw_shop_textiles", "Silk & Dome-Velvet Weavers", "jj_shop_textiles", Vector3(-19.0, y0, 199.0), PI * 0.5],
		["sw_chai_tavern", "Chai Karavan Hausu (Chai & Caravan Inn)", "jj_tavern", Vector3(-26.5, y0, 215.0), PI * 0.5],
		["sw_shop_food", "Tandoor Flatbread & Chai Kitchen", "jj_shop_food", Vector3(-19.0, y0, 233.0), PI * 0.5],
		["sw_shop_general", "High-Pass Expedition Provisioner", "jj_shop_general", Vector3(-19.0, y0, 244.5), PI * 0.5],
		["sw_shop_weapons", "Caravan Escort Bladesmith", "jj_shop_weapons", Vector3(-19.0, y0, 256.5), PI * 0.5],
		["sw_shop_armor", "Calamine Brass & Leather Outfitter", "jj_shop_armor", Vector3(-42.0, y0, 259.5), 0.0],
		["sw_pilgrim_inn", "Sēvan-Stār Coaching Inn & Pilgrim Hostel", "jj_inn", Vector3(-34.0, y0, 307.0), PI * 0.5],
		["sw_north_teamster_serai", "Uttara Karavan-Hōlh (North Teamsters' & Drovers' Hostel)", "jj_inn", Vector3(-74.0, y0, 224.0), PI * 0.5],
	]
	for wl_v: Variant in west_avenue_lots:
		var wl: Array = wl_v as Array
		var w_id: String = str(wl[0])
		var w_node: Node3D = _spawn_jimjam_kit_piece(town_root, w_id, str(wl[1]), str(wl[2]), wl[3] as Vector3, float(wl[4]), w_id in ["sw_chai_tavern", "sw_pilgrim_inn", "sw_north_teamster_serai"])
		if w_node != null and w_id == "sw_chai_tavern":
			citadel._spawn_sign_board(w_node, "Chai Karavan Hausu.", Vector3(0.0, 5.2, 8.2), 0.0)
			interiors.build_takht_divan(w_node, Vector3(4.2, 0.63, -5.0), PI * 0.5)
			interiors.build_takht_divan(w_node, Vector3(2.0, 0.63, -5.0), PI * 0.5)
		elif w_node != null and w_id == "sw_apothecary":
			citadel._spawn_sign_board(w_node, "Golhdu-Rūttu Hausu.", Vector3(0.0, 4.4, 4.2), 0.0)
		elif w_node != null and w_id == "sw_pilgrim_inn":
			citadel._spawn_sign_board(w_node, "Sēvan-Stār Hōttalh.", Vector3(0.0, 6.2, 18.8), 0.0)
		elif w_node != null and w_id == "sw_north_teamster_serai":
			citadel._spawn_sign_board(w_node, "Uttara Karavan-Hōlh.", Vector3(0.0, 6.2, 18.8), 0.0)

	# 5. Expanded Residential Wards (30 Courtyard Havelis & Townhouses inside `x = -84..+84`, keeping `x = ±96` Ring Roads 100% clear!)
	var residential_lots: Array = [
		["sw_haveli_west", "Lord High Astrologer's Town Haveli", "jj_house_rich_a", Vector3(-72.0, y0, 190.0), PI * 0.5],
		["sw_haveli_east", "Royal Factor's Turret Haveli", "jj_house_rich_c", Vector3(78.0, y0, 189.0), -PI * 0.5],
		["sw_haveli_nw", "Pass-Syndic's Cedar-Gate Haveli", "jj_house_rich_b", Vector3(-49.0, y0, 185.0), PI * 0.5],
		["sw_haveli_sw", "South-Ward Bullion Broker's Haveli", "jj_house_rich_a", Vector3(-76.0, y0, 297.0), PI * 0.5],
		["sw_haveli_se", "East-Ward Spice-Syndic's Haveli", "jj_house_rich_b", Vector3(82.0, y0, 298.0), -PI * 0.5],
		["sw_townhouse_0", "Chief Ephemeris-Factor's Haveli", "jj_house_rich_c", Vector3(-49.0, y0, 204.0), PI * 0.5],
		["sw_townhouse_1", "Master Lens-Grinder's House", "jj_house_mid_c", Vector3(-35.0, y0, 182.0), PI * 0.5],
		["sw_townhouse_2", "Synodical Scribe's Townhouse", "jj_house_mid_a", Vector3(-45.0, y0, 224.0), PI * 0.5],
		["sw_townhouse_3", "Caravan Dragoman's Tower-House", "jj_house_mid_b", Vector3(-45.0, y0, 240.0), PI * 0.5],
		["sw_townhouse_4", "Copper-Brazier Artisan House", "jj_house_mid_a", Vector3(-74.0, y0, 250.0), 0.0],
		["sw_townhouse_5", "Muleteer's Ochre Cottage", "jj_house_poor_a", Vector3(-58.0, y0, 259.5), 0.0],
		["sw_town_granary", "Bonded Caravan Granary", "jj_granary", Vector3(-56.0, y0, 296.0), PI],
		["sw_townhouse_6", "Mountain Guide's Dwelling", "jj_house_poor_b", Vector3(-78.0, y0, 316.0), PI * 0.5],
		["sw_townhouse_9", "Convoy Farrier's House", "jj_house_mid_c", Vector3(-60.0, y0, 316.0), 0.0],
		["sw_townhouse_7", "Spring-Keeper's Terracotta House", "jj_house_poor_c", Vector3(39.0, y0, 182.0), -PI * 0.5],
		["sw_townhouse_8", "Lamp-Oil & Wax Chandler's House", "jj_house_mid_b", Vector3(41.0, y0, 196.0), -PI * 0.5],
		["sw_townhouse_10", "Customs Clerk's Cottage", "jj_house_poor_a", Vector3(54.0, y0, 316.5), PI],
		["sw_townhouse_11", "Toll-Guard's Terracotta House", "jj_house_poor_c", Vector3(68.0, y0, 316.5), PI],
		["sw_townhouse_12", "Almanac Woodblock-Cutter's House", "jj_house_mid_a", Vector3(62.0, y0, 198.0), -PI * 0.5],
		["sw_townhouse_13", "Qiviut-Felt Fuller's House", "jj_house_mid_b", Vector3(-82.0, y0, 206.0), PI * 0.5],
		["sw_townhouse_14", "Yak-Drover's Courtyard House", "jj_house_mid_c", Vector3(-82.0, y0, 240.0), PI * 0.5],
		["sw_townhouse_15", "Pack-Saddle Harness Maker's Cottage", "jj_house_poor_b", Vector3(-82.0, y0, 259.0), 0.0],
		["sw_townhouse_16", "Salt-Weigher's Brick House", "jj_house_mid_a", Vector3(-46.0, y0, 316.0), 0.0],
		["sw_townhouse_17", "Telegraph Lineman's Dwelling", "jj_house_poor_a", Vector3(82.0, y0, 316.5), PI],
		["sw_townhouse_18", "Calamine Smelter's House", "jj_house_mid_b", Vector3(80.0, y0, 202.0), -PI * 0.5],
		["sw_townhouse_19", "Chai-Roaster's Courtyard House", "jj_house_mid_c", Vector3(-35.0, y0, 196.0), PI * 0.5],
		["sw_townhouse_20", "Quarry-Mason's Cottage", "jj_house_poor_c", Vector3(-20.0, y0, 290.5), PI * 0.5],
		["sw_townhouse_21", "Night-Watchman's Cottage", "jj_house_poor_b", Vector3(-20.0, y0, 320.0), PI * 0.5],
		["sw_townhouse_22", "Water-Carrier's Dwelling", "jj_house_poor_a", Vector3(19.5, y0, 320.0), -PI * 0.5],
	]
	for rl_v: Variant in residential_lots:
		var rl: Array = rl_v as Array
		_spawn_jimjam_kit_piece(town_root, str(rl[0]), str(rl[1]), str(rl[2]), rl[3] as Vector3, float(rl[4]), false)

	# 6. Twenty-Four Authentic Jimjam Kit Market Stalls (`16` Main Bazaar + `8` Gate-Boulevard Stalls clear of `12 m` cart lanes!)
	var west_stall_zs: Array = [178.0, 192.0, 206.0, 232.0, 250.0, 262.5, 290.0, 310.0]
	var east_stall_zs: Array = [178.0, 192.0, 206.0, 217.0, 256.0, 263.5, 292.0, 312.0]
	for si: int in west_stall_zs.size():
		_build_bazaar_stall(town_root, Vector3(-8.8, y0, float(west_stall_zs[si])), PI * 0.5, si % 2 == 0, si)
		_build_bazaar_stall(town_root, Vector3(8.8, y0, float(east_stall_zs[si])), -PI * 0.5, si % 2 == 1, si + 8)
	var blvd_stall_xs: Array = [-66.0, -34.0, 34.0, 66.0]
	for bi_s: int in blvd_stall_xs.size():
		var bsx: float = float(blvd_stall_xs[bi_s])
		_build_bazaar_stall(town_root, Vector3(bsx, y0, 267.6), 0.0, bi_s % 2 == 0, 16 + bi_s * 2)
		_build_bazaar_stall(town_root, Vector3(bsx, y0, 284.4), PI, bi_s % 2 == 1, 17 + bi_s * 2)

	# 7. Public Masonry Town Wells (`DRINK` water sources) + Warm Bazaar & Cross-Avenue Street Lanterns
	_build_public_well(town_root, "sw_well_north", "North Bazaar Windlass Well", Vector3(-10.5, y0, 221.5))
	_build_public_well(town_root, "sw_well_south", "South Crossroads Public Well", Vector3(11.5, y0, 283.5))
	_build_public_well(town_root, "sw_well_west", "West Teamster Ring-Road Well", Vector3(-87.5, y0, 268.0))
	_build_public_well(town_root, "sw_well_east", "East Caravanserai Ring-Road Well", Vector3(88.5, y0, 268.0))
	var li_bz: int = 0
	for lz: float in [176.0, 194.0, 212.0, 230.0, 248.0, 266.0, 286.0, 306.0, 326.0]:
		citadel._spawn_lantern(town_root, Vector3(-6.6, y0, lz), li_bz % 2 == 0)
		citadel._spawn_lantern(town_root, Vector3(6.6, y0, lz), li_bz % 2 == 1)
		li_bz += 1
	for lx_ew: float in [-90.0, -58.0, -26.0, 26.0, 58.0, 90.0]:
		citadel._spawn_lantern(town_root, Vector3(lx_ew, y0, 269.5), true)

	# 8. Outlying Royal Jimjam Pass Highway, South *Pēṭṭai* Caravan Kraal, Farmsteads, Irrigated Fields & Year-Round NW *Silent Cairn Meadow*!
	var rural_grp := Node3D.new()
	rural_grp.name = "OutlyingFarmsAndHighway"
	town_root.add_child(rural_grp)
	_build_highway_and_outlying_farms(rural_grp, people_root, placards_root)
	_build_south_highway_kraal(rural_grp, placards_root)
	_build_nw_silent_cairn_meadow(town_root, placards_root)

	_flush_batched_kit_multimeshes(town_root)
	KitLighting.update_rig(town_light_rig, Vector3(0.0, 12.0, 250.0), 0.35, KitLighting.MODE_AUTO, 0.0)
	citadel._spawn_placard(placards_root, "Karavan-Pet · Mirkettu-Mārkettu", "Walled Jimjam Caravan Town, Mesa-Entrance Perimeter & Bazaar", Vector3(0.0, y0 + 18.0, 246.0))


func _build_serai_cart_yard_dressing(parent: Node3D, y0: float) -> void:
	var grp := citadel._make_record_group(parent, "sw_serai_cart_yard", "Raja-Pāsu Serai Teamster Cart Yard", "sw_cart_yard", Vector3(104.2, y0, 214.0), 6.0, 40.0, 2.8, 0, false) as Node3D
	# Teamster sign board & masonry trough/hitching rail well clear of all East Ring (x=100.3) and courtyard (x=65.5) cart bays
	citadel._spawn_sign_board(grp, "Karavan Vākana-Yārdu.", Vector3(0.0, 2.35, -14.0), -PI * 0.5)
	for tz: float in [-14.0, -4.0, 8.0]:
		citadel._add_box(grp, Vector3(0.15, 0.28, tz), Vector3(0.65, 0.52, 2.10), "interior_ashlar", false)
		citadel._add_box(grp, Vector3(0.15, 0.50, tz), Vector3(0.46, 0.14, 1.88), "lens_glass", false)
	for pz: float in [-18.0, -8.0, 2.0, 14.0]:
		citadel._add_cyl(grp, Vector3(-0.35, 0.65, pz), 0.07, 0.09, 1.30, 8, "timber_dark", false)
	citadel._add_box(grp, Vector3(-0.35, 1.05, -2.0), Vector3(0.08, 0.08, 32.0), "timber_warm", false)


func _build_public_well(parent: Node3D, well_id: String, title_s: String, pos: Vector3) -> void:
	var grp: Node3D = citadel._make_record_group(parent, well_id, title_s, "jj_well", pos, 3.4, 3.4, 3.6, 0, false) as Node3D
	citadel._add_cyl(grp, Vector3(0.0, 0.14, 0.0), 1.65, 1.75, 0.28, 12, "interior_paving", true)
	citadel._add_cyl(grp, Vector3(0.0, 0.62, 0.0), 1.08, 1.16, 0.82, 10, "band_brick", true)
	citadel._add_cyl(grp, Vector3(0.0, 1.06, 0.0), 1.18, 1.18, 0.12, 10, "marble", true)
	citadel._add_cyl(grp, Vector3(0.0, 0.88, 0.0), 0.82, 0.82, 0.06, 12, "lens_glass", false)
	for sx: float in [-0.94, 0.94]:
		citadel._add_cyl(grp, Vector3(sx, 2.02, 0.0), 0.09, 0.10, 1.90, 8, "timber_dark", false)
	var axle: MeshInstance3D = citadel._add_cyl(grp, Vector3(0.0, 2.55, 0.0), 0.11, 0.11, 1.96, 10, "timber_warm", false) as MeshInstance3D
	axle.rotation.z = PI * 0.5
	citadel._add_cyl(grp, Vector3(0.0, 1.72, 0.0), 0.18, 0.14, 0.30, 10, "brass", false)
	var roof_l: MeshInstance3D = citadel._add_box(grp, Vector3(0.0, 3.18, -0.46), Vector3(2.45, 0.10, 1.22), "awning_teal", false) as MeshInstance3D
	roof_l.rotation.x = 0.42
	var roof_r: MeshInstance3D = citadel._add_box(grp, Vector3(0.0, 3.18, 0.46), Vector3(2.45, 0.10, 1.22), "awning_teal", false) as MeshInstance3D
	roof_r.rotation.x = -0.42


func _build_full_perimeter_walls(wall_grp: Node3D, placards_root: Node3D, y0: float) -> void:
	# 1. Four Outer Town Corner Bastions (`jj_wall_corner` on exact corner joints)
	var corners: Array = [
		["sw_wall_corner_se", "SE Corner Bastion", Vector3(WALL_X_E, y0, WALL_Z_S), 0.0],
		["sw_wall_corner_ne", "NE Corner Bastion", Vector3(WALL_X_E, y0, WALL_Z_N), PI * 0.5],
		["sw_wall_corner_nw", "NW Corner Bastion", Vector3(WALL_X_W, y0, WALL_Z_N), PI],
		["sw_wall_corner_sw", "SW Corner Bastion", Vector3(WALL_X_W, y0, WALL_Z_S), -PI * 0.5],
	]
	for c_v: Variant in corners:
		var ca: Array = c_v as Array
		_spawn_jimjam_kit_piece(wall_grp, str(ca[0]), str(ca[1]), "jj_wall_corner", ca[2] as Vector3, float(ca[3]), false)

	# 2. Four Walkable Twin-Spire City Gates (`jj_wall_gate`, `24 m` = 2 slots; sunk `-0.08 m` so `0.12 m` sill is `+0.04 m` proud!)
	# Note: `sw_wall_gate_north` opens on the NW shoulder (`x = -72, z = 168`), while `x = -48..+48` extends northward
	# to tie directly into the `+28 m` Mesa sandstone cliffs, enclosing the Mesa Stair-Cleft Entrance inside the defensive perimeter!
	var gate_tunnel_clears: Array = [
		[Vector3(0.0, 0.0, -4.6), 6.4, 2.52],
		[Vector3(0.0, 0.0, -1.5), 6.4, 2.52],
		[Vector3(0.0, 0.0, 1.5), 6.4, 2.52],
		[Vector3(0.0, 0.0, 4.6), 6.4, 2.52],
	]
	var gates: Array = [
		["sw_wall_gate_north", "Vān-Kāval Gēttu (NW Cedar & Priory Gate)", Vector3(-72.0, y0 - 0.08, WALL_Z_N), PI, "Vān-Kāval Gēttu."],
		["sw_town_caravan_gate", "Karavan Mirkettu Gēttu (South Royal Highway Gate)", Vector3(0.0, y0 - 0.08, WALL_Z_S), 0.0, "Karavan Mirkettu Gēttu."],
		["sw_wall_gate_west", "Golhdu-Rūttu Gēttu (West Farmstead Gate)", Vector3(WALL_X_W, y0 - 0.08, 276.0), -PI * 0.5, "Golhdu-Rūttu Gēttu."],
		["sw_wall_gate_east", "Sērai Pāsu Gēttu (East Orchard Gate)", Vector3(WALL_X_E, y0 - 0.08, 276.0), PI * 0.5, "Sērai Pāsu Gēttu."],
	]
	for g_v: Variant in gates:
		var ga: Array = g_v as Array
		var g_node: Node3D = _spawn_jimjam_kit_piece(wall_grp, str(ga[0]), str(ga[1]), "jj_wall_gate", ga[2] as Vector3, float(ga[3]), true, gate_tunnel_clears)
		if g_node != null:
			citadel._spawn_sign_board(g_node, str(ga[4]), Vector3(0.0, 11.4, 5.28), 0.0)
			citadel._spawn_lantern(g_node, Vector3(-3.3, 4.2, 4.45), true)
			citadel._spawn_lantern(g_node, Vector3(3.3, 4.2, 4.45), true)
	citadel._spawn_placard(placards_root, "Karavan Mirkettu Gēttu", "South Twin-Spire Gate onto the Royal Jimjam Pass Highway", Vector3(0.0, y0 + 27.0, WALL_Z_S))

	# 3. North Shoulder (`z = 168`, `i_ns in [0, 1, 4, 13..17]`; `x = -48..+48` OPEN into Mesa Bailey!) & South (`z = 336`, `ry = 0.0`) Curtain Runs
	for i_ns: int in range(18):
		var wx: float = WALL_X_W + (float(i_ns) + 0.5) * WALL_SEG
		# North shoulders only outside `|x| > 48` (with NW Gate occupying slots `2, 3` at `x = -84..-60`)
		if i_ns <= 1 or i_ns == 4 or i_ns >= 13:
			_spawn_jimjam_kit_piece(wall_grp, "sw_wall_n_%d" % i_ns, "North Shoulder Curtain Wall", "jj_wall_seg", Vector3(wx, y0, WALL_Z_N), PI, false)
		# Full South Town Wall (`18` slots with South Caravan Gate occupying slots `8, 9` at `x = -12..+12`)
		if i_ns != 8 and i_ns != 9:
			_spawn_jimjam_kit_piece(wall_grp, "sw_wall_s_%d" % i_ns, "South Curtain Wall", "jj_wall_seg", Vector3(wx, y0, WALL_Z_S), 0.0, false)
	for tx_b: float in [-48.0, 48.0]:
		var tag_x: String = "w" if tx_b < 0.0 else "e"
		_spawn_jimjam_kit_piece(wall_grp, "sw_wall_tower_n_" + tag_x, "Mesa-Bailey Neck Bastion", "jj_wall_tower", Vector3(tx_b, y0, WALL_Z_N), PI, false)
		_spawn_jimjam_kit_piece(wall_grp, "sw_wall_tower_s_" + tag_x, "South Wall Bastion Tower", "jj_wall_tower", Vector3(tx_b, y0, WALL_Z_S), 0.0, false)

	# 4. West (`x = -96`, `ry = -PI/2`) & East (`x = +96`, `ry = +PI/2`) Lower-Town Curtain Runs (`14` x `12 m` slots; slots `8, 9` = Gate!)
	for j_we: int in range(14):
		if j_we == 8 or j_we == 9:
			continue
		var wz: float = WALL_Z_N + (float(j_we) + 0.5) * WALL_SEG
		_spawn_jimjam_kit_piece(wall_grp, "sw_wall_w_%d" % j_we, "West Curtain Wall", "jj_wall_seg", Vector3(WALL_X_W, y0, wz), -PI * 0.5, false)
		_spawn_jimjam_kit_piece(wall_grp, "sw_wall_e_%d" % j_we, "East Curtain Wall", "jj_wall_seg", Vector3(WALL_X_E, y0, wz), PI * 0.5, false)
	for tz_b: float in [216.0, 312.0]:
		var tag_z: String = "n" if tz_b < 260.0 else "s"
		_spawn_jimjam_kit_piece(wall_grp, "sw_wall_tower_w_" + tag_z, "West Wall Bastion Tower", "jj_wall_tower", Vector3(WALL_X_W, y0, tz_b), -PI * 0.5, false)
		_spawn_jimjam_kit_piece(wall_grp, "sw_wall_tower_e_" + tag_z, "East Wall Bastion Tower", "jj_wall_tower", Vector3(WALL_X_E, y0, tz_b), PI * 0.5, false)

	# 5. Extended Northern Mesa-Entrance Defensive Salients (`x = ±48.0, z = 168 -> 48 m`)!
	# Ties the town's fortifications across the Emerald Stream via two `jj_wall_watergate`s (`z = 120` West, `z = 144` East)
	# directly into the sheer `+28 m` southern sandstone cliffs of the Mesa, enclosing the Natural Arch, Stepwell Kund,
	# Sacred Hearth, and Rock-Cut Mesa Stairway inside one unbroken defensive perimeter!
	_spawn_jimjam_kit_piece(wall_grp, "sw_watergate_west", "West Emerald-Stream Fortified Water-Gate", "jj_wall_watergate", Vector3(-48.0, 1.65, 120.0), -PI * 0.5, true)
	_spawn_jimjam_kit_piece(wall_grp, "sw_watergate_east", "East Emerald-Stream Fortified Water-Gate", "jj_wall_watergate", Vector3(48.0, 1.65, 144.0), PI * 0.5, true)
	citadel._spawn_placard(placards_root, "Kāval-Ārru Water-Gates & Mesa Curtain", "Extended Defensive Walls Enclosing the Stream & Mesa Entrance", Vector3(-48.0, 26.0, 120.0))

	for k_m: int in range(10):
		var mz: float = WALL_Z_N - (float(k_m) + 0.5) * WALL_SEG
		var seg_y: float = (y0 if k_m == 0 else (1.65 if k_m <= 5 else (4.50 if k_m <= 8 else 6.20))) - 0.35
		# West Mesa Curtain (`x = -48.0`, `ry = -PI * 0.5`; slots `3, 4` occupied by `sw_watergate_west` at `z = 120`)
		if k_m != 3 and k_m != 4:
			_spawn_jimjam_kit_piece(wall_grp, "sw_wall_mw_%d" % k_m, "West Mesa-Entrance Curtain Wall", "jj_wall_seg", Vector3(-48.0, seg_y, mz), -PI * 0.5, false)
		# East Mesa Curtain (`x = +48.0`, `ry = +PI * 0.5`; slots `1, 2` occupied by `sw_watergate_east` at `z = 144`)
		if k_m != 1 and k_m != 2:
			_spawn_jimjam_kit_piece(wall_grp, "sw_wall_me_%d" % k_m, "East Mesa-Entrance Curtain Wall", "jj_wall_seg", Vector3(48.0, seg_y, mz), PI * 0.5, false)

	# Step-joint & Mesa-Cliff Anchor Bastion Towers (`z = 156`, `z = 96`, and `z = 48` fused directly into the Mesa cliff!)
	for side_m: Array in [[-48.0, -PI * 0.5, "w"], [48.0, PI * 0.5, "e"]]:
		var mx_b: float = float(side_m[0])
		var myaw_b: float = float(side_m[1])
		var mtag: String = str(side_m[2])
		_spawn_jimjam_kit_piece(wall_grp, "sw_wall_tower_m%s_s" % mtag, "Stream-Bank Curtain Bastion", "jj_wall_tower", Vector3(mx_b, 2.20, 156.0), myaw_b, false)
		_spawn_jimjam_kit_piece(wall_grp, "sw_wall_tower_m%s_n" % mtag, "Sanctuary-Forecourt Curtain Bastion", "jj_wall_tower", Vector3(mx_b, 3.10, 96.0), myaw_b, false)
		_spawn_jimjam_kit_piece(wall_grp, "sw_cliff_bastion_%s" % mtag, "Mesa-Cliff Anchor Bastion Tower", "jj_wall_tower", Vector3(mx_b, 7.50, 48.0), myaw_b, true)


func _build_highway_and_outlying_farms(rural_grp: Node3D, people_root: Node3D, placards_root: Node3D) -> void:
	# 1. Outlying Farmsteads (`10`), Windmills & Tithe Granary across West (`y = 2.2`), East (`y = 2.0`) & South-Highway (`y = 1.0 / -1.2`) Terraces
	var hx_392: float = SkywatchTerrainFlora.highway_center_x(392.0)
	var hx_430: float = SkywatchTerrainFlora.highway_center_x(430.0)

	var farm_buildings: Array = [
		["sw_nw_cedar_camp", "NW Cedar-Grove Timber Bunkhouse & Woodcutters' Yard", "jj_farmhouse_a", Vector3(-88.0, 2.45, 145.0), PI * 0.5],
		["sw_town_windmill", "Karavan-Pet NW Ridge Grain Windmill", "jj_windmill", Vector3(-118.0, 2.40, 186.0), 0.35],
		["sw_west_windmill", "West Terrace Grain Windmill", "jj_windmill", Vector3(-164.0, 2.5, 194.0), 0.45],
		["sw_farmhouse_w1", "Goldroot Terrace Courtyard Farmhouse", "jj_farmhouse_a", Vector3(-144.0, 2.2, 254.0), 0.0],
		["sw_farmhouse_w2", "West Frostoat Domed Farmhouse", "jj_farmhouse_b", Vector3(-188.0, 2.2, 256.0), 0.0],
		["sw_farmhouse_w3", "Upper Meadow Snowpotato Homestead", "jj_farmhouse_a", Vector3(-144.0, 2.3, 198.0), PI],
		["sw_farmhouse_w4", "Outer Cedar-Edge Barley Farmhouse", "jj_farmhouse_b", Vector3(-218.0, 2.2, 256.0), 0.0],
		["sw_farmhouse_e1", "East Orchard Courtyard Farmhouse", "jj_farmhouse_a", Vector3(144.0, 2.0, 254.0), 0.0],
		["sw_east_granary", "Priory Tithe Granary", "jj_granary", Vector3(186.0, 2.0, 256.0), 0.0],
		["sw_farmhouse_e2", "Apricot Terrace Domed Farmhouse", "jj_farmhouse_b", Vector3(144.0, 2.0, 298.0), PI],
		["sw_farmhouse_e3", "Stepwell-Brook Herb Farmhouse", "jj_farmhouse_b", Vector3(186.0, 2.1, 196.0), PI],
		["sw_farmhouse_e4", "East Apricot-Row Homestead", "jj_farmhouse_a", Vector3(218.0, 2.0, 254.0), 0.0],
		["sw_farmhouse_s1", "Upper Pass Highway Homestead", "jj_farmhouse_a", Vector3(hx_392 - 36.0, 1.0, 392.0), PI * 0.5],
		["sw_south_windmill", "Royal Pass Ridge Windmill", "jj_windmill", Vector3(hx_392 + 106.0, 1.0, 392.0), -0.35],
		["sw_farmhouse_s2", "Lower Saddle Terrace Farmhouse", "jj_farmhouse_b", Vector3(hx_430 + 34.0, -1.2, 430.0), -PI * 0.5],
	]
	for fb_v: Variant in farm_buildings:
		var fba: Array = fb_v as Array
		_spawn_jimjam_kit_piece(rural_grp, str(fba[0]), str(fba[1]), str(fba[2]), fba[3] as Vector3, float(fba[4]), false)

	# 2. Nineteen Walled Irrigated Field Plots (`jj_farm_field#0`, 28 x 22 m with brick cisterns, sluices & soil ridges, clear of `±108 m` Town Walls!)
	var field_specs: Array = [
		["sw_field_w1", Vector3(-142.0, 2.2, 222.0), 0.0, 0],
		["sw_field_w2", Vector3(-188.0, 2.2, 222.0), 0.0, 1],
		["sw_field_w3", Vector3(-142.0, 2.2, 300.0), PI, 2],
		["sw_field_w4", Vector3(-186.0, 2.2, 300.0), PI, 0],
		["sw_field_w5", Vector3(-224.0, 2.2, 300.0), PI, 1],
		["sw_field_w6", Vector3(-224.0, 2.2, 222.0), 0.0, 2],
		["sw_field_w7", Vector3(-194.0, 2.3, 194.0), 0.0, 0],
		["sw_field_e1", Vector3(142.0, 2.0, 222.0), 0.0, 0],
		["sw_field_e2", Vector3(186.0, 2.0, 222.0), 0.0, 2],
		["sw_field_e3", Vector3(184.0, 2.0, 300.0), PI, 0],
		["sw_field_e4", Vector3(222.0, 2.0, 300.0), PI, 1],
		["sw_field_e5", Vector3(142.0, 2.1, 194.0), 0.0, 2],
		["sw_field_e6", Vector3(222.0, 2.0, 222.0), 0.0, 1],
		["sw_field_e7", Vector3(142.0, 1.9, 326.0), PI, 0],
		["sw_field_s1", Vector3(hx_392 - 70.0, 1.0, 392.0), PI * 0.5, 0],
		["sw_field_s2", Vector3(hx_392 + 38.0, 1.0, 392.0), -PI * 0.5, 1],
		["sw_field_s3", Vector3(hx_392 + 74.0, 1.0, 392.0), -PI * 0.5, 0],
		["sw_field_s4", Vector3(hx_430 - 36.0, -1.2, 430.0), PI * 0.5, 2],
		["sw_field_s5", Vector3(hx_430 + 68.0, -1.2, 430.0), -PI * 0.5, 0],
	]
	for fl_v: Variant in field_specs:
		var fla: Array = fl_v as Array
		_spawn_jimjam_kit_piece(rural_grp, str(fla[0]), "Irrigated Alpine Crop Plot", "jj_farm_field", fla[1] as Vector3, float(fla[2]), false)

	# 3. Royal Jimjam Pass Highway Infrastructure (`z = 344..524 m`): Milestones, Guide Lanterns, Kerbs & Roadside Watchtower!
	var wt_z: float = 474.0
	var wt_x: float = SkywatchTerrainFlora.highway_center_x(wt_z) - 15.0
	var wt_y: float = SkywatchTerrainFlora.highway_elevation(wt_z)
	var wt_node: Node3D = _spawn_jimjam_kit_piece(rural_grp, "sw_highway_watchtower", "Royal Pass Convoy Watchtower", "jj_wall_tower", Vector3(wt_x, wt_y, wt_z), PI * 0.5, true)
	if wt_node != null:
		citadel._spawn_sign_board(wt_node, "Raja-Pāsu · Jimjam.", Vector3(0.0, 5.2, 5.15), 0.0)
	citadel._spawn_placard(placards_root, "Raja-Pāsu · Royal Jimjam Highway", "High-Pass Caravan Road & Outlying Frostoat Terraces", Vector3(hx_392, 16.5, 392.0))
	citadel._spawn_placard(placards_root, "Golhdu-Rūttu Farm Terraces", "Irrigated Frostoat, Goldroot & Snowpotato Fields", Vector3(-164.0, 16.0, 260.0))

	var hwy_props := Node3D.new()
	hwy_props.name = "PassHighwayMilestones"
	rural_grp.add_child(hwy_props)
	var mi_idx: int = 0
	for mz: float in [352.0, 384.0, 416.0, 448.0, 482.0, 514.0]:
		var mhx: float = SkywatchTerrainFlora.highway_center_x(mz)
		var m_side: float = -1.0 if (mi_idx % 2 == 0) else 1.0
		var mx: float = mhx + m_side * 6.8
		var my: float = citadel.terrain.height_at(mx, mz) if citadel.terrain != null else SkywatchTerrainFlora.highway_elevation(mz)
		# Carved sandstone milestone stele with brass distance boss + guide lantern opposite!
		citadel._add_box(hwy_props, Vector3(mx, my + 0.25, mz), Vector3(0.92, 0.50, 0.92), "basalt_plinth", true)
		citadel._add_box(hwy_props, Vector3(mx, my + 1.15, mz), Vector3(0.56, 1.35, 0.42), "marble_warm", true)
		citadel._add_dome(hwy_props, Vector3(mx, my + 1.83, mz), 0.28, 0.30, "brass")
		var lx_op: float = mhx - m_side * 6.6
		var ly_op: float = citadel.terrain.height_at(lx_op, mz) if citadel.terrain != null else my
		citadel._spawn_lantern(hwy_props, Vector3(lx_op, ly_op, mz), mi_idx % 2 == 0)
		mi_idx += 1

	# Low masonry roadside parapet blocks along the steeper lower pass curves (`z = 456..520`)
	for kz_i: int in range(9):
		var kz: float = 456.0 + float(kz_i) * 8.0
		var khx: float = SkywatchTerrainFlora.highway_center_x(kz)
		var khx_n: float = SkywatchTerrainFlora.highway_center_x(kz + 4.0)
		var kyaw: float = atan2(khx_n - khx, 4.0)
		for ks: float in [-1.0, 1.0]:
			if ks < 0.0 and absf(kz - wt_z) < 12.0:
				continue
			var kx: float = khx + ks * 6.9
			var ky: float = citadel.terrain.height_at(kx, kz) if citadel.terrain != null else SkywatchTerrainFlora.highway_elevation(kz)
			var kblk: MeshInstance3D = citadel._add_box(hwy_props, Vector3(kx, ky + 0.38, kz), Vector3(0.58, 0.76, 5.6), "band_brick", true) as MeshInstance3D
			kblk.rotation.y = kyaw

	# 4. Batched MultiMesh Alpine Crops (`frostoat`, `goldroot`, `snowpotato`), Open Contour Rows, Hayricks & Split-Rail Fences!
	_build_farm_crops_and_rural_props(rural_grp, field_specs)
	var _unused_pr := people_root


func _build_farm_crops_and_rural_props(rural_grp: Node3D, field_specs: Array) -> void:
	var crops_grp := Node3D.new()
	crops_grp.name = "TownFarmCrops"
	rural_grp.add_child(crops_grp)

	var rng := RandomNumberGenerator.new()
	rng.seed = 9604421

	var oat_xfs: Array[Transform3D] = []
	var oat_cols := PackedColorArray()
	var herb_xfs: Array[Transform3D] = []
	var herb_cols := PackedColorArray()

	# A. Plant exact ridge spots inside all 15 `jj_farm_field` plots (`local y = 0.47 m`, 4 irrigation beds!)
	var beds: Array = [[-8.0, -3.0], [-3.0, 2.0], [2.0, 7.0], [7.0, 10.7]]
	for fl_v: Variant in field_specs:
		var fla: Array = fl_v as Array
		var fpos: Vector3 = fla[1] as Vector3
		var fyaw: float = float(fla[2])
		var crop_kind: int = int(fla[3]) # 0 = golden frostoat, 1 = flowering goldroot, 2 = emerald snowpotato
		var f_xf := Transform3D(Basis(Vector3.UP, fyaw), fpos)
		var bed_i: int = 0
		for b_v: Variant in beds:
			var ba: Array = b_v as Array
			var z_cur: float = float(ba[0]) + 0.9
			var z_lim: float = float(ba[1]) - 0.45
			var sub_kind: int = (crop_kind + (1 if bed_i == 3 else 0)) % 3
			while z_cur < z_lim:
				var x_cur: float = 1.6
				while x_cur < 13.4:
					for sgn: float in [-1.0, 1.0]:
						var jx: float = sgn * x_cur + rng.randf_range(-0.14, 0.14)
						var jz: float = z_cur + rng.randf_range(-0.12, 0.12)
						var wp: Vector3 = f_xf * Vector3(jx, 0.47, jz)
						var csc: float = rng.randf_range(0.84, 1.22)
						var c_xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(csc, csc * rng.randf_range(0.90, 1.18), csc)), wp)
						var cv: float = rng.randf()
						if sub_kind == 0:
							oat_xfs.append(c_xf)
							oat_cols.append(Color(lerpf(0.76, 0.94, cv), lerpf(0.62, 0.78, cv), lerpf(0.20, 0.32, cv), 1.0))
						elif sub_kind == 1:
							herb_xfs.append(c_xf)
							herb_cols.append(Color(lerpf(0.78, 0.96, cv), lerpf(0.52, 0.70, cv), lerpf(0.14, 0.24, cv), 1.0))
						else:
							herb_xfs.append(c_xf)
							herb_cols.append(Color(lerpf(0.16, 0.28, cv), lerpf(0.42, 0.58, cv), lerpf(0.12, 0.20, cv), 1.0))
					x_cur += 1.45
				z_cur += 1.0
			bed_i += 1

	# B. Plant open contour strips on surrounding ploughed patches (`West`, `East`, `South` terraces, clear of buildings & walled plots)
	var open_strips: Array = [
		Rect2(-224.0, 244.0, 26.0, 24.0),
		Rect2(-224.0, 200.0, 16.0, 34.0),
		Rect2(-162.0, 212.0, 16.0, 22.0),
		Rect2(198.0, 248.0, 24.0, 20.0),
		Rect2(150.0, 290.0, 14.0, 24.0),
		Rect2(SkywatchTerrainFlora.highway_center_x(376.0) - 106.0, 364.0, 22.0, 24.0),
		Rect2(SkywatchTerrainFlora.highway_center_x(430.0) - 76.0, 418.0, 22.0, 24.0),
	]
	var strip_idx: int = 0
	for sr_v: Variant in open_strips:
		var sr: Rect2 = sr_v as Rect2
		var sx: float = sr.position.x
		while sx <= sr.end.x:
			var sz: float = sr.position.y
			while sz <= sr.end.y:
				if citadel.terrain != null and float(citadel.terrain.road_mask_at(sx, sz)) < 0.12:
					var sy: float = float(citadel.terrain.height_at(sx, sz))
					var osc: float = rng.randf_range(0.85, 1.25)
					var oxf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(osc, osc, osc)), Vector3(sx + rng.randf_range(-0.2, 0.2), sy - 0.03, sz + rng.randf_range(-0.2, 0.2)))
					var ov: float = rng.randf()
					if strip_idx % 2 == 0:
						oat_xfs.append(oxf)
						oat_cols.append(Color(lerpf(0.72, 0.90, ov), lerpf(0.58, 0.75, ov), lerpf(0.18, 0.30, ov), 1.0))
					else:
						herb_xfs.append(oxf)
						herb_cols.append(Color(lerpf(0.18, 0.32, ov), lerpf(0.44, 0.60, ov), lerpf(0.12, 0.22, ov), 1.0))
				sz += 1.65
			sx += 1.65
		strip_idx += 1

	# C. Golden Domed Harvest Hayricks & Split-Rail Timber Fences beside the Outlying Farmsteads!
	var hay_xfs: Array[Transform3D] = []
	var hay_cols := PackedColorArray()
	var hay_spots: Array = [
		Vector3(-116.0, 2.2, 250.0), Vector3(-114.0, 2.2, 255.0), Vector3(-148.0, 2.2, 250.0),
		Vector3(-192.0, 2.2, 254.0), Vector3(-195.0, 2.2, 259.0), Vector3(-144.0, 2.8, 202.0),
		Vector3(116.0, 2.0, 250.0), Vector3(114.0, 2.0, 256.0), Vector3(148.0, 2.0, 252.0),
		Vector3(160.0, 2.0, 254.0), Vector3(148.0, 2.0, 298.0), Vector3(192.0, 2.0, 256.0),
		Vector3(SkywatchTerrainFlora.highway_center_x(376.0) - 18.0, 1.2, 372.0),
		Vector3(SkywatchTerrainFlora.highway_center_x(376.0) - 18.0, 1.2, 379.0),
		Vector3(SkywatchTerrainFlora.highway_center_x(376.0) + 92.0, 1.2, 376.0),
		Vector3(SkywatchTerrainFlora.highway_center_x(430.0) + 18.0, -1.2, 428.0),
	]
	for hp_v: Variant in hay_spots:
		var hp: Vector3 = hp_v as Vector3
		if citadel.terrain != null:
			hp.y = float(citadel.terrain.height_at(hp.x, hp.z))
		var hsc: float = rng.randf_range(0.90, 1.22)
		hay_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(hsc, hsc * rng.randf_range(0.95, 1.15), hsc)), hp))
		var hv: float = rng.randf()
		hay_cols.append(Color(lerpf(0.76, 0.88, hv), lerpf(0.60, 0.72, hv), lerpf(0.24, 0.34, hv), 1.0))

	var fence_xfs: Array[Transform3D] = []
	var fence_cols := PackedColorArray()
	var fence_runs: Array = [
		[Vector3(-196.0, 2.2, 270.0), Vector3(-114.0, 2.2, 270.0)],
		[Vector3(-196.0, 2.2, 282.0), Vector3(-114.0, 2.2, 282.0)],
		[Vector3(114.0, 2.0, 270.0), Vector3(196.0, 2.0, 270.0)],
		[Vector3(114.0, 2.0, 282.0), Vector3(196.0, 2.0, 282.0)],
	]
	for fr_v: Variant in fence_runs:
		var fra: Array = fr_v as Array
		var p_a: Vector3 = fra[0] as Vector3
		var p_b: Vector3 = fra[1] as Vector3
		var flen: float = p_a.distance_to(p_b)
		var n_seg: int = maxi(1, int(round(flen / 3.2)))
		var fyaw_r: float = atan2(p_b.z - p_a.z, p_b.x - p_a.x)
		for fi: int in range(n_seg):
			var mid_f: Vector3 = p_a.lerp(p_b, (float(fi) + 0.5) / float(n_seg))
			if absf(absf(mid_f.x) - 152.0) < 4.8:
				continue # Leave open farm-track crossings at `x = ±152`!
			if citadel.terrain != null:
				mid_f.y = float(citadel.terrain.height_at(mid_f.x, mid_f.z))
			fence_xfs.append(Transform3D(Basis(Vector3.UP, -fyaw_r), mid_f))
			fence_cols.append(Color(0.46, 0.32, 0.19, 1.0))

	var crop_mat := StandardMaterial3D.new()
	crop_mat.vertex_color_use_as_albedo = true
	crop_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	crop_mat.roughness = 0.78
	crop_mat.backlight_enabled = true
	crop_mat.backlight = Color(0.36, 0.34, 0.14)

	var solid_rural_mat := StandardMaterial3D.new()
	solid_rural_mat.vertex_color_use_as_albedo = true
	solid_rural_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	solid_rural_mat.roughness = 0.88

	SkywatchTerrainFlora._spawn_mmi_colored(crops_grp, "FrostoatSheafRows", _build_frostoat_sheaf_mesh(), crop_mat, oat_xfs, oat_cols)
	SkywatchTerrainFlora._spawn_mmi_colored(crops_grp, "GoldrootAndTuberRows", _build_alpine_herb_mound_mesh(), crop_mat, herb_xfs, herb_cols)
	SkywatchTerrainFlora._spawn_mmi_colored(crops_grp, "HarvestHayricks", _build_hayrick_mesh(), solid_rural_mat, hay_xfs, hay_cols)
	SkywatchTerrainFlora._spawn_mmi_colored(crops_grp, "SplitRailPastureFences", _build_split_rail_fence_mesh(), solid_rural_mat, fence_xfs, fence_cols)

	stats["crop_clumps"] = oat_xfs.size() + herb_xfs.size()


static func _build_frostoat_sheaf_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stalks: int = 6
	for si: int in range(stalks):
		var ang: float = TAU * float(si) / float(stalks) + 0.25
		var bx: float = cos(ang) * 0.16
		var bz: float = sin(ang) * 0.16
		var tx: float = cos(ang) * 0.34
		var tz: float = sin(ang) * 0.34
		var tang := Vector3(-sin(ang) * 0.055, 0.0, cos(ang) * 0.055)
		var b0 := Vector3(bx, 0.0, bz) - tang
		var b1 := Vector3(bx, 0.0, bz) + tang
		var m0 := Vector3(lerpf(bx, tx, 0.65), 0.58, lerpf(bz, tz, 0.65)) - tang * 1.25
		var m1 := Vector3(lerpf(bx, tx, 0.65), 0.58, lerpf(bz, tz, 0.65)) + tang * 1.25
		var tip := Vector3(tx * 1.15, 0.88, tz * 1.15)
		var nm := Vector3(cos(ang), 0.6, sin(ang)).normalized()
		for tri: Array in [[b0, m0, m1], [b0, m1, b1], [m0, tip, m1]]:
			for li: int in 3:
				var v: Vector3 = tri[li] as Vector3
				st.set_normal(nm)
				st.set_color(Color(0.68, 0.72, 0.58) if v.y < 0.2 else (Color(1.16, 1.08, 0.82) if v.y > 0.6 else Color.WHITE))
				st.add_vertex(v)
	return st.commit()


static func _build_alpine_herb_mound_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var leaves: int = 7
	for li: int in range(leaves):
		var ang: float = TAU * float(li) / float(leaves)
		var fwd := Vector3(cos(ang), 0.62, sin(ang)).normalized()
		var sde := Vector3(-sin(ang), 0.0, cos(ang)) * 0.18
		var p0: Vector3 = -sde * 0.45 + Vector3(0.0, 0.02, 0.0)
		var p1: Vector3 = sde * 0.45 + Vector3(0.0, 0.02, 0.0)
		var p2: Vector3 = fwd * 0.48 - sde * 0.85
		var p3: Vector3 = fwd * 0.48 + sde * 0.85
		for v: Vector3 in [p0, p2, p3, p0, p3, p1]:
			st.set_normal(Vector3.UP)
			st.set_color(Color(0.65, 0.72, 0.60) if v.y < 0.12 else Color(1.12, 1.12, 1.04))
			st.add_vertex(v)
	# Central flower/bud crown
	for ci: int in range(4):
		var ca: float = PI * 0.5 * float(ci) + 0.4
		var cr := Vector3(cos(ca) * 0.14, 0.0, sin(ca) * 0.14)
		for v2: Vector3 in [Vector3(0.0, 0.18, 0.0) - cr, Vector3(0.0, 0.50, 0.0), Vector3(0.0, 0.18, 0.0) + cr]:
			st.set_normal(Vector3.UP)
			st.set_color(Color(1.25, 1.12, 0.86))
			st.add_vertex(v2)
	return st.commit()


static func _build_hayrick_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs: int = 12
	var rings: Array = [
		[0.0, 1.25, Color(0.68, 0.62, 0.48)],
		[0.95, 1.38, Color(0.95, 0.92, 0.82)],
		[1.75, 0.96, Color(1.06, 1.02, 0.92)],
		[2.32, 0.16, Color(1.12, 1.08, 0.96)],
	]
	for ri: int in range(rings.size() - 1):
		var r_a: Array = rings[ri] as Array
		var r_b: Array = rings[ri + 1] as Array
		var ya: float = float(r_a[0])
		var ra: float = float(r_a[1])
		var ca: Color = r_a[2] as Color
		var yb: float = float(r_b[0])
		var rb: float = float(r_b[1])
		var cb: Color = r_b[2] as Color
		for si: int in range(segs):
			var a0: float = TAU * float(si) / float(segs)
			var a1: float = TAU * float(si + 1) / float(segs)
			var p00 := Vector3(cos(a0) * ra, ya, sin(a0) * ra)
			var p01 := Vector3(cos(a1) * ra, ya, sin(a1) * ra)
			var p10 := Vector3(cos(a0) * rb, yb, sin(a0) * rb)
			var p11 := Vector3(cos(a1) * rb, yb, sin(a1) * rb)
			var nm := Vector3(cos((a0 + a1) * 0.5), 0.42, sin((a0 + a1) * 0.5)).normalized()
			for it: Array in [[p00, ca], [p10, cb], [p11, cb], [p00, ca], [p11, cb], [p01, ca]]:
				st.set_normal(nm)
				st.set_color(it[1] as Color)
				st.add_vertex(it[0] as Vector3)
	# Timber center pole tip
	for pi: int in range(6):
		var pa0: float = TAU * float(pi) / 6.0
		var pa1: float = TAU * float(pi + 1) / 6.0
		var pr: float = 0.08
		var q00 := Vector3(cos(pa0) * pr, 2.15, sin(pa0) * pr)
		var q01 := Vector3(cos(pa1) * pr, 2.15, sin(pa1) * pr)
		var q10 := Vector3(cos(pa0) * pr * 0.7, 2.78, sin(pa0) * pr * 0.7)
		var q11 := Vector3(cos(pa1) * pr * 0.7, 2.78, sin(pa1) * pr * 0.7)
		var pnm := Vector3(cos((pa0 + pa1) * 0.5), 0.1, sin((pa0 + pa1) * 0.5)).normalized()
		for pv: Vector3 in [q00, q10, q11, q00, q11, q01]:
			st.set_normal(pnm)
			st.set_color(Color(0.45, 0.34, 0.24))
			st.add_vertex(pv)
	return st.commit()


static func _build_split_rail_fence_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bm := BoxMesh.new()
	# Two end posts (`x = ±1.55`) + two horizontal rails (`y = 0.48, 0.96`) across `3.2 m` span
	var parts: Array = [
		[Vector3(-1.55, 0.60, 0.0), Vector3(0.14, 1.20, 0.14)],
		[Vector3(1.55, 0.60, 0.0), Vector3(0.14, 1.20, 0.14)],
		[Vector3(0.0, 0.48, 0.0), Vector3(3.24, 0.09, 0.07)],
		[Vector3(0.0, 0.96, 0.0), Vector3(3.24, 0.09, 0.07)],
	]
	for pt_v: Variant in parts:
		var pta: Array = pt_v as Array
		var off: Vector3 = pta[0] as Vector3
		bm.size = pta[1] as Vector3
		var arr: Array = bm.surface_get_arrays(0)
		var vv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var ii: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for idx: int in ii:
			st.set_normal(nn[idx])
			st.set_color(Color.WHITE)
			st.add_vertex(vv[idx] + off)
	return st.commit()


func _flush_batched_kit_multimeshes(town_root: Node3D) -> void:
	if _mmi_batches.is_empty():
		return
	var batch_grp := Node3D.new()
	batch_grp.name = "BatchedTownKitMeshes"
	town_root.add_child(batch_grp)
	for bkey_v: Variant in _mmi_batches.keys():
		var bkey: String = str(bkey_v)
		var bd: Dictionary = _mmi_batches[bkey] as Dictionary
		var pkey: String = str(bd["piece_key"])
		var xfs: Array = bd["xfs"] as Array
		var slist: Array = bd["surfs"] as Array
		if xfs.is_empty():
			continue
		for si: int in slist.size():
			var sd: Dictionary = slist[si] as Dictionary
			var em: ArrayMesh = sd["ext"] as ArrayMesh
			var non_st: bool = bool(sd["non_struct"])
			if em == null or em.get_surface_count() == 0:
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = em
			mm.instance_count = xfs.size()
			for li: int in xfs.size():
				mm.set_instance_transform(li, xfs[li] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = ("%s_s%d" % [pkey, si]).validate_node_name()
			mmi.multimesh = mm
			mmi.layers = 1
			var no_sh: bool = non_st or (pkey in ["jj_farm_field", "jj_furn_market_stall"])
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if no_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			if non_st or pkey == "jj_furn_market_stall":
				mmi.visibility_range_end = 175.0
				mmi.visibility_range_end_margin = 16.0
			batch_grp.add_child(mmi)


func update_lighting(cam_pos: Vector3, sun_alt_rad: float, lighting_mode: String, clock_sec: float, hour_24: float = 23.5) -> int:
	KratorChimneySmoke.update_rig(town_smoke_rig, hour_24, sun_alt_rad, lighting_mode == "off")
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
	# a key with its own kit ("highlands-rustic:hl_rus_caravan_stables") is one of the EXTRA_KIT_PROTOS; bare keys are jimjam's
	var kit_of: String = piece_key.get_slice(":", 0) if piece_key.contains(":") else "jimjam"
	var pid: String = (piece_key if piece_key.contains(":") else "jimjam:" + piece_key) + "#0"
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

	var fam_label: String = "Caravan Town (Jimjam Kit)"
	if kit_of != "jimjam":
		fam_label = "Caravan Town (%s Kit)" % kit_of.capitalize()
	elif piece_key.begins_with("jj_wall_"):
		fam_label = "Town Fortifications (Jimjam Kit)"
	elif piece_key.begins_with("jj_farm"):
		fam_label = "Outlying Alpine Farms (Jimjam Kit)"

	var rec: Dictionary = {
		"id": lot_id,
		"name": display_name,
		"key": piece_key.get_slice(":", 1) if piece_key.contains(":") else piece_key,
		"kit_id": kit_of,
		"family": fam_label,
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

	var cache_key: String = "%s|%d" % [piece_key, extra_gate_clears.size()]
	if not _proto_build_cache.has(cache_key):
		var c_faces := PackedVector3Array()
		var t_sum: int = 0
		var split_surfs: Array = []
		var want_indoor_split: bool = piece_key in [
			"jj_caravanserai", "jj_tavern", "jj_inn", "jj_court", "jj_warehouse_a",
			"jj_shop_jeweler", "jj_shop_alchemy", "jj_shop_spice", "jj_shop_textiles",
			"jj_shop_food", "jj_shop_general", "jj_shop_weapons", "jj_shop_armor",
			"jj_house_rich_a", "jj_house_rich_b", "jj_house_rich_c",
		]
		var want_concave_col: bool = not (piece_key in [
			"jj_wall_seg", "jj_wall_tower", "jj_wall_corner",
			"jj_farm_field", "jj_furn_market_stall", "jj_granary", "jj_windmill",
		])
		for si: int in surfs.size():
			var surf: Dictionary = surfs[si] as Dictionary
			t_sum += int(surf.get("tris", 0))
			var ext_m: ArrayMesh = null
			var ind_m: ArrayMesh = null
			if want_indoor_split:
				var split: Dictionary = KitLighting.split_indoor_surface(surf, lmeta, town_light_rig, false)
				ext_m = split.get("exterior_mesh", null) as ArrayMesh
				ind_m = split.get("indoor_mesh", null) as ArrayMesh
			else:
				var s_arrs: Array = surf.get("arrays", []) as Array
				if not s_arrs.is_empty():
					ext_m = ArrayMesh.new()
					ext_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s_arrs)
					var s_mat: Material = surf.get("material", null) as Material
					if s_mat != null:
						ext_m.surface_set_material(0, s_mat)
			var non_struct: bool = bool(surf.get("non_structural", false))
			var fam_str: String = str(surf.get("fam", ""))
			split_surfs.append({"ext": ext_m, "ind": ind_m, "non_struct": non_struct})

			if want_concave_col:
				var fam_low: String = fam_str.to_lower()
				var skip_col: bool = non_struct or fam_low.contains("door") or fam_low.contains("water") or fam_low.contains("valance") or fam_low.contains("curtain") or fam_low.contains("rope")
				if not skip_col:
					_append_kit_collision_faces(c_faces, surf.get("arrays", []) as Array, lmeta, extra_gate_clears)

		var shared_shape: Shape3D = null
		if c_faces.size() >= 3:
			var csh_p := ConcavePolygonShape3D.new()
			csh_p.backface_collision = true
			csh_p.set_faces(c_faces)
			shared_shape = csh_p
		elif piece_key in ["jj_granary", "jj_windmill", "jj_furn_market_stall"]:
			var bsh_f := BoxShape3D.new()
			bsh_f.size = Vector3(maxf(1.2, pw * 0.88), maxf(1.2, ph), maxf(1.2, pd * 0.88))
			shared_shape = bsh_f
		_proto_build_cache[cache_key] = {
			"surfs": split_surfs,
			"shape": shared_shape,
			"tris": t_sum,
		}

	var cached: Dictionary = _proto_build_cache[cache_key] as Dictionary
	var split_list: Array = cached["surfs"] as Array
	var tri_sum: int = int(cached["tris"])
	var use_mmi_batch: bool = piece_key in BATCHED_KIT_KEYS
	if use_mmi_batch:
		if not _mmi_batches.has(cache_key):
			_mmi_batches[cache_key] = {"piece_key": piece_key, "surfs": split_list, "xfs": []}
		(_mmi_batches[cache_key]["xfs"] as Array).append(lot_xf)
		for si_ind: int in split_list.size():
			var sd_ind: Dictionary = split_list[si_ind] as Dictionary
			var ind_m_b: ArrayMesh = sd_ind["ind"] as ArrayMesh
			if ind_m_b != null and ind_m_b.get_surface_count() > 0:
				var imi_b := MeshInstance3D.new()
				imi_b.name = "ind_%d" % si_ind
				imi_b.layers = KitLighting.INDOOR_LAYER
				imi_b.mesh = ind_m_b
				imi_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				imi_b.visibility_range_end = 52.0
				imi_b.visibility_range_end_margin = 6.0
				lot_node.add_child(imi_b)
	else:
		for si2: int in split_list.size():
			var sd: Dictionary = split_list[si2] as Dictionary
			var ext_m2: ArrayMesh = sd["ext"] as ArrayMesh
			var ind_m2: ArrayMesh = sd["ind"] as ArrayMesh
			var non_struct2: bool = bool(sd["non_struct"])
			if ext_m2 != null and ext_m2.get_surface_count() > 0:
				var mi := MeshInstance3D.new()
				mi.name = "ext_%d" % si2
				mi.layers = 1
				mi.mesh = ext_m2
				var surf_span: float = ext_m2.get_aabb().get_longest_axis_size()
				if non_struct2 or surf_span < 3.6:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					mi.visibility_range_end = 145.0 if non_struct2 else 185.0
					mi.visibility_range_end_margin = 14.0
				else:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
					if piece_key.begins_with("jj_farmhouse_"):
						mi.visibility_range_end = 340.0
						mi.visibility_range_end_margin = 24.0
					elif piece_key.begins_with("jj_house_poor_") or piece_key.begins_with("jj_house_mid_"):
						mi.visibility_range_end = 260.0
						mi.visibility_range_end_margin = 20.0
				lot_node.add_child(mi)
			if ind_m2 != null and ind_m2.get_surface_count() > 0:
				var imi := MeshInstance3D.new()
				imi.name = "ind_%d" % si2
				imi.layers = KitLighting.INDOOR_LAYER
				imi.mesh = ind_m2
				imi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				imi.visibility_range_end = 52.0
				imi.visibility_range_end_margin = 6.0
				lot_node.add_child(imi)

	var col_shape: Shape3D = cached["shape"] as Shape3D
	if piece_key == "jj_wall_seg":
		var bsh := BoxShape3D.new()
		bsh.size = Vector3(12.0, 12.2, 5.4)
		var sb_w := StaticBody3D.new()
		sb_w.name = "Body"
		sb_w.set_meta("krator_piece_record", rec)
		var cs_w := CollisionShape3D.new()
		cs_w.shape = bsh
		cs_w.position = Vector3(0.0, 6.1, 0.0)
		sb_w.add_child(cs_w)
		lot_node.add_child(sb_w)
	elif piece_key == "jj_wall_tower" or piece_key == "jj_wall_corner":
		var csh := CylinderShape3D.new()
		csh.radius = 4.75 if piece_key == "jj_wall_tower" else 5.75
		csh.height = 24.0
		var sb_t := StaticBody3D.new()
		sb_t.name = "Body"
		sb_t.set_meta("krator_piece_record", rec)
		var cs_t := CollisionShape3D.new()
		cs_t.shape = csh
		cs_t.position = Vector3(0.0, 12.0, 0.0)
		sb_t.add_child(cs_t)
		lot_node.add_child(sb_t)
	elif col_shape != null:
		var sb := StaticBody3D.new()
		sb.name = "Body"
		sb.set_meta("krator_piece_record", rec)
		var cs := CollisionShape3D.new()
		cs.shape = col_shape
		if col_shape is BoxShape3D:
			cs.position = Vector3(0.0, (col_shape as BoxShape3D).size.y * 0.5, 0.0)
		sb.add_child(cs)
		lot_node.add_child(sb)

	var fnt_list: Array = lmeta.get("fountains", []) as Array if lmeta.get("fountains") is Array else []
	if not fnt_list.is_empty():
		var fnt_node: Node3D = KratorKitFountains.build_fountains_for_proto(fnt_list, 150.0)
		if fnt_node != null:
			lot_node.add_child(fnt_node)

	var flue_list: Array = lmeta.get("flues", []) as Array if lmeta.get("flues") is Array else []
	for fl_v: Variant in flue_list:
		var fld: Dictionary = fl_v as Dictionary if fl_v is Dictionary else {}
		var fl_pos: Array = fld.get("pos", []) as Array if fld.get("pos") is Array else []
		if fl_pos.size() >= 3:
			var fl_kind: String = str(fld.get("kind", "hearth_chimney"))
			var s_role: String = "hearth"
			var s_h: float = 3.8
			var s_r0: float = 0.20
			var s_r1: float = 0.98
			var s_emb: float = 0.38
			if piece_key == "jj_shop_food" or fl_kind == "bread_oven":
				s_role = "bakery"
				s_h = 4.6
				s_r0 = 0.24
				s_r1 = 1.28
				s_emb = 0.58
			elif piece_key == "jj_shop_alchemy" or fl_kind == "alembic_flue":
				s_role = "apothecary"
				s_h = 3.8
				s_r0 = 0.19
				s_r1 = 0.92
				s_emb = 0.30
			elif piece_key == "jj_shop_weapons":
				s_role = "kiln"
				s_h = 4.6
				s_r0 = 0.28
				s_r1 = 1.30
				s_emb = 0.65
			elif piece_key == "jj_tavern" or piece_key == "jj_inn":
				s_role = "tavern"
				s_h = 4.8
				s_r0 = 0.28
				s_r1 = 1.32
				s_emb = 0.48
			KratorChimneySmoke.add_plume(town_smoke_rig, lot_node, Vector3(float(fl_pos[0]), float(fl_pos[1]), float(fl_pos[2])), s_role, s_h, s_r0, s_r1, s_emb)

	if not lmeta.is_empty() and ((lmeta.get("fixtures", []) as Array).size() > 0 or bool(lmeta.get("enclosed", false))):
		KitLighting.add_building_lights(town_light_rig, {
			"id": lot_id,
			"kit_id": "jimjam",
			"culture": "jimjam",
			"piece_key": piece_key,
			"transform": lot_xf,
			"lighting": lmeta,
		})

	# Spawn operable PBR joinery doors on ground-level street & courtyard portals (skip `10 m` parapet doors on `jj_wall_*` & `jj_granary`!)
	var skip_doors: bool = piece_key == "jj_granary" or piece_key == "jj_farm_field" or piece_key.begins_with("jj_wall_")
	if not lmeta.is_empty() and citadel.door_rig != null and not citadel.door_rig.is_empty() and not skip_doors:
		var cap_ground_only: bool = piece_key.begins_with("jj_house_") or piece_key in ["jj_inn", "jj_court", "jj_warehouse_a", "jj_farmhouse_a", "jj_farmhouse_b"]
		var is_house_or_farm: bool = piece_key.begins_with("jj_house_") or piece_key.begins_with("jj_farmhouse_")
		var max_portals: int = 1 if is_house_or_farm else (3 if piece_key in ["jj_inn", "jj_court"] else (2 if cap_ground_only else 24))
		var clean_portals: Array = []
		for pv_d: Variant in (lmeta.get("portals", []) as Array):
			var pd_d: Dictionary = pv_d as Dictionary
			var pid_s: String = str(pd_d.get("id", ""))
			if pid_s == "" or pid_s == "<null>" or pid_s.contains(".fd"):
				continue
			if cap_ground_only:
				var p_arr: Array = pd_d.get("pos", []) as Array
				if p_arr.size() >= 2 and float(p_arr[1]) > 1.35:
					continue
			clean_portals.append(pd_d)
			if clean_portals.size() >= max_portals:
				break
		if not clean_portals.is_empty():
			var d_lmeta: Dictionary = lmeta.duplicate()
			d_lmeta["portals"] = clean_portals
			var added_d: Array = KratorKitDoors.add_building_doors(citadel.door_rig, {
				"id": lot_id,
				"kit_id": "jimjam",
				"culture": "jimjam",
				"piece_key": piece_key,
				"building_name": display_name,
				"transform": lot_xf,
				"lighting": d_lmeta,
			}, true)
			citadel.stats["doors"] = int(citadel.stats.get("doors", 0)) + added_d.size()

	if piece_key.begins_with("jj_wall_"):
		stats["wall_pieces"] = int(stats["wall_pieces"]) + 1
		if piece_key == "jj_wall_gate" or lot_id == "sw_highway_watchtower":
			stats["town_buildings"] = int(stats["town_buildings"]) + 1
	elif piece_key == "jj_farm_field":
		stats["farm_fields"] = int(stats["farm_fields"]) + 1
	else:
		stats["town_buildings"] = int(stats["town_buildings"]) + 1
		if piece_key.begins_with("jj_farmhouse_"):
			stats["farmsteads"] = int(stats["farmsteads"]) + 1
	stats["kit_tris"] = int(stats["kit_tris"]) + tri_sum
	return lot_node


static func _append_kit_collision_faces(out_faces: PackedVector3Array, arrays: Array, lmeta: Dictionary, extra_clears: Array) -> void:
	if arrays.is_empty() or not (arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	var IDX: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] as PackedInt32Array if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var n_tri: int = int(IDX.size() / 3) if IDX.size() > 0 else int(V.size() / 3)
	if n_tri <= 0 or n_tri > 95000:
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
		elif ec_v is Array and (ec_v as Array).size() >= 3:
			var eca: Array = ec_v as Array
			doors.append([eca[0] as Vector3, float(eca[1]), float(eca[2]), true])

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
	var grp: Node3D = citadel._make_record_group(parent, "sw_optics_smithy", "Birāsu Gilhāsu Kilhnu (Brass & Optics Wind-Furnace)", "jj_smithy", pos, 13.0, 12.0, 9.5, 0, true) as Node3D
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
	KratorChimneySmoke.add_plume(town_smoke_rig, grp, Vector3(3.4, 10.8, -2.4), "kiln", 5.2, 0.34, 1.42, 0.72)
	KratorChimneySmoke.add_plume(town_smoke_rig, grp, Vector3(3.4, 10.8, 2.4), "kiln", 4.8, 0.32, 1.35, 0.68)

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
	citadel._spawn_sign_board(grp, "Birāsu Gilhāsu Kilhnu.", Vector3(-6.2, 4.65, 0.0), -PI * 0.5)
	stats["town_buildings"] = int(stats["town_buildings"]) + 1


func _build_spring_hammam(parent: Node3D, pos: Vector3) -> void:
	# Walkable Banded-Brick & Carved Marble Steam Bathhouse (`Spriṅ Hammām`, kept in `town_root` so `water_root` `max_water_y < 5.0` holds!)
	var grp: Node3D = citadel._make_record_group(parent, "sw_spring_hammam", "Spring Hammām (Artesian Steam Bathhouse)", "jj_hammam", pos, 13.8, 11.4, 8.2, 0, true) as Node3D
	var w: float = 13.4
	var d: float = 11.0
	var h: float = 5.4
	var wt: float = 0.8
	citadel._add_box(grp, Vector3(0.0, 0.10, 0.0), Vector3(w, 0.20, d), "marble", true)
	citadel._add_box(grp, Vector3(0.0, h * 0.5, -d * 0.5 + wt * 0.5), Vector3(w, h, wt), "band_brick", true)
	citadel._add_box(grp, Vector3(-w * 0.5 + wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d - wt * 2.0), "band_brick", true)
	citadel._add_box(grp, Vector3(w * 0.5 - wt * 0.5, h * 0.5, 0.0), Vector3(wt, h, d - wt * 2.0), "band_brick", true)
	citadel._add_box(grp, Vector3(-4.2, h * 0.5, d * 0.5 - wt * 0.5), Vector3(5.0, h, wt), "band_brick", true)
	citadel._add_box(grp, Vector3(4.2, h * 0.5, d * 0.5 - wt * 0.5), Vector3(5.0, h, wt), "band_brick", true)
	citadel._add_box(grp, Vector3(0.0, 4.35, d * 0.5 - wt * 0.5), Vector3(3.4, 2.1, wt - 0.02), "marble", true)
	citadel._add_box(grp, Vector3(0.0, h + 0.24, 0.0), Vector3(w + 0.6, 0.48, d + 0.6), "marble", true)
	citadel._add_dome(grp, Vector3(0.0, h + 0.48, 0.0), 3.8, 2.6, "verdigris")
	citadel._spawn_sign_board(grp, "Spring Hammām.", Vector3(0.0, 3.85, d * 0.5 + 0.14), 0.0)
	# Indoor octagonal marble soaking rim & warm turquoise spring mirror (`y_local = 0.36 m`)
	citadel._add_cyl(grp, Vector3(0.0, 0.36, -0.5), 2.85, 2.95, 0.34, 12, "marble_warm", true)
	citadel._add_cyl(grp, Vector3(0.0, 0.48, -0.5), 2.35, 2.35, 0.06, 12, "lens_glass", false)
	interiors.build_takht_divan(grp, Vector3(-4.4, 0.20, -0.5), PI * 0.5)
	interiors.build_takht_divan(grp, Vector3(4.4, 0.20, -0.5), -PI * 0.5)
	interiors.build_water_jars_stand(grp, Vector3(-4.4, 0.20, 3.2), 0.0)
	KratorChimneySmoke.add_plume(town_smoke_rig, grp, Vector3(4.6, h + 1.2, -3.4), "hearth", 3.6, 0.22, 0.96, 0.22)
	stats["town_buildings"] = int(stats["town_buildings"]) + 1


func _build_south_highway_kraal(rural_grp: Node3D, placards_root: Node3D) -> void:
	# South Highway *Pēṭṭai* Caravan Kraal (`z = 348..370, y = 2.20 m`) just outside South Caravan Gate (`z = 336`)!
	var yk: float = 2.20
	var hx_k: float = SkywatchTerrainFlora.highway_center_x(358.0)
	var inn_k: Node3D = _spawn_jimjam_kit_piece(rural_grp, "sw_south_wayfarer_inn", "Pēttai Karavan Sarāi (South Gate Wayfarer Inn)", "jj_inn", Vector3(hx_k - 28.0, yk, 358.0), PI * 0.5, true)
	if inn_k != null:
		citadel._spawn_sign_board(inn_k, "Pēttai Karavan Sarāi.", Vector3(0.0, 6.2, 18.8), 0.0)
	var salt_k: Node3D = _spawn_jimjam_kit_piece(rural_grp, "sw_salt_bond_booth", "Uppu-Bōndu Kāval (AS-05 Salt-Bond & Bullion Assay Booth)", "jj_shop_jeweler", Vector3(hx_k + 21.0, yk, 352.5), -PI * 0.5, true)
	if salt_k != null:
		citadel._spawn_sign_board(salt_k, "Uppu-Bōndu Kāval.", Vector3(0.0, 4.2, 4.2), 0.0)
	var whl_k: Node3D = _spawn_jimjam_kit_piece(rural_grp, "sw_kraal_wheelwright", "Chakkara-Vōrk (Pass Wheelwright, Farrier & Axle Forge)", "jj_shop_weapons", Vector3(hx_k + 21.5, yk, 366.5), -PI * 0.5, false)
	if whl_k != null:
		citadel._spawn_sign_board(whl_k, "Chakkara-Vōrk.", Vector3(0.0, 4.2, 4.2), 0.0)
	# Queue 3 `transshipment_yard`: the 1.00 atm Yak Draft-Switch Corral, where caravan loads come off the lowland strings
	# onto the pass's yak trains (highland-rustic caravan stables: the jimjam pack has no corral). Behind the booth and
	# the wheelwright on the bench (`x = 34..47`), its stalls open west onto the highway through the gap between them.
	_spawn_jimjam_kit_piece(rural_grp, "sw_yak_switch_corral", "Yākku-Māttu Kōral (Yak Draft-Switch Transshipment Corral)", "highlands-rustic:hl_rus_caravan_stables", Vector3(hx_k + 34.5, yk, 358.5), -PI * 0.5, true)
	# Roadside draft-beast watering trough & hitching post along `x = hx_k + 11.2` (clear of `12 m` highway!)
	var k_props := Node3D.new()
	k_props.name = "SouthKraalTroughAndRails"
	rural_grp.add_child(k_props)
	citadel._add_box(k_props, Vector3(hx_k + 11.4, yk + 0.34, 359.5), Vector3(1.15, 0.68, 5.4), "basalt_plinth", true)
	citadel._add_box(k_props, Vector3(hx_k + 11.4, yk + 0.64, 359.5), Vector3(0.82, 0.06, 4.9), "lens_glass", false)
	_build_public_well(rural_grp, "sw_well_kraal", "South Kraal Teamster Well", Vector3(hx_k - 12.2, yk, 349.5))
	citadel._spawn_placard(placards_root, "Pēttai Karavan Kraal", "South Gate Wayfarer Inn, AS-05 Salt-Bond Booth & Wheelwright", Vector3(hx_k, yk + 16.0, 358.0))


func set_moot_active(active: bool) -> void:
	if moot_dressing_node != null:
		moot_dressing_node.visible = active


func _build_nw_silent_cairn_meadow(town_root: Node3D, placards_root: Node3D) -> void:
	# Year-Round Standing NW *Silent Cairn Meadow* (`Mೌna-Santhai`, `x = -190..-120, z = 140..174, y = 2.50 m`)!
	# Standing 360 days/yr: 7 weathered larch-pole lodge frames + boulder windbreaks + hearth rings, 12 White-Quartz Barter Cairns,
	# and the Witness Bronze-Gong Pavilion (`sw_moot_witness_pavilion`).
	# Toggleable `moot_dressing_node`: hide/bark lodge covers, glowing hearth bonfires & pelt racks during Vernal (18..27) & Autumn (198..207) Moots!
	moot_cairn_nodes.clear()
	var ym: float = 2.50
	var meadow := Node3D.new()
	meadow.name = "SilentCairnMeadow"
	town_root.add_child(meadow)

	# 1. Witness Bronze-Gong Pavilion (`sw_moot_witness_pavilion` at `(-122.5, 2.50, 156.8)`)
	var pav: Node3D = citadel._make_record_group(meadow, "sw_moot_witness_pavilion", "Mೌna-Santhai — Silent Moot Witness & Truce-Gong Pavilion", "sw_moot_pavilion", Vector3(-122.5, ym, 156.8), 6.2, 6.2, 6.8, 0, true) as Node3D
	citadel._add_box(pav, Vector3(0.0, 0.22, 0.0), Vector3(5.6, 0.44, 5.6), "floor_flagstone", true)
	for px_p: float in [-2.2, 2.2]:
		for pz_p: float in [-2.2, 2.2]:
			interiors.add_articulated_column(pav, Vector3(px_p, 0.44, pz_p), 0.20, 3.55, "marble", true)
	citadel._add_box(pav, Vector3(0.0, 4.18, 0.0), Vector3(6.0, 0.36, 6.0), "marble", true)
	citadel._add_dome(pav, Vector3(0.0, 4.36, 0.0), 2.45, 1.95, "domeGold")
	# 1.4 m Suspended Bronze Truce Gong (`facing -X` toward the 12 Quartz Cairns!)
	citadel._add_box(pav, Vector3(0.0, 3.62, 0.0), Vector3(0.20, 0.22, 3.6), "timber_dark", false)
	var gong_disc: MeshInstance3D = citadel._add_cyl(pav, Vector3(0.0, 2.42, 0.0), 0.70, 0.70, 0.09, 20, "gilt_bronze", false) as MeshInstance3D
	gong_disc.rotation.z = PI * 0.5
	var gong_boss: MeshInstance3D = citadel._add_cyl(pav, Vector3(0.0, 2.42, 0.0), 0.20, 0.24, 0.14, 14, "brass", false) as MeshInstance3D
	gong_boss.rotation.z = PI * 0.5
	citadel._add_orrery_rod(pav, Vector3(0.0, 3.55, -0.45), Vector3(0.0, 2.95, -0.35), 0.02, "brass_dark", 6)
	citadel._add_orrery_rod(pav, Vector3(0.0, 3.55, 0.45), Vector3(0.0, 2.95, 0.35), 0.02, "brass_dark", 6)
	citadel._spawn_sign_board(pav, "Mೌna-Santhai.", Vector3(-2.85, 4.18, 0.0), -PI * 0.5)
	citadel._spawn_lantern(pav, Vector3(-2.2, 3.4, -2.2), true)
	citadel._spawn_lantern(pav, Vector3(-2.2, 3.4, 2.2), false)
	stats["town_buildings"] = int(stats["town_buildings"]) + 1

	# 2. Twelve White-Quartz Barter Cairns (`x = -138.0, z = 142.8 .. 170.85`) with clickable `sim_moot_slab_idx` colliders & 3D offer mounts!
	for ci: int in range(12):
		var cz: float = 142.8 + float(ci) * 2.55
		var cpos := Vector3(-138.0, ym, cz)
		var cnode := Node3D.new()
		cnode.name = "MootQuartzCairn_%02d" % ci
		cnode.position = cpos
		meadow.add_child(cnode)
		var crec := {
			"id": "sw_moot_cairn_%d" % ci,
			"name": "White-Quartz Silent Barter Cairn #%d" % (ci + 1),
			"key": "moot_quartz_cairn",
			"family": "Equinox Silent Moot (Mೌna-Santhai)",
			"culture": "sasquatch",
			"w": 1.6, "d": 1.2, "h": 1.12,
			"pos": cpos,
		}
		cnode.set_meta("krator_piece_record", crec)
		cnode.set_meta("sim_moot_slab_idx", ci)
		citadel._add_box(cnode, Vector3(0.0, 0.24, 0.0), Vector3(1.56, 0.48, 1.18), "basalt_plinth", false)
		citadel._add_box(cnode, Vector3(0.0, 0.72, 0.0), Vector3(1.32, 0.48, 0.96), "rubble", false)
		# Gleaming White-Quartz / Makrana Marble Barter Slab (`top y = 1.12 m`)
		citadel._add_box(cnode, Vector3(0.0, 1.04, 0.0), Vector3(1.44, 0.16, 1.06), "marble", false)

		var csb := StaticBody3D.new()
		csb.name = "CairnBody"
		csb.set_meta("krator_piece_record", crec)
		csb.set_meta("sim_moot_slab_idx", ci)
		var ccs := CollisionShape3D.new()
		var cbs := BoxShape3D.new()
		cbs.size = Vector3(1.56, 1.16, 1.18)
		ccs.shape = cbs
		ccs.position = Vector3(0.0, 0.58, 0.0)
		csb.add_child(ccs)
		cnode.add_child(csb)

		var west_mount := Node3D.new()
		west_mount.name = "SasquatchOfferMount"
		west_mount.position = Vector3(-0.34, 1.12, 0.0)
		cnode.add_child(west_mount)

		var east_mount := Node3D.new()
		east_mount.name = "TownCounterMount"
		east_mount.position = Vector3(0.34, 1.12, 0.0)
		cnode.add_child(east_mount)

		moot_cairn_nodes.append({
			"idx": ci,
			"root": cnode,
			"body": csb,
			"sasquatch_mount": west_mount,
			"town_mount": east_mount,
			"pos": cpos,
		})
	stats["moot_cairns"] = 12

	# 3. Seven Standing Weathered-Larch Lodge Pole Frames + Drystone Boulder Windbreaks + Hearth Rings (batched into 2 MultiMeshes!)
	var lodge_spots: Array = [
		Vector3(-156.0, ym, 145.5), Vector3(-155.0, ym, 156.8), Vector3(-156.5, ym, 168.0),
		Vector3(-171.0, ym, 144.0), Vector3(-170.0, ym, 154.5), Vector3(-171.5, ym, 165.5),
		Vector3(-184.5, ym, 156.0),
	]
	var pole_xfs: Array[Transform3D] = []
	var pole_cols := PackedColorArray()
	var rock_xfs: Array[Transform3D] = []
	var rock_cols := PackedColorArray()

	moot_dressing_node = Node3D.new()
	moot_dressing_node.name = "MootActiveDressing"
	moot_dressing_node.visible = false
	meadow.add_child(moot_dressing_node)

	var hide_mat := StandardMaterial3D.new()
	hide_mat.albedo_color = Color(0.44, 0.33, 0.23)
	hide_mat.roughness = 0.92
	hide_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var hide_mesh: ArrayMesh = _build_moot_hide_skirt_mesh(3.15, 3.05)

	for li: int in lodge_spots.size():
		var lp: Vector3 = lodge_spots[li] as Vector3
		var r_base: float = 3.15
		var h_apex: float = 4.65
		# 9 inclined larch poles leaving East (`angle ~ 0` along `+X`) `3.2 m` doorway wide open!
		for pi_l: int in range(9):
			var frac: float = float(pi_l) / 8.0
			var ang_p: float = lerpf(0.55, TAU - 0.55, frac) # `+X` (`ang = 0`) left open as 3.2 m entrance!
			var foot := lp + Vector3(cos(ang_p) * r_base, -0.08, sin(ang_p) * r_base)
			var tip := lp + Vector3(cos(ang_p) * 0.22, h_apex, sin(ang_p) * 0.22)
			var up_p: Vector3 = (tip - foot).normalized()
			var right_p: Vector3 = up_p.cross(Vector3.FORWARD if absf(up_p.z) < 0.9 else Vector3.RIGHT).normalized()
			var fwd_p: Vector3 = right_p.cross(up_p).normalized()
			var plen: float = foot.distance_to(tip)
			pole_xfs.append(Transform3D(Basis(right_p, up_p * plen, fwd_p), (foot + tip) * 0.5))
			pole_cols.append(Color(0.54, 0.45, 0.35, 1.0))
		# Westward crescent of 7 glacial windbreak boulders + 8 stone hearth-ring cobbles
		for bi_r: int in range(7):
			var ba_r: float = PI + lerpf(-1.15, 1.15, float(bi_r) / 6.0)
			var bpos := lp + Vector3(cos(ba_r) * 3.85, 0.32, sin(ba_r) * 3.85)
			rock_xfs.append(Transform3D(Basis(Vector3.UP, ba_r).scaled(Vector3(1.05, 0.78, 0.92)), bpos))
			rock_cols.append(Color(0.52, 0.50, 0.47, 1.0))
		for hi_r: int in range(8):
			var ha_r: float = TAU * float(hi_r) / 8.0
			var hpos := lp + Vector3(cos(ha_r) * 0.72, 0.12, sin(ha_r) * 0.72)
			rock_xfs.append(Transform3D(Basis(Vector3.UP, ha_r).scaled(Vector3(0.32, 0.24, 0.28)), hpos))
			rock_cols.append(Color(0.36, 0.34, 0.32, 1.0))

		# Active Moot Dressing: hide/turf conical skirt (open on `+X` doorway & open smoke-hole at top) + glowing hearth embers!
		var h_mi := MeshInstance3D.new()
		h_mi.mesh = hide_mesh
		h_mi.position = lp
		h_mi.material_override = hide_mat
		moot_dressing_node.add_child(h_mi)
		citadel._add_dome(moot_dressing_node, lp + Vector3(0.0, 0.10, 0.0), 0.48, 0.28, "ember_glow")
		if li < 3:
			var fl := OmniLight3D.new()
			fl.position = lp + Vector3(0.0, 0.85, 0.0)
			fl.light_color = Color(1.0, 0.62, 0.24)
			fl.light_energy = 1.65
			fl.omni_range = 11.0
			moot_dressing_node.add_child(fl)

	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.055
	pole_mesh.bottom_radius = 0.095
	pole_mesh.height = 1.0
	pole_mesh.radial_segments = 6
	var pole_mat := StandardMaterial3D.new()
	pole_mat.vertex_color_use_as_albedo = true
	pole_mat.roughness = 0.88
	SkywatchTerrainFlora._spawn_mmi_colored(meadow, "StandingLarchLodgePoles", pole_mesh, pole_mat, pole_xfs, pole_cols)

	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 0.62
	rock_mesh.height = 1.10
	rock_mesh.radial_segments = 8
	rock_mesh.rings = 4
	SkywatchTerrainFlora._spawn_mmi_colored(meadow, "StandingWindbreakAndHearthStones", rock_mesh, pole_mat, rock_xfs, rock_cols)
	citadel._spawn_placard(placards_root, "Mೌna-Santhai · Silent Cairn Meadow", "Standing Larch Frames & 12 White-Quartz Equinox Barter Cairns", Vector3(-148.0, ym + 14.5, 156.8))


static func _build_moot_hide_skirt_mesh(r_bot: float, h_top: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs: int = 12
	var r_top: float = lerpf(r_bot, 0.22, h_top / 4.65)
	for i: int in range(segs):
		var a0: float = lerpf(0.52, TAU - 0.52, float(i) / float(segs))
		var a1: float = lerpf(0.52, TAU - 0.52, float(i + 1) / float(segs))
		var p00 := Vector3(cos(a0) * r_bot, 0.05, sin(a0) * r_bot)
		var p01 := Vector3(cos(a1) * r_bot, 0.05, sin(a1) * r_bot)
		var p10 := Vector3(cos(a0) * r_top, h_top, sin(a0) * r_top)
		var p11 := Vector3(cos(a1) * r_top, h_top, sin(a1) * r_top)
		var nm := Vector3(cos((a0 + a1) * 0.5), 0.45, sin((a0 + a1) * 0.5)).normalized()
		for v: Vector3 in [p00, p10, p11, p00, p11, p01]:
			st.set_normal(nm)
			st.add_vertex(v)
	return st.commit()


func _build_bazaar_stall(parent: Node3D, pos: Vector3, yaw_r: float, red_stripe: bool, seed_i: int) -> void:
	var st: Node3D = _spawn_jimjam_kit_piece(parent, "sw_stall_%d" % seed_i, "Jimjam Bazaar Stall", "jj_furn_market_stall", pos, yaw_r, false)
	if st == null:
		st = Node3D.new()
		st.position = pos
		st.rotation.y = yaw_r
		parent.add_child(st)
		citadel._add_box(st, Vector3(0.0, 0.86, 0.0), Vector3(4.2, 0.07, 1.55), "timber_warm", true)
		var roof: MeshInstance3D = citadel._add_box(st, Vector3(0.0, 2.88, 0.05), Vector3(4.5, 0.10, 2.4), "awning_red" if red_stripe else "awning_teal", false) as MeshInstance3D
		roof.rotation.x = 0.19
		# what holds it up (this stall is drawn only when the Jimjam kit's pack is absent): four legs under the
		# counter, four posts to the awning's corners (the front pair shorter: the awning falls to the front), a
		# rail along each pair for the cloth to lie on
		for lx: float in [-1.95, 1.95]:
			for lz: float in [-0.64, 0.64]:
				citadel._add_box(st, Vector3(lx, 0.4125, lz), Vector3(0.09, 0.825, 0.09), "timber_warm", false)
			citadel._add_box(st, Vector3(lx, 2.64 * 0.5, 1.05), Vector3(0.10, 2.64, 0.10), "timber_warm", true)
			citadel._add_box(st, Vector3(lx, 3.02 * 0.5, -0.95), Vector3(0.10, 3.02, 0.10), "timber_warm", true)
		citadel._add_box(st, Vector3(0.0, 2.64 - 0.035, 1.05), Vector3(4.0, 0.07, 0.07), "timber_warm", false)
		citadel._add_box(st, Vector3(0.0, 3.02 - 0.035, -0.95), Vector3(4.0, 0.07, 0.07), "timber_warm", false)
		for ax: float in [-1.1, -0.35, 0.35, 1.1]:
			interiors._box(st, Vector3(ax, 0.94, 0.0), Vector3(0.36, 0.08, 0.28), "palm_paper")
	else:
		stats["town_buildings"] = int(stats["town_buildings"]) - 1
		if seed_i % 3 == 0:
			interiors._box(st, Vector3(-1.48, 0.96, 0.36), Vector3(0.34, 0.08, 0.26), "palm_paper")
		elif seed_i % 3 == 2:
			interiors._torus(st, Vector3(-1.48, 1.08, 0.36), 0.13, 0.16, "brass", Vector3(0.0, 0.3, PI * 0.5))

	stats["bazaar_stalls"] = int(stats["bazaar_stalls"]) + 1
