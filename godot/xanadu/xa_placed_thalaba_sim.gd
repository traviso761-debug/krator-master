extends "res://xanadu/xa_placed_city_sim.gd"
## Embodied Open-World Thalaba & Dalab Trade Mission Bio-Hub Simulation (`godot/xanadu/xa_placed_thalaba_sim.gd`).
## Mounted directly on `res://xanadu_open.tscn --drawn` via `res://xanadu/xa_thalaba_mount.gd` (`shvo49k0y2`, pop. ~2,424):
##   - Unites **Thalaba** (`POLITY := "xanadu"`: Sipringz & Baoli spring orchards, 3 Circular Stone Threshing Floors,
##     Salphar *calcaroni* sulfur kilns `tb_calcarone`, Rare Devisers' Expedition Head `tb_devisers` crafting
##     `instruments` & `candles`, Two Horns Warehouse, bakeries, smithies, and market square) with the **8-Zone
##     Dalab Trade Mission & Bio-Hub** (`POLITY_DALAB := "dalab"` on Thalaba's East Bench `x = 358..469, z = 44..148`:
##     Sulfur-Fed Vat-Biogel Hall fermenting Thalaba `grain` + `salt` + Salphar `sulfur` -> `inferior-biogel` and
##     `genecraft`, Healers' Hall compounding `medicine`, Heated Godshearth Gene-Garden growing `herbs` & drying
##     `hashish`, Flesh-Shaper's 13.5 m Grafting Rotunda wired to `KMods`, Seed Vault storing `hearthseed` &
##     `hearth-wax`, and the Giant Guardhouse housing 3.8 m `mpfb_giant`s!);
##   - Multi-cultural population (`"xanadu"`, `"dalabites"`, and `"giants"`), with `dalab-lizard` (`Grōv-Kāmp` &
##     Dalab Great Caravan) and `pack-glyptodont` (`Two Horns` / Pher / Erehwon) `KBeast` trains trading Thalaba
##     `sulfur`, `inferior-biogel`, `genecraft`, `hearthseed`, `hearth-wax`, `medicine`, `hashish`, and `instruments`.

const TdWorks := preload("res://thalaba_dalab/td_works.gd")
const TdFurnish := preload("res://xanadu/xa_furnish.gd")
const KModsRef := preload("res://krator/kmods.gd")

const NO_PLACE := [
	"xa_bridge", "xa_rill_hill", "tb_watchhouse",
	"dalab_healers", "dalab_reformation_clinic", "dalab_compound", "dalab_seed_bank", "dalab_granaries",
]

const HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
const DALAB_CLOISTER := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}

const SUPPLIERS := [
	{
		"id": "grov_kamp_gorge",
		"name": "Grov-Kamp Godshearth Expedition & Salphar Gorge Train",
		"by": "train",
		"gate": Vector2(412.0, 22.0),
		"x": [240.0, INF],
		"purse": 2100.0,
		"buys": ["inferior-biogel", "genecraft", "medicine", "bread", "tools", "candles", "instruments"],
	},
	{
		"id": "pher_erehwon_west",
		"name": "Pher, Erehwon & Two Horns Great Caravan",
		"by": "train",
		"gate": Vector2(-315.0, 92.0),
		"x": [-INF, 40.0],
		"purse": 2250.0,
		"buys": ["inferior-biogel", "genecraft", "hearth-wax", "hearthseed", "hashish", "sulfur", "instruments", "medicine", "tools"],
	},
	{
		"id": "south_mule_road",
		"name": "South Scarp, Lightwall Lenses & Highland Mule Train",
		"by": "train",
		"gate": Vector2(12.0, 255.0),
		"x": [40.0, 240.0],
		"purse": 1850.0,
		"buys": ["sulfur", "inferior-biogel", "medicine", "instruments", "pottery", "candles", "bread", "fruit"],
	},
]

const BIOHUB_ORIGIN := Vector2(412.0, 96.0)
const BIOHUB_REL_Y := 9.0

var draw_containers_in_scene := true
var player_progress_host: Node = null
var installed_bio_mods: Array[String] = []
var _biohub_seats: Array = []


