extends "res://sanctum/sn_sim_layer.gd"
## WHAT THE BLACK NINTH HOLDS, AND WHO CARRIES IT (PLAN.md, section 7: "What comes in is a load in a drawn container with a weight, carried by somebody to a store
## that has room for it, and written in the book"). The half of the sim that counts; the people and their days are in bn_sim_layer.gd, which extends this.
##
## A HOLDER is a place ("new"), a beast ("beast:pack0") or a person (their bag: what they mean to eat; their load: what they were given to carry). A good is so many
## kilograms with a density (bn_sim_plan.gd, DENSITY), and goes no further than the pieces drawn for it hold: those that are for it first, then those for anything.
## A JOB is one way of one person: {from, to, load {good: kg}, who (which of the house's hands may take it), role, by}. `_plan_jobs` writes the list new each hour out of
## what lies where; whoever has taken one keeps it.
## MONEY is the qud, on KMoney's accounts. The fighting men are owed, not paid.

const Week := preload("res://black_ninth/bn_sim_week.gd")
const BnSimPlan := preload("res://black_ninth/bn_sim_plan.gd")

const STUFF := ["barley", "butter", "tea", "salt", "water", "dung", "iron", "ironwork", "cloth", "gunlocks", "powder", "tallow", "charcoal", "gold", "wares"]
const COIN := "qud"
const STRONGBOX := "chest:house"
const SLEEVES := "purse:house"
const DISH := {"barley": 0.18, "butter": 0.016, "tea": 0.004, "salt": 0.003, "water": 0.4}      # one meal of one person
const WORTH := {"barley": 5.0, "butter": 25.0, "tea": 60.0, "salt": 10.0, "iron": 20.0, "ironwork": 45.0, "cloth": 50.0, "gunlocks": 160.0, "powder": 90.0, "tallow": 12.0, "charcoal": 2.0, "gold": 250.0, "wares": 30.0, "dung": 0.3, "water": 0.0}
const ROT := {"butter": 0.004, "barley": 0.0006}                     # a night's share: what turns, and what the mice have
const MANAGE := {"cover": 3.0, "least": {"ironwork": 14.0, "dung": 26.0}, "min": 0.25, "max": 1.4}
const HAND_KG := 26.0                                                # what one carries down into the store at a time
const TRAY_KG := 23.0                                                # and what a page goes up with
const ACCOUNTS := [["chest:house", "house", "treasury", "the chest in the room of the Purse", 38000], ["purse:house", "house", "household", "what is in everybody's sleeves", 900], ["road:smugglers", "smugglers", "trader", "the ones with the mules", 2500],
	["road:fence", "fence", "trader", "the one who comes at night", 26000], ["road:market", "market", "trader", "the market", 30000], ["road:bashi", "bashi", "trader", "a caravan master", 4000], ["road:pilgrims", "pilgrims", "trader", "the pilgrims' sleeves", 400],
	["road:toll", "road", "trader", "whoever comes over the pass", 6000], ["player", "player", "player", "your sleeve", 0]]
## where the hands of the house stand to take a thing up or put it down
const HANDS := {"low.heap": ["heap*"], "low.unload": ["smug*", "low.fence*"], "new": ["new*"], "store": ["stow*"], "kitchen": ["ration*"], "forge": ["fo.fetch", "fo.put"], "mules": ["feed*", "dung", "trough"], "s3": ["s3.see*", "s3.pledge"], "s2": ["read*", "forge*", "poles*"],
	"s5": ["s5.guest*", "s5.glass*", "s5.beards"], "s6": ["s6.*"], "s7": ["s7.wait", "s7.ask"], "ron": ["stove*", "bench*"], "charity": ["ch.visit*"], "bench": ["bench.by"], "cistern": ["dip*"]}

## what the ones with the mules keep at their feet until they go, in case somebody should ask for it (the house has paid for it; nobody has counted it yet)
const THEIRS := {"tea": 4.0, "powder": 1.6, "gunlocks": 2.4}

