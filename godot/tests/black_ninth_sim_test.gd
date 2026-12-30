extends SceneTree
## The residents of the Black Ninth (black_ninth/bn_sim_layer.gd): a whole week of it, by the minute. Everybody has a bed and a way to it; each raid leaves and comes
## home on its day, with what is in the book; each visit happens; nothing is lost, nobody is stacked, nobody sleeps out of his bed, and while a raid is out its beds,
## nets and hooks are empty. Each check is fed one fault on purpose. The shared audit is tests/sim/town_audit.gd -- --town=black_ninth.
##   godot --headless --path godot --script res://tests/black_ninth_sim_test.gd          (about half a minute)      -- --days=7 --log
const SimPlan := preload("res://black_ninth/bn_sim_plan.gd")
const SimLayer := preload("res://black_ninth/bn_sim_layer.gd")
const Week := preload("res://black_ninth/bn_sim_week.gd")
const KMover := preload("res://krator/kmover.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const Says := preload("res://black_ninth/bn_sim_says.gd")
const Deal := preload("res://black_ninth/bn_sim_deal.gd")
const DAYS := ["mande", "tyusde", "vensde", "tarsde", "phiraide", "saarde", "sande"]
## what must happen between Manḍē 17:42 and the same hour a week later: [what (`events`), the day of the week, from, to]
const MUST := [["smuggler home sets out", 0, 17.9, 18.4], ["smuggler home is there", 0, 19.2, 19.8], ["smuggler away sets out", 1, 1.9, 2.4], ["great home sets out", 1, 2.9, 3.3], ["great home is there", 1, 4.2, 4.9], ["fence home is there", 1, 20.2, 20.9],
	["fence away sets out", 2, 0.7, 1.2], ["small away sets out", 2, 20.8, 21.3], ["small home is there", 3, 4.9, 5.4], ["scouts home is there", 3, 16.0, 17.8], ["spy home is there", 3, 19.6, 21.4], ["spy away sets out", 4, 0.4, 1.0], ["drover home is there", 4, 7.2, 8.0],
	["stranger home is there", 4, 7.7, 8.5], ["bashi home is there", 4, 9.0, 9.9], ["bashi away sets out", 4, 15.3, 16.2], ["scouts away sets out", 5, 4.2, 4.6], ["toll away sets out", 5, 6.9, 7.2], ["toll home sets out", 5, 16.8, 17.2], ["great away sets out", 6, 21.9, 22.3]]


## what the layer needs of KratorSimCrowd in its external mode
class PoolStub:
	extends Node3D
	var spawn_specs: Array[Dictionary] = []
	var external_sim_driven := false
	var spawn_batch_per_frame := 0
	var npcs: Array = []
	var bound := {}
	var steps := 0

	func fill() -> void:
		for s: Dictionary in spawn_specs:
			npcs.append({"spec": s, "world_pos": Vector3.INF, "yaw": 0.0, "moving": false, "idle_clip": ""})

	func step_external_pool(_dt: float, _cam: Vector3, slots: Dictionary) -> void:
		bound = slots.duplicate()
		steps += 1


## what talk asks of the scene: its flags, and the visitor's bag
class HostStub:
	extends Node
	var flags := {}
	var touch := TouchStub.new()
	var rang := 0
	var clock := 0.0
	var rung: Array = []      # [day of the week, hour, what]

	func has(f: String) -> bool:
		return flags.has(f) and bool(flags[f])

	func flag(f: String, d: Variant = null) -> Variant:
		return flags.get(f, d)

	func carries(it: String) -> bool:
		return int(touch.inv.call("count", "bn_" + it)) > 0

	func sound(n: String, _at: Vector3, _k: float) -> void:
		rang += 1
		rung.append([posmod(int(clock / 1440.0), 7), snappedf(fposmod(clock / 60.0, 24.0), 0.01), n])


class TouchStub:
	extends RefCounted
	var inv: RefCounted


var passed := 0
var failed := 0
var frames := 0
var done := false


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why.left(700))


## a check, and the same check on something that is wrong: it must say so
func both(name: String, bad: Array, fault: Array) -> void:
	ok(name, bad.is_empty(), "%d: %s" % [bad.size(), "; ".join(PackedStringArray(bad.slice(0, 6).map(func(x: Variant) -> String: return str(x))))])
	ok("   and it sees one that is wrong", not fault.is_empty())


