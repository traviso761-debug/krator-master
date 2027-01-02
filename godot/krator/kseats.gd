extends RefCounted
## Seats: where a person sits down to eat, to drink, to talk or to rest, and how a figure is put there.
##
## A room's furniture (any placed catalog piece: {key, x, y, z, ry} records, its footprint w and d and height h) is read
## for what can be sat on (benches, chairs, stools, diwans: places a sitter's width apart along the piece), what is sat
## at (tables, counters, desks) and what is sat by (hearths, braziers). Each place is a seat record, plain data keyed by
## a stable id: the point on the seat its sitter's hips rest on (world), the floor under it, the way the sitter faces
## (a backless bench faces whichever side has a table), the table in front of it and the hearth near it, and who has it.
##
##   var S := preload("res://krator/kseats.gd").new()
##   S.add_piece("hl_rus_log_bench", Vector3(x, floor_y, z), ry, Vector3(w, h, d), "room id", seat_h)   # seat_h: NAN = guessed
##   S.link()                                   # each seat's table and hearth (and a backless bench turned to its table)
##   var id := S.find("eat", near, "room id")   # the best free seat for that: at a table, near, by the fire ...
##   S.claim(id, who); S.release(who)
##   var s := S.take(who, "social", near, 6.5)  # ... or found and claimed in one, for a town's sim: {id, stand, pos, yaw}
##   var f := S.frame(id, "eat", t)             # {clip, pos, yaw, seat_h}: the figure's origin and clip t seconds after it got there
##   fig.seat_h = f["seat_h"]                   # ... and how high its seat is (in a crowd's entry: e["seat_h"], erased when it has got up)
##   var u := S.rise(id, "eat", t)              # ... and getting up again
##
## The figure's placing is measured from the seated clips themselves (tests/probe_sit_clips.gd): the chair sit (ual_sit)
## has the hips 0.62 m up and 0.27 m behind the figure's origin, the seat's top 0.48 m up; a figure stands where it will
## sit from (its origin over the same spot), turns its back to the seat, and the sit-down clip takes its hips back and
## down onto it. A higher or a lower seat does not move the figure, which would lift its feet off the floor or put them
## in it: it is told how high the seat is (KCharFigure.seat_h), and has its hips there and its feet on the floor. Only
## to sit cross-legged on a low one is all of it up on the seat. Everything here is data and arithmetic: the hosts draw
## it (krator/party/kparty_seats.gd for the party; esper/es_sim_layer.gd for a town's crowd, and KratorSimCrowd.seat_person
## for Girder's, Mav's Refuge's and Pinnacle Rock's).

const SEAT_WORDS := ["bench", "diwan", "divan", "chair", "stool", "seat", "settle", "throne", "sofa", "couch", "majlis", "pouf", "ottoman"]
const NOT_SEAT := ["alembic", "work", "tool", "loom", "carpenter", "craft", "potter", "smith", "anvil", "press", "grind", "glass", "lathe"]
const TABLE_WORDS := ["table", "counter", "desk", "bar"]
const HEARTH_WORDS := ["hearth", "brazier", "stove", "fireplace", "firepit", "tannur", "oven"]
const BACKED_WORDS := ["diwan", "divan", "chair", "throne", "sofa", "couch", "settle", "majlis"]

