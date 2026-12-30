extends SceneTree
## HOW MANY LAMPS OF EACH ZONE CAN BOUNCE FOR THEMSELVES (2026-12-29). The engine takes 32 lamps into a box of bounced light, the neighbours' among them (sn_light.gd, PLACES). So a zone
## has a number, "bounces" in its spec, and the lamps that are not chosen are stood for by those that are, each of which then shines for two to ten. That is what burns: the volume keeps
## its light in eight bits a colour and cuts off what is brighter, colour by colour; an orange lamp by a wall that shines for five leaves a white spot on it, and a polished floor shows
## that as a pale blue pool. So the numbers are to be as large as they can, together: what one zone takes its neighbours have no more. This finds them. It starts from what the plan says
## (a zone too full gives up first), and then gives one more to the zone whose busiest lamp shines for the most, as long as no box has more than 32 from wherever one stands.
## Before that it stands in every zone for most of a second and names the lamps in the bake that change at every frame: for each of them the engine reckons its whole box anew each time.
##   godot --headless --audio-driver Dummy --path godot --script res://sanctum/tools/bounces.gd -- --scene=res://<house>.tscn --no-gi --no-crowd [--most=6]   (the busiest lamps, by name)
const Light := preload("res://sanctum/sn_light.gd")
const FRAMES := 40       # in each zone

var host: Node = null
var n := 0
var was := {}       # {lamp: energy at the last frame}
var moved := {}     # {lamp: in how many frames it changed, at most, while one stood in one zone}
var some := {}      # ... while one stands in this one
var todo: Array = []
var boxes: Array = []      # [zone, AABB] of every box of the house
var hits := {}      # {lamp: the numbers of the boxes it reaches}
var takes := {}     # {zone: how many of its chosen lamps are in each box}
var seen := {}      # {zone one stands in: the zones that are drawn}
var most := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--most="):
			most = int(a.substr(7))
	host = (load(preload("res://sanctum/tools/which.gd").scene()) as PackedScene).instantiate()
	root.add_child(host)


func _lamps(id: String) -> Array:
	return ((host.get("zones") as Dictionary)[id] as Node3D).get("lamps")


## the zone's lamps as they were built, and then chosen anew. Returns for how many its busiest one shines
func _choose(id: String, many: int) -> float:
	var z: Node3D = (host.get("zones") as Dictionary)[id]
	for l: Light3D in z.get("lamps"):
		if l.has_meta("bounces"):      # (what is not to bounce at all never had a say; and of a zone without a box all do, into their neighbours')
			l.light_bake_mode = Light3D.BAKE_STATIC
			l.light_indirect_energy = l.get_meta("bounces")
	(z.get("spec") as Dictionary)["bounces"] = many
	Light.choose(z)
	var c := PackedInt32Array()
	c.resize(boxes.size())
	var top := 0.0
	for l: Light3D in z.get("lamps"):
		if l.light_bake_mode != Light3D.BAKE_DISABLED:
			for b: int in hits[l]:
				c[b] += 1
			if not (hits[l] as PackedInt32Array).is_empty():
				top = maxf(top, _times(l))
	takes[id] = c
	return top


func _times(l: Light3D) -> float:
	return l.light_indirect_energy / maxf(0.0001, float(l.get_meta("bounces", l.light_indirect_energy)))


## the fullest box of all that are drawn from anywhere: [lamps in it, whose box, from where]
func _fullest(of := "") -> Array:
	var out: Array = [0, "", ""]
	for here: String in seen:
		for b in boxes.size():
			if not (seen[here] as Array).has(boxes[b][0]) or (of != "" and boxes[b][0] != of):
				continue
			var m := 0
			for q: String in seen[here]:
				m += (takes[q] as PackedInt32Array)[b]
			if m > int(out[0]):
				out = [m, boxes[b][0], here]
	return out


