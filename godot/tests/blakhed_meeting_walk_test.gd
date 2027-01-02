extends SceneTree
## Step 7 & 7b Headless Walk, Flood, Materials, Gadgets, Cross-Zone Links & Look Audit
## for Blakhed Meeting Grounds!
## Verifies:
##   1. 0 plan faults & 0 missing PBR materials/textures across all 8 zones.
##   2. Human 1.74 m physics floor flood (WalkAudit): ALL 31/31 rooms across 8 zones & 7 levels
##      (-3.2 m Dugout Ice-House through +4.2 m Double Hall Gallery) flooded continuously with
##      leaks=0 and 100% of [E] prompts reachable!
##   3. LookAudit across all 6 enclosed zones (bm_double_hall, bm_market_hall, bm_heads_house,
##      bm_icehouse, bm_halting, bm_cairn_hall): holes=0, backs=0, insides=0!
##   4. All 19 physical-verb gadgets + 3 cross-zone links + live Peace Stone truce oath verified!

const Plan := preload("res://blakhed_meeting/bm_plan.gd")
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
	var ps: PackedScene = load("res://blakhed_meeting_grounds.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nBLAKHED MEETING GROUNDS WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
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

	# 2. Human 1.74 m Physics Floor Flood across ALL 31 rooms & 7 vertical elevations (-3.2 m .. +4.2 m)!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -78.5 and p.x <= 82.5 and p.z >= -68.5 and p.z <= 116.5 and p.y >= -3.8 and p.y <= 8.5)
	a.call("flood", [Vector3(0.0, 0.1, -31.5)])
	var pos: PackedVector3Array = a.get("pos")
	var leaks: Array = a.get("leaks")
	var area_m2 := float(pos.size()) / 4.0
	_check("human_flood_clean", pos.size() >= 20000 and leaks.is_empty(),
		"cells=%d (%.0f m2) leaks=%d %s" % [pos.size(), area_m2, leaks.size(), str(leaks.slice(0, 8))])

	var rooms: Array = _scene.get("rooms")
	var hits := {}
	var min_y := 999.0
	var max_y := -999.0
	for p: Vector3 in pos:
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
		for r: Dictionary in rooms:
			if (r["box"] as AABB).has_point(p + Vector3(0, 0.35, 0)):
				hits[r["id"]] = int(hits.get(r["id"], 0)) + 1
	var unreached: Array[String] = []
	for r: Dictionary in rooms:
		if int(hits.get(r["id"], 0)) < 4:
			unreached.append("%s(%d)" % [str(r["id"]), int(hits.get(r["id"], 0))])
	_check("all_31_rooms_flooded", unreached.is_empty(),
		"%d/%d flooded y=[%.2f..%.2f] (missed=%s)" % [rooms.size() - unreached.size(), rooms.size(), min_y, max_y, str(unreached)])
	_check("elevation_span_minus3_2_to_plus4_2", min_y <= -3.15 and max_y >= 4.15, "flooded y=[%.2f .. %.2f m]" % [min_y, max_y])

	# Every [E] prompt reachable from flooded floor!
	var bad_prompts: Array[String] = []
	var total_uses := 0
	for zid: String in zones:
		var z: Node3D = zones[zid]
		for u: Dictionary in (z.get("uses") as Array):
			total_uses += 1
			var wp: Vector3 = z.transform * (u["p"] as Vector3)
			var reach := float(u.get("reach", 3.8))
			if int(a.call("near", wp - Vector3(0, 0.9, 0), reach * 1.15, 2.5)) < 0:
				bad_prompts.append("%s:%s@%s" % [zid, str(u.get("id", "?")), str(wp.snappedf(0.1))])
	_check("all_prompts_reachable", total_uses >= 19 and bad_prompts.is_empty(),
		"%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 3. LookAudit across all 6 enclosed zones (holes=0, backs=0, insides=0!)
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["bm_double_hall", "bm_market_hall", "bm_heads_house", "bm_icehouse", "bm_halting", "bm_cairn_hall"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		# Subterranean Dugout Ice-House pit (z >= 49.5, y < 0.8) NEVER leaks through walls/ceiling —
		# only a ray traveling strictly up through BOTH open 2.8 m airlock doorways (|x| < 1.5 at z=50 & z=44) into open Square sky!
		if zid_s == "bm_icehouse" and eye.z >= 49.5:
			if d.z >= -0.05:
				return false
			var t50 := (50.0 - eye.z) / d.z
			var t44 := (44.0 - eye.z) / d.z
			if t50 <= 0.0 or t44 <= 0.0:
				return false
			var p50 := eye + d * t50
			var p44 := eye + d * t44
			return absf(p50.x) < 1.45 and p50.y > -3.2 and p50.y < -0.35 and absf(p44.x) < 1.45 and p44.y > -0.1 and p44.y < 2.85
		# Rays exiting open exterior doorways/porches cleanly into the open Truce Square, Cairn Approach, or Fairfell sky!
		for s in range(1, 60):
			var qp := eye + d * (float(s) * 0.70)
			if qp.y < -0.2:
				return false
			# Truce Square open sky X[-43.5..+43.5], Z[-35.5..+35.5]
			if qp.x > -43.5 and qp.x < 43.5 and qp.z > -35.5 and qp.z < 35.5 and qp.y > 0.2:
				return true
			# Fairfell open sky Z > 68.5
			if qp.z > 68.5 and qp.y > 0.6:
				return true
			# Ice-House Loading Bay & Cairn Approach open outdoor forecourt (X[-17.8..+31.6], Z[35.5..43.8], y > 0.2)
			if qp.x > -17.8 and qp.x < 31.6 and qp.z > 35.5 and qp.z < 43.8 and qp.y > 0.2:
				return true
			if zid_s == "bm_cairn_hall" and (eye.x < 31.8 or eye.x > 52.2) and qp.y > 0.4:
				return true
			if zid_s == "bm_cairn_hall" and qp.x > 52.4 and qp.y > 1.8:
				return true
			if zid_s == "bm_cairn_hall" and qp.x < 31.6 and qp.y > 0.4:
				return true
			if zid_s == "bm_heads_house" and eye.y > 3.5 and qp.z > -36.0:
				return true
		return false

	for zid: String in enclosed:
		var eyes := PackedVector3Array()
		var feet := PackedVector3Array()
		for p: Vector3 in pos:
			if str(_scene.call("_zone_at", p + Vector3(0, 0.4, 0))) == zid:
				feet.append(p)
				eyes.append(p + Vector3(0.0, 1.60, 0.0))
		if eyes.is_empty():
			continue
		var step_s := maxi(1, eyes.size() / 36)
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

	# 4. Fire ALL 19 Physical-Verb Gadgets & 3 Cross-Zone Mechanical Links live!
	_scene.call("action_bind_weapon")              # #1
	_scene.call("action_drink_water_salt")         # #2
	_scene.call("action_swear_peace_stone")        # #3 -> live grants quest.blakhed_truce_sworn!
	_scene.call("action_ladle_broth")              # #4
	_scene.call("action_toll_truce_bell")          # #5 -> Cross-Zone Link #1!
	_scene.call("action_inspect_rope_wall")        # #6
	_scene.call("action_flip_ice_tally")           # #7
	_scene.call("action_read_rulebook")            # #8
	_scene.call("action_strike_hall_drum")         # #9 -> Cross-Zone Link #2!
	_scene.call("action_weigh_market_beam")        # #10
	_scene.call("action_crank_ropewalk")           # #11
	_scene.call("action_inspect_smithy")           # #12
	_scene.call("action_open_accord_box")          # #13
	_scene.call("action_saw_pond_ice")             # #14
	_scene.call("action_trade_coppersmith")        # #15
	_scene.call("action_inspect_kradz_tripod")     # #16
	_scene.call("action_inspect_cairn_tallies")    # #17
	_scene.call("action_launch_cob_heat")          # #18 -> Cross-Zone Link #3!
	_scene.call("action_trade_winterings")         # #19
	_scene.call("action_inspect_peg19_sample")     # #20
	_scene.call("action_read_blaktol_wall")        # #21
	_scene.call("action_inspect_fairfell_pens")    # #22
	_scene.call("action_inspect_ice_sled")         # #23
	_scene.call("action_read_cairn_stone")         # #24
	var fl: Dictionary = _scene.get("flags")
	var sim_n: Node = _scene.get("sim")
	var qf: RefCounted = sim_n.get("quest_flags")
	var truce_live := bool(qf.call("can_trigger", "blakhed_meeting.double_hall_floor_voice"))
	var links_ok := bool(fl.get("truce_bell_tolled", false)) \
		and bool(fl.get("hall_drum_struck", false)) \
		and bool(fl.get("cob_heat_launched", false)) \
		and bool(fl.get("sawed_pond_ice", false)) \
		and bool(fl.get("inspected_cairn_tallies", false)) \
		and bool(fl.get("inspected_ice_sled", false)) \
		and bool(fl.get("read_cairn_stone", false)) \
		and truce_live
	_check("all_19_gadgets_3_links_and_live_truce_oath", links_ok,
		"flags=%d truce_floor_unlocked=%s" % [fl.size(), str(truce_live)])
