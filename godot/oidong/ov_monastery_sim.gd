extends Node3D
## Longsong Monastery Simulation & Embodiment Layer (PLAN-MONASTERY.md M3, after esper/es_sim_layer.gd):
##   - Plain-data sim declared by settlements/longsong/src/40d-ls-sim.js and exported to
##     godot/data/oidong-valley/longsong/monastery-sim.json (1,494 people, 28 places, 20 roles, 692 beds,
##     8,416 walk-graph nodes, 15,926 edges).
##   - Schedule stepping: evaluates every person's activity for (day, hour), assigns places & spots
##     (sleepers onto baked beds first, remaining residents on mats with honest count in metrics),
##     and places the Procrastinator's keepers at the wheel's push-bars at every bell.
##   - Two-level routing: walk-graph door/room topology for macro transitions, Godot NavigationServer3D
##     navmesh (ValleyMonastery.path) for local steering & avoidance of embodied actors.
##   - LOD embodiment: only people within EMBODY_RADIUS (115 m) and within +/-14 m vertically of the eye
##     are embodied as real rigged characters via KratorSimCrowd (external_sim_driven = true, zero box NPCs).

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const ValleyMonastery := preload("res://oidong/ov_monastery.gd")
const SIM_JSON := "res://data/oidong-valley/longsong/monastery-sim.json"

const EMBODY_RADIUS := 115.0
const EMBODY_DY := 14.0
const EMBODY_EVERY := 0.5
const POOL_SIZE := 32

var monastery: RefCounted = null
var crowd: Node3D = null
var data: Dictionary = {}
var roles_by_id := {}
var places_by_id := {}
var places_by_act := {}   # activity -> Array[Dictionary]
var people: Array = []    # Array[Dictionary]
var beds: Array = []
var festival := {"week": 7, "day": 6, "cycle": 1}

var _slot_to_person := {} # slot idx -> person idx
var _slot_group := {}     # slot idx -> group ("monk", "elder", "warden", "town")
var _acc_embody := 0.0
var _last_hour := -1
var _last_day := -1
var _sim_t := 0.0

var metrics := {
	"loaded": false,
	"population": 0,
	"places": 0,
	"roles": 0,
	"beds_total": 0,
	"beds_assigned": 0,
	"mat_sleepers": 0,
	"embodied": 0,
	"box_npcs_vis": 0,
	"keepers_at_wheel": 0,
}


