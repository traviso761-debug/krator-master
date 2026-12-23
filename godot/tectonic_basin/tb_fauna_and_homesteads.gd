extends RefCounted
## SE TECTONIC BASIN ENDEMIC HEXAPOD FAUNA, YUNI HOMESTEADS, HERO RIGS & MISSING SETPIECES
## (`godot/tectonic_basin/tb_fauna_and_homesteads.gd`).
##
## 1. Endemic Alien Hexapod Megafauna (`res://data/vehicles/fauna.glb` via `KratorVehiclesLoader` +
##    glossy 3D corneal/compound eye upgrade `roughness <= 0.03` + live catenary-cable & terrain motion):
##      - `cable-stryder`  : 6-hooked living-cable ambush predator (both inverted sleepers & active cable-walkers!)
##      - `halite-sifter`  : 2.2-tonne armored 6-legged playa grazer sifting Lake Nim's Danakil brine rims
##      - `ghaunt-ox`      : Woolly Ghaunt-Ox (wild plateau/maar herds + yoked domestic Yuni terrace plough teams!)
##      - `flenser-hound`  : Fore-scythe subpolar basalt rim ambush predator
##      - `pipe-borer`     : Vesicular-basalt/tuff burrowing hexapod warren teams
##      - `slabhorn`       : Armored tilted-slab browser
##    Plus rigged frontier endemics (`slot_glider`, `scree_runner`, `chamber_climber`).
## 2. Introduced Yuni Homestead Livestock & Caravans (`KratorCaravanSpawner`):
##      - `bactrian-camel` (`Slot_Tack_YuniGuild`) hitched to `yuni_high_wheel_caravan_wagon`
##      - `donkey` (`Slot_Tack_SaltPanniers` / `Slot_Tack_WaterPanniers`), `goat`, `sheep`, `herding_dog`, `water-buffalo`
## 3. Authentic 1K-PBR Yuni Architecture (`KratorMultikitCity` `yuni.glb`, `tents.glb`, `locus.glb`, `abyss-salvage.glb`),
##    Bespoke Hero Rigs (`siphon_sulfur_wax_cauldron_rig.glb`, `siphon_arete_rim_windlass.glb`,
##    `verge_naphtha_cableway_hoist_rig.glb`, `yuni_qiblai_geomancer_trailside_kit.glb`,
##    `frontier_trailside_setpieces.glb`), Trade Cargo (`machine_wax_ingot_crate.glb`, `spinner_cord_cable_reel.glb`,
##    `salt_block.glb`, `frostoat_sheaf.glb`, `saffron_lichen_dye_bale.glb`, `copper_ingot_oxhide_stack.glb`),
##    Leaner's Bradyseismic Tilted Watch-Ruin, and Halves' Yuni *Ranjos/Bushis* Outlaws' Seat!

