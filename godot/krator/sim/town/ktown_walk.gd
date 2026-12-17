extends RefCounted
## A town's walk graph (RECONCILE.md step 5): its nodes and ways, the routes on them, the route cache and the walk
## between places. Taken from Longsong's AStar3D and grid index (ov_monastery_sim.gd), with Battered Port's edge kinds and
## costs (stair, tunnel, hoist), its next-hop trees and its pieces joined (bp_sim_layer.gd), Esper's lane search from a
## home (es_sim_layer.gd `_nav_dist_from`) and route search, and Skywatch's road-only routes and named nodes. Plain data and
## pure rules: nothing here touches a node or draws a random number.
##
##   const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
##   var walk := KTownWalk.new(40.0)              # the grid's cell, metres (the nearest search and the merge use it)
##
## A NODE is an id (0, 1, ...) with a position (a Vector3: a town laid on the flat keeps y 0 and its height elsewhere), a
## tag (a tier, a side of the wall, "road": what `nearest` filters by), an optional key (Skywatch's named nodes) and a
## disabled flag (Longsong's aisle cells under a converted room's new piece).
## An EDGE is [j, cost, kind] in both nodes' lists (`adj`): the cost is its length unless the town gives one (a stair's
## climb, a hoist's ride), the kind is "walk" unless it says ("stair", "tunnel", "road", "hoist:<i>").
##
## ROUTES. `route_ids(a, b)` is the cheapest way from node a to node b, cached by the pair (and the kinds it is held to):
## on a native graph (Longsong: every edge its length) AStar3D does it; otherwise A* in script, with the open list kept in
## the order nodes were reached (Esper's and Skywatch's search, so their routes are the ones they walked before).
## `tree_to(t)` is the cheapest next hop toward t from every node (Battered Port: many walkers to one place), cached;
## `dist_from(n)` the cost from n to every node (Esper: a home's lanes to every works).
##
## WALKS BETWEEN PLACES. `pair_m(ka, kb, ...)` is the metres from a place's door to another's by the route, cached by the
## pair of keys (no shorter than the straight line); `walk_len` the same between two points by given nodes (Longsong).

const INF_D := 1.0e18

var pos := PackedVector3Array()
var tag := PackedStringArray()
var adj: Array = []                     # per node: Array of [j, cost, kind]
var disabled := PackedByteArray()
var key_id := {}                        # key -> id
var key_of := PackedStringArray()       # id -> key ("" for none)
var cell := 8.0
var native := false                     # AStar3D routes (every edge its own length)
var reopen := false                     # the script A* takes a closed node back when a cheaper way to it turns up (Esper's
                                        # search: by rounding, two ways of one length differ in their last bit)
var h_flat := false                     # the script A* guesses the way left by the distance on the flat (a graph whose
                                        # lifts cost their ride's time, less than their height: Girder's capstan lifts)
var astar: AStar3D = null

var _grid := {}                         # Vector2i cell -> PackedInt32Array of node ids
var _cmin := Vector2i(1 << 30, 1 << 30)  # the grid's bounds, in cells
var _cmax := Vector2i(-(1 << 30), -(1 << 30))
var _routes := {}
var _trees := {}
var _pairs := {}
var _near := {}
var metrics := {"routes": 0, "route_fail": 0, "trees": 0}


func _init(cell_m: float = 8.0, use_native: bool = false) -> void:
	cell = maxf(0.5, cell_m)
	native = use_native
	if native:
		astar = AStar3D.new()


func size() -> int:
	return pos.size()


func _cell(p: Vector3) -> Vector2i:
	return Vector2i(int(floor(p.x / cell)), int(floor(p.z / cell)))


## a node at `p`; returns its id
func add(p: Vector3, t: String = "", key: String = "") -> int:
	var nid := pos.size()
	pos.append(p)
	tag.append(t)
	adj.append([])
	disabled.append(0)
	key_of.append(key)
	if key != "":
		key_id[key] = nid
	var c := _cell(p)
	var cl: PackedInt32Array = _grid.get(c, PackedInt32Array())
	cl.append(nid)
	_grid[c] = cl
	_cmin = Vector2i(mini(_cmin.x, c.x), mini(_cmin.y, c.y))
	_cmax = Vector2i(maxi(_cmax.x, c.x), maxi(_cmax.y, c.y))
	if native:
		astar.add_point(nid, p)
	return nid


