extends RefCounted
## Girder's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1). It reads girder/gi_sim_layer.gd
## (the Girder family: forked from Mav's Refuge, subclassed by Pinnacle Rock) and changes nothing in the sim: it steps the
## sim by its own step_minutes and switches the host's process off so the sky does not tick it as well.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=girder --days=2
##
## What Girder holds, and how it is read here (RECONCILE.md sections 1-3):
## - People: the 2,600 citizens, the named NPCs, the present nomad band members (frozen as loaded: the camp is stepped by
##   the host, which is off) and the 16 town porters (people who haul, with no bed, household or meals). Positions are the
##   sim's own `pos` each minute, so any jump (into a bed, onto a duty post, up a tower) shows as C1.
## - No meal counter per person: a household's meal is read off its pantry (below); every member counts it. The meal also
##   tops the drink need (+24) with no drink drawn from any store: that is the only drink Girder has, so drinks = meals.
## - Routes: the people walk the layout's nav graph through krator/sim/town/ktown_walk.gd (gi_sim_layer.gd `walk`,
##   RECONCILE.md step 5): to bed and back, up the towers' stairs and lifts, out to the hamlets. route_failures is the sim's
##   count of walks the graph had no way for. Mav's Refuge and Pinnacle Rock keep straight walks: -1 there.
## - Stores: holds are bounded per good by a fixed `max_good_kg` (kg only, no volume, not from the drawn containers);
##   market stalls have no bound at all. Carriers (porters, pack convoys) take fixed loads (4 kg, 12 kg) with no capacity.
## - Money on KMoney accounts (the treasury, the market's till, a purse a household or band, the player's): `money`'s
##   fields mirror them (money_mirror_off). The player buys at Gördar Market through KTrade (shop_record).
const GiSim := preload("res://girder/gi_sim_layer.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
## _restock_pantry_good tops a food up by 1.2 kg (gi_sim_layer.gd _serve_household_meal)
const RESTOCK_KG := 1.2
## a worker is at a workshop's station within this (town jobs stand 1.2-3.4 m off the slot, hamlet jobs 2.2-3.4 m)
const AT_STATION_M := 4.0
const STATION_DY := 3.0

var scene: Node = null
var sim: Node = null
## [kind, record]: kind is "cit", "named", "nomad" or "porter"
var recs: Array = []
var _hh_prev: Array = []
var _hh_meals: Array = []
var _nhh_prev: Array = []
var _nhh_meals: Array = []
## person id -> [workshop ids near its two work spots]
var _station: Dictionary = {}
var _ws_pos: Dictionary = {}
var _walk_n := 0
var _all_n := 0
## whether the sim is a host on krator/sim/town (Girder's and Pinnacle's, RECONCILE step 7b): its people keep their own
## meals and drinks, bags, beds and posts. Mav's Refuge's layer is not (its adapter extends this one)
var host := false


func scene_path() -> String:
	return "res://girder.tscn"


func bind(sc: Node) -> bool:
	scene = sc
	var s: Variant = sc.get("sim_layer")
	if s == null:
		return false
	sim = s as Node
	if (sim.get("citizens") as Array).is_empty():
		return false
	sc.set_process(false)
	sc.set_physics_process(false)
	host = sim.has_method("host_people")
	recs.clear()
	for c: Dictionary in (sim.get("citizens") as Array):
		recs.append(["cit", c])
	for nd: Dictionary in (sim.get("named_npcs") as Array):
		recs.append(["named", nd])
	for nm: Dictionary in (sim.get("nomad_members") as Array):
		recs.append(["nomad", nm])
	for pt: Dictionary in _porters():
		recs.append(["porter", pt])
	for hh: Dictionary in (sim.get("households") as Array):
		_hh_prev.append(_food(hh["pantry"]))
		_hh_meals.append(0)
	for nhh: Dictionary in (sim.get("nomad_households") as Array):
		_nhh_prev.append(_food(nhh["pantry"]))
		_nhh_meals.append(0)
	# the workshops' stations; a salvage crew (`<smithy>_salvage`) shares its smithy's slot and has no worker of its own,
	# so it is not a station anyone can be credited at
	for ws: Dictionary in (sim.get("workshops") as Array):
		if not str(ws["id"]).ends_with("_salvage"):
			_ws_pos[str(ws["id"])] = ws["pos"] as Vector3
	for r: Array in recs:
		var kind: String = r[0]
		var c2: Dictionary = r[1]
		var spots: Array = []
		if kind == "named":
			spots = [c2["duty_pos"]]
		elif kind != "porter":
			spots = [c2["work_pos"], c2.get("work_pos_b", c2["work_pos"])]
		var ids: Array = []
		for sp: Variant in spots:
			var sid := _near_station(sp as Vector3)
			if sid != "" and not ids.has(sid):
				ids.append(sid)
		_station[str(c2["id"])] = ids
	return true


func _near_station(p: Vector3) -> String:
	var best := ""
	var bd := AT_STATION_M
	for id: String in _ws_pos:
		var q: Vector3 = _ws_pos[id]
		if absf(q.y - p.y) > STATION_DY:
			continue
		var d := Vector2(q.x - p.x, q.z - p.z).length()
		if d <= bd:
			bd = d
			best = id
	return best


func _food(p: Dictionary) -> Array:
	var out: Array = []
	for g: String in _food_goods():
		out.append(float(p.get(g, 0.0)))
	return out


## a meal: a food in the pantry moved by something other than whole 1.2 kg restocks (a meal takes 0.02-0.30 kg of each
## food it uses; nothing else takes from a pantry while the band camp is not stepped)
func _ate(prev: Array, cur: Array) -> bool:
	for i: int in range(cur.size()):
		var r: float = fposmod(float(cur[i]) - float(prev[i]), RESTOCK_KG)
		if r > 0.004 and r < RESTOCK_KG - 0.004:
			return true
	return false


func label() -> String:
	return "Girder"


## the pace the sim moves its people at: WALK_M_SIM_MIN metres a sim minute (_update_citizen_poses_for_hour's max_step)
func walk_m_min() -> float:
	return GiSim.WALK_M_SIM_MIN


## the hooks a town forked from Girder (Mav's Refuge) overrides to read its own layer's constants and fields; Girder's
## answers are its own sim's (gi_sim_layer.gd)
func _food_goods() -> Array:
	return GiSim.FOOD_GOODS


func _porter_m_min() -> float:
	return GiSim.PORTER_M_SIM_MIN


func _porters() -> Array:
	return sim.get("town_porters")


func _porter_role() -> String:
	return "Rigger-Hauler"


## a convoy's lead beast where the sim's own polyline sampler puts it
func _convoy_head(cv: Dictionary) -> Vector2:
	var pose: Dictionary = GiSim._sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, float(cv["head_s"]))
	return pose["pos"] as Vector2


