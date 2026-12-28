extends RefCounted
## A town's places as records (RECONCILE.md step 5): what each is for and when, its door, spots and beds, and the
## questions asked of them (the nearest open place for an act, by the line or by the walk), the standing places dealt
## there (Esper's and Battered Port's slots and the town-wide stand grid, Longsong's spot shares and its places' load)
## and the beds dealt to the homes (one a sleeper; the rest live away: Longsong). Plain data and pure rules: nothing here
## touches a node or draws a random number.
##
##   const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
##   var reg := KTownPlaces.new(places, place_ids)      # the town's own dict of records, read and written in place
##
## A PLACE is the town's Dictionary; what is read here:
##   id, kind, acts: [act, ..], hours: [open, close] (game hours, close past open), outdoor
##   door, centre (a Vector2 on the flat or a Vector3), spots: [Vector2|Vector3, ..]
##   taken: {slot: person id}      the standing slots held (Esper, Battered Port)
## A person holding a slot also holds a cell of the stand grid (0.7 m: no two people's stands closer than that, across
## places) by its id, `stand_hold` / `stand_release`.

const STAND_M := 0.7
const SLOT_RING_M := 1.1          # a slot past the spots' first round stands this far out a ring round its spot
const GOLDEN := 2.39996

var recs := {}
var ids: Array = []
var _by_act := {}
var _stand := {}                  # Vector2i cell -> {person id: Vector2}
var _held := {}                   # place id -> PackedInt32Array: how many hold each spot (Longsong)
var _share := {}                  # place id -> {spot * 64 + share: true}
var _next := {}                   # place id -> the next ring position dealt where a place has no spots
var place_load := {}                  # place id -> people bound for it now
var _beds_free := {}              # home id -> Array of free bed indices


func _init(p_recs: Dictionary = {}, p_ids: Array = []) -> void:
	recs = p_recs
	ids = p_ids


func add(rec: Dictionary) -> Dictionary:
	var id := str(rec["id"])
	if not recs.has(id):
		ids.append(id)
	recs[id] = rec
	_by_act.clear()
	return rec


static func flat(v: Variant) -> Vector2:
	if v is Vector3:
		return Vector2((v as Vector3).x, (v as Vector3).z)
	return v as Vector2


## the hour h (0..24) in a window [from, to); a window past midnight is written to past 24 ([18, 30]: 2 o'clock is in it,
## step 7c's fix: Battered Port asked h and h + 24 by hand)
static func in_window(h: float, w: Array) -> bool:
	var a := float(w[0])
	var b := float(w[1])
	if h >= a and h < b:
		return true
	return b > 24.0 and h + 24.0 >= a and h + 24.0 < b


func open_at(id: String, h: float) -> bool:
	var p: Dictionary = recs.get(id, {})
	return not p.is_empty() and in_window(h, p.get("hours", [0, 24]))


## the places for an act (their kinds in `skip_kinds` left out), in the town's order, cached
func by_act(act: String, skip_kinds: Array = []) -> Array:
	var k := act + "|" + ",".join(skip_kinds)
	if not _by_act.has(k):
		var out: Array = []
		for id: String in ids:
			var p: Dictionary = recs[id]
			if (p.get("acts", []) as Array).has(act) and not skip_kinds.has(str(p.get("kind", ""))):
				out.append(id)
		_by_act[k] = out
	return _by_act[k]


## the place for an act open at hour h whose door is nearest `from` as the crow flies ("" for none); `ok(id)` turns a
## place down. With `grid_m` set (`use_grid`) the search walks the act's cells outward and stops once no nearer cell can
## hold a better door (Kautoa: 160 m cells, about 5,900 people a minute)
func nearest_with(act: String, from: Variant, h: float, ok: Callable = Callable()) -> String:
	var f := flat(from)
	if grid_m > 0.0:
		return _nearest_gridded(act, f, h, ok)
	var best := ""
	var bd := 1e18
	for id: String in by_act(act):
		var p: Dictionary = recs[id]
		if not in_window(h, p.get("hours", [0, 24])):
			continue
		var d: float = flat(p["door"]).distance_squared_to(f)
		if d < bd and (not ok.is_valid() or bool(ok.call(id))):
			bd = d
			best = id
	return best


var grid_m := 0.0
var _grid := {}                   # act -> {Vector2i cell: [place id, ..]}


