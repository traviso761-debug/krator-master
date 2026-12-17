extends RefCounted
## Carriers: porters, hands, carts, caravans and ships as bounded loads, the goods they are sent to move, and the room
## waiting for them at the end (RECONCILE.md section 5, step 6; `godot/krator/CARGO.md`). Plain data, pure rules: nothing
## here touches a node or draws a number. The host keeps its carriers and places; these are the books between them.
##
##   const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
##
## A CARRIER'S LOAD is a {good: kg} dictionary, bounded by its strength (a person: `CARRY_KG` by age), a cart's bed or a
## caravan's packs (`pack_cap`). `carry_room`, `load_add`, `burden_room`, `fits`.
##
## THREE WAYS A TOWN SENDS GOODS, kept as they were proved in their towns (each a step toward one):
##   JOBS (Esper's board, `jobs`): one load each {id, from, to, g, kg, by}; a porter claims the nearest unclaimed one
##     (`claim_nearest`), lets it go (`release`); `claimed_from` / `coming_to` are what is promised out of and into a place.
##   ORDERS (Battered Port's `deliveries`): one standing order a (from, to, good), its amount the hour's want, taken up
##     load by load (`order`, `order_take`, `order_set_down`, `order_prune`); a restock paid at `pay` a unit as it lands.
##   WANTS (Skywatch's haul planner, `_haul_wants`): what each destination wants, by "dst|good", the largest want kept
##     (`want_add`), less what is already on its way (`want_less`), the small ones dropped (`want_prune`). Longsong's
##     haul levels are wants with the level as the target (`neediest`).
## ROOM ON ARRIVAL: a carrier takes up only what the end will have room for once what is on its way there is in:
##   `room_left(room_for(end, g), coming)`, with `coming_in` summing the loads of any list of carriers bound there.

## what one person carries in a sack or a basket, kg (Esper's; a host may pass its own)
const CARRY_KG := {"adult": 30.0, "elder": 12.0, "child": 8.0}
## a job or a load smaller than this is not worth a walk (Esper's 2 kg)
const MIN_JOB_KG := 2.0
## an order or a want below this is closed (Battered Port's and Skywatch's 0.5)
const MIN_ORDER := 0.5


# ---------------------------------------------------------------- loads

static func load_kg(load: Dictionary) -> float:
	var kg := 0.0
	for g: Variant in load.keys():
		kg += float(load[g])
	return kg


## what a person can still take up: its strength (`c[cap_key]`, else `cap_default`) less what its load holds
static func carry_room(c: Dictionary, load_key: String = "bag", cap_key: String = "carry_kg", cap_default: float = 20.0) -> float:
	return maxf(0.0, float(c.get(cap_key, cap_default)) - load_kg(c[load_key]))


## a person's strength by age, from a table {age: kg}
static func strength(age: String, table: Dictionary = CARRY_KG) -> float:
	return float(table.get(age, table.get("adult", 30.0)))


static func load_add(load: Dictionary, g: String, kg: float) -> void:
	if kg > 0.0:
		load[g] = float(load.get(g, 0.0)) + kg


## a pack train's burden: `per_kg` a beast, the first `lead_free` beasts carrying none (a howdah, a rider)
static func pack_cap(beasts: int, per_kg: float, lead_free: int = 1) -> float:
	return per_kg * float(maxi(0, beasts - lead_free))


## the room a bounded hold has left: its burden less what is aboard and what is on its way to it
static func burden_room(cap_kg: float, aboard_kg: float, coming_kg: float = 0.0) -> float:
	return cap_kg - aboard_kg - coming_kg


## whether q more kg goes aboard a hold of cap_kg holding aboard_kg
static func fits(cap_kg: float, aboard_kg: float, q: float) -> bool:
	return aboard_kg + q <= cap_kg + 1e-6


# ---------------------------------------------------------------- room on arrival

