extends RefCounted
## PLANETARY 3D WATER-COLUMN, HYDROSTATIC, OPTICAL & HYDROCHEMICAL SOLVER (`godot/deeps/dp_phys.gd`).
##
## Pure deterministic `[G data]` solver covering all 7 Scale-Model-5.1 Hydro-Provinces and 18 `deeps` stations
## from `+6,116 m` subglacial oceans (`0.74 atm`) down to `-2,600 m` hyperbaric rift seas (`2.21 atm`) and
## hydrostatic depths from `0 m` to `2,448.0 m` (`184.3 atm` under Krator's `g = 7.4 m/s^2` / `0.75 g`).
##
## Physics laws locked to `LORE.md`, `biomes/deeps/PLAN.md`, and `Scale Model 5.1`:
##   - Surface air pressure: P_air(wl_m) = 1.60 * exp(-wl_m / 8000.0) atm
##   - Hydrostatic pressure: P(d) = P_air + integral_0^d (rho(z') * 7.4 / 101325.0) dz'
##     (~0.0730 atm/m freshwater, ~0.0748 atm/m ocean/Ring Sea, ~0.0935 atm/m hypersaline 1,280 kg/m^3 brine)
##   - Strict Canon Bioluminescence Law: `biolum_allowed == true` ONLY in oxygenated Western Outer Ocean
##     mesopelagic/bathypelagic/hadal waters (`arch_lostcity`, `tsunami_hadal`); strictly `false` in the
##     blind anoxic Ring Sea (`hook_fleet`, `ring_smokers`), Soda Brine (`silkhead_brine`), Phreatic Karst,
##     Galvanic Maar, and Subglacial Dark (`0` gratuitous biological emission).

const G_KRATOR := 7.4
const ATM_PA := 101325.0

## Dive modes selectable in `biome_testbed.gd` or programmatic tests:
##   - "free_dive"        : unadapted human breath-hold diver (guards: none)
##   - "hykkousoi_gill"   : water-breathing Hykkousoi citizen (guards `submerged-drown` 1.0 in O2 water, `0.0` against `h2s-still` & `>22 atm` crush!)
##   - "paktong_bell"     : winched open-bottom Paktong & Rock-Crystal air-pocket bell (`<= 12 atm` / `~140 m`, air pocket inside bell radius)
##   - "ancient_sub"      : sealed Ancient `slSub` / Salvage Pod (`guards` drown, h2s, limnic, acid, scald, and crush up to `95 atm` / `~1,250 m`)
##   - "dalab_bathysphere": high-pressure Dalab (`Ledge`) titanium/rock-crystal bathysphere (`guards` all underwater hazards up to `200 atm` / `2,448+ m`)
const DIVE_MODES := ["free_dive", "hykkousoi_gill", "paktong_bell", "ancient_sub", "dalab_bathysphere"]

