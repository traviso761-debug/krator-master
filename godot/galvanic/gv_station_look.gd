extends Node3D
## GALVANIC ("THE RIFT BATTERY") STATION LOOK, 5-STAGE ELECTRO-FLORA, GEOCHEMICAL WATER & FAUNA PASS
## (`godot/galvanic/gv_station_look.gd`).
## Upgrades all 3 walkable `galvanic` stations (`strand`, `deep`, `gossan`) onto 1K PBR Material Library textures
## (`biomes/galvanic/materials.json`), dresses pH 2 wine-red acid streams, pH 2.8-4 orange ochre rimstone terraces,
## and 60 degC Atlantis-II anoxic metal brine (`gv_galvanic_water.gdshader`), builds multi-spired relict black-smoker
## galvanic sulfide chimneys, scalloped schwertmannite sinter shelves & the jagged barren Iron-Hat gossan crag ridge,
## populates 5-stage <= 3.15 m electro-trophic colonies + vertebrate-grade Ochre Wader hexapods, and drives 2.10..2.21 atm
## hot Rift-floor air coupled strictly to `KratorSky`'s live linear horizon.
##
## CANONICAL INVARIANT (`biomes/galvanic/PLAN.md` §2 & §16 `noGlow`):
##   "Nothing glows. A spark is not earned either: 0.8 V does not jump a gap."
##   STRICTLY ZERO `emission_enabled`, ZERO self-emission, and ZERO self-emissive fog anywhere!

const RfGeo := preload("res://rift/rf_alien_flora.gd")
const RrLook := preload("res://riftrim/rr_station_look.gd")
const MvgLook := preload("res://mountain_volcano_glacier/mvg_region_look.gd")
const GvFlora := preload("res://galvanic/gv_electro_flora.gd")
const GvFaunaScript := preload("res://galvanic/gv_fauna.gd")
const GvWaterShader := preload("res://shaders/gv_galvanic_water.gdshader")
const KRand := preload("res://tests/rand/krand.gd")

var _tex_cache := {}
var _shared_ready := false
var _flora_protos := {}
var _fauna: RefCounted = null
var _gv_root: Node3D = null
var _fauna_root: Node3D = null
var _puff_tex: ImageTexture = null
var _water_mats := {}
var _active_water_mats: Array = []
var _active_station := ""
var _active_sampler: RefCounted = null
var _tidal_pump := 0.375
var last_stats := {}


func _ready() -> void:
	_gv_root = Node3D.new()
	_gv_root.name = "GalvanicPunchUpPass"
	add_child(_gv_root)
	set_process(true)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	if not FileAccess.file_exists(abs_path):
		return null
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_shared() -> void:
	if _shared_ready:
		return
	_shared_ready = true
	var lib_dir := _repo_root() + "/core/materials/library/"
	_flora_protos = GvFlora.build_all_species_prototypes(_tex_cache, lib_dir)
	_fauna = GvFaunaScript.new()
	_fauna.call("ensure_prototypes", lib_dir, Callable(self, "_tex"))
	_puff_tex = MvgLook._build_radial_alpha_texture(64, 2.2)
	for wm: Array in [
		["acid", 0, Vector2(-0.15, 0.98)],
		["ochre", 1, Vector2(-0.15, 0.98)],
		["brine", 2, Vector2(0.08, 0.99)],
		["far_brine", 3, Vector2(0.08, 0.99)],
	]:
		var sm := ShaderMaterial.new()
		sm.shader = GvWaterShader
		sm.set_shader_parameter("water_mode", int(wm[1]))
		sm.set_shader_parameter("flow_dir", wm[2])
		sm.set_shader_parameter("tidal_pump", _tidal_pump)
		_water_mats[str(wm[0])] = sm


func clear_pass() -> void:
	_active_station = ""
	_active_sampler = null
	_active_water_mats.clear()
	if _fauna != null:
		_fauna.call("clear_fauna")
	_fauna_root = null
	if _gv_root != null:
		for ch: Node in _gv_root.get_children():
			_gv_root.remove_child(ch)
			ch.free()
		_gv_root.visible = false
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var env := (sky_v as Object).get("env") as Environment
			env.volumetric_fog_enabled = false
			env.volumetric_fog_emission = Color.BLACK
			env.volumetric_fog_emission_energy = 0.0
			env.fog_aerial_perspective = 0.0
			env.fog_light_energy = 0.85


func _process(delta: float) -> void:
	if _gv_root == null or not _gv_root.visible or _active_station == "":
		return
	if _fauna != null and _active_sampler != null:
		_fauna.call("tick", delta, _active_sampler)
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 14.6
			var dy := float((sky_v as Object).get("day")) if (sky_v as Object).get("day") != null else 70.0
			# Daily sidereal tidal-libration pump (`GALV_PHYS.tide`: (0.5 + 0.5 * cos(phase))^2, mean 3/8)
			var sid_phase := (dy * 1.0027379 + hr / 24.0) * TAU
			var c_nod := 0.5 + 0.5 * cos(sid_phase)
			_tidal_pump = c_nod * c_nod
			for sm_v: Variant in _active_water_mats:
				var sm := sm_v as ShaderMaterial
				if sm != null:
					sm.set_shader_parameter("tidal_pump", _tidal_pump)
			var night_k := maxf(smoothstep(17.4, 20.4, hr), 1.0 - smoothstep(4.6, 7.3, hr))
			_sync_galvanic_env(sky_v as Object, (sky_v as Object).get("env") as Environment, _active_station, night_k)


# ==============================================================================
# 1. CURATED HERO VIEWS & SCENIC POIS FOR `strand`, `deep`, AND `gossan`
# ==============================================================================