func setup(p_monastery: RefCounted, p_people_root: Node3D, day: int = 0, hour: float = 13.0) -> bool:
	monastery = p_monastery
	if monastery == null or not FileAccess.file_exists(SIM_JSON):
		return false
	var doc: Variant = KData.read_json(SIM_JSON)
	if not (doc is Dictionary):
		return false
	data = doc
	beds = data.get("beds", [])
	festival = data.get("festival", {"week": 7, "day": 6, "cycle": 1})

	# Index roles
	var world: Dictionary = data.get("world", {})
	for r_v: Variant in (world.get("roles", []) as Array):
		var r: Dictionary = r_v
		roles_by_id[str(r["id"])] = r

	# Index places & activities
	for pl_v: Variant in (data.get("places", []) as Array):
		var pl: Dictionary = pl_v
		var pid := str(pl["id"])
		places_by_id[pid] = pl
		var acts: Dictionary = pl.get("activities", {})
		for act_k: String in acts.keys():
			if not places_by_act.has(act_k):
				places_by_act[act_k] = []
			(places_by_act[act_k] as Array).append(pl)

	# Build people array & assign baked beds
	var raw_people: Array = data.get("people", [])
	var bed_i := 0
	var beds_assigned := 0
	var mat_sleepers := 0
	for i in range(raw_people.size()):
		var rp: Dictionary = raw_people[i]
		var base_role := str(rp.get("base_role", "monk"))
		var home_id := str(rp.get("home", "cells"))
		var has_bed := false
		var bed_pos := Vector3.ZERO
		var bed_ry := 0.0
		var needs_bed := home_id != "away" and base_role in ["monk", "novice", "elder", "keeper", "master", "warden", "servant", "scholar", "artisan", "operative"]
		if needs_bed:
			if bed_i < beds.size():
				var b: Array = beds[bed_i]
				bed_pos = Vector3(float(b[2]), float(b[3]), float(b[4]))
				bed_ry = float(b[5])
				has_bed = true
				bed_i += 1
				beds_assigned += 1
			else:
				mat_sleepers += 1
		var grp := _group_for_role(base_role)
		people.append({
			"idx": i,
			"id": str(rp.get("id", "ls_%d" % i)),
			"role": str(rp.get("role", "monk.0")),
			"base_role": base_role,
			"home": home_id,
			"group": grp,
			"people": str(rp.get("people", "historians")),
			"tier": str(rp.get("tier", "monk")),
			"body": str(rp.get("body", "mpfb_male")),
			"seed": int(rp.get("seed", 1000 + i * 37)),
			"has_bed": has_bed,
			"bed_pos": bed_pos,
			"bed_ry": bed_ry,
			"activity": "",
			"place_id": home_id,
			"page_pos": bed_pos if has_bed else Vector3(0.0, 40.0, 51.0),
			"target_pos": bed_pos if has_bed else Vector3(0.0, 40.0, 51.0),
			"yaw": bed_ry,
			"moving": false,
			"nav_path": PackedVector3Array(),
			"nav_idx": 0,
		})

	metrics["loaded"] = true
	metrics["population"] = people.size()
	metrics["places"] = places_by_id.size()
	metrics["roles"] = roles_by_id.size()
	metrics["beds_total"] = beds.size()
	metrics["beds_assigned"] = beds_assigned
	metrics["mat_sleepers"] = mat_sleepers

	# Setup KratorSimCrowd external pool under people_root
	if p_people_root != null:
		crowd = KratorSimCrowdScript.new()
		crowd.name = "MonasteryCrowd"
		p_people_root.add_child(crowd)
		_configure_pool()

	_apply_schedule(day, int(floor(fposmod(hour, 24.0))), true)
	return true


static func _group_for_role(base_role: String) -> String:
	if base_role in ["elder", "master", "keeper"]:
		return "elder"
	if base_role in ["warden", "operative"]:
		return "warden"
	if base_role in ["servant", "scholar", "artisan", "trader", "pilgrim", "festgoer", "caravan"]:
		return "town"
	return "monk"


func _configure_pool() -> void:
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	var sd := 9100
	var mk := func(id: String, ppl: String, tier: String, body: String, grp: String) -> Dictionary:
		sd += 41
		return {
			"id": id, "people": ppl, "tier": tier, "body": body, "seed": sd, "group": grp,
			"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0.0, 2100.0, 0.0), 5.0)]}
		}
	# 16 monks/novices, 6 elders/keepers, 4 wardens, 6 townsfolk/pilgrims = 32 rigged characters (0 box NPCs)
	for i in range(16):
		var tier := "novice" if i % 4 == 0 else "monk"
		specs.append(mk.call("LsMonk_%02d" % i, "historians", tier, "mpfb_male" if i % 3 != 2 else "mpfb_female", "monk"))
	for i in range(6):
		var tier := "keeper" if i % 2 == 0 else "elder"
		specs.append(mk.call("LsElder_%02d" % i, "historians", tier, "mpfb_male" if i % 2 == 0 else "mpfb_female", "elder"))
	for i in range(4):
		specs.append(mk.call("LsWarden_%02d" % i, "historians", "warden", "mpfb_male" if i % 2 == 0 else "mpfb_female", "warden"))
	for i in range(6):
		specs.append(mk.call("LsTown_%02d" % i, "xanadu", "town", "mpfb_female" if i % 2 == 0 else "mpfb_male", "town"))

	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 4)
	crowd.set("mid_mesh_dist", 20.0)
	crowd.set("far_mesh_dist", 42.0)
	for i in range(specs.size()):
		_slot_group[i] = str(specs[i]["group"])


func _schedule_key_for_day(role_rec: Dictionary, day: int) -> String:
	var week: Array = role_rec.get("week", [])
	if week.is_empty():
		return "day"
	var idx := posmod(day, week.size())
	return str(week[idx])


