extends "res://esper/es_fight.gd"
## A Censorate landing fought for real at Bè-tõ-pò, on Esper's fight (esper/es_fight.gd: the fight's timing, orders,
## finish, the fallen laid out by es_dead.gd and the outcome handed to the sim are unchanged). Near the player, with the
## figures drawn, the Ring's guards who sallied to the manifest shed and the hoist crews holding the line by the hoists
## fight the boarders who came ashore; far off, headless, or with nobody drawn, the sim's roll stands
## (bp_sim_layer._strike). Citizens are "bp.cit.N"; boarders "bp.raid.N.rider.K".

const GUARD := {"martial_arts": 55.0, "melee_atk": 70.0, "melee_def": 68.0, "dodge": 56.0, "toughness": 64.0, "strength": 64.0, "dexterity": 62.0}
const CREW := {"martial_arts": 40.0, "melee_atk": 54.0, "melee_def": 50.0, "dodge": 48.0, "toughness": 62.0, "strength": 70.0, "dexterity": 50.0}
const BOARDER := {"martial_arts": 52.0, "melee_atk": 60.0, "melee_def": 56.0, "dodge": 50.0, "toughness": 56.0, "strength": 58.0, "dexterity": 60.0}
const GUARD_HOLD := {"R": "sword"}
const CREW_HOLD := {"R": "club"}
const BOARDER_HOLD := {"R": "sword"}
const CIT_PREFIX := "bp.cit."


func _init(p_sim: Node = null) -> void:
	super._init(p_sim)
	name = "BpFight"


func step(dt: float) -> void:
	var raid: Dictionary = sim.get("raid")
	if not raid.is_empty() and str(raid["state"]) == "over":
		_get_up(CIT_PREFIX)
	super.step(dt)


## the drawn guards and crews who have reached the line and the drawn boarders ashore, taken into the fight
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
	var gy := func(x: float, z: float) -> float: return float(sim.call("height_at", x, z))
	var added := false
	for slot_v: Variant in slots.keys():
		var slot := int(slot_v)
		var id := str(slots[slot])
		if bodies.has(id) or lying.has(id) or slot >= npcs.size():
			continue
		var e: Dictionary = npcs[slot]
		var fig := e.get("fig") as KCharFigure
		var holder := e.get("actor") as Node3D
		if fig == null or holder == null or fig.skeleton == null or str(e.get("who", "")) != id:
			continue                              # (not dressed as him yet: he comes in when he is)
		var grp := str(groups.get(slot, ""))
		var side := ""
		var who := ""
		var stats := {}
		var hold := {}
		if grp == "raider" and on_foot.has(id):
			side = _band()
			who = "Boarder %d" % (int(id.get_slice(".", 4)) + 1)
			var k := float(band.get("strength", 5.0)) / 5.0
			for key: String in BOARDER:
				stats[key] = float(BOARDER[key]) * clampf(k, 0.7, 1.3)
			hold = BOARDER_HOLD
		elif id.begins_with(CIT_PREFIX):
			var c: Dictionary = sim.call("_cit", id)
			var act := str(c.get("act", ""))
			if c.is_empty() or not (act == "SALLY" or act == "DEFEND"):
				continue
			var cp: Dictionary = sim.call("citizen_pos", c)
			if (cp["pos"] as Vector2).distance_to(tp) > NEAR_LINE_M:
				continue
			side = _town()
			who = str((sim.call("person", int(id.get_slice(".", 2))) as Dictionary)["name"])
			stats = (GUARD if act == "SALLY" else CREW).duplicate()
			hold = GUARD_HOLD if act == "SALLY" else CREW_HOLD
		if side == "":
			continue
		e["fight"] = true
		crowd.call("_far_swap", e, fig, 0.0, true)
		holder.visible = true
		pinned[slot] = id
		var b := KFightBody.new().take(holder, fig, who, gy)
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
