extends Node3D
## LABYRINTH BIOME GODOT PUNCH-UP & PLEISTOCENE MEGAFAUNA PASS (`godot/labyrinth/lb_station_look.gd`).
## Upgrades all 4 walkable Labyrinth stations (`gate`, `paddocks`, `mesas`, `pits`) to canonical fidelity
## (`biomes/labyrinth/PLAN.md`, `PLAN-GATE.md`, `KIMR.md`, `materials.json`):
##
##   - Station 1 `gate`     (1,131 m, 1.39 atm, Cfb +13 °C): Ruined 440 m Paolo Soleri hexagonal Hall of Heroes
##                          necropolis in its 900x650 m Reflecting Pond on the Gowd Warra, 5 bridged carved rock
##                          stacks & 200 m waterfall, kaolin Aurochs-skull totem poles on the SW Funeral Road,
##                          browsed birch/larch/poplar/willow parkland, Giant Wild Melons, Great Aurochs herd,
##                          rearing 8.4 m Ground Sloths, and sapient Two-Snout family by their bone heap & melon cache.
##   - Station 2 `paddocks` (1,820 m, 1.27 atm, Cfb +9 °C): Diamond Graben Lake shore & Paddocks Beck, flat 4.35 m
##                          megafauna browse lines on gallery poplars & willows, mud wallows, hide-polished rubbing
##                          boulders, Great Aurochs bull & herd, Deinotheres, Glyptodonts, Ground Sloths & Two-Snouts.
##   - Station 3 `mesas`    (1,960 m, 1.25 atm, BSk +8 °C): Knob 7 Kimr stepped pueblo with horn-capped ladders,
##                          glyptodont-shell round kiva, mammoth-bone pen & dung fuel walls under 4 km basalt-capped
##                          mesas; feather-grass & wormwood steppe, Wild Melon sun-traps, 5 m-antlered Giant Elk,
##                          Sabre-Tooth talus bone-yard lair, Woolly Rhinos & Dire Wolf pack.
##   - Station 4 `pits`     (2,920 m, 1.11 atm, Dfc +1 °C): 3-stepped collapse pit holding the 2,858 m cold Pit Tarn
##                          populated strictly with Krator's iridescent tarn-lilies & glass reeds, ringed by open
##                          Siberian larch, dwarf birch, alpine cushions, Woolly Mammoths & Woolly Rhinos.

const LbSteppeFlora := preload("res://labyrinth/lb_steppe_flora.gd")
const LbMegafauna := preload("res://labyrinth/lb_megafauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")
const KRand := preload("res://tests/rand/krand.gd")

var _tex_cache := {}
var _flora_ready := false
var _flora_protos := {}
var _flora_by_species := {}
var _flora_mats := {}
var _fauna: RefCounted = null
var _lb_root: Node3D = null
var _active_sampler: RefCounted = null
var _active_cam: Camera3D = null
var _active_station := ""
var _still_water_boxes: Array = []
var last_stats := {}


func _ready() -> void:
	_lb_root = Node3D.new()
	_lb_root.name = "LabyrinthMammothSteppePass"
	add_child(_lb_root)
	set_process(true)


func clear_pass() -> void:
	_active_sampler = null
	_active_cam = null
	_active_station = ""
	if _fauna != null:
		_fauna.call("clear_fauna")
	if _lb_root != null:
		for ch: Node in _lb_root.get_children():
			_lb_root.remove_child(ch)
			ch.free()
		_lb_root.visible = false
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
	if _lb_root == null or not _lb_root.visible:
		return
	var cam_pos := _active_cam.global_position if (_active_cam != null and is_instance_valid(_active_cam)) else Vector3.ZERO
	if _fauna != null:
		_fauna.call("step", clampf(delta, 0.0, 0.1), _active_sampler, cam_pos)

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("hour") != null and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour"))
			var night_k := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_labyrinth_env((sky_v as Object).get("env") as Environment, sky_v as Object, _active_station, night_k)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _ensure_shared_assets() -> void:
	var repo := _repo_root()
	if not _flora_ready:
		_flora_ready = true
		LbSteppeFlora.build_prototypes(_flora_protos, _flora_by_species)
		_flora_mats = LbSteppeFlora.dress_materials(_flora_protos, repo, _tex_cache)
		var lp_lb := KLPlantSwap.wanted("lb")
		if not lp_lb.is_empty():
			KLPlantSwap.swap_protos(_flora_protos, _flora_by_species, KLPlantSwap.keys_for(lp_lb, "lb."), 7, "lb.", KLPlantSwap.STAGE_TIERS)
	if _fauna == null:
		_fauna = LbMegafauna.new()
	_fauna.call("ensure_prototypes", repo + "/core/materials/library/", Callable(self, "_tex"))


func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_lb_root.visible = true
	_active_sampler = sampler
	_active_cam = cam
	_active_station = station_id

	var lib_dir := _repo_root() + "/core/materials/library/"
	var stats := {
		"station": station_id,
		"buckets_dressed": 0,
		"host_arch_buckets": 0,
		"items_dressed": 0,
		"water_surfaces": 0,
		"geology_outcrops": 0,
		"wallows_built": 0,
		"boneyards_built": 0,
		"rubbing_rocks_built": 0,
		"kimr_totems_built": 0,
		"steppe_trees": 0,
		"steppe_clusters": 0,
		"wild_melon_patches": 0,
		"pit_tarn_iridescent": 0,
		"stages": {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0},
		"fauna_total": 0,
		"fauna_species": 0,
		"fauna_by_species": {},
		"two_snout_vignettes": 0,
	}

	_dress_buckets(station_id, world_root, lib_dir, stats)
	_dress_items(station_id, world_root, lib_dir, stats)
	var tarn_shallows := _inspect_and_dress_water(station_id, world_root, sampler, stats)
	_build_geology_and_animal_sign(station_id, sampler, lib_dir, stats)
	_populate_steppe_flora(station_id, sampler, tarn_shallows, stats)

	var f_stats: Dictionary = _fauna.call("populate_station", station_id, _lb_root, sampler)
	stats["fauna_total"] = int(f_stats.get("total", 0))
	stats["fauna_species"] = int(f_stats.get("species_count", 0))
	stats["fauna_by_species"] = f_stats.get("by_species", {})
	stats["two_snout_vignettes"] = int(f_stats.get("vignettes", 0))
	stats["fauna_anchors"] = (_fauna.get("species_anchors") as Dictionary).duplicate()

	var host_p := get_parent()
	if host_p != null:
		var sky_v: Variant = host_p.get("sky")
		if sky_v is Object and (sky_v as Object).get("env") is Environment:
			var hr := float((sky_v as Object).get("hour")) if (sky_v as Object).get("hour") != null else 15.1
			var nk := maxf(smoothstep(17.2, 20.2, hr), 1.0 - smoothstep(4.6, 7.4, hr))
			_sync_labyrinth_env((sky_v as Object).get("env") as Environment, sky_v as Object, station_id, nk)

	last_stats = stats
	return stats


