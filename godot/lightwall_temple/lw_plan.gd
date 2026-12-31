extends RefCounted
## LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE & MEETING HALL — ARCHITECTURAL PLAN AS DATA (2026-12-30).
## "The Count-Wall Hall of the Train That Never Comes" (godot/lightwall_glazier_temple.tscn)
##
## Carved directly behind Band 1 of Lightwall's 4-Band Opal Fault Cliff (slaitwal0001,
## origin_sphere=[-217592.7, -50414.3], datum=-112.0 m; Band 1 anchor z=-287.0, y_rel=+26.2 m).
## 8 zones, 27 non-overlapping rooms, 38 links across 6 vertical levels:
##   -10.2 m (Stair Foot Bazaar & Fifth Treaty Stele)
##    -3.6 m (Unshored Dark Adit & Buried Signal Rail)
##    -1.8 m (Great Potch Vein Gallery & Dressed-Salvage Rail Adit)
##     0.0 m (Band 1 Click-Wheel Walk, Glaziers' Tea Hall, Count-Wall Temple, Moonglass Glassworks)
##    +0.4 m (Oidong History Monks' Register of the Veins & Pigment Mill)
##    +5.2 m (Temple Upper Visitor Balcony overlooking the Indigo-Ruled Count Wall)
##   +10.2 m (Band 2 Fault-Scarp Heliograph Lookout & Upper Click-Wheel Ridge)
##
## Architectural Laws:
##   - Half-Underground Synthesis: battered Potala lime-whitewash (beta ~ 0.07 rad), alecap-purple
##     parapets (#5a3a5e), stepped-lozenge cholet bands, trapezoid moonglass windows & cusped arches
##     outside; carved acoustic click-ribs & shimmering opal-vein bedrock inside.
##   - >= 1.60 m solid cliff rock overburden over every rock-cut gallery & Band 1 hall under Band 2.
##   - Dual 0.94x Glazier / 1.0x Xanadui clearance (>= 1.80 m W x 2.60 m H on all doorways/adits).
##   - Strict 5-Color Lamp Code (Red=home, Green=Line/way, Amber=work, Glow-Cap=deep, Hooded White=danger).

const ORDER: Array[String] = [
	"stair_foot_treaty",
	"wheel_walk_terrace",
	"glaziers_tea_hall",
	"count_wall_temple",
	"register_monks",
	"moonglass_glassworks",
	"potch_vein_gallery",
	"dark_adit_face",
]

