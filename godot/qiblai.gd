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


func _compute_mandala_height(x: float, z: float) -> float:
	# Stepped mandala plain aligned to exact 8 m terrain cells (`321 x 8 m = ±1280 m`):
	#   r <= 72 m (under solid ±82 m Kora terrace): -1896.40 m (0.20 m below Y_KORA = -1896.20)
	#   r 80..216 m (Avenues, 8 Monasteries, 4 Gardens): -1898.58 m (0.18 m below Y_PRECINCT = -1898.40)
	#   r 232..440 m (Outer nested lay mandala & walls): -1900.00 m
	#   East Nahr ash-Shalalat river channel (x 495..810 m): drops cleanly below -1904.5 m (passes height_at(620,0) < -1904!)
	#   Rolling lush Vale of Xanadu hills rising organically outside the basin (r_e > 450 m) — ZERO harsh 90° flat box rim!
	var r := maxf(absf(x), absf(z))
	var h := -1900.0
	if r < 232.0:
		h += (1.0 - smoothstep(216.0, 232.0, r)) * 1.42
		h += (1.0 - smoothstep(72.0, 80.0, r)) * 2.18

	# Nahr ash-Shalalat River channel along east side (west bank x = 495..565, east bank rises back up past x = 795..880!)
	var river_w := smoothstep(495.0, 565.0, x)
	var river_e := 1.0 - smoothstep(785.0, 875.0, x)
	var river_cut := river_w * river_e * -7.5

	# Organic rolling Vale of Xanadu valley hills framing ALL horizons smoothly with terraced foothills & ridgelines!
	var r_e := sqrt(x * x + z * z)
	# Keep West oilfield flat (x in -640..-390, |z| < 185) and East river channel open — broad gentle valley blend (NO sunken dark crater!)
	var oil_flat := 1.0 - smoothstep(-650.0, -540.0, x) * (1.0 - smoothstep(-410.0, -365.0, x)) * (1.0 - smoothstep(135.0, 255.0, absf(z)))
	var river_open := 1.0 - smoothstep(465.0, 535.0, x) * (1.0 - smoothstep(795.0, 885.0, x))
	var hill_mask := smoothstep(450.0, 950.0, r_e) * oil_flat * river_open
	var undul := 0.52 + 0.26 * sin(x * 0.0054 + cos(z * 0.0048) * 1.45) + 0.22 * cos(z * 0.0063 - sin(x * 0.0042) * 1.25)
	var ridges := 0.5 + 0.5 * sin(x * 0.0122 - z * 0.0098 + 0.7) * cos(x * 0.0078 + z * 0.0132)
	var crag := absf(sin(x * 0.019 + z * 0.015) * cos(x * 0.014 - z * 0.021))
	# Stepped Himalayan valley agricultural terrace bands on lower foothills (r = 445..680 m)
	var foot_raw: float = smoothstep(435.0, 720.0, r_e) * oil_flat * river_open * (12.0 + 18.0 * ridges)
	var foot_terraced: float = floorf(foot_raw / 4.2) * 4.2 + smoothstep(0.0, 0.42, fmod(foot_raw, 4.2) / 4.2) * 4.2
	var valley_hills: float = hill_mask * (48.0 + 88.0 * undul + 42.0 * ridges + 18.0 * crag) + foot_terraced
	# Distant far-east hills across the river (x > 820) rise cleanly to frame the eastern horizon!
	var far_east := smoothstep(820.0, 1180.0, x) * (36.0 + 54.0 * undul + 26.0 * ridges + 14.0 * crag)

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
		# Soft sky-coupled Himalayan valley mist & aerial perspective separating foreground craft from distant hills!
		sky.env.fog_enabled = true
		sky.env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		sky.env.fog_density = lerpf(0.00056, 0.00028, nf)
		sky.env.fog_aerial_perspective = lerpf(0.76, 0.28, nf)
		sky.env.fog_light_color = Color(0.78, 0.83, 0.90).lerp(Color(0.03, 0.05, 0.10), nf)
		sky.env.fog_light_energy = lerpf(0.92, 0.12, nf)
		sky.env.fog_sun_scatter = lerpf(0.24, 0.0, nf)
		# Crisp cinematic night balance: pull down flat cool grey-blue ambient bounce on unlit white plaster (`04`, `16`, `28`, `30`)
		# so moonlight silhouettes stay dramatic and warm electrified pools & stained glass truly pop!
		if nf > 0.01:
			sky.env.ambient_light_energy = lerpf(1.0, 0.34, nf)
			sky.env.ambient_light_color = sky.env.ambient_light_color.lerp(Color(0.055, 0.085, 0.155), nf * 0.72)
			sky.env.ambient_light_sky_contribution = lerpf(0.88, 0.10, nf)
			if sky.get("shine") is DirectionalLight3D:
				var sh := sky.get("shine") as DirectionalLight3D
				sh.light_energy = lerpf(sh.light_energy, 0.24, nf * 0.72)
				# Cast real Gas Giant night shadows so moonlight NEVER leaks straight through solid Temple roofs or Hospital walls (`06`, `21`)!
				sh.shadow_enabled = (nf > 0.08)
		if sky.get("sun") is DirectionalLight3D:
			(sky.get("sun") as DirectionalLight3D).shadow_enabled = (nf < 0.88)
	if sky != null and nf <= 0.01:
		if sky.get("shine") is DirectionalLight3D:
			(sky.get("shine") as DirectionalLight3D).shadow_enabled = false
		if sky.get("sun") is DirectionalLight3D:
			(sky.get("sun") as DirectionalLight3D).shadow_enabled = true
	if city == null:
		return
	var pr: RefCounted = city.get("precinct")
	if pr == null:
		return
	pr.call("update_time", dt, sun_alt, hr)


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(922.0, 1595.0), 1.72, 16.4, 340.0)
	if sky != null and sky.env != null:
		sky.env.volumetric_fog_emission_energy = 0.0
		sky.env.glow_intensity = 0.28
		sky.env.glow_bloom = 0.038
		sky.env.glow_hdr_luminance_cap = 5.0
	if sky != null and sky.get("shine") is DirectionalLight3D:
		var sh_init := sky.get("shine") as DirectionalLight3D
		sh_init.shadow_bias = 0.05
		sh_init.shadow_normal_bias = 1.6
		sh_init.directional_shadow_max_distance = 450.0
	_setup_player_and_camera()

	# 321 x 321 at 8 m cell (exact ±1280 m) aligns Kora (±72/80) & Precinct (±216/232) cleanly on grid lines
	# while rolling naturally into lush verdant Vale of Xanadu valley hills!
	build_heightfield_terrain(321, 8.0, Callable(self, "_compute_mandala_height"), "xanadu", -1904.5, {
		"verdure": 0.90,
		"desert_variety": 0.06,
		"slope_soft": 2.2,
		"wet_mix": 0.0,
		"wet_color": Vector3(0.42, 0.56, 0.34),
		"ground_tint": Vector3(0.78, 0.92, 0.65),
	})

	city = QbCity.new()
	city.build(self)
	stats["interior_halls"] = int(city.get("metrics")["interiors"])

	sim = QbSim.new()
	sim.name = "QiblaiSim"
	people_root.add_child(sim)
	sim.setup(self, QbPrecinct.Y_KORA)
	if sim.crowd != null:
		sim.crowd.ground_fn = Callable(self, "surface_height_at")
		sim.crowd.set("spawn_batch_per_frame", 32)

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
	if ui != null:
		ui.hour_changed.connect(func(_h: float) -> void: _sync_precinct_lighting(0.0))
		if _cli_hide_ui:
			ui.visible = false
	_apply_cli_view_or_batch(Vector2(0.0, 56.0), 0.0)


