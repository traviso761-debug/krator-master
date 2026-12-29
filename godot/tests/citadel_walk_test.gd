extends SceneTree
## THE CITADEL WALKED: the whole place is built without its light and its floors are flooded from the terrace before the gate by the physics that carries the visitor
## (krator/walk_audit.gd, citadel/tools/floors.gd). Every room of the plan is walked into and every passage gone through; whatever can be looked at, sat on or used is
## reached; nobody falls off an edge that has no rail.
##   python3 tools/harness.py lock --lane auto --stall 240 --desc "walk" -- godot --headless --path godot -s res://tests/citadel_walk_test.gd -- --no-gi [--verbose] [--sweep=zone,x,y,z,x,y,z] [--at=zone,x,y,z]
## (three minutes and eight gigabytes for all of it. `--zones=a,b` builds only these: then only their own rooms are asked for, and the edges of what is not built are falls;
## `--start=zone,x,y,z`: where to set out)
const Plan := preload("res://citadel/cd_plan.gd")
const Audit := preload("res://krator/walk_audit.gd")
const Floors := preload("res://citadel/tools/floors.gd")
const Guide := preload("res://citadel/cd_guide.gd")
const START := Vector3(0.0, -1.4, -4.0)
## what one is not meant to walk into: room -> why
const NOT := {}
## drops one can walk up to on purpose: [zone, x0, z0, x1, z1 (its axes), why]
const EDGES := [["chasm", -15.4, 18.0, 9.2, 24.0, "the trunk over the Chasm: a hand rope on one side of it, and under the other the stream"],
	["chasm", -13.0, 50.0, 4.0, 60.0, "the pool's own brim: whoever steps over it stands in water"]]
## where one does go out, in the grounds' axes: beyond these the visitor is on the road
const OUT := {"the Gate of Loads and its road": Rect2(158.0, 246.0, 32.0, 18.0), "the hay gate and its road": Rect2(-238.0, 181.0, 26.0, 32.0),
	"the gap in the western rail, half way down the steps": Rect2(-17.0, -76.0, 5.0, 12.0), "the gap in the eastern rail": Rect2(12.0, -76.0, 5.0, 12.0),
	"the foot of the steps, and the road": Rect2(-15.0, -110.0, 30.0, 5.0)}
## what stands out there, in the town and on its terraces: tests/citadel_hill_test.gd asks whether one can come near it
const BEYOND := ["land.share", "land.flights", "land.white", "land.drum", "land.silks", "land.wheel", "land.canal", "land.still", "land.dye", "land.chinar", "land.bench", "land.doors", "land.holes", "land.mat"]

var host: Node3D = null
var a: RefCounted = null
var f: RefCounted = null
var passed := 0
var failed := 0
var frame := 0
var t0 := 0
var verbose := false
var asks: Array = []
var start := START


func ok(name: String, faults: Array, n := 30) -> void:
	if faults.is_empty():
		passed += 1
		print("  ok   ", name)
		return
	failed += 1
	print("  FAIL %s (%d)" % [name, faults.size()])
	for q: String in faults.slice(0, faults.size() if verbose else n):
		print("         ", q)


func _initialize() -> void:
	for q: String in OS.get_cmdline_user_args():
		if q == "--verbose":
			verbose = true
		elif q.begins_with("--sweep=") or q.begins_with("--at="):
			asks.append(q)
		elif q.begins_with("--link=") or q.begins_with("--near=") or q.begins_with("--line=") or q.begins_with("--map=") or q.begins_with("--fine=") or q.begins_with("--way="):
			asks.append(q)
		elif q.begins_with("--start="):
			var e := q.get_slice("=", 1).split(",")
			start = Plan.frame(e[0]) * Vector3(float(e[1]), float(e[2]), float(e[3]))
	t0 = Time.get_ticks_msec()
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame < 5:      # (the bodies are in the space from the second step on)
		return false
	var built: Dictionary = host.get("zones")
	f = Floors.new()
	f.set("down", built.has("land"))
	f.call("setup", host, built)
	a = f.get("a")
	var t := Time.get_ticks_msec()
	var seeds: Array = [start]
	if not built.has("gate"):      # (a few zones by themselves: from the middle of the first room of each that is under a roof)
		for id: String in built:
			for r: Dictionary in Plan.rooms():
				if r["zone"] == id and not r.get("open", false):
					var c := Floors.mid(r)
					seeds.append(Vector3(c.x, float(r["y"]) + 0.1, c.y))
					break
	f.call("flood", seeds)
	print("  %d cells of floor in %.1f s, %d passages on the fine grid" % [(a.get("pos") as PackedVector3Array).size(), (Time.get_ticks_msec() - t) / 1000.0, f.get("fine_ways")])
	_asked()
	_rooms()
	_places()
	_panel()
	_things()
	_drops()
	_links()
	print("citadel_walk: %d passed, %d failed (%.0f s)" % [passed, failed, (Time.get_ticks_msec() - t0) / 1000.0])
	quit(1 if failed > 0 else 0)
	return true


