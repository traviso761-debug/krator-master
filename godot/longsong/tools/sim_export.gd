extends SceneTree
## THE HOUSE AS ITS PEOPLE KNOW IT: every floor one can get to, thinned to a web of places some two or three metres apart with straight ways between them, and on that
## web everything the builders recorded: where one sits, stands, kneels and lies (`places()`), and what holds goods (`stores()`). The residents' simulation
## (ls_sim_plan.gd) reads nothing else of the building, so when a wall moves this is run again and everybody knows.
##
##   python3 tools/harness.py lock --desc "longsong: the web of ways" --priority --lane auto --stall 30 -- godot --headless --audio-driver Dummy --path godot \
##       --script res://longsong/tools/sim_export.gd -- [--zones=a,b] [--to=res://longsong/data/walk.json]
##
## How the web is made. The floors are flooded as the walk test floods them (krator/walk_audit.gd). The places furthest from any wall come first, and each keeps its
## surroundings free of others: so in a passage they stand along the middle, and in a hall in open order. Two whose surroundings touch are joined: by a straight way where
## a body can go straight and has a floor under it all along, or else by as many places in between as it takes. So whoever walks from one to the next walks through
## nothing, and stands on the floor the whole way, stairs included.
const Audit := preload("res://krator/walk_audit.gd")
const House := preload("res://longsong/ls_plan.gd")
const P := preload("res://longsong/ls_parts.gd")
const STEP := 0.25
const EACH := 11                # so many cells round a place are its own
const WIDE := 12                # how far off a wall is still asked, in cells

var host: Node3D
var frames := 0
var a: RefCounted
var pos: PackedVector3Array
var nb := PackedInt32Array()
var clear := PackedInt32Array()
var nodes := PackedInt32Array()          # node -> its cell
var node_of := {}                        # cell -> node
var edges := {}                          # "lo * 2^20 + hi" -> [lo, hi, metres]
var region := PackedInt32Array()
var par := PackedInt32Array()
var lost := {}                           # what nobody gets to: its name -> where


func _initialize() -> void:
	host = (load("res://longsong.tscn") as PackedScene).instantiate()
	(host.get("_opt") as Dictionary)["gi"] = false
	host.set("enable_crowd", false)
	root.add_child(host)


func _physics_process(_d: float) -> bool:
	frames += 1
	if frames < 4:      # (bodies are in the physics from the second frame on)
		return false
	_work()
	quit()
	return true


func _stands(n: Node) -> bool:
	return str(n.name).begins_with("Trap") or str(n.name).contains("_Trap")