const TbTerrain := preload("res://tectonic_basin/tb_terrain.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KRand := preload("res://tests/rand/krand.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")

const TRADE_CARGO_PATHS := {
	"machine_wax": "res://data/props/trade/machine_wax_ingot_crate.glb",
	"spinner_cord": "res://data/props/trade/spinner_cord_cable_reel.glb",
	"sulfur_stack": "res://data/props/trade/sulfur_block_stack.glb",
	"salt_block": "res://data/props/trade/salt_block.glb",
	"salt_bale": "res://data/props/trade/matted_salt_bale.glb",
	"frostoat_sheaf": "res://data/props/trade/frostoat_sheaf.glb",
	"saffron_bale": "res://data/props/trade/saffron_lichen_dye_bale.glb",
	"copper_oxhide": "res://data/props/trade/copper_ingot_oxhide_stack.glb",
	"grain_bin": "res://data/props/trade/container_grain_bin.glb",
}

const BESPOKE_RIG_PATHS := {
	"wax_cauldron": "res://data/yuni/siphon_sulfur_wax_cauldron_rig.glb",
	"arete_windlass": "res://data/stalker_range/siphon_arete_rim_windlass.glb",
	"cableway_hoist": "res://data/yuni/verge_naphtha_cableway_hoist_rig.glb",
	"yuni_trailside": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
	"frontier_trailside": "res://data/frontier/frontier_trailside_setpieces.glb",
}

const YUNI_KIT_PROTOS := [
	"yuni:poor_musgum#0", "yuni:poor_musgum#1",
	"yuni:poor_compound#0", "yuni:poor_compound#1",
	"yuni:poor_mud_house#0", "yuni:poor_mud_house#1",
	"yuni:poor_cone_cluster#0", "yuni:poor_egg_hut#0", "yuni:poor_shack#0",
	"yuni:prop_granary#0", "yuni:prop_granary#1",
	"yuni:prop_hangar#0", "yuni:prop_animal_pen#0", "yuni:prop_well#0",
	"yuni:mid_courtyard_house#0", "yuni:mid_djenne_house#0",
	"yuni:mid_bluewash_townhouse#0", "yuni:mid_round_tower_house#0",
	"yuni:rich_tower_house#0", "yuni:trade_dyer_yard#0",
	"yuni:trade_tavern#0", "yuni:trade_craft_shed#0",
	"yuni:park_gatehouse#0",
	"tents:tn-dress-yuni#0", "tents:tn-dress-yuni#1", "tents:tn-awning-m#0",
	"locus:infra_fishing_dock#0", "locus:civic_geomancer_chapterhouse#0",
]

const VEHICLE_LOADER_PROTOS := [
	"fauna:cable-stryder#0",
	"fauna:halite-sifter#0",
	"fauna:ghaunt-ox#0",
	"fauna:flenser-hound#0",
	"fauna:pipe-borer#0",
	"fauna:slabhorn#0",
	"plants:yuni_canal_poplar#0",
	"plants:yuni_fig_courtyard#0",
	"plants:yuni_olive_valley#0",
	"plants:yuni_agave_verge#0",
	"catalog-props:geo_works_siphon_wax_mould_table#0",
	"catalog-props:yuni_sahelian_loom#0",
	"catalog-props:yuni_sahelian_clay_oven#0",
	"catalog-props:yuni_common_qanat_water_filter#0",
	"catalog-props:yuni_poor_musgum_grain_urn#0",
	"carts-sleds:fellgang_common_ice_sledge#0",
	"carts-sleds:nomad_camel_cart#0",
]

static var _multikit: KratorMultikitCity = null
static var _vloader: KratorVehiclesLoader = null
static var _glb_scene_cache: Dictionary = {}
static var _glossy_eye_mat: StandardMaterial3D = null
static var _hexapod_fallback_mats: Dictionary = {}

var _mats: Dictionary = {}
var _spawner: KratorCaravanSpawner = null
var _cable_walkers: Array = []
var _ground_hexapods: Array = []
var _steam_plumes: Array = []
var _clock := 0.0
var species_counts: Dictionary = {}
var homestead_count := 0
var structure_exclusions: Array[Vector3] = [] # (x, z, radius)


func clear_all() -> void:
	_cable_walkers.clear()
	_ground_hexapods.clear()
	_steam_plumes.clear()
	species_counts.clear()
	structure_exclusions.clear()
	homestead_count = 0
	if _spawner != null and is_instance_valid(_spawner):
		if _spawner.get_parent() != null:
			_spawner.get_parent().remove_child(_spawner)
		_spawner.free()
	_spawner = null


static func _ensure_loaders() -> void:
	if _glossy_eye_mat == null:
		_glossy_eye_mat = StandardMaterial3D.new()
		_glossy_eye_mat.albedo_color = Color(0.035, 0.045, 0.055, 1.0)
		_glossy_eye_mat.roughness = 0.03
		_glossy_eye_mat.metallic = 0.08
		_glossy_eye_mat.clearcoat_enabled = true
		_glossy_eye_mat.clearcoat = 1.0
		_glossy_eye_mat.clearcoat_roughness = 0.03
	if _multikit == null:
		_multikit = KratorMultikitCity.new("res://data/kits", "yuni")
		for pk: String in YUNI_KIT_PROTOS:
			_multikit.only_protos[pk] = true
		_multikit.ensure_kit("yuni")
		_multikit.ensure_kit("tents")
		_multikit.ensure_kit("locus")
	if _vloader == null:
		_vloader = KratorVehiclesLoader.new("res://data/vehicles")
		_vloader.bevel = false
		for vk: String in VEHICLE_LOADER_PROTOS:
			_vloader.only_protos[vk] = true
		_vloader.ensure_collection("fauna")
		_vloader.ensure_collection("plants")
		_vloader.ensure_collection("catalog-props")
		_vloader.ensure_collection("carts-sleds")


func ensure_materials(lib_dir: String, tex_fn: Callable) -> void:
	_ensure_loaders()
	if not _mats.is_empty():
		return
	_mats["basalt_masonry"] = OhFauna.make_pbr(lib_dir + "rock.basalt.vesicular", tex_fn, Color(0.46, 0.44, 0.42), 0.84, 0.04, Vector3(0.35, 0.35, 0.35), true)
	_mats["ancient_ashlar"] = OhFauna.make_pbr(lib_dir + "concrete.ancient", tex_fn, Color(0.78, 0.74, 0.66), 0.84, 0.0, Vector3(0.28, 0.28, 0.28), true)
	_mats["banco_adobe"] = OhFauna.make_pbr(lib_dir + "earth.banco", tex_fn, Color(0.82, 0.66, 0.48), 0.88, 0.0, Vector3(0.32, 0.32, 0.32), true)
	_mats["travertine_white"] = OhFauna.make_pbr(lib_dir + "ground.travertine.white", tex_fn, Color(0.94, 0.91, 0.84), 0.62, 0.02, Vector3(0.30, 0.30, 0.30), true)
	_mats["weathered_timber"] = OhFauna.make_pbr(lib_dir + "wood.weathered_brown_planks", tex_fn, Color(0.62, 0.48, 0.36), 0.86, 0.0, Vector3(0.60, 0.60, 0.60), true)
	_mats["bronze_mirror"] = OhFauna.make_pbr(lib_dir + "metal.bronze", tex_fn, Color(0.92, 0.78, 0.46), 0.14, 0.92, Vector3(0.80, 0.80, 0.80), true)
	if _hexapod_fallback_mats.is_empty():
		_hexapod_fallback_mats["halite-sifter"] = OhFauna.make_pbr(lib_dir + "organic.comb.throat", tex_fn, Color(0.82, 0.68, 0.54), 0.46, 0.08, Vector3(1.1, 1.1, 1.1), true)
		_hexapod_fallback_mats["flenser-hound"] = OhFauna.make_pbr(lib_dir + "organic.cable.ironsilica", tex_fn, Color(0.32, 0.34, 0.38), 0.42, 0.22, Vector3(1.2, 1.2, 1.2), true)
		_hexapod_fallback_mats["slabhorn"] = OhFauna.make_pbr(lib_dir + "organic.cable.ironsilica", tex_fn, Color(0.46, 0.44, 0.38), 0.52, 0.14, Vector3(1.1, 1.1, 1.1), true)
		_hexapod_fallback_mats["cable-stryder"] = OhFauna.make_pbr(lib_dir + "organic.comb.throat", tex_fn, Color(0.52, 0.36, 0.26), 0.44, 0.16, Vector3(1.3, 1.3, 1.3), true)
		_hexapod_fallback_mats["pipe-borer"] = OhFauna.make_pbr(lib_dir + "rock.basalt.vesicular", tex_fn, Color(0.56, 0.46, 0.36), 0.62, 0.08, Vector3(1.4, 1.4, 1.4), true)
		_hexapod_fallback_mats["ghaunt-ox"] = OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.62, 0.46, 0.32), 0.82, 0.0, Vector3(1.2, 1.2, 1.2), true)


func _ensure_spawner(parent: Node3D) -> KratorCaravanSpawner:
	if _spawner == null or not is_instance_valid(_spawner):
		_spawner = KratorCaravanSpawner.new()
		_spawner.name = "TectonicBasinCaravanAndLivestockSpawner"
		parent.add_child(_spawner)
	return _spawner


func _bump_species(sp: String, n: int = 1) -> void:
	species_counts[sp] = int(species_counts.get(sp, 0)) + n


static func _instantiate_kit_proto(kit_id: String, key: String, variant: int = 0) -> Node3D:
	_ensure_loaders()
	var full_k := "%s:%s#%d" % [kit_id, key, variant]
	if not _multikit.protos.has(full_k):
		full_k = "%s:%s#0" % [kit_id, key]
	if not _multikit.protos.has(full_k):
		return null
	var rec: Dictionary = _multikit.protos[full_k]
	var root := Node3D.new()
	root.name = "%s_%s_v%d" % [kit_id, key, variant]
	var am := ArrayMesh.new()
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var mat: Material = sd.get("material", null)
		if mat != null:
			# Zero-emissive daytime compliance on glowmat lantern panes
			if bool(sd.get("emissive", false)) or str(sd.get("fam", "")) == "glowmat":
				if mat is StandardMaterial3D:
					var dm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					dm.emission_enabled = false
					mat = dm
			am.surface_set_material(si, mat)
	var mi := MeshInstance3D.new()
	mi.name = "BodyMesh"
	mi.mesh = am
	root.add_child(mi)
	return root


