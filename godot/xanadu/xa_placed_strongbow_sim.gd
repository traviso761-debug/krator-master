extends "res://xanadu/xa_placed_city_sim.gd"
## Open-World Strongbow Arcology Foot-Town Simulation (`sfgtxw10kr`, Oidong Scarp Salvage Hub & Lift Terminus)
## mounted in `res://xanadu_open.tscn --drawn` via `res://xanadu/xa_strongbow_mount.gd` on `SbHomes` (`xanadu-scrap` lots),
## `Serai` (`sb.hall.serai`), and `ArcologyGrandLobby` (`sb.hall.lobby`).
## Runs hull-breaker salvage yards, scrap-iron bloomeries, tool forges, cooperages, joineries, ring farms, and bakeries,
## trading salvaged scrap, iron, tools, casks, and furniture by `strongbow_basalt_mule` `KBeast` pack-trains with
## Strongbow's valley farm hamlets, Gihon (Sultan's Heir's Mint), Kirstabal, Longsong Monastery, and Qiblai.

const SbWorks := preload("res://strongbow/sb_works.gd")
const SbHuman := preload("res://strongbow/sb_human.gd")
const SbHomes := preload("res://strongbow/sb_homes.gd")
const SbRefit := preload("res://strongbow/sb_refit.gd")

const NO_PLACE := ["xa_scrap_silos", "xa_scrap_bridge"]

const HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const GREAT_HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const GREAT := ["xa_scrap_court"]
const GUARD := {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 3, "outdoor": true}

const SUPPLIERS := [
	{
		"id": "valley_west_hamlets",
		"name": "Strongbow Valley Farm Hamlets & Kirstabal Mule Train",
		"by": "train",
		"gate": Vector2(-415.0, 240.0),
		"x": [-INF, -110.0],
		"purse": 1450.0,
		"buys": ["tools", "iron", "casks", "furniture", "dyed-cloth", "bread"],
	},
	{
		"id": "gihon_south_apron",
		"name": "Gihon Heir's Fifth & Lower Lake Salvage Caravan",
		"by": "train",
		"gate": Vector2(10.0, 445.0),
		"x": [-110.0, 140.0],
		"purse": 1750.0,
		"buys": ["iron", "scrap", "tools", "casks", "furniture", "dyed-cloth"],
	},
	{
		"id": "oidong_east_scarp",
		"name": "Longsong Monastery & Qiblai Highrift Mule Train",
		"by": "train",
		"gate": Vector2(320.0, 180.0),
		"x": [140.0, INF],
		"purse": 1600.0,
		"buys": ["tools", "iron", "scrap", "casks", "furniture", "bread"],
	},
]

var _lobby_at := Vector3(29.8, 760.2, 114.5)


static func _page_pt(q: Vector2, k: float, dz: float) -> Vector2:
	return Vector2(q.x * k, (q.y + SbHuman.PAGE.z) * k + dz)


static func _ways_in_frame(k: float, dz: float) -> Array:
	var D := SbHuman.data()
	var ways: Array = []
	var wid := 0
	for r_v: Variant in (D.get("ways", []) as Array):
		var r: Array = r_v
		if r.size() < 5:
			continue
		var pts: Array = []
		var i := 1
		while i + 1 < r.size():
			var p := _page_pt(Vector2(float(r[i]), float(r[i + 1])), k, dz)
			pts.append([p.x, p.y])
			i += 2
		if pts.size() >= 2:
			ways.append({"id": "sb.way.%d" % wid, "w": float(r[0]), "pts": pts})
			wid += 1
	var rpts: Array = []
	for q: Vector2 in SbRefit.ROUTE:
		var rp := _page_pt(q, k, dz)
		rpts.append([rp.x, rp.y])
	if rpts.size() >= 2:
		ways.append({"id": "sb.way.caravan_route", "w": 8.0, "pts": rpts})
	return ways


