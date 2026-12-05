extends RefCounted
## Astronomical Ephemeris Solver, Minaret Alignment Computer & Live Orrery/Telescope Rig
## Anchored on Skywatch's Scale Model 5.1 Summit High Point (`px = 772.4, py = 468.0`, `+3,817.3 m` ASL,
## `100%` negative 360° horizon!).

const SITE_PX := Vector2(772.4, 468.0)
const SUMMIT_DATUM_ASL := 3817.3
const DEG := PI / 180.0

var sky_model: RefCounted = null
var site: Dictionary = {}

# Solved canonical astronomical clocks: {day, hour, dir, az_deg, alt_deg}
var alignments: Dictionary = {}
# Solved Jimjam Astrological Almanac Dates (`LORE.md` §6.14) for the Time Setter & Telescope Observation!
var astrological_dates: Array = []

# Canonical Jamṭōkku & English Moon Names (`LORE.md` §2 & §6.14)
const MOON_LORE: Dictionary = {
	"day": {"jamtokku": "Dē", "english": "Day", "rank": "Io-like 12h volcanic inner moon"},
	"two-day": {"jamtokku": "Tū-Dē", "english": "Two-Day", "rank": "Mimas-like 2d grooved ice moon"},
	"four-day": {"jamtokku": "Fōr-Dē", "english": "Four-Day", "rank": "4d vitriolic crimson-cloud world"},
	"week": {"jamtokku": "Vīkku", "english": "The Week", "rank": "7d two-faced Counting Moon"},
	"thirteen": {"jamtokku": "Thartīn", "english": "The Thirteen", "rank": "13d tar-sea Counting Moon"},
	"companion": {"jamtokku": "Kampaniyan", "english": "Companion", "rank": "60° Trojan birth-hour dial"},
}

# Canonical Sister Planets of Krator's Star (`LORE.md` §2, `SKY-PLAN.md` §11.2, `gallery/krator-system/orrery3d.js`)
const PLANET_SPECS: Array = [
	{"idx": 0, "key": "ash", "jamtokku": "Āshu", "english": "Ash", "a": 0.32, "e": 0.08, "i": 3.0, "R": 3400.0, "M0": 1.1, "w": 0.6, "O": 0.3, "mag_w": 0.42, "tel_r": 0.0038, "fov": 1.8, "rank": "0.32 AU scorched cratered twilight world"},
	{"idx": 1, "key": "rust", "jamtokku": "Rastu", "english": "Rust", "a": 0.55, "e": 0.05, "i": 1.5, "R": 9500.0, "M0": 3.9, "w": 2.1, "O": 1.2, "mag_w": 0.85, "tel_r": 0.0020, "fov": 1.4, "rank": "0.55 AU super-Earth desert (14d double planet with Cinder)"},
	{"idx": 2, "key": "cinder", "jamtokku": "Sindar", "english": "Cinder", "of": "rust", "a": 0.55, "e": 0.05, "i": 1.5, "R": 6100.0, "M0": 3.9, "w": 2.1, "O": 1.2, "mag_w": 0.25, "tel_r": 0.0013, "fov": 1.4, "rank": "Rust's 14d face-locked barren partner (400,000 km)"},
	{"idx": 3, "key": "veil", "jamtokku": "Vēlu", "english": "Veil", "a": 0.763, "e": 0.02, "i": 2.0, "R": 6300.0, "M0": 5.2, "w": 4.0, "O": 2.4, "mag_w": 1.45, "tel_r": 0.0052, "fov": 2.1, "rank": "0.763 AU pale-cloud Tohul garden world (brightest star)"},
	{"idx": 4, "key": "crown", "jamtokku": "Kraun", "english": "Crown", "a": 3.40, "e": 0.05, "i": 1.2, "R": 71000.0, "M0": 2.4, "w": 5.1, "O": 3.3, "mag_w": 1.15, "tel_r": 0.0066, "fov": 2.4, "rank": "3.4 AU 2.6-Jupiter banded giant & Great Red Storm"},
	{"idx": 5, "key": "frost", "jamtokku": "Furostu", "english": "Frost", "a": 9.00, "e": 0.03, "i": 0.8, "R": 22000.0, "M0": 4.4, "w": 1.0, "O": 5.0, "mag_w": 0.36, "tel_r": 0.0046, "fov": 2.4, "rank": "9.0 AU cyan methane-haze ice giant with faint ring"},
	{"idx": 6, "key": "wanderer", "jamtokku": "Vandiraru", "english": "Wanderer", "a": 11.80, "e": 0.50, "i": 17.0, "R": 2400.0, "M0": 0.2, "w": 3.0, "O": 1.7, "mag_w": 0.08, "tel_r": 0.0034, "fov": 1.7, "rank": "5.9–17.7 AU tilted eccentric telescope world"},
]
const PLANET_BY_KEY: Dictionary = {
	"ash": 0, "rust": 1, "cinder": 2, "veil": 3, "crown": 4, "frost": 5, "wanderer": 6,
}

var last_planets_state: Array = []

# Registered animated mechanisms
var telescopes: Array = []          # [{name, id, dome_pivot, barrel_pivot, eyepiece_node, walk_station_pos, target_kind, default_az, default_alt, fov_deg}]
var minarets: Array = []            # [{id, name, subtitle, target_kind, target_label, base_pos, top_pos, eyepiece_node, alidade_pivot, align_dir, az_deg, alt_deg, preset_day, preset_hour}]
var wind_astrolabes: Array = []     # [{wheel_a, wheel_b, vane_pivot, speed, phase}]
var orrery_rig: Dictionary = {}     # {root, sun_orb, outer_ring, eq_ring, giant_arm, giant_body, krator_arm, moon_pivots: Array}

var sightlines_root: Node3D = null
var sightlines_mesh: ImmediateMesh = null
var sightlines_mi: MeshInstance3D = null
var sightlines_visible: bool = false
var live_tracking: bool = true


func setup(model_ref: RefCounted) -> void:
	sky_model = model_ref
	if sky_model == null:
		sky_model = load("res://krator/sky_model.gd").new()
	site = sky_model.call("site_at", SITE_PX.x, SITE_PX.y) as Dictionary
	_solve_all_alignments()
	_solve_astrological_dates()


static func dir_to_az_alt(d: Vector3) -> Vector2:
	var n: Vector3 = d.normalized()
	var alt_deg: float = rad_to_deg(asin(clampf(n.y, -1.0, 1.0)))
	# Krator world frame: +X East, +Y Up, +Z South, -Z North -> North=0°, East=90°, South=180°, West=270°
	var az_deg: float = fposmod(rad_to_deg(atan2(n.x, -n.z)), 360.0)
	return Vector2(az_deg, alt_deg)


static func az_alt_to_dir(az_deg: float, alt_deg: float) -> Vector3:
	var az: float = deg_to_rad(az_deg)
	var alt: float = deg_to_rad(alt_deg)
	return Vector3(sin(az) * cos(alt), sin(alt), -cos(az) * cos(alt)).normalized()


static func xz_at_az(az_deg: float, radius_m: float) -> Vector2:
	var az: float = deg_to_rad(az_deg)
	return Vector2(sin(az) * radius_m, -cos(az) * radius_m)


