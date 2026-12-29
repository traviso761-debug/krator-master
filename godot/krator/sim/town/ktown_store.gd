extends RefCounted
## A town's stores and carriers as bounded holders (godot/krator/CARGO.md; RECONCILE.md step 3, taken from Esper's
## es_sim_layer.gd and es_goods.gd, the copies Longsong's ov_monastery_econ.gd kept, and Skywatch's sections). Plain data
## and pure rules: nothing here touches a node or draws a random number.
##
##   const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
##
## A STORE is a Dictionary the town keeps, read and written here in place:
##   stock: {good: kg}                what it holds
##   cap_kg, cap_m3                   what its drawn containers hold, together (0 or absent: it holds nothing)
##   gen_kg, gen_m3 (optional)        the share of that in its laid pieces, when it also has kit bulk bins
##   bulk (optional)                  {m3, goods: [..]}: a kit's own bins (Esper's granary, its silos), bounded on their own
##                                    (their kg is their m3 x BEAR_KG_M3)
## A good's room is min(the kg left, the m3 left x its density): `room_for`. `put` lays in what fits and gives back
## what did: the rest is the caller's overflow, reported (`over`), never written. `take` gives up to what is there.
##
## A LOAD (a bag, a cart's bed, a caravan's hold) is {good: kg} with a cap_kg and cap_m3 of its own: `load_room`, and
## `fit_load` to scale a manifest down to a hold (Longsong's caravans).
##
## SECTIONS (Skywatch): a hold cut into sections, each taking one good at a time up to its own cap, in whole units:
## `sections_fill` lays a stock into them (the assignment kept between calls, as Skywatch's `sec_goods`), and
## `sections_room` is the room a good has in them. A section is {accepts: [goods], ...}; its cap for a good is the
## caller's `sec_cap(sec, good) -> units` (Skywatch: whole units from the section's kg and m3).
##
## CONTAINERS: `piece_rule(key)` is what a drawn piece holds, [kg, m3], by its rule in cargo_amounts.json, else the
## catalog's container spec drawn as that piece (KratorItemCatalog.BASE_CONTAINER_SPECS by `cat_proto`), else [] (the
## town falls back on its own measure and must count the piece as assumed: the audit's I4 holding assumed).

const BEAR_KG_M3 := 1100.0          # the most a cubic metre of a bulk bin bears (Esper)
const CARGO_AMOUNTS := "res://data/props/trade/cargo_amounts.json"
const EPS_ROOM := 1e-6              # the room is shaved by this, so a store filled to its room never reads over


## what a store holds now: (kg, m3), the goods at their densities (`d_default` for a good the table lacks)
static func held(store: Dictionary, dens: Dictionary, d_default: float = 500.0) -> Vector2:
	var kg := 0.0
	var m3 := 0.0
	var st: Dictionary = store["stock"]
	for g: Variant in st.keys():
		var q := float(st[g])
		if q > 0.0:
			kg += q
			m3 += q / float(dens.get(g, d_default))
	return Vector2(kg, m3)


## the room a store has left for a good, kg: its bulk bins for the goods they take, its laid pieces for the rest (each
## compartment bounded on its own, so the whole never holds more than both)
static func room_for(store: Dictionary, g: String, dens: Dictionary, d_default: float = 500.0) -> float:
	if float(store.get("cap_kg", 0.0)) <= 0.0:
		return 0.0
	var bulk: Dictionary = store.get("bulk", {})
	var in_bulk: bool = not bulk.is_empty() and (bulk["goods"] as Array).has(g)
	var kg := 0.0
	var m3 := 0.0
	var st: Dictionary = store["stock"]
	for g2: Variant in st.keys():
		var q := float(st[g2])
		if q <= 0.0 or (not bulk.is_empty() and (bulk["goods"] as Array).has(g2)) != in_bulk:
			continue
		kg += q
		m3 += q / float(dens.get(g2, d_default))
	var cap_m3: float = float(bulk["m3"]) if in_bulk else float(store.get("gen_m3", store["cap_m3"]))
	var cap_kg: float = cap_m3 * BEAR_KG_M3 if in_bulk else float(store.get("gen_kg", store["cap_kg"]))
	return maxf(0.0, minf(cap_kg - kg, (cap_m3 - m3) * float(dens.get(g, d_default))) - EPS_ROOM)


## lay up to kg of a good into a store -> what fitted. What did not fit is added to `over` ({good: kg}) when given: the
## caller reports it (an error the sim must not make, CARGO.md), and it is never written into the stock
static func put(store: Dictionary, g: String, kg: float, dens: Dictionary, over: Variant = null, d_default: float = 500.0) -> float:
	var q := minf(kg, room_for(store, g, dens, d_default))
	if over is Dictionary and kg - maxf(q, 0.0) > 1e-9:
		(over as Dictionary)[g] = float((over as Dictionary).get(g, 0.0)) + kg - maxf(q, 0.0)
	if q <= 0.0:
		return 0.0
	(store["stock"] as Dictionary)[g] = float((store["stock"] as Dictionary).get(g, 0.0)) + q
	return q


## take up to kg of a good from a store -> what it got
static func take(store: Dictionary, g: String, kg: float) -> float:
	var q := minf(kg, float((store["stock"] as Dictionary).get(g, 0.0)))
	if q <= 0.0:
		return 0.0
	(store["stock"] as Dictionary)[g] = float((store["stock"] as Dictionary)[g]) - q
	return q


## the kg a load ({good: kg}) holds
static func load_kg(load: Dictionary) -> float:
	var kg := 0.0
	for g: Variant in load.keys():
		kg += float(load[g])
	return kg