## the node within `r` of `p` (the lowest id, as a scan in order finds it; of the same tag when `same_tag`), else a new one
func add_merged(p: Vector3, r: float, t: String = "", same_tag: bool = false) -> int:
	var hit := within(p, r, t if same_tag else "", same_tag)
	return hit if hit >= 0 else add(p, t)


## the lowest id within `r` of `p` (horizontal distance), of tag `t` when `need_tag`; -1 when none
## (distances in the vectors' own precision, as the towns' scans did: a point at the merge radius merges as it did there)
func within(p: Vector3, r: float, t: String = "", need_tag: bool = false) -> int:
	var c := _cell(p)
	var p2 := Vector2(p.x, p.z)
	var rr := int(ceil(r / cell))
	var r2 := r * r
	var best := -1
	for dx in range(-rr, rr + 1):
		for dz in range(-rr, rr + 1):
			var cl: Variant = _grid.get(c + Vector2i(dx, dz), null)
			if cl == null:
				continue
			for i: int in (cl as PackedInt32Array):
				if (best < 0 or i < best) and (not need_tag or tag[i] == t):
					var w := pos[i]
					if Vector2(w.x, w.z).distance_squared_to(p2) < r2:
						best = i
	return best


## every node within `r` of `p` (horizontal distance), by id
func around(p: Vector3, r: float) -> PackedInt32Array:
	var c := _cell(p)
	var p2 := Vector2(p.x, p.z)
	var rr := int(ceil(r / cell))
	var r2 := r * r
	var out: Array = []
	for dx in range(-rr, rr + 1):
		for dz in range(-rr, rr + 1):
			var cl: Variant = _grid.get(c + Vector2i(dx, dz), null)
			if cl == null:
				continue
			for i: int in (cl as PackedInt32Array):
				var w := pos[i]
				if Vector2(w.x, w.z).distance_squared_to(p2) < r2:
					out.append(i)
	out.sort()
	return PackedInt32Array(out)


func id(key: String) -> int:
	return int(key_id.get(key, -1))


func set_tag(i: int, t: String) -> void:
	tag[i] = t


func set_disabled(i: int, on: bool = true) -> void:
	disabled[i] = 1 if on else 0
	if native:
		astar.set_point_disabled(i, on)
	clear_cache()


## joins a and b both ways (nothing when a is b, either is not a node, or they are joined already unless `dup`: Skywatch
## lays a road and a path between the same two nodes)
func link(a: int, b: int, kind: String = "walk", cost: float = -1.0, dup: bool = false) -> void:
	if a == b or a < 0 or b < 0 or a >= pos.size() or b >= pos.size():
		return
	if not dup:
		for e: Array in adj[a]:
			if int(e[0]) == b:
				return
	var d: float = pos[a].distance_to(pos[b]) if cost < 0.0 else cost
	(adj[a] as Array).append([b, d, kind])
	(adj[b] as Array).append([a, d, kind])
	if native and not astar.are_points_connected(a, b):
		astar.connect_points(a, b, true)
	clear_cache()


## a line of points laid as a way: each stretch cut into ceil(length / step) and its points merged within `merge_r` (Esper's
## and Erewhon's streets), joined in order; returns the ids
func add_line(pts: Array, step: float, merge_r: float = 3.0, t: String = "", kind: String = "walk") -> Array:
	var ids: Array = []
	if pts.is_empty():
		return ids
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var n: int = maxi(1, int(ceil(Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z)) / step)))
		for k in range(n):
			ids.append(add_merged(a.lerp(b, float(k) / n), merge_r, t))
	ids.append(add_merged(pts[-1] as Vector3, merge_r, t))
	for i in range(ids.size() - 1):
		link(int(ids[i]), int(ids[i + 1]), kind)
	return ids


func edge_kind(a: int, b: int) -> String:
	for e: Array in adj[a]:
		if int(e[0]) == b:
			return str(e[2])
	return "walk"


func clear_cache() -> void:
	_routes.clear()
	_trees.clear()
	_pairs.clear()
	_near.clear()