func _solve_all_alignments() -> void:
	var s_dict: Dictionary = sky_model.get("S") as Dictionary
	var year_d: float = float(s_dict.get("yearD", 360.0))
	var start_day: float = float(s_dict.get("startDay", 0.0))
	var sol_day_raw: float = float(s_dict.get("solsticeDay", 90.0))
	var sol_a_day: float = fposmod(sol_day_raw - start_day, year_d)
	var sol_b_day: float = fposmod(sol_a_day + year_d * 0.5, year_d)

	var st0: Dictionary = sky_model.call("sky_state", site, 0.0, 0.0) as Dictionary
	var giant_dir: Vector3 = (st0["giantDir"] as Vector3).normalized()
	var pole_dir: Vector3 = (st0["pole"] as Vector3).normalized()
	var ring_line: Vector3 = (st0["ringLine"] as Vector3).normalized()

	# 1. Ringed Sovereign (Gas Giant fixed bearing ~ Az 66°, Alt +25° over the eastern scarp!)
	var g_aa: Vector2 = dir_to_az_alt(giant_dir)
	if giant_dir.y < 0.08:
		giant_dir = az_alt_to_dir(g_aa.x, maxf(g_aa.y, 20.0))
		g_aa = dir_to_az_alt(giant_dir)
	alignments["giant"] = {
		"day": 12.0,
		"hour": 22.4,
		"dir": giant_dir,
		"az_deg": g_aa.x,
		"alt_deg": g_aa.y,
		"label": "Ringed Gas Giant (Meridian Watch)",
	}

	# 2. Six Moons Ring-Plane Node (ESE sky along the Giant's ring plane)
	var best_moon_h: float = 1.4
	var best_moon_d: float = 4.0
	var best_moon_score: float = -999.0
	var best_mdir: Vector3 = (giant_dir * 0.65 + ring_line * 0.75).normalized()
	for d_i: int in range(0, 28, 2):
		for h_i: int in [0, 1, 2, 3, 21, 22, 23]:
			var st_m: Dictionary = sky_model.call("sky_state", site, float(h_i) + 0.4, float(d_i)) as Dictionary
			var moons_arr: Array = st_m.get("moons", []) as Array
			for m_idx: int in mini(3, moons_arr.size()):
				var m0: Dictionary = moons_arr[m_idx] as Dictionary
				var md0: Vector3 = (m0["dir"] as Vector3).normalized()
				var maa0: Vector2 = dir_to_az_alt(md0)
				# Prefer ESE azimuth ~85..130° separated cleanly from Giant's ~66°
				var sep_g: float = absf(wrapf(maa0.x - g_aa.x, -180.0, 180.0))
				var sc_m: float = md0.y * 1.6 + float(m0.get("lit", 0.5)) + minf(sep_g, 42.0) * 0.025
				if md0.y > 0.16 and sep_g > 14.0 and sc_m > best_moon_score:
					best_moon_score = sc_m
					best_moon_d = float(d_i)
					best_moon_h = float(h_i) + 0.4
					best_mdir = md0
	var mn_aa: Vector2 = dir_to_az_alt(best_mdir)
	alignments["moons"] = {
		"day": best_moon_d,
		"hour": best_moon_h,
		"dir": best_mdir,
		"az_deg": mn_aa.x,
		"alt_deg": mn_aa.y,
		"label": "Companion & Six Moons Ring-Plane Transit",
	}

	# 3. Setting Solstice (`Az ~242.2°` WSW, `Alt +3.0°` over unobstructed negative summit horizon!)
	var ws_best_h: float = 18.94
	var ws_best_d: float = sol_a_day
	var ws_best_err: float = 999.0
	var ws_dir: Vector3 = az_alt_to_dir(242.17, 3.0)
	for cand_d: float in [sol_a_day, sol_b_day]:
		for step_i: int in range(0, 180):
			var h_try: float = 15.0 + float(step_i) * 0.035
			var st_w: Dictionary = sky_model.call("sky_state", site, h_try, cand_d) as Dictionary
			var sd_w: Vector3 = (st_w["sunDir"] as Vector3).normalized()
			var aa_w: Vector2 = dir_to_az_alt(sd_w)
			# Pick the WSW solstice sunset (`az` closest to 242° at +3.0° altitude)
			var err_w: float = absf(aa_w.y - 3.0) + absf(wrapf(aa_w.x - 242.2, -180.0, 180.0)) * 0.08
			if aa_w.y > 1.2 and aa_w.y < 6.0 and err_w < ws_best_err:
				ws_best_err = err_w
				ws_best_h = h_try
				ws_best_d = cand_d
				ws_dir = sd_w
	var ws_aa: Vector2 = dir_to_az_alt(ws_dir)
	alignments["winter_solstice"] = {
		"day": ws_best_d,
		"hour": ws_best_h,
		"dir": ws_dir,
		"az_deg": ws_aa.x,
		"alt_deg": ws_aa.y,
		"label": "Solstice Sunset (WSW Sightline)",
	}

	# 4. Solstice Dawn (`Alt +3.2°` over the eastern/southeastern scarp!)
	var other_sol_d: float = sol_b_day if is_equal_approx(ws_best_d, sol_a_day) else sol_a_day
	var ss_best_h: float = 5.6
	var ss_best_err: float = 999.0
	var ss_dir: Vector3 = az_alt_to_dir(118.0, 3.2)
	for step_j: int in range(0, 180):
		var h_try2: float = 3.5 + float(step_j) * 0.035
		var st_s: Dictionary = sky_model.call("sky_state", site, h_try2, other_sol_d) as Dictionary
		var alt_s: float = float(st_s.get("sunAlt", 0.0))
		var err_s: float = absf(alt_s - 3.2)
		if err_s < ss_best_err:
			ss_best_err = err_s
			ss_best_h = h_try2
			ss_dir = (st_s["sunDir"] as Vector3).normalized()
	var ss_aa: Vector2 = dir_to_az_alt(ss_dir)
	alignments["summer_solstice"] = {
		"day": other_sol_d,
		"hour": ss_best_h,
		"dir": ss_dir,
		"az_deg": ss_aa.x,
		"alt_deg": ss_aa.y,
		"label": "Solstice Dawn (Eastern Scarp)",
	}

	# 5. Celestial Pole (North-South axial star axis; use upper pole above horizon!)
	var p_dir: Vector3 = pole_dir if pole_dir.y >= 0.0 else -pole_dir
	if p_dir.y < 0.14:
		var paa0: Vector2 = dir_to_az_alt(p_dir)
		p_dir = az_alt_to_dir(paa0.x, 26.0)
	var p_aa: Vector2 = dir_to_az_alt(p_dir)
	alignments["pole"] = {
		"day": 0.0,
		"hour": 0.8,
		"dir": p_dir,
		"az_deg": p_aa.x,
		"alt_deg": p_aa.y,
		"label": "Celestial Pole (Eternal Axial Star)",
	}

	# 6. Great Star Cluster & Planetary Nebula Transit in WNW/NW Sky
	var cl_best_h: float = 2.0
	var cl_best_d: float = 45.0
	var cl_best_score: float = -999.0
	var cl_dir: Vector3 = az_alt_to_dir(302.0, 34.0)
	for d_c: int in [0, 30, 60, 90, 120, 150, 180, 210, 240, 270, 300, 330]:
		for h_c: int in [0, 1, 2, 3, 21, 22, 23]:
			var st_c: Dictionary = sky_model.call("sky_state", site, float(h_c) + 0.5, float(d_c)) as Dictionary
			if float(st_c.get("sunAlt", 0.0)) < -12.0:
				var cd: Vector3 = (st_c["clusterDir"] as Vector3).normalized()
				var caa: Vector2 = dir_to_az_alt(cd)
				if caa.y > 16.0 and caa.y < 68.0:
					var sc_c: float = caa.y - absf(wrapf(caa.x - 305.0, -180.0, 180.0)) * 0.15
					if sc_c > cl_best_score:
						cl_best_score = sc_c
						cl_best_d = float(d_c)
						cl_best_h = float(h_c) + 0.5
						cl_dir = cd
	var cl_aa: Vector2 = dir_to_az_alt(cl_dir)
	alignments["cluster"] = {
		"day": cl_best_d,
		"hour": cl_best_h,
		"dir": cl_dir,
		"az_deg": cl_aa.x,
		"alt_deg": cl_aa.y,
		"label": "Great Star Cluster & Planetary Nebula",
	}

	# 7. Total Solar-Giant Eclipse (Syzygy) — search year for peak `eclipse`!
	var ec_best_val: float = -1.0
	var ec_best_d: float = 0.0
	var ec_best_h: float = 9.2
	var ec_dir: Vector3 = giant_dir
	var min_sep: float = 999.0
	for d_e: int in range(0, int(year_d), 1):
		for h_step: int in range(24, 84):
			var h_e: float = float(h_step) * 0.25
			var st_e: Dictionary = sky_model.call("sky_state", site, h_e, float(d_e)) as Dictionary
			var sd_e: Vector3 = st_e["sunDir"] as Vector3
			var gd_e: Vector3 = st_e["giantDir"] as Vector3
			if sd_e.y <= 0.04:
				continue
			var ecl_v: float = float(st_e.get("eclipse", 0.0))
			var sep_deg: float = rad_to_deg(acos(clampf(sd_e.dot(gd_e), -1.0, 1.0)))
			if ecl_v > ec_best_val or (is_equal_approx(ecl_v, ec_best_val) and sep_deg < min_sep):
				ec_best_val = ecl_v
				min_sep = sep_deg
				ec_best_d = float(d_e)
				ec_best_h = h_e
				ec_dir = sd_e.normalized()
	for fine_i: int in range(-25, 26):
		var hf: float = clampf(ec_best_h + float(fine_i) * 0.02, 0.0, 23.98)
		var st_f: Dictionary = sky_model.call("sky_state", site, hf, ec_best_d) as Dictionary
		var sd_f: Vector3 = st_f["sunDir"] as Vector3
		var gd_f: Vector3 = st_f["giantDir"] as Vector3
		var ecl_f: float = float(st_f.get("eclipse", 0.0))
		var sep_f: float = rad_to_deg(acos(clampf(sd_f.dot(gd_f), -1.0, 1.0)))
		if sd_f.y > 0.04 and (ecl_f > ec_best_val or (is_equal_approx(ecl_f, ec_best_val) and sep_f < min_sep)):
			ec_best_val = ecl_f
			min_sep = sep_f
			ec_best_h = hf
			ec_dir = sd_f.normalized()
	var ec_aa: Vector2 = dir_to_az_alt(ec_dir)
	alignments["eclipse"] = {
		"day": ec_best_d,
		"hour": ec_best_h,
		"dir": ec_dir,
		"az_deg": ec_aa.x,
		"alt_deg": ec_aa.y,
		"eclipse_fraction": ec_best_val,
		"sep_deg": min_sep,
		"label": "Grand Syzygy & Giant Solar Eclipse",
	}


