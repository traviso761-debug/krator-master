class_name KCombatStatus
extends RefCounted
## What is happening to a fighter's body besides the blows: burning, freezing, poison, radiation, phase-shifted and the
## rest. One per KCombatStats (stats.status). Each effect is a meter, its `level` 0 up to its cap, fed by a hazard's dose,
## a strike's payload or a blast, and draining at its own rate when nothing feeds it. KCombatBrain ticks it (damage over
## time, a paralysis at full, a kill past a lethal line) and reads its multipliers (how fast the fighter moves and acts,
## its local clock); KCombatStats asks it whether physical harm reaches the body; KCombatDirector asks it whether a
## physical blow can land, and how the odds tilt.
##
## The effects are the hazard system's (core/tags hazardEffects: burn freeze suffocate poison corrode bleed hold drown
## misfortune shock paralysis damage stasis emp; HAZARD_EFFECT maps them) and the Ancient's Valley's (biomes/
## ancientsvalley: rad, taint, crushing gravity, lift, aging), plus phase-shifted (no physical harm, either way).
##
##   st.status.apply("burning", 0.6)                 a payload: add to the meter
##   st.status.dose("burn", 5.0, dt)                 a hazard's effect at its dose (units a second): the meter fills
##   st.status.level("poisoned")                     0 when absent

const PHYSICAL := ["blunt", "cut", "pierce"]

