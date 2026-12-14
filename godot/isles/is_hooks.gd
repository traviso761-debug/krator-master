extends RefCounted
## Kautoa's quest hooks (the owner's proposal "Kautoa redesign", "Quest hooks", 1-7; step K4): each is a STATE the town's
## sim reaches, not a script. The hook reads the sim's own records (wards and their plots, compounds and their households,
## the stores and what they hold, the ships' bills, the berths, Ridertown's mounts) once an hour; while its state holds, a
## notice stands on the board, posted by its giver (a real townsperson: a ward head, a household's head, the harbourmaster);
## when the state clears the notice comes down, and the state can come again. Notices are HUD records (English is for the
## HUD only, godot/CLAUDE.md rule 4); the board they stand on is the giver's ward's natara or the harbour's.
##   hooks.setup(sim)          # picks the arsenal, the royal landing, Ridertown's mounts
##   hooks.hour(sim)           # each game hour (is_sim_layer.gd _slice): the states read, notices posted or taken down
##   hooks.dawn(sim)           # each game day: the events that start a state, drawn from a hash of (day, subject, salt)
## The events (each can also be brought about by its own entry point, as the test does):
##   raise_tomb(sim, plot, ward)    1 a ward raises a tomb stone on a garden plot another ward is as near to
##   betroth(sim, hh)               2 a full household's daughter marries: its compound must grow by a bay (TIMBER_BAY kg)
##   (the arsenal is sealed from the start: its holdings are on the books and no one may draw them)          3
##   skim(sim, ship_id, frac)       4 the far town loads a ship short of its bill: it lands lighter than its bill
##   land_visitor(sim, hull)        5 a canoe lands at the royal landing without leave
##   blight(sim, plot)              6 a ward's plot fails: it yields nothing until it is replanted
##   escape(sim, place)             7 a Ridertown mount gets loose into the hills

const TIMBER_BAY := 1200.0            # kg of timber a bay of an ISMOD house takes (posts, beams, floor; mahogany)
const P_TOMB := 0.05                  # a day's chance a contested plot gets a tomb
const P_BETROTH := 0.004              # a day's chance a full household's daughter marries
const P_SKIM := 0.04                  # a voyage's chance the far town loads it short
const P_VISITOR := 0.03
const P_BLIGHT := 0.01                # a day's chance a plot blights
const P_ESCAPE := 0.02
const CONTEST_K := 1.25               # a plot is contested when its second-nearest natara is within this of the nearest
const HUNGRY_HH := 3                  # households of a ward without a day's food or the money to buy it
const MOUNTS_PER_POST := 2

var board: Dictionary = {}            # notice id -> notice
var history: Array = []               # every notice posted and taken down: [minute, "up"/"down", id]
var claims: Array = []                # {plot, ward, kind: "tomb", day}
var bays: Dictionary = {}             # household id -> {compound, kg, day}
var visitors: Array = []              # {hull, berth, day}
var loose: Array = []                 # {place, at: Vector2, day}
var arsenal := ""
var royal_berth := Vector2.INF
var contested: Dictionary = {}        # plot place id -> [ward a, ward b]


func _hsh(a: int, b: int, c: int) -> float:
	return float(hash([a, b, c]) & 0xFFFFFF) / float(0x1000000)