func now() -> float:
	return float(sim.get("clock_min"))


## step_minutes runs half-minute slices on the sim's own clock (clock_min, 1440 a day), so step(1.0) is one game minute
func step(m: float) -> void:
	sim.call("step_minutes", m)
	var hhs: Array = sim.get("households")
	for i: int in range(mini(hhs.size(), _hh_prev.size())):
		var f := _food((hhs[i] as Dictionary)["pantry"])
		if _ate(_hh_prev[i], f):
			_hh_meals[i] = int(_hh_meals[i]) + 1
		_hh_prev[i] = f
	var nhhs: Array = sim.get("nomad_households")
	for j: int in range(mini(nhhs.size(), _nhh_prev.size())):
		var f2 := _food((nhhs[j] as Dictionary)["pantry"])
		if _ate(_nhh_prev[j], f2):
			_nhh_meals[j] = int(_nhh_meals[j]) + 1
		_nhh_prev[j] = f2
	for r: Array in recs:
		if _skip(r):
			continue
		_all_n += 1
		if _walking(r):
			_walk_n += 1


## H1: the host ticks the sim with the sky's day, on the one clock's day; H2: the economy's hour is stepped from the
## people's minute (the hourly audits are run from the slice that moves the people)
func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://girder.gd")
	if src.find("sim_layer.step_frame(") < 0 or src.find("sky.day * 1440.0") < 0:
		off.call("H1 day fixed", "girder.gd does not tick the sim with the sky's day")
	elif src.find("KGamePace.DAY_REAL_MIN") < 0:
		off.call("H1 day fixed", "girder.gd's sky day is not the one clock's (KGamePace.DAY_REAL_MIN)")
	var ss := FileAccess.get_file_as_string("res://girder/gi_sim_layer.gd")
	if ss.find("func _tick_slice(") < 0 or ss.find("_hourly_acc_min += dt_m") < 0 or ss.find("_step_hourly_audits(hrs_elapsed)") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")


