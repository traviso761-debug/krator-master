class_name HollowPhys
extends RefCounted
## Pure engine-neutral physics & surveyed Scale-Model 5.1 site definitions for
## Springhollows (*Sikwingi-Khaloyi*, `godot/krator/biome/hollow_phys.gd`),
## faithfully ported from `biomes/springhollows/src/15-springhollows-phys.js`:
##   1. Strike-aligned purple-red St. Francois rhyolite porphyry dikes (`porphyry_dike_at`)
##   2. Tlila-Wada Manning/Froude shut-in whitewater constriction & boat-lift trigger (`shutin_flow_at`)
##   3. First-magnitude 26 m3/s artesian karst mammoth-spring boil & optical clarity (`mammoth_spring_at`)
##   4. 0.75 g Mississippi-Valley-Type (MVT) celestine/calcite/galena crystal growth (`mvt_crystal_at`)
##   5. Twilight cave-mouth calcifying `tufabryum` 495 nm dusk bioluminescence (`cave_mouth_glow_at`)
##   6. 412-year Ancient defoliant Bleach-Scar caliche hardpan & strangler-front (`ecocide_scar_at`)
##   7. High purple-red porphyry Carnelian *Erythrophyll* sky-island quilt (`porphyry_relict_quilt_at`)

const KRand := preload("res://tests/rand/krand.gd")

const POLYGON_ID: String = "rmvyiyw8ucd1y"
const ENDONYM: String = "Sikwingi-Khaloyi"
const TUBE_ID: String = "tube_ozarks_15"
const TRUNK_ID: int = 9109
const TRUNK_NAME: String = "Tlila-Wada"
const AREA_KM2: float = 56684.0
const P0_ATM: float = 1.60
const SCALE_H_M: float = 8000.0
const G_KRATOR: float = 7.4
const G_EARTH: float = 9.81
const LIMESTONE_BYTE: int = 255
const ZINC_BYTE: int = 90
const AMBER_BYTE: int = 120
const CLAY_BYTE: int = 255


static func resolve_station_id(station_id: String) -> String:
	var s := station_id.strip_edges().to_lower()
	if s == "labyrinth" or s == "sp_glade":
		return "glade"
	if s.begins_with("sp_"):
		s = s.substr(3)
	if s in ["spring", "shutin", "fenestre", "glade", "porphyryrelict"]:
		return s
	return "spring"


static func sm01(e0: float, e1: float, x: float) -> float:
	if absf(e1 - e0) < 1e-9:
		return 1.0 if x >= e1 else 0.0
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func pressure_at_elev(elev_m: float = 1257.2) -> float:
	return snappedf(P0_ATM * exp(-elev_m / SCALE_H_M), 0.0001)


