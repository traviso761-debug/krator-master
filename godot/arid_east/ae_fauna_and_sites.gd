extends RefCounted
## ARID EAST (SE DESERT / BOWL, E BADLANDS & EAST ABYSS) FAUNA, CARAVANS & CULTURAL SETPIECES
## (`godot/arid_east/ae_fauna_and_sites.gd`).
##
## Implements:
##   1. Ecological Fauna Rosters matching exact regional biogeography:
##      - `bowl-sedesert` & `ebadlands`: Mostly terrestrial (~85-95% terrestrial mammals, birds,
##        reptiles & amphibians: dromedary, Bactrian camel, desert oryx, brine-flat onager,
##        badland bighorn, cliff pronghorn, mule deer, desert coyote, badland cougar, suevite lynx,
##        viscacha, pack ostrich, runnerbird, flamingo, condor, desert kite, wadi swift, frilled
##        lizard, rock lizard, giant oasis terrapin, kipuka tortoise, giant spadefoot, acid-pool
##        eel, and procedural S-curving Horned Sand Viper), plus sparing (~10%) grounded endemics
##        (`bowl-mantis`, `salt-beetle`, `badland-digger`, `slabhorn`).
##      - `eastabyss`: Balanced ~50/50 terrestrial + dense-air (2.0 atm) alien/Palaeozoic fauna on
##        every station (4 terrestrial + 4 alien species per station): wading `abyss_flamingo`,
##        `abyss_marsh_emu`, `abyssal-saiga`, `brine-flat-onager`, `abyss-hyena`, `water-buffalo`,
##        `abyss_frilled_lizard` alongside 6-limbed soaring `rim-glider`, 4.4 m 6-limbed stilt
##        `dunewalker`, 6-legged sabkha `dune-runner`, 2.2 m `giant-brine-crab`, coal-swamp
##        `marsh-strider` & `reedneck`, untacked 1.1 m Meganeura `br_giant_dragonfly`, and wild
##        3.5 m `abyss_riding_lizard` / `abyss_pack_lizard` monitor-saurians.
##   2. 100% 1K-PBR hide/plumage/scale/chitin fallback materials on `fauna.glb` static prototypes +
##      glossy 3D corneal/compound gaze eyes (`roughness <= 0.03`, `clearcoat = 1.0`, `0` emission).
##   3. Slope-seated (`HillsideTerracePlinth`) Cultural Setpieces (`0` Stalker mechs, `0` English):
##      - 8-Bay Rock-Cut Yuni Pointed-Arch Cliff Colonnade Arcade (`ebadlands/canyons`)
##      - Yuni Qanat Mother-Well Shafts & Vaulted *Sabil* Slot-Canyon Cistern (`ebadlands/slot-escarpment`)
##      - Valley Glacier Snout 1K Blue-Ice Cave Portal (`ebadlands/tundra`)
##      - Danakil Sulfur-Cutter Staging Camp & Geomancer Naphtha Tank-Wagon (`ebadlands/waste`)
##      - Abyss Cataract Promontory Watch-Parapet & Plunge Mist (`bowl-sedesert/abyss-cataract`)
##      - Kalut Yardang Lee-Shelter & Marching Dasri Salt Dromedary Train (`bowl-sedesert/erg-kaluts`)
##      - East Abyss Girder-Ruin Geomancer Post, Hot-Brine Naphtha Condenser & Reed-Cutters' Dock.

const KRand := preload("res://tests/rand/krand.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const CtbLiving := preload("res://catch_twins_bowl/ctb_caravans_and_fauna.gd")
const AeLandforms := preload("res://arid_east/ae_landforms_and_fx.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const TERRESTRIAL_SPECIES := {
	"dasri_train_salt_dromedary": true,
	"dromedary": true,
	"bactrian-camel": true,
	"donkey": true,
	"mule": true,
	"water-buffalo": true,
	"goat": true,
	"desert-oryx": true,
	"brine-flat-onager": true,
	"badland-bighorn": true,
	"pm_cliff_pronghorn": true,
	"mule-deer": true,
	"wild_desert_coyote": true,
	"badland-cougar": true,
	"suevite_lynx": true,
	"viscacha": true,
	"abyssal-saiga": true,
	"abyss-hyena": true,
	"outlands_pack_ostrich": true,
	"outlands_runnerbird": true,
	"abyss_flamingo": true,
	"abyss_marsh_emu": true,
	"condor": true,
	"carrion-condor": true,
	"desert-kite": true,
	"wadi-swift": true,
	"abyss_frilled_lizard": true,
	"rock-lizard": true,
	"giant-oasis-terrapin": true,
	"kipuka-tortoise": true,
	"giant-spadefoot": true,
	"acid-pool-eel": true,
	"horned_sand_viper": true,
}

const ALIEN_SPECIES := {
	"bowl-mantis": true,
	"salt-beetle": true,
	"badland-digger": true,
	"slabhorn": true,
	"rim-glider": true,
	"giant-brine-crab": true,
	"dune-runner": true,
	"dunewalker": true,
	"marsh-strider": true,
	"reedneck": true,
	"br_giant_dragonfly": true,
	"abyss_riding_lizard": true,
	"abyss_pack_lizard": true,
}

const VLOADER_FAUNA_KEYS := [
	"desert-oryx",
	"brine-flat-onager",
	"badland-bighorn",
	"mule-deer",
	"badland-cougar",
	"abyssal-saiga",
	"abyss-hyena",
	"carrion-condor",
	"desert-kite",
	"wadi-swift",
	"rock-lizard",
	"giant-oasis-terrapin",
	"kipuka-tortoise",
	"giant-spadefoot",
	"acid-pool-eel",
	"bowl-mantis",
	"salt-beetle",
	"badland-digger",
	"slabhorn",
	"rim-glider",
	"giant-brine-crab",
	"dune-runner",
	"dunewalker",
	"marsh-strider",
	"reedneck",
]

const KIT_PROTOS := [
	"yuni:mid_round_tower_house#0",
	"yuni:poor_stone_hut#0",
	"yuni:poor_compound#0",
	"yuni:prop_well#0",
	"yuni:prop_granary#0",
	"tents:tn-dress-yuni#0",
	"tents:tn-dress-yuni#1",
	"tents:tn-awning-m#0",
	"locus:infra_fishing_dock#0",
	"locus:civic_geomancer_chapterhouse#0",
]

const TRADE_CARGO_PATHS := {
	"sulfur_stack": "res://data/props/trade/sulfur_block_stack.glb",
	"salt_block": "res://data/props/trade/salt_block.glb",
	"salt_bale": "res://data/props/trade/matted_salt_bale.glb",
	"frankincense": "res://data/props/trade/frankincense_resin_sack.glb",
	"mezcal_rack": "res://data/props/trade/dasri_desert_mezcal_rack.glb",
}

const HERO_RIG_PATHS := {
	"cableway_hoist": "res://data/yuni/verge_naphtha_cableway_hoist_rig.glb",
	"yuni_trailside": "res://data/yuni/yuni_qiblai_geomancer_trailside_kit.glb",
	"frontier_trailside": "res://data/frontier/frontier_trailside_setpieces.glb",
}

static var _multikit: KratorMultikitCity = null
static var _vloader: KratorVehiclesLoader = null
static var _glb_cache: Dictionary = {}
static var _glossy_eye_mat: StandardMaterial3D = null
static var _amber_eye_mat: StandardMaterial3D = null
static var _fauna_pbr_mats: Dictionary = {}

var _mats: Dictionary = {}
var _spawner: KratorCaravanSpawner = null
var _rig_walkers: Array = []
var _proto_movers: Array = []
var _flyers: Array = []
var _vipers: Array = []
var _mist_plumes: Array = []
var _clock := 0.0
var species_counts: Dictionary = {}
var setpiece_count := 0
var structure_exclusions: Array[Vector3] = []


func clear_all() -> void:
	_rig_walkers.clear()
	_proto_movers.clear()
	_flyers.clear()
	_vipers.clear()
	_mist_plumes.clear()
	species_counts.clear()
	structure_exclusions.clear()
	setpiece_count = 0
	if _spawner != null and is_instance_valid(_spawner):
		if _spawner.get_parent() != null:
			_spawner.get_parent().remove_child(_spawner)
		_spawner.free()
	_spawner = null


static func _ensure_loaders() -> void:
	if _glossy_eye_mat == null:
		_glossy_eye_mat = StandardMaterial3D.new()
		_glossy_eye_mat.albedo_color = Color(0.03, 0.035, 0.045, 1.0)
		_glossy_eye_mat.roughness = 0.025
		_glossy_eye_mat.metallic = 0.08
		_glossy_eye_mat.clearcoat_enabled = true
		_glossy_eye_mat.clearcoat = 1.0
		_glossy_eye_mat.clearcoat_roughness = 0.025
		_glossy_eye_mat.emission_enabled = false
	if _amber_eye_mat == null:
		_amber_eye_mat = StandardMaterial3D.new()
		_amber_eye_mat.albedo_color = Color(0.72, 0.56, 0.14, 1.0)
		_amber_eye_mat.roughness = 0.03
		_amber_eye_mat.metallic = 0.10
		_amber_eye_mat.clearcoat_enabled = true
		_amber_eye_mat.clearcoat = 1.0
		_amber_eye_mat.clearcoat_roughness = 0.025
		_amber_eye_mat.emission_enabled = false
	if _multikit == null:
		_multikit = KratorMultikitCity.new("res://data/kits", "yuni")
		for pk: String in KIT_PROTOS:
			_multikit.only_protos[pk] = true
		_multikit.ensure_kit("yuni")
		_multikit.ensure_kit("tents")
		_multikit.ensure_kit("locus")
	if _vloader == null:
		_vloader = KratorVehiclesLoader.new("res://data/vehicles")
		_vloader.bevel = false
		for fk: String in VLOADER_FAUNA_KEYS:
			_vloader.only_protos["fauna:" + fk + "#0"] = true
		_vloader.ensure_collection("fauna")


func ensure_materials(lib_dir: String, tex_fn: Callable) -> void:
	_ensure_loaders()
	if not _mats.is_empty():
		return
	_mats["navajo_ashlar"] = OhFauna.make_pbr(lib_dir + "rock.sandstone.navajo", tex_fn, Color(0.88, 0.58, 0.40), 0.80, 0.0, Vector3(0.28, 0.28, 0.28), true)
	_mats["red_ashlar"] = OhFauna.make_pbr(lib_dir + "rock.sandstone.bedded.red", tex_fn, Color(0.84, 0.50, 0.36), 0.82, 0.0, Vector3(0.26, 0.26, 0.26), true)
	_mats["varnish_cap"] = OhFauna.make_pbr(lib_dir + "rock.sandstone.varnish", tex_fn, Color(0.36, 0.30, 0.28), 0.62, 0.06, Vector3(0.30, 0.30, 0.30), true)
	_mats["ancient_ashlar"] = OhFauna.make_pbr(lib_dir + "concrete.ancient", tex_fn, Color(0.80, 0.76, 0.68), 0.84, 0.0, Vector3(0.28, 0.28, 0.28), true)
	_mats["travertine"] = OhFauna.make_pbr(lib_dir + "ground.travertine.white", tex_fn, Color(0.94, 0.90, 0.84), 0.66, 0.0, Vector3(0.32, 0.32, 0.32), true)
	_mats["glacier_snow"] = OhFauna.make_pbr(lib_dir + "ground.snow", tex_fn, Color(0.95, 0.97, 1.0), 0.74, 0.0, Vector3(0.24, 0.24, 0.24), true)
	_mats["glacier_ice"] = OhFauna.make_pbr(lib_dir + "ice.glacier", tex_fn, Color(0.62, 0.84, 0.96), 0.22, 0.04, Vector3(0.18, 0.18, 0.18), true)
	_mats["moraine_granite"] = OhFauna.make_pbr(lib_dir + "rock.granite.tor", tex_fn, Color(0.68, 0.66, 0.64), 0.82, 0.0, Vector3(0.26, 0.26, 0.26), true)
	_mats["weathered_wood"] = OhFauna.make_pbr(lib_dir + "wood.weathered_brown_planks", tex_fn, Color(0.64, 0.50, 0.38), 0.86, 0.0, Vector3(0.55, 0.55, 0.55), true)
	_mats["viper_sand_scale"] = OhFauna.make_pbr(lib_dir + "organic.scale", tex_fn, Color(0.82, 0.68, 0.48), 0.42, 0.04, Vector3(2.2, 2.2, 2.2), false)

	var mist_t := CtbLiving._ensure_mist_tex()
	var mist_m := StandardMaterial3D.new()
	mist_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mist_m.albedo_texture = mist_t
	mist_m.albedo_color = Color(0.94, 0.96, 0.99, 0.32)
	mist_m.roughness = 1.0
	mist_m.metallic_specular = 0.0
	mist_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mist_m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mist_m.emission_enabled = false
	_mats["mist_plume"] = mist_m

	var sulf_m := mist_m.duplicate() as StandardMaterial3D
	sulf_m.albedo_color = Color(0.95, 0.88, 0.48, 0.34)
	_mats["sulfur_plume"] = sulf_m

	var water_m := StandardMaterial3D.new()
	water_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_m.albedo_color = Color(0.18, 0.48, 0.52, 0.84)
	water_m.roughness = 0.06
	water_m.metallic = 0.08
	water_m.emission_enabled = false
	_mats["cistern_water"] = water_m

	if _fauna_pbr_mats.is_empty():
		var fur_cream := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.88, 0.82, 0.72), 0.80, 0.0, Vector3(1.6, 1.6, 1.6), true)
		var fur_tan := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.76, 0.60, 0.42), 0.82, 0.0, Vector3(1.6, 1.6, 1.6), true)
		var fur_tawny := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.72, 0.52, 0.34), 0.78, 0.0, Vector3(1.6, 1.6, 1.6), true)
		var fur_bighorn := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.58, 0.48, 0.38), 0.84, 0.0, Vector3(1.6, 1.6, 1.6), true)
		var fur_hyena := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.56, 0.48, 0.36), 0.84, 0.0, Vector3(1.8, 1.8, 1.8), true)
		var feather_dark := OhFauna.make_pbr(lib_dir + "organic.scale", tex_fn, Color(0.26, 0.22, 0.20), 0.68, 0.02, Vector3(2.0, 2.0, 2.0), true)
		var feather_kite := OhFauna.make_pbr(lib_dir + "organic.scale.terracotta", tex_fn, Color(0.62, 0.42, 0.28), 0.66, 0.02, Vector3(2.0, 2.0, 2.0), true)
		var reptile_olive := OhFauna.make_pbr(lib_dir + "organic.scale.olive", tex_fn, Color(0.46, 0.54, 0.36), 0.44, 0.04, Vector3(1.8, 1.8, 1.8), true)
		var reptile_shell := OhFauna.make_pbr(lib_dir + "organic.chitin.shingle", tex_fn, Color(0.42, 0.46, 0.32), 0.38, 0.06, Vector3(1.5, 1.5, 1.5), true)
		var eel_copper := OhFauna.make_pbr(lib_dir + "organic.scale.terracotta", tex_fn, Color(0.76, 0.44, 0.24), 0.26, 0.12, Vector3(2.0, 2.0, 2.0), true)
		var chitin_green := OhFauna.make_pbr(lib_dir + "organic.chitin.iridescent", tex_fn, Color(0.46, 0.68, 0.34), 0.32, 0.10, Vector3(1.8, 1.8, 1.8), true)
		var chitin_pale_salt := OhFauna.make_pbr(lib_dir + "organic.chitin", tex_fn, Color(0.86, 0.78, 0.68), 0.38, 0.08, Vector3(1.5, 1.5, 1.5), true)
		var chitin_rust_crab := OhFauna.make_pbr(lib_dir + "organic.chitin.scale", tex_fn, Color(0.84, 0.52, 0.38), 0.36, 0.10, Vector3(1.4, 1.4, 1.4), true)
		var chitin_stilt := OhFauna.make_pbr(lib_dir + "organic.comb.throat", tex_fn, Color(0.66, 0.54, 0.40), 0.46, 0.08, Vector3(1.4, 1.4, 1.4), true)
		var patagial_hide := OhFauna.make_pbr(lib_dir + "organic.pleat.skin", tex_fn, Color(0.58, 0.46, 0.42), 0.54, 0.04, Vector3(1.6, 1.6, 1.6), true)
		var swamp_hide := OhFauna.make_pbr(lib_dir + "organic.scale.olive", tex_fn, Color(0.38, 0.50, 0.38), 0.48, 0.04, Vector3(1.5, 1.5, 1.5), true)

		_fauna_pbr_mats["desert-oryx"] = fur_cream
		_fauna_pbr_mats["brine-flat-onager"] = fur_tan
		_fauna_pbr_mats["abyssal-saiga"] = fur_tan
		_fauna_pbr_mats["badland-bighorn"] = fur_bighorn
		_fauna_pbr_mats["mule-deer"] = fur_bighorn
		_fauna_pbr_mats["badland-cougar"] = fur_tawny
		_fauna_pbr_mats["abyss-hyena"] = fur_hyena
		_fauna_pbr_mats["carrion-condor"] = feather_dark
		_fauna_pbr_mats["desert-kite"] = feather_kite
		_fauna_pbr_mats["wadi-swift"] = feather_kite
		_fauna_pbr_mats["rock-lizard"] = reptile_olive
		_fauna_pbr_mats["giant-oasis-terrapin"] = reptile_shell
		_fauna_pbr_mats["kipuka-tortoise"] = reptile_shell
		_fauna_pbr_mats["giant-spadefoot"] = reptile_olive
		_fauna_pbr_mats["acid-pool-eel"] = eel_copper
		_fauna_pbr_mats["bowl-mantis"] = chitin_green
		_fauna_pbr_mats["salt-beetle"] = chitin_pale_salt
		_fauna_pbr_mats["badland-digger"] = chitin_stilt
		_fauna_pbr_mats["slabhorn"] = chitin_stilt
		_fauna_pbr_mats["rim-glider"] = patagial_hide
		_fauna_pbr_mats["giant-brine-crab"] = chitin_rust_crab
		_fauna_pbr_mats["dune-runner"] = chitin_pale_salt
		_fauna_pbr_mats["dunewalker"] = chitin_stilt
		_fauna_pbr_mats["marsh-strider"] = swamp_hide
		_fauna_pbr_mats["reedneck"] = swamp_hide