func _process(_d: float) -> bool:
	frames += 1
	if done or frames > 5:
		if not done:
			print("KTEST-END code=1")
			quit(1)
		return true
	done = true
	_run()
	print("black_ninth_sim: %d passed, %d failed" % [passed, failed])
	print("KTEST-END code=%d" % (1 if failed > 0 else 0))
	quit(1 if failed > 0 else 0)
	return true


# ------------------------------------------------------------------ the checks, each a function of what it looks at
## beds nobody can walk to from the gate
static func no_way(sim: Node3D, people: Array) -> Array:
	var bad: Array = []
	var from: int = sim.call("_node_of", "gate")
	for c: Dictionary in people:
		if not bool(c["resident"]):
			continue
		if str(c["berth"]) == "":
			bad.append("%s has no bed" % c["id"])
		elif int(c["bed_node"]) != from and (sim.call("route", from, int(c["bed_node"])) as PackedInt32Array).is_empty():
			bad.append("%s cannot get to %s" % [c["id"], c["berth"]])
	return bad


static func missing(events: Array, day0: int) -> Array:
	var bad: Array = []
	for m: Array in MUST:
		var hit := false
		for e: Dictionary in events:
			var D := int(floorf(float(e["t"]) / 1440.0))
			var h := fposmod(float(e["t"]) / 60.0, 24.0)
			hit = hit or str(e["kind"]) == str(m[0]) and posmod(D, 7) == int(m[1]) and D >= day0 and h >= float(m[2]) and h <= float(m[3])
		if not hit:
			bad.append("%s on %s between %.1f and %.1f" % [m[0], DAYS[m[1]], m[2], m[3]])
	return bad


## the horn twice when the great raid is at the foot of the stair, the drum three times when it goes; a bell for whoever comes up with something to sell; the gong before
## the Turning. And nothing else all week
static func unheard(rung: Array) -> Array:
	var bad: Array = []
	var n := {}
	for q: Array in rung:
		var k := "%s on %s" % [q[2], DAYS[q[0]]]
		n[k] = int(n.get(k, 0)) + 1
	var want := {"horn on tyusde": 2, "drum on sande": 3, "gong on sande": 3, "bell on mande": 1, "bell on phiraide": 2}
	for k: String in want:
		if int(n.get(k, 0)) != int(want[k]):
			bad.append("%s: %d times, not %d" % [k, int(n.get(k, 0)), want[k]])
	for k: String in n:
		if not want.has(k):
			bad.append("%s, for no reason" % k)
	return bad


## people who are said to be out on a raid and are in the house, or asleep in a bed that ought to be empty
static func at_home(people: Array, out: Dictionary, t: float) -> Array:
	var bad: Array = []
	for c: Dictionary in people:
		var gone := false
		var raid := ""
		var ropes := str(c["role"]) == "shadow" and int(c["k"]) in Week.GREAT_SHADOWS and not (posmod(int(floorf(t / 1440.0)), 7) == 1 and fposmod(t / 60.0, 24.0) > Week.ROPES_HOME - 0.25)      # (they are in their nets long before the road is)
		if bool(out["great"]) and (Week.rider_no(str(c["role"]), int(c["k"])) >= 0 or ropes):
			raid = "great"
		if bool(out["small"]) and str(c["role"]) == "shadow" and int(c["k"]) in Week.SMALL_SHADOWS:
			raid = "small"
		if raid != "" and str(c["act"]) in ["SLEEP", "EAT", "WORK", "REST", "TRAIN"] and not bool(c["away"]) and clock_in(raid, t):
			bad.append("%s is at %s (%s) while the %s raid is out" % [c["id"], c["place"], c["act"], raid])
	return bad


## the raid has been out of the house for half an hour (the last of the file sets out twenty-three minutes after the first), and does not come home in the next quarter
static func clock_in(raid: String, t: float) -> bool:
	return bool(Week.out_at(t - 30.0)[raid]) and bool(Week.out_at(t + 15.0)[raid])


