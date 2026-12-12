extends Node3D
## GOD'S HEARTH ALIEN-YELLOWSTONE CLIMAX CALDERA & ENDEMIC FAUNA PASS (`godot/godshearth/gh_station_look.gd`).
## Delivers 1K PBR material restoration, Grand Prismatic convective boiling springs (`gh_prismatic_spring.gdshader`),
## terrain-conforming 3D scalloped geyserite & dendritic bacterial outflow aprons, 3D fluted Mammoth travertine
## rimstone dam walls (gours) with animated white cascade veils, seamless open hot-lake horizons, billowing geothermal
## steam columns, fallen opalized Hearth-pipe logs, all 5 architectural Hearth growth stages (`GhHearthFlora`), and
## real-time animated 7-species Endemic & Caldera Hexapod Fauna (`GhFauna`) across all 5 walkable stations:
##   - `prismbasin`    (Grand Prismatic Spring & Hot Lake, +3,642 m — default station)
##   - `ventgrove`     (Climax Cathedral Hearth Forest & Solfatara, +3,740 m)
##   - `amberheadwall` (Pele's-Amber Ring-Fault Headwall & Plunge Pools, +4,120 m)
##   - `terraces`      (Mammoth Sinter & Jade-Iron Rimstone Terraces, +3,648 m)
##   - `xanaduspill`   (Spillway Breach Gorge & Mud-Cauldron Cataract, +3,380 m)

const GhHearthFlora := preload("res://godshearth/gh_hearth_flora.gd")
const GhFauna := preload("res://godshearth/gh_fauna.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const PrismaticSpringShader := preload("res://shaders/gh_prismatic_spring.gdshader")

var _tex_cache := {}
var _flora_ready := false
var _flora_protos := {}
var _flora_by_species := {}
var _fauna: RefCounted = null
var _gh_root: Node3D = null
var _steam_tex: ImageTexture = null
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _radiator_mat: ShaderMaterial = null
var last_stats := {}


func _ready() -> void:
	_gh_root = Node3D.new()
	_gh_root.name = "GodsHearthClimaxPass"
	add_child(_gh_root)
	set_process(true)


func clear_pass() -> void:
	_active_sampler = null
	_active_cam = null
	if _fauna != null:
		_fauna.call("clear_fauna")
	if _gh_root != null:
		for ch: Node in _gh_root.get_children():
			_gh_root.remove_child(ch)
			ch.free()
		_gh_root.visible = false


func _process(delta: float) -> void:
	if _gh_root == null or not _gh_root.visible or _fauna == null:
		return
	var cam_pos := _active_cam.global_position if (_active_cam != null and is_instance_valid(_active_cam)) else Vector3.ZERO
	_fauna.call("step", clampf(delta, 0.0, 0.1), _active_sampler, cam_pos)

	# Diurnal & eclipse Hearth thermosynthetic engine (`HEARTH.work` twin: open black at night & eclipse, silver spindle by day)
	_sync_diurnal_engine()


func _sync_diurnal_engine() -> void:
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.5, 19.6, hr), 1.0 - smoothstep(5.0, 7.1, hr))
			var ecl_k := 0.0
			var st_v: Variant = (sky_v as Object).get("state")
			if st_v is Dictionary:
				ecl_k = float((st_v as Dictionary).get("eclipse", 0.0))
			if host_p.has_meta("bt_force_eclipse"):
				ecl_k = maxf(ecl_k, float(host_p.get_meta("bt_force_eclipse")))
			var work_k := clampf(maxf(night_k, ecl_k * 0.96), 0.0, 1.0)
			if _fauna != null:
				_fauna.call("set_diurnal_glow", work_k)
			if _radiator_mat != null:
				_radiator_mat.set_shader_parameter("work_k", work_k)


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
		GhHearthFlora.build_prototypes(_flora_protos, _flora_by_species)
		GhHearthFlora.dress_materials(_flora_protos, repo, _tex_cache, 0.45)
		for pkey: String in _flora_protos.keys():
			for pt_v: Variant in (_flora_protos[pkey].get("parts", []) as Array):
				var pt: Dictionary = pt_v
				if str(pt.get("gh_mat", "")) == "pleat_radiator" and pt.get("material") is ShaderMaterial:
					_radiator_mat = pt["material"] as ShaderMaterial
					break
			if _radiator_mat != null:
				break
	if _fauna == null:
		_fauna = GhFauna.new()
	_fauna.call("ensure_prototypes", repo + "/core/materials/library/", Callable(self, "_tex"))
	if _steam_tex == null:
		_steam_tex = _build_soft_steam_puff_texture()


## Main entry point called by `biome_testbed.gd` when `current_biome_id == "godshearth"`.
func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_active_sampler = sampler
	_active_cam = cam

	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	var stats := {
		"station": station_id,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"items_hidden_legacy": 0,
		"springs_dressed": 0,
		"sinter_aprons": 0,
		"rimstone_dams": 0,
		"steam_plumes": 0,
		"hearth_trees": 0,
		"hearth_clusters": 0,
		"fauna_total": 0,
		"fauna_species": 0,
	}

	_dress_buckets(world_root, lib_dir, stats)
	_dress_items(world_root, lib_dir, stats)
	var water_res := _dress_station_water_and_springs(station_id, world_root, sampler, lib_dir, stats)
	var spring_sites: Array = water_res["springs"]
	var terrace_sites: Array = water_res["terraces"]
	_build_geothermal_features_and_steam(station_id, sampler, lib_dir, spring_sites, terrace_sites, stats)
	var hearth_anchors := _populate_hearth_flora(station_id, sampler, spring_sites, stats)
	var f_stats: Dictionary = _fauna.call("populate_station", station_id, _gh_root, sampler, spring_sites, terrace_sites, hearth_anchors)
	stats["fauna_total"] = int(f_stats.get("total", 0))
	stats["fauna_species"] = int(f_stats.get("species_count", 0))
	stats["fauna_by_species"] = f_stats.get("by_species", {})
	stats["fauna_anchors"] = (_fauna.get("species_anchors") as Dictionary).duplicate()
	_sync_diurnal_engine()
	last_stats = stats
	return stats


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	match station_id:
		"prismbasin":
			# Frame the 76 m Grand Prismatic Spring ([-95.4, 175.2]) with its 3D scalloped bacterial outflow apron, steam banks & seamless turquoise hot lake!
			var ex := -14.0
			var ez := 248.0
			var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
			var tg := maxf(float(sampler.call("terrain_h", -108.0, 166.0)), float(sampler.call("water_h", -108.0, 166.0)))
			return {
				"eye": Vector3(ex, eg + 31.0, ez),
				"target": Vector3(-108.0, tg + 2.0, 166.0),
			}
		"ventgrove":
			var ex2 := cx - 54.0
			var ez2 := cz - 46.0
			var eg2 := maxf(float(sampler.call("terrain_h", ex2, ez2)), float(sampler.call("water_h", ex2, ez2)))
			var tx2 := cx + 62.0
			var tz2 := cz + 56.0
			var tg2 := maxf(float(sampler.call("terrain_h", tx2, tz2)), float(sampler.call("water_h", tx2, tz2)))
			return {
				"eye": Vector3(ex2, eg2 + 11.5, ez2),
				"target": Vector3(tx2, tg2 + 8.5, tz2),
			}
		"amberheadwall":
			var ex3 := cx + 105.0
			var ez3 := cz + 138.0
			var eg3 := maxf(float(sampler.call("terrain_h", ex3, ez3)), float(sampler.call("water_h", ex3, ez3)))
			var tx3 := cx - 16.0
			var tz3 := cz - 155.0
			var tg3 := float(sampler.call("terrain_h", tx3, tz3))
			return {
				"eye": Vector3(ex3, eg3 + 14.5, ez3),
				"target": Vector3(tx3, tg3 + 32.0, tz3),
			}
		"terraces":
			var ex4 := cx + 36.0
			var ez4 := cz - 30.0
			var eg4 := maxf(float(sampler.call("terrain_h", ex4, ez4)), float(sampler.call("water_h", ex4, ez4)))
			var tx4 := cx - 42.0
			var tz4 := cz + 14.0
			var tg4 := maxf(float(sampler.call("terrain_h", tx4, tz4)), float(sampler.call("water_h", tx4, tz4)))
			return {
				"eye": Vector3(ex4, eg4 + 10.5, ez4),
				"target": Vector3(tx4, tg4 + 0.6, tz4),
			}
		"xanaduspill":
			var ex5 := cx - 72.0
			var ez5 := cz - 135.0
			var eg5 := maxf(float(sampler.call("terrain_h", ex5, ez5)), float(sampler.call("water_h", ex5, ez5)))
			var tx5 := cx + 8.0
			var tz5 := cz + 65.0
			var tg5 := maxf(float(sampler.call("terrain_h", tx5, tz5)), float(sampler.call("water_h", tx5, tz5)))
			return {
				"eye": Vector3(ex5, eg5 + 21.0, ez5),
				"target": Vector3(tx5, tg5 + 4.0, tz5),
			}
	return {}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	var out: Array = []
	if sampler == null:
		return out
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	if station_id == "prismbasin":
		var ex := -44.0
		var ez := 196.0
		var ey := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez))) + 4.2
		var ty := maxf(float(sampler.call("terrain_h", -95.4, 175.2)), float(sampler.call("water_h", -95.4, 175.2))) + 1.0
		out.append({
			"label": "Grand Prismatic Scalloped Bacterial Rim & Boil Cups",
			"eye": Vector3(ex, ey, ez),
			"target": Vector3(-95.4, ty, 175.2),
		})
	elif station_id == "ventgrove":
		var ex2 := cx + 18.0
		var ez2 := cz + 14.0
		var ey2 := float(sampler.call("terrain_h", ex2, ez2)) + 3.4
		var ty2 := float(sampler.call("terrain_h", cx + 42.0, cz + 38.0)) + 11.0
		out.append({
			"label": "Under the Cathedral Organ-Hearth Canopy & Fin-Owls",
			"eye": Vector3(ex2, ey2, ez2),
			"target": Vector3(cx + 42.0, ty2, cz + 38.0),
		})
		var st_y := float(sampler.call("terrain_h", 86.7, -70.5))
		out.append({
			"label": "[Fauna] Coal-Moss Hearth-Stalker & Tallow Fin-Mice",
			"eye": Vector3(82.8, st_y + 1.65, -66.6),
			"target": Vector3(86.7, st_y + 0.72, -70.5),
		})
		var ft_y := float(sampler.call("terrain_h", 37.0, 162.3))
		out.append({
			"label": "[Fauna] Caldera Frost-Trunker & Silver Hearth Spindles",
			"eye": Vector3(31.8, ft_y + 1.95, 167.2),
			"target": Vector3(37.0, ft_y + 0.95, 162.3),
		})
	elif station_id == "terraces":
		var ex4 := cx - 12.0
		var ez4 := cz - 14.0
		var ey4 := maxf(float(sampler.call("terrain_h", ex4, ez4)), float(sampler.call("water_h", ex4, ez4))) + 4.0
		var ty4 := maxf(float(sampler.call("terrain_h", cx - 42.0, cz + 10.0)), float(sampler.call("water_h", cx - 42.0, cz + 10.0))) + 0.8
		out.append({
			"label": "Mammoth Rimstone Dam Cascades & Sinter-Striders",
			"eye": Vector3(ex4, ey4, ez4),
			"target": Vector3(cx - 42.0, ty4, cz + 10.0),
		})
		var ss_y := maxf(float(sampler.call("terrain_h", -330.3, 607.5)), float(sampler.call("water_h", -330.3, 607.5)))
		out.append({
			"label": "[Fauna] Prismatic Sinter-Striders & Rimstone Gours",
			"eye": Vector3(-325.2, ss_y + 1.95, 612.2),
			"target": Vector3(-330.3, ss_y + 0.88, 607.5),
		})
	elif station_id == "amberheadwall":
		var ex3 := cx - 68.0
		var ez3 := cz + 32.0
		var ey3 := float(sampler.call("terrain_h", ex3, ez3)) + 5.5
		var ty3 := float(sampler.call("terrain_h", cx + 12.0, cz - 140.0)) + 24.0
		out.append({
			"label": "Cliff-Foot Plunge Pool & Ring-Fault Hearths",
			"eye": Vector3(ex3, ey3, ez3),
			"target": Vector3(cx + 12.0, ty3, cz - 140.0),
		})
	return out


