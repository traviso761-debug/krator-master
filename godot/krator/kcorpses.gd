extends RefCounted
## The dead, as plain records (no drawing, no scene: a host draws them and moves them). A body lies where it fell
## until someone takes it away, or until it is gone of itself: three days of game time (DECAY_MIN), unless it has been
## preserved in some fashion (salted, embalmed, kept cold), when it keeps.
##
## A settlement takes away the bodies on its own ground (KCorpses only keeps the record; the host's sim sends the
## bearers): its own and the neutral dead are buried with a funeral, an enemy's body goes in the mass grave.
##
## A record: {id, who, side ("friend" | "neutral" | "enemy", from the settlement's view), pos (Vector3), yaw,
##   died (game minutes), preserved ("" or how), state, by (the bearers' ids), dest, t_state, of (whose record: a
##   citizen id, a raider's id)}
## states: lying -> fetching (the bearers on their way) -> borne -> laid_out (at the burial ground, the funeral to
##   come) -> buried; borne -> dumped (the mass grave); lying -> gone (rotted away, unpreserved, after DECAY_MIN)

const DECAY_MIN := 3.0 * 1440.0                 # three days
const PRESERVE := {"salted": "salted (2 salt)", "embalmed": "embalmed", "cold": "kept cold"}

var dead: Dictionary = {}                       # id -> record
var order: Array = []                           # ids, oldest first
var _n := 0


## one more body: -> its id
func add(who: String, side: String, pos: Vector3, yaw: float, died_min: float, of: String = "") -> String:
	_n += 1
	var id := "corpse.%d" % _n
	dead[id] = {"id": id, "who": who, "side": side if side in ["friend", "neutral", "enemy"] else "neutral", "pos": pos, "yaw": yaw,
		"died": died_min, "preserved": "", "state": "lying", "by": [], "dest": "", "t_state": died_min, "of": of}
	order.append(id)
	return id


func get_rec(id: String) -> Dictionary:
	return dead.get(id, {})


## kept from rotting: `how` one of PRESERVE's keys (or any word a host has a way for)
func preserve(id: String, how: String) -> bool:
	var r: Dictionary = dead.get(id, {})
	if r.is_empty() or str(r["state"]) in ["buried", "dumped", "gone"] or str(r["preserved"]) != "":
		return false
	r["preserved"] = how
	return true


func set_state(id: String, state: String, now_min: float) -> void:
	var r: Dictionary = dead.get(id, {})
	if r.is_empty():
		return
	r["state"] = state
	r["t_state"] = now_min


## still to be seen (a figure to draw): lying, on the way, or laid out for the funeral
func present(r: Dictionary) -> bool:
	return str(r["state"]) in ["lying", "fetching", "borne", "laid_out"]


## the ones not yet taken away, nearest first, within `reach` of `at` (Vector2: x, z)
func lying_near(at: Vector2, reach: float) -> Array:
	var out: Array = []
	for id: String in order:
		var r: Dictionary = dead[id]
		if str(r["state"]) != "lying":
			continue
		var p: Vector3 = r["pos"]
		var d := Vector2(p.x, p.z).distance_to(at)
		if d <= reach:
			out.append([d, id])
	out.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return out.map(func(x: Array) -> String: return str(x[1]))


## the clock moved on: the unpreserved left lying DECAY_MIN are gone. -> the ids that went
func tick(now_min: float) -> Array:
	var gone: Array = []
	for id: String in order:
		var r: Dictionary = dead[id]
		if str(r["state"]) == "lying" and str(r["preserved"]) == "" and now_min - float(r["died"]) >= DECAY_MIN:
			r["state"] = "gone"
			r["t_state"] = now_min
			gone.append(id)
	return gone


## how long until it is gone (minutes; INF when it keeps or is already away)
func left_min(id: String, now_min: float) -> float:
	var r: Dictionary = dead.get(id, {})
	if r.is_empty() or str(r["state"]) != "lying" or str(r["preserved"]) != "":
		return INF
	return maxf(0.0, DECAY_MIN - (now_min - float(r["died"])))


func counts() -> Dictionary:
	var c := {}
	for id: String in order:
		var s := str((dead[id] as Dictionary)["state"])
		c[s] = int(c.get(s, 0)) + 1
	return c
