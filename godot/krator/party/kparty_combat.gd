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
##
## A fight nobody can walk out of (an arena's: thunderdome_arena.gd) has a `fence` round it.

const Member := preload("res://krator/party/kparty_member.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KItems := preload("res://krator/items/kitems.gd")
const Lab := preload("res://character_lab.gd")      # its combat clips: the grounded knock-down, the spear's guard and thrusts

const FALL_S := 1.7              # seconds a fall is played at least before the body is left as it lies ...
const FALL_MAX_S := 5.0          # ... and at most: it is left once it has come to rest (KCharFigure.is_falling)
# how one put out of the fight goes down: the grounded knock-down, or CMU's falls (clip pack cmu-moves). (KayKit's deaths end propped on the elbows, the head 0.55 m up: not these)
const DEATH_CLIPS := ["knock_down", "cmu_fall_face_cut", "cmu_rug_pull_fall_cut"]
const STEP_IN := 0.9             # how much farther than a strike's own reach a blow by hand may start: she steps in
const SHOULDER_M := 0.78         # two of a side nearer than this (and what a beast's body takes) are eased apart
const EASE_MPS := 1.6            # ... no faster than this
const TOUCH_M := 0.4             # ... a beast and whoever stands against it (half a person's depth, twice): no nearer than this
const SHOVE_MPS := 6.0           # ... shoved out of its body as fast as this
const LEVEL_M := 2.0             # ... by one on their own level: one on a roof or a bridge over it is not in its way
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
var fx: KCombatFx = null
var hazards: KHazardSet = null     # the place's hazards (core/hazard's port): what the fighters stand in, mines, what blasts leave
var exposures: Dictionary = {}     # member -> KHazardExposure
var ruins: Array = []              # KRuin: buildings that stand (floors, ramps), give way and come down
var solids: KTownSolids = null     # the town's houses, walls and furniture (krator/combat/ktown_solids.gd): no one walks through them
const FALL_M := 1.2                # a drop deeper than this under the feet is a fall (a ragdoll), not a step down
var known: Dictionary = {"party": {}, "foe": {}}     # side -> {record id: true}: the hazards each side has seen or felt
var ragdolls: Dictionary = {}      # member -> KRagdoll: thrown loose, tumbling until it comes to rest
const RAGDOLL_MPS := 3.0           # a knock-down harder than this (m/s at the chest) sends the body sprawling loose
const CLOTH_S := 1.5               # and what one who stays down wears falls for this long yet
var _clock := 0.0

## what each mine load does to bodies besides its doses (KHazard.MINES): hp at the core, of which kind, thrown how hard
const BLASTS := {
	"frag": {"damage": 40.0, "type": "blast", "knock": 7.0},           # (overpressure: plate stops a third of it)
	"incendiary": {"damage": 30.0, "type": "fire", "knock": 8.0},
	"cryo": {"damage": 8.0, "type": "cold", "knock": 3.0},
	"emp": {"damage": 0.0, "type": "shock", "knock": 0.0},
	"stun": {"damage": 4.0, "type": "shock", "knock": 2.5},
	"gas": {"damage": 0.0, "type": "toxic", "knock": 0.0},
	"toxic": {"damage": 0.0, "type": "toxic", "knock": 0.5},
	"gravity": {"damage": 12.0, "type": "blunt", "knock": -6.0},     # (an implosion: it drags bodies in)
	"explosive": {"damage": 40.0, "type": "blast", "knock": 7.0},
	"freeze": {"damage": 8.0, "type": "cold", "knock": 3.0},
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
	add_child(director)
	director.exchange_contact.connect(_on_contact)
	director.knocked_down.connect(_on_knocked)
	director.unaware = _unaware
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
	# what the hazards leave lies on the party's ground (a footprint on a slope, not a flat disc the ground cuts)
	if not hz.ground_fn.is_valid():
		hz.ground_fn = func(p: Vector3) -> float:
			if party == null or not is_instance_valid(party) or not party.is_inside_tree():
				return p.y
			var g: Variant = party.get("ground_y")
			if not (g is Callable) or not (g as Callable).is_valid():
				return p.y
			var l := party.to_local(p)
			return party.to_global(Vector3(l.x, float((g as Callable).call(l.x, l.z)), l.z)).y
	# the party's own orders go round what it knows too (its path_fn first, then round the known hazards on each leg)
	if party != null and not party.has_meta("hazard_routes"):
		party.set_meta("hazard_routes", true)
		var base: Callable = party.get("path_fn")
		party.set("path_fn", func(from: Vector3, to: Vector3) -> Array:
			var pts: Array = base.call(from, to) if base.is_valid() else []
			if pts.is_empty():
				pts = [to]
			return _round_known(from, pts, "party"))


## the town the fight is fought in: its solids (KTownSolids, from its records) bar every way and every step. The nav bakes
## them, a straight leg goes round them, and each fighter's step and each frame's end keeps it out of them
func use_solids(s: KTownSolids) -> void:
	solids = s
	for m_v: Variant in by_member.keys():
		_give_solids(m_v as Node3D)


func _give_solids(m: Node3D) -> void:
	if m != null and is_instance_valid(m) and "solids" in m:
		m.set("solids", solids)


## every fighter still standing put out of any solid it was pushed into (eased apart, knocked back, stood there by a host)
func _keep_out() -> void:
	if solids == null:
		return
	for f_v: Variant in fighters:
		var f: Dictionary = f_v
		if f.has("aboard") or f.has("mount_of") or f.has("crew"):
			continue
		var m := f["member"] as Node3D
		if not is_instance_valid(m) or bool(m.get("slaved")) or ragdolls.has(m):
			continue
		var p := m.position
		var q := solids.push_out(p, KTownSolids.BODY_R)
		if q != p:
			m.position = Vector3(q.x, p.y, q.z)


## a ruin the fight stands in: its floors bear the fighters, its weak pieces give way, blasts wear it down, its debris crushes
func add_ruin(r: KRuin) -> void:
	ruins.append(r)
	r.crushed.connect(_on_crushed)
	r.piece_fell.connect(func(pc: Dictionary) -> void:
		if fx != null:
			# a KRuin's piece is its box (x0..z1); a KDestructible's chunk is where it came to rest (c)
			var at: Vector3 = pc["c"] if pc.has("c") else Vector3((float(pc["x0"]) + float(pc["x1"])) * 0.5, 0.3, (float(pc["z0"]) + float(pc["z1"])) * 0.5)
			fx.dust(r.to_global(at), 2.5))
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


## a side's navigation mesh (KNav), baked over the fight (every fighter, every ruin, the ends asked for, padded) and baked
## again when what the side knows, the taboos or the ruins' standing pieces change, at most once a NAV_REBAKE_S
var navs: Dictionary = {}          # side -> KNav
var cultures: Dictionary = {"party": "", "foe": ""}   # side -> the culture or faction its taboos read ("" none)
const NAV_REBAKE_S := 1.0
var NAV_ASYNC := DisplayServer.get_name() != "headless"
const NAV_PAD := 20.0


func _nav_path(side: String, a: Vector3, b: Vector3) -> Array:
	var lo := Vector2(minf(a.x, b.x), minf(a.z, b.z))
	var hi := Vector2(maxf(a.x, b.x), maxf(a.z, b.z))
	for f_v: Variant in fighters:
		var p: Vector3 = ((f_v as Dictionary)["member"] as Node3D).position
		lo = lo.min(Vector2(p.x, p.z))
		hi = hi.max(Vector2(p.x, p.z))
	var standing := 0
	var lying := 0
	for r_v: Variant in ruins:
		var r := r_v as KRuin
		var rp := r.global_position if r.is_inside_tree() else r.position
		var ext := maxf(r.w, r.d) * 0.5 + 6.0
		lo = lo.min(Vector2(rp.x - ext, rp.z - ext))
		hi = hi.max(Vector2(rp.x + ext, rp.z + ext))
		# (its walls too: a kit building's broken wall is a new doorway, krator/destruct; a KRuin's walls never change)
		standing += r.pieces.filter(func(q): return String(q["state"]) == "intact").size() + (0 if r.down else 1000) + r.walls.size() * 7
		# (and what has fallen and lies in the way: a KDestructible's nav_rev, one more at each landing)
		var rev_v: Variant = r.get("nav_rev")
		if rev_v != null:
			lying += int(rev_v)
	lo -= Vector2(NAV_PAD, NAV_PAD)
	hi += Vector2(NAV_PAD, NAV_PAD)
	lo = (lo / 10.0).floor() * 10.0
	hi = (hi / 10.0).ceil() * 10.0
	var rect := Rect2(lo, hi - lo)
	var kn: Dictionary = known.get(side, {})
	# (only what changes a way counts: a known record to avoid or that is hard going; a luck field or a heat's dose does not)
	var nav_known := 0
	for id: Variant in kn:
		var rec: Dictionary = hazards.by_id.get(id, {})
		if not rec.is_empty():
			var n := KHazard.nav(rec)
			if bool(n["avoid"]) or float(n["travel"]) > 1.0 or float(n["enter"]) > 0.0:
				nav_known += 1
	var key := "%d|%d|%d|%d|%d|%s" % [nav_known, hazards.taboos.size(), standing, lying, solids.rev if solids != null else -1, str(rect)]
	var nav: KNav = navs.get(side)
	if nav == null:
		nav = KNav.new()
		navs[side] = nav
	if nav.key != key and not nav.baking and (_clock - nav.baked_at >= NAV_REBAKE_S or nav.polys.is_empty() or not nav.rect.encloses(rect)):
		var g: Variant = party.get("ground_y") if party != null else Callable()
		# (in the game the server bakes it on a worker and the last mesh answers meanwhile; headless, here and now: a
		# test steps the fight inside one frame, and the first bake must answer at once)
		nav.bake(hazards, ruins, g if g is Callable else Callable(), rect, kn, cultures.get(side, ""), NAV_ASYNC and not nav.polys.is_empty(), solids)
		nav.key = key
		nav.baked_at = _clock
	return nav.path(a, b)


## a walk's legs, each taken round what `side` knows
func _round_known(from: Vector3, pts: Array, side: String) -> Array:
	var barred := hazards != null and not hazards.taboos.is_empty() and String(cultures.get(side, "")) != ""
	if hazards == null or ((known.get(side, {}) as Dictionary).is_empty() and ruins.is_empty() and not barred and solids == null):
		return pts
	if solids != null:
		# (a goal in a house or a wall: the nearest place outside it)
		var outside: Array = []
		for p_v0: Variant in pts:
			outside.append(solids.push_out(p_v0 as Vector3, KTownSolids.PLAN_PAD + 0.05))
		pts = outside
	# the side's navigation mesh first: the ground, the ruins' floors and stairs, round what it knows and its taboos
	var via_nav: Array = []
	var a0 := from
	for p_v: Variant in pts:
		var leg := _nav_path(side, a0, p_v as Vector3)
		if leg.is_empty():
			via_nav = []
			break
		via_nav.append_array(leg)
		a0 = p_v
	if not via_nav.is_empty():
		return via_nav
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
	return _clear_legs(from, out) if solids != null else out


## the straight legs of a way (no nav to answer) checked against the town's solids: a leg that would cross one goes round
## its corners; one nothing joins stops short of the solid
func _clear_legs(from: Vector3, pts: Array) -> Array:
	var out: Array = []
	var a := from
	for p_v: Variant in pts:
		var b := p_v as Vector3
		var way := solids.route(a, b)
		if way.is_empty():
			var t := solids.segment_hit(a, b, KTownSolids.PLAN_PAD)
			if t > 0.0:
				out.append(a.lerp(b, maxf(0.0, t - 0.05)))
			break
		out.append_array(way)
		a = way.back()
	return out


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
	# (a member may carry its own: meta "combat_stats" its skills, "powers" [[arm id, load], ...] it is armed with,
	# "manual_arms" its arms fire only by the player's hand, "all_moves" every style's strikes are its: the test wizard)
	if stats.is_empty() and m.has_meta("combat_stats"):
		stats = m.get_meta("combat_stats")
	# its skills: `stats` given ({martial_arts, melee_atk, melee_def, dodge, toughness, strength, dexterity} and `armour`), or its preset's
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
	st.ranged = float(sd.get("ranged", 55.0)) * skill
	st.medicine = float(sd.get("medicine", 25.0)) * skill
	st.mechanics = float(sd.get("mechanics", 25.0)) * skill
	st.athletics = float(m.get("athletics")) if m.get("athletics") != null else float(sd.get("athletics", 50.0))
	st.stealth = float(m.get("stealth")) if m.get("stealth") != null else float(sd.get("stealth", 50.0)) * skill
	st.sneaking = m.get("sneaking") == true
	st.leadership = float(sd.get("leadership", 35.0)) * skill
	if sd.has("armour"):
		st.clad(sd["armour"])                      # (what it wears, as a beast's hide is given: [cut, pierce, blunt])
	st.morale = float(m.get_meta("morale", 70.0))
	st.limb_damaged.connect(func(_l: String, _hp: float, _mx: float, dmg: float): KCombatMorale.shift(st, -dmg * KCombatMorale.HURT_K))
	var band := String(m.get_meta("band", "")) if m.has_meta("band") else _side_band(side)
	var style := style_of(fig)
	st.armor_weight_kg = 3.5 if style == "martial_arts" else 9.0
	st.recalculate_derived(true)
	br.set_stance(KCombatBrain.Stance.BALANCED)
	br.idle_clip = "spear_guard_low" if Lab.clean_hold_is_two_handed_spear(fig) else String(links.style_idles.get(style, "unarmed_guard"))
	br.drive_figure = false
	if m.has_meta("status"):
		apply_status(st, m.get_meta("status") as Array)
	# one that grows (meta "progress": krator/kprogress.gd, a game's character) keeps what the fight teaches it
	if m.has_meta("progress"):
		var prog: RefCounted = m.get_meta("progress")
		st.xp_gained.connect(func(sk: String, pts: float, _v: float) -> void:
			prog.call("add", sk, pts)
			prog.call("apply", m))
	director.register_fighter(br)
	var ai := KCombatAI.new().setup(br, m, side, style, str(m.get("who")))
	ai.route = func(from: Vector3, to: Vector3) -> Array: return _round_known(from, [to], side)
	ai.light_fn = func(p: Vector3) -> float: return hazards.light_at(p) if hazards != null else 1.0
	var f := {"member": m, "brain": br, "stats": st, "ai": ai, "side": side, "down_t": 0.0, "band": band}
	fighters.append(f)
	_fence_in(f)
	by_member[m] = f
	by_brain[br] = f
	m.set("pose_by", Callable(self, "_pose"))
	_give_solids(m)
	# EMP reaches a prosthetic; a machine whole
	st.status.prosthetics = 0
	for limb: String in KCombatStats.LIMBS:
		if String(st.limbs[limb].get("prosthetic_id", "")) != "":
			st.status.prosthetics += 1
	st.status.is_machine = st.species in ["skeleton", "aidol"]
	if fx != null:
		fx.track(m, fig, st)
	f["manual_arms"] = bool(m.get_meta("manual_arms", false))
	f["all_moves"] = bool(m.get_meta("all_moves", false))
	for pw: Variant in m.get_meta("powers", []):
		var pa: Array = pw if pw is Array else [pw]
		arm(m, String(pa[0]), String(pa[1]) if pa.size() > 1 else "")
	# (its plate as it came to the fight: what a repair brings back)
	var a0 := {}
	for z: String in KCombatStats.LIMBS:
		a0[z] = {"armor_cut": st.limbs[z]["armor_cut"], "armor_blunt": st.limbs[z]["armor_blunt"], "armor_pierce": st.limbs[z]["armor_pierce"]}
	f["armor0"] = a0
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


# ---------------------------------------------------------------------------
# arms: guns, grenades, the Ancients' artifacts (krator/combat/kcombat_arms.gd)
# ---------------------------------------------------------------------------

var armed: Dictionary = {}          # member -> [{id, ammo, ready_t}] what it carries besides its blows
var _grenades: Array = []           # [{at, t, load, by, mine?, side?}] in the air (a launched mine lands armed)
var _reels: Array = []              # [{f, from, to, t0, dur}] a grappling claw reeling a body in
signal fired(shooter: Node3D, target: Node3D, id: String, hit: bool, damage: float)
var last_chain := 0                 # how many an arc caster's last bolt struck


## give a fighter a weapon or an artifact (KCombatArms.ARMS: rifle, pistol, grenade, laser, heat_ray, freeze_ray,
## teleporter, shield), with its rounds (ball, ap; a grenade's load). A shield is taken on at once
func arm(m: Node3D, id: String, ammo: String = "") -> void:
	var row: Dictionary = KCombatArms.ARMS.get(id, {})
	if row.is_empty():
		push_error("kparty_combat.arm: no arm %s" % id)
		return
	if not armed.has(m):
		armed[m] = []
	(armed[m] as Array).append({"id": id, "ammo": ammo if ammo != "" else String(row.get("default", "")), "ready_t": 0.0})
	if String(row["kind"]) == "shield":
		var f: Dictionary = by_member.get(m, {})
		if not f.is_empty():
			var st := f["stats"] as KCombatStats
			st.shield_max = float(row["max"])
			st.shield = st.shield_max
			st.shield_regen = float(row["regen"])
			st.shield_delay = float(row["delay"])
			if fx != null:
				fx.shield(m, st, row["colour"])


func _step_arms(dt: float) -> void:
	_step_thrown()
	# grenades come down where they were thrown
	for i in range(_grenades.size() - 1, -1, -1):
		var g: Dictionary = _grenades[i]
		if _clock >= float(g["t"]):
			_grenades.remove_at(i)
			if bool(g.get("mine", false)):
				# a launched mine: it lands armed at the mark's feet; its own side knows where
				var gat: Vector3 = g["at"]
				gat.y = stand_y(gat.x, gat.z, gat.y + 0.5, null)
				var mrec := hazards.lay_mine(String(g["load"]), gat, {"arm": float(g.get("arm", 0.4)), "r": float(g.get("r", 1.1)), "id": "launched-%d" % int(_clock * 100.0 + i)})
				(KHazard.of(mrec)["mine"] as Dictionary)["owner"] = String(g.get("side", ""))
				if known.has(String(g.get("side", ""))):
					(known[String(g["side"])] as Dictionary)[String(mrec["id"])] = true
				if fx != null:
					fx.spark(gat + Vector3(0.0, 0.1, 0.0), Color(1.0, 0.6, 0.2))
			else:
				explode_load(String(g["load"]), g["at"])
	# bodies on a grappling claw's line, reeled in
	for i in range(_reels.size() - 1, -1, -1):
		var rl: Dictionary = _reels[i]
		var rf: Dictionary = rl["f"]
		var rm := rf["member"] as Node3D
		if not is_instance_valid(rm):
			_reels.remove_at(i)
			continue
		var u := clampf((_clock - float(rl["t0"])) / float(rl["dur"]), 0.0, 1.0)
		var e := u * u * (3.0 - 2.0 * u)
		# (to blade's reach of where the one holding the line stands now, on the side the body came from)
		var to3: Vector3 = rl["to"]
		var an := rl.get("anchor") as Node3D
		if is_instance_valid(an):
			var mark := rl["mark"] as Node3D
			var body := KCombatAI.girth_toward(mark, (rm if mark == an else an).call("feet"))
			to3 = (an.call("feet") as Vector3) + (rl["dir"] as Vector3) * (float(rl["reach"]) + body)
		var p: Vector3 = (rl["from"] as Vector3).lerp(to3, e)
		rm.position = Vector3(p.x, rm.position.y, p.z)
		rm.call("stop")
		if u >= 1.0:
			_reels.remove_at(i)
	for m_v: Variant in armed.keys():
		var m := m_v as Node3D
		var f: Dictionary = by_member.get(m, {})
		if f.is_empty() or (f["ai"] as KCombatAI).out:
			continue
		var br := f["brain"] as KCombatBrain
		if not (br.state in [KCombatBrain.State.IDLE, KCombatBrain.State.APPROACH]) or (f["stats"] as KCombatStats).status.cannot_act():
			continue
		# (one whose arms wait for the player's hand: the ability bar fires them, fire_arm)
		if bool(f.get("manual_arms", false)):
			continue
		var tf := target_of(f)
		if tf.is_empty():
			continue
		var tm := tf["member"] as Node3D
		var a: Vector3 = (m.call("feet") as Vector3) + Vector3(0.0, 1.4, 0.0)
		var b: Vector3 = (tm.call("feet") as Vector3) + Vector3(0.0, 1.2, 0.0)
		var dist := (tf["ai"] as KCombatAI).off_from(a)
		# (a blink first, when it is far; then whatever else is ready, in the order it was given)
		var order: Array = (armed[m] as Array).duplicate()
		order.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return String(KCombatArms.ARMS[x["id"]]["kind"]) == "blink" and String(KCombatArms.ARMS[y["id"]]["kind"]) != "blink")
		for w_v: Variant in order:
			var w: Dictionary = w_v
			var row: Dictionary = KCombatArms.ARMS[w["id"]]
			if _clock < float(w["ready_t"]) or String(row["kind"]) == "shield":
				continue
			# (a gun or a ray fires point blank too; a grenade wants room, a teleporter distance)
			if dist > float(row.get("range", 0.0)) or dist < float(row.get("min", 0.0)):
				continue
			w["ready_t"] = _clock + float(row["cool"])
			_use(f, tf, w, row, a, b, dist)
			break


func _use(f: Dictionary, tf: Dictionary, w: Dictionary, row: Dictionary, a: Vector3, b: Vector3, dist: float) -> void:
	var m := f["member"] as Node3D
	var tm := tf["member"] as Node3D
	var st := f["stats"] as KCombatStats
	var ts := tf["stats"] as KCombatStats
	# it turns to its mark
	var to := b - a
	m.set("yaw", atan2(to.x, to.z))
	ts.set_meta("k_threat_from", a + Vector3(0.0, 1.2, 0.0))   # where a shield ripples from (KCombatFx.shield)
	match String(row["kind"]):
		"gun":
			var R := KCombatArms.round_of(String(w["id"]), String(w["ammo"]))
			var aim := float(hazards.aim(a, b)["k"]) if hazards != null and not hazards.fields.is_empty() else 1.0
			var p := KCombatArms.hit_chance(st, ts, dist, float(row["range"]), aim)
			var hit := KCombatArms.roll(str(m.get("who")), _clock, 1) < p
			var zone := String(KCombatArms.ZONES[int(KCombatArms.roll(str(m.get("who")), _clock, 2) * KCombatArms.ZONES.size()) % KCombatArms.ZONES.size()])
			var dmg := 0.0
			var end := b
			if hit:
				var rep := ts.apply_limb_damage(zone, float(R["dmg"]), String(R["type"]), true, float(R["pen"]))
				dmg = float(rep.get("damage", 0.0))
				(tf["brain"] as KCombatBrain).enter_stagger("hit_body", 0.25)
			else:
				end = b + Vector3(sin(_clock * 7.3), 0.3 * cos(_clock * 5.1), cos(_clock * 7.3)) * 1.6 + to.normalized() * 6.0
			if fx != null:
				fx.muzzle(a + to.normalized() * 0.55, end - a, KCombatFx.muzzle_family(String(w["id"])))
				fx.tracer(a, end, row["colour"])
				if hit:
					fx.spark(b, Color(1.0, 0.8, 0.4) if float(R["pen"]) < 0.5 else Color(1.0, 0.95, 0.85))
			if audio != null:
				audio.play_cue("gun_shot", a)
			fired.emit(m, tm, String(w["id"]), hit, dmg)
			if hit and ts.is_incapacitated():
				_down(tf, f, zone)
		"throw":
			# lobbed where the target stands; it goes off a flight later (it may have moved)
			_grenades.append({"at": tm.call("feet") as Vector3, "t": _clock + float(row["flight"]), "load": String(w["ammo"]), "by": m})
			if fx != null:
				fx.lob(a, tm.call("feet") as Vector3, float(row["flight"]))
			fired.emit(m, tm, String(w["id"]), true, 0.0)
		"beam":
			var dmg2 := 0.0
			if float(row["dmg"]) > 0.0:
				var rep2 := ts.apply_limb_damage("chest", float(row["dmg"]), String(row["type"]), true, float(row.get("pen", 0.0)))
				dmg2 = float(rep2.get("damage", 0.0))
			for e: Variant in (row.get("status", {}) as Dictionary):
				ts.status.apply(String(e), float(row["status"][e]))
			if fx != null:
				fx.beam(a, b, row["colour"], float(row["width"]), float(row["dur"]))
			fired.emit(m, tm, String(w["id"]), true, dmg2)
			if ts.is_incapacitated():
				_down(tf, f, "chest")
		"deploy":
			# a mine where its mark is coming, short of it on the line between them; its own side knows it
			if int(w.get("left", row.get("count", 3))) <= 0:
				return
			w["left"] = int(w.get("left", row.get("count", 3))) - 1
			var tp: Vector3 = tm.call("feet")
			var mp: Vector3 = m.call("feet")
			var spot := (tp + (mp - tp).normalized() * KCombatAI.girth_toward(tm, mp)).lerp(mp, 0.35)
			spot.y = stand_y(spot.x, spot.z, tp.y + 0.5, null)
			var rec := hazards.lay_mine(String(w["ammo"]), spot, {"arm": 1.0, "id": "%s-mine-%d" % [str(m.get("who")), int(w["left"])]})
			(KHazard.of(rec)["mine"] as Dictionary)["owner"] = String(f["side"])
			# (laid by a stealthy hand it is hidden the better: past 0.9, only an elite eye finds it; KHazardSet.notice)
			KHazard.of(rec)["tell"] = {"subtle": mine_subtle(f["stats"] as KCombatStats), "sign": "the ground disturbed"}
			(known.get(String(f["side"]), {}) as Dictionary)[String(rec["id"])] = true
			if fx != null:
				fx.spark(spot + Vector3(0.0, 0.1, 0.0), Color(0.9, 0.6, 0.2))
			said.emit("%s sets a %s mine" % [str(m.get("who")), String(w["ammo"])])
			fired.emit(m, tm, String(w["id"]), true, 0.0)
		"launch":
			# an armed mine lobbed to land at its mark's feet
			if int(w.get("left", row.get("count", 4))) <= 0:
				return
			w["left"] = int(w.get("left", row.get("count", 4))) - 1
			var land2: Vector3 = tm.call("feet")
			# (a mark on the move is led by its own pace: the mine lands where it will be as it arms, never on the thrower's
			# own ground)
			var tv: Vector3 = tf.get("vel", Vector3.ZERO)
			if tv.length() > 0.3:
				var lead := tv.length() * (float(row["flight"]) + float(row["arm"]) + 0.1)
				var me2: Vector3 = m.call("feet")
				var dv := tv.normalized()
				var ahead := land2 + dv * lead
				if Vector2(ahead.x - me2.x, ahead.z - me2.z).length() < 3.0:
					# (coming straight at the thrower: as far along as leaves 3 m)
					var to_me := Vector2(me2.x - land2.x, me2.z - land2.z).length()
					lead = clampf(to_me - 3.0, 0.0, lead)
					ahead = land2 + dv * lead
				land2 = ahead
			_grenades.append({"at": land2, "t": _clock + float(row["flight"]), "load": String(w["ammo"]), "by": m, "mine": true,
				"arm": float(row["arm"]), "side": String(f["side"])})
			if fx != null:
				fx.lob(a, land2, float(row["flight"]))
			if audio != null:
				audio.play_cue("gun_shot", a)
			fired.emit(m, tm, String(w["id"]), true, 0.0)
		"chain":
			# lightning: the mark, then the nearest foe of its side not yet struck within `jump` m of the last, weaker each jump
			var struck: Array = [tf]
			var pts: Array = [a, b]
			var dmg3 := float(row["dmg"])
			var total := 0.0
			var cur := tf
			for j in int(row["jumps"]) + 1:
				var cs := cur["stats"] as KCombatStats
				var rep3 := cs.apply_limb_damage("chest", dmg3, String(row["type"]), true, float(row.get("pen", 0.0)))
				total += float(rep3.get("damage", 0.0))
				for e2: Variant in (row.get("status", {}) as Dictionary):
					cs.status.apply(String(e2), float(row["status"][e2]))
				if cs.status.is_machine:
					cs.status.apply("emp", 0.25)                     # (a machine takes the jolt in its works)
				(cur["brain"] as KCombatBrain).enter_stagger("hit_body", 0.35)
				if cs.is_incapacitated():
					_down(cur, f, "chest")
				if j == int(row["jumps"]):
					break
				var cp: Vector3 = (cur["member"] as Node3D).call("feet")
				var nxt: Dictionary = {}
				var nd := float(row["jump"])
				for o_v: Variant in fighters:
					var o: Dictionary = o_v
					if String(o["side"]) == String(f["side"]) or (o["ai"] as KCombatAI).out or struck.has(o):
						continue
					var dd := ((o["member"] as Node3D).call("feet") as Vector3).distance_to(cp)
					if dd < nd:
						nd = dd
						nxt = o
				if nxt.is_empty():
					break
				struck.append(nxt)
				pts.append(((nxt["member"] as Node3D).call("feet") as Vector3) + Vector3(0.0, 1.2, 0.0))
				dmg3 *= float(row["falloff"])
				cur = nxt
			if fx != null:
				fx.bolt(pts, row["colour"])
			if audio != null:
				audio.play_cue("energy_burst_boom", b)
			fired.emit(m, tm, String(w["id"]), true, total)
			last_chain = struck.size()
		"grapple":
			# the claw bites and reels: its mark to blade's reach, or its thrower to a mark too heavy to move (of a beast's
			# body, as it is turned: _step_arms)
			var rep4 := ts.apply_limb_damage("chest", float(row["dmg"]), String(row["type"]), true)
			var heavy := bool(tf.get("mech", false)) and not bool(f.get("mech", false))
			var mover: Dictionary = f if heavy else tf
			var anchor: Vector3 = (tm.call("feet") as Vector3) if heavy else (m.call("feet") as Vector3)
			var from2: Vector3 = (mover["member"] as Node3D).call("feet")
			var dirv := Vector3(from2.x - anchor.x, 0.0, from2.z - anchor.z).normalized()
			var to2 := anchor + dirv * float(row["reach"])
			_reels.append({"f": mover, "from": from2, "to": to2, "t0": _clock + 0.12, "dur": float(row["reel"]),
				"anchor": tm if heavy else m, "mark": tm, "dir": dirv, "reach": float(row["reach"]) + KCombatAI.girth_of(m)})
			(mover["brain"] as KCombatBrain).enter_stagger("hit_body", float(row["reel"]) + 0.3)
			if fx != null:
				fx.cable(a, b, float(row["reel"]) + 0.15, row["colour"], m, tm)
			fired.emit(m, tm, String(w["id"]), true, float(rep4.get("damage", 0.0)))
			if ts.is_incapacitated():
				_down(tf, f, "chest")
		"blink":
			# out of the air beside its mark, on the side it stood on (outside a beast's body)
			var side := (Vector3(a.x - b.x, 0.0, a.z - b.z)).normalized()
			var land: Vector3 = (tm.call("feet") as Vector3) + side * (1.4 + KCombatAI.girth_of(m) + KCombatAI.girth_toward(tm, a))
			if fx != null:
				fx.blink(m.call("feet") as Vector3, row["colour"])
				fx.blink(land, row["colour"])
			m.call("stop")
			m.position = Vector3(land.x, m.position.y, land.z)
			f["y"] = land.y
			if KFxSwitch.on("dissolve"):
				# it forms out of the air where it lands, behind an edge of the arm's colour (KDissolve)
				var body: Variant = m.get("fig")
				KDissolve.into(body if body is Node3D else m, 0.45, {"color": row["colour"], "energy": 3.0, "noise": 0.5})
			fired.emit(m, tm, String(w["id"]), true, 0.0)


# ---------------------------------------------------------------------------
# ambushes: a Stalker buried in the ground, a `hunter` hazard (core/hazard's KHAZ.PREDATOR.stalkerSand: kind hunter, its
# fauna the stalker); spotting it takes an elite eye (tell.subtle AMBUSH_SUBTLE: only a perception of 75 or more), and a
# side that has spotted it walks round it. Unspotted, it rises on whoever walks into its ground and joins the fight
# ---------------------------------------------------------------------------

var ambushes: Array = []            # [{body: KMechBody, rec, side, risen}]
const AMBUSH_SUBTLE := 0.92


# ---------------------------------------------------------------------------
# the player's hand on a fighter: what the ability bar does (krator/party/ability_bar.gd; the list is
# krator/combat/kcombat_abilities.gd). Each returns {ok, why}: why is what the HUD says
# ---------------------------------------------------------------------------

var _held_fires: Array = []         # [{m, id}] arms fired while the clock is stopped: they go when it runs


## how far a place is from a fighter, to its near side (a long beast's nose is well before its middle)
func _off(o: Dictionary, p: Vector3) -> float:
	var m := o["member"] as Node3D
	return (m.call("feet") as Vector3).distance_to(p) - KCombatAI.girth_toward(m, p)


## the foe a fighter's arms and chosen strikes go at: its own target, or the nearest enemy standing. {} if none
func target_of(f: Dictionary) -> Dictionary:
	var tgt_ai: KCombatAI = (f["ai"] as KCombatAI).target
	if tgt_ai != null and not tgt_ai.out:
		var tf: Dictionary = by_brain.get(tgt_ai.brain, {})
		if not tf.is_empty():
			return tf
	var best: Dictionary = {}
	var bd := INF
	var p: Vector3 = (f["member"] as Node3D).call("feet")
	for o_v: Variant in fighters:
		var o: Dictionary = o_v
		if String(o["side"]) == String(f["side"]) or (o["ai"] as KCombatAI).out:
			continue
		var dd := _off(o, p)
		if dd < bd:
			bd = dd
			best = o
	return best


## a party member made ready for the bar: enlisted on the party's side if it was not yet
func ready_member(m: Node3D) -> Dictionary:
	if m == null:
		return {}
	return by_member[m] if by_member.has(m) else enlist(m, "party")


func _armed_entry(m: Node3D, id: String) -> Dictionary:
	for w_v: Variant in armed.get(m, []):
		if String((w_v as Dictionary)["id"]) == id:
			return w_v
	return {}


## how ready an arm is again, 0 just fired .. 1 ready
func arm_ready_k(m: Node3D, id: String) -> float:
	var w := _armed_entry(m, id)
	if w.is_empty():
		return 0.0
	var cool := float(KCombatArms.ARMS[id].get("cool", 1.0))
	return clampf(1.0 - (float(w["ready_t"]) - _clock) / maxf(cool, 0.01), 0.0, 1.0)


## the next load of an arm that takes several (a grenade's, a mine's): it is what it fires from now on
func cycle_ammo(m: Node3D, id: String) -> String:
	var w := _armed_entry(m, id)
	var row: Dictionary = KCombatArms.ARMS.get(id, {})
	if w.is_empty() or not row.has("ammo"):
		return ""
	var keys: Array = (row["ammo"] as Dictionary).keys()
	w["ammo"] = keys[(keys.find(String(w["ammo"])) + 1) % keys.size()]
	return String(w["ammo"])


## fire one of a member's arms now, at its target (the clock stopped, it goes when the clock runs)
func fire_arm(m: Node3D, id: String) -> Dictionary:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty() or (f["ai"] as KCombatAI).out:
		return {"ok": false, "why": ""}
	var w := _armed_entry(m, id)
	if w.is_empty():
		return {"ok": false, "why": "Not carried"}
	var row: Dictionary = KCombatArms.ARMS[id]
	var label := String(row.get("label", id))
	if String(row["kind"]) == "shield":
		var sst := f["stats"] as KCombatStats
		return {"ok": true, "why": "Shield %d of %d: it is always up" % [int(sst.shield), int(sst.shield_max)]}
	if director.tactical_paused:
		_held_fires.append({"m": m, "id": id})
		return {"ok": true, "why": "%s: when the clock runs" % label.capitalize()}
	if _clock < float(w["ready_t"]):
		return {"ok": false, "why": "%s ready in %.1f s" % [label.capitalize(), float(w["ready_t"]) - _clock]}
	if row.has("count") and int(w.get("left", row["count"])) <= 0:
		return {"ok": false, "why": "No %s left" % label}
	var st := f["stats"] as KCombatStats
	if st.status.cannot_act():
		return {"ok": false, "why": "In no state to"}
	var tf := target_of(f)
	if tf.is_empty():
		return {"ok": false, "why": "No foe to aim at (H brings raiders)"}
	var tm := tf["member"] as Node3D
	var a: Vector3 = (m.call("feet") as Vector3) + Vector3(0.0, 1.4, 0.0)
	var b: Vector3 = (tm.call("feet") as Vector3) + Vector3(0.0, 1.2, 0.0)
	var dist := (tf["ai"] as KCombatAI).off_from(a)
	if dist > float(row.get("range", 0.0)):
		return {"ok": false, "why": "Out of range: %.0f m, the %s reaches %.0f" % [dist, label, float(row.get("range", 0.0))]}
	if dist < float(row.get("min", 0.0)):
		return {"ok": false, "why": "Too close for the %s (%.0f m; it wants %.0f)" % [label, dist, float(row["min"])]}
	w["ready_t"] = _clock + float(row["cool"])
	var yaw := atan2(b.x - a.x, b.z - a.z)
	m.set("yaw", yaw)
	m.rotation = Vector3(0.0, yaw, 0.0)
	_use(f, tf, w, row, a, b, dist)
	return {"ok": true, "why": label.capitalize() + ((" · " + String(w["ammo"])) if String(w.get("ammo", "")) != "" else "")}


## throw a chosen strike at the member's target: at once if it is in reach, else it closes and throws that one
func use_move(m: Node3D, attack: String) -> Dictionary:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty() or (f["ai"] as KCombatAI).out:
		return {"ok": false, "why": ""}
	var link := links.get_link(attack)
	var label := String(link.get("label", link.get("short", attack)))
	var tf := target_of(f)
	if tf.is_empty():
		return {"ok": false, "why": "No foe to strike (H brings raiders)"}
	var ai := f["ai"] as KCombatAI
	var br := f["brain"] as KCombatBrain
	var tm := tf["member"] as Node3D
	var a: Vector3 = m.call("feet")
	var b: Vector3 = tm.call("feet")
	var gap := (tf["ai"] as KCombatAI).off_from(a) - KCombatAI.girth_of(m)
	if gap <= float(link.get("dist_m", 1.1)) + STEP_IN and br.state in [KCombatBrain.State.IDLE, KCombatBrain.State.APPROACH]:
		var yaw := atan2(b.x - a.x, b.z - a.z)
		m.set("yaw", yaw)
		m.rotation = Vector3(0.0, yaw, 0.0)
		var act := {"type": "attack", "attack": attack, "target": tf["brain"]}
		if ai.prefer_zone != "":
			act["zone"] = ai.prefer_zone
		br.queue_action(act)
		if br.state == KCombatBrain.State.WINDUP:
			ai.attacks += 1
			ai.last_attack = attack
			return {"ok": true, "why": label}
		if director.tactical_paused:
			return {"ok": true, "why": "%s: when the clock runs" % label}
		if br.state == KCombatBrain.State.APPROACH:
			br._set_state(KCombatBrain.State.IDLE, 0.0)
	if ai.manual:
		return {"ok": false, "why": "Out of reach"}
	# (it closes on its target and this is the strike it throws when it gets there)
	ai.attack(tf["ai"])
	ai.target = tf["ai"]
	ai._next = link
	return {"ok": true, "why": "%s: closing in" % label}


# ---------------------------------------------------------------------------
# uses: what a character does by hand besides its blows and arms (krator/combat/kcombat_uses.gd): tend, splint, repair,
# throw, a gene shot, a cyber mod. Done by the ability bar; each enlists the member if it is not yet in a fight
# ---------------------------------------------------------------------------

var _tool_ready: Dictionary = {}    # member -> {use id: the clock when it can be done again}
var _thrown: Array = []             # [{by, to, t, use, hit, zone}] stones and knives in the air
var _preview: Dictionary = {}       # member -> {key, moves}: the strikes the bar shows before it is in a fight


func tool_ready_k(m: Node3D, id: String) -> float:
	var row: Dictionary = KCombatUses.USES.get(id, {})
	var t := float((_tool_ready.get(m, {}) as Dictionary).get(id, -1e9))
	return clampf(1.0 - (t - _clock) / maxf(float(row.get("cool", 1.0)), 0.01), 0.0, 1.0)


## do a use by the bar. {ok, why}
func use_tool(m: Node3D, id: String) -> Dictionary:
	var row: Dictionary = KCombatUses.USES.get(id, {})
	if row.is_empty() or m == null:
		return {"ok": false, "why": ""}
	var label := String(row["label"])
	var f := ready_member(m)
	if f.is_empty() or (f["ai"] as KCombatAI).out:
		return {"ok": false, "why": "In no state to"}
	var st := f["stats"] as KCombatStats
	if not KCombatUses.open_to(m, st).any(func(u: Dictionary) -> bool: return String(u["id"]) == id):
		return {"ok": false, "why": "%s: nothing to do it with" % label}
	if director.tactical_paused:
		_held_fires.append({"m": m, "tool": id})
		return {"ok": true, "why": "%s: when the clock runs" % label}
	var ready_t := float((_tool_ready.get(m, {}) as Dictionary).get(id, -1e9))
	if _clock < ready_t:
		return {"ok": false, "why": "%s again in %.1f s" % [label, ready_t - _clock]}
	if st.status.cannot_act():
		return {"ok": false, "why": "In no state to"}
	# how well: its skill at it, 0.45 at none to 1.0 at the top
	var skill := st.get_skill(String(row["skill"])) if row.has("skill") else 50.0
	var q := 0.45 + clampf(skill, 0.0, 100.0) / 180.0
	var r: Dictionary = {}
	match String(row["do"]):
		"tend":
			r = _do_tend(f, row, q)
		"revive":
			r = _do_revive(f, row, q)
		"splint":
			r = _do_splint(f, row, q)
		"repair":
			r = _do_repair(f, row, q)
		"throw":
			r = _do_throw(f, id, row)
		"dose":
			r = _do_dose(f, row)
		"purge":
			r = _do_purge(f, row)
		"sneak":
			r = _do_sneak(f)
		"rally":
			r = _do_rally(f, q)
		"eat":
			r = _do_provision(f, "food", "eat")
		"drink":
			r = _do_provision(f, "drink", "drink")
	if bool(r.get("ok", false)):
		# the use's moment drawn on whoever it was done to (krator/fx/status_fx.gd ABILITY; KFxSwitch "ability_fx")
		if KFxSwitch.on("ability_fx"):
			var on_v: Variant = r.get("fx_on", m)
			KStatusFx.ability(self, "use:" + id, on_v if on_v is Node3D else m)
		if not _tool_ready.has(m):
			_tool_ready[m] = {}
		(_tool_ready[m] as Dictionary)[id] = _clock + float(row.get("cool", 1.0))
	return r


## stealth: moving quietly, or openly again. Sneaking it goes at 60%, cannot run, and its stealth counts in full
func _do_sneak(f: Dictionary) -> Dictionary:
	var m := f["member"] as Node3D
	var on: bool = m.get("sneaking") != true
	m.set("sneaking", on)
	(f["stats"] as KCombatStats).sneaking = on
	return {"ok": true, "why": "%s %s" % [_who(f), "moves quietly" if on else "walks openly again"]}


## leadership: every comrade within reach takes heart; one running stands again
func _do_rally(f: Dictionary, q: float) -> Dictionary:
	var st := f["stats"] as KCombatStats
	if st.routed:
		return {"ok": false, "why": "%s is running, not rallying" % _who(f)}
	var p: Vector3 = (f["member"] as Node3D).call("feet")
	var lift := KCombatMorale.rally_lift(q)
	var n := 0
	for o_v: Variant in fighters:
		var o: Dictionary = o_v
		if o == f or String(o["side"]) != String(f["side"]) or (o["ai"] as KCombatAI).out or (o["stats"] as KCombatStats).fearless:
			continue
		if ((o["member"] as Node3D).call("feet") as Vector3).distance_to(p) > KCombatMorale.LEAD_M:
			continue
		var ost := o["stats"] as KCombatStats
		KCombatMorale.shift(ost, lift)
		if ost.routed and ost.morale > KCombatMorale.BREAKING * 0.75:
			KCombatMorale.recover(ost, ost.morale)
		n += 1
	KCombatMorale.shift(st, lift * 0.5)
	st.grant_combat_xp("leadership", 2.0 + float(n), 50.0)
	return {"ok": true, "rallied": n, "why": ("%s rallies %d" % [_who(f), n]) if n > 0 else ("%s steadies alone" % _who(f))}


## the sim's needs: it eats or drinks what it carries (KCombatUses.provision), the meter down by what it was
func _do_provision(f: Dictionary, kind: String, need: String) -> Dictionary:
	var m := f["member"] as Node3D
	var st := f["stats"] as KCombatStats
	var pv := KCombatUses.provision(m, kind)
	if pv.is_empty():
		return {"ok": false, "why": "%s has nothing to %s" % [_who(f), "eat" if kind == "food" else "drink"]}
	var was := KCombatNeeds.meter(st, need)
	if bool(pv["skin"]):
		m.set_meta("skin_draughts", int(m.get_meta("skin_draughts", KCombatUses.SKIN_DRAUGHTS)) - 1)
	else:
		(m.get("inv") as RefCounted).call("remove", String(pv["id"]), 1)
	KCombatNeeds.fill(st, need, float(pv["fill"]))
	var what := "from the waterskin" if bool(pv["skin"]) else KItems.label(String(pv["id"])).to_lower()
	return {"ok": true, "why": "%s %s %s (%s %d → %d)" % [_who(f), "eats" if kind == "food" else "drinks", what,
		String(KCombatNeeds.LABEL[need]).to_lower(), int(was), int(KCombatNeeds.meter(st, need))]}


## how hidden a mine laid by one this stealthy is (KHazard tell.subtle): 0.55 at none, 0.95 at the top
static func mine_subtle(st: KCombatStats) -> float:
	return clampf(0.55 + clampf(st.stealth, 0.0, 100.0) * 0.004, 0.55, 0.95)


## the director's question: did the defender never see this blow coming? Only of a foe it has not noticed (KCombatAI
## notices: its stealth, the dark, from behind), and not of one it is fighting. The blow gives the striker away
func _unaware(atk: KCombatBrain, def: KCombatBrain) -> bool:
	var fa: Dictionary = by_brain.get(atk, {})
	var fd: Dictionary = by_brain.get(def, {})
	if fa.is_empty() or fd.is_empty():
		return false
	var aai := fa["ai"] as KCombatAI
	var dai := fd["ai"] as KCombatAI
	if dai.out or dai.aware.has(aai) or dai.target == aai:
		return false
	var d := dai.off_from(aai.pos())
	var unseen := d > dai.notice_m(aai)
	dai.aware[aai] = true
	if unseen:
		said.emit("%s strikes unseen" % _who(fa))
		KCombatMorale.shift(fd["stats"] as KCombatStats, -10.0)       # (out of nowhere)
	return unseen


## the one on its side within reach (itself too) that needs it most; {} when nobody does
func _near(f: Dictionary, reach: float, need: Callable) -> Dictionary:
	var best := {}
	var bn := 0.0
	var p: Vector3 = (f["member"] as Node3D).call("feet")
	for o_v: Variant in fighters:
		var o: Dictionary = o_v
		if String(o["side"]) != String(f["side"]) or (o["ai"] as KCombatAI).out:
			continue
		if _off(o, p) > reach:
			continue
		var n := float(need.call(o))
		if n > bn:
			bn = n
			best = o
	return best


func _who(f: Dictionary) -> String:
	return str((f["member"] as Node3D).get("who"))


func _face_to(f: Dictionary, o: Dictionary) -> void:
	if o == f:
		return
	var a: Vector3 = (f["member"] as Node3D).call("feet")
	var b: Vector3 = (o["member"] as Node3D).call("feet")
	var yaw := atan2(b.x - a.x, b.z - a.z)
	(f["member"] as Node3D).set("yaw", yaw)


func _do_revive(f: Dictionary, row: Dictionary, q: float) -> Dictionary:
	var p: Vector3 = (f["member"] as Node3D).call("feet")
	var best := {}
	var bk := INF
	for o_v: Variant in fighters:
		var o: Dictionary = o_v
		if String(o["side"]) != String(f["side"]) or String(o.get("ko", "")) == "" or o == f:
			continue
		if _off(o, p) > float(row["reach"]):
			continue
		# (the dying first, then the one with the least blood)
		var k := (st_blood_k(o) - (1.0 if String(o["ko"]) == "dying" and not bool(o.get("stable", false)) else 0.0))
		if k < bk:
			bk = k
			best = o
	if best.is_empty():
		return {"ok": false, "why": "Nobody near is down and still breathing"}
	var used := KCombatUses.spend(f["member"], row["needs"]["item"])
	if used == "medkit":
		q = minf(1.0, q + 0.25)
	var ts := best["stats"] as KCombatStats
	for z: String in KCombatStats.LIMBS:
		ts.limbs[z]["bleed_rate"] = 0.0
	ts.blood_pool = minf(ts.max_blood_pool, ts.blood_pool + 25.0 * q + (15.0 if used == "medkit" else 0.0))
	ts.pain *= 1.0 - 0.6 * q
	best["stable"] = true
	best["ko"] = "unconscious"
	best["ko_t"] = maxf(float(best.get("ko_t", 0.0)), KO_MIN_S - 1.0)        # (smelling salts: it comes to soon, if it can)
	_face_to(f, best)
	if fx != null:
		fx.spark((best["member"] as Node3D).call("feet") + Vector3(0.0, 0.4, 0.0), Color(0.5, 1.0, 0.6))
	(f["stats"] as KCombatStats).grant_combat_xp("medicine", 3.0, 50.0)   # (medicine by use: a life held teaches most)
	return {"ok": true, "why": "%s stabilises %s%s" % [_who(f), _who(best), "" if ts.can_wake() else " (still out: too little blood or too much pain)"]}


func st_blood_k(o: Dictionary) -> float:
	var st := o["stats"] as KCombatStats
	return st.blood_pool / maxf(st.max_blood_pool, 1.0)


func _do_tend(f: Dictionary, row: Dictionary, q: float) -> Dictionary:
	var o := _near(f, float(row["reach"]), func(x: Dictionary) -> float: return KCombatUses.wound_need(x["stats"]))
	if o.is_empty():
		return {"ok": false, "why": "Nobody near needs tending"}
	var used := KCombatUses.spend(f["member"], row["needs"]["item"])
	if used == "medkit":
		q = minf(1.0, q + 0.25)
	var ts := o["stats"] as KCombatStats
	var worst := ""
	var wk := 2.0
	for z: String in KCombatStats.LIMBS:
		var l: Dictionary = ts.limbs[z]
		if bool(l.get("severed", false)):
			continue
		l["bleed_rate"] = 0.0 if q >= 0.9 else float(l["bleed_rate"]) * (1.0 - q)
		var k := float(l["hp"]) / maxf(float(l["max_hp"]), 1.0)
		if k < wk:
			wk = k
			worst = z
	if worst != "":
		var wl: Dictionary = ts.limbs[worst]
		wl["hp"] = minf(float(wl["max_hp"]), float(wl["hp"]) + float(wl["max_hp"]) * 0.25 * q)
	ts.blood_pool = minf(ts.max_blood_pool, ts.blood_pool + 12.0 * q)
	# its wounds dressed: one, or more as the tender knows more; a medkit cleans them too
	var dressed := KCombatWounds.treat(ts, 1 + int(q * 2.0), 0.35 if used == "medkit" else 0.0)
	ts.pain = maxf(KCombatWounds.pain_floor(ts), ts.pain - 10.0 * q)
	_face_to(f, o)
	if fx != null:
		fx.spark((o["member"] as Node3D).call("feet") + Vector3(0.0, 1.0, 0.0), Color(0.5, 1.0, 0.6))
	# medicine is learnt by use, not at the gym (the owner, 2026-12-13): each wound dressed teaches a little more
	(f["stats"] as KCombatStats).grant_combat_xp("medicine", 1.5 + float(dressed.size()), 40.0)
	return {"ok": true, "dressed": dressed.size(), "fx_on": o["member"], "why": "%s tends %s (%s, %d%% well%s)" % [_who(f), "their own wounds" if o == f else _who(o), str(KCombatUses.SUPPLIES[used]["n"]).to_lower(), int(q * 100.0),
		(", %d wound%s dressed" % [dressed.size(), "" if dressed.size() == 1 else "s"]) if not dressed.is_empty() else ""]}


func _do_splint(f: Dictionary, row: Dictionary, q: float) -> Dictionary:
	var crippled := func(x: Dictionary) -> float:
		var n := 0.0
		for z: String in KCombatStats.LIMBS:
			var l: Dictionary = (x["stats"] as KCombatStats).limbs[z]
			if bool(l.get("crippled", false)) and not bool(l.get("severed", false)):
				n += 1.0
		for w_v: Variant in (x["stats"] as KCombatStats).wounds:
			if String(w_v["kind"]) == "fracture" and not bool(w_v["treated"]) and not bool((x["stats"] as KCombatStats).limbs[w_v["limb"]].get("crippled", false)):
				n += 1.0
		return n
	var o := _near(f, float(row["reach"]), crippled)
	if o.is_empty():
		return {"ok": false, "why": "No crippled limb near to splint"}
	KCombatUses.spend(f["member"], row["needs"]["item"])
	var ts := o["stats"] as KCombatStats
	for z: String in KCombatStats.LIMBS:
		var l: Dictionary = ts.limbs[z]
		var broke := KCombatWounds.set_fracture(ts, z)
		if (broke or bool(l.get("crippled", false))) and not bool(l.get("severed", false)):
			l["crippled"] = false
			l["hp"] = maxf(float(l["hp"]), float(l["max_hp"]) * (0.3 + 0.3 * q))
			_face_to(f, o)
			(f["stats"] as KCombatStats).grant_combat_xp("medicine", 2.0, 40.0)   # (medicine by use)
			return {"ok": true, "why": "%s splints %s %s" % [_who(f), "their own" if o == f else _who(o) + "'s", z.replace("_", " ")]}
	return {"ok": false, "why": ""}


func _do_repair(f: Dictionary, row: Dictionary, q: float) -> Dictionary:
	var o := _near(f, float(row["reach"]), func(x: Dictionary) -> float: return KCombatUses.repair_need(x["stats"], x.get("armor0", {})))
	if o.is_empty():
		return {"ok": false, "why": "Nothing near wants mending"}
	KCombatUses.spend(f["member"], row["needs"]["item"])
	var ts := o["stats"] as KCombatStats
	var a0: Dictionary = o.get("armor0", {})
	for z: String in KCombatStats.LIMBS:
		var l: Dictionary = ts.limbs[z]
		var za: Dictionary = a0.get(z, {})
		for key: String in ["armor_cut", "armor_blunt", "armor_pierce"]:
			var lost := float(za.get(key, 0.0)) - float(l.get(key, 0.0))
			if lost > 0.0:
				l[key] = float(l[key]) + lost * q
		if String(l.get("prosthetic_id", "")) != "" or ts.status.is_machine:
			l["hp"] = minf(float(l["max_hp"]), float(l["hp"]) + float(l["max_hp"]) * 0.4 * q)
			l["crippled"] = false
	if ts.shield_max > 0.0:
		ts.shield += (ts.shield_max - ts.shield) * q
	ts.status.clear("emp")
	ts.status.clear("corroding")
	_face_to(f, o)
	if fx != null:
		fx.spark((o["member"] as Node3D).call("feet") + Vector3(0.0, 1.0, 0.0), Color(1.0, 0.85, 0.4))
	return {"ok": true, "why": "%s mends %s (%d%% well)" % [_who(f), "their own kit" if o == f else _who(o), int(q * 100.0)]}


func _do_throw(f: Dictionary, id: String, row: Dictionary) -> Dictionary:
	var tf := target_of(f)
	if tf.is_empty():
		return {"ok": false, "why": "No foe to throw at (H brings raiders)"}
	var m := f["member"] as Node3D
	var a: Vector3 = (m.call("feet") as Vector3) + Vector3(0.0, 1.5, 0.0)
	var b: Vector3 = ((tf["member"] as Node3D).call("feet") as Vector3) + Vector3(0.0, 1.2, 0.0)
	var dist := (tf["ai"] as KCombatAI).off_from(a)
	if dist > float(row["range"]):
		return {"ok": false, "why": "Out of a throw: %.0f m, it reaches %.0f" % [dist, float(row["range"])]}
	if row.has("spend"):
		KCombatUses.spend(m, [row["spend"]])
	var p := KCombatArms.hit_chance(f["stats"], tf["stats"], dist, float(row["range"]))
	var hit := KCombatArms.roll(_who(f), _clock, 7) < p
	var zone := String(KCombatArms.ZONES[int(KCombatArms.roll(_who(f), _clock, 8) * KCombatArms.ZONES.size()) % KCombatArms.ZONES.size()])
	m.set("yaw", atan2(b.x - a.x, b.z - a.z))
	if fx != null:
		fx.lob(a, b if hit else b + (b - a).normalized() * 3.0, float(row["flight"]))
	_thrown.append({"by": f, "to": tf, "t": _clock + float(row["flight"]), "use": id, "hit": hit, "zone": zone})
	return {"ok": true, "why": "%s · %d%% to hit" % [String(row["label"]), int(p * 100.0)]}


func _step_thrown() -> void:
	for i in range(_thrown.size() - 1, -1, -1):
		var t: Dictionary = _thrown[i]
		if _clock < float(t["t"]):
			continue
		_thrown.remove_at(i)
		var row: Dictionary = KCombatUses.USES[String(t["use"])]
		var tf: Dictionary = t["to"]
		var f: Dictionary = t["by"]
		var dmg := 0.0
		if bool(t["hit"]) and not (tf["ai"] as KCombatAI).out:
			var ts := tf["stats"] as KCombatStats
			var rep := ts.apply_limb_damage(String(t["zone"]), float(row["dmg"]), String(row["type"]), true)
			dmg = float(rep.get("damage", 0.0))
			ts.apply_block_poise(float(row.get("poise", 0.0)))
			(tf["brain"] as KCombatBrain).enter_stagger("hit_body", 0.2)
			if fx != null:
				fx.spark(((tf["member"] as Node3D).call("feet") as Vector3) + Vector3(0.0, 1.2, 0.0), Color(0.9, 0.85, 0.7))
			if ts.is_incapacitated():
				_down(tf, f, String(t["zone"]))
		fired.emit(f["member"], tf["member"], String(t["use"]), bool(t["hit"]), dmg)


func _do_dose(f: Dictionary, row: Dictionary) -> Dictionary:
	var needs: Dictionary = row["needs"]
	if needs.has("item"):
		KCombatUses.spend(f["member"], needs["item"])
	var st := f["stats"] as KCombatStats
	var on := PackedStringArray()
	for e: Variant in (row.get("status", {}) as Dictionary):
		st.status.apply(String(e), float(row["status"][e]))
		on.append(String(e))
	if fx != null:
		var col: Color = KCombatStatus.DEFS[on[0]]["colour"] if not on.is_empty() else Color.WHITE
		fx.spark(((f["member"] as Node3D).call("feet") as Vector3) + Vector3(0.0, 1.3, 0.0), col)
	return {"ok": true, "why": "%s: %s" % [String(row["label"]), ", ".join(on)]}


func _do_purge(f: Dictionary, row: Dictionary) -> Dictionary:
	var st := f["stats"] as KCombatStats
	var any := false
	for e: Variant in row.get("clears", []):
		if st.status.has(String(e)):
			any = true
		st.status.clear(String(e))
	for e2: Variant in (row.get("cuts", {}) as Dictionary):
		var lv := st.status.level(String(e2))
		if lv > 0.0:
			any = true
			var nl := maxf(0.0, lv - float(row["cuts"][e2]))
			if nl <= 0.0:
				st.status.clear(String(e2))
			else:
				st.status.levels[String(e2)] = nl
	if not any:
		return {"ok": false, "why": "Nothing in the body to purge"}
	KCombatUses.spend(f["member"], row["needs"]["item"])
	return {"ok": true, "why": "%s: purged" % String(row["label"])}


## the strikes the bar shows for one not yet in a fight: as enlist would give it (its style at its skill, or every style
## for one with all_moves), from the clips its figure has
func preview_moves(m: Node3D) -> Array:
	var fig := m.get("fig") as KCharFigure
	if fig == null:
		return []
	var style := style_of(fig)
	var all := bool(m.get_meta("all_moves", false))
	var key := "%s/%s/%d" % [style, str(all), fig.get_instance_id()]
	var c: Dictionary = _preview.get(m, {})
	if String(c.get("key", "")) == key:
		return c["moves"]
	var sd: Dictionary = m.get_meta("combat_stats") if m.has_meta("combat_stats") else (PlayerAvatar.build_combat_spec_from_preset(m.get("preset") as Dictionary).get("stats", {}) as Dictionary)
	var sk := float(sd.get("martial_arts" if style == "martial_arts" else "melee_atk", 60.0))
	Lab._install_combat_clips_on(fig)
	var can := func(l: Dictionary) -> bool:
		if bool(l.get("grapple", false)) or bool(l.get("ranged", false)):
			return false
		var want := String(l.get("clip", l.get("attack", "")))
		var clip := KCombatLinks.resolve_clip(fig, want)
		return fig.player != null and fig.player.has_animation(clip) and (clip == want or not (clip in ["idle", "combat_idle"]))
	var out: Array = []
	for s_name: Variant in (KCombatAbilities.ALL_STYLES if all else [style]):
		for l: Dictionary in links.links_for_style(String(s_name), 100.0 if all else sk):
			if can.call(l):
				out.append(l)
	if out.is_empty():
		for l2: Dictionary in links.links_for_style("martial_arts", maxf(sk, 5.0)):
			if can.call(l2):
				out.append(l2)
	_preview[m] = {"key": key, "moves": out}
	return out


## a guard by the bar: "parry" and "dodge" timed against the blow coming, "block" the guarding stance on or off
func use_guard(m: Node3D, kind: String) -> Dictionary:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty() or (f["ai"] as KCombatAI).out:
		return {"ok": false, "why": ""}
	var br := f["brain"] as KCombatBrain
	if kind == "block":
		var on := br.stance != KCombatBrain.Stance.GUARD
		br.set_stance(KCombatBrain.Stance.GUARD if on else KCombatBrain.Stance.BALANCED)   # (a stance is taken at once, mid blow or not)
		return {"ok": true, "why": "On guard: blocks more, strikes less" if on else "Guard down"}
	var ok := defend(m, kind)
	return {"ok": ok, "why": kind.capitalize() if ok else "No %s now" % kind}


func guarding(m: Node3D) -> bool:
	var f: Dictionary = by_member.get(m, {})
	return not f.is_empty() and (f["brain"] as KCombatBrain).stance == KCombatBrain.Stance.GUARD


## the lower-left status window's fight half for a member (krator/selection_status.gd, Skywatch's citizen shape and more):
## its skills, health, blood, poise, focus, shield; each limb with its plate and what is wrong with it; what is on it now;
## its weapon, stance, guard, armour, arms and loads, and what it is doing in the fight. {} if it is not in one
const STATE_WORDS := {0: "ready", 1: "closing", 2: "winding up", 3: "striking", 4: "recovering", 5: "staggered", 6: "down"}

func status_of(m: Node3D) -> Dictionary:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty():
		return {}
	var st := f["stats"] as KCombatStats
	var br := f["brain"] as KCombatBrain
	var ai := f["ai"] as KCombatAI
	var hp := 0.0
	var hp_max := 0.0
	var limb_rows: Array = []
	for lp: Array in [["head", "Head"], ["chest", "Chest"], ["stomach", "Stomach"], ["left_arm", "L.Arm"], ["right_arm", "R.Arm"], ["left_leg", "L.Leg"], ["right_leg", "R.Leg"]]:
		var ld: Dictionary = st.limbs.get(lp[0], {})
		var cur := float(ld.get("hp", 0.0))
		var mx := maxf(1.0, float(ld.get("max_hp", 100.0)))
		hp += maxf(0.0, cur)
		hp_max += mx
		var notes := PackedStringArray()
		if bool(ld.get("severed", false)):
			notes.append("severed")
		elif bool(ld.get("crippled", false)):
			notes.append("crippled")
		if float(ld.get("bleed_rate", 0.0)) > 0.01:
			notes.append("bleeding")
		for w_v: Variant in st.wounds:
			if String(w_v["limb"]) == lp[0] and String(w_v["kind"]) == "fracture":
				notes.append("splinted" if bool(w_v["treated"]) else "fractured")
				break
		if String(ld.get("prosthetic_id", "")) != "":
			notes.append("prosthetic")
		var plate := maxf(float(ld.get("armor_cut", 0.0)), maxf(float(ld.get("armor_pierce", 0.0)), float(ld.get("armor_blunt", 0.0))))
		limb_rows.append({"key": lp[0], "label": lp[1], "cur": cur, "max": mx, "note": ", ".join(notes),
			"tip": "%s: %d of %d · armour cut %d%% pierce %d%% blunt %d%%%s" % [lp[1], int(cur), int(mx), int(float(ld.get("armor_cut", 0.0)) * 100.0),
				int(float(ld.get("armor_pierce", 0.0)) * 100.0), int(float(ld.get("armor_blunt", 0.0)) * 100.0), (" · bleeding %.1f/s" % float(ld["bleed_rate"])) if float(ld.get("bleed_rate", 0.0)) > 0.01 else ""]})
		if plate >= 0.4 and notes.is_empty():
			limb_rows[-1]["note"] = "plated"
	var bars: Array = [
		{"label": "Health", "cur": roundf(hp / 7.0), "max": roundf(hp_max / 7.0), "color": Color(0.26, 0.78, 0.42)},
		{"label": "Blood", "cur": st.blood_pool, "max": st.max_blood_pool, "color": Color(0.84, 0.22, 0.24)},
		{"label": "Poise", "cur": st.poise, "max": st.max_poise, "color": Color(0.90, 0.72, 0.26)},
		{"label": "Focus", "cur": st.focus, "max": st.max_focus, "color": Color(0.32, 0.72, 0.92)},
		{"label": "Stamina", "cur": st.stamina, "max": st.max_stamina, "color": Color(0.55, 0.86, 0.36)},
		{"label": "Pain", "cur": st.pain_felt(), "max": KCombatStats.KO_PAIN, "color": Color(0.86, 0.42, 0.62)},
	]
	if not st.fearless:
		bars.append({"label": "Morale", "cur": st.morale, "max": 100.0, "color": Color(0.62, 0.52, 0.92)})
	if st.shield_max > 0.0:
		bars.append({"label": "Shield", "cur": st.shield, "max": st.shield_max, "color": Color(0.45, 0.80, 1.0)})
	var effects: Array = []
	for e: String in st.status.levels:
		var lv := st.status.level(e)
		if lv <= 0.005:
			continue
		var d: Dictionary = KCombatStatus.DEFS.get(e, {})
		effects.append({"label": e.capitalize(), "level": minf(lv, 1.0), "color": d.get("colour", Color(0.8, 0.4, 0.3)),
			"harmful": e != "phased", "tip": _effect_tip(e, d)})
	if st.status.paralysed_s > 0.0:
		effects.append({"label": "Paralysed %.1f s" % st.status.paralysed_s, "harmful": true})
	if st.sneaking:
		effects.append({"label": "Sneaking", "harmful": false, "color": Color(0.55, 0.6, 0.75),
			"tip": "Moving quietly: 60%% of its pace, no running; a foe notices it within %.1f m by day (from the front)" % (KCombatAI.AGGRO_M * pow(1.0 - st.hidden_k(), 1.5))})
	if br.stance == KCombatBrain.Stance.GUARD:
		effects.append({"label": "On guard", "harmful": false, "tip": "The guarding stance: more blows blocked, fewer thrown"})
	if st.status.is_machine:
		effects.append({"label": "Machine", "harmful": false, "tip": "No blood; an EMP stops it"})
	# its wind and its wits
	if st.spent():
		effects.append({"label": "Spent", "harmful": true, "color": Color(0.55, 0.86, 0.36), "tip": "No wind left: slow and weak, it cannot dodge. It comes back after a breath"})
	elif st.winded():
		effects.append({"label": "Winded", "harmful": true, "color": Color(0.55, 0.86, 0.36), "tip": "Under 30%% of its wind: %d%% slower and weaker" % int((1.0 - st.fatigue_mult()) * 100.0)})
	# its wounds, worst first (KCombatWounds)
	var ws: Array = st.wounds.duplicate()
	ws.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["size"]) + float(a["infected"]) + (0.0 if bool(a["treated"]) else 1.0) > float(b["size"]) + float(b["infected"]) + (0.0 if bool(b["treated"]) else 1.0))
	for w_v: Variant in ws:
		var wd := KCombatWounds.describe(st, w_v)
		effects.append({"label": wd["label"], "harmful": wd["harmful"], "color": wd["color"], "tip": wd["tip"], "wound": true})
	var wits := consciousness(m)
	if wits in ["knocked out", "dying", "stable", "dead"]:
		var wtip := {"knocked out": "Out cold: it comes to when the pain is under %d and its blood over %d%%" % [int(KCombatStats.WAKE_PAIN), int(KCombatStats.KO_BLOOD * 100.0)],
			"dying": "Bleeding out: Revive (bandages or a medkit) stabilises it", "stable": "Stabilised: it comes to once the pain eases and the blood is enough",
			"dead": "Gone"}
		var wlabel := wits.capitalize()
		if wits == "dying":
			wlabel = "Dying · %d s" % int(bleed_out_s(f))
		effects.append({"label": wlabel, "harmful": wits != "stable", "color": Color(0.9, 0.25, 0.25) if wits in ["dying", "dead"] else Color(0.75, 0.7, 0.9), "tip": String(wtip[wits])})
	# what it is doing in the fight
	var tf := target_of(f)
	var doing := String(STATE_WORDS.get(int(br.state), "ready"))
	if ai.out:
		doing = consciousness(m)
	elif not tf.is_empty():
		doing += " · at %s, %.1f m" % [str((tf["member"] as Node3D).get("who")), _off(tf, m.call("feet"))]
	if ai.prefer_zone != "":
		doing += " · going for the %s" % String(ZONE_WORDS.get(ai.prefer_zone, ai.prefer_zone))
	var dets: Array = []
	dets.append(["Fight", doing])
	var style := ai.style.replace("_", " ")
	if bool(f.get("all_moves", false)):
		style += " (and every other style)"
	dets.append(["Style", "%s · %d strikes known" % [style, KCombatAbilities.of(self, m).filter(func(a): return a["kind"] == "move").size()]])
	var stance_w := {KCombatBrain.Stance.AGGRESSIVE: "aggressive", KCombatBrain.Stance.BALANCED: "balanced", KCombatBrain.Stance.GUARD: "on guard"}
	dets.append(["Stance", String(stance_w.get(br.stance, "balanced"))])
	var ch := st.limbs.get("chest", {}) as Dictionary
	dets.append(["Armour", "cut %d%% · pierce %d%% · blunt %d%% (chest) · %.1f kg" % [int(float(ch.get("armor_cut", 0.0)) * 100.0), int(float(ch.get("armor_pierce", 0.0)) * 100.0),
		int(float(ch.get("armor_blunt", 0.0)) * 100.0), st.armor_weight_kg]])
	var carried := PackedStringArray()
	for w_v: Variant in armed.get(m, []):
		var w: Dictionary = w_v
		var row: Dictionary = KCombatArms.ARMS.get(String(w["id"]), {})
		var bits := String(row.get("label", w["id"]))
		if String(w.get("ammo", "")) != "":
			bits += " (%s)" % String(w["ammo"])
		if row.has("count"):
			bits += " ×%d" % int(w.get("left", row["count"]))
		carried.append(bits)
	if not carried.is_empty():
		dets.append(["Arms", ", ".join(carried) + ("  ·  fired from the bar" if bool(f.get("manual_arms", false)) else "")])
	dets.append(["Skills", "melee %d/%d · martial %d · dodge %d · ranged %d · perception %d · leadership %d" % [int(st.melee_attack), int(st.melee_defense), int(st.martial_arts),
		int(st.dodge), int(st.ranged), int(st.perception), int(st.leadership)]])
	if not st.fearless:
		var ld := leader_of(String(f["side"]))
		var lead := lead_on(f)
		var odds := odds_on(f)
		dets.append(["Morale", "%s · settles at %d%s%s" % [KCombatMorale.label(st), int(KCombatMorale.rest(st, lead, odds)),
			(" · %s leads, near" % _who(ld)) if lead > 0.0 else ((" · %s leads" % _who(ld)) if not ld.is_empty() and ld != f else (" · leads the side" if ld == f else "")),
			(" · outnumbered by %d near" % odds) if odds > 0 else ""]])
	else:
		dets.append(["Morale", "fearless (a machine)"])
	if not st.status.is_machine:
		var hap := KCombatNeeds.happiness(st)
		dets.append(["Needs", "%s · mood %d (%s)%s" % [KCombatNeeds.describe(st), int(hap), KCombatNeeds.band(hap),
			(" · wind and focus at %d%%" % int(st.need_k * 100.0)) if st.need_k < 0.995 else ""]])
	dets.append(["Body", "toughness %d · strength %d · dexterity %d · athletics %d" % [int(st.toughness), int(st.strength), int(st.dexterity), int(st.athletics)]])
	dets.append(["Stealth", "%d · sneaking, seen within %.1f m by day (%.0f m walking openly)" % [int(st.stealth),
		KCombatAI.AGGRO_M * pow(1.0 - clampf(st.stealth / 100.0, 0.0, 0.95), 1.5), KCombatAI.AGGRO_M]])
	dets.append(["Crafts", "medicine %d · mechanics %d" % [int(st.medicine), int(st.mechanics)]])
	if not st.scars.is_empty():
		var sc := {}
		for s_v: Variant in st.scars:
			var key := "%s %s" % [String(s_v["limb"]).replace("_", " "), String(KCombatWounds.KINDS.get(String(s_v["kind"]), {}).get("label", s_v["kind"])).to_lower()]
			sc[key] = int(sc.get(key, 0)) + 1
		dets.append(["Scars", ", ".join(sc.keys().map(func(k): return k + ((" ×%d" % sc[k]) if int(sc[k]) > 1 else "")))])
	var uses := KCombatUses.open_to(f["member"], st).map(func(u: Dictionary) -> String:
		return String((u["row"] as Dictionary)["label"]) + ((" ×%d" % int(u["left"])) if int(u["left"]) > 0 else ""))
	if not uses.is_empty():
		dets.append(["Can", ", ".join(uses)])
	var known_n := (known.get(String(f["side"]), {}) as Dictionary).size()
	if known_n > 0:
		dets.append(["Knows", "%d hazards round here (the party paths round them)" % known_n])
	return {
		"combat_summary": "Atk %d · Def %d · Tgh %d · Per %d" % [int(st.melee_attack), int(st.melee_defense), int(st.toughness), int(st.perception)],
		"combat_bars": bars, "limbs": limb_rows, "effects": effects, "details": dets,
	}


