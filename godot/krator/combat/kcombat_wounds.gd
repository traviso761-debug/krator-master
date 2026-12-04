class_name KCombatWounds
extends RefCounted
## Wounds as records (krator/combat/STATES.md, item 7): a serious hit leaves a wound on its limb, not only less hp. A
## wound is plain data on KCombatStats.wounds:
##   {limb, kind, size 0..1, treated, infected 0..1, healed 0..1}
##   kind   cut | puncture | laceration | bruise | fracture | burn
## In a fight a wound hurts: the untreated keep a floor under the pain (KCombatStats.tick_pain); a fracture holds its
## limb crippled until it is splinted. Over hours (advance, which the host calls as time passes) an untreated open wound
## festers: infection grows, a fever comes on (the "fevered" status) and, far gone, it poisons the blood (septic);
## treated wounds heal, faster than the untreated, and a big one leaves a scar (KCombatStats.scars). Tend treats the
## worst open wounds and cleans an infected one with a medkit; Splint treats a fracture. A machine's or a prosthetic's
## limb takes no wounds. Plain data and pure functions: nothing here touches a node.
##
##   KCombatWounds.record(stats, zone, damage, dmg_type, newly_crippled)     (KCombatStats.apply_limb_damage calls it)
##   KCombatWounds.advance(stats, hours)                                    time passes: festering, fever, healing
##   KCombatWounds.treat(stats, n, clean)                                   Tend's: the worst n open wounds dressed

const KINDS := {
	"cut": {"label": "Cut", "open": true, "infect": 0.08, "pain": 14.0},
	"puncture": {"label": "Puncture", "open": true, "infect": 0.11, "pain": 16.0},
	"laceration": {"label": "Laceration", "open": true, "infect": 0.09, "pain": 18.0},
	"burn": {"label": "Burn", "open": true, "infect": 0.10, "pain": 22.0},
	"bruise": {"label": "Bruise", "open": false, "infect": 0.0, "pain": 6.0},
	"fracture": {"label": "Fracture", "open": false, "infect": 0.0, "pain": 26.0},
}
## the kind of wound a kind of harm leaves
const OF_TYPE := {"cut": "cut", "pierce": "puncture", "arcane": "puncture", "blast": "laceration", "fire": "burn", "heat": "burn",
	"laser": "burn", "acid": "burn", "cold": "burn", "blunt": "bruise", "blunt_g": "bruise"}
const MIN_DMG := 6.0                # a hit under this leaves no wound
const MAX_WOUNDS := 12              # (past this, a fresh one deepens the worst of its kind on that limb)
const FEVER_LINE := 0.3             # infection where a fever comes on
const SEPTIC_LINE := 0.7            # where it poisons the blood
const SCAR_SIZE := 0.3              # a wound this big or bigger leaves a scar


static func record(st: KCombatStats, zone: String, dmg: float, dmg_type: String, newly_crippled: bool) -> void:
	if (dmg < MIN_DMG or not OF_TYPE.has(dmg_type)) and not newly_crippled:
		return
	var kind := String(OF_TYPE.get(dmg_type, "bruise"))
	if newly_crippled and kind in ["bruise", "laceration"]:
		kind = "fracture"
	var size := clampf(dmg / 40.0, 0.1, 1.0)
	if kind == "fracture":
		size = maxf(size, 0.6)
	# a second blow of the same kind to the same limb deepens the wound still open there
	for w_v: Variant in st.wounds:
		var w: Dictionary = w_v
		if String(w["limb"]) == zone and String(w["kind"]) == kind and not bool(w["treated"]):
			w["size"] = minf(1.0, float(w["size"]) + size * 0.6)
			return
	if st.wounds.size() >= MAX_WOUNDS:
		var worst: Dictionary = {}
		for w_v2: Variant in st.wounds:
			if String((w_v2 as Dictionary)["limb"]) == zone and (worst.is_empty() or float(w_v2["size"]) > float(worst["size"])):
				worst = w_v2
		if not worst.is_empty():
			worst["size"] = minf(1.0, float(worst["size"]) + size * 0.4)
		return
	st.wounds.append({"limb": zone, "kind": kind, "size": size, "treated": false, "infected": 0.0, "healed": 0.0})


## the pain its wounds keep under it: open untreated ones most, an infected one more
static func pain_floor(st: KCombatStats) -> float:
	var p := 0.0
	for w_v: Variant in st.wounds:
		var w: Dictionary = w_v
		var k: Dictionary = KINDS.get(String(w["kind"]), KINDS["bruise"])
		p += float(k["pain"]) * float(w["size"]) * (1.0 - float(w["healed"])) * (0.4 if bool(w["treated"]) else 1.0)
		p += float(w["infected"]) * 25.0
	return p


