extends RefCounted
## THE SINYUAS-RILZ MOVING REED SHRINE — ARCHITECTURAL PLAN AS DATA (2026-12-30).
## "The Drifting Wheel of the Rills" (Charkh-e Sinyuas, godot/sinyuas_reed_shrine.tscn)
##
## Mounted onto Sinyuas-Rilz's shallow west-shore marsh bay (43 km west of Erehwon;
## scale model px=(822.46, 1500.90), Lake Erehwon datum -520.0 m; 1.707 atm warm Cfa air;
## bay footprint X in [-58, +58], Z in [-54, +54]; 8 zones, 31 rooms, 40 links across
## fixed shoreline berths + ONE unified rigid Moving Reed Shrine vessel gliding cleanly
## between all 4 seasonal lagoon berths A, B, C, and D!).
##
## Mathematical Laws:
##   - Open central lagoon spans X in [-26.0, +26.0], Z in [-26.0, +26.0] (52 x 52 m).
##   - ZERO fixed shore room may intrude into the open central lagoon.
##   - The Moving Reed Shrine (3 vessel zones: V, VI, VII) occupies local X in [-7.4, +7.4],
##     Z in [-14.0, +13.0] + Hinged Bow Gangplank Z in [+13.0, +16.6] (toe at +16.50).
##   - At R_DOCK = 9.50 m along each cardinal axis (A:+Z, B:-X, C:+X, D:-Z), the bow gangplank
##     lands flush (+/- 0.00 cm) onto all four +0.90 m shore berth piers!

const ORDER: Array[String] = [
	"knoll_ghat",
	"mat_weaving_sheds",
	"blue_lotus_ponds",
	"rill_mouth_berths",
	"shrine_mudhif_nave",
	"shrine_rudder_deck",
	"shrine_pontoon_hold",
	"azure_hermit_cove",
]

const VESSEL_ZONES: Array[String] = [
	"shrine_mudhif_nave",
	"shrine_rudder_deck",
	"shrine_pontoon_hold",
]

const LAGOON_HALF := 26.0
const R_DOCK := 9.50
const PIER_Y := 0.90
const DECK_Y := 1.50
const BILGE_Y := -0.85
const LOFT_Y := 4.30
const KNOLL_Y := 4.50
const GANGPLANK_TIP_Z := 16.50

## Exact 4 Seasonal Lagoon Berths + Mid-Transit Sailing Station
const BERTHS := {
	"A": {
		"id": "A",
		"rings": 1,
		"title": "Berth A — Town Ghat & Mat-Shed Pier",
		"days": "Sanḍē–Manḍē",
		"origin": Vector3(0.0, 0.0, R_DOCK),
		"yaw": 0.0,
		"pier_room": "berth_a_pier",
		"dock_edge": Vector3(0.0, PIER_Y, LAGOON_HALF),
		"shore_wp": "berth_a_dock",
	},
	"B": {
		"id": "B",
		"rings": 2,
		"title": "Berth B — Blue-Lotus Walled Ponds Pier",
		"days": "Ṭyūsḍē–Vensḍē",
		"origin": Vector3(-R_DOCK, 0.0, 0.0),
		"yaw": -PI * 0.5,
		"pier_room": "berth_b_pier",
		"dock_edge": Vector3(-LAGOON_HALF, PIER_Y, 0.0),
		"shore_wp": "berth_b_dock",
	},
	"C": {
		"id": "C",
		"rings": 3,
		"title": "Berth C — Rill-Mouth Current-Race Pier",
		"days": "Tarsḍē–Firaiḍē",
		"origin": Vector3(R_DOCK, 0.0, 0.0),
		"yaw": PI * 0.5,
		"pier_room": "berth_c_pier",
		"dock_edge": Vector3(LAGOON_HALF, PIER_Y, 0.0),
		"shore_wp": "berth_c_dock",
	},
	"D": {
		"id": "D",
		"rings": 4,
		"title": "Berth D — Outer Mist-Reed Sanctuary Ring",
		"days": "Sa'arḍē Dusk & Night",
		"origin": Vector3(0.0, 0.0, -R_DOCK),
		"yaw": PI,
		"pier_room": "berth_d_mist_ring",
		"dock_edge": Vector3(0.0, PIER_Y, -LAGOON_HALF),
		"shore_wp": "berth_d_dock",
	},
}

const BERTH_ORDER: Array[String] = ["A", "B", "C", "D"]