static func adapt_from_mount(sb_mount: Node3D, px: Array = [1082.0, 1668.0]) -> Array:
	var T := Town.new()
	var k := float(sb_mount.get("design_k"))
	var dz := float(sb_mount.get("design_z"))
	var X: Transform3D = sb_mount.call("design_xf")
	var homes_n: Node3D = sb_mount.get("homes")
	var raw_lots: Array = (homes_n.get("lots") as Array) if homes_n != null else []
	var lots: Array = []
	for L_v: Variant in raw_lots:
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk):
			continue
		lots.append(L)
	var serai_at := X * (SbHomes.SERAI + SbHuman.PAGE + Vector3(0.0, 0.03, 0.0))
	lots.append({
		"id": "sb.hall.serai", "key": "xa_scrap_serai", "kit": SbHomes.KIT, "v": 0,
		"x": serai_at.x, "y": serai_at.y, "z": serai_at.z, "ry": 0.0,
		"w": 28.0, "d": 26.0, "h": 9.0,
	})
	var lobby_at := X * (SbRefit.LOBBY_HALL + SbRefit.PAGE)
	var plaza_p := _page_pt(Vector2(0.0, 250.0), k, dz)
	T.laid = {
		"census": {"people": 7000},
		"design_k": k,
		"design_z": dz,
		"lots": lots,
		"ways": _ways_in_frame(k, dz),
		"lobby_at": lobby_at,
		"focal_squares": [
			{"id": "plaza", "name": "Arcology Foot Plaza", "cx": plaza_p.x, "cz": plaza_p.y, "r": 20.0},
		],
	}
	var G := Ground.new()
	G.fn = Callable(sb_mount, "land_at")
	G.meta = {"px": px}
	return [T, G]


static func adapt_standalone(k: float = 0.692, foot_y: float = 760.0, px: Array = [1082.0, 1668.0]) -> Array:
	var dz := 26.0 - 31.876 * k
	var lip_y := foot_y + 900.0 * k
	var X := Transform3D(Basis.from_scale(Vector3.ONE * k), Vector3(0.0, lip_y, dz))
	var D := SbHuman.data()
	var kept := SbHuman.choose(D, 1.0 / k)
	var meta_p := "%s/%s.glb.json" % [SbHomes.DIR, SbHomes.KIT]
	var protos: Dictionary = {}
	if FileAccess.file_exists(meta_p):
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_p))
		if doc is Dictionary:
			protos = (doc as Dictionary).get("prototypes", {})
	var lots: Array = []
	for q: Dictionary in SbHuman.lots(D):
		var id := str(q["id"])
		if not kept.has(id):
			continue
		var p: Dictionary = kept[id]
		var ex: Array = SbHomes.EXTRAS.get(id, [])
		var key := str(ex[0]) if not ex.is_empty() else str(q["key"])
		if NO_PLACE.has(key):
			continue
		var o: Vector2 = p["o"]
		var n: Vector2 = p["n"]
		var at := X * Vector3(o.x + SbHuman.PAGE.x, float(q.get("y", 0.0)), o.y + SbHuman.PAGE.z)
		var M: Dictionary = protos.get(key + "#0", {})
		var L := {
			"id": id, "key": key, "kit": SbHomes.KIT, "v": 0,
			"x": at.x, "y": foot_y + float(q.get("y", 0.0)) * k + SbHomes.OVER, "z": at.z,
			"ry": float(ex[1]) if not ex.is_empty() else atan2(n.x, n.y),
			"w": float(M.get("w", q.get("w", 11.0))),
			"d": float(M.get("d", q.get("d", 11.0))),
			"h": float(M.get("h", 6.0)),
		}
		if M.has("lighting") and (M["lighting"] as Dictionary).has("bounds"):
			L["bounds"] = (M["lighting"] as Dictionary)["bounds"]
		lots.append(L)
	var serai_at := X * (SbHomes.SERAI + SbHuman.PAGE + Vector3(0.0, 0.03, 0.0))
	lots.append({
		"id": "sb.hall.serai", "key": "xa_scrap_serai", "kit": SbHomes.KIT, "v": 0,
		"x": serai_at.x, "y": foot_y + 0.03, "z": serai_at.z, "ry": 0.0,
		"w": 28.0, "d": 26.0, "h": 9.0,
	})
	var lobby_at := X * (SbRefit.LOBBY_HALL + SbRefit.PAGE)
	lobby_at.y = foot_y + 0.2
	var plaza_p := _page_pt(Vector2(0.0, 250.0), k, dz)
	var T := Town.new()
	T.laid = {
		"census": {"people": 7000},
		"design_k": k,
		"design_z": dz,
		"lots": lots,
		"ways": _ways_in_frame(k, dz),
		"lobby_at": lobby_at,
		"focal_squares": [
			{"id": "plaza", "name": "Arcology Foot Plaza", "cx": plaza_p.x, "cz": plaza_p.y, "r": 20.0},
		],
	}
	var G := Ground.new()
	G.fn = func(_x: float, _z: float) -> float: return foot_y
	G.meta = {"px": px}
	return [T, G]


