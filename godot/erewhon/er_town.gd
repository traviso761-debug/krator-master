extends "res://esper/es_town.gd"
## Erehwon town overrides: seats the quays and washing stairs by the lake, each as high over Lake Erehwon as its kit drew it for;
## sets the garden and the parterre level on stone terraces (TERRACES); adds the caravan stable by the halt.
## 2026-12-25: the golden way's terrace and floors (er_golden_way.gd), the palace gate's open passage (er_palace_gate.gd), the
## rill's walks and bridges (er_rill.gd). deck_at is what they put over the ground: the scene's height_at (erewhon.gd) reads it
## for the walker, the townspeople and the camera.

## the Great Caravan's stable (kits/xanadu 88m, xa_beast_stable): on the halt's west side, its front gate (local +z, here
## facing -z) onto the caravan avenue's end at (-345, 145); the site clears every laid lot by 1 m and the ways by 2 m
## (found by a search over the laid lots and ways, 2026-12-05). Not in erewhon-laid.json (settlements/xanadu/tools/
## lay_erewhon.js writes that): added on load, so the town, the sim and the furnishing all see the same lot.
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaShore := preload("res://xanadu/xa_shore.gd")
const GoldenWay := preload("res://erewhon/er_golden_way.gd")
const PalaceGate := preload("res://erewhon/er_palace_gate.gd")
const Rill := preload("res://erewhon/er_rill.gd")

const LAKE_Y := -520.0
const GOLDEN_WAY := "er.lot.3"
const PALACE_GATE := "er.lot.10"

var way: GoldenWay = null
var gate: PalaceGate = null
var rill: Rill = null
var _laying := false            # the streets are being laid: _gy is then the bed they lie on

const STABLE_LOT := {"id": "er.lot.stable", "kit": "xanadu", "key": "xa_beast_stable", "v": 0, "cls": "trade", "civic": false,
	"x": -344.0, "z": 166.0, "ry": PI, "w": 20.0, "d": 23.0, "h": 8.0, "people": 0}

## the systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3; the Erehwon scope's "Bonded Caldera Warehouses &
## Citadel Divan/Qadi Court"), from pieces in Erehwon's own subset packs (godot/data/erewhon/kits; es_town loads one kit dir):
##   the bonded warehouse (a fondaco stand-in: Xanadu's harbour warehouse) on the harbour avenue's landward side east of the
##   governor, its front to the avenue and the quays; the Divan (a stand-in: Xanadu's governor's hall, no court piece in the
##   subset) on the citadel terrace between the palace and the chancellery, beside the chancellor as the envoys' court is on
##   the far side. Sites clear every laid lot by 1 m and the ways by 2 m (freesite search, 2026-12-15). The Caldera Envoys'
##   Terrace legation is the laid xa_cit_envoys (er.lot.7); er_sim_layer gives all three their roles.
const VENUE_LOTS := [
	{"id": "er.lot.bonded", "kit": "xanadu", "key": "xa_harbour_warehouse", "v": 0, "cls": "trade", "civic": false,
		"x": 168.0, "z": -57.0, "ry": PI, "w": 33.0, "d": 24.0, "h": 15.0, "people": 0, "venue": "bonded_warehouse"},
	{"id": "er.lot.divan", "kit": "xanadu", "key": "xa_governor", "v": 0, "cls": "civic", "civic": true,
		"x": -79.0, "z": 420.0, "ry": 0.0, "w": 30.0, "d": 26.0, "h": 14.0, "people": 0, "venue": "magistrate_court"},
]

