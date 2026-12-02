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


func setup(host: Node3D, base_y: float) -> void:
	initial_sum = 0.0
	for v: Variant in money.values():
		initial_sum += float(v)
	_kora_cits.clear()
	var tiers := ["monk_red", "monk_gold", "monk_teal", "monk_violet", "priest", "town"]
	for i in range(32):
		var a := float(i) * TAU / 32.0
		var r := 76.0 + float(i % 3) * 8.0
		var p0 := Vector3(sin(a) * r, base_y + 1.5, cos(a) * r)
		var a_next := a + 0.55   # clockwise Kora circuit!
		var p1 := Vector3(sin(a_next) * r, base_y + 1.5, cos(a_next) * r)
		_kora_cits.append({
			"tier": tiers[i % tiers.size()],
			"home": p0,
			"work": p1,
		})
	crowd = host.call("spawn_xanadu_crowd", _kora_cits, "QB")


func step_sim(dt: float) -> void:
	sim_time += dt
	_acc += dt
	if _acc >= 4.0:
		_acc -= 4.0
		kora_turns += 12
		oil_barrels += 3.5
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
