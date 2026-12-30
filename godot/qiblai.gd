extends "res://xanadu/xa_scene_base.gd"
## Qiblai — Holy City of the Decree, Mandala of the Prismarchy (`res://qiblai.tscn`, R2).
## Citadel-grade Sacred Precinct: Rainbow Temple & Grand Prismatic Council Chamber,
## Kora Square & Electrified Prayer-Wheel Arcades, Cardinal & Diagonal Processional Avenues,
## 4 Corner Meditation Gardens, All 8 Equal-Area Monasteries, Dense Nested-Squares Lay Quarters,
## Lush GPU-Instanced Vale of Xanadu Flora, Rolling Valley Hills, Qiblai Oilfield & Nahr ash-Shalalat.

const QbCity := preload("res://qiblai/qb_city.gd")
const QbPrecinct := preload("res://qiblai/qb_precinct.gd")
const QbSim := preload("res://qiblai/qb_sim.gd")

var city: RefCounted = null
var sim: Node = null
var polities: KSimWorldPolities = null
var polity_hud: KSimPolityHud = null
var _last_polity_day: int = -999999


func _h2(ix: int, iz: int) -> float:
	var n := float(ix) * 127.1 + float(iz) * 311.7
	return fposmod(sin(n) * 43758.5453123, 1.0)


func _vn2(x: float, z: float) -> float:
	var ix := int(floorf(x))
	var iz := int(floorf(z))
	var fx := x - float(ix)
	var fz := z - float(iz)
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uz := fz * fz * (3.0 - 2.0 * fz)
	var a := _h2(ix, iz)
	var b := _h2(ix + 1, iz)
	var c := _h2(ix, iz + 1)
	var d := _h2(ix + 1, iz + 1)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


func _ridged_fbm(x: float, z: float) -> float:
	# 5-octave domain-warped Himalayan ridged multifractal: sharp pyramidal arêtes, secondary spurs & eroded drainage couloirs!
	var wx := x + 135.0 * (_vn2(x * 0.0022 + 3.1, z * 0.0022 + 7.4) - 0.5)
	var wz := z + 135.0 * (_vn2(x * 0.0022 + 19.7, z * 0.0022 + 2.3) - 0.5)
	var freq := 0.0026
	var amp := 0.52
	var weight := 1.0
	var acc := 0.0
	for _oct in range(5):
		var n := _vn2(wx * freq + 11.3, wz * freq + 5.7)
		var sig := 1.0 - absf(2.0 * n - 1.0)
		sig = sig * sig * weight
		weight = clampf(sig * 1.95, 0.18, 1.0)
		acc += sig * amp
		# Rotate coordinates between octaves to eliminate axis-aligned grid artifacts!
		var nx := wx * 0.80 - wz * 0.60
		var nz := wx * 0.60 + wz * 0.80
		wx = nx
		wz = nz
		freq *= 2.08
		amp *= 0.50
	return clampf(acc, 0.0, 1.25)


