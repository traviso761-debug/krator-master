extends SceneTree
## Xanadu guild and Order stations (GUILDS-FITS-PROPS-SCOPE.md sections 4 and 8, 2026-12-07): every station builds from its
## .glb with its pivots driven in the right modes and its colliders, steps without error, and the placed ones stand in
## Erehwon, Qiblai and Strongwall on their ground (no corner floating) and clear of every other collider.
##   godot --headless --path godot -s res://tests/xanadu_guild_stations_test.gd

## sid: {pivot name: expected mode}
const STATIONS := {
	"xg_goldsmith_bench_rig": {"Pivot_SpindleDrill": "screw_press_y", "Pivot_BalanceBeam": "lever_osc_z"},
	"xg_spice_quern_rig": {"Pivot_WheelShaft": "spin_y", "Pivot_Recoil": "slide_z"},
	"xg_drawloom_rig": {"Pivot_BeamTilt": "lever_osc_z", "Pivot_PullRope": "hoist_y"},
	"xg_dye_vat_rig": {"Pivot_Jib": "yaw_osc_y", "Pivot_BucketRope": "hoist_y"},
	"xg_prayer_wheel_lathe_rig": {"Pivot_DrumMandrel": "spin_x", "Pivot_Flywheel": "spin_x", "Pivot_Treadle": "lever_osc_x"},
	"xg_cacao_press_rig": {"Pivot_PullBar": "press_bar_y", "Pivot_PlatenBlock": "platen_drop_y"},
	"xg_strongwall_assay_furnace_rig": {"Pivot_FireboxDoor": "door_osc_y", "Pivot_BalanceBeam": "lever_osc_z"},
	"viridian_tea_brick_screw_press": {"Pivot_PressScrew": "spin_y", "Pivot_PlatenBlock": "platen_drop_y"},
	"tempest_archery_butts_and_target_wheel": {"Pivot_TargetWheel": "spin_z", "Pivot_BasketSway": "bell_yoke_x"},
	"lily_opium_cake_press": {"Pivot_PressLever": "press_bar_y", "Pivot_PlatenBlock": "platen_drop_y"},
}
## where each is placed: scene -> {sid: footprint half-extents (local x, z) of its floor}
const PLACED := {
	"erewhon": {"xg_goldsmith_bench_rig": Vector2(1.55, 0.75), "xg_drawloom_rig": Vector2(1.60, 1.25), "xg_dye_vat_rig": Vector2(1.85, 1.25),
		"xg_cacao_press_rig": Vector2(1.25, 0.85), "viridian_tea_brick_screw_press": Vector2(1.25, 0.80)},
	"qiblai": {"xg_prayer_wheel_lathe_rig": Vector2(1.25, 0.75), "xg_spice_quern_rig": Vector2(1.15, 0.75),
		"tempest_archery_butts_and_target_wheel": Vector2(2.6, 1.25), "lily_opium_cake_press": Vector2(0.95, 0.65)},
	"strongwall": {"xg_strongwall_assay_furnace_rig": Vector2(1.45, 1.15)},
}

var fails := 0
var phase := 0
var frame := 0
var scene: Node3D = null


func _check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		printerr("FAIL: ", msg)
	else:
		print("ok   ", msg)


