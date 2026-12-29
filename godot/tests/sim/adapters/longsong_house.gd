extends RefCounted
## The adapter of Longsong, the History Monks' house (longsong/ls_sim_layer.gd, ls_sim_goods.gd), for the one town audit (tests/sim/town_audit.gd). It changes nothing in
## the sim: it turns off the scene's own clock and steps the sim a minute at a time.
##   godot --headless --path godot --script res://tests/sim/town_audit.gd -- --town=longsong_house --days=7 --no-crowd --sim --zones=none
## (`--zones=none`: the people without the building; their ways are plain data, longsong/data/walk.json.)
##
## The house stands in seventeen layers one over the other and the audit measures on the flat. So whatever goods are measured by is given with its height laid out
## sideways (`_flat`): a storey of nine metres is thirty-six metres to the audit, and a hand-over holds in three dimensions.
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const Goods := preload("res://longsong/ls_sim_goods.gd")
const EPS := 1e-5
const SHEAR := 4.0
const LONGEST := 150.0             # minutes: a day's bearer goes from the Table to the Lower Glass in 137, by the stairs of the Neck, which one goes down one way and comes up the other
const PRESENT := 16 * 60           # in the house for so much of a day, or the day's bowls are not counted (pilgrims come at noon and go in the morning)
const USE := ["EAT", "WORK", "DRILL", "WATCH", "GUARD", "SICK"]
const DOES := ["WORK", "WATCH", "READ_IN", "GUARD", "DRILL", "STUDY", "SWEEP", "CARRY", "DEBATE"]

## where somebody has to have worked: every day, and on every day but Tarsḍē, when nothing is made in the house
const ALWAYS := ["wheel"]
const WORKDAYS := ["cook", "bake", "coppers", "press", "read", "mend", "grind", "looms", "linen", "han.cook"]

var scene: Node = null
var sim: Node = null
var G: RefCounted = null
var people_a: Array = []
var _present := PackedInt32Array()
var _short_day := PackedByteArray()
var _walk0 := 0.0
var _began := 0.0
var _doors: Array = []
var _person0 := 0.0


func scene_path() -> String:
	return "res://longsong.tscn"


func bind(sc: Node) -> bool:
	scene = sc
	sim = sc.get("sim")
	if sim == null or (sim.get("citizens") as Array).is_empty():
		return false
	sc.set_process(false)
	sc.set_physics_process(false)
	sim.set_process(false)
	G = sim.get("G")
	people_a = sim.get("citizens")
	_present.resize(people_a.size())
	_short_day.resize(people_a.size())
	var mt: Dictionary = sim.get("metrics")
	_walk0 = float(mt["walk_min"])
	_person0 = float(mt["person_min"])
	_began = now()
	# (the ward is not built: its two doors on the avenue and the end of the road lead into one and the same place)
	var walk: RefCounted = (sim.get("P") as RefCounted).get("walk")
	for d: Vector3 in [Vector3(-40.3, -7.5, -112), Vector3(40.3, -7.5, -112), Vector3(0, -7.5, -262)]:
		_doors.append(_flat((walk.get("pos") as PackedVector3Array)[int(walk.call("near_any", d, 6.0, 5))]))
	return true


func label() -> String:
	return "Longsong, the house"


func walk_m_min() -> float:
	return float(sim.get("_mpm"))


func now() -> float:
	return float(sim.get("clock_min"))


func step(m: float) -> void:
	sim.call("step_minutes", m)
	var over := int(now()) % 1440 == 0
	for i in people_a.size():
		if over:
			_short_day[i] = 1 if _present[i] < PRESENT else 0
			_present[i] = 0
		if not bool(people_a[i]["away"]):
			_present[i] += 1


func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://sanctum.gd") + FileAccess.get_file_as_string("res://longsong.gd")
	if src.find("tick_frame(") < 0 and src.find("\"tick_frame\"") < 0:
		off.call("H1 day fixed", "the host does not tick the sim with its own day")
	var ss := FileAccess.get_file_as_string("res://longsong/ls_sim_layer.gd")
	if ss.count("G.call(\"tick\"") != 1:
		off.call("H2 two clocks", "the goods are not stepped by the people's minute")