var beasts: Array = []
var _beast := {}                         # id -> the beast
var _eaters := {}                        # a mess -> how many eat out of it
var _lots := {}                          # "great.26" -> {beast or "self": {good: kg}}
var _due := {}                           # who is owed for what they have unloaded: account -> {good: kg}
var sums := {}                           # what the week has brought: {raid: {good: kg}} (the report's, and the test's)
var _shops := {}                         # who sells -> the shop's record (KTrade)
## what is out of the house: read by anybody who wants to know which hooks are empty
var out := {"great": false, "small": false, "toll": false, "scouts": false}


# ================================================================================================================ how much, and how much room
func _m3(st: Dictionary) -> Vector2:
	var v := Vector2.ZERO
	for g: String in st:
		v += Vector2(float(st[g]), float(st[g]) / dens(g))
	return v


## what a cubic metre of it weighs. (A thing nobody has weighed yet weighs as much as odds and ends do)
static func dens(g: String) -> float:
	return float(BnSimPlan.DENSITY.get(g, 300.0))


func held(pid: String) -> Vector2:
	return _m3((places[pid] as Dictionary)["stock"])


## what a place's own pieces for a good hold of it (kg), and what its pieces for anything hold (kg, m3)
func _boxes(pid: String, g: String) -> Array:
	var own := 0.0
	var any := Vector2.ZERO
	for b: Dictionary in (places[pid] as Dictionary)["boxes"]:
		if str(b["good"]) == g:
			own += float(b["n"]) * minf(float(b["kg"]), float(b["m3"]) * dens(g))
		elif str(b["good"]) == "":
			any += Vector2(float(b["kg"]), float(b["m3"])) * float(b["n"])
	return [own, any]


func room_for(pid: String, g: String) -> float:
	var st: Dictionary = (places[pid] as Dictionary)["stock"]
	var mine := _boxes(pid, g)
	var any: Vector2 = mine[1]
	for q: String in st:
		var over := maxf(0.0, float(st[q]) - float(_boxes(pid, q)[0] if q != g else mine[0]))
		any -= Vector2(over, over / dens(q))
	return maxf(0.0, maxf(0.0, float(mine[0]) - float(st.get(g, 0.0))) + maxf(0.0, minf(any.x, any.y * dens(g))) - 1e-6)


## how many of a place's pieces of a kind have something in them. (Two goods in the pieces for anything are not mixed in one of them)
func pieces_at(pid: String, prop: String) -> int:
	if not places.has(pid):
		return 0
	var st: Dictionary = (places[pid] as Dictionary)["stock"]
	var n := 0
	var most := 0
	for b: Dictionary in (places[pid] as Dictionary)["boxes"]:
		if str(b["prop"]) != prop:
			continue
		most += int(b["n"])
		if str(b["good"]) != "":
			n += int(ceilf(minf(float(b["n"]), float(st.get(b["good"], 0.0)) / minf(float(b["kg"]), float(b["m3"]) * dens(str(b["good"])))) - 1e-6))
			continue
		for g: String in st:
			var over := float(st[g]) - float(_boxes(pid, g)[0])
			if over > 1e-6:
				n += int(ceilf(over / minf(float(b["kg"]), float(b["m3"]) * dens(g)) - 1e-6))
	return mini(n, most)


## a holder's goods, and its room for one of them
func _of(h: String) -> Dictionary:
	return (_beast[h.substr(6)] as Dictionary)["load"] if h.begins_with("beast:") else (places[h] as Dictionary)["stock"]


func _space(h: String, g: String) -> float:
	if not h.begins_with("beast:"):
		return room_for(h, g)
	var b: Dictionary = _beast[h.substr(6)]
	var v := _m3(b["load"])
	return maxf(0.0, minf(float(b["cap_kg"]) - v.x, (float(b["cap_m3"]) - v.y) * dens(g)) - 1e-6)


func _lay(h: String, g: String, kg: float) -> float:
	var q := minf(kg, _space(h, g))
	if q <= 1e-6:
		return 0.0
	var st := _of(h)
	st[g] = float(st.get(g, 0.0)) + q
	return q


func _bag_kg(c: Dictionary) -> float:
	return _m3(c["bag"]).x + _m3(c["load"]).x


