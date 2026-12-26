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

## sense.notice_m (the Sim master's ruling 2026-12-04, ledger godot-notice-14m: one sight for fights and crime), from the
## registry through KGamePace; the ruled value stands until kparams.gd is on this line
static var AGGRO_M: float = float(KGamePace.read("sense.notice_m", 14.0))   # how far off an enemy is noticed
const HOLD_LEASH := 4.5          # how far from its post one who holds will go to fight
const REACH_TOL := 0.22          # how near its strike's own distance it must stand to throw it
const TOO_CLOSE := 0.45          # nearer than its strike's distance by this, it steps back
const STANDOFF_M := 2.6          # where it waits when its enemy has no room for another attacker
const SWITCH_M := 1.5            # a nearer enemy takes over only if nearer by this
const ELBOW_M := 1.0             # how much room it leaves a comrade
const SPREAD := [0.0, 0.7, -0.7, 1.4, -1.4, 2.1, -2.1, PI]   # round its enemy, radians off its own line, tried in turn
const FACE_RATE := 12.0
const Room := preload("res://krator/combat/kbody_room.gd")
const BESIDE_M := 0.2            # in a solid fight: what is left clear between a beast's place and a comrade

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
var last_attack := ""
var attacks := 0                 # strikes it has thrown
var _rng := RandomNumberGenerator.new()
var _think := 0.5                # seconds before it may strike again
var _repath := 0.0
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
	_rng.seed = hash("%s|%s|%s" % [p_side, p_label, p_style])
	_think = 0.35 + _rng.randf() * 0.5
	return self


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
	_think = maxf(0.0, _think - dt)
	if marching:
		var there := post as Vector3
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
		if post != null and _flat(pos(), post as Vector3) > 0.8 and (body.get("path") as Array).is_empty():
			_go(post as Vector3)
		return
	if _next.is_empty():
		_next = _choose(target)
		if _next.is_empty():
			return
	var room := dir.has_slot(brain, target.brain) or dir.active_slot_count(target.brain) < dir.get_defender_max_slots(target.brain)
	var stand := (float(_next.get("dist_m", 1.1)) if room else STANDOFF_M) + girth_of(body) + girth_of(target.body)
	var tp := target.pos()
	var to := Vector3(tp.x - pos().x, 0.0, tp.z - pos().z)
	var d := to.length()
	if solid:
		stand = reach_of(body, float(_next.get("dist_m", 1.1))) if room else STANDOFF_M
		d = _apart(target)
	# (a beast steps back between its blows, and strikes from too near when it is ready to. One with the longer reach would otherwise back
	# away for ever from one that has to come closer than it lets it)
	var ready := body is KCombatCreature and not solid and room and _think <= 0.0
	var rooted := brain.stats != null and brain.stats.status.rooted()
	if rooted:
		body.call("stop")                     # (held: it strikes what is in reach, and walks nowhere)
		if d > stand + REACH_TOL:
			_face(tp, dt, FACE_RATE)
			return
	elif d > stand + REACH_TOL or (d < stand - TOO_CLOSE and not ready) or _crowded(pos(), everyone):
		_repath -= dt
		if _repath <= 0.0 or (body.get("path") as Array).is_empty():
			_repath = 0.25
			var away := (-to / to.length()) if to.length() > 0.01 else Vector3(0.0, 0.0, 1.0)
			spot = _stand_spot(tp, away, stand, everyone)
			_go(spot as Vector3)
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


## how far past a strike's own distance a body keeps others off: a ridden beast's (krator/party/kmount.gd), 0 on foot
static func girth_of(b: Object) -> float:
	if b == null or not is_instance_valid(b) or not ("girth" in b):
		return 0.0
	return float(b.get("girth"))


## set, nobody in its fight stands in anybody else (krator/party/kparty_combat.gd `solid`): how far off one is, and where to stand, go by
## the bodies as they are drawn, not from middle to middle
var solid := false


## how far off another is, counted as two men are, from middle to middle: a beast, by what is clear between the two once it has turned to it.
## (As it stands it may be turned any way: it walked there. Out of reach by that, it would wait at its own mark for ever, and never turn)
func _apart(o: KCombatAI) -> float:
	if not solid:
		return _flat(pos(), o.pos())
	return float(Room.gap(Room.there(body, pos(), _yaw_to(pos(), o.pos())), Room.of(o.body))["m"]) + Room.MAN_R * 2.0


static func _yaw_to(from: Vector3, to: Vector3) -> float:
	return atan2(to.x - from.x, to.z - from.z)


## a strike's distance counted the same way. (A beast's is given from its own middle: out to its front, and what it strikes with)
static func reach_of(b: Node3D, dist_m: float) -> float:
	if b is KCombatCreature:
		return dist_m - float((b as KCombatCreature).spec["front"]) + Room.MAN_R
	return dist_m


