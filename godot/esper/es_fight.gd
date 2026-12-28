extends Node
## A raid fought for real, where there is somebody to see it. The sim rolls a raid's outcome from the two sides' numbers
## (es_sim_layer._strike); when the player stands near the raid's target with the figures drawn, the lancers who sallied
## and the raiders on foot are handed to the fight instead (krator/party/kparty_combat.gd, each with a brain and an
## autopilot, KFightBody carrying the crowd's own figure), armed, and what happens between them is the outcome. The
## sim's bookkeeping is unchanged: this hands it the outcome and the raiders who fell (es_sim_layer.fight_result).
##
## Far from the player, headless, or with nobody drawn to fight, the roll stands as it was.
##
## A fight runs to its own end, one side beaten or TIMEOUT_S; the raid's planned end waits for it (es_sim_layer._hold_raid).
## One that has to be given up before that (es_sim_layer.fight_abort: no frames any more, or the two sides never met) lets
## go of everyone at once, and is called as it stands if anybody has fallen in it (give_up).
##
## The player's party (esper.gd, once a hero has asked and been told yes) fights on that hero's side: Rigo's, the town's
## (party_side "town": the combat's side "party" is the lancers'); Kamal's, the band's (party_side "raiders": the raiders
## are the combat's "party" and the lancers its "foe"). Its members are mustered by the combat, the one walked by hand
## by the player's clicks.
##
## The fallen: a raider who falls is dead, left as a body (es_dead.gd: a still copy of his figure; his crowd slot goes
## back to the pool). A lancer who falls is dead three times in five (a body, a funeral; the citizen is gone from the
## town's days), else wounded: he lies there until the all-clear and is up again. The militia keep the wall and take
## no part.

const KPartyCombat := preload("res://krator/party/kparty_combat.gd")

const LIVE_M := 260.0            # how near the raid's target the player must be for it to be fought for real
const NEAR_LINE_M := 90.0        # a lancer this near the target has reached the fight
const TIMEOUT_S := 150.0         # a fight nobody wins in this long is called as it stands
## game seconds a real second while it is fought, and while the two sides come together: the 1x clock (KGamePace), at which
## every figure moves at its drawn speed (it was real time, 1, when the town walked 72 m a game minute)
static var CLOCK_CAP: float = KGamePace.game_min_per_s() * 60.0
static var FORM_CAP: float = KGamePace.game_min_per_s() * 60.0
const SETTLE_S := 2.6            # seconds after it is decided before it is wound up: the last to fall is let fall
const LET_GO_M := 1.6            # one who breaks and runs is let go once this far off (KCombatAI's rule for a foe it chose itself)
const FORM_MIN := 7.0            # sim minutes after the raiders reach their target that the lancers have to come up

# what each side fights with and how well (the autopilot's stats); a raider's are scaled by his band's strength
const LANCER := {"martial_arts": 55.0, "melee_atk": 72.0, "melee_def": 70.0, "dodge": 55.0, "toughness": 66.0, "strength": 66.0, "dexterity": 60.0}
const RAIDER := {"martial_arts": 50.0, "melee_atk": 56.0, "melee_def": 50.0, "dodge": 52.0, "toughness": 55.0, "strength": 60.0, "dexterity": 58.0}
const LANCER_HOLD := {"R": "spear", "both": true}
const RAIDER_HOLD := {"R": "sword"}

var sim: Node = null
var combat: Node = null
var party: Node3D = null         # the player's party (krator/party/kparty.gd), or null: the town's lancers alone
var party_side := "town"         # whose side the player's party is on: "town" (Rigo's) or "raiders" (Kamal's)
const DIE_P := 0.6               # a lancer who falls is dead this often (else wounded, up at the all-clear)
var active := false              # the two sides are at it now
var forming := false             # the raid is to be fought, and they are not yet both there
var pinned := {}                 # crowd slot -> actor id: the sim must not hand these slots to anyone else
var bodies := {}                 # actor id -> KFightBody
var lying := {}                  # actor id -> crowd slot: who fell, left lying until the raid is gone (a raider) or the all-clear (a lancer)
var log: Array = []              # what was said of it, newest last
var sent := {}                   # KCombatAI -> the KCombatAI this fight sent it at (_orders), while that order is this fight's
var enlisted_raiders := 0
var enlisted_lancers := 0
var fought := 0                  # fights brought to an end, since the start
var _t := 0.0
var _scan := 0.0
var _settle := 0.0
var _raid_id := ""
## the out cold kept for whoever deals with the fallen (krator/party/kcaptives.gd, the party on the town's side): a raider
## out cold is not made a body at the end of the fight, his figure stays where he lies, pinned to its crowd slot, until
## release_kept (he is let go, ransomed, recruited, or wakes and runs)
var keep_out: Callable = Callable()       # (KFightBody) -> bool: kept, not laid out
var kept := {}                            # KFightBody -> {id, slot}