# ==============================================================================
# 1. CURATED HERO VISTAS & SCENIC POIS FOR ALL 4 LABYRINTH STATIONS
# ==============================================================================

static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	match station_id:
		"gate":
			# SW Funeral Road & Parkland Terrace `(-320, 392)` looking NE across the Great Aurochs herd, skull-pole
			# funeral causeway, and 900x650 m Reflecting Pond straight at the 400 m Hall of Heroes & 5 bridged stacks!
			var ex := clampf(-322.0, bx.x + 28.0, bx.z - 28.0)
			var ez := clampf(392.0, bx.y + 28.0, bx.w - 28.0)
			var eg := maxf(float(sampler.call("terrain_h", ex, ez)), float(sampler.call("water_h", ex, ez)))
			var tg := maxf(float(sampler.call("terrain_h", 0.0, -40.0)), float(sampler.call("water_h", 0.0, -40.0)))
			return {"eye": Vector3(ex, eg + 18.0, ez), "target": Vector3(-24.0, tg + 108.0, -45.0)}
		"paddocks":
			# Graben Lake NE terrace `(242, 128)` looking ENE across the Paddocks Beck, bus-sized Great Aurochs herd,
			# rearing 8.4 m Ground Sloths, and browse-trimmed gallery poplars toward the 3.2 km benched bastion wall!
			var ex_p := clampf(242.0, bx.x + 28.0, bx.z - 28.0)
			var ez_p := clampf(128.0, bx.y + 28.0, bx.w - 28.0)
			var tx_p := clampf(390.0, bx.x + 28.0, bx.z - 28.0)
			var tz_p := clampf(-32.0, bx.y + 28.0, bx.w - 28.0)
			var eg_p := maxf(float(sampler.call("terrain_h", ex_p, ez_p)), float(sampler.call("water_h", ex_p, ez_p)))
			var tg_p := float(sampler.call("terrain_h", tx_p, tz_p))
			return {"eye": Vector3(ex_p, eg_p + 7.2, ez_p), "target": Vector3(tx_p, tg_p + 11.5, tz_p)}
		"mesas":
			# Chaos floor SSW of Knob 7 `(-718, 336)` looking NNE across the kaolin Aurochs-skull poles & 5 m-antlered
			# Giant Elk at the front/south face of the Kimr Stepped Pueblo WITH the 2,718 m East Mesa cliff wall rising behind it!
			var ex_m := clampf(-718.0, bx.x + 24.0, bx.z - 24.0)
			var ez_m := clampf(336.0, bx.y + 24.0, bx.w - 24.0)
			var eg_m := float(sampler.call("terrain_h", ex_m, ez_m))
			var tg_m := float(sampler.call("terrain_h", -688.0, 246.0))
			return {"eye": Vector3(ex_m, eg_m + 6.8, ez_m), "target": Vector3(-676.0, tg_m + 10.5, 232.0)}
		"pits":
			# Stepped collapse-pit NE rim `(-1524, -818)` looking SW (`-16°` pitch) so the 4,000 m dome mountain skyline,
			# foreground rim Woolly Mammoth, 3-stepped crater walls, and grounded 2,848.25 m Pit Tarn with its iridescent
			# tarn-lily rafts & glass reeds all compose in one sweeping cold-west vista!
			var ex_t := clampf(-1524.0, bx.x + 24.0, bx.z - 24.0)
			var ez_t := clampf(-818.0, bx.y + 24.0, bx.w - 24.0)
			var eg_t := float(sampler.call("terrain_h", ex_t, ez_t))
			return {"eye": Vector3(ex_t, eg_t + 21.0, ez_t), "target": Vector3(-1696.0, 2868.0, -1042.0)}
	return {"eye": Vector3(cx - 50.0, float(sampler.call("terrain_h", cx - 50.0, cz + 50.0)) + 8.0, cz + 50.0),
		"target": Vector3(cx, float(sampler.call("terrain_h", cx, cz)) + 4.0, cz)}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	var out: Array = []
	if sampler == null:
		return out
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	match station_id:
		"gate":
			var fy := float(sampler.call("terrain_h", -212.0, 368.0))
			out.append({
				"label": "Funeral Road Causeway, Kaolin Aurochs-Skull Poles & Hall of Heroes",
				"eye": Vector3(-212.0, fy + 4.2, 368.0),
				"target": Vector3(-92.0, fy + 38.0, 155.0),
			})
			var wy := float(sampler.call("terrain_h", -115.0, -182.0))
			out.append({
				"label": "Garden Stack 200 m Cistern Waterfall & Box-Girder Sky-Bridges",
				"eye": Vector3(-115.0, wy + 18.0, -182.0),
				"target": Vector3(-242.0, wy + 115.0, -390.0),
			})
		"paddocks":
			var py := float(sampler.call("terrain_h", cx + 65.0, cz - 55.0))
			out.append({
				"label": "Sapient Two-Snout Family, Ancestral Bone Heap & Fermented Melon Cache",
				"eye": Vector3(cx + 42.0, py + 4.8, cz - 32.0),
				"target": Vector3(cx + 95.0, py + 2.8, cz - 85.0),
			})
		"mesas":
			var my := float(sampler.call("terrain_h", -545.0, 255.0))
			out.append({
				"label": "5 m-Antlered Giant Elk Herd & Wild Melon Sun-Trap Below East Mesa",
				"eye": Vector3(-605.0, my + 4.6, 268.0),
				"target": Vector3(-480.0, my + 18.0, 240.0),
			})
		"pits":
			var ty := maxf(float(sampler.call("terrain_h", -1585.0, -945.0)), 2858.5)
			out.append({
				"label": "Iridescent Pit-Tarn Lily Pads, Glass Reeds & Cold-West Mammoths",
				"eye": Vector3(-1578.0, ty + 3.6, -938.0),
				"target": Vector3(-1685.0, 2858.6, -1035.0),
			})
	return out


# ==============================================================================
# 2. DRESS EXPORTED BUCKETS (HALL OF HEROES, KIMR PUEBLO, KNOBS & TREE BARKS!)
# ==============================================================================

func _bind_pbr_bark(sm: ShaderMaterial, folder: String, lib_dir: String, desat: float,
		n_scale := 1.24, r_lift := 0.16, norm_ext := "jpg", wind_a := -1.0) -> void:
	if sm == null or sm.shader != KratorBiome.BARK:
		return
	sm.set_shader_parameter("desat_gain", desat)
	if wind_a >= 0.0:
		sm.set_shader_parameter("wind_a", wind_a)
	var at := _tex(lib_dir + folder + "/albedo.jpg", "albedo")
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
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


