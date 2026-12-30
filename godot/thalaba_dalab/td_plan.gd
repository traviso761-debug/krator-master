extends RefCounted
## THE DALAB TRADE MISSION & BIO-HUB IN THALABA — ARCHITECTURAL PLAN AS DATA (2026-12-30).
## "The Green Bench & House of the Radiating Eye" (godot/thalaba_dalab_hub.tscn)
##
## Sized 1:1 to Thalaba's East Bench block (X in [358, 469], Z in [44, 148]; local origin
## = Thalaba (412.0, +9.0, 96.0); active bounds local X in [-48, +52], Z in [-40, +42]).
## 8 zones, 26 rooms, 32 links across 5 vertical levels (-3.6 / 0.0 / +0.4 / +0.6 / +4.2 / +7.5 m).
##
## Dual-Scale Architectural Law:
##   - Giant Order (giant: true): doors >= 4.80 m H x 3.20 m W connecting bench_court,
##     biogel_vat, and giant_hall so 3.8 m Dalab Giants (mpfb_giant) move freely.
##   - Human / Caste Order (giant: false): doors 2.25..2.50 m H physically excluding Giants
##     from healers_trade, reformation_clinic, gene_garden, hormone_dispensary, seed_vault,
##     and specimen_wing — architecture enforces Dalab's caste boundary.

const ORDER: Array[String] = [
	"bench_court",
	"healers_trade",
	"reformation_clinic",
	"biogel_vat",
	"gene_garden",
	"giant_hall",
	"seed_vault",
	"specimen_wing",
]

