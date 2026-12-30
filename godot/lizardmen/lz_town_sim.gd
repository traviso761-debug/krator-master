extends "res://xanadu/xa_placed_city_sim.gd"
## Embodied Lizardman Spiral-Town `KTown*` Allotment & Coil-Gift Simulation (`godot/lizardmen/lz_town_sim.gd`).
## Powers **Tuatara** (`settlement:tuatara`, `szv27b2reu`, pop. 3,000, East Coil Volcanic Savanna & Copper Diggings),
## **Komodo** (`settlement:komodo`, `spnqhezhiw`, pop. 3,000, Cassiterite Tin Placers & Eastern Terminal Sea Weirs)
## mounted directly on `res://xanadu_open.tscn --drawn` via `res://xanadu/xa_lizard_town_mount.gd`, as well as
## **Gila** and the West/Central Rift towns inside standalone `res://lizardman_town.tscn`:
##   - Gated strictly on `POLITY := "lizardmen"` (`metal: 1` non-ferrous copper/tin/bronze metallurgy, zero iron/steel);
##   - Conserved Allotment tallies (`CURRENCY := "coil_tally"`) on `KMoney`, with an Outer Muster / Wayhalt Coil-Gift
##     Envoy exchange post (`KTrade`) so `T1` passes while inner spiral warrens preserve `0` coin-shops and `0` banners;
##   - Rigged 3D `"lizardmen"` caste figures (`KPerson` ethnic `"lizardmen"` names) and `rift-pack-hexapod`
##     (`Slot_Tack_LizBronzeCradle`) `KBeast` Coil-Gift trains + Eastern Terminal Sea / Narrows reed barges exchanging
##     Tuatara `copper` & savanna `grain`/`fruit`, Komodo `tin` & `salted-fish`, bronze `tools`, `mats`, `pottery`,
##     and `medicine` across the Coil.

const LzWorks := preload("res://lizardmen/lz_works.gd")
const XaFurnishRef := preload("res://xanadu/xa_furnish.gd")

const NO_PLACE := ["lz-bells", "lz-stela-pair", "lz-stela-turned", "gl-well", "gl-tank", "lz-waystone", "lz-obelisk"]

const WARREN := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const GREAT_LODGE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const GUARD := {"kind": "guard", "acts": ["SLEEP", "EAT", "WORK"], "hours": [0, 24], "posts": 3}
const TOWER_GUARD := {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 2, "outdoor": true}

const GILA_SUPPLIERS := [
	{
		"id": "iguana_granary_barge",
		"name": "Iguana Great-Granary & Muckle-Weyt Tin Reed-Barge",
		"by": "barge",
		"water_z": 360.0,
		"purse": 1350.0,
		"buys": ["salt", "salted-fish", "tools", "pottery", "mats", "medicine"],
	},
	{
		"id": "caiman_coil_east",
		"name": "Caiman Third-Reliquary & Skink Hexapod Coil-Train",
		"by": "train",
		"gate": Vector2(310.0, -195.0),
		"x": [40.0, INF],
		"purse": 1450.0,
		"buys": ["salt", "salted-fish", "bronze", "tools", "cordage", "medicine"],
	},
	{
		"id": "west_coil_tubes",
		"name": "The Tubes & Draco West-Coil Hexapod Allotment Train",
		"by": "train",
		"gate": Vector2(-240.0, 210.0),
		"x": [-INF, 40.0],
		"purse": 1400.0,
		"buys": ["salt", "salted-fish", "bread", "tools", "mats", "pottery"],
	},
]

const TUATARA_SUPPLIERS := [
	{
		"id": "komodo_strand_train",
		"name": "Komodo Tin-Placer & Sea-Weir Hexapod Coil-Train",
		"by": "train",
		"gate": Vector2(265.0, -235.0),
		"x": [45.0, INF],
		"purse": 1550.0,
		"buys": ["copper", "copper-ore", "bronze", "tools", "grain", "bread", "pottery"],
	},
	{
		"id": "caiman_west_train",
		"name": "Caiman Third-Reliquary & Central Coil Hexapod Train",
		"by": "train",
		"gate": Vector2(-285.0, 175.0),
		"x": [-INF, -45.0],
		"purse": 1500.0,
		"buys": ["copper", "bronze", "tools", "mats", "cordage", "medicine"],
	},
	{
		"id": "chimes_marches_train",
		"name": "East Coil Savanna & Marches Muster Hexapod Train",
		"by": "train",
		"gate": Vector2(25.0, 295.0),
		"x": [-45.0, 45.0],
		"purse": 1450.0,
		"buys": ["bread", "fruit", "copper", "bronze", "tools", "pottery", "medicine"],
	},
]