func _effect_tip(e: String, d: Dictionary) -> String:
	var bits := PackedStringArray()
	if float(d.get("dmg", 0.0)) > 0.0:
		bits.append("%.0f %s harm a second at full" % [float(d["dmg"]), String(d.get("dmg_type", ""))])
	if float(d.get("slow", 0.0)) > 0.0:
		bits.append("%d%% slower" % int(float(d["slow"]) * 100.0))
	if bool(d.get("no_act", false)):
		bits.append("cannot act")
	if bool(d.get("rooted", false)):
		bits.append("cannot walk")
	if bool(d.get("immune", false)):
		bits.append("no physical harm reaches it, nor its blows anyone")
	if String(d.get("full", "")) == "paralysis":
		bits.append("full: paralysed")
	if float(d.get("heal", 0.0)) > 0.0:
		bits.append("%.0f hp a second back to every limb, bleeding stopped" % float(d["heal"]))
	if float(d.get("haste", 0.0)) > 0.0:
		bits.append("%d%% faster" % int(float(d["haste"]) * 100.0))
	if float(d.get("time", 1.0)) > 1.0:
		bits.append("its own clock runs %d%% fast" % int((float(d["time"]) - 1.0) * 100.0))
	if float(d.get("roll_own", 0.0)) < 0.0:
		bits.append("its blows land %d%% more often" % int(-float(d["roll_own"]) * 100.0))
	var nerve := {"shaken": "Morale under 40: it hangs back between blows, and they go astray a little",
		"breaking": "Morale under 20: it hesitates, its guard loose; it may run",
		"routed": "Running from the fight: it strikes at nothing until clear of its foes (a Rally may stand it again)"}
	if nerve.has(e):
		return String(nerve[e])
	if KCombatNeeds.TIPS.has(e):
		return String(KCombatNeeds.TIPS[e])
	return e.capitalize() + (": " + ", ".join(bits) if not bits.is_empty() else "")


