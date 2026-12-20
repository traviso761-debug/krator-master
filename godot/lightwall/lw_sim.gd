extends Node
## Embodied Lāitwāl Great Potch Opal Line, Glassworks & Sultan's Fifth Sim (`godot/lightwall/lw_sim.gd`).

var money := {"glazier_loj": 3800.0, "fifth_treasury": 2100.0, "xanadui_bench": 2900.0, "miners": 1400.0}
var initial_sum := 0.0
var opal_carats := 0.0
var moonglass_panes := 0
var population := 360
var sim_time := 0.0
var crowd: KratorSimCrowd = null
var _acc := 0.0

## the town's systemic venues as sim places (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 no. 1, Ruling #109): the builder
## (lightwall/lw_town.gd) tags each venue's lot with its "venue" id; setup() makes each a place at its lot, its staff (the
## tiers) working at its door. role: the archetype's
const VENUE_PLACES := {
	"customs_lock_house": {"name": "Great Potch Line Fifth-Opal Royal Customs Assay Gate", "kind": "customs_lock_house",
		"role": "customs", "tiers": ["askari", "town"]},
}
var places: Array = []


func setup(host: Node3D, bench_y: float) -> void:
	initial_sum = 0.0
	for v: Variant in money.values():
		initial_sum += float(v)
	var cits: Array = []
	var tiers := ["glazier_mara", "koldlod_miner", "town", "askari"]
	for i in range(28):
		var tx := -96.0 + float(i % 8) * 26.0
		var tz := 18.0 + float(int(i / 8)) * 20.0
		cits.append({
			"tier": tiers[i % tiers.size()],
			"home": Vector3(tx, bench_y, tz),
			"work": Vector3(28.0 if i % 2 == 0 else -46.0, bench_y, 28.0),
		})
	var town: Variant = host.get("lw_town")
	_register_places(town.get("placed_lots") as Array if town is RefCounted else [], cits)
	crowd = host.call("spawn_xanadu_crowd", cits, "LW")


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


func step_sim(dt: float, vessels: Array) -> void:
	sim_time += dt
	for v_v: Variant in vessels:
		(v_v as Node3D).call("step", dt)
	_acc += dt
	if _acc >= 4.0:
		_acc -= 4.0
		opal_carats += 14.5
		moonglass_panes += 8
		# Sultan's Fifth (20%) on cut opals paid cleanly at Stair Foot Assay House
		var sale := 30.0
		var fifth := sale * 0.20
		var wage := 12.0
		money["xanadui_bench"] = float(money["xanadui_bench"]) - sale + wage
		money["glazier_loj"] = float(money["glazier_loj"]) + (sale - fifth) - wage
		money["fifth_treasury"] = float(money["fifth_treasury"]) + fifth


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in money.values():
		s += float(v)
	var err := absf(s - initial_sum)
	return {"ok": err <= 0.05, "max_err": err, "sum": s, "initial": initial_sum}
