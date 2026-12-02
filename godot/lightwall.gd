extends "res://xanadu/xa_scene_base.gd"
## Lāiṭwāl, the Light Wall — Opal Valley Two-Halves Town (`res://lightwall.tscn`, R2).
## Canonical `settlements/lightwall/PLAN.md` (`px 1028, 1653`, pop 5,000, Sinter Lake +1,290 m):
## Upper Fault Scarp Glazier moonglass wall (`tungang.glb`), Lower Bench Xanadui & Assay Hall
## (`xanadu.glb` + world-PBR Glazier Glassworks), Great Potch opal adit, and dusk glow.

const LwTown := preload("res://lightwall/lw_town.gd")
const LwSim := preload("res://lightwall/lw_sim.gd")

var lw_town: RefCounted = null
var sim: Node = null


func _compute_scarp_bench_height(x: float, z: float) -> float:
	# South of z = 128 m descends into the +1,290 m Opal Sinter Lake;
	# z in [-35, +125] is the 1,330 m lakeshore Xanadui bench;
	# North of z = -35 climbs steeply up terraced fault ledges toward +2,100 m north wall.
	var lake_t := smoothstep(115.0, 150.0, z)
	var bench_y := 1330.0 + clampf((35.0 - z) / 140.0, 0.0, 1.0) * 28.0
	var y := lerpf(bench_y, 1282.0, lake_t)
	if z < -45.0:
		var u := clampf((-45.0 - z) / 260.0, 0.0, 1.0)
		var terraced := floorf(u * 4.5) * 32.0 + u * 210.0
		y = 1350.0 + terraced + clampf((-305.0 - z) / 300.0, 0.0, 1.0) * 520.0
	var wing := maxf(0.0, absf(x) - 240.0) * 0.18
	return y + wing


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(1028.0, 1653.0), 1.35, 18.2, 320.0)
	_setup_player_and_camera()

	build_heightfield_terrain(129, 14.0, Callable(self, "_compute_scarp_bench_height"), "xanadu", 1290.0, {
		"verdure": 0.64,
		"desert_variety": 0.14,
		"ground_tint": Vector3(0.80, 0.88, 0.78),
	})

	lw_town = LwTown.new()
	lw_town.build(self)
	stats["interior_halls"] = int(lw_town.get("metrics")["interiors"])
	stats["watercraft_count"] = int(lw_town.get("metrics")["watercraft_count"])

	sim = LwSim.new()
	sim.name = "LaitwalSim"
	people_root.add_child(sim)
	sim.setup(self, 1330.0)

	var pois := [
		{"label": "Glazier Glassworks & Assay Hall (walk)", "walk": true, "walk_pos": Vector3(28.0, height_at(28.0, 42.0) + 0.5, 42.0), "yaw_deg": 0.0},
		{"label": "Stair Foot Bazaar & Wall (walk)", "walk": true, "walk_pos": Vector3(0.0, height_at(0.0, 10.0) + 0.5, 10.0), "yaw_deg": 0.0},
		{"label": "Great Potch Opal Adit (walk)", "walk": true, "walk_pos": Vector3(-135.0, height_at(-135.0, -35.0) + 0.5, -35.0), "yaw_deg": 20.0},
		{"label": "Sinter Lake Quays (walk)", "walk": true, "walk_pos": Vector3(0.0, 1292.6, 128.0), "yaw_deg": 0.0},
		{"label": "Dusk Light Wall from Lake", "eye": Vector3(45.0, 1345.0, 290.0), "target": Vector3(0.0, 1410.0, -120.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(28.0, 44.0), 0.0)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if sim != null and lw_town != null:
		sim.call("step_sim", dt, lw_town.get("vessels"))
	step_caravan_trains(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	if lw_town != null and sky != null:
		lw_town.call("update_dusk_glow", float(sky.hour))
	var lm: Dictionary = lw_town.get("metrics") if lw_town != null else {}
	var rep: Dictionary = sim.call("get_ledger_report") if sim != null else {"ok": true}
	var extra := "Laitwal Light Wall (px 1028,1653 · 1,290..2,100 m)\nGlazier Lots: %d · Xanadui: %d · Moonglass Bays: %d\nSultan's Fifth: %.0f qud · Ledger %s" % [
		int(lm.get("glazier_lots", 0)), int(lm.get("xanadu_lots", 0)), int(lm.get("moonglass_bays", 0)),
		float((sim.get("money") as Dictionary).get("fifth_treasury", 0.0)) if sim != null else 0.0,
		"closed" if bool(rep.get("ok", false)) else "OFF"]
	_tick_shots_and_cam(dt, "LAITWAL · The Light Wall", extra)