# ------------------------------------------------------------------------------------------------- the nearest node
## the nearest open node to `p` of one of the tags in `allow` (any when empty): horizontal distance plus |dy| x `ky`
## (Skywatch weighs the climb 3.5 a metre). Exact: the grid's rings grow until no unsearched cell can be nearer, then a scan
## of the rest. Ties go to the lowest id
func nearest(p: Vector3, allow: Array = [], ky: float = 0.0) -> int:
	if pos.is_empty():
		return -1
	var c := _cell(p)
	var best := -1
	var bd := INF_D
	var r := 0
	var span := _grid_span(c)
	var p2 := Vector2(p.x, p.z)
	# (on the flat the squared distance is compared, in the vectors' own precision, as Esper's search did)
	var sq := ky == 0.0
	while r <= span:
		for k: Vector2i in _ring(r):
			var cl: Variant = _grid.get(c + k, null)
			if cl == null:
				continue
			for i: int in (cl as PackedInt32Array):
				if disabled[i] == 1 or (not allow.is_empty() and not allow.has(tag[i])):
					continue
				var w := pos[i]
				var d: float = Vector2(w.x, w.z).distance_squared_to(p2) if sq else Vector2(w.x, w.z).distance_to(p2) + absf(w.y - p.y) * ky
				if d < bd or (d == bd and i < best):
					bd = d
					best = i
		# (a hit at ring r is final once ring r+1 cannot be nearer: it is r cells out at least)
		var reach := float(r) * cell
		if best >= 0 and bd <= (reach * reach if sq else reach):
			return best
		r += 1
	return best


## the cells r out from a cell (its ring's offsets), cached
var _rings := {}
func _ring(r: int) -> Array:
	var hit: Variant = _rings.get(r)
	if hit != null:
		return hit
	var out: Array = []
	if r == 0:
		out.append(Vector2i.ZERO)
	else:
		for dx in range(-r, r + 1):
			out.append(Vector2i(dx, -r))
			out.append(Vector2i(dx, r))
		for dz in range(-r + 1, r):
			out.append(Vector2i(-r, dz))
			out.append(Vector2i(r, dz))
	_rings[r] = out
	return out


## how many rings from cell c cover every cell the grid holds
func _grid_span(c: Vector2i) -> int:
	return maxi(maxi(absi(_cmin.x - c.x), absi(_cmax.x - c.x)), maxi(absi(_cmin.y - c.y), absi(_cmax.y - c.y)))


## `nearest`, cached by the metre (doors, spots and beds are asked for again and again: Battered Port)
func nearest_cached(p: Vector3, allow: Array = [], ky: float = 0.0) -> int:
	var k := "%d:%d:%d:%s:%s" % [int(round(p.x)), int(round(p.y)), int(round(p.z)), ",".join(allow), str(ky)]
	var hit: Variant = _near.get(k)
	if hit != null:
		return int(hit)
	var n := nearest(p, allow, ky)
	_near[k] = n
	return n


## the nearest node on the same level (within `dy_max`) by horizontal distance, from the rings round p's cell (1, 3, 8
## and 20 cells); past 8 rings with none on the level, the nearest with the climb weighed 3 to 1 (Longsong's
## `nearest_node`: a node on the same floor before one through it)
func nearest_level(v: Vector3, dy_max: float = 3.0) -> int:
	var c := _cell(v)
	for r: int in [1, 3, 8, 20]:
		var best := -1
		var bd := INF
		var best_any := -1
		var bd_any := INF
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				var cl: Variant = _grid.get(c + Vector2i(dx, dz), null)
				if cl == null:
					continue
				for ni: int in (cl as PackedInt32Array):
					if disabled[ni] == 1:
						continue
					var w := pos[ni]
					var d := Vector2(w.x - v.x, w.z - v.z).length_squared()
					var dy := absf(w.y - v.y)
					if dy <= dy_max and d < bd:
						bd = d
						best = ni
					var da := d + dy * dy * 9.0
					if da < bd_any:
						bd_any = da
						best_any = ni
		if best >= 0:
			return best
		if best_any >= 0 and r >= 8:
			return best_any
	return 0