func _work() -> void:
	var t0 := Time.get_ticks_msec()
	var zones: Dictionary = host.get("zones")
	a = Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state, {"step": STEP})
	for nm: String in ["Person*", "OpenGround"]:
		for b: Node in root.find_children(nm, "StaticBody3D", true, false):
			(a.get("skip") as Array).append((b as StaticBody3D).get_rid())
	a.call("skip_moving", root, _stands)
	var rooms: Array = host.get("rooms")
	var by := {}
	for q: Dictionary in rooms:
		q["more"] = []
		by[q["id"]] = q
	for k: Dictionary in House.LINKS:      # (a gallery over its own court has its stair in the wall round both)
		if k["kind"] == "stair" and by.has(k["a"]) and by.has(k["b"]) and by[k["a"]]["wp"] == by[k["b"]]["wp"]:
			for id: String in [k["a"], k["b"]]:
				(by[id]["more"] as Array).append_array(Geometry2D.offset_polygon(by[id]["wp"], 2.2))
	a.set("inside", Audit.in_plan(rooms, House.LINKS, 0.6, 4.2))
	var first: Array = []
	for id: String in zones:
		if (zones[id] as Node).has_meta("start"):
			first.append(_w(id, (zones[id] as Node).get_meta("start")[0]))
	a.call("flood", first, 4000000)
	pos = a.get("pos")
	var n := pos.size()
	print("WEB %d cells, %d m2, in %.1f s" % [n, n / 16, (Time.get_ticks_msec() - t0) / 1000.0])
	if n == 0:
		return
	_cells(n)
	_choose(n)
	var own := nodes.size()
	_join(n)
	print("WEB %d places in open order and %d between them, %d ways, %.1f s" % [own, nodes.size() - own, edges.size(), (Time.get_ticks_msec() - t0) / 1000.0])
	var out := {"what": "the ways through Longsong (tools/sim_export.gd made it: run that, do not edit this)", "zones": zones.keys()}
	var places := _places(zones)
	var stores := _stores(zones)
	_carried(zones)
	# which room each is in, and what is in one piece with what
	var ids: Array = []
	var at := {}
	for q: Dictionary in rooms:
		at[q["id"]] = ids.size()
		ids.append(q["id"])
	var comp := _pieces()
	var nn: Array = []
	for j in nodes.size():
		var p := pos[nodes[j]]
		nn.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01), snappedf(clear[nodes[j]] * STEP, 0.01), _room_at(rooms, at, p)])
	var ee: Array = []
	for k: int in edges:
		var e: Array = edges[k]
		ee.append([e[0], e[1]] + ([e[3]] if e.size() > 3 else []))
	out["rooms"] = ids
	out["nodes"] = nn
	out["edges"] = ee
	out["places"] = places
	out["stores"] = stores
	var sizes := {}
	for c: int in comp:
		sizes[c] = int(sizes.get(c, 0)) + 1
	var big: Array = sizes.values()
	big.sort()
	big.reverse()
	print("WEB in %d pieces: %s" % [big.size(), str(big.slice(0, 12))])
	for c: int in sizes:
		if int(sizes[c]) < int(big[0]) and int(sizes[c]) > 6:
			var j := comp.find(c)
			print("WEB   %d places by themselves round %s (%s)" % [sizes[c], str(pos[nodes[j]].snapped(Vector3.ONE * 0.1)), ids[nn[j][4]] if int(nn[j][4]) >= 0 else "outside"])
	var to := "res://longsong/data/walk.json"
	for s: String in OS.get_cmdline_user_args():
		if s.begins_with("--to="):
			to = s.trim_prefix("--to=")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(to.get_base_dir()))
	var f := FileAccess.open(to, FileAccess.WRITE)
	f.store_string(_lines(out))
	f.close()
	print("WEB written to %s in %.1f s" % [to, (Time.get_ticks_msec() - t0) / 1000.0])


func _w(zone: String, p: Vector3) -> Vector3:
	return ((host.get("frames") as Dictionary)[zone] as Transform3D) * p


## who lies beside whom, and how far it is to where one cannot go
func _cells(n: int) -> void:
	var star: AStar3D = a.get("star")
	nb.resize(n * 4)
	nb.fill(-1)
	clear.resize(n)
	clear.fill(-1)
	var q := PackedInt32Array()
	for i in n:
		var k := i * 4
		for j: int in star.get_point_connections(i):
			if k < i * 4 + 4:
				nb[k] = j
				k += 1
		if k < i * 4 + 4:
			clear[i] = 0
			q.append(i)
	var h := 0
	while h < q.size():
		var i := q[h]
		h += 1
		for k in range(i * 4, i * 4 + 4):
			var j := nb[k]
			if j >= 0 and clear[j] < 0:
				clear[j] = clear[i] + 1
				q.append(j)
	for i in n:
		if clear[i] < 0:
			clear[i] = WIDE


## the places: the furthest from any wall first
func _choose(n: int) -> void:
	var by: Array = []
	for l in WIDE + 1:
		by.append(PackedInt32Array())
	for i in n:
		by[mini(clear[i], WIDE)].append(i)
	var taken := PackedByteArray()
	taken.resize(n)
	var seen := PackedInt32Array()
	seen.resize(n)
	seen.fill(-1)
	var far := PackedInt32Array()
	far.resize(n)
	for l in range(WIDE, -1, -1):
		for i: int in by[l]:
			if taken[i] == 1:
				continue
			var id := _node(i)
			var q := PackedInt32Array([i])
			seen[i] = id
			far[i] = 0
			var h := 0
			while h < q.size():
				var c := q[h]
				h += 1
				taken[c] = 1
				if far[c] >= EACH:
					continue
				for k in range(c * 4, c * 4 + 4):
					var j := nb[k]
					if j >= 0 and seen[j] != id:
						seen[j] = id
						far[j] = far[c] + 1
						q.append(j)


