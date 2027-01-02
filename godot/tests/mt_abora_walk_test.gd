extends SceneTree
## Step 7 & 7b Headless Walk, Flood, Materials, Live Ephemeris, Gadgets & Look Audit for Mt. Abora!
## Verifies:
##   1. 0 plan faults, 0 missing PBR materials/textures, <= 26 active lights across all 8 zones.
##   2. Human 1.8 m physics floor flood (WalkAudit): ALL 31 rooms across 8 zones (-8.4 m Mirror Pier
##      up to +5.6 m Armillary Spire) flooded cleanly from switchback_landing with leaks=0
##      and 100% of [E] prompts reachable!
##   3. LookAudit across all enclosed zones (ab_refuge, ab_wheel_tunnel, ab_cloister):
##      holes=0, backs=0, insides=0!
##   4. All 19 gadgets + 3 cross-zone linkages + live 3-mode Station ephemeris ignition verified!

const Plan := preload("res://mt_abora/ab_plan.gd")
const Audit := preload("res://krator/walk_audit.gd")
const Look := preload("res://krator/look_audit.gd")

var _scene: Node3D = null
var _frame := 0
var _pass := 0
var _fail := 0
var _t0 := 0


func _check(name: String, ok: bool, detail := "") -> void:
	if ok:
		_pass += 1
		print("  [PASS] %s%s" % [name, (": " + detail) if detail != "" else ""])
	else:
		_fail += 1
		printerr("  [FAIL] %s%s" % [name, (": " + detail) if detail != "" else ""])


