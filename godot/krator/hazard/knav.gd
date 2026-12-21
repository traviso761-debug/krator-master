class_name KNav
extends RefCounted
## A side's navigation mesh round a fight (core/hazard/GODOT.md, "Navigation"): baked by Godot's navigation server from
## the ground, every ruin's standing floor pieces and flights (so a tower's storeys are walkable mesh, and the way up is the
## stair), with obstacles cut out: the ruins' walls and columns, the hazards the side knows to avoid (a weak floor only on
## its own storey), and the taboo areas that bar the side's people. A known hazard whose nav says hard going (mud, rubble,
## a heat's reach) costs more to cross, as Godot's travel_cost would. The path is searched here, A* over the baked polygons
## and a funnel pulled through their shared edges, so it runs the same headless (the server's own map only syncs on a
## physics frame, and a test steps a fight inside one).
##
##   var nav := KNav.new()
##   nav.bake(hazards, ruins, ground_y, Rect2(x, z, w, d), known, who)   who: the side's culture or faction ("" none)
##   nav.path(from, to) -> [Vector3...] ending at `to`, or [] when either end is off the mesh or nothing joins them

const CELL := 0.25
const CELL_H := 0.1
const AGENT_R := 0.5         # (a whole number of cells: the baker ceils 0.4 to 0.5 anyway, with a warning each bake)
const AGENT_H := 1.7
const CLIMB := 0.7
const SLOPE := 50.0
const GROUND_STEP := 2.0

var verts := PackedVector3Array()
var polys: Array = []          # [PackedInt32Array]
var cost := PackedFloat32Array()
var centre := PackedVector3Array()
var adj: Array = []            # poly -> [[other poly, v0, v1]] (the shared edge's vertex indices)
var rect := Rect2()
var key := ""
var baked_at := -INF
var bake_ms := 0.0


static func _tri(out: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3) -> void:
	# (the winding the generator reads as walkable: (b - a) x (c - a) pointing down, as a plain ground quad gives it)
	if (b - a).cross(c - a).y > 0.0:
		out.append_array([a, c, b])
	else:
		out.append_array([a, b, c])


static func _outline_world(shape: Dictionary, at: Vector3, ry: float) -> PackedVector3Array:
	var P := KHazardLook.outline(shape)
	var out := PackedVector3Array()
	var c := cos(ry)
	var s := sin(ry)
	for q: Vector2 in P:
		# (KHazard's local frame: lx = dx c - dz s, lz = dx s + dz c; back to the world)
		out.append(Vector3(at.x + q.x * c + q.y * s, at.y, at.z - q.x * s + q.y * c))
	return out


var baking := false             # an async bake under way (the last mesh answers until it lands)