## the list of places one goes to by name (cd_guide.gd): a body can stand on every one of them, and is not shut in there
func _places() -> void:
	var bad: Array = []
	var list := Guide.places(host.get("zones"))
	var n := 0
	for q: Dictionary in list:
		if not bool(q["walk"]):
			continue
		n += 1
		var p: Vector3 = q["walk_pos"]
		var g: Dictionary = a.call("floor_at", p.x, p.z, p.y, 0.5, 0.5)
		if g.is_empty() or absf(float(g["y"]) - p.y) > 0.12:
			bad.append("%s: the floor is %s" % [q["label"], "nowhere" if g.is_empty() else "%.2f m off" % (float(g["y"]) - p.y)])
		elif not bool(a.call("fits", Vector3(p.x, float(g["y"]), p.z))):
			var s: Dictionary = a.call("stands", Vector3(p.x, float(g["y"]) + 0.01, p.z), 0.34, 0.36, 1.74)
			bad.append("%s: one stands in %s" % [q["label"], "something" if s.is_empty() else str(f.call("thing", s["what"]))])
		elif Floors.within_walls(p) and not bool(f.call("met", p + Vector3(0, 1.0, 0), 2.4)):
			bad.append("%s: no way leads there" % q["label"])
	ok("all %d places of the list can be stood on and walked away from" % n, bad)


## ... and the panel does what it is asked: a choice in the list, a click on a room, a click with Shift
func _panel() -> void:
	var ui: Node = host.get("ui")
	if ui == null or not (host.get("zones") as Dictionary).has("wheel"):
		return
	var guide := Guide.new()
	host.add_child(guide)
	guide.setup(host, ui)
	var bad: Array = []
	var stood := func(what: String, room: String, p: Vector3) -> void:
		var at: Vector3 = host.call("eye_feet")
		if not bool(host.get("walk_mode")) or at.distance_to(p) > 0.3 or room != "" and str(Guide.room_at(at + Vector3(0, 1, 0), host.get("rooms")).get("id", "")) != room:
			bad.append("%s: one is at %s and not at %s" % [what, l(at), l(p)])
	var list := Guide.places(host.get("zones"))
	for id: String in ["wheel.saffron", "sultan.bed", "under.lamps", "court.yard"]:
		var q: Dictionary = list.filter(func(e: Dictionary) -> bool: return e["room"] == id)[0]
		ui.emit_signal("poi_selected", q)
		stood.call("chosen, " + id, id, q["walk_pos"])
		host.set("walk_mode", false)
		ui.emit_signal("minimap_picked", Vector2.ZERO, false, {"room": id})
		stood.call("clicked on, " + id, id, q["walk_pos"])
	# (with Shift: on the storey one is on. From the Sultan's bed to his antechamber, and not into the rooms under it)
	var bed: Dictionary = list.filter(func(e: Dictionary) -> bool: return e["room"] == "sultan.bed")[0]
	var ante: Dictionary = list.filter(func(e: Dictionary) -> bool: return e["room"] == "sultan.ante")[0]
	ui.emit_signal("poi_selected", bed)
	var to: Vector3 = ante["walk_pos"]
	ui.emit_signal("minimap_picked", Vector2(to.x, to.z), true, {})
	stood.call("clicked on with Shift, sultan.ante", "sultan.ante", to)
	var air: Dictionary = list.filter(func(e: Dictionary) -> bool: return not bool(e["walk"])).front() if list.any(func(e: Dictionary) -> bool: return not bool(e["walk"])) else {}
	if not air.is_empty():
		ui.emit_signal("poi_selected", air)
		if bool(host.get("walk_mode")) or (host.call("eye_at") as Vector3).distance_to(air["eye"]) > 0.5:
			bad.append("a view from the air is not taken from the air")
	ok("choosing a place in the list, or a room on the map, sets one down in it", bad)
	guide.queue_free()


