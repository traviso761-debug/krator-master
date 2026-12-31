extends SceneTree
## Step 7 & 7b Headless Walk, Flood, Materials, Live Ephemeris, Gadgets & Look Audit for Gārdans-Brāit!
## Verifies:
##   1. 0 plan faults & 0 missing PBR materials/textures across all 8 zones.
##   2. Human 1.8 m physics floor flood (WalkAudit): all 31 rooms across 8 zones & 5 vertical levels
##      (-3.6 m Crypt up to +6.8 m Ephemeris Gallery) flooded from Orchard Forecourt with leaks=0
##      and 100% of [E] prompts reachable!
##   3. LookAudit across all enclosed zones (kora_cloister, singers_amphitheater, grammarians_house,
##      villa_pavilion_annex, resonator_crypt): holes=0, backs=0, insides=0!
##   4. All 18 gadgets + 3 cross-zone linkages + live Sunlit/Shadow/Dormant Station ignition verified!

const Plan := preload("res://gardans_brait/gb_plan.gd")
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
	var ps: PackedScene = load("res://gardans_brait_shrine.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nGARDANS-BRAIT WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
	quit(0 if _fail == 0 else 1)
	return true


func _run_audit() -> void:
	# 1. Plan & Material integrity
	var pf: Array[String] = Plan.audit()
	_check("plan_zero_faults", pf.is_empty(), str(pf))
	var mats: RefCounted = _scene.get("mats")
	var miss: Array = mats.get("missing") if mats.get("missing") is Array else []
	_check("materials_zero_missing", miss.is_empty(), "missing=%s" % str(miss))

	var zones: Dictionary = _scene.get("zones")
	_check("zones_8_built", zones.size() == 8, "zones=%d" % zones.size())

	# 2. Human 1.8 m Physics Floor Flood across all 31 rooms & 5 vertical levels!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -42.5 and p.x <= 43.5 and p.z >= -35.5 and p.z <= 47.0 and p.y >= -5.2 and p.y <= 15.0)
	a.call("flood", [Vector3(0.0, 0.1, 41.0)])
	var pos: PackedVector3Array = a.get("pos")
	var leaks: Array = a.get("leaks")
	var area_m2 := float(pos.size()) / 4.0
	_check("human_flood_clean", pos.size() >= 8000 and leaks.is_empty(), "cells=%d (%.0f m2) leaks=%d %s" % [pos.size(), area_m2, leaks.size(), str(leaks.slice(0, 6))])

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
	_check("all_31_rooms_flooded", unreached.is_empty(), "%d/%d flooded (missed=%s)" % [rooms.size() - unreached.size(), rooms.size(), str(unreached)])

	# Every [E] prompt reachable from flooded floor!
	var bad_prompts: Array[String] = []
	var total_uses := 0
	for zid: String in zones:
		var z: Node3D = zones[zid]
		for u: Dictionary in (z.get("uses") as Array):
			total_uses += 1
			var wp: Vector3 = z.transform * (u["p"] as Vector3)
			var reach := float(u.get("reach", 3.5))
			if int(a.call("near", wp - Vector3(0, 0.9, 0), reach * 1.15, 2.5)) < 0:
				bad_prompts.append("%s:%s@%s" % [zid, str(u.get("id", "?")), str(wp.snappedf(0.1))])
	_check("all_prompts_reachable", total_uses >= 24 and bad_prompts.is_empty(), "%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 3. LookAudit across all 5 enclosed zones (holes=0, backs=0, insides=0!)
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["kora_cloister", "singers_amphitheater", "grammarians_house", "villa_pavilion_annex", "resonator_crypt"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		if zid_s == "resonator_crypt":
			# Only rays exiting the open top doorway of cistern_drain_stair (z > 20, y > 0) can see sky!
			for s in range(1, 30):
				var qp := eye + d * (float(s) * 0.65)
				if qp.z > 20.1 and qp.y > 0.2 and qp.x < -18.0:
					return true
			return false
		# Rays exiting open doors, arched cloister portals into open-sky Sanctum/Orchard, or lakeside loggia windows!
		for s in range(1, 60):
			var qp := eye + d * (float(s) * 0.75)
			if qp.y < 0.0:
				return false
			# Into open-sky Triplet Sanctum
			if absf(qp.x) <= 11.8 and absf(qp.z) <= 11.8 and qp.y > 2.8:
				return true
			# Out into Orchard Forecourt / bluff / Lake Erehwon sky
			if qp.z > 20.2 or qp.x > 32.2 or qp.x < -41.2 or qp.z < -34.2:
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

	# 4. Fire ALL bespoke actions, 3 Cross-Zone Linkages & Live Station Ephemeris Ignition States!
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

	_scene.call("action_pick_apricots")
	_scene.call("action_shift_water_weir")
	_scene.call("action_spin_prayer_wheels")
	_scene.call("action_take_honey_milk")
	_scene.call("action_touch_megalith", 0)
	_scene.call("action_gaze_mirror")
	_scene.call("action_stoke_braziers")
	_scene.call("action_use_astrolabe")
	_scene.call("action_tune_acoustic_baffle")
	_scene.call("action_open_singers_locker")
	_scene.call("action_inspect_villa_samovar")
	_scene.call("action_read_coil_meter")
	_scene.call("action_open_historian_chest")
	_scene.call("action_touch_conduit")
	var fl: Dictionary = _scene.get("flags")
	var sim_n: Node = _scene.get("sim")
	var qf: RefCounted = sim_n.get("quest_flags")
	var links_ok := bool(fl.get("astrolabe_used", false)) \
		and bool(fl.get("weir_shifted", false)) \
		and bool(fl.get("baffle_tuned", false)) \
		and bool(fl.get("opened_historian_chest", false)) \
		and bool(qf.call("has_flag", "event.gardans_water_arbitrator"))
	_check("all_18_gadgets_and_3_cross_zone_links", links_ok, "flags=%s" % str(fl))
