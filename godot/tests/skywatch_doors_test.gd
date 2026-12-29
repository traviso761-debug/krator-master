extends "res://tests/skywatch_stairs_test.gd"
## Skywatch's people and its doors (krator/kit_door_people.gd), and the ladders to its upper bunks (skywatch/sw_ladder.gd), headless:
##   <godot> --headless --path godot --script res://tests/skywatch_doors_test.gd
## Every door that is across a way of the town is walked through, both ways: it is open when one comes to it, its leaf goes by
## nobody, and it is shut again behind them. A door the player has opened stays open, a locked one shut. One who sleeps in an
## upper bunk goes up its ladder and comes down by it, its feet on the rungs and its hands on the posts. PASS or FAIL per
## check; any FAIL exits 1.
const FRAME := 1.0 / 30.0
const LODGE := "sw_hillside_porter_lodge"
var rig: Dictionary


func _run() -> void:
	sim.call("jump_to_clock", 45.0, 11.0)
	(sim.get("caravaneer_actors") as Array).clear()
	crowd.call("flush_spawns")
	_treads()
	rig = sw.get("door_rig")
	var slots := _slots()
	if slots.size() < 4:
		return ok("four people of the town are drawn as whole figures", false, "%d" % slots.size())
	var who := []
	for i in 4:
		who.append(_somebody(i, slots[i]))
	_hold(who)
	_doors(who)
	_left_alone(who[0])
	_ladder(who)


## the doors between two nodes of the walk graph: [[the door, from, to] ...], one leg for each door
func _across_ways() -> Array:
	var nodes: Dictionary = sim.get("nav_nodes")
	var out := []
	for e: Dictionary in rig["doors"]:
		var p := KratorKitDoors.door_world_pos(e)
		var n := Vector3(sin(e["rec"]["yaw"]), 0.0, cos(e["rec"]["yaw"]))
		var best := []
		for a: String in nodes:
			var pa: Vector3 = nodes[a]["pos"]
			if pa.distance_to(p) > 40.0:
				continue
			for ed: Dictionary in nodes[a]["edges"]:
				var pb: Vector3 = nodes[ed["to"]]["pos"]
				var da := (pa - p).dot(n)
				var db := (pb - p).dot(n)
				if da <= 0.0 or db >= 0.0:
					continue
				var x := pa.lerp(pb, da / (da - db)) - p
				if Vector2(x.x, x.z).length() < float(e["rec"]["w"]) * 0.5 and absf(x.y + float(e["rec"]["h"]) * 0.5) < 0.7:
					best = [e, a, ed["to"]]
		if not best.is_empty():
			out.append(best)
	return out


func _doors(who: Array) -> void:
	var all := _across_ways()
	var shut := all.filter(func(d: Array) -> bool: return float(d[0]["target"]) < 0.5)
	print("      %d of the town's %d doors are across a way, %d of those are kept open" % [all.size(), (rig["doors"] as Array).size(), all.size() - shut.size()])
	ok("there are doors across people's ways", shut.size() >= 4, "%d" % shut.size())
	var closed := []                         # where one went through a door that was not open
	var hit := []                            # where its leaf went through somebody
	var stay := []
	for k in shut.size():
		var e: Dictionary = shut[k][0]
		var p := KratorKitDoors.door_world_pos(e)
		var nodes: Dictionary = sim.get("nav_nodes")
		for back in 2:
			var w: Dictionary = who[(k + back) % 4]
			var ab := [shut[k][1 + back], shut[k][2 - back]]
			var from: Vector3 = nodes[ab[0]]["pos"]
			var to: Vector3 = nodes[ab[1]]["pos"]
			var there := Vector2(from.x - p.x, from.z - p.z).length()
			var takes := _walk(w, ab[0], ab[1], 0.0)
			# (begun four metres before the door, or where the way begins)
			var long := from.distance_to(to)
			var skip: float = maxf(0.0, there - 4.0) / long
			var now := _now()
			w["c"]["travel_start_min"] = now - takes * SEC * skip
			w["c"]["travel_end_min"] = now + takes * SEC * (1.0 - skip)
			_set_down(w["c"])
			var least := 1.0
			var near := INF
			for f0 in roundi(minf(takes * (1.0 - skip), 8.0) / FRAME):
				_step(w)
				var at: Vector3 = w["c"]["pos"]
				if Vector2(at.x - p.x, at.z - p.z).length() < 0.3 + float(e["rec"]["w"]) * 0.25 and absf((at - p).dot(Vector3(sin(e["rec"]["yaw"]), 0.0, cos(e["rec"]["yaw"])))) < 0.25:
					least = minf(least, float(e["open"]))
				near = minf(near, _leaf_from(e, at))
			if least < 0.9:
				closed.append("%s, %d %% open" % [e["id"], roundi(least * 100.0)])
			if near < 0.12:
				hit.append("%s, %.0f cm" % [e["id"], near * 100.0])
		_away(who)
		for f1 in roundi(3.0 / FRAME):
			_step(who[0])
		if float(e["open"]) > 0.01:
			stay.append(e["id"])
	ok("a door is open when one goes through it", closed.is_empty(), "%d of %d walks through one that is not%s" % [closed.size(), 2 * shut.size(), ": " + closed[0] if not closed.is_empty() else ""])
	ok("... its leaf goes through nobody", hit.is_empty(), "%d of them%s" % [hit.size(), ": " + hit[0] if not hit.is_empty() else ""])
	ok("... and it is shut behind them", stay.is_empty(), "%d are left open%s" % [stay.size(), ": " + stay[0] if not stay.is_empty() else ""])


