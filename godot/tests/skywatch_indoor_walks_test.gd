extends "res://tests/skywatch_stairs_test.gd"
## How Skywatch's people get to their bunks and to the upper floors (skywatch/sw_inside.gd), headless:
##   <godot> --headless --path godot --script res://tests/skywatch_indoor_walks_test.gd
## A night and a morning of the whole town: nobody goes through the air, nobody gets into a bed or out of one but from beside
## it, no two lie in one. Then the ways themselves: nothing solid stands in them and there is a floor all along; and those who
## walk up and down the stairs indoors put their feet on the treads. The caravanserai and the tavern are looked at only where
## their models are (data/kits/jimjam.glb: made by tools/kit_pack.py, not in the repo). PASS or FAIL per check; any FAIL exits 1.
const AIR := 0.5                         # metres: a leg that rises or falls more, and over a fifth of its length, is a climb
const BESIDE := 1.9                      # metres, seen from above: one who gets into a bed stands no further from its middle
const HOUSES := ["sw_scholars_residence", "sw_visitor_residence", "sw_hillside_porter_lodge", "sw_east_scribe_terrace",
	"sw_hillside_artisan_ateliers", "sw_historian_telegraph_atelier", "sw_caravanserai", "sw_chai_tavern", "sw_chief_astronomer_office"]
const KIT := ["sw_caravanserai", "sw_chai_tavern"]


func _run() -> void:
	_night()
	if sim.get("inside") == null:
		return ok("the halls have ways to their beds", false)
	sim.call("jump_to_clock", 45.0, 11.0)
	(sim.get("caravaneer_actors") as Array).clear()
	crowd.call("flush_spawns")
	_treads()
	_loft_treads()
	_clear()
	_stairs()


## from eight in the evening to nine in the morning, minute by minute
func _night() -> void:
	sim.call("jump_to_clock", 44.0, 19.5)
	for k in 30:
		sim.call("step_minutes", 1.0)
	var began := []
	var was := []
	var src := []
	var abed := []
	for c: Dictionary in cits:
		began.append(c["travel_start_min"])
		was.append(c["pos"])
		src.append(c["place_id"])
		abed.append(_abed(c))
	var walks := 0
	var climbs := []
	var into := [0, 0.0, 0, ""]
	var out_of := [0, 0.0, 0, ""]
	var no_ladder := 0
	var shared := 0
	var without := 0
	var up := 0
	for k in 780:
		sim.call("step_minutes", 1.0)
		var beds := {}
		for i in cits.size():
			var c: Dictionary = cits[i]
			var pts: Array = c["path_pts"]
			var now_abed := _abed(c)
			var pid: String = c["place_id"]
			if c["travel_start_min"] != began[i]:
				began[i] = c["travel_start_min"]
				if pts.size() >= 2:
					walks += 1
					for n in range(1, pts.size()):
						var d: Vector3 = pts[n] - pts[n - 1]
						if absf(d.y) > AIR and absf(d.y) > 0.2 * Vector2(d.x, d.z).length() and not (c["path_legs"] as Dictionary).has(n) \
								and not (c["path_snaps"][n] and c["path_snaps"][n - 1]):
							climbs.append("%s (%s, %s) %s to %s, from %.1f to %.1f m" % [c["id"], c["role"], c["act"], src[i], pid, pts[n - 1].y, pts[n].y])
							break
					if abed[i] and src[i] in HOUSES:
						_beside(out_of, was[i], pts[2 if _by_ladder(c, 1) else 0], src[i])
				src[i] = pid
			if now_abed and pid in HOUSES:
				if beds.has(c["pos"]):
					shared += 1
				beds[c["pos"]] = true
				if not abed[i]:
					_beside(into, c["pos"], c["spot"], pid)
					if (c["pos"] as Vector3).y - (c["spot"] as Vector3).y > 1.2 and not _by_ladder(c, pts.size() - 1):
						no_ladder += 1
			elif str(c["act"]) == "SLEEP" and pid in HOUSES and not c["moving"] and sim.get("sim_minute") > float(c["travel_end_min"]) + 1.0:
				without += 1
			if now_abed or c["moving"]:
				was[i] = c["pos"]
			abed[i] = now_abed
	ok("nobody goes through the air", climbs.is_empty() and walks > 3000, "%d of %d walks of a night and a morning do%s" % [climbs.size(), walks, ": " + "; ".join(climbs.slice(0, 4)) if not climbs.is_empty() else ""])
	ok("one who goes to bed walks to the side of it", into[0] > 150 and into[2] == 0, _far(into))
	ok("one goes up to an upper bed by its ladder", no_ladder == 0, "%d do not" % no_ladder)
	ok("one who gets up sets off from there", out_of[0] > 150 and out_of[2] == 0, _far(out_of))
	ok("no two in one bed, and nobody without one", shared == 0 and without == 0, "%d and %d of the minutes slept" % [shared, without])


