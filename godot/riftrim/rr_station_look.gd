extends Node3D
## RIFT RIM THREE-SUBBIOME PUNCH-UP, DIVERSIFICATION & NATIVE FAUNA PASS (`godot/riftrim/rr_station_look.gd`).
## Keeps the North, South, and West Rift Rim sharply distinct in silhouette, palette, water, geology, atmosphere,
## 5-stage alien flora, and native wildlife (`biomes/riftrim/PLAN.md` §1–§9):
##
##   1. NORTH RIFT RIM — "THE GLASS RIM" (`lakes`, `hearths` · 0.97–1.00 atm, Dsc +1..+2 °C):
##      - Vertical translucent teal-glass Frost Frill spires (25–38 m, lit from inside) & forked Bell Firs over cold
##        teal-violet algal paternoster lakes (`rr_rim_water.gdshader` Mode 0), 3–6 m jointed translucent Glass Canes &
##        algal stromatolite domes in the shallows, Lenswort optical-window cushions, Starberry & teal-orange Prism Heath;
##        plus steaming 3D geyserite/sulfur/iron geothermal pools (`Mode 1`), glowing ember-mats & winter snow banks on
##        `hearths` ringed by the snow-edged Glass Forest.
##      - North-Rim Native Fauna: `prism-skimmer`, `bell-horn-stag` (crystal antlers), `wall-fowler-cragwing`.
##
##   2. SOUTH RIFT RIM — "THE BLACK RIM" (`barrens`, `pass` · 0.58–0.88 atm, ET/HF -4..-23 °C):
##      - Low heat-drinking black-violet fields of heliotropic Sun Rosettes (all tilted together toward the sun!),
##        wind-vaned translucent rust-crimson Sailwort slopes (aligned edge-on to the rim gale!), crimson Cushion Anemones,
##        translucent bone-ivory Rimroot pagodas, and lone 3–5.4 m Lantern Lobelia spires whose cores glow ice-blue at
##        night; planar 58° glazed pseudotachylite fault-mirror tors, black boulders crusted in iridescent violet Iris
##        Lichen, crimson-violet Snowblood snow drifts, frozen rock-flour tarns (`Mode 2`), and on `pass` Dalab's Ancient
##        tunnel rock-cut adit portal with 7 glowing blue Tungang signal lamps & switchback road cairns.
##      - South-Rim Native Fauna: `black-sun-basker`, `frost-wool-strider`, `lobelia-night-hunter`.
##
##   3. WEST RIFT HIGHLAND — "THE VEILED RIM" (`escarpment`, `gorge` · 1.32–1.54 atm, Cfa/Csb +15..+22 °C):
##      - Thick orographic cloud-belt fog & cataract gorge spray, leaning Mist Frills streaming metres-long copper-gold
##        Veil Thread curtains, summer moss-green & autumn violet-gold Lobe Larches, Dalab's planted stripped-bark Cork
##        Oak & Spiral Aloe / grain patchwork, water-filled Mist Cup bromeliad tanks glinting with pooled water, copper
##        Moor Sponge peat bogs (`Mode 3`), Chimes Gorge whitewater cascades (`Mode 4`), and weathered Chimes terrace
##        signal-chime posts.
##      - West-Rim Native Fauna: `veil-drake-glider`, `dalab-pack-saurian`, `mist-cup-drinker`.