signal combat_opened(combat: Node)
signal combat_closing(combat: Node)


func _init(p_sim: Node = null) -> void:
	sim = p_sim
	name = "EsFight"


## this raid, about to be struck, can be fought for real: the player near its target, frames running, figures drawn
func ready_for(raid: Dictionary) -> bool:
	if sim == null or sim.get("crowd") == null or raid.is_empty():
		return false
	var tp: Vector2 = raid["target_pt"]
	var v: Vector3 = sim.get("_viewer")
	return Vector2(v.x, v.z).distance_to(tp) <= LIVE_M


## what the clock may run at while it is fought (sim seconds a real second), INF when nothing is
func clock_cap() -> float:
	return CLOCK_CAP if active else (FORM_CAP if forming else INF)


func _say(text: String) -> void:
	log.append(text)
	if log.size() > 12:
		log.pop_front()


func step(dt: float) -> void:
	var raid: Dictionary = sim.get("raid")
	if raid.is_empty() or (str(raid["id"]) != _raid_id and _raid_id != ""):
		_release_all()
		_raid_id = ""
		if raid.is_empty():
			return
	_raid_id = str(raid["id"])
	var st := str(raid["state"])
	if st == "over":
		_get_up("es.cit.")                       # the all-clear: the lancers who fell are on their feet
	forming = st == "fight" and not active
	if st != "fight":
		if active or not bodies.is_empty():
			give_up()                                # (settled without it: nobody is left standing in a fight that is over)
		return
	# (the raiders are still running in from their camels)
	if not active and float(sim.get("clock_min")) < float(raid["t_contact"]) - 0.15:
		return
	if combat == null:
		_open()
	_scan -= dt
	if _scan <= 0.0:
		_scan = 0.4
		_enlist_drawn()
		if active:
			_orders(true)
	if not active:
		if enlisted_raiders > 0 and enlisted_lancers > 0:
			active = true
			forming = false
			_t = 0.0
			_orders()
			_say("%d lancers meet %d raiders" % [enlisted_lancers, enlisted_raiders])
		elif float(sim.get("clock_min")) > float(raid["t_contact"]) + FORM_MIN:
			# one side never came where it could be seen: there is no fight to see, and the roll stands
			sim.call("fight_abort")
			return
	_let_go()
	combat.call("step", dt)
	if not active:
		return
	_t += dt
	var ours: int = (combat.call("standing", _town()) as Array).size()
	var theirs: int = (combat.call("standing", _band()) as Array).size()
	if ours == 0 or theirs == 0 or _t > TIMEOUT_S:
		_settle += dt
		if _settle >= SETTLE_S:
			_finish(ours, theirs)
	else:
		_settle = 0.0


## the combat's side for the town's lancers, and for the band's raiders (the player's party is always the combat's "party")
func _town() -> String:
	return "foe" if party_side == "raiders" and party != null else "party"


func _band() -> String:
	return "party" if party_side == "raiders" and party != null else "foe"