func _init() -> void:
	census = 7000
	max_embodied_people = 760
	opening_treasury = 42000.0


func get_settlement_slug() -> String:
	return "strongbow"

func get_city_title() -> String:
	return "Strongbow"

func get_default_polity() -> String:
	return SbWorks.POLITY

func get_names_map() -> Dictionary:
	return SbWorks.NAMES

func get_goods() -> Array:
	return SbWorks.GOODS

func get_food() -> Array:
	return SbWorks.FOOD

func get_diet() -> Dictionary:
	return {"bread": 0.28, "grain": 0.16, "salted-fish": 0.10, "fruit": 0.10}

func get_meal_kg() -> float:
	return SbWorks.MEAL

func get_price() -> Dictionary:
	return SbWorks.PRICE

func get_kg_m3() -> Dictionary:
	return SbWorks.KG_M3

func get_spoil() -> Dictionary:
	return SbWorks.SPOIL

func get_govern() -> Dictionary:
	return SbWorks.GOVERN

func get_govern_policy() -> Dictionary:
	return SbWorks.GOVERN_POLICY

func get_tiers() -> Array:
	return ["salvager_xanadui", "assayer_strongwall", "town", "guild", "rich", "askari", "twohorns_factor", "serai_keeper"]

func get_pack_fauna() -> String:
	return "strongbow_basalt_mule"

func get_pack_tack(beast_idx: int) -> Array:
	return ["Slot_Tack_LavaTubePack"] if beast_idx % 2 == 0 else ["Slot_Tack_TwoHornsSupply"]

func get_pack_kg() -> float:
	return 220.0

func get_caravan_buys() -> Array:
	return ["tools", "iron", "scrap", "casks", "furniture", "dyed-cloth", "bread"]

func get_suppliers() -> Array:
	return SUPPLIERS

func get_harbour_depot_keys() -> Array:
	return []

func get_depot_keys() -> Array:
	return ["xa_scrap_bazaar", "xa_scrap_store", "xa_scrap_serai", "xa_scrap_granary", "xa_scrap_guild_hall"]

func get_store_seed() -> Dictionary:
	return {"grain": 240.0, "salt": 32.0, "tea": 18.0, "charcoal": 75.0, "fuelwood": 95.0}

func get_raw_seed() -> Dictionary:
	return {
		"scrap": 65.0, "iron": 55.0, "timber": 36.0, "ship-timber": 48.0,
		"cloth": 38.0, "dye-tropical": 5.0, "flour": 80.0, "gold": 1.2,
	}


func _build_extra_nav() -> void:
	if laid.get("lobby_at") is Vector3:
		_lobby_at = laid["lobby_at"] as Vector3
	var k := float(laid.get("design_k", 0.692))
	var dz := float(laid.get("design_z", 26.0 - 31.876 * k))
	# Link the Arcology Grand Lobby rotunda, Devisers' Seal Window, North Governor/Captains wing,
	# South Salvagers' Saw-Yard, Terminus Serai vault, Two Horns Muster Court, and Foot Plaza to the ring streets
	var lb2 := Vector2(_lobby_at.x, _lobby_at.z)
	var dev2 := _page_pt(Vector2(-24.0, 127.872 - SbHuman.PAGE.z), k, dz)
	var gov2 := _page_pt(Vector2(-48.0, 146.0 - SbHuman.PAGE.z), k, dz)
	var slv2 := _page_pt(Vector2(48.0, 146.0 - SbHuman.PAGE.z), k, dz)
	var th2 := _page_pt(Vector2(-24.0, 272.0), k, dz)
	var sqs: Array = laid.get("focal_squares", [])
	var pz := Vector2(0.0, 176.0)
	if not sqs.is_empty():
		pz = Vector2(float((sqs[0] as Dictionary)["cx"]), float((sqs[0] as Dictionary)["cz"]))
	_add_nav_polyline([gov2, dev2, Vector2(0.0, lb2.y), lb2, slv2], 12.0)
	_add_nav_polyline([Vector2(0.0, lb2.y), pz, th2, Vector2(pz.x, pz.y + 85.0)], 14.0)
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if str(L.get("id", "")) == "sb.hall.serai":
			var sp := Vector2(float(L["x"]), float(L["z"]))
			_add_nav_polyline([sp, Vector2(sp.x, pz.y), pz], 14.0)
			break


