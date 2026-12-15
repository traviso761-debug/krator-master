extends RefCounted
## Dedicated Naica-Grade Crystal Caves & Active Tungang Geothermal Hold Builder
## (`godot/hearths_gills/hg_crystal_caves.gd`).
##
## Rebuilds `hearths/crystals` ("Cave of Crystals — Selenite Megabeams & Feeder Well") and
## `hearths/hold` ("Tungang Hearth Hold — Active Geothermal Storey & Chandeliers") directly from
## the canonical `KSPELEO` & `KKARST` export (`res://data/biome-testbed/hearths/speleo_cave.json`):
##   - Hides the Z-fighting flat `CoreTerrain`/`FarTerrain` heightfield sheets so the real 33-chunk
##     3D `KCAVERN` surface-nets rock mesh forms 100% of both storeys' floors, walls, vaults, and shelves.
##   - Dresses `KCAVERN` rock with 3-layer triplanar `cavern_gypsum_rock.gdshader` (lake limestone +
##     rust-red iron-oxide vault staining + white crystalline gypsum evaporite floor/waterline crust).
##   - Dresses exported `host_solid_54__blades` (~18,000 floor shark-teeth & ceiling gypsum blades)
##     with translucent `selenite_crystal.gdshader` and `host_solid_49..53` with daylight sky discs.
##   - Instances all 291 canonical monoclinic chisel-tip selenite megabeams (6..18 m, wall-to-wall)
##     and all 324 multi-prism selenite crystal block clusters (~1,200 prisms) with per-instance
##     vent-daylight & 55 C feeder-well optical scattering (`INSTANCE_CUSTOM`).
##   - Builds all 189 canonical branching hypogene gypsum chandeliers, 111 fluted stalactites, and
##     43 stalagmites on Storey 0 (`hearths/hold`).
##   - Adds time-of-day coupled volumetric daylight shafts down the 4 cupola vent throats, 55 C
##     milky-jade `sulphur_thermal_water.gdshader` pools & feeder-well water, shaded rising steam
##     plumes, camera-coupled spelunker headlamp, and 100% rock-grounded Tungang dark-crop beds & trade cargo.

const SELENITE_SHADER := preload("res://shaders/selenite_crystal.gdshader")
const CAVERN_ROCK_SHADER := preload("res://shaders/cavern_gypsum_rock.gdshader")
const THERMAL_WATER_SHADER := preload("res://shaders/sulphur_thermal_water.gdshader")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const RsFaunaSites := preload("res://ring_sea_hyperjungle/rs_fauna_and_sites.gd")

const SPELEO_JSON_PATH := "res://data/biome-testbed/hearths/speleo_cave.json"

static var _cached_cave_data: Dictionary = {}


static func load_cave_data() -> Dictionary:
	if not _cached_cave_data.is_empty():
		return _cached_cave_data
	var raw: Variant = KData.read_json(SPELEO_JSON_PATH)
	if raw is Dictionary:
		_cached_cave_data = raw as Dictionary
	return _cached_cave_data


static func extra_station_pois(biome_id: String, station_id: String) -> Array:
	if biome_id != "hearths":
		return []
	var out: Array = []
	if station_id == "crystals":
		out.append({
			"label": "[Crystal Cave] Among the Selenite Megabeams & Bladed Floor",
			"eye": Vector3(-500.82, -38.36, -363.18),
			"target": Vector3(-523.46, -31.06, -371.15),
		})
		out.append({
			"label": "[Crystal Cave] The 55 C Feeder Well Shaft (29 m Down to Active Water)",
			"eye": Vector3(-509.98, -37.46, -367.33),
			"target": Vector3(-514.03, -69.00, -367.83),
		})
		out.append({
			"label": "[Crystal Cave] Daylight Shafts Down the Cupola Vent Throats",
			"eye": Vector3(-488.49, -38.26, -372.78),
			"target": Vector3(-497.49, -12.50, -379.78),
		})
		out.append({
			"label": "[Tungang Hold] North Levelled Hall, Brazier & Hearth-Wax Stores",
			"eye": Vector3(-527.20, -38.75, -326.50),
			"target": Vector3(-531.50, -39.80, -316.50),
		})
	elif station_id == "hold":
		out.append({
			"label": "[Crystal Cave] Active Storey Hypogene Gypsum Chandeliers & Scalding Pool",
			"eye": Vector3(-487.29, -64.80, -352.72),
			"target": Vector3(-513.10, -53.20, -361.84),
		})
		out.append({
			"label": "[Crystal Cave] Across the 50 C Sulphurous Pool Under the Feeder Well",
			"eye": Vector3(-471.50, -66.60, -349.20),
			"target": Vector3(-508.00, -61.50, -362.50),
		})
		out.append({
			"label": "[Tungang Hold] Active-Storey Shore Terrace, Dark-Crop Fungus Beds & Cargo",
			"eye": Vector3(-473.20, -64.80, -341.50),
			"target": Vector3(-481.40, -66.90, -348.60),
		})
		out.append({
			"label": "[Hazard] The 96 C Fumarole Steam Shaft",
			"eye": Vector3(-661.50, -66.40, -367.20),
			"target": Vector3(-669.92, -55.00, -373.82),
		})
	return out


