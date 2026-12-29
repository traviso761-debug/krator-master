extends RefCounted
## Mav's Refuge's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md steps 1 and 7b). Read only: it
## steps the sim by its own step_minutes and switches the host's process off (the host steps the sim, the Coterie village
## and the nomad camp from its _process).
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=mavs_refuge --days=2
##
## Mav's is a host on the shared town sim (godot/krator/sim/town/, RECONCILE.md step 7b), so this adapter is its own
## (it read Girder's through `extends` until then). What it holds, and how it is read:
## - People: the 4,400 citizens (the Coterie village's 400 among them), the named NPCs, the present nomad band members
##   (frozen as loaded: the camp is stepped by the host) and the 20 canopy porters (lift top to the Crown).
## - The citizens' day runs on the task chain (KTownTask): each has its own meal and drink counts (`meals`, `drinks`),
##   eats at home from the household's pantry and works at its works (`place`) once there. A band's meal is read off its
##   pantry (a fall in it: its trader carries the food home from a store in a basket); a porter eats at a store
##   near its lift top at meal times (`meals`, `drinks`); the named NPCs eat at a store near their posts (`meals`, `drinks`).
## - Routes: everyone in town walks the layout's nav graph through KTownWalk (mr_sim_layer.gd `walk`): the canopy rings,
##   the spiral ramps, the Baobab lifts (a wait for the cage and its ride), the ground trails and the ferry.
## - Stores: a hold is bounded by its drawn containers (KTownStore: bays x the container's kg and m3), a market stall by
##   the units its bed lays of its good. Carriers (porters, pack convoys) are KTownCarry carriers with their burden.
## - Money on KMoney accounts (the treasury, the Crown Market's till, the Yuni enclave, a purse a household or band, the
##   player's): `money`'s fields mirror them. The player buys at the Crown Market through KTrade (shop_record).
## - The Coterie village's canoes land fish and dock cargo through signals the village emits from its step_village, which
##   the host calls: with the host off they do not fire during the run.
const MrSim := preload("res://mavs_refuge/mr_sim_layer.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const EPS := 1e-5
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
var _hold_meta: Array = []
var _stall_meta: Array = []
var _hh_meta: Array = []
var _cit_meta: Array = []
var _nomad_meta: Array = []
var _porter_meta: Array = []
var _convoy_meta: Array = []
var _walk_n := 0
var _all_n := 0
var _walk_by := {}                 # "<kind> <act>" -> minutes on the way, for the walking line's breakdown


func scene_path() -> String:
	return "res://mavs_refuge.tscn"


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
	recs.clear()
	_cit_meta.clear()
	_nomad_meta.clear()
	_porter_meta.clear()
	_convoy_meta.clear()
	_hold_meta.clear()
	_stall_meta.clear()
	_hh_meta.clear()
	for c: Dictionary in (sim.get("citizens") as Array):
		var cid := str(c["id"])
		recs.append(["cit", c, cid, str(c["role"])])
		_cit_meta.append(["cit:" + cid, c, c["pack"] as Dictionary, c["basket"] as Dictionary])
	for nd: Dictionary in (sim.get("named_npcs") as Array):
		recs.append(["named", nd, str(nd["id"]), str(nd["name"])])
	for nm: Dictionary in (sim.get("nomad_members") as Array):
		var nid := str(nm["id"])
		recs.append(["nomad", nm, nid, str(nm["role"])])
		_nomad_meta.append(["cit:" + nid, nm])
	var pr_role := _porter_role()
	for pt: Dictionary in _porters():
		var pid := str(pt["id"])
		recs.append(["porter", pt, pid, pr_role])
		_porter_meta.append(["cit:" + pid, pt])
	for hh: Dictionary in (sim.get("households") as Array):
		_hh_prev.append(_food(hh["pantry"]))
		_hh_meals.append(0)
		_hh_meta.append(["pantry:" + str(hh["id"]), _v2(hh["home_pos"]), hh["pantry"] as Dictionary])
	for nhh: Dictionary in (sim.get("nomad_households") as Array):
		_nhh_prev.append(_food(nhh["pantry"]))
		_nhh_meals.append(0)
	var holds_d: Dictionary = sim.get("holds")
	for hid_k: Variant in holds_d:
		var hd_m: Dictionary = holds_d[hid_k]
		_hold_meta.append(["hold:" + str(hid_k), _v2(hd_m["pos"]), hd_m["stocks"] as Dictionary])
	for st_m: Dictionary in _stalls():
		_stall_meta.append(["stall:" + str(st_m["id"]), _v2(st_m["pos"]), str(st_m["good"]), st_m])
	for cv_m: Dictionary in (sim.get("convoys") as Array):
		_convoy_meta.append(["cv:" + str(cv_m["id"]), cv_m])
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


## a meal: a food in the pantry fell (a meal takes 0.02-0.30 kg of each food it uses; the pantry rises only by a basket
## carried home from a store, and nothing else takes from it while the band camp is not stepped)
func _ate(prev: Array, cur: Array) -> bool:
	for i: int in range(cur.size()):
		if float(prev[i]) - float(cur[i]) > 0.004:
			return true
	return false


func label() -> String:
	return "Mav's Refuge"


## the pace the sim moves its people at: WALK_M_SIM_MIN metres a sim minute (_update_citizen_poses_for_hour's max_step;
## an empty porter walks at it too, a loaded one at PORTER_M_SIM_MIN)
func walk_m_min() -> float:
	return MrSim.WALK_M_SIM_MIN


func _food_goods() -> Array:
	return MrSim.FOOD_GOODS


func _porter_m_min() -> float:
	return MrSim.PORTER_M_SIM_MIN


func _porters() -> Array:
	return sim.get("canopy_porters")


func _porter_role() -> String:
	return "Canopy Hauler"


func _convoy_head(cv: Dictionary) -> Vector2:
	var pose: Dictionary = MrSim._sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, float(cv["head_s"]))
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
			var wk: String = "%s %s" % [str(r[0]), str((r[1] as Dictionary).get("act", ""))]
			_walk_by[wk] = int(_walk_by.get(wk, 0)) + 1