func setup(sim: Object) -> void:
	var places: Dictionary = sim.get("places")
	var ids: Array = sim.get("place_ids")
	# 3 the arsenal: the store nearest the old Governor's House, sealed; its holdings stay on the books
	var gov := Vector2.INF
	for id: String in ids:
		var p: Dictionary = places[id]
		if str(p.get("key", "")) == "vern_governor_palace":
			gov = p["door"]
	if gov == Vector2.INF:
		# (the Governor's House not laid on the water: the middle of Izanitown's places)
		var acc := Vector2.ZERO
		var na := 0
		for idz: String in ids:
			if str((places[idz] as Dictionary).get("district", "")) == "izanitown":
				acc += (places[idz] as Dictionary)["door"]
				na += 1
		if na > 0:
			gov = acc / float(na)
	if gov != Vector2.INF:
		var bd := INF
		for id2: String in ids:
			var p2: Dictionary = places[id2]
			if bool(p2.get("store", false)) and not (str(p2["kind"]) in ["quay", "market", "shop", "field"]):
				var d: float = (p2["door"] as Vector2).distance_to(gov) * (0.4 if str(p2.get("page_kind", "")) == "warehouse" else 1.0)
				if d < bd:
					bd = d
					arsenal = id2
		if arsenal != "":
			(places[arsenal] as Dictionary)["sealed"] = true
	# 5 the royal landing: the shore point of the plan nearest the precinct's park
	var laid: Dictionary = sim.get("laid")
	var park := Vector2.INF
	for g_v: Variant in (laid.get("greens", []) as Array):
		if str((g_v as Dictionary).get("id", "")) == "great-green":
			park = _centroid((g_v as Dictionary)["poly"])
	if park != Vector2.INF:
		# the landing nearest the royal green: a quay or canoe stop of the harbour (the plan's berths carry no position)
		var bd2 := INF
		for idq: String in ids:
			var pq: Dictionary = places[idq]
			if str(pq["kind"]) == "quay" or str(pq.get("page_kind", "")) in ["canoe stop", "canoeshed", "quay"]:
				var b: Vector2 = pq["door"]
				if b.distance_to(park) < bd2:
					bd2 = b.distance_to(park)
					royal_berth = b
	# 7 Ridertown's mounts: two to each groom's post in its stables and rookeries
	for id3: String in ids:
		var p3: Dictionary = places[id3]
		if str(p3.get("page_kind", "")) in ["stable", "rookery"]:
			p3["mounts"] = maxi(1, int(p3["posts"]) * MOUNTS_PER_POST)
	# 1 the contested plots: a ward's plot whose second-nearest natara is nearly as near as its own
	var nat: Array = []
	for W_v: Variant in (laid.get("wards", []) as Array):
		var W: Dictionary = W_v
		var c: Vector2 = W["c"] if W["c"] is Vector2 else Vector2(float(W["c"][0]), float(W["c"][1]))
		nat.append([str(W["id"]), c])
	for id4: String in ids:
		var p4: Dictionary = places[id4]
		if not bool(p4.get("ward_plot", false)):
			continue
		var ds: Array = []
		for n: Array in nat:
			ds.append([(n[1] as Vector2).distance_to(p4["door"]), n[0]])
		ds.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		if ds.size() >= 2 and float(ds[1][0]) <= float(ds[0][0]) * CONTEST_K:
			contested[id4] = [str(ds[0][1]), str(ds[1][1])]


static func _centroid(poly: Array) -> Vector2:
	var c := Vector2.ZERO
	for q: Variant in poly:
		c += Vector2(float(q[0]), float(q[1]))
	return c / maxf(1.0, float(poly.size()))


# ----------------------------------------------------------------------------------------------------- the events
func raise_tomb(sim: Object, plot: String, ward: String) -> void:
	claims.append({"plot": plot, "ward": ward, "kind": "tomb", "day": int(float(sim.get("clock_min")) / 1440.0)})


func settle_tomb(plot: String) -> void:
	claims = claims.filter(func(c: Dictionary) -> bool: return str(c["plot"]) != plot)


func betroth(sim: Object, hh: String) -> void:
	var H: Dictionary = (sim.get("hh_by_id") as Dictionary).get(hh, {})
	if H.is_empty():
		return
	var p: Dictionary = (sim.get("places") as Dictionary).get(str(H["home"]), {})
	bays[hh] = {"compound": str(p.get("compound", "")), "kg": TIMBER_BAY, "day": int(float(sim.get("clock_min")) / 1440.0)}


func skim(sim: Object, ship_id: String, frac: float) -> void:
	for s: Dictionary in (sim.get("ships") as Array):
		if str(s["id"]) == ship_id:
			s["skim"] = clampf(frac, 0.0, 0.5)


func land_visitor(sim: Object, hull: String) -> void:
	visitors.append({"hull": hull, "berth": royal_berth, "day": int(float(sim.get("clock_min")) / 1440.0)})


func blight(sim: Object, plot: String) -> void:
	var p: Dictionary = (sim.get("places") as Dictionary).get(plot, {})
	if not p.is_empty():
		p["blight"] = true


func escape(sim: Object, place: String) -> void:
	var p: Dictionary = (sim.get("places") as Dictionary).get(place, {})
	if p.is_empty() or int(p.get("mounts", 0)) <= 0:
		return
	p["mounts"] = int(p["mounts"]) - 1
	# into the hills: 300 m upslope of its stable, away from the sea
	var d: Vector2 = p["door"]
	loose.append({"place": place, "at": d + Vector2(0.0, -300.0), "day": int(float(sim.get("clock_min")) / 1440.0)})


func recapture(sim: Object, i: int) -> void:
	if i < 0 or i >= loose.size():
		return
	var p: Dictionary = (sim.get("places") as Dictionary).get(str(loose[i]["place"]), {})
	if not p.is_empty():
		p["mounts"] = int(p.get("mounts", 0)) + 1
	loose.remove_at(i)