# ------------------------------------------------------------------------------------------------- routes
## the cheapest way from node a to node b (both ends in it), [] when there is none; `kinds` holds it to edges of those
## kinds (Skywatch's carts on the roads). Cached by the pair
func route_ids(a: int, b: int, kinds: Array = []) -> PackedInt32Array:
	if a < 0 or b < 0 or a >= pos.size() or b >= pos.size():
		return PackedInt32Array()
	var ck := "%d>%d|%s" % [a, b, ",".join(kinds)]
	var hit: Variant = _routes.get(ck)
	if hit != null:
		return hit
	metrics["routes"] = int(metrics["routes"]) + 1
	var out := PackedInt32Array()
	if native and kinds.is_empty():
		for k: int in astar.get_id_path(a, b):
			out.append(k)
	else:
		out = _astar_script(a, b, kinds)
	if out.is_empty():
		metrics["route_fail"] = int(metrics["route_fail"]) + 1
	_routes[ck] = out
	return out


## A* over `adj`: the open list in the order nodes were reached, the first of the cheapest taken (strictly less), a node
## closed once taken (its cost cannot fall again: the heuristic, the straight line, is never more than a way's cost),
## unless `reopen`, when one reached again more cheaply (by a rounding) goes back on the end of the list
func _astar_script(a: int, b: int, kinds: Array) -> PackedInt32Array:
	var goal := pos[b]
	var open: Array = [a]
	var on := {a: true}
	var g := {a: 0.0}
	var f := {a: _h(a, goal)}
	var prev := {}
	var closed := {}
	var guard := 0
	while not open.is_empty() and guard < 200000:
		guard += 1
		var bi := 0
		var bf := INF_D
		for k in range(open.size()):
			var fv := float(f[open[k]])
			if fv < bf:
				bf = fv
				bi = k
		var cur: int = open[bi]
		open.remove_at(bi)
		on.erase(cur)
		if cur == b:
			var path := PackedInt32Array([cur])
			while prev.has(path[path.size() - 1]):
				path.append(int(prev[path[path.size() - 1]]))
			path.reverse()
			return path
		closed[cur] = true
		var cg := float(g[cur])
		for e: Array in adj[cur]:
			var j := int(e[0])
			if (closed.has(j) and not reopen) or disabled[j] == 1 or (not kinds.is_empty() and not kinds.has(str(e[2]))):
				continue
			var ng := cg + float(e[1])
			if ng < float(g.get(j, INF_D)):
				closed.erase(j)
				g[j] = ng
				prev[j] = cur
				f[j] = ng + _h(j, goal)
				if not on.has(j):
					open.append(j)
					on[j] = true
	return PackedInt32Array()


## the A*'s guess of the way left from node i to `goal`: the straight line, or its length on the flat (`h_flat`)
func _h(i: int, goal: Vector3) -> float:
	var q := pos[i]
	return Vector2(q.x - goal.x, q.z - goal.z).length() if h_flat else q.distance_to(goal)


## the cheapest next hop toward t from every node (-1: no way; t's own is t), Dijkstra on a binary heap, cached
func tree_to(t: int) -> PackedInt32Array:
	if _trees.has(t):
		return _trees[t]
	metrics["trees"] = int(metrics["trees"]) + 1
	var n := pos.size()
	var dist := PackedFloat64Array()        # (64-bit: a float32 store would mark a fresh heap entry stale)
	dist.resize(n)
	dist.fill(INF)
	var nxt := PackedInt32Array()
	nxt.resize(n)
	nxt.fill(-1)
	dist[t] = 0.0
	nxt[t] = t
	var heap: Array = [[0.0, t]]
	while not heap.is_empty():
		var top: Array = heap_pop(heap)
		var u: int = int(top[1])
		if float(top[0]) > dist[u]:
			continue
		for e: Array in adj[u]:
			var v: int = int(e[0])
			if disabled[v] == 1:
				continue
			var nd: float = float(top[0]) + float(e[1])
			if nd < dist[v]:
				dist[v] = nd
				nxt[v] = u
				heap_push(heap, [nd, v])
	_trees[t] = nxt
	return nxt