static func is_old_dalab_shell(L: Dictionary) -> bool:
	if str(L.get("kit", "")) == "dalab" or str(L.get("key", "")).begins_with("dalab_"):
		return true
	var lx := float(L.get("x", 0.0))
	var lz := float(L.get("z", 0.0))
	return lx >= 355.0 and lx <= 470.0 and lz >= 43.0 and lz <= 149.0


static func adapt(plan_doc: Dictionary, height_fn: Callable, px: Array = [835.0, 1445.0]) -> Array:
	var datum := float((plan_doc.get("frame", {}) as Dictionary).get("datum_m", -65.0))
	var ways: Array = []
	var wid := 0
	for w_v: Variant in (plan_doc.get("ways", []) as Array):
		var w: Dictionary = w_v
		if (w.get("pts", []) as Array).size() >= 2:
			ways.append({"id": str(w.get("id", "tb.way.%d" % wid)), "w": float(w.get("w", 5.5)), "pts": w["pts"]})
			wid += 1

	var lots: Array = []
	var auto_i := 0
	for rl_v: Variant in (plan_doc.get("lots", []) as Array):
		var L: Dictionary = (rl_v as Dictionary).duplicate()
		var bk := base_key(str(L.get("key", "")))
		if NO_PLACE.has(bk) or is_old_dalab_shell(L):
			continue
		# Skip far-north isolated watchhouse (> 500 m from town core) so citizen commutes stay compact
		if Vector2(float(L["x"]), float(L["z"])).length() > 490.0:
			continue
		if not L.has("id") or str(L.get("id", "")) == "":
			L["id"] = "tb.lot.%d" % auto_i
		auto_i += 1
		L["y"] = datum + float(L.get("y", 0.0))
		if not L.has("people"):
			if bk.find("rich") >= 0:
				L["people"] = 7
			elif bk.find("mid") >= 0 or bk.find("poor") >= 0 or bk.find("house") >= 0:
				L["people"] = 6
		lots.append(L)

	# 3 Circular Stone Threshing Floors (`x = 228..280, z = 132`) as real grain-harvesting places
	var ww: Dictionary = plan_doc.get("waterworks", {})
	var tfs: Array = ww.get("threshing_floors", [])
	for ti in range(tfs.size()):
		var tf: Dictionary = tfs[ti]
		var tx := float(tf.get("x", 240.0 + float(ti) * 20.0))
		var tz := float(tf.get("z", 132.0))
		lots.append({
			"id": "tb.threshing_floor.%d" % ti,
			"key": "tb_threshing_floor",
			"kit": "xanadu", "v": 0,
			"people": 0,
			"x": tx, "y": float(height_fn.call(tx, tz)), "z": tz, "ry": 0.0,
			"w": 14.0, "d": 14.0, "h": 2.4,
		})

	# Inject the 8-Zone Dalab Trade Mission & Bio-Hub places onto Thalaba's East Bench `(412.0, datum + 9.0, 96.0)`
	var by0 := datum + BIOHUB_REL_Y
	var ox := BIOHUB_ORIGIN.x
	var oz := BIOHUB_ORIGIN.y
	var bio_lots := [
		{"id": "td.bench_token_post",   "key": "td_token_post",         "dx": -19.0, "dy": 0.0, "dz":   2.0, "w": 14.0, "d": 12.0, "h": 4.2, "people": 0},
		{"id": "td.healers_hall",       "key": "td_healers_hall",       "dx": -26.0, "dy": 0.0, "dz": -20.0, "w": 14.0, "d": 16.0, "h": 5.4, "people": 0},
		{"id": "td.counting_house",     "key": "td_counting_house",     "dx": -11.0, "dy": 0.0, "dz": -21.0, "w": 13.0, "d": 16.0, "h": 5.4, "people": 0},
		{"id": "td.reformation_clinic", "key": "td_reformation_clinic", "dx": -20.0, "dy": 0.4, "dz":  26.0, "w": 16.0, "d": 16.0, "h": 8.0, "people": 0},
		{"id": "td.biogel_vat",         "key": "td_biogel_vat",         "dx":   7.0, "dy": 0.0, "dz": -19.0, "w": 18.0, "d": 20.0, "h": 8.2, "people": 0},
		{"id": "td.coldchain_depot",    "key": "td_coldchain_depot",    "dx":  18.5, "dy": 0.0, "dz": -18.0, "w": 10.0, "d": 12.0, "h": 5.0, "people": 0},
		{"id": "td.gene_garden",        "key": "td_gene_garden",        "dx":   8.0, "dy": 0.0, "dz":  24.0, "w": 18.0, "d": 22.0, "h": 6.5, "people": 0},
		{"id": "td.giant_guardhouse",   "key": "td_giant_guardhouse",   "dx":  38.5, "dy": 0.6, "dz":   3.5, "w": 18.0, "d": 18.0, "h": 9.5, "people": 6},
		{"id": "td.seed_vault",         "key": "td_seed_vault",         "dx":  32.0, "dy": 0.0, "dz": -26.0, "w": 14.0, "d": 14.0, "h": 4.0, "people": 0},
	]
	for bl: Dictionary in bio_lots:
		lots.append({
			"id": str(bl["id"]),
			"key": str(bl["key"]),
			"kit": "dalab", "v": 0,
			"people": int(bl["people"]),
			"x": ox + float(bl["dx"]),
			"y": by0 + float(bl["dy"]),
			"z": oz + float(bl["dz"]),
			"ry": 0.0,
			"w": float(bl["w"]), "d": float(bl["d"]), "h": float(bl["h"]),
		})
	# 5 Dalabite Mission Staff Dormitory Quarters inside real Bio-Hub rooms (Herb Store, Recovery Ward, Botanist Alcove, Drying Shed & Dispensary)
	var cloister_offs := [
		Vector3(-26.0, 0.0, -32.0),
		Vector3(-7.0, 0.4, 30.0),
		Vector3(10.0, 0.0, 35.0),
		Vector3(19.0, 0.0, 20.0),
		Vector3(30.0, 0.6, -8.0),
	]
	for ci in range(cloister_offs.size()):
		var co: Vector3 = cloister_offs[ci]
		lots.append({
			"id": "td.mission_cloister.%d" % ci,
			"key": "td_mission_cloister",
			"kit": "dalab", "v": 0,
			"people": 7,
			"x": ox + co.x, "y": by0 + co.y, "z": oz + co.z, "ry": 0.0,
			"w": 7.5, "d": 7.5, "h": 3.6,
		})

	var bio_seats := [
		# Sun-Basking Courtyard south-facing benches & Counting-House Tithe Table seats
		{"place": "td.bench_token_post", "room": "td.bench_token_post", "key": "xanadu_common_bench", "x": ox - 22.0, "y": by0, "z": oz - 9.8, "ry": 0.0},
		{"place": "td.bench_token_post", "room": "td.bench_token_post", "key": "xanadu_common_bench", "x": ox - 18.0, "y": by0, "z": oz - 9.8, "ry": 0.0},
		{"place": "td.bench_token_post", "room": "td.bench_token_post", "key": "xanadu_common_bench", "x": ox - 14.5, "y": by0, "z": oz - 9.8, "ry": 0.0},
		{"place": "td.healers_hall", "room": "td.healers_hall", "key": "xanadu_common_table", "x": ox - 26.0, "y": by0, "z": oz - 20.0, "ry": 0.0},
		{"place": "td.healers_hall", "room": "td.healers_hall", "key": "xanadu_common_bench", "x": ox - 26.0, "y": by0, "z": oz - 21.1, "ry": 0.0},
		{"place": "td.counting_house", "room": "td.counting_house", "key": "xanadu_common_table", "x": ox - 11.0, "y": by0, "z": oz - 27.8, "ry": 0.0},
		{"place": "td.counting_house", "room": "td.counting_house", "key": "xanadu_common_stool", "x": ox - 11.8, "y": by0, "z": oz - 29.0, "ry": 0.0},
		{"place": "td.counting_house", "room": "td.counting_house", "key": "xanadu_common_stool", "x": ox - 10.2, "y": by0, "z": oz - 29.0, "ry": 0.0},
	]

	var T := Town.new()
	T.laid = {
		"key": "thalaba",
		"name": "Thalaba & Dalab Bio-Hub",
		"census": {"people": int((plan_doc.get("census", {}) as Dictionary).get("people", 2424))},
		"datum_m": datum,
		"lots": lots,
		"ways": ways,
		"biohub_seats": bio_seats,
		"focal_squares": [
			{"id": "market_square", "name": "Thalaba Central Market Square & Rare Devisers' Hall", "cx": 12.0, "cz": 92.0, "r": 36.0},
			{"id": "dalab_sun_court", "name": "Dalab Bio-Hub Sun-Basking Courtyard & Token Post", "cx": ox - 19.0, "cz": oz, "r": 18.0},
		],
	}
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": datum}, "px": px}
	return [T, G]