func _ensure_spawner(parent: Node3D) -> KratorCaravanSpawner:
	if _spawner == null or not is_instance_valid(_spawner):
		_spawner = KratorCaravanSpawner.new()
		_spawner.name = "AridEastFaunaAndCaravanSpawner"
		parent.add_child(_spawner)
	return _spawner


func _bump_species(sp: String, n: int = 1) -> void:
	species_counts[sp] = int(species_counts.get(sp, 0)) + n


func fill_ecological_stats(stats: Dictionary) -> void:
	var terr_sp := 0
	var alien_sp := 0
	var terr_ind := 0
	var alien_ind := 0
	for sp_k: String in species_counts.keys():
		var cnt := int(species_counts[sp_k])
		if cnt <= 0:
			continue
		if TERRESTRIAL_SPECIES.has(sp_k):
			terr_sp += 1
			terr_ind += cnt
		elif ALIEN_SPECIES.has(sp_k):
			alien_sp += 1
			alien_ind += cnt
		else:
			terr_sp += 1
			terr_ind += cnt
	var tot_sp := terr_sp + alien_sp
	var tot_ind := terr_ind + alien_ind
	stats["fauna_total"] = tot_ind
	stats["fauna_species"] = tot_sp
	stats["terrestrial_species_count"] = terr_sp
	stats["alien_species_count"] = alien_sp
	stats["terrestrial_individuals"] = terr_ind
	stats["alien_individuals"] = alien_ind
	stats["terrestrial_species_ratio"] = (float(terr_sp) / float(tot_sp)) if tot_sp > 0 else 1.0
	stats["terrestrial_fauna_ratio"] = (float(terr_ind) / float(tot_ind)) if tot_ind > 0 else 1.0
	stats["setpieces_placed"] = setpiece_count


static func _upgrade_glossy_eyes_recursive(node: Node) -> int:
	_ensure_loaders()
	var upgraded := 0
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch: Node in cur.get_children():
			stack.append(ch)
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			var nm_l := mi.name.to_lower()
			if mi.material_override is StandardMaterial3D:
				(mi.material_override as StandardMaterial3D).emission_enabled = false
			if nm_l.contains("eye") or nm_l.contains("cornea") or nm_l.contains("pupil"):
				mi.material_override = _glossy_eye_mat
				upgraded += 1
			elif mi.mesh != null:
				for si: int in mi.mesh.get_surface_count():
					var sm := mi.mesh.surface_get_material(si)
					if sm is StandardMaterial3D:
						var sm_std := sm as StandardMaterial3D
						sm_std.emission_enabled = false
						var r_nm := sm_std.resource_name.to_lower()
						if r_nm.contains("eye") or r_nm.contains("cornea") or r_nm.contains("pupil"):
							mi.set_surface_override_material(si, _glossy_eye_mat)
							upgraded += 1
	return upgraded


