extends RefCounted
## Stat mods (the owner, 2026-12-04: "basic cyber and biomods that give 10% to individual stats ... equipment that can only
## be added or removed by special means ... visible when it makes sense (cyber eyes) ... unlimited mods, but install cost
## increases dramatically with each individual mod"). The catalogue is the Sim master's krator/sim/mods.json (28: a cyber
## and a bio mod for each of KProgress.SKILLS), the rules the registry's items.mods (38ed38d97, claude/sim-master-1203).
##
## A mod is equipment in its own store: the character's progress record (KProgress.mods, in install order), never on the
## worn slots or in the inventory, so it is never dragged, dropped, traded or looted off a living body. Only a fitter moves
## it: a cyber clinic (mechanics 40) for a cyber mod, a flesh-shaper (medicine 40) for a bio one. The n-th mod a body
## carries costs install_base x install_growth^(n-1) trade units (100, 200, 400 ...); taking one out costs remove_k of
## its place's fee and frees the place. n counts every installed mod, the prosthetic arms (KCombatStats.PROSTHETIC_HP's
## ids on the body) included; a people's own body parts do not. Its bonus: KProgress.effective.
##   KMods.fee_next(m)                              the fee of the next mod this body would take
##   KMods.install(m, "mod_cy_eyes", fitter, purse) -> {ok, why, fee}   fitter {at: "cyber_clinic", skill: 55}
##   KMods.remove(m, "mod_cy_eyes", fitter, purse)  -> {ok, why, fee}   purse {units: 1000}, or an account:
##                                                  {money: <KMoney>, account: "player", to: "till:clinic"} (the fee in
##                                                  Talents, paid from the account's own currency through the changers)
##   KMods.visible_looks(m)                         the looks the figure draws (meshes owed by the character-modelling side)

const KProgress := preload("res://krator/kprogress.gd")
const KGamePace := preload("res://krator/game_pace.gd")
const DATA := "res://krator/sim/mods.json"

## the registry's items.mods (its values the fallback until kparams.gd is on this line)
static var R: Dictionary = KGamePace.read("items.mods", {"stat_bonus": 0.1, "stack": "add", "install_base": 100.0, "install_growth": 2.0, "remove_k": 0.5,
	"fitters": {"cyber": {"at": "cyber_clinic", "skill": "mechanics", "min": 40.0}, "bio": {"at": "flesh_shaper", "skill": "medicine", "min": 40.0}}})
static var _mods: Dictionary = {}


static func catalogue() -> Dictionary:
	if _mods.is_empty() and FileAccess.file_exists(DATA):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		if d is Dictionary:
			for m_v: Variant in ((d as Dictionary).get("mods", []) as Array):
				_mods[str((m_v as Dictionary)["id"])] = m_v
	return _mods


static func mod(id: String) -> Dictionary:
	return catalogue().get(id, {})


## the prosthetics the body carries (they count toward n): its record's mods (the preset's, as KCombatStats'
## configure_from_kchar and install_prosthetic keep them) that are KCombatStats.PROSTHETIC_HP's ids; a people's own body
## parts (any other mod id there) do not count
static func prosthetics(m: Object) -> Array:
	var out: Array = []
	var pr: Variant = m.get("preset") if m != null else null
	if pr is Dictionary:
		for id_v: Variant in ((pr as Dictionary).get("mods", []) as Array):
			var id := str(id_v)
			if KCombatStats.PROSTHETIC_HP.has(id) and not out.has(id):
				out.append(id)
	return out


## every installed mod on the body: n
static func count(m: Object) -> int:
	return (KProgress.of(m).get("mods") as Array).size() + prosthetics(m).size()


## the fee of the mod at place n (1-based)
static func fee_at(n: int) -> float:
	return float(R.get("install_base", 100.0)) * pow(float(R.get("install_growth", 2.0)), float(maxi(n, 1) - 1))


static func fee_next(m: Object) -> float:
	return fee_at(count(m) + 1)


