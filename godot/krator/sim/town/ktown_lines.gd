class_name KTownLines
extends RefCounted
## A works' lines on the shared registry (krator/sim/registry.json, KTownRegistry; RECONCILE.md "Erewhon and Longsong on
## the registry"): what Esper's _place_lines and _produce_hour do, once, for every town after it. A works names its lines
## as [recipe, posts, station kind, power] with, when the town calls the make by its own name, a fifth item {good: name}.
## `place` reads and gates them; `run` works them for a stretch of time on the hands there. The host keeps the stock, the
## containers, the books and the governor: `run` changes the stock and the hold and says what was used and made.
##
## A town whose goods have names of their own (Longsong's barley is the registry's grain) passes `names`
## {registry good: town good}: the recipe is copied under the town's names, its kilos and minutes untouched.
## Plain data and static functions; no node, no draw.

const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const MERGE_H := 0.5      # batches of one recipe started this close together wait as one (a host that steps by the minute)


## a worker as KTownWork.work_factor reads one, for a town that keeps no skill by trade yet
static func worker(rc: Dictionary, skill: float = 50.0, tool: String = "common") -> Dictionary:
	return {"skill": {str(rc.get("trade", "")): skill}, "tool": tool}


static func _named(goods: Dictionary, names: Dictionary) -> Dictionary:
	var out := {}
	for k: Variant in goods:
		var parts: Array = []
		for g: String in str(k).split("|"):
			parts.append(str(names.get(g, g)))
		out["|".join(PackedStringArray(parts))] = float(goods[k])
	return out


static func _crew(rc: Dictionary, n: int) -> Array:
	var crew: Array = []
	for k in range(n):
		crew.append(worker(rc))
	return crew


## the lines of a works -> {lines: [{rid, rc, posts, station, nominal}], posts, in, out, refused: ["recipe:why"]}. `in` and
## `out` are the governor's view: the works' outside inputs and outputs an hour at full posts, what it both makes and works
## up left out. `at`: {region, techs} of its polity
static func place(reg: RefCounted, at: Dictionary, specs: Array, names: Dictionary = {}) -> Dictionary:
	var lines: Array = []
	var refused: Array = []
	var posts := 0
	for ln_v: Variant in specs:
		var ln: Array = ln_v
		var rc: Dictionary = reg.call("recipe", str(ln[0]))
		var st: Dictionary = reg.call("station_at", str(ln[2]), str(ln[3]))
		var why: String = "recipe" if rc.is_empty() else KTownWork.can_make(rc, {"region": at.get("region", ""), "techs": at.get("techs", []), "station": st})
		if why != "":
			refused.append("%s:%s" % [ln[0], why])
			continue
		var out_names := names.duplicate()
		if ln.size() > 4:
			out_names.merge(ln[4], true)
		if not out_names.is_empty():
			rc = rc.duplicate()
			rc["in"] = _named(rc["in"], names)
			rc["out"] = _named(rc["out"], out_names)
		var nominal: float = KTownWork.per_hour(rc) * KTownWork.crew_factor(rc, _crew(rc, int(ln[1])), st, {}, reg.call("table"))
		lines.append({"rid": str(ln[0]), "rc": rc, "posts": int(ln[1]), "station": st, "nominal": nominal})
		posts += int(ln[1])
	var ins := {}
	var outs := {}
	for l2: Dictionary in lines:
		var rin: Dictionary = KTownWork.pick_inputs((l2["rc"] as Dictionary)["in"], {})
		for g: String in rin:
			ins[g] = float(ins.get(g, 0.0)) + float(rin[g]) * float(l2["nominal"])
		for g2: String in ((l2["rc"] as Dictionary)["out"] as Dictionary):
			outs[g2] = float(outs.get(g2, 0.0)) + float(l2["rc"]["out"][g2]) * float(l2["nominal"])
	for g3: String in outs.keys():
		if ins.has(g3):
			ins.erase(g3)
			outs.erase(g3)
	return {"lines": lines, "posts": posts, "in": ins, "out": outs, "refused": refused}