func add_ambush(variant: String, at: Vector3, side: String = "foe") -> Dictionary:
	var stn := KCombatStalker.make(variant, director, links)
	var g: Variant = party.get("ground_y") if party != null else Callable()
	var body := KMechBody.new().take(stn, "Stalker %d" % (ambushes.size() + 1), g if g is Callable else Callable())
	(party if party != null else self).add_child(body)
	body.position = at
	body.yaw = float(ambushes.size()) * 1.3
	# (buried again: take() stands a machine up for a fight; an ambush lies under the sand until it is walked into)
	stn.phase = KCombatStalker.AmbushPhase.ACTIVE
	stn.enter_buried()
	body.slaved = true
	var rec := hazards.add(KHazard.record("ambush-%d" % (ambushes.size() + 1), at, {"kind": "hunter", "danger": 1.0,
		"shape": {"type": "cyl", "r": stn.ambush_radius_m, "h": 3.0}, "hunter": {"fauna": ["stalker"], "count": 1},
		"tell": {"subtle": AMBUSH_SUBTLE, "sign": "the sand moves where there is no wind"}}))
	var a := {"body": body, "rec": rec, "side": side, "risen": false, "burst_fx": false, "spotted": {}}
	ambushes.append(a)
	return a


func _step_ambushes(dt: float) -> void:
	for a_v: Variant in ambushes:
		var a: Dictionary = a_v
		var body := a["body"] as KMechBody
		if not is_instance_valid(body):
			continue
		var stn := body.mech
		# who has spotted it (KHazardSet.notice put its record in their side's known): said once, and shown to that side
		for sd: Variant in known:
			if String(sd) != String(a["side"]) and (known[sd] as Dictionary).has(String(a["rec"]["id"])) and not (a["spotted"] as Dictionary).has(sd):
				(a["spotted"] as Dictionary)[sd] = true
				said.emit("A Stalker buried ahead: the sand moves where there is no wind")
				if fx != null:
					fx.reveal(body.position, stn.ambush_radius_m)
		if bool(a["risen"]):
			continue
		# the nearest walker of another side: inside its ground, it rises
		var nearest := INF
		var npos := Vector3.ZERO
		for f_v: Variant in fighters:
			var f: Dictionary = f_v
			if String(f["side"]) == String(a["side"]) or (f["ai"] as KCombatAI).out:
				continue
			var p: Vector3 = (f["member"] as Node3D).call("feet")
			var d := Vector2(p.x - body.position.x, p.z - body.position.z).length()
			# (it feels footfalls: a stealthy one, sneaking, treads as if further off; 1/(1 - hidden)^1.5)
			var hid := (f["stats"] as KCombatStats).hidden_k() if (f["stats"] as KCombatStats).sneaking else 0.0
			if hid > 0.0:
				var k := 1.0 / maxf(0.05, pow(1.0 - hid, 1.5))
				d *= k
				p = body.position + Vector3(p.x - body.position.x, 0.0, p.z - body.position.z) * k
			if d < nearest:
				nearest = d
				npos = p
		if nearest < INF:
			stn.check_proximity_and_step(dt, npos)
		if stn.phase == KCombatStalker.AmbushPhase.RISING and not bool(a.get("burst_fx", false)):
			a["burst_fx"] = true
			if audio != null:
				audio.play_cue("energy_burst_boom", body.position)
			if fx != null:
				fx.dust(body.position, 2.4)
		if stn.phase == KCombatStalker.AmbushPhase.ACTIVE:
			a["risen"] = true
			body.slaved = false
			enlist_mech(body, String(a["side"]))
			said.emit("A Stalker bursts from the ground")
			for o_v: Variant in fighters:
				var o: Dictionary = o_v
				if String(o["side"]) != String(a["side"]) and not (o["ai"] as KCombatAI).out \
						and ((o["member"] as Node3D).call("feet") as Vector3).distance_to(body.position) < 25.0:
					KCombatMorale.shift(o["stats"] as KCombatStats, -15.0)
			if not bool(a.get("burst_fx", false)):
				a["burst_fx"] = true
				if audio != null:
					audio.play_cue("energy_burst_boom", body.position)
				if fx != null:
					fx.dust(body.position, 3.0)
			hazards.remove(String(a["rec"]["id"]))