func _open() -> void:
	combat = KPartyCombat.new()
	combat.name = "Combat"
	add_child(combat)
	combat.call("setup", party, DisplayServer.get_name() != "headless")
	combat.connect("said", _say)
	combat_opened.emit(combat)
	# the town's houses, walls and furniture bar the fighters' ways and steps (es_town.fight_solids, from its records)
	var town: Variant = sim.get("town") if sim != null else null
	if town is Object and (town as Object).has_method("fight_solids"):
		combat.call("use_solids", (town as Object).call("fight_solids"))
	# the player's party is in it from the start, on the town's side (the lancers and raiders come in by add_body,
	# which does not muster it)
	if party != null:
		combat.call("_muster")
	# the fight is in Esper's own air (es_climate.gd): the sun's felt heat on the sim's clock, and dust in a dust storm
	var climate: RefCounted = sim.get("climate") if sim != null else null
	var hz := combat.get("hazards") as KHazardSet
	if climate != null and hz != null:
		var s := sim
		hz.provide("temperature", func(_p: Vector3, _t: float) -> float:
			var cm := float(s.get("clock_min"))
			return float(climate.felt_c(cm / 1440.0, fposmod(cm / 60.0, 24.0), "sun")))
		hz.provide("dust", func(_p: Vector3, _t: float) -> float:
			return 40.0 if String(climate.get("weather")) == "dust" else 0.2)
	enlisted_raiders = 0
	enlisted_lancers = 0
	_t = 0.0
	_scan = 0.0
	_settle = 0.0


## the drawn lancers who have reached the fight and the drawn raiders on foot, taken into it (again as more are drawn)
func _enlist_drawn() -> void:
	var crowd: Node = sim.get("crowd")
	var npcs: Array = crowd.get("npcs")
	var slots: Dictionary = sim.get("_slot_to_cit")
	var groups: Dictionary = sim.get("_pool_groups")
	var raid: Dictionary = sim.get("raid")
	var tp: Vector2 = raid["target_pt"]
	var band: Dictionary = sim.get("band")
	var on_foot := {}
	for r_v: Variant in sim.call("raider_actors") as Array:
		var r: Dictionary = r_v
		if str(r.get("group", "")) == "raider" and not bool(r.get("mounted", false)):
			on_foot[str(r["id"])] = true
	var ground: RefCounted = sim.get("ground")
	var gy := func(x: float, z: float) -> float: return float(ground.call("height_at", x, z))
	var added := false
	for slot_v: Variant in slots.keys():
		var slot := int(slot_v)
		var id := str(slots[slot])
		if bodies.has(id) or lying.has(id) or slot >= npcs.size():
			continue
		var e: Dictionary = npcs[slot]
		var fig := e.get("fig") as KCharFigure
		var holder := e.get("actor") as Node3D
		if fig == null or holder == null or fig.skeleton == null:
			continue
		var grp := str(groups.get(slot, ""))
		var side := ""
		var who := ""
		var stats := {}
		var hold := {}
		if grp == "raider" and on_foot.has(id):
			side = _band()
			who = "Raider %d" % (int(id.get_slice(".", 4)) + 1)
			var k := float(band.get("strength", 5.0)) / 5.0
			for key: String in RAIDER:
				stats[key] = float(RAIDER[key]) * clampf(k, 0.7, 1.3)
			hold = RAIDER_HOLD
		elif grp == "guard" and id.begins_with("es.cit."):
			var c: Dictionary = sim.call("_cit", id)
			if c.is_empty() or str(c.get("act", "")) != "SALLY":
				continue
			var cp: Dictionary = sim.call("citizen_pos", c)
			if (cp["pos"] as Vector2).distance_to(tp) > NEAR_LINE_M:
				continue
			side = _town()
			who = str(c.get("name", "Lancer %s" % id.get_slice(".", 2)))
			stats = LANCER.duplicate()
			hold = LANCER_HOLD
		if side == "":
			continue
		# (seen near from now on, and the sim's hand off it: sim_crowd's "fight")
		e["fight"] = true
		crowd.call("_far_swap", e, fig, 0.0, true)
		holder.visible = true
		pinned[slot] = id
		var b := KFightBody.new().take(holder, fig, who, gy)
		if grp == "raider":
			b.set_meta("band", "bani_qaht")          # (whose he is, should he be taken: his ransom is theirs)
			b.set_meta("people", "dasri")
		add_child(b)
		bodies[id] = b
		if FileAccess.file_exists("res://data/characters/pieces/props/%s.glb" % str(hold.get("R", ""))):
			fig.hold(hold)
		var f: Dictionary = combat.call("add_body", b, side, 1.0, stats)
		if f.is_empty():
			_unpin(id, false)
			continue
		if grp == "raider":
			enlisted_raiders += 1
		else:
			enlisted_lancers += 1
		added = true
	if added and active:
		_orders()


