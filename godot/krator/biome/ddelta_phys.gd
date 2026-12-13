extends RefCounted
## Pure engine-neutral GDScript tsunami drag, hydro-elasticity, estuarine mixing & amber-scour physics for Double Delta
## (`godot/krator/biome/ddelta_phys.gd`, twin of `biomes/doubledelta/src/40-biome-ddelta-phys.js` & `41-biome-ddelta-sites.js`).
##
## Locked geological & cultural invariants (`CROOK-RIA-DECISIONS.md` §2.1):
##   - Flat, island-less `95.3%` sedimentary `< +25 m` alluvial delta bowl (`0` basalt sea-stacks east of `X = 514`)
##   - `0` permanent `class == "building"` structures `< +45 m` in the bowl (ephemeral bamboo racks/sluices/weirs/chimes only)
##   - Crisp `+38.0 m` tsunami woody trimline & `>= +65 m` safe loess-capped carbonate `Ria Sound` permanent settlement bluff

const G_KRATOR: float = 7.4
const RHO_WATER: float = 1024.0

const TIERS: Dictionary = {
	1: {"crest0": 6.5, "drawdown0": 3.5, "returnYrs": 5, "decayKm": 38.0},
	2: {"crest0": 21.0, "drawdown0": 14.0, "returnYrs": 27, "decayKm": 62.0},
	3: {"crest0": 48.0, "drawdown0": 22.0, "returnYrs": 220, "decayKm": 95.0},
}

const SITES: Dictionary = {
	"bioherm": {
		"key": "bioherm",
		"alias": "braid",
		"name": "Outer-Mid Ghost-Tsunami Sponge-Bioherm and Sea-Pen Delta Flats",
		"px": [556, 160],
		"base": 3.8,
		"atm": 1.60,
		"koppen": "Am",
		"rain": 2557.0,
		"province": "sedimentary",
		"oceanDistKm": 18.0,
		"wnwExposure01": 0.78,
		"qLocalM3s": 4850.0,
		"geology": {"clay": 255, "coal": 228, "peat": 158, "silica": 150, "amber": 120, "bitumen": 64, "ultramafic": 0, "nickel": 0},
		"seed": 0x5D1A01,
	},
	"bitumen": {
		"key": "bitumen",
		"alias": "scour",
		"name": "Bitumen Tar-Seeps and Blue-Clay Ria-Amber Scour-Channels",
		"px": [572, 130],
		"base": 3.4,
		"atm": 1.60,
		"koppen": "Am",
		"rain": 2463.0,
		"province": "sedimentary",
		"oceanDistKm": 26.0,
		"wnwExposure01": 0.72,
		"qLocalM3s": 1940.0,
		"geology": {"clay": 255, "coal": 228, "peat": 158, "silica": 150, "amber": 120, "bitumen": 118, "oil": 146, "ultramafic": 0, "nickel": 0},
		"seed": 0x5D1A02,
	},
	"throat": {
		"key": "throat",
		"name": "Ria Sound Inner Bluff Gate and Delta Throat Overlook",
		"px": [626, 140],
		"base": 41.3,
		"atm": 1.58,
		"koppen": "Am",
		"rain": 2259.0,
		"province": "sedimentary",
		"oceanDistKm": 58.0,
		"wnwExposure01": 0.52,
		"qLocalM3s": 6230.0,
		"geology": {"clay": 255, "coal": 169, "peat": 112, "silica": 150, "amber": 108, "bitumen": 52, "oil": 102, "ultramafic": 0, "nickel": 0},
		"seed": 0x5D1A04,
	},
	"bar": {
		"key": "bar",
		"name": "Outer Surf-Bar and Sea-Byssus Shell-Lag Mouth",
		"px": [516, 172],
		"base": 2.6,
		"atm": 1.60,
		"koppen": "Am",
		"rain": 2384.0,
		"province": "sedimentary",
		"oceanDistKm": 2.0,
		"wnwExposure01": 0.96,
		"qLocalM3s": 4850.0,
		"geology": {"clay": 255, "coal": 205, "silica": 150, "ultramafic": 0, "nickel": 0},
		"seed": 0x5D1A03,
	},
	"lip": {
		"key": "lip",
		"name": "Western Serpentinite Fault-Lip Contact Cove",
		"px": [512, 160],
		"base": 6.1,
		"atm": 1.60,
		"koppen": "Am",
		"rain": 2369.0,
		"province": "ultramafic",
		"oceanDistKm": 4.0,
		"wnwExposure01": 0.88,
		"qLocalM3s": 1420.0,
		"geology": {"clay": 255, "ultramafic": 255, "nickel": 180, "jade": 150},
		"seed": 0x5D1A05,
	},
}

const STATION_ALIASES: Dictionary = {
	"braid": "bioherm",
	"scour": "bitumen",
}


