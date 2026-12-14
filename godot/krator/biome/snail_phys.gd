extends RefCounted
## Pure engine-neutral GDScript physics & station records for Matron's Coast / Snail Coast
## (`godot/krator/biome/snail_phys.gd`, twin of `biomes/matronscoast/src/15-snail-phys.js`).
##
## Models:
##   1. `0.75 g` + `1.43-1.60 atm` (`0.30-0.33 atm O2`) pulmonate gigantism ceiling (`0.70-1.12 m` spiral shells)
##   2. Order-free `KRand` chirality: `98%` dextral (`+1`) vs `2%` sacred Lone-Born sinistral (`-1`) *Queen-Shells*
##   3. The `2.20 m` radula browse-skirt height (`browse_line_at`) & silica-thorn / alkaloid anti-radula refugia
##   4. Multi-generational opalescent Mucus Silver-Highways (U-grooved trails, thin-film iridescence, slip movement modifier)
##   5. Biogenic Coquina Conch-Middens (`pH 7.8-8.35`, Yonni hydraulic `sealime` yield & `harpoon_conesnail` crevices)
##   6. Southern Farside `landkelp` grazing suppression front (`0.35-1.05 m` holdfast stubs)
##   7. North-Eastern Shrouded Hills *Shroud-Ant* saponin-mucus exclusion barrier below `+1,400 m`

const KRand := preload("res://tests/rand/krand.gd")

const POLYGON_ID: String = "rmwvqchv37nh0"
const ENDONYM: String = "Kande-Sakhil"
const SAILOR_NAME: String = "Snail Coast"
const P0_ATM: float = 1.60
const O2_FRAC: float = 0.2095
const SCALE_H_M: float = 8000.0
const G_KRATOR: float = 7.4
const G_EARTH: float = 9.81
const BROWSE_SKIRT_M: float = 2.20
const SINISTRAL_RATE: float = 0.02
const ANT_CEILING_M: float = 1400.0