func people() -> Array:
	return recs


func _skip(r: Array) -> bool:
	if host and bool((r[1] as Dictionary).get("away", false)):
		return true
	return str(r[0]) == "nomad" and not bool((r[1] as Dictionary).get("present", false))


func _walking(r: Array) -> bool:
	if str(r[0]) == "porter" and not host:
		return true
	return bool((r[1] as Dictionary).get("moving", false))


func _v2(p: Variant) -> Vector2:
	var v: Vector3 = p
	return Vector2(v.x, v.z)


func person(r: Array) -> Dictionary:
	var kind: String = r[0]
	var c: Dictionary = r[1]
	var id := str(c["id"])
	var p3: Vector3 = c["pos"]
	var walking := _walking(r)
	var act: String = ("HAUL %s" % str(c["good"])) if kind == "porter" and not host else str(c.get("act", ""))
	var role := ""
	var meals := 0
	match kind:
		"cit":
			role = str(c["role"])
			meals = int(_hh_meals[int(c["hh_id"])])
		"nomad":
			role = str(c["role"])
			var nh := int(c["nhh_idx"])
			meals = int(_nhh_meals[nh]) if nh < _nhh_meals.size() else 0
		"named":
			role = str(c["name"])
		_:
			role = _porter_role()
	# named NPCs and porters are never fed by the sim: they eat 0 times, which C9 reports (a host feeds everyone: its
	# people count their own meals and drinks)
	var drinks := meals
	if host:
		meals = int(c.get("meals", 0))
		drinks = int(c.get("drinks", 0))
	var wp := ""
	if host:
		if act == "WORK" and not walking and _ws_pos.has(str(c.get("place", ""))):
			wp = str(c["place"])
	elif act == "WORK" and not walking:
		for sid: Variant in (_station.get(id, []) as Array):
			var q: Vector3 = _ws_pos[str(sid)]
			if absf(q.y - p3.y) <= STATION_DY and Vector2(q.x - p3.x, q.z - p3.z).length() <= AT_STATION_M:
				wp = str(sid)
				break
	var away := _skip(r)
	return {"id": id, "role": role, "pos": Vector2(p3.x, p3.z), "act": act, "skip": away, "walking": walking,
		"m_min": walk_m_min(), "work_place": wp, "meals": meals, "drinks": drinks, "dead": false, "away_day": away}