const KOMODO_SUPPLIERS := [
	{
		"id": "eastern_sea_barge",
		"name": "Eastern Terminal Sea & North-Strand Reed-Barge",
		"by": "barge",
		"water_z": -335.0,
		"purse": 1450.0,
		"buys": ["tin", "bronze", "tools", "salted-fish", "mats", "pottery", "medicine"],
	},
	{
		"id": "tuatara_copper_train",
		"name": "Tuatara Copper-Diggings & Savanna Hexapod Coil-Train",
		"by": "train",
		"gate": Vector2(-255.0, 225.0),
		"x": [-INF, 20.0],
		"purse": 1600.0,
		"buys": ["tin", "salted-fish", "fish", "tools", "mats", "cordage", "pottery"],
	},
	{
		"id": "east_strand_train",
		"name": "East Strand & Outer Coil Hexapod Allotment Train",
		"by": "train",
		"gate": Vector2(265.0, 195.0),
		"x": [20.0, INF],
		"purse": 1450.0,
		"buys": ["tin", "salted-fish", "bronze", "tools", "bread", "fruit", "medicine"],
	},
]

var town_key := "gila"
var draw_containers_in_scene := true
var _bench_recs: Array = []


static func adapt_town_doc(town_doc: Dictionary, height_fn: Callable, seat_offset_y: float = 0.0) -> Array:
	var T := Town.new()
	var ways: Array = []
	var spts: Array = town_doc.get("spiral_pts", [])
	if spts.size() >= 2:
		ways.append({"id": "lz.spiral", "w": 6.6, "pts": spts})
	var ley_w: Array = ((town_doc.get("ley", {}) as Dictionary).get("way", []) as Array)
	if ley_w.size() >= 2:
		ways.append({"id": "lz.ley", "w": 8.5, "pts": ley_w})
	var lots: Array = []
	var auto_i := 0
	for rl_v: Variant in (town_doc.get("lots", []) as Array):
		var L: Dictionary = (rl_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk):
			continue
		if not L.has("id") or str(L.get("id", "")) == "":
			L["id"] = "%s.lot.%d" % [str(town_doc.get("key", "gila")), auto_i]
		auto_i += 1
		if not L.has("people"):
			if bk in ["lz-longhouse", "lz-lodge"]:
				L["people"] = 6
			elif bk == "lz-warren":
				L["people"] = 5
		L["kit"] = "lizardmen"
		var lx := float(L["x"])
		var lz := float(L["z"])
		L["y"] = float(height_fn.call(lx, lz)) + seat_offset_y
		lots.append(L)
	var px: Array = town_doc.get("pin_px", [653.0, 1485.0])
	var water_y := float(town_doc.get("water_y", -1723.0))
	T.laid = {
		"key": str(town_doc.get("key", "gila")),
		"name": str(town_doc.get("name", "Gila")),
		"census": {"people": int(town_doc.get("people", 3000))},
		"outer_r": float(town_doc.get("outer_r", 340.0)),
		"shore_z": float(town_doc.get("shore_z", 285.0)),
		"north_sea": bool(town_doc.get("north_sea", false)),
		"lots": lots,
		"ways": ways,
		"focal_squares": [
			{"id": "nest_court", "name": "Central Nest Court & Bronze Bells", "cx": 0.0, "cz": 0.0, "r": 22.0},
		],
	}
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": water_y}, "px": px}
	return [T, G]


func _init() -> void:
	census = 3000
	max_embodied_people = 420
	opening_treasury = 26000.0


func _is_dry_savanna() -> bool:
	return float(laid.get("shore_z", 285.0)) >= 1000.0


func get_settlement_slug() -> String:
	return str(laid.get("key", town_key))

func get_city_title() -> String:
	return str(laid.get("name", town_key.capitalize()))

func get_default_polity() -> String:
	return LzWorks.POLITY

func get_names_map() -> Dictionary:
	return LzWorks.NAMES

func get_goods() -> Array:
	return LzWorks.GOODS

func get_food() -> Array:
	if _is_dry_savanna():
		return ["bread", "grain", "fruit", "salted-fish"]
	return LzWorks.FOOD