func _load_add(c: Dictionary, g: String, kg: float) -> void:
	if kg > 0.0:
		(c["load"] as Dictionary)[g] = float((c["load"] as Dictionary).get(g, 0.0)) + kg


func _holdings() -> Dictionary:
	var tot := {}
	for g: String in STUFF:
		tot[g] = 0.0
	for id: String in place_ids:
		var st: Dictionary = (places[id] as Dictionary)["stock"]
		for g: String in st:
			tot[g] = float(tot[g]) + float(st[g])
	for c: Dictionary in citizens:
		for st: Dictionary in [c["bag"], c["load"]]:
			for g: String in st:
				tot[g] = float(tot[g]) + float(st[g])
	for b: Dictionary in beasts:
		for g: String in b["load"]:
			tot[g] = float(tot[g]) + float(b["load"][g])
	return tot


# ================================================================================================================ what there is to begin with
func _seed_stocks() -> void:
	for r: Dictionary in (BnSimPlan.Under.stores() as Array) + (BnSimPlan.Quarters.stores() as Array):
		if not STUFF.has(str(r["good"])):      # (what could not be divided: there are nine of them, and nobody eats, sells or carries them)
			continue
		_lay({"und.store": "store", "und.forge": "forge", "qua.kitchen": "kitchen"}[str(r["room"])], str(r["good"]), float(r["kg"]) * (1.0 if str(r["room"]) != "und.store" else float(r["n"])))
	for q: Array in [["mules", "dung", 38.0], ["mules", "barley", 46.0], ["forge", "iron", 70.0], ["forge", "ironwork", 12.0], ["s3", "gold", 46.0], ["new", "cloth", 30.0], ["new", "salt", 22.0], ["low.heap", "barley", 0.0]]:
		_lay(q[0], q[1], q[2])
	for pid: String in _eaters:
		if pid != "kitchen":
			for g: String in DISH:
				if g != "water":
					_lay(pid, g, float(DISH[g]) * 3.0 * 2.2 * float(_eaters[pid]))
	for c: Dictionary in citizens:      # (and what everybody has in his sleeve)
		if bool(c["resident"]):
			for g: String in DISH:
				_bag_add(c, g, float(DISH[g]) * 2.0)


func _open_accounts() -> void:
	kmoney = KMoney.new({COIN: {"name": "Qud", "talent": 0.05}})
	for q: Array in ACCOUNTS:
		kmoney.call("account", {"id": q[0], "owner": q[1], "kind": q[2], "currency": COIN, "settlement": "black_ninth", "name": q[3]})
		if int(q[4]) > 0:
			kmoney.call("mint", q[0], int(q[4]) * KMoney.MINOR, "opening")
	var specs := {}
	for g: String in STUFF:
		specs["bs_" + g] = {"label": g.capitalize(), "unit_kg": 1.0, "food": g in ["barley", "butter", "tea", "salt"], "stack": 50}
	KItems.register_goods(specs)
	books = KTownBooks.new()
	governor = KTownGovern.new(MANAGE)


func get_ledger_report() -> Dictionary:
	var h := _holdings()
	var worst := 0.0
	var rows := {}
	for g: String in ledger:
		var L: Dictionary = ledger[g]
		var res: float = float(h.get(g, 0.0)) - (float(L["opening"]) + float(L["made"]) + float(L["imported"]) - float(L["exported"]) - float(L["consumed"]) - float(L["spoiled"]) - float(L["stolen"]))
		rows[g] = {"closing": h.get(g, 0.0), "made": L["made"], "consumed": L["consumed"], "imported": L["imported"], "exported": L["exported"], "stolen": L["stolen"], "spoiled": L["spoiled"], "residual": res}
		worst = maxf(worst, absf(res))
	var mres := 0.0
	var bad: Array = kmoney.call("check")
	for b: Dictionary in bad:
		mres += float(int(b["have"]) - int(b["want"])) / float(KMoney.MINOR)
	return {"max_abs_residual": worst, "money_residual": mres, "ok": worst < 0.01 and bad.is_empty(), "goods": rows, "chest": _bal(STRONGBOX), "money_total": _money_total()}


