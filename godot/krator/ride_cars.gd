# Riding's cars in Godot (core/simulation/PLAN-RIDING.md section 7): each car an AnimatableBody3D (sync_to_physics) posed
# every physics frame by KRide.car_pose, the page's own function, its collision the car's walk records in its own frame
# (KWALKFRAME.export: floors as thin boxes, blocks as boxes; a door's block switched off and its step plate on inside the
# door window), each door a NavigationLink3D on the car enabled by the window (KRide.door_open). A CharacterBody3D standing
# on a car floor rides it by the platform velocity Godot applies; an NPC rides by KRide.pose.
# Also binds all 7 cultural Krator watercraft `.glb` hulls (`WATERCRAFT_SPECS` + `attach_watercraft_hull`), converting
# runtime `*-convcolonly` hull meshes into `AnimatableBody3D` convex deck colliders and driving `Pivot_*` / `AnimationPlayer`
# oars, poles, rudders, and lateen sails in lockstep with `set_time(t)`.
#   var R := RideCars.build(M)       M: SIM.rideExportMotion's data with `walk` (the frames) and `ride` (the sources)
#   R.set_time(t)                    motion seconds: poses every car, switches its doors, and animates watercraft hulls
class_name RideCars
extends Node3D

const VehiclesLoaderScript := preload("res://krator/vehicles_loader.gd")
## Godot-native hulls: a spec with "native" is built by its script, not read from a .glb pack (godot/krator/xa_longtail_ferry.gd)
const XaLongtailFerry := preload("res://krator/xa_longtail_ferry.gd")
const XaFishingBoat := preload("res://krator/xa_fishing_boat.gd")
const XaCargoFerry := preload("res://krator/xa_cargo_ferry.gd")
const LzCanoe := preload("res://krator/lz_canoe.gd")
const LzFishingBoat := preload("res://krator/lz_fishing_boat.gd")
const LzCargoFerry := preload("res://krator/lz_cargo_ferry.gd")
const NATIVE_BUILDERS: Dictionary = {
	"xa_longtail_ferry": XaLongtailFerry, "xa_fishing_boat": XaFishingBoat, "xa_cargo_ferry": XaCargoFerry,
	"lz_canoe": LzCanoe, "lz_fishing_boat": LzFishingBoat, "lz_cargo_ferry": LzCargoFerry,
}

const WATERCRAFT_PACK_FRONTIER := "res://data/vehicles/frontier_barges_wagons_artillery.glb"
const WATERCRAFT_PACK_RIFT := "res://data/vehicles/rift_and_labyrinth_watercraft.glb"
const WATERCRAFT_PACK_KULANEWA := "res://data/vehicles/kulanewa_watercraft.glb"
const WATERCRAFT_PACK_VOTH := "res://data/vehicles/voth_fleet_and_barges.glb"
const WATERCRAFT_PACK_ETERNIA_VALLEY := "res://data/vehicles/eternia_valley_fleet.glb"
const WATERCRAFT_PACK_RINGSEA := "res://data/vehicles/ringsea.glb"
const WATERCRAFT_PACK_FLEETBORN := "res://data/vehicles/fleetborn_deep_ward_vessels.glb"
const WATERCRAFT_PACK_RINGSEA_CORSAIR_SHOAL := "res://data/vehicles/ringsea_corsair_and_shoal_vessels.glb"