static func _instantiate_vloader_proto(col_id: String, key: String, variant: int = 0, is_fauna: bool = false) -> Node3D:
	_ensure_loaders()
	var rec := _vloader.get_proto(col_id, key, variant)
	if rec.is_empty():
		return null
	var root := Node3D.new()
	root.name = "%s_%s" % [col_id, key]
	var am := ArrayMesh.new()
	var has_eye_surf := false
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var fam := str(sd.get("fam", "")).to_lower()
		var mat: Material = sd.get("material", null)
		if is_fauna and (fam.contains("eye") or fam.contains("cornea")):
			mat = _glossy_eye_mat
			has_eye_surf = true
		elif is_fauna and key in ["halite-sifter", "flenser-hound", "slabhorn", "cable-stryder", "pipe-borer"] and _hexapod_fallback_mats.has(key):
			mat = _hexapod_fallback_mats[key]
		if mat != null:
			am.surface_set_material(si, mat)
	var mi := MeshInstance3D.new()
	mi.name = "ProtoMesh"
	mi.mesh = am
	root.add_child(mi)

	# Guarantee 3D glossy corneal/compound eyes (`roughness <= 0.03`) even if a hexapod mesh lacked a dedicated eye surface!
	if is_fauna and not has_eye_surf:
		var aabb := am.get_aabb()
		var eye_r := clampf(minf(aabb.size.x, aabb.size.y) * 0.055, 0.022, 0.085)
		var head_z := aabb.position.z + aabb.size.z * 0.84
		var head_y := aabb.position.y + aabb.size.y * 0.68
		var eye_x := maxf(eye_r * 1.6, aabb.size.x * 0.22)
		var sph := SphereMesh.new()
		sph.radius = eye_r
		sph.height = eye_r * 2.0
		sph.radial_segments = 12
		sph.rings = 8
		sph.material = _glossy_eye_mat
		for sgn: float in [-1.0, 1.0]:
			var emi := MeshInstance3D.new()
			emi.name = "GlossyEye_%s" % ("L" if sgn < 0.0 else "R")
			emi.mesh = sph
			emi.position = Vector3(sgn * eye_x, head_y, head_z)
			root.add_child(emi)
	return root


static func _instantiate_glb_root(glb_path: String, subnode_name: String = "") -> Node3D:
	if not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		return null
	if not _glb_scene_cache.has(glb_path):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(st)
		if doc.append_from_file(ProjectSettings.globalize_path(glb_path), st) == OK:
			var gen := doc.generate_scene(st) as Node3D
			if gen != null:
				_strip_emissives_in_tree(gen)
			_glb_scene_cache[glb_path] = gen
		else:
			_glb_scene_cache[glb_path] = null
	var cached: Variant = _glb_scene_cache[glb_path]
	if cached == null:
		return null
	var scene_inst: Node = (cached as Node).duplicate()
	if scene_inst == null:
		return null
	if subnode_name != "":
		var target := scene_inst.find_child(subnode_name, true, false)
		if target is Node3D:
			var dup := (target as Node3D).duplicate() as Node3D
			scene_inst.free()
			_convert_convcol(dup)
			return dup
		scene_inst.free()
		return null
	if scene_inst is Node3D:
		_convert_convcol(scene_inst as Node3D)
		return scene_inst as Node3D
	scene_inst.free()
	return null


static func _strip_emissives_in_tree(node: Node) -> void:
	if node == null:
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.material_override is StandardMaterial3D:
			(mi.material_override as StandardMaterial3D).emission_enabled = false
			(mi.material_override as StandardMaterial3D).emission_energy_multiplier = 0.0
		if mi.mesh != null:
			for si: int in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(si)
				if m is StandardMaterial3D:
					(m as StandardMaterial3D).emission_enabled = false
					(m as StandardMaterial3D).emission_energy_multiplier = 0.0
	for ch: Node in node.get_children():
		_strip_emissives_in_tree(ch)


static func _convert_convcol(node: Node3D) -> void:
	_strip_emissives_in_tree(node)
	var to_hide: Array[MeshInstance3D] = []
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch: Node in cur.get_children():
			stack.append(ch)
		if cur is MeshInstance3D:
			var nm := cur.name.to_lower()
			if nm.contains("convcolonly") or nm.contains("collider"):
				to_hide.append(cur as MeshInstance3D)
	for cmi: MeshInstance3D in to_hide:
		if cmi.mesh != null:
			cmi.create_convex_collision()
		cmi.visible = false


# ==============================================================================
# YUNI HOMESTEAD & PLACEHOLDER RECORD HYDRATION
# ==============================================================================

func place_yuni_piece(
	parent: Node3D,
	sampler: RefCounted,
	kit_id: String,
	key: String,
	wx: float,
	wz: float,
	yaw: float = 0.0,
	variant: int = 0,
	sink_m: float = 0.22,
	excl_r: float = 9.0
) -> Node3D:
	var inst := _instantiate_kit_proto(kit_id, key, variant)
	if inst == null:
		return null
	var gh := float(sampler.call("terrain_h", wx, wz))
	var min_h := gh
	var r_chk := clampf(excl_r * 0.68, 3.8, 6.4)
	for off_v: Vector2 in [
		Vector2(r_chk, 0.0), Vector2(-r_chk, 0.0), Vector2(0.0, r_chk), Vector2(0.0, -r_chk),
		Vector2(r_chk * 0.72, r_chk * 0.72), Vector2(-r_chk * 0.72, r_chk * 0.72),
		Vector2(r_chk * 0.72, -r_chk * 0.72), Vector2(-r_chk * 0.72, -r_chk * 0.72),
	]:
		min_h = minf(min_h, float(sampler.call("terrain_h", wx + off_v.x, wz + off_v.y)))
	var drop := gh - min_h
	var extra_sink := minf(drop * 0.38, 1.35) if drop > 0.35 else 0.0
	var base_y := gh - sink_m - extra_sink
	inst.position = Vector3(wx, base_y, wz)
	inst.rotation.y = yaw
	parent.add_child(inst)
	if drop > 0.30 and _mats.has("ancient_ashlar"):
		# Rock-cut ashlar terrace foundation plinth so hillside buildings never overhang steep slopes!
		var p_h := (base_y - min_h) + 1.15
		if p_h > 0.35:
			var p_box := BoxMesh.new()
			p_box.size = Vector3(r_chk * 2.10, p_h, r_chk * 2.10)
			p_box.material = _mats["ancient_ashlar"]
			var p_mi := MeshInstance3D.new()
			p_mi.name = "HillsideTerracePlinth"
			p_mi.mesh = p_box
			p_mi.position = Vector3(wx, base_y - p_h * 0.5 + 0.14, wz)
			p_mi.rotation.y = yaw
			p_mi.create_trimesh_collision()
			parent.add_child(p_mi)
	homestead_count += 1
	if excl_r > 0.5:
		structure_exclusions.append(Vector3(wx, wz, excl_r))
	return inst


