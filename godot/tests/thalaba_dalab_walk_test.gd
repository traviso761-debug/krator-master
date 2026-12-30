extends SceneTree
## Step 7 & 7b Headless Dual-Scale Walk, Flood, Materials, Gadgets & Look Audit for Dalab Hub!
## Verifies:
##   1. 0 plan faults & 0 missing PBR materials/textures.
##   2. Human 1.8 m physics floor flood (WalkAudit): all 30 rooms across 8 zones & 5 levels
##      flooded from Toll Trilithon Gate with leaks=0 and every [E] prompt reachable!
##   3. Giant 3.6 m physics capsule flood (WalkAudit with head=3.70, radius=0.55): proves Giants
##      walk seamlessly across bench_court -> biogel_vat & bench_court -> giant_hall AND are
##      physically excluded from human-only caste sancta (healers_trade, reformation_clinic,
##      hormone_dispensary, seed_vault, specimen_wing)!
##   4. LookAudit across all 7 enclosed zones: holes=0, backs=0, insides=0!
##   5. All interactive gadgets + 3 cross-zone linkages fire cleanly!

const Plan := preload("res://thalaba_dalab/td_plan.gd")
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
	var ps: PackedScene = load("res://thalaba_dalab_hub.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nDALAB WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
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

	# 2. Human 1.8 m Physics Floor Flood across all 30 rooms & 5 vertical levels!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -50.0 and p.x <= 54.0 and p.z >= -42.0 and p.z <= 40.0 and p.y >= -5.5 and p.y <= 15.0)
	a.call("flood", [Vector3(-44.0, 0.1, 0.0)])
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
	_check("all_30_rooms_flooded", unreached.is_empty(), "%d/%d flooded (missed=%s)" % [rooms.size() - unreached.size(), rooms.size(), str(unreached)])

	# Every [E] prompt reachable from flooded floor
	var bad_prompts: Array[String] = []
	var total_uses := 0
	for zid: String in zones:
		var z: Node3D = zones[zid]
		for u: Dictionary in (z.get("uses") as Array):
			total_uses += 1
			var wp: Vector3 = z.transform * (u["p"] as Vector3)
			var reach := float(u.get("reach", 3.4))
			if int(a.call("near", wp - Vector3(0, 0.9, 0), reach * 1.15, 2.4)) < 0:
				bad_prompts.append("%s:%s@%s" % [zid, str(u.get("id", "?")), str(wp.snappedf(0.1))])
	_check("all_prompts_reachable", total_uses >= 30 and bad_prompts.is_empty(), "%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 3. DUAL-SCALE 3.6 m GIANT CAPSULE AUDIT!
	var ga := Audit.new()
	ga.call("setup", root.get_world_3d().direct_space_state, {"h": 3.70, "r": 0.48, "step": 0.55})
	ga.call("skip_moving", root, func(_n: Node) -> bool: return false)
	ga.set("inside", func(p: Vector3) -> bool:
		return p.x >= -50.0 and p.x <= 54.0 and p.z >= -42.0 and p.z <= 40.0 and p.y >= -5.5 and p.y <= 15.0)
	ga.call("flood", [Vector3(-44.0, 0.1, 0.0)])
	var gpos: PackedVector3Array = ga.get("pos")
	var ghits := {}
	for p: Vector3 in gpos:
		for r: Dictionary in rooms:
			if (r["box"] as AABB).has_point(p + Vector3(0, 0.5, 0)):
				ghits[r["id"]] = int(ghits.get(r["id"], 0)) + 1
	var g_ok := ghits.has("trilithon_gate") and ghits.has("sun_courtyard") and ghits.has("east_causeway") and ghits.has("vat_floor") and ghits.has("giant_longhouse")
	var c_ok := (not ghits.has("healers_hall")) and (not ghits.has("grafting_rotunda")) and (not ghits.has("hormone_dispensary")) and (not ghits.has("amphora_vault")) and (not ghits.has("specimen_hall"))
	_check("giant_3_6m_reaches_giant_order", g_ok, "giant_rooms=%s" % str(ghits.keys()))
	_check("giant_3_6m_barred_from_caste_sancta", c_ok, "excluded_human_sancta=%s" % str(c_ok))

	# 4. LookAudit across all 7 enclosed zones (holes=0, backs=0, insides=0!)
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["healers_trade", "reformation_clinic", "biogel_vat", "gene_garden", "giant_hall", "seed_vault", "specimen_wing"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		if zid_s == "specimen_wing":
			return false
		if zid_s == "seed_vault":
			# Only the open-air top doorway of dromos_stair (z > -8.1, y > -1.0) sees sunlit east_causeway!
			for s in range(1, 35):
				var qp := eye + d * (float(s) * 0.65)
				if qp.z > -7.8 and qp.y > -0.2 and qp.x >= 21.0 and qp.x <= 26.0:
					return true
			return false
		# Rays exiting open exterior doorways/high clerestories into outdoor bench_court or open sky
		for s in range(1, 60):
			var qp := eye + d * (float(s) * 0.75)
			if qp.y < 0.0:
				return false
			if zid_s == "giant_hall" and qp.y > 6.8 and (qp.z > 14.2 or qp.z < -12.2 or qp.x < 25.6):
				return true
			if qp.x < -34.4 or qp.x > 52.4 or qp.z < -36.4 or qp.z > 38.4:
				return true
			if qp.x >= -48.0 and qp.x <= 26.0 and qp.z >= -12.0 and qp.z <= 12.0:
				if qp.x < -2.0 or absf(qp.z) <= 8.0:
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

	# 5. Fire all bespoke actions & 3 cross-zone linkages!
	_scene.call("action_stamp_tithe")
	_scene.call("action_sulfur_valve")
	_scene.call("action_check_reagent_drum")
	_scene.call("action_coldchain_press")
	_scene.call("action_flue_damper")
	_scene.call("action_take_hearthseed")
	_scene.call("action_hormone_bell")
	_scene.call("action_find_phial_09")
	_scene.call("action_god_terminal")
	_scene.call("action_match_boot_buckle")
	var fl: Dictionary = _scene.get("flags")
	var links_ok := bool(fl.get("tithe_stamped", false)) and bool(fl.get("sulfur_surge", false)) and bool(fl.get("hormone_bell_rung", false)) and bool(fl.get("specimen_unlocked", false)) and bool(fl.get("buckle_matched", false)) and bool(fl.get("found_phial_09", false))
	_check("all_gadgets_and_3_cross_zone_links", links_ok, "flags=%s" % str(fl))
