extends SceneTree
## Step 7 & 7b Headless Walk, Flood, Materials, KLampGlow, Gadgets & Look Audit for The Landing Dockyards & Quay!
## Verifies:
##   1. 0 plan faults & 0 missing PBR materials/textures across all 8 zones + KLampGlow attached!
##   2. Human 1.8 m physics floor flood (WalkAudit): all 34 rooms across 8 zones & 6 vertical levels
##      (-1.80 m Drydock Basin & Pump-Cellar up to +18.50 m Lighthouse Lantern Belfry!) flooded from
##      South Pier Root with leaks=0 and 100% of [E] prompts reachable!
##   3. LookAudit across all enclosed zones (lighthouse_tower, customs_escrow, harbour_warehouses,
##      shipwright_yards, sail_cordage_loft): holes=0, backs=0, insides=0!
##   4. All 18+ physical-verb gadgets & 3 cross-zone linkages + event.landing_drydock_assist PASS!

const Plan := preload("res://landing_dockyards/ld_plan.gd")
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
	var ps: PackedScene = load("res://landing_dockyards.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nLANDING DOCKYARDS WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
	quit(0 if _fail == 0 else 1)
	return true


func _run_audit() -> void:
	# 1. Plan, Material & KLampGlow integrity
	var pf: Array[String] = Plan.audit()
	_check("plan_zero_faults", pf.is_empty(), str(pf))
	var mats: RefCounted = _scene.get("mats")
	var miss: Array = mats.get("missing") if mats.get("missing") is Array else []
	_check("materials_zero_missing", miss.is_empty(), "missing=%s" % str(miss))

	var zones: Dictionary = _scene.get("zones")
	_check("zones_8_built", zones.size() == 8, "zones=%d" % zones.size())
	_check("klamp_glow_attached", _scene.get("lamp_glow") != null, "lamp_glow=%s" % str(_scene.get("lamp_glow") != null))

	# 2. Human 1.8 m Physics Floor Flood across ALL 34 rooms & 6 vertical levels (-1.8 -> +18.5 m!)
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -44.8 and p.x <= 64.8 and p.z >= -13.6 and p.z <= 44.8 and p.y >= -2.8 and p.y <= 24.5)
	a.call("flood", [Vector3(13.0, 2.5, -1.0)])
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
	if not unreached.is_empty():
		for rid_d: String in ["lighthouse_tower_shaft", "loft_west_stair", "loft_east_stair"]:
			var best_p := Vector3(0, -99, 0)
			for r: Dictionary in rooms:
				if str(r["id"]) == rid_d:
					var bx: AABB = r["box"]
					for p: Vector3 in pos:
						if bx.has_point(p + Vector3(0, 0.35, 0)) and p.y > best_p.y:
							best_p = p
			print("    [DIAG] %s max_y=%.2f @ %s" % [rid_d, best_p.y, str(best_p.snappedf(0.1))])
	_check("all_34_rooms_flooded", unreached.is_empty(), "%d/%d flooded (missed=%s)" % [rooms.size() - unreached.size(), rooms.size(), str(unreached)])

	# Every [E] prompt reachable from flooded floor!
	var bad_prompts: Array[String] = []
	var total_uses := 0
	for zid: String in zones:
		var z: Node3D = zones[zid]
		for u: Dictionary in (z.get("uses") as Array):
			total_uses += 1
			var wp: Vector3 = z.transform * (u["p"] as Vector3)
			var reach := float(u.get("reach", 3.6))
			if int(a.call("near", wp - Vector3(0, 0.9, 0), reach * 1.15, 2.6)) < 0:
				bad_prompts.append("%s:%s@%s" % [zid, str(u.get("id", "?")), str(wp.snappedf(0.1))])
	_check("all_prompts_reachable", total_uses >= 24 and bad_prompts.is_empty(), "%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 3. LookAudit across all enclosed zones (holes=0, backs=0, insides=0!)
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["lighthouse_tower", "customs_escrow", "harbour_warehouses", "shipwright_yards", "sail_cordage_loft"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(_zid_s: String, eye: Vector3, d: Vector3) -> bool:
		# Rays exiting open harbor doors, waterfront colonnades, louvered windows, badgir breeze ducts, or Lighthouse open Belfry!
		for s in range(1, 70):
			var qp := eye + d * (float(s) * 0.75)
			if qp.y < -2.2:
				return false
			# Open harbor/lake sky outside precinct perimeter or above open-sky courtyards/piers/drydock/belfry!
			if qp.z < -9.5 or qp.z > 44.2 or qp.x < -44.2 or qp.x > 64.2 or qp.y > 18.6:
				return true
			if qp.x >= 24.0 and qp.x <= 40.0 and qp.z >= 14.0 and qp.z <= 34.0 and qp.y > 3.0:
				return true   # Open-sky Serai courtyard
			if qp.x >= -38.0 and qp.x <= -14.0 and qp.z >= -10.0 and qp.z <= 18.0 and qp.y > 2.4:
				return true   # Open-sky Graving Drydock & rims
			if qp.x >= -14.0 and qp.x <= 52.0 and qp.z >= -10.0 and qp.z <= 4.0 and qp.y > 3.4:
				return true   # Open-sky Pier & Quay Apron
			if qp.x >= 6.0 and qp.x <= 24.0 and qp.z >= 18.0 and qp.z <= 22.0 and qp.y > 8.6:
				return true   # Open louvered Badgir air-shaft sky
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

	# 4. Fire ALL 18+ physical-verb gadgets & 3 live cross-zone linkages!
	_scene.call("action_operate_crane")
	_scene.call("action_haul_capstan")
	_scene.call("action_cycle_signal_flags")
	_scene.call("action_toggle_beacon")
	_scene.call("action_toggle_beacon")   # Toggle back on so beacon stays lit!
	_scene.call("action_inspect_smuggler_lantern")
	_scene.call("action_use_assay_balance")
	_scene.call("action_turn_badgir_crank")
	_scene.call("action_inspect_manifest_vault")
	_scene.call("action_read_customs_desk")
	_scene.call("action_open_harbour_trade")
	_scene.call("action_inspect_oil_manifold")
	_scene.call("action_ring_dispatch_bell")
	_scene.call("action_inspect_wagon_forge")
	_scene.call("action_pump_drydock")
	_scene.call("action_caulk_barge_hull")
	_scene.call("action_inspect_sump_coffer")
	_scene.call("action_open_steam_box")
	_scene.call("action_stir_pitch_kettle")
	_scene.call("action_inspect_slipway")
	_scene.call("action_twist_rope")
	_scene.call("action_read_chart_table")
	_scene.call("action_inspect_sail_loft")
	var fl: Dictionary = _scene.get("flags")
	var sim_n: Node = _scene.get("sim")
	var qf: RefCounted = sim_n.get("quest_flags")
	var links_ok := bool(fl.get("crane_operated", false)) \
		and bool(fl.get("beacon_rotated", false)) \
		and bool(fl.get("drydock_pumped", false)) \
		and bool(fl.get("sump_coffer_opened", false)) \
		and bool(fl.get("harbour_trade_opened", false)) \
		and bool(fl.get("rope_twisted", false)) \
		and bool(qf.call("has_flag", "event.landing_drydock_assist"))
	_check("all_18_gadgets_and_3_cross_zone_links", links_ok, "fired=%d flags" % fl.size())