func _init() -> void:
	census = 2424
	max_embodied_people = 560
	opening_treasury = 38000.0


func get_settlement_slug() -> String:
	return "thalaba"

func get_city_title() -> String:
	return "Thalaba & Dalab Bio-Hub"

func get_default_polity() -> String:
	return TdWorks.POLITY

func get_polity_for(L: Dictionary, _role: Dictionary) -> String:
	var kit := str(L.get("kit", ""))
	var id := str(L.get("id", ""))
	var key := str(L.get("key", ""))
	if kit == "dalab" or id.begins_with("td.") or key.begins_with("td_"):
		return TdWorks.POLITY_DALAB
	return TdWorks.POLITY

func get_names_map() -> Dictionary:
	return TdWorks.NAMES

func get_goods() -> Array:
	return TdWorks.GOODS

func get_food() -> Array:
	return TdWorks.FOOD

func get_diet() -> Dictionary:
	return {"bread": 0.28, "fruit": 0.14, "salted-fish": 0.10, "grain": 0.12}

func get_meal_kg() -> float:
	return TdWorks.MEAL

func get_price() -> Dictionary:
	return TdWorks.PRICE

func get_kg_m3() -> Dictionary:
	return TdWorks.KG_M3

func get_spoil() -> Dictionary:
	return TdWorks.SPOIL