static func site_for(station_id: String) -> Dictionary:
	var sid := resolve_station_id(station_id)
	match sid:
		"shutin":
			return {
				"id": "shutin",
				"name": "Purple-Red Rhyolite Porphyry Shut-In Gorge & Boat-Lift Bypass",
				"region": "Sikwingi-Khaloyi / Tlila-Wada Five Shut-Ins",
				"base_elev_m": 1480.0,
				"atm": 1.33,
				"koppen": "Cfa",
				"rain_mm_yr": 1510.0,
				"temp_c": 20.5,
				"river_q_m3s": 195.0,
				"dikes": [{"cx": 0.0, "cz": 0.0, "strike_rad": 1.18, "half_width_m": 64.0}],
				"cavern": {},
				"terraces": [{"x": -155.0, "z": 112.0, "r": 56.0}, {"x": -145.0, "z": -118.0, "r": 52.0}],
				"reserves": [{"id": "site:high-ria-boatlift", "name": "Eastern Dynasty Counterweight Boat-Lift Bypass Reserve", "x": 8.0, "z": -108.0, "r": 48.0, "y": 17.5, "culture": "ria"}],
			}
		"fenestre":
			return {
				"id": "fenestre",
				"name": "Sinkhole Fern-Fenestre & Cathedral of the Red Porphyry Vein",
				"region": "Sikwingi-Khaloyi / Cav Ozarks Porphyry",
				"base_elev_m": 1257.2,
				"atm": 1.37,
				"koppen": "Cfa",
				"rain_mm_yr": 1475.0,
				"temp_c": 22.0,
				"spider_seep_01": 0.56,
				"dikes": [{"cx": 54.0, "cz": 8.0, "strike_rad": 0.46, "half_width_m": 28.0}],
				"cavern": {
					"kind": "fenestre",
					"portal": Vector2(0.0, 0.0),
					"skylight_diam_m": 18.0,
					"floor_y": -26.0,
					"sump_y": -24.85,
					"hall": Vector2(18.0, 16.0),
					"hall_rx": 56.0,
					"hall_rz": 44.0,
					"hall_h": 34.0,
					"speleo": "CALCITE",
				},
				"terraces": [],
				"reserves": [{"id": "site:high-ria-calamine-assay", "name": "High-Ria Calamine & Optical Celestine Assay Reserve", "x": -118.0, "z": -96.0, "r": 38.0, "y": 11.5, "culture": "ria"}],
			}
		"glade":
			return {
				"id": "glade",
				"name": "Cherty-Dolomite & Red-Porphyry Glade, Saffron Terraces & Bleach-Scar",
				"region": "Sikwingi-Khaloyi / Cav Ozarks Onyx & Bleach-Belt",
				"base_elev_m": 1106.8,
				"atm": 1.39,
				"koppen": "Cfa",
				"rain_mm_yr": 1380.0,
				"temp_c": 22.5,
				"spider_seep_01": 0.34,
				"years_post_cataclysm": 412,
				"dikes": [{"cx": 68.0, "cz": -42.0, "strike_rad": 0.54, "half_width_m": 48.0}],
				"bleach_scar": {"cx": -148.0, "cz": 112.0, "angle_rad": -0.52, "half_width_m": 58.0, "half_len_m": 220.0},
				"terraces": [{"x": 18.0, "z": 96.0, "r": 62.0}, {"x": 92.0, "z": 78.0, "r": 54.0}],
				"cavern": {
					"kind": "onyx",
					"portal": Vector2(-38.0, -36.0),
					"skylight_diam_m": 14.0,
					"floor_y": -14.5,
					"sump_y": -13.85,
					"hall": Vector2(-38.0, -8.0),
					"hall_rx": 36.0,
					"hall_rz": 32.0,
					"hall_h": 20.0,
					"speleo": "LIMESTONE",
				},
				"reserves": [{"id": "site:karst-arcology", "name": "Springhollows Karst-Spring Hydro-Arcology Approach Reserve", "x": 156.0, "z": -138.0, "r": 56.0, "y": 14.0, "culture": "ancient"}],
			}
		"porphyryrelict":
			return {
				"id": "porphyryrelict",
				"name": "High Red-Porphyry Carnelian Relict Knob & Inert Mist-Pylon",
				"region": "Sikwingi-Khaloyi / NE Porphyry Sky-Island",
				"base_elev_m": 2570.2,
				"atm": 1.16,
				"koppen": "Cfa",
				"rain_mm_yr": 1506.0,
				"temp_c": 14.0,
				"dikes": [{"cx": 12.0, "cz": 8.0, "strike_rad": 0.62, "half_width_m": 66.0}],
				"mist_pylon": {"x": -62.0, "z": 24.0, "pool_elev_m": 4.5, "band_m": 12.0, "state": "inert", "reach_m": 680.0},
				"cavern": {},
				"terraces": [{"x": -132.0, "z": 98.0, "r": 52.0}],
				"reserves": [{"id": "site:high-ria-porphyry-quarry", "name": "High-Ria Imperial Porphyry & Carnelian Assay Reserve", "x": -124.0, "z": -104.0, "r": 42.0, "y": 8.6, "culture": "ria"}],
			}
		_:
			return {
				"id": "spring",
				"name": "Shut-In Big Spring Resurgence & Bald-Cypress Hollow",
				"region": "Sikwingi-Khaloyi / Cav Ozarks Resurgence",
				"base_elev_m": 996.2,
				"atm": 1.41,
				"koppen": "Cfa",
				"rain_mm_yr": 1255.0,
				"temp_c": 23.0,
				"spring_q": 26.0,
				"head_drop_m": 485.0,
				"spider_seep_01": 0.24,
				"dikes": [{"cx": 195.0, "cz": 18.0, "strike_rad": 1.12, "half_width_m": 26.0}],
				"cavern": {
					"kind": "resurgence",
					"portal": Vector2(-92.0, 0.0),
					"arch_span_m": 24.0,
					"floor_y": 0.4,
					"sump_y": -5.8,
					"hall": Vector2(-148.0, 0.0),
					"hall_rx": 38.0,
					"hall_rz": 28.0,
					"hall_h": 24.0,
					"speleo": "CALCITE",
				},
				"terraces": [],
				"reserves": [{"id": "site:high-ria-springworks", "name": "High-Ria Spring-Mill & Barge Landing Reserve", "x": 88.0, "z": -78.0, "r": 42.0, "y": 8.8, "culture": "ria"}],
			}