func _solve_astrological_dates() -> void:
	astrological_dates.clear()
	var s_dict: Dictionary = sky_model.get("S") as Dictionary
	var dd_base: float = float(s_dict.get("doubleDark", -1.0))

	# 1. The Double Dark (`Van Sanḍē · Ḍabal Ḍārkku`): both Vīkku & Tarṭīn simultaneously New!
	var dd_day: float = floorf(dd_base)
	if dd_day < 0.0:
		dd_day += 91.0
	var dd_hour: float = 22.6
	var best_dd_sum: float = 99.0
	for d_try_i: int in range(0, 95):
		var d_try: float = float(d_try_i)
		var st_dd: Dictionary = sky_model.call("sky_state", site, 22.5, d_try) as Dictionary
		var wk_lit: float = 1.0
		var th_lit: float = 1.0
		for mv: Variant in (st_dd.get("moons", []) as Array):
			var md: Dictionary = mv as Dictionary
			var mn: String = str(md.get("name", "")).to_lower()
			if mn == "week":
				wk_lit = float(md.get("lit", 1.0))
			elif mn == "thirteen":
				th_lit = float(md.get("lit", 1.0))
		if wk_lit + th_lit < best_dd_sum:
			best_dd_sum = wk_lit + th_lit
			dd_day = d_try
			dd_hour = 22.5

	# 2. Full-Moons Concordance (`Gerēṭṭu Kankōrḍansu`): both Counting Moons Full + max moons up at night!
	var fc_day: float = 45.0
	var fc_hour: float = 23.0
	var best_fc_sc: float = -99.0
	for d_fc_i: int in range(0, 92):
		for h_fc: float in [21.5, 23.0, 1.0, 2.5]:
			var st_fc: Dictionary = sky_model.call("sky_state", site, h_fc, float(d_fc_i)) as Dictionary
			if float(st_fc.get("sunAlt", 0.0)) > -10.0:
				continue
			var wk_l: float = 0.0
			var th_l: float = 0.0
			var up_cnt: int = 0
			for mv2: Variant in (st_fc.get("moons", []) as Array):
				var md2: Dictionary = mv2 as Dictionary
				var mdir2: Vector3 = md2["dir"] as Vector3
				if mdir2.y > 0.04:
					up_cnt += 1
				var mn2: String = str(md2.get("name", "")).to_lower()
				if mn2 == "week":
					wk_l = float(md2.get("lit", 0.0))
				elif mn2 == "thirteen":
					th_l = float(md2.get("lit", 0.0))
			var sc_fc: float = wk_l * 2.0 + th_l * 2.0 + float(up_cnt) * 0.25
			if sc_fc > best_fc_sc:
				best_fc_sc = sc_fc
				fc_day = float(d_fc_i)
				fc_hour = h_fc

	# 3. Kiln-Blessed Transit (`Ḍē-Kuros`): Volcanic `Day` crossing directly across the Giant's sunlit face at night!
	# (`LORE.md` §2: `Day` laps Krator once a day and the hour of its transit drifts through the 360-day year!)
	var tr_day: float = 180.0
	var tr_hour: float = 22.0
	var best_tr_sep: float = 99.0
	for d_tr_i: int in range(0, 360, 8):
		for hs_tr: int in range(0, 96):
			var h_tr: float = float(hs_tr) * 0.25
			var st_tr: Dictionary = sky_model.call("sky_state", site, h_tr, float(d_tr_i)) as Dictionary
			if float(st_tr.get("sunAlt", 0.0)) > -10.0 or float(st_tr.get("giantLit", 0.0)) < 0.35:
				continue
			for mv3: Variant in (st_tr.get("moons", []) as Array):
				var md3: Dictionary = mv3 as Dictionary
				if str(md3.get("name", "")).to_lower() == "day" and int(md3.get("front", 0)) == 1:
					var al_abs: float = absf(float(md3.get("along", 99.0)))
					if al_abs < best_tr_sep:
						best_tr_sep = al_abs
						tr_day = float(d_tr_i)
						tr_hour = h_tr
	# Fine 2-minute refinement around `tr_hour` so `Day` sits dead-center on the Giant's disc!
	for fine_tr: int in range(-15, 16):
		var hf_tr: float = fposmod(tr_hour + float(fine_tr) * 0.03, 24.0)
		var st_trf: Dictionary = sky_model.call("sky_state", site, hf_tr, tr_day) as Dictionary
		for mvf: Variant in (st_trf.get("moons", []) as Array):
			var mdf: Dictionary = mvf as Dictionary
			if str(mdf.get("name", "")).to_lower() == "day" and int(mdf.get("front", 0)) == 1:
				var af: float = absf(float(mdf.get("along", 99.0)))
				if af < best_tr_sep:
					best_tr_sep = af
					tr_hour = hf_tr

	# 4. Hidden Child Omen (`Hiḍḍan Chaiḷḍu`): `Two-Day` grazing / slipping behind the Giant's limb (`front == 0`)!
	var hc_day: float = 7.0
	var hc_hour: float = 23.2
	var best_hc_err: float = 99.0
	for d_hc: int in range(0, 18):
		for hs_hc: int in range(0, 192):
			var h_hc: float = float(hs_hc) * 0.125
			var st_hc: Dictionary = sky_model.call("sky_state", site, h_hc, float(d_hc)) as Dictionary
			if float(st_hc.get("sunAlt", 0.0)) > -10.0:
				continue
			for mv4: Variant in (st_hc.get("moons", []) as Array):
				var md4: Dictionary = mv4 as Dictionary
				if str(md4.get("name", "")).to_lower() == "two-day" and int(md4.get("front", 1)) == 0:
					var err_hc: float = absf(absf(float(md4.get("along", 99.0))) - 1.52)
					if err_hc < best_hc_err:
						best_hc_err = err_hc
						hc_day = float(d_hc)
						hc_hour = h_hc

	# 5. Laplace Chain Parade (`Laplāsu Chēn`): `Day`, `Two-Day` & `Four-Day` clustered tightly beside the Giant!
	var lp_day: float = 11.0
	var lp_hour: float = 22.8
	var best_lp_span: float = 999.0
	for d_lp: int in range(0, 32):
		for h_lp: float in [21.5, 23.0, 0.8, 2.2]:
			var st_lp: Dictionary = sky_model.call("sky_state", site, h_lp, float(d_lp)) as Dictionary
			if float(st_lp.get("sunAlt", 0.0)) > -10.0:
				continue
			var alongs: Array[float] = []
			var min_lit: float = 1.0
			for mv5: Variant in (st_lp.get("moons", []) as Array):
				var md5: Dictionary = mv5 as Dictionary
				var mn5: String = str(md5.get("name", "")).to_lower()
				if mn5 in ["day", "two-day", "four-day"] and (md5["dir"] as Vector3).y > 0.10:
					alongs.append(float(md5.get("along", 0.0)))
					min_lit = minf(min_lit, float(md5.get("lit", 0.5)))
			if alongs.size() == 3 and min_lit > 0.25:
				alongs.sort()
				var span_lp: float = (alongs[2] - alongs[0]) + absf(alongs[1]) * 0.15
				if span_lp > 2.2 and span_lp < best_lp_span:
					best_lp_span = span_lp
					lp_day = float(d_lp)
					lp_hour = h_lp

	var ec_al: Dictionary = alignments["eclipse"] as Dictionary
	var ws_al: Dictionary = alignments["winter_solstice"] as Dictionary

	astrological_dates = [
		{
			"id": "full_concordance",
			"label": "🌕 Gerēttu Kankōrdansu — Full Vīkku & Thartīn Moon-Chain",
			"short": "Full-Moons Concordance",
			"lore": "Both Counting Moons (Vīkku & Thartīn) blaze Full along the Giant's rings — a Raja's Day of Concordance.",
			"day": fc_day,
			"hour": fc_hour,
			"focus": "visible_moons",
		},
		{
			"id": "double_dark",
			"label": "🌑 Dabal Dārkku · Van Sandē — The Double Dark (Count 1/91)",
			"short": "Double Dark (Van Sandē)",
			"lore": "Once every 91 days, Vīkku & Thartīn are New together while Day, Two-Day & Four-Day shine on the rings.",
			"day": dd_day,
			"hour": dd_hour,
			"focus": "visible_moons",
		},
		{
			"id": "day_transit",
			"label": "🔥 Dē-Kuros — Kiln-Blessed Transit (Day Across Giant)",
			"short": "Day Crossing Giant",
			"lore": "Volcanic 12h inner moon Dē transits directly across the sunlit face of the Ringed Sovereign.",
			"day": tr_day,
			"hour": tr_hour,
			"focus": "day",
		},
		{
			"id": "laplace_parade",
			"label": "✨ Laplāsu Chēn — Day, Two-Day & Four-Day Trio",
			"short": "Laplace Trio Parade",
			"lore": "The 1:2:4 Laplace resonance moons cluster tightly in a single telescope field beside the rings.",
			"day": lp_day,
			"hour": lp_hour,
			"focus": "visible_moons",
		},
		{
			"id": "hidden_child",
			"label": "🌒 Hiddan Chailhdu — Two-Day Grazing Giant's Limb",
			"short": "Hidden-Child Occultation",
			"lore": "Grooved icy Two-Day slips behind the Giant's limb — the day-keepers' omen of a keeper of secrets.",
			"day": hc_day,
			"hour": hc_hour,
			"focus": "two-day",
		},
		{
			"id": "total_eclipse",
			"label": "🌘 Gerēttu Saisijī — Total Solar-Giant Syzygy Eclipse",
			"short": "Total Solar Eclipse",
			"lore": "The Sun passes directly behind the Ringed Gas Giant, igniting a golden ring-plane corona in midday sky.",
			"day": float(ec_al["day"]),
			"hour": float(ec_al["hour"]),
			"focus": "eclipse",
		},
		{
			"id": "new_fire_solstice",
			"label": "☀️ Nyū Faiyar — Solstice Sunset & Evening Moons",
			"short": "New-Fire Solstice",
			"lore": "Solstice sunset at +3° WSW (Az 242°), anchor of the 365-day Count and the relighting of every hearth.",
			"day": float(ws_al["day"]),
			"hour": float(ws_al["hour"]),
			"focus": "winter_solstice",
		},
		{
			"id": "planetary_parade",
			"label": "🪐 Sēvan-Stār Parēdu — Dawn Parade of All 7 Sister Planets",
			"short": "7-Planet Dawn Parade",
			"lore": "Ash, double Rust & Cinder, Veil, Crown, ringed Frost & Wanderer all shine above Skywatch's pre-dawn horizon.",
			"day": 240.0,
			"hour": 6.25,
			"focus": "rust",
		},
		{
			"id": "spring_equinox",
			"label": "⚖️ 17 Ceppatampar — Equinox Watch (Day After Double Dark)",
			"short": "17 Ceppatampar Equinox",
			"lore": "Southern spring equinox night watch (Day 0): slender waxing crescents of the new Count.",
			"day": 0.0,
			"hour": 21.6,
			"focus": "visible_moons",
		},
		{
			"id": "vernal_sasquatch_moot",
			"label": "🪨 Mೌna-Santhai I — Vernal Equinox Sasquatch Silent Moot (Days 18–27)",
			"short": "Vernal Sasquatch Moot",
			"lore": "Twice-yearly 10-day silent equinox truce at the NW White-Quartz Cairns: Sasquatch bands barter qiviut, amber & placer gold without spoken words.",
			"day": 22.0,
			"hour": 14.25,
			"focus": "giant",
		},
		{
			"id": "autumn_sasquatch_moot",
			"label": "🍂 Mೌna-Santhai II — Autumn Equinox Sasquatch Salt-Moot (Days 198–207)",
			"short": "Autumn Sasquatch Salt-Moot",
			"lore": "Pre-snowfall 10-day autumn equinox silent barter at the NW Quartz Cairns before the Outer-Wall passes freeze shut.",
			"day": 202.0,
			"hour": 15.0,
			"focus": "giant",
		},
	]


