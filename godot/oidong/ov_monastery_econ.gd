extends Node3D
## Longsong Monastery Economy, Double-Entry Ledger, Hauling Carts & Pack Caravans
## (modeled on Skywatch's sw_sim_layer.gd & Esper's es_sim_layer.gd):
##   - canonical Oidong/Order goods with dynamic scarcity pricing (72 h EMA memory, 0.7x..1.6x)
##   - Strict closed double-entry ledger: opening + made + imported - exported - consumed - spoiled = closing
##     (residual == 0.00000 across all places + vehicles in transit; treasury booked identically)
##   - Workshops on the shared registry (KTownLines): the Printing House's presses and scribes, the Refectory's kitchens,
##     the Restoration Halls' benches, the Gardens' barley and the Orchard's fruit and firewood; Assembly/Vault
##     butter-lamp & incense consumption
##   - 5 regional trade caravans (Xanadu Tea Train, Darling Paper Convoy, High Rift Salt Train,
##     Order Diplomatic Envoy Train, Pilgrim Supply Train) with real 3D yaks, mules, horses & carts
##     from godot/data/vehicles/{fauna,carts-sleds}.glb (0 placeholder boxes, >= 4.8 m sequential headway)
##   - 6 local hauling carts driving bay-to-bay; idle carts wait in the Caravanserai Cart Yard
##     (except the hand cart, which waits beside the Printing House).

const VehiclesLoader := preload("res://krator/vehicles_loader.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
## the market's trade with the player (krator/items/ktrade.gd, the trade screen): a kg is the unit; it sells at its
## price and a markup, and buys these goods back at a share of it
const SHOP_MARKUP := 1.2
const SHOP_BUYS := {"yak_wool": 0.7, "salt": 0.7, "incense": 0.7, "tea_bricks": 0.7, "butter": 0.7, "bark_paper": 0.7}
const PLAYER_PURSE_T := 20.0
const PLAYER_STRENGTH := 40.0

const ALL_GOODS := [
	"barley", "butter", "tea_bricks", "salt", "yak_wool", "bark_paper",
	"pine_ink", "incense", "lamp_oil", "timber", "fuelwood",
	"tsampa", "butter_tea", "sutras", "chronicles", "relic_seals",
	"reagents", "clockwork", "order_gear", "mini_procrastinator",
	# (on the registry, 2026-12-24: what its works work up and the orchard's own)
	"cloth", "brass", "lenses", "steel", "fruit", "dried_fruit",
]

const BASE_PRICE := {
	"barley": 0.45, "butter": 1.40, "tea_bricks": 2.60, "salt": 0.85,
	"yak_wool": 1.50, "bark_paper": 1.80, "pine_ink": 2.20, "incense": 2.40,
	"lamp_oil": 1.65, "timber": 0.70, "fuelwood": 0.40, "tsampa": 0.90,
	"butter_tea": 1.25, "sutras": 5.50, "chronicles": 18.00, "relic_seals": 18.00,
	"reagents": 14.00, "clockwork": 28.00, "order_gear": 22.00, "mini_procrastinator": 180.00,
	"cloth": 2.00, "brass": 1.60, "lenses": 6.00, "steel": 1.20, "fruit": 0.60, "dried_fruit": 1.60,
}

## Goods are kg (godot/krator/CARGO.md, the owner 2026-12-04). The tables below were written in units (a sack, a
## churn, a bundle): setup turns every one of them into kg by UNIT_KG. KG_M3 is the good's packed density (the cargo
## catalog's, krator/item_catalog.gd; CARGO_GOOD the catalog good it is drawn as), so a store, a cart and a caravan
## hold what their kg and m3 allow.
const UNIT_KG := {
	"barley": 25.0, "butter": 10.0, "tea_bricks": 5.0, "salt": 25.0, "yak_wool": 10.0, "bark_paper": 5.0,
	"pine_ink": 2.0, "incense": 2.0, "lamp_oil": 10.0, "timber": 40.0, "fuelwood": 20.0,
	"tsampa": 10.0, "butter_tea": 10.0, "sutras": 4.0, "chronicles": 3.0, "relic_seals": 1.0,
	"reagents": 2.0, "clockwork": 3.0, "order_gear": 5.0, "mini_procrastinator": 8.0,
	"cloth": 5.0, "brass": 2.0, "lenses": 1.0, "steel": 2.0, "fruit": 10.0, "dried_fruit": 5.0,
}
const KG_M3 := {
	"barley": 750.0, "butter": 920.0, "tea_bricks": 350.0, "salt": 1200.0, "yak_wool": 300.0, "bark_paper": 550.0,
	"pine_ink": 1080.0, "incense": 500.0, "lamp_oil": 920.0, "timber": 550.0, "fuelwood": 400.0,
	"tsampa": 600.0, "butter_tea": 950.0, "sutras": 550.0, "chronicles": 550.0, "relic_seals": 1500.0,
	"reagents": 700.0, "clockwork": 800.0, "order_gear": 600.0, "mini_procrastinator": 400.0,
	"cloth": 300.0, "brass": 4000.0, "lenses": 1200.0, "steel": 4000.0, "fruit": 450.0, "dried_fruit": 650.0,
}
const CARGO_GOOD := {
	"barley": "food", "butter": "cookingoil", "tea_bricks": "tea", "salt": "salt", "yak_wool": "wool", "bark_paper": "books",
	"pine_ink": "lacquer", "incense": "incense", "lamp_oil": "cookingoil", "timber": "timber", "fuelwood": "fuelwood",
	"tsampa": "food", "butter_tea": "cookingoil", "sutras": "books", "chronicles": "books", "relic_seals": "pearls",
	"reagents": "reagent", "clockwork": "archaeotech", "order_gear": "archaeotech", "mini_procrastinator": "archaeotech",
	"cloth": "cloth", "brass": "iron", "lenses": "glass", "steel": "iron", "fruit": "fruit", "dried_fruit": "dates",
}
## what each store holds: its containers ([kind, count, kg each, m3 each]); its cap is their sum (nothing holds more)
const STORES := {
	"caravanserai": [["warehouse bay", 16, 900.0, 1.3]],
	"granary": [["grain bin", 24, 1100.0, 1.5], ["store rack", 20, 400.0, 0.8]],
	"gardens": [["farm shed bay", 6, 700.0, 1.0]],
	"orchard": [["farm shed bay", 6, 700.0, 1.0]],
	"printing_house": [["paper press", 8, 320.0, 0.5]],
	"refectory": [["kitchen bin", 10, 800.0, 1.2]],
	"market": [["stall chest", 14, 360.0, 0.6]],
	"assembly": [["shrine chest", 6, 340.0, 0.5]],
	"restoration_halls": [["bench locker", 10, 300.0, 0.5]],
	"refectory_hall": [["serving vat", 16, 300.0, 0.4]],
	"assembly_hall": [["lamp-oil jar", 6, 60.0, 0.07], ["incense chest", 4, 30.0, 0.06], ["tea vat", 1, 1154.0, 1.049], ["meal ark", 3, 190.0, 0.173]],
	# (food served in the halls the monks keep their day in: the owner's ruling, 2026-12-13, "food in the halls")
	"debate_hall": [["tea vat", 1, 1154.0, 1.049], ["meal ark", 1, 190.0, 0.173]],
	"debate_west": [["tea vat", 1, 1154.0, 1.049], ["meal ark", 1, 190.0, 0.173]],
	# (one in each wing of the archives, every desk within 39 m of one: a single set left the far desks 100 m off)
	"library_hall": [["tea vat", 1, 1154.0, 1.049], ["meal ark", 1, 190.0, 0.173]],
	"library_west": [["tea vat", 1, 1154.0, 1.049], ["meal ark", 1, 190.0, 0.173]],
	"library_front": [["tea vat", 1, 1154.0, 1.049], ["meal ark", 1, 190.0, 0.173]],
	"library_rock_e": [["tea vat", 1, 1154.0, 1.049], ["meal ark", 2, 190.0, 0.173]],
	"library_rock_n": [["tea vat", 1, 1154.0, 1.049], ["meal ark", 1, 190.0, 0.173]],
	"library_rock_w": [["tea vat", 1, 1154.0, 1.049], ["meal ark", 1, 190.0, 0.173]],
	"wheel_hall": [["meal ark", 1, 120.0, 0.2]],
	"vault_hall": [["meal ark", 1, 120.0, 0.2]],
	"drill_hall": [["meal ark", 3, 120.0, 0.2]],
	"gardens_hall": [["meal ark", 4, 120.0, 0.2]],
	"orchard_hall": [["meal ark", 4, 120.0, 0.2]],
	# (the lay's paid food near their work: the owner's go-ahead, 2026-12-13, "lay food stalls")
	"works_stall": [["stall chest", 3, 360.0, 0.6]],
	"hostel_stall": [["stall chest", 3, 360.0, 0.6]],
}
## the serving stands in the halls, as they are drawn (ov_monastery_props.gd): each store's [the row's middle on the floor (page
## frame), its yaw (its back, local -z, to a wall), its pieces along the wall]. Butter tea in the staved vat, tsampa in the
## lidded arks; STORES counts the same pieces (their catalog size x FILL). Clear of the walks, doors and all
## the furniture, much of which has no collider (its triangles rasterised from the case's world.glb, 2026-12-26), and no desk or
## debater over 40 m from one. The Assembly Hall's stand in the Red Vestibule at its south door: its own wall has no room for
## them between the pots, banners and lamps. A porter sets his load down in front of the first row
const TEA_VAT := "xanadu_trade_vat"
const MEAL_ARK := "generic_meal_ark"
const SERVING := {
	"assembly_hall": [[Vector3(5.9, 40.0, 103.2), PI, [TEA_VAT, MEAL_ARK, MEAL_ARK, MEAL_ARK]]],
	"debate_hall": [[Vector3(33.0, 40.0, 49.0), -PI * 0.5, [TEA_VAT, MEAL_ARK]]],
	"debate_west": [[Vector3(-33.0, 40.0, 49.0), PI * 0.5, [TEA_VAT, MEAL_ARK]]],
	"library_hall": [[Vector3(55.0, 49.0, 55.7), -PI * 0.5, [TEA_VAT, MEAL_ARK]]],
	"library_west": [[Vector3(-59.9, 53.5, 54.3), -PI * 0.5, [TEA_VAT, MEAL_ARK]]],
	"library_front": [[Vector3(2.3, 49.0, 22.7), 0.0, [TEA_VAT, MEAL_ARK]]],
	"library_rock_e": [[Vector3(50.8, 53.5, 125.5), -PI * 0.5, [TEA_VAT, MEAL_ARK, MEAL_ARK]]],
	"library_rock_n": [[Vector3(-11.0, 53.5, 113.1), PI * 0.5, [TEA_VAT, MEAL_ARK]]],
	"library_rock_w": [[Vector3(-39.67, 53.5, 118.0), PI * 0.5, [TEA_VAT, MEAL_ARK]]],
}
## the stores whose stock is held in the store furniture drawn in their rooms (the interiors' sacks, casks, jars, crates,
## bins, larders, vats, kegs, chests and baskets: the exporter's `containers`): their room is what those hold, and the
## store stands in its first room (use_drawn_stores, from the sim). The rest keep the counted containers above, drawn
## nowhere yet (the caravanserai's and the market's rooms hold too little for their trade: the owner's to settle)
const DRAWN_STORES := {
	"granary": ["ward.granary-w.k0.bins", "ward.granary-w.k1.oil-tea", "ward.granary-w.k2.loft"],
	"printing_house": ["ward.printing-house.k1.loft", "ward.printing-house.k0.blocks"],
	"refectory_hall": ["wp.k1.e.kitchen", "wp.k1.oe.stores"],
	# (with the bins and sacks laid in the converted rooms, 2026-12-11: the caravanserai's store and host's room, the stalls)
	"caravanserai": ["ward.caravanserai.k0.s.store", "ward.caravanserai.k0.s.merchants", "ward.caravanserai.k1.w.host"],
	"market": ["ward.market.k0.stalls", "ward.market.k0.tea", "ward.market.k0.scribes"],
}
## what share of a store piece's box (its catalog w x h x d) its goods fill, by its kind (a cask is round, a jar narrows,
## a rack of casks has air between them); its kg the m3 at 1100 kg/m3, the most a stored good weighs packed (salt)
const FILL := [["_sack", 0.7], ["_barrel", 0.55], ["storage_jar", 0.45], ["_crate", 0.65], ["trade_bin", 0.7], ["_larder", 0.5],
	["trade_vat", 0.6], ["_keg", 0.5], ["_chest", 0.6], ["poor_store", 0.5], ["meal_ark", 0.6], ["_basket", 0.5]]
const BEAR_KG_M3 := KTownStore.BEAR_KG_M3
## a meal (kg): tsampa and butter tea, drawn by the eater where it is eaten (the refectory hall, a hall's vats, a tea house)
const MEAL := {"tsampa": 0.25, "butter_tea": 0.35}
## what a person at prayer in the assembly hall burns an hour (kg): the butter lamps and the incense
const BURN_PER_PRAYER_H := {"lamp_oil": 0.004, "incense": 0.003}
## THE REGISTRY (krator/sim/registry.json; KTownLines; RECONCILE.md "Longsong on the registry"): a works names the shared
## recipes it runs, at which station on which power, and its posts (DEPOT_DEFS `lines`); the rates, inputs and outputs are
## the registry's, gated by the Order's techs. NAMES: the registry's goods by the names Longsong's stores keep them under
const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const POLITY := "order"
const NAMES := {"grain": "barley", "tea": "tea_bricks", "paper": "bark_paper", "ink": "pine_ink", "cookingoil": "lamp_oil",
	"reagent": "reagents", "instruments": "clockwork", "butter-tea": "butter_tea", "relic-seals": "relic_seals", "dried-fruit": "dried_fruit",
	"order-gear": "order_gear", "mini-procrastinator": "mini_procrastinator"}
## the hands a works has posts for (its lines' together; the assembly's are the monks at prayer)
const CREW := {"gardens": 40.0, "orchard": 30.0, "printing_house": 40.0, "restoration_halls": 40.0, "refectory": 30.0, "assembly": 60.0}
## the share of a perishable's stock that rots each night (krator/sim/town/ktown_spoil.gd)
const SPOIL := {"fruit": 0.04, "butter_tea": 0.25, "tsampa": 0.01, "butter": 0.01, "barley": 0.003}
## the governor (krator/sim/town/ktown_govern.gd): a few days' cover, and a shelf stock kept of what is rarely used
# (tsampa and butter tea past three days' meals: the kitchens keep the Feast and the halls and stalls hold 1.6 and 2.2 t of
# them, so at the usual cover the kitchens' own bins stood empty and the porters had nothing to load)
const GOVERN := {"cover": 3.0, "least": {"tsampa": 4200.0, "butter_tea": 5400.0, "sutras": 120.0, "chronicles": 30.0, "relic_seals": 8.0, "clockwork": 20.0,
	"order_gear": 20.0, "mini_procrastinator": 8.0, "fruit": 60.0, "dried_fruit": 40.0, "fuelwood": 400.0}}
## the most the house holds of what a day's hands make far past its use (Esper's fodder)
const GOVERN_POLICY := {"fuelwood": {"max": 2600.0}, "fruit": {"max": 300.0}}
## what a caravan lands: at most this many days of what the house uses of a good past what it makes, or what its cart
## routes keep, whichever is more (Erewhon's _import_want); a good another caravan carries on is landed as far as it fits
const IMPORT_DAYS := 4.0
## a cart's bed (kg, m3) by its prototype, and what a pack beast carries (kg; its packs about 0.25 m3 each)
const CART_BED := {"hl_rep_wagon": [900.0, 2.4], "hl_rep_farm_cart": [500.0, 1.4], "scyvoi_cart_supply": [600.0, 1.6],
	"hl_rep_hand_cart": [120.0, 0.35], "xanadu_court_palanquin": [150.0, 0.4]}
const BEAST_KG := {"yak": 75.0, "mule": 90.0, "horse": 100.0}
const BEAST_M3 := 0.25
## the Order's money: Izani Talents (the trade money; the old tables' "silver" is read as Talents)
const CURRENCY := "talent"
const TREASURY := "treasury:longsong"

const PRICE_MEMORY_H := 72.0
const PRICE_MIN := 0.7
const PRICE_MAX := 1.6
const PRICE_SHORT := 1.3
const CARAVAN_HEADWAY := 5.8  # metres between animals/vehicles in file (>= 4.8 m rule)
## the one town pace (RECONCILE step 2, 2026-12-14; KGamePace), metres a game minute at 1x (they went 68 and 52: 23 and
## 17 m/s on the 72-minute day)
static var CART_SPEED_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CART_MPS)
static var CARAVAN_SPEED_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_CARAVAN_MPS)
const SLICE_MIN := 5.0

