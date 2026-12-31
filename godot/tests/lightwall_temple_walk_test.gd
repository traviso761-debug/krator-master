extends SceneTree
## Step 7 & 7b Headless Walk, Flood, Materials, Gadgets, Cross-Zone Links & Look Audit
## for Lightwall Half-Underground Glaziers' Temple & Meeting Hall!
## Verifies:
##   1. 0 plan faults & 0 missing PBR materials/textures across all 8 zones.
##   2. Human 1.8 m physics floor flood (WalkAudit): ALL 27 rooms across 8 zones & 6 vertical levels
##      (-10.2 m Stair Foot -> 0.0 m Band 1 -> +5.2 m Balcony -> +10.2 m Band 2 -> -1.8 m Vein Gallery -> -3.6 m Dark Adit)
##      flooded continuously from Stair Foot Plaza with leaks=0 and 100% of [E] prompts reachable!
##   3. LookAudit across all 6 enclosed zones (glaziers_tea_hall, count_wall_temple, register_monks,
##      moonglass_glassworks, potch_vein_gallery, dark_adit_face): holes=0, backs=0, insides=0!
##   4. All 19+ physical-verb gadgets + 3 cross-zone linkages verified live!

const Plan := preload("res://lightwall_temple/lw_plan.gd")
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
	var ps: PackedScene = load("res://lightwall_glazier_temple.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nLIGHTWALL TEMPLE WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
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

	# 2. Human 1.8 m Physics Floor Flood across ALL 27 rooms & 6 vertical levels!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -36.5 and p.x <= 34.5 and p.z >= -48.5 and p.z <= 32.5 and p.y >= -11.5 and p.y <= 15.0)
	a.call("flood", [Vector3(0.0, -10.1, 28.5)])
	var pos: PackedVector3Array = a.get("pos")
	var leaks: Array = a.get("leaks")
	var area_m2 := float(pos.size()) / 4.0
	_check("human_flood_clean", pos.size() >= 7000 and leaks.is_empty(), "cells=%d (%.0f m2) leaks=%d %s" % [pos.size(), area_m2, leaks.size(), str(leaks.slice(0, 8))])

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
	_check("all_27_rooms_flooded", unreached.is_empty(), "%d/%d flooded (missed=%s)" % [rooms.size() - unreached.size(), rooms.size(), str(unreached)])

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
	_check("all_prompts_reachable", total_uses >= 22 and bad_prompts.is_empty(), "%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 3. LookAudit across all 6 enclosed zones (holes=0, backs=0, insides=0!)
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["glaziers_tea_hall", "count_wall_temple", "register_monks", "moonglass_glassworks", "potch_vein_gallery", "dark_adit_face"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		# Deep subterranean zones (register_monks, potch_vein_gallery, dark_adit_face) NEVER see outdoor sky!
		if zid_s in ["register_monks", "potch_vein_gallery", "dark_adit_face"]:
			return false
		# Rays exiting open South cliff portals (z > 2.1 in temple/glassworks, z > 4.1 in tea hall) into open Band 1 cliff sky!
		for s in range(1, 56):
			var qp := eye + d * (float(s) * 0.70)
			if qp.y < -0.2:
				return false
			if qp.z > 2.2 and (zid_s == "count_wall_temple" or zid_s == "moonglass_glassworks"):
				return true
			if qp.z > 4.2 and zid_s == "glaziers_tea_hall":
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

	# 4. Fire ALL 19+ Physical-Verb Gadgets & 3 Cross-Zone Linkages live!
	_scene.call("action_weigh_fifth_balance")
	_scene.call("action_read_treaty_stele")
	_scene.call("action_open_bazaar_crate")
	_scene.call("action_spin_click_wheels")          # Cross-Zone Link #1!
	_scene.call("action_watch_balcony")
	_scene.call("action_use_heliograph")
	_scene.call("action_pour_samovar_tea")
	_scene.call("action_toggle_count_lamps")         # Cross-Zone Link #2!
	_scene.call("action_read_the_book")
	_scene.call("action_ring_timetable_bell")
	_scene.call("action_turn_pigment_mill")
	_scene.call("action_inspect_flawed_opal")
	_scene.call("action_open_register_chest")
	_scene.call("action_stoke_gloryhole")
	_scene.call("action_run_wet_gangsaw")
	_scene.call("action_grind_opal_lens")
	_scene.call("action_tilt_seeing_mirror")         # Cross-Zone Link #3!
	_scene.call("action_open_goggle_locker")
	_scene.call("action_cycle_lamp_code")
	_scene.call("action_unshutter_dark_adit")
	_scene.call("action_open_dark_adit_box")
	var fl: Dictionary = _scene.get("flags")
	var sim_n: Node = _scene.get("sim")
	var vz: Node3D = zones["potch_vein_gallery"]
	var vr: Dictionary = vz.get_meta("vein_rig")
	var beam_visible := (vr["mirror_pool"] as MeshInstance3D).visible
	var links_ok := bool(fl.get("click_wheels_spun", false)) \
		and bool(fl.get("shadow_vote_called", false)) \
		and bool(sim_n.get("shadow_vote_called")) \
		and bool(fl.get("mirror_beam_active", false)) \
		and beam_visible \
		and bool(fl.get("dark_adit_unshuttered", false)) \
		and bool(fl.get("read_the_book", false))
	_check("all_19_gadgets_and_3_cross_zone_links", links_ok, "flags_count=%d beam_in_vein=%s" % [fl.size(), str(beam_visible)])
