extends RefCounted
## THE GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE — ARCHITECTURAL PLAN AS DATA (2026-12-30).
## "The Moated Slate Citadel of the Fifth, the Qud-Press & the Heir's Chahar-Bagh"
## (godot/gihon_forbidden_mint.tscn)
##
## Sized 1:1 to Gihon's SE Forbidden City plateau (fc_box_uv 300 x 300 m at y_rel = +52.0 m
## above Lake Qiblai datum -780.48 m; climate Af +31 C, 1.98 atm; inner walls X in [-48, +48],
## Z in [-36, +42] ringed by a 10.5 m wide -3.4 m deep slate moat out to X in [-60, +60], Z in [-56, +56]).
##
## 8 concentric zones, 29 rooms, 35 links across 6 vertical levels:
##   -4.2 m (Subterranean Bullion & Opal Vaults)
##   -3.4 m (Slate Moat Basin)
##    0.0 m (North Drawbridge, Crimson Pishtaq Gate, Muster Parade Court, South Convoy Gate)
##   +0.4 m (Public Assay Court, 5-Stage Royal Mint & Dynamo, Golden Tears HQ, Musketeer Barracks)
##   +2.4 m (Elevated Heir's Throne Audience Hall, Privy Council & Map Gallery, Chahar-Bagh Garden)
##   +4.4 m (Golden Tears Upper Courier Dovecote)
##   +7.6 m (Guarded Treasury Rampart Walk, Upper Map Gallery, Sovereign Sky-Bridge & Mint Overlook)

const ORDER: Array[String] = [
	"outer_gate_court",
	"assay_court",
	"royal_mint",
	"bullion_treasury",
	"heirs_throne_hall",
	"privy_map_gallery",
	"heirs_garden_pavilion",
	"rampart_tears_bastion",
]