func l(p: Vector3) -> String:
	return f.call("l", p)


func _asked() -> void:
	for q: String in asks:
		var e := q.get_slice("=", 1).split(",")
		if q.begins_with("--link="):      # (one passage on the fine grid, and how far one got: --link=sultan.hoist,sultan.robes)
			for j in (f.get("links") as Array).size():
				var k: Array = (f.get("links") as Array)[j]
				if k[0][0] == e[0] and k[0][1] == e[1]:
					print("  %s: %s" % [q, f.call("tried", j)])
			continue
		var p: Vector3 = f.call("at", e[0], Vector3(float(e[1]), float(e[2]), float(e[3])))
		if q.begins_with("--near="):      # (whatever is solid within so many metres of a place: --near=zone,x,y,z,r)
			print("  %s:" % q)
			for s: String in f.call("solids", p, float(e[4])):
				print("       ", s)
		elif q.begins_with("--at="):
			var i: int = a.call("near", p, 1.5, 1.2)
			print("  at %s: floor %s; stands in %s; nearest cell %s" % [q, a.call("floor_at", p.x, p.z, p.y), a.call("stands", p), "none" if i < 0 else l((a.get("pos") as PackedVector3Array)[i])])
		elif q.begins_with("--map="):      # (seen from above, half a metre a letter, or as fine as told: # was walked on, x has a floor and something on it, . a floor nobody came to: --map=zone,x,y,z,r[,step])
			_plan(q, p, float(e[4]), float(e[5]) if e.size() > 5 else 0.5, a)
		elif q.begins_with("--fine="):      # (the same by quarters of a metre: # is what a flood on the fine grid walks on from wherever one had got to within so many metres: --fine=zone,x,y,z,r[,wide])
			var g: RefCounted = f.call("fine", p, float(e[5]) if e.size() > 5 else 9.0)
			_plan(q, p, float(e[4]), 0.25, a if g == null else g)
		elif q.begins_with("--way="):      # (how one gets there from where one set out: --way=zone,x,y,z)
			var way: PackedVector3Array = a.call("path", start, p)
			var said := PackedStringArray()
			var run := 99.0
			for i in way.size():
				run += way[i].distance_to(way[maxi(0, i - 1)])
				if run > 5.0 or i == way.size() - 1:
					said.append(l(way[i]))
					run = 0.0
			print("  %s: %s" % [q, "no way" if way.is_empty() else " > ".join(said.slice(maxi(0, said.size() - 40)))])
		elif q.begins_with("--line="):      # (the floor every ten centimetres from here to there, and whether one stands on it: --line=zone,x,y,z,x,y,z)
			var b: Vector3 = f.call("at", e[0], Vector3(float(e[4]), float(e[5]), float(e[6])))
			var n := ceili(p.distance_to(b) / 0.1)
			var said := PackedStringArray()
			for i in n + 1:
				var w := p.lerp(b, float(i) / n)
				var g: Dictionary = a.call("floor_at", w.x, w.z, w.y, 0.8, 0.8)
				said.append("--" if g.is_empty() else "%.2f%s" % [float(g["y"]), "" if (a.call("stands", Vector3(w.x, float(g["y"]) + 0.01, w.z)) as Dictionary).is_empty() else "x"])
			print("  %s: %s" % [q, " ".join(said)])
		else:
			var b: Vector3 = f.call("at", e[0], Vector3(float(e[4]), float(e[5]), float(e[6])))
			var s: Dictionary = a.call("sweep", p, b, 0.34, 0.36, 1.74)
			print("  %s: %s" % [q, "clear" if s.is_empty() else "%s at %s" % [s["what"], l(s["p"])]])


