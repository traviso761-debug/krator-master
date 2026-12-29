extends RefCounted
## The way indoors to every bed and upper floor of Skywatch. The walk graph (sw_sim_layer.gd) ends at a hall's door or in the
## middle of its floor, and people went on from there in one straight line: up through the air to a loft, and out of a bunk
## through the hall's wall. Here are the points they go by instead: a hall's stair (with its treads, for sw_ways.gd), the free
## floor before its beds, and beside each bed the place where one gets in and out of it. Plain records in a hall's own frame,
## as sw_beds.gd has them, which says where the stairs and the bunks stand.
##
## A node is [x, z, storey], a link two nodes' names; OUT is the walk graph's own node of the place.

const Beds := preload("res://skywatch/sw_beds.gd")
const Ladder := preload("res://skywatch/sw_ladder.gd")

const PLANS := {
	"residence": {
		"nodes": {"in": [0.0, 4.6, 0], "low": [1.2, -1.9, 0], "foot": [7.9, 5.04, 0], "top": [7.9, -2.9, 1], "turn": [6.7, -2.9, 1], "loft": [6.4, -2.0, 1]},
		"links": [["OUT", "in"], ["in", "low"], ["in", "foot"], ["foot", "top"], ["top", "turn"], ["turn", "loft"]],
	},
	"lodge": {
		"nodes": {"low": [0.6, -1.65, 0], "side": [0.0, 3.9, 0], "foot": [7.525, 4.55, 0], "top": [7.525, -1.5, 1], "loft": [6.7, -1.8, 1]},
		"links": [["OUT", "low"], ["OUT", "side"], ["side", "foot"], ["foot", "top"], ["top", "loft"]],
	},
	"atelier": {
		"nodes": {"low": [0.4, -1.55, 0], "side": [0.0, 3.6, 0], "foot": [7.4, 4.05, 0], "top": [7.4, -1.5, 1], "loft": [6.7, -1.8, 1]},
		"links": [["OUT", "low"], ["OUT", "side"], ["side", "foot"], ["foot", "top"], ["top", "loft"]],
	},
	"sw_chai_tavern": {
		"nodes": {"side": [0.0, 5.4, 0], "foot": [5.15, 5.5, 0], "top": [5.15, -1.45, 1], "right": [3.85, -2.0, 1], "bridge_r": [3.85, -8.07, 1],
			"bridge_l": [-3.9, -8.07, 1], "left": [-3.9, -0.4, 1]},
		"links": [["OUT", "side"], ["side", "foot"], ["foot", "top"], ["top", "right"], ["right", "bridge_r"], ["bridge_r", "bridge_l"], ["bridge_l", "left"]],
	},
	"sw_chief_astronomer_office": {
		"nodes": {"side": [-4.0, 4.5, 0], "foot": [-5.9, 4.6, 0], "top": [-5.9, -3.5, 1], "turn": [-4.0, -3.7, 1], "north": [2.0, -2.9, 1],
			"bed": [3.7, -2.6, 1], "mid": [-1.5, -1.5, 1], "up": [1.2, 0.2, 1]},
		"links": [["OUT", "side"], ["side", "foot"], ["foot", "top"], ["top", "turn"], ["turn", "north"], ["north", "bed"], ["turn", "mid"], ["mid", "up"]],
	},
}
const BEFORE := 0.98            # from the middle of a bunk to where one stands at its side, and past its foot
const PAST := 1.35
const SAME_FLOOR := 1.2         # metres up or down

# the houses whose stairs sw_beds.gd does not draw: the floors one walks on there, and their stairs [the foot, the top (x, z),
# width, treads]. (the tavern's has a beam up its middle that stands out of the treads: one keeps to the wall's side of it)
const FLOORS := {"sw_chai_tavern": [0.63, 4.0], "sw_caravanserai": [0.06, 5.0], "sw_chief_astronomer_office": [0.0, 5.28]}
const STAIRS := {"sw_chai_tavern": [Vector2(5.15, 4.8), Vector2(5.15, -0.8), 1.12, 17], "sw_chief_astronomer_office": [Vector2(-5.9, 4.1), Vector2(-5.9, -2.9), 2.04, 22]}
const CHIEF_AT := Vector3(0.0, 28.16, -44.0)

