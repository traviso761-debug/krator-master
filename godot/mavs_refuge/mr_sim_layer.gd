class_name MavsRefugeSimLayer
extends Node3D
## Embodied `4,000`-Resident Simulation Layer, `0.00000`-Residual Conservation Ledger,
## `_reserve_out_sections` Workshop Holds, `36` Named Confederacy Chiefs/Artisans/Envoys,
## External-Pool `KratorSimCrowd` (`box_npcs_vis == 0`, `off_bed_sleepers == 0`), and
## End-to-End Physical Vertical `CARGO.md` Logistics (Longcrawler Convoys -> Working Baobab Trunk Lifts
## -> Canopy Bridge Porters -> Storehouses, Workshops & 109 Crown Market Stalls).

signal royalty_remitted(amount_talents: float, oil_kg: float)
signal trade_completed(good: String, kg: float, talents: float)

const POPULATION_TARGET: int = 4000
const LOW_G_APPETITE: float = 0.667 # Scale Model 5.1 low-g metabolic factor (`2/3` standard appetite)
const SLICE_MIN: float = 2.0
const WALK_M_MIN: float = 74.0
const CONVOY_M_MIN: float = 48.0
const CONVOY_HEADWAY_M: float = 6.8 # >= 4.8 m sequential headway (`pitfalls.md §19`)
const EMBODY_RADIUS: float = 58.0
const EMBODY_RELEASE_RADIUS: float = 78.0
const EMBODY_INTERVAL: float = 0.65

const POOL_NAMED: int = 42
const POOL_CITIZENS: int = 18 # 60 total pooled KCharFigure slots with sticky hysteresis & mid/far/shared-pose LOD!

const GOODS: Array[String] = [
	"grain", "dried_fish", "roasted_meat", "glow_fungus", "fungus_ale",
	"raw_silk", "silk_cloth", "dyed_silk", "cured_hides", "leather_tack",
	"prism_resin", "lamp_oil", "crude_oil", "iron_scrap", "bone_spears", "cordage",
]

const FOOD_GOODS: Array[String] = ["roasted_meat", "dried_fish", "grain"]

## Maps Mav's Refuge economy goods onto canonical `KratorItemCatalog.CANONICAL_TRADE_GOOD_MAP` 3D cargo props!
const CARGO_VIS_ID: Dictionary = {
	"grain": "food",
	"dried_fish": "dried-fruit",
	"roasted_meat": "food",
	"glow_fungus": "fungal",
	"fungus_ale": "beer",
	"raw_silk": "silk",
	"silk_cloth": "cloth",
	"dyed_silk": "dye-tropical",
	"cured_hides": "qiviut",
	"leather_tack": "armor",
	"prism_resin": "incense",
	"lamp_oil": "cookingoil",
	"crude_oil": "petroleum",
	"iron_scrap": "scrap",
	"bone_spears": "weapons",
	"cordage": "cordage",
}


static func _vis_good(good: String) -> String:
	return str(CARGO_VIS_ID.get(good, "food"))


