extends "res://xanadu/xa_scene_base.gd"
## Strongbow — Ancients' Cliff Arcology & Scarp Lift (`res://strongbow.tscn`, R2).
## Canonical `settlements/strongbow/PLAN.md` (`px 1001, 1596`): +760 m Foot to +1,400 m Scarp Lip,
## multi-stop girder cliff-lifts (`KratorCliffLift`), derelict Rift-Line (`KratorLineTrainSpline`),
## radial Xanadu foot town, Lip Customs Fort, Grand Lobby & Customs interiors, and rigged citizens.

const SbArcology := preload("res://strongbow/sb_arcology.gd")
const SbSim := preload("res://strongbow/sb_sim.gd")

## the lip plateau of _compute_scarp_height (this scene's own ground; the open worlds stand the full design on theirs: strongbow/sb_seat.gd)
const LIP_Y_REF := 1400.0

var arcology: RefCounted = null
var sim: Node = null


func _compute_scarp_height(x: float, z: float) -> float:
	# South/east of z = +20 is the open +760 m foot amphitheatre; north of z = -15 rises sharply
	# up the Rift scarp wall to +1,400 m plateau behind z = -190.
	var base_y := 760.0
	if z >= 18.0:
		var dome := maxf(0.0, (Vector2(x, z - 105.0).length() - 165.0) * 0.10)
		var mound := sin(x * 0.015) * cos(z * 0.014) * 3.5 * clampf((Vector2(x, z - 85.0).length() - 120.0) / 80.0, 0.0, 1.0)
		return base_y + dome + mound
	var t := clampf((-12.0 - z) / 182.0, 0.0, 1.0)
	var cliff := smoothstep(0.0, 1.0, t) * 640.0
	# Cut back cliff center slightly behind Spine drums so lift shafts & terraces stay proud
	var bay_cut := exp(-pow((x + 12.0) / 95.0, 2.0)) * 55.0 * clampf(1.0 - absf(t - 0.5) * 2.0, 0.0, 1.0)
	var lip_flat := base_y + cliff - bay_cut
	if z < -205.0:
		# Flat customs plateau at +1,400 m on the lip around x in [-100, +100], z in [-295, -210]
		var edge := maxf(0.0, absf(x) - 105.0) * 0.14 + maxf(0.0, (-300.0 - z)) * 0.16
		return 1400.0 + edge
	return lip_flat


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(1001.0, 1596.0), 1.18, 10.6, 360.0)
	_setup_player_and_camera()

	build_heightfield_terrain(129, 16.0, Callable(self, "_compute_scarp_height"), "riftrim", -99999.0, {
		"verdure": 0.42,
		"desert_variety": 0.24,
		"ground_tint": Vector3(0.76, 0.72, 0.64),
	})

	arcology = SbArcology.new()
	arcology.build(self)
	stats["interior_halls"] = int(arcology.get("metrics")["interiors"])

	sim = SbSim.new()
	sim.name = "StrongbowSim"
	people_root.add_child(sim)
	sim.setup(self, 760.0)

	var pois := [
		{"label": "Foot Plaza & L1 Lift (walk)", "walk": true, "walk_pos": Vector3(0.0, 760.4, 8.0), "yaw_deg": 0.0},
		{"label": "Grand Arcology Lobby (walk)", "walk": true, "walk_pos": Vector3(0.0, 760.8, 36.0), "yaw_deg": 0.0},
		{"label": "Ride L1 Lift to Terrace T1 (walk)", "walk": true, "walk_pos": Vector3(0.0, 760.5, -6.0), "yaw_deg": 0.0, "board_lift": true},
		{"label": "Scarp Lip Customs Hall +1,400 m (walk)", "walk": true, "walk_pos": Vector3(0.0, 1400.8, -264.0), "yaw_deg": 0.0},
		{"label": "Abandoned Rift-Line Terminus (walk)", "walk": true, "walk_pos": Vector3(-36.0, 760.4, 96.0), "yaw_deg": 90.0},
		{"label": "Arcology Scarp & Spine Overview", "eye": Vector3(175.0, 960.0, 220.0), "target": Vector3(-20.0, 980.0, -45.0)},
		{"label": "Nock & Leaning Tower Horizon", "eye": Vector3(-210.0, 1450.0, 110.0), "target": Vector3(-45.0, 1290.0, -40.0)},
	]
	_setup_standard_hud(pois)
	ui.poi_selected.connect(func(pd: Dictionary) -> void:
		if bool(pd.get("board_lift", false)) and arcology.get("primary_lift") != null:
			(arcology.get("primary_lift") as Node3D).call("snap_walker_to_deck", walker)
	)
	_apply_cli_view_or_batch(Vector2(0.0, 44.0), 0.0)


func _on_batch_hook(job: Dictionary) -> void:
	if bool(job.get("board_lift", false)) and arcology != null and arcology.get("primary_lift") != null:
		var lift: Node3D = arcology.get("primary_lift")
		lift.call("step_lift", 2.2)
		lift.call("snap_walker_to_deck", walker)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if sim != null and arcology != null:
		sim.call("step_sim", dt, arcology.get("lifts"))
	step_caravan_trains(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	var lifts_arr: Array = arcology.get("lifts") as Array if arcology != null else []
	var l1_txt := "idle"
	if not lifts_arr.is_empty():
		var st: Dictionary = (lifts_arr[0] as Node3D).call("get_state")
		l1_txt = "%s %.1f m" % [str(st.get("state", "DWELL")), float(st.get("y", 760.0))]
	var rep: Dictionary = sim.call("get_ledger_report") if sim != null else {"ok": true}
	var extra := "Strongbow Arcology (px 1001,1596 · 760..1400 m)\nLift L1: %s · Lifts: %d · Lots: %d kit\nTreasury: %.0f qud · Ledger %s" % [
		l1_txt, lifts_arr.size(), int(stats["kit_lots"]),
		float((sim.get("money") as Dictionary).get("treasury", 0.0)) if sim != null else 0.0,
		"closed" if bool(rep.get("ok", false)) else "OFF"]
	_tick_shots_and_cam(dt, "STRONGBOW · Cliff Arcology & Lift", extra)