static func resolve_station_id(station_id: String) -> String:
	return str(STATION_ALIASES.get(station_id, station_id))


static func site_for(station_id: String) -> Dictionary:
	var sid := resolve_station_id(station_id)
	return SITES.get(sid, SITES["bioherm"])


static func _ss(a: float, b: float, x: float) -> float:
	if is_equal_approx(a, b):
		return 1.0 if x >= b else 0.0
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _fx(v: float, n: int) -> float:
	var p := pow(10.0, n)
	var s := -1.0 if v < 0.0 else 1.0
	return s * floor(absf(v) * p + 0.5) / p


static func trimline_at(c: Dictionary = {}) -> Dictionary:
	var dist_km := maxf(0.0, float(c.get("oceanDistKm", 20.0)))
	var exp01 := clampf(float(c.get("wnwExposure01", 0.7)), 0.0, 1.0)
	var atten := exp(-dist_km / 75.0)
	var min_woody := 25.0 + 33.0 * exp01 * atten
	var safe_town := maxf(45.0, 45.0 + 20.0 * (0.4 + 0.6 * exp01))
	return {
		"minWoodyElevM": _fx(min_woody, 2),
		"safeTownElevM": _fx(safe_town, 2),
	}


static func bore_at(c: Dictionary = {}) -> Dictionary:
	var tier := int(c.get("tier", 2))
	var t_rec: Dictionary = TIERS.get(tier, TIERS[2])
	var elev_m := float(c.get("elevM", 3.0))
	var dist_km := maxf(0.0, float(c.get("oceanDistKm", 22.0)))
	var exp01 := clampf(float(c.get("wnwExposure01", 0.75)), 0.0, 1.0)
	var atten := exp(-dist_km / float(t_rec["decayKm"])) * (0.52 + 0.48 * exp01)
	var crest_m := float(t_rec["crest0"]) * atten
	var runup_m := crest_m * (1.0 + 0.18 * _ss(5.0, 35.0, elev_m))
	var depth_m := maxf(0.0, runup_m - elev_m)
	var vel_ms := 1.18 * sqrt(G_KRATOR * depth_m) * (0.72 + 0.28 * exp01) if depth_m > 0.05 else 0.0
	var shear_pa := 0.5 * RHO_WATER * 0.0085 * vel_ms * vel_ms
	var drawdown_m := float(t_rec["drawdown0"]) * exp(-dist_km / 55.0) * (0.45 + 0.55 * exp01)
	var trim := trimline_at({"oceanDistKm": dist_km, "wnwExposure01": exp01})
	var woody_surv := elev_m >= float(trim["minWoodyElevM"]) and depth_m < 2.5 and shear_pa < 180.0
	return {
		"tier": tier,
		"crestM": _fx(crest_m, 3),
		"depthM": _fx(depth_m, 3),
		"velMs": _fx(vel_ms, 3),
		"shearPa": _fx(shear_pa, 2),
		"drawdownM": _fx(drawdown_m, 2),
		"returnYrs": int(t_rec["returnYrs"]),
		"woodySurvival": woody_surv,
	}


static func salinity_at(c: Dictionary = {}) -> Dictionary:
	var q := maxf(0.0, float(c.get("qLocalM3s", 4850.0)))
	var dist_km := maxf(0.0, float(c.get("oceanDistKm", 24.0)))
	var chan_m := maxf(0.0, float(c.get("channelDistM", 80.0)))
	var tide := clampf(float(c.get("tide01", 0.5)), 0.0, 1.0)
	var monsoon := clampf(float(c.get("monsoon01", 0.5)), 0.0, 1.0)
	var fresh_push := (q / 4850.0) * (0.75 + 0.55 * monsoon)
	var salt_front_km := 18.0 * maxf(0.25, 1.35 - 0.55 * fresh_push) + 8.0 * tide
	var marine_frac := exp(-maxf(0.0, dist_km - 2.0) / maxf(4.0, salt_front_km))
	var marsh_hold := _ss(40.0, 450.0, chan_m) * 0.14 * (1.0 - 0.5 * monsoon)
	var psu := clampf(34.5 * clampf(marine_frac + marsh_hold, 0.0, 1.0), 0.2, 34.5)
	var river_frac := 1.0 - psu / 34.5
	var silica_mgl := clampf(3.5 + 23.5 * pow(river_frac, 0.65) * (0.82 + 0.18 * _ss(600.0, 3000.0, q)), 2.5, 28.0)
	var carb_alk := clampf(1.9 + 1.4 * river_frac, 1.8, 3.4)
	var mix_peak := sin(clampf(psu / 34.5, 0.0, 1.0) * PI)
	var plankton01 := clampf(0.32 + 0.68 * mix_peak, 0.0, 1.0)
	var silt01 := clampf((0.25 + 0.75 * river_frac) * (1.0 - 0.35 * _ss(80.0, 600.0, chan_m)), 0.05, 1.0)
	return {
		"psu": _fx(psu, 2),
		"silicaMgL": _fx(silica_mgl, 2),
		"carbonateAlk": _fx(carb_alk, 2),
		"plankton01": _fx(plankton01, 3),
		"silt01": _fx(silt01, 3),
	}


