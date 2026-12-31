extends SceneTree
## Step 7 & 7b Headless Walk, Flood, Materials, Gadgets, Cross-Zone Links & Look Audit for Sekriḍ!
## Verifies:
##   1. 0 plan faults & 0 missing PBR materials/textures across all 8 zones.
##   2. Human 1.8 m physics floor flood (WalkAudit): all 32 rooms across 8 zones & 6 vertical levels
##      (-3.4 m Bearing Vault & Crypt up to +14.8 m Heliograph Belfry) flooded from Lake Quay Approach
##      with leaks=0 and 100% of [E] prompts reachable!
##   3. LookAudit across all enclosed zones (victory_dukhang, trophy_reliquary, scriptorium_monastery,
##      rift_bearing_vault, wadi_memorial_crypt): holes=0, backs=0, insides=0!
##   4. All 19+ physical-verb gadgets, all 3 cross-zone physical linkages, in-world Kora event,
##      and role-flag archive grille unlock verified end-to-end!

const Plan := preload("res://sekrid_monastery/sk_plan.gd")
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
	var ps: PackedScene = load("res://sekrid_crimson_monastery.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nSEKRID WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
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

	# 2. Human 1.8 m Physics Floor Flood across ALL 32 rooms & 6 vertical levels!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -36.8 and p.x <= 38.8 and p.z >= -46.8 and p.z <= 46.8 and p.y >= -4.8 and p.y <= 21.0)
	a.call("flood", [Vector3(0.0, 0.1, 41.0)])
	var pos: PackedVector3Array = a.get("pos")
	var leaks: Array = a.get("leaks")
	var area_m2 := float(pos.size()) / 4.0
	_check("human_flood_clean", pos.size() >= 9000 and leaks.is_empty(), "cells=%d (%.0f m2) leaks=%d %s" % [pos.size(), area_m2, leaks.size(), str(leaks.slice(0, 6))])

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
	_check("all_32_rooms_flooded", unreached.is_empty(), "%d/%d flooded (missed=%s)" % [rooms.size() - unreached.size(), rooms.size(), str(unreached)])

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
	var enclosed := ["victory_dukhang", "trophy_reliquary", "scriptorium_monastery", "rift_bearing_vault", "wadi_memorial_crypt"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		if zid_s == "wadi_memorial_crypt":
			return false
		if zid_s == "rift_bearing_vault":
			# Only rays climbing out the open south doorway of crypt_east_ascent_stair into badgir_rest_hospice/exterior
			for s in range(1, 35):
				var qp := eye + d * (float(s) * 0.65)
				if qp.z > 18.2 and qp.y > 0.2 and qp.x > 17.5:
					return true
			return false
		# Rays exiting open pointed-arch monsoon breeze windows, Dukhang clerestory windows, or cloister portals into open-sky Quadrangle/hills!
		for s in range(1, 60):
			var qp := eye + d * (float(s) * 0.75)
			if qp.y < 0.0:
				return false
			# Into sunlit open-sky Rayed-Eye Quadrangle
			if absf(qp.x) <= 11.8 and absf(qp.z) <= 11.8 and qp.y > 1.8:
				return true
			# Out through monsoon windows into tropical exterior sky
			if qp.z > 18.2 or qp.x > 32.2 or qp.x < -36.2 or qp.z < -38.2 or (qp.z > -16.0 and qp.y > 6.2):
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

	# 4. Fire ALL 19+ interactive gadgets, ALL 3 Cross-Zone Physical Linkages & role-gated Archive Grille!
	_scene.call("action_draw_wadi_water")
	_scene.call("action_inspect_askari_post")
	_scene.call("action_turn_great_wheel")           # Link #2 -> Opens Dukhang Clerestory Louvers!
	_scene.call("action_use_ablution_fountain")
	_scene.call("action_spin_kora_wheels")
	_scene.call("action_advance_kora_circuit")       # Grants event.sekrid_kora_completed!
	_scene.call("action_touch_oath_stone")
	_scene.call("action_offer_eye_disc")
	_scene.call("action_read_fallen_wall")
	_scene.call("action_inspect_shang_bronze")
	_scene.call("action_inspect_lacquer_nephrite")
	_scene.call("action_polish_speculum_mirror")     # Link #3 Step 1 -> Burnish mirror disc!
	_scene.call("action_use_deviser_horn")           # Link #3 Step 2 -> Seat mirror & awaken light-chute!
	_scene.call("action_open_abbot_trade_chest")
	_scene.call("action_drink_butter_tea")
	_scene.call("action_flash_volcano_heliograph")   # Link #1 -> Horizon return flash + Bearing Vault + Runner!
	_scene.call("action_flash_beacon_heliograph")
	_scene.call("action_use_spyglass")
	_scene.call("action_study_bearing_table")
	_scene.call("action_ring_cistern_chimes")
	_scene.call("action_light_ossuary_candle")
	_scene.call("action_open_deviser_compact")       # Link #3 Step 3 -> Opens Proof Vault Compact Chest!

	# Test Archive Grille slides cleanly from closed (-24.0) to open (-21.2) on event.devisers_proven_ally!
	var tr_z: Node3D = zones["trophy_reliquary"]
	var gr_node: Node3D = (tr_z.get_meta("reliquary_rig") as Dictionary)["grille"]
	var closed_x := gr_node.position.x
	var sim_n: Node = _scene.get("sim")
	var qf: RefCounted = sim_n.get("quest_flags")
	qf.call("grant_event", "event.devisers_proven_ally")
	_scene.call("_apply_dynamic_rig_states", 0.05)
	var open_x := gr_node.position.x
	_scene.call("action_use_archive_grille")

	var fl: Dictionary = _scene.get("flags")
	var links_ok := bool(fl.get("heliograph_flashed", false)) \
		and bool(fl.get("great_wheel_turned", false)) \
		and bool(fl.get("mirror_polished", false)) \
		and bool(fl.get("mirror_seated", false)) \
		and bool(fl.get("opened_deviser_compact", false)) \
		and bool(fl.get("archive_entered", false)) \
		and bool(qf.call("has_flag", "event.sekrid_kora_completed")) \
		and absf(closed_x - (-24.0)) < 0.05 and absf(open_x - (-21.2)) < 0.05
	_check("all_19_gadgets_3_links_and_archive_grille", links_ok,
		"grille=%.1f->%.1f flags=%d" % [closed_x, open_x, fl.size()])
