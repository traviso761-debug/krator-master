extends Node3D
## RIFT BIOME ALIEN HYPERJUNGLE FLOOR vs. TEMPERATE CLOUD-ISLAND & NATIVE FAUNA PASS (`godot/rift/rf_station_look.gd`).
## Delivers:
##   1. 1K PBR + View-Angle Iridescent Material Restoration across exported `world_root/Buckets` & `Items` (replacing
##      procedural checkerboard column grids with 1K `bark.lepido` + `organic.pleat.skin` teal-to-violet iridescence,
##      culling flat water Pac-Man octagons, primary-colored pod balls, stiff coat-rack beard cards, and hot-floor
##      tropical items that previously leaked onto the temperate horst sky-island).
##   2. Sharp Barometric & Atmospheric Contrast between the Two Vertical Worlds of the Rift (`PLAN-STATIONS.md` §1–§4):
##      - Steamy Abyssal Hyperjungle & Graben Floor (`jungle`, `floor`, `savannah` — 1.9–2.3 atm, +28..+35 °C):
##        sultry emerald-amber sub-canopy hothouse haze, swirling yellow-emerald sulfurous Algal Sea brine
##        (`rf_algal_brine.gdshader`) with 3D stromatolite bioherms, rising jungle steam wisps, drifting glowing
##        cyan/chartreuse/violet bioluminescent spore motes, and kopje tors / fluted xeno-termite spires on `savannah`.
##      - Temperate Cloud-Forest Sky-Island & Horst Plateau (`highland`, `plateau` — 1.21–1.65 atm, +12..+22 °C):
##        cool crisp silver-celadon cloud-forest skylight, layered mid-canopy orographic cloud-fog `FogVolume` banks,
##        drifting silver mist ribbons weaving through 3D fog-thread curtains, aerated mountain cascade water, and
##        moss-cushioned stratified horst crags.
##   3. All 5 Architectural Growth Stages (`seedling`..`veteran`) of Segregated Floor vs. Sky-Island Alien Flora
##      (`RfAlienFlora`) + Diurnal Bioluminescence Engine (`_process` coupled to `sky.hour`).
##   4. Real-Time 60 FPS Articulated 10-Species Native Rift Fauna (`RfFauna`) placed strictly by barometric guild.

const RfAlienFlora := preload("res://rift/rf_alien_flora.gd")
const RfFauna := preload("res://rift/rf_fauna.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")
const Undergrowth := preload("res://xanadu/xa_undergrowth.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const AlgalBrineShader := preload("res://shaders/rf_algal_brine.gdshader")
const KRand := preload("res://tests/rand/krand.gd")

## THE RIFT'S ROCK WAS A BLACK HOLE (2026-12-28). The library's rock035 is a near-black basalt (its picture reflects 1.2 % on average) and the
## crags', boulders' and hosts' own grey tints it a second time: at a gain of .85 the two came to .3 %, a tenth of coal, and a crag beside
## the path stood in full daylight as a hole in the picture. It is the library's bedded basalt now, at a gain at which the two come to some 7 %, and
## finer on a crag, whose skin is one picture round: two steps from it that was a blur. --old-station-stone: as before
static var _old_stone := OS.get_cmdline_user_args().has("--old-station-stone")

var _tex_cache := {}
var _flora_ready := false
var _flora_protos := {}
var _flora_by_species := {}
var _flora_mats := {}
var _fauna: RefCounted = null
var _rf_root: Node3D = null
var _puff_tex: ImageTexture = null
var _mote_tex: ImageTexture = null
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _active_station := ""
var _water_mats: Array[ShaderMaterial] = []
var _fog_mats: Array[FogMaterial] = []
var _biolum_lights: Array[OmniLight3D] = []
var last_stats := {}


func _ready() -> void:
	_rf_root = Node3D.new()
	_rf_root.name = "RiftAlienPunchUpPass"
	add_child(_rf_root)
	set_process(true)


func clear_pass() -> void:
	_active_sampler = null
	_active_cam = null
	_active_station = ""
	_water_mats.clear()
	_fog_mats.clear()
	_biolum_lights.clear()
	if _fauna != null:
		_fauna.call("clear_fauna")
	if _rf_root != null:
		for ch: Node in _rf_root.get_children():
			_rf_root.remove_child(ch)
			ch.free()
		_rf_root.visible = false
	# Restore default non-volumetric sky state when leaving Rift so sibling biomes start clean
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var env := (sky_v as Object).get("env") as Environment
			env.volumetric_fog_enabled = false
			env.fog_aerial_perspective = 0.0
			env.fog_light_energy = 0.85


func _spawn_biolum_light(pos: Vector3, col: Color, base_energy: float, radius_m: float) -> void:
	var ol := OmniLight3D.new()
	ol.position = pos
	ol.light_color = col
	ol.omni_range = radius_m
	ol.omni_attenuation = 1.25
	ol.shadow_enabled = false
	ol.light_volumetric_fog_energy = 0.0
	ol.distance_fade_enabled = true
	ol.distance_fade_begin = 145.0
	ol.distance_fade_length = 45.0
	ol.set_meta("base_e", base_energy)
	ol.light_energy = 0.0
	ol.visible = false
	_rf_root.add_child(ol)
	_biolum_lights.append(ol)


func _sync_biolum_lights(night_k: float) -> void:
	var on := night_k > 0.015
	for ol: OmniLight3D in _biolum_lights:
		if ol != null and is_instance_valid(ol):
			ol.visible = on
			if on:
				ol.light_energy = float(ol.get_meta("base_e", 1.5)) * night_k


func _process(delta: float) -> void:
	if _rf_root == null or not _rf_root.visible:
		return
	var cam_pos := _active_cam.global_position if (_active_cam != null and is_instance_valid(_active_cam)) else Vector3.ZERO
	if _fauna != null:
		_fauna.call("step", clampf(delta, 0.0, 0.1), _active_sampler, cam_pos)

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.4, 20.4, hr), 1.0 - smoothstep(4.6, 7.3, hr))
			if _fauna != null:
				_fauna.call("set_diurnal_glow", night_k)
			if _flora_mats.has("biolum_gill"):
				var bm := _flora_mats["biolum_gill"] as StandardMaterial3D
				bm.emission_energy_multiplier = lerpf(1.35, 3.90, night_k)
			if _flora_mats.has("lantern_warm_pod"):
				var lm := _flora_mats["lantern_warm_pod"] as StandardMaterial3D
				lm.emission_energy_multiplier = lerpf(0.48, 2.15, night_k)
			_sync_biolum_lights(night_k)
			for wm: ShaderMaterial in _water_mats:
				if wm != null:
					wm.set_shader_parameter("night_glow", 0.0)
			if (sky_v as Object).get("env") is Environment:
				_sync_station_env((sky_v as Object).get("env") as Environment, _active_station, night_k)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	var key := abs_path + "|" + role
	if _tex_cache.has(key):
		return _tex_cache[key]
	if not FileAccess.file_exists(abs_path):
		_tex_cache[key] = null
		return null
	var t := KratorCook.texture_file(abs_path, role)
	_tex_cache[key] = t
	return t


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	if not _flora_ready:
		_flora_ready = true
		RfAlienFlora.build_prototypes(_flora_protos, _flora_by_species)
		_flora_mats = RfAlienFlora.dress_materials(_flora_protos, repo, _tex_cache, 0.36)
		var lp_rf := KLPlantSwap.wanted("rf")
		if not lp_rf.is_empty():
			KLPlantSwap.swap_protos(_flora_protos, _flora_by_species, KLPlantSwap.keys_for(lp_rf, "rf."), 7, "rf.", KLPlantSwap.STAGE_TIERS)
		# (the open world's --soils: the crown barrel grown out of real leaves, here and in the open country it is lent to. It was a smooth egg)
		if Undergrowth.wanted():
			Undergrowth.adopt(_flora_protos, _flora_by_species, Undergrowth.grow(["rf_crown_barrel"]))
			for ukey: String in _flora_by_species["rf_crown_barrel"]["ug"]:
				_flora_protos[ukey].merge({"species": "rf_crown_barrel", "guild": "cloud"})
	if _fauna == null:
		_fauna = RfFauna.new()
	_fauna.call("ensure_prototypes", repo + "/core/materials/library/", Callable(self, "_tex"))
	if _puff_tex == null:
		_puff_tex = _build_radial_alpha_texture(64, 2.1)
	if _mote_tex == null:
		_mote_tex = _build_radial_alpha_texture(32, 3.4)