const PLACE_W := 0.62               # a sitter's width along a bench
const LOW_SEAT := 0.36              # a seat lower than this (a mafraj's floor cushion) is sat on cross-legged
const PLACE_W_LOW := 0.80           # ... knees out: a sitter's width along it
const CROSS_CLIP := "sit_crosslegged"
const CLIP_SEAT := 0.48             # the seated clips' seat top over the figure's feet
const HIP_OVER := 0.14              # the hip joint over the seat's top
const STAND_GAP := 0.27             # where one stands to sit down: this far in front of where the hips will rest
const TABLE_REACH := 0.95           # a table this near in front of a seat (to its nearest edge) is sat at
const HEARTH_REACH := 4.0
const SAME_FLOOR := 1.5             # the most a seat's floor may lie over or under the one who takes it (take): the next deck is 5 m up
const DOWN_CLIP := "ual_sit_down"
const DOWN_S := 1.3
const UP_CLIP := "ual_sit_up"
const UP_S := 1.0
const SWAP_S := 0.45                # the origin's shift between two seated clips whose hips lie differently
const LOW_SWAP_S := 0.5             # ... and between the floor and a low seat: about as fast as the legs fold and unfold (KCharFigure.DOWN_FADE), or the hips dip into it, or hop
const THEN := {DOWN_CLIP: "ual_sit", UP_CLIP: "idle"}      # these play once: what a figure goes on with, until it is told
## what each purpose is sat for with
const CLIPS := {"eat": "sit_drink", "drink": "sit_drink", "relax": "ual_sit", "social": "ual_sit_talk", "sit": "ual_sit", "write": "write"}
## each seated clip's hips over its own origin: (height, how far in front: - behind). The neutral man's, whose standing hips are at MAN_HIPS; a body whose clip sits lower, as the
## woman's do, is lifted up to them as it is loaded (character/kchar_tread.gd), so a new seated clip for another height of seat goes in here
const HIPS := {"ual_sit": Vector2(0.62, -0.27), "ual_sit_talk": Vector2(0.62, -0.27), "ual_sit_down": Vector2(0.62, -0.27),
	"ual_sit_up": Vector2(0.62, -0.27), "sit_drink": Vector2(0.57, 0.01), "clap_sit": Vector2(0.62, -0.05),
	"sit_crosslegged": Vector2(0.13, -0.01), "write": Vector2(0.64, -0.33)}
const ASIDE := {"write": 0.18}
const BODY := {"mpfb_male": 1.0, "mpfb_female": 0.88}
const MAN_HIPS := 1.004

const GRID_M := 16.0

var seats: Array = []               # [{id, piece, key, room, at, floor_y, h, yaw, backed, table, hearth, by}]
var tables: Array = []              # [{id, key, room, at, yaw, hu, hv, top}]
var hearths: Array = []             # [{id, key, room, at}]
var by_id := {}                     # seat id -> its record
var claims := {}                    # who -> seat id
var _by_room := {}                  # room -> Array of seat records
var _by_piece := {}                 # piece int -> Array of seat records
var _grid := {}                     # Vector2i -> Array of seat records
var _occupied := {}                 # seat id -> seat record (currently claimed seats only)
var _n := 0


## what a catalog piece is for here: "seat", "table", "hearth" or "" (by the words of its key: a barrel is not a bar)
static func kind_of(key: String) -> String:
	var words := key.to_lower().replace("-", "_").split("_")
	for w: String in NOT_SEAT:
		if words.has(w):
			return ""
	for w2: String in SEAT_WORDS:
		if words.has(w2):
			return "seat"
	for w3: String in TABLE_WORDS:
		if words.has(w3):
			return "table"
	for w4: String in HEARTH_WORDS:
		if words.has(w4):
			return "hearth"
	return ""


static func backed(key: String) -> bool:
	for w: String in BACKED_WORDS:
		if key.to_lower().contains(w):
			return true
	return false


## a seat's height from its own mesh: of the faces that look up between 0.25 and 0.7 m over the floor, the height that
## has the most area (a bench's top, a diwan's cushion; not its arm or its back). `surfaces`: mesh arrays (Mesh.ARRAY_*)
## in the piece's own frame. NAN when nothing there looks up
static func seat_height(surfaces: Array) -> float:
	var bins := {}
	for arr_v: Variant in surfaces:
		var arr: Array = arr_v
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		var nt: int = I.size() / 3 if I.size() > 0 else V.size() / 3
		for t in range(nt):
			var a: Vector3 = V[I[t * 3]] if I.size() > 0 else V[t * 3]
			var b: Vector3 = V[I[t * 3 + 1]] if I.size() > 0 else V[t * 3 + 1]
			var c: Vector3 = V[I[t * 3 + 2]] if I.size() > 0 else V[t * 3 + 2]
			var n := (b - a).cross(c - a)
			var area := n.length() * 0.5
			if area < 1e-6:
				continue
			if absf(n.normalized().y) < 0.85:
				continue
			var y := (a.y + b.y + c.y) / 3.0
			if y < 0.25 or y > 0.7:
				continue
			var k := int(round(y / 0.02))
			bins[k] = float(bins.get(k, 0.0)) + area
	var best := -1
	var ba := 0.0
	for k2: int in bins:
		if float(bins[k2]) > ba:
			ba = float(bins[k2])
			best = k2
	return float(best) * 0.02 if best >= 0 else NAN