## each goes for the nearest of the other side still standing (the lines form up thirty metres apart: farther than an
## autopilot notices of itself). `idle`: only the town's and the band's own who have nobody to fight, sent at the next (one who
## ran and has his heart back stands twenty metres off, where nobody would notice him); the player's party is the player's
func _orders(idle: bool = false) -> void:
	var ours: Array = combat.call("standing", "party")
	var theirs: Array = combat.call("standing", "foe")
	for pair: Array in [[ours, theirs], [theirs, ours]]:
		for m_v: Variant in pair[0] as Array:
			var m: Node3D = m_v
			var ai := (combat.call("fighter", m) as Dictionary)["ai"] as KCombatAI
			if ai.ordered != null and not ai.ordered.out:
				continue
			if idle and (ai.target != null or _runs(ai) or not m is KFightBody):
				continue
			var best: Node3D = null
			var best_d := 1e9
			for o_v: Variant in pair[1] as Array:
				if _runs(((combat.call("fighter", o_v) as Dictionary)["ai"]) as KCombatAI):
					continue
				var d := (m.position - (o_v as Node3D).position).length()
				if d < best_d:
					best_d = d
					best = o_v
			if best != null:
				combat.call("order_attack", [m], best)
				sent[ai] = ai.ordered


## running for it (the one the player walks by hand goes where the player takes him, his heart lost or not)
func _runs(ai: KCombatAI) -> bool:
	return not ai.manual and ai.brain != null and ai.brain.stats != null and ai.brain.stats.routed


## one who breaks and runs is let go: whoever this fight sent at him gives it up once he is out of reach, and looks round for
## the next (both run at one speed: he would never be caught, and a fight all but over ran on across the fields to its time
## limit). An order the player gave stands
func _let_go() -> void:
	for ai_v: Variant in sent.keys():
		var ai := ai_v as KCombatAI
		var foe := sent[ai_v] as KCombatAI
		if ai.out or foe.out or ai.ordered != foe:
			sent.erase(ai_v)
		elif _runs(foe) and Vector2(ai.pos().x - foe.pos().x, ai.pos().z - foe.pos().z).length() > LET_GO_M:
			ai.no_orders()
			sent.erase(ai_v)


## given up before its end (es_sim_layer.fight_abort): everyone is let go at once and the clock with them, nobody left lying
## till the all-clear. If anybody has fallen in it the fight is called as it stands, as at its time limit, the fallen
## counted and laid out (-> true: fight_result has struck); if nobody has, there is nothing a roll could contradict (-> false)
func give_up() -> bool:
	var fallen := false
	for b_v: Variant in bodies.values():
		var f: Dictionary = combat.call("fighter", b_v)
		fallen = fallen or (not f.is_empty() and (f["ai"] as KCombatAI).out)
	if not fallen:
		_release_all()
		return false
	_finish((combat.call("standing", _town()) as Array).size(), (combat.call("standing", _band()) as Array).size(), true)
	return true


