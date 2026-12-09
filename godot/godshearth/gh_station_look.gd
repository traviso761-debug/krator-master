extends Node3D
## GOD'S HEARTH ALIEN-YELLOWSTONE CLIMAX CALDERA PASS (`godot/godshearth/gh_station_look.gd`).
## Brings 1K PBR material restoration, Grand Prismatic convective boiling springs (`gh_prismatic_spring.gdshader`),
## sculpted geyserite sinter cones & pre-warmed rising geothermal steam plumes, Pele's-Amber / obsidian-pancake /
## sulfide-chimney geological dressing, and all 5 architectural growth stages (`seedling`, `sapling`, `juvenile`,
## `mature`, `veteran`) + parent-offspring dispersal halos (`GhHearthFlora`) across all 5 walkable God's Hearth
## stations in `res://biome_testbed.tscn`:
##   - `prismbasin`    (Grand Prismatic Spring & Hot Lake, +3,642 m — default station)
##   - `ventgrove`     (Climax Cathedral Hearth Forest & Solfatara, +3,740 m)
##   - `amberheadwall` (Pele's-Amber Ring-Fault Headwall & Plunge Pools, +4,120 m)
##   - `terraces`      (Mammoth Sinter & Jade-Iron Rimstone Terraces, +3,648 m)
##   - `xanaduspill`   (Spillway Breach Gorge & Mud-Cauldron Cataract, +3,380 m)

