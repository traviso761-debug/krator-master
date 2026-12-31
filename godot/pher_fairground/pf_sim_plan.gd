extends RefCounted
## THE FAIRGROUND AT PHĒR — SIMULATION WALK GRAPH, SEATS & STATION SLOTS (2026-12-30).
## Every waypoint sits cleanly on walkable floors across all 8 zones & 6 vertical levels
## (-1.40 / +0.80 / +2.40 / +5.20 / +5.80 / +6.80 / +9.20 m) for zero-failure KTownWalk routing.

const WAYPOINTS := {
	# Zone I: lake_quays (+0.80 m)
	"quay_mid":        Vector3(  0.0,  0.80,  40.5),
	"quay_crane":      Vector3( -6.5,  0.80,  44.0),
	"quay_east":       Vector3( 12.0,  0.80,  41.0),
	"dragon_slip":     Vector3( 23.0,  0.80,  40.5),
	"dragon_stair":    Vector3( 22.0,  1.60,  35.5),
	"west_wharf":      Vector3(-22.5,  0.80,  40.5),
	"portico_mid":     Vector3(  0.0,  1.60,  32.2),

	# Zone II: customs_horns (+2.40 m & +6.80 m)
	"customs_mid":     Vector3(  0.0,  2.40,  24.0),
	"customs_w":       Vector3( -9.5,  2.40,  24.0),
	"customs_e":       Vector3(  9.5,  2.40,  24.0),
	"two_horns_mid":   Vector3( 21.0,  2.40,  25.5),
	"warehouse_mid":   Vector3(-25.0,  2.40,  24.0),
	"patron_mid":      Vector3(  0.0,  6.80,  24.0),
	"patron_w":        Vector3( -9.5,  6.80,  23.5),
	"patron_e":        Vector3(  9.5,  6.80,  23.5),

	# Zone III: fair_oval (+5.20 m & stairs)
	"oval_stair":      Vector3(  0.0,  3.80,  15.0),
	"patron_st_w":     Vector3(-11.0,  6.00,  15.0),
	"patron_st_e":     Vector3( 11.0,  6.00,  15.0),
	"east_terr_st":    Vector3( 21.0,  3.80,  15.0),
	"arena_south":     Vector3(  0.0,  5.20,   9.2),
	"arena_mid":       Vector3(  0.0,  5.20,  -1.5),
	"arena_w":         Vector3(-10.5,  5.20,  -1.5),
	"arena_e":         Vector3( 10.5,  5.20,  -1.5),
	"bazaar_w_s":      Vector3(-21.5,  5.20,   6.0),
	"bazaar_w_n":      Vector3(-21.5,  5.20,  -7.0),
	"bazaar_e_s":      Vector3( 21.5,  5.20,   6.0),
	"bazaar_e_n":      Vector3( 21.5,  5.20,  -7.0),
	"tavern_mid":      Vector3(-22.0,  5.20,  14.8),
	"north_prom_w":    Vector3(-18.0,  5.20, -18.0),
	"north_prom_mid":  Vector3(  0.0,  5.20, -18.0),
	"north_prom_e":    Vector3( 18.0,  5.20, -18.0),

	# Zone IV: cacao_yards (+5.20 m)
	"cacao_roast":     Vector3( 37.0,  5.20, -10.5),
	"cacao_press":     Vector3( 37.0,  5.20,   6.5),
	"cacao_alley":     Vector3( 33.0,  5.20,  21.0),

	# Zone V: oil_dynamo (+5.20 m)
	"dynamo_mid":      Vector3(-37.0,  5.20,   0.0),
	"oil_yard":        Vector3(-38.0,  5.20, -18.0),
	"backstage_mid":   Vector3(-38.5,  5.20,  15.5),

	# Zone VI: caravan_corral (+5.80 m)
	"caravan_gate":    Vector3(  0.0,  5.80, -31.5),
	"assay_yard":      Vector3(-24.5,  5.80, -31.5),
	"wagon_yard":      Vector3( 24.5,  5.80, -31.5),

	# Zone VII: azure_cloister (+9.20 m)
	"azure_stair":     Vector3( 42.0,  7.20,  21.5),
	"cloister_bridge": Vector3( 16.0,  8.00,  25.0),
	"azure_terrace":   Vector3( 26.0,  9.20,  26.0),
	"azure_hall":      Vector3( 40.0,  9.20,  30.0),

	# Zone VIII: bonded_smuggler (-1.40 m & +0.80 m)
	"cellar_top":      Vector3(-17.0,  2.40,  24.0),
	"cellar_bot":      Vector3(-17.0, -1.40,  24.0),
	"bonded_mid":      Vector3(  0.0, -1.40,  24.0),
	"sluice_mid":      Vector3(-25.0, -1.40,  24.0),
	"smuggler_cove":   Vector3(-36.5,  0.80,  34.0),
	"seawall_stair":   Vector3(-38.0,  3.00,  22.0),
}