const LAKE := -520.0
## the waterside pieces and how high over the lake the foot of each stands: the harbour quay's top is its foot (2.2 m over the water), the
## small quay's foot is its waterline (xanadu/xa_shore.gd), the washing stair is drawn for a lake 1.2 m under its landing (88k)
const WATERSIDE := {"xa_harbour_quay": 2.23, "xa_quay": 0.0, "xa_ghat": 1.2}
## the shore cut down to the washing stairs, which stand lower than it (the quays' is cut in the ground itself: bake_erewhon_ground.py) (EsperGround.level_pads): [w, from v, to v, the height it is cut to over the foot,
## from what v it falls on, metres a metre]. Behind and beside them it rises again at SHORE_BANK
const SHORE_CUTS := {"xa_ghat": [24.4, -8.0, 10.0, -0.33, -2.0, 0.264]}
const SHORE_BANK := 0.3
## the pieces that lie flat on ground that does not: each on a terrace of stone, as high as the ground at its highest. The terrace in the
## lot's frame [u, v, to u, to v], and the steps up to it [from u, to u] along its front
const TERRACES := {"xa_garden": [[-19.35, -15.35, 19.35, 15.85], [-8.9, 8.9]], "xa_parterre": [[-4.25, -4.25, 4.25, 4.25], []]}
## the garden's three gates. The kit draws its front wall and three panels across the arches (kits/xanadu 81): opened here
const GARDEN_GATES := [[-7.6, -4.4], [-1.8, 1.8], [4.4, 7.6]]
## the open-air pieces, which one walks about on and in, as the kit draws them (measured on their meshes), in the lot's own frame (u along its
## front, v out of it, heights over its foot). What there is to walk on besides the ground, decks and washing stairs with their kerbs:
## [u, v, to u, to v, its height at the first v, at the last]
const FLOORS := {
	"xa_harbour_quay": [[-17.0, -5.0, 17.0, 4.05, -0.28, -0.28], [-17.0, 4.05, 17.0, 5.1, 0.0, 0.0]],
	"xa_quay": [[-12.2, -3.7, 12.2, 3.75, 1.15, 1.15]],
	"xa_ghat": [[-9.4, -8.0, 9.4, -1.6, -0.28, -0.28], [-9.4, -1.6, 9.4, 8.0, -0.216, -2.75],
		[-12.1, -8.0, -9.4, -2.0, 0.73, 0.73], [-12.1, -2.0, -9.4, 8.0, 0.71, -1.93], [9.4, -8.0, 12.1, -2.0, 0.73, 0.73], [9.4, -2.0, 12.1, 8.0, 0.71, -1.93]],
	# the terrace, the beds and paths on it, the steps before the gates
	"xa_garden": [[-19.35, -15.35, 19.35, 15.85, 0.0, 0.0], [-16.5, -8.5, 16.5, 11.5, 0.12, 0.12], [-8.9, 15.85, 8.9, 17.05, 0.0, -0.45]],
	"xa_parterre": [[-4.25, -4.25, 4.25, 4.25, 0.03, 0.03]],
}
## and what is in the way there: [u, v, to u, to v, from this height, to this]
const THINGS := {
	# the crane's pad and its post, barrels, sacks, the lamps, the rail over the water stairs, the bollards
	"xa_harbour_quay": [[-7.5, 0.1, -4.5, 3.1, -0.3, 0.4], [-6.3, 1.3, -5.7, 2.0, 0.4, 7.8], [-3.4, -0.4, -0.4, 0.4, -0.3, 0.9], [3.35, -1.8, 4.75, -0.15, -0.3, 1.1],
		[-8.55, -4.45, -8.45, -4.35, -0.3, 4.5], [8.45, -4.45, 8.55, -4.35, -0.3, 4.5], [7.65, 4.4, 7.75, 5.8, -0.1, 0.9],
		[-12.95, 4.2, -12.55, 4.6, 0.0, 0.7], [-4.45, 4.2, -4.05, 4.6, 0.0, 0.7], [4.05, 4.2, 4.45, 4.6, 0.0, 0.7], [12.55, 4.2, 12.95, 4.6, 0.0, 0.7]],
	# the derrick's mast and the bale on its hook, barrels, sacks, crates, a stone bench
	"xa_quay": [[-8.2, -1.7, -7.8, -1.25, 1.1, 8.1], [-6.15, 2.8, -4.9, 4.05, 1.8, 2.65], [-4.4, -2.2, -0.3, -1.4, 1.1, 2.0], [1.05, -2.35, 2.95, -0.65, 1.1, 2.2],
		[5.3, -1.85, 6.7, -0.55, 1.1, 2.7], [7.9, -2.1, 10.9, -1.5, 1.1, 1.5]],
	# the shrine on the kerb, the washing slabs
	"xa_ghat": [[-10.4, -7.4, -9.2, -6.2, 0.7, 2.6], [-8.65, 5.85, -6.15, 7.35, -1.5, -1.08], [6.15, 5.85, 8.65, 7.35, -1.5, -1.08]],
	# the two racks, the smokehouse
	"xa_fish_racks": [[-4.6, -3.05, 4.6, -1.95, 0.0, 3.6], [-4.6, 0.95, 4.6, 2.05, 0.0, 3.6], [4.1, -1.5, 7.1, 1.5, 0.0, 3.7]],
	# the walls and the piers at their corners, the pavilion's posts, seat and platform, benches, the chorten, the lamps, the fountain, the wall either side
	# of the gates and the legs of their arches
	"xa_garden": [[-19.15, -15.15, 19.15, -14.35, 0.0, 1.46], [-19.15, -14.35, -18.35, 15.15, 0.0, 1.46], [18.35, -14.35, 19.15, 15.15, 0.0, 1.46],
		[-19.15, -15.15, -17.45, -13.45, 0.0, 2.5], [17.45, -15.15, 19.15, -13.45, 0.0, 2.5],
		[-2.95, -13.15, -2.65, -12.85, 0.0, 3.7], [2.65, -13.15, 2.95, -12.85, 0.0, 3.7], [-2.95, -9.15, -2.65, -8.85, 0.0, 3.7], [2.65, -9.15, 2.95, -8.85, 0.0, 3.7],
		[-2.6, -13.0, 2.6, -12.4, 0.0, 0.7], [-11.3, -11.35, -8.7, -10.65, 0.0, 0.9], [8.7, -11.35, 11.3, -10.65, 0.0, 0.9], [-16.1, -12.1, -13.9, -9.9, 0.0, 4.3],
		[-8.05, -7.05, -7.95, -6.95, 0.0, 3.5], [7.95, -7.05, 8.05, -6.95, 0.0, 3.5], [-8.05, 12.95, -7.95, 13.05, 0.0, 3.5], [7.95, 12.95, 8.05, 13.05, 0.0, 3.5],
		[-19.15, 13.45, -17.45, 15.15, 0.0, 2.5], [17.45, 13.45, 19.15, 15.15, 0.0, 2.5], [-2.4, 0.0, 2.4, 4.0, 0.0, 0.5], [-0.95, 1.05, 0.95, 2.95, 0.5, 1.7], [-2.5, -12.7, 2.5, -9.3, 0.0, 0.7],
		[-19.15, 14.35, -7.6, 15.15, 0.0, 1.46], [-4.4, 14.35, -1.8, 15.15, 0.0, 1.46], [1.8, 14.35, 4.4, 15.15, 0.0, 1.46], [7.6, 14.35, 19.15, 15.15, 0.0, 1.46],
		[-8.2, 15.03, -7.54, 15.63, 0.0, 3.0], [-4.46, 15.03, -3.8, 15.63, 0.0, 3.0], [3.8, 15.03, 4.46, 15.63, 0.0, 3.0], [7.54, 15.03, 8.2, 15.63, 0.0, 3.0],
		[-2.5, 15.03, -1.75, 15.63, 0.0, 3.4], [1.75, 15.03, 2.5, 15.63, 0.0, 3.4]],
	# its hedges
	"xa_parterre": [[-3.75, -3.8, -0.85, -3.25, 0.0, 0.5], [0.85, -3.8, 3.75, -3.25, 0.0, 0.5], [-3.75, 3.25, -0.85, 3.8, 0.0, 0.5], [0.85, 3.25, 3.75, 3.8, 0.0, 0.5],
		[-3.85, -4.0, -3.4, 4.0, 0.0, 0.5], [3.4, -4.0, 3.85, 4.0, 0.0, 0.5]],
}