static func get_sasquatch_moot_state(day_val: float) -> Dictionary:
	# Twice per 360-day solar year, at each equinox for 10 full days:
	#   - Vernal Equinox Moot: Days 18..27 (`[18.0, 28.0)`)
	#   - Autumn Equinox Salt-Moot: Days 198..207 (`[198.0, 208.0)`)
	var d_yr: float = fposmod(day_val, 360.0)
	if d_yr >= 18.0 and d_yr < 28.0:
		return {
			"active": true,
			"kind": "vernal",
			"label": "Vernal Equinox Silent Moot",
			"day_in_moot": int(floorf(d_yr - 18.0)) + 1,
			"days_total": 10,
			"days_until_next": 0,
		}
	if d_yr >= 198.0 and d_yr < 208.0:
		return {
			"active": true,
			"kind": "autumn",
			"label": "Autumn Equinox Salt-Moot",
			"day_in_moot": int(floorf(d_yr - 198.0)) + 1,
			"days_total": 10,
			"days_until_next": 0,
		}
	var until_vernal: float = fposmod(18.0 - d_yr, 360.0)
	var until_autumn: float = fposmod(198.0 - d_yr, 360.0)
	return {
		"active": false,
		"kind": "",
		"label": "Off-Season (Standing Cairns & Bare Lodge-Frames)",
		"day_in_moot": 0,
		"days_total": 10,
		"days_until_next": int(ceil(minf(until_vernal, until_autumn))),
	}


func format_jamtokku_date(day_val: float, hour_val: float) -> String:
	if sky_model == null:
		return "Day %.0f · %02d:%02d" % [day_val, int(floorf(hour_val)) % 24, int(floorf(fposmod(hour_val, 1.0) * 60.0))]
	var d_rec: Dictionary = sky_model.call("sky_date", day_val, hour_val) as Dictionary
	var hh: int = int(floorf(fposmod(hour_val, 24.0)))
	var mm: int = int(floorf(fposmod(hour_val, 1.0) * 60.0))
	return "%s · %s (Count %d/91 · %02d:%02d)" % [
		str(d_rec.get("name", "Van Sandē")),
		str(d_rec.get("text", "17 Ceppatampar")),
		int(d_rec.get("count", 1)),
		hh,
		mm,
	]


static func _phase_word(lit_f: float) -> String:
	if lit_f < 0.06:
		return "New"
	elif lit_f < 0.36:
		return "Crescent"
	elif lit_f < 0.64:
		return "Quarter"
	elif lit_f < 0.92:
		return "Gibbous"
	return "Full"


func get_visible_moons_report(sky_state: Dictionary) -> Dictionary:
	# Computes real-time sky coordinates, phase %, transit/occultation state, and optimal telescope framing
	# for every one of Krator's 6 Moons currently in view from Skywatch!
	var visible_list: Array = []
	var occulted_list: Array = []
	var below_list: Array = []
	if sky_state.is_empty():
		return {"visible": visible_list, "occulted": occulted_list, "below": below_list, "aim_dir": Vector3(0.8, 0.4, -0.4).normalized(), "fov_deg": 18.0, "summary": "Sky state initializing"}

	var gd: Vector3 = (sky_state.get("giantDir", Vector3(0.8, 0.42, -0.36)) as Vector3).normalized()
	var s_dict: Dictionary = sky_model.get("S") as Dictionary if sky_model != null else {}
	var g_cfg: Dictionary = s_dict.get("giant", {}) as Dictionary
	var giant_rad_deg: float = float(g_cfg.get("diaDeg", 16.0)) * 0.5

	var cluster_dirs: Array[Vector3] = [gd]
	var moons_arr: Array = sky_state.get("moons", []) as Array

	for mv: Variant in moons_arr:
		var md: Dictionary = mv as Dictionary
		var key_n: String = str(md.get("name", "")).to_lower()
		var lore_d: Dictionary = MOON_LORE.get(key_n, {"jamtokku": key_n.capitalize(), "english": key_n.capitalize(), "rank": "Moon"}) as Dictionary
		var mdir: Vector3 = (md.get("dir", gd) as Vector3).normalized()
		var aa: Vector2 = dir_to_az_alt(mdir)
		var lit_f: float = float(md.get("lit", 0.5))
		var lit_pct: int = int(round(lit_f * 100.0))
		var is_front: bool = int(md.get("front", 0)) == 1
		var sep_g_deg: float = rad_to_deg(acos(clampf(mdir.dot(gd), -1.0, 1.0)))
		var is_occulted: bool = (not is_front) and (sep_g_deg < giant_rad_deg * 0.94)
		var is_transit: bool = is_front and (sep_g_deg < giant_rad_deg * 1.02)

		var status_s: String = _phase_word(lit_f)
		if is_transit:
			status_s = "TRANSITING GIANT"
		elif is_occulted:
			status_s = "Occulted Behind Giant"
		elif aa.y <= 0.5:
			status_s = "Below Horizon"

		var entry: Dictionary = {
			"key": key_n,
			"jamtokku": str(lore_d["jamtokku"]),
			"english": str(lore_d["english"]),
			"rank": str(lore_d["rank"]),
			"dir": mdir,
			"az_deg": aa.x,
			"alt_deg": aa.y,
			"lit": lit_f,
			"lit_pct": lit_pct,
			"phase_word": _phase_word(lit_f),
			"status": status_s,
			"in_transit": is_transit,
			"occulted": is_occulted,
			"along_deg": float(md.get("along", 0.0)),
			"radius_deg": float(md.get("radiusDeg", 0.12)),
			"dist_km": float(md.get("distKm", 300000.0)),
		}

		if aa.y <= 0.5:
			below_list.append(entry)
		elif is_occulted:
			occulted_list.append(entry)
		else:
			visible_list.append(entry)
			# Cluster framing centers between the Giant & the 5 ring-system moons (`sep < 40°`); Trojan `Kampaniyan` (`60°`) gets a rim pointer or its own button!
			if sep_g_deg < 40.0:
				cluster_dirs.append(mdir)

	# Geometric midpoint between the two most separated bodies in the ring cluster so ALL ring moons fit inside the circular bezel!
	var ext_a: Vector3 = gd
	var ext_b: Vector3 = gd
	var max_pair_sep: float = -1.0
	for i_c: int in cluster_dirs.size():
		for j_c: int in range(i_c, cluster_dirs.size()):
			var pair_s: float = rad_to_deg(acos(clampf(cluster_dirs[i_c].dot(cluster_dirs[j_c]), -1.0, 1.0)))
			if pair_s > max_pair_sep:
				max_pair_sep = pair_s
				ext_a = cluster_dirs[i_c]
				ext_b = cluster_dirs[j_c]
	var aim_d: Vector3 = (ext_a + ext_b).normalized()
	var max_half_ang: float = giant_rad_deg
	for cd_v: Vector3 in cluster_dirs:
		var pad_deg: float = giant_rad_deg * 0.85 if cd_v.distance_squared_to(gd) < 1e-5 else 2.2
		var ang_d: float = rad_to_deg(acos(clampf(aim_d.dot(cd_v), -1.0, 1.0))) + pad_deg
		max_half_ang = maxf(max_half_ang, ang_d)
	var rec_fov: float = clampf(max_half_ang / 0.36, 20.0, 48.0)

	var names_vis := PackedStringArray()
	for ve_v: Variant in visible_list:
		var ve: Dictionary = ve_v as Dictionary
		var tag_s: String = "%s (%d%%%s)" % [str(ve["jamtokku"]), int(ve["lit_pct"]), "·Transit!" if bool(ve["in_transit"]) else ""]
		names_vis.append(tag_s)

	var sum_txt: String = "%d/6 Moons in View: %s" % [
		visible_list.size(),
		", ".join(names_vis) if not names_vis.is_empty() else "None above horizon",
	]
	if not occulted_list.is_empty():
		var occ_names := PackedStringArray()
		for oe_v: Variant in occulted_list:
			occ_names.append(str((oe_v as Dictionary)["jamtokku"]))
		sum_txt += "  |  Behind Giant: " + ", ".join(occ_names)

	return {
		"visible": visible_list,
		"occulted": occulted_list,
		"below": below_list,
		"aim_dir": aim_d,
		"fov_deg": rec_fov,
		"summary": sum_txt,
	}