const SITES: Dictionary = {
	"skerry": {
		"id": "skerry",
		"seed": 9201,
		"name": "Drowned Skerry Sound, Coquina Conch-Middens and Skerry Megachitons",
		"px": [312, 392],
		"baseElevM": 14.0,
		"atm": 1.59,
		"rainMm": 4000.0,
		"koppen": "Af",
		"wind": Vector2(0.74, 0.42),
		"hasSea": true,
		"seaLevel": 0.0,
		"exposedSea": true,
		"ambientMucus01": 0.52,
		"coastLime01": 0.78,
		"highways": [
			{"halfW": 2.8, "grooveM": 0.26, "pts": [Vector2(-138.0, -36.0), Vector2(-98.0, -24.0), Vector2(-58.0, -16.0), Vector2(-26.0, -10.0)]},
			{"halfW": 2.5, "grooveM": 0.22, "pts": [Vector2(66.0, -44.0), Vector2(96.0, -18.0), Vector2(128.0, 14.0), Vector2(156.0, 46.0)]},
		],
		"middens": [
			{"id": "midden-west-conch", "x": -72.0, "z": -22.0, "rx": 28.0, "rz": 19.0, "h": 4.6, "yaw": 0.28, "harpoonHollow": true},
			{"id": "midden-east-bank", "x": 88.0, "z": -12.0, "rx": 25.0, "rz": 17.0, "h": 4.1, "yaw": -0.34, "harpoonHollow": true},
			{"id": "midden-kiln-spit", "x": -108.0, "z": 54.0, "rx": 20.0, "rz": 15.0, "h": 3.4, "yaw": 0.52, "harpoonHollow": false},
		],
		"skerries": [
			{"id": "skerry-outer-jaw", "x": -196.0, "z": -98.0, "rx": 24.0, "rz": 14.0, "h": 19.0, "yaw": 0.35},
			{"id": "skerry-sound-stack", "x": 14.0, "z": -118.0, "rx": 16.0, "rz": 11.0, "h": 15.5, "yaw": -0.22},
		],
		"reserves": [
			{"id": "site:yonni-sealime-kiln", "name": "Yonni Spear-Queen Sealime Kiln Plinth Reserve", "x": -118.0, "z": 78.0, "r": 24.0, "h": 14.0, "targetY": 11.5},
		],
	},
	"browsewood": {
		"id": "browsewood",
		"seed": 9202,
		"name": "The 2.2 m Browse-Line Snail Cathedral and Opalescent Mucus Silver-Highways",
		"px": [356, 424],
		"baseElevM": 210.0,
		"atm": 1.56,
		"rainMm": 3920.0,
		"koppen": "Af",
		"wind": Vector2(0.52, 0.30),
		"hasSea": false,
		"seaLevel": -1e9,
		"exposedSea": false,
		"ambientMucus01": 0.78,
		"coastLime01": 0.48,
		"highways": [
			{"halfW": 3.4, "grooveM": 0.34, "pts": [Vector2(-195.0, -92.0), Vector2(-120.0, -54.0), Vector2(-48.0, -18.0), Vector2(0.0, 0.0), Vector2(56.0, 22.0), Vector2(128.0, 58.0), Vector2(196.0, 94.0)]},
			{"halfW": 3.0, "grooveM": 0.30, "pts": [Vector2(-96.0, 142.0), Vector2(-46.0, 74.0), Vector2(-8.0, 18.0), Vector2(0.0, 0.0), Vector2(34.0, -46.0), Vector2(84.0, -118.0)]},
			{"halfW": 2.4, "grooveM": 0.24, "pts": [Vector2(-142.0, 28.0), Vector2(-68.0, 14.0), Vector2(0.0, 0.0), Vector2(74.0, -8.0), Vector2(146.0, -22.0)]},
		],
		"middens": [
			{"id": "midden-cathedral-hollow", "x": 28.0, "z": 34.0, "rx": 26.0, "rz": 18.0, "h": 4.4, "yaw": 0.42, "harpoonHollow": true},
			{"id": "midden-pearl-grove", "x": -64.0, "z": -38.0, "rx": 21.0, "rz": 15.0, "h": 3.6, "yaw": -0.25, "harpoonHollow": false},
		],
		"skerries": [],
		"reserves": [
			{"id": "site:yonni-spear-plinth", "name": "Yonni Twin-Queen Trail Plinth Reserve", "x": 116.0, "z": -78.0, "r": 24.0, "h": 14.0, "targetY": 9.8},
		],
	},
	"kelpfront": {
		"id": "kelpfront",
		"seed": 9203,
		"name": "The Southern Kelp-Grazing Front Toward Farside",
		"px": [298, 476],
		"baseElevM": 32.0,
		"atm": 1.58,
		"rainMm": 3850.0,
		"koppen": "Af",
		"wind": Vector2(0.82, 0.48),
		"hasSea": true,
		"seaLevel": 0.0,
		"exposedSea": true,
		"ambientMucus01": 0.64,
		"coastLime01": 0.66,
		"highways": [
			{"halfW": 3.1, "grooveM": 0.28, "pts": [Vector2(12.0, 135.0), Vector2(18.0, 68.0), Vector2(14.0, 0.0), Vector2(22.0, -68.0), Vector2(34.0, -138.0)]},
			{"halfW": 2.6, "grooveM": 0.24, "pts": [Vector2(96.0, 92.0), Vector2(52.0, 36.0), Vector2(14.0, 0.0), Vector2(-18.0, -28.0)]},
		],
		"middens": [
			{"id": "midden-wrack-rampart", "x": 44.0, "z": -48.0, "rx": 26.0, "rz": 18.0, "h": 4.2, "yaw": 0.18, "harpoonHollow": true},
			{"id": "midden-front-cairn", "x": 68.0, "z": 64.0, "rx": 20.0, "rz": 14.0, "h": 3.3, "yaw": -0.32, "harpoonHollow": false},
		],
		"skerries": [
			{"id": "kelpfront-surf-stack", "x": -146.0, "z": 54.0, "rx": 18.0, "rz": 12.0, "h": 16.5, "yaw": 0.24},
		],
		"reserves": [
			{"id": "site:yonni-wrack-watch", "name": "Southern Frontier Wrack-Watch Reserve", "x": 126.0, "z": -92.0, "r": 24.0, "h": 14.0, "targetY": 14.2},
		],
	},
	"cloudslope": {
		"id": "cloudslope",
		"seed": 9204,
		"name": "Upper Cfb Cloud-Rainforest, Shell-Tufa Cataract and Shag-Shell Mountain Snails",
		"px": [438, 386],
		"baseElevM": 2150.0,
		"atm": 1.22,
		"rainMm": 3480.0,
		"koppen": "Cfb",
		"wind": Vector2(0.58, 0.34),
		"hasSea": false,
		"seaLevel": -1e9,
		"exposedSea": false,
		"ambientMucus01": 0.32,
		"coastLime01": 0.54,
		"highways": [
			{"halfW": 2.2, "grooveM": 0.18, "pts": [Vector2(-88.0, -42.0), Vector2(-34.0, -30.0), Vector2(22.0, -26.0), Vector2(78.0, -32.0)]},
			{"halfW": 2.0, "grooveM": 0.16, "pts": [Vector2(-64.0, 44.0), Vector2(-12.0, 32.0), Vector2(46.0, 28.0), Vector2(98.0, 38.0)]},
		],
		"middens": [
			{"id": "midden-tufa-bench", "x": 18.0, "z": -36.0, "rx": 20.0, "rz": 14.0, "h": 3.2, "yaw": 0.22, "harpoonHollow": false},
		],
		"skerries": [
			{"id": "cloud-granite-tor-n", "x": -52.0, "z": -68.0, "rx": 22.0, "rz": 15.0, "h": 14.0, "yaw": 0.30},
			{"id": "cloud-granite-tor-s", "x": 44.0, "z": 66.0, "rx": 20.0, "rz": 14.0, "h": 12.5, "yaw": -0.28},
		],
		"reserves": [
			{"id": "site:yonni-pass-shrine", "name": "White-Pass Queen-Shell Way-Shrine Reserve", "x": 112.0, "z": -68.0, "r": 22.0, "h": 12.0, "targetY": 10.4},
		],
	},
}


