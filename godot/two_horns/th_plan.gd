extends RefCounted
## BROTHERHOOD OF THE TWO HORNS — CAPITAL CHARTERED FONDACO & PASS-MASTER'S HOUSE (`godot/two_horns_hq.tscn`).
## "The Grand Fondaco of Tu Xorn-al-ab" (Erehwon City District D7).
##
## Open-World Fit in `XaErehwonCityMount`:
##   Parcel `X: -735..-667` (`68 m`), `Z: -48..+44` (`92 m`).
##   Anchor: Erehwon local `(-698.0, -520.0 + 10.5, -2.0)` (`local y = 0.0` = `+10.5 m` above Lake Erehwon).
##   Steps naturally down the hillside across 5 vertical levels:
##     `+3.6 m` South Split-Horn Gatehouse & Muster Cloister (off Fondaco Ave)
##     `0.0 m`  14.8 m Great Split-Tally Hall & 3.50 x 3.20 m Choke-Gauge Glyptodont Corral
##     `-4.0 m` Subterranean Basalt Dark-Tube Training Mockup & Cinder-Viper Apothecary
##     `+5.6 m` Guides' Sinter-Kang Dormitory & Shifting-Pass Cartography Balcony
##     `+10.2 / +14.8 m` Grand Pass-Master's Twins Sanctuary & Twin Badgir Signal Roof.

const ORDER: Array[String] = [
	"gate_court",
	"corral",
	"tally_hall",
	"undercroft",
	"apothecary",
	"guides_loft",
	"cartography",
	"sanctuary",
]

const TRIM_LOT_IDS := {
	"er:lm:1088": true,
	"er:h:211": true,
	"er:h:212": true,
	"er:h:213": true,
	"er:h:245": true,
	"er:h:677": true,
	"er:h:678": true,
	"er:h:679": true,
}