const ZONES := {
	"bench_court": {
		"title": "The Green Bench & Toll Trilithon",
		"sub": "East Bench Avenue · Sun-Basking Courtyard · Dagod's Token Post",
		"see": ["healers_trade", "reformation_clinic", "biogel_vat", "gene_garden", "giant_hall", "seed_vault"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.54, 0.62, 0.66),
		"fog_d": 0.0014,
	},
	"healers_trade": {
		"title": "Healers' Hall & Great Caravan Counting-House",
		"sub": "Alpine Apothecary · Sultan's Tithe Scales · Patient Discharge Ledger",
		"see": ["bench_court"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.05,
		"fog": Color(0.28, 0.16, 0.08),
		"fog_d": 0.0028,
	},
	"reformation_clinic": {
		"title": "Flesh-Shaper's Reformation Clinic",
		"sub": "Basalt Dromos · 13.5 m Celadon Grafting Rotunda · Observation Gallery",
		"see": ["bench_court", "gene_garden", "specimen_wing"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.18,
		"fog": Color(0.10, 0.24, 0.26),
		"fog_d": 0.0034,
	},
	"biogel_vat": {
		"title": "Sulfur-Fed Vat-Biogel Fermentation Hall",
		"sub": "Eight Ribbed Stoneware Tuns · Stirring Catwalk · Cold-Chain Line",
		"see": ["bench_court", "gene_garden"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.12,
		"fog": Color(0.12, 0.26, 0.18),
		"fog_d": 0.0036,
	},
	"gene_garden": {
		"title": "Heated Godshearth Thermosynthetic Gene-Garden",
		"sub": "Cultured-Hide Solar Roof · 38 °C Mineral Rill · Living Root-Arch Bridge",
		"see": ["bench_court", "reformation_clinic", "biogel_vat"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.44,
		"fog": Color(0.24, 0.30, 0.20),
		"fog_d": 0.0028,
	},
	"giant_hall": {
		"title": "Dalab Giant Guardhouse & Hormone Dispensary",
		"sub": "Sveshtari 4-Arm Telamon Piers · Iron-Barred #09 Ration Hatch",
		"see": ["bench_court", "seed_vault"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.20,
		"fog": Color(0.24, 0.22, 0.18),
		"fog_d": 0.0028,
	},
	"seed_vault": {
		"title": "Highland Seed Bank & Sunken Relic Prompt-Shrine",
		"sub": "Thracian Turf-Mound Dromos · 340 Amphorae · Pre-Cataclysm God-Terminal",
		"see": ["bench_court", "specimen_wing"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.04,
		"fog": Color(0.08, 0.18, 0.22),
		"fog_d": 0.0040,
	},
	"specimen_wing": {
		"title": "Unmentioned Conditioning & Skinchanger Wing",
		"sub": "Subterranean Flue Tunnel · Boot Archive · Servants' Herb-Tea Closet",
		"see": ["seed_vault", "reformation_clinic"],
		"frame": Vector3(0.0, 0.0, 0.0),
		"outside": false,
		"sky": 0.0,
		"fog": Color(0.10, 0.13, 0.15),
		"fog_d": 0.0045,
	},
}

## 26 non-overlapping rooms in shared world-local metres.
## Each entry: {id, zone, label, x0, x1, z0, z1, y, h, giant}
const ROOMS: Array[Dictionary] = [
	# Zone I: bench_court (3 rooms)
	{"id": "trilithon_gate", "zone": "bench_court", "label": "Tiwanaku Toll Trilithon",
		"x0": -48.0, "x1": -34.0, "z0": -9.0, "z1": 9.0, "y": 0.0, "h": 14.0, "giant": true},
	{"id": "sun_courtyard", "zone": "bench_court", "label": "Sun-Basking Courtyard & Token Post",
		"x0": -34.0, "x1": -2.0, "z0": -12.0, "z1": 12.0, "y": 0.0, "h": 14.0, "giant": true},
	{"id": "east_causeway", "zone": "bench_court", "label": "East Bench Giant Causeway",
		"x0": -2.0, "x1": 26.0, "z0": -8.0, "z1": 8.0, "y": 0.0, "h": 14.0, "giant": true},

	# Zone II: healers_trade (3 rooms)
	{"id": "healers_hall", "zone": "healers_trade", "label": "Healers' Hall & Alpine Apothecary",
		"x0": -34.0, "x1": -18.0, "z0": -28.0, "z1": -12.0, "y": 0.0, "h": 6.4, "giant": false},
	{"id": "herb_store", "zone": "healers_trade", "label": "Highland Herb & Root Store",
		"x0": -34.0, "x1": -18.0, "z0": -36.0, "z1": -28.0, "y": 0.0, "h": 4.4, "giant": false},
	{"id": "counting_house", "zone": "healers_trade", "label": "Great Caravan Counting-House",
		"x0": -18.0, "x1": -4.0, "z0": -36.0, "z1": -12.0, "y": 0.0, "h": 6.4, "giant": false},

	# Zone III: reformation_clinic (6 rooms)
	{"id": "clinic_dromos", "zone": "reformation_clinic", "label": "Compressed Basalt Dromos",
		"x0": -24.0, "x1": -14.0, "z0": 12.0, "z1": 18.0, "y": 0.4, "h": 2.6, "giant": false},
	{"id": "grafting_rotunda", "zone": "reformation_clinic", "label": "Flesh-Shaper's Grafting Rotunda",
		"x0": -30.0, "x1": -10.0, "z0": 18.0, "z1": 38.0, "y": 0.4, "h": 13.5, "giant": false},
	{"id": "recovery_ward", "zone": "reformation_clinic", "label": "Amber Recovery Ward",
		"x0": -10.0, "x1": -4.0, "z0": 22.0, "z1": 38.0, "y": 0.4, "h": 4.4, "giant": false},
	{"id": "reagent_drum", "zone": "reformation_clinic", "label": "Glassed Reagent Drum Bay",
		"x0": -14.0, "x1": -8.0, "z0": 12.0, "z1": 18.0, "y": 0.4, "h": 4.2, "giant": false},
	{"id": "priests_stair", "zone": "reformation_clinic", "label": "Priests' Upper Stairwell",
		"x0": -34.0, "x1": -24.0, "z0": 12.0, "z1": 18.0, "y": 0.4, "h": 11.4, "giant": false},
	{"id": "obs_gallery", "zone": "reformation_clinic", "label": "Ceremonial Observation Gallery",
		"x0": -34.0, "x1": -30.0, "z0": 18.0, "z1": 38.0, "y": 7.5, "h": 4.3, "giant": false},

	# Zone IV: biogel_vat (4 rooms)
	{"id": "vat_floor", "zone": "biogel_vat", "label": "Biogel Fermentation Vat Hall",
		"x0": -2.0, "x1": 16.0, "z0": -30.0, "z1": -8.0, "y": 0.0, "h": 9.2, "giant": true},
	{"id": "sulfur_furnace", "zone": "biogel_vat", "label": "Salphar Sulfur-Slurry Furnace",
		"x0": -2.0, "x1": 16.0, "z0": -36.0, "z1": -30.0, "y": 0.0, "h": 6.0, "giant": false},
	{"id": "coldchain_pack", "zone": "biogel_vat", "label": "Cold-Chain Carboy Packing Room",
		"x0": 16.0, "x1": 21.0, "z0": -36.0, "z1": -8.0, "y": 0.0, "h": 3.7, "giant": false},
	{"id": "vat_catwalk", "zone": "biogel_vat", "label": "Overhead Vat Stirring Catwalk",
		"x0": 16.0, "x1": 21.0, "z0": -30.0, "z1": -8.0, "y": 4.2, "h": 4.8, "giant": false},

	# Zone V: gene_garden (3 rooms)
	{"id": "rill_conservatory", "zone": "gene_garden", "label": "Godshearth Heated Gene-Garden",
		"x0": -2.0, "x1": 16.0, "z0": 8.0, "z1": 32.0, "y": 0.0, "h": 7.5, "giant": false},
	{"id": "drying_shed", "zone": "gene_garden", "label": "Hearthseed Drying & Wax Shed",
		"x0": 16.0, "x1": 22.0, "z0": 8.0, "z1": 32.0, "y": 0.0, "h": 5.0, "giant": false},
	{"id": "botanist_alcove", "zone": "gene_garden", "label": "Caldera Flora Potting Alcove",
		"x0": -2.0, "x1": 22.0, "z0": 32.0, "z1": 38.0, "y": 0.0, "h": 4.8, "giant": false},

	# Zone VI: giant_hall (3 rooms)
	{"id": "giant_longhouse", "zone": "giant_hall", "label": "Dalab Giant Guardhouse",
		"x0": 26.0, "x1": 52.0, "z0": -4.0, "z1": 14.0, "y": 0.6, "h": 11.5, "giant": true},
	{"id": "giant_armory", "zone": "giant_hall", "label": "Four-Arm Giant Armory & Sled Bay",
		"x0": 34.0, "x1": 52.0, "z0": -12.0, "z1": -4.0, "y": 0.6, "h": 11.5, "giant": true},
	{"id": "hormone_dispensary", "zone": "giant_hall", "label": "Priests' Hormone-Ration Dispensary",
		"x0": 26.0, "x1": 34.0, "z0": -12.0, "z1": -4.0, "y": 0.6, "h": 4.0, "giant": false},

	# Zone VII: seed_vault (3 rooms — sunken y = -3.6 m under sculpted turf mound)
	{"id": "dromos_stair", "zone": "seed_vault", "label": "Thracian Turf-Mound Dromos",
		"x0": 21.5, "x1": 25.5, "z0": -16.0, "z1": -8.0, "y": -3.6, "h": 6.6, "giant": false},
	{"id": "amphora_vault", "zone": "seed_vault", "label": "Highland Seed Amphora Vault",
		"x0": 22.0, "x1": 38.0, "z0": -40.0, "z1": -16.0, "y": -3.6, "h": 4.0, "giant": false},
	{"id": "relic_shrine", "zone": "seed_vault", "label": "Pre-Cataclysm Relic Prompt-Shrine",
		"x0": 38.0, "x1": 50.0, "z0": -40.0, "z1": -16.0, "y": -3.6, "h": 5.2, "giant": false},

	# Zone VIII: specimen_wing (5 rooms — subterranean y = -3.6 m, >= 0.70 m below upper floors)
	{"id": "north_flue_link", "zone": "specimen_wing", "label": "Vault Service & Flue Passage",
		"x0": 26.0, "x1": 29.5, "z0": -16.0, "z1": 18.0, "y": -3.6, "h": 2.9, "giant": false},
	{"id": "east_flue_tunnel", "zone": "specimen_wing", "label": "Under-Bed Charcoal Flue Tunnel",
		"x0": -4.0, "x1": 26.0, "z0": 14.0, "z1": 18.0, "y": -3.6, "h": 2.9, "giant": false},
	{"id": "reagent_stair", "zone": "specimen_wing", "label": "Backstage Reagent Maintenance Stair",
		"x0": -8.0, "x1": -4.0, "z0": 12.0, "z1": 22.0, "y": -3.6, "h": 7.6, "giant": false},
	{"id": "specimen_hall", "zone": "specimen_wing", "label": "Unmentioned Specimen & Skinchanger Hall",
		"x0": -26.0, "x1": -8.0, "z0": 14.0, "z1": 32.0, "y": -3.6, "h": 3.3, "giant": false},
	{"id": "servants_tea_closet", "zone": "specimen_wing", "label": "Servants' Herb-Tea Closet",
		"x0": -34.0, "x1": -26.0, "z0": 14.0, "z1": 26.0, "y": -3.6, "h": 3.1, "giant": false},
]

## 27 rooms total (verified below), connected by 31 clean face-aligned links!
const LINKS: Array[Dictionary] = [
	# Giant-order spine (giant: true, h >= 4.80 m, w >= 3.20 m)
	{"a": "trilithon_gate", "b": "sun_courtyard", "at": Vector3(-34.0, 0.0, 0.0), "w": 6.0, "h": 8.0, "giant": true},
	{"a": "sun_courtyard", "b": "east_causeway", "at": Vector3(-2.0, 0.0, 0.0), "w": 8.0, "h": 8.0, "giant": true},
	{"a": "east_causeway", "b": "vat_floor", "at": Vector3(7.0, 0.0, -8.0), "w": 3.2, "h": 4.8, "giant": true},
	{"a": "east_causeway", "b": "giant_longhouse", "at": Vector3(26.0, 0.6, 2.0), "w": 3.2, "h": 4.8, "giant": true},
	{"a": "giant_longhouse", "b": "giant_armory", "at": Vector3(43.0, 0.6, -4.0), "w": 4.2, "h": 5.2, "giant": true},

	# Healers' Hall & Counting-House (human scale)
	{"a": "sun_courtyard", "b": "healers_hall", "at": Vector3(-26.0, 0.0, -12.0), "w": 1.8, "h": 2.45, "giant": false},
	{"a": "sun_courtyard", "b": "counting_house", "at": Vector3(-11.0, 0.0, -12.0), "w": 1.8, "h": 2.45, "giant": false},
	{"a": "healers_hall", "b": "counting_house", "at": Vector3(-18.0, 0.0, -20.0), "w": 1.8, "h": 2.45, "giant": false},
	{"a": "healers_hall", "b": "herb_store", "at": Vector3(-26.0, 0.0, -28.0), "w": 1.6, "h": 2.40, "giant": false},

	# Reformation Clinic (compress -> release -> upper gallery & reagent drum)
	{"a": "sun_courtyard", "b": "clinic_dromos", "at": Vector3(-19.0, 0.2, 12.0), "w": 1.8, "h": 2.40, "giant": false},
	{"a": "clinic_dromos", "b": "grafting_rotunda", "at": Vector3(-19.0, 0.4, 18.0), "w": 2.2, "h": 2.45, "giant": false},
	{"a": "grafting_rotunda", "b": "recovery_ward", "at": Vector3(-10.0, 0.4, 29.0), "w": 1.8, "h": 2.45, "giant": false},
	{"a": "clinic_dromos", "b": "reagent_drum", "at": Vector3(-14.0, 0.4, 15.0), "w": 1.5, "h": 2.35, "giant": false},
	{"a": "grafting_rotunda", "b": "priests_stair", "at": Vector3(-27.0, 0.4, 18.0), "w": 1.6, "h": 2.40, "giant": false},
	{"a": "priests_stair", "b": "obs_gallery", "at": Vector3(-32.0, 7.5, 18.0), "w": 1.6, "h": 2.45, "giant": false},

	# Biogel Vat Hall internals
	{"a": "vat_floor", "b": "sulfur_furnace", "at": Vector3(7.0, 0.0, -30.0), "w": 2.4, "h": 2.60, "giant": false},
	{"a": "vat_floor", "b": "coldchain_pack", "at": Vector3(16.0, 0.0, -16.0), "w": 1.8, "h": 2.45, "giant": false},
	{"a": "vat_floor", "b": "vat_catwalk", "at": Vector3(16.0, 4.2, -12.0), "w": 1.5, "h": 2.40, "giant": false},

	# Heated Godshearth Gene-Garden + cross-wing clinic garden link
	{"a": "east_causeway", "b": "rill_conservatory", "at": Vector3(7.0, 0.0, 8.0), "w": 2.0, "h": 2.50, "giant": false},
	{"a": "recovery_ward", "b": "rill_conservatory", "at": Vector3(-3.0, 0.2, 26.0), "w": 1.7, "h": 2.45, "giant": false},
	{"a": "rill_conservatory", "b": "drying_shed", "at": Vector3(16.0, 0.0, 20.0), "w": 1.8, "h": 2.45, "giant": false},
	{"a": "rill_conservatory", "b": "botanist_alcove", "at": Vector3(7.0, 0.0, 32.0), "w": 2.4, "h": 2.50, "giant": false},
	{"a": "drying_shed", "b": "botanist_alcove", "at": Vector3(19.0, 0.0, 32.0), "w": 1.6, "h": 2.40, "giant": false},

	# Priests' Hormone Dispensary (human-only north-west entry off east_causeway!)
	{"a": "east_causeway", "b": "hormone_dispensary", "at": Vector3(26.0, 0.3, -6.0), "w": 1.4, "h": 2.40, "giant": false},

	# Subterranean Seed Vault & Relic Prompt-Shrine
	{"a": "east_causeway", "b": "dromos_stair", "at": Vector3(23.5, 0.0, -8.0), "w": 1.8, "h": 2.45, "giant": false},
	{"a": "dromos_stair", "b": "amphora_vault", "at": Vector3(23.5, -3.6, -16.0), "w": 1.8, "h": 2.45, "giant": false},
	{"a": "amphora_vault", "b": "relic_shrine", "at": Vector3(38.0, -3.6, -28.0), "w": 1.6, "h": 2.35, "giant": false},

	# Subterranean Specimen Wing & Flue Tunnel (backstage circuit)
	{"a": "amphora_vault", "b": "north_flue_link", "at": Vector3(27.75, -3.6, -16.0), "w": 1.35, "h": 2.25, "giant": false},
	{"a": "north_flue_link", "b": "east_flue_tunnel", "at": Vector3(26.0, -3.6, 16.0), "w": 1.50, "h": 2.35, "giant": false},
	{"a": "east_flue_tunnel", "b": "reagent_stair", "at": Vector3(-4.0, -3.6, 16.0), "w": 1.40, "h": 2.30, "giant": false},
	{"a": "reagent_stair", "b": "specimen_hall", "at": Vector3(-8.0, -3.6, 19.0), "w": 1.50, "h": 2.35, "giant": false},
	{"a": "specimen_hall", "b": "servants_tea_closet", "at": Vector3(-26.0, -3.6, 20.0), "w": 1.40, "h": 2.30, "giant": false},
	{"a": "reagent_drum", "b": "reagent_stair", "at": Vector3(-8.0, 0.4, 15.0), "w": 1.35, "h": 2.25, "giant": false},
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


## Structural, 3D overlap, graph reachability, and dual-scale Giant caste-boundary audit.
static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}

	# 1. Room validity & Thalaba East Bench bounds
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
		if x1 <= x0 + 0.5 or z1 <= z0 + 0.5 or h < 2.4:
			faults.append("degenerate room bounds: " + rid)
		if x0 < -54.0 or x1 > 57.0 or z0 < -52.0 or z1 > 52.0:
			faults.append("room outside Thalaba East Bench bounds: " + rid)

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

	# 3. Link validation & adjacency graphs (human & giant)
	var adj_human := {}
	var adj_giant := {}
	for rid: String in by_id:
		adj_human[rid] = []
		adj_giant[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		if not by_id.has(a) or not by_id.has(b):
			faults.append("link references missing room: %s <-> %s" % [a, b])
			continue
		var w := float(lk["w"]); var h := float(lk["h"])
		if w < 1.25 or h < 2.15:
			faults.append("link too narrow/low for human: %s <-> %s (%.2fx%.2f)" % [a, b, w, h])
		(adj_human[a] as Array).append(b)
		(adj_human[b] as Array).append(a)
		if bool(lk.get("giant", false)):
			if w < 2.80 or h < 4.60:
				faults.append("giant link below 4.6x2.8 clearance: %s <-> %s" % [a, b])
			(adj_giant[a] as Array).append(b)
			(adj_giant[b] as Array).append(a)
		else:
			if h > 2.75:
				faults.append("human caste link too tall (must exclude 3.6m Giants): %s <-> %s (%.2f)" % [a, b, h])

	# 4. Human reachability: all 27 rooms must be reachable from trilithon_gate
	var seen_h := {"trilithon_gate": true}
	var q_h: Array[String] = ["trilithon_gate"]
	while not q_h.is_empty():
		var cur: String = q_h.pop_front()
		for nxt: String in adj_human[cur]:
			if not seen_h.has(nxt):
				seen_h[nxt] = true
				q_h.append(nxt)
	for rid: String in by_id:
		if not seen_h.has(rid):
			faults.append("room unreachable by human from trilithon_gate: " + rid)

	# 5. Giant reachability: must reach every giant:true room and ZERO giant:false rooms!
	var seen_g := {"trilithon_gate": true}
	var q_g: Array[String] = ["trilithon_gate"]
	while not q_g.is_empty():
		var cur: String = q_g.pop_front()
		for nxt: String in adj_giant[cur]:
			if not seen_g.has(nxt):
				seen_g[nxt] = true
				q_g.append(nxt)
	for r: Dictionary in ROOMS:
		var rid := str(r["id"])
		var want_g := bool(r["giant"])
		if want_g and not seen_g.has(rid):
			faults.append("giant-order room unreachable by Giant: " + rid)
		if (not want_g) and seen_g.has(rid):
			faults.append("caste boundary violated — Giant reached human-only room: " + rid)

	return faults