static func build_hearths_crystal_cavern(
	host_pass: Node3D,
	pass_root: Node3D,
	station_id: String,
	world_root: Node3D,
	cam: Camera3D,
	hazard_world: Variant,
	repo_root: String,
	tex_fn: Callable,
	spawn_glb_fn: Callable,
	stats: Dictionary
) -> Dictionary:
	var data := load_cave_data()
	var state := {
		"crystal_mats": [],
		"vent_cone_mats": [],
		"vent_sky_mat": null,
		"vent_spots": [],
		"headlamp": null,
	}

	var hearths_tex := repo_root + "/biomes/hearths/tex/"
	var lib_dir := repo_root + "/core/materials/library/"

	var tex_limestone: Texture2D = tex_fn.call(hearths_tex + "rock.limestone.albedo.webp", "albedo")
	if tex_limestone == null:
		tex_limestone = tex_fn.call(lib_dir + "rock.limestone.ironstained/albedo.jpg", "albedo")
	var tex_ironstain: Texture2D = tex_fn.call(hearths_tex + "rock.ironstain.albedo.webp", "albedo")
	if tex_ironstain == null:
		tex_ironstain = tex_limestone
	var tex_gypsum: Texture2D = tex_fn.call(hearths_tex + "ground.gypsum.albedo.webp", "albedo")
	if tex_gypsum == null:
		tex_gypsum = tex_fn.call(lib_dir + "rock.gypsum.bedded/albedo.jpg", "albedo")
	var tex_rock_nrm: Texture2D = tex_fn.call(lib_dir + "rock.limestone.ironstained/normal.jpg", "normal")
	if tex_rock_nrm == null:
		tex_rock_nrm = tex_fn.call(lib_dir + "rock.limestone.ironstained/normal.png", "normal")

	var tex_sel_alb: Texture2D = tex_fn.call(hearths_tex + "crystal.selenite.albedo.webp", "albedo")
	if tex_sel_alb == null:
		tex_sel_alb = tex_fn.call(lib_dir + "mineral.selenite/albedo.jpg", "albedo")
	var tex_sel_nrm: Texture2D = tex_fn.call(lib_dir + "mineral.selenite/normal.jpg", "normal")
	if tex_sel_nrm == null:
		tex_sel_nrm = tex_fn.call(lib_dir + "mineral.selenite/normal.png", "normal")

	# 1. Build 3-layer hypogene cavern rock shader + selenite megabeam / blade / chandelier shaders!
	var rock_mat := ShaderMaterial.new()
	rock_mat.shader = CAVERN_ROCK_SHADER
	if tex_limestone != null:
		rock_mat.set_shader_parameter("base_rock_alb", tex_limestone)
	if tex_rock_nrm != null:
		rock_mat.set_shader_parameter("base_rock_nrm", tex_rock_nrm)
	if tex_ironstain != null:
		rock_mat.set_shader_parameter("stain_rock_alb", tex_ironstain)
	if tex_gypsum != null:
		rock_mat.set_shader_parameter("gypsum_crust_alb", tex_gypsum)
	rock_mat.set_shader_parameter("tri_scale", 0.115)
	rock_mat.set_shader_parameter("upper_storey_y", -40.0)
	rock_mat.set_shader_parameter("lower_storey_y", -70.0)
	rock_mat.set_shader_parameter("water_table_y", -69.0)
	rock_mat.set_shader_parameter("marble_skarn_mode", false)

	var sel_beam_mat := make_selenite_shader_material(
		tex_sel_alb, tex_sel_nrm,
		Color(0.84, 0.91, 0.89, 0.88),
		Color(0.80, 0.92, 0.88),
		Color(1.00, 0.68, 0.36),
		0.13, 0.036, 1.05, 18.0
	)
	var sel_blade_mat := make_selenite_shader_material(
		tex_sel_alb, tex_sel_nrm,
		Color(0.76, 0.82, 0.79, 0.93),
		Color(0.74, 0.86, 0.82),
		Color(0.98, 0.66, 0.34),
		0.20, 0.018, 0.68, 12.0
	)
	var sel_chandelier_mat := make_selenite_shader_material(
		tex_sel_alb, tex_sel_nrm,
		Color(0.88, 0.90, 0.86, 0.92),
		Color(0.84, 0.92, 0.88),
		Color(1.00, 0.72, 0.42),
		0.17, 0.026, 0.92, 15.0
	)
	(state["crystal_mats"] as Array).append_array([sel_beam_mat, sel_blade_mat, sel_chandelier_mat])

	var vent_sky_mat := StandardMaterial3D.new()
	vent_sky_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vent_sky_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	vent_sky_mat.disable_fog = true
	vent_sky_mat.albedo_color = Color(0.88, 0.93, 0.99)
	state["vent_sky_mat"] = vent_sky_mat

	# 2. Hide flat Z-fighting `CoreTerrain` & `FarTerrain` heightfield meshes (`KCAVERN` Buckets ARE the real 3D rock!)
	_hide_heightfield_terrains_and_dress_water(host_pass, pass_root, world_root, data)

	# 3. Dress all exported `world_root/Buckets` (33 rock chunks + 5 vent sky discs + 1 bladed gypsum druse mesh!)
	var blades_dressed := 0
	var sky_discs_dressed := 0
	var rock_chunks_dressed := 0
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets != null:
		for ch: Node in buckets.get_children():
			var mi := ch as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var meta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var bid := (str(meta.get("id", "")) + " " + str(meta.get("label", "")) + " " + str(meta.get("name", "")) + " " + mi.name).to_lower()
			if bid.contains("__blades") or bid.contains("bladed gypsum") or bid.contains("shark teeth"):
				mi.material_override = sel_blade_mat
				blades_dressed += 1
			elif bid.contains("daylight down") or bid.contains("host_solid_49") or bid.contains("host_solid_50") or bid.contains("host_solid_51") or bid.contains("host_solid_52") or bid.contains("host_solid_53"):
				mi.material_override = vent_sky_mat
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				sky_discs_dressed += 1
			else:
				mi.material_override = rock_mat
				rock_chunks_dressed += 1

	# 4. Outermost black/rock enclosure shell strictly OUTSIDE the `[-720..-384] x [-520..-200]` cavern box (`r = 320 m`)
	#    so exterior horizon sky never leaks at the cropped tunnel boundaries while 0% of interior chambers are clipped!
	var outer_shell := MeshInstance3D.new()
	outer_shell.name = "CavernExteriorBoundaryShell"
	var sh_sm := SphereMesh.new()
	sh_sm.radius = 320.0
	sh_sm.height = 360.0
	sh_sm.radial_segments = 32
	sh_sm.rings = 16
	var sh_mat := StandardMaterial3D.new()
	sh_mat.albedo_color = Color(0.05, 0.038, 0.03)
	sh_mat.roughness = 0.98
	sh_mat.metallic_specular = 0.02
	sh_mat.cull_mode = BaseMaterial3D.CULL_FRONT
	sh_sm.material = sh_mat
	outer_shell.mesh = sh_sm
	outer_shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	outer_shell.position = Vector3(-552.0, -45.0, -360.0)
	pass_root.add_child(outer_shell)

	# 5. Instance ALL 291 Canonical Monoclinic Selenite Megabeams & ALL 324 Multi-Prism Floor Block Clusters!
	var throats: Array = data.get("throats", [])
	var wells: Array = data.get("wells", [])
	var prism_mesh := build_monoclinic_selenite_prism_mesh(sel_beam_mat)
	var beam_xfs: Array[Transform3D] = []
	var beam_cust: Array[Color] = []

	var beams_arr: Array = data.get("beams", [])
	for br_v: Variant in beams_arr:
		var br: Array = br_v
		var rx := float(br[0]); var ry := float(br[1]); var rz := float(br[2])
		var rlen := float(br[3]); var rr := float(br[4])
		var raz := float(br[5]); var rel := float(br[6])
		var rseed := int(br[7])
		var dir := Vector3(cos(rel) * cos(raz), sin(rel), cos(rel) * sin(raz)).normalized()
		var sink := rr * 0.92
		var orig := Vector3(rx, ry + rr * 0.5 - 0.20, rz) - dir * sink
		var spin := _seed_unit(rseed, 1) * TAU
		var xf := _oriented_prism_xform(orig, dir, spin, Vector3(rr * 2.0, rlen + sink, rr * 2.0))
		beam_xfs.append(xf)
		var mid_p := orig + dir * ((rlen + sink) * 0.5)
		beam_cust.append(_eval_crystal_custom_glow(mid_p, throats, wells, _seed_unit(rseed, 2)))

	var block_parts_count := 0
	var blocks_arr: Array = data.get("blocks", [])
	for blk_v: Variant in blocks_arr:
		var blk: Array = blk_v
		var bx := float(blk[0]); var by := float(blk[1]); var bz := float(blk[2])
		var bseed := int(blk[3])
		var parts: Array = blk[4]
		for pi: int in range(parts.size()):
			var pt: Array = parts[pi]
			var pdx := float(pt[0]); var pdz := float(pt[1])
			var plen := float(pt[2]); var pr := float(pt[3])
			var ptilt := float(pt[4]); var paz := float(pt[5])
			var pdir := Vector3(sin(ptilt) * cos(paz), cos(ptilt), sin(ptilt) * sin(paz)).normalized()
			var porig := Vector3(bx + pdx, by - 0.25, bz + pdz)
			var pspin := _seed_unit(bseed, 10 + pi) * TAU
			beam_xfs.append(_oriented_prism_xform(porig, pdir, pspin, Vector3(pr * 2.0, plen + 0.25, pr * 2.0)))
			beam_cust.append(_eval_crystal_custom_glow(porig + pdir * (plen * 0.5), throats, wells, _seed_unit(bseed, 30 + pi)))
			block_parts_count += 1

	if not beam_xfs.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = prism_mesh
		mm.instance_count = beam_xfs.size()
		for i: int in range(beam_xfs.size()):
			mm.set_instance_transform(i, beam_xfs[i])
			mm.set_instance_custom_data(i, beam_cust[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "NaicaSeleniteMegabeamsAndBlocks"
		mmi.multimesh = mm
		mmi.set_meta("krator", {
			"id": "hearths_selenite_megabeams",
			"kit": "hearths",
			"class": "landform",
			"name": "Selenite (Gypsum Megacrystals & Floor Blocks)",
		})
		pass_root.add_child(mmi)

	# 6. Build ALL 189 Canonical Branching Hypogene Gypsum Chandeliers + 111 Stalactites + 43 Stalagmites on Storey 0!
	var chandeliers_arr: Array = data.get("chandeliers", [])
	var stalactites_arr: Array = data.get("stalactites", [])
	var stalagmites_arr: Array = data.get("stalagmites", [])
	var hypo_mesh := _build_hypogene_chandeliers_and_dripstone_mesh(chandeliers_arr, stalactites_arr, stalagmites_arr, sel_chandelier_mat)
	if hypo_mesh != null:
		var hypo_mi := MeshInstance3D.new()
		hypo_mi.name = "HypogeneGypsumChandeliersAndDripstone"
		hypo_mi.mesh = hypo_mesh
		hypo_mi.set_meta("krator", {
			"id": "hearths_hypogene_chandeliers",
			"kit": "hearths",
			"class": "landform",
			"name": "Gypsum Chandeliers & Hypogene Dripstone (Active Storey)",
		})
		pass_root.add_child(hypo_mi)

	# 7. Volumetric Daylight Sunbeam Shafts + `SpotLight3D`s Down the 4 Cupola Vent Throats!
	_build_vent_daylight_shafts(pass_root, throats, state)

	# 8. Steaming 55 C Feeder Wells, 96 C Fumarole Shaft, Shaded Steam Plumes & Cavern Lighting!
	var steam_mat := _make_shaded_steam_material()
	_build_wells_fumarole_and_cavern_lights(pass_root, station_id, cam, data, steam_mat, state)

	# 9. 100% Grounded Tungang Hold Setpieces: Carved Gypsum Braziers, Dark-Crop Fungus Terrace Beds,
	#    Non-ASCII `KScript` Tally Plaques & Trade Goods (`0.00 m` floating props!)
	var placed_info := _build_grounded_tungang_hold_setpieces(
		pass_root, station_id, world_root, rock_mat, spawn_glb_fn
	)
	stats["trade_props"] = int(placed_info["trade_props"])
	stats["selenite_beams"] = beams_arr.size()
	stats["selenite_blocks"] = blocks_arr.size()
	stats["selenite_block_prisms"] = block_parts_count
	stats["gypsum_chandeliers"] = chandeliers_arr.size()
	stats["hypogene_dripstone"] = stalactites_arr.size() + stalagmites_arr.size()
	stats["blades_buckets_dressed"] = blades_dressed
	stats["sky_discs_dressed"] = sky_discs_dressed
	stats["rock_chunks_dressed"] = rock_chunks_dressed
	stats["dark_crop_beds"] = int(placed_info["dark_crop_beds"])

	# 9b. Subterranean Hearth-Hold Troglobitic Fauna Guild (`selenite_cave_spinner`, `stoker-worm`, `cavern-leaper`, `zeijani_cave_olm_salamander`)
	var fauna_info := _build_troglobitic_cavern_fauna(pass_root, station_id, world_root, lib_dir, tex_fn, state)
	stats["fauna_spawned"] = int(fauna_info["fauna_total"])
	stats["fauna_total"] = int(fauna_info["fauna_total"])
	stats["fauna_species"] = int(fauna_info["fauna_species"])
	stats["species_counts"] = fauna_info["species_counts"]

	# 10. Canonical Subterranean Hazards (`Naica` 50 C saturated heat soak, wet selenite beam slip, feeder-well fall, 96 C fumarole)
	if hazard_world != null and hazard_world.get("hazards") != null:
		var hzs: Variant = hazard_world.get("hazards")
		var hz_cnt := 0
		for hz_v: Variant in (data.get("hazards", []) as Array):
			var hd: Dictionary = hz_v
			var at_a: Array = hd.get("at", [-514.0, -39.0, -366.0])
			var pos_h := Vector3(float(at_a[0]), float(at_a[1]), float(at_a[2]))
			var shp: Dictionary = (hd.get("shape", {"type": "cyl", "r": 12.0, "h": 6.0}) as Dictionary).duplicate(true)
			hzs.call("add", KHazard.record("hearths_ug_" + str(hd.get("id", hz_cnt)), pos_h, {
				"kind": str(hd.get("kind", "heat")),
				"danger": float(hd.get("danger", 0.75)),
				"shape": shp,
				"look": false,
			}))
			hz_cnt += 1
		stats["hazards_added"] = hz_cnt

	return state


static func sync_cavern_daylight_and_headlamp(state: Dictionary, cam: Camera3D, hour: float, env: Environment, sun: DirectionalLight3D) -> void:
	if state.is_empty():
		return
	var h_mod := fposmod(hour, 24.0)
	var day_k := smoothstep(5.6, 7.6, h_mod) * (1.0 - smoothstep(17.2, 19.2, h_mod))

	# Block exterior directional sun from shining straight through solid rock walls; only vent SpotLight3Ds bring daylight down!
	if sun != null:
		sun.light_energy = 0.0

	if env != null:
		# Warm humid subterranean Naica atmosphere (`0.0` volumetric fog emission!)
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.06, 0.044, 0.034)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.28, 0.23, 0.19)
		env.ambient_light_energy = 0.72
		env.fog_enabled = true
		env.fog_light_color = Color(0.18, 0.135, 0.105)
		env.fog_light_energy = 0.55
		env.fog_sun_scatter = 0.0
		env.fog_density = 0.0042
		env.fog_aerial_perspective = 0.0
		env.fog_sky_affect = 0.0
		env.volumetric_fog_enabled = false
		env.volumetric_fog_emission = Color.BLACK
		env.volumetric_fog_emission_energy = 0.0
		env.glow_bloom = 0.0
		env.glow_intensity = 0.18

	var sky_m := state.get("vent_sky_mat") as StandardMaterial3D
	if sky_m != null:
		sky_m.albedo_color = Color(0.10, 0.14, 0.22).lerp(Color(0.88, 0.93, 0.99), day_k)

	for cm: ShaderMaterial in (state.get("crystal_mats", []) as Array):
		if cm != null:
			cm.set_shader_parameter("vent_daylight", 0.12 + 1.05 * day_k)

	for cone_m: StandardMaterial3D in (state.get("vent_cone_mats", []) as Array):
		if cone_m != null:
			cone_m.albedo_color.a = 0.015 + 0.115 * day_k

	for sp: SpotLight3D in (state.get("vent_spots", []) as Array):
		if is_instance_valid(sp):
			sp.light_energy = 0.25 + 6.5 * day_k

	var lamp := state.get("headlamp") as SpotLight3D
	if is_instance_valid(lamp) and cam != null:
		lamp.global_transform = cam.global_transform.translated_local(Vector3(0.12, 0.18, 0.0))

	var t_sec := float(Time.get_ticks_msec()) * 0.001
	for f_v: Variant in (state.get("cavern_fauna", []) as Array):
		var fd: Dictionary = f_v
		var nd := fd.get("node") as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var ph := t_sec * float(fd.get("speed", 0.3)) + float(fd.get("phase", 0.0))
		var base_p: Vector3 = fd["base_pos"]
		var rad := float(fd.get("rad", 0.25))
		nd.position = Vector3(base_p.x + cos(ph) * rad, base_p.y, base_p.z + sin(ph * 0.85) * rad)
		if rad > 0.02:
			nd.rotation.y = atan2(-sin(ph), cos(ph * 0.85) * 0.85)
		var limbs: Array = fd.get("limbs", [])
		for li: int in limbs.size():
			var lp := limbs[li] as Node3D
			if lp != null:
				lp.rotation.y = sin(t_sec * 3.6 + float(li) * 1.1) * 0.14 * (1.0 if (li % 2 == 0) else -1.0)
		var tail_p := fd.get("tail") as Node3D
		if tail_p != null:
			tail_p.rotation.y = sin(t_sec * 2.2 + float(fd.get("phase", 0.0))) * 0.22