func people() -> Array:
	return people_a


func _pos3(c: Dictionary) -> Vector3:
	return (sim.call("citizen_pos", c) as Dictionary)["pos3"]


static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x + SHEAR * v.y, v.z)


func person(c: Dictionary) -> Dictionary:
	var p := _pos3(c)
	var walking := int(c["st"]) == 1 and now() >= float(c["t0"]) and now() < float(c["t2"])
	return {"id": str(c["id"]), "role": str(c["calling"]), "pos": Vector2(p.x, p.z), "act": "%s at %s" % [c["act"], (c["cur"] as Array)[2]], "skip": bool(c["away"]), "walking": walking,
		"work_place": str((c["cur"] as Array)[2]) if c["act"] in DOES and int(c["st"]) == 0 else "", "meals": int(c["meals"]), "drinks": int(c["drinks"]), "m_min": float(c.get("pace", 0.0)), "away_day": _short_day[int(c["i"])] == 1}


func stuck_bound() -> float:
	return LONGEST


func route_failures() -> int:
	return int((sim.get("metrics") as Dictionary)["lost"])


func off_bed() -> int:
	return int(sim.call("off_bed_sleepers"))


## everybody of the house has a bed; the twelve keepers have three beds between them, one after the other, by their four watches
func homeless() -> int:
	var n := 0
	var by := {}
	for c: Dictionary in people_a:
		if bool(c["guest"]):
			continue
		if int(c["bed_node"]) < 0:
			n += 1
		elif int(c.get("bed_seat", -1)) >= 0:
			var k := int(c["bed_seat"])
			by[k] = int(by.get(k, 0)) + 1
			if int(by[k]) > (4 if c["role"] == "keeper" else 1):
				n += 1
	return n


func walk_share() -> float:
	var mt: Dictionary = sim.get("metrics")
	return (float(mt["walk_min"]) - _walk0) / maxf(1.0, float(mt["person_min"]) - _person0)


# ------------------------------------------------------------------ goods
func holders() -> Variant:
	if G == null:
		return null
	var out := {}
	var P: RefCounted = sim.get("P")
	var st: Dictionary = G.get("stores")
	for id: String in st:
		var s: Dictionary = st[id]
		if (s["stock"] as Dictionary).is_empty():
			continue
		out[id] = [_flat(s["by"]), (s["stock"] as Dictionary).duplicate(), [_flat(s["at"])] + (_doors if bool(s["ward"]) else [])]
	if out.has("ass.glass") and st.has("gla.day"):      # (the sand runs all day down the middle of the house: it is poured in at the crown, and leaves the upper glass as it comes to the day's)
		var pour := _flat((P.get("s_at") as PackedVector3Array)[(P.get("places")["crown"]["seats"] as PackedInt32Array)[0]])
		((out["ass.glass"] as Array)[2] as Array).append_array([_flat(st["gla.day"]["at"]), pour])
		if out.has("gla.day"):
			((out["gla.day"] as Array)[2] as Array).append(pour)
	# (at the Opening the coppers' tea goes round in pails for twenty minutes, from stop to stop between the cushions; a bowl is booked in the minute one begins it.
	# And a healer carries the bowls from the ward's ark to the beds)
	var pails: Array = []
	var nurse: Array = []
	for c: Dictionary in people_a:
		if (c["cur"] as Array)[2] == "aisle" or c["nx"] != null and (c["nx"] as Array)[2] == "aisle":
			pails = _aisle()
		elif int(c["st"]) == 0 and (c["cur"] as Array)[2] in ["heal", "sickbed"]:
			nurse.append(_flat(_pos3(c)))
	if _serves.is_empty():
		_who_serves()
	for id: String in out:
		if _serves.has(id):
			((out[id] as Array)[2] as Array).append_array(_serves[id])
		if id.begins_with("ass.tea"):
			((out[id] as Array)[2] as Array).append_array(pails)
		elif id in ["cel.ark", "cel.vat"]:
			((out[id] as Array)[2] as Array).append_array(nurse)
	for t: Dictionary in G.get("carts"):
		if out.has(t["id"]):
			(out[t["id"]] as Array)[2] = [_flat(st[t["id"]]["at"]), _flat((G.call("cart_at", t) as Array)[0])]
	var hoist: Dictionary = (G.get("hoist") as Dictionary)["load"]
	if not hoist.is_empty():      # (it hands over at its foot and at its head, and is a machine that goes between them)
		out["hoist"] = [_flat(st["hoist.low"]["by"]), hoist.duplicate(), [_flat(st["kit.hoist"]["by"])]]
	var serai: Vector3 = st["ward.in"]["at"]
	for v: Dictionary in G.get("caravans"):
		if not (v["load"] as Dictionary).is_empty():
			out["caravan:%d" % int(v["n"])] = [_flat(serai), (v["load"] as Dictionary).duplicate()]
	var hand: Dictionary = G.get("hand")
	var bag: Dictionary = G.get("bag")
	for d: Dictionary in [hand, bag]:
		for i: int in d:
			var k := "cit:" + str(people_a[i]["id"])
			if not out.has(k):
				out[k] = [_flat(_pos3(people_a[i])), {}]
			var l: Dictionary = (out[k] as Array)[1]
			for g: String in d[i]:
				l[g] = float(l.get(g, 0.0)) + float(d[i][g])
	return out


