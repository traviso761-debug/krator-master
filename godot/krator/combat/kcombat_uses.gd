class_name KCombatUses
extends RefCounted
## What a character can do by hand besides fighting: tend a wound, splint a limb, mend armour or a machine, throw a stone
## or a knife, take a gene shot, run a cyber mod. Each is opened by what it carries (a bandage, a medkit, a repair kit,
## throwing knives, a shot) or what is in its body (a cyber mod), and done as well as its skill (medicine, mechanics,
## ranged) lets it. The ability bar draws them (KCombatAbilities "use" records); kparty_combat.use_tool does them.
##
##   KCombatUses.ensure_items()                       the supplies registered with KItems (once)
##   KCombatUses.open_to(m, stats)                    [{id, row, left}] the uses this member has now
##
## A row:
##   label, glyph, tip      what the bar shows                         needs  {item: [ids, any of them]} | {mod: "cyber"} | {}
##   do                     tend | splint | repair | throw | dose | purge                    skill  the skill it is done with
##   cool                   seconds before it can be done again        reach  metres to whom it is done (tend, splint, repair)
##   range, dmg, type, poise, flight    a throw's                       status {effect: amount} a dose puts on
##   clears, cuts           a purge's: effects gone, and effects taken down by an amount

const KItems := preload("res://krator/items/kitems.gd")

## the supplies these need, as items (a host that has its own may register them first: ensure_items keeps theirs)
const SUPPLIES := {
	"bandage": {"n": "Bandages", "kg": 0.05, "cat": "gear", "mat": "cloth", "stack": 10},
	"medkit": {"n": "Field medkit", "kg": 1.2, "cat": "gear", "mat": "cloth", "stack": 3},
	"repair_kit": {"n": "Repair kit", "kg": 2.5, "cat": "tool", "mat": "iron", "stack": 3},
	"throwing_knife": {"n": "Throwing knife", "kg": 0.2, "cat": "weapon", "mat": "iron", "stack": 8},
	"gene_regen": {"n": "Regenerative gene shot", "kg": 0.1, "cat": "gear", "mat": "glass", "stack": 5},
	"gene_adrenal": {"n": "Adrenal gene shot", "kg": 0.1, "cat": "gear", "mat": "glass", "stack": 5},
	"purgative": {"n": "Purgative", "kg": 0.1, "cat": "gear", "mat": "glass", "stack": 5},
	"ration": {"n": "Trail ration", "kg": 0.4, "cat": "food", "kind": "food", "mat": "food", "stack": 6, "goods": true},     # (goods: eaten, not wielded; it has no prop)
	"waterskin": {"n": "Waterskin", "kg": 1.6, "cat": "gear", "mat": "cloth", "stack": 1},
}
## a full waterskin's draughts (the member's meta "skin_draughts": a camp by water fills it again)
const SKIN_DRAUGHTS := 6
## how much one takes off the meter: a ration, any other food (times its quality), a draught from a skin, any other drink
const PROVISION_FILL := {"ration": 45.0, "food": 38.0, "skin": 35.0, "drink": 50.0}