func _compute_mandala_height(x: float, z: float) -> float:
	# Stepped mandala plain aligned to exact 8 m terrain cells (`321 x 8 m = ±1280 m`):
	#   r <= 72 m (under solid ±82 m Kora terrace): -1896.40 m (0.20 m below Y_KORA = -1896.20)
	#   r 80..216 m (Avenues, 8 Monasteries, 4 Gardens): -1898.58 m (0.18 m below Y_PRECINCT = -1898.40)
	#   r 232..440 m (Outer nested lay mandala & walls): -1900.00 m
	#   East Nahr ash-Shalalat river channel (x 495..810 m): drops cleanly below -1904.5 m
	#   Surrounded by craggy, eroded 5-octave ridged Himalayan alpine massifs (ZERO smooth Play-Doh cones!)
	var r := maxf(absf(x), absf(z))
	var h := -1900.0
	if r < 232.0:
		h += (1.0 - smoothstep(216.0, 232.0, r)) * 1.42
		h += (1.0 - smoothstep(72.0, 80.0, r)) * 2.18

	# Nahr ash-Shalalat River channel along east side (west bank x = 495..565, east bank rises back up past x = 795..880!)
	var river_w := smoothstep(495.0, 565.0, x)
	var river_e := 1.0 - smoothstep(785.0, 875.0, x)
	var river_cut := river_w * river_e * -7.5

	# Craggy 5-octave ridged Himalayan alpine range with dendritic erosion couloirs, rocky buttress spurs & talus aprons!
	var r_e := sqrt(x * x + z * z)
	var oil_flat := 1.0 - smoothstep(-650.0, -540.0, x) * (1.0 - smoothstep(-410.0, -365.0, x)) * (1.0 - smoothstep(135.0, 255.0, absf(z)))
	var river_open := 1.0 - smoothstep(465.0, 535.0, x) * (1.0 - smoothstep(795.0, 885.0, x))
	var hill_mask := smoothstep(465.0, 1080.0, r_e) * oil_flat * river_open
	var high_rim := smoothstep(740.0, 1245.0, r_e) * oil_flat * river_open

	var crag := _ridged_fbm(x, z)
	var macro_mass := _vn2(x * 0.0017 + 4.2, z * 0.0017 + 9.1)
	# Sharp carved alpine erosion couloirs + fine high-frequency jagged crag fractures breaking smooth clay cones into crisp Himalayan granite!
	var gully := absf(2.0 * _vn2(x * 0.0155 + crag * 2.4, z * 0.0155 - crag * 2.1) - 1.0)
	var crag_hi := 1.0 - absf(2.0 * _vn2(x * 0.026 + 5.1, z * 0.026 - 3.7) - 1.0)
	var cliff_step := floorf((crag * 14.0)) / 14.0
	var massif := clampf(crag * 0.68 + macro_mass * 0.32, 0.0, 1.32)
	var ridge_peaks := high_rim * pow(maxf(0.0, crag - 0.12), 1.12) * 144.0 + high_rim * crag_hi * crag_hi * 24.0
	var strata_raw: float = hill_mask * (24.0 + 136.0 * massif + 30.0 * cliff_step - 32.0 * (1.0 - gully) + 14.0 * crag_hi) + ridge_peaks
	var foot_raw: float = smoothstep(450.0, 760.0, r_e) * oil_flat * river_open * (6.0 + 20.0 * crag)
	var foot_terraced: float = floorf(foot_raw / 4.2) * 4.2 + smoothstep(0.0, 0.45, fmod(foot_raw, 4.2) / 4.2) * 4.2
	var valley_hills: float = maxf(0.0, strata_raw + foot_terraced)
	# Distant craggy far-east Himalayan range across Nahr ash-Shalalat
	var far_east := smoothstep(810.0, 1255.0, x) * (36.0 + 152.0 * massif + 30.0 * cliff_step - 24.0 * (1.0 - gully))

	return h + river_cut + valley_hills + far_east


func surface_height_at(x: float, z: float) -> float:
	var r := maxf(absf(x), absf(z))
	if r <= 82.0:
		return QbPrecinct.Y_KORA
	if r <= 218.0:
		return QbPrecinct.Y_PRECINCT
	return height_at(x, z)


func ground_under(p: Vector3) -> float:
	return surface_height_at(p.x, p.z)


