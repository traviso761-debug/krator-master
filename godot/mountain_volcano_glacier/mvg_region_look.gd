extends Node3D
## COMBINED MOUNTAINOUS / VOLCANIC / GLACIER REGION PASS (`godot/mountain_volcano_glacier/mvg_region_look.gd`).
## Upgrades all 14 walkable stations across `godthrone` (6), `copperglacier` (4), and `firebliss` (4) onto their
## hydrated 1K PBR Material Library textures (`biomes/*/materials.json`), builds grounded 3D glaciovolcanic rock &
## ice landmarks (`mvg_glaciovolcanic.gdshader`), enforces barometric thin-air to hydrothermal atmospheres coupled
## strictly to `KratorSky`'s live linear horizon (zero daytime haze washout, zero nighttime silhouette glow), and
## stays 100% compatible with open-world `KField` / `WorldStreamer` deployment (`godot/BIOME_OPENWORLD_HANDOFF.md`).

const RfGeo := preload("res://rift/rf_alien_flora.gd")
const RrLook := preload("res://riftrim/rr_station_look.gd")
const MvgShader := preload("res://shaders/mvg_glaciovolcanic.gdshader")
const MvgFaunaScript := preload("res://mountain_volcano_glacier/mvg_fauna.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")
const KRand := preload("res://tests/rand/krand.gd")

const SUPPORTED_BIOMES := ["godthrone", "copperglacier", "firebliss"]

var _tex_cache := {}
var _mvg_root: Node3D = null
var _puff_tex: ImageTexture = null
var _fauna = null
var _fb_lplant_protos := {}
var _fb_lplant_sig := ""
var _active_sampler: RefCounted = null
var _active_biome := ""
var _active_station := ""
var last_stats := {}


func _ready() -> void:
	_mvg_root = Node3D.new()
	_mvg_root.name = "MvgRegionPunchUpPass"
	add_child(_mvg_root)
	_fauna = MvgFaunaScript.new()
	set_process(true)


func clear_pass() -> void:
	_active_biome = ""
	_active_station = ""
	_active_sampler = null
	if _fauna != null:
		_fauna.clear_all()
	if _mvg_root != null:
		for ch: Node in _mvg_root.get_children():
			_mvg_root.remove_child(ch)
			ch.free()
		_mvg_root.visible = false
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var env := (sky_v as Object).get("env") as Environment
			env.volumetric_fog_enabled = false
			env.fog_aerial_perspective = 0.0
			env.fog_light_energy = 0.85


func _process(delta: float) -> void:
	if _mvg_root == null or not _mvg_root.visible or _active_biome == "":
		return
	if _fauna != null:
		_fauna.step_all(delta, _active_sampler)
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 15.0
			var night_k := maxf(smoothstep(17.4, 20.4, hr), 1.0 - smoothstep(4.6, 7.3, hr))
			_sync_mvg_env(sky_v as Object, (sky_v as Object).get("env") as Environment, _active_biome, _active_station, night_k)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	if not FileAccess.file_exists(abs_path):
		return null
	return RfGeo._tex(abs_path, role, _tex_cache)


func apply_station(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted, _cam: Camera3D) -> Dictionary:
	clear_pass()
	if not (biome_id in SUPPORTED_BIOMES) or world_root == null or sampler == null:
		return {}
	if _puff_tex == null:
		_puff_tex = _build_radial_alpha_texture(64, 2.2)

	_active_biome = biome_id
	_active_station = station_id
	_active_sampler = sampler
	_mvg_root.visible = true

	var lib_dir := _repo_root() + "/core/materials/library/"
	var stats := {
		"biome": biome_id,
		"station": station_id,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"water_surfaces": 0,
		"landmarks_built": 0,
		"steam_plumes": 0,
		"fauna_total": 0,
		"fauna_species": 0,
	}

	_dress_buckets_and_items(biome_id, station_id, world_root, lib_dir, stats)
	_build_region_landmarks(biome_id, station_id, world_root, sampler, lib_dir, stats)
	if biome_id == "firebliss":
		var lp_fb := KLPlantSwap.wanted("fb")
		if not lp_fb.is_empty():
			var h_fb := curated_hero_override(biome_id, station_id, sampler)
			_populate_firebliss_lplant(station_id, sampler, lp_fb, h_fb, stats)
	if _fauna == null:
		_fauna = MvgFaunaScript.new()
	if biome_id in ["copperglacier", "firebliss"]:
		var hero_ov := curated_hero_override(biome_id, station_id, sampler)
		_fauna.populate_station(_mvg_root, biome_id, station_id, sampler, hero_ov, _cam, lib_dir, Callable(self, "_tex"), stats)

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 15.0
			var nk := maxf(smoothstep(17.4, 20.4, hr), 1.0 - smoothstep(4.6, 7.3, hr))
			_sync_mvg_env(sky_v as Object, (sky_v as Object).get("env") as Environment, biome_id, station_id, nk)

	last_stats = stats
	return stats


# ==============================================================================
# 1. CURATED UNOBSTRUCTED HERO VIEWS & SCENIC POIS ACROSS ALL 14 MVG STATIONS
# ==============================================================================