func _node(cell: int) -> int:
	if node_of.has(cell):
		return node_of[cell]
	var id := nodes.size()
	nodes.append(cell)
	node_of[cell] = id
	return id


## every cell to its nearest place; and where two such surroundings touch, a way between the two
func _join(n: int) -> void:
	region.resize(n)
	region.fill(-1)
	par.resize(n)
	par.fill(-1)
	var far := PackedInt32Array()
	far.resize(n)
	var q := PackedInt32Array()
	for j in nodes.size():
		region[nodes[j]] = j
		q.append(nodes[j])
	var h := 0
	while h < q.size():
		var i := q[h]
		h += 1
		for k in range(i * 4, i * 4 + 4):
			var j := nb[k]
			if j >= 0 and region[j] < 0:
				region[j] = region[i]
				par[j] = i
				far[j] = far[i] + 1
				q.append(j)
	var best := {}
	for i in n:
		for k in range(i * 4, i * 4 + 4):
			var j := nb[k]
			if j < 0 or region[j] == region[i] or region[i] < 0 or region[j] < 0:
				continue
			var lo := mini(region[i], region[j])
			var hi := maxi(region[i], region[j])
			var key := lo << 21 | hi
			var c := far[i] + far[j]
			if not best.has(key) or c < int(best[key][0]):
				best[key] = [c, i, j] if region[i] == lo else [c, j, i]
	for key: int in best:
		var lo := key >> 21
		var hi := key & 0x1fffff
		if straight(pos[nodes[lo]], pos[nodes[hi]]):
			_edge(lo, hi)
			continue
		var chain := PackedInt32Array()
		var c: int = best[key][1]
		while c >= 0:
			chain.append(c)
			c = par[c]
		chain.reverse()
		c = best[key][2]
		while c >= 0:
			chain.append(c)
			c = par[c]
		_string(chain)


## a string drawn tight through a row of cells: a place wherever it bends
func _string(chain: PackedInt32Array) -> int:
	var i := 0
	var last := chain.size() - 1
	var was := _node(chain[0])
	while i < last:
		var j := last
		while j > i + 1 and not straight(pos[chain[i]], pos[chain[j]]):
			j = i + maxi(1, (j - i) * 2 / 3)
		# (one that is there already, a hand's breadth beside it, will do)
		var id := -1
		if j < last:
			for k in range(chain[j] * 4, chain[j] * 4 + 4):
				if nb[k] >= 0 and node_of.has(nb[k]) and int(node_of[nb[k]]) != was and straight(pos[chain[i]], pos[nb[k]]) and straight(pos[nb[k]], pos[chain[mini(j + 1, last)]]):
					id = node_of[nb[k]]
		if id < 0:
			id = _node(chain[j])
		_edge(was, id)
		was = id
		i = j
	return was


func _edge(i: int, j: int, kind := "") -> void:
	if i == j:
		return
	var key := mini(i, j) << 21 | maxi(i, j)
	if edges.has(key):
		return
	var e: Array = [mini(i, j), maxi(i, j), pos[nodes[i]].distance_to(pos[nodes[j]])]
	if kind != "":
		e.append(kind)
	edges[key] = e


## can a body go straight from the one to the other, and has it the floor under it all the way
func straight(p: Vector3, q: Vector3) -> bool:
	var d := p.distance_to(q)
	if d < 0.02:
		return true
	var n := int(ceilf(d / 0.2))
	for i in range(1, n):
		var m := p.lerp(q, float(i) / n)
		var f: Dictionary = a.call("floor_at", m.x, m.z, m.y, 0.45, 0.45)
		if f.is_empty() or absf(float(f["y"]) - m.y) > 0.13:
			return false
	return (a.call("sweep", p, q, 0.24, 0.44, 1.64) as Dictionary).is_empty()


## the way on to the web from where somebody sits or stands: [the place, or -1; the cell beside it]
## where one stands on what is no floor, and steps down to it from the nearest there is (the sand of the Garden lies a step under its boards): id -> metres
const FROM_THE_EDGE := {"gar.rakes": 4.6}