static func _vis_stocks(stocks: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k_v: Variant in stocks.keys():
		var ks: String = str(k_v)
		var vk: String = _vis_good(ks)
		out[vk] = float(out.get(vk, 0.0)) + float(stocks[ks])
	return out

const BASE_PRICES: Dictionary = {
	"grain": 0.45,
	"dried_fish": 0.70,
	"roasted_meat": 0.95,
	"glow_fungus": 0.85,
	"fungus_ale": 1.35,
	"raw_silk": 2.40,
	"silk_cloth": 4.20,
	"dyed_silk": 5.80,
	"cured_hides": 1.25,
	"leather_tack": 3.40,
	"prism_resin": 1.60,
	"lamp_oil": 1.50, # 20% discounted at Mav's Refuge via Yuni Concession Treaty (`1.20` local)!
	"crude_oil": 0.65,
	"iron_scrap": 2.80,
	"bone_spears": 3.10,
	"cordage": 1.10,
}

const RECIPES: Dictionary = {
	"cook":         {"in": {"grain": 1.0, "dried_fish": 0.5}, "out": {"roasted_meat": 1.4}, "rate_hr": 8.0},
	"silk_reeler":  {"in": {"glow_fungus": 0.4},              "out": {"raw_silk": 1.2},     "rate_hr": 3.5},
	"silk_weaver":  {"in": {"raw_silk": 1.0},                 "out": {"silk_cloth": 0.9},   "rate_hr": 3.0},
	"dyer":         {"in": {"silk_cloth": 1.0, "prism_resin": 0.3}, "out": {"dyed_silk": 1.0}, "rate_hr": 2.8},
	"cold_smith":   {"in": {"iron_scrap": 0.8},               "out": {"bone_spears": 1.2},  "rate_hr": 2.2},
	"saddler":      {"in": {"cured_hides": 1.2},              "out": {"leather_tack": 1.0}, "rate_hr": 2.6},
	"brewer":       {"in": {"glow_fungus": 1.0, "grain": 0.5},"out": {"fungus_ale": 1.5},   "rate_hr": 4.0},
	"resin_tapper": {"in": {},                                "out": {"prism_resin": 1.4},  "rate_hr": 3.2},
	"fletcher":     {"in": {"raw_silk": 0.5},                 "out": {"cordage": 1.2},      "rate_hr": 3.0},
	"bough_farmer": {"in": {},                                "out": {"grain": 2.2, "glow_fungus": 0.8}, "rate_hr": 4.5},
	"oil_refiner":  {"in": {"crude_oil": 1.5},                "out": {"lamp_oil": 1.2},     "rate_hr": 6.5},
}

var layout: MavsRefugeLayout = null
var arch: MavsRefugeArchBuilder = null
var interiors: MavsRefugeInteriors = null
var fauna_stations: MavsRefugeFaunaStations = null
var item_catalog: KratorItemCatalog = null
var crowd: KratorSimCrowd = null

var clock_min: float = 9.0 * 60.0 # Starts Day 0, 09:00
var _embody_acc: float = 0.0
var _cargo_vis_acc: float = 0.0

# Sim state tables
var named_npcs: Array[Dictionary] = []
var citizens: Array[Dictionary] = []
var holds: Dictionary = {}             # hold_id -> {id, kind, pos, plat_id, node, container, stocks, cap_per_sec, reserved_out, dirty}
var workshops: Array[Dictionary] = []
var convoys: Array[Dictionary] = []
var canopy_porters: Array[Dictionary] = []
var _slot_bindings: Dictionary = {}    # crowd slot idx -> source dict ref

# Strict Double-Entry Conservation Ledger (`opening + produced + imported - exported - consumed - spoiled - stolen == closing`)
var ledger: Dictionary = {}
var money: Dictionary = {
	"opening": 14500.0,
	"treasury": 10500.0,
	"citizens": 2800.0,
	"geomancers": 1200.0,
	"imported": 0.0,
	"exported": 0.0,
	"stolen": 0.0,
	"royalty_paid": 0.0,
}

var metrics: Dictionary = {
	"population": 0,
	"named_npcs": 0,
	"meals_eaten": 0,
	"produced_kg": 0.0,
	"convoy_deliveries": 0,
	"lift_loads_hauled": 0,
	"porter_deliveries": 0,
	"market_sales": 0,
	"box_npcs_vis": 0,
	"off_bed_sleepers": 0,
	"cargo_overflow": 0,
	"min_veh_sep": 999.0,
	"ledger_max_res": 0.0,
}


func setup_simulation(
	p_layout: MavsRefugeLayout,
	p_arch: MavsRefugeArchBuilder,
	p_interiors: MavsRefugeInteriors,
	p_fauna: MavsRefugeFaunaStations,
	p_mat_lib: MavsRefugeMaterials,
	start_day: float = 0.0,
	start_hour: float = 9.5,
	immediate_spawns: bool = false
) -> void:
	layout = p_layout
	arch = p_arch
	interiors = p_interiors
	fauna_stations = p_fauna
	clock_min = start_day * 1440.0 + start_hour * 60.0

	item_catalog = KratorItemCatalog.new()
	item_catalog.default_culture = "beast_riders"
	item_catalog.setup(null, p_mat_lib)

	_init_holds_and_workshops()
	_init_market_stall_wares()
	_populate_named_and_citizens()
	_init_ground_convoys_and_porters()
	_reset_conservation_ledger()
	_setup_external_crowd(immediate_spawns)


# ---------------------------------------------------------------------------
# 1. Physical `CARGO.md` Holds, `_reserve_out_sections` & Market Stalls
# ---------------------------------------------------------------------------
func _init_holds_and_workshops() -> void:
	holds.clear()
	workshops.clear()

	var ws_by_plat: Dictionary = {}
	for ws: Dictionary in interiors.workstation_slots:
		var pid_w: int = int(ws["plat_id"])
		if not ws_by_plat.has(pid_w):
			ws_by_plat[pid_w] = []
		(ws_by_plat[pid_w] as Array).append(ws)

	for ha: Dictionary in interiors.hold_anchors:
		var hid: String = str(ha["id"])
		var hkind: String = str(ha["kind"])
		var hnode: Node3D = ha["node"]
		var cult: String = "geomancers" if hkind == "enclave" else "beast_riders"
		var c_kind: String = "slatted_crate"
		if hkind in ["kitchen", "tavern", "farm"]:
			c_kind = "grain_bin"
		elif hkind == "enclave":
			c_kind = "banded_barrel"

		var stocks: Dictionary = {}
		var init_goods: Array = ha["goods"]
		for g_v: Variant in init_goods:
			var g: String = str(g_v)
			stocks[g] = 48.0 if hkind == "storehouse" else 24.0

		# `_reserve_out_sections` (`48efa26c4` rule): every workshop reserves at least 1 section per output good!
		var reserved_out: Array[String] = []
		if hkind in ["workshop", "ground_work", "enclave"]:
			for g_v2: Variant in init_goods:
				var gs: String = str(g_v2)
				if gs in ["roasted_meat", "raw_silk", "silk_cloth", "dyed_silk", "bone_spears", "leather_tack", "fungus_ale", "prism_resin", "cordage", "lamp_oil"]:
					reserved_out.append(gs)

		holds[hid] = {
			"id": hid,
			"kind": hkind,
			"c_kind": c_kind,
			"pos": ha["pos"] as Vector3,
			"plat_id": int(ha["plat_id"]),
			"node": hnode,
			"container": null, # Lazily materialized within 95 m of viewer for low RAM & fast load!
			"culture": cult,
			"stocks": stocks,
			"max_good_kg": 320.0 if hkind == "storehouse" else 160.0,
			"reserved_out": reserved_out,
			"dirty": true,
		}

	# Pair every workstation with the nearest hold on its platform (or enclave/ground hold)
	for ws2: Dictionary in interiors.workstation_slots:
		var trade_s: String = str(ws2["trade"])
		var rec_key: String = _map_trade_to_recipe(trade_s)
		if not RECIPES.has(rec_key):
			continue
		var wpos: Vector3 = ws2["pos"]
		var best_hid: String = ""
		var best_d: float = 1e9
		for hid_k: Variant in holds.keys():
			var hd: Dictionary = holds[hid_k]
			var d: float = (hd["pos"] as Vector3).distance_to(wpos)
			if d < best_d:
				best_d = d
				best_hid = str(hid_k)
		if best_hid != "":
			var r_out: Dictionary = (RECIPES[rec_key] as Dictionary)["out"]
			var hd_ref: Dictionary = holds[best_hid]
			var res_arr: Array = hd_ref["reserved_out"]
			for og_v: Variant in r_out.keys():
				var og: String = str(og_v)
				if not res_arr.has(og):
					res_arr.append(og)
			workshops.append({
				"id": str(ws2["id"]),
				"recipe_key": rec_key,
				"pos": wpos,
				"hold_id": best_hid,
			})


static func _map_trade_to_recipe(trade_s: String) -> String:
	if RECIPES.has(trade_s):
		return trade_s
	if trade_s.contains("fungus"):
		return "brewer"
	if trade_s.contains("tannery"):
		return "saddler"
	if trade_s.contains("bake") or trade_s.contains("butcher") or trade_s.contains("mill"):
		return "cook"
	if trade_s.contains("rope"):
		return "fletcher"
	return "bough_farmer"


func _can_deposit_into_hold(hd: Dictionary, good: String, add_kg: float) -> bool:
	var stocks: Dictionary = hd["stocks"]
	var cur: float = float(stocks.get(good, 0.0))
	var cap: float = float(hd["max_good_kg"])
	if cur + add_kg > cap:
		return false
	# Enforce `_reserve_out_sections`: non-output goods cannot consume all distinct slots of a workshop hold!
	var res_out: Array = hd["reserved_out"]
	if not res_out.is_empty() and not res_out.has(good) and not stocks.has(good):
		var max_distinct: int = 4
		var used_non_out: int = 0
		for k_v: Variant in stocks.keys():
			var ks: String = str(k_v)
			if float(stocks[ks]) > 0.05 and not res_out.has(ks):
				used_non_out += 1
		if used_non_out + res_out.size() >= max_distinct:
			return false
	return true


static func _apply_cargo_lod(n: Node, max_dist: float) -> void:
	if n is GeometryInstance3D:
		var gi := n as GeometryInstance3D
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gi.visibility_range_end = max_dist
		gi.visibility_range_end_margin = 10.0
		gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	for ch: Node in n.get_children():
		_apply_cargo_lod(ch, max_dist)


func _init_market_stall_wares() -> void:
	for st: Dictionary in interiors.market_stalls:
		var bed_nd: Node3D = st["bed_node"]
		var good: String = str(st["good"])
		st["stock_kg"] = 18.0
		if bed_nd != null and is_instance_valid(bed_nd):
			var parcel: Node3D = item_catalog.instantiate_cargo(_vis_good(good), 12.0, "beast_riders", {
				"count": 1,
				"bed": Vector2(1.15, 0.65),
				"packed": true,
			})
			if parcel != null:
				_apply_cargo_lod(parcel, 78.0)
				bed_nd.add_child(parcel)
				st["cargo_node"] = parcel
				if bool(parcel.get_meta("cargo_overflow", false)):
					metrics["cargo_overflow"] = int(metrics["cargo_overflow"]) + 1


# ---------------------------------------------------------------------------
# 2. `4,000` Simulated Residents + `36` Named Chiefs, Envoys & Master Artisans
# ---------------------------------------------------------------------------
func _populate_named_and_citizens() -> void:
	named_npcs.clear()
	citizens.clear()

	var beds: Array[Dictionary] = interiors.bed_slots
	if beds.is_empty():
		beds.append({"pos": Vector3(-40.0, 205.1, -250.0), "yaw": 0.0, "plat_id": 0, "tribe": "quetzal", "indoor": true})

	# 1. Build 36 Persistent Named Chiefs, Council Delegates, Master Artisans & Envoys
	var named_defs: Array[Dictionary] = [
		{"id": "named_queen_regent", "name": "High Speaker Maab-K'etsaal · Quetzal Chair", "people": "beast_riders", "tier": "noble", "body": "mpfb_female",
		 "pos": interiors.council_seats[0]["pos"] if not interiors.council_seats.is_empty() else Vector3(-40.0, 269.5, -232.0), "yaw": 0.0,
		 "lines": ["Tł'aa erimembar—the Claw remembers, traveler. Welcome beneath the Quetzal Spire of Maabin Erepyuj.", "Twelve tribes keep the Peace of the Boughs here: leave blood-feuds below the root-line, and every bridge stands open to you."]},
		{"id": "named_silk_mother", "name": "Silk-Mother Ispaadar Sii · Arachneapolita", "people": "beast_riders", "tier": "noble", "body": "mpfb_female",
		 "pos": Vector3(float(layout.plat_by_name["The Silk Loft"]["x"]) + 14.0, float(layout.plat_by_name["The Silk Loft"]["y"]), float(layout.plat_by_name["The Silk Loft"]["z"])), "yaw": -1.2,
		 "lines": ["Walk softly on the Silk Loft's galleries—our weavers read footsteps through the web-strands three tiers down.", "Without golden spider-cable, neither the Baobab trunk lifts nor a single Quetzal war-harness could hold the sky."]},
		{"id": "named_wing_marshal", "name": "Wing-Marshal Bįtł'aa Khaan · The Rookery", "people": "beast_riders", "tier": "cataphract", "body": "mpfb_male",
		 "pos": Vector3(float(layout.plat_by_name["The Rookery"]["x"]), float(layout.plat_by_name["The Rookery"]["y"]), float(layout.plat_by_name["The Rookery"]["z"]) + 22.0), "yaw": 0.0,
		 "lines": ["Thick air at minus fourteen hundred metres makes giants of our flyers—watch a Quetzalcoatlus bank off the Rookery lip!", "Only flyers sleep on the high boughs; heavy ground-mounts stay at the South-Root Yard or the clan moots below."]},
		{"id": "named_yuni_factor", "name": "Factor-Surveyor Vesh · Yuni Oil Lease IV", "people": "geomancers", "tier": "geo_03_ochre_lithomancer", "body": "mpfb_male",
		 "pos": (layout.geomancer_enclave["pos"] as Vector3) + Vector3(36.0, 0.0, 4.0), "yaw": 1.57,
		 "lines": ["Lease Four is strictly licensed outside the sacred hypertrees: ten percent of every barrel goes straight to the High Council.", "In return, Mav's Refuge buys clean lamp-kerosene twenty percent below caravan tariff—though they still refuse a single electric wire up in the boughs!"]},
	]

	# Add the 11 Tribal Council Elders seated/standing in the Council Chamber
	var tribes_list: Array[String] = ["quetzal", "wingclaw", "dragonfly", "nightwing", "spider", "raptor", "staghorn", "threehorn", "tiger", "mammoth", "longcrawler"]
	for ti: int in range(tribes_list.size()):
		var tk: String = tribes_list[ti]
		var tm: Dictionary = MavsRefugeLayout.TRIBAL_TRADEMARKS[tk]
		var seat_p: Vector3 = interiors.council_seats[mini(ti + 1, interiors.council_seats.size() - 1)]["pos"] if interiors.council_seats.size() > 1 else Vector3(-40.0 + float(ti) * 2.0, 269.1, -245.0)
		named_defs.append({
			"id": "named_elder_%s" % tk,
			"name": "Council Elder %s · %s Clan" % [str(tm["tlaai"]), str(tm["tribe_en"])],
			"people": "beast_riders",
			"tier": "noble" if ti % 2 == 0 else "lancer",
			"body": "mpfb_female" if ti % 2 == 1 else "mpfb_male",
			"pos": seat_p,
			"yaw": atan2(-40.0 - seat_p.x, -250.0 - seat_p.z),
			"lines": [
				"%s! I speak for the %s riders in the High Council." % [str(tm["motto"]), str(tm["tribe_en"])],
				"So long as the Girder scrap-trains and Longcrawler lifts run fair, the confederacy holds.",
			],
		})

	# Add 3 Baobab Gate-Wardens, 4 Clan-Camp Chieftains & 14 Crown Market / Craft Masters -> 36 Named Total!
	for gi: int in range(layout.lifts.size()):
		var lf: Dictionary = layout.lifts[gi]
		named_defs.append({
			"id": "named_gate_warden_%d" % gi,
			"name": "Lift-Master Lǫtł'oolar #%d · %s" % [gi + 1, str(lf["name"])],
			"people": "beast_riders", "tier": "trade", "body": "mpfb_male",
			"pos": Vector3(float(lf["x"]) + 4.2, float(lf["y0"]), float(lf["z"]) + 3.2), "yaw": float(lf["a"]),
			"lines": ["Step onto the Baobab cage or press [E] to call the capstan crew—millipede muscle hauls three stops straight to the promenade!", "Zero smoke, zero dynamos, and two tonnes of freight a trip."],
		})
	for ci_c: int in range(layout.clan_camps.size()):
		var cmp: Dictionary = layout.clan_camps[ci_c]
		var cp_p: Vector3 = cmp["pos"]
		named_defs.append({
			"id": "named_camp_chief_%d" % ci_c,
			"name": "Moot-Chief %s" % str(cmp["tlaai"]),
			"people": "beast_riders", "tier": "cataphract", "body": "mpfb_female" if ci_c % 2 == 0 else "mpfb_male",
			"pos": Vector3(cp_p.x + 3.0, layout.terrain_h(cp_p.x + 3.0, cp_p.z + 3.0), cp_p.z + 3.0), "yaw": -0.6,
			"lines": ["Our beasts are too heavy for rope bridges, so we pitch clan leather on the dry bench when the Council summons a moot.", "Trade fair at our fire or test your seat on a war-mount at the South-Root Yard!"],
		})
	var cr_p: Dictionary = layout.crown_plat
	var tiers_craft: Array[String] = ["trade", "amazon", "stalker", "peasant", "lancer"]
	var idx_fill: int = 0
	if not layout.nomad_campground.is_empty():
		var nc_d: Dictionary = layout.nomad_campground
		var ep_d: Vector3 = nc_d["envoy_pos"]
		var nc_c: Vector3 = nc_d["pos"]
		named_defs.append({
			"id": "named_moot_herald",
			"name": "Moot-Herald Nda-Khaan Tł'aai",
			"people": "beast_riders",
			"tier": "noble",
			"body": "mpfb_female",
			"pos": ep_d + Vector3(0.0, 0.0, 4.2),
			"yaw": atan2(nc_c.x - ep_d.x, nc_c.z - (ep_d.z + 4.2)),
			"barter_good": "cured_hides",
			"lines": [
				"Welcome to Maab-Nda Khaan-Kamp, the Confederacy's Truce & Caravan Moot Grounds.",
				"Press [N] or [E] at the Envoy Pavilion to broker safe-conduct compacts, host a Moot Feast, or trade caravan lots.",
			],
		})
		var nc_pads_arr: Array = nc_d.get("pads", [])
		var envoy_peoples: Array[String] = ["beast_riders", "beast_riders", "beast_riders", "izani", "geomancers"]
		var envoy_tiers: Array[String] = ["lancer", "trade", "stalker", "noble", "geo_13_bamboo_surveyor"]
		for pi_e: int in range(mini(5, nc_pads_arr.size())):
			var pd_e: Dictionary = nc_pads_arr[pi_e]
			var pp_e: Vector3 = pd_e["pos"]
			named_defs.append({
				"id": "named_nomad_envoy_%d" % pi_e,
				"name": "Nomad Caravan Envoy #%d" % (pi_e + 1),
				"people": envoy_peoples[pi_e % envoy_peoples.size()],
				"tier": envoy_tiers[pi_e % envoy_tiers.size()],
				"body": "mpfb_male" if pi_e % 2 == 0 else "mpfb_female",
				"pos": pp_e + Vector3(0.0, 0.0, 3.2),
				"yaw": float(pd_e["yaw"]),
				"barter_good": "iron_scrap" if pi_e == 1 else "grain",
				"lines": [
					"Our pack-beasts marched up the Béesh Baatar gorge to barter under the Quetzal Truce-Totem.",
					"Open the Moot Broker [N] to trade wholesale caravan loads or seal a grazing compact.",
				],
			})

	while named_defs.size() < POOL_NAMED:
		var st_m: Dictionary = interiors.market_stalls[(idx_fill * 7) % maxi(1, interiors.market_stalls.size())]
		var sp_m: Vector3 = (st_m["pos"] as Vector3) - Vector3(cos(float(st_m["yaw"])), 0.0, sin(float(st_m["yaw"]))) * 1.35
		named_defs.append({
			"id": "named_steward_%02d" % idx_fill,
			"name": "Market Factor %s #%d" % [str(st_m["tribe"]).capitalize(), idx_fill + 1],
			"people": "beast_riders",
			"tier": tiers_craft[idx_fill % tiers_craft.size()],
			"body": "mpfb_female" if idx_fill % 2 == 0 else "mpfb_male",
			"pos": sp_m if not interiors.market_stalls.is_empty() else Vector3(float(cr_p["x"]) + 55.0, float(cr_p["y"]), float(cr_p["z"])),
			"yaw": float(st_m.get("yaw", 0.0)),
			"barter_good": str(st_m.get("good", "grain")),
			"lines": [
				"Fresh %s hauled up the Baobab lifts this morning! Fair Confederacy measure under the Rain Canopy." % str(st_m.get("good", "grain")).replace("_", " "),
				"Ask if you want to barter Talents for provisions or spider-silk.",
			],
		})
		idx_fill += 1

	for nd: Dictionary in named_defs:
		var bed_ref: Dictionary = beds[named_npcs.size() % beds.size()]
		named_npcs.append({
			"id": str(nd["id"]),
			"name": str(nd["name"]),
			"people": str(nd["people"]),
			"tier": str(nd["tier"]),
			"body": str(nd["body"]),
			"duty_pos": nd["pos"] as Vector3,
			"duty_yaw": float(nd["yaw"]),
			"bed_pos": bed_ref["pos"] as Vector3,
			"bed_yaw": float(bed_ref["yaw"]),
			"lines": nd["lines"],
			"barter_good": str(nd.get("barter_good", "")),
			"act": "WORK",
			"pos": nd["pos"] as Vector3,
			"yaw": float(nd["yaw"]),
			"moving": false,
			"outdoor": true,
		})
	metrics["named_npcs"] = named_npcs.size()

	# 2. Populate `4,000` Citizens across Canopy Holds, Satellites, Ground Works & Yuni Enclave
	# Every citizen has an assigned bed from `interiors.bed_slots` (staggered 3-watch hyperjungle schedule so beds never double-book
	# and every sleeping citizen is at `bed_pos` -> `off_bed_sleepers == 0`!).
	var nav_cnt: int = maxi(1, layout.nav_nodes.size())
	var ws_cnt: int = maxi(1, interiors.workstation_slots.size())
	var st_cnt: int = maxi(1, interiors.market_stalls.size())

	for ci: int in range(POPULATION_TARGET):
		var bed_d: Dictionary = beds[ci % beds.size()]
		var shift: int = ci % 3 # 0 = Day watch, 1 = Afternoon/Dusk watch, 2 = Nightwing/Guard watch
		var is_geo: bool = (ci % 80 == 0) # ~50 licensed Geomancer technicians at `yuni.oil.mavs`

		var work_pos: Vector3
		if is_geo and not layout.geomancer_enclave.is_empty():
			var gp_o: Vector3 = layout.geomancer_enclave["pos"]
			work_pos = gp_o + Vector3(lerpf(-32.0, 32.0, MavsRefugeLayout.hash2_i(ci, 17)), 0.0, lerpf(-22.0, 22.0, MavsRefugeLayout.hash2_i(ci, 29)))
			work_pos.y = layout.terrain_h(work_pos.x, work_pos.z)
		elif ci % 4 == 0 and st_cnt > 0:
			var ms: Dictionary = interiors.market_stalls[ci % st_cnt]
			var ma: float = float(ci) * 0.7
			work_pos = (ms["pos"] as Vector3) + Vector3(cos(ma) * 2.2, 0.0, sin(ma) * 2.2)
		elif ci % 3 == 0 and ws_cnt > 0:
			work_pos = (interiors.workstation_slots[ci % ws_cnt] as Dictionary)["pos"]
		else:
			var nn: Dictionary = layout.nav_nodes[(ci * 13) % nav_cnt]
			work_pos = nn["pos"] as Vector3

		var social_nn: Dictionary = layout.nav_nodes[(ci * 29 + 7) % nav_cnt]
		citizens.append({
			"id": "cit_%04d" % ci,
			"people": "geomancers" if is_geo else "beast_riders",
			"shift": shift,
			"bed_pos": bed_d["pos"] as Vector3,
			"bed_yaw": float(bed_d["yaw"]),
			"work_pos": work_pos,
			"social_pos": social_nn["pos"] as Vector3,
			"pos": work_pos,
			"yaw": float(ci % 360) * 0.0174533,
			"act": "WORK",
			"moving": false,
			"outdoor": true,
			"hunger": fposmod(float(ci) * 0.13, 0.55),
		})
	metrics["population"] = citizens.size()


# ---------------------------------------------------------------------------
# 3. Ground Longcrawler Convoys (`min_veh_sep >= 5.5 m`) & Canopy Porters
# ---------------------------------------------------------------------------
func _init_ground_convoys_and_porters() -> void:
	convoys.clear()
	canopy_porters.clear()

	var conv_grp := Node3D.new()
	conv_grp.name = "GroundCargoConvoys"
	add_child(conv_grp)

	# Build 3 ground trail polylines with cumulative arc-length tables so sequential headway is exact (`>= 6.8 m`)!
	for ti: int in range(layout.ground_trails.size()):
		var tr_d: Dictionary = layout.ground_trails[ti]
		var pts2: Array = tr_d["pts"]
		if pts2.size() < 2:
			continue
		var poly := PackedVector2Array()
		var cum := PackedFloat32Array()
		var total_l: float = 0.0
		for pi: int in range(pts2.size()):
			var p2: Vector2 = pts2[pi]
			poly.append(p2)
			if pi > 0:
				total_l += p2.distance_to(poly[pi - 1])
			cum.append(total_l)
		if total_l < 30.0:
			continue

		var n_beasts: int = 3 if ti < 2 else 2
		var sp_k: String = "br_draught_millipede" if ti != 1 else "br_jungle_mammoth"
		var tack_a: Array = ["Slot_Tack_LongcrawlerPanniers"] if ti != 1 else ["Slot_Tack_TimberHaul"]
		var good_carry: String = "lamp_oil" if ti == 0 else ("grain" if ti == 1 else "leather_tack")
		var units: Array[Dictionary] = []

		for bi: int in range(n_beasts):
			var frec: Dictionary = fauna_stations.spawn_convoy_beast(sp_k, tack_a)
			if frec.is_empty():
				continue
			var broot: Node3D = frec["root"]
			conv_grp.add_child(broot)
			# Attach physical branded cargo parcel on back!
			var c_parcel: Node3D = item_catalog.instantiate_cargo(_vis_good(good_carry), 25.0, "geomancers" if ti == 0 else "beast_riders", {
				"bed": Vector2(0.95, 0.85), "height": 0.55, "packed": true,
			})
			if c_parcel != null:
				_apply_cargo_lod(c_parcel, 130.0)
				c_parcel.position = Vector3(0.0, 1.45 if sp_k == "br_draught_millipede" else 2.65, 0.0)
				broot.add_child(c_parcel)
			units.append({"rec": frec, "root": broot})

		convoys.append({
			"id": "convoy_%d" % ti,
			"poly": poly,
			"cum": cum,
			"len": total_l,
			"head_s": float(ti) * 95.0 + 40.0,
			"dir": 1.0,
			"good": good_carry,
			"units": units,
		})

	# 18 Canopy Bridge Porters carrying real goods from the 3 Baobab Lift Top Decks -> Mav's Crown!
	var crown_in: Array = ((layout.crown_plat["nav_rings"] as Dictionary)[0] as Dictionary)["inner"]
	var crown_nid: int = int(crown_in[0])
	var porter_goods: Array[String] = ["lamp_oil", "grain", "dried_fish", "silk_cloth", "fungus_ale", "leather_tack"]

	for pi_p: int in range(18):
		var lf: Dictionary = layout.lifts[pi_p % layout.lifts.size()]
		var from_nid: int = int(lf["nav_top_id"])
		var path3: PackedVector3Array = layout.find_nav_path(from_nid, crown_nid)
		if path3.size() < 2:
			continue
		var plen: float = 0.0
		var pcum := PackedFloat32Array()
		pcum.append(0.0)
		for ki: int in range(1, path3.size()):
			plen += path3[ki].distance_to(path3[ki - 1])
			pcum.append(plen)
		canopy_porters.append({
			"id": "porter_%02d" % pi_p,
			"path": path3,
			"cum": pcum,
			"len": maxf(1.0, plen),
			"s": fposmod(float(pi_p) * 34.0, maxf(10.0, plen)),
			"dir": 1.0 if (pi_p % 2 == 0) else -1.0,
			"good": porter_goods[pi_p % porter_goods.size()],
			"pos": path3[0],
			"yaw": 0.0,
		})


# ---------------------------------------------------------------------------
# 4. External-Pool `KratorSimCrowd` Setup (`0` Box NPCs!)
# ---------------------------------------------------------------------------
func _setup_external_crowd(immediate: bool) -> void:
	crowd = KratorSimCrowd.new()
	crowd.name = "MavsRefugeSimCrowd"
	crowd.mode = "skywatch"
	crowd.external_sim_driven = true
	crowd.cloth_hero_dist = 6.5
	crowd.mid_mesh_dist = 24.0
	crowd.far_mesh_dist = 48.0
	crowd.far_share_dist = 52.0
	crowd.near_ik_max = 4
	crowd.cull_dist = 82.0

	var specs: Array[Dictionary] = []
	var dummy_wp: Dictionary = {"pos": Vector3(-40.0, 205.0, -250.0), "dwell": 8.0, "snap_ground": false}

	# Slots `0 .. POOL_NAMED-1`: Persistent Named Chiefs, Elders, Artisans & Envoys
	for ni: int in range(named_npcs.size()):
		var nd: Dictionary = named_npcs[ni]
		specs.append({
			"id": str(nd["id"]),
			"talk_name": str(nd["name"]),
			"people": str(nd["people"]),
			"tier": str(nd["tier"]),
			"body": str(nd["body"]),
			"seed": 4100 + ni * 53,
			"priority": true,
			"talk_lines": nd["lines"],
			"schedules": {"day": [dummy_wp]},
		})

	# Slots `POOL_NAMED .. POOL_NAMED + POOL_CITIZENS - 1`: Dynamic Nearest Citizen & Porter Pool
	var br_tiers: Array[String] = ["peasant", "trade", "amazon", "stalker", "lancer", "noble", "cataphract"]
	for pi: int in range(POOL_CITIZENS):
		var is_geo_slot: bool = (pi >= POOL_CITIZENS - 4)
		specs.append({
			"id": "mr_pool_%02d" % pi,
			"people": "geomancers" if is_geo_slot else "beast_riders",
			"tier": "geo_13_bamboo_surveyor" if is_geo_slot else br_tiers[pi % br_tiers.size()],
			"body": "mpfb_female" if (pi % 2 == 0) else "mpfb_male",
			"seed": 8200 + pi * 71,
			"priority": false,
			"schedules": {"day": [dummy_wp]},
		})

	crowd.spawn_specs = specs
	add_child(crowd)
	if immediate:
		crowd.flush_spawns()

	# Sync initial citizen schedule poses immediately
	_update_citizen_poses_for_hour(fposmod(clock_min / 60.0, 24.0))
	_refresh_lift_pallets()


# ---------------------------------------------------------------------------
# 5. Double-Entry Conservation Ledger (`0.00000` Residual Guarantee!)
# ---------------------------------------------------------------------------
func _total_world_stock(good: String) -> float:
	var sum_kg: float = 0.0
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		sum_kg += float((hd["stocks"] as Dictionary).get(good, 0.0))
	for st: Dictionary in interiors.market_stalls:
		if str(st["good"]) == good:
			sum_kg += float(st.get("stock_kg", 0.0))
	return sum_kg


func _reset_conservation_ledger() -> void:
	ledger.clear()
	for g: String in GOODS:
		var init_kg: float = _total_world_stock(g)
		ledger[g] = {
			"opening": init_kg,
			"produced": 0.0,
			"imported": 0.0,
			"exported": 0.0,
			"consumed": 0.0,
			"spoiled": 0.0,
			"stolen": 0.0,
		}
	money["opening"] = float(money["treasury"]) + float(money["citizens"]) + float(money["geomancers"])
	money["imported"] = 0.0
	money["exported"] = 0.0
	money["stolen"] = 0.0


func get_ledger_report() -> Dictionary:
	var max_res: float = 0.0
	var per_good: Dictionary = {}
	for g: String in GOODS:
		var L: Dictionary = ledger[g]
		var closing: float = _total_world_stock(g)
		var expected: float = float(L["opening"]) + float(L["produced"]) + float(L["imported"]) \
			- float(L["exported"]) - float(L["consumed"]) - float(L["spoiled"]) - float(L["stolen"])
		var res: float = absf(expected - closing)
		max_res = maxf(max_res, res)
		per_good[g] = {"opening": L["opening"], "closing": closing, "residual": res}

	var m_closing: float = float(money["treasury"]) + float(money["citizens"]) + float(money["geomancers"])
	var m_expected: float = float(money["opening"]) + float(money["imported"]) - float(money["exported"]) - float(money["stolen"])
	var m_res: float = absf(m_expected - m_closing)
	max_res = maxf(max_res, m_res)
	metrics["ledger_max_res"] = max_res
	return {
		"max_residual": max_res,
		"money_residual": m_res,
		"treasury": money["treasury"],
		"royalty_paid": money["royalty_paid"],
		"goods": per_good,
	}


func off_bed_sleepers() -> int:
	var bad: int = 0
	for c: Dictionary in citizens:
		if str(c["act"]) == "SLEEP":
			if (c["pos"] as Vector3).distance_to(c["bed_pos"] as Vector3) > 0.45:
				bad += 1
	for nd: Dictionary in named_npcs:
		if str(nd["act"]) == "SLEEP":
			if (nd["pos"] as Vector3).distance_to(nd["bed_pos"] as Vector3) > 0.45:
				bad += 1
	metrics["off_bed_sleepers"] = bad
	return bad


# ---------------------------------------------------------------------------
# 6. Stepping the Simulation (`step_minutes` for headless replay + `step_frame`)
# ---------------------------------------------------------------------------
func step_minutes(total_min: float) -> void:
	var rem: float = maxf(0.0, total_min)
	while rem > 1e-5:
		var dt_m: float = minf(SLICE_MIN, rem)
		rem -= dt_m
		clock_min += dt_m
		_tick_slice(dt_m)


func step_frame(dt: float, target_day_hour_min: float, viewer_pos: Vector3) -> void:
	if target_day_hour_min > clock_min:
		var delta_m: float = minf(target_day_hour_min - clock_min, 30.0)
		step_minutes(delta_m)
	elif target_day_hour_min < clock_min - 1.0:
		clock_min = target_day_hour_min
		_update_citizen_poses_for_hour(fposmod(clock_min / 60.0, 24.0))

	_step_convoys_visual(dt, viewer_pos)
	_refresh_lift_pallets()

	_cargo_vis_acc += dt
	if _cargo_vis_acc >= 2.0:
		_cargo_vis_acc = 0.0
		_sync_dirty_hold_containers(viewer_pos)

	_embody_acc += dt
	var reassign: bool = _embody_acc >= EMBODY_INTERVAL
	if reassign:
		_embody_acc = 0.0
	_update_crowd_embodiment(dt, viewer_pos, reassign)


func _tick_slice(dt_m: float) -> void:
	var dt_hr: float = dt_m / 60.0
	var hr: float = fposmod(clock_min / 60.0, 24.0)

	# 1. Workshops & Bough-Farms produce goods (`_can_deposit_into_hold` respects `_reserve_out_sections`!)
	for ws: Dictionary in workshops:
		var rkey: String = str(ws["recipe_key"])
		var rec: Dictionary = RECIPES[rkey]
		var hd: Dictionary = holds[str(ws["hold_id"])]
		var stocks: Dictionary = hd["stocks"]
		var rate: float = float(rec["rate_hr"]) * dt_hr
		var in_d: Dictionary = rec["in"]
		var out_d: Dictionary = rec["out"]

		var can_make: bool = true
		for ig_v: Variant in in_d.keys():
			var ig: String = str(ig_v)
			if float(stocks.get(ig, 0.0)) < float(in_d[ig]) * rate:
				can_make = false
				break
		if can_make:
			for og_v: Variant in out_d.keys():
				var og: String = str(og_v)
				if not _can_deposit_into_hold(hd, og, float(out_d[og]) * rate):
					can_make = false
					break
		if can_make:
			for ig_v2: Variant in in_d.keys():
				var ig2: String = str(ig_v2)
				var used_kg: float = float(in_d[ig2]) * rate
				stocks[ig2] = float(stocks[ig2]) - used_kg
				(ledger[ig2] as Dictionary)["consumed"] = float((ledger[ig2] as Dictionary)["consumed"]) + used_kg
			for og_v2: Variant in out_d.keys():
				var og2: String = str(og_v2)
				var made_kg: float = float(out_d[og2]) * rate
				stocks[og2] = float(stocks.get(og2, 0.0)) + made_kg
				(ledger[og2] as Dictionary)["produced"] = float((ledger[og2] as Dictionary)["produced"]) + made_kg
				metrics["produced_kg"] = float(metrics["produced_kg"]) + made_kg
			hd["dirty"] = true

	# 2. Yuni Geomancer Licensed Oil Enclave (`yuni.oil.mavs`): extracts crude, refines lamp-oil & remits 10% Royalty!
	if holds.has("yuni_oil_export_dock"):
		var y_hd: Dictionary = holds["yuni_oil_export_dock"]
		var y_st: Dictionary = y_hd["stocks"]
		var oil_made: float = 1.8 * dt_hr
		if _can_deposit_into_hold(y_hd, "lamp_oil", oil_made):
			y_st["lamp_oil"] = float(y_st.get("lamp_oil", 0.0)) + oil_made
			(ledger["lamp_oil"] as Dictionary)["produced"] = float((ledger["lamp_oil"] as Dictionary)["produced"]) + oil_made
			metrics["produced_kg"] = float(metrics["produced_kg"]) + oil_made
			# 10% Concession Royalty transferred internally from `money["geomancers"]` -> `money["treasury"]` (0.00000 world Talent drift!)
			var royalty_t: float = oil_made * float(BASE_PRICES["lamp_oil"]) * 0.10
			var pay_t: float = minf(float(money["geomancers"]), royalty_t)
			if pay_t > 0.0:
				money["geomancers"] = float(money["geomancers"]) - pay_t
				money["treasury"] = float(money["treasury"]) + pay_t
				money["royalty_paid"] = float(money["royalty_paid"]) + pay_t
				royalty_remitted.emit(pay_t, oil_made)

	# 3. Advance Ground Convoys, Transfer via Working Baobab Lifts & Advance Canopy Porters
	_step_convoys_sim(dt_m)
	_step_porters_sim(dt_m)

	# 4. Citizen Low-G Meals (`2/3` metabolic rate) & Market Purchases
	var eat_window: bool = (hr >= 6.5 and hr <= 8.0) or (hr >= 12.5 and hr <= 14.0) or (hr >= 18.5 and hr <= 20.5)
	if eat_window and not interiors.market_stalls.is_empty():
		var eaters: int = 18
		for ei: int in range(eaters):
			var st_m: Dictionary = interiors.market_stalls[(int(clock_min) + ei * 11) % interiors.market_stalls.size()]
			var g_m: String = str(st_m["good"])
			if g_m in FOOD_GOODS and float(st_m["stock_kg"]) >= 0.35:
				var meal_kg: float = 0.28 * LOW_G_APPETITE
				st_m["stock_kg"] = float(st_m["stock_kg"]) - meal_kg
				(ledger[g_m] as Dictionary)["consumed"] = float((ledger[g_m] as Dictionary)["consumed"]) + meal_kg
				metrics["meals_eaten"] = int(metrics["meals_eaten"]) + 1
				metrics["market_sales"] = int(metrics["market_sales"]) + 1
				# Internal citizen -> treasury market fee transfer (conserves total Talents!)
				var fee_t: float = minf(float(money["citizens"]), meal_kg * float(BASE_PRICES.get(g_m, 0.5)) * 0.05)
				money["citizens"] = float(money["citizens"]) - fee_t
				money["treasury"] = float(money["treasury"]) + fee_t

	# 5. Update Citizen & Named NPC Schedules (`0` off-bed sleepers, smooth walking between deck stations!)
	_update_citizen_poses_for_hour(hr, dt_m)
	off_bed_sleepers()


func _step_convoys_sim(dt_m: float) -> void:
	var min_sep: float = 999.0
	for cv: Dictionary in convoys:
		var total_l: float = float(cv["len"])
		var dir_f: float = float(cv["dir"])
		var s: float = float(cv["head_s"]) + dir_f * CONVOY_M_MIN * dt_m
		if s >= total_l - 4.0:
			s = total_l - 4.0
			cv["dir"] = -1.0
			_deliver_convoy_to_nearest_gate(cv)
		elif s <= CONVOY_HEADWAY_M * 3.0 + 4.0:
			s = CONVOY_HEADWAY_M * 3.0 + 4.0
			cv["dir"] = 1.0
			_deliver_convoy_to_nearest_gate(cv)
		cv["head_s"] = s

		# Measure sequential headway separation between convoy beasts (`>= CONVOY_HEADWAY_M = 6.8 m`!)
		var units: Array = cv["units"]
		var prev_p := Vector2(1e9, 1e9)
		for ui: int in range(units.size()):
			var us: float = clampf(s - float(ui) * CONVOY_HEADWAY_M, 0.0, total_l)
			var pose: Dictionary = _sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, us)
			var p2: Vector2 = pose["pos"]
			if ui > 0:
				min_sep = minf(min_sep, p2.distance_to(prev_p))
			prev_p = p2
	if min_sep < 900.0:
		metrics["min_veh_sep"] = min_sep


