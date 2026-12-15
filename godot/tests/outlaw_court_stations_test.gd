extends SceneTree
## Outlaw boss court stations (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md section 3.3 item 1, W6 part 1, 2026-12-14):
## every court builds from its .glb (godot/tools/build_outlaw_court_stations.py), binds its pivots in the modes it was built
## for, carries its operator anchors and a collider, stands on its floor (lowest vertex and the drawn AABB at y = 0), runs a
## full 16-phase worked cycle with every pivot above the floor, and answers [E] with its title.
## Self-clipping is gated by the builder's Python audit (_station_joint_audit.audit_station_16_phases_connected: joint gap
## <= 4.5 cm at rest, sweep clearance >= 1.8 cm against the base and >= 2.8 cm between pivots across 16 phases); the other
## station tests carry no Godot-side clip check, and neither does this one.
##   godot --headless --path godot -s res://tests/outlaw_court_stations_test.gd

## sid: {pivot name: expected mode}
const STATIONS := {
	"bdt_rv_arrears_wall_court_rig": {"Pivot_BosunChair": "hoist_y", "Pivot_MusterBellYoke": "bell_yoke_x", "Pivot_SteelyardBalanceBeam": "lever_osc_z"},
	"bdt_sth_sluice_wheel_court_rig": {"Pivot_SluiceWindlassCrank": "spin_z", "Pivot_SluiceHeadgate": "hoist_tiny_y", "Pivot_WaterskinBasketSway": "bell_yoke_x"},
	"bdt_ge_cullet_quern_court_rig": {"Pivot_QuernStoneWheelShaft": "spin_y", "Pivot_CulletRiddleShaker": "slide_z"},
	"bdt_ts_dead_cell_court_rig": {"Pivot_DeclarationBalanceBeam": "lever_osc_z", "Pivot_CellCarouselCrowngear": "spin_y"},
	"bdt_fg_boast_court_rig": {"Pivot_BoastBellYoke": "bell_yoke_x", "Pivot_BrazierBasketSway": "bell_yoke_x"},
	"bdt_xb_backward_wheel_court_rig": {"Pivot_BlackPrayerWheelShaft": "spin_y", "Pivot_EaveBellYoke": "bell_yoke_x"},
	"bdt_ddv_hand_rock_council_rig": {"Pivot_SmudgeBasketSway": "bell_yoke_x", "Pivot_CrowVaneJib": "yaw_osc_y"},
	"bdt_lf_tally_bone_weigh_court_rig": {"Pivot_TrainBalanceBeam": "lever_osc_z", "Pivot_StylusArm": "lever_osc_x"},
	"bdt_ifr_clutch_hatchery_court_rig": {"Pivot_WarmSandRiddleShaker": "slide_z", "Pivot_SailBoomJib": "yaw_osc_y"},
	"bdt_fdy_court_of_torque_rig": {"Pivot_SealPlatenScrew": "screw_press_y", "Pivot_Tray": "slide_z"},
	"bdt_khv_shade_drum_court_rig": {"Pivot_BeaterArm": "lever_osc_x", "Pivot_NitreDipBasket": "hoist_y"},
	"bdt_kr_chart_house_court_rig": {"Pivot_LantakaAzimuth": "yaw_osc_y", "Pivot_ChartBasketSway": "bell_yoke_x"},
	"bdt_lr_oar_tenth_court_rig": {"Pivot_TenthSteelyardBalanceBeam": "lever_osc_z", "Pivot_NetReelDrum": "spin_x"},
	"bdt_bw_thing_ring_court_rig": {"Pivot_BallastCounterweightBlock": "hoist_y", "Pivot_BallastWindlassDrum": "spin_x"},
}
## the prop each operator holds (the band's agreed prop ids)
const PROPS := {
	"bdt_rv_arrears_wall_court_rig": "bdt_rv_red_chalk_skein", "bdt_sth_sluice_wheel_court_rig": "bdt_sth_cracked_waterskin",
	"bdt_ge_cullet_quern_court_rig": "bdt_ge_cracked_lens", "bdt_ts_dead_cell_court_rig": "bdt_ts_dead_cell_badge",
	"bdt_fg_boast_court_rig": "fg_wildcat_boast_aurochs_horn", "bdt_xb_backward_wheel_court_rig": "bdt_xb_blacked_wheel",
	"bdt_ddv_hand_rock_council_rig": "bdt_ddv_painted_hand", "bdt_lf_tally_bone_weigh_court_rig": "bdt_lf_oracle_bone",
	"bdt_ifr_clutch_hatchery_court_rig": "bdt_ifr_riding_goad", "bdt_fdy_court_of_torque_rig": "bdt_fdy_forged_pass",
	"bdt_khv_shade_drum_court_rig": "bdt_khv_halved_finial_charm", "bdt_kr_chart_house_court_rig": "bdt_kr_white_moon_shell",
	"bdt_lr_oar_tenth_court_rig": "bdt_lr_oar_badge", "bdt_bw_thing_ring_court_rig": "bdt_bw_barge_hook",
}

var fails := 0
var done := false


func _check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		printerr("FAIL: ", msg)
	else:
		print("ok   ", msg)


func _xf_to(top: Node3D, n: Node3D) -> Transform3D:
	## n's transform in top's frame, composed by hand (works before the rig enters the tree)
	var xf := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != top:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


