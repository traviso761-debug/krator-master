class_name KCombatAI
extends RefCounted
## A fighter's own head: who it fights, where it stands and what it throws, so that a fight runs with nobody at the
## keys. One per KCombatBrain. The brain and the director still decide what a strike does (the roll, the damage, the
## clips); this only asks for strikes, as a player would (KCombatBrain.queue_action), and walks the body into reach.
##
## The body is whatever walks the fighter about: a node with feet() -> Vector3, go_to(points: Array), stop(), and the
## properties yaw, path and moving (krator/party/kparty_member.gd is one). The autopilot never moves it directly.
##
## Orders are the player's (or a captain's) hand on it:
##   attack(other)   that one, until it is down
##   hold_at(place)  walk there, then stand: it fights what comes within HOLD_LEASH of the place and goes back to it
##   no_orders()     it fights the nearest enemy that comes within AGGRO_M
##   prefer_zone     "left_leg", "head" ...: it aims its strikes there when a strike can be turned to it ("" anywhere)
## `manual` set, the body is the player's own (first person): the autopilot does not walk it or strike with it, and only
## turns it to face a blow when `auto_face` is left on.
##
## Where something holds the fight in (KPartyCombat.fence: an arena's pit) it goes nowhere past that, and routed, with nowhere
## to run to, it runs to the edge and turns at bay there.

## sense.notice_m (the Sim master's ruling 2026-12-04, ledger godot-notice-14m: one sight for fights and crime), from the
## registry through KGamePace; the ruled value stands until kparams.gd is on this line
static var AGGRO_M: float = float(KGamePace.read("sense.notice_m", 14.0))   # how far off an enemy is noticed
const HOLD_LEASH := 4.5          # how far from its post one who holds will go to fight (and what a beast's own body takes)
const REACH_TOL := 0.22          # how near its strike's own distance it must stand to throw it
const TOO_CLOSE := 0.45          # nearer than its strike's distance by this, it steps back
const GIVE_S := 0.6              # ... but having stepped back this long and got no further off, it stands and strikes
const GAIN_M := 0.2              # (further off by this, stepping back is getting it somewhere: it goes on)
const BAY_S := 6.0               # routed and shut in, it turns at bay after running this long, wherever it has got to
const STANDOFF_M := 2.6          # where it waits when its enemy has no room for another attacker (a beast, its nose)
const SWITCH_M := 1.5            # a nearer enemy takes over only if nearer by this
const LET_GO_M := 1.6            # an enemy who runs is out of reach at this
const FAR_M := 40.0              # ... and this is past the edge of anything that holds a fight in
const ELBOW_M := 1.0             # how much room it leaves a comrade (and what a beast's body takes)
const SPREAD := [0.0, 0.7, -0.7, 1.4, -1.4, 2.1, -2.1, PI]   # round its enemy, radians off its own line, tried in turn
const FACE_RATE := 12.0

var brain: KCombatBrain = null
var body: Node3D = null
var side := ""
var style := "martial_arts"
var label := ""
var out := false                 # down for good: it takes no part
var manual := false
var auto_face := true
var ordered: KCombatAI = null    # an attack order
var post: Variant = null         # a place it was told to hold (Vector3), or null
var marching := false            # on its way to that place: it does not look for a fight
var prefer_zone := ""            # the part of the body it was told to go for
var target: KCombatAI = null
var aware: Dictionary = {}       # KCombatAI -> true: the enemies it has noticed (it does not forget them in a fight)
var light_fn: Callable = Callable()   # (p: Vector3) -> 0..1 how lit a place is; none, broad day
var spot: Variant = null         # where it means to stand (Vector3) while it walks there: comrades keep off it
## what holds the fight in (kparty_combat sets it: its own `fence`): (at: Vector3) -> the nearest place to `at` where this body can
## stand; unset, it may go anywhere
var fence: Callable = Callable()
var bay: Variant = null          # routed and shut in: the place at the edge it is running for (Vector3)
var at_bay := false              # ... and it has run as far as it can
var give_s := GIVE_S             # (0: it stands, however near its enemy comes; a test may let it step back for ever)
var last_attack := ""
var attacks := 0                 # strikes it has thrown
var _rng := RandomNumberGenerator.new()
var _think := 0.5                # seconds before it may strike again
var _repath := 0.0
var _gave := 0.0                 # how long it has stepped back since it last got further off
var _gave_d := INF               # ... and the nearest its enemy has been in that time
var _ran := 0.0                  # how long it has been running for `bay`
var _next: Dictionary = {}       # the strike it means to throw
var _moves: Array = []
var _moves_skill := -1.0