const ZONES := {
	"stair_foot_treaty": {
		"title": "Stair Foot Bazaar & Fifth Treaty Threshold (-10.2 m)",
		"sub": "Sulṭānṭu Phiph, Mārālṭu Poch · Fifth Assay Balance · Cliff Switchback Ascent",
		"see": ["wheel_walk_terrace", "glaziers_tea_hall", "count_wall_temple"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.95,
		"fog": Color(0.56, 0.64, 0.72),
		"fog_d": 0.0011,
	},
	"wheel_walk_terrace": {
		"title": "Band 1 Click-Wheel Walk & Band 2 Fault-Scarp Lookout",
		"sub": "Eight-Spoked Gilt Click-Wheels · Upper Visitor Balcony · Eastern Heliograph Watch",
		"see": ["stair_foot_treaty", "glaziers_tea_hall", "count_wall_temple", "moonglass_glassworks", "register_monks"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.54, 0.62, 0.70),
		"fog_d": 0.0011,
	},
	"glaziers_tea_hall": {
		"title": "Glaziers' Tea Hall (Xanadu × Tungang Social Hearth)",
		"sub": "Red Home-Lamps · Steaming Brass Samovars · Glowing Moonglass Trapezoid Windows",
		"see": ["stair_foot_treaty", "wheel_walk_terrace", "count_wall_temple", "register_monks"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.06,
		"fog": Color(0.30, 0.14, 0.10),
		"fog_d": 0.0022,
	},
	"count_wall_temple": {
		"title": "Half-Underground Count-Wall Temple & Meeting Hall",
		"sub": "Indigo-Ruled Shadow-Vote Wall · 8 Wax Count-Lamps · Timetable of the Train That Never Comes",
		"see": ["wheel_walk_terrace", "glaziers_tea_hall", "register_monks", "moonglass_glassworks", "potch_vein_gallery"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.16,
		"fog": Color(0.22, 0.20, 0.26),
		"fog_d": 0.0022,
	},
	"register_monks": {
		"title": "Oidong Monks' Register of the Veins & Pigment Mill",
		"sub": "Order-Blue Enamel Vein Plaques · Edge-Runner Spoil Mill · Flawed Fire-Opal Slab",
		"see": ["glaziers_tea_hall", "count_wall_temple", "potch_vein_gallery"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.10,
		"fog": Color(0.16, 0.24, 0.36),
		"fog_d": 0.0024,
	},
	"moonglass_glassworks": {
		"title": "Moonglass Glassworks, Gloryhole Kiln & Opal Lapidary",
		"sub": "Amber Craft Lamps · Wet Moonglass Gangsaw · Gloryhole · Silvering Tilt-Mirror",
		"see": ["wheel_walk_terrace", "count_wall_temple", "potch_vein_gallery"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.05,
		"fog": Color(0.32, 0.18, 0.08),
		"fog_d": 0.0025,
	},
	"potch_vein_gallery": {
		"title": "Great Potch Vein Gallery & Dressed-Salvage Rail Adit (-1.8 m)",
		"sub": "Green Way-Lamps -> Bioluminescent Glow-Cap Lanterns · Acoustic Click-Ribbed Opal Seams",
		"see": ["count_wall_temple", "moonglass_glassworks", "dark_adit_face"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.08, 0.22, 0.18),
		"fog_d": 0.0034,
	},
	"dark_adit_face": {
		"title": "The Unshored Dark Adit & Steward's Silent Vigil (-3.6 m)",
		"sub": "Hooded White Danger Lantern · Virgin Rainbow Fire-Opal Pocket · Buried Signal Rail",
		"see": ["potch_vein_gallery"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.05, 0.06, 0.09),
		"fog_d": 0.0044,
	},
}

## 27 non-overlapping architectural rooms across 8 zones & 6 vertical levels.
## Every entry: {id, zone, label, x0, x1, z0, z1, y, h}
const ROOMS: Array[Dictionary] = [
	# Zone I: stair_foot_treaty (4 rooms, y = -10.2 m climbing to 0.0 m)
	{"id": "stair_foot_plaza", "zone": "stair_foot_treaty", "label": "Stair Foot Bazaar Plaza & Fifth Treaty Threshold",
		"x0": -28.0, "x1": 28.0, "z0": 20.0, "z1": 32.0, "y": -10.2, "h": 24.0},
	{"id": "bazaar_west_arcade", "zone": "stair_foot_treaty", "label": "West Cusped Bazaar Arcade (Opal & Goggle Stalls)",
		"x0": -28.0, "x1": -10.0, "z0": 12.0, "z1": 20.0, "y": -10.2, "h": 5.4},
	{"id": "bazaar_east_arcade", "zone": "stair_foot_treaty", "label": "East Cusped Bazaar Arcade (Moonglass & Tea Merchants)",
		"x0": 10.0, "x1": 28.0, "z0": 12.0, "z1": 20.0, "y": -10.2, "h": 5.4},
	{"id": "cliff_switchback_stair", "zone": "stair_foot_treaty", "label": "Band 0-to-Band 1 Cliff Switchback Stair (64 Risers)",
		"x0": -10.0, "x1": 10.0, "z0": 6.0, "z1": 20.0, "y": -10.2, "h": 22.0},

	# Zone II: wheel_walk_terrace (8 rooms: Band 1 ledges 0.0 m, Upper Visitor Balcony +5.2 m, Band 2 Lookout +10.2 m!)
	{"id": "band1_landing", "zone": "wheel_walk_terrace", "label": "Band 1 Civic Switchback Landing & Potala Fore-Terrace",
		"x0": -10.0, "x1": 10.0, "z0": 2.0, "z1": 6.0, "y": 0.0, "h": 11.0},
	{"id": "wheel_walk_west", "zone": "wheel_walk_terrace", "label": "Band 1 Eight-Spoked Gilt Click-Wheel Walk",
		"x0": -36.0, "x1": -10.0, "z0": 2.0, "z1": 8.0, "y": 0.0, "h": 9.6},
	{"id": "temple_ascent_stair", "zone": "wheel_walk_terrace", "label": "West Cliff Ascent Stairwell (Band 1 -> Balcony -> Band 2)",
		"x0": -16.0, "x1": -10.0, "z0": -7.0, "z1": 2.0, "y": 0.0, "h": 13.6},
	{"id": "upper_visitor_balcony", "zone": "wheel_walk_terrace", "label": "Count-Wall Temple Upper Visitor Gallery (+5.2 m)",
		"x0": -10.0, "x1": 10.0, "z0": -2.0, "z1": 2.0, "y": 5.2, "h": 5.6},
	{"id": "band2_west_terrace", "zone": "wheel_walk_terrace", "label": "Band 2 Sinter Lake Overlook & Upper Click-Wheel Ridge (+10.2 m)",
		"x0": -34.0, "x1": -16.0, "z0": -22.0, "z1": 2.0, "y": 10.2, "h": 10.0},
	{"id": "band2_cliff_walk", "zone": "wheel_walk_terrace", "label": "Band 2 Carved Opal-Cliff Brow Walk (+10.2 m)",
		"x0": -16.0, "x1": 10.0, "z0": -30.0, "z1": -22.0, "y": 10.2, "h": 10.0},
	{"id": "band2_heliograph_lookout", "zone": "wheel_walk_terrace", "label": "Band 2 Eastern Fault-Scarp Heliograph Lookout (+10.2 m)",
		"x0": 10.0, "x1": 28.0, "z0": -24.0, "z1": 4.0, "y": 10.2, "h": 10.0},
	{"id": "band2_east_stair", "zone": "wheel_walk_terrace", "label": "East Cliff Switchback Stairwell (Tea Hall -> Heliograph Lookout)",
		"x0": 28.0, "x1": 34.0, "z0": -8.0, "z1": 2.0, "y": 0.0, "h": 13.6},

	# Zone III: glaziers_tea_hall (2 rooms, y = 0.0 m, h = 6.2 m -> 4.0 m below Band 2!)
	{"id": "tea_hall_main", "zone": "glaziers_tea_hall", "label": "Glaziers' Samovar Tea Hall (Xanadu x Tungang Hearth)",
		"x0": 10.0, "x1": 28.0, "z0": -8.0, "z1": 4.0, "y": 0.0, "h": 6.2},
	{"id": "tea_terrace_porch", "zone": "glaziers_tea_hall", "label": "Cusped Cedar Tea Loggia & Jharokha Cliff Porch",
		"x0": 10.0, "x1": 28.0, "z0": 4.0, "z1": 8.0, "y": 0.0, "h": 6.2},

	# Zone IV: count_wall_temple (3 rooms, y = 0.0 m)
	{"id": "temple_entry_narthex", "zone": "count_wall_temple", "label": "Compressed Dressed-Salvage Entry Narthex",
		"x0": -10.0, "x1": 10.0, "z0": -2.0, "z1": 2.0, "y": 0.0, "h": 4.6},
	{"id": "count_wall_nave", "zone": "count_wall_temple", "label": "Half-Underground Count-Wall Temple & Timetable Sanctuary",
		"x0": -10.0, "x1": 10.0, "z0": -22.0, "z1": -2.0, "y": 0.0, "h": 10.8},
	{"id": "timetable_back_passage", "zone": "count_wall_temple", "label": "Rock-Cut Rear Passage Behind the Timetable Shrine",
		"x0": -10.0, "x1": 10.0, "z0": -26.0, "z1": -22.0, "y": 0.0, "h": 4.4},

	# Zone V: register_monks (2 rooms, y = +0.4 m, h = 5.8 m -> ceiling +6.2 m, 4.0 m below Band 2!)
	{"id": "register_archive_hall", "zone": "register_monks", "label": "Oidong History Monks' Register of the Veins",
		"x0": 10.0, "x1": 28.0, "z0": -18.0, "z1": -8.0, "y": 0.4, "h": 5.8},
	{"id": "pigment_mill_vault", "zone": "register_monks", "label": "Edge-Runner Opal-Spoil Pigment Mill Vault",
		"x0": 10.0, "x1": 28.0, "z0": -24.0, "z1": -18.0, "y": 0.4, "h": 5.8},

	# Zone VI: moonglass_glassworks (3 rooms, y = 0.0 m, h = 7.2 m -> 3.0 m rock overburden below Band 2!)
	{"id": "glassworks_vestibule", "zone": "moonglass_glassworks", "label": "Lapidary Lens Workshop & Opal-Goggle Vestibule",
		"x0": -34.0, "x1": -16.0, "z0": -7.0, "z1": 2.0, "y": 0.0, "h": 7.2},
	{"id": "glassworks_gloryhole_bay", "zone": "moonglass_glassworks", "label": "Gloryhole Kiln, Annealing Gallery & Wet Moonglass Gangsaw",
		"x0": -34.0, "x1": -10.0, "z0": -14.0, "z1": -7.0, "y": 0.0, "h": 7.2},
	{"id": "mirror_silvering_hall", "zone": "moonglass_glassworks", "label": "Silvered Seeing-Mirror Tilt Workshop",
		"x0": -34.0, "x1": -10.0, "z0": -22.0, "z1": -14.0, "y": 0.0, "h": 7.2},

	# Zone VII: potch_vein_gallery (3 rooms, y = -1.8 m -> ceiling +2.8/+4.0 m, >= 6.2 m rock overburden!)
	{"id": "adit_west_stair", "zone": "potch_vein_gallery", "label": "Green-Lamp West Rail Adit & Mirror-Beam Descent",
		"x0": -24.0, "x1": -14.0, "z0": -30.0, "z1": -22.0, "y": -1.8, "h": 5.8},
	{"id": "adit_east_stair", "zone": "potch_vein_gallery", "label": "East Timetable-to-Vein Rock-Cut Descent Stair",
		"x0": 2.0, "x1": 10.0, "z0": -30.0, "z1": -26.0, "y": -1.8, "h": 5.8},
	{"id": "vein_gallery_main", "zone": "potch_vein_gallery", "label": "Great Potch Vein Gallery (Glow-Cap & Acoustic Click-Ribs)",
		"x0": -24.0, "x1": 14.0, "z0": -40.0, "z1": -30.0, "y": -1.8, "h": 4.6},

	# Zone VIII: dark_adit_face (2 rooms, y = -3.6 m -> ceiling -0.2 m, >= 10.4 m rock overburden!)
	{"id": "dark_adit_stair", "zone": "dark_adit_face", "label": "Dark Adit Twin Descent & Steward's Vigil Pillar",
		"x0": -10.0, "x1": 2.0, "z0": -44.0, "z1": -40.0, "y": -3.6, "h": 5.4},
	{"id": "dark_adit_heading", "zone": "dark_adit_face", "label": "Unshored Dark Adit Heading & Buried Signal Rail",
		"x0": -14.0, "x1": 6.0, "z0": -48.0, "z1": -44.0, "y": -3.6, "h": 3.4},
]

## 38 face-aligned links uniting all 27 rooms across 8 zones & 6 vertical levels!
const LINKS: Array[Dictionary] = [
	# Zone I: Stair Foot Bazaar & Cliff Switchback Ascent (-10.2 -> 0.0 m)
	{"a": "stair_foot_plaza", "b": "bazaar_west_arcade", "at": Vector3(-19.0, -10.2, 20.0), "w": 6.0, "h": 3.6},
	{"a": "stair_foot_plaza", "b": "bazaar_east_arcade", "at": Vector3(19.0, -10.2, 20.0), "w": 6.0, "h": 3.6},
	{"a": "stair_foot_plaza", "b": "cliff_switchback_stair", "at": Vector3(0.0, -10.2, 20.0), "w": 8.0, "h": 4.8},
	{"a": "cliff_switchback_stair", "b": "band1_landing", "at": Vector3(-4.5, 0.0, 6.0), "w": 3.4, "h": 3.6},

	# Zone II: Band 1 Terraces, Upper Visitor Balcony (+5.2 m) & Band 2 Fault-Scarp Loop (+10.2 m)
	{"a": "band1_landing", "b": "wheel_walk_west", "at": Vector3(-10.0, 0.0, 4.0), "w": 3.4, "h": 4.2},
	{"a": "band1_landing", "b": "tea_terrace_porch", "at": Vector3(10.0, 0.0, 5.0), "w": 3.0, "h": 3.8},
	{"a": "band1_landing", "b": "tea_hall_main", "at": Vector3(10.0, 0.0, 3.0), "w": 2.4, "h": 3.0},
	{"a": "wheel_walk_west", "b": "temple_ascent_stair", "at": Vector3(-14.2, 0.0, 2.0), "w": 2.2, "h": 3.0},
	{"a": "wheel_walk_west", "b": "glassworks_vestibule", "at": Vector3(-24.0, 0.0, 2.0), "w": 3.2, "h": 3.4},
	{"a": "temple_ascent_stair", "b": "upper_visitor_balcony", "at": Vector3(-10.0, 5.2, 0.4), "w": 2.2, "h": 3.0},
	{"a": "temple_ascent_stair", "b": "band2_west_terrace", "at": Vector3(-16.0, 10.2, 0.4), "w": 2.2, "h": 3.2},
	{"a": "band2_west_terrace", "b": "band2_cliff_walk", "at": Vector3(-16.0, 10.2, -22.0), "w": 4.0, "h": 4.5},
	{"a": "band2_cliff_walk", "b": "band2_heliograph_lookout", "at": Vector3(10.0, 10.2, -23.0), "w": 3.6, "h": 4.5},
	{"a": "band2_heliograph_lookout", "b": "band2_east_stair", "at": Vector3(28.0, 10.2, 0.4), "w": 2.2, "h": 3.2},
	{"a": "band2_east_stair", "b": "tea_hall_main", "at": Vector3(28.0, 0.0, 0.4), "w": 2.2, "h": 3.0},

	# Zone III: Glaziers' Tea Hall
	{"a": "tea_terrace_porch", "b": "tea_hall_main", "at": Vector3(19.0, 0.0, 4.0), "w": 4.2, "h": 3.4},
	{"a": "tea_hall_main", "b": "count_wall_nave", "at": Vector3(10.0, 0.0, -4.5), "w": 3.0, "h": 3.4},
	{"a": "tea_hall_main", "b": "register_archive_hall", "at": Vector3(19.0, 0.4, -8.0), "w": 2.8, "h": 3.2},

	# Zone IV: Half-Underground Count-Wall Temple & Timetable Sanctuary
	{"a": "band1_landing", "b": "temple_entry_narthex", "at": Vector3(0.0, 0.0, 2.0), "w": 3.8, "h": 2.6},
	{"a": "temple_entry_narthex", "b": "count_wall_nave", "at": Vector3(0.0, 0.0, -2.0), "w": 4.8, "h": 3.6},
	{"a": "count_wall_nave", "b": "register_archive_hall", "at": Vector3(10.0, 0.4, -13.0), "w": 2.8, "h": 3.2},
	{"a": "count_wall_nave", "b": "mirror_silvering_hall", "at": Vector3(-10.0, 0.0, -19.5), "w": 2.8, "h": 3.2},
	{"a": "count_wall_nave", "b": "timetable_back_passage", "at": Vector3(-6.2, 0.0, -22.0), "w": 2.4, "h": 3.2},
	{"a": "count_wall_nave", "b": "timetable_back_passage", "at": Vector3(6.2, 0.0, -22.0), "w": 2.4, "h": 3.2},

	# Zone V: Oidong History Monks' Register & Pigment Mill
	{"a": "register_archive_hall", "b": "pigment_mill_vault", "at": Vector3(19.0, 0.4, -18.0), "w": 3.2, "h": 3.2},
	{"a": "pigment_mill_vault", "b": "timetable_back_passage", "at": Vector3(10.0, 0.2, -23.0), "w": 2.2, "h": 3.0},

	# Zone VI: Moonglass Glassworks & Optical Lapidary
	{"a": "glassworks_vestibule", "b": "glassworks_gloryhole_bay", "at": Vector3(-25.0, 0.0, -7.0), "w": 6.4, "h": 4.2},
	{"a": "glassworks_gloryhole_bay", "b": "mirror_silvering_hall", "at": Vector3(-22.0, 0.0, -14.0), "w": 6.4, "h": 4.2},

	# Zone VII: Great Potch Vein Gallery & Dressed-Salvage Rail Adit (-1.8 m)
	{"a": "mirror_silvering_hall", "b": "adit_west_stair", "at": Vector3(-19.0, 0.0, -22.0), "w": 3.4, "h": 3.2},
	{"a": "adit_west_stair", "b": "vein_gallery_main", "at": Vector3(-19.0, -1.8, -30.0), "w": 3.4, "h": 3.2},
	{"a": "timetable_back_passage", "b": "adit_east_stair", "at": Vector3(6.0, 0.0, -26.0), "w": 2.6, "h": 3.0},
	{"a": "adit_east_stair", "b": "vein_gallery_main", "at": Vector3(6.0, -1.8, -30.0), "w": 2.6, "h": 3.0},

	# Zone VIII: Unshored Dark Adit & Steward's Vigil (-3.6 m)
	{"a": "vein_gallery_main", "b": "dark_adit_stair", "at": Vector3(-7.0, -1.8, -40.0), "w": 2.4, "h": 2.8},
	{"a": "vein_gallery_main", "b": "dark_adit_stair", "at": Vector3(-1.0, -1.8, -40.0), "w": 2.4, "h": 2.8},
	{"a": "dark_adit_stair", "b": "dark_adit_heading", "at": Vector3(-7.0, -3.6, -44.0), "w": 2.4, "h": 2.8},
	{"a": "dark_adit_stair", "b": "dark_adit_heading", "at": Vector3(-1.0, -3.6, -44.0), "w": 2.4, "h": 2.8},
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


## Structural, 3D overlap, Band-1 cliff bounds, dual-scale clearance, rock overburden & reachability audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity & Lightwall Band 1 fault-cliff bounds
	for r: Dictionary in ROOMS:
		var rid := str(r["id"])
		if by_id.has(rid):
			faults.append("duplicate room id: " + rid)
		by_id[rid] = r
		if not ZONES.has(str(r["zone"])):
			faults.append("unknown zone for room: " + rid)
		var x0 := float(r["x0"]); var x1 := float(r["x1"])
		var z0 := float(r["z0"]); var z1 := float(r["z1"])
		var y0 := float(r["y"]); var h := float(r["h"])
		if x1 <= x0 + 0.5 or z1 <= z0 + 0.5 or h < 2.8:
			faults.append("degenerate room bounds: " + rid)
		if x0 < -54.0 or x1 > 54.0 or z0 < -48.0 or z1 > 32.0 or y0 < -10.3:
			faults.append("room outside Lightwall Band 1 cliff bounds: " + rid)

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

	# 3. Link validation & dual 0.94x/1.0x clearance check (>= 1.65 m W x 2.35 m H)
	var adj := {}
	for rid: String in by_id:
		adj[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		if not by_id.has(a) or not by_id.has(b):
			faults.append("link references missing room: %s <-> %s" % [a, b])
			continue
		var w := float(lk["w"]); var h := float(lk["h"])
		if w < 1.65 or h < 2.35:
			faults.append("link below 0.94x/1.0x dual clearance: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)

	# 4. Full reachability from stair_foot_plaza (-10.2 m) up to Band 2 (+10.2 m) & down to Dark Adit (-3.6 m)
	var seen := {"stair_foot_plaza": true}
	var q: Array[String] = ["stair_foot_plaza"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from stair_foot_plaza: " + rid)

	# 5. Rock overburden check (>= 1.60 m under Band 2 +10.2 m) & Balcony deck slab (>= 0.50 m)
	var over_pairs := [
		["band2_west_terrace", "glassworks_gloryhole_bay", 1.60],
		["band2_west_terrace", "mirror_silvering_hall", 1.60],
		["band2_heliograph_lookout", "tea_hall_main", 1.60],
		["band2_heliograph_lookout", "register_archive_hall", 1.60],
		["band2_heliograph_lookout", "pigment_mill_vault", 1.60],
		["band2_cliff_walk", "timetable_back_passage", 1.60],
		["upper_visitor_balcony", "temple_entry_narthex", 0.50],
	]
	for p: Array in over_pairs:
		var top_r: Dictionary = by_id[str(p[0])]
		var bot_r: Dictionary = by_id[str(p[1])]
		var gap := float(top_r["y"]) - (float(bot_r["y"]) + float(bot_r["h"]))
		if gap < float(p[2]) - 0.001:
			faults.append("insufficient rock/slab overburden %s over %s (%.2f m < %.2f m)" % [p[0], p[1], gap, float(p[2])])

	return faults
