class_name KCombatNeeds
extends RefCounted
## The settlement sim's needs on a party member (core/simulation/77-sim-6-needs.js, the same rules a citizen lives by):
## a METER per need on KCombatStats.needs, 0 (met) to 100 (desperate), rising at its RATE a world hour (more on the road,
## by WORK times the labour), falling by what it is doing's FILL (asleep: weariness, and hunger and thirst come slower;
## a fire: the cold). Voth's rates and weights (settlements/voth/targets/voth-city/15-vc-tune.js TUNE.sim.needs), the
## cold Blakhed's (settlements/blakhed/src/78-bk-sim.js: warmth at its rim) scaled by the air against COMFORT_C and what
## it wears, the vital lines the isle demo's. HAPPINESS as the sim's: 100 less the weighted mean pain of the meters (pain
## = 100 (m/100)^PAIN), a vital need past its line capping it (a starving man is not consoled by a good night's sleep).
##
## What they do in a fight: hungry, thirsty, weary or cold, its wind and its focus come back slower (need_k); past the
## lines a status (hungry, starving, thirsty, parched, weary, exhausted, cold, hypothermic: the window's pills, the
## worst slow it); an unhappy one's morale settles lower (morale_shift). At a full meter the body pays: starving and
## parched the chest, the cold the limbs.
##
##   KCombatNeeds.advance(stats, hours, {act: "ROAD"|"IDLE"|"SLEEP", labour, temp_c, insul, fire})   time passes
##   KCombatNeeds.fill(stats, "eat", 40.0)                                                           a meal, a drink
##   KCombatNeeds.happiness(stats), band(h), need_k(stats), morale_shift(stats), sync(stats)

const LIST: Array[String] = ["eat", "drink", "sleep", "warmth"]
const LABEL := {"eat": "Hunger", "drink": "Thirst", "sleep": "Weariness", "warmth": "Cold"}
## a world hour's rise (Voth's eat, drink, sleep; Blakhed's warmth at the rim's cold: see warmth_rate)
const RATE := {"eat": 4.0, "drink": 5.0, "sleep": 4.2, "warmth": 3.4}
## heavy labour's extra an hour (Voth's work: thirst, some hunger; Blakhed's weariness): times the labour 0..1
const WORK := {"eat": 1.5, "drink": 4.0, "sleep": 0.7, "warmth": 0.0}
## what an activity takes off a meter an hour (Voth's SLEEP and REST; Blakhed's fire, WARM)
const FILL := {
	"SLEEP": {"sleep": 14.0, "eat": 2.0, "drink": 3.0},
	"REST": {"sleep": 6.0, "drink": 0.0},
	"ROAD": {},
	"IDLE": {},
}
const FIRE := 65.0                 # a fire's warmth an hour (Blakhed's WARM)
const WEIGHT := {"eat": 1.5, "drink": 1.5, "sleep": 1.3, "warmth": 1.35}
const VITAL := {"eat": 60.0, "drink": 60.0, "warmth": 72.0}   # the isle demo's eat and drink; Blakhed's warmth
const PAIN := 1.5
const BANDS := [[70.0, "content"], [50.0, "uneasy"], [30.0, "unhappy"], [0.0, "restless"]]
## the sim's traits that touch these (Voth's): a need weighed more or less
const TRAITS := {"glutton": {"eat": 1.33}, "ascetic": {"eat": 0.67}, "restless": {"sleep": 0.8}, "steady": {"sleep": 1.1}}
const INIT := {"eat": 25.0, "drink": 25.0, "sleep": 10.0, "warmth": 0.0}
const COMFORT_C := 16.0            # warmer than this the cold meter falls (WARM_BACK an hour); colder it rises
const WARM_BACK := 20.0
## the status at each line, worst last
const LINES := {
	"eat": [["hungry", 60.0], ["starving", 90.0]],
	"drink": [["thirsty", 60.0], ["parched", 90.0]],
	"sleep": [["weary", 60.0], ["exhausted", 90.0]],
	"warmth": [["cold", 60.0], ["hypothermic", 90.0]],
}
## the body's price an hour at a full meter: [limbs, hp an hour, type]
const HARM := {"eat": [["stomach", "chest"], 1.5, "starve"], "drink": [["chest", "head"], 4.0, "thirst"], "warmth": [["left_arm", "right_arm", "left_leg", "right_leg"], 3.0, "cold"]}


static func ensure(st: KCombatStats) -> Dictionary:
	if st.needs.is_empty():
		st.needs = INIT.duplicate()
	return st.needs


static func meter(st: KCombatStats, need: String) -> float:
	return float(ensure(st).get(need, 0.0))


## the cold meter's rise an hour in this air (°C), less what it wears (insul 0..0.85) keeps in; negative: it warms
static func warmth_rate(temp_c: float, insul: float = 0.0) -> float:
	if temp_c >= COMFORT_C:
		return -WARM_BACK
	return float(RATE["warmth"]) * (COMFORT_C - temp_c) / 12.0 * (1.0 - clampf(insul, 0.0, 0.85))


