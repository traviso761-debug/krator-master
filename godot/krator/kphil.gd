extends RefCounted
## Traveling Phil (the owner, 2026-12-04): a wanderer after rest, drink and a good time, as a plain record a host draws.
## No nodes and no drawing here: the town rows, the highways and the player's point come in; Phil's state, his point and
## his ops log go out (the game record keeps `to_dict`).
##   - A game starts with Phil in the town or settlement nearest the player's start (`start`).
##   - Whenever he despawns he rolls: a `respawn_p` chance (33%) he turns up in the next town the player comes to (never
##     the one he went from); otherwise he is gone for good. He despawns when the player leaves his town, and at the end
##     of the walk below.
##   - A player who stays more than `linger_days` (14 game days) in Phil's town sees him set off along the nearest
##     highway (to it, then along it away from the town); once he is `abstract_m` from the player (beyond the distance
##     the crowd draws people: krator/sim_crowd.gd CULL_DIST) he despawns.
## BEHIND A SWITCH (npc.phil.on). The numbers are the params registry's `npc.phil` (krator/game_pace.gd read), these
## fallbacks until the Sim master's registry carries them: a PROPOSAL for the Sim master (HANDOFF-06.md).
##   rows:      [{id, name, pin: Vector2, mount_r}] (krator's town rows: XsTowns.table, or a host's game_towns())
##   highways:  [{id, pts: [Vector2]}] in the same frame
##   start(rows, at, day, seed) -> true when he stands in a town
##   tick(rows, highways, player, day, dt_s, walked) -> "" | "set_off" | "despawned" | "spawned" (walked: his point
##       where a host walks his figure, else INF and the record walks him at walk_mps)
##   present() -> true while a host should draw him (here, or walking out)
##   mood(day) -> "here" | "restless" | "leaving" (which talk he has)

const KGamePace := preload("res://krator/game_pace.gd")
const KNews := preload("res://krator/news.gd")
const KSimCrowd := preload("res://krator/sim_crowd.gd")

static var P: Dictionary = KGamePace.read("npc.phil", {"on": true, "respawn_p": 0.33, "linger_days": 14.0,
	"abstract_m": KSimCrowd.CULL_DIST, "walk_mps": KGamePace.WALK_MPS * 0.75, "restless_days": 10.0})

var seed := "phil"
var state := "off"                 # off | here | leaving | away (despawned, coming back) | gone (despawned for good)
var town := ""                     # the town he is in (here, leaving)
var from_town := ""                # the town he despawned from (he does not come back to it)
var pos := Vector2.INF             # his point (here: the town's pin until a host seats him at a spot)
var route: Array = []              # leaving: the points still to walk (Vector2)
var highway := ""                  # leaving: the highway he took
var despawns := 0
var met := false                   # the player has been in his town since he came
var player_town := ""
var player_since := 0.0            # the game day the player came into player_town
var ops: Array = []                # {op, day, town, ...}


static func enabled() -> bool:
	return bool(P.get("on", true))


