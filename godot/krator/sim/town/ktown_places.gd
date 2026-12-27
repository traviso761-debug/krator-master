extends RefCounted
## ktown_places.gd -- a spot of one's own at a place, so that no two people stand on one. A place has its spots (p["spots"], points on the
## ground (x, z)) and who holds which (p["taken"], {the spot's number: who}), as Esper's places have them. The host puts the spots of those who
## work there first, and lets those who come for company claim from behind them. Nobody is moved or drawn.
##
##   when somebody is sent to a place:       var spot := places.claim(who, p, first)     Vector2.INF: there is none to be had
##   when they are sent where none is held:  places.leave(who)
##
## and to lay the spots people meet at, KTownPlaces.rounds([[x, z, how many], ...]): standing in rounds, they face one another.

const PACE := 1.15          # metres between two people next to one another in a round
const TURN := 2.39996       # from one round to the next, so that no two are turned alike

var _has := {}              # who -> [the place's "taken", the number of the spot]


## a spot of place `p` for `who`, of those numbered from `first` on: the one they have already, or the first that is free. INF when all are
## taken; they then keep what they had, here or elsewhere
func claim(who: String, p: Dictionary, first: int = 0) -> Vector2:
	var has: Array = _has.get(who, [])
	if not has.is_empty() and is_same(has[0], p["taken"]) and has[1] >= first:
		return p["spots"][has[1]]
	var k := _free(p, first)
	if k < 0:
		return Vector2.INF
	leave(who)
	p["taken"][k] = who
	_has[who] = [p["taken"], k]
	return p["spots"][k]


func leave(who: String) -> void:
	if _has.has(who):
		(_has[who][0] as Dictionary).erase(_has[who][1])
		_has.erase(who)


## whether somebody who comes now finds a spot at `p`, from number `first` on
func room(p: Dictionary, first: int = 0) -> bool:
	return _free(p, first) >= 0


func _free(p: Dictionary, first: int) -> int:
	for k in range(first, (p["spots"] as Array).size()):
		if not (p["taken"] as Dictionary).has(k):
			return k
	return -1


## the spots of people who stand in rounds and talk, each round [x, z, how many, two at the least], one round after another
static func rounds(them: Array) -> Array:
	var out: Array = []
	for g in them.size():
		var n: int = them[g][2]
		for k in n:
			out.append(Vector2(them[g][0], them[g][1]) + Vector2.from_angle(g * TURN + TAU * k / n) * PACE * 0.5 / sin(PI / n))
	return out