func _register_extra_places() -> void:
	if laid.get("lobby_at") is Vector3:
		_lobby_at = laid["lobby_at"] as Vector3
	var k := float(laid.get("design_k", 0.692))
	var dz := float(laid.get("design_z", 26.0 - 31.876 * k))
	var lc := Vector2(_lobby_at.x, _lobby_at.z)
	var spots: Array = []
	for k_i in range(10):
		spots.append(lc + Vector2(-9.5 - float(k_i / 5) * 1.3, (float(k_i % 5) - 2.0) * 1.6))
	_open_place("sb.hall.lobby", "court", lc + Vector2(-9.2, 0.0), spots, ["WORK", "SOCIALIZE", "RELAX"], 5,
		"Arcology Grand Lobby Bazaar & King's Rope Toll", true)

	# Rare Devisers' Seal Window & Licence Counter (connected to the T3 Devisers' Guildhouse above, HANDOFF-STRONGBOW-INTERIOR §7)
	var dc := _page_pt(Vector2(-24.0, 127.872 - SbHuman.PAGE.z), k, dz)
	var d_spots: Array = []
	for k_d in range(8):
		d_spots.append(dc + Vector2((float(k_d % 4) - 1.5) * 1.5, 1.8 + float(k_d / 4) * 1.4))
	_open_place("sb.hall.devisers_window", "court", dc + Vector2(0.0, 2.2), d_spots, ["WORK", "SOCIALIZE"], 4,
		"Rare Devisers' Seal Window & Delve Licence Counter", true)

	# North Block Governor's Wing & Table of Five Captains (four captains on post for a table laid for five, §6 & §10)
	var gc := _page_pt(Vector2(-48.0, 146.0 - SbHuman.PAGE.z), k, dz)
	var g_spots: Array = []
	for k_g in range(8):
		g_spots.append(gc + Vector2((float(k_g % 4) - 1.5) * 1.5, 1.8 + float(k_g / 4) * 1.4))
	_open_place("sb.foot.governor", "court", gc + Vector2(0.0, 2.2), g_spots, ["WORK", "SOCIALIZE"], 4,
		"North Block Governor's Wing & Table of Five Captains", true)

	# South Block Salvagers' Hull-Sawing Concourse (§6)
	var sc := _page_pt(Vector2(48.0, 146.0 - SbHuman.PAGE.z), k, dz)
	var s_spots: Array = []
	for k_s in range(8):
		s_spots.append(sc + Vector2((float(k_s % 4) - 1.5) * 1.6, 1.8 + float(k_s / 4) * 1.5))
	_open_place("sb.foot.salvagers", "court", sc + Vector2(0.0, 2.2), s_spots, ["WORK", "SOCIALIZE"], 4,
		"South Block Salvagers' Hull-Sawing Yard", true)

	# Brotherhood of the Two Horns Gate Muster Court (§10 & §18.11)
	var tc := _page_pt(Vector2(-24.0, 272.0), k, dz)
	var t_spots: Array = []
	for k_t in range(10):
		t_spots.append(tc + Vector2((float(k_t % 5) - 2.0) * 2.2, (float(k_t / 5) - 0.5) * 2.4))
	_open_place("sb.plaza.twohorns", "guard", tc, t_spots, ["WORK", "SOCIALIZE"], 4,
		"Two Horns Gate Muster Court", false)