static func make_selenite_shader_material(
	alb: Texture2D,
	nrm: Texture2D,
	tint: Color,
	cool_sss: Color,
	warm_sss: Color,
	rgh: float,
	refr: float,
	gain: float,
	stria_f: float
) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = SELENITE_SHADER
	if alb != null:
		sm.set_shader_parameter("selenite_alb", alb)
	if nrm != null:
		sm.set_shader_parameter("selenite_nrm", nrm)
	sm.set_shader_parameter("body_tint", tint)
	sm.set_shader_parameter("scatter_cool", cool_sss)
	sm.set_shader_parameter("scatter_warm", warm_sss)
	sm.set_shader_parameter("base_roughness", rgh)
	sm.set_shader_parameter("refraction_strength", refr)
	sm.set_shader_parameter("scatter_gain", gain)
	sm.set_shader_parameter("striation_freq", stria_f)
	return sm


## Closed outward-wound flattened monoclinic hexagonal selenite crystal prism (`y in [0..1]`)
## with 6 longitudinal cleavage faces and a twin-ridge chisel termination (`85-host-crystals.js :: prism()`).
static func build_monoclinic_selenite_prism_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fl := 0.62
	var b_ring: Array[Vector3] = []
	var m_ring: Array[Vector3] = []
	for i: int in range(6):
		var a := float(i) / 6.0 * TAU
		b_ring.append(Vector3(0.50 * cos(a), 0.0, 0.50 * fl * sin(a)))
		m_ring.append(Vector3(0.49 * cos(a), 0.86, 0.49 * fl * sin(a)))
	var t_neg := Vector3(-0.18, 1.0, 0.015)
	var t_pos := Vector3(0.18, 1.0, -0.015)
	var mid_c := Vector3(0.0, 0.50, 0.0)

	for i: int in range(6):
		var j := (i + 1) % 6
		var u0 := float(i) / 6.0
		var u1 := float(i + 1) / 6.0
		var um := 0.5 * (u0 + u1)
		_add_outward_tri(st, b_ring[i], m_ring[i], b_ring[j], Vector2(u0, 0.0), Vector2(u0, 3.4), Vector2(u1, 0.0), mid_c)
		_add_outward_tri(st, b_ring[j], m_ring[i], m_ring[j], Vector2(u1, 0.0), Vector2(u0, 3.4), Vector2(u1, 3.4), mid_c)
		_add_outward_tri(st, b_ring[j], Vector3.ZERO, b_ring[i], Vector2(u1, 0.0), Vector2(um, 0.0), Vector2(u0, 0.0), mid_c)
		var ti := t_pos if m_ring[i].x >= 0.0 else t_neg
		var tj := t_pos if m_ring[j].x >= 0.0 else t_neg
		_add_outward_tri(st, m_ring[i], ti, m_ring[j], Vector2(u0, 3.4), Vector2(um, 4.0), Vector2(u1, 3.4), mid_c)
		if ti != tj:
			_add_outward_tri(st, m_ring[j], ti, tj, Vector2(u1, 3.4), Vector2(um, 4.0), Vector2(u1, 4.0), mid_c)

	st.generate_tangents()
	var am := st.commit()
	if mat != null:
		am.surface_set_material(0, mat)
	return am



static func _add_outward_tri(
	st: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	ua: Vector2,
	ub: Vector2,
	uc: Vector2,
	inside_ref: Vector3
) -> void:
	var n := (b - a).cross(c - a)
	var ctr := (a + b + c) / 3.0 - inside_ref
	# In Godot (`SurfaceTool`), clockwise / counter-clockwise front-face check:
	# Godot front faces have `(b - a).cross(c - a)` pointing OPPOSITE or ALONG outward normal?
	# Note: `OrganicLoft._tri` emits `[v0, v1, v2]` with explicit vertex normals; let's check Godot's front-face rule:
	# In Godot 4 Vulkan, clockwise winding in clip space / `(c - a).cross(b - a)` is front-facing!
	var n_godot := (c - a).cross(b - a)
	var v1 := b; var v2 := c; var uv1 := ub; var uv2 := uc
	if n_godot.dot(ctr) < 0.0:
		v1 = c; v2 = b; uv1 = uc; uv2 = ub
		n_godot = -n_godot
	var fn := n_godot.normalized()
	for pair: Array in [[a, ua], [v1, uv1], [v2, uv2]]:
		st.set_normal(fn)
		st.set_uv(pair[1] as Vector2)
		st.set_color(Color.WHITE)
		st.add_vertex(pair[0] as Vector3)


static func _oriented_prism_xform(origin: Vector3, dir_up: Vector3, spin: float, sc: Vector3) -> Transform3D:
	var y_ax := dir_up.normalized()
	var ref := Vector3.FORWARD if absf(y_ax.dot(Vector3.UP)) > 0.94 else Vector3.UP
	var x_ax := ref.cross(y_ax).normalized()
	var z_ax := y_ax.cross(x_ax).normalized()
	var rot_b := Basis(x_ax, y_ax, z_ax) * Basis(Vector3.UP, spin)
	return Transform3D(Basis(rot_b.x * sc.x, rot_b.y * sc.y, rot_b.z * sc.z), origin)