func get_minaret_blueprint_specs() -> Array:
	# Each of the 7 Helical Observation-Minarets stands on a radial cliff pinnacle along its celestial azimuth,
	# with minimum angular spacing enforced so every skybridge & pinnacle has a clean, dramatic silhouette!
	var g_al: Dictionary = alignments["giant"] as Dictionary
	var m_al: Dictionary = alignments["moons"] as Dictionary
	var ws_al: Dictionary = alignments["winter_solstice"] as Dictionary
	var ss_al: Dictionary = alignments["summer_solstice"] as Dictionary
	var p_al: Dictionary = alignments["pole"] as Dictionary
	var cl_al: Dictionary = alignments["cluster"] as Dictionary
	var ec_al: Dictionary = alignments["eclipse"] as Dictionary

	# All 7 Helical Observation-Minarets stand on dramatic outlying red-rock Pinnacles (`spur_r = 114..120 m`)
	# ringing the broad Natural Mesa (`y = +28.0 m`), connected directly to the natural Mesa Rim by arched stone Skybridges!
	var raw_specs: Array = [
		{
			"id": "minaret_pole",
			"name": "Minaret of the Outer-Wall & Pole",
			"priest_order": "Vigil of the Axial Star",
			"target_kind": "pole",
			"align": p_al,
			"spur_az": 14.0, # NNE Great Outer-Wall 321 km window & North Watch!
			"spur_r": 115.0,
			"base_y": 29.0,
			"terrace_y": 28.0,
			"shaft_h": 31.0,
			"dome_mat": "domeSlate",
			"shaft_pat": "shaft_tracery",
		},
		{
			"id": "minaret_giant",
			"name": "Minaret of the Ringed Sovereign",
			"priest_order": "Order of the Ephemeris — Ring-Watchers",
			"target_kind": "giant",
			"align": g_al,
			"spur_az": 62.0, # ENE straight toward Ringed Gas Giant!
			"spur_r": 118.0,
			"base_y": 30.0,
			"terrace_y": 28.0,
			"shaft_h": 32.0,
			"dome_mat": "domeGold",
			"shaft_pat": "shaft_spiral",
		},
		{
			"id": "minaret_moons",
			"name": "Minaret of the Six Moons",
			"priest_order": "Lunar Synod — Synodical Clerks",
			"target_kind": "moons",
			"align": m_al,
			"spur_az": 112.0, # ESE Ring-Plane Lunar Rising Scarp!
			"spur_r": 118.0,
			"base_y": 28.5,
			"terrace_y": 28.0,
			"shaft_h": 29.0,
			"dome_mat": "verdigris",
			"shaft_pat": "shaft_chevron",
		},
		{
			"id": "minaret_summer_solstice",
			"name": "Minaret of the Solstice Dawn",
			"priest_order": "Heralds of the First Ray",
			"target_kind": "summer_solstice",
			"align": ss_al,
			"spur_az": 140.0, # SE Highland Scarp Sunrise!
			"spur_r": 114.0,
			"base_y": 26.5,
			"terrace_y": 28.0,
			"shaft_h": 27.0,
			"dome_mat": "domeGold",
			"shaft_pat": "shaft_fleur",
		},
		{
			"id": "minaret_eclipse",
			"name": "Minaret of the Royal Syzygy",
			"priest_order": "Augurs of the Shadowed Crown",
			"target_kind": "eclipse",
			"align": ec_al,
			"spur_az": 216.0, # SSW Royal Jimjam Relay Axis (`202.2°`) & Southern Meridian!
			"spur_r": 114.0,
			"base_y": 26.5,
			"terrace_y": 28.0,
			"shaft_h": 26.0,
			"dome_mat": "domeGold",
			"shaft_pat": "shaft_chevron",
		},
		{
			"id": "minaret_winter_solstice",
			"name": "Minaret of the Setting Solstice",
			"priest_order": "Keepers of the Turning Year",
			"target_kind": "winter_solstice",
			"align": ws_al,
			"spur_az": 248.0, # WSW Solstice Sunset Axis!
			"spur_r": 116.0,
			"base_y": 28.0,
			"terrace_y": 28.0,
			"shaft_h": 28.0,
			"dome_mat": "domeTerracotta",
			"shaft_pat": "shaft_diamond",
		},
		{
			"id": "minaret_cluster",
			"name": "Minaret of the Deep Nebula",
			"priest_order": "Chartists of the Outer Sphere",
			"target_kind": "cluster",
			"align": cl_al,
			"spur_az": 308.0, # NW Deep Nebula Transit!
			"spur_r": 115.0,
			"base_y": 29.0,
			"terrace_y": 28.0,
			"shaft_h": 29.0,
			"dome_mat": "verdigris",
			"shaft_pat": "shaft_spiral",
		},
	]

	for sp_v: Variant in raw_specs:
		var sp: Dictionary = sp_v as Dictionary
		var saz: float = float(sp["spur_az"])
		var sr: float = float(sp["spur_r"])
		var ty: float = float(sp["terrace_y"])
		var sxz: Vector2 = xz_at_az(saz, sr)
		var dir_unit: Vector2 = xz_at_az(saz, 1.0)
		var ang_xz: float = atan2(dir_unit.y, dir_unit.x)
		var south_tuck: float = pow(maxf(0.0, sin(ang_xz)), 1.6) * 11.5
		var lobes: float = 2.8 * cos(ang_xz * 4.0) + 1.4 * cos(ang_xz * 2.0) + 1.1 * sin(ang_xz * 5.0 - 0.4)
		var rim_r: float = (64.5 - south_tuck + lobes) - 2.2
		sp["terrace_r"] = rim_r
		var b_xz: Vector2 = xz_at_az(saz, rim_r)
		sp["spur_xz"] = sxz
		sp["bridge_from"] = Vector3(b_xz.x, ty + 0.15, b_xz.y)

	return raw_specs


func build_sightlines_node(parent: Node3D) -> void:
	sightlines_root = Node3D.new()
	sightlines_root.name = "CelestialSightlines"
	sightlines_root.visible = sightlines_visible
	parent.add_child(sightlines_root)

	sightlines_mesh = ImmediateMesh.new()
	sightlines_mi = MeshInstance3D.new()
	sightlines_mi.name = "SightlineRays"
	sightlines_mi.mesh = sightlines_mesh
	sightlines_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.no_depth_test = false
	sightlines_mi.material_override = mat
	sightlines_root.add_child(sightlines_mi)