## all of them somewhere without doors, standing
func _away(who: Array) -> void:
	for w: Dictionary in who:
		_walk(w, "mesa_se", "mesa_se", 1.0)
		w["c"]["pos"] = sim.get("nav_nodes")["mesa_se"]["pos"]
		w["c"]["spot"] = w["c"]["pos"]


func _step(w: Dictionary) -> void:
	eye = (w["c"]["pos"] as Vector3) + Vector3(5.0, 2.6, 5.0)
	_frame(FRAME)
	KratorKitDoors.tick(rig, FRAME)


## how far the leaves of a door are from the middle of one who is there, seen from above
func _leaf_from(e: Dictionary, at: Vector3) -> float:
	var out := INF
	var rec: Dictionary = e["rec"]
	for L: Dictionary in KDoor.leaves(rec, float(e["open"]), float(e.get("dir", 1.0)), float((e["node"] as Node3D).get_meta("swing", KDoor.SWING))):
		var c: Vector3 = (e["node"] as Node3D).global_transform * (L["p"] as Vector3)
		if absf(c.y - at.y - 1.0) > 1.6:
			continue
		var yaw: float = float(rec["yaw"]) + float(L["ang"])
		var u := Vector3(cos(yaw), 0.0, -sin(yaw)) * (L["size"] as Vector3).x * (L["s"] as Vector3).x * 0.5
		var near := Geometry2D.get_closest_point_to_segment(Vector2(at.x, at.z), Vector2(c.x - u.x, c.z - u.z), Vector2(c.x + u.x, c.z + u.z))
		out = minf(out, near.distance_to(Vector2(at.x, at.z)))
	return out


func _left_alone(w: Dictionary) -> void:
	var d: Array = _across_ways().filter(func(x: Array) -> bool: return float(x[0]["target"]) < 0.5)[0]
	var e: Dictionary = d[0]
	for locked: bool in [false, true]:
		if locked:
			if float(e["target"]) > 0.5:
				KratorKitDoors.toggle_entry(e)
			for f0 in 30:
				_step(w)
			KratorKitDoors.set_locked(e, true)
		else:
			KratorKitDoors.toggle_entry(e)
		var takes := _walk(w, d[1], d[2], 0.0)
		for f0 in roundi((minf(takes, 12.0) + 3.0) / FRAME):
			_step(w)
		if locked:
			ok("a locked door stays shut", float(e["open"]) < 0.01)
			KratorKitDoors.set_locked(e, false)
		else:
			ok("a door the player has opened stays open", float(e["open"]) > 0.99)