static func town_at(rows: Array, xz: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var bd := INF
	for r_v: Variant in rows:
		var r: Dictionary = r_v
		var d := (r["pin"] as Vector2).distance_to(xz)
		if d <= float(r.get("mount_r", 600.0)) and d < bd:
			bd = d
			best = r
	return best


static func nearest_town(rows: Array, xz: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var bd := INF
	for r_v: Variant in rows:
		var r: Dictionary = r_v
		var d := (r["pin"] as Vector2).distance_to(xz)
		if d < bd:
			bd = d
			best = r
	return best


static func _row(rows: Array, id: String) -> Dictionary:
	for r_v: Variant in rows:
		if str((r_v as Dictionary).get("id", "")) == id:
			return r_v
	return {}


func start(rows: Array, at: Vector2, day: float, p_seed: String = "phil") -> bool:
	seed = p_seed
	if not enabled():
		state = "off"
		return false
	var r := nearest_town(rows, at)
	if r.is_empty():
		state = "off"
		return false
	_arrive(r, day)
	met = false
	return true


func _arrive(r: Dictionary, day: float) -> void:
	state = "here"
	town = str(r["id"])
	pos = r["pin"]
	route = []
	highway = ""
	met = player_town == town
	ops.append({"op": "spawn", "day": snappedf(day, 0.001), "town": town})


func present() -> bool:
	return state == "here" or state == "leaving"


func mood(day: float) -> String:
	if state == "leaving":
		return "leaving"
	if state == "here" and player_town == town and day - player_since > float(P.get("restless_days", 10.0)):
		return "restless"
	return "here"


## the roll on his despawn number `n`: under respawn_p he comes back
func roll(n: int) -> float:
	return float(KNews.h32("%s:despawn:%d" % [seed, n]) & 0xffffff) / float(0x1000000)


func _despawn(day: float, why: String) -> void:
	despawns += 1
	from_town = town
	var u := roll(despawns)
	var back := u < float(P.get("respawn_p", 0.33))
	state = "away" if back else "gone"
	ops.append({"op": "despawn", "day": snappedf(day, 0.001), "town": town, "why": why, "roll": snappedf(u, 0.0001), "back": back})
	town = ""
	route = []


## the walk out: to the nearest highway, then along it away from the town's pin (to its far end); with no highway,
## straight out from the pin past his point
static func leave_route(from: Vector2, pin: Vector2, highways: Array) -> Dictionary:
	var best: Dictionary = {}
	var bd := INF
	for h_v: Variant in highways:
		var h: Dictionary = h_v
		var pts: Array = h.get("pts", [])
		for i: int in range(pts.size() - 1):
			var q := Geometry2D.get_closest_point_to_segment(from, pts[i], pts[i + 1])
			var d := q.distance_to(from)
			if d < bd:
				bd = d
				best = {"id": str(h.get("id", "")), "i": i, "q": q, "pts": pts}
	if best.is_empty():
		var dir := (from - pin).normalized() if from.distance_to(pin) > 0.5 else Vector2(0.0, -1.0)
		return {"id": "", "route": [from + dir * 5000.0]}
	var pts2: Array = best["pts"]
	var i0: int = best["i"]
	var out: Array = [best["q"]]
	# which way along it: toward the end farther from the town
	if (pts2[pts2.size() - 1] as Vector2).distance_to(pin) >= (pts2[0] as Vector2).distance_to(pin):
		for j: int in range(i0 + 1, pts2.size()):
			out.append(pts2[j])
	else:
		for j: int in range(i0, -1, -1):
			out.append(pts2[j])
	return {"id": best["id"], "route": out}


func tick(rows: Array, highways: Array, player: Vector2, day: float, dt_s: float, walked: Vector2 = Vector2.INF) -> String:
	if state == "off" or state == "gone":
		return ""
	var pt: Dictionary = town_at(rows, player)
	var pid := str(pt.get("id", ""))
	if pid != player_town:
		player_town = pid
		player_since = day
	match state:
		"here":
			if player_town == town:
				met = true
				if day - player_since > float(P.get("linger_days", 14.0)):
					var r := _row(rows, town)
					var lr := leave_route(pos, r.get("pin", pos), highways)
					route = lr["route"]
					highway = str(lr["id"])
					state = "leaving"
					ops.append({"op": "set_off", "day": snappedf(day, 0.001), "town": town, "highway": highway, "stayed": snappedf(day - player_since, 0.01)})
					return "set_off"
			elif met:
				_despawn(day, "the player left")
				return "despawned"
		"leaving":
			if walked != Vector2.INF:
				pos = walked
				while not route.is_empty() and pos.distance_to(route[0]) < 2.0:
					route.pop_front()
			else:
				var go := float(P.get("walk_mps", 1.4)) * dt_s
				while go > 0.0 and not route.is_empty():
					var d := pos.distance_to(route[0])
					if d <= go:
						pos = route.pop_front()
						go -= d
					else:
						pos = pos.move_toward(route[0], go)
						go = 0.0
			if pos.distance_to(player) > float(P.get("abstract_m", 98.0)) or route.is_empty():
				_despawn(day, "past the abstract distance" if pos.distance_to(player) > float(P.get("abstract_m", 98.0)) else "the road's end")
				return "despawned"
		"away":
			if pid != "" and pid != from_town:
				_arrive(pt, day)
				return "spawned"
	return ""


func to_dict() -> Dictionary:
	var rt: Array = []
	for p_v: Variant in route:
		rt.append([snappedf((p_v as Vector2).x, 0.01), snappedf((p_v as Vector2).y, 0.01)])
	return {"seed": seed, "state": state, "town": town, "from_town": from_town,
		"pos": [] if pos == Vector2.INF else [snappedf(pos.x, 0.01), snappedf(pos.y, 0.01)], "route": rt, "highway": highway,
		"despawns": despawns, "met": met, "player_town": player_town, "player_since": player_since, "ops": ops.duplicate(true)}


func from_dict(d: Dictionary) -> void:
	seed = str(d.get("seed", "phil"))
	state = str(d.get("state", "off"))
	town = str(d.get("town", ""))
	from_town = str(d.get("from_town", ""))
	var p: Array = d.get("pos", []) if d.get("pos") is Array else []
	pos = Vector2(float(p[0]), float(p[1])) if p.size() == 2 else Vector2.INF
	route = []
	for q_v: Variant in (d.get("route", []) as Array):
		route.append(Vector2(float((q_v as Array)[0]), float((q_v as Array)[1])))
	highway = str(d.get("highway", ""))
	despawns = int(d.get("despawns", 0))
	met = bool(d.get("met", false))
	player_town = str(d.get("player_town", ""))
	player_since = float(d.get("player_since", 0.0))
	ops = (d.get("ops", []) as Array).duplicate(true)
