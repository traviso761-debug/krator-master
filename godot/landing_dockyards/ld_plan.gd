extends RefCounted
## THE LANDING DOCKYARDS & QUAY — ARCHITECTURAL PLAN AS DATA (2026-12-30).
## "The Cataract Quays, Twin Lighthouse Piers & Portage Head of Lake Qiblai"
## (godot/landing_dockyards.tscn, Province P5 Siqarp, Lower Xanadu Lake datum_m = -780.48 m,
## Af tropical rainforest climate +31 C, 1.970 atm).
##
## 8 Zones · 34 Non-Overlapping Rooms · 44 Links · 6 Vertical Levels:
##   -1.80 m (Sunk Graving Drydock & Pump-Cellar)
##   +0.20 m (Lower Quay Contraband Stone Stair, Under-Pier Arches & Pierhead Sluice Vault)
##   +2.40 m (Shore Quay, Badgir Customs Hall, Bonded Warehouses, Waterfront Serai, Shipwright Yards)
##   +3.60 m (Monsoon-Safe Monumental South Breakwater Pier & Bullion Wharf Crane)
##   +7.20 m (Towering Upper Sail-Making Floor, 44 m Rope-Walk & Harbourmaster Chart Room)
##   +18.50 m (South Pierhead Octagonal Lighthouse 360-deg Fresnel Lantern Belfry)
##
## Hard Spatial Invariants:
##   - Qiblai Outer Wall bastion lies >= 56 m south (z >= +102.0 m vs southernmost wall z = +44.0 m)
##   - Open navigable cataract outflow channel (xd.river.16) lies uncut north of z = -13.0 m
##     between our South Pier and the Twin North Monumental Pier & North Lighthouse (z = -48..-60 m)
##   - Open Lake Qiblai lies 100% uncut east of x = +64.0 m

const ORDER: Array[String] = [
	"south_pier",
	"lighthouse_tower",
	"customs_escrow",
	"harbour_warehouses",
	"portage_serai",
	"graving_drydock",
	"shipwright_yards",
	"sail_cordage_loft",
]

## Canonical Lake Qiblai mount constants (matching xa_landing_mount.gd)
const LAKE_DATUM_M := -780.48
const WATER_Y := 0.00
const QIBLAI_WALL_Z := 102.0   # >= 56.0 m south of southernmost building (z = +44.0 m)
const CATARACT_NORTH_Z := -13.0
const NORTH_PIER_SOUTH_Z := -48.0