# ==============================================================================
# 1. DRESS EXPORTED BUCKETS & ITEMS ONTO 1K PBR MATERIAL LIBRARY
# ==============================================================================

func _slot_for_label(nm: String) -> String:
	if nm.contains("obsidian"):
		return "obsidian"
	if nm.contains("tibasalt") or nm.contains("basalt"):
		return "tibasalt"
	if nm.contains("sulfide") or nm.contains("spire") or nm.contains("chimney"):
		return "sulfide"
	if nm.contains("sulfur") or nm.contains("lichen"):
		return "sulfurcrust"
	if nm.contains("bobby") or nm.contains("gsock") or nm.contains("gstalk") or nm.contains("dead") or nm.contains("sinter") or nm.contains("cone"):
		return "geyserite"
	if nm.contains("cfoot") or nm.contains("hfoot") or nm.contains("boilbowl") or nm.contains("chalice"):
		return "chalicecap"
	if nm.contains("cwax") or nm.contains("tallow") or nm.contains("shadecap") or nm.contains("puffball"):
		return "waxy"
	if nm.contains("cstalk") or nm.contains("cfan") or nm.contains("boillip") or nm.contains("shadestem") or nm.contains("hstalk") or nm.contains("hfan"):
		return "pleatskin"
	if nm.contains("cushion") or nm.contains("thyme") or nm.contains("moss") or nm.contains("clover") or nm.contains("willow") or nm.contains("yareta"):
		return "cushion"
	if nm.contains("terrace") or nm.contains("travertine"):
		return "jadeiron"
	return ""


