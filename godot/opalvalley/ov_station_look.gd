extends Node3D
## OPAL VALLEY STATION QUALITY PASS (`godot/opalvalley/ov_station_look.gd`).
## Brings the full Xanadu-grade 1K PBR material restoration, de-linearized AgX vertex colours, 3D mother-of-pearl lotus
## trumpet chalices, zero-bleed 3D dome-cambered `card.leaf.photonic` broadleaf crowns, continuous `0 -> 1` fiber-optic
## weeping willow ribbons, smoothed opaline sinter/cushion/druse/ice-serac geometry, drifting opaline silica prism-motes
## (`XaDreamAir` with `opaline_mode = 1.0`), and all 5 architectural growth stages (`seedling`, `sapling`, `juvenile`,
## `mature`, `veteran`) + parent-offspring dispersal halos (`OvOpalFlora`) to all 5 Opal Valley stations in
## `res://biome_testbed.tscn`:
##   - `glacier`   (Prism Glacier Snout & Opaline Ice-Caves, +4,150 m, ET, -2 °C)
##   - `upperbed`  (Milk-Opal Subalpine Tarns & Placer Bars, +2,540 m, Dfc, +8 °C)
##   - `middlebed` (Harlequin Sinter Lakes & Black-Opal Adits, +1,340 m, Cfb, +14 °C — default station)
##   - `lowerbed`  (Fire-Opal Canyon Pools & Tuff Galleries, +275 m, Cfa, +21 °C)
##   - `riftmouth` (Opal Cataract Gorge & Xanadu Threshold, +60 m, Af, +22 °C)

const OvOpalFlora := preload("res://opalvalley/ov_opal_flora.gd")
const XaDreamAir := preload("res://xanadu/xa_dream_air.gd")
const XaFauna := preload("res://xanadu/xa_fauna.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const GlacierIceShader := preload("res://shaders/ov_glacier_ice.gdshader")
const Wildflowers := preload("res://krator/wildflowers/wildflowers.gd")

const LOTUS_CELL := Rect2(0.021, 0.361, 0.314, 0.273)
const RACEME_CELL := Rect2(0.352, 0.670, 0.301, 0.303)
const BEARD_CELL := Rect2(0.375, 0.348, 0.250, 0.309)
const WILLOW_CELL := Rect2(0.408, 0.336, 0.184, 0.330)
const HANG_CELL := Rect2(0.184, 0.016, 0.631, 0.936)

var _tex_cache := {}
var _opal_ready := false
var _opal_protos := {}
var _opal_by_species := {}
var _opal_root: Node3D = null
var _dream_air: Node3D = null
var _fauna: RefCounted = null
var _active_sampler: RefCounted = null
var last_stats := {}

var _nacre_lotus_mesh: ArrayMesh = null
var _smooth_dome_mesh: ArrayMesh = null


func _ready() -> void:
	_opal_root = Node3D.new()
	_opal_root.name = "OpalValleyHeroFlora"
	add_child(_opal_root)
	set_process(true)


func clear_pass() -> void:
	_active_sampler = null
	if _fauna != null:
		_fauna.call("clear_all")
	if _opal_root != null:
		for ch: Node in _opal_root.get_children():
			_opal_root.remove_child(ch)
			ch.free()
		_opal_root.visible = false
	if _dream_air != null:
		_dream_air.visible = false


func _process(delta: float) -> void:
	if _opal_root == null or not _opal_root.visible or _fauna == null:
		return
	_fauna.call("step", clampf(delta, 0.0, 0.1), _active_sampler)
	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null:
			var hr := float((sky_v as Object).get("hour"))
			var nk := maxf(smoothstep(17.5, 19.8, hr), 1.0 - smoothstep(4.8, 7.2, hr))
			_fauna.call("set_diurnal_glow", nk)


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
	if _nacre_lotus_mesh == null:
		_nacre_lotus_mesh = _build_unit_nacre_lotus_cup()
	if _smooth_dome_mesh == null:
		_smooth_dome_mesh = _build_unit_smooth_dome()
	if not _opal_ready:
		_opal_ready = true
		OvOpalFlora.build_prototypes(_opal_protos, _opal_by_species)
		OvOpalFlora.dress_materials(_opal_protos, _repo_root(), _tex_cache, 1.02)
		var lpop_env := OS.get_environment("KRATOR_LPLANT_OPAL").strip_edges()
		if lpop_env != "0":
			var Swap := load("res://krator/lplant/lplant_swap.gd") as Script
			var sp_list := PackedStringArray(["*"]) if (lpop_env == "" or lpop_env == "1") else lpop_env.split(",", false)
			var op_keys: PackedStringArray = Swap.call("keys_for", sp_list, "op.")
			if not op_keys.is_empty():
				var st: Dictionary = Swap.call("swap_protos", _opal_protos, _opal_by_species, op_keys, 7, "op.", Swap.get("STAGE_TIERS"), {"opal_dressed": true})
				# Upgrade grafted nacre parasol caps (`opal_mat: "silk_nacre"`) to iridescent KratorBiome.BARK
				OvOpalFlora.dress_materials(_opal_protos, _repo_root(), _tex_cache, 1.02)
				print("ov_station_look: lplant opal: %d prototypes of %d species, %d triangles (old %d) in %.0f ms" % [st["protos"], st["species"], st["tris"], st["kit_tris"], float(st["ms"])])
	if _fauna == null:
		_fauna = XaFauna.new()
	_fauna.call("ensure_materials", _repo_root() + "/core/materials/library/", Callable(self, "_tex"))


## Main entry point called by `biome_testbed.gd` when `current_biome_id == "opalvalley"`.
func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_opal_root.visible = true
	_active_sampler = sampler

	var repo := _repo_root()
	var xa_tex := repo + "/biomes/xanadu/tex/"
	var lib_dir := repo + "/core/materials/library/"
	var dream_k := 0.84 if station_id == "glacier" else (1.10 if station_id in ["middlebed", "riftmouth"] else 0.98)

	var stats := {
		"station": station_id,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"opal_trees": 0,
		"opal_clusters": 0,
		"fauna_total": 0,
		"fauna_species": 0,
		"fauna_by_species": {},
	}

	_dress_buckets(station_id, world_root, xa_tex, lib_dir, dream_k, stats)
	_dress_items(station_id, world_root, xa_tex, lib_dir, dream_k, stats)
	_dress_station_water(station_id, world_root)
	_configure_glacier_ground_and_corridor(station_id, world_root, sampler)
	if station_id == "glacier":
		_build_glacier_ice_portal(sampler, lib_dir)
	_populate_opal_flora(station_id, sampler, stats)
	if cam != null and world_root.get_node_or_null("Terrain") != null and OS.get_environment("KRATOR_OPAL_WILDFLOWERS").strip_edges() != "0":
		_populate_opal_wildflowers(station_id, sampler, cam, stats)
	_populate_opal_fauna(station_id, sampler, stats)
	_ensure_opaline_air(cam, station_id)
	last_stats = stats
	return stats


static func _probe_unnotched_cliff(sampler: RefCounted, cx: float, cz: float, fwd: Vector2, right: Vector2, pp: float, flr: float) -> Vector3:
	if sampler == null:
		return Vector3(14.0, 2.0, flr + 38.4)
	var p_deep := Vector2(cx, cz) - fwd * 26.0 + right * pp
	var top_y := maxf(flr + 24.0, float(sampler.call("terrain_h", p_deep.x, p_deep.y)))
	var al_toe := 16.0
	var found_toe := false
	var al_crest := 2.0
	var found_crest := false
	var al := 34.0
	while al >= -26.0:
		var p := Vector2(cx, cz) + fwd * al + right * pp
		var h := float(sampler.call("terrain_h", p.x, p.y))
		if not found_toe and h >= flr + 0.9:
			al_toe = al + 0.5
			found_toe = true
		if found_toe and not found_crest and h >= top_y - 1.1:
			al_crest = al
			top_y = maxf(top_y, h)
			found_crest = true
			break
		al -= 0.5
	return Vector3(al_toe, al_crest, top_y)


static func _glacier_cave_site(sampler: RefCounted, idx: int = 0) -> Dictionary:
	var u := -246.0 if idx == 0 else -242.0
	var aw := 0.25 if idx == 0 else -0.34
	var rad_c := 16.0 if idx == 0 else 12.0
	var scale_k := rad_c / 16.0
	var gcen := 30.0 * sin(u * 0.0013 + 0.4) + 12.0 * sin(u * 0.0036 + 1.1)
	var w_snout := 320.0
	var p_lat := gcen + aw * w_snout
	var cx := u
	var cz := -p_lat
	var sg := 1.0 if aw >= 0.0 else -1.0
	var fwd := Vector2(-0.98, -0.18 * sg).normalized()
	var right := Vector2(-fwd.y, fwd.x)
	var floor_p := Vector2(cx, cz) + fwd * 30.0
	var floor_y := float(sampler.call("terrain_h", floor_p.x, floor_p.y)) if sampler != null else 4097.8
	var notch_hw := 20.8 * scale_k
	var prof_l := _probe_unnotched_cliff(sampler, cx, cz, fwd, right, -notch_hw, floor_y)
	var prof_r := _probe_unnotched_cliff(sampler, cx, cz, fwd, right, notch_hw, floor_y)
	var roof_y := 0.5 * (prof_l.z + prof_r.z)
	var al_mouth := 0.5 * (prof_l.x + prof_r.x) + 1.1
	return {
		"cx": cx,
		"cz": cz,
		"R": rad_c,
		"fwd": fwd,
		"right": right,
		"floor_y": floor_y,
		"roof_y": roof_y,
		"al_mouth": al_mouth,
		"notch_hw": notch_hw,
		"prof_l": prof_l,
		"prof_r": prof_r,
	}


static func _cave_to_world(site: Dictionary, al: float, pp: float, y: float) -> Vector3:
	var fwd: Vector2 = site["fwd"]
	var right: Vector2 = site["right"]
	var wx := float(site["cx"]) + fwd.x * al + right.x * pp
	var wz := float(site["cz"]) + fwd.y * al + right.y * pp
	return Vector3(wx, y, wz)


static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	if station_id == "glacier":
		var site := _glacier_cave_site(sampler, 0)
		var flr := float(site["floor_y"])
		var alm := float(site["al_mouth"])
		var eye_p := _cave_to_world(site, alm + 42.0, -19.0, 0.0)
		var eg := maxf(float(sampler.call("terrain_h", eye_p.x, eye_p.z)), float(sampler.call("water_h", eye_p.x, eye_p.z)))
		var tgt_p := _cave_to_world(site, alm - 6.0, 1.2, flr + 7.6)
		return {
			"eye": Vector3(eye_p.x, eg + 4.8, eye_p.z),
			"target": tgt_p,
		}
	if station_id == "upperbed":
		# Step onto the terrace lip so the camera frames the milky-turquoise tarn, triple waterfalls, frost willows & cloud pines
		var ex := 656.0
		var ez := 438.0
		var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
		var tx := 796.0
		var tz := 496.0
		var tg := maxf(float(sampler.call("terrain_h", tx, tz)), float(sampler.call("water_h", tx, tz)))
		return {
			"eye": Vector3(ex, eg + 11.5, ez),
			"target": Vector3(tx, tg + 3.2, tz),
		}
	return {}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	var out: Array = []
	if sampler == null:
		return out
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	if station_id == "middlebed":
		var ex := cx - 36.0
		var ez := cz + 42.0
		var ey := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez))) + 4.8
		var ty := maxf(float(sampler.call("terrain_h", cx + 28.0, cz - 24.0)), float(sampler.call("water_h", cx + 28.0, cz - 24.0))) + 4.2
		out.append({"label": "Opal-Bark & Sinter Candelabra Shore", "eye": Vector3(ex, ey, ez), "target": Vector3(cx + 28.0, ty, cz - 24.0)})
		var th_hit: Dictionary = XaFauna.find_habitat_point(sampler, "crag", cx - 18.0, cz + 16.0, 0.0, 40.0)
		var th_p: Vector3 = th_hit.get("pos", Vector3(cx - 18.0, ey - 3.0, cz + 16.0))
		out.append({
			"label": "[Fauna] Shimmer-Coated Opal Tahr & Sinter Mussel Beds",
			"eye": th_p + Vector3(-5.2, 2.1, 5.4),
			"target": th_p + Vector3(0.0, 0.85, 0.0),
		})
	elif station_id == "upperbed":
		var ut_hit: Dictionary = XaFauna.find_habitat_point(sampler, "land", 698.0, 462.0, 0.0, 28.0)
		var ut_p: Vector3 = ut_hit.get("pos", Vector3(698.0, float(sampler.call("terrain_h", 698.0, 462.0)), 462.0))
		out.append({
			"label": "[Fauna] Milk-Opal Tarn Opal Tahr & Plateau Kiang",
			"eye": ut_p + Vector3(-6.0, 2.3, -5.5),
			"target": ut_p + Vector3(0.0, 0.95, 0.0),
		})
	elif station_id == "riftmouth":
		var rm_hit: Dictionary = XaFauna.find_habitat_point(sampler, "flutter", cx + 14.0, cz + 12.0, 0.0, 45.0)
		var rm_p: Vector3 = rm_hit.get("pos", Vector3(cx + 14.0, float(sampler.call("terrain_h", cx + 14.0, cz + 12.0)) + 1.6, cz + 12.0))
		out.append({
			"label": "[Fauna] Rift-Mouth Lamp-Gliders & Prism Damselflies",
			"eye": rm_p + Vector3(-4.2, 0.85, 4.4),
			"target": rm_p,
		})
	elif station_id == "glacier":
		var site := _glacier_cave_site(sampler, 0)
		var flr := float(site["floor_y"])
		var alm := float(site["al_mouth"])
		var p_ext := _cave_to_world(site, alm + 17.5, -5.0, 0.0)
		var ey_ext := maxf(float(sampler.call("terrain_h", p_ext.x, p_ext.z)), flr) + 2.4
		out.append({
			"label": "Meltwater Ice-Cave Portal & Calved Blocks",
			"eye": Vector3(p_ext.x, ey_ext, p_ext.z),
			"target": _cave_to_world(site, alm - 14.0, 0.4, flr + 5.0),
		})
		out.append({
			"label": "Inside the Scalloped Blue Ice Cave (Looking Out)",
			"eye": _cave_to_world(site, alm - 18.0, 1.3, flr + 2.15),
			"target": _cave_to_world(site, alm + 36.0, -3.2, flr + 4.1),
		})
		out.append({
			"label": "Inner Crevasse Skylight Chamber",
			"eye": _cave_to_world(site, alm - 36.5, 1.5, flr + 1.90),
			"target": _cave_to_world(site, alm - 16.0, 2.0, flr + 5.2),
		})
		var mx := float(site["cx"]) - 138.0
		var mz := float(site["cz"]) - 156.0
		var my := maxf(float(sampler.call("terrain_h", mx, mz)), float(sampler.call("water_h", mx, mz))) + 3.4
		out.append({
			"label": "Moraine Hyalite Cryospires & Glacier Snout",
			"eye": Vector3(mx, my, mz),
			"target": _cave_to_world(site, alm - 4.0, -14.0, flr + 12.0),
		})
	return out