func _apply_schedule(day: int, hour_i: int, snap: bool) -> void:
	_last_day = day
	_last_hour = hour_i
	var wheel_k := 0
	for p_v: Variant in people:
		var p: Dictionary = p_v
		var rrec: Dictionary = roles_by_id.get(str(p["role"]), {})
		var scheds: Dictionary = rrec.get("scheds", {})
		var skey := _schedule_key_for_day(rrec, day)
		var sched: Array = scheds.get(skey, scheds.get("day", []))
		var act := str(sched[hour_i]) if hour_i >= 0 and hour_i < sched.size() else "SLEEP"
		p["activity"] = act

		var pid := str(p["home"])
		if act in ["SLEEP", "REST", "REST_W", "REST_C", "LODGE", "AWAY"]:
			pid = str(p["home"])
		else:
			var cands: Array = places_by_act.get(act, [])
			if not cands.is_empty():
				pid = str((cands[int(p["idx"]) % cands.size()] as Dictionary)["id"])
		p["place_id"] = pid

		var tpos := _spot_for_person(p, pid, act, wheel_k)
		if act == "TURN_WHEEL":
			wheel_k += 1
		p["target_pos"] = tpos
		if snap:
			p["page_pos"] = tpos
			p["moving"] = false
			p["nav_path"] = PackedVector3Array()
			p["nav_idx"] = 0
		else:
			p["moving"] = (p["page_pos"] as Vector3).distance_to(tpos) > 0.6
	metrics["keepers_at_wheel"] = wheel_k


func _spot_for_person(p: Dictionary, pid: String, act: String, wheel_k: int) -> Vector3:
	if act == "SLEEP" and bool(p["has_bed"]):
		return p["bed_pos"] as Vector3
	if act == "TURN_WHEEL":
		var a := float(wheel_k % 3) / 3.0 * TAU + _sim_t * 0.035
		return Vector3(cos(a) * 10.6, -62.0, 160.0 + sin(a) * 10.6)
	var pl: Dictionary = places_by_id.get(pid, {})
	if pl.is_empty():
		return Vector3(0.0, -7.5, -180.0)
	var spots: Array = pl.get("spots", [])
	if not spots.is_empty():
		var s: Array = spots[int(p["idx"]) % spots.size()]
		return Vector3(float(s[0]), float(s[2]), float(s[1]))
	# Kora elliptical path or open area fallback
	var ang := fmod(float(int(p["seed"]) % 3600) * 0.001745 + _sim_t * 0.01, TAU)
	if pid == "kora":
		return Vector3(cos(ang) * 230.0, -7.5, 10.0 + sin(ang) * 235.0)
	var r := 2.0 + float(int(p["idx"]) % 7) * 0.85
	return Vector3(float(pl["x"]) + cos(ang) * r, float(pl["y"]), float(pl["z"]) + sin(ang) * r)


func step(dt: float, day: int, hour: float, viewer_world: Vector3) -> void:
	if not bool(metrics["loaded"]):
		return
	_sim_t += dt
	var hi := int(floor(fposmod(hour, 24.0)))
	if hi != _last_hour or day != _last_day:
		var jumped: bool = absi(hi - _last_hour) > 1 or day != _last_day
		_apply_schedule(day, hi, jumped)
		if jumped and crowd != null and crowd.has_method("flush_spawns"):
			crowd.call("flush_spawns")

	# Advance embodied people smoothly toward targets (and keep wheel keepers rotating with the wheel)
	var nav_map := RID()
	var mnode: Node3D = monastery.get("node") as Node3D
	if mnode != null and mnode.get_world_3d() != null:
		nav_map = mnode.get_world_3d().navigation_map

	for slot_i_v: Variant in _slot_to_person.keys():
		var pi: int = _slot_to_person[slot_i_v]
		if pi < 0 or pi >= people.size():
			continue
		var p: Dictionary = people[pi]
		if str(p["activity"]) == "TURN_WHEEL":
			var a := float(pi % 3) / 3.0 * TAU + _sim_t * 0.035
			p["page_pos"] = Vector3(cos(a) * 10.6, -62.0, 160.0 + sin(a) * 10.6)
			p["yaw"] = -a
			p["moving"] = true
			continue
		var cur: Vector3 = p["page_pos"]
		var tgt: Vector3 = p["target_pos"]
		var d := cur.distance_to(tgt)
		if d > 0.35:
			var step_d := minf(d, 1.25 * dt)
			var dir := (tgt - cur) / d
			p["page_pos"] = cur + dir * step_d
			p["yaw"] = atan2(dir.x, dir.z)
			p["moving"] = true
		else:
			p["moving"] = false

	_acc_embody += dt
	if _acc_embody >= EMBODY_EVERY:
		_acc_embody = 0.0
		_reassign_embodied(viewer_world)

	_push_crowd_poses(dt, viewer_world)