func setup(p_brain: KCombatBrain, p_body: Node3D, p_side: String, p_style: String, p_label: String = "") -> KCombatAI:
	brain = p_brain
	body = p_body
	side = p_side
	style = p_style
	label = p_label
	# (its own stream: the same fighters meet the same way every time)
	roll(hash("%s|%s|%s" % [p_side, p_label, p_style]))
	return self


## its own dice: when it first strikes, which strike it throws, how long it waits between two
func roll(from: int) -> void:
	_rng.seed = from
	_think = 0.35 + _rng.randf() * 0.5


func pos() -> Vector3:
	return body.call("feet") as Vector3


## its skill in the way it fights (the links' own measure: martial arts unarmed, melee attack armed)
func skill() -> float:
	if brain == null or brain.stats == null:
		return 0.0
	return brain.stats.martial_arts if style in ["martial_arts", "unarmed"] else brain.stats.melee_attack


## the strikes it knows and can make with the clips its figure has
func moves() -> Array:
	var sk := skill()
	if not is_equal_approx(sk, _moves_skill):
		_moves_skill = sk
		_moves = []
		for l: Dictionary in brain.links.links_for_style(style, sk):
			# (a throw wants the two bodies set together, a shot wants a line: neither is this head's yet)
			if bool(l.get("grapple", false)) or bool(l.get("ranged", false)):
				continue
			if not _has_clip(l):
				continue
			_moves.append(l)
		if _moves.is_empty():
			# nothing in its own way: bare hands
			for l2: Dictionary in brain.links.links_for_style("martial_arts", maxf(sk, 5.0)):
				if not bool(l2.get("grapple", false)) and _has_clip(l2):
					_moves.append(l2)
	return _moves


## its figure has this strike's own clip, or one that stands in for it (not the idle a missing clip falls back to)
func _has_clip(l: Dictionary) -> bool:
	if brain.figure == null:
		return true
	var want := String(l.get("clip", l.get("attack", "")))
	var clip := brain.resolve_clip(want)
	return brain.figure.player.has_animation(clip) and (clip == want or not (clip in ["idle", "combat_idle"]))


# ---- orders ----

func attack(other: KCombatAI) -> void:
	ordered = other
	post = null
	marching = false


func hold_at(place: Vector3) -> void:
	ordered = null
	post = place
	marching = true
	_drop_target()


func no_orders() -> void:
	ordered = null
	post = null
	marching = false


func _drop_target() -> void:
	if target != null and brain.director != null and target.brain != null:
		(brain.director as KCombatDirector).release_slot(brain, target.brain)
	target = null
	spot = null
	_next = {}


# ---- one frame ----

