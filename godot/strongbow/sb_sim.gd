extends Node
## Embodied Strongbow Lift-Toll, Salvage & Transit Simulation (`godot/strongbow/sb_sim.gd`).

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")

var money := {"treasury": 4200.0, "garrison": 1150.0, "salvagers": 840.0, "order": 620.0}
var initial_sum := 0.0
var lift_cycles := 0
var cargo_lifted_tons := 0.0
var population := 320
var sim_time := 0.0
var crowd: KratorSimCrowd = null
var _acc := 0.0

## the town's systemic venues as sim places (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3; core/region/MERCENARIES-SCOPE.md
## 3 no. 6): the builder (strongbow/sb_arcology.gd) tags each venue's lot with its "venue" id; setup() makes each a place at
## its lot, its staff (the tiers) working at its door. role: the archetype's
const VENUE_PLACES := {
	"lift_head_customs": {"name": "Great Counterweight Lift-Head Customshouse (Lip Customs Fort)", "kind": "customs_house",
		"role": "customs", "tiers": ["askari", "town"]},
	"mercenary_bourse": {"name": "Two Horns Muster Court (Mercenary Bourse #6)", "kind": "mercenary_bourse", "role": "hall",
		"tiers": ["askari", "caravaneer"]},
}
var places: Array = []


func setup(host: Node3D, foot_y: float) -> void:
	initial_sum = 0.0
	for v: Variant in money.values():
		initial_sum += float(v)
	var cits: Array = []
	var tiers := ["askari", "town", "caravaneer", "koldlod_miner"]
	for i in range(28):
		var a := float(i) * TAU / 28.0
		var r := 20.0 + float(i % 5) * 12.0
		var x0 := cos(a) * r
		var z0 := 72.0 + sin(a) * r * 0.65
		cits.append({
			"tier": tiers[i % tiers.size()],
			"home": Vector3(x0, foot_y, z0),
			"work": Vector3(clampf(-x0 * 0.5, -20.0, 20.0), foot_y, 28.0 if (i % 2 == 0) else 94.0),
		})
	var arco: Variant = host.get("arcology")
	_register_places(arco.get("placed_lots") as Array if arco is RefCounted else [], cits)
	crowd = host.call("spawn_xanadu_crowd", cits, "SB")


## one place per venue lot (VENUE_PLACES), its door 3 m before the lot's front (+z turned by the lot's ry); its staff walk
## from 10 m out to the door (on the ground under them: the lot's own height)
func _register_places(lots: Array, cits: Array) -> void:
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
		places.append({"id": vid, "name": spec["name"], "kind": spec["kind"], "role": spec["role"], "key": L["key"], "kit": L["kit"],
			"lot_id": L["id"], "pos": pos, "door": door})
		for t_v: Variant in (spec["tiers"] as Array):
			cits.append({"tier": str(t_v), "home": door + fwd * 10.0, "work": door})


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


func step_sim(dt: float, lifts: Array) -> void:
	sim_time += dt
	_acc += dt
	if _acc >= 4.0:
		_acc -= 4.0
		lift_cycles += maxi(1, lifts.size())
		cargo_lifted_tons += 2.4
		# Double-entry closed transfers: salvagers pay toll to treasury, treasury pays wage + alms
		var toll := 18.0
		var wage := 12.0
		var alms := 6.0
		money["salvagers"] = float(money["salvagers"]) - toll + wage
		money["treasury"] = float(money["treasury"]) + toll - wage - alms
		money["garrison"] = float(money["garrison"]) + alms


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in money.values():
		s += float(v)
	var err := absf(s - initial_sum)
	return {"ok": err <= 0.05, "max_err": err, "sum": s, "initial": initial_sum}