## a placed piece: its seats, or a table, or a hearth. `at`: its origin on the floor; `dims`: (w, h, d); `seat_h` the seat's
## top over the floor (NAN: a guess from its height). -> how many seats it gave
func add_piece(key: String, at: Vector3, yaw: float, dims: Vector3, room: String = "", seat_h: float = NAN) -> int:
	var kind := kind_of(key)
	var b := Basis(Vector3.UP, yaw)
	match kind:
		"table":
			var hu := dims.x * 0.5
			var hv := dims.z * 0.5
			tables.append({"id": "table-%d" % tables.size(), "key": key, "room": room, "at": at, "yaw": yaw, "hu": hu, "hv": hv, "top": dims.y})
		"hearth":
			hearths.append({"id": "hearth-%d" % hearths.size(), "key": key, "room": room, "at": at})
		"seat":
			var bk := backed(key)
			var sh := seat_h
			if is_nan(sh):
				sh = clampf(dims.y, 0.3, 0.55) if not bk else 0.44
			var lo := sh < LOW_SEAT
			var n := maxi(1, int(floor(dims.x / (PLACE_W_LOW if lo else PLACE_W))))
			var piece := _n
			_n += 1
			# backed: the hips 0.3 m in from the front edge (a deep diwan's sitter sits forward, his feet on the floor);
			# cross-legged on a low one, deeper (his knees on the cushion)
			var v := maxf(-dims.z * 0.5 + 0.18, dims.z * 0.5 - (0.42 if lo else 0.30)) if bk else 0.0
			for i in range(n):
				var u := (float(i) + 0.5 - float(n) * 0.5) * (dims.x / float(n))
				var id := "seat-%d-%d" % [piece, i]
				var s_at := at + b * Vector3(u, sh, v)
				var rec := {"id": id, "piece": piece, "key": key, "room": room, "at": s_at, "floor_y": at.y, "h": sh,
					"yaw": yaw, "backed": bk, "table": "", "hearth": "", "by": ""}
				seats.append(rec)
				by_id[id] = rec
				(_by_room.get_or_add(room, []) as Array).append(rec)
				(_by_piece.get_or_add(piece, []) as Array).append(rec)
				var gk := Vector2i(floori(s_at.x / GRID_M), floori(s_at.z / GRID_M))
				(_grid.get_or_add(gk, []) as Array).append(rec)
			return n
	return 0


## each seat's table (the nearest in front of it, within reach of its edge: a backless bench turned to face it if it is
## behind) and its hearth (the nearest within HEARTH_REACH, in its room)
func link() -> void:
	var tables_by_room := {}
	for t_v: Variant in tables:
		var t: Dictionary = t_v
		(tables_by_room.get_or_add(str(t["room"]), []) as Array).append(t)
	var hearths_by_room := {}
	for h_v: Variant in hearths:
		var h: Dictionary = h_v
		(hearths_by_room.get_or_add(str(h["room"]), []) as Array).append(h)

	for s_v: Variant in seats:
		var s: Dictionary = s_v
		var s_rm := str(s["room"])
		var s_at: Vector3 = s["at"]
		var s_yaw := float(s["yaw"])
		var best := ""
		var bd := TABLE_REACH
		var flip := false
		var r_tables: Array = tables_by_room.get(s_rm, [])
		if not r_tables.is_empty():
			var sides := [1.0] if bool(s["backed"]) else [1.0, -1.0]
			var f_base := Vector3(sin(s_yaw), 0.0, cos(s_yaw))
			for t_v2: Variant in r_tables:
				var t2: Dictionary = t_v2
				var q := _rect_nearest(t2, s_at)
				var to := q - s_at
				to.y = 0.0
				var d := to.length()
				if d >= bd:
					continue
				var to_n := (to / d) if d >= 0.05 else Vector3.ZERO
				for side: float in sides:
					if d < 0.05 or to_n.dot(f_base * side) > 0.55:
						bd = d
						best = str(t2["id"])
						flip = side < 0.0
						break
		s["table"] = best
		if flip:
			s["yaw"] = s_yaw + PI
		var hd := HEARTH_REACH
		var r_hearths: Array = hearths_by_room.get(s_rm, [])
		for h_v2: Variant in r_hearths:
			var h2: Dictionary = h_v2
			var h_at: Vector3 = h2["at"]
			var dh := Vector2(h_at.x - s_at.x, h_at.z - s_at.z).length()
			if dh < hd:
				hd = dh
				s["hearth"] = str(h2["id"])