## nearest_with searches by cells of `m` metres from now on (the cells are built per act on first use)
func use_grid(m: float) -> void:
	grid_m = m
	_grid.clear()


func _cells_of(act: String) -> Dictionary:
	if not _grid.has(act):
		var g := {}
		for id: String in by_act(act):
			var d := flat((recs[id] as Dictionary)["door"])
			var k := Vector2i(int(floor(d.x / grid_m)), int(floor(d.y / grid_m)))
			if not g.has(k):
				g[k] = []
			(g[k] as Array).append(id)
		_grid[act] = g
	return _grid[act]


func _nearest_gridded(act: String, f: Vector2, h: float, ok: Callable) -> String:
	var cells := _cells_of(act)
	if cells.is_empty():
		return ""
	var c0 := Vector2i(int(floor(f.x / grid_m)), int(floor(f.y / grid_m)))
	var best := ""
	var bd := 1e18
	var reach := 0
	for k: Vector2i in cells:
		reach = maxi(reach, maxi(absi(k.x - c0.x), absi(k.y - c0.y)))
	for r in range(reach + 1):
		# a ring r cells out is at least (r - 1) cells away: stop once that is past the best found
		if best != "" and pow(float(r - 1) * grid_m, 2.0) > bd:
			break
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				for id: String in cells.get(c0 + Vector2i(dx, dz), []):
					var p: Dictionary = recs[id]
					if not in_window(h, p.get("hours", [0, 24])):
						continue
					var d: float = flat(p["door"]).distance_squared_to(f)
					if d < bd and (not ok.is_valid() or bool(ok.call(id))):
						bd = d
						best = id
	return best


## the free standing spot of `spots` (Vector2 or Vector3) nearest `near`, held for `cid` in `taken` ({index: person id})
## -> its index, -1 when every spot is held (Loj Twenny's `_pick_spot`: one person a spot; `release_slot` frees it)
static func spot_nearest_free(spots: Array, taken: Dictionary, near: Variant, cid: String) -> int:
	var best := -1
	var bd := INF
	for i in range(spots.size()):
		if taken.has(i):
			continue
		var s: Variant = spots[i]
		var d: float = (s as Vector3).distance_squared_to(near as Vector3) if s is Vector3 and near is Vector3 \
			else flat(s).distance_squared_to(flat(near))
		if d < bd:
			bd = d
			best = i
	if best >= 0:
		taken[best] = cid
	return best


## the pairs of standing points closer than r (a grid of r cells; Vector2 or Vector3, compared on the flat or in 3D as
## given): the audit's C11 rule in one copy, for Esper's, Loj's and Erewhon's own counts. `floors[i]` (optional, null
## for none) is a sitter's floor height: two sitters on floors more than `floor_gap` apart are not stacked (Erewhon's
## tower houses, their rooms laid out alike one above the other)
static func stacked(points: Array, r: float = 0.6, floors: Array = [], floor_gap: float = 1.5) -> int:
	var grid := {}
	var n := 0
	for i in range(points.size()):
		var p_v: Variant = points[i]
		var q3: Vector3 = p_v if p_v is Vector3 else Vector3((p_v as Vector2).x, 0.0, (p_v as Vector2).y)
		var fy: Variant = floors[i] if i < floors.size() else null
		var key := Vector2i(int(floor(q3.x / r)), int(floor(q3.z / r)))
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				for o: Variant in grid.get(key + Vector2i(dx, dz), []):
					var oa: Array = o
					if (oa[0] as Vector3).distance_to(q3) < r:
						if fy != null and oa[1] != null and absf(float(fy) - float(oa[1])) > floor_gap:
							continue
						n += 1
		if not grid.has(key):
			grid[key] = []
		(grid[key] as Array).append([q3, fy])
	return n


## of the places `cands`, the one nearest by the walk (`walk_m(id) -> metres`, the town's own reckoning), passing over
## any `skip(id)` turns down; the straight line from `from` prunes the walks never shorter than it. `best` and `bd` start
## the search (a fallback and its walk). Returns [id, metres]
static func nearest_by_walk(recs_: Dictionary, cands: Array, from: Variant, walk_m: Callable, skip: Callable = Callable(), best: String = "", bd: float = 1e18) -> Array:
	var f := flat(from)
	for id: String in cands:
		if skip.is_valid() and bool(skip.call(id)):
			continue
		var d: float = flat((recs_[id] as Dictionary)["door"]).distance_to(f)
		if d >= bd:
			continue
		d = float(walk_m.call(id))
		if d < bd:
			bd = d
			best = id
	return [best, bd]