const ZONES := {
	"outer_gate_court": {
		"title": "Crimson Pishtaq Gate & Askari Garrison Court",
		"sub": "North Slate-Moat Drawbridge · Bullion Convoy Parade · South Barbican",
		"see": ["assay_court", "royal_mint", "heirs_throne_hall", "privy_map_gallery", "rampart_tears_bastion"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.60, 0.64, 0.62),
		"fog_d": 0.0012,
	},
	"assay_court": {
		"title": "Public Mint Assay Court & Magistrate's Tribunal",
		"sub": "Coin-Exchange Cloister · Sultan's Fifth (20%) Scale · PL-07 Sentencing Bench",
		"see": ["outer_gate_court", "royal_mint", "bullion_treasury"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.24,
		"fog": Color(0.42, 0.34, 0.24),
		"fog_d": 0.0022,
	},
	"royal_mint": {
		"title": "Crucible Smeltery & 5-Stage Screw-Press Foundry",
		"sub": "Rolling Mill · Blank Cutter · Annealing Furnace · Blanching Vats · Qud Press · 8% Dynamo",
		"see": ["outer_gate_court", "assay_court", "bullion_treasury", "privy_map_gallery"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.10,
		"fog": Color(0.36, 0.20, 0.10),
		"fog_d": 0.0032,
	},
	"bullion_treasury": {
		"title": "Subterranean Bullion Vault & Opal Strongroom",
		"sub": "Triple-Lock Slate Vault (-4.2 m) · Strongwall Gold · Lightwall Opals · Imperial Pyx",
		"see": ["assay_court", "royal_mint", "rampart_tears_bastion"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.14, 0.12, 0.10),
		"fog_d": 0.0040,
	},
	"heirs_throne_hall": {
		"title": "Ceremonial Inner Screen & Heir's Throne Hall",
		"sub": "Carved Cedar Mashrabiya · Turquoise Bannai Dome · Sovereign Audience Diwan",
		"see": ["outer_gate_court", "privy_map_gallery", "heirs_garden_pavilion"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.22,
		"fog": Color(0.38, 0.26, 0.20),
		"fog_d": 0.0022,
	},
	"privy_map_gallery": {
		"title": "Heir's Privy Council, Map Gallery & Mint Sky-Bridge",
		"sub": "Dual-Desk Study · Sultanate Bullion Relief Map · +7.6 m Sovereign Mint Overlook",
		"see": ["outer_gate_court", "royal_mint", "heirs_throne_hall", "rampart_tears_bastion"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.26,
		"fog": Color(0.34, 0.28, 0.22),
		"fog_d": 0.0022,
	},
	"heirs_garden_pavilion": {
		"title": "Heir's Chahar-Bagh Water-Court & Envoys' Pavilion",
		"sub": "Four-Channel Marble Lotus Fountain · Shaded Palms · White Lily & Violet Storm Cloister",
		"see": ["heirs_throne_hall", "rampart_tears_bastion"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.92,
		"fog": Color(0.46, 0.62, 0.58),
		"fog_d": 0.0014,
	},
	"rampart_tears_bastion": {
		"title": "Treasury Rampart Walk, Musketeer Bastion & Golden Tears HQ",
		"sub": "Blind-Shuttered Cipher Chancellery · Courier Dovecote · road.sw-gh War-Map · +7.6 m Wall-Walk",
		"see": ["outer_gate_court", "bullion_treasury", "privy_map_gallery", "heirs_garden_pavilion"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.80,
		"fog": Color(0.30, 0.28, 0.26),
		"fog_d": 0.0018,
	},
}

## 29 strictly non-overlapping rooms in shared world-local metres.
## Each entry: {id, zone, label, x0, x1, z0, z1, y, h, convoy}
const ROOMS: Array[Dictionary] = [
	# Zone I: outer_gate_court (4 rooms, y = 0.0)
	{"id": "north_drawbridge", "zone": "outer_gate_court", "label": "North Slate-Moat Drawbridge & Crimson Pishtaq",
		"x0": -7.0, "x1": 7.0, "z0": -54.0, "z1": -36.0, "y": 0.0, "h": 14.0, "convoy": true},
	{"id": "parade_court", "zone": "outer_gate_court", "label": "Askari Garrison & Bullion Muster Court",
		"x0": -18.0, "x1": 12.0, "z0": -36.0, "z1": 18.0, "y": 0.0, "h": 7.1, "convoy": true},
	{"id": "east_terrace_approach", "zone": "outer_gate_court", "label": "Heir's Marble Terrace Approach & Grand Steps",
		"x0": 12.0, "x1": 18.0, "z0": -34.0, "z1": 18.0, "y": 0.0, "h": 7.1, "convoy": false},
	{"id": "south_convoy_gate", "zone": "outer_gate_court", "label": "South Strongwall Convoy Barbican",
		"x0": -7.0, "x1": 7.0, "z0": 18.0, "z1": 36.0, "y": 0.0, "h": 7.1, "convoy": true},

	# Zone II: assay_court (3 rooms, y = +0.4)
	{"id": "assay_cloister", "zone": "assay_court", "label": "Public Coin-Exchange Cloister",
		"x0": -24.0, "x1": -18.0, "z0": -34.0, "z1": -14.0, "y": 0.4, "h": 6.2, "convoy": false},
	{"id": "fifth_assay_hall", "zone": "assay_court", "label": "Sultan's Fifth Assessors' Hall & Pyx Court",
		"x0": -44.0, "x1": -24.0, "z0": -34.0, "z1": -20.0, "y": 0.4, "h": 7.8, "convoy": false},
	{"id": "magistrate_tribunal", "zone": "assay_court", "label": "Mint Magistrate's PL-07 Tribunal",
		"x0": -44.0, "x1": -24.0, "z0": -20.0, "z1": -14.0, "y": 0.4, "h": 6.2, "convoy": false},

	# Zone III: royal_mint (3 rooms, y = +0.4)
	{"id": "mint_vestibule", "zone": "royal_mint", "label": "Guarded Mint Arcade & Ingot Inspection Bay",
		"x0": -24.0, "x1": -18.0, "z0": -4.0, "z1": 14.0, "y": 0.4, "h": 6.2, "convoy": true},
	{"id": "smeltery_foundry", "zone": "royal_mint", "label": "5-Stage Crucible Smeltery & Screw-Press Foundry",
		"x0": -44.0, "x1": -24.0, "z0": -14.0, "z1": 14.0, "y": 0.4, "h": 9.4, "convoy": true},
	{"id": "oil_dynamo_bay", "zone": "royal_mint", "label": "8% Oil-Licence Dynamo & Power-Shaft Bay",
		"x0": -44.0, "x1": -24.0, "z0": 14.0, "z1": 24.0, "y": 0.4, "h": 6.2, "convoy": false},

	# Zone IV: bullion_treasury (4 rooms, y = -4.2)
	{"id": "vault_stairwell", "zone": "bullion_treasury", "label": "Triple-Lock Bullion Vault Stairwell",
		"x0": -24.0, "x1": -18.0, "z0": -14.0, "z1": -4.0, "y": -4.2, "h": 10.6, "convoy": false},
	{"id": "bullion_vault", "zone": "bullion_treasury", "label": "Subterranean Gold Bullion & Countermark Vault",
		"x0": -44.0, "x1": -24.0, "z0": -14.0, "z1": 10.0, "y": -4.2, "h": 3.6, "convoy": false},
	{"id": "opal_pyx_strongroom", "zone": "bullion_treasury", "label": "Lightwall Opal & Imperial Pyx Strongroom",
		"x0": -44.0, "x1": -24.0, "z0": 10.0, "z1": 24.0, "y": -4.2, "h": 3.6, "convoy": false},
	{"id": "tears_secret_stair", "zone": "bullion_treasury", "label": "Concealed Chancellery Inspection Stair",
		"x0": -24.0, "x1": -18.0, "z0": 14.0, "z1": 24.0, "y": -4.2, "h": 10.6, "convoy": false},

	# Zone V: heirs_throne_hall (2 rooms, y = +2.4)
	{"id": "ceremonial_screen_loggia", "zone": "heirs_throne_hall", "label": "Ceremonial Carved-Lattice Screen Loggia",
		"x0": 18.0, "x1": 24.0, "z0": -14.0, "z1": 14.0, "y": 2.4, "h": 4.7, "convoy": false},
	{"id": "throne_audience_hall", "zone": "heirs_throne_hall", "label": "Sultan's Heir's Sovereign Throne Audience Hall",
		"x0": 24.0, "x1": 44.0, "z0": -14.0, "z1": 14.0, "y": 2.4, "h": 11.2, "convoy": false},

	# Zone VI: privy_map_gallery (6 rooms, y = +2.4 & +7.6)
	{"id": "privy_council_study", "zone": "privy_map_gallery", "label": "Heir's Privy Council & Dual-Desk Study",
		"x0": 24.0, "x1": 44.0, "z0": -34.0, "z1": -14.0, "y": 2.4, "h": 4.7, "convoy": false},
	{"id": "palace_grand_stair", "zone": "privy_map_gallery", "label": "Imperial Marble Gallery Staircase",
		"x0": 18.0, "x1": 24.0, "z0": -34.0, "z1": -14.0, "y": 2.4, "h": 9.4, "convoy": false},
	{"id": "palace_sky_vestibule", "zone": "privy_map_gallery", "label": "Imperial Sky-Bridge Antechamber",
		"x0": 18.0, "x1": 24.0, "z0": -14.0, "z1": -4.0, "y": 7.6, "h": 3.8, "convoy": false},
	{"id": "upper_map_gallery", "zone": "privy_map_gallery", "label": "Upper Sultanate Map & Ledger Gallery",
		"x0": 24.0, "x1": 44.0, "z0": -34.0, "z1": -14.0, "y": 7.6, "h": 4.2, "convoy": false},
	{"id": "sovereign_sky_bridge", "zone": "privy_map_gallery", "label": "Sovereign Imperial Sky-Bridge",
		"x0": -18.0, "x1": 18.0, "z0": -10.0, "z1": -4.0, "y": 7.6, "h": 3.8, "convoy": false},
	{"id": "mint_overlook_loggia", "zone": "privy_map_gallery", "label": "Louvered Sovereign Mint Overlook",
		"x0": -24.0, "x1": -18.0, "z0": -10.0, "z1": -4.0, "y": 7.6, "h": 3.8, "convoy": false},

	# Zone VII: heirs_garden_pavilion (2 rooms, y = +2.4)
	{"id": "chahar_bagh_garden", "zone": "heirs_garden_pavilion", "label": "Heir's Chahar-Bagh Water-Court & Lotus Fountain",
		"x0": 18.0, "x1": 34.0, "z0": 14.0, "z1": 36.0, "y": 2.4, "h": 11.2, "convoy": false},
	{"id": "envoys_pavilion", "zone": "heirs_garden_pavilion", "label": "White Lily & Violet Storm Envoys' Tea Pavilion",
		"x0": 34.0, "x1": 44.0, "z0": 14.0, "z1": 36.0, "y": 2.4, "h": 7.2, "convoy": false},

	# Zone VIII: rampart_tears_bastion (8 rooms, y = +0.4, +4.4, +7.6)
	{"id": "golden_tears_cipher", "zone": "rampart_tears_bastion", "label": "Golden Tears HQ Blind-Shuttered Cipher Hall",
		"x0": -44.0, "x1": -26.0, "z0": 24.0, "z1": 36.0, "y": 0.4, "h": 3.5, "convoy": false},
	{"id": "tears_vestibule_stair", "zone": "rampart_tears_bastion", "label": "Chancellery Dovecote & Rampart Stair",
		"x0": -26.0, "x1": -18.0, "z0": 24.0, "z1": 36.0, "y": 0.4, "h": 11.0, "convoy": false},
	{"id": "courier_dovecote", "zone": "rampart_tears_bastion", "label": "Golden Tears Upper Courier Dovecote",
		"x0": -44.0, "x1": -26.0, "z0": 24.0, "z1": 36.0, "y": 4.4, "h": 3.0, "convoy": false},
	{"id": "musketeer_barracks_w", "zone": "rampart_tears_bastion", "label": "Northern Musketeers' Armory & Barracks",
		"x0": -18.0, "x1": -7.0, "z0": 18.0, "z1": 36.0, "y": 0.4, "h": 6.2, "convoy": false},
	{"id": "commandant_warroom", "zone": "rampart_tears_bastion", "label": "Commandant's Bastion & Goldclaw War-Map",
		"x0": 7.0, "x1": 18.0, "z0": 18.0, "z1": 36.0, "y": 0.4, "h": 6.2, "convoy": false},
	{"id": "east_rampart_walk", "zone": "rampart_tears_bastion", "label": "East Treasury Curtain Rampart Walk",
		"x0": 44.0, "x1": 48.0, "z0": -36.0, "z1": 36.0, "y": 7.6, "h": 3.8, "convoy": false},
	{"id": "south_rampart_walk", "zone": "rampart_tears_bastion", "label": "South Strongwall Bastion Rampart Walk",
		"x0": -48.0, "x1": 48.0, "z0": 36.0, "z1": 42.0, "y": 7.6, "h": 3.8, "convoy": false},
	{"id": "west_rampart_walk", "zone": "rampart_tears_bastion", "label": "West Mint Curtain Rampart Walk",
		"x0": -48.0, "x1": -44.0, "z0": -36.0, "z1": 36.0, "y": 7.6, "h": 3.8, "convoy": false},
]

## 41 face-aligned architectural links connecting all 32 rooms into one walkable fortress circuit!
const LINKS: Array[Dictionary] = [
	# Zone I spine
	{"a": "north_drawbridge", "b": "parade_court", "at": Vector3(0.0, 0.0, -36.0), "w": 4.4, "h": 5.2, "convoy": true},
	{"a": "parade_court", "b": "east_terrace_approach", "at": Vector3(12.0, 0.0, 0.0), "w": 12.0, "h": 6.5, "convoy": false},
	{"a": "parade_court", "b": "south_convoy_gate", "at": Vector3(0.0, 0.0, 18.0), "w": 4.2, "h": 4.6, "convoy": true},

	# Zone II Assay Court
	{"a": "parade_court", "b": "assay_cloister", "at": Vector3(-18.0, 0.4, -24.0), "w": 3.2, "h": 4.2, "convoy": false},
	{"a": "assay_cloister", "b": "fifth_assay_hall", "at": Vector3(-24.0, 0.4, -27.0), "w": 2.8, "h": 3.8, "convoy": false},
	{"a": "assay_cloister", "b": "magistrate_tribunal", "at": Vector3(-24.0, 0.4, -17.0), "w": 2.2, "h": 3.4, "convoy": false},
	{"a": "fifth_assay_hall", "b": "magistrate_tribunal", "at": Vector3(-34.0, 0.4, -20.0), "w": 2.6, "h": 3.6, "convoy": false},

	# Zone III Royal Mint
	{"a": "parade_court", "b": "mint_vestibule", "at": Vector3(-18.0, 0.4, 4.0), "w": 3.2, "h": 4.6, "convoy": true},
	{"a": "mint_vestibule", "b": "smeltery_foundry", "at": Vector3(-24.0, 0.4, 4.0), "w": 3.2, "h": 4.6, "convoy": true},
	{"a": "smeltery_foundry", "b": "oil_dynamo_bay", "at": Vector3(-34.0, 0.4, 14.0), "w": 2.6, "h": 3.4, "convoy": false},
	{"a": "magistrate_tribunal", "b": "smeltery_foundry", "at": Vector3(-34.0, 0.4, -14.0), "w": 2.2, "h": 3.2, "convoy": false},

	# Zone IV Subterranean Bullion Treasury & Stairs
	{"a": "assay_cloister", "b": "vault_stairwell", "at": Vector3(-19.4, 0.4, -14.0), "w": 2.0, "h": 2.8, "convoy": false},
	{"a": "mint_vestibule", "b": "vault_stairwell", "at": Vector3(-19.4, 0.4, -4.0), "w": 2.0, "h": 2.8, "convoy": false},
	{"a": "vault_stairwell", "b": "bullion_vault", "at": Vector3(-24.0, -4.2, -5.2), "w": 1.8, "h": 2.45, "convoy": false},
	{"a": "bullion_vault", "b": "opal_pyx_strongroom", "at": Vector3(-34.0, -4.2, 10.0), "w": 2.4, "h": 2.55, "convoy": false},
	{"a": "opal_pyx_strongroom", "b": "tears_secret_stair", "at": Vector3(-24.0, -4.2, 22.4), "w": 1.6, "h": 2.35, "convoy": false},
	{"a": "tears_secret_stair", "b": "tears_vestibule_stair", "at": Vector3(-21.0, 0.4, 24.0), "w": 1.6, "h": 2.45, "convoy": false},

	# Zone V Heir's Throne Audience Hall
	{"a": "east_terrace_approach", "b": "ceremonial_screen_loggia", "at": Vector3(18.0, 2.4, 0.0), "w": 4.2, "h": 4.2, "convoy": false},
	{"a": "ceremonial_screen_loggia", "b": "throne_audience_hall", "at": Vector3(24.0, 2.4, 0.0), "w": 3.4, "h": 4.2, "convoy": false},

	# Zone VI Privy Council, Map Gallery & Sovereign Sky-Bridge
	{"a": "ceremonial_screen_loggia", "b": "palace_grand_stair", "at": Vector3(21.0, 2.4, -14.0), "w": 2.4, "h": 3.6, "convoy": false},
	{"a": "throne_audience_hall", "b": "privy_council_study", "at": Vector3(34.0, 2.4, -14.0), "w": 2.4, "h": 3.4, "convoy": false},
	{"a": "palace_grand_stair", "b": "privy_council_study", "at": Vector3(24.0, 2.4, -24.0), "w": 2.2, "h": 3.2, "convoy": false},
	{"a": "palace_grand_stair", "b": "upper_map_gallery", "at": Vector3(24.0, 7.6, -24.0), "w": 2.2, "h": 3.0, "convoy": false},
	{"a": "palace_grand_stair", "b": "palace_sky_vestibule", "at": Vector3(21.0, 7.6, -14.0), "w": 2.6, "h": 3.2, "convoy": false},
	{"a": "palace_sky_vestibule", "b": "sovereign_sky_bridge", "at": Vector3(18.0, 7.6, -7.0), "w": 2.6, "h": 3.2, "convoy": false},
	{"a": "sovereign_sky_bridge", "b": "mint_overlook_loggia", "at": Vector3(-18.0, 7.6, -7.0), "w": 2.6, "h": 3.2, "convoy": false},

	# Zone VII Heir's Chahar-Bagh Garden & Envoys' Pavilion
	{"a": "ceremonial_screen_loggia", "b": "chahar_bagh_garden", "at": Vector3(21.0, 2.4, 14.0), "w": 3.0, "h": 4.2, "convoy": false},
	{"a": "throne_audience_hall", "b": "chahar_bagh_garden", "at": Vector3(29.0, 2.4, 14.0), "w": 3.2, "h": 4.2, "convoy": false},
	{"a": "chahar_bagh_garden", "b": "envoys_pavilion", "at": Vector3(34.0, 2.4, 25.0), "w": 4.6, "h": 4.4, "convoy": false},

	# Zone VIII Golden Tears HQ, Musketeer Bastion & Guarded Treasury Rampart Walk
	{"a": "parade_court", "b": "musketeer_barracks_w", "at": Vector3(-12.5, 0.4, 18.0), "w": 2.4, "h": 3.2, "convoy": false},
	{"a": "south_convoy_gate", "b": "musketeer_barracks_w", "at": Vector3(-7.0, 0.4, 27.0), "w": 2.0, "h": 2.8, "convoy": false},
	{"a": "musketeer_barracks_w", "b": "tears_vestibule_stair", "at": Vector3(-18.0, 0.4, 30.0), "w": 1.8, "h": 2.6, "convoy": false},
	{"a": "tears_vestibule_stair", "b": "golden_tears_cipher", "at": Vector3(-26.0, 0.4, 30.0), "w": 1.8, "h": 2.6, "convoy": false},
	{"a": "tears_vestibule_stair", "b": "courier_dovecote", "at": Vector3(-26.0, 4.4, 30.0), "w": 1.6, "h": 2.4, "convoy": false},
	{"a": "tears_vestibule_stair", "b": "south_rampart_walk", "at": Vector3(-22.0, 7.6, 36.0), "w": 2.0, "h": 2.8, "convoy": false},
	{"a": "parade_court", "b": "commandant_warroom", "at": Vector3(12.5, 0.4, 18.0), "w": 2.4, "h": 3.2, "convoy": false},
	{"a": "south_convoy_gate", "b": "commandant_warroom", "at": Vector3(7.0, 0.4, 27.0), "w": 2.0, "h": 2.8, "convoy": false},
	{"a": "commandant_warroom", "b": "chahar_bagh_garden", "at": Vector3(18.0, 2.4, 26.0), "w": 2.2, "h": 3.2, "convoy": false},
	{"a": "upper_map_gallery", "b": "east_rampart_walk", "at": Vector3(44.0, 7.6, -24.0), "w": 2.0, "h": 2.8, "convoy": false},
	{"a": "east_rampart_walk", "b": "south_rampart_walk", "at": Vector3(46.0, 7.6, 36.0), "w": 3.2, "h": 3.4, "convoy": false},
	{"a": "west_rampart_walk", "b": "south_rampart_walk", "at": Vector3(-46.0, 7.6, 36.0), "w": 3.2, "h": 3.4, "convoy": false},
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


## Structural, 3D volume overlap, Forbidden City plateau fit, convoy clearance & graph reachability audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity & Forbidden City inner plateau bounds (X in [-52, +52], Z in [-56, +46])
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
		if x1 <= x0 + 0.5 or z1 <= z0 + 0.5 or h < 2.8:
			faults.append("degenerate room bounds: " + rid)
		if x0 < -52.0 or x1 > 52.0 or z0 < -56.0 or z1 > 46.0:
			faults.append("room outside Forbidden City inner bounds: " + rid)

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

	# 3. Link validation & adjacency graphs (human & convoy)
	var adj := {}
	var adj_convoy := {}
	for rid: String in by_id:
		adj[rid] = []
		adj_convoy[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		if not by_id.has(a) or not by_id.has(b):
			faults.append("link references missing room: %s <-> %s" % [a, b])
			continue
		var w := float(lk["w"]); var h := float(lk["h"])
		if w < 1.35 or h < 2.25:
			faults.append("link too narrow/low: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)
		if bool(lk.get("convoy", false)):
			if w < 3.00 or h < 4.40:
				faults.append("convoy link below 4.4x3.0 clearance: %s <-> %s" % [a, b])
			(adj_convoy[a] as Array).append(b)
			(adj_convoy[b] as Array).append(a)

	# 4. Human reachability: all rooms reachable from north_drawbridge
	var seen := {"north_drawbridge": true}
	var q: Array[String] = ["north_drawbridge"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("room unreachable from north_drawbridge: " + rid)

	# 5. Bullion convoy reachability: north_drawbridge -> parade_court -> south_convoy_gate & smeltery_foundry
	var seen_c := {"north_drawbridge": true}
	var qc: Array[String] = ["north_drawbridge"]
	while not qc.is_empty():
		var cur: String = qc.pop_front()
		for nxt: String in adj_convoy[cur]:
			if not seen_c.has(nxt):
				seen_c[nxt] = true
				qc.append(nxt)
	for want_c: String in ["parade_court", "south_convoy_gate", "mint_vestibule", "smeltery_foundry"]:
		if not seen_c.has(want_c):
			faults.append("convoy route missing room: " + want_c)

	return faults