const ZONES := {
	"gate_court": {
		"title": "Split-Horn Gatehouse & Muster Cloister",
		"sub": "Fondaco Avenue Portal (+3.6 m) · Four-Tongue Notice Board · Ribbed Beast Ramp",
		"see": ["corral", "tally_hall", "guides_loft", "sanctuary"],
		"frame": Vector3.ZERO,
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.72, 0.68, 0.60),
		"fog_d": 0.0016,
	},
	"corral": {
		"title": "Glyptodont & Basalt-Mule Yard + Choke-Gauge Arch",
		"sub": "3.50 x 3.20 m Route A Iron Gauge · Two-Horns Tack Stalls · Alkali Hoof Bench",
		"see": ["gate_court", "tally_hall", "undercroft", "guides_loft"],
		"frame": Vector3.ZERO,
		"outside": true,
		"sky": 0.86,
		"fog": Color(0.68, 0.66, 0.58),
		"fog_d": 0.0018,
	},
	"tally_hall": {
		"title": "Great Split-Tally Hall & Bimetallic Clearinghouse",
		"sub": "14.8 m Twin-Badgir Hall · Qud <-> Talent Scales · 1,200 Unclaimed Winter Tallies",
		"see": ["gate_court", "corral", "cartography", "sanctuary"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.22,
		"fog": Color(0.24, 0.16, 0.14),
		"fog_d": 0.0030,
	},
	"undercroft": {
		"title": "Basalt Dark-Tube Training Mockup (-4.0 m)",
		"sub": "1:1 Route A Lava-Tube Choke · Sulfide-Lichen Glow · False-Tally Blister Trap",
		"see": ["corral", "apothecary"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.02,
		"fog": Color(0.08, 0.08, 0.06),
		"fog_d": 0.0046,
	},
	"apothecary": {
		"title": "Cinder-Viper Apothecary, Sinter-Boiler & Night-Postern",
		"sub": "Vipera fumarola Anti-Coagulant · Kang Flue Damper · Lakeside Cliff Postern",
		"see": ["undercroft"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.06,
		"fog": Color(0.14, 0.18, 0.20),
		"fog_d": 0.0040,
	},
	"guides_loft": {
		"title": "Guides' Sinter-Kang Dormitory & Smoked-Juniper Tea Loft",
		"sub": "Heated Travertine Kang Beds (+5.6 m) · Pass-Staves by Measure · Snow-Kettle",
		"see": ["gate_court", "corral", "cartography"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.16,
		"fog": Color(0.26, 0.18, 0.12),
		"fog_d": 0.0032,
	},
	"cartography": {
		"title": "Shifting-Pass Cartography Balcony (+5.6 m)",
		"sub": "Route A & Five Steaming Stones Slate Maps · Brass Tally-Chute to Great Hall",
		"see": ["tally_hall", "guides_loft", "sanctuary"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.24,
		"fog": Color(0.22, 0.18, 0.16),
		"fog_d": 0.0028,
	},
	"sanctuary": {
		"title": "Grand Pass-Master's Twins Sanctuary & Badgir Roof",
		"sub": "5 m Obsidian Al-Qaranan Model (+10.2 m) · Twin Badgir Brass Signal Horns (+14.8 m)",
		"see": ["cartography", "tally_hall", "gate_court"],
		"frame": Vector3.ZERO,
		"outside": true,
		"sky": 0.90,
		"fog": Color(0.68, 0.72, 0.76),
		"fog_d": 0.0014,
	},
}

const ROOMS: Array[Dictionary] = [
	{"id": "muster_cloister",  "zone": "gate_court",  "label": "Split-Horn Muster Cloister",
		"x0": -28.0, "x1": 28.0, "z0": 20.0, "z1": 41.0, "y": 3.6, "h": 11.0},
	{"id": "beast_corral",     "zone": "corral",      "label": "Glyptodont & Choke-Gauge Corral",
		"x0": -29.0, "x1": -10.0, "z0": -22.0, "z1": 20.0, "y": 0.0, "h": 5.2},
	{"id": "great_tally_hall", "zone": "tally_hall",  "label": "Great Split-Tally Hall",
		"x0": -10.0, "x1": 8.0, "z0": -22.0, "z1": 13.0, "y": 0.0, "h": 14.8},
	{"id": "clearing_booths",  "zone": "tally_hall",  "label": "Bimetallic Qud-Talent Clearing Booths",
		"x0": 8.0, "x1": 28.0, "z0": -22.0, "z1": 13.0, "y": 0.0, "h": 5.2},
	{"id": "lava_tube_mockup", "zone": "undercroft",  "label": "Subterranean Basalt Dark-Tube Mockup",
		"x0": -28.0, "x1": 4.0, "z0": -42.0, "z1": -22.0, "y": -4.0, "h": 3.4},
	{"id": "viper_apothecary", "zone": "apothecary",  "label": "Cinder-Viper Apothecary & Sinter-Boiler",
		"x0": 4.0, "x1": 28.0, "z0": -42.0, "z1": -22.0, "y": -4.0, "h": 3.6},
	{"id": "kang_dormitory",   "zone": "guides_loft", "label": "Guides' Sinter-Kang Loft & Tea Screen",
		"x0": -28.0, "x1": -10.0, "z0": -22.0, "z1": 18.0, "y": 5.6, "h": 4.0},
	{"id": "south_bridge",     "zone": "cartography", "label": "Mezzanine South Gallery Bridge",
		"x0": -10.0, "x1": 14.0, "z0": 13.0, "z1": 19.5, "y": 5.6, "h": 4.2},
	{"id": "map_balcony",      "zone": "cartography", "label": "Shifting-Pass Cartography Balcony",
		"x0": 14.0, "x1": 28.0, "z0": -22.0, "z1": 19.5, "y": 5.6, "h": 4.2},
	{"id": "twins_sanctuary",  "zone": "sanctuary",   "label": "Grand Pass-Master's Twins Sanctuary",
		"x0": 8.0, "x1": 28.0, "z0": -22.0, "z1": 8.0, "y": 10.2, "h": 4.2},
	{"id": "badgir_roof",      "zone": "sanctuary",   "label": "Twin Badgir Signal Horns Roof",
		"x0": 8.0, "x1": 28.0, "z0": -22.0, "z1": 8.0, "y": 14.8, "h": 6.0},
]

const LINKS: Array[Dictionary] = [
	{"a": "muster_cloister",  "b": "beast_corral",     "at": Vector3(-22.5, 1.8, 20.0), "w": 6.8, "h": 4.8},
	{"a": "beast_corral",     "b": "great_tally_hall", "at": Vector3(-10.0, 0.0, -4.0), "w": 4.2, "h": 4.4},
	{"a": "great_tally_hall", "b": "clearing_booths",  "at": Vector3(14.0, 0.0, -4.0),  "w": 6.0, "h": 4.4},
	{"a": "beast_corral",     "b": "lava_tube_mockup", "at": Vector3(-24.0, -2.0, -22.0),"w": 2.4, "h": 2.8},
	{"a": "lava_tube_mockup", "b": "viper_apothecary", "at": Vector3(4.0, -4.0, -32.0), "w": 2.2, "h": 2.6},
	{"a": "muster_cloister",  "b": "kang_dormitory",   "at": Vector3(-14.0, 4.6, 18.0), "w": 2.4, "h": 2.8},
	{"a": "kang_dormitory",   "b": "south_bridge",     "at": Vector3(-10.0, 5.6, 16.0), "w": 2.4, "h": 2.8},
	{"a": "south_bridge",     "b": "map_balcony",      "at": Vector3(14.0, 5.6, 16.0),  "w": 2.8, "h": 3.0},
	{"a": "map_balcony",      "b": "twins_sanctuary",  "at": Vector3(25.0, 8.0, 8.0),   "w": 2.2, "h": 2.8},
	{"a": "twins_sanctuary",  "b": "badgir_roof",      "at": Vector3(10.5, 12.5, -4.0), "w": 2.2, "h": 2.8},
]


static func trim_erehwon_laid(laid: Dictionary) -> Dictionary:
	if OS.get_cmdline_user_args().has("--no-two-horns-hq"):
		return laid
	var out := laid.duplicate()
	out["lots"] = (laid.get("lots", []) as Array).filter(func(q: Dictionary) -> bool:
		return not TRIM_LOT_IDS.has(str(q.get("id", ""))))
	return out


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
		if by_id.has(rid):
			faults.append("duplicate room: " + rid)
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
	for rid: String in by_id:
		adj[rid] = []
	for lk: Dictionary in LINKS:
		var a := str(lk["a"]); var b := str(lk["b"])
		(adj[a] as Array).append(b); (adj[b] as Array).append(a)
	var seen := {"muster_cloister": true}
	var q: Array[String] = ["muster_cloister"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true; q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("unreachable: " + rid)
	return faults