var _floored: Array = []      # the lots with FLOORS


func load_data() -> bool:
	if not super.load_data():
		return false
	var lots: Array = laid.get("lots", [])
	var have := {}
	for L_v: Variant in lots:
		have[str((L_v as Dictionary).get("id", ""))] = true
	for A_v: Variant in [STABLE_LOT] + VENUE_LOTS:
		var A: Dictionary = A_v
		if have.has(str(A["id"])):
			continue
		var L: Dictionary = A.duplicate()
		L["y"] = _gy(float(L["x"]), float(L["z"]))
		lots.append(L)
	for L_v: Variant in lots:
		if str((L_v as Dictionary).get("id", "")) == PALACE_GATE:
			(L_v as Dictionary)["exact_room"] = PalaceGate.GUARD_ROOM
	return true


## the parts of the town that carry people over the ground, made once from the lots as seated and the rill as baked
func _parts() -> void:
	if way != null or ground == null:
		return
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		match str(L.get("id", "")):
			GOLDEN_WAY:
				way = GoldenWay.new(L)
			PALACE_GATE:
				gate = PalaceGate.new(L)
	for S_v: Variant in ((ground.get("meta") as Dictionary).get("streams_lines", []) as Array):
		if (S_v as Dictionary).has("walk"):
			rill = Rill.new(S_v, ground, laid.get("ways", []))