## a machine taken into the fight (a KMechBody carrying a KCombatStalker): its own brain and plated stats, an autopilot that
## fights in its style (the harpoon at range, the scythes close), stepped here. Returns its record
func enlist_mech(m: KMechBody, side: String, skill: float = 1.0) -> Dictionary:
	if by_member.has(m):
		return by_member[m]
	var br := m.mech.brain
	var st := br.stats
	m.mech.bind_director(director)
	br.director = director
	br.actor_3d = m
	br.drive_figure = false
	st.melee_attack *= skill
	st.melee_defense *= skill
	st.perception = 70.0 * skill
	director.register_fighter(br)
	var ai := KCombatAI.new().setup(br, m, side, "stalker", str(m.who))
	ai.route = func(from: Vector3, to: Vector3) -> Array: return _round_known(from, [to], side)
	ai.light_fn = func(p: Vector3) -> float: return hazards.light_at(p) if hazards != null else 1.0
	var f := {"member": m, "brain": br, "stats": st, "ai": ai, "side": side, "down_t": 0.0, "mech": true}
	fighters.append(f)
	_fence_in(f)
	by_member[m] = f
	by_brain[br] = f
	m.pose_by = Callable(self, "_pose_mech")
	st.status.is_machine = true
	st.fearless = true                             # (a machine knows no fear)
	if not bodies.has(m):
		bodies.append(m)
	if side == "foe" and not foes.has(m):
		foes.append(m)
	if fx != null:
		fx.track(m, null, st)
	return f