func _sync_precinct_lighting(dt: float) -> void:
	var sun_alt := 28.0
	var hr := 10.4
	if sky != null:
		hr = float(sky.hour)
		if sky.state is Dictionary and (sky.state as Dictionary).has("sunAlt"):
			sun_alt = float((sky.state as Dictionary)["sunAlt"])
	var nf := clampf(1.0 - smoothstep(-4.0, 8.0, sun_alt), 0.0, 1.0)
	if sky != null and sky.env != null:
		# Sky-coupled zero-night-glow invariant: volumetric fog NEVER self-emits at night!
		sky.env.volumetric_fog_emission_energy = 0.0
		# Crisp cool Himalayan cerulean aerial perspective by day; subtle planet-lit atmospheric mountain rim at night (kills black cardboard cutouts in `19`/`28` while keeping volumetric_fog_emission_energy == 0.0!)
		sky.env.fog_enabled = true
		sky.env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		sky.env.fog_density = lerpf(0.00024, 0.00022, nf)
		sky.env.fog_aerial_perspective = lerpf(0.76, 0.14, nf)
		sky.env.fog_light_color = Color(0.56, 0.74, 0.96).lerp(Color(0.055, 0.098, 0.195), nf)
		sky.env.fog_light_energy = lerpf(1.02, 0.32, nf)
		sky.env.fog_sun_scatter = lerpf(0.14, 0.0, nf)
		# Soften daytime planet rings so they read as a faint icy atmospheric veil (not airplane contrails in `08`/`10`/`12`/`27`), full luminous silver at night!
		if sky.get("mat") is ShaderMaterial and sky.get("preset") is Dictionary:
			var smat := sky.get("mat") as ShaderMaterial
			var gp: Dictionary = (sky.get("preset") as Dictionary).get("giant", {})
			var rc_v: Array = gp.get("ring", [0.85, 0.88, 0.92])
			var r_scale := lerpf(0.28, 1.0, nf)
			smat.set_shader_parameter("uGRing", Vector3(float(rc_v[0]), float(rc_v[1]), float(rc_v[2])) * r_scale)
			var np: Dictionary = (sky.get("preset") as Dictionary).get("night", {})
			smat.set_shader_parameter("uNightK", Vector3(float(np.get("stars", 1.0)) * 0.86, float(np.get("nebula", 0.55)) * 0.14, float(np.get("galaxy", 0.55)) * 0.14))
		# CALIBRATED GAS-GIANT PLANETSHINE AT NIGHT: lifts dark foliage, volcanic boulders (`28`), lawns (`19`, `29`), stele/lion (`04`) & mountains cleanly out of `#000` black crush into velvety moonlit sapphire!
		if nf > 0.01:
			sky.env.ambient_light_energy = lerpf(0.95, 0.68, nf)
			sky.env.ambient_light_color = Color(0.20, 0.25, 0.34).lerp(Color(0.18, 0.27, 0.46), nf)
			sky.env.ambient_light_sky_contribution = lerpf(0.86, 0.18, nf)
			sky.env.tonemap_exposure = lerpf(1.02, 1.04, nf)
			if sky.get("shine") is DirectionalLight3D:
				var sh := sky.get("shine") as DirectionalLight3D
				sh.light_energy = lerpf(0.22, 0.58, nf)
				sh.light_color = Color(0.60, 0.80, 1.0)
				sh.shadow_enabled = (nf > 0.08)
		else:
			sky.env.tonemap_exposure = 1.02
		if sky.get("sun") is DirectionalLight3D:
			(sky.get("sun") as DirectionalLight3D).shadow_enabled = (nf < 0.88)
	if sky != null and nf <= 0.01:
		if sky.get("shine") is DirectionalLight3D:
			(sky.get("shine") as DirectionalLight3D).shadow_enabled = false
		if sky.get("sun") is DirectionalLight3D:
			(sky.get("sun") as DirectionalLight3D).shadow_enabled = true
	if sim != null and sim.has_method("set_night_mode"):
		sim.call("set_night_mode", nf > 0.5)
	if city == null:
		return
	var pr: RefCounted = city.get("precinct")
	if pr == null:
		return
	pr.call("update_time", dt, sun_alt, hr)