static func _instantiate_vloader_fauna(key: String) -> Node3D:
	_ensure_loaders()
	var rec := _vloader.get_proto("fauna", key, 0)
	if rec.is_empty():
		return null
	var root := Node3D.new()
	root.name = ("FaunaProto_" + key).validate_node_name()
	var am := ArrayMesh.new()
	var has_eye := false
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var fam := str(sd.get("fam", "")).to_lower()
		var mat: Material = sd.get("material", null)
		if fam.contains("eye") or fam.contains("cornea") or fam.contains("pupil"):
			mat = _glossy_eye_mat
			has_eye = true
		elif _fauna_pbr_mats.has(key):
			mat = _fauna_pbr_mats[key]
		if mat != null:
			am.surface_set_material(si, mat)
	var mi := MeshInstance3D.new()
	mi.name = "BodyMesh"
	mi.mesh = am
	root.add_child(mi)

	if not has_eye:
		var aabb := am.get_aabb()
		var eye_r := clampf(minf(aabb.size.x, aabb.size.y) * 0.052, 0.018, 0.078)
		var head_z := aabb.position.z + aabb.size.z * 0.84
		var head_y := aabb.position.y + aabb.size.y * 0.70
		var eye_x := maxf(eye_r * 1.55, aabb.size.x * 0.20)
		var sph := SphereMesh.new()
		sph.radius = eye_r
		sph.height = eye_r * 2.0
		sph.radial_segments = 10
		sph.rings = 6
		sph.material = _glossy_eye_mat
		for sgn: float in [-1.0, 1.0]:
			var emi := MeshInstance3D.new()
			emi.name = "GlossyEye_%s" % ("L" if sgn < 0.0 else "R")
			emi.mesh = sph
			emi.position = Vector3(sgn * eye_x, head_y, head_z)
			root.add_child(emi)
	return root


static func _instantiate_kit_piece(kit_id: String, key: String, variant: int = 0) -> Node3D:
	_ensure_loaders()
	var full_k := "%s:%s#%d" % [kit_id, key, variant]
	if not _multikit.protos.has(full_k):
		full_k = "%s:%s#0" % [kit_id, key]
	if not _multikit.protos.has(full_k):
		return null
	var rec: Dictionary = _multikit.protos[full_k]
	var root := Node3D.new()
	root.name = "%s_%s" % [kit_id, key]
	var am := ArrayMesh.new()
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var mat: Material = sd.get("material", null)
		if mat is StandardMaterial3D and (bool(sd.get("emissive", false)) or str(sd.get("fam", "")) == "glowmat"):
			var dm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			dm.emission_enabled = false
			dm.emission_energy_multiplier = 0.0
			mat = dm
		if mat != null:
			am.surface_set_material(si, mat)
	var mi := MeshInstance3D.new()
	mi.name = "KitBody"
	mi.mesh = am
	root.add_child(mi)
	return root


static func _instantiate_glb(glb_path: String) -> Node3D:
	if not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		return null
	if not _glb_cache.has(glb_path):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(st)
		if doc.append_from_file(ProjectSettings.globalize_path(glb_path), st) == OK:
			var gen := doc.generate_scene(st) as Node3D
			if gen != null:
				_strip_emissives_and_colliders(gen)
			_glb_cache[glb_path] = gen
		else:
			_glb_cache[glb_path] = null
	var cached: Variant = _glb_cache[glb_path]
	if cached == null:
		return null
	return (cached as Node3D).duplicate() as Node3D


static func _strip_emissives_and_colliders(node: Node) -> void:
	if node == null:
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var nm_l := mi.name.to_lower()
		if nm_l.contains("convcolonly") or nm_l.contains("collider"):
			mi.visible = false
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
		_strip_emissives_and_colliders(ch)


# ==============================================================================
# DRY-GROUND & 8-POINT `HillsideTerracePlinth` PLACEMENT HELPERS
# ==============================================================================