static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	match station_id:
		"strand":
			# Overlooking the Wine-Red pH 2 Middle Acid Stream, Scalloped Orange Schwertmannite Sinter Shelves,
			# Brass Masts, Peacock-Tarnished Cell Reefs, Yellow Sulfur Runners & Ochre Waders!
			var ex := -144.0; var ez := -114.0
			var tx := -176.0; var tz := -68.0
			var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
			var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
			return {"eye": Vector3(ex, eg + 3.4, ez), "target": Vector3(tx, tg + 0.9, tz)}
		"deep":
			# Perched above the North Acid Stream's Orange Terraces & Relict Black-Smoker Galvanic Sulfide Chimneys
			# plunging across the 4-Band Mineral Bathtub Shelf into the Steaming 60 degC Metal Brine Crater!
			var ex_d := -96.0; var ez_d := -922.0
			var tx_d := -128.0; var tz_d := -852.0
			var eg_d := maxf(float(sampler.call("terrain_h", ex_d, ez_d)), float(sampler.call("water_h", ex_d, ez_d)))
			var tg_d := maxf(float(sampler.call("terrain_h", tx_d, tz_d)), float(sampler.call("water_h", tx_d, tz_d)))
			return {"eye": Vector3(ex_d, eg_d + 4.2, ez_d), "target": Vector3(tx_d, tg_d + 0.8, tz_d)}
		"gossan":
			# From the Redox-Toe Water-Table Seep Line (`z ~ 334`), looking across the pH 2 Wine-Red Acid Stream,
			# Orange Schwertmannite Sinter Shelves, Store-Jar Flood Flats, and up the Barren Rust-Red Iron-Hat Gossan Crags!
			var ex_g := -18.0; var ez_g := 358.0
			var tx_g := 22.0; var tz_g := 268.0
			var eg_g := maxf(float(sampler.call("terrain_h", ex_g, ez_g)), float(sampler.call("water_h", ex_g, ez_g)))
			var tg_g := maxf(float(sampler.call("terrain_h", tx_g, tz_g)), float(sampler.call("water_h", tx_g, tz_g)))
			return {"eye": Vector3(ex_g, eg_g + 3.6, ez_g), "target": Vector3(tx_g, tg_g + 1.4, tz_g)}
	return {}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	var out: Array = []
	var hero := curated_hero_override(station_id, sampler)
	if not hero.is_empty():
		out.append({"label": "Hero", "eye": hero["eye"], "target": hero["target"]})
	if sampler == null:
		return out
	var mk := func(lbl: String, ex: float, ez: float, eh: float, tx: float, tz: float, th: float) -> Dictionary:
		var gy0 := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
		var gy1 := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
		return {"label": lbl, "eye": Vector3(ex, gy0 + eh, ez), "target": Vector3(tx, gy1 + th, tz)}
	match station_id:
		"strand":
			out.append(mk.call("Acid Stream & Waders", -174.0, -72.0, 2.5, -196.0, -34.0, 0.8))
			out.append(mk.call("Terminal Brine Mouth", -212.0, 14.0, 3.6, -242.0, 74.0, 0.4))
		"deep":
			out.append(mk.call("Black-Smoker Chimneys", -172.0, -1002.0, 3.8, -108.0, -921.0, 1.8))
			out.append(mk.call("60C Metal Brine Shelf", -58.0, -876.0, 3.2, -88.0, -790.0, 0.4))
		"gossan":
			out.append(mk.call("Barren Iron-Hat Crags", 54.0, 188.0, 4.2, 22.0, 134.0, 2.0))
			out.append(mk.call("Savanna Toxicity Edge", -92.0, 290.0, 3.6, -135.0, 235.0, 3.0))
	return out


# ==============================================================================
# 2. MAIN STATION DRESSING ENTRYPOINT (`apply_station`)
# ==============================================================================

func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, _cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared()
	_gv_root.visible = true
	_active_station = station_id
	_active_sampler = sampler
	# Suppress generic grey gumdrop boulders so galvanic gossan crags, ochre terraces & electro-reefs own the floor
	sampler.set("outcrop_density", 0.04)

	var lib_dir := _repo_root() + "/core/materials/library/"
	var stats := {
		"station": station_id,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"water_surfaces": 0,
		"landmarks_built": 0,
		"arch_colonies": 0,
		"cathode_towers": 0,
		"iron_hat_battery_items": 0,
		"max_stature_m": 0.0,
		"clusters": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
	}

	var h_ov := curated_hero_override(station_id, sampler)
	var he: Vector3 = h_ov.get("eye", Vector3.ZERO)
	var ht: Vector3 = h_ov.get("target", Vector3(0.0, 0.0, -20.0))

	_dress_buckets_and_items(station_id, world_root, lib_dir, stats)
	_dress_water(station_id, world_root, stats)
	_build_galvanic_landmarks(station_id, sampler, lib_dir, stats)
	_populate_electro_flora(station_id, sampler, he, ht, stats)

	_fauna_root = Node3D.new()
	_fauna_root.name = "GalvanicFauna"
	_gv_root.add_child(_fauna_root)
	var f_st: Dictionary = _fauna.call("populate_station", station_id, _fauna_root, sampler, he, ht)
	stats["fauna_total"] = int(f_st.get("fauna_total", 0))
	stats["fauna_species"] = int(f_st.get("fauna_species", 0))

	# Enforce canonical `noGlow` invariant across all imported & built nodes
	_strip_any_emissive_recursive(world_root)
	_strip_any_emissive_recursive(_gv_root)

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 14.6
			var nk := maxf(smoothstep(17.4, 20.4, hr), 1.0 - smoothstep(4.6, 7.3, hr))
			_sync_galvanic_env(sky_v as Object, (sky_v as Object).get("env") as Environment, station_id, nk)
		var ft_root := host_p.get("far_terrain_root") as Node3D
		if ft_root != null:
			var fw := ft_root.get_node_or_null("FarWater") as MeshInstance3D
			if fw != null:
				var far_sm := (_water_mats["far_brine"] as ShaderMaterial).duplicate() as ShaderMaterial
				fw.material_override = far_sm
				_active_water_mats.append(far_sm)

	last_stats = stats
	return stats


func _make_host_pbr(lib_dir: String, folder: String, desat := 0.0, r_lift := 0.16, n_sc := 1.26,
		irid := false, ir_a := Vector3.ONE, ir_b := Vector3.ONE) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = KratorBiome.BARK
	sm.set_shader_parameter("srgb_vcol", false)
	sm.set_shader_parameter("desat_gain", desat)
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
		sm.set_shader_parameter("normal_scale", n_sc)
	var rt := _tex(lib_dir + folder + "/roughness.png", "data")
	if rt == null:
		rt = _tex(lib_dir + folder + "/roughness.jpg", "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", r_lift)
	return sm