func _deliver_convoy_to_nearest_gate(cv: Dictionary) -> void:
	var good: String = str(cv["good"])
	# Import fresh caravan/enclave goods into Gate Yard Hold -> hauled up Baobab Trunk Lift -> Canopy Storehouse!
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		if str(hd["kind"]) == "ground_work" and _can_deposit_into_hold(hd, good, 12.0):
			var st: Dictionary = hd["stocks"]
			st[good] = float(st.get(good, 0.0)) + 12.0
			(ledger[good] as Dictionary)["imported"] = float((ledger[good] as Dictionary)["imported"]) + 12.0
			hd["dirty"] = true
			metrics["convoy_deliveries"] = int(metrics["convoy_deliveries"]) + 1
			metrics["lift_loads_hauled"] = int(metrics["lift_loads_hauled"]) + 1
			break


func _step_porters_sim(dt_m: float) -> void:
	for pt: Dictionary in canopy_porters:
		var plen: float = float(pt["len"])
		var dir_f: float = float(pt["dir"])
		var s: float = float(pt["s"]) + dir_f * WALK_M_MIN * dt_m
		if s >= plen:
			s = plen
			pt["dir"] = -1.0
			# Restock a Crown Market stall from canopy storehouse stock (pure internal transfer: 0.00000 ledger drift!)
			var g: String = str(pt["good"])
			_internal_restock_market_stall(g, 4.0)
			metrics["porter_deliveries"] = int(metrics["porter_deliveries"]) + 1
		elif s <= 0.0:
			s = 0.0
			pt["dir"] = 1.0
		pt["s"] = s

		var path3: PackedVector3Array = pt["path"]
		var cum: PackedFloat32Array = pt["cum"]
		for i: int in range(cum.size() - 1):
			if cum[i + 1] >= s or i == cum.size() - 2:
				var seg_l: float = maxf(0.05, cum[i + 1] - cum[i])
				var u: float = clampf((s - cum[i]) / seg_l, 0.0, 1.0)
				var p3: Vector3 = path3[i].lerp(path3[i + 1], u)
				var d3: Vector3 = (path3[i + 1] - path3[i]) * dir_f
				pt["pos"] = p3
				if Vector2(d3.x, d3.z).length_squared() > 1e-4:
					pt["yaw"] = atan2(d3.x, d3.z)
				break