## one is sent to an upper bunk, and got up out of it again
func _ladder(who: Array) -> void:
	var beds: Array = sim.get("places")[LODGE]["bed_spots"]
	var upper := range(beds.size()).filter(func(k: int) -> bool: return (beds[k][0] as Vector3).y > 16.0)
	var floor_y: float = 11.52 + 3.40
	var into := Seen.new()
	var feet := []                           # how far a foot that stands is from the nearest rung, or the floor
	var hands := []
	var steps := {}
	for up: bool in [true, false]:
		for i in 4:
			var c: Dictionary = who[i]["c"]
			var b: int = upper[2 + i]
			c["moving"] = false
			c["travel_end_min"] = _now() - 1.0
			c["place_id"] = LODGE
			if up:
				c["act"] = "RELAX"
				c["pos"] = sim.get("nav_nodes")["in:%s:loft" % LODGE]["pos"]
				c["place_id"] = "sw_forecourt_plaza"
				c.erase("bed_slot")
				c["needs"]["sleep"] = 100.0            # (one who is rested gets up again by day, as soon as he is in it)
				sim.call("_assign_task", c, {"act": "SLEEP", "place_id": LODGE, "dur": 600.0, "errand_kind": "", "errand_good": "", "bed_slot_pref": b}, _now(), false)
				_put_at_end(c, 6.0)
			else:
				c["act"] = "SLEEP"
				c["pos"] = beds[b][0]
				c["bed_slot"] = b
				c["bed_pid"] = LODGE
				sim.call("_assign_task", c, {"act": "RELAX", "place_id": "sw_forecourt_plaza", "dur": 600.0, "errand_kind": "", "errand_good": ""}, _now(), false)
			_set_down(c)
		var was := {}
		for f0 in roundi((7.0 if up else 5.0) * 60.0):
			var mid: Vector3 = who[0]["c"]["pos"]
			eye = mid + Vector3(2.0, 1.0, 2.0)
			_frame(TICK)
			for i in 4:
				var fig: KCharFigure = who[i]["e"]["fig"]
				var at := (who[i]["e"]["actor"] as Node3D).global_position
				if was.has(i) and f0 > 20:       # (once it has come to where it was put)
					into.hop = maxf(into.hop, at.distance_to(was[i]))
				was[i] = at
				if not fig.climbs.has("rungs"):
					continue
				var q: float = fig.climbs["q"]
				steps[floori(q * 4.0)] = true
				if absf(q - roundf(q)) > 0.08:
					continue
				var now := _feet(fig, 0.0)
				for s in 2:                  # (its sole is so high over nought)
					var y: float = now[s] - floor_y
					var off := INF
					for r: float in [0.0, 0.64, 0.94, 1.24]:
						off = minf(off, absf(y - r))
					feet.append(off)
				for h: String in ["L", "R"]:
					hands.append((fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("LeftHand" if h == "L" else "RightHand")).origin).distance_to(fig.hands_on.get(h, Vector3.INF)))
		if up:
			var from_bed := range(4).map(func(i: int) -> float: return (who[i]["c"]["pos"] as Vector3).distance_to(beds[upper[2 + i]][0]))
			ok("they are in their beds then", range(4).all(func(i: int) -> bool: return from_bed[i] < 0.01 and not who[i]["c"]["moving"]),
				"%s m from them; %s" % [from_bed, who.slice(0, 4).map(func(w: Dictionary) -> String: return "%s, %.2f min of the way left%s" % ["moving" if w["c"]["moving"] else "still", float(w["c"]["travel_end_min"]) - _now(), ", the mover after it" if w["c"].get("mv_chasing", false) else ""])])
	feet.sort()
	hands.sort()
	ok("one goes up a ladder to an upper bunk and comes down by it", steps.size() >= 12, "%d of 12 parts of it were seen" % mini(12, steps.size()))
	ok("... its feet on the rungs", feet.size() > 40 and feet[int(0.9 * feet.size())] < 0.05, "nine in ten are within %.0f cm of one" % ((feet[int(0.9 * feet.size())] if not feet.is_empty() else 9.9) * 100.0))
	ok("... its hands on the posts", hands.size() > 40 and hands[int(0.9 * hands.size())] < 0.08, "nine in ten are within %.0f cm" % ((hands[int(0.9 * hands.size())] if not hands.is_empty() else 9.9) * 100.0))
	ok("... and gets into bed, and up, without a jump", into.hop < 0.06, "the most in a frame is %.0f cm" % (into.hop * 100.0))


## on to the last so many seconds of its walk
func _put_at_end(c: Dictionary, left: float) -> void:
	var by := float(c["travel_end_min"]) - _now() - left * SEC
	for key: String in ["travel_start_min", "travel_end_min", "task_end_min"]:
		c[key] = float(c[key]) - by