# ----------------------------------------------------------------------------------------------------- the day's draws
func dawn(sim: Object) -> void:
	var day := int(float(sim.get("clock_min")) / 1440.0)
	var places: Dictionary = sim.get("places")
	for plot: String in contested.keys():
		if _hsh(day, plot.hash(), 11) < P_TOMB and claims.filter(func(c: Dictionary) -> bool: return str(c["plot"]) == plot).is_empty():
			raise_tomb(sim, plot, str(contested[plot][1]))
		if _hsh(day, plot.hash(), 61) < P_BLIGHT:
			blight(sim, plot)
	for H_v: Variant in (sim.get("households") as Array):
		var H: Dictionary = H_v
		var home: Dictionary = places.get(str(H["home"]), {})
		if str(home.get("compound", "")) == "" or bays.has(str(H["id"])):
			continue
		if (H["members"] as Array).size() >= (home.get("beds", []) as Array).size() and _hsh(day, str(H["id"]).hash(), 21) < P_BETROTH:
			betroth(sim, str(H["id"]))
	for s: Dictionary in (sim.get("ships") as Array):
		if str(s.get("route", "")) != "farms" and _hsh(day, str(s["id"]).hash(), 41) < P_SKIM:
			s["skim"] = 0.06 + 0.1 * _hsh(day, str(s["id"]).hash(), 42)
	if royal_berth != Vector2.INF and _hsh(day, 5, 51) < P_VISITOR and visitors.is_empty():
		land_visitor(sim, "oruwa")
	for id: String in sim.get("place_ids"):
		if int((places[id] as Dictionary).get("mounts", 0)) > 0 and _hsh(day, id.hash(), 71) < P_ESCAPE:
			escape(sim, id)


# ----------------------------------------------------------------------------------------------------- the states
func hour(sim: Object) -> void:
	var now := float(sim.get("clock_min"))
	var up := {}
	var places: Dictionary = sim.get("places")
	# 1 the tomb that moved: a tomb raised on a contested plot by the ward it is not nearest to
	for c: Dictionary in claims:
		var pair: Array = contested.get(str(c["plot"]), [])
		if pair.size() == 2:
			up["tomb:" + str(c["plot"])] = {"hook": 1, "title": "The tomb that moved", "givers": [_ward_head(sim, str(pair[0])), _ward_head(sim, str(pair[1]))],
				"place": str(c["plot"]), "board": "natara:" + str(pair[0]), "leads": "the funerary ground's ancestor temple: the carved land posts",
				"state": {"plot": str(c["plot"]), "wards": pair, "raised_by": str(c["ward"])}}
	# 2 a daughter's bay: a compound must grow, and the town has not the timber
	var timber: float = float(sim.call("_town_has", "timber"))
	for hh: String in bays.keys():
		var b: Dictionary = bays[hh]
		if timber < float(b["kg"]):
			var H: Dictionary = (sim.get("hh_by_id") as Dictionary).get(hh, {})
			up["bay:" + hh] = {"hook": 2, "title": "A daughter's bay", "givers": [str((H.get("members", [""]) as Array)[0])],
				"place": str(H.get("home", "")), "board": "natara:" + str((places.get(str(H.get("home", "")), {}) as Dictionary).get("ward", "")),
				"leads": "the lumber village's mahogany, or Izanitown's market at Iziz prices",
				"state": {"household": hh, "compound": str(b["compound"]), "timber_kg": float(b["kg"]), "town_timber_kg": timber}}
	# 3 the naval base's keys: the arsenal is sealed with goods on its books
	if arsenal != "":
		var hv: Vector2 = sim.call("held", arsenal)
		if hv.x > 1.0 and bool((places[arsenal] as Dictionary).get("sealed", false)):
			up["arsenal"] = {"hook": 3, "title": "The naval base's keys", "givers": [_worker_of(sim, "vern_governor_palace"), _worker_kind(sim, "quay"), _worker_kind(sim, "shop", "harbour")],
				"place": arsenal, "board": "harbour", "leads": "Seto, where the Iziz naval records went", "state": {"held_kg": hv.x}}
	# 4 short weight at the quay: a ship landed lighter than its bill
	for s: Dictionary in (sim.get("ships") as Array):
		var short := float(s.get("short_kg", 0.0))
		if short > 1.0:
			up["short:" + str(s["id"])] = {"hook": 4, "title": "Short weight at the quay", "givers": [_worker_kind(sim, "quay")],
				"place": str(s.get("quay", "")), "board": "harbour", "leads": "the porter gang, and Shanty, where the goods are fenced",
				"state": {"ship": str(s["id"]), "bill_kg": float(s.get("bill_kg", 0.0)), "short_kg": short}}
	# 5 the royal landing: a canoe at the reserved landing without leave
	for v: Dictionary in visitors:
		up["landing:" + str(v["hull"])] = {"hook": 5, "title": "The royal landing", "givers": [_worker_kind(sim, "guard")],
			"place": "", "board": "harbour", "leads": "the envoy houses: one of the five embassies", "state": {"hull": str(v["hull"]), "at": [royal_berth.x, royal_berth.y]}}
	# 6 a hungry ward: its plot blighted and its households without food or money for it
	for id: String in sim.get("place_ids"):
		var p: Dictionary = places[id]
		if not bool(p.get("blight", false)):
			continue
		var ward := str(p.get("ward", ""))
		var hungry := _hungry_in(sim, ward)
		if hungry >= HUNGRY_HH:
			up["hungry:" + ward] = {"hook": 6, "title": "A hungry ward", "givers": [_ward_head(sim, ward)], "place": id, "board": "natara:" + ward,
				"leads": "seed taro from Valapo or the peninsula's farms, or a debt to a Ridertown lender", "state": {"ward": ward, "plot": id, "hungry_households": hungry}}
	# 7 the rider's rookery: a mount loose in the hills
	for i in loose.size():
		var l: Dictionary = loose[i]
		up["loose:%d" % i] = {"hook": 7, "title": "The rider's rookery", "givers": [_worker_of_place(sim, str(l["place"]))], "place": str(l["place"]),
			"board": "riders", "leads": "the Raptor band's camp in the east jungle", "state": {"from": str(l["place"]), "at": [(l["at"] as Vector2).x, (l["at"] as Vector2).y]}}
	for k: String in up.keys():
		var gv: Array = ((up[k] as Dictionary)["givers"] as Array).filter(func(g: Variant) -> bool: return str(g) != "")
		(up[k] as Dictionary)["givers"] = gv
		if gv.is_empty():
			continue                      # (no one in the town to post it yet: the state stands, unposted)
		if not board.has(k):
			var n: Dictionary = up[k]
			n["id"] = k
			n["posted"] = now
			board[k] = n
			history.append([now, "up", k])
		else:
			(board[k] as Dictionary)["state"] = (up[k] as Dictionary)["state"]
	for k2: String in board.keys():
		if not up.has(k2) or ((up[k2] as Dictionary)["givers"] as Array).is_empty():
			board.erase(k2)
			history.append([now, "down", k2])


