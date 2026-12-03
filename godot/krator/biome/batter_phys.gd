# BATTER_PHYS in GDScript: the twin of biomes/batteredisle/src/40-biome-batter-phys.js ([G data]). Same maths, same KRAND
# hashing (res://tests/rand/krand.gd, core/rand's twin), the same toFixed rounding of every output, so the numbers match the
# JS within 1e-4 (godot/tests/batter_phys_test.gd reads biomes/batteredisle/tests/golden-batter-phys.json, which
# `node biomes/batteredisle/tests/test-batter-phys.js --golden` writes).
#
#   KBatterPhys.cinderConeAt({px, py, localX, localZ, elevM, distPlugKm?, azDeg?, forceLithology?, localDikeDistM?})
#   KBatterPhys.tsunamiShadowAt({azFromCenterDeg, coastSlope, shoalDepthM, tier})
#   KBatterPhys.blowholeAt({dikeRib01, palagonite01, elevM, coastDistM, waveEnergy, swellPhase, exposedWNW, drawdownM})
#   KBatterPhys.springLineAt({elevM, scoriaDepthM, palagonite01, upslopeCatchKm2})
#   KBatterPhys.windShearAt({elevM, azFromCenterDeg, gullyShelter01})
#   KBatterPhys.coconutStrandAt({exposedWNW, hasSea, elevASL, seaClearM, slope, dikeRib01, azFromCenterDeg})
#   KBatterPhys.dike_az()   the 18 radial feeder dikes [{idx, azDeg, widthM}]
#
# Inputs and outputs are Dictionaries with the JS keys; a missing key takes the JS default. Pure functions: no nodes, no
# scene, no randomness beyond the KRAND hashes. A change to the JS moves the golden; this file follows it.
class_name KBatterPhys
extends RefCounted

const KRand := preload("res://tests/rand/krand.gd")

const SEED_BATR := 0x42415452  # 'BATR'
const PLUG_PX := [474, 248]

# The few constants a test may perturb (batter_phys_test.gd's negative): the seed and the WNW exposure bearing.
static var seed_k: int = SEED_BATR
static var wnw_az: float = 275.0

static var _dikes: Array = []
static var _dikes_seed: int = -1


static func _clamp(v: float, lo: float, hi: float) -> float:
	return lo if v < lo else (hi if v > hi else v)


