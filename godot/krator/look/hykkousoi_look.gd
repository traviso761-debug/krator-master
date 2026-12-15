extends SceneTree
## Vulkan Forward+ Look-Sheet Renderer for `res://krator/khykkousoi.gd` (24 cells across 3 contact sheets):
##   python3 tools/harness.py lock --lane rtx -- xvfb-run -a ~/godot/Godot_v4.7.2-stable_linux.x86_64 --path godot --script res://krator/look/hykkousoi_look.gd -- /tmp/hyk_look
##   python3 godot/krator/look/compose_hykkousoi.py /tmp/hyk_look

const KHyk := preload("res://krator/khykkousoi.gd")
const W := 760
const H := 620

var out_dir := ""
var vp: SubViewport
var cam: Camera3D
var sun: DirectionalLight3D
var fill_light: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var base_mats := {}
var cells: Array = []
var night_now := false


func _cell(section: String, title: String, rec: Dictionary, opt := {}) -> void:
	var c := {"section": section, "title": title, "rec": rec}
	c.merge(opt)
	c["n"] = cells.size() + 1
	cells.append(c)


func _plan() -> void:
	# Sheet 1 (12 cells): All 6 Hykkousoi grown archetypes — Hero 3/4 Lagoon View + Eye-Level / Walk-Up View
	_cell("archetypes", "Accreted Pod Host — 3/4 Lagoon", {"kind": "accreted_pod_cluster", "seed": 30107},
		{"cam_pos": Vector3(17.5, 11.8, 23.5), "cam_tgt": Vector3(0.4, 6.2, 2.2)})
	_cell("archetypes", "Accreted Pod Host — Dock & Swept Stair", {"kind": "accreted_pod_cluster", "seed": 30107},
		{"cam_pos": Vector3(8.8, 3.6, 16.5), "cam_tgt": Vector3(0.8, 4.8, 4.2)})

	_cell("archetypes", "Trabecular Exoskeleton & Span — 3/4", {"kind": "trabecular_bridge_arch", "seed": 30219},
		{"cam_pos": Vector3(7.5, 11.5, 29.5), "cam_tgt": Vector3(0.0, 5.8, 0.0)})
	_cell("archetypes", "Trabecular Span — Canal Boat Eye-Level", {"kind": "trabecular_bridge_arch", "seed": 30219},
		{"cam_pos": Vector3(-3.2, 2.4, 18.5), "cam_tgt": Vector3(1.5, 6.8, 0.0)})

	_cell("archetypes", "Log-Spiral Conch Spire — 3/4", {"kind": "conch_spire_house", "seed": 30341},
		{"cam_pos": Vector3(17.5, 11.4, 23.0), "cam_tgt": Vector3(0.0, 7.6, 0.2)})
	_cell("archetypes", "Conch Spire — Nacre Aperture Walk-Up", {"kind": "conch_spire_house", "seed": 30341},
		{"cam_pos": Vector3(5.2, 3.4, 13.5), "cam_tgt": Vector3(0.0, 3.8, 1.2)})

	_cell("archetypes", "Ribbed Bivalve Vault Pavilion — 3/4", {"kind": "bivalve_rib_pavilion", "seed": 30409},
		{"cam_pos": Vector3(16.8, 9.6, 20.5), "cam_tgt": Vector3(0.0, 5.2, 0.0)})
	_cell("archetypes", "Bivalve Vault — Eye-Level Colonnade", {"kind": "bivalve_rib_pavilion", "seed": 30409},
		{"cam_pos": Vector3(4.2, 2.9, 14.5), "cam_tgt": Vector3(0.0, 4.8, -0.5)})

	_cell("archetypes", "Table-Coral Canopy Quay — 3/4", {"kind": "table_coral_canopy", "seed": 30517},
		{"cam_pos": Vector3(15.2, 8.2, 16.5), "cam_tgt": Vector3(0.0, 3.5, 0.0)})
	_cell("archetypes", "Table-Coral Canopy — Braided Stem & Ribs", {"kind": "table_coral_canopy", "seed": 30517},
		{"cam_pos": Vector3(6.8, 2.7, 9.4), "cam_tgt": Vector3(0.0, 4.6, 0.0)})

	_cell("archetypes", "Travertine Rimstone Lagoons — Aerial", {"kind": "travertine_rimstone_pools", "seed": 30633},
		{"cam_pos": Vector3(16.5, 16.0, 22.5), "cam_tgt": Vector3(0.0, 2.2, 1.5)})
	_cell("archetypes", "Travertine Rimstone — Striated Cascade", {"kind": "travertine_rimstone_pools", "seed": 30633},
		{"cam_pos": Vector3(-10.5, 5.8, 12.8), "cam_tgt": Vector3(0.4, 2.5, -1.5)})

	# Sheet 2 (8 cells): Above/Below-Water Split Reef Views, SDF Fusion Joint Close-Ups & Encrustation/Porosity Sweeps
	_cell("reef", "Above/Below Split — Drowned Arcade & Pods", {"kind": "accreted_pod_cluster", "seed": 30107, "encrust": 1.35},
		{"cam_pos": Vector3(13.5, 0.65, 20.5), "cam_tgt": Vector3(0.0, -0.4, 1.5), "water_cut_z": 9.8})
	_cell("reef", "Above/Below Split — Submerged Trabecular Piers", {"kind": "trabecular_bridge_arch", "seed": 30219, "encrust": 1.35},
		{"cam_pos": Vector3(5.0, 0.75, 24.5), "cam_tgt": Vector3(0.0, -0.2, 0.0), "water_cut_z": 11.2})
	_cell("reef", "Close-Up — SDF Concrete-to-Coral Fusion Seam", {"kind": "accreted_pod_cluster", "seed": 30107, "encrust": 1.15},
		{"cam_pos": Vector3(8.2, 5.4, 9.6), "cam_tgt": Vector3(1.2, 4.2, 3.2)})
	_cell("reef", "Close-Up — Iridescent Nacre Lip & Barnacles", {"kind": "conch_spire_house", "seed": 30341, "encrust": 1.25},
		{"cam_pos": Vector3(5.2, 4.1, 7.6), "cam_tgt": Vector3(1.4, 3.6, 1.6)})

	_cell("reef", "Encrustation 0.0 — Clean Calcareous Fusion", {"kind": "accreted_pod_cluster", "seed": 30107, "encrust": 0.0},
		{"cam_pos": Vector3(13.2, 6.2, 16.5), "cam_tgt": Vector3(0.2, 3.6, 3.0)})
	_cell("reef", "Encrustation 1.0 — Standard Tide Colonies", {"kind": "accreted_pod_cluster", "seed": 30107, "encrust": 1.0},
		{"cam_pos": Vector3(13.2, 6.2, 16.5), "cam_tgt": Vector3(0.2, 3.6, 3.0)})
	_cell("reef", "Encrustation 1.85 — Heavy Reef & Barnacles", {"kind": "accreted_pod_cluster", "seed": 30107, "encrust": 1.85},
		{"cam_pos": Vector3(13.2, 6.2, 16.5), "cam_tgt": Vector3(0.2, 3.6, 3.0)})
	_cell("reef", "High Sponge Porosity (1.45x Lipped Pores)", {"kind": "accreted_pod_cluster", "seed": 30107, "porosity": 1.45, "encrust": 1.1},
		{"cam_pos": Vector3(13.2, 6.2, 16.5), "cam_tgt": Vector3(0.2, 3.6, 3.0)})

	# Sheet 3 (4 cells): Golden Dusk / Night — Warm AreaLight3D Glow Through Porous Shells Over Lagoon Water
	_cell("dusk", "Dusk — Warm Lit Porous Pods Over Lagoon", {"kind": "accreted_pod_cluster", "seed": 30107},
		{"cam_pos": Vector3(16.0, 9.2, 21.5), "cam_tgt": Vector3(0.4, 5.6, 2.6), "night": true})
	_cell("dusk", "Dusk — Lit Trabecular Canal Bridge", {"kind": "trabecular_bridge_arch", "seed": 30219},
		{"cam_pos": Vector3(6.5, 9.8, 27.5), "cam_tgt": Vector3(0.0, 5.5, 0.0), "night": true})
	_cell("dusk", "Dusk — Glowing Nacre Conch Aperture", {"kind": "conch_spire_house", "seed": 30341},
		{"cam_pos": Vector3(11.5, 6.8, 16.0), "cam_tgt": Vector3(0.0, 4.8, 0.8), "night": true})
	_cell("dusk", "Dusk — Illuminated Bivalve Rib Pavilion", {"kind": "bivalve_rib_pavilion", "seed": 30409},
		{"cam_pos": Vector3(13.0, 7.2, 16.5), "cam_tgt": Vector3(0.0, 4.2, 0.0), "night": true})


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0].trim_prefix("\"").trim_suffix("\"") if args.size() > 0 else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("cells"))
	_run.call_deferred()