## C6a's bound: the longest leg the plan walks (work to its second spot, to the social spot; legs with 4.5 m of height
## between them are jumped, not walked), and each porter's run, at the sim's pace, and a margin
func stuck_bound() -> float:
	if host:
		return float(sim.call("stuck_legs"))
	var b := 90.0
	for r: Array in recs:
		var kind: String = r[0]
		var c: Dictionary = r[1]
		if kind == "porter":
			b = maxf(b, float(c["len"]) / _porter_m_min() + 15.0)
			continue
		if kind == "named":
			# a named NPC walks between its bed and its post when the town walks routes
			if sim.get("walk") != null:
				b = maxf(b, float(sim.call("route_m", c["bed_pos"] as Vector3, c["duty_pos"] as Vector3)) / walk_m_min() + 15.0)
			continue
		var pts: Array = [c["work_pos"], c.get("work_pos_b", c["work_pos"]), c["social_pos"]]
		for a: int in range(pts.size()):
			for e: int in range(a + 1, pts.size()):
				var pa: Vector3 = pts[a]
				var pb: Vector3 = pts[e]
				if absf(pa.y - pb.y) <= 4.5:
					b = maxf(b, pa.distance_to(pb) / walk_m_min() + 15.0)
		# a town that walks routes walks between the bed and those spots on them
		if sim.get("walk") != null:
			var legs: Array = [[c["bed_pos"], c["work_pos"]], [c["bed_pos"], c.get("work_pos_b", c["work_pos"])],
				[c["bed_pos"], c["social_pos"]], [c["work_pos"], c["social_pos"]], [c["work_pos"], c.get("work_pos_b", c["work_pos"])],
				[c["bed_pos"], c.get("refuge_pos", c["bed_pos"])]]
			for lg: Array in legs:
				b = maxf(b, float(sim.call("route_m", lg[0] as Vector3, lg[1] as Vector3)) / walk_m_min() + 15.0)
	return b


## the sim's count of walks its graph found no way for (gi_sim_layer.gd route_pts); -1 where the town keeps straight
## walks (no walk graph: Mav's Refuge, Pinnacle Rock)
func route_failures() -> int:
	if sim.get("walk") == null:
		return -1
	return int((sim.get("metrics") as Dictionary).get("route_failures", 0))


## the sim's own count (off_bed_sleepers, run at the end of every slice): sleepers further than 0.45 m from their bed
## record. It is 0 by construction: a sleeper's pos is set to its bed (the jump C1 sees)
func off_bed() -> int:
	return int((sim.get("metrics") as Dictionary).get("off_bed_sleepers", 0))


## beds are dealt by modulo (town_beds[ci % n]): everyone past the first on a bed record has no bed of their own. A
## straight read of the bed records the people hold; porters hold none at all
func homeless() -> int:
	var by_bed := {}
	var n := 0
	for r: Array in recs:
		var c: Dictionary = r[1]
		if host and _skip(r):
			continue
		if str(r[0]) == "porter" and not host:
			n += 1
			continue
		var bp: Vector3 = c["bed_pos"]
		by_bed[bp] = int(by_bed.get(bp, 0)) + 1
	for k: Variant in by_bed:
		n += maxi(0, int(by_bed[k]) - 1)
	return n


func walk_share() -> float:
	if _all_n <= 0:
		return -1.0
	return float(_walk_n) / float(_all_n)