func resolve_live_target_dir(kind: String, sky_state: Dictionary) -> Dictionary:
	if sky_state.is_empty():
		var fb: Dictionary = alignments.get(kind, alignments.get("giant", {})) as Dictionary
		return {"dir": fb.get("dir", Vector3(0.0, 0.6, -0.8)), "desc": str(fb.get("label", kind))}

	if kind == "visible_moons":
		var rep_vm: Dictionary = get_visible_moons_report(sky_state)
		return {"dir": rep_vm["aim_dir"] as Vector3, "desc": str(rep_vm["summary"]), "fov_deg": float(rep_vm["fov_deg"])}
	elif MOON_LORE.has(kind):
		var s_dict_m: Dictionary = sky_model.get("S") as Dictionary if sky_model != null else {}
		var g_cfg_m: Dictionary = s_dict_m.get("giant", {}) as Dictionary
		var g_rad_m: float = float(g_cfg_m.get("diaDeg", 30.0)) * 0.5
		var moons_sp: Array = sky_state.get("moons", []) as Array
		for mv_s: Variant in moons_sp:
			var md_s: Dictionary = mv_s as Dictionary
			if str(md_s.get("name", "")).to_lower() == kind:
				var d_sp: Vector3 = (md_s["dir"] as Vector3).normalized()
				var mlore: Dictionary = MOON_LORE[kind] as Dictionary
				var lit_p: int = int(round(float(md_s.get("lit", 0.5)) * 100.0))
				var gd_s: Vector3 = (sky_state.get("giantDir", d_sp) as Vector3).normalized()
				var sep_s: float = rad_to_deg(acos(clampf(d_sp.dot(gd_s), -1.0, 1.0)))
				var note_s: String = ""
				if int(md_s.get("front", 0)) == 1 and sep_s < g_rad_m * 1.02:
					note_s = " · TRANSITING GIANT'S FACE!"
				elif int(md_s.get("front", 1)) == 0 and sep_s < g_rad_m * 0.96:
					note_s = " · OCCULTED BEHIND GIANT"
				var m_rad_deg: float = float(md_s.get("radiusDeg", 0.35))
				var m_fov: float = 2.0 if kind == "four-day" else clampf(m_rad_deg * 4.2, 1.8, 5.5)
				return {
					"dir": d_sp,
					"desc": "%s (%s) — %d%% illuminated (%s, %.0f km)%s" % [
						str(mlore["jamtokku"]), str(mlore["english"]), lit_p, _phase_word(float(md_s.get("lit", 0.5))),
						float(md_s.get("distKm", 0.0)), note_s
					],
					"fov_deg": m_fov,
				}
	elif PLANET_BY_KEY.has(kind):
		var p_idx: int = int(PLANET_BY_KEY[kind])
		var p_list: Array = last_planets_state if not last_planets_state.is_empty() else compute_planets_state(floorf(float(sky_state.get("t", 0.0))), fposmod(float(sky_state.get("t", 0.0)), 1.0) * 24.0)
		if p_idx >= 0 and p_idx < p_list.size():
			var pr: Dictionary = p_list[p_idx] as Dictionary
			var p_dir: Vector3 = pr["dir"] as Vector3
			var p_fov: float = float(pr["fov_deg"])
			# If targeting Rust (`1`) or Cinder (`2`), center smoothly between the double-planet pair so BOTH worlds frame together!
			var extra_note: String = ""
			if (kind == "rust" or kind == "cinder") and p_list.size() > 2:
				var r_d: Vector3 = (p_list[1] as Dictionary)["dir"] as Vector3
				var c_d: Vector3 = (p_list[2] as Dictionary)["dir"] as Vector3
				p_dir = (r_d * 0.62 + c_d * 0.38).normalized()
				var sep_arcmin: float = rad_to_deg(acos(clampf(r_d.dot(c_d), -1.0, 1.0))) * 60.0
				extra_note = " · Double Planet split %.1f'" % sep_arcmin
			return {
				"dir": p_dir,
				"desc": "Planet %s (%s) — %d%% illuminated (%.2f AU, %s)%s" % [
					str(pr["jamtokku"]), str(pr["english"]), int(pr["lit_pct"]),
					float(pr["dist_au"]), str(pr["rank"]), extra_note
				],
				"fov_deg": p_fov,
			}
	if kind == "giant":
		var gd: Vector3 = (sky_state.get("giantDir", Vector3(0.0, 0.5, 0.8)) as Vector3).normalized()
		var g_lit: int = int(round(float(sky_state.get("giantLit", 0.5)) * 100.0))
		return {"dir": gd, "desc": "Ringed Sovereign (%d%% illuminated, ring tilt %+.1f°)" % [g_lit, float(sky_state.get("ringOpen", 0.0))], "fov_deg": 28.0}
	elif kind == "moons":
		var moons_arr: Array = sky_state.get("moons", []) as Array
		var best_m: Dictionary = {}
		var best_y: float = -2.0
		for mv: Variant in moons_arr:
			var md: Dictionary = mv as Dictionary
			var mdir: Vector3 = md["dir"] as Vector3
			if mdir.y > best_y:
				best_y = mdir.y
				best_m = md
		if not best_m.is_empty():
			var d_m: Vector3 = (best_m["dir"] as Vector3).normalized()
			var mname: String = str(best_m.get("name", "companion")).capitalize()
			var mlit: int = int(round(float(best_m.get("lit", 0.5)) * 100.0))
			return {"dir": d_m, "desc": "Moon %s (%d%% phase, %.0f km)" % [mname, mlit, float(best_m.get("distKm", 0.0))], "fov_deg": 8.0}
	elif kind == "winter_solstice" or kind == "summer_solstice" or kind == "eclipse" or kind == "sun":
		var sd: Vector3 = (sky_state.get("sunDir", Vector3(0.0, 0.4, -0.9)) as Vector3).normalized()
		var ecl: float = float(sky_state.get("eclipse", 0.0))
		if ecl > 0.01:
			return {"dir": sd, "desc": "Solar-Giant Syzygy (%d%% eclipsed!)" % int(round(ecl * 100.0)), "fov_deg": 35.0}
		if sd.y > -0.02 and live_tracking and kind == "eclipse":
			return {"dir": sd, "desc": "Solar Disc (Alt %+.1f°)" % float(sky_state.get("sunAlt", 0.0))}
		var al_s: Dictionary = alignments.get(kind, alignments["winter_solstice"]) as Dictionary
		return {"dir": al_s["dir"] as Vector3, "desc": str(al_s.get("label", "Solstice Axis"))}
	elif kind == "pole":
		var pd0: Vector3 = (sky_state.get("pole", Vector3(0.0, 0.6, -0.8)) as Vector3).normalized()
		var pd: Vector3 = pd0 if pd0.y >= 0.0 else -pd0
		return {"dir": pd, "desc": "Celestial Pole (LST %.1fh)" % (rad_to_deg(float(sky_state.get("lst", 0.0))) / 15.0)}
	elif kind == "cluster":
		var cd: Vector3 = (sky_state.get("clusterDir", Vector3(-0.5, 0.6, -0.6)) as Vector3).normalized()
		if cd.y > 0.05:
			return {"dir": cd, "desc": "Great Star Cluster & Planetary Nebula"}
		var al_c: Dictionary = alignments["cluster"] as Dictionary
		return {"dir": al_c["dir"] as Vector3, "desc": "Great Star Cluster Culmination Axis"}

	var def_al: Dictionary = alignments.get("giant", {}) as Dictionary
	return {"dir": def_al.get("dir", Vector3(0.0, 0.6, 0.8)), "desc": "Celestial Meridian"}


func tick_wind_and_orrery(sky_state: Dictionary, clock_sec: float, wind_speed: float = 1.0) -> void:
	for wa_v: Variant in wind_astrolabes:
		var wa: Dictionary = wa_v as Dictionary
		var spd: float = float(wa.get("speed", 1.0)) * maxf(0.45, wind_speed)
		var ph: float = float(wa.get("phase", 0.0))
		var w_a: Node3D = wa.get("wheel_a", null) as Node3D
		var w_b: Node3D = wa.get("wheel_b", null) as Node3D
		var v_p: Node3D = wa.get("vane_pivot", null) as Node3D
		if w_a != null:
			w_a.rotation.z = clock_sec * spd + ph
		if w_b != null:
			w_b.rotation.x = -clock_sec * spd * 0.72 + ph * 1.3
		if v_p != null:
			v_p.rotation.y = sin(clock_sec * 0.35 + ph) * 0.28

	if not orrery_rig.is_empty() and not sky_state.is_empty():
		var lst_val: float = float(sky_state.get("lst", 0.0))
		var t_days: float = float(sky_state.get("t", 0.0))
		var outer_r: Node3D = orrery_rig.get("outer_ring", null) as Node3D
		var eq_g: Node3D = orrery_rig.get("eq_gimbal", null) as Node3D
		var eq_r: Node3D = orrery_rig.get("eq_ring", null) as Node3D
		var g_arm: Node3D = orrery_rig.get("giant_arm", null) as Node3D
		var g_body: Node3D = orrery_rig.get("giant_body", null) as Node3D
		var k_arm: Node3D = orrery_rig.get("krator_arm", null) as Node3D
		var sun_orb: Node3D = orrery_rig.get("sun_orb", null) as Node3D

		if sun_orb != null:
			sun_orb.rotation.y = clock_sec * 0.35
		if outer_r != null:
			outer_r.rotation.y = lst_val * 0.5 + clock_sec * 0.08
		if eq_g != null:
			# Tilts around the ±X brass trunnion axles anchored into `outer_ring`!
			eq_g.rotation.x = deg_to_rad(23.4) + sin(clock_sec * 0.22) * 0.05
			if eq_r != null:
				eq_r.rotation.y = -clock_sec * 0.11
		elif eq_r != null:
			eq_r.rotation.z = deg_to_rad(23.4) + sin(clock_sec * 0.22) * 0.05
			eq_r.rotation.y = -clock_sec * 0.11
		if g_arm != null:
			g_arm.rotation.y = TAU * fmod(t_days / 360.0, 1.0) + clock_sec * 0.05
		if g_body != null:
			g_body.rotation.y = float(sky_state.get("spin", 0.0)) + clock_sec * 0.25
		if k_arm != null:
			k_arm.rotation.y = lst_val + clock_sec * 0.18

		var m_pivs: Array = orrery_rig.get("moon_pivots", []) as Array
		var moons_st: Array = sky_state.get("moons", []) as Array
		for mi: int in mini(m_pivs.size(), moons_st.size()):
			var mp: Node3D = m_pivs[mi] as Node3D
			var md: Dictionary = moons_st[mi] as Dictionary
			if mp != null:
				var along_rad: float = deg_to_rad(float(md.get("along", 0.0)))
				mp.rotation.y = along_rad + clock_sec * (0.14 + float(mi) * 0.05)