func get_govern() -> Dictionary:
	return TdWorks.GOVERN

func get_govern_policy() -> Dictionary:
	return TdWorks.GOVERN_POLICY

func get_currency() -> String:
	return "qud"

func get_currency_label() -> String:
	return "Xanadu Qud"

func get_tiers() -> Array:
	return ["town", "guild", "rich", "askari", "priest", "house_rare_devisers", "house_two_horns"]

func get_pool_cultures() -> Array:
	return ["xanadu", "xanadu", "dalabites"]

func _people_culture_for_place(p: Dictionary, _i: int) -> String:
	var pid := str(p.get("id", ""))
	var k := str(p.get("key", ""))
	if k == "td_giant_guardhouse":
		return "giants"
	if pid.begins_with("td.") or k.begins_with("td_"):
		return "dalabites"
	return "xanadu"

func person(ci: int) -> Dictionary:
	var c: Dictionary = citizens[ci]
	var hh := _hh(c)
	var parents: Array = []
	if c["age"] == "child":
		for id_v: Variant in (hh["members"] as Array).slice(0, 2):
			var id := str(id_v)
			var pidx := int(id.get_slice(".", 2))
			if pidx != ci:
				parents.append(person(pidx))
	var p_cult := str(c.get("people", "xanadu"))
	var name_cult := "dalab" if p_cult in ["dalabites", "giants"] else "xanadu"
	return KPerson.of("thalaba", c, parents, name_cult)

## Override pool_specs so East Bench Dalabites (`dalabites`) and 3.8 m Dalab Giants (`giants`, `mpfb_giant`)
## dress in their verified MakeHuman MPFB2 outfits alongside Thalaba's Xanadui townsfolk & Rare Devisers!
func pool_specs() -> Array:
	var specs: Array = super.pool_specs()
	for sp: Array in [
		["dalabites", "noble", "mpfb_male", 8, {}],
		["dalabites", "noble", "mpfb_female", 8, {}],
		["dalabites", "peasant", "mpfb_male", 10, {}],
		["dalabites", "peasant", "mpfb_female", 10, {}],
		["dalabites", "trade", "mpfb_male", 6, {}],
		["dalabites", "trade", "mpfb_female", 6, {}],
		["giants", "patrol", "mpfb_giant", 4, {"scale": 2.0}],
		["giants", "temple", "mpfb_giant", 2, {"scale": 2.0, "mods": ["mod_arms_flesh"]}],
	]:
		specs.append({"people": sp[0], "tier": sp[1], "body": sp[2], "count": sp[3], "extra": sp[4]})
	return specs