static func porphyry_dike_at(x: float, z: float, site: Dictionary) -> Dictionary:
	var dikes: Array = site.get("dikes", [{"cx": 0.0, "cz": 0.0, "strike_rad": 0.42, "half_width_m": 64.0}])
	var wob := (KRand.fbm(x * 0.008, 0.5, z * 0.008, 2, 7411) - 0.5) * 7.5
	var best_signed := 1e9
	var best_abs := 1e9
	var best_strike := 0.42
	for dk_v: Variant in dikes:
		var dk: Dictionary = dk_v
		var st := float(dk.get("strike_rad", 0.42))
		var hw := maxf(4.0, float(dk.get("half_width_m", 64.0)))
		var dx := x - float(dk.get("cx", 0.0))
		var dz := z - float(dk.get("cz", 0.0))
		var perp := -dx * sin(st) + dz * cos(st) + wob
		var sd := absf(perp) - hw
		if sd < best_signed:
			best_signed = sd
			best_abs = absf(perp)
			best_strike = st
	var in_dike := best_signed <= 0.0
	var blend := sm01(12.0, -8.0, best_signed)
	var hardness := lerpf(0.42, 0.96, blend)
	return {
		"in_dike": in_dike,
		"signed_dist_m": best_signed,
		"center_dist_m": best_abs,
		"dike_strike_rad": best_strike,
		"rock_hardness_01": hardness,
		"strata_kind": "porphyry-dike" if in_dike else "carbonate-shelf",
	}


static func shutin_flow_at(q_m3s: float = 195.0, signed_dist_m: float = -25.0, base_slope: float = 0.0014) -> Dictionary:
	var q := clampf(q_m3s, 8.0, 900.0)
	var in_dike := signed_dist_m <= 0.0
	var sl := clampf(base_slope, 0.0002, 0.12)
	var pinch := clampf(0.78 + 0.22 * sm01(0.0, -28.0, signed_dist_m), 0.78, 1.0) if in_dike else (sm01(36.0, 0.0, signed_dist_m) * 0.55)
	var open_w := clampf(58.0 + 0.14 * q, 65.0, 115.0)
	var chute_w := clampf(12.5 + 0.032 * q, 12.0, 23.5)
	var width_m := lerpf(open_w, chute_w, pinch)
	var local_sl := lerpf(sl * 0.26, maxf(0.042, sl * 28.0), pinch)
	var manning_n := lerpf(0.038, 0.044, pinch)
	var raw_d := pow((q * manning_n) / (width_m * sqrt(local_sl)), 0.60)
	var depth_m := clampf(raw_d, 0.55, 8.5)
	var vel_ms := q / (width_m * depth_m)
	var froude := vel_ms / sqrt(G_KRATOR * depth_m)
	var whitewater := clampf(sm01(0.55, 1.25, froude) * 0.78 + pinch * 0.26, 0.0, 1.0)
	return {
		"channel_width_m": width_m,
		"depth_m": depth_m,
		"vel_ms": vel_ms,
		"froude": froude,
		"whitewater_01": whitewater,
		"lift_bypass_req": in_dike and froude >= 1.15,
	}