# the caravanserai: four ranges round a court, each like the next one turned. In a range's own terms `u` goes along it and `v`
# out from the court's middle; nine bays of BAY, a stair in the court before the second to the fourth of them on its far side, a
# gallery all round on the upper floor. The stairs are solid brick: to the ground floor's cells behind one the way is along the
# porch, from the bay at the stair's top, through the doorways in its piers. A kit made before it had those (`porch`) has none
const COURT := Vector2(0.0, 6.5)
const BAY := 34.0 / 9.0
const STAIR_V := 15.45
const STAIR_U := [2.41, 10.21]
const STAIR_W := 1.8
const STAIR_N := 25
const LANE_V := 18.7            # the middle of the gallery, and of the porch under it
const BEHIND := [1, 2, 3]       # (bays, from the middle one)
const PORCH_V := 18.82          # the middle of those doorways

var porch := false
var places: Dictionary = {}     # place -> {"beds": [[where one stands beside it, the node it is reached by, whether there is a way, the ladder up into it if it takes one] ...]}
var beds_at: Dictionary = {}    # place -> [where one lies in each of them]
var _nodes: Dictionary = {}
var _out: Dictionary = {}       # place -> the walk graph's own node of it
var _above: Dictionary = {}     # place -> the nodes on its upper floor
var _ends: Dictionary = {}      # place -> its stairs' feet and tops


## the stairs in these houses, as sw_ways.gd takes them. Their treads are 18 to 21 cm high and 27 to 33 deep: people take
## them two at a time (the line ends at the last but one when they are not even in number)
static func walkways() -> Array:
	var out := []
	for pid: String in Beds.HALLS:
		var H: Dictionary = Beds.HALLS[pid]
		var L: Dictionary = Beds.LOFTS[H["k"]]
		var x: float = (float(L["stair_x0"]) + float(L["in_x"])) * 0.5
		out.append(_way(pid, Vector3(x, L["floor"], L["stair_foot_z"]), Vector3(x, L["top"], L["stair_top_z"]), Beds.treads(H["k"]), float(L["in_x"]) - float(L["stair_x0"]) - 0.06))
	for pid: String in STAIRS:
		var st: Array = STAIRS[pid]
		out.append(_way(pid, Vector3(st[0].x, FLOORS[pid][0], st[0].y), Vector3(st[1].x, FLOORS[pid][1], st[1].y), st[3], st[2]))
	var fl: Array = FLOORS["sw_caravanserai"]
	for r in 3:                          # (the fourth, by the gate, has no lower steps, and goes to rooms nobody has)
		var a := _range(r, STAIR_U[0], STAIR_V)
		var b := _range(r, STAIR_U[1], STAIR_V)
		out.append(_way("sw_caravanserai", Vector3(a.x, fl[0], a.y), Vector3(b.x, fl[1], b.y), STAIR_N, STAIR_W))
	return out


static func _way(pid: String, foot: Vector3, top: Vector3, treads: int, width: float) -> Dictionary:
	var one := (top - foot) / treads
	var up := Vector3(0.0, one.y, 0.0)
	var on := one - up
	var first := (treads - 1) % 2
	var xf := frame(pid)
	var n := (treads - 1 - first) / 2
	return {"pts": PackedVector3Array([xf * (foot + on * (first - 0.5) + up * first), xf * (foot + on * (treads - 1.5) + up * (treads - 1))]),
		"inside": true, "two": true, "width": width, "treads": n,
		"ends": {-1: -up.y * first, 0: up.y, n - 1: up.y * (2 * n - 1), n: up.y * (treads - first)}}


static func frame(pid: String) -> Transform3D:
	if pid == "sw_chief_astronomer_office":
		return Transform3D(Basis(), CHIEF_AT)
	var H: Dictionary = Beds.HALLS[pid] if Beds.HALLS.has(pid) else Beds.KIT_PIECES[pid]
	return Transform3D(Basis(Vector3.UP, H["yaw"]), H["o"])


static func _range(r: int, u: float, v: float) -> Vector2:
	return COURT + [Vector2(-v, u), Vector2(-u, -v), Vector2(v, -u), Vector2(u, v)][r]


# ---- laid into the walk graph

## the nodes and links of every house put into the graph, and the places' beds given their sides. `of`: the town's places
func lay(nodes: Dictionary, of: Dictionary, link: Callable, has_porch := false) -> void:
	porch = has_porch
	_nodes = nodes
	for pid: String in Beds.HALLS.keys() + FLOORS.keys():
		if not of.has(pid) or not nodes.has(of[pid]["nav_id"]):
			continue
		_out[pid] = of[pid]["nav_id"]
		if pid == "sw_caravanserai":
			_lay_serai(pid, link)
		else:
			var kind: String = Beds.HALLS[pid]["k"] if Beds.HALLS.has(pid) else pid
			var plan: Dictionary = PLANS[kind]
			for n: String in plan["nodes"]:
				var at: Array = plan["nodes"][n]
				_node(pid, n, Vector2(at[0], at[1]), at[2])
			for l: Array in plan["links"]:
				link.call(_name(pid, l[0]), _name(pid, l[1]))
			if plan["nodes"].has("in"):
				of[pid]["nav_id"] = _name(pid, "in")     # (its floor is behind the door, not before it)
		var beds := []
		for b: Array in of[pid]["bed_spots"]:
			beds.append(_side(pid, b))
		beds_at[pid] = of[pid]["bed_spots"].map(func(b: Array) -> Vector3: return b[0])
		places[pid] = {"beds": beds}


