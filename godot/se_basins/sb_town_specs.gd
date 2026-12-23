extends RefCounted
## WHAT EACH SE SETTLEMENT IS MADE OF (sb_town_plan.gd lays it out, sb_towns.gd draws it). From each one's plan: openworld/PLAN-YUNI-SITES.md
## section 5 (Spindle Fan, Ostrukh-on-Water, Pit-Head 04), biomes/siphon-pits/PLAN-STATIONS.md (the Scarp Pass tollhouse), biomes/slabfields/PLAN.md
## (the Leaner, the Halves' outlaws), biomes/ricochetpeaks/PLAN.md section 5 (the claims, the refuge, the bandit rings), biomes/loom-chasms/PLAN.md and
## biomes/greatchasm/PLAN.md (the Sill). Darling is Kyrene's (se_basins/sb_kyrene.gd).
##
## Pieces are [kit, key, v] from the packs in godot/data/kits (tools/kit_pack.py --export-glb <kit>); homes carry a weight, yards a place
## ("low", "end", "edge"), outside an count. STAND-INS, until the kits exist (each named in openworld/se-basins/PLAN.md, "Kits the towns want"):
##   - the frontier Yuni families (YFMOD: basalt, rammed earth, turf, felt; kits/yuni 59f-59h) are not packed: the city Yuni pack's poor and
##     modular houses stand in;
##   - Ricochet's boreal Yuni (snow-shingle hoods over the adobe) has no kit: the same;
##   - the Coyote Men's buildings at the Sill have no kit: the tents and the post-apoc palisade stand in;
##   - the Ropers' rendering kettles and ingot racks (kits/catalog) are not in a pack: a smithy and a warehouse stand in.
## `also`: a second part of the same settlement at its own drawn point (places.json), laid out as its own small spec.

const YUNI_FRONTIER := [["yuni", "poor_mud_house", 0, 3.0], ["yuni", "poor_mud_house", 1, 3.0], ["yuni", "poor_compound", 0, 2.0], ["yuni", "poor_compound", 1, 1.5],
	["yuni", "poor_egg_hut", 0, 1.5], ["yuni", "yu_mod_poor", 0, 1.5], ["yuni", "yu_mod_poor", 3, 1.5], ["yuni", "yu_mod_middle", 1, 1.0],
	["yuni", "mid_courtyard_house", 0, 0.8], ["yuni", "mid_djenne_house", 1, 0.5], ["yuni", "rich_family_compound", 0, 0.15]]
const YUNI_SETTLED := [["yuni", "yu_mod_poor", 1, 2.0], ["yuni", "yu_mod_middle", 0, 2.0], ["yuni", "yu_mod_middle", 2, 1.5], ["yuni", "mid_courtyard_house", 1, 1.0],
	["yuni", "mid_round_tower_house", 0, 0.6], ["yuni", "poor_mud_house", 0, 1.5], ["yuni", "rich_tower_house", 0, 0.2]]
const CAMP := [["tents", "tn-ridge-m", 0, 3.0], ["tents", "tn-ridge-s", 0, 2.0], ["tents", "tn-wedge-m", 0, 1.5], ["tents", "tn-yurt-m", 0, 1.0], ["tents", "tn-bell-m", 0, 1.0]]
const OUTLAW := [["tents", "tn-ridge-m", 0, 2.0], ["tents", "tn-black-m", 0, 2.0], ["post-apoc", "longhouse", 0, 1.0], ["tents", "tn-wedge-s", 0, 1.5]]
const PALISADE := ["post-apoc", "palisade", "post-apoc", "watchtower", "post-apoc", "barricade"]