## whether a leg of its walk is one of a ladder's
func _by_ladder(c: Dictionary, n: int) -> bool:
	return (c["path_legs"] as Dictionary).has(n) and (c["path_legs"][n] as Dictionary).has("ladder")


func _abed(c: Dictionary) -> bool:
	return str(c["act"]) == "SLEEP" and not c["moving"] and int(c.get("bed_slot", -1)) >= 0 and str(c.get("bed_pid", "")) == str(c["place_id"])


## one more who got into a bed, or out of it: [how many, the furthest, how many too far, where that was]; one stands on the bed's floor
func _beside(seen: Array, bed: Vector3, at: Vector3, pid: String) -> void:
	var off := Vector2(bed.x - at.x, bed.z - at.z).length() + maxf(0.0, absf(bed.y - at.y) - 1.7)
	if bed.y - at.y < 0.3:
		off = maxf(off, 99.0)                      # (in the bed, or over it)
	seen[0] += 1
	seen[2] += 1 if off > BESIDE else 0
	if off > seen[1]:
		seen[1] = off
		seen[3] = pid


func _far(seen: Array) -> String:
	return "%d of %d do not; the furthest is %.1f m from its bed, in %s" % [seen[2], seen[0], seen[1], seen[3]]


## the ways indoors: what is in them, and what is under them
func _clear() -> void:
	var nodes: Dictionary = sim.get("nav_nodes")
	var inside: RefCounted = sim.get("inside")
	var kit := FileAccess.file_exists("res://data/kits/jimjam.glb")
	for pid: String in HOUSES:
		if pid in KIT and not kit:
			print("      (%s is not here to be looked at)" % pid)
			continue
		var beds: Array = inside.get("places")[pid]["beds"]
		var legs := []
		for k in beds.size():
			if beds[k][2]:                         # (an old model of the inn has bricked some up)
				legs.append([beds[k][0], nodes[beds[k][1]]["pos"]])
		# (every link somebody goes by from there to the street)
		var gone := {}
		for k in beds.size():
			var route: Array = sim.call("find_nav_route", beds[k][1], "tw_m_234", false)
			if route.is_empty() or not beds[k][2]:
				ok("%s has a way from its %dth bed to the street" % [pid, k], not route.is_empty())
				continue
			for n in range(1, route.size()):
				if nodes[route[n - 1]].has("inside") and nodes[route[n]].has("inside") and not nodes[route[n]].has("stair") and not gone.has(route[n - 1] + route[n]):
					gone[route[n - 1] + route[n]] = true
					legs.append([nodes[route[n - 1]]["pos"], nodes[route[n]]["pos"]])
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = CylinderShape3D.new()
		q.shape.radius = 0.17
		q.shape.height = 1.2
		q.exclude = not_seen + (crowd.get("_talk_hitbox_rids") as Array)
		var solid := []
		var off := 0.0
		for l: Array in legs:
			if pid == "sw_chai_tavern" and l[1] == nodes["tw_tavern_hall"]["pos"]:
				continue                           # (the beds on its ground floor are as they were)
			var n := ceili((l[0] as Vector3).distance_to(l[1]) / 0.12) + 1
			for k in n + 1:
				var p: Vector3 = (l[0] as Vector3).lerp(l[1], float(k) / n)
				off = maxf(off, absf(_floor(p) - p.y))
				q.transform = Transform3D(Basis(), p + Vector3(0.0, 0.98, 0.0))
				var hit := root.world_3d.direct_space_state.intersect_shape(q, 1)
				if not hit.is_empty() and str(hit[0]["collider"].name) != "DoorBody":
					solid.append(p)
		ok("%s: there is a way to every bed" % pid, beds.all(func(b: Array) -> bool: return b[2]),
			"none to %d of them%s" % [beds.filter(func(b: Array) -> bool: return not b[2]).size(), ": its model is an old one, make it anew with tools/kit_pack.py --export-glb jimjam" if pid == "sw_caravanserai" else ""])
		ok("%s: nothing stands in the ways to its beds, and a floor is under them" % pid, legs.size() > 0 and solid.is_empty() and off < 0.14,
			"%d ways; the floor is %.0f cm off at the most%s" % [legs.size(), off * 100.0, "; in something solid at %s" % solid[0] if not solid.is_empty() else ""])