## 18 Station Bathymetric & Hydrochemical Presets (Scale Model 5.1 pixel-verified)
## Note: In local station scene coordinates, `water_y` is the station's local water-surface reference height
## (or virtual surface reference above deep benthic slices so `depth_m = water_y - y` matches true planetary depth!).
const STATION_PRESETS := {
	# ---- PROVINCE B: THE RING SEA (`WL = -1,500.2 m`, `1.93 atm`, permanent meromictic two-storey sea) ----
	"ys_shelf": {
		"province": "B_ring_sea",
		"title": "Ring Sea · Drowned Lower Ys & Karst Cenote Shelf (0-80 m)",
		"px": Vector2(789.0, 738.0),
		"wl_m": -1500.2,
		"surface_y": 0.0,
		"rho_upper": 1024.0,
		"rho_lower": 1032.0,
		"chemocline_depth_m": 185.0,
		"chemocline_half_w": 14.0,
		"chemocline_kind": "h2s_still",
		"temp_surf_c": 34.0,
		"temp_deep_c": 30.5,
		"o2_surf_mg_l": 14.4,
		"ph_upper": 8.1,
		"ph_lower": 7.2,
		"secchi_m": 32.0,
		"sigma_abs": Vector3(0.19, 0.058, 0.044),
		"scatter_shallow": Vector3(0.048, 0.235, 0.265),
		"scatter_deep": Vector3(0.008, 0.062, 0.095),
		"chemocline_tint": Vector3(0.62, 0.44, 0.50),
		"roofed": "open",
		"biolum_allowed": false,
		"default_dive_mode": "hykkousoi_gill",
	},
	"still_edge": {
		"province": "B_ring_sea",
		"title": "Ring Sea · Nacre Sanctuary on the Lip of The Still (140-230 m)",
		"px": Vector2(785.0, 755.0),
		"wl_m": -1500.2,
		"surface_y": 180.0,
		"rho_upper": 1024.0,
		"rho_lower": 1034.0,
		"chemocline_depth_m": 184.0,
		"chemocline_half_w": 13.0,
		"chemocline_kind": "h2s_still",
		"temp_surf_c": 33.5,
		"temp_deep_c": 30.0,
		"o2_surf_mg_l": 14.2,
		"ph_upper": 8.05,
		"ph_lower": 7.1,
		"secchi_m": 34.0,
		"sigma_abs": Vector3(0.22, 0.072, 0.042),
		"scatter_shallow": Vector3(0.024, 0.092, 0.145),
		"scatter_deep": Vector3(0.012, 0.028, 0.056),
		"chemocline_tint": Vector3(0.76, 0.56, 0.62),
		"roofed": "open_deep",
		"biolum_allowed": false,
		"default_dive_mode": "hykkousoi_gill",
	},
	"black_tide": {
		"province": "B_ring_sea",
		"title": "Ring Sea · Cyclone Seiche Black-Tide Upwelling Reef (5-160 m)",
		"px": Vector2(812.0, 742.0),
		"wl_m": -1500.2,
		"surface_y": 0.0,
		"rho_upper": 1024.0,
		"rho_lower": 1034.0,
		"chemocline_depth_m": 34.0, # Storm-tilted internal seiche sloshing The Still into the photic reef!
		"chemocline_half_w": 11.0,
		"chemocline_kind": "h2s_still",
		"temp_surf_c": 33.0,
		"temp_deep_c": 29.8,
		"o2_surf_mg_l": 11.5,
		"ph_upper": 7.85,
		"ph_lower": 7.05,
		"secchi_m": 16.0,
		"sigma_abs": Vector3(0.26, 0.098, 0.088),
		"scatter_shallow": Vector3(0.085, 0.145, 0.135),
		"scatter_deep": Vector3(0.045, 0.042, 0.048),
		"chemocline_tint": Vector3(0.68, 0.52, 0.56),
		"roofed": "open",
		"biolum_allowed": false,
		"default_dive_mode": "paktong_bell",
	},
	"hook_fleet": {
		"province": "B_ring_sea",
		"title": "Ring Sea · Hook Basin Preserved Cataclysm Naval Task-Force (700-888 m)",
		"px": Vector2(977.0, 793.0),
		"wl_m": -1500.2,
		"surface_y": 790.0,
		"rho_upper": 1024.0,
		"rho_lower": 1035.0,
		"chemocline_depth_m": 210.0,
		"chemocline_half_w": 16.0,
		"chemocline_kind": "h2s_still",
		"temp_surf_c": 34.0,
		"temp_deep_c": 30.2,
		"o2_surf_mg_l": 14.0,
		"ph_upper": 8.1,
		"ph_lower": 6.95,
		"secchi_m": 26.0,
		"sigma_abs": Vector3(0.28, 0.11, 0.095),
		"scatter_shallow": Vector3(0.008, 0.014, 0.018),
		"scatter_deep": Vector3(0.004, 0.007, 0.009),
		"chemocline_tint": Vector3(0.55, 0.42, 0.46),
		"roofed": "abyssal_dark",
		"biolum_allowed": false,
		"default_dive_mode": "ancient_sub",
	},
	"ring_smokers": {
		"province": "B_ring_sea",
		"title": "Ring Sea · Acidic Sulphide Black-Smoker Chimney Forest (620-917 m)",
		"px": Vector2(925.0, 845.0),
		"wl_m": -1500.2,
		"surface_y": 760.0,
		"rho_upper": 1024.0,
		"rho_lower": 1036.0,
		"chemocline_depth_m": 220.0,
		"chemocline_half_w": 16.0,
		"chemocline_kind": "h2s_still",
		"temp_surf_c": 34.0,
		"temp_deep_c": 32.5,
		"o2_surf_mg_l": 14.0,
		"ph_upper": 8.1,
		"ph_lower": 5.4,
		"secchi_m": 22.0,
		"sigma_abs": Vector3(0.30, 0.13, 0.11),
		"scatter_shallow": Vector3(0.010, 0.012, 0.014),
		"scatter_deep": Vector3(0.005, 0.006, 0.007),
		"chemocline_tint": Vector3(0.50, 0.38, 0.40),
		"roofed": "abyssal_dark",
		"biolum_allowed": false,
		"default_dive_mode": "ancient_sub",
	},

	# ---- PROVINCE A: WESTERN / NW OUTER OCEAN (`WL = 0.0 m`, `1.60 atm`, open oxygenated tidal ocean) ----
	"farside_kelp": {
		"province": "A_outer_ocean",
		"title": "Outer Ocean · Farside Giant Kelp Cathedral & Sponge Bioherm Wall (0-95 m)",
		"px": Vector2(268.0, 575.0),
		"wl_m": 0.0,
		"surface_y": 0.0,
		"rho_upper": 1025.0,
		"rho_lower": 1027.0,
		"chemocline_depth_m": 9999.0, # Fully oxygenated open ocean!
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": 27.0,
		"temp_deep_c": 14.0,
		"o2_surf_mg_l": 11.8,
		"ph_upper": 8.15,
		"ph_lower": 8.05,
		"secchi_m": 28.0,
		"sigma_abs": Vector3(0.21, 0.064, 0.052),
		"scatter_shallow": Vector3(0.036, 0.195, 0.215),
		"scatter_deep": Vector3(0.008, 0.055, 0.082),
		"chemocline_tint": Vector3(0.0, 0.0, 0.0),
		"roofed": "open",
		"biolum_allowed": false,
		"default_dive_mode": "free_dive",
	},
	"arch_lostcity": {
		"province": "A_outer_ocean",
		"title": "Outer Ocean · Drownlands Trench & pH 11.5 Lost-City Brucite Towers (85-340 m)",
		"px": Vector2(152.0, 488.0),
		"wl_m": 0.0,
		"surface_y": 210.0,
		"rho_upper": 1025.0,
		"rho_lower": 1028.0,
		"chemocline_depth_m": 9999.0,
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": 28.0,
		"temp_deep_c": 11.5,
		"o2_surf_mg_l": 11.4,
		"ph_upper": 8.2,
		"ph_lower": 11.2, # Alkaline Lost-City serpentinite-brucite fluid plumes!
		"secchi_m": 38.0,
		"sigma_abs": Vector3(0.20, 0.056, 0.036),
		"scatter_shallow": Vector3(0.018, 0.088, 0.138),
		"scatter_deep": Vector3(0.006, 0.032, 0.064),
		"chemocline_tint": Vector3(0.45, 0.78, 0.82),
		"roofed": "open_deep",
		"biolum_allowed": true,
		"default_dive_mode": "paktong_bell",
	},
	"tsunami_hadal": {
		"province": "A_outer_ocean",
		"title": "Outer Ocean · Oxygenated Tsunami Trench & Leviathan Whale-Fall (750-1,080 m)",
		"px": Vector2(205.0, 561.0),
		"wl_m": 0.0,
		"surface_y": 960.0,
		"rho_upper": 1025.0,
		"rho_lower": 1029.0,
		"chemocline_depth_m": 9999.0,
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": 28.0,
		"temp_deep_c": 4.5, # Cold oxygenated thermohaline trench water!
		"o2_surf_mg_l": 11.6,
		"ph_upper": 8.15,
		"ph_lower": 7.9,
		"secchi_m": 42.0,
		"sigma_abs": Vector3(0.22, 0.062, 0.038),
		"scatter_shallow": Vector3(0.005, 0.014, 0.028),
		"scatter_deep": Vector3(0.002, 0.006, 0.014),
		"chemocline_tint": Vector3(0.0, 0.0, 0.0),
		"roofed": "abyssal_dark",
		"biolum_allowed": true, # Sighted open-ocean predators & counter-illuminating Biosphere III cephalopods!
		"default_dive_mode": "ancient_sub",
	},

	# ---- PROVINCE C: WESTERN CONTINENTAL GREAT LAKES & ALPINE FJORDS ----
	"dorado_sunken": {
		"province": "C_great_lakes",
		"title": "Great Lakes · Dorado Drowned Metropolis & Breached Reactor Crater (0-484 m)",
		"px": Vector2(483.0, 964.0),
		"wl_m": 17.4,
		"surface_y": 0.0,
		"rho_upper": 1004.0,
		"rho_lower": 1008.0,
		"chemocline_depth_m": 9999.0,
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": 26.0,
		"temp_deep_c": 12.0,
		"o2_surf_mg_l": 10.8,
		"ph_upper": 7.8,
		"ph_lower": 7.5,
		"secchi_m": 24.0,
		"sigma_abs": Vector3(0.22, 0.068, 0.078), # Jade-marl Carcosa/Ancient's-Valley tint
		"scatter_shallow": Vector3(0.042, 0.195, 0.168),
		"scatter_deep": Vector3(0.010, 0.052, 0.048),
		"chemocline_tint": Vector3(0.0, 0.0, 0.0),
		"roofed": "open",
		"biolum_allowed": false,
		"default_dive_mode": "paktong_bell",
	},
	"shim_fjord_deep": {
		"province": "C_great_lakes",
		"title": "Great Lakes & Fjords · Lake of Shim & Clockwork Alpine Fjord Wall (40-771 m)",
		"px": Vector2(643.0, 1125.0),
		"wl_m": -9.2,
		"surface_y": 320.0,
		"rho_upper": 1000.0,
		"rho_lower": 1001.0,
		"chemocline_depth_m": 9999.0,
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": 19.0,
		"temp_deep_c": 4.2,
		"o2_surf_mg_l": 12.2,
		"ph_upper": 7.7,
		"ph_lower": 7.6,
		"secchi_m": 40.0,
		"sigma_abs": Vector3(0.20, 0.058, 0.046),
		"scatter_shallow": Vector3(0.016, 0.078, 0.105),
		"scatter_deep": Vector3(0.005, 0.024, 0.038),
		"chemocline_tint": Vector3(0.0, 0.0, 0.0),
		"roofed": "open_deep",
		"biolum_allowed": false,
		"default_dive_mode": "ancient_sub",
	},

	# ---- PROVINCE D: NORTHERN RELIC DAM SODA & HYPERSALINE BRINE SEAS ----
	"silkhead_brine": {
		"province": "D_soda_brine",
		"title": "Relic Dam & Soda Seas · Drowned Megadam & 420 m Abyssal Brine Shoreline (30-960 m)",
		"px": Vector2(915.0, 444.0),
		"wl_m": -59.8,
		"surface_y": 425.0,
		"rho_upper": 1048.0,
		"rho_lower": 1280.0, # Hyper-dense pickled halite-trona abyssal brine pool!
		"chemocline_depth_m": 420.0,
		"chemocline_half_w": 4.5, # Razor-sharp specular underwater brine-lake shoreline!
		"chemocline_kind": "brine_halocline",
		"temp_surf_c": 28.0,
		"temp_deep_c": 24.5,
		"o2_surf_mg_l": 8.4,
		"ph_upper": 9.9,
		"ph_lower": 10.4,
		"secchi_m": 28.0,
		"sigma_abs": Vector3(0.21, 0.075, 0.086),
		"scatter_shallow": Vector3(0.022, 0.068, 0.064),
		"scatter_deep": Vector3(0.008, 0.022, 0.020),
		"chemocline_tint": Vector3(0.72, 0.84, 0.78),
		"roofed": "abyssal_dark",
		"biolum_allowed": false,
		"default_dive_mode": "ancient_sub",
	},

	# ---- PROVINCE E: RIFT GRABEN, BAIKAL-CLASS RIM FAULT LAKES & XANADU CALDERA ----
	"baikal_glass_abyss": {
		"province": "E_rift_baikal",
		"title": "Rift-Rim Graben · 2,448 m Ultra-Clear Fault-Mirror Abyss (0-2,448 m | 184.3 atm)",
		"px": Vector2(534.0, 1390.0),
		"wl_m": 3271.7,
		"surface_y": 2380.0,
		"rho_upper": 1000.0,
		"rho_lower": 1002.0,
		"chemocline_depth_m": 9999.0, # Fully oxygenated all the way to 2,448 m!
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": 8.5,
		"temp_deep_c": 3.4,
		"o2_surf_mg_l": 11.9,
		"ph_upper": 7.6,
		"ph_lower": 7.5,
		"secchi_m": 65.0, # Ultra-oligotrophic sapphire clarity!
		"sigma_abs": Vector3(0.15, 0.036, 0.022),
		"scatter_shallow": Vector3(0.008, 0.038, 0.086),
		"scatter_deep": Vector3(0.003, 0.014, 0.036),
		"chemocline_tint": Vector3(0.0, 0.0, 0.0),
		"roofed": "abyssal_dark",
		"biolum_allowed": false,
		"default_dive_mode": "dalab_bathysphere",
	},
	"cthonos_limnic": {
		"province": "E_rift_baikal",
		"title": "Rift Trough · Cthonos Gas-Charged Limnic Graben Trench (180-1,153 m | 88.2 atm)",
		"px": Vector2(508.0, 1516.0),
		"wl_m": -1442.8,
		"surface_y": 1060.0,
		"rho_upper": 1006.0,
		"rho_lower": 1018.0,
		"chemocline_depth_m": 260.0,
		"chemocline_half_w": 18.0,
		"chemocline_kind": "limnic_co2",
		"temp_surf_c": 31.0,
		"temp_deep_c": 34.5, # Geothermally warmed CO2/CH4 clathrate-charged hypolimnion!
		"o2_surf_mg_l": 13.2,
		"ph_upper": 8.0,
		"ph_lower": 6.1,
		"secchi_m": 28.0,
		"sigma_abs": Vector3(0.24, 0.072, 0.064),
		"scatter_shallow": Vector3(0.010, 0.026, 0.034),
		"scatter_deep": Vector3(0.004, 0.011, 0.016),
		"chemocline_tint": Vector3(0.42, 0.68, 0.74),
		"roofed": "abyssal_dark",
		"biolum_allowed": false,
		"default_dive_mode": "dalab_bathysphere",
	},
	"sunless_alph": {
		"province": "E_rift_baikal",
		"title": "Xanadu & Sunless Sea · Erewhon Throat & Flooded Marble Pleasure-Vaults (20-924 m)",
		"px": Vector2(862.0, 1502.0),
		"wl_m": -520.1,
		"surface_y": 380.0,
		"rho_upper": 1000.0,
		"rho_lower": 1001.0,
		"chemocline_depth_m": 9999.0,
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": 24.0,
		"temp_deep_c": 15.0,
		"o2_surf_mg_l": 11.2,
		"ph_upper": 7.8,
		"ph_lower": 7.8,
		"secchi_m": 36.0,
		"sigma_abs": Vector3(0.21, 0.052, 0.062), # Deep Xanadu jade
		"scatter_shallow": Vector3(0.010, 0.048, 0.044),
		"scatter_deep": Vector3(0.004, 0.018, 0.017),
		"chemocline_tint": Vector3(0.0, 0.0, 0.0),
		"roofed": "cavern_vault",
		"biolum_allowed": false,
		"default_dive_mode": "paktong_bell",
	},

	# ---- PROVINCE F: SPECIALIZED HYDROTHERMAL AIR-BELL & CHEMICAL MAARS ----
	"spider_airbells": {
		"province": "F_hydrothermal_maar",
		"title": "Hydrothermal Crater · Spider Lake Submerged Silk Air-Bell Towns (0-63 m)",
		"px": Vector2(1328.0, 228.0),
		"wl_m": 1460.0,
		"surface_y": 0.0,
		"rho_upper": 1002.0,
		"rho_lower": 1003.0,
		"chemocline_depth_m": 9999.0,
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": 26.0,
		"temp_deep_c": 34.0, # Polymictic alkaline travertine vents warming the crater bed
		"o2_surf_mg_l": 9.8,
		"ph_upper": 8.6,
		"ph_lower": 8.9,
		"secchi_m": 22.0,
		"sigma_abs": Vector3(0.18, 0.062, 0.092), # Warm amber-emerald crater optics
		"scatter_shallow": Vector3(0.068, 0.215, 0.165),
		"scatter_deep": Vector3(0.022, 0.075, 0.056),
		"chemocline_tint": Vector3(0.0, 0.0, 0.0),
		"roofed": "open",
		"biolum_allowed": false,
		"default_dive_mode": "free_dive",
	},
	"galvanic_maar": {
		"province": "F_hydrothermal_maar",
		"title": "Chemical Maars · Electrolyte Copper-Dendrite Sump & CO2 Patera (0-90 m)",
		"px": Vector2(1601.5, 1388.6),
		"wl_m": 1997.0,
		"surface_y": 0.0,
		"rho_upper": 1038.0,
		"rho_lower": 1064.0,
		"chemocline_depth_m": 46.0,
		"chemocline_half_w": 7.0,
		"chemocline_kind": "limnic_co2",
		"temp_surf_c": 29.0,
		"temp_deep_c": 41.0,
		"o2_surf_mg_l": 4.2,
		"ph_upper": 2.4, # Ferric-sulphate copper electrolyte battery sump!
		"ph_lower": 1.9,
		"secchi_m": 18.0,
		"sigma_abs": Vector3(0.085, 0.215, 0.340), # Ferric iron absorbs blue/green first -> glowing amber-crimson transmission!
		"scatter_shallow": Vector3(0.195, 0.082, 0.024),
		"scatter_deep": Vector3(0.068, 0.022, 0.006),
		"chemocline_tint": Vector3(0.68, 0.36, 0.14),
		"roofed": "open",
		"biolum_allowed": false,
		"default_dive_mode": "paktong_bell",
	},

	# ---- PROVINCE G: FLOODED PHREATIC KARST, ACTIVE NAICA & HIGH-CRYOSPHERE SUBGLACIAL SEAS ----
	"phreatic_karst": {
		"province": "G_roofed_phreatic_subglacial",
		"title": "Flooded Karst · 495 nm Sapphire Resurgence Road & Active 55 C Naica Sump (15-160 m)",
		"px": Vector2(745.0, 728.0),
		"wl_m": -1480.0,
		"surface_y": 75.0,
		"rho_upper": 1001.0,
		"rho_lower": 1012.0,
		"chemocline_depth_m": 9999.0,
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": 22.0,
		"temp_deep_c": 54.5, # Warm hypogene selenite-growing inner hall!
		"o2_surf_mg_l": 10.6,
		"ph_upper": 7.7,
		"ph_lower": 7.1,
		"secchi_m": 58.0, # Pure 495 nm sapphire karst spring clarity!
		"sigma_abs": Vector3(0.24, 0.044, 0.026),
		"scatter_shallow": Vector3(0.012, 0.095, 0.145),
		"scatter_deep": Vector3(0.004, 0.032, 0.056),
		"chemocline_tint": Vector3(0.0, 0.0, 0.0),
		"roofed": "cavern_vault",
		"biolum_allowed": false,
		"default_dive_mode": "hykkousoi_gill",
	},
	"outlands_subglacial": {
		"province": "G_roofed_phreatic_subglacial",
		"title": "High Cryosphere · +6,116 m Subglacial Blue-Ice Cathedral & Brinicle Oasis (15-379 m)",
		"px": Vector2(1754.0, 687.0),
		"wl_m": 6115.8,
		"surface_y": 240.0,
		"rho_upper": 1002.0,
		"rho_lower": 1014.0,
		"chemocline_depth_m": 9999.0,
		"chemocline_half_w": 20.0,
		"chemocline_kind": "none",
		"temp_surf_c": -1.8, # Supercooled sub-ice contact generating brinicles!
		"temp_deep_c": 8.5,  # Geothermal oasis on the 379 m floor
		"o2_surf_mg_l": 12.6,
		"ph_upper": 7.9,
		"ph_lower": 7.6,
		"secchi_m": 52.0,
		"sigma_abs": Vector3(0.20, 0.046, 0.028),
		"scatter_shallow": Vector3(0.018, 0.115, 0.185),
		"scatter_deep": Vector3(0.005, 0.034, 0.068),
		"chemocline_tint": Vector3(0.0, 0.0, 0.0),
		"roofed": "ice_ceiling",
		"biolum_allowed": false,
		"default_dive_mode": "ancient_sub",
	},
}