func _extra_furnish_records() -> Array:
	var a := _lobby_at
	var k := float(laid.get("design_k", 0.692))
	var dz := float(laid.get("design_z", 26.0 - 31.876 * k))
	var dc := _page_pt(Vector2(-24.0, 127.872 - SbHuman.PAGE.z), k, dz)
	var gc := _page_pt(Vector2(-48.0, 146.0 - SbHuman.PAGE.z), k, dz)
	return [
		{"place": "sb.hall.lobby", "room": "sb.hall.lobby", "key": "xanadu_court_council_table", "x": a.x - 4.2, "y": a.y + 0.03, "z": a.z - 2.0, "ry": 0.0},
		{"place": "sb.hall.devisers_window", "room": "sb.hall.devisers_window", "key": "xanadu_court_council_table", "x": dc.x, "y": a.y + 0.03, "z": dc.y, "ry": 0.0},
		{"place": "sb.foot.governor", "room": "sb.foot.governor", "key": "xanadu_court_council_table", "x": gc.x, "y": a.y + 0.03, "z": gc.y, "ry": 0.0},
	]


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var k := base_key(str(L.get("key", "")))
	match k:
		"xa_scrap_guild_salvage", "xa_scrap_hull":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["scrap", "iron"], "lines": SbWorks.LINES["salvage_breakers"]}
		"xa_scrap_guild_hall":
			return {"kind": "works", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 19],
				"shop": ["tools", "casks", "furniture"], "lines": SbWorks.LINES["guild_foundry"]}
		"xa_scrap_farm":
			return {"kind": "works", "acts": ["SLEEP", "EAT", "BUY", "WORK"], "hours": [0, 24], "outdoor": true,
				"shop": ["grain"], "lines": SbWorks.LINES["ring_farm"]}
		"xa_scrap_bazaar":
			var h := absi(id.hash()) % 3
			if h == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
					"shop": ["bread", "flour"], "lines": SbWorks.LINES["ring_bakery"]}
			elif h == 1:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18],
					"shop": ["tools", "casks", "furniture", "dyed-cloth"], "lines": SbWorks.LINES["guild_foundry"]}
			return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 21], "posts": 3,
				"shop": ["bread", "grain", "salted-fish", "fruit", "tea", "tools", "casks", "furniture", "dyed-cloth"]}
		"xa_scrap_glint":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18],
					"shop": ["dyed-cloth"], "lines": SbWorks.LINES["ring_weaver"]}
			return {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [7, 23], "posts": 2,
				"shop": ["tea", "bread", "fruit"]}
		"xa_scrap_store", "xa_scrap_granary":
			return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [6, 20], "posts": 4, "store": true,
				"shop": ["grain", "bread", "scrap", "iron", "tools", "casks"],
				"keep": {"scrap": 45.0, "iron": 40.0, "ship-timber": 35.0, "grain": 180.0}}
		"xa_scrap_serai":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24], "posts": 5,
				"store": true, "shop": ["bread", "grain", "salted-fish", "tea", "tools", "casks"]}
		"xa_scrap_bath":
			return {"kind": "bath", "acts": ["RELAX", "DRINK", "WORK"], "hours": [6, 22], "posts": 3}
		"xa_scrap_shrine", "xa_scrap_pavilion":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 3}
		"xa_scrap_gate", "xa_scrap_tower":
			return GUARD
	if GREAT.has(k):
		return GREAT_HOUSE
	return HOUSE


func _tier_for_place(p: Dictionary, i: int) -> String:
	var pid := str(p.get("id", ""))
	if pid == "sb.hall.devisers_window":
		return "assayer_strongwall" if i % 2 == 0 else "guild"
	if pid == "sb.foot.governor":
		return "askari" if i % 2 == 0 else "rich"
	if pid == "sb.foot.salvagers":
		return "salvager_xanadui"
	if pid == "sb.plaza.twohorns":
		return "twohorns_factor" if i % 2 == 0 else "askari"
	var k := str(p.get("key", ""))
	if k in ["xa_scrap_guild_salvage", "xa_scrap_hull"]:
		return "salvager_xanadui"
	if k in ["xa_scrap_gate", "xa_scrap_tower"]:
		return "askari" if i % 2 == 0 else "assayer_strongwall"
	if k == "xa_scrap_serai":
		return "serai_keeper" if i % 2 == 0 else "twohorns_factor"
	if GREAT.has(k):
		return "rich" if i % 2 == 0 else "assayer_strongwall"
	var pool := ["salvager_xanadui", "town", "town", "guild", "assayer_strongwall", "askari", "twohorns_factor"]
	return pool[i % pool.size()]
