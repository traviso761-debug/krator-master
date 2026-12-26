extends RefCounted
## How a town's caravan goes to and fro on its road: at either end it stops, its beasts turn round on the spot, and it goes back. `cv` is one of
## the "convoys" of a town's sim layer: "poly", "cum" and "len" are its road, "units" its beasts, "gap" metres one behind the other, "head_s" how far
## along the first is, "dir" which way it goes (1 or -1), "ends" how far along the first is when they turn (x: near the start, y: near the end), and
## "turn" how many game minutes they still need to. Plain data; nothing here touches a node.

const TURN_MIN := 2.0       # they turn round in so many game minutes: six seconds at the pace of 1x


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


## where its beasts are when they turn
static func turn_spots(cv: Dictionary) -> PackedVector2Array:
	var spots := PackedVector2Array()
	var poly: PackedVector2Array = cv["poly"]
	var cum: PackedFloat32Array = cv["cum"]
	for head: float in [cv["ends"].x, cv["ends"].y]:
		for u: int in cv["units"].size():
			var s := clampf(head - u * cv["gap"], 0.0, cv["len"])
			var i := clampi(cum.bsearch(s), 1, cum.size() - 1)
			spots.append(poly[i - 1].move_toward(poly[i], s - cum[i - 1]))
	return spots