func place_bespoke_rig(
	parent: Node3D,
	sampler: RefCounted,
	rig_key: String,
	subnode: String,
	wx: float,
	wz: float,
	yaw: float = 0.0,
	sink_m: float = 0.14,
	scale_k: float = 1.0,
	excl_r: float = 7.0
) -> Node3D:
	var path := str(BESPOKE_RIG_PATHS.get(rig_key, ""))
	if path == "":
		return null
	var inst := _instantiate_glb_root(path, subnode)
	var used_hoist_fallback := false
	if inst == null and rig_key == "arete_windlass":
		inst = _instantiate_glb_root(str(BESPOKE_RIG_PATHS.get("cableway_hoist", "")), "")
		if inst != null:
			inst.name = "AreteRimWindlassGantry"
			used_hoist_fallback = true
	if inst == null:
		return null
	if rig_key == "cableway_hoist" or used_hoist_fallback or subnode == "Yuni_QanatMotherWellAndWindcatcher":
		_upgrade_rig_masonry_surfaces(inst)
	var gh := float(sampler.call("terrain_h", wx, wz))
	inst.position = Vector3(wx, gh - sink_m, wz)
	inst.rotation.y = yaw
	inst.scale = Vector3.ONE * scale_k
	parent.add_child(inst)
	homestead_count += 1
	if excl_r > 0.5:
		structure_exclusions.append(Vector3(wx, wz, excl_r))
	return inst


func place_trade_cargo(
	parent: Node3D,
	sampler: RefCounted,
	cargo_key: String,
	wx: float,
	wz: float,
	yaw: float = 0.0,
	scale_k: float = 1.0
) -> Node3D:
	var path := str(TRADE_CARGO_PATHS.get(cargo_key, ""))
	if path == "":
		return null
	var inst := _instantiate_glb_root(path)
	if inst == null:
		return null
	var gh := float(sampler.call("terrain_h", wx, wz))
	inst.position = Vector3(wx, gh - 0.04, wz)
	inst.rotation.y = yaw
	inst.scale = Vector3.ONE * scale_k
	parent.add_child(inst)
	return inst


func place_vloader_prop(
	parent: Node3D,
	sampler: RefCounted,
	col_id: String,
	key: String,
	wx: float,
	wz: float,
	yaw: float = 0.0,
	scale_k: float = 1.0,
	sink_m: float = 0.08
) -> Node3D:
	var inst := _instantiate_vloader_proto(col_id, key, 0, false)
	if inst == null:
		return null
	var gh := float(sampler.call("terrain_h", wx, wz))
	inst.position = Vector3(wx, gh - sink_m, wz)
	inst.rotation.y = yaw
	inst.scale = Vector3.ONE * scale_k
	parent.add_child(inst)
	return inst


func hydrate_exported_site_records(parent: Node3D, sampler: RefCounted, site_records: Array, core_box: Array) -> int:
	## Hydrates HTML `pending` / `placeholder` records from `station_meta.json["site_records"]` into real 1K-PBR
	## `yuni.glb`, `tents.glb`, `locus.glb`, and bespoke Yuni/Geomancer hero setpieces!
	var placed := 0
	var bx0 := float(core_box[0]) - 80.0
	var bz0 := float(core_box[1]) - 80.0
	var bx1 := float(core_box[2]) + 80.0
	var bz1 := float(core_box[3]) + 80.0
	for i: int in site_records.size():
		var rec: Dictionary = site_records[i]
		var wx := float(rec.get("x", 0.0))
		var wz := float(rec.get("z", 0.0))
		if wx < bx0 or wx > bx1 or wz < bz0 or wz > bz1:
			continue
		var ry := float(rec.get("ry", 0.0))
		var raw_k := str(rec.get("key", "")).trim_prefix("yuni:")
		var role := str(rec.get("role", "")).to_lower()
		var id_s := str(rec.get("id", "")).to_lower()
		# Skip raw compound perimeter wall segments on Weave-Step (`way:wall-*`, `palisade`) so we replace them cleanly
		if raw_k in ["wall", "palisade"]:
			continue
		var kit_id := "yuni"
		var mapped_k := raw_k
		if raw_k == "tent" or role == "tent" or id_s.contains("tent"):
			kit_id = "tents"
			mapped_k = "tn-dress-yuni"
		elif raw_k in ["awning"] or id_s.contains("awning"):
			kit_id = "tents"
			mapped_k = "tn-awning-m"
		elif raw_k == "salt_stack" or id_s.contains("stack"):
			place_trade_cargo(parent, sampler, "salt_block" if (i % 2 == 0) else "salt_bale", wx, wz, ry, 1.25)
			placed += 1
			continue
		elif raw_k == "hearth":
			place_vloader_prop(parent, sampler, "catalog-props", "yuni_sahelian_clay_oven", wx, wz, ry, 1.2)
			placed += 1
			continue
		elif raw_k == "quay" or role == "quay":
			kit_id = "locus"
			mapped_k = "infra_fishing_dock"
		elif raw_k == "qanat" or role == "qanat":
			place_bespoke_rig(parent, sampler, "yuni_trailside", "Yuni_QanatMotherWellAndWindcatcher", wx, wz, ry, 0.16, 1.0, 6.0)
			placed += 1
			continue
		elif raw_k in ["yard", "camp"]:
			place_yuni_piece(parent, sampler, "tents", "tn-dress-yuni", wx, wz, ry, i % 2, 0.12, 8.0)
			place_trade_cargo(parent, sampler, "machine_wax", wx + 4.5, wz + 2.0, ry + 0.3, 1.15)
			placed += 1
			continue
		elif raw_k in ["granary", "prop_granary_store"]:
			mapped_k = "prop_granary"
		elif raw_k in ["house", "mid_washed_house"]:
			mapped_k = ["poor_musgum", "poor_mud_house", "mid_bluewash_townhouse"][i % 3]
		elif raw_k in ["civic_bell_tower", "tower"]:
			mapped_k = "mid_round_tower_house"
		elif raw_k == "gate":
			mapped_k = "park_gatehouse"
		elif not _multikit.protos.has("yuni:" + mapped_k + "#0"):
			mapped_k = ["poor_musgum", "poor_compound", "poor_mud_house", "mid_courtyard_house"][i % 4]

		var inst := place_yuni_piece(parent, sampler, kit_id, mapped_k, wx, wz, ry, i % 2, 0.24, 8.5)
		if inst != null:
			placed += 1
	return placed


static func _rot2(center: Vector2, yaw: float, lx: float, lz: float) -> Vector2:
	var cs := cos(yaw)
	var sn := sin(yaw)
	return Vector2(center.x + lx * cs - lz * sn, center.y + lx * sn + lz * cs)


