extends SceneTree
## Drawn-shoreline terrain & clearance sampler for the 7 remaining Lower Lake (Lake Qiblai)
## fishing villages (`T.lowerLake`: Sekrid, Phisharī, Kāko-Bāgh, Rīd, Timbar, Rāis-Teras, Katal)
## plus Kirstabal's shore hamlet `Jāl` (`ll.hamlet.jal`), AND clearance report for `ksRing`, `ghRing`, `alph`.
##
## Run headless on the auto GPU lane:
##   python <harness.py> lock --desc "gemini gemini/lower-lake: sample 7 Lower Lake villages" --lane auto --stall 90 -- \
##     <godot> --headless --path godot --script res://tools/lower_lake_villages_ground.gd '--' \
##     --drawn --no-qiblai --no-gihon --no-kirstabal --no-landing --no-lake-towns --no-erehwon --no-pher \
##     --no-thalaba --no-viridian --no-caves-of-ice --no-south-sites --no-strongbow --no-town-lods \
##     --no-flora --no-grass --no-life --no-rocks --no-oh --no-twins-sites

const LAKE_Y := -780.48
const OUT_DIR := "res://data/lower-lake-survey"
const HALF_M := 260.0   # 520 x 520 m local grid per village
const STEP_M := 4.0     # 131 x 131 samples
const GRID_N := 131
const MASK_STEP := 8.0  # 66 x 66 uint8 mask: 0=dry, 1=lake, 2=river
const MASK_N := 66

# Mounted Lower Lake city/town exclusion boxes in sphere coords (with generous padding)
const CITY_EXCL := [
	{"name": "qiblai",    "min": Vector2(-229044.0, -55744.0), "max": Vector2(-227436.0, -54136.0), "pad": 200.0},
	{"name": "gihon",     "min": Vector2(-224600.0, -55400.0), "max": Vector2(-223400.0, -53850.0), "pad": 180.0},
	{"name": "kirstabal", "min": Vector2(-222300.0, -56300.0), "max": Vector2(-221150.0, -55150.0), "pad": 160.0},
	{"name": "landing",   "min": Vector2(-228000.0, -56250.0), "max": Vector2(-226950.0, -55400.0), "pad": 140.0},
]

# Candidate shoreline search anchors (sphere x, z), water search bearing (deg clockwise from north, matching -z in local frame):
# Local frame: rot_rad = atan2(-sin(b), -cos(b))? Wait: let's match lower_lake_town_ground.gd directly!
# In lower_lake_town_ground.gd:
#   Basis(Vector3.UP, rot) * Vector3(0, 0, -1) = (-sin(rot), 0, -cos(rot)) = water dir!
#   So for water direction (wx, wz) in sphere/scene coords:
#     wx = -sin(rot), wz = -cos(rot) => rot = atan2(-wx, -wz).
# Check Kirstabal: water bearing 320 deg => wx = sin(320)=-0.6428, wz = -cos(320)=-0.7660 => atan2(0.6428, 0.7660)=+0.698 rad (+40 deg). Exact!
const VILLAGES := [
	{"key": "rid",           "id": "ll.rid",           "name": "Rīd",          "pop": 700,  "trade": "reeds",      "hint": Vector2(-225950.0, -56750.0), "search_x": [-226400.0, -225200.0], "search_z": [-57350.0, -56200.0], "side": "north"},
	{"key": "shel-hirw",     "id": "ll.shel-hirw",     "name": "Shel-Hīru",    "pop": 700,  "trade": "glyptodont", "hint": Vector2(-226680.0, -56430.0), "search_x": [-226900.0, -226350.0], "search_z": [-56850.0, -56200.0], "side": "north"},
	{"key": "kako-bagh",     "id": "ll.kako-bagh",     "name": "Kāko-Bāgh",    "pop": 1200, "trade": "cacao",      "hint": Vector2(-224350.0, -57250.0), "search_x": [-225100.0, -223550.0], "search_z": [-57600.0, -56800.0], "side": "north"},
	{"key": "phishari",      "id": "ll.phishari",      "name": "Phisharī",     "pop": 1400, "trade": "fishery",    "hint": Vector2(-222750.0, -57300.0), "search_x": [-223100.0, -222150.0], "search_z": [-57600.0, -56900.0], "side": "north"},
	{"key": "sekrid",        "id": "ll.sekrid",        "name": "Sekrid",       "pop": 800,  "trade": "temple",     "hint": Vector2(-221250.0, -56850.0), "search_x": [-221600.0, -220850.0], "search_z": [-57400.0, -56550.0], "side": "east"},
	{"key": "timbar",        "id": "ll.timbar",        "name": "Krimsan-Grōbh", "pop": 2200, "trade": "lacquer",    "hint": Vector2(-226250.0, -55050.0), "search_x": [-227100.0, -225450.0], "search_z": [-55500.0, -54700.0], "side": "south"},
	{"key": "shahi-istabal", "id": "ll.shahi-istabal", "name": "Shāh-Isṭabal", "pop": 2000, "trade": "stud",       "hint": Vector2(-225520.0, -54980.0), "search_x": [-225800.0, -225150.0], "search_z": [-55450.0, -54680.0], "side": "south"},
	{"key": "rais-teras",    "id": "ll.rais-teras",    "name": "Rāis-Teras",   "pop": 1000, "trade": "rice",       "hint": Vector2(-223150.0, -55360.0), "search_x": [-223450.0, -222850.0], "search_z": [-55800.0, -55050.0], "side": "south"},
	{"key": "kattal",        "id": "ll.kattal",        "name": "Katal",        "pop": 700,  "trade": "cattle",     "hint": Vector2(-222550.0, -55480.0), "search_x": [-222850.0, -222250.0], "search_z": [-55950.0, -55150.0], "side": "south"},
	{"key": "jal",           "id": "ll.hamlet.jal",    "name": "Jāl",          "pop": 150,  "trade": "hamlet",     "hint": Vector2(-221050.0, -56100.0), "search_x": [-221300.0, -220800.0], "search_z": [-56550.0, -55700.0], "side": "east"},
]