## the point of a table's top rectangle nearest to p (in the world, on the floor plane)
static func _rect_nearest(t: Dictionary, p: Vector3) -> Vector3:
	var b := Basis(Vector3.UP, float(t["yaw"]))
	var l := b.inverse() * (p - (t["at"] as Vector3))
	l.x = clampf(l.x, -float(t["hu"]), float(t["hu"]))
	l.z = clampf(l.z, -float(t["hv"]), float(t["hv"]))
	l.y = 0.0
	return (t["at"] as Vector3) + b * l


## nobody sits there any more: the piece stands in a road, say
func remove(id: String) -> void:
	if not by_id.has(id):
		return
	var s: Dictionary = by_id[id]
	_occupied.erase(id)
	if _by_room.has(str(s["room"])):
		(_by_room[str(s["room"])] as Array).erase(s)
	if _by_piece.has(int(s["piece"])):
		(_by_piece[int(s["piece"])] as Array).erase(s)
	var s_at: Vector3 = s["at"]
	var gk := Vector2i(floori(s_at.x / GRID_M), floori(s_at.z / GRID_M))
	if _grid.has(gk):
		(_grid[gk] as Array).erase(s)
	seats.erase(s)
	by_id.erase(id)


func is_free(id: String) -> bool:
	return by_id.has(id) and str((by_id[id] as Dictionary)["by"]) == ""


## the best free seat for a purpose ("eat", "drink", "social", "relax", "sit"), nearest `near`; in `room` when one is
## given ("" anywhere), within max_d over the ground and max_up in height (a seat a deck higher is not near: the way to it is by
## the stairs). Eating and drinking want a table in front; resting wants a back and a fire, and no table; talking wants others
## already sat near. -> its id, or ""
func find(purpose: String, near: Vector3, room: String = "", max_d: float = 60.0, max_up: float = INF) -> String:
	var best := ""
	var bs := INF
	if room != "":
		var r_arr: Array = _by_room.get(room, [])
		for s_v: Variant in r_arr:
			var s: Dictionary = s_v
			if str(s["by"]) != "":
				continue
			var at: Vector3 = s["at"]
			var d := Vector2(at.x - near.x, at.z - near.z).length()
			if d > max_d or absf(float(s["floor_y"]) - near.y) > max_up:
				continue
			var sc := _score_candidate(s, at, d, purpose)
			if sc < bs:
				bs = sc
				best = str(s["id"])
		return best

	if max_d < 256.0:
		var gx0 := floori((near.x - max_d) / GRID_M)
		var gx1 := floori((near.x + max_d) / GRID_M)
		var gz0 := floori((near.z - max_d) / GRID_M)
		var gz1 := floori((near.z + max_d) / GRID_M)
		for gz in range(gz0, gz1 + 1):
			for gx in range(gx0, gx1 + 1):
				var cell_arr: Variant = _grid.get(Vector2i(gx, gz))
				if cell_arr == null:
					continue
				for s_v2: Variant in (cell_arr as Array):
					var s2: Dictionary = s_v2
					if str(s2["by"]) != "":
						continue
					var at2: Vector3 = s2["at"]
					var d2 := Vector2(at2.x - near.x, at2.z - near.z).length()
					if d2 > max_d or absf(float(s2["floor_y"]) - near.y) > max_up:
						continue
					var sc2 := _score_candidate(s2, at2, d2, purpose)
					if sc2 < bs:
						bs = sc2
						best = str(s2["id"])
		return best

	for s_v3: Variant in seats:
		var s3: Dictionary = s_v3
		if str(s3["by"]) != "":
			continue
		var at3: Vector3 = s3["at"]
		var d3 := Vector2(at3.x - near.x, at3.z - near.z).length()
		if d3 > max_d or absf(float(s3["floor_y"]) - near.y) > max_up:
			continue
		var sc3 := _score_candidate(s3, at3, d3, purpose)
		if sc3 < bs:
			bs = sc3
			best = str(s3["id"])
	return best


