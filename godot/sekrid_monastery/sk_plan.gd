extends RefCounted
## SEKRIḌ CRIMSON MONASTERY & VICTORY SHRINE — ARCHITECTURAL PLAN AS DATA (2026-12-30).
## "The Priory of the Unclosing Eye" (Dayr-e Chashm-e Sekriḍ, godot/sekrid_crimson_monastery.tscn)
##
## Mounted onto Sekriḍ's gentle +4.0 m shore apron above Lower Lake Qiblai (-780.48 m datum,
## 25 km north of Kirstabal at the mouth of Sekriḍ Ḍrāi; 8 zones, 32 rooms, 44 face-aligned
## links across 6 vertical levels: -3.4 / 0.0 / +1.8 / +2.4 / +7.2 / +14.8 m).
##
## Sacred & Architectural Laws:
##   1. Unarmed Crimson Order Precinct: Askari garrison riders wait strictly OUTSIDE the precinct
##      threshold in Zone I (askari_dispatch_post); Crimson monks carry ZERO weapons.
##   2. Strict Lizardman Trophy Canon (Zone IV trophy_reliquary): ZERO iron/steel, ZERO cloth/banners,
##      ZERO drums — ONLY Shang-style cast bronze (ding tripods, ge-halberds, bianzhong chimes,
##      scale plates), carved basalt & dark green nephrite jade (bi-discs, serrated axes, war-steles),
##      crimson/black lacquered wood (shields & palanquin ribs), and bone/carapace pauldrons!
##   3. Exact Vertical Plumb Alignments (0.0000 m offset):
##      - Battlefield Oath-Stone (0.0, +2.4, -22.0) directly plumb over Resonant Chime Cistern (0.0, -3.4, -22.0)
##        across an exact 1.40 m solid basalt bedrock slab!
##      - Cracked Rare Deviser Brass Acoustic Horn (-21.5, +2.4, -22.0) directly plumb over the Secret
##        Deviser Light-Chute & Proof Vault (-21.5, -3.4, -22.0)!
##   4. Belfry 360-deg Sightline Clearance: +14.8 m Speculum Heliograph Deck clears all monastic
##      gables (gilt Dukhang crest <= +14.4 m) for unobstructed day-line flashing to Volcano Head House!

const ORDER: Array[String] = [
	"wadi_pilgrim_gate",
	"open_kora_court",
	"victory_dukhang",
	"trophy_reliquary",
	"scriptorium_monastery",
	"heliograph_belfry",
	"rift_bearing_vault",
	"wadi_memorial_crypt",
]

const OATH_STONE_XZ := Vector2(0.0, -22.0)
const LIGHT_CHUTE_XZ := Vector2(-21.5, -22.0)