static func mammoth_spring_at(head_drop_m: float = 485.0, conduit_area_m2: float = 14.5, spider_seep_01: float = 0.24, air_temp_c: float = 23.0) -> Dictionary:
	var hd := clampf(head_drop_m, 10.0, 1600.0)
	var ca := clampf(conduit_area_m2, 0.5, 85.0)
	var sp := clampf(spider_seep_01, 0.0, 1.0)
	var eff_v := clampf(0.115 * sqrt(2.0 * G_KRATOR * hd) * 0.22, 0.45, 3.2)
	var q_spring := clampf(ca * eff_v, 2.0, 48.0)
	var temp_c := lerpf(17.6, 23.8, sp)
	var ca_mg_ppm := lerpf(245.0, 378.0, sp * 0.65 + sm01(150.0, 700.0, hd) * 0.35)
	var sapph_d := lerpf(8.4, 15.2, sm01(8.0, 32.0, q_spring))
	var dt := maxf(0.0, air_temp_c - temp_c)
	var mist := clampf(sm01(2.5, 11.5, dt) * (0.45 + 0.55 * sm01(8.0, 30.0, q_spring)), 0.0, 1.0)
	return {
		"q_spring_m3s": q_spring,
		"temp_c": temp_c,
		"ca_mg_ppm": ca_mg_ppm,
		"sapphire_depth_m": sapph_d,
		"mist_plume_01": mist,
	}


static func mvt_crystal_at(dike_dist_m: float = 12.0, spider_seep_01: float = 0.56, depth_below_table_m: float = 28.0) -> Dictionary:
	if depth_below_table_m < 4.0:
		return {"speleo_preset": "NONE", "max_beam_len_m": 0.0, "celestine_share_01": 0.0, "galena_zinc_01": 0.0}
	var dd := maxf(0.0, dike_dist_m)
	var sp := clampf(spider_seep_01, 0.0, 1.0)
	var contact := sm01(52.0, 6.0, dd)
	var brine := sm01(0.18, 0.45, sp)
	var mvt_active := dd < 45.0 and sp >= 0.25 and depth_below_table_m >= 14.0
	var grav_gain := G_EARTH / G_KRATOR
	var base_span := lerpf(8.2, 10.9, contact * 0.6 + brine * 0.4) if mvt_active else lerpf(1.4, 3.2, contact)
	var max_len := clampf(base_span * grav_gain, 9.5, 14.5) if mvt_active else clampf(base_span, 0.8, 3.6)
	var cel_share := clampf(0.32 + 0.54 * contact * brine, 0.0, 0.92) if mvt_active else 0.04
	var galena := clampf((float(ZINC_BYTE) / 255.0) * (0.45 + 0.55 * contact) * (0.35 + 0.65 * brine), 0.0, 1.0)
	return {
		"speleo_preset": "CALCITE" if mvt_active else "LIMESTONE",
		"max_beam_len_m": max_len,
		"celestine_share_01": cel_share,
		"galena_zinc_01": galena,
	}


static func cave_mouth_glow_at(sky_openness_01: float, spring_humidity_01: float, is_night: bool) -> Dictionary:
	var so := clampf(sky_openness_01, 0.0, 1.0)
	var hum := clampf(spring_humidity_01, 0.0, 1.0)
	var in_window := so >= 0.04 and so <= 0.42 and hum >= 0.65
	if not in_window:
		return {"tufa_accretion_mm_yr": 0.0, "bryo_cover_01": 0.0, "biolum_radiance_01": 0.0}
	var mid_fit := 1.0 - minf(1.0, absf(so - 0.19) / 0.23)
	var hum_fit := sm01(0.64, 0.92, hum)
	var cover := clampf((0.42 + 0.58 * mid_fit) * hum_fit, 0.08, 1.0)
	var tufa_mm := cover * lerpf(2.4, 9.6, hum_fit) * (0.35 if is_night else 1.0)
	var biolum := clampf(cover * (0.68 + 0.32 * mid_fit), 0.22, 1.0) if is_night else 0.0
	return {
		"tufa_accretion_mm_yr": tufa_mm,
		"bryo_cover_01": cover,
		"biolum_radiance_01": biolum,
	}