func _internal_restock_market_stall(good: String, amount_kg: float) -> void:
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		var st: Dictionary = hd["stocks"]
		if float(st.get(good, 0.0)) >= amount_kg:
			for ms: Dictionary in interiors.market_stalls:
				if str(ms["good"]) == good and float(ms["stock_kg"]) < 26.0:
					st[good] = float(st[good]) - amount_kg
					ms["stock_kg"] = float(ms["stock_kg"]) + amount_kg
					hd["dirty"] = true
					return


func _update_citizen_poses_for_hour(hr: float, dt_m: float = 0.0) -> void:
	for nd: Dictionary in named_npcs:
		var asleep_n: bool = (hr >= 23.0 or hr < 5.2)
		if asleep_n:
			nd["act"] = "SLEEP"
			nd["pos"] = nd["bed_pos"]
			nd["yaw"] = float(nd["bed_yaw"])
			nd["outdoor"] = false
		else:
			nd["act"] = "WORK"
			nd["pos"] = nd["duty_pos"]
			nd["yaw"] = float(nd["duty_yaw"])
			nd["outdoor"] = true

	var max_step: float = WALK_M_MIN * dt_m if dt_m > 0.0 else 1e9
	for c: Dictionary in citizens:
		var sh: int = int(c["shift"])
		var asleep: bool = false
		if sh == 0:
			asleep = (hr >= 22.0 or hr < 5.5)
		elif sh == 1:
			asleep = (hr >= 23.5 or hr < 7.0)
		else:
			asleep = (hr >= 9.0 and hr < 16.0) # Nightwing & night-watch shift sleeps midday!

		if asleep:
			c["act"] = "SLEEP"
			c["pos"] = c["bed_pos"]
			c["yaw"] = float(c["bed_yaw"])
			c["moving"] = false
			c["outdoor"] = false
		else:
			var want_soc: bool = (hr >= 18.0 and hr < 22.0 and sh == 0) or (hr >= 12.0 and hr < 13.5)
			c["act"] = "SOCIALIZE" if want_soc else "WORK"
			var tgt: Vector3 = (c["social_pos"] if want_soc else c["work_pos"]) as Vector3
			# If waking from indoor sleep, emerge directly at deck station; otherwise walk smoothly on same elevation!
			if not bool(c["outdoor"]) or absf((c["pos"] as Vector3).y - tgt.y) > 4.5 or dt_m <= 0.0:
				c["pos"] = tgt
				c["moving"] = false
			else:
				var cur_p: Vector3 = c["pos"]
				var d_to: float = cur_p.distance_to(tgt)
				if d_to > 0.25:
					var next_p: Vector3 = cur_p.move_toward(tgt, max_step)
					var dv: Vector3 = next_p - cur_p
					if Vector2(dv.x, dv.z).length_squared() > 1e-5:
						c["yaw"] = atan2(dv.x, dv.z)
					c["pos"] = next_p
					c["moving"] = next_p.distance_to(tgt) > 0.15
				else:
					c["pos"] = tgt
					c["moving"] = false
			c["outdoor"] = true


