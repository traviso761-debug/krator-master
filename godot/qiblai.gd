extends "res://xanadu/xa_scene_base.gd"
## Qiblai — Holy City of the Decree, Mandala of the Prismarchy (`res://qiblai.tscn`, R2).
## Canonical `settlements/qiblai/PLAN.md` (`px 922, 1595`, `-1,900 m` Vale flat):
## Nested walled mandala squares, Rainbow Temple & 8-color Hall of Decree, Prismarchy Kora
## prayer wheels, 8 monastery spokes, Qiblai Oilfield, and Nahr ash-Shalalat riverfront.

const QbCity := preload("res://qiblai/qb_city.gd")
const QbSim := preload("res://qiblai/qb_sim.gd")

var city: RefCounted = null
var sim: Node = null


func _compute_mandala_height(x: float, z: float) -> float:
	# Flat -1,900 m mandala plain stepping up slightly on the central sacred temple plaza,
	# dropping along the east Nahr ash-Shalalat channel (x > 520 m).
	var r := maxf(absf(x), absf(z))
	var inner_step := (1.0 - smoothstep(105.0, 140.0, r)) * 2.4 + (1.0 - smoothstep(42.0, 65.0, r)) * 1.4
	var river_cut := smoothstep(495.0, 565.0, x) * -7.5
	var rim := maxf(0.0, (r - 680.0)) * 0.14
	return -1900.0 + inner_step + river_cut + rim


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(922.0, 1595.0), 1.72, 10.4, 280.0)
	_setup_player_and_camera()

	build_heightfield_terrain(129, 16.0, Callable(self, "_compute_mandala_height"), "xanadu", -1904.5, {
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
	sim.setup(self, -1900.0)

	var y0 := height_at(0.0, 74.0)
	var pois := [
		{"label": "Hall of Decree & 8-Color Sanctum (walk)", "walk": true, "walk_pos": Vector3(0.0, y0 + 0.45, 70.0), "yaw_deg": 0.0},
		{"label": "Prismarchy Kora & Great Wheel (walk)", "walk": true, "walk_pos": Vector3(0.0, y0 + 0.45, 42.0), "yaw_deg": 0.0},
		{"label": "Qiblai Oilfield & Derricks (walk)", "walk": true, "walk_pos": Vector3(-432.0, height_at(-432.0, -70.0) + 0.4, -70.0), "yaw_deg": 90.0},
		{"label": "Kora Pilgrim Hospice (walk)", "walk": true, "walk_pos": Vector3(114.0, height_at(114.0, 0.0) + 0.4, 0.0), "yaw_deg": -90.0},
		{"label": "Mandala Squares & Temple Overview", "eye": Vector3(220.0, -1735.0, 260.0), "target": Vector3(0.0, -1888.0, -10.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(0.0, 76.0), 0.0)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if sim != null:
		sim.call("step_sim", dt)
	step_caravan_trains(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	var cm: Dictionary = city.get("metrics") if city != null else {}
	var rep: Dictionary = sim.call("get_ledger_report") if sim != null else {"ok": true}
	var extra := "Qiblai Mandala (px 922,1595 · -1,900 m)\nLots: %d kit · Wheels: %d · Derricks: %d\nDecree Treasury: %.0f qud · Ledger %s" % [
		int(stats["kit_lots"]), int(cm.get("prayer_wheels", 0)), int(cm.get("derricks", 0)),
		float((sim.get("money") as Dictionary).get("decree_treasury", 0.0)) if sim != null else 0.0,
		"closed" if bool(rep.get("ok", false)) else "OFF"]
	_tick_shots_and_cam(dt, "QIBLAI · City of the Decree", extra)