## bake the side's mesh. async: the server bakes it on a worker (the game: no hitch); the last mesh answers meanwhile.
## Not async (a test, a headless run with no frames to land it in): baked here and now
func bake(hz: KHazardSet, ruins: Array, ground: Callable, p_rect: Rect2, known: Dictionary, who: Variant = "", async: bool = false,
		solids: KTownSolids = null) -> void:
	var t0 := Time.get_ticks_usec()
	rect = p_rect
	var src := NavigationMeshSourceGeometryData3D.new()
	var faces := PackedVector3Array()
	# the ground, a grid of quads on its heights (one quad when it is flat: the yard, a plaza)
	var nx := maxi(1, int(ceil(rect.size.x / GROUND_STEP)))
	var nz := maxi(1, int(ceil(rect.size.y / GROUND_STEP)))
	var gy := func(x: float, z: float) -> float: return float(ground.call(x, z)) if ground.is_valid() else 0.0
	var lo_y := INF
	var hi_y := -INF
	var flat := true
	var y00: float = gy.call(rect.position.x, rect.position.y)
	for j in nz + 1:
		for i in nx + 1:
			if absf(float(gy.call(rect.position.x + i * GROUND_STEP, rect.position.y + j * GROUND_STEP)) - y00) > 0.02:
				flat = false
				break
		if not flat:
			break
	if flat:
		var e := rect.end
		_tri(faces, Vector3(rect.position.x, y00, rect.position.y), Vector3(e.x, y00, rect.position.y), Vector3(e.x, y00, e.y))
		_tri(faces, Vector3(rect.position.x, y00, rect.position.y), Vector3(e.x, y00, e.y), Vector3(rect.position.x, y00, e.y))
		lo_y = y00
		hi_y = y00
		nz = 0
	for j in nz:
		for i in nx:
			var x0 := rect.position.x + i * GROUND_STEP
			var z0 := rect.position.y + j * GROUND_STEP
			var a := Vector3(x0, gy.call(x0, z0), z0)
			var b := Vector3(x0 + GROUND_STEP, gy.call(x0 + GROUND_STEP, z0), z0)
			var c := Vector3(x0 + GROUND_STEP, gy.call(x0 + GROUND_STEP, z0 + GROUND_STEP), z0 + GROUND_STEP)
			var d := Vector3(x0, gy.call(x0, z0 + GROUND_STEP), z0 + GROUND_STEP)
			_tri(faces, a, b, c)
			_tri(faces, a, c, d)
			lo_y = minf(lo_y, minf(a.y, c.y))
			hi_y = maxf(hi_y, maxf(a.y, c.y))
	# the ruins: their standing floor pieces and flights; their walls and columns in the way
	for r_v: Variant in ruins:
		var r := r_v as KRuin
		if r == null or not is_instance_valid(r):
			continue
		var xf := r.global_transform if r.is_inside_tree() else r.transform
		for pc: Dictionary in r.pieces:
			if String(pc["state"]) != "intact":
				continue
			var pts: PackedVector2Array = pc["pts"]
			var y := float(pc["y"]) - (KRuin.SAG if bool(pc["weak"]) else 0.0)
			var w0 := xf * Vector3(pts[0].x, y, pts[0].y)
			for i in range(1, pts.size() - 1):
				_tri(faces, w0, xf * Vector3(pts[i].x, y, pts[i].y), xf * Vector3(pts[i + 1].x, y, pts[i + 1].y))
			hi_y = maxf(hi_y, w0.y)
		if not r.down:
			for fl: Dictionary in r.ramps:
				var a2: Vector3 = fl["a"]
				var b2: Vector3 = fl["b"]
				var dir := Vector3(b2.x - a2.x, 0.0, b2.z - a2.z).normalized()
				var side := Vector3(-dir.z, 0.0, dir.x) * float(fl["w"]) * 0.5
				var q := [xf * (a2 - side), xf * (b2 - side), xf * (b2 + side), xf * (a2 + side)]
				_tri(faces, q[0], q[1], q[2])
				_tri(faces, q[0], q[2], q[3])
			for mi_v: Variant in r.columns + r.walls:
				var mi := mi_v as MeshInstance3D
				if mi == null or not (mi.mesh is BoxMesh):
					continue
				var sz: Vector3 = (mi.mesh as BoxMesh).size
				var wx := xf * mi.transform
				var corners := PackedVector3Array()
				for k: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
					corners.append(wx * Vector3(sz.x * 0.5 * k[0], -sz.y * 0.5, sz.z * 0.5 * k[1]))
				src.add_projected_obstruction(corners, (wx * Vector3(0.0, -sz.y * 0.5, 0.0)).y - 0.2, sz.y + 0.4, false)
	# (a ruin's fallen pieces taller than a step, standing or down: krator/destruct's KDestructible.nav_blocks; a KRuin
	# has none)
	for r_v2: Variant in ruins:
		if r_v2 is Object and is_instance_valid(r_v2) and (r_v2 as Object).has_method("nav_blocks"):
			for nb_v: Variant in (r_v2 as Object).call("nav_blocks"):
				var nb: Array = nb_v
				src.add_projected_obstruction(nb[0], float(nb[1]), float(nb[2]), false)
	# a town's solids in the box (krator/combat/ktown_solids.gd: its houses, walls and furniture, from its records), each
	# kept off by the agent's radius
	if solids != null:
		for S_v: Variant in solids.in_rect(rect):
			var S: Dictionary = S_v
			var outl := PackedVector3Array()
			for q: Vector2 in (S["pts"] as PackedVector2Array):
				outl.append(Vector3(q.x, float(S["y0"]), q.y))
			src.add_projected_obstruction(outl, float(S["y0"]), float(S["y1"]) - float(S["y0"]), false)
	src.add_faces(faces, Transform3D.IDENTITY)
	# what the side knows to avoid, and where its people will not go (kept off by the agent's radius); what it knows to be
	# hard going cut out and laid back as polygons of their own, costed (the travel_cost of a region of its own)
	var zones: Array = []
	if hz != null:
		for rec_v: Variant in hz.records:
			var rec: Dictionary = rec_v
			if not known.has(String(rec["id"])):
				continue
			var n := KHazard.nav(rec)
			var h := KHazard.of(rec)
			var at := KHazard._at(rec)
			var outl := _outline_world(KHazard.shape(rec), at, float(KHazard._d(rec.get("ry"), 0.0)))
			if bool(n["avoid"]):
				if bool(h.get("floor", false)):
					src.add_projected_obstruction(outl, at.y - 0.6, 2.6, false)          # (only its own storey)
				else:
					src.add_projected_obstruction(outl, lo_y - 5.0, hi_y - lo_y + 60.0, false)
			elif float(n["travel"]) > 1.0 or float(n["enter"]) > 0.0:
				src.add_projected_obstruction(outl, lo_y - 5.0, hi_y - lo_y + 60.0, true)
				zones.append([outl, float(n["travel"]), float(n["enter"])])
		for t_v: Variant in hz.taboos:
			var tb: Dictionary = t_v
			var who_c: Variant = KHazardSet.who_of(who)
			if who_c == null:
				break
			var of: Variant = tb["taboo"].get("of")
			if of is Array and not (of as Array).has(who_c):
				continue
			var tat := Vector3(float(tb["at"][0]), float(tb["at"][1]), float(tb["at"][2]))
			src.add_projected_obstruction(_outline_world(KHazard.shape(tb), tat, float(KHazard._d(tb.get("ry"), 0.0))), lo_y - 5.0, hi_y - lo_y + 60.0, false)
	var nm := NavigationMesh.new()
	nm.cell_size = CELL
	nm.cell_height = CELL_H
	nm.agent_radius = AGENT_R
	nm.agent_height = AGENT_H
	nm.agent_max_climb = CLIMB
	nm.agent_max_slope = SLOPE
	nm.region_min_size = 1.0
	nm.filter_baking_aabb = AABB(Vector3(rect.position.x, lo_y - 2.0, rect.position.y), Vector3(rect.size.x, hi_y - lo_y + 8.0, rect.size.y))
	if async:
		baking = true
		NavigationServer3D.bake_from_source_geometry_data_async(nm, src, func() -> void:
			_finish(nm, zones, gy, hz, known)
			baking = false
			bake_ms = float(Time.get_ticks_usec() - t0) / 1000.0)
		return
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	_finish(nm, zones, gy, hz, known)
	bake_ms = float(Time.get_ticks_usec() - t0) / 1000.0