const GhHearthFlora := preload("res://godshearth/gh_hearth_flora.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const PrismaticSpringShader := preload("res://shaders/gh_prismatic_spring.gdshader")

var _tex_cache := {}
var _flora_ready := false
var _flora_protos := {}
var _flora_by_species := {}
var _gh_root: Node3D = null
var _steam_tex: ImageTexture = null
var last_stats := {}


func _ready() -> void:
	_gh_root = Node3D.new()
	_gh_root.name = "GodsHearthClimaxPass"
	add_child(_gh_root)


func clear_pass() -> void:
	if _gh_root != null:
		for ch: Node in _gh_root.get_children():
			_gh_root.remove_child(ch)
			ch.queue_free()
		_gh_root.visible = false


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
	if not _flora_ready:
		_flora_ready = true
		GhHearthFlora.build_prototypes(_flora_protos, _flora_by_species)
		GhHearthFlora.dress_materials(_flora_protos, _repo_root(), _tex_cache, 0.45)
	if _steam_tex == null:
		_steam_tex = _build_soft_steam_puff_texture()


## Main entry point called by `biome_testbed.gd` when `current_biome_id == "godshearth"`.
func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, _cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()

	var repo := _repo_root()
	var lib_dir := repo + "/core/materials/library/"
	var stats := {
		"station": station_id,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"springs_dressed": 0,
		"steam_plumes": 0,
		"hearth_trees": 0,
		"hearth_clusters": 0,
	}

	_dress_buckets(world_root, lib_dir, stats)
	_dress_items(world_root, lib_dir, stats)
	var spring_sites := _dress_station_water_and_springs(station_id, world_root, sampler, lib_dir, stats)
	_build_geothermal_features_and_steam(station_id, sampler, lib_dir, spring_sites, stats)
	_populate_hearth_flora(station_id, sampler, spring_sites, stats)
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
			# Frame the 72 m Grand Prismatic Spring ([-95.4, 175.2]) dead-center with Boil Cups, bacterial streamers, and the steaming turquoise hot lake beyond!
			var ex := -16.0
			var ez := 248.0
			var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
			var tg := maxf(float(sampler.call("terrain_h", -112.0, 164.0)), float(sampler.call("water_h", -112.0, 164.0)))
			return {
				"eye": Vector3(ex, eg + 34.0, ez),
				"target": Vector3(-112.0, tg + 1.0, 164.0),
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
			var ex4 := cx + 38.0
			var ez4 := cz - 32.0
			var eg4 := maxf(float(sampler.call("terrain_h", ex4, ez4)), float(sampler.call("water_h", ex4, ez4)))
			var tx4 := cx - 44.0
			var tz4 := cz + 16.0
			var tg4 := maxf(float(sampler.call("terrain_h", tx4, tz4)), float(sampler.call("water_h", tx4, tz4)))
			return {
				"eye": Vector3(ex4, eg4 + 12.0, ez4),
				"target": Vector3(tx4, tg4 + 0.8, tz4),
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
		var ex := cx + 44.0
		var ez := cz + 40.0
		var ey := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez))) + 4.2
		var ty := maxf(float(sampler.call("terrain_h", cx - 10.0, cz - 8.0)), float(sampler.call("water_h", cx - 10.0, cz - 8.0))) + 1.2
		out.append({
			"label": "Grand Prismatic Bacterial Rim & Boil Cups",
			"eye": Vector3(ex, ey, ez),
			"target": Vector3(cx - 10.0, ty, cz - 8.0),
		})
	elif station_id == "ventgrove":
		var ex2 := cx + 18.0
		var ez2 := cz + 14.0
		var ey2 := float(sampler.call("terrain_h", ex2, ez2)) + 3.4
		var ty2 := float(sampler.call("terrain_h", cx + 42.0, cz + 38.0)) + 11.0
		out.append({
			"label": "Under the Cathedral Organ-Hearth Canopy",
			"eye": Vector3(ex2, ey2, ez2),
			"target": Vector3(cx + 42.0, ty2, cz + 38.0),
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
			folder = "organic.pleat.skin"; desat = 1.35; n_scale = 1.15; r_lift = 0.06
			sm.set_shader_parameter("mode", 1)
			sm.set_shader_parameter("irid_a", Vector3(0.90, 1.08, 1.04))
			sm.set_shader_parameter("irid_b", Vector3(1.18, 0.92, 0.78))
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
		# Never stamp pebbly geyserite rock normals onto exported `geyser/show` spring-water surfaces!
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
		# Hide legacy black-stick / white-garlic Q-tip items (`hstalk`, `hfan`, `hfoot`) and flat black decal discs (`hember`, `hcoal`)
		if nm.contains(":hstalk") or nm.contains(":hfan") or nm.contains(":hfoot") or nm.contains(":hember") or nm.contains(":hcoal") or nm.ends_with(" hstalk") or nm.ends_with(" hfan"):
			mmi.visible = false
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
# 2. GRAND PRISMATIC SPRINGS, RIMSTONE POOLS, MUD CAULDRONS & STEAM PLUMES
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
	return sm


static func _build_spring_disc_mesh(rad: float, rim_drop: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nr := 8
	var ns := 40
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


func _dress_station_water_and_springs(station_id: String, world_root: Node3D, sampler: RefCounted, lib_dir: String, stats: Dictionary) -> Array:
	var spring_sites: Array = []
	var bx: Vector4 = sampler.get("core_box")
	var lake_col := Color(0.14, 0.45, 0.50, 0.88)
	if station_id == "xanaduspill":
		lake_col = Color(0.10, 0.54, 0.50, 0.88)
	elif station_id == "amberheadwall":
		lake_col = Color(0.16, 0.56, 0.62, 0.88)

	# Unify FarWater with core Water so open hot-lake horizons have zero 480 m tile tint seam
	var host_p := get_parent()
	if host_p != null:
		var ft_root: Variant = host_p.get("far_terrain_root")
		if ft_root is Node3D:
			var fw_mi := (ft_root as Node3D).get_node_or_null("FarWater") as MeshInstance3D
			if fw_mi != null and fw_mi.material_override is StandardMaterial3D:
				var fw_mat := (fw_mi.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
				fw_mat.albedo_color = lake_col
				fw_mat.roughness = 0.05
				fw_mi.material_override = fw_mat

	var prism_mat := _make_spring_shader_mat(0, lib_dir, Color(0.015, 0.12, 0.50), Color(0.03, 0.72, 0.82), Color(0.96, 0.36, 0.05))
	var pool_mat := _make_spring_shader_mat(1, lib_dir, Color(0.06, 0.44, 0.58), Color(0.24, 0.76, 0.78), Color(0.88, 0.82, 0.68))

	for w_path: String in ["Water", "PageFrame/Water"]:
		var wnode := world_root.get_node_or_null(w_path)
		if wnode == null:
			continue
		for ch: Node in wnode.get_children():
			var mi := ch as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var km: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var nm := (str(km.get("name", "")) + " " + str(km.get("kind", "")) + " " + mi.name).to_lower()
			var bb := mi.global_transform * mi.mesh.get_aabb()
			var span := maxf(bb.size.x, bb.size.z)
			var ctr := bb.position + bb.size * 0.5
			if nm.contains("fall") or nm.contains("curtain"):
				continue
			# Bounded circular/polygonal springs & terrace pools inside core box
			if span > 2.5 and span < 120.0 and not nm.contains("hot lake"):
				var is_terrace := nm.contains("terrace") or station_id == "terraces"
				if not is_terrace and (nm.contains("prism") or nm.contains("spring") or nm.contains("cauldron") or nm.contains("funnel") or span > 22.0):
					# Replace flat exported spring mesh (`mi.visible = false`) with radial UV Grand Prismatic boiling disc (zero Z-fighting!)
					var rad := minf(bb.size.x, bb.size.z) * 0.50
					var water_y := bb.position.y + bb.size.y
					mi.visible = false
					var s_mi := MeshInstance3D.new()
					s_mi.name = "PrismaticSpringDisc_%d" % spring_sites.size()
					s_mi.mesh = _build_spring_disc_mesh(rad * 1.04, 0.02)
					s_mi.position = Vector3(ctr.x, water_y + 0.06, ctr.z)
					s_mi.material_override = prism_mat
					s_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					_gh_root.add_child(s_mi)
					spring_sites.append({"pos": Vector3(ctr.x, water_y, ctr.z), "r": rad, "kind": "prismatic"})
					stats["springs_dressed"] = int(stats["springs_dressed"]) + 1
				else:
					var mat_cur := mi.material_override if mi.material_override != null else (mi.mesh.surface_get_material(0) if mi.mesh.get_surface_count() > 0 else null)
					if mat_cur is StandardMaterial3D:
						var smat := (mat_cur as StandardMaterial3D).duplicate() as StandardMaterial3D
						smat.albedo_color = Color(0.16, 0.62, 0.68, 0.88)
						smat.roughness = 0.04
						mi.material_override = smat
					spring_sites.append({"pos": Vector3(ctr.x, bb.position.y + bb.size.y, ctr.z), "r": span * 0.45, "kind": "terrace"})
					stats["springs_dressed"] = int(stats["springs_dressed"]) + 1
			else:
				var mat_open := mi.material_override if mi.material_override != null else (mi.mesh.surface_get_material(0) if mi.mesh.get_surface_count() > 0 else null)
				if mat_open is StandardMaterial3D:
					var lmat := (mat_open as StandardMaterial3D).duplicate() as StandardMaterial3D
					lmat.albedo_color = lake_col
					lmat.roughness = 0.05
					mi.material_override = lmat

	# Anchor the signature 72 m Grand Prismatic Spring (`[-95.4, 175.2], r = 37.5 m`) in `prismbasin` directly onto `gh_prismatic_spring.gdshader`!
	if station_id == "prismbasin":
		var gpx := -95.4
		var gpz := 175.2
		var gpy := maxf(float(sampler.call("terrain_h", gpx, gpz)), float(sampler.call("terrain_h", gpx + 38.0, gpz))) + 0.22
		var gp_mi := MeshInstance3D.new()
		gp_mi.name = "GrandPrismaticHeroSpring"
		gp_mi.mesh = _build_spring_disc_mesh(38.2, 0.08)
		gp_mi.position = Vector3(gpx, gpy, gpz)
		gp_mi.material_override = prism_mat
		gp_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_gh_root.add_child(gp_mi)
		spring_sites.append({"pos": Vector3(gpx, gpy, gpz), "r": 37.5, "kind": "prismatic"})
		stats["springs_dressed"] = int(stats["springs_dressed"]) + 1

	# Guarantee signature geothermal pools & mud-cauldrons exist inside the core box even where HTML springs lay outside the 480 m tile!
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var mud_mat := _make_spring_shader_mat(2, lib_dir, Color(0.26, 0.24, 0.20), Color(0.48, 0.42, 0.32), Color(0.76, 0.62, 0.14))
	if spring_sites.size() < 3 and station_id in ["ventgrove", "prismbasin", "amberheadwall", "xanaduspill"]:
		var synth_offsets := [
			[Vector2(-24.0, -18.0), 16.5, "prismatic"],
			[Vector2(48.0, -52.0), 8.5, "prismatic"],
			[Vector2(-62.0, 44.0), 6.5, "mud"],
		]
		if station_id == "prismbasin":
			synth_offsets = [
				[Vector2(-16.0, -10.0), 26.0, "prismatic"],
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
			d_mi.mesh = _build_spring_disc_mesh(sr, 0.32)
			d_mi.position = Vector3(sx, sy + 0.14, sz)
			d_mi.material_override = mud_mat if skind == "mud" else (pool_mat if skind == "pool" else prism_mat)
			_gh_root.add_child(d_mi)
			spring_sites.append({"pos": Vector3(sx, sy + 0.14, sz), "r": sr, "kind": skind})
			stats["springs_dressed"] = int(stats["springs_dressed"]) + 1

	return spring_sites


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
				var a := pow(1.0 - r, 1.85) * 0.42 * n
				img.set_pixel(x, y, Color(0.97, 0.98, 1.0, clampf(a, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


func _spawn_steam_plume(pos: Vector3, radius: float, height: float, is_geyser_jet: bool) -> void:
	if DisplayServer.get_name() == "headless" or _steam_tex == null:
		return
	var gp := GPUParticles3D.new()
	gp.name = "GeyserEruptionPlume" if is_geyser_jet else "GeothermalSteamPlume"
	gp.position = pos
	gp.amount = 48 if is_geyser_jet else 24
	gp.lifetime = 3.8 if is_geyser_jet else 5.5
	gp.preprocess = 4.5
	gp.explosiveness = 0.0
	gp.randomness = 0.38
	gp.visibility_aabb = AABB(Vector3(-60.0, -8.0, -60.0), Vector3(120.0, height * 2.4 + 40.0, 120.0))
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = maxf(0.45, radius * (0.16 if is_geyser_jet else 0.38))
	pm.direction = Vector3(0.14, 1.0, 0.08).normalized()
	pm.spread = 7.5 if is_geyser_jet else 16.0
	pm.initial_velocity_min = (height * 0.42) if is_geyser_jet else 1.8
	pm.initial_velocity_max = (height * 0.62) if is_geyser_jet else 3.2
	pm.gravity = Vector3(0.42, -1.8 if is_geyser_jet else 0.34, 0.22)
	pm.damping_min = 0.25
	pm.damping_max = 0.65
	pm.scale_min = (1.3 if is_geyser_jet else maxf(1.6, radius * 0.24))
	pm.scale_max = (2.6 if is_geyser_jet else maxf(3.2, radius * 0.48))

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.18, 0.68, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(0.98, 0.99, 1.0, 0.38 if is_geyser_jet else 0.19),
		Color(0.94, 0.96, 0.99, 0.18 if is_geyser_jet else 0.09),
		Color(0.92, 0.95, 0.98, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(3.6, 3.6) if is_geyser_jet else Vector2(5.4, 5.4)
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	smat.billboard_keep_scale = true
	smat.vertex_color_use_as_albedo = true
	smat.albedo_texture = _steam_tex
	smat.roughness = 0.95
	smat.proximity_fade_enabled = true
	smat.proximity_fade_distance = 1.8
	qm.material = smat
	gp.draw_pass_1 = qm
	_gh_root.add_child(gp)


func _build_geothermal_features_and_steam(station_id: String, sampler: RefCounted, lib_dir: String, spring_sites: Array, stats: Dictionary) -> void:
	if _gh_root == null:
		return
	_gh_root.visible = true

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	# 1. Pre-warmed rising geothermal steam plumes over major hot springs & terrace cascades
	var max_plumes := 9
	var p_cnt := 0
	for sp_v: Variant in spring_sites:
		if p_cnt >= max_plumes:
			break
		var sp: Dictionary = sp_v
		var p: Vector3 = sp["pos"]
		var r := float(sp["r"])
		if r >= 4.0:
			_spawn_steam_plume(p + Vector3(0.0, 0.35, 0.0), minf(r, 16.0), 16.0, false)
			p_cnt += 1
			stats["steam_plumes"] = int(stats["steam_plumes"]) + 1

	# 2. Sculpted 1K `stone.geyserite` / `rock.sulfide.chimney` active erupting geyser cone & sulfur fumarole mounds
	var geyser_off := Vector2(34.0, 22.0)
	if station_id == "ventgrove":
		geyser_off = Vector2(-38.0, 28.0)
	elif station_id == "amberheadwall":
		geyser_off = Vector2(26.0, -34.0)
	elif station_id == "xanaduspill":
		geyser_off = Vector2(-28.0, -14.0)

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
		var c_mat := ShaderMaterial.new()
		c_mat.shader = KratorBiome.BARK
		c_mat.set_shader_parameter("srgb_vcol", false)
		_bind_pbr_slot(c_mat, "geyserite", lib_dir)
		var c_mi := MeshInstance3D.new()
		c_mi.name = "HeroGeyseriteCone"
		c_mi.mesh = c_mesh
		c_mi.position = Vector3(gx, gy, gz)
		c_mi.material_override = c_mat
		_gh_root.add_child(c_mi)
		_spawn_steam_plume(Vector3(gx, gy + 2.35, gz), 1.4, 24.0, true)
		stats["steam_plumes"] = int(stats["steam_plumes"]) + 1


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


func _populate_hearth_flora(station_id: String, sampler: RefCounted, spring_sites: Array, stats: Dictionary) -> void:
	if _gh_root == null or _flora_protos.is_empty():
		return
	_gh_root.visible = true

	var bx: Vector4 = sampler.get("core_box")
	var ctr := Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
	var proto_xf: Dictionary = {}
	var stg_tally := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0}

	# A. 5-Stage Boil-Cup Reef Chalices & Solfatara Brimstone-Lilies around every hot spring & rimstone terrace basin!
	for si in spring_sites.size():
		var sp: Dictionary = spring_sites[si]
		var sp_p: Vector3 = sp["pos"]
		var sp_r := float(sp["r"])
		var skind := str(sp["kind"])
		var n_cups := clampi(int(round(sp_r * 1.15)), 5, 24)
		for ci in n_cups:
			var u0 := SamplerScript.hash01(si * 53 + ci, 17, 9101)
			if u0 > 0.72:
				continue
			var ang := float(ci) / float(n_cups) * TAU + (SamplerScript.hash01(si, ci, 9109) - 0.5) * 0.18
			var rr := sp_r * lerpf(0.96, 1.14, SamplerScript.hash01(si, ci, 9127))
			var bx_c := sp_p.x + cos(ang) * rr
			var bz_c := sp_p.z + sin(ang) * rr
			var by_c := maxf(sp_p.y - 0.05, float(sampler.call("terrain_h", bx_c, bz_c)))
			var stg_i := clampi(int(floor(SamplerScript.hash01(si + ci, ci, 9133) * 5.0)), 0, 4)
			var stg_n: String = GhHearthFlora.STAGES[stg_i]
			var bkey := GhHearthFlora.pick_stage_key(_flora_by_species, "boil_cup", stg_n, true, u0)
			var bsc := lerpf(0.84, 1.18, SamplerScript.hash01(si, ci, 9151))
			_append_plant(proto_xf, bkey, bx_c, by_c, bz_c, Vector3.UP, 0.08, ang + PI, bsc, bsc, 0.04)
			stats["hearth_trees"] = int(stats["hearth_trees"]) + 1
			stg_tally[stg_n] = int(stg_tally[stg_n]) + 1

			# Outer warm bacterial outflow halo: Solfatara Brimstone-Lilies & Torch-Reeds
			if skind != "terrace" and ci % 2 == 0:
				var lx := sp_p.x + cos(ang + 0.14) * (sp_r * lerpf(1.22, 1.65, u0))
				var lz := sp_p.z + sin(ang + 0.14) * (sp_r * lerpf(1.22, 1.65, u0))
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
			# Keep immediate Grand Prismatic & Mammoth Terrace focal aprons open so nothing occludes the pools!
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

			# Thermal fissure ribbon modulation (`fiss_n > 0.34` mimics intersecting 25-60 degC fault discs)
			var fiss_n := SamplerScript.vnoise2(wx * 0.018 + 2.4, wz * 0.018 - 1.7, 9239)
			if not is_climax_forest and fiss_n < 0.34:
				continue
			if SamplerScript.hash01(i, j, 9257) > tree_prob * (0.52 + 0.78 * fiss_n):
				continue

			var u_sp := SamplerScript.hash01(i, j, 9277)
			var sp_name := "caldera_hearth"
			if fiss_n < 0.41 and u_sp < 0.52:
				sp_name = "bobbysock_ghost" # Outer cooled margin opalized bobby-sock ghost walk-ring!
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

			# Conspecific seed-parent dispersal halo (`seedling` / `sapling`) + Symbiotic Shade-Cap parasols around mature/veteran elders!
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

				# Symbiotic Shade-Cap parasol cluster shading the warm limpet foot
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

	# Consolidate into 1 MultiMesh per active (prototype, part) centered at centroid for minimal draw calls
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
