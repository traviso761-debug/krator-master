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
	crowd = host.call("spawn_xanadu_crowd", cits, "SB")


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