func step(dt: float, everyone: Array) -> void:
	if out or brain == null or body == null:
		return
	var dir := brain.director as KCombatDirector
	if dir == null or dir.tactical_paused:
		return
	# one who is being struck at stands and turns to it
	var inc := dir.find_incoming_exchange_for(brain)
	if not inc.is_empty():
		var atk := inc["attacker"] as KCombatBrain
		if not manual:
			body.call("stop")
		if atk != null and atk.actor_3d != null and (auto_face or not manual):
			_face(atk.actor_3d.global_position if atk.actor_3d.is_inside_tree() else atk.actor_3d.position, dt, 16.0)
		return
	if manual:
		return
	var st := brain.state
	if st != KCombatBrain.State.IDLE and st != KCombatBrain.State.APPROACH:
		# mid strike, guard, stagger or on the ground: the body stays where it is
		if not (body.get("path") as Array).is_empty():
			body.call("stop")
		return
	if st == KCombatBrain.State.APPROACH:
		brain._set_state(KCombatBrain.State.IDLE, 0.0)        # (it was kept waiting for room: it thinks again)
	if brain.stats != null and brain.stats.routed:
		_flee(dt, everyone)                                   # (its blow done, it runs)
		return
	bay = null
	at_bay = false
	_think = maxf(0.0, _think - dt)
	if marching:
		var there := within(post as Vector3)
		if _flat(pos(), there) <= 0.7:
			marching = false
		elif (body.get("path") as Array).is_empty():
			_go(there)
		if marching:
			return
	var was := target
	target = _pick_target(everyone)
	if was != null and was != target and was.brain != null:
		dir.release_slot(brain, was.brain)
		_next = {}
	if target == null:
		spot = null
		# nobody to fight: one who holds goes back to its post
		if post != null and _flat(pos(), within(post as Vector3)) > 0.8 and (body.get("path") as Array).is_empty():
			_go(post as Vector3)
		return
	if _next.is_empty():
		_next = _choose(target)
		if _next.is_empty():
			return
	var room := dir.has_slot(brain, target.brain) or dir.active_slot_count(target.brain) < dir.get_defender_max_slots(target.brain)
	var tp := target.pos()
	var reach := (float(_next.get("dist_m", 1.1)) if room else STANDOFF_M + bulk(pos(), tp, tp)) + girth_of(body)
	var stand := reach + girth_toward(target.body, pos())
	var to := Vector3(tp.x - pos().x, 0.0, tp.z - pos().z)
	var d := to.length()
	var rooted := brain.stats != null and brain.stats.status.rooted()
	var close := d < stand - TOO_CLOSE
	if not close:
		_gave = 0.0
		_gave_d = INF
	if rooted:
		body.call("stop")                     # (held: it strikes what is in reach, and walks nowhere)
		if d > stand + REACH_TOL:
			_face(tp, dt, FACE_RATE)
			return
	elif d > stand + REACH_TOL or (close and not (_pressed(d, dt) and room)) or _crowded(pos(), everyone):
		_repath -= dt
		if _repath <= 0.0 or (body.get("path") as Array).is_empty():
			_repath = 0.25
			var away := (-to / d) if d > 0.01 else Vector3(0.0, 0.0, 1.0)
			spot = within(_stand_spot(target, away, reach, everyone))
			_go(spot as Vector3)
			if close:
				body.set("eyes_on", tp)       # (a beast backs away facing him: to turn round and back would sweep its whole length about)
		return
	# (in reach on the plan, but a floor above or below it: it goes round by the way up, not swinging at the ceiling)
	if absf(tp.y - pos().y) > 1.3:
		_repath -= dt
		if _repath <= 0.0 or (body.get("path") as Array).is_empty():
			_repath = 0.5
			_go(tp)
		return
	spot = null
	body.call("stop")
	var err := _face(tp, dt, FACE_RATE)
	if not room or _think > 0.0 or err > 0.35:
		return
	# (one already on the ground is left to get up: no kicking the fallen)
	if target.brain.state == KCombatBrain.State.DOWNED:
		return
	_face(tp, 1.0, 1000.0)
	var key := String(_next["attack"])
	var act := {"type": "attack", "attack": key, "target": target.brain}
	if prefer_zone != "":
		act["zone"] = prefer_zone
	brain.queue_action(act)
	if brain.state == KCombatBrain.State.WINDUP:
		attacks += 1
		last_attack = key
		_next = {}
		_think = _pause()
	elif brain.state == KCombatBrain.State.APPROACH:
		brain._set_state(KCombatBrain.State.IDLE, 0.0)
		_think = 0.3


## how far past a strike's own distance a body strikes from: a rider's, her beast's girth (krator/party/kmount.gd); 0 on
## foot, and 0 for a beast by itself, whose strikes' distance is taken past its own nose (KCombatBestiary)
static func girth_of(b: Object) -> float:
	if b == null or not is_instance_valid(b) or not ("girth" in b):
		return 0.0
	return float(b.get("girth"))


## how far past a strike's own distance a body is struck from, by one at `from`: a beast's or a walker's is out to its
## skin on that side (KCombatCreature.girth_toward), so that nobody stands in it to strike it; a rider's, her beast's
## girth; a person's 0
static func girth_toward(b: Object, from: Vector3) -> float:
	if is_instance_valid(b) and b is KCombatCreature:
		return (b as KCombatCreature).girth_toward(from)
	return girth_of(b)


## how far this one is from a place, to its near side: a long beast's nose is on you well before its middle
func off_from(at: Vector3) -> float:
	return _flat(at, pos()) - girth_toward(body, at)


## it steps back from an enemy nearer than its strike wants, but stepping back gets it nowhere: `give_s` of it and it is no
## further off, the enemy coming on as fast as it goes, or a wall behind it. It strikes from where it stands then (the
## director sets the two at the strike's own distance while the blow is drawn). Without this a long reach and a short one
## can walk in step for ever, the one backing, the other following, and neither strikes: a tiger and an unarmed man did,
## out through the Thunderdome's wall (tests/arena/thunderdome_bouts_test.gd)
func _pressed(d: float, dt: float) -> bool:
	if d > _gave_d + GAIN_M:
		_gave = 0.0
		_gave_d = d
	_gave_d = minf(_gave_d, d)
	_gave += dt
	return _gave > give_s