## may this fitter work this mod? {ok, why}
static func can_fit(md: Dictionary, fitter: Dictionary) -> Dictionary:
	var F: Dictionary = (R.get("fitters", {}) as Dictionary).get(str(md.get("kind", "")), {})
	if F.is_empty():
		return {"ok": false, "why": "No one fits a mod of that kind."}
	if str(fitter.get("at", "")) != str(F.get("at", "")):
		return {"ok": false, "why": "%s is fitted only at a %s." % [str(md.get("n", "That mod")), str(F.get("at", "")).replace("_", " ")]}
	if float(fitter.get("skill", 0.0)) < float(F.get("min", 40.0)):
		return {"ok": false, "why": "This %s has not the %s to fit it (%.0f of %.0f)." % [str(F.get("at", "")).replace("_", " "), str(F.get("skill", "")), float(fitter.get("skill", 0.0)), float(F.get("min", 40.0))]}
	return {"ok": true, "why": ""}


static func _pay(purse: Dictionary, fee: float) -> bool:
	if purse.get("money") is RefCounted:
		return _pay_account(purse, fee)
	if float(purse.get("units", 0.0)) + 1e-6 < fee:
		return false
	purse["units"] = float(purse.get("units", 0.0)) - fee
	return true


## the fee (Talents) from a KMoney account (krator/items/kmoney.gd) to the fitter's, or out of the world when none is
## named; all of it or nothing
static func _pay_account(purse: Dictionary, fee: float) -> bool:
	var km: RefCounted = purse["money"]
	var from: String = str(purse.get("account", ""))
	if not km.call("has", from):
		return false
	var cur: String = str((km.call("acct", from) as Dictionary)["currency"])
	var need: int = int(km.call("cost_in", int(roundf(fee * 100.0)), "talent", cur))
	if int(km.call("balance", from)) < need:
		return false
	var to: String = str(purse.get("to", ""))
	if to != "" and km.call("has", to):
		return int(km.call("exchange", from, to, need, "a mod's fee")) > 0
	return int(km.call("burn", from, need, "a mod's fee", true)) == need


static func install(m: Object, id: String, fitter: Dictionary, purse: Dictionary) -> Dictionary:
	var md := mod(id)
	if md.is_empty() or m == null:
		return {"ok": false, "why": "No such mod.", "fee": 0.0}
	var p: RefCounted = KProgress.of(m)
	var have: Array = p.get("mods")
	if have.has(id):
		return {"ok": false, "why": "%s is fitted already." % str(md["n"]), "fee": 0.0}
	var f := can_fit(md, fitter)
	if not bool(f["ok"]):
		return {"ok": false, "why": f["why"], "fee": 0.0}
	var fee := fee_next(m)
	if not _pay(purse, fee):
		return {"ok": false, "why": "The fitting costs %.0f; there is not enough." % fee, "fee": fee}
	have.append(id)
	p.call("apply", m)
	return {"ok": true, "why": "", "fee": fee}


static func remove(m: Object, id: String, fitter: Dictionary, purse: Dictionary) -> Dictionary:
	var md := mod(id)
	var p: RefCounted = KProgress.of(m) if m != null else null
	if md.is_empty() or p == null or not (p.get("mods") as Array).has(id):
		return {"ok": false, "why": "No such mod is fitted.", "fee": 0.0}
	var f := can_fit(md, fitter)
	if not bool(f["ok"]):
		return {"ok": false, "why": f["why"], "fee": 0.0}
	var have: Array = p.get("mods")
	var place := have.find(id) + 1 + prosthetics(m).size()
	var fee := fee_at(place) * float(R.get("remove_k", 0.5))
	if not _pay(purse, fee):
		return {"ok": false, "why": "Taking it out costs %.0f; there is not enough." % fee, "fee": fee}
	have.erase(id)
	p.call("apply", m)
	return {"ok": true, "why": "", "fee": fee}


## the looks the figure draws: the visible mods only
static func visible_looks(m: Object) -> Array:
	var out: Array = []
	for id_v: Variant in (KProgress.of(m).get("mods") as Array):
		var md := mod(str(id_v))
		if bool(md.get("visible", false)):
			out.append({"id": str(id_v), "where": str(md.get("where", "")), "look": str(md.get("look", ""))})
	return out