static func _smooth(a: float, b: float, x: float) -> float:
	if is_equal_approx(a, b):
		return 1.0 if x >= b else 0.0
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _fx(v: float, n: int) -> float:
	var p := pow(10.0, n)
	var s := -1.0 if v < 0.0 else 1.0
	return s * floor(absf(v) * p + 0.5) / p


static func site_for(station_id: String) -> Dictionary:
	return SITES.get(station_id, SITES["skerry"])


static func pressure_at_elev(elev_m: float = 60.0) -> float:
	return _fx(P0_ATM * exp(-maxf(0.0, elev_m) / SCALE_H_M), 4)


static func pulmonate_ceiling_at(elev_m: float = 80.0, humidity01: float = 0.97) -> Dictionary:
	var hum := clampf(humidity01, 0.0, 1.0)
	var p_atm := pressure_at_elev(elev_m)
	var p_o2 := p_atm * O2_FRAC
	var g_relief := G_EARTH / G_KRATOR
	var o2_boost := p_o2 / (1.0 * O2_FRAC)
	var desiccation_gate := _smooth(0.56, 0.92, hum)
	var cold_gate := 1.0 - 0.46 * _smooth(1550.0, 2650.0, elev_m)
	var max_shell_m := clampf(0.24 * g_relief * o2_boost * 2.32 * desiccation_gate * cold_gate, 0.06, 1.18)
	var max_mass_kg := _fx(29.5 * pow(max_shell_m / 1.0, 2.85), 2)
	return {
		"pAtm": _fx(p_atm, 4),
		"pO2": _fx(p_o2, 4),
		"gRatio": _fx(G_KRATOR / G_EARTH, 4),
		"maxShellM": _fx(max_shell_m, 3),
		"maxMassKg": max_mass_kg,
		"megafaunaViable": max_shell_m >= 0.55 and hum >= 0.78,
	}