static func is_cloud_island_station(station_id: String) -> bool:
	return station_id in ["highland", "plateau"]


## Main entry point called by `biome_testbed.gd` when `current_biome_id == "rift"`.
func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_rf_root.visible = true
	_active_sampler = sampler
	_active_cam = cam
	_active_station = station_id

	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	var is_cloud := is_cloud_island_station(station_id)
	var guild_name := "cloud" if is_cloud else "floor"

	var stats := {
		"station": station_id,
		"guild": guild_name,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"items_hidden_legacy": 0,
		"water_surfaces_dressed": 0,
		"landforms_built": 0,
		"atmos_volumes": 0,
		"alien_trees": 0,
		"alien_clusters": 0,
		"floor_trees": 0,
		"cloud_trees": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
		"fauna_floor_count": 0,
		"fauna_cloud_count": 0,
	}

	_dress_buckets(station_id, world_root, lib_dir, stats)
	_dress_items(station_id, world_root, lib_dir, stats)
	var water_info := _dress_water_and_shore(station_id, world_root, sampler, lib_dir, stats)
	var shore_sites: Array = water_info["shore_sites"]
	var water_sites: Array = water_info["water_sites"]
	_build_station_landforms_and_atmosphere(station_id, sampler, lib_dir, shore_sites, stats)
	var flora_anchors := _populate_rift_flora(station_id, sampler, shore_sites, stats)
	var f_stats: Dictionary = _fauna.call("populate_station", station_id, _rf_root, sampler, flora_anchors, shore_sites, water_sites)
	stats["fauna_total"] = int(f_stats.get("total", 0))
	stats["fauna_species"] = int(f_stats.get("species_count", 0))
	var by_sp: Dictionary = f_stats.get("by_species", {})
	stats["fauna_by_species"] = by_sp
	var fl_cnt := 0
	var cl_cnt := 0
	for sp_k: String in by_sp.keys():
		if sp_k in RfFauna.CLOUD_SPECIES:
			cl_cnt += int(by_sp[sp_k])
		else:
			fl_cnt += int(by_sp[sp_k])
	stats["fauna_floor_count"] = fl_cnt
	stats["fauna_cloud_count"] = cl_cnt
	stats["fauna_anchors"] = (_fauna.get("species_anchors") as Dictionary).duplicate()

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 15.0
			var nk := maxf(smoothstep(17.4, 20.4, hr), 1.0 - smoothstep(4.6, 7.3, hr))
			_sync_biolum_lights(nk)
			_sync_station_env((sky_v as Object).get("env") as Environment, station_id, nk)

	stats["biolum_lights"] = _biolum_lights.size()
	last_stats = stats
	return stats


# ==============================================================================
# 1. CURATED HERO CAMERAS & EXTRA POIS FOR ALL 5 RIFT STATIONS
# ==============================================================================

static func _is_clear_of_trunks(sampler: RefCounted, wx: float, wz: float, min_r: float) -> bool:
	var crowns_v: Variant = sampler.get("existing_crowns")
	if not (crowns_v is PackedVector3Array):
		return true
	var crowns: PackedVector3Array = crowns_v
	for c: Vector3 in crowns:
		var cr := min_r + clampf(c.z * 0.28, 0.0, 3.2)
		var dx := wx - c.x
		var dz := wz - c.y
		if dx * dx + dz * dz < cr * cr:
			return false
	return true


static func _is_view_corridor_clear(sampler: RefCounted, eye_xz: Vector2, tgt_xz: Vector2, near_r := 13.0) -> bool:
	if not _is_clear_of_trunks(sampler, eye_xz.x, eye_xz.y, near_r):
		return false
	var dir := (tgt_xz - eye_xz)
	var dlen := dir.length()
	if dlen < 1.0:
		return true
	dir /= dlen
	for d_step: float in [6.5, 13.0, 20.0, 27.0]:
		if d_step >= dlen:
			break
		var p := eye_xz + dir * d_step
		if not _is_clear_of_trunks(sampler, p.x, p.y, 6.2):
			return false
	return true


static func _find_clear_hero_view(sampler: RefCounted, base_eye: Vector2, base_tgt: Vector2,
		eye_h: float, tgt_h: float, min_ground := -1e5) -> Dictionary:
	var bx: Vector4 = sampler.get("core_box")
	var aim_vec := base_tgt - base_eye
	var best_eye := base_eye
	var found := false
	for rad: float in [0.0, 16.0, 32.0, 48.0]:
		if found:
			break
		var steps := 1 if rad == 0.0 else 12
		for si in steps:
			var a := float(si) / float(steps) * TAU
			var ex := clampf(base_eye.x + cos(a) * rad, bx.x + 24.0, bx.z - 24.0)
			var ez := clampf(base_eye.y + sin(a) * rad, bx.y + 24.0, bx.w - 24.0)
			var eg_c := float(sampler.call("terrain_h", ex, ez))
			var ew_c := float(sampler.call("water_h", ex, ez))
			if eg_c < min_ground or ew_c > eg_c - 0.15:
				continue
			var cand_e := Vector2(ex, ez)
			var cand_t := Vector2(
				clampf(ex + aim_vec.x, bx.x + 20.0, bx.z - 20.0),
				clampf(ez + aim_vec.y, bx.y + 20.0, bx.w - 20.0)
			)
			if _is_view_corridor_clear(sampler, cand_e, cand_t):
				best_eye = cand_e
				found = true
				break
	var tx := clampf(best_eye.x + aim_vec.x, bx.x + 20.0, bx.z - 20.0)
	var tz := clampf(best_eye.y + aim_vec.y, bx.y + 20.0, bx.w - 20.0)
	var eg := float(sampler.call("terrain_h", best_eye.x, best_eye.y))
	var tg := float(sampler.call("terrain_h", tx, tz))
	return {
		"eye": Vector3(best_eye.x, maxf(eg, min_ground) + eye_h, best_eye.y),
		"target": Vector3(tx, maxf(tg, min_ground) + tgt_h, tz),
	}