static func _seed_unit(seed_i: int, salt: int) -> float:
	var h := int((seed_i * 1664525 + salt * 1013904223) & 0x7fffffff)
	h = int(((h >> 13) ^ h) * 1274126177 & 0x7fffffff)
	return float(h % 100000) / 100000.0


static func _eval_crystal_custom_glow(pos: Vector3, throats: Array, wells: Array, seed_u: float) -> Color:
	var vg := 0.0
	for t_v: Variant in throats:
		var td: Dictionary = t_v
		var tc: Array = td["c"]
		var fall := maxf(0.0, float(td["ground"]) - pos.y)
		var d_xz := Vector2(pos.x - float(tc[0]), pos.z - float(tc[1])).length()
		var cone_w := 3.5 + fall * 0.34
		var k_v := (1.0 - smoothstep(0.6, cone_w, d_xz)) * smoothstep(-2.0, 6.0, fall)
		vg = maxf(vg, k_v)
	var wg := 0.0
	for w_v: Variant in wells:
		var wd: Dictionary = w_v
		var wc: Array = wd["c"]
		var w_mouth := Vector3(float(wc[0]), float(wd["mouth"]), float(wc[1]))
		var d_w := pos.distance_to(w_mouth)
		wg = maxf(wg, 0.85 * (1.0 - smoothstep(1.2, 16.5, d_w)))
	return Color(clampf(vg, 0.0, 1.0), clampf(wg, 0.0, 1.0), seed_u, 1.0)


static func _build_hypogene_chandeliers_and_dripstone_mesh(
	chandeliers: Array,
	stalactites: Array,
	stalagmites: Array,
	mat: Material
) -> ArrayMesh:
	if chandeliers.is_empty() and stalactites.is_empty() and stalagmites.is_empty():
		return null
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# 1. 189 Multi-arm radiating crystalline gypsum chandeliers fanning down from the active storey's ceiling!
	for ch_v: Variant in chandeliers:
		var ch: Array = ch_v
		var cx := float(ch[0]); var cy := float(ch[1]); var cz := float(ch[2])
		var clen := float(ch[3]); var cr := float(ch[4])
		var arms: Array = ch[5]
		var root_p := Vector3(cx, cy + 0.10, cz)
		_append_faceted_crystal_spike(st, root_p, Vector3.DOWN, cr * 0.42, maxf(0.55, cr * 0.72), 6, 1.0)
		for ai: int in range(arms.size()):
			var ar: Array = arms[ai]
			var a_az := float(ar[0]); var a_tilt := float(ar[1])
			var a_len := maxf(0.65, float(ar[2]) * 1.18)
			var a_w := maxf(0.085, float(ar[3]) * 1.45)
			var adir := Vector3(cos(a_az) * sin(a_tilt), -cos(a_tilt), sin(a_az) * sin(a_tilt)).normalized()
			var a_orig := Vector3(cx + adir.x * cr * 0.22, cy - cr * 0.14, cz + adir.z * cr * 0.22)
			_append_faceted_crystal_spike(st, a_orig, adir, a_w, a_len, 6, 0.62)
			# Delicate secondary radiating selenite spray needle on major chandelier arms!
			if a_len > 1.25 and (ai % 2 == 0):
				var sub_dir := (adir + Vector3(cos(a_az + 0.55) * 0.28, -0.22, sin(a_az + 0.55) * 0.28)).normalized()
				_append_faceted_crystal_spike(st, a_orig + adir * (a_len * 0.42), sub_dir, a_w * 0.64, a_len * 0.52, 5, 0.58)

	# 2. 111 Fluted ceiling stalactites
	for sc_v: Variant in stalactites:
		var sc: Array = sc_v
		var sx := float(sc[0]); var sy := float(sc[1]); var sz := float(sc[2])
		_append_faceted_crystal_spike(st, Vector3(sx, sy + 0.10, sz), Vector3.DOWN, maxf(0.08, float(sc[4])), maxf(0.35, float(sc[3]) + 0.10), 7, 0.88)

	# 3. 43 Floor/submerged stalagmites
	for sm_v: Variant in stalagmites:
		var sm: Array = sm_v
		var mx := float(sm[0]); var my := float(sm[1]); var mz := float(sm[2])
		_append_faceted_crystal_spike(st, Vector3(mx, my - 0.12, mz), Vector3.UP, maxf(0.10, float(sm[4])), maxf(0.35, float(sm[3]) + 0.12), 7, 0.90)

	st.generate_tangents()
	var am := st.commit()
	if mat != null:
		am.surface_set_material(0, mat)
	return am



static func _append_faceted_crystal_spike(
	st: SurfaceTool,
	origin: Vector3,
	axis_dir: Vector3,
	rad: float,
	length: float,
	sides: int,
	flat_z: float
) -> void:
	var y_ax := axis_dir.normalized()
	var ref := Vector3.FORWARD if absf(y_ax.dot(Vector3.UP)) > 0.94 else Vector3.UP
	var x_ax := ref.cross(y_ax).normalized()
	var z_ax := y_ax.cross(x_ax).normalized()
	var b_pts: Array[Vector3] = []
	var s_pts: Array[Vector3] = []
	for i: int in range(sides):
		var a := float(i) / float(sides) * TAU
		var ca := cos(a); var sa := sin(a) * flat_z
		b_pts.append(origin + x_ax * (ca * rad) + z_ax * (sa * rad))
		s_pts.append(origin + y_ax * (length * 0.78) + x_ax * (ca * rad * 0.72) + z_ax * (sa * rad * 0.72))
	var tip := origin + y_ax * length
	var mid_ref := origin + y_ax * (length * 0.45)
	for i: int in range(sides):
		var j := (i + 1) % sides
		var u0 := float(i) / float(sides)
		var u1 := float(i + 1) / float(sides)
		_add_outward_tri(st, b_pts[i], s_pts[i], b_pts[j], Vector2(u0, 0.0), Vector2(u0, 2.2), Vector2(u1, 0.0), mid_ref)
		_add_outward_tri(st, b_pts[j], s_pts[i], s_pts[j], Vector2(u1, 0.0), Vector2(u0, 2.2), Vector2(u1, 2.2), mid_ref)
		_add_outward_tri(st, s_pts[i], tip, s_pts[j], Vector2(u0, 2.2), Vector2(0.5 * (u0 + u1), 2.8), Vector2(u1, 2.2), mid_ref)


static func _hide_heightfield_terrains_and_dress_water(
	host_pass: Node3D,
	pass_root: Node3D,
	world_root: Node3D,
	data: Dictionary
) -> void:
	# 1. Hide flat exported `CoreTerrain` & `FarTerrain` visual heightfields so they never slice across 3D `KCAVERN` floors!
	if world_root != null and world_root.has_meta("ground"):
		var gnode := world_root.get_meta("ground") as Node3D
		if gnode is MeshInstance3D:
			(gnode as MeshInstance3D).visible = false
		elif gnode != null:
			var t_mi := gnode.get_node_or_null("Terrain") as MeshInstance3D
			if t_mi != null:
				t_mi.visible = false
	for p_try: String in ["Terrain", "CoreTerrain", "PageFrame/Ground/Terrain"]:
		var n_try := world_root.get_node_or_null(p_try) as MeshInstance3D
		if n_try != null:
			n_try.visible = false
	var tb := host_pass.get_parent()
	if tb != null and tb.get("far_terrain_root") is Node3D:
		(tb.get("far_terrain_root") as Node3D).visible = false

	# 2. Dress all exported water surfaces across all 4 locations + guarantee `-69.0 m` thermal water sheet under feeder wells!
	var water_mat := ShaderMaterial.new()
	water_mat.shader = THERMAL_WATER_SHADER
	var wells: Array = data.get("wells", [])
	if wells.size() >= 1:
		var w0: Array = (wells[0] as Dictionary)["c"]
		water_mat.set_shader_parameter("feeder_well_1", Vector3(float(w0[0]), -69.0, float(w0[1])))
	if wells.size() >= 2:
		var w1: Array = (wells[1] as Dictionary)["c"]
		water_mat.set_shader_parameter("feeder_well_0", Vector3(float(w1[0]), -69.0, float(w1[1])))

	var found_water := 0
	for w_path: String in ["Water", "PageFrame/Water", "PageFrame/Ground/Water"]:
		var wn := world_root.get_node_or_null(w_path)
		if wn != null:
			found_water += _apply_mat_recursive(wn, water_mat)

	if found_water == 0:
		# Ensure `hearths/crystals` also renders the 55 C sulphurous water table 29 m down its open feeder wells!
		var w_plane := MeshInstance3D.new()
		w_plane.name = "ActiveStoreySulphurWaterTable"
		var pm := PlaneMesh.new()
		pm.size = Vector2(340.0, 340.0)
		pm.subdivide_width = 32
		pm.subdivide_depth = 32
		pm.material = water_mat
		w_plane.mesh = pm
		w_plane.position = Vector3(-544.0, -69.0, -360.0)
		pass_root.add_child(w_plane)


static func _apply_mat_recursive(n: Node, mat: Material) -> int:
	var c := 0
	if n is MeshInstance3D:
		(n as MeshInstance3D).material_override = mat
		c += 1
	for ch: Node in n.get_children():
		c += _apply_mat_recursive(ch, mat)
	return c