# ================================================================================================================ what comes in, on whose back
## who carries what of a load that comes in: {beast's id: {good: kg}}. The mules take what is heavy, the horses what is worth more; a good is not split further than it must be
func _share_out(load: Dictionary, on: Array) -> Dictionary:
	var each := {}
	var at := 0
	for g: String in ["iron", "barley", "cloth", "dung", "charcoal", "gunlocks", "powder", "tea", "salt", "butter", "wares", "gold"]:
		var left := float(load.get(g, 0.0))
		while left > 1e-6 and at < on.size():
			var b: Dictionary = _beast[str(on[at])]
			var q := minf(left, minf(float(b["cap_kg"]) * 0.96, float(b["cap_m3"]) * 0.96 * dens(g)))
			each[on[at]] = {g: q}
			left -= q
			at += 1
		if left <= 1e-6:
			continue
		for id: String in on:      # (every beast has something: the rest goes on top of what there is)
			var b: Dictionary = _beast[id]
			var v := _m3(each[id])
			var q := minf(left, minf(float(b["cap_kg"]) * 0.98 - v.x, (float(b["cap_m3"]) * 0.98 - v.y) * dens(g)))
			if q > 0.5:
				each[id][g] = float((each[id] as Dictionary).get(g, 0.0)) + q
				left -= q
			if left <= 1e-6:
				break
	return each


## what those who are on their way here have with them. which: "great", "small", "toll", "smugglers", "fence", "drovers", "coal", "pasture", "stall"
func _lot(which: String, D: int) -> Dictionary:
	var key := "%s.%d" % [which, D]
	if _lots.has(key):
		return _lots[key]
	var lot := {}
	var wk: int = Week.week_of(D)
	match which:
		"great":
			var on: Array = ["pack0", "pack1", "pack2", "pack3", "pack4", "pack5"]
			for j in 12:
				on.append("horse%d" % j)
			lot = _share_out(Week.raid("great", wk)["load"], on)
		"small":
			var L: Dictionary = Week.raid("small", wk)["load"]
			for g: String in L:
				lot[g] = float(L[g]) / 8.0
		"toll":
			lot = _share_out(Week.raid("toll", wk)["load"], ["pack0", "pack1"])
		"smugglers":
			var f := func(i: int, a: float, b: float) -> float: return snappedf(lerpf(a, b, Week.dice(wk, 200 + i)), 0.5)
			lot = _share_out({"tea": f.call(1, 60.0, 90.0), "powder": f.call(2, 60.0, 88.0), "gunlocks": f.call(3, 70.0, 90.0), "cloth": f.call(4, 0.0, 40.0)}, ["smug0", "smug1", "smug2", "smug3"])
		"drovers":
			var want := clampf(430.0 + 330.0 - float(((places["kitchen"] as Dictionary)["stock"] as Dictionary).get("barley", 0.0)), 180.0, 540.0)
			lot = _share_out({"barley": want, "butter": clampf(120.0 - float(((places["kitchen"] as Dictionary)["stock"] as Dictionary).get("butter", 0.0)), 0.0, 60.0)}, ["grain0", "grain1", "grain2", "grain3", "grain4", "grain5"])
		"coal":
			var want := clampf(room_for("forge", "charcoal") - 40.0, 0.0, 180.0)
			lot = _share_out({"charcoal": want}, ["coal0", "coal1"])
		"pasture":
			lot = _share_out({"dung": 160.0}, ["pack2", "pack3", "pack4", "pack5"])
		"stall":
			for k in 8:      # (the money changer has nothing with him that he would call goods)
				if k != 7:
					lot[k] = {["wares", "cloth", "wares", "tea", "iron", "wares", "salt", ""][k]: snappedf(lerpf(9.0, 20.0, Week.dice(D, 300 + k)), 0.5)}
		"fence":
			lot = {"fence0": {"wares": snappedf(lerpf(18.0, 34.0, Week.dice(wk, 310)), 0.5)}}
	_lots[key] = lot
	return lot