## H1: the host ticks the sim with the sky's day, on the one clock's day; H2: the economy's hour is stepped from the
## people's minute (the hourly audits are run from the slice that moves the people)
func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://mavs_refuge.gd")
	if src.find("sim_layer.step_frame(") < 0 or src.find("sky.day * 1440.0") < 0:
		off.call("H1 day fixed", "mavs_refuge.gd does not tick the sim with the sky's day")
	elif src.find("KGamePace.DAY_REAL_MIN") < 0:
		off.call("H1 day fixed", "mavs_refuge.gd's sky day is not the one clock's (KGamePace.DAY_REAL_MIN)")
	var ss := FileAccess.get_file_as_string("res://mavs_refuge/mr_sim_layer.gd")
	if ss.find("func _tick_slice(") < 0 or ss.find("_hourly_acc_min += dt_m") < 0 or ss.find("_step_hourly_audits(hrs_elapsed)") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")


func people() -> Array:
	return recs


func _skip(r: Array) -> bool:
	return str(r[0]) == "nomad" and not bool((r[1] as Dictionary).get("present", false))


func _walking(r: Array) -> bool:
	if str(r[0]) == "porter":
		return bool((r[1] as Dictionary).get("moving", true))
	return bool((r[1] as Dictionary).get("moving", false))


func _v2(p: Variant) -> Vector2:
	var v: Vector3 = p
	return Vector2(v.x, v.z)