const ZONES := {
	"knoll_ghat": {
		"title": "Weavers' Knoll & Town Ghat (Berth A)",
		"sub": "Sinyuas-Rilz South Shore · Channel Bell Tower · Lotus-Punt Ferry Dock",
		"see": ["mat_weaving_sheds", "blue_lotus_ponds", "rill_mouth_berths", "shrine_mudhif_nave", "shrine_rudder_deck", "azure_hermit_cove"],
		"frame": Vector3.ZERO,
		"vessel": false,
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.54, 0.68, 0.72),
		"fog_d": 0.0012,
	},
	"mat_weaving_sheds": {
		"title": "Stilt Mat-Weaving Sheds & Wax-Lantern Workshop",
		"sub": "Vertical Ochre-Indigo Looms · Reed Dye Vats · Beeswax Lantern Dipping · Curing Loft",
		"see": ["knoll_ghat", "blue_lotus_ponds", "shrine_mudhif_nave", "shrine_rudder_deck"],
		"frame": Vector3.ZERO,
		"vessel": false,
		"outside": false,
		"sky": 0.30,
		"fog": Color(0.32, 0.27, 0.18),
		"fog_d": 0.0020,
	},
	"blue_lotus_ponds": {
		"title": "Walled Blue-Lotus Ponds & Pier (Berth B)",
		"sub": "Four Turquoise Lotus Basins · Pleasure-Dome Triple-Gold Scales · Fishermonks' Tea Hut",
		"see": ["knoll_ghat", "mat_weaving_sheds", "rill_mouth_berths", "shrine_mudhif_nave", "shrine_rudder_deck", "azure_hermit_cove"],
		"frame": Vector3.ZERO,
		"vessel": false,
		"outside": true,
		"sky": 0.92,
		"fog": Color(0.46, 0.62, 0.72),
		"fog_d": 0.0013,
	},
	"rill_mouth_berths": {
		"title": "Rill-Mouth Current Race (Berth C) & Mist-Reed Ring (Berth D)",
		"sub": "Qorī Stream Timber Weir Sluice · Eastern Marsh Walk · Nocturnal Candle-Lotus Vigil Ring",
		"see": ["knoll_ghat", "blue_lotus_ponds", "shrine_mudhif_nave", "shrine_rudder_deck", "azure_hermit_cove"],
		"frame": Vector3.ZERO,
		"vessel": false,
		"outside": true,
		"sky": 0.92,
		"fog": Color(0.38, 0.56, 0.66),
		"fog_d": 0.0015,
	},
	"shrine_mudhif_nave": {
		"title": "Parabolic Reed Mudhif Sanctuary & Inner Woven Sanctum",
		"sub": "Nine Bent-Reed Arches · Sunken Lake-Water Reflection Well · Keeper's Floating Tea-Hearth",
		"see": ["knoll_ghat", "mat_weaving_sheds", "blue_lotus_ponds", "rill_mouth_berths", "shrine_rudder_deck", "shrine_pontoon_hold", "azure_hermit_cove"],
		"frame": Vector3(0.0, 0.0, R_DOCK),
		"vessel": true,
		"outside": false,
		"sky": 0.20,
		"fog": Color(0.32, 0.24, 0.14),
		"fog_d": 0.0020,
	},
	"shrine_rudder_deck": {
		"title": "Stern Helm-Pin, Twin Wave-Wheels & Wind-Organ Loft",
		"sub": "Pole-Wardens' Steering Capstan · Departure Bell · Submerged Prayer Drums · Reed Wind-Organ",
		"see": ["knoll_ghat", "mat_weaving_sheds", "blue_lotus_ponds", "rill_mouth_berths", "shrine_mudhif_nave", "azure_hermit_cove"],
		"frame": Vector3(0.0, 0.0, R_DOCK),
		"vessel": true,
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.46, 0.60, 0.68),
		"fog_d": 0.0014,
	},
	"shrine_pontoon_hold": {
		"title": "Under-Deck Buoyant Cedar Pontoon & Bilge Hold",
		"sub": "Lashed Reed Trusses · Carved Anchor-Stones · Hidden Blue-Lotus Seed Ark · Moonglass Hull Port",
		"see": ["shrine_mudhif_nave"],
		"frame": Vector3(0.0, 0.0, R_DOCK),
		"vessel": true,
		"outside": false,
		"sky": 0.04,
		"fog": Color(0.08, 0.20, 0.24),
		"fog_d": 0.0032,
	},
	"azure_hermit_cove": {
		"title": "Azure Dream Hermit Cove (Hidden West Reed Isle)",
		"sub": "Grēṭ-Āil Night-Fishermonks' Skiff Shed · Sleeping-Wheel Debate Bench · Lotus-Mortar Hearth",
		"see": ["blue_lotus_ponds", "rill_mouth_berths", "shrine_mudhif_nave", "shrine_rudder_deck"],
		"frame": Vector3.ZERO,
		"vessel": false,
		"outside": false,
		"sky": 0.22,
		"fog": Color(0.14, 0.22, 0.36),
		"fog_d": 0.0024,
	},
}