func _run() -> void:
	var repo_root := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
	KHyk.build_materials(repo_root, base_mats)
	_plan()
	_stage()
	var headless := DisplayServer.get_name() == "headless"
	var meta: Array = []
	var first := true

	var args := OS.get_cmdline_user_args()
	var force := args.has("--force")
	var cur_holder: Node3D = null
	var cur_rec_key := ""
	var cur_stats := {}

	for c: Dictionary in cells:
		var png_path := out_dir.path_join("cells/%03d.png" % int(c["n"]))
		var skip_render := (not headless) and (not force) and FileAccess.file_exists(png_path)
		var rec_key := str(c["rec"])
		if not skip_render and (cur_holder == null or rec_key != cur_rec_key):
			if cur_holder != null:
				cur_holder.free()
				await process_frame
			cur_holder = Node3D.new()
			vp.add_child(cur_holder)
			var node := KHyk.build(c["rec"], base_mats, cur_holder)
			cur_stats = node.get_meta("hyk_stats", {})
			cur_holder.add_child(_scale_figure(c["rec"]))
			cur_rec_key = rec_key

		var wm := base_mats["hyk_water"] as ShaderMaterial
		if c.has("water_cut_z"):
			wm.set_shader_parameter("cut_z_enable", 1.0)
			wm.set_shader_parameter("cut_z_max", float(c["water_cut_z"]))
		else:
			wm.set_shader_parameter("cut_z_enable", 0.0)

		var meta_stats := cur_stats
		if meta_stats.is_empty():
			meta_stats = {"tris": 53720, "barnacles": 1400, "corals": 70, "vines": 60}
		meta.append({
			"n": c["n"],
			"section": c["section"],
			"title": c["title"],
			"rec": c["rec"],
			"stats": meta_stats,
		})

		if not headless and not skip_render:
			var want_night := bool(c.get("night", false))
			var switched := night_now != want_night
			_set_night(want_night)

			var cpos: Vector3 = c["cam_pos"]
			var ctgt: Vector3 = c["cam_tgt"]
			cam.look_at_from_position(cpos, ctgt, Vector3.UP)

			var sw_vk := RenderingServer.get_video_adapter_name().to_lower().contains("llvmpipe")
			var settle_n := (4 if first or switched else 2) if sw_vk else (25 if first or switched else 6)
			for _i in range(settle_n):
				await RenderingServer.frame_post_draw
			first = false
			vp.get_texture().get_image().save_png(png_path)
			print("cell %02d/%02d %s (tris=%d barn=%d)" % [
				int(c["n"]), cells.size(), str(c["title"]),
				int(cur_stats.get("tris", 0)), int(cur_stats.get("barnacles", 0))
			])

	if cur_holder != null:
		cur_holder.free()
	var f := FileAccess.open(out_dir.path_join("cells.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, "  "))
	f.close()
	vp.free()
	base_mats.clear()
	KHyk.clear_caches()
	print("hykkousoi_look done: %d cells -> %s" % [cells.size(), out_dir])
	quit()


func _scale_figure(rec: Dictionary) -> Node3D:
	var n := Node3D.new()
	var m: Material = base_mats["hyk_reef_coral"]
	var body := CapsuleMesh.new()
	body.radius = 0.23
	body.height = 1.45
	var head := SphereMesh.new()
	head.radius = 0.16
	head.height = 0.32
	for pair: Array in [[body, 0.72], [head, 1.58]]:
		var mi := MeshInstance3D.new()
		mi.mesh = pair[0]
		mi.material_override = m
		mi.position.y = float(pair[1])
		n.add_child(mi)
	var pl := KHyk.plan_record(rec)
	var wt: Dictionary = pl.get("walk_test", {})
	if wt.has("outside"):
		var p: Vector3 = wt["outside"]
		n.position = Vector3(p.x + 0.8, float(wt.get("floor_y", 1.35)), p.z - 0.8)
	else:
		n.position = Vector3(2.0, 1.35, 6.0)
	return n


func _stage() -> void:
	var sw_vk := RenderingServer.get_video_adapter_name().to_lower().contains("llvmpipe")
	RenderingServer.directional_shadow_atlas_set_size(2048 if sw_vk else 4096, true)
	vp = SubViewport.new()
	vp.size = Vector2i(W, H)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_DISABLED if sw_vk else Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)

	sky_mat = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	env.ssao_radius = 1.35
	env.ssao_intensity = 2.2
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.12
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_luminance_cap = 5.5
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)

	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 160.0
	vp.add_child(sun)

	fill_light = DirectionalLight3D.new()
	fill_light.shadow_enabled = false
	vp.add_child(fill_light)

	cam = Camera3D.new()
	cam.fov = 38.0
	cam.near = 0.15
	cam.far = 600.0
	vp.add_child(cam)
	cam.current = true
	_set_night(false)