func _plan(q: String, p: Vector3, r: float, st: float, g: RefCounted) -> void:
	var x0 := snappedf(p.x - r, st)
	var z0 := snappedf(p.z - r, st)
	print("  %s: (x from %.2f, a line each %.2f m of z from %.2f, the world's axes)" % [q, x0, st, z0])
	var n := roundi(r / st)
	var step: float = g.get("step")
	for i in 2 * n + 1:
		var line := ""
		for j in 2 * n + 1:
			var w := Vector3(x0 + j * st, p.y, z0 + i * st)
			var h: Dictionary = a.call("floor_at", w.x, w.z, w.y, 0.8, 0.8)
			var been := st > step - 0.01 and int(g.call("_find", Vector2i(roundi(w.x / step), roundi(w.z / step)), w.y, 0.8)) >= 0
			line += "#" if been else " " if h.is_empty() else "." if (a.call("stands", Vector3(w.x, float(h["y"]) + 0.01, w.z)) as Dictionary).is_empty() else "x"
		print("      |%s| %.2f" % [line, z0 + i * st])


func _rooms() -> void:
	var n := {}
	var rs: Array = []
	for r: Dictionary in (f.get("rooms") as Dictionary).values():
		rs.append([r, Rect2((r["poly"] as PackedVector2Array)[0], Vector2.ZERO)])
		for v: Vector2 in r["poly"]:
			rs[-1][1] = (rs[-1][1] as Rect2).expand(v)
	for p: Vector3 in (a.get("pos") as PackedVector3Array):
		for q: Array in rs:
			var r: Dictionary = q[0]
			if (q[1] as Rect2).has_point(Vector2(p.x, p.z)) and p.y > float(r["y"]) - 0.7 and p.y < float(r["y"]) + maxf(1.0, float(r["h"]) - 1.0) and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["poly"]):
				n[r["id"]] = int(n.get(r["id"], 0)) + 1
	var none: Array = []
	for q: Array in rs:
		var r: Dictionary = q[0]
		var m2 := int(n.get(r["id"], 0)) / 4.0
		var all := Floors.area(r["poly"])
		if verbose:
			print("       %-18s %5d m2 of %5d" % [r["id"], int(m2), int(all)])
		if m2 < minf(6.0, all * 0.15) and not NOT.has(r["id"]):
			none.append("%s: %d m2 of %d" % [r["id"], int(m2), int(all)])
	ok("every room of the plan (%d) is walked into" % rs.size(), none, 180)


## passage by passage: whoever stands on one side of it can go through to the other. (What was not got to is flooded from its own rooms first: one shut door leaves a
## whole wing unvisited, and it is the door one wants to hear of.) What is in the way is said
func _links() -> void:
	(a.get("drops") as Array).clear()
	(a.get("leaks") as Array).clear()
	var seeds: Array = []
	for e: Array in f.get("links"):
		for p: Vector3 in [e[1], e[2]]:
			if int(a.call("near", p, 1.0, 1.0)) < 0:
				seeds.append(p + Vector3(0, 0.1, 0))
	f.call("flood", seeds)
	var bad: Array = []
	var links: Array = f.get("links")
	for j in links.size():
		var q: Array = links[j][0]
		var pa: Vector3 = links[j][1]
		var pb: Vector3 = links[j][2]
		if (f.get("ways") as Dictionary).has(j):
			if verbose:
				print("       %s - %s: %.1f m on the fine grid" % [q[0], q[1], Floors.length((f.get("ways") as Dictionary)[j])])
			continue
		var way: PackedVector3Array = f.call("through", j)
		if not way.is_empty():
			if verbose:
				print("       %s - %s: %.1f m" % [q[0], q[1], Floors.length(way)])
			continue
		var said := "no way"
		var ia: PackedInt32Array = f.call("ends", j, 0)
		var ib: PackedInt32Array = f.call("ends", j, 1)
		if ia.is_empty() or ib.is_empty():
			said = "nowhere to stand"
		else:
			way = (a.get("star") as AStar3D).get_point_path(ia[0], ib[0])
			if not way.is_empty():
				said = "only %.0f m round about" % Floors.length(way)
		bad.append("%s - %s (%s): %s; %s%s" % [q[0], q[1], q[6], said, f.call("tried", j), "" if f.call("climbs", j) else f.call("why", pa, pb)])
	ok("every passage of the plan (%d) can be gone through" % links.size(), bad, 240)


