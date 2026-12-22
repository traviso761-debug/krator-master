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
## THE ORDER BOOK (RECONCILE.md step 7a): every way a town sends goods is one record, a WANT, on one book:
##   book := KTownCarry.book()                  # {"seq": n, "wants": {key: want}}, kept in posting order
##   want := {id, key, from, to, g, kg, due, by, carrying, claimed, kind, pay, ...the host's own fields}
##     g, kg      the good and the kg owed to `to` (not yet landed there); `carrying` of it is on its way now
##     from, to   place ids ("" from: any source, the host finds one when it is claimed)
##     due        the game minute it is wanted by (-1: no time set)
##     by         the carrier that claimed it whole ("" open); `claimed` kg is the part claimed of a standing want shared
##                by many carriers (Battered Port's porters and carts take loads of one order)
##     kind       the carrier kind it needs ("" any): "porter", "cart", "team", "hoist", "ship"
##     pay        what its end pays a unit as it lands (0: the treasury's own move)
##   Three ways of posting, one book: a one-load want (`want`: Esper's jobs), a standing want kept one a (from, to,
##   good) and set to the hour's amount (`standing`: Battered Port's orders), and the largest want of a destination for a
##   good (`want_most`, `less`, `prune`: Skywatch's haul wants). Read: `wants`, `want_of`, `promised_from`, `coming_into`.
##   Work it: `claim` (the nearest by a source's door, a carrier's kind and ends checked), `take_up`, `landed`, `let_go`,
##   `drop`, `reopen` (the hour's plan afresh: what nobody claimed goes).
## CARRIER KINDS on that book (`carrier`): a porter (its strength), a cart (its bed's kg and m3), a team haul (its
##   members' strengths summed), a hoist (its cradle, between its two ends only), a ship (`ship`: its hold's kg and
##   m3, its berth and ports; a port may be an abstract town, Kautoa's sea trade to Valapo).
##   `room_of(carrier, g, density)` is the room left by mass and by volume (CARGO.md: min(cap_kg, cap_m3 x density));
##   `can_take(carrier, want)` its kind and ends.
##
## THE OLD CALLS (Esper's jobs board, Battered Port's orders, Skywatch's wants) went in step 7c, every town on the book.
##   Longsong's haul levels are wants with the level as the target (`neediest`).
## CLAIMING (step 7c): `claim(b, here, door_of, own, by, cr, opts)`; opts.dist (`dist(here, from) -> metres`, the walk
##   in place of the straight line: Loj), opts.ok (`ok(want) -> bool`: a porter's beat, Kautoa), opts.max_d.
## THE INDEX: the book keeps "place|good" -> want keys for each end, so `promised_from` / `coming_into` read only the
##   wants that touch the place (Kautoa asks per place and good every hour). A want's ends change only by `reroute`.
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


# ---------------------------------------------------------------- the order book (step 7a)

## carrier kinds on the book
const KINDS := ["porter", "cart", "team", "hoist", "ship", "caravan", "trolley"]


## an empty book
static func book() -> Dictionary:
	return {"seq": 0, "wants": {}, "idx": {}}


static func _index(b: Dictionary, w: Dictionary) -> void:
	if not b.has("idx"):
		b["idx"] = {}
	var idx: Dictionary = b["idx"]
	for end: String in ["from", "to"]:
		var k := "%s|%s|%s" % [end, str(w[end]), str(w["g"])]
		if not idx.has(k):
			idx[k] = {}
		(idx[k] as Dictionary)[str(w["key"])] = true


## a want record (not yet on a book)
static func _new_want(id: int, key: String, from: String, to: String, g: String, kg: float, opts: Dictionary) -> Dictionary:
	var w := {"id": id, "key": key, "from": from, "to": to, "g": g, "kg": kg, "due": float(opts.get("due", -1.0)), "by": "",
		"carrying": 0.0, "claimed": 0.0, "kind": str(opts.get("kind", "")), "pay": float(opts.get("pay", 0.0))}
	for k: Variant in opts:
		if not w.has(k) and k != "min_kg":
			w[k] = opts[k]
	return w