func _ensure_opaline_air(cam: Camera3D, station_id: String) -> void:
	if cam == null:
		return
	if _dream_air == null or not is_instance_valid(_dream_air):
		_dream_air = XaDreamAir.new()
		_dream_air.name = "OpalValleyPrismMotes"
		cam.add_child(_dream_air)
	elif _dream_air.get_parent() != cam:
		if _dream_air.get_parent() != null:
			_dream_air.get_parent().remove_child(_dream_air)
		cam.add_child(_dream_air)
	var sm := (_dream_air as MultiMeshInstance3D).material_override as ShaderMaterial
	if sm != null:
		sm.set_shader_parameter("opaline_mode", 1.0)
	_dream_air.visible = (station_id != "glacier")
	var mm := (_dream_air as MultiMeshInstance3D).multimesh
	if mm != null:
		mm.visible_instance_count = 0 if station_id == "glacier" else 160


static func _collect_ground_meshes(n: Node, out: Array[MeshInstance3D]) -> void:
	if n == null:
		return
	if n is MeshInstance3D:
		out.append(n as MeshInstance3D)
	for ch: Node in n.get_children():
		_collect_ground_meshes(ch, out)


static func _glacier_stream_meander(al: float, al_mouth: float = 16.0, is_primary: bool = true) -> float:
	if al < al_mouth:
		var s_t := clampf((al_mouth - al) / 48.5, 0.0, 1.0)
		return (2.8 * sin(s_t * 2.65) * smoothstep(0.06, 0.45, s_t)) if is_primary else (1.2 * sin(s_t * 2.2) * s_t)
	if not is_primary:
		return 0.0
	var d := al - al_mouth
	return (-11.5 * sin(d * 0.048) + 3.8 * sin(d * 0.118 + 0.8)) * smoothstep(0.0, 16.0, d)


static func _glacier_true_ground_y(sampler: RefCounted, site: Dictionary, al: float, pp: float) -> float:
	var flr := float(site["floor_y"]) - 0.35
	var flr_c := float(site["floor_y"])
	var al_mouth := float(site["al_mouth"])
	var meander := _glacier_stream_meander(al, al_mouth, true)
	var wp0 := _cave_to_world(site, al, pp, 0.0)
	var ter_y := float(sampler.call("terrain_h", wp0.x, wp0.z))

	# Exact corridor & snow-channel depression applied to core `Terrain` in `_configure_glacier_ground_and_corridor`
	if al >= al_mouth - 52.0 and al <= al_mouth + 10.0:
		var cor_hw := (17.5 if al < al_mouth + 1.0 else lerpf(15.5, 6.0, smoothstep(al_mouth + 1.0, al_mouth + 10.0, al))) * (float(site["R"]) / 16.0)
		var d_lat := absf(pp - meander)
		if d_lat < cor_hw:
			var blend_w := (1.0 - smoothstep(cor_hw * 0.62, cor_hw, d_lat)) * (1.0 - smoothstep(al_mouth + 4.0, al_mouth + 10.0, al)) * smoothstep(al_mouth - 52.0, al_mouth - 44.0, al)
			var target_y := flr_c - 0.72 - 0.015 * maxf(0.0, al - (al_mouth - 8.0))
			if ter_y > target_y and blend_w > 0.01:
				ter_y = lerpf(ter_y, target_y, blend_w)
	if al > al_mouth + 0.5 and al < 134.0:
		var str_hw := lerpf(2.3, 4.3, smoothstep(al_mouth + 1.0, 118.0, al)) + 0.45 * sin(al * 0.19)
		var bank_hw := str_hw + 3.0
		var d_s := absf(pp - meander)
		if d_s < bank_hw:
			ter_y -= 0.42 * (1.0 - smoothstep(0.0, bank_hw, d_s)) * smoothstep(al_mouth + 0.5, al_mouth + 7.5, al) * (1.0 - smoothstep(124.0, 134.0, al))

	# Exact `SubglacialWetCobbleBed` surface height where active (`al <= al_mouth + 13.5`)
	if al >= al_mouth - 46.5 and al <= al_mouth + 13.5:
		var fan_taper := 1.0 - 0.68 * smoothstep(al_mouth + 0.5, al_mouth + 13.5, al)
		var half_w := 10.6 * fan_taper
		if absf(pp - meander) <= half_w:
			var lat := clampf((pp - meander) / maxf(0.1, half_w), -1.0, 1.0)
			var out_blend := smoothstep(al_mouth - 0.5, al_mouth + 6.5, al)
			var cave_bed_y := (flr + 0.48) - 0.008 * maxf(0.0, al - (al_mouth - 46.5))
			var gh_raw := float(sampler.call("terrain_h", wp0.x, wp0.z))
			var gh_clamped := minf(flr + 0.55, gh_raw) if al < al_mouth + 11.0 else gh_raw
			var ref_y := lerpf(cave_bed_y, gh_clamped + 0.14, out_blend)
			var channel_dip := -0.22 * (1.0 - smoothstep(0.0, 0.42, absf(lat)))
			var bar_swell := 0.14 * smoothstep(0.24, 0.60, absf(lat)) * (1.0 - smoothstep(0.74, 1.0, absf(lat)))
			var snow_tuck := -0.46 * smoothstep(0.74, 1.0, absf(lat)) - 0.56 * smoothstep(al_mouth + 6.0, al_mouth + 13.5, al)
			var bed_y := ref_y + channel_dip + bar_swell + snow_tuck
			return bed_y if al < al_mouth + 0.5 else maxf(ter_y, bed_y)
	return ter_y


static func _glacier_min_footprint_y(sampler: RefCounted, site: Dictionary, al: float, pp: float, foot_r: float) -> float:
	var y_min := _glacier_true_ground_y(sampler, site, al, pp)
	y_min = minf(y_min, _glacier_true_ground_y(sampler, site, al + foot_r, pp))
	y_min = minf(y_min, _glacier_true_ground_y(sampler, site, al - foot_r, pp))
	y_min = minf(y_min, _glacier_true_ground_y(sampler, site, al, pp + foot_r))
	y_min = minf(y_min, _glacier_true_ground_y(sampler, site, al, pp - foot_r))
	return y_min


func _configure_glacier_ground_and_corridor(station_id: String, world_root: Node3D, sampler: RefCounted) -> void:
	var gzone := Vector4(-260.0, 322.0, 118.0, 1.0) if station_id == "glacier" else Vector4.ZERO
	var core_ground_meshes: Array[MeshInstance3D] = []
	if world_root != null and world_root.has_meta("ground"):
		var gm_meta: Variant = world_root.get_meta("ground")
		if gm_meta is Node:
			_collect_ground_meshes(gm_meta as Node, core_ground_meshes)
	if core_ground_meshes.is_empty() and world_root != null:
		var t_fb := world_root.get_node_or_null("Terrain")
		if t_fb != null:
			_collect_ground_meshes(t_fb, core_ground_meshes)

	for gnode: MeshInstance3D in core_ground_meshes:
		var gmat := gnode.material_override if gnode.material_override != null else (gnode.mesh.surface_get_material(0) if gnode.mesh != null and gnode.mesh.get_surface_count() > 0 else null)
		if gmat is ShaderMaterial:
			(gmat as ShaderMaterial).set_shader_parameter("glacier_zone", gzone)

	var host_parent := get_parent()
	if host_parent != null:
		var ft_root: Variant = host_parent.get("far_terrain_root")
		if ft_root is Node3D:
			for ch: Node in (ft_root as Node3D).get_children():
				var fmi := ch as MeshInstance3D
				if fmi == null or fmi.name == "FarWater":
					continue
				var fmat := fmi.material_override if fmi.material_override != null else (fmi.mesh.surface_get_material(0) if fmi.mesh != null and fmi.mesh.get_surface_count() > 0 else null)
				if fmat is ShaderMaterial:
					(fmat as ShaderMaterial).set_shader_parameter("glacier_zone", gzone)

	if station_id != "glacier" or core_ground_meshes.is_empty() or sampler == null:
		return
	var site0 := _glacier_cave_site(sampler, 0)
	var site1 := _glacier_cave_site(sampler, 1)
	var sites := [site0, site1]

	for gnode: MeshInstance3D in core_ground_meshes:
		if not (gnode.mesh is ArrayMesh):
			continue
		var am := gnode.mesh as ArrayMesh
		if am.get_surface_count() == 0 or am.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var arr := am.surface_get_arrays(0)
		if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var V: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
		var xf := gnode.global_transform
		var inv_xf := xf.affine_inverse()
		var changed := false
		for vi: int in V.size():
			var wp := xf * V[vi]
			for si_k: int in sites.size():
				var st_c: Dictionary = sites[si_k]
				var fwd_c: Vector2 = st_c["fwd"]
				var right_c: Vector2 = st_c["right"]
				var dx := wp.x - float(st_c["cx"])
				var dz := wp.z - float(st_c["cz"])
				var al := dx * fwd_c.x + dz * fwd_c.y
				var pp := dx * right_c.x + dz * right_c.y
				var flr_c := float(st_c["floor_y"])
				var alm_c := float(st_c["al_mouth"])
				var is_prim := (si_k == 0)
				if al >= alm_c - 52.0 and al <= alm_c + 10.0:
					var meander := _glacier_stream_meander(al, alm_c, is_prim)
					var cor_hw := (17.5 if al < alm_c + 1.0 else lerpf(15.5, 6.0, smoothstep(alm_c + 1.0, alm_c + 10.0, al))) * (float(st_c["R"]) / 16.0)
					var d_lat := absf(pp - meander)
					if d_lat < cor_hw:
						var blend_w := (1.0 - smoothstep(cor_hw * 0.62, cor_hw, d_lat)) * (1.0 - smoothstep(alm_c + 4.0, alm_c + 10.0, al)) * smoothstep(alm_c - 52.0, alm_c - 44.0, al)
						var target_y := flr_c - 0.72 - 0.015 * maxf(0.0, al - (alm_c - 8.0))
						if wp.y > target_y and blend_w > 0.01:
							wp.y = lerpf(wp.y, target_y, blend_w)
							V[vi] = inv_xf * wp
							changed = true
				# Incise a gentle meandering snow-banked channel across the snowy outwash apron into the proglacial lake!
				if is_prim and al > alm_c + 0.5 and al < 134.0:
					var m_out := _glacier_stream_meander(al, alm_c, true)
					var str_hw := lerpf(2.3, 4.3, smoothstep(alm_c + 1.0, 118.0, al)) + 0.45 * sin(al * 0.19)
					var bank_hw := str_hw + 3.0
					var d_s := absf(pp - m_out)
					if d_s < bank_hw:
						var dip := 0.42 * (1.0 - smoothstep(0.0, bank_hw, d_s)) * smoothstep(alm_c + 0.5, alm_c + 7.5, al) * (1.0 - smoothstep(124.0, 134.0, al))
						if dip > 0.005:
							wp.y -= dip
							V[vi] = inv_xf * wp
							changed = true
		if changed:
			var new_arr := arr.duplicate()
			new_arr[Mesh.ARRAY_VERTEX] = V
			var surf_mat := am.surface_get_material(0)
			var new_am := ArrayMesh.new()
			new_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
			if surf_mat != null:
				new_am.surface_set_material(0, surf_mat)
			gnode.mesh = new_am


# ==============================================================================
# 1. DRESS EXPORTED BUCKETS (Xanadu-kin boles, walk-in adit vug opal, glacial ice)
# ==============================================================================

func _dress_buckets(_station_id: String, world_root: Node3D, xa_tex: String, lib_dir: String, dream_k: float, stats: Dictionary) -> void:
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets == null:
		return
	for ch: Node in buckets.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or not (mi.mesh is ArrayMesh):
			continue
		var am := mi.mesh as ArrayMesh
		if am.get_surface_count() == 0:
			continue
		var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
		var bname := (str(meta.get("name", "")) + " " + str(meta.get("label", "")) + " " + mi.name).to_lower()
		if _station_id == "glacier" and (bname.contains("ice cave") or bname.contains("meltwater portal")):
			mi.visible = false
			continue
		var orig_mat := mi.material_override if mi.material_override != null else am.surface_get_material(0)
		var sm := (orig_mat.duplicate() as ShaderMaterial) if (orig_mat is ShaderMaterial) else null
		if sm == null:
			continue
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("dream_k", dream_k)

		if bname.contains("vug") or bname.contains("opal"):
			mi.mesh = _soften_array_mesh(am, 0.34)
			_bind_bark_pbr(sm, "opal_matrix", xa_tex, lib_dir)
			sm.set_shader_parameter("mode", 1)
			sm.set_shader_parameter("irid_a", Vector3(1.06, 1.00, 0.96))
			sm.set_shader_parameter("irid_b", Vector3(0.70, 1.14, 1.34))
			mi.material_override = sm
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
			continue

		if bname.contains("trumpet"):
			mi.mesh = _smooth_trumpet_funnel_mesh(am)
			_bind_bark_pbr(sm, "nacre", xa_tex, lib_dir)
			sm.set_shader_parameter("mode", 1)
			sm.set_shader_parameter("silk_back_k", 0.56)
			mi.material_override = sm
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
			continue

		mi.mesh = _soften_array_mesh(am, 0.28)
		var slot := "opal_matrix" if (bname.contains("agate") or bname.contains("bark1")) else _bark_slot_for_name(bname)
		_bind_bark_pbr(sm, slot, xa_tex, lib_dir)
		mi.material_override = sm
		stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


# ==============================================================================
# 2. DRESS EXPORTED ITEMS (Nacre Lotus Cups, Photonic Crowns, Cushions, Seracs)
# ==============================================================================