# 5 canonical trade trains arriving along the valley approach road to the Caravanserai
const CARAVAN_TRADE := {
	"xanadu_tea_train": {
		"name": "Xanadu Sultanate Tea & Oil Train",
		"period_h": 18.0, "phase_h": 2.0, "beasts": 6, "beast_proto": "yak", "cart_proto": "hl_rep_wagon",
		"in": {"tea_bricks": 24.0, "salt": 30.0, "lamp_oil": 28.0, "pine_ink": 14.0},
		"out": ["sutras", "chronicles", "yak_wool"],
	},
	"darling_paper_convoy": {
		"name": "Darling Bark-Paper & Timber Convoy",
		"period_h": 16.0, "phase_h": 6.0, "beasts": 5, "beast_proto": "mule", "cart_proto": "hl_rep_farm_cart",
		"in": {"bark_paper": 18.0, "barley": 65.0, "cloth": 6.0},
		"out": ["tsampa", "incense", "sutras"],
	},
	"highrift_salt_train": {
		"name": "High Rift Salt & Wool Train",
		"period_h": 22.0, "phase_h": 10.0, "beasts": 5, "beast_proto": "yak", "cart_proto": "scyvoi_cart_supply",
		"in": {"salt": 35.0, "yak_wool": 26.0, "butter": 28.0, "fuelwood": 30.0},
		"out": ["butter_tea", "chronicles", "tsampa"],
	},
	"order_envoy_train": {
		"name": "Order Diplomatic & Relic Envoy",
		"period_h": 24.0, "phase_h": 13.0, "beasts": 4, "beast_proto": "horse", "cart_proto": "xanadu_court_palanquin",
		"in": {"incense": 20.0, "lamp_oil": 18.0, "tea_bricks": 12.0},
		"out": ["chronicles", "relic_seals"],
	},
	"pilgrim_supply_train": {
		"name": "Oidong Valley Pilgrim Supply Train",
		"period_h": 14.0, "phase_h": 4.0, "beasts": 4, "beast_proto": "mule", "cart_proto": "hl_rep_farm_cart",
		"in": {"barley": 55.0, "butter": 20.0, "fuelwood": 25.0},
		"out": ["sutras", "incense", "dried_fruit"],
	},
	"rare_devisers_exchange": {
		"name": "Rare Devisers Artifact & Reagent Convoy (Theodiga)",
		"period_h": 28.0, "phase_h": 11.0, "beasts": 4, "beast_proto": "mule", "cart_proto": "scyvoi_cart_supply",
		"in": {"reagents": 18.0, "lamp_oil": 14.0, "brass": 12.0, "lenses": 3.0, "steel": 3.0},
		"out": ["clockwork", "chronicles", "order_gear", "relic_seals"],
	},
}

# Special event caravans: Gifts of Fealty (tribute from subordinate houses/hamlets) & Gifts of Esteem (sovereign patrons)
const SPECIAL_CARAVAN_EVENTS := {
	"gifts_of_fealty": {
		"name": "Gifts of Fealty Tribute Train",
		"kind": "fealty",
		"donors": [
			"Oidong Valley Hamlets (Shingkha & Serpo)", "Keepwell at Talia",
			"White Gills Hermitage", "Singing Gjar Outpost", "Qiblai Eighth-Order Treasury",
		],
		"period_h": 36.0, "phase_h": 8.0, "beasts": 6, "beast_proto": "yak", "cart_proto": "hl_rep_wagon",
		"in": {"barley": 80.0, "butter": 35.0, "lamp_oil": 40.0, "yak_wool": 30.0, "bark_paper": 25.0},
		"tribute_silver": 420.0,
		"news_region": "oidong_valley",
		"news_summary": "Tribute census, White Gills crossing rumours, and Qiblai eighth-order revenue share delivered in fealty.",
	},
	"gifts_of_esteem": {
		"name": "Gifts of Esteem Diplomatic Train",
		"kind": "esteem",
		"donors": [
			"Xanadu Prismatic Orders", "Yuni Geomancers (via Shingkha Lodge)",
			"Skywatch Observatory Priory", "Izani Imperial Chancery",
			"Hykkousoi Archon of Ys", "Dalab Genepriests",
		],
		"period_h": 48.0, "phase_h": 14.0, "beasts": 5, "beast_proto": "horse", "cart_proto": "xanadu_court_palanquin",
		"in": {"incense": 32.0, "pine_ink": 24.0, "tea_bricks": 30.0, "relic_seals": 6.0},
		"tribute_silver": 650.0,
		"news_region": "xanadu_prismatic",
		"news_summary": "Sovereign & Prismatic Order envoy delivered Gifts of Esteem with diplomatic dispatches and trade assurances.",
	},
}

# Printing House chapterhouse dispatch destinations (ROOMS.md §2.2 + Qiblai)
const CHAPTERHOUSE_CRATES := ["Yuni", "Iziz", "Dalab", "Ys", "Verge", "Keepwell", "Qiblai"]