## those who walk on the stairs indoors, against how they walk on the level
func _stairs() -> void:
	var slots := _slots()
	if slots.size() < 4:
		return ok("four people of the town are drawn as whole figures", false, "%d" % slots.size())
	var who := []
	for i in 4:
		who.append(_somebody(i, slots[i]))
	_hold(who)
	var level := Seen.new()
	level.flat = true
	for i in 4:
		_walk(who[i], "eter2_top", "mesa_se", 0.2 + 0.1 * i)
	_go(who, 4.0, 2.5, level)
	print("      on the level: %s" % _said(level))
	var kit := FileAccess.file_exists("res://data/kits/jimjam.glb")
	for pid: String in HOUSES:
		if pid in KIT and not kit:
			continue
		var n := "0" if pid == "sw_caravanserai" else ""
		var on := Seen.new()
		for i in 4:                                # (none of them is there before it is over: they are short)
			_walk(who[i], "in:%s:%s%s" % [pid, ["foot", "top"][i / 2], n], "in:%s:%s%s" % [pid, ["top", "foot"][i / 2], n], 0.05 + 0.25 * (i % 2))
		_go(who, 6.0, 1.6, on, 1.0)
		_judge("the stair in %s" % pid, on, level)


## the treads of the stairs indoors, which are batched too: each house's builder run once more, for its boxes. (The kit's are met
## as they are)
func _loft_treads() -> void:
	var builder: RefCounted = sw.get("citadel_builder")
	var Beds: GDScript = load("res://skywatch/sw_beds.gd")
	for pid: String in Beds.HALLS.keys() + ["sw_chief_astronomer_office"]:
		var again: RefCounted = (builder.get_script() as GDScript).new()
		for key: String in ["mat_lib", "interiors"]:
			again.set(key, builder.get(key))
		var hall := Node3D.new()
		root.add_child(hall)
		var foot: Vector3
		var top: Vector3
		var tread: Vector2                         # how wide one is, and how thick
		if Beds.HALLS.has(pid):
			var L: Dictionary = Beds.LOFTS[Beds.HALLS[pid]["k"]]
			var x: float = (float(L["stair_x0"]) + float(L["in_x"])) * 0.5
			foot = Vector3(x, L["floor"], L["stair_foot_z"])
			top = Vector3(x, L["top"], L["stair_top_z"])
			tread = Vector2(float(L["in_x"]) - float(L["stair_x0"]) - 0.06, 0.06)
			hall.transform = Transform3D(Basis(Vector3.UP, Beds.HALLS[pid]["yaw"]), Beds.HALLS[pid]["o"])
			again.call("_build_sleeping_loft", hall, Beds.HALLS[pid]["k"], "robe_indigo", "silk_rose")
		else:
			foot = Vector3(-5.9, 0.16, 4.1)
			top = Vector3(-5.9, 5.44, -2.9)
			tread = Vector2(2.02, 0.08)
			again.call("_build_chief_astronomer_office", hall, hall, Vector3(0.0, 28.0, -44.0))
			hall.transform = Transform3D()
		var xf := hall.transform if Beds.HALLS.has(pid) else Transform3D(Basis(), Vector3(0.0, 28.0, -44.0))
		var boxes := []
		for box: Node in hall.find_children("*", "MeshInstance3D", true, false):
			var size: Vector3 = ((box as MeshInstance3D).mesh as BoxMesh).size if (box as MeshInstance3D).mesh is BoxMesh else Vector3.ZERO
			if is_equal_approx(size.x, tread.x) and is_equal_approx(size.y, tread.y):
				boxes.append([(box as Node3D).global_transform.affine_inverse(), size * 0.5])
		hall.free()
		flights.append([AABB(xf * foot, Vector3.ZERO).expand(xf * top).grow(1.1), boxes])
		var ramp := _ray(xf * foot.lerp(top, 0.5), 0.5, 0.3)
		if ramp[1].is_valid():
			not_seen.append(ramp[1])
	print("      %d flights with those indoors" % flights.size())
