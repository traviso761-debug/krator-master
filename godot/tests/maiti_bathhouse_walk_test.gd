extends SceneTree
## Step 7 & 7b Headless Walk, Flood, Materials, Gadgets & Look Audit for Māiti-Phāuntan Bathhouse!
## Verifies:
##   1. 0 plan faults & 0 missing PBR materials/textures across all 8 zones.
##   2. Human 1.8 m physics floor flood (WalkAudit): all 34 rooms across 8 zones & 7 levels
##      flooded from Lake Erehwon Noble Quay with leaks=0 and every [E] prompt reachable!
##   3. LookAudit across all enclosed zones: holes=0, backs=0, insides=0!
##   4. All 19 interactive physical-verb gadgets + 3 cross-zone linkages fire cleanly!

const Plan := preload("res://maiti_bathhouse/mb_plan.gd")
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
	var ps: PackedScene = load("res://maiti_bathhouse.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nMAITI BATHHOUSE WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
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

	# 2. Human 1.8 m Physics Floor Flood across all 34 rooms & 7 vertical levels!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -41.5 and p.x <= 43.0 and p.z >= -38.0 and p.z <= 43.5 and p.y >= -4.8 and p.y <= 15.0)
	a.call("flood", [Vector3(-16.0, 0.1, 34.0)])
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
	_check("all_34_rooms_flooded", unreached.is_empty(), "%d/%d flooded (missed=%s)" % [rooms.size() - unreached.size(), rooms.size(), str(unreached)])

	# Every [E] prompt reachable from flooded floor
	var bad_prompts: Array[String] = []
	var total_uses := 0
	for zid: String in zones:
		var z: Node3D = zones[zid]
		for u: Dictionary in (z.get("uses") as Array):
			total_uses += 1
			var wp: Vector3 = z.transform * (u["p"] as Vector3)
			var reach := float(u.get("reach", 3.5))
			if int(a.call("near", wp - Vector3(0, 0.9, 0), reach * 1.15, 2.4)) < 0:
				bad_prompts.append("%s:%s@%s" % [zid, str(u.get("id", "?")), str(wp.snappedf(0.1))])
	_check("all_prompts_reachable", total_uses >= 23 and bad_prompts.is_empty(), "%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 3. LookAudit across all 5 enclosed zones (holes=0, backs=0, insides=0!)
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["grand_hammam", "white_lily_annex", "retreat_lobby", "aristocratic_suites", "sulfur_hypocaust"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		# Rays exiting deliberate open exterior portals into sunlit courtyard, quay, open Petition Court, or Dulcimer Loggia
		for s in range(1, 55):
			var qp := eye + d * (float(s) * 0.70)
			if zid_s == "sulfur_hypocaust":
				# Only the Smugglers' Sea-Cave exit arch at z > +25.5, x in [34, 42] opens to Lake Erehwon sky!
				if qp.z > 25.5 and qp.x >= 33.5 and qp.x <= 42.5 and qp.y >= -0.5:
					return true
			else:
				if qp.y < 0.0:
					return false
				# Open outdoor forecourt / quay / Samovar Arbor / open-sided Petition Court colonnade / Dulcimer Loggia
				if qp.z > 8.2 and qp.x >= -12.2 and qp.x <= 34.0:
					return true
				if zid_s == "white_lily_annex" and qp.z > 2.2 and qp.x >= 14.0 and qp.x <= 34.0:
					return true
				if qp.x < -34.2 and qp.z >= -6.0 and qp.z <= 32.0:
					return true
				if qp.y > 7.4 and qp.x >= -34.0 and qp.x <= -12.0 and qp.z >= -8.0 and qp.z <= 24.0:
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

	# 4. Fire ALL 19 physical-verb gadgets & 3 Cross-Zone Linkages!
	_scene.call("action_launch_bell")          # #1 + Cross-Zone Link #2
	_scene.call("action_bridge_ledger")        # #2
	_scene.call("action_lustral_steps")        # #3
	_scene.call("action_fountain_gauge")       # #4
	_scene.call("action_samovar_tea")          # #5
	_scene.call("action_gobek_tasi")           # #6
	_scene.call("action_kurna_taps")           # #7
	_scene.call("action_oil_rub")              # #8
	_scene.call("action_cure_petition")        # #9
	_scene.call("action_herbal_alembic")       # #10
	_scene.call("action_jade_tally_desk")      # #11
	_scene.call("action_silk_wardrobe")        # #12
	_scene.call("action_salsabil_valve")       # #13
	_scene.call("action_harem_lattice")        # #14
	_scene.call("action_dulcimer_mode")        # #15
	_scene.call("action_nard_wager")           # #16
	_scene.call("action_diverter_manifold")    # #17 + Cross-Zone Link #1
	_scene.call("action_underpool_eye")        # #18
	_scene.call("action_contraband_sluice")    # #19 + Cross-Zone Link #3
	var fl: Dictionary = _scene.get("flags")
	var req_keys := [
		"launch_bell_rung", "bridge_ledger_read", "lustral_blessed", "fountain_vented",
		"tea_poured", "gobek_rested", "kurna_mixed", "oil_bought", "petition_read",
		"alembic_distilled", "tally_checked", "wearing_silk_robe", "salsabil_open",
		"lattice_checked", "dulcimer_played", "nard_played", "manifold_turned",
		"found_signet_ring", "contraband_sluice_open", "found_smuggler_tally",
	]
	var missing_fl: Array[String] = []
	for rk: String in req_keys:
		if not bool(fl.get(rk, false)):
			missing_fl.append(rk)
	_check("all_19_gadgets_and_3_cross_zone_links", missing_fl.is_empty(), "verified=%d/20 missing=%s" % [req_keys.size() - missing_fl.size(), str(missing_fl)])