const ZONES := {
	"wadi_pilgrim_gate": {
		"title": "Wadi Pilgrim Gate & Askari Dispatch Post",
		"sub": "Lower Lake Qiblai Approach · Unarmed Precinct Threshold · Sekriḍ Ḍrāi Chorten",
		"see": ["open_kora_court", "victory_dukhang", "heliograph_belfry", "scriptorium_monastery", "rift_bearing_vault"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.62, 0.56, 0.48),
		"fog_d": 0.0012,
	},
	"open_kora_court": {
		"title": "Sunlit Rayed-Eye Kora Court & Watch Cloisters",
		"sub": "16 m Eight-Spoked Mandala · Eyes-Open Clockwise Kora · Great Victory Prayer Wheel",
		"see": ["wadi_pilgrim_gate", "victory_dukhang", "trophy_reliquary", "scriptorium_monastery", "heliograph_belfry"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.64, 0.52, 0.44),
		"fog_d": 0.0013,
	},
	"victory_dukhang": {
		"title": "Victory Shrine & Crimson-Ochre Dukhang Hall",
		"sub": "Battlefield Oath-Stone · Four-Armed Flashing Eye Altar · Wall of the Fallen",
		"see": ["open_kora_court", "trophy_reliquary", "scriptorium_monastery", "wadi_memorial_crypt"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.14,
		"fog": Color(0.32, 0.15, 0.12),
		"fog_d": 0.0024,
	},
	"trophy_reliquary": {
		"title": "800 BP Victory Trophy Shrine & Acoustic Archive",
		"sub": "Shang-Bronze & Nephrite Lizardman Reliquary · Cracked Deviser Acoustic Horn",
		"see": ["open_kora_court", "victory_dukhang"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.08,
		"fog": Color(0.24, 0.18, 0.14),
		"fog_d": 0.0026,
	},
	"scriptorium_monastery": {
		"title": "Abbot's Tea Cloister, Workshop & Refectory",
		"sub": "Speculum Mirror-Polishing Bench · Butter-Tea Kitchen · Upper Pilgrim Dormitory",
		"see": ["open_kora_court", "victory_dukhang", "heliograph_belfry"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.22,
		"fog": Color(0.34, 0.26, 0.20),
		"fog_d": 0.0020,
	},
	"heliograph_belfry": {
		"title": "Speculum Heliograph Belfry & Watch Crown (+14.8 m)",
		"sub": "Live Day-Line Speculum Mirror Rigs · Volcano Head-House & Kirstabal Signal Deck",
		"see": ["wadi_pilgrim_gate", "open_kora_court", "victory_dukhang", "trophy_reliquary", "scriptorium_monastery"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.98,
		"fog": Color(0.64, 0.56, 0.48),
		"fog_d": 0.0011,
	},
	"rift_bearing_vault": {
		"title": "Chilled Sub-Shrine Rift-Watch Bearing Vault (-3.4 m)",
		"sub": "3D Rift Relief Table · Knotted Goldclaw Tally-Cords · Beacon Liaison Desk",
		"see": ["wadi_memorial_crypt", "wadi_pilgrim_gate"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.10, 0.12, 0.14),
		"fog_d": 0.0034,
	},
	"wadi_memorial_crypt": {
		"title": "Crypt of the Fallen & Resonant Chime Cistern (-3.4 m)",
		"sub": "Oath-Stone Plumb Cistern · Fallen Ossuary Wall · Deviser Light-Chute Proof Vault",
		"see": ["rift_bearing_vault", "victory_dukhang"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.12, 0.09, 0.10),
		"fog_d": 0.0036,
	},
}

## 32 non-overlapping architectural rooms across 8 zones & 6 vertical levels.
## Every entry: {id, zone, label, x0, x1, z0, z1, y, h}
const ROOMS: Array[Dictionary] = [
	# Zone I: wadi_pilgrim_gate (4 rooms, y = 0.0 m)
	{"id": "lake_quay_approach", "zone": "wadi_pilgrim_gate", "label": "Lower Lake Qiblai Pilgrims' Approach & Wadi Chorten",
		"x0": -24.0, "x1": 24.0, "z0": 32.0, "z1": 46.0, "y": 0.0, "h": 20.0},
	{"id": "askari_dispatch_post", "zone": "wadi_pilgrim_gate", "label": "Askari Garrison Dispatch Post (Outside Unarmed Precinct)",
		"x0": -28.0, "x1": -12.0, "z0": 18.0, "z1": 32.0, "y": 0.0, "h": 4.6},
	{"id": "wadi_pishtaq_stair", "zone": "wadi_pilgrim_gate", "label": "Crimson Pishtaq Gate & Unarmed Precinct Ascent Stair",
		"x0": -12.0, "x1": 12.0, "z0": 18.0, "z1": 32.0, "y": 0.0, "h": 20.0},
	{"id": "badgir_rest_hospice", "zone": "wadi_pilgrim_gate", "label": "Shaded Badgir Monsoon Rest Hospice & Crypt Postern",
		"x0": 12.0, "x1": 28.0, "z0": 18.0, "z1": 32.0, "y": 0.0, "h": 4.6},

	# Zone II: open_kora_court (6 rooms, y = +1.8 m)
	{"id": "kora_south_walk", "zone": "open_kora_court", "label": "South Shaded Watch-Cloister Walk",
		"x0": -18.0, "x1": 18.0, "z0": 12.0, "z1": 18.0, "y": 1.8, "h": 4.2},
	{"id": "kora_west_walk", "zone": "open_kora_court", "label": "West Shaded Watch-Cloister Walk",
		"x0": -18.0, "x1": -12.0, "z0": -16.0, "z1": 12.0, "y": 1.8, "h": 4.2},
	{"id": "kora_east_walk", "zone": "open_kora_court", "label": "East Shaded Watch-Cloister Walk",
		"x0": 12.0, "x1": 18.0, "z0": -16.0, "z1": 12.0, "y": 1.8, "h": 4.2},
	{"id": "rayed_eye_quadrangle", "zone": "open_kora_court", "label": "Sunlit 16 m Rayed-Eye Open-Kora Quadrangle",
		"x0": -12.0, "x1": 12.0, "z0": -12.0, "z1": 12.0, "y": 1.8, "h": 22.0},
	{"id": "great_wheel_pavilion", "zone": "open_kora_court", "label": "Great Eight-Spoked Victory Prayer-Wheel Pavilion",
		"x0": -12.0, "x1": -4.0, "z0": -16.0, "z1": -12.0, "y": 1.8, "h": 4.2},
	{"id": "oath_forecourt_porch", "zone": "open_kora_court", "label": "Vigil Lamp & Incense Forecourt Porch",
		"x0": 4.0, "x1": 12.0, "z0": -16.0, "z1": -12.0, "y": 1.8, "h": 4.2},

	# Zone III: victory_dukhang (4 rooms, y = +2.4 m; Dukhang ceiling +13.8 m under single gilt crest!)
	{"id": "oxblood_narthex", "zone": "victory_dukhang", "label": "Shadowed Oxblood Compression Narthex",
		"x0": -4.0, "x1": 4.0, "z0": -16.0, "z1": -12.0, "y": 2.4, "h": 3.1},
	{"id": "dukhang_assembly_hall", "zone": "victory_dukhang", "label": "Crimson-Ochre Victory Dukhang & Battlefield Oath-Stone",
		"x0": -14.0, "x1": 14.0, "z0": -32.0, "z1": -16.0, "y": 2.4, "h": 11.4},
	{"id": "flashing_eye_sanctuary", "zone": "victory_dukhang", "label": "Four-Armed Flashing Eye Statue Altar Apse",
		"x0": -8.0, "x1": 8.0, "z0": -38.0, "z1": -32.0, "y": 2.4, "h": 11.4},
	{"id": "dukhang_west_vestibule", "zone": "victory_dukhang", "label": "North-West Crypt & Reliquary Vestibule",
		"x0": -14.0, "x1": -8.0, "z0": -38.0, "z1": -32.0, "y": 2.4, "h": 4.6},

	# Zone IV: trophy_reliquary (4 rooms, y = +2.4 m — STRICT ZERO-IRON / ZERO-CLOTH / ZERO-DRUM!)
	{"id": "trophy_entry_gallery", "zone": "trophy_reliquary", "label": "800 BP Invasion Victory Gallery & Rishtowar Mourning Stele",
		"x0": -28.0, "x1": -18.0, "z0": -16.0, "z1": 6.0, "y": 2.4, "h": 4.6},
	{"id": "reliquary_deviser_alcove", "zone": "trophy_reliquary", "label": "Basalt & Nephrite Trophy Study Alcove",
		"x0": -36.0, "x1": -28.0, "z0": -16.0, "z1": 6.0, "y": 2.4, "h": 4.6},
	{"id": "shang_bronze_reliquary", "zone": "trophy_reliquary", "label": "Shang-Bronze Reliquary Hall & Cracked Deviser Acoustic Horn",
		"x0": -36.0, "x1": -14.0, "z0": -28.0, "z1": -16.0, "y": 2.4, "h": 5.4},
	{"id": "acoustic_resonance_archive", "zone": "trophy_reliquary", "label": "Locked Acoustic-Resonance Archive (800 BP Sonic Annals)",
		"x0": -36.0, "x1": -14.0, "z0": -38.0, "z1": -28.0, "y": 2.4, "h": 4.8},

	# Zone V: scriptorium_monastery (5 rooms, y = +2.4 m & +7.2 m; 0.50 m slab between 6.7 and 7.2!)
	{"id": "abbot_tea_cloister", "zone": "scriptorium_monastery", "label": "Abbot's Tea Cloister & Audience Verandah",
		"x0": 18.0, "x1": 32.0, "z0": -16.0, "z1": 6.0, "y": 2.4, "h": 4.3},
	{"id": "mirror_workshop", "zone": "scriptorium_monastery", "label": "Speculum Mirror-Polishing Workshop & Tally-Cord Scriptorium",
		"x0": 14.0, "x1": 32.0, "z0": -28.0, "z1": -16.0, "y": 2.4, "h": 4.3},
	{"id": "butter_tea_refectory", "zone": "scriptorium_monastery", "label": "Monastic Kitchen & Butter-Tea Refectory",
		"x0": 14.0, "x1": 32.0, "z0": -38.0, "z1": -28.0, "y": 2.4, "h": 4.3},
	{"id": "monastery_east_stair", "zone": "scriptorium_monastery", "label": "East Monastic Switchback Stairwell (+2.4 to +7.2 m)",
		"x0": 32.0, "x1": 38.0, "z0": -16.0, "z1": 4.0, "y": 2.4, "h": 9.0},
	{"id": "pilgrim_dormitory", "zone": "scriptorium_monastery", "label": "Upper Monks' Cells, Pilgrim Dormitory & Badgir Breeze Gallery",
		"x0": 18.0, "x1": 32.0, "z0": -28.0, "z1": 4.0, "y": 7.2, "h": 4.2},

	# Zone VI: heliograph_belfry (3 rooms, y = +7.2 m & +14.8 m; 0.50 m slab between 14.3 and 14.8!)
	{"id": "belfry_signal_landing", "zone": "heliograph_belfry", "label": "Watch-Keepers' Signal Log Landing (+7.2 m)",
		"x0": 18.0, "x1": 32.0, "z0": 4.0, "z1": 18.0, "y": 7.2, "h": 7.1},
	{"id": "belfry_ascent_stair", "zone": "heliograph_belfry", "label": "Belfry Tower Switchback Ascent Stair (+7.2 to +14.8 m)",
		"x0": 32.0, "x1": 38.0, "z0": 4.0, "z1": 18.0, "y": 7.2, "h": 12.4},
	{"id": "heliograph_deck", "zone": "heliograph_belfry", "label": "Open +14.8 m Speculum Heliograph Belfry Deck",
		"x0": 18.0, "x1": 32.0, "z0": 4.0, "z1": 18.0, "y": 14.8, "h": 5.0},

	# Zone VII: rift_bearing_vault (3 rooms, y = -3.4 m; +0.6 m dry freeboard above Lake Qiblai!)
	{"id": "rift_bearing_hall", "zone": "rift_bearing_vault", "label": "Chilled Sub-Shrine Rift-Watch Scout Bearing Vault",
		"x0": -14.0, "x1": 14.0, "z0": -10.0, "z1": 10.0, "y": -3.4, "h": 4.0},
	{"id": "beacon_liaison_alcove", "zone": "rift_bearing_vault", "label": "Beacon & Violet Storm Liaison Study",
		"x0": 14.0, "x1": 22.0, "z0": -6.0, "z1": 6.0, "y": -3.4, "h": 3.8},
	{"id": "crypt_east_ascent_stair", "zone": "rift_bearing_vault", "label": "Dry Wadi Escape Postern & East Crypt Ascent Stair",
		"x0": 18.0, "x1": 26.0, "z0": 6.0, "z1": 18.0, "y": -3.4, "h": 6.8},

	# Zone VIII: wadi_memorial_crypt (3 rooms, y = -3.4 m; exact 1.40 m bedrock slab under Dukhang!)
	{"id": "chime_cistern_crypt", "zone": "wadi_memorial_crypt", "label": "Crypt of the Fallen & Resonant Chime Cistern beneath Oath-Stone",
		"x0": -14.0, "x1": 14.0, "z0": -38.0, "z1": -10.0, "y": -3.4, "h": 4.4},
	{"id": "deviser_proof_vault", "zone": "wadi_memorial_crypt", "label": "Secret Deviser Acoustic-Plate Proof Vault & Light-Chute",
		"x0": -26.0, "x1": -14.0, "z0": -28.0, "z1": -16.0, "y": -3.4, "h": 4.4},
	{"id": "crypt_nw_descent_stair", "zone": "wadi_memorial_crypt", "label": "North-West Crypt Switchback Descent Stairwell (+2.4 to -3.4 m)",
		"x0": -14.0, "x1": -6.0, "z0": -46.0, "z1": -38.0, "y": -3.4, "h": 9.6},
]

## 44 face-aligned zero-dead-end links uniting all 32 rooms across 8 zones & 6 vertical levels!
const LINKS: Array[Dictionary] = [
	# Zone I: Lake Quay Approach, Askari Post, Crimson Pishtaq Stair & Badgir Hospice
	{"a": "lake_quay_approach", "b": "wadi_pishtaq_stair", "at": Vector3(0.0, 0.0, 32.0), "w": 10.0, "h": 6.0},
	{"a": "lake_quay_approach", "b": "askari_dispatch_post", "at": Vector3(-18.0, 0.0, 32.0), "w": 3.4, "h": 3.2},
	{"a": "lake_quay_approach", "b": "badgir_rest_hospice", "at": Vector3(18.0, 0.0, 32.0), "w": 3.4, "h": 3.2},
	{"a": "wadi_pishtaq_stair", "b": "askari_dispatch_post", "at": Vector3(-12.0, 0.0, 27.0), "w": 3.0, "h": 3.2},
	{"a": "wadi_pishtaq_stair", "b": "badgir_rest_hospice", "at": Vector3(12.0, 0.0, 27.0), "w": 3.0, "h": 3.2},
	{"a": "wadi_pishtaq_stair", "b": "kora_south_walk", "at": Vector3(0.0, 1.8, 18.0), "w": 4.4, "h": 3.2},

	# Zone II: Sunlit Rayed-Eye Open-Kora Quadrangle + Four Watch-Cloister Walks
	{"a": "kora_south_walk", "b": "kora_west_walk", "at": Vector3(-15.0, 1.8, 12.0), "w": 4.6, "h": 3.4},
	{"a": "kora_south_walk", "b": "kora_east_walk", "at": Vector3(15.0, 1.8, 12.0), "w": 4.6, "h": 3.4},
	{"a": "kora_south_walk", "b": "rayed_eye_quadrangle", "at": Vector3(0.0, 1.8, 12.0), "w": 6.0, "h": 3.4},
	{"a": "kora_west_walk", "b": "rayed_eye_quadrangle", "at": Vector3(-12.0, 1.8, 0.0), "w": 4.4, "h": 3.4},
	{"a": "kora_east_walk", "b": "rayed_eye_quadrangle", "at": Vector3(12.0, 1.8, 0.0), "w": 4.4, "h": 3.4},
	{"a": "kora_west_walk", "b": "great_wheel_pavilion", "at": Vector3(-12.0, 1.8, -14.0), "w": 3.0, "h": 3.2},
	{"a": "rayed_eye_quadrangle", "b": "great_wheel_pavilion", "at": Vector3(-8.0, 1.8, -12.0), "w": 4.4, "h": 3.2},
	{"a": "kora_east_walk", "b": "oath_forecourt_porch", "at": Vector3(12.0, 1.8, -14.0), "w": 3.0, "h": 3.2},
	{"a": "rayed_eye_quadrangle", "b": "oath_forecourt_porch", "at": Vector3(8.0, 1.8, -12.0), "w": 4.4, "h": 3.2},

	# Zone III: Oxblood Compression Narthex -> 11.4 m Victory Dukhang -> Flashing Eye Altar Apse
	{"a": "rayed_eye_quadrangle", "b": "oxblood_narthex", "at": Vector3(0.0, 2.1, -12.0), "w": 4.2, "h": 2.9},
	{"a": "great_wheel_pavilion", "b": "oxblood_narthex", "at": Vector3(-4.0, 2.1, -14.0), "w": 2.2, "h": 2.7},
	{"a": "oath_forecourt_porch", "b": "oxblood_narthex", "at": Vector3(4.0, 2.1, -14.0), "w": 2.2, "h": 2.7},
	{"a": "oxblood_narthex", "b": "dukhang_assembly_hall", "at": Vector3(0.0, 2.4, -16.0), "w": 4.0, "h": 2.9},
	{"a": "dukhang_assembly_hall", "b": "flashing_eye_sanctuary", "at": Vector3(0.0, 2.4, -32.0), "w": 12.0, "h": 9.6},
	{"a": "dukhang_assembly_hall", "b": "dukhang_west_vestibule", "at": Vector3(-11.0, 2.4, -32.0), "w": 2.6, "h": 3.2},
	{"a": "flashing_eye_sanctuary", "b": "dukhang_west_vestibule", "at": Vector3(-8.0, 2.4, -35.0), "w": 2.2, "h": 3.0},

	# Zone IV: Victory Trophy Reliquary & Locked Acoustic-Resonance Archive
	{"a": "kora_west_walk", "b": "trophy_entry_gallery", "at": Vector3(-18.0, 2.1, -2.0), "w": 3.2, "h": 3.2},
	{"a": "trophy_entry_gallery", "b": "reliquary_deviser_alcove", "at": Vector3(-28.0, 2.4, -5.0), "w": 4.0, "h": 3.4},
	{"a": "trophy_entry_gallery", "b": "shang_bronze_reliquary", "at": Vector3(-23.0, 2.4, -16.0), "w": 4.0, "h": 3.6},
	{"a": "reliquary_deviser_alcove", "b": "shang_bronze_reliquary", "at": Vector3(-32.0, 2.4, -16.0), "w": 2.8, "h": 3.4},
	{"a": "dukhang_assembly_hall", "b": "shang_bronze_reliquary", "at": Vector3(-14.0, 2.4, -22.0), "w": 3.2, "h": 3.6},
	{"a": "shang_bronze_reliquary", "b": "acoustic_resonance_archive", "at": Vector3(-24.0, 2.4, -28.0), "w": 3.0, "h": 3.2},
	{"a": "dukhang_west_vestibule", "b": "acoustic_resonance_archive", "at": Vector3(-14.0, 2.4, -35.0), "w": 2.0, "h": 2.8},

	# Zone V: Abbot's Tea Cloister, Mirror Workshop, Butter-Tea Refectory & Upper Dormitory
	{"a": "kora_east_walk", "b": "abbot_tea_cloister", "at": Vector3(18.0, 2.1, -2.0), "w": 3.2, "h": 3.2},
	{"a": "abbot_tea_cloister", "b": "mirror_workshop", "at": Vector3(24.0, 2.4, -16.0), "w": 3.4, "h": 3.2},
	{"a": "dukhang_assembly_hall", "b": "mirror_workshop", "at": Vector3(14.0, 2.4, -22.0), "w": 3.2, "h": 3.4},
	{"a": "mirror_workshop", "b": "butter_tea_refectory", "at": Vector3(24.0, 2.4, -28.0), "w": 3.2, "h": 3.2},
	{"a": "dukhang_assembly_hall", "b": "butter_tea_refectory", "at": Vector3(14.0, 2.4, -30.0), "w": 2.2, "h": 3.0},
	{"a": "abbot_tea_cloister", "b": "monastery_east_stair", "at": Vector3(32.0, 2.4, -6.0), "w": 2.4, "h": 3.0},
	{"a": "monastery_east_stair", "b": "pilgrim_dormitory", "at": Vector3(32.0, 7.2, -6.0), "w": 2.4, "h": 3.0},

	# Zone VI: Speculum Heliograph Belfry (+7.2 m Landing -> +14.8 m Open Signal Deck!)
	{"a": "pilgrim_dormitory", "b": "belfry_signal_landing", "at": Vector3(25.0, 7.2, 4.0), "w": 3.2, "h": 3.2},
	{"a": "belfry_signal_landing", "b": "belfry_ascent_stair", "at": Vector3(32.0, 7.2, 11.0), "w": 2.4, "h": 3.0},
	{"a": "belfry_ascent_stair", "b": "heliograph_deck", "at": Vector3(32.0, 14.8, 11.0), "w": 2.4, "h": 3.2},

	# Zone VII & VIII: Subterranean Loop (NW Crypt Descent -> Chime Cistern -> Deviser Vault / Bearing Hall -> East Ascent -> Badgir Hospice!)
	{"a": "dukhang_west_vestibule", "b": "crypt_nw_descent_stair", "at": Vector3(-11.0, 2.4, -38.0), "w": 2.4, "h": 3.0},
	{"a": "crypt_nw_descent_stair", "b": "chime_cistern_crypt", "at": Vector3(-8.0, -3.4, -38.0), "w": 2.4, "h": 3.0},
	{"a": "chime_cistern_crypt", "b": "deviser_proof_vault", "at": Vector3(-14.0, -3.4, -22.0), "w": 3.2, "h": 3.2},
	{"a": "chime_cistern_crypt", "b": "rift_bearing_hall", "at": Vector3(0.0, -3.4, -10.0), "w": 4.2, "h": 3.2},
	{"a": "rift_bearing_hall", "b": "beacon_liaison_alcove", "at": Vector3(14.0, -3.4, 0.0), "w": 3.0, "h": 3.0},
	{"a": "beacon_liaison_alcove", "b": "crypt_east_ascent_stair", "at": Vector3(20.0, -3.4, 6.0), "w": 2.4, "h": 3.0},
	{"a": "crypt_east_ascent_stair", "b": "badgir_rest_hospice", "at": Vector3(22.0, 0.0, 18.0), "w": 2.4, "h": 3.0},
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


## Structural, 3D overlap, Sekrid apron bounds, plumb alignment, reachability & link width audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity & Sekriḍ shore-apron footprint fit (94 x 98 m -> X[-47,+47], Z[-47,+51])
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
		if x0 < -47.0 or x1 > 47.0 or z0 < -47.0 or z1 > 51.0:
			faults.append("room outside Sekrid shore-apron bounds: " + rid)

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

	# 3. Link validation & adjacency graph (>= 1.80 m width, >= 2.60 m height)
	var adj := {}
	for rid: String in by_id:
		adj[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		if not by_id.has(a) or not by_id.has(b):
			faults.append("link references missing room: %s <-> %s" % [a, b])
			continue
		var w := float(lk["w"]); var h := float(lk["h"])
		if w < 1.80 or h < 2.60:
			faults.append("link too narrow/low: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)

	# 4. Full reachability from lake_quay_approach
	var seen := {"lake_quay_approach": true}
	var q: Array[String] = ["lake_quay_approach"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from lake_quay_approach: " + rid)

	# 5. Exact plumb containment of Oath-Stone over Chime Cistern & Acoustic Horn over Proof Vault!
	var dk: Dictionary = by_id.get("dukhang_assembly_hall", {})
	var cc: Dictionary = by_id.get("chime_cistern_crypt", {})
	if not (OATH_STONE_XZ.x > float(dk["x0"]) + 4.0 and OATH_STONE_XZ.x < float(dk["x1"]) - 4.0 and OATH_STONE_XZ.y > float(dk["z0"]) + 4.0 and OATH_STONE_XZ.y < float(dk["z1"]) - 4.0):
		faults.append("Oath-Stone lacks 4 m clearance inside dukhang_assembly_hall")
	if not (OATH_STONE_XZ.x > float(cc["x0"]) + 4.0 and OATH_STONE_XZ.x < float(cc["x1"]) - 4.0 and OATH_STONE_XZ.y > float(cc["z0"]) + 4.0 and OATH_STONE_XZ.y < float(cc["z1"]) - 4.0):
		faults.append("Resonant Chime Cistern lacks 4 m clearance inside chime_cistern_crypt")
	var sr: Dictionary = by_id.get("shang_bronze_reliquary", {})
	var pv: Dictionary = by_id.get("deviser_proof_vault", {})
	if not (LIGHT_CHUTE_XZ.x > float(sr["x0"]) + 2.0 and LIGHT_CHUTE_XZ.x < float(sr["x1"]) - 2.0 and LIGHT_CHUTE_XZ.y > float(sr["z0"]) + 2.0 and LIGHT_CHUTE_XZ.y < float(sr["z1"]) - 2.0):
		faults.append("Deviser Acoustic Horn light-chute outside shang_bronze_reliquary")
	if not (LIGHT_CHUTE_XZ.x > float(pv["x0"]) + 2.0 and LIGHT_CHUTE_XZ.x < float(pv["x1"]) - 2.0 and LIGHT_CHUTE_XZ.y > float(pv["z0"]) + 2.0 and LIGHT_CHUTE_XZ.y < float(pv["z1"]) - 2.0):
		faults.append("Deviser Proof Vault light-chute outside deviser_proof_vault")

	return faults