# ------------------------------------------------------------------------------------------------- slots and stands
## the standing place a slot gives at a place: slot i stands at spot i % n, the later rounds in rings round it
static func slot_pos(spots: Array, si: int) -> Vector2:
	var ring: int = si / spots.size()
	var ang: float = float(si) * GOLDEN
	return flat(spots[si % spots.size()]) + (Vector2(cos(ang), sin(ang)) * SLOT_RING_M * float(ring) if ring > 0 else Vector2.ZERO)


## the lowest free slot at place `p` for person `cid` whose stand clashes with nobody's (when `check`; past `give_up` the
## next free is taken as it is), held in its `taken`; of those from `first` on (a host puts the spots of those who work there
## first, and lets those who come for company in behind them: Erewhon). Returns [slot, where it stands]
func take_slot(p: Dictionary, cid: String, check: bool = true, give_up: int = 4000, first: int = 0) -> Array:
	var taken: Dictionary = p["taken"]
	var sp: Array = p["spots"]
	var si := first
	var target := Vector2.ZERO
	while true:
		if not taken.has(si):
			target = slot_pos(sp, si)
			if not check or not stand_clash(target, cid) or si > give_up:
				break
		si += 1
	taken[si] = cid
	return [si, target]


static func release_slot(p: Dictionary, si: int) -> void:
	if not p.is_empty():
		(p["taken"] as Dictionary).erase(si)


## whether somebody who comes now finds one of the place's own spots free, from number `first` on (no ring round one)
static func room(p: Dictionary, first: int = 0) -> bool:
	for k in range(first, (p["spots"] as Array).size()):
		if not (p["taken"] as Dictionary).has(k):
			return true
	return false


const PACE := 1.15          # metres between two people next to one another in a round


## the spots of people who stand in rounds and talk, facing one another: each round [x, z, how many, two at the least], one
## round after another
static func rounds(them: Array) -> Array:
	var out: Array = []
	for g in them.size():
		var n: int = them[g][2]
		for k in n:
			out.append(Vector2(them[g][0], them[g][1]) + Vector2.from_angle(g * GOLDEN + TAU * k / n) * PACE * 0.5 / sin(PI / n))
	return out


static func stand_key(q: Vector2) -> Vector2i:
	return Vector2i(int(floor(q.x / STAND_M)), int(floor(q.y / STAND_M)))


## someone other than `cid` stands within STAND_M of q
func stand_clash(q: Vector2, cid: String) -> bool:
	var key := stand_key(q)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var cell: Dictionary = _stand.get(key + Vector2i(dx, dz), {})
			for o: String in cell.keys():
				if o != cid and (cell[o] as Vector2).distance_to(q) < STAND_M:
					return true
	return false


## `cid` stands at q; returns the cell it holds (give it back with stand_release)
func stand_hold(cid: String, q: Vector2) -> Vector2i:
	var key := stand_key(q)
	if not _stand.has(key):
		_stand[key] = {}
	(_stand[key] as Dictionary)[cid] = q
	return key


func stand_release(cid: String, key: Vector2i) -> void:
	var cell: Dictionary = _stand.get(key, {})
	cell.erase(cid)


func stand_clear() -> void:
	_stand.clear()


# ------------------------------------------------------------------------------------------------- spot shares (Longsong)
## a standing spot at place `pid` (its `spots`, each [x, z, y] as Longsong's exporter writes them) for someone at `at`:
## the nearest of those held least (its own floor first: the climb weighed 3 to 1), and the first free share of it (a
## share past the first is stepped aside of the spot by its caller). Returns [spot, share, i] (i = spot + share x n). A
## place with no spots deals ring positions round its centre in turn: [-1, 0, i]
func spot_claim(pid: String, spots: Array, at: Vector3) -> Array:
	if spots.is_empty():
		var i := int(_next.get(pid, 0))
		_next[pid] = i + 1
		return [-1, 0, i]
	if not _held.has(pid):
		var h := PackedInt32Array()
		h.resize(spots.size())
		_held[pid] = h
	var held: PackedInt32Array = _held[pid]
	var low := 1 << 30
	for k in range(held.size()):
		low = mini(low, held[k])
	var best := 0
	var bd := INF
	for k in range(spots.size()):
		if held[k] != low:
			continue
		var s_a: Array = spots[k]
		var dy := float(s_a[2]) - at.y
		var d := Vector2(float(s_a[0]) - at.x, float(s_a[1]) - at.z).length_squared() + dy * dy * 9.0
		if d < bd:
			bd = d
			best = k
	held[best] += 1
	_held[pid] = held
	var taken: Dictionary = _share.get(pid, {})
	var sh := 0
	while taken.has(best * 64 + sh):
		sh += 1
	taken[best * 64 + sh] = true
	_share[pid] = taken
	return [best, sh, best + sh * spots.size()]