func build_yuni_homestead_compound(
	parent: Node3D,
	sampler: RefCounted,
	center: Vector2,
	yaw: float,
	style: String = "terrace_farm"
) -> Node3D:
	## Assembles a rich, culturally grounded Yuni frontier homestead compound:
	##   - Ribbed Musgum earth-shell domes & banco adobe courtyard house (`yuni.glb`)
	##   - Stilt granaries, animal corral, qanat mother-well & windcatcher, Sahelian loom & clay oven
	##   - Introduced Yuni canal poplars, courtyard fig/olive trees (`plants.glb`), and trade sheaves/bales!
	var grp := Node3D.new()
	grp.name = "YuniHomestead_" + style
	parent.add_child(grp)

	var p_main := _rot2(center, yaw, 0.0, 0.0)
	place_yuni_piece(grp, sampler, "yuni", "poor_compound" if style != "oasis_bath" else "mid_courtyard_house", p_main.x, p_main.y, yaw, 0, 0.25, 11.0)

	var p_mus1 := _rot2(center, yaw, -13.5, 4.5)
	place_yuni_piece(grp, sampler, "yuni", "poor_musgum", p_mus1.x, p_mus1.y, yaw + 0.45, 0, 0.24, 7.5)

	var p_mus2 := _rot2(center, yaw, -11.0, -8.5)
	place_yuni_piece(grp, sampler, "yuni", "poor_musgum" if style == "roper_relay" else "trade_dyer_yard", p_mus2.x, p_mus2.y, yaw - 0.3, 1, 0.24, 8.0)

	var p_gran := _rot2(center, yaw, 12.5, -6.5)
	place_yuni_piece(grp, sampler, "yuni", "prop_granary", p_gran.x, p_gran.y, yaw + 0.2, 0, 0.18, 4.5)
	var p_gran2 := _rot2(center, yaw, 15.8, -3.2)
	place_yuni_piece(grp, sampler, "yuni", "prop_granary", p_gran2.x, p_gran2.y, yaw - 0.15, 1, 0.18, 4.5)

	var p_pen := _rot2(center, yaw, 14.5, 8.5)
	place_yuni_piece(grp, sampler, "yuni", "prop_animal_pen", p_pen.x, p_pen.y, yaw, 0, 0.18, 6.5)

	var p_qanat := _rot2(center, yaw, -3.5, 14.5)
	if style == "roper_relay":
		place_bespoke_rig(grp, sampler, "yuni_trailside", "SiphonPits_FumaroleSulfurCondenser", p_qanat.x, p_qanat.y, yaw, 0.15, 1.0, 5.5)
	else:
		place_bespoke_rig(grp, sampler, "yuni_trailside", "Yuni_QanatMotherWellAndWindcatcher", p_qanat.x, p_qanat.y, yaw, 0.16, 1.0, 6.0)

	# Courtyard furniture & trade harvest props
	var p_loom := _rot2(center, yaw, -5.5, 7.2)
	place_vloader_prop(grp, sampler, "catalog-props", "yuni_sahelian_loom", p_loom.x, p_loom.y, yaw + 0.4, 1.05)
	var p_oven := _rot2(center, yaw, 5.2, 7.8)
	place_vloader_prop(grp, sampler, "catalog-props", "yuni_sahelian_clay_oven", p_oven.x, p_oven.y, yaw - 0.5, 1.1)
	var p_sheaf := _rot2(center, yaw, 9.2, -2.0)
	place_trade_cargo(grp, sampler, "frostoat_sheaf", p_sheaf.x, p_sheaf.y, yaw + 0.2, 1.15)
	var p_dye := _rot2(center, yaw, -7.8, -2.5)
	place_trade_cargo(grp, sampler, "saffron_bale" if style != "roper_relay" else "machine_wax", p_dye.x, p_dye.y, yaw - 0.2, 1.1)

	# Introduced Yuni courtyard olive & fig orchard trees (skip on subpolar roper_relay!)
	if style != "roper_relay":
		for tree_off: Array in [[-18.5, 11.0, "yuni_olive_valley"], [-19.5, -3.0, "yuni_fig_courtyard"], [6.5, 13.5, "yuni_fig_courtyard"], [18.0, -10.5, "yuni_olive_valley"]]:
			var pt := _rot2(center, yaw, float(tree_off[0]), float(tree_off[1]))
			place_vloader_prop(grp, sampler, "plants", str(tree_off[2]), pt.x, pt.y, yaw + float(tree_off[0]) * 0.1, 1.0, 0.18)

	return grp


func _upgrade_rig_masonry_surfaces(root: Node) -> void:
	if root is MeshInstance3D and (root as Node3D).visible:
		var mi := root as MeshInstance3D
		var nm := mi.name.to_lower()
		if nm.contains("pier") or nm.contains("plinth") or nm.contains("stone") or nm.contains("wall") or nm.contains("well") or nm.contains("tower") or nm.contains("base") or nm.contains("mason") or nm.contains("windcatcher") or nm.contains("shaft"):
			mi.material_override = _mats["banco_adobe"] if nm.contains("windcatcher") else _mats["ancient_ashlar"]
		elif nm.contains("drum") or nm.contains("winch") or nm.contains("frame") or nm.contains("beam") or nm.contains("timber"):
			mi.material_override = _mats["weathered_timber"]
	for ch: Node in root.get_children():
		_upgrade_rig_masonry_surfaces(ch)