const ZONES := {
	"south_pier": {
		"title": "South Monumental Breakwater Pier & Bullion Crane",
		"sub": "Lake Qiblai Quay · Gihon Bullion Barge Berth #2 · Wharf Derrick",
		"see": ["lighthouse_tower", "customs_escrow", "harbour_warehouses", "portage_serai", "graving_drydock"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.56, 0.68, 0.72),
		"fog_d": 0.0014,
	},
	"lighthouse_tower": {
		"title": "South Pierhead Lighthouse & Under-Pier Contraband Arches",
		"sub": "+18.5 m Oil-Beacon Fresnel Belfry · +0.2 m Lower Quay Stone Stair & Sluice Vault",
		"see": ["south_pier", "customs_escrow", "portage_serai", "graving_drydock", "sail_cordage_loft"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.34,
		"fog": Color(0.18, 0.24, 0.28),
		"fog_d": 0.0022,
	},
	"customs_escrow": {
		"title": "Badgir-Cooled Harbor Customs & Treasury Strongroom",
		"sub": "Twin Wind-Catcher Cooling Basins · Bullion Assay Balance · Locked Manifest Vault",
		"see": ["south_pier", "harbour_warehouses", "portage_serai"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.16,
		"fog": Color(0.24, 0.26, 0.24),
		"fog_d": 0.0022,
	},
	"harbour_warehouses": {
		"title": "Bonded Harbour Warehouses & Qiblai Oil-Drum Yard",
		"sub": "Timbar Hardwood Stacks · Saffron & Silk Cargo Cathedral · Licence Oil Casks",
		"see": ["south_pier", "customs_escrow", "portage_serai", "graving_drydock", "shipwright_yards", "sail_cordage_loft"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.24,
		"fog": Color(0.28, 0.24, 0.18),
		"fog_d": 0.0022,
	},
	"portage_serai": {
		"title": "Waterfront Portage Serai, Boatmen's Taproom & Wagon Corrals",
		"sub": "22 km Rift Portage Head (>= 52 m Clear of Qiblai Wall) · Ox-Wagon Forge",
		"see": ["south_pier", "lighthouse_tower", "customs_escrow", "harbour_warehouses"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.88,
		"fog": Color(0.48, 0.44, 0.36),
		"fog_d": 0.0016,
	},
	"graving_drydock": {
		"title": "Sunk Masonry Graving Drydock (-1.8 m) & Capstan Pump-Cellar",
		"sub": "Watertight Caisson Sluice Gate · 18 m Lake Cargo Barge on Timber Shores",
		"see": ["south_pier", "harbour_warehouses", "shipwright_yards", "sail_cordage_loft"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.48, 0.58, 0.62),
		"fog_d": 0.0015,
	},
	"shipwright_yards": {
		"title": "Shipwright Slipways, Pitch-Caulking Furnace & Steam-Box",
		"sub": "Greased Timber Launch Slipway · Boiling Pine-Pitch Kettle · Timbar Sawpit",
		"see": ["graving_drydock", "harbour_warehouses", "sail_cordage_loft"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.22,
		"fog": Color(0.30, 0.22, 0.14),
		"fog_d": 0.0024,
	},
	"sail_cordage_loft": {
		"title": "Upper Sail-Making Loft, 44 m Rope-Walk & Chart Room (+7.2 m)",
		"sub": "Slatted Tropical Breeze-Louvers · Lateen Sail Floor · Lake Qiblai Depth Charts",
		"see": ["graving_drydock", "shipwright_yards", "harbour_warehouses", "south_pier", "lighthouse_tower"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.34,
		"fog": Color(0.36, 0.32, 0.24),
		"fog_d": 0.0020,
	},
}

## 34 non-overlapping architectural rooms across 8 zones & 6 vertical levels.
## Every entry: {id, zone, label, x0, x1, z0, z1, y, h}
const ROOMS: Array[Dictionary] = [
	# Zone I: south_pier (3 rooms: shore root at +2.4 -> ramp up to +3.60 m monsoon breakwater pier!)
	{"id": "pier_root_apron", "zone": "south_pier", "label": "South Pier Entry Plaza & Breakwater Ramp",
		"x0": 6.0, "x1": 24.0, "z0": -10.0, "z1": 4.0, "y": 2.4, "h": 18.0},
	{"id": "south_pier_crane_deck", "zone": "south_pier", "label": "South Monumental Pier & Opal-Bullion Wharf Crane",
		"x0": 24.0, "x1": 44.0, "z0": -10.0, "z1": 4.0, "y": 3.6, "h": 18.0},
	{"id": "south_pier_berth_walk", "zone": "south_pier", "label": "Outer Pierhead Mooring Capstan & Beacon Approach",
		"x0": 44.0, "x1": 52.0, "z0": -10.0, "z1": 4.0, "y": 3.6, "h": 18.0},

	# Zone II: lighthouse_tower (6 rooms: +0.2 m Lower Quay Contraband Stair, Under-Pier Arches & Sluice Vault -> +18.5 m Lantern Belfry!)
	{"id": "contraband_quay_stair", "zone": "lighthouse_tower", "label": "Lower Quay Contraband Stone Stair & Skiff Landing",
		"x0": 12.0, "x1": 28.0, "z0": -13.0, "z1": -10.0, "y": 0.2, "h": 4.6},
	{"id": "under_pier_arches", "zone": "lighthouse_tower", "label": "Under-Pier Vaulted Arches & Tide Gauge Gallery",
		"x0": 24.0, "x1": 52.0, "z0": -10.0, "z1": 2.0, "y": 0.2, "h": 2.85},
	{"id": "pier_sluice_vault", "zone": "lighthouse_tower", "label": "Pierhead Sub-Lighthouse Sluice & Signal Vault",
		"x0": 52.0, "x1": 64.0, "z0": -9.0, "z1": 3.0, "y": 0.2, "h": 2.85},
	{"id": "lighthouse_sluice_stair", "zone": "lighthouse_tower", "label": "Pierhead Sluice-to-Vestibule Stone Stair",
		"x0": 54.0, "x1": 64.0, "z0": 3.0, "z1": 7.0, "y": 0.2, "h": 6.6},
	{"id": "lighthouse_tower_shaft", "zone": "lighthouse_tower", "label": "South Pierhead Octagonal Lighthouse Ascent Shaft",
		"x0": 52.0, "x1": 64.0, "z0": -9.0, "z1": 3.0, "y": 3.6, "h": 14.35},
	{"id": "lighthouse_lantern_belfry", "zone": "lighthouse_tower", "label": "360-Deg Fresnel Oil-Beacon Lantern Room (+18.5 m)",
		"x0": 52.0, "x1": 64.0, "z0": -9.0, "z1": 3.0, "y": 18.5, "h": 6.2},

	# Zone III: customs_escrow (3 rooms, y = +2.40 m)
	{"id": "customs_verandah", "zone": "customs_escrow", "label": "Deep-Shaded Customs Colonnade Verandah",
		"x0": 6.0, "x1": 24.0, "z0": 4.0, "z1": 12.0, "y": 2.4, "h": 5.4},
	{"id": "customs_manifest_hall", "zone": "customs_escrow", "label": "Badgir-Cooled Harbor Customs & Manifest Hall",
		"x0": 6.0, "x1": 24.0, "z0": 12.0, "z1": 28.0, "y": 2.4, "h": 6.4},
	{"id": "treasury_manifest_vault", "zone": "customs_escrow", "label": "Locked Manifest Vault & Gihon Bullion Strongroom",
		"x0": 16.0, "x1": 24.0, "z0": 28.0, "z1": 38.0, "y": 2.4, "h": 4.6},

	# Zone IV: harbour_warehouses (4 rooms, y = +2.40 m)
	{"id": "warehouse_quay_apron", "zone": "harbour_warehouses", "label": "Bonded Quay Loading Apron",
		"x0": -14.0, "x1": 6.0, "z0": -4.0, "z1": 4.0, "y": 2.4, "h": 18.0},
	{"id": "warehouse_timber_aisle", "zone": "harbour_warehouses", "label": "Timbar Hardwood & Cordage Bonded Warehouse",
		"x0": -14.0, "x1": -4.0, "z0": 4.0, "z1": 28.0, "y": 2.4, "h": 7.2},
	{"id": "warehouse_trade_aisle", "zone": "harbour_warehouses", "label": "Trunk Cargo & Harbour Board Trade Warehouse",
		"x0": -4.0, "x1": 6.0, "z0": 4.0, "z1": 28.0, "y": 2.4, "h": 7.2},
	{"id": "oil_drum_yard", "zone": "harbour_warehouses", "label": "Qiblai Licence Fuel-Oil Drum Yard",
		"x0": -14.0, "x1": 16.0, "z0": 28.0, "z1": 38.0, "y": 2.4, "h": 4.3},

	# Zone V: portage_serai (5 rooms, y = +2.40 m; z1 = +44.0 m -> >= 58 m clear of Qiblai Wall!)
	{"id": "serai_waterfront_arcade", "zone": "portage_serai", "label": "East Waterfront Serai Approach Arcade",
		"x0": 24.0, "x1": 40.0, "z0": 4.0, "z1": 14.0, "y": 2.4, "h": 5.4},
	{"id": "boatmens_taproom", "zone": "portage_serai", "label": "Waterfront Serai & Boatmen's Taproom",
		"x0": 40.0, "x1": 54.0, "z0": 4.0, "z1": 24.0, "y": 2.4, "h": 4.8},
	{"id": "serai_courtyard", "zone": "portage_serai", "label": "Portage Head Caravanserai Courtyard",
		"x0": 24.0, "x1": 40.0, "z0": 14.0, "z1": 34.0, "y": 2.4, "h": 18.0},
	{"id": "serai_stable_arcade", "zone": "portage_serai", "label": "Portage Teamsters' Stable & Tack Arcade",
		"x0": 40.0, "x1": 54.0, "z0": 24.0, "z1": 34.0, "y": 2.4, "h": 4.8},
	{"id": "wagon_corral_yard", "zone": "portage_serai", "label": "22 km Rift Portage Ox-Wagon Corrals & Wheelwright Forge",
		"x0": 24.0, "x1": 54.0, "z0": 34.0, "z1": 44.0, "y": 2.4, "h": 18.0},

	# Zone VI: graving_drydock (5 rooms: -1.80 m Basin & Pump-Cellar + +2.40 m East/West Cope Rims!)
	{"id": "drydock_east_rim", "zone": "graving_drydock", "label": "Graving Drydock East Stone Cope Rim",
		"x0": -20.0, "x1": -14.0, "z0": -10.0, "z1": 14.0, "y": 2.4, "h": 18.0},
	{"id": "drydock_west_rim", "zone": "graving_drydock", "label": "Graving Drydock West Rim & Capstan Pump-House",
		"x0": -44.0, "x1": -38.0, "z0": -10.0, "z1": 14.0, "y": 2.4, "h": 18.0},
	{"id": "drydock_basin_floor", "zone": "graving_drydock", "label": "Sunk Masonry Graving Drydock Basin (-1.8 m)",
		"x0": -38.0, "x1": -20.0, "z0": -10.0, "z1": 14.0, "y": -1.8, "h": 22.0},
	{"id": "drydock_pump_cellar", "zone": "graving_drydock", "label": "Under-Rim Bilge Pump-Cellar & Hidden Sump (-1.8 m)",
		"x0": -44.0, "x1": -38.0, "z0": -2.0, "z1": 14.0, "y": -1.8, "h": 3.65},
	{"id": "drydock_south_stair_bay", "zone": "graving_drydock", "label": "Drydock Twin Stone Altar-Stair Descent",
		"x0": -38.0, "x1": -20.0, "z0": 14.0, "z1": 18.0, "y": -1.8, "h": 12.0},

	# Zone VII: shipwright_yards (3 rooms, y = +2.40 m, h = 4.30 m -> exact 0.50 m slab below +7.20 m Loft!)
	{"id": "shipwright_slipway_hall", "zone": "shipwright_yards", "label": "Shipwright Timber Slipway & Hull-Framing Hall",
		"x0": -38.0, "x1": -20.0, "z0": 18.0, "z1": 38.0, "y": 2.4, "h": 4.3},
	{"id": "caulking_steam_shed", "zone": "shipwright_yards", "label": "Pitch-Caulking Furnace & Plank Steam-Box Shed",
		"x0": -44.0, "x1": -38.0, "z0": 14.0, "z1": 38.0, "y": 2.4, "h": 4.3},
	{"id": "shipwright_east_bay", "zone": "shipwright_yards", "label": "Sawpit Trestle & Keel-Timber Transfer Bay",
		"x0": -20.0, "x1": -14.0, "z0": 14.0, "z1": 38.0, "y": 2.4, "h": 4.3},

	# Zone VIII: sail_cordage_loft (5 rooms: Twin Switchback Stairs + +7.20 m Sail Loft, 44 m Rope-Walk & Chart Room!)
	{"id": "loft_west_stair", "zone": "sail_cordage_loft", "label": "West Sail-Loft Timber Switchback Stair",
		"x0": -44.0, "x1": -38.0, "z0": 38.0, "z1": 44.0, "y": 2.4, "h": 9.6},
	{"id": "loft_east_stair", "zone": "sail_cordage_loft", "label": "East Rope-Walk Timber Switchback Stair",
		"x0": -20.0, "x1": -14.0, "z0": 38.0, "z1": 44.0, "y": 2.4, "h": 9.6},
	{"id": "sail_making_floor", "zone": "sail_cordage_loft", "label": "Upper Louvered Sail-Making Loft (+7.2 m)",
		"x0": -44.0, "x1": -24.0, "z0": 18.0, "z1": 38.0, "y": 7.2, "h": 5.4},
	{"id": "rope_walk_gallery", "zone": "sail_cordage_loft", "label": "44 m Hemp Cordage & Rope-Walk Gallery (+7.2 m)",
		"x0": -24.0, "x1": 16.0, "z0": 28.0, "z1": 38.0, "y": 7.2, "h": 5.4},
	{"id": "harbourmaster_chart_room", "zone": "sail_cordage_loft", "label": "Harbourmaster's Lake Qiblai Depth & Chart Room (+7.2 m)",
		"x0": -24.0, "x1": -14.0, "z0": 18.0, "z1": 28.0, "y": 7.2, "h": 5.4},
]

## 44 face-aligned zero-dead-end links uniting all 34 rooms across 8 zones & 6 vertical levels!
const LINKS: Array[Dictionary] = [
	# Zone I: South Pier Spine & Connections
	{"a": "pier_root_apron", "b": "south_pier_crane_deck", "at": Vector3(24.0, 3.6, -3.0), "w": 8.0, "h": 8.0},
	{"a": "south_pier_crane_deck", "b": "south_pier_berth_walk", "at": Vector3(44.0, 3.6, -3.0), "w": 8.0, "h": 8.0},
	{"a": "pier_root_apron", "b": "warehouse_quay_apron", "at": Vector3(6.0, 2.4, 0.0), "w": 6.0, "h": 8.0},
	{"a": "pier_root_apron", "b": "customs_verandah", "at": Vector3(15.0, 2.4, 4.0), "w": 8.0, "h": 4.2},

	# Zone II: Lower Quay Contraband Stair, Under-Pier Arches, Sluice Vault & +18.5 m Lighthouse Loop
	{"a": "pier_root_apron", "b": "contraband_quay_stair", "at": Vector3(14.5, 2.4, -10.0), "w": 2.4, "h": 3.4},
	{"a": "contraband_quay_stair", "b": "under_pier_arches", "at": Vector3(26.0, 0.2, -10.0), "w": 2.4, "h": 2.5},
	{"a": "under_pier_arches", "b": "pier_sluice_vault", "at": Vector3(52.0, 0.2, -3.0), "w": 3.2, "h": 2.5},
	{"a": "pier_sluice_vault", "b": "lighthouse_sluice_stair", "at": Vector3(56.0, 0.2, 3.0), "w": 2.2, "h": 2.5},
	{"a": "lighthouse_sluice_stair", "b": "lighthouse_tower_shaft", "at": Vector3(61.0, 3.6, 3.0), "w": 2.2, "h": 2.8},
	{"a": "south_pier_berth_walk", "b": "lighthouse_tower_shaft", "at": Vector3(52.0, 3.6, -3.0), "w": 2.8, "h": 3.2},
	{"a": "lighthouse_tower_shaft", "b": "lighthouse_lantern_belfry", "at": Vector3(53.3, 18.5, 0.5), "w": 2.2, "h": 3.2},

	# Zone III: Badgir-Cooled Customs & Locked Manifest Vault
	{"a": "customs_verandah", "b": "customs_manifest_hall", "at": Vector3(15.0, 2.4, 12.0), "w": 3.8, "h": 3.6},
	{"a": "customs_verandah", "b": "serai_waterfront_arcade", "at": Vector3(24.0, 2.4, 8.0), "w": 4.0, "h": 3.6},
	{"a": "customs_manifest_hall", "b": "treasury_manifest_vault", "at": Vector3(20.0, 2.4, 28.0), "w": 2.4, "h": 3.0},
	{"a": "customs_manifest_hall", "b": "warehouse_trade_aisle", "at": Vector3(6.0, 2.4, 20.0), "w": 2.8, "h": 3.2},
	{"a": "customs_manifest_hall", "b": "oil_drum_yard", "at": Vector3(11.0, 2.4, 28.0), "w": 2.6, "h": 3.0},
	{"a": "customs_manifest_hall", "b": "serai_courtyard", "at": Vector3(24.0, 2.4, 20.0), "w": 3.0, "h": 3.4},

	# Zone IV: Bonded Harbour Warehouses & Oil-Drum Yard
	{"a": "warehouse_quay_apron", "b": "warehouse_timber_aisle", "at": Vector3(-9.0, 2.4, 4.0), "w": 3.6, "h": 3.8},
	{"a": "warehouse_quay_apron", "b": "warehouse_trade_aisle", "at": Vector3(1.0, 2.4, 4.0), "w": 3.6, "h": 3.8},
	{"a": "warehouse_timber_aisle", "b": "warehouse_trade_aisle", "at": Vector3(-4.0, 2.4, 16.0), "w": 4.0, "h": 4.0},
	{"a": "warehouse_timber_aisle", "b": "oil_drum_yard", "at": Vector3(-9.0, 2.4, 28.0), "w": 2.8, "h": 3.2},
	{"a": "warehouse_trade_aisle", "b": "oil_drum_yard", "at": Vector3(1.0, 2.4, 28.0), "w": 2.8, "h": 3.2},
	{"a": "warehouse_quay_apron", "b": "drydock_east_rim", "at": Vector3(-14.0, 2.4, 0.0), "w": 5.0, "h": 8.0},

	# Zone V: Waterfront Serai, Boatmen's Taproom & 22 km Portage Wagon Corrals
	{"a": "serai_waterfront_arcade", "b": "boatmens_taproom", "at": Vector3(40.0, 2.4, 9.0), "w": 3.0, "h": 3.2},
	{"a": "serai_waterfront_arcade", "b": "serai_courtyard", "at": Vector3(32.0, 2.4, 14.0), "w": 6.0, "h": 4.0},
	{"a": "serai_courtyard", "b": "boatmens_taproom", "at": Vector3(40.0, 2.4, 19.0), "w": 2.8, "h": 3.2},
	{"a": "boatmens_taproom", "b": "serai_stable_arcade", "at": Vector3(47.0, 2.4, 24.0), "w": 2.6, "h": 3.0},
	{"a": "serai_courtyard", "b": "serai_stable_arcade", "at": Vector3(40.0, 2.4, 29.0), "w": 4.0, "h": 3.4},
	{"a": "serai_courtyard", "b": "wagon_corral_yard", "at": Vector3(32.0, 2.4, 34.0), "w": 6.0, "h": 8.0},
	{"a": "serai_stable_arcade", "b": "wagon_corral_yard", "at": Vector3(47.0, 2.4, 34.0), "w": 4.0, "h": 3.4},
	{"a": "treasury_manifest_vault", "b": "serai_courtyard", "at": Vector3(24.0, 2.4, 31.0), "w": 2.0, "h": 2.8},

	# Zone VI: Graving Drydock & Pump-Cellar
	{"a": "drydock_east_rim", "b": "shipwright_east_bay", "at": Vector3(-17.0, 2.4, 14.0), "w": 4.0, "h": 3.6},
	{"a": "drydock_west_rim", "b": "caulking_steam_shed", "at": Vector3(-41.0, 2.4, 14.0), "w": 4.0, "h": 3.6},
	{"a": "drydock_south_stair_bay", "b": "drydock_basin_floor", "at": Vector3(-29.0, -1.8, 14.0), "w": 6.0, "h": 6.0},
	{"a": "drydock_south_stair_bay", "b": "shipwright_slipway_hall", "at": Vector3(-29.0, 2.4, 18.0), "w": 6.0, "h": 3.6},
	{"a": "drydock_basin_floor", "b": "drydock_pump_cellar", "at": Vector3(-38.0, -1.8, 6.0), "w": 2.6, "h": 2.8},

	# Zone VII: Shipwright Yards
	{"a": "shipwright_slipway_hall", "b": "caulking_steam_shed", "at": Vector3(-38.0, 2.4, 28.0), "w": 4.0, "h": 3.6},
	{"a": "shipwright_slipway_hall", "b": "shipwright_east_bay", "at": Vector3(-20.0, 2.4, 28.0), "w": 4.0, "h": 3.6},
	{"a": "shipwright_east_bay", "b": "warehouse_timber_aisle", "at": Vector3(-14.0, 2.4, 22.0), "w": 3.4, "h": 3.6},
	{"a": "shipwright_east_bay", "b": "oil_drum_yard", "at": Vector3(-14.0, 2.4, 33.0), "w": 2.8, "h": 3.2},

	# Zone VIII: Twin Loft Stairs & Upper Sail-Making / 44 m Rope-Walk / Chart Room (+7.20 m)
	{"a": "caulking_steam_shed", "b": "loft_west_stair", "at": Vector3(-41.0, 2.4, 38.0), "w": 2.4, "h": 3.2},
	{"a": "loft_west_stair", "b": "sail_making_floor", "at": Vector3(-41.0, 7.2, 38.0), "w": 2.4, "h": 3.2},
	{"a": "shipwright_east_bay", "b": "loft_east_stair", "at": Vector3(-17.0, 2.4, 38.0), "w": 2.4, "h": 3.2},
	{"a": "loft_east_stair", "b": "rope_walk_gallery", "at": Vector3(-17.0, 7.2, 38.0), "w": 2.4, "h": 3.2},
	{"a": "sail_making_floor", "b": "rope_walk_gallery", "at": Vector3(-24.0, 7.2, 33.0), "w": 5.0, "h": 3.8},
	{"a": "sail_making_floor", "b": "harbourmaster_chart_room", "at": Vector3(-24.0, 7.2, 23.0), "w": 4.0, "h": 3.6},
	{"a": "rope_walk_gallery", "b": "harbourmaster_chart_room", "at": Vector3(-19.0, 7.2, 28.0), "w": 3.6, "h": 3.6},
]


static func room_by_id(rid: String) -> Dictionary:
	for r: Dictionary in ROOMS:
		if str(r["id"]) == rid:
			return r
	return {}


static func zone_frames() -> Dictionary:
	var out := {}
	for zid: String in ORDER:
		var z: Dictionary = ZONES[zid]
		out[zid] = Transform3D(Basis.IDENTITY, z["frame"] as Vector3)
	return out


static func all_rooms_runtime() -> Array:
	var out: Array = []
	for r: Dictionary in ROOMS:
		out.append({
			"id": r["id"],
			"zone": r["zone"],
			"label": r["label"],
			"box": AABB(
				Vector3(float(r["x0"]), float(r["y"]), float(r["z0"])),
				Vector3(float(r["x1"]) - float(r["x0"]), float(r["h"]), float(r["z1"]) - float(r["z0"]))
			),
		})
	return out


## Structural, 3D overlap, Qiblai-wall clearance, uncut-channel, reachability & link audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity, Qiblai Outer Wall clearance (>= 52.0 m) & uncut river/lake channels
	for r: Dictionary in ROOMS:
		var rid := str(r["id"])
		if by_id.has(rid):
			faults.append("duplicate room id: " + rid)
		by_id[rid] = r
		if not ZONES.has(str(r["zone"])):
			faults.append("unknown zone for room: " + rid)
		var x0 := float(r["x0"]); var x1 := float(r["x1"])
		var z0 := float(r["z0"]); var z1 := float(r["z1"])
		var h := float(r["h"])
		if x1 <= x0 + 0.5 or z1 <= z0 + 0.5 or h < 2.6:
			faults.append("degenerate room bounds: " + rid)
		if z1 > QIBLAI_WALL_Z - 52.0:
			faults.append("room violates >= 52 m Qiblai Outer Wall clearance: %s (z1=%.1f)" % [rid, z1])
		if z0 < CATARACT_NORTH_Z - 0.01:
			faults.append("room intrudes into uncut xd.river.16 cataract channel: %s (z0=%.1f)" % [rid, z0])
		if x1 > 64.01:
			faults.append("room intrudes into open Lake Qiblai east channel: %s (x1=%.1f)" % [rid, x1])

	# 2. Pairwise 3D interior volume overlap check (epsilon 0.05 m)
	var eps := 0.05
	for i in ROOMS.size():
		var a: Dictionary = ROOMS[i]
		for j in range(i + 1, ROOMS.size()):
			var b: Dictionary = ROOMS[j]
			var ox := minf(float(a["x1"]), float(b["x1"])) - maxf(float(a["x0"]), float(b["x0"]))
			var oz := minf(float(a["z1"]), float(b["z1"])) - maxf(float(a["z0"]), float(b["z0"]))
			var oy := minf(float(a["y"]) + float(a["h"]), float(b["y"]) + float(b["h"])) - maxf(float(a["y"]), float(b["y"]))
			if ox > eps and oz > eps and oy > eps:
				faults.append("3D volume overlap between %s and %s (%.2fx%.2fx%.2f)" % [a["id"], b["id"], ox, oy, oz])

	# 3. Link validation & adjacency graph
	var adj := {}
	for rid: String in by_id:
		adj[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		if not by_id.has(a) or not by_id.has(b):
			faults.append("link references missing room: %s <-> %s" % [a, b])
			continue
		var w := float(lk["w"]); var h := float(lk["h"])
		if w < 1.50 or h < 2.30:
			faults.append("link too narrow/low: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)

	# 4. Full reachability from pier_root_apron
	var seen := {"pier_root_apron": true}
	var q: Array[String] = ["pier_root_apron"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from pier_root_apron: " + rid)

	return faults