func _dress_buckets(station_id: String, world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets == null:
		return
	for ch: Node in buckets.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
		var bid := str(meta.get("id", "")).to_lower()
		var blbl := str(meta.get("label", "")).to_lower()
		var orig_mat := mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
		if not (orig_mat is ShaderMaterial):
			continue
		# Preserve orig_mat's exact `srgb_vcol` & `colour` set by `world_import.gd`!
		var sm := (orig_mat as ShaderMaterial).duplicate() as ShaderMaterial
		sm.set_shader_parameter("dream_k", 0.14)

		if bid.contains("bark.larch"):
			_bind_pbr_bark(sm, "bark.larch", lib_dir, 1.72, 1.24, 0.14)
		elif bid.contains("bark.birch"):
			_bind_pbr_bark(sm, "bark.birch", lib_dir, 0.0, 1.18, 0.14) # true snowy white paper-birch bark!
		elif bid.contains("bark.poplar"):
			_bind_pbr_bark(sm, "bark.poplar.euphrates", lib_dir, 1.70, 1.22, 0.14)
		elif bid.contains("bark.willow"):
			_bind_pbr_bark(sm, "bark.bark_willow_02", lib_dir, 1.68, 1.22, 0.16)
		elif bid.begins_with("host/"):
			# Static architectural & geological setpieces (Hall of Heroes, 5 carved stacks, Kimr knob-pueblo, chaos knobs)
			stats["host_arch_buckets"] = int(stats["host_arch_buckets"]) + 1
			var col_v: Variant = sm.get_shader_parameter("colour")
			var cv := Vector3(1.0, 1.0, 1.0)
			if col_v is Color:
				cv = Vector3((col_v as Color).r, (col_v as Color).g, (col_v as Color).b)
			elif col_v is Vector3:
				cv = col_v as Vector3

			if blbl.contains("pueblo"):
				# Kimr Stepped Pueblo on Knob 7: vertex-colored adobe, chaos drystone, horn-capped ladders, glyptodont-shell kiva!
				_bind_pbr_bark(sm, "stone.geyserite", lib_dir, 1.88, 1.16, 0.22, "jpg", 0.0)
			elif blbl.contains("knob"):
				_bind_pbr_bark(sm, "rock.rocks013", lib_dir, 1.72, 1.34, 0.20, "jpg", 0.0)
			elif station_id == "gate":
				# Hall of Heroes (Paolo Soleri Arcvillage II necropolis) & 5 bridged carved stacks!
				if cv.x < 0.06 and cv.y < 0.06 and cv.z < 0.06:
					# Deep interior window/gallery shadow voids (#0a0b0d)
					sm.set_shader_parameter("has_tex", false)
					sm.set_shader_parameter("wind_a", 0.0)
					sm.set_shader_parameter("rough_lift", 0.40)
				elif cv.z > 0.55 and cv.x < 0.15 and cv.y < 0.15:
					# Weathered dark slate-obsidian Ancient glazing (#1705ea -> muted dark slate)
					sm.set_shader_parameter("colour", Color(0.08, 0.11, 0.14))
					_bind_pbr_bark(sm, "metal.ancient.white", lib_dir, 1.70, 0.65, -0.22, "jpg", 0.0)
				elif cv.y > 0.55 and cv.z > 0.45 and cv.x < 0.15:
					# First Keepers Copper-Glacier patinated turquoise-verdigris trim (#09f8e0 -> authentic patinated bronze!)
					sm.set_shader_parameter("colour", Color(0.16, 0.42, 0.36))
					_bind_pbr_bark(sm, "metal.bronze.verdigris", lib_dir, 1.76, 1.15, 0.10, "jpg", 0.0)
				elif absf(cv.x - cv.z) < 0.035 and cv.x > 0.28:
					# Brutalist board-marked Soleri concrete drums, topographies, sky-bridges & cantilevered residential cells!
					_bind_pbr_bark(sm, "concrete.ancient", lib_dir, 1.80, 1.30, 0.16, "jpg", 0.0)
				elif cv.x > cv.y * 1.35 and cv.x > 0.30:
					# Fired brick / red-ochre funerary masonry
					_bind_pbr_bark(sm, "brick.red", lib_dir, 1.75, 1.25, 0.18, "jpg", 0.0)
				elif cv.y > cv.x * 1.20:
					# Overgrown terrace moss
					_bind_pbr_bark(sm, "surface.cushion", lib_dir, 1.68, 1.15, 0.18, "jpg", 0.0)
				else:
					# Carved rock stacks (`S1..S5`), causeways & kaolin funerary masonry!
					_bind_pbr_bark(sm, "rock.gneiss.banded", lib_dir, 1.78, 1.32, 0.18, "jpg", 0.0)
			else:
				_bind_pbr_bark(sm, "rock.gneiss.banded", lib_dir, 1.78, 1.28, 0.18, "jpg", 0.0)

		mi.material_override = sm
		stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


func _dress_items(_station_id: String, world_root: Node3D, lib_dir: String, stats: Dictionary) -> void:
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
		var orig_mat := mmi.material_override
		if not (orig_mat is ShaderMaterial):
			continue
		var orig_sm := orig_mat as ShaderMaterial
		var slot := ""
		if nm.contains("stone") or nm.contains("boulder"):
			slot = "gneiss"
		elif nm.contains("cushion"):
			slot = "cushion"
		elif nm.contains("/melon@") or nm.ends_with(".melon") or nm.contains("labyrinth.melon@"):
			slot = "melon_fruit"
		elif nm.contains("dung"):
			slot = "dung"

		var ckey := "%d|%s" % [orig_sm.get_instance_id(), slot]
		if not mat_cache.has(ckey):
			var dsm := orig_sm.duplicate() as ShaderMaterial
			dsm.set_shader_parameter("srgb_vcol", false)
			dsm.set_shader_parameter("dream_k", 0.14)
			if dsm.shader == KratorBiome.BARK:
				match slot:
					"gneiss":
						_bind_pbr_bark(dsm, "rock.gneiss.banded", lib_dir, 1.78, 1.26, 0.18, "jpg", 0.0)
					"cushion":
						_bind_pbr_bark(dsm, "surface.cushion", lib_dir, 1.68, 1.15, 0.16, "jpg", 0.0)
					"melon_fruit":
						_bind_pbr_bark(dsm, "organic.tube.waxy", lib_dir, 1.82, 0.88, -0.08, "jpg", 0.0)
					"dung":
						_bind_pbr_bark(dsm, "ground.brown_mud_02", lib_dir, 1.70, 1.18, 0.22, "jpg", 0.0)
			elif dsm.shader == KratorBiome.FOLIAGE:
				dsm.set_shader_parameter("back_light", 0.52)
			mat_cache[ckey] = dsm
		mmi.material_override = mat_cache[ckey]
		stats["items_dressed"] = int(stats["items_dressed"]) + 1


func _eff_water_h(sampler: RefCounted, x: float, z: float) -> float:
	var wh := float(sampler.call("water_h", x, z))
	for sw_v: Variant in _still_water_boxes:
		var sw: Dictionary = sw_v
		if (sw["rect"] as Rect2).has_point(Vector2(x, z)):
			wh = maxf(wh, float(sw["y"]))
	return wh


func _inspect_and_dress_water(station_id: String, world_root: Node3D, sampler: RefCounted, stats: Dictionary) -> Array:
	_still_water_boxes.clear()
	var tarn_shallows: Array = []
	var w_node := world_root.get_node_or_null("Water")
	if w_node == null:
		var pf := world_root.get_node_or_null("PageFrame")
		if pf != null:
			w_node = pf.get_node_or_null("Water")
	if w_node != null:
		for ch: Node in w_node.get_children():
			if ch is MeshInstance3D and (ch as MeshInstance3D).visible:
				var mi_w := ch as MeshInstance3D
				if station_id == "pits":
					# Hide the exported r=150 m `y=2858` floating water disc that hovered 12 m above the `2846 m` pit floor;
					# we replace it below with a 100% grounded wall-to-wall `2848.25 m` Pit Tarn basin surface!
					mi_w.visible = false
					continue
				stats["water_surfaces"] = int(stats["water_surfaces"]) + 1

	# On `pits`, build a grounded wall-to-wall Pit Tarn water mesh at `2,848.25 m` (`2.25 m` deep across the `2,846 m` collapse-pit floor!),
	# prune submerged lake-bed exported flora, and trace exact shoreline crossings for Krator's iridescent tarn-lilies & glass reeds!
	if station_id == "pits":
		var tarn_y := 2848.25
		_still_water_boxes.append({"rect": Rect2(-1924.0, -1274.0, 448.0, 448.0), "y": tarn_y})

		var B_tarn := RfGeo._new_buf()
		var Vt: PackedVector3Array = B_tarn["v"]
		var Nt: PackedVector3Array = B_tarn["n"]
		var UVt: PackedVector2Array = B_tarn["uv"]
		var Ct: PackedColorArray = B_tarn["c"]
		var st_w := 5.0
		var wx0 := -1920.0
		var wz0 := -1270.0
		var wnx := 88
		var wnz := 88
		for jw in wnz:
			for iw in wnx:
				var qx0 := wx0 + float(iw) * st_w
				var qz0 := wz0 + float(jw) * st_w
				var qxm := qx0 + 0.5 * st_w
				var qzm := qz0 + 0.5 * st_w
				if Vector2(qxm + 1700.0, qzm + 1050.0).length() > 224.0:
					continue
				if float(sampler.call("terrain_h", qxm, qzm)) < tarn_y + 1.4:
					var b_i := Vt.size()
					for crn: Vector2 in [Vector2(qx0, qz0), Vector2(qx0 + st_w, qz0), Vector2(qx0 + st_w, qz0 + st_w), Vector2(qx0, qz0 + st_w)]:
						Vt.append(Vector3(crn.x, tarn_y, crn.y))
						Nt.append(Vector3.UP)
						UVt.append(crn * 0.04)
						Ct.append(Color.WHITE)
					RfGeo._tri(B_tarn, b_i, b_i + 1, b_i + 2, Vector3.UP)
					RfGeo._tri(B_tarn, b_i, b_i + 2, b_i + 3, Vector3.UP)
		var m_tarn := RfGeo._commit_mesh(B_tarn, false)
		if m_tarn != null:
			var tmat := StandardMaterial3D.new()
			tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tmat.cull_mode = BaseMaterial3D.CULL_DISABLED
			tmat.albedo_color = Color(0.08, 0.28, 0.36, 0.88)
			tmat.roughness = 0.05
			tmat.metallic = 0.10
			tmat.metallic_specular = 0.78
			tmat.proximity_fade_enabled = true
			tmat.proximity_fade_distance = 1.15
			var tmi := MeshInstance3D.new()
			tmi.name = "PitTarnGroundedWater"
			tmi.mesh = m_tarn
			tmi.material_override = tmat
			tmi.set_meta("krator", {"id": "labyrinth_water/pit_tarn", "name": "A Pit's Tarn (2,848 m)", "label": "Cold Collapse-Pit Tarn", "kind": "still", "level": tarn_y})
			_lb_root.add_child(tmi)
			stats["water_surfaces"] = int(stats["water_surfaces"]) + 1

		# Prune any exported Items instances sitting underwater on the `2,846 m` tarn floor!
		var items_p := world_root.get_node_or_null("Items")
		if items_p != null:
			for ch_i: Node in items_p.get_children():
				var mmi_p := ch_i as MultiMeshInstance3D
				if mmi_p == null or not mmi_p.visible or mmi_p.multimesh == null or mmi_p.multimesh.instance_count <= 0:
					continue
				var mm_p := mmi_p.multimesh
				var n_p := mm_p.instance_count
				var str_p := 12 + (4 if mm_p.use_colors else 0) + (4 if mm_p.use_custom_data else 0)
				var buf_p := mm_p.buffer
				var keep_idx: Array[int] = []
				for ip in n_p:
					var op := ip * str_p
					if op + 11 >= buf_p.size():
						break
					var ix := mmi_p.position.x + buf_p[op + 3]
					var iy := mmi_p.position.y + buf_p[op + 7]
					var iz := mmi_p.position.z + buf_p[op + 11]
					if Vector2(ix + 1700.0, iz + 1050.0).length() < 214.0 and iy < tarn_y + 0.15:
						continue
					keep_idx.append(ip)
				if keep_idx.size() < n_p:
					if keep_idx.is_empty():
						mmi_p.visible = false
					else:
						var nbuf := PackedFloat32Array()
						nbuf.resize(keep_idx.size() * str_p)
						var dst_p := 0
						for kp: int in keep_idx:
							var sop := kp * str_p
							for sk in str_p:
								nbuf[dst_p + sk] = buf_p[sop + sk]
							dst_p += str_p
						mm_p.instance_count = keep_idx.size()
						mm_p.buffer = nbuf

		var bx_p: Vector4 = sampler.get("core_box")
		var tcx := -1700.0
		var tcz := -1050.0
		for ai in 56:
			var ang := float(ai) / 56.0 * TAU
			var dx := cos(ang)
			var dz := sin(ang)
			var prev_sub := (float(sampler.call("terrain_h", tcx + dx * 12.0, tcz + dz * 12.0)) < tarn_y - 0.08)
			var r_scan := 14.0
			while r_scan <= 295.0:
				var sx := tcx + dx * r_scan
				var sz := tcz + dz * r_scan
				if sx <= bx_p.x + 12.0 or sx >= bx_p.z - 12.0 or sz <= bx_p.y + 12.0 or sz >= bx_p.w - 12.0:
					break
				var sgh := float(sampler.call("terrain_h", sx, sz))
				var cur_sub := (sgh < tarn_y - 0.08)
				if prev_sub and not cur_sub:
					# Crossed from open tarn water onto the lowest crater wall -> float iridescent lily-pad rafts & glass reeds 4 m, 11 m & 20 m out on the blue tarn!
					for d_in: float in [4.2, 11.5, 20.5]:
						if d_in > 12.0 and (ai % 3 != 0):
							continue
						if d_in > 5.0 and d_in < 15.0 and (ai % 2 != 0):
							continue
						var wx_l := tcx + dx * (r_scan - d_in)
						var wz_l := tcz + dz * (r_scan - d_in)
						if float(sampler.call("terrain_h", wx_l, wz_l)) < tarn_y - 0.06:
							tarn_shallows.append(Vector3(wx_l, tarn_y + 0.04, wz_l))
					break
				prev_sub = cur_sub
				r_scan += 2.5
	return tarn_shallows


# ==============================================================================
# 3. THREE-TIER CHAOS STRATIGRAPHY & MEGAFAUNA GROUND SIGN (`PLAN.md` §3, §5, §10)
# ==============================================================================

func _build_geology_and_animal_sign(station_id: String, sampler: RefCounted, lib_dir: String, stats: Dictionary) -> void:
	var rng := KRand.Stream.new(740500 + station_id.hash() % 9000)
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	var mat_basalt := ShaderMaterial.new(); mat_basalt.shader = KratorBiome.BARK; mat_basalt.set_shader_parameter("srgb_vcol", false)
	_bind_pbr_bark(mat_basalt, "rock.rocks013", lib_dir, 1.75, 1.32, 0.16, "jpg", 0.0)

	var mat_gneiss := ShaderMaterial.new(); mat_gneiss.shader = KratorBiome.BARK; mat_gneiss.set_shader_parameter("srgb_vcol", false)
	_bind_pbr_bark(mat_gneiss, "rock.gneiss.banded", lib_dir, 1.78, 1.30, 0.18, "jpg", 0.0)

	var mat_rub := ShaderMaterial.new(); mat_rub.shader = KratorBiome.BARK; mat_rub.set_shader_parameter("srgb_vcol", false)
	_bind_pbr_bark(mat_rub, "rock.gneiss.banded", lib_dir, 1.76, 0.85, -0.22, "jpg", 0.0) # glossy hide-oiled rubbing polish!

	var mat_mud := ShaderMaterial.new(); mat_mud.shader = KratorBiome.BARK; mat_mud.set_shader_parameter("srgb_vcol", false)
	_bind_pbr_bark(mat_mud, "ground.brown_mud_02", lib_dir, 1.72, 1.24, -0.14 if station_id != "mesas" else 0.22, "jpg", 0.0)

	var mat_bone := ShaderMaterial.new(); mat_bone.shader = KratorBiome.BARK; mat_bone.set_shader_parameter("srgb_vcol", false)
	_bind_pbr_bark(mat_bone, "organic.tube.waxy", lib_dir, 1.90, 0.82, 0.04, "jpg", 0.0)

	var mat_wood := ShaderMaterial.new(); mat_wood.shader = KratorBiome.BARK; mat_wood.set_shader_parameter("srgb_vcol", false)
	_bind_pbr_bark(mat_wood, "bark.larch", lib_dir, 1.72, 1.24, 0.16, "jpg", 0.0)

	var B_strata := RfGeo._new_buf()
	var B_wallow := RfGeo._new_buf()
	var B_rub := RfGeo._new_buf()
	var B_bone := RfGeo._new_buf()
	var B_totem := RfGeo._new_buf()

	var is_safe_floor := func(x: float, z: float, max_sl: float) -> bool:
		if station_id == "gate" and Vector2(x, z).length() < 345.0:
			return false
		if station_id == "mesas" and Vector2(x + 685.0, z - 250.0).length() < 74.0:
			return false
		var gh := float(sampler.call("terrain_h", x, z))
		var wh := _eff_water_h(sampler, x, z)
		return wh <= gh - 0.35 and float(sampler.call("slope", x, z)) <= max_sl

	# 1. Three-Tier Chaos Stratigraphy Outcrops (`tibasalt-ponded` tilted basalt columns + `megabreccia` angular chaos blocks!)
	for i in 18:
		var rx := float(rng.call("range_f", bx.x + 26.0, bx.z - 26.0))
		var rz := float(rng.call("range_f", bx.y + 26.0, bx.w - 26.0))
		if not is_safe_floor.call(rx, rz, 0.46):
			continue
		var ry := float(sampler.call("terrain_h", rx, rz))
		if i % 3 == 0:
			# Tilted `tibasalt-ponded` flood-basalt columnar cluster (`PLAN.md` §10.1!)
			var tilt_a := float(rng.call("range_f", 0.0, TAU))
			var tilt_v := Vector3(cos(tilt_a) * 0.16, 1.0, sin(tilt_a) * 0.16).normalized()
			for ci in 5:
				var ca := float(ci) / 5.0 * TAU
				var c_off := Vector3(cos(ca), 0.0, sin(ca)) * (0.0 if ci == 0 else 1.05)
				var ch := float(rng.call("range_f", 2.4, 5.2))
				var p_b := Vector3(rx, ry - 0.9, rz) + c_off
				RfGeo._add_tube(B_strata, [p_b, p_b + tilt_v * ch], [0.78, 0.68],
					[Color(0.18, 0.17, 0.19), Color(0.30, 0.28, 0.30)], 6, 1.0, 0.5, 1.0, 1.0, 0.0)
		else:
			# Angular `megabreccia` chaos-block erratic
			var br := float(rng.call("range_f", 1.8, 4.2))
			RfGeo._add_ellipsoid(B_strata, Vector3(rx, ry + br * 0.28, rz), Vector3(br, br * 0.62, br * 0.84),
				Color(0.46, 0.42, 0.38), Color(0.26, 0.23, 0.21), 9, 6, 1.0, 0.0, 5, 0.14)
		stats["geology_outcrops"] = int(stats["geology_outcrops"]) + 1

	# 2. Mud & Dust Megafauna Wallows (`PLAN.md` §3: worn hollows where Aurochs, rhinos & mammoths roll!)
	for wi in 7:
		var wx := float(rng.call("range_f", bx.x + 36.0, bx.z - 36.0))
		var wz := float(rng.call("range_f", bx.y + 36.0, bx.w - 36.0))
		if not is_safe_floor.call(wx, wz, 0.14):
			continue
		var wy := float(sampler.call("terrain_h", wx, wz))
		var wr := float(rng.call("range_f", 3.4, 6.2))
		var mud_c := Color(0.44, 0.38, 0.28) if station_id == "mesas" else Color(0.24, 0.18, 0.13)
		RfGeo._add_ellipsoid(B_wallow, Vector3(wx, wy - 0.10, wz), Vector3(wr, 0.26, wr * 0.78),
			mud_c, mud_c * 0.72, 16, 6, 1.0, 0.0, 9, 0.09)
		# Trampled berm chunks around wallow rim
		for bi in 6:
			var ba := float(bi) / 6.0 * TAU + float(wi)
			var bx_r := wx + cos(ba) * (wr * 0.92)
			var bz_r := wz + sin(ba) * (wr * 0.72)
			var by_r := float(sampler.call("terrain_h", bx_r, bz_r))
			RfGeo._add_ellipsoid(B_wallow, Vector3(bx_r, by_r + 0.06, bz_r), Vector3(0.85, 0.22, 0.68),
				mud_c * 1.18, mud_c * 0.85, 8, 5)
		stats["wallows_built"] = int(stats["wallows_built"]) + 1

	# 3. Hide-Polished Shiny Rubbing Boulders (`PLAN.md` §3: banded gneiss polished glossy at 1.2–2.6 m shoulder height!)
	for ri in 6:
		var rbx := float(rng.call("range_f", bx.x + 36.0, bx.z - 36.0))
		var rbz := float(rng.call("range_f", bx.y + 36.0, bx.w - 36.0))
		if not is_safe_floor.call(rbx, rbz, 0.22):
			continue
		var rby := float(sampler.call("terrain_h", rbx, rbz))
		var rr := float(rng.call("range_f", 1.6, 2.5))
		# Glossy dark-oiled hide-rubbed waist boulder + pale lichened crown above browser reach!
		RfGeo._add_ellipsoid(B_rub, Vector3(rbx, rby + rr * 0.62, rbz), Vector3(rr, rr * 0.92, rr * 0.85),
			Color(0.56, 0.52, 0.46), Color(0.26, 0.22, 0.19), 14, 9, 1.0, 0.0, 7, 0.06)
		stats["rubbing_rocks_built"] = int(stats["rubbing_rocks_built"]) + 1

	# 4. Pleistocene Bone Yards (`PLAN.md` §3: bleached ribcages, mammoth tusks & vertebræ at talus & Smilodon lairs!)
	for by_i in 5:
		var yx := float(rng.call("range_f", bx.x + 38.0, bx.z - 38.0))
		var yz := float(rng.call("range_f", bx.y + 38.0, bx.w - 38.0))
		if station_id == "mesas" and by_i == 0:
			yx = -785.0; yz = 148.0 # Smilodon talus bone-yard lair NW of Knob 7!
		if not is_safe_floor.call(yx, yz, 0.28):
			continue
		var yy := float(sampler.call("terrain_h", yx, yz))
		var yaw_b := float(rng.call("range_f", 0.0, TAU))
		var fwd_b := Vector3(cos(yaw_b), 0.0, sin(yaw_b))
		var rgt_b := Vector3(-sin(yaw_b), 0.0, cos(yaw_b))
		# Spine + 5 pairs of arched bleached megafauna ribs + curved tusk!
		RfGeo._add_tube(B_bone, [Vector3(yx, yy + 0.22, yz) - fwd_b * 1.6, Vector3(yx, yy + 0.32, yz) + fwd_b * 1.6],
			[0.16, 0.12], [Color(0.84, 0.78, 0.66), Color(0.76, 0.70, 0.58)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
		for rk in 5:
			var sp_p := Vector3(yx, yy + 0.28, yz) + fwd_b * (-1.1 + float(rk) * 0.55)
			for sd_r: float in [-1.0, 1.0]:
				var r_mid := sp_p + rgt_b * (sd_r * 0.85) + Vector3(0.0, 0.78, 0.0)
				var r_tip := sp_p + rgt_b * (sd_r * 1.15) + Vector3(0.0, 0.05, 0.0)
				RfGeo._add_tube(B_bone, [sp_p, r_mid, r_tip], [0.075, 0.060, 0.025],
					[Color(0.82, 0.76, 0.64), Color(0.92, 0.88, 0.78), Color(0.70, 0.64, 0.52)], 6, 1.0, 1.0, 1.0, 1.0, 0.0)
		RfGeo._add_tube(B_bone, [
			Vector3(yx, yy + 0.12, yz) + fwd_b * 1.9,
			Vector3(yx, yy + 0.36, yz) + fwd_b * 3.1 + rgt_b * 0.65,
			Vector3(yx, yy + 1.05, yz) + fwd_b * 3.8 + rgt_b * 0.35,
		], [0.15, 0.11, 0.022], [Color(0.78, 0.72, 0.58), Color(0.90, 0.86, 0.74), Color(0.94, 0.90, 0.80)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
		stats["boneyards_built"] = int(stats["boneyards_built"]) + 1

	# 5. Kimr Cultural Marks (`KIMR.md` §3: Kaolin Aurochs-Skull Totem Poles on `gate` Funeral Road & `mesas` Pueblo Approach!)
	if station_id in ["gate", "mesas"]:
		var n_poles := 6 if station_id == "gate" else 4
		for pi in n_poles:
			var px: float
			var pz: float
			if station_id == "gate":
				# Along SW Funeral Road bank approaching Causeway 3 `(-225, 395) -> (-185, 325)`!
				var u_p := float(pi) / float(maxi(1, n_poles - 1))
				var side_p := -1.0 if (pi % 2 == 0) else 1.0
				px = lerpf(-236.0, -184.0, u_p) + side_p * 9.5
				pz = lerpf(406.0, 328.0, u_p) + side_p * 5.2
			else:
				# Perimeter territory markers along the south approach to the Kimr Pueblo yard `(-732..-658, 304..314)`!
				px = -732.0 + float(pi) * 24.0
				pz = 314.0 - float(pi % 2) * 8.0
			var py := float(sampler.call("terrain_h", px, pz))
			if float(sampler.call("water_h", px, pz)) > py - 0.15:
				continue
			var ph := 4.4 + float(pi % 2) * 0.55
			# Larch pole painted with red-ochre bands + kaolin-white Great Aurochs skull & 1.7 m sweeping lyre horns on top!
			RfGeo._add_tube(B_totem, [Vector3(px, py - 0.5, pz), Vector3(px, py + ph, pz)],
				[0.14, 0.095], [Color(0.46, 0.34, 0.24), Color(0.64, 0.24, 0.14)], 7, 1.2, 0.8, 1.0, 1.0, 0.0)
			var sk_p := Vector3(px, py + ph + 0.18, pz)
			RfGeo._add_tube(B_bone, [sk_p + Vector3(0.0, 0.22, -0.10), sk_p + Vector3(0.0, -0.36, 0.38)],
				[0.26, 0.11], [Color(0.92, 0.89, 0.82), Color(0.84, 0.80, 0.72)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
			for sd_h: float in [-1.0, 1.0]:
				RfGeo._add_tube(B_bone, [
					sk_p + Vector3(sd_h * 0.18, 0.24, -0.04),
					sk_p + Vector3(sd_h * 0.72, 0.42, 0.14),
					sk_p + Vector3(sd_h * 0.88, 0.78, 0.48),
				], [0.095, 0.062, 0.016], [Color(0.76, 0.70, 0.56), Color(0.88, 0.82, 0.68), Color(0.16, 0.14, 0.13)], 7, 1.0, 1.0, 1.0, 1.0, 0.0)
			stats["kimr_totems_built"] = int(stats["kimr_totems_built"]) + 1

	var add_static := func(buf: Dictionary, mat: Material, nm: String, label: String) -> void:
		var m := RfGeo._commit_mesh(buf, false)
		if m == null:
			return
		var mi := MeshInstance3D.new()
		mi.name = nm
		mi.mesh = m
		mi.material_override = mat
		mi.set_meta("krator", {"id": "labyrinth_sign/" + nm.to_snake_case(), "name": label, "label": label, "kit": "labyrinth_sign"})
		_lb_root.add_child(mi)

	add_static.call(B_strata, mat_basalt if station_id in ["mesas", "pits"] else mat_gneiss,
		"ChaosStratigraphyOutcrops", "Three-Tier Chaos Outcrops (Ponded Flood-Basalt & Megabreccia)")
	add_static.call(B_wallow, mat_mud, "MegafaunaWallows", "Megafauna Mud & Dust Wallows")
	add_static.call(B_rub, mat_rub, "HidePolishedRubbingRocks", "Hide-Polished Megafauna Rubbing Rocks")
	add_static.call(B_bone, mat_bone, "MegafaunaBoneYardsAndSkulls", "Pleistocene Bone Yards & Kaolin Aurochs-Skull Totems")
	add_static.call(B_totem, mat_wood, "KimrFuneralTotemPoles", "Kimr Ochre-Banded Aurochs Totem Poles")


# ==============================================================================
# 4. 5-STAGE MAMMOTH-STEPPE FLORA, GIANT WILD MELON & PIT-TARN NATIVE PLACEMENT
# ==============================================================================

func _emit_proto_multimeshes(inst_by_proto: Dictionary) -> void:
	for pkey: String in inst_by_proto.keys():
		var buf: PackedFloat32Array = inst_by_proto[pkey]
		var n_inst := int(buf.size() / 12)
		if n_inst <= 0 or not _flora_protos.has(pkey):
			continue
		var prec: Dictionary = _flora_protos[pkey]
		var sp_name := str(prec.get("species", "labyrinth_flora"))
		var guild_s := str(prec.get("guild", "steppe"))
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
			mmi.name = "Lb_%s_%s_p%d" % [sp_name, stg_s, pi]
			mmi.multimesh = mm
			if pt.get("material") is Material:
				mmi.material_override = pt["material"]
			mmi.set_meta("krator", {
				"id": "labyrinth_flora/" + sp_name,
				"name": sp_name.replace("_", " ").capitalize(),
				"label": "%s (%s · mammoth steppe)" % [sp_name.replace("_", " ").capitalize(), stg_s],
				"kit": "labyrinth_flora",
				"role": "flora:" + guild_s,
				"stage": stg_s,
			})
			_lb_root.add_child(mmi)


static func _push_xf(inst_by_proto: Dictionary, pkey: String, pos: Vector3, yaw: float, sc: float, tilt := Vector2.ZERO) -> void:
	if not inst_by_proto.has(pkey):
		inst_by_proto[pkey] = PackedFloat32Array()
	var b := Basis.from_euler(Vector3(tilt.x, yaw, tilt.y)).scaled(Vector3.ONE * sc)
	var arr: PackedFloat32Array = inst_by_proto[pkey]
	arr.append_array(PackedFloat32Array([
		b.x.x, b.y.x, b.z.x, pos.x,
		b.x.y, b.y.y, b.z.y, pos.y,
		b.x.z, b.y.z, b.z.z, pos.z,
	]))
	inst_by_proto[pkey] = arr


func _populate_steppe_flora(station_id: String, sampler: RefCounted, tarn_shallows: Array, stats: Dictionary) -> void:
	var rng := KRand.Stream.new(750800 + station_id.hash() % 9000)
	var bx: Vector4 = sampler.get("core_box")
	var inst_by_proto := {}
	var stg_counts: Dictionary = stats["stages"]

	var hero_ov := curated_hero_override(station_id, sampler)
	var hero_eye: Vector3 = hero_ov.get("eye", Vector3(1e9, 1e9, 1e9))

	# Station-specific canonical species weights (`src/55-biome-labyrinth-trees.js` LABY.PROFILES!)
	var tree_pool: Array
	var ug_pool: Array
	var grid_step := 24.0
	var p_tree := 0.42
	match station_id:
		"gate":
			tree_pool = ["silver_birch", "silver_birch", "steppe_larch", "steppe_poplar", "gallery_willow"]
			ug_pool = ["lb_sedge_forb_sward", "lb_steppe_stipa_wormwood", "lb_giant_wild_melon"]
			grid_step = 32.0 # larger 1160x1160 m box -> keep total instances lean & 60 FPS!
			p_tree = 0.38
		"paddocks":
			tree_pool = ["steppe_poplar", "steppe_poplar", "gallery_willow", "gallery_willow", "silver_birch", "steppe_larch"]
			ug_pool = ["lb_sedge_forb_sward", "lb_sedge_forb_sward", "lb_giant_wild_melon", "lb_steppe_stipa_wormwood"]
			grid_step = 21.0
			p_tree = 0.50
		"mesas":
			tree_pool = ["steppe_larch", "steppe_larch", "gallery_willow", "steppe_poplar"]
			ug_pool = ["lb_steppe_stipa_wormwood", "lb_steppe_stipa_wormwood", "lb_giant_wild_melon", "lb_dwarf_scrub_cushion"]
			grid_step = 28.0
			p_tree = 0.24 # dry BSk chaos floor: open steppe vista toward Kimr Pueblo & 4 km East Mesa!
		"pits":
			tree_pool = ["steppe_larch", "steppe_larch", "steppe_larch", "silver_birch", "gallery_willow"]
			ug_pool = ["lb_dwarf_scrub_cushion", "lb_dwarf_scrub_cushion", "lb_sedge_forb_sward"] # ZERO wild melons in cold west!
			grid_step = 23.0
			p_tree = 0.44
		_:
			tree_pool = LbSteppeFlora.TREE_SPECIES
			ug_pool = ["lb_steppe_stipa_wormwood"]

	var x := bx.x + 22.0
	while x <= bx.z - 22.0:
		var z := bx.y + 22.0
		while z <= bx.w - 22.0:
			var px := x + float(rng.call("range_f", -grid_step * 0.40, grid_step * 0.40))
			var pz := z + float(rng.call("range_f", -grid_step * 0.40, grid_step * 0.40))
			z += grid_step

			# Keep clear of hero camera lens, Hall of Heroes & stacks (`r < 345 m` on `gate`), and Knob 7 / Kimr Pueblo (`r < 72 m` on `mesas`)!
			if Vector2(px - hero_eye.x, pz - hero_eye.z).length() < 14.0:
				continue
			if station_id == "gate" and Vector2(px, pz).length() < 345.0:
				continue
			if station_id == "mesas" and Vector2(px + 685.0, pz - 250.0).length() < 72.0:
				continue

			var gh := float(sampler.call("terrain_h", px, pz))
			var wh := _eff_water_h(sampler, px, pz)
			var sl := float(sampler.call("slope", px, pz))
			if wh > gh - 0.25 or sl > 0.34:
				continue

			# 1. 5-stage Mammoth-Steppe tree placement (with browse-line crowns on mature/veteran!)
			if float(rng.call("range_f", 0.0, 1.0)) < p_tree and sl <= 0.28:
				var sp_t: String = tree_pool[int(rng.call("int_in", 0, tree_pool.size() - 1))]
				# Prefer poplar & willow near water margins, larch & birch on open benches
				var near_wet := (wh > -1e6 and (gh - wh) < 4.5)
				if near_wet and station_id != "pits":
					sp_t = "gallery_willow" if float(rng.call("range_f", 0.0, 1.0)) < 0.52 else "steppe_poplar"
				var stg_roll := float(rng.call("range_f", 0.0, 1.0))
				var stg_i := 0 if stg_roll < 0.14 else (1 if stg_roll < 0.30 else (2 if stg_roll < 0.50 else (3 if stg_roll < 0.80 else 4)))
				var stg_nm: String = LbSteppeFlora.STAGES[stg_i]
				var tkeys: Array = _flora_by_species[sp_t][stg_nm]
				var tkey: String = tkeys[int(rng.call("int_in", 0, tkeys.size() - 1))]
				_push_xf(inst_by_proto, tkey, Vector3(px, gh, pz), float(rng.call("range_f", 0.0, TAU)),
					float(rng.call("range_f", 0.88, 1.14)))
				stg_counts[stg_nm] = int(stg_counts[stg_nm]) + 1
				stats["steppe_trees"] = int(stats["steppe_trees"]) + 1

			# 2. Understory, feather-grass/wormwood, dwarf scrub & Giant Wild Melon patches!
			var n_ug := 2 if station_id in ["paddocks", "pits"] else 1
			for ui in n_ug:
				var ux := clampf(px + float(rng.call("range_f", -8.5, 8.5)), bx.x + 16.0, bx.z - 16.0)
				var uz := clampf(pz + float(rng.call("range_f", -8.5, 8.5)), bx.y + 16.0, bx.w - 16.0)
				if station_id == "gate" and Vector2(ux, uz).length() < 340.0:
					continue
				if station_id == "mesas" and Vector2(ux + 685.0, uz - 250.0).length() < 70.0:
					continue
				var ugh := float(sampler.call("terrain_h", ux, uz))
				var uwh := _eff_water_h(sampler, ux, uz)
				var usl := float(sampler.call("slope", ux, uz))
				if uwh > ugh - 0.20 or usl > 0.32:
					continue
				var ug_sp: String = ug_pool[int(rng.call("int_in", 0, ug_pool.size() - 1))]
				if ug_sp == "lb_giant_wild_melon" and (usl > 0.16 or float(rng.call("range_f", 0.0, 1.0)) > 0.42):
					ug_sp = ug_pool[0]
				var ukeys: Array = _flora_by_species[ug_sp]["cluster"]
				var ukey: String = ukeys[int(rng.call("int_in", 0, ukeys.size() - 1))]
				_push_xf(inst_by_proto, ukey, Vector3(ux, ugh, uz), float(rng.call("range_f", 0.0, TAU)),
					float(rng.call("range_f", 0.88, 1.16)))
				stats["steppe_clusters"] = int(stats["steppe_clusters"]) + 1
				if ug_sp == "lb_giant_wild_melon":
					stats["wild_melon_patches"] = int(stats["wild_melon_patches"]) + 1
		x += grid_step

	# 3. Strictly on `pits`: populate the 2,858 m cold Pit Tarn shallows with Krator's iridescent tarn-lilies & glass reeds!
	if station_id == "pits" and not tarn_shallows.is_empty():
		var t_keys: Array = _flora_by_species["lb_pit_tarn_iridescent"]["cluster"]
		for ts_v: Variant in tarn_shallows:
			var ts: Vector3 = ts_v
			var jx := ts.x + float(rng.call("range_f", -1.1, 1.1))
			var jz := ts.z + float(rng.call("range_f", -1.1, 1.1))
			var jgh := float(sampler.call("terrain_h", jx, jz))
			if jgh < ts.y - 0.04:
				var tk: String = t_keys[int(rng.call("int_in", 0, t_keys.size() - 1))]
				_push_xf(inst_by_proto, tk, Vector3(jx, ts.y, jz), float(rng.call("range_f", 0.0, TAU)),
					float(rng.call("range_f", 1.45, 2.05)))
				stats["pit_tarn_iridescent"] = int(stats["pit_tarn_iridescent"]) + 1
				stats["steppe_clusters"] = int(stats["steppe_clusters"]) + 1

	_emit_proto_multimeshes(inst_by_proto)


# ==============================================================================
# 5. SKY-COUPLED 1.11–1.39 ATM CANYON-STEPPE ATMOSPHERE (ZERO NIGHT GLOW!)
# ==============================================================================

func _sync_labyrinth_env(env: Environment, sky_obj: Object, station_id: String, night_k: float) -> void:
	if env == null:
		return
	var day_k := 1.0 - clampf(night_k, 0.0, 1.0)
	var look_d: Dictionary = sky_obj.get("look_now") if sky_obj.get("look_now") is Dictionary else {}
	var sky_fog_lin := Color(0.55, 0.62, 0.66)
	if look_d.has("fogC") and look_d["fogC"] is Color:
		sky_fog_lin = (look_d["fogC"] as Color).srgb_to_linear()

	# Subtle station microclimate tint (`gate` Cfb morning river mist, `mesas` BSk dry loess warmth, `pits` Dfc crisp subalpine blue)
	var tint := Color(1.0, 1.0, 1.0)
	var base_dens := 0.00010
	match station_id:
		"gate":
			tint = Color(0.98, 1.0, 0.99); base_dens = 0.00011
		"paddocks":
			tint = Color(0.99, 1.0, 0.98); base_dens = 0.00010
		"mesas":
			tint = Color(1.04, 0.99, 0.92); base_dens = 0.00009
		"pits":
			tint = Color(0.95, 0.99, 1.04); base_dens = 0.00008

	env.fog_enabled = true
	env.fog_light_color = Color(sky_fog_lin.r * tint.r, sky_fog_lin.g * tint.g, sky_fog_lin.b * tint.b)
	env.fog_density = lerpf(base_dens * 0.45, base_dens, day_k)
	env.fog_light_energy = lerpf(0.05, 0.76, day_k)
	env.fog_sun_scatter = lerpf(0.0, 0.08, day_k)
	env.fog_aerial_perspective = lerpf(0.03, 0.24, day_k)

	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = lerpf(0.0004, 0.0014 if station_id == "gate" else 0.0009, day_k)
	env.volumetric_fog_albedo = Color(0.88, 0.88, 0.86)
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0
	env.volumetric_fog_anisotropy = 0.48
	env.volumetric_fog_sky_affect = 0.0