func update_all(sky_state: Dictionary, clock_sec: float, wind_speed: float = 1.0) -> void:
	tick_wind_and_orrery(sky_state, clock_sec, wind_speed)

	for tel_v: Variant in telescopes:
		var tel: Dictionary = tel_v as Dictionary
		var tkind: String = str(tel.get("target_kind", "giant"))
		var res_t: Dictionary = resolve_live_target_dir(tkind, sky_state)
		var tdir: Vector3 = res_t["dir"] as Vector3
		tel["live_desc"] = str(res_t["desc"])
		var aa: Vector2 = dir_to_az_alt(tdir)
		var use_az: float = aa.x
		var use_alt: float = aa.y
		var min_alt_deg: float = float(tel.get("min_alt", 8.0))
		if not live_tracking or use_alt < min_alt_deg:
			use_az = float(tel.get("default_az", aa.x))
			use_alt = maxf(float(tel.get("default_alt", 28.0)), min_alt_deg)
		use_alt = clampf(use_alt, min_alt_deg, 80.0)
		tel["current_dir"] = az_alt_to_dir(use_az, use_alt)

		var dpiv: Node3D = tel.get("dome_pivot", null) as Node3D
		var bpiv: Node3D = tel.get("barrel_pivot", null) as Node3D
		if dpiv != null:
			dpiv.rotation.y = -deg_to_rad(use_az)
		if bpiv != null:
			bpiv.rotation.x = deg_to_rad(use_alt)

	for min_v: Variant in minarets:
		var mrec: Dictionary = min_v as Dictionary
		var mkind: String = str(mrec.get("target_kind", "giant"))
		var fixed_dir: Vector3 = mrec.get("align_dir", Vector3(0.0, 0.5, -0.8)) as Vector3
		var res_m: Dictionary = resolve_live_target_dir(mkind, sky_state)
		mrec["live_desc"] = str(res_m["desc"])
		var aim_d: Vector3 = fixed_dir
		if live_tracking and (mkind == "moons" or mkind == "giant"):
			var cand_d: Vector3 = res_m["dir"] as Vector3
			if cand_d.y > 0.05:
				aim_d = cand_d
		mrec["current_dir"] = aim_d
		var maa: Vector2 = dir_to_az_alt(aim_d)
		var apiv: Node3D = mrec.get("alidade_pivot", null) as Node3D
		var atube: Node3D = mrec.get("alidade_tube", null) as Node3D
		if apiv != null:
			apiv.rotation.y = -deg_to_rad(maa.x)
		if atube != null:
			atube.rotation.x = deg_to_rad(clampf(maa.y, 2.0, 82.0))

	if sightlines_visible and sightlines_mesh != null:
		_redraw_sightlines()


func _redraw_sightlines() -> void:
	sightlines_mesh.clear_surfaces()
	sightlines_mesh.surface_begin(Mesh.PRIMITIVE_LINES)

	for tel_v: Variant in telescopes:
		var tel: Dictionary = tel_v as Dictionary
		var ep: Node3D = tel.get("eyepiece_node", null) as Node3D
		if ep == null:
			continue
		var p0: Vector3 = ep.global_position
		var d: Vector3 = (tel.get("current_dir", Vector3(0.0, 0.6, -0.8)) as Vector3).normalized()
		sightlines_mesh.surface_set_color(Color(1.0, 0.84, 0.36, 0.88))
		sightlines_mesh.surface_add_vertex(p0)
		sightlines_mesh.surface_set_color(Color(1.0, 0.84, 0.36, 0.0))
		sightlines_mesh.surface_add_vertex(p0 + d * 1200.0)

	for min_v: Variant in minarets:
		var mrec: Dictionary = min_v as Dictionary
		var ep2: Node3D = mrec.get("eyepiece_node", null) as Node3D
		if ep2 == null:
			continue
		var p1: Vector3 = ep2.global_position
		var d2: Vector3 = (mrec.get("current_dir", Vector3(0.0, 0.5, -0.8)) as Vector3).normalized()
		var k: String = str(mrec.get("target_kind", ""))
		var col := Color(0.45, 0.92, 1.0, 0.85)
		if k.contains("solstice") or k == "eclipse":
			col = Color(1.0, 0.64, 0.22, 0.90)
		elif k == "giant":
			col = Color(0.95, 0.78, 1.0, 0.88)
		sightlines_mesh.surface_set_color(col)
		sightlines_mesh.surface_add_vertex(p1)
		sightlines_mesh.surface_set_color(Color(col.r, col.g, col.b, 0.0))
		sightlines_mesh.surface_add_vertex(p1 + d2 * 1100.0)

	sightlines_mesh.surface_end()


# ---------------------------------------------------------------------------
# Keplerian Ephemeris Solver for Krator's 7 Sister Planets (`orrery3d.js` + `SKY-PLAN.md` §11.2)
# ---------------------------------------------------------------------------
static func _kepler_heliocentric_au(spec: Dictionary, t_days: float, year_d: float) -> Vector3:
	var a: float = float(spec["a"])
	var e: float = float(spec["e"])
	var inc: float = float(spec["i"]) * DEG
	var m0: float = float(spec["M0"])
	var w_arg: float = float(spec["w"])
	var node_o: float = float(spec["O"])
	var per_d: float = year_d * pow(a, 1.5)
	var mean_m: float = m0 + TAU * t_days / per_d
	var ecc_e: float = mean_m
	for _it: int in range(8):
		ecc_e -= (ecc_e - e * sin(ecc_e) - mean_m) / maxf(1e-5, 1.0 - e * cos(ecc_e))
	var x_orb: float = cos(ecc_e) - e
	var y_orb: float = sqrt(maxf(0.0, 1.0 - e * e)) * sin(ecc_e)
	var r_au: float = a * sqrt(x_orb * x_orb + y_orb * y_orb)
	var u: float = atan2(y_orb, x_orb) + w_arg
	# Heliocentric ecliptic coordinates (XY = Giant's orbital plane, Z = North ecliptic pole)
	var vx0: float = r_au * cos(u)
	var vy0: float = r_au * sin(u) * cos(inc)
	var vz0: float = r_au * sin(u) * sin(inc)
	var co: float = cos(node_o)
	var so: float = sin(node_o)
	return Vector3(vx0 * co - vy0 * so, vx0 * so + vy0 * co, vz0)