## the floor people walk on where it is not the ground: the golden way and its terrace, the palace gate's passage, the rill's
## bridges and walks. NAN everywhere else
func deck_at(x: float, z: float) -> float:
	_parts()
	if x > 165.0:
		return rill.deck_at(x, z) if rill != null else NAN
	if absf(x) > 56.0 or z < 190.0 or z > 256.0:
		return NAN
	var y := way.deck_at(x, z) if way != null else NAN
	return y if not is_nan(y) or gate == null else gate.deck_at(x, z)


## while the streets are laid: a bridge's bed over the rill, and the golden way's terrace over the pit the way stands in, so
## the avenue behind it starts level under the terrace's paving
func _gy(x: float, z: float) -> float:
	if _laying:
		if x > 165.0 and rill != null:
			var y := rill.level_at(x, z)
			if not is_nan(y):
				return y
		elif way != null and absf(x) <= 52.0 and z > 240.0 and z < 248.5:
			return way.xf.origin.y + way.TOP_Y - 0.25
	return super._gy(x, z)


func build_streets(town_root: Node3D) -> void:
	_parts()
	_laying = true
	super.build_streets(town_root)
	_laying = false
	if way != null:
		way.build(town_root)
	if gate != null:
		gate.build(town_root, lib_mat("stone.cut", 2.0, Vector3(0.47, 0.42, 0.34), 1.0))
	if rill != null:
		rill.build(town_root)
		rill.build_bridges(town_root)
		stats["rill_bridges"] = rill.bridges.size()
	for nm: String in ["GoldenWayTerrace", "PalaceGateStair", "RillWalks", "RillVerges", "RillBridges"]:
		_hand_over(town_root.get_node_or_null(nm))


## the stonework kept with the streets where the town keeps them for its sim to stand people on (`laid_down`, [[vertices,
## indices], ...]: krator/sim/town/ktown_footing.gd); nothing where it does not
func _hand_over(node: Node) -> void:
	var laid_down: Variant = get("laid_down")
	if node == null or not (laid_down is Array):
		return
	for mi_v: Node in ([node] if node is MeshInstance3D else node.find_children("*", "MeshInstance3D", true, false)):
		var A: Array = (mi_v as MeshInstance3D).mesh.surface_get_arrays(0)
		(laid_down as Array).append([A[Mesh.ARRAY_VERTEX], A[Mesh.ARRAY_INDEX]])


func build_colliders(parent: Node3D) -> void:
	super.build_colliders(parent)
	if rill != null:
		stats["colliders"] += rill.add_colliders(parent.get_node("TownCollision") as StaticBody3D)


## the golden way is the avenue: its three pairs of gates always stand open
func open_gates(open: bool) -> int:
	var n := super.open_gates(open)
	if city_root == null or not city_root.has_meta("door_rig"):
		return n
	for d_v: Variant in ((city_root.get_meta("door_rig") as Dictionary).get("doors", []) as Array):
		var d: Dictionary = d_v
		if str(d.get("id", "")).begins_with(GOLDEN_WAY + "_d"):
			d["target"] = 1.0
			d["open"] = 1.0
			KratorKitDoors._pose_entry(d)
			n += 1
	return n