func build_leaning_bradyseism_watch_ruin(parent: Node3D, sampler: RefCounted, wx: float, wz: float, tilt_deg: float = 11.5) -> Node3D:
	## Slabfields Station 2 (`leaner`, `KNOWN_ISSUES.md` l. 20): Ancient/Yuni cut-ashlar masonry watch-station ruins
	## visibly tilted by `11.5 deg` ENE magmatic-sill bradyseism against the level horizon!
	var grp := Node3D.new()
	grp.name = "BradyseismicTiltedWatchRuin"
	var gh := float(sampler.call("terrain_h", wx, wz))
	grp.position = Vector3(wx, gh - 0.55, wz)
	# Tilt plumb cut-ashlar masonry ENE along Leaner's 30 deg strike uplift!
	grp.rotation_degrees = Vector3(tilt_deg * 0.48, 26.0, -tilt_deg * 0.92)
	parent.add_child(grp)
	structure_exclusions.append(Vector3(wx, wz, 14.0))
	homestead_count += 1

	var mat_ash: Material = _mats["ancient_ashlar"]
	var mat_bas: Material = _mats["basalt_masonry"]
	# Crisp cut-stone ashlar plinth, square corner bastions, crenellated walls, window embrasures & fallen lintel!
	var parts := [
		[Vector3(0.0, 0.7, 0.0), Vector3(12.2, 2.2, 11.0), Vector3.ZERO, mat_bas],
		[Vector3(0.0, 1.9, 0.0), Vector3(10.6, 0.6, 9.6), Vector3.ZERO, mat_ash],
		[Vector3(-4.0, 5.4, -3.5), Vector3(2.2, 7.2, 2.2), Vector3.ZERO, mat_ash],
		[Vector3(4.0, 6.2, -3.5), Vector3(2.2, 8.8, 2.2), Vector3.ZERO, mat_ash],
		[Vector3(-4.0, 4.3, 3.5), Vector3(2.2, 5.0, 2.2), Vector3.ZERO, mat_ash],
		[Vector3(4.0, 3.6, 3.5), Vector3(2.2, 3.6, 2.2), Vector3.ZERO, mat_ash],
		# North curtain wall with upper window gap & broken crenellation merlons
		[Vector3(0.0, 3.3, -3.6), Vector3(6.2, 2.4, 0.95), Vector3.ZERO, mat_ash],
		[Vector3(-1.8, 5.6, -3.6), Vector3(2.2, 2.2, 0.95), Vector3.ZERO, mat_ash],
		[Vector3(1.8, 5.9, -3.6), Vector3(2.2, 2.8, 0.95), Vector3.ZERO, mat_ash],
		[Vector3(0.0, 6.85, -3.6), Vector3(4.8, 0.75, 1.05), Vector3.ZERO, mat_ash],
		# West curtain wall & merlons
		[Vector3(-4.1, 3.7, 0.0), Vector3(0.95, 3.2, 5.2), Vector3.ZERO, mat_ash],
		[Vector3(-4.1, 5.7, -1.4), Vector3(0.95, 1.1, 1.4), Vector3.ZERO, mat_ash],
		# Cracked fallen upper-storey lintel & cornice resting at the foot
		[Vector3(6.2, 1.2, 2.2), Vector3(4.6, 1.1, 1.4), Vector3(8.0, 22.0, -24.0), mat_ash],
	]
	for pi: int in parts.size():
		var pr: Array = parts[pi]
		var bm := BoxMesh.new()
		bm.size = pr[1] as Vector3
		bm.material = pr[3] as Material
		var mi := MeshInstance3D.new()
		mi.name = "RuinAshlar_%d" % pi
		mi.mesh = bm
		mi.position = pr[0] as Vector3
		mi.rotation_degrees = pr[2] as Vector3
		mi.create_trimesh_collision()
		grp.add_child(mi)

	# Outlaw lookouts' dressed Yuni shelter tent pitched inside the tilted ruin courtyard!
	var tent := _instantiate_kit_proto("tents", "tn-dress-yuni", 0)
	if tent != null:
		tent.position = Vector3(0.4, 2.2, 0.6)
		grp.add_child(tent)
	return grp


func build_ranjos_outlaw_fortress(parent: Node3D, sampler: RefCounted, center: Vector2, yaw: float = 0.35) -> Node3D:
	## Slabfields Station 3 (`halves`, `PLAN.md` §12 & `NOTES.md` l. 128):
	## The Yuni Outlaws' Seat (*Ranjos / Bushis* fortress camp) in Halves' sheltered pull-apart patera hollow!
	var grp := Node3D.new()
	grp.name = "RanjosOutlawSeat"
	parent.add_child(grp)

	# Central fortified outlaw watch-keep (`rich_tower_house`), gatehouse choke, Musgum quarters & raided caravan tents
	var p_keep := _rot2(center, yaw, 0.0, -4.0)
	place_yuni_piece(grp, sampler, "yuni", "rich_tower_house", p_keep.x, p_keep.y, yaw, 0, 0.30, 11.0)
	var p_gate := _rot2(center, yaw, 0.0, 16.5)
	place_yuni_piece(grp, sampler, "yuni", "park_gatehouse", p_gate.x, p_gate.y, yaw, 0, 0.26, 8.5)
	var p_bar1 := _rot2(center, yaw, -13.0, 3.5)
	place_yuni_piece(grp, sampler, "yuni", "poor_musgum", p_bar1.x, p_bar1.y, yaw + 0.5, 0, 0.24, 7.5)
	var p_bar2 := _rot2(center, yaw, 13.5, 2.5)
	place_yuni_piece(grp, sampler, "yuni", "trade_tavern", p_bar2.x, p_bar2.y, yaw - 0.4, 0, 0.24, 8.0)
	var p_t1 := _rot2(center, yaw, -10.5, 12.0)
	place_yuni_piece(grp, sampler, "tents", "tn-dress-yuni", p_t1.x, p_t1.y, yaw + 0.8, 0, 0.16, 6.0)
	var p_t2 := _rot2(center, yaw, 11.5, 12.5)
	place_yuni_piece(grp, sampler, "tents", "tn-dress-yuni", p_t2.x, p_t2.y, yaw - 0.7, 1, 0.16, 6.0)

	# Dry-stone basalt breastwork rampart blocks ringing the outlaw compound
	var mat_bas: Material = _mats["basalt_masonry"]
	for bi: int in 10:
		var ang := lerpf(-2.4, 2.4, float(bi) / 9.0)
		if absf(ang) < 0.28:
			continue # leave gate opening clear!
		var pr := _rot2(center, yaw, sin(ang) * 20.5, cos(ang) * 18.5)
		var gh := float(sampler.call("terrain_h", pr.x, pr.y))
		var bmi := MeshInstance3D.new()
		bmi.name = "RampartBastion_%d" % bi
		bmi.mesh = TbTerrain.build_angular_basalt_block(Vector3(5.4, 2.5, 2.0), mat_bas, 8200 + bi * 17)
		bmi.position = Vector3(pr.x, gh + 0.85, pr.y)
		bmi.rotation.y = yaw - ang
		bmi.create_trimesh_collision()
		grp.add_child(bmi)

	# Authentic Frontier Outlaw Trailside Setpieces (`Outlaws_BrokenCountAndSaltThirsters` & `Outlaws_GlassEatersAndTinSkulls`)!
	var p_out1 := _rot2(center, yaw, -6.0, 7.5)
	place_bespoke_rig(grp, sampler, "frontier_trailside", "Outlaws_BrokenCountAndSaltThirsters", p_out1.x, p_out1.y, yaw + 0.3, 0.12, 1.0, 5.0)
	var p_out2 := _rot2(center, yaw, 6.5, 8.0)
	place_bespoke_rig(grp, sampler, "frontier_trailside", "Outlaws_GlassEatersAndTinSkulls", p_out2.x, p_out2.y, yaw - 0.4, 0.12, 1.0, 5.0)

	# Raided machine-wax, spinner-cord & oxhide copper loot stacks + bronze signal mirror tripod!
	for loot: Array in [[-3.5, 4.0, "machine_wax"], [4.2, 3.5, "spinner_cord"], [2.0, -11.5, "copper_oxhide"]]:
		var pl := _rot2(center, yaw, float(loot[0]), float(loot[1]))
		place_trade_cargo(grp, sampler, str(loot[2]), pl.x, pl.y, yaw + float(loot[0]) * 0.2, 1.15)

	# Signal-mirror heliograph post on raised basalt plinth
	var p_mir := _rot2(center, yaw, 16.5, -10.5)
	var g_mir := float(sampler.call("terrain_h", p_mir.x, p_mir.y))
	var mir_mi := MeshInstance3D.new()
	mir_mi.name = "OutlawHeliographMirror"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.68
	cyl.bottom_radius = 0.68
	cyl.height = 0.10
	cyl.material = _mats["bronze_mirror"]
	mir_mi.mesh = cyl
	mir_mi.position = Vector3(p_mir.x, g_mir + 2.2, p_mir.y)
	mir_mi.rotation_degrees = Vector3(68.0, rad_to_deg(yaw), 0.0)
	grp.add_child(mir_mi)
	return grp