static func _build_vent_daylight_shafts(pass_root: Node3D, throats: Array, state: Dictionary) -> void:
	for ti: int in range(throats.size()):
		var td: Dictionary = throats[ti]
		var tc: Array = td["c"]
		var tx := float(tc[0]); var tz := float(tc[1])
		var g_top := float(td["ground"])
		var r_top := float(td.get("r", 2.6)) * 0.92
		var shaft_len := g_top - (-39.8)
		var r_bot := r_top + shaft_len * 0.14

		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var segs := 20
		var rows := 8
		for ri: int in range(rows):
			var v0 := float(ri) / float(rows)
			var v1 := float(ri + 1) / float(rows)
			var y0 := g_top - v0 * shaft_len
			var y1 := g_top - v1 * shaft_len
			var rad0 := lerpf(r_top, r_bot, v0)
			var rad1 := lerpf(r_top, r_bot, v1)
			var a0 := sin(clampf(v0 * 1.15, 0.0, 1.0) * PI) * (1.0 - 0.55 * v0)
			var a1 := sin(clampf(v1 * 1.15, 0.0, 1.0) * PI) * (1.0 - 0.55 * v1)
			var c0 := Color(1.0, 0.95, 0.84, a0)
			var c1 := Color(1.0, 0.95, 0.84, a1)
			for si: int in range(segs):
				var ang0 := float(si) / float(segs) * TAU
				var ang1 := float(si + 1) / float(segs) * TAU
				var d0 := Vector3(cos(ang0), 0.0, sin(ang0))
				var d1 := Vector3(cos(ang1), 0.0, sin(ang1))
				var p00 := Vector3(tx, y0, tz) + d0 * rad0
				var p10 := Vector3(tx, y0, tz) + d1 * rad0
				var p01 := Vector3(tx, y1, tz) + d0 * rad1
				var p11 := Vector3(tx, y1, tz) + d1 * rad1
				for tri_pts: Array in [[[p00, d0, c0], [p10, d1, c0], [p01, d0, c1]], [[p10, d1, c0], [p11, d1, c1], [p01, d0, c1]]]:
					for vp: Array in tri_pts:
						st.set_normal(vp[1] as Vector3)
						st.set_color(vp[2] as Color)
						st.add_vertex(vp[0] as Vector3)

		var cone_mat := StandardMaterial3D.new()
		cone_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cone_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		cone_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		cone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cone_mat.vertex_color_use_as_albedo = true
		cone_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		cone_mat.disable_fog = false
		cone_mat.albedo_color = Color(1.0, 0.95, 0.85, 0.12)
		(state["vent_cone_mats"] as Array).append(cone_mat)

		var c_mi := MeshInstance3D.new()
		c_mi.name = "VentDaylightShaft_%d" % ti
		c_mi.mesh = st.commit()
		c_mi.material_override = cone_mat
		c_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pass_root.add_child(c_mi)

		var sp := SpotLight3D.new()
		sp.name = "VentDaylightSpot_%d" % ti
		sp.light_color = Color(1.0, 0.95, 0.86)
		sp.light_energy = 6.5
		sp.spot_range = 62.0
		sp.spot_angle = 26.0
		sp.spot_attenuation = 1.1
		sp.shadow_enabled = false
		sp.light_volumetric_fog_energy = 0.0
		sp.position = Vector3(tx, g_top + 1.5, tz)
		sp.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		pass_root.add_child(sp)
		(state["vent_spots"] as Array).append(sp)


static func _make_shaded_steam_material() -> StandardMaterial3D:
	var stm := StandardMaterial3D.new()
	stm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	stm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	stm.vertex_color_use_as_albedo = true
	stm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	stm.billboard_keep_scale = true
	stm.albedo_texture = OrganicLoft.make_soft_radial_puff_texture()
	stm.albedo_color = Color(0.90, 0.92, 0.93, 0.34)
	stm.roughness = 0.96
	stm.emission_enabled = false
	return stm


static func _spawn_steam_plume(parent: Node3D, pos: Vector3, quad_sz: float, rise_vel: float, amt: int, steam_mat: Material) -> void:
	var cp := CPUParticles3D.new()
	cp.position = pos
	cp.amount = amt
	cp.lifetime = 4.2
	cp.preprocess = 2.5
	var qm := QuadMesh.new()
	qm.size = Vector2(quad_sz, quad_sz)
	qm.material = steam_mat
	cp.mesh = qm
	cp.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	cp.emission_sphere_radius = quad_sz * 0.35
	cp.direction = Vector3(0.04, 1.0, 0.03)
	cp.spread = 18.0
	cp.initial_velocity_min = rise_vel * 0.65
	cp.initial_velocity_max = rise_vel * 1.25
	cp.gravity = Vector3(0.0, 0.14, 0.0)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.22, 0.72, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 0.96, 0.92, 0.0),
		Color(0.95, 0.95, 0.94, 0.52),
		Color(0.90, 0.92, 0.94, 0.30),
		Color(0.86, 0.88, 0.92, 0.0),
	])
	cp.color_ramp = grad
	parent.add_child(cp)


static func _build_wells_fumarole_and_cavern_lights(
	pass_root: Node3D,
	station_id: String,
	cam: Camera3D,
	data: Dictionary,
	steam_mat: Material,
	state: Dictionary
) -> void:
	# 1. Warm orange-amber thermal glow & rising steam up the 2 feeder wells (`49-host-stage.js :: WELL_GLOW`)
	for wi: int in range((data.get("wells", []) as Array).size()):
		var wd: Dictionary = data["wells"][wi]
		var wc: Array = wd["c"]
		var wx := float(wc[0]); var wz := float(wc[1])
		var w_mouth := float(wd["mouth"])
		var w_lvl := float(wd["level"])

		for y_lt: Array in [[w_mouth + 1.6, 3.2, 36.0], [(w_mouth + w_lvl) * 0.5, 2.4, 24.0], [w_lvl + 1.8, 2.8, 38.0]]:
			var wl := OmniLight3D.new()
			wl.light_color = Color(1.0, 0.60, 0.28)
			wl.light_energy = float(y_lt[1])
			wl.omni_range = float(y_lt[2])
			wl.omni_attenuation = 1.25
			wl.shadow_enabled = false
			wl.light_volumetric_fog_energy = 0.0
			wl.position = Vector3(wx, float(y_lt[0]), wz)
			pass_root.add_child(wl)

		_spawn_steam_plume(pass_root, Vector3(wx, w_lvl + 0.6, wz), 3.6, 1.8, 16, steam_mat)
		_spawn_steam_plume(pass_root, Vector3(wx, w_mouth - 0.8, wz), 3.2, 1.3, 18, steam_mat)

	# 2. 96 C Fumarole roaring steam shaft & scalding active-storey pools (`89x-host-air.js`)
	if data.get("fumarole") is Dictionary:
		var fd: Dictionary = data["fumarole"]
		var fc: Array = fd["c"]
		var fx := float(fc[0]); var fz := float(fc[1])
		for fy_step: float in [-68.2, -58.0, -44.0, -30.0]:
			_spawn_steam_plume(pass_root, Vector3(fx, fy_step, fz), 3.0, 2.6, 14, steam_mat)
		var fl := OmniLight3D.new()
		fl.light_color = Color(1.0, 0.54, 0.24)
		fl.light_energy = 2.6
		fl.omni_range = 30.0
		fl.shadow_enabled = false
		fl.light_volumetric_fog_energy = 0.0
		fl.position = Vector3(fx, -64.5, fz)
		pass_root.add_child(fl)

	for pi: int in range((data.get("pools", []) as Array).size()):
		var pd: Dictionary = data["pools"][pi]
		if int(pd.get("temp", 25)) >= 41:
			var pc: Array = pd["c"]
			_spawn_steam_plume(pass_root, Vector3(float(pc[0]), -68.4, float(pc[1])), 5.4, 0.9, 16, steam_mat)

	# 3. Ambient crystal-chamber bounce fills so giant megabeam facets & active-storey chandeliers catch crisp mineral highlights!
	var chamber_fills := [
		[Vector3(-516.0, -32.0, -366.0), Color(0.92, 0.88, 0.80), 2.35, 58.0],
		[Vector3(-526.0, -35.0, -334.0), Color(1.00, 0.82, 0.58), 1.95, 44.0],
		[Vector3(-678.0, -34.0, -365.0), Color(0.96, 0.78, 0.54), 1.85, 46.0],
		[Vector3(-503.0, -56.5, -360.0), Color(0.96, 0.82, 0.64), 2.85, 56.0],
		[Vector3(-625.0, -61.0, -526.0), Color(1.00, 0.80, 0.54), 2.35, 46.0],
	]
	for cf: Array in chamber_fills:
		var cl := OmniLight3D.new()
		cl.position = cf[0] as Vector3
		cl.light_color = cf[1] as Color
		cl.light_energy = float(cf[2])
		cl.omni_range = float(cf[3])
		cl.omni_attenuation = 1.05
		cl.shadow_enabled = false
		cl.light_volumetric_fog_energy = 0.0
		pass_root.add_child(cl)

	# 4. Visitor Spelunker Headlamp (`49-host-stage.js :: LAMP`) coupled to the active camera!
	var headlamp := SpotLight3D.new()
	headlamp.name = "SpelunkerCameraHeadlamp"
	headlamp.light_color = Color(1.0, 0.95, 0.88)
	headlamp.light_energy = 2.85 if station_id == "crystals" else 3.15
	headlamp.spot_range = 78.0
	headlamp.spot_angle = 44.0
	headlamp.spot_attenuation = 1.05
	headlamp.shadow_enabled = false
	headlamp.light_volumetric_fog_energy = 0.0
	if cam != null:
		headlamp.global_transform = cam.global_transform
	pass_root.add_child(headlamp)
	state["headlamp"] = headlamp