func _dress_items(_station_id: String, world_root: Node3D, xa_tex: String, lib_dir: String, dream_k: float, stats: Dictionary) -> void:
	var items := world_root.get_node_or_null("Items")
	if items == null:
		return
	var mat_cache := {}
	var broad_cache := {}
	var ribbon_cache := {}
	var soft_cache := {}

	for ch: Node in items.get_children():
		var mmi := ch as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var meta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
		var raw_name := str(meta.get("name", mmi.name)).to_lower()
		var iname := raw_name.trim_prefix("biome:")

		if iname == "star" or (_station_id == "glacier" and iname == "serac"):
			mmi.visible = false
			continue

		var orig_mat := mmi.material_override if mmi.material_override != null else mmi.multimesh.mesh.surface_get_material(0)
		var orig_sm := orig_mat as ShaderMaterial
		if orig_sm == null:
			continue

		# 1. Nacre Lotus Trumpet rim blooms -> 3D multi-whorl mother-of-pearl lotus chalices!
		if iname == "lotus":
			mmi.multimesh.mesh = _nacre_lotus_mesh
			if not mat_cache.has("nacre_lotus_3d"):
				var lsm := orig_sm.duplicate() as ShaderMaterial
				lsm.set_shader_parameter("srgb_vcol", false)
				lsm.set_shader_parameter("dream_k", dream_k)
				lsm.set_shader_parameter("flip_v", false)
				lsm.set_shader_parameter("uv_offset", Vector2.ZERO)
				lsm.set_shader_parameter("uv_repeat", Vector2.ONE)
				lsm.set_shader_parameter("alpha_test", 0.34)
				lsm.set_shader_parameter("back_light", 0.78)
				lsm.set_shader_parameter("petal_irid", Vector4(0.84, 1.10, 1.24, 0.62))
				var ltex := _tex(xa_tex + "lotus.albedo.webp", "albedo")
				if ltex != null:
					lsm.set_shader_parameter("albedo_tex", ltex)
					lsm.set_shader_parameter("has_tex", true)
				mat_cache["nacre_lotus_3d"] = lsm
			mmi.material_override = mat_cache["nacre_lotus_3d"]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 2. De-grid & 3D dome-camber `broad` broadleaf clumps onto zero-bleed single rosettes of 1K `card.leaf.photonic`!
		if iname == "broad" and mmi.multimesh.mesh is ArrayMesh:
			var bid_m := mmi.multimesh.mesh.get_instance_id()
			if not broad_cache.has(bid_m):
				broad_cache[bid_m] = _build_photonic_broad_clump(mmi.multimesh.mesh as ArrayMesh)
			mmi.multimesh.mesh = broad_cache[bid_m]
			var bm_key := "photonic_broad_%d" % orig_sm.get_instance_id()
			if not mat_cache.has(bm_key):
				var bsm := orig_sm.duplicate() as ShaderMaterial
				bsm.set_shader_parameter("srgb_vcol", false)
				bsm.set_shader_parameter("dream_k", dream_k)
				bsm.set_shader_parameter("flip_v", false)
				bsm.set_shader_parameter("uv_offset", Vector2.ZERO)
				bsm.set_shader_parameter("uv_repeat", Vector2.ONE)
				bsm.set_shader_parameter("alpha_test", 0.32)
				bsm.set_shader_parameter("desat_gain", 0.0)
				bsm.set_shader_parameter("back_light", 0.56)
				bsm.set_shader_parameter("petal_irid", Vector4(0.46, 1.04, 1.22, 0.46))
				bsm.set_shader_parameter("crown_b", Vector4(-0.45, 0.45, 0.72, 0.24))
				var ptex := _tex(lib_dir + "card.leaf.photonic/albedo.png", "albedo")
				if ptex != null:
					bsm.set_shader_parameter("albedo_tex", ptex)
					bsm.set_shader_parameter("has_tex", true)
				mat_cache[bm_key] = bsm
			mmi.material_override = mat_cache[bm_key]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 3. Stretch weeping `glassplume` frost-willow & hanging ribbons continuously `0 -> 1`
		if iname in ["raceme", "catkin", "beard", "willow", "strand", "strand1"] and mmi.multimesh.mesh is ArrayMesh:
			var rid_m := "%d|%s" % [mmi.multimesh.mesh.get_instance_id(), iname]
			if not ribbon_cache.has(rid_m):
				ribbon_cache[rid_m] = _stretch_unit_ribbon(mmi.multimesh.mesh as ArrayMesh)
			mmi.multimesh.mesh = ribbon_cache[rid_m]
			var rkey := "opal_ribbon_%s_%d" % [iname, orig_sm.get_instance_id()]
			if not mat_cache.has(rkey):
				var rsm := orig_sm.duplicate() as ShaderMaterial
				rsm.set_shader_parameter("srgb_vcol", false)
				rsm.set_shader_parameter("dream_k", dream_k)
				rsm.set_shader_parameter("flip_v", false)
				var rfile := "hang.albedo.webp"
				var rcell := HANG_CELL
				if iname in ["raceme", "catkin"]:
					rfile = "raceme.albedo.webp"; rcell = RACEME_CELL
				elif iname == "beard":
					rfile = "beard.albedo.webp"; rcell = BEARD_CELL
				elif iname == "willow":
					rfile = "willow.albedo.webp"; rcell = WILLOW_CELL
				var rtex := _tex(xa_tex + rfile, "albedo")
				if rtex != null:
					rsm.set_shader_parameter("albedo_tex", rtex)
					rsm.set_shader_parameter("has_tex", true)
					rsm.set_shader_parameter("uv_offset", rcell.position)
					rsm.set_shader_parameter("uv_repeat", rcell.size)
				rsm.set_shader_parameter("back_light", 0.68)
				rsm.set_shader_parameter("petal_irid", Vector4(0.74, 1.06, 1.24, 0.50))
				mat_cache[rkey] = rsm
			mmi.material_override = mat_cache[rkey]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 4. Opaline silica cushions, sinter chalices, stalks, nacre caps & hyalite bracts -> smooth normals + 1K opaline PBR!
		if iname in ["opcushion", "opchalice", "opstalk", "opnacrecap", "ophyalitebract", "opmistbegonia", "opfirebract", "oppeacockmoss", "opheath", "ball", "cushion"]:
			if iname == "ball":
				mmi.multimesh.mesh = _smooth_dome_mesh
			elif mmi.multimesh.mesh is ArrayMesh:
				var sid0 := mmi.multimesh.mesh.get_instance_id()
				if not soft_cache.has(sid0):
					soft_cache[sid0] = _soften_array_mesh(mmi.multimesh.mesh as ArrayMesh, 0.36)
				mmi.multimesh.mesh = soft_cache[sid0]
			var op_slot := "sinter_opaline"
			if iname in ["opnacrecap", "opmistbegonia"]:
				op_slot = "nacre"
			elif iname in ["opchalice", "opfirebract"]:
				op_slot = "ammolite"
			elif iname in ["opstalk"]:
				op_slot = "opal_matrix"
			var okey := "opal_solid_%s_%d" % [op_slot, orig_sm.get_instance_id()]
			if not mat_cache.has(okey):
				var osm := orig_sm.duplicate() as ShaderMaterial
				osm.shader = KratorBiome.BARK
				osm.set_shader_parameter("srgb_vcol", false)
				osm.set_shader_parameter("dream_k", dream_k)
				osm.set_shader_parameter("mode", 1)
				osm.set_shader_parameter("irid_a", Vector3(1.02, 1.02, 1.04))
				osm.set_shader_parameter("irid_b", Vector3(0.76, 1.12, 1.28))
				osm.set_shader_parameter("silk_back_k", 0.58 if op_slot == "nacre" else 0.26)
				_bind_bark_pbr(osm, op_slot, xa_tex, lib_dir)
				osm.set_shader_parameter("uv_repeat", Vector2(2.4, 2.4))
				mat_cache[okey] = osm
			mmi.material_override = mat_cache[okey]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 5. Remaining items (prism ferns, lotus pads, seracs, boulders, reeds, blooms): linear AgX colours + photonic sheen
		if iname in ["boulder", "serac", "trunk", "rod"] and mmi.multimesh.mesh is ArrayMesh:
			var sid_b := mmi.multimesh.mesh.get_instance_id()
			if not soft_cache.has(sid_b):
				soft_cache[sid_b] = _soften_array_mesh(mmi.multimesh.mesh as ArrayMesh, 0.34)
			mmi.multimesh.mesh = soft_cache[sid_b]

		var bslot_g := "glacier_ice" if iname == "serac" else _bark_slot_for_name(iname)
		var gkey := "%d|%s" % [orig_sm.get_instance_id(), bslot_g]
		if not mat_cache.has(gkey):
			var gsm := orig_sm.duplicate() as ShaderMaterial
			gsm.set_shader_parameter("srgb_vcol", false)
			gsm.set_shader_parameter("dream_k", dream_k)
			if bslot_g != "":
				_bind_bark_pbr(gsm, bslot_g, xa_tex, lib_dir)
			elif gsm.shader == KratorBiome.FOLIAGE:
				gsm.set_shader_parameter("back_light", 0.56)
				gsm.set_shader_parameter("petal_irid", Vector4(0.68, 1.06, 1.20, 0.38))
			mat_cache[gkey] = gsm
		mmi.material_override = mat_cache[gkey]
		stats["items_dressed"] = int(stats["items_dressed"]) + 1


## Pearlescent colloidal silica rock-flour & harlequin lake water tuning per Opal Valley terrace (`PLAN.md` §1.2, §6).
func _dress_station_water(station_id: String, world_root: Node3D) -> void:
	var wnode := world_root.get_node_or_null("Water")
	if wnode == null:
		return
	var col := Color(0.18, 0.54, 0.60, 0.86) # middlebed opaline turquoise
	if station_id in ["glacier", "upperbed"]:
		col = Color(0.32, 0.68, 0.72, 0.90) # milky-turquoise colloidal silica nanosphere rock-flour!
	elif station_id == "lowerbed":
		col = Color(0.14, 0.48, 0.50, 0.84)
	elif station_id == "riftmouth":
		col = Color(0.16, 0.52, 0.56, 0.85)
	for ch: Node in wnode.get_children():
		var mi := ch as MeshInstance3D
		if mi == null:
			continue
		var mat := mi.material_override if mi.material_override != null else (mi.mesh.surface_get_material(0) if mi.mesh != null and mi.mesh.get_surface_count() > 0 else null)
		if mat is StandardMaterial3D:
			var smat := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			smat.albedo_color = col
			smat.roughness = 0.05
			mi.material_override = smat


# ==============================================================================
# 3. 5-STAGE ARCHITECTURAL OPALINE & EXTREME-CLIMATE FLORA PLACEMENT
# ==============================================================================