static func _find_shore_view(sampler: RefCounted) -> Dictionary:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	# Scan `jungle` for a shoreline spot (`gh` in 0.4..2.8 m) with open algal water nearby, rising jungle behind, AND zero trunk blocking the lens!
	var best_p := Vector3(cx + 45.0, 5.2, cz - 80.0)
	var best_t := Vector3(cx - 45.0, 12.0, cz + 40.0)
	var best_score := -1e9
	for j in range(-9, 10):
		for i in range(-9, 10):
			var wx := cx + float(i) * 20.0
			var wz := cz + float(j) * 20.0
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if gh < 0.25 or gh > 3.2 or wh > gh - 0.1:
				continue
			var wet_n := 0
			var land_dir := Vector2.ZERO
			for a_i in 8:
				var a := float(a_i) / 8.0 * TAU
				var px := wx + cos(a) * 38.0
				var pz := wz + sin(a) * 38.0
				var gh2 := float(sampler.call("terrain_h", px, pz))
				var wh2 := float(sampler.call("water_h", px, pz))
				if wh2 > gh2 + 0.15:
					wet_n += 1
				elif gh2 > gh + 0.2:
					land_dir += Vector2(cos(a), sin(a))
			if wet_n >= 2 and wet_n <= 5 and land_dir.length_squared() > 0.1:
				var ld := land_dir.normalized()
				var tang := Vector2(-ld.y, ld.x)
				var aim := (ld * 0.62 + tang * 0.78).normalized()
				var cand_ex := clampf(wx - aim.x * 14.0, bx.x + 22.0, bx.z - 22.0)
				var cand_ez := clampf(wz - aim.y * 14.0, bx.y + 22.0, bx.w - 22.0)
				var tx := clampf(wx + aim.x * 82.0, bx.x + 20.0, bx.z - 20.0)
				var tz := clampf(wz + aim.y * 82.0, bx.y + 20.0, bx.w - 20.0)
				var clear_ok := _is_view_corridor_clear(sampler, Vector2(cand_ex, cand_ez), Vector2(tx, tz), 13.5)
				var sc := float(wet_n) * 3.0 - Vector2(wx - cx, wz - cz).length() * 0.02 + (25.0 if clear_ok else -25.0)
				if sc > best_score:
					best_score = sc
					var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
					var eg0 := maxf(float(sampler.call("terrain_h", cand_ex, cand_ez)), float(sampler.call("water_h", cand_ex, cand_ez)))
					best_p = Vector3(cand_ex, eg0 + 5.2, cand_ez)
					best_t = Vector3(tx, tg + 9.5, tz)
	var eg := maxf(float(sampler.call("terrain_h", best_p.x, best_p.z)), float(sampler.call("water_h", best_p.x, best_p.z)))
	best_p.y = maxf(best_p.y, eg + 4.8)
	return {"eye": best_p, "target": best_t}


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	match station_id:
		"jungle":
			return _find_shore_view(sampler)
		"floor":
			return _find_clear_hero_view(sampler, Vector2(cx + 44.0, cz + 56.0), Vector2(cx - 38.0, cz - 46.0), 5.4, 11.5)
		"savannah":
			# Aim upslope WNW across the dry (`y > +0.8..+12 m`) golden-violet kopje pediment rising toward the sky-island!
			return _find_clear_hero_view(sampler, Vector2(cx - 22.0, cz + 74.0), Vector2(cx - 166.0, cz - 58.0), 6.2, 5.2, 0.65)
		"highland":
			# Benched Cloud-Forest Sky-Island slope looking upslope through misty Beard-Elders, Hooded Mantle-Palms & soaring Sailwings!
			return _find_clear_hero_view(sampler, Vector2(cx - 64.0, cz - 58.0), Vector2(cx + 48.0, cz + 52.0), 6.4, 7.5)
		"plateau":
			return _find_clear_hero_view(sampler, Vector2(cx - 62.0, cz + 54.0), Vector2(cx + 46.0, cz - 44.0), 5.8, 6.8)
	return {}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	var out: Array = []
	if sampler == null:
		return out
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	if station_id in ["jungle", "floor"]:
		var ey := float(sampler.call("terrain_h", cx - 18.0, cz + 22.0)) + 3.4
		var ty := float(sampler.call("terrain_h", cx + 26.0, cz - 24.0)) + 10.5
		out.append({
			"label": "Bioluminescent Lace-Cap Spore Cathedral & Gapemaw Ambush",
			"eye": Vector3(cx - 18.0, ey, cz + 22.0),
			"target": Vector3(cx + 26.0, ty, cz - 24.0),
		})
	elif station_id in ["highland", "plateau"]:
		var ey2 := float(sampler.call("terrain_h", cx + 28.0, cz - 32.0)) + 5.2
		var ty2 := float(sampler.call("terrain_h", cx - 36.0, cz + 28.0)) + 8.0
		out.append({
			"label": "Orographic Cloud-Mist Canopy, Mantle-Palms & Rift Sailwings",
			"eye": Vector3(cx + 28.0, ey2, cz - 32.0),
			"target": Vector3(cx - 36.0, ty2, cz + 28.0),
		})
	return out


# ==============================================================================
# 2. DRESS EXPORTED BUCKETS & ITEMS ONTO 1K PBR + IRIDESCENT MATERIALS
# ==============================================================================