static func chirality_of(seed_val: int, salt: int = 0x51A1) -> Dictionary:
	var h := KRand.hash_ints(seed_val & 0xFFFFFFFF, [salt & 0xFFFFFFFF, 0x9E37, 0x2710])
	var bucket := int(h & 0xFFFFFFFF) % 1000
	var sinistral := bucket < 20
	return {
		"sinistral": sinistral,
		"handed": "sinistral" if sinistral else "dextral",
		"spiralSign": -1 if sinistral else 1,
		"queenShell": sinistral,
		"bucketPermil": bucket,
	}


static func dist_to_polyline(px: float, pz: float, pts: Array) -> Dictionary:
	if pts.size() < 2:
		return {"d": 1e9, "t": 0.0}
	var best := 1e9
	var best_seg := 0.0
	var p := Vector2(px, pz)
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var v := b - a
		var l2 := v.length_squared()
		var u := clampf((p - a).dot(v) / l2, 0.0, 1.0) if l2 > 1e-6 else 0.0
		var d := (a + v * u).distance_to(p)
		if d < best:
			best = d
			best_seg = (float(i) + u) / float(pts.size() - 1)
	return {"d": best, "t": best_seg}


static func mucus_highway_at(x: float, z: float, site: Dictionary, slope01: float = 0.12) -> Dictionary:
	var wob := (KRand.fbm(x * 0.035, 0.5, z * 0.035, 2, 9101) - 0.5) * 1.35
	var ways: Array = site.get("highways", [])
	var best_trail := 0.0
	var best_groove := 0.0
	var min_d := 1e9
	for w_v: Variant in ways:
		var w_rec := w_v as Dictionary
		var hw := float(w_rec.get("halfW", 2.6))
		var dp := dist_to_polyline(x, z, w_rec.get("pts", []))
		var d_eff := maxf(0.0, float(dp["d"]) + wob * 0.42)
		if d_eff < min_d:
			min_d = d_eff
		var core := 1.0 - _smooth(hw * 0.35, hw * 1.65, d_eff)
		if core > best_trail:
			best_trail = core
		var grv := float(w_rec.get("grooveM", 0.28)) * (1.0 - _smooth(0.0, hw * 1.15, d_eff))
		if grv > best_groove:
			best_groove = grv
	var amb := clampf(float(site.get("ambientMucus01", 0.38)) * (1.0 - 0.35 * _smooth(1600.0, 2400.0, float(site.get("baseElevM", 60.0)))), 0.0, 1.0)
	var mucus_coat := clampf(maxf(amb, best_trail), 0.0, 1.0)
	var slp := clampf(slope01, 0.0, 1.5)
	var wetness := clampf(0.62 + 0.36 * best_trail, 0.0, 1.0)
	var irid := clampf(best_trail * (0.68 + 0.32 * KRand.fbm(x * 0.09, 0.5, z * 0.09, 2, 9102)), 0.0, 1.0)
	var slip_risk := clampf(best_trail * _smooth(0.14, 0.38, slp) * wetness, 0.0, 1.0)
	return {
		"trail01": _fx(best_trail, 4),
		"mucusCoat01": _fx(mucus_coat, 4),
		"grooveDepthM": _fx(best_groove, 3),
		"wetness01": _fx(wetness, 4),
		"iridescence01": _fx(irid, 4),
		"slipRisk01": _fx(slip_risk, 4),
		"distM": 999.0 if min_d > 1e8 else _fx(min_d, 2),
	}