## 31 non-overlapping rooms (20 fixed shore rooms outside the [-26,+26] lagoon + 11 vessel-local rooms!).
## Fixed shore rooms use world coords; vessel rooms (`"vessel": true`) use vessel-local coords!
const ROOMS: Array[Dictionary] = [
	# ---- Zone I: knoll_ghat (4 fixed rooms, Z in [+26, +53])
	{"id": "weavers_knoll", "zone": "knoll_ghat", "label": "Weavers' Knoll Panoramic Overlook (+4.5 m)",
		"x0": -18.0, "x1": 18.0, "z0": 44.0, "z1": 53.0, "y": KNOLL_Y, "h": 12.0, "vessel": false},
	{"id": "ghat_stair_court", "zone": "knoll_ghat", "label": "Ghat Cedar & Wet-Stone Ascent Stair",
		"x0": -8.0, "x1": 8.0, "z0": 34.0, "z1": 44.0, "y": PIER_Y, "h": 14.0, "vessel": false},
	{"id": "berth_a_pier", "zone": "knoll_ghat", "label": "Berth A — Town Ghat Pier & Channel Bell Tower",
		"x0": -14.0, "x1": 16.0, "z0": 26.0, "z1": 34.0, "y": PIER_Y, "h": 14.0, "vessel": false},
	{"id": "punt_ferry_dock", "zone": "knoll_ghat", "label": "Boatman's Reed-Ferry Punt Landing",
		"x0": -28.0, "x1": -14.0, "z0": 26.0, "z1": 34.0, "y": PIER_Y, "h": 12.0, "vessel": false},

	# ---- Zone II: mat_weaving_sheds (4 fixed rooms, X in [-54, -28], Z in [+4, +34])
	{"id": "west_stilt_boardwalk", "zone": "mat_weaving_sheds", "label": "West Timber Stilt Causeway",
		"x0": -36.0, "x1": -28.0, "z0": 10.0, "z1": 34.0, "y": PIER_Y, "h": 10.0, "vessel": false},
	{"id": "mat_loom_hall", "zone": "mat_weaving_sheds", "label": "Great Reed-Mat Vertical Loom Hall",
		"x0": -54.0, "x1": -36.0, "z0": 14.0, "z1": 26.0, "y": 1.1, "h": 4.8, "vessel": false},
	{"id": "dye_wax_workshop", "zone": "mat_weaving_sheds", "label": "Reed Dye Vats & Wax-Lantern Dipping Workshop",
		"x0": -54.0, "x1": -36.0, "z0": 4.0, "z1": 14.0, "y": 1.1, "h": 4.8, "vessel": false},
	{"id": "reed_curing_loft", "zone": "mat_weaving_sheds", "label": "Elevated Reed-Curing & Bale Loft (+2.7 m)",
		"x0": -54.0, "x1": -36.0, "z0": 26.0, "z1": 34.0, "y": 2.7, "h": 4.4, "vessel": false},

	# ---- Zone III: blue_lotus_ponds (4 fixed rooms, X in [-54, -26], Z in [-28, +10])
	{"id": "berth_b_pier", "zone": "blue_lotus_ponds", "label": "Berth B — Blue-Lotus Walled Ponds Pier",
		"x0": -36.0, "x1": -26.0, "z0": -8.0, "z1": 10.0, "y": PIER_Y, "h": 12.0, "vessel": false},
	{"id": "lotus_causeway", "zone": "blue_lotus_ponds", "label": "Four Walled Blue-Lotus Ponds & Cross Dike",
		"x0": -54.0, "x1": -36.0, "z0": -8.0, "z1": 4.0, "y": PIER_Y, "h": 12.0, "vessel": false},
	{"id": "pleasure_scales_pavilion", "zone": "blue_lotus_ponds", "label": "Pleasure-Dome Steward's Triple-Gold Scales Pavilion",
		"x0": -54.0, "x1": -36.0, "z0": -20.0, "z1": -8.0, "y": PIER_Y, "h": 4.8, "vessel": false},
	{"id": "fishermonks_tea_hut", "zone": "blue_lotus_ponds", "label": "Azure Dream Fishermonks' Tea Hut & Reed Blind",
		"x0": -36.0, "x1": -26.0, "z0": -28.0, "z1": -8.0, "y": PIER_Y, "h": 4.4, "vessel": false},

	# ---- Zone IV: rill_mouth_berths (6 fixed rooms, East X >= +26 & North Z <= -26)
	{"id": "south_east_bridge", "zone": "rill_mouth_berths", "label": "South-East Marsh Channel Footbridge",
		"x0": 16.0, "x1": 36.0, "z0": 26.0, "z1": 34.0, "y": PIER_Y, "h": 12.0, "vessel": false},
	{"id": "east_marsh_boardwalk", "zone": "rill_mouth_berths", "label": "East Reed-Bank Stilt Boardwalk",
		"x0": 26.0, "x1": 36.0, "z0": 8.0, "z1": 26.0, "y": PIER_Y, "h": 12.0, "vessel": false},
	{"id": "berth_c_pier", "zone": "rill_mouth_berths", "label": "Berth C — Rill-Mouth Current-Race Piling Dock",
		"x0": 26.0, "x1": 36.0, "z0": -10.0, "z1": 8.0, "y": PIER_Y, "h": 12.0, "vessel": false},
	{"id": "weir_sluice_deck", "zone": "rill_mouth_berths", "label": "Qorī Rill-Mouth Timber Weir Sluice Gate",
		"x0": 36.0, "x1": 52.0, "z0": -10.0, "z1": 8.0, "y": PIER_Y, "h": 10.0, "vessel": false},
	{"id": "north_mist_causeway", "zone": "rill_mouth_berths", "label": "North-East Mist-Reed Dike Walk",
		"x0": 26.0, "x1": 36.0, "z0": -38.0, "z1": -10.0, "y": PIER_Y, "h": 12.0, "vessel": false},
	{"id": "berth_d_mist_ring", "zone": "rill_mouth_berths", "label": "Berth D — Outer Mist-Reed Lantern Ring Pier",
		"x0": -22.0, "x1": 26.0, "z0": -38.0, "z1": -26.0, "y": PIER_Y, "h": 12.0, "vessel": false},

	# ---- Zone VIII: azure_hermit_cove (3 fixed rooms, Far NW Hidden Reed Isle)
	{"id": "skiff_shed", "zone": "azure_hermit_cove", "label": "Grēṭ-Āil Night-Fishermonks' Skiff Shed",
		"x0": -36.0, "x1": -22.0, "z0": -42.0, "z1": -28.0, "y": PIER_Y, "h": 4.4, "vessel": false},
	{"id": "debate_hearth_deck", "zone": "azure_hermit_cove", "label": "Sleeping-Wheel Debate Bench & Lotus-Mortar Hearth",
		"x0": -54.0, "x1": -36.0, "z0": -42.0, "z1": -28.0, "y": PIER_Y, "h": 4.6, "vessel": false},
	{"id": "cove_lantern_walk", "zone": "azure_hermit_cove", "label": "West Reed-Screen Indigo Lantern Gallery",
		"x0": -54.0, "x1": -36.0, "z0": -28.0, "z1": -20.0, "y": PIER_Y, "h": 4.4, "vessel": false},

	# ---- Zone V: shrine_mudhif_nave (5 MOVING VESSEL rooms, vessel-local coords, y = +1.50 m!)
	{"id": "bow_gangplank_porch", "zone": "shrine_mudhif_nave", "label": "Hinged Bow Gangplank & Braided Reed Porch",
		"x0": -4.6, "x1": 4.6, "z0": 9.0, "z1": 13.0, "y": DECK_Y, "h": 2.6, "vessel": true},
	{"id": "mudhif_great_nave", "zone": "shrine_mudhif_nave", "label": "Parabolic Reed Mudhif Cathedral Nave & Water-Well",
		"x0": -4.6, "x1": 4.6, "z0": -1.0, "z1": 9.0, "y": DECK_Y, "h": 9.2, "vessel": true},
	{"id": "inner_woven_sanctum", "zone": "shrine_mudhif_nave", "label": "Woven Inner Sanctum & Water-Mirror Oculus",
		"x0": -4.6, "x1": 4.6, "z0": -5.5, "z1": -1.0, "y": DECK_Y, "h": 8.6, "vessel": true},
	{"id": "keeper_tea_sleepers", "zone": "shrine_mudhif_nave", "label": "Keeper's Floating Tea-Hearth & Guest Sleepers",
		"x0": -7.4, "x1": -4.6, "z0": -5.5, "z1": 9.0, "y": DECK_Y, "h": 3.4, "vessel": true},
	{"id": "east_offering_aisle", "zone": "shrine_mudhif_nave", "label": "East Woven-Mat Offering Gallery",
		"x0": 4.6, "x1": 7.4, "z0": -5.5, "z1": 2.0, "y": DECK_Y, "h": 3.4, "vessel": true},

	# ---- Zone VI: shrine_rudder_deck (4 MOVING VESSEL rooms, y = +1.50 / +4.30 m!)
	{"id": "stern_gallery_under", "zone": "shrine_rudder_deck", "label": "Shaded Stern Wave-Wheel Clutch Arcade",
		"x0": -7.4, "x1": 4.6, "z0": -9.0, "z1": -5.5, "y": DECK_Y, "h": 2.55, "vessel": true},
	{"id": "stern_helm_deck", "zone": "shrine_rudder_deck", "label": "Pole-Wardens' Stern Helm-Pin & Departure Bell Deck",
		"x0": -7.4, "x1": 4.6, "z0": -14.0, "z1": -9.0, "y": DECK_Y, "h": 11.5, "vessel": true},
	{"id": "choir_stair_bay", "zone": "shrine_rudder_deck", "label": "Choir Wind-Organ Loft Stair Bay",
		"x0": 4.6, "x1": 7.4, "z0": -12.2, "z1": -5.5, "y": DECK_Y, "h": 6.5, "vessel": true},
	{"id": "wind_organ_loft", "zone": "shrine_rudder_deck", "label": "Reed Wind-Organ Choir Loft (+4.3 m)",
		"x0": -4.6, "x1": 4.6, "z0": -9.0, "z1": -5.5, "y": LOFT_Y, "h": 5.5, "vessel": true},

	# ---- Zone VII: shrine_pontoon_hold (2 MOVING VESSEL rooms, y = -0.85 m!)
	{"id": "pontoon_bilge_hold", "zone": "shrine_pontoon_hold", "label": "Under-Deck Cedar Buoyancy Bilge & Seed Ark (-0.85 m)",
		"x0": -5.6, "x1": 4.6, "z0": -6.0, "z1": 8.8, "y": BILGE_Y, "h": 2.10, "vessel": true},
	{"id": "hold_companionway", "zone": "shrine_pontoon_hold", "label": "Pontoon Hold Cedar Companionway Stair",
		"x0": 4.6, "x1": 7.4, "z0": 2.0, "z1": 9.0, "y": BILGE_Y, "h": 5.75, "vessel": true},
]