func _dress_buckets_and_items(_station_id: String, world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
	var fmats: Dictionary = _flora_protos["materials"]
	var smoker_mat := _make_host_pbr(lib_dir, "rock.sulfide.chimney", 0.0, 0.14, 1.30,
		true, Vector3(1.16, 0.98, 0.74), Vector3(0.54, 0.84, 1.44))
	if not bool(smoker_mat.get_shader_parameter("has_tex")):
		smoker_mat = fmats["brine"]
	var kin_bark := _make_host_pbr(lib_dir, "bark.baobab", 0.0, 0.16, 1.24)
	var kin_leaf := ShaderMaterial.new()
	kin_leaf.shader = KratorBiome.FOLIAGE
	kin_leaf.set_shader_parameter("srgb_vcol", false)
	kin_leaf.set_shader_parameter("desat_gain", 0.0)
	kin_leaf.set_shader_parameter("alpha_test", 0.36)
	kin_leaf.set_shader_parameter("dream_k", 0.0)
	kin_leaf.set_shader_parameter("coupled_tree", true)
	kin_leaf.set_shader_parameter("sway_w", Vector3.ZERO)
	kin_leaf.set_shader_parameter("sway_c", 0.12)
	var kl_tex := _tex(lib_dir + "card.palm.fan/albedo.png", "albedo")
	if kl_tex != null:
		kin_leaf.set_shader_parameter("albedo_tex", kl_tex)
		kin_leaf.set_shader_parameter("has_tex", true)

	var buckets := world_root.get_node_or_null("Buckets")
	if buckets != null:
		for ch: Node in buckets.get_children():
			var mi := ch as MeshInstance3D
			if mi == null or not mi.visible or mi.mesh == null:
				continue
			var bmeta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var bid_s := (mi.name + " " + str(bmeta.get("id", ""))).to_lower()
			if bid_s.contains("rift/") or bid_s.contains("bark"):
				mi.material_override = kin_bark
			else:
				mi.material_override = smoker_mat
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1

	var item_map := {
		"gvcrust": "sulfide",
		"gvrunner": "sulfur",
		"gvmast": "tarnish",
		"gvfrill": "sulfide",
		"gvreef": "tarnish",
		"gvjar": "amber",
		"gvvitmat": "vitriol",
		"gvvitcryst": "vitriol",
		"gvwebmat": "weblace",
		"gvwebhub": "amber",
		"gvsulfcone": "sulfur",
		"gvsulflip": "sulfur",
		"gvweirshelf": "ochre",
		"gvweirlip": "ochre",
		"gvvanecomb": "tarnish",
		"gvvaneblade": "vanefin",
		"gvplumerod": "tarnish",
		"gvplumefrond": "plumecard",
		"gvhairstream": "haircard",
		"gvhairhold": "vitriol",
		"gvtowerstack": "brine",
		"gvtowercrown": "tarnish",
		"gvionsac": "amber",
		"gvionstem": "sulfur",
		"gvsponge": "sponge",
		"gvspongepore": "sulfide",
		"gvshuntseg": "sulfur",
		"gvshuntstilt": "brine",
		"gvvalvebulb": "valve",
		"gvvalvelip": "sulfur",
		"gvseepskirt": "tarnish",
		"gvseepthroat": "valve",
	}

	var items := world_root.get_node_or_null("Items")
	if items != null:
		for chi: Node in items.get_children():
			var mmi := chi as MultiMeshInstance3D
			if mmi == null or not mmi.visible or mmi.multimesh == null:
				continue
			var imeta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
			var iid := (mmi.name + " " + str(imeta.get("id", ""))).to_lower()
			var matched := false
			for gk: String in item_map:
				if iid.contains(gk):
					mmi.material_override = fmats[item_map[gk]]
					matched = true
					break
			if not matched and iid.contains("rift/"):
				if iid.contains("trunk") or iid.contains("rod") or iid.contains("pod") or iid.contains("urchin"):
					mmi.material_override = kin_bark
				else:
					mmi.material_override = kin_leaf
				matched = true
			if matched:
				stats["items_dressed"] = int(stats["items_dressed"]) + 1


func _dress_water(_station_id: String, world_root: Node3D, stats: Dictionary) -> void:
	_active_water_mats.clear()
	for wpath: String in ["Water", "PageFrame/Water"]:
		var wh := world_root.get_node_or_null(wpath)
		if wh == null:
			continue
		for chw: Node in wh.get_children():
			var mi := chw as MeshInstance3D
			if mi == null or not mi.visible:
				continue
			var orig_sm := mi.material_override as ShaderMaterial
			var km: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var wkind := str(km.get("kind", "")).to_lower()
			var wname := (mi.name + " " + str(km.get("name", "")) + " " + wkind).to_lower()

			var key := "acid"
			if wname.contains("the deep") or wname.contains("terminal sea") or wkind == "open":
				key = "brine"
			elif wname.contains("terrace") and not wname.contains("riser"):
				key = "ochre"

			var sm := (_water_mats[key] as ShaderMaterial).duplicate() as ShaderMaterial
			if wkind == "flow":
				sm.set_shader_parameter("is_flow_ribbon", true)
				if orig_sm != null:
					var uk: Variant = orig_sm.get_shader_parameter("use_keep")
					if uk != null:
						sm.set_shader_parameter("use_keep", bool(uk))
					var ufo: Variant = orig_sm.get_shader_parameter("use_flow_origin")
					if ufo != null:
						sm.set_shader_parameter("use_flow_origin", bool(ufo))
					var fo: Variant = orig_sm.get_shader_parameter("flow_origin")
					if fo is Vector2:
						sm.set_shader_parameter("flow_origin", fo)
					var mrg: Variant = orig_sm.get_shader_parameter("margin")
					if mrg != null:
						sm.set_shader_parameter("margin", float(mrg))
			mi.material_override = sm
			_active_water_mats.append(sm)
			stats["water_surfaces"] = int(stats["water_surfaces"]) + 1


# ==============================================================================
# 3. 3D GEOCHEMICAL LANDMARKS: SCALLOPED OCHRE TERRACES, SMOKERS & IRON-HAT CRAGS
# ==============================================================================

func _commit_lm(B: Dictionary, mat: Material, nm: String, stats: Dictionary) -> void:
	var m := RfGeo._commit_mesh(B, false)
	if m != null:
		var mi := MeshInstance3D.new()
		mi.name = nm
		mi.mesh = m
		mi.material_override = mat
		_gv_root.add_child(mi)
		stats["landmarks_built"] = int(stats["landmarks_built"]) + 1


static func _append_scalloped_ochre_sinter_shelf(B: Dictionary, sampler: RefCounted, cx: float, cz: float,
		arc_yaw: float, rad_x: float, rad_z: float, shelf_h: float, phase: float) -> void:
	# Builds a low, organic crescentic schwertmannite/jarosite sinter terrace step rooted -0.25 m into the ground
	# (never a closed tire ring sitting on top of water!).
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var segs := 16
	var base := V.size()
	var gy_c := float(sampler.call("terrain_h", cx, cz))
	var wy_c := float(sampler.call("water_h", cx, cz))
	var top_y := maxf(gy_c, wy_c) + shelf_h
	V.append(Vector3(cx, top_y, cz))
	N.append(Vector3.UP)
	UV0.append(Vector2(cx * 0.28, cz * 0.28))
	C.append(Color(1.14, 0.94, 0.72))

	for s in range(segs + 1):
		var a := TAU * float(s) / float(segs)
		var lobe := 1.0 + 0.22 * sin(a * 3.0 + phase) + 0.12 * cos(a * 5.0 - phase * 1.3)
		var lx := cos(a) * rad_x * lobe
		var lz := sin(a) * rad_z * lobe
		var wx := cx + cos(arc_yaw) * lx - sin(arc_yaw) * lz
		var wz := cz + sin(arc_yaw) * lx + cos(arc_yaw) * lz
		var gh := float(sampler.call("terrain_h", wx, wz))
		var rim_y := maxf(gh + 0.04, top_y - 0.05 * (1.0 - cos(a)))
		var foot_y := minf(gh, gy_c) - 0.28
		var out_n := Vector3(wx - cx, 0.35, wz - cz).normalized()
		V.append(Vector3(wx, rim_y, wz))
		N.append(Vector3(out_n.x * 0.35, 0.94, out_n.z * 0.35).normalized())
		UV0.append(Vector2(wx * 0.28, wz * 0.28))
		C.append(Color(1.06, 0.80, 0.56))

		V.append(Vector3(wx + out_n.x * 0.32, foot_y, wz + out_n.z * 0.32))
		N.append(out_n)
		UV0.append(Vector2((wx + out_n.x * 0.32) * 0.28, (wz + out_n.z * 0.32) * 0.28))
		C.append(Color(0.78, 0.48, 0.32))

	for s2 in segs:
		var t0 := base + 1 + s2 * 2
		var b0 := t0 + 1
		var t1 := base + 1 + (s2 + 1) * 2
		var b1 := t1 + 1
		var out_hint := (V[t0] - Vector3(cx, top_y, cz)).normalized()
		RfGeo._tri(B, base, t1, t0, Vector3.UP)
		RfGeo._tri(B, t0, t1, b1, out_hint)
		RfGeo._tri(B, t0, b1, b0, out_hint)


static func _append_jagged_gossan_tor(B: Dictionary, sampler: RefCounted, cx: float, cz: float,
		rx: float, ry: float, rz: float, yaw: float, seed_i: int) -> void:
	# Builds an asymmetric, jagged rust-red boxwork gossan crag (strike-tilted ironstone spire + faceted ribs,
	# rooted -0.9 m below terrain at every perimeter vertex so zero floating edges ever appear!).
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var sides := 9
	var rings := 4
	var base_v := V.size()
	var cy := float(sampler.call("terrain_h", cx, cz))
	var tilt_x := sin(float(seed_i) * 1.37) * 0.28 * rx
	var tilt_z := cos(float(seed_i) * 0.91) * 0.24 * rz

	var ring_r: Array[float] = [1.14, 0.94, 0.68, 0.34]
	var ring_h: Array[float] = [-0.90, 0.28, 0.72, 1.0]
	for ri in rings:
		var rf: float = ring_r[ri]
		var hf: float = ring_h[ri]
		for si in range(sides + 1):
			var a := TAU * float(si) / float(sides)
			var jag := 1.0 + 0.24 * sin(a * 2.0 + float(seed_i) * 1.1) + 0.17 * cos(a * 3.0 - float(ri + seed_i) * 1.7)
			var lx := cos(a) * rx * rf * jag + (maxf(0.0, hf) * tilt_x)
			var lz := sin(a) * rz * rf * jag + (maxf(0.0, hf) * tilt_z)
			var wx := cx + cos(yaw) * lx - sin(yaw) * lz
			var wz := cz + sin(yaw) * lx + cos(yaw) * lz
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wy: float = (minf(gh, cy) - 0.95) if ri == 0 else (cy + hf * ry * (0.86 + 0.18 * sin(a + float(seed_i))))
			var out_n := Vector3(wx - cx, 0.32 + 0.25 * maxf(0.0, hf), wz - cz).normalized()
			V.append(Vector3(wx, wy, wz))
			N.append(out_n)
			UV0.append(Vector2(wx * 0.22, wy * 0.24 + wz * 0.12))
			var t_up := clampf(hf, 0.0, 1.0)
			C.append(Color(0.74, 0.50, 0.40).lerp(Color(1.12, 0.86, 0.72), t_up))

	var stride := sides + 1
	for ri2 in (rings - 1):
		for si2 in sides:
			var a0 := base_v + ri2 * stride + si2
			var b0 := a0 + 1
			var c0 := a0 + stride
			var d0 := c0 + 1
			var oh := (V[a0] - Vector3(cx, cy, cz)).normalized()
			RfGeo._tri(B, a0, c0, b0, oh)
			RfGeo._tri(B, b0, c0, d0, oh)

	# Jagged summit ridge cap
	var apex_idx := V.size()
	V.append(Vector3(cx + tilt_x * 1.05, cy + ry * 1.06, cz + tilt_z * 1.05))
	N.append(Vector3.UP)
	UV0.append(Vector2(cx * 0.22, cz * 0.22))
	C.append(Color(1.16, 0.90, 0.76))
	var top_row := base_v + (rings - 1) * stride
	for si3 in sides:
		RfGeo._tri(B, apex_idx, top_row + si3 + 1, top_row + si3, Vector3.UP)


func _spawn_brine_steam(center: Vector3, ext: Vector3, amount: int, nm: String) -> void:
	var gp := GPUParticles3D.new()
	gp.name = nm
	gp.position = center
	gp.amount = amount
	gp.lifetime = 8.5
	gp.preprocess = 5.0
	gp.visibility_aabb = AABB(-ext * 2.0, ext * 4.0)
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = ext
	pm.direction = Vector3(0.22, 0.94, 0.16).normalized()
	pm.spread = 32.0
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 1.15
	pm.scale_min = 6.0
	pm.scale_max = 15.0
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	grad.colors = PackedColorArray([
		Color(0.92, 0.90, 0.86, 0.0),
		Color(0.92, 0.90, 0.86, 0.14),
		Color(0.92, 0.90, 0.86, 0.09),
		Color(0.92, 0.90, 0.86, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	var sm := StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.billboard_keep_scale = true
	sm.vertex_color_use_as_albedo = true
	sm.albedo_texture = _puff_tex
	sm.emission_enabled = false
	sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	qm.material = sm
	gp.draw_pass_1 = qm
	_gv_root.add_child(gp)


func _build_galvanic_landmarks(station_id: String, sampler: RefCounted, lib_dir: String, stats: Dictionary) -> void:
	var rng := KRand.Stream.new(940700 + station_id.hash() % 6000)
	var gossan_mat := _make_host_pbr(lib_dir, "rock.gossan", 0.0, 0.18, 1.28)
	var terrace_mat := _make_host_pbr(lib_dir, "ground.rust.terrace", 0.0, 0.14, 1.26)
	var efflor_mat := _make_host_pbr(lib_dir, "ground.efflorescence", 0.0, 0.16, 1.22)
	var smoker_mat := _make_host_pbr(lib_dir, "rock.sulfide.chimney", 0.0, 0.14, 1.30,
		true, Vector3(1.16, 0.98, 0.74), Vector3(0.54, 0.84, 1.44))
	if not bool(smoker_mat.get_shader_parameter("has_tex")):
		smoker_mat = (_flora_protos["materials"] as Dictionary)["brine"]

	if station_id == "strand":
		# 1. Scalloped Orange Schwertmannite/Jarosite Sinter Shelves flanking both banks of the Wine-Red Acid Stream!
		var B_terr := RfGeo._new_buf()
		var B_effl := RfGeo._new_buf()
		var B_goss := RfGeo._new_buf()
		for ti in 26:
			var u := float(ti) / 25.0
			var side := -1.0 if (ti % 2 == 0) else 1.0
			var bank_off := side * float(rng.call("range_f", 5.2, 11.5))
			var sx := lerpf(-134.0, -228.0, u) + bank_off
			var sz := lerpf(-140.0, 26.0, u) + float(rng.call("range_f", -3.0, 3.0))
			_append_scalloped_ochre_sinter_shelf(B_terr, sampler, sx, sz,
				float(rng.call("range_f", 0.0, TAU)),
				float(rng.call("range_f", 2.4, 4.8)),
				float(rng.call("range_f", 1.8, 3.6)),
				float(rng.call("range_f", 0.10, 0.24)),
				float(ti) * 1.1)
		# 2. White/Cyan Zinc-Copper Vitriol Efflorescence Blooms + Jagged Gossan Sulfide Tors on dry interfluves!
		for ei in 24:
			var ex := float(rng.call("range_f", -340.0, 45.0))
			var ez := float(rng.call("range_f", -290.0, 110.0))
			var ey := float(sampler.call("terrain_h", ex, ez))
			var ew := float(sampler.call("water_h", ex, ez))
			if ew <= ey - 0.22:
				var c_vit := Color(0.68, 0.96, 0.98) if ei % 2 == 0 else Color(1.04, 1.04, 0.98)
				RrLook._append_terrain_drift(B_effl, sampler, ex, ez,
					float(rng.call("range_f", 4.4, 8.8)), float(rng.call("range_f", 2.8, 5.8)),
					0.12, float(ei) * 0.9, c_vit, c_vit * 0.76)
				if ei % 3 == 0:
					var gr := float(rng.call("range_f", 1.8, 3.8))
					_append_jagged_gossan_tor(B_goss, sampler, ex, ez, gr * 1.15, gr * 0.72, gr * 0.92,
						float(rng.call("range_f", 0.0, TAU)), ei + 10)
		_commit_lm(B_terr, terrace_mat, "StrandSchwertmanniteOchreSinterShelves", stats)
		_commit_lm(B_effl, efflor_mat, "StrandVitriolEfflorescenceBlooms", stats)
		_commit_lm(B_goss, gossan_mat, "StrandOxidisedGossanSulfideOutcrops", stats)

	elif station_id == "deep":
		# 1. Multi-Spired Organ-Pipe Relict Black-Smoker Galvanic Sulfide Chimneys (`SITE.smokers`, grounded `-1.1 m`!)
		var B_smk := RfGeo._new_buf()
		var B_ring := RfGeo._new_buf()
		var B_terr_d := RfGeo._new_buf()
		var smokers := [
			Vector4(-302.0, -924.0, 5.6, 1.10),
			Vector4(-108.0, -921.0, 5.2, 1.02),
			Vector4(62.0, -1033.0, 9.6, 1.68),
			Vector4(-156.0, -966.0, 7.2, 1.32),
			Vector4(-68.0, -888.0, 6.2, 1.18),
			Vector4(-214.0, -942.0, 7.8, 1.42),
		]
		for si in smokers.size():
			var sm: Vector4 = smokers[si]
			var min_y := float(sampler.call("terrain_h", sm.x, sm.y))
			for k in 8:
				var ka := float(k) / 8.0 * TAU
				min_y = minf(min_y, float(sampler.call("terrain_h", sm.x + cos(ka) * sm.w * 2.2, sm.y + sin(ka) * sm.w * 2.2)))
			# Central main smoker chimney
			RfGeo._add_tube(B_smk, [
				Vector3(sm.x, min_y - 1.15, sm.y),
				Vector3(sm.x + 0.10, min_y + sm.z * 0.52, sm.y - 0.08),
				Vector3(sm.x + 0.20, min_y + sm.z, sm.y - 0.14),
			], [sm.w * 1.24, sm.w * 0.78, sm.w * 0.48],
				[Color(0.46, 0.42, 0.40), Color(0.68, 0.60, 0.52), Color(1.06, 0.88, 0.54)],
				10, 1.0, 0.85, 1.0, 0.9, float(si), 7, 0.22, false)
			# 3 flanking parasitic organ-pipe sulfide spirelets around each smoker complex
			for pi in 3:
				var pa := float(pi) / 3.0 * TAU + float(si) * 0.9
				var pd := sm.w * (0.95 + 0.22 * float(pi))
				var px := sm.x + cos(pa) * pd
				var pz := sm.y + sin(pa) * pd
				var ph := sm.z * (0.38 + 0.16 * float(pi))
				var pr := sm.w * 0.46
				RfGeo._add_tube(B_smk, [
					Vector3(px, min_y - 1.10, pz),
					Vector3(px + cos(pa) * 0.08, min_y + ph, pz + sin(pa) * 0.08),
				], [pr * 1.25, pr * 0.55],
					[Color(0.44, 0.40, 0.38), Color(0.96, 0.78, 0.48)],
					8, 1.0, 0.9, 1.0, 0.9, float(si * 3 + pi), 6, 0.18, false)
		# 2. 4-Band Mineral Bathtub Ring along the seasonal brine shelf + North Stream Scalloped Ochre Shelves!
		for bi in 18:
			var bu := float(bi) / 17.0
			var bx_r := lerpf(-285.0, 135.0, bu)
			var bz_r := lerpf(-945.0, -865.0, bu) + sin(bu * 4.2) * 18.0
			var band_col: Color = [
				Color(0.92, 0.54, 0.38), # red-brown oxide
				Color(0.38, 0.36, 0.38), # dark sulfide
				Color(0.56, 0.78, 0.62), # green Fe-silicate
				Color(1.02, 1.00, 0.92), # pale anhydrite
			][bi % 4]
			RrLook._append_terrain_drift(B_ring, sampler, bx_r, bz_r, 11.5, 4.8, 0.12, bu * 1.4, band_col, band_col * 0.78)
		for ti2 in 16:
			var tu := float(ti2) / 15.0
			var side_d := -1.0 if (ti2 % 2 == 0) else 1.0
			var tx2 := lerpf(-185.0, -114.0, tu) + side_d * float(rng.call("range_f", 4.8, 9.5))
			var tz2 := lerpf(-1012.0, -868.0, tu)
			_append_scalloped_ochre_sinter_shelf(B_terr_d, sampler, tx2, tz2,
				float(rng.call("range_f", 0.0, TAU)), 3.2, 2.2, 0.16, float(ti2) * 0.9)
		_commit_lm(B_smk, smoker_mat, "DeepRelictBlackSmokerChimneys", stats)
		_commit_lm(B_ring, efflor_mat, "DeepFourBandMineralBathtubShelf", stats)
		_commit_lm(B_terr_d, terrace_mat, "DeepNorthStreamOchreTerraces", stats)
		# Faint morning steam rising strictly over the 60 degC hot metal brine (`z > -855`, `PLAN.md` §12)!
		var br_y := maxf(float(sampler.call("water_h", -80.0, -760.0)), float(sampler.call("terrain_h", -80.0, -760.0)))
		_spawn_brine_steam(Vector3(-80.0, br_y + 2.6, -760.0), Vector3(85.0, 2.5, 65.0), 95, "DeepHotMetalBrineSteam")

	elif station_id == "gossan":
		# 1. Barren Leached Rust-Red "Iron Hat" Gossan Crag Zone (`z = 72..286`, scattered organic tors & talus — ZERO battery life on it!)
		var B_hat := RfGeo._new_buf()
		var B_seep := RfGeo._new_buf()
		for hi in 32:
			var hu := float(hi) / 31.0
			var strike_x := lerpf(52.0, 2.0, hu)
			var spread_x := float(rng.call("range_f", -22.0, 22.0))
			var hx := strike_x + spread_x
			var hz := lerpf(74.0, 286.0, hu) + float(rng.call("range_f", -6.5, 6.5))
			var rx_t := float(rng.call("range_f", 1.8, 4.6))
			var ry_t := float(rng.call("range_f", 1.4, 4.2))
			var rz_t := float(rng.call("range_f", 1.6, 3.8))
			_append_jagged_gossan_tor(B_hat, sampler, hx, hz, rx_t, ry_t, rz_t,
				float(rng.call("range_f", 0.0, TAU)), hi + 50)
		# 2. Water-Table Redox-Toe Acid Seeps (`z ~ 311..322`) & Footwall Scalloped Ochre Sinter Shelves (`z = 326..495`)!
		for sp_pt: Vector3 in [Vector3(-8.0, 318.0, 3.8), Vector3(22.0, 314.0, 3.2), Vector3(-30.0, 311.0, 2.8), Vector3(6.0, 322.0, 3.4)]:
			_append_scalloped_ochre_sinter_shelf(B_seep, sampler, sp_pt.x, sp_pt.y, 0.4, sp_pt.z, sp_pt.z * 0.78, 0.18, sp_pt.x)
		for fi in 18:
			var fu := float(fi) / 17.0
			var side_f := -1.0 if (fi % 2 == 0) else 1.0
			var fx := lerpf(16.0, 124.0, fu) + side_f * float(rng.call("range_f", 4.5, 10.5))
			var fz := lerpf(326.0, 492.0, fu)
			_append_scalloped_ochre_sinter_shelf(B_seep, sampler, fx, fz,
				float(rng.call("range_f", 0.0, TAU)), 2.8, 2.1, 0.15, float(fi) * 1.2)
		_commit_lm(B_hat, gossan_mat, "GossanBarrenIronHatOreRib", stats)
		_commit_lm(B_seep, terrace_mat, "GossanWaterTableSeepTerraces", stats)


# ==============================================================================
# 4. 5-STAGE ELECTRO-TROPHIC COLONY PLACEMENT (<= 3.15 m, ZERO ON IRON HAT!)
# ==============================================================================

static func _on_iron_hat(station_id: String, wx: float, wz: float) -> bool:
	if station_id != "gossan":
		return false
	# Above `z < 302 m` along the central ore lens (`|x - lerpf(60, 0, z/300)| < 52 m`) is the leached dry Iron Hat!
	if wz < 302.0:
		var ore_x := lerpf(60.0, 0.0, clampf(wz / 300.0, 0.0, 1.0))
		if absf(wx - ore_x) < 52.0 or wz < 296.0:
			return true
	return false


func _populate_electro_flora(station_id: String, sampler: RefCounted, hero_eye: Vector3, hero_tgt: Vector3, stats: Dictionary) -> void:
	var rng := KRand.Stream.new(950300 + station_id.hash() % 8000)
	var bx: Vector4 = sampler.get("core_box")
	var fmats: Dictionary = _flora_protos["materials"]
	var stage_protos: Dictionary = _flora_protos["stages"]
	var cluster_protos: Dictionary = _flora_protos["clusters"]

	var fwd := Vector2(hero_tgt.x - hero_eye.x, hero_tgt.z - hero_eye.z).normalized()
	if fwd.length_squared() < 1e-4:
		fwd = Vector2(0.0, 1.0)
	var rgt := Vector2(-fwd.y, fwd.x)

	# Marine brine `cathode_tower_stack` allowed on `strand` & `deep`, strictly FORBIDDEN (`0`) on upland `gossan` (`HCHK.guilds`)!
	var allowed_arch: Array = ["cell_reef_colony", "sulfur_chimney_cluster", "ochre_weir_plume"]
	if station_id != "gossan":
		allowed_arch.append("cathode_tower_stack")

	var arch_xforms := {} # key "sp|stage|var" -> Array[Transform3D]
	var n_target := 220
	var placed := 0
	for attempt in 950:
		if placed >= n_target:
			break
		var wx: float
		var wz: float
		if placed < 75 and attempt < 360:
			# Concentrate rich multi-stage electro-reefs, brass masts & ochre weirs in the foreground/midground hero corridor!
			var d_f := float(rng.call("range_f", 8.0, 108.0))
			var lat := float(rng.call("range_f", -48.0, 48.0))
			wx = clampf(hero_eye.x + fwd.x * d_f + rgt.x * lat, bx.x + 16.0, bx.z - 16.0)
			wz = clampf(hero_eye.z + fwd.y * d_f + rgt.y * lat, bx.y + 16.0, bx.w - 16.0)
		else:
			wx = float(rng.call("range_f", bx.x + 18.0, bx.z - 18.0))
			wz = float(rng.call("range_f", bx.y + 18.0, bx.w - 18.0))

		if station_id == "gossan":
			# Keep native battery colonies strictly below the water-table seep line (`wz >= 306 m`) and inside the acid ore trough (`-65..142 m`)!
			wz = clampf(wz, maxf(306.0, bx.y + 18.0), bx.w - 18.0)
			if wz <= 306.5:
				wz = float(rng.call("range_f", 306.5, bx.w - 18.0))
			wx = clampf(wx, -65.0, 142.0)
		if _on_iron_hat(station_id, wx, wz):
			continue
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		var moist := float(sampler.call("shore_moisture", wx, wz))
		# Avoid deep open anoxic brine (> 0.58 m water depth), concentrate near streams, terraces, mounds & seeps!
		if wh > gh + 0.58:
			continue
		if station_id != "gossan" and moist < 0.08 and float(rng.call("range_f", 0.0, 1.0)) > 0.36:
			continue

		var st_name: String = GvFlora.STAGES[placed % 5]
		var sp_name: String = str(allowed_arch[placed % allowed_arch.size()])
		if sp_name == "cathode_tower_stack" and wh < gh - 0.25 and moist < 0.25:
			sp_name = "cell_reef_colony"
		var v_idx := placed % 2
		var sc_u := float(rng.call("range_f", 0.86, 1.02))
		var est_h := (2.96 if sp_name == "cathode_tower_stack" else (1.68 if sp_name == "cell_reef_colony" else 0.94)) * sc_u
		est_h = minf(est_h, 3.12)
		stats["max_stature_m"] = maxf(float(stats["max_stature_m"]), est_h)
		if sp_name == "cathode_tower_stack":
			stats["cathode_towers"] = int(stats["cathode_towers"]) + 1
		if _on_iron_hat(station_id, wx, wz):
			stats["iron_hat_battery_items"] = int(stats["iron_hat_battery_items"]) + 1

		var yaw := float(rng.call("range_f", 0.0, TAU))
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc_u), Vector3(wx, gh - 0.04, wz))
		var bkey := "%s|%s|%d" % [sp_name, st_name, v_idx]
		if not arch_xforms.has(bkey):
			arch_xforms[bkey] = []
		(arch_xforms[bkey] as Array).append(xf)
		var st_dict: Dictionary = stats["stages"]
		st_dict[st_name] = int(st_dict[st_name]) + 1
		placed += 1

	stats["arch_colonies"] = placed
	for bkey_s: String in arch_xforms:
		var parts_k := bkey_s.split("|")
		var sp_k := parts_k[0]; var st_k := parts_k[1]; var vi_k := int(parts_k[2])
		var part_list: Array = ((stage_protos[sp_k] as Dictionary)[st_k] as Array)[vi_k]
		var xfs: Array = arch_xforms[bkey_s]
		_emit_multimesh_parts("GvArch_" + sp_k + "_" + st_k + "_" + str(vi_k), part_list, xfs, fmats)

	# Contact-line & flood-zone circuit clusters (`gv_wire_runner_circuit`, `gv_store_jar_battery`, `gv_vitriol_efflorescence`, `gv_tidal_valve_seep`)
	var cl_xforms := {}
	var cl_placed := 0
	for c_att in 1100:
		if cl_placed >= 300:
			break
		var cx_p: float
		var cz_p: float
		if cl_placed < 95 and c_att < 380:
			var df_c := float(rng.call("range_f", 6.0, 96.0))
			var lt_c := float(rng.call("range_f", -44.0, 44.0))
			cx_p = clampf(hero_eye.x + fwd.x * df_c + rgt.x * lt_c, bx.x + 14.0, bx.z - 14.0)
			cz_p = clampf(hero_eye.z + fwd.y * df_c + rgt.y * lt_c, bx.y + 14.0, bx.w - 14.0)
		else:
			cx_p = float(rng.call("range_f", bx.x + 14.0, bx.z - 14.0))
			cz_p = float(rng.call("range_f", bx.y + 14.0, bx.w - 14.0))
		if station_id == "gossan":
			cz_p = clampf(cz_p, maxf(306.0, bx.y + 14.0), bx.w - 14.0)
			if cz_p <= 306.5:
				cz_p = float(rng.call("range_f", 306.5, bx.w - 14.0))
			cx_p = clampf(cx_p, -72.0, 148.0)
		if _on_iron_hat(station_id, cx_p, cz_p):
			continue
		var cgh := float(sampler.call("terrain_h", cx_p, cz_p))
		var cwh := float(sampler.call("water_h", cx_p, cz_p))
		if cwh > cgh + 0.14:
			continue
		var csp: String = GvFlora.CLUSTER_SPECIES[cl_placed % GvFlora.CLUSTER_SPECIES.size()]
		var cvi := cl_placed % 2
		var csc := float(rng.call("range_f", 0.88, 1.18))
		var cyaw := float(rng.call("range_f", 0.0, TAU))
		var cxf := Transform3D(Basis(Vector3.UP, cyaw).scaled(Vector3.ONE * csc), Vector3(cx_p, cgh - 0.02, cz_p))
		var ckey := "%s|%d" % [csp, cvi]
		if not cl_xforms.has(ckey):
			cl_xforms[ckey] = []
		(cl_xforms[ckey] as Array).append(cxf)
		cl_placed += 1

	stats["clusters"] = cl_placed
	for ckey_s: String in cl_xforms:
		var cp := ckey_s.split("|")
		var plist: Array = (cluster_protos[cp[0]] as Array)[int(cp[1])]
		_emit_multimesh_parts("GvCluster_" + cp[0] + "_" + cp[1], plist, cl_xforms[ckey_s], fmats)


func _emit_multimesh_parts(prefix: String, part_list: Array, xfs: Array, fmats: Dictionary) -> void:
	if xfs.is_empty():
		return
	for pi in part_list.size():
		var pd: Dictionary = part_list[pi]
		var mesh := pd.get("mesh") as ArrayMesh
		if mesh == null:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "%s_p%d" % [prefix, pi]
		mmi.multimesh = mm
		var mk := str(pd.get("gv_mat", "sulfide"))
		if fmats.has(mk):
			mmi.material_override = fmats[mk]
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_gv_root.add_child(mmi)


static func _strip_any_emissive_recursive(n: Node) -> void:
	if n is GeometryInstance3D:
		var gi := n as GeometryInstance3D
		if gi.material_override is StandardMaterial3D:
			var sm := gi.material_override as StandardMaterial3D
			sm.emission_enabled = false
			sm.emission_energy_multiplier = 0.0
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			for si in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(si)
				if m is StandardMaterial3D:
					(m as StandardMaterial3D).emission_enabled = false
					(m as StandardMaterial3D).emission_energy_multiplier = 0.0
	for ch: Node in n.get_children():
		_strip_any_emissive_recursive(ch)


# ==============================================================================
# 5. DENSE 2.10..2.21 ATM RIFT-BATTERY ATMOSPHERE (LINEAR SKY-HORIZON COUPLED!)
# ==============================================================================

func _sync_galvanic_env(sky_obj: Object, env: Environment, station_id: String, night_k: float) -> void:
	if env == null or sky_obj == null:
		return
	var day_k := clampf(1.0 - night_k, 0.0, 1.0)
	var target_p := 2.10 if station_id == "gossan" else 2.21
	if absf(float(sky_obj.get("pressure")) - target_p) > 0.02:
		sky_obj.set("pressure", target_p)
		sky_obj.call("_update")

	var sky_fog := Color(0.56, 0.54, 0.48).srgb_to_linear() * lerpf(1.0, 0.004, night_k)
	var lnow: Variant = sky_obj.get("look_now")
	if lnow is Dictionary and (lnow as Dictionary).has("fogC"):
		var fc: Array = (lnow as Dictionary)["fogC"]
		if fc.size() >= 3:
			sky_fog = Color(float(fc[0]), float(fc[1]), float(fc[2])).srgb_to_linear()

	# Warm white-hot 2.21 atm Rift-strand daytime shimmer coupled strictly to live linear sky horizon (`0` emissive fog!)
	var strand_day := Color(0.76, 0.70, 0.62).srgb_to_linear()
	env.fog_enabled = true
	env.fog_light_color = sky_fog.lerp(strand_day, 0.16 * day_k)
	env.fog_light_energy = lerpf(0.80, 0.06, night_k)
	env.fog_sun_scatter = lerpf(0.14, 0.0, night_k)
	env.fog_density = lerpf(0.00024 if station_id == "deep" else 0.00018, 0.00006, night_k)
	env.fog_aerial_perspective = lerpf(0.10, 0.0, night_k)
	env.ambient_light_sky_contribution = lerpf(0.88, 0.16, night_k)
	env.ambient_light_energy = lerpf(1.02, 0.96, night_k)
	env.volumetric_fog_enabled = false
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