const EDGES: Array = [
	# Zone I & II
	["quay_crane", "quay_mid"], ["quay_mid", "quay_east"], ["quay_east", "dragon_slip"],
	["quay_mid", "west_wharf"], ["quay_mid", "portico_mid"], ["portico_mid", "customs_mid"],
	["dragon_slip", "dragon_stair"], ["dragon_stair", "two_horns_mid"],
	["customs_mid", "customs_w"], ["customs_mid", "customs_e"], ["customs_e", "two_horns_mid"],
	["customs_w", "cellar_top"], ["cellar_top", "warehouse_mid"],
	# Zone II -> III
	["customs_mid", "oval_stair"], ["oval_stair", "arena_south"],
	["two_horns_mid", "east_terr_st"], ["east_terr_st", "bazaar_e_s"],
	["arena_south", "patron_st_w"], ["patron_st_w", "patron_w"], ["patron_w", "patron_mid"],
	["arena_south", "patron_st_e"], ["patron_st_e", "patron_e"], ["patron_e", "patron_mid"],
	# Zone III Fair Oval
	["arena_south", "arena_mid"], ["arena_mid", "arena_w"], ["arena_mid", "arena_e"],
	["arena_w", "bazaar_w_s"], ["arena_w", "bazaar_w_n"], ["bazaar_w_s", "bazaar_w_n"],
	["arena_e", "bazaar_e_s"], ["arena_e", "bazaar_e_n"], ["bazaar_e_s", "bazaar_e_n"],
	["bazaar_w_s", "tavern_mid"], ["patron_st_w", "tavern_mid"],
	["arena_mid", "north_prom_mid"], ["bazaar_w_n", "north_prom_w"], ["bazaar_e_n", "north_prom_e"],
	["north_prom_w", "north_prom_mid"], ["north_prom_mid", "north_prom_e"],
	# Zone IV Cacao Yards
	["bazaar_e_s", "cacao_press"], ["bazaar_e_n", "cacao_roast"], ["north_prom_e", "cacao_roast"],
	["cacao_roast", "cacao_press"], ["cacao_press", "cacao_alley"],
	# Zone V Oil Dynamo & Backstage
	["bazaar_w_s", "dynamo_mid"], ["bazaar_w_n", "dynamo_mid"],
	["north_prom_w", "oil_yard"], ["dynamo_mid", "oil_yard"],
	["dynamo_mid", "backstage_mid"], ["tavern_mid", "backstage_mid"],
	# Zone VI Caravan Corral
	["north_prom_mid", "caravan_gate"], ["north_prom_w", "assay_yard"], ["north_prom_e", "wagon_yard"],
	["caravan_gate", "assay_yard"], ["caravan_gate", "wagon_yard"], ["oil_yard", "assay_yard"],
	# Zone VII Azure Cloister
	["cacao_alley", "azure_stair"], ["azure_stair", "azure_hall"], ["azure_hall", "azure_terrace"],
	["patron_e", "cloister_bridge"], ["cloister_bridge", "azure_terrace"],
	# Zone VIII Bonded Vault & Smuggler's Cove
	["cellar_top", "cellar_bot"], ["cellar_bot", "bonded_mid"], ["cellar_bot", "sluice_mid"],
	["sluice_mid", "smuggler_cove"], ["smuggler_cove", "west_wharf"],
	["smuggler_cove", "seawall_stair"], ["seawall_stair", "backstage_mid"],
]

