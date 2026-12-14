extends RefCounted
## A character's growth (the owner, 2026-12-04: "stats and skills increase with use similar to Kenshi, with a level
## system unlocking feats on an occasional basis"), as a plain record kept on the member (meta "progress") and in the
## game's save.
##   - Skills (the fight spec's keys: martial_arts, melee_atk, melee_def, dodge, toughness, strength, dexterity,
##     athletics, stealth, perception, ranged, medicine, mechanics, leadership) rise with use, at KCombatStats.skill_gain
##     (the fight's own Kenshi rule: more against a stronger opponent, less as the skill rises). `use` is any use: a
##     fight's gains come in through `add` (KPartyCombat's xp_gained), training equipment and work through `use`, with
##     a cap (a dummy teaches only so far).
##   - The level comes from the skill points gained (every LEVEL_GAIN points one more); every FEAT_EVERY levels a feat
##     point, spent on a feat whose needs are met (data/game/feats.json). A feat's bonus adds to the skills the fight reads.
##   - `apply(member)` puts the skills on the member: its meta "combat_stats" (what KPartyCombat's enlist reads), and its
##     strength, athletics and stealth (carrying, pace, being seen).
## BEHIND A SWITCH (progress.on) with the numbers in the params registry (`progress.*`, krator/game_pace.gd read), these
## fallbacks until the Sim master's registry carries them: a PROPOSAL (HANDOFF-06.md).
##   KProgress.of(member)         -> the member's record (made from its preset the first time)
##   use(skill, base, opp, cap)   -> the points gained (0 at or over the cap, or with the switch off)
##   work_skill(k), work_use(k, hours, difficulty) -> a work skill (WORK_SKILLS) and its gain by real work
##   add(skill, points)           -> a gain already worked out (a fight's)
##   level(), feat_points(), available_feats(), take(feat_id) -> bool
##   travel(metres, running, sneaking, load_ratio) -> points: the road's teaching (athletics by moving, more running;
##                                strength by carrying over half one's load; stealth by sneaking), a use every so many metres

const KGamePace := preload("res://krator/game_pace.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const FEATS_FILE := "res://data/game/feats.json"

const SKILLS := ["martial_arts", "melee_atk", "melee_def", "dodge", "toughness", "strength", "dexterity", "athletics",
	"stealth", "perception", "ranged", "medicine", "mechanics", "leadership"]
## KCombatStats' names for the two that differ
const FROM_FIGHT := {"melee_attack": "melee_atk", "melee_defense": "melee_def"}
## skills no training station teaches (Travis, 2026-12-13: "medicine should not be a gym skill but might be improveable
## from books"): they rise only with use (medicine by tending, reviving and splinting: kparty_combat), and books are to come
const NO_STATION := ["medicine"]
## WORK SKILLS (Travis, 2026-12-13): trades a gym cannot teach; they rise only with the work itself (`work_use`), are kept
## apart from SKILLS (no training station, no mod), and count toward the level like any gain. cooking is baking too;
## construction builds houses (KModBuilder's HOUSE_WORK), crafting builds furniture (KModFurniture's FURN_WORK); fishing,
## herding (animal handling) and tailoring (sewing, weaving, leather) are a proposal beside Travis's list.
const WORK_SKILLS := ["construction", "crafting", "harvesting", "mining", "hunting", "cooking", "electronics", "smithing",
	"fishing", "herding", "tailoring"]
const WORK_DEFAULT := 15.0
const DEFAULTS := {"perception": 55.0, "ranged": 55.0, "medicine": 25.0, "mechanics": 25.0, "leadership": 35.0, "athletics": 50.0, "stealth": 50.0}

## the registry's growth.progress (the Sim master cd64f8077, the owner's ruling 2026-12-04: the road is real use, growth.use's
## pace, 10 to 100 in at least 3 game months; the fallbacks its values until kparams.gd is on this line)
static var P: Dictionary = KGamePace.read("growth.progress", {"on": true, "level_gain": 5.0, "feat_every": 3, "max_level": 60,
	"travel_m": 40.0, "walk_base": 0.00179, "run_base": 0.00538, "carry_from": 0.5, "carry_base": 0.00897, "sneak_m": 15.0, "sneak_base": 0.00538})
static var _feats: Array = []

signal gained(skill: String, points: float, value: float)
signal levelled(level: int)

var skills: Dictionary = {}
var work: Dictionary = {}                   # work skill -> value (WORK_SKILLS; WORK_DEFAULT until used)
var gains: Dictionary = {}                  # skill -> points gained in all
var total := 0.0                            # every point gained
var feats: Array = []                       # feat ids taken
var mods: Array = []                        # stat mods fitted, in install order (krator/kmods.gd: their own store, moved only by a fitter)
var spent := 0                              # feat points spent
var ops: Array = []                         # {op: level|feat, ...} (the save's account of it)
var road := {"m": 0.0, "run_m": 0.0, "carry_m": 0.0, "carry_k": 0.0, "sneak_m": 0.0}   # metres toward the next use


static func enabled() -> bool:
	return bool(P.get("on", true))


static func feat_table() -> Array:
	if _feats.is_empty() and FileAccess.file_exists(FEATS_FILE):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FEATS_FILE))
		if d is Dictionary:
			_feats = (d as Dictionary).get("feats", [])
	return _feats