const WATERCRAFT_SPECS: Dictionary = {
	# --- Xanadu, Godot-native: the Lake Erehwon long-tail ferry (xa_longtail_ferry.gd; drive a salvaged engine, or a sweep) ---
	"xanadu_longtail_ferry": XaLongtailFerry.SPEC_ENGINE,
	"xanadu_longtail_ferry_sweep": XaLongtailFerry.SPEC_SWEEP,
	# --- Xanadu, Godot-native: a Lake Erehwon fishing boat (xa_fishing_boat.gd; a lateen sail, a steering oar, its net and lamp) ---
	"xanadu_fishing_boat": XaFishingBoat.SPEC,
	# --- Xanadu, Godot-native: a Lake Erehwon cargo ferry (xa_cargo_ferry.gd; an open hold of goods: XaCargoHold, XaCargoRun) ---
	"xanadu_cargo_ferry": XaCargoFerry.SPEC,
	# --- Lizardmen, Godot-native: Rift soda-lake & terminal-sea canoe, fishing boat, and Allotment cargo ferry ---
	"lizardman_canoe": LzCanoe.SPEC,
	"lizardman_fishing_boat": LzFishingBoat.SPEC,
	"lizardman_cargo_ferry": LzCargoFerry.SPEC,

	# --- Frontier Canals, Tanks & Rivers (`frontier_barges_wagons_artillery.glb`, 3) ---
	"jj_trough_lateen_barge_25t": {
		"glb_path": WATERCRAFT_PACK_FRONTIER,
		"node_name": "jj_trough_lateen_barge_25t",
		"culture": "jimjam",
		"slots": ["Slot_Cargo_Alabaster"],
		"default_slots": ["Slot_Cargo_Alabaster"],
		"pivots": ["Pivot_Rudder", "Pivot_LateenYard"],
	},
	"jj_kulam_lotus_punt": {
		"glb_path": WATERCRAFT_PACK_FRONTIER,
		"node_name": "jj_kulam_lotus_punt",
		"culture": "jimjam",
		"slots": [],
		"default_slots": [],
		"pivots": ["Pivot_PuntPole"],
	},
	"fc_koppardal_timber_raft": {
		"glb_path": WATERCRAFT_PACK_FRONTIER,
		"node_name": "fc_koppardal_timber_raft",
		"culture": "ardent",
		"slots": [],
		"default_slots": [],
		"pivots": ["Pivot_SweepOar_F", "Pivot_SweepOar_R"],
	},

	# --- Rift & Labyrinth Waterways (`rift_and_labyrinth_watercraft.glb`, 4) ---
	"liz_eleven_rib_reed_barge": {
		"glb_path": WATERCRAFT_PACK_RIFT,
		"node_name": "liz_eleven_rib_reed_barge",
		"culture": "lizardmen",
		"slots": ["Slot_Cargo_SaltIngots", "Slot_Cargo_RelicCrate"],
		"default_slots": ["Slot_Cargo_SaltIngots"],
		"pivots": ["Pivot_SteeringSweep"],
	},
	"liz_fen_harpoon_skiff": {
		"glb_path": WATERCRAFT_PACK_RIFT,
		"node_name": "liz_fen_harpoon_skiff",
		"culture": "lizardmen",
		"slots": [],
		"default_slots": [],
		"pivots": ["Pivot_PolePaddle"],
	},
	"dalab_ledge_sail_barge": {
		"glb_path": WATERCRAFT_PACK_RIFT,
		"node_name": "dalab_ledge_sail_barge",
		"culture": "dalab",
		"slots": ["Slot_Cargo_TollCrates"],
		"default_slots": ["Slot_Cargo_TollCrates"],
		"pivots": ["Pivot_YardSail", "Pivot_Oar_0", "Pivot_Oar_1", "Pivot_Oar_2", "Pivot_Oar_3", "Pivot_Oar_4", "Pivot_Oar_5"],
	},
	"kimr_tusker_hide_bull_boat": {
		"glb_path": WATERCRAFT_PACK_RIFT,
		"node_name": "kimr_tusker_hide_bull_boat",
		"culture": "kimr",
		"slots": ["Slot_Load_HirwBundle"],
		"default_slots": ["Slot_Load_HirwBundle"],
		"pivots": ["Pivot_Paddle"],
	},

	# --- Kulanewa Delta, Suudme Clearing & Karum Riverine Trade (`kulanewa_watercraft.glb`, 2) ---
	"kl_karum_river_cog": {
		"glb_path": WATERCRAFT_PACK_KULANEWA,
		"node_name": "kl_karum_river_cog",
		"culture": "kulanewa",
		"slots": ["Slot_Cargo_AmberBales"],
		"default_slots": ["Slot_Cargo_AmberBales"],
		"pivots": ["Pivot_Rudder", "Pivot_YardSail"],
	},
	"kl_suudme_treaty_barge": {
		"glb_path": WATERCRAFT_PACK_KULANEWA,
		"node_name": "kl_suudme_treaty_barge",
		"culture": "kulanewa",
		"slots": ["Slot_Cargo_TreatyCoffers"],
		"default_slots": ["Slot_Cargo_TreatyCoffers"],
		"pivots": ["Pivot_SteeringSweep", "Pivot_Oar_0", "Pivot_Oar_1"],
	},

	# --- Voth Bay, Lake of Shim, Ring Sea Fleet & Court Litter (`voth_fleet_and_barges.glb`, 7) ---
	"voth_flagship": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_flagship",
		"culture": "chichani",
		"slots": ["Slot_Cargo_ImperialTithe"],
		"default_slots": ["Slot_Cargo_ImperialTithe"],
		"pivots": ["Pivot_YardSail", "Pivot_LateenYard", "Pivot_Rudder"],
	},
	"voth_chitin_bireme": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_chitin_bireme",
		"culture": "chichani",
		"slots": [],
		"default_slots": [],
		"pivots": [
			"Pivot_LateenYard",
			"Pivot_Oar_0", "Pivot_Oar_1", "Pivot_Oar_2", "Pivot_Oar_3",
			"Pivot_Oar_4", "Pivot_Oar_5", "Pivot_Oar_6", "Pivot_Oar_7",
		],
	},
	"voth_shim_barge": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_shim_barge",
		"culture": "chichani",
		"slots": ["Slot_Cargo_BlitritDyeVats", "Slot_Cargo_ShimGrainSacks"],
		"default_slots": ["Slot_Cargo_BlitritDyeVats"],
		"pivots": ["Pivot_SteeringSweep"],
	},
	"voth_bay_dhow": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_bay_dhow",
		"culture": "chichani",
		"slots": ["Slot_Cargo_SpiceBales"],
		"default_slots": ["Slot_Cargo_SpiceBales"],
		"pivots": ["Pivot_LateenYard", "Pivot_Rudder"],
	},
	"voth_narrows_ferry": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_narrows_ferry",
		"culture": "chichani",
		"slots": ["Slot_Cargo_FerryLoad"],
		"default_slots": ["Slot_Cargo_FerryLoad"],
		"pivots": ["Pivot_YardSail", "Pivot_SweepOar_R"],
	},
	"voth_canton_gondola": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_canton_gondola",
		"culture": "chichani",
		"slots": [],
		"default_slots": [],
		"pivots": ["Pivot_SweepOar_R"],
	},
	"voth_court_palanquin": {
		"glb_path": WATERCRAFT_PACK_VOTH,
		"node_name": "voth_court_palanquin",
		"culture": "chichani",
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},

	# --- Eternia Canals, Farport Anchorage, Battered Isle & Yusar Salvage (`eternia_valley_fleet.glb`, 5) ---
	"et_canal_barge": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "et_canal_barge",
		"culture": "eternian",
		"slots": ["Slot_Cargo_CeladonCrates", "Slot_Cargo_RiceBales"],
		"default_slots": ["Slot_Cargo_CeladonCrates"],
		"pivots": ["Pivot_YardSail", "Pivot_SteeringSweep"],
	},
	"farport_overseas_trader_hull": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "farport_overseas_trader_hull",
		"culture": "farport_overseas",
		"slots": ["Slot_Cargo_PelagicNacre"],
		"default_slots": ["Slot_Cargo_PelagicNacre"],
		"pivots": ["Pivot_YardSail", "Pivot_LateenYard", "Pivot_SteeringSweep"],
	},
	"bp_blockade_lugger": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "bp_blockade_lugger",
		"culture": "battered_isle",
		"slots": ["Slot_Cargo_SmuggledContraband"],
		"default_slots": ["Slot_Cargo_SmuggledContraband"],
		"pivots": ["Pivot_YardSail", "Pivot_LateenYard", "Pivot_Rudder"],
	},
	"bp_delta_skiff": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "bp_delta_skiff",
		"culture": "battered_isle",
		"slots": ["Slot_Cargo_SealPelts"],
		"default_slots": ["Slot_Cargo_SealPelts"],
		"pivots": ["Pivot_Oar_0", "Pivot_Oar_1", "Pivot_SteeringSweep"],
	},
	"yusar_sixwheel_salvage_crawler": {
		"glb_path": WATERCRAFT_PACK_ETERNIA_VALLEY,
		"node_name": "yusar_sixwheel_salvage_crawler",
		"culture": "yusar",
		"slots": ["Slot_Cargo_AncientCores"],
		"default_slots": ["Slot_Cargo_AncientCores"],
		"pivots": [
			"Pivot_WinchBoom",
			"Pivot_Wheel_FL", "Pivot_Wheel_FR",
			"Pivot_Wheel_ML", "Pivot_Wheel_MR",
			"Pivot_Wheel_BL", "Pivot_Wheel_BR",
		],
	},

	# --- Core Ring-Sea / Drownlands Ark-Fleet Hulls (`ringsea.glb` 89c–89g, 5) ---
	"ark_catamaran": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "arkCatamaran",
		"node_name": "arkCatamaran__v0",
		"culture": "cflit_qbon",
		"moonpool_hole": [4.2, 5.2],
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"ark_smelter": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "arkSmelter",
		"node_name": "arkSmelter__v0",
		"culture": "cflit_qbon",
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"ark_dive_tender": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "arkDiveTender",
		"node_name": "arkDiveTender__v0",
		"culture": "cflit_qbon",
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"ark_scout_tri": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "arkScoutTri",
		"node_name": "arkScoutTri__v0",
		"culture": "cflit_qbon",
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"ark_chained_ward": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "arkChainedWard",
		"node_name": "arkChainedWard__v0",
		"culture": "cflit_qbon",
		"moonpool_hole": [4.2, 5.2],
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},

	# --- Specialist Fleet-Born & Shore-Kin Anchorage Hulls (`fleetborn_deep_ward_vessels.glb` 89m–89q, 5) ---
	"ark_bell_scow": {
		"glb_path": WATERCRAFT_PACK_FLEETBORN,
		"node_name": "arkBellScow",
		"culture": "cflit_qbon",
		"slots": ["Slot_Cargo_FrostCoralBaskets"],
		"default_slots": ["Slot_Cargo_FrostCoralBaskets"],
		"pivots": ["Pivot_DivingBell", "Pivot_SteeringSweep"],
	},
	"ark_hydro_skiff": {
		"glb_path": WATERCRAFT_PACK_FLEETBORN,
		"node_name": "arkHydroSkiff",
		"culture": "cflit_qbon",
		"slots": ["Slot_Cargo_HydrophoneSpools"],
		"default_slots": ["Slot_Cargo_HydrophoneSpools"],
		"pivots": ["Pivot_WinchBoom", "Pivot_YardSail", "Pivot_LateenYard", "Pivot_SteeringSweep"],
	},
	"ark_cistern_hulk": {
		"glb_path": WATERCRAFT_PACK_FLEETBORN,
		"node_name": "arkCisternHulk",
		"culture": "cflit_qbon",
		"slots": ["Slot_Cargo_FreshwaterCarboys"],
		"default_slots": ["Slot_Cargo_FreshwaterCarboys"],
		"pivots": ["Pivot_YardSail", "Pivot_SteeringSweep"],
	},
	"ark_barter_lighter": {
		"glb_path": WATERCRAFT_PACK_FLEETBORN,
		"node_name": "arkBarterLighter",
		"culture": "cflit_qbon",
		"slots": ["Slot_Cargo_PaktongBarterSwap"],
		"default_slots": ["Slot_Cargo_PaktongBarterSwap"],
		"pivots": [
			"Pivot_WinchBoom",
			"Pivot_Oar_0", "Pivot_Oar_1", "Pivot_Oar_2", "Pivot_Oar_3",
			"Pivot_SteeringSweep",
		],
	},
	"sk_byssus_proa": {
		"glb_path": WATERCRAFT_PACK_FLEETBORN,
		"node_name": "skByssusProa",
		"culture": "shore_kin",
		"slots": ["Slot_Cargo_ByssusNets"],
		"default_slots": ["Slot_Cargo_ByssusNets"],
		"pivots": ["Pivot_LateenYard", "Pivot_Paddle"],
	},

	# --- Ring Isles, Kautoa, Rumah & Pirate Outrigger / Proa Hulls (`ringsea.glb`, 6) ---
	"islanderOruwa": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "islanderOruwa",
		"node_name": "islanderOruwa__v0",
		"culture": "islanders",
		"factions": ["islanders", "kautoa", "rumah", "hetanini"],
		"bounds_whd": [4.973, 8.452, 10.299],
		"draft_m": 0.54,
		"deck_y": 0.10,
		"helm_offset": Vector3(0.0, 0.14, -3.40),
		"passenger_offsets": [Vector3(0.0, 0.14, 1.25)],
		"speed_mps": 3.4,
		"turn_rate_rad_s": 0.72,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"islanderKarakoa": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "islanderKarakoa",
		"node_name": "islanderKarakoa__v0",
		"culture": "islanders",
		"factions": ["islanders", "kautoa", "rumah"],
		"bounds_whd": [15.449, 13.402, 27.967],
		"draft_m": 1.04,
		"deck_y": 2.45,
		"helm_offset": Vector3(0.0, 2.48, -9.80),
		"passenger_offsets": [
			Vector3(-1.45, 2.48, -3.60), Vector3(1.45, 2.48, -3.60),
			Vector3(-1.45, 2.48, 0.80), Vector3(1.45, 2.48, 0.80),
			Vector3(0.0, 2.48, 5.40),
		],
		"speed_mps": 5.6,
		"turn_rate_rad_s": 0.46,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"islanderLakatoi": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "islanderLakatoi",
		"node_name": "islanderLakatoi__v0",
		"culture": "islanders",
		"factions": ["islanders", "kautoa", "rumah"],
		"bounds_whd": [11.21, 16.487, 18.129],
		"draft_m": 0.857,
		"deck_y": 1.20,
		"helm_offset": Vector3(1.85, 1.24, -6.40),
		"passenger_offsets": [
			Vector3(-2.10, 1.24, -2.20), Vector3(2.10, 1.24, -2.20),
			Vector3(-2.10, 1.24, 2.40), Vector3(2.10, 1.24, 2.40),
		],
		"speed_mps": 3.8,
		"turn_rate_rad_s": 0.38,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"islanderDrua": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "islanderDrua",
		"node_name": "islanderDrua__v0",
		"culture": "islanders",
		"factions": ["islanders", "kautoa", "rumah"],
		"bounds_whd": [11.255, 25.478, 34.995],
		"draft_m": 2.256,
		"deck_y": 1.89,
		"helm_offset": Vector3(1.65, 1.94, -11.80),
		"passenger_offsets": [
			Vector3(-2.20, 1.94, -5.50), Vector3(2.20, 1.94, -5.50),
			Vector3(-2.20, 1.94, 0.50), Vector3(2.20, 1.94, 0.50),
			Vector3(-1.80, 1.94, 6.80), Vector3(1.80, 1.94, 6.80),
		],
		"speed_mps": 6.2,
		"turn_rate_rad_s": 0.34,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"islanderKorakora": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "islanderKorakora",
		"node_name": "islanderKorakora__v0",
		"culture": "islanders",
		"factions": ["islanders", "rumah"],
		"bounds_whd": [18.40, 14.782, 29.613],
		"draft_m": 1.732,
		"deck_y": 2.56,
		"helm_offset": Vector3(0.0, 2.60, -10.40),
		"passenger_offsets": [
			Vector3(-1.85, 2.60, -4.20), Vector3(1.85, 2.60, -4.20),
			Vector3(-1.85, 2.60, 1.40), Vector3(1.85, 2.60, 1.40),
			Vector3(0.0, 2.60, 6.20),
		],
		"speed_mps": 5.2,
		"turn_rate_rad_s": 0.40,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"islanderLanong": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "islanderLanong",
		"node_name": "islanderLanong__v0",
		"culture": "islanders",
		"factions": ["islanders", "ring_sea_pirates", "noahs_regret"],
		"bounds_whd": [16.45, 13.563, 30.861],
		"draft_m": 1.963,
		"deck_y": 1.10,
		"helm_offset": Vector3(0.0, 1.15, -10.90),
		"passenger_offsets": [
			Vector3(-1.60, 1.15, -4.80), Vector3(1.60, 1.15, -4.80),
			Vector3(-1.60, 1.15, 1.20), Vector3(1.60, 1.15, 1.20),
			Vector3(0.0, 1.15, 7.10),
		],
		"speed_mps": 5.8,
		"turn_rate_rad_s": 0.44,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},

	# --- Hookfleet / Port Mira Ancient Steel Salvage Tug (`ringsea.glb`, 1) ---
	"salvageTug": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "salvageTug",
		"node_name": "salvageTug__v0",
		"culture": "hookfleet",
		"factions": ["hookfleet", "port_mira", "ancients_salvage"],
		"bounds_whd": [10.80, 20.887, 29.519],
		"draft_m": 2.18,
		"deck_y": 1.30,
		"helm_offset": Vector3(0.0, 1.35, -8.80),
		"passenger_offsets": [
			Vector3(-2.40, 1.35, -3.50), Vector3(2.40, 1.35, -3.50),
			Vector3(-2.20, 1.35, 3.80), Vector3(2.20, 1.35, 3.80),
		],
		"speed_mps": 4.2,
		"turn_rate_rad_s": 0.32,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},

	# --- Hykkousoi / League of Amphitriton Hulls (`ringsea.glb`, 6) ---
	"hykTrireme": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "hykTrireme",
		"node_name": "hykTrireme__v0",
		"culture": "hykkousoi",
		"factions": ["hykkousoi", "tethys", "ys", "pontus"],
		"bounds_whd": [21.022, 23.94, 40.589],
		"draft_m": 1.902,
		"deck_y": 1.65,
		"helm_offset": Vector3(0.0, 1.70, -14.20),
		"passenger_offsets": [
			Vector3(-2.20, 1.70, -6.50), Vector3(2.20, 1.70, -6.50),
			Vector3(-2.20, 1.70, 2.00), Vector3(2.20, 1.70, 2.00),
			Vector3(0.0, 1.70, 11.50),
		],
		"speed_mps": 6.0,
		"turn_rate_rad_s": 0.38,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"hykGalley": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "hykGalley",
		"node_name": "hykGalley__v0",
		"culture": "hykkousoi",
		"factions": ["hykkousoi", "ys", "ybera", "tethys"],
		"bounds_whd": [8.40, 23.774, 28.876],
		"draft_m": 2.60,
		"deck_y": 1.25,
		"helm_offset": Vector3(0.0, 1.30, -9.80),
		"passenger_offsets": [
			Vector3(-1.80, 1.30, -3.40), Vector3(1.80, 1.30, -3.40),
			Vector3(-1.60, 1.30, 4.20), Vector3(1.60, 1.30, 4.20),
		],
		"speed_mps": 5.1,
		"turn_rate_rad_s": 0.36,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"hykHexareme": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "hykHexareme",
		"node_name": "hykHexareme__v0",
		"culture": "hykkousoi",
		"factions": ["hykkousoi", "tethys", "amphitriton"],
		"bounds_whd": [27.93, 29.042, 51.046],
		"draft_m": 2.292,
		"deck_y": 2.10,
		"helm_offset": Vector3(0.0, 2.15, -18.40),
		"passenger_offsets": [
			Vector3(-3.40, 2.15, -8.50), Vector3(3.40, 2.15, -8.50),
			Vector3(-3.40, 2.15, 0.50), Vector3(3.40, 2.15, 0.50),
			Vector3(-2.80, 2.15, 11.20), Vector3(2.80, 2.15, 11.20),
		],
		"speed_mps": 4.6,
		"turn_rate_rad_s": 0.22,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"hykPearl": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "hykPearl",
		"node_name": "hykPearl__v0",
		"culture": "hykkousoi",
		"factions": ["hykkousoi", "nephtos", "kierson"],
		"bounds_whd": [13.218, 35.823, 39.37],
		"draft_m": 3.476,
		"deck_y": 2.20,
		"helm_offset": Vector3(0.0, 2.25, -13.60),
		"passenger_offsets": [
			Vector3(-2.80, 2.25, -5.20), Vector3(2.80, 2.25, -5.20),
			Vector3(-2.80, 2.25, 4.40), Vector3(2.80, 2.25, 4.40),
		],
		"speed_mps": 4.5,
		"turn_rate_rad_s": 0.30,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"hykCorbita": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "hykCorbita",
		"node_name": "hykCorbita__v0",
		"culture": "hykkousoi",
		"factions": ["hykkousoi", "tethys", "nephtos", "ybera"],
		"bounds_whd": [10.30, 21.65, 30.109],
		"draft_m": 2.30,
		"deck_y": 1.80,
		"helm_offset": Vector3(0.0, 1.85, -10.50),
		"passenger_offsets": [
			Vector3(-2.40, 1.85, -3.80), Vector3(2.40, 1.85, -3.80),
			Vector3(-2.10, 1.85, 4.60), Vector3(2.10, 1.85, 4.60),
		],
		"speed_mps": 4.3,
		"turn_rate_rad_s": 0.31,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"hykGalleon": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "hykGalleon",
		"node_name": "hykGalleon__v0",
		"culture": "hykkousoi",
		"factions": ["hykkousoi", "ys", "tethys"],
		"bounds_whd": [16.80, 45.134, 72.303],
		"draft_m": 3.88,
		"deck_y": 3.45,
		"helm_offset": Vector3(0.0, 3.50, -24.50),
		"passenger_offsets": [
			Vector3(-3.80, 3.50, -12.00), Vector3(3.80, 3.50, -12.00),
			Vector3(-3.80, 3.50, 0.00), Vector3(3.80, 3.50, 0.00),
			Vector3(-3.40, 3.50, 12.50), Vector3(3.40, 3.50, 12.50),
		],
		"speed_mps": 5.4,
		"turn_rate_rad_s": 0.19,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},

	# --- Xanadu Hulls (`ringsea.glb`, 1 bound of 3: xanaduSwan and xanaduDragon not yet) ---
	# The Bullion Carrack: the Lake Erehwon ferry's interim hull (the owner, 2026-12-04; a Godot-native long-tail
	# ferry is to replace it). Its waist deck between the castles is what passengers stand on.
	"xanaduCarrack": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "xanaduCarrack",
		"node_name": "xanaduCarrack__v0",
		"culture": "xanadu",
		"factions": ["xanadu"],
		"bounds_whd": [13.80, 37.87, 42.60],
		"draft_m": 3.42,
		"deck_y": 2.80,
		"helm_offset": Vector3(0.0, 2.85, -9.0),
		"passenger_offsets": [
			Vector3(-2.40, 2.85, -4.00), Vector3(2.40, 2.85, -4.00),
			Vector3(-2.40, 2.85, 0.00), Vector3(2.40, 2.85, 0.00),
			Vector3(-2.40, 2.85, 4.00), Vector3(2.40, 2.85, 4.00),
		],
		"speed_mps": 5.0,
		"turn_rate_rad_s": 0.22,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},

	# --- Iziz / Hook / Porta Marr Hulls (`ringsea.glb`, 4) ---
	"izizTurtle": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "izizTurtle",
		"node_name": "izizTurtle__v0",
		"culture": "izani",
		"factions": ["izani", "hook", "porta_marr"],
		"bounds_whd": [27.712, 22.825, 46.44],
		"draft_m": 1.875,
		"deck_y": 5.35,
		"helm_offset": Vector3(0.0, 5.40, -11.80),
		"passenger_offsets": [
			Vector3(-3.20, 5.40, -4.50), Vector3(3.20, 5.40, -4.50),
			Vector3(-3.20, 5.40, 4.50), Vector3(3.20, 5.40, 4.50),
		],
		"speed_mps": 4.0,
		"turn_rate_rad_s": 0.24,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"izizDhoni": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "izizDhoni",
		"node_name": "izizDhoni__v0",
		"culture": "izani",
		"factions": ["izani", "porta_marr", "hook"],
		"bounds_whd": [10.01, 14.794, 18.381],
		"draft_m": 1.50,
		"deck_y": 1.02,
		"helm_offset": Vector3(0.0, 1.06, -6.20),
		"passenger_offsets": [
			Vector3(-1.60, 1.06, -1.50), Vector3(1.60, 1.06, -1.50),
			Vector3(0.0, 1.06, 3.20),
		],
		"speed_mps": 4.8,
		"turn_rate_rad_s": 0.48,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"izizWheel": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "izizWheel",
		"node_name": "izizWheel__v0",
		"culture": "izani",
		"factions": ["izani", "hook", "porta_marr"],
		"bounds_whd": [9.80, 18.307, 34.013],
		"draft_m": 1.65,
		"deck_y": 1.50,
		"helm_offset": Vector3(0.0, 1.55, -11.20),
		"passenger_offsets": [
			Vector3(-2.10, 1.55, -4.40), Vector3(2.10, 1.55, -4.40),
			Vector3(-2.10, 1.55, 4.40), Vector3(2.10, 1.55, 4.40),
		],
		"speed_mps": 4.9,
		"turn_rate_rad_s": 0.36,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},
	"izizLighter": {
		"glb_path": WATERCRAFT_PACK_RINGSEA,
		"collection_id": "ringsea",
		"proto_key": "izizLighter",
		"node_name": "izizLighter__v0",
		"culture": "izani",
		"factions": ["izani", "porta_marr", "hook"],
		"bounds_whd": [11.80, 18.338, 30.152],
		"draft_m": 1.90,
		"deck_y": 1.30,
		"helm_offset": Vector3(0.0, 1.35, -10.40),
		"passenger_offsets": [
			Vector3(-2.60, 1.35, -3.50), Vector3(2.60, 1.35, -3.50),
			Vector3(-2.60, 1.35, 4.20), Vector3(2.60, 1.35, 4.20),
		],
		"speed_mps": 3.5,
		"turn_rate_rad_s": 0.30,
		"slots": [],
		"default_slots": [],
		"pivots": [],
	},

	# --- Net-New Ring Sea Corsair, Islander Vinta & Throne Kipuka Craft (`ringsea_corsair_and_shoal_vessels.glb` 89r–89t, 3) ---
	"rs_pirate_prize_xebec": {
		"glb_path": WATERCRAFT_PACK_RINGSEA_CORSAIR_SHOAL,
		"node_name": "rs_pirate_prize_xebec",
		"culture": "hookfleet",
		"factions": ["hookfleet", "ring_sea_pirates", "port_mira", "noahs_regret"],
		"bounds_whd": [5.61, 13.40, 19.15],
		"draft_m": 1.25,
		"deck_y": 0.70,
		"helm_offset": Vector3(0.0, 1.62, -8.10),
		"passenger_offsets": [
			Vector3(-1.35, 0.78, -3.80), Vector3(1.35, 0.78, -3.80),
			Vector3(-1.45, 0.78, 0.90), Vector3(1.45, 0.78, 0.90),
			Vector3(0.0, 0.85, 4.80),
		],
		"speed_mps": 6.4,
		"turn_rate_rad_s": 0.52,
		"slots": ["Slot_Cargo_RanjrumContraband"],
		"default_slots": ["Slot_Cargo_RanjrumContraband"],
		"pivots": [
			"Pivot_ForeLateenYard", "Pivot_LateenYard", "Pivot_MizzenLateenYard",
			"Pivot_Rudder", "Pivot_Lantaka_L", "Pivot_Lantaka_R",
			"Pivot_Oar_0", "Pivot_Oar_1", "Pivot_Oar_2", "Pivot_Oar_3",
		],
	},
	"rs_isl_vinta_skiff": {
		"glb_path": WATERCRAFT_PACK_RINGSEA_CORSAIR_SHOAL,
		"node_name": "rs_isl_vinta_skiff",
		"culture": "islanders",
		"factions": ["islanders", "kautoa", "rumah", "ring_sea_pirates"],
		"bounds_whd": [3.83, 6.17, 9.61],
		"draft_m": 0.42,
		"deck_y": 0.52,
		"helm_offset": Vector3(0.0, 0.54, -2.75),
		"passenger_offsets": [
			Vector3(-0.88, 0.72, -0.50), Vector3(0.88, 0.72, -0.50),
			Vector3(0.0, 0.54, 1.85),
		],
		"speed_mps": 5.5,
		"turn_rate_rad_s": 0.78,
		"slots": ["Slot_Cargo_PearlShellBaskets"],
		"default_slots": ["Slot_Cargo_PearlShellBaskets"],
		"pivots": ["Pivot_YardSail", "Pivot_Paddle"],
	},
	"rs_throne_vaipou_dugout": {
		"glb_path": WATERCRAFT_PACK_RINGSEA_CORSAIR_SHOAL,
		"node_name": "rs_throne_vaipou_dugout",
		"culture": "kipuka",
		"factions": ["kipuka", "throne_natives"],
		"bounds_whd": [1.44, 2.76, 7.90],
		"draft_m": 0.36,
		"deck_y": -0.21,
		"helm_offset": Vector3(0.0, 0.30, -2.45),
		"passenger_offsets": [
			Vector3(0.0, 0.30, -1.05),
			Vector3(0.0, 0.30, 1.05),
		],
		"speed_mps": 2.9,
		"turn_rate_rad_s": 0.85,
		"slots": ["Slot_Cargo_PlacerGoldRanj"],
		"default_slots": ["Slot_Cargo_PlacerGoldRanj"],
		"pivots": ["Pivot_PuntPole", "Pivot_Paddle"],
	},
}