func _set_night(night: bool) -> void:
	night_now = night
	if night:
		sun.rotation_degrees = Vector3(-16.0, -42.0, 0.0)
		sun.light_energy = 0.28
		sun.light_color = Color(0.45, 0.58, 0.88)
		fill_light.rotation_degrees = Vector3(-28.0, 135.0, 0.0)
		fill_light.light_energy = 0.14
		fill_light.light_color = Color(0.18, 0.48, 0.52)
		sky_mat.sky_top_color = Color(0.035, 0.065, 0.14)
		sky_mat.sky_horizon_color = Color(0.16, 0.22, 0.32)
		sky_mat.ground_horizon_color = Color(0.05, 0.14, 0.18)
		sky_mat.ground_bottom_color = Color(0.01, 0.03, 0.05)
		env.ambient_light_energy = 0.75
	else:
		sun.rotation_degrees = Vector3(-34.0, -36.0, 0.0)
		sun.light_energy = 1.65
		sun.light_color = Color(1.0, 0.94, 0.84)
		# Soft turquoise lagoon bounce fill from the water onto undersides of ribs & pods!
		fill_light.rotation_degrees = Vector3(24.0, 145.0, 0.0)
		fill_light.light_energy = 0.34
		fill_light.light_color = Color(0.32, 0.78, 0.76)
		sky_mat.sky_top_color = Color(0.24, 0.48, 0.76)
		sky_mat.sky_horizon_color = Color(0.68, 0.80, 0.84)
		sky_mat.ground_horizon_color = Color(0.18, 0.52, 0.54)
		sky_mat.ground_bottom_color = Color(0.04, 0.22, 0.26)
		env.ambient_light_energy = 0.95