func notices(hook: int = 0) -> Array:
	return board.values().filter(func(n: Dictionary) -> bool: return hook == 0 or int(n["hook"]) == hook)


# ----------------------------------------------------------------------------------------------------- the givers
func _ward_head(sim: Object, ward: String) -> String:
	var places: Dictionary = sim.get("places")
	var best := ""
	var bs := -1.0
	for H_v: Variant in (sim.get("households") as Array):
		var H: Dictionary = H_v
		var p: Dictionary = places.get(str(H["home"]), {})
		if str(p.get("ward", "")) != ward:
			continue
		var s: float = {"rich": 3.0, "middle": 2.0}.get(str((p.get("lot", {}) as Dictionary).get("cls", "")), 1.0) * 100.0 + float((H["members"] as Array).size())
		if s > bs and not (H["members"] as Array).is_empty():
			bs = s
			best = str((H["members"] as Array)[0])
	return best


func _worker_of_place(sim: Object, id: String) -> String:
	var p: Dictionary = (sim.get("places") as Dictionary).get(id, {})
	var ws: Array = p.get("workers", [])
	if not ws.is_empty():
		return str(ws[0])
	var rs: Array = p.get("residents", [])
	return str(rs[0]) if not rs.is_empty() else ""


func _worker_of(sim: Object, key: String) -> String:
	var places: Dictionary = sim.get("places")
	for id: String in sim.get("place_ids"):
		if str((places[id] as Dictionary).get("key", "")) == key:
			return _worker_of_place(sim, id)
	return ""


func _worker_kind(sim: Object, kind: String, district: String = "") -> String:
	var places: Dictionary = sim.get("places")
	for id: String in sim.get("place_ids"):
		var p: Dictionary = places[id]
		if str(p["kind"]) == kind and (district == "" or str(p.get("district", "")) == district) and not (p["workers"] as Array).is_empty():
			return str((p["workers"] as Array)[0])
	return ""


func _hungry_in(sim: Object, ward: String) -> int:
	var places: Dictionary = sim.get("places")
	var n := 0
	for H_v: Variant in (sim.get("households") as Array):
		var H: Dictionary = H_v
		if str((places.get(str(H["home"]), {}) as Dictionary).get("ward", "")) != ward:
			continue
		var day_food: float = 0.3 * 2.0 * float((H["members"] as Array).size())
		var larder: float = float(sim.call("_larder", H))
		var purse: float = float(sim.call("_bal", "hh:" + str(H["id"])))
		if larder < day_food and purse < day_food * 0.5:
			n += 1
	return n