## a machine's clip while its brain is not striking: walking or standing
func _pose_mech(m: Node3D, vel: Vector3, _dt: float) -> bool:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty():
		return false
	var br := f["brain"] as KCombatBrain
	var ap := (m as KMechBody).mech.anim_player
	if ap == null or (f["ai"] as KCombatAI).out:
		return true
	if br.state == KCombatBrain.State.IDLE or br.state == KCombatBrain.State.APPROACH:
		var want := "walk" if bool(m.get("moving")) and vel.length() > 0.1 and ap.has_animation("walk") else "idle"
		if ap.current_animation != want and ap.has_animation(want):
			ap.play(want, 0.15)
	return true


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
	if bool(c.spec.get("stationary", false)):
		st.fearless = true                         # (a rooted predatory plant never breaks and runs)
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
	ai.give_s = float(c.spec.get("give_s", KCombatAI.GIVE_S))
	var f := {"member": c, "brain": br, "stats": st, "ai": ai, "side": side, "down_t": 0.0}
	if c.crew != null:
		f["crew"] = c.crew
	fighters.append(f)
	_fence_in(f)
	by_member[c] = f
	by_brain[br] = f
	if not bodies.has(c):
		bodies.append(c)
	if side == "foe" and not foes.has(c):
		foes.append(c)
	_power(f)
	return f