static func feat(id: String) -> Dictionary:
	for f_v: Variant in feat_table():
		if str((f_v as Dictionary).get("id", "")) == id:
			return f_v
	return {}


## the member's record: its meta, or one made from its preset's skills (and kept on it)
static func of(m: Object) -> RefCounted:
	if m == null:
		return null
	if m.has_meta("progress"):
		return m.get_meta("progress")
	var p: RefCounted = (load("res://krator/kprogress.gd") as GDScript).new()
	var pr: Variant = m.get("preset")
	p.call("from_preset", pr if pr is Dictionary else {})
	m.set_meta("progress", p)
	return p


func from_preset(preset: Dictionary) -> void:
	var sd: Dictionary = (PlayerAvatar.build_combat_spec_from_preset(preset).get("stats", {}) as Dictionary) if not preset.is_empty() else {}
	for k: String in SKILLS:
		skills[k] = clampf(float(sd.get(k, DEFAULTS.get(k, 15.0))), 0.0, 100.0)
	for k: String in WORK_SKILLS:
		work[k] = clampf(float(sd.get(k, WORK_DEFAULT)), 0.0, 100.0)


## a work skill's value (WORK_DEFAULT for one never set)
func work_skill(k: String) -> float:
	return float(work.get(k, WORK_DEFAULT)) if WORK_SKILLS.has(k) else 0.0


## hours of real work at work skill `k`: the registry's growth.use pace (KCombatStats.use_per_s a world second), harder
## work (`difficulty`, a skill value) teaching more by the stronger rule; returns the points gained
func work_use(k: String, hours: float, difficulty: float = -1.0, cap: float = 100.0) -> float:
	if not WORK_SKILLS.has(k) or hours <= 0.0:
		return 0.0
	if not work.has(k):
		work[k] = WORK_DEFAULT
	return use(k, KCombatStats.use_per_s() * hours * 3600.0, difficulty, cap)

func skill(k: String) -> float:
	return work_skill(k) if WORK_SKILLS.has(k) else float(skills.get(FROM_FIGHT.get(k, k), 0.0))


## the dictionary that holds skill `key` (the fight's and the gym's, or the work skills)
func _book(key: String) -> Dictionary:
	return work if WORK_SKILLS.has(key) else skills


## the skill as the fight reads it: its value and its feats' bonuses, x (1 + items.mods.stat_bonus x the mods on it)
## (the registry, 38ed38d97: mods on one stat add; never past 100)
func effective(k: String) -> float:
	var key := str(FROM_FIGHT.get(k, k))
	var v := float(skills.get(key, 0.0))
	for id_v: Variant in feats:
		v += float(((feat(str(id_v)).get("bonus", {})) as Dictionary).get(key, 0.0))
	var on := 0
	for id_v: Variant in mods:
		if str(mod_stats().get(str(id_v), "")) == key:
			on += 1
	return clampf(v * (1.0 + float(MODS_R.get("stat_bonus", 0.1)) * float(on)), 0.0, 100.0)


static var MODS_R: Dictionary = KGamePace.read("items.mods", {"stat_bonus": 0.1})
static var _mod_stats: Dictionary = {}


## mod id -> the stat it raises (the catalogue, krator/sim/mods.json)
static func mod_stats() -> Dictionary:
	if _mod_stats.is_empty() and FileAccess.file_exists("res://krator/sim/mods.json"):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://krator/sim/mods.json"))
		if d is Dictionary:
			for m_v: Variant in ((d as Dictionary).get("mods", []) as Array):
				_mod_stats[str((m_v as Dictionary)["id"])] = str((m_v as Dictionary)["stat"])
	return _mod_stats


func level() -> int:
	return mini(1 + int(floor(total / float(P.get("level_gain", 5.0)))), int(P.get("max_level", 60)))


func feat_points() -> int:
	return int(level() / int(P.get("feat_every", 3))) - spent


## a use of skill `k`: `base` points before the rule, against `opp` (the stronger, the more), none past `cap`
func use(k: String, base: float, opp: float = -1.0, cap: float = 100.0, scale: float = 1.0) -> float:
	var key := str(FROM_FIGHT.get(k, k))
	var book := _book(key)
	if not enabled() or not book.has(key):
		return 0.0
	var cur := float(book[key])
	if cur >= cap:
		return 0.0
	var g := KCombatStats.skill_gain(cur, base, cur if opp < 0.0 else opp, scale)
	return add(key, minf(g, cap - cur))


## training (a station, the sparring floor: growth.training, growth.dojo): a use tapered by 1 - (skill/cap)^2, none at or
## past cap (the owner: training gets a weak character to semi-competent, never elite)
static func taper(cur: float, cap: float) -> float:
	return clampf(1.0 - (cur / cap) * (cur / cap), 0.0, 1.0) if cap > 0.0 else 0.0


