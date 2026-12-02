extends Node
## The party at a fight (krator/party's side of krator/combat). It gives each member, and each foe that comes at them,
## a KCombatBrain with its stats and a KCombatAI, the autopilot; one KCombatDirector runs the exchanges, in place, where
## the party stands. Nobody has to be at the keys: the members defend themselves and strike back. The player's hand is
## orders (attack that one, hold here), given as the party's other orders are.
##
## A host steps it after the party, each frame:   party.step(dt, vel); combat.step(dt)
## and asks it first what a click is on:          if not combat.click(o, d, right, shift): party.click(...)
## and tells it of a move order:                  combat.note_move(party.selected)
##
## A foe is a party member's node that the party does not hold (it is stepped here, and takes no orders). While a fight
## is on, a fighter's figure is posed by its brain (KPartyMember.pose_by); out of one, a member is its own again.
##
## It serves a fight with no party in it too (a town's lancers against raiders: esper/es_fight.gd): setup(null), then
## add_body for each side, the bodies KFightBody (krator/combat/kfight_body.gd) or anything a member is. Sides are
## "party" (ours, or the town's) and "foe".

const Member := preload("res://krator/party/kparty_member.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const Lab := preload("res://character_lab.gd")      # its combat clips: the grounded knock-down, the spear's guard and thrusts

const FALL_S := 1.7              # seconds a fall is played before the body is left as it lies
# how one put out of the fight goes down: the grounded knock-down, or CMU's falls (clip pack cmu-moves). (KayKit's deaths end propped on the elbows, the head 0.55 m up: not these)
const DEATH_CLIPS := ["knock_down", "cmu_fall_face_cut", "cmu_rug_pull_fall_cut"]
const STEP_IN := 0.9             # how much farther than a strike's own reach a blow by hand may start: she steps in
const SHOULDER_M := 0.78         # two of a side nearer than this are eased apart
const EASE_MPS := 1.6            # ... no faster than this
const AIM_FAR := 6.0             # how far off a look still finds a part of a foe
const ZONE_WORDS := {"head": "head", "chest": "chest", "stomach": "stomach", "left_arm": "left arm", "right_arm": "right arm", "left_leg": "left leg", "right_leg": "right leg"}

signal fighter_down(member: Node3D, by: Node3D, zone: String)
signal fight_over(winner: String)
signal said(text: String)

var party: Node3D = null
var links: KCombatLinks = null
var director: KCombatDirector = null
var audio: KCombatAudio = null
var fx: KCombatFx = null
var hazards: KHazardSet = null     # the place's hazards (core/hazard's port): what the fighters stand in, mines, what blasts leave
var exposures: Dictionary = {}     # member -> KHazardExposure
var ruins: Array = []              # KRuin: buildings that stand (floors, ramps), give way and come down
const FALL_M := 1.2                # a drop deeper than this under the feet is a fall (a ragdoll), not a step down
var known: Dictionary = {"party": {}, "foe": {}}     # side -> {record id: true}: the hazards each side has seen or felt
var ragdolls: Dictionary = {}      # member -> KRagdoll: thrown loose, tumbling until it comes to rest
const RAGDOLL_MPS := 3.0           # a knock-down harder than this (m/s at the chest) sends the body sprawling loose
var _clock := 0.0

## what each mine load does to bodies besides its doses (KHazard.MINES): hp at the core, of which kind, thrown how hard
const BLASTS := {
	"frag": {"damage": 40.0, "type": "pierce", "knock": 7.0},
	"incendiary": {"damage": 30.0, "type": "fire", "knock": 8.0},
	"cryo": {"damage": 8.0, "type": "cold", "knock": 3.0},
	"emp": {"damage": 0.0, "type": "shock", "knock": 0.0},
	"stun": {"damage": 4.0, "type": "shock", "knock": 2.5},
	"gas": {"damage": 0.0, "type": "toxic", "knock": 0.0},
}
var fighters: Array = []         # [{member, brain, stats, ai, side, down_t}]
var foes: Array = []             # the members that are not the party's: what a look or a click can be on
var bodies: Array = []           # the bodies stepped here (the party steps its own members)
var by_member: Dictionary = {}
var by_brain: Dictionary = {}
var fighting := false            # both sides have someone standing
var exchanges := 0               # strikes that have landed or been met, since the start


func setup(p_party: Node3D, sound: bool = true) -> void:
	party = p_party
	links = KCombatLinks.new()
	director = KCombatDirector.new(links)
	director.name = "Director"
	director.set_process(false)
	add_child(director)
	director.exchange_contact.connect(_on_contact)
	director.knocked_down.connect(_on_knocked)
	if sound:
		audio = KCombatAudio.new(director)
		audio.name = "Audio"
		director.add_child(audio)
	if DisplayServer.get_name() != "headless":
		fx = KCombatFx.new()
		fx.name = "Fx"
		add_child(fx)
	use_hazards(KHazardSet.new())


## the hazards the fight stands among (a place's KHazardSet: KHazardSet.from_import of a world's Hazards node, or its own)
func use_hazards(hz: KHazardSet) -> void:
	if hazards != null and hazards.detonated.is_connected(_on_detonated):
		hazards.detonated.disconnect(_on_detonated)
	hazards = hz
	if hz.get_parent() == null:
		hz.name = "Hazards"
		add_child(hz)
	hz.detonated.connect(_on_detonated)
	# the party's own orders go round what it knows too (its path_fn first, then round the known hazards on each leg)
	if party != null and not party.has_meta("hazard_routes"):
		party.set_meta("hazard_routes", true)
		var base: Callable = party.get("path_fn")
		party.set("path_fn", func(from: Vector3, to: Vector3) -> Array:
			var pts: Array = base.call(from, to) if base.is_valid() else []
			if pts.is_empty():
				pts = [to]
			return _round_known(from, pts, "party"))


## a ruin the fight stands in: its floors bear the fighters, its weak pieces give way, blasts wear it down, its debris crushes
func add_ruin(r: KRuin) -> void:
	ruins.append(r)
	r.crushed.connect(_on_crushed)
	r.piece_fell.connect(func(pc: Dictionary) -> void:
		if fx != null:
			fx.dust(r.to_global(Vector3((float(pc["x0"]) + float(pc["x1"])) * 0.5, 0.3, (float(pc["z0"]) + float(pc["z1"])) * 0.5)), 2.5))
	r.collapsed.connect(func() -> void:
		said.emit("The ruin comes down")
		if audio != null:
			audio.play_cue("energy_burst_boom", r.global_position))


## the ground under a point at its height: the terrain, or a ruin's floor or ramp at or under it (a step up of KRuin.STEP)
func stand_y(x: float, z: float, y: float, m: Node3D = null) -> float:
	var g: Variant = m.get("ground_y") if m != null else null
	if not (g is Callable) or not (g as Callable).is_valid():
		g = party.get("ground_y") if party != null else Callable()
	var best := float((g as Callable).call(x, z)) if g is Callable and (g as Callable).is_valid() else 0.0
	for r_v: Variant in ruins:
		var r := r_v as KRuin
		if r.covers(x, z):
			best = maxf(best, r.floor_at(x, z, y))
	return best


## debris landing: everyone under it (on the plan, and below where it came down) is hurt and thrown down
func _on_crushed(at: Vector3, radius: float, damage: float) -> void:
	for f_v: Variant in fighters:
		var f: Dictionary = f_v
		if (f["ai"] as KCombatAI).out:
			continue
		var m := f["member"] as Node3D
		var p: Vector3 = m.call("feet")
		var dxz := Vector2(p.x - at.x, p.z - at.z).length()
		if dxz > radius + 0.4 or p.y > at.y + 1.0:
			continue
		var st := f["stats"] as KCombatStats
		st.apply_limb_damage("head", damage * 0.35, "blunt", true)
		st.apply_limb_damage("chest", damage * 0.65, "blunt", true)
		var br := f["brain"] as KCombatBrain
		br.enter_downed("knock_down", "ual_get_up", 1.4, 0.65)
		var away := Vector3(p.x - at.x, 0.0, p.z - at.z)
		_on_knocked(br, (away.normalized() if away.length() > 0.05 else Vector3.RIGHT) * 3.5)
		if ragdolls.has(m):
			(ragdolls[m] as KRagdoll).ground3 = func(x: float, z: float, y: float) -> float: return stand_y(x, z, y, m)
		if st.is_incapacitated():
			_down(f, {}, "head")
	if fx != null:
		fx.dust(at, radius + 1.0)


## a walk's legs, each taken round what `side` knows
func _round_known(from: Vector3, pts: Array, side: String) -> Array:
	if hazards == null or ((known.get(side, {}) as Dictionary).is_empty() and ruins.is_empty()):
		return pts
	var out: Array = []
	var a := from
	for p_v: Variant in pts:
		var b := p_v as Vector3
		# (to another storey of a ruin: by its ramps)
		var legs: Array = []
		for r_v: Variant in ruins:
			var r := r_v as KRuin
			if (r.covers(b.x, b.z) or r.covers(a.x, a.z)) and r.level_of(a.y) != r.level_of(b.y):
				legs = r.way(a, b.y)
				break
		legs.append(b)
		for q_v: Variant in legs:
			out.append_array(hazards.path(a, q_v as Vector3, known[side]) if not (known.get(side, {}) as Dictionary).is_empty() else [q_v])
			a = q_v
	return out


# ---------------------------------------------------------------------------
# who fights
# ---------------------------------------------------------------------------

## a member (the party's, or a foe) given its brain, stats and autopilot. `skill`: its stats scaled (a raider is no
## Spear-Queen). Returns its record, {} if it has no figure.
func enlist(m: Node3D, side: String, skill: float = 1.0, stats: Dictionary = {}) -> Dictionary:
	if by_member.has(m):
		return by_member[m]
	var fig := m.get("fig") as KCharFigure
	if fig == null:
		return {}
	Lab._install_combat_clips_on(fig)
	# its skills: `stats` given ({martial_arts, melee_atk, melee_def, dodge, toughness, strength, dexterity}), or its preset's
	var spec := {"stats": stats} if not stats.is_empty() else PlayerAvatar.build_combat_spec_from_preset(m.get("preset") as Dictionary)
	var st := KCombatStats.new("human", 100.0)
	var br := KCombatBrain.new()
	br.name = "Brain"
	m.add_child(br)
	br.setup(str(m.get("pid")), st, links, director, null)
	br.bind_figure(fig, true)
	br.actor_3d = m                               # the member is what stands on the ground; the figure is its child
	var sd: Dictionary = spec.get("stats", {})
	st.martial_arts = float(sd.get("martial_arts", 60.0)) * skill
	st.melee_attack = float(sd.get("melee_atk", 60.0)) * skill
	st.melee_defense = float(sd.get("melee_def", 60.0)) * skill
	st.dodge = float(sd.get("dodge", 60.0)) * skill
	st.toughness = float(sd.get("toughness", 60.0)) * skill
	st.strength = float(sd.get("strength", 60.0))
	st.dexterity = float(sd.get("dexterity", 60.0)) * skill
	st.perception = float(sd.get("perception", 55.0)) * skill
	var style := style_of(fig)
	st.armor_weight_kg = 3.5 if style == "martial_arts" else 9.0
	st.recalculate_derived(true)
	br.set_stance(KCombatBrain.Stance.BALANCED)
	br.idle_clip = "spear_guard_low" if Lab.clean_hold_is_two_handed_spear(fig) else String(links.style_idles.get(style, "unarmed_guard"))
	br.drive_figure = false
	director.register_fighter(br)
	var ai := KCombatAI.new().setup(br, m, side, style, str(m.get("who")))
	ai.route = func(from: Vector3, to: Vector3) -> Array: return _round_known(from, [to], side)
	var f := {"member": m, "brain": br, "stats": st, "ai": ai, "side": side, "down_t": 0.0}
	fighters.append(f)
	by_member[m] = f
	by_brain[br] = f
	m.set("pose_by", Callable(self, "_pose"))
	# EMP reaches a prosthetic; a machine whole
	st.status.prosthetics = 0
	for limb: String in KCombatStats.LIMBS:
		if String(st.limbs[limb].get("prosthetic_id", "")) != "":
			st.status.prosthetics += 1
	st.status.is_machine = st.species in ["skeleton", "aidol"]
	if fx != null:
		fx.track(m, fig, st)
	return f


## the way a figure fights, by what is in its right hand (props.json kind): the links' own styles
static func style_of(fig: KCharFigure) -> String:
	var id: Variant = fig.held.get("R")
	if id == null:
		return "martial_arts"
	var kind := str((fig.props.get(str(id), {}) as Dictionary).get("kind", ""))
	if Lab.clean_hold_is_two_handed_spear(fig) or kind in ["spear", "pike", "halberd", "glaive", "polearm", "staff", "trident"]:
		return "polearm"
	if kind in ["axe"]:
		return "axe"
	if kind in ["mace", "hammer", "club", "maul", "flail"]:
		return "blunt"
	if kind in ["sword", "sabre", "saber", "dagger", "knife", "blade", "machete", "scimitar"]:
		return "sword"
	# (a tool, a bow, a gun: nothing this head strikes with yet. Bare hands, the thing still in them)
	return "martial_arts"


## a body that is not the party's taken into the fight on a side ("party" or "foe"), stepped here from now on. `m`: a
## KFightBody, or anything with a member's walking parts. Returns its record ({} if it has no figure)
func add_body(m: Node3D, side: String, skill: float = 1.0, stats: Dictionary = {}) -> Dictionary:
	var f := enlist(m, side, skill, stats)
	if f.is_empty():
		return {}
	if not bodies.has(m):
		bodies.append(m)
	if side == "foe" and not foes.has(m):
		foes.append(m)
	return f


## an animal or a machine taken into the fight on a side (krator/combat/kcombat_creature.gd: a fauna rig, a Mechs kit
## walker), stepped here from now on: its stats and strikes are its species' (KCombatBestiary), `skill` scales its
## fighting skills. It poses itself (its clips are on its own player); it is not a member, so it has no figure to aim at
## or ragdoll. Returns its record ({} if the bestiary has nothing for it)
func add_creature(c: KCombatCreature, side: String, skill: float = 1.0) -> Dictionary:
	if by_member.has(c):
		return by_member[c]
	if c == null or c.spec.is_empty():
		return {}
	for row_v: Variant in KCombatBestiary.links_for(c.spec):
		var row: Dictionary = row_v
		if not links.has_link(String(row["attack"])):
			links._register_link(KCombatLinks._normalize_link(row))
	var st := KCombatBestiary.stats_for(c.spec)
	st.melee_attack *= skill
	st.melee_defense *= skill
	st.dodge *= skill
	var br := KCombatBrain.new()
	br.name = "Brain"
	c.add_child(br)
	br.setup(c.pid, st, links, director, null)
	br.anim_player = c.ap
	br.actor_3d = c
	br.idle_clip = c.idle_clip
	br.drive_figure = false
	br.set_stance(KCombatBrain.Stance.AGGRESSIVE if c.spec.get("family") in ["cat", "giant", "mech_large"] else KCombatBrain.Stance.BALANCED)
	director.register_fighter(br)
	c.brain = br
	var ai := KCombatAI.new().setup(br, c, side, String(c.spec["style"]), c.who)
	ai.route = func(from: Vector3, to: Vector3) -> Array: return _round_known(from, [to], side)
	var f := {"member": c, "brain": br, "stats": st, "ai": ai, "side": side, "down_t": 0.0}
	if c.crew != null:
		f["crew"] = c.crew
	fighters.append(f)
	by_member[c] = f
	by_brain[br] = f
	if not bodies.has(c):
		bodies.append(c)
	if side == "foe" and not foes.has(c):
		foes.append(c)
	_power(f)
	return f


# ---------------------------------------------------------------------------
# a walker's crew (krator/combat/kmech_crew.gd): who climbs on, who drives it, what reaches them
# ---------------------------------------------------------------------------

## the chance a blow that lands on a walker reaches whoever sits in an open seat or stands on its galleries (an enclosed
## cab, a sealed chest: the smaller one)
const CREW_HIT_OPEN := 0.3
const CREW_HIT_ENCLOSED := 0.06
const CREW_HIT_SHARE := 0.6     # of the blow's damage

var _boarding: Dictionary = {}  # member -> {mech, seat}: walking to its board spot


## `m` climbs into a seat of the walker `c` now (it must be beside it, or it is a start of the fight): "" if no seat.
## A fighter aboard is not fought by anyone and does not fight; a pilot aboard who can act makes the walker work
func board(m: Node3D, c: KCombatCreature, seat_id: String = "") -> String:
	if c == null or c.crew == null:
		return ""
	if _boarding.has(m):
		_boarding.erase(m)
		m.set("manual", false)
	var id := c.crew.board(m, seat_id)
	if id == "":
		return ""
	var f: Dictionary = by_member.get(m, {})
	if not f.is_empty():
		f["aboard"] = c
		_forget(f)
	var cf: Dictionary = by_member.get(c, {})
	if not cf.is_empty():
		_power(cf)
	said.emit("%s climbs into the %s's %s" % [str(m.get("who")), c.who, "seat" if String(c.crew.seat(id)["role"]) == "pilot" else "post"])
	return id


## these members walk to the walker's board spot and climb in (the first free seat, a pilot's first)
func order_board(who: Array, c: KCombatCreature) -> int:
	var n := 0
	for m_v: Variant in who:
		var m := m_v as Node3D
		if c == null or c.crew == null or not c.crew.seat_of(m).is_empty():
			continue
		_boarding[m] = {"mech": c}
		m.set("manual", true)                    # (it makes for the walker, not for a foe, until it is in)
		var f: Dictionary = by_member.get(m, {})
		if not f.is_empty():
			(f["ai"] as KCombatAI).no_orders()
		m.call("go_to", [c.crew.board_spot()])
		n += 1
	return n


## `m` climbs down from the walker it is aboard (a fallen one is laid beside it: the seat is free for another)
func unboard(m: Node3D) -> bool:
	var c := m.get_meta("krator_aboard") as KCombatCreature if m.has_meta("krator_aboard") else null
	if c == null or c.crew == null:
		return false
	var f: Dictionary = by_member.get(m, {})
	var fallen := not f.is_empty() and (f["ai"] as KCombatAI).out
	c.crew.leave(m, c.get_parent(), fallen)
	if not f.is_empty():
		f.erase("aboard")
		if fallen:
			m.rotation = Vector3(0.0, m.rotation.y, 0.0)
			# (it lies where it was laid; its fall clip, played once)
			var fg := m.get("fig") as KCharFigure
			if fg != null and fg.player.has_animation("knock_down"):
				fg.play("knock_down")
				fg.player.get_animation("knock_down").loop_mode = Animation.LOOP_NONE
	var cf: Dictionary = by_member.get(c, {})
	if not cf.is_empty():
		_power(cf)
	return true


## a pilot who can drive: alive, not out, able to act (not paralysed, not in stasis)
func can_pilot(p: Node3D) -> bool:
	var f: Dictionary = by_member.get(p, {})
	if f.is_empty():
		return is_instance_valid(p)                 # (a person not in the fight: an NPC driver, standing in it)
	var st := f["stats"] as KCombatStats
	return not (f["ai"] as KCombatAI).out and not st.is_incapacitated() and not st.status.cannot_act()


## a walker's fighter brought up to whether a pilot drives it: without one it stands dead (no orders, no strikes, no
## guard), and is still there to be struck
func _power(f: Dictionary) -> void:
	var cr := f.get("crew") as KMechCrew
	if cr == null or not cr.has_pilot_seat():
		return
	var c := f["member"] as KCombatCreature
	var was := c.powered
	c.powered = cr.can_drive(Callable(self, "can_pilot"))
	if was and not c.powered:
		var br := f["brain"] as KCombatBrain
		br._disable_all_hitboxes()
		br.active_attack_link = {}
		if br.state != KCombatBrain.State.IDLE and br.state != KCombatBrain.State.DOWNED:
			br._return_to_idle_or_buffer()
		for ex_v: Variant in director._exchanges:
			var ex: Dictionary = ex_v
			if ex["attacker"] == br and not bool(ex["contacted"]):
				ex["done"] = true
		(f["ai"] as KCombatAI).no_orders()
		c.set("activity", "No pilot")
		if not (f["ai"] as KCombatAI).out:
			said.emit("%s stands dead: no one at its levers" % c.who)
	elif not was and c.powered:
		c.set("activity", "Idle")
		said.emit("%s moves again" % c.who)


## a fighter that has gone aboard is no one's target and no one's order
func _forget(f: Dictionary) -> void:
	for o_v: Variant in fighters:
		var o := (o_v as Dictionary)["ai"] as KCombatAI
		if o.target == f["ai"]:
			o.target = null
		if o.ordered == f["ai"]:
			o.ordered = null
	var br := f["brain"] as KCombatBrain
	for ex_v: Variant in director._exchanges:
		var ex: Dictionary = ex_v
		if (ex["attacker"] == br or ex["defender"] == br) and not bool(ex["contacted"]):
			ex["done"] = true
	director.release_all_slots_for(br)
	(f["ai"] as KCombatAI).no_orders()
	var m := f["member"] as Node3D
	m.set("activity", "Aboard")
	if m.has_node("FoeRing"):
		(m.get_node("FoeRing") as Node3D).visible = false


## a blow that landed on a walker may reach the one in an open seat (or, rarely, in a cab): a share of it on their chest
## or head. Who it reaches is chosen by the exchange's count, so a fight replays the same
func _crew_hit(f: Dictionary, ex: Dictionary, report: Dictionary) -> void:
	var cr := f.get("crew") as KMechCrew
	if cr == null or not (report.get("limb_report") is Dictionary):
		return
	var dmg := float((report["limb_report"] as Dictionary).get("damage", 0.0))
	if dmg <= 0.0:
		return
	var on: Array = []
	for s_v: Variant in cr.seats:
		var s: Dictionary = s_v
		if s["person"] != null and by_member.has(s["person"]) and not ((by_member[s["person"]] as Dictionary)["ai"] as KCombatAI).out:
			on.append(s)
	if on.is_empty():
		return
	var h := absi(hash([exchanges, (f["member"] as Node3D).name]))
	var s0: Dictionary = on[h % on.size()]
	var p := float((h / 7) % 1000) / 1000.0
	if p >= (CREW_HIT_ENCLOSED if bool(s0["enclosed"]) else CREW_HIT_OPEN):
		return
	var pf: Dictionary = by_member[s0["person"]]
	var zone := "head" if (h / 13) % 3 == 0 else "chest"
	var st := pf["stats"] as KCombatStats
	st.apply_limb_damage(zone, dmg * CREW_HIT_SHARE, "blunt", true)
	said.emit("The blow reaches %s in the %s" % [str((s0["person"] as Node3D).get("who")), (f["member"] as Node3D).get("who")])
	if st.is_incapacitated():
		_down(pf, by_brain.get(ex.get("attacker"), {}), zone)


## a fighter let go (the fight is done with it): its brain and what the brain hung on its skeleton are taken off, and
## its figure is its keeper's again. A body added here is no longer stepped
func discharge(m: Node3D) -> void:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty():
		return
	var br := f["brain"] as KCombatBrain
	director.unregister_fighter(br)
	for ex_v: Variant in director._exchanges:
		if (ex_v as Dictionary)["attacker"] == br or (ex_v as Dictionary)["defender"] == br:
			(ex_v as Dictionary)["done"] = true
	for hb_v: Variant in br.hitboxes:
		if is_instance_valid(hb_v):
			var hat := (hb_v as Node).get_parent()
			(hat if hat is BoneAttachment3D else (hb_v as Node)).queue_free()
	for z: Variant in br.hurtboxes:
		var hurt := br.hurtboxes[z] as Node
		if is_instance_valid(hurt):
			# (each hangs from a bone attachment made for it)
			var att := hurt.get_parent()
			(att if att is BoneAttachment3D else hurt).queue_free()
	br.queue_free()
	fighters.erase(f)
	by_member.erase(m)
	by_brain.erase(br)
	bodies.erase(m)
	foes.erase(m)
	for o_v: Variant in fighters:
		var o := (o_v as Dictionary)["ai"] as KCombatAI
		if o.target == f["ai"]:
			o.target = null
		if o.ordered == f["ai"]:
			o.ordered = null
	m.set("pose_by", Callable())
	if not bool(m.get("carry_clip")) and not bool(m.get("pull_clip")):
		m.set("pace", 1.0)                 # (its statuses were the fight's)
	if fx != null:
		fx.untrack(m)
	exposures.erase(m)


## a foe stood in the world: a preset (PlayerAvatar's), made a member's node the party does not hold
func add_foe(preset: Dictionary, at: Vector3, yaw: float = 0.0, skill: float = 0.7) -> Node3D:
	var m := Member.new()
	party.add_child(m)
	m.setup(preset, party.get("ground_y") as Callable)
	m.place(at, yaw)
	foes.append(m)
	bodies.append(m)
	if enlist(m, "foe", skill).is_empty():
		foes.erase(m)
		bodies.erase(m)
		m.queue_free()
		return null
	# a red ring on the ground under him: from above, who is not ours
	var ring := MeshInstance3D.new()
	ring.name = "FoeRing"
	var tm := TorusMesh.new()
	tm.inner_radius = 0.50
	tm.outer_radius = 0.58
	tm.rings = 40
	tm.ring_segments = 6
	ring.mesh = tm
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.albedo_color = Color(0.62, 0.035, 0.02)
	ring.material_override = rm
	ring.scale = Vector3(1.0, 0.12, 1.0)
	ring.position = Vector3(0.0, 0.03, 0.0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(ring)
	_muster()
	return m


## the party's own made ready, when a foe is about: each enlisted, and what is being carried put down
func _muster() -> void:
	for h_v: Variant in (party.get("hauls") as Array).duplicate():
		party.call("put_down", str((h_v as Dictionary)["thing"]))
	for m_v: Variant in party.get("members") as Array:
		enlist(m_v as Node3D, "party")


func fighter(m: Node3D) -> Dictionary:
	return by_member.get(m, {})


func standing(side: String) -> Array:
	var out: Array = []
	for f_v: Variant in fighters:
		var f: Dictionary = f_v
		if str(f["side"]) == side and not (f["ai"] as KCombatAI).out:
			# (one aboard is counted in its walker; a walker no pilot drives is not standing for its side)
			if f.has("aboard") or (f.has("crew") and not (f["member"] as KCombatCreature).powered):
				continue
			out.append(f["member"])
	return out


func _step_boarding() -> void:
	for m_v: Variant in _boarding.keys():
		var m := m_v as Node3D
		var b: Dictionary = _boarding[m]
		var c := b["mech"] as KCombatCreature
		var f: Dictionary = by_member.get(m, {})
		if not is_instance_valid(m) or not is_instance_valid(c) or (not f.is_empty() and (f["ai"] as KCombatAI).out):
			_boarding.erase(m)
			if is_instance_valid(m):
				m.set("manual", false)
			continue
		var spot := c.crew.board_spot()
		var feet: Vector3 = m.call("feet") if m.has_method("feet") else m.global_position
		if Vector2(feet.x - spot.x, feet.z - spot.z).length() < 1.6:
			board(m, c)
		elif not bool(m.get("moving")) or (b.get("goal", spot) as Vector3).distance_to(spot) > 0.5:
			# (the walker moves: the spot moves with it)
			b["goal"] = spot
			m.call("go_to", [spot])


# ---------------------------------------------------------------------------
# orders
# ---------------------------------------------------------------------------

## these members onto that foe, until it is down
func order_attack(who: Array, foe: Node3D) -> int:
	var tf: Dictionary = by_member.get(foe, {})
	if tf.is_empty() or (tf["ai"] as KCombatAI).out:
		return 0
	var n := 0
	for m_v: Variant in who:
		var f: Dictionary = by_member.get(m_v, {})
		if f.is_empty() or (f["ai"] as KCombatAI).out or str(f["side"]) == str(tf["side"]):
			continue
		(f["ai"] as KCombatAI).attack(tf["ai"] as KCombatAI)
		n += 1
	return n


## these members were just sent somewhere (the party's own move order): each holds where she was sent
func note_move(who: Array) -> void:
	for m_v: Variant in who:
		var f: Dictionary = by_member.get(m_v, {})
		if f.is_empty() or (f["ai"] as KCombatAI).out:
			continue
		var path: Array = (m_v as Node3D).get("path")
		if not path.is_empty():
			(f["ai"] as KCombatAI).hold_at(path[path.size() - 1] as Vector3)


## no orders: they fight what comes near
func order_free(who: Array) -> void:
	for m_v: Variant in who:
		var f: Dictionary = by_member.get(m_v, {})
		if not f.is_empty():
			(f["ai"] as KCombatAI).no_orders()


## these members go for that part of the body ("" anywhere), where their strikes can be turned to it
func order_aim(who: Array, zone: String) -> int:
	var n := 0
	for m_v: Variant in who:
		var f: Dictionary = by_member.get(m_v, {})
		if not f.is_empty() and not (f["ai"] as KCombatAI).out:
			(f["ai"] as KCombatAI).prefer_zone = zone if KCombatLinks.ZONE_HEIGHT.has(zone) else ""
			n += 1
	return n


# ---------------------------------------------------------------------------
# by hand: the one the player walks, from her own eyes
# ---------------------------------------------------------------------------

## what a look is on: the nearest foe's part of the body under it. {foe, zone, s (metres off)} or {}
func aim(o: Vector3, d: Vector3) -> Dictionary:
	d = d.normalized()
	var best := {}
	for m_v: Variant in foes:
		var m: Node3D = m_v
		var fig := m.get("fig") as KCharFigure
		if fig == null or fig.skeleton == null or (by_member[m]["ai"] as KCombatAI).out:
			continue
		var f: Vector3 = m.call("feet")
		if (f - o).length() > AIM_FAR + 1.0:
			continue
		var hit := KCombatHitbox.zone_on_ray(fig.skeleton, o, d)
		if not hit.is_empty() and float(hit["s"]) <= AIM_FAR and (best.is_empty() or float(hit["s"]) < float(best["s"])):
			best = {"foe": m, "zone": str(hit["zone"]), "s": float(hit["s"])}
	return best


## a blow by hand: this member at that part of that foe, a light blow or a heavy one. The strike is hers to choose only
## so far: of what she knows, the one that goes there. {ok, why, attack, label}
func strike(m: Node3D, foe: Node3D, zone: String, heavy: bool = false) -> Dictionary:
	var f: Dictionary = by_member.get(m, {})
	var tf: Dictionary = by_member.get(foe, {})
	if f.is_empty() or tf.is_empty():
		return {"ok": false, "why": ""}
	var ai := f["ai"] as KCombatAI
	var br := f["brain"] as KCombatBrain
	if ai.out or (tf["ai"] as KCombatAI).out:
		return {"ok": false, "why": ""}
	var link := ai.pick_for_zone(zone, heavy)
	if link.is_empty():
		return {"ok": false, "why": "Nothing she knows reaches the %s" % str(ZONE_WORDS.get(zone, zone))}
	var a: Vector3 = m.call("feet")
	var b: Vector3 = foe.call("feet")
	var gap := Vector2(a.x - b.x, a.z - b.z).length()
	if gap > float(link.get("dist_m", 1.1)) + STEP_IN:
		return {"ok": false, "why": "Out of reach"}
	if br.state in [KCombatBrain.State.STAGGER, KCombatBrain.State.DOWNED]:
		return {"ok": false, "why": ""}
	var yaw := atan2(b.x - a.x, b.z - a.z)
	m.set("yaw", yaw)
	m.rotation = Vector3(0.0, yaw, 0.0)
	var was := br.state
	br.queue_action({"type": "attack", "attack": String(link["attack"]), "target": tf["brain"], "zone": zone})
	if br.state == KCombatBrain.State.APPROACH:
		br._set_state(KCombatBrain.State.IDLE, 0.0)
		return {"ok": false, "why": "No room to strike"}
	if br.state == KCombatBrain.State.WINDUP and was != KCombatBrain.State.WINDUP:
		ai.attacks += 1
		ai.last_attack = String(link["attack"])
	return {"ok": true, "attack": String(link["attack"]), "label": String(link.get("short", link["attack"])), "zone": zone}


## a guard by hand: "parry" or "dodge", timed against the blow coming (the brain's windows)
func defend(m: Node3D, kind: String) -> bool:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty() or (f["ai"] as KCombatAI).out:
		return false
	return (f["brain"] as KCombatBrain).queue_action({"type": kind})


## a member mid strike, guard or stagger keeps her feet where they are: the host walks her only when this says so
func can_walk(m: Node3D) -> bool:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty():
		return true
	if (f["ai"] as KCombatAI).out:
		return false
	return (f["brain"] as KCombatBrain).state in [KCombatBrain.State.IDLE, KCombatBrain.State.APPROACH]


## what the crosshair says of what it is on, for the one walked by hand: the foe, the part, how that part is, and what
## the buttons do. "" if it is on no foe
func aim_text(o: Vector3, d: Vector3, m: Node3D) -> String:
	var on := aim(o, d)
	if on.is_empty():
		return ""
	var foe: Node3D = on["foe"]
	var st := by_member[foe]["stats"] as KCombatStats
	var zone := str(on["zone"])
	var parts := PackedStringArray()
	for z: String in KCombatStats.LIMBS:
		var pct := int(round(maxf(0.0, float(st.limbs[z]["hp"]) / maxf(1.0, float(st.limbs[z]["max_hp"]))) * 100.0))
		parts.append(("[ %s %d%% ]" if z == zone else "%s %d%%") % [str(ZONE_WORDS[z]), pct])
	var f: Dictionary = by_member.get(m, {})
	var hint := ""
	if not f.is_empty():
		var light := (f["ai"] as KCombatAI).pick_for_zone(zone, false)
		var heavy := (f["ai"] as KCombatAI).pick_for_zone(zone, true)
		if light.is_empty():
			hint = "Nothing she knows reaches it"
		else:
			var a: Vector3 = m.call("feet")
			var b: Vector3 = foe.call("feet")
			var far := Vector2(a.x - b.x, a.z - b.z).length() > float(light.get("dist_m", 1.1)) + STEP_IN
			hint = "Out of reach" if far else "Left: %s   ·   Right: %s" % [str(light.get("short", light["attack"])), str(heavy.get("short", heavy["attack"]))]
	return "%s  ·  %s\n%s\n%s" % [str(foe.get("who")), str(ZONE_WORDS.get(zone, zone)), "  ".join(parts), hint]


# ---------------------------------------------------------------------------
# the mouse
# ---------------------------------------------------------------------------

## the foe a ray is on (the nearest along it), or null
func foe_at(o: Vector3, d: Vector3) -> Node3D:
	d = d.normalized()
	var best: Node3D = null
	var best_s := 1e9
	for m_v: Variant in foes:
		var m: Node3D = m_v
		var f: Vector3 = m.call("feet")
		var lying: bool = (by_member[m]["ai"] as KCombatAI).out
		var hit: Array = party.call("_ray_seg_dist", o, d, f + Vector3(0, 0.25, 0), f + Vector3(0, 0.6 if lying else 1.65, 0))
		if float(hit[0]) < (0.7 if lying else 0.36) and float(hit[1]) < best_s:
			best_s = float(hit[1])
			best = m
	return best


## how a fighter is, in a few words: the worst of its vital parts
func condition(m: Node3D) -> String:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty():
		return ""
	if (f["ai"] as KCombatAI).out:
		return "down"
	var st := f["stats"] as KCombatStats
	var worst := ""
	var worst_k := 1.0
	for limb: String in KCombatStats.LIMBS:
		var k := float(st.limbs[limb]["hp"]) / maxf(1.0, float(st.limbs[limb]["max_hp"]))
		if k < worst_k:
			worst_k = k
			worst = limb
	if worst_k > 0.98:
		return "unhurt"
	return "%s %d%%" % [worst.replace("_", " "), int(round(maxf(0.0, worst_k) * 100.0))]


## what the tooltip says of what a ray is on, "" if that is no foe
func hover(o: Vector3, d: Vector3) -> String:
	var foe := foe_at(o, d)
	if foe == null:
		return ""
	var f: Dictionary = by_member[foe]
	if (f["ai"] as KCombatAI).out:
		return "%s  ·  down" % str(foe.get("who"))
	var sel: Array = party.get("selected")
	return "%s  ·  %s%s" % [str(foe.get("who")), condition(foe), "\nRight click: attack" if not sel.is_empty() else ""]


## a mouse button on the world: true if it was on a foe (a right click sends the selected at it)
func click(o: Vector3, d: Vector3, right: bool, _shift: bool = false) -> bool:
	var foe := foe_at(o, d)
	if foe == null:
		return false
	if right and order_attack(party.get("selected") as Array, foe) > 0:
		said.emit("Attack %s" % str(foe.get("who")))
	return true


# ---------------------------------------------------------------------------
# each frame
# ---------------------------------------------------------------------------

func step(dt: float) -> void:
	if fighters.is_empty() or director.tactical_paused:
		return
	_clock += dt
	for m_v: Variant in bodies:
		(m_v as Node3D).call("step", dt)
	_step_status(dt)
	_step_boarding()
	var heads: Array = []
	for f_v: Variant in fighters:
		var fh: Dictionary = f_v
		if fh.has("aboard"):
			continue                             # (no one fights the ones aboard, nor do they)
		if fh.has("crew") and not (fh["member"] as KCombatCreature).powered:
			continue                             # (a walker with no pilot is no one's foe to choose: it is struck in passing)
		heads.append(fh["ai"])
	var was := fighting
	fighting = not standing("party").is_empty() and not standing("foe").is_empty()
	for f_v2: Variant in fighters:
		var f: Dictionary = f_v2
		var ai := f["ai"] as KCombatAI
		var m := f["member"] as Node3D
		if f.has("aboard"):
			(f["brain"] as KCombatBrain).drive_figure = ai.out
			continue
		if f.has("crew"):
			_power(f)
			if not (m as KCombatCreature).powered:
				(f["brain"] as KCombatBrain).drive_figure = false
				continue
		# one walked by hand is the player's; one with a load in her hands is busy with it
		ai.manual = bool(m.get("manual")) or bool(m.get("carry_clip")) or bool(m.get("pull_clip"))
		(f["brain"] as KCombatBrain).drive_figure = ai.out or _in_fight(f)
		ai.step(dt, heads)
		# (what her status window says she is doing)
		if ai.out:
			m.set("activity", "Down")
		elif fighting and not ai.manual:
			m.set("activity", "Fighting" if ai.target != null else "On guard")
	director.tick(dt)
	_ease_apart(dt)
	for f_v3: Variant in fighters:
		var f3: Dictionary = f_v3
		var ai3 := f3["ai"] as KCombatAI
		if not ai3.out and (f3["stats"] as KCombatStats).is_incapacitated():
			_down(f3, {}, "")                    # (bled out)
		elif ai3.out and float(f3["down_t"]) > 0.0:
			f3["down_t"] = float(f3["down_t"]) - dt
			if float(f3["down_t"]) <= 0.0:
				director.unregister_fighter(f3["brain"] as KCombatBrain)    # it lies as it fell
	if was and not (not standing("party").is_empty() and not standing("foe").is_empty()):
		fighting = false
		var winner := "party" if not standing("party").is_empty() else "foe"
		for f_v4: Variant in fighters:
			var f4: Dictionary = f_v4
			(f4["ai"] as KCombatAI).no_orders()
			if not (f4["ai"] as KCombatAI).out:
				(f4["member"] as Node3D).set("activity", "Idle")
		fight_over.emit(winner)
		said.emit("The fight is over" if winner == "party" else "The party is down")


## two of a side who have come to stand in each other (each drawn to its own enemy, mid strike, where its head does
## not walk it) are eased apart, sideways of nobody's blow by much. One walked by hand is not moved: the other gives way
func _ease_apart(dt: float) -> void:
	for i in range(fighters.size()):
		var a: Dictionary = fighters[i]
		if (a["ai"] as KCombatAI).out:
			continue
		for j in range(i + 1, fighters.size()):
			var b: Dictionary = fighters[j]
			if (b["ai"] as KCombatAI).out or str(a["side"]) != str(b["side"]):
				continue
			var ma := a["member"] as Node3D
			var mb := b["member"] as Node3D
			var off := Vector3(mb.position.x - ma.position.x, 0.0, mb.position.z - ma.position.z)
			var d := off.length()
			if d >= SHOULDER_M:
				continue
			var dirn := (off / d) if d > 0.02 else Vector3(1.0, 0.0, 0.0).rotated(Vector3.UP, float(i * 7 + j * 3))
			var push := minf((SHOULDER_M - d) * 0.5, EASE_MPS * dt)
			var a_fixed := (a["ai"] as KCombatAI).manual
			var b_fixed := (b["ai"] as KCombatAI).manual
			if a_fixed and b_fixed:
				continue
			if not a_fixed:
				ma.position -= dirn * push * (2.0 if b_fixed else 1.0)
			if not b_fixed:
				mb.position += dirn * push * (2.0 if a_fixed else 1.0)


# ---------------------------------------------------------------------------
# statuses, hazards and blasts
# ---------------------------------------------------------------------------

## a hazard's effect on a fighter, as the hazard system names it (burn, freeze, poison, rad, phase, ...), at its dose
## (units a second) for dt seconds: KHazard's Area3Ds call this for the bodies inside them
func expose(m: Node3D, hazard_effect: String, units_per_s: float, dt: float) -> float:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty():
		return 0.0
	return (f["stats"] as KCombatStats).status.dose(hazard_effect, units_per_s, dt)


## a status put straight on a fighter (a drink, a spell, a test)
func afflict(m: Node3D, effect: String, amount: float) -> float:
	var f: Dictionary = by_member.get(m, {})
	return 0.0 if f.is_empty() else (f["stats"] as KCombatStats).status.apply(effect, amount)


## an incendiary explosion at `at` (a grenade, a mine shot where it lies): fire, burning by the falloff, the near thrown
## down and the far staggered, and the ground left burning (KHazard.MINES.incendiary leaves heat for 30 s). Returns the hits
func incendiary(at: Vector3) -> Array:
	return explode_load("incendiary", at)


## a mine load's blast at `at` now: laid and set off at once (KHazardSet.detonate), so it leaves what that load leaves
func explode_load(load: String, at: Vector3) -> Array:
	var rec := hazards.lay_mine(load, at, {"exposed": true})
	_last_hits = []
	hazards.detonate(rec)
	return _last_hits


var _last_hits: Array = []


## a mine went off (stepped on, shot, or explode_load): the director's blast for the hurt and the throw, then each body in
## reach takes the load's doses by the falloff (burning, frost, a shock, gas, EMP)
func _on_detonated(rec: Dictionary, at: Vector3, load: String, left: Dictionary) -> void:
	var B: Dictionary = BLASTS.get(load, BLASTS["frag"])
	var radius := float(KHazard.of(rec)["mine"]["blast"])
	var hits: Array = director.explode(at, radius, float(B["damage"]), String(B["type"]), float(B["knock"]), {})
	# a blast's force on the ruins round it (a frag's and an incendiary's most; an EMP's none)
	for r_v: Variant in ruins:
		(r_v as KRuin).damage(at, radius * 2.5, {"frag": 70.0, "incendiary": 55.0, "stun": 15.0, "cryo": 20.0}.get(load, 0.0))
	for f_v: Variant in fighters:
		var f: Dictionary = f_v
		if (f["ai"] as KCombatAI).out:
			continue
		var bl := KHazard.blast(rec, ((f["member"] as Node3D).call("feet") as Vector3) + Vector3(0.0, 0.5, 0.0))
		if bl.is_empty():
			continue
		var D: Dictionary = (bl["doses"] as Dictionary).duplicate()
		D.erase("damage")                      # (the director's blast dealt the hurt)
		KHazardExposure.apply_blast(f["stats"] as KCombatStats, D)
	if fx != null:
		fx.blast(at, radius, float(KHazard.of(left).get("until", hazards.t)) - hazards.t if not left.is_empty() else 0.4, load)
	if audio != null:
		audio.play_cue("energy_burst_boom", at)
	for h_v: Variant in hits:
		var h: Dictionary = h_v
		var f: Dictionary = by_brain.get(h["brain"], {})
		if not f.is_empty() and not (f["ai"] as KCombatAI).out:
			var m := f["member"] as Node3D
			m.call("stop")
			if (f["stats"] as KCombatStats).is_incapacitated():
				_down(f, {}, "chest")
	_last_hits = hits
	said.emit("An explosion: %d caught in it" % hits.size())


## a body knocked down hard: its skeleton goes loose (KRagdoll) and its brain holds it down until it comes to rest
func _on_knocked(brain: Node, push: Vector3) -> void:
	if push.length() < RAGDOLL_MPS:
		return
	var f: Dictionary = by_brain.get(brain, {})
	if f.is_empty():
		return
	var m := f["member"] as Node3D
	var fig := m.get("fig") as KCharFigure
	if fig == null or ragdolls.has(m):
		return
	var g: Variant = m.get("ground_y")
	if not (g is Callable) or not (g as Callable).is_valid():
		g = party.get("ground_y") if party != null else Callable()
	var rd := KRagdoll.new()
	if not rd.start(fig, push, g if g is Callable else Callable()):
		return
	ragdolls[m] = rd
	if not ruins.is_empty():
		rd.ground3 = func(x: float, z: float, y: float) -> float: return stand_y(x, z, y, m)
	var br := f["brain"] as KCombatBrain
	br.drive_figure = false
	br.state_duration = 1e9                       # (down until it comes to rest)


func _step_ragdolls(dt: float) -> void:
	for m_v: Variant in ragdolls.keys():
		var m := m_v as Node3D
		var rd := ragdolls[m] as KRagdoll
		var f: Dictionary = by_member.get(m, {})
		if f.is_empty() or not is_instance_valid(m):
			ragdolls.erase(m_v)
			continue
		var dead := (f["ai"] as KCombatAI).out
		# (the dead at rest are not stepped, unless a ruin may yet go from under them)
		if not (dead and rd.settled and ruins.is_empty()):
			rd.step(dt)
		if dead:
			var at_d := rd.rest_xz()
			m.position = at_d
			f["y"] = at_d.y
		if not rd.settled:
			continue
		var br := f["brain"] as KCombatBrain
		if dead:
			continue                              # (the dead lie as they fell: the pose stays, nothing poses it again)
		# at rest: the body is where its hips came down, and gets up from there
		var at := rd.rest_xz()
		m.position = Vector3(at.x, at.y, at.z)
		f["y"] = at.y
		m.set("yaw", rd.lying_yaw())
		rd.stop()
		ragdolls.erase(m_v)
		br.drive_figure = true
		if br.state == KCombatBrain.State.DOWNED:
			br.state_duration = br.state_time     # (the get-up starts on its next tick)


func _step_status(dt: float) -> void:
	for r_v: Variant in ruins:
		(r_v as KRuin).step(dt)
	_step_ragdolls(dt)
	hazards.step(dt)
	for f_v: Variant in fighters:
		var f: Dictionary = f_v
		var m := f["member"] as Node3D
		var st := f["stats"] as KCombatStats
		if (f["ai"] as KCombatAI).out:
			# (the dead lie where they fell; when what they lie on comes down, they come down with it)
			if not ruins.is_empty() and not ragdolls.has(m):
				var fe: Vector3 = m.call("feet")
				var was_d := float(f.get("y", fe.y))
				var sy_d := stand_y(fe.x, fe.z, was_d, m)
				if sy_d < was_d - 0.3:
					_on_knocked(f["brain"], Vector3(0.0, -1.0, 0.0) * RAGDOLL_MPS * 1.2)
					if ragdolls.has(m):
						(ragdolls[m] as KRagdoll).ground3 = func(x: float, z: float, y: float) -> float: return stand_y(x, z, y, m)
					else:
						m.position.y = sy_d
					f["y"] = sy_d
			continue
		# what it stands in (heat, gas, a time field ...), and what it steps on (a trap, a mine)
		var feet: Vector3 = m.call("feet")
		var ex: KHazardExposure = exposures.get(m)
		if ex == null:
			ex = KHazardExposure.new()
			exposures[m] = ex
		# a ruin's floors bear it: up a ramp, along a floor, and when what was under it is gone, it falls
		if not ruins.is_empty() and not ragdolls.has(m):
			var was := float(f.get("y", feet.y))
			var sy := stand_y(feet.x, feet.z, was, m)
			if sy < was - FALL_M:
				var drop := was - sy
				(f["brain"] as KCombatBrain).enter_downed("knock_down", "ual_get_up", 1.6, 0.65)
				# (it drops loose; the ragdoll lands on whatever is under it now, a floor below or the ground)
				var yaw := float(m.get("yaw")) if m.get("yaw") != null else 0.0
				_on_knocked(f["brain"], Vector3(sin(yaw) * 0.4, -1.0, cos(yaw) * 0.4).normalized() * RAGDOLL_MPS * 1.2)
				if ragdolls.has(m):
					var rd := ragdolls[m] as KRagdoll
					rd.ground3 = func(x: float, z: float, y: float) -> float: return stand_y(x, z, y, m)
				st.apply_limb_damage("left_leg", drop * 7.0, "blunt", true)
				st.apply_limb_damage("right_leg", drop * 7.0, "blunt", true)
				said.emit("%s falls through the floor" % str(m.get("who")))
				f["y"] = sy
			else:
				m.position.y = sy
				f["y"] = sy
				var hold: Variant = m.get("holder")
				if hold is Node3D and is_instance_valid(hold):
					(hold as Node3D).global_position.y = sy
				for r_v: Variant in ruins:
					(r_v as KRuin).load_at(Vector3(feet.x, sy, feet.z), dt, 80.0)
			feet = m.call("feet")
		ex.step(hazards, feet, dt, st)
		# what it sees and what it felt, its side knows from now on
		var side := String(f["side"])
		if not known.has(side):
			known[side] = {}
		var kn: Dictionary = known[side]
		for id: Variant in ex.last_ids:
			kn[id] = true
		hazards.notice(feet, st.status.sight_m, kn, dt, st.perception, side, hazards.light_at(feet))
		hazards.step_on(feet)
		# a moving hazard drags it (a throat's in-breath, a race, a surge) and holds it back (a mire): the pull moves the
		# body itself, as a CharacterBody3D adds it to its velocity
		var dr := hazards.drift(feet + Vector3(0.0, 0.8, 0.0))
		var pull: Vector3 = dr["pull"]
		if pull.length() > 0.001 and not ragdolls.has(m):
			m.position += Vector3(pull.x, 0.0, pull.z) * dt
		f["drift_speed"] = float(dr["speed"])
		# how fast it walks: its statuses and stance (a cart or a load set their own pace)
		if not bool(m.get("carry_clip")) and not bool(m.get("pull_clip")):
			m.set("pace", (f["brain"] as KCombatBrain).stance_move_speed_mult() * float(f.get("drift_speed", 1.0)))
		# a lift holds it up, and lets it fall
		var fig := m.get("fig") as Node3D
		if fig != null:
			fig.position.y = st.status.lift_h
		if st.status.fall_from > 0.0:
			var h := st.status.fall_from
			st.status.fall_from = 0.0
			st.apply_limb_damage("left_leg", h * 14.0, "blunt", true)
			st.apply_limb_damage("right_leg", h * 14.0, "blunt", true)
			(f["brain"] as KCombatBrain).enter_downed("knock_down", "ual_get_up", 0.9, 0.65)
		if st.is_incapacitated() and not (f["ai"] as KCombatAI).out:
			_down(f, {}, "")
	if fx != null:
		fx.step(dt)


## its brain poses it: a fight is on and it is neither down nor busy with a load
func _in_fight(f: Dictionary) -> bool:
	var ai := f["ai"] as KCombatAI
	if ai.out:
		return true
	var m := f["member"] as Node3D
	if bool(m.get("carry_clip")) or bool(m.get("pull_clip")):
		return false
	return fighting or (f["brain"] as KCombatBrain).state != KCombatBrain.State.IDLE


## KPartyMember.pose_by: true when the fight poses this member (it then leaves its figure alone)
func _pose(m: Node3D, vel: Vector3, _dt: float) -> bool:
	var f: Dictionary = by_member.get(m, {})
	if f.has("aboard"):
		# (aboard: the crew's clip, sat or standing, or slumped where it fell; advanced here)
		var fa := m.get("fig") as KCharFigure
		if fa != null:
			fa._process(clampf(_dt, 0.0, 0.05))
		return true
	if f.is_empty() or not _in_fight(f):
		return false
	var ai := f["ai"] as KCombatAI
	if ai.out:
		return true
	var br := f["brain"] as KCombatBrain
	var fig := m.get("fig") as KCharFigure
	if br.state == KCombatBrain.State.IDLE or br.state == KCombatBrain.State.APPROACH:
		var want := br.resolve_clip(br.idle_clip)
		if bool(m.get("moving")):
			want = "run" if vel.length() > 3.2 and fig.player.has_animation("run") else "walk"
		if fig.player.has_animation(want) and fig._clip != want:
			fig.play(want)
	return true


func _on_contact(ex: Dictionary, report: Dictionary) -> void:
	exchanges += 1
	var f: Dictionary = by_brain.get(ex.get("defender"), {})
	if f.is_empty() or (f["ai"] as KCombatAI).out:
		return
	if f.has("crew"):
		_crew_hit(f, ex, report)
	if (f["stats"] as KCombatStats).is_incapacitated():
		var limb := ""
		if report.get("limb_report") is Dictionary:
			limb = str((report["limb_report"] as Dictionary).get("limb", ""))
		_down(f, by_brain.get(ex.get("attacker"), {}), limb)


## a fighter is out of it: it falls and lies, and what was aimed at it is called off
func _down(f: Dictionary, by: Dictionary, zone: String) -> void:
	var ai := f["ai"] as KCombatAI
	var br := f["brain"] as KCombatBrain
	var m := f["member"] as Node3D
	ai.out = true
	f["down_t"] = FALL_S
	if f.has("aboard"):
		# (killed or knocked out in the seat: it slumps where it sits; its walker stands dead until another takes it off
		# and sits there: unboard, then board)
		br._disable_all_hitboxes()
		br.active_attack_link = {}
		director.release_all_slots_for(br)
		m.rotation.x = 0.4
		var fs := m.get("fig") as KCharFigure
		if fs != null:
			fs.looping = fs._clip
		var cf: Dictionary = by_member.get(f["aboard"], {})
		if not cf.is_empty():
			_power(cf)
		var by_a: Node3D = by.get("member") if not by.is_empty() else null
		fighter_down.emit(m, by_a, zone)
		said.emit("%s is down in the %s's seat" % [str(m.get("who")), (f["aboard"] as Node3D).get("who")])
		return
	if f.has("crew"):
		# (the walker is wrecked: whoever aboard can still move climbs out to fight on foot)
		for p_v: Variant in (f["crew"] as KMechCrew).aboard():
			var pf: Dictionary = by_member.get(p_v, {})
			if not pf.is_empty() and not (pf["ai"] as KCombatAI).out:
				unboard(p_v)
	m.call("stop")
	m.set("slaved", true)                         # (no order walks it: it is placed where it lies)
	m.set("moving", false)
	if m.has_node("FoeRing"):
		(m.get_node("FoeRing") as Node3D).visible = false
	for ex_v: Variant in director._exchanges:
		var ex: Dictionary = ex_v
		if bool(ex["done"]):
			continue
		if ex["defender"] == br and not bool(ex["contacted"]):
			# a blow already on its way at it is pulled
			var atk := ex["attacker"] as KCombatBrain
			if atk != null and atk != br:
				atk.active_attack_link = {}
				atk._return_to_idle_or_buffer()
			ex["done"] = true
		elif ex["attacker"] == br and not bool(ex["contacted"]):
			ex["done"] = true
	br._disable_all_hitboxes()
	br.active_attack_link = {}
	if br.state == KCombatBrain.State.DOWNED and br._downed_phase == 0:
		br.state_duration = 1e9                   # (already falling: it stays where the fall leaves it)
	else:
		# (standing, or on its way back up from a knock-down: down it goes, one way or another of those its figure has:
		# the clip packs' falls and deaths, chosen by who it is, so a fight falls the same way twice)
		var falls: Array = []
		var fg0 := m.get("fig") as KCharFigure
		for fc: String in DEATH_CLIPS:
			if fg0 != null and fg0.player.has_animation(fc):
				falls.append(fc)
		var fall := "knock_down" if falls.is_empty() else String(falls[absi(hash(str(m.get("who")))) % falls.size()])
		br.enter_downed(fall, "ual_get_up", 1e9, 0.65)
		# (the brain's clip lookup knows a body's own clips, not always its clip packs': where it put another clip in the
		# fall's place, an idle, the fall is played on the figure itself)
		if fg0 != null and fg0._clip != fall and fg0.player.has_animation(fall):
			fg0.play(fall)
	# (the fall is where it rests: a clip played once goes back to the figure's standing clip when it ends, and the
	# fallen stood up again, frozen in their guard)
	var fig := m.get("fig") as KCharFigure
	if fig != null and fig._clip != "":
		fig.looping = fig._clip
		# (a clip pack's clip plays as a loop unless the body's clip list says otherwise: a fall must play once)
		if fig.player.has_animation(fig._clip):
			fig.player.get_animation(fig._clip).loop_mode = Animation.LOOP_NONE
	director.release_all_slots_for(br)
	var by_m: Node3D = by.get("member") if not by.is_empty() else null
	fighter_down.emit(m, by_m, zone)
	if by_m != null:
		said.emit("%s is down: %s%s" % [str(m.get("who")), str(by_m.get("who")), ("  ·  " + zone.replace("_", " ")) if zone != "" else ""])
	else:
		said.emit("%s is down" % str(m.get("who")))