# ---------------------------------------------------------------------------
# riding beasts (krator/party/kmount.gd; the owner, 2026-12-05: a fight is fought from the saddle)
# ---------------------------------------------------------------------------
# The rider is the fighter who moves: her head walks her (at the beast's canter, travel.mount's fight_ms) and strikes from
# the saddle; the beast is placed under her (KMount.follow), a fighter of her side that its own head neither walks nor
# strikes with, there to be struck. A foe on foot stands its girth further off either of them (KCombatAI, the director),
# all round; off a beast by itself, outside its body on the side he comes from (KCombatCreature.girth_toward).
# A blow that lands on the beast may reach its rider (as a walker's open seat: CREW_HIT_OPEN, CREW_HIT_SHARE); a rider
# struck down falls from the saddle; a beast struck down throws its rider, who fights on on foot (_down)

## the party's beast made one of the fight's bodies (it is struck, it falls); its rider fights as before
func enlist_mount(k: RefCounted, side: String = "party") -> Dictionary:
	var c := k.get("creature") as KCombatCreature
	if c == null or not is_instance_valid(c):
		return {}
	var f: Dictionary = by_member.get(c, {})
	if f.is_empty():
		f = add_creature(c, side)
	f["mount_of"] = k
	(f["ai"] as KCombatAI).manual = true
	return f


## `rider` sits on the beast `beast` (a creature enlisted by enlist_mount)
func _rides(rider: Node3D, beast: Node3D) -> bool:
	var k: Variant = rider.get("mount") if rider != null and "mount" in rider else null
	return k != null and (k as RefCounted).get("creature") == beast


## a blow that landed on a ridden beast may reach its rider: a share of it on her leg or flank
func _mount_hit(f: Dictionary, ex: Dictionary, report: Dictionary) -> void:
	var k := f["mount_of"] as RefCounted
	if not bool(k.call("is_ridden")) or not (report.get("limb_report") is Dictionary):
		return
	var dmg := float((report["limb_report"] as Dictionary).get("damage", 0.0))
	var r := k.get("rider") as Node3D
	var rf: Dictionary = by_member.get(r, {})
	if dmg <= 0.0 or rf.is_empty() or (rf["ai"] as KCombatAI).out:
		return
	var h := absi(hash([exchanges, (f["member"] as Node3D).name, "mount"]))
	if float(h % 1000) / 1000.0 >= CREW_HIT_OPEN:
		return
	var zone := "left_leg" if (h / 13) % 2 == 0 else "right_leg"
	var st := rf["stats"] as KCombatStats
	st.apply_limb_damage(zone, dmg * CREW_HIT_SHARE, "blunt", true)
	said.emit("The blow reaches %s in the saddle" % str(r.get("who")))
	if st.is_incapacitated():
		_down(rf, by_brain.get(ex.get("attacker"), {}), zone)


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
			# (it lies where it was laid, as at its fall clip's end, at once: nothing steps it from here on)
			var fg := m.get("fig") as KCharFigure
			if fg != null and fg.player.has_animation("knock_down"):
				if m is KFightBody:
					(m as KFightBody).sync_holder()
				fg.play("knock_down")
				fg.stay_at_end()
				fg._process(0.02)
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
	if ragdolls.has(m):
		# (still tumbling: it is where it would have come to rest)
		var rd := ragdolls[m] as KRagdoll
		if not rd.settled:
			rd.finish()
			_lay(f)
		if (f["ai"] as KCombatAI).out:
			rd.stop()
			ragdolls.erase(m)
		else:
			_rise(f)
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
	armed.erase(m)


## a foe stood in the world: a preset (PlayerAvatar's), made a member's node the party does not hold
## `band`: the band it comes with (a raid's members share one: they break together); "" joins its side's
func add_foe(preset: Dictionary, at: Vector3, yaw: float = 0.0, skill: float = 0.7, band: String = "") -> Node3D:
	return add_npc(preset, at, yaw, "hostile", skill, [], band)


## one of the world who is not the party's, stood with a stance ("ally", "neutral" or "hostile"; for "player" the host
## adds a party member). Returns its node, null if it could not be made a fighter. `band` as add_foe's
func add_npc(preset: Dictionary, at: Vector3, yaw: float = 0.0, stance: String = "hostile", skill: float = 0.7, status: Array = [], band: String = "") -> Node3D:
	if stance == "player" or not SIDE_OF.has(stance):
		stance = "hostile"
	var m := Member.new()
	if band != "":
		m.set_meta("band", band)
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
			# (one aboard is counted in its walker; a walker no pilot drives is not standing for its side)
			if f.has("aboard") or (f.has("crew") and not (f["member"] as KCombatCreature).powered):
				continue
			if f.has("mount_of"):
				continue                         # (a beast does not hold the field for its side: its riders do)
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
	if (tf["ai"] as KCombatAI).off_from(a) - KCombatAI.girth_of(m) > float(link.get("dist_m", 1.1)) + STEP_IN:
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
			var gap := (by_member[foe]["ai"] as KCombatAI).off_from(m.call("feet")) - KCombatAI.girth_of(m)
			var far := gap > float(light.get("dist_m", 1.1)) + STEP_IN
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
	_clock += dt
	if not _held_fires.is_empty():
		var held := _held_fires.duplicate()
		_held_fires.clear()
		for h_v: Variant in held:
			var hd: Dictionary = h_v
			var r: Dictionary = use_tool(hd["m"], String(hd["tool"])) if hd.has("tool") else fire_arm(hd["m"], String(hd["id"]))
			if String(r.get("why", "")) != "" and not bool(r.get("ok", false)):
				said.emit(String(r["why"]))
	for m_v: Variant in bodies:
		(m_v as Node3D).call("step", dt)
	_step_status(dt)
	_step_morale(dt)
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
		if f.has("mount_of"):
			continue                             # (a ridden or led beast: placed by KMount, struck where it stands)
		# ridden, she goes at the beast's canter in a fight (travel.mount fight_ms over its run)
		var mk: Variant = m.get("mount") if "mount" in m else null
		if mk != null:
			m.set("pace", float((mk as RefCounted).call("fight_speed")) / maxf(float((mk as RefCounted).call("speed", true)), 0.1))
		# one walked by hand is the player's; one with a load in her hands is busy with it
		ai.manual = bool(m.get("manual")) or bool(m.get("carry_clip")) or bool(m.get("pull_clip"))
		# (thrown loose, its ragdoll has the figure: no clip plays over the tumble)
		(f["brain"] as KCombatBrain).drive_figure = (ai.out or _in_fight(f)) and not ragdolls.has(m)
		var ran := (f["stats"] as KCombatStats).routed
		ai.step(dt, heads)
		if ran and ai.at_bay and not bool(_band_broken.get(String(f.get("band", "")), false)):
			said.emit("%s has nowhere to run and turns at bay" % _who(f))         # (one of a broken band gives up: _step_morale)
		# (what her status window says she is doing)
		if ai.out:
			m.set("activity", "Down")
		elif fighting and not ai.manual:
			m.set("activity", "Fighting" if ai.target != null else "On guard")
	director.tick(dt)
	_ease_apart(dt)
	_keep_out()
	_keep_in()
	for f_v3: Variant in fighters:
		var f3: Dictionary = f_v3
		var ai3 := f3["ai"] as KCombatAI
		var st3 := f3["stats"] as KCombatStats
		if not ai3.out and st3.is_incapacitated():
			_down(f3, {}, "")                    # (bled out)
		elif not ai3.out and st3.knocked_out():
			_down(f3, {}, "", "ko")              # (the pain, or too little blood: it passes out)
		elif ai3.out:
			if float(f3["down_t"]) > 0.0 and (f3["brain"] as KCombatBrain).state != KCombatBrain.State.DOWNED and not f3.has("aboard"):
				_pin_down(f3)                    # (not one slumped in a seat: it was laid flat there)
			elif float(f3["down_t"]) > 0.0:
				f3["down_t"] = float(f3["down_t"]) - dt
				f3["fall_t"] = float(f3.get("fall_t", 0.0)) + dt
				var fig3 := (f3["member"] as Node3D).get("fig") as KCharFigure
				if float(f3["down_t"]) <= 0.0 and float(f3["fall_t"]) < FALL_MAX_S and fig3 != null and fig3.is_falling() and not ragdolls.has(f3["member"]):
					f3["down_t"] = dt
				if float(f3["down_t"]) <= 0.0:
					director.unregister_fighter(f3["brain"] as KCombatBrain)    # it lies as it fell
			if String(f3.get("ko", "")) != "":
				_step_ko(f3, dt)
	_pose_ragdolls(dt)
	if was and not (not standing("party").is_empty() and not standing("foe").is_empty()):
		fighting = false
		var winner := "party" if not standing("party").is_empty() else "foe"
		for f_v4: Variant in fighters:
			var f4: Dictionary = f_v4
			var ai4 := f4["ai"] as KCombatAI
			if ai4.ordered != null and not ai4.ordered.out:
				continue                         # (sent at a bystander while the last of the others ran: it goes on)
			ai4.no_orders()
			if not ai4.out:
				(f4["member"] as Node3D).set("activity", "Idle")
		fight_over.emit(winner)
		said.emit("The fight is over" if winner == "party" else "The party is down")