const USES := {
	"tend": {"label": "Tend wounds", "glyph": "bandage", "do": "tend", "skill": "medicine", "cool": 3.0, "reach": 2.5,
		"needs": {"item": ["bandage", "medkit"]},
		"tip": "Bind the worst-hurt one near (or yourself): its worst open wounds dressed (they stop festering and heal three times as fast), bleeding slowed or stopped, a little blood and the worst limb back. A medkit also cleans out infection.\nUses a bandage (or a medkit); better with medicine"},
	"revive": {"label": "Revive", "glyph": "pulse", "do": "revive", "skill": "medicine", "cool": 4.0, "reach": 2.5,
		"needs": {"item": ["bandage", "medkit"]},
		"tip": "Kneel by one of your own who is down and still breathing: the bleeding stopped, blood and a little ease given; the dying are stabilised, and one with blood enough comes to.
Uses a bandage (a medkit does more); better with medicine"},
	"splint": {"label": "Splint a limb", "glyph": "splint", "do": "splint", "skill": "medicine", "cool": 6.0, "reach": 2.5,
		"needs": {"item": ["medkit"]},
		"tip": "Set a broken bone or a crippled limb (not a severed one) so it bears weight again and the bone knits.\nUses a medkit"},
	"repair": {"label": "Repair", "glyph": "wrench", "do": "repair", "skill": "mechanics", "cool": 5.0, "reach": 2.5,
		"needs": {"item": ["repair_kit"]},
		"tip": "Mend what is near: armour plate back, a prosthetic or a machine's limbs, a shield recharged, EMP and corrosion cleared.\nUses a repair kit; better with mechanics"},
	"throw_stone": {"label": "Throw a stone", "glyph": "stone", "do": "throw", "skill": "ranged", "cool": 2.0, "range": 14.0, "flight": 0.45,
		"dmg": 6.0, "type": "blunt", "poise": 22.0, "needs": {},
		"tip": "Anyone can: a stone at the mark, little harm but it rocks them (poise)"},
	"throw_knife": {"label": "Throw a knife", "glyph": "knife", "do": "throw", "skill": "ranged", "cool": 1.4, "range": 12.0, "flight": 0.3,
		"dmg": 16.0, "type": "pierce", "poise": 6.0, "needs": {"item": ["throwing_knife"]}, "spend": "throwing_knife",
		"tip": "A thrown blade: it bleeds them. Uses a throwing knife"},
	"gene_regen": {"label": "Regeneration gene", "glyph": "helix", "do": "dose", "cool": 20.0, "needs": {"item": ["gene_regen"]},
		"status": {"regenerating": 1.0},
		"tip": "A gene shot: for twenty seconds every limb mends, bleeding stops, blood comes back. Uses one shot"},
	"gene_adrenal": {"label": "Adrenal surge", "glyph": "helix", "do": "dose", "cool": 20.0, "needs": {"item": ["gene_adrenal"]},
		"status": {"adrenal": 1.0},
		"tip": "A gene shot: for twelve seconds 30% faster, poise back at nearly twice the pace. Uses one shot"},
	"purge": {"label": "Purge", "glyph": "flask", "do": "purge", "cool": 10.0, "needs": {"item": ["purgative"]},
		"clears": ["poisoned", "suffocating", "breathless", "corroding"], "cuts": {"radiation": 0.3, "tainted": 0.2},
		"tip": "Poison, choking and acid out of the body; some radiation and taint. Uses a purgative"},
	"sneak": {"label": "Sneak", "glyph": "sneak", "do": "sneak", "skill": "stealth", "cool": 0.3, "needs": {},
		"tip": "Move quietly (again to walk openly): 60% of the pace and no running, but foes notice it only close by, the more so with stealth, in the dark and from behind. A blow on one that has not noticed it cannot be met, and lands 1.6 times as hard; a buried Stalker may not feel its tread"},
	"rally": {"label": "Rally", "glyph": "rally", "do": "rally", "skill": "leadership", "cool": 30.0, "needs": {},
		"tip": "Steady the side: every comrade within 12 m takes heart (the more with leadership), and one running stands again. A leader near lifts morale all the while"},
	"eat": {"label": "Eat", "glyph": "bowl", "do": "eat", "cool": 3.0, "needs": {"food": "food"},
		"tip": "Eat something it carries (a ration first): hunger down. Hungry, its wind and focus come back slower; starving, nothing cheers it"},
	"drink": {"label": "Drink", "glyph": "waterskin", "do": "drink", "cool": 3.0, "needs": {"food": "drink"},
		"tip": "A draught from its waterskin (or a drink it carries): thirst down. A camp by water fills the skin again"},
	"overclock": {"label": "Overclock", "glyph": "chip", "do": "dose", "cool": 25.0, "needs": {"mod": "cyber"},
		"status": {"overclocked": 1.0},
		"tip": "A cyber mod run hot: for ten seconds its own clock runs 30% fast. Needs a cyber mod"},
	"targeting": {"label": "Targeting", "glyph": "reticle", "do": "dose", "cool": 25.0, "needs": {"mod": "cyber"},
		"status": {"targeting": 1.0},
		"tip": "A cyber eye locks on: for fifteen seconds its blows land 20% more often. Needs a cyber mod"},
}

static var _registered := false


static func ensure_items() -> void:
	if _registered:
		return
	_registered = true
	for id: String in SUPPLIES:
		if not KItems.has_item(id):
			KItems.register(id, SUPPLIES[id])


## does this member carry a cyber mod: a prosthetic in its fight record, an installed mod, or a "body_mods" meta naming one
static func has_cyber(m: Node3D, st: KCombatStats = null) -> bool:
	for bm: Variant in m.get_meta("body_mods", []):
		if String(bm).begins_with("cyber"):
			return true
	if st != null:
		if st.status.prosthetics > 0:
			return true
		for im: String in st.installed_mods:
			if im.contains("cyber") or im.contains("prosthetic"):
				return true
	return false


## how many of the first carried item of `ids` it has, and which: [id, n] (["", 0] when none)
static func carried(m: Node3D, ids: Array) -> Array:
	var inv: RefCounted = m.get("inv")
	if inv == null:
		return ["", 0]
	for id: Variant in ids:
		var n := int(inv.call("count", String(id)))
		if n > 0:
			return [String(id), n]
	return ["", 0]


## the uses open to it now, in the table's order: [{id, row, left}] (left -1: nothing spent)
static func open_to(m: Node3D, st: KCombatStats = null) -> Array:
	ensure_items()
	var out: Array = []
	for id: String in USES:
		var row: Dictionary = USES[id]
		var needs: Dictionary = row["needs"]
		var left := -1
		if needs.has("item"):
			var c := carried(m, needs["item"])
			if int(c[1]) <= 0:
				continue
			left = 0
			for iid: Variant in needs["item"]:
				left += int(carried(m, [iid])[1])
		if String(needs.get("mod", "")) == "cyber" and not has_cyber(m, st):
			continue
		if needs.has("food"):
			var pv := provision(m, String(needs["food"]))
			if pv.is_empty():
				continue
			left = int(pv["left"])
		out.append({"id": id, "row": row, "left": left})
	return out


## what it would eat or drink now (`kind` food | drink): {id, skin (a draught from a waterskin), left, fill} ({} when
## nothing). A ration before other food; a waterskin with draughts in it before a drink it would use up
static func provision(m: Node3D, kind: String) -> Dictionary:
	var inv: RefCounted = m.get("inv")
	if inv == null:
		return {}
	var best := {}
	var left := 0
	for pg_name: String in ["body", "pack"]:
		for p_v: Variant in inv.call("page", pg_name):
			if p_v == null:
				continue
			var id := String((p_v as Dictionary)["id"])
			var n := int((p_v as Dictionary)["n"])
			if kind == "drink" and id.contains("waterskin"):
				var d := int(m.get_meta("skin_draughts", SKIN_DRAUGHTS))
				if d > 0 and (best.is_empty() or not bool(best["skin"])):
					best = {"id": id, "skin": true, "fill": float(PROVISION_FILL["skin"])}
					left += d
				continue
			var rec := KItems.get_item(id)
			if String(rec.get("kind", "")) != kind or (kind == "food" and String(rec.get("cat", "")) != "food" and id != "ration"):
				continue
			left += n
			var q := float(rec.get("quality", 1.0))
			var fl := float(PROVISION_FILL["ration"]) if id == "ration" else float(PROVISION_FILL[kind]) * q
			if best.is_empty() or (id == "ration" and String(best["id"]) != "ration" and not bool(best["skin"])):
				best = {"id": id, "skin": false, "fill": fl}
	if best.is_empty():
		return {}
	best["left"] = left
	return best


## take one of the first carried of `ids` from its inventory; the id spent, "" if none
static func spend(m: Node3D, ids: Array) -> String:
	var c := carried(m, ids)
	if int(c[1]) <= 0:
		return ""
	(m.get("inv") as RefCounted).call("remove", String(c[0]), 1)
	return String(c[0])


## what a body near needs from a tender: bleeding, blood lost, a limb low. 0 when nothing
static func wound_need(st: KCombatStats) -> float:
	var need := 0.0
	for z: String in KCombatStats.LIMBS:
		var l: Dictionary = st.limbs[z]
		if bool(l.get("severed", false)):
			continue
		need += float(l["bleed_rate"]) * 2.0 + (1.0 - float(l["hp"]) / maxf(float(l["max_hp"]), 1.0)) * 0.5
	need += (1.0 - st.blood_pool / maxf(st.max_blood_pool, 1.0))
	need += 0.5 * KCombatWounds.open_untreated(st) + KCombatWounds.worst_infection(st)
	return need if need > 0.02 else 0.0


## what a body near needs from a mender: armour lost from what it had, a prosthetic or a machine's limbs hurt, its shield
## down, EMP or acid on it. `armor0` its plate as it came to the fight. 0 when nothing
static func repair_need(st: KCombatStats, armor0: Dictionary) -> float:
	var need := 0.0
	for z: String in KCombatStats.LIMBS:
		var l: Dictionary = st.limbs[z]
		var a0: Dictionary = armor0.get(z, {})
		for key: String in ["armor_cut", "armor_blunt", "armor_pierce"]:
			need += maxf(0.0, float(a0.get(key, 0.0)) - float(l.get(key, 0.0)))
		if String(l.get("prosthetic_id", "")) != "" or st.status.is_machine:
			need += 1.0 - float(l["hp"]) / maxf(float(l["max_hp"]), 1.0)
	if st.shield_max > 0.0:
		need += 1.0 - st.shield / st.shield_max
	need += st.status.level("emp") + st.status.level("corroding")
	return need if need > 0.02 else 0.0