## every effect: how its meter behaves and what it does at level 1 (scaled by the level, unless a line says otherwise)
##   cap        the meter's top (radiation and taint soak past 1)
##   decay      level lost a second when nothing feeds it (a timed effect: 1/seconds)
##   dmg        hp a second, of `dmg_type`, spread over `limbs`         blood   blood a second
##   slow       how much slower it moves and acts (0.6: at 40 %)          time    its local clock (stasis 0.05, aging 3)
##   poise      poise regeneration's multiplier at full (0.4: 40 %)      roll    added to the odds against it (+) / its own
##   full       what a full meter does: "paralysis" (paralysed for full_s), "kill", "fall" (dropped when it ends)
##   no_act     it cannot strike or move while the effect lasts           rooted  it cannot walk (it can strike)
##   immune     no physical harm reaches it, and its own physical blows pass through
##   machine    only a machine or a prosthetic feels it (EMP)             lines   radiation's: [sick, mutate, lethal]
const DEFS := {
	"burning": {"cap": 1.0, "decay": 0.22, "dmg": 11.0, "dmg_type": "fire", "limbs": ["chest", "stomach", "left_arm", "right_arm", "left_leg", "right_leg"], "slow": 0.0, "poise": 0.6, "colour": Color(1.0, 0.45, 0.08)},
	"freezing": {"cap": 1.0, "decay": 0.10, "dmg": 1.5, "dmg_type": "cold", "limbs": ["left_arm", "right_arm", "left_leg", "right_leg"], "slow": 0.65, "full": "paralysis", "full_s": 2.5, "colour": Color(0.55, 0.85, 1.0)},
	"poisoned": {"cap": 1.0, "decay": 0.035, "dmg": 3.0, "dmg_type": "toxic", "limbs": ["stomach"], "blood": 0.8, "slow": 0.15, "poise": 0.4, "colour": Color(0.45, 0.9, 0.2)},
	"radiation": {"cap": 1.6, "decay": 0.0015, "dmg": 0.0, "blood": 0.0, "lines": [0.35, 0.7, 1.0], "slow": 0.0, "colour": Color(0.6, 1.0, 0.3)},
	"phased": {"cap": 1.0, "decay": 0.125, "immune": true, "colour": Color(0.45, 0.95, 1.0)},
	"suffocating": {"cap": 1.0, "decay": 0.5, "dmg": 6.0, "dmg_type": "toxic", "limbs": ["chest"], "slow": 0.35, "poise": 0.3, "colour": Color(0.7, 0.7, 0.6)},
	"corroding": {"cap": 1.0, "decay": 0.08, "dmg": 4.0, "dmg_type": "acid", "limbs": ["chest", "stomach", "left_arm", "right_arm", "left_leg", "right_leg", "head"], "armor_eat": 0.04, "colour": Color(0.85, 0.9, 0.2)},
	"shocked": {"cap": 1.0, "decay": 0.8, "poise_hit": 45.0, "slow": 0.5, "colour": Color(0.7, 0.8, 1.0)},
	"paralysed": {"cap": 1.0, "decay": 0.25, "no_act": true, "colour": Color(0.9, 0.9, 0.5)},
	"held": {"cap": 1.0, "decay": 0.35, "rooted": true, "colour": Color(0.6, 0.45, 0.3)},
	"stasis": {"cap": 1.0, "decay": 0.2, "time": 0.05, "immune": true, "no_act": true, "colour": Color(0.8, 0.8, 1.0)},
	"aging": {"cap": 1.0, "decay": 0.3, "time": 3.0, "dmg": 1.0, "dmg_type": "time", "limbs": ["chest"], "colour": Color(0.9, 0.8, 0.6)},
	"crushed": {"cap": 1.0, "decay": 0.5, "slow": 0.56, "poise": 0.5, "dmg": 6.0, "dmg_type": "blunt_g", "limbs": ["chest", "left_leg", "right_leg"], "colour": Color(0.5, 0.4, 0.7)},
	"lifted": {"cap": 1.0, "decay": 0.4, "no_act": true, "full": "fall", "rise": 1.6, "colour": Color(0.75, 0.6, 1.0)},
	"emp": {"cap": 1.0, "decay": 0.12, "machine": true, "no_act": true, "colour": Color(0.4, 0.7, 1.0)},
	"tainted": {"cap": 1.6, "decay": 0.002, "lines": [0.5, 1.0, 99.0], "colour": Color(0.7, 0.3, 0.8)},
	"misfortune": {"cap": 1.0, "decay": 0.0008, "roll": 0.15, "colour": Color(0.5, 0.5, 0.5)},
	"blinded": {"cap": 1.0, "decay": 0.3, "roll_own": 0.3, "colour": Color(0.3, 0.3, 0.3)},
	# the weather's, not a flame's or a frost's (core/hazard's ambient hot and cold rows, KHazardExposure): heat
	# exhaustion and the cold's numbness build slowly, slow and tire, and never paralyse
	"overheated": {"cap": 1.0, "decay": 0.02, "dmg": 0.6, "dmg_type": "heat", "limbs": ["chest", "head"], "slow": 0.35, "poise": 0.45, "colour": Color(1.0, 0.75, 0.4)},
	"breathless": {"cap": 1.0, "decay": 0.05, "dmg": 1.2, "dmg_type": "toxic", "limbs": ["chest"], "slow": 0.3, "poise": 0.4, "colour": Color(0.75, 0.7, 0.6)},
	"chilled": {"cap": 1.0, "decay": 0.02, "dmg": 0.5, "dmg_type": "cold", "limbs": ["left_arm", "right_arm", "left_leg", "right_leg"], "slow": 0.4, "poise": 0.6, "colour": Color(0.8, 0.9, 1.0)},
	# an infected wound's fever (KCombatWounds sets its level as time passes; it does not drain by itself)
	"fevered": {"cap": 1.0, "decay": 0.0, "slow": 0.25, "poise": 0.6, "roll_own": 0.12, "colour": Color(0.95, 0.55, 0.35)},
	# nerve (KCombatMorale sets them from morale; they do not drain by themselves): blows go astray, the guard is looser
	"shaken": {"cap": 1.0, "decay": 0.0, "roll_own": 0.06, "poise": 0.85, "colour": Color(0.85, 0.75, 0.45)},
	"breaking": {"cap": 1.0, "decay": 0.0, "roll_own": 0.14, "poise": 0.7, "colour": Color(0.9, 0.55, 0.3)},
	"routed": {"cap": 1.0, "decay": 0.0, "roll_own": 0.25, "colour": Color(0.95, 0.4, 0.3)},
	# want (KCombatNeeds sets them from the sim's meters; they do not drain by themselves)
	"hungry": {"cap": 1.0, "decay": 0.0, "colour": Color(0.78, 0.66, 0.38)},
	"starving": {"cap": 1.0, "decay": 0.0, "slow": 0.12, "poise": 0.75, "colour": Color(0.85, 0.5, 0.3)},
	"thirsty": {"cap": 1.0, "decay": 0.0, "colour": Color(0.5, 0.7, 0.85)},
	"parched": {"cap": 1.0, "decay": 0.0, "slow": 0.15, "poise": 0.7, "roll_own": 0.06, "colour": Color(0.9, 0.6, 0.35)},
	"weary": {"cap": 1.0, "decay": 0.0, "colour": Color(0.6, 0.6, 0.75)},
	"exhausted": {"cap": 1.0, "decay": 0.0, "slow": 0.15, "poise": 0.7, "roll_own": 0.08, "colour": Color(0.55, 0.5, 0.8)},
	"cold": {"cap": 1.0, "decay": 0.0, "colour": Color(0.7, 0.85, 0.95)},
	"hypothermic": {"cap": 1.0, "decay": 0.0, "slow": 0.2, "poise": 0.6, "roll_own": 0.08, "colour": Color(0.55, 0.75, 1.0)},
	# a blow to the head, a guard broken: the world swims a moment
	"dazed": {"cap": 1.0, "decay": 0.35, "slow": 0.25, "roll_own": 0.2, "poise": 0.6, "colour": Color(0.95, 0.85, 0.5)},
	# boons: what a gene shot or a cyber mod puts on (KCombatUses). `boon` marks them good; `heal` hp a second spread over
	# the limbs (and `clot` bleeding stopped a second); `haste` faster; `time` above 1 its own clock running fast
	"regenerating": {"cap": 1.0, "decay": 0.05, "heal": 4.0, "clot": 0.6, "boon": true, "colour": Color(0.35, 1.0, 0.55)},
	"adrenal": {"cap": 1.0, "decay": 0.08, "haste": 0.3, "poise": 1.8, "boon": true, "colour": Color(1.0, 0.4, 0.55)},
	"overclocked": {"cap": 1.0, "decay": 0.1, "time": 1.3, "boon": true, "colour": Color(0.3, 0.95, 0.95)},
	"targeting": {"cap": 1.0, "decay": 0.066, "roll_own": -0.2, "boon": true, "colour": Color(1.0, 0.25, 0.25)},
}