static func curated_hero_override(biome_id: String, station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	if biome_id == "godthrone":
		match station_id:
			"summit":
				# Overlooking the 21.2 km Summit Vent Spatter Rampart & Apollo-17 Orange Glass-Bead Halo toward the far crater wall & ringed giant!
				var ex := -15642.0; var ez := 15468.0
				var tx := -15592.0; var tz := 15362.0
				var eg := float(sampler.call("terrain_h", ex, ez))
				var tg := float(sampler.call("terrain_h", tx, tz))
				return {"eye": Vector3(ex, eg + 5.6, ez), "target": Vector3(tx, tg + 6.2, tz)}
			"blood":
				# Facing the 3D Rust-Stained Glacier Ice Cliff, Animated Crimson Bloodfalls Waterfall, Steaming Red Plunge Pool & Rust Terraces!
				var ex_b := 8062.0; var ez_b := 7366.0
				var tx_b := 8040.0; var tz_b := 7296.0
				var eg_b := float(sampler.call("terrain_h", ex_b, ez_b))
				var tg_b := float(sampler.call("terrain_h", tx_b, tz_b))
				return {"eye": Vector3(ex_b, eg_b + 4.8, ez_b), "target": Vector3(tx_b, tg_b + 11.5, tz_b)}
			"rim":
				# Outer Wall Polychrome Megabreccia Overturned-Flap Blocks & Faceted Ventifact Crest (`10,900 m`, `0.41 atm`)!
				var ex_r := -265.0; var ez_r := -1455.0
				var tx_r := -175.0; var tz_r := -1330.0
				var eg_r := float(sampler.call("terrain_h", ex_r, ez_r))
				var tg_r := float(sampler.call("terrain_h", tx_r, tz_r))
				return {"eye": Vector3(ex_r, eg_r + 4.4, ez_r), "target": Vector3(tx_r, tg_r + 4.2, tz_r)}
			"flank":
				# 11.1 km Airless Ilmenite-Basalt Lava Rille, Rope-Pahoehoe Levees & Golden Pele's-Hair Hollows beneath Esper's ringed giant!
				var ex_f := -812.0; var ez_f := 936.0
				var tx_f := -668.0; var tz_f := 1012.0
				var eg_f := float(sampler.call("terrain_h", ex_f, ez_f))
				var tg_f := float(sampler.call("terrain_h", tx_f, tz_f))
				return {"eye": Vector3(ex_f, eg_f + 4.8, ez_f), "target": Vector3(tx_f, tg_f + 7.5, tz_f)}
			"gills":
				# Dramatic upward framing of the 8 Ferromanganese Red Gill Breath-Pipe Chimneys, Rust Collars & Warm Condensation Plumes!
				var ex_g := 76.0; var ez_g := -248.0
				var tx_g := 34.0; var tz_g := -295.0
				var eg_g := float(sampler.call("terrain_h", ex_g, ez_g))
				var tg_g := float(sampler.call("terrain_h", tx_g, tz_g))
				return {"eye": Vector3(ex_g, eg_g + 3.6, ez_g), "target": Vector3(tx_g, tg_g + 16.5, tz_g)}
			"tube":
				# Perched right above the Collapsed Columnar Ilmenite Skylight Pit looking down into the explorer-lit Lava-Tube Vault & across the 12.2 km Shield!
				var ex_t := cx - 10.0; var ez_t := cz + 11.0
				var tx_t := cx + 6.0; var tz_t := cz - 14.0
				var eg_t := float(sampler.call("terrain_h", ex_t, ez_t))
				var tg_t := float(sampler.call("terrain_h", tx_t, tz_t))
				return {"eye": Vector3(ex_t, eg_t + 8.8, ez_t), "target": Vector3(tx_t, tg_t - 1.2, tz_t)}

	elif biome_id == "copperglacier":
		match station_id:
			"azurite":
				# Dry Copper-Skarn Gravel Shore beside Polished Malachite & Azurite Mineral Ribs overlooking the Milky-Turquoise Tarn & Ringed Giant!
				var ex_a := -2052.0; var ez_a := 652.0
				var tx_a := -2165.0; var tz_a := 688.0
				var eg_a := maxf(float(sampler.call("terrain_h", ex_a, ez_a)), float(sampler.call("water_h", ex_a, ez_a)))
				var tg_a := maxf(float(sampler.call("terrain_h", tx_a, tz_a)), float(sampler.call("water_h", tx_a, tz_a)))
				return {"eye": Vector3(ex_a, eg_a + 3.6, ez_a), "target": Vector3(tx_a, tg_a + 4.5, tz_a)}
			"snout":
				# Proglacial Outwash Bar looking straight into the Snow-Corniced Verdigris Blue-Ice Glacier Valley Tongue & Scalloped Subglacial Ice-Cave Portal!
				var ex_s := 1606.0; var ez_s := -110.0
				var tx_s := 1662.0; var tz_s := -68.0
				var eg_s := float(sampler.call("terrain_h", ex_s, ez_s))
				var tg_s := float(sampler.call("terrain_h", tx_s, tz_s))
				return {"eye": Vector3(ex_s, eg_s + 3.8, ez_s), "target": Vector3(tx_s, tg_s + 6.4, tz_s)}
			"pass":
				# 3,720 m Glaciated Cu-Skarn Trough: Hanging Verdigris Serac Cornices, Malachite/Azurite/Gossan Ore Ribs & Copperflowers!
				var ex_p := -706.0; var ez_p := 348.0
				var tx_p := -632.0; var tz_p := 412.0
				var eg_p := float(sampler.call("terrain_h", ex_p, ez_p))
				var tg_p := float(sampler.call("terrain_h", tx_p, tz_p))
				return {"eye": Vector3(ex_p, eg_p + 4.4, ez_p), "target": Vector3(tx_p, tg_p + 5.8, tz_p)}
			"icefield":
				# 6,450 m High Accumulation Icefield: Banded-Gneiss Nunatak Crags, Transverse Blue-Ice Crevasse Seracs & Rose Snow-Algae Drifts!
				var ex_i := 1986.0; var ez_i := -1008.0
				var tx_i := 2064.0; var tz_i := -936.0
				var eg_i := float(sampler.call("terrain_h", ex_i, ez_i))
				var tg_i := float(sampler.call("terrain_h", tx_i, tz_i))
				return {"eye": Vector3(ex_i, eg_i + 4.8, ez_i), "target": Vector3(tx_i, tg_i + 7.4, tz_i)}

	elif biome_id == "firebliss":
		match station_id:
			"vale":
				# Kimr Hide-Shelter Camp & Steaming Sinter Bench framed in front of the Vitreous Conchoidal `obsidian-pancake` Lava-Dome Coulee Wall!
				var ex_v := -1184.0; var ez_v := -1304.0
				var tx_v := -1138.0; var tz_v := -1374.0
				var eg_v := float(sampler.call("terrain_h", ex_v, ez_v))
				var tg_v := float(sampler.call("terrain_h", tx_v, tz_v))
				return {"eye": Vector3(ex_v, eg_v + 5.2, ez_v), "target": Vector3(tx_v, tg_v + 6.4, tz_v)}
			"mons":
				# 5,485 m Firebliss Mons Glaciated Volcanic Crater: Fumarolic Blue-Ice Melt Cave, Vitreous Obsidian Spines & Steaming Acid Hot Spring!
				var ex_m := 416.0; var ez_m := 1256.0
				var tx_m := 456.0; var tz_m := 1196.0
				var eg_m := float(sampler.call("terrain_h", ex_m, ez_m))
				var tg_m := float(sampler.call("terrain_h", tx_m, tz_m))
				return {"eye": Vector3(ex_m, eg_m + 5.0, ez_m), "target": Vector3(tx_m, tg_m + 5.2, tz_m)}
			"glen":
				# Solfatara Glen Acid Field: Steaming Milky-Jade Acid Pools, Canary-Yellow Sulfur Chimneys & Orange Thermophile Aprons!
				var ex_gl := -1148.0; var ez_gl := 994.0
				var tx_gl := -1214.0; var tz_gl := 912.0
				var eg_gl := float(sampler.call("terrain_h", ex_gl, ez_gl))
				var tg_gl := float(sampler.call("terrain_h", tx_gl, tz_gl))
				return {"eye": Vector3(ex_gl, eg_gl + 4.4, ez_gl), "target": Vector3(tx_gl, tg_gl + 2.6, tz_gl)}
			"east":
				# East Bliss Weyt Warra Gorge & Kimr Hunting Camp: Flow-Banded Basalt Buttresses, Aurochs-Horn Cairn & Steaming Sinter Seeps!
				var ex_e := 1166.0; var ez_e := 1102.0
				var tx_e := 1146.0; var tz_e := 1166.0
				var eg_e := float(sampler.call("terrain_h", ex_e, ez_e))
				var tg_e := float(sampler.call("terrain_h", tx_e, tz_e))
				return {"eye": Vector3(ex_e, eg_e + 5.2, ez_e), "target": Vector3(tx_e, tg_e + 4.8, tz_e)}
	return {}


static func extra_station_pois(biome_id: String, station_id: String, sampler: RefCounted) -> Array:
	var out: Array = []
	if sampler == null:
		return out
	var ov := curated_hero_override(biome_id, station_id, sampler)
	if ov.has("eye") and ov.has("target"):
		out.append({
			"label": "%s — Glaciovolcanic Landmark Hero View" % station_id.capitalize(),
			"eye": ov["eye"],
			"target": ov["target"],
		})
	return out


# ==============================================================================
# 2. 1K PBR DRESSING OF EXPORTED BUCKETS & ITEMS
# ==============================================================================

## A STONE KEEPS ITS OWN COLOUR (2026-12-27). shaders/bark.gdshader's `desat_gain` is no amount of fading: over 0 it turns the picture grey
## and multiplies it by that number. The small numbers here (.08 for malachite, azurite, sulphur and the thermal mats, .10 for the snow
## algae, .20 for the snow) were meant as "take a little of the colour out", and drew the green and blue ribs, the yellow and orange
## aprons and the snow in near-black grey, down to half a per cent of the light. A picture asked for under .5 is drawn in its own
## colours. --old-station-stone: as before
static var _own_colour := not OS.get_cmdline_user_args().has("--old-station-stone")

func _make_pbr_bark(lib_dir: String, folder: String, desat := 0.85, r_lift := 0.12, n_scale := 1.24,
		irid := false, ir_a := Vector3.ONE, ir_b := Vector3.ONE) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = KratorBiome.BARK
	sm.set_shader_parameter("srgb_vcol", false)
	sm.set_shader_parameter("desat_gain", 0.0 if _own_colour and desat < 0.5 else desat)
	sm.set_shader_parameter("dream_k", 0.0)
	if irid:
		sm.set_shader_parameter("mode", 1)
		sm.set_shader_parameter("irid_a", ir_a)
		sm.set_shader_parameter("irid_b", ir_b)
	var at := _tex(lib_dir + folder + "/albedo.jpg", "albedo")
	if at == null:
		at = _tex(lib_dir + folder + "/albedo.png", "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
	var nt := _tex(lib_dir + folder + "/normal.jpg", "normal")
	if nt == null:
		nt = _tex(lib_dir + folder + "/normal.png", "normal")
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", n_scale)
	var rt := _tex(lib_dir + folder + "/roughness.png", "data")
	if rt == null:
		rt = _tex(lib_dir + folder + "/roughness.jpg", "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", r_lift)
	return sm


func _make_mvg_surf_mat(mode_i: int, min_i: int, lib_dir: String, folder_a: String, folder_b := "", flow := Vector2(0.0, 1.0)) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = MvgShader
	sm.set_shader_parameter("surf_mode", mode_i)
	sm.set_shader_parameter("mineral_mode", min_i)
	sm.set_shader_parameter("flow_dir", flow)
	if folder_a != "":
		var ta := _tex(lib_dir + folder_a + "/albedo.jpg", "albedo")
		if ta != null:
			sm.set_shader_parameter("tex_a", ta)
			sm.set_shader_parameter("has_tex_a", true)
		var na := _tex(lib_dir + folder_a + "/normal.jpg", "normal")
		if na == null:
			na = _tex(lib_dir + folder_a + "/normal.png", "normal")
		if na != null:
			sm.set_shader_parameter("norm_a", na)
			sm.set_shader_parameter("has_norm_a", true)
	if folder_b != "":
		var tb := _tex(lib_dir + folder_b + "/albedo.jpg", "albedo")
		if tb != null:
			sm.set_shader_parameter("tex_b", tb)
			sm.set_shader_parameter("has_tex_b", true)
	return sm


func _dress_buckets_and_items(biome_id: String, station_id: String, world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
	var lp_fb_keys := KLPlantSwap.keys_for(KLPlantSwap.wanted("fb"), "fb.") if biome_id == "firebliss" else PackedStringArray()
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets != null:
		var b_cache := {}
		for ch: Node in buckets.get_children():
			var mi := ch as MeshInstance3D
			if mi == null or not mi.visible or mi.mesh == null or mi.mesh.get_surface_count() == 0:
				continue
			var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + mi.name).to_lower()
			if biome_id == "firebliss" and not lp_fb_keys.is_empty():
				if lp_fb_keys.has("blisspine") and (nm.contains("throne/bark1") or nm.contains("throne/far")):
					mi.visible = false
					continue
				if lp_fb_keys.has("kanuka") and nm.contains("geyser/bark0"):
					mi.visible = false
					continue
				if lp_fb_keys.has("silica_snag") and nm.contains("geyser/bark1"):
					mi.visible = false
					continue
			var folder := ""
			var desat := 0.85
			var irid := false
			var ir_a := Vector3.ONE
			var ir_b := Vector3.ONE
			if biome_id == "godthrone":
				if station_id == "tube":
					folder = "rock.columnar"; desat = 0.90
				elif station_id in ["gills", "gills-ladder"]:
					folder = "rock.lamina.pipe"; desat = 0.45; irid = false
				else:
					folder = "rock.basalt.titanium"; desat = 0.85
			elif nm.contains("coral"):
				folder = "organic.cap.gillcoral"; desat = 0.65
			elif nm.contains("geyser/bark"):
				folder = "stone.geyserite"; desat = 0.95
			elif nm.contains("throne/bark"):
				folder = "bark.juniper"; desat = 0.95
			if folder != "":
				if not b_cache.has(folder):
					b_cache[folder] = _make_pbr_bark(lib_dir, folder, desat, 0.10, 1.26, irid, ir_a, ir_b)
				mi.material_override = b_cache[folder]
				stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1

	var items := world_root.get_node_or_null("Items")
	if items != null:
		var i_cache := {}
		for ch2: Node in items.get_children():
			var mmi := ch2 as MultiMeshInstance3D
			if mmi == null or not mmi.visible or mmi.multimesh == null or mmi.multimesh.mesh == null:
				continue
			var meta2: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
			var nm2 := (str(meta2.get("id", "")) + " " + str(meta2.get("name", "")) + " " + mmi.name).to_lower()

			# Hide legacy un-textured `geyser/*` dandelion balls on Solfatara Glen (`firebliss/glen`)
			if station_id == "glen" and (nm2.contains("geyser/strap") or nm2.contains("geyser/small") or nm2.contains("geyser/comb")):
				mmi.visible = false
				continue
			if biome_id == "firebliss" and not lp_fb_keys.is_empty():
				if lp_fb_keys.has("blisspine") and (nm2.contains("throne/needle") or nm2.contains("throne/bark1") or nm2.contains("throne/far")):
					mmi.visible = false
					continue
				if lp_fb_keys.has("kanuka") and (nm2.contains("geyser/small") or nm2.contains("geyser/bark0")):
					mmi.visible = false
					continue
				if lp_fb_keys.has("silica_snag") and nm2.contains("geyser/bark1"):
					mmi.visible = false
					continue

			var orig := mmi.material_override
			if not (orig is ShaderMaterial):
				continue
			var orig_sm := orig as ShaderMaterial
			var folder_i := ""
			var desat_i := 0.80
			if orig_sm.shader == KratorBiome.BARK:
				if nm2.contains("malachite"):
					folder_i = "rock.malachite"; desat_i = 0.15
				elif nm2.contains("gossan") or nm2.contains("gcollar"):
					folder_i = "rock.gossan"; desat_i = 0.25
				elif nm2.contains("obsidian"):
					folder_i = "stone.obsidian.pancake_flaked"; desat_i = 0.35
				elif nm2.contains("pumice"):
					folder_i = "stone.pumice"; desat_i = 0.85
				elif nm2.contains("sulphur"):
					folder_i = "ground.sulphur"; desat_i = 0.15
				elif nm2.contains("scoria") or nm2.contains("bomb") or nm2.contains("splat"):
					folder_i = "ground.lava.crust"; desat_i = 0.65
				elif nm2.contains("ventifact") or (station_id == "rim" and nm2.contains("boulder")):
					folder_i = "rock.megabreccia"; desat_i = 0.45
				elif nm2.contains("shelter") or nm2.contains("hide"):
					folder_i = "cloth.hide.canopy"; desat_i = 0.60
				elif nm2.contains("pole") or nm2.contains("cache"):
					folder_i = "wood.silver"; desat_i = 0.80
				elif nm2.contains("horn"):
					folder_i = "bone.horn"; desat_i = 0.65
				elif nm2.contains("coraltip") or nm2.contains("cushion"):
					folder_i = "organic.cap.gillcoral"; desat_i = 0.55
				elif nm2.contains("boulder") or nm2.contains("stone") or nm2.contains("cairn") or nm2.contains("sign") or nm2.contains("hearthstone"):
					folder_i = "rock.gneiss.banded" if biome_id == "copperglacier" else ("rock.basalt.flowbanded" if biome_id == "firebliss" else "rock.basalt.titanium")
					desat_i = 0.75
			if folder_i != "":
				var ikey := folder_i + "|" + str(desat_i)
				if not i_cache.has(ikey):
					i_cache[ikey] = _make_pbr_bark(lib_dir, folder_i, desat_i, 0.12, 1.24)
				mmi.material_override = i_cache[ikey]
				stats["items_dressed"] = int(stats["items_dressed"]) + 1


# ==============================================================================
# 3. 3D GLACIOVOLCANIC LANDMARKS, ICE-CAVE PORTALS, BLOODFALLS & OBSIDIAN DOMES
# ==============================================================================

static func _recompute_smooth_normals_range(B: Dictionary, v_start: int, idx_start: int) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var IDX: PackedInt32Array = B["idx"]
	var v_end := V.size()
	if v_end <= v_start or IDX.size() <= idx_start:
		return
	var acc := PackedVector3Array()
	acc.resize(v_end - v_start)
	var n_tri := int((IDX.size() - idx_start) / 3)
	for t in n_tri:
		var o := idx_start + t * 3
		var i0 := IDX[o]
		var i1 := IDX[o + 1]
		var i2 := IDX[o + 2]
		var fn := (V[i2] - V[i0]).cross(V[i1] - V[i0])
		if i0 >= v_start:
			acc[i0 - v_start] += fn
		if i1 >= v_start:
			acc[i1 - v_start] += fn
		if i2 >= v_start:
			acc[i2 - v_start] += fn
	for vi in range(v_start, v_end):
		var s := acc[vi - v_start]
		if s.length_squared() > 1e-10:
			N[vi] = s.normalized()


static func _build_arched_ice_cave_wall(B_ice: Dictionary, B_bore: Dictionary, sampler: RefCounted,
		mouth_xz: Vector2, fwd_xz: Vector2, wall_half_w: float, wall_h: float,
		cave_hw: float, cave_h: float, cave_depth: float) -> void:
	# Builds an organic, valley-conforming snow-corniced glacier terminus tongue (`2 * wall_half_w` wide, tapering
	# naturally into lateral cirque/moraine slopes at `|u| -> 1` and rooted `-24 m` below the lowest forefield ground
	# so ZERO floating bottom edges or rectangular brick side-walls can ever appear!) with overhanging fractured
	# blue-ice serac buttresses and a spoon-scalloped arched meltwater cave portal at `mouth_xz`!
	var V: PackedVector3Array = B_ice["v"]
	var N: PackedVector3Array = B_ice["n"]
	var UV0: PackedVector2Array = B_ice["uv"]
	var C: PackedColorArray = B_ice["c"]
	var IDX: PackedInt32Array = B_ice["idx"]
	var rgt := Vector2(-fwd_xz.y, fwd_xz.x)
	var base_g := float(sampler.call("terrain_h", mouth_xz.x, mouth_xz.y))
	var front_g := minf(base_g, float(sampler.call("terrain_h", mouth_xz.x + fwd_xz.x * 26.0, mouth_xz.y + fwd_xz.y * 26.0)))

	var nu := 56
	var nv := 14
	var base_idx := V.size()
	var idx_start := IDX.size()
	var stride := nu + 1
	for j in range(nv + 1):
		var v := float(j) / float(nv) # 0 = deep buried plinth, 0.68 = overhanging cornice brow, 1.0 = rolled upper glacier firn sheet
		for i in range(nu + 1):
			var u := (float(i) / float(nu)) * 2.0 - 1.0 # -1 .. +1 across glacier front
			var abs_u := absf(u)
			# Smooth lateral taper so glacier tongue merges seamlessly into surrounding snow/cirque ground (never a brick!)
			var wing_taper := smoothstep(1.02, 0.34, abs_u)
			var local_h := wall_h * (0.12 + 0.88 * wing_taper)
			var lat := u * wall_half_w
			var wing_back := pow(abs_u, 1.85) * (wall_half_w * 0.42)
			var serac_rib := (2.8 * sin(u * 11.0 + 0.5) + 1.6 * cos(u * 21.0 - v * 3.1) + 1.1 * sin(u * 33.0 + v * 4.5)) * wing_taper
			# Overhanging snow-cornice brow at `v ~ 0.62..0.74` right above the cave portal!
			var cornice_bulge := exp(-pow((v - 0.66) / 0.11, 2.0)) * (2.4 + 1.6 * exp(-pow(u / 0.35, 2.0))) * wing_taper

			var arch_u := absf(lat) / maxf(cave_hw, 0.5)
			var arch_ceil := cave_h * sqrt(maxf(0.0, 1.0 - minf(arch_u, 1.0) * minf(arch_u, 1.0))) * (0.92 + 0.12 * cos(u * 29.0))
			var face_u := clampf((v - 0.14) / 0.54, 0.0, 1.0)
			var raw_y := lerpf(-1.5, local_h, face_u)
			var back_push := wing_back
			if j == 0:
				raw_y = -24.0
			elif v > 0.68:
				var dv := (v - 0.68) / 0.32
				raw_y = local_h + dv * (8.5 * wing_taper + 0.6) + 1.1 * sin(u * 8.5 + dv * 3.0) * wing_taper
				back_push = wing_back + dv * 46.0

			var fwd_off := serac_rib * (1.0 - smoothstep(0.68, 0.96, v)) + cornice_bulge - back_push
			var px0 := mouth_xz.x + rgt.x * lat + fwd_xz.x * fwd_off
			var pz0 := mouth_xz.y + rgt.y * lat + fwd_xz.y * fwd_off
			var gh := float(sampler.call("terrain_h", px0, pz0))
			var ref_g := lerpf(minf(gh, front_g), gh, smoothstep(0.68, 1.0, v))
			var py := (minf(gh, front_g) - 24.0) if j == 0 else (ref_g + raw_y)

			var recess := 0.0
			if cave_hw > 0.5 and arch_u < 1.28 and j >= 1 and raw_y < arch_ceil * 1.18:
				var in_arch := smoothstep(1.28, 0.0, arch_u) * smoothstep(arch_ceil * 1.18, arch_ceil * 0.35, raw_y)
				recess = in_arch * cave_depth
				var floor_g := float(sampler.call("terrain_h", px0 - fwd_xz.x * recess, pz0 - fwd_xz.y * recess))
				py = lerpf(py, maxf(floor_g - 0.35, front_g - 0.35) + maxf(0.0, raw_y) * 0.76, in_arch * 0.85)

			var px := px0 - fwd_xz.x * recess
			var pz := pz0 - fwd_xz.y * recess
			var shade := clampf(1.0 - recess / maxf(cave_depth * 0.88, 1.0), 0.05, 1.0)
			var arch_snow_guard := smoothstep(0.95, 1.45, maxf(arch_u, raw_y / maxf(cave_h * 1.15, 1.0))) if cave_hw > 0.5 else 1.0
			var snow_k := smoothstep(0.60, 0.82, v) * arch_snow_guard * (1.0 - clampf(recess * 0.35, 0.0, 1.0))
			var vc := Color(lerpf(0.46, 1.0, snow_k) * shade, lerpf(0.72, 1.0, snow_k) * shade, lerpf(0.84, 1.0, snow_k) * shade)
			V.append(Vector3(px, py, pz))
			N.append(Vector3(fwd_xz.x, 0.35, fwd_xz.y).normalized())
			UV0.append(Vector2((u + 1.0) * 7.0, v * 4.5))
			C.append(vc)

	var out_hint := Vector3(fwd_xz.x, 0.28, fwd_xz.y).normalized()
	for j in nv:
		for i in nu:
			var a0 := base_idx + j * stride + i
			var b0 := a0 + 1
			var c0 := a0 + stride
			var d0 := c0 + 1
			var n_hint := Vector3.UP if float(j) / float(nv) >= 0.72 else out_hint
			RfGeo._tri(B_ice, a0, c0, b0, n_hint)
			RfGeo._tri(B_ice, b0, c0, d0, n_hint)
	_recompute_smooth_normals_range(B_ice, base_idx, idx_start)

	# 2. Inner Scalloped Vault Arch Ribs + Deep Dark Subglacial Bore Shadow Cap
	if cave_hw > 0.5:
		for ri in 7:
			var ru := float(ri) / 6.0
			var rd := lerpf(1.4, cave_depth * 0.92, ru)
			var r_hw := cave_hw * lerpf(1.02, 0.54, ru)
			var r_hh := cave_h * lerpf(0.98, 0.56, ru)
			var bend_lat := sin(ru * 1.5) * (cave_hw * 0.24)
			var ring_pts := []
			var ring_rads := []
			var ring_cols := []
			var dk := lerpf(0.68, 0.07, ru)
			for ai in 13:
				var ang := lerpf(-0.15, PI + 0.15, float(ai) / 12.0)
				var lx := cos(ang) * r_hw + bend_lat
				var ly := sin(ang) * r_hh
				var rpx := mouth_xz.x + rgt.x * lx - fwd_xz.x * rd
				var rpz := mouth_xz.y + rgt.y * lx - fwd_xz.y * rd
				ring_pts.append(Vector3(rpx, front_g + ly, rpz))
				ring_rads.append(lerpf(1.25, 0.78, sin(ang)))
				ring_cols.append(Color(0.38 * dk, 0.70 * dk, 0.90 * dk))
			RfGeo._add_tube(B_ice, ring_pts, ring_rads, ring_cols, 8, 1.2, 0.8, 1.0, 1.0, float(ri))

		var bore_p := mouth_xz - fwd_xz * (cave_depth * 0.86) + rgt * (cave_hw * 0.20)
		RfGeo._add_ellipsoid(B_bore, Vector3(bore_p.x, front_g + cave_h * 0.32, bore_p.y),
			Vector3(cave_hw * 0.82, cave_h * 0.70, cave_hw * 0.82), Color(0.01, 0.02, 0.04), Color(0.01, 0.02, 0.03), 10, 6)


static func _append_glacier_snow_apron(B: Dictionary, sampler: RefCounted, center_xz: Vector2,
		rx: float, rz: float, lift: float, clear_xz: Vector2, clear_r: float,
		col_inner: Color, col_edge: Color) -> void:
	# Continuous terrain-conforming glacial snow/firn sheet so cirque ice caves sit inside a genuine snowfield!
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["idx"]
	var nx := 28
	var nz := 28
	var base := V.size()
	var idx_s := IDX.size()
	var stride := nx + 1
	for j in range(nz + 1):
		var vz := (float(j) / float(nz)) * 2.0 - 1.0
		for i in range(nx + 1):
			var vx := (float(i) / float(nx)) * 2.0 - 1.0
			var wx := center_xz.x + vx * rx
			var wz := center_xz.y + vz * rz
			var r_norm := sqrt(vx * vx + vz * vz)
			var wob := 0.16 * sin(wx * 0.09 + wz * 0.07) + 0.10 * cos(wx * 0.17 - wz * 0.13)
			var mask := smoothstep(1.02, 0.52, r_norm + wob)
			if clear_r > 0.5:
				var d_cl := Vector2(wx - clear_xz.x, wz - clear_xz.y).length()
				mask *= smoothstep(clear_r * 0.78, clear_r * 1.18, d_cl)
			var gh := float(sampler.call("terrain_h", wx, wz))
			var h_off := lerpf(-0.42, lift, mask)
			V.append(Vector3(wx, gh + h_off, wz))
			N.append(Vector3.UP)
			UV0.append(Vector2((vx + 1.0) * 8.0, (vz + 1.0) * 8.0))
			C.append(col_edge.lerp(col_inner, mask))
	for j in nz:
		for i in nx:
			var a0 := base + j * stride + i
			var b0 := a0 + 1
			var c0 := a0 + stride
			var d0 := c0 + 1
			RfGeo._tri(B, a0, c0, b0, Vector3.UP)
			RfGeo._tri(B, b0, c0, d0, Vector3.UP)
	_recompute_smooth_normals_range(B, base, idx_s)


static func _append_angular_coulee_crag(B: Dictionary, pos: Vector3, rx: float, hy: float, rz: float,
		yaw: float, seed_i: int, col_bot: Color, col_top: Color) -> void:
	# Faceted, flat-faced angular obsidian/basalt coulee crag block with crisp hard-creased rock normals (never bowling balls!).
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var sides := 7
	var profile: Array[Vector2] = [
		Vector2(-0.45, 1.08),
		Vector2(0.08, 1.00),
		Vector2(0.46, 0.88),
		Vector2(0.54, 0.94),
		Vector2(0.86, 0.76),
		Vector2(1.00, 0.52),
	]
	var cs := cos(yaw); var sn := sin(yaw)
	var rings: Array = []
	for p_i in profile.size():
		var py_u := profile[p_i].x
		var pr_u := profile[p_i].y
		var ring: Array[Vector3] = []
		for s in sides:
			var ang := TAU * float(s) / float(sides) + 0.14 * sin(float(seed_i * 3 + s * 5))
			var rad_wob := pr_u * (0.82 + 0.28 * absf(sin(float(s * 17 + seed_i * 11) * 0.73 + py_u * 1.9)))
			var lx := cos(ang) * rx * rad_wob
			var lz := sin(ang) * rz * rad_wob
			var wx := pos.x + lx * cs - lz * sn
			var wz := pos.z + lx * sn + lz * cs
			ring.append(Vector3(wx, pos.y + py_u * hy, wz))
		rings.append(ring)

	# Emit flat-shaded faceted quads so every obsidian/basalt fracture plane catches crisp specular highlights!
	for r_i in profile.size() - 1:
		var ra: Array = rings[r_i]
		var rb: Array = rings[r_i + 1]
		var cb := col_bot.lerp(col_top, clampf(profile[r_i].x, 0.0, 1.0))
		var ct := col_bot.lerp(col_top, clampf(profile[r_i + 1].x, 0.0, 1.0))
		for s in sides:
			var ns := (s + 1) % sides
			var p00: Vector3 = ra[s]; var p10: Vector3 = ra[ns]
			var p01: Vector3 = rb[s]; var p11: Vector3 = rb[ns]
			var fn := (p10 - p00).cross(p01 - p00).normalized()
			if fn.dot((p00 + p10 + p01 + p11) * 0.25 - (pos + Vector3(0, hy * 0.3, 0))) < 0.0:
				fn = -fn
			var b0 := V.size()
			V.append_array([p00, p10, p01, p11])
			N.append_array([fn, fn, fn, fn])
			UV0.append_array([Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)])
			C.append_array([cb, cb, ct, ct])
			RfGeo._tri(B, b0, b0 + 2, b0 + 1, fn)
			RfGeo._tri(B, b0 + 1, b0 + 2, b0 + 3, fn)

	var top_r: Array = rings[rings.size() - 1]
	var apex := pos + Vector3(0.0, hy * 1.04, 0.0)
	for s in sides:
		var ns := (s + 1) % sides
		var pa: Vector3 = top_r[s]; var pb: Vector3 = top_r[ns]
		var fn_t := (pb - pa).cross(apex - pa).normalized()
		if fn_t.y < 0.0:
			fn_t = -fn_t
		var bt := V.size()
		V.append_array([pa, pb, apex])
		N.append_array([fn_t, fn_t, fn_t])
		UV0.append_array([Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 0.5)])
		C.append_array([col_top, col_top, col_top])
		RfGeo._tri(B, bt, bt + 2, bt + 1, fn_t)


