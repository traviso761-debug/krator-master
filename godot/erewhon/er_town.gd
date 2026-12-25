extends "res://esper/es_town.gd"
## Erehwon town overrides: seats waterfront quay/ghat decks cleanly at -517.8 m (+2.2 m above Lake Erehwon)
## even where their lakeward steps/boats overhang the submerged harbour basin; adds the caravan stable by the halt.
## 2026-12-25: the golden way's terrace and floors (er_golden_way.gd), the palace gate's open passage (er_palace_gate.gd), the
## rill's walks and bridges (er_rill.gd), and the quays at their own waterline (xanadu/xa_shore.gd). deck_at is what they put
## over the ground: the scene's height_at (erewhon.gd) reads it for the walker, the townspeople and the camera.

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


## the loaded pieces, before the town is drawn from them: the palace gate's stair out of its own passage
func _strip_kit_folk() -> void:
	super._strip_kit_folk()
	stats["gate_stair_tris"] = PalaceGate.clear_passage(city)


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
	if str(L.get("key", "")) == XaShore.QUAY:
		return XaShore.add_quay_colliders(L, body)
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


func _plan_lots() -> Array:
	var out: Array = super._plan_lots()
	for L_v: Variant in out:
		var L: Dictionary = L_v
		var k: String = str(L.get("key", ""))
		if L.has("seat"):
			L["y"] = float(L["seat"])       # set by the plan: a piece on ground made for it (the golden way, its gate, the smithy)
		elif k == XaShore.QUAY:
			L["y"] = XaShore.quay_y(LAKE_Y)
		elif k in ["xa_harbour_quay", "xa_ghat"]:
			var land_y: float = _gy(float(L["x"]), float(L["z"]) + 4.0)
			L["y"] = maxf(land_y - 0.1, -517.8)
	return out