static func coquina_midden_at(x: float, z: float, site: Dictionary) -> Dictionary:
	var wob := (KRand.fbm(x * 0.025, 0.5, z * 0.025, 2, 9111) - 0.5) * 0.16
	var mids: Array = site.get("middens", [])
	var thick_m := 0.0
	var midden01 := 0.0
	var hollow01 := 0.0
	for m_v: Variant in mids:
		var m := m_v as Dictionary
		var yaw := float(m.get("yaw", 0.2))
		var ca := cos(yaw)
		var sa := sin(yaw)
		var dx := x - float(m.get("x", 0.0))
		var dz := z - float(m.get("z", 0.0))
		var lx := (dx * ca + dz * sa) / maxf(4.0, float(m.get("rx", 22.0)))
		var lz := (-dx * sa + dz * ca) / maxf(4.0, float(m.get("rz", 16.0)))
		var r_ell := sqrt(lx * lx + lz * lz) + wob
		if r_ell < 1.35:
			var w := 1.0 - _smooth(0.42, 1.25, r_ell)
			var th := float(m.get("h", 4.2)) * pow(w, 1.15)
			if th > thick_m:
				thick_m = th
			if w > midden01:
				midden01 = w
			if bool(m.get("harpoonHollow", false)):
				var hw := 1.0 - _smooth(0.25, 0.95, r_ell)
				if hw > hollow01:
					hollow01 = hw
	var rain_f := _smooth(1800.0, 3800.0, float(site.get("rainMm", 4000.0)))
	var cemented := clampf(midden01 * (0.55 + 0.45 * rain_f), 0.0, 1.0)
	var ph := lerpf(5.8, 8.35, clampf(midden01 * 0.92 + float(site.get("coastLime01", 0.25)) * 0.35, 0.0, 1.0))
	var sealime := _fx(thick_m * 420.0 * cemented, 1)
	var harpoon_risk := clampf(hollow01 * cemented, 0.0, 1.0)
	return {
		"midden01": _fx(midden01, 4),
		"thicknessM": _fx(thick_m, 3),
		"cemented01": _fx(cemented, 4),
		"soilPh": _fx(ph, 2),
		"sealimeKgM2": sealime,
		"harpoonRisk01": _fx(harpoon_risk, 4),
	}