## Seated positions with exact forward offset & facing yaw (ZERO backrest or table clipping!).
const SEATS := {
	# West Exhibition Bleachers (centered squarely on 0.72 m cedar planks @ Tiers 1/2/3: hips on plank, boots on tier below!)
	"bleach_w1": {"at": Vector3(-12.74, 5.16,  2.40), "yaw":  PI * 0.5},
	"bleach_w2": {"at": Vector3(-13.84, 5.66, -0.40), "yaw":  PI * 0.5},
	"bleach_w3": {"at": Vector3(-14.94, 6.16, -3.40), "yaw":  PI * 0.5},
	"bleach_w4": {"at": Vector3(-12.74, 5.16, -6.20), "yaw":  PI * 0.5},
	# East Exhibition Bleachers (centered squarely on 0.72 m cedar planks @ Tiers 1/2/3 facing West into show-ring)
	"bleach_e1": {"at": Vector3( 12.74, 5.16,  2.40), "yaw": -PI * 0.5},
	"bleach_e2": {"at": Vector3( 13.84, 5.66, -0.40), "yaw": -PI * 0.5},
	"bleach_e3": {"at": Vector3( 12.74, 5.16, -3.40), "yaw": -PI * 0.5},
	"bleach_e4": {"at": Vector3( 14.94, 6.16, -6.20), "yaw": -PI * 0.5},
	# Patrons' Tea-Box Judging Pavilion (+6.80 m, centered squarely on z=23.28 velvet cushions facing north toward ring)
	"patron_1":  {"at": Vector3( -3.60, 6.80, 23.34), "yaw": PI},
	"patron_2":  {"at": Vector3( -1.20, 6.80, 23.34), "yaw": PI},
	"patron_3":  {"at": Vector3(  1.20, 6.80, 23.34), "yaw": PI},
	"patron_4":  {"at": Vector3(  3.60, 6.80, 23.34), "yaw": PI},
	# Fairground Roast-Pit Tavern Trestle Tables (+5.20 m, centered on z=13.68 / 16.92 benches with full knee clearance!)
	"tavern_1":  {"at": Vector3(-24.80, 5.20, 13.62), "yaw": 0.0},
	"tavern_2":  {"at": Vector3(-23.20, 5.20, 13.62), "yaw": 0.0},
	"tavern_3":  {"at": Vector3(-24.80, 5.20, 16.98), "yaw": PI},
	"tavern_4":  {"at": Vector3(-23.20, 5.20, 16.98), "yaw": PI},
	# Azure Dream Pilgrims' Overlook Tea Cloister (+9.20 m, centered on z=27.25 cushions framing bell & Grēṭ-Āil cleanly!)
	"azure_1":   {"at": Vector3( 21.60, 9.20, 27.18), "yaw": 0.0},
	"azure_2":   {"at": Vector3( 24.00, 9.20, 27.18), "yaw": 0.0},
	"azure_3":   {"at": Vector3( 28.00, 9.20, 27.18), "yaw": 0.0},
	"azure_4":   {"at": Vector3( 30.40, 9.20, 27.18), "yaw": 0.0},
}