## the room an end will have once what is on its way to it is in
static func room_left(room: float, coming: float) -> float:
	return maxf(0.0, room - coming)


## what is on its way to `pid` of a good in a list of carriers: `to_of(carrier)` -> where it is bound, `load_of(carrier)`
## -> its load {good: kg} (a carrier bound nowhere, or with no load, counts nothing)
static func coming_in(carriers: Array, pid: String, g: String, to_of: Callable, load_of: Callable) -> float:
	var q := 0.0
	for c_v: Variant in carriers:
		if str(to_of.call(c_v)) != pid:
			continue
		var ld: Dictionary = load_of.call(c_v)
		if not ld.is_empty():
			q += float(ld.get(g, 0.0))
	return q


# ---------------------------------------------------------------- jobs (Esper's board)

## a new job on the board -> the next sequence number (unchanged when the load is too small to send)
static func add_job(jobs: Array, seq: int, from: String, to: String, g: String, kg: float, min_kg: float = MIN_JOB_KG) -> int:
	if kg < min_kg:
		return seq
	seq += 1
	jobs.append({"id": seq, "from": from, "to": to, "g": g, "kg": kg, "by": ""})
	return seq


## what the board has promised out of a place of a good
static func claimed_from(jobs: Array, pid: String, g: String) -> float:
	var q := 0.0
	for j_v: Variant in jobs:
		var j: Dictionary = j_v
		if str(j["from"]) == pid and str(j["g"]) == g:
			q += float(j["kg"])
	return q


## what the board has on its way into a place of a good
static func coming_to(jobs: Array, pid: String, g: String) -> float:
	var q := 0.0
	for j_v: Variant in jobs:
		var j: Dictionary = j_v
		if str(j["to"]) == pid and str(j["g"]) == g:
			q += float(j["kg"])
	return q


## the board at the hour's plan: the jobs someone has taken stay, the rest are planned afresh
static func keep_taken(jobs: Array) -> Array:
	var kept: Array = []
	for j_v: Variant in jobs:
		if str((j_v as Dictionary).get("by", "")) != "":
			kept.append(j_v)
	return kept


## a carrier takes the nearest unclaimed job by its source's door (`door_of(from) -> Vector2`); a job out of its own
## place `own` counts at a quarter of the squared distance -> the job (empty: none), marked `by`
static func claim_nearest(jobs: Array, here: Vector2, door_of: Callable, own: String, by: String) -> Dictionary:
	var best: Dictionary = {}
	var bd := 1e18
	for j_v: Variant in jobs:
		var j: Dictionary = j_v
		if str(j["by"]) != "":
			continue
		var d: float = (door_of.call(str(j["from"])) as Vector2).distance_squared_to(here)
		if str(j["from"]) == own:
			d *= 0.25
		if d < bd:
			bd = d
			best = j
	if not best.is_empty():
		best["by"] = by
	return best


## a carrier lets its job go: done (too little left) or a farm's own load, it leaves the board; else it is open again
static func release(jobs: Array, j: Dictionary, min_kg: float = MIN_JOB_KG) -> void:
	if j.is_empty():
		return
	if float(j["kg"]) < min_kg or bool(j.get("farm", false)):
		jobs.erase(j)
	else:
		j["by"] = ""


# ---------------------------------------------------------------- orders (Battered Port's deliveries)

static func order_key(from_id: String, to_id: String, g: String) -> String:
	return "%s>%s>%s" % [from_id, to_id, g]


## set the standing order (from, to, good) to want q at `pay` a unit; a new one carries `extra`'s fields -> true when the
## order was opened now. An order wanting nothing with nothing in hand is closed.
static func order(book: Dictionary, from_id: String, to_id: String, g: String, q: float, pay: float, extra: Dictionary = {}) -> bool:
	var key := order_key(from_id, to_id, g)
	var d: Dictionary = book.get(key, {})
	var opened := false
	if d.is_empty():
		if q <= MIN_ORDER:
			return false
		d = {"key": key, "from": from_id, "to": to_id, "good": g, "q": 0.0, "claimed": 0.0, "carrying": 0.0, "pay": 0.0}
		for k: Variant in extra:
			d[k] = extra[k]
		book[key] = d
		opened = true
	d["q"] = maxf(0.0, q)
	d["pay"] = pay
	if float(d["q"]) <= MIN_ORDER and float(d["carrying"]) <= 0.0:
		book.erase(key)
	return opened