## a hazard's effect (core/tags hazardEffects) as the status it feeds, and how much a unit of its dose fills the meter
const HAZARD_EFFECT := {
	"burn": ["burning", 0.08], "freeze": ["freezing", 0.10], "suffocate": ["suffocating", 0.2], "poison": ["poisoned", 0.06],
	"corrode": ["corroding", 0.05], "hold": ["held", 1.0], "drown": ["suffocating", 0.25], "misfortune": ["misfortune", 0.0005],
	"shock": ["shocked", 0.1], "paralysis": ["paralysed", 0.12], "stasis": ["stasis", 1.0], "emp": ["emp", 0.01],
	"heatstroke": ["overheated", 0.05], "chill": ["chilled", 0.05], "choke": ["breathless", 0.05],
	"rad": ["radiation", 0.01], "radiation": ["radiation", 0.01], "taint": ["tainted", 0.01], "aging": ["aging", 1.0],
	"crushing": ["crushed", 0.2], "lift": ["lifted", 1.0], "phase": ["phased", 1.0], "blind": ["blinded", 0.5],
}

signal changed(effect: String, level: float)
signal crossed(effect: String, line: int)       # radiation or taint past a line: 0 sick, 1 mutate, 2 lethal
signal burst(effect: String)                    # a full meter: paralysis, a fall

var levels: Dictionary = {}           # effect -> level
var fed: Dictionary = {}              # effect -> true when fed this tick (it does not drain while fed)
var lines_passed: Dictionary = {}     # effect -> how many of its lines it has passed
var paralysed_s := 0.0                # a full meter's paralysis left
var lift_h := 0.0                     # how high a lift holds it now, metres
var fall_from := 0.0                  # how high it was when a lift let go (the host lets it fall)
var shield := 0.0                     # 0..1: how much of a radiation or taint dose its gear keeps out
var is_machine := false               # a machine (EMP reaches it whole)
var prosthetics := 0                  # prosthetic limbs (EMP reaches those)
var sight_m := INF                    # how far it sees in the air it stands in (KHazardSet.sight): dust, ash, fog
var field_time := 1.0                 # a time field it stands in (KHazardSet.time_scale): its clock runs at this


func level(effect: String) -> float:
	return float(levels.get(effect, 0.0))


func has(effect: String) -> bool:
	return level(effect) > 0.001