func _tier_for_place(p: Dictionary, i: int) -> String:
	var k := str(p.get("key", ""))
	if k == "td_giant_guardhouse":
		return "temple" if i % 3 == 0 else "patrol"
	if k.begins_with("td_"):
		if k in ["td_reformation_clinic", "td_seed_vault"]:
			return "noble"
		if k in ["td_counting_house", "td_bench_token_post", "td_token_post"]:
			return "trade"
		return ["peasant", "noble", "trade"][i % 3]
	if k == "tb_devisers":
		return "house_rare_devisers"
	if str(p.get("id", "")).find("horns") >= 0 or k == "xa_muster":
		return "house_two_horns"
	if k in ["xa_temple", "xa_wayside_shrine"]:
		return "priest"
	var pool := ["town", "guild", "rich", "askari"]
	return pool[i % pool.size()]

func get_pack_fauna() -> String:
	return "dalab-lizard"

func get_pack_tack(beast_idx: int) -> Array:
	return ["Slot_Tack_DalabSpecimen"] if beast_idx % 2 == 0 else ["Slot_Tack_TwoHorns"]

func get_pack_kg() -> float:
	return 320.0

func get_caravan_buys() -> Array:
	return ["inferior-biogel", "genecraft", "hearth-wax", "hearthseed", "medicine", "hashish", "sulfur", "instruments", "tools", "pottery", "candles", "bread"]

func get_suppliers() -> Array:
	return SUPPLIERS

func get_depot_keys() -> Array:
	return ["td_counting_house", "td_coldchain_depot", "td_token_post", "xa_warehouse", "xa_granary", "tb_devisers", "xa_shops", "xa_shop_turk_a", "xa_shop_turk_b"]

func get_store_seed() -> Dictionary:
	return {
		"grain": 320.0, "fruit": 110.0, "salted-fish": 85.0, "salt": 95.0, "tea": 36.0,
		"hearthseed": 24.0, "hearth-wax": 85.0, "inferior-biogel": 32.0, "genecraft": 8.0,
		"medicine": 22.0, "hashish": 12.0, "instruments": 12.0,
		"charcoal": 95.0, "fuelwood": 140.0,
	}

func get_raw_seed() -> Dictionary:
	return {
		"sulfur": 180.0, "grain": 280.0, "salt": 65.0,
		"ancient-biogel": 12.0, "reagent": 28.0,
		"herbs": 65.0, "beeswax": 44.0, "tallow": 32.0, "hemp-flower": 96.0,
		"brass": 42.0, "lenses": 14.0, "steel": 18.0, "cordage": 22.0,
		"iron": 55.0, "timber": 60.0, "clay": 70.0, "flour": 120.0,
	}


## Live Flesh-Shaper `KMods` Clinic integration on the open world (paid via Thalaba's `KMoney` books!)
func available_bio_mods() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var cat: Dictionary = KModsRef.catalogue()
	for id: String in cat:
		var md: Dictionary = cat[id]
		if str(md.get("kind", "")) == "bio":
			out.append(md)
	return out

func _open_money() -> void:
	super._open_money()
	if kmoney != null:
		(kmoney.get("cur") as Dictionary)["talent"] = {"id": "talent", "name": "Izani Talent", "talent": 1.0, "unit": "T"}
		if bool(kmoney.call("has", "player")):
			kmoney.call("mint", "player", int(round(200.0 * float(KMoney.MINOR))), "assessor bio-clinic stipend")


func install_bio_mod(mod_id: String, target_host: Node = null) -> Dictionary:
	if player_progress_host == null:
		player_progress_host = Node.new()
		player_progress_host.name = "OpenWorldFleshShaperHost"
		add_child(player_progress_host)
	var host_nd := target_host if target_host != null else player_progress_host
	var fitter := {"at": "flesh_shaper", "skill": 75.0}
	var till_id := _acct_place(places["td.reformation_clinic"]) if places.has("td.reformation_clinic") else get_treasury_id()
	var before_bal := KTownMoney.balance(kmoney, till_id) if kmoney != null else 0.0
	var purse := {"money": kmoney, "account": "player", "to": till_id}
	var res: Dictionary = KModsRef.install(host_nd, mod_id, fitter, purse)
	if bool(res.get("ok", false)):
		var after_bal := KTownMoney.balance(kmoney, till_id) if kmoney != null else before_bal
		money["imported"] = float(money["imported"]) + (after_bal - before_bal)
		_mirror(till_id)
		if not installed_bio_mods.has(mod_id):
			installed_bio_mods.append(mod_id)
	return res


