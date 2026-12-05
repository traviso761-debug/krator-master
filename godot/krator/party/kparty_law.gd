extends Node
## The law where the party walks (krator/party's side of krator/crime.gd, the Godot twin of the isle demo's crime and
## punishment). It makes the fallen bodies to search, knows whose a thing is, and when one of the party takes what is
## not hers it asks who of that people has her in sight.
##
##   var law := KPartyLaw.new(); add_child(law); law.setup(party, combat, KCrime.new(seed, {arrest: {reach: 40}}))
##   law.own(thing_id, "jimjam")          # a chest or a thing lying about is that people's: taking from it is theft
##   law.step(dt)                         # after combat.step
##
## Everyone in the world has a people (their preset's culture, or set_meta("faction")); some are guards
## (set_meta("guard", true)). One who falls and is not the party's leaves a body: a thing to search, with all that was
## on it. Taking from it is robbing the dead; taking from what a people owns is theft. Unseen, nothing comes of it.
## Seen by one of that people who is on their feet (within SEE_M and looking that way, or right beside):
##  - the party's standing with that people falls (KCrime.COST), and the one who saw turns to look and says so;
##  - with the standing at HOSTILE_AT or under, that people's own who are about turn on the party;
##  - else one who saw, angry enough (the standing at ANGRY_AT or under) and strong enough (as strong as the taker,
##    nearly), attacks the taker there and then;
##  - else the alarm: their nearest guard on his feet within the law's reach comes for her. Reaching her he arrests by
##    the law's odds for how far he had to come: she is held (KCrime's days, a day DAY_S seconds here) and what she
##    took goes back; or she slips him. Fight him and it is resisting: he and his turn on the party.