static func elasticity(c: Dictionary = {}) -> Dictionary:
	var form := str(c.get("form", "sponge-bioherm"))
	var h := maxf(0.1, float(c.get("heightM", 2.5)))
	var spongin := clampf(float(c.get("spongin01", 0.65)), 0.0, 1.0)
	var spicule := clampf(float(c.get("spiculeSi01", 0.6)), 0.0, 1.0)
	var tether := maxf(0.0, float(c.get("tetherLenM", 22.0)))
	var depth := maxf(0.0, float(c.get("depthM", 16.0)))
	var vel := maxf(0.0, float(c.get("velMs", 10.0)))
	var dyn_p := 0.5 * RHO_WATER * vel * vel

	if form == "woody-tree":
		var drag_w := pow(vel / maxf(1.0, vel), -0.18) * 0.88 if vel > 0.0 else 1.0
		var bend_w := clampf(vel * 2.4, 0.0, 38.0)
		var mom := dyn_p * h * minf(h, depth)
		var intact_w := depth < 2.5 or (vel < 5.2 and mom < 38000.0)
		return {"bendDeg": _fx(bend_w, 1), "compress01": 0.0, "dragRatio": _fx(drag_w, 3), "intact": intact_w, "recoverMin": 4 if intact_w else -1}
	if form == "sponge-bioherm":
		var comp := clampf((dyn_p / 95000.0) * (0.42 + 0.28 * spongin - 0.14 * spicule), 0.0, 0.56)
		var drag_s := clampf(1.0 - 0.68 * comp, 0.24, 1.0)
		var bend_s := clampf(vel * 1.3 * spongin, 0.0, 22.0)
		var intact_s := spongin >= 0.25 and spicule >= 0.2 and vel <= 18.0
		return {"bendDeg": _fx(bend_s, 1), "compress01": _fx(comp, 3), "dragRatio": _fx(drag_s, 3), "intact": intact_s, "recoverMin": 12}
	if form == "seapen-whip":
		var bend_p := 4.0 if vel <= 0.2 else clampf(82.0 + 6.0 * _ss(3.0, 14.0, vel), 15.0, 88.5)
		var drag_p := 1.0 if vel <= 0.2 else clampf(0.065 + 0.045 * exp(-vel / 5.0), 0.06, 0.115)
		var intact_p := vel <= 20.0 and h <= 4.5
		return {"bendDeg": _fx(bend_p, 1), "compress01": 0.18, "dragRatio": _fx(drag_p, 3), "intact": intact_p, "recoverMin": 3}
	if form == "tethered-mat":
		var intact_m := tether >= depth and vel <= 17.0
		return {"bendDeg": 78.0, "compress01": 0.12, "dragRatio": 0.16 if intact_m else 0.95, "intact": intact_m, "recoverMin": 18 if intact_m else -1}
	if form == "byssus-bivalve":
		var intact_b := vel <= 16.5
		return {"bendDeg": _fx(clampf(vel * 1.1, 0.0, 16.0), 1), "compress01": 0.05, "dragRatio": 0.14, "intact": intact_b, "recoverMin": 1}
	return {"bendDeg": 0.0, "compress01": 0.0, "dragRatio": 1.0, "intact": false, "recoverMin": -1}


static func scour_expose(c: Dictionary = {}) -> Dictionary:
	var elev_m := float(c.get("elevM", 1.5))
	var slope := maxf(0.0, float(c.get("backwashSlope", 0.04)))
	var yrs := maxf(0.0, float(c.get("yearsSinceMega", 18.0)))
	var coal := clampf(float(c.get("coalByte", 228.0)), 0.0, 255.0) / 255.0
	var clay := clampf(float(c.get("clayByte", 255.0)), 0.0, 255.0) / 255.0
	var oil := clampf(float(c.get("oilByte", 118.0)), 0.0, 255.0) / 255.0
	var amb := clampf(float(c.get("amberByte", 120.0)), 0.0, 255.0) / 255.0

	var fresh := exp(-yrs / 95.0)
	var trench := _ss(4.2, -1.8, elev_m) * (0.45 + 0.55 * _ss(0.01, 0.14, slope))
	var blue_clay01 := clampf(clay * trench * (0.55 + 0.45 * fresh), 0.0, 1.0)
	var amber_lag01 := clampf(blue_clay01 * (amb / 0.47) * _ss(3.0, -0.8, elev_m) * 0.92, 0.0, 1.0)
	var lignite01 := clampf(coal * _ss(0.03, 0.18, slope) * _ss(-1.0, 1.2, elev_m) * _ss(6.5, 3.5, elev_m), 0.0, 1.0)
	var bitumen01 := clampf((oil / 0.58) * _ss(-0.5, 1.2, elev_m) * _ss(7.0, 3.8, elev_m) * (1.0 - 0.5 * _ss(0.12, 0.3, slope)), 0.0, 1.0)
	var mire01 := clampf(blue_clay01 * _ss(1.6, -1.5, elev_m) * (1.0 - _ss(0.08, 0.22, slope)) * fresh, 0.0, 1.0)
	return {
		"blueClay01": _fx(blue_clay01, 3),
		"amberLag01": _fx(amber_lag01, 3),
		"ligniteLedge01": _fx(lignite01, 3),
		"bitumenSeep01": _fx(bitumen01, 3),
		"mireDanger01": _fx(mire01, 3),
	}