static func preset_for(station_id: String) -> Dictionary:
	if STATION_PRESETS.has(station_id):
		return STATION_PRESETS[station_id]
	return STATION_PRESETS["ys_shelf"]


static func air_pressure_atm(wl_m: float) -> float:
	return 1.60 * exp(-wl_m / 8000.0)


## Undulating chemocline/halocline depth `DEEPS.still(station_id, x, z, time_sec, seiche_k)` (metres below surface_y).
static func chemocline_depth_at(station_id: String, x: float, z: float, time_sec: float = 0.0, seiche_k: float = 0.0) -> float:
	var p := preset_for(station_id)
	var base_d := float(p.get("chemocline_depth_m", 9999.0))
	if base_d > 5000.0:
		return base_d
	var kind := str(p.get("chemocline_kind", "none"))
	if kind == "brine_halocline":
		# Dense 1.28 g/cm^3 brine lake has heavy slow internal capillary/gravity ripples (~0.35 m amplitude)
		return base_d + 0.32 * sin(x * 0.028 + time_sec * 0.35) + 0.24 * cos(z * 0.034 - time_sec * 0.28)
	# Ring Sea `The Still` or Limnic CO2 horizon: gentle internal Kelvin/Rossby wave + storm seiche tilt on `black_tide`
	var wave := 2.4 * sin(x * 0.009 + time_sec * 0.18) + 1.8 * cos(z * 0.011 - time_sec * 0.14)
	if station_id == "black_tide":
		var tilt := -0.14 * x + (18.0 * seiche_k) * sin(time_sec * 0.42 + x * 0.015)
		return maxf(6.0, base_d + tilt + wave * 1.35)
	return maxf(8.0, base_d + wave)