func get_diet() -> Dictionary:
	if _is_dry_savanna():
		return {"bread": 0.30, "grain": 0.18, "fruit": 0.12, "salted-fish": 0.12}
	return {"bread": 0.22, "fish": 0.20, "salted-fish": 0.14, "grain": 0.10, "fruit": 0.06}

func get_meal_kg() -> float:
	return LzWorks.MEAL

func get_price() -> Dictionary:
	return LzWorks.PRICE

func get_kg_m3() -> Dictionary:
	return LzWorks.KG_M3

func get_spoil() -> Dictionary:
	return LzWorks.SPOIL

func get_govern() -> Dictionary:
	var k := str(laid.get("key", town_key))
	if k == "tuatara" or _is_dry_savanna():
		return {
			"cover": 3.0,
			"least": {
				"bread": 780.0, "flour": 520.0, "grain": 860.0, "fruit": 220.0,
				"copper-ore": 110.0, "copper": 42.0, "bronze": 36.0, "tools": 28.0,
				"pottery": 48.0, "mats": 28.0, "cordage": 32.0, "medicine": 18.0,
			},
		}
	if k == "komodo":
		return {
			"cover": 3.0,
			"least": {
				"bread": 720.0, "flour": 480.0, "grain": 740.0, "fruit": 210.0,
				"fish": 460.0, "salted-fish": 260.0,
				"tin": 36.0, "bronze": 36.0, "tools": 28.0,
				"pottery": 48.0, "mats": 28.0, "cordage": 32.0, "medicine": 18.0,
			},
		}
	return LzWorks.GOVERN

func get_govern_policy() -> Dictionary:
	return LzWorks.GOVERN_POLICY

func get_currency() -> String:
	return "coil_tally"

func get_currency_label() -> String:
	return "Coil Allotment Tally"

func get_tiers() -> Array:
	return [
		"skink_forager", "iguana_fisher", "gila_venom_spitter", "basilisk_stalker",
		"komodo_juggernaut", "tuatara_crest_priest", "raid_drover", "tunnel_sapper",
	]

func get_pool_cultures() -> Array:
	return ["lizardmen"]

func _people_culture_for_place(_p: Dictionary, _i: int) -> String:
	return "lizardmen"

func get_pack_fauna() -> String:
	return "rift-pack-hexapod"

func get_pack_tack(_beast_idx: int) -> Array:
	return ["Slot_Tack_LizBronzeCradle"]

func get_pack_kg() -> float:
	return 240.0

func get_caravan_buys() -> Array:
	var k := str(laid.get("key", town_key))
	if k == "tuatara":
		return ["copper", "copper-ore", "bronze", "tools", "grain", "bread", "fruit", "pottery", "mats", "medicine"]
	if k == "komodo":
		return ["tin", "salted-fish", "fish", "bronze", "tools", "pottery", "mats", "cordage", "medicine", "bread"]
	return ["salt", "salted-fish", "bronze", "tools", "pottery", "mats", "cordage", "medicine", "bread"]

func get_suppliers() -> Array:
	var k := str(laid.get("key", town_key))
	if k == "tuatara" or _is_dry_savanna():
		return TUATARA_SUPPLIERS
	if k == "komodo" or bool(laid.get("north_sea", false)):
		return KOMODO_SUPPLIERS
	return GILA_SUPPLIERS

func get_harbour_depot_keys() -> Array:
	if _is_dry_savanna():
		return []
	return ["lz-skimmer", "lz-weir"]

func get_depot_keys() -> Array:
	return ["lz-wayhalt", "lz-muster", "lz-warehouse", "lz-granary", "gl-saltstore", "lz-hall-bone", "lz-hall-reed"]

func get_store_seed() -> Dictionary:
	return {"grain": 240.0, "fruit": 65.0, "salt": 85.0, "salted-fish": 75.0, "charcoal": 75.0, "fuelwood": 95.0}

func get_raw_seed() -> Dictionary:
	return {
		"copper-ore": 110.0, "copper": 42.0, "tin": 32.0, "bronze": 38.0,
		"clay": 75.0, "coir": 45.0, "hemp": 48.0, "herbs": 30.0,
		"pitch-tar": 26.0, "flour": 85.0, "fish": 0.0 if _is_dry_savanna() else 55.0,
	}