func _bind_rift_pbr(sm: ShaderMaterial, slot: String, lib_dir: String, is_cloud: bool) -> void:
	if slot == "" or sm.shader != KratorBiome.BARK:
		return
	var folder := ""
	var norm_ext := "jpg"
	var desat := 0.25
	var n_scale := 1.18
	var r_lift := 0.10
	var irid := false
	var ir_a := Vector3.ONE
	var ir_b := Vector3.ONE
	match slot:
		"frill_col":
			folder = "bark.lepido"
			desat = 1.35
			n_scale = 1.26
			r_lift = 0.06
			irid = true
			if is_cloud:
				ir_a = Vector3(0.88, 1.10, 1.06)
				ir_b = Vector3(1.04, 1.16, 1.12)
			else:
				ir_a = Vector3(0.76, 1.18, 1.16)
				ir_b = Vector3(1.30, 0.78, 1.44)
		"pleat_col":
			folder = "organic.pleat.skin"
			desat = 1.35
			n_scale = 1.20
			r_lift = 0.06
			irid = true
			ir_a = Vector3(0.84, 1.16, 1.04)
			ir_b = Vector3(1.22, 0.86, 1.34)
		"palm_bark":
			folder = "bark.palm"; desat = 1.10; n_scale = 1.18; r_lift = 0.14
		"smooth_bark":
			folder = "bark.smooth"; desat = 1.10; n_scale = 1.14; r_lift = 0.12
		"juniper_bark":
			folder = "bark.juniper"; norm_ext = "png"; desat = 1.05; n_scale = 1.22; r_lift = 0.16
		"cactus_skin":
			folder = "skin.cactus"; desat = 1.15; n_scale = 1.16; r_lift = 0.10
		"silver_wood":
			folder = "wood.silver"; norm_ext = "png"; desat = 1.05; n_scale = 1.18; r_lift = 0.18
		"rift_rock":
			folder = "rock.rock035" if _old_stone else "rock.basalt.titanium"; desat = 0.85 if _old_stone else 4.5; n_scale = 1.25; r_lift = 0.16
		"chalice_org":
			folder = "organic.chalicecap"; desat = 1.20; n_scale = 1.16; r_lift = 0.08
			irid = not is_cloud
			ir_a = Vector3(0.84, 1.14, 1.12)
			ir_b = Vector3(1.26, 0.80, 1.36)
		_:
			return

	var at := _tex(lib_dir + folder + "/albedo.jpg", "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
		sm.set_shader_parameter("desat_gain", desat)
	var nt := _tex(lib_dir + folder + "/normal." + norm_ext, "normal")
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", n_scale)
	var rt := _tex(lib_dir + folder + "/roughness.png", "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", r_lift)
	if irid:
		sm.set_shader_parameter("mode", 1)
		sm.set_shader_parameter("irid_a", ir_a)
		sm.set_shader_parameter("irid_b", ir_b)


func _dress_buckets(station_id: String, world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets == null:
		return
	var is_cloud := is_cloud_island_station(station_id)
	for ch: Node in buckets.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
		var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + mi.name).to_lower()
		if station_id == "plateau" and nm.contains("bark4"):
			mi.visible = false
			continue
		var orig_mat := mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
		if not (orig_mat is ShaderMaterial):
			continue
		var sm := (orig_mat as ShaderMaterial).duplicate() as ShaderMaterial
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("dream_k", 0.62 if is_cloud else 0.35)
		var slot := "palm_bark"
		if nm.contains("barkf") or nm.contains("barkc"):
			slot = "frill_col"
		elif nm.contains("barkt"):
			slot = "pleat_col"
		elif nm.contains("barkb") or nm.contains("bark2"):
			if is_cloud:
				slot = "juniper_bark"
				sm.set_shader_parameter("dream_k", 0.88)
				sm.set_shader_parameter("colour", Vector3(0.60, 0.68, 0.56))
			else:
				slot = "smooth_bark"
		elif nm.contains("bark3"):
			slot = "juniper_bark"
		elif nm.contains("bark4"):
			slot = "cactus_skin"
		elif nm.contains("wood"):
			slot = "silver_wood"
		elif nm.contains("host"):
			slot = "rift_rock"
		_bind_rift_pbr(sm, slot, lib_dir, is_cloud)
		mi.material_override = sm
		stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


static func _should_hide_legacy_item(nm: String, is_cloud: bool) -> bool:
	# Always hide flat brown Pac-Man octagon water pads (`rift/pad`) & primary-colored floating Easter-egg balls (`rift/pod`)
	if nm.contains("rift/pad") or nm.contains("rift/pod") or nm.contains("/pad@") or nm.contains("/pod@"):
		return true
	if is_cloud:
		# On the Temperate Cloud-Forest Sky-Island (`highland`, `plateau`), hide the flat stiff coat-rack `rift/beard`
		# cards (replaced by 3D `cloud_beard_lantern` / `glass_comb_frill` / `mantle_hood_palm` fog-thread curtains)
		# AND strictly block hot-floor tropical leak items (`barrel`, `melon`, `anemone`, `astalk`, `urchin`, `croton`, `pompom`)!
		for tok: String in [
			"rift/beard", "/beard@", "rift/barrel", "/barrel@", "rift/ball", "/ball@",
			"melonhalf", "melonflesh", "rift/anemone", "/anemone@", "rift/astalk", "/astalk@",
			"rift/urchin", "/urchin@", "rift/croton", "/croton@", "rift/pompom", "/pompom@",
		]:
			if nm.contains(tok):
				return true
	return false


func _dress_items(station_id: String, world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
	var items := world_root.get_node_or_null("Items")
	if items == null:
		return
	var is_cloud := is_cloud_island_station(station_id)
	var mat_cache := {}
	for ch: Node in items.get_children():
		var mmi := ch as MultiMeshInstance3D
		if mmi == null or not mmi.visible or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var meta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
		var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + mmi.name).to_lower()
		if _should_hide_legacy_item(nm, is_cloud):
			mmi.visible = false
			stats["items_hidden_legacy"] = int(stats["items_hidden_legacy"]) + 1
			continue
		var orig_mat := mmi.material_override
		if not (orig_mat is ShaderMaterial):
			continue
		var orig_sm := orig_mat as ShaderMaterial
		var slot := ""
		if nm.contains("boulder"):
			slot = "rift_rock"
		elif nm.contains("trunk"):
			slot = "silver_wood"
		elif nm.contains("curl") or nm.contains("irosette") or nm.contains("barrel") or nm.contains("claw"):
			slot = "chalice_org"
		elif nm.contains("bpad") or nm.contains("cone") or nm.contains("rod") or nm.contains("astalk"):
			slot = "pleat_col"
		var ckey := "%d|%s|%d" % [orig_sm.get_instance_id(), slot, 1 if is_cloud else 0]
		if not mat_cache.has(ckey):
			var dsm := orig_sm.duplicate() as ShaderMaterial
			dsm.set_shader_parameter("srgb_vcol", false)
			dsm.set_shader_parameter("dream_k", 0.35)
			if slot != "" and dsm.shader == KratorBiome.BARK:
				_bind_rift_pbr(dsm, slot, lib_dir, is_cloud)
			elif dsm.shader == KratorBiome.FOLIAGE:
				dsm.set_shader_parameter("back_light", 0.68 if is_cloud else 0.58)
				if not is_cloud and (nm.contains("frill") or nm.contains("pleat") or nm.contains("lobe") or nm.contains("croton")):
					dsm.set_shader_parameter("petal_irid", Vector4(0.82, 0.56, 1.36, 0.42))
			mat_cache[ckey] = dsm
		mmi.material_override = mat_cache[ckey]
		stats["items_dressed"] = int(stats["items_dressed"]) + 1

		# Attach clustered local bioluminescent OmniLight3Ds to exported glowing Rift gill-caps, rosettes & lantern cones!
		if not is_cloud and (nm.contains("bpad") or nm.contains("cone") or nm.contains("irosette") or nm.contains("curl")):
			var mm_l := mmi.multimesh
			var n_i := mm_l.instance_count
			var step_l := maxi(1, n_i / 16)
			for ii: int in range(0, n_i, step_l):
				if _biolum_lights.size() >= 28:
					break
				var xf_l := mmi.global_transform * mm_l.get_instance_transform(ii)
				var p_l := xf_l.origin
				if _active_sampler != null and not bool(_active_sampler.call("in_core_box", p_l.x, p_l.z, 12.0)):
					continue
				var too_close := false
				for ex_l: OmniLight3D in _biolum_lights:
					if ex_l.position.distance_squared_to(p_l) < 17.5 * 17.5:
						too_close = true
						break
				if not too_close:
					var gh_l := float(_active_sampler.call("terrain_h", p_l.x, p_l.z)) if _active_sampler != null else p_l.y
					var l_pos := Vector3(p_l.x, clampf(p_l.y, gh_l + 1.8, gh_l + 11.0), p_l.z)
					var l_col := Color(0.20, 0.96, 0.80) if (nm.contains("bpad") or nm.contains("cone")) else Color(0.36, 0.88, 0.96)
					_spawn_biolum_light(l_pos, l_col, 2.05, 23.0)
					if l_pos.y > gh_l + 4.5:
						# Sub-canopy ground bounce pool directly beneath tall exported gill pagodas
						_spawn_biolum_light(Vector3(p_l.x, gh_l + 2.1, p_l.z), l_col, 1.35, 16.0)


# ==============================================================================
# 3. ALGAL SEA BRINE vs. CLOUD-CASCADE WATER & SHORELINE SAMPLING
# ==============================================================================

func _make_water_shader_mat(mode_i: int, lib_dir: String) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = AlgalBrineShader
	sm.set_shader_parameter("water_mode", mode_i)
	var ma := _tex(lib_dir + "ground.moss002/albedo.jpg", "albedo")
	var mn := _tex(lib_dir + "ground.moss002/normal.jpg", "normal")
	if ma != null:
		sm.set_shader_parameter("mat_albedo", ma)
		sm.set_shader_parameter("has_mat_tex", true)
	if mn != null:
		sm.set_shader_parameter("mat_normal", mn)
	_water_mats.append(sm)
	return sm


func _dress_water_and_shore(station_id: String, world_root: Node3D, sampler: RefCounted,
		lib_dir: String, stats: Dictionary) -> Dictionary:
	var is_cloud := is_cloud_island_station(station_id)
	var w_mat := _make_water_shader_mat(1 if is_cloud else 0, lib_dir)

	var water_node := world_root.get_node_or_null("Water")
	if water_node != null:
		for ch: Node in water_node.get_children():
			if ch is MeshInstance3D:
				(ch as MeshInstance3D).material_override = w_mat
				stats["water_surfaces_dressed"] = int(stats["water_surfaces_dressed"]) + 1

	var host_p := get_parent()
	if host_p != null:
		var far_r: Node3D = host_p.get("far_terrain_root")
		if far_r != null:
			var fw := far_r.get_node_or_null("FarWater") as MeshInstance3D
			if fw != null:
				if station_id in ["savannah", "plateau"]:
					# `savannah` is a dry wash 6 km from Gila's lake (`PLAN-STATIONS.md` L83) & `plateau` sits at +290 m
					fw.visible = false
				else:
					fw.visible = true
					fw.material_override = w_mat
					stats["water_surfaces_dressed"] = int(stats["water_surfaces_dressed"]) + 1

	# Sample shoreline & shallow-water sites inside the 480 m core box for 3D stromatolite bioherms, steam wisps & aquatic fauna!
	var shore_sites: Array = []
	var water_sites: Array = []
	var bx: Vector4 = sampler.get("core_box")
	var step_s := 22.0
	var x := bx.x + 24.0
	while x <= bx.z - 24.0:
		var z := bx.y + 24.0
		while z <= bx.w - 24.0:
			var gh := float(sampler.call("terrain_h", x, z))
			var wh := float(sampler.call("water_h", x, z))
			if wh > gh + 0.18 and wh - gh < 3.5:
				water_sites.append(Vector3(x, wh, z))
			elif gh >= wh - 0.10 and gh <= wh + 0.95 and wh > -1e5:
				# Check if real water is within 14 m
				for a_i in 6:
					var a := float(a_i) / 6.0 * TAU
					var nx := x + cos(a) * 12.0
					var nz := z + sin(a) * 12.0
					if float(sampler.call("water_h", nx, nz)) > float(sampler.call("terrain_h", nx, nz)) + 0.12:
						shore_sites.append(Vector3(x, gh, z))
						break
			z += step_s
		x += step_s
	return {"shore_sites": shore_sites, "water_sites": water_sites}


# ==============================================================================
# 4. CONTRASTING ATMOSPHERES, 3D GEOLOGICAL LANDFORMS & PARTICLE SYSTEMS
# ==============================================================================

static func _build_radial_alpha_texture(sz: int, power: float) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := float(sz - 1) * 0.5
	for y in sz:
		for x in sz:
			var dx := (float(x) - c) / c
			var dy := (float(y) - c) / c
			var r := sqrt(dx * dx + dy * dy)
			var a := pow(clampf(1.0 - r, 0.0, 1.0), power)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


func _sky_horizon_fog_linear(fallback_day_srgb: Color, night_k: float) -> Color:
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object:
			var lnow: Variant = (sky_v as Object).get("look_now")
			if lnow is Dictionary and (lnow as Dictionary).has("fogC"):
				var fc: Array = (lnow as Dictionary)["fogC"]
				if fc.size() >= 3:
					return Color(float(fc[0]), float(fc[1]), float(fc[2])).srgb_to_linear()
	return fallback_day_srgb.srgb_to_linear() * lerpf(1.0, 0.004, night_k)


func _sync_station_env(env: Environment, station_id: String, night_k: float) -> void:
	if env == null or station_id == "":
		return
	var is_cloud := is_cloud_island_station(station_id)
	var day_k := clampf(1.0 - night_k, 0.0, 1.0)
	var allow_vol := (RenderingServer.get_current_rendering_method() != "gl_compatibility" and DisplayServer.get_name() != "headless")
	env.fog_enabled = true
	env.ambient_light_sky_contribution = lerpf(0.88, 0.16, night_k)
	for fm: FogMaterial in _fog_mats:
		if fm != null and is_instance_valid(fm):
			var bd := float(fm.get_meta("base_d", 0.003))
			fm.density = bd * lerpf(1.0, 0.08, night_k)

	if is_cloud:
		# TEMPERATE CLOUD-FOREST SKY-ISLAND (`highland`, `plateau` — 1.24–1.65 atm, cool silver-celadon mist coupled to live sky horizon!)
		var sky_fog := _sky_horizon_fog_linear(Color(0.66, 0.76, 0.82), night_k)
		var day_tint := Color(0.64, 0.75, 0.80).srgb_to_linear()
		env.fog_light_color = sky_fog.lerp(day_tint, 0.24 * day_k)
		env.fog_light_energy = lerpf(0.84, 0.10, night_k)
		env.fog_sun_scatter = lerpf(0.15, 0.0, night_k)
		env.fog_density = lerpf(0.00088 if station_id == "highland" else 0.00050, 0.00018, night_k)
		env.fog_aerial_perspective = lerpf(0.14, 0.0, night_k)
		env.ambient_light_energy = lerpf(1.04, 0.96, night_k)
		if allow_vol:
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = lerpf(0.0028 if station_id == "highland" else 0.0015, 0.00025, night_k)
			env.volumetric_fog_albedo = Color(0.82, 0.90, 0.94)
			env.volumetric_fog_emission = Color.BLACK
			env.volumetric_fog_emission_energy = 0.0
			env.volumetric_fog_anisotropy = 0.34
			env.volumetric_fog_length = 240.0
	elif station_id in ["jungle", "floor"]:
		# STEAMY ABYSSAL HYPERJUNGLE FLOOR (`jungle`, `floor` — 1.91–2.3 atm: crisp sunlit contrast by day, giant-lit navigable floor + local bioluminescence at night!)
		var sky_fog_j := _sky_horizon_fog_linear(Color(0.44, 0.56, 0.46), night_k)
		var day_haze := Color(0.40, 0.54, 0.42).srgb_to_linear()
		env.fog_light_color = sky_fog_j.lerp(day_haze, 0.26 * day_k)
		env.fog_light_energy = lerpf(0.82, 0.08, night_k)
		env.fog_sun_scatter = lerpf(0.18, 0.0, night_k)
		env.fog_density = lerpf(0.00068, 0.00018, night_k)
		env.fog_aerial_perspective = lerpf(0.12, 0.0, night_k)
		env.ambient_light_energy = lerpf(1.02, 0.96, night_k)
		if allow_vol:
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = lerpf(0.0022, 0.00025, night_k)
			env.volumetric_fog_albedo = Color(0.64, 0.80, 0.68)
			env.volumetric_fog_emission = Color.BLACK
			env.volumetric_fog_emission_energy = 0.0
			env.volumetric_fog_anisotropy = 0.44
			env.volumetric_fog_length = 220.0
	else:
		# ABYSSAL RIFT SAVANNA (`savannah` — 1.94 atm, +28 °C, crisp warm gold-violet trough air!)
		var sky_fog_s := _sky_horizon_fog_linear(Color(0.66, 0.56, 0.52), night_k)
		env.fog_light_color = sky_fog_s.lerp(Color(0.64, 0.54, 0.50).srgb_to_linear(), 0.22 * day_k)
		env.fog_light_energy = lerpf(0.80, 0.08, night_k)
		env.fog_sun_scatter = lerpf(0.16, 0.0, night_k)
		env.fog_density = lerpf(0.00038, 0.00012, night_k)
		env.fog_aerial_perspective = lerpf(0.10, 0.0, night_k)
		env.ambient_light_energy = lerpf(1.02, 0.96, night_k)
		env.volumetric_fog_enabled = false


func _spawn_fog_bank(pos: Vector3, sz: Vector3, dens: float, alb: Color, _em: Color) -> void:
	var fv := FogVolume.new()
	fv.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
	fv.size = sz
	fv.position = pos
	var fm := FogMaterial.new()
	var eff_d := dens * 0.24
	fm.density = eff_d
	fm.set_meta("base_d", eff_d)
	fm.albedo = alb
	fm.emission = Color.BLACK
	fm.edge_fade = 0.44
	fv.material = fm
	_fog_mats.append(fm)
	_rf_root.add_child(fv)


func _spawn_atmosphere_particles(center: Vector3, box_ext: Vector3, amount: int, lifetime: float,
		vel_min: Vector3, vel_max: Vector3, scale_min: float, scale_max: float,
		col: Color, emissive_energy: float, tex: Texture2D, nm: String) -> void:
	var gp := GPUParticles3D.new()
	gp.name = nm
	gp.position = center
	gp.amount = amount
	gp.lifetime = lifetime
	gp.preprocess = lifetime * 0.65
	gp.visibility_aabb = AABB(-box_ext * 1.6, box_ext * 3.2)
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = box_ext
	pm.direction = Vector3(0.3, 1.0, 0.2).normalized()
	pm.spread = 42.0
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = vel_min.length()
	pm.initial_velocity_max = vel_max.length()
	pm.scale_min = scale_min
	pm.scale_max = scale_max
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	grad.colors = PackedColorArray([
		Color(col.r, col.g, col.b, 0.0),
		Color(col.r, col.g, col.b, col.a),
		Color(col.r, col.g, col.b, col.a * 0.85),
		Color(col.r, col.g, col.b, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2.ONE
	var sm := StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if emissive_energy > 0.5 else BaseMaterial3D.BLEND_MODE_MIX
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if emissive_energy > 0.5 else BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.billboard_keep_scale = true
	sm.vertex_color_use_as_albedo = true
	sm.albedo_color = Color.WHITE
	sm.albedo_texture = tex
	sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if emissive_energy > 0.01:
		sm.emission_enabled = true
		sm.emission = Color(col.r, col.g, col.b)
		sm.emission_energy_multiplier = emissive_energy
	qm.material = sm
	gp.draw_pass_1 = qm
	_rf_root.add_child(gp)


func _build_station_landforms_and_atmosphere(station_id: String, sampler: RefCounted,
		lib_dir: String, shore_sites: Array, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var cy := float(sampler.call("terrain_h", cx, cz))
	var rng := KRand.Stream.new(910400 + station_id.hash() % 7000)
	var is_cloud := is_cloud_island_station(station_id)

	var rock_mat := ShaderMaterial.new()
	rock_mat.shader = KratorBiome.BARK
	rock_mat.set_shader_parameter("srgb_vcol", false)
	_bind_rift_pbr(rock_mat, "rift_rock", lib_dir, is_cloud)
	if not _old_stone:
		rock_mat.set_shader_parameter("uv_repeat", Vector2(4.0, 2.0))

	var sinter_mat := ShaderMaterial.new()
	sinter_mat.shader = KratorBiome.BARK
	sinter_mat.set_shader_parameter("srgb_vcol", false)
	var sa := _tex(lib_dir + "stone.geyserite/albedo.jpg", "albedo")
	var sn := _tex(lib_dir + "stone.geyserite/normal.jpg", "normal")
	var sr := _tex(lib_dir + "stone.geyserite/roughness.png", "data")
	if sa != null:
		sinter_mat.set_shader_parameter("albedo_tex", sa); sinter_mat.set_shader_parameter("has_tex", true); sinter_mat.set_shader_parameter("desat_gain", 1.15)
	if sn != null:
		sinter_mat.set_shader_parameter("normal_tex", sn); sinter_mat.set_shader_parameter("has_normal", true); sinter_mat.set_shader_parameter("normal_scale", 1.22)
	if sr != null:
		sinter_mat.set_shader_parameter("rough_tex", sr); sinter_mat.set_shader_parameter("has_rough", true)

	if station_id in ["jungle", "floor"]:
		# 1. 3D Sculpted Algal Stromatolite Bioherms & Glowing Slime-Film Reefs along shores & damp hollows!
		var B_strom := RfAlienFlora._new_buf()
		var B_slime := RfAlienFlora._new_buf()
		var bio_sites: Array = shore_sites.duplicate()
		if bio_sites.size() < 18:
			for _k in (22 - bio_sites.size()):
				var sx := clampf(cx + float(rng.call("range_f", -175.0, 175.0)), bx.x + 18.0, bx.z - 18.0)
				var sz := clampf(cz + float(rng.call("range_f", -175.0, 175.0)), bx.y + 18.0, bx.w - 18.0)
				bio_sites.append(Vector3(sx, float(sampler.call("terrain_h", sx, sz)), sz))
		var n_bio := mini(32, bio_sites.size())
		for i in n_bio:
			var bp: Vector3 = bio_sites[i]
			var n_domes := 2 + (i % 3)
			for di in n_domes:
				var da := float(di) * 2.1 + float(i) * 0.7
				var dr := 0.0 if di == 0 else float(rng.call("range_f", 0.9, 1.9))
				var rad := float(rng.call("range_f", 0.75, 1.65)) * (1.0 if di == 0 else 0.68)
				var dp := Vector3(bp.x + cos(da) * dr, bp.y + rad * 0.18, bp.z + sin(da) * dr)
				RfAlienFlora._add_ellipsoid(B_strom, dp, Vector3(rad, rad * 0.46, rad),
					Color(0.58, 0.62, 0.24), Color(0.24, 0.30, 0.16), 12, 6, 1.0, 0.0, 9, 0.10)
				RfAlienFlora._add_ellipsoid(B_slime, dp + Vector3(0.0, rad * 0.12, 0.0), Vector3(rad * 1.04, rad * 0.16, rad * 1.04),
					Color(0.28, 0.96, 0.76), Color(0.56, 0.88, 0.28), 10, 5, 1.0, 0.0, 9, 0.10)
			stats["landforms_built"] = int(stats["landforms_built"]) + 1
		var m_st := RfAlienFlora._commit_mesh(B_strom, false)
		var m_sl := RfAlienFlora._commit_mesh(B_slime, false)
		if m_st != null:
			var mi_st := MeshInstance3D.new(); mi_st.name = "AlgalStromatolites"; mi_st.mesh = m_st; mi_st.material_override = sinter_mat
			_rf_root.add_child(mi_st)
		if m_sl != null and _flora_mats.has("biolum_gill"):
			var mi_sl := MeshInstance3D.new(); mi_sl.name = "LuminousSlimeFilms"; mi_sl.mesh = m_sl; mi_sl.material_override = _flora_mats["biolum_gill"]
			_rf_root.add_child(mi_sl)
			for i_sl: int in range(0, n_bio, 3):
				var bp_l: Vector3 = bio_sites[i_sl]
				_spawn_biolum_light(bp_l + Vector3(0.0, 1.35, 0.0), Color(0.24, 0.96, 0.76), 1.30, 14.0)

		# 2. Sultry Low Ground-Hugging Hyperjungle Steam FogVolumes + Glowing Bioluminescent Spore Motes & Steam Plumes!
		_spawn_fog_bank(Vector3(cx, cy + 5.5, cz), Vector3(440.0, 14.0, 440.0), 0.015,
			Color(0.58, 0.82, 0.66), Color(0.08, 0.26, 0.22))
		stats["atmos_volumes"] = int(stats["atmos_volumes"]) + 1
		_spawn_atmosphere_particles(Vector3(cx, cy + 7.5, cz), Vector3(175.0, 8.5, 175.0),
			520, 9.0, Vector3(0.08, 0.12, 0.08), Vector3(0.28, 0.35, 0.28),
			0.14, 0.36, Color(0.38, 1.0, 0.82, 0.88), 2.4, _mote_tex, "BiolumSporeMotesCyan")
		_spawn_atmosphere_particles(Vector3(cx, cy + 9.0, cz), Vector3(175.0, 9.5, 175.0),
			340, 10.5, Vector3(0.06, 0.10, 0.06), Vector3(0.24, 0.30, 0.24),
			0.16, 0.42, Color(0.76, 0.42, 1.0, 0.82), 2.1, _mote_tex, "BiolumSporeMotesViolet")
		_spawn_atmosphere_particles(Vector3(cx, cy + 2.8, cz), Vector3(165.0, 2.5, 165.0),
			140, 11.0, Vector3(0.20, 0.28, 0.15), Vector3(0.45, 0.65, 0.35),
			5.5, 12.5, Color(0.68, 0.86, 0.72, 0.16), 0.0, _puff_tex, "HyperjungleSteamWisps")

	elif station_id == "savannah":
		# 3D Fluted Xeno-Termite / Mineral Vent Spires & Stratified Kopje Rock Tors on the Abyssal Savanna!
		var B_spire := RfAlienFlora._new_buf()
		var B_tor := RfAlienFlora._new_buf()
		for i in 22:
			var sx := clampf(cx + float(rng.call("range_f", -185.0, 185.0)), bx.x + 22.0, bx.z - 22.0)
			var sz := clampf(cz + float(rng.call("range_f", -185.0, 185.0)), bx.y + 22.0, bx.w - 22.0)
			var gh := float(sampler.call("terrain_h", sx, sz))
			if gh < 0.5 or float(sampler.call("slope", sx, sz)) > 0.22:
				continue
			if i % 2 == 0:
				var sh := float(rng.call("range_f", 3.2, 6.8))
				var sr0 := sh * 0.22
				RfAlienFlora._add_tube(B_spire,
					[Vector3(sx, gh - 0.25, sz), Vector3(sx + 0.15, gh + sh * 0.45, sz), Vector3(sx - 0.1, gh + sh, sz + 0.1)],
					[sr0 * 1.4, sr0 * 0.82, sr0 * 0.18],
					[Color(0.48, 0.28, 0.18), Color(0.68, 0.42, 0.24), Color(0.82, 0.58, 0.34)],
					10, 2.0, 0.5, 1.0, 1.0, 0.0, 7, 0.16, true)
			else:
				var tr := float(rng.call("range_f", 2.2, 4.4))
				RfAlienFlora._add_ellipsoid(B_tor, Vector3(sx, gh + tr * 0.34, sz), Vector3(tr, tr * 0.58, tr * 0.82),
					Color(0.54, 0.42, 0.36), Color(0.32, 0.24, 0.22), 12, 7, 1.0, 0.0, 6, 0.11)
			stats["landforms_built"] = int(stats["landforms_built"]) + 1
		var ms := RfAlienFlora._commit_mesh(B_spire, false)
		var mt := RfAlienFlora._commit_mesh(B_tor, false)
		if ms != null:
			var mis := MeshInstance3D.new(); mis.name = "XenoTermiteSpires"; mis.mesh = ms; mis.material_override = sinter_mat
			_rf_root.add_child(mis)
		if mt != null:
			var mit := MeshInstance3D.new(); mit.name = "SavannahKopjeTors"; mit.mesh = mt; mit.material_override = rock_mat
			_rf_root.add_child(mit)

	else:
		# TEMPERATE CLOUD-FOREST SKY-ISLAND (`highland`, `plateau`):
		# 1. 3D Moss-Cushioned Stratified Horst Crags & Boulders
		var B_crag := RfAlienFlora._new_buf()
		var B_cap_moss := RfAlienFlora._new_buf()
		for i in 26:
			var rx := clampf(cx + float(rng.call("range_f", -185.0, 185.0)), bx.x + 20.0, bx.z - 20.0)
			var rz := clampf(cz + float(rng.call("range_f", -185.0, 185.0)), bx.y + 20.0, bx.w - 20.0)
			var gh := float(sampler.call("terrain_h", rx, rz))
			var cr := float(rng.call("range_f", 1.8, 4.2))
			var ch_h := cr * float(rng.call("range_f", 0.55, 0.95))
			RfAlienFlora._add_ellipsoid(B_crag, Vector3(rx, gh + ch_h * 0.38, rz), Vector3(cr, ch_h, cr * 0.78),
				Color(0.36, 0.38, 0.40), Color(0.20, 0.20, 0.22), 12, 7, 1.0, 0.0, 7, 0.12)
			RfAlienFlora._add_ellipsoid(B_cap_moss, Vector3(rx, gh + ch_h * 0.88, rz), Vector3(cr * 0.84, ch_h * 0.28, cr * 0.66),
				Color(0.36, 0.58, 0.32), Color(0.22, 0.38, 0.22), 10, 5, 1.0, 0.0, 6, 0.10)
			stats["landforms_built"] = int(stats["landforms_built"]) + 1
		var mc := RfAlienFlora._commit_mesh(B_crag, false)
		var mm := RfAlienFlora._commit_mesh(B_cap_moss, false)
		if mc != null:
			var mic := MeshInstance3D.new(); mic.name = "HorstSkyIslandCrags"; mic.mesh = mc; mic.material_override = rock_mat
			_rf_root.add_child(mic)
		if mm != null and _flora_mats.has("cloud_moss_cushion"):
			var mim := MeshInstance3D.new(); mim.name = "HorstCragMossCaps"; mim.mesh = mm; mim.material_override = _flora_mats["cloud_moss_cushion"]
			_rf_root.add_child(mim)

		# 2. Layered Mid-Canopy Orographic Cloud-Forest FogVolumes & Drifting Silver Cloud Ribbons!
		var n_bands := 4 if station_id == "highland" else 3
		for bi in n_bands:
			var bx_off := float(bi - 1) * 75.0
			var bz_off := float((bi % 2) * 2 - 1) * 55.0
			var bg_y := float(sampler.call("terrain_h", cx + bx_off, cz + bz_off))
			_spawn_fog_bank(Vector3(cx + bx_off, bg_y + 11.0 + float(bi) * 4.0, cz + bz_off),
				Vector3(360.0, 18.0, 240.0), 0.022 if station_id == "highland" else 0.013,
				Color(0.88, 0.94, 0.96), Color(0.16, 0.22, 0.26))
			stats["atmos_volumes"] = int(stats["atmos_volumes"]) + 1

		_spawn_atmosphere_particles(Vector3(cx, cy + 9.5, cz), Vector3(180.0, 11.0, 180.0),
			220, 13.0, Vector3(0.65, 0.05, 0.25), Vector3(1.45, 0.18, 0.55),
			9.0, 20.0, Color(0.88, 0.94, 0.96, 0.22 if station_id == "highland" else 0.15),
			0.0, _puff_tex, "OrographicCloudRibbons")


# ==============================================================================
# 5. 5-STAGE SEGREGATED ALIEN HYPERJUNGLE vs. CLOUD-ISLAND FLORA PLACEMENT
# ==============================================================================

static func _append_inst(buf: PackedFloat32Array, up_nrm: Vector3, yaw: float, scale_v: float, pos: Vector3) -> void:
	var up := up_nrm.normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = Vector3.RIGHT if right.length_squared() < 1e-5 else right.normalized()
	fwd = right.cross(up).normalized()
	var bx := right * scale_v
	var by := up * scale_v
	var bz := fwd * scale_v
	buf.append_array(PackedFloat32Array([
		bx.x, by.x, bz.x, pos.x,
		bx.y, by.y, bz.y, pos.y,
		bx.z, by.z, bz.z, pos.z,
	]))


func _emit_proto_multimeshes(inst_by_proto: Dictionary) -> void:
	for pkey: String in inst_by_proto.keys():
		var buf: PackedFloat32Array = inst_by_proto[pkey]
		var n_inst := int(buf.size() / 12)
		if n_inst <= 0 or not _flora_protos.has(pkey):
			continue
		var prec: Dictionary = _flora_protos[pkey]
		var sp_name := str(prec.get("species", "rift_flora"))
		var guild_s := str(prec.get("guild", "floor"))
		var stg_s := str(prec.get("stage", "cluster"))
		var parts: Array = prec.get("parts", [])
		for pi in parts.size():
			var pt: Dictionary = parts[pi]
			var mesh := pt.get("mesh") as Mesh
			if mesh == null:
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = false
			mm.use_custom_data = false
			mm.mesh = mesh
			mm.instance_count = n_inst
			mm.buffer = buf
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "Rf_%s_%s_p%d" % [sp_name, stg_s, pi]
			mmi.multimesh = mm
			if pt.get("material") is Material:
				mmi.material_override = pt["material"]
			mmi.set_meta("krator", {
				"id": "rift_alien/" + sp_name,
				"name": sp_name.replace("_", " ").capitalize(),
				"label": "%s (%s · %s guild)" % [sp_name.replace("_", " ").capitalize(), stg_s, guild_s],
				"kit": "rift_alien",
				"role": "flora:" + guild_s,
				"stage": stg_s,
			})
			_rf_root.add_child(mmi)


func _populate_rift_flora(station_id: String, sampler: RefCounted, _shore_sites: Array, stats: Dictionary) -> Array:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var is_cloud := is_cloud_island_station(station_id)
	var inst_by_proto := {}
	var hero_anchors: Array = []
	var stg_counts: Dictionary = stats["stages"]

	var hero_ov := curated_hero_override(station_id, sampler)
	var hero_eye: Vector3 = hero_ov.get("eye", Vector3(1e9, 1e9, 1e9))
	var hero_tgt: Vector3 = hero_ov.get("target", hero_eye)
	var hero_dir_xz := Vector2(hero_tgt.x - hero_eye.x, hero_tgt.z - hero_eye.z)
	if hero_dir_xz.length_squared() > 1e-3:
		hero_dir_xz = hero_dir_xz.normalized()

	# Strict barometric guild selection: zero hot-floor species on sky-islands, zero sky-island species on the hot floor!
	var tree_pool: Array
	var ug_pool: Array
	var grid_step := 18.0
	var p_tree := 0.58
	if station_id in ["jungle", "floor"]:
		tree_pool = ["lacecap_pagoda", "abyssal_frill_column", "maw_trumpet_colony", "reef_chimney_coral"]
		ug_pool = ["rf_thornwhip_aroid", "rf_slime_spore_mat"]
		grid_step = 17.0
		p_tree = 0.64
	elif station_id == "savannah":
		# Open dry savanna pediment (`PLAN-STATIONS.md` L136): stunted barrel-frill morphs + blade-pear rosettes (zero wet-jungle maw-trumpets!)
		tree_pool = ["abyssal_frill_column"]
		ug_pool = ["rf_blade_pear", "rf_slime_spore_mat"]
		grid_step = 29.0
		p_tree = 0.36
	elif station_id == "highland":
		tree_pool = ["cloud_beard_lantern", "mantle_hood_palm", "glass_comb_frill", "horst_table_pine"]
		ug_pool = ["rf_cloud_mist_fern", "rf_crown_barrel"]
		grid_step = 16.5
		p_tree = 0.66
	else: # `plateau` (Cube's Plateau — East Horst Island!)
		tree_pool = ["horst_table_pine", "mantle_hood_palm", "cloud_beard_lantern", "glass_comb_frill"]
		ug_pool = ["rf_crown_barrel", "rf_cloud_mist_fern"]
		grid_step = 19.0
		p_tree = 0.56

	# 1. Architectural 5-Stage Trees (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`)
	var i0 := int(floor((bx.x + 14.0) / grid_step))
	var i1 := int(ceil((bx.z - 14.0) / grid_step))
	var j0 := int(floor((bx.y + 14.0) / grid_step))
	var j1 := int(ceil((bx.w - 14.0) / grid_step))
	var idx_seq := 0
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 401) - 0.5) * 0.82) * grid_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 439) - 0.5) * 0.82) * grid_step
			if wx < bx.x + 12.0 or wx > bx.z - 12.0 or wz < bx.y + 12.0 or wz > bx.w - 12.0:
				continue
			# Keep an unobstructed 12 m breathing pocket right around the curated hero lens
			var rel_cam := Vector2(wx - hero_eye.x, wz - hero_eye.z)
			if rel_cam.length() < 12.0:
				continue
			var along_cam := rel_cam.dot(hero_dir_xz)
			if along_cam > 0.0 and along_cam < 24.0 and absf(rel_cam.cross(hero_dir_xz)) < 6.8:
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.12 or (not is_cloud and gh < 0.22):
				continue
			var sl := float(sampler.call("slope", wx, wz))
			if sl > 0.34:
				continue
			var patch := SamplerScript.vnoise2(wx * 0.024, wz * 0.024, 467)
			if SamplerScript.hash01(i, j, 499) > p_tree * (0.65 + 0.65 * patch):
				continue

			var moist := float(sampler.call("shore_moisture", wx, wz))
			var sp_pick := str(tree_pool[int(SamplerScript.hash01(i, j, 521) * float(tree_pool.size())) % tree_pool.size()])
			if station_id in ["jungle", "floor"] and moist > 0.38 and SamplerScript.hash01(i, j, 541) < 0.62:
				sp_pick = "reef_chimney_coral" if SamplerScript.hash01(i, j, 547) < 0.55 else "maw_trumpet_colony"
			elif is_cloud and sl > 0.20 and SamplerScript.hash01(i, j, 557) < 0.60:
				sp_pick = "glass_comb_frill" if station_id == "highland" else "horst_table_pine"

			# Guarantee all 5 architectural growth stages are richly represented!
			var r_stg := SamplerScript.hash01(i, j, 577)
			var stg := "mature"
			if idx_seq < 5:
				stg = RfAlienFlora.STAGES[idx_seq]
			elif station_id in ["savannah", "plateau"]:
				if r_stg < 0.18: stg = "seedling"
				elif r_stg < 0.38: stg = "sapling"
				elif r_stg < 0.60: stg = "juvenile"
				elif r_stg < 0.84: stg = "mature"
				else: stg = "veteran"
			else:
				if r_stg < 0.12: stg = "seedling"
				elif r_stg < 0.26: stg = "sapling"
				elif r_stg < 0.48: stg = "juvenile"
				elif r_stg < 0.78: stg = "mature"
				else: stg = "veteran"
			idx_seq += 1

			var d_ctr := Vector2(wx - cx, wz - cz).length()
			var use_hero := d_ctr < 165.0
			var pkey := RfAlienFlora.pick_stage_key(_flora_by_species, sp_pick, stg, use_hero, SamplerScript.hash01(i, j, 601))
			if pkey == "":
				continue
			if not inst_by_proto.has(pkey):
				inst_by_proto[pkey] = PackedFloat32Array()
			var nrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.0)
			nrm = Vector3(nrm.x * 0.22, 1.0, nrm.z * 0.22).normalized()
			var sc := lerpf(0.86, 1.18, SamplerScript.hash01(i, j, 619))
			if station_id == "savannah":
				sc *= 0.54
			_append_inst(inst_by_proto[pkey], nrm, SamplerScript.hash01(i, j, 641) * TAU, sc, Vector3(wx, gh - 0.08, wz))

			stg_counts[stg] = int(stg_counts[stg]) + 1
			stats["alien_trees"] = int(stats["alien_trees"]) + 1
			if sp_pick in RfAlienFlora.CLOUD_TREE_SPECIES:
				stats["cloud_trees"] = int(stats["cloud_trees"]) + 1
			else:
				stats["floor_trees"] = int(stats["floor_trees"]) + 1

			if stg in ["mature", "veteran"] and sp_pick in ["lacecap_pagoda", "abyssal_frill_column", "cloud_beard_lantern"] and hero_anchors.size() < 18:
				hero_anchors.append(Vector3(wx, gh, wz))

			# Spawn Forward+ clustered OmniLight3Ds under glowing Rift gill-canopies & lantern pods so they illuminate trunks, roots & ground!
			if stg in ["juvenile", "mature", "veteran"] and sp_pick in ["lacecap_pagoda", "abyssal_frill_column", "maw_trumpet_colony", "reef_chimney_coral", "cloud_beard_lantern"] and _biolum_lights.size() < 96:
				var near_other := false
				var cand_p := Vector3(wx, gh + 4.4 * sc, wz)
				for ex_ol: OmniLight3D in _biolum_lights:
					if ex_ol.position.distance_squared_to(cand_p) < 16.5 * 16.5:
						near_other = true
						break
				if not near_other:
					if sp_pick == "cloud_beard_lantern":
						_spawn_biolum_light(Vector3(wx, gh + 4.6 * sc, wz), Color(1.0, 0.70, 0.28), 1.85, 22.0)
					else:
						var gill_c := Color(0.20, 0.96, 0.78) if sp_pick != "maw_trumpet_colony" else Color(0.32, 0.92, 0.88)
						_spawn_biolum_light(Vector3(wx, gh + 5.0 * sc, wz), gill_c, 2.15, 24.0)
						if stg in ["mature", "veteran"] and sp_pick == "lacecap_pagoda":
							_spawn_biolum_light(Vector3(wx, gh + 1.9 * sc, wz), gill_c, 1.35, 15.0)

	# 2. Multi-Phase Understory & Crest/Savanna Micro-Habitat Clusters
	var u_step := 9.5 if station_id != "savannah" else 13.5
	var ui0 := int(floor((bx.x + 12.0) / u_step))
	var ui1 := int(ceil((bx.z - 12.0) / u_step))
	var uj0 := int(floor((bx.y + 12.0) / u_step))
	var uj1 := int(ceil((bx.w - 12.0) / u_step))
	for j in range(uj0, uj1 + 1):
		for i in range(ui0, ui1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 701) - 0.5) * 0.86) * u_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 733) - 0.5) * 0.86) * u_step
			if wx < bx.x + 10.0 or wx > bx.z - 10.0 or wz < bx.y + 10.0 or wz > bx.w - 10.0:
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.08 or (not is_cloud and gh < 0.18):
				continue
			if float(sampler.call("slope", wx, wz)) > 0.36:
				continue
			if SamplerScript.hash01(i, j, 761) > (0.44 if station_id != "savannah" else 0.36):
				continue
			var u_sp := str(ug_pool[int(SamplerScript.hash01(i, j, 787) * float(ug_pool.size())) % ug_pool.size()])
			if is_cloud:
				# Crown-barrels & night-rosettes love higher ridges & exposed rims; mist-ferns love damp lower benches!
				var hi_bias := smoothstep(215.0, 275.0, gh) if station_id == "highland" else SamplerScript.vnoise2(wx * 0.03, wz * 0.03, 797)
				u_sp = "rf_crown_barrel" if SamplerScript.hash01(i, j, 809) < (0.28 + 0.52 * hi_bias) else "rf_cloud_mist_fern"
			var ukey := RfAlienFlora.pick_stage_key(_flora_by_species, u_sp, "", true, SamplerScript.hash01(i, j, 823))
			if ukey == "":
				continue
			if not inst_by_proto.has(ukey):
				inst_by_proto[ukey] = PackedFloat32Array()
			var nrm2: Vector3 = sampler.call("terrain_normal", wx, wz, 1.5)
			nrm2 = Vector3(nrm2.x * 0.35, 1.0, nrm2.z * 0.35).normalized()
			var sc2 := lerpf(0.82, 1.28, SamplerScript.hash01(i, j, 853))
			_append_inst(inst_by_proto[ukey], nrm2, SamplerScript.hash01(i, j, 877) * TAU, sc2, Vector3(wx, gh - 0.04, wz))
			stats["alien_clusters"] = int(stats["alien_clusters"]) + 1

	_emit_proto_multimeshes(inst_by_proto)
	return hero_anchors