## the hands present split over the lines, each to the line least manned for its posts -> [n a line]
static func split(hands: int, lines: Array) -> Array:
	var out: Array = []
	out.resize(lines.size())
	out.fill(0)
	for n in range(hands):
		var best := -1
		var br := INF
		for li in range(lines.size()):
			var posts: int = int((lines[li] as Dictionary)["posts"])
			if int(out[li]) >= posts:
				continue
			var r: float = float(out[li]) / float(posts)
			if r < br:
				br = r
				best = li
		if best < 0:
			break
		out[best] = int(out[best]) + 1
	return out


## the governor's view of the works together: {works id: {in, out}} -> [recipes, ins] as KTownGovern.look takes them (each
## good's inputs a kilo made, averaged over the works that make it; water is drawn, not kept)
static func govern_view(works: Dictionary) -> Array:
	var recipes := {}
	var ins := {}
	var n_in := {}
	for id: Variant in works:
		var outs: Dictionary = works[id]["out"]
		if outs.is_empty():
			continue
		recipes[id] = {"out": outs.keys()}
		var o_sum := 0.0
		for og: Variant in outs:
			o_sum += float(outs[og])
		for og2: Variant in outs:
			if not ins.has(og2):
				ins[og2] = {}
			n_in[og2] = int(n_in.get(og2, 0)) + 1
			for ig: Variant in (works[id]["in"] as Dictionary):
				if str(ig) != "water":
					ins[og2][ig] = float((ins[og2] as Dictionary).get(ig, 0.0)) + float(works[id]["in"][ig]) / maxf(o_sum, 1e-6)
	for og3: Variant in ins:
		for ig2: Variant in ins[og3]:
			ins[og3][ig2] = float(ins[og3][ig2]) / float(n_in[og3])
	return [recipes, ins]


## what has waited out its hold by game hour `now_h`, into the stock -> {good: kg} (the host books it made)
static func come_due(store: Dictionary, now_h: float) -> Dictionary:
	var due: Dictionary = KTownWork.hold_due(store["hold"], now_h)
	var st: Dictionary = store["stock"]
	for g: String in due:
		st[g] = float(st.get(g, 0.0)) + float(due[g])
	return due


## what a store holds, kg and m3, its waiting batches counted in
static func held(store: Dictionary, dens: Dictionary) -> Vector2:
	var h := KTownWork.hold_held(store.get("hold", []), dens)
	var st: Dictionary = store["stock"]
	for g: Variant in st:
		var q := float(st[g])
		if q > 0.0:
			h += Vector2(q, q / float(dens.get(g, 500.0)))
	return h