## every holder's goods: a hold where it stands, a market stall, a household's pantry at its home (bed) record, a band's
## pantry at its camp, a porter's load where he is, a convoy's load at its lead beast
func holders() -> Variant:
	var out := {}
	var holds: Dictionary = sim.get("holds")
	for id: Variant in holds:
		var hd: Dictionary = holds[id]
		out["hold:" + str(id)] = [_v2(hd["pos"]), (hd["stocks"] as Dictionary).duplicate()]
	for st: Dictionary in _stalls():
		out["stall:" + str(st["id"])] = [_v2(st["pos"]), {str(st["good"]): float(st.get("stock_kg", 0.0))}]
	var hhs: Array = sim.get("households")
	for hh: Dictionary in hhs:
		out["pantry:" + str(hh["id"])] = [_v2(hh["home_pos"]), (hh["pantry"] as Dictionary).duplicate()]
	var nms: Array = sim.get("nomad_members")
	for nhh: Dictionary in (sim.get("nomad_households") as Array):
		var mem: Array = nhh["members"]
		var at := Vector2.ZERO
		if not mem.is_empty() and int(mem[0]) < nms.size():
			at = _v2((nms[int(mem[0])] as Dictionary)["bed_pos"])
		out["pantry:" + str(nhh["id"])] = [at, (nhh["pantry"] as Dictionary).duplicate()]
	if host:
		for shh: Dictionary in (sim.get("solo_households") as Array):
			out["pantry:" + str(shh["id"])] = [_v2(shh["home_pos"]), (shh["pantry"] as Dictionary).duplicate()]
		for r: Array in recs:
			var c: Dictionary = r[1]
			var carried: Dictionary = (c.get("bag", {}) as Dictionary).duplicate()
			for g: Variant in (c.get("pack", {}) as Dictionary):
				carried[g] = float(carried.get(g, 0.0)) + float((c["pack"] as Dictionary)[g])
			if not carried.is_empty():
				out["cit:" + str(c["id"])] = [_v2(c["pos"]), carried]
	else:
		for pt: Dictionary in _porters():
			if float(pt.get("carry_kg", 0.0)) > EPS:
				out["cit:" + str(pt["id"])] = [_v2(pt["pos"]), {str(pt["good"]): float(pt["carry_kg"])}]
	for cv: Dictionary in (sim.get("convoys") as Array):
		out["cv:" + str(cv["id"])] = [_convoy_head(cv), (cv["load"] as Dictionary).duplicate() if cv.has("load") else {str(cv["good"]): float(cv.get("carry_kg", 0.0))}]
	return out


func _stalls() -> Array:
	var itr: Variant = sim.get("interiors")
	if itr == null:
		return []
	return (itr as Object).get("market_stalls")


## the sim's ledger, its `produced` column under the runner's name `made`
func ledger_cols() -> Variant:
	var out := {}
	var L: Dictionary = sim.get("ledger")
	for g: Variant in L:
		var d: Dictionary = (L[g] as Dictionary).duplicate()
		d["made"] = float(d.get("produced", 0.0))
		out[str(g)] = d
	return out


## the residuals get_ledger_report computes, worked here so the sim's metrics are not written (get_ledger_report sets
## metrics.ledger_max_res, and folds money into its max)
func ledger_report() -> Variant:
	var L: Dictionary = sim.get("ledger")
	var mx := 0.0
	for g: Variant in L:
		var r: Dictionary = L[g]
		var want: float = float(r["opening"]) + float(r["produced"]) + float(r["imported"]) - float(r["exported"]) \
			- float(r["consumed"]) - float(r["spoiled"]) - float(r["stolen"])
		mx = maxf(mx, absf(want - float(sim.call("_total_world_stock", str(g)))))
	var m: Dictionary = sim.get("money")
	var m_want: float = float(m["opening"]) + float(m["imported"]) - float(m["exported"]) - float(m["stolen"])
	var m_res: float = m_want - (float(m["treasury"]) + float(m["citizens"]) + float(m.get("tills", 0.0)))
	return {"max_abs_residual": mx, "money_residual": m_res}


func holdings() -> Variant:
	var out := {}
	for g: String in GiSim.GOODS:
		out[g] = float(sim.call("_total_world_stock", g))
	return out


func spoiled() -> float:
	var s := 0.0
	var L: Dictionary = sim.get("ledger")
	for g: Variant in L:
		s += float((L[g] as Dictionary).get("spoiled", 0.0))
	return s