func person(r: Array) -> Dictionary:
	var kind: String = r[0]
	var c: Dictionary = r[1]
	var id: String = r[2]
	var p3: Vector3 = c["pos"]
	var walking := _walking(r)
	var act: String = str(c.get("act", ""))
	if kind == "porter" and not (act in ["EAT", "SLEEP"]):
		act = "HAUL %s" % str(c["good"])
	var role: String = r[3]
	var meals := 0
	if kind == "nomad":
		var nh := int(c["nhh_idx"])
		meals = int(_nhh_meals[nh]) if nh < _nhh_meals.size() else 0
	else:
		meals = int(c.get("meals", 0))
	# a named NPC eats at a store near its post at the meal hours (`meals`, `drinks` on its record)
	var wp := ""
	var drinks := meals
	if kind == "cit" or kind == "porter" or kind == "named":
		drinks = int(c.get("drinks", 0))
	if kind == "cit":
		if act == "WORK" and bool(c.get("arrived", false)):
			wp = str(c.get("place", ""))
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
		if kind == "nomad" and int(c.get("member_role_idx", -1)) == 2 and sim.get("walk") != null:
			# a band's trader walks from its camp to the nearest store with food and back with the basket
			var src: Dictionary = sim.call("_food_source", c["bed_pos"] as Vector3, 1.0)
			if not src.is_empty():
				b = maxf(b, float(sim.call("route_m", c["bed_pos"] as Vector3, src["pos"] as Vector3)) / walk_m_min() + 15.0)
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
			# Mav's citizens eat and rest at their household's home
			if str(r[0]) == "cit":
				var home: Vector3 = ((sim.get("households") as Array)[int(c["hh_id"])] as Dictionary)["home_pos"]
				legs.append_array([[home, c["work_pos"]], [home, c.get("work_pos_b", c["work_pos"])], [home, c["social_pos"]], [c["bed_pos"], home]])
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
## straight read of the bed records the people hold; a porter holds the bed it was dealt (`bed_pos`), one dealt none
## has no bed
func homeless() -> int:
	var by_bed := {}
	var n := 0
	for r: Array in recs:
		var c: Dictionary = r[1]
		if str(r[0]) == "porter" and not c.has("bed_pos"):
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
	for hm: Array in _hold_meta:
		out[hm[0]] = [hm[1], (hm[2] as Dictionary).duplicate()]
	for sm: Array in _stall_meta:
		out[sm[0]] = [sm[1], {sm[2]: float((sm[3] as Dictionary).get("stock_kg", 0.0))}]
	for hhm: Array in _hh_meta:
		out[hhm[0]] = [hhm[1], (hhm[2] as Dictionary).duplicate()]
	var nms: Array = sim.get("nomad_members")
	for nhh: Dictionary in (sim.get("nomad_households") as Array):
		var mem: Array = nhh["members"]
		var at := Vector2.ZERO
		if not mem.is_empty() and int(mem[0]) < nms.size():
			at = _v2((nms[int(mem[0])] as Dictionary)["bed_pos"])
		out["pantry:" + str(nhh["id"])] = [at, (nhh["pantry"] as Dictionary).duplicate()]
	for pm: Array in _porter_meta:
		var pt: Dictionary = pm[1]
		if float(pt.get("carry_kg", 0.0)) > EPS:
			out[pm[0]] = [_v2(pt["pos"]), {str(pt["good"]): float(pt["carry_kg"])}]
	# a citizen's packed meal and an errand's basket
	for cm: Array in _cit_meta:
		var pk: Dictionary = cm[2]
		var bk: Dictionary = cm[3]
		if pk.is_empty() and bk.is_empty():
			continue
		var c: Dictionary = cm[1]
		var p3: Vector3 = c["pos"]
		var gs := pk.duplicate()
		for g: Variant in bk:
			gs[g] = float(gs.get(g, 0.0)) + float(bk[g])
		out[cm[0]] = [Vector2(p3.x, p3.z), gs]
	# a band's trader with the basket it walks home from a store
	for nm_m: Array in _nomad_meta:
		var nm: Dictionary = nm_m[1]
		var nbk: Dictionary = nm.get("basket", {})
		if not nbk.is_empty():
			out[nm_m[0]] = [_v2(nm["pos"]), nbk.duplicate()]
	for cvm: Array in _convoy_meta:
		var cv: Dictionary = cvm[1]
		var cv_ld: Dictionary = ((cv["cr"] as Dictionary)["load"] as Dictionary).duplicate() if cv.has("cr") else {str(cv["good"]): float(cv.get("carry_kg", 0.0))}
		out[cvm[0]] = [_convoy_head(cv), cv_ld]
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
## metrics.ledger_max_res). Mav's money closes on three pots: treasury, citizens and the geomancers' enclave
func ledger_report() -> Variant:
	var L: Dictionary = sim.get("ledger")
	var world_st: Dictionary = sim.call("_all_world_stocks") if sim.has_method("_all_world_stocks") else {}
	var mx := 0.0
	for g: Variant in L:
		var r: Dictionary = L[g]
		var want: float = float(r["opening"]) + float(r["produced"]) + float(r["imported"]) - float(r["exported"]) \
			- float(r["consumed"]) - float(r["spoiled"]) - float(r["stolen"])
		var cur_g: float = float(world_st.get(str(g), 0.0)) if not world_st.is_empty() else float(sim.call("_total_world_stock", str(g)))
		mx = maxf(mx, absf(want - cur_g))
	var m: Dictionary = sim.get("money")
	var m_want: float = float(m["opening"]) + float(m["imported"]) - float(m["exported"]) - float(m["stolen"])
	var m_res: float = m_want - (float(m["treasury"]) + float(m["citizens"]) + float(m["geomancers"]) + float(m.get("tills", 0.0)))
	return {"max_abs_residual": mx, "money_residual": m_res}


