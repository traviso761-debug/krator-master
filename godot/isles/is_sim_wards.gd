extends RefCounted
## Kautoa's sim on the ward plan (the owner's proposal "Kautoa redesign: a Polynesian royal seat", step K4): the page's
## places (godot/data/kautoa/sim.json) were laid on Voth's streets; isles/is_wards.gd replaces those streets and their
## houses with wards of compounds. This turns the page's places onto the new plan before the sim registers them, so every
## rule of the sim (Skywatch's: goods in containers, a carrier for every move, the books) runs unchanged on it.
##   homes      the page's houses whose lots the plan dropped are gone; their people (the census) are re-housed by
##              compound: one household to each compound's house, sized by its wealth (poor, middle, rich), the town's
##              number kept
##   trades     a workshop or shop whose lot was dropped moves into a compound's under-house (ISMOD's trade axis: the
##              loom, the kiln, the bench under the house), the nearest compound of the ward that has none yet; its kind,
##              recipe and posts unchanged, so most work is done at home
##   granaries  a granary whose lot was dropped becomes a compound's granary on piles, the nearest free one
##   greens     the page's parks and plazas off the new plan are gone; each ward's natara is a green
##   plots      each garden wedge plot is a field of its nearest ward (taro or banana), worked by the ward's people and
##              carried to the nearest store: the ward's food in the town's food chain. A plot is not one of the farm
##              ring's fields (those are kept as books, is_sim_layer.gd _setup_farms)
## Every new place keeps the page's record shape (x, z, y, ry, door, activities, people, store, tags.lot, tags.key).
##   IsSimWards.adapt(simdata, laid, js_lot_ids) -> stats      # simdata["places"] rewritten in place

const SIZE := {"poor": 5.0, "middle": 7.0, "rich": 10.0}     # a household's people by its compound's wealth, before scaling
const MIN_PEOPLE := 2
const PLOT_CROPS := ["field:taro", "field:taro", "field:banana"]
const GREEN_KINDS := ["green", "plaza", "park"]


const STALL_M := 200.0               # a ward's natara has a food seller this near, or it gets a stall


static func _house_door(L: Dictionary) -> Dictionary:
	var ry: float = float(L.get("ry", 0.0))
	var r: float = float(L["d"]) * 0.5 + 0.6
	return {"x": snappedf(float(L["x"]) + sin(ry) * r, 0.01), "z": snappedf(float(L["z"]) + cos(ry) * r, 0.01), "y": float(L.get("y", 0.0))}


static func _centroid(poly: Array) -> Vector2:
	var c := Vector2.ZERO
	for q: Variant in poly:
		c += Vector2(float(q[0]), float(q[1]))
	return c / maxf(1.0, float(poly.size()))


static func _in_any(p: Vector2, polys: Array) -> bool:
	for P: PackedVector2Array in polys:
		if Geometry2D.is_point_in_polygon(p, P):
			return true
	return false