# ==============================================================================
# ENDEMIC HEXAPOD FAUNA & INTRODUCED YUNI LIVESTOCK / CARAVAN SPAWNING
# ==============================================================================

func spawn_cable_stryder_on_span(parent: Node3D, span: Dictionary, t0: float, inverted_sleeper: bool, seed_i: int) -> Node3D:
	var inst := _instantiate_vloader_proto("fauna", "cable-stryder", 0, true)
	if inst == null:
		return null
	parent.add_child(inst)
	_bump_species("cable-stryder", 1)
	var p0 := TbTerrain.sample_kspan_point(span, t0)
	var p1 := TbTerrain.sample_kspan_point(span, minf(1.0, t0 + 0.03))
	var dir := (p1 - p0).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector3.FORWARD
	inst.position = p0 + Vector3(0.0, -0.55 if inverted_sleeper else 0.18, 0.0)
	inst.rotation.y = atan2(dir.x, dir.z)
	if inverted_sleeper:
		inst.rotation.z = PI
	_cable_walkers.append({
		"node": inst,
		"span": span,
		"t": t0,
		"dir_sign": 1.0 if (seed_i % 2 == 0) else -1.0,
		"speed": 0.0 if inverted_sleeper else lerpf(0.025, 0.045, KRand.unit(KRand._hash3(seed_i, 1, 2, 3))),
		"inverted": inverted_sleeper,
		"phase": float(seed_i % 17) * 0.6,
	})
	return inst


func spawn_ground_hexapod(
	parent: Node3D,
	sampler: RefCounted,
	species_key: String,
	wx: float,
	wz: float,
	yaw: float,
	scale_k: float = 1.0,
	roam_r: float = 6.0,
	walk_speed: float = 0.85,
	yoked_plough: bool = false
) -> Node3D:
	var inst := _instantiate_vloader_proto("fauna", species_key, 0, true)
	if inst == null:
		return null
	var gh := float(sampler.call("terrain_h", wx, wz))
	var wh := float(sampler.call("water_h", wx, wz))
	if wh > gh + 0.08:
		inst.free()
		return null
	inst.position = Vector3(wx, gh, wz)
	inst.rotation.y = yaw
	inst.scale = Vector3.ONE * scale_k
	parent.add_child(inst)
	_bump_species(species_key, 1)

	if yoked_plough:
		# Timber yoke bar & sledge/plough beam behind domesticated Yuni Ghaunt-Oxen!
		var sled := _instantiate_vloader_proto("carts-sleds", "fellgang_common_ice_sledge", 0, false)
		if sled != null:
			sled.position = Vector3(0.0, 0.02, -2.65)
			sled.scale = Vector3.ONE * 0.82
			inst.add_child(sled)

	_ground_hexapods.append({
		"node": inst,
		"home": Vector2(wx, wz),
		"pos": Vector2(wx, wz),
		"yaw": yaw,
		"roam_r": roam_r,
		"speed": walk_speed,
		"scale": scale_k,
		"phase": absf(wx * 0.13 + wz * 0.17),
		"species": species_key,
	})
	return inst


func spawn_yuni_livestock_and_caravan(
	parent: Node3D,
	sampler: RefCounted,
	center: Vector2,
	road_yaw: float,
	include_wagon: bool = true,
	include_ghaunt_ox_team: bool = true
) -> void:
	var sp := _ensure_spawner(parent)

	# 1. Yuni Guild Bactrian Camel + High-Wheeled Caravan Wagon (`yuni_high_wheel_caravan_wagon`)
	if include_wagon:
		var pw := _rot2(center, road_yaw, -8.0, 17.5)
		var ghw := float(sampler.call("terrain_h", pw.x, pw.y))
		var whw := float(sampler.call("water_h", pw.x, pw.y))
		if whw <= ghw + 0.05:
			var rig := sp.spawn_hitched_rig({
				"fauna": "bactrian-camel",
				"tack": ["Slot_Tack_YuniGuild"],
				"trailer": "yuni_high_wheel_caravan_wagon",
			})
			if not rig.is_empty():
				var p_a := _rot2(center, road_yaw, -16.0, 17.5)
				var p_b := _rot2(center, road_yaw, 12.0, 17.5)
				var poly := PackedVector3Array([
					Vector3(p_a.x, float(sampler.call("terrain_h", p_a.x, p_a.y)), p_a.y),
					Vector3(pw.x, ghw, pw.y),
					Vector3(p_b.x, float(sampler.call("terrain_h", p_b.x, p_b.y)), p_b.y),
				])
				sp.pose_along_polyline(rig, poly, 8.0, 0.0, 0.05)
				_bump_species("bactrian-camel", 1)

	# 2. Yuni Pack Donkeys, Goats, Sheep & Herding Dog around corral (`prop_animal_pen`)
	var herd_specs := [
		["donkey", 11.0, 13.5, 0.4, ["Slot_Tack_WaterPanniers"]],
		["goat", 14.0, 7.5, 1.2, []],
		["goat", 15.8, 9.2, -0.8, []],
		["sheep", 13.2, 10.0, 2.1, []],
		["sheep", 16.2, 6.8, -1.6, []],
		["herding_dog", 9.8, 10.8, -0.3, []],
	]
	for hs: Array in herd_specs:
		var sp_id := str(hs[0])
		var ph := _rot2(center, road_yaw, float(hs[1]), float(hs[2]))
		var ghh := float(sampler.call("terrain_h", ph.x, ph.y))
		if float(sampler.call("water_h", ph.x, ph.y)) > ghh + 0.05:
			continue
		var unit_rec := sp.spawn_fauna(sp_id, hs[4] as Array)
		var unit := unit_rec.get("root", null) as Node3D
		if unit != null:
			parent.add_child(unit)
			unit.position = Vector3(ph.x, ghh, ph.y)
			unit.rotation.y = road_yaw + float(hs[3])
			_bump_species(sp_id, 1)

	# 3. Domesticated Yoked Woolly Ghaunt-Ox Terrace Team (`dom: true`)!
	if include_ghaunt_ox_team:
		for ox_i: int in 2:
			var pox := _rot2(center, road_yaw, -21.5 + float(ox_i) * 2.4, -14.0)
			spawn_ground_hexapod(parent, sampler, "ghaunt-ox", pox.x, pox.y, road_yaw + 0.25, 0.96, 1.4, 0.25, ox_i == 0)