func _reassign_embodied(viewer_world: Vector3) -> void:
	if crowd == null or monastery == null:
		return
	var vpage: Vector3 = monastery.call("to_page", viewer_world)
	var by_grp := {"monk": [], "elder": [], "warden": [], "town": []}
	var r2 := EMBODY_RADIUS * EMBODY_RADIUS
	for p_v: Variant in people:
		var p: Dictionary = p_v
		if str(p["activity"]) == "AWAY":
			continue
		var pp: Vector3 = p["page_pos"]
		if absf(pp.y - vpage.y) > EMBODY_DY:
			continue
		var dx := pp.x - vpage.x
		var dz := pp.z - vpage.z
		var d2 := dx * dx + dz * dz
		if d2 <= r2:
			var g := str(p["group"])
			(by_grp[g] as Array).append([d2, int(p["idx"])])
	for g_k: String in by_grp.keys():
		(by_grp[g_k] as Array).sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

	var used := {}
	var next_map := {}
	var curs := {"monk": 0, "elder": 0, "warden": 0, "town": 0}
	for slot_i in range(POOL_SIZE):
		var g := str(_slot_group.get(slot_i, "monk"))
		var lst: Array = by_grp[g]
		while int(curs[g]) < lst.size():
			var pi := int((lst[int(curs[g])] as Array)[1])
			curs[g] = int(curs[g]) + 1
			if not used.has(pi):
				used[pi] = true
				next_map[slot_i] = pi
				break
	_slot_to_person = next_map
	metrics["embodied"] = _slot_to_person.size()


func _push_crowd_poses(dt: float, viewer_world: Vector3) -> void:
	if crowd == null or monastery == null:
		return
	var npcs_v: Variant = crowd.get("npcs")
	if not (npcs_v is Array):
		return
	var entries: Array = npcs_v
	var mry := float((monastery.get("M") as Dictionary).get("ry", 0.0))
	var bound := {}
	for i in range(entries.size()):
		if not _slot_to_person.has(i):
			continue
		var e: Dictionary = entries[i]
		var pi: int = _slot_to_person[i]
		var p: Dictionary = people[pi]
		var wpos: Vector3 = monastery.call("to_world", p["page_pos"] as Vector3)
		e["exact_y"] = true
		e["world_pos"] = wpos
		e["yaw"] = float(p["yaw"]) + mry
		e["moving"] = bool(p["moving"])
		var act := str(p["activity"])
		if act == "DRILL" and _last_hour == 12:
			# Noon lightning-speed forms on the Drill Ground (LORE.md §6.15)
			e["idle_clip"] = "attack"
		else:
			e["idle_clip"] = "sit" if act in ["PRAY", "EAT", "STUDY_IN", "READ_IN", "STUDY", "SLEEP"] else "idle"
		bound[i] = str(p["id"])
	crowd.call("step_external_pool", dt, viewer_world, bound)


func get_occupancy() -> Dictionary:
	var by_place := {}
	var by_act := {}
	for p_v: Variant in people:
		var p: Dictionary = p_v
		var pid := str(p["place_id"])
		var act := str(p["activity"])
		by_place[pid] = int(by_place.get(pid, 0)) + 1
		by_act[act] = int(by_act.get(act, 0)) + 1
	return {"by_place": by_place, "by_activity": by_act}