static func _append_station_plant(proto_xf: Dictionary, pkey: String, wx: float, wy: float, wz: float,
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


## True on the Prism Glacier's ice tongue & windswept snowy calving apron (`x > -348, |z| < 336` or snow/ice ground colour) so nothing ever roots on snow/ice!
static func _on_glacier_ice(station_id: String, wx: float, wz: float, sampler: RefCounted) -> bool:
	if station_id != "glacier":
		return false
	if wx > -348.0 and absf(wz) < 336.0:
		return true
	var gc: Color = sampler.call("ground_color_linear", wx, wz)
	return gc.b > 0.36 and gc.b >= gc.r * 1.01


func _populate_opal_flora(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	if _opal_root == null or _opal_protos.is_empty():
		return
	_opal_root.visible = true

	var bx: Vector4 = sampler.get("core_box")
	var ctr := Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
	var existing: PackedVector3Array = sampler.get("existing_crowns")

	var tree_pool: Array = []
	var ug_pool: Array = []
	var tree_step := 21.0
	var tree_prob := 0.52
	var ug_step := 8.8
	var ug_prob := 0.62
	var rad := 360.0
	var urad := 260.0
	var max_tree_sl := 0.42
	var max_ug_sl := 0.48
	var sc_range := Vector2(0.88, 1.18)
	var is_climax := false
	var stg_tally := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0}

	match station_id:
		"glacier":
			# +4,150 m ET/EF Prism Glacier snout: ice tongue strictly bare; terminal & lateral moraines grow
			# translucent `cryospire` hyalite pagodas, wind-sheared `prismkrummholz` bonsai, and `ov_hyalitecushion`!
			tree_pool = ["cryospire", "cryospire", "prismkrummholz"]
			ug_pool = ["ov_hyalitecushion", "ov_hyalitecushion", "ov_nacrelily"]
			tree_step = 18.5; tree_prob = 0.58; max_tree_sl = 0.66; max_ug_sl = 0.70
			ug_step = 9.2; ug_prob = 0.60
			rad = 490.0; urad = 385.0
			sc_range = Vector2(0.84, 1.20)
		"upperbed":
			# +2,540 m Dfc Milk-Opal Subalpine Tarns: `cryospire` on cold moraine bars, `prismkrummholz` on headlands,
			# and first sheltered `nacrepagoda` along tarn outlets!
			tree_pool = ["prismkrummholz", "cryospire", "nacrepagoda"]
			ug_pool = ["ov_hyalitecushion", "ov_prismfern", "ov_nacrelily"]
			tree_step = 20.5; tree_prob = 0.52; max_tree_sl = 0.54; max_ug_sl = 0.58
			ug_step = 8.8; ug_prob = 0.62
		"middlebed":
			# +1,340 m Cfb Harlequin Sinter Lakes & Black-Opal Adits: `opalbark_hero` photonic groves, `sintercandelabra`
			# around steaming vents & geyserite dams, `nacrepagoda` by cascades, and `prismkrummholz` on basalt scarps!
			tree_pool = ["opalbark_hero", "opalbark_hero", "sintercandelabra", "nacrepagoda", "prismkrummholz"]
			ug_pool = ["ov_prismfern", "ov_nacrelily", "ov_nacrelily"]
			tree_step = 20.0; tree_prob = 0.56; max_tree_sl = 0.48; max_ug_sl = 0.54
			ug_step = 8.4; ug_prob = 0.66
		"lowerbed":
			# +275 m Cfa Fire-Opal Canyon Pools: lush `opalbark_hero`, `nacrepagoda`, and `sintercandelabra` on tuff sills!
			tree_pool = ["opalbark_hero", "nacrepagoda", "nacrepagoda", "sintercandelabra"]
			ug_pool = ["ov_prismfern", "ov_prismfern", "ov_nacrelily"]
			tree_step = 20.0; tree_prob = 0.56; max_tree_sl = 0.46; max_ug_sl = 0.52
			ug_step = 8.2; ug_prob = 0.68
		"riftmouth":
			# +60 m Af Opal Cataract Gorge & Xanadu Threshold: towering mist-drenched `nacrepagoda` & `opalbark_hero`!
			tree_pool = ["nacrepagoda", "nacrepagoda", "opalbark_hero", "prismkrummholz"]
			ug_pool = ["ov_prismfern", "ov_prismfern", "ov_nacrelily"]
			tree_step = 19.5; tree_prob = 0.58; max_tree_sl = 0.50; max_ug_sl = 0.56
			ug_step = 8.0; ug_prob = 0.70
			sc_range = Vector2(0.98, 1.30)
			is_climax = true

	var proto_xf: Dictionary = {}

	# A. All 5 Architectural Growth Stages + Conspecific Seed-Parent Dispersal Halos
	var i0 := int(floor((ctr.x - rad) / tree_step))
	var i1 := int(ceil((ctr.x + rad) / tree_step))
	var j0 := int(floor((ctr.y - rad) / tree_step))
	var j1 := int(ceil((ctr.y + rad) / tree_step))
	for j: int in range(j0, j1 + 1):
		for i: int in range(i0, i1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 8101) - 0.5) * 0.84) * tree_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 8147) - 0.5) * 0.84) * tree_step
			var d_ctr := Vector2(wx - ctr.x, wz - ctr.y).length()
			if d_ctr > rad or _on_glacier_ice(station_id, wx, wz, sampler):
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.22:
				continue
			var sl := float(sampler.call("slope", wx, wz))
			if sl > max_tree_sl:
				continue
			var grove_n := SamplerScript.vnoise2(wx * 0.022, wz * 0.022, 8209)
			var slope_fade := 1.0 - smoothstep(max_tree_sl * 0.64, max_tree_sl, sl)
			if SamplerScript.hash01(i, j, 8243) > tree_prob * (0.48 + 0.82 * grove_n) * slope_fade:
				continue
			var blocked := false
			for k: int in existing.size():
				var ec := existing[k]
				if (wx - ec.x) * (wx - ec.x) + (wz - ec.y) * (wz - ec.y) < 15.0:
					blocked = true
					break
			if blocked:
				continue

			var u_sp := SamplerScript.hash01(i, j, 8293)
			var sp_name := str(tree_pool[int(floor(u_sp * float(tree_pool.size()))) % tree_pool.size()])
			var moist := float(sampler.call("shore_moisture", wx, wz))
			if station_id == "glacier":
				sp_name = "prismkrummholz" if (sl > 0.28 and u_sp < 0.64) else "cryospire"
			elif station_id == "upperbed":
				if sl > 0.24:
					sp_name = "prismkrummholz"
				elif moist > 0.32:
					sp_name = "cryospire" if u_sp < 0.36 else "nacrepagoda"
				else:
					sp_name = "prismkrummholz" if u_sp < 0.64 else "opalbark_hero"
			elif station_id == "middlebed":
				# Warm sinter vents ((180,-360), (-330,-300), (760,-160)) & geyserite dam rims favour `sintercandelabra`!
				var near_vent := Vector2(wx - 180.0, wz + 360.0).length() < 135.0 or Vector2(wx + 330.0, wz + 300.0).length() < 110.0
				if near_vent or (moist > 0.24 and u_sp < 0.48):
					sp_name = "sintercandelabra"
				elif sl > 0.26:
					sp_name = "prismkrummholz"
				elif moist > 0.16 and u_sp > 0.62:
					sp_name = "nacrepagoda"
				else:
					sp_name = "opalbark_hero"
			elif station_id == "lowerbed":
				if sl > 0.26:
					sp_name = "sintercandelabra" if u_sp < 0.55 else "prismkrummholz"
				elif moist > 0.18:
					sp_name = "nacrepagoda" if u_sp < 0.62 else "sintercandelabra"
				else:
					sp_name = "opalbark_hero"
			elif station_id == "riftmouth":
				if sl > 0.28:
					sp_name = "prismkrummholz"
				else:
					sp_name = "nacrepagoda" if (moist > 0.14 or u_sp < 0.56) else "opalbark_hero"

			var r_stg := SamplerScript.hash01(i, j, 8317)
			var stg_name := "mature"
			if is_climax:
				var c_cov := float(sampler.call("canopy_cover", wx, wz))
				if c_cov < 0.45 and r_stg < 0.15:
					stg_name = "seedling" if r_stg < 0.07 else "sapling"
				elif r_stg < 0.31:
					stg_name = "juvenile"
				elif r_stg < 0.72:
					stg_name = "mature"
				else:
					stg_name = "veteran"
			else:
				if r_stg < 0.12:
					stg_name = "seedling"
				elif r_stg < 0.28:
					stg_name = "sapling"
				elif r_stg < 0.48:
					stg_name = "juvenile"
				elif r_stg < 0.80:
					stg_name = "mature"
				else:
					stg_name = "veteran"

			var is_near_hero := d_ctr <= 92.0
			var var_u := SamplerScript.hash01(i, j, 8353) if is_near_hero else (0.15 if SamplerScript.hash01(i, j, 8353) < 0.5 else 0.50)
			var pkey := OvOpalFlora.pick_stage_key(_opal_by_species, sp_name, stg_name, is_near_hero, var_u)
			var sc := lerpf(sc_range.x, sc_range.y, SamplerScript.hash01(i, j, 8377))
			var yaw := SamplerScript.hash01(i, j, 8419) * TAU
			var snrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.0)
			var tilt_k := 0.26 if sp_name in ["cryospire", "prismkrummholz"] else 0.15
			var sink := 0.03 if stg_name == "seedling" else (0.05 if stg_name == "sapling" else 0.09)
			_append_station_plant(proto_xf, pkey, wx, gh, wz, snrm, tilt_k, yaw,
				sc * (1.06 if stg_name == "veteran" else 1.0), sc, sink)
			stats["opal_trees"] = int(stats["opal_trees"]) + 1
			stg_tally[stg_name] = int(stg_tally[stg_name]) + 1

			# Conspecific seed-parent dispersal halo: 1-2 seedlings/saplings around near/mid mature & veteran parents
			if stg_name in ["mature", "veteran"] and d_ctr <= 185.0:
				var n_kids := (2 if (stg_name == "veteran" and SamplerScript.hash01(i, j, 8431) < 0.54) else 1) if not is_climax else (1 if SamplerScript.hash01(i, j, 8431) < 0.52 else 0)
				for ki in n_kids:
					var kaz := SamplerScript.hash01(i * 3 + ki, j * 5 + 1, 8461) * TAU
					var kdist := lerpf(2.5, 6.6, SamplerScript.hash01(i * 3 + ki, j * 5 + 2, 8467))
					var kx := wx + cos(kaz) * kdist
					var kz := wz + sin(kaz) * kdist
					if _on_glacier_ice(station_id, kx, kz, sampler):
						continue
					var kgh := float(sampler.call("terrain_h", kx, kz))
					var kwh := float(sampler.call("water_h", kx, kz))
					var ksl := float(sampler.call("slope", kx, kz))
					if kwh > kgh - 0.14 or ksl > max_tree_sl + 0.06:
						continue
					var k_stg := "seedling" if SamplerScript.hash01(i + ki, j, 8501) < 0.58 else "sapling"
					var k_pkey := OvOpalFlora.pick_stage_key(_opal_by_species, sp_name, k_stg, is_near_hero, 0.20)
					var k_sc := sc * lerpf(0.86, 1.12, SamplerScript.hash01(i + ki * 7, j, 8521))
					var k_nrm: Vector3 = sampler.call("terrain_normal", kx, kz, 1.5)
					_append_station_plant(proto_xf, k_pkey, kx, kgh, kz, k_nrm, tilt_k + 0.07,
						SamplerScript.hash01(i, j + ki * 11, 8537) * TAU, k_sc, k_sc, 0.03 if k_stg == "seedling" else 0.05)
					stats["opal_trees"] = int(stats["opal_trees"]) + 1
					stg_tally[k_stg] = int(stg_tally[k_stg]) + 1

	# B. Multi-Phase Opaline Ground Clusters (`ov_prismfern`, `ov_nacrelily`, `ov_hyalitecushion`)
	var ui0 := int(floor((ctr.x - urad) / ug_step))
	var ui1 := int(ceil((ctr.x + urad) / ug_step))
	var uj0 := int(floor((ctr.y - urad) / ug_step))
	var uj1 := int(ceil((ctr.y + urad) / ug_step))
	for j: int in range(uj0, uj1 + 1):
		for i: int in range(ui0, ui1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 8609) - 0.5) * 0.88) * ug_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 8627) - 0.5) * 0.88) * ug_step
			if Vector2(wx - ctr.x, wz - ctr.y).length() > urad or _on_glacier_ice(station_id, wx, wz, sampler):
				continue
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if wh > gh - 0.08:
				continue
			var sl := float(sampler.call("slope", wx, wz))
			if sl > max_ug_sl:
				continue
			var patch_n := SamplerScript.vnoise2(wx * 0.042, wz * 0.042, 8647)
			if SamplerScript.hash01(i, j, 8669) > ug_prob * smoothstep(0.24, 0.80, patch_n) * (1.0 - smoothstep(max_ug_sl * 0.65, max_ug_sl, sl)):
				continue
			var u_usp := SamplerScript.hash01(i, j, 8689)
			var usp_name := str(ug_pool[int(floor(u_usp * float(ug_pool.size()))) % ug_pool.size()])
			var ug_keys: Array = (_opal_by_species.get(usp_name, {}) as Dictionary).get("ug", [])
			if ug_keys.is_empty():
				continue
			var u_cg := SamplerScript.hash01(i, j, 8713)
			var stage_sc := lerpf(0.48, 0.72, u_cg / 0.28) if u_cg < 0.28 else (lerpf(0.78, 1.08, (u_cg - 0.28) / 0.46) if u_cg < 0.74 else lerpf(1.12, 1.38, (u_cg - 0.74) / 0.26))
			var snrm_u: Vector3 = sampler.call("terrain_normal", wx, wz, 1.5)
			var tilt_u := 0.40 if usp_name == "ov_hyalitecushion" else 0.28
			_append_station_plant(proto_xf, str(ug_keys[0]), wx, gh, wz, snrm_u, tilt_u, SamplerScript.hash01(i, j, 8737) * TAU, stage_sc, stage_sc, 0.04)
			stats["opal_clusters"] = int(stats["opal_clusters"]) + 1

	stats["stages"] = stg_tally

	# Consolidate into 1 MultiMesh per active (prototype, part) centered at its instance centroid (keeping total flora draws ~70
	# instead of 4x quadrant explosion), and cast directional shadows ONLY on solid near/mid trunk geometry (`pi == 0`).
	for pkey: String in proto_xf.keys():
		var xfs: Array = proto_xf[pkey]
		var cnt := xfs.size()
		if cnt <= 0 or not _opal_protos.has(pkey):
			continue
		var pr: Dictionary = _opal_protos[pkey]
		var is_tree := pkey.begins_with("0|")
		var is_young := pkey.contains("|s0|") or pkey.contains("|s1|")
		var is_hero_lod := pkey.ends_with("|h")
		var vis_end := (220.0 if is_young else 540.0) if is_tree else 260.0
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
			for idx_i: int in cnt:
				var lxf: Transform3D = xfs[idx_i]
				lxf.origin -= c_origin
				mm.set_instance_transform(idx_i, lxf)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_p%d" % [pkey.replace("|", "_"), pi]
			mmi.position = c_origin
			mmi.multimesh = mm
			mmi.material_override = mat
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if (is_tree and not is_young and is_hero_lod and pi == 0) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = vis_end
			_opal_root.add_child(mmi)
			pi += 1


## Monumental 1K `ov_glacier_ice.gdshader` calved glacier snout escarpment, overhanging snow-cornice, 48 m walkable
## conchoidal-scalloped blue-ice meltwater vault + crevasse skylight oculus, dark wet subglacial cobble bed,
## milky-turquoise meltwater stream, and tumbled angular blue calved ice blocks at Prism Glacier's central snout.
func _build_glacier_ice_portal(sampler: RefCounted, lib_dir: String) -> void:
	if _opal_root == null or sampler == null:
		return
	_opal_root.visible = true

	var ice_mat := ShaderMaterial.new()
	ice_mat.shader = GlacierIceShader
	var i_alb := _tex(lib_dir + "ice.clear/albedo.jpg", "albedo")
	var i_nrm := _tex(lib_dir + "ice.clear/normal.jpg", "normal")
	var i_rgh := _tex(lib_dir + "ice.clear/roughness.png", "data")
	var s_alb := _tex(lib_dir + "ice.glacier/albedo.jpg", "albedo")
	var s_nrm := _tex(lib_dir + "ice.glacier/normal.jpg", "normal")
	if i_alb != null:
		ice_mat.set_shader_parameter("ice_albedo_tex", i_alb)
		ice_mat.set_shader_parameter("has_ice_tex", true)
	if i_nrm != null:
		ice_mat.set_shader_parameter("ice_normal_tex", i_nrm)
	if i_rgh != null:
		ice_mat.set_shader_parameter("ice_rough_tex", i_rgh)
	if s_alb != null:
		ice_mat.set_shader_parameter("snow_albedo_tex", s_alb)
		ice_mat.set_shader_parameter("has_snow_tex", true)
	if s_nrm != null:
		ice_mat.set_shader_parameter("snow_normal_tex", s_nrm)
	ice_mat.set_shader_parameter("snow_tint", Vector3(0.80, 0.84, 0.89))
	ice_mat.set_shader_parameter("scallop_strength", 1.14)
	ice_mat.set_shader_parameter("transmission_gain", 1.18)

	# Build primary central walkable meltwater cave (`idx = 0`) and secondary southern snout portal (`idx = 1`)
	_build_single_glacier_cave(sampler, lib_dir, ice_mat, 0, true)
	_build_single_glacier_cave(sampler, lib_dir, ice_mat, 1, false)


static func _glacier_arch_h(pp: float, w_mouth: float, h_mouth: float) -> float:
	var q := absf(pp) / maxf(w_mouth, 0.1)
	if q >= 1.0:
		return 0.0
	# C1-smooth bell-arch (`da/dpp -> 0` at `q -> 1`) eliminates the two vertical specular creases flanking the cave mouth!
	var omq := maxf(0.0, 1.0 - q * q)
	var lean := 1.0 + 0.05 * (pp / maxf(w_mouth, 0.1))
	return h_mouth * (0.72 * pow(omq, 1.15) + 0.30 * pow(omq, 2.2)) * lean