func spawn_rigged_frontier_endemics(parent: Node3D, sampler: RefCounted, specs: Array) -> void:
	## Spawns verified `KratorCaravanSpawner` frontier endemics (`scree_runner`, `chamber_climber`, `slot_glider`).
	var sp := _ensure_spawner(parent)
	for rec: Array in specs:
		var sp_id := str(rec[0])
		var wx := float(rec[1])
		var wz := float(rec[2])
		var yaw := float(rec[3])
		var agl := float(rec[4]) if rec.size() > 4 else 0.0
		var gh := float(sampler.call("terrain_h", wx, wz))
		if agl <= 0.1 and float(sampler.call("water_h", wx, wz)) > gh + 0.05:
			continue
		var u_rec := sp.spawn_fauna(sp_id, [])
		var u := u_rec.get("root", null) as Node3D
		if u != null:
			parent.add_child(u)
			u.position = Vector3(wx, gh + agl, wz)
			u.rotation.y = yaw
			_bump_species(sp_id, 1)


func add_steam_wisp_column(parent: Node3D, pos: Vector3, tint: Color, height_m: float = 11.0, radius_m: float = 3.2) -> void:
	## Soft non-emissive billboard steam/fumarole vapor plume (fades cleanly with sky light, zero night-glow!).
	var mist_tex := OhFauna.ensure_mist_tex()
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_texture = mist_tex
	mat.albedo_color = Color(tint.r, tint.g, tint.b, clampf(tint.a, 0.06, 0.24))
	mat.roughness = 0.95
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var grp := Node3D.new()
	grp.name = "GeothermalSteamPlume"
	grp.position = pos
	parent.add_child(grp)
	var puffs: Array[MeshInstance3D] = []
	for i: int in 4:
		var qm := QuadMesh.new()
		var sc := radius_m * (0.85 + 0.42 * float(i))
		qm.size = Vector2(sc, sc * 1.15)
		qm.material = mat
		var mi := MeshInstance3D.new()
		mi.mesh = qm
		mi.position = Vector3(0.0, (float(i) + 0.4) * (height_m / 4.0), 0.0)
		grp.add_child(mi)
		puffs.append(mi)
	_steam_plumes.append({"root": grp, "puffs": puffs, "h": height_m, "r": radius_m, "phase": absf(pos.x * 0.1 + pos.z * 0.13)})


func step(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	# 1. Animate Cable-Stryders creeping along 3D catenary living cables (or breathing gently while inverted!)
	for cw_v: Variant in _cable_walkers:
		var cw: Dictionary = cw_v
		var nd: Node3D = cw["node"]
		if nd == null or not is_instance_valid(nd):
			continue
		var sp_d: Dictionary = cw["span"]
		var spd := float(cw["speed"])
		var ph := float(cw["phase"])
		if spd > 1e-4:
			var t_cur := float(cw["t"]) + spd * float(cw["dir_sign"]) * dt
			if t_cur > 0.84:
				t_cur = 0.84
				cw["dir_sign"] = -1.0
			elif t_cur < 0.16:
				t_cur = 0.16
				cw["dir_sign"] = 1.0
			cw["t"] = t_cur
			var p0 := TbTerrain.sample_kspan_point(sp_d, t_cur)
			var t_ahead := clampf(t_cur + 0.025 * float(cw["dir_sign"]), 0.05, 0.95)
			var p1 := TbTerrain.sample_kspan_point(sp_d, t_ahead)
			var dv := p1 - p0
			nd.position = p0 + Vector3(0.0, 0.18 + 0.035 * sin(_clock * 5.2 + ph), 0.0)
			if dv.length_squared() > 1e-5:
				nd.rotation.y = atan2(dv.x, dv.z)
				nd.rotation.x = -atan2(dv.y, Vector2(dv.x, dv.z).length()) * 0.7
		else:
			nd.rotation.z = PI + 0.035 * sin(_clock * 1.4 + ph)

	# 2. Animate terrain-clamped ground hexapods (Halite-Sifters, Woolly Ghaunt-Oxen, Flenser-Hounds, Pipe-Borers, Slabhorns)
	if sampler != null:
		for gh_v: Variant in _ground_hexapods:
			var rec: Dictionary = gh_v
			var nd2: Node3D = rec["node"]
			if nd2 == null or not is_instance_valid(nd2):
				continue
			var ph2 := float(rec["phase"])
			var spd2 := float(rec["speed"])
			var roam := float(rec["roam_r"])
			var home: Vector2 = rec["home"]
			var ang := _clock * (spd2 / maxf(roam, 1.2)) * 0.45 + ph2
			var target := home + Vector2(cos(ang), sin(ang * 0.85)) * roam
			var cur: Vector2 = rec["pos"]
			var step_v := target - cur
			if step_v.length_squared() > 1e-5 and roam > 0.5:
				var next_p := cur + step_v.normalized() * minf(step_v.length(), spd2 * dt)
				var gh_n := float(sampler.call("terrain_h", next_p.x, next_p.y))
				var wh_n := float(sampler.call("water_h", next_p.x, next_p.y))
				if wh_n <= gh_n + 0.04:
					rec["pos"] = next_p
					var bob := 0.025 * absf(sin(_clock * (3.2 + spd2) + ph2))
					nd2.position = Vector3(next_p.x, gh_n + bob, next_p.y)
					var want_yaw := atan2(step_v.x, step_v.y)
					nd2.rotation.y = lerp_angle(nd2.rotation.y, want_yaw, clampf(dt * 2.4, 0.0, 1.0))
			# Subtle grazing / sifting head-body pitch
			nd2.rotation.x = 0.045 * sin(_clock * 1.9 + ph2)

	# 3. Drift geothermal steam wisps gently upward
	for pl_v: Variant in _steam_plumes:
		var pl: Dictionary = pl_v
		var puffs: Array = pl["puffs"]
		var h_tot := float(pl["h"])
		var ph_p := float(pl["phase"])
		for pi: int in puffs.size():
			var pmi: MeshInstance3D = puffs[pi]
			if pmi == null or not is_instance_valid(pmi):
				continue
			var cyc := fposmod((_clock * 0.14 + ph_p + float(pi) * 0.25), 1.0)
			pmi.position = Vector3(sin(_clock * 0.6 + float(pi)) * 0.45 * cyc, 0.4 + cyc * h_tot, cos(_clock * 0.5 + float(pi)) * 0.45 * cyc)
