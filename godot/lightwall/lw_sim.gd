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
	crowd = host.call("spawn_xanadu_crowd", cits, "LW")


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