func _ready() -> void:
	# CRITICAL: run Qiblai's _process STRICTLY AFTER child `sky._process` so midnight ambient/shine & daytime alpine haze are NEVER overwritten!
	process_priority = 100
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(922.0, 1595.0), 1.72, 16.4, 340.0)
	if sky != null and sky.env != null:
		sky.env.volumetric_fog_emission_energy = 0.0
		sky.env.glow_intensity = 0.24
		sky.env.glow_bloom = 0.022
		sky.env.glow_hdr_threshold = 1.38
		sky.env.glow_hdr_luminance_cap = 4.2
		# Grounded interior/exterior contact-shadow SSAO (`05`–`07`, `21`, `33`, `34`) + deep mirror SSR for Lotus Pond & canals (`13`, `14`, `20`, `24`, `32`)!
		sky.env.ssao_enabled = true
		sky.env.ssao_radius = 1.45
		sky.env.ssao_intensity = 2.45
		sky.env.ssao_power = 1.65
		sky.env.ssao_horizon = 0.04
		sky.env.ssr_enabled = true
		sky.env.ssr_max_steps = 88
		sky.env.ssr_fade_in = 0.10
		sky.env.ssr_fade_out = 2.4
		sky.env.ssr_depth_tolerance = 0.42
	if sky != null and sky.get("shine") is DirectionalLight3D:
		var sh_init := sky.get("shine") as DirectionalLight3D
		sh_init.shadow_bias = 0.05
		sh_init.shadow_normal_bias = 1.6
		sh_init.directional_shadow_max_distance = 450.0
	_setup_player_and_camera()

	# 321 x 321 at 8 m cell (exact ±1280 m) aligns Kora (±72/80) & Precinct (±216/232) cleanly on grid lines
	# while rolling naturally into lush verdant Vale of Xanadu valley hills!
	build_heightfield_terrain(321, 8.0, Callable(self, "_compute_mandala_height"), "xanadu", -1904.5, {
		"verdure": 0.88,
		"desert_variety": 0.14,
		"slope_soft": 1.85,
		"wet_mix": 0.0,
		"wet_color": Vector3(0.42, 0.56, 0.34),
		"ground_tint": Vector3(0.76, 0.88, 0.62),
	})
	# Upgrade Qiblai's mountain walls to real triplanar Himalayan alpine granite, warm earthy foothill terraces & crisp high-peak snow
	# (eliminates BOTH pale cream-tuff cones AND the horizontal pale-grey gravel splatmap band in `12`/`13`/`18`/`22`/`27`!)
	var t_mesh := terrain_root.get_node_or_null("TerrainMesh") as MeshInstance3D
	if t_mesh != null and t_mesh.material_override is ShaderMaterial:
		var tmat := t_mesh.material_override as ShaderMaterial
		var rk_a := KratorCook.image_file("res://data/ground_layers/tex/layer_4_rock_granite.albedo.webp", "albedo", true)
		var rk_n := KratorCook.image_file("res://data/ground_layers/tex/layer_4_rock_granite.nr.webp", "data", true)
		var sc_a := KratorCook.image_file("res://data/ground_layers/xanadu/tex/layer_3_terrace.albedo.webp", "albedo", true)
		var sc_n := KratorCook.image_file("res://data/ground_layers/xanadu/tex/layer_3_terrace.nr.webp", "data", true)
		if rk_a != null:
			tmat.set_shader_parameter("tex_rock_albedo", ImageTexture.create_from_image(rk_a))
			tmat.set_shader_parameter("tex_rock_tile", 22.0)
		if rk_n != null:
			tmat.set_shader_parameter("tex_rock_nr", ImageTexture.create_from_image(rk_n))
		if sc_a != null:
			tmat.set_shader_parameter("tex_scree_albedo", ImageTexture.create_from_image(sc_a))
			tmat.set_shader_parameter("tex_scree_tile", 10.0)
		if sc_n != null:
			tmat.set_shader_parameter("tex_scree_nr", ImageTexture.create_from_image(sc_n))
		tmat.set_shader_parameter("climate_on", 1.0)
		tmat.set_shader_parameter("rock_triplanar", 1.0)
		tmat.set_shader_parameter("strata_k", 1.0)
		tmat.set_shader_parameter("strata_m", 2.5)
		# Crisp layered Himalayan alpine granite & dark gneiss cliffs + sharp high-ridge snow caps (ZERO soft airbrushed clay smudges!)
		tmat.set_shader_parameter("far_rock_a", Vector3(0.046, 0.050, 0.058))
		tmat.set_shader_parameter("far_rock_b", Vector3(0.122, 0.106, 0.092))
		tmat.set_shader_parameter("snow_line", -1748.0)
		tmat.set_shader_parameter("snow_soft", 5.5)
		tmat.set_shader_parameter("site_h", -1900.0)
		tmat.set_shader_parameter("site_temp", 12.0)
		tmat.set_shader_parameter("site_rain", 1300.0)
		tmat.set_shader_parameter("meadow_var", 0.68)
		tmat.set_shader_parameter("slope_soft", 1.42)
		tmat.set_shader_parameter("slope_shift", 0.14)

	city = QbCity.new()
	city.build(self)
	stats["interior_halls"] = int(city.get("metrics")["interiors"])

	sim = QbSim.new()
	sim.name = "QiblaiSim"
	people_root.add_child(sim)
	sim.setup(self, QbPrecinct.Y_KORA)

	_sync_precinct_lighting(0.0)

	var yk := QbPrecinct.Y_KORA
	var yp := QbPrecinct.Y_PRECINCT
	var yf := yk + 3.60   # Grand Prismatic Council Chamber floor
	var pois := [
		{"label": "Rainbow Temple Ceremonial Approach (walk)", "walk": true, "walk_pos": Vector3(0.0, yk + 0.15, 54.0), "yaw_deg": 0.0, "pitch_deg": 8.0},
		{"label": "Grand Prismatic Council Chamber (walk)", "walk": true, "walk_pos": Vector3(0.0, yf + 0.15, 11.5), "yaw_deg": 0.0, "pitch_deg": 5.0},
		{"label": "Kora Square & Prayer-Wheel Arcades (walk)", "walk": true, "walk_pos": Vector3(-28.0, yk + 0.15, 58.0), "yaw_deg": -55.0, "pitch_deg": 2.0},
		{"label": "South Cardinal Avenue & Threshold Gate (walk)", "walk": true, "walk_pos": Vector3(0.0, yp + 0.15, 208.0), "yaw_deg": 0.0, "pitch_deg": 4.0},
		{"label": "NE Stone Garden (Crimson & Gold)", "walk": true, "walk_pos": Vector3(170.0, yp + 0.15, -158.0), "yaw_deg": -25.0},
		{"label": "SE Lotus Water Garden (Gold & Turquoise)", "walk": true, "walk_pos": Vector3(176.0, yp + 0.65, 176.0), "yaw_deg": 45.0},
		{"label": "SW Walking Circle Garden (Turquoise & Violet)", "walk": true, "walk_pos": Vector3(-176.0, yp + 0.15, 162.0), "yaw_deg": 180.0},
		{"label": "NW Grove of Cells (Violet & Crimson)", "walk": true, "walk_pos": Vector3(-164.0, yp + 0.15, -164.0), "yaw_deg": 45.0},
		{"label": "Saffron Monastery (History Monks Gate)", "walk": true, "walk_pos": Vector3(92.0, yp + 0.15, -92.0), "yaw_deg": -135.0},
		{"label": "White Lily HQ & City Hospital (Physic Court)", "walk": true, "walk_pos": Vector3(-116.0, yp + 1.05, -116.0), "yaw_deg": 45.0},
		{"label": "Green Monastery (Viridian Tea Terraces)", "walk": true, "walk_pos": Vector3(116.0, yp + 1.05, 116.0), "yaw_deg": -45.0},
		{"label": "Sacred Precinct Mandala Aerial Overview", "eye": Vector3(195.0, yk + 155.0, 225.0), "target": Vector3(0.0, yk + 4.0, 0.0)},
		{"label": "Qiblai Oilfield & Derricks (walk)", "walk": true, "walk_pos": Vector3(-432.0, height_at(-432.0, -70.0) + 0.4, -70.0), "yaw_deg": 90.0},
	]
	_setup_standard_hud(pois)
	polities = KSimWorldPolities.build_xanadu_world()
	polities.step_world_day(1)
	polity_hud = KSimPolityHud.new()
	polity_hud.name = "PolityHud"
	add_child(polity_hud)
	polity_hud.setup(polities, "qiblai_prismarchy", not _cli_hide_ui)
	if ui != null:
		ui.hour_changed.connect(func(_h: float) -> void: _sync_precinct_lighting(0.0))
		ui.register_shortcut("qb_polity_hud", "Eightfold Prismarchy", "Toggle Eightfold-Prismarchy & Orders Drawer", "P", KEY_P, func() -> void:
			if polity_hud != null:
				polity_hud.toggle_panel())
		_register_ritual_shortcuts()
		if _cli_hide_ui:
			ui.visible = false
	_apply_cli_view_or_batch(Vector2(0.0, 56.0), 0.0)


