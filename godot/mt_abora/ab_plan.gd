extends RefCounted
## SUMMIT OF MT. ABORA PILGRIMAGE SHRINE — ARCHITECTURAL PLAN AS DATA.
## "The Damsel's Dulcimer Sanctuary, the Eight-Spoked Caldera Kora & the Mirror of the Dome in Air"
## Scene: godot/mt_abora_shrine.tscn (site_px = (840.25, 1498.4), drawn (-208, -3112) on Grēṭ-Āil).
##
## Canon Physics & Biome:
##   - 1.174 atm dense air (+2,480 m ASL 1:1; 161 m below tree line, 1,025 m below winter snowline)
##   - +7.4 deg C mean / -7.0 deg C winter pre-dawn rime-wind (ZERO hypoxia props, ZERO glaciers!)
##   - Bare volcanic charcoal andesite, ruddy ochre-red tuff, basalt scree, wind-bent highland scrub,
##     and still reed-ringed 640 m extinct volcanic Crater Lake ("Mirror of the Dome in Air").
##
## Spatial Layout:
##   8 Zones · 31 Non-Overlapping Rooms · 43 Face-Aligned Zero-Dead-End Links
##   Vertical Range: -8.4 m (Mirror Terrace & Blue-Lotus Pier) to +5.6 m (Station-Watch Armillary Spire)
##   N-S Meridian Caldera-Lip Cut: x = 0.0 (South Switchback -> Meridian Gate -> Kora Sundial ->
##     -2.4 m Prayer-Wheel Tunnel -> +5.6 m Armillary Spire -> Cantilevered Dulcimer Rotunda -> -8.4 m Mirror!)
##   E-W Crest-Ridge Cut: z = +3.0 (-2.4 m Geothermal Cistern -> -0.8 m Butter-Tea Hearth ->
##     0.0 m Kora Sundial Court -> 0.0 m Cantors' Workshop!)

const ORDER: Array[String] = [
	"ab_meridian_gate",
	"ab_refuge",
	"ab_kora_court",
	"ab_wheel_tunnel",
	"ab_dulcimer_rotunda",
	"ab_armillary_spire",
	"ab_cloister",
	"ab_mirror_terrace",
]

## Clockwise 8 Prismarchy Spoke-Chortens circling the lowered-eye Kora Court (y = 0.0 m)
const CHORTEN_SPECS: Array[Dictionary] = [
	{"idx": 0, "id": "blue",      "name": "Azure Dream (Blue)",      "pos": Vector3( -9.5, 0.0,  18.8), "mat": "ab.spoke.blue"},
	{"idx": 1, "id": "saffron",   "name": "History Monks (Saffron)", "pos": Vector3(-18.5, 0.0,   9.0), "mat": "ab.spoke.saffron"},
	{"idx": 2, "id": "gold",      "name": "Order of Beacon (Gold)",  "pos": Vector3(-18.5, 0.0,  -4.0), "mat": "ab.spoke.gold"},
	{"idx": 3, "id": "crimson",   "name": "Flashing Eye (Crimson)",  "pos": Vector3( -9.5, 0.0, -13.0), "mat": "ab.spoke.crimson"},
	{"idx": 4, "id": "violet",    "name": "Violet Storm (Violet)",   "pos": Vector3(  9.5, 0.0, -13.0), "mat": "ab.spoke.violet"},
	{"idx": 5, "id": "turquoise", "name": "Glazier Sky (Turquoise)", "pos": Vector3( 18.5, 0.0,  -4.0), "mat": "ab.spoke.turquoise"},
	{"idx": 6, "id": "white",     "name": "White Lily (White)",      "pos": Vector3( 18.5, 0.0,   9.0), "mat": "ab.spoke.white"},
	{"idx": 7, "id": "green",     "name": "Verdant Grove (Green)",   "pos": Vector3(  9.5, 0.0,  18.8), "mat": "ab.spoke.green"},
]

