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

## the town's systemic venues as sim places (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3, Rulings #109-110): the builder
## (gihon/gh_city.gd) tags each venue's lot with its "venue" id; setup() makes each a place at its lot, its staff (the tiers)
## working at its door. role: the archetype's (the bonded vaults keep a store: the struck bullion lodged there)
const VENUE_PLACES := {
	"bonded_warehouse": {"name": "Bonded Bullion Vaults (Lake Gate)", "kind": "bonded_warehouse", "role": "warehouse",
		"store": "gold_bullion_kg", "tiers": ["mint_assessor", "askari"]},
	"magistrate_court": {"name": "Mint Magistrate Tribunal", "kind": "magistrate_court", "role": "civic",
		"tiers": ["mint_assessor", "hired_musketeer"]},
}
var places: Array = []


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
	var city: Variant = host.get("gh_city")
	_register_places(city.get("placed_lots") as Array if city is RefCounted else [], cits)
	crowd = host.call("spawn_xanadu_crowd", cits, "GH")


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
		var P := {"id": vid, "name": spec["name"], "kind": spec["kind"], "role": spec["role"], "key": L["key"], "kit": L["kit"],
			"lot_id": L["id"], "pos": pos, "door": door}
		if spec.has("store"):
			P["store"] = {str(spec["store"]): 0.0}
		places.append(P)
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
		qud_struck += 180
		gold_bullion_kg += 1.6
		var vault := place("bonded_warehouse")
		if vault.has("store"):
			(vault["store"] as Dictionary)["gold_bullion_kg"] = gold_bullion_kg   # the struck bullion lodged in bond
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
