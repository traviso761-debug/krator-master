extends RefCounted
## WHO A TOWNSMAN IS (the owner, 2026-12-28: "we should be able to come back and have an npc look the same as they did before. every npc
## will have a name according to their culture or subculture's rules and should have a stable identity including personality traits, stats
## and physical characteristics"). One record a person, the same each time it is asked for, in any run:
##   KPerson.of("erehwon", citizen)  ->  {id, name, given, gloss, culture, sex, years, people, tier, body, stature_m, seed,
##                                         temper {axis: 0..100}, traits [words], habit, stats {skill: 0..100}}
##   KPerson.look(rec)               ->  what KratorSimCrowd dresses a figure by (a spec: people, tier, body, seed, age, years, stature)
## NOTHING IS STORED ON DISK: all of it is drawn from the world's seed, the town and where the person was born (`born`: the home and
## the number in it), so a town laid out as before has the same people. A town's own id counts everybody before him; use it only
## where a town gives no `born`. _book keeps those met this run. The people, the tier, the sex and the age are the town's own facts, read once.
##
## The parts are drawn from streams of their own (_draw), so a field added to one does not change the rest.

const KSimNames := preload("res://krator/ksim_names.gd")
const KRand := preload("res://tests/rand/krand.gd")
const KParams := preload("res://krator/sim/kparams.gd")

const WORLD := 1
## the five sides of a temper: [axis, the word under 50, the word over]
const TEMPER := [["warmth", "reserved", "warm"], ["boldness", "cautious", "bold"], ["diligence", "easygoing", "diligent"],
	["curiosity", "set in old ways", "curious"], ["calm", "quick-tempered", "even-tempered"]]
const SKILLS := ["melee_atk", "melee_def", "martial_arts", "dodge", "toughness", "strength", "dexterity", "ranged", "perception", "medicine",
	"mechanics", "athletics", "stealth", "leadership"]
## what a trade teaches, by a word in the tier's id, first match (KParty.enlist's scale: a townsman about 20, a guard 55 to 70)
const TRADES := [
	[["askari", "guard", "legion", "lancer", "soldier", "warden", "raider", "corsair", "sentinel"], {"melee_atk": 38.0, "melee_def": 38.0, "martial_arts": 28.0, "dodge": 24.0, "toughness": 34.0, "strength": 30.0, "ranged": 26.0, "perception": 18.0, "athletics": 20.0}],
	[["priest", "monk", "healer", "pleasure", "cleric"], {"medicine": 28.0, "leadership": 14.0, "perception": 10.0}],
	[["vizier", "sultan", "court", "magnate", "rich", "assessor", "noble"], {"leadership": 26.0, "perception": 14.0}],
	[["guild", "smith", "mason", "engineer", "wright", "rigger"], {"mechanics": 28.0, "dexterity": 22.0, "strength": 8.0}],
	[["boatman", "two_horns", "drover", "caravan", "porter", "icewarden", "sailor", "fisher"], {"athletics": 22.0, "strength": 20.0, "toughness": 18.0, "perception": 10.0}],
]
## a grown man's and woman's height, and how far a person's own may stand from it (the sat and the ridden are fitted to the plain figure)
const STATURE := {"m": 1.75, "f": 1.64}
const STATURE_SPAN := 0.05

static var _book := {}


static func key_of(town: String, c: Dictionary) -> String:
	return "%s:%s" % [town, str(c.get("born", c["id"]))]


## a stream of numbers for one part of one person
static func _draw(key: String, part: String) -> RefCounted:
	return KRand.Stream.new(KRand.hash_ints(KRand.child(WORLD, part), [key.hash()]))


## 0..1, most near the middle
static func _bell(s: RefCounted) -> float:
	return (float(s.next()) + float(s.next()) + float(s.next())) / 3.0