func _build_extra_nav() -> void:
	_biohub_seats = (laid.get("biohub_seats", []) as Array).duplicate(true)
	var ox := BIOHUB_ORIGIN.x
	var oz := BIOHUB_ORIGIN.y
	# Connect Thalaba Market Square (12, 92) -> Threshing Floors (256, 132) & Granaries (257, 64) -> Dalab Bio-Hub Toll Trilithon (367, 96) -> Giant Hall (452, 96)
	_add_nav_polyline([
		Vector2(-320.0, 92.0), Vector2(-224.0, 74.0), Vector2(-112.0, 96.0),
		Vector2(12.0, 92.0), Vector2(98.0, 92.0), Vector2(192.0, 92.0),
		Vector2(257.0, 96.0), Vector2(308.0, 96.0), Vector2(367.0, 96.0),
		Vector2(ox - 19.0, oz), Vector2(ox + 16.5, oz), Vector2(ox + 38.5, oz + 3.5),
	], 10.0)
	# Dalab Bio-Hub north-south wings (Healers/Counting-House/Biogel Vat/Seed Vault <-> Courtyard <-> Reformation Clinic/Gene-Garden)
	_add_nav_polyline([Vector2(ox - 26.0, oz - 32.0), Vector2(ox - 26.0, oz - 24.0), Vector2(ox - 19.0, oz), Vector2(ox - 20.0, oz + 28.0), Vector2(ox - 7.0, oz + 30.0)], 7.0)
	_add_nav_polyline([Vector2(ox - 11.0, oz - 24.0), Vector2(ox - 5.0, oz), Vector2(ox + 8.0, oz + 26.0), Vector2(ox + 10.0, oz + 35.0), Vector2(ox + 19.0, oz + 20.0)], 7.0)
	_add_nav_polyline([Vector2(ox + 32.0, oz - 26.0), Vector2(ox + 30.0, oz - 8.0), Vector2(ox + 18.5, oz - 18.0), Vector2(ox + 7.0, oz - 19.0), Vector2(ox + 7.0, oz), Vector2(ox + 8.0, oz + 24.0)], 7.0)
	# Salphar sulfur road (`(272, -22)` -> `(318, -196)`) & Rare Devisers / Sipringz north-south spine
	_add_nav_polyline([Vector2(257.0, 96.0), Vector2(257.0, 64.0), Vector2(272.0, -22.0), Vector2(318.0, -154.0), Vector2(317.0, -192.0)], 8.0)
	_add_nav_polyline([Vector2(12.0, -85.0), Vector2(12.0, 14.0), Vector2(12.0, 92.0), Vector2(12.0, 205.0), Vector2(12.0, 260.0)], 9.0)
	_add_nav_polyline([Vector2(192.0, 132.0), Vector2(240.0, 132.0), Vector2(280.0, 132.0), Vector2(367.0, 96.0)], 8.0)
	# Cross-link all street & courtyard intersections within 13.5 m
	for i in range(walk.size()):
		for j: int in walk.around(walk.pos[i], 13.5):
			if j > i:
				walk.link(i, j)


func _stand_y(p: Vector2, gy: float) -> float:
	var ox := BIOHUB_ORIGIN.x
	var oz := BIOHUB_ORIGIN.y
	if p.x >= ox - 54.0 and p.x <= ox + 57.0 and p.y >= oz - 52.0 and p.y <= oz + 52.0:
		var base_y := float(laid.get("datum_m", -65.0)) + BIOHUB_REL_Y
		var lx := p.x - ox
		var lz := p.y - oz
		if lx >= 26.0 and lz >= -12.0 and lz <= 14.0:
			return base_y + 0.6
		if lx >= -34.0 and lx <= -4.0 and lz >= 12.0 and lz <= 38.0:
			return base_y + 0.4
		return base_y
	return super._stand_y(p, gy)