func _finish(nm: NavigationMesh, zones: Array, gy: Callable, hz: KHazardSet, known: Dictionary) -> void:
	verts = nm.get_vertices()
	polys = []
	for i in nm.get_polygon_count():
		polys.append(nm.get_polygon(i))
	# the hard-going zones back in their holes: a fan of triangles over each outline, on the ground, costed
	var zone_cost := {}
	for z_v: Variant in zones:
		var outl: PackedVector3Array = z_v[0]
		var c := Vector3.ZERO
		for q: Vector3 in outl:
			c += q
		c /= float(outl.size())
		var ci := verts.size()
		verts.append(Vector3(c.x, gy.call(c.x, c.z), c.z))
		var base := verts.size()
		for q: Vector3 in outl:
			verts.append(Vector3(q.x, gy.call(q.x, q.z), q.z))
		for k in outl.size():
			zone_cost[polys.size()] = float(z_v[1]) + float(z_v[2]) * 0.1
			polys.append(PackedInt32Array([ci, base + (k + 1) % outl.size(), base + k]))
	_link(hz, known, zone_cost)


## the polygons' centres, costs and shared edges (by vertex index, and by position where a tile's seam split them)
func _link(hz: KHazardSet, known: Dictionary, zone_cost: Dictionary = {}) -> void:
	centre.resize(polys.size())
	cost.resize(polys.size())
	adj = []
	var edges := {}
	for i in polys.size():
		var P: PackedInt32Array = polys[i]
		var c := Vector3.ZERO
		for vi: int in P:
			c += verts[vi]
		c /= maxf(1.0, float(P.size()))
		centre[i] = c
		var k := 1.0
		if zone_cost.has(i):
			k = float(zone_cost[i])
		elif hz != null and not known.is_empty():
			k = hz.cost_at(c + Vector3(0.0, 0.1, 0.0), known)
			if is_inf(k):
				k = 50.0
		cost[i] = k
		adj.append([])
		for e in P.size():
			var a := P[e]
			var b := P[(e + 1) % P.size()]
			var ka := _vkey(verts[a])
			var kb := _vkey(verts[b])
			var ek := ka + "|" + kb if ka < kb else kb + "|" + ka
			if edges.has(ek):
				for o_v: Variant in edges[ek]:
					var o: Array = o_v
					(adj[i] as Array).append([o[0], a, b])
					(adj[int(o[0])] as Array).append([i, o[1], o[2]])
				(edges[ek] as Array).append([i, a, b])
			else:
				edges[ek] = [[i, a, b]]


static func _vkey(v: Vector3) -> String:
	return "%d,%d,%d" % [roundi(v.x * 20.0), roundi(v.y * 2.0), roundi(v.z * 20.0)]


static func _in_poly2(pts: Array, x: float, z: float) -> bool:
	var c := false
	var j := pts.size() - 1
	for i in pts.size():
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[j]
		if (a.z > z) != (b.z > z) and x < (b.x - a.x) * (z - a.z) / (b.z - a.z) + a.x:
			c = not c
		j = i
	return c