func holdings() -> Variant:
	if sim.has_method("_all_world_stocks"):
		return sim.call("_all_world_stocks")
	var out := {}
	for g: String in MrSim.GOODS:
		out[g] = float(sim.call("_total_world_stock", g))
	return out


func spoiled() -> float:
	var s := 0.0
	var L: Dictionary = sim.get("ledger")
	for g: Variant in L:
		s += float((L[g] as Dictionary).get("spoiled", 0.0))
	return s


## a hold is a store bounded by its drawn containers (KTownStore: cap_kg and cap_m3, its goods at their densities); a
## market stall by the units its bed lays of its good's cargo
func stores() -> Variant:
	var out: Array = []
	var dn: Dictionary = MrSim.dens()
	var holds: Dictionary = sim.get("holds")
	for id: Variant in holds:
		var hd: Dictionary = holds[id]
		var h: Vector2 = KTownLines.held(hd, dn) if hd.has("hold") else KTownStore.held(hd, dn)
		out.append({"id": "%s (%s, %d %s)" % [str(id), str(hd["kind"]), int(hd.get("bays", 0)), str(hd["c_kind"])], "kg": h.x, "m3": h.y,
			"cap_kg": float(hd.get("cap_kg", -1.0)), "cap_m3": float(hd.get("cap_m3", -1.0))})
	for st: Dictionary in _stalls():
		var kg: float = float(st.get("stock_kg", 0.0))
		out.append({"id": "stall %s (%s)" % [str(st["id"]), str(st["good"])], "kg": kg, "m3": kg / float(dn.get(str(st["good"]), 500.0)),
			"cap_kg": float(st.get("cap_kg", -1.0)), "cap_m3": float(st.get("cap_m3", -1.0))})
	return out


## the porters and the pack convoys: their loads are fixed (4 kg from a hold, 12 kg landed), with no capacity on the
## record and no check against a porter's strength or a beast's pack
func carriers() -> Variant:
	var out: Array = []
	for pt: Dictionary in _porters():
		var cr: Dictionary = pt.get("cr", {})
		out.append({"id": "porter %s" % str(pt["id"]), "kg": float(pt.get("carry_kg", 0.0)), "cap_kg": float(cr.get("cap_kg", -1.0))})
	for cv: Dictionary in (sim.get("convoys") as Array):
		var cr2: Dictionary = cv.get("cr", {})
		var cv_kg: float = KTownCarry.load_kg(cr2["load"] as Dictionary) if cr2.has("load") else float(cv.get("carry_kg", 0.0))
		out.append({"id": "convoy %s (%d beasts)" % [str(cv["id"]), (cv["units"] as Array).size()], "kg": cv_kg,
			"cap_kg": float(cr2.get("cap_kg", -1.0))})
	# a citizen home from an errand, the basket on its back (what one carries: ERRAND_KG_MAX)
	for c: Dictionary in (sim.get("citizens") as Array):
		var bk: Dictionary = c.get("basket", {})
		if not bk.is_empty():
			var kg := 0.0
			for g: Variant in bk:
				kg += float(bk[g])
			out.append({"id": "errand %s" % str(c["id"]), "kg": kg, "cap_kg": MrSim.ERRAND_KG_MAX})
	for nm: Dictionary in (sim.get("nomad_members") as Array):
		var nbk: Dictionary = nm.get("basket", {})
		if not nbk.is_empty():
			var nkg := 0.0
			for g2: Variant in nbk:
				nkg += float(nbk[g2])
			out.append({"id": "errand %s" % str(nm["id"]), "kg": nkg, "cap_kg": MrSim.ERRAND_KG_MAX})
	return out