## Depth tier `1..6` matching Section 3 of the Global Deeps Proposal (`0-40 m`, `40-100 m`, `100-300 m`, `300-900 m`, `600-1153 m`, `1000-2448 m`).
static func depth_zone_tier(depth_m: float) -> int:
	if depth_m < 40.0:
		return 1
	elif depth_m < 100.0:
		return 2
	elif depth_m < 300.0:
		return 3
	elif depth_m < 600.0:
		return 4
	elif depth_m < 1160.0:
		return 5
	return 6


## Guard dictionary for `KHazard.ambient(vals, guard)` given one of the 5 `DIVE_MODES`.
static func guards_for_dive_mode(dive_mode: String, p_atm: float, in_air_pocket: bool = false) -> Dictionary:
	var g := {
		"submerged-drown": 1.0 if in_air_pocket else 0.0,
		"h2s-still": 0.0,
		"limnic-co2": 0.0,
		"hydrostatic-crush": 0.0,
		"cold": 0.0,
		"hot": 0.0,
		"acid-water": 0.0,
	}
	match dive_mode:
		"hykkousoi_gill":
			# Water-breathing rib-gills breathe dissolved O2 freely, tolerate up to ~24 atm (~300 m),
			# and are 100% defenseless against H2S below The Still or pH 2 acid water!
			g["submerged-drown"] = 1.0
			g["hydrostatic-crush"] = 1.0 if p_atm <= 22.0 else clampf(1.0 - (p_atm - 22.0) / 14.0, 0.0, 1.0)
		"paktong_bell":
			# Compressed-air Paktong diving bell & tethered brass-helmet air-suit rated up to 20 atm (~245 m):
			# shields diver inside dry compressed-air envelope from drown, H2S Still gas, and pH 2 acid water!
			g["submerged-drown"] = 1.0
			g["h2s-still"] = 1.0 if p_atm <= 20.0 else 0.35
			g["acid-water"] = 1.0
			g["hydrostatic-crush"] = 1.0 if p_atm <= 20.0 else clampf(1.0 - (p_atm - 20.0) / 12.0, 0.0, 1.0)
			g["cold"] = 0.65
		"ancient_sub":
			# Sealed Ancient `slSub` / Salvage Hard-Pod rated to 95 atm (~1,250 m): immune to drown, H2S, acid, cold, limnic CO2
			g["submerged-drown"] = 1.0
			g["h2s-still"] = 1.0
			g["limnic-co2"] = 1.0
			g["cold"] = 1.0
			g["hot"] = 0.85
			g["acid-water"] = 1.0
			g["hydrostatic-crush"] = 1.0 if p_atm <= 95.0 else clampf(1.0 - (p_atm - 95.0) / 28.0, 0.0, 1.0)
		"dalab_bathysphere":
			# High-pressure Dalab (`Ledge`) titanium & 18 cm rock-crystal sphere rated to 210 atm (`2,448+ m` Baikal abyss!)
			g["submerged-drown"] = 1.0
			g["h2s-still"] = 1.0
			g["limnic-co2"] = 1.0
			g["cold"] = 1.0
			g["hot"] = 0.95
			g["acid-water"] = 1.0
			g["hydrostatic-crush"] = 1.0 if p_atm <= 210.0 else clampf(1.0 - (p_atm - 210.0) / 30.0, 0.0, 1.0)
	return g


