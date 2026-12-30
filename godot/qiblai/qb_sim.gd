extends Node
## Embodied Qiblai Prismarchy Kora Pilgrimage & Oilfield Sim (`godot/qiblai/qb_sim.gd`).

var money := {"decree_treasury": 9500.0, "monasteries": 3200.0, "oil_guild": 2400.0, "pilgrim_waqf": 1800.0}
var initial_sum := 0.0
var kora_turns := 0
var oil_barrels := 0.0
var population := 480
var sim_time := 0.0
var crowd: KratorSimCrowd = null
var _acc := 0.0
var _kora_cits: Array = []

## the town's systemic venues as sim places (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3; core/region/MERCENARIES-SCOPE.md
## 3 no. 6; core/region/MONASTERY-NETWORK-SCOPE.md HM-03): the builder (qiblai/qb_city.gd) tags each venue's lot with its
## "venue" id; setup() makes each a place at its lot, its staff (the tiers) working at its door. role: the archetype's (a
## transshipment yard keeps a store: the oil barrels staged there for the tank-wagons)
const VENUE_PLACES := {
	"transshipment_caravanserai": {"name": "Catch Tank-Wagon & Camel Transshipment Caravanserai", "kind": "transshipment_yard",
		"role": "warehouse", "store": "oil_barrels", "tiers": ["caravaneer", "town"]},
	"magistrate_court": {"name": "Prismatic Council Magistrate Tribunal", "kind": "magistrate_court", "role": "civic",
		"tiers": ["priest", "town"]},
	"order_chapterhouse": {"name": "Order of Historians HM-03 Saffron Spoke Monastery", "kind": "order_chapterhouse",
		"role": "religious", "tiers": ["monk_gold", "monk_gold"]},
	"mercenary_bourse": {"name": "Two Horns Muster Court (Mercenary Bourse #6-South)", "kind": "mercenary_bourse", "role": "hall",
		"tiers": ["hired_musketeer", "askari"]},
}
var places: Array = []


func setup(host: Node3D, base_y: float) -> void:
	initial_sum = 0.0
	for v: Variant in money.values():
		initial_sum += float(v)
	_kora_cits.clear()
	var tiers := ["monk_red", "monk_gold", "monk_teal", "monk_violet", "priest", "town"]
	for i in range(32):
		var a := float(i) * TAU / 32.0
		var r := 50.5 + float(i % 3) * 2.1   # dedicated inlaid Kora circumambulation ring (clear of stairs, basins & arcades)
		var p0 := Vector3(sin(a) * r, base_y + 0.1, cos(a) * r)
		var a_next := a + 0.55   # clockwise Kora circuit!
		var p1 := Vector3(sin(a_next) * r, base_y + 0.1, cos(a_next) * r)
		_kora_cits.append({
			"tier": tiers[i % tiers.size()],
			"home": p0,
			"work": p1,
		})
	var city: Variant = host.get("city")
	_register_places(city.get("placed_lots") as Array if city is RefCounted else [], base_y)
	crowd = host.call("spawn_xanadu_crowd", _kora_cits, "QB")


## one place per venue lot (VENUE_PLACES), its door 3 m before the lot's front (+z turned by the lot's ry); its staff walk
## from the square 10 m out to the door
func _register_places(lots: Array, base_y: float) -> void:
	places.clear()
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var vid := str(L.get("venue", ""))
		if vid == "" or not VENUE_PLACES.has(vid):
			continue
		var spec: Dictionary = VENUE_PLACES[vid]
		var fwd := Vector3(sin(float(L["ry"])), 0.0, cos(float(L["ry"])))
		var pos := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
		var door := pos + fwd * (float(L["d"]) * 0.5 + 3.0)
		var P := {"id": vid, "name": spec["name"], "kind": spec["kind"], "role": spec["role"], "key": L["key"], "kit": L["kit"],
			"lot_id": L["id"], "pos": pos, "door": door}
		if spec.has("store"):
			P["store"] = {str(spec["store"]): 0.0}
		places.append(P)
		for t_v: Variant in (spec["tiers"] as Array):
			_kora_cits.append({"tier": str(t_v), "home": Vector3(door.x + fwd.x * 10.0, base_y + 1.5, door.z + fwd.z * 10.0),
				"work": Vector3(door.x, base_y + 1.5, door.z)})


## the place of a venue id ({} if the town has none)
func place(vid: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["id"]) == vid:
			return P_v
	return {}


## the place standing on a lot ({} for a lot that is not a venue)
func place_for_lot(lot_id: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["lot_id"]) == lot_id:
			return P_v
	return {}


func step_sim(dt: float) -> void:
	sim_time += dt
	_acc += dt
	if _acc >= 4.0:
		_acc -= 4.0
		kora_turns += 12
		oil_barrels += 3.5
		var yard := place("transshipment_caravanserai")
		if yard.has("store"):
			(yard["store"] as Dictionary)["oil_barrels"] = oil_barrels   # staged at the yard for the Catch tank-wagons
		# Balanced double-entry transfers: oil_guild pays tithe + lamp_oil to treasury/monasteries/waqf
		var tithe := 22.0
		var alms := 14.0
		var lamp_oil := 8.0
		money["oil_guild"] = float(money["oil_guild"]) - tithe - lamp_oil
		money["decree_treasury"] = float(money["decree_treasury"]) + tithe - alms
		money["monasteries"] = float(money["monasteries"]) + alms + lamp_oil * 0.5
		money["pilgrim_waqf"] = float(money["pilgrim_waqf"]) + lamp_oil * 0.5


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in money.values():
		s += float(v)
	var err := absf(s - initial_sum)
	return {"ok": err <= 0.05, "max_err": err, "sum": s, "initial": initial_sum}