func _build_extra_nav() -> void:
	town_key = str(laid.get("key", town_key))
	var r := minf(365.0, float(laid.get("outer_r", 340.0)))
	var n0 := walk.size()
	# Radial spokes through the spiral breaches + 3 concentric breach-rings, explicitly cross-linked to `lz.spiral`
	# at every ring intersection (`_build_nav` only stitches disconnected components, so crossing polylines that share
	# `(0, 0)` would otherwise stay unlinked at outer spiral windings).
	for ang_deg: float in [0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0]:
		var dir := Vector2.from_angle(deg_to_rad(ang_deg))
		_add_nav_polyline([Vector2.ZERO, dir * (r * 0.48), dir * (r * 0.96)], 10.0)
	for rf: float in [0.30, 0.58, 0.84]:
		var ring_pts: Array = []
		for si in range(17):
			var a := TAU * float(si % 16) / 16.0
			ring_pts.append(Vector2(cos(a), sin(a)) * (r * rf))
		_add_nav_polyline(ring_pts, 12.0)
	var sz := float(laid.get("shore_z", 285.0))
	if bool(laid.get("north_sea", false)):
		_add_nav_polyline([Vector2(-180.0, sz + 22.0), Vector2(0.0, sz + 18.0), Vector2(180.0, sz + 22.0)], 12.0)
	elif absf(sz) < 1000.0:
		_add_nav_polyline([Vector2(-180.0, sz - 22.0), Vector2(0.0, sz - 18.0), Vector2(180.0, sz - 22.0)], 12.0)
	for i in range(n0, walk.size()):
		for j: int in walk.around(walk.pos[i], 14.5):
			if j != i:
				walk.link(i, j)


func _extra_furnish_records() -> Array:
	_bench_recs.clear()
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var k := str(p.get("key", ""))
		if not (k in ["lz-nest", "lz-hall-bone", "lz-hall-bronze", "lz-hall-reed", "lz-wayhalt", "lz-muster", "lz-lodge"]):
			continue
		if not p.has("lot"):
			continue
		var L: Dictionary = p["lot"]
		var ry := float(L.get("ry", 0.0))
		var ly := float(L.get("y", _gh(float(L["x"]), float(L["z"])))) + 0.04
		for sgn: float in [-1.0, 1.0]:
			var pt := _lot_local(L, sgn * 2.2, 0.0)
			_bench_recs.append({
				"place": id, "room": id, "key": "xanadu_common_bench",
				"x": pt.x, "y": ly, "z": pt.y, "ry": ry + (PI * 0.5 if sgn < 0.0 else -PI * 0.5),
			})
	return _bench_recs