func _name(pid: String, n: String) -> String:
	return _out[pid] if n == "OUT" else "in:%s:%s" % [pid, n]


func _node(pid: String, n: String, at: Vector2, storey: int) -> void:
	var y: float
	if Beds.HALLS.has(pid):
		y = Beds.LOFTS[Beds.HALLS[pid]["k"]][["floor", "top"][storey]]
	else:
		y = FLOORS[pid][storey]
	_nodes[_name(pid, n)] = {"id": _name(pid, n), "pos": frame(pid) * Vector3(at.x, y, at.y), "road": false, "snap": false, "inside": true, "edges": []}
	if n.begins_with("foot") or n.begins_with("top"):
		_nodes[_name(pid, n)]["stair"] = true
		_ends.get_or_add(pid, []).append(_name(pid, n))
	if storey == 1:
		_above.get_or_add(pid, []).append(_name(pid, n))


func _lay_serai(pid: String, link: Callable) -> void:
	var to := func(a: String, b: String) -> void: link.call(_name(pid, a), _name(pid, b))
	_node(pid, "gate", Vector2(0.0, 18.5), 0)
	_node(pid, "well", Vector2(-11.5, 15.0), 0)
	to.call("OUT", "gate")
	if _nodes.has("tw_serai_gate"):
		link.call("tw_serai_gate", _name(pid, "gate"))
	for r in 4:
		# the court before a range, clear of the tank in its middle; the stair, and the gallery it comes to
		_node(pid, "yard%d" % r, _range(r, -3.0, 12.3), 0)
		if r == 3:
			continue                     # (the gallery before the front range is open to below, and nobody sleeps up there)
		_node(pid, "foot%d" % r, _range(r, STAIR_U[0] - 0.75, STAIR_V), 0)
		_node(pid, "top%d" % r, _range(r, STAIR_U[1] + 0.75, STAIR_V), 1)
		to.call("yard%d" % r, "foot%d" % r)
		to.call("foot%d" % r, "top%d" % r)
		var was := ""
		for k in range(-4, 5):
			var n := "up%d_%d" % [r, k]
			_node(pid, n, _range(r, k * BAY, LANE_V), 1)
			if was != "":
				to.call(was, n)
			was = n
		to.call("top%d" % r, "up%d_3" % r)
	for r: int in [1, 2]:
		# (a range's far end, +u, is by the near end, -u, of the one before it)
		_node(pid, "corner%d" % r, _range(r, LANE_V, LANE_V), 1)
		to.call("up%d_4" % r, "corner%d" % r)
		to.call("corner%d" % r, "up%d_-4" % (r - 1))
	for ab: Array in [["gate", "well"], ["well", "yard0"], ["gate", "yard2"], ["gate", "yard3"], ["yard0", "yard1"], ["yard1", "yard2"]]:
		to.call(ab[0], ab[1])