## a one-load want posted on the book (Esper's job): kg of g owed from `from` to `to` -> the want ({} when under
## `opts.min_kg`, MIN_JOB_KG by default). opts: due, kind, pay, key (default its id), and any field of the host's own
static func want(b: Dictionary, from: String, to: String, g: String, kg: float, opts: Dictionary = {}) -> Dictionary:
	if kg < float(opts.get("min_kg", MIN_JOB_KG)):
		return {}
	b["seq"] = int(b["seq"]) + 1
	var id: int = b["seq"]
	var key: String = str(opts.get("key", str(id)))
	var w := _new_want(id, key, from, to, g, kg, opts)
	(b["wants"] as Dictionary)[key] = w
	_index(b, w)
	return w


## the wants on the book, in posting order (a new Array; the records are the book's own)
static func wants(b: Dictionary) -> Array:
	return (b["wants"] as Dictionary).values()


static func want_of(b: Dictionary, key: String) -> Dictionary:
	return (b["wants"] as Dictionary).get(key, {})


## a standing want, one a (from, to, good) (Battered Port's order): set it to want q more than it carries, at `pay` a
## unit -> true when it was opened now. One wanting nothing with nothing on its way is closed.
static func standing(b: Dictionary, from: String, to: String, g: String, q: float, opts: Dictionary = {}) -> bool:
	var key := order_key(from, to, g)
	var w: Dictionary = want_of(b, key)
	var opened := false
	if w.is_empty():
		if q <= MIN_ORDER:
			return false
		var o := opts.duplicate()
		o["key"] = key
		o["min_kg"] = 0.0
		w = want(b, from, to, g, 0.0, o)
		opened = true
	w["kg"] = maxf(0.0, q) + float(w["carrying"])
	if opts.has("pay"):
		w["pay"] = float(opts["pay"])
	if float(w["kg"]) - float(w["carrying"]) <= MIN_ORDER and float(w["carrying"]) <= 0.0:
		(b["wants"] as Dictionary).erase(key)
	return opened


## what a standing want still asks to be taken up (its kg less what it carries)
static func asked(w: Dictionary) -> float:
	return maxf(0.0, float(w["kg"]) - float(w["carrying"]))


## a destination wants q of a good (Skywatch's haul want, from `from` if named): the largest want of the hour is kept
static func want_most(b: Dictionary, to: String, g: String, q: float, from: String = "") -> void:
	if q < MIN_ORDER:
		return
	var key: String = "%s|%s" % [to, g]
	var w: Dictionary = want_of(b, key)
	if not w.is_empty():
		w["kg"] = maxf(float(w["kg"]), q)
		return
	want(b, from, to, g, q, {"key": key, "min_kg": 0.0})


## less q of a want, for what is already on its way there
static func less(b: Dictionary, key: String, q: float) -> void:
	var w: Dictionary = want_of(b, key)
	if not w.is_empty():
		w["kg"] = float(w["kg"]) - q


## the wants too small to carry, with nothing on its way and nobody on them, dropped
static func prune(b: Dictionary, min_q: float = MIN_ORDER) -> void:
	var ws: Dictionary = b["wants"]
	for k: Variant in ws.keys():
		var w: Dictionary = ws[k]
		if float(w["kg"]) < min_q and float(w["carrying"]) <= 0.0 and float(w["claimed"]) <= 0.0 and str(w["by"]) == "":
			ws.erase(k)


## what the book has promised out of a place of a good: the kg owed less what is already carried out of it
static func promised_from(b: Dictionary, pid: String, g: String) -> float:
	return _sum_kg(_touching(b, "from", pid, g), "from", pid, g, true)


## what the book has on its way into a place of a good (owed, carried or not)
static func coming_into(b: Dictionary, pid: String, g: String) -> float:
	return _sum_kg(_touching(b, "to", pid, g), "to", pid, g, false)


## the wants whose `end` is pid for good g, by the index (keys gone from the book are pruned from it as they are met);
## a book built before the index (no "idx") is read whole
static func _touching(b: Dictionary, end: String, pid: String, g: String) -> Array:
	if not b.has("idx"):
		return wants(b)
	var ws: Dictionary = b["wants"]
	var keys: Dictionary = (b["idx"] as Dictionary).get("%s|%s|%s" % [end, pid, g], {})
	var out: Array = []
	for k: Variant in keys.keys():
		if ws.has(k):
			out.append(ws[k])
		else:
			keys.erase(k)
	return out