## a stall whose bed could not say what it holds keeps the town's assumed bound
func assumed() -> Array:
	var out: Array = []
	for st: Dictionary in _stalls():
		if bool(st.get("cap_assumed", false)) and float(st.get("stock_kg", 0.0)) > EPS:
			out.append("stall %s" % str(st["id"]))
	return out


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
		if str(r[0]) == "porter" or _skip(r):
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


## those at work, eating or drinking now, where they are (a porter only at its meal: its `act` is "" or "EAT")
func users() -> Array:
	var out: Array = []
	for r: Array in recs:
		if _skip(r):
			continue
		var c: Dictionary = r[1]
		if str(c.get("act", "")) in ["WORK", "EAT", "DRINK"] and not bool(c.get("moving", false)):
			out.append(_v2(c["pos"]))
		elif c.has("ate_min") and float(sim.get("clock_min")) - float(c["ate_min"]) <= 1.0:
			# a home meal finished this minute, its eater already on to the next task
			out.append(_v2(c["ate_pos"]))
	return out


## every workshop that produces, the salvage crews included (they produce at their smithy with no worker of their own)
func worked_places() -> Array:
	var out: Array = []
	for ws: Dictionary in (sim.get("workshops") as Array):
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
	if _all_n > 0:
		var wks: Array = _walk_by.keys()
		wks.sort_custom(func(a: Variant, b: Variant) -> bool: return int(_walk_by[a]) > int(_walk_by[b]))
		var wparts := PackedStringArray()
		for wk: Variant in wks.slice(0, 8):
			wparts.append("%s %.1f%%" % [str(wk), 100.0 * float(_walk_by[wk]) / float(_all_n)])
		print("  walking by who and what: " + ", ".join(wparts))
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
	var dr := 0
	for c: Dictionary in (sim.get("citizens") as Array):
		hm += int(c.get("meals", 0))
		dr += int(c.get("drinks", 0))
	print("  meals: %d citizens' meals, %d drinks; the sim's count %d (%d two-food)" % [hm, dr, int(mt.get("meals_eaten", 0)),
		int(mt.get("two_food_meals", 0))])
	print("  goods: %.0f kg made, %.0f kg spoiled, %.0f kg beast feed, %.0f kg wear; %d convoy deliveries, %d porter deliveries, %d stall sales" % [
		float(mt.get("produced_kg", 0.0)), float(mt.get("spoiled_kg", 0.0)), float(mt.get("beast_feed_kg", 0.0)), float(mt.get("wear_kg", 0.0)),
		int(mt.get("convoy_deliveries", 0)), int(mt.get("porter_deliveries", 0)), int(mt.get("market_sales", 0))])
	print("  workshops: %d (%d stations a worker can be credited at)" % [(sim.get("workshops") as Array).size(), _ws_pos.size()])
	var m: Dictionary = sim.get("money")
	print("  Mav's: %d porter pickups + convoy deliveries (metrics.lift_loads_hauled; no lift carrier); canoes %.0f kg fish, %d cargo dockings (the village is host-stepped: off here)" % [
		int(mt.get("lift_loads_hauled", 0)), float(mt.get("canoe_fish_kg", 0.0)), int(mt.get("canoe_cargo_deliveries", 0))])
	print("  money: treasury %.1f, citizens %.1f, geomancers %.1f, till %.1f T; royalty paid %.2f T" % [float(m["treasury"]), float(m["citizens"]),
		float(m["geomancers"]), float(m.get("tills", 0.0)), float(m["royalty_paid"])])
	print("  walk: %d nav nodes, %d lift rides, %d route failures" % [int(mt.get("nav_nodes", 0)), int(mt.get("lift_rides", 0)), int(mt.get("route_failures", 0))])


func _present_nomads() -> int:
	var n := 0
	for r: Array in recs:
		if str(r[0]) == "nomad" and not _skip(r):
			n += 1
	return n
