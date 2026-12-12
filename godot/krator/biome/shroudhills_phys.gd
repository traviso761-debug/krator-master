extends RefCounted
## Pure engine-neutral GDScript ecological & structural physics for Shrouded Hills (*Shruda-Khiltae*)
## (`godot/krator/biome/shroudhills_phys.gd`, twin of `biomes/shroudhills/src/20-shroudhills-defs.js`).
##
## Models:
##   1. `0.75 g` (`7.4 m/s^2`, `3.4x` epiphyte load) + `1.36-1.59 atm` (`0.285-0.333 atm O2`) super-epiphyte cloud rainforest
##   2. Twist A: Paired *Sister-Cup* Cistern Sky-Pond (`90-320 L` rainwater cisterns on bough forks, zero ground water pollution)
##   3. Twist B: Parabolic-catenary `Root-Hammock` & `50 cm` suspended canopy peat sky-turf solver (`catenary_span`, `pair_hammocks`)
##   4. Twist C: Myrmecophyte `Drum-Gall` & cat-sized (`28-44 cm`) eusocial *Shroud-Ant* (*Khroma-Mira*) `6.0 Hz` mandible rattle
##      & aromatic Yonni *Smudge-Myrtle* stone-path pacification (`ant_colony_spec`, `ant_response`)
##   5. `cove_strand_palm_ok` littoral coconut/pandan/hibiscus gating (`cove`-only, `<= 108 m` ASL, `tor <= 0.25`)

const KRand := preload("res://tests/rand/krand.gd")

const REGION_ID: String = "rmwetizlzivnz"
const ENDONYM: String = "Shruda-Khiltae"
const ANT_ENDONYM: String = "Khroma-Mira"
const POLITY: String = "Sfira-Kandetae (Twin-Born Spear-Queens of Yonni)"
const G_KRATOR: float = 7.4
const G_EARTH: float = 9.81
const G_RATIO: float = 7.4 / 9.81
const EPIPHYTE_LOAD_MULT: float = 3.4
const O2_FRAC: float = 0.2095