## what holds the fight in, where something does (the arena's pit: arena/arena_plan.gd `hold`): (at: Vector3, m: Node3D) -> the nearest
## place to `at` where `m` can stand (a long beast is to be kept in whole, nose to tail). Nobody walks, runs, is pushed or is thrown past
## it, and one who runs has nowhere to go but to it: there he turns at bay, and one of a broken band gives up. Unset, a fight may go
## anywhere
var fence: Callable = Callable():
	set(v):
		fence = v
		for f_v: Variant in fighters:
			_fence_in(f_v)


func _fence_in(f: Dictionary) -> void:
	var m := f["member"] as Node3D
	(f["ai"] as KCombatAI).fence = (func(at: Vector3) -> Vector3: return fence.call(at, m)) if fence.is_valid() else Callable()


## who has been carried past it (a step, a blow's shove, a comrade's elbow, a beast's flank) is put back to it
func _keep_in() -> void:
	if not fence.is_valid():
		return
	for f_v: Variant in fighters:
		var f: Dictionary = f_v
		var m := f["member"] as Node3D
		# (the fallen lie where they are, or are dragged off; the ones aboard and a ridden beast go where they are taken; one thrown
		# loose is kept in by _step_ragdolls)
		if (f["ai"] as KCombatAI).out or f.has("aboard") or f.has("mount_of") or ragdolls.has(m):
			continue
		var was: Vector3 = m.call("feet")
		var at: Vector3 = fence.call(was, m)
		if not at.is_equal_approx(was):
			_put(f, at)


## two of a side who have come to stand in each other (each drawn to its own enemy, mid strike, where its head does
## not walk it) are eased apart, sideways of nobody's blow by much. One walked by hand is not moved: the other gives way.
## And nobody stands in a beast: as it turns to one at its flank its head comes round with it, and whoever is in the way,
## friend or foe, walked by hand or not, is shoved out of it. (It steps over those on the ground; a plant holds its prey;
## a walker with no pilot stands where it stopped)
func _ease_apart(dt: float) -> void:
	for i in range(fighters.size()):
		var a: Dictionary = fighters[i]
		if (a["ai"] as KCombatAI).out or a.has("aboard"):
			continue
		for j in range(i + 1, fighters.size()):
			var b: Dictionary = fighters[j]
			if (b["ai"] as KCombatAI).out or b.has("aboard"):
				continue
			var foes := str(a["side"]) != str(b["side"])
			var ma := a["member"] as Node3D
			var mb := b["member"] as Node3D
			if ragdolls.has(ma) or ragdolls.has(mb):
				continue                              # (nobody makes room for one who tumbles past)
			var beasts := int(ma is KCombatCreature) + int(mb is KCombatCreature)
			if foes and (beasts == 0 or not (_stands(a) and _stands(b))):
				continue
			if _rides(ma, mb) or _rides(mb, ma):
				continue                              # (a rider and the beast under her stand in one place)
			var off := Vector3(mb.position.x - ma.position.x, 0.0, mb.position.z - ma.position.z)
			var d := off.length()
			var bodies := 0.0
			if beasts > 0 and d < 12.0 and absf(ma.position.y - mb.position.y) < LEVEL_M:
				bodies = (a["ai"] as KCombatAI).bulk(ma.position, mb.position) + (b["ai"] as KCombatAI).bulk(mb.position, ma.position)
			var room := bodies + (TOUCH_M if foes else SHOULDER_M)
			if d >= room:
				continue
			var dirn := (off / d) if d > 0.02 else Vector3(1.0, 0.0, 0.0).rotated(Vector3.UP, float(i * 7 + j * 3))
			var a_fixed: bool = (a["ai"] as KCombatAI).manual or bool(ma.get("slaved")) or ma.get("powered") == false
			var b_fixed: bool = (b["ai"] as KCombatAI).manual or bool(mb.get("slaved")) or mb.get("powered") == false
			var shoved := bodies > 0.0 and d < bodies + TOUCH_M and _stands(a) and _stands(b)
			if beasts == 1:                               # (a beast gives way to no one on foot)
				a_fixed = ma is KCombatCreature or (a_fixed and not shoved)
				b_fixed = mb is KCombatCreature or (b_fixed and not shoved)
			if a_fixed and b_fixed:
				continue
			var push := minf(bodies + TOUCH_M - d, SHOVE_MPS * dt) if shoved else minf(room - d, 2.0 * EASE_MPS * dt)
			push *= 1.0 if a_fixed or b_fixed else 0.5
			if not a_fixed:
				ma.position -= dirn * push
			if not b_fixed:
				mb.position += dirn * push


## on its feet and its own master: a beast can shove it aside, or shove with it (not one on the ground or thrown, not a
## rooted plant or a mount, which stands where its rider is, nor one who is climbing aboard a walker)
func _stands(f: Dictionary) -> bool:
	var m := f["member"] as Node3D
	return not ((f["brain"] as KCombatBrain).is_lying() or ragdolls.has(m) or _boarding.has(m) or bool(m.get("slaved")) or f.has("mount_of"))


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


## a body knocked down hard: its skeleton goes loose (KRagdoll) and its brain holds it down until it comes to rest. One who
## rides is thrown from the saddle; one aboard a walker is held by its seat
func _on_knocked(brain: Node, push: Vector3) -> void:
	if push.length() < RAGDOLL_MPS:
		return
	var f: Dictionary = by_brain.get(brain, {})
	if f.is_empty():
		return
	var m := f["member"] as Node3D
	var fig := m.get("fig") as KCharFigure
	if fig == null or f.has("aboard"):
		return
	if ragdolls.has(m) and not (ragdolls[m] as KRagdoll).settled:
		(ragdolls[m] as KRagdoll).shove(push)     # (thrown again before it lay still)
		director.end_shove(f["brain"] as KCombatBrain)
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
	director.end_shove(br)
	f["lain"] = 0.0
	if m.get("mount") != null:
		(m.get("mount") as RefCounted).call("dismount", true)
		said.emit("%s is thrown from the saddle" % str(m.get("who")))


## the ones thrown loose tumble on, each one's node under its hips. Where they come to rest the living get up, and the rest lie
func _step_ragdolls(dt: float) -> void:
	for m_v: Variant in ragdolls.keys():
		var f: Dictionary = by_member.get(m_v, {}) if is_instance_valid(m_v) else {}
		if f.is_empty():
			ragdolls.erase(m_v)
			continue
		var m := m_v as Node3D
		var rd := ragdolls[m] as KRagdoll
		var out := (f["ai"] as KCombatAI).out
		# (one who stays down is left to whoever drags or carries it off, unless a ruin may yet go from under it)
		if out and rd.settled and ruins.is_empty():
			continue
		var gone := (m.call("feet") as Vector3) - rd.rest_xz()
		if f.has("loose") and Vector2(gone.x, gone.z).length() > 3.0:
			rd.carry(Vector3(gone.x, 0.0, gone.z))
		rd.step(dt)
		if fence.is_valid() and not rd.settled:
			var hips := rd.rest_xz()
			var in_it := (f["ai"] as KCombatAI).within(hips) - hips
			rd.carry(Vector3(in_it.x, 0.0, in_it.z))       # (against the wall it slides along, or drops at its foot)
		f["loose"] = true
		var br := f["brain"] as KCombatBrain
		if not rd.settled:
			_put(f, rd.rest_xz())
			# (whatever else strikes it before it lies still, it stays down)
			if not out and (br.state != KCombatBrain.State.DOWNED or br._downed_phase != 0):
				br.enter_downed("knock_down", "ual_get_up", 1e9, 0.65)
			br.state_duration = 1e9
			continue
		if not out and (f["stats"] as KCombatStats).knocked_out():
			_down(f, {}, "", "ko")                # (thrown down hard enough to pass out)
			out = true
		_lay(f)
		if not out:
			_rise(f)
			br.state_duration = br.state_time     # (the get-up starts on its next tick)


## a fighter's node put at `at`, turned to `yaw` if that is given, and its figure with it
func _put(f: Dictionary, at: Vector3, yaw: float = NAN) -> void:
	var m := f["member"] as Node3D
	if m.is_inside_tree():
		m.global_position = at
	else:
		m.position = at
	f["y"] = at.y
	if not is_nan(yaw):
		m.set("yaw", yaw)
		m.rotation = Vector3(0.0, yaw, 0.0)
	if m.has_method("sync_holder"):
		m.call("sync_holder")


## come to rest, it lies as the falls leave a body: its node under its hips, its head behind it
func _lay(f: Dictionary) -> void:
	var fig := (f["member"] as Node3D).get("fig") as KCharFigure
	var rd := ragdolls[f["member"]] as KRagdoll
	var was := fig.skeleton.global_transform
	_put(f, rd.rest_xz(), rd.lying_yaw())
	fig.stay_put(was)
	rd.pose()


## and gets up from how it lies there, wherever it may have been dragged since: its brain has the figure again, and the node goes where the
## get-up has its hips over these (its fall, stopped as it was thrown, goes on no more)
func _rise(f: Dictionary) -> void:
	var m := f["member"] as Node3D
	var fig := m.get("fig") as KCharFigure
	var br := f["brain"] as KCombatBrain
	var was := fig.skeleton.global_transform
	fig.gets_up(true)
	_put(f, (m.call("feet") as Vector3) - fig.hips_off(br.resolve_clip("ual_get_up")).rotated(Vector3.UP, m.rotation.y), m.rotation.y)
	fig.stay_put(was)
	(ragdolls[m] as KRagdoll).stop()
	ragdolls.erase(m)
	fig.stay_at_end()
	f.erase("loose")
	br.drive_figure = true


## the bones of the ones thrown loose, once everything that moves a node has: they are where their ragdoll is, in the world. One who stays
## down goes limp there
func _pose_ragdolls(dt: float) -> void:
	for m_v: Variant in ragdolls:
		var f: Dictionary = by_member.get(m_v, {}) if is_instance_valid(m_v) else {}
		if f.is_empty():
			continue
		var rd := ragdolls[m_v] as KRagdoll
		var lain := float(f.get("lain", 0.0))
		f["lain"] = lain + dt if rd.settled else 0.0
		if lain > CLOTH_S and ruins.is_empty():
			continue
		var still := lain > KRagdoll.LIMP_S and ruins.is_empty()
		if not still:
			if (m_v as Node3D).has_method("sync_holder"):
				(m_v as Node3D).call("sync_holder")
			if (f["ai"] as KCombatAI).out:
				rd.go_limp(dt)
			else:
				rd.pose()
		((m_v as Node3D).get("fig") as KCharFigure).step_loose(clampf(dt, 0.0, 0.05), still)


func _step_status(dt: float) -> void:
	for r_v: Variant in ruins:
		(r_v as KRuin).step(dt)
	_step_ragdolls(dt)
	_step_ambushes(dt)
	_step_arms(dt)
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
		# what it carries weighs on its wind
		var inv_b: Variant = m.get("inv")
		st.burden = float((inv_b as RefCounted).call("burden")) if inv_b is RefCounted else 0.0
		if m.get("sneaking") != null:
			st.sneaking = bool(m.get("sneaking")) and not (f["ai"] as KCombatAI).out
		# its ground velocity (what a launcher leads by)
		if f.has("prev") and dt > 0.0:
			var pv: Vector3 = f["prev"]
			var v3 := Vector3(feet.x - pv.x, 0.0, feet.z - pv.z) / dt
			f["vel"] = v3 if v3.length() < 14.0 else Vector3.ZERO   # (a teleport or a placing is no pace)
		f["prev"] = feet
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
		if pull.length() > 0.001 and not ragdolls.has(m) and not bool(m.get("slaved")):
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


# ---------------------------------------------------------------------------
# consciousness: knocked out, dying, dead; coming to (KCombatStats knocked_out, can_wake, dying)
# ---------------------------------------------------------------------------

var keeper: Node = null             # what keeps the fallen after a fight (KCaptives sets itself), or null
const KO_MIN_S := 6.0               # the least it lies out before it can come to
const DYING_BLEED := 0.6            # blood a second a dying body loses past its wounds' own, until it is stabilised
const WAKE_BLEED := 0.3             # it does not come to while it bleeds faster than this


## one knocked out, each tick: it bleeds (once its brain is no longer ticking it), dies, slips into dying, or comes to
func _step_ko(f: Dictionary, dt: float) -> void:
	var st := f["stats"] as KCombatStats
	var m := f["member"] as Node3D
	f["ko_t"] = float(f.get("ko_t", 0.0)) + dt
	if float(f["down_t"]) <= 0.0:
		st.tick_bleed(dt)
		st.tick_pain(dt)
		st.status.tick(dt, st)
	if String(f["ko"]) == "dying" and not bool(f.get("stable", false)):
		st.blood_pool = maxf(0.0, st.blood_pool - DYING_BLEED * dt)
	if st.is_incapacitated():
		f["ko"] = ""
		f["dead"] = true
		m.set_meta("down_as", "dead")             # (KCaptives reads it: no coming to)
		said.emit("%s has died" % str(m.get("who")))
		return
	if st.dying() and String(f["ko"]) != "dying" and not bool(f.get("stable", false)):
		f["ko"] = "dying"
		said.emit("%s is dying: about %d s to bleed out" % [str(m.get("who")), int(bleed_out_s(f))])
	# (once the fight is over, a keeper of the fallen, KCaptives, has those not of the party's side: they come to on its
	# clock and run, or are taken, not back into a fight here. The party's own come to as ever: tended, stabilised)
	if keeper != null and is_instance_valid(keeper) and not fighting and String(f["side"]) != "party":
		return
	if float(f["ko_t"]) >= KO_MIN_S and st.can_wake() and _bleeding(st) < WAKE_BLEED:
		_wake(f)


func _bleeding(st: KCombatStats) -> float:
	var b := 0.0
	for z: String in KCombatStats.LIMBS:
		b += float(st.limbs[z]["bleed_rate"])
	return b


## how long a dying body has before its blood is gone, at the rate it is going (INF when not dying)
func bleed_out_s(f: Dictionary) -> float:
	if String(f.get("ko", "")) != "dying" or bool(f.get("stable", false)):
		return INF
	var st := f["stats"] as KCombatStats
	return st.blood_pool / maxf(DYING_BLEED + _bleeding(st), 0.01)


## it comes to: up off the ground, in the fight again with its wind half back
func _wake(f: Dictionary) -> void:
	var ai := f["ai"] as KCombatAI
	var br := f["brain"] as KCombatBrain
	var m := f["member"] as Node3D
	var st := f["stats"] as KCombatStats
	f["ko"] = ""
	if m.has_meta("down_as"):
		m.remove_meta("down_as")                 # (KCaptives drops him from the fallen: he is up)
	f["stable"] = false
	f["dead"] = false
	ai.out = false
	m.set("slaved", false)
	if m.has_node("FoeRing"):
		(m.get_node("FoeRing") as Node3D).visible = true
	if ragdolls.has(m):
		_rise(f)
	if float(f["down_t"]) <= 0.0:
		director.register_fighter(br)
	f["down_t"] = 0.0
	br.drive_figure = true
	var fig := m.get("fig") as KCharFigure
	if fig != null:
		fig.looping = br.idle_clip
	# (straight into the get-up from where it lies: the fall played over, for a frame, stood it up)
	br.active_attack_link = {}
	br._set_state(KCombatBrain.State.DOWNED, 0.9)
	br._downed_phase = 1
	br.play_resolved_clip("ual_get_up")
	st.stamina = maxf(st.stamina, 0.5 * st.max_stamina)
	st.poise = maxf(st.poise, 0.5 * st.max_poise)
	said.emit("%s comes to" % str(m.get("who")))