## a meter's slope an hour doing `ctx.act`
static func slope(st: KCombatStats, need: String, ctx: Dictionary) -> float:
	var act := String(ctx.get("act", "IDLE"))
	var r: float
	if need == "warmth":
		r = warmth_rate(float(ctx.get("temp_c", COMFORT_C)), float(ctx.get("insul", 0.0)))
		if bool(ctx.get("fire", false)):
			r -= FIRE
	else:
		r = float(RATE[need]) + float(WORK[need]) * clampf(float(ctx.get("labour", 0.0)), 0.0, 1.0)
	r -= float((FILL.get(act, {}) as Dictionary).get(need, 0.0))
	return r


## time passes: `hours` of it, in steps of an hour at most. -> {harm: hp lost to want, crossed: [statuses newly on]}
static func advance(st: KCombatStats, hours: float, ctx: Dictionary = {}) -> Dictionary:
	var out := {"harm": 0.0, "crossed": []}
	if hours <= 0.0 or st.status.is_machine:
		return out
	ensure(st)
	var before := lines_on(st)
	var steps := maxi(1, int(ceil(hours)))
	var h := hours / float(steps)
	for _i in steps:
		for n: String in LIST:
			var v := float(st.needs[n]) + slope(st, n, ctx) * h
			st.needs[n] = clampf(v, 0.0, 100.0)
			if v >= 100.0 and HARM.has(n):
				var hm: Array = HARM[n]
				var limbs: Array = hm[0]
				for z_v: Variant in limbs:
					var z := String(z_v)
					var dmg := float(hm[1]) * h / float(limbs.size())
					st.limbs[z]["hp"] = float(st.limbs[z]["hp"]) - dmg
					out["harm"] = float(out["harm"]) + dmg
	sync(st)
	for e: String in lines_on(st):
		if not before.has(e):
			(out["crossed"] as Array).append(e)
	return out


## a meal, a drink, a fire's warmth: `amount` off the meter
static func fill(st: KCombatStats, need: String, amount: float) -> void:
	ensure(st)
	st.needs[need] = clampf(float(st.needs.get(need, 0.0)) - amount, 0.0, 100.0)
	sync(st)


## the sim's happiness of these meters, 0..100
static func happiness(st: KCombatStats) -> float:
	ensure(st)
	var T: Dictionary = TRAITS.get(st.need_trait, {})
	var s := 0.0
	var w := 0.0
	for n: String in LIST:
		var wi := float(WEIGHT[n]) * float(T.get(n, 1.0))
		s += wi * 100.0 * pow(float(st.needs[n]) / 100.0, PAIN)
		w += wi
	var h := 100.0 - s / w if w > 0.0 else 100.0
	for n: String in VITAL:
		var m := float(st.needs[n])
		var at := float(VITAL[n])
		if m > at:
			h = minf(h, 100.0 * (1.0 - (m - at) / (100.0 - at)))
	return clampf(h, 0.0, 100.0)


static func band(h: float) -> String:
	for b: Array in BANDS:
		if h >= float(b[0]):
			return String(b[1])
	return String(BANDS[-1][1])


## how fast its wind and focus come back: 1 fed, rested and warm; down to 0.5 with any of them desperate
static func need_k(st: KCombatStats) -> float:
	if st.needs.is_empty():
		return 1.0
	var worst := 0.0
	for n: String in LIST:
		worst = maxf(worst, float(st.needs[n]))
	return 1.0 - 0.5 * clampf((worst - 50.0) / 50.0, 0.0, 1.0)


## where its morale settles moved by its mood: nothing while it is content enough (60), down to -18 at none
static func morale_shift(st: KCombatStats) -> float:
	if st.needs.is_empty() or st.fearless:
		return 0.0
	return -clampf((60.0 - happiness(st)) * 0.3, 0.0, 18.0)


## the statuses its meters put on now (one a need, the worst line passed)
static func lines_on(st: KCombatStats) -> Array:
	var out: Array = []
	if st.needs.is_empty():
		return out
	for n: String in LIST:
		var on := ""
		for ln: Array in LINES[n]:
			if float(st.needs[n]) >= float(ln[1]):
				on = String(ln[0])
		if on != "":
			out.append(on)
	return out


## the status levels and the regen multiplier, from the meters
static func sync(st: KCombatStats) -> void:
	var on := lines_on(st)
	for n: String in LIST:
		for ln: Array in LINES[n]:
			if on.has(String(ln[0])):
				st.status.levels[String(ln[0])] = 1.0
			else:
				st.status.levels.erase(String(ln[0]))
	st.need_k = need_k(st)


## the status window's line: "hunger 34 · thirst 40 · weariness 12 · cold 0"
static func describe(st: KCombatStats) -> String:
	ensure(st)
	return " · ".join(LIST.map(func(n: String) -> String: return "%s %d" % [String(LABEL[n]).to_lower(), int(float(st.needs[n]))]))


## the status's tip
const TIPS := {
	"hungry": "Hunger over 60: its wind and focus come back slower. Eat",
	"starving": "Hunger over 90: slower, its wind barely comes back, nothing else cheers it; at the end its body wastes. Eat",
	"thirsty": "Thirst over 60: its wind and focus come back slower. Drink",
	"parched": "Thirst over 90: slower and unsteady; at the end it fails within the day. Drink",
	"weary": "Weariness over 60: its wind and focus come back slower. Make camp and sleep",
	"exhausted": "Weariness over 90: slow, its blows go astray. Make camp and sleep",
	"cold": "Cold over 60: its wind comes back slower. A fire, or warmer clothes",
	"hypothermic": "Cold over 90: slow and clumsy; at the end the limbs are harmed. A fire, now",
}
