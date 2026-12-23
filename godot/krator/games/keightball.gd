extends RefCounted
## EIGHT-BALL at Archie's (openworld/PLAN-YUNI-CITY.md section 8; 2026-12-23): the rules and the table's physics as plain
## data, no nodes, so a test can play whole games headless and KPoolTable (krator/games/kpool_table.gd) draws it.
##   const KEightBall := preload("res://krator/games/keightball.gd")
##   var g := KEightBall.new(seed)          # racked: fifteen balls in the triangle, the cue ball behind the head string
##   g.shoot(angle, power)                  # angle in radians on the table (0 = toward the foot rail), power 0..1
##   while g.moving: g.step(1.0 / 60.0)     # or g.run_to_rest(): the shot's result {potted, foul, why, turn_kept, ...}
##   var s := g.ai_shot()                   # the house player's choice {angle, power} (a ghost-ball aim at a clear pot)
## Table frame: x along the length (-W/2 head .. +W/2 foot), y across; metres; the playing surface inside the cushions.
## Rules (house rules of Archie's, after the common eight-ball): the table is open until a player pots a ball of a group
## on a legal shot; a foul (the cue ball potted, no ball struck, or the first ball struck not the shooter's) gives the
## other player the cue ball at the head spot; potting the eight before your group is cleared, or with a foul, loses;
## potting it clean after your group wins. Potting one of your own keeps the turn.

const W := 2.54
const D := 1.27
const R := 0.028575                    # ball radius (57.15 mm balls)
const POCKET_CORNER := 0.062           # capture radius at a corner pocket's mouth centre
const POCKET_SIDE := 0.066
const ROLL_DECEL := 0.22               # m/s^2: the cloth's rolling resistance
const CUSHION_E := 0.78                # the cushions' restitution
const BALL_E := 0.95                   # ball-on-ball restitution
const MAX_SPEED := 6.5                 # m/s at power 1
const SUBSTEP := 1.0 / 600.0

const SOLIDS := [1, 2, 3, 4, 5, 6, 7]
const STRIPES := [9, 10, 11, 12, 13, 14, 15]

var rng := RandomNumberGenerator.new()
var pos: Array[Vector2] = []           # 0 = the cue ball, 1..15 numbered balls
var vel: Array[Vector2] = []
var on_table: Array[bool] = []
var moving := false
var turn := 0                          # 0 or 1: whose shot
var group: Array[String] = ["", ""]    # "" open, "solids" or "stripes"
var winner := -1
var shots := 0
var broken := false
var last: Dictionary = {}              # the last shot's result
# this shot's record, filled while the balls move
var _first_hit := -1
var _potted_now: Array[int] = []
var _cushions := 0


func _init(seed_v: int = 1) -> void:
	rng.seed = seed_v
	rack()


static func pockets() -> Array[Vector2]:
	return [Vector2(-W / 2, -D / 2), Vector2(0.0, -D / 2 - 0.012), Vector2(W / 2, -D / 2),
			Vector2(-W / 2, D / 2), Vector2(0.0, D / 2 + 0.012), Vector2(W / 2, D / 2)]


static func pocket_r(i: int) -> float:
	return POCKET_SIDE if i == 1 or i == 4 else POCKET_CORNER


static func group_of(n: int) -> String:
	if n >= 1 and n <= 7:
		return "solids"
	if n >= 9 and n <= 15:
		return "stripes"
	return "eight" if n == 8 else "cue"