var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	OS.low_processor_usage_mode_sleep_usec = 0
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _is_wet_or_river(region: RefCounted, sx: float, sz: float, r_pad: float = 16.0) -> int:
	if not (region.call("lake_at", sx, sz) as Dictionary).is_empty():
		return 1
	if region.has_method("in_river") and bool(region.call("in_river", sx, sz, r_pad)):
		return 2
	return 0


func _city_clearance(sp: Vector2) -> float:
	var best := 1e9
	for c: Dictionary in CITY_EXCL:
		var mn: Vector2 = c["min"]
		var mx: Vector2 = c["max"]
		var dx := maxf(0.0, maxf(mn.x - sp.x, sp.x - mx.x))
		var dz := maxf(0.0, maxf(mn.y - sp.y, sp.y - mx.y))
		best = minf(best, sqrt(dx * dx + dz * dz))
	return best


func _city_clearance_padded(sp: Vector2) -> float:
	var best := 1e9
	for c: Dictionary in CITY_EXCL:
		var mn: Vector2 = c["min"] - Vector2.ONE * float(c["pad"])
		var mx: Vector2 = c["max"] + Vector2.ONE * float(c["pad"])
		var dx := maxf(0.0, maxf(mn.x - sp.x, sp.x - mx.x))
		var dz := maxf(0.0, maxf(mn.y - sp.y, sp.y - mx.y))
		var d := sqrt(dx * dx + dz * dz)
		if dx == 0.0 and dz == 0.0:
			d = -minf(minf(sp.x - mn.x, mx.x - sp.x), minf(sp.y - mn.y, mx.y - sp.y))
		best = minf(best, d)
	return best