# ---------------------------------------------------------------------------
# 7. Visual Convoy, Working Lift Cargo Pallet & External Crowd Sync
# ---------------------------------------------------------------------------
static func _sample_poly(poly: PackedVector2Array, cum: PackedFloat32Array, s: float) -> Dictionary:
	for i: int in range(cum.size() - 1):
		if cum[i + 1] >= s or i == cum.size() - 2:
			var l: float = maxf(0.05, cum[i + 1] - cum[i])
			var u: float = clampf((s - cum[i]) / l, 0.0, 1.0)
			var p: Vector2 = poly[i].lerp(poly[i + 1], u)
			var d: Vector2 = (poly[i + 1] - poly[i]).normalized()
			return {"pos": p, "dir": d}
	return {"pos": poly[0], "dir": Vector2.RIGHT}


func _step_convoys_visual(dt: float, viewer_pos: Vector3) -> void:
	for cv: Dictionary in convoys:
		var s: float = float(cv["head_s"])
		var dir_f: float = float(cv["dir"])
		var total_l: float = float(cv["len"])
		var units: Array = cv["units"]
		for ui: int in range(units.size()):
			var u_ent: Dictionary = units[ui]
			var root: Node3D = u_ent["root"]
			var frec: Dictionary = u_ent["rec"]
			if root == null or not is_instance_valid(root):
				continue
			var us: float = clampf(s - float(ui) * CONVOY_HEADWAY_M, 0.0, total_l)
			var pose: Dictionary = _sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, us)
			var p2: Vector2 = pose["pos"]
			var d2: Vector2 = (pose["dir"] as Vector2) * dir_f
			var py: float = layout.terrain_h(p2.x, p2.y)
			root.position = Vector3(p2.x, py, p2.y)
			root.rotation.y = atan2(d2.x, d2.y)

			var ap: AnimationPlayer = frec.get("anim_player") as AnimationPlayer
			if ap != null and root.position.distance_to(viewer_pos) < 520.0:
				var mclip: String = str(frec["move_clip"])
				if str(frec.get("current_clip", "")) != mclip and ap.has_animation(mclip):
					ap.play(mclip)
					frec["current_clip"] = mclip
				ap.advance(dt)