func _lowest_y(top: Node3D, under: Node3D) -> float:
	## lowest drawn vertex of every mesh under `under`, in top's frame
	var lo := 1e9
	var meshes: Array = under.find_children("*", "MeshInstance3D", true, false)
	if under is MeshInstance3D:
		meshes.append(under)
	for mi_n: Node in meshes:
		var mi := mi_n as MeshInstance3D
		if mi.mesh == null:
			continue
		var xf := _xf_to(top, mi)
		for si in range(mi.mesh.get_surface_count()):
			var verts: PackedVector3Array = mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			for v: Vector3 in verts:
				lo = minf(lo, (xf * v).y)
	return lo


func _drawn_aabb(rig: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi_n: Node in rig.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_n as MeshInstance3D
		if mi.mesh == null:
			continue
		var b := _xf_to(rig, mi) * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


func _initialize() -> void:
	_check(STATIONS.size() == 14, "14 outlaw courts listed")
	for sid_v: Variant in STATIONS.keys():
		var sid := str(sid_v)
		var want: Dictionary = STATIONS[sid]
		_check(KratorHeroStationRig.STATION_SPECS.has(sid), "%s: in STATION_SPECS" % sid)
		var spec: Dictionary = KratorHeroStationRig.STATION_SPECS.get(sid, {})
		_check(str(spec.get("culture", "")) == "outlaw" and str(spec.get("band", "")) != "", "%s: outlaw, band %s" % [sid, str(spec.get("band", ""))])
		_check(str(spec.get("npc_prop", "")) == str(PROPS[sid]), "%s: operator holds %s" % [sid, str(spec.get("npc_prop", ""))])
		_check(FileAccess.file_exists(str(spec.get("glb_path", ""))), "%s: glb on disk" % sid)
		var rig: Node3D = KratorHeroStationRig.make(sid)
		_check(rig != null and rig.find_child("ModelRoot", false, false) != null, "%s: loads its glb" % sid)
		if rig == null or rig.find_child("ModelRoot", false, false) == null:
			if rig != null:
				rig.free()
			continue
		root.add_child(rig)
		var model := rig.find_child("ModelRoot", false, false) as Node3D
		# pivots bound in the modes they were built for
		var n_piv := rig.find_children("Pivot_*", "Node3D", true, false).size()
		var pivs: Array = rig.get("_pivots") as Array
		_check(n_piv == want.size() and pivs.size() == n_piv, "%s: rig drives %d of %d pivots (want %d)" % [sid, pivs.size(), n_piv, want.size()])
		for pv_v: Variant in pivs:
			var pv: Dictionary = pv_v
			var nm := str(pv["name"])
			_check(want.has(nm) and str(want[nm]) == str(pv["mode"]), "%s: %s drives as %s" % [sid, nm, str(pv["mode"])])
		# operator anchors, colliders, no text
		for a: String in ["Op_0", "Anchor_Operator_0", "Anchor_Player"]:
			_check(rig.find_child(a, true, false) != null, "%s: has %s" % [sid, a])
		var op := rig.find_child("Anchor_Operator_0", true, false) as Node3D
		if op != null:
			var off := spec.get("operator_offset", Vector3.ZERO) as Vector3
			_check(op.position.distance_to(off) < 0.02, "%s: operator_offset matches Anchor_Operator_0 (%s)" % [sid, str(op.position)])
		var shapes := rig.find_children("*", "CollisionShape3D", true, false).size()
		_check(shapes >= 1 and int(rig.call("get_collider_count")) >= 1, "%s: %d collision shapes" % [sid, shapes])
		_check(rig.find_children("*", "Label3D", true, false).is_empty(), "%s: no Label3D" % sid)
		# grounded: lowest drawn vertex and the drawn AABB's floor at y = 0
		var lo := _lowest_y(rig, model)
		_check(absf(lo) <= 0.01, "%s: grounded (lowest vertex %.4f m)" % [sid, lo])
		var box := _drawn_aabb(rig)
		_check(absf(box.position.y) <= 0.01, "%s: AABB min y %.4f m, size %.2f x %.2f x %.2f m" % [sid, box.position.y, box.size.x, box.size.z, box.size.y])
		# a full worked cycle: [E], then 16 phases; every pivot moves and none dips to the floor
		var res: Variant = rig.call("trigger_interaction")
		_check(res is Dictionary and str((res as Dictionary).get("station_id", "")) == sid and str((res as Dictionary).get("title", "")) != "",
			"%s: [E] answers '%s'" % [sid, str((res as Dictionary).get("title", "")) if res is Dictionary else "?"])
		var low_piv := 1e9
		var moved := {}
		for step_i in range(16):
			rig.call("step_station", 0.18)
			for pv_v: Variant in pivs:
				var pv: Dictionary = pv_v
				var n3 := pv["node"] as Node3D
				low_piv = minf(low_piv, _lowest_y(rig, n3))
				if n3.position.distance_to(pv["base_pos"] as Vector3) > 1e-4 or n3.rotation.distance_to(pv["base_rot"] as Vector3) > 1e-4:
					moved[str(pv["name"])] = true
		_check(moved.size() == pivs.size(), "%s: %d of %d pivots move through the cycle" % [sid, moved.size(), pivs.size()])
		_check(low_piv >= 0.02, "%s: pivots stay above the floor (lowest %.3f m)" % [sid, low_piv])
		rig.free()
	KratorHeroStationRig.clear_cache()
	print("OUTLAW_COURT_STATIONS ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	done = true


func _process(_dt: float) -> bool:
	if done:
		quit(1 if fails > 0 else 0)
		return true
	return false
