extends RefCounted
## UNIFIED HYPERJUNGLE, BAYS, RING SEA ISLES, THRONE & GEYSER FAUNA, WATERCRAFT & SITES
## (`godot/ring_sea_hyperjungle/rs_fauna_and_sites.gd`).
##
## Implements:
##   1. Strict 75% Terrestrial (+ Giant Arthropods & Dense-Air Flyers) / 25% Alien-Xeno Fauna Ratio:
##      - Exploits Krator's 1.78-2.03 atm (`pO2 ~ 0.40 atm` tracheal gigantism) + `0.75 g` (`~2.56x`
##        aerodynamic lift-to-weight advantage) pressure differential across lowlands and bays,
##        tapering up Throne's vertical barometric transect (`1.93 -> 0.41 atm`) and Geyser's
##        boiling-point curve (`2.03 -> 0.64 atm`).
##      - Every habitable station (`35 / 37`) spawns **6 Terrestrial / Giant-Arthropod / Dense-Air
##        species (`18` individuals = 75.0%) + 2 Alien / Six-Limbed Xeno species (`6` individuals =
##        25.0%)**; `throne/caldera-rim` (`0.41 atm` Death Zone) and `geyser/ice` (`-21 C / 0.64 atm`
##        HF fumarole glacier hollow) spawn **`0` animals**.
##   2. Five Articulated 1K-PBR Chitin & Patagial Procedural Rigs with Glossy 3D Eyes (`roughness <= 0.03`):
##      - `giant_eurypterid` (`2.3 m` *Jaekelopterus* estuary/river sea-scorpion)
##      - `giant_whip_scorpion` (`1.4 m` *Mastigoproctus* uropygid vinegaroon)
##      - `canopy_orchid_mantis` (`1.6 m` petal-lobed ambush orchid-mantis)
##      - `abyssal_draco_glider` (`1.8 m` rib-winged *Draco* gliding lizard)
##      - `aero_sky_ray` (`4.2 m` undulating dense-air canopy sky-ray — alien xeno guild)
##   3. Cultural Setpieces, Moored `ringsea.glb` Watercraft, Dew-Beaded Spider-Web Catenaries &
##      Canonical `KScript` Engraved Steles (`0` Stalker mechs, `0` Hub 01, `0` English signage).

const KRand := preload("res://tests/rand/krand.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const RsLandforms := preload("res://ring_sea_hyperjungle/rs_materials_and_landforms.gd")

const TERRESTRIAL_SPECIES := {
	# Procedural 1K-PBR Giant Arthropods & Dense-Air Glider (1.9 atm / 0.75 g)
	"giant_eurypterid": true,
	"giant_whip_scorpion": true,
	"canopy_orchid_mantis": true,
	"abyssal_draco_glider": true,
	# Rigged Giant Arthropods & Dense-Air Flyers (`KratorCaravanSpawner`)
	"br_giant_dragonfly": true,
	"br_draught_millipede": true,
	"br_staghorn_beetle": true,
	"voth_giant_beetle": true,
	"voth_elephant_bug": true,
	"br_giant_spider": true,
	"kor_silk_colony_spider": true,
	"br_loyalist_land_crab": true,
	"rs_wild_coconut_crab": true,
	"br_quetzalcoatlus": true,
	"br_wingclaw_archaeopteryx": true,
	"br_nightwing_bat": true,
	"voth_cliff_racer": true,
	"battered_stack_petrel": true,
	"condor": true,
	# Rigged Terrestrial Vertebrates (`KratorCaravanSpawner`)
	"br_jungle_mammoth": true,
	"br_threehorn_tricorn": true,
	"br_hardshell_glyptodont": true,
	"br_ridge_raptor": true,
	"br_arena_tiger": true,
	"voth_pit_lizard": true,
	"scyvoi_aux_fire_salamander": true,
	"kor_tepui_toad_steed": true,
	"rs_giant_sea_lion": true,
	"zeijani_cave_olm_salamander": true,
	"throne_maleo_geothermal_bird": true,
	"islander_village_taro_pig": true,
	"water-buffalo": true,
	"thermal_macaque": true,
	"vicuna": true,
	"llama": true,
	"viscacha": true,
	"pm_cliff_pronghorn": true,
	"fb_click_porpoise": true,
	# `fauna.glb` 1K-PBR Giant Arthropods & Terrestrial Vertebrates
	"atlas-moth": true,
	"emperor-hornet": true,
	"giant-honeybee": true,
	"mound-termite": true,
	"horned-scarab": true,
	"funnel-web-spider": true,
	"trapdoor-spider": true,
	"leaf-katydid": true,
	"stilt-walkingstick": true,
	"lantern-fly": true,
	"bough-sloth": true,
	"moss-sloth": true,
	"forest-tapir": true,
	"cloud-leopard": true,
	"jewel-macaw": true,
	"sparkle-hummer": true,
	"lantern-tree-frog": true,
	"long-snout-gharial": true,
	"giant-river-otter": true,
	"marsh-deer": true,
	"shore-bear": true,
	"shore-iguana": true,
	"isle-tortoise": true,
	"kipuka-tortoise": true,
	"giant-sea-turtle": true,
	"ring-cormorant": true,
	"pumice-petrel": true,
	"steam-newt": true,
	"hot-spring-axolotl": true,
	"giant-hellbender": true,
	"altiplano-lake-frog": true,
	"badland-bighorn": true,
	"ash-goat": true,
	"thin-air-puma": true,
	"thin-air-kite": true,
	"steam-kite": true,
	"ridge-ibex": true,
	"upland-elk": true,
	"grey-highland-wolf": true,
	"crag-eagle": true,
	"mountain-lion": true,
}

const ALIEN_SPECIES := {
	"aero_sky_ray": true,
	"fang-glider": true,
	"veil-glider": true,
	"cypress-glider": true,
	"lamp-glider": true,
	"savannah-glider": true,
	"hookstalker": true,
	"bough-panther": true,
	"hyperjungle-strider": true,
	"reedneck": true,
	"tide-crawler": true,
	"spore-drifter": true,
	"vent-hunter": true,
	"cinder-crawler": true,
	"lattice-mantis": true,
	"capstilt": true,
	"frost-trunker": true,
	"gapebill": true,
	"bone-eater": true,
	"cavern-leaper": true,
}

const PROCEDURAL_SPECIES := {
	"giant_eurypterid": true,
	"giant_whip_scorpion": true,
	"canopy_orchid_mantis": true,
	"abyssal_draco_glider": true,
	"aero_sky_ray": true,
}

const VLOADER_FAUNA_KEYS := [
	"atlas-moth",
	"emperor-hornet",
	"giant-honeybee",
	"mound-termite",
	"horned-scarab",
	"funnel-web-spider",
	"trapdoor-spider",
	"leaf-katydid",
	"stilt-walkingstick",
	"lantern-fly",
	"bough-sloth",
	"moss-sloth",
	"forest-tapir",
	"cloud-leopard",
	"jewel-macaw",
	"sparkle-hummer",
	"lantern-tree-frog",
	"long-snout-gharial",
	"giant-river-otter",
	"marsh-deer",
	"shore-bear",
	"shore-iguana",
	"isle-tortoise",
	"kipuka-tortoise",
	"giant-sea-turtle",
	"ring-cormorant",
	"pumice-petrel",
	"steam-newt",
	"hot-spring-axolotl",
	"giant-hellbender",
	"altiplano-lake-frog",
	"badland-bighorn",
	"ash-goat",
	"thin-air-puma",
	"thin-air-kite",
	"steam-kite",
	"fang-glider",
	"veil-glider",
	"cypress-glider",
	"lamp-glider",
	"savannah-glider",
	"hookstalker",
	"bough-panther",
	"hyperjungle-strider",
	"reedneck",
	"tide-crawler",
	"spore-drifter",
	"vent-hunter",
	"cinder-crawler",
	"lattice-mantis",
	"capstilt",
	"ridge-ibex",
	"upland-elk",
	"grey-highland-wolf",
	"crag-eagle",
	"mountain-lion",
	"frost-trunker",
	"gapebill",
	"bone-eater",
	"cavern-leaper",
]

const RINGSEA_VESSEL_KEYS := [
	"beastWaa",
	"hykGalley",
	"hykPearl",
	"islanderDrua",
	"islanderOruwa",
	"vothChitin",
	"vothDhow",
	"xa_dugout",
]

const KIT_PROTOS := [
	"beast-riders:br_bldg_river_landing#0",
	"beast-riders:br_bldg_canoe_shed#0",
	"beast-riders:br_bldg_rookery_tower#0",
	"beast-riders:br_tent_shrine#0",
	"beast-riders:br_tent_spider_grove#0",
	"islanders:iw-house-tongkonan#0",
	"islanders:iw-house-peak#0",
	"islanders:ie-canoeshed#0",
	"islanders:ie-fishdock#0",
	"islanders:ie-saltworks#0",
	"voth:voth_city_build_fish_dock_pier#0",
	"voth:voth_city_mushroom_farm#0",
	"voth:voth_city_shrine_triptych#0",
	"hykkousoi:hyk_pier#0",
	"hykkousoi:hyk_boat_shed#0",
	"hykkousoi:hyk_shop_salt#0",
	"zeijani:zj_vent#0",
	"zeijani:zj_shrine#0",
	"screamers:scream_guard_tower#0",
	"screamers:scream_millipede_ranch#0",
	"korona:kor_hum_shrine#0",
	"korona:kor_reagent_dryer#0",
]

static var _multikit: KratorMultikitCity = null
static var _vloader: KratorVehiclesLoader = null
static var _glossy_eye_mat: StandardMaterial3D = null
static var _compound_eye_mat: StandardMaterial3D = null
static var _fauna_pbr_mats: Dictionary = {}

var _mats: Dictionary = {}
var _spawner: KratorCaravanSpawner = null
var _rig_walkers: Array = []
var _proto_movers: Array = []
var _flyers: Array = []
var _proc_arthropods: Array = []
var _moored_boats: Array = []
var _clock := 0.0
var species_counts: Dictionary = {}
var setpiece_count := 0
var boat_count := 0
var web_count := 0
var structure_exclusions: Array[Vector3] = []


func clear_all() -> void:
	_rig_walkers.clear()
	_proto_movers.clear()
	_flyers.clear()
	_proc_arthropods.clear()
	_moored_boats.clear()
	species_counts.clear()
	structure_exclusions.clear()
	setpiece_count = 0
	boat_count = 0
	web_count = 0
	if _spawner != null and is_instance_valid(_spawner):
		if _spawner.get_parent() != null:
			_spawner.get_parent().remove_child(_spawner)
		_spawner.free()
	_spawner = null


static func _ensure_vloader_only() -> void:
	if _glossy_eye_mat == null:
		_glossy_eye_mat = StandardMaterial3D.new()
		_glossy_eye_mat.albedo_color = Color(0.025, 0.030, 0.040, 1.0)
		_glossy_eye_mat.roughness = 0.024
		_glossy_eye_mat.metallic = 0.10
		_glossy_eye_mat.clearcoat_enabled = true
		_glossy_eye_mat.clearcoat = 1.0
		_glossy_eye_mat.clearcoat_roughness = 0.022
		_glossy_eye_mat.emission_enabled = false
	if _compound_eye_mat == null:
		_compound_eye_mat = StandardMaterial3D.new()
		_compound_eye_mat.albedo_color = Color(0.08, 0.16, 0.12, 1.0)
		_compound_eye_mat.roughness = 0.028
		_compound_eye_mat.metallic = 0.22
		_compound_eye_mat.clearcoat_enabled = true
		_compound_eye_mat.clearcoat = 1.0
		_compound_eye_mat.clearcoat_roughness = 0.025
		_compound_eye_mat.emission_enabled = false
	if _vloader == null:
		_vloader = KratorVehiclesLoader.new("res://data/vehicles")
		_vloader.bevel = false
		for fk: String in VLOADER_FAUNA_KEYS:
			_vloader.only_protos["fauna:" + fk + "#0"] = true
		for vk: String in RINGSEA_VESSEL_KEYS:
			_vloader.only_protos["ringsea:" + vk + "#0"] = true
		_vloader.ensure_collection("fauna")
		_vloader.ensure_collection("ringsea")


static func _ensure_loaders() -> void:
	_ensure_vloader_only()
	if _multikit == null:
		_multikit = KratorMultikitCity.new("res://data/kits", "beast-riders")
		for pk: String in KIT_PROTOS:
			_multikit.only_protos[pk] = true
		for kid: String in ["beast-riders", "islanders", "voth", "hykkousoi", "zeijani", "screamers", "korona"]:
			_multikit.ensure_kit(kid)


static func ensure_shared_fauna_pbr_mats(lib_dir: String, tex_fn: Callable) -> void:
	_ensure_vloader_only()
	if not _fauna_pbr_mats.is_empty():
		return
	var chitin_irid := OhFauna.make_pbr(lib_dir + "organic.chitin.iridescent", tex_fn, Color(0.28, 0.58, 0.42), 0.78, 0.06, Vector3(1.8, 1.8, 1.8), true)
	var chitin_amber := OhFauna.make_pbr(lib_dir + "organic.chitin", tex_fn, Color(0.74, 0.48, 0.20), 0.78, 0.04, Vector3(1.8, 1.8, 1.8), true)
	var chitin_dark := OhFauna.make_pbr(lib_dir + "organic.chitin.shingle", tex_fn, Color(0.26, 0.20, 0.16), 0.80, 0.04, Vector3(1.8, 1.8, 1.8), true)
	var fur_moss := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.52, 0.54, 0.40), 0.84, 0.0, Vector3(1.6, 1.6, 1.6), true)
	var fur_tapir := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.38, 0.33, 0.29), 0.82, 0.0, Vector3(1.6, 1.6, 1.6), true)
	var fur_spotted := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.72, 0.58, 0.40), 0.80, 0.0, Vector3(1.8, 1.8, 1.8), true)
	var fur_wolf := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.46, 0.45, 0.43), 0.84, 0.0, Vector3(1.7, 1.7, 1.7), true)
	var fur_trunker := OhFauna.make_pbr(lib_dir + "surface.fleece.machinewax", tex_fn, Color(0.44, 0.39, 0.36), 0.85, 0.0, Vector3(1.5, 1.5, 1.5), true)
	var plumage_jewel := OhFauna.make_pbr(lib_dir + "organic.scale.terracotta", tex_fn, Color(0.84, 0.32, 0.24), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), true)
	var plumage_sea := OhFauna.make_pbr(lib_dir + "organic.scale", tex_fn, Color(0.32, 0.35, 0.39), 0.80, 0.0, Vector3(2.0, 2.0, 2.0), true)
	var scale_jungle := OhFauna.make_pbr(lib_dir + "organic.scale.olive", tex_fn, Color(0.36, 0.52, 0.32), 0.78, 0.0, Vector3(1.8, 1.8, 1.8), true)
	var shell_tortoise := OhFauna.make_pbr(lib_dir + "organic.chitin.shingle", tex_fn, Color(0.40, 0.38, 0.28), 0.78, 0.0, Vector3(1.5, 1.5, 1.5), true)
	var amphib_wet := OhFauna.make_pbr(lib_dir + "organic.scale.terracotta", tex_fn, Color(0.68, 0.42, 0.28), 0.78, 0.0, Vector3(2.0, 2.0, 2.0), true)
	var xeno_patagium := OhFauna.make_pbr(lib_dir + "organic.pleat.skin", tex_fn, Color(0.38, 0.50, 0.58), 0.80, 0.0, Vector3(1.6, 1.6, 1.6), true)
	var xeno_stalker := OhFauna.make_pbr(lib_dir + "organic.comb.throat", tex_fn, Color(0.42, 0.36, 0.44), 0.80, 0.0, Vector3(1.6, 1.6, 1.6), true)
	var xeno_cavern := OhFauna.make_pbr(lib_dir + "organic.pleat.skin", tex_fn, Color(0.76, 0.72, 0.66), 0.82, 0.0, Vector3(1.7, 1.7, 1.7), true)

	for k: String in ["atlas-moth", "leaf-katydid", "stilt-walkingstick", "lantern-fly"]:
		_fauna_pbr_mats[k] = chitin_irid
	for k: String in ["emperor-hornet", "giant-honeybee", "mound-termite"]:
		_fauna_pbr_mats[k] = chitin_amber
	for k: String in ["horned-scarab", "funnel-web-spider", "trapdoor-spider"]:
		_fauna_pbr_mats[k] = chitin_dark
	for k: String in ["bough-sloth", "moss-sloth"]:
		_fauna_pbr_mats[k] = fur_moss
	for k: String in ["forest-tapir", "giant-river-otter", "shore-bear", "badland-bighorn", "ash-goat", "ridge-ibex", "upland-elk"]:
		_fauna_pbr_mats[k] = fur_tapir
	for k: String in ["cloud-leopard", "marsh-deer", "thin-air-puma", "mountain-lion"]:
		_fauna_pbr_mats[k] = fur_spotted
	_fauna_pbr_mats["grey-highland-wolf"] = fur_wolf
	_fauna_pbr_mats["frost-trunker"] = fur_trunker
	for k: String in ["jewel-macaw", "sparkle-hummer"]:
		_fauna_pbr_mats[k] = plumage_jewel
	for k: String in ["ring-cormorant", "pumice-petrel", "thin-air-kite", "steam-kite", "crag-eagle", "bone-eater"]:
		_fauna_pbr_mats[k] = plumage_sea
	for k: String in ["long-snout-gharial", "shore-iguana"]:
		_fauna_pbr_mats[k] = scale_jungle
	for k: String in ["isle-tortoise", "kipuka-tortoise", "giant-sea-turtle"]:
		_fauna_pbr_mats[k] = shell_tortoise
	for k: String in ["lantern-tree-frog", "steam-newt", "hot-spring-axolotl", "giant-hellbender", "altiplano-lake-frog"]:
		_fauna_pbr_mats[k] = amphib_wet
	for k: String in ["fang-glider", "veil-glider", "cypress-glider", "lamp-glider", "savannah-glider", "spore-drifter", "gapebill"]:
		_fauna_pbr_mats[k] = xeno_patagium
	for k: String in ["hookstalker", "bough-panther", "hyperjungle-strider", "reedneck", "tide-crawler", "vent-hunter", "cinder-crawler", "lattice-mantis", "capstilt"]:
		_fauna_pbr_mats[k] = xeno_stalker
	_fauna_pbr_mats["cavern-leaper"] = xeno_cavern