## every spot share given back (the town snapped to a new hour: everyone is dealt again)
func spots_clear() -> void:
	_held.clear()
	_share.clear()


func spot_leave(pid: String, k: int, sh: int) -> void:
	if pid == "" or k < 0 or not _held.has(pid):
		return
	var held: PackedInt32Array = _held[pid]
	if k < held.size() and held[k] > 0:
		held[k] -= 1
		_held[pid] = held
	if _share.has(pid):
		(_share[pid] as Dictionary).erase(k * 64 + sh)


## of the places `cands` (records with x, y, z and a cap), the nearest to `at` with room under its cap by `load`, else the
## least full ("" for none). Longsong: a hall across the house is an hour's walk, so the nearest with room, not the next
## in turn
func nearest_with_room(cands: Array, at: Vector3) -> String:
	var best := ""
	var best_d := INF
	var full := ""
	var full_r := INF
	for c_v: Variant in cands:
		var pl: Dictionary = c_v
		var id := str(pl["id"])
		var cap := maxf(1.0, float(pl.get("cap", 1)))
		var r := float(place_load.get(id, 0)) / cap
		if r < 1.0:
			var d: float = Vector3(float(pl.get("x", 0.0)), float(pl.get("y", 0.0)), float(pl.get("z", 0.0))).distance_to(at)
			if d < best_d:
				best_d = d
				best = id
		elif r < full_r:
			full_r = r
			full = id
	return best if best != "" else full


# ------------------------------------------------------------------------------------------------- beds
## the beds by home: `homes[i]` is bed i's home. A home's sleepers are dealt its beds in order; one dealt none lives away
func beds_open(homes: Array) -> void:
	_beds_free.clear()
	for i in range(homes.size()):
		var hm := str(homes[i])
		if not _beds_free.has(hm):
			_beds_free[hm] = []
		(_beds_free[hm] as Array).append(i)


## the next free bed of a home, -1 when it has none left (the sleeper lives away)
func bed_take(home: String) -> int:
	var fb: Array = _beds_free.get(home, [])
	return -1 if fb.is_empty() else int(fb.pop_front())


## the free bed of a home nearest pos (bed_pos[i] is bed i's position), -1 when it has none left: a household dealt beds
## near its work rather than in list order (Girder's people lived 0.5-1 km from their works)
func bed_take_near(home: String, pos: Vector3, bed_pos: Array) -> int:
	var fb: Array = _beds_free.get(home, [])
	if fb.is_empty():
		return -1
	var best_j := 0
	var best_d := INF
	for j in range(fb.size()):
		var d: float = (bed_pos[int(fb[j])] as Vector3).distance_squared_to(pos)
		if d < best_d:
			best_d = d
			best_j = j
	var bi := int(fb[best_j])
	fb.remove_at(best_j)
	return bi


## the beds by home in shifts (hot-bunking, Loj Twenny: a berth sleeps three in turn): each bed is free once a shift,
## bed i's home `homes[i]`; `bed_take_shift(home, shift)` deals the next bed free in that shift. Kept apart from
## `beds_open`, which deals one bed a sleeper
func beds_open_shifts(homes: Array, shifts: Array) -> void:
	_beds_free.clear()
	for sh: Variant in shifts:
		for i in range(homes.size()):
			var key := "%s|%s" % [str(homes[i]), str(sh)]
			if not _beds_free.has(key):
				_beds_free[key] = []
			(_beds_free[key] as Array).append(i)


## the next bed of a home free in a shift, -1 when none is left in it
func bed_take_shift(home: String, shift: String) -> int:
	return bed_take("%s|%s" % [home, shift])


func beds_left(home: String) -> int:
	return (_beds_free.get(home, []) as Array).size()