## the stable is hollow (kits/xanadu 88m: 15.2 x 17.4 m, walls 0.6 m, 5.4 m to the roof deck, a 3.4 m gate in each end):
## collided by its walls, gate jambs, lintels and roof, so a laden glyptodont and the player walk in
func _lot_colliders(L: Dictionary, add_box: Callable, body: StaticBody3D) -> int:
	_parts()
	if str(L.get("id", "")) == GOLDEN_WAY:
		return way.add_colliders(body)
	if str(L.get("id", "")) == PALACE_GATE:
		return gate.add_colliders(body)
	if THINGS.has(str(L.get("key", ""))):
		return _open_colliders(L, add_box, body)
	if str(L.get("key", "")) != "xa_beast_stable":
		# a hollow kit building (its pack drawn round its interior set item's rooms): its walls, floors and stairs
		return XaRooms.add_colliders(L, body)
	var ry: float = float(L.get("ry", 0.0))
	var o := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
	var parts: Array = []   # [local centre, size]
	for s in [-1.0, 1.0]:
		parts.append([Vector3(7.3 * s, 2.7, 0.0), Vector3(0.6, 5.4, 17.4)])   # side walls
		for e in [-1.0, 1.0]:
			parts.append([Vector3(4.65 * s, 2.7, 8.4 * e), Vector3(5.9, 5.4, 0.6)])   # end walls either side of a gate
		parts.append([Vector3(0.0, 4.4, 8.4 * s), Vector3(3.4, 2.0, 0.6)])   # lintel over a gate
	parts.append([Vector3(0.0, 5.55, 0.0), Vector3(15.2, 0.3, 17.4)])   # roof deck
	for p_v: Variant in parts:
		var p: Array = p_v
		add_box.call(o + (p[0] as Vector3).rotated(Vector3.UP, ry), p[1] as Vector3, ry)
	return parts.size()


## an open-air piece: a slab under each of its floors, along its slope, and a box round each thing there
func _open_colliders(L: Dictionary, add_box: Callable, body: StaticBody3D) -> int:
	var key := str(L["key"])
	var ry := float(L.get("ry", 0.0))
	var at := Transform3D(Basis(Vector3.UP, ry), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
	for f: Array in FLOORS.get(key, []):
		var from := Vector3((f[0] + f[2]) * 0.5, f[4], f[1])
		var to := Vector3(from.x, f[5], f[3])
		var cs := CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(f[2] - f[0], 3.0, from.distance_to(to))
		cs.transform = at * Transform3D(Basis.looking_at(from - to), (from + to) * 0.5).translated_local(Vector3(0.0, -1.5, 0.0))
		body.add_child(cs)
	for t: Array in THINGS[key]:
		add_box.call(at * (Vector3(t[0] + t[2], t[4] + t[5], t[1] + t[3]) * 0.5), Vector3(t[2] - t[0], t[5] - t[4], t[3] - t[1]), ry)
	return (FLOORS.get(key, []) as Array).size() + (THINGS[key] as Array).size()


func _plan_lots() -> Array:
	var out: Array = super._plan_lots()
	for L: Dictionary in out:
		if L.has("seat"):
			L["y"] = float(L["seat"])      # set by the plan: a piece on ground made for it (the golden way, its gate, the smithy)
	_floored = out.filter(func(L: Dictionary) -> bool: return FLOORS.has(str(L.get("key", ""))))
	for L: Dictionary in _floored:
		var key := str(L["key"])
		if L.has("seat"):
			continue
		if WATERSIDE.has(key):
			L["y"] = LAKE + float(WATERSIDE[key])
		else:      # on its terrace
			var t: Array = TERRACES[key][0]
			var top := -INF
			for u: float in [t[0], (t[0] + t[2]) * 0.5, t[2]]:
				for v: float in [t[1], (t[1] + t[3]) * 0.5, t[3]]:
					var at := _lot_at(L) * Vector3(u, 0.0, v)
					top = maxf(top, _gy(at.x, at.z))
			L["y"] = top + 0.03
	return out


func _lot_at(L: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))