func compute_planets_state(day: float, hour: float) -> Array:
	var out: Array = []
	if sky_model == null:
		return out
	var s_dict: Dictionary = sky_model.get("S") as Dictionary
	var year_d: float = float(s_dict.get("yearD", 365.0))
	var tilt_rad: float = float(s_dict.get("tilt", 23.0)) * DEG
	var start_d: float = float(s_dict.get("startDay", 0.0))
	var sol_d: float = float(s_dict.get("solsticeDay", 90.0))
	var t: float = day + hour / 24.0
	var yd: float = start_d + t
	var phi: float = float(site.get("latitude", -38.0)) * DEG

	# Sun's geocentric ecliptic longitude `l_sun` (`sky_model.gd` line 111) -> Giant's heliocentric position `P_G = (-cos l, -sin l, 0)`!
	var l_sun: float = (270.0 + 360.0 * (yd - sol_d) / year_d) * DEG
	var ce: float = cos(tilt_rad)
	var se: float = sin(tilt_rad)
	var ra_sun: float = atan2(ce * sin(l_sun), cos(l_sun))
	var h_ang: float = 15.0 * (hour - 12.0) * DEG
	var lst: float = h_ang + ra_sun

	var c1 := Vector3(0.0, cos(phi), sin(phi))
	var c2 := Vector3(1.0, 0.0, 0.0)
	var c3 := Vector3(0.0, sin(phi), -cos(phi))
	if sky_model.has_method("world_hd"):
		c1 = sky_model.call("world_hd", 0.0, 0.0, phi) as Vector3
		c2 = sky_model.call("world_hd", -PI * 0.5, 0.0, phi) as Vector3
		c3 = sky_model.call("world_hd", 0.0, PI * 0.5, phi) as Vector3
	var cl: float = cos(lst)
	var sl: float = sin(lst)
	var wx: Vector3 = c1 * cl - c2 * sl
	var wy: Vector3 = c1 * sl + c2 * cl
	var wz: Vector3 = c3

	var p_giant_hel := Vector3(-cos(l_sun), -sin(l_sun), 0.0)
	var rust_bary_hel: Vector3 = _kepler_heliocentric_au(PLANET_SPECS[1] as Dictionary, t, year_d)
	# Rust & Cinder circle their common barycentre every 14.0 days, 400,000 km apart (`q = 0.9 / 4.3`)!
	var u_bin: float = TAU * t / 14.0
	var sep_au: float = 400000.0 / 149597870.0
	var bin_off := Vector3(cos(u_bin), sin(u_bin), 0.10 * sin(u_bin)) * sep_au
	var q_share: float = 0.9 / 4.3

	for pi: int in PLANET_SPECS.size():
		var sp: Dictionary = PLANET_SPECS[pi] as Dictionary
		var p_hel: Vector3
		if pi == 1:
			p_hel = rust_bary_hel - bin_off * q_share
		elif pi == 2:
			p_hel = rust_bary_hel + bin_off * (1.0 - q_share)
		else:
			p_hel = _kepler_heliocentric_au(sp, t, year_d)

		var rel_ecl: Vector3 = p_hel - p_giant_hel
		var dist_au: float = maxf(0.05, rel_ecl.length())
		var eq_rel := Vector3(rel_ecl.x, rel_ecl.y * ce - rel_ecl.z * se, rel_ecl.y * se + rel_ecl.z * ce).normalized()
		var w_dir: Vector3 = (wx * eq_rel.x + wy * eq_rel.y + wz * eq_rel.z).normalized()

		var to_sun_ecl: Vector3 = (-p_hel).normalized()
		var eq_sun := Vector3(to_sun_ecl.x, to_sun_ecl.y * ce - to_sun_ecl.z * se, to_sun_ecl.y * se + to_sun_ecl.z * ce).normalized()
		var w_light: Vector3 = (wx * eq_sun.x + wy * eq_sun.y + wz * eq_sun.z).normalized()

		var cos_ph: float = to_sun_ecl.dot((-rel_ecl).normalized())
		var lit_f: float = clampf(0.5 * (1.0 + cos_ph), 0.0, 1.0)
		var aa: Vector2 = dir_to_az_alt(w_dir)

		# Keep Rust & Cinder telescopic radii cleanly smaller than half their live angular separation so they NEVER overlap!
		var tel_r: float = float(sp["tel_r"])
		if pi == 1 or pi == 2:
			var live_sep_rad: float = sep_au / dist_au
			var r_rust_dyn: float = clampf(live_sep_rad * 0.34, 0.0010, 0.0024)
			tel_r = r_rust_dyn if pi == 1 else (r_rust_dyn * (6100.0 / 9500.0))

		out.append({
			"idx": pi,
			"key": str(sp["key"]),
			"jamtokku": str(sp["jamtokku"]),
			"english": str(sp["english"]),
			"rank": str(sp["rank"]),
			"dir": w_dir,
			"light": w_light,
			"az_deg": aa.x,
			"alt_deg": aa.y,
			"dist_au": dist_au,
			"lit": lit_f,
			"lit_pct": int(round(lit_f * 100.0)),
			"phase_word": _phase_word(lit_f),
			"mag_w": float(sp["mag_w"]),
			"tel_rad": tel_r,
			"phys_rad": float(sp["R"]) / (dist_au * 149597870.0),
			"fov_deg": float(sp["fov"]),
		})
	last_planets_state = out
	return out


func solve_best_moon_hour(mkey: String, day: float, pref_hour: float = 22.5) -> float:
	# Every moon sweeps >= 270° around Skywatch's sky each 24 h day! Find the clearest unocculted dark-night transit on `day`!
	if not MOON_LORE.has(mkey) or sky_model == null:
		return pref_hour
	var s_dict: Dictionary = sky_model.get("S") as Dictionary
	var g_cfg: Dictionary = s_dict.get("giant", {}) as Dictionary
	var g_rad_deg: float = float(g_cfg.get("diaDeg", 30.0)) * 0.5
	var best_h: float = pref_hour
	var best_sc: float = -9999.0
	for hs: int in range(144):
		var h_try: float = float(hs) / 6.0
		var st_t: Dictionary = sky_model.call("sky_state", site, h_try, day) as Dictionary
		var sun_alt: float = float(st_t.get("sunAlt", 0.0))
		var gd: Vector3 = (st_t.get("giantDir", Vector3(0.8, 0.4, -0.3)) as Vector3).normalized()
		for mv: Variant in (st_t.get("moons", []) as Array):
			var md: Dictionary = mv as Dictionary
			if str(md.get("name", "")).to_lower() != mkey:
				continue
			var mdir: Vector3 = (md["dir"] as Vector3).normalized()
			var m_alt: float = rad_to_deg(asin(clampf(mdir.y, -1.0, 1.0)))
			if m_alt < 8.0:
				break
			var is_front: bool = int(md.get("front", 0)) == 1
			var sep_g: float = rad_to_deg(acos(clampf(mdir.dot(gd), -1.0, 1.0)))
			# Avoid occultation behind Giant (`not is_front`) AND ring-glare overlap (`sep_g < 17.5°` when behind)
			if (not is_front) and sep_g < g_rad_deg * 1.15:
				break
			var lit_f: float = float(md.get("lit", 0.5))
			var dark_sc: float = 45.0 if sun_alt < -9.0 else (15.0 if sun_alt < -2.0 else -60.0)
			var sc: float = m_alt * 1.1 + lit_f * 28.0 + dark_sc
			if sc > best_sc:
				best_sc = sc
				best_h = h_try
			break
	return best_h


func _best_planet_hour_on_day(pidx: int, day: float, max_sun_alt: float) -> Vector2:
	# Returns `Vector2(best_hour, best_alt_deg)` on `day` strictly requiring `sunAlt <= max_sun_alt` and unocculted by Giant!
	var s_dict: Dictionary = sky_model.get("S") as Dictionary
	var g_cfg: Dictionary = s_dict.get("giant", {}) as Dictionary
	var g_rad_deg: float = float(g_cfg.get("diaDeg", 30.0)) * 0.5
	var best_h: float = 21.5
	var best_alt: float = -999.0
	var best_sc: float = -9999.0
	for hs: int in range(144):
		var h_try: float = float(hs) / 6.0
		var st_t: Dictionary = sky_model.call("sky_state", site, h_try, day) as Dictionary
		var sun_alt: float = float(st_t.get("sunAlt", 0.0))
		if sun_alt > max_sun_alt:
			continue
		var pl_arr: Array = compute_planets_state(day, h_try)
		var pr: Dictionary = pl_arr[pidx] as Dictionary
		var p_alt: float = float(pr["alt_deg"])
		if p_alt < 4.5:
			continue
		var gd: Vector3 = (st_t.get("giantDir", Vector3(0.8, 0.4, -0.3)) as Vector3).normalized()
		var pdir: Vector3 = pr["dir"] as Vector3
		var sep_g: float = rad_to_deg(acos(clampf(pdir.dot(gd), -1.0, 1.0)))
		if sep_g < g_rad_deg * 1.12:
			continue
		var sc: float = p_alt - sun_alt * 0.35 + float(pr["lit"]) * 8.0
		if sc > best_sc:
			best_sc = sc
			best_h = h_try
			best_alt = p_alt
	return Vector2(best_h, best_alt)


func solve_best_planet_clock(pkey: String, cur_day: float) -> Vector2:
	# Returns `Vector2(day, hour)` where `pkey` is high & crisp against a dark starry or deep-twilight sky!
	# Keeps `cur_day` whenever `pkey` reaches >= 10° in dark/twilight on `cur_day`; if `pkey` is behind the Sun
	# (solar conjunction) on `cur_day`, steps cleanly to its nearest favorable dark-sky date!
	if not PLANET_BY_KEY.has(pkey) or sky_model == null:
		return Vector2(cur_day, 22.0)
	var pidx: int = int(PLANET_BY_KEY[pkey])
	var req_sun: float = -1.8 if pidx == 0 else (-4.5 if pidx <= 3 else -10.0)
	var min_good_alt: float = 7.5 if pidx == 0 else (11.0 if pidx <= 3 else 16.0)

	var cur_res: Vector2 = _best_planet_hour_on_day(pidx, cur_day, req_sun)
	if cur_res.y >= min_good_alt:
		return Vector2(cur_day, cur_res.x)

	var best_d: float = cur_day
	var best_h: float = cur_res.x
	var best_alt: float = cur_res.y
	for d_step: int in range(1, 30):
		for sgn_d: float in [1.0, -1.0]:
			var try_d: float = cur_day + sgn_d * float(d_step) * 6.0
			var try_res: Vector2 = _best_planet_hour_on_day(pidx, try_d, req_sun)
			if try_res.y >= min_good_alt:
				return Vector2(try_d, try_res.x)
			if try_res.y > best_alt:
				best_alt = try_res.y
				best_d = try_d
				best_h = try_res.x
	return Vector2(best_d, best_h)


func solve_best_planet_hour(pkey: String, day: float) -> float:
	return solve_best_planet_clock(pkey, day).y