## holders that hold more than their pieces do
static func overfull(sim: Node3D) -> Array:
	var bad: Array = []
	var places: Dictionary = sim.get("places")
	for id: String in places:
		var p: Dictionary = places[id]
		var v: Vector2 = sim.call("held", id)
		if v.x > float(p["cap_kg"]) + 0.01 or v.y > float(p["cap_m3"]) + 1e-4:
			bad.append("%s %.1f of %.1f kg, %.3f of %.3f m3" % [id, v.x, p["cap_kg"], v.y, p["cap_m3"]])
	for b: Dictionary in sim.get("beasts"):
		var v: Vector2 = sim.call("_m3", b["load"])
		if v.x > float(b["cap_kg"]) + 0.01 or v.y > float(b["cap_m3"]) + 1e-4:
			bad.append("%s %.1f kg" % [b["id"], v.x])
	return bad


static func books(sim: Node3D) -> Array:
	var r: Dictionary = sim.call("get_ledger_report")
	var bad: Array = []
	if float(r["max_abs_residual"]) > 1e-4:
		bad.append("goods %.5f" % float(r["max_abs_residual"]))
	if absf(float(r["money_residual"])) > 1e-4:
		bad.append("money %.5f" % float(r["money_residual"]))
	return bad


static func stacked(sim: Node3D) -> Array:
	var bad: Array = []
	if int(sim.call("stacked_pairs")) > 0:
		var L: Array = (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return bool(c["cp"]["drawn"]) and not bool(c["cp"]["moving"]) and float(sim.get("clock_min")) >= float(c["t1"]))
		for i in L.size():
			for j in i:
				if (L[i]["cp"]["pos3"] as Vector3).distance_to(L[j]["cp"]["pos3"]) < 0.6:
					bad.append("%s and %s at %s (%s, %s)" % [L[i]["id"], L[j]["id"], L[i]["on"], L[i]["act"], L[j]["act"]])
	return bad


static func off_bed(sim: Node3D) -> Array:
	var bad: Array = []
	for c: Dictionary in sim.get("citizens"):
		if str(c["act"]) == "SLEEP" and float(sim.get("clock_min")) >= float(c["t1"]) and c.get("mv_at") is Vector3 and (c["mv_at"] as Vector3).distance_to(c["bed"]) > 0.5:
			bad.append("%s %.1f m from %s" % [c["id"], (c["mv_at"] as Vector3).distance_to(c["bed"]), c["berth"]])
	return bad


## who has nothing to say for himself, or says something with a hole in it; and whoever lets slip who sweeps the yard
static func dumb(who: String, said: Array, role := "", masked := false) -> String:
	if said.size() < 2 or str(said[0]).strip_edges() == "" or str(said[1]).strip_edges() == "":
		return "%s says nothing" % who
	for s: String in [str(said[0]), str(said[1])]:
		if s.contains("{") or s.contains("}") or s.contains("  ") or s.contains("<null>"):
			return "%s: %s" % [who, s]
	if role == "abbot" and not masked and (str(said[0]) + str(said[1])).to_lower().contains("abbot"):
		return "%s says who he is: %s" % [who, said[1]]
	return ""


## one speaks to them twice, and has bought it: [what is wrong], and what it was in `got`
static func bargain(sim: Node3D, c: Dictionary, host: Node, got: Array) -> Array:
	var bad: Array = []
	var inv: RefCounted = host.touch.inv
	var coins := int(inv.call("count", "bn_qud"))
	var a := str(sim.call("known", c, host))
	var d: Dictionary = (sim.get("deal") as Dictionary).duplicate()
	if d.is_empty():
		return ["%s has nothing to sell (%s)" % [c["id"], a.left(60)]]
	var kg := float((sim.call("held", str(d["from"])) as Vector2).x)
	var id := "bn_" + str(d["item"])
	var n := int(inv.call("count", id))
	var b := str(sim.call("known", c, host))
	got.append([d["item"], d["price"], b])
	var way := 1 if str(d["kind"]) == "buy" else -1
	if int(inv.call("count", id)) != n + way:
		bad.append("%s: %d of %s, and there were %d (%s)" % [c["id"], int(inv.call("count", id)), id, n, b])
	if int(inv.call("count", "bn_qud")) != coins - way * int(d["price"]):
		bad.append("%s: %d quds left of %d, at a price of %d" % [c["id"], int(inv.call("count", "bn_qud")), coins, int(d["price"])])
	if absf(float((sim.call("held", str(d["from"])) as Vector2).x) - (kg - way * float(d["kg"]))) > 1e-4:      # (Vector2 counts in single precision)
		bad.append("%s: what lies there weighs %.3f, and weighed %.3f" % [c["id"], float((sim.call("held", str(d["from"])) as Vector2).x), kg])
	for s: String in [a, b]:
		var q := dumb(str(c["id"]), ["-", s])
		if q != "":
			bad.append(q)
	return bad