static func _smooth(a: float, b: float, x: float) -> float:
	var t := _clamp((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _wrap_deg(d: float) -> float:
	var a := fmod(d, 360.0)
	return a + 360.0 if a < 0.0 else a


static func _ang_diff_deg(a: float, b: float) -> float:
	var d := absf(_wrap_deg(a) - _wrap_deg(b))
	return 360.0 - d if d > 180.0 else d


# JS `+v.toFixed(n)`: the nearest multiple of 10^-n, ties away from zero.
static func _fx(v: float, n: int) -> float:
	var p := pow(10.0, n)
	var s := -1.0 if v < 0.0 else 1.0
	return s * floor(absf(v) * p + 0.5) / p


static func _num(o: Dictionary, k: String, d: float) -> float:
	var v: Variant = o.get(k)
	return d if v == null else float(v)


static func dike_az() -> Array:
	if _dikes_seed == seed_k and not _dikes.is_empty():
		return _dikes
	var out: Array = []
	for i in 18:
		var h := KRand.hash_ints(seed_k, [i, 101])
		var jit := (KRand.unit(h) - 0.5) * 9.0
		var w := 2.0 + 4.4 * KRand.unit(KRand.hash_ints(seed_k, [i, 102]))
		out.append({"idx": i, "azDeg": _wrap_deg(float(i) * 20.0 + jit), "widthM": _fx(w, 2)})
	_dikes = out
	_dikes_seed = seed_k
	return out


# 1. Worn cinder-cone radial lithology, scoria stripping, palagonite aquitard, dike ribs and the upturned coal=201 collar
static func cinderConeAt(o: Dictionary = {}) -> Dictionary:
	var px := _num(o, "px", 438.0)
	var py := _num(o, "py", 258.0)
	var lx := _num(o, "localX", 0.0)
	var lz := _num(o, "localZ", 0.0)
	var elev := _num(o, "elevM", 40.0)

	var dx_km := (px - float(PLUG_PX[0])) * 2.0 + lx * 0.001
	var dz_km := (py - float(PLUG_PX[1])) * 2.0 + lz * 0.001
	var dist := sqrt(dx_km * dx_km + dz_km * dz_km) if o.get("distPlugKm") == null else float(o["distPlugKm"])
	var computed_az := _wrap_deg(atan2(dx_km, -dz_km) * 180.0 / PI)
	var az := computed_az if o.get("azDeg") == null else _wrap_deg(float(o["azDeg"]))

	var collar_sector := _smooth(72.0, 90.0, az) * (1.0 - _smooth(192.0, 210.0, az))
	var collar_dist := _smooth(11.0, 20.0, dist)
	var force: Variant = o.get("forceLithology")
	var sed_w := 1.0 if force == "sedimentary" else (0.0 if force == "ultramafic" else collar_sector * collar_dist)
	var lithology := "sedimentary" if sed_w >= 0.5 else "ultramafic"

	var plug_core := (1.0 - _smooth(0.42, 1.85, dist)) * _smooth(560.0, 720.0, elev)
	var plug01 := _clamp(plug_core, 0.0, 1.0)

	var best := 0.0
	for dk: Dictionary in dike_az():
		var arc_m := _ang_diff_deg(az, dk["azDeg"]) * (PI / 180.0) * maxf(320.0, dist * 1000.0)
		var rib := 1.0 - _smooth(float(dk["widthM"]) * 0.65, float(dk["widthM"]) * 3.4, arc_m)
		if rib > best:
			best = rib
	if o.get("localDikeDistM") != null:
		var local_rib := 1.0 - _smooth(2.6, 11.5, absf(float(o["localDikeDistM"])))
		if local_rib > best:
			best = local_rib
	var dike01 := _clamp(best, 0.0, 1.0)

	var ts := tsunamiShadowAt({"azFromCenterDeg": az})
	var trim: float = ts["trimElevM"]
	var above_trim := _smooth(trim - 2.0, trim + 16.0, elev)
	var below_plug := 1.0 - _smooth(640.0, 760.0, elev)
	var pocket := 0.5 + 0.5 * KRand.fbm(lx * 0.0045 + px * 0.7, 0.5, lz * 0.0045 + py * 0.7, 2, seed_k ^ 0x5343)
	var scoria := _fx(4.4 * above_trim * below_plug * (1.0 - 0.85 * dike01) * (0.22 + 0.78 * pocket), 3)
	if elev < trim - 1.5:
		scoria = 0.0

	var pal_band := _smooth(-6.0, 10.0, elev) * (1.0 - _smooth(125.0, 220.0, elev))
	var pal01 := _clamp(pal_band * (1.0 - 0.65 * dike01) * (1.0 - 0.55 * plug01), 0.0, 1.0)

	var coal_peak := sed_w * _smooth(2.0, 18.0, elev) * (1.0 - _smooth(95.0, 175.0, elev))
	var coal_byte := int(floor(_clamp(88.0 + 113.0 * coal_peak, 0.0, 201.0) + 0.5)) if lithology == "sedimentary" else 0
	var nickel_byte := 180 if lithology == "ultramafic" else 0
	var gully_wave := 0.5 + 0.5 * KRand.fbm(lx * 0.012 + px, 1.3, lz * 0.012 + py, 2, seed_k ^ 0x4755)
	var gully := _fx(above_trim * (1.0 - dike01) * (1.0 - plug01) * (1.2 + 5.6 * gully_wave), 3)

	return {
		"lithology": lithology,
		"scoriaDepthM": scoria,
		"palagonite01": _fx(pal01, 4),
		"dikeRib01": _fx(dike01, 4),
		"plugColumnar01": _fx(plug01, 4),
		"coalCollarByte": coal_byte,
		"nickelByte": nickel_byte,
		"gullyDepthM": gully,
		"trimElevM": trim,
	}


# 2. Bimodal WNW tsunami-bore rampart (+55..+62 m trimline) against the ESE/SSE island wave-shadow (+14..+22 m)
static func tsunamiShadowAt(o: Dictionary = {}) -> Dictionary:
	var az := _wrap_deg(_num(o, "azFromCenterDeg", 275.0))
	var slope := _clamp(_num(o, "coastSlope", 0.14), 0.02, 0.85)
	var shoal := _clamp(65.0 if o.get("shoalDepthM") == null else absf(float(o["shoalDepthM"])), 6.0, 220.0)
	var tier := _num(o, "tier", 3.0)

	var d_wnw := _ang_diff_deg(az, wnw_az)
	var wnw_f := 1.0 - _smooth(48.0, 125.0, d_wnw)
	var lee_f := 1.0 - _smooth(42.0, 96.0, _ang_diff_deg(az, 132.0))
	var exposed := d_wnw <= 62.0

	var shoal_amp := 0.84 + 0.26 * _smooth(18.0, 140.0, shoal)
	var slope_amp := 0.88 + 0.20 * _smooth(0.05, 0.35, slope)
	var tier_scale := 0.42 if tier == 1.0 else (0.72 if tier == 2.0 else 1.0)

	var raw := (15.5 + 41.5 * wnw_f - 2.0 * lee_f) * shoal_amp * (0.94 + 0.06 * slope_amp)
	var trim := _fx(_clamp(raw, 55.2, 62.0) if exposed else _clamp(raw, 14.0, 22.0), 2)
	var bore := _fx(trim * 0.84 * tier_scale, 2)
	var boulder := _fx(_clamp(2.1 + 2.8 * wnw_f * tier_scale, 1.8, 5.0) if exposed else _clamp(0.45 + 0.55 * tier_scale, 0.3, 1.2), 2)
	var drawdown := _fx(-12.0 * tier_scale if exposed else -3.4 * tier_scale, 2)

	return {
		"exposedWNW": exposed,
		"boreCrestM": bore,
		"trimElevM": trim,
		"boulderMaxM": boulder,
		"drawdownM": drawdown,
	}


# 3. Pneumatic wave-compression blowholes in fractured WNW dike-palagonite sea-caves (no volcanic heat)
static func blowholeAt(o: Dictionary = {}) -> Dictionary:
	var dike01 := _num(o, "dikeRib01", 0.0)
	var pal01 := _num(o, "palagonite01", 0.0)
	var elev := _num(o, "elevM", 12.0)
	var coast := _num(o, "coastDistM", 24.0)
	var wave := _num(o, "waveEnergy", 1.0)
	var phase := _num(o, "swellPhase", 0.25)
	var exposed := true if o.get("exposedWNW") == null else bool(o["exposedWNW"])
	var drawdown := _num(o, "drawdownM", 0.0)

	var geom_ok := exposed and dike01 > 0.6 and pal01 > 0.25 and elev >= 4.0 and elev <= 28.0 and coast < 65.0
	var active := geom_ok and wave > 0.15 and drawdown > -6.0
	if not active:
		return {"active": false, "volcanic": false, "tubeRadiusM": 0.0, "jetHeightM": 0.0, "pulseJetM": 0.0,
			"airVelMs": 0.0, "sprayMist01": 0.0, "boomHz": 0.0}

	var r_tube := _clamp(0.95 + 1.65 * (1.0 - coast / 75.0) * dike01, 0.9, 2.8)
	var base_jet := (13.5 + 13.5 * _clamp(wave, 0.4, 1.8) * dike01) * 1.12
	var jet := _fx(_clamp(base_jet, 12.0, 34.0), 2)
	var pulse := maxf(0.0, sin(phase * PI * 2.0))
	var pulse_sharp := pow(pulse, 2.4)
	var air := _fx(18.0 + 16.5 * _clamp(wave, 0.3, 1.6), 2)
	var mist := _fx(_clamp(0.24 + 0.76 * pulse_sharp * _clamp(wave, 0.4, 1.5), 0.0, 1.0), 3)
	var boom := _fx(54.0 - 9.2 * r_tube, 1)

	return {
		"active": true,
		"volcanic": false,
		"tubeRadiusM": _fx(r_tube, 2),
		"jetHeightM": jet,
		"pulseJetM": _fx(jet * (0.18 + 0.82 * pulse_sharp), 2),
		"airVelMs": air,
		"sprayMist01": mist,
		"boomHz": boom,
	}


# 4. Basal freshwater tuff-contact springs (sponge scoria over consolidated palagonite aquitards)
static func springLineAt(o: Dictionary = {}) -> Dictionary:
	var elev := _num(o, "elevM", 42.0)
	var scoria := _num(o, "scoriaDepthM", 2.2)
	var pal01 := _num(o, "palagonite01", 0.7)
	var catch_km2 := _clamp(_num(o, "upslopeCatchKm2", 1.8), 0.0, 12.0)

	var band := _smooth(18.0, 30.0, elev) * (1.0 - _smooth(98.0, 122.0, elev))
	var head := _smooth(0.35, 2.4, scoria) * _smooth(0.25, 0.72, pal01)
	var seep := _fx(band * head * catch_km2 * 8.6, 3)
	return {
		"seepFlowLs": seep,
		"moisture01": _fx(_clamp(0.22 + 0.78 * _smooth(0.2, 6.5, seep), 0.0, 1.0), 3),
		"fernPocket01": _fx(_clamp(_smooth(0.5, 4.2, seep), 0.0, 1.0), 3),
	}


# 5. Persistent 1.44-1.60 atm WNW gale canopy shear and the ship-knee reaction-wood index
static func windShearAt(o: Dictionary = {}) -> Dictionary:
	var elev := _num(o, "elevM", 90.0)
	var az := _wrap_deg(_num(o, "azFromCenterDeg", 275.0))
	var shelter := _clamp(_num(o, "gullyShelter01", 0.0), 0.0, 1.0)
	var wnw := 1.0 - _smooth(35.0, 145.0, _ang_diff_deg(az, 282.0))
	var alt := _smooth(12.0, 180.0, elev) * (0.75 + 0.25 * _smooth(200.0, 820.0, elev))
	var shear := _clamp((0.36 + 0.64 * wnw) * alt * (1.0 - 0.68 * shelter), 0.0, 1.0)
	return {
		"shear01": _fx(shear, 4),
		"leanRad": _fx(0.12 + 0.44 * shear, 4),
		"leanDirAzDeg": 102,
		"shipKneeGrade01": _fx(_clamp(_smooth(0.35, 0.85, shear), 0.0, 1.0), 3),
	}


# 6. Drift-sown coconut strands in the ESE/SSE wave-shadow coves (+3..+45 m; none on the WNW rampart or the plug)
static func coconutStrandAt(o: Dictionary = {}) -> Dictionary:
	var exposed := false if o.get("exposedWNW") == null else bool(o["exposedWNW"])
	var has_sea := true if o.get("hasSea") == null else bool(o["hasSea"])
	var elev := _num(o, "elevASL", 10.0)
	var sea_clear := _num(o, "seaClearM", elev)
	var slope := _num(o, "slope", 0.18)
	var dike01 := _num(o, "dikeRib01", 0.0)
	var az := _wrap_deg(_num(o, "azFromCenterDeg", 135.0))
	var shadow := _clamp(1.0 - _smooth(48.0, 125.0, _ang_diff_deg(az, 132.0)), 0.0, 1.0)

	var ok := (not exposed) and has_sea and sea_clear >= 2.6 and elev >= 2.6 and elev <= 48.0 and slope <= 0.68 and dike01 < 0.68
	var elev_suit := _smooth(2.2, 6.0, elev) * (1.0 - _smooth(32.0, 49.0, elev))
	var slope_suit := 1.0 - _smooth(0.28, 0.70, slope)
	var suit := _fx(_clamp((0.56 + 0.44 * shadow) * elev_suit * slope_suit * (1.0 - 0.55 * dike01), 0.0, 1.0), 4) if ok else 0.0
	return {
		"strandOk": ok,
		"suitability01": suit,
		"waveShadow01": _fx(shadow, 4),
		"elevASL": _fx(elev, 2),
	}