## the shore under the landings and quays that stand lower than it, for EsperGround.level_pads
func shore_cuts() -> Array:
	var out: Array = []
	for L: Dictionary in _plan_lots():
		if not SHORE_CUTS.has(str(L.get("key", ""))):
			continue
		var s: Array = SHORE_CUTS[str(L["key"])]
		var mid := (float(s[1]) + float(s[2])) * 0.5
		var at := _lot_at(L) * Vector3(0.0, 0.0, mid)
		out.append({"x": at.x, "z": at.z, "ry": float(L.get("ry", 0.0)), "w": s[0], "d": float(s[2]) - float(s[1]), "y": float(L["y"]) + float(s[3]),
			"bank": SHORE_BANK, "rim": 4.0, "cut": true, "fall": [float(s[4]) - mid, s[5]]})
	return out


func build_buildings(town_root: Node3D) -> void:
	super.build_buildings(town_root)
	_build_terraces(town_root)


## the terraces under the garden and the parterre: walls of cut stone from under the lowest ground up, beaten earth on top, a flight of two
## steps before the garden's gates; and the ends of its front wall at the gates
func _build_terraces(town_root: Node3D) -> void:
	var stone := MeshBuild.new()
	var earth := MeshBuild.new()
	for L: Dictionary in _floored:
		var key := str(L["key"])
		if not TERRACES.has(key):
			continue
		var at := _lot_at(L)
		var box := func(u0: float, v0: float, u1: float, v1: float, y0: float, y1: float) -> void:
			stone.box(at * (Vector3(u0 + u1, y0 + y1, v0 + v1) * 0.5), Vector3(u1 - u0, y1 - y0, v1 - v0) * 0.5, at.basis)
		var t: Array = TERRACES[key][0]
		var low := 0.0
		for u: float in [t[0], t[2]]:
			for v: float in [t[1], t[3]]:
				var p := at * Vector3(u, 0.0, v)
				low = minf(low, _gy(p.x, p.z) - at.origin.y)
		box.call(t[0], t[1], t[2], t[3], low - 0.6, -0.02)
		var kerb := 0.2      # of stone, round the earth
		box.call(t[0], t[1], t[2], t[1] + kerb, -0.05, 0.02)
		box.call(t[0], t[3] - kerb, t[2], t[3], -0.05, 0.02)
		box.call(t[0], t[1] + kerb, t[0] + kerb, t[3] - kerb, -0.05, 0.02)
		box.call(t[2] - kerb, t[1] + kerb, t[2], t[3] - kerb, -0.05, 0.02)
		earth.quad(at * Vector3(t[0] + kerb, 0.0, t[1] + kerb), at * Vector3(t[2] - kerb, 0.0, t[1] + kerb), at * Vector3(t[2] - kerb, 0.0, t[3] - kerb),
			at * Vector3(t[0] + kerb, 0.0, t[3] - kerb), Vector3.UP)
		var steps: Array = TERRACES[key][1]
		for k in (2 if not steps.is_empty() else 0):
			box.call(steps[0], float(t[3]) + 0.4 * k, steps[1], float(t[3]) + 0.4 * (k + 1), low - 0.6, -0.15 * (k + 1))
		if key == "xa_garden":
			for g: Array in GARDEN_GATES:
				box.call(float(g[0]) - 0.14, 14.44, g[0], 15.06, 0.0, 1.31)
				box.call(g[1], 14.44, float(g[1]) + 0.14, 15.06, 0.0, 1.31)
	_mi(town_root, "Terraces", stone.mesh(lib_mat("stone.cut", 2.0)))
	_mi(town_root, "TerraceTops", earth.mesh(lib_mat("earth.rammed", 2.4)))


## what is done to the kits' pieces once they are loaded: the palace gate's stair out of its own passage, the garden's gates opened
func _strip_kit_folk() -> void:
	super._strip_kit_folk()
	stats["gate_stair_tris"] = PalaceGate.clear_passage(city)
	for pk: String in city.protos.keys():
		if not pk.contains(":xa_garden#"):
			continue
		var P: Dictionary = city.protos[pk]
		for s: Dictionary in P["surfaces"]:
			s["arrays"] = _gaps_in(s["arrays"], GARDEN_GATES, 14.3, 1.5)
		P["surfaces"] = (P["surfaces"] as Array).filter(func(s: Dictionary) -> bool: return s["arrays"][Mesh.ARRAY_VERTEX] != null)      # (the panels were one)