## the place nearest `at` where this body can stand, held in: `at` itself on open ground
func within(at: Vector3) -> Vector3:
	return fence.call(at) if fence.is_valid() else at


## how far this body goes toward somebody past a person's, standing `at` a place: a beast's nose, its flank (0 for a
## person, and for a rider: riders keep their own order). `to`: the place it would face there; null, as it faces now
func bulk(at: Vector3, toward: Vector3, to: Variant = null) -> float:
	var c := body as KCombatCreature
	if c == null or c.girth > 0.0:
		return 0.0
	return c.bulk(at, c.yaw if to == null else atan2((to as Vector3).x - at.x, (to as Vector3).z - at.z), toward)


## this place, for one who would face `to` there, is within elbow room of where a comrade stands ...
func _by(at: Vector3, o: KCombatAI, to: Variant = null) -> bool:
	return _flat(at, o.pos()) < ELBOW_M + bulk(at, o.pos(), to) + o.bulk(o.pos(), at)


## ... or of where it means to stand
func _bespoke(at: Vector3, o: KCombatAI, to: Variant = null) -> bool:
	if o.spot == null:
		return false
	var os: Vector3 = o.spot
	return _flat(at, os) < ELBOW_M + bulk(at, os, to) + o.bulk(os, at, o.target.pos() if o.target != null else null)


## a comrade stands, or means to stand, within elbow room of this place
func _crowded(at: Vector3, everyone: Array) -> bool:
	for o_v: Variant in everyone:
		var o := o_v as KCombatAI
		if o == null or o == self or o.out or o.side != side:
			continue
		var by := _by(at, o)
		if by or _bespoke(at, o):
			# (of two who crowd each other one gives way: the one whose name sorts later)
			if not by or label > o.label or (label == o.label and get_instance_id() > o.get_instance_id()):
				return true
	return false


## where to stand to strike: `reach` from the enemy (from a beast, outside its body on that side), on its own side of him
## if no comrade has that place, else the nearest place round him that is free
func _stand_spot(enemy: KCombatAI, away: Vector3, reach: float, everyone: Array) -> Vector3:
	var ep := enemy.pos()
	for a: float in SPREAD:
		var dirn := away.rotated(Vector3.UP, a)
		var at := ep + dirn * (reach + girth_toward(enemy.body, ep + dirn))
		if not within(at).is_equal_approx(at):
			continue                          # (past what holds the fight in)
		var taken := false
		for o_v: Variant in everyone:
			var o := o_v as KCombatAI
			if o == null or o == self or o.out or o.side != side:
				continue
			if _by(at, o, ep) or _bespoke(at, o, ep):
				taken = true
				break
		if not taken:
			return at
	return ep + away * (reach + girth_toward(enemy.body, ep + away))


## a way round what its side knows to be dangerous (kparty_combat sets it: KHazardSet.path); unset, a straight line
var route: Callable = Callable()


## walked there, or run however near it is (`run`: one who flees), never past what holds the fight in
func _go(to: Vector3, run: bool = false) -> void:
	var pts: Array = [within(to)]
	if route.is_valid():
		pts = route.call(pos(), pts[0])
		if fence.is_valid():
			pts = pts.map(func(p: Variant) -> Vector3: return within(p as Vector3))
	body.call("go_to", pts)
	if run:
		body.set("_run", true)                # (a body's own rule is to run only what is far off; each go_to sets it anew)


## who it fights now: the one it was ordered onto while that one stands; else the nearest enemy in notice (of its post,
## if it holds one), keeping the one it has unless another is clearly nearer
## does it notice `o`, `d` metres off: one walking openly within AGGRO_M; one sneaking within AGGRO_M shrunk by how hidden
## it is ((1 - hidden)^1.5), how dark it stands (0.35 of it on a moonless night), whether it is behind (0.45), and grown by
## its own perception (0.8..1.2); never less than 0.5 m. Struck by o (unseen or not), o striking near, or noticed once, it knows o for the rest of the fight
func notices(o: KCombatAI, d: float) -> bool:
	if aware.has(o):
		return true
	var R := notice_m(o)
	var loud := o.brain != null and o.brain.state in [KCombatBrain.State.WINDUP, KCombatBrain.State.ACTIVE] and d < AGGRO_M * 0.5
	if d <= maxf(R, 0.5) or loud:                      # (bumped into, anyone is felt)
		aware[o] = true
		return true
	return false