static func _commit_indexed_glacier_mesh(V: PackedVector3Array, UV0: PackedVector2Array, UV2: PackedVector2Array,
		C: PackedColorArray, IDX: PackedInt32Array, flip_normals: bool = false) -> ArrayMesh:
	var nv := V.size()
	var N := PackedVector3Array()
	N.resize(nv)
	var nt := int(IDX.size() / 3)
	for t: int in nt:
		var i0 := IDX[t * 3]
		var i1 := IDX[t * 3 + 1]
		var i2 := IDX[t * 3 + 2]
		# Godot front-facing geometric normal is `(V[i2] - V[i0]).cross(V[i1] - V[i0])`
		var fn := (V[i2] - V[i0]).cross(V[i1] - V[i0])
		if flip_normals:
			fn = -fn
		N[i0] += fn
		N[i1] += fn
		N[i2] += fn
	var TANG := PackedFloat32Array()
	TANG.resize(nv * 4)
	for i: int in nv:
		var ni := N[i].normalized() if N[i].length_squared() > 1e-12 else Vector3.UP
		N[i] = ni
		var ref_axis := Vector3.FORWARD if absf(ni.y) > 0.92 else Vector3.UP
		var ti := ref_axis.cross(ni).normalized()
		TANG[i * 4] = ti.x
		TANG[i * 4 + 1] = ti.y
		TANG[i * 4 + 2] = ti.z
		TANG[i * 4 + 3] = 1.0
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TANGENT] = TANG
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_TEX_UV2] = UV2
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _build_single_glacier_cave(sampler: RefCounted, lib_dir: String, ice_mat: ShaderMaterial, idx: int, is_primary: bool) -> void:
	var site := _glacier_cave_site(sampler, idx)
	var flr := float(site["floor_y"]) - 0.35
	var r_cave := float(site["R"])
	var scale_k := r_cave / 16.0
	var w_mouth := 9.8 * scale_k
	var h_mouth := 10.6 * scale_k
	var notch_hw := float(site["notch_hw"])
	var w_span := 26.2 * scale_k
	var al_mouth := float(site["al_mouth"])
	var prof_l: Vector3 = site["prof_l"]
	var prof_r: Vector3 = site["prof_r"]
	var cx_s := float(site["cx"])
	var cz_s := float(site["cz"])
	var fwd_s: Vector2 = site["fwd"]
	var right_s: Vector2 = site["right"]

	var root := Node3D.new()
	root.name = "PrismGlacierSnoutCave_%d" % idx
	_opal_root.add_child(root)

	# --------------------------------------------------------------------------
	# 1. FLUSH CALVED GLACIER ESCARPMENT & SNOW-CORNICE PORTAL (LOCKED TO CLIFF!)
	# --------------------------------------------------------------------------
	var nu := 108 if is_primary else 64
	var nv := 36 if is_primary else 24
	var V_out := PackedVector3Array()
	var UV_out := PackedVector2Array()
	var UV2_out := PackedVector2Array()
	var C_out := PackedColorArray()
	var IDX_out := PackedInt32Array()

	for i: int in range(nu + 1):
		var fu := float(i) / float(nu)
		var u_sym := fu * 2.0 - 1.0
		var pp := w_span * signf(u_sym) * (0.42 * absf(u_sym) + 0.58 * pow(absf(u_sym), 1.85))
		var edge_k := smoothstep(w_span * 0.72, w_span, absf(pp))
		var in_arch := 1.0 if absf(pp) < w_mouth else 0.0
		var arch_lip_w := 1.0 - smoothstep(w_mouth * 0.88, w_mouth * 1.18, absf(pp))
		var arch_open := 1.0 - smoothstep(w_mouth * 0.82, w_mouth * 1.85, absf(pp))
		var a_h := _glacier_arch_h(pp, w_mouth, h_mouth)

		# Probe exact un-notched curved 3D heightmap cliff profile `(al_toe, al_crest, top_y)` at every lateral column!
		var col_prof := Vector3.ZERO
		if absf(pp) >= notch_hw:
			col_prof = _probe_unnotched_cliff(sampler, cx_s, cz_s, fwd_s, right_s, pp, flr + 0.35)
		else:
			col_prof = prof_l.lerp(prof_r, clampf((pp + notch_hw) / maxf(0.1, 2.0 * notch_hw), 0.0, 1.0))
		var col_toe := col_prof.x
		var col_crest := col_prof.y
		var col_roof_y := col_prof.z

		for j: int in range(nv + 1):
			var fv := float(j) / float(nv)
			var al := 0.0
			var yy := 0.0
			var snow_m := 0.0
			var depth_g := 0.5
			var silt_b := 0.0
			var sky_tr := 0.22
			var int_bleed := 0.0

			if fv <= 0.58:
				var t := fv / 0.58
				var flute := (SamplerScript.vnoise2(pp * 0.20 + float(idx) * 19.0, t * 4.0, 9103) - 0.5) * 1.15 * arch_open
				# Follow the true curved heightmap cliff (`col_toe -> col_crest`), adding relief ONLY around the portal brow & cornice!
				var al_nat := lerpf(col_toe, col_crest, pow(t, 0.86))
				var cornice_overhang := arch_open * smoothstep(0.68, 0.96, t) * (1.0 - smoothstep(0.96, 1.0, t) * 0.22) * 1.85
				var brow_overhang := arch_open * (1.0 - smoothstep(0.0, 0.38, t)) * (1.1 + 0.35 * sin(pp * 1.6))
				# At the outer feather collar (`edge_k`), tuck `-0.60 m` into the real `Terrain` cliff so there is ZERO protruding patch!
				al = al_nat + cornice_overhang + brow_overhang + flute * sin(t * PI) + 0.28 * (1.0 - edge_k) - 0.62 * edge_k

				var wp_probe := _cave_to_world(site, al, pp, 0.0)
				var ter_base := float(sampler.call("terrain_h", wp_probe.x, wp_probe.z))
				var icicle_wave := 0.5 + 0.32 * cos(pp * 3.8) + 0.18 * sin(pp * 8.4 + 1.1)
				var rime_fringe := arch_lip_w * (1.0 - t) * (-0.36 * icicle_wave * pow(maxf(0.0, 1.0 - pow(minf(1.0, absf(pp) / maxf(w_mouth, 0.1)), 2.0)), 1.35))
				var ground_base_y := flr - 1.35
				var arch_lift := maxf(0.0, (flr + a_h + rime_fringe) - ground_base_y) * arch_lip_w
				var crest_swell := arch_open * (0.65 + 0.35 * SamplerScript.vnoise2(pp * 0.11, 4.3, 9151)) * (1.0 - edge_k)
				var top_y := lerpf(col_roof_y + crest_swell, maxf(ter_base, col_roof_y) - 0.18, edge_k)

				yy = lerpf(ground_base_y, top_y, pow(t, 0.88)) + arch_lift * pow(1.0 - t, 2.35)
				var cornice_snow := smoothstep(0.78 - 0.10 * SamplerScript.vnoise2(pp * 0.16, 2.1, 9161), 0.94, t)
				var drift_h := (0.09 + 0.09 * SamplerScript.vnoise2(pp * 0.09, 6.4, 9173)) * (1.0 - arch_open * 0.70)
				var drift_snow := (1.0 - in_arch) * (1.0 - smoothstep(drift_h * 0.35, maxf(0.05, drift_h), t))
				var brow_rime := arch_open * (1.0 - smoothstep(0.0, 0.15, t)) * smoothstep(0.36 * h_mouth, 0.86 * h_mouth, a_h) * 0.86
				snow_m = clampf(maxf(cornice_snow, maxf(drift_snow, brow_rime)), 0.0, 1.0)
				depth_g = clampf(lerpf(0.82, 0.16, t) * (1.0 - in_arch * (1.0 - t) * 0.25), 0.10, 0.94)
				silt_b = clampf((1.0 - arch_open * 0.80) * smoothstep(0.05, 0.15, t) * (1.0 - smoothstep(0.20, 0.36, t)) * 0.35, 0.0, 1.0)
				sky_tr = clampf(0.20 + 0.48 * arch_open * (1.0 - smoothstep(0.0, 0.30, t)) + 0.20 * smoothstep(0.70, 0.96, t), 0.12, 0.88)
				int_bleed = arch_lip_w * in_arch * (1.0 - smoothstep(0.0, 0.10, t)) * 0.22
			else:
				var tr := (fv - 0.58) / 0.42
				al = lerpf(col_crest, col_crest - 46.0, tr)
				var wp_r := _cave_to_world(site, al, pp, 0.0)
				var ter_r := float(sampler.call("terrain_h", wp_r.x, wp_r.z))
				var un_y := ter_r
				if absf(pp) < notch_hw:
					var pl_r := _cave_to_world(site, al, -notch_hw, 0.0)
					var pr_r := _cave_to_world(site, al, notch_hw, 0.0)
					un_y = maxf(ter_r, lerpf(float(sampler.call("terrain_h", pl_r.x, pl_r.z)), float(sampler.call("terrain_h", pr_r.x, pr_r.z)), (pp + notch_hw) / maxf(0.1, 2.0 * notch_hw)))
				var dune := (SamplerScript.vnoise2(pp * 0.07, al * 0.07, 9187) - 0.5) * 0.40 * (1.0 - tr) * arch_open
				var crest_carry := (1.0 - tr) * arch_open * (0.65 + 0.35 * SamplerScript.vnoise2(pp * 0.11, 4.3, 9151)) * (1.0 - edge_k)
				var perim_blend := maxf(edge_k, smoothstep(0.68, 1.0, tr))
				yy = lerpf(un_y + crest_carry + dune + 0.10, ter_r - 0.26, perim_blend)
				snow_m = 1.0
				depth_g = 0.12
				silt_b = 0.0
				sky_tr = 0.15
				int_bleed = 0.0

			var wp := _cave_to_world(site, al, pp, yy)
			V_out.append(wp)
			UV_out.append(Vector2((pp + w_span) * 0.12, (yy - flr) * 0.12))
			UV2_out.append(Vector2(sky_tr, int_bleed))
			C_out.append(Color(snow_m, depth_g, silt_b, 1.0))

	for i: int in nu:
		for j: int in nv:
			var a := i * (nv + 1) + j
			var b := a + (nv + 1)
			var c := b + 1
			var d := a + 1
			IDX_out.append(a); IDX_out.append(d); IDX_out.append(b)
			IDX_out.append(b); IDX_out.append(d); IDX_out.append(c)

	var cliff_mesh := _commit_indexed_glacier_mesh(V_out, UV_out, UV2_out, C_out, IDX_out, false)
	var cliff_mi := MeshInstance3D.new()
	cliff_mi.name = "GlacierSnoutEscarpment"
	cliff_mi.mesh = cliff_mesh
	cliff_mi.material_override = ice_mat
	cliff_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(cliff_mi)
	if is_primary:
		cliff_mi.create_trimesh_collision()

	# --------------------------------------------------------------------------
	# 2. 48.5 M WINDING CONCHOIDAL-SCALLOPED WALKABLE BLUE-ICE VAULT + OCULUS
	# --------------------------------------------------------------------------
	var nr := 56 if is_primary else 26
	var na := 84 if is_primary else 40
	var tunnel_len := 48.5 if is_primary else 28.0
	var V_in := PackedVector3Array()
	var UV_in := PackedVector2Array()
	var UV2_in := PackedVector2Array()
	var C_in := PackedColorArray()
	var IDX_in := PackedInt32Array()

	for r: int in range(nr + 1):
		var s := float(r) / float(nr)
		var al_base := al_mouth - s * tunnel_len
		var close_k := 1.0 - 0.78 * smoothstep(0.86, 1.0, s)
		var chamber_swell := 1.0 + (0.14 * exp(-pow((s - 0.62) / 0.14, 2.0)) if is_primary else 0.0)
		var taper := (1.0 - 0.28 * s * s) * close_k * chamber_swell
		var meander := _glacier_stream_meander(al_base, al_mouth, is_primary)
		var oculus_w := exp(-pow((s - 0.63) / 0.085, 2.0)) if is_primary else 0.0

		for a: int in range(na + 1):
			var fa := float(a) / float(na)
			var ang := lerpf(-0.16, PI + 0.16, fa)
			var ca := cos(ang)
			var sa := maxf(-0.20, sin(ang))

			var sc_env := smoothstep(0.0, 0.10, s)
			var cup1 := absf(sin(ang * 5.0 + s * 11.5) * cos(ang * 3.0 - s * 8.0))
			var cup2 := absf(sin(ang * 9.5 - s * 16.5 + 1.3))
			var scallop_r := 1.0 + sc_env * (0.082 * (cup1 - 0.45) + 0.042 * (cup2 - 0.45))

			var pp_loc := ca * w_mouth * taper * scallop_r
			var pp := meander + pp_loc
			var col_p_a := prof_l.lerp(prof_r, clampf((pp + notch_hw) / maxf(0.1, 2.0 * notch_hw), 0.0, 1.0))
			var arch_y_0 := _glacier_arch_h(clampf(ca * w_mouth, -w_mouth * 0.999, w_mouth * 0.999), w_mouth, h_mouth)
			var icicle_w0 := 0.5 + 0.32 * cos(pp_loc * 3.8) + 0.18 * sin(pp_loc * 8.4 + 1.1)
			var rime_lip0 := (1.0 - smoothstep(0.0, 0.06, s)) * (-0.36 * icicle_w0 * pow(maxf(0.0, 1.0 - ca * ca), 1.35))
			var crown_focus := pow(maxf(0.0, sa), 3.2)
			var oculus_lift := oculus_w * crown_focus * 8.6
			var yy := flr + (arch_y_0 * taper * scallop_r + rime_lip0 if sa >= 0.0 else sa * 2.0) + oculus_lift

			var arch_open_v := 1.0 - smoothstep(w_mouth * 0.82, w_mouth * 1.85, absf(pp))
			var al_mouth_ring := col_p_a.x + 0.35 + arch_open_v * (1.1 + 0.35 * sin(pp * 1.6))
			var al := lerpf(al_mouth_ring, al_base, smoothstep(0.0, 0.12, s)) - 0.95 * sin(ang * 2.0) * sc_env * (1.0 - s * 0.5)
			var wp := _cave_to_world(site, al, pp, yy)

			var mouth_light := exp(-s * 3.4)
			var oculus_light := oculus_w * (0.45 + 0.55 * crown_focus)
			var sky_tr := clampf(maxf(mouth_light * 0.92, oculus_light * 0.96) + 0.12, 0.12, 0.98)
			var opt_d := clampf(lerpf(0.36, 0.96, smoothstep(0.0, 0.34, s)) * (1.0 - oculus_w * crown_focus * 0.68), 0.22, 0.98)
			var frost_lip := (1.0 - smoothstep(0.0, 0.045, s)) * pow(maxf(0.0, sa), 1.5) * 0.68 + oculus_w * pow(crown_focus, 2.0) * 0.55
			var basal_silt := clampf((1.0 - smoothstep(0.0, 0.28, maxf(0.0, sa))) * smoothstep(0.14, 0.48, s) * 0.48, 0.0, 1.0)
			var int_k := clampf(0.22 + 0.78 * smoothstep(0.0, 0.085, s), 0.22, 1.0)

			V_in.append(wp)
			UV_in.append(Vector2(fa * 6.0, s * 9.0))
			UV2_in.append(Vector2(sky_tr, int_k))
			C_in.append(Color(frost_lip, opt_d, basal_silt, 1.0))

	for r: int in nr:
		for a: int in na:
			var p0 := r * (na + 1) + a
			var p1 := p0 + 1
			var p2 := p0 + (na + 1) + 1
			var p3 := p0 + (na + 1)
			IDX_in.append(p0); IDX_in.append(p1); IDX_in.append(p3)
			IDX_in.append(p1); IDX_in.append(p2); IDX_in.append(p3)

	var vault_mesh := _commit_indexed_glacier_mesh(V_in, UV_in, UV2_in, C_in, IDX_in, false)
	var vault_mi := MeshInstance3D.new()
	vault_mi.name = "ScallopedBlueIceVault"
	vault_mi.mesh = vault_mesh
	vault_mi.material_override = ice_mat
	vault_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(vault_mi)
	if is_primary:
		vault_mi.create_trimesh_collision()

	if not is_primary:
		return

	# --------------------------------------------------------------------------
	# 3. SUBGLACIAL SKY-TRANSMITTANCE BOUNCE LIGHTS
	# --------------------------------------------------------------------------
	var light_specs := [
		[al_mouth - 9.0, 0.4, 5.4, Color(0.14, 0.70, 0.98), 0.95, 22.0],
		[al_mouth - 22.5, 1.5, 5.2, Color(0.06, 0.56, 0.96), 1.15, 22.0],
		[al_mouth - 31.5, 2.6, 8.8, Color(0.32, 0.82, 1.00), 1.48, 24.0],
	]
	for li: int in light_specs.size():
		var ls: Array = light_specs[li]
		var ol := OmniLight3D.new()
		ol.name = "SubglacialIceGlow_%d" % li
		ol.position = _cave_to_world(site, float(ls[0]), float(ls[1]), flr + float(ls[2]))
		ol.light_color = ls[3] as Color
		ol.light_energy = float(ls[4])
		ol.omni_range = float(ls[5])
		ol.omni_attenuation = 1.35
		ol.shadow_enabled = false
		root.add_child(ol)

	# --------------------------------------------------------------------------
	# 4. SUBGLACIAL WET DARK COBBLE FLOOR & 3D BASALT BOULDERS (CAVE + PORTAL BAR)
	# --------------------------------------------------------------------------
	var ns_bed := 42
	var nw_bed := 12
	var V_bed := PackedVector3Array()
	var UV_bed := PackedVector2Array()
	var UV2_bed := PackedVector2Array()
	var C_bed := PackedColorArray()
	var IDX_bed := PackedInt32Array()

	for si: int in range(ns_bed + 1):
		var fs := float(si) / float(ns_bed)
		var al := lerpf(al_mouth - 46.5, al_mouth + 13.5, fs)
		var meander := _glacier_stream_meander(al, al_mouth, true)
		var fan_taper := 1.0 - 0.68 * smoothstep(al_mouth + 0.5, al_mouth + 13.5, al)
		var half_w := 10.6 * fan_taper
		var out_blend := smoothstep(al_mouth - 0.5, al_mouth + 6.5, al)
		var cave_bed_y := (flr + 0.48) - 0.008 * maxf(0.0, al - (al_mouth - 46.5))
		for wi: int in range(nw_bed + 1):
			var fw := float(wi) / float(nw_bed)
			var lat := (fw * 2.0 - 1.0)
			var pp := meander + lat * half_w
			var wp0 := _cave_to_world(site, al, pp, 0.0)
			var gh_raw := float(sampler.call("terrain_h", wp0.x, wp0.z))
			var gh := minf(flr + 0.55, gh_raw) if al < al_mouth + 11.0 else gh_raw
			var ref_y := lerpf(cave_bed_y, gh + 0.14, out_blend)
			var channel_dip := -0.22 * (1.0 - smoothstep(0.0, 0.42, absf(lat)))
			var bar_swell := 0.14 * smoothstep(0.24, 0.60, absf(lat)) * (1.0 - smoothstep(0.74, 1.0, absf(lat)))
			var snow_tuck := -0.46 * smoothstep(0.74, 1.0, absf(lat)) - 0.56 * smoothstep(al_mouth + 6.0, al_mouth + 13.5, al)
			var cobble_rip := (SamplerScript.vnoise2(wp0.x * 0.90, wp0.z * 0.90, 9241) - 0.5) * 0.09 * (1.0 - absf(lat) * 0.4)
			var yy := ref_y + channel_dip + bar_swell + snow_tuck + cobble_rip
			V_bed.append(Vector3(wp0.x, yy, wp0.z))
			UV_bed.append(Vector2(wp0.x * 0.48, wp0.z * 0.48))
			UV2_bed.append(Vector2.ZERO)
			var wet_glint := 0.036 + 0.022 * smoothstep(0.45, 0.85, SamplerScript.vnoise2(wp0.x * 0.65, wp0.z * 0.65, 9257))
			C_bed.append(Color(wet_glint, wet_glint * 1.12, wet_glint * 1.32, 1.0))

	for si: int in ns_bed:
		for wi: int in nw_bed:
			var a := si * (nw_bed + 1) + wi
			var b := a + (nw_bed + 1)
			var c := b + 1
			var d := a + 1
			IDX_bed.append(a); IDX_bed.append(b); IDX_bed.append(d)
			IDX_bed.append(b); IDX_bed.append(c); IDX_bed.append(d)

	for ri_b: int in 34:
		var r0 := SamplerScript.hash01(ri_b, 1, 9511)
		var r1 := SamplerScript.hash01(ri_b, 2, 9521)
		var r2 := SamplerScript.hash01(ri_b, 3, 9533)
		var r3 := SamplerScript.hash01(ri_b, 4, 9547)
		var al_r := lerpf(al_mouth - 39.0, al_mouth + 8.5, r0)
		var m_r := _glacier_stream_meander(al_r, al_mouth, true)
		var side_r := -1.0 if (ri_b % 2 == 0) else 1.0
		var off_r := lerpf(2.1, 6.8, r1) * (1.0 - 0.35 * smoothstep(al_mouth + 1.0, al_mouth + 9.0, al_r))
		var pp_r := m_r + side_r * off_r
		var wp_r0 := _cave_to_world(site, al_r, pp_r, 0.0)
		var r_sz := lerpf(0.32, 1.25, pow(r2, 1.6))
		var r_dims := Vector3(r_sz * lerpf(0.85, 1.35, r3), r_sz * lerpf(0.42, 0.74, r1), r_sz * lerpf(0.80, 1.28, r0))
		var gy_r := _glacier_min_footprint_y(sampler, site, al_r, pp_r, maxf(r_dims.x, r_dims.z) * 0.42)
		var r_ctr := Vector3(wp_r0.x, gy_r + r_dims.y * 0.14, wp_r0.z)
		var r_rot := Vector3((r1 - 0.5) * 0.22, r3 * TAU, (r2 - 0.5) * 0.22)
		_append_calved_ice_block(V_bed, UV_bed, UV2_bed, C_bed, IDX_bed, r_ctr, r_dims, r_rot, 0.0, 0.05, 0.0, 9600 + ri_b * 13)
		var v_end := V_bed.size()
		for vk: int in range(v_end - 30, v_end):
			C_bed[vk] = Color(0.045, 0.052, 0.064, 1.0)

	var bed_mesh := _commit_indexed_glacier_mesh(V_bed, UV_bed, UV2_bed, C_bed, IDX_bed, false)
	var bed_mat := StandardMaterial3D.new()
	bed_mat.vertex_color_use_as_albedo = true
	bed_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	var b_alb := _tex(lib_dir + "rock.basalt.titanium/albedo.jpg", "albedo")
	var b_nrm := _tex(lib_dir + "rock.basalt.titanium/normal.jpg", "normal")
	var b_rgh := _tex(lib_dir + "rock.basalt.titanium/roughness.png", "data")
	if b_alb != null:
		bed_mat.albedo_texture = b_alb
	if b_nrm != null:
		bed_mat.normal_enabled = true
		bed_mat.normal_texture = b_nrm
		bed_mat.normal_scale = 1.40
	if b_rgh != null:
		bed_mat.roughness_texture = b_rgh
	bed_mat.roughness = 0.20
	bed_mat.metallic = 0.05
	var bed_mi := MeshInstance3D.new()
	bed_mi.name = "SubglacialWetCobbleBed"
	bed_mi.mesh = bed_mesh
	bed_mi.material_override = bed_mat
	root.add_child(bed_mi)

	# --------------------------------------------------------------------------
	# 5. MEANDERING SNOW-BANKED MILKY-TURQUOISE MELTWATER STREAM INTO THE LAKE
	# --------------------------------------------------------------------------
	var ns_str := 84
	var nw_str := 8
	var V_str := PackedVector3Array()
	var UV_str := PackedVector2Array()
	var UV2_str := PackedVector2Array()
	var C_str := PackedColorArray()
	var IDX_str := PackedInt32Array()
	var prev_wy := 1e9
	for si: int in range(ns_str + 1):
		var fs := float(si) / float(ns_str)
		var al := lerpf(al_mouth - 42.0, 134.0, fs)
		var meander := _glacier_stream_meander(al, al_mouth, true)
		var str_hw := lerpf(2.2, 4.3, smoothstep(al_mouth - 6.0, 118.0, al)) + 0.45 * sin(al * 0.19) * smoothstep(al_mouth + 2.0, al_mouth + 18.0, al)
		var p_ctr := _cave_to_world(site, al, meander, 0.0)
		var gh_c := float(sampler.call("terrain_h", p_ctr.x, p_ctr.z))
		var wh_c := float(sampler.call("water_h", p_ctr.x, p_ctr.z))
		var cave_w_y := (flr + 0.40) - 0.008 * maxf(0.0, al - (al_mouth - 46.5))
		var out_w_y := gh_c - 0.11
		if wh_c > gh_c - 0.25:
			out_w_y = lerpf(out_w_y, wh_c - 0.05, smoothstep(-0.25, 0.35, wh_c - gh_c))
		var ref_y := lerpf(cave_w_y, out_w_y, smoothstep(al_mouth - 0.5, al_mouth + 7.0, al))
		var wy := minf(prev_wy - 0.0004, ref_y)
		prev_wy = wy
		var on_snow_apron := smoothstep(al_mouth + 5.0, al_mouth + 16.0, al) * (1.0 - smoothstep(116.0, 130.0, al))
		for wi: int in range(nw_str + 1):
			var fw := float(wi) / float(nw_str)
			var lat := fw * 2.0 - 1.0
			var pp := meander + lat * str_hw
			var wp_s := _cave_to_world(site, al, pp, wy - 0.12 * lat * lat)
			V_str.append(wp_s)
			UV_str.append(Vector2(fw * 2.0, al * 0.22))
			UV2_str.append(Vector2.ZERO)
			var riffle := smoothstep(0.40, 0.78, SamplerScript.vnoise2(wp_s.x * 0.55, wp_s.z * 0.55, 9277)) * (1.0 - absf(lat) * 0.45)
			var slush_edge := smoothstep(0.66, 0.96, absf(lat)) * on_snow_apron
			var c_wat := Color(0.20, 0.60, 0.70, 0.90).lerp(Color(0.74, 0.92, 0.96, 0.94), riffle * 0.58)
			c_wat = c_wat.lerp(Color(0.80, 0.85, 0.91, 0.96), slush_edge * 0.85)
			C_str.append(c_wat)

	for si: int in ns_str:
		for wi: int in nw_str:
			var a := si * (nw_str + 1) + wi
			var b := a + (nw_str + 1)
			var c := b + 1
			var d := a + 1
			IDX_str.append(a); IDX_str.append(b); IDX_str.append(d)
			IDX_str.append(b); IDX_str.append(c); IDX_str.append(d)

	var str_mesh := _commit_indexed_glacier_mesh(V_str, UV_str, UV2_str, C_str, IDX_str, false)
	var str_mat := StandardMaterial3D.new()
	str_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	str_mat.vertex_color_use_as_albedo = true
	str_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.92)
	var w_nrm := _tex(lib_dir + "ice.clear/normal.jpg", "normal")
	if w_nrm != null:
		str_mat.normal_enabled = true
		str_mat.normal_texture = w_nrm
		str_mat.normal_scale = 0.34
	str_mat.roughness = 0.05
	str_mat.metallic = 0.06
	var str_mi := MeshInstance3D.new()
	str_mi.name = "SubglacialMeltwaterStream"
	str_mi.mesh = str_mesh
	str_mi.material_override = str_mat
	root.add_child(str_mi)

	# --------------------------------------------------------------------------
	# 6. 50 TUMBLED ANGULAR TRANSLUCENT BLUE CALVED ICE BLOCKS (1 DRAW CALL)
	# --------------------------------------------------------------------------
	var V_blk := PackedVector3Array()
	var UV_blk := PackedVector2Array()
	var UV2_blk := PackedVector2Array()
	var C_blk := PackedColorArray()
	var IDX_blk := PackedInt32Array()

	_append_calved_ice_block(V_blk, UV_blk, UV2_blk, C_blk, IDX_blk,
		_cave_to_world(site, al_mouth - 31.0, 2.5, flr + 0.55), Vector3(2.8, 1.55, 2.4), Vector3(0.08, 0.5, -0.06), 0.72, 0.28, 0.88, 9301)

	for bi: int in 50:
		var h0 := SamplerScript.hash01(bi, 1, 9311)
		var h1 := SamplerScript.hash01(bi, 2, 9323)
		var h2 := SamplerScript.hash01(bi, 3, 9337)
		var h3 := SamplerScript.hash01(bi, 4, 9349)
		var al_b := lerpf(al_mouth - 15.0, al_mouth + 33.5, pow(h0, 1.08))
		var m_ctr := _glacier_stream_meander(al_b, al_mouth, true)
		var bank_sign := -1.0 if (bi % 2 == 0) else 1.0
		var bank_off := lerpf(2.3, 9.6, h1) * (0.72 if al_b < al_mouth - 0.5 else 1.0)
		var pp_b := m_ctr + bank_sign * bank_off
		if al_b < al_mouth and absf(pp_b - m_ctr) > w_mouth * 0.76:
			pp_b = m_ctr + bank_sign * w_mouth * 0.68
		var sz := lerpf(0.36, 2.05, pow(h2, 1.48)) * (0.72 if al_b > al_mouth + 14.0 else 1.0)
		var dims := Vector3(sz * lerpf(0.78, 1.34, h3), sz * lerpf(0.52, 0.94, h1), sz * lerpf(0.74, 1.28, h0))
		var wp_b0 := _cave_to_world(site, al_b, pp_b, 0.0)
		var gy_b := _glacier_min_footprint_y(sampler, site, al_b, pp_b, maxf(dims.x, dims.z) * 0.44)
		var ctr_b := Vector3(wp_b0.x, gy_b + dims.y * 0.14, wp_b0.z)
		var rot_b := Vector3((h1 - 0.5) * 0.24, h3 * TAU, (h2 - 0.5) * 0.24)
		var snow_cap := clampf(smoothstep(al_mouth - 1.0, al_mouth + 11.0, al_b) * lerpf(0.10, 0.48, h2), 0.0, 0.55)
		var opt_b := lerpf(0.18, 0.74, h3)
		var tr_b := lerpf(0.68, 0.94, 1.0 - opt_b * 0.5)
		_append_calved_ice_block(V_blk, UV_blk, UV2_blk, C_blk, IDX_blk, ctr_b, dims, rot_b, snow_cap, opt_b, tr_b, 9400 + bi * 17)

	var blk_mesh := _commit_indexed_glacier_mesh(V_blk, UV_blk, UV2_blk, C_blk, IDX_blk, false)
	var blk_mi := MeshInstance3D.new()
	blk_mi.name = "CalvedBlueIceBlocks"
	blk_mi.mesh = blk_mesh
	blk_mi.material_override = ice_mat
	blk_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(blk_mi)