## a hold is bounded per good by its fixed max_good_kg (kg only: cap_m3 -1), one store per good it holds; a market stall
## has no bound (the porter tops it while under 32 kg; its drawn parcel is a fixed 12 kg): cap -1
func stores() -> Variant:
	var out: Array = []
	if host:
		# a hold is a store bounded by the containers drawn for it (bays of its kind's piece); a stall by its bed of parcels
		var dens: Dictionary = sim.get("_dens")
		var hs: Dictionary = sim.get("holds")
		for hid: Variant in hs:
			var h: Dictionary = hs[hid]
			var have: Vector2 = KTownStore.held(h, dens)
			out.append({"id": "%s (%s, %d %s)" % [str(hid), str(h["kind"]), int(h["bays"]), str(h["c_kind"])], "kg": have.x, "m3": have.y,
				"cap_kg": float(h["cap_kg"]), "cap_m3": float(h["cap_m3"])})
		for st2: Dictionary in _stalls():
			out.append({"id": "stall %s (%s)" % [str(st2["id"]), str(st2["good"])], "kg": float(st2.get("stock_kg", 0.0)), "m3": 0.0,
				"cap_kg": float(st2.get("cap_kg", -1.0)), "cap_m3": -1.0})
		return out
	var holds: Dictionary = sim.get("holds")
	for id: Variant in holds:
		var hd: Dictionary = holds[id]
		var stocks: Dictionary = hd["stocks"]
		for g: Variant in stocks:
			out.append({"id": "%s/%s (%s)" % [str(id), str(g), str(hd["kind"])], "kg": maxf(0.0, float(stocks[g])), "m3": 0.0,
				"cap_kg": float(hd["max_good_kg"]), "cap_m3": -1.0})
	for st: Dictionary in _stalls():
		out.append({"id": "stall %s (%s)" % [str(st["id"]), str(st["good"])], "kg": float(st.get("stock_kg", 0.0)), "m3": 0.0,
			"cap_kg": -1.0, "cap_m3": -1.0})
	return out


## the porters and the pack convoys: their loads are fixed (4 kg from a hold, 12 kg landed), with no capacity on the
## record and no check against a porter's strength or a beast's pack
func carriers() -> Variant:
	var out: Array = []
	if host:
		for pt2: Dictionary in _porters():
			out.append({"id": "porter %s" % str(pt2["id"]), "kg": _borne(pt2["bag"]),
				"cap_kg": float((pt2["carrier"] as Dictionary).get("cap_kg", -1.0))})
		for r: Array in recs:
			var c: Dictionary = r[1]
			if str(r[0]) != "porter" and not _skip(r) and not (c.get("bag", {}) as Dictionary).is_empty():
				out.append({"id": "%s's bag" % str(c["id"]), "kg": _borne(c["bag"]), "cap_kg": KTownCarry.CARRY_KG["adult"]})
		for cv2: Dictionary in (sim.get("convoys") as Array):
			if cv2.has("load"):
				# (a pack train's panniers: each good's share of a full bed, summed; the beasts on its lead walk)
				var full := 0.0
				for g2: String in (cv2["load"] as Dictionary):
					if g2 != "livestock":
						full += float(cv2["load"][g2]) / float(sim.call("_bed_kg", cv2, g2))
				out.append({"id": "train %s (share of its panniers)" % str(cv2["id"]), "kg": full, "cap_kg": 1.0 + 1e-6})
				continue
			out.append({"id": "convoy %s (%d beasts)" % [str(cv2["id"]), (cv2["units"] as Array).size()], "kg": float(cv2.get("carry_kg", 0.0)),
				"cap_kg": float(cv2.get("cap_kg", -1.0))})
		return out
	for pt: Dictionary in _porters():
		out.append({"id": "porter %s" % str(pt["id"]), "kg": float(pt.get("carry_kg", 0.0)), "cap_kg": -1.0})
	for cv: Dictionary in (sim.get("convoys") as Array):
		out.append({"id": "convoy %s (%d beasts)" % [str(cv["id"]), (cv["units"] as Array).size()], "kg": float(cv.get("carry_kg", 0.0)),
			"cap_kg": -1.0})
	return out


## what a person carries: a beast on its lead walks (`livestock`)
func _borne(bag: Dictionary) -> float:
	return KTownCarry.load_kg(bag) - float(bag.get("livestock", 0.0))


## no holding is a share of a box: Girder draws no store's pieces
func assumed() -> Array:
	return []