## how near `o` must come before it is noticed, metres
func notice_m(o: KCombatAI) -> float:
	if o.brain == null or o.brain.stats == null or not o.brain.stats.sneaking:
		return AGGRO_M
	var hid := o.brain.stats.hidden_k()
	var lit := 1.0
	if light_fn.is_valid():
		lit = clampf(float(light_fn.call(o.pos())), 0.0, 1.0)
	var perc := 0.8 + clampf(brain.stats.perception if brain != null and brain.stats != null else 50.0, 0.0, 100.0) * 0.004
	var R := AGGRO_M * pow(1.0 - hid, 1.5) * (0.35 + 0.65 * lit) * perc
	if body != null:
		var p := pos()
		var q := o.pos()
		if absf(angle_difference(float(body.get("yaw")), atan2(q.x - p.x, q.z - p.z))) > deg_to_rad(110.0):
			R *= 0.45                     # (behind it)
	return R


func _pick_target(everyone: Array) -> KCombatAI:
	if ordered != null:
		if not ordered.out:
			return ordered
		ordered = null
	# one of side "neutral" goes for nobody of itself, and nobody goes for it unless sent (an order): struck, it takes a
	# side (its host's doing)
	if side == "neutral":
		return null
	var from := pos()
	var best: KCombatAI = null
	var best_d := 1e9
	for o_v: Variant in everyone:
		var o := o_v as KCombatAI
		if o == null or o == self or o.out or o.side == side or o.side == "neutral":
			continue
		var d := o.off_from(from)
		if post != null:
			if o.off_from(post as Vector3) - bulk(from, o.pos()) > HOLD_LEASH:
				continue
		elif (d > AGGRO_M and not fence.is_valid()) or not notices(o, d):          # (shut in together, nobody is lost sight of)
			continue
		elif o.brain != null and o.brain.stats != null and o.brain.stats.routed and d > LET_GO_M and not fence.is_valid():
			continue                          # (one that runs is let go once out of reach, where there is anywhere to run)
		# (in a dust storm or fog it notices nobody past what it can see: KHazardSet.sight)
		if brain != null and brain.stats != null and d > brain.stats.status.sight_m:
			continue
		if o == target:
			d -= SWITCH_M
		if d < best_d:
			best_d = d
			best = o
	return best


## the strike it means to throw next: one it knows, not the one it just threw if it has another, a heavier one more
## likely against an enemy whose guard is nearly gone
func _choose(at: KCombatAI) -> Dictionary:
	var ms := moves()
	if ms.is_empty():
		return {}
	var shaken := at.brain.stats != null and at.brain.stats.poise < at.brain.stats.max_poise * 0.4
	var weights: Array = []
	var total := 0.0
	for l: Dictionary in ms:
		var w := 1.0
		if prefer_zone != "":
			# told where to strike, it favours what goes there of itself, and leaves what cannot be turned to it
			var stretch := KCombatLinks.aim_stretch(l, prefer_zone)
			w *= 0.15 if stretch > KCombatLinks.AIM_STRETCH_MAX else 1.0 / (0.35 + stretch * 3.0)
		if String(l["attack"]) == last_attack and ms.size() > 1:
			w *= 0.3
		if shaken and float(l.get("poise_dmg", 0.0)) >= 25.0:
			w *= 1.6
		if float(l.get("focus_cost", 0.0)) > (brain.stats.focus if brain.stats != null else 0.0):
			w = 0.0
		weights.append(w)
		total += w
	if total <= 0.0:
		return ms[0]
	var r := _rng.randf() * total
	for i in range(ms.size()):
		r -= float(weights[i])
		if r <= 0.0:
			return ms[i]
	return ms[ms.size() - 1]


## the strike for a blow by hand at `zone`: of those it knows that can be turned there, the lighter half or the
## heavier (`heavy`), the one that goes there most of itself, not the one just thrown if another is as good. {} if none
func pick_for_zone(zone: String, heavy: bool) -> Dictionary:
	var can: Array = []
	for l: Dictionary in moves():
		if KCombatLinks.aim_stretch(l, zone) <= KCombatLinks.AIM_STRETCH_MAX and float(l.get("focus_cost", 0.0)) <= (brain.stats.focus if brain.stats != null else 0.0):
			can.append(l)
	if can.is_empty():
		return {}
	var dmgs: Array = []
	for l2: Dictionary in can:
		dmgs.append(float(l2.get("base_dmg", 18.0)))
	dmgs.sort()
	var mid := float(dmgs[dmgs.size() / 2])
	var best := {}
	var best_cost := 1e9
	for l3: Dictionary in can:
		var is_heavy := float(l3.get("base_dmg", 18.0)) >= mid and can.size() > 1
		var cost := KCombatLinks.aim_stretch(l3, zone) * 2.0
		cost += 0.0 if is_heavy == heavy else 1.0
		cost += 0.5 if String(l3["attack"]) == last_attack else 0.0
		# (of two as good, the quicker for a light blow, the harder for a heavy one)
		cost += (float(l3.get("hit_t", 0.4)) * 0.2) if not heavy else (-float(l3.get("base_dmg", 18.0)) * 0.004)
		if cost < best_cost:
			best_cost = cost
			best = l3
	return best