## a surface's arrays without what of it lies between the gaps' two ends along x, past `z0` and under `y1`: the triangles that reach into one are
## cut at its ends. The arrays themselves when there are none
func _gaps_in(a: Array, gaps: Array, z0: float, y1: float) -> Array:
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(V.size()))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var changed := false
	for t in range(0, I.size(), 3):
		var polys: Array = [[_corner(a, I[t]), _corner(a, I[t + 1]), _corner(a, I[t + 2])]]
		if (polys[0] as Array).all(func(c: Dictionary) -> bool: return c["at"].z > z0 and c["at"].y < y1):
			for g: Array in gaps:
				var next: Array = []
				for p: Array in polys:
					var us: Array = p.map(func(c: Dictionary) -> float: return c["at"].x)
					if (us.max() <= g[0] + 0.001 and us.min() < g[0] - 0.001) or (us.min() >= g[1] - 0.001 and us.max() > g[1] + 0.001):
						next.append(p)
						continue
					if us.max() < g[0] - 0.001 or us.min() > g[1] + 0.001:      # (a face across, clear of the gap)
						next.append(p)
						continue
					changed = true
					next.append_array([_clip(p, g[0], 1.0), _clip(p, g[1], -1.0)].filter(func(q: Array) -> bool: return q.size() > 2))
				polys = next
		for p: Array in polys:
			for k in range(1, p.size() - 1):
				for c: Dictionary in [p[0], p[k], p[k + 1]]:
					for f: String in ["normal", "tangent", "color", "uv", "uv2"]:
						if c.has(f):
							st.call("set_" + f, c[f])
					st.add_vertex(c["at"])
	if not changed:
		return a
	st.index()
	return st.commit_to_arrays()


func _corner(a: Array, i: int) -> Dictionary:
	var c := {"at": a[Mesh.ARRAY_VERTEX][i]}
	for f: Array in [["normal", Mesh.ARRAY_NORMAL], ["color", Mesh.ARRAY_COLOR], ["uv", Mesh.ARRAY_TEX_UV], ["uv2", Mesh.ARRAY_TEX_UV2]]:
		if a[f[1]] != null:
			c[f[0]] = a[f[1]][i]
	if a[Mesh.ARRAY_TANGENT] != null:
		var T: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
		c["tangent"] = Plane(T[i * 4], T[i * 4 + 1], T[i * 4 + 2], T[i * 4 + 3])
	return c


## what of a flat polygon lies where x * side < u * side; nothing where that has no width
func _clip(poly: Array, u: float, side: float) -> Array:
	var out: Array = []
	var wide := false
	for k in poly.size():
		var p: Dictionary = poly[k]
		var q: Dictionary = poly[(k + 1) % poly.size()]
		var dp: float = (u - p["at"].x) * side
		var dq: float = (u - q["at"].x) * side
		if dp >= 0.0:
			out.append(p)
			wide = wide or dp > 0.001
		if (dp > 0.0 and dq < 0.0) or (dp < 0.0 and dq > 0.0):
			var c := p.duplicate()      # (a flat face: one normal, one tangent)
			for f: String in ["at", "uv", "uv2", "color"]:
				if p.has(f):
					c[f] = lerp(p[f], q[f], dp / (dp - dq))
			out.append(c)
	return out if wide else []


## how high one stands at (x, z): on the ground, or on what there is of a quay, a washing stair or a terrace over it
func floor_y(x: float, z: float) -> float:
	var y := _gy(x, z)
	for L: Dictionary in _floored:
		var off := Vector2(x - float(L["x"]), z - float(L["z"]))
		if off.length_squared() > 676.0:
			continue
		off = off.rotated(float(L.get("ry", 0.0)))
		for f: Array in FLOORS[str(L["key"])]:
			if off.x >= f[0] and off.x <= f[2] and off.y >= f[1] and off.y <= f[3]:
				y = maxf(y, float(L["y"]) + lerpf(f[4], f[5], inverse_lerp(f[1], f[3], off.y)))
	return y