static func worst_infection(st: KCombatStats) -> float:
	var m := 0.0
	for w_v: Variant in st.wounds:
		m = maxf(m, float((w_v as Dictionary)["infected"]))
	return m


static func open_untreated(st: KCombatStats) -> int:
	var n := 0
	for w_v: Variant in st.wounds:
		var w: Dictionary = w_v
		if not bool(w["treated"]) and bool(KINDS.get(String(w["kind"]), KINDS["bruise"])["open"]):
			n += 1
	return n


## dress the worst `n` untreated wounds (bleeding first, then the biggest); `clean` (a medkit) takes infection down by
## that much. A fracture is Splint's. Returns the wounds dressed
static func treat(st: KCombatStats, n: int, clean: float = 0.0) -> Array:
	var todo: Array = st.wounds.filter(func(w: Dictionary) -> bool: return not bool(w["treated"]) and String(w["kind"]) not in ["fracture", "bruise"])
	todo.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ab := float(st.limbs[a["limb"]]["bleed_rate"]) > 0.05
		var bb := float(st.limbs[b["limb"]]["bleed_rate"]) > 0.05
		if ab != bb:
			return ab
		return float(a["size"]) + float(a["infected"]) > float(b["size"]) + float(b["infected"]))
	var done: Array = todo.slice(0, n)
	for w: Dictionary in done:
		w["treated"] = true
	if clean > 0.0:
		for w2_v: Variant in st.wounds:
			var w2: Dictionary = w2_v
			w2["infected"] = maxf(0.0, float(w2["infected"]) - clean)
	return done


## Splint's: the fracture on that limb set
static func set_fracture(st: KCombatStats, limb: String) -> bool:
	for w_v: Variant in st.wounds:
		var w: Dictionary = w_v
		if String(w["limb"]) == limb and String(w["kind"]) == "fracture" and not bool(w["treated"]):
			w["treated"] = true
			return true
	return false


## time passes: `hours` of it. Open untreated wounds fester; the fever follows the worst; far gone, the blood is poisoned;
## wounds heal (treated three times as fast), the limbs and the blood come back; a healed big one leaves a scar.
## Returns what happened: {scarred: [..], fever, septic, healed: n}
static func advance(st: KCombatStats, hours: float) -> Dictionary:
	var out := {"scarred": [], "healed": 0, "fever": 0.0, "septic": false}
	if hours <= 0.0:
		return out
	var steps := maxi(1, int(ceil(hours)))
	var h := hours / float(steps)
	for _i in steps:
		for w_v: Variant in st.wounds:
			var w: Dictionary = w_v
			var k: Dictionary = KINDS.get(String(w["kind"]), KINDS["bruise"])
			if bool(k["open"]):
				if bool(w["treated"]):
					w["infected"] = maxf(0.0, float(w["infected"]) - 0.02 * h)
				else:
					w["infected"] = minf(1.0, float(w["infected"]) + float(k["infect"]) * float(w["size"]) * h)
			var rate := 1.0 / (6.0 + float(w["size"]) * 40.0)
			if not bool(w["treated"]) and String(w["kind"]) != "bruise":
				rate /= 3.0
			if String(w["kind"]) == "fracture" and not bool(w["treated"]):
				rate = 0.0                       # (an unset bone does not knit)
			if float(w["infected"]) > FEVER_LINE:
				rate *= 0.3
			w["healed"] = minf(1.0, float(w["healed"]) + rate * h)
		# the healed close; a big one leaves its mark
		for i in range(st.wounds.size() - 1, -1, -1):
			var wd: Dictionary = st.wounds[i]
			if float(wd["healed"]) >= 1.0:
				if float(wd["size"]) >= SCAR_SIZE:
					st.scars.append({"limb": wd["limb"], "kind": wd["kind"]})
					(out["scarred"] as Array).append(wd)
				st.wounds.remove_at(i)
				out["healed"] = int(out["healed"]) + 1
		# the body mends round them: each limb's hp, slower with a wound open on it; an unset fracture holds it crippled
		for z: String in KCombatStats.LIMBS:
			var l: Dictionary = st.limbs[z]
			if bool(l.get("severed", false)) or String(l.get("prosthetic_id", "")) != "":
				continue
			var open_here := false
			var unset := false
			for w3_v: Variant in st.wounds:
				var w3: Dictionary = w3_v
				if String(w3["limb"]) != z:
					continue
				if not bool(w3["treated"]) and String(w3["kind"]) != "bruise":
					open_here = true
				if String(w3["kind"]) == "fracture" and not bool(w3["treated"]):
					unset = true
			var cap := float(l["max_hp"]) * (0.3 if unset else 1.0)
			l["hp"] = minf(cap, maxf(float(l["hp"]), float(l["hp"]) + float(l["max_hp"]) * (0.015 if open_here else 0.04) * h))
			l["crippled"] = unset or float(l["hp"]) < 0.0
			l["bleed_rate"] = maxf(0.0, float(l["bleed_rate"]) - 0.5 * h)
		st.blood_pool = minf(st.max_blood_pool, st.blood_pool + 4.0 * h)
		# the worst infection: a fever, and past the septic line the blood poisoned and the chest failing
		var inf := worst_infection(st)
		if inf > SEPTIC_LINE:
			st.apply_limb_damage("chest", 3.0 * inf * h, "toxic", false)      # (a day and more of it kills)
			st.blood_pool = maxf(0.0, st.blood_pool - 3.0 * inf * h)
			out["septic"] = true
	var fever := clampf((worst_infection(st) - FEVER_LINE) / (1.0 - FEVER_LINE) * 1.4, 0.0, 1.0) if worst_infection(st) > FEVER_LINE else 0.0
	set_fever(st, fever)
	out["fever"] = fever
	st.pain = pain_floor(st)
	return out