## Raycasts / vertex-snaps exact solid rock floor height from `world_root/Buckets` at `(wx, wz)` near `expected_y`
## so zero Tungang props, braziers, or dark-crop fungus beds EVER float in mid-air or over water!
static func sample_cavern_rock_floor_y(world_root: Node3D, wx: float, wz: float, expected_y: float) -> float:
	var buckets := world_root.get_node_or_null("Buckets") if world_root != null else null
	if buckets == null:
		return expected_y
	var best_y := NAN
	var best_d2 := 9.0 # search within 3.0 m radius in XZ and `expected_y - 4.0 .. expected_y + 3.0` in Y
	for ch: Node in buckets.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or mi.mesh == null or not String(mi.name).contains("rock"):
			continue
		var aabb := mi.mesh.get_aabb()
		var lp := Vector3(wx, expected_y, wz) - mi.position
		if lp.x < aabb.position.x - 3.0 or lp.x > aabb.end.x + 3.0 or lp.z < aabb.position.z - 3.0 or lp.z > aabb.end.z + 3.0:
			continue
		if lp.y < aabb.position.y - 4.0 or lp.y > aabb.end.y + 4.0:
			continue
		var arr := mi.mesh.surface_get_arrays(0)
		if arr.size() <= Mesh.ARRAY_VERTEX or not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nrms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if (arr.size() > Mesh.ARRAY_NORMAL and arr[Mesh.ARRAY_NORMAL] is PackedVector3Array) else PackedVector3Array()
		var has_n := nrms.size() == verts.size()
		for vi: int in range(verts.size()):
			if has_n and nrms[vi].y < 0.45:
				continue
			var vp := mi.position + verts[vi]
			if vp.y < expected_y - 3.2 or vp.y > expected_y + 2.4:
				continue
			var d2 := (vp.x - wx) * (vp.x - wx) + (vp.z - wz) * (vp.z - wz)
			if d2 < best_d2:
				best_d2 = d2
				best_y = vp.y
	return best_y if is_finite(best_y) else expected_y


static func _build_grounded_tungang_hold_setpieces(
	pass_root: Node3D,
	station_id: String,
	world_root: Node3D,
	rock_mat: Material,
	spawn_glb_fn: Callable
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "TungangHoldGroundedSetpieces"
	pass_root.add_child(grp)

	var ember_mat := StandardMaterial3D.new()
	ember_mat.albedo_color = Color(0.95, 0.55, 0.18)
	ember_mat.roughness = 0.65
	ember_mat.emission_enabled = true
	ember_mat.emission = Color(1.0, 0.52, 0.14)
	ember_mat.emission_energy_multiplier = 1.85

	var fung_cap_mat := StandardMaterial3D.new()
	fung_cap_mat.vertex_color_use_as_albedo = true
	fung_cap_mat.roughness = 0.84
	fung_cap_mat.metallic = 0.0
	fung_cap_mat.metallic_specular = 0.12
	fung_cap_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	# On `hold`, seat a rock-anchored `-67.50 m` Tungang shore terrace bench grounded down to `-71.65 m` inside the main active chamber
	# (`-481.0, -67.50, -348.0`) so zero props or dark-crop fungus beds ever float over water or get clipped at tile edges!
	if station_id == "hold":
		var shelf_bench := MeshInstance3D.new()
		shelf_bench.name = "TungangLandingRockBench"
		shelf_bench.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(14.5, 4.2, 10.5), 0.24, rock_mat, 905, 14, 8)
		shelf_bench.position = Vector3(-481.0, -71.65, -348.2)
		grp.add_child(shelf_bench)

	# Grounded Tungang hearth-wax stone braziers along dry rock thresholds (`0` floating props!)
	var brazier_anchors := [
		Vector3(-523.5, -40.2, -338.0),
		Vector3(-530.0, -40.55, -319.5),
		Vector3(-506.0, -39.9, -356.0),
	] if station_id == "crystals" else [
		Vector3(-477.6, -67.50, -345.6),
		Vector3(-485.4, -67.50, -346.4),
		Vector3(-484.8, -67.50, -351.4),
	]
	for bi: int in range(brazier_anchors.size()):
		var ba: Vector3 = brazier_anchors[bi]
		var fy := sample_cavern_rock_floor_y(world_root, ba.x, ba.z, ba.y) if station_id == "crystals" else ba.y
		_spawn_carved_stone_brazier(grp, Vector3(ba.x, fy, ba.z), rock_mat, ember_mat, 901 + bi)

	# 4 Canonical Tungang Trade Goods seated strictly on the levelled dry Hold floors (`-40.55 m` North Hall on `crystals`, `-67.50 m` Shore Terrace on `hold`)!
	var trade_base := Vector3(-531.6, -40.55, -316.8) if station_id == "crystals" else Vector3(-479.4, -67.50, -347.2)
	var ug_trade_paths: Array[String] = [
		"res://data/props/trade/zeijani_alecap_fungal_crock_rack.glb",
		"res://data/props/trade/machine_wax_ingot_crate.glb",
		"res://data/props/trade/frost_coral_brine_carboy.glb",
		"res://data/characters/pieces/props/msh_tungang_lamp_staff.glb",
	]
	var trade_cnt := 0
	for ti: int in range(ug_trade_paths.size()):
		var px := trade_base.x + float(ti % 2) * 1.15 - 0.55
		var pz := trade_base.z + float(ti / 2) * 1.05 - 0.45
		var py := sample_cavern_rock_floor_y(world_root, px, pz, trade_base.y) if station_id == "crystals" else trade_base.y
		var spawned: Variant = spawn_glb_fn.call(grp, ug_trade_paths[ti], Vector3(px, py - 0.02, pz), float(ti) * 0.65)
		if spawned == null and ti == 0:
			spawned = spawn_glb_fn.call(grp, "res://data/props/trade/combtree_honey_wax_firkin.glb", Vector3(px, py - 0.02, pz), float(ti) * 0.65)
		if spawned != null:
			trade_cnt += 1

	# Non-ASCII Tungang `KScript` stone tally plaque seated beside the Hold stores (`0` English Label3Ds!)
	var plq_y := sample_cavern_rock_floor_y(world_root, trade_base.x + 1.45, trade_base.z - 0.4, trade_base.y) if station_id == "crystals" else trade_base.y
	var stele := MeshInstance3D.new()
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.75, 1.35, 0.28), 0.08, rock_mat, 777)
	stele.position = Vector3(trade_base.x + 1.45, plq_y - 0.12, trade_base.z - 0.4)
	grp.add_child(stele)
	var qm_p := QuadMesh.new()
	qm_p.size = Vector2(0.54, 0.24)
	var plaque := MeshInstance3D.new()
	plaque.mesh = qm_p
	plaque.material_override = KScript.qori_plaque_mat("tungang loi " + station_id)
	plaque.position = Vector3(0.0, 0.88, 0.16)
	stele.add_child(plaque)

	# Sculpted 3D Tungang Dark-Crop Fungus Terrace Beds (`riftrim/PLAN.md:287-288`) on the dry `-67.50 m` Terrace!
	var bed_cnt := 0
	var bed_sites := [
		Vector3(-482.8, -67.50, -347.2),
		Vector3(-485.6, -67.50, -349.2),
		Vector3(-482.4, -67.50, -350.4),
		Vector3(-479.2, -67.50, -350.6),
		Vector3(-476.5, -67.50, -349.6),
	] if station_id == "hold" else [
		Vector3(-567.5, -36.55, -318.5),
		Vector3(-534.0, -40.55, -315.2),
	]
	var bed_mesh := _build_dark_crop_fungus_bed_mesh(fung_cap_mat)
	for bsi: int in range(bed_sites.size()):
		var bs: Vector3 = bed_sites[bsi]
		var by := sample_cavern_rock_floor_y(world_root, bs.x, bs.z, bs.y) if station_id == "crystals" else bs.y
		var curb := MeshInstance3D.new()
		curb.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.35, 0.36, 1.35), 0.10, rock_mat, 940 + bsi)
		curb.position = Vector3(bs.x, by - 0.08, bs.z)
		curb.rotation.y = float(bsi) * 0.42
		var caps_mi := MeshInstance3D.new()
		caps_mi.mesh = bed_mesh
		caps_mi.position = Vector3(0.0, 0.28, 0.0)
		curb.add_child(caps_mi)
		curb.set_meta("krator", {"id": "tungang_dark_crop_bed", "kit": "hearths", "class": "flora", "name": "Tungang Dark-Crop Cavern Fungus Bed"})
		grp.add_child(curb)
		bed_cnt += 1

	return {"trade_props": trade_cnt, "dark_crop_beds": bed_cnt}