const SPECS := {
	"ostrukh": {"people": 300, "square": 30.0, "homes": YUNI_SETTLED + YUNI_FRONTIER,
		"civic": [["yuni", "civic_chapter_house", 0], ["yuni", "prop_granary", 0], ["yuni", "trade_caravanserai", 0], ["yuni", "trade_smithy", 0],
			["yuni", "prop_well", 0], ["yuni", "trade_shop_house", 0], ["yuni", "rich_family_compound", 1]],
		"yards": [["abyss-salvage", "swamp_corduroy_dock", 0, "low"], ["abyss-salvage", "swamp_storehouse", 0, "low"], ["yuni", "trade_craft_shed", 0, "end"]],
		"outside": [["yuni", "prop_animal_pen", 0, 4], ["yuni", "prop_granary", 1, 2]]},
	"spindle-fan": {"people": 220, "square": 24.0, "homes": YUNI_FRONTIER,
		"civic": [["yuni", "trade_caravanserai", 0], ["yuni", "prop_granary", 0], ["yuni", "trade_craft_shed", 1], ["yuni", "prop_well", 0], ["yuni", "civic_hall_records", 0]],
		"yards": [["yuni", "trade_dyer_yard", 0, "end"]],
		"outside": [["yuni", "prop_animal_pen", 0, 3], ["yuni", "prop_granary", 1, 1]],
		"also": {"cradle": {"people": 80, "square": 0.0, "homes": YUNI_FRONTIER, "civic": [["yuni", "prop_well", 0], ["yuni", "prop_granary", 1]],
			"outside": [["yuni", "prop_animal_pen", 0, 2]]}}},
	"pit-head": {"people": 360, "square": 26.0, "homes": CAMP + [["yuni", "yu_mod_poor", 2, 1.0], ["yuni", "poor_shack", 0, 2.0]],
		"civic": [["yuni", "trade_caravanserai", 0], ["post-apoc", "warehouse", 0], ["yuni", "prop_granary", 0], ["yuni", "trade_smithy", 1], ["post-apoc", "mess", 0]],
		"yards": [["post-apoc", "gen-fuel", 0, "end"], ["yuni", "trade_craft_shed", 0, "end"]],
		"also": {"rim gantries": {"people": 40, "square": 0.0, "homes": [["tents", "tn-ridge-s", 0, 1.0], ["yuni", "poor_shack", 1, 1.0]],
			"civic": [["post-apoc", "watchtower", 0], ["post-apoc", "lg-stack", 0]]}}},
	"the-sill": {"people": 250, "square": 34.0, "homes": [["tents", "tn-black-l", 0, 2.0], ["tents", "tn-black-m", 0, 2.0], ["tents", "tn-marquee-m", 0, 1.0], ["tents", "tn-dasri-bayt-long", 0, 1.0]],
		"civic": [["tents", "tn-marquee-l", 0], ["post-apoc", "warehouse", 0], ["post-apoc", "granary", 0], ["tents", "tn-awning-m", 0], ["tents", "tn-awning-m", 0], ["post-apoc", "shop-general", 0]],
		"wall": PALISADE, "outside": [["yuni", "prop_animal_pen", 0, 4]]},
	"singing-gjar": {"people": 60, "square": 18.0, "homes": [["yuni", "poor_mud_house", 0, 2.0], ["yuni", "yu_mod_poor", 4, 1.0], ["yuni", "poor_egg_hut", 1, 1.0]],
		"civic": [["yuni", "civic_chapter_house", 0], ["yuni", "prop_well", 0], ["yuni", "civic_archive", 0]], "yards": [["yuni", "trade_craft_shed", 1, "end"]]},
	"scarp-toll": {"people": 40, "square": 26.0, "homes": [["yuni", "poor_mud_house", 1, 1.0], ["yuni", "yu_mod_poor", 5, 1.0]],
		"civic": [["yuni", "trade_caravanserai", 0], ["yuni", "park_gatehouse", 0], ["yuni", "trade_tavern", 0], ["yuni", "prop_well", 0]],
		"outside": [["yuni", "prop_animal_pen", 0, 2]]},
	"leaner": {"people": 120, "square": 20.0, "homes": YUNI_FRONTIER,
		"civic": [["yuni", "trade_tavern", 1], ["yuni", "prop_granary", 0], ["yuni", "prop_well", 0], ["yuni", "trade_smithy", 0]], "outside": [["yuni", "prop_animal_pen", 0, 2]]},
	"halves-outlaws": {"people": 80, "square": 22.0, "homes": OUTLAW,
		"civic": [["post-apoc", "chief", 0], ["post-apoc", "mess", 0], ["post-apoc", "smithy", 0], ["post-apoc", "cages", 0]], "wall": PALISADE},
	"pioneer-homestead": {"people": 30, "square": 0.0, "homes": [["yuni", "poor_compound", 0, 2.0], ["yuni", "mid_courtyard_house", 0, 1.0], ["yuni", "poor_mud_house", 0, 1.0]],
		"civic": [["yuni", "prop_granary", 0], ["yuni", "prop_well", 0]], "outside": [["yuni", "prop_animal_pen", 0, 2]]},
	"bath-claim": {"people": 90, "square": 22.0, "homes": YUNI_FRONTIER,
		"civic": [["yuni", "civic_bathhouse", 0], ["yuni", "prop_well", 0], ["yuni", "trade_tavern", 0], ["yuni", "prop_granary", 1]]},
	"bandit-shore": {"people": 50, "square": 16.0, "homes": OUTLAW, "civic": [["post-apoc", "chief", 0], ["post-apoc", "mess", 0]], "wall": PALISADE},
	"glass-claim": {"people": 25, "square": 0.0, "homes": CAMP, "civic": [["yuni", "trade_craft_shed", 0], ["yuni", "prop_well", 0]]},
	"ice-refuge": {"people": 12, "square": 0.0, "homes": [["tents", "tn-yurt-s", 0, 1.0], ["tents", "tn-cone-s", 0, 1.0]], "civic": [["post-apoc", "dw-stilt", 0]]},
	"bandit-gate": {"people": 40, "square": 14.0, "homes": OUTLAW, "civic": [["post-apoc", "watchtower", 0], ["post-apoc", "longhouse", 0]], "wall": PALISADE},
}