func _register_ritual_shortcuts() -> void:
	if ui == null or sim == null:
		return
	var jumps := [
		["qb_w0", "Sanḍē · Order of the Beacon Ritual (Gold)", 6.0, 16.5],
		["qb_w1", "Manḍē · Order of the White Lily Clinic & Rite", 0.0, 11.0],
		["qb_w2", "Ṭyūsḍē · Order of the Flashing Eye Vigil (Crimson)", 1.0, 17.0],
		["qb_w3", "Vensḍē · Order of the Iridescent Flow Libation", 2.0, 16.5],
		["qb_w4", "Tarsḍē · Order of Viridian Thought Tea Commons", 3.0, 11.0],
		["qb_w5", "Firaiḍē · Order of the Violet Storm Staff Drill", 4.0, 11.0],
		["qb_w6", "Sa'arḍē · Order of the Azure Dream Star Rite", 5.0, 17.5],
		["qb_dd", "DOUBLE DARK · History Monks Ceremony (Day 90)", 90.0, 17.5],
	]
	for j: Array in jumps:
		var jd := float(j[2])
		var jh := float(j[3])
		var jlbl := str(j[1])
		ui.register_shortcut(str(j[0]), "Rainbow Temple Sacred Calendar", jlbl, "", KEY_NONE, func() -> void:
			sim.call("jump_to_schedule", jd, jh)
			_sync_precinct_lighting(0.0))