func _find_dry_spot(sampler: RefCounted, cx: float, cz: float, search_r: float, margin_above_water: float = 0.65, max_slope_drop: float = 4.2, seed_i: int = 101) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	var box_min := Vector2(bx.x, bx.y)
	var box_max := Vector2(bx.z, bx.w)
	for step_i: int in 28:
		var wx := cx
		var wz := cz
		if step_i > 0:
			var a := float(step_i) * 2.39996 + float(seed_i % 17) * 0.35
			var rr := search_r * sqrt(float(step_i) / 28.0)
			wx = clampf(cx + cos(a) * rr, box_min.x + 16.0, box_max.x - 16.0)
			wz = clampf(cz + sin(a) * rr, box_min.y + 16.0, box_max.y - 16.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := AeLandforms._max_perim_water(sampler, wx, wz, 5.0)
		if gh < wh + margin_above_water:
			continue
		var lo := AeLandforms._min_perim_y(sampler, wx, wz, 4.5)
		if gh - lo > max_slope_drop:
			continue
		return Vector3(wx, gh, wz)
	var fb_x := clampf(cx, box_min.x + 18.0, box_max.x - 18.0)
	var fb_z := clampf(cz, box_min.y + 18.0, box_max.y - 18.0)
	return Vector3(fb_x, float(sampler.call("terrain_h", fb_x, fb_z)), fb_z)


func _find_shore_spot(sampler: RefCounted, cx: float, cz: float, search_r: float, seed_i: int = 202) -> Vector3:
	## Finds a shallow wading / shoreline spot (`gh` between `wh - 0.35` and `wh + 1.15`).
	var bx: Vector4 = sampler.get("core_box")
	var box_min := Vector2(bx.x, bx.y)
	var box_max := Vector2(bx.z, bx.w)
	for step_i: int in 36:
		var a := float(step_i) * 2.39996 + float(seed_i % 19) * 0.31
		var rr := search_r * sqrt(float(step_i + 1) / 36.0)
		var wx := clampf(cx + cos(a) * rr, box_min.x + 14.0, box_max.x - 14.0)
		var wz := clampf(cz + sin(a) * rr, box_min.y + 14.0, box_max.y - 14.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if wh > -8500.0 and gh >= wh - 0.32 and gh <= wh + 1.25:
			return Vector3(wx, maxf(gh, wh - 0.18), wz)
	return _find_dry_spot(sampler, cx, cz, search_r, 0.20, 4.0, seed_i)


func _seat_with_terrace_plinth(parent: Node3D, sampler: RefCounted, node: Node3D, wx: float, wz: float, yaw: float, footprint_r: float, sink_m: float = 0.20, plinth_mat_key: String = "ancient_ashlar") -> void:
	var gh := float(sampler.call("terrain_h", wx, wz))
	var lo := AeLandforms._min_perim_y(sampler, wx, wz, clampf(footprint_r * 0.72, 2.5, 7.5))
	var drop := gh - lo
	var extra_sink := minf(drop * 0.36, 1.35) if drop > 0.32 else 0.0
	var base_y := gh - sink_m - extra_sink
	node.position = Vector3(wx, base_y, wz)
	node.rotation.y = yaw
	parent.add_child(node)
	structure_exclusions.append(Vector3(wx, wz, footprint_r + 1.5))
	setpiece_count += 1

	if drop > 0.28 and _mats.has(plinth_mat_key):
		var plinth_h := maxf(1.2, (base_y + 0.14) - (lo - 1.25))
		var cyl := CylinderMesh.new()
		cyl.top_radius = clampf(footprint_r * 0.80, 2.2, 8.2)
		cyl.bottom_radius = cyl.top_radius + 0.70
		cyl.height = plinth_h
		cyl.radial_segments = 12
		cyl.material = _mats[plinth_mat_key]
		var pmi := MeshInstance3D.new()
		pmi.name = "HillsideTerracePlinth"
		pmi.mesh = cyl
		pmi.position = Vector3(wx, (base_y + 0.14) - plinth_h * 0.5, wz)
		parent.add_child(pmi)


func _place_cargo(parent: Node3D, sampler: RefCounted, cargo_key: String, wx: float, wz: float, yaw: float) -> void:
	if not TRADE_CARGO_PATHS.has(cargo_key):
		return
	var inst := _instantiate_glb(TRADE_CARGO_PATHS[cargo_key])
	if inst == null:
		return
	var gh := float(sampler.call("terrain_h", wx, wz))
	inst.position = Vector3(wx, gh - 0.06, wz)
	inst.rotation.y = yaw
	parent.add_child(inst)


func _place_mist_plume(parent: Node3D, pos: Vector3, scale_w: float, scale_h: float, mat_key: String = "mist_plume") -> void:
	var root := Node3D.new()
	root.name = "VaporPlume"
	root.position = pos
	var qm := QuadMesh.new()
	qm.size = Vector2(scale_w, scale_h)
	qm.material = _mats.get(mat_key, _mats.get("mist_plume"))
	for k: int in 2:
		var mi := MeshInstance3D.new()
		mi.mesh = qm
		mi.rotation.y = float(k) * (PI * 0.5)
		mi.position.y = scale_h * 0.45
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	parent.add_child(root)
	_mist_plumes.append({"node": root, "base_y": pos.y, "phase": pos.x * 0.13 + pos.z * 0.09, "amp": scale_h * 0.12})


func _place_krator_script_stele(parent: Node3D, sampler: RefCounted, wx: float, wz: float, yaw: float, tongue: String = "yuni", stone_mat_key: String = "navajo_ashlar") -> void:
	var stele := Node3D.new()
	stele.name = "KratorScriptMilestoneStele"
	var body_bm := BoxMesh.new()
	body_bm.size = Vector3(0.86, 2.35, 0.36)
	body_bm.material = _mats.get(stone_mat_key, _mats.get("ancient_ashlar"))
	var body_mi := MeshInstance3D.new()
	body_mi.mesh = body_bm
	body_mi.position.y = 1.05
	stele.add_child(body_mi)

	# Canonical KScript engraved glyph tablet (strictly 0 English/Latin Label3Ds!)
	var plq_qm := QuadMesh.new()
	plq_qm.size = Vector2(0.58, 0.34)
	plq_qm.material = KScript.vothic_plaque_mat(tongue + " sabil", "marble")
	var plq_mi := MeshInstance3D.new()
	plq_mi.name = "KratorScriptGlyphTablet"
	plq_mi.mesh = plq_qm
	plq_mi.position = Vector3(0.0, 1.38, 0.19)
	_strip_emissives_and_colliders(plq_mi)
	stele.add_child(plq_mi)
	_seat_with_terrace_plinth(parent, sampler, stele, wx, wz, yaw, 1.6, 0.18, stone_mat_key)


# ==============================================================================
# FAUNA SPAWNERS (RIGGED + VLOADER 1K-PBR + PROCEDURAL HORNED SAND VIPER)
# ==============================================================================

func _build_polyline(sampler: RefCounted, cx: float, cz: float, rx: float, rz: float, n_pts: int, shore_mode: bool = false) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var bx: Vector4 = sampler.get("core_box")
	var box_min := Vector2(bx.x, bx.y)
	var box_max := Vector2(bx.z, bx.w)
	for i: int in range(n_pts + 1):
		var a := (float(i) / float(n_pts)) * TAU
		var px := clampf(cx + cos(a) * rx, box_min.x + 14.0, box_max.x - 14.0)
		var pz := clampf(cz + sin(a) * rz, box_min.y + 14.0, box_max.y - 14.0)
		var gh := float(sampler.call("terrain_h", px, pz))
		var wh := float(sampler.call("water_h", px, pz))
		var py := gh
		if wh > -8500.0:
			if shore_mode:
				py = maxf(gh, wh - 0.14)
			elif gh < wh + 0.35:
				# Nudge away from deep water onto dry shore
				var p_dry := _find_dry_spot(sampler, px, pz, 28.0, 0.45, 5.0, i * 17 + 5)
				px = p_dry.x; py = p_dry.y; pz = p_dry.z
		pts.append(Vector3(px, py, pz))
	return pts


func spawn_rigged_herd(
	parent: Node3D,
	sampler: RefCounted,
	preset_or_species: String,
	count: int,
	cx: float,
	cz: float,
	rx: float,
	rz: float,
	speed_mps: float,
	shore_mode: bool = false,
	fly_agl: float = 0.0
) -> int:
	var sp := _ensure_spawner(parent)
	var placed := 0
	var pts := _build_polyline(sampler, cx, cz, maxf(6.0, rx), maxf(6.0, rz), 16, shore_mode)
	if fly_agl > 0.5:
		for pi: int in pts.size():
			pts[pi] = pts[pi] + Vector3(0.0, fly_agl + 2.2 * sin(float(pi) * 0.8), 0.0)
	var sp_count_key := preset_or_species
	if KratorCaravanSpawner.CORRIDOR_PRESETS.has(preset_or_species):
		sp_count_key = str((KratorCaravanSpawner.CORRIDOR_PRESETS[preset_or_species] as Dictionary).get("fauna", preset_or_species))

	for i: int in count:
		var rig := sp.spawn_hitched_rig({"preset": preset_or_species, "fauna": sp_count_key, "tack": (KratorCaravanSpawner.CORRIDOR_PRESETS[preset_or_species]["tack"] if KratorCaravanSpawner.CORRIDOR_PRESETS.has(preset_or_species) else []), "trailer": (KratorCaravanSpawner.CORRIDOR_PRESETS[preset_or_species]["trailer"] if KratorCaravanSpawner.CORRIDOR_PRESETS.has(preset_or_species) else ""), "trailer_slots": (KratorCaravanSpawner.CORRIDOR_PRESETS[preset_or_species]["trailer_slots"] if KratorCaravanSpawner.CORRIDOR_PRESETS.has(preset_or_species) else []), "loop": true})
		if rig.is_empty():
			continue
		var c_node := rig.get("container") as Node3D
		if c_node != null:
			_upgrade_glossy_eyes_recursive(c_node)
		var d0 := float(i) * 14.5
		sp.pose_along_polyline(rig, pts, d0, speed_mps, 0.016)
		_rig_walkers.append({"rig": rig, "pts": pts, "dist": d0, "speed": speed_mps})
		placed += 1
	if placed > 0:
		_bump_species(sp_count_key, placed)
	return placed


func spawn_vloader_group(
	parent: Node3D,
	sampler: RefCounted,
	species_key: String,
	count: int,
	cx: float,
	cz: float,
	spread_r: float,
	scale_mul: float = 1.0,
	mode: String = "ground" # "ground", "shore", "pool", "soar"
) -> int:
	var placed := 0
	for i: int in count:
		var inst := _instantiate_vloader_fauna(species_key)
		if inst == null:
			continue
		var seed_i := int(absf(cx * 3.0 + cz * 7.0)) + i * 53 + species_key.hash()
		var pos := Vector3.ZERO
		if mode == "soar":
			var base_p := _find_dry_spot(sampler, cx, cz, spread_r, -50.0, 40.0, seed_i)
			pos = base_p + Vector3(cos(float(i) * 2.1) * spread_r * 0.55, 18.0 + 7.5 * float(i % 3), sin(float(i) * 2.1) * spread_r * 0.55)
		elif mode == "shore":
			pos = _find_shore_spot(sampler, cx + cos(float(i) * 2.3) * spread_r * 0.45, cz + sin(float(i) * 2.3) * spread_r * 0.45, spread_r, seed_i)
		elif mode == "pool":
			var sh_p := _find_shore_spot(sampler, cx, cz, spread_r, seed_i)
			var wh := float(sampler.call("water_h", sh_p.x, sh_p.z))
			pos = Vector3(sh_p.x, (wh - 0.08) if wh > -8500.0 else sh_p.y, sh_p.z)
		else:
			pos = _find_dry_spot(sampler, cx + cos(float(i) * 2.4) * spread_r * 0.5, cz + sin(float(i) * 2.4) * spread_r * 0.5, maxf(10.0, spread_r * 0.65), 0.45, 5.5, seed_i)

		var sc := scale_mul * (0.90 + 0.22 * KRand.unit(KRand._hash3(seed_i, i, 11, 23)))
		inst.scale = Vector3.ONE * sc
		inst.position = pos
		var yaw0 := KRand.unit(KRand._hash3(seed_i, i, 29, 41)) * TAU
		inst.rotation.y = yaw0
		parent.add_child(inst)

		if mode == "soar":
			_flyers.append({
				"node": inst,
				"center": Vector3(cx, pos.y, cz),
				"rad": maxf(16.0, spread_r * (0.58 + 0.16 * float(i % 3))),
				"ang": float(i) * (TAU / float(maxi(1, count))) + 0.35,
				"omega": 0.16 + 0.03 * float(i % 2),
			})
		else:
			_proto_movers.append({
				"node": inst,
				"anchor": pos,
				"yaw0": yaw0,
				"rad": (1.8 if mode == "pool" else 4.2) + 1.5 * float(i % 3),
				"phase": float(i) * 1.85,
				"speed": (0.55 if species_key in ["kipuka-tortoise", "giant-oasis-terrapin", "giant-brine-crab"] else 0.95),
				"shore": (mode in ["shore", "pool"]),
			})
		placed += 1
	if placed > 0:
		_bump_species(species_key, placed)
	return placed


func spawn_horned_sand_vipers(parent: Node3D, sampler: RefCounted, cx: float, cz: float, count: int = 2) -> int:
	## Procedural 1K-PBR S-curving Horned Sand Viper / Sidewinder with supraorbital horn scales & glossy 3D eyes!
	var placed := 0
	for vi: int in count:
		var spot := _find_dry_spot(sampler, cx + float(vi * 9 - 4), cz + float(vi * 7 - 3), 24.0, 0.55, 3.2, 880 + vi)
		var root := Node3D.new()
		root.name = "Fauna_horned_sand_viper_%d" % vi
		var am := ArrayMesh.new()
		var B := TbFlora._new_buf()
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for k: int in 13:
			var t := float(k) / 12.0
			var sx := sin(t * TAU * 1.65) * 0.24
			var sz := (t - 0.5) * 1.18
			var r_k := 0.042 * sin(clampf(t * 0.88 + 0.10, 0.06, 0.98) * PI)
			pts.append(Vector3(sx, r_k * 0.82, sz))
			rads.append(maxf(0.008, r_k))
		TbFlora._add_tube(B, pts, rads, 7, Color(0.76, 0.64, 0.46), Color(0.92, 0.80, 0.58), 4, 0.05)
		var head_p: Vector3 = pts[12]
		TbFlora._add_dome(B, head_p, 0.052, 0.034, 4, 7, Color(0.78, 0.66, 0.48), Color(0.90, 0.78, 0.58), 4, 0.06, true)
		# Supraorbital horn scales
		for sgn: float in [-1.0, 1.0]:
			TbFlora._add_tube(B, [head_p + Vector3(sgn * 0.028, 0.02, 0.01), head_p + Vector3(sgn * 0.042, 0.062, 0.015)], [0.008, 0.002], 4, Color(0.72, 0.58, 0.40), Color(0.88, 0.76, 0.56))
		TbFlora._buf_to_surface(am, B, _mats.get("viper_sand_scale"))
		var mi := MeshInstance3D.new()
		mi.mesh = am
		root.add_child(mi)

		# Glossy 3D amber corneal eyes (`roughness = 0.03`)
		var esph := SphereMesh.new()
		esph.radius = 0.013
		esph.height = 0.026
		esph.radial_segments = 8
		esph.rings = 5
		esph.material = _amber_eye_mat
		for sgn2: float in [-1.0, 1.0]:
			var emi := MeshInstance3D.new()
			emi.name = "GlossyEye_%s" % ("L" if sgn2 < 0.0 else "R")
			emi.mesh = esph
			emi.position = head_p + Vector3(sgn2 * 0.034, 0.018, 0.024)
			root.add_child(emi)

		root.position = spot
		root.rotation.y = float(vi) * 1.9 + 0.4
		parent.add_child(root)
		_vipers.append({"node": root, "anchor": spot, "yaw0": root.rotation.y, "phase": float(vi) * 2.1})
		placed += 1
	if placed > 0:
		_bump_species("horned_sand_viper", placed)
	return placed


# ==============================================================================
# BESPOKE PROCEDURAL CULTURAL ARCHITECTURE SETPIECES
# ==============================================================================

func _build_yuni_cliff_colonnade_arcade(parent: Node3D, sampler: RefCounted, hero_eye: Vector3, hero_tgt: Vector3) -> void:
	## 8-Bay Rock-Cut Yuni Pointed-Arch Cliff Colonnade Arcade (`ebadlands/canyons`)
	## carved into the Grand Staircase sandstone cliff wall, complete with pointed voussoir arches,
	## deep shaded rock-cut gallery shadow-recess, seep-fed carved water trough, and KratorScript plaque!
	var view_dir := (hero_tgt - hero_eye)
	view_dir.y = 0.0
	view_dir = view_dir.normalized() if view_dir.length_squared() > 1e-4 else Vector3(0.0, 0.0, -1.0)
	var right_dir := Vector3(-view_dir.z, 0.0, view_dir.x)

	# Seat directly at the dry Grand Staircase canyon-floor cliff foot facing hero_eye!
	var best_p := Vector3(hero_tgt.x, float(sampler.call("terrain_h", hero_tgt.x, hero_tgt.z)), hero_tgt.z)
	var best_yaw := atan2(hero_eye.x - best_p.x, hero_eye.z - best_p.z)

	var arcade := Node3D.new()
	arcade.name = "YuniCliffColonnadeArcade"
	var bays := 8
	var bay_w := 3.1
	var tot_w := float(bays) * bay_w
	var arcade_h := 5.8
	var arcade_d := 3.6
	var mat_stone: Material = _mats.get("navajo_ashlar")
	var mat_cap: Material = _mats.get("varnish_cap")

	# Continuous rock-cut floor stylobate & upper seep cornice entablature
	var stylo := BoxMesh.new()
	stylo.size = Vector3(tot_w + 2.2, 2.2, arcade_d + 1.6)
	stylo.material = mat_stone
	var stylo_mi := MeshInstance3D.new()
	stylo_mi.mesh = stylo
	stylo_mi.position = Vector3(0.0, -0.85, -0.3)
	arcade.add_child(stylo_mi)

	var back_wall := BoxMesh.new()
	back_wall.size = Vector3(tot_w + 1.8, arcade_h + 1.2, 1.4)
	back_wall.material = mat_cap
	var back_mi := MeshInstance3D.new()
	back_mi.mesh = back_wall
	back_mi.position = Vector3(0.0, arcade_h * 0.5, -arcade_d * 0.5 - 0.3)
	arcade.add_child(back_mi)

	var cornice := BoxMesh.new()
	cornice.size = Vector3(tot_w + 2.4, 0.95, arcade_d + 1.2)
	cornice.material = mat_stone
	var corn_mi := MeshInstance3D.new()
	corn_mi.mesh = cornice
	corn_mi.position = Vector3(0.0, arcade_h + 0.45, -0.1)
	arcade.add_child(corn_mi)

	# 9 rock-cut chamfered piers + 8 pointed two-leaf Yuni arches!
	var pier_bm := BoxMesh.new()
	pier_bm.size = Vector3(0.76, arcade_h * 0.66, 0.92)
	pier_bm.material = mat_stone
	var arch_leaf_bm := BoxMesh.new()
	arch_leaf_bm.size = Vector3(bay_w * 0.56, 0.62, 0.88)
	arch_leaf_bm.material = mat_stone

	for pi: int in range(bays + 1):
		var x_p := -tot_w * 0.5 + float(pi) * bay_w
		var pmi := MeshInstance3D.new()
		pmi.mesh = pier_bm
		pmi.position = Vector3(x_p, arcade_h * 0.33, arcade_d * 0.36)
		arcade.add_child(pmi)
		if pi < bays:
			var bx := x_p + bay_w * 0.5
			for sgn: float in [-1.0, 1.0]:
				var leaf := MeshInstance3D.new()
				leaf.mesh = arch_leaf_bm
				leaf.position = Vector3(bx + sgn * bay_w * 0.21, arcade_h * 0.79, arcade_d * 0.36)
				leaf.rotation.z = -sgn * 0.46
				arcade.add_child(leaf)

	# Carved seep-fed water trough along the colonnade front
	var trough := BoxMesh.new()
	trough.size = Vector3(8.5, 0.72, 1.05)
	trough.material = mat_stone
	var tr_mi := MeshInstance3D.new()
	tr_mi.mesh = trough
	tr_mi.position = Vector3(-2.5, 0.36, arcade_d * 0.5 + 0.85)
	arcade.add_child(tr_mi)

	var w_plane := BoxMesh.new()
	w_plane.size = Vector3(7.9, 0.08, 0.72)
	w_plane.material = _mats.get("cistern_water")
	var w_mi := MeshInstance3D.new()
	w_mi.mesh = w_plane
	w_mi.position = Vector3(-2.5, 0.68, arcade_d * 0.5 + 0.85)
	arcade.add_child(w_mi)

	_seat_with_terrace_plinth(parent, sampler, arcade, best_p.x, best_p.z, best_yaw, 13.5, 0.15, "navajo_ashlar")
	_place_krator_script_stele(parent, sampler, best_p.x + right_dir.x * 9.5, best_p.z + right_dir.z * 9.5, best_yaw, "yuni", "navajo_ashlar")


func _build_qanat_and_sabil_setpiece(parent: Node3D, sampler: RefCounted, _cx: float, _cz: float) -> void:
	## Yuni Qanat Mother-Well Shaft line + Vaulted Sandstone *Sabil* Cistern (`ebadlands/slot-escarpment`).
	var sabil_p := _find_dry_spot(sampler, 1466.0, -636.0, 18.0, 0.65, 3.2, 910)
	var sabil := Node3D.new()
	sabil.name = "YuniSabilSlotCistern"
	var mat_stone: Material = _mats.get("navajo_ashlar")

	var base_b := BoxMesh.new()
	base_b.size = Vector3(5.6, 3.1, 4.4)
	base_b.material = mat_stone
	var bmi := MeshInstance3D.new()
	bmi.mesh = base_b
	bmi.position.y = 1.55
	sabil.add_child(bmi)

	var vault := CylinderMesh.new()
	vault.top_radius = 2.15
	vault.bottom_radius = 2.15
	vault.height = 5.4
	vault.radial_segments = 14
	vault.material = mat_stone
	var vmi := MeshInstance3D.new()
	vmi.mesh = vault
	vmi.rotation.z = PI * 0.5
	vmi.position.y = 3.1
	sabil.add_child(vmi)

	var basin := BoxMesh.new()
	basin.size = Vector3(3.6, 0.65, 1.35)
	basin.material = _mats.get("travertine")
	var bsn_mi := MeshInstance3D.new()
	bsn_mi.mesh = basin
	bsn_mi.position = Vector3(0.0, 0.32, 2.75)
	sabil.add_child(bsn_mi)

	var wp := BoxMesh.new()
	wp.size = Vector3(3.1, 0.08, 0.95)
	wp.material = _mats.get("cistern_water")
	var wmi := MeshInstance3D.new()
	wmi.mesh = wp
	wmi.position = Vector3(0.0, 0.62, 2.75)
	sabil.add_child(wmi)

	_seat_with_terrace_plinth(parent, sampler, sabil, sabil_p.x, sabil_p.z, 0.45, 4.2, 0.18, "navajo_ashlar")
	_place_krator_script_stele(parent, sampler, sabil_p.x + 5.2, sabil_p.z + 2.4, 0.35, "yuni", "navajo_ashlar")

	# 4 aligned stone-ringed Qanat mother-well spoil collars leading upslope from the sabil!
	for qi: int in 4:
		var q_spot := _find_dry_spot(sampler, sabil_p.x - 16.0 - float(qi) * 18.0, sabil_p.z + 8.0 + float(qi) * 7.5, 8.0, 0.6, 4.5, 920 + qi)
		var collar := Node3D.new()
		collar.name = "QanatMotherWellCollar_%d" % qi
		var ring := CylinderMesh.new()
		ring.top_radius = 1.65
		ring.bottom_radius = 2.45
		ring.height = 0.95
		ring.radial_segments = 14
		ring.material = mat_stone
		var rmi := MeshInstance3D.new()
		rmi.mesh = ring
		rmi.position.y = 0.42
		collar.add_child(rmi)

		var throat := CylinderMesh.new()
		throat.top_radius = 1.05
		throat.bottom_radius = 1.05
		throat.height = 0.12
		throat.radial_segments = 12
		throat.material = _mats.get("varnish_cap")
		var tmi := MeshInstance3D.new()
		tmi.mesh = throat
		tmi.position.y = 0.91
		collar.add_child(tmi)
		_seat_with_terrace_plinth(parent, sampler, collar, q_spot.x, q_spot.z, float(qi) * 0.7, 2.6, 0.14, "navajo_ashlar")


# ==============================================================================
# PER-STATION POPULATION ENTRYPOINT (`populate_station_life_and_sites`)
# ==============================================================================

func populate_station_life_and_sites(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	hero_eye: Vector3,
	hero_tgt: Vector3,
	stats: Dictionary
) -> void:
	var cx := hero_tgt.x
	var cz := hero_tgt.z

	if biome_id == "bowl-sedesert":
		_populate_sedesert_station(parent, station_id, sampler, hero_eye, hero_tgt)
	elif biome_id == "ebadlands":
		_populate_ebadlands_station(parent, station_id, sampler, hero_eye, hero_tgt)
	elif biome_id == "eastabyss":
		_populate_eastabyss_station(parent, station_id, sampler, cx, cz)

	fill_ecological_stats(stats)


func _populate_sedesert_station(parent: Node3D, station_id: String, sampler: RefCounted, hero_eye: Vector3, hero_tgt: Vector3) -> void:
	## SE Desert (`bowl-sedesert`): ~88-95% terrestrial desert fauna + cultural setpieces for new stations.
	var cx := hero_tgt.x
	var cz := hero_tgt.z
	match station_id:
		"abyss-cataract":
			# Promontory lip watch-cairn, KratorScript warning stele, rising cataract mist & resting Dasri dromedaries
			var rim_p := _find_dry_spot(sampler, hero_eye.x - 10.0, hero_eye.z - 8.0, 22.0, 1.0, 4.0, 1001)
			_place_krator_script_stele(parent, sampler, rim_p.x, rim_p.z, atan2(hero_tgt.x - rim_p.x, hero_tgt.z - rim_p.z), "dasri", "red_ashlar")
			var tent := _instantiate_kit_piece("tents", "tn-awning-m", 0)
			if tent != null:
				var tp := _find_dry_spot(sampler, rim_p.x - 9.0, rim_p.z + 7.0, 16.0, 1.0, 3.2, 1002)
				_seat_with_terrace_plinth(parent, sampler, tent, tp.x, tp.z, 0.8, 4.5, 0.16, "red_ashlar")
				_place_cargo(parent, sampler, "frankincense", tp.x + 3.2, tp.z - 1.5, 0.4)
			for mi_i: int in 4:
				_place_mist_plume(parent, Vector3(3156.0 + float(mi_i) * 5.0, -4.0 - float(mi_i) * 5.5, 124.0 + float(mi_i) * 3.5), 18.0 + float(mi_i) * 4.0, 14.0 + float(mi_i) * 3.0, "mist_plume")
			spawn_rigged_herd(parent, sampler, "dromedary", 3, rim_p.x - 16.0, rim_p.z + 14.0, 18.0, 14.0, 0.95)
			spawn_vloader_group(parent, sampler, "desert-oryx", 3, rim_p.x - 32.0, rim_p.z + 24.0, 28.0, 1.0, "ground")
			spawn_vloader_group(parent, sampler, "wadi-swift", 6, 3155.0, 138.0, 42.0, 1.15, "soar")
			spawn_vloader_group(parent, sampler, "desert-kite", 2, 3135.0, 165.0, 55.0, 1.1, "soar")
			spawn_vloader_group(parent, sampler, "rock-lizard", 3, rim_p.x + 6.0, rim_p.z - 4.0, 18.0, 1.0, "ground")
			spawn_rigged_herd(parent, sampler, "abyss_frilled_lizard", 2, rim_p.x - 8.0, rim_p.z - 10.0, 12.0, 10.0, 0.85)

		"erg-kaluts":
			# Lee-side Kalut yardang wind-shelter camp + marching 4-dromedary Dasri salt train!
			var camp_p := _find_dry_spot(sampler, cx + 22.0, cz - 18.0, 34.0, 0.5, 3.0, 1011)
			var tent2 := _instantiate_kit_piece("tents", "tn-awning-m", 0)
			if tent2 != null:
				_seat_with_terrace_plinth(parent, sampler, tent2, camp_p.x, camp_p.z, 1.1, 4.5, 0.16, "ancient_ashlar")
			_place_cargo(parent, sampler, "salt_block", camp_p.x + 3.4, camp_p.z + 1.4, 0.3)
			_place_cargo(parent, sampler, "salt_bale", camp_p.x - 2.8, camp_p.z + 2.2, 1.2)
			_place_krator_script_stele(parent, sampler, camp_p.x + 6.0, camp_p.z - 3.5, 0.5, "dasri", "ancient_ashlar")
			spawn_rigged_herd(parent, sampler, "dasri_salt_train", 4, cx - 10.0, cz + 14.0, 42.0, 26.0, 1.45)
			spawn_vloader_group(parent, sampler, "desert-oryx", 4, cx - 42.0, cz - 30.0, 38.0, 1.05, "ground")
			spawn_rigged_herd(parent, sampler, "outlands_runnerbird", 3, cx + 30.0, cz + 28.0, 26.0, 22.0, 1.95)
			spawn_rigged_herd(parent, sampler, "wild_desert_coyote", 2, cx - 28.0, cz + 38.0, 24.0, 20.0, 1.35)
			spawn_horned_sand_vipers(parent, sampler, cx + 12.0, cz + 8.0, 2)
			spawn_vloader_group(parent, sampler, "desert-kite", 2, cx, cz, 64.0, 1.1, "soar")
			spawn_vloader_group(parent, sampler, "salt-beetle", 2, camp_p.x + 8.0, camp_p.z + 6.0, 16.0, 1.0, "ground")

		"bowl", "jabal-solta":
			spawn_rigged_herd(parent, sampler, "abyss_flamingo", 6, cx + 16.0, cz - 14.0, 28.0, 22.0, 0.75, true)
			spawn_vloader_group(parent, sampler, "brine-flat-onager", 4, cx - 34.0, cz + 24.0, 36.0, 1.0, "ground")
			spawn_rigged_herd(parent, sampler, "abyss_frilled_lizard", 3, cx + 22.0, cz + 18.0, 18.0, 14.0, 1.05)
			spawn_rigged_herd(parent, sampler, "wild_desert_coyote", 2, cx - 24.0, cz - 28.0, 22.0, 18.0, 1.35)
			spawn_vloader_group(parent, sampler, "desert-kite", 2, cx, cz, 58.0, 1.1, "soar")
			spawn_vloader_group(parent, sampler, "salt-beetle", 2, cx + 10.0, cz + 12.0, 18.0, 1.0, "ground")

		"oasis":
			spawn_vloader_group(parent, sampler, "desert-oryx", 4, cx + 26.0, cz - 24.0, 34.0, 1.05, "ground")
			spawn_rigged_herd(parent, sampler, "outlands_runnerbird", 3, cx - 22.0, cz + 20.0, 24.0, 18.0, 1.85)
			spawn_vloader_group(parent, sampler, "giant-oasis-terrapin", 3, cx + 8.0, cz + 6.0, 24.0, 1.0, "shore")
			spawn_vloader_group(parent, sampler, "wadi-swift", 5, cx, cz, 46.0, 1.1, "soar")
			spawn_vloader_group(parent, sampler, "rock-lizard", 3, cx - 14.0, cz - 12.0, 18.0, 1.0, "ground")
			spawn_horned_sand_vipers(parent, sampler, cx + 32.0, cz + 26.0, 2)

		"mantis":
			spawn_vloader_group(parent, sampler, "giant-oasis-terrapin", 3, cx - 14.0, cz + 12.0, 24.0, 1.05, "shore")
			spawn_vloader_group(parent, sampler, "kipuka-tortoise", 2, cx + 22.0, cz - 18.0, 24.0, 1.0, "ground")
			spawn_rigged_herd(parent, sampler, "abyss_frilled_lizard", 3, cx + 14.0, cz + 16.0, 16.0, 14.0, 1.0)
			spawn_vloader_group(parent, sampler, "wadi-swift", 4, cx, cz, 44.0, 1.1, "soar")
			spawn_rigged_herd(parent, sampler, "goat", 3, cx - 26.0, cz - 20.0, 18.0, 14.0, 0.95)
			spawn_vloader_group(parent, sampler, "bowl-mantis", 2, cx - 8.0, cz - 6.0, 18.0, 1.05, "ground")

		_: # `steppe`, `parabola-apron`
			spawn_vloader_group(parent, sampler, "desert-oryx", 4, cx + 28.0, cz - 22.0, 38.0, 1.05, "ground")
			spawn_rigged_herd(parent, sampler, "pm_cliff_pronghorn", 4, cx - 32.0, cz + 24.0, 32.0, 26.0, 1.65)
			spawn_rigged_herd(parent, sampler, "outlands_pack_ostrich", 3, cx + 18.0, cz + 30.0, 28.0, 22.0, 1.80)
			spawn_rigged_herd(parent, sampler, "wild_desert_coyote", 2, cx - 20.0, cz - 30.0, 24.0, 20.0, 1.40)
			spawn_vloader_group(parent, sampler, "kipuka-tortoise", 2, cx + 10.0, cz - 10.0, 20.0, 1.0, "ground")
			spawn_vloader_group(parent, sampler, "carrion-condor", 2, cx, cz, 62.0, 1.15, "soar")


func _populate_ebadlands_station(parent: Node3D, station_id: String, sampler: RefCounted, hero_eye: Vector3, hero_tgt: Vector3) -> void:
	## E Badlands (`ebadlands`): ~88-100% terrestrial Great Basin / Colorado Plateau / Alpine guild + cultural setpieces!
	var cx := hero_tgt.x
	var cz := hero_tgt.z
	match station_id:
		"hoodoos":
			var camp_p := _find_dry_spot(sampler, cx + 26.0, cz + 20.0, 38.0, 0.6, 3.6, 2001)
			var tent := _instantiate_kit_piece("tents", "tn-dress-yuni", 0)
			if tent != null:
				_seat_with_terrace_plinth(parent, sampler, tent, camp_p.x, camp_p.z, 0.6, 4.6, 0.16, "navajo_ashlar")
			_place_krator_script_stele(parent, sampler, camp_p.x - 5.5, camp_p.z + 3.0, 0.4, "yuni", "navajo_ashlar")
			spawn_rigged_herd(parent, sampler, "pm_cliff_pronghorn", 4, cx - 24.0, cz + 18.0, 30.0, 24.0, 1.55)
			spawn_rigged_herd(parent, sampler, "wild_desert_coyote", 2, cx + 18.0, cz - 22.0, 24.0, 20.0, 1.35)
			spawn_rigged_herd(parent, sampler, "outlands_runnerbird", 3, cx - 14.0, cz - 24.0, 26.0, 18.0, 1.85)
			spawn_vloader_group(parent, sampler, "rock-lizard", 4, cx + 8.0, cz + 10.0, 22.0, 1.0, "ground")
			spawn_horned_sand_vipers(parent, sampler, cx - 10.0, cz + 8.0, 2)
			spawn_vloader_group(parent, sampler, "carrion-condor", 3, cx, cz, 66.0, 1.15, "soar")
			spawn_vloader_group(parent, sampler, "badland-digger", 1, cx + 34.0, cz - 28.0, 18.0, 0.95, "ground")

		"waste":
			# Danakil sulfur-cutter staging camp + Geomancer naphtha tank-wagon + acid-pool eels!
			var sp_p := _find_dry_spot(sampler, cx + 24.0, cz + 18.0, 42.0, 0.55, 3.5, 2011)
			var ytent := _instantiate_kit_piece("tents", "tn-dress-yuni", 1)
			if ytent != null:
				_seat_with_terrace_plinth(parent, sampler, ytent, sp_p.x, sp_p.z, 1.2, 4.6, 0.16, "travertine")
			_place_cargo(parent, sampler, "sulfur_stack", sp_p.x + 3.6, sp_p.z - 1.8, 0.5)
			_place_cargo(parent, sampler, "sulfur_stack", sp_p.x + 4.8, sp_p.z + 1.2, 1.4)
			_place_krator_script_stele(parent, sampler, sp_p.x - 4.5, sp_p.z + 3.2, 0.8, "yuni", "travertine")
			for pi: int in 4:
				var vp := _find_shore_spot(sampler, cx + float(pi * 16 - 24), cz - float(pi * 12 - 18), 32.0, 2020 + pi)
				_place_mist_plume(parent, vp + Vector3(0.0, 0.4, 0.0), 6.5, 5.2, "sulfur_plume")
			spawn_rigged_herd(parent, sampler, "geomancer_oil_tanker", 1, sp_p.x - 16.0, sp_p.z + 14.0, 26.0, 18.0, 1.15)
			spawn_vloader_group(parent, sampler, "acid-pool-eel", 4, cx, cz, 34.0, 1.15, "pool")
			spawn_vloader_group(parent, sampler, "giant-spadefoot", 3, cx + 14.0, cz - 10.0, 26.0, 1.05, "shore")
			spawn_vloader_group(parent, sampler, "brine-flat-onager", 3, sp_p.x + 22.0, sp_p.z + 18.0, 32.0, 1.0, "ground")
			spawn_rigged_herd(parent, sampler, "abyss_frilled_lizard", 3, sp_p.x - 8.0, sp_p.z - 10.0, 16.0, 14.0, 1.05)
			spawn_vloader_group(parent, sampler, "desert-kite", 2, cx, cz, 58.0, 1.1, "soar")
			spawn_vloader_group(parent, sampler, "badland-digger", 1, sp_p.x + 28.0, sp_p.z - 22.0, 18.0, 0.95, "ground")

		"slot-escarpment":
			_build_qanat_and_sabil_setpiece(parent, sampler, cx, cz)
			spawn_rigged_herd(parent, sampler, "yuni_high_wagon", 2, cx - 18.0, cz + 14.0, 36.0, 22.0, 1.35)
			spawn_vloader_group(parent, sampler, "badland-bighorn", 4, cx + 34.0, cz - 26.0, 38.0, 1.05, "ground")
			spawn_rigged_herd(parent, sampler, "pm_cliff_pronghorn", 3, cx - 36.0, cz - 24.0, 28.0, 22.0, 1.60)
			spawn_vloader_group(parent, sampler, "rock-lizard", 4, cx + 10.0, cz + 8.0, 22.0, 1.0, "ground")
			spawn_horned_sand_vipers(parent, sampler, cx + 22.0, cz + 16.0, 2)
			spawn_vloader_group(parent, sampler, "carrion-condor", 3, cx, cz, 68.0, 1.15, "soar")
			spawn_vloader_group(parent, sampler, "slabhorn", 1, cx + 44.0, cz + 32.0, 20.0, 0.95, "ground")

		"canyons":
			_build_yuni_cliff_colonnade_arcade(parent, sampler, hero_eye, hero_tgt)
			# Rim-crest & plunge-pool mist plumes on the 108 m Navajo sandstone staircase waterfall right beside the cliff colonnade!
			_place_mist_plume(parent, Vector3(313.5, 444.8, 135.2), 11.0, 7.5, "mist_plume")
			_place_mist_plume(parent, Vector3(244.0, 338.0, 116.6), 16.0, 11.5, "mist_plume")
			_place_mist_plume(parent, Vector3(248.5, 340.5, 118.0), 13.5, 9.5, "mist_plume")
			spawn_rigged_herd(parent, sampler, "donkey", 3, cx + 12.0, cz + 14.0, 20.0, 16.0, 1.05)
			spawn_vloader_group(parent, sampler, "badland-bighorn", 4, cx - 28.0, cz + 24.0, 36.0, 1.08, "ground")
			spawn_vloader_group(parent, sampler, "mule-deer", 4, cx + 22.0, cz - 18.0, 30.0, 1.05, "ground")
			spawn_vloader_group(parent, sampler, "badland-cougar", 1, cx - 38.0, cz - 28.0, 26.0, 1.08, "ground")
			spawn_vloader_group(parent, sampler, "giant-spadefoot", 3, cx + 6.0, cz - 8.0, 22.0, 1.0, "shore")
			spawn_vloader_group(parent, sampler, "carrion-condor", 3, cx, cz, 64.0, 1.18, "soar")
			spawn_vloader_group(parent, sampler, "wadi-swift", 5, cx, cz, 38.0, 1.1, "soar")

		"montane":
			# Yuni Stalker-Watch stone mountain Ranger bothy & milestone stele
			var hut_p := _find_dry_spot(sampler, cx + 22.0, cz + 16.0, 38.0, 0.85, 3.8, 2041)
			var tower := _instantiate_kit_piece("yuni", "mid_round_tower_house", 0)
			if tower == null:
				tower = _instantiate_kit_piece("tents", "tn-dress-yuni", 0)
			if tower != null:
				_seat_with_terrace_plinth(parent, sampler, tower, hut_p.x, hut_p.z, 0.9, 5.8, 0.22, "moraine_granite")
			_place_krator_script_stele(parent, sampler, hut_p.x - 6.5, hut_p.z + 3.5, 0.5, "yuni", "moraine_granite")
			spawn_vloader_group(parent, sampler, "mule-deer", 5, cx - 18.0, cz - 14.0, 34.0, 1.08, "ground")
			spawn_vloader_group(parent, sampler, "badland-bighorn", 3, cx + 34.0, cz - 26.0, 34.0, 1.05, "ground")
			spawn_vloader_group(parent, sampler, "badland-cougar", 2, cx - 34.0, cz + 28.0, 28.0, 1.08, "ground")
			spawn_rigged_herd(parent, sampler, "suevite_lynx", 2, cx + 14.0, cz - 26.0, 22.0, 18.0, 1.25)
			spawn_rigged_herd(parent, sampler, "mule", 2, hut_p.x - 10.0, hut_p.z - 8.0, 14.0, 12.0, 0.95)
			spawn_rigged_herd(parent, sampler, "condor", 3, cx, cz, 48.0, 38.0, 2.8, false, 22.0)

		"tundra":
			# Scalloped 1K Blue-Ice Valley Glacier Snout Cave Portal + Wind-Drifted Firn Snowfield Apron on the eastern glacier terminus (`x ~ 938, z ~ 146`)!
			var snout_x := 938.0
			var snout_z := 146.0
			var snow_apron := AeLandforms.build_glacier_snowfield_apron(sampler, snout_x + 6.0, snout_z, 54.0, 58.0, _mats.get("glacier_snow"))
			parent.add_child(snow_apron)
			var portal_node := AeLandforms.build_glacier_snout_portal(22.0, 10.8, _mats.get("glacier_ice"), _mats.get("moraine_granite"), 2055)
			var yaw_to_eye := atan2(hero_eye.x - snout_x, hero_eye.z - snout_z)
			var snout_gh := float(sampler.call("terrain_h", snout_x, snout_z))
			portal_node.position = Vector3(snout_x, snout_gh - 0.35, snout_z)
			portal_node.rotation.y = yaw_to_eye
			parent.add_child(portal_node)
			# Grounded calved blue-ice blocks seated individually at their exact world `terrain_h(bx, bz)` so zero ice boulder ever floats on slopes!
			var p_bas := Basis(Vector3.UP, yaw_to_eye)
			for bi: int in 6:
				var side_s := -1.0 if (bi % 2 == 0) else 1.0
				var loc_off := Vector3(side_s * (19.5 + float(bi) * 1.5), 0.0, 2.5 + float(bi) * 1.2)
				var w_pos := Vector3(snout_x, 0.0, snout_z) + p_bas * loc_off
				var b_gh := float(sampler.call("terrain_h", w_pos.x, w_pos.z))
				var br := 1.0 + float(bi % 3) * 0.42
				var blk_mi := MeshInstance3D.new()
				blk_mi.mesh = AeLandforms._swept_profile_mesh(
					[[0.0, 1.05], [0.45, 0.92], [0.85, 0.64], [1.0, 0.0]],
					7, br, br * 0.82, br * 0.95, 0.15,
					Color(0.46, 0.76, 0.94), Color(0.88, 0.95, 0.99), Color.WHITE, 2.0,
					_mats.get("glacier_ice"), null, 2055 + bi * 17
				)
				blk_mi.position = Vector3(w_pos.x, b_gh - 0.28, w_pos.z)
				blk_mi.rotation.y = float(bi) * 0.9
				parent.add_child(blk_mi)
			structure_exclusions.append(Vector3(snout_x, snout_z, 36.0))
			setpiece_count += 1
			_place_mist_plume(parent, Vector3(snout_x + sin(yaw_to_eye) * 3.0, snout_gh + 1.8, snout_z + cos(yaw_to_eye) * 3.0), 8.5, 4.8, "mist_plume")

			var cairn_p := _find_dry_spot(sampler, hero_eye.x - 14.0, hero_eye.z - 10.0, 26.0, 0.8, 3.8, 2056)
			_place_krator_script_stele(parent, sampler, cairn_p.x, cairn_p.z, yaw_to_eye, "yuni", "moraine_granite")
			spawn_rigged_herd(parent, sampler, "fellgang_ice_sledge", 1, cairn_p.x - 14.0, cairn_p.z + 10.0, 22.0, 16.0, 1.05)
			spawn_rigged_herd(parent, sampler, "viscacha", 5, cairn_p.x - 8.0, cairn_p.z - 12.0, 18.0, 14.0, 0.85)
			spawn_vloader_group(parent, sampler, "badland-bighorn", 4, cx - 36.0, cz + 28.0, 36.0, 1.08, "ground")
			spawn_rigged_herd(parent, sampler, "suevite_lynx", 2, cx - 24.0, cz - 26.0, 22.0, 18.0, 1.25)
			spawn_vloader_group(parent, sampler, "mule-deer", 3, cx - 48.0, cz + 12.0, 32.0, 1.05, "ground")
			spawn_rigged_herd(parent, sampler, "condor", 2, cx, cz, 54.0, 42.0, 2.9, false, 24.0)


func _populate_eastabyss_station(parent: Node3D, station_id: String, sampler: RefCounted, cx: float, cz: float) -> void:
	## East Abyss (`eastabyss` — 2.0 atm dense air): Strict ~50/50 Terrestrial + Alien/Palaeozoic split
	## on EVERY station (4 terrestrial species + 4 alien dense-air species, matched individual counts!).
	match station_id:
		"chasm":
			# Compact Locus Geomancer coal-swamp field-survey camp offset to the flank so the full 30-storey ruined Ancient Girder Tower commands the frame!
			var camp_p := _find_dry_spot(sampler, cx - 44.0, cz + 42.0, 32.0, 0.65, 3.4, 3001)
			var chap := _instantiate_kit_piece("tents", "tn-awning-m", 0)
			if chap != null:
				_seat_with_terrace_plinth(parent, sampler, chap, camp_p.x, camp_p.z, 0.7, 4.4, 0.22, "ancient_ashlar")
			_place_krator_script_stele(parent, sampler, camp_p.x + 6.5, camp_p.z - 3.5, 0.5, "izani", "ancient_ashlar")
			# 50% Terrestrial (4 species, 12 individuals):
			spawn_rigged_herd(parent, sampler, "abyss_marsh_emu", 3, cx - 34.0, cz + 34.0, 28.0, 22.0, 1.55)
			spawn_rigged_herd(parent, sampler, "water-buffalo", 3, cx - 44.0, cz + 48.0, 26.0, 20.0, 0.95, true)
			spawn_rigged_herd(parent, sampler, "abyss_frilled_lizard", 3, camp_p.x + 8.0, camp_p.z + 8.0, 16.0, 12.0, 1.0)
			spawn_vloader_group(parent, sampler, "giant-oasis-terrapin", 3, cx - 30.0, cz + 40.0, 28.0, 1.1, "shore")
			# 50% Alien Dense-Air (4 species, 12 individuals):
			spawn_vloader_group(parent, sampler, "marsh-strider", 3, cx - 20.0, cz + 30.0, 34.0, 1.15, "shore")
			spawn_vloader_group(parent, sampler, "reedneck", 3, cx - 38.0, cz + 22.0, 36.0, 1.15, "ground")
			spawn_rigged_herd(parent, sampler, "br_giant_dragonfly", 3, cx - 22.0, cz + 20.0, 36.0, 28.0, 3.8, false, 9.5)
			spawn_rigged_herd(parent, sampler, "locus_lizard_patrol", 3, camp_p.x - 12.0, camp_p.z + 12.0, 24.0, 18.0, 1.35)

		"delta-sabkha":
			# Totora reed-cutters' dock + steaming 78 degC hot-brine & Geomancer naphtha condenser!
			var shore_p := _find_shore_spot(sampler, cx + 14.0, cz + 12.0, 42.0, 3011)
			var dock := _instantiate_kit_piece("locus", "infra_fishing_dock", 0)
			if dock != null:
				_seat_with_terrace_plinth(parent, sampler, dock, shore_p.x, shore_p.z, 0.9, 5.2, 0.15, "travertine")
			var dry_p := _find_dry_spot(sampler, cx - 20.0, cz + 22.0, 42.0, 0.55, 3.2, 3012)
			var hoist := _instantiate_glb(HERO_RIG_PATHS["cableway_hoist"])
			if hoist != null:
				_seat_with_terrace_plinth(parent, sampler, hoist, dry_p.x, dry_p.z, 0.4, 5.5, 0.20, "travertine")
			_place_cargo(parent, sampler, "salt_bale", dry_p.x + 4.2, dry_p.z - 2.0, 0.5)
			_place_krator_script_stele(parent, sampler, dry_p.x - 5.0, dry_p.z + 3.0, 0.6, "izani", "travertine")
			for si: int in 3:
				_place_mist_plume(parent, dry_p + Vector3(float(si * 7 - 7), 0.5, float(si * 5 - 5)), 7.0, 5.5, "mist_plume")
			# 50% Terrestrial (4 species, 14 individuals):
			spawn_rigged_herd(parent, sampler, "abyss_flamingo", 5, cx + 12.0, cz - 10.0, 28.0, 22.0, 0.75, true)
			spawn_rigged_herd(parent, sampler, "water-buffalo", 3, cx - 14.0, cz + 28.0, 24.0, 18.0, 0.95, true)
			spawn_vloader_group(parent, sampler, "brine-flat-onager", 3, dry_p.x - 24.0, dry_p.z + 18.0, 32.0, 1.0, "ground")
			spawn_rigged_herd(parent, sampler, "abyss_marsh_emu", 3, dry_p.x + 18.0, dry_p.z + 16.0, 24.0, 18.0, 1.55)
			# 50% Alien Dense-Air (4 species, 14 individuals):
			spawn_vloader_group(parent, sampler, "giant-brine-crab", 4, cx + 18.0, cz - 14.0, 30.0, 1.15, "shore")
			spawn_vloader_group(parent, sampler, "dune-runner", 4, dry_p.x - 16.0, dry_p.z - 14.0, 32.0, 1.1, "ground")
			spawn_rigged_herd(parent, sampler, "tabisti_saltrice_train", 3, dry_p.x + 10.0, dry_p.z - 8.0, 26.0, 18.0, 1.25)
			spawn_vloader_group(parent, sampler, "salt-beetle", 3, dry_p.x + 6.0, dry_p.z + 10.0, 18.0, 1.05, "ground")

		"lakes":
			# Rose-halite evaporite strand salt-harvester camp & brine cairns
			var strand_p := _find_dry_spot(sampler, cx - 18.0, cz + 20.0, 42.0, 0.45, 3.0, 3021)
			var tent_l := _instantiate_kit_piece("tents", "tn-awning-m", 0)
			if tent_l != null:
				_seat_with_terrace_plinth(parent, sampler, tent_l, strand_p.x, strand_p.z, 0.8, 4.5, 0.16, "travertine")
			_place_cargo(parent, sampler, "salt_block", strand_p.x + 3.5, strand_p.z - 1.5, 0.3)
			_place_cargo(parent, sampler, "salt_bale", strand_p.x + 4.6, strand_p.z + 1.4, 1.1)
			_place_krator_script_stele(parent, sampler, strand_p.x - 4.8, strand_p.z + 2.5, 0.5, "dasri", "travertine")
			# 50% Terrestrial (4 species, 15 individuals):
			spawn_rigged_herd(parent, sampler, "abyss_flamingo", 6, cx + 8.0, cz - 12.0, 30.0, 22.0, 0.75, true)
			spawn_rigged_herd(parent, sampler, "abyss_frilled_lizard", 3, strand_p.x + 10.0, strand_p.z + 8.0, 16.0, 14.0, 1.05)
			spawn_vloader_group(parent, sampler, "brine-flat-onager", 3, strand_p.x - 26.0, strand_p.z + 18.0, 32.0, 1.0, "ground")
			spawn_vloader_group(parent, sampler, "abyssal-saiga", 3, strand_p.x - 18.0, strand_p.z - 22.0, 32.0, 1.0, "ground")
			# 50% Alien Dense-Air (4 species, 15 individuals):
			spawn_vloader_group(parent, sampler, "giant-brine-crab", 5, cx + 14.0, cz - 16.0, 28.0, 1.18, "shore")
			spawn_vloader_group(parent, sampler, "dune-runner", 4, strand_p.x + 20.0, strand_p.z + 16.0, 32.0, 1.12, "ground")
			spawn_vloader_group(parent, sampler, "rim-glider", 3, cx, cz, 56.0, 1.2, "soar")
			spawn_vloader_group(parent, sampler, "salt-beetle", 3, strand_p.x - 8.0, strand_p.z - 6.0, 18.0, 1.05, "ground")

		"savanna-belt":
			# Tabisti / Outlands pack-lizard savanna trail halt beside clay-ant spires
			var halt_p := _find_dry_spot(sampler, cx - 22.0, cz - 16.0, 36.0, 0.65, 3.2, 3031)
			var tent_s := _instantiate_kit_piece("tents", "tn-awning-m", 0)
			if tent_s != null:
				_seat_with_terrace_plinth(parent, sampler, tent_s, halt_p.x, halt_p.z, 1.0, 4.5, 0.16, "ancient_ashlar")
			_place_krator_script_stele(parent, sampler, halt_p.x + 5.2, halt_p.z - 2.4, 0.6, "izani", "ancient_ashlar")
			# 50% Terrestrial (4 species, 14 individuals):
			spawn_vloader_group(parent, sampler, "abyssal-saiga", 5, cx + 24.0, cz - 18.0, 38.0, 1.05, "ground")
			spawn_rigged_herd(parent, sampler, "abyss_marsh_emu", 3, cx - 28.0, cz + 22.0, 30.0, 24.0, 1.75)
			spawn_vloader_group(parent, sampler, "abyss-hyena", 3, cx + 34.0, cz + 26.0, 32.0, 1.05, "ground")
			spawn_rigged_herd(parent, sampler, "abyss_frilled_lizard", 3, halt_p.x + 10.0, halt_p.z + 8.0, 16.0, 14.0, 1.05)
			# 50% Alien Dense-Air (4 species, 14 individuals):
			spawn_vloader_group(parent, sampler, "dunewalker", 4, cx + 14.0, cz + 8.0, 42.0, 1.25, "ground")
			spawn_vloader_group(parent, sampler, "rim-glider", 4, cx, cz, 62.0, 1.22, "soar")
			spawn_rigged_herd(parent, sampler, "abyss_riding_lizard", 3, halt_p.x - 14.0, halt_p.z + 14.0, 26.0, 20.0, 1.45)
			spawn_vloader_group(parent, sampler, "marsh-strider", 3, cx - 18.0, cz - 28.0, 32.0, 1.12, "ground")

		"bench":
			# Scarp-foot wayside trail shelter & climbing pack-lizard train beneath the 360 m caprock escarpment!
			var bench_p := _find_dry_spot(sampler, cx + 18.0, cz + 14.0, 38.0, 0.75, 4.0, 3041)
			var trail_kit := _instantiate_glb(HERO_RIG_PATHS["frontier_trailside"])
			if trail_kit == null:
				trail_kit = _instantiate_kit_piece("tents", "tn-dress-yuni", 0)
			if trail_kit != null:
				_seat_with_terrace_plinth(parent, sampler, trail_kit, bench_p.x, bench_p.z, 0.7, 5.2, 0.18, "red_ashlar")
			_place_krator_script_stele(parent, sampler, bench_p.x - 5.5, bench_p.z + 3.0, 0.4, "yuni", "red_ashlar")
			# 50% Terrestrial (4 species, 13 individuals):
			spawn_vloader_group(parent, sampler, "brine-flat-onager", 4, cx - 24.0, cz + 18.0, 36.0, 1.05, "ground")
			spawn_vloader_group(parent, sampler, "abyssal-saiga", 4, cx + 28.0, cz - 22.0, 36.0, 1.05, "ground")
			spawn_vloader_group(parent, sampler, "abyss-hyena", 2, cx - 36.0, cz - 24.0, 28.0, 1.05, "ground")
			spawn_vloader_group(parent, sampler, "desert-kite", 3, cx, cz, 58.0, 1.12, "soar")
			# 50% Alien Dense-Air (4 species, 13 individuals):
			spawn_vloader_group(parent, sampler, "rim-glider", 4, cx - 10.0, cz - 12.0, 64.0, 1.25, "soar")
			spawn_vloader_group(parent, sampler, "dunewalker", 3, cx + 16.0, cz - 14.0, 38.0, 1.22, "ground")
			spawn_rigged_herd(parent, sampler, "tabisti_saltrice_train", 3, bench_p.x - 12.0, bench_p.z + 10.0, 26.0, 18.0, 1.25)
			spawn_vloader_group(parent, sampler, "dune-runner", 3, cx - 18.0, cz + 28.0, 32.0, 1.10, "ground")


# ==============================================================================
# PER-FRAME ANIMATION STEP (`step`)
# ==============================================================================

func step(dt: float, sampler: RefCounted, _cam_pos: Vector3) -> void:
	_clock += dt
	if _spawner != null and is_instance_valid(_spawner):
		for rw_v: Variant in _rig_walkers:
			var rw: Dictionary = rw_v
			var spd := float(rw["speed"])
			var d_new := float(rw["dist"]) + spd * dt
			rw["dist"] = d_new
			_spawner.pose_along_polyline(rw["rig"], rw["pts"], d_new, spd, dt)

	for fl_v: Variant in _flyers:
		var fl: Dictionary = fl_v
		var n := fl.get("node") as Node3D
		if n == null or not is_instance_valid(n):
			continue
		var ang := float(fl["ang"]) + float(fl["omega"]) * dt
		fl["ang"] = ang
		var ctr: Vector3 = fl["center"]
		var rad := float(fl["rad"])
		var nx := ctr.x + cos(ang) * rad
		var nz := ctr.z + sin(ang) * rad
		var ny := ctr.y + 1.8 * sin(ang * 2.0)
		if sampler != null:
			ny = maxf(ny, float(sampler.call("terrain_h", nx, nz)) + 8.0)
		n.position = Vector3(nx, ny, nz)
		n.rotation.y = atan2(-sin(ang), cos(ang))
		n.rotation.z = -0.18

	for pm_v: Variant in _proto_movers:
		var pm: Dictionary = pm_v
		var n2 := pm.get("node") as Node3D
		if n2 == null or not is_instance_valid(n2):
			continue
		var ph := float(pm["phase"]) + _clock * 0.42 * float(pm["speed"])
		var anc: Vector3 = pm["anchor"]
		var rr := float(pm["rad"])
		var px := anc.x + cos(ph) * rr
		var pz := anc.z + sin(ph * 0.85) * rr * 0.72
		var py := anc.y
		if sampler != null:
			var gh := float(sampler.call("terrain_h", px, pz))
			var wh := float(sampler.call("water_h", px, pz))
			if bool(pm["shore"]):
				py = maxf(gh, wh - 0.12) if wh > -8500.0 else gh
			else:
				if wh > -8500.0 and gh < wh + 0.30:
					px = anc.x; pz = anc.z; gh = anc.y
				py = gh
		n2.position = Vector3(px, py + absf(sin(ph * 3.6)) * 0.04, pz)
		n2.rotation.y = atan2(-sin(ph) * rr, cos(ph * 0.85) * 0.85 * rr * 0.72)

	for vp_v: Variant in _vipers:
		var vp: Dictionary = vp_v
		var vn := vp.get("node") as Node3D
		if vn == null or not is_instance_valid(vn):
			continue
		var vph := float(vp["phase"]) + _clock * 1.4
		var anc2: Vector3 = vp["anchor"]
		var vx := anc2.x + sin(vph * 0.6) * 1.2
		var vz := anc2.z + cos(vph * 0.45) * 1.2
		var vy := float(sampler.call("terrain_h", vx, vz)) if sampler != null else anc2.y
		vn.position = Vector3(vx, vy, vz)
		vn.rotation.y = float(vp["yaw0"]) + sin(vph) * 0.22

	for mp_v: Variant in _mist_plumes:
		var mp: Dictionary = mp_v
		var mn := mp.get("node") as Node3D
		if mn == null or not is_instance_valid(mn):
			continue
		var mph := float(mp["phase"]) + _clock * 0.9
		mn.position.y = float(mp["base_y"]) + sin(mph) * float(mp["amp"])
		mn.rotation.y = mph * 0.15