const KCrime := preload("res://krator/crime.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KItems := preload("res://krator/items/kitems.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

## sense.notice_m (the Sim master's ruling 2026-12-04, ledger godot-notice-14m: one sight for fights and crime), from the
## registry through KGamePace; the ruled value stands until kparams.gd is on this line
static var SEE_M: float = float(KGamePace.read("sense.notice_m", 14.0))     # how far off a taking is seen
const NEAR_M := 3.0              # ... and this near it is seen whichever way they face
const SEE_COS := -0.17           # they see what is within about 100 degrees of the way they face
const ANGRY_AT := -15.0          # standing at which one who sees it may take it into their own hands
const HOSTILE_AT := -30.0        # standing at which that people's own turn on the party
const STRONG := 0.9              # one who attacks for it is this strong beside the taker, or more
const ARREST_M := 1.9            # the guard has come up with her
const CHASE_S := 25.0            # how long he keeps after her
## a day of being held, in the seconds this law is stepped in: a game day on the clock (the Sim master's ruling,
## 2026-12-04: one day for every scene, clock.day_real_min at 1x; KGameClock's step speeds it). It was 6 s
static var DAY_S: float = KGamePace.DAY_REAL_MIN * 60.0

signal said(text: String)
signal offence_seen(kind: String, by: Node3D, faction: String, witnesses: Array)
signal arrested(member: Node3D, days: float)

var party: Node3D = null
var combat: Node = null
var crime: KCrime = null
var t_s := 0.0
var bodies: Dictionary = {}      # member -> thing id
var _npc_taking := false         # an NPC thief is taking (npc_steal): the store's change is not the party's taking
var _snap: Dictionary = {}       # thing id -> {item id -> n}: what was in an owned thing when last looked at
var stolen: Array = []           # [{id, n, inv (KInventory or null), faction, by, pos}]: what was taken and not yet given back
var cases: Array = []            # [{guard, by, odds, kind, faction, t0}]: a guard on his way
var held: Dictionary = {}        # member -> second it is let go
var thieves: Array = []          # [{m, target, state ("go" | "flee" | "done"), t}]: people (not the party's) out to steal (add_thief)
const THIEF_REACH_M := 1.7       # near enough to a store to take from it
const THIEF_FLEE_M := 22.0       # how far a thief runs off with what was taken
var day_s := DAY_S


func setup(p_party: Node3D, p_combat: Node, p_crime: KCrime) -> void:
	party = p_party
	crime = p_crime
	set_combat(p_combat)
	party.connect("picked", _on_picked)


## the fight followed (a host whose fights come and go, Esper's raids: each new one given here, null before it is freed).
## With none, no one is about to see what the party does, and no one is up to chase it
func set_combat(c: Node) -> void:
	if combat != null and is_instance_valid(combat) and combat.is_connected("fighter_down", _on_down):
		combat.disconnect("fighter_down", _on_down)
	combat = c
	if combat != null:
		combat.connect("fighter_down", _on_down)


func _live() -> bool:
	return combat != null and is_instance_valid(combat)


func minute() -> float:
	return t_s / day_s * 1440.0


static func people_name(faction: String) -> String:
	for c: Dictionary in PlayerAvatar.ALLOWED_CULTURES:
		if str(c["id"]) == faction:
			return str(c.get("label", faction)).get_slice(" (", 0)
	return faction.capitalize()


func faction_of(m: Node3D) -> String:
	if m == null:
		return ""
	if m.has_meta("faction"):
		return str(m.get_meta("faction"))
	var pr: Variant = m.get("preset")
	return str((pr as Dictionary).get("culture", "")) if pr is Dictionary else ""


func is_guard(m: Node3D) -> bool:
	return m != null and bool(m.get_meta("guard", false))


func _is_party(m: Node3D) -> bool:
	return (party.get("members") as Array).has(m)


func _up(m: Node3D) -> bool:
	if not _live():
		return true
	var f: Dictionary = combat.call("fighter", m)
	return f.is_empty() or not (f["ai"] as KCombatAI).out


## everyone in the world who is not the party's
func others() -> Array:
	var out: Array = []
	if not _live():
		return out
	for m_v: Variant in combat.get("bodies") as Array:
		if m_v is Node3D and is_instance_valid(m_v) and not _is_party(m_v as Node3D):
			out.append(m_v)
	return out


func standing(faction: String) -> float:
	return crime.standing_of(faction)


# ---------------------------------------------------------------------------
# whose things are
# ---------------------------------------------------------------------------

## a thing is a people's: taking it, or from it, is theft
func own(thing_id: String, faction: String) -> void:
	var things: Dictionary = party.get("things")
	if not things.has(thing_id):
		return
	var t: Dictionary = things[thing_id]
	t["owner"] = faction
	if t.has("inv"):
		_watch(thing_id)


func _counts(inv: KInventory) -> Dictionary:
	var c := {}
	for page: Array in [inv.body, inv.pack]:
		for e: Variant in page:
			if e is Dictionary:
				c[str(e["id"])] = int(c.get(str(e["id"]), 0)) + int((e as Dictionary).get("n", 1))
	return c


func _watch(thing_id: String) -> void:
	var t: Dictionary = (party.get("things") as Dictionary)[thing_id]
	var inv := t["inv"] as KInventory
	if not _snap.has(thing_id):
		inv.changed.connect(_on_inv.bind(thing_id))
	_snap[thing_id] = _counts(inv)


## what a hover says of a thing that is someone's ("" if it is nobody's)
func thing_note(thing_id: String) -> String:
	var t: Dictionary = (party.get("things") as Dictionary).get(thing_id, {})
	var owner := str(t.get("owner", ""))
	if owner == "":
		return ""
	if t.has("body_of"):
		return "One of the %s: taking from the dead is seen ill by their own" % people_name(owner)
	return "The %s's: taking it is theft" % people_name(owner)


## what a hover says of someone: their people and how the party stands with them
func person_note(m: Node3D) -> String:
	var f := faction_of(m)
	if f == "" or _is_party(m):
		return ""
	return "%s%s  ·  standing %d" % [people_name(f), ", a guard" if is_guard(m) else "", int(roundf(standing(f)))]


# ---------------------------------------------------------------------------
# the fallen
# ---------------------------------------------------------------------------

func _on_down(m: Node3D, _by: Node3D, _zone: String) -> void:
	if m == null or _is_party(m) or bodies.has(m):
		return
	var src: Variant = m.get("inv")
	var loot := KInventory.new(0.0)
	var have: Array = []
	if src is KInventory:
		var si := src as KInventory
		for slot: String in si.worn:
			have.append([str(si.worn[slot]), 1])
		for page: Array in [si.body, si.pack]:
			for e: Variant in page:
				if e is Dictionary:
					have.append([str(e["id"]), int((e as Dictionary).get("n", 1))])
	elif m.get("fig") is KCharFigure:
		# one with no inventory of its own (a raider brought in from the crowd, KFightBody): what his figure wears and holds
		var fg := m.get("fig") as KCharFigure
		for sl: Variant in (fg.record.get("armour", {}) as Dictionary):
			var gid: Variant = (fg.record["armour"] as Dictionary)[sl]
			if gid != null and KItems.has_item(str(gid)):
				have.append([str(gid), 1])
		for hs: String in ["R", "L"]:
			if fg.held.get(hs) != null and KItems.has_item(str(fg.held[hs])):
				have.append([str(fg.held[hs]), 1])
	loot.body.resize(have.size() + 4)
	for h: Array in have:
		loot.add(str(h[0]), int(h[1]), "body")
	var id: String = party.call("add_body", m, "%s's body" % str(m.get("who")), loot)
	bodies[m] = id
	var t: Dictionary = (party.get("things") as Dictionary)[id]
	t["owner"] = faction_of(m)
	_watch(id)


## one who fell has a new body (a host's dead: a still copy of the figure, which it keeps): the thing to search, and the
## law's note of it, follow it there. `body` is a Node3D with feet() and fig
func rebind_body(fallen: Node3D, body: Node3D) -> void:
	if not bodies.has(fallen) or body == null:
		return
	var id: String = bodies[fallen]
	bodies.erase(fallen)
	bodies[body] = id
	var things: Dictionary = party.get("things")
	if things.has(id):
		var t: Dictionary = things[id]
		t["body_of"] = body
		var at: Vector3 = body.call("feet")
		t["pos"] = at


## what was in a body's hands is out of them once it is taken
func _strip_hands(m: Node3D, inv: KInventory) -> void:
	var fig := m.get("fig") as KCharFigure
	if fig == null:
		return
	var want := {"R": fig.held.get("R"), "L": fig.held.get("L"), "both": false}
	var dirty := false
	for side: String in ["R", "L"]:
		if want[side] != null and inv.count(str(want[side])) <= 0:
			want[side] = null
			dirty = true
	if dirty:
		fig.hold(want)


## what was worn on a body is off it once it is taken: its figure is dressed again without it (and put back, on again)
func _strip_worn(m: Node3D, inv: KInventory) -> void:
	var fig := m.get("fig") as KCharFigure
	if fig == null or not (fig.record.get("armour") is Dictionary):
		return
	var arm: Dictionary = fig.record["armour"]
	var was: Dictionary = m.get_meta("worn_at_fall", {}) as Dictionary
	if was.is_empty():
		was = arm.duplicate()
		m.set_meta("worn_at_fall", was)
	var dirty := false
	for slot: Variant in was:
		var id: Variant = was[slot]
		if id == null:
			continue
		var want: Variant = id if inv.count(str(id)) > 0 else null
		if arm.get(slot) != want:
			arm[slot] = want
			dirty = true
	if dirty:
		var held := fig.held.duplicate()
		fig.hold({})
		fig.apply(fig.record)
		fig.hold(held)


# ---------------------------------------------------------------------------
# takings
# ---------------------------------------------------------------------------

func _on_inv(thing_id: String) -> void:
	var things: Dictionary = party.get("things")
	if not things.has(thing_id):
		return
	var t: Dictionary = things[thing_id]
	var inv := t["inv"] as KInventory
	if _npc_taking:
		_snap[thing_id] = _counts(inv)
		return
	var now := _counts(inv)
	var was: Dictionary = _snap.get(thing_id, {})
	_snap[thing_id] = now
	if t.has("body_of") and is_instance_valid(t["body_of"]):
		_strip_hands(t["body_of"] as Node3D, inv)
		_strip_worn(t["body_of"] as Node3D, inv)
	var by: Node3D = t.get("opened_by") if t.get("opened_by") is Node3D else party.call("leader")
	var owner := str(t.get("owner", ""))
	# put back: what was taken from here and is here again is no longer held against the return
	for id: String in now:
		var more := int(now[id]) - int(was.get(id, 0))
		if more > 0:
			for lot_v: Variant in stolen:
				var lot: Dictionary = lot_v
				if lot["inv"] == inv and str(lot["id"]) == id and more > 0:
					var back := mini(more, int(lot["n"]))
					lot["n"] = int(lot["n"]) - back
					more -= back
	stolen = stolen.filter(func(l: Dictionary) -> bool: return int(l["n"]) > 0)
	if owner == "" or by == null or faction_of(by) == owner:
		return
	var n := 0
	for id2: String in was:
		var less := int(was[id2]) - int(now.get(id2, 0))
		if less > 0:
			n += less
			stolen.append({"id": id2, "n": less, "inv": inv, "faction": owner, "by": by, "pos": t["pos"]})
	if n > 0:
		_offence("loot_body" if t.has("body_of") else "theft", by, owner, t["pos"] as Vector3, n)


func _on_picked(m: Node3D, thing: Dictionary, n: int) -> void:
	var owner := str(thing.get("owner", ""))
	if owner == "" or faction_of(m) == owner:
		return
	stolen.append({"id": str(thing["item_id"]), "n": n, "inv": null, "faction": owner, "by": m, "pos": thing["pos"]})
	_offence("theft", m, owner, thing["pos"] as Vector3, n)


## those of a people (and its guards) who are on their feet and have a place in sight
func witnesses(at: Vector3, faction: String) -> Array:
	var out: Array = []
	for m_v: Variant in others():
		var m: Node3D = m_v
		if faction_of(m) != faction or not _up(m):
			continue
		var from: Vector3 = m.call("feet")
		var to := Vector3(at.x - from.x, 0.0, at.z - from.z)
		var d := to.length()
		if d > SEE_M:
			continue
		var yaw := float(m.get("yaw"))
		if d <= NEAR_M or to.normalized().dot(Vector3(sin(yaw), 0.0, cos(yaw))) >= SEE_COS:
			out.append(m)
	return out


func _power(m: Node3D) -> float:
	var f: Dictionary = combat.call("fighter", m)
	if not f.is_empty():
		var st := f["stats"] as KCombatStats
		var hp := 0.0
		for l: String in KCombatStats.VITAL_LIMBS:
			hp += float(st.limbs[l]["hp"]) / maxf(1.0, float(st.limbs[l]["max_hp"]))
		return (st.melee_attack + st.melee_defense + st.toughness) * clampf(hp / 3.0, 0.0, 1.0)
	var sd: Dictionary = (PlayerAvatar.build_combat_spec_from_preset(m.get("preset") as Dictionary) as Dictionary).get("stats", {})
	return (float(sd.get("melee_atk", 60.0)) + float(sd.get("melee_def", 60.0)) + float(sd.get("toughness", 60.0))) * float(m.get_meta("skill", 1.0))


func _turn_to(m: Node3D, at: Vector3) -> void:
	var f: Dictionary = combat.call("fighter", m)
	if not f.is_empty() and (f["ai"] as KCombatAI).target != null:
		return
	var from: Vector3 = m.call("feet")
	if Vector2(at.x - from.x, at.z - from.z).length() > 0.05:
		m.set("yaw", atan2(at.x - from.x, at.z - from.z))


func _offence(kind: String, by: Node3D, faction: String, at: Vector3, n: int) -> void:
	var wits := witnesses(at, faction)
	var res: Dictionary = crime.offence(kind, "player", faction, not wits.is_empty(), minute(), n)
	if wits.is_empty():
		return
	var who := str(by.get("who"))
	var first: Node3D = wits[0]
	for w_v: Variant in wits:
		_turn_to(w_v as Node3D, by.call("feet") as Vector3)
	var did := "rob their dead" if kind == "loot_body" else "steal from them"
	said.emit("%s saw %s %s: the %s think the less of you (%d)" % [str(first.get("who")), who, did, people_name(faction), int(roundf(float(res["standing"])))])
	offence_seen.emit(kind, by, faction, wits)
	# past bearing: that people's own turn on the party
	if float(res["standing"]) <= HOSTILE_AT:
		var turned := 0
		for m_v: Variant in others():
			var m: Node3D = m_v
			if faction_of(m) == faction and _up(m) and str(combat.call("stance_of", m)) != "hostile":
				combat.call("set_stance", m, "hostile")
				turned += 1
		if turned > 0:
			said.emit("The %s have had enough of you" % people_name(faction))
		return
	# one who saw it, angry and strong enough, takes it into their own hands
	if float(res["standing"]) <= ANGRY_AT:
		var by_power := _power(by)
		for w_v2: Variant in wits:
			var w: Node3D = w_v2
			if str(combat.call("stance_of", w)) == "hostile":
				continue
			if _power(w) >= by_power * STRONG:
				combat.call("set_stance", w, "hostile")
				combat.call("enlist", by, "party")
				var fw: Dictionary = combat.call("fighter", w)
				var fb: Dictionary = combat.call("fighter", by)
				if not fw.is_empty() and not fb.is_empty():
					(fw["ai"] as KCombatAI).attack(fb["ai"] as KCombatAI)
				said.emit("%s will not stand for it" % str(w.get("who")))
				return
	# the alarm: their nearest guard on his feet, within the law's reach
	var guard: Node3D = null
	var gd := 1e9
	var by_at: Vector3 = by.call("feet")
	for m_v2: Variant in others():
		var g: Node3D = m_v2
		if not is_guard(g) or faction_of(g) != faction or not _up(g) or str(combat.call("stance_of", g)) == "hostile":
			continue
		var d := (g.call("feet") as Vector3).distance_to(by_at)
		if d < gd:
			gd = d
			guard = g
	var odds := crime.arrest_odds(gd) if guard != null else 0.0
	if guard == null or odds <= 0.0:
		return
	for c_v: Variant in cases:
		if (c_v as Dictionary)["by"] == by and (c_v as Dictionary)["faction"] == faction:
			return                                # (one is already coming for her)
	cases.append({"guard": guard, "by": by, "odds": odds, "kind": kind, "faction": faction, "t0": t_s, "repath": 0.0})
	said.emit("%s: %s is coming for %s" % ["The alarm is up" if first != guard else "A guard saw it", str(guard.get("who")), who])


# ---------------------------------------------------------------------------
# thieves who are not the party's: the same law for them (seen by the owners' people, a guard sent, arrested, the
# goods back), the player's standing untouched
# ---------------------------------------------------------------------------

## someone not of the party sets out to steal: the nearest thing a people owns that is not theirs and has something in
## it. -> the thing's id, or "" when there is nothing to steal from
func add_thief(m: Node3D) -> String:
	var target := _thief_target(m)
	if target == "":
		return ""
	thieves.append({"m": m, "target": target, "state": "go", "t": 0.0})
	m.set("activity", "Stealing")
	return target


func _thief_target(m: Node3D) -> String:
	var things: Dictionary = party.get("things")
	var me := faction_of(m)
	var best := ""
	var bd := 1e9
	var at: Vector3 = m.call("feet")
	for id: String in things:
		var t: Dictionary = things[id]
		var owner := str(t.get("owner", ""))
		if owner == "" or owner == me or t.has("body_of"):
			continue
		if t.get("inv") is KInventory and _counts(t["inv"] as KInventory).is_empty():
			continue
		var d := (t["pos"] as Vector3).distance_to(at)
		if d < bd:
			bd = d
			best = id
	return best


func _step_thieves(dt: float) -> void:
	var things: Dictionary = party.get("things")
	for th_v: Variant in thieves:
		var th: Dictionary = th_v
		var m: Node3D = th["m"]
		if not is_instance_valid(m) or not _up(m) or held.has(m) or str(th["state"]) == "done":
			th["state"] = "done"
			continue
		th["t"] = float(th["t"]) + dt
		if str(th["state"]) == "go":
			if not things.has(str(th["target"])):
				th["state"] = "done"
				continue
			var t: Dictionary = things[str(th["target"])]
			var tp: Vector3 = t["pos"]
			var at: Vector3 = m.call("feet")
			if Vector2(tp.x - at.x, tp.z - at.z).length() <= THIEF_REACH_M:
				npc_steal(m, str(th["target"]))
				th["state"] = "flee"
				var away := Vector3(at.x - tp.x, 0.0, at.z - tp.z)
				away = (away.normalized() if away.length() > 0.05 else Vector3.BACK) * THIEF_FLEE_M
				m.call("go_to", [at + away])
				m.set("activity", "Running off")
			elif (m.get("path") as Array).is_empty():
				var gap := Vector3(at.x - tp.x, 0.0, at.z - tp.z)
				m.call("go_to", [tp + (gap.normalized() if gap.length() > 0.05 else Vector3.BACK) * (THIEF_REACH_M * 0.6)])
		elif str(th["state"]) == "flee" and (m.get("path") as Array).is_empty():
			th["state"] = "done"
			m.set("activity", "Idle")
	thieves = thieves.filter(func(x: Dictionary) -> bool: return str(x["state"]) != "done")


## one not of the party takes from a thing a people owns: a stack out of it (or the thing itself, an item on the
## ground) into the thief's own inventory; then, as for the player, those of the owners who see it, the alarm, a guard.
## -> how many were taken
func npc_steal(m: Node3D, thing_id: String) -> int:
	var things: Dictionary = party.get("things")
	if not things.has(thing_id):
		return 0
	var t: Dictionary = things[thing_id]
	var owner := str(t.get("owner", ""))
	var minv: Variant = m.get("inv")
	if owner == "" or not (minv is KInventory):
		return 0
	var got_id := ""
	var n := 0
	if t.get("inv") is KInventory:
		var src := t["inv"] as KInventory
		for page_nm: String in ["body", "pack"]:
			var pg: Array = src.page(page_nm)
			for i in range(pg.size()):
				if pg[i] is Dictionary:
					_npc_taking = true
					var st: Dictionary = src.take_at(page_nm, i)
					_npc_taking = false
					got_id = str(st.get("id", ""))
					n = int(st.get("n", 0))
					break
			if n > 0:
				break
		_snap[thing_id] = _counts(src)     # (taken here, not by the party: not counted again as the party's taking)
		if n > 0:
			stolen.append({"id": got_id, "n": n, "inv": src, "faction": owner, "by": m, "pos": t["pos"]})
	elif t.has("item_id"):
		got_id = str(t["item_id"])
		n = int(t.get("n", 1))
		party.call("remove_thing", thing_id)
		stolen.append({"id": got_id, "n": n, "inv": null, "faction": owner, "by": m, "pos": t["pos"]})
	if n <= 0:
		return 0
	(minv as KInventory).add(got_id, n)
	_npc_offence(m, owner, t["pos"] as Vector3, n)
	return n


func _npc_offence(by: Node3D, faction: String, at: Vector3, _n: int) -> void:
	var wits := witnesses(at, faction)
	if wits.is_empty():
		return
	var first: Node3D = wits[0]
	for w_v: Variant in wits:
		_turn_to(w_v as Node3D, by.call("feet") as Vector3)
	said.emit("%s saw %s steal from them" % [str(first.get("who")), str(by.get("who"))])
	offence_seen.emit("theft", by, faction, wits)
	var guard: Node3D = null
	var gd := 1e9
	var by_at: Vector3 = by.call("feet")
	for m_v: Variant in others():
		var g: Node3D = m_v
		if g == by or not is_guard(g) or faction_of(g) != faction or not _up(g) or str(combat.call("stance_of", g)) == "hostile":
			continue
		var d := (g.call("feet") as Vector3).distance_to(by_at)
		if d < gd:
			gd = d
			guard = g
	if guard == null or crime.arrest_odds(gd) <= 0.0:
		return
	for c_v: Variant in cases:
		if (c_v as Dictionary)["by"] == by:
			return
	cases.append({"guard": guard, "by": by, "odds": crime.arrest_odds(gd), "kind": "theft", "faction": faction, "t0": t_s, "repath": 0.0, "npc": true})
	said.emit("The alarm is up: %s is coming for %s" % [str(guard.get("who")), str(by.get("who"))])


# ---------------------------------------------------------------------------
# each frame: the guards on their way, and those held
# ---------------------------------------------------------------------------

func step(dt: float) -> void:
	t_s += dt
	if not _live():
		cases.clear()                            # (the fight they were in is over: the chase with it)
	else:
		_step_thieves(dt)
	var keep: Array = []
	for c_v: Variant in cases:
		var c: Dictionary = c_v
		var guard: Node3D = c["guard"]
		var by: Node3D = c["by"]
		if not is_instance_valid(guard) or not is_instance_valid(by) or not _up(guard) or not _up(by) or held.has(by):
			continue
		if str(combat.call("stance_of", guard)) == "hostile" and not bool(c.get("npc", false)):
			# she fought him: resisting. He and his turn on the party
			crime.offence("resist", "player", str(c["faction"]), true, minute())
			for m_v: Variant in others():
				var m: Node3D = m_v
				if faction_of(m) == str(c["faction"]) and is_guard(m) and _up(m) and str(combat.call("stance_of", m)) != "hostile":
					combat.call("set_stance", m, "hostile")
			said.emit("%s resists the %s's guard (%d)" % [str(by.get("who")), people_name(str(c["faction"])), int(roundf(standing(str(c["faction"]))))])
			continue
		var gp: Vector3 = guard.call("feet")
		var bp: Vector3 = by.call("feet")
		if gp.distance_to(bp) <= ARREST_M:
			_arrest(c)
			continue
		if t_s - float(c["t0"]) > CHASE_S:
			if not bool(c.get("npc", false)):
				crime.add_standing(str(c["faction"]), -float(KCrime.COST["escape"]))
			guard.call("stop")
			said.emit("%s gives up the chase" % str(guard.get("who")))
			continue
		c["repath"] = float(c["repath"]) - dt
		if float(c["repath"]) <= 0.0:
			c["repath"] = 0.5
			var gap := gp - bp
			gap.y = 0.0
			guard.call("go_to", [bp + (gap.normalized() if gap.length() > 0.01 else Vector3.BACK) * 1.2])
			guard.set("activity", "After %s" % str(by.get("who")))
		keep.append(c)
	cases = keep
	for m_v2: Variant in held.keys():
		var hm: Node3D = m_v2
		if not is_instance_valid(hm):
			held.erase(m_v2)
		elif t_s >= float(held[m_v2]):
			held.erase(m_v2)
			crime.release(str(hm.get("who")), minute())
			hm.set("slaved", false)
			hm.set("activity", "Idle")
			said.emit("%s has served her time" % str(hm.get("who")))


func _arrest(c: Dictionary) -> void:
	var guard: Node3D = c["guard"]
	var by: Node3D = c["by"]
	var faction := str(c["faction"])
	guard.call("stop")
	guard.set("activity", "Idle")
	var res: Dictionary = crime.arrest(str(by.get("who")), str(c["kind"]), minute(), float(c["odds"]), false, faction)
	if not bool(res["arrested"]):
		if not bool(c.get("npc", false)):
			crime.add_standing(faction, -float(KCrime.COST["escape"]))
		said.emit("%s slips %s" % [str(by.get("who")), str(guard.get("who"))])
		return
	# what she took from them goes back
	var back := 0
	var binv: Variant = by.get("inv")
	for lot_v: Variant in stolen:
		var lot: Dictionary = lot_v
		if str(lot["faction"]) != faction or not (binv is KInventory):
			continue
		# (out of her hands or off her back first, if she put it on)
		var bi := binv as KInventory
		for slot: String in bi.worn.keys():
			if str(bi.worn[slot]) == str(lot["id"]) and bi.count(str(lot["id"])) < int(lot["n"]):
				bi.unequip(slot)
		var got: int = bi.remove(str(lot["id"]), int(lot["n"]))
		if got <= 0:
			continue
		back += got
		if lot["inv"] is KInventory:
			(lot["inv"] as KInventory).add(str(lot["id"]), got, "body")
		else:
			var tid: String = party.call("add_item", str(lot["id"]), got, lot["pos"] as Vector3)
			own(tid, faction)
		lot["n"] = int(lot["n"]) - got
	stolen = stolen.filter(func(l: Dictionary) -> bool: return int(l["n"]) > 0)
	for tid2: String in _snap.keys():
		var things: Dictionary = party.get("things")
		if things.has(tid2):
			_snap[tid2] = _counts((things[tid2] as Dictionary)["inv"] as KInventory)
	by.call("stop")
	by.set("slaved", true)
	by.set("activity", "Held by the %s: %d days" % [people_name(faction), int(float(res["days"]))])
	held[by] = t_s + float(res["days"]) * day_s
	arrested.emit(by, float(res["days"]))
	said.emit("%s takes %s: held %d days%s" % [str(guard.get("who")), str(by.get("who")), int(float(res["days"])), ("; %d things go back" % back) if back > 0 else ""])


func report() -> Dictionary:
	var hold := {}
	for m_v: Variant in held:
		hold[str((m_v as Node3D).get("who"))] = float(held[m_v]) - t_s
	return {"standing": crime.report()["standing"], "held": hold, "cases": cases.size(), "stolen": stolen.size(), "bodies": bodies.size()}