## Full 3D water-column sample at `(x, y, z)` in local station coordinates.
static func column_at(
	station_id: String,
	x: float,
	z: float,
	y: float,
	time_sec: float = 0.0,
	hour: float = 13.5,
	seiche_k: float = 0.0,
	in_air_pocket: bool = false
) -> Dictionary:
	var p := preset_for(station_id)
	var surf_y := float(p["surface_y"])
	var depth_m := maxf(0.0, surf_y - y)
	var sub_flag := (y < surf_y - 0.05) and (not in_air_pocket)

	var p0 := air_pressure_atm(float(p["wl_m"]))
	var c_depth := chemocline_depth_at(station_id, x, z, time_sec, seiche_k)
	var c_hw := maxf(0.5, float(p["chemocline_half_w"]))
	var rho_u := float(p["rho_upper"])
	var rho_l := float(p["rho_lower"])

	# Piecewise hydrostatic integration across upper column + denser lower brine/chemocline storey
	var d_upper := minf(depth_m, c_depth)
	var d_lower := maxf(0.0, depth_m - c_depth)
	var p_atm := p0 + (rho_u * G_KRATOR * d_upper + rho_l * G_KRATOR * d_lower) / ATM_PA

	var trans_k := smoothstep(c_depth - c_hw, c_depth + c_hw, depth_m)
	var veil_band_k := exp(-pow((depth_m - c_depth) / c_hw, 2.0)) if c_depth < 5000.0 else 0.0

	var c_kind := str(p["chemocline_kind"])
	var o2_surf := float(p["o2_surf_mg_l"])
	var o2_mg_l := o2_surf * (1.0 - 0.18 * clampf(depth_m / 900.0, 0.0, 1.0))
	var h2s_mg_l := 0.0
	var co2_sat := 0.0
	if c_kind == "h2s_still":
		o2_mg_l = o2_surf * (1.0 - trans_k)
		h2s_mg_l = 24.0 * trans_k
	elif c_kind == "brine_halocline":
		o2_mg_l = o2_surf * (1.0 - 0.92 * trans_k)
	elif c_kind == "limnic_co2":
		o2_mg_l = o2_surf * (1.0 - 0.88 * trans_k)
		co2_sat = 0.95 * trans_k

	var temp_c := lerpf(float(p["temp_surf_c"]), float(p["temp_deep_c"]), clampf(depth_m / 240.0, 0.0, 1.0))
	var ph := lerpf(float(p["ph_upper"]), float(p["ph_lower"]), trans_k if c_depth < 5000.0 else clampf(depth_m / 300.0, 0.0, 1.0))

	# Diurnal surface solar input (zeroed under cavern rock vaults; attenuated through 35 m blue-ice ceiling!)
	var h_mod := fposmod(hour, 24.0)
	var day_sun := smoothstep(5.4, 7.6, h_mod) * (1.0 - smoothstep(17.0, 19.4, h_mod))
	var roof_mode := str(p["roofed"])
	var roof_trans := 1.0
	if roof_mode == "cavern_vault":
		roof_trans = 0.0
	elif roof_mode == "ice_ceiling":
		roof_trans = 0.16 # 35 m blue glacier roof filters sunlight to sapphire cyan glow!

	var sig: Vector3 = p["sigma_abs"]
	# Vertical solar column attenuation uses diffuse vertical diffuse attenuation K_d ~ 0.038 * (28 / secchi_m)
	var kd_scale := 1.05 / maxf(8.0, float(p["secchi_m"]))
	var sun_trans := Vector3(
		exp(-sig.x * kd_scale * 4.2 * depth_m),
		exp(-sig.y * kd_scale * 4.2 * depth_m),
		exp(-sig.z * kd_scale * 4.2 * depth_m)
	) * (day_sun * roof_trans)

	var caustic_w := 0.0
	if roof_mode == "open" and depth_m < 28.0:
		caustic_w = (1.0 - smoothstep(4.0, 26.0, depth_m)) * day_sun

	var ambient_vals := {
		"pressure": p_atm,
		"temperature": temp_c,
		"ph": ph,
		"submerged": 1.0 if sub_flag else 0.0,
		"h2s": h2s_mg_l if sub_flag else 0.0,
		"co2_sat": co2_sat if sub_flag else 0.0,
		"visibility": maxf(4.0, float(p["secchi_m"]) * (1.0 - 0.72 * veil_band_k)),
	}

	return {
		"station_id": station_id,
		"province": str(p["province"]),
		"surface_y": surf_y,
		"depth_m": depth_m,
		"zone_tier": depth_zone_tier(depth_m),
		"p_air_atm": p0,
		"p_atm": p_atm,
		"rho_kg_m3": lerpf(rho_u, rho_l, trans_k),
		"chemocline_depth_m": c_depth,
		"chemocline_local_y": surf_y - c_depth,
		"chemocline_kind": c_kind,
		"below_chemocline": depth_m > c_depth,
		"veil_band_k": veil_band_k,
		"o2_mg_l": o2_mg_l,
		"h2s_mg_l": h2s_mg_l,
		"co2_ch4_sat": co2_sat,
		"temp_c": temp_c,
		"ph": ph,
		"sun_trans_rgb": sun_trans,
		"caustic_w": caustic_w,
		"sigma_abs": sig,
		"scatter_shallow": p["scatter_shallow"],
		"scatter_deep": p["scatter_deep"],
		"chemocline_tint": p["chemocline_tint"],
		"secchi_m": float(p["secchi_m"]),
		"roofed": roof_mode,
		"biolum_allowed": bool(p["biolum_allowed"]),
		"ambient_vals": ambient_vals,
	}