static func _spawn_carved_stone_brazier(parent: Node3D, pos: Vector3, rock_mat: Material, ember_mat: Material, seed_i: int) -> void:
	var br := Node3D.new()
	br.name = "TungangWaxBrazier_%d" % seed_i
	br.position = pos
	var ped := MeshInstance3D.new()
	ped.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.68, 0.96, 0.68), 0.12, rock_mat, seed_i)
	ped.position = Vector3(0.0, -0.08, 0.0)
	br.add_child(ped)
	var bowl := MeshInstance3D.new()
	bowl.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.86, 0.28, 0.86), 0.10, rock_mat, seed_i + 17)
	bowl.position = Vector3(0.0, 0.82, 0.0)
	br.add_child(bowl)
	var wax_flame := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.24
	sp.height = 0.26
	sp.radial_segments = 12
	sp.rings = 6
	sp.material = ember_mat
	wax_flame.mesh = sp
	wax_flame.position = Vector3(0.0, 1.06, 0.0)
	br.add_child(wax_flame)

	var lt := OmniLight3D.new()
	lt.light_color = Color(1.0, 0.78, 0.46)
	lt.light_energy = 2.45
	lt.omni_range = 28.0
	lt.omni_attenuation = 1.15
	lt.shadow_enabled = false
	lt.light_volumetric_fog_energy = 0.0
	lt.position = Vector3(0.0, 1.55, 0.0)
	br.add_child(lt)
	br.set_meta("krator", {"id": "tungang_hearth_wax_brazier", "kit": "hearths", "name": "Tungang Hearth-Wax Stone Brazier"})
	parent.add_child(br)


static func _build_dark_crop_fungus_bed_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_stem := OrganicLoft.srgb(0.82, 0.78, 0.70)
	var c_cap_in := OrganicLoft.srgb(0.66, 0.54, 0.44)
	var c_cap_rim := OrganicLoft.srgb(0.88, 0.82, 0.72)
	for mi: int in range(11):
		var mx := -0.82 + float(mi % 4) * 0.54 + sin(float(mi) * 2.1) * 0.08
		var mz := -0.34 + float(mi / 4) * 0.34 + cos(float(mi) * 1.7) * 0.06
		var mh := 0.24 + 0.16 * float((mi * 3) % 4) / 3.0
		var mr := 0.14 + 0.09 * float((mi * 5) % 3) / 2.0
		var lean := Vector3(sin(float(mi) * 1.3) * 0.04, 0.0, cos(float(mi) * 1.9) * 0.04)
		var top_p := Vector3(mx, mh, mz) + lean
		OrganicLoft.append_tube_to_st(st, [
			Vector3(mx, -0.04, mz),
			Vector3(mx, mh * 0.5, mz) + lean * 0.4,
			top_p,
		], [mr * 0.36, mr * 0.28, mr * 0.34], [c_stem, c_stem, c_stem], 8, 1)
		# Domed fleshy mushroom pileus cap (`OrganicLoft.append_tube_to_st` multi-ring dome — zero upside-down orange cones!)
		OrganicLoft.append_tube_to_st(st, [
			top_p - Vector3(0.0, 0.03, 0.0),
			top_p + Vector3(0.0, mr * 0.22, 0.0),
			top_p + Vector3(0.0, mr * 0.46, 0.0),
			top_p + Vector3(0.0, mr * 0.54, 0.0),
		], [mr * 0.96, mr * 1.02, mr * 0.52, 0.01], [c_cap_rim, c_cap_rim, c_cap_in, c_cap_in], 12, 1)
	st.generate_tangents()
	var am := st.commit()
	if mat != null:
		am.surface_set_material(0, mat)
	return am


static func _build_selenite_cave_spinner_node(mat: Material, silk_mat: Material, seed_i: int) -> Dictionary:
	var root := Node3D.new()
	root.name = "SeleniteCaveSpinner_%d" % (seed_i % 997)
	var c_ivory := OrganicLoft.srgb(0.84, 0.81, 0.74)
	var c_gyps := OrganicLoft.srgb(0.68, 0.64, 0.58)
	var c_tip := OrganicLoft.srgb(0.46, 0.42, 0.38)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	OrganicLoft.append_tube_to_st(st, [
		Vector3(0.0, 0.11, 0.22),
		Vector3(0.0, 0.14, 0.09),
		Vector3(0.0, 0.13, -0.04),
		Vector3(0.0, 0.16, -0.18),
		Vector3(0.0, 0.10, -0.32),
	], [0.045, 0.088, 0.056, 0.105, 0.022], [c_gyps, c_ivory, c_gyps, c_ivory, c_tip], 10, 2)
	for sgn_p: float in [-1.0, 1.0]:
		OrganicLoft.append_tube_to_st(st, [
			Vector3(sgn_p * 0.03, 0.10, 0.20),
			Vector3(sgn_p * 0.09, 0.12, 0.32),
			Vector3(sgn_p * 0.13, 0.06, 0.40),
		], [0.015, 0.011, 0.005], [c_gyps, c_ivory, c_tip], 6, 1)
	st.generate_tangents()
	var body_am := st.commit()
	body_am.surface_set_material(0, mat)
	var bmi := MeshInstance3D.new()
	bmi.mesh = body_am
	root.add_child(bmi)

	var eye_sph := SphereMesh.new()
	eye_sph.radius = 0.014
	eye_sph.height = 0.028
	eye_sph.radial_segments = 8
	eye_sph.rings = 5
	eye_sph.material = RsFaunaSites._glossy_eye_mat
	for sgn_e: float in [-1.0, 1.0]:
		var emi := MeshInstance3D.new()
		emi.name = "VestigialEye_%s" % ("L" if sgn_e < 0.0 else "R")
		emi.mesh = eye_sph
		emi.position = Vector3(sgn_e * 0.036, 0.125, 0.20)
		root.add_child(emi)

	var limbs: Array[Node3D] = []
	for li: int in range(3):
		var lz := 0.10 - float(li) * 0.09
		var sz := 0.09 - float(li) * 0.09
		for sgn_l: float in [-1.0, 1.0]:
			var piv := Node3D.new()
			piv.position = Vector3(sgn_l * 0.072, 0.11, lz)
			var lst := SurfaceTool.new()
			lst.begin(Mesh.PRIMITIVE_TRIANGLES)
			OrganicLoft.append_tube_to_st(lst, [
				Vector3.ZERO,
				Vector3(sgn_l * 0.13, 0.08, sz * 0.5),
				Vector3(sgn_l * 0.23, -0.02, sz),
				Vector3(sgn_l * 0.27, -0.115, sz * 1.15),
			], [0.018, 0.014, 0.010, 0.005], [c_gyps, c_ivory, c_gyps, c_tip], 6, 1)
			lst.generate_tangents()
			var lam := lst.commit()
			lam.surface_set_material(0, mat)
			var lmi := MeshInstance3D.new()
			lmi.mesh = lam
			piv.add_child(lmi)
			root.add_child(piv)
			limbs.append(piv)

	# Non-emissive silk-snare threads spun beneath the spinner
	var sst := SurfaceTool.new()
	sst.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_silk := OrganicLoft.srgb(0.90, 0.89, 0.86)
	for si_w: int in range(4):
		var a := float(si_w) * PI * 0.25 + 0.2
		var p_a := Vector3(cos(a) * 0.46, 0.015, sin(a) * 0.46)
		var p_b := Vector3(-cos(a) * 0.46, 0.015, -sin(a) * 0.46)
		OrganicLoft.append_tube_to_st(sst, [p_a, Vector3(0.0, 0.045, 0.0), p_b], [0.004, 0.005, 0.004], [c_silk, c_silk, c_silk], 4, 1)
	sst.generate_tangents()
	var sam := sst.commit()
	sam.surface_set_material(0, silk_mat)
	var smi := MeshInstance3D.new()
	smi.name = "GeodeSilkSnare"
	smi.mesh = sam
	root.add_child(smi)

	root.set_meta("species", "selenite_cave_spinner")
	root.set_meta("krator", {"id": "selenite_cave_spinner", "class": "fauna", "biome": "hearths"})
	return {"root": root, "limbs": limbs}


static func _build_stoker_worm_node(mat: Material, seed_i: int) -> Node3D:
	var root := Node3D.new()
	root.name = "HearthStokerWorm_%d" % (seed_i % 997)
	var c_dark := OrganicLoft.srgb(0.18, 0.16, 0.15)
	var c_warm := OrganicLoft.srgb(0.42, 0.31, 0.22)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	var cols: Array[Color] = []
	for si: int in range(9):
		var t := float(si) / 8.0
		var zz := lerpf(0.38, -0.42, t)
		var xx := sin(t * TAU * 1.2 + float(seed_i % 7)) * 0.055
		var rr := 0.022 + 0.036 * sin(clampf(0.12 + t * 0.82, 0.0, 1.0) * PI)
		pts.append(Vector3(xx, rr * 0.78, zz))
		rads.append(rr)
		cols.append(c_warm if (si % 2 == 0) else c_dark)
	OrganicLoft.append_tube_to_st(st, pts, rads, cols, 10, 1)
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = am
	root.add_child(mi)
	root.set_meta("species", "stoker-worm")
	root.set_meta("krator", {"id": "stoker-worm", "class": "fauna", "biome": "hearths"})
	return root