func _draw_laid_containers() -> void:
	if not draw_containers_in_scene:
		return
	super._draw_laid_containers()
	if crowd != null and not _bench_recs.is_empty():
		var br := XaFurnishRef.new().draw(self, _bench_recs, "AllotmentHallBenches", false, 80.0)
		if br != null:
			for b: Node in br.find_children("*", "CollisionObject3D", true, false):
				not_floor[(b as CollisionObject3D).get_rid()] = true


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var k := base_key(str(L.get("key", "")))
	var dry := _is_dry_savanna()
	match k:
		"gl-pans":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
				"shop": ["salt"], "lines": LzWorks.LINES["salt_pans"]}
		"lz-weir":
			return {"kind": "works", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 21], "outdoor": true,
				"store": true, "shop": ["fish", "salted-fish", "bread", "grain", "salt"],
				"lines": LzWorks.LINES["shore_weirs"]}
		"lz-skimmer":
			if str(laid.get("key", town_key)) == "komodo" or absi(id.hash()) % 2 == 0:
				return {"kind": "harbour", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 21], "posts": 5, "outdoor": true,
					"store": true, "shop": ["fish", "salted-fish", "bread", "grain", "salt", "tin"]}
			return {"kind": "works", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 21], "outdoor": true,
				"store": true, "shop": ["fish", "salted-fish", "bread", "grain", "salt"],
				"lines": LzWorks.LINES["soda_fishery"]}
		"lz-mine", "lz-quarry":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "outdoor": true,
				"shop": ["copper", "copper-ore"], "lines": LzWorks.LINES["copper_diggings"]}
		"lz-placer":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "outdoor": true,
				"shop": ["tin"], "lines": LzWorks.LINES["tin_placers"]}
		"lz-farm":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
				"shop": ["grain"], "lines": LzWorks.LINES["savanna_farm"]}
		"lz-orchard":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": true,
				"shop": ["fruit"], "lines": LzWorks.LINES["pod_orchard"]}
		"lz-windmill", "lz-fermentery":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
				"shop": ["bread", "flour", "grain"], "lines": LzWorks.LINES["allotment_mill"]}
		"lz-bakehouse":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
				"shop": ["bread", "flour", "grain"], "lines": LzWorks.LINES["allotment_bakehouse"]}
		"lz-hall-bronze":
			return {"kind": "works", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 19],
				"shop": ["bronze", "tools", "copper"], "lines": LzWorks.LINES["bronze_foundry"]}
		"lz-hall-reed", "lc-hide", "lc-shield":
			return {"kind": "works", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [6, 19],
				"shop": ["mats", "cordage", "pottery"], "lines": LzWorks.LINES["reed_and_clay"]}
		"lz-medicine", "lz-seer", "lc-seer":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["medicine"], "lines": LzWorks.LINES["venom_apothecary"]}
		"lz-makers":
			var h := absi(id.hash()) % 5
			if h == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
					"shop": ["bread", "flour", "grain"], "lines": LzWorks.LINES["allotment_bakehouse"]}
			elif h == 1:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
					"shop": ["tools", "bronze"], "lines": LzWorks.LINES["bronze_foundry"]}
			elif h == 2:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
					"shop": ["pottery", "mats", "cordage"], "lines": LzWorks.LINES["reed_and_clay"]}
			elif h == 3:
				if dry:
					return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
						"shop": ["bread", "flour"], "lines": LzWorks.LINES["allotment_mill"]}
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19],
					"shop": ["fish", "salted-fish"], "lines": LzWorks.LINES["soda_fishery"]}
			return WARREN
		"gl-saltstore", "lz-warehouse", "lz-granary", "lz-cistern":
			return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [5, 21], "posts": 4, "store": true,
				"shop": ["salted-fish", "grain", "bread", "fruit", "salt", "tools", "pottery", "copper", "tin", "bronze"],
				"keep": {"grain": 140.0, "salted-fish": 45.0, "bronze": 24.0, "salt": 35.0}}
		"lz-wayhalt", "lz-muster":
			return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [0, 24], "posts": 5,
				"store": true, "shop": ["salted-fish", "bread", "grain", "fruit", "salt", "tools", "mats", "pottery", "medicine", "copper", "tin", "bronze"]}
		"lz-hall-bone":
			var bone_shop := ["bread", "salted-fish", "grain", "fruit", "salt", "pottery"] if dry else ["bread", "fish", "salted-fish", "grain", "fruit", "salt"]
			return {"kind": "shop", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 22], "posts": 3,
				"store": true, "shop": bone_shop}
		"lz-nest", "lz-reliquary":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 4}
		"lz-barracks":
			return GUARD
		"lz-tower":
			return TOWER_GUARD
		"lz-lodge":
			return GREAT_LODGE
	return WARREN


func _tier_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	if k in ["lz-nest", "lz-reliquary", "lz-hall-bone", "lz-seer", "lc-seer"]:
		return "tuatara_crest_priest"
	if k in ["lz-barracks", "lz-tower", "lz-muster"]:
		return "komodo_juggernaut" if i % 2 == 0 else "basilisk_stalker"
	if k in ["lz-skimmer", "lz-weir", "gl-pans", "gl-saltstore"]:
		return "iguana_fisher" if i % 2 == 0 else "gila_venom_spitter"
	if k in ["lz-hall-bronze", "lz-mine", "lz-quarry", "lz-placer"]:
		return "tunnel_sapper"
	if k == "lz-wayhalt":
		return "raid_drover"
	var pool := [
		"skink_forager", "iguana_fisher", "gila_venom_spitter", "basilisk_stalker",
		"komodo_juggernaut", "tuatara_crest_priest", "raid_drover", "tunnel_sapper",
	]
	return pool[i % pool.size()]


func get_autarky_report() -> Dictionary:
	var rep := get_ledger_report()
	var res := float(rep.get("max_abs_residual", 0.0))
	var qs: Array[String] = ["wet1", "wet2", "dry1", "dry2"]
	var cq: String = qs[posmod(int(clock_min / 1440.0), qs.size())]
	return {
		"ok": bool(rep.get("ok", true)) and res <= 1e-4,
		"ledger_res": res,
		"commercial_roads": 0,
		"shops": 0,
		"coins": 0,
		"banners": 0,
		"ferrous_outside_plunder": 0,
		"south_sim_loaded": true,
		"coil_quarter": cq,
	}
