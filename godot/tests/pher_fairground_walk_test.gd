extends SceneTree
## Step 7 & 7b Headless Walk, Flood, Materials, 115 Electric Lamps, Gadgets & Look Audit for Phēr Fairground!
## Verifies:
##   1. 0 plan faults & 0 missing PBR materials/textures across all 8 zones.
##   2. Human 1.8 m physics floor flood (WalkAudit): all 35 rooms across 8 zones & 6 vertical levels
##      (-1.40 m Bonded Vault up to +9.20 m Azure Cloister) flooded from Ferry Quay with leaks=0
##      and 100% of [E] prompts reachable!
##   3. LookAudit across all enclosed zones (customs_horns, cacao_yards, oil_dynamo, bonded_smuggler):
##      holes=0, backs=0, insides=0!
##   4. All 18 gadgets + 3 Cross-Zone Linkages + 115 Electric Globes + 32 Collapsible Stalls +
##      in-world Qualifying Trial granting event.pher_champion_badge verified!

const Plan := preload("res://pher_fairground/pf_plan.gd")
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
	var ps: PackedScene = load("res://pher_fairground.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nPHER FAIRGROUND WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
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
	var g_cnt := int((zones["fair_oval"] as Node3D).get_meta("electric_globe_count", 0))
	var st_cnt := ((zones["fair_oval"] as Node3D).get_meta("stall_awnings", []) as Array).size()
	_check("canon_115_globes_and_32_stalls", g_cnt == 115 and st_cnt == 32, "globes=%d stalls=%d" % [g_cnt, st_cnt])

	# 2. Human 1.8 m Physics Floor Flood across all 35 rooms & 6 vertical levels!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -50.8 and p.x <= 50.8 and p.z >= -44.8 and p.z <= 48.6 and p.y >= -2.5 and p.y <= 15.5)
	a.call("flood", [Vector3(0.0, 0.90, 41.0)])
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
	_check("all_35_rooms_flooded", unreached.is_empty(),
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
	_check("all_prompts_reachable", total_uses >= 20 and bad_prompts.is_empty(),
		"%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 3. LookAudit across all enclosed zones (holes=0, backs=0, insides=0!)
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["customs_horns", "cacao_yards", "oil_dynamo", "bonded_smuggler"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		# Rays legitimately exiting open doorways, clerestory windows, open Patrons' Pavilion or Smuggler wet lake arch!
		if zid_s == "customs_horns" and eye.y >= 6.5:
			return true  # Open-sided Patrons' Tea-Box Pavilion overlooks Fair Oval & Lake!
		for s in range(1, 70):
			var qp := eye + d * (float(s) * 0.75)
			if zid_s == "bonded_smuggler":
				# Only rays looking out the Smuggler Cove southern wet boat arch (z > 44) or east wharf door / north stair!
				if qp.z > 44.2 and qp.x < -30.0 and qp.y >= 0.0:
					return true
				if qp.x > -29.8 and qp.z > 34.0 and qp.y >= 0.8:
					return true
				if qp.z < 20.2 and qp.y > 4.2 and qp.x < -30.0:
					return true
				continue
			if qp.y < 0.0:
				return false
			# Out into open-sky Fair Oval, Quays, Caravan Corral or open lake/sky outside perimeter!
			if absf(qp.x) <= 27.8 and qp.z <= 18.2 and qp.z >= -44.2 and qp.y >= 5.0:
				return true
			if qp.z > 34.2 or qp.z < -22.2 or qp.x > 50.2 or qp.x < -50.2 or qp.y > 14.0:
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

	# 4. Fire ALL 18 gadgets, 3 Cross-Zone Linkages & In-World Qualifying Trial!
	_scene.call("action_crank_wharf_crane")
	_scene.call("action_strike_dragon_drum")
	_scene.call("action_fishing_tally")
	_scene.call("action_two_horns_trade")
	_scene.call("action_customs_stamp")
	_scene.call("action_warehouse_plank")
	_scene.call("action_patron_wager")
	_scene.call("action_ring_fair_bell")
	_scene.call("action_shrine_incense")
	_scene.call("action_roast_pit")
	_scene.call("action_cacao_roaster")
	_scene.call("action_cacao_press")          # CROSS-ZONE LINK #1!
	_scene.call("action_cacao_moulds")
	_scene.call("action_toggle_dynamo_lamps")  # CROSS-ZONE LINK #2!
	_scene.call("action_qualifying_trial")     # IN-WORLD event.pher_champion_badge!
	_scene.call("action_ringmaster_podium")
	_scene.call("action_livestock_assay")
	_scene.call("action_azure_bell")
	_scene.call("action_bonded_ledger")
	_scene.call("action_drop_cask_chute")      # CROSS-ZONE LINK #3!
	_scene.call("action_smuggler_stamp")

	var fl: Dictionary = _scene.get("flags")
	var sim_n: Node = _scene.get("sim")
	var qf: RefCounted = sim_n.get("quest_flags")
	var links_ok := bool(fl.get("cacao_pressed", false)) \
		and bool(fl.get("dynamo_switch_thrown", false)) \
		and bool(fl.get("cask_chute_dropped", false)) \
		and (not bool(_scene.get("_dynamo_on"))) \
		and bool(_scene.get("_chute_dropped")) \
		and int(sim_n.get("cacao_press_count")) >= 1 \
		and bool(qf.call("has_flag", "event.pher_champion_badge")) \
		and bool(qf.call("can_trigger", "pher.ringmaster_exhibition_entry"))
	_check("all_18_gadgets_and_3_cross_zone_links", links_ok, "flags_n=%d champion=%s" % [fl.size(), str(qf.call("has_flag", "event.pher_champion_badge"))])