static func _append_water_ribbon(B: Dictionary, sampler: RefCounted, pts_xz: Array, widths: Array, lift := 0.20) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var n_p := pts_xz.size()
	if n_p < 2:
		return
	var base := V.size()
	for k in n_p:
		var p: Vector2 = pts_xz[k]
		var p_next: Vector2 = pts_xz[mini(k + 1, n_p - 1)]
		var p_prev: Vector2 = pts_xz[maxi(k - 1, 0)]
		var tang := (p_next - p_prev).normalized()
		if tang.length_squared() < 1e-4:
			tang = Vector2(0.0, 1.0)
		var side := Vector2(-tang.y, tang.x)
		var hw := float(widths[mini(k, widths.size() - 1)])
		var gc := float(sampler.call("terrain_h", p.x, p.y))
		var gl := float(sampler.call("terrain_h", p.x - side.x * hw, p.y - side.y * hw))
		var gr := float(sampler.call("terrain_h", p.x + side.x * hw, p.y + side.y * hw))
		var wy := minf(gc, minf(gl, gr)) + lift
		var row := [
			Vector3(p.x - side.x * (hw + 1.2), gl - 1.1, p.y - side.y * (hw + 1.2)),
			Vector3(p.x - side.x * hw, wy, p.y - side.y * hw),
			Vector3(p.x + side.x * hw, wy, p.y + side.y * hw),
			Vector3(p.x + side.x * (hw + 1.2), gr - 1.1, p.y + side.y * (hw + 1.2)),
		]
		var cols := [Color(0.9, 0.9, 0.9), Color(0.2, 0.2, 0.2), Color(0.2, 0.2, 0.2), Color(0.9, 0.9, 0.9)]
		for c_i in 4:
			V.append(row[c_i])
			N.append(Vector3.UP)
			UV0.append(Vector2(float(c_i) / 3.0, float(k) * 0.8))
			C.append(cols[c_i])
	for k2 in n_p - 1:
		for c2 in 3:
			var a0 := base + k2 * 4 + c2
			var b0 := a0 + 1
			var c0 := a0 + 4
			var d0 := c0 + 1
			RfGeo._tri(B, a0, b0, d0, Vector3.UP)
			RfGeo._tri(B, a0, d0, c0, Vector3.UP)


