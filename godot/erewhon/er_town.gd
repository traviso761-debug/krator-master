extends "res://esper/es_town.gd"
## Erehwon town overrides: seats waterfront quay/ghat decks cleanly at -517.8 m (+2.2 m above Lake Erehwon)
## even where their lakeward steps/boats overhang the submerged harbour basin; adds the caravan stable by the halt.

## the Great Caravan's stable (kits/xanadu 88m, xa_beast_stable): on the halt's west side, its front gate (local +z, here
## facing -z) onto the caravan avenue's end at (-345, 145); the site clears every laid lot by 1 m and the ways by 2 m
## (found by a search over the laid lots and ways, 2026-12-05). Not in erewhon-laid.json (settlements/xanadu/tools/
## lay_erewhon.js writes that): added on load, so the town, the sim and the furnishing all see the same lot.
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const KKitSolids := preload("res://krator/kit_solids.gd")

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

## the waterfront's pieces, which are walked on: they are collided by their own drawn solids
const LANDINGS := ["xa_harbour_quay", "xa_quay", "xa_ghat"]
## the way up on to the harbour's quays, which the kit draws none for: their flags stand 1.1 m over the shore behind them
const QUAY_FLIGHT := {"of": "stone", "x": [2.5, 5.5], "z": -3.7, "y": 1.10, "steps": 4, "rise": 0.22, "run": -0.4, "foot": -0.6}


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


func _strip_kit_folk() -> void:
	super._strip_kit_folk()
	if city.protos.has("xanadu:xa_quay#0"):
		KKitSolids.add_flight(city.protos["xanadu:xa_quay#0"], QUAY_FLIGHT)


## a landing is collided by its decks, steps and low parts, each as it is drawn.
## the stable is hollow (kits/xanadu 88m: 15.2 x 17.4 m, walls 0.6 m, 5.4 m to the roof deck, a 3.4 m gate in each end):
## collided by its walls, gate jambs, lintels and roof, so a laden glyptodont and the player walk in
func _lot_colliders(L: Dictionary, add_box: Callable, body: StaticBody3D) -> int:
	var key := str(L.get("key", ""))
	if key in LANDINGS and city.protos.has("xanadu:%s#0" % key):
		return KKitSolids.collide(body, Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]), float(L["z"]))), city.protos["xanadu:%s#0" % key])
	if key == "xa_governor":
		return _boxes(L, _governor_boxes(), add_box)
	if key != "xa_beast_stable":
		# a hollow kit building (its pack drawn round its interior set item's rooms): its walls, floors and stairs
		return XaRooms.add_colliders(L, body)
	var parts: Array = []   # [local centre, size]
	for s in [-1.0, 1.0]:
		parts.append([Vector3(7.3 * s, 2.7, 0.0), Vector3(0.6, 5.4, 17.4)])   # side walls
		for e in [-1.0, 1.0]:
			parts.append([Vector3(4.65 * s, 2.7, 8.4 * e), Vector3(5.9, 5.4, 0.6)])   # end walls either side of a gate
		parts.append([Vector3(0.0, 4.4, 8.4 * s), Vector3(3.4, 2.0, 0.6)])   # lintel over a gate
	parts.append([Vector3(0.0, 5.55, 0.0), Vector3(15.2, 0.3, 17.4)])   # roof deck
	return _boxes(L, parts, add_box)


## boxes in a lot's own frame: [centre, size]
func _boxes(L: Dictionary, parts: Array, add_box: Callable) -> int:
	var ry: float = float(L.get("ry", 0.0))
	var o := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
	for p: Array in parts:
		add_box.call(o + (p[0] as Vector3).rotated(Vector3.UP, ry), p[1] as Vector3, ry)
	return parts.size()


## the governor's house (kits/xanadu 88k buildXaGovernor): the house and its office are solid, their doors shut; the forecourt before
## them is walked, in by its open gate (4.1 m) and up on to the portico
func _governor_boxes() -> Array:
	var parts: Array = [
		[Vector3(0.0, 4.25, -6.75), Vector3(20.0, 8.5, 11.7)],         # the house, its front wall 0.3 m of it:
		[Vector3(0.0, 5.6, -0.75), Vector3(1.7, 5.8, 0.3)],            # over the doorway, which is that deep
		[Vector3(10.0, 1.9, 4.5), Vector3(7.0, 3.8, 7.0)],             # the office wing
		[Vector3(0.0, -0.1125, 5.95), Vector3(26.0, 0.375, 12.9)],     # the paving
		[Vector3(0.0, 0.16, 0.8), Vector3(10.0, 0.32, 2.8)],           # the portico's plinth
		[Vector3(0.0, 3.76, 0.8), Vector3(10.4, 0.28, 3.0)],           # and its roof
		[Vector3(0.0, 3.9, 12.2), Vector3(6.4, 1.0, 1.2)],             # the gate's lintel
		[Vector3(-10.5, 4.5, 9.5), Vector3(0.14, 9.0, 0.14)],          # the flagpole
	]
	for s: float in [-1.0, 1.0]:
		parts.append([Vector3(5.425 * s, 4.25, -0.75), Vector3(9.15, 8.5, 0.3)])    # and either side of it
		parts.append([Vector3(14.4 * s, 1.3, 0.0), Vector3(0.6, 2.6, 24.6)])       # the court's side walls
		parts.append([Vector3(8.4 * s, 1.3, 12.2), Vector3(11.8, 2.6, 0.6)])       # its front, either side of the gate
		parts.append([Vector3(2.6 * s, 1.7, 12.2), Vector3(1.1, 3.4, 1.1)])         # the gate's posts
		parts.append([Vector3(6.0 * s, 0.4, 3.6), Vector3(0.8, 0.8, 0.8)])          # a pot
		for x: float in [1.5, 4.4]:
			parts.append([Vector3(x * s, 1.97, 1.9), Vector3(0.28, 3.3, 0.28)])     # the portico's posts
		parts.append([Vector3(4.9 * s, 1.5, 3.4), Vector3(0.1, 3.0, 0.1)])          # the awning's poles
	return parts


func _plan_lots() -> Array:
	var out: Array = super._plan_lots()
	for L_v: Variant in out:
		var L: Dictionary = L_v
		var k: String = str(L.get("key", ""))
		if k in LANDINGS:
			var land_y: float = _gy(float(L["x"]), float(L["z"]) + 4.0)
			L["y"] = maxf(land_y - 0.1, -517.8)
	return out