## the seat registry's own audit, and anyone the sim thinks seated whom the registry does not
func seat_audit() -> Variant:
	var sr: Variant = sim.get("seats_reg")
	if sr == null:
		return null
	var reg := sr as Object
	var out: Array = []
	if reg.has_method("audit"):
		for line: Variant in (reg.call("audit") as Array):
			out.append(str(line))
	var claims: Dictionary = sim.get("_seat_claims")
	if reg.has_method("seat_of"):
		for who: Variant in claims:
			if str(claims[who]) != "" and str(reg.call("seat_of", str(who))) == "":
				out.append("%s thinks it holds a seat that is not its" % str(who))
	return out


## pairs standing (not moving) outdoors within 0.6 m, as Esper's stacked_pairs counts them, over the sim's positions
func stacked() -> int:
	var rr := 0.6
	var grid := {}
	var n := 0
	for r: Array in recs:
		if (str(r[0]) == "porter" and not host) or _skip(r):
			continue
		var c: Dictionary = r[1]
		if not bool(c.get("outdoor", false)) or bool(c.get("moving", false)):
			continue
		var q := _v2(c["pos"])
		var key := Vector2i(int(floor(q.x / rr)), int(floor(q.y / rr)))
		for dx: int in range(-1, 2):
			for dz: int in range(-1, 2):
				for o: Variant in (grid.get(key + Vector2i(dx, dz), []) as Array):
					if (o as Vector2).distance_to(q) < rr:
						n += 1
		if not grid.has(key):
			grid[key] = []
		(grid[key] as Array).append(q)
	return n


## those working now (Girder has no eating or drinking act: a meal is taken from the pantry wherever its eaters are)
func users() -> Array:
	var out: Array = []
	for r: Array in recs:
		if (str(r[0]) == "porter" and not host) or _skip(r):
			continue
		var c: Dictionary = r[1]
		if host and str(c.get("act", "")) in ["WORK", "EAT", "DRINK", "BUY", "FETCH", "DROP", "STORE"] and not bool(c.get("moving", false)):
			out.append(_v2(c["pos"]))
		elif str(c.get("act", "")) == "WORK" and not bool(c.get("moving", false)):
			out.append(_v2(c["pos"]))
	return out


## every workshop that produces, the salvage crews included (they produce at their smithy with no worker of their own)
func worked_places() -> Array:
	var out: Array = []
	for ws: Dictionary in (sim.get("workshops") as Array):
		if host and int(ws.get("posts", 0)) <= 0:
			continue
		if not out.has(str(ws["id"])):
			out.append(str(ws["id"]))
	return out


## M1: the layer's KMoney accounts, its `money` fields and the purses mirrors of them
func kmoney() -> Variant:
	return sim.get("kmoney")


func money_mirror_off() -> Array:
	return sim.call("money_mirror_off")


## T1: the player buys two kilos of the cheapest good the market's stalls hold through KTrade, as the trade window does,
## and the goods and money books still close
func trade_once() -> Variant:
	var km: Variant = kmoney()
	if not sim.has_method("shop_record") or km == null:
		return null
	var shop: Dictionary = sim.call("shop_record")
	if shop.is_empty():
		return {"ok": false, "why": "no market to trade at"}
	var inv: RefCounted = sim.call("get_player_inv")
	var good := ""
	var cheapest := INF
	for g: String in (shop["prices"] as Dictionary):
		if float((shop["stock"] as Dictionary).get(g, 0.0)) >= 2.0 and float((shop["prices"] as Dictionary)[g]) < cheapest:
			cheapest = float((shop["prices"] as Dictionary)[g])
			good = g
	if good == "":
		return {"ok": false, "why": "the market holds nothing to sell"}
	var r1: Dictionary = KTrade.buy(km, shop, inv, "player", good, 2)
	if bool(r1["ok"]):
		sim.call("book_player_trade", "buy", good, 2)
	var rep: Variant = ledger_report()
	var have: float = float(inv.call("amount", KTrade.item_of(shop, good)))
	var off: Array = sim.call("money_mirror_off")
	var resid: float = maxf(float((rep as Dictionary)["max_abs_residual"]), absf(float((rep as Dictionary)["money_residual"])))
	if not bool(r1["ok"]) or have < 2.0 - 1e-6 or resid > 1e-3 or not off.is_empty():
		return {"ok": false, "why": "the player's purchase of %s at the market: %s, in the bag %.1f kg, residual %.4f, %s" % [good, str(r1.get("why", "")), have,
			resid, str(off.slice(0, 2))]}
	return {"ok": true, "why": ""}