## a load of an order taken up at its source: at most what is available (`avail`), the carrier's room and the room left at
## the end; out of `stock` into `into` -> the kg taken (0 when under 0.05)
static func order_take(d: Dictionary, avail: float, room: float, end_room: float, stock: Dictionary, into: Dictionary) -> float:
	var q: float = minf(minf(avail, room), end_room)
	if q <= 0.05:
		return 0.0
	var g: String = d["good"]
	stock[g] = float(stock[g]) - q
	into[g] = float(into.get(g, 0.0)) + q
	d["q"] = maxf(0.0, float(d["q"]) - q)
	d["carrying"] = float(d["carrying"]) + q
	return q


## q kg of an order set down at its end (the host pays `d.pay` a unit, then calls `order_prune`)
static func order_set_down(d: Dictionary, q: float) -> void:
	d["carrying"] = maxf(0.0, float(d["carrying"]) - q)


## an order with nothing wanted, carried or claimed leaves the book -> true when it was closed
static func order_prune(book: Dictionary, key: String) -> bool:
	var d: Dictionary = book.get(key, {})
	if d.is_empty():
		return false
	if float(d["q"]) <= MIN_ORDER and float(d["carrying"]) <= 0.0 and float(d["claimed"]) <= 0.0:
		book.erase(key)
		return true
	return false


# ---------------------------------------------------------------- wants (Skywatch's haul planner, Longsong's levels)

## a destination wants q of a good (from `src` if named): the largest want of the hour is kept
static func want_add(wants: Dictionary, dst: String, g: String, q: float, src: String = "") -> void:
	if q < MIN_ORDER:
		return
	var key: String = "%s|%s" % [dst, g]
	if wants.has(key):
		var w: Dictionary = wants[key]
		w["qty"] = maxf(float(w["qty"]), q)
		return
	wants[key] = {"dst": dst, "good": g, "qty": q, "src": src}


## less q of a want, for what is already on its way there
static func want_less(wants: Dictionary, dst: String, g: String, q: float) -> void:
	var key: String = "%s|%s" % [dst, g]
	if wants.has(key):
		var w: Dictionary = wants[key]
		w["qty"] = float(w["qty"]) - q


## the wants too small to carry dropped
static func want_prune(wants: Dictionary, min_q: float = MIN_ORDER) -> void:
	for k: Variant in wants.keys():
		if float((wants[k] as Dictionary)["qty"]) < min_q:
			wants.erase(k)


## Longsong's haul levels: of [[src, dst, {good: level}], ...], the haul whose destination is furthest under its level
## (less what is on its way, `on_way(dst, g)`) with at least 1 kg at its source (`stock_of(id) -> {good: kg}`) ->
## [src, dst, good, short] (empty: none past `min_short`)
static func neediest(levels: Array, stock_of: Callable, on_way: Callable, min_short: float = 5.0) -> Array:
	var best: Array = []
	var best_short := min_short
	for h: Array in levels:
		var dst_stk: Dictionary = stock_of.call(str(h[1]))
		for g: Variant in (h[2] as Dictionary):
			var short := float(h[2][g]) - float(dst_stk.get(g, 0.0)) - float(on_way.call(str(h[1]), str(g)))
			var src_has := float((stock_of.call(str(h[0])) as Dictionary).get(g, 0.0))
			if short > best_short and src_has >= 1.0:
				best_short = short
				best = [str(h[0]), str(h[1]), str(g), short]
	return best