## Fixed shore links + vessel-internal links + 4 dynamic berth gangplank links!
const LINKS: Array[Dictionary] = [
	# Zone I: Knoll & Town Ghat
	{"a": "weavers_knoll", "b": "ghat_stair_court", "at": Vector3(0.0, 4.5, 44.0), "w": 6.0, "h": 6.0},
	{"a": "ghat_stair_court", "b": "berth_a_pier", "at": Vector3(0.0, PIER_Y, 34.0), "w": 6.0, "h": 6.0},
	{"a": "berth_a_pier", "b": "punt_ferry_dock", "at": Vector3(-14.0, PIER_Y, 30.0), "w": 5.0, "h": 6.0},
	{"a": "berth_a_pier", "b": "south_east_bridge", "at": Vector3(16.0, PIER_Y, 30.0), "w": 5.0, "h": 6.0},

	# Zone II: Mat-Weaving Sheds & Wax-Lantern Workshop
	{"a": "punt_ferry_dock", "b": "west_stilt_boardwalk", "at": Vector3(-28.0, PIER_Y, 30.0), "w": 4.0, "h": 5.0},
	{"a": "west_stilt_boardwalk", "b": "mat_loom_hall", "at": Vector3(-36.0, 1.0, 20.0), "w": 3.0, "h": 3.2},
	{"a": "west_stilt_boardwalk", "b": "dye_wax_workshop", "at": Vector3(-36.0, 1.0, 12.0), "w": 2.6, "h": 3.2},
	{"a": "mat_loom_hall", "b": "dye_wax_workshop", "at": Vector3(-45.0, 1.1, 14.0), "w": 3.0, "h": 3.2},
	{"a": "mat_loom_hall", "b": "reed_curing_loft", "at": Vector3(-40.0, 2.7, 26.0), "w": 2.4, "h": 3.0},

	# Zone III: Walled Blue-Lotus Ponds & Berth B
	{"a": "west_stilt_boardwalk", "b": "berth_b_pier", "at": Vector3(-32.0, PIER_Y, 10.0), "w": 5.0, "h": 6.0},
	{"a": "berth_b_pier", "b": "lotus_causeway", "at": Vector3(-36.0, PIER_Y, -2.0), "w": 4.0, "h": 6.0},
	{"a": "dye_wax_workshop", "b": "lotus_causeway", "at": Vector3(-45.0, 1.0, 4.0), "w": 2.6, "h": 3.2},
	{"a": "lotus_causeway", "b": "pleasure_scales_pavilion", "at": Vector3(-45.0, PIER_Y, -8.0), "w": 3.2, "h": 3.4},
	{"a": "berth_b_pier", "b": "fishermonks_tea_hut", "at": Vector3(-31.0, PIER_Y, -8.0), "w": 3.0, "h": 3.2},
	{"a": "pleasure_scales_pavilion", "b": "fishermonks_tea_hut", "at": Vector3(-36.0, PIER_Y, -14.0), "w": 2.4, "h": 3.0},

	# Zone VIII: Azure Dream Hermit Cove (incl. Link #3 Sliding Reed Blind!)
	{"a": "fishermonks_tea_hut", "b": "skiff_shed", "at": Vector3(-31.0, PIER_Y, -28.0), "w": 2.6, "h": 3.0},
	{"a": "pleasure_scales_pavilion", "b": "cove_lantern_walk", "at": Vector3(-45.0, PIER_Y, -20.0), "w": 2.4, "h": 3.0},
	{"a": "fishermonks_tea_hut", "b": "cove_lantern_walk", "at": Vector3(-36.0, PIER_Y, -24.0), "w": 2.4, "h": 3.0},
	{"a": "cove_lantern_walk", "b": "debate_hearth_deck", "at": Vector3(-45.0, PIER_Y, -28.0), "w": 3.0, "h": 3.2},
	{"a": "debate_hearth_deck", "b": "skiff_shed", "at": Vector3(-36.0, PIER_Y, -35.0), "w": 3.0, "h": 3.2},

	# Zone IV: East Boardwalk, Berth C, Weir Sluice, North Dike & Berth D
	{"a": "south_east_bridge", "b": "east_marsh_boardwalk", "at": Vector3(31.0, PIER_Y, 26.0), "w": 5.0, "h": 6.0},
	{"a": "east_marsh_boardwalk", "b": "berth_c_pier", "at": Vector3(31.0, PIER_Y, 8.0), "w": 5.0, "h": 6.0},
	{"a": "berth_c_pier", "b": "weir_sluice_deck", "at": Vector3(36.0, PIER_Y, -1.0), "w": 4.0, "h": 5.0},
	{"a": "berth_c_pier", "b": "north_mist_causeway", "at": Vector3(31.0, PIER_Y, -10.0), "w": 5.0, "h": 6.0},
	{"a": "north_mist_causeway", "b": "berth_d_mist_ring", "at": Vector3(26.0, PIER_Y, -32.0), "w": 5.0, "h": 6.0},
	{"a": "berth_d_mist_ring", "b": "skiff_shed", "at": Vector3(-22.0, PIER_Y, -33.0), "w": 3.0, "h": 3.2},

	# Dynamic Hinged Bow Gangplank Links (one active per docked berth A, B, C, or D!)
	{"a": "berth_a_pier", "b": "bow_gangplank_porch", "at": Vector3(0.0, 1.2, 26.0), "w": 2.4, "h": 2.6, "berth": "A"},
	{"a": "berth_b_pier", "b": "bow_gangplank_porch", "at": Vector3(-26.0, 1.2, 0.0), "w": 2.4, "h": 2.6, "berth": "B"},
	{"a": "berth_c_pier", "b": "bow_gangplank_porch", "at": Vector3(26.0, 1.2, 0.0), "w": 2.4, "h": 2.6, "berth": "C"},
	{"a": "berth_d_mist_ring", "b": "bow_gangplank_porch", "at": Vector3(0.0, 1.2, -26.0), "w": 2.4, "h": 2.6, "berth": "D"},

	# Vessel-Internal Links (Zones V, VI, VII — local coordinates)
	{"a": "bow_gangplank_porch", "b": "mudhif_great_nave", "at": Vector3(0.0, DECK_Y, 9.0), "w": 3.2, "h": 2.55, "vessel": true},
	{"a": "mudhif_great_nave", "b": "inner_woven_sanctum", "at": Vector3(0.0, DECK_Y, -1.0), "w": 3.6, "h": 5.0, "vessel": true},
	{"a": "mudhif_great_nave", "b": "keeper_tea_sleepers", "at": Vector3(-4.6, DECK_Y, 4.0), "w": 2.6, "h": 2.8, "vessel": true},
	{"a": "inner_woven_sanctum", "b": "keeper_tea_sleepers", "at": Vector3(-4.6, DECK_Y, -3.2), "w": 2.2, "h": 2.8, "vessel": true},
	{"a": "mudhif_great_nave", "b": "east_offering_aisle", "at": Vector3(4.6, DECK_Y, 0.5), "w": 2.2, "h": 2.8, "vessel": true},
	{"a": "inner_woven_sanctum", "b": "east_offering_aisle", "at": Vector3(4.6, DECK_Y, -3.2), "w": 2.2, "h": 2.8, "vessel": true},
	{"a": "inner_woven_sanctum", "b": "stern_gallery_under", "at": Vector3(0.0, DECK_Y, -5.5), "w": 3.2, "h": 2.5, "vessel": true},
	{"a": "keeper_tea_sleepers", "b": "stern_gallery_under", "at": Vector3(-6.0, DECK_Y, -5.5), "w": 2.0, "h": 2.5, "vessel": true},
	{"a": "stern_gallery_under", "b": "stern_helm_deck", "at": Vector3(-1.4, DECK_Y, -9.0), "w": 4.2, "h": 2.5, "vessel": true},
	{"a": "stern_helm_deck", "b": "choir_stair_bay", "at": Vector3(4.6, DECK_Y, -10.8), "w": 2.2, "h": 3.0, "vessel": true},
	{"a": "choir_stair_bay", "b": "wind_organ_loft", "at": Vector3(4.6, LOFT_Y, -7.2), "w": 2.2, "h": 2.8, "vessel": true},
	{"a": "east_offering_aisle", "b": "hold_companionway", "at": Vector3(6.0, DECK_Y, 2.0), "w": 2.2, "h": 2.8, "vessel": true},
	{"a": "mudhif_great_nave", "b": "hold_companionway", "at": Vector3(4.6, DECK_Y, 3.0), "w": 2.0, "h": 2.8, "vessel": true},
	{"a": "hold_companionway", "b": "pontoon_bilge_hold", "at": Vector3(4.6, BILGE_Y, 7.6), "w": 2.0, "h": 2.05, "vessel": true},
]