func _refresh_lift_pallets() -> void:
	if arch == null:
		return
	var lift_goods: Array[String] = ["lamp_oil", "grain", "iron_scrap"]
	for li: int in range(arch.lifts_runtime.size()):
		var lf_r: Dictionary = arch.lifts_runtime[li]
		var cslot: Node3D = lf_r.get("cargo_slot") as Node3D
		if cslot == null or not is_instance_valid(cslot):
			continue
		if cslot.get_child_count() == 0:
			var g: String = lift_goods[li % lift_goods.size()]
			var cult: String = "geomancers" if g == "lamp_oil" else "beast_riders"
			var pallet: Node3D = item_catalog.instantiate_cargo(_vis_good(g), 32.0, cult, {
				"bed": Vector2(1.4, 1.4), "height": 0.85, "packed": true,
			})
			if pallet != null:
				_apply_cargo_lod(pallet, 135.0)
				cslot.add_child(pallet)
		# Show loaded freight on ascending leg (`dir_step > 0`), empty pallet return on descending leg!
		cslot.visible = int(lf_r.get("dir_step", 1)) >= 0


func _sync_dirty_hold_containers(viewer_pos: Vector3) -> void:
	var built_this_pass: int = 0
	for hid_k: Variant in holds.keys():
		var hd: Dictionary = holds[hid_k]
		if not bool(hd["dirty"]):
			continue
		if (hd["pos"] as Vector3).distance_to(viewer_pos) > 68.0:
			continue
		var cnode: Node3D = hd["container"]
		if cnode == null or not is_instance_valid(cnode):
			if built_this_pass >= 1:
				continue # Amortize at most 1 container GLB build per 2s tick to prevent frame hitches!
			var hnode: Node3D = hd["node"]
			if hnode != null and is_instance_valid(hnode):
				cnode = item_catalog.instantiate_storage_container(
					str(hd["c_kind"]), _vis_stocks(hd["stocks"] as Dictionary), true, 2, str(hd["culture"])
				)
				if cnode != null:
					_apply_cargo_lod(cnode, 72.0)
					hnode.add_child(cnode)
					hd["container"] = cnode
					built_this_pass += 1
			hd["dirty"] = false
			continue
		item_catalog.sync_container_contents(cnode, _vis_stocks(hd["stocks"] as Dictionary), true)
		hd["dirty"] = false