## `parents`: the records of the grown who head his house (the first man and the first woman of them: a child's name may take theirs).
## `culture`: whose names, where it is not the people's own. A citizen with a "name" already (a town's own hero) keeps it
static func of(town: String, c: Dictionary, parents: Array = [], culture := "") -> Dictionary:
	var key := key_of(town, c)
	if _book.has(key):
		return _book[key]
	var body := str(c.get("body", ""))
	var sex := KSimNames.sex_from_body(body)
	var tier := str(c.get("tier", ""))
	var stage := str(c.get("age", "adult"))
	var s := _draw(key, "body")
	var years := int(3.0 + 10.0 * float(s.next())) if stage == "child" else (int(60.0 + 22.0 * _bell(s)) if stage == "elder" else int(20.0 + 39.0 * float(s.next())))
	var tall := 1.0 + STATURE_SPAN * 2.0 * (_bell(s) - 0.5) * 1.6
	tall = clampf(tall, 1.0 - STATURE_SPAN, 1.0 + STATURE_SPAN)
	var seed_n := int(KRand.hash_ints(KRand.child(WORLD, "look"), [key.hash()])) & 0x7FFFFFFF

	var kin := {}
	if not parents.is_empty():
		var heads := {"m": {}, "f": {}}
		for q: Dictionary in parents:
			if heads.has(q["sex"]) and (heads[q["sex"]] as Dictionary).is_empty():
				heads[q["sex"]] = q
		kin = KSimNames.make_household_kin(heads["m"], heads["f"])
	var nm: Dictionary = KSimNames.draw_person(town, str(c.get("born", c["id"])), culture if culture != "" else str(c.get("people", "")), sex, "common", kin, WORLD)

	var temper := {}
	var words: Array = []
	s = _draw(key, "temper")
	for t: Array in TEMPER:
		var v := roundf(100.0 * _bell(s))
		temper[t[0]] = v
		words.append([absf(v - 50.0), str(t[2]) if v >= 50.0 else str(t[1])])
	words.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var habits: Array = (KParams.value("needs.traits") as Dictionary).keys()
	var habit := str(habits[int(float(s.next()) * habits.size()) % habits.size()]) if float(s.next()) < 0.34 else ""

	var rec := {"id": key, "town": town, "name": str(c["name"]) if str(c.get("name", "")) != "" else str(nm.get("typed", nm.get("name", c["id"]))), "given": str(nm.get("given", "")), "gloss": str(nm.get("gloss", "")),
		"culture": str(nm.get("culture", "")), "sex": sex, "years": years, "stage": stage, "people": str(c.get("people", "")), "tier": tier, "body": body,
		"tall": tall, "stature_m": 0.0 if stage == "child" else snappedf(float(STATURE.get(sex, 0.0)) * tall, 0.01), "seed": seed_n,
		"temper": temper, "traits": [words[0][1], words[1][1]], "habit": habit}
	rec["stats"] = _stats(key, rec)
	_book[key] = rec
	return rec


static func _stats(key: String, r: Dictionary) -> Dictionary:
	var s := _draw(key, "stats")
	var trade := {}
	for t: Array in TRADES:
		if (t[0] as Array).any(func(w: String) -> bool: return str(r["tier"]).contains(w)):
			trade = t[1]
			break
	var T: Dictionary = r["temper"]
	var lean := {"melee_atk": "boldness", "martial_arts": "calm", "perception": "curiosity", "medicine": "warmth", "mechanics": "diligence", "leadership": "boldness",
		"athletics": "diligence"}
	var old := str(r["stage"]) == "elder"
	var young := str(r["stage"]) == "child"
	var out := {}
	for k: String in SKILLS:
		var v := 10.0 + 22.0 * _bell(s) + float(trade.get(k, 0.0)) * (0.8 + 0.4 * float(s.next()))
		if lean.has(k):
			v += (float(T[lean[k]]) - 50.0) * 0.16
		if k == "strength" or k == "toughness":
			v += (float(r["tall"]) - 1.0) * 120.0
		if k == "athletics":
			v += 26.0                          # (50 is plain: KCombatStats.athletics)
		if old:
			v = v * 0.68 if k in ["strength", "dodge", "athletics", "toughness", "melee_atk"] else v + (8.0 if k in ["leadership", "medicine", "perception"] else 0.0)
		if young:
			v *= 0.4
		out[k] = roundf(clampf(v, 3.0, 95.0))
	return out


## the spec a figure is dressed by (KratorSimCrowd.dress_as)
static func look(r: Dictionary) -> Dictionary:
	var spec := {"who": r["id"], "people": r["people"], "tier": r["tier"], "body": r["body"], "seed": r["seed"], "years": r["years"], "tall": r["tall"], "talk_name": r["name"]}
	if str(r["stage"]) == "child":
		spec["age"] = float(r["years"])
	return spec


## a line for a card: "34 years, 1.71 m. Bold, curious; glutton"
static func line(r: Dictionary) -> String:
	var a := str((r["traits"] as Array)[0])
	var tall := ", %.2f m" % float(r["stature_m"]) if float(r["stature_m"]) > 0.0 else ""
	var hab := "; " + str(r["habit"]) if str(r["habit"]) != "" else ""
	return "%d years%s. %s, %s%s" % [int(r["years"]), tall, a.left(1).to_upper() + a.substr(1), str((r["traits"] as Array)[1]), hab]


static func met() -> int:
	return _book.size()


static func forget() -> void:          # (a test: everybody drawn again from nothing)
	_book.clear()