# Economic depots & workshops in the monastery's page frame
const DEPOT_DEFS := {
	"caravanserai": {"name": "The Caravanserai", "kind": "serai", "pos": Vector3(148.0, -7.5, -172.0), "bay": Vector3(140.0, -7.5, -162.0), "cap": 900.0},
	"serai_cart_yard": {"name": "Caravanserai Cart Yard", "kind": "yard", "pos": Vector3(132.0, -7.5, -186.0), "bay": Vector3(132.0, -7.5, -186.0), "cap": 0.0},
	"granary": {"name": "The Great Granary & Stores", "kind": "store", "pos": Vector3(58.0, -7.5, -126.0), "bay": Vector3(52.0, -7.5, -138.0), "cap": 1400.0},
	"gardens": {"name": "The Kitchen Gardens", "kind": "farm", "pos": Vector3(146.0, -7.5, -28.0), "bay": Vector3(128.0, -7.5, -42.0), "cap": 450.0,
		"outdoor": true, "lines": [["grain_field", 40, "field", "hand"]]},
	"orchard": {"name": "The Ward's Orchard", "kind": "farm", "pos": Vector3(-146.0, -7.5, -28.0), "bay": Vector3(-126.0, -7.5, -44.0), "cap": 400.0,
		# (its trees' fruit, dried on its racks for the pilgrims' road, and the kitchens' firewood)
		"outdoor": true, "lines": [["orchard", 16, "field", "hand"], ["dried_fruit", 4, "drying_rack", "hand"], ["fuelwood", 10, "field", "hand"]]},
	"printing_house": {"name": "The Printing House & Scriptorium", "kind": "workshop", "pos": Vector3(-152.0, -7.5, -134.0), "bay": Vector3(-136.0, -7.5, -134.0), "cap": 500.0,
		# the presses print the sutras; the scribes copy the chronicles by hand, eighty hours a kilo
		"lines": [["books_print", 14, "print_press", "hand", {"books": "sutras"}], ["books_scribe", 26, "scribe_desk", "hand", {"books": "chronicles"}]]},
	"refectory": {"name": "The Refectory Kitchens", "kind": "workshop", "pos": Vector3(36.0, -4.5, -68.0), "bay": Vector3(28.0, -4.5, -72.0), "cap": 600.0,
		"lines": [["tsampa", 20, "kitchen", "hand"], ["butter_tea", 10, "chai_kitchen", "hand"]]},
	"market": {"name": "The Ward Market & Tea Houses", "kind": "market", "pos": Vector3(84.0, -7.5, -88.0), "bay": Vector3(72.0, -7.5, -94.0), "cap": 550.0},
	"assembly": {"name": "The Great Assembly & Shrines", "kind": "temple", "pos": Vector3(0.0, -7.5, -18.0), "bay": Vector3(12.0, -7.5, -24.0), "cap": 300.0},   # (its seals are cut at the Restoration Halls' bench now)
	# the serving stores where the food is eaten and the lamps burn, up on the rock (the refectory and the Great Assembly
	# Hall, the sim's places): the porters carry their stock up from the kitchens and the shrine store in the ward
	"refectory_hall": {"name": "The Refectory's serving vats", "kind": "hall", "pos": Vector3(40.0, 40.0, 40.0), "bay": Vector3(40.0, 40.0, 40.0), "cap": 0.0},
	"assembly_hall": {"name": "The Assembly Hall's lamps, censers and serving vat", "kind": "hall", "pos": Vector3(0.0, 40.0, 82.0), "bay": Vector3(0.0, 40.0, 82.0), "cap": 0.0},
	"debate_hall": {"name": "The Debate Court's serving vat, east arcade", "kind": "hall", "pos": Vector3(0.0, 40.0, 52.0), "bay": Vector3(0.0, 40.0, 52.0), "cap": 0.0},
	"debate_west": {"name": "The Debate Court's serving vat, west arcade", "kind": "hall", "pos": Vector3(0.0, 40.0, 52.0), "bay": Vector3(0.0, 40.0, 52.0), "cap": 0.0},
	"library_hall": {"name": "The archives' serving vat, east wing", "kind": "hall", "pos": Vector3(43.2, 49.0, 46.2), "bay": Vector3(43.2, 49.0, 46.2), "cap": 0.0},
	"library_west": {"name": "The archives' serving vat, west wing", "kind": "hall", "pos": Vector3(-65.1, 53.5, 51.9), "bay": Vector3(-65.1, 53.5, 51.9), "cap": 0.0},
	"library_front": {"name": "The archives' serving vat, front range", "kind": "hall", "pos": Vector3(-9.6, 49.0, 26.4), "bay": Vector3(-9.6, 49.0, 26.4), "cap": 0.0},
	"library_rock_e": {"name": "The archives' serving vat, the rock's east stacks", "kind": "hall", "pos": Vector3(48.4, 53.5, 119.1), "bay": Vector3(48.4, 53.5, 119.1), "cap": 0.0},
	"library_rock_n": {"name": "The archives' serving vat, the rock's reading room", "kind": "hall", "pos": Vector3(-5.1, 53.5, 131.9), "bay": Vector3(-5.1, 53.5, 131.9), "cap": 0.0},
	"library_rock_w": {"name": "The archives' serving vat, the rock's west stacks", "kind": "hall", "pos": Vector3(-45.4, 53.5, 113.9), "bay": Vector3(-45.4, 53.5, 113.9), "cap": 0.0},
	"wheel_hall": {"name": "The wheel-keepers' meal ark", "kind": "hall", "pos": Vector3(0.0, -62.0, 145.0), "bay": Vector3(0.0, -62.0, 145.0), "cap": 0.0},
	"vault_hall": {"name": "The Vault-keepers' meal ark", "kind": "hall", "pos": Vector3(-16.0, -14.0, 88.0), "bay": Vector3(-16.0, -14.0, 88.0), "cap": 0.0},
	"drill_hall": {"name": "The drill ground's meal arks", "kind": "hall", "pos": Vector3(-52.0, -1.5, -30.0), "bay": Vector3(-52.0, -1.5, -30.0), "cap": 0.0},
	"gardens_hall": {"name": "The gardens' meal arks", "kind": "hall", "pos": Vector3(148.0, -1.5, -22.0), "bay": Vector3(148.0, -1.5, -22.0), "cap": 0.0},
	"orchard_hall": {"name": "The orchard's meal arks", "kind": "hall", "pos": Vector3(-152.0, -1.5, -22.0), "bay": Vector3(-152.0, -1.5, -22.0), "cap": 0.0},
	"works_stall": {"name": "The tea stall by the workshops", "kind": "hall", "pos": Vector3(-136.0, -7.5, -126.0), "bay": Vector3(-136.0, -7.5, -126.0), "cap": 0.0},
	"hostel_stall": {"name": "The pilgrims' hostel's tea stall", "kind": "hall", "pos": Vector3(84.0, -7.5, -178.0), "bay": Vector3(84.0, -7.5, -178.0), "cap": 0.0},
	# Light, highly skilled artisanal craftsmanship (no heavy industry): clockwork, operative gear, & finicky mini-procrastinators
	"restoration_halls": {"name": "Restoration Halls & Artisans' Bench", "kind": "artisan", "pos": Vector3(-119.5, -4.0, -62.0), "bay": Vector3(-111.0, -4.5, -66.0), "cap": 280.0,
		"lines": [["instruments", 20, "clock_bench", "hand"], ["order_gear", 10, "tailor_bench", "hand"], ["relic_seals", 6, "goldsmith_bench", "hand"],
			["mini_procrastinator", 4, "clock_bench", "hand"]]},
}

# Waypoints along the valley approach road & ward avenues (page frame)
const GATE_Z := -196.0               # the Great Gate on the approach road
const APPROACH_ROAD := [
	Vector3(0.0, -7.5, -340.0),
	Vector3(0.0, -7.5, -275.0),
	Vector3(0.0, -7.5, -225.0),
	Vector3(0.0, -7.5, -196.0), # Great Gate
	Vector3(24.0, -7.5, -184.0),
	Vector3(82.0, -7.5, -176.0),
	Vector3(140.0, -7.5, -170.0), # Caravanserai dock
]

var monastery: RefCounted = null
var root: Node3D = null
var depots := {}        # id -> Dictionary (stock, cap, pos, bay, kind, ...)
var prices := {}        # good -> float
var stock_ema := {}     # good -> float
var ledger := {}        # opening, made, imported, exported, consumed, spoiled
var money := {"treasury": 2400.0, "opening": 2400.0, "revenue": 0.0, "expense": 0.0}   # a mirror of the accounts, for the HUD
var kmoney: RefCounted = null      # the accounts (krator/items/kmoney.gd): the Order's treasury, the tea houses' till, the purses
var books: RefCounted = null       # the goods books by the day (ktown_books.gd)
var governor: RefCounted = null    # ktown_govern.gd
var gov_k: Dictionary = {}         # line id (depot#line) -> the governor's multiplier
var govern_enabled := true
var spoil_enabled := true
var staff_fn: Callable = Callable()     # (depot id) -> people at work there now (the people's sim); unset: full crews
var carter_fn: Callable = Callable()    # (cart idx) -> its carter is with it and on shift; unset: always
var open_fn: Callable = Callable()      # (point) -> the nearest open ground to it, if it is inside a building; unset: itself
var route_fn: Callable = Callable()     # (from, to) -> [points] a cart's way over the ward's open ground; unset: a midpoint
var carried_fn: Callable = Callable()   # () -> {good: kg} the porters carry now (counted in the holdings)
var _next_hour_min := -1.0
var player_inv: RefCounted = null
var _shop: Dictionary = {}
var _last_day_seen := -1
var carts: Array = []     # the carts, each a carrier on the book (KTownCarry.carrier "cart": its bed's kg and m3; `load` its cargo)
var book := KTownCarry.book()   # the carts' order book (KTownCarry, RECONCILE.md step 7b): a want a route's load, claimed by one cart
var caravans: Array = []
var clock_min := 780.0  # starts at 13:00 day 0
var _slice_acc := 0.0
var _vloader: RefCounted = null
var ops_wing: Node3D = null # optional ov_monastery_ops.gd receiver for caravan news & special events
var special_event_log: Array = []
var info_trade_log: Array = []
var qiblai_remit_accum_h := 0.0
var _t_open := 0.0        # the minute the books opened (the first advance)
var works_short := {}   # good -> kg the works wanted and had not
var _crate_seq := 0

var metrics := {
	"loaded": false,
	"goods_count": 0,
	"depots": 0,
	"carts": 0,
	"carts_waiting_serai": 0,
	"caravans_active": 0,
	"caravan_arrivals": 0,
	"caravan_trades": 0,
	"caravan_departures": 0,
	"gifts_of_fealty_received": 0,
	"gifts_of_esteem_received": 0,
	"qiblai_revenue_shares": 0,
	"qiblai_silver_received": 0.0,
	"info_trades_completed": 0,
	"expeditions_outfitted": 0,
	"chapterhouse_crates_sent": 0,
	"line_diag": {}, "batches": {}, "held_out": {},   # (KTownLines.run; the goods that came out of their hold)
	"clockwork_crafted": 0.0,
	"order_gear_crafted": 0.0,
	"mini_procrastinators_crafted": 0.0,
	"sutras_printed": 0.0,
	"chronicles_printed": 0.0,
	"meals_served": 0.0,
	"ledger_res": 0.0,
	"treasury_res": 0.0,
	"min_veh_sep": 999.0,
	"box_vehicles_vis": 0,
}