static func ecotone_at(c: Dictionary = {}) -> Dictionary:
	var elev_m := float(c.get("elevM", 3.0))
	var psu := clampf(float(c.get("psu", 12.0)), 0.0, 35.0)
	var ni_ppm := maxf(0.0, float(c.get("niPpm", 18.0)))
	var shear := maxf(0.0, float(c.get("boreShearPa", 420.0)))
	var silica := maxf(0.0, float(c.get("silicaMgL", 20.0)))
	var min_woody := float(c.get("minWoodyElevM", 38.0))

	var woody_ok := elev_m >= min_woody and shear < 180.0
	var arch_ultra_ok := ni_ppm >= 600.0 and elev_m >= 1.5
	var sponge_ok := not arch_ultra_ok and elev_m >= -1.2 and elev_m <= 16.0 and psu >= 1.5 and psu <= 28.0 and silica >= 14.0
	var seapen_ok := not arch_ultra_ok and elev_m >= -3.5 and elev_m <= 4.2 and psu >= 6.0 and psu <= 34.5
	var byssus_ok := not arch_ultra_ok and elev_m >= -2.5 and elev_m <= 4.8 and psu >= 16.0

	var zone := "spongebraid"
	if elev_m >= min_woody:
		zone = "riabluff"
	elif arch_ultra_ok:
		zone = "serpentlip"
	elif float(c.get("amberLag01", 0.0)) > 0.3 or float(c.get("bitumenSeep01", 0.0)) > 0.35:
		zone = "scourseep"
	elif psu >= 20.0 and elev_m <= 4.5:
		zone = "surfbar"
	elif elev_m <= 2.2 and psu >= 9.0:
		zone = "seapenflat"
	elif psu < 8.5 and elev_m >= 1.8:
		zone = "peatmat"

	var krator_share := clampf(0.68 * _ss(28.0, 6.0, elev_m) + 0.22 * _ss(4.0, 24.0, psu) - (0.45 if woody_ok else 0.0), 0.08, 0.92)
	return {
		"zone": zone,
		"woodyOk": woody_ok,
		"spongeOk": sponge_ok,
		"seapenOk": seapen_ok,
		"byssusOk": byssus_ok,
		"archUltramaficOk": arch_ultra_ok,
		"earthShare": _fx(1.0 - krator_share, 3),
		"kratorShare": _fx(krator_share, 3),
	}


static func coconut_strand_at(c: Dictionary = {}) -> Dictionary:
	var elev_m := float(c.get("elevM", 3.2))
	var water_m := float(c.get("waterM", -1e9))
	var ref_w := water_m if water_m > -1e8 else float(c.get("nearWaterM", 1.2))
	var clear_m := elev_m - ref_w
	var chenier01 := clampf(float(c.get("chenier01", 0.4)), 0.0, 1.0)
	var bitumen01 := clampf(float(c.get("bitumen01", 0.0)), 0.0, 1.0)
	var mire01 := clampf(float(c.get("mire01", 0.0)), 0.0, 1.0)
	var slope := maxf(0.0, float(c.get("slope", 0.05)))
	var psu := clampf(float(c.get("psu", 14.0)), 0.0, 35.0)
	var strand_ok := water_m < -1e8 and clear_m > 1.2 and elev_m >= 2.25 and elev_m <= 22.0 and chenier01 >= 0.16 and bitumen01 < 0.10 and mire01 < 0.10 and slope <= 0.38 and psu <= 34.5
	var suit := clampf((0.35 + 0.65 * chenier01) * _ss(1.2, 2.4, clear_m) * (1.0 - 0.5 * _ss(0.18, 0.38, slope)), 0.0, 1.0) if strand_ok else 0.0
	return {
		"strandOk": strand_ok,
		"clearM": _fx(clear_m, 2),
		"suitability01": _fx(suit, 3),
	}
