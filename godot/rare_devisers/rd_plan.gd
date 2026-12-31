extends RefCounted
## HOUSE OF THE RARE DEVISERS — MAIN GUILDHOUSE & NINE-LAMP BORE-TO-STAIR PORTAL (`godot/rare_devisers_hq.tscn`).
## Sited on Theodiga's east canyon floor at `(176.0, 0.0, 340.0)` in `TheodigaTownFrame` (`XaTheodigaMount`),
## where `x = 130..212` is dry flat canyon floor (`y = 0.0 m`) and `x = 212 -> 264` (`local x = +36..+88 m`)
## punches straight into the east canyon cliff wall via the 6.5 m-radius Pre-Cataclysm Bore to Stair!

const ORDER: Array[String] = [
	"forecourt",
	"haulage_vault",
	"bore_portal",
	"assay_rotunda",
	"devising_floor",
	"outfitting_store",
	"hm04_gallery",
	"conclave_loggia",
]

const ZONES := {
	"forecourt": {
		"title": "Salvage-Spur Forecourt & Royal Licence Arch",
		"sub": "Portal Jurisdictional Line · Salvager Scrap Gantry · Royal Fifth Charter Stele",
		"see": ["haulage_vault", "outfitting_store", "conclave_loggia"],
		"frame": Vector3.ZERO,
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.68, 0.72, 0.74),
		"fog_d": 0.0016,
	},
	"haulage_vault": {
		"title": "Bore-Mouth Haulage, Sorting & Decontamination Vault",
		"sub": "Narrow-Gauge Rail Turntable · Godshearth Sulfur & Wax Bays · Bore Askari Post",
		"see": ["forecourt", "bore_portal", "assay_rotunda", "devising_floor"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.16,
		"fog": Color(0.22, 0.24, 0.26),
		"fog_d": 0.0030,
	},
	"bore_portal": {
		"title": "The Bore to Stair — Corrugated Licence Gate & Nine-Lamp Stretch",
		"sub": "6.5 m-Radius Pre-Cataclysm White-Alloy Liner (+36..+88 m) · 9 Cold Moonglass Lamps",
		"see": ["haulage_vault"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.02,
		"fog": Color(0.10, 0.18, 0.22),
		"fog_d": 0.0040,
	},
	"assay_rotunda": {
		"title": "Relic Assay & Royal Fifth (20%) Assessment Rotunda",
		"sub": "14.0 m Copper & Moonglass Dome · Sultan's Mint Scales · Diffraction Bench",
		"see": ["haulage_vault", "hm04_gallery"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.20,
		"fog": Color(0.18, 0.28, 0.30),
		"fog_d": 0.0028,
	},
	"devising_floor": {
		"title": "Clockwork, Moonglass & Salvage Devising Floor",
		"sub": "Overhead Bronze Line-Shafts · Optical Grinding Lathes · Ancient Relay Rack",
		"see": ["haulage_vault", "outfitting_store"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.14,
		"fog": Color(0.24, 0.20, 0.16),
		"fog_d": 0.0032,
	},
	"outfitting_store": {
		"title": "Godshearth Expedition Outfitting Hall & Guild Store",
		"sub": "Cold Moonglass Bad-Air Lamps · Caldera Cloaks · Scrap, Sulfur & Wax Bourse",
		"see": ["forecourt", "devising_floor"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.18,
		"fog": Color(0.26, 0.22, 0.16),
		"fog_d": 0.0028,
	},
	"hm04_gallery": {
		"title": "HM-04 Saffron History Monk Co-Cataloguing Gallery (+5.6 m)",
		"sub": "Pre-Cataclysm Serial-Plate Registry · Longsong Provenance Wax-Seal Press",
		"see": ["assay_rotunda", "conclave_loggia"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.18,
		"fog": Color(0.28, 0.22, 0.12),
		"fog_d": 0.0028,
	},
	"conclave_loggia": {
		"title": "Arch-Deviser's Licence Conclave & Great-Dam View Loggia",
		"sub": "Artificer Licence Conclave (+5.6 m) · Stair-Bore Relief · West Dam Loggia (+10.0 m)",
		"see": ["hm04_gallery", "forecourt"],
		"frame": Vector3.ZERO,
		"outside": true,
		"sky": 0.88,
		"fog": Color(0.68, 0.72, 0.76),
		"fog_d": 0.0014,
	},
}

const ROOMS: Array[Dictionary] = [
	{"id": "salvage_forecourt", "zone": "forecourt",        "label": "Salvage-Spur Forecourt",
		"x0": -36.0, "x1": -6.0, "z0": -14.0, "z1": 32.0, "y": 0.0, "h": 12.0},
	{"id": "sorting_vault",     "zone": "haulage_vault",    "label": "Bore-Mouth Haulage Vault",
		"x0": -6.0, "x1": 36.0, "z0": -14.0, "z1": 14.0, "y": 0.0, "h": 5.2},
	{"id": "nine_lamp_bore",    "zone": "bore_portal",      "label": "6.5 m Bore to Stair & Nine-Lamp Stretch",
		"x0": 36.0, "x1": 88.0, "z0": -8.0, "z1": 8.0, "y": 0.0, "h": 7.0},
	{"id": "fifth_rotunda",     "zone": "assay_rotunda",    "label": "Relic Assay & Royal Fifth Rotunda",
		"x0": -6.0, "x1": 18.0, "z0": 14.0, "z1": 42.0, "y": 0.4, "h": 14.0},
	{"id": "rotunda_east",      "zone": "assay_rotunda",    "label": "Assay East Vault Bay",
		"x0": 18.0, "x1": 32.0, "z0": 14.0, "z1": 42.0, "y": 0.4, "h": 4.8},
	{"id": "clockwork_floor",   "zone": "devising_floor",   "label": "Clockwork & Moonglass Devising Floor",
		"x0": -6.0, "x1": 32.0, "z0": -42.0, "z1": -14.0, "y": 0.4, "h": 4.8},
	{"id": "expedition_store",  "zone": "outfitting_store", "label": "Godshearth Expedition Outfitting Store",
		"x0": -34.0, "x1": -6.0, "z0": -42.0, "z1": -14.0, "y": 0.4, "h": 5.4},
	{"id": "hm04_archive",      "zone": "hm04_gallery",     "label": "HM-04 Saffron Co-Cataloguing Gallery",
		"x0": 18.0, "x1": 32.0, "z0": 14.0, "z1": 42.0, "y": 5.6, "h": 4.4},
	{"id": "vault_catwalk",     "zone": "conclave_loggia",  "label": "East Bore-Watch Mezzanine Bridge",
		"x0": 24.0, "x1": 32.0, "z0": -14.0, "z1": 14.0, "y": 5.6, "h": 4.2},
	{"id": "conclave_hall",     "zone": "conclave_loggia",  "label": "Arch-Deviser's Licence Conclave",
		"x0": -6.0, "x1": 32.0, "z0": -42.0, "z1": -14.0, "y": 5.6, "h": 4.0},
	{"id": "dam_loggia",        "zone": "conclave_loggia",  "label": "Great-Dam Panorama Loggia (+10.0 m)",
		"x0": -6.0, "x1": 18.0, "z0": -42.0, "z1": -14.0, "y": 10.0, "h": 5.0},
]

const LINKS: Array[Dictionary] = [
	{"a": "salvage_forecourt", "b": "sorting_vault",    "at": Vector3(-6.0, 0.0, 0.0),   "w": 4.8, "h": 4.4},
	{"a": "sorting_vault",     "b": "nine_lamp_bore",   "at": Vector3(36.0, 0.0, 0.0),   "w": 4.4, "h": 4.4},
	{"a": "sorting_vault",     "b": "fifth_rotunda",    "at": Vector3( 6.0, 0.2, 14.0),  "w": 3.2, "h": 3.4},
	{"a": "fifth_rotunda",     "b": "rotunda_east",     "at": Vector3(18.0, 0.4, 28.0),  "w": 4.0, "h": 3.8},
	{"a": "sorting_vault",     "b": "clockwork_floor",  "at": Vector3( 6.0, 0.2, -14.0), "w": 3.2, "h": 3.4},
	{"a": "salvage_forecourt", "b": "expedition_store", "at": Vector3(-20.0, 0.2, -14.0),"w": 3.0, "h": 3.2},
	{"a": "expedition_store",  "b": "clockwork_floor",  "at": Vector3(-6.0, 0.4, -28.0), "w": 2.6, "h": 3.0},
	{"a": "rotunda_east",      "b": "hm04_archive",     "at": Vector3(28.5, 3.0, 26.0),  "w": 2.2, "h": 2.8},
	{"a": "hm04_archive",      "b": "vault_catwalk",    "at": Vector3(28.0, 5.6, 14.0),  "w": 2.4, "h": 2.8},
	{"a": "vault_catwalk",     "b": "conclave_hall",    "at": Vector3(28.0, 5.6, -14.0), "w": 2.4, "h": 2.8},
	{"a": "conclave_hall",     "b": "dam_loggia",       "at": Vector3(12.0, 7.8, -28.0), "w": 2.2, "h": 2.8},
]


static func zone_frames() -> Dictionary:
	var out := {}
	for zid: String in ORDER:
		out[zid] = Transform3D(Basis.IDENTITY, ZONES[zid]["frame"] as Vector3)
	return out


static func all_rooms_runtime() -> Array:
	var out: Array = []
	for r: Dictionary in ROOMS:
		out.append({
			"id": r["id"], "zone": r["zone"], "label": r["label"],
			"box": AABB(
				Vector3(float(r["x0"]), float(r["y"]), float(r["z0"])),
				Vector3(float(r["x1"]) - float(r["x0"]), float(r["h"]), float(r["z1"]) - float(r["z0"]))
			),
		})
	return out


static func audit() -> Array[String]:
	var faults: Array[String] = []
	var by_id := {}
	for r: Dictionary in ROOMS:
		var rid := str(r["id"])
		if by_id.has(rid): faults.append("duplicate room: " + rid)
		by_id[rid] = r
	var eps := 0.05
	for i in ROOMS.size():
		var a: Dictionary = ROOMS[i]
		for j in range(i + 1, ROOMS.size()):
			var b: Dictionary = ROOMS[j]
			var ox := minf(float(a["x1"]), float(b["x1"])) - maxf(float(a["x0"]), float(b["x0"]))
			var oz := minf(float(a["z1"]), float(b["z1"])) - maxf(float(a["z0"]), float(b["z0"]))
			var oy := minf(float(a["y"]) + float(a["h"]), float(b["y"]) + float(b["h"])) - maxf(float(a["y"]), float(b["y"]))
			if ox > eps and oz > eps and oy > eps:
				faults.append("overlap %s <-> %s" % [a["id"], b["id"]])
	var adj := {}
	for rid: String in by_id: adj[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		(adj[a] as Array).append(b); (adj[b] as Array).append(a)
	var seen := {"salvage_forecourt": true}
	var q: Array[String] = ["salvage_forecourt"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt): seen[nxt] = true; q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid): faults.append("unreachable: " + rid)
	return faults