static func ecocide_scar_at(x: float, z: float, site: Dictionary) -> Dictionary:
	var years := int(site.get("years_post_cataclysm", 412))
	if not site.has("bleach_scar"):
		return {"in_bleach_belt": false, "years_post_cataclysm": years, "hardpan_01": 0.0, "strangler_front_01": 0.0}
	var scar: Dictionary = site["bleach_scar"]
	var ang := float(scar.get("angle_rad", -0.52))
	var hw := maxf(12.0, float(scar.get("half_width_m", 58.0)))
	var hl := maxf(40.0, float(scar.get("half_len_m", 220.0)))
	var dx := x - float(scar.get("cx", -148.0))
	var dz := z - float(scar.get("cz", 112.0))
	var along := dx * cos(ang) + dz * sin(ang)
	var perp := -dx * sin(ang) + dz * cos(ang)
	var abs_d := absf(perp)
	var abs_l := absf(along)
	var len_mask := sm01(hl * 1.08, hl * 0.78, abs_l)
	var in_core := abs_d <= hw * 0.76 and abs_l <= hl * 0.92
	var hardpan := clampf(sm01(hw * 1.04, hw * 0.58, abs_d) * len_mask, 0.0, 1.0)
	var edge_dist := absf(abs_d - hw * 0.88) if abs_l <= hl * 0.96 else Vector2(maxf(0.0, abs_d - hw * 0.88), abs_l - hl * 0.92).length()
	var front := clampf((1.0 - sm01(0.0, hw * 0.32, edge_dist)) * sm01(hl * 1.18, hl * 0.82, abs_l), 0.0, 1.0)
	return {
		"in_bleach_belt": in_core,
		"years_post_cataclysm": years,
		"hardpan_01": hardpan,
		"strangler_front_01": front,
	}


static func porphyry_relict_quilt_at(x: float, z: float, elev_rel_m: float, site: Dictionary) -> Dictionary:
	var dk := porphyry_dike_at(x, z, site)
	var in_dike := bool(dk["in_dike"])
	var knob_01 := clampf((elev_rel_m - 11.0) / 11.0, 0.0, 1.0) if in_dike else 0.0
	var n_patch := KRand.fbm(x * 0.015, 0.5, z * 0.015, 2, 7405)
	var red_dom := clampf(knob_01 * (0.72 + 0.42 * n_patch), 0.0, 1.0)
	var mist_pool := 0.0
	if site.has("mist_pylon"):
		var mp: Dictionary = site["mist_pylon"]
		var dm := Vector2(x - float(mp.get("x", -62.0)), z - float(mp.get("z", 24.0))).length()
		mist_pool = clampf((1.0 - sm01(14.0, 38.0, dm)) * (1.0 - sm01(3.0, 12.0, absf(elev_rel_m - float(mp.get("pool_elev_m", 4.5))))), 0.0, 1.0)
	return {
		"biosphere": "carnelian" if red_dom >= 0.46 else "earth",
		"red_dominance_01": red_dom,
		"mist_pool_01": mist_pool,
		"in_dike": in_dike,
	}


static func hazard_spec(key: String) -> Dictionary:
	match key:
		"shutin", "springhollows:shutin":
			return {
				"kind": "crush",
				"effect": "bleed",
				"danger": 0.78,
				"dose": 0.45,
				"falloff": "smooth",
				"move": {"speed": 0.35, "sink": 0.0, "slip": 0.35},
				"tell": {"colour": "#d85c68", "fx": "spray", "sound": "roar", "sign": "Tlila-Wada Porphyry Shut-In Whitewater Chute"},
			}
		"fenestre", "springhollows:fenestre":
			return {
				"kind": "fall",
				"effect": "",
				"danger": 0.85,
				"dose": 0.0,
				"falloff": "none",
				"tell": {"colour": "#e8e8e8", "fx": "edge", "sound": "", "sign": "Unfenced 18 m Sinkhole Fenestre Skylight Lip"},
			}
		"sump", "springhollows:sump":
			return {
				"kind": "drown",
				"effect": "drown",
				"danger": 0.82,
				"dose": 0.35,
				"falloff": "linear",
				"move": {"speed": 0.45, "sink": 0.25, "slip": 0.0},
				"tell": {"colour": "#1b5cd6", "fx": "", "sound": "boil", "sign": "Deep Artesian Phreatic Resurgence Throat"},
			}
		"crystal", "springhollows:crystal":
			return {
				"kind": "slip",
				"effect": "",
				"danger": 0.25,
				"dose": 0.0,
				"falloff": "none",
				"move": {"speed": 0.65, "sink": 0.0, "slip": 0.72},
				"tell": {"colour": "#b8e2ff", "fx": "sheen", "sound": "", "sign": "Condensate-Wet Celestine Megacrystal Beams"},
			}
	return {}