static func berth_transform(bid: String) -> Transform3D:
	var b: Dictionary = BERTHS.get(bid, BERTHS["A"])
	return Transform3D(Basis(Vector3.UP, float(b["yaw"])), b["origin"] as Vector3)


static func transit_transform(from_id: String, to_id: String, u: float) -> Transform3D:
	var t := clampf(u, 0.0, 1.0)
	var s := t * t * (3.0 - 2.0 * t)
	var b0: Dictionary = BERTHS.get(from_id, BERTHS["A"])
	var b1: Dictionary = BERTHS.get(to_id, BERTHS["B"])
	var p0: Vector3 = b0["origin"]
	var p1: Vector3 = b1["origin"]
	# Graceful quadratic Bezier curving smoothly through the center of the open lagoon (0, 0, 0)!
	var mid := Vector3.ZERO
	var pos := (1.0 - s) * (1.0 - s) * p0 + 2.0 * (1.0 - s) * s * mid + s * s * p1
	var yaw := lerp_angle(float(b0["yaw"]), float(b1["yaw"]), s)
	return Transform3D(Basis(Vector3.UP, yaw), pos)


static func room_by_id(rid: String) -> Dictionary:
	for r: Dictionary in ROOMS:
		if str(r["id"]) == rid:
			return r
	return {}