func _finish(ours: int, theirs: int, given_up: bool = false) -> void:
	var raid: Dictionary = sim.get("raid")
	var down: Dictionary = raid.get("down", {})
	var killed := 0
	var fell := 0
	for id_v: Variant in bodies.keys():
		var id := str(id_v)
		var b := bodies[id] as KFightBody
		var f: Dictionary = combat.call("fighter", b)
		var out := not f.is_empty() and (f["ai"] as KCombatAI).out
		if out and id.contains(".rider.") and keep_out.is_valid() and bool(keep_out.call(b)):
			# out cold, and someone to deal with him: he lies where he fell (out of the band's strength all the same)
			down[int(id.get_slice(".", 4))] = true
			killed += 1
			_keep(id, b)
		elif out and id.contains(".rider."):
			down[int(id.get_slice(".", 4))] = true
			killed += 1
			_lay_out(id, b, "enemy")
			_unpin(id, false, false)
		elif out:
			fell += 1
			var c: Dictionary = sim.call("_cit", id)
			var dies: bool = not c.is_empty() and float(sim.call("_h", int(c["seed"]), int(sim.get("raids").size()), 411)) < DIE_P
			if dies:
				c["dead"] = true
				c["died"] = float(sim.get("clock_min"))
				_lay_out(id, b, "friend")
				_unpin(id, false, false)
				sim.call("_choose_task", c)
			elif given_up and not c.is_empty():
				_unpin(id, false, false)
				sim.call("bring_in", c)               # (wounded: nobody is there to see him lie)
			else:
				_unpin(id, true)
		else:
			_unpin(id, false)
	raid["down"] = down
	# the outcome, in the sim's own four words. The raiders beaten: broken. The lancers beaten: the raiders take what
	# they came for, mauling the place if most of them still stand, a toll if they were hurt for it. Nobody beaten in
	# time: whoever has more on their feet.
	var outcome := "broken"
	if theirs > 0 and ours == 0:
		outcome = "mauled" if theirs * 2 >= enlisted_raiders else "tolled"
	elif theirs > 0 and ours > 0:
		outcome = "broken" if theirs < ours else "tolled"
	_say("The raid is %s: %d raiders down, %d lancers down" % [outcome, killed, fell])
	active = false
	forming = false
	fought += 1
	_close()
	sim.call("fight_result", outcome, killed, fell)


func _close() -> void:
	sent.clear()
	if combat != null:
		combat_closing.emit(combat)
		combat.queue_free()
		combat = null


## a fallen raider kept as he lies: out of the fight's list, his crowd slot still held for him
func _keep(id: String, b: KFightBody) -> void:
	var slot := -1
	for s_v: Variant in pinned.keys():
		if str(pinned[s_v]) == id:
			slot = int(s_v)
	bodies.erase(id)
	kept[b] = {"id": id, "slot": slot}


## one kept is done with (gone, or made one of the party): his figure goes back to the crowd's pool
func release_kept(b: Node3D) -> void:
	if not kept.has(b):
		return
	var k: Dictionary = kept[b]
	kept.erase(b)
	if is_instance_valid(b):
		(b as KFightBody).give_back()
		if not b.is_queued_for_deletion():
			b.queue_free()
	_free_slot(int(k["slot"]))


## a fighter taken out of the fight. `lie`: it fell, and is left as it lies (its slot still its own) until _get_up;
## else its figure goes back to the sim, which walks it from where the fight left it (es_sim_layer._blend)
## one who fell for good: a body of him as he lies (es_dead.gd), before his figure goes back to the pool
func _lay_out(id: String, b: KFightBody, side: String) -> void:
	var dl: Node = sim.get("dead_layer")
	if dl == null or b == null:
		return
	var body: Node3D = dl.call("from_fallen", b.fig, b, str(b.who), side, id)
	if body != null:
		sim.emit_signal("body_made", b, body)


func _unpin(id: String, lie: bool, blend: bool = true) -> void:
	var b := bodies.get(id) as KFightBody
	var slot := -1
	for s_v: Variant in pinned.keys():
		if str(pinned[s_v]) == id:
			slot = int(s_v)
	if b != null:
		if combat != null:
			combat.call("discharge", b)
		if not lie and blend:
			(sim.get("_blend") as Dictionary)[id] = [b.position, 0.0]
		b.give_back()
		b.queue_free()
	bodies.erase(id)
	if lie and slot >= 0:
		lying[id] = slot
		return
	_free_slot(slot)


func _free_slot(slot: int) -> void:
	if slot < 0:
		return
	pinned.erase(slot)
	var npcs: Array = (sim.get("crowd") as Node).get("npcs")
	if slot < npcs.size():
		var e: Dictionary = npcs[slot]
		e["fight"] = false
		e["playing_clip"] = ""
		e["last_snap_xz"] = Vector2(1e9, 1e9)


## the fallen whose ids begin so are the sim's again ("" all of them)
func _get_up(prefix: String) -> void:
	for id_v: Variant in lying.keys():
		if prefix == "" or str(id_v).begins_with(prefix):
			_free_slot(int(lying[id_v]))
			lying.erase(id_v)


func _release_all() -> void:
	for id_v: Variant in bodies.keys():
		_unpin(str(id_v), false)
	_get_up("")
	active = false
	forming = false
	_close()