## a want sent to another end (Loj: no room at its end, the rest goes back to the stores), kept in the index; a want's
## ends change only through this
static func reroute(b: Dictionary, w: Dictionary, to: String) -> void:
	w["to"] = to
	if str(w.get("key", "")) != "" and (b["wants"] as Dictionary).has(str(w["key"])):
		_index(b, w)


## what a carrier has coming aboard: the kg carried of the wants whose `field` names it (Erewhon's caravans: "cv")
static func coming_to_carrier(b: Dictionary, field: String, id: String) -> float:
	var q := 0.0
	for w: Dictionary in wants(b):
		if str(w.get(field, "")) == id:
			q += float(w["carrying"])
	return q


## a standing want closed when nothing is asked of it, carried or claimed (Battered Port's `_delivery_done` by hand)
## -> true when it was closed
static func close_if_done(b: Dictionary, key: String, min_q: float = MIN_ORDER) -> bool:
	var w: Dictionary = want_of(b, key)
	if w.is_empty():
		return false
	if asked(w) <= min_q and float(w["carrying"]) <= 0.0 and float(w["claimed"]) <= 0.0 and str(w["by"]) == "":
		(b["wants"] as Dictionary).erase(key)
		return true
	return false


static func _sum_kg(list: Array, end: String, pid: String, g: String, less_carrying: bool) -> float:
	var q := 0.0
	for w_v: Variant in list:
		var w: Dictionary = w_v
		if str(w[end]) == pid and str(w["g"]) == g:
			q += float(w["kg"])
			if less_carrying:
				q -= float(w.get("carrying", 0.0))
	return q


## the hour's plan afresh: the wants nobody has claimed go, the claimed stay (in their order)
static func reopen(b: Dictionary) -> void:
	var ws: Dictionary = b["wants"]
	for k: Variant in ws.keys():
		if str((ws[k] as Dictionary).get("by", "")) == "":
			ws.erase(k)


## whether a carrier may take a want: its kind, and a hoist only between its two ends
static func can_take(cr: Dictionary, w: Dictionary) -> bool:
	if cr.is_empty():
		return true
	var k: String = str(w.get("kind", ""))
	if k != "" and k != str(cr.get("kind", "")):
		return false
	var ends: Array = cr.get("ends", [])
	if not ends.is_empty() and not (str(w["from"]) in ends and str(w["to"]) in ends):
		return false
	var ports: Array = cr.get("ports", [])
	if not ports.is_empty() and not (str(w["to"]) in ports or str(w["from"]) in ports):
		return false
	return true


## a carrier claims the nearest open want by its source's door (`door_of(from) -> Vector2`); one out of its own place
## `own` counts at a quarter of the squared distance; `cr` (a carrier record, optional) must be able to take it ->
## the want (empty: none), marked `by`
## opts (step 7c): `dist(here, from) -> metres` in place of the line to the door (Loj: the walk's minutes), `ok(w) ->
## bool` (Kautoa: a porter's beat), `max_d` (metres, by the same measure). Own-place wants still count at a quarter
static func claim(b: Dictionary, here: Vector2, door_of: Callable, own: String, by: String, cr: Dictionary = {}, opts: Dictionary = {}) -> Dictionary:
	return _nearest_open(wants(b), here, door_of, own, by, cr, opts)