## (what hangs or rolls about is where it is now)
func _things() -> void:
	var todo: Array = []      # [what it is called, where, how far one reaches]
	var many := 0
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var z: Node3D = zones[id]
		for u: Dictionary in z.get("uses"):
			if BEYOND.has(str(u.get("id", "")).rstrip("0123456789").trim_suffix(".")):
				continue
			many += 1
			var own: Vector3 = u["p"] if not u.has("rides") else (u["rides"] as Node3D).transform * (u["own"] as Vector3)
			var p: Vector3 = z.transform * own
			var far := float(u.get("reach", 3.2))
			if not bool(f.call("met", p, far)):
				todo.append(["%s “%s”" % [u.get("id", ""), u["prompt"]], p, far])
	var first := todo.size()
	for _round in 5:
		var left: Array = []
		var on := false
		for q: Array in todo:
			if bool(f.call("met", q[1], q[2])) or bool(f.call("closer", q[1], q[2], float(Floors.WIDE.get(str(q[0]).get_slice(" ", 0), 9.0)))):
				on = on or bool(f.get("more"))
				continue
			on = on or bool(f.get("more"))
			left.append(q)
		todo = left
		if not on or todo.is_empty():
			break
	var bad: Array = []
	for q: Array in todo:
		var p: Vector3 = q[1]
		var best := INF
		var bp := Vector3.ZERO
		for i: int in (a.call("around", p - Vector3(0, 1.0, 0), 14.0, 6.0) as PackedInt32Array):
			var e := (a.get("pos") as PackedVector3Array)[i]
			var d := (e + Vector3(0, 1.62, 0)).distance_to(p)
			if d < best:
				best = d
				bp = e
		bad.append("%s at %s: %s" % [q[0], l(p), "nobody comes near it" if is_inf(best) else "it reaches %.1f m, and the nearest one stands is %.1f m from it, at %s" % [q[2], best, l(bp)]])
	if verbose:
		print("       %d things looked at more closely" % first)
	ok("whatever can be looked at or used (%d) is reached" % many, bad, 80)


## which way the floor ends there, and whether it goes on beyond: a gap wants a floor, an open edge a rail
func _gap(p: Vector3) -> String:
	var out: Array = []
	for j in 8:
		var d := Vector3(cos(PI * 0.25 * j), 0, sin(PI * 0.25 * j))
		var from := -1.0
		for i in range(1, 61):
			var w := p + d * 0.05 * i
			var there := not (a.call("floor_at", w.x, w.z, p.y, 0.3, 0.3) as Dictionary).is_empty()
			if from < 0.0 and not there:
				from = 0.05 * i
			elif from >= 0.0 and there:
				out.append("a gap of %.2f from %.2f on towards %s" % [0.05 * i - from, from, ["x", "x z", "z", "-x z", "-x", "-x -z", "-z", "x -z"][j]])
				from = INF
				break
		if from > 0.0 and from < 0.9:
			out.append("open from %.2f on towards %s" % [from, ["x", "x z", "z", "-x z", "-x", "-x -z", "-z", "x -z"][j]])
	return "nothing in eight directions" if out.is_empty() else ", ".join(out.slice(0, 3))


func _drops() -> void:
	var found: Array = []
	for d: Dictionary in Audit.gathered(a.get("drops"), 3.0):
		var p: Vector3 = d["p"]
		var fine := false
		for e: Array in EDGES:
			var q := Plan.frame(e[0]).affine_inverse() * p
			fine = fine or (q.x > float(e[1]) and q.x < float(e[3]) and q.z > float(e[2]) and q.z < float(e[4]))
		if not fine:
			found.append("%s: %s m%s; %s" % [l(p), "for ever" if is_inf(d["fall"]) else "%.1f" % float(d["fall"]), (" (%d cells)" % int(d["n"])) if d.has("n") else "", _gap(p)])
	ok("no edge without a rail", found, 80)
	var lk: Array = []
	for d: Dictionary in Audit.gathered(a.get("leaks"), 6.0):
		var p: Vector3 = d["p"]
		var road := false
		for r: Rect2 in OUT.values():
			road = road or r.has_point(Vector2(p.x, p.z))
		if not road:
			lk.append(l(p))
	ok("nobody walks out of the citadel but by the gate", lk, 20)