static func zone_frames(berth_id := "A") -> Dictionary:
	var out := {}
	var vxf := berth_transform(berth_id)
	for zid: String in ORDER:
		var z: Dictionary = ZONES[zid]
		if bool(z.get("vessel", false)):
			out[zid] = vxf
		else:
			out[zid] = Transform3D(Basis.IDENTITY, z["frame"] as Vector3)
	return out


## Returns room boxes in world coordinates for a given vessel transform!
static func all_rooms_runtime(vessel_xf: Transform3D = Transform3D.IDENTITY) -> Array:
	var vxf := berth_transform("A") if vessel_xf == Transform3D.IDENTITY else vessel_xf
	var out: Array = []
	for r: Dictionary in ROOMS:
		var local_box := AABB(
			Vector3(float(r["x0"]), float(r["y"]), float(r["z0"])),
			Vector3(float(r["x1"]) - float(r["x0"]), float(r["h"]), float(r["z1"]) - float(r["z0"]))
		)
		var is_v := bool(r.get("vessel", false))
		out.append({
			"id": r["id"],
			"zone": r["zone"],
			"label": r["label"],
			"vessel": is_v,
			"local_box": local_box,
			"box": (vxf * local_box) if is_v else local_box,
		})
	return out


## Comprehensive structural, 3D overlap, lagoon clearance, 4-berth gangplank alignment,
## and 4-berth full reachability audit!
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity, bay bounds, lagoon exclusion & vessel hull bounds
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
		if x1 <= x0 + 0.5 or z1 <= z0 + 0.5 or h < 2.0:
			faults.append("degenerate room bounds: " + rid)
		if bool(r.get("vessel", false)):
			if x0 < -7.5 or x1 > 7.5 or z0 < -14.2 or z1 > 13.2:
				faults.append("vessel room outside 15x27 m reed hull bounds: " + rid)
		else:
			if x0 < -58.0 or x1 > 58.0 or z0 < -54.0 or z1 > 54.0:
				faults.append("shore room outside bay bounds: " + rid)
			# Shore rooms must NEVER intrude inside the open [-26,+26] x [-26,+26] central lagoon!
			var ox := minf(x1, LAGOON_HALF) - maxf(x0, -LAGOON_HALF)
			var oz := minf(z1, LAGOON_HALF) - maxf(z0, -LAGOON_HALF)
			if ox > 0.05 and oz > 0.05:
				faults.append("shore room intrudes into open central lagoon: %s (%.2fx%.2f)" % [rid, ox, oz])

	# 2. Pairwise 3D volume overlap check (separately on fixed shore & on moving vessel!)
	var eps := 0.05
	for i in ROOMS.size():
		var a: Dictionary = ROOMS[i]
		for j in range(i + 1, ROOMS.size()):
			var b: Dictionary = ROOMS[j]
			if bool(a.get("vessel", false)) != bool(b.get("vessel", false)):
				continue
			var ox := minf(float(a["x1"]), float(b["x1"])) - maxf(float(a["x0"]), float(b["x0"]))
			var oz := minf(float(a["z1"]), float(b["z1"])) - maxf(float(a["z0"]), float(b["z0"]))
			var oy := minf(float(a["y"]) + float(a["h"]), float(b["y"]) + float(b["h"])) - maxf(float(a["y"]), float(b["y"]))
			if ox > eps and oz > eps and oy > eps:
				faults.append("3D volume overlap between %s and %s (%.2fx%.2fx%.2f)" % [a["id"], b["id"], ox, oy, oz])

	# 3. Link width/height check & full reachability from weavers_knoll AT EVERY BERTH A, B, C, D!
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		if not by_id.has(a) or not by_id.has(b):
			faults.append("link references missing room: %s <-> %s" % [a, b])
			continue
		var w := float(lk["w"]); var h := float(lk["h"])
		if w < 1.50 or h < 2.00:
			faults.append("link too narrow/low: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])

	for bid: String in BERTH_ORDER:
		var adj := {}
		for rid: String in by_id:
			adj[rid] = []
		for lk: Dictionary in LINKS:
			if lk.has("berth") and str(lk["berth"]) != bid:
				continue
			var a := str(lk["a"]); var b := str(lk["b"])
			if by_id.has(a) and by_id.has(b):
				(adj[a] as Array).append(b)
				(adj[b] as Array).append(a)
		var seen := {"weavers_knoll": true}
		var q: Array[String] = ["weavers_knoll"]
		while not q.is_empty():
			var cur: String = q.pop_front()
			for nxt: String in adj[cur]:
				if not seen.has(nxt):
					seen[nxt] = true
					q.append(nxt)
		for rid: String in by_id:
			if not seen.has(rid):
				faults.append("at Berth %s, room unreachable from weavers_knoll: %s" % [bid, rid])

	# 4. Exact 4-Berth Gangplank Alignment Check (<= 1 cm tolerance!)
	for bid: String in BERTH_ORDER:
		var xf := berth_transform(bid)
		var tip := xf * Vector3(0.0, PIER_Y, GANGPLANK_TIP_Z)
		var edge: Vector3 = (BERTHS[bid] as Dictionary)["dock_edge"]
		var err := tip.distance_to(edge)
		if err > 0.01:
			faults.append("Berth %s gangplank misalignment: %.4f m (> 1 cm)" % [bid, err])

	return faults