## add to an effect's meter (a strike's payload, a blast). Returns the new level
func apply(effect: String, amount: float) -> float:
	if not DEFS.has(effect) or amount <= 0.0:
		return level(effect)
	var d: Dictionary = DEFS[effect]
	if bool(d.get("machine", false)) and not is_machine and prosthetics == 0:
		return 0.0
	if effect in ["radiation", "tainted"]:
		amount *= 1.0 - clampf(shield, 0.0, 1.0)
	# fire and frost undo each other
	if effect == "burning" and has("freezing"):
		var thaw := minf(level("freezing"), amount)
		levels["freezing"] = level("freezing") - thaw
		amount -= thaw * 0.5
	elif effect == "freezing" and has("burning"):
		var quench := minf(level("burning"), amount)
		levels["burning"] = level("burning") - quench
		amount -= quench * 0.5
	var nl := minf(float(d.get("cap", 1.0)), level(effect) + maxf(0.0, amount))
	levels[effect] = nl
	fed[effect] = true
	changed.emit(effect, nl)
	return nl


## a hazard's effect at its dose (effect units a second, KHazard.dose), for dt seconds
func dose(hazard_effect: String, units_per_s: float, dt: float) -> float:
	var m: Array = HAZARD_EFFECT.get(hazard_effect, [])
	if m.is_empty():
		return 0.0
	return apply(String(m[0]), units_per_s * float(m[1]) * dt)


func clear(effect: String = "") -> void:
	if effect == "":
		levels.clear()
		paralysed_s = 0.0
	else:
		levels.erase(effect)


# ---- what it does to the rest of the fight ----

## its own blows and the blows at it, physical ones, pass through (phased, in stasis)
func immune_physical() -> bool:
	for e: String in levels:
		if bool(DEFS[e].get("immune", false)) and has(e):
			return true
	return false


## it cannot strike or move (paralysis, stasis, lifted, an EMP'd machine)
func cannot_act() -> bool:
	if paralysed_s > 0.0:
		return true
	for e: String in levels:
		if bool(DEFS[e].get("no_act", false)) and has(e):
			if e == "emp" and not is_machine:
				continue                       # (a person with an EMP'd arm still fights: the arm is off)
			return true
	return false


## it cannot walk (held)
func rooted() -> bool:
	return cannot_act() or (has("held") and level("held") > 0.2)


## how fast it moves and acts against its own best, 0.15..1 (to 1.5 with a haste on it)
func speed_mult() -> float:
	var m := 1.0
	for e: String in levels:
		m *= 1.0 - float(DEFS[e].get("slow", 0.0)) * clampf(level(e), 0.0, 1.0)
	if level("radiation") >= _line("radiation", 0):
		m *= 0.85                              # (sick)
	for e2: String in levels:
		m *= 1.0 + float(DEFS[e2].get("haste", 0.0)) * clampf(level(e2), 0.0, 1.0)
	return clampf(m, 0.15, 1.5)


## its local clock: stasis near stopped, aging fast; the slowest wins against the fastest
func time_scale() -> float:
	var s := 1.0
	for e: String in levels:
		var ts := float(DEFS[e].get("time", 1.0))
		if ts != 1.0 and has(e):
			s *= lerpf(1.0, ts, clampf(level(e), 0.0, 1.0))
	return clampf(s * field_time, 0.0001, 4.0)


func poise_regen_mult() -> float:
	var m := 1.0
	for e: String in levels:
		if DEFS[e].has("poise"):
			m *= lerpf(1.0, float(DEFS[e]["poise"]), clampf(level(e), 0.0, 1.0))
	return m


## added to the chance of the blows at it landing (misfortune) / taken off its own (blinded)
func roll_against() -> float:
	var r := 0.0
	for e: String in levels:
		r += float(DEFS[e].get("roll", 0.0)) * clampf(level(e), 0.0, 1.0)
	return r


func roll_own() -> float:
	var r := 0.0
	for e: String in levels:
		r += float(DEFS[e].get("roll_own", 0.0)) * clampf(level(e), 0.0, 1.0)
	return r


func _line(effect: String, i: int) -> float:
	var ls: Array = DEFS[effect].get("lines", [])
	return float(ls[i]) if i < ls.size() else INF


# ---- each tick ----