func _find_shore_site(region: RefCounted, v: Dictionary, placed: Array) -> Dictionary:
	var side := str(v["side"])
	var sx_rng: Array = v["search_x"]
	var sz_rng: Array = v["search_z"]
	var hint: Vector2 = v["hint"]

	# Cardinal inland-to-lake march directions depending on shore side
	var water_dir := Vector2(0, 1) # north shore looks south (+z) into Lake Qiblai
	if side == "south":
		water_dir = Vector2(0, -1)
	elif side == "east":
		water_dir = Vector2(-1, 0)
	elif side == "west":
		water_dir = Vector2(1, 0)

	var best_score := INF
	var best: Dictionary = {}

	var xs_step := 40.0
	var zs_step := 40.0
	var sx := float(sx_rng[0])
	while sx <= float(sx_rng[1]) + 0.1:
		var sz := float(sz_rng[0])
		while sz <= float(sz_rng[1]) + 0.1:
			var sp := Vector2(sx, sz)
			var sc: Vector2 = region.call("sphere_to_scene", sx, sz)
			# Must be dry here, wet 24 m toward lake
			var fl := _is_wet_or_river(region, sc.x, sc.y, 18.0)
			if fl == 0:
				var wn := sc + water_dir * 24.0
				var wn2 := sc + water_dir * 72.0
				var wn_sc := wn
				var is_shore := (not (region.call("lake_at", wn_sc.x, wn_sc.y) as Dictionary).is_empty()) \
					and (not (region.call("lake_at", wn2.x, wn2.y) as Dictionary).is_empty())
				if is_shore:
					# Estimate local shoreline normal from 8-direction lake hits at r=32..160 m
					var wvec := Vector2.ZERO
					for a_i in range(16):
						var ang := float(a_i) * TAU / 16.0
						var d := Vector2(cos(ang), sin(ang))
						var p_test := sc + d * 80.0
						if not (region.call("lake_at", p_test.x, p_test.y) as Dictionary).is_empty():
							wvec += d
					if wvec.length() > 0.2:
						wvec = wvec.normalized()
					else:
						wvec = water_dir
					var rot := atan2(-wvec.x, -wvec.y)
					var basis := Basis(Vector3.UP, rot)

					# Check inland box x in [-110..110], z in [24..180] for dry, river-free, gentle relief
					var wet := 0
					var riv := 0
					var h_min := INF
					var h_max := -INF
					for iz_i in range(24, 181, 39):
						for ix_i in range(-110, 111, 55):
							var q3 := Vector3(sc.x, 0.0, sc.y) + basis * Vector3(float(ix_i), 0.0, float(iz_i))
							var qf := _is_wet_or_river(region, q3.x, q3.z, 18.0)
							if qf == 1:
								wet += 1
							elif qf == 2:
								riv += 1
							var qh := float(region.call("height_at", q3.x, q3.z))
							h_min = minf(h_min, qh)
							h_max = maxf(h_max, qh)
					# Check water box z in [-40..-120], x in [-40..40]
					var harb_wet := 0
					var harb_tot := 0
					for iz_h in [-40, -80, -120]:
						for ix_h in [-40, 0, 40]:
							var qh3 := Vector3(sc.x, 0.0, sc.y) + basis * Vector3(float(ix_h), 0.0, float(iz_h))
							harb_tot += 1
							if not (region.call("lake_at", qh3.x, qh3.z) as Dictionary).is_empty():
								harb_wet += 1
					var cl_pad := _city_clearance_padded(sp)
					var pen_city := maxf(0.0, -cl_pad) * 100.0
					var pen_prev := 0.0
					for pv_v: Variant in placed:
						var pv: Vector2 = pv_v
						var dp := sp.distance_to(pv)
						if dp < 420.0:
							pen_prev += (420.0 - dp) * 40.0
					var relief := h_max - h_min
					var score := float(wet) * 4000.0 + float(riv) * 3000.0 + float(harb_tot - harb_wet) * 2000.0 \
						+ relief * 18.0 + pen_city + pen_prev + sp.distance_to(hint) * 0.6
					if score < best_score:
						best_score = score
						best = {
							"key": v["key"], "id": v["id"], "name": v["name"], "pop": v["pop"], "trade": v["trade"],
							"origin_sphere": [roundf(sx * 10.0) / 10.0, roundf(sz * 10.0) / 10.0],
							"rot_rad": roundf(rot * 10000.0) / 10000.0,
							"water_dir": [roundf(wvec.x * 1000.0) / 1000.0, roundf(wvec.y * 1000.0) / 1000.0],
							"datum_m": LAKE_Y,
							"inland_wet": wet, "inland_riv": riv,
							"harb_wet": harb_wet, "harb_tot": harb_tot,
							"h_min": roundf((h_min - LAKE_Y) * 100.0) / 100.0,
							"h_max": roundf((h_max - LAKE_Y) * 100.0) / 100.0,
							"relief_m": roundf(relief * 100.0) / 100.0,
							"city_dist_m": roundf(_city_clearance(sp) * 10.0) / 10.0,
							"score": roundf(score * 10.0) / 10.0,
						}
			sz += zs_step
		sx += xs_step
	return best