## how far apart the middles of two are, the one off the other along `away`, when it stands `reach` off (counted as two men are), facing it
static func between(b: Node3D, enemy: Node3D, enemy_at: Vector3, away: Vector3, reach: float) -> float:
	var own := (b as KCombatCreature).drawn_box().end.z if b is KCombatCreature else Room.MAN_R
	return Room.edge(Room.of(enemy), Vector2(enemy_at.x, enemy_at.z), Vector2(away.x, away.z), reach - Room.MAN_R) + own - Room.MAN_R


## a comrade is, or means to be, in the way of one who stands at this place turned `yaw`
func _in_way(o: KCombatAI, at: Vector3, yaw: float, clear: float) -> bool:
	if not (body is KCombatCreature or o.body is KCombatCreature):
		return _flat(at, o.pos()) < ELBOW_M or (o.spot != null and _flat(at, o.spot as Vector3) < ELBOW_M)
	var mine := Room.there(body, at, yaw)
	if float(Room.gap(mine, Room.of(o.body))["m"]) < clear:
		return true
	if o.spot == null or o.target == null:
		return false
	return float(Room.gap(mine, Room.there(o.body, o.spot as Vector3, _yaw_to(o.spot as Vector3, o.target.pos())))["m"]) < clear


## a comrade stands, or means to stand, within elbow room of this place
func _crowded(at: Vector3, everyone: Array) -> bool:
	for o_v: Variant in everyone:
		var o := o_v as KCombatAI
		if o == null or o == self or o.out or o.side != side:
			continue
		if solid and (body is KCombatCreature or o.body is KCombatCreature):
			if _in_way(o, at, float(body.get("yaw")), 0.0) and (label > o.label or (label == o.label and get_instance_id() > o.get_instance_id())):
				return true
			continue
		if _flat(at, o.pos()) < ELBOW_M or (o.spot != null and _flat(at, o.spot as Vector3) < ELBOW_M):
			# (of two who crowd each other one gives way: the one whose name sorts later)
			if _flat(at, o.pos()) >= ELBOW_M or label > o.label or (label == o.label and get_instance_id() > o.get_instance_id()):
				return true
	return false


## where to stand to strike: `reach` from the enemy, on its own side of him if no comrade has that place, else the
## nearest place round him that is free
func _stand_spot(enemy: Vector3, away: Vector3, reach: float, everyone: Array) -> Vector3:
	for a: float in SPREAD:
		var by := away.rotated(Vector3.UP, a)
		var at := enemy + by * (between(body, target.body, enemy, by, reach) if solid else reach)
		if _flat(at, _within(at)) > 0.01:
			continue                              # (out of bounds: it goes round its enemy, not back over the edge)
		var taken := false
		for o_v: Variant in everyone:
			var o := o_v as KCombatAI
			if o == null or o == self or o.out or o.side != side:
				continue
			if _in_way(o, at, atan2(-by.x, -by.z), BESIDE_M) if solid else (_flat(at, o.pos()) < ELBOW_M or (o.spot != null and _flat(at, o.spot as Vector3) < ELBOW_M)):
				taken = true
				break
		if not taken:
			return at
	return _within(enemy + away * (between(body, target.body, enemy, away, reach) if solid else reach))


## the bounds of its fight, which it does not step out of of itself (the arena's fighting circle): (at: Vector3) -> Vector3, the
## nearest place within them; unset, it stands where it likes
var bounds: Callable = Callable()


func _within(at: Vector3) -> Vector3:
	return bounds.call(at) if bounds.is_valid() else at


## a way round what its side knows to be dangerous (kparty_combat sets it: KHazardSet.path); unset, a straight line
var route: Callable = Callable()


func _go(to: Vector3) -> void:
	var pts: Array = [to]
	if route.is_valid():
		pts = route.call(pos(), to)
	body.call("go_to", pts)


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
		var d := _apart(o)
		if post != null:
			if _flat(post as Vector3, o.pos()) > HOLD_LEASH:
				continue
		elif d > AGGRO_M or not notices(o, d):
			continue
		elif o.brain != null and o.brain.stats != null and o.brain.stats.routed and d > 1.6:
			continue                          # (one that runs is let go once out of reach)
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


## routed: away from the nearest foe, striking at nothing, until none is within SAFE_M; then it stands again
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
		var d := _flat(pos(), o.pos())
		if d < nd:
			nd = d
			near = o
	if near == null or nd > KCombatMorale.SAFE_M:
		body.call("stop")
		KCombatMorale.recover(brain.stats)
		return
	_repath -= dt
	if _repath <= 0.0 or (body.get("path") as Array).is_empty():
		_repath = 0.5
		var away := pos() - near.pos()
		away.y = 0.0
		away = away.normalized() if away.length() > 0.01 else Vector3(0.0, 0.0, 1.0)
		_go(pos() + away * 8.0)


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