func train(k: String, base: float, opp: float, cap: float) -> float:
	var key := str(FROM_FIGHT.get(k, k))
	if not skills.has(key):
		return 0.0
	return use(k, base, opp, cap, taper(float(skills[key]), cap))


## points already worked out (a fight's: KCombatStats.xp_gained's delta)
func add(k: String, points: float) -> float:
	var key := str(FROM_FIGHT.get(k, k))
	var book := _book(key)
	if not enabled() or not book.has(key) or points <= 0.0:
		return 0.0
	var lv0 := level()
	var before := float(book[key])
	book[key] = clampf(before + points, 0.0, 100.0)
	var got := float(book[key]) - before
	gains[key] = float(gains.get(key, 0.0)) + got
	total += got
	gained.emit(key, got, float(book[key]))
	var lv := level()
	if lv > lv0:
		ops.append({"op": "level", "level": lv, "skill": key})
		levelled.emit(lv)
	return got


func available_feats() -> Array:
	var out: Array = []
	for f_v: Variant in feat_table():
		var f: Dictionary = f_v
		if feats.has(str(f["id"])) or level() < int(f.get("level", 1)):
			continue
		var ok := true
		for k_v: Variant in (f.get("needs", {}) as Dictionary):
			if skill(str(k_v)) < float((f["needs"] as Dictionary)[k_v]):
				ok = false
		if ok:
			out.append(f)
	return out


func take(id: String) -> bool:
	if feat_points() <= 0:
		return false
	for f_v: Variant in available_feats():
		if str((f_v as Dictionary)["id"]) == id:
			feats.append(id)
			spent += 1
			ops.append({"op": "feat", "feat": id, "level": level()})
			return true
	return false


## the road's teaching: `metres` moved (a frame's), running or sneaking, carrying `load_ratio` of what can be carried
func travel(metres: float, running: bool, sneaking: bool, load_ratio: float) -> float:
	if not enabled() or metres <= 0.0:
		return 0.0
	var got := 0.0
	var every := float(P.get("travel_m", 40.0))
	road["m"] = float(road["m"]) + metres
	if running:
		road["run_m"] = float(road["run_m"]) + metres
	if load_ratio >= float(P.get("carry_from", 0.5)):
		road["carry_m"] = float(road["carry_m"]) + metres
		road["carry_k"] = float(road["carry_k"]) + metres * load_ratio
	if sneaking:
		road["sneak_m"] = float(road["sneak_m"]) + metres
	while float(road["m"]) >= every:
		road["m"] = float(road["m"]) - every
		var run_part := clampf(float(road["run_m"]) / every, 0.0, 1.0)
		road["run_m"] = maxf(0.0, float(road["run_m"]) - every)
		got += use("athletics", lerpf(float(P.get("walk_base", 0.06)), float(P.get("run_base", 0.18)), run_part))
		if float(road["carry_m"]) >= every:
			var k := float(road["carry_k"]) / float(road["carry_m"])
			got += use("strength", float(P.get("carry_base", 0.3)) * k)
			road["carry_m"] = 0.0
			road["carry_k"] = 0.0
	var sm := float(P.get("sneak_m", 15.0))
	while float(road["sneak_m"]) >= sm:
		road["sneak_m"] = float(road["sneak_m"]) - sm
		got += use("stealth", float(P.get("sneak_base", 0.18)))
	return got


## the fight spec's stats (feats counted): what a member's meta "combat_stats" holds
func combat_stats() -> Dictionary:
	var out := {}
	for k: String in SKILLS:
		out[k] = effective(k)
	return out


## the skills put on the member: the fight reads them, its carry and pace and being seen too
func apply(m: Object) -> void:
	if m == null:
		return
	m.set_meta("combat_stats", combat_stats())
	for k: String in ["strength", "athletics", "stealth"]:
		if k in m:
			m.set(k, effective(k))
	var inv: Variant = m.get("inv")
	if inv is Object:
		if "strength" in (inv as Object):
			(inv as Object).set("strength", effective("strength"))
		if "athletics" in (inv as Object):
			(inv as Object).set("athletics", effective("athletics"))


func to_dict() -> Dictionary:
	return {"skills": skills.duplicate(), "work": work.duplicate(), "gains": gains.duplicate(), "total": total, "feats": feats.duplicate(), "mods": mods.duplicate(), "spent": spent, "ops": ops.duplicate(true), "road": road.duplicate()}


func from_dict(d: Dictionary) -> void:
	for k: String in SKILLS:
		if (d.get("skills", {}) as Dictionary).has(k):
			skills[k] = float(d["skills"][k])
	for k: String in WORK_SKILLS:
		if (d.get("work", {}) as Dictionary).has(k):
			work[k] = float(d["work"][k])
	gains = (d.get("gains", {}) as Dictionary).duplicate()
	total = float(d.get("total", 0.0))
	feats = (d.get("feats", []) as Array).duplicate()
	mods = (d.get("mods", []) as Array).duplicate()
	spent = int(d.get("spent", 0))
	ops = (d.get("ops", []) as Array).duplicate(true)
	for k_v: Variant in (d.get("road", {}) as Dictionary):
		road[str(k_v)] = float(d["road"][k_v])