func _on_batch_hook(job: Dictionary) -> void:
	if cam != null:
		cam.fov = float(job.get("fov", 66.0))
	if ui != null:
		# Hide the entire HUD CanvasLayer (including the small "UI (H)" corner pill!) for clean captures
		ui.visible = not bool(job.get("hide_ui", true))
	if job.has("day") and sky != null:
		sky.day = float(job["day"])
	if job.has("hour") and sky != null:
		sky.hour = float(job["hour"])
		sky._update()
	if sim != null and sky != null and (job.has("day") or job.has("hour")):
		sim.call("jump_to_schedule", float(sky.day), float(sky.hour))
	_sync_precinct_lighting(0.0)


func _capture(out: String) -> void:
	var fps := Performance.get_monitor(Performance.TIME_FPS)
	var ft_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var dc := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var prims := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	print("SHOT_PERF  out=%s  hour=%.2f  fps=%.1f  frame_ms=%.2f  draw_calls=%d  prims=%d" % [
		out.get_file(), float(sky.hour) if sky != null else -1.0, fps, ft_ms, dc, prims])
	super._capture(out)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	var cur_d := float(sky.day) if sky != null else 1.0
	if sim != null:
		sim.call("step_sim", dt, cur_d, float(sky.hour) if sky != null else 10.4)
	if polities != null and int(floorf(cur_d)) != _last_polity_day:
		_last_polity_day = int(floorf(cur_d))
		polities.step_world_day(_last_polity_day)
		if polity_hud != null and polity_hud.panel_open:
			polity_hud.refresh()
	step_caravan_trains(dt)


func _process(dt: float) -> void:
	_sync_precinct_lighting(dt)
	var cm: Dictionary = city.get("metrics") if city != null else {}
	var rep: Dictionary = sim.call("get_ledger_report") if sim != null else {"ok": true}
	var rrep: Dictionary = sim.call("get_ritual_report") if (sim != null and sim.has_method("get_ritual_report")) else {}
	var rsch: Dictionary = rrep.get("schedule", {})
	var rline := "%s · %s: %s" % [str(rsch.get("weekday_name", "Sanḍē")), str(rsch.get("order_short", "")), str(rsch.get("current_title", ""))]
	var extra := "Qiblai Mandala (px 922,1595 · -1,900 m)\nLots: %d kit · Wheels: %d · %s\nDecree Treasury: %.0f qud · Ledger %s" % [
		int(stats["kit_lots"]), int(cm.get("prayer_wheels", 0)), rline,
		float((sim.get("money") as Dictionary).get("decree_treasury", 0.0)) if sim != null else 0.0,
		"closed" if bool(rep.get("ok", false)) else "OFF"]
	_tick_shots_and_cam(dt, "QIBLAI · City of the Decree", extra)
