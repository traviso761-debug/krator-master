extends "res://xanadu/xa_scene_base.gd"
## Qiblai — Holy City of the Decree, Mandala of the Prismarchy (`res://qiblai.tscn`, R2).
## Citadel-grade Sacred Precinct: Rainbow Temple & Grand Prismatic Council Chamber,
## Kora Square & Electrified Prayer-Wheel Arcades, Cardinal & Diagonal Processional Avenues,
## 4 Corner Meditation Gardens, All 8 Equal-Area Monasteries, Outer Lay Quarters,
## Qiblai Oilfield, and Nahr ash-Shalalat Riverfront.

const QbCity := preload("res://qiblai/qb_city.gd")
const QbPrecinct := preload("res://qiblai/qb_precinct.gd")
const QbSim := preload("res://qiblai/qb_sim.gd")

var city: RefCounted = null
var sim: Node = null


func _compute_mandala_height(x: float, z: float) -> float:
	# Stepped mandala plain aligned to exact 8 m terrain cells:
	#   r <= 72 m (under solid ±82 m Kora terrace): -1896.40 m (0.20 m below Y_KORA = -1896.20)
	#   r 80..216 m (Avenues, 8 Monasteries, 4 Gardens): -1898.58 m (0.18 m below Y_PRECINCT = -1898.40)
	#   r >= 232 m (Outer lay quarters & walls): -1900.00 m
	#   East Nahr ash-Shalalat river channel (x > 495 m): drops to -1907.5 m.
	var r := maxf(absf(x), absf(z))
	var h := -1900.0
	if r < 232.0:
		h += (1.0 - smoothstep(216.0, 232.0, r)) * 1.42
		h += (1.0 - smoothstep(72.0, 80.0, r)) * 2.18
	var river_cut := smoothstep(495.0, 565.0, x) * -7.5
	var rim := maxf(0.0, (r - 680.0)) * 0.14
	return h + river_cut + rim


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
	if sky != null and sky.env != null:
		# Sky-coupled zero-night-glow invariant: volumetric fog never self-emits at night
		sky.env.volumetric_fog_emission_energy = 0.0
	if city == null:
		return
	var pr: RefCounted = city.get("precinct")
	if pr == null:
		return
	var sun_alt := 28.0
	var hr := 10.4
	if sky != null:
		hr = float(sky.hour)
		if sky.state is Dictionary and (sky.state as Dictionary).has("sunAlt"):
			sun_alt = float((sky.state as Dictionary)["sunAlt"])
	pr.call("update_time", dt, sun_alt, hr)


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(922.0, 1595.0), 1.72, 16.4, 340.0)
	if sky != null and sky.env != null:
		sky.env.volumetric_fog_emission_energy = 0.0
		sky.env.glow_intensity = 0.36
		sky.env.glow_bloom = 0.055
		sky.env.glow_hdr_luminance_cap = 6.0
	_setup_player_and_camera()

	# 257 x 257 at 8 m cell (exact ±1024 m) aligns Kora (±72/80) and Precinct (±216/232) cleanly on grid lines
	build_heightfield_terrain(257, 8.0, Callable(self, "_compute_mandala_height"), "xanadu", -1904.5, {
		"verdure": 0.72,
		"desert_variety": 0.12,
		"ground_tint": Vector3(0.84, 0.90, 0.76),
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
	_apply_cli_view_or_batch(Vector2(0.0, 56.0), 0.0)


func _on_batch_hook(job: Dictionary) -> void:
	if cam != null:
		cam.fov = float(job.get("fov", 66.0))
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
	var extra := "Qiblai Mandala (px 922,1595 · -1,900 m)\nLots: %d kit · Wheels: %d · Derricks: %d\nDecree Treasury: %.0f qud · Ledger %s" % [
		int(stats["kit_lots"]), int(cm.get("prayer_wheels", 0)), int(cm.get("derricks", 0)),
		float((sim.get("money") as Dictionary).get("decree_treasury", 0.0)) if sim != null else 0.0,
		"closed" if bool(rep.get("ok", false)) else "OFF"]
	_tick_shots_and_cam(dt, "QIBLAI · City of the Decree", extra)