## the breath between strikes: shorter for the quick and the aggressive, longer for one on its guard
func _pause() -> float:
	var p := 0.45 + _rng.randf() * 0.65
	var dex := brain.stats.dexterity if brain.stats != null else 60.0
	p *= clampf(1.35 - dex / 200.0, 0.75, 1.3)
	match brain.stance:
		KCombatBrain.Stance.AGGRESSIVE:
			p *= 0.65
		KCombatBrain.Stance.GUARD:
			p *= 1.4
	if brain.stats != null:
		p *= KCombatMorale.hesitation(brain.stats)          # (shaken, breaking: it hangs back between blows)
	return p


## routed: away from the nearest foe, striking at nothing, until none is within SAFE_M; then it stands again. Shut in with
## them it can never get that far: it runs for the place at the edge furthest from its foes, and there it turns at bay (one of
## a broken band gives up there: KPartyCombat._step_morale)
func _flee(dt: float, everyone: Array) -> void:
	if target != null and target.brain != null:
		(brain.director as KCombatDirector).release_slot(brain, target.brain)
	target = null
	_next = {}
	spot = null
	var near: KCombatAI = null
	var nd := INF
	for o_v: Variant in everyone:
		var o := o_v as KCombatAI
		if o == self or o.out or o.side == side or o.body == null:
			continue
		var d := o.off_from(pos())
		if d < nd:
			nd = d
			near = o
	if near == null or nd > KCombatMorale.SAFE_M:
		body.call("stop")
		KCombatMorale.recover(brain.stats)
		return
	if fence.is_valid():
		if bay == null:
			bay = _furthest_edge(everyone)
			_ran = 0.0
		_ran += dt
		at_bay = _flat(pos(), bay as Vector3) <= 0.3 or _ran > BAY_S
		if at_bay:
			body.call("stop")
			KCombatMorale.recover(brain.stats)
		elif (body.get("path") as Array).is_empty():
			_go(bay as Vector3, true)
		return
	_repath -= dt
	if _repath <= 0.0 or (body.get("path") as Array).is_empty():
		_repath = 0.5
		var away := pos() - near.pos()
		away.y = 0.0
		away = away.normalized() if away.length() > 0.01 else Vector3(0.0, 0.0, 1.0)
		_go(pos() + away * 8.0)


## the place at the edge of what holds the fight in that is furthest from the nearest foe to it, the way there passing none of
## them within reach (nor nearer than it already is)
func _furthest_edge(everyone: Array) -> Vector3:
	var from := pos()
	var best := within(from)
	var best_s := -INF
	for i in range(24):
		var q := within(from + Vector3(FAR_M, 0.0, 0.0).rotated(Vector3.UP, TAU * float(i) / 24.0))
		var s := INF
		for o_v: Variant in everyone:
			var o := o_v as KCombatAI
			if o == null or o == self or o.out or o.side == side or o.side == "neutral" or o.body == null:
				continue
			var by := Geometry2D.get_closest_point_to_segment(Vector2(o.pos().x, o.pos().z), Vector2(from.x, from.z), Vector2(q.x, q.z))
			var past := minf(0.0, o.off_from(Vector3(by.x, 0.0, by.y)) - minf(o.off_from(from), LET_GO_M))
			s = minf(s, o.off_from(q) + 20.0 * past)
		if s > best_s:
			best_s = s
			best = q
	return best


## turn the body toward a place; returns how far off it still faces, radians
func _face(at: Vector3, dt: float, rate: float) -> float:
	var p := pos()
	var want := atan2(at.x - p.x, at.z - p.z)
	var yaw := lerp_angle(float(body.get("yaw")), want, clampf(dt * rate, 0.0, 1.0))
	body.set("yaw", yaw)
	body.rotation = Vector3(0.0, yaw, 0.0)
	return absf(angle_difference(yaw, want))


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
