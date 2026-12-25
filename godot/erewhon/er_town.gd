extends "res://esper/es_town.gd"
## Erehwon town overrides: seats waterfront quay/ghat decks cleanly at -517.8 m (+2.2 m above Lake Erehwon)
## even where their lakeward steps/boats overhang the submerged harbour basin; adds the caravan stable by the halt; makes
## the open-air pieces solid thing by thing, and says how high one stands on them (floor_y).

## the Great Caravan's stable (kits/xanadu 88m, xa_beast_stable): on the halt's west side, its front gate (local +z, here
## facing -z) onto the caravan avenue's end at (-345, 145); the site clears every laid lot by 1 m and the ways by 2 m
## (found by a search over the laid lots and ways, 2026-12-05). Not in erewhon-laid.json (settlements/xanadu/tools/
## lay_erewhon.js writes that): added on load, so the town, the sim and the furnishing all see the same lot.
const XaRooms := preload("res://xanadu/xa_rooms.gd")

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

## the waterside pieces and how far under the shore's level each is set down: the small quay's deck is 1.15 m over its foot
const WATERSIDE := {"xa_harbour_quay": 0.0, "xa_quay": 0.95, "xa_ghat": 0.0}
## the open-air pieces, which one walks about on and in, as the kit draws them (measured on their meshes), in the lot's own frame (u along its
## front, v out of it, heights over its foot). What there is to walk on besides the ground, decks and washing stairs with their kerbs:
## [u, v, to u, to v, its height at the first v, at the last]
const FLOORS := {
	"xa_harbour_quay": [[-17.0, -5.0, 17.0, 4.05, -0.28, -0.28], [-17.0, 4.05, 17.0, 5.1, 0.0, 0.0]],
	"xa_quay": [[-12.2, -3.7, 12.2, 3.75, 1.15, 1.15]],
	"xa_ghat": [[-9.4, -8.0, 9.4, -2.0, -0.28, -0.28], [-9.4, -2.0, 9.4, 8.0, -0.11, -2.75],
		[-12.1, -8.0, -9.4, -2.0, 0.73, 0.73], [-12.1, -2.0, -9.4, 8.0, 0.71, -1.93], [9.4, -8.0, 12.1, -2.0, 0.73, 0.73], [9.4, -2.0, 12.1, 8.0, 0.71, -1.93]],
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
	# the walls and the piers at their corners, the pavilion's posts and seat, benches, the chorten, the lamps, what stands of the gate's three arches
	"xa_garden": [[-19.15, -15.15, 19.15, -14.35, 0.0, 1.46], [-19.15, -14.35, -18.35, 15.15, 0.0, 1.46], [18.35, -14.35, 19.15, 15.15, 0.0, 1.46],
		[-19.15, -15.15, -17.45, -13.45, 0.0, 2.5], [17.45, -15.15, 19.15, -13.45, 0.0, 2.5],
		[-2.95, -13.15, -2.65, -12.85, 0.0, 3.7], [2.65, -13.15, 2.95, -12.85, 0.0, 3.7], [-2.95, -9.15, -2.65, -8.85, 0.0, 3.7], [2.65, -9.15, 2.95, -8.85, 0.0, 3.7],
		[-2.6, -13.0, 2.6, -12.4, 0.0, 0.7], [-11.3, -11.35, -8.7, -10.65, 0.0, 0.9], [8.7, -11.35, 11.3, -10.65, 0.0, 0.9], [-16.1, -12.1, -13.9, -9.9, 0.0, 4.3],
		[-8.05, -7.05, -7.95, -6.95, 0.0, 3.5], [7.95, -7.05, 8.05, -6.95, 0.0, 3.5], [-8.05, 12.95, -7.95, 13.05, 0.0, 3.5], [7.95, 12.95, 8.05, 13.05, 0.0, 3.5],
		[-8.6, 14.35, -3.8, 15.65, 0.0, 3.0], [-2.9, 14.35, 2.9, 15.65, 0.0, 3.4], [3.8, 14.35, 8.3, 15.65, 0.0, 3.0]],
	# its hedges, as far as they stand out of the slope
	"xa_parterre": [[-3.75, -3.8, -0.85, -3.25, 0.0, 0.5], [0.85, -3.8, 3.75, -3.25, 0.0, 0.5], [-3.85, -3.25, -3.4, 3.8, 0.0, 0.5], [3.4, -3.25, 3.85, 3.8, 0.0, 0.5]],
}

var _waterside: Array = []      # the lots with FLOORS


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
	return true


## the stable is hollow (kits/xanadu 88m: 15.2 x 17.4 m, walls 0.6 m, 5.4 m to the roof deck, a 3.4 m gate in each end):
## collided by its walls, gate jambs, lintels and roof, so a laden glyptodont and the player walk in
func _lot_colliders(L: Dictionary, add_box: Callable, body: StaticBody3D) -> int:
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
	_waterside = out.filter(func(L: Dictionary) -> bool: return WATERSIDE.has(str(L.get("key", ""))))
	for L: Dictionary in _waterside:
		L["y"] = maxf(_gy(float(L["x"]), float(L["z"]) + 4.0) - 0.1, -517.8) - float(WATERSIDE[str(L["key"])])
	return out


## how high one stands at (x, z): on the ground, or on what there is of a quay or a washing stair over it
func floor_y(x: float, z: float) -> float:
	var y := _gy(x, z)
	for L: Dictionary in _waterside:
		var off := Vector2(x - float(L["x"]), z - float(L["z"]))
		if off.length_squared() > 400.0:
			continue
		off = off.rotated(float(L.get("ry", 0.0)))
		for f: Array in FLOORS[str(L["key"])]:
			if off.x >= f[0] and off.x <= f[2] and off.y >= f[1] and off.y <= f[3]:
				y = maxf(y, float(L["y"]) + lerpf(f[4], f[5], inverse_lerp(f[1], f[3], off.y)))
	return y