func _extra_furnish_records() -> Array:
	return _biohub_seats


func _draw_laid_containers() -> void:
	if not draw_containers_in_scene:
		return
	super._draw_laid_containers()


func _role_of(L: Dictionary) -> Dictionary:
	var id := str(L.get("id", ""))
	var k := base_key(str(L.get("key", "")))
	match k:
		"td_biogel_vat":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 20],
				"shop": ["inferior-biogel", "genecraft", "sulfur"], "lines": TdWorks.LINES["dalab_biogel_vat"]}
		"td_healers_hall":
			return {"kind": "works", "acts": ["EAT", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 21],
				"shop": ["medicine", "herbs", "hearth-wax"], "lines": TdWorks.LINES["dalab_healers"]}
		"td_gene_garden":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["herbs", "hashish", "hearthseed"], "lines": TdWorks.LINES["dalab_gene_garden"]}
		"td_counting_house", "td_coldchain_depot", "td_token_post":
			return {"kind": "store", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 22], "posts": 3, "store": true,
				"shop": ["inferior-biogel", "genecraft", "hearthseed", "hearth-wax", "medicine", "hashish", "bread", "fruit", "tea"],
				"keep": {"grain": 160.0, "sulfur": 80.0, "salt": 35.0, "inferior-biogel": 20.0}}
		"td_reformation_clinic":
			return {"kind": "clinic", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [7, 21], "posts": 3}
		"td_seed_vault":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [7, 20], "posts": 2}
		"td_giant_guardhouse", "td_mission_cloister":
			return DALAB_CLOISTER
		"tb_calcarone", "xa_sulfur_works":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": k == "tb_calcarone",
				"shop": ["sulfur"], "lines": TdWorks.LINES["salphar_kilns"]}
		"tb_threshing_floor", "xa_guild_farm", "xa_corral", "xa_pens":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 19], "outdoor": k != "xa_guild_farm",
				"shop": ["grain"], "lines": TdWorks.LINES["threshing_farm"]}
		"xa_garden":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "outdoor": true,
				"shop": ["fruit"], "lines": TdWorks.LINES["spring_orchard"]}
		"tb_devisers":
			return {"kind": "works", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [6, 20], "store": true,
				"shop": ["instruments", "candles", "tools", "inferior-biogel"], "lines": TdWorks.LINES["rare_devisers_hall"]}
		"xa_smithy":
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["tools"], "lines": TdWorks.LINES["town_smithy"]}
		"xa_workshop":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
					"shop": ["bread", "flour"], "lines": TdWorks.LINES["town_bakehouse"]}
			return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19],
				"shop": ["pottery", "candles"], "lines": TdWorks.LINES["town_workshop"]}
		"xa_warehouse", "xa_granary", "xa_muster":
			return {"kind": "store", "acts": ["BUY", "WORK"], "hours": [5, 21], "posts": 3, "store": true,
				"shop": ["bread", "grain", "fruit", "salted-fish", "sulfur", "inferior-biogel", "hearth-wax", "tools", "instruments", "medicine"],
				"keep": {"grain": 180.0, "salted-fish": 40.0, "sulfur": 60.0}}
		"xa_shops", "xa_shop_turk_a", "xa_shop_turk_b":
			if absi(id.hash()) % 2 == 0:
				return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [5, 20],
					"shop": ["bread", "flour"], "lines": TdWorks.LINES["town_bakehouse"]}
			return {"kind": "shop", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 21], "posts": 2,
				"store": true, "shop": ["bread", "fruit", "salted-fish", "grain", "tea", "medicine", "candles", "pottery", "tools", "hearth-wax"]}
		"xa_stall":
			return {"kind": "shop", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [7, 19], "posts": 1, "outdoor": true,
				"store": true, "shop": ["bread", "fruit", "salted-fish", "grain", "medicine", "candles", "hearth-wax"]}
		"xa_teahouse":
			return {"kind": "tavern", "acts": ["EAT", "DRINK", "BUY", "SOCIALIZE", "WORK"], "hours": [6, 23], "posts": 3,
				"store": true, "shop": ["tea", "bread", "fruit", "salted-fish"]}
		"xa_temple", "xa_wayside_shrine", "xa_bath":
			return {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 2}
	return HOUSE