## beside a bed: [where one stands there, the node it is reached by, whether there is a way to it]
func _side(pid: String, b: Array) -> Array:
	var xf := frame(pid)
	var at: Vector3 = xf.affine_inverse() * (b[0] as Vector3)
	var turn := Basis(Vector3.UP, float(b[1]) - xf.basis.get_euler().y)
	var out := Vector3.ZERO
	var by := "OUT"
	var way := true
	if pid == "sw_caravanserai":
		var up := at.y > 3.0
		var r: int = [0, 1, 2, 3][_side_of(at)]
		var uv := _uv(r, Vector2(at.x, at.z))
		var k := roundi((uv.x - 1.1) / BAY)
		var p := _range(r, uv.x - BEFORE, 22.5)
		out = Vector3(p.x, FLOORS[pid][1 if up else 0], p.y)
		var behind := not up and k in BEHIND and not (r == 3 and k == 1)
		way = porch or not behind
		by = "door%d_%d_%d" % [int(up), r, k]
		if not _nodes.has(_name(pid, by)):
			_node(pid, by, _range(r, k * BAY - 0.2, 21.3), int(up))
			var from := "up%d_%d" % [r, k]
			if behind and porch:
				from = _along_porch(pid, r, k)
			elif not up:
				from = _arch(pid, r, k)
			_link(_name(pid, from), _name(pid, by))
	elif pid == "sw_chai_tavern":
		if at.y < 3.0:
			return [xf * Vector3(1.9 if at.x < 3.0 else 3.0, 0.5, -3.7), _out[pid], true]
		out = Vector3(-3.9 if at.x < 0.0 else 3.85, FLOORS[pid][1], at.z)
		by = "left" if at.x < 0.0 else "right"
	elif pid == "sw_chief_astronomer_office":
		out = Vector3(3.9, FLOORS[pid][1], at.z)
		by = "bed"
	else:
		var L: Dictionary = Beds.LOFTS[Beds.HALLS[pid]["k"]]
		var up := at.y > 2.5
		out = at + turn * Vector3(0.0, 0.0, PAST)
		by = "loft" if up else "low"
		if at.z > 0.0 and not up:            # (the cots in front, along the side walls: from the free floor by the door)
			var well: bool = L["stair"] == "well"
			out = Vector3(5.7 * signf(at.x), 0.0, 3.8 if well else 3.95)
			by = "in" if well else "side"
		out.y = L["top"] if up else L["floor"]
		if at.y > float(L["top"]) + 1.0:     # (the upper of a bunk's two)
			var shift := Vector3(0.0, Beds.HIGH_SPOT, -Beds.HEAD_SHIFT)
			var up_it := Ladder.of_bunk(xf * Transform3D(turn, at - turn * shift), b[0], b[1])
			return [up_it["foot"], _name(pid, by), way, up_it]
	return [xf * out, _name(pid, by), way]


## before a bay's arch, in the court
func _arch(pid: String, r: int, k: int) -> String:
	var n := "arch%d_%d" % [r, k]
	if not _nodes.has(_name(pid, n)):
		_node(pid, n, _range(r, k * BAY - (0.9 if k == 1 else 0.0), 16.4), 0)
		_link(_name(pid, n), _name(pid, "yard%d" % (r if k < 4 else (r + 3) % 4)))
	return n


## in the porch before a cell that is behind the court's stair, by the last bay's arch and the bays between
func _along_porch(pid: String, r: int, k: int) -> String:
	var was := _arch(pid, r, 4)
	for b in range(4, k - 1, -1):
		var n := "porch%d_%d" % [r, b]
		if not _nodes.has(_name(pid, n)):
			_node(pid, n, _range(r, b * BAY, PORCH_V), 0)
			_link(_name(pid, was), _name(pid, n))
		was = n
	return was


## the node by which one who is at such a spot of a place goes: on its upper floor the nearest one there; on its stair, the nearer
## end of it; below, the place's own. (One called away on the way to bed or from it is up there and in no bed: they went to the
## table straight through the floor)
func node_at(pid: String, p: Vector3, own: String) -> String:
	if not places.has(pid):
		return own
	var best := own
	var near := INF
	var up := false
	for n: String in _above.get(pid, []):
		var at: Vector3 = _nodes[n]["pos"]
		if absf(at.y - p.y) < SAME_FLOOR and p.distance_to(at) < near:
			near = p.distance_to(at)
			best = n
			up = true
	if up or p.y < (_nodes[own]["pos"] as Vector3).y + SAME_FLOOR:
		return best
	for n: String in _ends.get(pid, []):
		if p.distance_to(_nodes[n]["pos"]) < near:
			near = p.distance_to(_nodes[n]["pos"])
			best = n
	return best


## [where one at such a place of a house sets out from, the node by which it goes]: one in a bed, from beside it
func out_of(pid: String, p: Vector3, own: String) -> Array:
	for k: int in beds_at[pid].size():
		if p.distance_to(beds_at[pid][k]) < 0.3:
			return places[pid]["beds"][k]
	return [p, node_at(pid, p, own)]


func _link(a: String, b: String) -> void:
	for ab: Array in [[a, b], [b, a]]:
		_nodes[ab[0]]["edges"].append({"to": ab[1], "cost": maxf(0.5, (_nodes[a]["pos"] as Vector3).distance_to(_nodes[b]["pos"])), "road": false, "snap": false})


static func _side_of(at: Vector3) -> int:
	var d := Vector2(at.x, at.z) - COURT
	if absf(d.x) > absf(d.y):
		return 0 if d.x < 0.0 else 2
	return 1 if d.y < 0.0 else 3


static func _uv(r: int, p: Vector2) -> Vector2:
	var d := p - COURT
	return [Vector2(d.y, -d.x), Vector2(-d.x, -d.y), Vector2(-d.y, d.x), Vector2(d.x, d.y)][r]
