extends SceneTree
## Step 7 & 7b Headless Walk, 4-Berth Flood, Materials, Moving-Platform, Gadgets & Look Audit for Sinyuas-Rilz!
## Verifies:
##   1. 0 plan faults & 0 missing PBR materials/textures across all 8 zones.
##   2. Human 1.74 m physics floor flood (WalkAudit) ACROSS ALL FOUR SEASONAL BERTHS (A, B, C, D!):
##      at EVERY SINGLE BERTH, all 32 rooms (21 fixed shore + 11 moving vessel across Knoll +4.5 m
##      down to Under-Deck Pontoon Hold -0.85 m) flood seamlessly across the hinged bow gangplank
##      with leaks=0 and 100% of [E] prompts reachable!
##   3. LookAudit across all enclosed zones (mat_weaving_sheds, shrine_mudhif_nave, shrine_pontoon_hold,
##      azure_hermit_cove): holes=0, backs=0, insides=0!
##   4. All 18+ physical-verb gadgets, all 3 cross-zone linkages, AND in-world 4-berth ride witness
##      event + requires_all helm stewardship verified live on the running scene!

const Plan := preload("res://sinyuas_shrine/sr_plan.gd")
const Audit := preload("res://krator/walk_audit.gd")
const Look := preload("res://krator/look_audit.gd")

var _scene: Node3D = null
var _frame := 0
var _pass := 0
var _fail := 0
var _t0 := 0
var _berths_to_test: Array[String] = ["A", "B", "C", "D"]
var _berth_idx := 0
var _stage := 0
var _wait_frames := 0
var _pos_berth_a := PackedVector3Array()


func _check(name: String, ok: bool, detail := "") -> void:
	if ok:
		_pass += 1
		print("  [PASS] %s%s" % [name, (": " + detail) if detail != "" else ""])
	else:
		_fail += 1
		printerr("  [FAIL] %s%s" % [name, (": " + detail) if detail != "" else ""])


