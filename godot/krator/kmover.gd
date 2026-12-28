extends RefCounted
## KMover: the one mover, the only writer of where a person, beast, cart, wagon or boat is drawn, in a town, in the open
## world and at its sites alike (RECONCILE step 2a, 2026-12-14; the owner: "this module should be able to govern
## movement in both the towns and the open world plus its various sites").
##
## A sim decides where an agent wants to be (on its way, on its bed, face to face with a partner, on a hoist's seat,
## in a cart's bay, at a camp's fire). The mover moves what is drawn toward that at the agent's own speed and never
## faster, so nothing is ever drawn jumping. A wanted spot farther than the speed allows since the last frame is gone to
## at that speed: a catch-up, counted, because a rule in the sim put the agent somewhere with no way (the fix belongs in
## that rule). A jump the game means (setting a place up, a fast-travel ride, a streamed region coming in, a body taken
## away) is `warp`, named and counted apart. Time going back (a reload, a jump to an earlier hour) is a warp too.
##
## Plain data on the agent's own dictionary (keys `mv_at`, `mv_t`, `mv_warp`, `mv_chasing`) and a `book` the caller keeps
## per world (a town's metrics, a region's): two towns, or a town inside the open world, keep their own counts. Speeds
## by kind come from KGamePace, so a caller never writes a number of its own. Nothing here touches a node.
##
##   const KMover := preload("res://krator/kmover.gd")
##   KMover.warp(c, "spawn")                                       # the next frame's spot is taken as it is
##   var r := KMover.follow(c, want, now_min, KMover.m_min("walk"), book)   # -> {pos, moving, short_m}
##   c["pos"] = r.pos                                              # what is drawn, and what the next way starts from
##   KMover.report(book)                                           # -> {catchups, catchup_m_max, catchup_m_mean, warps}

const KGamePaceRef := preload("res://krator/game_pace.gd")

## slack on a frame's reach, metres: a wander about a spot, a step about a partner, a terrain or lane snap
const SLACK_M := 1.2
## a frame's reach is speed x minutes x this (a corner cut, a lane change, a laden porter's stride)
const REACH_K := 1.25


## metres a game minute for a kind of mover: walk, porter, cart, caravan, ship; a number in m/s for anything else
static func m_min(kind: Variant) -> float:
	if kind is float or kind is int:
		return KGamePaceRef.m_per_min(float(kind))
	match str(kind):
		"porter":
			return KGamePaceRef.m_per_min(KGamePaceRef.TOWN_PORTER_MPS)
		"cart":
			return KGamePaceRef.m_per_min(KGamePaceRef.TOWN_CART_MPS)
		"caravan":
			return KGamePaceRef.m_per_min(KGamePaceRef.TOWN_CARAVAN_MPS)
		"ship":
			return KGamePaceRef.m_per_min(KGamePaceRef.TOWN_SHIP_MPS)
	return KGamePaceRef.town_m_per_min()


## the next `follow` takes the wanted spot as it is: a jump the game means (`why`: spawn, ride, stream, removed, ...)
static func warp(a: Dictionary, why: String) -> void:
	a["mv_warp"] = why


## move what is drawn of `a` toward `want` at no more than `m_per_min` metres a game minute since the last call, at
## `now_min` (game minutes). Returns {pos: the spot to draw, moving: whether it is still on its way there, short_m: how
## far short of `want` it stands}. Counts go into `book`.
static func follow(a: Dictionary, want: Vector3, now_min: float, m_per_min: float, book: Dictionary) -> Dictionary:
	var last_t: float = float(a.get("mv_t", now_min))
	if not (a.get("mv_at") is Vector3) or a.has("mv_warp") or now_min < last_t - 1e-6:
		var why: String = str(a.get("mv_warp", "first" if not (a.get("mv_at") is Vector3) else "time_back"))
		var wb: Dictionary = book.get("mv_warps", {})
		wb[why] = int(wb.get(why, 0)) + 1
		book["mv_warps"] = wb
		a.erase("mv_warp")
		a.erase("mv_chasing")
		a["mv_at"] = want
		a["mv_t"] = now_min
		return {"pos": want, "moving": false, "short_m": 0.0}
	var at: Vector3 = a["mv_at"]
	var dt: float = maxf(0.0, now_min - last_t)
	a["mv_t"] = now_min
	var d: float = at.distance_to(want)
	if d <= m_per_min * dt * REACH_K + SLACK_M:
		a["mv_at"] = want
		a.erase("mv_chasing")
		# (a move past the slack is a walk, whoever set it: a step up to a partner, another spot in the same room)
		return {"pos": want, "moving": d > SLACK_M, "short_m": 0.0}
	# farther than it could have gone: it goes there at its speed
	var step: float = m_per_min * dt
	var nxt: Vector3 = at + (want - at) * (step / d)
	a["mv_at"] = nxt
	if not bool(a.get("mv_chasing", false)):
		book["mv_catchups"] = int(book.get("mv_catchups", 0)) + 1
		book["mv_catchup_m"] = float(book.get("mv_catchup_m", 0.0)) + d
		book["mv_catchup_m_max"] = maxf(float(book.get("mv_catchup_m_max", 0.0)), d)
		var who: Array = book.get("mv_catchup_eg", [])
		if who.size() < 6:
			who.append("%s %.0f m%s" % [str(a.get("id", a.get("idx", "?"))), d, (" (" + str(a["act"]) + ")") if a.has("act") else ""])
			book["mv_catchup_eg"] = who
	a["mv_chasing"] = true
	return {"pos": nxt, "moving": true, "short_m": d - step}


## the book's counts, for a town's or a region's metrics
static func report(book: Dictionary) -> Dictionary:
	var n: int = int(book.get("mv_catchups", 0))
	return {
		"catchups": n,
		"catchup_m_max": snappedf(float(book.get("mv_catchup_m_max", 0.0)), 0.1),
		"catchup_m_mean": snappedf(float(book.get("mv_catchup_m", 0.0)) / maxf(1.0, float(n)), 0.1),
		"examples": (book.get("mv_catchup_eg", []) as Array).duplicate(),
		"warps": (book.get("mv_warps", {}) as Dictionary).duplicate(),
	}