const SITES: Dictionary = {
	"cove": {
		"key": "cove",
		"name": "Shroudhills - Cove of the Sister-Cups",
		"px51": [497, 302],
		"elevM": 50.0,
		"atm": 1.59,
		"pO2": 0.333,
		"rainMm": 2698.0,
		"koppen": "Am",
		"zone": "shroud_cove",
	},
	"canopy": {
		"key": "canopy",
		"name": "Shroudhills - Grafted Canopy Glen and Shroud-Ant Ravine",
		"px51": [531, 252],
		"elevM": 686.0,
		"atm": 1.47,
		"pO2": 0.308,
		"rainMm": 1710.0,
		"koppen": "Cfa",
		"zone": "canopy_sea",
	},
	"cloaktor": {
		"key": "cloaktor",
		"name": "Shroudhills - Storm-Washed Cloak-Tor and Yonni Watch-Plinth",
		"px51": [505, 302],
		"elevM": 1284.0,
		"atm": 1.36,
		"pO2": 0.285,
		"rainMm": 3561.0,
		"koppen": "Cfa",
		"zone": "cloak_tor",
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


static func zone_weights(elev_m: float = 400.0, granite_k: float = 0.0, coast_k: float = 0.0) -> Dictionary:
	var gr := clampf(granite_k, 0.0, 1.0)
	var co := clampf(coast_k, 0.0, 1.0)
	var w_div := _smooth(2050.0, 2600.0, elev_m)
	var w_tor := clampf(maxf(maxf(gr * _smooth(750.0, 1080.0, elev_m), gr * 0.65 * co), _smooth(1220.0, 1650.0, elev_m) * (0.4 + 0.6 * gr)) * (1.0 - w_div), 0.0, 1.0)
	var w_cove := clampf(co * _smooth(280.0, 40.0, elev_m) * (1.0 - gr * 0.75) * (1.0 - w_div), 0.0, 1.0)
	var w_can := clampf((1.0 - w_div) * (1.0 - w_tor * 0.92) * (1.0 - w_cove * 0.65), 0.0, 1.0)
	var s := w_cove + w_can + w_tor + w_div
	if s <= 1e-6:
		return {"shroud_cove": 0.0, "canopy_sea": 1.0, "cloak_tor": 0.0, "mist_divide": 0.0}
	return {
		"shroud_cove": w_cove / s,
		"canopy_sea": w_can / s,
		"cloak_tor": w_tor / s,
		"mist_divide": w_div / s,
	}


static func sister_cup_spec(seed_val: int) -> Dictionary:
	var st := KRand.Stream.new(seed_val & 0xFFFFFFFF)
	var total_d := lerpf(1.8, 3.2, st.next())
	var cup_r := total_d * lerpf(0.24, 0.28, st.next())
	var sep := cup_r * lerpf(2.05, 2.28, st.next())
	var lip_h := cup_r * lerpf(0.72, 0.96, st.next())
	var depth_m := lip_h * lerpf(0.58, 0.74, st.next())
	var vol_m3 := 2.0 * PI * (cup_r * 0.78) * (cup_r * 0.78) * depth_m * 0.62
	var litres := clampi(int(round(vol_m3 * 1000.0)), 90, 320)
	var wet_mass := _fx(float(litres) * 1.18, 1)
	return {
		"totalD": _fx(total_d, 3),
		"cupR": _fx(cup_r, 3),
		"sep": _fx(sep, 3),
		"lipH": _fx(lip_h, 3),
		"weirH": _fx(lip_h * 0.76, 3),
		"waterOffset": _fx(lip_h * 0.68, 3),
		"litres": litres,
		"wetMassKg": wet_mass,
		"effectiveEarthEqKg": _fx(wet_mass * G_RATIO, 1),
		"yaw": st.next() * TAU,
	}


static func catenary_span(a: Vector3, b: Vector3, opt: Dictionary = {}) -> Dictionary:
	var chord_h := Vector2(b.x - a.x, b.z - a.z).length()
	var sag_ratio := float(opt.get("sagRatio", 0.115 * G_RATIO))
	var sag := maxf(0.45, chord_h * sag_ratio)
	var steps := int(opt.get("steps", 8))
	var turf_thick := float(opt.get("turfThick", 0.52))
	var width := float(opt.get("width", clampf(chord_h * 0.22, 1.4, 2.9)))
	var pts: Array[Dictionary] = []
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var parabola := 4.0 * t * (1.0 - t)
		var p := a.lerp(b, t)
		p.y -= sag * parabola
		pts.append({
			"t": t,
			"pos": p,
			"x": p.x,
			"y": p.y,
			"z": p.z,
			"w": width * (0.62 + 0.38 * parabola),
			"thick": turf_thick * (0.55 + 0.45 * parabola),
		})
	return {
		"a": a,
		"b": b,
		"spanM": _fx(chord_h, 3),
		"sagM": _fx(sag, 3),
		"widthM": _fx(width, 3),
		"turfThickM": _fx(turf_thick, 3),
		"mid": pts[steps >> 1],
		"pts": pts,
	}


static func pair_hammocks(anchors: Array[Dictionary], opt: Dictionary = {}) -> Array[Dictionary]:
	var min_span := float(opt.get("minSpan", 6.0))
	var max_span := float(opt.get("maxSpan", 16.5))
	var max_dy := float(opt.get("maxDy", 6.8))
	var max_deg := int(opt.get("maxDegree", 3))
	var seed_val := int(opt.get("seed", 9103))

	var deg: Dictionary = {}
	var seen: Dictionary = {}
	var candidates: Array[Dictionary] = []

	for i in range(anchors.size()):
		var a := anchors[i]
		var a_id := int(a["id"])
		var a_tree := int(a["treeId"])
		var a_pos: Vector3 = a["pos"]
		for j in range(i + 1, anchors.size()):
			var b := anchors[j]
			var b_id := int(b["id"])
			var b_tree := int(b["treeId"])
			if a_tree == b_tree:
				continue
			var lo := mini(a_id, b_id)
			var hi := maxi(a_id, b_id)
			var pk := "%d:%d" % [lo, hi]
			if seen.has(pk):
				continue
			var b_pos: Vector3 = b["pos"]
			var d := Vector2(b_pos.x - a_pos.x, b_pos.z - a_pos.z).length()
			var dy := absf(b_pos.y - a_pos.y)
			if d < min_span or d > max_span or dy > max_dy:
				continue
			seen[pk] = true
			var pa := a if a_id < b_id else b
			var pb := b if a_id < b_id else a
			var h := KRand.hash_ints(seed_val, [lo, hi])
			var score := d + dy * 0.6 + KRand.unit(h) * 1.5
			candidates.append({"a": pa, "b": pb, "d": d, "dy": dy, "score": score, "seed": h})

	candidates.sort_custom(func(u: Dictionary, v: Dictionary) -> bool: return float(u["score"]) < float(v["score"]))

	var spans: Array[Dictionary] = []
	for cand: Dictionary in candidates:
		var ta := int((cand["a"] as Dictionary)["treeId"])
		var tb := int((cand["b"] as Dictionary)["treeId"])
		var da := int(deg.get(ta, 0))
		var db := int(deg.get(tb, 0))
		if da >= max_deg or db >= max_deg:
			continue
		deg[ta] = da + 1
		deg[tb] = db + 1
		var st := KRand.Stream.new(int(cand["seed"]))
		var thick := lerpf(0.45, 0.68, st.next())
		var width := lerpf(1.6, 2.7, st.next())
		var sp := catenary_span((cand["a"] as Dictionary)["pos"], (cand["b"] as Dictionary)["pos"], {
			"turfThick": thick,
			"width": width,
			"steps": 8,
		})
		sp["seed"] = int(cand["seed"])
		sp["treeA"] = ta
		sp["treeB"] = tb
		spans.append(sp)
	return spans


static func ant_colony_spec(seed_val: int, atm: float = 1.47) -> Dictionary:
	var st := KRand.Stream.new(seed_val & 0xFFFFFFFF)
	var p_o2 := atm * O2_FRAC
	var o2_scale := clampf((p_o2 - 0.21) / 0.12, 0.4, 1.15)
	var gall_d := lerpf(1.3, 2.6, st.next())
	var worker_cm := lerpf(28.0, 34.0, st.next() * 0.7 + o2_scale * 0.3)
	var soldier_cm := lerpf(38.0, 42.0, st.next() * 0.65 + o2_scale * 0.35)
	var territory_r := lerpf(9.5, 14.5, (gall_d - 1.3) / 1.3)
	var sentries := 4 + int(floor(st.next() * 4.0))
	return {
		"gallD": _fx(gall_d, 3),
		"gallH": _fx(gall_d * lerpf(1.08, 1.34, st.next()), 3),
		"workerCm": _fx(worker_cm, 1),
		"soldierCm": _fx(soldier_cm, 1),
		"rattleHz": 6.0,
		"audibleM": 500,
		"territoryR": _fx(territory_r, 2),
		"sentries": sentries,
		"saltpeterKg": _fx(gall_d * gall_d * 4.2, 1),
	}


static func ant_response(dist_m: float, opt: Dictionary = {}) -> Dictionary:
	var r := float(opt.get("territoryR", 12.0))
	if dist_m > r * 1.35:
		return {"state": "peaceful", "danger": 0.0, "hz": 0.0}
	if bool(opt.get("struckTree", false)):
		return {"state": "phalanx", "danger": 0.95, "hz": 6.0}
	if bool(opt.get("smudged", false)) and not bool(opt.get("fireSmoke", false)):
		return {"state": "peaceful", "danger": 0.0, "hz": 0.0}
	if bool(opt.get("onHammock", false)) or bool(opt.get("fireSmoke", false)):
		if dist_m <= r * 0.75:
			return {"state": "phalanx", "danger": 0.85, "hz": 6.0}
		return {"state": "drum_rattle", "danger": 0.45, "hz": 6.0}
	if dist_m <= r * 0.35 and not bool(opt.get("onStonePath", false)):
		return {"state": "drum_rattle", "danger": 0.35, "hz": 6.0}
	return {"state": "peaceful", "danger": 0.0, "hz": 0.0}


static func cove_strand_palm_ok(o: Dictionary = {}) -> bool:
	var coast := float(o.get("coast", 0.0))
	var elev_asl := float(o.get("elevASL", 999.0))
	var y := float(o.get("y", 0.0))
	var sea := float(o.get("seaLevel", 0.0))
	var tor := float(o.get("tor", 0.0))
	var granite := float(o.get("granite", 0.0))
	var path := float(o.get("path", 0.0))
	var slope := float(o.get("slope", 0.0))
	return coast >= 0.72 and elev_asl <= 108.0 and y > sea + 1.25 and tor <= 0.25 and granite <= 0.48 and path <= 0.22 and slope <= 0.56