## a bowl is filled at its hall's ark and vat as one comes in, and is booked (with what goes into the bag for later) when one sits down to it: so an ark hands over at its hall's
## places, and at no others. One place in every five metres stands for the rest
var _serves := {}
func _who_serves() -> void:
	var P: RefCounted = sim.get("P")
	var names: Dictionary = P.get("HALLS")
	var halls: Dictionary = G.get("halls")
	for h: String in halls:
		if not names.has(h) or not (names[h] as Dictionary).has("seats") or h == "ass":
			continue
		var pts: Array = []
		var keys: Array = ((names[h] as Dictionary)["seats"] as Array).duplicate()
		if h == "kit":
			keys.append_array(["cook", "bake"])
		for k: String in keys:
			if not (P.get("places") as Dictionary).has(k):
				continue
			for s: int in (P.get("places")[k]["seats"] as PackedInt32Array):
				var p := _flat((P.get("s_at") as PackedVector3Array)[s])
				var near := false
				for q: Vector2 in pts:
					near = near or q.distance_to(p) < 5.0
				if not near:
					pts.append(p)
		for g: String in ["tsampa", "butter_tea", "vegetables"]:
			for id: String in (halls[h] as Dictionary)[g]:
				_serves[id] = pts


var _stops: Array = []
func _aisle() -> Array:
	if _stops.is_empty():
		var P: RefCounted = sim.get("P")
		for k: String in ["aisle", "bench.e"]:
			for s: int in P.get("places")[k]["seats"]:
				_stops.append(_flat((P.get("s_at") as PackedVector3Array)[s]))
	return _stops


func ledger_cols() -> Variant:
	if G == null:
		return null
	var out := {}
	var L: Dictionary = G.get("ledger")
	for g: String in L:
		out[g] = (L[g] as Dictionary).duplicate()
	return out


func ledger_report() -> Variant:
	if G == null:
		return null
	var bad: Array = (G.call("money_report") as Dictionary)["check"]
	return {"max_abs_residual": float((G.call("ledger_report") as Dictionary)["max_abs_residual"]), "money_residual": float(bad.size())}


func holdings() -> Variant:
	return G.call("holdings") if G != null else null


func spoiled() -> float:
	if G == null:
		return -1.0
	var s := 0.0
	var L: Dictionary = G.get("ledger")
	for g: String in L:
		s += float((L[g] as Dictionary).get("spoiled", 0.0))
	return s


func _kg_m3(st: Dictionary) -> Vector2:
	var out := Vector2.ZERO
	for g: String in st:
		out += Vector2(float(st[g]), float(st[g]) / float(Goods.KG_M3[g]))
	return out


func stores() -> Variant:
	if G == null:
		return null
	var out: Array = []
	var st: Dictionary = G.get("stores")
	for id: String in st:
		var h := _kg_m3(st[id]["stock"])
		out.append({"id": id, "kg": h.x, "m3": h.y, "cap_kg": float(st[id]["cap_kg"]), "cap_m3": float(st[id]["cap_m3"])})
	return out