# ------------------------------------------------------------------ the run
func _run() -> void:
	var days := 7.0
	var talk := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--days="):
			days = float(a.get_slice("=", 1))
		talk = talk or a == "--log"
	var t0 := Time.get_ticks_msec()
	var pool := PoolStub.new()
	root.add_child(pool)
	var sim: Node3D = SimLayer.new()
	root.add_child(sim)
	sim.call("setup_simulation", SimPlan.make(), 182.0, 17.7, pool)
	pool.fill()
	var cits: Array = sim.get("citizens")
	var mt: Dictionary = sim.get("metrics")
	print("  set up in %d ms" % (Time.get_ticks_msec() - t0))
	# ---- who they are
	var live := cits.filter(func(c: Dictionary) -> bool: return bool(c["resident"]))
	ok("a hundred and eighteen live here, and thirty-three come and go", live.size() == 118 and cits.size() == 151, "%d and %d" % [live.size(), cits.size() - live.size()])
	var bad_bed: Dictionary = (live[3] as Dictionary).duplicate()
	bad_bed["berth"] = ""
	both("a bed each, and a way to it", no_way(sim, cits), no_way(sim, [bad_bed]))
	var names := {}
	for c: Dictionary in cits:
		names[c["person_name"]] = true
	ok("every one has a name of his people", names.size() > cits.size() * 0.7, "%d different" % names.size())
	var beds := {}
	for c: Dictionary in live:
		if not (str(c["role"]) == "sworn"):
			beds[c["berth"]] = int(beds.get(c["berth"], 0)) + 1
	ok("nobody shares one but the sworn, who take turns", beds.values().max() == 1, str(beds))
	# ---- the first evening: the great raid is out, and the scouts
	var out: Dictionary = sim.get("out")
	ok("the game begins with a raid out of the house", bool(out["great"]) and bool(out["scouts"]) and not bool(out["small"]) and not bool(out["toll"]), str(out))
	var away := live.filter(func(c: Dictionary) -> bool: return bool(c["away"]))
	ok("twenty-six of them are not here", away.size() == 26, "%d" % away.size())
	# ---- a week
	var rep := {"stack": {}, "bed": {}, "home": {}, "full": {}, "books": {}, "dumb": {}, "fast": 0, "worst": 0.0}
	var host := HostStub.new()
	host.touch.inv = KInventory.new(400.0)
	root.add_child(host)
	var stage: RefCounted = (load("res://black_ninth/bn_sim_stage.gd") as GDScript).new()
	stage.call("setup", sim, host)
	var heard := {}
	var titles := {}
	var was := {}
	var h0: float = sim.get("clock_min")
	var steps := int(days * 1440.0)
	var hungry0 := int(mt["hungry"])
	t0 = Time.get_ticks_msec()
	var walk: float = KMover.m_min("caravan") * KMover.REACH_K + KMover.SLACK_M
	for m in steps:
		sim.call("step_minutes", 1.0)
		var t: float = sim.get("clock_min")
		host.clock = t
		stage.call("calls", 3.0)
		for c: Dictionary in cits:
			var at: Vector3 = c["mv_at"]
			if was.has(c["id"]) and not bool(c["away"]) and t - float(c["back_t"]) > 1.6:
				var d := at.distance_to(was[c["id"]])
				if d > maxf(walk, float(c["speed"]) * KMover.REACH_K + KMover.SLACK_M) + 0.01:
					rep["fast"] = int(rep["fast"]) + 1
					rep["worst"] = maxf(float(rep["worst"]), d)
			was[c["id"]] = at
		if m % 60 == 31:      # (everybody is spoken to, once an hour)
			for c: Dictionary in cits:
				if bool(c["away"]):
					continue
				var d: Array = sim.call("describe", c)
				var q := dumb(str(c["id"]), d, str(c["role"]), c.has("masked"))
				if q != "":
					(rep["dumb"] as Dictionary)[q] = q
				titles[str(d[0])] = true
				heard[str(d[1])] = int(heard.get(str(d[1]), 0)) + 1
		if m % 10 == 9:
			for q: Array in [["stack", stacked(sim)], ["bed", off_bed(sim)], ["home", at_home(cits, sim.get("out"), t)], ["full", overfull(sim)], ["books", books(sim)]]:
				for x: String in q[1]:
					var k := x
					if not (rep[q[0]] as Dictionary).has(k):
						(rep[q[0]] as Dictionary)[k] = "%s %.1f: %s" % [DAYS[posmod(int(t / 1440.0), 7)], fposmod(t / 60.0, 24.0), x]
	var ms := Time.get_ticks_msec() - t0
	print("  %.1f days in %.1f s" % [days, ms / 1000.0])
	if talk:
		_tell_all(sim)
	ok("well under a minute", ms < 45000, "%d ms" % ms)
	ok("nobody is drawn faster than he walks", int(rep["fast"]) == 0, "%d times, %.1f m the longest" % [rep["fast"], rep["worst"]])
	ok("and the mover had nobody to catch up", int((mt["mover"] as Dictionary)["catchups"]) == 0, str(mt["mover"]))
	ok("there was a way everywhere", int(mt["route_failures"]) == 0, str(mt["route_failures"]))
	# ---- each check, and a fault for it
	var ev: Array = sim.get("events")
	both("every raid and every visit has its day", missing(ev, 182), missing(ev.filter(func(e: Dictionary) -> bool: return not str(e["kind"]).begins_with("great home")), 182))
	both("and what is to be heard of them is heard: %s" % str(host.rung), unheard(host.rung), unheard(host.rung.filter(func(q: Array) -> bool: return str(q[2]) != "horn")))
	host.rang = 0
	var sleeper: Dictionary = (live.filter(func(c: Dictionary) -> bool: return Week.rider_no(str(c["role"]), int(c["k"])) == 3)[0] as Dictionary).duplicate()
	sleeper.merge({"act": "SLEEP", "away": false}, true)
	both("while a raid is out nobody of it is at home", (rep["home"] as Dictionary).values(), at_home([sleeper], {"great": true, "small": false}, 182.0 * 1440.0 + 700.0))
	var A: Dictionary = {}
	var B: Dictionary = {}
	for c: Dictionary in cits:
		if bool(c["cp"]["drawn"]) and not bool(c["cp"]["moving"]) and float(sim.get("clock_min")) >= float(c["t1"]):
			if A.is_empty():
				A = c
			elif B.is_empty():
				B = c
	var keep: Vector3 = A["cp"]["pos3"]
	A["cp"]["pos3"] = (B["cp"]["pos3"] as Vector3) + Vector3(0.2, 0, 0)
	var f1 := stacked(sim)
	A["cp"]["pos3"] = keep
	both("nobody stands in somebody else", (rep["stack"] as Dictionary).values(), f1)
	var was_act := str(A["act"])
	A["act"] = "SLEEP"
	var f2 := off_bed(sim)
	A["act"] = was_act
	both("nobody sleeps out of his bed", (rep["bed"] as Dictionary).values(), f2 if (A["mv_at"] as Vector3).distance_to(A["bed"]) > 0.5 else ["-"])
	var st: Dictionary = (sim.get("places") as Dictionary)["low.heap"]["stock"]
	st["iron"] = float(st.get("iron", 0.0)) + 9000.0
	var f3 := overfull(sim)
	var f4 := books(sim)
	st["iron"] = float(st["iron"]) - 9000.0
	both("no store, chest or beast holds more than it can", (rep["full"] as Dictionary).values(), f3)
	both("the books close: goods and money", (rep["books"] as Dictionary).values(), f4)
	ok("nobody goes hungry", int(mt["hungry"]) == hungry0, "%d of %d meals, at %s" % [int(mt["hungry"]) - hungry0, int(mt["meals"]), mt.get("hungry_at", {})])
	# ---- what they say
	both("everybody has a word for whoever speaks to him, and nobody says who sweeps the yard", (rep["dumb"] as Dictionary).values(), [dumb("x", ["A novice", "{He} sweeps."]), dumb("y", ["A man who sweeps", "He is the Abbot."], "abbot")].filter(func(s: String) -> bool: return s != ""))
	ok("and it is not always the same", heard.size() > 250 and titles.size() > 40, "%d lines under %d names" % [heard.size(), titles.size()])
	# ---- what the raids brought
	var sums: Dictionary = sim.get("sums")
	var short := []
	for which: String in ["great", "small", "toll", "smugglers", "drovers"]:
		var kg := 0.0
		for g: String in sums.get(which, {}):
			kg += float(sums[which][g])
		if kg < 20.0 and (which in ["smugglers", "drovers", "toll"] or str(Week.raid(which, 26)["how"]) != "nothing"):
			short.append("%s brought %.0f kg" % [which, kg])
	ok("what was brought is in the book", short.is_empty(), str(short))
	# ---- a clock set by hand
	sim.call("jump_to", 186.0, 10.5)
	sim.call("_pose_pass", true)
	ok("set to a Firaiḍē morning there is a market", (sim.call("here", "stranger") as Array).size() == 8 and float((sim.call("held", "low.market") as Vector2).x) > 20.0, "%d strangers, %.0f kg" % [(sim.call("here", "stranger") as Array).size(), float((sim.call("held", "low.market") as Vector2).x)])
	ok("and the books still close", books(sim).is_empty(), str(books(sim)))
	# ---- to buy, and to sell
	var inv: RefCounted = host.touch.inv
	(load("res://black_ninth/bn_wares.gd") as GDScript).call("register", null)      # (a thing nobody has heard of goes into no bag)
	inv.call("add", "bn_qud", 900)
	var got: Array = []
	var bad: Array = []
	for c: Dictionary in sim.call("here", "stranger"):
		if int(c["k"]) < 5 and str(c["act"]) == "SELL" and not bool(c["cp"]["moving"]):
			bad.append_array(bargain(sim, c, host, got))
	var tills := got.size()
	sim.call("jump_to", 189.0, 21.2)      # (the next Manḍē: the ones with the mules)
	sim.call("_pose_pass", true)
	for c: Dictionary in sim.call("here", "smuggler"):
		if not Deal.stall(c).is_empty():
			bad.append_array(bargain(sim, c, host, got))
			break
	var mules := got.size() - tills
	sim.call("jump_to", 190.0, 22.0)      # (Ṭyūsḍē: the one who comes at night, and buys)
	sim.call("_pose_pass", true)
	var was_n := got.size()
	for c: Dictionary in sim.call("here", "fence"):
		if not Deal.stall(c).is_empty():
			bad.append_array(bargain(sim, c, host, got))
	ok("the market sells, the mules sell, and the one who comes at night buys", tills >= 3 and mules == 1 and got.size() - was_n == 1, "%d, %d and %d: %s" % [tills, mules, got.size() - was_n, str(got)])
	ok("a thing for its price, and by its weight", bad.is_empty() and host.rang == got.size(), "%s; %d rang" % [str(bad), host.rang])
	ok("and the books close over that too", books(sim).is_empty(), str(books(sim)))
	if talk:
		print("  -- bought and sold ", got)