static func adapt(sd: Dictionary, laid: Dictionary, js_lot_ids: Dictionary) -> Dictionary:
	var st := {"homes_dropped": 0, "people_rehoused": 0, "homes_new": 0, "trades_moved": 0, "trades_unplaced": 0,
		"granaries_moved": 0, "greens_dropped": 0, "greens_new": 0, "plots": 0, "places_dropped": 0}
	var lot_by_id := {}
	for L_v: Variant in (laid.get("lots", []) as Array):
		lot_by_id[str((L_v as Dictionary)["id"])] = L_v
	var compounds: Array = laid.get("compounds", [])
	var wards: Array = laid.get("wards", [])
	# the new plan's open ground the page's greens may stay in: the market plazas and the royal green
	var keep_green := []
	for g_v: Variant in (laid.get("greens", []) as Array):
		var g: Dictionary = g_v
		if str(g.get("district", "")) in ["market", "precinct"]:
			keep_green.append(PackedVector2Array(Array(g["poly"]).map(func(q: Variant) -> Vector2: return Vector2(float(q[0]), float(q[1])))))
	var kept: Array = []
	var people_by := {"poor": 0, "middle": 0, "rich": 0}
	var tmpl := {}                       # a dropped record of each kind, the shape new ones copy
	var movers: Array = []
	var granaries: Array = []
	for sp_v: Variant in (sd.get("places", []) as Array):
		var sp: Dictionary = sp_v
		var tags: Dictionary = sp.get("tags", {})
		var lot := str(tags.get("lot", "")) if tags.get("lot") != null else ""
		var kind := str(sp.get("kind", ""))
		if kind in GREEN_KINDS and lot == "":
			if not tmpl.has(kind):
				tmpl[kind] = sp
			if _in_any(Vector2(float(sp["x"]), float(sp["z"])), keep_green):
				kept.append(sp)
			else:
				st["greens_dropped"] += 1
			continue
		if lot != "" and lot_by_id.has(lot) and js_lot_ids.has(lot):
			# a lot the plan moved (Izanitown's, re-laid on the water): its place follows it, centre and door, in its frame
			var o: Array = js_lot_ids[lot]
			var Ln: Dictionary = lot_by_id[lot]
			var oc := Vector2(float(o[0]), float(o[1]))
			var nc := Vector2(float(Ln["x"]), float(Ln["z"]))
			var dry: float = float(Ln.get("ry", 0.0)) - float(o[2])
			if oc.distance_to(nc) > 0.5 or absf(dry) > 0.001:
				var mv := func(q: Vector2) -> Vector2: return nc + (q - oc).rotated(-dry)
				var c0: Vector2 = mv.call(Vector2(float(sp["x"]), float(sp["z"])))
				sp["x"] = snappedf(c0.x, 0.01)
				sp["z"] = snappedf(c0.y, 0.01)
				sp["ry"] = float(sp.get("ry", 0.0)) + dry
				var dr: Dictionary = sp.get("door", {})
				if not dr.is_empty():
					var d0: Vector2 = mv.call(Vector2(float(dr["x"]), float(dr["z"])))
					dr["x"] = snappedf(d0.x, 0.01)
					dr["z"] = snappedf(d0.y, 0.01)
				tags["district"] = str(Ln.get("district", tags.get("district", "")))
				st["places_moved"] = int(st.get("places_moved", 0)) + 1
		if lot == "" or lot_by_id.has(lot) or not js_lot_ids.has(lot):
			kept.append(sp)                # on the new plan, or not a town lot (the farm ring)
			continue
		# its lot is one the ward plan dropped
		var people: int = int(sp.get("people", 0))
		if kind in ["home", "residence"] or people > 0:
			var cls := str(sp.get("cls", tags.get("cls", "poor")))
			if not people_by.has(cls):
				cls = "rich" if cls in ["landmark", "noble"] else "poor"
			people_by[cls] = int(people_by[cls]) + people
			if not tmpl.has("home:" + cls):
				tmpl["home:" + cls] = sp
			st["homes_dropped"] += 1
		elif kind == "granary":
			granaries.append(sp)
		elif kind == "lot":
			st["places_dropped"] += 1      # a building site on a lot that is no longer laid
		else:
			movers.append(sp)
	var total := 0
	for k: String in people_by:
		total += int(people_by[k])
	# ---- the households, one to each compound's house
	var homes: Array = []
	var wsum := 0.0
	for C_v: Variant in compounds:
		var C: Dictionary = C_v
		var L: Dictionary = lot_by_id.get(str(C["house"]), {})
		if L.is_empty():
			continue
		var cls2 := str(L.get("cls", "poor"))
		if not SIZE.has(cls2):
			cls2 = "poor"
		homes.append([C, L, cls2])
		wsum += float(SIZE[cls2])
	var placed := 0
	var shares: Array = []
	for i in homes.size():
		var exact: float = float(SIZE[homes[i][2]]) * float(total) / maxf(1.0, wsum)
		var n: int = maxi(MIN_PEOPLE, int(floor(exact)))
		shares.append([n, exact - floor(exact), i])
		placed += n
	shares.sort_custom(func(a: Array, b: Array) -> bool: return float(a[1]) > float(b[1]))
	var si := 0
	while placed < total and not shares.is_empty():
		shares[si % shares.size()][0] = int(shares[si % shares.size()][0]) + 1
		placed += 1
		si += 1
	shares.sort_custom(func(a: Array, b: Array) -> bool: return int(a[2]) < int(b[2]))
	var under := {}                      # house lot id -> it holds a trade
	for i in homes.size():
		var C2: Dictionary = homes[i][0]
		var L2: Dictionary = homes[i][1]
		var cls3: String = homes[i][2]
		var t: Dictionary = (tmpl.get("home:" + cls3, tmpl.get("home:poor", tmpl.get("home:middle", {}))) as Dictionary)
		var n2: int = int(shares[i][0])
		var store := {}
		for g2: Variant in (t.get("store", {"taro": 20, "rice": 20, "fish": 10}) as Dictionary).keys():
			store[g2] = int(round(float((t.get("store", {}) as Dictionary).get(g2, 20)) * float(n2) / maxf(1.0, float(t.get("people", 5)))))
		var acts: Dictionary = (t.get("activities", {"SLEEP": 5, "EAT": 5, "REST": 5, "IDLE": 5, "HOUSEWORK": 5}) as Dictionary).duplicate()
		for a: String in acts.keys():
			acts[a] = n2
		kept.append({"id": "kautoa.kw.%s" % str(L2["id"]).trim_prefix("kw."), "name": "%s compound" % str(C2["ward"]), "kind": "home",
			"x": float(L2["x"]), "z": float(L2["z"]), "y": float(L2.get("y", 0.0)), "ry": float(L2.get("ry", 0.0)), "door": _house_door(L2),
			"activities": acts, "indoor": true, "people": n2, "cls": cls3, "rentBeds": 0, "store": store, "layer": "pedestrian", "wander": 0,
			"tags": {"key": str(L2["key"]), "lot": str(L2["id"]), "tag": "", "trade": null, "cls": cls3, "district": str(C2["ward"]),
				"role": null, "compound": str(C2["id"]), "ward": str(C2["ward"])}})
		st["homes_new"] += 1
		st["people_rehoused"] += n2
	# ---- the trades into the under-houses: the nearest compound without one, middle and poor first
	for sp2: Dictionary in movers:
		var p0 := Vector2(float(sp2["x"]), float(sp2["z"]))
		var best := -1
		var bd := INF
		for i in homes.size():
			var L3: Dictionary = homes[i][1]
			if under.has(str(L3["id"])) or bool(L3.get("shore", false)):
				continue
			var d := Vector2(float(L3["x"]), float(L3["z"])).distance_to(p0) * (1.6 if homes[i][2] == "rich" else 1.0)
			if d < bd:
				bd = d
				best = i
		if best < 0:
			st["trades_unplaced"] += 1
			continue
		var L4: Dictionary = homes[best][1]
		under[str(L4["id"])] = true
		var np := sp2.duplicate(true)
		np["x"] = float(L4["x"])
		np["z"] = float(L4["z"])
		np["y"] = float(L4.get("y", 0.0))
		np["ry"] = float(L4.get("ry", 0.0))
		np["door"] = _house_door(L4)
		(np["tags"] as Dictionary)["lot"] = str(L4["id"])
		(np["tags"] as Dictionary)["district"] = str((homes[best][0] as Dictionary)["ward"])
		(np["tags"] as Dictionary)["under_house"] = true
		kept.append(np)
		st["trades_moved"] += 1
	# ---- a ward with no food seller near its natara gets a corner stall in an under-house (K4's audit: the page's food shops
	# stood in its two markets and Izanitown, and 13870 times a household found none in reach)
	var sellers: Array = []
	for sp4: Dictionary in kept:
		var k4 := str((sp4.get("tags", {}) as Dictionary).get("key", ""))
		if str(sp4["kind"]) == "market" or (str(sp4["kind"]) == "shop" and k4 in ["ie-trader", "vern_shops", "ward-stall"]):
			sellers.append(Vector2(float(sp4["x"]), float(sp4["z"])))
	# every home within STALL_M of a food seller: the homes taken west to east, a stall under the nearest free house (a
	# compound's, or one of Izanitown's kept homes) within 60 m of each one left uncovered
	var cands: Array = []                 # [lot id, pos, rec for the stall's frame, door, ward]
	for hv: Variant in homes:
		var Lc: Dictionary = (hv as Array)[1]
		if not bool(Lc.get("shore", false)):
			cands.append([str(Lc["id"]), Vector2(float(Lc["x"]), float(Lc["z"])), Lc, _house_door(Lc), str(((hv as Array)[0] as Dictionary)["ward"])])
	for sp5: Dictionary in kept:
		var tg: Dictionary = sp5.get("tags", {})
		if str(sp5["kind"]) == "home" and not tg.has("compound") and tg.get("lot") != null:
			cands.append([str(tg["lot"]), Vector2(float(sp5["x"]), float(sp5["z"])), sp5, (sp5["door"] as Dictionary).duplicate(), str(tg.get("district", ""))])
	var order: Array = range(cands.size())
	order.sort_custom(func(a: int, b: int) -> bool: return (cands[a][1] as Vector2).x < (cands[b][1] as Vector2).x)
	var ns := 0
	for i in order:
		var ph: Vector2 = cands[i][1]
		var near := INF
		for q4: Vector2 in sellers:
			near = minf(near, q4.distance_to(ph))
		if near <= STALL_M:
			continue
		var bi2 := -1
		var bd3 := INF
		for j2 in cands.size():
			if under.has(str(cands[j2][0])):
				continue
			var d5: float = (cands[j2][1] as Vector2).distance_to(ph)
			if d5 < bd3 and d5 <= 60.0:
				bd3 = d5
				bi2 = j2
		if bi2 < 0:
			continue
		var R6: Dictionary = cands[bi2][2]
		var wid2: String = cands[bi2][4]
		under[str(cands[bi2][0])] = true
		kept.append({"id": "kautoa.stall.%d" % ns, "name": "%s's stall" % wid2, "kind": "shop",
			"x": float(R6["x"]), "z": float(R6["z"]), "y": float(R6.get("y", 0.0)), "ry": float(R6.get("ry", 0.0)), "door": cands[bi2][3],
			"activities": {"WORK": 2, "BUY": 5}, "indoor": true, "rentBeds": 0, "layer": "pedestrian", "wander": 0,
			"tags": {"key": "ward-stall", "lot": str(cands[bi2][0]), "tag": "", "trade": "shopkeepers and assistants", "cls": "shop",
				"district": wid2, "role": "shop", "ward": wid2, "under_house": true}})
		sellers.append(cands[bi2][1])
		ns += 1
	st["stalls"] = ns
	# ---- the granaries onto the compounds' granaries on piles
	var gr_lots: Array = []
	for C3_v: Variant in compounds:
		for lid: Variant in ((C3_v as Dictionary).get("lots", []) as Array):
			var Lg: Dictionary = lot_by_id.get(str(lid), {})
			if not Lg.is_empty() and str(Lg.get("key", "")).begins_with("ie-granary"):
				gr_lots.append(Lg)
	var used := {}
	for sp3: Dictionary in granaries:
		var p1 := Vector2(float(sp3["x"]), float(sp3["z"]))
		var bi := -1
		var bd2 := INF
		for j in gr_lots.size():
			if used.has(j):
				continue
			var d2 := Vector2(float(gr_lots[j]["x"]), float(gr_lots[j]["z"])).distance_to(p1)
			if d2 < bd2:
				bd2 = d2
				bi = j
		if bi < 0:
			st["places_dropped"] += 1
			continue
		used[bi] = true
		var Lg2: Dictionary = gr_lots[bi]
		var ng := sp3.duplicate(true)
		ng["x"] = float(Lg2["x"])
		ng["z"] = float(Lg2["z"])
		ng["y"] = float(Lg2.get("y", 0.0))
		ng["ry"] = float(Lg2.get("ry", 0.0))
		ng["door"] = _house_door(Lg2)
		(ng["tags"] as Dictionary)["lot"] = str(Lg2["id"])
		(ng["tags"] as Dictionary)["key"] = str(Lg2["key"])
		(ng["tags"] as Dictionary)["district"] = str(Lg2.get("district", ""))
		kept.append(ng)
		st["granaries_moved"] += 1
	# ---- the natara greens
	var gt: Dictionary = tmpl.get("green", tmpl.get("plaza", {}))
	for W_v: Variant in wards:
		var W: Dictionary = W_v
		var c: Vector2 = W["c"] if W["c"] is Vector2 else Vector2(float(W["c"][0]), float(W["c"][1]))
		var off: float = float(W.get("rn", 14.0)) * 0.6
		kept.append({"id": "kautoa.natara.%s" % str(W["id"]).trim_prefix("ward."), "name": "natara", "kind": "green",
			"x": c.x, "z": c.y, "y": 0.0, "ry": 0.0, "door": {"x": c.x + off, "z": c.y, "y": 0.0},
			"activities": (gt.get("activities", {"SOCIALIZE": 12, "PATROL": 2}) as Dictionary).duplicate(), "indoor": {}, "rentBeds": 0,
			"layer": "pedestrian", "wander": float(W.get("rn", 14.0)) * 0.5,
			"tags": {"key": "green:natara", "lot": null, "trade": null, "cls": "green", "district": str(W["id"]), "role": "park", "ward": str(W["id"])}})
		st["greens_new"] += 1
	# ---- the ward plots in the garden wedges, each its nearest ward's
	var pi := 0
	for g3_v: Variant in (laid.get("greens", []) as Array):
		var g3: Dictionary = g3_v
		if not bool(g3.get("garden", false)):
			continue
		var cc := _centroid(g3["poly"])
		var ward := ""
		var wd := INF
		for W2_v: Variant in wards:
			var W2: Dictionary = W2_v
			var c2: Vector2 = W2["c"] if W2["c"] is Vector2 else Vector2(float(W2["c"][0]), float(W2["c"][1]))
			if c2.distance_to(cc) < wd:
				wd = c2.distance_to(cc)
				ward = str(W2["id"])
		var crop: String = PLOT_CROPS[pi % PLOT_CROPS.size()]
		g3["ward"] = ward
		kept.append({"id": "kautoa.plot.%d" % pi, "name": "%s's garden (%s)" % [ward, crop.trim_prefix("field:")], "kind": "field",
			"x": cc.x, "z": cc.y, "y": 0.0, "ry": 0.0, "door": {"x": cc.x, "z": cc.y, "y": 0.0}, "activities": {"WORK": 12}, "indoor": {},
			"rentBeds": 0, "layer": "pedestrian", "wander": 8,
			"tags": {"key": crop, "lot": null, "trade": "farmhands and ploughmen", "cls": "field", "district": ward, "role": null,
				"crop": crop.trim_prefix("field:"), "ward": ward, "ward_plot": true, "green": str(g3["id"])}})
		st["plots"] += 1
		pi += 1
	sd["places"] = kept
	st["people_census"] = total
	return st