static func _build_cave_olm_node(mat: Material, seed_i: int) -> Dictionary:
	var root := Node3D.new()
	root.name = "ZeijaniCaveOlm_%d" % (seed_i % 997)
	var c_pale := OrganicLoft.srgb(0.86, 0.82, 0.79)
	var c_gill := OrganicLoft.srgb(0.72, 0.34, 0.36)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	OrganicLoft.append_tube_to_st(st, [
		Vector3(0.0, 0.035, 0.32),
		Vector3(0.0, 0.045, 0.20),
		Vector3(0.0, 0.048, 0.02),
		Vector3(0.0, 0.042, -0.18),
	], [0.032, 0.044, 0.040, 0.034], [c_pale, c_pale, c_pale, c_pale], 10, 2)
	for sgn: float in [-1.0, 1.0]:
		OrganicLoft.append_tube_to_st(st, [
			Vector3(sgn * 0.035, 0.05, 0.19),
			Vector3(sgn * 0.088, 0.07, 0.16),
			Vector3(sgn * 0.115, 0.075, 0.13),
		], [0.012, 0.010, 0.004], [c_pale, c_gill, c_gill], 6, 1)
		for p_i: int in range(2):
			var lz := 0.12 if p_i == 0 else -0.13
			OrganicLoft.append_tube_to_st(st, [
				Vector3(sgn * 0.032, 0.035, lz),
				Vector3(sgn * 0.095, 0.012, lz + 0.02),
				Vector3(sgn * 0.115, 0.003, lz + 0.04),
			], [0.014, 0.010, 0.006], [c_pale, c_pale, c_pale], 6, 1)
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = am
	root.add_child(mi)

	var tail_piv := Node3D.new()
	tail_piv.position = Vector3(0.0, 0.038, -0.17)
	var tst := SurfaceTool.new()
	tst.begin(Mesh.PRIMITIVE_TRIANGLES)
	OrganicLoft.append_tube_to_st(tst, [
		Vector3.ZERO,
		Vector3(0.0, 0.0, -0.14),
		Vector3(0.0, -0.005, -0.28),
	], [0.032, 0.022, 0.005], [c_pale, c_pale, c_pale], 8, 1)
	tst.generate_tangents()
	var tam := tst.commit()
	tam.surface_set_material(0, mat)
	var tmi := MeshInstance3D.new()
	tmi.mesh = tam
	tmi.scale = Vector3(0.55, 1.15, 1.0)
	tail_piv.add_child(tmi)
	root.add_child(tail_piv)

	root.set_meta("species", "zeijani_cave_olm_salamander")
	root.set_meta("krator", {"id": "zeijani_cave_olm_salamander", "class": "fauna", "biome": "hearths"})
	return {"root": root, "tail": tail_piv}


static func _build_troglobitic_cavern_fauna(
	pass_root: Node3D,
	station_id: String,
	world_root: Node3D,
	lib_dir: String,
	tex_fn: Callable,
	state: Dictionary
) -> Dictionary:
	RsFaunaSites._ensure_vloader_only()
	RsFaunaSites.ensure_shared_fauna_pbr_mats(lib_dir, tex_fn)

	var grp := Node3D.new()
	grp.name = "HearthsTroglobiticFaunaGuild"
	pass_root.add_child(grp)

	var trog_mat := StandardMaterial3D.new()
	trog_mat.vertex_color_use_as_albedo = true
	trog_mat.roughness = 0.82
	trog_mat.metallic = 0.0
	trog_mat.metallic_specular = 0.14
	trog_mat.clearcoat_enabled = false
	trog_mat.emission_enabled = false

	var olm_mat := StandardMaterial3D.new()
	olm_mat.vertex_color_use_as_albedo = true
	olm_mat.roughness = 0.78
	olm_mat.metallic = 0.0
	olm_mat.metallic_specular = 0.18
	olm_mat.clearcoat_enabled = false
	olm_mat.emission_enabled = false

	var silk_mat := StandardMaterial3D.new()
	silk_mat.vertex_color_use_as_albedo = true
	silk_mat.roughness = 0.86
	silk_mat.metallic = 0.0
	silk_mat.clearcoat_enabled = false
	silk_mat.emission_enabled = false

	var anim_list: Array = []
	var sp_counts: Dictionary = {}

	# 1. `selenite_cave_spinner` around the Tungang `alecap` dark-crop beds & gypsum shelves
	var spinner_sites := [
		Vector3(-533.1, -40.55, -314.6),
		Vector3(-535.0, -40.55, -315.8),
		Vector3(-525.2, -39.90, -334.2),
		Vector3(-518.5, -39.60, -342.0),
	] if station_id == "crystals" else [
		Vector3(-483.4, -67.50, -346.6),
		Vector3(-485.0, -67.50, -348.5),
		Vector3(-481.6, -67.50, -350.0),
		Vector3(-478.6, -67.50, -350.2),
		Vector3(-476.9, -67.50, -348.9),
	]
	for si: int in spinner_sites.size():
		var p: Vector3 = spinner_sites[si]
		var fy := sample_cavern_rock_floor_y(world_root, p.x, p.z, p.y) if station_id == "crystals" else p.y
		var built := _build_selenite_cave_spinner_node(trog_mat, silk_mat, 310 + si)
		var nd := built["root"] as Node3D
		var bp := Vector3(p.x, fy + 0.005, p.z)
		nd.position = bp
		nd.rotation.y = float(si) * 1.15
		grp.add_child(nd)
		anim_list.append({"node": nd, "limbs": built["limbs"], "base_pos": bp, "rad": 0.16, "speed": 0.35, "phase": float(si) * 1.3})
		sp_counts["selenite_cave_spinner"] = int(sp_counts.get("selenite_cave_spinner", 0)) + 1

	# 2. `stoker-worm` creeping across warm gypsum floor aprons (`biomes/hearths/PLAN.md` §8)
	var worm_sites := [
		Vector3(-529.2, -40.55, -321.0),
		Vector3(-522.4, -40.10, -339.4),
		Vector3(-507.4, -39.85, -354.6),
	] if station_id == "crystals" else [
		Vector3(-478.2, -67.50, -346.2),
		Vector3(-484.2, -67.50, -347.0),
		Vector3(-483.8, -67.50, -351.0),
		Vector3(-480.2, -67.50, -348.8),
	]
	for wi: int in worm_sites.size():
		var wp: Vector3 = worm_sites[wi]
		var wy := sample_cavern_rock_floor_y(world_root, wp.x, wp.z, wp.y) if station_id == "crystals" else wp.y
		var wn := _build_stoker_worm_node(trog_mat, 420 + wi)
		var wbp := Vector3(wp.x, wy + 0.005, wp.z)
		wn.position = wbp
		wn.rotation.y = float(wi) * 1.65
		grp.add_child(wn)
		anim_list.append({"node": wn, "base_pos": wbp, "rad": 0.22, "speed": 0.22, "phase": float(wi) * 1.7})
		sp_counts["stoker-worm"] = int(sp_counts.get("stoker-worm", 0)) + 1

	# 3. `cavern-leaper` (`fauna.glb` fissure-wall troglobitic hexapod) on dry cavern shelves
	var leaper_sites := [
		Vector3(-527.8, -40.40, -323.5),
		Vector3(-519.6, -39.80, -345.0),
		Vector3(-504.2, -39.60, -358.2),
	] if station_id == "crystals" else [
		Vector3(-475.8, -67.50, -346.8),
		Vector3(-486.4, -67.50, -347.8),
		Vector3(-480.6, -67.50, -351.5),
	]
	for li_c: int in leaper_sites.size():
		var lp_c: Vector3 = leaper_sites[li_c]
		var ly := sample_cavern_rock_floor_y(world_root, lp_c.x, lp_c.z, lp_c.y) if station_id == "crystals" else lp_c.y
		var ln := RsFaunaSites._instantiate_vloader_fauna("cavern-leaper")
		if ln == null:
			continue
		ln.set_meta("species", "cavern-leaper")
		var lbp := Vector3(lp_c.x, ly - 0.01, lp_c.z)
		ln.position = lbp
		ln.rotation.y = float(li_c) * 2.05
		ln.scale = Vector3.ONE * 0.72
		grp.add_child(ln)
		anim_list.append({"node": ln, "base_pos": lbp, "rad": 0.28, "speed": 0.30, "phase": float(li_c) * 2.1})
		sp_counts["cavern-leaper"] = int(sp_counts.get("cavern-leaper", 0)) + 1

	# 4. `zeijani_cave_olm_salamander` in the `-69.00 m` warm feeder-well / active-storey sump pools
	var olm_sites := [
		Vector3(-513.8, -68.96, -367.5),
		Vector3(-514.6, -68.96, -368.3),
	] if station_id == "crystals" else [
		Vector3(-492.5, -68.96, -353.5),
		Vector3(-496.2, -68.96, -356.0),
		Vector3(-489.8, -68.96, -351.8),
	]
	for oi: int in olm_sites.size():
		var op: Vector3 = olm_sites[oi]
		var ob := _build_cave_olm_node(olm_mat, 530 + oi)
		var on_n := ob["root"] as Node3D
		on_n.position = op
		on_n.rotation.y = float(oi) * 1.9
		grp.add_child(on_n)
		anim_list.append({"node": on_n, "tail": ob["tail"], "base_pos": op, "rad": 0.48, "speed": 0.26, "phase": float(oi) * 1.5})
		sp_counts["zeijani_cave_olm_salamander"] = int(sp_counts.get("zeijani_cave_olm_salamander", 0)) + 1

	state["cavern_fauna"] = anim_list
	var tot := 0
	for v_c: Variant in sp_counts.values():
		tot += int(v_c)
	return {"fauna_total": tot, "fauna_species": sp_counts.size(), "species_counts": sp_counts}