func carriers() -> Variant:
	if G == null:
		return null
	var out: Array = []
	var hand: Dictionary = G.get("hand")
	for i: int in hand:
		var flat: bool = (hand[i] as Dictionary).has("barley")      # (a sack of barley goes on the back over level ground)
		out.append({"id": str(people_a[i]["id"]), "kg": _kg_m3(hand[i]).x, "cap_kg": Goods.SACK if flat else Goods.CARRY})
	out.append({"id": "the hoist", "kg": _kg_m3((G.get("hoist") as Dictionary)["load"]).x, "cap_kg": Goods.HOIST_KG})
	for v: Dictionary in G.get("caravans"):
		out.append({"id": "caravan %d" % int(v["n"]), "kg": _kg_m3(v["load"]).x, "cap_kg": Goods.BEASTS * Goods.BEAST_KG})
	return out


## what stands in a room that is built and that its builder has not recorded: held on trust (ls_sim_plan.gd PRETEND). What zones that are not built yet will hold is
## counted by extra_report
func assumed() -> Array:
	var out: Array = []
	if G == null:
		return out
	var st: Dictionary = G.get("stores")
	for id: String in st:
		if bool(st[id]["pretended"]) and ((sim.get("P") as RefCounted).get("built") as Array).has(st[id]["zone"]):
			out.append(id)
	return out


func seat_audit() -> Variant:
	var r: Dictionary = sim.call("seat_report")
	var out: Array = []
	for l: Variant in (r["wrong"] as Array):
		out.append(str(l))
	return out


## (neighbours on a bench sit 0.58 m apart, as its builder has set the seats: two who each have a seat of their own count under 0.42 m only. ls_sim_layer.gd, stacked)
func stacked() -> int:
	return int(sim.call("stacked_pairs"))


func users() -> Array:
	var out: Array = []
	for c: Dictionary in people_a:
		if int(c["st"]) == 0 and str(c["act"]) in USE and not bool(c["away"]):
			out.append(_flat(_pos3(c)))
	return out


func worked_places() -> Array:
	var out := ALWAYS.duplicate()
	var d := int(now()) / 1440 - 1      # (asked as the day ends)
	if posmod(d, 7) != 3:
		for k: String in WORKDAYS:
			if k != "coppers" or _began < d * 1440.0 + 240.0:      # (they are lit at four)
				out.append(k)
	return out


func kmoney() -> Variant:
	return G.get("km") if G != null else null


## the player buys two kilograms at the market's stall, through KTrade, and the books still close
func trade_once() -> Variant:
	if G == null:
		return null
	var shop: Dictionary = G.call("stall")      # (as it would be on a Sa'arḍē, whatever day the run ends on)
	var inv: RefCounted = sim.call("get_player_inv")
	var good := ""
	for g: String in ["salt", "dried_fruit", "butter", "tea_bricks"]:
		if float((shop["stock"] as Dictionary).get(g, 0.0)) >= 2.0:
			good = g
			break
	if good == "":
		return {"ok": false, "why": "the stall has nothing to eat or to drink"}
	var r1: Dictionary = KTrade.buy(kmoney(), shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", good, 2)
	var rep: Dictionary = ledger_report()
	var have := float(inv.call("amount", "longsong_" + good))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or float(rep["max_abs_residual"]) > 1e-3 or float(rep["money_residual"]) > 0.0:
		return {"ok": false, "why": "%s, in the bag %.1f kg, residual %.4f, accounts %.0f" % [r1.get("why", ""), have, float(rep["max_abs_residual"]), float(rep["money_residual"])]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	print("  the people: %s" % str(mt))
	if G == null:
		return
	print("  the goods: %s" % str(G.get("metrics")))
	var st: Dictionary = G.get("stores")
	var n := 0
	var zones := {}
	for id: String in st:
		if bool(st[id]["pretended"]) and not ((sim.get("P") as RefCounted).get("built") as Array).has(st[id]["zone"]):
			n += 1
			zones[st[id]["zone"]] = true
	print("  %d stores stand in for what zones will hold that nobody has built yet: %s" % [n, ", ".join(PackedStringArray(zones.keys()))])