const RrRimFlora := preload("res://riftrim/rr_rim_flora.gd")
const RrFauna := preload("res://riftrim/rr_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const RfLook := preload("res://rift/rf_station_look.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const RimWaterShader := preload("res://shaders/rr_rim_water.gdshader")
const KRand := preload("res://tests/rand/krand.gd")

var _tex_cache := {}
var _flora_ready := false
var _flora_protos := {}
var _flora_by_species := {}
var _flora_mats := {}
var _fauna: RefCounted = null
var _rr_root: Node3D = null
var _puff_tex: ImageTexture = null
var _mote_tex: ImageTexture = null
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _active_station := ""
var _active_rim := ""
var _water_mats: Array[ShaderMaterial] = []
var _ember_mats: Array[StandardMaterial3D] = []
var _beacon_lights: Array[OmniLight3D] = []
var _fog_mats: Array[FogMaterial] = []
var _lamp_mat: StandardMaterial3D = null
var last_stats := {}


func _ready() -> void:
	_rr_root = Node3D.new()
	_rr_root.name = "RiftRimThreeWorldsPass"
	add_child(_rr_root)
	set_process(true)


static func rim_for_station(station_id: String) -> String:
	match station_id:
		"lakes", "hearths":
			return "north"
		"barrens", "pass":
			return "south"
		"escarpment", "gorge":
			return "west"
	return "west"


func clear_pass() -> void:
	_active_sampler = null
	_active_cam = null
	_active_station = ""
	_active_rim = ""
	_water_mats.clear()
	_ember_mats.clear()
	_beacon_lights.clear()
	_fog_mats.clear()
	if _fauna != null:
		_fauna.call("clear_fauna")
	if _rr_root != null:
		for ch: Node in _rr_root.get_children():
			_rr_root.remove_child(ch)
			ch.queue_free()
		_rr_root.visible = false
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var env := (sky_v as Object).get("env") as Environment
			env.volumetric_fog_enabled = false
			env.fog_aerial_perspective = 0.0
			env.fog_light_energy = 0.85


func _process(delta: float) -> void:
	if _rr_root == null or not _rr_root.visible:
		return
	var cam_pos := _active_cam.global_position if (_active_cam != null and is_instance_valid(_active_cam)) else Vector3.ZERO
	if _fauna != null:
		_fauna.call("step", clampf(delta, 0.0, 0.1), _active_sampler, cam_pos)

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			if _fauna != null:
				_fauna.call("set_diurnal_glow", night_k)
			if _flora_mats.has("lobelia_blue_glow"):
				(_flora_mats["lobelia_blue_glow"] as StandardMaterial3D).emission_energy_multiplier = lerpf(0.38, 3.25, night_k)
			if _flora_mats.has("violet_glass_bud"):
				(_flora_mats["violet_glass_bud"] as StandardMaterial3D).emission_energy_multiplier = lerpf(0.50, 1.85, night_k)
			if _lamp_mat != null:
				_lamp_mat.emission_energy_multiplier = lerpf(1.35, 4.60, night_k)
			for em: StandardMaterial3D in _ember_mats:
				if em != null:
					em.emission_energy_multiplier = lerpf(0.06, 1.85, night_k)
			for bl: OmniLight3D in _beacon_lights:
				if bl != null and is_instance_valid(bl):
					var base_e := float(bl.get_meta("night_e", 2.4))
					bl.light_energy = lerpf(0.12, base_e, night_k)
			for wm: ShaderMaterial in _water_mats:
				if wm != null:
					wm.set_shader_parameter("night_glow", night_k)
			if (sky_v as Object).get("env") is Environment:
				_sync_rim_env((sky_v as Object).get("env") as Environment, _active_rim, _active_station, night_k)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	if not _flora_ready:
		_flora_ready = true
		RrRimFlora.build_prototypes(_flora_protos, _flora_by_species)
		_flora_mats = RrRimFlora.dress_materials(_flora_protos, repo, _tex_cache, 0.34)
	if _fauna == null:
		_fauna = RrFauna.new()
	_fauna.call("ensure_prototypes", repo + "/core/materials/library/", Callable(self, "_tex"))
	if _puff_tex == null:
		_puff_tex = RfLook._build_radial_alpha_texture(64, 2.1)
	if _mote_tex == null:
		_mote_tex = RfLook._build_radial_alpha_texture(32, 3.4)
	if _lamp_mat == null:
		_lamp_mat = StandardMaterial3D.new()
		_lamp_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_lamp_mat.vertex_color_use_as_albedo = true
		_lamp_mat.albedo_color = Color(0.84, 0.96, 1.0)
		_lamp_mat.roughness = 0.16
		_lamp_mat.emission_enabled = true
		_lamp_mat.emission = Color(0.36, 0.76, 1.0)
		_lamp_mat.emission_energy_multiplier = 1.85


func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_rr_root.visible = true
	_active_sampler = sampler
	_active_cam = cam
	_active_station = station_id
	_active_rim = rim_for_station(station_id)

	var lib_dir := _repo_root() + "/core/materials/library/"
	var stats := {
		"station": station_id,
		"rim": _active_rim,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"items_hidden_legacy": 0,
		"water_surfaces_built": 0,
		"landforms_built": 0,
		"atmos_volumes": 0,
		"rim_trees": 0,
		"rim_clusters": 0,
		"north_trees": 0,
		"south_trees": 0,
		"west_trees": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
		"fauna_north_count": 0,
		"fauna_south_count": 0,
		"fauna_west_count": 0,
	}

	_dress_buckets(_active_rim, station_id, world_root, lib_dir, stats)
	_dress_items(_active_rim, station_id, world_root, lib_dir, stats)
	var water_info := _build_and_dress_water(_active_rim, station_id, world_root, sampler, lib_dir, stats)
	var water_sites: Array = water_info["water_sites"]
	var shallow_sites: Array = water_info["shallow_sites"]
	_build_rim_landforms_and_atmosphere(_active_rim, station_id, sampler, lib_dir, shallow_sites, stats)
	_populate_rim_flora(_active_rim, station_id, sampler, shallow_sites, stats)

	var f_stats: Dictionary = _fauna.call("populate_station", _active_rim, station_id, _rr_root, sampler, water_sites)
	stats["fauna_total"] = int(f_stats.get("total", 0))
	stats["fauna_species"] = int(f_stats.get("species_count", 0))
	var by_sp: Dictionary = f_stats.get("by_species", {})
	stats["fauna_by_species"] = by_sp
	var n_cnt := 0
	var s_cnt := 0
	var w_cnt := 0
	for sp_k: String in by_sp.keys():
		if sp_k in RrFauna.NORTH_SPECIES:
			n_cnt += int(by_sp[sp_k])
		elif sp_k in RrFauna.SOUTH_SPECIES:
			s_cnt += int(by_sp[sp_k])
		else:
			w_cnt += int(by_sp[sp_k])
	stats["fauna_north_count"] = n_cnt
	stats["fauna_south_count"] = s_cnt
	stats["fauna_west_count"] = w_cnt
	stats["fauna_anchors"] = (_fauna.get("species_anchors") as Dictionary).duplicate()

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 15.0
			var nk := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_rim_env((sky_v as Object).get("env") as Environment, _active_rim, station_id, nk)

	last_stats = stats
	return stats


# ==============================================================================
# 1. CURATED UNOBSTRUCTED HERO VIEWS & SCENIC POIS FOR ALL 6 RIFT RIM STATIONS
# ==============================================================================

static func _find_lakes_hero_view(sampler: RefCounted) -> Dictionary:
	# Upper Glass-Rim Plateau Paternoster Tarn shore `(60, 2144)` looking NW across the rock-rimmed Cold Algal Tarn `(36, 2116)`,
	# 3-6 m translucent Glass Canes, teal-violet Stromatolites, 25-38 m inner-lit Frost Frills & Bell Firs!
	var ex := 60.0
	var ez := 2144.0
	var tx := 22.0
	var tz := 2096.0
	var eg := float(sampler.call("terrain_h", ex, ez))
	var ut_wy := float(sampler.call("terrain_h", 36.0, 2116.0)) + 0.55
	return {"eye": Vector3(ex, maxf(eg, ut_wy) + 4.8, ez), "target": Vector3(tx, ut_wy + 2.4, tz)}


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	match station_id:
		"lakes":
			return _find_lakes_hero_view(sampler)
		"hearths":
			# Overlook the steaming turquoise Old Hearth sinter pool `(16, -7)`, 3D basaltic-peat Ember-Mats, Winter Snow Drifts & Glass Forest!
			var ex_h := -14.0
			var ez_h := 22.0
			var eg_h := float(sampler.call("terrain_h", ex_h, ez_h))
			var tx_h := 36.0
			var tz_h := -34.0
			var tg_h := float(sampler.call("terrain_h", tx_h, tz_h))
			return {"eye": Vector3(ex_h, eg_h + 4.2, ez_h), "target": Vector3(tx_h, tg_h + 3.8, tz_h)}
		"barrens":
			# Gentle SW bench `(2856, 296)` looking N27°E straight toward Esper's ringed gas giant across the Black-Rim Showcase Garden!
			var ex_b := 2856.0
			var ez_b := 296.0
			var eg_b := float(sampler.call("terrain_h", ex_b, ez_b))
			var tx_b := 2914.0
			var tz_b := 184.0
			var tg_b := float(sampler.call("terrain_h", tx_b, tz_b))
			return {"eye": Vector3(ex_b, eg_b + 3.4, ez_b), "target": Vector3(tx_b, tg_b + 16.5, tz_b)}
		"pass":
			# Stone switchback road approach 46 m down from Dalab's Ancient Tunnel Portal `(376, -1756)` & 7 glowing blue Tungang signal lamps!
			var ex_p := 348.0
			var ez_p := -1712.0
			var eg_p := float(sampler.call("terrain_h", ex_p, ez_p))
			var tx_p := 378.0
			var tz_p := -1760.0
			var tg_p := float(sampler.call("terrain_h", tx_p, tz_p))
			return {"eye": Vector3(ex_p, eg_p + 4.2, ez_p), "target": Vector3(tx_p, tg_p + 3.8, tz_p)}
		"escarpment":
			# Veiled-Rim Cloud Belt: leaning Mist Frills draped in copper-gold Veil Thread, autumn violet-gold Lobe Larches & Mist Cups!
			return RfLook._find_clear_hero_view(sampler, Vector2(cx - 64.0, cz + 56.0), Vector2(cx + 52.0, cz - 48.0), 5.6, 6.8)
		"gorge":
			# Chimes Cataract Gorge shoulder: terrain-hugging whitewater cascades, weathered Chimes signal posts, Dalab Cork Oaks & Mist Frills!
			var ex_g := cx - 36.0
			var ez_g := cz - 30.0
			var tx_g := cx - 8.0
			var tz_g := cz + 26.0
			var eg_g := float(sampler.call("terrain_h", ex_g, ez_g))
			var tg_g := float(sampler.call("terrain_h", tx_g, tz_g))
			return {"eye": Vector3(ex_g, eg_g + 5.2, ez_g), "target": Vector3(tx_g, tg_g + 2.6, tz_g)}
	return {}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	var out: Array = []
	if sampler == null:
		return out
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var rim := rim_for_station(station_id)
	if rim == "north":
		var ey := float(sampler.call("terrain_h", cx - 28.0, cz + 34.0)) + 4.5
		var ty := float(sampler.call("terrain_h", cx + 32.0, cz - 28.0)) + 9.0
		out.append({
			"label": "Glass-Rim Frost Frills, Bell Firs & Glass-Antlered Stags",
			"eye": Vector3(cx - 28.0, ey, cz + 34.0),
			"target": Vector3(cx + 32.0, ty, cz - 28.0),
		})
	elif rim == "south":
		var ey2 := float(sampler.call("terrain_h", cx - 42.0, cz - 24.0)) + 3.8
		var ty2 := float(sampler.call("terrain_h", cx + 28.0, cz + 22.0)) + 2.8
		out.append({
			"label": "Black-Rim Heliotropic Sun Rosettes, Sailwort & Nocturnal Lantern Lobelias",
			"eye": Vector3(cx - 42.0, ey2, cz - 24.0),
			"target": Vector3(cx + 28.0, ty2, cz + 22.0),
		})
	else:
		var ey3 := float(sampler.call("terrain_h", cx + 36.0, cz - 34.0)) + 5.0
		var ty3 := float(sampler.call("terrain_h", cx - 38.0, cz + 32.0)) + 6.5
		out.append({
			"label": "Veiled-Rim Copper Veil Threads, Autumn Lobe Larches & Dalab Patchwork",
			"eye": Vector3(cx + 36.0, ey3, cz - 34.0),
			"target": Vector3(cx - 38.0, ty3, cz + 32.0),
		})
	return out


# ==============================================================================
# 2. DRESS EXPORTED BUCKETS & ITEMS ONTO 1K PBR + RIM-SPECIFIC PALETTES
# ==============================================================================

func _bind_rim_bark(sm: ShaderMaterial, slot: String, lib_dir: String) -> void:
	if slot == "" or sm.shader != KratorBiome.BARK:
		return
	var folder := "bark.frill.ribbed"
	var norm_ext := "jpg"
	var desat := 1.15
	var n_scale := 1.22
	var r_lift := 0.10
	var irid := false
	var ir_a := Vector3.ONE
	var ir_b := Vector3.ONE
	var silk := 0.08
	match slot:
		"frost_frill":
			folder = "bark.frill.ribbed"; desat = 1.32; r_lift = 0.05; silk = 0.52; irid = true
			ir_a = Vector3(0.80, 1.16, 1.12); ir_b = Vector3(1.20, 0.86, 1.34)
		"mist_frill":
			folder = "bark.frill.ribbed"; desat = 1.24; r_lift = 0.10; silk = 0.24; irid = true
			ir_a = Vector3(1.10, 0.98, 0.82); ir_b = Vector3(0.88, 1.10, 1.12)
		"bell_birch":
			folder = "bark.birch"; desat = 0.72; r_lift = 0.14
		"lobe_rag":
			folder = "bark.ragbark"; desat = 1.15; r_lift = 0.14
		"dalab_cork":
			folder = "bark.cork"; desat = 1.05; r_lift = 0.16; n_scale = 1.28
		"juniper":
			folder = "bark.juniper"; norm_ext = "png"; desat = 1.05; r_lift = 0.16
		"tor_granite":
			folder = "rock.granite.tor"; desat = 0.85; r_lift = 0.16
		"black_quartz":
			folder = "ground.quartzite.black"; desat = 0.85; r_lift = 0.08; irid = true
			ir_a = Vector3(0.94, 0.90, 1.12); ir_b = Vector3(1.18, 0.88, 1.28)
		"iris_rock":
			folder = "rock.lichen.iris"; desat = 0.45; r_lift = 0.12; irid = true
			ir_a = Vector3(0.92, 0.86, 1.18); ir_b = Vector3(1.28, 0.84, 1.36)
		"geyserite":
			folder = "stone.geyserite"; desat = 1.10; r_lift = 0.10
		"algal_bed":
			folder = "ground.lakebed.algal"; desat = 0.90; r_lift = 0.06; irid = true
			ir_a = Vector3(0.82, 1.16, 1.12); ir_b = Vector3(1.24, 0.82, 1.36)
		"sphagnum":
			folder = "ground.sphagnum"; desat = 0.75; r_lift = 0.18
		_:
			return
	sm.set_shader_parameter("silk_back_k", silk)
	var at := _tex(lib_dir + folder + "/albedo.jpg", "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at); sm.set_shader_parameter("has_tex", true); sm.set_shader_parameter("desat_gain", desat)
	var nt := _tex(lib_dir + folder + "/normal." + norm_ext, "normal")
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt); sm.set_shader_parameter("has_normal", true); sm.set_shader_parameter("normal_scale", n_scale)
	var rt := _tex(lib_dir + folder + "/roughness.png", "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt); sm.set_shader_parameter("has_rough", true); sm.set_shader_parameter("rough_lift", r_lift)
	if irid:
		sm.set_shader_parameter("mode", 1)
		sm.set_shader_parameter("irid_a", ir_a)
		sm.set_shader_parameter("irid_b", ir_b)


func _dress_buckets(rim: String, _station_id: String, world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets == null:
		return
	for ch: Node in buckets.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
		var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + mi.name).to_lower()
		var orig_mat := mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
		if not (orig_mat is ShaderMaterial):
			continue
		var sm := (orig_mat as ShaderMaterial).duplicate() as ShaderMaterial
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("dream_k", 0.55 if rim == "west" else 0.30)
		var slot := "juniper"
		if nm.contains("barkf"):
			slot = "frost_frill"
		elif nm.contains("barkm"):
			slot = "mist_frill"
		elif nm.contains("barkb"):
			slot = "bell_birch"
		elif nm.contains("barkl"):
			slot = "lobe_rag"
		elif nm.contains("cork"):
			slot = "dalab_cork"
		_bind_rim_bark(sm, slot, lib_dir)
		mi.material_override = sm
		stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


func _dress_items(rim: String, station_id: String, world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
	var items := world_root.get_node_or_null("Items")
	if items == null:
		return
	var mat_cache := {}
	for ch: Node in items.get_children():
		var mmi := ch as MultiMeshInstance3D
		if mmi == null or not mmi.visible or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var meta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
		var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + mmi.name).to_lower()
		# Cull legacy Rift floor primary-colored Easter-egg balls (`rift/pod`), orphan floating canopy `riftrim/veil` curtains, and flat octagonal `hember` cutouts
		if nm.contains("rift/pod") or nm.contains("/pod@") or nm.contains("riftrim/veil"):
			mmi.visible = false
			stats["items_hidden_legacy"] = int(stats["items_hidden_legacy"]) + 1
			continue
		if station_id == "hearths" and nm.contains("hember"):
			# Hide flat low-poly octagonal `hember` decals; replaced below by sculpted 3D basaltic-peat Ember-Mat fissure collars!
			mmi.visible = false
			stats["items_hidden_legacy"] = int(stats["items_hidden_legacy"]) + 1
			continue
		if station_id == "hearths":
			_prune_instances_inside_pools(mmi)
		if station_id == "hearths" and nm.contains("htallow"):
			var tmat := StandardMaterial3D.new()
			tmat.cull_mode = BaseMaterial3D.CULL_DISABLED
			tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tmat.albedo_color = Color(0.72, 0.56, 0.36, 0.78)
			var wtx := _tex(lib_dir + "organic.tube.waxy/albedo.jpg", "albedo")
			if wtx != null:
				tmat.albedo_texture = wtx
			tmat.roughness = 0.28
			tmat.emission_enabled = true
			tmat.emission = Color(0.86, 0.42, 0.14)
			tmat.emission_energy_multiplier = 0.22
			mmi.material_override = tmat
			_ember_mats.append(tmat)
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue
		if nm.contains("riftrim/lens") and _flora_mats.has("translucent_glass_cane"):
			mmi.material_override = _flora_mats["translucent_glass_cane"]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		var orig_mat := mmi.material_override
		if not (orig_mat is ShaderMaterial):
			continue
		var orig_sm := orig_mat as ShaderMaterial
		var slot := ""
		if nm.contains("boulder") or nm.contains("stone"):
			slot = "iris_rock" if rim == "south" else "tor_granite"
		elif nm.contains("dome"):
			slot = "algal_bed"
		elif nm.contains("sponge"):
			slot = "sphagnum"
		elif nm.contains("cushion") or nm.contains("hcoal"):
			slot = "black_quartz"
		elif nm.contains("hstalk") or nm.contains("hfoot") or nm.contains("hdead") or nm.contains("bract"):
			slot = "geyserite"
		var ckey := "%d|%s|%s" % [orig_sm.get_instance_id(), slot, rim]
		if not mat_cache.has(ckey):
			var dsm := orig_sm.duplicate() as ShaderMaterial
			dsm.set_shader_parameter("srgb_vcol", false)
			dsm.set_shader_parameter("dream_k", 0.45 if rim == "west" else 0.25)
			if slot != "" and dsm.shader == KratorBiome.BARK:
				_bind_rim_bark(dsm, slot, lib_dir)
			elif dsm.shader == KratorBiome.FOLIAGE:
				if nm.contains("/fin") and rim == "north":
					dsm.set_shader_parameter("back_light", 0.95)
					dsm.set_shader_parameter("petal_irid", Vector4(0.76, 1.18, 1.24, 0.48))
				elif nm.contains("veil") or nm.contains("drip") or nm.contains("finm"):
					dsm.set_shader_parameter("back_light", 0.78)
				else:
					dsm.set_shader_parameter("back_light", 0.58)
			mat_cache[ckey] = dsm
		mmi.material_override = mat_cache[ckey]
		stats["items_dressed"] = int(stats["items_dressed"]) + 1


# ==============================================================================
# 3. STAIRCASE-OF-LAKES, THERMAL POOLS, FROZEN TARNS & CATARACT WATER BUILDER
# ==============================================================================

func _make_rim_water_mat(mode_i: int, lib_dir: String, mineral_i := 0, flow := Vector2(1.0, 0.0)) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = RimWaterShader
	sm.set_shader_parameter("water_mode", mode_i)
	sm.set_shader_parameter("mineral_kind", mineral_i)
	sm.set_shader_parameter("flow_dir", flow)
	var folder := "ground.lakebed.algal" if mode_i == 0 else ("ice.glacier" if mode_i == 2 else "stone.geyserite")
	var ma := _tex(lib_dir + folder + "/albedo.jpg", "albedo")
	var mn := _tex(lib_dir + folder + "/normal.jpg", "normal")
	if ma != null:
		sm.set_shader_parameter("mat_albedo", ma)
		sm.set_shader_parameter("has_mat_tex", true)
	if mn != null:
		sm.set_shader_parameter("mat_normal", mn)
	_water_mats.append(sm)
	return sm


static func _build_disc_water_mesh(ctr: Vector3, rx: float, rz: float, nu := 28, nr := 6) -> ArrayMesh:
	var B := RfGeo._new_buf()
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var stride := nu + 1
	for j in range(nr + 1):
		var t := float(j) / float(nr)
		for i in range(nu + 1):
			var u := float(i) / float(nu)
			var a := u * TAU
			V.append(ctr + Vector3(cos(a) * rx * t, 0.0, sin(a) * rz * t))
			N.append(Vector3.UP)
			UV0.append(Vector2(0.5 + 0.5 * cos(a) * t, 0.5 + 0.5 * sin(a) * t))
			C.append(Color.WHITE)
	for j in nr:
		for i in nu:
			var a0 := j * stride + i
			var b0 := a0 + 1
			var c0 := a0 + stride
			var d0 := c0 + 1
			RfGeo._tri(B, a0, b0, d0, Vector3.UP)
			RfGeo._tri(B, a0, d0, c0, Vector3.UP)
	return RfGeo._commit_mesh(B, false)


static func _prune_instances_inside_pools(mmi: MultiMeshInstance3D) -> void:
	var mm := mmi.multimesh
	if mm == null or mm.instance_count <= 0:
		return
	var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
	var buf := mm.buffer
	var pools := [Vector3(16.0, -7.0, 11.2), Vector3(-72.0, 24.0, 8.2), Vector3(78.0, -22.0, 8.8)]
	var keep := PackedInt32Array()
	for i in mm.instance_count:
		var o := i * stride
		if o + 11 >= buf.size():
			break
		var wx := mmi.position.x + buf[o + 3]
		var wz := mmi.position.z + buf[o + 11]
		var inside := false
		for p: Vector3 in pools:
			if (wx - p.x) * (wx - p.x) + (wz - p.y) * (wz - p.y) < p.z * p.z:
				inside = true
				break
		if not inside:
			keep.append(i)
	if keep.size() < mm.instance_count and keep.size() > 0:
		var nb := PackedFloat32Array()
		nb.resize(keep.size() * stride)
		for ki in keep.size():
			var src := keep[ki] * stride
			var dst := ki * stride
			for s in stride:
				nb[dst + s] = buf[src + s]
		mm.instance_count = keep.size()
		mm.buffer = nb


static func _append_tarn_dam_collar(B_dam: Dictionary, sampler: RefCounted, cx_t: float, cz_t: float,
		wy: float, rx: float, rz: float, c_top: Color, c_bot: Color, nu := 28) -> void:
	var V: PackedVector3Array = B_dam["v"]
	var N: PackedVector3Array = B_dam["n"]
	var UV0: PackedVector2Array = B_dam["uv"]
	var C: PackedColorArray = B_dam["c"]
	var base := V.size()
	var rings := [
		[0.92, -0.35, c_bot],
		[1.03, 0.22, c_top],
		[1.22, -0.15, c_top.lerp(c_bot, 0.45)],
		[1.56, -4.40, c_bot],
	]
	var stride := nu + 1
	for r_i in rings.size():
		var rk := float(rings[r_i][0])
		var dy := float(rings[r_i][1])
		var rc: Color = rings[r_i][2]
		for i in range(nu + 1):
			var u := float(i) / float(nu)
			var a := u * TAU
			var wob := 1.0 + 0.06 * sin(a * 5.0 + cx_t * 0.1)
			var px := cx_t + cos(a) * rx * rk * wob
			var pz := cz_t + sin(a) * rz * rk * wob
			var gh := float(sampler.call("terrain_h", px, pz))
			var py := wy + dy
			if r_i == 2:
				py = maxf(gh + 0.12, wy - 0.12)
			elif r_i == 3:
				py = minf(gh, wy) - 3.6
			V.append(Vector3(px, py, pz))
			N.append(Vector3(cos(a) * 0.45, 0.89, sin(a) * 0.45).normalized())
			UV0.append(Vector2(u * 6.0, float(r_i) * 0.6))
			C.append(rc)
	for r_i in rings.size() - 1:
		for i in nu:
			var a0 := base + r_i * stride + i
			var b0 := a0 + 1
			var c0 := a0 + stride
			var d0 := c0 + 1
			RfGeo._tri(B_dam, a0, b0, d0, Vector3.UP)
			RfGeo._tri(B_dam, a0, d0, c0, Vector3.UP)


func _spawn_beacon_light(pos: Vector3, col: Color, night_energy: float, rng_m: float, nm: String) -> void:
	var ol := OmniLight3D.new()
	ol.name = nm
	ol.position = pos
	ol.light_color = col
	ol.light_energy = 0.15
	ol.omni_range = rng_m
	ol.omni_attenuation = 1.35
	ol.shadow_enabled = false
	ol.set_meta("night_e", night_energy)
	_rr_root.add_child(ol)
	_beacon_lights.append(ol)


func _build_and_dress_water(rim: String, station_id: String, world_root: Node3D,
		sampler: RefCounted, lib_dir: String, stats: Dictionary) -> Dictionary:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var water_sites: Array = []
	var shallow_sites: Array = []

	# Dress any existing Water node if present
	var wnode := world_root.get_node_or_null("Water")
	if wnode != null and wnode.get_child_count() > 0:
		var wm0 := _make_rim_water_mat(0 if rim == "north" else (2 if rim == "south" else 3), lib_dir)
		for ch: Node in wnode.get_children():
			if ch is MeshInstance3D:
				(ch as MeshInstance3D).material_override = wm0
				stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1

	if station_id == "lakes":
		# 1A. Upper Glass-Rim Plateau Paternoster Tarn `(36, 2116)` with 3D Granite Moraine Dam Collar!
		var ut_x := 36.0
		var ut_z := 2116.0
		var ut_rx := 29.0
		var ut_rz := 21.0
		var ut_wy := float(sampler.call("terrain_h", ut_x, ut_z)) + 0.55
		var ut_dm := _build_disc_water_mesh(Vector3(ut_x, ut_wy, ut_z), ut_rx, ut_rz)
		var ut_mi := MeshInstance3D.new()
		ut_mi.name = "UpperGlassPaternosterTarn"
		ut_mi.mesh = ut_dm
		ut_mi.material_override = _make_rim_water_mat(0, lib_dir)
		_rr_root.add_child(ut_mi)
		stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1
		for ai2 in 16:
			var aa2 := float(ai2) / 16.0 * TAU
			var rf := 0.72 + 0.18 * float(ai2 % 3) / 2.0
			var sx_u := ut_x + cos(aa2) * ut_rx * rf
			var sz_u := ut_z + sin(aa2) * ut_rz * rf
			shallow_sites.append(Vector3(sx_u, ut_wy - 0.22, sz_u))
			if ai2 % 2 == 0:
				water_sites.append(Vector3(ut_x + cos(aa2) * ut_rx * 0.45, ut_wy, ut_z + sin(aa2) * ut_rz * 0.45))
		var B_udam := RfGeo._new_buf()
		_append_tarn_dam_collar(B_udam, sampler, ut_x, ut_z, ut_wy, ut_rx, ut_rz, Color(0.54, 0.60, 0.64), Color(0.30, 0.34, 0.38))
		var m_udam := RfGeo._commit_mesh(B_udam, false)
		if m_udam != null:
			var dmat_u := ShaderMaterial.new(); dmat_u.shader = KratorBiome.BARK; dmat_u.set_shader_parameter("srgb_vcol", false)
			_bind_rim_bark(dmat_u, "tor_granite", lib_dir)
			var mi_udam := MeshInstance3D.new(); mi_udam.name = "UpperTarnMoraineSill"; mi_udam.mesh = m_udam; mi_udam.material_override = dmat_u
			_rr_root.add_child(mi_udam)

		# 1B. Seamless per-vertex surface mesh across the N-Rim Algal Outlet River (`wh > gh - 0.45`)!
		var B_lake := RfGeo._new_buf()
		var V: PackedVector3Array = B_lake["v"]
		var N: PackedVector3Array = B_lake["n"]
		var UV0: PackedVector2Array = B_lake["uv"]
		var C: PackedColorArray = B_lake["c"]
		var step_w := 6.0
		var nx := int(floor((bx.z - bx.x) / step_w))
		var nz := int(floor((bx.w - bx.y) / step_w))
		for j in nz:
			for i in nx:
				var x0 := bx.x + float(i) * step_w
				var z0 := bx.y + float(j) * step_w
				var x1 := x0 + step_w
				var z1 := z0 + step_w
				var xm := 0.5 * (x0 + x1)
				var zm := 0.5 * (z0 + z1)
				var ghm := float(sampler.call("terrain_h", xm, zm))
				var whm := float(sampler.call("water_h", xm, zm))
				if whm > ghm - 0.45 and whm > 3100.0:
					var base := V.size()
					for crn: Vector2 in [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]:
						var cw := float(sampler.call("water_h", crn.x, crn.y))
						var wy_v := cw if cw > 3100.0 else maxf(whm, 3264.02)
						V.append(Vector3(crn.x, wy_v, crn.y))
						N.append(Vector3.UP)
						UV0.append(Vector2(crn.x * 0.05, crn.y * 0.05))
						C.append(Color.WHITE)
					RfGeo._tri(B_lake, base, base + 1, base + 2, Vector3.UP)
					RfGeo._tri(B_lake, base, base + 2, base + 3, Vector3.UP)
					var depth := whm - ghm
					if depth > 0.25 and water_sites.size() < 24 and ((i + j) % 2 == 0):
						water_sites.append(Vector3(xm, whm, zm))
					if depth >= -0.05 and depth <= 1.65 and ((i * 3 + j) % 2 == 0):
						shallow_sites.append(Vector3(xm, ghm, zm))
		var ml := RfGeo._commit_mesh(B_lake, false)
		if ml != null:
			var mil := MeshInstance3D.new()
			mil.name = "NorthRimAlgalLakeWater"
			mil.mesh = ml
			mil.material_override = _make_rim_water_mat(0, lib_dir)
			_rr_root.add_child(mil)
			stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1

		# 2. Hanging-Valley Lip Waterfall Ribbon (`z ~ 2360..2428`) plunging off the North Rim into the Rift Trough!
		var lip_x := cx + 22.0
		var lip_z := 2368.0
		var lip_y := maxf(float(sampler.call("water_h", lip_x, lip_z - 16.0)), float(sampler.call("terrain_h", lip_x, lip_z)))
		var B_fall := RfGeo._new_buf()
		var fall_pts := []
		var fall_rads := []
		var fall_cols := []
		for fi in 8:
			var fu := float(fi) / 7.0
			var fz := lerpf(lip_z - 8.0, bx.w - 4.0, fu)
			var fy := maxf(float(sampler.call("terrain_h", lip_x, fz)) + 0.55, lip_y - pow(fu, 1.55) * 95.0)
			fall_pts.append(Vector3(lip_x, fy, fz))
			fall_rads.append(lerpf(7.5, 11.5, fu))
			fall_cols.append(Color.WHITE)
		RfGeo._add_tube(B_fall, fall_pts, fall_rads, fall_cols, 10, 1.0, 0.2, 1.0, 1.0, 0.0)
		var mf := RfGeo._commit_mesh(B_fall, false)
		if mf != null:
			var mif := MeshInstance3D.new()
			mif.name = "HangingValleyCataractPlunge"
			mif.mesh = mf
			mif.material_override = _make_rim_water_mat(4, lib_dir, 0, Vector2(0.0, 1.0))
			_rr_root.add_child(mif)
			stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1
			_spawn_particles(Vector3(lip_x, lip_y - 12.0, lip_z + 24.0), Vector3(16.0, 14.0, 22.0),
				120, 6.5, 1.8, 11.0, 18.0, Color(0.86, 0.95, 0.98, 0.30), 0.0, _puff_tex, "HangingValleySpray")

	elif station_id == "hearths":
		# 3 Steaming Winter Geothermal Pools (`Old Hearth` opaline turquoise sinter, west sulfur, east iron) + 3D geyserite rims + Ember-Mat crusts!
		var pools_cfg := [
			{"p": Vector2(16.0, -7.0), "r": 8.8, "min": 0, "rim_c": Color(0.84, 0.82, 0.76)},
			{"p": Vector2(-72.0, 24.0), "r": 6.0, "min": 1, "rim_c": Color(0.82, 0.76, 0.32)},
			{"p": Vector2(78.0, -22.0), "r": 6.6, "min": 2, "rim_c": Color(0.68, 0.36, 0.20)},
		]
		var B_sinter := RfGeo._new_buf()
		var B_peat := RfGeo._new_buf()
		var B_crack := RfGeo._new_buf()
		for pc: Dictionary in pools_cfg:
			var pv: Vector2 = pc["p"]
			var pr := float(pc["r"])
			var py := maxf(float(sampler.call("terrain_h", pv.x, pv.y)), float(sampler.call("water_h", pv.x, pv.y))) + 0.18
			var dm := _build_disc_water_mesh(Vector3(pv.x, py, pv.y), pr, pr * 0.88)
			var dmi := MeshInstance3D.new()
			dmi.name = "HearthThermalPool_%d" % int(pc["min"])
			dmi.mesh = dm
			dmi.material_override = _make_rim_water_mat(1, lib_dir, int(pc["min"]))
			_rr_root.add_child(dmi)
			stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1
			water_sites.append(Vector3(pv.x, py, pv.y))
			_append_tarn_dam_collar(B_sinter, sampler, pv.x, pv.y, py, pr, pr * 0.88, pc["rim_c"] as Color, (pc["rim_c"] as Color) * 0.62)
			# Sculpted 3D dark basaltic-peat Ember-Mat cushions + dusk-glowing thermal fissure cracks (`r = pr+2 .. pr+18 m`)
			for ei in 16:
				var ea := float(ei) / 16.0 * TAU + 0.18
				var er := pr + 3.2 + float(ei % 4) * 3.4
				var ex_e := pv.x + cos(ea) * er
				var ez_e := pv.y + sin(ea) * er * 0.92
				var ey_e := float(sampler.call("terrain_h", ex_e, ez_e))
				var ew := 1.8 + float(ei % 3) * 0.75
				RfGeo._add_ellipsoid(B_peat, Vector3(ex_e, ey_e + 0.05, ez_e), Vector3(ew, 0.22, ew * 0.74),
					Color(0.18, 0.13, 0.12), Color(0.08, 0.06, 0.06), 9, 5, 1.0, 0.0, 6, 0.12)
				RfGeo._add_tube(B_crack,
					[Vector3(ex_e - cos(ea + 1.2) * ew * 0.55, ey_e + 0.16, ez_e - sin(ea + 1.2) * ew * 0.55),
					 Vector3(ex_e + cos(ea + 1.2) * ew * 0.55, ey_e + 0.16, ez_e + sin(ea + 1.2) * ew * 0.55)],
					[0.10, 0.06], [Color(0.96, 0.36, 0.08), Color(1.0, 0.56, 0.16)], 5, 1.0, 0.35, 1.0, 1.0, 0.0)
			_spawn_beacon_light(Vector3(pv.x, py + 2.6, pv.y), Color(0.98, 0.46, 0.18), 2.1, pr * 2.8, "HearthEmberGlow_%d" % int(pc["min"]))
			_spawn_particles(Vector3(pv.x, py + 2.2, pv.y), Vector3(pr * 0.65, 1.5, pr * 0.65),
				85, 7.5, 1.1, 4.5, 10.5, Color(0.88, 0.94, 0.98, 0.26), 0.0, _puff_tex, "HearthPoolSteam")
		var ms := RfGeo._commit_mesh(B_sinter, false)
		if ms != null:
			var smat := ShaderMaterial.new(); smat.shader = KratorBiome.BARK; smat.set_shader_parameter("srgb_vcol", false)
			_bind_rim_bark(smat, "geyserite", lib_dir)
			var mis := MeshInstance3D.new(); mis.name = "HearthGeyseriteAprons"; mis.mesh = ms; mis.material_override = smat
			_rr_root.add_child(mis)
			stats["landforms_built"] = int(stats["landforms_built"]) + 3
		var m_pt := RfGeo._commit_mesh(B_peat, false)
		if m_pt != null:
			var pmat := ShaderMaterial.new(); pmat.shader = KratorBiome.BARK; pmat.set_shader_parameter("srgb_vcol", false)
			var pta := _tex(lib_dir + "ground.peat.black/albedo.jpg", "albedo")
			var ptn := _tex(lib_dir + "ground.peat.black/normal.jpg", "normal")
			if pta != null: pmat.set_shader_parameter("albedo_tex", pta); pmat.set_shader_parameter("has_tex", true)
			if ptn != null: pmat.set_shader_parameter("normal_tex", ptn); pmat.set_shader_parameter("has_normal", true)
			var mipt := MeshInstance3D.new(); mipt.name = "HearthBasalticPeatCushions"; mipt.mesh = m_pt; mipt.material_override = pmat
			_rr_root.add_child(mipt)
		var m_cr := RfGeo._commit_mesh(B_crack, false)
		if m_cr != null:
			var cmat := StandardMaterial3D.new()
			cmat.vertex_color_use_as_albedo = true
			cmat.albedo_color = Color(0.36, 0.16, 0.08)
			cmat.roughness = 0.45
			cmat.emission_enabled = true
			cmat.emission = Color(0.98, 0.36, 0.08)
			cmat.emission_energy_multiplier = 0.08
			_ember_mats.append(cmat)
			var micr := MeshInstance3D.new(); micr.name = "HearthEmberFissures"; micr.mesh = m_cr; micr.material_override = cmat
			_rr_root.add_child(micr)

	elif rim == "south":
		# Frozen Blue-Ice & Rock-Flour Melt Tarns (`Mode 2`) with 3D Dark-Quartzite Moraine Dam Collars (100% slope-grounded!)
		var rng_t := KRand.Stream.new(701100 + station_id.hash() % 5000)
		var placed_t := 0
		var best_t_pos := Vector2(2882.0, 240.0) if station_id == "barrens" else Vector2(316.0, -1572.0)
		var best_t_span := 999.0
		var B_sdam := RfGeo._new_buf()
		for _try in 65:
			if placed_t >= (1 if station_id == "barrens" else 2):
				break
			var tx := clampf(cx + float(rng_t.call("range_f", -165.0, 125.0)), bx.x + 42.0, bx.z - 42.0)
			var tz := clampf(cz + float(rng_t.call("range_f", -165.0, 165.0)), bx.y + 42.0, bx.w - 42.0)
			if station_id == "pass" and tz < -1660.0:
				continue # keep steep portal headwall clean of flat tarns!
			var tr := float(rng_t.call("range_f", 7.5, 10.5))
			var min_p := float(sampler.call("terrain_h", tx, tz))
			var max_p := min_p
			for ai in 8:
				var aa := float(ai) / 8.0 * TAU
				var ph := float(sampler.call("terrain_h", tx + cos(aa) * tr, tz + sin(aa) * tr * 0.78))
				min_p = minf(min_p, ph)
				max_p = maxf(max_p, ph)
			var sp_h := max_p - min_p
			if sp_h < best_t_span:
				best_t_span = sp_h
				best_t_pos = Vector2(tx, tz)
			if sp_h > 2.2:
				continue
			var ty := min_p + 0.42
			var tm := _build_disc_water_mesh(Vector3(tx, ty, tz), tr, tr * 0.76)
			var tmi := MeshInstance3D.new()
			tmi.name = "SouthRimFrozenTarn_%d" % placed_t
			tmi.mesh = tm
			tmi.material_override = _make_rim_water_mat(2, lib_dir)
			_rr_root.add_child(tmi)
			_append_tarn_dam_collar(B_sdam, sampler, tx, tz, ty, tr, tr * 0.76, Color(0.24, 0.22, 0.28), Color(0.12, 0.11, 0.15))
			stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1
			placed_t += 1
		while placed_t < (1 if station_id == "barrens" else 2):
			var p_fb := best_t_pos + Vector2(float(placed_t) * 28.0, float(placed_t) * -18.0)
			var tr0 := 8.2
			var min_p0 := float(sampler.call("terrain_h", p_fb.x, p_fb.y))
			for ai0 in 8:
				var aa0 := float(ai0) / 8.0 * TAU
				min_p0 = minf(min_p0, float(sampler.call("terrain_h", p_fb.x + cos(aa0) * tr0, p_fb.y + sin(aa0) * tr0 * 0.76)))
			var ty0 := min_p0 + 0.42
			var tm0 := _build_disc_water_mesh(Vector3(p_fb.x, ty0, p_fb.y), tr0, tr0 * 0.76)
			var tmi0 := MeshInstance3D.new()
			tmi0.name = "SouthRimFrozenTarn_%d" % placed_t
			tmi0.mesh = tm0
			tmi0.material_override = _make_rim_water_mat(2, lib_dir)
			_rr_root.add_child(tmi0)
			_append_tarn_dam_collar(B_sdam, sampler, p_fb.x, p_fb.y, ty0, tr0, tr0 * 0.76, Color(0.24, 0.22, 0.28), Color(0.12, 0.11, 0.15))
			stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1
			placed_t += 1
		var m_sdam := RfGeo._commit_mesh(B_sdam, false)
		if m_sdam != null:
			var sd_mat := ShaderMaterial.new(); sd_mat.shader = KratorBiome.BARK; sd_mat.set_shader_parameter("srgb_vcol", false)
			_bind_rim_bark(sd_mat, "black_quartz", lib_dir)
			var mi_sd := MeshInstance3D.new(); mi_sd.name = "SouthTarnMoraineDams"; mi_sd.mesh = m_sdam; mi_sd.material_override = sd_mat
			_rr_root.add_child(mi_sd)

	elif station_id == "escarpment":
		# Shallow Copper Moor-Sponge Peat Mirror Bog Pools (`Mode 3`) with 3D Raised Sphagnum Bog Banks (zero floating edges!)
		var rng_b := KRand.Stream.new(702200)
		var placed_b := 0
		var best_b_pos := Vector2(944.0, -2632.0)
		var best_b_span := 999.0
		var B_bdam := RfGeo._new_buf()
		for _try in 70:
			if placed_b >= 4:
				break
			var px := clampf(cx + float(rng_b.call("range_f", -155.0, 155.0)), bx.x + 32.0, bx.z - 32.0)
			var pz := clampf(cz + float(rng_b.call("range_f", -155.0, 155.0)), bx.y + 32.0, bx.w - 32.0)
			var pr := float(rng_b.call("range_f", 4.6, 7.2))
			var min_b := float(sampler.call("terrain_h", px, pz))
			var max_b := min_b
			for ai in 8:
				var aa := float(ai) / 8.0 * TAU
				var bh := float(sampler.call("terrain_h", px + cos(aa) * pr, pz + sin(aa) * pr * 0.78))
				min_b = minf(min_b, bh)
				max_b = maxf(max_b, bh)
			var sp_b := max_b - min_b
			if sp_b < best_b_span:
				best_b_span = sp_b
				best_b_pos = Vector2(px, pz)
			if sp_b > 1.65:
				continue
			var py := min_b + 0.34
			var bm := _build_disc_water_mesh(Vector3(px, py, pz), pr, pr * 0.78)
			var bmi := MeshInstance3D.new()
			bmi.name = "VeiledMoorBogPool_%d" % placed_b
			bmi.mesh = bm
			bmi.material_override = _make_rim_water_mat(3, lib_dir)
			_rr_root.add_child(bmi)
			_append_tarn_dam_collar(B_bdam, sampler, px, pz, py, pr, pr * 0.78, Color(0.38, 0.44, 0.20), Color(0.22, 0.24, 0.12))
			stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1
			water_sites.append(Vector3(px, py, pz))
			placed_b += 1
		if placed_b == 0:
			var pr0 := 5.6
			var min_b0 := float(sampler.call("terrain_h", best_b_pos.x, best_b_pos.y))
			for ai0 in 8:
				var aa0 := float(ai0) / 8.0 * TAU
				min_b0 = minf(min_b0, float(sampler.call("terrain_h", best_b_pos.x + cos(aa0) * pr0, best_b_pos.y + sin(aa0) * pr0 * 0.78)))
			var py0 := min_b0 + 0.34
			var bm0 := _build_disc_water_mesh(Vector3(best_b_pos.x, py0, best_b_pos.y), pr0, pr0 * 0.78)
			var bmi0 := MeshInstance3D.new()
			bmi0.name = "VeiledMoorBogPool_0"
			bmi0.mesh = bm0
			bmi0.material_override = _make_rim_water_mat(3, lib_dir)
			_rr_root.add_child(bmi0)
			_append_tarn_dam_collar(B_bdam, sampler, best_b_pos.x, best_b_pos.y, py0, pr0, pr0 * 0.78, Color(0.38, 0.44, 0.20), Color(0.22, 0.24, 0.12))
			stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1
			water_sites.append(Vector3(best_b_pos.x, py0, best_b_pos.y))
		var m_bdam := RfGeo._commit_mesh(B_bdam, false)
		if m_bdam != null:
			var bd_mat := ShaderMaterial.new(); bd_mat.shader = KratorBiome.BARK; bd_mat.set_shader_parameter("srgb_vcol", false)
			_bind_rim_bark(bd_mat, "sphagnum", lib_dir)
			var mi_bd := MeshInstance3D.new(); mi_bd.name = "VeiledMoorSphagnumRims"; mi_bd.mesh = m_bdam; mi_bd.material_override = bd_mat
			_rr_root.add_child(mi_bd)

	elif station_id == "gorge":
		# Flat Terrain-Conforming Chimes Cataract Whitewater Ribbon (`Mode 4`) + 3D Mossy Copper Gorge Boulders & Spray!
		var B_str := RfGeo._new_buf()
		var V_s: PackedVector3Array = B_str["v"]
		var N_s: PackedVector3Array = B_str["n"]
		var UV_s: PackedVector2Array = B_str["uv"]
		var C_s: PackedColorArray = B_str["c"]
		var B_bank := RfGeo._new_buf()
		for si in 2:
			var sx0 := cx - 20.0 + float(si) * 86.0
			var n_seg := 24
			var base_v := V_s.size()
			for k in range(n_seg + 1):
				var u := float(k) / float(n_seg)
				var sx := sx0 + sin(u * 4.2 + float(si) * 1.4) * 14.0 + u * 22.0
				var sz := lerpf(bx.y + 42.0, bx.w - 42.0, u)
				var u2 := minf(1.0, u + 0.04)
				var sx2 := sx0 + sin(u2 * 4.2 + float(si) * 1.4) * 14.0 + u2 * 22.0
				var sz2 := lerpf(bx.y + 42.0, bx.w - 42.0, u2)
				var tang := Vector2(sx2 - sx, sz2 - sz).normalized()
				var side := Vector2(-tang.y, tang.x)
				var hw := lerpf(2.2, 3.8, u) * (0.88 + 0.24 * sin(u * 13.0))
				var gy_c := float(sampler.call("terrain_h", sx, sz))
				var gy_l := float(sampler.call("terrain_h", sx - side.x * hw, sz - side.y * hw))
				var gy_r := float(sampler.call("terrain_h", sx + side.x * hw, sz + side.y * hw))
				var wy_s := minf(gy_c, minf(gy_l, gy_r)) + 0.22
				# 4-vertex cross-section: buried left bank skirt, left water edge, right water edge, buried right bank skirt
				var pts_row := [
					Vector3(sx - side.x * (hw + 1.1), gy_l - 1.1, sz - side.y * (hw + 1.1)),
					Vector3(sx - side.x * hw, wy_s, sz - side.y * hw),
					Vector3(sx + side.x * hw, wy_s, sz + side.y * hw),
					Vector3(sx + side.x * (hw + 1.1), gy_r - 1.1, sz + side.y * (hw + 1.1)),
				]
				for ci_r in 4:
					V_s.append(pts_row[ci_r])
					N_s.append(Vector3.UP)
					UV_s.append(Vector2(float(ci_r) / 3.0, u * 14.0))
					C_s.append(Color.WHITE)
				if k == 10:
					water_sites.append(Vector3(sx, wy_s, sz))
					_spawn_particles(Vector3(sx, wy_s + 1.4, sz), Vector3(6.5, 2.5, 9.5),
						75, 5.5, 1.3, 4.0, 9.0, Color(0.90, 0.94, 0.92, 0.26), 0.0, _puff_tex, "ChimesCascadeSpray_%d" % si)
				if k % 2 == 0:
					for bs: float in [-1.0, 1.0]:
						var bx_r := sx + side.x * (hw + 0.55) * bs
						var bz_r := sz + side.y * (hw + 0.55) * bs
						var by_r := float(sampler.call("terrain_h", bx_r, bz_r))
						var br_s := 0.85 + 0.45 * float((k + si) % 3)
						RfGeo._add_ellipsoid(B_bank, Vector3(bx_r, by_r + br_s * 0.22, bz_r), Vector3(br_s, br_s * 0.54, br_s * 0.82),
							Color(0.42, 0.44, 0.30), Color(0.24, 0.26, 0.18), 9, 5, 1.0, 0.0, 6, 0.12)
			for k2 in n_seg:
				for c2 in 3:
					var a0 := base_v + k2 * 4 + c2
					var b0 := a0 + 1
					var c0 := a0 + 4
					var d0 := c0 + 1
					RfGeo._tri(B_str, a0, b0, d0, Vector3.UP)
					RfGeo._tri(B_str, a0, d0, c0, Vector3.UP)
		var mstr := RfGeo._commit_mesh(B_str, false)
		if mstr != null:
			var mistr := MeshInstance3D.new()
			mistr.name = "ChimesShoulderCascades"
			mistr.mesh = mstr
			mistr.material_override = _make_rim_water_mat(4, lib_dir, 0, Vector2(0.18, 0.98))
			_rr_root.add_child(mistr)
			stats["water_surfaces_built"] = int(stats["water_surfaces_built"]) + 1
		var mbnk := RfGeo._commit_mesh(B_bank, false)
		if mbnk != null:
			var bk_mat := ShaderMaterial.new(); bk_mat.shader = KratorBiome.BARK; bk_mat.set_shader_parameter("srgb_vcol", false)
			_bind_rim_bark(bk_mat, "tor_granite", lib_dir)
			var mibk := MeshInstance3D.new(); mibk.name = "ChimesCascadeBoulderBanks"; mibk.mesh = mbnk; mibk.material_override = bk_mat
			_rr_root.add_child(mibk)

	return {"water_sites": water_sites, "shallow_sites": shallow_sites}


# ==============================================================================
# 4. DISTINCT N / S / W LANDFORMS, ANCIENT LORE SETPIECES & ATMOSPHERES
# ==============================================================================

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


func _sync_rim_env(env: Environment, rim: String, station_id: String, night_k: float) -> void:
	if env == null or rim == "":
		return
	var day_k := clampf(1.0 - night_k, 0.0, 1.0)
	var allow_vol := (RenderingServer.get_current_rendering_method() != "gl_compatibility" and DisplayServer.get_name() != "headless")
	env.fog_enabled = true
	env.ambient_light_sky_contribution = 0.96
	for fm: FogMaterial in _fog_mats:
		if fm != null and is_instance_valid(fm):
			var bd := float(fm.get_meta("base_d", 0.0025))
			fm.density = bd * lerpf(1.0, 0.08, night_k)

	if rim == "north":
		# NORTH GLASS RIM: crisp crystalline ice-teal subalpine air (`0.97–1.00 atm`) coupled to live sky horizon!
		var day_srgb := Color(0.62, 0.78, 0.84) if station_id == "lakes" else Color(0.68, 0.78, 0.86)
		var sky_fog := _sky_horizon_fog_linear(day_srgb, night_k)
		env.fog_light_color = sky_fog.lerp(day_srgb.srgb_to_linear(), 0.22 * day_k)
		env.fog_light_energy = lerpf(0.82, 0.08, night_k)
		env.fog_sun_scatter = lerpf(0.14, 0.0, night_k)
		env.fog_density = lerpf(0.00042 if station_id == "lakes" else 0.00034, 0.00012, night_k)
		env.fog_aerial_perspective = lerpf(0.10, 0.0, night_k)
		env.ambient_light_energy = lerpf(1.03, 0.44, night_k)
		if allow_vol:
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = lerpf(0.0014, 0.0002, night_k)
			env.volumetric_fog_albedo = Color(0.80, 0.92, 0.96)
			env.volumetric_fog_emission = Color.BLACK
			env.volumetric_fog_emission_energy = 0.0
			env.volumetric_fog_anisotropy = 0.34
			env.volumetric_fog_length = 240.0
	elif rim == "south":
		# SOUTH BLACK RIM: razor-sharp thin high-altitude cobalt-violet air (`0.88 atm` on `barrens`, `0.58 atm` on `pass`)!
		var day_s_srgb := Color(0.50, 0.56, 0.72) if station_id == "barrens" else Color(0.38, 0.46, 0.68)
		var sky_fog_s := _sky_horizon_fog_linear(day_s_srgb, night_k)
		env.fog_light_color = sky_fog_s.lerp(day_s_srgb.srgb_to_linear(), 0.18 * day_k)
		env.fog_light_energy = lerpf(0.78, 0.06, night_k)
		env.fog_sun_scatter = lerpf(0.08, 0.0, night_k)
		env.fog_density = lerpf(0.00010 if station_id == "barrens" else 0.00007, 0.00004, night_k)
		env.fog_aerial_perspective = lerpf(0.06, 0.0, night_k)
		env.ambient_light_energy = lerpf(1.02, 0.48, night_k)
		env.volumetric_fog_enabled = false
	else:
		# WEST VEILED RIM: warm copper-silver & moss-celadon orographic cloud-belt mist (`1.32–1.54 atm`), crisp foregrounds & dark night sky match!
		var day_w_srgb := Color(0.74, 0.72, 0.66) if station_id == "escarpment" else Color(0.66, 0.74, 0.72)
		var sky_fog_w := _sky_horizon_fog_linear(day_w_srgb, night_k)
		env.fog_light_color = sky_fog_w.lerp(day_w_srgb.srgb_to_linear(), 0.24 * day_k)
		env.fog_light_energy = lerpf(0.84, 0.08, night_k)
		env.fog_sun_scatter = lerpf(0.16, 0.0, night_k)
		env.fog_density = lerpf(0.00085 if station_id == "escarpment" else 0.00100, 0.00018, night_k)
		env.fog_aerial_perspective = lerpf(0.14, 0.0, night_k)
		env.ambient_light_energy = lerpf(1.04, 0.44, night_k)
		if allow_vol:
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = lerpf(0.0028 if station_id == "escarpment" else 0.0032, 0.00025, night_k)
			env.volumetric_fog_albedo = Color(0.88, 0.85, 0.78)
			env.volumetric_fog_emission = Color.BLACK
			env.volumetric_fog_emission_energy = 0.0
			env.volumetric_fog_anisotropy = 0.36
			env.volumetric_fog_length = 240.0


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
	_rr_root.add_child(fv)


func _spawn_particles(center: Vector3, box_ext: Vector3, amount: int, lifetime: float,
		speed_max: float, scale_min: float, scale_max: float,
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
	pm.direction = Vector3(0.45, 0.85, 0.25).normalized()
	pm.spread = 45.0
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = speed_max * 0.45
	pm.initial_velocity_max = speed_max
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
	_rr_root.add_child(gp)


static func _append_terrain_drift(B: Dictionary, sampler: RefCounted, cx_d: float, cz_d: float,
		rx: float, rz: float, dome_h: float, yaw: float, c_top: Color, c_edge: Color, nu := 16, nr := 4) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var ca := cos(yaw)
	var sa := sin(yaw)
	var base := V.size()
	var stride := nu + 1
	for j in range(nr + 1):
		var t := float(j) / float(nr)
		var lift := dome_h * (1.0 - t * t) if j < nr else -0.32
		var cc := c_top.lerp(c_edge, clampf(t * 0.95, 0.0, 1.0))
		for i in range(nu + 1):
			var u := float(i) / float(nu)
			var a := u * TAU
			var wob := 1.0 + 0.14 * sin(a * 3.0 + cx_d * 0.17) + 0.08 * cos(a * 5.0 - cz_d * 0.13)
			var lx := cos(a) * rx * t * wob
			var lz := sin(a) * rz * t * wob
			var px := cx_d + lx * ca - lz * sa
			var pz := cz_d + lx * sa + lz * ca
			var py := float(sampler.call("terrain_h", px, pz)) + lift
			var nrm := Vector3(cos(a) * t * 0.28, 1.0, sin(a) * t * 0.28).normalized()
			V.append(Vector3(px, py, pz))
			N.append(nrm)
			UV0.append(Vector2(px * 0.18, pz * 0.18))
			C.append(cc)
	for j in nr:
		for i in nu:
			var a0 := base + j * stride + i
			var b0 := a0 + 1
			var c0 := a0 + stride
			var d0 := c0 + 1
			RfGeo._tri(B, a0, b0, d0, Vector3.UP)
			RfGeo._tri(B, a0, d0, c0, Vector3.UP)


static func _append_fault_mirror_slab(B: Dictionary, ctr: Vector3, width: float, height: float,
		thick: float, yaw: float, c_bot: Color, c_top: Color) -> void:
	# Planar 58-degree cleaved pseudotachylite fault-mirror blade (sharp flat glazed face, narrow thickness, buried root)!
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var s_dir := Vector3(cos(yaw), 0.0, sin(yaw))
	var d_dir := Vector3(-sin(yaw), 0.0, cos(yaw))
	var up_tilt := (Vector3(0.0, 0.848, 0.0) + d_dir * 0.530).normalized() # 58 deg dip!
	var n_face := up_tilt.cross(s_dir).normalized()
	var hw := width * 0.5
	var ht := thick * 0.5
	var root := ctr - up_tilt * 1.4
	var tip := ctr + up_tilt * height
	var b0 := root - s_dir * hw - n_face * ht
	var b1 := root + s_dir * hw - n_face * ht
	var b2 := root + s_dir * hw + n_face * ht
	var b3 := root - s_dir * hw + n_face * ht
	var t0 := tip - s_dir * (hw * 0.72) - n_face * (ht * 0.42)
	var t1 := tip + s_dir * (hw * 0.58) - n_face * (ht * 0.42)
	var t2 := tip + s_dir * (hw * 0.58) + n_face * (ht * 0.42)
	var t3 := tip - s_dir * (hw * 0.72) + n_face * (ht * 0.42)
	var quads := [
		[b0, b1, t1, t0, -n_face, c_bot, c_top],
		[b2, b3, t3, t2, n_face, c_bot, c_top * 1.16],
		[b1, b2, t2, t1, s_dir, c_bot, c_top * 0.9],
		[b3, b0, t0, t3, -s_dir, c_bot, c_top * 0.9],
		[t0, t1, t2, t3, up_tilt, c_top, c_top * 1.1],
	]
	for q: Array in quads:
		var bi := V.size()
		var qn: Vector3 = q[4]
		var cb: Color = q[5]
		var ct: Color = q[6]
		V.append(q[0]); V.append(q[1]); V.append(q[2]); V.append(q[3])
		N.append(qn); N.append(qn); N.append(qn); N.append(qn)
		UV0.append(Vector2(0.0, 0.0)); UV0.append(Vector2(1.0, 0.0)); UV0.append(Vector2(1.0, 1.5)); UV0.append(Vector2(0.0, 1.5))
		C.append(cb); C.append(cb); C.append(ct); C.append(ct)
		RfGeo._tri(B, bi, bi + 1, bi + 2, qn)
		RfGeo._tri(B, bi, bi + 2, bi + 3, qn)


func _build_rim_landforms_and_atmosphere(rim: String, station_id: String, sampler: RefCounted,
		lib_dir: String, shallow_sites: Array, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var cy := float(sampler.call("terrain_h", cx, cz))
	var rng := KRand.Stream.new(730500 + station_id.hash() % 8000)

	if rim == "north":
		# NORTH GLASS RIM (`lakes`, `hearths`): Granite Lake Tors, Cold Algal Stromatolite Bioherms & Winter Snow Drifts!
		var tor_mat := ShaderMaterial.new(); tor_mat.shader = KratorBiome.BARK; tor_mat.set_shader_parameter("srgb_vcol", false)
		_bind_rim_bark(tor_mat, "tor_granite", lib_dir)
		var B_tor := RfGeo._new_buf()
		for i in 18:
			var rx := clampf(cx + float(rng.call("range_f", -180.0, 180.0)), bx.x + 22.0, bx.z - 22.0)
			var rz := clampf(cz + float(rng.call("range_f", -180.0, 180.0)), bx.y + 22.0, bx.w - 22.0)
			if station_id == "hearths" and Vector2(rx, rz).length() < 55.0:
				continue
			var gh := float(sampler.call("terrain_h", rx, rz))
			if float(sampler.call("water_h", rx, rz)) > gh + 0.4:
				continue
			var tr := float(rng.call("range_f", 1.6, 3.6))
			RfGeo._add_ellipsoid(B_tor, Vector3(rx, gh + tr * 0.34, rz), Vector3(tr, tr * 0.62, tr * 0.80),
				Color(0.56, 0.62, 0.66), Color(0.32, 0.36, 0.40), 12, 7, 1.0, 0.0, 7, 0.11)
			stats["landforms_built"] = int(stats["landforms_built"]) + 1
		var mt := RfGeo._commit_mesh(B_tor, false)
		if mt != null:
			var mit := MeshInstance3D.new(); mit.name = "GlassRimGraniteTors"; mit.mesh = mt; mit.material_override = tor_mat
			_rr_root.add_child(mit)

		if station_id == "lakes" and not shallow_sites.is_empty():
			var B_bio := RfGeo._new_buf()
			for bi in mini(26, shallow_sites.size()):
				var sp: Vector3 = shallow_sites[(bi * 3) % shallow_sites.size()]
				var br := float(rng.call("range_f", 0.55, 1.25))
				var is_v := (bi % 2 == 1)
				RfGeo._add_ellipsoid(B_bio, sp + Vector3(0.0, br * 0.15, 0.0), Vector3(br, br * 0.44, br),
					Color(0.52, 0.30, 0.74) if is_v else Color(0.20, 0.68, 0.66),
					Color(0.26, 0.16, 0.42) if is_v else Color(0.10, 0.36, 0.38), 10, 6, 1.0, 0.0, 8, 0.10)
				stats["landforms_built"] = int(stats["landforms_built"]) + 1
			var mb := RfGeo._commit_mesh(B_bio, false)
			if mb != null and _flora_mats.has("algal_dome_sinter"):
				var mib := MeshInstance3D.new(); mib.name = "ColdAlgalStromatolites"; mib.mesh = mb; mib.material_override = _flora_mats["algal_dome_sinter"]
				_rr_root.add_child(mib)

		if station_id == "hearths":
			# Per-vertex terrain-conforming Winter Snow-Drift Cushions ringing the warm geothermal boundary (`r = 24..210 m`)!
			var snow_mat := ShaderMaterial.new(); snow_mat.shader = KratorBiome.BARK; snow_mat.set_shader_parameter("srgb_vcol", false)
			var sna := _tex(lib_dir + "ground.snow015/albedo.jpg", "albedo")
			var snn := _tex(lib_dir + "ground.snow015/normal.jpg", "normal")
			if sna != null: snow_mat.set_shader_parameter("albedo_tex", sna); snow_mat.set_shader_parameter("has_tex", true)
			if snn != null: snow_mat.set_shader_parameter("normal_tex", snn); snow_mat.set_shader_parameter("has_normal", true)
			var B_snow := RfGeo._new_buf()
			for si in 64:
				var sa := float(si) / 64.0 * TAU + float(rng.call("range_f", -0.08, 0.08))
				var sr := float(rng.call("range_f", 24.0, 96.0)) if si < 34 else float(rng.call("range_f", 104.0, 212.0))
				var sx := clampf(cos(sa) * sr, bx.x + 18.0, bx.z - 18.0)
				var sz := clampf(sin(sa) * sr, bx.y + 18.0, bx.w - 18.0)
				if Vector2(sx - 16.0, sz + 7.0).length() < 23.5 or Vector2(sx + 72.0, sz - 24.0).length() < 16.5 or Vector2(sx - 78.0, sz + 22.0).length() < 16.5:
					continue
				var dr := float(rng.call("range_f", 4.2, 8.6)) if si < 34 else float(rng.call("range_f", 6.0, 12.0))
				var dh := float(rng.call("range_f", 0.42, 0.72)) if si < 34 else float(rng.call("range_f", 0.55, 0.92))
				_append_terrain_drift(B_snow, sampler, sx, sz, dr, dr * 0.68, dh, sa + 0.7,
					Color(0.95, 0.98, 1.0), Color(0.76, 0.86, 0.94))
			var msn := RfGeo._commit_mesh(B_snow, false)
			if msn != null:
				var misn := MeshInstance3D.new(); misn.name = "HearthOuterWinterSnowDrifts"; misn.mesh = msn; misn.material_override = snow_mat
				_rr_root.add_child(misn)

		_spawn_fog_bank(Vector3(cx, cy + 7.0, cz), Vector3(440.0, 16.0, 440.0), 0.0085,
			Color(0.76, 0.94, 0.98), Color(0.08, 0.20, 0.26))
		stats["atmos_volumes"] = int(stats["atmos_volumes"]) + 1
		_spawn_particles(Vector3(cx, cy + 6.5, cz), Vector3(175.0, 7.5, 175.0),
			240, 10.0, 0.35, 0.12, 0.28, Color(0.54, 0.94, 1.0, 0.78), 1.9, _mote_tex, "GlassRimIceSparkles")

	elif rim == "south":
		# SOUTH BLACK RIM (`barrens`, `pass`):
		# 1. Planar 58° Glazed Pseudotachylite Fault-Mirror Slabs + Black Felsenmeer Boulders Crusted in Iridescent Iris Lichen!
		var black_mat := ShaderMaterial.new(); black_mat.shader = KratorBiome.BARK; black_mat.set_shader_parameter("srgb_vcol", false)
		_bind_rim_bark(black_mat, "black_quartz", lib_dir)
		var iris_mat := ShaderMaterial.new(); iris_mat.shader = KratorBiome.BARK; iris_mat.set_shader_parameter("srgb_vcol", false)
		_bind_rim_bark(iris_mat, "iris_rock", lib_dir)
		var snowblood_mat := ShaderMaterial.new(); snowblood_mat.shader = KratorBiome.BARK; snowblood_mat.set_shader_parameter("srgb_vcol", false)
		var sba := _tex(lib_dir + "ground.snow.algae/albedo.jpg", "albedo")
		var sbn := _tex(lib_dir + "ground.snow.algae/normal.jpg", "normal")
		if sba != null: snowblood_mat.set_shader_parameter("albedo_tex", sba); snowblood_mat.set_shader_parameter("has_tex", true)
		if sbn != null: snowblood_mat.set_shader_parameter("normal_tex", sbn); snowblood_mat.set_shader_parameter("has_normal", true)

		var B_slab := RfGeo._new_buf()
		var B_iris := RfGeo._new_buf()
		var B_sblood := RfGeo._new_buf()
		var hero_s := curated_hero_override(station_id, sampler)
		var h_eye_s: Vector3 = hero_s.get("eye", Vector3(cx, cy, cz))
		var h_tgt_s: Vector3 = hero_s.get("target", Vector3(cx, cy, cz - 40.0))
		var h_fwd_s := Vector2(h_tgt_s.x - h_eye_s.x, h_tgt_s.z - h_eye_s.z).normalized()
		var h_rgt_s := Vector2(-h_fwd_s.y, h_fwd_s.x)
		for i in 36:
			var rx := clampf(cx + float(rng.call("range_f", -185.0, 185.0)), bx.x + 20.0, bx.z - 20.0)
			var rz := clampf(cz + float(rng.call("range_f", -185.0, 185.0)), bx.y + 20.0, bx.w - 20.0)
			if i < 10:
				# Foreground Black-Rim geological showcase along hero sightline (`14..68 m` out, clear of `pass` road center!)
				var fd := 14.0 + float(i) * 5.6
				var min_lat := 9.2 if station_id == "pass" else 6.0
				var lat := (-1.0 if (i % 2 == 0) else 1.0) * float(rng.call("range_f", min_lat, 19.0))
				rx = clampf(h_eye_s.x + h_fwd_s.x * fd + h_rgt_s.x * lat, bx.x + 16.0, bx.z - 16.0)
				rz = clampf(h_eye_s.z + h_fwd_s.y * fd + h_rgt_s.y * lat, bx.y + 16.0, bx.w - 16.0)
			var gh := float(sampler.call("terrain_h", rx, rz))
			if i % 3 == 0:
				# True planar 58° cleaved glazed pseudotachylite fault-mirror slab (`PLAN.md` L716, L725)!
				var sh := float(rng.call("range_f", 2.6, 4.8))
				var sw := sh * float(rng.call("range_f", 0.85, 1.35))
				var syaw := float(rng.call("range_f", 0.0, TAU))
				_append_fault_mirror_slab(B_slab, Vector3(rx, gh, rz), sw, sh, sh * 0.16, syaw,
					Color(0.12, 0.11, 0.16), Color(0.32, 0.28, 0.44))
			else:
				var br := float(rng.call("range_f", 1.3, 3.0))
				RfGeo._add_ellipsoid(B_slab, Vector3(rx, gh + br * 0.22, rz), Vector3(br, br * 0.54, br * 0.84),
					Color(0.18, 0.16, 0.22), Color(0.10, 0.09, 0.13), 10, 6, 1.0, 0.0, 7, 0.10)
				# Iridescent violet & rust `iris_lichen` crust cap on top of the black boulder!
				RfGeo._add_ellipsoid(B_iris, Vector3(rx, gh + br * 0.52, rz), Vector3(br * 0.86, br * 0.24, br * 0.72),
					Color(0.62, 0.34, 0.84) if (i % 2 == 0) else Color(0.74, 0.36, 0.22),
					Color(0.26, 0.18, 0.36), 9, 5, 1.0, 0.0, 6, 0.10)
			if i % 2 == 0 and float(sampler.call("slope", rx, rz)) < 0.30:
				# Per-vertex terrain-conforming crimson-and-violet `snowblood` snow-algae drift patch in sheltered lee hollows!
				var sr := float(rng.call("range_f", 3.2, 6.6))
				_append_terrain_drift(B_sblood, sampler, rx + 2.2, rz - 1.6, sr, sr * 0.64,
					float(rng.call("range_f", 0.22, 0.38)), float(i) * 0.9,
					Color(0.88, 0.38, 0.54), Color(0.58, 0.26, 0.54))
			stats["landforms_built"] = int(stats["landforms_built"]) + 1

		var m_sl := RfGeo._commit_mesh(B_slab, false)
		var m_ir := RfGeo._commit_mesh(B_iris, false)
		var m_sb := RfGeo._commit_mesh(B_sblood, false)
		if m_sl != null:
			var misl := MeshInstance3D.new(); misl.name = "BlackRimFaultMirrorsAndTors"; misl.mesh = m_sl; misl.material_override = black_mat
			_rr_root.add_child(misl)
		if m_ir != null:
			var miir := MeshInstance3D.new(); miir.name = "IrisLichenRockCrusts"; miir.mesh = m_ir; miir.material_override = iris_mat
			_rr_root.add_child(miir)
		if m_sb != null:
			var misb := MeshInstance3D.new(); misb.name = "SnowbloodAlgaeDrifts"; misb.mesh = m_sb; misb.material_override = snowblood_mat
			_rr_root.add_child(misb)

		if station_id == "pass":
			# 2. Dalab's Road Ancient Tunnel Waystation Adit Portal `(376, -1756)`, Causeway Curbs, Cairns & 7 Glowing Blue Tungang Signal Lamps!
			var px_p := 376.0
			var pz_p := -1756.0
			var py_p := float(sampler.call("terrain_h", px_p, pz_p))
			var p_fwd := Vector2(348.0 - px_p, -1712.0 - pz_p).normalized()
			var p_rgt := Vector2(-p_fwd.y, p_fwd.x)
			var B_port := RfGeo._new_buf()
			var B_dark := RfGeo._new_buf()
			var B_lamps := RfGeo._new_buf()
			# Cyclopean Ancient portal pillars + lintel + flanking wing-walls anchored 3.5 m deep into the scarp!
			for sd_p: float in [-1.0, 1.0]:
				var jx := px_p + p_rgt.x * (sd_p * 5.2)
				var jz := pz_p + p_rgt.y * (sd_p * 5.2)
				RfGeo._add_tube(B_port, [Vector3(jx, py_p - 3.6, jz), Vector3(jx, py_p + 7.6, jz)],
					[1.75, 1.42], [Color(0.24, 0.24, 0.30), Color(0.38, 0.38, 0.46)], 6, 1.0, 0.4, 1.0, 1.0, 0.0)
				var wx_w := px_p + p_rgt.x * (sd_p * 9.8) + p_fwd.x * 2.5
				var wz_w := pz_p + p_rgt.y * (sd_p * 9.8) + p_fwd.y * 2.5
				RfGeo._add_tube(B_port, [Vector3(wx_w, py_p - 3.6, wz_w), Vector3(wx_w, py_p + 4.8, wz_w)],
					[2.10, 1.45], [Color(0.20, 0.20, 0.25), Color(0.32, 0.32, 0.38)], 6, 1.0, 0.4, 1.0, 1.0, 0.0)
			RfGeo._add_tube(B_port,
				[Vector3(px_p - p_rgt.x * 7.2, py_p + 7.5, pz_p - p_rgt.y * 7.2),
				 Vector3(px_p + p_rgt.x * 7.2, py_p + 7.5, pz_p + p_rgt.y * 7.2)],
				[1.65, 1.65], [Color(0.36, 0.36, 0.44), Color(0.36, 0.36, 0.44)], 6, 1.0, 0.4, 1.0, 1.0, 0.0)
			# Recessed dark tunnel bore mouth facing directly down the switchback road!
			RfGeo._add_ellipsoid(B_dark, Vector3(px_p - p_fwd.x * 0.9, py_p + 3.4, pz_p - p_fwd.y * 0.9), Vector3(4.2, 3.9, 4.2),
				Color(0.01, 0.01, 0.03), Color(0.01, 0.01, 0.02), 10, 6)
			# Row of 7 Tungang glowing ice-blue signal lamps across the portal apron (`stations/pass/44w-host-land.js` L54)!
			for k in range(-3, 4):
				var lx := px_p + p_rgt.x * (float(k) * 3.8) + p_fwd.x * (7.2 + absf(float(k)) * 0.8)
				var lz := pz_p + p_rgt.y * (float(k) * 3.8) + p_fwd.y * (7.2 + absf(float(k)) * 0.8)
				var ly := float(sampler.call("terrain_h", lx, lz))
				RfGeo._add_tube(B_port, [Vector3(lx, ly - 0.8, lz), Vector3(lx, ly + 1.55, lz)],
					[0.26, 0.17], [Color(0.22, 0.22, 0.26), Color(0.34, 0.34, 0.40)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
				RfGeo._add_ellipsoid(B_lamps, Vector3(lx, ly + 1.84, lz), Vector3(0.28, 0.40, 0.28),
					Color(0.62, 0.92, 1.0), Color(0.36, 0.72, 1.0), 8, 6)
				if k % 2 == 0:
					_spawn_beacon_light(Vector3(lx, ly + 2.1, lz), Color(0.42, 0.78, 1.0), 2.85, 22.0, "TungangLampGlow_%d" % (k + 3))
			# Switchback road stone curbs & way-cairns marching down from the portal toward camera!
			for ci in 8:
				var cu := float(ci + 1) / 8.0
				for sd_c: float in [-1.0, 1.0]:
					var cx_c := px_p + p_fwd.x * (9.0 + cu * 44.0) + p_rgt.x * (sd_c * 4.4)
					var cz_c := pz_p + p_fwd.y * (9.0 + cu * 44.0) + p_rgt.y * (sd_c * 4.4)
					var cy_c := float(sampler.call("terrain_h", cx_c, cz_c))
					var ch_h := 1.55 if (ci % 2 == 0) else 0.65
					RfGeo._add_tube(B_port, [Vector3(cx_c, cy_c - 0.9, cz_c), Vector3(cx_c, cy_c + ch_h, cz_c)],
						[0.62, 0.24], [Color(0.26, 0.24, 0.30), Color(0.44, 0.42, 0.50)], 7, 1.0, 0.8, 1.0, 1.0, 0.0)
			var mp := RfGeo._commit_mesh(B_port, false)
			var md := RfGeo._commit_mesh(B_dark, false)
			var mlm := RfGeo._commit_mesh(B_lamps, false)
			if mp != null:
				var mip := MeshInstance3D.new(); mip.name = "AncientTunnelWaystationPortal"; mip.mesh = mp; mip.material_override = black_mat
				_rr_root.add_child(mip)
			if md != null:
				var dmat := StandardMaterial3D.new(); dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dmat.albedo_color = Color(0.01, 0.02, 0.04)
				var mid := MeshInstance3D.new(); mid.name = "TunnelBoreShadow"; mid.mesh = md; mid.material_override = dmat
				_rr_root.add_child(mid)
			if mlm != null:
				var milm := MeshInstance3D.new(); milm.name = "TungangSignalLamps"; milm.mesh = mlm; milm.material_override = _lamp_mat
				_rr_root.add_child(milm)
			stats["landforms_built"] = int(stats["landforms_built"]) + 8
		stats["atmos_volumes"] = int(stats["atmos_volumes"]) + 1

	else:
		# WEST VEILED RIM (`escarpment`, `gorge`):
		# 1. Copper-Stained Cloud-Belt Tors Draped in Streaming Copper-Gold `veil_thread` + Orographic Cloud Banks!
		var cop_mat := ShaderMaterial.new(); cop_mat.shader = KratorBiome.BARK; cop_mat.set_shader_parameter("srgb_vcol", false)
		_bind_rim_bark(cop_mat, "tor_granite", lib_dir)
		var B_wtor := RfGeo._new_buf()
		var B_wveil := RfGeo._new_buf()
		for i in 22:
			var rx := clampf(cx + float(rng.call("range_f", -180.0, 180.0)), bx.x + 22.0, bx.z - 22.0)
			var rz := clampf(cz + float(rng.call("range_f", -180.0, 180.0)), bx.y + 22.0, bx.w - 22.0)
			var gh := float(sampler.call("terrain_h", rx, rz))
			var wr := float(rng.call("range_f", 1.6, 3.8))
			RfGeo._add_ellipsoid(B_wtor, Vector3(rx, gh + wr * 0.36, rz), Vector3(wr, wr * 0.65, wr * 0.82),
				Color(0.54, 0.44, 0.34), Color(0.32, 0.26, 0.20), 12, 7, 1.0, 0.0, 7, 0.11)
			for vi in 2:
				var va := float(vi) * 2.4 + float(i)
				RfGeo._add_hanging_veil(B_wveil, Vector3(rx + cos(va) * wr * 0.65, gh + wr * 0.74, rz + sin(va) * wr * 0.65),
					wr * 0.95, 0.58, va, RrRimFlora.CELL_VEIL, Color(0.82, 0.62, 0.30), Color(0.94, 0.76, 0.42), true)
			stats["landforms_built"] = int(stats["landforms_built"]) + 1

		if station_id == "gorge":
			# Weathered Ancient `Chimes` Terrace Curb-Stones & Hanging Bronze Wind-Chime Signal Posts alongside `ChimesShoulderCascades`!
			for ci in 4:
				var ch_x := cx - 14.0 + float(ci) * 4.6
				var ch_z := cz - 4.0 + float(ci) * 8.2
				var ch_y := float(sampler.call("terrain_h", ch_x, ch_z))
				RfGeo._add_tube(B_wtor, [Vector3(ch_x, ch_y - 0.5, ch_z), Vector3(ch_x, ch_y + 3.4, ch_z), Vector3(ch_x + 1.15, ch_y + 3.6, ch_z)],
					[0.26, 0.17, 0.11], [Color(0.36, 0.32, 0.28), Color(0.48, 0.42, 0.36), Color(0.62, 0.48, 0.28)], 6, 1.0, 0.6, 1.0, 1.0, 0.0)
				RfGeo._add_tube(B_wtor, [Vector3(ch_x + 1.0, ch_y + 3.5, ch_z), Vector3(ch_x + 1.0, ch_y + 2.35, ch_z)],
					[0.15, 0.24], [Color(0.76, 0.58, 0.26), Color(0.52, 0.68, 0.58)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
				stats["landforms_built"] = int(stats["landforms_built"]) + 1

		var mwt := RfGeo._commit_mesh(B_wtor, false)
		var mwv := RfGeo._commit_mesh(B_wveil, false)
		if mwt != null:
			var miwt := MeshInstance3D.new(); miwt.name = "VeiledRimCopperTorsAndChimes"; miwt.mesh = mwt; miwt.material_override = cop_mat
			_rr_root.add_child(miwt)
		if mwv != null and _flora_mats.has("card_veil_thread"):
			# Static world-space merged mesh: disable coupled_tree & world-Y sway_w so elevation never shears vertices!
			var bveil_mat := (_flora_mats["card_veil_thread"] as ShaderMaterial).duplicate() as ShaderMaterial
			bveil_mat.set_shader_parameter("coupled_tree", false)
			bveil_mat.set_shader_parameter("sway_w", Vector3.ZERO)
			bveil_mat.set_shader_parameter("sway_c", 0.22)
			bveil_mat.set_shader_parameter("sway_a", 0.035)
			var miwv := MeshInstance3D.new(); miwv.name = "BoulderVeilThreads"; miwv.mesh = mwv; miwv.material_override = bveil_mat
			_rr_root.add_child(miwv)

		for bi in 3:
			var bx_off := float(bi - 1) * 78.0
			var bz_off := float((bi % 2) * 2 - 1) * 52.0
			var bgy := float(sampler.call("terrain_h", cx + bx_off, cz + bz_off))
			_spawn_fog_bank(Vector3(cx + bx_off, bgy + 10.0 + float(bi) * 4.5, cz + bz_off),
				Vector3(360.0, 18.0, 250.0), 0.020 if station_id == "escarpment" else 0.024,
				Color(0.92, 0.88, 0.80), Color(0.18, 0.16, 0.12))
			stats["atmos_volumes"] = int(stats["atmos_volumes"]) + 1
		_spawn_particles(Vector3(cx, cy + 8.5, cz), Vector3(175.0, 10.0, 175.0),
			210, 12.0, 1.45, 9.0, 20.0, Color(0.92, 0.88, 0.80, 0.24), 0.0, _puff_tex, "VeiledRimFogRibbons")


# ==============================================================================
# 5. RIM-SEGREGATED 5-STAGE FLORA PLACEMENT (HELIOTROPIC & WIND-VANED!)
# ==============================================================================

func _emit_proto_multimeshes(inst_by_proto: Dictionary) -> void:
	for pkey: String in inst_by_proto.keys():
		var buf: PackedFloat32Array = inst_by_proto[pkey]
		var n_inst := int(buf.size() / 12)
		if n_inst <= 0 or not _flora_protos.has(pkey):
			continue
		var prec: Dictionary = _flora_protos[pkey]
		var sp_name := str(prec.get("species", "riftrim_flora"))
		var guild_s := str(prec.get("guild", "north"))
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
			mmi.name = "Rr_%s_%s_p%d" % [sp_name, stg_s, pi]
			mmi.multimesh = mm
			if pt.get("material") is Material:
				mmi.material_override = pt["material"]
			mmi.set_meta("krator", {
				"id": "riftrim_flora/" + sp_name,
				"name": sp_name.replace("_", " ").capitalize(),
				"label": "%s (%s · %s rim)" % [sp_name.replace("_", " ").capitalize(), stg_s, guild_s],
				"kit": "riftrim_flora",
				"role": "flora:" + guild_s + "_rim",
				"stage": stg_s,
			})
			_rr_root.add_child(mmi)


func _populate_rim_flora(rim: String, station_id: String, sampler: RefCounted,
		shallow_sites: Array, stats: Dictionary) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var inst_by_proto := {}
	var stg_counts: Dictionary = stats["stages"]

	var hero_ov := curated_hero_override(station_id, sampler)
	var hero_eye: Vector3 = hero_ov.get("eye", Vector3(1e9, 1e9, 1e9))
	var hero_tgt: Vector3 = hero_ov.get("target", hero_eye)
	var hero_dir_xz := Vector2(hero_tgt.x - hero_eye.x, hero_tgt.z - hero_eye.z)
	if hero_dir_xz.length_squared() > 1e-3:
		hero_dir_xz = hero_dir_xz.normalized()

	var tree_pool: Array
	var ug_pool: Array
	var grid_step := 18.0
	var p_tree := 0.58
	if rim == "north":
		tree_pool = RrRimFlora.NORTH_TREE_SPECIES
		ug_pool = ["rr_lenswort_mat", "rr_starberry_heath_n"]
		grid_step = 17.5 if station_id == "lakes" else 19.5
		p_tree = 0.62 if station_id == "lakes" else 0.56
	elif rim == "south":
		tree_pool = RrRimFlora.SOUTH_TREE_SPECIES
		ug_pool = RrRimFlora.SOUTH_UG_SPECIES
		grid_step = 26.0 if station_id == "barrens" else 30.0
		p_tree = 0.42 if station_id == "barrens" else 0.36
	else:
		tree_pool = RrRimFlora.WEST_TREE_SPECIES
		ug_pool = RrRimFlora.WEST_UG_SPECIES
		grid_step = 17.0
		p_tree = 0.64

	# Canonical sun & wind headings for South-Rim heliotropic Sun Rosettes & wind-vaned Sailwort!
	var sun_yaw := atan2(-0.62, -0.38) # afternoon WSW sun azimuth
	var wind_yaw := atan2(0.80, 0.60) if station_id == "barrens" else atan2(0.30, 1.00)

	# 1. 5-Stage Architectural Rim Trees / Beacons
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
			# On `hearths`, keep the N-Rim Glass Forest on the snow-rimmed cold outer perimeter (`r > 112 m` from Old Hearth `(0,0)`)!
			if station_id == "hearths" and Vector2(wx, wz).length() < 112.0:
				continue
			var rel_cam := Vector2(wx - hero_eye.x, wz - hero_eye.z)
			if rel_cam.length() < (8.5 if rim == "south" else 12.0):
				continue
			var along_cam := rel_cam.dot(hero_dir_xz)
			if along_cam > 0.0 and along_cam < (16.0 if rim == "south" else 24.0) and absf(rel_cam.cross(hero_dir_xz)) < 6.5:
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.14:
				continue
			var sl := float(sampler.call("slope", wx, wz))
			if sl > (0.52 if rim == "south" else 0.48):
				continue
			var patch := SamplerScript.vnoise2(wx * 0.024, wz * 0.024, 467)
			if SamplerScript.hash01(i, j, 499) > p_tree * (0.65 + 0.65 * patch):
				continue

			var sp_pick := str(tree_pool[int(SamplerScript.hash01(i, j, 521) * float(tree_pool.size())) % tree_pool.size()])
			if rim == "north" and float(sampler.call("shore_moisture", wx, wz)) > 0.35:
				sp_pick = "frost_frill" if SamplerScript.hash01(i, j, 541) < 0.68 else "rim_beard_araucaria"
			elif rim == "west" and station_id == "gorge" and SamplerScript.hash01(i, j, 547) < 0.45:
				sp_pick = "dalab_cork_cedar"

			var r_stg := SamplerScript.hash01(i, j, 577)
			var stg := "mature"
			if idx_seq < 5:
				stg = RrRimFlora.STAGES[idx_seq]
			elif rim == "south":
				if r_stg < 0.20: stg = "seedling"
				elif r_stg < 0.40: stg = "sapling"
				elif r_stg < 0.62: stg = "juvenile"
				elif r_stg < 0.84: stg = "mature"
				else: stg = "veteran"
			else:
				if r_stg < 0.13: stg = "seedling"
				elif r_stg < 0.27: stg = "sapling"
				elif r_stg < 0.49: stg = "juvenile"
				elif r_stg < 0.78: stg = "mature"
				else: stg = "veteran"
			idx_seq += 1

			var use_hero := Vector2(wx - cx, wz - cz).length() < 175.0
			var pkey := RfGeo.pick_stage_key(_flora_by_species, sp_pick, stg, use_hero, SamplerScript.hash01(i, j, 601))
			if pkey == "":
				continue
			if not inst_by_proto.has(pkey):
				inst_by_proto[pkey] = PackedFloat32Array()
			var nrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.0)
			nrm = Vector3(nrm.x * 0.22, 1.0, nrm.z * 0.22).normalized()
			var sc := lerpf(0.86, 1.18, SamplerScript.hash01(i, j, 619))
			if station_id == "pass":
				sc *= 0.74
			var yaw := (wind_yaw + (SamplerScript.hash01(i, j, 641) - 0.5) * 0.35) if sp_pick == "black_krummholz_pine" else (SamplerScript.hash01(i, j, 641) * TAU)
			RfLook._append_inst(inst_by_proto[pkey], nrm, yaw, sc, Vector3(wx, gh - 0.08, wz))

			stg_counts[stg] = int(stg_counts[stg]) + 1
			stats["rim_trees"] = int(stats["rim_trees"]) + 1
			if sp_pick in RrRimFlora.NORTH_TREE_SPECIES:
				stats["north_trees"] = int(stats["north_trees"]) + 1
			elif sp_pick in RrRimFlora.SOUTH_TREE_SPECIES:
				stats["south_trees"] = int(stats["south_trees"]) + 1
			else:
				stats["west_trees"] = int(stats["west_trees"]) + 1

	# 2. North-Rim Shallows Glass Cane Groves (`rr_glass_cane` standing directly in `lakes` water shallows!)
	if station_id == "lakes":
		var cane_sites: Array = shallow_sites
		for ci in cane_sites.size():
			if ci % 2 != 0:
				continue
			var cp: Vector3 = cane_sites[ci]
			var ckey := RfGeo.pick_stage_key(_flora_by_species, "rr_glass_cane", "", true, float(ci % 7) / 7.0)
			if ckey != "":
				if not inst_by_proto.has(ckey):
					inst_by_proto[ckey] = PackedFloat32Array()
				RfLook._append_inst(inst_by_proto[ckey], Vector3.UP, float(ci) * 1.7, lerpf(0.85, 1.22, float(ci % 5) / 4.0), cp)
				stats["rim_clusters"] = int(stats["rim_clusters"]) + 1

	# 3. Rim-Specific Understory Carpets (Heliotropic Sun Rosettes, Wind-Vaned Sailwort, Mist Cups, Lenswort!)
	var u_step := 7.8 if rim == "south" else 9.2
	var ui0 := int(floor((bx.x + 10.0) / u_step))
	var ui1 := int(ceil((bx.z - 10.0) / u_step))
	var uj0 := int(floor((bx.y + 10.0) / u_step))
	var uj1 := int(ceil((bx.w - 10.0) / u_step))
	for j in range(uj0, uj1 + 1):
		for i in range(ui0, ui1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 701) - 0.5) * 0.85) * u_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 733) - 0.5) * 0.85) * u_step
			if wx < bx.x + 10.0 or wx > bx.z - 10.0 or wz < bx.y + 10.0 or wz > bx.w - 10.0:
				continue
			if station_id == "hearths" and Vector2(wx, wz).length() < 92.0:
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.08 or float(sampler.call("slope", wx, wz)) > 0.54:
				continue
			if SamplerScript.hash01(i, j, 761) > (0.56 if rim == "south" else 0.46):
				continue

			var u_sp := str(ug_pool[int(SamplerScript.hash01(i, j, 787) * float(ug_pool.size())) % ug_pool.size()])
			if rim == "south":
				# Cohesive zonal patches: slopes of Sailwort, fields of Sun Rosettes, pockets of Cushion Anemone!
				var z_patch := SamplerScript.vnoise2(wx * 0.018, wz * 0.018, 811)
				if z_patch < 0.36:
					u_sp = "rr_sun_rosette"
				elif z_patch < 0.68:
					u_sp = "rr_sailwort"
				else:
					u_sp = "rr_cushion_anemone_s"
			elif rim == "west" and station_id == "escarpment" and SamplerScript.hash01(i, j, 817) < 0.75:
				u_sp = "rr_mist_cup" if SamplerScript.hash01(i, j, 821) < 0.52 else "rr_moor_sponge_veil"

			var ukey := RfGeo.pick_stage_key(_flora_by_species, u_sp, "", true, SamplerScript.hash01(i, j, 823))
			if ukey == "":
				continue
			if not inst_by_proto.has(ukey):
				inst_by_proto[ukey] = PackedFloat32Array()
			var nrm2: Vector3 = sampler.call("terrain_normal", wx, wz, 1.5)
			nrm2 = Vector3(nrm2.x * 0.35, 1.0, nrm2.z * 0.35).normalized()
			var sc2 := lerpf(0.84, 1.26, SamplerScript.hash01(i, j, 853))
			var uyaw := SamplerScript.hash01(i, j, 877) * TAU
			if u_sp == "rr_sun_rosette":
				# All Sun Rosettes in a field face the sun in unison (`PLAN.md` L250)!
				uyaw = sun_yaw + (SamplerScript.hash01(i, j, 877) - 0.5) * 0.22
			elif u_sp == "rr_sailwort":
				# All Sailwort membranes turn edge-on to the rim wind (`PLAN.md` L251)!
				uyaw = wind_yaw + (SamplerScript.hash01(i, j, 877) - 0.5) * 0.20
			RfLook._append_inst(inst_by_proto[ukey], nrm2, uyaw, sc2, Vector3(wx, gh - 0.04, wz))
			stats["rim_clusters"] = int(stats["rim_clusters"]) + 1

	# 4. Curated Foreground Showcase Specimens on South Black Rim (`barrens` & `pass`) + Nocturnal Lantern Lobelia Beacon Lights!
	if rim == "south" and hero_dir_xz.length_squared() > 0.1:
		var h_rgt := Vector2(-hero_dir_xz.y, hero_dir_xz.x)
		var lob_offsets := [
			Vector2(15.0, -4.6), Vector2(21.0, 5.4), Vector2(30.0, -8.5),
			Vector2(38.0, 7.8), Vector2(49.0, -11.5), Vector2(58.0, 10.5),
		]
		for li in lob_offsets.size():
			var lo: Vector2 = lob_offsets[li]
			var lx := clampf(hero_eye.x + hero_dir_xz.x * lo.x + h_rgt.x * lo.y, bx.x + 14.0, bx.z - 14.0)
			var lz := clampf(hero_eye.z + hero_dir_xz.y * lo.x + h_rgt.y * lo.y, bx.y + 14.0, bx.w - 14.0)
			var ly := float(sampler.call("terrain_h", lx, lz))
			var sp_b := "rimroot_pagoda" if (li == 2) else "lantern_lobelia"
			var stg_b := "veteran" if (li % 2 == 0) else "mature"
			var pk_b := RfGeo.pick_stage_key(_flora_by_species, sp_b, stg_b, true, float(li) * 0.23)
			if pk_b != "":
				if not inst_by_proto.has(pk_b):
					inst_by_proto[pk_b] = PackedFloat32Array()
				RfLook._append_inst(inst_by_proto[pk_b], Vector3.UP, float(li) * 1.1, 1.12, Vector3(lx, ly - 0.08, lz))
				stg_counts[stg_b] = int(stg_counts[stg_b]) + 1
				stats["rim_trees"] = int(stats["rim_trees"]) + 1
				stats["south_trees"] = int(stats["south_trees"]) + 1
				if sp_b == "lantern_lobelia":
					_spawn_beacon_light(Vector3(lx, ly + 2.8, lz), Color(0.38, 0.76, 1.0), 3.10, 20.0, "LobeliaNightBeacon_%d" % li)
		# Dense foreground carpet of unison-tilted Sun Rosettes, wind-aligned Sailwort & crimson Cushion Anemones (`7..44 m`)
		for gi in 38:
			var gd := 7.5 + float(gi) * 0.95
			var gl := sin(float(gi) * 2.39996) * (3.2 + float(gi) * 0.28)
			var gx := clampf(hero_eye.x + hero_dir_xz.x * gd + h_rgt.x * gl, bx.x + 12.0, bx.z - 12.0)
			var gz := clampf(hero_eye.z + hero_dir_xz.y * gd + h_rgt.y * gl, bx.y + 12.0, bx.w - 12.0)
			var gy := float(sampler.call("terrain_h", gx, gz))
			var g_sp := "rr_sun_rosette" if (gi % 3 == 0) else ("rr_sailwort" if (gi % 3 == 1) else "rr_cushion_anemone_s")
			var g_key := RfGeo.pick_stage_key(_flora_by_species, g_sp, "", true, float(gi % 5) * 0.2)
			if g_key != "":
				if not inst_by_proto.has(g_key):
					inst_by_proto[g_key] = PackedFloat32Array()
				var gyaw := sun_yaw if g_sp == "rr_sun_rosette" else (wind_yaw if g_sp == "rr_sailwort" else float(gi) * 1.7)
				RfLook._append_inst(inst_by_proto[g_key], Vector3.UP, gyaw, 1.15, Vector3(gx, gy - 0.04, gz))
				stats["rim_clusters"] = int(stats["rim_clusters"]) + 1

	# 5. Curated Foreground Frost Frills & Bell Firs Framing the Upper Paternoster Tarn on `lakes`!
	if station_id == "lakes":
		var lk_trees := [
			[Vector2(54.0, 2138.0), "frost_frill", "veteran", 1.08],
			[Vector2(18.0, 2136.0), "bell_fir", "mature", 1.05],
			[Vector2(56.0, 2094.0), "frost_frill", "mature", 1.12],
			[Vector2(12.0, 2096.0), "frost_frill", "veteran", 1.15],
			[Vector2(24.0, 2082.0), "bell_fir", "veteran", 1.06],
			[Vector2(44.0, 2142.0), "frost_frill", "juvenile", 1.0],
		]
		for lt: Array in lk_trees:
			var lp: Vector2 = lt[0]
			var lgy := float(sampler.call("terrain_h", lp.x, lp.y))
			var lpk := RfGeo.pick_stage_key(_flora_by_species, str(lt[1]), str(lt[2]), true, 0.35)
			if lpk != "":
				if not inst_by_proto.has(lpk):
					inst_by_proto[lpk] = PackedFloat32Array()
				RfLook._append_inst(inst_by_proto[lpk], Vector3.UP, lp.x * 0.17, float(lt[3]), Vector3(lp.x, lgy - 0.08, lp.y))
				stg_counts[str(lt[2])] = int(stg_counts[str(lt[2])]) + 1
				stats["rim_trees"] = int(stats["rim_trees"]) + 1
				stats["north_trees"] = int(stats["north_trees"]) + 1

	_emit_proto_multimeshes(inst_by_proto)
