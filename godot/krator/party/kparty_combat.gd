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
## Others in the world each have a stance (add_npc, set_stance): "player" (one of the party: the player's to command),
## "ally" (fights beside the party, for itself: side "party" but stepped here and taking no orders), "neutral" (side
## "neutral": goes for nobody, and nobody goes for it unless sent; struck, it turns on the striker's side) or "hostile"
## (side "foe", like the raiders). A ring on the ground under each says which: blue, yellow, red.
##
## It serves a fight with no party in it too (a town's lancers against raiders: esper/es_fight.gd): setup(null), then
## add_body for each side, the bodies KFightBody (krator/combat/kfight_body.gd) or anything a member is. Sides are
## "party" (ours, or the town's) and "foe".

const Member := preload("res://krator/party/kparty_member.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const Lab := preload("res://character_lab.gd")      # its combat clips: the grounded knock-down, the spear's guard and thrusts

const FALL_S := 1.7              # seconds a fall is played before the body is left as it lies
const STEP_IN := 0.9             # how much farther than a strike's own reach a blow by hand may start: she steps in
const SHOULDER_M := 0.78         # two of a side nearer than this are eased apart
const EASE_MPS := 1.6            # ... no faster than this
const AIM_FAR := 6.0             # how far off a look still finds a part of a foe
const SIDE_OF := {"player": "party", "ally": "party", "neutral": "neutral", "hostile": "foe"}
const STANCES := ["player", "ally", "neutral", "hostile"]
const STANCE_WORDS := {"player": "yours", "ally": "allied", "neutral": "neutral", "hostile": "hostile"}
const RING_COLORS := {"ally": Color(0.08, 0.42, 0.92), "neutral": Color(0.86, 0.68, 0.06), "hostile": Color(0.62, 0.035, 0.02)}
## what a body may be in when it comes into the world (set_meta("status", [...]) on its node: applied when it is enlisted)
const STATUSES := {
	"wounded": "Wounded", "badly_wounded": "Badly wounded", "bleeding": "Bleeding", "exhausted": "Exhausted",
	"crippled_leg": "Crippled leg", "crippled_arm": "Crippled arm",
}
const ZONE_WORDS := {"head": "head", "chest": "chest", "stomach": "stomach", "left_arm": "left arm", "right_arm": "right arm", "left_leg": "left leg", "right_leg": "right leg"}

signal fighter_down(member: Node3D, by: Node3D, zone: String)
signal fight_over(winner: String)
signal said(text: String)

var party: Node3D = null
var links: KCombatLinks = null
var director: KCombatDirector = null
var audio: KCombatAudio = null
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
	if sound:
		audio = KCombatAudio.new(director)
		audio.name = "Audio"
		director.add_child(audio)


# ---------------------------------------------------------------------------
# who fights
# ---------------------------------------------------------------------------

## a member (the party's, or a foe) given its brain, stats and autopilot. `skill`: its stats scaled (a raider is no
## Spear-Queen). Returns its record, {} if it has no figure.
func enlist(m: Node3D, side: String, skill: float = 1.0, stats: Dictionary = {}) -> Dictionary:
	if by_member.has(m):
		return by_member[m]
	if m.has_meta("skill"):
		skill = float(m.get_meta("skill"))          # (how good it was made, when it came into the world)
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
	var style := style_of(fig)
	st.armor_weight_kg = 3.5 if style == "martial_arts" else 9.0
	st.recalculate_derived(true)
	br.set_stance(KCombatBrain.Stance.BALANCED)
	br.idle_clip = "spear_guard_low" if Lab.clean_hold_is_two_handed_spear(fig) else String(links.style_idles.get(style, "unarmed_guard"))
	br.drive_figure = false
	if m.has_meta("status"):
		apply_status(st, m.get_meta("status") as Array)
	director.register_fighter(br)
	var ai := KCombatAI.new().setup(br, m, side, style, str(m.get("who")))
	var f := {"member": m, "brain": br, "stats": st, "ai": ai, "side": side, "down_t": 0.0}
	fighters.append(f)
	by_member[m] = f
	by_brain[br] = f
	m.set("pose_by", Callable(self, "_pose"))
	return f


## a body's stats put in the state it comes into the world with: hurt (all its parts down to 60 %, or 35 % with its vital
## parts at 45 %), bleeding (from the chest and stomach), worn out (its poise and focus at a quarter), a leg or the off
## arm crippled (the weapon arm is kept: a body with none would hold nothing)
static func apply_status(st: KCombatStats, status: Array) -> void:
	for s_v: Variant in status:
		match str(s_v):
			"wounded":
				for l: String in KCombatStats.LIMBS:
					st.limbs[l]["hp"] = minf(float(st.limbs[l]["hp"]), float(st.limbs[l]["max_hp"]) * 0.6)
			"badly_wounded":
				for l2: String in KCombatStats.LIMBS:
					var k := 0.45 if KCombatStats.VITAL_LIMBS.has(l2) else 0.35
					st.limbs[l2]["hp"] = minf(float(st.limbs[l2]["hp"]), float(st.limbs[l2]["max_hp"]) * k)
			"bleeding":
				st.limbs["chest"]["bleed_rate"] = float(st.limbs["chest"]["bleed_rate"]) + 1.1
				st.limbs["stomach"]["bleed_rate"] = float(st.limbs["stomach"]["bleed_rate"]) + 0.6
			"exhausted":
				st.poise = st.max_poise * 0.25
				st.focus = st.max_focus * 0.25
			"crippled_leg":
				st.limbs["left_leg"]["hp"] = 0.0
				st.limbs["left_leg"]["crippled"] = true
			"crippled_arm":
				st.limbs["left_arm"]["hp"] = 0.0
				st.limbs["left_arm"]["crippled"] = true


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


## a foe stood in the world: a preset (PlayerAvatar's), made a member's node the party does not hold
func add_foe(preset: Dictionary, at: Vector3, yaw: float = 0.0, skill: float = 0.7) -> Node3D:
	return add_npc(preset, at, yaw, "hostile", skill)


## one of the world who is not the party's, stood with a stance ("ally", "neutral" or "hostile"; for "player" the host
## adds a party member). Returns its node, null if it could not be made a fighter
func add_npc(preset: Dictionary, at: Vector3, yaw: float = 0.0, stance: String = "hostile", skill: float = 0.7, status: Array = []) -> Node3D:
	if stance == "player" or not SIDE_OF.has(stance):
		stance = "hostile"
	var m := Member.new()
	party.add_child(m)
	m.setup(preset, party.get("ground_y") as Callable)
	m.place(at, yaw)
	if not status.is_empty():
		m.set_meta("status", status.duplicate())
	foes.append(m)
	bodies.append(m)
	if enlist(m, str(SIDE_OF[stance]), skill).is_empty():
		foes.erase(m)
		bodies.erase(m)
		m.queue_free()
		return null
	m.set_meta("stance", stance)
	_ring(m, stance)
	if stance == "hostile":
		_muster()
	return m


## a ring on the ground under one who is not the party's, in its stance's colour (none for the party's own)
func _ring(m: Node3D, stance: String) -> void:
	var ring := m.get_node_or_null("FoeRing") as MeshInstance3D
	if not RING_COLORS.has(stance):
		if ring != null:
			m.remove_child(ring)
			ring.queue_free()
		return
	if ring == null:
		ring = MeshInstance3D.new()
		ring.name = "FoeRing"
		var tm := TorusMesh.new()
		tm.inner_radius = 0.50
		tm.outer_radius = 0.58
		tm.rings = 40
		tm.ring_segments = 6
		ring.mesh = tm
		ring.material_override = StandardMaterial3D.new()
		(ring.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.scale = Vector3(1.0, 0.12, 1.0)
		ring.position = Vector3(0.0, 0.03, 0.0)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.add_child(ring)
	(ring.material_override as StandardMaterial3D).albedo_color = RING_COLORS[stance]


## the stance of one in the world: "player" for the party's own, else what it was stood with or turned to
func stance_of(m: Node3D) -> String:
	if m == null:
		return ""
	if (party.get("members") as Array).has(m):
		return "player"
	if m.has_meta("stance"):
		return str(m.get_meta("stance"))
	var f: Dictionary = by_member.get(m, {})
	return {"party": "ally", "neutral": "neutral", "foe": "hostile"}.get(str(f.get("side", "")), "")


## one in the world turned to another stance: into the party ("player") or out of it, to fight beside it, stand aside
## or fight it. False if it cannot (the party's last member cannot leave it; one who is down stays as it lies)
func set_stance(m: Node3D, stance: String) -> bool:
	if m == null or not SIDE_OF.has(stance):
		return false
	var f: Dictionary = by_member.get(m, {})
	if not f.is_empty() and (f["ai"] as KCombatAI).out:
		return false
	var members: Array = party.get("members")
	var in_party := members.has(m)
	if stance == "player":
		if not in_party:
			bodies.erase(m)
			foes.erase(m)
			party.call("adopt", m)
		m.set_meta("stance", "player")
		_ring(m, "player")
		if not f.is_empty():
			_set_side(f, "party")
		said.emit("%s joins the party" % str(m.get("who")))
		return true
	if in_party:
		if members.size() <= 1:
			return false
		party.call("release", m)
	if not bodies.has(m):
		bodies.append(m)
	if not foes.has(m):
		foes.append(m)
	if f.is_empty():
		f = enlist(m, str(SIDE_OF[stance]))
		if f.is_empty():
			return false
	_set_side(f, str(SIDE_OF[stance]))
	m.set_meta("stance", stance)
	_ring(m, stance)
	if stance == "hostile":
		_muster()
	said.emit("%s is %s now" % [str(m.get("who")), str(STANCE_WORDS[stance])])
	return true


## a fighter's side changed: its orders dropped, and those who were after it as an enemy and are now of its side let it be
func _set_side(f: Dictionary, side: String) -> void:
	var ai := f["ai"] as KCombatAI
	f["side"] = side
	ai.side = side
	ai.no_orders()
	ai.target = null
	for o_v: Variant in fighters:
		var o := (o_v as Dictionary)["ai"] as KCombatAI
		if o == ai:
			continue
		if o.target == ai and (o.side == side or side == "neutral"):
			o.target = null
		if o.ordered == ai and o.side == side:
			o.ordered = null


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
			out.append(f["member"])
	return out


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
	var bleeding := false
	for limb2: String in KCombatStats.LIMBS:
		if float(st.limbs[limb2]["bleed_rate"]) > 0.05:
			bleeding = true
	var tired := st.poise < st.max_poise * 0.35
	var extra := (", bleeding" if bleeding else "") + (", worn out" if tired else "")
	if worst_k > 0.98:
		return "unhurt" + extra
	return "%s %d%%%s" % [worst.replace("_", " "), int(round(maxf(0.0, worst_k) * 100.0)), extra]


## what the tooltip says of what a ray is on, "" if that is no foe
func hover(o: Vector3, d: Vector3) -> String:
	var foe := foe_at(o, d)
	if foe == null:
		return ""
	var f: Dictionary = by_member[foe]
	if (f["ai"] as KCombatAI).out:
		return ""                                   # (one who lies is the party's to look at: a body to search)
	var sel: Array = party.get("selected")
	var st := stance_of(foe)
	var can_attack := not sel.is_empty() and st != "ally"
	return "%s  ·  %s  ·  %s%s" % [str(foe.get("who")), str(STANCE_WORDS.get(st, st)), condition(foe), "\nRight click: attack" if can_attack else ""]


## a mouse button on the world: true if it was on a foe (a right click sends the selected at it)
func click(o: Vector3, d: Vector3, right: bool, _shift: bool = false) -> bool:
	var foe := foe_at(o, d)
	if foe == null or (by_member[foe]["ai"] as KCombatAI).out:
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
	for m_v: Variant in bodies:
		(m_v as Node3D).call("step", dt)
	var heads: Array = []
	for f_v: Variant in fighters:
		heads.append((f_v as Dictionary)["ai"])
	var was := fighting
	fighting = not standing("party").is_empty() and not standing("foe").is_empty()
	for f_v2: Variant in fighters:
		var f: Dictionary = f_v2
		var ai := f["ai"] as KCombatAI
		var m := f["member"] as Node3D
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
		elif ai3.out and float(f3["down_t"]) > 0.0 and (f3["brain"] as KCombatBrain).state != KCombatBrain.State.DOWNED:
			_pin_down(f3)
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
	if f.is_empty():
		return
	if (f["ai"] as KCombatAI).out:
		_pin_down(f)                              # (a blow that was already on him when he fell: he stays down)
		return
	# one who stood aside and is struck turns on the striker's side
	var by_f: Dictionary = by_brain.get(ex.get("attacker"), {})
	if str(f["side"]) == "neutral" and not by_f.is_empty() and str(by_f["side"]) != "neutral":
		var turn_to := "hostile" if str(by_f["side"]) == "party" else "ally"
		set_stance(f["member"] as Node3D, turn_to)
		(f["ai"] as KCombatAI).attack(by_f["ai"] as KCombatAI)
	if (f["stats"] as KCombatStats).is_incapacitated():
		var limb := ""
		if report.get("limb_report") is Dictionary:
			limb = str((report["limb_report"] as Dictionary).get("limb", ""))
		_down(f, by_brain.get(ex.get("attacker"), {}), limb)


## one who is out and has been put on his feet by something (a stagger from a blow that had already landed, which ends in
## the guard) is laid down again as he fell: the end of his fall, not the fall again
func _pin_down(f: Dictionary) -> void:
	var br := f["brain"] as KCombatBrain
	if br.state == KCombatBrain.State.DOWNED and br.state_duration > 1e8:
		return
	br._disable_all_hitboxes()
	br.active_attack_link = {}
	br.enter_downed("knock_down", "ual_get_up", 1e9, 0.65)
	var fig := (f["member"] as Node3D).get("fig") as KCharFigure
	if fig != null and fig._clip != "" and fig.player.has_animation(fig._clip):
		fig.looping = fig._clip
		fig.player.seek(fig.player.get_animation(fig._clip).length, true)


## a fighter is out of it: it falls and lies, and what was aimed at it is called off
func _down(f: Dictionary, by: Dictionary, zone: String) -> void:
	var ai := f["ai"] as KCombatAI
	var br := f["brain"] as KCombatBrain
	var m := f["member"] as Node3D
	ai.out = true
	f["down_t"] = FALL_S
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
		elif ex["defender"] == br:
			ex["done"] = true                    # (one that has landed has no more to do to him: its later hits would stand him up)
		elif ex["attacker"] == br and not bool(ex["contacted"]):
			ex["done"] = true
	br._disable_all_hitboxes()
	br.active_attack_link = {}
	if br.state == KCombatBrain.State.DOWNED and br._downed_phase == 0:
		br.state_duration = 1e9                   # (already falling: it stays where the fall leaves it)
	else:
		# (standing, or on its way back up from a knock-down: down it goes)
		br.enter_downed("knock_down", "ual_get_up", 1e9, 0.65)
	# (the fall is where it rests: a clip played once goes back to the figure's standing clip when it ends, and the
	# fallen stood up again, frozen in their guard)
	var fig := m.get("fig") as KCharFigure
	if fig != null and fig._clip != "":
		fig.looping = fig._clip
	director.release_all_slots_for(br)
	var by_m: Node3D = by.get("member") if not by.is_empty() else null
	fighter_down.emit(m, by_m, zone)
	if by_m != null:
		said.emit("%s is down: %s%s" % [str(m.get("who")), str(by_m.get("who")), ("  ·  " + zone.replace("_", " ")) if zone != "" else ""])
	else:
		said.emit("%s is down" % str(m.get("who")))