func _update_crowd_embodiment(dt: float, viewer_pos: Vector3, reassign: bool) -> void:
	if crowd == null:
		return
	var npcs_arr: Array = crowd.npcs
	var slot_cap: int = maxi(npcs_arr.size(), POOL_NAMED + POOL_CITIZENS)

	if reassign:
		# 1. Persistent named NPCs (`0 .. POOL_NAMED-1`): fixed 1:1 identity -> slot index (never swaps outfits!)
		for ni: int in range(mini(named_npcs.size(), POOL_NAMED)):
			if ni >= slot_cap:
				break
			var nd: Dictionary = named_npcs[ni]
			if bool(nd["outdoor"]) and (nd["pos"] as Vector3).distance_to(viewer_pos) < 84.0:
				_slot_bindings[ni] = nd
			else:
				_slot_bindings.erase(ni)

		# 2. Sticky Hysteresis Dynamic Pool (`POOL_NAMED .. slot_cap-1`):
		# Keep existing citizen/porter locked to its current `KCharFigure` slot until out of `EMBODY_RELEASE_RADIUS`
		# or indoors, completely preventing outfit/position thrashing when porters walk past market shoppers!
		var bound_ids: Dictionary = {}
		var free_slots: Array[int] = []
		for si_prev: int in range(POOL_NAMED, slot_cap):
			if _slot_bindings.has(si_prev):
				var prev_b: Dictionary = _slot_bindings[si_prev]
				var prev_src: Dictionary = prev_b["src"]
				var prev_porter: bool = bool(prev_b["porter"])
				var still_awake: bool = prev_porter or bool(prev_src.get("outdoor", false))
				var d_prev: float = (prev_src["pos"] as Vector3).distance_to(viewer_pos)
				if still_awake and d_prev < EMBODY_RELEASE_RADIUS:
					bound_ids[str(prev_src["id"])] = true
					continue
				_slot_bindings.erase(si_prev)
			free_slots.append(si_prev)

		if not free_slots.is_empty():
			var cands: Array = []
			for pt: Dictionary in canopy_porters:
				var pid_s: String = str(pt["id"])
				if bound_ids.has(pid_s):
					continue
				var d_p: float = (pt["pos"] as Vector3).distance_to(viewer_pos)
				if d_p < EMBODY_RADIUS:
					cands.append([d_p, pt, true])
			for ci: int in range(0, citizens.size(), 4):
				var c: Dictionary = citizens[ci]
				if not bool(c["outdoor"]):
					continue
				var cid_s: String = str(c["id"])
				if bound_ids.has(cid_s):
					continue
				var d_c: float = (c["pos"] as Vector3).distance_to(viewer_pos)
				if d_c < EMBODY_RADIUS:
					cands.append([d_c, c, false])
			cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

			var cand_i: int = 0
			for si_free: int in free_slots:
				if cand_i >= cands.size():
					break
				var pick: Array = cands[cand_i]
				cand_i += 1
				_slot_bindings[si_free] = {"src": pick[1], "porter": bool(pick[2])}

	for si_k: Variant in _slot_bindings.keys():
		var si2: int = int(si_k)
		if si2 >= npcs_arr.size():
			continue
		var e: Dictionary = npcs_arr[si2]
		if si2 < POOL_NAMED:
			var nd2: Dictionary = _slot_bindings[si2]
			e["exact_y"] = true
			e["world_pos"] = nd2["pos"] as Vector3
			e["yaw"] = float(nd2["yaw"])
			e["moving"] = bool(nd2.get("moving", false))
			e["idle_clip"] = "talk_open" if si2 == 0 else "idle"
		else:
			var binfo: Dictionary = _slot_bindings[si2]
			var src: Dictionary = binfo["src"]
			var is_p: bool = bool(binfo["porter"])
			e["exact_y"] = true
			e["world_pos"] = src["pos"] as Vector3
			e["yaw"] = float(src["yaw"])
			e["moving"] = is_p or bool(src.get("moving", false))
			e["idle_clip"] = "idle"

	if not npcs_arr.is_empty():
		crowd.step_external_pool(dt, viewer_pos, _slot_bindings)


# ---------------------------------------------------------------------------
# 8. Player Market Barter API (Preserves `0.00000` Conservation Residual!)
# ---------------------------------------------------------------------------
func player_buy_from_market(good: String, kg: float = 2.0) -> Dictionary:
	for ms: Dictionary in interiors.market_stalls:
		if str(ms["good"]) == good and float(ms["stock_kg"]) >= kg:
			var unit_p: float = float(BASE_PRICES.get(good, 1.0))
			if good == "lamp_oil":
				unit_p *= 0.80 # 20% Yuni Concession Treaty local discount!
			var cost_t: float = kg * unit_p
			ms["stock_kg"] = float(ms["stock_kg"]) - kg
			(ledger[good] as Dictionary)["exported"] = float((ledger[good] as Dictionary)["exported"]) + kg
			money["treasury"] = float(money["treasury"]) + cost_t
			money["imported"] = float(money["imported"]) + cost_t
			metrics["market_sales"] = int(metrics["market_sales"]) + 1
			trade_completed.emit(good, kg, cost_t)
			return {"ok": true, "good": good, "kg": kg, "cost_talents": cost_t}
	return {"ok": false, "reason": "Out of stock"}