## the polygon under p (the one whose plane is nearest p's height), -1 off the mesh
func locate(p: Vector3) -> int:
	var best := -1
	var bd := INF
	for i in polys.size():
		var P: PackedInt32Array = polys[i]
		var pts: Array = []
		for vi: int in P:
			pts.append(verts[vi])
		if not _in_poly2(pts, p.x, p.z):
			continue
		var dy := absf(centre[i].y - p.y)
		if dy < bd and dy < 2.0:
			bd = dy
			best = i
	if best < 0:
		# (just off the mesh: the agent's radius keeps it off walls and edges; the nearest polygon within a metre and a half)
		for i in polys.size():
			var d := Vector2(centre[i].x - p.x, centre[i].z - p.z).length() + absf(centre[i].y - p.y) * 3.0
			if d < bd and d < 4.0:
				bd = d
				best = i
	return best


func path(from: Vector3, to: Vector3) -> Array:
	if polys.is_empty():
		return []
	var s := locate(from)
	var g := locate(to)
	if s < 0 or g < 0:
		return []
	if s == g:
		return [to]
	# A* over the polygons
	var G := PackedFloat32Array()
	G.resize(polys.size())
	G.fill(INF)
	var came := PackedInt32Array()
	came.resize(polys.size())
	came.fill(-1)
	var via: Array = []
	via.resize(polys.size())
	var closed := PackedByteArray()
	closed.resize(polys.size())
	G[s] = 0.0
	var open: Array = [[0.0, s]]
	while not open.is_empty():
		var bi := 0
		for k in range(1, open.size()):
			if float(open[k][0]) < float(open[bi][0]):
				bi = k
		var cur := int(open[bi][1])
		open.remove_at(bi)
		if closed[cur] == 1:
			continue
		closed[cur] = 1
		if cur == g:
			break
		for e_v: Variant in adj[cur]:
			var e: Array = e_v
			var n := int(e[0])
			if closed[n] == 1:
				continue
			var ng := G[cur] + centre[cur].distance_to(centre[n]) * 0.5 * (cost[cur] + cost[n])
			if ng < G[n]:
				G[n] = ng
				came[n] = cur
				via[n] = [int(e[1]), int(e[2])]
				open.append([ng + centre[n].distance_to(centre[g]), n])
	if is_inf(G[g]):
		return []
	var chain: Array = []
	var c := g
	while c != s:
		chain.push_front([came[c], c, via[c]])
		c = came[c]
	# the portals, each edge's ends as the walker's left and right going through it
	var portals: Array = [[from, from]]
	for st_v: Variant in chain:
		var st: Array = st_v
		var a := verts[int(st[2][0])]
		var b := verts[int(st[2][1])]
		var go := centre[int(st[1])] - centre[int(st[0])]
		var crs := (b.x - a.x) * go.z - (b.z - a.z) * go.x
		portals.append([a, b] if crs > 0.0 else [b, a])
	portals.append([to, to])
	return _funnel(portals)


## the simple stupid funnel (Mononen): the shortest way through the portals on the plan, each corner at its vertex's height
static func _funnel(portals: Array) -> Array:
	var out: Array = []
	var apex: Vector3 = portals[0][0]
	var left: Vector3 = portals[0][0]
	var right: Vector3 = portals[0][1]
	var ai := 0
	var li := 0
	var ri := 0
	var area := func(a: Vector3, b: Vector3, c: Vector3) -> float: return (c.x - a.x) * (b.z - a.z) - (b.x - a.x) * (c.z - a.z)
	var i := 1
	var guard := 0
	while i < portals.size() and guard < 4000:
		guard += 1
		var pl: Vector3 = portals[i][0]
		var pr: Vector3 = portals[i][1]
		if float(area.call(apex, right, pr)) <= 0.0:
			if apex.is_equal_approx(right) or float(area.call(apex, left, pr)) > 0.0:
				right = pr
				ri = i
			else:
				out.append(left)
				apex = left
				ai = li
				left = apex
				right = apex
				li = ai
				ri = ai
				i = ai + 1
				continue
		if float(area.call(apex, left, pl)) >= 0.0:
			if apex.is_equal_approx(left) or float(area.call(apex, right, pl)) < 0.0:
				left = pl
				li = i
			else:
				out.append(right)
				apex = right
				ai = ri
				left = apex
				right = apex
				li = ai
				ri = ai
				i = ai + 1
				continue
		i += 1
	var last: Vector3 = portals[portals.size() - 1][0]
	if out.is_empty() or not (out[out.size() - 1] as Vector3).is_equal_approx(last):
		out.append(last)
	return out
