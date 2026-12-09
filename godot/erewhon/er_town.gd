extends "res://esper/es_town.gd"
## Erehwon town overrides: seats waterfront quay/ghat decks cleanly at -517.8 m (+2.2 m above Lake Erehwon)
## even where their lakeward steps/boats overhang the submerged harbour basin; adds the caravan stable by the halt.

## the Great Caravan's stable (kits/xanadu 88m, xa_beast_stable): on the halt's west side, its front gate (local +z, here
## facing -z) onto the caravan avenue's end at (-345, 145); the site clears every laid lot by 1 m and the ways by 2 m
## (found by a search over the laid lots and ways, 2026-12-05). Not in erewhon-laid.json (settlements/xanadu/tools/
## lay_erewhon.js writes that): added on load, so the town, the sim and the furnishing all see the same lot.
const XaRooms := preload("res://xanadu/xa_rooms.gd")

const STABLE_LOT := {"id": "er.lot.stable", "kit": "xanadu", "key": "xa_beast_stable", "v": 0, "cls": "trade", "civic": false,
	"x": -344.0, "z": 166.0, "ry": PI, "w": 20.0, "d": 23.0, "h": 8.0, "people": 0}


func load_data() -> bool:
	if not super.load_data():
		return false
	var lots: Array = laid.get("lots", [])
	var have := false
	for L_v: Variant in lots:
		if str((L_v as Dictionary).get("id", "")) == str(STABLE_LOT["id"]):
			have = true
			break
	if not have:
		var L: Dictionary = STABLE_LOT.duplicate()
		L["y"] = _gy(float(L["x"]), float(L["z"]))
		lots.append(L)
	return true


## the stable is hollow (kits/xanadu 88m: 15.2 x 17.4 m, walls 0.6 m, 5.4 m to the roof deck, a 3.4 m gate in each end):
## collided by its walls, gate jambs, lintels and roof, so a laden glyptodont and the player walk in
func _lot_colliders(L: Dictionary, add_box: Callable, body: StaticBody3D) -> int:
	if str(L.get("key", "")) != "xa_beast_stable":
		# a hollow kit building (its pack drawn round its interior set item's rooms): its walls, floors and stairs
		return XaRooms.add_colliders(L, body) if str(L.get("kit", "")) in ["xanadu", "qiblai"] else 0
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
		if k in ["xa_harbour_quay", "xa_quay", "xa_ghat"]:
			var land_y: float = _gy(float(L["x"]), float(L["z"]) + 4.0)
			L["y"] = maxf(land_y - 0.1, -517.8)
	return out