## somebody sets out for the house: what they and their beasts have on them is from now on in the book
func _come_laden(c: Dictionary, which: String, D: int, led: Array) -> void:
	var L := _lot(which, D)
	for id: String in led:
		for g: String in (L.get(id, {}) as Dictionary):
			_import("beast:" + id, g, float(L[id][g]), which)
			(_beast[id] as Dictionary)["bound"] = "in"
	if which == "small":
		for g: String in L:
			_load_add(c, g, float(L[g]))
			_book("imported", g, float(L[g]))
			_sum(which, g, float(L[g]))
	elif which == "stall":
		for g: String in (L.get(int(c["k"]), {}) as Dictionary):
			_load_add(c, g, float(L[int(c["k"])][g]))
			_book("imported", g, float(L[int(c["k"])][g]))


func _import(h: String, g: String, kg: float, which: String) -> float:
	var q := _lay(h, g, kg)
	if q > 0.0:
		_book("imported", g, q)
		_sum(which, g, q)
	return q


func _sum(which: String, g: String, kg: float) -> void:
	var s: Dictionary = sums.get_or_add(which, {})
	s[g] = float(s.get(g, 0.0)) + kg


## and gone again round the last bend, with whatever they are taking: out of the book
func _gone_laden(c: Dictionary, led: Array) -> void:
	for g: String in (c["load"] as Dictionary).keys():
		_book("exported", g, _take(c["load"], g, INF))
	for id: String in led:
		var st: Dictionary = (_beast[id] as Dictionary)["load"]
		for g: String in st.keys():
			var q := _take(st, g, INF)
			_book("exported", g, q)
			_sum("sent", g, q)