func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	var zones: Dictionary = host.get("zones")
	if n == 4:
		todo = zones.keys()
		for id: String in zones:      # (as the plan has it: a zone may write anew whom it sees by where one stands)
			var s: Array = [id]
			for q: String in ((zones[id] as Node3D).get("spec") as Dictionary).get("sees", []):
				if zones.has(q) and not s.has(q):
					s.append(q)
			seen[id] = s
	if not todo.is_empty():
		var f := (n - 4) % FRAMES
		if f == 0:
			some.clear()
			was.clear()
			var st: Array = (zones[todo[0]] as Node3D).get_meta("start", [Vector3.ZERO, 0.0])
			host.call("stand", todo[0], st[0], st[1])
		elif f > 4:
			for id: String in zones:
				for l: Light3D in _lamps(id):
					if was.has(l) and not is_equal_approx(was[l], l.light_energy):
						some[l] = int(some.get(l, 0)) + 1
						moved[l] = maxi(int(moved.get(l, 0)), some[l])
					was[l] = l.light_energy
		if f == FRAMES - 1:
			todo.pop_front()
		return false
	for id: String in zones:
		var ch := PackedStringArray()
		for l: Light3D in _lamps(id):
			if l.light_bake_mode != Light3D.BAKE_DISABLED and int(moved.get(l, 0)) > FRAMES / 4:
				ch.append(_say(l))
		if not ch.is_empty():
			print("CHANGES %-9s %d of the lamps in its bake change at every frame: %s" % [id, ch.size(), "; ".join(ch.slice(0, 8))])
	for id: String in zones:
		for b: AABB in Light._boxes(zones[id]):
			boxes.append([id, b])
	for id: String in zones:
		for l: Light3D in _lamps(id):
			var h := PackedInt32Array()
			var a := l.global_transform * l.get_aabb()
			for b in boxes.size():
				if (boxes[b][1] as AABB).intersects(a):
					h.append(b)
			hits[l] = h
	var now := {}
	var can := {}
	var top := {}
	for id: String in zones:
		now[id] = int(((zones[id] as Node3D).get("spec") as Dictionary).get("bounces", Light.MOST))
		can[id] = now[id]
		top[id] = [_choose(id, now[id]), 0.0]
		top[id][1] = top[id][0]
	var full := {}
	for id: String in zones:
		full[id] = _fullest(id)
	print("BOUNCES as the plan has it, the fullest box holds %d (%s, seen from %s)" % _fullest())
	while int(_fullest()[0]) > Light.PLACES:
		var f := _fullest()
		var who := str(f[1])
		var many := 0
		for q: String in seen[f[2]]:      # (whoever puts most into it gives up first)
			var m := 0
			for b in boxes.size():
				if boxes[b][0] == f[1]:
					m = maxi(m, (takes[q] as PackedInt32Array)[b])
			if m > many and int(can[q]) > 4:
				many = m
				who = q
		can[who] = int(can[who]) - 1
		top[who][1] = _choose(who, can[who])
	var done := {}
	while done.size() < zones.size():
		var who := ""
		for id: String in zones:
			if not done.has(id) and (who == "" or top[id][1] > top[who][1]):
				who = id
		if float(top[who][1]) <= 1.001:
			break
		can[who] = int(can[who]) + 1
		var t := _choose(who, can[who])
		if int(_fullest()[0]) > Light.PLACES:
			can[who] = int(can[who]) - 1
			_choose(who, can[who])
			done[who] = true
		else:
			top[who][1] = t
	for id: String in zones:
		if not Light._boxes(zones[id]).is_empty():
			print("BOUNCES %-9s now %2d, its busiest lamp shines for %.1f, its fullest box holds %d (seen from %s); can be %2d: %.1f, %d" % [id, now[id], top[id][0], full[id][0], full[id][2], can[id], top[id][1], _fullest(id)[0]])
			var l: Array = _lamps(id).filter(func(x: Light3D) -> bool: return x.light_bake_mode != Light3D.BAKE_DISABLED)
			l.sort_custom(func(x: Light3D, y: Light3D) -> bool: return _times(x) > _times(y))
			for x: Light3D in l.slice(0, most):
				print("      %.1f  %s" % [_times(x), _say(x)])
	quit()
	return true


func _say(l: Light3D) -> String:
	return "%s (%.2f, %.2f, %.2f) e %.2f" % [l.name, l.position.x, l.position.y, l.position.z, float(l.get_meta("e", l.light_energy))]