const ZONES := {
	"ab_meridian_gate": {
		"title": "South Meridian Arrival Gate & Stave Court",
		"sub": "xd.trail.abora Terminus · Erehwon Meridian Arch · SE Supply Hoist Davit",
		"see": ["ab_refuge", "ab_kora_court", "ab_armillary_spire", "ab_cloister"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.98,
		"fog": Color(0.46, 0.56, 0.68),
		"fog_d": 0.0009,
	},
	"ab_refuge": {
		"title": "Pilgrims' Butter-Tea Refuge & Geothermal Cistern",
		"sub": "Felt-Curtained Wind Airlock · Spiced-Milk Hearth · -2.4 m Volcanic Warm-Vent",
		"see": ["ab_meridian_gate", "ab_kora_court"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.06,
		"fog": Color(0.24, 0.16, 0.10),
		"fog_d": 0.0024,
	},
	"ab_kora_court": {
		"title": "Eight-Spoked Pan-Prismarchy Kora Court",
		"sub": "Lowered-Eye Lotus Paving · Eight Color-Banded Chortens · Broken-Wheel Sundial",
		"see": ["ab_meridian_gate", "ab_refuge", "ab_wheel_tunnel", "ab_armillary_spire", "ab_cloister"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.98,
		"fog": Color(0.44, 0.54, 0.66),
		"fog_d": 0.0009,
	},
	"ab_wheel_tunnel": {
		"title": "Rock-Cut Prayer-Wheel & Whisper Tunnel (-2.4 m)",
		"sub": "Basalt Barrel Gallery · 16 Spinning Brass Gīt Drums · Acoustic Whisper Alcoves",
		"see": ["ab_kora_court", "ab_dulcimer_rotunda"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.04,
		"fog": Color(0.18, 0.13, 0.09),
		"fog_d": 0.0030,
	},
	"ab_dulcimer_rotunda": {
		"title": "Cantilevered Dulcimer Resonance Rotunda",
		"sub": "Parabolic Cedar Acoustic Shell · Grand 7-Bridge Dulcimer · 640 m Crater Drop",
		"see": ["ab_wheel_tunnel", "ab_armillary_spire", "ab_mirror_terrace"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.64,
		"fog": Color(0.32, 0.42, 0.52),
		"fog_d": 0.0014,
	},
	"ab_armillary_spire": {
		"title": "Station-Watch Armillary & Ephemeris Spire (+5.6 m)",
		"sub": "Glazier Moonglass Sighting Vanes · 8th Calibration Vane · 360° Rim Alidade",
		"see": ["ab_meridian_gate", "ab_kora_court", "ab_dulcimer_rotunda", "ab_cloister", "ab_mirror_terrace"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 1.00,
		"fog": Color(0.42, 0.54, 0.68),
		"fog_d": 0.0008,
	},
	"ab_cloister": {
		"title": "Cantors' & Azure-Dream Monks' Cliff Cloister",
		"sub": "Azure-Dream Parlor · Dulcimer Stringing Workshop · Guest Cells · Honey Cellar",
		"see": ["ab_meridian_gate", "ab_kora_court", "ab_armillary_spire"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.14,
		"fog": Color(0.22, 0.18, 0.14),
		"fog_d": 0.0022,
	},
	"ab_mirror_terrace": {
		"title": "Andesite Crater Stair & Mirror Libation Terrace (-8.4 m)",
		"sub": "Parapet-Guarded Caldera Stair · Honey-Milk Basin · Floating Blue-Lotus Vigil",
		"see": ["ab_dulcimer_rotunda", "ab_armillary_spire"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.28, 0.42, 0.58),
		"fog_d": 0.0011,
	},
}

## 31 non-overlapping architectural rooms across 8 zones & levels -8.4 .. +5.6 m.
const ROOMS: Array[Dictionary] = [
	# Zone I: ab_meridian_gate (4 rooms, y = -3.2 / 0.0 m)
	{"id": "switchback_landing", "zone": "ab_meridian_gate", "label": "xd.trail.abora Final Switchback Landing",
		"x0": -12.0, "x1": 12.0, "z0": 40.0, "z1": 56.0, "y": -3.2, "h": 18.0},
	{"id": "meridian_gate_court", "zone": "ab_meridian_gate", "label": "Erehwon Meridian Arch & Arrival Court",
		"x0": -12.0, "x1": 12.0, "z0": 24.0, "z1": 40.0, "y": 0.0, "h": 18.0},
	{"id": "stave_wind_shelter", "zone": "ab_meridian_gate", "label": "Climbers' Walking-Stave Shelter & Porch",
		"x0": -24.0, "x1": -12.0, "z0": 24.0, "z1": 40.0, "y": 0.0, "h": 4.8},
	{"id": "supply_hoist_deck", "zone": "ab_meridian_gate", "label": "SE Pack-Mule & Supply Hoist Davit Deck",
		"x0": 12.0, "x1": 24.0, "z0": 24.0, "z1": 40.0, "y": 0.0, "h": 18.0},

	# Zone II: ab_refuge (4 rooms, y = 0.0 / -0.8 / -2.4 m)
	{"id": "refuge_airlock", "zone": "ab_refuge", "label": "Felt-Curtained Wind Airlock",
		"x0": -38.0, "x1": -24.0, "z0": 16.0, "z1": 28.0, "y": 0.0, "h": 3.8},
	{"id": "butter_tea_hearth", "zone": "ab_refuge", "label": "Sunken Butter-Tea & Warm-Milk Hearth",
		"x0": -38.0, "x1": -24.0, "z0": -2.0, "z1": 16.0, "y": -0.8, "h": 4.4},
	{"id": "pilgrim_alcoves", "zone": "ab_refuge", "label": "Wool-Blanketed Pilgrim Sleeping Alcoves",
		"x0": -46.0, "x1": -24.0, "z0": -12.0, "z1": -2.0, "y": -0.8, "h": 4.2},
	{"id": "geothermal_cistern", "zone": "ab_refuge", "label": "Volcanic Geothermal Warm-Vent Cistern",
		"x0": -46.0, "x1": -38.0, "z0": -2.0, "z1": 16.0, "y": -2.4, "h": 4.6},

	# Zone III: ab_kora_court (5 rooms, y = 0.0 m, open sky behind battered wind-baffles)
	{"id": "kora_south", "zone": "ab_kora_court", "label": "South Lowered-Eye Kora Ambulatory",
		"x0": -24.0, "x1": 24.0, "z0": 16.0, "z1": 24.0, "y": 0.0, "h": 18.0},
	{"id": "kora_west", "zone": "ab_kora_court", "label": "West Lowered-Eye Kora Ambulatory",
		"x0": -24.0, "x1": -14.0, "z0": -10.0, "z1": 16.0, "y": 0.0, "h": 18.0},
	{"id": "kora_north", "zone": "ab_kora_court", "label": "North Caldera-Crest Kora Ambulatory",
		"x0": -24.0, "x1": 24.0, "z0": -16.0, "z1": -10.0, "y": 0.0, "h": 18.0},
	{"id": "kora_east", "zone": "ab_kora_court", "label": "East Lowered-Eye Kora Ambulatory",
		"x0": 14.0, "x1": 24.0, "z0": -10.0, "z1": 16.0, "y": 0.0, "h": 18.0},
	{"id": "sundial_hub", "zone": "ab_kora_court", "label": "Broken-Wheel Meridian Sundial Court",
		"x0": -14.0, "x1": 14.0, "z0": -10.0, "z1": 16.0, "y": 0.0, "h": 18.0},

	# Zone IV: ab_wheel_tunnel (4 rooms, y = -2.4 m bored beneath the +5.6 m caldera ridge!)
	{"id": "tunnel_west_portal", "zone": "ab_wheel_tunnel", "label": "West Stepped Basalt Tunnel Portal",
		"x0": -18.0, "x1": -10.0, "z0": -28.0, "z1": -16.0, "y": -2.4, "h": 5.4},
	{"id": "prayer_wheel_gallery", "zone": "ab_wheel_tunnel", "label": "16-Drum Brass Gīt Prayer-Wheel Tunnel",
		"x0": -10.0, "x1": 10.0, "z0": -32.0, "z1": -16.0, "y": -2.4, "h": 3.2},
	{"id": "whisper_alcove_north", "zone": "ab_wheel_tunnel", "label": "Acoustic Whisper Alcoves & Rotunda Stair",
		"x0": -10.0, "x1": 10.0, "z0": -36.0, "z1": -32.0, "y": -2.4, "h": 5.8},
	{"id": "tunnel_east_portal", "zone": "ab_wheel_tunnel", "label": "East Stepped Basalt Tunnel Portal",
		"x0": 10.0, "x1": 18.0, "z0": -28.0, "z1": -16.0, "y": -2.4, "h": 5.4},

	# Zone V: ab_dulcimer_rotunda (2 rooms, y = 0.0 m overhanging the 640 m Crater Lake!)
	{"id": "rotunda_threshold", "zone": "ab_dulcimer_rotunda", "label": "Damsel Cantors' Chanting Steps & Vestibule",
		"x0": -16.0, "x1": 16.0, "z0": -42.0, "z1": -36.0, "y": 0.0, "h": 7.4},
	{"id": "dulcimer_dome", "zone": "ab_dulcimer_rotunda", "label": "Cantilevered Parabolic Dulcimer Acoustic Dome",
		"x0": -16.0, "x1": 16.0, "z0": -56.0, "z1": -42.0, "y": 0.0, "h": 7.8},

	# Zone VI: ab_armillary_spire (4 rooms, y = 0.0 -> +5.6 m crest ridge!)
	{"id": "spire_west_stair", "zone": "ab_armillary_spire", "label": "West Basalt Crest Ascent Stair",
		"x0": -24.0, "x1": -18.0, "z0": -32.0, "z1": -16.0, "y": 0.0, "h": 9.6},
	{"id": "armillary_deck", "zone": "ab_armillary_spire", "label": "Station-Watch Armillary & Moonglass Deck",
		"x0": -18.0, "x1": 18.0, "z0": -28.0, "z1": -16.0, "y": 5.6, "h": 12.0},
	{"id": "ephemeris_desk_bay", "zone": "ab_armillary_spire", "label": "History Monk Ephemeris Loggia & Alidade",
		"x0": -14.0, "x1": 14.0, "z0": -32.0, "z1": -28.0, "y": 5.6, "h": 4.4},
	{"id": "spire_east_stair", "zone": "ab_armillary_spire", "label": "East Basalt Crest Descent Stair",
		"x0": 18.0, "x1": 24.0, "z0": -32.0, "z1": -16.0, "y": 0.0, "h": 9.6},

	# Zone VII: ab_cloister (4 rooms, y = 0.0 / -1.6 m)
	{"id": "steward_parlor", "zone": "ab_cloister", "label": "Azure-Dream Steward's Parlor",
		"x0": 24.0, "x1": 44.0, "z0": 8.0, "z1": 24.0, "y": 0.0, "h": 4.0},
	{"id": "cantors_workshop", "zone": "ab_cloister", "label": "Damsel Cantors' Dulcimer Workshop",
		"x0": 24.0, "x1": 44.0, "z0": -8.0, "z1": 8.0, "y": 0.0, "h": 4.0},
	{"id": "guest_cells", "zone": "ab_cloister", "label": "Pan-Prismarchy Visiting Guest Cells",
		"x0": 24.0, "x1": 44.0, "z0": -20.0, "z1": -8.0, "y": 0.0, "h": 3.8},
	{"id": "honey_milk_cellar", "zone": "ab_cloister", "label": "Vaulted Honey-and-Milk Cellar",
		"x0": 24.0, "x1": 36.0, "z0": -28.0, "z1": -20.0, "y": -1.6, "h": 3.6},

	# Zone VIII: ab_mirror_terrace (4 rooms, y = 0.0 -> -8.4 m Crater Lake Mirror!)
	{"id": "crater_stair_west", "zone": "ab_mirror_terrace", "label": "West Zig-Zag Basalt Crater Stair",
		"x0": -22.0, "x1": -16.0, "z0": -64.0, "z1": -36.0, "y": -8.4, "h": 14.0},
	{"id": "crater_stair_east", "zone": "ab_mirror_terrace", "label": "East Zig-Zag Basalt Crater Stair",
		"x0": 16.0, "x1": 22.0, "z0": -64.0, "z1": -36.0, "y": -8.4, "h": 14.0},
	{"id": "mirror_terrace", "zone": "ab_mirror_terrace", "label": "Crater-Edge Mirror & Libation Terrace",
		"x0": -16.0, "x1": 16.0, "z0": -70.0, "z1": -56.0, "y": -8.4, "h": 18.0},
	{"id": "lotus_vigil_pier", "zone": "ab_mirror_terrace", "label": "Reed-Ringed Blue-Lotus Vigil Pier",
		"x0": -12.0, "x1": 12.0, "z0": -78.0, "z1": -70.0, "y": -8.4, "h": 18.0},
]

## 43 face-aligned zero-dead-end links uniting all 31 rooms across 8 zones!
const LINKS: Array[Dictionary] = [
	# Zone I: South Meridian Gate & Approach
	{"a": "switchback_landing",  "b": "meridian_gate_court", "at": Vector3(0.0, 0.0, 40.0),   "w": 6.0, "h": 6.0},
	{"a": "meridian_gate_court", "b": "stave_wind_shelter",  "at": Vector3(-12.0, 0.0, 30.0), "w": 4.2, "h": 3.4},
	{"a": "meridian_gate_court", "b": "supply_hoist_deck",   "at": Vector3(12.0, 0.0, 30.0),  "w": 4.8, "h": 6.0},
	{"a": "meridian_gate_court", "b": "kora_south",          "at": Vector3(0.0, 0.0, 24.0),   "w": 6.0, "h": 6.0},
	{"a": "stave_wind_shelter",  "b": "kora_south",          "at": Vector3(-18.0, 0.0, 24.0), "w": 3.6, "h": 3.4},
	{"a": "supply_hoist_deck",   "b": "kora_south",          "at": Vector3(18.0, 0.0, 24.0),  "w": 4.8, "h": 6.0},

	# Zone II: Pilgrims' Butter-Tea Refuge & Geothermal Cistern
	{"a": "stave_wind_shelter",  "b": "refuge_airlock",      "at": Vector3(-24.0, 0.0, 26.0), "w": 2.4, "h": 3.0},
	{"a": "kora_south",          "b": "refuge_airlock",      "at": Vector3(-24.0, 0.0, 20.0), "w": 2.6, "h": 3.0},
	{"a": "refuge_airlock",      "b": "butter_tea_hearth",   "at": Vector3(-31.0, 0.0, 16.0), "w": 3.2, "h": 3.0},
	{"a": "butter_tea_hearth",   "b": "geothermal_cistern",  "at": Vector3(-38.0, -0.8, 11.0),"w": 2.4, "h": 3.0},
	{"a": "butter_tea_hearth",   "b": "pilgrim_alcoves",     "at": Vector3(-31.0, -0.8, -2.0),"w": 3.2, "h": 3.0},
	{"a": "pilgrim_alcoves",     "b": "kora_west",           "at": Vector3(-24.0, 0.0, -6.5), "w": 2.4, "h": 3.0},
	{"a": "butter_tea_hearth",   "b": "kora_west",           "at": Vector3(-24.0, 0.0, 7.0),  "w": 2.6, "h": 3.0},

	# Zone III: Eight-Spoked Pan-Prismarchy Kora Court
	{"a": "kora_south", "b": "kora_west",   "at": Vector3(-19.0, 0.0, 16.0), "w": 6.0, "h": 6.0},
	{"a": "kora_west",  "b": "kora_north",  "at": Vector3(-19.0, 0.0, -10.0),"w": 6.0, "h": 6.0},
	{"a": "kora_north", "b": "kora_east",   "at": Vector3(19.0, 0.0, -10.0), "w": 6.0, "h": 6.0},
	{"a": "kora_east",  "b": "kora_south",  "at": Vector3(19.0, 0.0, 16.0),  "w": 6.0, "h": 6.0},
	{"a": "kora_south", "b": "sundial_hub", "at": Vector3(0.0, 0.0, 16.0),   "w": 6.4, "h": 6.0},
	{"a": "kora_west",  "b": "sundial_hub", "at": Vector3(-14.0, 0.0, 3.0),  "w": 6.4, "h": 6.0},
	{"a": "kora_north", "b": "sundial_hub", "at": Vector3(0.0, 0.0, -10.0),  "w": 6.4, "h": 6.0},
	{"a": "kora_east",  "b": "sundial_hub", "at": Vector3(14.0, 0.0, 3.0),   "w": 6.4, "h": 6.0},

	# Zone IV: Rock-Cut Prayer-Wheel & Whisper Tunnel (-2.4 m)
	{"a": "kora_north",           "b": "tunnel_west_portal",   "at": Vector3(-14.0, 0.0, -16.0),  "w": 3.0, "h": 2.9},
	{"a": "kora_north",           "b": "tunnel_east_portal",   "at": Vector3(14.0, 0.0, -16.0),   "w": 3.0, "h": 2.9},
	{"a": "tunnel_west_portal",   "b": "prayer_wheel_gallery", "at": Vector3(-10.0, -2.4, -24.0), "w": 2.8, "h": 2.8},
	{"a": "tunnel_east_portal",   "b": "prayer_wheel_gallery", "at": Vector3(10.0, -2.4, -24.0),  "w": 2.8, "h": 2.8},
	{"a": "prayer_wheel_gallery", "b": "whisper_alcove_north", "at": Vector3(0.0, -2.4, -32.0),   "w": 4.4, "h": 2.8},
	{"a": "whisper_alcove_north", "b": "rotunda_threshold",    "at": Vector3(0.0, 0.0, -36.0),    "w": 4.4, "h": 3.4},

	# Zone V: Cantilevered Dulcimer Resonance Rotunda
	{"a": "rotunda_threshold", "b": "dulcimer_dome", "at": Vector3(0.0, 0.0, -42.0), "w": 12.0, "h": 6.8},

	# Zone VI: Station-Watch Armillary & Ephemeris Spire (+5.6 m)
	{"a": "kora_north",         "b": "spire_west_stair",   "at": Vector3(-21.0, 0.0, -16.0), "w": 3.0, "h": 3.8},
	{"a": "spire_west_stair",   "b": "armillary_deck",     "at": Vector3(-18.0, 5.6, -24.5), "w": 2.8, "h": 3.8},
	{"a": "armillary_deck",     "b": "ephemeris_desk_bay", "at": Vector3(0.0, 5.6, -28.0),   "w": 8.0, "h": 3.8},
	{"a": "armillary_deck",     "b": "spire_east_stair",   "at": Vector3(18.0, 5.6, -24.5),  "w": 2.8, "h": 3.8},
	{"a": "spire_east_stair",   "b": "kora_north",         "at": Vector3(21.0, 0.0, -16.0),  "w": 3.0, "h": 3.8},

	# Zone VII: Cantors' & Azure-Dream Monks' Cliff Cloister
	{"a": "kora_south",       "b": "steward_parlor",    "at": Vector3(24.0, 0.0, 19.5),  "w": 2.6, "h": 3.0},
	{"a": "kora_east",        "b": "steward_parlor",    "at": Vector3(24.0, 0.0, 12.0),  "w": 2.6, "h": 3.0},
	{"a": "kora_east",        "b": "cantors_workshop",  "at": Vector3(24.0, 0.0, 0.0),   "w": 3.0, "h": 3.0},
	{"a": "steward_parlor",   "b": "cantors_workshop",  "at": Vector3(31.0, 0.0, 8.0),   "w": 2.4, "h": 3.0},
	{"a": "cantors_workshop", "b": "guest_cells",       "at": Vector3(31.0, 0.0, -8.0),  "w": 2.4, "h": 3.0},
	{"a": "kora_north",       "b": "guest_cells",       "at": Vector3(24.0, 0.0, -13.0), "w": 2.4, "h": 3.0},
	{"a": "guest_cells",      "b": "honey_milk_cellar", "at": Vector3(29.0, 0.0, -20.0), "w": 2.4, "h": 2.9},

	# Zone VIII: Andesite Crater Stair & Mirror Libation Terrace (-8.4 m)
	{"a": "rotunda_threshold", "b": "crater_stair_west", "at": Vector3(-16.0, 0.0, -39.0),  "w": 2.6, "h": 3.4},
	{"a": "rotunda_threshold", "b": "crater_stair_east", "at": Vector3(16.0, 0.0, -39.0),   "w": 2.6, "h": 3.4},
	{"a": "crater_stair_west", "b": "mirror_terrace",    "at": Vector3(-16.0, -8.4, -60.5), "w": 2.8, "h": 4.2},
	{"a": "crater_stair_east", "b": "mirror_terrace",    "at": Vector3(16.0, -8.4, -60.5),  "w": 2.8, "h": 4.2},
	{"a": "mirror_terrace",    "b": "lotus_vigil_pier",  "at": Vector3(0.0, -8.4, -70.0),   "w": 6.4, "h": 6.0},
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


## Structural, 3D overlap, caldera-rim bounds, reachability, and plumb-clearance audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	if ROOMS.size() != 31:
		faults.append("expected 31 rooms, got %d" % ROOMS.size())

	# 1. Room validity & Mt. Abora south caldera rim bounds (X in [-48, +48], Z in [-78, +56])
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
		if x0 < -48.0 or x1 > 48.0 or z0 < -78.0 or z1 > 56.0:
			faults.append("room outside Abora caldera-rim bounds: " + rid)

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
		if w < 1.80 or h < 2.50:
			faults.append("link too narrow/low: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)

	# 4. Full reachability from switchback_landing
	var seen := {"switchback_landing": true}
	var q: Array[String] = ["switchback_landing"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from switchback_landing: " + rid)

	# 5. Vertical basalt crest clearance between Prayer-Wheel Tunnel (-2.4 m) and Armillary Spire (+5.6 m)
	var gal: Dictionary = by_id.get("prayer_wheel_gallery", {})
	var deck: Dictionary = by_id.get("armillary_deck", {})
	var ridge_thick := float(deck.get("y", 5.6)) - (float(gal.get("y", -2.4)) + float(gal.get("h", 3.2)))
	if ridge_thick < 2.0:
		faults.append("insufficient basalt ridge thickness over prayer_wheel_gallery: %.2f m" % ridge_thick)

	# 6. Verify all 8 Prismarchy spoke-chortens lie cleanly inside ab_kora_court
	for ch: Dictionary in CHORTEN_SPECS:
		var cp: Vector3 = ch["pos"]
		if absf(cp.x) > 22.0 or cp.z < -15.0 or cp.z > 22.0:
			faults.append("chorten %s outside kora court bounds: %s" % [str(ch["id"]), str(cp)])

	return faults