# ================================================================================================================ the jobs
## the list written new, out of what lies where. Whoever has one keeps it
func _plan_jobs() -> void:
	jobs = jobs.filter(func(j: Dictionary) -> bool: return str(j["by"]) != "")
	var going := {}      # what is spoken for: "holder>good" out of it, "holder<good" into it
	for j: Dictionary in jobs:
		for g: String in j["load"]:
			if not bool(j["up"]):
				going["%s>%s" % [j["from"], g]] = float(going.get("%s>%s" % [j["from"], g], 0.0)) + float(j["load"][g])
			going["%s<%s" % [j["to"], g]] = float(going.get("%s<%s" % [j["to"], g], 0.0)) + float(j["load"][g])
	var wd := posmod(int(floorf(clock_min / 1440.0)), 7)
	var h := _hour_of(clock_min)
	# ---- the beasts that have come in, by those who led them
	for b: Dictionary in beasts:
		if str(b["state"]) != "stands" or str(b["bound"]) != "in":
			continue
		var from := "beast:" + str(b["id"])
		var who: String = {"smugglers": "smug", "fence": "fence", "market": "market", "bashi": "market"}.get(str(b["own"]), "raid")
		var st: Dictionary = b["load"]
		for g: String in st:
			var to := "low.unload" if who == "smug" else ("mules" if g == "dung" else "low.heap")
			_job(going, from, to, g, float(st[g]), [who] if g != "dung" else ["mules", "store"], "", 30.0)
	# ---- the heap in the lower court, and what the smugglers have put down
	for q: Array in [["low.heap", ["store"]], ["low.unload", ["night", "store"]]]:
		var st: Dictionary = (places[q[0]] as Dictionary)["stock"]
		for g: String in st:
			var kg := float(st[g])
			if g == "wares" and str(q[0]) == "low.unload" and (wd == 1 and h > 20.0 or wd == 2 and h < 1.2):
				continue      # (still his: he has them on a cloth in front of him)
			if str(q[0]) == "low.unload" and THEIRS.has(g) and (wd == 0 or wd == 1 and h < 2.1):
				kg = maxf(0.0, kg - float(THEIRS[g]) - float(going.get("low.unload>" + g, 0.0)))
			if g == "gold":
				_job(going, q[0], "s3", g, kg, ["raid", "store"], "sworn" if wd == 1 and h < 7.6 else "", 12.0)
				continue
			if g in ["barley", "butter", "dung"]:
				kg -= _job(going, q[0], "kitchen", g, kg, q[1])
			elif g == "charcoal":
				kg -= _job(going, q[0], "forge", g, kg, q[1])
			elif g == "iron" and float(_of("forge").get("iron", 0.0)) < 60.0:
				kg -= _job(going, q[0], "forge", g, minf(kg, HAND_KG), q[1])
			_job(going, q[0], "new", g, kg, q[1])
	# ---- what the kitchen is short of, out of what came last; and if there is none, out of the bays
	for q: Array in [["tea", 9.0, 13.0], ["salt", 14.0, 24.0], ["butter", 60.0, 110.0], ["barley", 420.0, 700.0]]:
		var g := str(q[0])
		var has := float(_of("kitchen").get(g, 0.0)) + float(going.get("kitchen<" + g, 0.0))
		if has < float(q[1]):
			var want := float(q[2]) - has
			want -= _job(going, "new", "kitchen", g, minf(want, float(_of("new").get(g, 0.0))), ["store", "mules"])
			if want > 4.0:
				_job(going, "store", "kitchen", g, minf(want, float(_of("store").get(g, 0.0))), ["store", "mules"])
	# ---- the mules' barley, and what they leave behind them
	var chest := float(_of("mules").get("barley", 0.0)) + float(going.get("mules<barley", 0.0))
	if chest < 24.0:
		_job(going, "kitchen", "mules", "barley", 26.0, ["mules"])
	var dung := float(_of("mules").get("dung", 0.0))
	if dung > 14.0:
		_job(going, "mules", "kitchen", "dung", dung - 2.0, ["mules"], "", 16.0)
	# ---- the smith's
	var bar := float(_of("forge").get("iron", 0.0)) + float(going.get("forge<iron", 0.0))
	if bar < 46.0:
		var src := "new" if float(_of("new").get("iron", 0.0)) > 8.0 else "store"
		_job(going, src, "forge", "iron", minf(HAND_KG, float(_of(src).get("iron", 0.0))), ["smith", "store"])
	if float(_of("forge").get("ironwork", 0.0)) > 22.0:
		_job(going, "forge", "new", "ironwork", float(_of("forge")["ironwork"]) - 6.0, ["smith", "store"])
	# ---- what goes out again: at night with the one who comes at night, and by day with the market's mules
	if wd == 1 and h > 20.0:
		_send(going, ["fence0", "fence1"], ["gunlocks", "cloth"], 0.45, ["night"])
	if wd == 4 and h > 7.5 and h < 15.0:
		_send(going, ["grain0", "grain1", "grain2", "grain3", "grain4", "grain5"], ["wares", "cloth", "ironwork", "iron", "salt", "gunlocks", "powder", "tea"], 5.0 / 6.0, ["store"])


## one way after another from `from` to `to`, as far as there is of the good and room for it. Gives back what it has found hands for
func _job(going: Dictionary, from: String, to: String, g: String, kg: float, who: Array, role := "", each := HAND_KG) -> float:
	var there := float(_of(from).get(g, 0.0)) - float(going.get("%s>%s" % [from, g], 0.0))
	var room := _space(to, g) - _coming(going, to, g)
	var q := minf(kg, minf(there, room))
	var done := 0.0
	while q - done > 0.05 and jobs.size() < 160:
		var one := minf(each, q - done)
		if one < 0.05:
			break
		_job_seq += 1
		jobs.append({"id": _job_seq, "from": from, "to": to, "load": {g: one}, "who": who, "role": role, "by": "", "up": false, "t": clock_min})
		done += one
	if done > 0.0:
		going["%s>%s" % [from, g]] = float(going.get("%s>%s" % [from, g], 0.0)) + done
		going["%s<%s" % [to, g]] = float(going.get("%s<%s" % [to, g], 0.0)) + done
	return done