static var _pack_cache: Dictionary = {}   # glb_path -> raw full Node3D
static var _hull_cache: Dictionary = {}   # vessel_key -> { "proto": Node3D, "shapes": Array[{shape, xf}] }
static var _vehicles_loader: VehiclesLoaderScript = null
static var _ringsea_state_cache: GLTFState = null
static var _ringsea_meta_cache: Dictionary = {}
static var _ringsea_tex_cache: Dictionary = {}

var M: Dictionary
var cars := []   # [{body, si, k, doors: {id: {block: CollisionShape3D, plate: CollisionShape3D, link: NavigationLink3D}}, hull: Node3D}]
var _last_t: float = NAN


static func _box(parent: Node, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> CollisionShape3D:
	var s := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(absf(x1 - x0), maxf(absf(y1 - y0), 0.02), absf(z1 - z0))
	s.shape = b
	s.position = Vector3((x0 + x1) / 2.0, (y0 + y1) / 2.0, (z0 + z1) / 2.0)
	parent.add_child(s)
	return s


static func clear_watercraft_cache() -> void:
	for k_v: Variant in _hull_cache.keys():
		var e: Dictionary = _hull_cache[k_v] as Dictionary
		var p: Variant = e.get("proto")
		if p is Node and is_instance_valid(p):
			(p as Node).free()
	_hull_cache.clear()
	for g_v: Variant in _pack_cache.keys():
		var gn: Variant = _pack_cache[g_v]
		if gn is Node and is_instance_valid(gn):
			(gn as Node).free()
	_pack_cache.clear()
	_vehicles_loader = null
	_ringsea_state_cache = null
	_ringsea_meta_cache.clear()
	_ringsea_tex_cache.clear()


static func _accum_local_transform(ancestor: Node3D, leaf: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = leaf
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _is_collider_name(nm: String) -> bool:
	var low := nm.to_lower()
	return low.ends_with("-convcolonly") or low.contains("collider")


static func _load_hydrated_tex(abs_path: String, role := "albedo") -> Texture2D:
	if _ringsea_tex_cache.has(abs_path):
		return _ringsea_tex_cache[abs_path] as Texture2D
	if not FileAccess.file_exists(abs_path) or KratorGalleryNav.is_lfs_pointer(abs_path):
		return null
	var t := KratorCook.texture_file(abs_path, role)
	_ringsea_tex_cache[abs_path] = t
	return t


static func _build_hydrated_ringsea_mat(gmat: Dictionary, culture: String) -> Material:
	var ex: Dictionary = gmat.get("extras", {}) as Dictionary
	var is_foam := bool(ex.get("foam", false))
	if is_foam:
		var fmat := StandardMaterial3D.new()
		fmat.resource_name = "foam"
		fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		fmat.albedo_color = Color(0.90, 0.96, 0.96, 0.34)
		fmat.roughness = 0.88
		fmat.metallic = 0.0
		return fmat

	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var abs_gen_dir := ProjectSettings.globalize_path("res://data/vehicles/gen_tex").trim_suffix("/")
	var pbr_d: Dictionary = gmat.get("pbrMetallicRoughness", {}) as Dictionary
	var rough_v := float(ex.get("roughness", pbr_d.get("roughnessFactor", 0.72)))
	var metal_v := float(ex.get("metalness", pbr_d.get("metallicFactor", 0.0)))
	var double_sided := bool(ex.get("doubleSided", gmat.get("doubleSided", true)))
	var alpha_cut := float(ex.get("alphaCutout", 0.0))
	var uvs_arr: Array = ex.get("uvScale", [1.0, 1.0]) if ex.get("uvScale") is Array else [1.0, 1.0]
	var uv_sc := Vector3(
		float(uvs_arr[0]) if uvs_arr.size() >= 1 else 1.0,
		float(uvs_arr[1]) if uvs_arr.size() >= 2 else 1.0,
		1.0
	)

	var gen_tex_file := str(ex.get("genTex", "")) if ex.get("genTex") != null else ""
	if gen_tex_file != "":
		var gtex := _load_hydrated_tex(abs_gen_dir + "/" + gen_tex_file, "albedo")
		var sm_gen := StandardMaterial3D.new()
		sm_gen.resource_name = str(gmat.get("name", "sail"))
		sm_gen.cull_mode = BaseMaterial3D.CULL_DISABLED if double_sided else BaseMaterial3D.CULL_BACK
		sm_gen.albedo_texture = gtex
		sm_gen.roughness = rough_v
		sm_gen.metallic = metal_v
		sm_gen.uv1_scale = uv_sc
		if alpha_cut > 0.0:
			sm_gen.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			sm_gen.alpha_scissor_threshold = alpha_cut
		return sm_gen

	var lib_id := str(ex.get("lib", "")) if ex.get("lib") != null else ""
	if culture == "cflit_qbon":
		if lib_id == "metal.steel.brushed":
			lib_id = "metal.paktong.brushed"
			metal_v = maxf(metal_v, 0.85)
			rough_v = minf(rough_v, 0.32)
		elif lib_id == "stone.soapstone":
			lib_id = "stone.nephrite"
	if lib_id == "":
		lib_id = "wood.painted"

	var lib_dir := repo_root + "/core/materials/" + (lib_id if lib_id.begins_with("patterns/") else ("library/" + lib_id))
	var sm := StandardMaterial3D.new()
	sm.resource_name = str(gmat.get("name", lib_id))
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED if double_sided else BaseMaterial3D.CULL_BACK
	sm.vertex_color_use_as_albedo = true
	sm.vertex_color_is_srgb = false
	sm.roughness = rough_v
	sm.metallic = metal_v
	sm.uv1_scale = uv_sc

	for ext: String in [".jpg", ".png"]:
		var at := _load_hydrated_tex(lib_dir + "/albedo" + ext, "albedo")
		if at != null:
			sm.albedo_texture = at
			break
	for ext: String in [".jpg", ".png"]:
		var nt := _load_hydrated_tex(lib_dir + "/normal" + ext, "normal")
		if nt != null:
			sm.normal_enabled = true
			sm.normal_texture = nt
			break
	for ext: String in [".jpg", ".png"]:
		var rt := _load_hydrated_tex(lib_dir + "/roughness" + ext, "rough")
		if rt != null:
			sm.roughness_texture = rt
			break
	return sm


static func _build_deck_shapes_from_meta(pmeta: Dictionary, wspec: Dictionary) -> Array:
	var w := maxf(2.0, float(pmeta.get("w", 8.0))) * 0.88
	var d := maxf(4.0, float(pmeta.get("d", 18.0))) * 0.88
	var deck_y := clampf(float(pmeta.get("deckY", 1.6)), 0.35, 12.0)
	var slab_h := 0.28
	var shapes: Array = []
	var hole: Array = wspec.get("moonpool_hole", []) as Array
	if hole.size() >= 2:
		var hx := float(hole[0])
		var hz := float(hole[1])
		var fore_d := maxf(0.8, 0.5 * (d - hz))
		var side_w := maxf(0.8, 0.5 * (w - hx))
		for sz: float in [-1.0, 1.0]:
			var b_fa := BoxShape3D.new()
			b_fa.size = Vector3(w, slab_h, fore_d)
			shapes.append({
				"shape": b_fa,
				"transform": Transform3D(Basis.IDENTITY, Vector3(0.0, deck_y - slab_h * 0.5, sz * (0.5 * hz + 0.5 * fore_d))),
			})
		for sx: float in [-1.0, 1.0]:
			var b_lr := BoxShape3D.new()
			b_lr.size = Vector3(side_w, slab_h, hz)
			shapes.append({
				"shape": b_lr,
				"transform": Transform3D(Basis.IDENTITY, Vector3(sx * (0.5 * hx + 0.5 * side_w), deck_y - slab_h * 0.5, 0.0)),
			})
	else:
		var b_full := BoxShape3D.new()
		b_full.size = Vector3(w, slab_h, d)
		shapes.append({
			"shape": b_full,
			"transform": Transform3D(Basis.IDENTITY, Vector3(0.0, deck_y - slab_h * 0.5, 0.0)),
		})
	return shapes


static func _build_vehicles_loader_entry(vessel_key: String, wspec: Dictionary) -> Dictionary:
	var col_id := str(wspec.get("collection_id", ""))
	var proto_key := str(wspec.get("proto_key", ""))
	if col_id == "" or proto_key == "":
		return {}
	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var ringsea_pack_probe := repo_root + "/kits/ringsea/tex/wood.albedo.webp"
	var use_hydrated_lib := (not FileAccess.file_exists(ringsea_pack_probe)) or KratorGalleryNav.is_lfs_pointer(ringsea_pack_probe)

	if not use_hydrated_lib:
		if _vehicles_loader == null:
			_vehicles_loader = VehiclesLoaderScript.new("res://data/vehicles")
			var only := {}
			for vk_v: Variant in WATERCRAFT_SPECS.keys():
				var sp_d: Dictionary = WATERCRAFT_SPECS[vk_v] as Dictionary
				if sp_d.has("collection_id") and sp_d.has("proto_key"):
					only["%s:%s#0" % [str(sp_d["collection_id"]), str(sp_d["proto_key"])]] = true
			_vehicles_loader.only_protos = only
		var P := _vehicles_loader.get_proto(col_id, proto_key, 0)
		if P.is_empty():
			return {}
		var proto_root := Node3D.new()
		proto_root.name = ("WatercraftProto_" + vessel_key).validate_node_name()
		var hull_vis := Node3D.new()
		hull_vis.name = str(wspec.get("node_name", proto_key)).validate_node_name()
		proto_root.add_child(hull_vis)
		var surfs: Array = P.get("surfaces", [])
		for si: int in range(surfs.size()):
			var surf: Dictionary = surfs[si] as Dictionary
			var am: ArrayMesh = surf.get("array_mesh", null)
			if am == null or am.get_surface_count() == 0:
				continue
			var mi := MeshInstance3D.new()
			mi.name = "s_%d" % si
			mi.mesh = am
			var non_struct := bool(surf.get("non_structural", false))
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if non_struct else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			hull_vis.add_child(mi)
		var pmeta: Dictionary = P.get("meta", {}) as Dictionary
		var entry_k := {"proto": proto_root, "shapes": _build_deck_shapes_from_meta(pmeta, wspec)}
		_hull_cache[vessel_key] = entry_k
		return entry_k

	# Hydrated `core/materials/library/*` + `gen_tex/*.png` path when `kits/ringsea/tex/*.webp` are LFS pointer stubs
	var glb_path := str(wspec["glb_path"])
	if not _pack_cache.has(glb_path) or not is_instance_valid(_pack_cache[glb_path]) or _ringsea_state_cache == null:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		var abs_p := ProjectSettings.globalize_path(glb_path)
		preload("res://krator/glb_mips.gd").want(st)
		if doc.append_from_file(abs_p, st) != OK:
			return {}
		preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
		var sc := doc.generate_scene(st) as Node3D
		if sc == null:
			return {}
		_pack_cache[glb_path] = sc
		_ringsea_state_cache = st
		var meta_p := glb_path + ".json"
		if FileAccess.file_exists(meta_p):
			var md = KData.read_json(meta_p)
			if md is Dictionary:
				_ringsea_meta_cache = md

	var raw_sc := _pack_cache[glb_path] as Node3D
	var node_nm := str(wspec["node_name"])
	var src_node := KratorGltfNames.find_named(raw_sc, node_nm) as Node3D   # as written, or renamed "<name>2" on a clash
	if src_node == null:
		return {}

	var gmats: Array = _ringsea_state_cache.json.get("materials", [])
	var imp_mats: Array = _ringsea_state_cache.get_materials()
	var mat_map := {}
	var cult := str(wspec.get("culture", ""))
	var proto_wrap := Node3D.new()
	proto_wrap.name = ("WatercraftProto_" + vessel_key).validate_node_name()
	var dup_hull := src_node.duplicate() as Node3D
	proto_wrap.add_child(dup_hull)

	for ch in dup_hull.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var msh := mi.mesh
		var new_am := ArrayMesh.new()
		for si: int in range(msh.get_surface_count()):
			var orig_m := msh.surface_get_material(si)
			if mi.material_override != null:
				orig_m = mi.material_override
			var up_m: Material = orig_m
			if orig_m != null:
				if mat_map.has(orig_m):
					up_m = mat_map[orig_m]
				else:
					var m_idx := imp_mats.find(orig_m)
					if m_idx >= 0 and m_idx < gmats.size():
						up_m = _build_hydrated_ringsea_mat(gmats[m_idx] as Dictionary, cult)
						mat_map[orig_m] = up_m
			new_am.add_surface_from_arrays(msh.surface_get_primitive_type(si), msh.surface_get_arrays(si))
			if up_m != null:
				new_am.surface_set_material(si, up_m)
		mi.material_override = null
		mi.mesh = new_am

	var protos_d: Dictionary = _ringsea_meta_cache.get("prototypes", {}) as Dictionary
	var pmeta_h: Dictionary = protos_d.get(proto_key + "#0", {}) as Dictionary
	var entry_h := {
		"proto": proto_wrap,
		"shapes": _build_deck_shapes_from_meta(pmeta_h, wspec),
	}
	_hull_cache[vessel_key] = entry_h
	return entry_h


static func _ensure_hull_entry(vessel_key: String) -> Dictionary:
	if not WATERCRAFT_SPECS.has(vessel_key):
		return {}
	if _hull_cache.has(vessel_key):
		var existing := _hull_cache[vessel_key] as Dictionary
		if existing.get("proto") is Node and is_instance_valid(existing["proto"]):
			return existing

	var wspec := WATERCRAFT_SPECS[vessel_key] as Dictionary
	if wspec.has("native"):
		var bld: Variant = NATIVE_BUILDERS.get(str(wspec["native"]))
		if bld == null:
			return {}
		var nat: Dictionary = bld.build(str(wspec.get("variant", "")))
		(nat["proto"] as Node3D).name = ("WatercraftProto_" + vessel_key).validate_node_name()
		_hull_cache[vessel_key] = nat
		return nat
	var glb_path := str(wspec["glb_path"])
	if glb_path == "" or not FileAccess.file_exists(glb_path) or KratorGalleryNav.is_lfs_pointer(glb_path):
		return {}

	if wspec.has("collection_id") and wspec.has("proto_key"):
		return _build_vehicles_loader_entry(vessel_key, wspec)

	if not _pack_cache.has(glb_path) or not is_instance_valid(_pack_cache[glb_path]):
		var doc := GLTFDocument.new()
		var state := GLTFState.new()
		var abs_p := ProjectSettings.globalize_path(glb_path)
		preload("res://krator/glb_mips.gd").want(state)
		if doc.append_from_file(abs_p, state) != OK:
			return {}
		preload("res://krator/glb_tex_share.gd").share_file(state, abs_p)
		var sc := doc.generate_scene(state) as Node3D
		if sc == null:
			return {}
		_pack_cache[glb_path] = sc

	var dup_scene := (_pack_cache[glb_path] as Node3D).duplicate() as Node3D
	var node_name := str(wspec["node_name"])
	var target := KratorGltfNames.find_named(dup_scene, node_name, false) as Node3D
	if target == null:
		target = KratorGltfNames.find_named(dup_scene, node_name, true) as Node3D
	if target == null:
		dup_scene.free()
		return {}
	var keep_name := target.name

	# Prune sibling vessels from the shared `.glb` scene
	var to_prune: Array[Node] = []
	for ch: Node in dup_scene.get_children():
		if ch != target and not (ch is AnimationPlayer):
			to_prune.append(ch)
	for pr: Node in to_prune:
		dup_scene.remove_child(pr)
		pr.free()

	# Slice `AnimationPlayer` tracks (e.g. `row_and_sail_loop`, `idle_swell_loop` in `rift_and_labyrinth_watercraft.glb`)
	var aps := dup_scene.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		var ap := aps[0] as AnimationPlayer
		var pref_s := keep_name + "/"
		var pref_c := keep_name + ":"
		for lib_nm: StringName in ap.get_animation_library_list():
			var src_lib := ap.get_animation_library(lib_nm)
			var dst_lib := AnimationLibrary.new()
			for anim_nm: StringName in src_lib.get_animation_list():
				var src_anim := src_lib.get_animation(anim_nm)
				if src_anim == null:
					continue
				var new_anim := Animation.new()
				new_anim.length = src_anim.length
				new_anim.step = src_anim.step
				new_anim.loop_mode = Animation.LOOP_LINEAR
				var kept := 0
				for ti: int in range(src_anim.get_track_count()):
					var p_str := str(src_anim.track_get_path(ti))
					if p_str == keep_name or p_str.begins_with(pref_s) or p_str.begins_with(pref_c):
						src_anim.copy_track(ti, new_anim)
						kept += 1
				if kept > 0:
					dst_lib.add_animation(anim_nm, new_anim)
			ap.remove_animation_library(lib_nm)
			if dst_lib.get_animation_list().size() > 0:
				ap.add_animation_library(lib_nm, dst_lib)

	# Extract convex shapes from `*-convcolonly` / `*Collider*` meshes and strip the raw collider MeshInstance3Ds
	var shapes: Array = []
	var col_meshes: Array[MeshInstance3D] = []
	for n: Node in dup_scene.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi != null and _is_collider_name(mi.name):
			col_meshes.append(mi)
	for mi: MeshInstance3D in col_meshes:
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var sh := mi.mesh.create_convex_shape()
			if sh != null:
				shapes.append({
					"shape": sh,
					"transform": _accum_local_transform(dup_scene, mi),
				})
		if mi.get_parent() != null:
			mi.get_parent().remove_child(mi)
		mi.free()

	dup_scene.name = ("WatercraftProto_" + vessel_key).validate_node_name()
	var entry := {
		"proto": dup_scene,
		"shapes": shapes,
	}
	_hull_cache[vessel_key] = entry
	return entry


static func set_watercraft_slots(hull: Node3D, active_slots: Array) -> void:
	if hull == null:
		return
	var wanted := {}
	for s_v: Variant in active_slots:
		var s := str(s_v).strip_edges()
		if s != "":
			wanted[s] = true
	for n: Node in hull.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 != null and n3.name.begins_with("Slot_"):
			n3.visible = wanted.has(n3.name)


static func attach_watercraft_hull(body: AnimatableBody3D, vessel_key: String, add_deck_collider: bool = true) -> Node3D:
	if body == null or vessel_key == "" or not WATERCRAFT_SPECS.has(vessel_key):
		return null
	var entry := _ensure_hull_entry(vessel_key)
	if entry.is_empty():
		return null
	var wspec := WATERCRAFT_SPECS[vessel_key] as Dictionary
	var hull := (entry["proto"] as Node3D).duplicate() as Node3D
	if hull == null:
		return null
	hull.name = ("Hull_" + vessel_key).validate_node_name()

	var piece_rec := {
		"id": vessel_key,
		"name": vessel_key,
		"key": vessel_key,
		"family": "Cultural Watercraft",
		"culture": str(wspec.get("culture", "")),
	}
	body.set_meta("krator_piece_record", piece_rec)
	hull.set_meta("krator_piece_record", piece_rec)
	hull.set_meta("vessel_key", vessel_key)
	for n: Node in hull.find_children("*", "Node3D", true, false):
		n.set_meta("krator_piece_record", piece_rec)

	if wspec.has("helm_offset") and hull.get_node_or_null("HelmSocket") == null:
		var hm := Marker3D.new()
		hm.name = "HelmSocket"
		hm.position = wspec["helm_offset"] as Vector3
		hm.set_meta("krator_piece_record", piece_rec)
		hull.add_child(hm)
	if wspec.has("passenger_offsets"):
		var pax_arr: Array = wspec["passenger_offsets"] as Array
		for pi: int in range(pax_arr.size()):
			var pnm := "PassengerSocket_%d" % pi
			if hull.get_node_or_null(pnm) == null:
				var pm := Marker3D.new()
				pm.name = pnm
				pm.position = pax_arr[pi] as Vector3
				pm.set_meta("krator_piece_record", piece_rec)
				hull.add_child(pm)

	set_watercraft_slots(hull, wspec.get("default_slots", []) as Array)
	body.add_child(hull)

	# Attach converted convex deck colliders directly onto the `AnimatableBody3D` so walkers inherit boat velocity!
	if add_deck_collider:
		var shapes: Array = entry.get("shapes", []) as Array
		var s_idx := 0
		for sd_v: Variant in shapes:
			var sd := sd_v as Dictionary
			var sh := sd.get("shape") as Shape3D
			if sh == null:
				continue
			var cs := CollisionShape3D.new()
			cs.name = "HullDeckCollider_%d" % s_idx
			cs.shape = sh
			cs.transform = sd.get("transform", Transform3D.IDENTITY) as Transform3D
			body.add_child(cs)
			s_idx += 1

	# Index `AnimationPlayer` and procedural `Pivot_*` nodes for `set_time(t)`
	var aps := hull.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		var ap := aps[0] as AnimationPlayer
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		if ap.has_animation("idle_swell_loop"):
			ap.play("idle_swell_loop")
			ap.advance(0.0)
		hull.set_meta("_wc_anim_player", ap)
	else:
		var piv_list: Array = []
		for p_nm_v: Variant in (wspec.get("pivots", []) as Array):
			var p_nm := str(p_nm_v)
			var pn := hull.find_child(p_nm, true, false) as Node3D
			if pn != null:
				piv_list.append({
					"node": pn,
					"name": p_nm,
					"base_rot": pn.rotation,
					"base_pos": pn.position,
				})
		hull.set_meta("_wc_pivots", piv_list)

	return hull


const WATERCRAFT_ALIASES: Dictionary = {
	"rs-isl-oruwa": "islanderOruwa",
	"islander_oruwa": "islanderOruwa",
	"rs-isl-karakoa": "islanderKarakoa",
	"islander_karakoa": "islanderKarakoa",
	"rs-isl-lakatoi": "islanderLakatoi",
	"islander_lakatoi": "islanderLakatoi",
	"rs-isl-drua": "islanderDrua",
	"islander_drua": "islanderDrua",
	"rs-isl-korakora": "islanderKorakora",
	"islander_korakora": "islanderKorakora",
	"rs-isl-lanong": "islanderLanong",
	"islander_lanong": "islanderLanong",
	"rs-voth-tug": "salvageTug",
	"salvage_tug": "salvageTug",
	"rs-hyk-trireme": "hykTrireme",
	"hyk_trireme": "hykTrireme",
	"rs-hyk-galley": "hykGalley",
	"hyk_galley": "hykGalley",
	"rs-hyk-hexareme": "hykHexareme",
	"hyk_hexareme": "hykHexareme",
	"rs-hyk-pearl": "hykPearl",
	"hyk_pearl": "hykPearl",
	"rs-hyk-corbita": "hykCorbita",
	"hyk_corbita": "hykCorbita",
	"rs-hyk-galleon": "hykGalleon",
	"hyk_galleon": "hykGalleon",
	"rs-iziz-turtle": "izizTurtle",
	"iziz_turtle": "izizTurtle",
	"rs-iziz-dhoni": "izizDhoni",
	"iziz_dhoni": "izizDhoni",
	"rs-iziz-wheel": "izizWheel",
	"iziz_wheel": "izizWheel",
	"rs-iziz-lighter": "izizLighter",
	"iziz_lighter": "izizLighter",
	"rs-voth-sloop": "rs_pirate_prize_xebec",
	"pf_01_corsair_xebec": "rs_pirate_prize_xebec",
	"rs-isl-vinta": "rs_isl_vinta_skiff",
	"rs-throne-vaipou-dugout": "rs_throne_vaipou_dugout",
	"lz_canoe": "lizardman_canoe",
	"lz-canoe": "lizardman_canoe",
	"lz_fishing_boat": "lizardman_fishing_boat",
	"lz-fishing-boat": "lizardman_fishing_boat",
	"lz_cargo_ferry": "lizardman_cargo_ferry",
	"lz-cargo-ferry": "lizardman_cargo_ferry",
}


static func _resolve_vessel_key(frame_dict: Dictionary, car_dict: Dictionary, src_dict: Dictionary) -> String:
	for d: Dictionary in [frame_dict, car_dict, src_dict]:
		for k: String in ["vessel", "model", "watercraft"]:
			var v := str(d.get(k, "")).strip_edges()
			if v != "":
				if WATERCRAFT_SPECS.has(v):
					return v
				if WATERCRAFT_ALIASES.has(v):
					return str(WATERCRAFT_ALIASES[v])
	return ""


static func build(data: Dictionary) -> RideCars:
	var R := RideCars.new()
	R.name = "RideCars"
	R.M = data
	var idx := {}
	var srcs: Array = data["ride"]["sources"]
	for i in srcs.size():
		idx[srcs[i]["id"]] = i
	for F in data["walk"]["frames"]:
		var src = F.get("source")
		if not (src is Dictionary) or not idx.has(src["ride"]):
			continue
		var si: int = idx[src["ride"]]
		var k := int(src["k"])
		var src_dict: Dictionary = srcs[si]
		var car_dict: Dictionary = src_dict["cars"][k]
		var body := AnimatableBody3D.new()
		body.name = String(F["id"]).replace(".", "_")
		body.sync_to_physics = true
		R.add_child(body)
		var doors := {}
		for f in F["floors"]:
			if f["kind"] != "rect":
				continue
			var r: Array = f["rect"]
			var sh := _box(body, r[0], r[1], float(f["y"]) - 0.1, float(f["y"]), r[2], r[3])
			if f.get("off", false):
				sh.disabled = true
			var nm := String(f.get("name", ""))
			if nm.begins_with("plate "):
				doors[nm.substr(6)] = {"plate": sh}
		for b in F["blocks"]:
			var bx: Array = b["box"]
			var sh := _box(body, bx[0], bx[1], bx[4], bx[5], bx[2], bx[3])
			var tg := String(b["tag"])
			if tg.begins_with("door:"):   # a door's block, tagged with its door's id
				var e: Dictionary = doors.get(tg.substr(5), {})
				e["block"] = sh
				doors[tg.substr(5)] = e
		for D in car_dict["doors"]:
			var side := float(D["side"])
			var at: Array = D["at"]
			var link := NavigationLink3D.new()
			link.bidirectional = true
			link.start_position = Vector3(float(at[0]) + side * 0.6, float(at[1]), float(at[2]))
			link.end_position = Vector3(float(at[0]) - side * 0.45, float(at[1]), float(at[2]))
			link.enabled = false
			body.add_child(link)
			var e2: Dictionary = doors.get(String(D["id"]), {})
			e2["link"] = link
			doors[String(D["id"])] = e2

		var hull: Node3D = null
		var v_key := _resolve_vessel_key(F, car_dict, src_dict)
		if v_key != "":
			var add_deck_col := bool(F.get("add_deck_collider", true))
			hull = attach_watercraft_hull(body, v_key, add_deck_col)
			if hull != null and (F.has("slots") or car_dict.has("slots")):
				var custom_slots: Array = (F.get("slots") if F.has("slots") else car_dict.get("slots")) as Array
				set_watercraft_slots(hull, custom_slots)

		R.cars.append({"body": body, "si": si, "k": k, "doors": doors, "hull": hull})
	return R


func car_transform(si: int, k: int, t: float) -> Transform3D:
	var P := KRide.car_pose(M["ride"]["sources"][si], k, t)
	var basis := Basis(Vector3.UP, float(P["yaw"])) * Basis(Vector3.RIGHT, -float(P["pitch"]))
	return Transform3D(basis, Vector3(P["x"], P["y"], P["z"]))


const WC_AMP_EASE_S := 1.4   # seconds for a hull's moving parts to go from still to full travel

static func _step_watercraft_hull(hull: Node3D, t: float, dt: float, is_moving: bool) -> void:
	if hull == null or not is_instance_valid(hull):
		return
	if hull.has_meta("_wc_anim_player"):
		var ap := hull.get_meta("_wc_anim_player") as AnimationPlayer
		if ap != null and is_instance_valid(ap):
			var want := "row_and_sail_loop" if (is_moving and ap.has_animation("row_and_sail_loop")) else "idle_swell_loop"
			if ap.has_animation(want) and ap.current_animation != want:
				ap.play(want, 0.25)
			if dt > 0.0 and ap.is_playing():
				ap.advance(dt)
		return
	if hull.has_meta("_wc_pivots"):
		var pivs: Array = hull.get_meta("_wc_pivots") as Array
		# the travel grows and dies down over a second or so as the boat gets under way and stops; a hull's first pose has no easing
		var want_amp := 1.0 if is_moving else 0.12
		var amp := move_toward(float(hull.get_meta("_wc_amp", want_amp)), want_amp, maxf(dt, 0.0) / WC_AMP_EASE_S)
		hull.set_meta("_wc_amp", amp)
		var under := inverse_lerp(0.12, 1.0, amp)   # 0 at a stop, 1 under way
		if hull.has_meta("row_t"):   # the long-tail ferry's oarsmen: their stroke's clock, which the oars and the figures follow
			XaLongtailFerry.row_step(hull, maxf(dt, 0.0), is_moving)
		for pv_v: Variant in pivs:
			var pv := pv_v as Dictionary
			var pn := pv.get("node") as Node3D
			if pn == null or not is_instance_valid(pn):
				continue
			var brot := pv.get("base_rot", Vector3.ZERO) as Vector3
			var nm := str(pv.get("name", "")).to_lower()
			# the long-tail ferry's (xa_longtail_ferry.gd): matched before the generic oar / wheel tokens
			if pn.has_meta("xa_oar"):   # an oarsman's oar, posed from the row clip's palm at the hull's row_t
				XaLongtailFerry.pose_oar(pn, float(hull.get_meta("row_t", XaLongtailFerry.ROW_REST_T)))
				continue
			if nm.contains("longtaildrive"):
				if str(hull.get_meta("drive", "engine")) == "sweep":   # sculling: the sweep wagged across the wake
					pn.rotation = Vector3(brot.x + sin(t * 1.3) * 0.05 * amp, brot.y + sin(t * 1.3) * 0.32 * amp, brot.z)
				else:   # steering: the helmsman's slow corrections, the shaft dipped a little under way
					pn.rotation = Vector3(brot.x + 0.04 * under, brot.y + sin(t * 0.35) * 0.10 * maxf(amp, 0.2), brot.z)
				continue
			if nm.contains("propeller"):   # spins about the shaft: fast under way, idling at a stop
				var spin := float(pn.get_meta("_wc_spin", t * lerpf(7.0, 38.0, under))) + maxf(dt, 0.0) * lerpf(7.0, 38.0, under)
				pn.set_meta("_wc_spin", fposmod(spin, TAU))
				pn.rotation = Vector3(brot.x, brot.y, wrapf(spin, -PI, PI))
				continue
			if nm.contains("lantern"):   # a lamp hung from a boom (xa_fishing_boat.gd): swinging, more in a seaway
				var l_amp := maxf(amp, 0.4)
				pn.rotation = Vector3(brot.x + sin(t * 1.9) * 0.08 * l_amp, brot.y, brot.z + sin(t * 1.45 + 0.7) * 0.10 * l_amp)
				continue
			if nm.contains("garland") or nm.contains("ribbons"):   # swaying from the bow post, streaming aft under way
				var g_ph := t * 1.6 + float(nm.hash() % 7)
				pn.rotation = Vector3(brot.x + sin(g_ph) * 0.07 + (0.10 * under if nm.contains("ribbons") else 0.0), brot.y, brot.z + sin(g_ph * 0.83 + 1.1) * 0.09)
				continue
			if nm.contains("gangway"):   # stowed along the rail under way, swung out and down to the quay at a stop, over a few seconds
				var want := 0.0 if is_moving else 1.0
				var u := float(pn.get_meta("_gw_u")) if pn.has_meta("_gw_u") else want
				u = move_toward(u, want, maxf(dt, 0.0) * 0.4)
				pn.set_meta("_gw_u", u)
				pn.rotation = Vector3(brot.x, brot.y * (1.0 - u), brot.z - 0.12 * smoothstep(0.6, 1.0, u))
				continue
			if nm.contains("lateenyard") or nm.contains("yardsail"):
				pn.rotation = Vector3(brot.x, brot.y + sin(t * 0.55) * 0.16 * maxf(amp, 0.35), brot.z)
			elif nm.contains("rudder") or nm.contains("steeringsweep"):
				pn.rotation = Vector3(brot.x, brot.y + sin(t * 0.85) * 0.18 * amp, brot.z)
			elif nm.contains("puntpole") or nm.contains("sweepoar") or nm.contains("oar") or nm.contains("paddle"):
				var ph := t * 2.1 + (PI if nm.ends_with("_r") else 0.0)
				pn.rotation = Vector3(brot.x + sin(ph) * 0.36 * amp, brot.y + cos(ph) * 0.18 * amp, brot.z)
			elif nm.contains("winchboom"):
				pn.rotation = Vector3(brot.x + sin(t * 0.65) * 0.08 * maxf(amp, 0.25), brot.y, brot.z)
			elif nm.contains("lantaka"):
				var l_ph := t * 0.48 + (1.2 if nm.ends_with("_r") else 0.0)
				pn.rotation = Vector3(brot.x, brot.y + sin(l_ph) * 0.14 * maxf(amp, 0.35), brot.z)
			elif nm.contains("divingbell"):
				var bpos := pv.get("base_pos", pn.position) as Vector3
				pn.position = Vector3(bpos.x, bpos.y + sin(t * 0.55) * 0.24, bpos.z)
				pn.rotation = Vector3(brot.x, brot.y + sin(t * 0.35) * 0.04, brot.z)
			elif nm.contains("wheel_"):
				var roll := float(pn.get_meta("_wc_spin", 0.0)) + maxf(dt, 0.0) * 2.4 * under   # stops where it is and goes on from there
				pn.set_meta("_wc_spin", fposmod(roll, TAU))
				pn.rotation = Vector3(wrapf(brot.x + roll, -PI, PI), brot.y, brot.z)


func set_time(t: float) -> void:
	var dt := clampf(t - _last_t, 0.0, 0.25) if not is_nan(_last_t) and t >= _last_t else 0.016
	_last_t = t
	for c in cars:
		var body: AnimatableBody3D = c["body"]
		var prev_orig := body.global_transform.origin if body.is_inside_tree() else body.transform.origin
		var T := car_transform(c["si"], c["k"], t)
		if body.is_inside_tree():
			body.global_transform = T
		else:
			body.transform = T   # before the tree is live (a test's _initialize): RideCars sits at the origin
		var S: Dictionary = M["ride"]["sources"][c["si"]]
		var any_open := false
		for id in c["doors"]:
			var e: Dictionary = c["doors"][id]
			var open := KRide.door_open(S, c["k"], id, t)
			if open:
				any_open = true
			if e.has("block"):
				(e["block"] as CollisionShape3D).disabled = open
			if e.has("plate"):
				(e["plate"] as CollisionShape3D).disabled = not open
			if e.has("link"):
				(e["link"] as NavigationLink3D).enabled = open
		var hull := c.get("hull") as Node3D
		if hull != null:
			var moved := prev_orig.distance_to(T.origin) > 0.0005 and not any_open
			_step_watercraft_hull(hull, t, dt, moved)