static func set_fever(st: KCombatStats, level: float) -> void:
	if level <= 0.0:
		st.status.levels.erase("fevered")
	else:
		st.status.levels["fevered"] = level


## a line for the status window: "Cut · L.Arm · bleeding" with its tip
static func describe(st: KCombatStats, w: Dictionary) -> Dictionary:
	var k: Dictionary = KINDS.get(String(w["kind"]), KINDS["bruise"])
	var limb := String({"head": "Head", "chest": "Chest", "stomach": "Stomach", "left_arm": "L.Arm", "right_arm": "R.Arm", "left_leg": "L.Leg",
		"right_leg": "R.Leg"}.get(String(w["limb"]), String(w["limb"]).capitalize()))
	var state := PackedStringArray()
	if float(st.limbs[w["limb"]]["bleed_rate"]) > 0.05 and bool(k["open"]) and not bool(w["treated"]):
		state.append("bleeding")
	if float(w["infected"]) > SEPTIC_LINE:
		state.append("septic")
	elif float(w["infected"]) > FEVER_LINE:
		state.append("infected")
	elif float(w["infected"]) > 0.05:
		state.append("festering")
	state.append("dressed" if bool(w["treated"]) and String(w["kind"]) != "fracture" else ("splinted" if bool(w["treated"]) else ("unset" if String(w["kind"]) == "fracture" else ("" if String(w["kind"]) == "bruise" else "open"))))
	var label := "%s · %s" % [String(k["label"]), limb]
	var sz := "a small" if float(w["size"]) < 0.3 else ("a" if float(w["size"]) < 0.7 else "a deep")
	var tip := "%s %s on the %s, %d%% healed. %s" % [sz, String(k["label"]).to_lower(), String(w["limb"]).replace("_", " "), int(float(w["healed"]) * 100.0),
		"Dressed: it heals, and does not fester." if bool(w["treated"]) and String(w["kind"]) != "fracture" else
		("Splinted: the bone knits." if bool(w["treated"]) else
		("Unset: the limb stays crippled until it is splinted (a medkit)." if String(w["kind"]) == "fracture" else
		("It heals by itself." if String(w["kind"]) == "bruise" else "Open: it festers over hours until it is dressed (Tend).")))]
	if float(w["infected"]) > 0.05:
		tip += " Infection %d%%%s." % [int(float(w["infected"]) * 100.0), ": a fever" if float(w["infected"]) > FEVER_LINE else ""]
	var col := Color(0.85, 0.3, 0.3) if "bleeding" in state or "septic" in state else (Color(0.8, 0.75, 0.3) if "infected" in state or "festering" in state or "unset" in state
		else (Color(0.55, 0.75, 0.55) if bool(w["treated"]) else Color(0.78, 0.55, 0.45)))
	return {"label": label + "".join(PackedStringArray(Array(state).filter(func(s): return s != "").map(func(s): return " · " + s))), "tip": tip, "color": col,
		"harmful": not bool(w["treated"]) or float(w["infected"]) > FEVER_LINE}