func _initialize() -> void:
	_t0 = Time.get_ticks_msec()
	var ps: PackedScene = load("res://mt_abora_shrine.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nMT. ABORA WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
	quit(0 if _fail == 0 else 1)
	return true


func _run_audit() -> void:
	# 1. Plan, Materials & Lamp Budget integrity
	var pf: Array[String] = Plan.audit()
	_check("plan_zero_faults", pf.is_empty(), str(pf))
	var mats: RefCounted = _scene.get("mats")
	var miss: Array = mats.get("missing") if mats.get("missing") is Array else []
	_check("materials_zero_missing", miss.is_empty(), "missing=%s" % str(miss))

	var zones: Dictionary = _scene.get("zones")
	_check("zones_8_built", zones.size() == 8, "zones=%d" % zones.size())

	var lamp_n := 0
	for zid: String in zones:
		for c: Node in (zones[zid] as Node).find_children("*", "Light3D", true, false):
			if not (c is DirectionalLight3D):
				lamp_n += 1
	_check("active_lamps_within_budget", lamp_n <= 26, "lamps=%d/26" % lamp_n)

	# 2. Human 1.8 m Physics Floor Flood across ALL 31 rooms (-8.4 m .. +5.6 m)!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -46.5 and p.x <= 44.5 and p.z >= -78.5 and p.z <= 56.5 and p.y >= -9.6 and p.y <= 14.0)
	a.call("flood", [Vector3(0.0, -3.1, 49.5)])
	var pos: PackedVector3Array = a.get("pos")
	var leaks: Array = a.get("leaks")
	var area_m2 := float(pos.size()) / 4.0
	_check("human_flood_clean", pos.size() >= 10000 and leaks.is_empty(),
		"cells=%d (%.0f m2) leaks=%d %s" % [pos.size(), area_m2, leaks.size(), str(leaks.slice(0, 6))])

	var rooms: Array = _scene.get("rooms")
	var hits := {}
	for p: Vector3 in pos:
		for r: Dictionary in rooms:
			if (r["box"] as AABB).has_point(p + Vector3(0, 0.35, 0)):
				hits[r["id"]] = int(hits.get(r["id"], 0)) + 1
	var unreached: Array[String] = []
	for r: Dictionary in rooms:
		if int(hits.get(r["id"], 0)) < 4:
			unreached.append("%s(%d)" % [str(r["id"]), int(hits.get(r["id"], 0))])
	_check("all_31_rooms_flooded", unreached.is_empty(),
		"%d/%d flooded (missed=%s)" % [rooms.size() - unreached.size(), rooms.size(), str(unreached)])

	# Every [E] prompt reachable from flooded floor!
	var bad_prompts: Array[String] = []
	var total_uses := 0
	for zid: String in zones:
		var z: Node3D = zones[zid]
		for u: Dictionary in (z.get("uses") as Array):
			total_uses += 1
			var wp: Vector3 = z.transform * (u["p"] as Vector3)
			var reach := float(u.get("reach", 3.6))
			if int(a.call("near", wp - Vector3(0, 0.9, 0), reach * 1.15, 2.5)) < 0:
				bad_prompts.append("%s:%s@%s" % [zid, str(u.get("id", "?")), str(wp.snappedf(0.1))])
	_check("all_prompts_reachable", total_uses >= 27 and bad_prompts.is_empty(),
		"%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 3. LookAudit across all enclosed zones (ab_refuge, ab_wheel_tunnel, ab_cloister): holes=0, backs=0, insides=0!
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["ab_refuge", "ab_wheel_tunnel", "ab_cloister"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		for s in range(1, 56):
			var qp := eye + d * (float(s) * 0.72)
			if zid_s == "ab_refuge":
				# Rays exiting east doors into Kora Court/Stave Shelter or west high window out into alpine sky!
				if qp.x > -23.8 and qp.y > -0.2:
					return true
				if qp.x < -46.2 and qp.y > 0.8:
					return true
			elif zid_s == "ab_wheel_tunnel":
				# Rays exiting south stepped portals into Kora North (z > -15.8, y > 0) or north ascent into Rotunda/Crater sky (z < -36.2, y > 0)!
				if qp.z > -15.8 and qp.y > -0.1:
					return true
				if qp.z < -36.2 and qp.y > -0.1:
					return true
			elif zid_s == "ab_cloister":
				# Rays exiting west doors into Kora Court (x < 23.8), east daylight slits (x > 44.2), or south window (z > 24.2)!
				if qp.x < 23.8 and qp.y > -0.1:
					return true
				if qp.x > 44.2 and qp.y > 0.9:
					return true
				if qp.z > 24.2 and qp.y > 0.9:
					return true
		return false

	for zid: String in enclosed:
		var eyes := PackedVector3Array()
		var feet := PackedVector3Array()
		for p: Vector3 in pos:
			if str(_scene.call("_zone_at", p + Vector3(0, 0.4, 0))) == zid:
				feet.append(p)
				eyes.append(p + Vector3(0.0, 1.62, 0.0))
		if eyes.is_empty():
			continue
		var step_s := maxi(1, eyes.size() / 42)
		var s_eyes := PackedVector3Array()
		var s_feet := PackedVector3Array()
		for i in range(0, eyes.size(), step_s):
			s_eyes.append(eyes[i])
			s_feet.append(feet[i])
		var raw: Array = la.call("look", all_ids, s_eyes, 56)
		var filt: Array = []
		for q: Dictionary in raw:
			if str(q.get("what", "")) == "nothing" and bool(to_sky.call(zid, q["eye"], q["d"])):
				continue
			filt.append(q)
		var got: Array = la.call("gathered", filt)
		var lnames: Array = la.get("names")
		for g: Dictionary in got:
			var k := str(g.get("what", ""))
			var nm: Array = lnames[int(g.get("who", 0))] if int(g.get("who", -1)) >= 0 and int(g.get("who", -1)) < lnames.size() else ["?", "?", false]
			var line := "%s %s(%d) part=%s stuff=%s @ %s from %s" % [zid, k, int(g.get("n", 0)), str(nm[0]), str(nm[1]), str((g.get("p", Vector3.ZERO) as Vector3).snappedf(0.1)), str((g.get("eye", Vector3.ZERO) as Vector3).snappedf(0.1))]
			if k == "nothing": holes.append(line)
			elif k == "back": backs.append(line)
			elif k == "inside": insides.append(line)
		var st_got: Array = la.call("gathered", la.call("stands", all_ids, s_feet))
		for g: Dictionary in st_got:
			var nm2: Array = lnames[int(g.get("who", 0))] if int(g.get("who", -1)) >= 0 and int(g.get("who", -1)) < lnames.size() else ["?", "?", false]
			insides.append("%s through(%d) part=%s @ %s" % [zid, int(g.get("n", 0)), str(nm2[0]), str((g.get("p", Vector3.ZERO) as Vector3).snappedf(0.1))])
	_check("look_audit_holes_zero", holes.is_empty(), "holes=%d %s" % [holes.size(), "; ".join(holes.slice(0, 6))])
	_check("look_audit_backs_zero", backs.is_empty(), "backs=%d %s" % [backs.size(), "; ".join(backs.slice(0, 6))])
	_check("look_audit_insides_zero", insides.is_empty(), "insides=%d %s" % [insides.size(), "; ".join(insides.slice(0, 6))])

	# 4. Live 3-Mode Station Ephemeris + All 19 Gadgets + 3 Cross-Zone Linkages!
	_scene.call("_apply_station_pass_preset", "dark")
	_scene.call("_update_station_ignition", 0.05, true)
	var pk_dark := float(_scene.get("_pass_k"))
	_scene.call("_apply_station_pass_preset", "overhead")
	_scene.call("_update_station_ignition", 0.05, true)
	var pk_sun := float(_scene.get("_pass_k"))
	var sh_sun := bool(_scene.get("_is_shadow"))
	_scene.call("_apply_station_pass_preset", "shadow")
	_scene.call("_update_station_ignition", 0.05, true)
	var pk_shd := float(_scene.get("_pass_k"))
	var sh_shd := bool(_scene.get("_is_shadow"))
	_check("live_station_ephemeris_3_modes",
		pk_dark < 0.05 and pk_sun > 0.90 and (not sh_sun) and pk_shd > 0.90 and sh_shd,
		"dark=%.2f sunlit=%.2f(sh=%s) shadow=%.2f(sh=%s)" % [pk_dark, pk_sun, str(sh_sun), pk_shd, str(sh_shd)])

	_scene.call("action_stave_barometer")
	_scene.call("action_crank_hoist")
	_scene.call("action_butter_tea")
	_scene.call("action_geothermal_vent")
	_scene.call("action_provisions_table")
	for ci in 8:
		_scene.call("action_touch_chorten", ci)
	_scene.call("action_meridian_sundial")
	_scene.call("action_great_prayer_wheel")
	_scene.call("action_tunnel_wheels")
	_scene.call("action_grand_dulcimer")
	_scene.call("action_soundboard_hatch")
	_scene.call("action_station_armillary")
	_scene.call("action_ephemeris_desk")
	_scene.call("action_horizon_alidade")
	_scene.call("action_stringing_bench")
	_scene.call("action_lotus_herbarium")
	_scene.call("action_guest_register")
	_scene.call("action_libation_basin")
	_scene.call("action_release_lotus")
	var fl: Dictionary = _scene.get("flags")
	var sim_n: Node = _scene.get("sim")
	var qf: RefCounted = sim_n.get("quest_flags")
	var all_ok := bool(fl.get("stave_claimed", false)) \
		and bool(fl.get("hoist_cranked", false)) \
		and bool(fl.get("butter_tea_poured", false)) \
		and bool(fl.get("vent_warmed", false)) \
		and bool(fl.get("provisions_traded", false)) \
		and bool(fl.get("touched_chorten", false)) \
		and bool(fl.get("sundial_sighted", false)) \
		and bool(fl.get("great_wheel_spun", false)) \
		and bool(fl.get("tunnel_wheels_spun", false)) \
		and bool(fl.get("dulcimer_struck", false)) \
		and bool(fl.get("soundboard_inspected", false)) \
		and bool(fl.get("armillary_turned", false)) \
		and bool(fl.get("ephemeris_inspected", false)) \
		and bool(fl.get("alidade_aimed", false)) \
		and bool(fl.get("stringing_bench_used", false)) \
		and bool(fl.get("herbarium_opened", false)) \
		and bool(fl.get("guest_register_read", false)) \
		and bool(fl.get("libation_poured", false)) \
		and bool(fl.get("lotus_released", false)) \
		and bool(qf.call("has_flag", "event.abora_rim_witness"))
	_check("all_19_gadgets_and_3_cross_zone_links", all_ok, "flags_count=%d rim_witness=%s" % [fl.size(), str(qf.call("has_flag", "event.abora_rim_witness"))])