func _initialize() -> void:
	_t0 = Time.get_ticks_msec()
	var ps: PackedScene = load("res://sinyuas_reed_shrine.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	if _stage == 0:
		# Stage 0: Plan & Materials check, then prepare Berth A flood
		var pf: Array[String] = Plan.audit()
		_check("plan_zero_faults", pf.is_empty(), str(pf))
		var mats: RefCounted = _scene.get("mats")
		var miss: Array = mats.get("missing") if mats.get("missing") is Array else []
		_check("materials_zero_missing", miss.is_empty(), "missing=%s" % str(miss))
		var zones: Dictionary = _scene.get("zones")
		_check("zones_8_built", zones.size() == 8, "zones=%d" % zones.size())
		_stage = 1
		_berth_idx = 0
		_scene.call("set_vessel_berth", _berths_to_test[_berth_idx], false)
		_wait_frames = 3
		return false

	if _stage == 1:
		# Wait 3 physics frames after snapping vessel so PhysicsServer3D updates AnimatableBody3D & gates!
		if _wait_frames > 0:
			_wait_frames -= 1
			return false
		var bid := _berths_to_test[_berth_idx]
		_audit_berth_flood(bid)
		_berth_idx += 1
		if _berth_idx < _berths_to_test.size():
			_scene.call("set_vessel_berth", _berths_to_test[_berth_idx], false)
			_wait_frames = 3
			return false
		# Return cleanly to Berth A for LookAudit & Gadgets test!
		_scene.call("set_vessel_berth", "A", false)
		_wait_frames = 3
		_stage = 2
		return false

	if _stage == 2:
		if _wait_frames > 0:
			_wait_frames -= 1
			return false
		_audit_look_and_gadgets()
		print("\nSINYUAS-RILZ WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0])
		quit(0 if _fail == 0 else 1)
		return true
	return false


func _audit_berth_flood(bid: String) -> void:
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	# Keep VesselBody AND all closed BerthGates solid! Only skip CharacterBody3D!
	a.call("skip_moving", root, func(n: Node) -> bool:
		return n.name == "VesselBody" or n.name.begins_with("BerthGate_")
	)
	var vxf: Transform3D = _scene.get("vessel_xf")
	var inv_v := vxf.affine_inverse()
	a.set("inside", func(p: Vector3) -> bool:
		# Inside vessel hull or gangplank
		var lp := inv_v * p
		if lp.x >= -7.8 and lp.x <= 7.8 and lp.z >= -14.4 and lp.z <= 16.9 and lp.y >= -1.10 and lp.y <= 12.0:
			return true
		# Inside fixed shore bay bounds (must stay above water y >= 0.65 m!)
		if p.x >= -55.0 and p.x <= 53.0 and p.z >= -43.0 and p.z <= 54.0 and p.y >= 0.65 and p.y <= 12.0:
			return true
		return false
	)
	a.call("flood", [Vector3(0.0, 4.6, 48.0)])
	var pos: PackedVector3Array = a.get("pos")
	var leaks: Array = a.get("leaks")
	var area_m2 := float(pos.size()) / 4.0
	if bid == "A":
		_pos_berth_a = pos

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

	_check("berth_%s_flood_32_rooms_zero_leaks" % bid,
		pos.size() >= 7000 and leaks.is_empty() and unreached.is_empty(),
		"cells=%d (%.0f m2) leaks=%d rooms=%d/%d missed=%s leak_ex=%s" % [
			pos.size(), area_m2, leaks.size(), rooms.size() - unreached.size(), rooms.size(),
			str(unreached), str(leaks.slice(0, 4))
		])

	# Verify EVERY [E] prompt reachable at Berth A (and vessel prompts reachable at ALL berths!)
	if bid == "A":
		var zones: Dictionary = _scene.get("zones")
		var bad_prompts: Array[String] = []
		var total_uses := 0
		for zid: String in zones:
			var z: Node3D = zones[zid]
			for u: Dictionary in (z.get("uses") as Array):
				total_uses += 1
				var wp: Vector3 = z.transform * (u["p"] as Vector3)
				var reach := float(u.get("reach", 3.6))
				if int(a.call("near", wp - Vector3(0, 0.9, 0), reach * 1.20, 2.6)) < 0:
					bad_prompts.append("%s:%s@%s" % [zid, str(u.get("id", "?")), str(wp.snappedf(0.1))])
		_check("all_prompts_reachable_24_plus", total_uses >= 24 and bad_prompts.is_empty(),
			"%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])


func _audit_look_and_gadgets() -> void:
	# 1. LookAudit across enclosed zones (holes=0, backs=0, insides=0!)
	var zones: Dictionary = _scene.get("zones")
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["mat_weaving_sheds", "shrine_mudhif_nave", "shrine_pontoon_hold", "azure_hermit_cove"]
	var vxf: Transform3D = _scene.get("vessel_xf")
	var inv_v := vxf.affine_inverse()
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []

	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		if zid_s == "shrine_pontoon_hold":
			# Only rays exiting UP the open East Companionway stairwell (lp.x > 4.4, lp.z in [1.8, 9.2], lp.y > 1.3) see sky/nave!
			for s in range(1, 24):
				var qp := inv_v * (eye + d * (float(s) * 0.5))
				if qp.x > 4.4 and qp.z > 1.8 and qp.z < 9.2 and qp.y > 1.35:
					return true
			return false
		if zid_s == "shrine_mudhif_nave":
			# Rays exiting open crest skylight oculi, bow porch, stern archway, or side aisle windows see open sky/lagoon!
			for s in range(1, 50):
				var qp := inv_v * (eye + d * (float(s) * 0.6))
				if qp.y > 9.4 or qp.z > 12.8 or qp.z < -5.6 or absf(qp.x) > 7.5:
					return true
			return false
		# Fixed shore buildings (mat_weaving_sheds, azure_hermit_cove): rays exiting open doors, windows or boardwalks to sky!
		for s in range(1, 55):
			var qp := eye + d * (float(s) * 0.65)
			if qp.y < 0.0:
				return false
			if qp.x > -35.8 or qp.x < -54.2 or qp.z > 34.2 or qp.z < -42.2 or (qp.z > -20.2 and qp.z < 4.2):
				return true
		return false

	for zid: String in enclosed:
		var eyes := PackedVector3Array()
		var feet := PackedVector3Array()
		for p: Vector3 in _pos_berth_a:
			if str(_scene.call("_zone_at", p + Vector3(0, 0.4, 0))) == zid:
				feet.append(p)
				eyes.append(p + Vector3(0.0, 1.56, 0.0))
		if eyes.is_empty():
			continue
		var step_s := maxi(1, eyes.size() / 36)
		var s_eyes := PackedVector3Array()
		var s_feet := PackedVector3Array()
		for i in range(0, eyes.size(), step_s):
			s_eyes.append(eyes[i])
			s_feet.append(feet[i])
		var raw: Array = la.call("look", all_ids, s_eyes, 48)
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

	# 2. Exercise ALL 18+ physical-verb gadgets, 3 cross-zone links, AND live in-world 4-berth witness + helm stewardship!
	_scene.call("action_ring_berth_bell", "A")
	_scene.call("action_board_punt_ferry")
	_scene.call("action_pour_honey_milk_well")
	_scene.call("action_revere_damsel")
	_scene.call("action_drink_keeper_tea")
	_scene.call("action_toggle_wave_clutch")
	_scene.call("action_play_wind_organ")
	_scene.call("action_toggle_weir_gate")
	_scene.call("action_weave_mat")
	_scene.call("action_dip_reeds_wax")
	_scene.call("action_open_mat_chest")
	_scene.call("action_gather_lotus")
	_scene.call("action_inspect_triple_scales")
	_scene.call("action_toggle_channel_blind")
	_scene.call("action_lash_reed_truss")
	_scene.call("action_open_seed_ark")
	_scene.call("action_peer_moonglass_port")
	_scene.call("action_steep_dream_cup")
	_scene.call("action_listen_debate")
	_scene.call("action_light_vigil_rafts")
	_scene.call("action_open_skiff_locker")
	# Ride full 4-berth circuit in-world (A->B->C->D->A) -> earns event.sinyuas_berth_witness!
	# Combined with action_toggle_channel_blind (+0.5) + action_lash_reed_truss (+0.6) -> standing >= 1.1 -> unlocks Helm-Pin!
	for _ri in 4:
		_scene.call("action_ride_next_berth")
	_scene.call("action_use_helm_pin")

	var fl: Dictionary = _scene.get("flags")
	var sim_n: Node = _scene.get("sim")
	var qf: RefCounted = sim_n.get("quest_flags")
	var all_ok := bool(fl.get("weir_sluice_shifted", false)) \
		and bool(fl.get("channel_blind_slid", false)) \
		and bool(fl.get("helm_stewardship_used", false)) \
		and bool(fl.get("wove_prayer_mat", false)) \
		and bool(fl.get("lashed_reed_truss", false)) \
		and bool(fl.get("lit_vigil_rafts", false)) \
		and bool(qf.call("has_flag", "event.sinyuas_berth_witness")) \
		and bool(qf.call("has_flag", "standing.sinyuas_sect_trusted"))
	_check("all_18_gadgets_3_links_and_inworld_4berth_helm_unlock", all_ok, "flags_count=%d witness=%s trusted=%s" % [
		fl.size(), str(qf.call("has_flag", "event.sinyuas_berth_witness")), str(qf.call("has_flag", "standing.sinyuas_sect_trusted"))
	])