## what the effects do to the body over dt seconds of its own clock. Returns [{effect, limb, damage}] dealt
func tick(dt: float, st: KCombatStats) -> Array:
	var dealt: Array = []
	if dt <= 0.0:
		return dealt
	if paralysed_s > 0.0:
		paralysed_s = maxf(0.0, paralysed_s - dt)
	for e: String in levels.keys():
		var d: Dictionary = DEFS[e]
		var l := level(e)
		if l <= 0.0:
			continue
		var k := clampf(l, 0.0, 1.0)
		# damage over time, spread over its limbs in turn
		var dps := float(d.get("dmg", 0.0)) * k
		if dps > 0.0 and st != null:
			var ls: Array = d.get("limbs", ["chest"])
			var limb := String(ls[int(Time.get_ticks_msec() / 250) % ls.size()]) if ls.size() > 1 else String(ls[0])
			var rep := st.apply_limb_damage(limb, dps * dt, String(d.get("dmg_type", "blunt")), false)
			dealt.append({"effect": e, "limb": rep.get("limb", limb), "damage": float(rep.get("damage", 0.0))})
		# a boon's mending: hp back to every whole limb, bleeding stopped, blood made
		if float(d.get("heal", 0.0)) > 0.0 and st != null:
			for limb3: String in KCombatStats.LIMBS:
				var ls3: Dictionary = st.limbs[limb3]
				if bool(ls3.get("severed", false)):
					continue
				ls3["hp"] = minf(float(ls3["max_hp"]), float(ls3["hp"]) + float(d["heal"]) * k * dt)
				ls3["bleed_rate"] = maxf(0.0, float(ls3["bleed_rate"]) - float(d.get("clot", 0.0)) * k * dt)
			st.blood_pool = minf(st.max_blood_pool, st.blood_pool + float(d["heal"]) * 0.5 * k * dt)
		if float(d.get("blood", 0.0)) > 0.0 and st != null:
			st.blood_pool = maxf(0.0, st.blood_pool - float(d["blood"]) * k * dt)
		if float(d.get("poise_hit", 0.0)) > 0.0 and st != null and bool(fed.get(e, false)):
			st.apply_block_poise(float(d["poise_hit"]) * k * dt * 4.0)
		if float(d.get("armor_eat", 0.0)) > 0.0 and st != null:
			for limb2: String in KCombatStats.LIMBS:
				for key: String in ["armor_cut", "armor_blunt", "armor_pierce"]:
					st.limbs[limb2][key] = maxf(0.0, float(st.limbs[limb2].get(key, 0.0)) - float(d["armor_eat"]) * k * dt)
		# a full meter
		if l >= float(d.get("cap", 1.0)) - 1e-4 and String(d.get("full", "")) == "paralysis":
			paralysed_s = maxf(paralysed_s, float(d.get("full_s", 2.0)))
			levels[e] = 0.6
			burst.emit(e)
		# the lines a soaked dose passes (radiation: sick, mutating, lethal)
		if d.has("lines"):
			var n := int(lines_passed.get(e, 0))
			while n < 3 and l >= _line(e, n):
				crossed.emit(e, n)
				n += 1
				if n == 3 and st != null:
					st.blood_pool = 0.0                 # (past the lethal line: dead)
			lines_passed[e] = n
		# a lift: up while it holds, a fall when it lets go
		if e == "lifted":
			lift_h = minf(float(d.get("rise", 1.5)), lift_h + dt * 1.2) if bool(fed.get(e, false)) or l > 0.3 else lift_h
		# it drains when nothing feeds it
		if not bool(fed.get(e, false)):
			var nl := maxf(0.0, l - float(d.get("decay", 0.1)) * dt)
			levels[e] = nl
			if nl <= 0.0:
				levels.erase(e)
				changed.emit(e, 0.0)
				if e == "lifted" and lift_h > 0.0:
					fall_from = lift_h
					lift_h = 0.0
					burst.emit(e)
				if d.has("lines"):
					lines_passed.erase(e)
	fed.clear()
	return dealt


## a short line for a status window: "burning 60% · poisoned 20%"
func describe() -> String:
	var parts := PackedStringArray()
	for e: String in levels:
		parts.append("%s %d%%" % [e, int(round(level(e) * 100.0))])
	if paralysed_s > 0.0:
		parts.append("paralysed %.1f s" % paralysed_s)
	return " · ".join(parts)