func ensure_materials(lib_dir: String, tex_fn: Callable, shared_mats: Dictionary) -> void:
	_ensure_loaders()
	ensure_shared_fauna_pbr_mats(lib_dir, tex_fn)
	if not _mats.is_empty():
		return
	_mats = shared_mats.duplicate()
	_mats["chitin_eurypterid"] = OhFauna.make_pbr(lib_dir + "organic.chitin.shingle", tex_fn, Color(0.32, 0.26, 0.18), 0.78, 0.04, Vector3(1.8, 1.8, 1.8), false)
	_mats["chitin_uropygid"] = OhFauna.make_pbr(lib_dir + "organic.chitin", tex_fn, Color(0.22, 0.12, 0.09), 0.78, 0.04, Vector3(2.0, 2.0, 2.0), false)
	_mats["chitin_orchid_petal"] = OhFauna.make_pbr(lib_dir + "organic.chitin.iridescent", tex_fn, Color(0.94, 0.72, 0.82), 0.78, 0.04, Vector3(1.6, 1.6, 1.6), false)
	_mats["chitin_orchid_emerald"] = OhFauna.make_pbr(lib_dir + "organic.chitin.iridescent", tex_fn, Color(0.34, 0.74, 0.42), 0.78, 0.04, Vector3(1.8, 1.8, 1.8), false)
	_mats["draco_scale"] = OhFauna.make_pbr(lib_dir + "organic.scale.olive", tex_fn, Color(0.30, 0.56, 0.34), 0.78, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["draco_patagium"] = OhFauna.make_pbr(lib_dir + "organic.pleat.skin", tex_fn, Color(0.88, 0.48, 0.18), 0.80, 0.0, Vector3(1.8, 1.8, 1.8), false)
	_mats["draco_patagium"].cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["sky_ray_dorsal"] = OhFauna.make_pbr(lib_dir + "organic.pleat.skin", tex_fn, Color(0.24, 0.46, 0.58), 0.78, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["sky_ray_dorsal"].cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["plinth_karst"] = OhFauna.make_pbr(lib_dir + "rock.cliff", tex_fn, Color(0.68, 0.66, 0.62), 0.84, 0.0, Vector3(0.26, 0.26, 0.26), true)
	_mats["plinth_basalt"] = OhFauna.make_pbr(lib_dir + "rock.basalt", tex_fn, Color(0.34, 0.33, 0.35), 0.86, 0.0, Vector3(0.28, 0.28, 0.28), true)
	_mats["plinth_timber"] = OhFauna.make_pbr(lib_dir + "wood.weathered_brown_planks", tex_fn, Color(0.54, 0.42, 0.30), 0.86, 0.0, Vector3(0.50, 0.50, 0.50), true)


func _ensure_spawner(parent: Node3D) -> KratorCaravanSpawner:
	if _spawner == null or not is_instance_valid(_spawner):
		_spawner = KratorCaravanSpawner.new()
		_spawner.name = "RingSeaHyperjungleFaunaSpawner"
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
		if ALIEN_SPECIES.has(sp_k):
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
	stats["boats_moored"] = boat_count
	stats["spider_webs_placed"] = web_count


static func _upgrade_glossy_eyes_recursive(node: Node) -> void:
	_ensure_vloader_only()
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
			elif mi.mesh != null:
				for si: int in mi.mesh.get_surface_count():
					var sm := mi.mesh.surface_get_material(si)
					if sm is StandardMaterial3D:
						var sm_std := sm as StandardMaterial3D
						sm_std.emission_enabled = false
						var r_nm := sm_std.resource_name.to_lower()
						if r_nm.contains("eye") or r_nm.contains("cornea") or r_nm.contains("pupil"):
							mi.set_surface_override_material(si, _glossy_eye_mat)


# ==============================================================================
# 1. PROCEDURAL ARTICULATED GIANT ARTHROPODS & DENSE-AIR FLYERS (1K PBR CHITIN)
# ==============================================================================

func _build_procedural_creature(species_key: String, seed_i: int) -> Dictionary:
	_ensure_loaders()
	var root := Node3D.new()
	root.name = ("Proc_" + species_key + "_" + str(seed_i % 997)).validate_node_name()
	var limbs: Array[Node3D] = []
	var wings: Array[Node3D] = []
	var tail_piv: Node3D = null

	var eye_sph := SphereMesh.new()
	eye_sph.radius = 0.048
	eye_sph.height = 0.096
	eye_sph.radial_segments = 10
	eye_sph.rings = 6
	eye_sph.material = _compound_eye_mat if species_key != "abyssal_draco_glider" else _glossy_eye_mat

	if species_key == "giant_eurypterid":
		var mat_c: Material = _mats["chitin_eurypterid"]
		# Broad horseshoe prosoma + 10 overlapping opisthosoma tergites + telson spine (`2.3 m`)
		var prosoma := MeshInstance3D.new()
		var p_sph := SphereMesh.new()
		p_sph.radius = 0.42; p_sph.height = 0.30; p_sph.material = mat_c
		prosoma.mesh = p_sph
		prosoma.position = Vector3(0.0, 0.22, 0.62)
		prosoma.scale = Vector3(1.12, 0.62, 1.05)
		root.add_child(prosoma)
		for sgn: float in [-1.0, 1.0]:
			var em := MeshInstance3D.new()
			em.name = "CompoundEye"
			em.mesh = eye_sph
			em.position = Vector3(sgn * 0.24, 0.29, 0.80)
			root.add_child(em)
		for seg: int in 10:
			var t := float(seg) / 9.0
			var seg_mi := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = Vector3(lerpf(0.76, 0.22, t), lerpf(0.18, 0.08, t), 0.16)
			b.material = mat_c
			seg_mi.mesh = b
			seg_mi.position = Vector3(0.0, 0.20 - t * 0.06, 0.34 - float(seg) * 0.135)
			root.add_child(seg_mi)
		tail_piv = Node3D.new()
		tail_piv.position = Vector3(0.0, 0.13, -0.96)
		var tel := MeshInstance3D.new()
		var tc := CylinderMesh.new()
		tc.top_radius = 0.012; tc.bottom_radius = 0.065; tc.height = 0.64; tc.material = mat_c
		tel.mesh = tc
		tel.rotation.x = PI * 0.5
		tel.position.z = -0.30
		tail_piv.add_child(tel)
		root.add_child(tail_piv)
		# Raptorial chelicerae + 6 walking legs + 2 broad swimming paddles
		for li: int in 4:
			for sgn: float in [-1.0, 1.0]:
				var piv := Node3D.new()
				piv.position = Vector3(sgn * 0.34, 0.18, 0.72 - float(li) * 0.14)
				var lm := MeshInstance3D.new()
				var lb := BoxMesh.new()
				if li == 3:
					lb.size = Vector3(0.58, 0.04, 0.22) # Swimming paddle!
				elif li == 0:
					lb.size = Vector3(0.36, 0.06, 0.44) # Spiny raptorial claw
				else:
					lb.size = Vector3(0.52, 0.055, 0.065)
				lb.material = mat_c
				lm.mesh = lb
				lm.position = Vector3(sgn * 0.24, -0.06, 0.14 if li == 0 else 0.0)
				lm.rotation.z = -sgn * 0.28
				piv.add_child(lm)
				root.add_child(piv)
				limbs.append(piv)

	elif species_key == "giant_whip_scorpion":
		var mat_u: Material = _mats["chitin_uropygid"]
		var ceph := MeshInstance3D.new()
		var cb := BoxMesh.new()
		cb.size = Vector3(0.36, 0.16, 0.48); cb.material = mat_u
		ceph.mesh = cb; ceph.position = Vector3(0.0, 0.24, 0.28)
		root.add_child(ceph)
		var abd := MeshInstance3D.new()
		var asph := SphereMesh.new()
		asph.radius = 0.26; asph.height = 0.52; asph.material = mat_u
		abd.mesh = asph; abd.scale = Vector3(0.92, 0.65, 1.55)
		abd.position = Vector3(0.0, 0.24, -0.26)
		root.add_child(abd)
		for sgn: float in [-1.0, 1.0]:
			var em := MeshInstance3D.new()
			em.name = "CompoundEye"; em.mesh = eye_sph; em.scale = Vector3.ONE * 0.65
			em.position = Vector3(sgn * 0.12, 0.31, 0.49)
			root.add_child(em)
			# Heavy raptorial pedipalps
			var pal := Node3D.new()
			pal.position = Vector3(sgn * 0.18, 0.22, 0.50)
			var pm := MeshInstance3D.new()
			var pb := BoxMesh.new()
			pb.size = Vector3(0.14, 0.10, 0.42); pb.material = mat_u
			pm.mesh = pb; pm.position = Vector3(sgn * 0.06, 0.0, 0.18); pm.rotation.y = -sgn * 0.28
			pal.add_child(pm)
			root.add_child(pal)
			limbs.append(pal)
		for li: int in 4:
			for sgn: float in [-1.0, 1.0]:
				var piv := Node3D.new()
				piv.position = Vector3(sgn * 0.18, 0.22, 0.36 - float(li) * 0.12)
				var lm := MeshInstance3D.new()
				var lb := BoxMesh.new()
				lb.size = Vector3(0.56 if li > 0 else 0.78, 0.045, 0.045); lb.material = mat_u
				lm.mesh = lb; lm.position = Vector3(sgn * 0.25, -0.10, 0.0); lm.rotation.z = -sgn * 0.42
				piv.add_child(lm)
				root.add_child(piv)
				limbs.append(piv)
		tail_piv = Node3D.new()
		tail_piv.position = Vector3(0.0, 0.28, -0.64)
		var whip := MeshInstance3D.new()
		var wc := CylinderMesh.new()
		wc.top_radius = 0.006; wc.bottom_radius = 0.022; wc.height = 0.78; wc.material = mat_u
		whip.mesh = wc; whip.rotation.x = -0.62; whip.position = Vector3(0.0, 0.28, -0.22)
		tail_piv.add_child(whip)
		root.add_child(tail_piv)

	elif species_key == "canopy_orchid_mantis":
		var mat_p: Material = _mats["chitin_orchid_petal"]
		var mat_g: Material = _mats["chitin_orchid_emerald"]
		# Raised prothorax + petal-lobed abdomen + triangular compound-eye head (`1.6 m`)
		var abd := MeshInstance3D.new()
		var asph := SphereMesh.new()
		asph.radius = 0.28; asph.height = 0.56; asph.material = mat_p
		abd.mesh = asph; abd.scale = Vector3(1.18, 0.52, 1.65)
		abd.position = Vector3(0.0, 0.46, -0.28); abd.rotation.x = 0.22
		root.add_child(abd)
		var thor := MeshInstance3D.new()
		var tc := CylinderMesh.new()
		tc.top_radius = 0.055; tc.bottom_radius = 0.075; tc.height = 0.62; tc.material = mat_g
		thor.mesh = tc; thor.rotation.x = 0.55; thor.position = Vector3(0.0, 0.72, 0.20)
		root.add_child(thor)
		var hd := MeshInstance3D.new()
		var hp := PrismMesh.new()
		hp.size = Vector3(0.22, 0.18, 0.12); hp.material = mat_p
		hd.mesh = hp; hd.rotation.z = PI; hd.position = Vector3(0.0, 0.98, 0.38)
		root.add_child(hd)
		for sgn: float in [-1.0, 1.0]:
			var em := MeshInstance3D.new()
			em.name = "CompoundEye"; em.mesh = eye_sph; em.scale = Vector3.ONE * 0.82
			em.position = Vector3(sgn * 0.11, 1.02, 0.42)
			root.add_child(em)
			# Folded raptorial forelegs
			var rap := Node3D.new()
			rap.position = Vector3(sgn * 0.08, 0.88, 0.32)
			var rm := MeshInstance3D.new()
			var rb := BoxMesh.new()
			rb.size = Vector3(0.06, 0.38, 0.12); rb.material = mat_g
			rm.mesh = rb; rm.position = Vector3(sgn * 0.04, -0.16, 0.14); rm.rotation.x = -0.58
			rap.add_child(rm)
			root.add_child(rap)
			limbs.append(rap)
		# 4 petal-lobed walking legs
		for li: int in 2:
			for sgn: float in [-1.0, 1.0]:
				var piv := Node3D.new()
				piv.position = Vector3(sgn * 0.14, 0.48, 0.04 - float(li) * 0.24)
				var lobe := MeshInstance3D.new()
				var ls := SphereMesh.new()
				ls.radius = 0.18; ls.height = 0.36; ls.material = mat_p
				lobe.mesh = ls; lobe.scale = Vector3(1.35, 0.22, 0.85)
				lobe.position = Vector3(sgn * 0.24, -0.10, 0.0)
				piv.add_child(lobe)
				var tibia := MeshInstance3D.new()
				var tb := BoxMesh.new()
				tb.size = Vector3(0.035, 0.46, 0.035); tb.material = mat_g
				tibia.mesh = tb; tibia.position = Vector3(sgn * 0.40, -0.28, 0.0); tibia.rotation.z = sgn * 0.18
				piv.add_child(tibia)
				root.add_child(piv)
				limbs.append(piv)

	elif species_key == "abyssal_draco_glider":
		var mat_sc: Material = _mats["draco_scale"]
		var mat_pt: Material = _mats["draco_patagium"]
		var body := MeshInstance3D.new()
		var bc := CapsuleMesh.new()
		bc.radius = 0.09; bc.height = 0.92; bc.material = mat_sc
		body.mesh = bc; body.rotation.x = PI * 0.5
		root.add_child(body)
		tail_piv = Node3D.new()
		tail_piv.position = Vector3(0.0, 0.0, -0.44)
		var tl := MeshInstance3D.new()
		var tcy := CylinderMesh.new()
		tcy.top_radius = 0.008; tcy.bottom_radius = 0.055; tcy.height = 0.95; tcy.material = mat_sc
		tl.mesh = tcy; tl.rotation.x = PI * 0.5; tl.position.z = -0.46
		tail_piv.add_child(tl)
		root.add_child(tail_piv)
		for sgn: float in [-1.0, 1.0]:
			var em := MeshInstance3D.new()
			em.name = "GlossyEye"; em.mesh = eye_sph; em.scale = Vector3.ONE * 0.55
			em.position = Vector3(sgn * 0.065, 0.045, 0.42)
			root.add_child(em)
			var wp := Node3D.new()
			wp.position = Vector3(sgn * 0.08, 0.02, 0.04)
			var wmi := MeshInstance3D.new()
			var wb := BoxMesh.new()
			wb.size = Vector3(0.62, 0.014, 0.54); wb.material = mat_pt
			wmi.mesh = wb; wmi.position = Vector3(sgn * 0.31, 0.0, -0.02)
			wp.add_child(wmi)
			root.add_child(wp)
			wings.append(wp)

	else: # `aero_sky_ray` (`4.2 m` dense-air canopy sky-ray — alien guild)
		var mat_r: Material = _mats["sky_ray_dorsal"]
		var disc := MeshInstance3D.new()
		var ds := SphereMesh.new()
		ds.radius = 0.65; ds.height = 1.30; ds.material = mat_r
		disc.mesh = ds; disc.scale = Vector3(1.15, 0.24, 1.65)
		root.add_child(disc)
		tail_piv = Node3D.new()
		tail_piv.position = Vector3(0.0, 0.0, -1.02)
		var rtl := MeshInstance3D.new()
		var rcy := CylinderMesh.new()
		rcy.top_radius = 0.012; rcy.bottom_radius = 0.075; rcy.height = 1.95; rcy.material = mat_r
		rtl.mesh = rcy; rtl.rotation.x = PI * 0.5; rtl.position.z = -0.95
		tail_piv.add_child(rtl)
		root.add_child(tail_piv)
		for sgn: float in [-1.0, 1.0]:
			var em := MeshInstance3D.new()
			em.name = "GlossyEye"; em.mesh = eye_sph; em.scale = Vector3.ONE * 0.95
			em.position = Vector3(sgn * 0.46, 0.08, 0.78)
			root.add_child(em)
			var wp := Node3D.new()
			wp.position = Vector3(sgn * 0.58, 0.0, 0.05)
			var wm := MeshInstance3D.new()
			var wp_m := PrismMesh.new()
			wp_m.size = Vector3(1.55, 0.08, 1.45); wp_m.material = mat_r
			wm.mesh = wp_m
			wm.rotation.z = -sgn * (PI * 0.5)
			wm.position = Vector3(sgn * 0.76, 0.0, -0.06)
			wp.add_child(wm)
			root.add_child(wp)
			wings.append(wp)

	return {"root": root, "limbs": limbs, "wings": wings, "tail": tail_piv, "species": species_key}


# ==============================================================================
# 2. KIT, WATERCRAFT & VLOADER INSTANTIATION + DRY/WATER SEATING
# ==============================================================================

static func attach_head_glossy_eyes(root: Node3D, am: ArrayMesh, eye_mat: Material) -> void:
	if root == null or am == null or am.get_surface_count() == 0:
		return
	var aabb := am.get_aabb()
	if aabb.size.length_squared() < 1e-5:
		return
	var z_cut := aabb.position.z + aabb.size.z * 0.80
	var y_floor := aabb.position.y + aabb.size.y * 0.30
	var z_pts: Array[Vector3] = []
	var x_cut := aabb.position.x + aabb.size.x * 0.80
	var x_pts: Array[Vector3] = []
	for si: int in am.get_surface_count():
		var arr := am.surface_get_arrays(si)
		if arr.size() <= Mesh.ARRAY_VERTEX or not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for v: Vector3 in verts:
			if v.y >= y_floor:
				if v.z >= z_cut and absf(v.x) <= aabb.size.x * 0.24:
					z_pts.append(v)
				if v.x >= x_cut and absf(v.z) <= aabb.size.z * 0.24:
					x_pts.append(v)
	var use_x := z_pts.size() < 6 and x_pts.size() >= 6
	var pts: Array[Vector3] = x_pts if use_x else z_pts
	if pts.is_empty():
		return
	var min_v := pts[0]
	var max_v := pts[0]
	for p: Vector3 in pts:
		min_v = Vector3(minf(min_v.x, p.x), minf(min_v.y, p.y), minf(min_v.z, p.z))
		max_v = Vector3(maxf(max_v.x, p.x), maxf(max_v.y, p.y), maxf(max_v.z, p.z))
	var head_h := maxf(max_v.y - min_v.y, 0.04)
	var eye_r := clampf(head_h * 0.11, 0.008, 0.042)
	var sph := SphereMesh.new()
	sph.radius = eye_r
	sph.height = eye_r * 2.0
	sph.radial_segments = 10
	sph.rings = 6
	sph.material = eye_mat
	var head_y := lerpf(min_v.y, max_v.y, 0.60)
	if use_x:
		var lat_z := clampf(maxf(absf(min_v.z), absf(max_v.z)) * 0.76, eye_r * 1.1, aabb.size.z * 0.22)
		var fwd_x := lerpf(min_v.x, max_v.x, 0.58)
		for sgn: float in [-1.0, 1.0]:
			var emi := MeshInstance3D.new()
			emi.name = "GlossyEye_%s" % ("L" if sgn < 0.0 else "R")
			emi.mesh = sph
			emi.position = Vector3(fwd_x, head_y, sgn * lat_z)
			root.add_child(emi)
	else:
		var lat_x := clampf(maxf(absf(min_v.x), absf(max_v.x)) * 0.76, eye_r * 1.1, aabb.size.x * 0.22)
		var fwd_z := lerpf(min_v.z, max_v.z, 0.58)
		for sgn2: float in [-1.0, 1.0]:
			var emi2 := MeshInstance3D.new()
			emi2.name = "GlossyEye_%s" % ("L" if sgn2 < 0.0 else "R")
			emi2.mesh = sph
			emi2.position = Vector3(sgn2 * lat_x, head_y, fwd_z)
			root.add_child(emi2)


static func _instantiate_vloader_fauna(key: String) -> Node3D:
	_ensure_vloader_only()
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
		attach_head_glossy_eyes(root, am, _glossy_eye_mat)
	return root


static func _instantiate_ringsea_vessel(key: String) -> Node3D:
	_ensure_loaders()
	var rec := _vloader.get_proto("ringsea", key, 0)
	if rec.is_empty():
		return null
	var root := Node3D.new()
	root.name = ("RingSeaVessel_" + key).validate_node_name()
	var am := ArrayMesh.new()
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var mat: Material = sd.get("material", null)
		if mat is StandardMaterial3D:
			var dm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			dm.emission_enabled = false
			dm.emission_energy_multiplier = 0.0
			mat = dm
		if mat != null:
			am.surface_set_material(si, mat)
	var mi := MeshInstance3D.new()
	mi.name = "HullMesh"
	mi.mesh = am
	root.add_child(mi)
	return root


func _instantiate_kit_piece(kit_id: String, key: String) -> Node3D:
	_ensure_loaders()
	var full_k := "%s:%s#0" % [kit_id, key]
	if not _multikit.protos.has(full_k):
		return null
	var rec: Dictionary = _multikit.protos[full_k]
	var root := Node3D.new()
	root.name = ("%s_%s" % [kit_id, key]).validate_node_name()
	var am := ArrayMesh.new()
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var fam_l := str(sd.get("fam", "")).to_lower()
		var mat: Material = sd.get("material", null)
		var need_pbr_fb := (mat == null)
		if mat is ShaderMaterial:
			var shm0 := mat as ShaderMaterial
			var has_alb_v: Variant = shm0.get_shader_parameter("has_albedo")
			var alb_tex_v: Variant = shm0.get_shader_parameter("albedo_tex")
			if has_alb_v == false or alb_tex_v == null or (alb_tex_v is Texture2D and (alb_tex_v as Texture2D).get_width() <= 4):
				if not bool(sd.get("glass", false)):
					need_pbr_fb = true
			else:
				var col_v: Variant = shm0.get_shader_parameter("colour")
				var c3 := (col_v as Vector3) if col_v is Vector3 else Vector3.ONE
				var want_dup := bool(sd.get("emissive", false)) or fam_l.contains("glow")
				var new_c3 := c3
				if fam_l.contains("canvas") or fam_l.contains("cloth") or fam_l.contains("tent"):
					new_c3 = Vector3(0.56, 0.43, 0.29)
					want_dup = true
				elif (c3.x + c3.y + c3.z) > 2.55 and (fam_l.contains("concrete") or fam_l.contains("stone") or fam_l.contains("quartz") or fam_l.contains("shell") or fam_l.contains("guano") or fam_l.contains("plain") or fam_l.contains("bone")):
					new_c3 = Vector3(0.50, 0.47, 0.42)
					want_dup = true
				if want_dup:
					var dsh := shm0.duplicate() as ShaderMaterial
					dsh.set_shader_parameter("emission", Vector3.ZERO)
					dsh.set_shader_parameter("unlit", false)
					dsh.set_shader_parameter("colour", new_c3)
					mat = dsh
		elif mat is StandardMaterial3D:
			var sm0 := mat as StandardMaterial3D
			if sm0.albedo_texture == null and not sm0.vertex_color_use_as_albedo and not bool(sd.get("glass", false)):
				need_pbr_fb = true
			elif bool(sd.get("emissive", false)) or fam_l.contains("glow"):
				var dm := sm0.duplicate() as StandardMaterial3D
				dm.emission_enabled = false
				dm.emission_energy_multiplier = 0.0
				mat = dm
			elif (sm0.albedo_color.r + sm0.albedo_color.g + sm0.albedo_color.b) > 2.45 and (fam_l.contains("guano") or fam_l.contains("shell") or fam_l.contains("canvas") or fam_l.contains("shingle") or fam_l.contains("thatch") or fam_l.contains("stone") or fam_l.contains("concrete")):
				var dm2 := sm0.duplicate() as StandardMaterial3D
				dm2.albedo_color = Color(0.58, 0.52, 0.44, 1.0)
				mat = dm2
		if need_pbr_fb:
			if fam_l.contains("wood") or fam_l.contains("timber") or fam_l.contains("plank") or fam_l.contains("lash") or fam_l.contains("pole") or fam_l.contains("hull") or fam_l.contains("toron") or fam_l.contains("rope"):
				mat = _mats.get("plinth_timber", mat)
			elif fam_l.contains("leaf") or fam_l.contains("moss") or fam_l.contains("weed") or fam_l.contains("plant") or fam_l.contains("thatch"):
				mat = _mats.get("karst_moss_cap", mat)
			elif fam_l.contains("mud") or fam_l.contains("clay") or fam_l.contains("earth") or fam_l.contains("adobe"):
				mat = _mats.get("termite_clay", mat)
			elif fam_l.contains("basalt") or fam_l.contains("dark") or fam_l.contains("slate") or fam_l.contains("iron") or fam_l.contains("metal") or fam_l.contains("copper") or fam_l.contains("brass"):
				mat = _mats.get("tibasalt", mat)
			elif fam_l.contains("shell") or fam_l.contains("bone") or fam_l.contains("barn"):
				mat = _mats.get("coquina_reef", mat)
			else:
				mat = _mats.get("plinth_karst", mat)
		if mat != null:
			am.surface_set_material(si, mat)
	var mi := MeshInstance3D.new()
	mi.name = "KitBody"
	mi.mesh = am
	root.add_child(mi)
	return root


func _find_dry_spot(sampler: RefCounted, cx: float, cz: float, search_r: float, margin_above_water: float = 0.70, max_slope_drop: float = 4.5, seed_i: int = 101) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	var box_min := Vector2(bx.x, bx.y)
	var box_max := Vector2(bx.z, bx.w)
	for step_i: int in 32:
		var wx := cx
		var wz := cz
		if step_i > 0:
			var a := float(step_i) * 2.39996 + float(seed_i % 19) * 0.33
			var rr := search_r * sqrt(float(step_i) / 32.0)
			wx = clampf(cx + cos(a) * rr, box_min.x + 18.0, box_max.x - 18.0)
			wz = clampf(cz + sin(a) * rr, box_min.y + 18.0, box_max.y - 18.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := RsLandforms._max_perim_water(sampler, wx, wz, 5.0)
		if gh < wh + margin_above_water:
			continue
		var lo := RsLandforms._min_perim_y(sampler, wx, wz, 4.5)
		if gh - lo > max_slope_drop:
			continue
		var hit_ex := false
		for ex: Vector3 in structure_exclusions:
			if Vector2(wx - ex.x, wz - ex.y).length() < ex.z + 3.0:
				hit_ex = true
				break
		if hit_ex:
			continue
		return Vector3(wx, gh, wz)
	var fb_x := clampf(cx, box_min.x + 20.0, box_max.x - 20.0)
	var fb_z := clampf(cz, box_min.y + 20.0, box_max.y - 20.0)
	return Vector3(fb_x, float(sampler.call("terrain_h", fb_x, fb_z)), fb_z)


func _find_shore_spot(sampler: RefCounted, cx: float, cz: float, search_r: float, seed_i: int = 202) -> Vector3:
	var bx: Vector4 = sampler.get("core_box")
	var box_min := Vector2(bx.x, bx.y)
	var box_max := Vector2(bx.z, bx.w)
	for step_i: int in 40:
		var a := float(step_i) * 2.39996 + float(seed_i % 23) * 0.29
		var rr := search_r * sqrt(float(step_i + 1) / 40.0)
		var wx := clampf(cx + cos(a) * rr, box_min.x + 16.0, box_max.x - 16.0)
		var wz := clampf(cz + sin(a) * rr, box_min.y + 16.0, box_max.y - 16.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if wh > -8500.0 and gh >= wh - 0.35 and gh <= wh + 1.35:
			return Vector3(wx, maxf(gh, wh - 0.16), wz)
	return _find_dry_spot(sampler, cx, cz, search_r, 0.25, 4.8, seed_i)


func _find_navigable_water_spot(sampler: RefCounted, cx: float, cz: float, search_r: float, min_depth: float, seed_i: int) -> Vector4:
	var bx: Vector4 = sampler.get("core_box")
	var box_min := Vector2(bx.x, bx.y)
	var box_max := Vector2(bx.z, bx.w)
	for step_i: int in 64:
		var a := float(step_i) * 2.39996 + float(seed_i % 29) * 0.27
		var rr := search_r * sqrt(float(step_i + 1) / 64.0)
		var wx := clampf(cx + cos(a) * rr, box_min.x + 24.0, box_max.x - 24.0)
		var wz := clampf(cz + sin(a) * rr, box_min.y + 24.0, box_max.y - 24.0)
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if wh > -8500.0 and (wh - gh) >= min_depth and (wh - gh) <= 22.0:
			# Verify 6.5 m & 13.5 m perimeters stay deep AND flat (`abs(wh_p - wh) <= 0.16`) so boats never spawn on waterfalls or dry banks!
			var ok_hull := true
			for ring_r: float in [6.5, 13.5]:
				for k: int in 8:
					var ak := float(k) * (PI * 0.25)
					var px := wx + cos(ak) * ring_r
					var pz := wz + sin(ak) * ring_r
					var wh_p := float(sampler.call("water_h", px, pz))
					var gh_p := float(sampler.call("terrain_h", px, pz))
					if wh_p <= -8500.0 or (wh_p - gh_p) < min_depth * 0.72 or absf(wh_p - wh) > 0.16:
						ok_hull = false
						break
				if not ok_hull:
					break
			if ok_hull:
				return Vector4(wx, wh, wz, 1.0)
	return Vector4(0.0, 0.0, 0.0, 0.0)


func _seat_with_terrace_plinth(parent: Node3D, sampler: RefCounted, node: Node3D, wx: float, wz: float, yaw: float, footprint_r: float, sink_m: float = 0.20, plinth_mat_key: String = "plinth_karst") -> void:
	var gh := float(sampler.call("terrain_h", wx, wz))
	var lo := RsLandforms._min_perim_y(sampler, wx, wz, clampf(footprint_r * 0.72, 2.5, 7.8))
	var drop := gh - lo
	var extra_sink := minf(drop * 0.36, 1.35) if drop > 0.32 else 0.0
	var base_y := gh - sink_m - extra_sink
	node.position = Vector3(wx, base_y, wz)
	node.rotation.y = yaw
	parent.add_child(node)
	structure_exclusions.append(Vector3(wx, wz, footprint_r + 1.8))
	setpiece_count += 1
	if drop > 0.28 and _mats.has(plinth_mat_key):
		var plinth_h := maxf(1.2, (base_y + 0.14) - (lo - 1.25))
		var cyl := CylinderMesh.new()
		cyl.top_radius = clampf(footprint_r * 0.80, 2.2, 8.4)
		cyl.bottom_radius = cyl.top_radius + 0.72
		cyl.height = plinth_h
		cyl.radial_segments = 12
		cyl.material = _mats[plinth_mat_key]
		var pmi := MeshInstance3D.new()
		pmi.name = "HillsideTerracePlinth"
		pmi.mesh = cyl
		pmi.position = Vector3(wx, (base_y + 0.14) - plinth_h * 0.5, wz)
		parent.add_child(pmi)


func _place_krator_script_stele(parent: Node3D, sampler: RefCounted, wx: float, wz: float, yaw: float, tongue: String, stone_mat_key: String = "plinth_karst") -> void:
	var stele := Node3D.new()
	stele.name = "KratorScriptMilestoneStele"
	var body_bm := BoxMesh.new()
	body_bm.size = Vector3(0.84, 2.30, 0.36)
	body_bm.material = _mats.get(stone_mat_key, _mats.get("plinth_karst"))
	var body_mi := MeshInstance3D.new()
	body_mi.mesh = body_bm
	body_mi.position.y = 1.05
	stele.add_child(body_mi)
	var plq_qm := QuadMesh.new()
	plq_qm.size = Vector2(0.56, 0.34)
	plq_qm.material = KScript.vothic_plaque_mat(tongue + " ward", "marble")
	var plq_mi := MeshInstance3D.new()
	plq_mi.name = "KratorScriptGlyphTablet"
	plq_mi.mesh = plq_qm
	plq_mi.position = Vector3(0.0, 1.36, 0.19)
	stele.add_child(plq_mi)
	_seat_with_terrace_plinth(parent, sampler, stele, wx, wz, yaw, 1.6, 0.18, stone_mat_key)


func _place_spider_web_catenary(parent: Node3D, sampler: RefCounted, cx: float, cz: float, span_w: float, span_h: float, yaw: float) -> void:
	if not _mats.has("spider_web"):
		return
	var gh := float(sampler.call("terrain_h", cx, cz))
	var wh := float(sampler.call("water_h", cx, cz))
	if gh < wh + 0.4:
		return
	var qm := QuadMesh.new()
	qm.size = Vector2(span_w, span_h)
	qm.material = _mats["spider_web"]
	var mi := MeshInstance3D.new()
	mi.name = "DewBeadedSpiderWebCatenary"
	mi.mesh = qm
	mi.position = Vector3(cx, gh + span_h * 0.52 + 1.4, cz)
	mi.rotation = Vector3(-0.18, yaw, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	web_count += 1


func _moor_vessel(parent: Node3D, sampler: RefCounted, vessel_key: String, cx: float, cz: float, search_r: float, seed_i: int) -> void:
	var wsp := _find_navigable_water_spot(sampler, cx, cz, search_r, 1.15, seed_i)
	if wsp.w < 0.5:
		return
	var boat := _instantiate_ringsea_vessel(vessel_key)
	if boat == null:
		return
	var yaw := float(seed_i % 628) * 0.01
	boat.position = Vector3(wsp.x, wsp.y - 0.06, wsp.z)
	boat.rotation.y = yaw
	parent.add_child(boat)
	structure_exclusions.append(Vector3(wsp.x, wsp.z, 11.0))
	_moored_boats.append({"node": boat, "base_y": wsp.y - 0.06, "phase": float(seed_i) * 0.71, "yaw0": yaw})
	boat_count += 1


# ==============================================================================
# 3. UNIFIED SPECIES SPAWNER (GUARANTEES EXACT COUNT FOR 75% / 25% RATIO)
# ==============================================================================

func _build_polyline(sampler: RefCounted, cx: float, cz: float, rx: float, rz: float, n_pts: int, shore_mode: bool = false) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var bx: Vector4 = sampler.get("core_box")
	var box_min := Vector2(bx.x, bx.y)
	var box_max := Vector2(bx.z, bx.w)
	for i: int in range(n_pts + 1):
		var a := (float(i) / float(n_pts)) * TAU
		var px := clampf(cx + cos(a) * rx, box_min.x + 18.0, box_max.x - 18.0)
		var pz := clampf(cz + sin(a) * rz, box_min.y + 18.0, box_max.y - 18.0)
		var gh := float(sampler.call("terrain_h", px, pz))
		var wh := float(sampler.call("water_h", px, pz))
		var py := gh
		if wh > -8500.0:
			if shore_mode:
				py = maxf(gh, wh - 0.14)
			elif gh < wh + 0.40:
				var p_dry := _find_dry_spot(sampler, px, pz, 34.0, 0.50, 5.2, i * 17 + 7)
				px = p_dry.x; py = p_dry.y; pz = p_dry.z
		pts.append(Vector3(px, py, pz))
	return pts


func _spawn_species_group(
	parent: Node3D,
	sampler: RefCounted,
	species_key: String,
	count: int,
	cx: float,
	cz: float,
	spread_r: float,
	seed_base: int
) -> void:
	var is_shore := species_key in [
		"giant_eurypterid", "br_loyalist_land_crab", "rs_wild_coconut_crab", "rs_giant_sea_lion",
		"long-snout-gharial", "giant-river-otter", "giant-sea-turtle", "shore-iguana", "shore-bear",
		"water-buffalo", "hot-spring-axolotl", "giant-hellbender", "altiplano-lake-frog",
		"steam-newt", "zeijani_cave_olm_salamander", "reedneck", "tide-crawler", "fb_click_porpoise",
	]
	var is_flyer := species_key in [
		"abyssal_draco_glider", "aero_sky_ray", "br_giant_dragonfly", "br_quetzalcoatlus",
		"br_wingclaw_archaeopteryx", "br_nightwing_bat", "voth_cliff_racer", "battered_stack_petrel",
		"condor", "atlas-moth", "emperor-hornet", "giant-honeybee", "lantern-fly", "jewel-macaw",
		"sparkle-hummer", "ring-cormorant", "pumice-petrel", "thin-air-kite", "steam-kite",
		"fang-glider", "veil-glider", "cypress-glider", "lamp-glider", "savannah-glider", "spore-drifter",
	]

	var placed := 0
	if PROCEDURAL_SPECIES.has(species_key):
		for i: int in count:
			var rec := _build_procedural_creature(species_key, seed_base + i * 37)
			var node: Node3D = rec["root"]
			var pos: Vector3
			if is_flyer:
				var bp := _find_dry_spot(sampler, cx, cz, spread_r, -60.0, 45.0, seed_base + i * 19)
				var agl := (16.0 + 5.5 * float(i % 3)) if species_key == "aero_sky_ray" else (7.5 + 3.2 * float(i % 3))
				pos = bp + Vector3(cos(float(i) * 2.1) * spread_r * 0.45, agl, sin(float(i) * 2.1) * spread_r * 0.45)
			elif is_shore:
				pos = _find_shore_spot(sampler, cx + cos(float(i) * 2.2) * spread_r * 0.42, cz + sin(float(i) * 2.2) * spread_r * 0.42, spread_r, seed_base + i * 23)
			else:
				pos = _find_dry_spot(sampler, cx + cos(float(i) * 2.4) * spread_r * 0.45, cz + sin(float(i) * 2.4) * spread_r * 0.45, maxf(14.0, spread_r * 0.65), 0.55, 5.2, seed_base + i * 29)
			node.position = pos
			var yaw0 := float((seed_base + i * 97) % 628) * 0.01
			node.rotation.y = yaw0
			parent.add_child(node)
			if is_flyer:
				_flyers.append({
					"node": node,
					"wings": rec["wings"],
					"tail": rec["tail"],
					"center": Vector3(cx, pos.y, cz),
					"rad": maxf(18.0, spread_r * (0.52 + 0.16 * float(i % 3))),
					"ang": float(i) * (TAU / float(maxi(1, count))) + float(seed_base % 11) * 0.4,
					"omega": 0.22 if species_key == "abyssal_draco_glider" else 0.15,
				})
			else:
				_proc_arthropods.append({
					"node": node,
					"limbs": rec["limbs"],
					"tail": rec["tail"],
					"anchor": pos,
					"yaw0": yaw0,
					"rad": 3.8 + 1.4 * float(i % 3),
					"phase": float(i) * 1.9 + float(seed_base % 17) * 0.3,
					"speed": 0.42 if species_key == "canopy_orchid_mantis" else 0.85,
					"shore": is_shore,
				})
			placed += 1

	elif KratorCaravanSpawner.FAUNA_SPECS.has(species_key):
		var sp := _ensure_spawner(parent)
		var pts := _build_polyline(sampler, cx, cz, maxf(10.0, spread_r * 0.55), maxf(10.0, spread_r * 0.48), 16, is_shore)
		if species_key == "fb_click_porpoise":
			for pi: int in pts.size():
				var wsp := _find_navigable_water_spot(sampler, pts[pi].x, pts[pi].z, 75.0, 1.1, seed_base + pi * 13)
				if wsp.w > 0.5:
					pts[pi] = Vector3(wsp.x, wsp.y - 0.18, wsp.z)
		elif is_flyer:
			var agl := 19.0 if species_key in ["br_quetzalcoatlus", "condor"] else 11.5
			for pi: int in pts.size():
				pts[pi] = pts[pi] + Vector3(0.0, agl + 2.4 * sin(float(pi) * 0.8), 0.0)
		var spd := float((KratorCaravanSpawner.FAUNA_SPECS[species_key] as Dictionary).get("stride_mps", 1.45))
		for i: int in count:
			var rig := sp.spawn_hitched_rig({
				"preset": species_key,
				"fauna": species_key,
				"tack": [],
				"trailer": "",
				"trailer_slots": [],
				"loop": true,
			})
			if rig.is_empty():
				continue
			var c_node := rig.get("container") as Node3D
			if c_node != null:
				_upgrade_glossy_eyes_recursive(c_node)
			var d0 := float(i) * 15.0
			sp.pose_along_polyline(rig, pts, d0, spd, 0.016)
			_rig_walkers.append({"rig": rig, "pts": pts, "dist": d0, "speed": spd})
			placed += 1

	else:
		for i: int in count:
			var inst := _instantiate_vloader_fauna(species_key)
			if inst == null:
				continue
			var seed_i := seed_base + i * 53 + species_key.hash()
			var pos := Vector3.ZERO
			if is_flyer:
				var bp := _find_dry_spot(sampler, cx, cz, spread_r, -60.0, 45.0, seed_i)
				pos = bp + Vector3(cos(float(i) * 2.1) * spread_r * 0.52, 13.5 + 5.5 * float(i % 3), sin(float(i) * 2.1) * spread_r * 0.52)
			elif is_shore:
				pos = _find_shore_spot(sampler, cx + cos(float(i) * 2.3) * spread_r * 0.45, cz + sin(float(i) * 2.3) * spread_r * 0.45, spread_r, seed_i)
			else:
				pos = _find_dry_spot(sampler, cx + cos(float(i) * 2.4) * spread_r * 0.48, cz + sin(float(i) * 2.4) * spread_r * 0.48, maxf(12.0, spread_r * 0.65), 0.50, 5.2, seed_i)
			var sc := 0.92 + 0.22 * KRand.unit(KRand._hash3(seed_i, i, 13, 29))
			inst.scale = Vector3.ONE * sc
			inst.position = pos
			var yaw0 := KRand.unit(KRand._hash3(seed_i, i, 31, 47)) * TAU
			inst.rotation.y = yaw0
			parent.add_child(inst)
			if is_flyer:
				_flyers.append({
					"node": inst,
					"wings": [],
					"tail": null,
					"center": Vector3(cx, pos.y, cz),
					"rad": maxf(16.0, spread_r * (0.55 + 0.16 * float(i % 3))),
					"ang": float(i) * (TAU / float(maxi(1, count))) + 0.35,
					"omega": 0.17 + 0.03 * float(i % 2),
				})
			else:
				_proto_movers.append({
					"node": inst,
					"anchor": pos,
					"yaw0": yaw0,
					"rad": 3.8 + 1.5 * float(i % 3),
					"phase": float(i) * 1.85,
					"speed": 0.55 if species_key in ["isle-tortoise", "kipuka-tortoise", "giant-sea-turtle", "bough-sloth", "moss-sloth"] else 0.92,
					"shore": is_shore,
				})
			placed += 1

	# Deterministic procedural guarantee if an external `.glb` was ever skipped
	if placed < count:
		var fb_sp := "aero_sky_ray" if ALIEN_SPECIES.has(species_key) else "giant_whip_scorpion"
		for k: int in range(count - placed):
			var rec_fb := _build_procedural_creature(fb_sp, seed_base + 900 + k * 41)
			var n_fb: Node3D = rec_fb["root"]
			var p_fb := _find_dry_spot(sampler, cx, cz, spread_r, 0.50, 5.5, seed_base + 900 + k)
			if fb_sp == "aero_sky_ray":
				p_fb.y += 18.0
			n_fb.position = p_fb
			parent.add_child(n_fb)
			placed += 1

	if placed > 0:
		_bump_species(species_key, placed)


# ==============================================================================
# 4. STATION ROSTERS (6 TERRESTRIAL/ARTHROPOD [75%] + 2 ALIEN/XENO [25%]) & SITES
# ==============================================================================

static func get_station_roster(biome_id: String, station_id: String) -> Dictionary:
	if (biome_id == "throne" and station_id in ["caldera-rim", "penitentes"]) or (biome_id == "geyser" and station_id == "ice"):
		return {"terrestrial": [], "alien": []}

	match biome_id + "/" + station_id:
		# --- SAVAGE HYPERJUNGLE (1.90-1.93 atm) ---
		"savage-hyperjungle/cathedral-canopy":
			return {"terrestrial": ["canopy_orchid_mantis", "abyssal_draco_glider", "br_giant_spider", "br_wingclaw_archaeopteryx", "br_draught_millipede", "bough-sloth"], "alien": ["aero_sky_ray", "fang-glider"]}
		"savage-hyperjungle/flooded-varzea":
			return {"terrestrial": ["giant_eurypterid", "br_giant_dragonfly", "br_loyalist_land_crab", "long-snout-gharial", "forest-tapir", "giant-river-otter"], "alien": ["reedneck", "veil-glider"]}
		"savage-hyperjungle/great-bai":
			return {"terrestrial": ["br_jungle_mammoth", "br_threehorn_tricorn", "br_staghorn_beetle", "br_quetzalcoatlus", "br_ridge_raptor", "mound-termite"], "alien": ["hyperjungle-strider", "bough-panther"]}
		"savage-hyperjungle/hook-ship-graveyard":
			return {"terrestrial": ["giant_eurypterid", "rs_wild_coconut_crab", "br_giant_dragonfly", "long-snout-gharial", "abyssal_draco_glider", "ring-cormorant"], "alien": ["aero_sky_ray", "tide-crawler"]}
		"savage-hyperjungle/talon-bluff":
			return {"terrestrial": ["giant_eurypterid", "rs_wild_coconut_crab", "br_quetzalcoatlus", "br_arena_tiger", "giant-sea-turtle", "ring-cormorant"], "alien": ["aero_sky_ray", "tide-crawler"]}

		# --- NORTHERN HYPERJUNGLE (1.88 atm) ---
		"northern-hyperjungle/blind-grass-lanes":
			return {"terrestrial": ["giant_whip_scorpion", "br_draught_millipede", "mound-termite", "br_hardshell_glyptodont", "emperor-hornet", "stilt-walkingstick"], "alien": ["savannah-glider", "hookstalker"]}
		"northern-hyperjungle/howl-bamboo-stream":
			return {"terrestrial": ["giant_eurypterid", "br_giant_dragonfly", "canopy_orchid_mantis", "water-buffalo", "cloud-leopard", "lantern-tree-frog"], "alien": ["fang-glider", "reedneck"]}
		"northern-hyperjungle/screamer-wood-edge":
			return {"terrestrial": ["giant_whip_scorpion", "br_giant_spider", "kor_silk_colony_spider", "br_staghorn_beetle", "atlas-moth", "br_nightwing_bat"], "alien": ["hookstalker", "bough-panther"]}

		# --- NW BAY (1.88-1.93 atm) ---
		"nwbay/caverns":
			return {"terrestrial": ["giant_eurypterid", "giant_whip_scorpion", "br_nightwing_bat", "zeijani_cave_olm_salamander", "rs_giant_sea_lion", "funnel-web-spider"], "alien": ["lamp-glider", "tide-crawler"]}
		"nwbay/stacks-jetty":
			return {"terrestrial": ["giant_eurypterid", "rs_wild_coconut_crab", "rs_giant_sea_lion", "battered_stack_petrel", "fb_click_porpoise", "ring-cormorant"], "alien": ["aero_sky_ray", "tide-crawler"]}
		"nwbay/travertine-falls":
			return {"terrestrial": ["br_giant_dragonfly", "abyssal_draco_glider", "canopy_orchid_mantis", "giant-hellbender", "jewel-macaw", "forest-tapir"], "alien": ["veil-glider", "reedneck"]}
		"nwbay/tsingy-tiankeng":
			return {"terrestrial": ["abyssal_draco_glider", "giant_whip_scorpion", "br_wingclaw_archaeopteryx", "kor_silk_colony_spider", "cloud-leopard", "atlas-moth"], "alien": ["fang-glider", "lattice-mantis"]}

		# --- KARST GUILIN (1.89-1.90 atm) ---
		"k-guilin/fengcong-peaks":
			return {"terrestrial": ["abyssal_draco_glider", "br_quetzalcoatlus", "canopy_orchid_mantis", "kor_silk_colony_spider", "cloud-leopard", "jewel-macaw"], "alien": ["aero_sky_ray", "veil-glider"]}
		"k-guilin/lakeshore-fenglin":
			return {"terrestrial": ["giant_eurypterid", "br_giant_dragonfly", "water-buffalo", "giant-river-otter", "marsh-deer", "lantern-fly"], "alien": ["reedneck", "cypress-glider"]}
		"k-guilin/stone-forest":
			return {"terrestrial": ["giant_whip_scorpion", "abyssal_draco_glider", "br_staghorn_beetle", "leaf-katydid", "stilt-walkingstick", "bough-sloth"], "alien": ["lattice-mantis", "hookstalker"]}
		"k-guilin/wadi-paddies":
			return {"terrestrial": ["br_giant_dragonfly", "water-buffalo", "br_draught_millipede", "giant-honeybee", "lantern-tree-frog", "marsh-deer"], "alien": ["reedneck", "veil-glider"]}

		# --- SW BAY (1.87-1.93 atm) ---
		"swbay/cataract-springs":
			return {"terrestrial": ["giant_eurypterid", "br_giant_dragonfly", "voth_giant_beetle", "voth_cliff_racer", "hot-spring-axolotl", "shore-bear"], "alien": ["veil-glider", "spore-drifter"]}
		"swbay/fungoid-shore":
			return {"terrestrial": ["giant_eurypterid", "voth_elephant_bug", "voth_giant_beetle", "br_loyalist_land_crab", "voth_pit_lizard", "atlas-moth"], "alien": ["spore-drifter", "lamp-glider"]}
		"swbay/parasol-savanna":
			return {"terrestrial": ["giant_whip_scorpion", "voth_elephant_bug", "mound-termite", "br_hardshell_glyptodont", "horned-scarab", "emperor-hornet"], "alien": ["savannah-glider", "capstilt"]}
		"swbay/skarn-quarry":
			return {"terrestrial": ["giant_whip_scorpion", "voth_giant_beetle", "voth_pit_lizard", "voth_cliff_racer", "scyvoi_aux_fire_salamander", "trapdoor-spider"], "alien": ["lattice-mantis", "vent-hunter"]}

		# --- RING SEA ISLES (1.78-1.93 atm) ---
		"ringisles/atoll-pass-motu":
			return {"terrestrial": ["rs_wild_coconut_crab", "giant_eurypterid", "giant-sea-turtle", "battered_stack_petrel", "fb_click_porpoise", "shore-iguana"], "alien": ["aero_sky_ray", "tide-crawler"]}
		"ringisles/geyser-salt-isle":
			return {"terrestrial": ["rs_wild_coconut_crab", "throne_maleo_geothermal_bird", "rs_giant_sea_lion", "shore-iguana", "battered_stack_petrel", "steam-newt"], "alien": ["vent-hunter", "tide-crawler"]}
		"ringisles/high-valley-falls":
			return {"terrestrial": ["br_giant_dragonfly", "canopy_orchid_mantis", "abyssal_draco_glider", "islander_village_taro_pig", "isle-tortoise", "jewel-macaw"], "alien": ["aero_sky_ray", "veil-glider"]}
		"ringisles/windward-spice-bay":
			return {"terrestrial": ["rs_wild_coconut_crab", "islander_village_taro_pig", "isle-tortoise", "giant-honeybee", "atlas-moth", "ring-cormorant"], "alien": ["aero_sky_ray", "cypress-glider"]}

		# --- THRONE PRESSURE TRANSECT (1.93 atm -> 0.41 atm) ---
		"throne/geyser-spice-isle":
			return {"terrestrial": ["rs_wild_coconut_crab", "throne_maleo_geothermal_bird", "giant_eurypterid", "isle-tortoise", "pumice-petrel", "giant-honeybee"], "alien": ["aero_sky_ray", "tide-crawler"]}
		"throne/lava-delta":
			return {"terrestrial": ["rs_wild_coconut_crab", "rs_giant_sea_lion", "throne_maleo_geothermal_bird", "shore-iguana", "pumice-petrel", "scyvoi_aux_fire_salamander"], "alien": ["tide-crawler", "cinder-crawler"]}
		"throne/kipuka-frontier":
			return {"terrestrial": ["giant_whip_scorpion", "kipuka-tortoise", "throne_maleo_geothermal_bird", "scyvoi_aux_fire_salamander", "zeijani_cave_olm_salamander", "atlas-moth"], "alien": ["cinder-crawler", "veil-glider"]}
		"throne/ash-plume":
			return {"terrestrial": ["giant_whip_scorpion", "scyvoi_aux_fire_salamander", "ash-goat", "kipuka-tortoise", "horned-scarab", "steam-kite"], "alien": ["cinder-crawler", "vent-hunter"]}
		"throne/elfin-cloud":
			return {"terrestrial": ["canopy_orchid_mantis", "moss-sloth", "ash-goat", "thin-air-puma", "sparkle-hummer", "lantern-tree-frog"], "alien": ["veil-glider", "spore-drifter"]}
		"throne/rift-vents":
			return {"terrestrial": ["scyvoi_aux_fire_salamander", "zeijani_cave_olm_salamander", "ash-goat", "thin-air-kite", "thin-air-puma", "steam-newt"], "alien": ["vent-hunter", "cinder-crawler"]}
		"throne/shoulder-flows", "throne/blast":
			return {"terrestrial": ["scyvoi_aux_fire_salamander", "ash-goat", "kipuka-tortoise", "horned-scarab", "thin-air-kite", "thin-air-puma"], "alien": ["cinder-crawler", "vent-hunter"]}
		"throne/spice-frontier":
			return {"terrestrial": ["giant_whip_scorpion", "kipuka-tortoise", "throne_maleo_geothermal_bird", "giant-honeybee", "isle-tortoise", "atlas-moth"], "alien": ["cinder-crawler", "veil-glider"]}
		"throne/glacier":
			return {"terrestrial": ["ash-goat", "thin-air-kite", "thin-air-puma", "condor", "steam-newt", "scyvoi_aux_fire_salamander"], "alien": ["vent-hunter", "cinder-crawler"]}
		"throne/savanna":
			return {"terrestrial": ["br_threehorn_tricorn", "br_hardshell_glyptodont", "mound-termite", "ash-goat", "thin-air-puma", "horned-scarab"], "alien": ["savannah-glider", "cinder-crawler"]}
		"throne/lava-tube":
			return {"terrestrial": ["zeijani_cave_olm_salamander", "giant_whip_scorpion", "br_nightwing_bat", "funnel-web-spider", "scyvoi_aux_fire_salamander", "horned-scarab"], "alien": ["lamp-glider", "cinder-crawler"]}

		# --- GEYSER BAROMETRIC BOILING TRANSECT (2.03 atm -> 0.64 atm) ---
		"geyser/corona":
			return {"terrestrial": ["kor_silk_colony_spider", "kor_tepui_toad_steed", "giant_eurypterid", "br_giant_dragonfly", "hot-spring-axolotl", "steam-kite"], "alien": ["aero_sky_ray", "vent-hunter"]}
		"geyser/cove":
			return {"terrestrial": ["giant_eurypterid", "rs_wild_coconut_crab", "rs_giant_sea_lion", "throne_maleo_geothermal_bird", "ring-cormorant", "steam-newt"], "alien": ["tide-crawler", "vent-hunter"]}
		"geyser/steampits":
			return {"terrestrial": ["giant_whip_scorpion", "throne_maleo_geothermal_bird", "thermal_macaque", "hot-spring-axolotl", "steam-newt", "steam-kite"], "alien": ["vent-hunter", "spore-drifter"]}
		"geyser/stills":
			return {"terrestrial": ["canopy_orchid_mantis", "br_giant_dragonfly", "thermal_macaque", "hot-spring-axolotl", "lantern-tree-frog", "atlas-moth"], "alien": ["veil-glider", "vent-hunter"]}
		"geyser/basin":
			return {"terrestrial": ["thermal_macaque", "water-buffalo", "shore-bear", "badland-bighorn", "steam-newt", "condor"], "alien": ["vent-hunter", "cinder-crawler"]}
		"geyser/puna":
			return {"terrestrial": ["vicuna", "llama", "viscacha", "condor", "altiplano-lake-frog", "pm_cliff_pronghorn"], "alien": ["vent-hunter", "cinder-crawler"]}

	return {
		"terrestrial": ["giant_eurypterid", "canopy_orchid_mantis", "abyssal_draco_glider", "br_giant_dragonfly", "br_staghorn_beetle", "forest-tapir"],
		"alien": ["aero_sky_ray", "veil-glider"],
	}


func populate_station_life_and_sites(
	parent: Node3D,
	sampler: RefCounted,
	biome_id: String,
	station_id: String,
	hero_view: Dictionary,
	geyser_exclusions: Array,
	stats: Dictionary
) -> void:
	clear_all()
	for gex: Variant in geyser_exclusions:
		if gex is Vector3:
			structure_exclusions.append(gex)

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var ex := float(hero_view.get("ex", cx - 48.0))
	var ez := float(hero_view.get("ez", cz + 48.0))
	var raw_tx := float(hero_view.get("tx", cx))
	var raw_tz := float(hero_view.get("tz", cz))
	var look_v := Vector2(raw_tx - ex, raw_tz - ez)
	var look_d := look_v.length()
	var look_dir := (look_v / look_d) if look_d > 0.1 else Vector2(1.0, 0.0)
	var foc_dist := clampf(look_d * 0.78, 38.0, 76.0)
	var tx := clampf(ex + look_dir.x * foc_dist, bx.x + 28.0, bx.z - 28.0)
	var tz := clampf(ez + look_dir.y * foc_dist, bx.y + 28.0, bx.w - 28.0)
	var seed_b: int = absi((biome_id + ":" + station_id).hash()) % 100000

	var sites_root := Node3D.new()
	sites_root.name = "CulturalSitesAndWatercraft"
	parent.add_child(sites_root)

	# 1. Cultural structures, moored Ring Sea watercraft, spider-web catenaries & KScript steles
	_populate_cultural_sites_and_boats(sites_root, sampler, biome_id, station_id, tx, tz, seed_b)

	# 2. Strict 75% Terrestrial (+ Giant Arthropods & Dense-Air Flyers) / 25% Alien-Xeno Fauna
	var fauna_root := Node3D.new()
	fauna_root.name = "FaunaRoot"
	parent.add_child(fauna_root)

	var roster := get_station_roster(biome_id, station_id)
	var terr_list: Array = roster.get("terrestrial", [])
	var alien_list: Array = roster.get("alien", [])

	for ti: int in terr_list.size():
		var sp_k := str(terr_list[ti])
		var ang := float(ti) * (TAU / float(maxi(1, terr_list.size()))) + 0.32
		var gx := clampf(tx + cos(ang) * 58.0, bx.x + 36.0, bx.z - 36.0)
		var gz := clampf(tz + sin(ang) * 58.0, bx.y + 36.0, bx.w - 36.0)
		_spawn_species_group(fauna_root, sampler, sp_k, 3, gx, gz, 52.0, seed_b + ti * 131)

	for ai: int in alien_list.size():
		var sp_a := str(alien_list[ai])
		var ang_a := float(ai) * PI + 1.15
		var ax := clampf(tx + cos(ang_a) * 68.0, bx.x + 38.0, bx.z - 38.0)
		var az := clampf(tz + sin(ang_a) * 68.0, bx.y + 38.0, bx.w - 38.0)
		_spawn_species_group(fauna_root, sampler, sp_a, 3, ax, az, 58.0, seed_b + 4000 + ai * 173)

	fill_ecological_stats(stats)


func _populate_cultural_sites_and_boats(
	parent: Node3D,
	sampler: RefCounted,
	biome_id: String,
	station_id: String,
	tx: float,
	tz: float,
	seed_b: int
) -> void:
	# Skip cultural buildings on uninhabited Death-Zone summit & HF glacier hollow
	if (biome_id == "throne" and station_id == "caldera-rim") or (biome_id == "geyser" and station_id == "ice"):
		return

	var tongue := "tlaai"
	var plinth_mat := "plinth_karst"
	var kit_pair := ["beast-riders", "br_tent_shrine"]
	var boat_keys: Array[String] = []

	match biome_id:
		"savage-hyperjungle":
			tongue = "tlaai"
			plinth_mat = "plinth_timber"
			if station_id == "hook-ship-graveyard":
				tongue = "hykkousoi"
				kit_pair = ["hykkousoi", "hyk_boat_shed"]
				boat_keys = ["hykGalley", "beastWaa"]
			elif station_id == "talon-bluff" or station_id == "flooded-varzea":
				kit_pair = ["beast-riders", "br_bldg_canoe_shed"]
				boat_keys = ["beastWaa", "beastWaa"]
			elif station_id == "cathedral-canopy":
				kit_pair = ["beast-riders", "br_tent_spider_grove"]
			else:
				kit_pair = ["beast-riders", "br_bldg_rookery_tower"]
		"northern-hyperjungle":
			tongue = "tlaai"
			plinth_mat = "plinth_timber"
			if station_id == "screamer-wood-edge":
				kit_pair = ["screamers", "scream_guard_tower"]
			elif station_id == "howl-bamboo-stream":
				kit_pair = ["beast-riders", "br_bldg_river_landing"]
				boat_keys = ["xa_dugout"]
			else:
				kit_pair = ["beast-riders", "br_tent_shrine"]
		"nwbay":
			tongue = "hykkousoi"
			plinth_mat = "plinth_karst"
			if station_id in ["stacks-jetty", "caverns"]:
				kit_pair = ["hykkousoi", "hyk_boat_shed"]
				boat_keys = ["hykGalley", "hykPearl"]
			else:
				kit_pair = ["hykkousoi", "hyk_shop_salt"]
		"k-guilin":
			tongue = "tlaai"
			plinth_mat = "plinth_karst"
			if station_id in ["lakeshore-fenglin", "wadi-paddies"]:
				kit_pair = ["beast-riders", "br_bldg_river_landing"]
				boat_keys = ["xa_dugout", "xa_dugout"]
			else:
				kit_pair = ["beast-riders", "br_tent_shrine"]
		"swbay":
			tongue = "vothic"
			plinth_mat = "plinth_karst"
			if station_id == "fungoid-shore":
				kit_pair = ["voth", "voth_city_mushroom_farm"]
				boat_keys = ["vothChitin", "vothDhow"]
			elif station_id == "cataract-springs":
				kit_pair = ["voth", "voth_city_build_fish_dock_pier"]
				boat_keys = ["vothChitin"]
			else:
				kit_pair = ["voth", "voth_city_shrine_triptych"]
		"ringisles":
			tongue = "islander"
			plinth_mat = "plinth_basalt"
			if station_id == "geyser-salt-isle":
				kit_pair = ["islanders", "ie-saltworks"]
				boat_keys = ["islanderOruwa", "islanderDrua"]
			elif station_id == "atoll-pass-motu":
				kit_pair = ["islanders", "ie-canoeshed"]
				boat_keys = ["islanderDrua", "islanderOruwa"]
			else:
				kit_pair = ["islanders", "iw-house-tongkonan"]
				boat_keys = ["islanderOruwa"]
		"throne":
			plinth_mat = "plinth_basalt"
			if station_id in ["geyser-spice-isle", "lava-delta"]:
				tongue = "islander"
				kit_pair = ["islanders", "iw-house-peak"]
				boat_keys = ["islanderOruwa", "islanderDrua"]
			else:
				tongue = "dhelv"
				kit_pair = ["zeijani", "zj_shrine" if station_id != "rift-vents" else "zj_vent"]
		"geyser":
			plinth_mat = "plinth_basalt"
			if station_id == "cove":
				tongue = "hykkousoi"
				kit_pair = ["hykkousoi", "hyk_shop_salt"]
				boat_keys = ["hykPearl", "hykGalley"]
			elif station_id == "corona":
				tongue = "korona"
				kit_pair = ["korona", "kor_hum_shrine"]
			elif station_id == "stills":
				tongue = "tlaai"
				kit_pair = ["korona", "kor_reagent_dryer"]
			else:
				tongue = "tlaai"
				kit_pair = ["beast-riders", "br_tent_shrine"]

	# Place primary cultural pavilion / shrine on dry slope-plinthed ground + canonical KScript stele
	var bldg := _instantiate_kit_piece(kit_pair[0], kit_pair[1])
	if bldg != null:
		var b_cx := -82.0 if (biome_id == "savage-hyperjungle" and station_id == "hook-ship-graveyard") else (tx + 34.0)
		var b_cz := 48.0 if (biome_id == "savage-hyperjungle" and station_id == "hook-ship-graveyard") else (tz - 26.0)
		var spot := _find_dry_spot(sampler, b_cx, b_cz, 72.0, 1.05, 3.8, seed_b + 11)
		_seat_with_terrace_plinth(parent, sampler, bldg, spot.x, spot.z, float(seed_b % 314) * 0.02, 7.5, 0.22, plinth_mat)
		var st_spot := _find_dry_spot(sampler, spot.x + 9.5, spot.z + 6.5, 22.0, 0.85, 3.5, seed_b + 17)
		_place_krator_script_stele(parent, sampler, st_spot.x, st_spot.z, atan2(tx - st_spot.x, tz - st_spot.z), tongue, plinth_mat)

	# Moor Ring Sea watercraft where navigable water (`depth >= 1.15 m`) exists
	for bi: int in boat_keys.size():
		var m_cx := (-38.0 + float(bi * 18)) if (biome_id == "savage-hyperjungle" and station_id == "hook-ship-graveyard") else (tx + float(bi * 28 - 14))
		var m_cz := (38.0 + float(bi * 16)) if (biome_id == "savage-hyperjungle" and station_id == "hook-ship-graveyard") else (tz + float(bi * 22 - 11))
		_moor_vessel(parent, sampler, boat_keys[bi], m_cx, m_cz, 165.0, seed_b + 71 + bi * 43)

	# Glistening dew-beaded circular orb spider-web silk on sheltered canopy, Screamer Wood & karst stations (`0` on open savannas or geysers!)
	var allow_webs := (biome_id == "savage-hyperjungle" and station_id in ["cathedral-canopy", "flooded-varzea", "hook-ship-graveyard"]) \
		or (biome_id == "northern-hyperjungle" and station_id in ["screamer-wood-edge", "howl-bamboo-stream"]) \
		or (biome_id == "nwbay" and station_id == "tsingy-tiankeng") \
		or (biome_id == "k-guilin" and station_id == "fengcong-peaks") \
		or (biome_id == "swbay" and station_id == "fungoid-shore")
	if allow_webs:
		for wi: int in 2:
			var wa := float(wi) * PI + 0.85
			var wsp := _find_dry_spot(sampler, tx + cos(wa) * 44.0, tz + sin(wa) * 44.0, 42.0, 0.85, 4.8, seed_b + 300 + wi * 19)
			_place_spider_web_catenary(parent, sampler, wsp.x, wsp.z, 3.2 + float(wi % 2) * 0.6, 3.2 + float(wi % 2) * 0.6, wa + 0.6)


# ==============================================================================
# 5. PER-FRAME ANIMATION STEP (RIGGED WALKERS, ARTHROPOD GAITS, FLYERS & BOATS)
# ==============================================================================

func step_all(dt: float, sampler: RefCounted) -> void:
	_clock += dt

	if _spawner != null and is_instance_valid(_spawner):
		for rw_v: Variant in _rig_walkers:
			var rw: Dictionary = rw_v
			var d_new := float(rw["dist"]) + float(rw["speed"]) * dt
			rw["dist"] = d_new
			_spawner.pose_along_polyline(rw["rig"], rw["pts"], d_new, float(rw["speed"]), dt)

	for ar_v: Variant in _proc_arthropods:
		var ar: Dictionary = ar_v
		var n := ar["node"] as Node3D
		if n == null or not is_instance_valid(n):
			continue
		var ph := _clock * float(ar["speed"]) * 0.42 + float(ar["phase"])
		var anc: Vector3 = ar["anchor"]
		var rr := float(ar["rad"])
		var nx := anc.x + cos(ph) * rr
		var nz := anc.z + sin(ph * 0.84) * rr
		var ny := float(sampler.call("terrain_h", nx, nz))
		if bool(ar["shore"]):
			var wh := float(sampler.call("water_h", nx, nz))
			if wh > -8500.0:
				ny = maxf(ny, wh - 0.14)
		n.position = Vector3(nx, ny, nz)
		var dx := -sin(ph) * rr
		var dz := cos(ph * 0.84) * 0.84 * rr
		if absf(dx) + absf(dz) > 0.001:
			n.rotation.y = atan2(dx, dz)
		var limbs: Array = ar["limbs"]
		for li: int in limbs.size():
			var lp := limbs[li] as Node3D
			if lp != null:
				var sgn := 1.0 if (li % 2 == 0) else -1.0
				lp.rotation.y = sin(_clock * 5.2 + float(li) * 1.15) * 0.22 * sgn
		var tl := ar["tail"] as Node3D
		if tl != null:
			tl.rotation.y = sin(_clock * 2.4 + float(ar["phase"])) * 0.16

	for pm_v: Variant in _proto_movers:
		var pm: Dictionary = pm_v
		var n := pm["node"] as Node3D
		if n == null or not is_instance_valid(n):
			continue
		var ph := _clock * float(pm["speed"]) * 0.36 + float(pm["phase"])
		var anc: Vector3 = pm["anchor"]
		var rr := float(pm["rad"])
		var nx := anc.x + cos(ph) * rr
		var nz := anc.z + sin(ph * 0.82) * rr
		var ny := float(sampler.call("terrain_h", nx, nz))
		if bool(pm["shore"]):
			var wh := float(sampler.call("water_h", nx, nz))
			if wh > -8500.0:
				ny = maxf(ny, wh - 0.14)
		n.position = Vector3(nx, ny, nz)
		var dx := -sin(ph) * rr
		var dz := cos(ph * 0.82) * 0.82 * rr
		if absf(dx) + absf(dz) > 0.001:
			n.rotation.y = atan2(dx, dz)

	for fl_v: Variant in _flyers:
		var fl: Dictionary = fl_v
		var fn := fl["node"] as Node3D
		if fn == null or not is_instance_valid(fn):
			continue
		var ang := float(fl["ang"]) + float(fl["omega"]) * dt
		fl["ang"] = ang
		var c: Vector3 = fl["center"]
		var r := float(fl["rad"])
		var px := c.x + cos(ang) * r
		var pz := c.z + sin(ang) * r
		var py := c.y + sin(ang * 2.0) * 2.2
		fn.position = Vector3(px, py, pz)
		fn.rotation.y = atan2(-sin(ang), cos(ang))
		fn.rotation.z = -0.20 * float(fl["omega"]) / 0.18
		var wings: Array = fl.get("wings", [])
		for wi: int in wings.size():
			var wp := wings[wi] as Node3D
			if wp != null:
				var sgn := -1.0 if wi == 0 else 1.0
				wp.rotation.z = sin(_clock * 3.4 + ang) * 0.26 * sgn
		var tl := fl.get("tail", null) as Node3D
		if tl != null:
			tl.rotation.y = sin(_clock * 2.8 + ang) * 0.18

	for mb_v: Variant in _moored_boats:
		var mb: Dictionary = mb_v
		var bn := mb["node"] as Node3D
		if bn == null or not is_instance_valid(bn):
			continue
		var p := _clock * 1.35 + float(mb["phase"])
		bn.position.y = float(mb["base_y"]) + sin(p) * 0.055
		bn.rotation.z = sin(p * 0.85) * 0.025
		bn.rotation.x = cos(p * 0.72) * 0.018