func _spawn_steam(center: Vector3, box_ext: Vector3, amount: int, sc_min: float, sc_max: float, col: Color, nm: String) -> void:
	var gp := GPUParticles3D.new()
	gp.name = nm
	gp.position = center
	gp.amount = amount
	gp.lifetime = 8.0
	gp.preprocess = 5.0
	gp.visibility_aabb = AABB(-box_ext * 2.0, box_ext * 4.0)
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = box_ext
	pm.direction = Vector3(0.28, 0.92, 0.18).normalized()
	pm.spread = 34.0
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = 0.55
	pm.initial_velocity_max = 1.45
	pm.scale_min = sc_min
	pm.scale_max = sc_max
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	grad.colors = PackedColorArray([
		Color(col.r, col.g, col.b, 0.0),
		Color(col.r, col.g, col.b, col.a),
		Color(col.r, col.g, col.b, col.a * 0.75),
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
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.billboard_keep_scale = true
	sm.vertex_color_use_as_albedo = true
	sm.albedo_texture = _puff_tex
	sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	qm.material = sm
	gp.draw_pass_1 = qm
	_mvg_root.add_child(gp)


static func _build_radial_alpha_texture(sz: int, power: float) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c := float(sz - 1) * 0.5
	for y in sz:
		for x in sz:
			var dx := (float(x) - c) / c
			var dy := (float(y) - c) / c
			var a := pow(clampf(1.0 - sqrt(dx * dx + dy * dy), 0.0, 1.0), power)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


func _commit_part(B: Dictionary, mat: Material, nm: String, stats: Dictionary) -> void:
	var m := RfGeo._commit_mesh(B, false)
	if m != null:
		var mi := MeshInstance3D.new()
		mi.name = nm
		mi.mesh = m
		mi.material_override = mat
		_mvg_root.add_child(mi)
		stats["landmarks_built"] = int(stats["landmarks_built"]) + 1


func _build_region_landmarks(biome_id: String, station_id: String, world_root: Node3D,
		sampler: RefCounted, lib_dir: String, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var rng := KRand.Stream.new(840200 + (biome_id + "_" + station_id).hash() % 9000)
	var wnode := world_root.get_node_or_null("Water")

	if biome_id == "godthrone":
		var tibas_mat := _make_pbr_bark(lib_dir, "rock.basalt.titanium", 0.85, 0.10, 1.28)
		var scoria_mat := _make_pbr_bark(lib_dir, "ground.scoria", 0.55, 0.16, 1.24)
		var bead_mat := _make_pbr_bark(lib_dir, "ground.beads.orange", 0.12, 0.08, 1.20)
		var mega_mat := _make_pbr_bark(lib_dir, "rock.megabreccia", 0.25, 0.12, 1.28)

		if station_id == "summit":
			# 21.2 km Summit Vent Spatter-Cone Rampart, Dark Vent Throat & Apollo-17 Orange Volcanic Glass-Bead Drifts!
			var vx := -15592.0; var vz := 15362.0
			var B_ramp := RfGeo._new_buf()
			var B_beads := RfGeo._new_buf()
			var B_throat := RfGeo._new_buf()
			for ai in 24:
				var a0 := float(ai) / 24.0 * TAU
				var r_r := 18.0 + 3.2 * sin(a0 * 3.0)
				var px := vx + cos(a0) * r_r
				var pz := vz + sin(a0) * r_r * 0.84
				var py := float(sampler.call("terrain_h", px, pz))
				var rh := float(rng.call("range_f", 2.8, 6.2)) * (0.45 if absf(sin(a0 * 0.5 - 0.8)) < 0.24 else 1.0)
				_append_angular_coulee_crag(B_ramp, Vector3(px, py - 0.4, pz), 3.8, rh, 3.2, a0, ai,
					Color(0.14, 0.12, 0.13), Color(0.32, 0.22, 0.18))
				var bx_d := vx + cos(a0 + 0.15) * (r_r + float(rng.call("range_f", 8.0, 34.0)))
				var bz_d := vz + sin(a0 + 0.15) * (r_r + float(rng.call("range_f", 8.0, 34.0)))
				RrLook._append_terrain_drift(B_beads, sampler, bx_d, bz_d,
					float(rng.call("range_f", 5.5, 11.5)), float(rng.call("range_f", 3.8, 7.6)),
					float(rng.call("range_f", 0.12, 0.26)), a0, Color(0.98, 0.52, 0.14), Color(0.56, 0.26, 0.08))
			var vgy := float(sampler.call("terrain_h", vx, vz))
			RfGeo._add_ellipsoid(B_throat, Vector3(vx, vgy + 0.35, vz), Vector3(13.5, 1.1, 11.2),
				Color(0.02, 0.02, 0.03), Color(0.01, 0.01, 0.02), 12, 5)
			_commit_part(B_ramp, scoria_mat, "SummitSpatterRampart", stats)
			_commit_part(B_beads, bead_mat, "ApolloOrangeGlassBeadHalos", stats)
			var dark_m := StandardMaterial3D.new(); dark_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dark_m.albedo_color = Color(0.01, 0.01, 0.015)
			_commit_part(B_throat, dark_m, "SummitVentThroatShadow", stats)

		elif station_id == "blood":
			# Hide all generic sky-blue water grids (`Water`, `PageFrame/Water`, `PageFrame/Ground/Water`, `FarWater`) so our arterial crimson plunge pool & stream render cleanly!
			for n_w: Node in world_root.find_children("*", "Node3D", true, false):
				var nwl := n_w.name.to_lower()
				if nwl == "water" or nwl.begins_with("water_") or nwl.begins_with("water:"):
					(n_w as Node3D).visible = false
			var hp_b := get_parent()
			if hp_b != null and hp_b.get("far_terrain_root") is Node3D:
				var fw_b := (hp_b.get("far_terrain_root") as Node3D).get_node_or_null("FarWater") as Node3D
				if fw_b != null:
					fw_b.visible = false
			var fx := 8042.0; var fz := 7303.0
			var pool_x := 8046.0; var pool_z := 7324.0
			var pool_y := float(sampler.call("terrain_h", pool_x, pool_z)) + 0.38
			var B_gwall := RfGeo._new_buf()
			var B_bore := RfGeo._new_buf()
			var bf_fwd := Vector2(pool_x - fx, pool_z - fz).normalized()
			var bf_rgt := Vector2(-bf_fwd.y, bf_fwd.x)
			_build_arched_ice_cave_wall(B_gwall, B_bore, sampler, Vector2(fx, fz), bf_fwd,
				54.0, 26.0, 4.4, 7.2, 13.0)
			var rust_ice_mat := _make_mvg_surf_mat(1, 0, lib_dir, "ice.rust", "ground.rust.terrace")
			var fall_mat := _make_mvg_surf_mat(1, 1, lib_dir, "ice.rust", "ground.rust.terrace")
			var brine_pool_mat := _make_mvg_surf_mat(2, 1, lib_dir, "ground.rust.terrace", "", bf_fwd)
			var rust_terr_mat := _make_pbr_bark(lib_dir, "ground.rust.terrace", 0.12, 0.10, 1.24)
			var rweed_mat := _make_pbr_bark(lib_dir, "ground.riverweed.red", 0.10, 0.12, 1.18)
			_commit_part(B_gwall, rust_ice_mat, "BloodfallsRustGlacierCliff", stats)
			var dm_b := StandardMaterial3D.new(); dm_b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dm_b.albedo_color = Color(0.03, 0.01, 0.01)
			_commit_part(B_bore, dm_b, "BloodfallsSubglacialVentThroat", stats)

			# Cliff-draped, rock-stepped animated Crimson Iron-Brine Waterfall Sheet + Churning Plunge-Foam Collar (`0` static pink tubes!)
			var st_fall := SurfaceTool.new()
			st_fall.begin(Mesh.PRIMITIVE_TRIANGLES)
			var n_rows_f := 24
			var n_cols_f := 20
			var fall_grid: Array = []
			var fall_col_g: Array = []
			var top_y := pool_y + 10.8
			for ri_f: int in range(n_rows_f + 1):
				var v := float(ri_f) / float(n_rows_f) # 0 = subglacial fissure mouth, 1 = plunge boil in pool
				# Two rock-ledge cascades (`v ~ 0.34` and `v ~ 0.68`) hugging the rust glacier wall & stepped hematitic shelves
				var step1 := 0.85 * smoothstep(0.24, 0.42, v)
				var step2 := 1.05 * smoothstep(0.58, 0.76, v)
				var fwd_base := lerpf(-1.2, 12.2, pow(v, 0.82)) + step1 + step2
				var y_base := lerpf(top_y, pool_y - 0.25, pow(v, 1.28)) + 0.42 * sin(v * PI * 3.0) * (1.0 - v)
				var half_w := lerpf(2.35, 4.85, smoothstep(0.0, 0.92, v))
				var ledge_foam := exp(-pow((v - 0.33) * 8.5, 2.0)) * 0.65 + exp(-pow((v - 0.67) * 8.5, 2.0)) * 0.70 + smoothstep(0.80, 1.0, v) * 0.95
				var row_pts: Array[Vector3] = []
				var row_cls: Array[Color] = []
				for ci_f: int in range(n_cols_f + 1):
					var u := float(ci_f) / float(n_cols_f)
					var s_lat := (u - 0.5) * 2.0
					# Organic multi-chute ribs curving slightly outward toward the plunge boil
					var rib_f := 0.52 * sin(u * PI * 5.0 + v * 1.8) + 0.28 * cos(u * PI * 9.0 - v * 2.4)
					var arch_bow := (1.0 - s_lat * s_lat) * (0.65 + 0.85 * v)
					var fwd_d := fwd_base + arch_bow + rib_f * (0.25 + 0.55 * v)
					var lat_d := s_lat * half_w + sin(v * 4.5 + u * 3.0) * 0.28
					var y_pt := y_base - s_lat * s_lat * 0.45 * (1.0 - v) + rib_f * 0.16
					var px_f := fx + bf_fwd.x * fwd_d + bf_rgt.x * lat_d
					var pz_f := fz + bf_fwd.y * fwd_d + bf_rgt.y * lat_d
					row_pts.append(Vector3(px_f, y_pt, pz_f))
					var chute_foam := clampf(ledge_foam + maxf(0.0, rib_f) * 0.45, 0.0, 1.0)
					row_cls.append(Color(1.0, 1.0 - chute_foam, 1.0, 1.0))
				fall_grid.append(row_pts)
				fall_col_g.append(row_cls)

			for ri2: int in n_rows_f:
				var v0 := float(ri2) / float(n_rows_f)
				var v1 := float(ri2 + 1) / float(n_rows_f)
				for ci2: int in n_cols_f:
					var u0 := float(ci2) / float(n_cols_f)
					var u1 := float(ci2 + 1) / float(n_cols_f)
					var a00: Vector3 = fall_grid[ri2][ci2]; var a10: Vector3 = fall_grid[ri2][ci2 + 1]
					var a01: Vector3 = fall_grid[ri2 + 1][ci2]; var a11: Vector3 = fall_grid[ri2 + 1][ci2 + 1]
					var c00: Color = fall_col_g[ri2][ci2]; var c10: Color = fall_col_g[ri2][ci2 + 1]
					var c01: Color = fall_col_g[ri2 + 1][ci2]; var c11: Color = fall_col_g[ri2 + 1][ci2 + 1]
					var nrm_f := (a01 - a00).cross(a10 - a00).normalized()
					if nrm_f.y < 0.0:
						nrm_f = -nrm_f
					for tri_f: Array in [
						[a00, a01, a10, Vector2(u0, v0), Vector2(u0, v1), Vector2(u1, v0), c00, c01, c10],
						[a10, a01, a11, Vector2(u1, v0), Vector2(u0, v1), Vector2(u1, v1), c10, c01, c11],
					]:
						for kv_f: int in 3:
							st_fall.set_normal(nrm_f)
							st_fall.set_uv(tri_f[3 + kv_f] as Vector2)
							st_fall.set_color(tri_f[6 + kv_f] as Color)
							st_fall.add_vertex(tri_f[kv_f] as Vector3)

			# Churning 3D aerated rust-foam plunge boil apron right where the waterfall hits the crimson pool!
			var boil_ctr := Vector3(fx + bf_fwd.x * 13.8, pool_y + 0.08, fz + bf_fwd.y * 13.8)
			var n_boil_s := 28
			for bi_s: int in n_boil_s:
				var ba0 := float(bi_s) / float(n_boil_s) * TAU
				var ba1 := float(bi_s + 1) / float(n_boil_s) * TAU
				var r_in_b := 1.4
				var r_out_b := 5.6 + 0.85 * sin(ba0 * 5.0)
				var r_out_b1 := 5.6 + 0.85 * sin(ba1 * 5.0)
				var p_i0 := boil_ctr + Vector3(cos(ba0) * r_in_b, 0.34, sin(ba0) * r_in_b)
				var p_i1 := boil_ctr + Vector3(cos(ba1) * r_in_b, 0.34, sin(ba1) * r_in_b)
				var p_o0 := boil_ctr + Vector3(cos(ba0) * r_out_b, -0.02, sin(ba0) * r_out_b)
				var p_o1 := boil_ctr + Vector3(cos(ba1) * r_out_b1, -0.02, sin(ba1) * r_out_b1)
				for tri_b: Array in [
					[p_i0, p_o0, p_i1, Vector2(ba0 / TAU, 0.78), Vector2(ba0 / TAU, 1.0), Vector2(ba1 / TAU, 0.78), Color(1, 0.05, 1), Color(1, 0.45, 1), Color(1, 0.05, 1)],
					[p_i1, p_o0, p_o1, Vector2(ba1 / TAU, 0.78), Vector2(ba0 / TAU, 1.0), Vector2(ba1 / TAU, 1.0), Color(1, 0.05, 1), Color(1, 0.45, 1), Color(1, 0.45, 1)],
				]:
					for kv_b: int in 3:
						st_fall.set_normal(Vector3.UP)
						st_fall.set_uv(tri_b[3 + kv_b] as Vector2)
						st_fall.set_color(tri_b[6 + kv_b] as Color)
						st_fall.add_vertex(tri_b[kv_b] as Vector3)

			var fall_mi := MeshInstance3D.new()
			fall_mi.name = "BloodfallsCrimsonCataract"
			fall_mi.mesh = st_fall.commit()
			fall_mi.material_override = fall_mat
			_mvg_root.add_child(fall_mi)
			stats["landmarks_built"] = int(stats.get("landmarks_built", 0)) + 1

			# Stepped hematitic rust-stained basal rock shelves supporting the cascade (`0` floating black hexagons!)
			var B_ledge := RfGeo._new_buf()
			for shelf_spec: Array in [
				[2.4, 0.0, 5.4, 6.2, 3.8],
				[6.2, -0.6, 6.2, 3.6, 4.2],
				[9.8, 0.5, 6.8, 1.6, 4.0],
				[5.5, -6.8, 3.8, 3.4, 3.4],
				[6.0, 6.8, 3.8, 3.2, 3.4],
			]:
				var s_fwd := float(shelf_spec[0])
				var s_lat := float(shelf_spec[1])
				var lpx := fx + bf_fwd.x * s_fwd + bf_rgt.x * s_lat
				var lpz := fz + bf_fwd.y * s_fwd + bf_rgt.y * s_lat
				_append_angular_coulee_crag(B_ledge, Vector3(lpx, pool_y - 0.8, lpz), float(shelf_spec[2]), float(shelf_spec[3]), float(shelf_spec[4]),
					s_fwd * 0.7, int(s_fwd * 10.0) + 20, Color(0.34, 0.12, 0.07), Color(0.58, 0.20, 0.09))
			_commit_part(B_ledge, rust_terr_mat, "BloodfallsBasalRustLedges", stats)

			# Subdivided Multi-Ring Crimson Brine Plunge Pool (`0` diagonal triangle seam, rich blood-iron turbidity + boil ripples!)
			var st_pool := SurfaceTool.new()
			st_pool.begin(Mesh.PRIMITIVE_TRIANGLES)
			var pr_rings := 12
			var pr_segs := 48
			var rx_p := 15.6
			var rz_p := 12.6
			for ri_p: int in pr_rings:
				var t0 := float(ri_p) / float(pr_rings)
				var t1 := float(ri_p + 1) / float(pr_rings)
				for si_p: int in pr_segs:
					var a0 := float(si_p) / float(pr_segs) * TAU
					var a1 := float(si_p + 1) / float(pr_segs) * TAU
					var wob0 := 1.0 + 0.06 * sin(a0 * 5.0 + 0.7) + 0.04 * cos(a0 * 8.0)
					var wob1 := 1.0 + 0.06 * sin(a1 * 5.0 + 0.7) + 0.04 * cos(a1 * 8.0)
					var q00 := Vector3(pool_x + cos(a0) * rx_p * wob0 * t0, pool_y, pool_z + sin(a0) * rz_p * wob0 * t0)
					var q10 := Vector3(pool_x + cos(a1) * rx_p * wob1 * t0, pool_y, pool_z + sin(a1) * rz_p * wob1 * t0)
					var q01 := Vector3(pool_x + cos(a0) * rx_p * wob0 * t1, pool_y, pool_z + sin(a0) * rz_p * wob0 * t1)
					var q11 := Vector3(pool_x + cos(a1) * rx_p * wob1 * t1, pool_y, pool_z + sin(a1) * rz_p * wob1 * t1)
					for tri_p: Array in [[q00, q01, q10], [q10, q01, q11]]:
						for vp: Variant in tri_p:
							var pv := vp as Vector3
							var d_boil := Vector2(pv.x - boil_ctr.x, pv.z - boil_ctr.z).length()
							var r_norm := clampf(Vector2((pv.x - pool_x) / rx_p, (pv.z - pool_z) / rz_p).length(), 0.0, 1.0)
							var g_boil := clampf(d_boil / 11.5, 0.0, 1.0)
							st_pool.set_normal(Vector3.UP)
							st_pool.set_uv(Vector2(d_boil / 16.0, atan2(pv.z - boil_ctr.z, pv.x - boil_ctr.x) / TAU + 0.5))
							st_pool.set_color(Color(1.0 - r_norm * 0.75, g_boil, 1.0, 1.0))
							st_pool.add_vertex(pv)
			var p_mi := MeshInstance3D.new()
			p_mi.name = "BloodfallsCrimsonPlungePool"
			p_mi.mesh = st_pool.commit()
			p_mi.material_override = brine_pool_mat
			_mvg_root.add_child(p_mi)
			stats["water_surfaces"] = int(stats["water_surfaces"]) + 1
			var B_pool := RfGeo._new_buf()
			var B_rterr := RfGeo._new_buf()
			RrLook._append_tarn_dam_collar(B_rterr, sampler, pool_x, pool_z, pool_y, 15.5, 12.5, Color(0.62, 0.20, 0.07), Color(0.32, 0.09, 0.04))
			var s_pts := []
			var s_wids := []
			var B_rweed := RfGeo._new_buf()
			for si in 14:
				var su := float(si) / 13.0
				var sx := lerpf(pool_x + 2.0, 8084.0, su) + sin(su * 5.5) * 5.5
				var sz := lerpf(pool_z + 10.5, 7405.0, su)
				s_pts.append(Vector2(sx, sz))
				s_wids.append(lerpf(2.4, 1.6, su))
				RrLook._append_terrain_drift(B_rweed, sampler, sx + (2.4 if si % 2 == 0 else -2.4), sz, 2.8, 1.9, 0.16, su * 3.0,
					Color(0.58, 0.11, 0.07), Color(0.30, 0.07, 0.05))
			_append_water_ribbon(B_pool, sampler, s_pts, s_wids, 0.14)
			_commit_part(B_pool, brine_pool_mat, "BloodfallsOutwashStream", stats)
			_commit_part(B_rterr, rust_terr_mat, "BloodfallsFerricRustTerraces", stats)
			_commit_part(B_rweed, rweed_mat, "BloodfallsCrimsonRiverweedMats", stats)
			_spawn_steam(Vector3(pool_x, pool_y + 2.2, pool_z - 3.0), Vector3(8.5, 2.0, 7.5), 85, 4.5, 10.0, Color(0.90, 0.78, 0.72, 0.20), "BloodfallsBrineSteam")
			stats["steam_plumes"] = int(stats["steam_plumes"]) + 1

		elif station_id == "rim":
			# Outer Wall Polychrome `rock.megabreccia` Overturned-Flap Blocks & Faceted Ventifact Ribs!
			var B_mega := RfGeo._new_buf()
			var B_poly := RfGeo._new_buf()
			var h_ov := curated_hero_override(biome_id, station_id, sampler)
			var he: Vector3 = h_ov["eye"]; var ht: Vector3 = h_ov["target"]
			var hfwd := Vector2(ht.x - he.x, ht.z - he.z).normalized()
			var hrgt := Vector2(-hfwd.y, hfwd.x)
			for i in 28:
				var fd := 16.0 + float(i) * 6.2
				var lat := (-1.0 if i % 2 == 0 else 1.0) * float(rng.call("range_f", 5.5, 48.0))
				var px := clampf(he.x + hfwd.x * fd + hrgt.x * lat, bx.x + 18.0, bx.z - 18.0)
				var pz := clampf(he.z + hfwd.y * fd + hrgt.y * lat, bx.y + 18.0, bx.w - 18.0)
				var py := float(sampler.call("terrain_h", px, pz))
				var bh := float(rng.call("range_f", 2.2, 5.8))
				var bw := bh * float(rng.call("range_f", 1.15, 1.85))
				var col_t := Color(0.76, 0.42, 0.26) if i % 3 == 0 else (Color(0.72, 0.68, 0.60) if i % 3 == 1 else Color(0.28, 0.26, 0.32))
				RrLook._append_fault_mirror_slab(B_mega, Vector3(px, py, pz), bw, bh, bh * 0.42, float(rng.call("range_f", 0.0, TAU)), col_t * 0.48, col_t)
				if i % 2 == 0:
					RrLook._append_terrain_drift(B_poly, sampler, px + 3.0, pz - 2.0, bw * 0.95, bw * 0.65, 0.22, float(i),
						Color(0.54, 0.48, 0.42), Color(0.32, 0.28, 0.26))
			_commit_part(B_mega, mega_mat, "OuterWallMegabrecciaFlapBlocks", stats)
			_commit_part(B_poly, tibas_mat, "SandWedgePolygonRidges", stats)

		elif station_id == "flank":
			# 11.1 km Airless Ilmenite-Basalt Sinuous Lava Rille Levees, Pressure Tumuli & Golden Pele's-Hair Drifts!
			var B_levee := RfGeo._new_buf()
			var B_pele := RfGeo._new_buf()
			for i in 22:
				var u := float(i) / 21.0
				var rx := lerpf(-792.0, -556.0, u) + sin(u * 5.2) * 18.0
				var rz := lerpf(946.0, 1068.0, u) + cos(u * 4.4) * 14.0
				for sd: float in [-1.0, 1.0]:
					var lx := rx - 0.45 * sd * 13.0
					var lz := rz + 0.89 * sd * 13.0
					var ly := float(sampler.call("terrain_h", lx, lz))
					var lr := float(rng.call("range_f", 3.6, 6.8))
					_append_angular_coulee_crag(B_levee, Vector3(lx, ly - 0.35, lz), lr * 1.25, lr * 0.52, lr * 0.90,
						u * 4.2 + sd, i, Color(0.10, 0.10, 0.13), Color(0.24, 0.24, 0.29))
				if i % 2 == 0:
					RrLook._append_terrain_drift(B_pele, sampler, rx, rz, 5.2, 3.6, 0.18, u * 4.0,
						Color(0.88, 0.64, 0.20), Color(0.46, 0.30, 0.08))
			_commit_part(B_levee, tibas_mat, "IlmeniteLavaRilleLevees", stats)
			_commit_part(B_pele, bead_mat, "PelesHairHollowDrifts", stats)

		elif station_id == "gills":
			# 8 Red Gill Breath-Pipe Basal Ferromanganese Sinter Collars & Warm Condensation Plumes!
			var B_fcol := RfGeo._new_buf()
			var ferro_mat := _make_pbr_bark(lib_dir, "ground.rust.terrace", 0.18, 0.10, 1.24)
			for i in 10:
				var a := float(i) / 10.0 * TAU
				var gx := 34.0 + cos(a) * float(rng.call("range_f", 4.0, 26.0))
				var gz := -295.0 + sin(a) * float(rng.call("range_f", 4.0, 24.0))
				RrLook._append_terrain_drift(B_fcol, sampler, gx, gz,
					float(rng.call("range_f", 4.5, 8.8)), float(rng.call("range_f", 3.6, 6.8)),
					float(rng.call("range_f", 0.22, 0.44)), a, Color(0.58, 0.22, 0.12), Color(0.22, 0.12, 0.10))
			_commit_part(B_fcol, ferro_mat, "RedGillFerromanganeseAprons", stats)
			_spawn_steam(Vector3(34.0, float(sampler.call("terrain_h", 34.0, -295.0)) + 22.0, -295.0),
				Vector3(16.0, 6.0, 16.0), 110, 6.0, 14.0, Color(0.92, 0.86, 0.82, 0.22), "RedGillBreathPlumes")
			stats["steam_plumes"] = int(stats["steam_plumes"]) + 1

		elif station_id == "tube":
			# Collapsed Hexagonal Columnar Ilmenite Lava-Tube Skylight Rim, Fallen Roof Blocks & Explorer-Lit Vault Entrance!
			var col_mat := _make_pbr_bark(lib_dir, "rock.columnar", 0.85, 0.10, 1.28)
			var B_col := RfGeo._new_buf()
			var B_pit := RfGeo._new_buf()
			var sx := cx + 6.0; var sz := cz - 14.0
			var sy := float(sampler.call("terrain_h", sx, sz))
			for ai in 24:
				var a := float(ai) / 24.0 * TAU
				var r_wob := 1.0 + 0.10 * sin(a * 3.0)
				var rx := sx + cos(a) * 14.2 * r_wob
				var rz := sz + sin(a) * 11.0 * r_wob
				var ry := float(sampler.call("terrain_h", rx, rz))
				var ch_h := float(rng.call("range_f", 0.6, 2.2))
				RfGeo._add_tube(B_col, [Vector3(rx, ry - 4.5, rz), Vector3(rx, ry + ch_h, rz)],
					[1.55, 1.42], [Color(0.08, 0.08, 0.11), Color(0.26, 0.26, 0.32)], 6, 1.0, 0.5, 1.0, 1.0, 0.0)
				if ai % 2 == 0:
					var ox := sx + cos(a + 0.18) * 17.2
					var oz := sz + sin(a + 0.18) * 13.8
					var oy := float(sampler.call("terrain_h", ox, oz))
					_append_angular_coulee_crag(B_col, Vector3(ox, oy - 0.3, oz), 2.8, float(rng.call("range_f", 0.9, 2.1)), 2.2,
						a, ai, Color(0.14, 0.14, 0.18), Color(0.28, 0.28, 0.34))
			RfGeo._add_ellipsoid(B_pit, Vector3(sx, sy + 0.22, sz), Vector3(13.2, 0.75, 10.2),
				Color(0.01, 0.01, 0.015), Color(0.01, 0.01, 0.015), 14, 5)
			_commit_part(B_col, col_mat, "LavaTubeColumnarSkylightCollar", stats)
			var dm_t := StandardMaterial3D.new(); dm_t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dm_t.albedo_color = Color(0.01, 0.012, 0.02)
			_commit_part(B_pit, dm_t, "LavaTubeSkylightShadow", stats)
			var ol := OmniLight3D.new()
			ol.name = "ExplorerTubeVaultLight"
			ol.position = Vector3(sx, sy - 2.4, sz)
			ol.light_color = Color(1.0, 0.72, 0.38)
			ol.light_energy = 4.2
			ol.omni_range = 32.0
			_mvg_root.add_child(ol)

	elif biome_id == "copperglacier":
		var verd_ice_mat := _make_mvg_surf_mat(0, 1, lib_dir, "ice.glacier.verdigris", "ground.snow011")
		var tarn_mat := _make_mvg_surf_mat(2, 0, lib_dir, "ground.gravel042", "", Vector2(-0.65, -0.76))
		var mal_mat := _make_pbr_bark(lib_dir, "rock.malachite", 0.08, 0.10, 1.26)
		var azu_mat := _make_pbr_bark(lib_dir, "rock.azurite", 0.08, 0.10, 1.26)
		var gneiss_mat := _make_pbr_bark(lib_dir, "rock.gneiss.banded", 0.78, 0.12, 1.28)
		var algae_mat := _make_pbr_bark(lib_dir, "ground.snow.algae", 0.10, 0.14, 1.18)
		var snow_mat := _make_pbr_bark(lib_dir, "ground.snow011", 0.20, 0.18, 1.18)

		if wnode != null:
			for chw: Node in wnode.get_children():
				if chw is MeshInstance3D:
					(chw as MeshInstance3D).material_override = tarn_mat
					stats["water_surfaces"] = int(stats["water_surfaces"]) + 1

		if station_id == "snout":
			# Full 3D Valley-Conforming Verdigris-Banded Glacier Snout, Scalloped Sapphire Ice-Cave Portal, Lateral Snow Aprons & Meltwater Stream!
			var mx := 1662.0; var mz := -68.0
			var fwd := Vector2(1606.0 - mx, -110.0 - mz).normalized()
			var rgt := Vector2(-fwd.y, fwd.x)
			var B_ice := RfGeo._new_buf()
			var B_bore := RfGeo._new_buf()
			_build_arched_ice_cave_wall(B_ice, B_bore, sampler, Vector2(mx, mz), fwd, 108.0, 25.0, 8.2, 9.8, 24.0)

			# Grounded angular calved blue-ice blocks (deeply buried `-0.45 * r` so ZERO floating ice boulders!) + crevasse serac fins!
			for bi in 20:
				var fd := float(rng.call("range_f", 10.0, 54.0))
				var lat := (-1.0 if bi % 2 == 0 else 1.0) * float(rng.call("range_f", 7.5, 46.0))
				var bx_i := mx + fwd.x * fd + rgt.x * lat
				var bz_i := mz + fwd.y * fd + rgt.y * lat
				var br := float(rng.call("range_f", 1.2, 3.0))
				var min_by := float(sampler.call("terrain_h", bx_i, bz_i))
				for k4 in 4:
					var ka := float(k4) * PI * 0.5
					min_by = minf(min_by, float(sampler.call("terrain_h", bx_i + cos(ka) * br, bz_i + sin(ka) * br)))
				_append_angular_coulee_crag(B_ice, Vector3(bx_i, min_by - 0.35, bz_i), br * 1.15, br * 0.85, br * 0.92,
					float(bi) * 0.85, bi + 40, Color(0.38, 0.70, 0.88), Color(0.88, 0.96, 1.0))
			_commit_part(B_ice, verd_ice_mat, "CopperGlacierCalvingSnoutAndIceCave", stats)
			var dm_s := StandardMaterial3D.new(); dm_s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dm_s.albedo_color = Color(0.01, 0.025, 0.05)
			_commit_part(B_bore, dm_s, "CopperGlacierCaveBoreShadow", stats)

			# Milky-Turquoise Subglacial Meltwater Stream winding from inside the Ice-Cave Portal all the way past the camera!
			var B_mw := RfGeo._new_buf()
			var m_pts := []
			var m_wids := []
			for si in 18:
				var su := float(si) / 17.0
				var sp := Vector2(mx, mz) + fwd * lerpf(-8.0, 115.0, su) + rgt * (sin(su * 5.2) * 4.8)
				m_pts.append(sp)
				m_wids.append(lerpf(3.2, 6.8, su))
			_append_water_ribbon(B_mw, sampler, m_pts, m_wids, 0.16)
			_commit_part(B_mw, tarn_mat, "SubglacialTurquoiseMeltStream", stats)
			stats["water_surfaces"] = int(stats["water_surfaces"]) + 1

			# Lateral Moraine Malachite/Gneiss Erratics & Wind-Packed Proglacial Snowdrifts flanking the stream!
			var B_mor := RfGeo._new_buf()
			var B_sdr := RfGeo._new_buf()
			for mi_i in 24:
				var mfd := float(rng.call("range_f", 6.0, 74.0))
				var mlat := (-1.0 if mi_i % 2 == 0 else 1.0) * float(rng.call("range_f", 6.5, 42.0))
				var ex_m := mx + fwd.x * mfd + rgt.x * mlat
				var ez_m := mz + fwd.y * mfd + rgt.y * mlat
				var mr := float(rng.call("range_f", 0.9, 2.5))
				var ey_m := minf(float(sampler.call("terrain_h", ex_m, ez_m)), float(sampler.call("terrain_h", ex_m + mr, ez_m)))
				_append_angular_coulee_crag(B_mor, Vector3(ex_m, ey_m - 0.25, ez_m), mr * 1.15, mr * 0.72, mr * 0.95,
					float(mi_i) * 1.1, mi_i + 70, Color(0.18, 0.36, 0.30), Color(0.32, 0.66, 0.52))
				if mi_i % 2 == 0:
					RrLook._append_terrain_drift(B_sdr, sampler, ex_m + rgt.x * (3.0 if mlat > 0.0 else -3.0), ez_m,
						9.5, 5.5, 0.32, float(mi_i), Color(0.92, 0.95, 0.98), Color(0.76, 0.82, 0.88))
			_commit_part(B_mor, mal_mat, "SnoutMalachiteMoraineErratics", stats)
			_commit_part(B_sdr, snow_mat, "SnoutProglacialSnowDrifts", stats)

		elif station_id == "azurite":
			# Polished Malachite-Green & Azurite-Blue Contact-Marble Skarn Outcrop Ribs right along the Dry Gravel Shore!
			var B_mal := RfGeo._new_buf()
			var B_azu := RfGeo._new_buf()
			var h_az := curated_hero_override(biome_id, station_id, sampler)
			var ae: Vector3 = h_az["eye"]; var at: Vector3 = h_az["target"]
			var afwd := Vector2(at.x - ae.x, at.z - ae.z).normalized()
			var argt := Vector2(-afwd.y, afwd.x)
			for i in 26:
				var fd_a := 11.0 + float(i) * 3.8
				var lat_a := (-1.0 if i % 2 == 0 else 1.0) * float(rng.call("range_f", 3.5, 36.0))
				var px := ae.x + afwd.x * fd_a + argt.x * lat_a
				var pz := ae.z + afwd.y * fd_a + argt.y * lat_a
				var py := float(sampler.call("terrain_h", px, pz))
				var wh_a := float(sampler.call("water_h", px, pz))
				if wh_a > py + 0.25:
					continue
				var rw := float(rng.call("range_f", 2.0, 4.8))
				var rh := rw * float(rng.call("range_f", 0.42, 0.78))
				if i % 2 == 0:
					_append_angular_coulee_crag(B_mal, Vector3(px, py - 0.35, pz), rw, rh, rw * 0.72,
						float(i) * 0.7, i + 90, Color(0.14, 0.38, 0.28), Color(0.32, 0.74, 0.54))
				else:
					_append_angular_coulee_crag(B_azu, Vector3(px, py - 0.35, pz), rw, rh, rw * 0.72,
						float(i) * 0.7, i + 120, Color(0.12, 0.22, 0.48), Color(0.24, 0.46, 0.86))
			_commit_part(B_mal, mal_mat, "PolishedMalachiteSkarnRibs", stats)
			_commit_part(B_azu, azu_mat, "PolishedAzuriteSkarnRibs", stats)

		elif station_id == "pass":
			# 3,720 m Glaciated Cu-Skarn Pass: Hanging Verdigris Serac Cornices & Malachite-Azurite Bedrock Ribs!
			var B_ser := RfGeo._new_buf()
			var B_skn := RfGeo._new_buf()
			for i in 22:
				var px := -695.0 + float(i) * 4.8 + float(rng.call("range_f", -8.0, 8.0))
				var pz := 356.0 + float(i) * 3.8 + (-1.0 if i % 2 == 0 else 1.0) * float(rng.call("range_f", 8.0, 32.0))
				var py := float(sampler.call("terrain_h", px, pz))
				var sr := float(rng.call("range_f", 2.4, 5.2))
				if i % 3 != 0:
					RrLook._append_fault_mirror_slab(B_ser, Vector3(px, py - 0.6, pz), sr * 1.4, sr * 0.85, sr * 0.45,
						float(i) * 0.7, Color(0.45, 0.78, 0.88), Color(0.86, 0.95, 1.0))
				else:
					_append_angular_coulee_crag(B_skn, Vector3(px, py - 0.3, pz), sr * 1.1, sr * 0.55, sr * 0.82,
						float(i) * 0.9, i + 150, Color(0.16, 0.32, 0.38), Color(0.30, 0.66, 0.50))
			_commit_part(B_ser, verd_ice_mat, "PassVerdigrisCrevasseSeracs", stats)
			_commit_part(B_skn, mal_mat, "PassCopperSkarnWhalebacks", stats)

		elif station_id == "icefield":
			# 6,450 m High Accumulation Icefield: Banded-Gneiss Nunatak Crags, Transverse Blue-Ice Serac Ribs & Rose Snow-Algae Drifts!
			var B_nun := RfGeo._new_buf()
			var B_crev := RfGeo._new_buf()
			var B_alg := RfGeo._new_buf()
			for i in 16:
				var ang := float(i) / 16.0 * TAU
				var rad := float(rng.call("range_f", 22.0, 86.0))
				var px := 2052.0 + cos(ang) * rad
				var pz := -946.0 + sin(ang) * rad
				var py := float(sampler.call("terrain_h", px, pz))
				if i % 3 == 0:
					var nh := float(rng.call("range_f", 5.5, 12.5))
					RrLook._append_fault_mirror_slab(B_nun, Vector3(px, py - 1.2, pz), nh * 1.25, nh, nh * 0.55,
						ang + 0.6, Color(0.24, 0.25, 0.28), Color(0.52, 0.53, 0.56))
				else:
					var cr := float(rng.call("range_f", 3.2, 6.8))
					RrLook._append_fault_mirror_slab(B_crev, Vector3(px, py - 0.8, pz), cr * 1.6, cr * 0.65, cr * 0.38,
						0.85 + float(i % 2) * 0.2, Color(0.42, 0.74, 0.90), Color(0.88, 0.96, 1.0))
				if i % 2 == 0:
					RrLook._append_terrain_drift(B_alg, sampler, px + 4.0, pz - 3.0, 7.5, 4.6, 0.22, ang,
						Color(0.90, 0.46, 0.58), Color(0.72, 0.36, 0.50))
			_commit_part(B_nun, gneiss_mat, "IcefieldBandedGneissNunataks", stats)
			_commit_part(B_crev, verd_ice_mat, "IcefieldTransverseSeracFins", stats)
			_commit_part(B_alg, algae_mat, "IcefieldSnowAlgaeDrifts", stats)

	elif biome_id == "firebliss":
		var obs_dome_mat := _make_mvg_surf_mat(3, 0, lib_dir, "stone.obsidian.pancake_flaked", "stone.pumice")
		var solf_water_mat := _make_mvg_surf_mat(2, 2, lib_dir, "ground.sinter", "", Vector2(0.4, 0.9))
		var crater_ice_mat := _make_mvg_surf_mat(0, 0, lib_dir, "ice.glacier", "ground.snow.ash")
		var sinter_mat := _make_pbr_bark(lib_dir, "ground.sinter", 0.25, 0.12, 1.22)
		var sulf_mat := _make_pbr_bark(lib_dir, "ground.sulphur", 0.08, 0.12, 1.24)
		var therm_mat := _make_pbr_bark(lib_dir, "ground.mat.thermal", 0.08, 0.10, 1.20)
		var bas_mat := _make_pbr_bark(lib_dir, "rock.basalt.flowbanded", 0.78, 0.12, 1.28)

		if wnode != null:
			for chw2: Node in wnode.get_children():
				if chw2 is MeshInstance3D:
					(chw2 as MeshInstance3D).material_override = solf_water_mat
					stats["water_surfaces"] = int(stats["water_surfaces"]) + 1

		if station_id == "vale":
			# Steep-Fronted Jagged Conchoidal `obsidian-pancake` Flow-Dome Coulee Escarpment, Basal Talus & Sinter Benches!
			var B_obs := RfGeo._new_buf()
			var B_snt := RfGeo._new_buf()
			var ox0 := -1126.0; var oz0 := -1396.0
			for i in 22:
				var a := lerpf(-1.18, 1.18, float(i) / 21.0)
				var rad := 28.0 + 4.5 * sin(float(i) * 1.4)
				var px := ox0 + sin(a) * rad * 1.55
				var pz := oz0 - cos(a) * rad * 0.55
				var py := float(sampler.call("terrain_h", px, pz))
				var oh := float(rng.call("range_f", 7.2, 15.5)) * (0.55 + 0.45 * cos(a * 0.9))
				var ow := float(rng.call("range_f", 5.2, 9.2))
				_append_angular_coulee_crag(B_obs, Vector3(px, py - 0.5, pz), ow, oh, ow * 0.85,
					a * 0.7 + float(i) * 0.4, i + 200, Color(0.45, 0.45, 0.52), Color(0.96, 0.96, 1.0))
				# Jagged basal obsidian talus blocks & steaming white sinter benches along the coulee toe
				var tx_b := px - sin(a) * 4.5
				var tz_b := pz + 6.8
				var ty_b := float(sampler.call("terrain_h", tx_b, tz_b))
				_append_angular_coulee_crag(B_obs, Vector3(tx_b, ty_b - 0.3, tz_b), ow * 0.42, oh * 0.28, ow * 0.38,
					float(i) * 1.3, i + 240, Color(0.40, 0.40, 0.48), Color(0.88, 0.88, 0.95))
				if i % 3 == 0:
					RrLook._append_terrain_drift(B_snt, sampler, px - sin(a) * 6.0, pz + 9.5, 6.4, 4.2, 0.26, a,
						Color(0.92, 0.88, 0.80), Color(0.68, 0.62, 0.54))
			_commit_part(B_obs, obs_dome_mat, "ObsidianPancakeLavaDomeLobe", stats)
			_commit_part(B_snt, sinter_mat, "ObsidianToeSinterAprons", stats)
			_spawn_steam(Vector3(ox0, float(sampler.call("terrain_h", ox0, oz0 + 7.0)) + 2.5, oz0 + 7.0),
				Vector3(24.0, 2.5, 8.0), 85, 4.5, 10.5, Color(0.92, 0.94, 0.96, 0.22), "ObsidianDomeBasalFumaroles")
			stats["steam_plumes"] = int(stats["steam_plumes"]) + 1

		elif station_id == "glen":
			# Solfatara Glen: 4 Steaming Milky-Jade Acid Pools, Canary-Yellow Sulfur Fumarole Chimneys & Orange Thermophile Mats!
			var pools := [
				Vector3(-1182.0, 956.0, 8.5),
				Vector3(-1212.0, 922.0, 11.2),
				Vector3(-1164.0, 924.0, 6.8),
				Vector3(-1236.0, 892.0, 9.4),
			]
			var B_sulf := RfGeo._new_buf()
			var B_mat := RfGeo._new_buf()
			for pi in pools.size():
				var pv: Vector3 = pools[pi]
				var py := float(sampler.call("terrain_h", pv.x, pv.y)) + 0.26
				var dm := RrLook._build_disc_water_mesh(Vector3(pv.x, py, pv.y), pv.z, pv.z * 0.82)
				var dmi := MeshInstance3D.new(); dmi.name = "SolfataraAcidPool_%d" % pi; dmi.mesh = dm; dmi.material_override = solf_water_mat
				_mvg_root.add_child(dmi)
				stats["water_surfaces"] = int(stats["water_surfaces"]) + 1
				RrLook._append_tarn_dam_collar(B_mat, sampler, pv.x, pv.y, py, pv.z, pv.z * 0.82,
					Color(0.92, 0.56, 0.16), Color(0.56, 0.28, 0.08))
				for ci in 5:
					var ca := float(ci) / 5.0 * TAU + float(pi)
					var cr := pv.z + float(rng.call("range_f", 2.2, 6.5))
					var sx := pv.x + cos(ca) * cr
					var sz := pv.y + sin(ca) * cr * 0.85
					var sy := float(sampler.call("terrain_h", sx, sz))
					var sh := float(rng.call("range_f", 1.4, 3.6))
					RfGeo._add_tube(B_sulf, [Vector3(sx, sy - 0.6, sz), Vector3(sx, sy + sh * 0.6, sz), Vector3(sx + 0.1, sy + sh, sz)],
						[sh * 0.36, sh * 0.24, sh * 0.13], [Color(0.62, 0.56, 0.18), Color(0.88, 0.82, 0.22), Color(0.98, 0.94, 0.34)],
						8, 1.0, 0.5, 1.0, 1.0, 0.0)
				_spawn_steam(Vector3(pv.x, py + 2.2, pv.y), Vector3(pv.z * 0.7, 1.8, pv.z * 0.7),
					65, 4.2, 9.5, Color(0.92, 0.94, 0.86, 0.24), "SolfataraPoolSteam_%d" % pi)
				stats["steam_plumes"] = int(stats["steam_plumes"]) + 1
			_commit_part(B_sulf, sulf_mat, "SolfataraSulfurFumaroleChimneys", stats)
			_commit_part(B_mat, therm_mat, "SolfataraThermophileAprons", stats)

		elif station_id == "mons":
			# 5,485 m Firebliss Mons Glaciated Volcanic Crater: Continuous Cirque Snow-and-Glacier Apron, Fumarolic Blue-Ice
			# Melt Cave, Vitreous Obsidian Extrusion Crags & Steaming Jade-Sulfur Crater Hot Spring!
			var mx_m := 462.0; var mz_m := 1184.0
			var sp_x := 446.0; var sp_z := 1212.0
			var fwd_m := Vector2(416.0 - mx_m, 1256.0 - mz_m).normalized()
			var B_cice := RfGeo._new_buf()
			var B_cbore := RfGeo._new_buf()
			_build_arched_ice_cave_wall(B_cice, B_cbore, sampler, Vector2(mx_m, mz_m), fwd_m, 92.0, 18.5, 5.8, 7.0, 16.5)
			_commit_part(B_cice, crater_ice_mat, "MonsFumarolicGlacierMeltCave", stats)
			var dm_m := StandardMaterial3D.new(); dm_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dm_m.albedo_color = Color(0.015, 0.025, 0.04)
			_commit_part(B_cbore, dm_m, "MonsFumaroleCaveShadow", stats)

			# Continuous 175 m × 150 m Glaciated Cirque Snow-and-Firn Apron (`ground.snow.ash`) surrounding the glacier snout
			# with a warm melted clearing around the fumarolic acid hot spring (`sp_x, sp_z`)!
			var sp_y := float(sampler.call("terrain_h", sp_x, sp_z)) + 0.28
			var sp_dm := RrLook._build_disc_water_mesh(Vector3(sp_x, sp_y, sp_z), 10.5, 8.2)
			var sp_mi := MeshInstance3D.new(); sp_mi.name = "MonsCraterAcidSpring"; sp_mi.mesh = sp_dm; sp_mi.material_override = solf_water_mat
			_mvg_root.add_child(sp_mi)
			stats["water_surfaces"] = int(stats["water_surfaces"]) + 1
			var B_mrim := RfGeo._new_buf()
			RrLook._append_tarn_dam_collar(B_mrim, sampler, sp_x, sp_z, sp_y, 10.5, 8.2, Color(0.88, 0.80, 0.26), Color(0.46, 0.36, 0.14))
			_commit_part(B_mrim, sulf_mat, "MonsCraterSulfurRim", stats)

			var B_mobs := RfGeo._new_buf()
			var B_msnow := RfGeo._new_buf()
			var ash_snow_mat := _make_pbr_bark(lib_dir, "ground.snow.ash", 0.22, 0.16, 1.18)
			_append_glacier_snow_apron(B_msnow, sampler, Vector2(442.0, 1212.0), 175.0, 165.0, 0.38,
				Vector2(sp_x, sp_z), 14.5, Color(0.94, 0.96, 0.99), Color(0.74, 0.76, 0.80))
			for i in 16:
				var a := float(i) / 16.0 * TAU
				var rad := float(rng.call("range_f", 20.0, 62.0))
				var px := 446.0 + cos(a) * rad
				var pz := 1212.0 + sin(a) * rad
				var py := float(sampler.call("terrain_h", px, pz))
				if i % 2 == 0:
					var sh := float(rng.call("range_f", 2.8, 6.4))
					_append_angular_coulee_crag(B_mobs, Vector3(px, py - 0.5, pz), sh * 0.72, sh, sh * 0.58,
						a + 0.4, i + 280, Color(0.42, 0.42, 0.50), Color(0.94, 0.94, 1.0))
			_commit_part(B_mobs, obs_dome_mat, "MonsCraterObsidianSpines", stats)
			_commit_part(B_msnow, ash_snow_mat, "MonsCraterGlacierFirnField", stats)
			_spawn_steam(Vector3(sp_x, sp_y + 2.4, sp_z - 4.0), Vector3(11.0, 2.5, 11.0),
				95, 5.0, 12.0, Color(0.92, 0.94, 0.96, 0.24), "MonsCraterFumaroleSteam")
			stats["steam_plumes"] = int(stats["steam_plumes"]) + 1

		elif station_id == "east":
			# East Bliss Weyt Warra Gorge: Angular Flow-Banded Basalt Gorge Buttresses & Steaming Sinter Seeps framing the Kimr Camp!
			var B_ebas := RfGeo._new_buf()
			var B_esnt := RfGeo._new_buf()
			for i in 16:
				var a := lerpf(-1.12, 1.12, float(i) / 15.0)
				var px := 1146.0 + sin(a) * 48.0
				var pz := 1192.0 + cos(a) * 18.0
				var py := float(sampler.call("terrain_h", px, pz))
				var bh := float(rng.call("range_f", 5.2, 10.8)) * (0.62 + 0.38 * cos(a))
				_append_angular_coulee_crag(B_ebas, Vector3(px, py - 0.5, pz), bh * 0.75, bh * 0.88, bh * 0.65,
					a * 0.8 + float(i) * 0.5, i + 310, Color(0.14, 0.13, 0.16), Color(0.36, 0.34, 0.38))
				if i % 3 == 0:
					RrLook._append_terrain_drift(B_esnt, sampler, px - sin(a) * 8.0, pz - 7.5, 5.2, 3.6, 0.24, a,
						Color(0.90, 0.86, 0.78), Color(0.64, 0.58, 0.50))
			_commit_part(B_ebas, bas_mat, "WeytWarraBasaltGorgeButtresses", stats)
			_commit_part(B_esnt, sinter_mat, "EastBlissThermalSinterSeeps", stats)
			_spawn_steam(Vector3(1144.0, float(sampler.call("terrain_h", 1144.0, 1184.0)) + 2.0, 1184.0),
				Vector3(16.0, 2.0, 8.0), 55, 4.0, 8.5, Color(0.92, 0.94, 0.96, 0.18), "EastBlissSeepSteam")
			stats["steam_plumes"] = int(stats["steam_plumes"]) + 1


# ==============================================================================
# 3B. FIREBLISS 5-STAGE KLPLANT COHORTS (BEHIND `KRATOR_LPLANT_FIREBLISS`)
# ==============================================================================

func _populate_firebliss_lplant(station_id: String, sampler: RefCounted, spec: PackedStringArray, hero_ov: Dictionary, stats: Dictionary) -> void:
	if station_id == "mons":
		return # 5,485 m glaciated crater above timberline
	var active := KLPlantSwap.keys_for(spec, "fb.")
	if active.is_empty():
		return
	var sig := ",".join(active)
	if sig != _fb_lplant_sig:
		_fb_lplant_protos.clear()
		KLPlantSwap.swap_stage_meshes(_fb_lplant_protos, spec, "fb", 7)
		_fb_lplant_sig = sig
	if _fb_lplant_protos.is_empty():
		return

	var goals: Array = [] # [species, count, min_r, max_r, max_stage_idx]
	var center := Vector2.ZERO
	var bx: Vector4 = sampler.get("core_box")
	center = Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
	var pool_excls: Array = []
	match station_id:
		"vale":
			center = Vector2(-1150.0, -1350.0)
			if active.has("blisspine"): goals.append(["blisspine", 70, 18.0, 138.0, 4])
			if active.has("kanuka"): goals.append(["kanuka", 28, 12.0, 96.0, 4])
		"east":
			center = Vector2(1146.0, 1166.0)
			if active.has("blisspine"): goals.append(["blisspine", 85, 16.0, 145.0, 4])
			if active.has("kanuka"): goals.append(["kanuka", 24, 10.0, 92.0, 4])
		"glen":
			center = Vector2(-1202.0, 924.0)
			pool_excls = [
				Vector3(-1182.0, 956.0, 11.2),
				Vector3(-1212.0, 922.0, 14.0),
				Vector3(-1164.0, 924.0, 9.5),
				Vector3(-1236.0, 892.0, 12.2),
			]
			if active.has("kanuka"): goals.append(["kanuka", 48, 11.0, 88.0, 4])
			if active.has("silica_snag"): goals.append(["silica_snag", 26, 12.0, 78.0, 4])
		"glass":
			if active.has("blisspine"): goals.append(["blisspine", 24, 20.0, 140.0, 2])
		_:
			return
	if goals.is_empty():
		return

	var h_eye: Vector3 = hero_ov.get("eye", Vector3.ZERO)
	var h_tgt: Vector3 = hero_ov.get("target", Vector3.ZERO)
	var he2 := Vector2(h_eye.x, h_eye.z)
	var ht2 := Vector2(h_tgt.x, h_tgt.z)
	var hseg := ht2 - he2
	var hsl2 := maxf(hseg.length_squared(), 1.0)
	var rng := KRand.Stream.new(712400 + station_id.hash() % 9000)
	var stages := KLPlantSwap.STAGE_NAMES
	var placements := {}

	for g_v: Variant in goals:
		var g: Array = g_v
		var sp := str(g[0])
		var want := int(g[1])
		var r0 := float(g[2])
		var r1 := float(g[3])
		var st_max := int(g[4])
		var placed := 0
		var tries := 0
		while placed < want and tries < want * 10:
			tries += 1
			var ang := float(rng.call("next")) * TAU
			var rad := lerpf(r0, r1, sqrt(float(rng.call("next"))))
			var px := clampf(center.x + cos(ang) * rad, bx.x + 14.0, bx.z - 14.0)
			var pz := clampf(center.y + sin(ang) * rad, bx.y + 14.0, bx.w - 14.0)
			if hero_ov.has("eye") and hero_ov.has("target"):
				var hu := clampf((Vector2(px, pz) - he2).dot(hseg) / hsl2, 0.0, 1.0)
				if Vector2(px, pz).distance_to(he2 + hseg * hu) < 11.0 and hu < 0.72:
					continue
			var bad_pool := false
			for pe: Vector3 in pool_excls:
				if Vector2(px - pe.x, pz - pe.y).length() < pe.z:
					bad_pool = true
					break
			if bad_pool:
				continue
			var gh := float(sampler.call("terrain_h", px, pz))
			var wh := float(sampler.call("water_h", px, pz))
			if not is_finite(gh) or gh < wh + 0.15:
				continue
			var sl_deg := float(sampler.call("slope_deg", px, pz)) if sampler.has_method("slope_deg") else 0.0
			if sl_deg > 34.0:
				continue
			var st_i := (placed % (st_max + 1)) if placed < 15 else (int(float(rng.call("next")) * float(st_max + 1)) % (st_max + 1))
			var pkey: String = sp + ":" + str(stages[st_i])
			if not _fb_lplant_protos.has(pkey):
				continue
			if not placements.has(pkey):
				placements[pkey] = []
			var sc := 0.88 + float(rng.call("next")) * 0.28
			(placements[pkey] as Array).append(Transform3D(Basis(Vector3.UP, float(rng.call("next")) * TAU).scaled(Vector3.ONE * sc), Vector3(px, gh - 0.08, pz)))
			placed += 1

	var grp := Node3D.new()
	grp.name = "FireblissLPlant5StageFlora"
	_mvg_root.add_child(grp)
	var tot := 0
	for k_v: Variant in placements.keys():
		var k_s := str(k_v)
		var xfs: Array = placements[k_s]
		if xfs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = false
		mm.mesh = _fb_lplant_protos[k_s] as Mesh
		mm.instance_count = xfs.size()
		for ii in xfs.size():
			mm.set_instance_transform(ii, xfs[ii] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("FB_" + k_s).validate_node_name()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		grp.add_child(mmi)
		tot += xfs.size()
	stats["firebliss_lplant_placed"] = tot


# ==============================================================================
# 4. BAROMETRIC THIN-AIR TO GLACIOVOLCANIC ATMOSPHERES (SKY-HORIZON COUPLED!)
# ==============================================================================

func _sync_mvg_env(sky_obj: Object, env: Environment, biome_id: String, station_id: String, night_k: float) -> void:
	if env == null or sky_obj == null:
		return
	var day_k := clampf(1.0 - night_k, 0.0, 1.0)
	var sky_fog := Color(0.45, 0.55, 0.68).srgb_to_linear() * lerpf(1.0, 0.004, night_k)
	var lnow: Variant = sky_obj.get("look_now")
	if lnow is Dictionary and (lnow as Dictionary).has("fogC"):
		var fc: Array = (lnow as Dictionary)["fogC"]
		if fc.size() >= 3:
			sky_fog = Color(float(fc[0]), float(fc[1]), float(fc[2])).srgb_to_linear()

	# Drive KratorSky pressure so high-altitude `godthrone` (`0.09..0.41 atm`) & `icefield` (`0.71 atm`) render
	# authentic deep-indigo stratospheric zenith skies and visible daytime gas-giant rings!
	var target_p := -1.0
	if biome_id == "godthrone":
		if station_id == "summit":
			target_p = 0.11
		elif station_id in ["rim", "flank", "tube"]:
			target_p = 0.38
		else:
			target_p = 0.81
	elif biome_id == "copperglacier":
		target_p = 0.71 if station_id == "icefield" else 0.95
	elif biome_id == "firebliss":
		target_p = 0.81 if station_id == "mons" else 1.05
	if target_p > 0.0 and absf(float(sky_obj.get("pressure")) - target_p) > 0.02:
		sky_obj.set("pressure", target_p)
		sky_obj.call("_update")

	env.fog_enabled = true
	env.ambient_light_sky_contribution = lerpf(0.88, 0.16, night_k)
	env.volumetric_fog_enabled = false
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
	if biome_id == "godthrone" and station_id in ["summit", "rim", "flank", "tube"]:
		# Vacuum-thin stratospheric air: ultra-crisp 3.8 km horizons, stark directional shadows!
		env.fog_light_color = sky_fog
		env.fog_light_energy = lerpf(0.65, 0.04, night_k)
		env.fog_sun_scatter = lerpf(0.04, 0.0, night_k)
		env.fog_density = 0.00003
		env.fog_aerial_perspective = 0.0
		env.ambient_light_energy = lerpf(0.94, 0.92, night_k)
	elif biome_id == "copperglacier":
		var cg_day := Color(0.62, 0.76, 0.86).srgb_to_linear()
		env.fog_light_color = sky_fog.lerp(cg_day, 0.18 * day_k)
		env.fog_light_energy = lerpf(0.78, 0.06, night_k)
		env.fog_sun_scatter = lerpf(0.10, 0.0, night_k)
		env.fog_density = lerpf(0.00008 if station_id == "icefield" else 0.00016, 0.00005, night_k)
		env.fog_aerial_perspective = lerpf(0.08, 0.0, night_k)
		env.ambient_light_energy = lerpf(1.02, 0.96, night_k)
	else:
		var fb_day := Color(0.66, 0.70, 0.74).srgb_to_linear()
		env.fog_light_color = sky_fog.lerp(fb_day, 0.18 * day_k)
		env.fog_light_energy = lerpf(0.80, 0.06, night_k)
		env.fog_sun_scatter = lerpf(0.12, 0.0, night_k)
		env.fog_density = lerpf(0.00024 if station_id == "glen" else 0.00016, 0.00006, night_k)
		env.fog_aerial_perspective = lerpf(0.10, 0.0, night_k)
		env.ambient_light_energy = lerpf(1.02, 0.96, night_k)