static func browse_line_at(x: float, z: float, site: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var elev_m := float(opts.get("elevM", site.get("baseElevM", 120.0)))
	var silica01 := clampf(float(opts.get("silicaCollar01", 0.0)), 0.0, 1.0)
	var alkaloid01 := clampf(float(opts.get("alkaloid01", 0.0)), 0.0, 1.0)
	var spray01 := clampf(float(opts.get("surfSpray01", 0.0)), 0.0, 1.0)
	var mh := mucus_highway_at(x, z, site, 0.1)

	var elev_taper := 1.0 - 0.62 * _smooth(1450.0, 2350.0, elev_m)
	var herd_boost := 0.88 + 0.16 * float(mh["mucusCoat01"])
	var spray_trim := 1.0 - 0.38 * _smooth(0.55, 0.95, spray01)
	var defense_shield := 1.0 - 0.95 * maxf(silica01, alkaloid01 * 0.88)
	var skirt_m := clampf(BROWSE_SKIRT_M * elev_taper * herd_boost * spray_trim * defense_shield, 0.0, 2.45)
	var tree_skirt_m := clampf(BROWSE_SKIRT_M * elev_taper * (1.0 - 0.25 * _smooth(0.65, 0.98, spray01)), 0.75, 2.35)
	var cathedral01 := clampf(_smooth(1.35, 2.05, tree_skirt_m) * (1.0 - silica01 * 0.5), 0.0, 1.0)
	return {
		"skirtM": _fx(skirt_m, 3),
		"treeSkirtM": _fx(tree_skirt_m, 3),
		"cathedralOpenness01": _fx(cathedral01, 4),
		"protectedUnderstorey": defense_shield < 0.35,
	}


static func kelp_front_balance_at(x: float, z: float, site: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var south_t := clampf((z + 220.0) / 440.0, 0.0, 1.0)
	var is_kf := str(site.get("id", "")) == "kelpfront"
	var def_spray := _smooth(140.0, -160.0, x) if is_kf else 0.25
	var def_snail := lerpf(0.96, 0.58, south_t) if is_kf else 0.92
	var def_goat := _smooth(0.72, 1.0, south_t) * 0.45 if is_kf else 0.0
	var spray01 := clampf(float(opts.get("spray01", def_spray)), 0.0, 1.0)
	var snail01 := clampf(float(opts.get("snailDensity01", def_snail)), 0.0, 1.0)
	var goat01 := clampf(float(opts.get("goatKiln01", def_goat)), 0.0, 1.0)

	var kelp_arr := clampf(spray01 * (0.45 + 0.55 * south_t), 0.0, 1.0)
	var radula_rasp := clampf(snail01 * (1.0 - 0.65 * goat01), 0.0, 1.0)
	var unrasped_h := lerpf(18.0, 32.0, kelp_arr)
	var surv_stipe := 0.0 if kelp_arr < 0.08 else lerpf(unrasped_h, 0.52, _smooth(0.25, 0.78, radula_rasp))
	return {
		"kelpArrival01": _fx(kelp_arr, 4),
		"radulaRasp01": _fx(radula_rasp, 4),
		"goatKilnSouth01": _fx(goat01, 4),
		"survivingStipeM": _fx(surv_stipe, 2),
		"kelpSuppressed": radula_rasp >= 0.60 and surv_stipe <= 1.35,
	}


static func ant_exclusion_at(elev_m: float = 220.0, mucus_coat01: float = 0.55, rain_mm: float = 4000.0) -> Dictionary:
	var muc := clampf(mucus_coat01, 0.0, 1.0)
	var thermal01 := (1.0 - _smooth(1550.0, 2150.0, elev_m)) * _smooth(1100.0, 1800.0, rain_mm)
	var spiracle_block01 := clampf(_smooth(0.18, 0.42, muc) * (1.0 - 0.35 * _smooth(1250.0, 1650.0, elev_m)), 0.0, 1.0)
	var ant_surv01 := clampf(thermal01 * (1.0 - spiracle_block01), 0.0, 1.0)
	return {
		"thermalSuit01": _fx(thermal01, 4),
		"spiracleBlock01": _fx(spiracle_block01, 4),
		"antSurvival01": _fx(ant_surv01, 4),
		"drumGallAllowed": ant_surv01 >= 0.25,
		"smudgeFreeSafe": ant_surv01 < 0.08,
	}


static func hazard_spec(kind: String) -> Dictionary:
	if kind == "harpoon" or kind == "snail:harpoon":
		return {
			"kind": "poison",
			"effect": "poison",
			"danger": 0.68,
			"dose": 0.42,
			"falloff": "smooth",
			"tell": {"colour": "#d84878", "sign": "Hollow coquina crevice hunted by Terraconus harpoon cone-snails"},
		}
	if kind == "surf" or kind == "snail:surf":
		return {
			"kind": "drown",
			"effect": "drown",
			"danger": 0.55,
			"dose": 0.35,
			"falloff": "linear",
			"tell": {"colour": "#5ab4be", "sign": "Wave-swept outer skerry Megachiton surf ledge"},
		}
	if kind == "radulathorn":
		return {
			"kind": "thorn",
			"effect": "bleed",
			"danger": 0.36,
			"dose": 0.25,
			"falloff": "smooth",
			"tell": {"colour": "#dceef4", "sign": "Razor-hard biogenic opal spine-collar of Glass-Collar Palm"},
		}
	# Pure movement-modifier slip hazard (`dose == 0.0`, no phantom HP damage!)
	return {
		"kind": "slip",
		"effect": null,
		"danger": 0.40,
		"dose": 0.0,
		"falloff": "smooth",
		"move": {"speed": 0.55, "sink": 0.0, "slip": 0.86},
		"tell": {"colour": "#d8d0ee", "sign": "Steep opalescent viscoelastic snail mucus highway"},
	}