func _initialize() -> void:
	for sid_v: Variant in STATIONS.keys():
		var sid := str(sid_v)
		var want: Dictionary = STATIONS[sid]
		_check(KratorHeroStationRig.STATION_SPECS.has(sid), "%s: in STATION_SPECS" % sid)
		var rig: Node3D = KratorHeroStationRig.make(sid)
		_check(rig != null, "%s: builds" % sid)
		if rig == null:
			continue
		root.add_child(rig)
		var n_piv := rig.find_children("Pivot_*", "Node3D", true, false).size()
		_check(n_piv == want.size(), "%s: %d pivots (want %d)" % [sid, n_piv, want.size()])
		var pivs: Array = rig.get("_pivots") as Array
		_check(pivs.size() == n_piv, "%s: rig drives %d of %d pivots" % [sid, pivs.size(), n_piv])
		for pv_v: Variant in pivs:
			var pv: Dictionary = pv_v
			var nm := str(pv["name"])
			_check(want.has(nm) and str(want[nm]) == str(pv["mode"]), "%s: %s drives as %s" % [sid, nm, str(pv["mode"])])
		var shapes := rig.find_children("*", "CollisionShape3D", true, false).size()
		_check(shapes >= 1, "%s: %d collision shapes" % [sid, shapes])
		_check(rig.find_children("*", "Label3D", true, false).is_empty(), "%s: no Label3D" % sid)
		var moved := false
		for i in range(40):
			rig.call("step_station", 0.05)
		rig.call("trigger_interaction")
		for i in range(20):
			rig.call("step_station", 0.05)
		for pv_v: Variant in pivs:
			var pv: Dictionary = pv_v
			var n3 := pv["node"] as Node3D
			if n3.position.distance_to(pv["base_pos"] as Vector3) > 1e-4 or n3.rotation.distance_to(pv["base_rot"] as Vector3) > 1e-4:
				moved = true
		_check(moved, "%s: pivots move when worked" % sid)
		rig.free()
	for p: String in ["res://erewhon/er_works.gd", "res://qiblai/qb_city.gd", "res://xanadu_march_post.gd"]:
		_check(load(p) != null, "parses " + p)
	scene = (load("res://erewhon.tscn") as PackedScene).instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)


func _check_placed(key: String) -> void:
	var want: Dictionary = PLACED[key]
	var found := {}
	for n: Node in scene.find_children("Station_*", "Node3D", true, false):
		var sid := str(n.get("station_id"))
		if want.has(sid):
			found[sid] = n
	for sid_v: Variant in want.keys():
		var sid := str(sid_v)
		_check(found.has(sid), "%s: %s placed" % [key, sid])
		if not found.has(sid):
			continue
		var rig := found[sid] as Node3D
		var xf := rig.global_transform
		var ext: Vector2 = want[sid]
		var lo := 1e9
		var hi := -1e9
		for i in range(5):
			for j in range(5):
				var lp := Vector3(lerpf(-ext.x, ext.x, float(i) / 4.0), 0.0, lerpf(-ext.y, ext.y, float(j) / 4.0))
				var wp := xf * lp
				var d: float = float(scene.call("height_at", wp.x, wp.z)) - xf.origin.y
				lo = minf(lo, d)
				hi = maxf(hi, d)
		# lo < 0: the ground drops below the floor there (a floating corner); hi: how deep the floor is dug in uphill
		_check(lo >= -0.06 and hi <= 0.70, "%s: %s on its ground (floor-to-ground %.2f .. %.2f m)" % [key, sid, lo, hi])
		# nothing else's collider inside the station's footprint, from knee height to 2 m
		var own: Array[RID] = []
		for b: Node in rig.find_children("*", "CollisionObject3D", true, false):
			own.append((b as CollisionObject3D).get_rid())
		var q := PhysicsShapeQueryParameters3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(ext.x * 2.0, 1.6, ext.y * 2.0)
		q.shape = bs
		q.transform = Transform3D(xf.basis, xf * Vector3(0.0, 1.2, 0.0))
		q.exclude = own
		q.collide_with_areas = false
		var hits: Array = rig.get_world_3d().direct_space_state.intersect_shape(q, 16)
		var names: Array = []
		for h_v: Variant in hits:
			var co: Object = (h_v as Dictionary).get("collider")
			names.append(str((co as Node).name) if co is Node else "?")
		_check(hits.is_empty(), "%s: %s clear of other colliders %s" % [key, sid, str(names)])


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	if phase == 0:
		_check_placed("erewhon")
		scene.queue_free()
		scene = (load("res://qiblai.tscn") as PackedScene).instantiate() as Node3D
		root.add_child(scene)
		phase = 1
		frame = 0
	elif phase == 1:
		_check_placed("qiblai")
		scene.queue_free()
		scene = (load("res://xanadu_march_post.tscn") as PackedScene).instantiate() as Node3D
		scene.set("enable_crowd", false)
		root.add_child(scene)
		phase = 2
		frame = 0
	elif phase == 2:
		if frame == 6:
			scene.call("load_post", "strongwall")
			return false
		if frame < 12:
			return false
		_check_placed("strongwall")
		print("XANADU_GUILD_STATIONS ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
		quit(1 if fails > 0 else 0)
		return true
	return false