static func _append_calved_ice_block(V: PackedVector3Array, UV0: PackedVector2Array, UV2: PackedVector2Array,
		C: PackedColorArray, IDX: PackedInt32Array, ctr: Vector3, dims: Vector3, eul: Vector3,
		snow_top: float, opt_depth: float, sky_tr: float, seed_i: int) -> void:
	# Watertight faceted conchoidal-chipped polyhedral glacier ice block with deep buried plinth (`-0.68 * dims.y`) so zero daylight ever shows underneath!
	var bas := Basis.from_euler(eul)
	var ns := 7
	var b0 := V.size()
	var ring_y := [-0.68, -0.06, 0.34, 0.52]
	var ring_r := [0.92, 1.04, 0.84, 0.36]
	var nr_b := ring_y.size()
	for ri: int in nr_b:
		var ry := float(ring_y[ri])
		var rr_k := float(ring_r[ri])
		for si: int in ns:
			var ang := float(si) * TAU / float(ns) + float(ri) * 0.16
			var j0 := 0.78 + 0.42 * SamplerScript.hash01(si + ri * 7, seed_i, 31)
			var j1 := 0.0 if ri == 0 else (SamplerScript.hash01(si * 3 + ri, seed_i, 47) - 0.5) * 0.14
			var lp := Vector3(cos(ang) * dims.x * 0.5 * rr_k * j0, (ry + j1) * dims.y, sin(ang) * dims.z * 0.5 * rr_k * j0)
			var wp := ctr + bas * lp
			V.append(wp)
			UV0.append(Vector2(wp.x * 0.35 + wp.z * 0.25, wp.y * 0.35))
			UV2.append(Vector2(sky_tr, 0.15))
			var is_top := smoothstep(0.15, 0.45, ry)
			C.append(Color(snow_top * is_top, opt_depth * (1.08 - 0.28 * is_top), 0.0, 1.0))
	var top_idx := V.size()
	var wp_top := ctr + bas * Vector3(0.0, dims.y * 0.54, 0.0)
	V.append(wp_top)
	UV0.append(Vector2(wp_top.x * 0.35, wp_top.z * 0.35))
	UV2.append(Vector2(sky_tr, 0.10))
	C.append(Color(snow_top, opt_depth * 0.75, 0.0, 1.0))
	var bot_idx := V.size()
	var wp_bot := ctr + bas * Vector3(0.0, -dims.y * 0.72, 0.0)
	V.append(wp_bot)
	UV0.append(Vector2(wp_bot.x * 0.35, wp_bot.z * 0.35))
	UV2.append(Vector2(sky_tr, 0.10))
	C.append(Color(0.0, opt_depth, 0.0, 1.0))

	for ri: int in (nr_b - 1):
		for si: int in ns:
			var s_next := (si + 1) % ns
			var a := b0 + ri * ns + si
			var b := b0 + ri * ns + s_next
			var c := b0 + (ri + 1) * ns + s_next
			var d := b0 + (ri + 1) * ns + si
			IDX.append(a); IDX.append(b); IDX.append(d)
			IDX.append(b); IDX.append(c); IDX.append(d)
	var last_r := b0 + (nr_b - 1) * ns
	for si: int in ns:
		var s_next := (si + 1) % ns
		IDX.append(last_r + si)
		IDX.append(last_r + s_next)
		IDX.append(top_idx)
		IDX.append(b0 + s_next)
		IDX.append(b0 + si)
		IDX.append(bot_idx)


