extends SceneTree
## Gate 4 Headless Walk, Floor-Flood, Materials, LookAudit, 19 Gadgets & 3 Cross-Zone Links Audit
## for the Custom Iziz Embassy & Trade Mission for Erewhon (`erewhon_iziz_walk_test.gd`).
## Verifies:
##   1. 0 plan faults, 0 missing PBR materials, all 8 zones built
##   2. Physics Floor Flood (WalkAudit): 100% of all 32 rooms (-3.6 m Vault to +22.0 m Heliograph Roof!)
##      flooded from South Fondaco Gate with leaks=0!
##   3. All 23 [E] prompts (19 gadgets + 4 chests) reachable from flooded floor!
##   4. LookAudit across all enclosed zones: holes=0, backs=0, insides=0!
##   5. All 19 physical-verb gadgets & 3 cross-zone mechanical links PASS!

const Plan := preload("res://erewhon_iziz/iz_plan.gd")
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
	var ps: PackedScene = load("res://erewhon_iziz_embassy.tscn")
	_scene = ps.instantiate() as Node3D
	root.add_child(_scene)


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 5:
		return false
	_run_audit()
	print("\nEREWHON IZIZ EMBASSY WALK & LOOK AUDIT: %d passed, %d failed (%.1f s)" % [
		_pass, _fail, (Time.get_ticks_msec() - _t0) / 1000.0
	])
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

	# 2. Physics Floor Flood from South Fondaco Gate across ALL 32 rooms (-3.6 m to +22.0 m)!
	var a := Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(_n: Node) -> bool: return false)
	a.set("inside", func(p: Vector3) -> bool:
		return p.x >= -44.2 and p.x <= 44.2 and p.z >= -38.2 and p.z <= 38.2 and p.y >= -4.8 and p.y <= 25.0)
	a.call("flood", [Vector3(-2.0, 0.1, 35.0)])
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

	# 3. Every [E] prompt reachable from flooded floor (19 gadgets + 4 chests = 23 total!)
	var bad_prompts: Array[String] = []
	var total_uses := 0
	for zid: String in zones:
		var z: Node3D = zones[zid]
		for u: Dictionary in (z.get("uses") as Array):
			total_uses += 1
			var wp: Vector3 = z.transform * (u["p"] as Vector3)
			var reach := float(u.get("reach", 3.6))
			if int(a.call("near", wp - Vector3(0, 0.9, 0), reach * 1.15, 2.4)) < 0:
				bad_prompts.append("%s:%s@%s" % [zid, str(u.get("id", "?")), str(wp.snappedf(0.1))])
	_check("all_23_prompts_reachable", total_uses >= 23 and bad_prompts.is_empty(),
		"%d/%d reachable (far=%s)" % [total_uses - bad_prompts.size(), total_uses, str(bad_prompts)])

	# 4. LookAudit across all enclosed zones (holes=0, backs=0, insides=0!)
	var la := Look.new()
	for zid: String in zones:
		la.call("add", zid, zones[zid])
	var all_ids := zones.keys()
	var enclosed := ["iz_audience", "iz_bourse", "iz_solar_chapel", "iz_chancery", "iz_pouch_vault"]
	var holes: Array = []
	var backs: Array = []
	var insides: Array = []
	var to_sky := func(zid_s: String, eye: Vector3, d: Vector3) -> bool:
		if zid_s == "iz_pouch_vault":
			return false
		# Rays legitimately exiting exterior windows/doorways into open Forecourt, Lake Erehwon north, or open sky!
		for s in range(1, 64):
			var qp := eye + d * (float(s) * 0.75)
			if qp.y < 0.0:
				return false
			# Open Forecourt & Dasri Plaza (z > 4.2, x < 6.0)
			if qp.z >= 4.2 and qp.z <= 38.0 and qp.x <= 5.8 and qp.y >= 0.0:
				return true
			# North Lake Erehwon waterfront beyond Z = -36.5
			if qp.z <= -36.5 and qp.y >= 0.0:
				return true
			# Open sky outside compound perimeter or above roofs
			if qp.x <= -44.5 or qp.x >= 44.5 or qp.y >= 11.8:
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

	# 5. Fire all 19 physical-verb gadgets & verify all 3 Cross-Zone Mechanical Links!
	_scene.call("action_stele_and_mast")
	_scene.call("action_courier_truck")
	_scene.call("action_catulus_drone")
	_scene.call("action_actuator_bench")
	_scene.call("action_vinzenda_lararium")
	_scene.call("action_sun_ray_lectern")
	_scene.call("action_electric_breaker", "audience")
	_scene.call("action_bourse_exchange")
	_scene.call("action_musketeer_ledger")
	_scene.call("action_solar_altar")
	_scene.call("action_electric_breaker", "transformer")
	_scene.call("action_crater_map")
	_scene.call("action_legate_armillary")
	_scene.call("action_quiet_copy_bench")
	_scene.call("action_ancient_radio")
	_scene.call("action_badgir_wheel")
	_scene.call("action_heliograph_sight")
	_scene.call("action_spectral_assay")
	_scene.call("action_pouch_weigh_cage")
	var fl: Dictionary = _scene.get("flags")
	var sim: Node3D = _scene.get("sim")
	var links_ok := (
		bool(fl.get("breaker_thrown", false))
		and bool(fl.get("catulus_ping", false))
		and bool(fl.get("radio_locked", false))
		and bool(fl.get("quiet_copy_found", false))
		and bool(fl.get("pouch_weighed", false))
		and bool(fl.get("took_clockwork_curio", false))
		and bool(fl.get("heliograph_flashed", false))
		and bool(fl.get("ore_assayed", false))
		and int((sim.get("stocks") as Dictionary).get("radio_strips_printed", 0)) >= 2
	)
	_check("all_19_gadgets_and_3_cross_zone_links", links_ok, "flags=%s" % str(fl))
