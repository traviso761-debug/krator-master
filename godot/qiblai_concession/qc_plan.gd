extends RefCounted
## GEOMANCER OIL CONCESSION (`LC-06`) & YUNI TRADE MISSION NEAR QIBLAI — PLAN AS DATA (2026-12-30).
## "The Black Bench & The Yellow Cloister" (`godot/qiblai_concession.tscn` + Open-World West Bench Mount).
##
## Open-World Anchor in `XaQiblaiMount`:
##   Qiblai local `(-1010.0, datum_m + 18.2, -55.0)` (`datum_m = -780.48 m`).
##   Walkable core bounds: `local x in [-88, +88]` (Qiblai `[-1098, -922]`), `local z in [-106, +104]` (Qiblai `[-161, +49]`).
##   8 Zones, 16 non-overlapping rooms across 6 vertical levels (`-3.8 / -2.4 / 0.0 / +0.4 / +4.0 / +8.0 / +18.0 m`).

const ORDER: Array[String] = [
	"threshold",
	"pipeline_lane",
	"refinery",
	"chapterhouse",
	"deep_rig",
	"yuni_cloister",
	"yuni_school_bath",
	"bell_tower",
]

const ZONES := {
	"threshold": {
		"title": "Prismarchy Tithe Gate-Temple & Council Generator",
		"sub": "10% Prismarchy / 20% Sultan Flowmeter · Avenue Dynamo · Tank-Wagon Apron",
		"see": ["pipeline_lane", "refinery", "yuni_cloister", "bell_tower"],
		"frame": Vector3.ZERO,
		"outside": true,
		"sky": 0.94,
		"fog": Color(0.76, 0.66, 0.48),
		"fog_d": 0.0016,
	},
	"pipeline_lane": {
		"title": "The Boundary Road & Nodding Pumpjack Line",
		"sub": "LC-06 Lease Obelisk · 9-SPM Walking-Beam Rig · Charter Fuel Kiosk",
		"see": ["threshold", "refinery", "chapterhouse", "yuni_cloister", "yuni_school_bath", "bell_tower"],
		"frame": Vector3.ZERO,
		"outside": true,
		"sky": 0.96,
		"fog": Color(0.74, 0.64, 0.50),
		"fog_d": 0.0018,
	},
	"refinery": {
		"title": "Fireclay Cracking Still-House & Billy-Tea Canteen",
		"sub": "14.5 m Four-Cut Fractional Retort Cathedral · Drillers' Tin-Cup Canteen",
		"see": ["pipeline_lane", "chapterhouse", "deep_rig"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.14,
		"fog": Color(0.32, 0.16, 0.08),
		"fog_d": 0.0034,
	},
	"chapterhouse": {
		"title": "Geomancer Ley-Line Chapterhouse & Starfish Vault",
		"sub": "16.0 m Basalt Oculus Drum · Sub-Salt Strata Table · Borehole #47 Specimen Box",
		"see": ["pipeline_lane", "refinery", "deep_rig"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.12,
		"fog": Color(0.14, 0.14, 0.16),
		"fog_d": 0.0036,
	},
	"deep_rig": {
		"title": "Sub-Surface Blowout Cellar & Core-Shed (#1..#47)",
		"sub": "-3.8 m Pressurized Rotary Kelly Vault · BOP Handwheel · Living-Grout Cores",
		"see": ["chapterhouse", "refinery"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.02,
		"fog": Color(0.10, 0.14, 0.12),
		"fog_d": 0.0044,
	},
	"yuni_cloister": {
		"title": "Yuni Parabolic Cloister & A'yan Trade Bourse",
		"sub": "-2.4 m Sunken Trencadis Courtyard · Qanat Basin · The Third Chair · Syndic Bourse",
		"see": ["pipeline_lane", "yuni_school_bath", "bell_tower"],
		"frame": Vector3.ZERO,
		"outside": true,
		"sky": 0.88,
		"fog": Color(0.62, 0.72, 0.70),
		"fog_d": 0.0016,
	},
	"yuni_school_bath": {
		"title": "Convocation Gate-Capital School & Tadelakt Bathhouse",
		"sub": "27-Letter UNIV. Stencil Classroom · Oil-Free Copper Dynamo · Neutral Burn Infirmary",
		"see": ["yuni_cloister", "pipeline_lane"],
		"frame": Vector3.ZERO,
		"outside": false,
		"sky": 0.18,
		"fog": Color(0.20, 0.32, 0.34),
		"fog_d": 0.0030,
	},
	"bell_tower": {
		"title": "22 m Sankore-Gaudi Spiral Bell & Heliograph Tower",
		"sub": "Legate's Vault-Dimming Telemetry Study (+8.0 m) · Lower-Lake Belfry (+18.0 m)",
		"see": ["yuni_cloister", "pipeline_lane", "threshold"],
		"frame": Vector3.ZERO,
		"outside": true,
		"sky": 0.92,
		"fog": Color(0.74, 0.68, 0.52),
		"fog_d": 0.0014,
	},
}

const ROOMS: Array[Dictionary] = [
	# Zone I: threshold (+4.0 m)
	{"id": "tithe_apron", "zone": "threshold", "label": "West Gate Tank-Wagon Apron",
		"x0": 36.0, "x1": 54.0, "z0": -24.0, "z1": 28.0, "y": 4.0, "h": 14.0},
	{"id": "tithe_gate_temple", "zone": "threshold", "label": "Prismarchy Saffron Tithe Gate-Temple",
		"x0": 54.0, "x1": 84.0, "z0": -24.0, "z1": -2.0, "y": 4.0, "h": 6.8},
	{"id": "council_generator", "zone": "threshold", "label": "Council Generator Switchgear Hall",
		"x0": 54.0, "x1": 84.0, "z0": 6.0, "z1": 28.0, "y": 4.0, "h": 11.0},

	# Zone II: pipeline_lane (0.0 m)
	{"id": "boundary_road", "zone": "pipeline_lane", "label": "Boundary Road & Fuel Kiosk",
		"x0": -84.0, "x1": 36.0, "z0": -14.0, "z1": 14.0, "y": 0.0, "h": 14.0},

	# Zone III: refinery (0.0 m & +4.4 m catwalk)
	{"id": "retort_hall", "zone": "refinery", "label": "Fireclay Cracking Still-House",
		"x0": -18.0, "x1": 22.0, "z0": 14.0, "z1": 68.0, "y": 0.0, "h": 14.5},
	{"id": "drillers_canteen", "zone": "refinery", "label": "Drillers' Tin-Cup Billy-Tea Canteen",
		"x0": 22.0, "x1": 34.0, "z0": 14.0, "z1": 44.0, "y": 0.0, "h": 4.2},
	{"id": "refinery_catwalk", "zone": "refinery", "label": "Fractional Condenser Catwalk",
		"x0": 22.0, "x1": 34.0, "z0": 44.0, "z1": 68.0, "y": 4.4, "h": 5.2},

	# Zone IV: chapterhouse (+0.4 m)
	{"id": "chapter_airlock", "zone": "chapterhouse", "label": "Compressed Basalt Airlock",
		"x0": -56.0, "x1": -44.0, "z0": 14.0, "z1": 22.0, "y": 0.4, "h": 2.8},
	{"id": "oculus_drum", "zone": "chapterhouse", "label": "Geomancer Ley-Line Oculus Drum",
		"x0": -76.0, "x1": -24.0, "z0": 22.0, "z1": 68.0, "y": 0.4, "h": 16.0},

	# Zone V: deep_rig (-3.8 m)
	{"id": "blowout_cellar", "zone": "deep_rig", "label": "Sub-Surface Blowout Cellar & Core-Shed",
		"x0": -76.0, "x1": -24.0, "z0": 68.0, "z1": 100.0, "y": -3.8, "h": 3.6},

	# Zone VI: yuni_cloister (-2.4 m)
	{"id": "trencadis_court", "zone": "yuni_cloister", "label": "Sunken Parabolic Trencadis Courtyard",
		"x0": -34.0, "x1": 14.0, "z0": -74.0, "z1": -14.0, "y": -2.4, "h": 12.0},
	{"id": "ayan_bourse", "zone": "yuni_cloister", "label": "Yuni A'yan Syndic Bourse & Third Chair Hall",
		"x0": 14.0, "x1": 34.0, "z0": -74.0, "z1": -14.0, "y": -2.4, "h": 9.0},

	# Zone VII: yuni_school_bath (-2.4 m)
	{"id": "convocation_school", "zone": "yuni_school_bath", "label": "Convocation Gate-Capital School & Dynamo Lab",
		"x0": -82.0, "x1": -34.0, "z0": -44.0, "z1": -14.0, "y": -2.4, "h": 7.8},
	{"id": "tadelakt_bath", "zone": "yuni_school_bath", "label": "Steamy Tadelakt Bathhouse-Infirmary",
		"x0": -82.0, "x1": -34.0, "z0": -74.0, "z1": -44.0, "y": -2.4, "h": 6.5},

	# Zone VIII: bell_tower (-2.4 -> +8.0 -> +18.0 m)
	{"id": "telemetry_study", "zone": "bell_tower", "label": "Legate's Vault-Dimming Telemetry Study",
		"x0": -18.0, "x1": 4.0, "z0": -100.0, "z1": -74.0, "y": -2.4, "h": 16.0},
	{"id": "heliograph_belfry", "zone": "bell_tower", "label": "22 m Convocation Bell & Heliograph Belfry",
		"x0": -18.0, "x1": 4.0, "z0": -100.0, "z1": -74.0, "y": 17.6, "h": 5.4},
]

const LINKS: Array[Dictionary] = [
	{"a": "tithe_apron", "b": "tithe_gate_temple", "at": Vector3(54.0, 4.0, -12.0), "w": 3.0, "h": 3.2},
	{"a": "tithe_apron", "b": "council_generator", "at": Vector3(54.0, 4.0, 16.0), "w": 3.2, "h": 3.6},
	{"a": "tithe_apron", "b": "boundary_road", "at": Vector3(36.0, 2.0, 0.0), "w": 8.0, "h": 8.0},
	{"a": "boundary_road", "b": "retort_hall", "at": Vector3(2.0, 0.0, 14.0), "w": 3.4, "h": 3.8},
	{"a": "retort_hall", "b": "drillers_canteen", "at": Vector3(22.0, 0.0, 28.0), "w": 2.0, "h": 2.5},
	{"a": "retort_hall", "b": "refinery_catwalk", "at": Vector3(22.0, 4.4, 52.0), "w": 1.6, "h": 2.5},
	{"a": "boundary_road", "b": "chapter_airlock", "at": Vector3(-50.0, 0.2, 14.0), "w": 2.2, "h": 2.5},
	{"a": "chapter_airlock", "b": "oculus_drum", "at": Vector3(-50.0, 0.4, 22.0), "w": 2.4, "h": 2.6},
	{"a": "oculus_drum", "b": "blowout_cellar", "at": Vector3(-32.0, -1.7, 68.0), "w": 2.0, "h": 2.6},
	{"a": "boundary_road", "b": "trencadis_court", "at": Vector3(-10.0, -1.2, -14.0), "w": 4.2, "h": 4.6},
	{"a": "trencadis_court", "b": "ayan_bourse", "at": Vector3(14.0, -2.4, -44.0), "w": 3.2, "h": 3.6},
	{"a": "trencadis_court", "b": "convocation_school", "at": Vector3(-34.0, -2.4, -28.0), "w": 2.4, "h": 3.0},
	{"a": "trencadis_court", "b": "tadelakt_bath", "at": Vector3(-34.0, -2.4, -58.0), "w": 2.2, "h": 2.8},
	{"a": "convocation_school", "b": "tadelakt_bath", "at": Vector3(-58.0, -2.4, -44.0), "w": 1.8, "h": 2.5},
	{"a": "trencadis_court", "b": "telemetry_study", "at": Vector3(-7.0, -2.4, -74.0), "w": 2.2, "h": 3.2},
	{"a": "telemetry_study", "b": "heliograph_belfry", "at": Vector3(-7.0, 17.6, -87.0), "w": 1.8, "h": 2.6},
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
			"id": r["id"],
			"zone": r["zone"],
			"label": r["label"],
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
		if not ZONES.has(str(r["zone"])):
			faults.append("unknown zone: " + rid)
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
		if not by_id.has(a) or not by_id.has(b):
			faults.append("bad link %s <-> %s" % [a, b])
			continue
		(adj[a] as Array).append(b)
		(adj[b] as Array).append(a)
	var seen := {"tithe_apron": true}
	var q: Array[String] = ["tithe_apron"]
	while not q.is_empty():
		var cur: String = q.pop_front()
		for nxt: String in adj[cur]:
			if not seen.has(nxt):
				seen[nxt] = true
				q.append(nxt)
	for rid: String in by_id:
		if not seen.has(rid):
			faults.append("unreachable room: " + rid)
	return faults