# ==============================================================================
# 4. GEOMETRY & PBR MATERIAL HELPERS
# ==============================================================================

static func _build_unit_nacre_lotus_cup() -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	var whorls := [
		[Vector3(0.0, -0.10, 0.0), 0.64, 0.24, 8, 0.0, Color(1.12, 0.98, 0.84), Color(0.86, 1.04, 1.12)],
		[Vector3(0.0, -0.04, 0.0), 0.45, 0.36, 6, 0.39, Color(1.18, 0.96, 0.78), Color(1.06, 0.92, 1.14)],
	]
	for w_v: Variant in whorls:
		var w: Array = w_v
		var ctr: Vector3 = w[0]
		var rad := float(w[1])
		var lift := float(w[2])
		var ns := int(w[3])
		var ph := float(w[4])
		var c_ctr: Color = w[5]
		var c_rim: Color = w[6]
		var b0 := V.size()
		V.append(ctr)
		N.append(Vector3.UP)
		UV0.append(LOTUS_CELL.position + LOTUS_CELL.size * 0.5)
		C.append(c_ctr)
		for k: int in ns:
			var a := ph + float(k) * TAU / float(ns)
			var ca := cos(a)
			var sa := sin(a)
			var dir := Vector3(ca, 0.0, sa)
			var wave := 0.88 + 0.24 * float(k & 1)
			V.append(ctr + dir * rad + Vector3.UP * (lift * wave))
			N.append((Vector3.UP * 0.80 + dir * 0.36).normalized())
			UV0.append(LOTUS_CELL.position + LOTUS_CELL.size * Vector2(0.5 + 0.49 * ca, 0.5 + 0.49 * sa))
			C.append(c_rim)
		for k: int in ns:
			IDX.append(b0)
			IDX.append(b0 + 1 + k)
			IDX.append(b0 + 1 + ((k + 1) % ns))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return KratorCook.cook_mesh(m)


static func _build_unit_smooth_dome() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 10
	var segs := 18
	var r_base := 0.86
	for r: int in rings:
		var phi0 := lerpf(-0.42 * PI, 0.50 * PI, float(r) / float(rings))
		var phi1 := lerpf(-0.42 * PI, 0.50 * PI, float(r + 1) / float(rings))
		for s: int in segs:
			var a0 := float(s) / float(segs) * TAU
			var a1 := float(s + 1) / float(segs) * TAU
			var pts: Array[Vector3] = []
			var nrms: Array[Vector3] = []
			var uvs: Array[Vector2] = []
			for pair_p: Array in [[phi0, a0], [phi0, a1], [phi1, a0], [phi1, a1]]:
				var ph := float(pair_p[0])
				var az := float(pair_p[1])
				var dir := Vector3(cos(ph) * cos(az), sin(ph) * 0.92, cos(ph) * sin(az))
				var lobe := 1.0 + 0.055 * sin(az * 3.0 + ph * 2.2) + 0.035 * cos(az * 5.0 - ph * 3.0)
				pts.append(dir * (r_base * lobe))
				nrms.append(dir.normalized())
				uvs.append(Vector2(az / TAU, (ph + 0.5 * PI) / PI))
			for idx_t: int in [0, 1, 3, 0, 3, 2]:
				st.set_normal(nrms[idx_t])
				st.set_uv(uvs[idx_t])
				st.set_color(Color.WHITE)
				st.add_vertex(pts[idx_t])
	return KratorCook.cook_mesh(st.commit())


static func _build_photonic_broad_clump(_src: ArrayMesh) -> ArrayMesh:
	var B := OvOpalFlora._new_buf()
	var n_cards := 5
	for k: int in n_cards:
		var az := float(k) * TAU / float(n_cards) + 0.37
		var elev := 0.24 if (k % 2 == 0) else 0.44
		var out_d := Vector3(cos(az) * cos(elev), sin(elev), sin(az) * cos(elev)).normalized()
		var stem := -out_d * 0.28 + Vector3(0.0, -0.05 + 0.04 * float(k % 2), 0.0)
		OvOpalFlora._add_cambered_quad_uv4(B, stem, out_d, Vector3.UP, 0.98, 1.06, 0.20,
			OvOpalFlora.PHOTONIC_QUADS[k % 3], Color(0.84, 0.98, 0.96, 1.0), Color(1.06, 0.94, 1.10, 1.0))
	return OvOpalFlora._commit_mesh(B, false)


static func _stretch_unit_ribbon(src: ArrayMesh) -> ArrayMesh:
	if src.get_surface_count() == 0:
		return src
	var arr := src.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array):
		return src
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var UV0: PackedVector2Array = (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).duplicate()
	if V.size() != UV0.size() or V.is_empty():
		return src
	var y_min := 1e9
	var y_max := -1e9
	for v: Vector3 in V:
		y_min = minf(y_min, v.y)
		y_max = maxf(y_max, v.y)
	var span := maxf(y_max - y_min, 0.01)
	for i: int in V.size():
		var t_down := clampf((y_max - V[i].y) / span, 0.0, 1.0)
		UV0[i].y = lerpf(0.01, 0.99, t_down)
	var new_arr := arr.duplicate()
	new_arr[Mesh.ARRAY_TEX_UV] = UV0
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(src.surface_get_primitive_type(0), new_arr)
	return out


static func _soften_array_mesh(src: ArrayMesh, cos_thr: float) -> ArrayMesh:
	if src.get_surface_count() == 0:
		return src
	var arr := src.surface_get_arrays(0)
	if src.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return src
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array):
		return src
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
	var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if (arr[Mesh.ARRAY_INDEX] is PackedInt32Array and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty()) else PackedInt32Array()
	var nv := V.size()
	if nv < 3:
		return src
	var fnorms := PackedVector3Array()
	fnorms.resize(nv)
	if not IDX.is_empty():
		for t: int in int(IDX.size() / 3):
			var i0 := IDX[t * 3]; var i1 := IDX[t * 3 + 1]; var i2 := IDX[t * 3 + 2]
			var fn := (V[i2] - V[i0]).cross(V[i1] - V[i0])
			if fn.dot(N[i0] + N[i1] + N[i2]) < 0.0:
				fn = -fn
			fnorms[i0] += fn; fnorms[i1] += fn; fnorms[i2] += fn
	else:
		for t2: int in int(nv / 3):
			var b := t2 * 3
			var fn2 := (V[b + 2] - V[b]).cross(V[b + 1] - V[b])
			if fn2.dot(N[b] + N[b + 1] + N[b + 2]) < 0.0:
				fn2 = -fn2
			fnorms[b] += fn2; fnorms[b + 1] += fn2; fnorms[b + 2] += fn2
	for i: int in nv:
		if fnorms[i].length_squared() > 1e-12:
			N[i] = fnorms[i].normalized()
	var buckets := {}
	for i: int in nv:
		var p := V[i]
		var k := Vector3i(roundi(p.x * 250.0), roundi(p.y * 250.0), roundi(p.z * 250.0))
		var grp0: PackedInt32Array = buckets.get(k, PackedInt32Array())
		grp0.append(i)
		buckets[k] = grp0
	var N2 := N.duplicate()
	for k_v: Variant in buckets.keys():
		var grp: PackedInt32Array = buckets[k_v]
		if grp.size() < 2:
			continue
		for idx_a: int in grp:
			var na := N[idx_a]
			var acc := Vector3.ZERO
			for idx_b: int in grp:
				if na.dot(N[idx_b]) >= cos_thr:
					acc += N[idx_b]
			if acc.length_squared() > 1e-8:
				N2[idx_a] = acc.normalized()
	var new_arr := arr.duplicate()
	new_arr[Mesh.ARRAY_NORMAL] = N2
	new_arr[Mesh.ARRAY_TANGENT] = null
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
	return out


static func _smooth_trumpet_funnel_mesh(src: ArrayMesh) -> ArrayMesh:
	return _soften_array_mesh(src, 0.24)


func _bark_slot_for_name(nm: String) -> String:
	if nm.contains("opal_matrix") or nm.contains("agate") or nm.contains("bark1"):
		return "opal_matrix"
	if nm.contains("sinter"):
		return "sinter_opaline"
	if nm.contains("nacre"):
		return "nacre"
	if nm.contains("ammolite"):
		return "ammolite"
	if nm.contains("glacier_ice") or nm.contains("serac"):
		return "glacier_ice"
	if nm.contains("boulder") or nm.contains("rock"):
		return "opal_matrix"
	if nm.contains("bark2") or nm.contains("pine") or nm.contains("redwood"):
		return "prism_peel"
	if nm.contains("bark") or nm.contains("trunk") or nm.contains("limb") or nm.contains("wood") or nm.contains("rod"):
		return "prism_peel"
	return ""