func _score_candidate(s: Dictionary, at: Vector3, d: float, purpose: String) -> float:
	var score := d
	var at_table := str(s["table"]) != ""
	match purpose:
		"eat", "drink":
			score += -6.0 if at_table else 4.0
		"relax":
			score += (-2.0 if bool(s["backed"]) else 0.0) + (-2.0 if str(s["hearth"]) != "" else 0.0) + (1.5 if at_table else 0.0)
		"social":
			score -= 1.5 * float(mini(3, _sat_near(at, 2.6)))
	if purpose != "social" and _neighbour_taken(s):
		score += 1.2
	return score


func _sat_near(at: Vector3, r: float) -> int:
	if _occupied.is_empty():
		return 0
	var n := 0
	var r_sq := r * r
	for s_v: Variant in _occupied.values():
		var s: Dictionary = s_v
		if (s["at"] as Vector3).distance_squared_to(at) < r_sq:
			n += 1
	return n


func _neighbour_taken(s: Dictionary) -> bool:
	var p_arr: Array = _by_piece.get(int(s["piece"]), [])
	var lim_sq := (PLACE_W * 1.2) * (PLACE_W * 1.2)
	var s_at: Vector3 = s["at"]
	for o_v: Variant in p_arr:
		var o: Dictionary = o_v
		if o != s and str(o["by"]) != "" and (o["at"] as Vector3).distance_squared_to(s_at) < lim_sq:
			return true
	return false


## `who` takes a seat (letting go of any other it held). -> false if it is someone else's
func claim(id: String, who: String) -> bool:
	if not by_id.has(id):
		return false
	var s: Dictionary = by_id[id]
	if str(s["by"]) != "" and str(s["by"]) != who:
		return false
	release(who)
	s["by"] = who
	_occupied[id] = s
	claims[who] = id
	return true


func release(who: String) -> void:
	if not claims.has(who):
		return
	var id := str(claims[who])
	claims.erase(who)
	_occupied.erase(id)
	if by_id.has(id) and str((by_id[id] as Dictionary)["by"]) == who:
		(by_id[id] as Dictionary)["by"] = ""


## `who` looks for a seat for a purpose near a place and on its floor, and takes it: {id, stand: where he stands to sit down, pos,
## yaw: his origin and the way he faces, sat in it}; {} if none is free there
func take(who: String, purpose: String, near: Vector3, max_d: float) -> Dictionary:
	var id := find(purpose, near, "", max_d, SAME_FLOOR)
	if id == "" or not claim(id, who):
		return {}
	var sat := frame(id, purpose, INF)
	return {"id": id, "stand": stand_spot(id), "pos": sat["pos"], "yaw": sat["yaw"]}


func seat_of(who: String) -> String:
	return str(claims.get(who, ""))


static func clip_for(purpose: String) -> String:
	return str(CLIPS.get(purpose, "ual_sit"))


## how high the seat is that a seated clip was made on
static func made_for(clip: String) -> float:
	return (HIPS.get(clip, HIPS["ual_sit"]) as Vector2).x - HIP_OVER


func low(id: String) -> bool:
	return float((by_id[id] as Dictionary)["h"]) < LOW_SEAT


## the clip a seat is sat in for a purpose: cross-legged on a low one, whatever it is for
func clip_at(id: String, purpose: String) -> String:
	return CROSS_CLIP if low(id) else clip_for(purpose)


## the way a seat's sitter faces (yaw: 0 is +z)
func facing(id: String) -> float:
	return float((by_id[id] as Dictionary)["yaw"])


## how high a seat is, for the figure's `seat_h`: it stands on the floor, its hips up on the seat. NAN for a low one: cross-legged, all of it is
func height(id: String) -> float:
	return NAN if not by_id.has(id) or low(id) else float((by_id[id] as Dictionary)["h"])


## a sitter's hips against the grown man's HIPS was measured on: `k` below (a child's clip takes them so much less far back)
static func legs_of(fig: Node) -> float:
	return float(fig.get("skel")["joints"][int(fig.get("_hips"))]["t"][1]) * float(fig.get("stride")) / MAN_HIPS