## the room a load has left for a good, kg, in a hold of cap_kg and cap_m3 (cap_m3 < 0: bounded by kg alone, a bag)
static func load_room(load: Dictionary, g: String, cap_kg: float, cap_m3: float, dens: Dictionary, d_default: float = 500.0) -> float:
	var kg := 0.0
	var m3 := 0.0
	for g2: Variant in load.keys():
		kg += float(load[g2])
		m3 += float(load[g2]) / float(dens.get(g2, d_default))
	if cap_m3 < 0.0:
		return maxf(0.0, cap_kg - kg)
	return maxf(0.0, minf(cap_kg - kg, (cap_m3 - m3) * float(dens.get(g, d_default))))


## a manifest ({good: kg}) scaled down together to fit a hold of cap_kg and cap_m3 -> {good: kg}
static func fit_load(goods: Dictionary, cap_kg: float, cap_m3: float, dens: Dictionary, d_default: float = 500.0) -> Dictionary:
	var kg := 0.0
	var m3 := 0.0
	for g: Variant in goods:
		kg += float(goods[g])
		m3 += float(goods[g]) / float(dens.get(g, d_default))
	var sc := minf(1.0, minf(cap_kg / maxf(kg, 1e-6), cap_m3 / maxf(m3, 1e-9)))
	var out := {}
	for g2: Variant in goods:
		out[g2] = float(goods[g2]) * sc
	return out


## ---------------------------------------------------------------------------------------------------------- sections
## a hold's sections filled from a stock: the sections already given a good keep it as far as it goes (the rest given
## up), the outputs in `outs` each hold back the last empty section that takes them (so a works' inputs cannot fill every
## section and leave its make no room), and what is left goes into the empty sections that take it, the goods in name
## order. `assign` ([good or ""] by section) is the kept assignment, updated in place. -> {fill: [[good, units]] by
## section, over: {good: units that do not fit}, reserved: {section index: good}}
static func sections_fill(secs: Array, assign: Array, stock: Dictionary, sec_cap: Callable, outs: Array = []) -> Dictionary:
	if assign.size() != secs.size():
		assign.resize(secs.size())
		assign.fill("")
	var left: Dictionary = {}
	for g_v: Variant in stock:
		if float(stock[g_v]) > 1e-6:
			left[str(g_v)] = float(stock[g_v])
	var fill: Array = []
	fill.resize(secs.size())
	for i: int in range(secs.size()):
		fill[i] = ["", 0.0]
		var g: String = str(assign[i])
		if g == "":
			continue
		var q: float = float(left.get(g, 0.0))
		if q <= 1e-6:
			assign[i] = ""
			continue
		var t: float = minf(q, float(sec_cap.call(secs[i], g)))
		fill[i] = [g, t]
		left[g] = q - t
	var reserved: Dictionary = {}
	var names: Array = outs.duplicate()
	names.sort()
	for og_v: Variant in names:
		var og: String = str(og_v)
		if assign.has(og):
			continue
		for i3: int in range(secs.size() - 1, -1, -1):
			if str(assign[i3]) == "" and not reserved.has(i3) and ((secs[i3] as Dictionary)["accepts"] as Array).has(og) and float(sec_cap.call(secs[i3], og)) > 0.0:
				reserved[i3] = og
				break
	var goods: Array = left.keys()
	goods.sort()
	var over: Dictionary = {}
	for g_v2: Variant in goods:
		var g2: String = str(g_v2)
		var q2: float = float(left[g2])
		for i2: int in range(secs.size()):
			if q2 <= 1e-6:
				break
			var sec: Dictionary = secs[i2]
			if str(assign[i2]) != "" or not (sec["accepts"] as Array).has(g2):
				continue
			if reserved.has(i2) and str(reserved[i2]) != g2:
				continue
			var cap: float = float(sec_cap.call(sec, g2))
			if cap <= 0.0:
				continue
			var t2: float = minf(q2, cap)
			assign[i2] = g2
			fill[i2] = [g2, t2]
			q2 -= t2
		if q2 > 1e-3:
			over[g2] = q2
	return {"fill": fill, "over": over, "reserved": reserved}


## the room a good has in a hold's sections (units), from `sections_fill`'s answer: what is left in the sections holding
## it and the empty ones that take it (not those held back for another good); none while any of it is already over
static func sections_room(secs: Array, hold: Dictionary, g: String, sec_cap: Callable) -> float:
	if (hold["over"] as Dictionary).has(g):
		return 0.0
	var room := 0.0
	var resv: Dictionary = hold.get("reserved", {})
	for i: int in range(secs.size()):
		var f: Array = (hold["fill"] as Array)[i]
		var sec: Dictionary = secs[i]
		if str(f[0]) == g:
			room += float(sec_cap.call(sec, g)) - float(f[1])
		elif resv.has(i) and str(resv[i]) != g:
			continue
		elif str(f[0]) == "" and (sec["accepts"] as Array).has(g):
			room += float(sec_cap.call(sec, g))
	return maxf(0.0, room)


## -------------------------------------------------------------------------------------------------------- containers
static var _rules := {}


## what a drawn piece holds, [kg, m3]: its rule in cargo_amounts.json, else the catalog's container spec drawn as this
## piece; [] when neither knows it
static func piece_rule(key: String) -> Array:
	if _rules.is_empty():
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(CARGO_AMOUNTS))
		_rules = ((doc as Dictionary).get("props", {}) if doc is Dictionary else {}) as Dictionary
		_rules["__loaded"] = true
	if _rules.has(key):
		var r: Dictionary = _rules[key]
		return [float(r.get("holds_kg", 0.0)), float(r.get("holds_m3", 0.0))]
	for spec: Dictionary in KratorItemCatalog.BASE_CONTAINER_SPECS.values():
		if str(spec.get("cat_proto", "")) == key:
			return [float(spec["cap_kg"]), float(spec["cap_m3"])]
	return []