## `dt_h` hours' work on `store` ({stock, hold, lines, cap_kg, cap_m3}) by `hands` -> {used: {good: kg}, made: {good: kg}, full}.
## batches = per_hour(rc) x crew_factor(the hands on the line, its station, the space) x the governor's k x dt_h, as far as
## the inputs on hand, the room in the containers and `left` allow. A batch with a hold_h takes its inputs now; its output
## comes out through come_due. Water is drawn as it is used (in both used and made).
## o: {now_h, dt_h (1), k (1.0, or a Callable (line index) -> k), space, table, dens, left {good: kg the town may still make},
##     short {good: kg wanted and not had}, diag {recipe: [hand-hours, k x hours, hours, batches by hands, after inputs, after
##     room]}, batches {recipe: n}}
static func run(store: Dictionary, hands: int, o: Dictionary) -> Dictionary:
	var used := {}
	var made := {}
	var full := false
	var lines: Array = store["lines"]
	var st: Dictionary = store["stock"]
	var dt_h: float = float(o.get("dt_h", 1.0))
	var dens: Dictionary = o["dens"]
	var left: Dictionary = o.get("left", {})
	var diag: Dictionary = o.get("diag", {})
	var n_b: Dictionary = o.get("batches", {})
	var on := split(hands, lines)
	for li in range(lines.size()):
		if int(on[li]) <= 0:
			continue
		var ln: Dictionary = lines[li]
		var rid := str(ln["rid"])
		var rc: Dictionary = ln["rc"]
		var outs: Dictionary = rc["out"]
		var k: float = float((o["k"] as Callable).call(li)) if o.get("k") is Callable else float(o.get("k", 1.0))
		var b: float = dt_h * k * KTownWork.per_hour(rc) * KTownWork.crew_factor(rc, _crew(rc, int(on[li])), ln["station"], o.get("space", {}),
			o.get("table", KTownWork.NEUTRAL))
		var ins: Dictionary = KTownWork.pick_inputs(rc["in"], st)
		var dl: Array = diag.get(rid, [0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
		dl[0] = float(dl[0]) + float(on[li]) * dt_h
		dl[1] = float(dl[1]) + k * dt_h
		dl[2] = float(dl[2]) + dt_h
		dl[3] = float(dl[3]) + b
		b = KTownWork.inputs_limit(ins, st, b, ["water"], o.get("short"))
		dl[4] = float(dl[4]) + b
		# the room: what it makes less what it uses, the waiting batches counted in
		var net := Vector2.ZERO
		for g: String in outs:
			net += Vector2(float(outs[g]), float(outs[g]) / float(dens.get(g, 500.0)))
		for g2: String in ins:
			if g2 != "water":
				net -= Vector2(float(ins[g2]), float(ins[g2]) / float(dens.get(g2, 500.0)))
		var h := held(store, dens)
		var was := b
		if net.x > 1e-9:
			b = minf(b, maxf(0.0, float(store.get("cap_kg", 0.0)) - h.x) / net.x)
		if net.y > 1e-12:
			b = minf(b, maxf(0.0, float(store.get("cap_m3", 0.0)) - h.y) / net.y)
		full = full or b < was - 1e-6
		for g3: String in outs:
			if left.has(g3):
				b = minf(b, float(left[g3]) / float(outs[g3]))
		dl[5] = float(dl[5]) + maxf(b, 0.0)
		diag[rid] = dl
		if b <= 1e-9:
			continue
		for g4: String in ins:
			var q: float = float(ins[g4]) * b
			used[g4] = float(used.get(g4, 0.0)) + q
			if g4 == "water":
				made[g4] = float(made.get(g4, 0.0)) + q
			else:
				st[g4] = maxf(0.0, float(st[g4]) - q)
		var hold: Array = store["hold"]
		var now_out: Dictionary = KTownWork.hold_start(hold, rc, b, float(o["now_h"]))
		_merge_last(hold)
		for g5: String in now_out:
			st[g5] = float(st.get(g5, 0.0)) + float(now_out[g5])
			made[g5] = float(made.get(g5, 0.0)) + float(now_out[g5])
		for g6: String in outs:
			if left.has(g6):
				left[g6] = maxf(0.0, float(left[g6]) - float(outs[g6]) * b)
		n_b[rid] = float(n_b.get(rid, 0.0)) + b
	return {"used": used, "made": made, "full": full}


## the batch just started joined to the last one of its recipe when they come due within MERGE_H (at the earlier's time)
static func _merge_last(hold: Array) -> void:
	if hold.size() < 2:
		return
	var b: Dictionary = hold[-1]
	for i in range(hold.size() - 2, maxi(-1, hold.size() - 12), -1):
		var a: Dictionary = hold[i]
		if str(a["rid"]) == str(b["rid"]) and (a["out"] as Dictionary).keys() == (b["out"] as Dictionary).keys():
			if absf(float(b["due"]) - float(a["due"])) <= MERGE_H:
				for g: String in (b["out"] as Dictionary):
					a["out"][g] = float(a["out"][g]) + float(b["out"][g])
				hold.pop_back()
			return


## what bounded each line, for an audit's print: its hand-hours, the governor's mean rate, and the batches its hands allowed,
## after the inputs on hand, after the room; then what the works went short of
static func report(diag: Dictionary, short: Dictionary) -> Array:
	var out: Array = []
	for rid: String in diag:
		var d: Array = diag[rid]
		out.append("line %s: %.0f hand-hours over %.0f h, governor %.2f; batches %.2f by hands, %.2f after inputs, %.2f after room" % [rid, float(d[0]),
			float(d[2]), float(d[1]) / maxf(1e-6, float(d[2])), float(d[3]), float(d[4]), float(d[5])])
	var parts: Array = []
	for g: String in short:
		parts.append("%s %.1f" % [g, float(short[g])])
	out.append("works short of (kg): %s" % ("nothing" if parts.is_empty() else ", ".join(PackedStringArray(parts))))
	return out