## fifteen balls in the triangle (apex on the foot spot, the eight in the middle of the third row, a solid and a stripe in
## the back corners, the rest shuffled by the seed), the cue ball on the head spot
func rack() -> void:
	pos.clear()
	vel.clear()
	on_table.clear()
	for i in 16:
		pos.append(Vector2.ZERO)
		vel.append(Vector2.ZERO)
		on_table.append(true)
	var rest: Array[int] = []
	for n in range(2, 16):
		if n != 8:
			rest.append(n)
	# a solid and a stripe for the back corners, the rest shuffled
	var corner_s: int = rest[rng.randi_range(0, 5)]   # one of 2..7
	rest.erase(corner_s)
	var stripes_left: Array[int] = []
	for n in rest:
		if n >= 9:
			stripes_left.append(n)
	var corner_t: int = stripes_left[rng.randi_range(0, stripes_left.size() - 1)]
	rest.erase(corner_t)
	for i in range(rest.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t := rest[i]
		rest[i] = rest[j]
		rest[j] = t
	var foot := Vector2(W / 4.0, 0.0)
	var gap := 2.0 * R + 0.0004
	var order: Array[int] = []
	var k := 0
	for row in 5:
		for c in row + 1:
			var n := -1
			if row == 0:
				n = 1
			elif row == 2 and c == 1:
				n = 8
			elif row == 4 and c == 0:
				n = corner_s
			elif row == 4 and c == 4:
				n = corner_t
			else:
				n = rest[k]
				k += 1
			order.append(n)
			pos[n] = foot + Vector2(row * gap * 0.8660254, (c - row / 2.0) * gap)
	pos[0] = Vector2(-W / 4.0, 0.0)
	moving = false
	turn = 0
	group = ["", ""]
	winner = -1
	shots = 0
	broken = false
	last = {}


func balls_left(g: String) -> Array[int]:
	var out: Array[int] = []
	var src: Array = SOLIDS if g == "solids" else STRIPES
	for n: int in src:
		if on_table[n]:
			out.append(n)
	return out


## the balls the shooter may legally strike first
func legal_targets(p: int = -1) -> Array[int]:
	if p < 0:
		p = turn
	var out: Array[int] = []
	if group[p] == "":
		for n in range(1, 16):
			if n != 8 and on_table[n]:
				out.append(n)
		return out
	out = balls_left(group[p])
	if out.is_empty() and on_table[8]:
		out.append(8)
	return out


func can_shoot() -> bool:
	return not moving and winner < 0


func shoot(angle: float, power: float) -> bool:
	if not can_shoot():
		return false
	power = clampf(power, 0.02, 1.0)
	vel[0] = Vector2(cos(angle), sin(angle)) * MAX_SPEED * power
	moving = true
	_first_hit = -1
	_potted_now.clear()
	_cushions = 0
	shots += 1
	return true


func step(dt: float) -> bool:
	if not moving:
		return false
	var t := 0.0
	while t < dt - 1e-9:
		var h := minf(SUBSTEP, dt - t)
		_substep(h)
		t += h
	var any := false
	for i in 16:
		if on_table[i] and vel[i].length_squared() > 1e-8:
			any = true
			break
	if not any:
		for i in 16:
			vel[i] = Vector2.ZERO
		moving = false
		last = _resolve()
	return moving


func _substep(h: float) -> void:
	var pk := pockets()
	for i in 16:
		if not on_table[i]:
			continue
		var v := vel[i]
		var sp := v.length()
		if sp <= 0.0:
			continue
		var ns := maxf(0.0, sp - ROLL_DECEL * h)
		v = v * (ns / sp) if sp > 0.0 else Vector2.ZERO
		if ns < 0.004:
			v = Vector2.ZERO
		pos[i] += v * h
		vel[i] = v
		# pockets
		for k in 6:
			if pos[i].distance_to(pk[k]) < pocket_r(k):
				on_table[i] = false
				vel[i] = Vector2.ZERO
				_potted_now.append(i)
				break
		if not on_table[i]:
			continue
		# cushions
		var lx := W / 2 - R
		var ly := D / 2 - R
		if pos[i].x > lx and vel[i].x > 0.0:
			pos[i].x = lx
			vel[i].x = -vel[i].x * CUSHION_E
			_cushions += 1
		elif pos[i].x < -lx and vel[i].x < 0.0:
			pos[i].x = -lx
			vel[i].x = -vel[i].x * CUSHION_E
			_cushions += 1
		if pos[i].y > ly and vel[i].y > 0.0:
			pos[i].y = ly
			vel[i].y = -vel[i].y * CUSHION_E
			_cushions += 1
		elif pos[i].y < -ly and vel[i].y < 0.0:
			pos[i].y = -ly
			vel[i].y = -vel[i].y * CUSHION_E
			_cushions += 1
	# ball on ball (equal masses)
	for i in 16:
		if not on_table[i]:
			continue
		for j in range(i + 1, 16):
			if not on_table[j]:
				continue
			var d := pos[j] - pos[i]
			var dist := d.length()
			if dist >= 2.0 * R or dist <= 1e-9:
				continue
			var n := d / dist
			var rv := (vel[i] - vel[j]).dot(n)
			# separate the overlap
			var push := (2.0 * R - dist) * 0.5
			pos[i] -= n * push
			pos[j] += n * push
			if rv <= 0.0:
				continue
			var imp := rv * (1.0 + BALL_E) * 0.5
			vel[i] -= n * imp
			vel[j] += n * imp
			if _first_hit < 0:
				if i == 0:
					_first_hit = j
				elif j == 0:
					_first_hit = i


## after the balls stop: fouls, groups, the eight, whose turn
func _resolve() -> Dictionary:
	var shooter := turn
	var other := 1 - turn
	var res := {"shooter": shooter, "potted": _potted_now.duplicate(), "first_hit": _first_hit, "foul": false, "why": "",
				"turn_kept": false, "won": -1, "cushions": _cushions}
	var cue_in := _potted_now.has(0)
	var eight_in := _potted_now.has(8)
	# the legal targets as the table stood when the shot was taken (the balls potted on it count as there)
	for n: int in _potted_now:
		on_table[n] = true
	var legal := legal_targets(shooter)
	for n: int in _potted_now:
		on_table[n] = false
	if cue_in:
		res["foul"] = true
		res["why"] = "scratch"
	elif _first_hit < 0:
		res["foul"] = true
		res["why"] = "no ball struck"
	elif group[shooter] != "" and not legal.has(_first_hit):
		res["foul"] = true
		res["why"] = "struck the wrong ball first"
	elif group[shooter] == "" and _first_hit == 8 and broken:
		res["foul"] = true
		res["why"] = "struck the eight first on an open table"
	var was_break := not broken
	broken = true
	if eight_in and was_break and not cue_in:
		# the eight on the break is spotted again on the foot spot; the breaker keeps the table if anything else fell
		on_table[8] = true
		pos[8] = _clear_spot(Vector2(W / 4.0, 0.0))
		_potted_now.erase(8)
		eight_in = false
		res["potted"] = _potted_now.duplicate()
		res["spotted"] = 8
	if eight_in:
		var cleared := group[shooter] != "" and balls_left(group[shooter]).is_empty()
		# the eight down with the last of the group on the same shot counts as cleared only if the group was cleared first
		winner = shooter if (cleared and not res["foul"] and _cleared_before_shot(shooter)) else other
		res["won"] = winner
		res["why"] = "the eight, clean" if winner == shooter else ("the eight early" if not res["foul"] else "the eight with a foul")
		return res
	# groups: the first ball of a group potted on a legal shot of an open table decides
	if group[shooter] == "" and not res["foul"]:
		for n: int in _potted_now:
			var g := group_of(n)
			if g == "solids" or g == "stripes":
				group[shooter] = g
				group[other] = "stripes" if g == "solids" else "solids"
				res["grouped"] = g
				break
	var own := 0
	if group[shooter] != "":
		for n: int in _potted_now:
			if group_of(n) == group[shooter]:
				own += 1
	if res["foul"]:
		turn = other
		if cue_in:
			on_table[0] = true
			pos[0] = _clear_spot(Vector2(-W / 4.0, 0.0))
			vel[0] = Vector2.ZERO
	elif own > 0:
		res["turn_kept"] = true
	else:
		turn = other
	return res


func _cleared_before_shot(p: int) -> bool:
	for n: int in _potted_now:
		if group_of(n) == group[p]:
			return false
	return true


func _clear_spot(want: Vector2) -> Vector2:
	var p := want
	for tries in 40:
		var ok := true
		for i in range(1, 16):
			if on_table[i] and pos[i].distance_to(p) < 2.2 * R:
				ok = false
				break
		if ok:
			return p
		p = want + Vector2(-0.06 * (tries + 1) * 0.5, (0.07 if tries % 2 == 0 else -0.07) * ((tries + 2) / 2))
	return p


## run the shot to rest (headless); returns its result
func run_to_rest(max_s: float = 60.0) -> Dictionary:
	var t := 0.0
	while moving and t < max_s:
		step(1.0 / 60.0)
		t += 1.0 / 60.0
	if moving:
		for i in 16:
			vel[i] = Vector2.ZERO
		moving = false
		last = _resolve()
	return last


## the house player's shot: for every legal ball and pocket, the ghost-ball aim; a shot is kept if the cue ball's path to
## the ghost and the ball's path to the pocket are clear; the easiest (smallest cut, shortest run) wins. With none clear,
## a firm shot straight at the nearest legal ball. The break is a full-power shot at the apex with a little spread.
func ai_shot(skill: float = 0.8) -> Dictionary:
	if not broken:
		var a0 := (pos[1] - pos[0]).angle() + rng.randf_range(-0.004, 0.004)
		return {"angle": a0, "power": 1.0, "target": 1, "pocket": -1}
	var best := {}
	var best_score := INF
	var pk := pockets()
	for n: int in legal_targets():
		for k in 6:
			var to_p := pk[k] - pos[n]
			var dist_bp := to_p.length()
			if dist_bp < 1e-6:
				continue
			var dir_bp := to_p / dist_bp
			var ghost := pos[n] - dir_bp * 2.0 * R
			var to_g := ghost - pos[0]
			var dist_cg := to_g.length()
			if dist_cg < 1e-6:
				continue
			var cut := absf(to_g.normalized().angle_to(dir_bp))
			if cut > 1.25:
				continue
			if not _path_clear(pos[0], ghost, [0, n]) or not _path_clear(pos[n], pk[k], [0, n]):
				continue
			var score := cut * 2.2 + dist_cg * 0.5 + dist_bp * 0.7
			if score < best_score:
				best_score = score
				var pw := clampf(0.18 + (dist_cg + dist_bp * 1.6) * 0.16 / maxf(0.35, cos(cut)), 0.2, 0.85)
				best = {"angle": to_g.angle(), "power": pw, "target": n, "pocket": k}
	if best.is_empty():
		var near := -1
		var nd := INF
		for n: int in legal_targets():
			var dd := pos[n].distance_to(pos[0])
			if dd < nd:
				nd = dd
				near = n
		if near < 0:
			return {"angle": 0.0, "power": 0.4, "target": -1, "pocket": -1}
		best = {"angle": (pos[near] - pos[0]).angle(), "power": 0.5, "target": near, "pocket": -1}
	# the hand is not perfect: a wobble that shrinks with skill
	best["angle"] = float(best["angle"]) + rng.randf_range(-1.0, 1.0) * 0.012 * (1.0 - clampf(skill, 0.0, 1.0))
	return best


func _path_clear(a: Vector2, b: Vector2, skip: Array) -> bool:
	var ab := b - a
	var L := ab.length()
	if L < 1e-6:
		return true
	var dir := ab / L
	for i in 16:
		if not on_table[i] or skip.has(i):
			continue
		var t := clampf((pos[i] - a).dot(dir), 0.0, L)
		if (a + dir * t).distance_to(pos[i]) < 2.0 * R + 0.002:
			return false
	return true


## the wager, settled through KMoney (krator/items/kmoney.gd): the stake goes from the loser's account to the winner's
static func settle(money: RefCounted, winner_acct: String, loser_acct: String, stake: int) -> int:
	if money == null or stake <= 0:
		return 0
	return int(money.call("pay", loser_acct, winner_acct, stake, "eight-ball at Archie's"))


func to_dict() -> Dictionary:
	var ps := []
	for i in 16:
		ps.append([snappedf(pos[i].x, 0.0001), snappedf(pos[i].y, 0.0001), on_table[i]])
	return {"balls": ps, "turn": turn, "group": group.duplicate(), "winner": winner, "shots": shots}
