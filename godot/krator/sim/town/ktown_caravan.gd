extends RefCounted
## How a town's caravan goes to and fro on its road: at either end it stops, its beasts turn round on the spot, and it goes back. `cv` is one of
## the "convoys" of a town's sim layer: "poly", "cum" and "len" are its road, "units" its beasts, "gap" metres one behind the other, "head_s" how far
## along the first is, "dir" which way it goes (1 or -1), "ends" how far along the first is when they turn (x: near the start, y: near the end), and
## "turn" how many game minutes they still need to. Plain data; nothing here touches a node.

const TURN_MIN := 2.0       # they turn round in so many game minutes: six seconds at the pace of 1x
const HALF_M := 3.0         # half the length of a beast, from where it stands in front to where it stands behind


## `dt_m` game minutes on. True when it has just come to an end of its road
static func walk(cv: Dictionary, m_per_min: float, dt_m: float) -> bool:
	var still: float = minf(cv["turn"], dt_m)
	cv["turn"] -= still
	cv["head_s"] += cv["dir"] * m_per_min * (dt_m - still)
	var end: float = cv["ends"].y if cv["dir"] > 0.0 else cv["ends"].x
	if (cv["head_s"] - end) * cv["dir"] < 0.0:
		return false
	cv["head_s"] = end
	cv["dir"] = -cv["dir"]
	cv["turn"] = TURN_MIN
	return true


## which way a beast looks where the road leads along `way`
static func yaw(cv: Dictionary, way: Vector2) -> float:
	return atan2(way.x * cv["dir"], way.y * cv["dir"]) + PI * smoothstep(0.0, 1.0, cv["turn"] / TURN_MIN)


## where on its road the beast is that has come `s` metres along it, and which way the road leads there. The ends of its body are on the road and it is
## halfway between them: so it swings through a bend over its own length, and passes a little inside of it
static func at(cv: Dictionary, s: float) -> Dictionary:
	var half: float = clampf(minf(s, cv["len"] - s), 0.05, HALF_M)
	var ahead := _on_road(cv, s + half)
	var behind := _on_road(cv, s - half)
	return {"pos": (ahead + behind) / 2.0, "dir": (ahead - behind).normalized()}


static func _on_road(cv: Dictionary, s: float) -> Vector2:
	var poly: PackedVector2Array = cv["poly"]
	var cum: PackedFloat32Array = cv["cum"]
	var i := clampi(cum.bsearch(s), 1, cum.size() - 1)
	return poly[i - 1].move_toward(poly[i], maxf(0.0, s - cum[i - 1]))


## where its beasts are when they turn
static func turn_spots(cv: Dictionary) -> PackedVector2Array:
	var spots := PackedVector2Array()
	for head: float in [cv["ends"].x, cv["ends"].y]:
		for u: int in cv["units"].size():
			spots.append(at(cv, clampf(head - u * cv["gap"], 0.0, cv["len"]))["pos"])
	return spots