func extra_report() -> void:
	var mt: Dictionary = sim.get("metrics")
	var kinds := {}
	for r: Array in recs:
		kinds[r[0]] = int(kinds.get(r[0], 0)) + 1
	var beds := {}
	for r2: Array in recs:
		if str(r2[0]) != "porter":
			beds[(r2[1] as Dictionary)["bed_pos"]] = true
	print("  people: %d citizens, %d named, %d nomads (%d present), %d porters; %d bed records for them" % [int(kinds.get("cit", 0)),
		int(kinds.get("named", 0)), int(kinds.get("nomad", 0)), _present_nomads(), int(kinds.get("porter", 0)), beds.size()])
	var hm := 0
	for v: Variant in _hh_meals:
		hm += int(v)
	print("  meals: %d household meals read off the pantries; the sim's count %d (%d two-food)" % [hm, int(mt.get("meals_eaten", 0)),
		int(mt.get("two_food_meals", 0))])
	print("  goods: %.0f kg made, %.0f kg spoiled, %.0f kg beast feed, %.0f kg wear; %d convoy deliveries, %d porter deliveries, %d stall sales" % [
		float(mt.get("produced_kg", 0.0)), float(mt.get("spoiled_kg", 0.0)), float(mt.get("beast_feed_kg", 0.0)), float(mt.get("wear_kg", 0.0)),
		int(mt.get("convoy_deliveries", 0)), int(mt.get("porter_deliveries", 0)), int(mt.get("market_sales", 0))])
	print("  workshops: %d (%d stations a worker can be credited at)" % [(sim.get("workshops") as Array).size(), _ws_pos.size()])
	if host:
		var posted := 0
		for ws: Dictionary in (sim.get("workshops") as Array):
			if int(ws.get("posts", 0)) > 0:
				posted += 1
		var away := 0
		for r3: Array in recs:
			if bool((r3[1] as Dictionary).get("away", false)):
				away += 1
		var cap_s := 0.0
		for st: Dictionary in _stalls():
			cap_s += float(st.get("cap_kg", 0.0))
		var now_m := float(sim.get("clock_min"))
		for r4: Array in recs:
			var c4: Dictionary = r4[1]
			if not _skip(r4) and str(c4.get("phase", "")) == "go" and now_m - float(c4.get("go_t", now_m)) > 120.0:
				var pl: Array = c4.get("plan", [])
				print("  long walk: %s %s to %s, %.0f min, at %s goal %s, s %.0f of %.0f m" % [str(c4["id"]), str((c4["task"] as Dictionary).get("act", "")),
					str((c4["task"] as Dictionary).get("dest", "")), now_m - float(c4["go_t"]), str(c4["pos"]), str(c4.get("goal_pos")),
					float(c4.get("route_s", 0.0)), float((pl[1] as PackedFloat32Array)[(pl[1] as PackedFloat32Array).size() - 1]) if pl.size() > 1 else -1.0])
		print("  host: %d beds, %d people away (no bed); %d workshops with posts; holds over at open %d; stalls hold %.0f kg on their beds; %d lift rides" % [
			int(mt.get("beds", 0)), away, posted, int(mt.get("holds_over_at_open", 0)), cap_s, int(mt.get("lift_rides", 0))])


func _present_nomads() -> int:
	var n := 0
	for r: Array in recs:
		if str(r[0]) == "nomad" and not _skip(r):
			n += 1
	return n