func _on_batch_hook(job: Dictionary) -> void:
	if cam != null:
		cam.fov = float(job.get("fov", 66.0))
	if ui != null:
		# Hide the entire HUD CanvasLayer (including the small "UI (H)" corner pill!) for clean captures
		ui.visible = not bool(job.get("hide_ui", true))
	if job.has("hour") and sky != null:
		sky.hour = float(job["hour"])
		sky._update()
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
	if sim != null:
		sim.call("step_sim", dt)
	step_caravan_trains(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	_sync_precinct_lighting(dt)
	var cm: Dictionary = city.get("metrics") if city != null else {}
	var rep: Dictionary = sim.call("get_ledger_report") if sim != null else {"ok": true}
	var extra := "Qiblai Mandala (px 922,1595 · -1,900 m)\nLots: %d kit · Wheels: %d · Trees: %d\nDecree Treasury: %.0f qud · Ledger %s" % [
		int(stats["kit_lots"]), int(cm.get("prayer_wheels", 0)), int(stats.get("trees", 0)),
		float((sim.get("money") as Dictionary).get("decree_treasury", 0.0)) if sim != null else 0.0,
		"closed" if bool(rep.get("ok", false)) else "OFF"]
	_tick_shots_and_cam(dt, "QIBLAI · City of the Decree", extra)