func _bind_bark_pbr(sm: ShaderMaterial, slot: String, _xa_tex: String, lib_dir: String) -> void:
	if slot == "" or sm.shader != KratorBiome.BARK:
		return
	var alb_p := ""
	var nrm_p := ""
	var rgh_p := ""
	var n_scale := 1.05
	var r_lift := 0.12
	match slot:
		"opal_matrix":
			alb_p = lib_dir + "rock.opal.matrix/albedo.jpg"
			nrm_p = lib_dir + "rock.opal.matrix/normal.jpg"
			rgh_p = lib_dir + "rock.opal.matrix/roughness.png"
			n_scale = 1.15; r_lift = 0.08
		"sinter_opaline":
			alb_p = lib_dir + "ground.sinter.opaline/albedo.jpg"
			nrm_p = lib_dir + "ground.sinter.opaline/normal.jpg"
			rgh_p = lib_dir + "ground.sinter.opaline/roughness.png"
			n_scale = 1.10; r_lift = 0.08
		"nacre":
			alb_p = lib_dir + "shell.nacre/albedo.jpg"
			nrm_p = lib_dir + "shell.nacre/normal.jpg"
			rgh_p = lib_dir + "shell.nacre/roughness.png"
			n_scale = 0.90; r_lift = 0.06
		"ammolite":
			alb_p = lib_dir + "stone.ammolite.opalshell/albedo.jpg"
			nrm_p = lib_dir + "stone.ammolite.opalshell/normal.jpg"
			rgh_p = lib_dir + "stone.ammolite.opalshell/roughness.png"
			n_scale = 1.05; r_lift = 0.07
		"glacier_ice":
			alb_p = lib_dir + "ice.clear/albedo.jpg"
			nrm_p = lib_dir + "ice.clear/normal.jpg"
			rgh_p = lib_dir + "ice.clear/roughness.png"
			n_scale = 1.10; r_lift = 0.05
		_:
			alb_p = lib_dir + "bark.prismgum/albedo.jpg"
			nrm_p = lib_dir + "bark.prismgum/normal.jpg"
			rgh_p = lib_dir + "bark.prismgum/roughness.png"
			n_scale = 1.05; r_lift = 0.10

	var at := _tex(alb_p, "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
		sm.set_shader_parameter("desat_gain", 0.0)
	var nt := _tex(nrm_p, "normal")
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", n_scale)
	var rt := _tex(rgh_p, "data")
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", r_lift)


# ==============================================================================
# 5. COMPLETE OPAL VALLEY ENDEMIC & SHARED NEIGHBOUR FAUNA EMBODIMENT
# ==============================================================================

func _populate_opal_fauna(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	if _fauna == null or sampler == null:
		return
	var fgrp := Node3D.new()
	fgrp.name = "OpalValleyFauna"
	_opal_root.add_child(fgrp)

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	var roster: Array = []
	match station_id:
		"glacier":
			var site := _glacier_cave_site(sampler, 0)
			var alm := float(site["al_mouth"])
			var p_mor := _cave_to_world(site, alm + 30.0, 14.0, 0.0)
			var p_out := _cave_to_world(site, alm + 54.0, -24.0, 0.0)
			var p_ldg := _cave_to_world(site, alm + 18.0, 26.0, 0.0)
			roster = [
				["frost_trunker", p_mor.x, p_mor.z, 0.65, 5.5, 1.04, 0],
				["frost_trunker", p_mor.x + 5.5, p_mor.z + 3.2, 0.85, 5.5, 0.96, 1],
				["frost_trunker", p_mor.x - 4.2, p_mor.z + 4.8, 0.45, 5.5, 0.68, 2],
				["plateau_kiang", p_out.x, p_out.z, -0.75, 7.5, 1.02, 0],
				["plateau_kiang", p_out.x + 6.0, p_out.z - 4.0, -0.65, 7.5, 0.97, 1],
				["plateau_kiang", p_out.x - 5.0, p_out.z + 3.5, -0.85, 7.5, 0.94, 2],
				["opal_tahr", p_ldg.x, p_ldg.z, -1.15, 3.5, 1.04, 0],
				["opal_tahr", p_ldg.x + 3.8, p_ldg.z + 2.6, -0.95, 3.5, 0.96, 1],
				["bone_eater", p_mor.x, p_mor.z, 0.35, 24.0, 1.06, 0],
				["bone_eater", p_out.x, p_out.z, 2.15, 26.0, 1.00, 1],
			]
		"upperbed":
			roster = [
				["opal_tahr", 698.0, 462.0, 1.15, 4.5, 1.06, 0],
				["opal_tahr", 704.0, 466.0, 1.35, 4.5, 0.98, 1],
				["opal_tahr", 692.0, 456.0, 0.95, 4.5, 0.94, 2],
				["opal_tahr", 712.0, 472.0, 1.25, 4.5, 0.72, 3],
				["opal_mussel", 764.0, 486.0, 0.35, 0.0, 1.12, 0],
				["opal_mussel", 776.0, 492.0, 1.25, 0.0, 1.05, 1],
				["opal_mussel", 752.0, 478.0, -0.65, 0.0, 1.08, 2],
				["ice_lake_char", 782.0, 494.0, 0.45, 7.0, 1.04, 0],
				["ice_lake_char", 788.0, 498.0, 0.85, 7.0, 0.96, 1],
				["ice_lake_char", 772.0, 488.0, -0.45, 7.0, 1.00, 2],
				["lake_diver", 768.0, 490.0, 0.95, 6.0, 1.05, 0],
				["lake_diver", 774.0, 494.0, 1.15, 6.0, 0.98, 1],
				["plateau_kiang", 674.0, 448.0, 1.05, 6.5, 1.02, 0],
				["plateau_kiang", 680.0, 452.0, 1.25, 6.5, 0.96, 1],
				["yak", 666.0, 430.0, 0.75, 5.0, 1.02, 0],
				["yak", 672.0, 426.0, 0.95, 5.0, 0.96, 1],
				["cloud_leopard", 642.0, 474.0, 0.55, 4.5, 1.04, 0],
				["bone_eater", 735.0, 475.0, 0.25, 24.0, 1.05, 0],
				["bone_eater", 760.0, 485.0, 2.35, 26.0, 0.98, 1],
			]
		"middlebed":
			roster = [
				["opal_tahr", cx - 18.0, cz + 16.0, -0.65, 4.0, 1.08, 0],
				["opal_tahr", cx - 14.0, cz + 19.0, -0.45, 4.0, 1.00, 1],
				["opal_tahr", cx - 22.0, cz + 13.0, -0.85, 4.0, 0.95, 2],
				["opal_tahr", cx - 11.0, cz + 14.0, -0.55, 4.0, 0.72, 3],
				["opal_tahr", cx + 34.0, cz - 28.0, 1.45, 4.5, 1.04, 4],
				["opal_mussel", cx + 8.0, cz - 6.0, 0.25, 0.0, 1.18, 0],
				["opal_mussel", cx + 16.0, cz - 12.0, 1.15, 0.0, 1.10, 1],
				["opal_mussel", cx - 4.0, cz + 4.0, -0.75, 0.0, 1.14, 2],
				["opal_mussel", cx + 22.0, cz - 18.0, 2.05, 0.0, 1.06, 3],
				["opal_damselfly", cx - 15.0, cz + 15.0, 0.45, 2.2, 1.08, 0],
				["opal_damselfly", cx + 6.0, cz - 4.0, 1.35, 3.2, 0.98, 1],
				["opal_damselfly", cx + 14.0, cz - 10.0, -0.65, 3.2, 1.02, 2],
				["yak", cx - 48.0, cz + 52.0, -0.75, 5.5, 1.04, 0],
				["yak", cx - 42.0, cz + 56.0, -0.55, 5.5, 0.96, 1],
				["cloud_leopard", cx + 52.0, cz - 46.0, 2.25, 5.0, 1.05, 0],
				["lake_diver", cx + 12.0, cz - 8.0, -0.55, 6.5, 1.04, 0],
				["lake_diver", cx + 18.0, cz - 14.0, -0.35, 6.5, 0.98, 1],
				["ice_lake_char", cx + 14.0, cz - 10.0, 0.65, 7.5, 1.02, 0],
				["ice_lake_char", cx + 20.0, cz - 16.0, 0.95, 7.5, 0.96, 1],
				["bone_eater", cx, cz, 0.45, 24.0, 1.05, 0],
				["bone_eater", cx + 24.0, cz - 20.0, 2.55, 26.0, 0.98, 1],
			]
		"lowerbed":
			roster = [
				["opal_tahr", cx - 24.0, cz + 22.0, -0.55, 4.5, 1.04, 0],
				["opal_tahr", cx - 18.0, cz + 26.0, -0.35, 4.5, 0.96, 1],
				["opal_tahr", cx + 28.0, cz - 24.0, 1.65, 4.5, 1.00, 2],
				["opal_mussel", cx + 6.0, cz - 4.0, 0.45, 0.0, 1.16, 0],
				["opal_mussel", cx - 8.0, cz + 6.0, 1.55, 0.0, 1.10, 1],
				["opal_mussel", cx + 16.0, cz - 12.0, -0.85, 0.0, 1.08, 2],
				["opal_damselfly", cx + 4.0, cz - 2.0, 0.35, 3.6, 1.08, 0],
				["opal_damselfly", cx - 6.0, cz + 8.0, 1.25, 3.6, 1.02, 1],
				["opal_damselfly", cx + 12.0, cz - 10.0, -0.75, 3.6, 0.98, 2],
				["opal_damselfly", cx - 12.0, cz + 12.0, 2.05, 3.6, 1.04, 3],
				["lake_diver", cx + 10.0, cz - 8.0, -0.45, 6.0, 1.04, 0],
				["lake_diver", cx - 4.0, cz + 4.0, 0.75, 6.0, 0.98, 1],
				["yak", cx - 44.0, cz + 38.0, -0.65, 5.0, 1.02, 0],
				["cloud_leopard", cx + 46.0, cz - 42.0, 2.35, 5.0, 1.04, 0],
				["bone_eater", cx, cz, 0.55, 24.0, 1.04, 0],
			]
		_: # "riftmouth" (+60 m Opal Cataract Gorge & Rift-floor threshold: Rift lamp-gliders reach up!)
			roster = [
				["lamp_glider", cx + 14.0, cz + 12.0, -0.65, 4.8, 1.06, 0],
				["lamp_glider", cx + 18.0, cz + 15.0, -0.45, 4.8, 1.00, 1],
				["lamp_glider", cx - 12.0, cz - 10.0, 1.35, 5.2, 1.04, 2],
				["lamp_glider", cx + 8.0, cz - 14.0, 0.85, 5.0, 0.96, 3],
				["opal_damselfly", cx + 6.0, cz + 4.0, 0.25, 3.8, 1.08, 0],
				["opal_damselfly", cx - 6.0, cz + 6.0, 1.45, 3.8, 1.02, 1],
				["opal_damselfly", cx + 10.0, cz - 8.0, -0.85, 3.8, 0.98, 2],
				["opal_damselfly", cx - 10.0, cz - 6.0, 2.15, 3.8, 1.04, 3],
				["opal_mussel", cx + 4.0, cz - 4.0, 0.55, 0.0, 1.15, 0],
				["opal_mussel", cx - 8.0, cz + 4.0, -0.95, 0.0, 1.08, 1],
				["opal_mussel", cx + 12.0, cz + 6.0, 1.75, 0.0, 1.10, 2],
				["opal_tahr", cx - 32.0, cz + 28.0, -0.65, 4.0, 1.02, 0],
				["opal_tahr", cx - 26.0, cz + 32.0, -0.45, 4.0, 0.96, 1],
				["lake_diver", cx + 8.0, cz - 2.0, 0.65, 5.5, 1.04, 0],
				["lake_diver", cx - 4.0, cz - 6.0, -0.45, 5.5, 0.98, 1],
				["bone_eater", cx, cz, 0.35, 25.0, 1.04, 0],
			]

	for entry: Array in roster:
		var sp_k := str(entry[0])
		_fauna.call("spawn_species", fgrp, sampler, sp_k, float(entry[1]), float(entry[2]), float(entry[3]), float(entry[4]), float(entry[5]), int(entry[6]))

	_fauna.call("step", 0.35, sampler)
	var counts: Dictionary = (_fauna.get("species_counts") as Dictionary).duplicate()
	var tot := 0
	for k: String in counts.keys():
		tot += int(counts[k])
	stats["fauna_total"] = tot
	stats["fauna_species"] = counts.size()
	stats["fauna_by_species"] = counts


func _populate_opal_wildflowers(station_id: String, sampler: RefCounted, cam: Camera3D, stats: Dictionary) -> void:
	if _opal_root == null or sampler == null or cam == null:
		return
	var cov := 0.15
	var den := 1.0
	var far_r := 750.0
	match station_id:
		"riftmouth":
			cov = 0.15
			den = 0.95
			far_r = 750.0
		"upperbed":
			cov = 0.13
			den = 0.85
			far_r = 700.0
		"glacier":
			cov = 0.08
			den = 0.28
			far_r = 340.0
	var wf: Node3D = Wildflowers.new()
	wf.name = "OpalWildflowers"
	var height_fn := func(x: float, z: float) -> float:
		return float(sampler.call("terrain_h", x, z))
	var water_fn := func(x: float, z: float) -> bool:
		if _on_glacier_ice(station_id, x, z, sampler):
			return true
		var th := float(sampler.call("terrain_h", x, z))
		if float(sampler.call("water_h", x, z)) > th - 0.14:
			return true
		return float(sampler.call("slope", x, z)) > 0.38
	var start_xz := Vector2(cam.global_position.x, cam.global_position.z)
	wf.call("setup", 6113 + station_id.hash(), start_xz, 56.0, height_fn, water_fn)
	wf.call("configure", {
		"palette": "opalescent",
		"layout": "clusters",
		"coverage": cov,
		"cluster_m": 40.0,
		"scatter_k": 0.30,
		"density": den,
		"far_r": far_r,
	})
	_opal_root.add_child(wf)
	wf.call("rebuild")
	stats["wildflowers"] = wf.get("stats")
	wf.call("follow", func() -> Vector2:
		return Vector2(cam.global_position.x, cam.global_position.z) if is_instance_valid(cam) else wf.get("centre"))