func _tell_all(sim: Node3D) -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  -- events")
	for e: Dictionary in sim.get("events"):
		print("     %s %05.2f  %s" % [DAYS[posmod(int(float(e["t"]) / 1440.0), 7)], fposmod(float(e["t"]) / 60.0, 24.0), e["kind"]])
	print("  -- metrics ", mt)
	print("  -- brought and sent")
	var sums: Dictionary = sim.get("sums")
	for w: String in sums:
		print("     %-10s %s" % [w, sums[w]])
	print("  -- stores")
	for id: String in sim.get("places"):
		var st: Dictionary = (sim.get("places") as Dictionary)[id]["stock"]
		if not st.is_empty():
			var o := PackedStringArray()
			for g: String in st:
				if float(st[g]) > 0.01:
					o.append("%s %.1f" % [g, st[g]])
			print("     %-10s %s" % [id, ", ".join(o)])
	print("  -- ledger")
	var r: Dictionary = sim.call("get_ledger_report")
	for g: String in r["goods"]:
		var q: Dictionary = r["goods"][g]
		print("     %-9s closing %8.1f  made %7.1f  imported %7.1f  exported %7.1f  consumed %7.1f  spoiled %5.2f" % [g, q["closing"], q["made"], q["imported"], q["exported"], q["consumed"], q["spoiled"]])
	print("  -- purses")
	for q: Array in sim.get("ACCOUNTS"):
		print("     %-15s %.0f" % [q[0], float(sim.call("_bal", q[0]))])
	print("  -- jobs left ", (sim.get("jobs") as Array).size(), "   ", sim.call("hud_line"))
	print("  -- short ", sim.get("short"))