func _on(at: Vector3, look: Vector3, sits: bool, what: String) -> Array:
	var best := -1
	var bd := 1e9
	# (what stands on a shelf is taken from the floor under it; to the upper rows of a tier one climbs over the lower)
	var tries: Array = [[0.0, 1.7 if sits else 1.1], [0.9, 1.7 if sits else 1.1], [1.8, 1.7 if sits else 1.1]]
	if sits and not what.begins_with("the store"):
		tries = [[0.0, 1.7], [0.7, 2.4], [1.3, 3.4]]
	elif FROM_THE_EDGE.has(what.get_slice(" ", 0)):
		tries = [[0.0, float(FROM_THE_EDGE[what.get_slice(" ", 0)])]]
	for q: Array in tries:
		var down: float = q[0]
		for c: int in (a.call("around", at - Vector3(0, down, 0), float(q[1]), 0.95) as PackedInt32Array):
			var v := pos[c] - at
			v.y = 0.0
			var d := v.length()
			if sits and d > 0.05:
				d += 0.35 * (1.0 - v.normalized().dot(look))      # (one gets up to the front)
			if d < bd:
				bd = d
				best = c
		if best >= 0 or (not sits and not what.begins_with("the store")):
			break
	if best < 0:
		if not lost.has(what):
			lost[what] = []
		(lost[what] as Array).append(at.snapped(Vector3.ONE * 0.01))
		return [-1, -1]
	var r := region[best]
	if r >= 0 and straight(pos[nodes[r]], pos[best]):
		return [r, best]
	var chain := PackedInt32Array()
	var c := best
	while c >= 0:
		chain.append(c)
		c = par[c]
	chain.reverse()
	return [_string(chain), best]


func _places(zones: Dictionary) -> Array:
	var out: Array = []
	var count := {}
	for id: String in zones:
		var s: Script = (host.get("its_builders") as Dictionary)[id] if (host.get("its_builders") as Dictionary)[id] is Script else load((host.get("its_builders") as Dictionary)[id])
		if not _has(s, "places"):
			print("WEB   %s has no places()" % id)
			continue
		for q: Dictionary in s.call("places"):
			var sits := str(q.get("pose", "stand")) != "stand"
			var x: Transform3D = (host.get("frames") as Dictionary)[id]
			if q.has("on"):
				for m: Node in (zones[id] as Node).find_children(str(q["on"]), "Node3D", true, false):
					x = (m as Node3D).global_transform
			var at: Array = []
			for e: Array in q["at"]:
				var p := x * Vector3(e[0], e[1], e[2])
				var yaw := P.face(float(e[3])) + x.basis.get_euler().y
				var on := _on(p, Vector3(sin(yaw), 0, cos(yaw)), sits, "%s (%s)" % [q["id"], q.get("name", "")])
				if int(on[0]) < 0:
					continue
				var row: Array = [snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001), snappedf(wrapf(yaw, -PI, PI), 0.001), on[0]]
				var v := pos[on[1]]
				if Vector2(v.x - p.x, v.z - p.z).length() > 0.30 or absf(v.y - p.y) > 0.12:
					row.append_array([snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)])
				at.append(row)
			if at.is_empty():
				continue
			var o := {"id": q["id"], "zone": id, "room": q["room"], "name": q.get("name", ""), "acts": q["acts"], "work": q.get("work", ""), "pose": q.get("pose", "stand"), "h": q.get("h", 0.0), "at": at}
			if q.has("on"):
				o["on"] = q["on"]
			out.append(o)
			for act: String in q["acts"]:
				count[act] = int(count.get(act, 0)) + at.size()
	print("WEB %d groups of places: %s" % [out.size(), str(count)])
	return out