func _bind_pbr_slot(sm: ShaderMaterial, slot: String, lib_dir: String) -> void:
	if slot == "" or sm.shader != KratorBiome.BARK:
		return
	var folder := ""
	var desat := 0.0
	var n_scale := 1.10
	var r_lift := 0.10
	match slot:
		"obsidian":
			folder = "stone.obsidian.pancake_flaked"; n_scale = 1.20; r_lift = 0.03
		"tibasalt":
			folder = "rock.basalt.titanium"; n_scale = 1.18; r_lift = 0.14
		"sulfide":
			folder = "rock.sulfide.chimney"; n_scale = 1.22; r_lift = 0.16
		"sulfurcrust":
			folder = "ground.sulfur.crust"; n_scale = 1.12; r_lift = 0.20
		"geyserite":
			folder = "stone.geyserite"; n_scale = 1.18; r_lift = 0.18
		"chalicecap":
			folder = "organic.chalicecap"; desat = 0.65; n_scale = 1.14; r_lift = 0.10
		"waxy":
			folder = "organic.tube.waxy"; desat = 1.15; n_scale = 0.95; r_lift = 0.05
			sm.set_shader_parameter("silk_back_k", 0.55)
		"pleatskin":
			folder = "organic.pleat.skin"; desat = 1.25; n_scale = 1.15; r_lift = 0.24
			sm.set_shader_parameter("mode", 0)
		"cushion":
			folder = "surface.cushion"; desat = 0.95; n_scale = 1.08; r_lift = 0.22
		"jadeiron":
			folder = "ground.travertine.jadeiron"; n_scale = 1.15; r_lift = 0.14
		_:
			return
	var at := _tex(lib_dir + folder + "/albedo.jpg", "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
		sm.set_shader_parameter("desat_gain", desat)
	var nt := _tex(lib_dir + folder + "/normal.jpg", "normal")
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", n_scale)
	var rt := _tex(lib_dir + folder + "/roughness.png", "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", r_lift)


func _dress_buckets(world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets == null:
		return
	for ch: Node in buckets.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
		var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + str(meta.get("label", "")) + " " + mi.name).to_lower()
		var orig_mat := mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
		if not (orig_mat is ShaderMaterial):
			continue
		var sm := (orig_mat as ShaderMaterial).duplicate() as ShaderMaterial
		sm.set_shader_parameter("srgb_vcol", false)
		if nm.contains("show") or nm.contains("spring") or nm.contains("water") or nm.contains("pool"):
			sm.set_shader_parameter("has_tex", false)
			sm.set_shader_parameter("has_normal", false)
			sm.set_shader_parameter("has_rough", false)
			sm.set_shader_parameter("rough_k", 0.06)
			mi.material_override = sm
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
			continue
		var slot := _slot_for_label(nm)
		if slot == "":
			slot = "geyserite"
		_bind_pbr_slot(sm, slot, lib_dir)
		mi.material_override = sm
		stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


static func _is_superseded_html_item(nm: String) -> bool:
	# Hide legacy `hearths/*` items (`hearths/hfan`, `hearths/hstalk`, `hearths/hember` black paper octagons, `hearths/htallow`)
	# AND low-poly HTML structural flora parts (`gh_cstalk`, `gh_cfan`, `gh_cwax` beige diamond blobs, `gh_boilbowl`, `gh_boillip`, `gh_shadecap`)
	# because `GhHearthFlora` replaces all of them with smooth 5-stage 1K PBR Godot meshes!
	for tok: String in [
		"hearths/h", ":hstalk", ":hfan", ":hfoot", ":hember", ":hcoal", ":hstoker", ":hfin", ":htallow",
		"/hstalk", "/hfan", "/hfoot", "/hember", "/hcoal", "/hstoker", "/hfin", "/htallow",
		"gh_cstalk", "gh_cfan", "gh_cfoot", "gh_cwax", "gh_boilbowl", "gh_boillip",
		"gh_shadestem", "gh_shadecap", "gh_gsock", "gh_gstalk",
	]:
		if nm.contains(tok):
			return true
	return false


func _dress_items(world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
	var items := world_root.get_node_or_null("Items")
	if items == null:
		return
	var mat_cache := {}
	for ch: Node in items.get_children():
		var mmi := ch as MultiMeshInstance3D
		if mmi == null or not mmi.visible or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var meta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
		var nm := (str(meta.get("id", "")) + " " + str(meta.get("name", "")) + " " + str(meta.get("label", "")) + " " + mmi.name).to_lower()
		if _is_superseded_html_item(nm):
			mmi.visible = false
			stats["items_hidden_legacy"] = int(stats["items_hidden_legacy"]) + 1
			continue
		var orig_mat := mmi.material_override
		if not (orig_mat is ShaderMaterial):
			continue
		var orig_sm := orig_mat as ShaderMaterial
		var slot := _slot_for_label(nm)
		var ckey := "%d|%s" % [orig_sm.get_instance_id(), slot]
		if not mat_cache.has(ckey):
			var dsm := orig_sm.duplicate() as ShaderMaterial
			dsm.set_shader_parameter("srgb_vcol", false)
			if slot != "" and dsm.shader == KratorBiome.BARK:
				_bind_pbr_slot(dsm, slot, lib_dir)
			elif dsm.shader == KratorBiome.FOLIAGE:
				dsm.set_shader_parameter("back_light", 0.52)
			mat_cache[ckey] = dsm
		mmi.material_override = mat_cache[ckey]
		stats["items_dressed"] = int(stats["items_dressed"]) + 1


# ==============================================================================
# 2. GRAND PRISMATIC SPRINGS, SCALLOPED OUTFLOW APRONS & MAMMOTH RIMSTONE DAMS
# ==============================================================================

func _make_spring_shader_mat(mode_i: int, lib_dir: String, core_c: Color, mid_c: Color, rim_c: Color) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = PrismaticSpringShader
	sm.set_shader_parameter("spring_mode", mode_i)
	sm.set_shader_parameter("core_col", Vector3(core_c.r, core_c.g, core_c.b))
	sm.set_shader_parameter("mid_col", Vector3(mid_c.r, mid_c.g, mid_c.b))
	sm.set_shader_parameter("rim_col", Vector3(rim_c.r, rim_c.g, rim_c.b))
	var ma := _tex(lib_dir + "ground.mat.thermal/albedo.jpg", "albedo")
	var mn := _tex(lib_dir + "ground.mat.thermal/normal.jpg", "normal")
	if ma != null:
		sm.set_shader_parameter("mat_albedo", ma)
		sm.set_shader_parameter("has_mat_tex", true)
	if mn != null:
		sm.set_shader_parameter("mat_normal", mn)
	var sa := _tex(lib_dir + "ground.geothermal.sinter_warm/albedo.jpg", "albedo")
	var sn := _tex(lib_dir + "ground.geothermal.sinter_warm/normal.jpg", "normal")
	if sa == null:
		sa = _tex(lib_dir + "stone.geyserite/albedo.jpg", "albedo")
		sn = _tex(lib_dir + "stone.geyserite/normal.jpg", "normal")
	if sa != null:
		sm.set_shader_parameter("sinter_albedo", sa)
		sm.set_shader_parameter("has_sinter_tex", true)
	if sn != null:
		sm.set_shader_parameter("sinter_normal", sn)
	return sm


static func _build_spring_disc_mesh(rad: float, rim_drop: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nr := 10
	var ns := 48
	for j in nr:
		var t0 := float(j) / float(nr)
		var t1 := float(j + 1) / float(nr)
		var r0 := rad * t0
		var r1 := rad * t1
		var y0 := -rim_drop * smoothstep(0.76, 1.0, t0)
		var y1 := -rim_drop * smoothstep(0.76, 1.0, t1)
		for i in ns:
			var a0 := float(i) / float(ns) * TAU
			var a1 := float(i + 1) / float(ns) * TAU
			var p00 := Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var p10 := Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var p01 := Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var p11 := Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			var uv00 := Vector2(0.5 + 0.5 * cos(a0) * t0, 0.5 + 0.5 * sin(a0) * t0)
			var uv10 := Vector2(0.5 + 0.5 * cos(a1) * t0, 0.5 + 0.5 * sin(a1) * t0)
			var uv01 := Vector2(0.5 + 0.5 * cos(a0) * t1, 0.5 + 0.5 * sin(a0) * t1)
			var uv11 := Vector2(0.5 + 0.5 * cos(a1) * t1, 0.5 + 0.5 * sin(a1) * t1)
			for tri_p: Array in [[p00, uv00], [p10, uv10], [p11, uv11], [p00, uv00], [p11, uv11], [p01, uv01]]:
				st.set_normal(Vector3.UP)
				st.set_uv(tri_p[1] as Vector2)
				st.add_vertex(tri_p[0] as Vector3)
	return st.commit()


## Terrain-conforming 3D scalloped geyserite & dendritic bacterial outflow apron skirt (`spring_mode == 3`).
## Conforms vertex-by-vertex to `sampler.terrain_h(wx, wz)` so it completely erases coarse white vertex-color diamonds!
static func _build_sinter_outflow_apron_mesh(sampler: RefCounted, cx: float, cz: float, water_y: float, r_in: float, r_out: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nr := 12
	var ns := 64
	var grid_p: Array = []
	var grid_n: Array = []
	for j in range(nr + 1):
		var u := float(j) / float(nr)
		var rr := lerpf(r_in, r_out, u)
		var row_p: Array = []
		var row_n: Array = []
		for i in range(ns + 1):
			var ang := float(i) / float(ns) * TAU
			var wx := cx + cos(ang) * rr
			var wz := cz + sin(ang) * rr
			var gy := float(sampler.call("terrain_h", wx, wz))
			var lip_y := lerpf(water_y - 0.03, gy + 0.075, smoothstep(0.0, 0.24, u))
			var wy := maxf(gy + 0.075, lip_y)
			row_p.append(Vector3(wx - cx, wy - water_y, wz - cz))
			row_n.append(sampler.call("terrain_normal", wx, wz, 2.0) as Vector3)
		grid_p.append(row_p)
		grid_n.append(row_n)

	for j in nr:
		var u0 := float(j) / float(nr)
		var u1 := float(j + 1) / float(nr)
		for i in ns:
			var v0 := float(i) / float(ns)
			var v1 := float(i + 1) / float(ns)
			var p00: Vector3 = grid_p[j][i]
			var p10: Vector3 = grid_p[j][i + 1]
			var p01: Vector3 = grid_p[j + 1][i]
			var p11: Vector3 = grid_p[j + 1][i + 1]
			var n00: Vector3 = grid_n[j][i]
			var n10: Vector3 = grid_n[j][i + 1]
			var n01: Vector3 = grid_n[j + 1][i]
			var n11: Vector3 = grid_n[j + 1][i + 1]
			for tri_v: Array in [
				[p00, n00, Vector2(u0, v0)], [p10, n10, Vector2(u0, v1)], [p11, n11, Vector2(u1, v1)],
				[p00, n00, Vector2(u0, v0)], [p11, n11, Vector2(u1, v1)], [p01, n01, Vector2(u1, v0)],
			]:
				st.set_normal(tri_v[1] as Vector3)
				st.set_uv(tri_v[2] as Vector2)
				st.add_vertex(tri_v[0] as Vector3)
	return st.commit()


## Extracts a polar radial boundary envelope from an exported terrace pool mesh and builds:
##   1. A 3D crenulated fluted Mammoth travertine rimstone dam wall (`ground.travertine.jadeiron`)
##   2. An animated white spilling geothermal cascade veil (`spring_mode == 4`) on the downslope lip!
func _build_terrace_rimstone_dam_and_veil(mi: MeshInstance3D, sampler: RefCounted, dam_mat: ShaderMaterial, veil_mat: ShaderMaterial, idx: int) -> Dictionary:
	if mi.mesh == null or mi.mesh.get_surface_count() == 0:
		return {}
	var arrays := mi.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if verts.size() < 6:
		return {}

	var xf := mi.global_transform
	var ctr := Vector3.ZERO
	var water_y := -1e9
	for v in verts:
		var wv := xf * v
		ctr += wv
		water_y = maxf(water_y, wv.y)
	ctr /= float(verts.size())

	var n_bins := 56
	var rads := PackedFloat32Array()
	rads.resize(n_bins)
	for b in n_bins:
		rads[b] = -1.0

	# Densely rasterize every triangle edge in world space so angular bins between sparse polygon corners never dip inward into sawtooth zig-zags!
	var idx_arr: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var tri_count := (idx_arr.size() / 3) if idx_arr.size() >= 3 else (verts.size() / 3)
	for ti in tri_count:
		var i0 := idx_arr[ti * 3] if idx_arr.size() >= 3 else (ti * 3)
		var i1 := idx_arr[ti * 3 + 1] if idx_arr.size() >= 3 else (ti * 3 + 1)
		var i2 := idx_arr[ti * 3 + 2] if idx_arr.size() >= 3 else (ti * 3 + 2)
		var tri_pts := [xf * verts[i0], xf * verts[i1], xf * verts[i2]]
		for ei in 3:
			var pa: Vector3 = tri_pts[ei]
			var pb: Vector3 = tri_pts[(ei + 1) % 3]
			for s_k in 13:
				var wv := pa.lerp(pb, float(s_k) / 12.0)
				var dx := wv.x - ctr.x
				var dz := wv.z - ctr.z
				var d := sqrt(dx * dx + dz * dz)
				var ang := fposmod(atan2(dz, dx), TAU)
				var bi := clampi(int(floor(ang / TAU * float(n_bins))), 0, n_bins - 1)
				if d > rads[bi]:
					rads[bi] = d

	# Fill any remaining unhit bin by circular interpolation between nearest valid angular neighbors
	var fallback_r := 3.0
	for b in n_bins:
		if rads[b] > fallback_r:
			fallback_r = rads[b]
	for b in n_bins:
		if rads[b] < 0.0:
			var prev_v := fallback_r
			var next_v := fallback_r
			var dp := 1
			var dn := 1
			for step_i in range(1, n_bins):
				var rb := rads[(b - step_i + n_bins) % n_bins]
				if rb > 0.0:
					prev_v = rb
					dp = step_i
					break
			for step_i in range(1, n_bins):
				var rf := rads[(b + step_i) % n_bins]
				if rf > 0.0:
					next_v = rf
					dn = step_i
					break
			rads[b] = lerpf(prev_v, next_v, float(dp) / float(dp + dn))

	# 3-pass circular smoothing so the crenulated Mammoth rimstone dam lip wraps the pool in a smooth organic curve
	var sm_rads := rads.duplicate()
	for _pass_i in 3:
		var nxt := PackedFloat32Array()
		nxt.resize(n_bins)
		for b in n_bins:
			var prev_r := sm_rads[(b + n_bins - 1) % n_bins]
			var next_r := sm_rads[(b + 1) % n_bins]
			nxt[b] = prev_r * 0.24 + sm_rads[b] * 0.52 + next_r * 0.24
		sm_rads = nxt

	var dam_b := GhHearthFlora._new_buf()
	var veil_st := SurfaceTool.new()
	veil_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_veil := false

	var c_lip := Color(0.97, 0.94, 0.86)
	var c_wall := Color(0.86, 0.78, 0.62)
	var c_foot := Color(0.68, 0.62, 0.48)

	var V: PackedVector3Array = dam_b["v"]
	var N: PackedVector3Array = dam_b["n"]
	var UV0: PackedVector2Array = dam_b["uv"]
	var UV2: PackedVector2Array = dam_b["uv2"]
	var C: PackedColorArray = dam_b["c"]

	# 4-ring cross-section around the terrace rim: inner submerged shelf -> raised mineral lip -> fluted outer face -> buried foot
	var n_rows := 4
	var base := V.size()
	var arc_u := 0.0
	var prev_lip := Vector3.ZERO

	for i in range(n_bins + 1):
		var bi := i % n_bins
		var ang := float(i) / float(n_bins) * TAU
		var dir2 := Vector2(cos(ang), sin(ang))
		var r_base := sm_rads[bi]
		var flute := 0.09 * sin(ang * 26.0 + float(idx) * 1.7) + 0.06 * cos(ang * 13.0)
		var wx_out := ctr.x + dir2.x * (r_base + 1.45)
		var wz_out := ctr.z + dir2.y * (r_base + 1.45)
		var gy_out := float(sampler.call("terrain_h", wx_out, wz_out))
		var drop := maxf(0.45, (water_y + 0.14) - (gy_out - 0.30))

		var p_in := Vector3(dir2.x * maxf(0.4, r_base - 0.55), -0.18, dir2.y * maxf(0.4, r_base - 0.55))
		var p_lip := Vector3(dir2.x * (r_base + 0.06 + flute * 0.4), 0.13 + 0.025 * sin(ang * 11.0), dir2.y * (r_base + 0.06 + flute * 0.4))
		var p_mid := Vector3(dir2.x * (r_base + 0.52 + flute), 0.02 - drop * 0.42, dir2.y * (r_base + 0.52 + flute))
		var p_ft := Vector3(dir2.x * (r_base + 1.35 + flute * 0.7), 0.14 - drop, dir2.y * (r_base + 1.35 + flute * 0.7))

		if i > 0:
			arc_u += p_lip.distance_to(prev_lip) * 0.35
		prev_lip = p_lip

		var n_out := Vector3(dir2.x, 0.32, dir2.y).normalized()
		var pts_r := [p_in, p_lip, p_mid, p_ft]
		var nrms_r := [Vector3(-dir2.x * 0.3, 0.95, -dir2.y * 0.3).normalized(), Vector3.UP, n_out, n_out]
		var cols_r := [c_lip, c_lip, c_wall, c_foot]
		var v_r := [0.0, 0.18, 0.58, 1.0]
		for r_i in n_rows:
			V.append(pts_r[r_i])
			N.append(nrms_r[r_i])
			UV0.append(Vector2(arc_u, v_r[r_i] * 0.85))
			UV2.append(Vector2.ZERO)
			C.append(cols_r[r_i])

		# Downslope cascading water veil wherever outer terrain drops below pool level!
		if i < n_bins and gy_out < water_y - 0.16:
			var bi_n := (i + 1) % n_bins
			var ang_n := float(i + 1) / float(n_bins) * TAU
			var dir_n := Vector2(cos(ang_n), sin(ang_n))
			var r_n := sm_rads[bi_n]
			var gy_n := float(sampler.call("terrain_h", ctr.x + dir_n.x * (r_n + 1.45), ctr.z + dir_n.y * (r_n + 1.45)))
			var drop_n := maxf(0.45, (water_y + 0.14) - (gy_n - 0.12))
			var drop_c := maxf(0.45, (water_y + 0.14) - (gy_out - 0.12))
			var v00 := Vector3(dir2.x * (r_base + 0.14), 0.11, dir2.y * (r_base + 0.14))
			var v10 := Vector3(dir_n.x * (r_n + 0.14), 0.11, dir_n.y * (r_n + 0.14))
			var v01 := Vector3(dir2.x * (r_base + 1.42), 0.14 - drop_c, dir2.y * (r_base + 1.42))
			var v11 := Vector3(dir_n.x * (r_n + 1.42), 0.14 - drop_n, dir_n.y * (r_n + 1.42))
			var vn := Vector3(dir2.x, 0.38, dir2.y).normalized()
			var u0 := float(i) * 0.45
			var u1 := float(i + 1) * 0.45
			for tv: Array in [
				[v00, Vector2(u0, 0.0)], [v10, Vector2(u1, 0.0)], [v11, Vector2(u1, 1.0)],
				[v00, Vector2(u0, 0.0)], [v11, Vector2(u1, 1.0)], [v01, Vector2(u0, 1.0)],
			]:
				veil_st.set_normal(vn)
				veil_st.set_uv(tv[1] as Vector2)
				veil_st.add_vertex(tv[0] as Vector3)
			has_veil = true

	for i in n_bins:
		var ang_m := (float(i) + 0.5) / float(n_bins) * TAU
		var out_dir := Vector3(cos(ang_m), 0.4, sin(ang_m)).normalized()
		for r_i in range(n_rows - 1):
			var a := base + i * n_rows + r_i
			var b := a + 1
			var c := base + (i + 1) * n_rows + r_i
			var d := c + 1
			GhHearthFlora._tri(dam_b, a, c, b, out_dir)
			GhHearthFlora._tri(dam_b, b, c, d, out_dir)

	var dam_mesh := GhHearthFlora._commit_mesh(dam_b, true)
	if dam_mesh != null:
		var d_mi := MeshInstance3D.new()
		d_mi.name = "RimstoneTravertineDam_%d" % idx
		d_mi.mesh = dam_mesh
		d_mi.position = Vector3(ctr.x, water_y, ctr.z)
		d_mi.material_override = dam_mat
		_gh_root.add_child(d_mi)

	if has_veil:
		var v_mesh := veil_st.commit()
		if v_mesh != null:
			var v_mi := MeshInstance3D.new()
			v_mi.name = "RimstoneCascadeVeil_%d" % idx
			v_mi.mesh = v_mesh
			v_mi.position = Vector3(ctr.x, water_y, ctr.z)
			v_mi.material_override = veil_mat
			v_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_gh_root.add_child(v_mi)

	var avg_r := 0.0
	for b in n_bins:
		avg_r += sm_rads[b]
	avg_r /= float(n_bins)
	return {"pos": Vector3(ctr.x, water_y, ctr.z), "r": avg_r, "kind": "terrace"}


func _spawn_sinter_apron(sampler: RefCounted, cx: float, cz: float, water_y: float, r_in: float, r_out: float, apron_mat: ShaderMaterial, tag: String, stats: Dictionary) -> void:
	var amesh := _build_sinter_outflow_apron_mesh(sampler, cx, cz, water_y, r_in, r_out)
	if amesh == null:
		return
	var ami := MeshInstance3D.new()
	ami.name = "ScallopedSinterApron_" + tag
	ami.mesh = amesh
	ami.position = Vector3(cx, water_y, cz)
	ami.material_override = apron_mat
	ami.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_gh_root.add_child(ami)
	stats["sinter_aprons"] = int(stats["sinter_aprons"]) + 1


static func _trim_long_waterfall_runout(mi: MeshInstance3D, max_runout_m: float) -> void:
	## Trims excessive horizontal runout ribbons on low-drop cataract `fall` meshes (e.g. `xanaduspill` `water:30..34`
	## whose `4.6 m` drops previously projected `88 m` flat ribbons straight across the centers of downstream pools!).
	if mi == null or not (mi.mesh is ArrayMesh) or (mi.mesh as ArrayMesh).get_surface_count() == 0:
		return
	var am := mi.mesh as ArrayMesh
	if am.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return
	var arr := am.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	if V.size() < 6:
		return
	var max_y := -1e9
	for v: Vector3 in V:
		if v.y > max_y:
			max_y = v.y
	var lip_sum := Vector2.ZERO
	var lip_cnt := 0.0
	for v2: Vector3 in V:
		if v2.y >= max_y - 0.85:
			lip_sum += Vector2(v2.x, v2.z)
			lip_cnt += 1.0
	if lip_cnt < 1.0:
		return
	var lip_xz := lip_sum / lip_cnt
	var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var n_tri := int(IDX.size() / 3) if not IDX.is_empty() else int(V.size() / 3)
	var kept_idx := PackedInt32Array()
	var trimmed_any := false
	for ti: int in n_tri:
		var i0 := IDX[ti * 3] if not IDX.is_empty() else (ti * 3)
		var i1 := IDX[ti * 3 + 1] if not IDX.is_empty() else (ti * 3 + 1)
		var i2 := IDX[ti * 3 + 2] if not IDX.is_empty() else (ti * 3 + 2)
		var c := (V[i0] + V[i1] + V[i2]) / 3.0
		if Vector2(c.x, c.z).distance_to(lip_xz) > max_runout_m:
			trimmed_any = true
			continue
		kept_idx.append(i0); kept_idx.append(i1); kept_idx.append(i2)
	if trimmed_any and kept_idx.size() >= 3:
		arr[Mesh.ARRAY_INDEX] = kept_idx
		var surf_mat := am.surface_get_material(0)
		var new_am := ArrayMesh.new()
		new_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		if surf_mat != null:
			new_am.surface_set_material(0, surf_mat)
		mi.mesh = new_am


func _dress_station_water_and_springs(station_id: String, world_root: Node3D, sampler: RefCounted, lib_dir: String, stats: Dictionary) -> Dictionary:
	var spring_sites: Array = []
	var terrace_sites: Array = []
	var bx: Vector4 = sampler.get("core_box")

	# High optical depth (`alpha = 0.985`) on open lake water so white CoreTerrain lakebed never creates a 480 m box seam against FarWater!
	var lake_col := Color(0.085, 0.40, 0.46, 0.985)
	if station_id == "xanaduspill":
		lake_col = Color(0.08, 0.48, 0.46, 0.985)
	elif station_id == "amberheadwall":
		lake_col = Color(0.11, 0.50, 0.56, 0.985)

	var host_p := get_parent()
	if host_p != null:
		var ft_root: Variant = host_p.get("far_terrain_root")
		if ft_root is Node3D:
			var fw_mi := (ft_root as Node3D).get_node_or_null("FarWater") as MeshInstance3D
			if fw_mi != null and fw_mi.material_override is StandardMaterial3D:
				var fw_mat := (fw_mi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
				fw_mat.albedo_color = lake_col
				fw_mat.roughness = 0.045
				fw_mat.metallic = 0.06
				fw_mi.material_override = fw_mat

	var prism_mat := _make_spring_shader_mat(0, lib_dir, Color(0.015, 0.12, 0.50), Color(0.03, 0.72, 0.82), Color(0.96, 0.36, 0.05))
	var pool_mat := _make_spring_shader_mat(1, lib_dir, Color(0.06, 0.44, 0.58), Color(0.24, 0.76, 0.78), Color(0.88, 0.82, 0.68))
	# World-space emerald-turquoise geothermal plunge-basin water for natural `KWater` polygons (`xanaduspill` `water:25..28` — `0` UV-disc bullseye rings!)
	var gorge_basin_mat := StandardMaterial3D.new()
	gorge_basin_mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	gorge_basin_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	gorge_basin_mat.albedo_color = Color(0.06, 0.44, 0.48, 1.0)
	gorge_basin_mat.roughness = 0.055
	gorge_basin_mat.metallic = 0.08
	var gb_nrm := _tex(lib_dir + "ground.mat.thermal/normal.jpg", "normal")
	if gb_nrm != null:
		gorge_basin_mat.normal_enabled = true
		gorge_basin_mat.normal_texture = gb_nrm
		gorge_basin_mat.normal_scale = 0.16
		gorge_basin_mat.uv1_triplanar = true
		gorge_basin_mat.uv1_world_triplanar = true
		gorge_basin_mat.uv1_scale = Vector3(0.18, 0.18, 0.18)
	var mud_mat := _make_spring_shader_mat(2, lib_dir, Color(0.26, 0.24, 0.20), Color(0.48, 0.42, 0.32), Color(0.76, 0.62, 0.14))
	var apron_mat := _make_spring_shader_mat(3, lib_dir, Color(0.015, 0.12, 0.50), Color(0.03, 0.72, 0.82), Color(0.96, 0.36, 0.05))
	var veil_mat := _make_spring_shader_mat(4, lib_dir, Color(0.20, 0.70, 0.76), Color(0.96, 0.98, 0.97), Color(0.96, 0.98, 0.97))

	var dam_mat := ShaderMaterial.new()
	dam_mat.shader = KratorBiome.BARK
	dam_mat.set_shader_parameter("srgb_vcol", false)
	_bind_pbr_slot(dam_mat, "jadeiron", lib_dir)

	var dam_idx := 0
	for w_path: String in ["Water", "PageFrame/Water"]:
		var wnode := world_root.get_node_or_null(w_path)
		if wnode == null:
			continue
		for ch: Node in wnode.get_children():
			var mi := ch as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var km: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var w_kind := str(km.get("kind", "")).to_lower()
			var nm := (str(km.get("name", "")) + " " + w_kind + " " + mi.name).to_lower()
			var bb := mi.global_transform * mi.mesh.get_aabb()
			var span := maxf(bb.size.x, bb.size.z)
			var ctr := bb.position + bb.size * 0.5
			if w_kind == "fall" or nm.contains("fall") or nm.contains("curtain") or nm.contains("cataract drop"):
				if station_id == "xanaduspill":
					_trim_long_waterfall_runout(mi, 15.5)
				continue
			var has_thermal := km.get("thermal") is Dictionary and not (km.get("thermal") as Dictionary).is_empty()
			var is_gorge_basin := (station_id == "xanaduspill" and not has_thermal and span > 45.0)
			if is_gorge_basin:
				# Stepped spillway cataract plunge basins (`water:25..28`): keep exact natural polygon inside earthen bank (`0` misaligned ring, `0` UV-disc bullseye!)
				mi.material_override = gorge_basin_mat
				mi.position.y += 0.12
				var w_top_g := bb.position.y + bb.size.y + 0.12
				_spawn_sinter_apron(sampler, ctr.x, ctr.z, w_top_g, span * 0.30, span * 0.72 + 10.0, apron_mat, "gb%d" % spring_sites.size(), stats)
				spring_sites.append({"pos": Vector3(ctr.x, w_top_g, ctr.z), "r": span * 0.48, "kind": "pool"})
				stats["springs_dressed"] = int(stats["springs_dressed"]) + 1
				continue
			if span > 2.5 and span < 120.0 and not nm.contains("hot lake"):
				var is_terrace := nm.contains("terrace") or station_id == "terraces"
				if not is_terrace and (has_thermal or nm.contains("prism") or nm.contains("spring") or nm.contains("funnel")):
					var th_d: Dictionary = km.get("thermal", {}) if has_thermal else {}
					var sx_p := float(th_d.get("x", ctr.x))
					var sz_p := float(th_d.get("z", ctr.z))
					var rad := float(th_d.get("r", minf(bb.size.x, bb.size.z) * 0.50))
					var water_y := bb.position.y + bb.size.y
					mi.visible = false
					var s_mi := MeshInstance3D.new()
					s_mi.name = "PrismaticSpringDisc_%d" % spring_sites.size()
					s_mi.mesh = _build_spring_disc_mesh(rad * 1.02, 0.02)
					s_mi.position = Vector3(sx_p, water_y + 0.08, sz_p)
					s_mi.material_override = prism_mat
					s_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					_gh_root.add_child(s_mi)
					_spawn_sinter_apron(sampler, sx_p, sz_p, water_y + 0.08, rad * 0.90, rad * 1.48 + 2.8, apron_mat, "sp%d" % spring_sites.size(), stats)
					spring_sites.append({"pos": Vector3(sx_p, water_y, sz_p), "r": rad, "kind": "prismatic"})
					stats["springs_dressed"] = int(stats["springs_dressed"]) + 1
				else:
					# Sculpt 3D fluted Mammoth travertine rimstone dam wall + spilling white cascade veil around each terrace pool!
					var mat_cur := mi.material_override if mi.material_override != null else (mi.mesh.surface_get_material(0) if mi.mesh.get_surface_count() > 0 else null)
					if mat_cur is StandardMaterial3D:
						var smat := (mat_cur as StandardMaterial3D).duplicate() as StandardMaterial3D
						smat.albedo_color = Color(0.14, 0.64, 0.70, 0.94)
						smat.roughness = 0.035
						smat.metallic = 0.05
						mi.material_override = smat
					var t_rec := _build_terrace_rimstone_dam_and_veil(mi, sampler, dam_mat, veil_mat, dam_idx)
					dam_idx += 1
					if not t_rec.is_empty():
						terrace_sites.append(t_rec)
						spring_sites.append(t_rec)
						stats["rimstone_dams"] = int(stats["rimstone_dams"]) + 1
					else:
						var fallback_t := {"pos": Vector3(ctr.x, bb.position.y + bb.size.y, ctr.z), "r": span * 0.45, "kind": "terrace"}
						terrace_sites.append(fallback_t)
						spring_sites.append(fallback_t)
					stats["springs_dressed"] = int(stats["springs_dressed"]) + 1
			else:
				var mat_open := mi.material_override if mi.material_override != null else (mi.mesh.surface_get_material(0) if mi.mesh.get_surface_count() > 0 else null)
				if mat_open is StandardMaterial3D:
					var lmat := (mat_open as StandardMaterial3D).duplicate() as StandardMaterial3D
					lmat.albedo_color = lake_col
					lmat.roughness = 0.045
					lmat.metallic = 0.06
					mi.material_override = lmat

	# Signature 76 m Grand Prismatic Spring (`[-95.4, 175.2]`) + wide terrain-conforming 3D scalloped geyserite & bacterial outflow shield (`r = 34..78 m`)!
	if station_id == "prismbasin":
		var gpx := -95.4
		var gpz := 175.2
		var gpy := maxf(float(sampler.call("terrain_h", gpx, gpz)), float(sampler.call("terrain_h", gpx + 38.0, gpz))) + 0.24
		var gp_mi := MeshInstance3D.new()
		gp_mi.name = "GrandPrismaticHeroSpring"
		gp_mi.mesh = _build_spring_disc_mesh(38.4, 0.08)
		gp_mi.position = Vector3(gpx, gpy, gpz)
		gp_mi.material_override = prism_mat
		gp_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_gh_root.add_child(gp_mi)
		_spawn_sinter_apron(sampler, gpx, gpz, gpy, 33.5, 78.0, apron_mat, "grand_prismatic", stats)
		spring_sites.insert(0, {"pos": Vector3(gpx, gpy, gpz), "r": 38.0, "kind": "prismatic"})
		stats["springs_dressed"] = int(stats["springs_dressed"]) + 1

	# Guarantee signature geothermal pools & mud-cauldrons with 3D wet sinter outflow aprons exist inside every station's core box!
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	if spring_sites.size() < 4 and station_id in ["ventgrove", "prismbasin", "amberheadwall", "xanaduspill"]:
		var synth_offsets := [
			[Vector2(-24.0, -18.0), 16.5, "prismatic"],
			[Vector2(48.0, -52.0), 8.5, "prismatic"],
			[Vector2(-62.0, 44.0), 6.5, "mud"],
		]
		if station_id == "prismbasin":
			synth_offsets = [
				[Vector2(-16.0, -10.0), 24.0, "prismatic"],
				[Vector2(54.0, -44.0), 10.5, "prismatic"],
				[Vector2(38.0, 52.0), 7.5, "pool"],
			]
		for so_v: Variant in synth_offsets:
			var so: Array = so_v
			var off2: Vector2 = so[0]
			var sx := cx + off2.x
			var sz := cz + off2.y
			var sy := float(sampler.call("terrain_h", sx, sz))
			var sw := float(sampler.call("water_h", sx, sz))
			if sw > sy + 0.3 or float(sampler.call("slope", sx, sz)) > 0.24:
				continue
			var sr := float(so[1])
			var skind := str(so[2])
			var d_mi := MeshInstance3D.new()
			d_mi.name = "CalderaHotPool_%d" % spring_sites.size()
			d_mi.mesh = _build_spring_disc_mesh(sr, 0.22)
			d_mi.position = Vector3(sx, sy + 0.14, sz)
			d_mi.material_override = mud_mat if skind == "mud" else (pool_mat if skind == "pool" else prism_mat)
			d_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_gh_root.add_child(d_mi)
			_spawn_sinter_apron(sampler, sx, sz, sy + 0.14, sr * 0.88, sr * 1.62 + 4.0, apron_mat, "pool%d" % spring_sites.size(), stats)
			spring_sites.append({"pos": Vector3(sx, sy + 0.14, sz), "r": sr, "kind": skind})
			stats["springs_dressed"] = int(stats["springs_dressed"]) + 1

	return {"springs": spring_sites, "terraces": terrace_sites}


static func _build_soft_steam_puff_texture() -> ImageTexture:
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y in sz:
		var vy := (float(y) + 0.5) / float(sz) * 2.0 - 1.0
		for x in sz:
			var vx := (float(x) + 0.5) / float(sz) * 2.0 - 1.0
			var r2 := vx * vx + vy * vy
			if r2 >= 1.0:
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, 0.0))
			else:
				var r := sqrt(r2)
				var n := 0.85 + 0.15 * sin(vx * 5.2 + vy * 3.8) * cos(vy * 4.6 - vx * 2.9)
				var a := pow(1.0 - r, 1.75) * 0.48 * n
				img.set_pixel(x, y, Color(0.98, 0.98, 1.0, clampf(a, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


func _spawn_steam_plume(pos: Vector3, radius: float, height: float, is_geyser_jet: bool) -> void:
	if DisplayServer.get_name() == "headless" or _steam_tex == null:
		return
	var is_broad := (not is_geyser_jet) and radius >= 14.0
	var gp := GPUParticles3D.new()
	gp.name = "GeyserEruptionPlume" if is_geyser_jet else ("GrandSpringSteamBank" if is_broad else "GeothermalSteamPlume")
	gp.position = pos
	gp.amount = 54 if is_geyser_jet else (42 if is_broad else 28)
	gp.lifetime = 4.0 if is_geyser_jet else (7.5 if is_broad else 5.8)
	gp.preprocess = 5.5
	gp.explosiveness = 0.0
	gp.randomness = 0.40
	gp.visibility_aabb = AABB(Vector3(-120.0, -12.0, -120.0), Vector3(240.0, height * 2.8 + 60.0, 240.0))
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = maxf(0.55, radius * (0.16 if is_geyser_jet else 0.46))
	pm.direction = Vector3(0.18, 1.0, 0.10).normalized()
	pm.spread = 7.5 if is_geyser_jet else (22.0 if is_broad else 16.0)
	pm.initial_velocity_min = (height * 0.45) if is_geyser_jet else (2.4 if is_broad else 1.9)
	pm.initial_velocity_max = (height * 0.65) if is_geyser_jet else (4.4 if is_broad else 3.4)
	pm.gravity = Vector3(0.48, -1.8 if is_geyser_jet else 0.36, 0.24)
	pm.damping_min = 0.22
	pm.damping_max = 0.62
	pm.scale_min = (1.4 if is_geyser_jet else maxf(2.0, radius * 0.26))
	pm.scale_max = (2.8 if is_geyser_jet else maxf(3.8, radius * 0.52))

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.18, 0.66, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 0.99, 0.97, 0.0),
		Color(0.99, 0.98, 0.97, 0.36 if is_geyser_jet else (0.16 if is_broad else 0.14)),
		Color(0.95, 0.96, 0.99, 0.18 if is_geyser_jet else (0.08 if is_broad else 0.07)),
		Color(0.93, 0.95, 0.98, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(3.8, 3.8) if is_geyser_jet else (Vector2(9.5, 9.5) if is_broad else Vector2(5.8, 5.8))
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	smat.billboard_keep_scale = true
	smat.vertex_color_use_as_albedo = true
	smat.albedo_texture = _steam_tex
	smat.roughness = 0.95
	smat.proximity_fade_enabled = true
	smat.proximity_fade_distance = 2.2
	qm.material = smat
	gp.draw_pass_1 = qm
	_gh_root.add_child(gp)


func _build_geothermal_features_and_steam(station_id: String, sampler: RefCounted, lib_dir: String, spring_sites: Array, terrace_sites: Array, stats: Dictionary) -> void:
	if _gh_root == null:
		return
	_gh_root.visible = true

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	# 1. Pre-warmed rising geothermal steam plumes over major hot springs & Mammoth rimstone terraces
	var max_plumes := 11
	var p_cnt := 0
	for sp_v: Variant in spring_sites:
		if p_cnt >= max_plumes:
			break
		var sp: Dictionary = sp_v
		var p: Vector3 = sp["pos"]
		var r := float(sp["r"])
		if r >= 3.8:
			_spawn_steam_plume(p + Vector3(0.0, 0.35, 0.0), minf(r, 24.0), 22.0 if r >= 16.0 else 16.0, false)
			p_cnt += 1
			stats["steam_plumes"] = int(stats["steam_plumes"]) + 1

	# 2. Sculpted 1K `stone.geyserite` active erupting geyser cone + crystalline `ground.sulfur.crust` fumarole mounds & fallen opalized logs!
	var geyser_off := Vector2(34.0, 22.0)
	if station_id == "ventgrove":
		geyser_off = Vector2(-38.0, 28.0)
	elif station_id == "amberheadwall":
		geyser_off = Vector2(26.0, -34.0)
	elif station_id == "xanaduspill":
		geyser_off = Vector2(-28.0, -14.0)

	var gey_mat := ShaderMaterial.new()
	gey_mat.shader = KratorBiome.BARK
	gey_mat.set_shader_parameter("srgb_vcol", false)
	_bind_pbr_slot(gey_mat, "geyserite", lib_dir)

	var sulf_mat := ShaderMaterial.new()
	sulf_mat.shader = KratorBiome.BARK
	sulf_mat.set_shader_parameter("srgb_vcol", false)
	_bind_pbr_slot(sulf_mat, "sulfurcrust", lib_dir)

	var gx := cx + geyser_off.x
	var gz := cz + geyser_off.y
	var gy := float(sampler.call("terrain_h", gx, gz))
	var gw := float(sampler.call("water_h", gx, gz))
	if gw <= gy - 0.1 and float(sampler.call("slope", gx, gz)) < 0.32:
		var cone_b := GhHearthFlora._new_buf()
		GhHearthFlora._add_lathe_shell(cone_b, Vector3.ZERO, Vector3.UP, [
			[5.4, -0.55, Color(0.86, 0.80, 0.68)],
			[3.6, 0.55, Color(0.92, 0.88, 0.78)],
			[2.1, 1.65, Color(0.96, 0.94, 0.88)],
			[1.15, 2.45, Color(0.98, 0.96, 0.90)],
			[0.72, 2.30, Color(0.76, 0.66, 0.44)],
		], 22, 9, 0.14, 1.0, 0.0, 2.4)
		var c_mesh := GhHearthFlora._commit_mesh(cone_b, true)
		var c_mi := MeshInstance3D.new()
		c_mi.name = "HeroGeyseriteCone"
		c_mi.mesh = c_mesh
		c_mi.position = Vector3(gx, gy, gz)
		c_mi.material_override = gey_mat
		_gh_root.add_child(c_mi)
		_spawn_steam_plume(Vector3(gx, gy + 2.35, gz), 1.4, 26.0, true)
		stats["steam_plumes"] = int(stats["steam_plumes"]) + 1

	# 3. 3D Crystalline Sulfur Fumarole Collars & Fallen Opalized Hearth-Pipe Logs on dry solfatara ground
	var detail_b_sulf := GhHearthFlora._new_buf()
	var detail_b_logs := GhHearthFlora._new_buf()
	var n_placed := 0
	for k in 28:
		if n_placed >= 12:
			break
		var ux := lerpf(bx.x + 36.0, bx.z - 36.0, SamplerScript.hash01(k, 3, 9811))
		var uz := lerpf(bx.y + 36.0, bx.w - 36.0, SamplerScript.hash01(k, 7, 9817))
		var uy := float(sampler.call("terrain_h", ux, uz))
		if float(sampler.call("water_h", ux, uz)) > uy - 0.15 or float(sampler.call("slope", ux, uz)) > 0.26:
			continue
		if _near_spring_throat(ux, uz, spring_sites, 2.5):
			continue
		var loc := Vector3(ux - cx, uy, uz - cz)
		if k % 2 == 0:
			var sr := lerpf(0.85, 1.65, SamplerScript.hash01(k, 11, 9829))
			GhHearthFlora._add_lathe_shell(detail_b_sulf, loc, Vector3.UP, [
				[sr * 1.25, -0.18, Color(0.76, 0.62, 0.24)],
				[sr * 0.85, 0.16, Color(0.94, 0.82, 0.22)],
				[sr * 0.42, 0.42, Color(0.98, 0.90, 0.30)],
				[sr * 0.22, 0.28, Color(0.42, 0.34, 0.14)],
			], 12, 6, 0.18, 1.0, float(k), 1.8)
		else:
			var la := SamplerScript.hash01(k, 13, 9833) * TAU
			var llen := lerpf(3.4, 6.2, SamplerScript.hash01(k, 17, 9839))
			var ldir := Vector3(cos(la), -0.05, sin(la)).normalized()
			var p0 := loc + Vector3(0.0, 0.22, 0.0)
			var p1 := p0 + ldir * (llen * 0.5) + Vector3(0.0, 0.04, 0.0)
			var p2 := p0 + ldir * llen
			GhHearthFlora._add_tube(detail_b_logs, [p0, p1, p2], [0.28, 0.23, 0.16],
				[Color(0.90, 0.84, 0.72), Color(0.96, 0.94, 0.88), Color(0.82, 0.78, 0.68)], 9, 1.8, 1.2, 0.0, 0.0, 0.0, 7, 0.05)
		n_placed += 1

	var smesh := GhHearthFlora._commit_mesh(detail_b_sulf, true)
	if smesh != null:
		var smi := MeshInstance3D.new()
		smi.name = "SulfurFumaroleMounds"
		smi.mesh = smesh
		smi.position = Vector3(cx, 0.0, cz)
		smi.material_override = sulf_mat
		_gh_root.add_child(smi)
	var lmesh := GhHearthFlora._commit_mesh(detail_b_logs, true)
	if lmesh != null:
		var lmi := MeshInstance3D.new()
		lmi.name = "FallenOpalizedHearthLogs"
		lmi.mesh = lmesh
		lmi.position = Vector3(cx, 0.0, cz)
		lmi.material_override = gey_mat
		_gh_root.add_child(lmi)


# ==============================================================================
# 3. 5-STAGE CLIMAX HEARTH, ORGAN-HEARTH, BOBBY-SOCK & BOIL-CUP POPULATION
# ==============================================================================

static func _append_plant(proto_xf: Dictionary, pkey: String, wx: float, wy: float, wz: float,
		snrm: Vector3, tilt_k: float, yaw: float, sxz: float, sy: float, sink: float) -> void:
	if pkey == "":
		return
	var up_v := Vector3(snrm.x * tilt_k, 1.0, snrm.z * tilt_k).normalized()
	var fwd_h := Vector3(sin(yaw), 0.0, cos(yaw))
	var right_v := up_v.cross(fwd_h)
	right_v = Vector3.RIGHT if right_v.length_squared() < 1e-6 else right_v.normalized()
	var fwd_v := right_v.cross(up_v).normalized()
	var basis := Basis(right_v * sxz, up_v * sy, fwd_v * sxz)
	if not proto_xf.has(pkey):
		proto_xf[pkey] = []
	(proto_xf[pkey] as Array).append(Transform3D(basis, Vector3(wx, wy - sink, wz)))


static func _near_spring_throat(wx: float, wz: float, spring_sites: Array, margin: float) -> bool:
	for sp_v: Variant in spring_sites:
		var sp: Dictionary = sp_v
		var p: Vector3 = sp["pos"]
		var r := float(sp["r"])
		if Vector2(wx - p.x, wz - p.z).length() < r + margin:
			return true
	return false


func _populate_hearth_flora(station_id: String, sampler: RefCounted, spring_sites: Array, stats: Dictionary) -> Array:
	var hearth_anchors: Array = []
	if _gh_root == null or _flora_protos.is_empty():
		return hearth_anchors
	_gh_root.visible = true

	var bx: Vector4 = sampler.get("core_box")
	var ctr := Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
	var proto_xf: Dictionary = {}
	var stg_tally := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0}

	# A. 5-Stage Boil-Cup Reef Chalices & Solfatara Brimstone-Lilies around hot springs & rimstone terrace basins!
	for si in spring_sites.size():
		var sp: Dictionary = spring_sites[si]
		var sp_p: Vector3 = sp["pos"]
		var sp_r := float(sp["r"])
		var skind := str(sp["kind"])
		var n_cups := clampi(int(round(sp_r * (0.55 if skind == "terrace" else 0.85))), 4, 18)
		for ci in n_cups:
			var u0 := SamplerScript.hash01(si * 53 + ci, 17, 9101)
			if u0 > 0.62:
				continue
			var ang := float(ci) / float(n_cups) * TAU + (SamplerScript.hash01(si, ci, 9109) - 0.5) * 0.22
			var rr := sp_r * lerpf(0.99, 1.14, SamplerScript.hash01(si, ci, 9127))
			var bx_c := sp_p.x + cos(ang) * rr
			var bz_c := sp_p.z + sin(ang) * rr
			var by_c := maxf(sp_p.y - 0.04, float(sampler.call("terrain_h", bx_c, bz_c)))
			var stg_i := clampi(int(floor(SamplerScript.hash01(si + ci, ci, 9133) * 5.0)), 0, 4)
			var stg_n: String = GhHearthFlora.STAGES[stg_i]
			var bkey := GhHearthFlora.pick_stage_key(_flora_by_species, "boil_cup", stg_n, true, u0)
			var bsc := lerpf(0.76, 1.08, SamplerScript.hash01(si, ci, 9151))
			_append_plant(proto_xf, bkey, bx_c, by_c, bz_c, Vector3.UP, 0.08, ang + PI, bsc, bsc, 0.03)
			stats["hearth_trees"] = int(stats["hearth_trees"]) + 1
			stg_tally[stg_n] = int(stg_tally[stg_n]) + 1

			if skind != "terrace" and ci % 2 == 0:
				var lx := sp_p.x + cos(ang + 0.14) * (sp_r * lerpf(1.24, 1.68, u0))
				var lz := sp_p.z + sin(ang + 0.14) * (sp_r * lerpf(1.24, 1.68, u0))
				var ly := float(sampler.call("terrain_h", lx, lz))
				if float(sampler.call("water_h", lx, lz)) <= ly - 0.06:
					var lkey := GhHearthFlora.pick_stage_key(_flora_by_species, "gh_brimstone_lily", "", true, u0)
					_append_plant(proto_xf, lkey, lx, ly, lz, sampler.call("terrain_normal", lx, lz, 1.5), 0.22, ang, bsc, bsc, 0.03)
					stats["hearth_clusters"] = int(stats["hearth_clusters"]) + 1

	# B. 5-Stage Climax Caldera Hearths, Multi-Pipe Cathedral Organ-Hearths & Bobby-Sock Ghost Rings
	var tree_step := 15.5
	var tree_prob := 0.56
	var rad := 360.0
	var max_sl := 0.28
	var max_elev_above_floor := 22.0
	var is_climax_forest := false
	var floor_y := float(sampler.call("terrain_h", ctr.x, ctr.y))

	match station_id:
		"prismbasin":
			tree_step = 19.5; tree_prob = 0.46; rad = 370.0; max_sl = 0.26; max_elev_above_floor = 16.0
		"ventgrove":
			tree_step = 13.5; tree_prob = 0.68; rad = 390.0; max_sl = 0.32; max_elev_above_floor = 26.0; is_climax_forest = true
		"amberheadwall":
			tree_step = 15.5; tree_prob = 0.58; rad = 350.0; max_sl = 0.26; max_elev_above_floor = 18.0
		"terraces":
			tree_step = 20.5; tree_prob = 0.44; rad = 350.0; max_sl = 0.26; max_elev_above_floor = 16.0
		"xanaduspill":
			tree_step = 15.5; tree_prob = 0.58; rad = 350.0; max_sl = 0.26; max_elev_above_floor = 19.0

	var i0 := int(floor((ctr.x - rad) / tree_step))
	var i1 := int(ceil((ctr.x + rad) / tree_step))
	var j0 := int(floor((ctr.y - rad) / tree_step))
	var j1 := int(ceil((ctr.y + rad) / tree_step))

	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 9203) - 0.5) * 0.82) * tree_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 9221) - 0.5) * 0.82) * tree_step
			var d_ctr := Vector2(wx - ctr.x, wz - ctr.y).length()
			if d_ctr > rad:
				continue
			if station_id == "prismbasin" and (d_ctr < 68.0 or Vector2(wx + 95.0, wz - 175.0).length() < 92.0):
				continue
			if station_id == "terraces" and d_ctr < 84.0:
				continue
			if _near_spring_throat(wx, wz, spring_sites, 6.5):
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			if gh > floor_y + max_elev_above_floor:
				continue
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.25:
				continue
			var sl := float(sampler.call("slope", wx, wz))
			if sl > max_sl:
				continue

			var fiss_n := SamplerScript.vnoise2(wx * 0.018 + 2.4, wz * 0.018 - 1.7, 9239)
			if not is_climax_forest and fiss_n < 0.34:
				continue
			if SamplerScript.hash01(i, j, 9257) > tree_prob * (0.52 + 0.78 * fiss_n):
				continue

			var u_sp := SamplerScript.hash01(i, j, 9277)
			var sp_name := "caldera_hearth"
			if fiss_n < 0.41 and u_sp < 0.52:
				sp_name = "bobbysock_ghost"
			elif (is_climax_forest and u_sp < 0.52) or (fiss_n > 0.62 and u_sp < 0.44):
				sp_name = "cathedral_siphon"

			var r_stg := SamplerScript.hash01(i, j, 9293)
			var stg_name := "mature"
			if is_climax_forest:
				stg_name = "seedling" if r_stg < 0.08 else ("sapling" if r_stg < 0.19 else ("juvenile" if r_stg < 0.36 else ("mature" if r_stg < 0.70 else "veteran")))
			else:
				stg_name = "seedling" if r_stg < 0.13 else ("sapling" if r_stg < 0.29 else ("juvenile" if r_stg < 0.50 else ("mature" if r_stg < 0.80 else "veteran")))

			var is_near := d_ctr <= 135.0
			var pkey := GhHearthFlora.pick_stage_key(_flora_by_species, sp_name, stg_name, is_near, SamplerScript.hash01(i, j, 9311))
			var sc := lerpf(0.88, 1.18, SamplerScript.hash01(i, j, 9323))
			var yaw := SamplerScript.hash01(i, j, 9341) * TAU
			var snrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.0)
			var sink := 0.03 if stg_name == "seedling" else (0.05 if stg_name == "sapling" else 0.10)
			_append_plant(proto_xf, pkey, wx, gh, wz, snrm, 0.14, yaw, sc, sc, sink)
			stats["hearth_trees"] = int(stats["hearth_trees"]) + 1
			stg_tally[stg_name] = int(stg_tally[stg_name]) + 1

			if sp_name != "bobbysock_ghost" and stg_name in ["mature", "veteran"] and d_ctr <= 170.0 and hearth_anchors.size() < 24:
				var tr_h := 16.5 if stg_name == "veteran" else 12.0
				var tr_r := (1.15 if sp_name == "cathedral_siphon" else 0.62) * sc
				hearth_anchors.append({"pos": Vector3(wx, gh, wz), "r": tr_r, "h": tr_h * sc, "species": sp_name})

			if sp_name != "bobbysock_ghost" and stg_name in ["mature", "veteran"] and d_ctr <= 210.0:
				var n_kids := 2 if (stg_name == "veteran" and SamplerScript.hash01(i, j, 9371) < 0.55) else 1
				for ki in n_kids:
					var kaz := SamplerScript.hash01(i * 3 + ki, j * 5 + 1, 9391) * TAU
					var kd := lerpf(3.2, 6.8, SamplerScript.hash01(i * 3 + ki, j * 5 + 2, 9397))
					var kx := wx + cos(kaz) * kd
					var kz := wz + sin(kaz) * kd
					var kgh := float(sampler.call("terrain_h", kx, kz))
					if float(sampler.call("water_h", kx, kz)) > kgh - 0.18 or float(sampler.call("slope", kx, kz)) > max_sl + 0.05:
						continue
					if _near_spring_throat(kx, kz, spring_sites, 4.0):
						continue
					var k_stg := "seedling" if SamplerScript.hash01(i + ki, j, 9413) < 0.56 else "sapling"
					var k_key := GhHearthFlora.pick_stage_key(_flora_by_species, sp_name, k_stg, is_near, 0.25)
					var k_sc := sc * lerpf(0.86, 1.10, SamplerScript.hash01(i + ki * 7, j, 9421))
					_append_plant(proto_xf, k_key, kx, kgh, kz, sampler.call("terrain_normal", kx, kz, 1.5),
						0.18, SamplerScript.hash01(i, j + ki * 9, 9433) * TAU, k_sc, k_sc, 0.03 if k_stg == "seedling" else 0.05)
					stats["hearth_trees"] = int(stats["hearth_trees"]) + 1
					stg_tally[k_stg] = int(stg_tally[k_stg]) + 1

				if SamplerScript.hash01(i, j, 9461) < 0.68:
					var saz := yaw + 0.85
					var sx_c := wx + cos(saz) * 2.4
					var sz_c := wz + sin(saz) * 2.4
					var sy_c := float(sampler.call("terrain_h", sx_c, sz_c))
					if float(sampler.call("water_h", sx_c, sz_c)) <= sy_c - 0.12:
						var skey := GhHearthFlora.pick_stage_key(_flora_by_species, "gh_shadecap", "", true, u_sp)
						_append_plant(proto_xf, skey, sx_c, sy_c, sz_c, snrm, 0.22, saz, sc, sc, 0.04)
						stats["hearth_clusters"] = int(stats["hearth_clusters"]) + 1

	# C. High-Caldera Silica-Cushion & Brimstone-Lily Floor Clusters
	var ug_step := 10.5
	var urad := 260.0
	var ui0 := int(floor((ctr.x - urad) / ug_step))
	var ui1 := int(ceil((ctr.x + urad) / ug_step))
	var uj0 := int(floor((ctr.y - urad) / ug_step))
	var uj1 := int(ceil((ctr.y + urad) / ug_step))
	for j in range(uj0, uj1 + 1):
		for i in range(ui0, ui1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 9511) - 0.5) * 0.86) * ug_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 9521) - 0.5) * 0.86) * ug_step
			if Vector2(wx - ctr.x, wz - ctr.y).length() > urad:
				continue
			if _near_spring_throat(wx, wz, spring_sites, 2.2):
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			if gh > floor_y + max_elev_above_floor + 4.0:
				continue
			if float(sampler.call("water_h", wx, wz)) > gh - 0.10:
				continue
			var sl := float(sampler.call("slope", wx, wz))
			if sl > 0.34:
				continue
			var pn := SamplerScript.vnoise2(wx * 0.036, wz * 0.036, 9539)
			if SamplerScript.hash01(i, j, 9547) > 0.54 * smoothstep(0.26, 0.80, pn):
				continue
			var near_hot := _near_spring_throat(wx, wz, spring_sites, 24.0)
			var u_c := SamplerScript.hash01(i, j, 9587)
			var cname := "gh_brimstone_lily" if near_hot else ("gh_shadecap" if (pn > 0.66 and u_c < 0.30) else "gh_caldera_cushion")
			var ckey := GhHearthFlora.pick_stage_key(_flora_by_species, cname, "", true, u_c)
			var csc := lerpf(0.68, 1.26, SamplerScript.hash01(i, j, 9601))
			_append_plant(proto_xf, ckey, wx, gh, wz, sampler.call("terrain_normal", wx, wz, 1.5), 0.28, u_c * TAU, csc, csc, 0.04)
			stats["hearth_clusters"] = int(stats["hearth_clusters"]) + 1

	stats["stages"] = stg_tally

	for pkey: String in proto_xf.keys():
		var xfs: Array = proto_xf[pkey]
		var cnt := xfs.size()
		if cnt <= 0 or not _flora_protos.has(pkey):
			continue
		var pr: Dictionary = _flora_protos[pkey]
		var is_tree := pkey.begins_with("0|")
		var is_young := pkey.contains("|s0|") or pkey.contains("|s1|")
		var is_hero_lod := pkey.ends_with("|h")
		var vis_end := (240.0 if is_young else 620.0) if is_tree else 260.0
		var c_origin := Vector3.ZERO
		for xf_v: Variant in xfs:
			c_origin += (xf_v as Transform3D).origin
		c_origin /= float(cnt)
		var pi := 0
		for pt_v: Variant in (pr.get("parts", []) as Array):
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var mat := pt.get("material") as Material
			if mesh == null or mat == null:
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = false
			mm.use_custom_data = false
			mm.mesh = mesh
			mm.instance_count = cnt
			for idx_i in cnt:
				var lxf: Transform3D = xfs[idx_i]
				lxf.origin -= c_origin
				mm.set_instance_transform(idx_i, lxf)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_p%d" % [pkey.replace("|", "_"), pi]
			mmi.position = c_origin
			mmi.multimesh = mm
			mmi.material_override = mat
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if (is_tree and not is_young and is_hero_lod and pi <= 2) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = vis_end
			_gh_root.add_child(mmi)
			pi += 1

	return hearth_anchors