static func _nearest_open(list: Array, here: Vector2, door_of: Callable, own: String, by: String, cr: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var dist: Callable = opts.get("dist", Callable())
	var ok: Callable = opts.get("ok", Callable())
	var max_d: float = float(opts.get("max_d", INF))
	var max_d2 := max_d * max_d if max_d < INF else INF
	var best: Dictionary = {}
	var bd := 1e18
	for w_v: Variant in list:
		var w: Dictionary = w_v
		if str(w["by"]) != "" or not can_take(cr, w):
			continue
		var d: float
		if dist.is_valid():
			d = float(dist.call(here, str(w["from"])))
			d *= d
		else:
			d = (door_of.call(str(w["from"])) as Vector2).distance_squared_to(here)
		if d > max_d2:
			continue
		if ok.is_valid() and not bool(ok.call(w)):
			continue
		if str(w["from"]) == own:
			d *= 0.25
		if d < bd:
			bd = d
			best = w
	if not best.is_empty():
		best["by"] = by
	return best


## q kg of a want taken up at its source: on its way now
static func take_up(w: Dictionary, q: float) -> void:
	w["carrying"] = float(w.get("carrying", 0.0)) + q


## q kg of a want landed at its end: no longer owed, no longer carried
static func landed(w: Dictionary, q: float) -> void:
	w["kg"] = float(w["kg"]) - q
	w["carrying"] = maxf(0.0, float(w.get("carrying", 0.0)) - q)


## a carrier lets its want go: done (under `min_kg` left) or a load of its own off the book (`farm`), it leaves the book;
## else it is open again
static func let_go(b: Dictionary, w: Dictionary, min_kg: float = MIN_JOB_KG) -> void:
	if w.is_empty():
		return
	if float(w["kg"]) < min_kg or bool(w.get("farm", false)):
		drop(b, w)
	else:
		w["by"] = ""


## a want off the book (nothing to take at its source, or closed)
static func drop(b: Dictionary, w: Dictionary) -> void:
	var ws: Dictionary = b["wants"]
	var key: String = str(w.get("key", ""))
	if ws.has(key) and is_same(ws[key], w):
		ws.erase(key)


## past its due minute (a want with no time set is never late)
static func late(w: Dictionary, now: float) -> bool:
	return float(w.get("due", -1.0)) >= 0.0 and now > float(w["due"])


# ---------------------------------------------------------------- carriers on the book

## a carrier record: kind (KINDS), id, its hold {cap_kg, cap_m3 (-1: not bounded by volume)}, a load {good: kg};
## opts: cap_kg, cap_m3, ends (a hoist's two places), members (a team's carrier records), any field of the host's own
static func carrier(kind: String, id: String, opts: Dictionary = {}) -> Dictionary:
	var cr := {"id": id, "kind": kind, "cap_kg": float(opts.get("cap_kg", 0.0)), "cap_m3": float(opts.get("cap_m3", -1.0)),
		"load": {}, "ends": opts.get("ends", []), "members": opts.get("members", [])}
	for k: Variant in opts:
		if not cr.has(k):
			cr[k] = opts[k]
	return cr


## a porter: one person's strength by age (`CARRY_KG`, or the host's table)
static func porter(id: String, age: String = "adult", table: Dictionary = CARRY_KG) -> Dictionary:
	return carrier("porter", id, {"cap_kg": strength(age, table)})


## a team haul: a load too big for one, carried by several (a crate two carry, a litter): their strengths summed
static func team(id: String, members: Array) -> Dictionary:
	var cap := 0.0
	for m_v: Variant in members:
		cap += float((m_v as Dictionary)["cap_kg"])
	return carrier("team", id, {"cap_kg": cap, "members": members})


## a ship: its hold (kg, and m3 when bounded), its berth and the ports it sails to. A want it takes is bound to one of
## its ports or comes from one (`ports`: its berth and its ports); a port may be an abstract town's id (Kautoa's lakatoi
## and oruwa to Valapo): the host lands the load into that town's books (`ktown_abstract`, `ktown_trade`)
static func ship(id: String, hold_kg: float, berth: String, ports: Array, opts: Dictionary = {}) -> Dictionary:
	var o := opts.duplicate()
	o["cap_kg"] = hold_kg
	o["berth"] = berth
	o["ports"] = [berth] + ports
	return carrier("ship", id, o)


## the volume a load takes, m3, from each good's bulk density (kg/m3; a good with none counts no volume)
static func load_m3(load: Dictionary, density: Dictionary) -> float:
	var v := 0.0
	for g: Variant in load:
		var d := float(density.get(g, 0.0))
		if d > 0.0:
			v += float(load[g]) / d
	return v


## the room a carrier has left for a good, kg: its mass left, and its volume left at the good's density
## (CARGO.md: min(cap_kg, cap_m3 x density))
static func room_of(cr: Dictionary, g: String, density: Dictionary = {}) -> float:
	var ld: Dictionary = cr["load"]
	var r: float = maxf(0.0, float(cr["cap_kg"]) - load_kg(ld))
	var cap_m3 := float(cr.get("cap_m3", -1.0))
	var d := float(density.get(g, 0.0))
	if cap_m3 >= 0.0 and d > 0.0:
		r = minf(r, maxf(0.0, cap_m3 - load_m3(ld, density)) * d)
	return r


# ---------------------------------------------------------------- the standing want's key

static func order_key(from_id: String, to_id: String, g: String) -> String:
	return "%s>%s>%s" % [from_id, to_id, g]


# ---------------------------------------------------------------- haul levels (Longsong)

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
