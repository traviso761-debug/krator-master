extends SceneTree
## Step 7 & 7b Headless Walk, Flood, Materials, Gadgets, Cross-Zone Links & Look Audit
## for The Gihon Forbidden City, Imperial Mint & Heir's Palace (`gihon_mint_walk_test.gd`).
## Verifies:
##   1. 0 plan faults, 0 missing PBR materials, all 8 zones built
##   2. Physics Floor Flood (WalkAudit): ALL 32 rooms across 8 zones & 6 vertical levels
##      (-4.2 m Vault to +7.6 m Sky-Bridge & Rampart Walk!) flooded from North Drawbridge with leaks=0!
##   3. Every single [E] prompt reachable from flooded floor!
##   4. LookAudit across all enclosed zones: holes=0, backs=0, insides=0!
##   5. All interactive gadgets, 3+ cross-zone links, AND in-world grant of `event.gihon_mint_seal_verified` PASS!

const Plan := preload("res://gihon_mint/gm_plan.gd")
const Audit := preload("res://krator/walk_audit.gd")
const Look := preload("res://krator/look_audit.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")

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
	var ps: PackedScene = load("res://gihon_forbidden_mint.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nGIHON MINT WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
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

	# 2. Physics Floor Flood from North Slate-Moat Drawbridge across all 32 rooms & 6 vertical levels!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -50.0 and p.x <= 50.0 and p.z >= -56.0 and p.z <= 44.0 and p.y >= -5.5 and p.y <= 15.0)
	a.call("flood", [Vector3(0.0, 0.1, -46.0)])
	var pos: PackedVector3Array = a.get("pos")
	var leaks: Array = a.get("leaks")
	var area_m2 := float(pos.size()) / 4.0
	_check("walk_flood_clean", pos.size() >= 10000 and leaks.is_empty(),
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
	_check("all_32_rooms_flooded", unreached.is_empty(),
		"%d/%d flooded (missed=%s)" % [rooms.size() - unreached.size(), rooms.size(), str(unreached)])

	# 3. Every [E] prompt reachable from flooded floor!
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
	_check("all_prompts_reachable", total_uses >= 20 and bad_prompts.is_empty(),
		"%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 4. LookAudit across all enclosed zones (holes=0, backs=0, insides=0!)
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["assay_court", "royal_mint", "bullion_treasury", "heirs_throne_hall", "privy_map_gallery"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		if zid_s == "bullion_treasury":
			return false
		# Rays exiting open exterior doorways/arches into open Parade Court, Chahar-Bagh Garden, or Rampart Walk!
		for s in range(1, 60):
			var qp := eye + d * (float(s) * 0.75)
			if qp.y < 0.0:
				return false
			# Open Parade Court (x in [-18, +18], z in [-36, +18])
			if qp.x >= -17.8 and qp.x <= 17.8 and qp.z >= -35.8 and qp.z <= 17.8 and qp.y < 7.1:
				return true
			# Open Chahar-Bagh Garden (x in [+18, +34], z in [+14, +36])
			if qp.x >= 18.2 and qp.x <= 34.0 and qp.z >= 14.2 and qp.z <= 35.8 and qp.y >= 2.4:
				return true
			# Open East Rampart Walk (x > 44.2, y >= 7.6)
			if qp.x >= 44.2 and qp.y >= 7.6:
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

	# 5. Fire all gadgets, 3+ cross-zone links, AND verify in-world grant of `event.gihon_mint_seal_verified`!
	var sim: Node3D = _scene.get("sim")
	var qf: KQuestFlags = sim.get("quest_flags")
	var pre_audience := qf.can_trigger("gihon.heir_private_audience")
	_scene.call("action_barbican_winch")
	_scene.call("action_fifth_scale")
	_scene.call("action_rolling_mill")
	_scene.call("action_blank_cutter")
	_scene.call("action_annealing_bellows")
	_scene.call("action_strike_qud")
	_scene.call("action_oil_dynamo")
	_scene.call("action_audit_bullion_chute")
	_scene.call("action_countermark_seal")
	_scene.call("action_vault_alarm")
	_scene.call("action_heir_inner_screen")
	_scene.call("action_heir_audience")
	_scene.call("action_chahar_sluice")
	_scene.call("action_match_gorget")
	var fl: Dictionary = _scene.get("flags")
	var post_audience := qf.can_trigger("gihon.heir_private_audience")
	var links_ok := (
		bool(fl.get("furnace_stoked", false))
		and bool(fl.get("qud_struck", false))
		and bool(fl.get("assay_balanced", false))
		and bool(fl.get("seal_verified", false))
		and bool(fl.get("vault_alarm_rung", false))
		and bool(fl.get("found_gorget_tooth", false))
		and bool(fl.get("gorget_matched", false))
		and (not pre_audience)
		and post_audience
		and int(sim.get("alarm_muster_count")) >= 12
		and int((sim.get("stocks") as Dictionary).get("vault_chute_drops", 0)) >= 1
	)
	_check("all_gadgets_cross_zone_links_and_inworld_seal_grant", links_ok,
		"pre_aud=%s post_aud=%s muster=%d drops=%d flags=%s" % [
			str(pre_audience), str(post_audience), int(sim.get("alarm_muster_count")),
			int((sim.get("stocks") as Dictionary).get("vault_chute_drops", 0)), str(fl)
		])