func setup(p_monastery: RefCounted, start_hour: float = 13.0) -> bool:
	monastery = p_monastery
	if monastery == null or monastery.get("node") == null:
		return false
	root = Node3D.new()
	root.name = "MonasteryEconomy"
	(monastery.get("node") as Node3D).add_child(root)
	clock_min = start_hour * 60.0
	kmoney = KMoney.new({CURRENCY: {"name": "Izani Talent", "talent": 1.0}})
	kmoney.account({"id": TREASURY, "owner": "order:historians", "kind": "treasury", "currency": CURRENCY, "settlement": "longsong",
		"name": "the Order of Historians' treasury at Longsong"})
	kmoney.account({"id": "till:longsong_tea", "owner": "order:historians", "owned_by": TREASURY, "kind": "workplace",
		"currency": CURRENCY, "settlement": "longsong", "name": "the tea houses' till"})
	kmoney.mint(TREASURY, int(round(float(money["opening"]) * KMoney.MINOR)), "opening")
	kmoney.account({"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "name": "your purse"})
	kmoney.mint("player", int(round(PLAYER_PURSE_T * KMoney.MINOR)), "opening")
	var specs := {}
	for g0: String in ALL_GOODS:
		specs["longsong_" + g0] = {"label": g0.capitalize(), "unit_kg": 1.0, "food": g0 in ["barley", "butter", "tsampa", "butter_tea", "tea_bricks", "salt"], "stack": 50}
	KItems.register_goods(specs)
	books = KTownBooks.new()
	governor = KTownGovern.new(GOVERN)

	_init_depots_and_stocks()
	_init_prices_and_ledger()
	_load_vehicle_prototypes()
	_spawn_carts()
	_spawn_initial_caravans()

	metrics["loaded"] = true
	metrics["goods_count"] = ALL_GOODS.size()
	metrics["depots"] = depots.size()
	metrics["carts"] = carts.size()
	_refresh_vehicle_visuals()
	return true


var _reg: RefCounted = null


func _init_depots_and_stocks() -> void:
	for id: String in DEPOT_DEFS.keys():
		var d: Dictionary = (DEPOT_DEFS[id] as Dictionary).duplicate(true)
		var stk := {}
		for g: String in ALL_GOODS:
			stk[g] = 0.0
		d["id"] = id
		d["stock"] = stk
		var ckg := 0.0
		var cm3 := 0.0
		for c_v: Variant in (STORES.get(id, []) as Array):
			ckg += float(c_v[1]) * float(c_v[2])
			cm3 += float(c_v[1]) * float(c_v[3])
		d["containers"] = (STORES.get(id, []) as Array).duplicate(true)
		d["cap_kg"] = ckg
		d["cap_m3"] = cm3
		d["hold"] = []
		if SERVING.has(id):
			var row: Array = (SERVING[id] as Array)[0]
			var front := (row[0] as Vector3) + Basis(Vector3.UP, float(row[1])) * Vector3(0.0, 0.0, 1.0)
			d["pos"] = front
			d["bay"] = front
			d["drawn"] = 0
			for r_v: Variant in (SERVING[id] as Array):
				d["drawn"] = int(d["drawn"]) + ((r_v as Array)[2] as Array).size()
		var specs: Array = d.get("lines", [])
		d["lines"] = []
		if not specs.is_empty():
			if _reg == null:
				_reg = KTownRegistry.shared()
			var got: Dictionary = KTownLines.place(_reg, {"region": POLITY, "techs": _reg.call("techs", POLITY)}, specs, NAMES)
			d["lines"] = got["lines"]
			for why: String in got["refused"]:
				push_warning("longsong: %s cannot run %s" % [id, why])
				metrics["gate_refused"] = (metrics.get("gate_refused", []) as Array) + ["%s:%s" % [id, why]]
		depots[id] = d

	# Seed realistic initial monastery holdings
	var seed_map := {
		"granary": {"barley": 240.0, "butter": 90.0, "tea_bricks": 75.0, "salt": 110.0, "lamp_oil": 85.0, "fuelwood": 60.0, "yak_wool": 60.0},
		"printing_house": {"bark_paper": 80.0, "pine_ink": 30.0, "cloth": 4.0, "sutras": 32.0, "chronicles": 12.0},
		"refectory": {"barley": 60.0, "butter": 32.0, "tea_bricks": 24.0, "salt": 18.0, "fuelwood": 30.0, "tsampa": 70.0, "butter_tea": 55.0},
		"market": {"tsampa": 45.0, "butter_tea": 35.0, "incense": 28.0, "sutras": 16.0, "yak_wool": 22.0, "salt": 24.0},
		"caravanserai": {"barley": 50.0, "tea_bricks": 30.0, "salt": 30.0, "sutras": 20.0, "chronicles": 8.0, "yak_wool": 30.0, "bark_paper": 24.0},
		"assembly": {"incense": 40.0, "lamp_oil": 45.0, "relic_seals": 14.0},
		"restoration_halls": {"cloth": 12.0, "brass": 12.0, "lenses": 3.0, "steel": 2.0, "incense": 4.0, "reagents": 28.0, "relic_seals": 8.0, "clockwork": 10.0, "order_gear": 8.0, "mini_procrastinator": 1.0},
		"gardens": {"barley": 30.0},
		"orchard": {"fruit": 10.0, "dried_fruit": 6.0, "fuelwood": 30.0},
	}
	for pid: String in seed_map.keys():
		var stk: Dictionary = (depots[pid] as Dictionary)["stock"]
		var sm: Dictionary = seed_map[pid]
		for g: String in sm.keys():
			stk[g] = float(sm[g]) * float(UNIT_KG[g])
	# the serving stores start with a sitting's food and a day's lamp oil and incense
	(depots["refectory_hall"]["stock"] as Dictionary)["tsampa"] = 600.0
	(depots["refectory_hall"]["stock"] as Dictionary)["butter_tea"] = 800.0
	(depots["assembly_hall"]["stock"] as Dictionary)["lamp_oil"] = 30.0
	(depots["assembly_hall"]["stock"] as Dictionary)["incense"] = 24.0
	for hs: Array in [["assembly_hall", 250.0, 330.0], ["debate_hall", 90.0, 120.0], ["debate_west", 90.0, 120.0], ["library_hall", 60.0, 80.0],
			["library_west", 80.0, 107.0], ["library_front", 30.0, 40.0], ["library_rock_e", 110.0, 146.0],
			["library_rock_n", 80.0, 107.0], ["library_rock_w", 80.0, 107.0],
			["wheel_hall", 20.0, 28.0], ["vault_hall", 20.0, 28.0], ["drill_hall", 70.0, 98.0], ["gardens_hall", 40.0, 56.0],
			["orchard_hall", 40.0, 56.0], ["works_stall", 40.0, 56.0], ["hostel_stall", 60.0, 84.0]]:
		(depots[hs[0]]["stock"] as Dictionary)["tsampa"] = float(hs[1])
		(depots[hs[0]]["stock"] as Dictionary)["butter_tea"] = float(hs[2])


func _init_prices_and_ledger() -> void:
	var holdings := get_total_holdings()
	ledger = {"opening": {}, "made": {}, "imported": {}, "exported": {}, "consumed": {}, "spoiled": {}}
	for g: String in ALL_GOODS:
		var h := float(holdings[g])
		(ledger["opening"] as Dictionary)[g] = h
		(ledger["made"] as Dictionary)[g] = 0.0
		(ledger["imported"] as Dictionary)[g] = 0.0
		(ledger["exported"] as Dictionary)[g] = 0.0
		(ledger["consumed"] as Dictionary)[g] = 0.0
		(ledger["spoiled"] as Dictionary)[g] = 0.0
		prices[g] = float(BASE_PRICE[g]) / float(UNIT_KG[g])   # a kg's price
		stock_ema[g] = maxf(10.0, h)
	ledger["used"] = {}    # what people used (ate, burned, took away on expeditions): the books' "used", apart from inputs
	ledger["short"] = {}   # what they wanted and did not get
	for g2: String in ALL_GOODS:
		ledger["used"][g2] = 0.0
		ledger["short"][g2] = 0.0
	books.rebase(_books_totals())


func _load_vehicle_prototypes() -> void:
	_vloader = VehiclesLoader.new()
	_vloader.bevel = false
	_vloader.only_protos = {
		"fauna:yak#0": true,
		"fauna:mule#0": true,
		"fauna:horse#0": true,
		"carts-sleds:hl_rep_wagon#0": true,
		"carts-sleds:hl_rep_farm_cart#0": true,
		"carts-sleds:hl_rep_hand_cart#0": true,
		"carts-sleds:scyvoi_cart_supply#0": true,
		"carts-sleds:xanadu_court_palanquin#0": true,
	}
	_vloader.ensure_collection("fauna")
	_vloader.ensure_collection("carts-sleds")


func _make_vehicle_node(col: String, key: String, label: String) -> Node3D:
	var holder := Node3D.new()
	holder.name = label
	if _vloader != null:
		var proto: Dictionary = _vloader.call("get_proto", col, key, 0)
		if not proto.is_empty():
			var surfs: Array = proto.get("surfaces", [])
			for i in range(surfs.size()):
				var s: Dictionary = surfs[i]
				var mesh: Mesh = s.get("mesh") as Mesh
				if mesh == null:
					continue
				var mi := MeshInstance3D.new()
				mi.mesh = mesh
				var mat: Material = s.get("material") as Material
				if mat != null:
					mi.material_override = mat
				holder.add_child(mi)
	root.add_child(holder)
	return holder


func _spawn_carts() -> void:
	# 6 local hauling carts; index 4 is the hand cart (stays near Printing House, as in Skywatch)
	var specs := [
		{"id": "cart_0", "proto": "hl_rep_wagon", "home": "granary", "cap": 24.0, "hand": false},
		{"id": "cart_1", "proto": "hl_rep_farm_cart", "home": "gardens", "cap": 18.0, "hand": false},
		{"id": "cart_2", "proto": "hl_rep_farm_cart", "home": "orchard", "cap": 18.0, "hand": false},
		{"id": "cart_3", "proto": "scyvoi_cart_supply", "home": "market", "cap": 20.0, "hand": false},
		{"id": "cart_4", "proto": "hl_rep_hand_cart", "home": "printing_house", "cap": 10.0, "hand": true},
		{"id": "cart_5", "proto": "hl_rep_wagon", "home": "caravanserai", "cap": 24.0, "hand": false},
	]
	for i in range(specs.size()):
		var sp: Dictionary = specs[i]
		var wait_bay := _cart_wait_bay(i, bool(sp["hand"]))
		var node := _make_vehicle_node("carts-sleds", str(sp["proto"]), "LocalCart_%d" % i)
		node.position = wait_bay
		var cargo := {}
		for g: String in ALL_GOODS:
			cargo[g] = 0.0
		var bed: Array = CART_BED.get(str(sp["proto"]), [500.0, 1.4])
		# a carrier on the book: its bed by mass and volume; the hand cart takes only loads to or from the printing house
		var ct := KTownCarry.carrier("cart", str(sp["id"]), {"cap_kg": float(bed[0]), "cap_m3": float(bed[1]),
			"ports": ["printing_house"] if bool(sp["hand"]) else []})
		ct.merge({
			"idx": i, "proto": str(sp["proto"]), "home": str(sp["home"]),
			"cap": float(bed[0]), "hand": bool(sp["hand"]), "node": node,
			"state": "idle_serai" if not bool(sp["hand"]) else "idle_home",
			"at_place": "serai_cart_yard" if not bool(sp["hand"]) else "printing_house",
			"src": "", "dst": "", "good": "", "qty": 0.0, "cargo": cargo, "want": "",
			"route": [wait_bay], "route_len": 0.0, "depart_min": clock_min, "arrive_min": clock_min,
			"pos": wait_bay, "yaw": 0.0,
		}, true)
		ct["load"] = cargo
		carts.append(ct)


func _cart_wait_bay(idx: int, is_hand: bool) -> Vector3:
	var v := Vector3(-136.0, -7.5, -138.0) if is_hand else Vector3(122.0 + float(idx) * 6.5, -7.5, -188.0)
	# (Dedicated Caravanserai Cart Yard bays spaced 6.5 m apart (>= 4.8 m headway); the yard's line runs through the
	# stables, so a bay inside a building stands on the open ground nearest it)
	return open_fn.call(v) if open_fn.is_valid() else v


func _spawn_initial_caravans() -> void:
	# Spawn 2 active caravans on the approach road immediately so the valley feels alive on frame 1
	var keys := CARAVAN_TRADE.keys()
	for i in range(keys.size()):
		var cid := str(keys[i])
		var spec: Dictionary = CARAVAN_TRADE[cid]
		var animals: Array = []
		var n_b := int(spec["beasts"])
		for b in range(n_b):
			var col := "carts-sleds" if b == n_b - 1 else "fauna"
			var pkey := str(spec["cart_proto"]) if b == n_b - 1 else str(spec["beast_proto"])
			var nd := _make_vehicle_node(col, pkey, "Caravan_%s_%d" % [cid, b])
			nd.visible = false
			animals.append(nd)
		var state := "approach" if i == 0 else ("docked" if i == 1 else "away")
		var start_m := clock_min - (8.0 if i == 0 else 25.0)
		var cv := {
			"id": cid, "name": str(spec["name"]), "spec": spec, "lane": i, "special": "",
			"state": state, "state_min": start_m, "next_min": clock_min + float(spec["phase_h"]) * 60.0,
			"traded": false, "animals": animals, "positions": [],
		}
		caravans.append(cv)
		if state == "docked":
			metrics["caravan_arrivals"] = int(metrics["caravan_arrivals"]) + 1

	# Register the two special event caravans (Gifts of Fealty & Gifts of Esteem)
	var sp_idx := keys.size()
	for ev_id: String in SPECIAL_CARAVAN_EVENTS.keys():
		var spec: Dictionary = SPECIAL_CARAVAN_EVENTS[ev_id]
		var animals: Array = []
		var n_b := int(spec["beasts"])
		for b in range(n_b):
			var col := "carts-sleds" if b == n_b - 1 else "fauna"
			var pkey := str(spec["cart_proto"]) if b == n_b - 1 else str(spec["beast_proto"])
			var nd := _make_vehicle_node(col, pkey, "SpecialCaravan_%s_%d" % [ev_id, b])
			nd.visible = false
			animals.append(nd)
		caravans.append({
			"id": ev_id, "name": str(spec["name"]), "spec": spec, "lane": sp_idx, "special": str(spec["kind"]),
			"donor_idx": 0, "state": "away", "state_min": clock_min,
			"next_min": clock_min + float(spec["phase_h"]) * 60.0,
			"traded": false, "animals": animals, "positions": [],
		})
		sp_idx += 1


## Trigger a Gifts of Fealty or Gifts of Esteem special event caravan immediately (starts approaching on the road)
func trigger_special_caravan(event_id: String) -> bool:
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["id"]) == event_id:
			cv["state"] = "approach"
			cv["state_min"] = clock_min
			cv["traded"] = false
			return true
	return false


func step(dt_sec: float, sim_min_per_sec: float = 0.5) -> void:
	if not bool(metrics["loaded"]) or dt_sec <= 0.0:
		return
	advance_to(clock_min + dt_sec * sim_min_per_sec)


## Advance economic production, consumption, carts & caravans by `hours` (for headless tests & time skips)
func advance_hours(hours: float) -> void:
	advance_to(clock_min + hours * 60.0)


## the economy to the minute `to` of the one clock (the people's sim drives it: ov_monastery_sim.gd): the slices of
## production, the hour's books and governor, the night's spoilage, the carts and caravans, a minute at a time
func advance_to(to: float) -> void:
	if not bool(metrics["loaded"]):
		return
	if _next_hour_min < 0.0:
		_next_hour_min = (floorf(clock_min / 60.0) + 1.0) * 60.0
		_last_day_seen = int(floorf(clock_min / 1440.0))
		_t_open = clock_min
	while clock_min < to - 1e-6:
		var nxt := minf(to, floorf(clock_min + 1.0))
		if nxt <= clock_min:
			nxt = minf(to, clock_min + 1.0)
		var dm := nxt - clock_min
		clock_min = nxt
		_slice_acc += dm
		while _slice_acc >= SLICE_MIN - 1e-9:
			_slice_acc -= SLICE_MIN
			_step_economy_slice(SLICE_MIN)
		_step_carts()
		_step_caravans()
		var dday := int(floorf(clock_min / 1440.0))
		if dday != _last_day_seen:
			_last_day_seen = dday
			if spoil_enabled:
				_spoil_night()
		if clock_min >= _next_hour_min:
			_next_hour_min += 60.0
			_hourly()
	_refresh_vehicle_visuals()


func _books_totals() -> Dictionary:
	return {"made": ledger["made"], "used": ledger["used"], "short": ledger["short"], "exported": ledger["exported"],
		"imported": ledger["imported"], "spoiled": ledger["spoiled"]}


func _hourly() -> void:
	books.observe(clock_min, _books_totals())
	if not govern_enabled:
		return
	# (each line by itself, "depot#line": the presses and the scribes share a house, not a rate)
	var works := {}
	for pid: String in depots:
		var ls: Array = (depots[pid] as Dictionary)["lines"]
		for i in range(ls.size()):
			var rc: Dictionary = (ls[i] as Dictionary)["rc"]
			var nom: float = float((ls[i] as Dictionary)["nominal"])
			var w := {"in": {}, "out": {}}
			for side: String in ["in", "out"]:
				var goods: Dictionary = rc[side] if side == "out" else KTownWork.pick_inputs(rc["in"], {})
				for g0: String in goods:
					w[side][g0] = float(goods[g0]) * nom
			works["%s#%d" % [pid, i]] = w
	var view := KTownLines.govern_view(works)
	var pos := get_total_holdings()
	gov_k = governor.look(clock_min, books, view[0], view[1], func(g: Variant) -> float: return float(pos.get(g, 0.0)), GOVERN_POLICY)


func _spoil_night() -> void:
	var stores: Array = []
	for pid: String in depots.keys():
		stores.append((depots[pid] as Dictionary)["stock"])
	var rot: Dictionary = KTownSpoil.night(stores, SPOIL, {"whole": false})
	for g: Variant in rot:
		ledger["spoiled"][g] = float((ledger["spoiled"] as Dictionary).get(g, 0.0)) + float(rot[g])


## what a store holds, in kg and m3, and the room it has for a good (kg)
func held(pid: String) -> Vector2:
	return KTownLines.held(depots[pid], KG_M3)   # (with what waits in its vats and drying racks)


func room_for(pid: String, g: String) -> float:
	var hv := KTownWork.hold_held((depots[pid] as Dictionary).get("hold", []), KG_M3)
	return maxf(0.0, KTownStore.room_for(depots[pid], g, KG_M3) - maxf(hv.x, hv.y * float(KG_M3[g])))


## the hands at a works now (the people's sim); with none to ask, every post filled
func _hands(pid: String) -> int:
	if not staff_fn.is_valid():
		return int(CREW.get(pid, 0.0))
	return mini(int(staff_fn.call(pid)), int(CREW.get(pid, 0.0)))


func _book_made(made: Dictionary) -> void:
	for g: String in made:
		if g != "water":
			_book("made", g, float(made[g]))


func _book(kind: String, g: String, n: float) -> void:
	ledger[kind][g] = float((ledger[kind] as Dictionary).get(g, 0.0)) + n


func _step_economy_slice(dt_min: float) -> void:
	var dt_h := dt_min / 60.0
	# 1. The works' lines on the registry (KTownLines.run), by the crew at work there (nobody: nothing), at the governor's
	#    rate, on the inputs in their stores and into the room their containers have; first what has waited out its hold (the
	#    books' glue and ink dry a day, the fruit four on the racks)
	var now_h := clock_min / 60.0
	var h := fposmod(now_h, 24.0)
	var stock := get_total_holdings()
	var left := {}
	for gp: String in GOVERN_POLICY:
		left[gp] = maxf(0.0, float(GOVERN_POLICY[gp]["max"]) - float(stock.get(gp, 0.0)))
	for pid: String in depots:
		var d: Dictionary = depots[pid]
		if (d["lines"] as Array).is_empty():
			continue
		var due := KTownLines.come_due(d, now_h)
		_book_made(due)
		for gd: String in due:
			(metrics["held_out"] as Dictionary)[gd] = float((metrics["held_out"] as Dictionary).get(gd, 0.0)) + float(due[gd])
		var hands := _hands(pid)
		if hands <= 0:
			continue
		var out_d: bool = bool(d.get("outdoor", false))
		var r: Dictionary = KTownLines.run(d, hands, {"now_h": now_h, "dt_h": dt_h, "table": _reg.call("table"), "dens": KG_M3, "left": left,
			"k": func(li: int) -> float: return float(gov_k.get("%s#%d" % [pid, li], 1.0)) if govern_enabled else 1.0,
			"space": {"indoor": not out_d, "windows": 0 if out_d else 1, "light": not out_d, "night": out_d and (h < 6.0 or h >= 19.0)},
			"short": works_short, "diag": metrics["line_diag"], "batches": metrics["batches"]})
		_book_made(r["made"])
		for gu: String in r["used"]:
			if gu != "water":
				_book("consumed", gu, float(r["used"][gu]))
	# (what the presses and benches have worked, kg, the day's drying not waited for)
	var nb: Dictionary = metrics["batches"]
	for mk: Array in [["sutras_printed", "books_print"], ["chronicles_printed", "books_scribe"], ["clockwork_crafted", "instruments"],
			["order_gear_crafted", "order_gear"], ["mini_procrastinators_crafted", "mini_procrastinator"]]:
		metrics[mk[0]] = float(nb.get(mk[1], 0.0))

	# 2. Food is eaten by the eaters (serve_meal), the lamps burned by those at prayer (burn_for_prayer): the people's
	#    sim draws them where they are. Without a people's sim, the old flat draw stands in
	if not staff_fn.is_valid():
		for i2 in range(int(round(dt_h * 400.0))):
			serve_meal("refectory_hall")

	# 3. Dynamic Scarcity Pricing (72 h EMA memory, matching Skywatch)
	var holdings := get_total_holdings()
	var alpha := clampf(dt_h / PRICE_MEMORY_H, 0.0, 0.25)
	for g: String in ALL_GOODS:
		var hq := float(holdings[g])
		stock_ema[g] = lerpf(float(stock_ema[g]), maxf(5.0, hq), alpha)
		var ratio := clampf(float(stock_ema[g]) / maxf(1.0, hq), PRICE_MIN, PRICE_MAX)
		prices[g] = float(BASE_PRICE[g]) / float(UNIT_KG[g]) * ratio

	# 4. Qiblai 8-Orders Revenue Share (the Order of Historians is one of the 8 Orders of Qiblai; remitted every 12 h)
	qiblai_remit_accum_h += dt_h
	if qiblai_remit_accum_h >= 12.0:
		qiblai_remit_accum_h -= 12.0
		var share := 185.0
		cash_in(share, "qiblai remittance")
		metrics["qiblai_revenue_shares"] = int(metrics["qiblai_revenue_shares"]) + 1
		metrics["qiblai_silver_received"] = float(metrics["qiblai_silver_received"]) + share
		if ops_wing != null and ops_wing.has_method("ingest_qiblai_remittance"):
			ops_wing.call("ingest_qiblai_remittance", share)

	# 5. Dispatch idle carts
	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		if str(ct["state"]) in ["idle_serai", "idle_home"]:
			_dispatch_idle_cart(ct)


## money from outside into the Order's treasury (Talents), and out of it to outside
func cash_in(talents: float, why: String) -> void:
	var n := int(round(talents * KMoney.MINOR))
	if n <= 0:
		return
	kmoney.mint(TREASURY, n, why)
	money["revenue"] = float(money["revenue"]) + float(n) / KMoney.MINOR
	money["treasury"] = float(kmoney.balance(TREASURY)) / KMoney.MINOR


func cash_out(talents: float, why: String) -> float:
	var n := mini(int(round(talents * KMoney.MINOR)), kmoney.balance(TREASURY))
	if n <= 0:
		return 0.0
	kmoney.burn(TREASURY, n, why)
	money["expense"] = float(money["expense"]) + float(n) / KMoney.MINOR
	money["treasury"] = float(kmoney.balance(TREASURY)) / KMoney.MINOR
	return float(n) / KMoney.MINOR


## a meal drawn from a serving store by the one who eats it there: -> true if it was served (the tsampa there), else
## the shortfall is booked short
func serve_meal(pid: String) -> bool:
	var stk: Dictionary = (depots[pid] as Dictionary)["stock"]
	if float(stk.get("tsampa", 0.0)) < float(MEAL["tsampa"]) - 1e-9:
		for g: String in MEAL:
			_book("short", g, float(MEAL[g]))
		return false
	for g2: String in MEAL:
		var want := float(MEAL[g2])
		var got := minf(want, float(stk[g2]))
		stk[g2] = float(stk[g2]) - got
		_book("consumed", g2, got)
		_book("used", g2, got)
		if got < want:
			_book("short", g2, want - got)
	metrics["meals_served"] = float(metrics["meals_served"]) + 1.0
	return true


## the lamps and incense burned in the assembly hall for `person_hours` at prayer there
func burn_for_prayer(person_hours: float) -> void:
	var stk: Dictionary = (depots["assembly_hall"] as Dictionary)["stock"]
	for g: String in BURN_PER_PRAYER_H:
		var want := float(BURN_PER_PRAYER_H[g]) * person_hours
		var got := minf(want, float(stk[g]))
		stk[g] = float(stk[g]) - got
		_book("consumed", g, got)
		_book("used", g, got)
		if got < want:
			_book("short", g, want - got)


## a porter's or carrier's hand-over: take up to kg of a good from a store (-> what it got), put kg into one (-> what
## fitted). Neither is booked: the goods only change hands (the carrier holds them between, counted by carried_fn)
func take(pid: String, g: String, kg: float) -> float:
	return KTownStore.take(depots[pid], g, kg)


func put(pid: String, g: String, kg: float) -> float:
	return KTownStore.put(depots[pid], g, minf(kg, room_for(pid, g)), KG_M3)


## Trade curated intelligence (SEEN / INFERRED dossiers from ov_monastery_ops.gd) to visiting delegates
## (Xanadu Prismatic Orders, Qiblai delegates, Yuni Geomancers, Skywatch, Izani/Hykkousoi) in exchange for
## silver and/or rare goods — strictly booked into the closed double-entry ledger (0.000000 residual).
func trade_information_with_delegate(delegate_id: String, dossier_summary: String, silver_gain: float = 120.0, goods_in: Dictionary = {}) -> Dictionary:
	var serai_stk: Dictionary = (depots["caravanserai"] as Dictionary)["stock"]
	if silver_gain > 0.0:
		cash_in(silver_gain, "intelligence sold")
	for g: String in goods_in.keys():
		if not serai_stk.has(g):
			continue
		# the delegate's goods (in units) land at the Caravanserai as far as its containers take them
		# (and no more than the house wants of it)
		var qty := minf(minf(float(goods_in[g]) * float(UNIT_KG[g]), room_for("caravanserai", g)), _import_want(g))
		if qty > 0.0:
			serai_stk[g] = float(serai_stk[g]) + qty
			_book("imported", g, qty)
	metrics["info_trades_completed"] = int(metrics["info_trades_completed"]) + 1
	var rec := {"delegate": delegate_id, "dossier": dossier_summary, "silver": silver_gain, "goods": goods_in.duplicate(), "clock_min": clock_min}
	info_trade_log.append(rec)
	if info_trade_log.size() > 80:
		info_trade_log.pop_front()
	return rec


## Outfit a global expedition with real monastery provisions (strictly booked in ledger["consumed"])
func outfit_expedition(exp_id: String, provisions: Dictionary = {"tsampa": 4.0, "butter_tea": 3.0, "chronicles": 1.0}) -> bool:
	var ref_stk: Dictionary = (depots["refectory"] as Dictionary)["stock"]
	var prt_stk: Dictionary = (depots["printing_house"] as Dictionary)["stock"]
	var asm_stk: Dictionary = (depots["assembly"] as Dictionary)["stock"]
	for g: String in provisions.keys():
		var need := float(provisions[g]) * float(UNIT_KG[g])
		var src := ref_stk if g in ["tsampa", "butter_tea"] else (prt_stk if g in ["sutras", "chronicles"] else asm_stk)
		var tk := minf(float(src.get(g, 0.0)), need)
		if tk > 0.0:
			src[g] = float(src[g]) - tk
			_book("exported", g, tk)
		if tk < need:
			_book("short", g, need - tk)
	metrics["expeditions_outfitted"] = int(metrics["expeditions_outfitted"]) + 1
	return true


## the carts' routes, Longsong's supply chain: [source, destination, good, the level in units]. A route is wanted when
## its source holds the level (less what the book has promised out of it) and its destination under 3.5 times it (with
## what is on its way there)
const CART_ROUTES := [
	["gardens", "granary", "barley", 12.0],
	["orchard", "refectory", "fuelwood", 6.0],
	["orchard", "caravanserai", "dried_fruit", 4.0],
	["granary", "refectory", "barley", 14.0],
	["granary", "refectory", "butter", 6.0],
	["granary", "refectory", "tea_bricks", 5.0],
	["granary", "refectory", "salt", 4.0],
	["granary", "refectory", "fuelwood", 8.0],
	["caravanserai", "granary", "fuelwood", 8.0],
	["caravanserai", "granary", "butter", 6.0],
	["granary", "assembly", "lamp_oil", 6.0],
	["caravanserai", "printing_house", "bark_paper", 8.0],
	["caravanserai", "printing_house", "pine_ink", 2.0],
	["caravanserai", "printing_house", "cloth", 2.0],
	["caravanserai", "restoration_halls", "cloth", 4.0],
	["caravanserai", "restoration_halls", "brass", 4.0],
	["caravanserai", "restoration_halls", "lenses", 2.0],
	["caravanserai", "restoration_halls", "steel", 2.0],
	["caravanserai", "restoration_halls", "reagents", 4.0],
	["caravanserai", "restoration_halls", "incense", 2.0],
	["restoration_halls", "caravanserai", "clockwork", 2.0],
	["restoration_halls", "caravanserai", "order_gear", 2.0],
	["restoration_halls", "assembly", "relic_seals", 2.0],
	["caravanserai", "granary", "barley", 16.0],
	["caravanserai", "granary", "tea_bricks", 8.0],
	["caravanserai", "granary", "salt", 10.0],
	["caravanserai", "granary", "lamp_oil", 8.0],
	["caravanserai", "assembly", "incense", 6.0],
	["printing_house", "caravanserai", "sutras", 8.0],
	["printing_house", "caravanserai", "chronicles", 4.0],
	["printing_house", "market", "sutras", 5.0],
	["refectory", "market", "tsampa", 10.0],
	["refectory", "market", "butter_tea", 8.0],
	["assembly", "caravanserai", "relic_seals", 3.0],
]


## the routes wanted now, posted on the book in CART_ROUTES' order (one want a route: a load of half what its source
## holds, as far as the room its destination will have once what is on its way there is in); what no cart claimed
## before goes first, a claimed want stays on its way
func _plan_cart_wants() -> void:
	KTownCarry.reopen(book)
	for r: Array in CART_ROUTES:
		var src_id: String = str(r[0])
		var dst_id: String = str(r[1])
		var g: String = str(r[2])
		var key := "%s>%s|%s" % [src_id, dst_id, g]
		if not KTownCarry.want_of(book, key).is_empty():
			continue
		var thresh_kg: float = float(r[3]) * float(UNIT_KG[g])
		var has := float((depots[src_id] as Dictionary)["stock"][g]) - KTownCarry.promised_from(book, src_id, g)
		var coming := KTownCarry.coming_into(book, dst_id, g)
		if has >= thresh_kg and float((depots[dst_id] as Dictionary)["stock"][g]) + coming < thresh_kg * 3.5:
			var kg := minf(has * 0.5, KTownCarry.room_left(room_for(dst_id, g), coming))
			KTownCarry.want(book, src_id, dst_id, g, kg, {"key": key, "kind": "cart", "min_kg": 2.0 * float(UNIT_KG[g])})


## an idle cart with its carter aboard claims the first wanted route its bed (kg and m3) can take a load of at least two
## units of; with none, it waits in the Caravanserai Cart Yard (the hand cart by the printing house)
func _dispatch_idle_cart(ct: Dictionary) -> void:
	_plan_cart_wants()
	if not carter_fn.is_valid() or bool(carter_fn.call(int(ct["idx"]))):
		var passed: Array = []
		while true:
			var w: Dictionary = KTownCarry.claim(book, Vector2.ZERO, func(_id: String) -> Vector2: return Vector2.ZERO, "",
				str(ct["id"]), ct)
			if w.is_empty():
				break
			var g := str(w["g"])
			var qty := minf(float(w["kg"]), KTownCarry.room_of(ct, g, KG_M3))
			if qty < 2.0 * float(UNIT_KG[g]):
				passed.append(w)   # (too small a load for this bed: left for another cart)
				continue
			for w2: Dictionary in passed:
				w2["by"] = ""
			ct["want"] = str(w["key"])
			ct["src"] = str(w["from"])
			ct["dst"] = str(w["to"])
			ct["good"] = g
			ct["qty"] = qty
			_route_cart_to(ct, (depots[str(w["from"])] as Dictionary)["bay"] as Vector3, "to_pickup")
			return
		for w3: Dictionary in passed:
			w3["by"] = ""

	# Idle cart with no work waits in the Caravanserai Cart Yard (except hand cart near Printing House)
	var target_wait := "printing_house" if bool(ct["hand"]) else "serai_cart_yard"
	if str(ct["at_place"]) != target_wait:
		_route_cart_to(ct, _cart_wait_bay(int(ct["idx"]), bool(ct["hand"])), "to_wait")


func _route_cart_to(ct: Dictionary, dest: Vector3, next_state: String) -> void:
	var p0: Vector3 = ct["pos"]
	var pts: Array = []
	if route_fn.is_valid():
		pts = route_fn.call(p0, dest)
	if pts.size() < 2:
		var mid := Vector3(0.5 * (p0.x + dest.x), -7.5, minf(p0.z, dest.z) - 8.0)
		pts = [p0, mid, dest]
	var total_len := 0.0
	for k in range(1, pts.size()):
		total_len += (pts[k] as Vector3).distance_to(pts[k - 1] as Vector3)
	ct["route"] = pts
	ct["route_len"] = maxf(0.1, total_len)
	ct["depart_min"] = clock_min
	ct["arrive_min"] = clock_min + maxf(0.5, total_len / CART_SPEED_M_MIN)
	ct["state"] = next_state


func _step_carts() -> void:
	var waiting_serai := 0
	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		var st := str(ct["state"])
		if st == "held":
			var cg2: Dictionary = ct["cargo"]
			var left2 := 0.0
			for g2: String in ALL_GOODS:
				if float(cg2[g2]) > 0.0:
					cg2[g2] = float(cg2[g2]) - put(str(ct["at_place"]), g2, float(cg2[g2]))
					left2 += float(cg2[g2])
			if left2 <= 1e-6:
				ct["state"] = "idle_home" if bool(ct["hand"]) else "idle_serai"
		if st in ["to_pickup", "to_deliver", "to_wait", "to_return"]:
			var t0 := float(ct["depart_min"])
			var t1 := float(ct["arrive_min"])
			var u := clampf((clock_min - t0) / maxf(0.01, t1 - t0), 0.0, 1.0)
			var pts: Array = ct["route"]
			var sample := _sample_polyline(pts, u)
			ct["pos"] = sample["pos"]
			ct["yaw"] = sample["yaw"]
			if u >= 1.0:
				if st == "to_pickup":
					var g := str(ct["good"])
					var tk := take(str(ct["src"]), g, minf(float(ct["qty"]), room_for(str(ct["dst"]), g)))
					(ct["cargo"] as Dictionary)[g] = float((ct["cargo"] as Dictionary)[g]) + tk
					KTownCarry.take_up(KTownCarry.want_of(book, str(ct["want"])), tk)   # (out of the source: on its way)
					ct["at_place"] = str(ct["src"])
					_route_cart_to(ct, (depots[str(ct["dst"])] as Dictionary)["bay"] as Vector3, "to_deliver")
				elif st == "to_deliver" or st == "to_return":
					# unload what the store's containers take; anything left rides back to where it came from
					var at_id := str(ct["dst"]) if st == "to_deliver" else str(ct["src"])
					var cg: Dictionary = ct["cargo"]
					var left := 0.0
					var w: Dictionary = KTownCarry.want_of(book, str(ct["want"]))
					for g: String in ALL_GOODS:
						var q := float(cg[g])
						if q > 0.0:
							var fit := put(at_id, g, q)
							cg[g] = q - fit
							left += float(cg[g])
							if st == "to_deliver" and not w.is_empty() and g == str(w["g"]):
								KTownCarry.landed(w, fit)
					# (the want is done: what did not fit rides back to its source, off the book)
					if not w.is_empty():
						KTownCarry.drop(book, w)
					ct["want"] = ""
					ct["at_place"] = at_id
					if left > 1e-6 and st == "to_deliver":
						_route_cart_to(ct, (depots[str(ct["src"])] as Dictionary)["bay"] as Vector3, "to_return")
					elif left > 1e-6:
						ct["state"] = "held"   # neither end has room: it waits at the bay, loaded, and tries again
					else:
						ct["state"] = "idle_home" if bool(ct["hand"]) else "idle_serai"
						_dispatch_idle_cart(ct)
				elif st == "to_wait":
					ct["at_place"] = "printing_house" if bool(ct["hand"]) else "serai_cart_yard"
					ct["state"] = "idle_home" if bool(ct["hand"]) else "idle_serai"
		if str(ct["state"]) == "idle_serai" and str(ct["at_place"]) == "serai_cart_yard":
			waiting_serai += 1
	metrics["carts_waiting_serai"] = waiting_serai


func _step_caravans() -> void:
	var active := 0
	var road_len := _polyline_len(APPROACH_ROAD)
	var travel_min := road_len / CARAVAN_SPEED_M_MIN
	var dock_dur := 45.0

	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		var st := str(cv["state"])
		var spec: Dictionary = cv["spec"]
		if st == "away":
			if clock_min >= float(cv["next_min"]):
				cv["state"] = "approach"
				cv["state_min"] = clock_min
				cv["traded"] = false
		elif st == "approach":
			active += 1
			if clock_min - float(cv["state_min"]) >= travel_min:
				cv["state"] = "docked"
				cv["state_min"] = clock_min
				metrics["caravan_arrivals"] = int(metrics["caravan_arrivals"]) + 1
		elif st == "docked":
			active += 1
			if not bool(cv["traded"]):
				_execute_caravan_trade(cv)
				cv["traded"] = true
			if clock_min - float(cv["state_min"]) >= dock_dur:
				cv["state"] = "depart"
				cv["state_min"] = clock_min
				metrics["caravan_departures"] = int(metrics["caravan_departures"]) + 1
		elif st == "depart":
			active += 1
			if clock_min - float(cv["state_min"]) >= travel_min:
				cv["state"] = "away"
				cv["next_min"] = clock_min + float(spec["period_h"]) * 60.0
	metrics["caravans_active"] = active


## what a caravan's beasts and its cart carry (kg, m3)
func caravan_hold(spec: Dictionary) -> Vector2:
	var nb := maxi(0, int(spec.get("beasts", 1)) - 1)
	var bed: Array = CART_BED.get(str(spec.get("cart_proto", "")), [500.0, 1.4])
	return Vector2(float(nb) * float(BEAST_KG.get(str(spec.get("beast_proto", "mule")), 80.0)) + float(bed[0]),
		float(nb) * BEAST_M3 + float(bed[1]))


## a caravan's goods (units in its spec) as the kg its hold carries: scaled down together to the hold's kg and m3
func _caravan_load(spec: Dictionary, goods: Dictionary) -> Dictionary:
	var hold := caravan_hold(spec)
	var kg := {}
	for g: Variant in goods:
		kg[g] = float(goods[g]) * float(UNIT_KG[g])
	return KTownStore.fit_load(kg, hold.x, hold.y, KG_M3)


func _import_want(g: String) -> float:
	for cv_id: String in CARAVAN_TRADE:
		if g in (CARAVAN_TRADE[cv_id]["out"] as Array):
			return INF
	# (the ledger's consumed: the works' inputs and the meals, over the days run)
	var use := maxf(0.0, float((ledger["consumed"] as Dictionary).get(g, 0.0)) - float((ledger["made"] as Dictionary).get(g, 0.0))) / maxf(0.5, (clock_min - _t_open) / 1440.0)
	var keep := 0.0
	for r: Array in CART_ROUTES:
		if str(r[2]) == g:
			keep += float(r[3]) * float(UNIT_KG[g]) * 3.5
	return maxf(0.0, maxf(keep, IMPORT_DAYS * use) - float(get_total_holdings().get(g, 0.0)))


func _execute_caravan_trade(cv: Dictionary) -> void:
	var spec: Dictionary = cv["spec"]
	var serai_stk: Dictionary = (depots["caravanserai"] as Dictionary)["stock"]
	var imports := _caravan_load(spec, spec["in"])
	var sp_kind := str(cv.get("special", ""))
	var unlanded := 0.0
	if sp_kind != "":
		# Gifts of Fealty / Gifts of Esteem: tribute landed at the Caravanserai as far as its containers take it, and silver
		for g: String in imports.keys():
			# (the food is all taken in; of the rest, what the house has a use for, as a bought good is: the gifts' ink alone
			# was more than the presses use, and the rest rides on)
			var give := float(imports[g]) if g in ["barley", "butter"] else minf(float(imports[g]), _import_want(g))
			var qty := put("caravanserai", g, give)
			unlanded += float(imports[g]) - qty
			_book("imported", g, qty)
		var silver := float(spec.get("tribute_silver", 0.0))
		if silver > 0.0:
			cash_in(silver, "tribute")
		var donors: Array = spec.get("donors", ["Allied House"])
		var di := int(cv.get("donor_idx", 0))
		var donor := str(donors[di % donors.size()])
		cv["donor_idx"] = di + 1
		if sp_kind == "fealty":
			metrics["gifts_of_fealty_received"] = int(metrics["gifts_of_fealty_received"]) + 1
		elif sp_kind == "esteem":
			metrics["gifts_of_esteem_received"] = int(metrics["gifts_of_esteem_received"]) + 1
		special_event_log.append({"kind": sp_kind, "donor": donor, "silver": silver, "clock_min": clock_min})
		if ops_wing != null and ops_wing.has_method("ingest_caravan_news"):
			ops_wing.call("ingest_caravan_news", str(cv["id"]), "%s from %s: %s" % [str(spec["name"]), donor, str(spec.get("news_summary", ""))], str(spec.get("news_region", "oidong")), "high")
		metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1
		metrics["caravan_unlanded_kg"] = float(metrics.get("caravan_unlanded_kg", 0.0)) + unlanded
		return

	# the imports: landed as far as the Caravanserai's containers take them, and paid for from the treasury (what does
	# not land, or cannot be paid for, rides on with the caravan)
	for g: String in imports.keys():
		var want := minf(minf(float(imports[g]), room_for("caravanserai", g)), _import_want(g))
		var afford := float(kmoney.balance(TREASURY)) / KMoney.MINOR / maxf(float(prices[g]), 1e-6)
		var qty := put("caravanserai", g, minf(want, afford))
		unlanded += float(imports[g]) - qty
		_book("imported", g, qty)
		cash_out(qty * float(prices[g]), "imports")
	# the exports: what the hold takes once it is unloaded, at most 18 units (or 60% of the stock) of each
	var hold := caravan_hold(spec)
	var room_kg := hold.x
	var room_m3 := hold.y
	for eg_v: Variant in (spec["out"] as Array):
		var g := str(eg_v)
		var avail := float(serai_stk[g])
		var tk := minf(minf(avail * 0.6, 18.0 * float(UNIT_KG[g])), minf(room_kg, room_m3 * float(KG_M3[g])))
		if tk >= float(UNIT_KG[g]):
			serai_stk[g] = avail - tk
			room_kg -= tk
			room_m3 -= tk / float(KG_M3[g])
			_book("exported", g, tk)
			cash_in(tk * float(prices[g]) * 1.15, "exports")
			if g in ["sutras", "chronicles"]:
				_crate_seq += 1
				metrics["chapterhouse_crates_sent"] = int(metrics["chapterhouse_crates_sent"]) + 1
	metrics["caravan_unlanded_kg"] = float(metrics.get("caravan_unlanded_kg", 0.0)) + unlanded
	if ops_wing != null and ops_wing.has_method("ingest_caravan_news"):
		ops_wing.call("ingest_caravan_news", str(cv["id"]), "%s docked at Caravanserai with regional road & market news." % str(cv["name"]), "oidong_trade_corridor", "normal")
	metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1


## the road's height outside the Great Gate: the ground's own, which falls away 10 m below the avenue's line there
var ground_fn := Callable()          # the scene's ground past the monastery's box: (x, z) -> metres, in the frame it stands in
func _road_y(p: Vector3) -> float:
	if p.z > GATE_Z or monastery == null:
		return p.y
	var w: Vector3 = monastery.call("to_world", p)
	var h := float(monastery.call("terrain_h", w.x, w.z))
	if is_nan(h) and ground_fn.is_valid():
		h = float(ground_fn.call(w.x, w.z))
	return p.y if is_nan(h) else h - float(monastery.get("y"))


func _refresh_vehicle_visuals() -> void:
	var road_len := _polyline_len(APPROACH_ROAD)
	var travel_min := road_len / CARAVAN_SPEED_M_MIN
	var min_sep := 999.0

	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		var nd: Node3D = ct["node"] as Node3D
		if nd != null:
			nd.position = ct["pos"] as Vector3
			nd.rotation.y = float(ct["yaw"])

	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		var st := str(cv["state"])
		var animals: Array = cv["animals"]
		var lane := int(cv["lane"])
		if st == "away":
			for nd_v: Variant in animals:
				(nd_v as Node3D).visible = false
			continue
		var lead_dist := road_len
		var forward := true
		if st == "approach":
			lead_dist = clampf((clock_min - float(cv["state_min"])) * CARAVAN_SPEED_M_MIN, 0.0, road_len)
		elif st == "depart":
			forward = false
			lead_dist = clampf(road_len - (clock_min - float(cv["state_min"])) * CARAVAN_SPEED_M_MIN, 0.0, road_len)
		var prev_p := Vector3(INF, 0.0, 0.0)
		for b in range(animals.size()):
			var nd := animals[b] as Node3D
			var pos: Vector3
			var yaw: float
			# (the file's tail not yet on the road when it comes in, or its head gone off the far end: not drawn. Held to the
			# road's end, a whole file stood on one point. One still to leave waits in its bay)
			var d_b := lead_dist - float(b) * CARAVAN_HEADWAY if forward else lead_dist + float(b) * CARAVAN_HEADWAY
			if st != "docked" and d_b < 0.0:
				nd.visible = false
				continue
			if st == "docked" or (not forward and d_b > road_len):
				# Parked in orderly parallel caravan lanes beside the Caravanserai, spaced CARAVAN_HEADWAY apart
				pos = Vector3(152.0 + float(lane) * 6.4, -7.5, -160.0 - float(b) * CARAVAN_HEADWAY)
				yaw = 0.0
			else:
				var u := clampf(d_b / maxf(1.0, road_len), 0.0, 1.0)
				var s := _sample_polyline(APPROACH_ROAD, u)
				pos = (s["pos"] as Vector3) + Vector3(float(lane - 2) * 1.6, 0.0, 0.0)
				yaw = float(s["yaw"]) + (0.0 if forward else PI)
				pos.y = _road_y(pos)
			nd.position = pos
			nd.rotation.y = yaw
			nd.visible = true
			if prev_p.x != INF:
				min_sep = minf(min_sep, prev_p.distance_to(pos))
			prev_p = pos
	metrics["min_veh_sep"] = min_sep


func get_total_holdings() -> Dictionary:
	var tot := {}
	for g: String in ALL_GOODS:
		tot[g] = 0.0
	for pid: String in depots.keys():
		var stk: Dictionary = (depots[pid] as Dictionary)["stock"]
		for g: String in ALL_GOODS:
			tot[g] = float(tot[g]) + float(stk[g])
	for ct_v: Variant in carts:
		var cg: Dictionary = (ct_v as Dictionary)["cargo"]
		for g: String in ALL_GOODS:
			tot[g] = float(tot[g]) + float(cg[g])
	if carried_fn.is_valid():
		var pc: Dictionary = carried_fn.call()
		for g2: Variant in pc:
			tot[g2] = float(tot.get(g2, 0.0)) + float(pc[g2])
	return tot


func get_ledger_report() -> Dictionary:
	var gr: Dictionary = KTownBooks.ledger_residuals(ALL_GOODS, KTownBooks.by_col(ledger), get_total_holdings())
	var max_res: float = float(gr["max_abs_residual"])
	var by_good: Dictionary = gr["rows"]
	for g: Variant in by_good:
		(by_good[g] as Dictionary)["residual"] = absf(float((by_good[g] as Dictionary)["residual"]))
	# the money: the accounts' books close (kmoney.check), and the treasury's mirror matches its account
	money["treasury"] = float(kmoney.balance(TREASURY)) / KMoney.MINOR
	var tr_res := float((kmoney.check() as Array).size())
	metrics["ledger_res"] = max_res
	metrics["treasury_res"] = tr_res
	return {"max_residual": max_res, "treasury_residual": tr_res, "treasury": float(money["treasury"]), "by_good": by_good}


static func _polyline_len(pts: Array) -> float:
	var total := 0.0
	for i in range(pts.size() - 1):
		total += (pts[i] as Vector3).distance_to(pts[i + 1] as Vector3)
	return total


static func _sample_polyline(pts: Array, u: float) -> Dictionary:
	if pts.size() < 2:
		return {"pos": pts[0] if pts.size() == 1 else Vector3.ZERO, "yaw": 0.0}
	var total := _polyline_len(pts)
	var target := clampf(u, 0.0, 1.0) * total
	var acc := 0.0
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var seg := a.distance_to(b)
		if acc + seg >= target or i == pts.size() - 2:
			var t := clampf((target - acc) / maxf(1e-4, seg), 0.0, 1.0)
			var dir := (b - a)
			return {"pos": a.lerp(b, t), "yaw": atan2(dir.x, dir.z)}
		acc += seg
	return {"pos": pts[pts.size() - 1], "yaw": 0.0}


# ---------------------------------------------------------------- the player at the market (the trade screen)
## the market and tea houses as KTrade's shop: its own stock (kg), prices in hundredths of a Talent a kg, what it buys
## back, its containers' room, the tea houses' till
func shop_record() -> Dictionary:
	var stk: Dictionary = (depots["market"] as Dictionary)["stock"]
	var ln: Dictionary = KTownMoney.shop_lines(ALL_GOODS, stk, prices_kg, {"markup": SHOP_MARKUP, "buys": SHOP_BUYS,
		"room": _market_room, "item": _shop_item})
	_shop = KTownMoney.shop_open(kmoney, _shop, {"id": "market", "name": str((depots["market"] as Dictionary)["name"]),
		"keeper": "the market's traders", "till": "till:longsong_tea", "currency": CURRENCY, "stock": stk, "prices": ln["prices"],
		"buys": ln["buys"], "room": ln["room"], "items": ln["items"]})
	return _shop


func _market_room(g: String) -> float:
	return room_for("market", g)


func _shop_item(g: String) -> String:
	return "longsong_" + g


func prices_kg(g: String) -> float:
	return float(prices.get(g, 0.0))


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(PLAYER_STRENGTH)
	return player_inv


## the player's trade, as the books see it: what was bought left the monastery's holdings, what was sold came in
func book_player_trade(kind: String, good: String, n: int) -> void:
	KTownMoney.book_trade(_book, kind, good, n)
	metrics["player_trades"] = int(metrics.get("player_trades", 0)) + 1


## the stores held in their drawn furniture (DRAWN_STORES): each piece's room from its catalog size and FILL; the store
## moves to its first room (a hall's hand-over there too). `containers`: the exporter's [room, key, variant, x, y, z, ry];
## `sizes` key -> [[w, h, d] per variant]; `room_pos` room id -> its node (page frame)
func use_drawn_stores(containers: Array, sizes: Dictionary, room_pos: Dictionary) -> void:
	var by_room := {}
	for c_v: Variant in containers:
		var c: Array = c_v
		if not by_room.has(str(c[0])):
			by_room[str(c[0])] = []
		(by_room[str(c[0])] as Array).append(c)
	for id: String in DRAWN_STORES:
		if not depots.has(id):
			continue
		var d: Dictionary = depots[id]
		var kg := 0.0
		var m3 := 0.0
		var pieces: Array = []
		for rid: String in DRAWN_STORES[id]:
			for c2: Array in (by_room.get(rid, []) as Array):
				var key := str(c2[1])
				var dl: Array = sizes.get(key, [])
				if dl.is_empty():
					continue
				var dm: Variant = dl[clampi(int(c2[2]), 0, dl.size() - 1)]
				if dm == null:
					dm = dl[0]
				var fill := 0.0
				for f: Array in FILL:
					if key.ends_with(str(f[0])) or key.contains(str(f[0])):
						fill = float(f[1])
						break
				var v := fill * float(dm[0]) * float(dm[1]) * float(dm[2])
				m3 += v
				kg += v * BEAR_KG_M3
				pieces.append([rid, key, v])
		if pieces.is_empty():
			continue
		var h := held(id)
		if h.x > kg + 1e-6 or h.y > m3 + 1e-6:
			push_warning("use_drawn_stores: %s holds %.0f kg / %.2f m3, more than its drawn furniture's %.0f / %.2f: kept as counted" % [id, h.x, h.y, kg, m3])
			continue
		d["containers"] = pieces
		d["drawn"] = pieces.size()
		d["cap_kg"] = kg
		d["cap_m3"] = m3
		var first := str((DRAWN_STORES[id] as Array)[0])
		if room_pos.has(first):
			d["pos"] = room_pos[first]
			if str(d.get("kind", "")) == "hall":
				d["bay"] = room_pos[first]
	metrics["drawn_stores"] = DRAWN_STORES.size()