## the figure's origin sat in a seat with a clip (its hips over the seat's hip point, the clip's own way): on the floor, or up on a low seat.
## k: legs_of(it)
func origin(id: String, clip: String, k: float = 1.0) -> Vector3:
	var s: Dictionary = by_id[id]
	var hp: Vector2 = HIPS.get(clip, HIPS["ual_sit"])
	var f := Vector3(sin(float(s["yaw"])), 0.0, cos(float(s["yaw"])))
	var at: Vector3 = s["at"]
	var o := at - f * hp.y * k - Vector3(f.z, 0.0, -f.x) * float(ASIDE.get(clip, 0.0)) * k
	o.y = at.y if low(id) else float(s["floor_y"])       # (cross-legged one sits with all of it on the ground: character/kchar_ground.gd)
	return o


## where one stands to sit down (on the floor: the origin as sat, at the floor's height), and comes back to standing up
func stand_spot(id: String) -> Vector3:
	var o := origin(id, "ual_sit")
	o.y = float((by_id[id] as Dictionary)["floor_y"])
	return o


## t seconds after the sitter reached its stand spot: {clip, pos, yaw, seat_h, once}. The sit-down clip first (it takes the hips
## back and down onto the seat, as high as the figure is told that is, its `seat_h`), then the purpose's own clip (the origin
## eased across to where that clip has the hips)
func frame(id: String, purpose: String, t: float, k: float = 1.0) -> Dictionary:
	var yaw := facing(id)
	var st := stand_spot(id)
	var clip := clip_at(id, purpose)
	if low(id):
		# (a low seat: the sit-down clip as far as the knees bend, then down cross-legged onto the cushion)
		var bend := DOWN_S * 0.55
		if t < bend:
			return {"clip": DOWN_CLIP, "pos": st, "yaw": yaw, "seat_h": NAN, "once": true}
		return {"clip": clip, "pos": st.lerp(origin(id, clip, k), smoothstep(0.0, 1.0, (t - bend) / LOW_SWAP_S)), "yaw": yaw, "seat_h": NAN, "once": false}
	var sat := origin(id, "ual_sit", k)                    # (a grown one's is where it stood)
	if t < DOWN_S:
		return {"clip": DOWN_CLIP, "pos": st.lerp(sat, smoothstep(0.0, 1.0, t / DOWN_S)), "yaw": yaw, "seat_h": height(id), "once": true}
	return {"clip": clip, "pos": sat.lerp(origin(id, clip, k), smoothstep(0.0, 1.0, (t - DOWN_S) / SWAP_S)), "yaw": yaw, "seat_h": height(id), "once": false}


## t seconds into getting up from a seat sat for `purpose`: {clip, pos, yaw, seat_h, done}. From a low one too it gets up with its feet
## put down on the floor
func rise(id: String, purpose: String, t: float, k: float = 1.0) -> Dictionary:
	var yaw := facing(id)
	var from := origin(id, clip_at(id, purpose), k)
	var st := stand_spot(id)
	return {"clip": UP_CLIP, "pos": from.lerp(st, smoothstep(0.0, 1.0, t / (LOW_SWAP_S if low(id) else SWAP_S))), "yaw": yaw, "seat_h": float((by_id[id] as Dictionary)["h"]), "done": t >= SWAP_S * 0.5 + UP_S}


## every seat with its sitter: [] when no two sitters share a seat and every claim is its seat's (the audit a host checks)
func audit() -> Array:
	var out: Array = []
	var seen := {}
	for who: String in claims:
		var id := str(claims[who])
		if not by_id.has(id):
			out.append("%s holds a seat that is not there (%s)" % [who, id])
		elif str((by_id[id] as Dictionary)["by"]) != who:
			out.append("%s holds %s, which is %s's" % [who, id, str((by_id[id] as Dictionary)["by"])])
		if seen.has(id):
			out.append("%s and %s share %s" % [who, str(seen[id]), id])
		seen[id] = who
	return out


func report() -> Dictionary:
	var at_tables := 0
	var taken := 0
	for s_v: Variant in seats:
		if str((s_v as Dictionary)["table"]) != "":
			at_tables += 1
		if str((s_v as Dictionary)["by"]) != "":
			taken += 1
	return {"seats": seats.size(), "at_tables": at_tables, "tables": tables.size(), "hearths": hearths.size(), "taken": taken}