func _stores(zones: Dictionary) -> Array:
	var out: Array = []
	var kg := {}
	for id: String in zones:
		var s: Script = (host.get("its_builders") as Dictionary)[id] if (host.get("its_builders") as Dictionary)[id] is Script else load((host.get("its_builders") as Dictionary)[id])
		if not _has(s, "stores"):
			continue
		for q: Dictionary in s.call("stores"):
			var p := _w(id, Vector3(q["p"][0], q["p"][1], q["p"][2]))
			var on := _on(p, Vector3.ZERO, true, "the store %s" % q["id"])
			var o := q.duplicate()
			o["zone"] = id
			o["p"] = [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)]
			o["node"] = on[0]
			if int(on[1]) >= 0:
				var v := pos[on[1]]
				o["by"] = [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)]
			out.append(o)
			kg[q["good"]] = snappedf(float(kg.get(q["good"], 0.0)) + float(q["kg"]), 0.1)
	print("WEB %d stores: %s" % [out.size(), str(kg)])
	for what: String in lost:
		print("WEB   nobody gets to %d of %s, as at %s" % [(lost[what] as Array).size(), what, str(lost[what][0])])
	return out


## where one is carried, or climbs what is no floor: a way as well
func _carried(zones: Dictionary) -> void:
	for id: String in zones:
		var s: Script = (host.get("its_builders") as Dictionary)[id] if (host.get("its_builders") as Dictionary)[id] is Script else load((host.get("its_builders") as Dictionary)[id])
		for q: Array in s.get_script_constant_map().get("RIDES", []):
			var i := _on(_w(id, q[1]), Vector3.ZERO, false, q[0])
			var j := _on(_w(q[3] if q.size() > 3 else id, q[2]), Vector3.ZERO, false, q[0])
			if int(i[0]) >= 0 and int(j[0]) >= 0:
				_edge(i[0], j[0], "ladder")


func _has(s: Script, nm: String) -> bool:
	for m: Dictionary in s.get_script_method_list():
		if m["name"] == nm:
			return true
	return false


func _room_at(rooms: Array, at: Dictionary, p: Vector3) -> int:
	var q := Vector2(p.x, p.z)
	var best := -1
	var by := 0.7
	var on := -1
	var up := 1e9
	for r: Dictionary in rooms:
		if p.y < float(r["y0"]) - 2.2 or p.y > float(r["y1"]):
			continue
		if Geometry2D.is_point_in_polygon(q, r["wp"]):      # (of two that lie over each other the one whose floor is next below)
			var h := p.y - float(r["y0"])
			if h < -0.6:
				h = 20.0 - h
			if h < up:
				up = h
				on = at[r["id"]]
			continue
		if on >= 0:
			continue
		var poly: PackedVector2Array = r["wp"]
		for j in poly.size():
			var d := Geometry2D.get_closest_point_to_segment(q, poly[j], poly[(j + 1) % poly.size()]).distance_to(q)
			if d < by:
				by = d
				best = at[r["id"]]
	return on if on >= 0 else best


func _pieces() -> PackedInt32Array:
	var of := PackedInt32Array()
	of.resize(nodes.size())
	for i in of.size():
		of[i] = i
	var up := func(i: int) -> int:
		while of[i] != i:
			i = of[i]
		return i
	for k: int in edges:
		var i: int = up.call(edges[k][0])
		var j: int = up.call(edges[k][1])
		if i != j:
			of[maxi(i, j)] = mini(i, j)
	for i in of.size():
		of[i] = up.call(i)
	return of


## one row to a line, so that a change can be read
func _lines(d: Dictionary) -> String:
	var out := PackedStringArray()
	for k: String in d:
		if d[k] is Array and (d[k] as Array).size() > 0 and ((d[k] as Array)[0] is Dictionary):
			out.append("%s: [\n%s\n]" % [JSON.stringify(k), ",\n".join(PackedStringArray((d[k] as Array).map(func(e: Variant) -> String: return JSON.stringify(e))))])
		elif d[k] is Array and (d[k] as Array).size() > 0 and ((d[k] as Array)[0] is Array):
			var rows := PackedStringArray()
			var line := PackedStringArray()
			for e: Variant in d[k]:
				line.append(JSON.stringify(e))
				if line.size() == 40:
					rows.append(",".join(line))
					line.clear()
			if not line.is_empty():
				rows.append(",".join(line))
			out.append("%s: [\n%s\n]" % [JSON.stringify(k), ",\n".join(rows)])
		else:
			out.append("%s: %s" % [JSON.stringify(k), JSON.stringify(d[k])])
	return "{\n" + ",\n".join(out) + "\n}\n"