## what is on its way into a holder, as it takes away of the room there for this good (the pieces for anything are shared)
func _coming(going: Dictionary, to: String, g: String) -> float:
	var kg := 0.0
	for q: String in STUFF:
		var c := float(going.get("%s<%s" % [to, q], 0.0))
		if c > 0.0:
			if q == g:
				kg += c
			elif to.begins_with("beast:") or float(_boxes(to, q)[0]) <= 0.0:
				kg += maxf(c, c * dens(g) / dens(q))
	return kg


## a share of what came in lately is laid on beasts that have nothing on them
func _send(going: Dictionary, on: Array, goods: Array, share: float, who: Array) -> void:
	var tag := "send.%d.%s" % [int(floorf(clock_min / 1440.0)), on[0]]
	if not _lots.has(tag):
		var all := {}
		for g: String in goods:
			all[g] = float(_of("new").get(g, 0.0)) * share
		_lots[tag] = all
	var free: Array = on.filter(func(id: String) -> bool: return str(_beast[id]["state"]) == "stands" and str(_beast[id]["zone"]) == "court" and (str(_beast[id]["bound"]) != "in" or (_beast[id]["load"] as Dictionary).is_empty()))
	for g: String in goods:
		var left := float(_lots[tag][g])
		for id: String in on:
			if str(_beast[id]["bound"]) == "out":
				left -= float((_beast[id]["load"] as Dictionary).get(g, 0.0)) + float(going.get("beast:%s<%s" % [id, g], 0.0))
		for id: String in free:
			if left < 1.0:
				break
			_beast[id]["bound"] = "out"
			left -= _job(going, "new", "beast:" + id, g, left, who)


## what is owed for a load that has been put down, or laid on a beast: at half the worth to whoever brings it, at four fifths from whoever takes it away
func _settle(from: String, to: String, load: Dictionary) -> void:
	var b := ""
	if from.begins_with("beast:"):
		b = from.substr(6)
	elif to.begins_with("beast:"):
		b = to.substr(6)
	if b == "":
		return
	var own: String = {"smugglers": "road:smugglers", "fence": "road:fence", "market": "road:market", "bashi": "road:bashi"}.get(str((_beast[b] as Dictionary)["own"]), "")
	if own == "":
		return
	for g: String in load:
		var sum := float(load[g]) * float(WORTH[g])
		if from.begins_with("beast:"):
			_pay(STRONGBOX, own, sum * 0.5, g)
		else:
			_pay(own, STRONGBOX, sum * 0.8, g)


# ================================================================================================================ what is used, and what is made of it
func _produce_hour() -> void:
	var here := {}
	for c: Dictionary in citizens:
		if str(c["act"]) == "WORK" and clock_min >= float(c["t1"]) and str(c.get("on", "")) != "":
			here[str(c["on"])] = true
	# the fire under the range, and under whatever stands on it
	if here.has("q.stoker") or here.has("q.cook"):
		_use("kitchen", "dung", 1.55)
		_use("kitchen", "water", 2.2)
	if here.has("u.smith"):
		var k := float(gov_k.get("forge", 1.0))
		var q := minf(1.3 * k, minf(float(_of("forge").get("iron", 0.0)), room_for("forge", "ironwork")))
		if q > 0.0 and _use("forge", "charcoal", 1.7 * k) > 0.0:
			_use("forge", "iron", q)
			_make("forge", "ironwork", q * 0.94)
	# what stands in the stable and thinks
	var n := 0
	for b: Dictionary in beasts:
		n += int(str(b["state"]) == "stands" and str(b["zone"]) == "court")
	if n > 0:
		_make("mules", "dung", 0.17 * n * float(gov_k.get("mules", 1.0)))
	# what is paid on the road
	if out.get("toll", false) and _hour_of(clock_min) > 8.6 and _hour_of(clock_min) < 16.9:
		var D := int(floorf(clock_min / 1440.0))
		var L := _lot("toll", D)
		for id: String in L:
			if str((_beast[id] as Dictionary)["zone"]) != "gorge" or str((_beast[id] as Dictionary)["state"]) != "stands":
				continue
			(_beast[id] as Dictionary)["bound"] = "in"
			for g: String in L[id]:
				_import("beast:" + id, g, float(L[id][g]) / 8.0, "toll")
		_pay("road:toll", STRONGBOX, 20.0 + 60.0 * Week.dice(int(clock_min / 60.0), 7), "the Sixth")