func _process(_dt: float) -> bool:
	frame += 1
	if frame != 12:
		return false
	var region: RefCounted = scene.get("region")
	if region == null or not bool(region.get("drawn")):
		push_error("lower_lake_villages_ground: drawn ground not active")
		quit(1)
		return true

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var results: Array = []
	var placed_pts: Array = []
	var h_all := PackedByteArray()
	var m_all := PackedByteArray()

	for vi in range(VILLAGES.size()):
		var v: Dictionary = VILLAGES[vi]
		var rec := _find_shore_site(region, v, placed_pts)
		if rec.is_empty():
			print("MISS  %s: no valid shoreline site in search box!" % str(v["key"]))
			continue
		var osp: Array = rec["origin_sphere"]
		placed_pts.append(Vector2(float(osp[0]), float(osp[1])))
		var sc: Vector2 = region.call("sphere_to_scene", float(osp[0]), float(osp[1]))
		var basis := Basis(Vector3.UP, float(rec["rot_rad"]))

		rec["grid_index"] = vi
		rec["half"] = HALF_M
		rec["step"] = STEP_M
		rec["nx"] = GRID_N
		rec["nz"] = GRID_N
		rec["mask_step"] = MASK_STEP
		rec["mask_nx"] = MASK_N
		rec["mask_nz"] = MASK_N
		rec["h_offset"] = h_all.size()
		rec["m_offset"] = m_all.size()

		# Sample local height grid (int16 decimetres relative to LAKE_Y)
		var g_min := INF
		var g_max := -INF
		for j in range(GRID_N):
			var lz := -HALF_M + float(j) * STEP_M
			for i in range(GRID_N):
				var lx := -HALF_M + float(i) * STEP_M
				var p3 := Vector3(sc.x, 0.0, sc.y) + basis * Vector3(lx, 0.0, lz)
				var hy := float(region.call("height_at", p3.x, p3.z)) - LAKE_Y
				g_min = minf(g_min, hy)
				g_max = maxf(g_max, hy)
				var q := clampi(int(round(hy * 10.0)), -32767, 32767)
				h_all.append(q & 255)
				h_all.append((q >> 8) & 255)
		rec["grid_h_min"] = roundf(g_min * 100.0) / 100.0
		rec["grid_h_max"] = roundf(g_max * 100.0) / 100.0

		# Sample 8 m wet/river mask
		var n_lake := 0
		var n_riv := 0
		for j in range(MASK_N):
			var lz := -HALF_M + float(j) * MASK_STEP
			for i in range(MASK_N):
				var lx := -HALF_M + float(i) * MASK_STEP
				var p3 := Vector3(sc.x, 0.0, sc.y) + basis * Vector3(lx, 0.0, lz)
				var fl := _is_wet_or_river(region, p3.x, p3.z, 16.0)
				if fl == 1:
					n_lake += 1
				elif fl == 2:
					n_riv += 1
				m_all.append(fl)
		rec["lake_cells_8m"] = n_lake
		rec["river_cells_8m"] = n_riv
		results.append(rec)
		print("OK    %-12s sp=(%9.1f, %8.1f) rot=%+6.2f deg relief=%5.1f m wet=%d riv=%d harb=%d/%d city_dist=%6.1f m" % [
			str(rec["key"]), float(osp[0]), float(osp[1]), rad_to_deg(float(rec["rot_rad"])),
			float(rec["relief_m"]), int(rec["inland_wet"]), int(rec["inland_riv"]),
			int(rec["harb_wet"]), int(rec["harb_tot"]), float(rec["city_dist_m"])])

	var f_h := FileAccess.open(OUT_DIR + "/lower-villages-ground.bin", FileAccess.WRITE)
	f_h.store_buffer(h_all)
	f_h.close()
	var f_m := FileAccess.open(OUT_DIR + "/lower-villages-mask.bin", FileAccess.WRITE)
	f_m.store_buffer(m_all)
	f_m.close()
	var f_j := FileAccess.open(OUT_DIR + "/lower-villages-ground.json", FileAccess.WRITE)
	f_j.store_string(JSON.stringify({
		"format": "krator-lower-lake-villages-ground",
		"datum_m": LAKE_Y,
		"half": HALF_M,
		"step": STEP_M,
		"nx": GRID_N,
		"nz": GRID_N,
		"mask_step": MASK_STEP,
		"mask_nx": MASK_N,
		"mask_nz": MASK_N,
		"villages": results,
	}, "  ") + "\n")
	f_j.close()
	print("lower_lake_villages_ground: wrote %d villages (h=%d bytes, m=%d bytes)" % [results.size(), h_all.size(), m_all.size()])
	quit(0 if results.size() >= VILLAGES.size() else 1)
	return true