## a body's state for the status window: awake, dazed, knocked out, dying (and how long), stable, dead
func consciousness(m: Node3D) -> String:
	var f: Dictionary = by_member.get(m, {})
	if f.is_empty():
		return ""
	if not (f["ai"] as KCombatAI).out:
		return "dazed" if (f["stats"] as KCombatStats).status.has("dazed") else "awake"
	match String(f.get("ko", "")):
		"unconscious":
			return "stable" if bool(f.get("stable", false)) else "knocked out"
		"dying":
			return "stable" if bool(f.get("stable", false)) else "dying"
	if String(m.get_meta("down_as", "")) == "out":
		return "knocked out"                       # (KCaptives' out cold: a vital part just past nothing; he comes to later)
	return "dead"


## the air's warmth where the party is (°C): the host sets it (the weather, the height); the cold meter rises under 16
var ambient_c := 16.0


## how much of the body each garment slot covers against the cold (a cloak or a coat over the back the most)
const COVER := {"head": 0.12, "torso": 0.3, "gloves": 0.06, "legs": 0.2, "feet": 0.1, "back": 0.17}


## what it wears keeps the cold out, 0..0.85: the slots its clothes cover (not what is in its hands), plate and mail
## half (cold metal over padding), furs and wool the more
func insulation(m: Node3D) -> float:
	var inv: RefCounted = m.get("inv")
	if inv == null:
		return 0.0
	var worn: Dictionary = inv.get("worn")
	var k := 0.0
	for slot: String in COVER:
		if not worn.has(slot) or String(worn[slot]) == "":
			continue
		var rec := KItems.get_item(String(worn[slot]))
		var mat := String(rec.get("mat", "cloth"))
		var mk := 1.0
		if mat in ["iron", "steel", "bronze", "mail", "scale", "ancient_alloy", "copper", "brass", "gold", "silver", "obsidian", "glass", "ceramic", "stone", "bone", "wood", "hardwood", "chitin"]:
			mk = 0.5
		elif mat in ["fur", "wool", "felt", "hide", "padded"]:
			mk = 1.4
		k += float(COVER[slot]) * mk
	return clampf(k, 0.0, 0.85)


## time passes for everyone enlisted: `hours` of it (KCombatWounds.advance): wounds fester or heal, fevers rise and fall,
## the healed scar; the sim's needs rise (KCombatNeeds.advance: on the road by default, `ctx` {act, labour, fire, temp_c}).
## Their wind back, and the clock's poise. Returns {member: what happened} (the wounds' report, and "needs": the needs')
func pass_hours(hours: float, ctx: Dictionary = {}) -> Dictionary:
	var out := {}
	for m_v: Variant in by_member.keys():
		var f: Dictionary = by_member[m_v]
		if bool(f.get("dead", false)):
			continue
		var st := f["stats"] as KCombatStats
		if st.status.is_machine:
			continue
		var r := KCombatWounds.advance(st, hours)
		var c := {"act": "ROAD", "labour": 0.5, "temp_c": ambient_c, "insul": insulation(m_v as Node3D)}
		c.merge(ctx, true)
		r["needs"] = KCombatNeeds.advance(st, hours, c)
		st.stamina = st.max_stamina
		st.poise = st.max_poise
		if st.blood_pool <= 0.0 or float(st.limbs["chest"]["hp"]) <= 0.0:
			_down(f, {}, "chest", "dead")
		out[m_v] = r
	return out


## the party makes camp: `hours` asleep (KCombatNeeds SLEEP: weariness falls; hunger and thirst come slower), by a fire
## (the cold driven off) and, by water, every waterskin filled again
func camp(hours: float = 8.0, fire: bool = true, water: bool = true) -> Dictionary:
	var r := pass_hours(hours, {"act": "SLEEP", "labour": 0.0, "fire": fire})
	if water:
		for m_v: Variant in by_member.keys():
			(m_v as Node3D).set_meta("skin_draughts", KCombatUses.SKIN_DRAUGHTS)
	return r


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
	if ragdolls.has(m):
		return true
	if f.is_empty():
		return false
	var br := f["brain"] as KCombatBrain
	br.legs_rate = 0.0                            # (its legs are given a pace below, if it is on them, and for this frame only)
	if not _in_fight(f):
		return false
	var ai := f["ai"] as KCombatAI
	if ai.out:
		return true
	var fig := m.get("fig") as KCharFigure
	if br.state == KCombatBrain.State.IDLE or br.state == KCombatBrain.State.APPROACH:
		var want := br.resolve_clip(br.idle_clip)
		if m.get("mount") != null and fig.player.has_animation("sit"):
			want = "sit"                              # (in the saddle: the beast goes; her strikes play from the waist up)
		elif bool(m.get("moving")):
			# (the clip by the speed it goes at, and how fast it plays, so that the foot on the ground stays put. The brain has
			# the figure's clock: it takes this pace while it stands or closes in, never for a blow)
			var gait := br.legs.pace(vel.length())
			want = gait[0]
			br.legs_rate = gait[1]
			br.legs_dt = _dt
		if fig.player.has_animation(want) and fig._clip != want:
			br.legs.change(want)
	return true


func _on_contact(ex: Dictionary, report: Dictionary) -> void:
	exchanges += 1
	if String(report.get("outcome", "")) == "hit":
		var fa: Dictionary = by_brain.get(ex.get("attacker"), {})
		if not fa.is_empty():
			KCombatMorale.shift(fa["stats"] as KCombatStats, 1.5)       # (a blow landed heartens)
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
	if f.has("crew"):
		_crew_hit(f, ex, report)
	if f.has("mount_of"):
		_mount_hit(f, ex, report)
	if (f["stats"] as KCombatStats).is_incapacitated():
		var limb := ""
		if report.get("limb_report") is Dictionary:
			limb = str((report["limb_report"] as Dictionary).get("limb", ""))
		_down(f, by_brain.get(ex.get("attacker"), {}), limb)


# ---------------------------------------------------------------------------
# morale (krator/combat/kcombat_morale.gd)
# ---------------------------------------------------------------------------

var routs := true                    # NPC bands break as a whole and leave the field (a test may hold them)
var breaks: Array = ["foe"]          # the sides whose bands do (both, where neither is the player's: the arena's men)
var _band_broken: Dictionary = {}    # band -> true once it has broken (fighters carry "band": a raid's, or their side's)
var _band_gen: Dictionary = {}       # side -> the number of its present band, for one that comes without a band


## the band one coming alone joins: its side's present band, or a new one if that has broken or has nobody standing
func _side_band(side: String) -> String:
	var key := "%s#%d" % [side, int(_band_gen.get(side, 0))]
	var standing := fighters.any(func(o): return String(o.get("band", "")) == key and not (o["ai"] as KCombatAI).out)
	if bool(_band_broken.get(key, false)) or (not standing and fighters.any(func(o): return String(o.get("band", "")) == key)):
		_band_gen[side] = int(_band_gen.get(side, 0)) + 1
		key = "%s#%d" % [side, int(_band_gen[side])]
	return key
const LEAVE_M := 19.0                # a routed NPC this far from every foe has left the field (under KCombatMorale.SAFE_M)
const SLIP_S := 12.0                 # ... or running this long with no foe within SLIP_M
const SLIP_M := 7.0
const BAND_BREAK := 25.0             # an NPC band whose standing average falls under this breaks


## the side's leader: its standing fighter with the most leadership ({} none)
func leader_of(side: String) -> Dictionary:
	var best := {}
	var bl := -1.0
	for o_v: Variant in fighters:
		var o: Dictionary = o_v
		if String(o["side"]) != side or (o["ai"] as KCombatAI).out or (o["stats"] as KCombatStats).fearless or (o["stats"] as KCombatStats).routed:
			continue
		if (o["stats"] as KCombatStats).leadership > bl:
			bl = (o["stats"] as KCombatStats).leadership
			best = o
	return best


## the leadership steadying `f`: its side's leader's, when that leader is within reach (itself not counted)
func lead_on(f: Dictionary) -> float:
	var ld := leader_of(String(f["side"]))
	if ld.is_empty() or ld == f:
		return 0.0
	var d := ((ld["member"] as Node3D).call("feet") as Vector3).distance_to((f["member"] as Node3D).call("feet") as Vector3)
	return (ld["stats"] as KCombatStats).leadership if d <= KCombatMorale.LEAD_M else 0.0


## foes standing near `f` more than its own side standing near it (itself counted)
func odds_on(f: Dictionary) -> int:
	var p: Vector3 = (f["member"] as Node3D).call("feet")
	var mine := 0
	var theirs := 0
	for o_v: Variant in fighters:
		var o: Dictionary = o_v
		var oai := o["ai"] as KCombatAI
		if oai.out or (o["stats"] as KCombatStats).routed:
			continue
		if ((o["member"] as Node3D).call("feet") as Vector3).distance_to(p) > KCombatMorale.NEAR_M:
			continue
		if String(o["side"]) == String(f["side"]):
			mine += 1
		elif String(o["side"]) != "neutral":
			theirs += 1
	return theirs - mine


## a fall is felt near it: its side loses heart (the more if it was their leader), the other side takes it
func _felt_fall(f: Dictionary, by: Dictionary) -> void:
	var was_leader := leader_of(String(f["side"])) == f
	var p: Vector3 = (f["member"] as Node3D).call("feet")
	for o_v: Variant in fighters:
		var o: Dictionary = o_v
		if o == f or (o["ai"] as KCombatAI).out:
			continue
		if ((o["member"] as Node3D).call("feet") as Vector3).distance_to(p) > KCombatMorale.NEAR_M:
			continue
		var ost := o["stats"] as KCombatStats
		if String(o["side"]) == String(f["side"]):
			KCombatMorale.shift(ost, -(22.0 if was_leader else 10.0))
		else:
			KCombatMorale.shift(ost, 10.0 if o == by else 5.0)
	if was_leader and not (f["stats"] as KCombatStats).fearless:
		said.emit("%s, their leader, is down" % _who(f))


func _step_morale(dt: float) -> void:
	for f_v: Variant in fighters:
		var f: Dictionary = f_v
		var st := f["stats"] as KCombatStats
		if (f["ai"] as KCombatAI).out or st.fearless or String(f["side"]) == "neutral":
			continue                                # (one standing aside is in nobody's fight: no heart to lose)
		var lead := lead_on(f)
		var was := st.routed
		KCombatMorale.tick(st, dt, KCombatMorale.rest(st, lead, odds_on(f)), lead)
		if st.routed and not was:
			said.emit("%s breaks and runs" % _who(f))
	if not routs:
		return
	# an NPC band breaks as a whole: its heart gone, or half of it down
	var bands := {}
	for f_v: Variant in fighters:
		var o: Dictionary = f_v
		if breaks.has(String(o["side"])) and not (o["stats"] as KCombatStats).fearless:
			bands[String(o.get("band", ""))] = String(o["side"])
	for s: String in bands:
		var all := fighters.filter(func(o): return String(o.get("band", "")) == s and not (o["stats"] as KCombatStats).fearless)
		var up := all.filter(func(o): return not (o["ai"] as KCombatAI).out)
		if up.is_empty():
			continue
		var avg := 0.0
		for o_v: Variant in up:
			avg += (o_v["stats"] as KCombatStats).morale
		avg /= float(up.size())
		if not bool(_band_broken.get(s, false)) and (avg < BAND_BREAK or (all.size() >= 2 and (all.size() - up.size()) * 2 >= all.size())):
			_band_broken[s] = true
			for o_v: Variant in up:
				var ost := o_v["stats"] as KCombatStats
				ost.morale = minf(ost.morale, KCombatMorale.ROUTED)
				ost.routed = true
				KCombatMorale.sync(ost)
			said.emit("The %s break and run" % ("raiders" if String(bands[s]) == "foe" else String(bands[s])))
		# a routed NPC clear of every foe has left the field
		if bool(_band_broken.get(s, false)):
			for o_v: Variant in up:
				var o: Dictionary = o_v
				if not (o["stats"] as KCombatStats).routed:
					(o["stats"] as KCombatStats).routed = true
					KCombatMorale.sync(o["stats"])
				o["routed_t"] = float(o.get("routed_t", 0.0)) + dt
				# (clear of them all; or running a while with none close: it slips away, a wall at its back or not)
				if _clear_of_foes(o, LEAVE_M) or (float(o["routed_t"]) > SLIP_S and _clear_of_foes(o, SLIP_M)):
					said.emit("%s has fled the field" % _who(o))
					discharge(o["member"])
				elif (o["ai"] as KCombatAI).at_bay:
					said.emit("%s gives up" % _who(o))            # (shut in with them, it has run as far as it can)
					discharge(o["member"])


func _clear_of_foes(f: Dictionary, r: float) -> bool:
	var p: Vector3 = (f["member"] as Node3D).call("feet")
	for o_v: Variant in fighters:
		var o: Dictionary = o_v
		if String(o["side"]) == String(f["side"]) or String(o["side"]) == "neutral" or (o["ai"] as KCombatAI).out:
			continue
		if ((o["member"] as Node3D).call("feet") as Vector3).distance_to(p) < r:
			return false
	return true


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
	if fig != null:
		fig.stay_at_end()


## a fighter is out of it: it falls and lies, and what was aimed at it is called off
func _down(f: Dictionary, by: Dictionary, zone: String, how: String = "dead") -> void:
	var ai := f["ai"] as KCombatAI
	var br := f["brain"] as KCombatBrain
	var m := f["member"] as Node3D
	if ai.out:
		# (already down: knocked out, and what struck it now has killed it)
		if how == "dead" and String(f.get("ko", "")) != "":
			f["ko"] = ""
			f["dead"] = true
			m.set_meta("down_as", "dead")
			said.emit("%s has died" % str(m.get("who")))
		return
	_felt_fall(f, by)                             # (before it is out: was it their leader?)
	ai.out = true
	f["ko"] = "unconscious" if how == "ko" else ""
	f["ko_t"] = 0.0
	f["dead"] = how != "ko"
	f["down_t"] = FALL_S
	f["fall_t"] = 0.0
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
	# a rider struck down falls from the saddle (she lies where she fell, under where she sat); a ridden beast that falls
	# throws its rider, who fights on on foot beside it
	if m.get("mount") != null:
		(m.get("mount") as RefCounted).call("dismount", true)
		said.emit("%s falls from the saddle" % str(m.get("who")))
	if f.has("mount_of"):
		var k := f["mount_of"] as RefCounted
		if bool(k.call("is_ridden")):
			var thrown: Node3D = k.call("dismount", false)
			said.emit("The %s goes down; %s is thrown" % [str(m.get("who")).to_lower(), str(thrown.get("who"))])
			var tf: Dictionary = by_member.get(thrown, {})
			if not tf.is_empty() and not (tf["ai"] as KCombatAI).out:
				(tf["brain"] as KCombatBrain).enter_stagger("ual_hit_chest", 0.6)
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
	if fig != null:
		fig.stay_in_clip()
	director.release_all_slots_for(br)
	var by_m: Node3D = by.get("member") if not by.is_empty() else null
	fighter_down.emit(m, by_m, zone)
	var word := "knocked out" if how == "ko" else "down"
	if by_m != null:
		said.emit("%s is %s: %s%s" % [str(m.get("who")), word, str(by_m.get("who")), ("  ·  " + zone.replace("_", " ")) if zone != "" else ""])
	else:
		said.emit("%s is %s" % [str(m.get("who")), word])