func _use(pid: String, g: String, kg: float) -> float:
	var q := _take(_of(pid), g, kg)
	if q > 0.0:
		_book("consumed", g, q)
	_short(g, kg - q)
	return q


func _make(pid: String, g: String, kg: float) -> float:
	var q := _lay(pid, g, kg)
	if q > 0.0:
		_book("made", g, q)
	return q


func _govern_hour() -> void:
	books.call("observe", clock_min, _books_totals())
	var pos := func(g: Variant) -> float:
		var n := 0.0
		for id: String in place_ids:
			n += float(((places[id] as Dictionary)["stock"] as Dictionary).get(g, 0.0))
		return n
	gov_k = governor.call("look", clock_min, books, {"forge": {"out": ["ironwork"]}, "mules": {"out": ["dung"]}}, {"ironwork": {"iron": 1.06}}, pos, {"ironwork": {"max": 90.0}})


func _night() -> void:
	var at: Array = []
	for id: String in place_ids:
		if not ((places[id] as Dictionary)["stock"] as Dictionary).is_empty():
			at.append((places[id] as Dictionary)["stock"])
	var rot: Dictionary = KTownSpoil.night(at, ROT, {"whole": false})
	for g: String in rot:
		if g != "kept":
			_book("spoiled", g, float(rot[g]))


## the shares are drawn on Sanḍē, by everybody but the ronin: they are owed
func _end_of_day() -> void:
	if posmod(int(floorf(clock_min / 1440.0)), 7) == 0:
		_pay(STRONGBOX, SLEEVES, minf(600.0, 0.02 * _bal(STRONGBOX)), "the shares")
	for k: String in _lots.keys():      # (what was carried a fortnight ago is nobody's business)
		if int(k.get_slice(".", 1)) < int(clock_min / 1440.0) - 14:
			_lots.erase(k)


# ================================================================================================================ who sells
## what the visitor can buy, and of whom: "" gives whoever is here and has something. At night the one who comes at night, or the smugglers; on Firaiḍē the market
func shop_record(pid: String = "") -> Dictionary:
	var wd := posmod(int(floorf(clock_min / 1440.0)), 7)
	var who := pid
	if who == "":
		who = {0: "smugglers", 1: "fence", 4: "market"}.get(wd, "")
	var stk := {}
	var from := ""
	match who:
		"smugglers":
			from = "low.unload"
		"fence":
			from = "low.unload"
		"market":
			from = "low.market"
	if from == "" or not places.has(from):
		return {}
	stk = (places[from] as Dictionary)["stock"]
	var prices := {}
	var buys := {}
	var room := {}
	var items := {}
	for g: String in ["wares", "tea", "salt", "cloth", "iron", "gunlocks", "powder"]:
		var each := maxi(1, int(round(float(WORTH[g]) * 1.2 * KMoney.MINOR)))
		prices[g] = each
		buys[g] = maxi(1, int(each * 0.5))
		room[g] = floorf(room_for(from, g))
		items[g] = "bs_" + g
	var was: Dictionary = _shops.get(who, {})
	var shop := {"id": "shop." + who, "name": {"smugglers": "the ones with the mules", "fence": "the one who comes at night", "market": "the market of other people's things"}[who], "keeper": who, "till": "road:" + who, "currency": COIN, "stock": stk, "prices": prices,
		"buys": buys, "room": room, "items": items}
	if was.is_empty():
		KTrade.open_shop(kmoney, shop)
	else:
		shop["ledger"] = was["ledger"]
		shop["open"] = was["open"]
	_shops[who] = shop
	return shop


## a purse as those who come from outside have it when they set out: what is over they have left at home, what is short they have been given
func _purse(acct: String, full: float) -> void:
	var n := int(roundf(full - _bal(acct))) * KMoney.MINOR
	if n > 0:
		kmoney.call("mint", acct, n, "brought from outside")
	elif n < 0:
		kmoney.call("burn", acct, -n, "left at home")
