extends Node
## Embodied Gihon Sultan's Mint, Fifth Assessment, Golden Tears & Garrison Payroll Sim (`godot/gihon/gh_sim.gd`).

var money := {"mint_treasury": 14000.0, "golden_tears": 3600.0, "garrison": 4200.0, "merchants": 5200.0}
var initial_sum := 0.0
var qud_struck := 0
var gold_bullion_kg := 0.0
var opal_fifth_kg := 0.0
var population := 640
var sim_time := 0.0
var crowd: KratorSimCrowd = null
var _acc := 0.0


func setup(host: Node3D, city_y: float) -> void:
	initial_sum = 0.0
	for v: Variant in money.values():
		initial_sum += float(v)
	var cits: Array = []
	var tiers := ["askari", "mint_assessor", "house_golden_tears", "hired_musketeer", "town"]
	for i in range(28):
		var a := float(i) * TAU / 28.0
		var r := 24.0 if i < 14 else 135.0
		var cx := cos(a) * r
		var cz := 40.0 + sin(a) * r
		cits.append({
			"tier": tiers[i % tiers.size()],
			"home": Vector3(cx, city_y, cz),
			"work": Vector3(0.0 if i % 2 == 0 else -48.0, city_y, 28.0 if i % 2 == 0 else 72.0),
		})
	crowd = host.call("spawn_xanadu_crowd", cits, "GH")


func step_sim(dt: float, vessels: Array) -> void:
	sim_time += dt
	for v_v: Variant in vessels:
		(v_v as Node3D).call("step", dt)
	_acc += dt
	if _acc >= 4.0:
		_acc -= 4.0
		qud_struck += 180
		gold_bullion_kg += 1.6
		opal_fifth_kg += 0.42
		# Closed double-entry flow: merchants pay Fifth to mint_treasury, mint pays garrison/tears, garrison spends at bazaar
		var fifth := 44.0
		var pay_garr := 26.0
		var tears_ret := 12.0
		var trade_spend := 32.0
		money["merchants"] = float(money["merchants"]) - fifth + trade_spend
		money["mint_treasury"] = float(money["mint_treasury"]) + fifth - pay_garr - tears_ret
		money["garrison"] = float(money["garrison"]) + pay_garr - (trade_spend * 0.75)
		money["golden_tears"] = float(money["golden_tears"]) + tears_ret - (trade_spend * 0.25)


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in money.values():
		s += float(v)
	var err := absf(s - initial_sum)
	return {"ok": err <= 0.05, "max_err": err, "sum": s, "initial": initial_sum}