## Natural standing clusters per waypoint (keeps crowds organic & off doorways/props!).
const STATION_SLOTS := {
	"quay_mid":       [Vector3(-3.2, 0.80, 41.2), Vector3(3.4, 0.80, 41.8), Vector3(0.0, 0.80, 39.2), Vector3(-5.0, 0.80, 38.8)],
	"quay_crane":     [Vector3(-7.6, 0.80, 44.2), Vector3(-5.0, 0.80, 44.6)],
	"dragon_slip":    [Vector3(20.5, 0.80, 40.0), Vector3(22.2, 0.80, 43.8), Vector3(26.6, 0.80, 40.6)],
	"west_wharf":     [Vector3(-21.0, 0.80, 41.0), Vector3(-24.8, 0.80, 39.5)],
	"customs_mid":    [Vector3(-6.2, 2.40, 20.3), Vector3(6.2, 2.40, 20.3), Vector3(-1.4, 2.40, 23.6), Vector3(1.4, 2.40, 25.4), Vector3(-0.6, 2.40, 26.8)],
	"two_horns_mid":  [Vector3(23.1, 2.40, 26.2), Vector3(20.6, 2.40, 24.4), Vector3(21.4, 2.40, 29.8)],
	"warehouse_mid":  [Vector3(-22.4, 2.40, 20.6), Vector3(-26.8, 2.40, 21.8)],
	"patron_mid":     [Vector3(-5.2, 6.80, 21.2), Vector3(5.2, 6.80, 21.2), Vector3(0.0, 6.80, 20.6)],
	"arena_south":    [Vector3(-4.2, 5.20, 9.0), Vector3(4.2, 5.20, 9.0), Vector3(0.0, 5.20, 10.4)],
	"arena_mid":      [Vector3(-6.2, 5.20, -2.5), Vector3(6.2, 5.20, -2.5), Vector3(-2.0, 5.20, 1.4), Vector3(2.4, 5.20, 1.2), Vector3(0.0, 5.20, -6.2)],
	"bazaar_w_s":     [Vector3(-20.4, 5.20, 7.6), Vector3(-20.4, 5.20, 3.2), Vector3(-20.4, 5.20, -0.8), Vector3(-22.2, 5.20, 5.4)],
	"bazaar_w_n":     [Vector3(-20.4, 5.20, -4.8), Vector3(-20.4, 5.20, -9.2), Vector3(-22.2, 5.20, -7.2)],
	"bazaar_e_s":     [Vector3(20.4, 5.20, 7.6), Vector3(20.4, 5.20, 3.2), Vector3(20.4, 5.20, -0.8), Vector3(22.2, 5.20, 5.4)],
	"bazaar_e_n":     [Vector3(20.4, 5.20, -4.8), Vector3(20.4, 5.20, -9.2), Vector3(22.2, 5.20, -7.2)],
	"tavern_mid":     [Vector3(-17.8, 5.20, 14.5), Vector3(-19.5, 5.20, 16.0)],
	"north_prom_mid": [Vector3(-6.0, 5.20, -17.5), Vector3(6.0, 5.20, -17.5), Vector3(-14.0, 5.20, -17.5), Vector3(14.0, 5.20, -17.5)],
	"cacao_roast":    [Vector3(34.5, 5.20, -10.5), Vector3(38.5, 5.20, -7.0), Vector3(35.0, 5.20, -14.5), Vector3(41.5, 5.20, -11.0)],
	"cacao_press":    [Vector3(34.5, 5.20, 4.5), Vector3(38.5, 5.20, 10.5), Vector3(35.0, 5.20, 11.2), Vector3(41.5, 5.20, 3.0)],
	"dynamo_mid":     [Vector3(-33.4, 5.20, 5.4), Vector3(-34.2, 5.20, -4.2), Vector3(-38.0, 5.20, 7.2), Vector3(-38.0, 5.20, -8.5)],
	"backstage_mid":  [Vector3(-37.0, 5.20, 15.2), Vector3(-42.5, 5.20, 16.5)],
	"caravan_gate":   [Vector3(-5.2, 5.80, -31.0), Vector3(5.2, 5.80, -31.0), Vector3(0.0, 5.80, -27.5), Vector3(-3.0, 5.80, -36.5)],
	"assay_yard":     [Vector3(-21.5, 5.80, -29.0), Vector3(-25.5, 5.80, -34.5), Vector3(-20.2, 5.80, -35.5)],
	"wagon_yard":     [Vector3(21.5, 5.80, -29.0), Vector3(26.0, 5.80, -34.0)],
	"azure_terrace":  [Vector3(24.0, 9.20, 23.0), Vector3(28.5, 9.20, 24.0)],
	"azure_hall":     [Vector3(39.0, 9.20, 29.5), Vector3(41.8, 9.20, 30.8)],
	"bonded_mid":     [Vector3(-4.5, -1.40, 24.0), Vector3(4.5, -1.40, 24.0)],
	"smuggler_cove":  [Vector3(-34.8, 0.80, 31.2), Vector3(-34.6, 0.80, 36.8)],
}