## the ids from a to t by `tree_to(t)` ([] when a cannot reach t)
func tree_ids(a: int, t: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	if a < 0 or t < 0:
		return out
	var tree := tree_to(t)
	if tree[a] < 0:
		return out
	var u := a
	var guard := 0
	while guard < 200000:
		guard += 1
		out.append(u)
		if u == t:
			break
		u = tree[u]
	return out


## the cost from node n to every node (1e9 where there is no way): Esper's lanes from a home
func dist_from(n: int) -> PackedFloat32Array:
	var d := PackedFloat32Array()
	d.resize(pos.size())
	d.fill(1.0e9)
	if n < 0 or n >= pos.size():
		return d
	d[n] = 0.0
	var heap: Array = [[0.0, n]]
	while not heap.is_empty():
		var top: Array = heap[0]
		var last: Array = heap.pop_back()
		if not heap.is_empty():
			heap[0] = last
			var i := 0
			while true:
				var l := 2 * i + 1
				var r := l + 1
				var m := i
				if l < heap.size() and float(heap[l][0]) < float(heap[m][0]):
					m = l
				if r < heap.size() and float(heap[r][0]) < float(heap[m][0]):
					m = r
				if m == i:
					break
				var t: Array = heap[i]
				heap[i] = heap[m]
				heap[m] = t
				i = m
		var u: int = int(top[1])
		if float(top[0]) > d[u]:
			continue
		for e: Array in adj[u]:
			var v: int = int(e[0])
			if disabled[v] == 1:
				continue
			var nd: float = d[u] + float(e[1])
			if nd < d[v]:
				d[v] = nd
				heap.append([nd, v])
				var k := heap.size() - 1
				while k > 0:
					var pk := (k - 1) / 2
					if float(heap[pk][0]) <= float(heap[k][0]):
						break
					var t2: Array = heap[pk]
					heap[pk] = heap[k]
					heap[k] = t2
					k = pk
	return d


static func heap_push(h: Array, item: Array) -> void:
	h.append(item)
	var i := h.size() - 1
	while i > 0:
		var p := (i - 1) >> 1
		if float((h[p] as Array)[0]) <= float(item[0]):
			break
		h[i] = h[p]
		i = p
	h[i] = item


static func heap_pop(h: Array) -> Array:
	var top: Array = h[0]
	var last: Array = h.pop_back()
	if h.is_empty():
		return top
	var i := 0
	var n := h.size()
	while true:
		var l := 2 * i + 1
		if l >= n:
			break
		var r := l + 1
		var c := l if r >= n or float((h[l] as Array)[0]) <= float((h[r] as Array)[0]) else r
		if float((h[c] as Array)[0]) >= float(last[0]):
			break
		h[i] = h[c]
		i = c
	h[i] = last
	return top


# ------------------------------------------------------------------------------------------------- lengths and walks
func ids_pts(ids: PackedInt32Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i: int in ids:
		out.append(pos[i])
	return out


## a route's metres from a by its nodes to b (the straight line when it has none)
func ids_len(a: Vector3, ids: PackedInt32Array, b: Vector3) -> float:
	if ids.is_empty():
		return a.distance_to(b)
	var d := a.distance_to(pos[ids[0]]) + pos[ids[ids.size() - 1]].distance_to(b)
	for i in range(1, ids.size()):
		d += pos[ids[i - 1]].distance_to(pos[ids[i]])
	return d


## the walk from a (by node n0) to b (by node n1): the crow's line if either is no node, four times it if no way joins
## them (Longsong's `_walk_len`)
func walk_len(n0: int, n1: int, a: Vector3, b: Vector3) -> float:
	if n0 < 0 or n1 < 0 or n0 >= pos.size() or n1 >= pos.size():
		return a.distance_to(b)
	var ids := route_ids(n0, n1)
	if ids.is_empty():
		return a.distance_to(b) * 4.0
	return ids_len(a, ids, b)


## the metres between two places' doors by the route between their nodes, never less than the straight line; cached by
## the pair of keys (Esper's `_walk_min`, Skywatch's `_walk_route_m`). -1 when no way joins them and `fail_neg`
func pair_m(ka: String, kb: String, a: Vector3, b: Vector3, na: int, nb: int, fail_neg: bool = false) -> float:
	var k := ka + ">" + kb
	var hit: Variant = _pairs.get(k)
	if hit != null:
		return float(hit)
	var ids := route_ids(na, nb)
	var m := -1.0 if ids.is_empty() and fail_neg else maxf(ids_len(a, ids, b), a.distance_to(b))
	_pairs[k] = m
	return m


## a value cached under a pair of places' keys, worked out by `fn` the first time (a town's own reckoning of a walk: Battered
## Port's minutes with the stair's pace and the hoist's wait)
func pair_cached(ka: String, kb: String, fn: Callable) -> float:
	var k := ka + "~" + kb
	var hit: Variant = _pairs.get(k)
	if hit != null:
		return float(hit)
	var v := float(fn.call())
	_pairs[k] = v
	return v


# ------------------------------------------------------------------------------------------------- pieces
## each node's piece (the parts the edges join: the nodes with a tag in `tags`, by edges of a kind in `kinds`; all when
## empty). -1 for a node left out
func pieces(tags: Array = [], kinds: Array = []) -> PackedInt32Array:
	var comp := PackedInt32Array()
	comp.resize(pos.size())
	comp.fill(-1)
	var n_c := 0
	for s0 in range(pos.size()):
		if comp[s0] >= 0 or (not tags.is_empty() and not tags.has(tag[s0])):
			continue
		var q: Array = [s0]
		comp[s0] = n_c
		while not q.is_empty():
			var u: int = q.pop_back()
			for e: Array in adj[u]:
				var v := int(e[0])
				if comp[v] < 0 and (tags.is_empty() or tags.has(tag[v])) and (kinds.is_empty() or kinds.has(str(e[2]))):
					comp[v] = n_c
					q.append(v)
		n_c += 1
	return comp


## the largest piece's number in `comp`
static func main_piece(comp: PackedInt32Array) -> int:
	var sizes := {}
	for c: int in comp:
		if c >= 0:
			sizes[c] = int(sizes.get(c, 0)) + 1
	var main := -1
	for c2: int in sizes:
		if main < 0 or int(sizes[c2]) > int(sizes[main]) or (int(sizes[c2]) == int(sizes[main]) and c2 < main):
			main = c2
	return main


## every other piece joined to the largest at its nearest pair of nodes (a node joined only to one whose tag `ok[tag]`
## lists, when `ok` names it): Battered Port's lane ends short of the street. Returns how many were joined
func join_all(ok: Dictionary = {}) -> int:
	var comp := pieces()
	var n_c := 0
	for c: int in comp:
		n_c = maxi(n_c, c + 1)
	var main := main_piece(comp)
	var joined := 0
	for c in range(n_c):
		if c == main:
			continue
		var best_a := -1
		var best_b := -1
		var bd := INF_D
		for i in range(pos.size()):
			if comp[i] != c:
				continue
			var ok_t: Array = ok.get(tag[i], [tag[i]]) if not ok.is_empty() else []
			for j in range(pos.size()):
				if comp[j] != main or (not ok.is_empty() and not ok_t.has(tag[j])):
					continue
				var d: float = Vector2(pos[i].x, pos[i].z).distance_squared_to(Vector2(pos[j].x, pos[j].z))
				if d < bd:
					bd = d
					best_a = i
					best_b = j
		if best_a >= 0:
			link(best_a, best_b)
			joined += 1
	return joined


## the pieces of the nodes tagged `tags` that edges of `kinds` do not join to the largest, each joined at its nearest pair
## if that gap is `max_gap` or less (a missed meeting of two ways, not a way across water): Battered Port's cove. Returns the
## gaps joined and left, as text
func join_pieces(tags: Array, kinds: Array, max_gap: float) -> String:
	var comp := pieces(tags, kinds)
	var main := main_piece(comp)
	var gaps := ""
	if main < 0:
		return gaps
	var n_c := 0
	for c: int in comp:
		n_c = maxi(n_c, c + 1)
	if n_c <= 1:
		return gaps
	var joined := true
	while joined:
		joined = false
		var best := [-1, -1, INF]
		for i in range(pos.size()):
			if comp[i] < 0 or comp[i] == main:
				continue
			for j in range(pos.size()):
				if comp[j] != main:
					continue
				var d: float = Vector2(pos[i].x, pos[i].z).distance_to(Vector2(pos[j].x, pos[j].z))
				if d < float(best[2]):
					best = [i, j, d]
		if int(best[0]) >= 0 and float(best[2]) <= max_gap:
			link(int(best[0]), int(best[1]))
			var old: int = comp[int(best[0])]
			for k in range(comp.size()):
				if comp[k] == old:
					comp[k] = main
			gaps += " %.0f m" % float(best[2])
			joined = true
		elif int(best[0]) >= 0:
			gaps += " (left: %.0f m)" % float(best[2])
	return gaps
