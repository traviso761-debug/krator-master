extends RefCounted
## OUTLANDS POWER-VORONOI COLONIAL MYCELIUM ENGINE (`godot/outlands_region/ol_colony_voronoi.gd`)
##
## Direct, deterministic GDScript port of `biomes/outlands/src/48-outl-colony.js` (`OUTLCOL`),
## `50-outl-species.js` (`OUTL.TYPES` & `OUTL.SPECIES`), and `98-host-views.js` (`COLCHK`).
##
## Enforces every canonical rule of `biomes/outlands/PLAN.md` §4 ("The colony rule" & "Territories and seams"):
##   1. Nine colonial fungoid types (`veil`, `mast`, `copper`, `nursery`, `steppe`, `wadi`, `salt`, `river`, `rim`),
##      raising 32 role-specialized forms (`collector`, `drinker`, `breeder`, plus type-specific 4th role:
##      `runner`, `warden`, `miner`, `nurse`, or `pump`).
##   2. Three non-colonial solitary decomposers (`logcrust`, `bonebloom`, `glowtubes`) carrying `colony = ""` (`null`).
##   3. Three ancestral Earth-like crops (`palm`, `willow`, `fieldweed`) restricted strictly to `outlands/river`
##      and `outland-gate` (`0` in wild Outlands stations!).
##   4. Weighted Power-Voronoi territories (`pw = d^2 - R^2`) warped by deterministic `KRand` FBM noise,
##      separated by `2-8 m` bare dark `#2a2026` zone-line `seam` strips where ONLY `warden`s (`combmast`,
##      scarlet `ember`) and Coyote contour-carved boundary milestones may stand!

const KRand := preload("res://tests/rand/krand.gd")

const COLONY_TYPES: Dictionary = {
	"veil": {
		"name": "Veil colony", "zone": "Z3->Z2/Z5", "reach": Vector2(68.0, 195.0),
		"forms": {"collector": "fogpelt", "drinker": "veilcap", "breeder": "lantern", "runner": "pleatcol"},
		"fourth": "runner", "tint": Color(0.42, 0.35, 0.56),
	},
	"mast": {
		"name": "Mast colony", "zone": "Z2", "reach": Vector2(62.0, 175.0),
		"forms": {"collector": "deckcap", "drinker": "curtain", "breeder": "capshrub", "warden": "combmast"},
		"fourth": "warden", "tint": Color(0.32, 0.52, 0.42),
	},
	"copper": {
		"name": "Copper colony", "zone": "S4/Z5", "reach": Vector2(54.0, 165.0),
		"forms": {"collector": "greenfan", "drinker": "drums", "breeder": "tqshelf", "miner": "lacecrust"},
		"fourth": "miner", "tint": Color(0.42, 0.58, 0.46),
	},
	"nursery": {
		"name": "Nursery colony", "zone": "N2/Z5", "reach": Vector2(58.0, 170.0),
		"forms": {"collector": "rosette", "drinker": "gallstack", "breeder": "podtower", "nurse": "broodpad"},
		"fourth": "nurse", "tint": Color(0.58, 0.48, 0.38),
	},
	"steppe": {
		"name": "Steppe colony", "zone": "Z4", "reach": Vector2(64.0, 185.0),
		"forms": {"collector": "needlefur", "drinker": "greycush", "breeder": "sacbrush", "warden": "ember"},
		"fourth": "warden", "tint": Color(0.56, 0.45, 0.34),
	},
	"wadi": {
		"name": "Wadi colony", "zone": "Z7", "reach": Vector2(46.0, 135.0),
		"forms": {"collector": "ribbon", "drinker": "bellpool", "runner": "stilt"},
		"fourth": "runner", "tint": Color(0.52, 0.58, 0.36),
	},
	"salt": {
		"name": "Salt colony", "zone": "Z6", "reach": Vector2(64.0, 185.0),
		"forms": {"collector": "brinefilm", "drinker": "glasstube", "breeder": "saltfan", "pump": "saltfan"},
		"fourth": "pump", "tint": Color(0.76, 0.52, 0.58),
	},
	"river": {
		"name": "River colony", "zone": "Z1", "reach": Vector2(58.0, 175.0),
		"forms": {"collector": "mirepad", "drinker": "pipereed", "breeder": "glowbell"},
		"fourth": "", "tint": Color(0.34, 0.52, 0.36),
	},
	"rim": {
		"name": "Rim colony", "zone": "Z8", "reach": Vector2(62.0, 180.0),
		"forms": {"collector": "icecrust", "drinker": "frostpuff", "runner": "pebblemat"},
		"fourth": "runner", "tint": Color(0.42, 0.45, 0.52),
	},
}

const SPECIES_META: Dictionary = {
	# Veil colony
	"fogpelt":   {"name": "Fog pelt",       "type": "veil",    "role": "collector", "koppen": ["Dfb"],             "harvest": "none",                        "is_tree": false, "glow": ""},
	"veilcap":   {"name": "Veil cap",       "type": "veil",    "role": "drinker",   "koppen": ["Dfb"],             "harvest": "fibre (threads), drip water", "is_tree": true,  "glow": ""},
	"lantern":   {"name": "Lantern stalk",  "type": "veil",    "role": "breeder",   "koppen": ["Dfb"],             "harvest": "none",                        "is_tree": true,  "glow": "gold"},
	"pleatcol":  {"name": "Pleat column",   "type": "veil",    "role": "runner",    "koppen": ["Dfb","Cfa","BWk"], "harvest": "drinking water cistern",      "is_tree": true,  "glow": ""},
	# Mast colony
	"deckcap":   {"name": "Deck cap",       "type": "mast",    "role": "collector", "koppen": ["Cfa","Dfb"],       "harvest": "fibre, fodder",               "is_tree": true,  "glow": ""},
	"curtain":   {"name": "Curtain weed",   "type": "mast",    "role": "drinker",   "koppen": ["Cfa","Dfb"],       "harvest": "fibre",                       "is_tree": false, "glow": ""},
	"capshrub":  {"name": "Cap-shrub",      "type": "mast",    "role": "breeder",   "koppen": ["Cfa","Dfb"],       "harvest": "fodder",                      "is_tree": false, "glow": ""},
	"combmast":  {"name": "Comb mast",      "type": "mast",    "role": "warden",    "koppen": ["Cfa","Dfb"],       "harvest": "gum (incense & sealant)",     "is_tree": true,  "glow": ""},
	# Copper colony
	"greenfan":  {"name": "Green fan",      "type": "copper",  "role": "collector", "koppen": ["BWk"],             "harvest": "none",                        "is_tree": false, "glow": ""},
	"drums":     {"name": "Drum cluster",   "type": "copper",  "role": "drinker",   "koppen": ["BWk","BSk"],       "harvest": "drinking water, roasted pith","is_tree": false, "glow": ""},
	"tqshelf":   {"name": "Turquoise shelf","type": "copper",  "role": "breeder",   "koppen": ["BWk"],             "harvest": "ore tell indicator",          "is_tree": false, "glow": ""},
	"lacecrust": {"name": "Lace crust",     "type": "copper",  "role": "miner",     "koppen": ["BWk"],             "harvest": "dye (blue-green pigment)",    "is_tree": false, "glow": ""},
	# Wadi colony
	"ribbon":    {"name": "Ribbon mat",     "type": "wadi",    "role": "collector", "koppen": ["BWk","BSk"],       "harvest": "fodder",                      "is_tree": false, "glow": ""},
	"bellpool":  {"name": "Bell pool",      "type": "wadi",    "role": "drinker",   "koppen": ["BWk","BSk"],       "harvest": "rainwater cup",               "is_tree": false, "glow": ""},
	"stilt":     {"name": "Stilt mound",    "type": "wadi",    "role": "runner",    "koppen": ["BWk"],             "harvest": "none",                        "is_tree": false, "glow": ""},
	# Nursery colony
	"rosette":   {"name": "Crust rosette",  "type": "nursery", "role": "collector", "koppen": ["BWk","BSk"],       "harvest": "none",                        "is_tree": false, "glow": ""},
	"gallstack": {"name": "Gall stack",     "type": "nursery", "role": "drinker",   "koppen": ["BWk"],             "harvest": "tannin galls",                "is_tree": false, "glow": ""},
	"podtower":  {"name": "Pod tower",      "type": "nursery", "role": "breeder",   "koppen": ["BWk","BSk"],       "harvest": "wax, grub-bread",             "is_tree": true,  "glow": ""},
	"broodpad":  {"name": "Brood pad",      "type": "nursery", "role": "nurse",     "koppen": ["BWk"],             "harvest": "none (taboo)",                "is_tree": false, "glow": ""},
	# Steppe colony
	"needlefur": {"name": "Needle fur",     "type": "steppe",  "role": "collector", "koppen": ["BSk"],             "harvest": "fodder, thatch",              "is_tree": false, "glow": ""},
	"greycush":  {"name": "Grey cushion",   "type": "steppe",  "role": "drinker",   "koppen": ["BSk","ET"],        "harvest": "fodder, tinder",              "is_tree": false, "glow": ""},
	"sacbrush":  {"name": "Sac brush",      "type": "steppe",  "role": "breeder",   "koppen": ["BSk","BWk"],       "harvest": "fodder",                      "is_tree": false, "glow": ""},
	"ember":     {"name": "Ember scrub",    "type": "steppe",  "role": "warden",    "koppen": ["BSk","BWk"],       "harvest": "dye (scarlet pigment)",       "is_tree": false, "glow": ""},
	# Salt colony
	"brinefilm": {"name": "Brine film",     "type": "salt",    "role": "collector", "koppen": ["BSk","BWk"],       "harvest": "none",                        "is_tree": false, "glow": ""},
	"glasstube": {"name": "Glass tube",     "type": "salt",    "role": "drinker",   "koppen": ["BSk","BWk"],       "harvest": "drinking water canteen",      "is_tree": false, "glow": ""},
	"saltfan":   {"name": "Salt fan",       "type": "salt",    "role": "pump",      "koppen": ["BSk","BWk"],       "harvest": "scraped culinary salt",       "is_tree": false, "glow": ""},
	# River colony
	"mirepad":   {"name": "Mire pad",       "type": "river",   "role": "collector", "koppen": ["BSh","Cfa"],       "harvest": "boiled pad pith",             "is_tree": false, "glow": ""},
	"pipereed":  {"name": "Pipe reed",      "type": "river",   "role": "drinker",   "koppen": ["BSh","Cfa"],       "harvest": "fibre, roofing & thatch",     "is_tree": true,  "glow": ""},
	"glowbell":  {"name": "Glow bell",      "type": "river",   "role": "breeder",   "koppen": ["BSh","Cfa"],       "harvest": "night shallows marker",       "is_tree": false, "glow": "cyan"},
	# Rim colony
	"icecrust":  {"name": "Ice crust",      "type": "rim",     "role": "collector", "koppen": ["ET","Dfb"],        "harvest": "none",                        "is_tree": false, "glow": ""},
	"frostpuff": {"name": "Frost puff",     "type": "rim",     "role": "drinker",   "koppen": ["ET","Dfb"],        "harvest": "insulation & dry tinder",     "is_tree": false, "glow": ""},
	"pebblemat": {"name": "Pebble mat",     "type": "rim",     "role": "runner",    "koppen": ["ET","BWk"],        "harvest": "none",                        "is_tree": false, "glow": ""},
	# Solitary decomposers (`type = ""` -> non-colonial!)
	"logcrust":  {"name": "Log crust",      "type": "",        "role": "decomposer","koppen": ["Dfb","Cfa"],       "harvest": "medicinal styptic powder",    "is_tree": false, "glow": ""},
	"bonebloom": {"name": "Bone bloom",     "type": "",        "role": "decomposer","koppen": ["BWk","BSk"],       "harvest": "reagent alkaloid extract",    "is_tree": false, "glow": ""},
	"glowtubes": {"name": "Glow tubes",     "type": "",        "role": "decomposer","koppen": ["Dfb","Cfa"],       "harvest": "cave lamp marker",            "is_tree": false, "glow": "orange"},
	# Ancestral Earth-like crops (`river` & `outland-gate` ONLY!) & Gate ecotone trees
	"palm":      {"name": "Spring palm",    "type": "",        "role": "earth_crop","koppen": ["BSh","Cfa"],       "harvest": "dates, frond fibre",          "is_tree": true,  "glow": ""},
	"willow":    {"name": "Withy willow",   "type": "",        "role": "earth_crop","koppen": ["Cfa","BSh"],       "harvest": "basketry osiers",             "is_tree": true,  "glow": ""},
	"fieldweed": {"name": "Field weeds",    "type": "",        "role": "earth_crop","koppen": ["Cfa","BSh"],       "harvest": "grain & pulses",              "is_tree": false, "glow": ""},
	"gate_larch":{"name": "Banner larch",   "type": "",        "role": "gate_wood", "koppen": ["Cfa","Dfc"],       "harvest": "timber",                      "is_tree": true,  "glow": ""},
	"gate_silk": {"name": "Silkhead broadleaf","type": "",     "role": "gate_wood", "koppen": ["Cfa"],             "harvest": "wild spider-silk host",       "is_tree": true,  "glow": ""},
}

var station_id: String = "fog-wall"
var seed_u: int = 5100
var cell_m: float = 92.0
var warp_m: float = 16.0
var warp_scale: float = 1.0 / 95.0
var seam_range: Vector2 = Vector2(2.4, 7.6)
var colonies: Array[Dictionary] = []


static func _hash_u(a: int, b: int, c: int = 0, d: int = 0) -> float:
	var h: int = ((a * 374761393) + (b * 668265263) + (c * 2147483647) + (d * 1274126177)) & 0x7FFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7FFFFFFF
	return float(h ^ (h >> 16)) / float(0x7FFFFFFF)


static func _vn2(x: float, z: float, salt: int) -> float:
	var ix := int(floor(x))
	var iz := int(floor(z))
	var fx := x - float(ix)
	var fz := z - float(iz)
	var ux := fx * fx * fx * (fx * (fx * 6.0 - 15.0) + 10.0)
	var uz := fz * fz * fz * (fz * (fz * 6.0 - 15.0) + 10.0)
	var v00 := _hash_u(ix, iz, salt, 17)
	var v10 := _hash_u(ix + 1, iz, salt, 17)
	var v01 := _hash_u(ix, iz + 1, salt, 17)
	var v11 := _hash_u(ix + 1, iz + 1, salt, 17)
	return lerpf(lerpf(v00, v10, ux), lerpf(v01, v11, ux), uz)


static func _fbm2(x: float, z: float, salt: int) -> float:
	return 0.65 * _vn2(x, z, salt) + 0.35 * _vn2(x * 2.13 + 3.7, z * 2.13 - 2.3, salt + 31)


func is_ore_bed(x: float, z: float, sampler: RefCounted) -> bool:
	if sampler == null:
		return true
	var h := float(sampler.call("terrain_h", x, z))
	if station_id == "house":
		return z < 34.0
	elif station_id == "gems":
		var qd := Vector2((x - 4.0) * 0.90, (z + 8.0) * 1.08).length()
		if qd < 74.0:
			return true
		for sp: Vector3 in [Vector3(-58.0, 36.0, 25.0), Vector3(64.0, 34.0, 23.0), Vector3(-62.0, -48.0, 21.0)]:
			if Vector2(x - sp.x, z - sp.y).length() < sp.z:
				return true
		return h > 2280.0 or absf(sin(h * 0.85 + x * 0.04)) > 0.38
	elif station_id == "fog-wall":
		var pd := Vector2((x + 76.0) * 0.92, (z - 86.0) * 1.08).length()
		if pd < 52.0 or Vector2(x - 104.0, z - 96.0).length() < 58.0:
			return true
		return z > 35.0 and h < 3330.0
	return false


func is_wadi_zone(x: float, z: float) -> int:
	## Returns `2` on wadi channel floor/bars (core), `1` on wadi banks/fans (runner reach for `stilt`!), `0` outside.
	if station_id == "fog-wall":
		var wd := absf(x - 12.0 * sin(z * 0.018 + 0.4))
		if z > -15.0 and wd < 8.5:
			return 2
		elif z > -25.0 and wd < 18.5:
			return 1
	elif station_id == "gems":
		var wd2 := absf(z - (72.0 + 10.0 * sin(x * 0.020)))
		if wd2 < 8.0:
			return 2
		elif wd2 < 17.5:
			return 1
	return 0


func allow(type_key: String, x: float, z: float, sampler: RefCounted) -> int:
	## Canonical `allow(type, x, z)` -> `2` (core), `1` (cord reach for runners), `0` (disallowed).
	var h := float(sampler.call("terrain_h", x, z)) if sampler != null else 3300.0
	var wz := is_wadi_zone(x, z)
	if type_key == "wadi":
		return wz
	if wz == 2 or (wz == 1 and _vn2(x * 0.09, z * 0.09, 77) > 0.36):
		return 0

	match station_id:
		"fog-wall":
			# Showcases all 9 colony types across the Fog Rim -> Fog Belt -> Mast Band -> Gem Shoulder / Niches!
			if type_key == "rim":
				return 2 if z < -155.0 else (1 if z < -108.0 else 0)
			elif type_key == "veil":
				return 2 if (z >= -132.0 and z < -42.0) else (1 if (z >= -42.0 and z < 48.0) else 0)
			elif type_key == "mast":
				return 2 if (z >= -26.0 and z < 66.0) else 0
			elif type_key == "river":
				return 2 if Vector2(x - 54.0, z - 78.0).length() < 46.0 else 0
			elif type_key == "salt":
				return 2 if (x > 115.0 and z > 125.0) else 0
			elif type_key == "nursery":
				return 2 if (x < -118.0 and z > 18.0 and z < 145.0) else 0
			elif type_key == "steppe":
				return 2 if (x > 78.0 and z > 15.0 and z <= 135.0) else 0
			elif type_key == "copper":
				return 2 if (z > 32.0 and Vector2(x - 54.0, z - 78.0).length() >= 40.0) else 0
		"river":
			var rx := x - (8.0 + 12.0 * sin(z * 0.018))
			var near_water := (absf(rx) < 34.0) or (z > 40.0 and x > -48.0)
			if type_key == "river":
				return 2 if near_water else 0
			elif type_key == "mast":
				return 2 if ((x > 16.0 and x < 106.0) or z < -55.0) else 0
			elif type_key == "veil":
				return 2 if (x >= 132.0) else (1 if x >= 92.0 else 0)
		"gems":
			if type_key == "copper":
				return 2
			elif type_key == "steppe":
				return 2 if (z < -52.0 or x > 82.0) else 0
		"plains":
			var pan_d := Vector2((x - 86.0) / 108.0, (z - 88.0) / 96.0).length()
			if type_key == "salt":
				return 2 if pan_d < 1.04 else 0
			elif type_key == "steppe":
				return 2 if (pan_d >= 0.88 and z > -108.0) else 0
			elif type_key == "copper":
				return 2 if (x < -88.0 and z > 42.0) else 0
			elif type_key == "rim":
				return 2 if (z < -138.0) else (1 if z <= -92.0 else 0)
		"nursery":
			if z < -76.0:
				return 2 if (type_key == "mast" and x < 35.0) else (1 if type_key == "veil" else 0)
			if type_key == "nursery":
				return 2 if not (x < -104.0 and z > 66.0) else 0
			elif type_key == "steppe":
				return 2 if (x > 82.0 or z > 105.0) else 0
			elif type_key == "rim":
				return 2 if (x < -128.0 and z > 72.0) else (1 if (x < -82.0 and z > 58.0) else 0)
		"house":
			if type_key == "copper":
				return 2 if z < 36.0 else 0
			elif type_key == "river":
				return 2 if z >= 22.0 else 0
			elif type_key == "mast":
				return 2 if (absf(x) > 62.0 and z < 34.0) else 0
		"mires":
			var low_wet := h < 3885.35
			if type_key == "river":
				return 2 if low_wet else 0
			elif type_key == "mast":
				return 2 if (not low_wet and z > -95.0 and x < 76.0) else 0
			elif type_key == "rim":
				return 2 if (z < -65.0 or h > 3887.0) else (1 if (not low_wet and z < -38.0) else 0)
			elif type_key == "veil":
				return 2 if (x >= 104.0 and not low_wet) else (1 if (x >= 68.0 and not low_wet) else 0)
	return 0


static func build_for_station(p_station_id: String, box: Vector4, sampler: RefCounted, p_seed: int = 5100) -> RefCounted:
	var inst := new()
	inst.station_id = p_station_id
	inst.seed_u = p_seed + (p_station_id.hash() & 0x7FFF)
	inst._populate_colonies(box, sampler)
	return inst


func _explicit_seeds_for_station() -> Array[Dictionary]:
	match station_id:
		"fog-wall":
			return [
				{"id": "rim_n0", "x": -75.0, "z": -195.0, "type": "rim"},
				{"id": "rim_n1", "x": 65.0,  "z": -190.0, "type": "rim"},
				{"id": "veil_0", "x": -72.0, "z": -105.0, "type": "veil"},
				{"id": "veil_1", "x": 42.0,  "z": -98.0,  "type": "veil"},
				{"id": "mast_0", "x": -48.0, "z": -4.0,   "type": "mast"},
				{"id": "mast_1", "x": 46.0,  "z": 6.0,    "type": "mast"},
				{"id": "cop_0",  "x": -76.0, "z": 86.0,   "type": "copper"},
				{"id": "cop_1",  "x": 8.0,   "z": 104.0,  "type": "copper"},
				{"id": "wadi_0", "x": 10.0,  "z": 58.0,   "type": "wadi"},
				{"id": "wadi_1", "x": -8.0,  "z": 135.0,  "type": "wadi"},
				{"id": "riv_0",  "x": 54.0,  "z": 78.0,   "type": "river"},
				{"id": "stp_0",  "x": 124.0, "z": 68.0,   "type": "steppe"},
				{"id": "nur_0",  "x": -156.0,"z": 78.0,   "type": "nursery"},
				{"id": "salt_0", "x": 168.0, "z": 172.0,  "type": "salt"},
			]
		"river":
			return [
				{"id": "riv_a",  "x": 8.0,   "z": -24.0,  "type": "river"},
				{"id": "riv_b",  "x": 24.0,  "z": 76.0,   "type": "river"},
				{"id": "mast_a", "x": 66.0,  "z": -18.0,  "type": "mast"},
				{"id": "mast_b", "x": 82.0,  "z": 48.0,   "type": "mast"},
				{"id": "veil_a", "x": 152.0, "z": -12.0,  "type": "veil"},
			]
		"gems":
			return [
				{"id": "cop_pit","x": 4.0,   "z": -8.0,   "type": "copper"},
				{"id": "cop_w",  "x": -62.0, "z": 24.0,   "type": "copper"},
				{"id": "cop_e",  "x": 66.0,  "z": 18.0,   "type": "copper"},
				{"id": "wadi_g", "x": 12.0,  "z": 72.0,   "type": "wadi"},
				{"id": "stp_g",  "x": 115.0, "z": -88.0,  "type": "steppe"},
			]
		"plains":
			return [
				{"id": "stp_0",  "x": -48.0, "z": -28.0,  "type": "steppe"},
				{"id": "stp_1",  "x": 32.0,  "z": -36.0,  "type": "steppe"},
				{"id": "stp_2",  "x": -34.0, "z": 48.0,   "type": "steppe"},
				{"id": "salt_p0","x": 86.0,  "z": 88.0,   "type": "salt"},
				{"id": "salt_p1","x": 135.0, "z": 68.0,   "type": "salt"},
				{"id": "cop_p0", "x": -124.0,"z": 78.0,   "type": "copper"},
				{"id": "rim_p0", "x": -20.0, "z": -168.0, "type": "rim"},
			]
		"nursery":
			return [
				{"id": "nur_0",  "x": -28.0, "z": -18.0,  "type": "nursery"},
				{"id": "nur_1",  "x": 38.0,  "z": 12.0,   "type": "nursery"},
				{"id": "nur_2",  "x": -24.0, "z": 64.0,   "type": "nursery"},
				{"id": "stp_n0", "x": 128.0, "z": 46.0,   "type": "steppe"},
				{"id": "rim_n0", "x": -148.0,"z": 106.0,  "type": "rim"},
			]
		"house":
			return [
				{"id": "house",  "x": 0.0,   "z": -26.0,  "type": "copper"},
				{"id": "riv_h0", "x": 8.0,   "z": 52.0,   "type": "river"},
				{"id": "mast_hw","x": -108.0,"z": -8.0,   "type": "mast"},
				{"id": "mast_he","x": 108.0, "z": -8.0,   "type": "mast"},
			]
		"mires":
			return [
				{"id": "riv_m0", "x": -8.0,  "z": -4.0,   "type": "river"},
				{"id": "mast_m0","x": -48.0, "z": 44.0,   "type": "mast"},
				{"id": "mast_m1","x": 42.0,  "z": 36.0,   "type": "mast"},
				{"id": "rim_m0", "x": 34.0,  "z": -18.0,  "type": "rim"},
				{"id": "rim_m1", "x": -36.0, "z": -98.0,  "type": "rim"},
				{"id": "veil_m0","x": 124.0, "z": 12.0,   "type": "veil"},
			]
	return []


func _populate_colonies(box: Vector4, sampler: RefCounted) -> void:
	colonies.clear()
	# 1. Explicit canonical seeds first (including the aware `house` colony on `outlands/house`!)
	var exp_seeds := _explicit_seeds_for_station()
	for idx_s: int in exp_seeds.size():
		var q: Dictionary = exp_seeds[idx_s]
		var tkey := str(q["type"])
		var sx := float(q["x"])
		var sz := float(q["z"])
		if not COLONY_TYPES.has(tkey):
			continue
		var td: Dictionary = COLONY_TYPES[tkey]
		var r_rng: Vector2 = td["reach"]
		var age := 0.96 if str(q["id"]) == "house" else clampf(0.45 + 0.50 * _hash_u(seed_u, idx_s + 11, 71), 0.15, 0.98)
		var rad := lerpf(r_rng.x, r_rng.y, pow(age, 0.7))
		colonies.append({
			"id": str(q["id"]),
			"n": colonies.size(),
			"i": -1000 - idx_s,
			"j": 0,
			"type": tkey,
			"x": sx,
			"z": sz,
			"age": age,
			"R": rad,
		})

	# 2. Grid-jittered Power-Voronoi colonies across the full domain
	var r_max := 195.0
	var i0 := int(floor((box.x - r_max) / cell_m))
	var i1 := int(floor((box.z + r_max) / cell_m))
	var j0 := int(floor((box.y - r_max) / cell_m))
	var j1 := int(floor((box.w + r_max) / cell_m))
	var type_keys := COLONY_TYPES.keys()
	for j: int in range(j0, j1 + 1):
		for i: int in range(i0, i1 + 1):
			if _hash_u(seed_u, i, j, 1) >= 0.82:
				continue
			var cx := (float(i) + 0.12 + 0.76 * _hash_u(seed_u, i, j, 2)) * cell_m
			var cz := (float(j) + 0.12 + 0.76 * _hash_u(seed_u, i, j, 3)) * cell_m
			var too_close := false
			for ex_c: Dictionary in colonies:
				if Vector2(cx - float(ex_c["x"]), cz - float(ex_c["z"])).length() < 34.0:
					too_close = true
					break
			if too_close:
				continue
			var cands: Array[String] = []
			for tk_v: Variant in type_keys:
				var tk := str(tk_v)
				if allow(tk, cx, cz, sampler) == 2:
					cands.append(tk)
			if cands.is_empty():
				continue
			var pick_idx := clampi(int(floor(_hash_u(seed_u, i, j, 4) * float(cands.size()))), 0, cands.size() - 1)
			var chosen := cands[pick_idx]
			var td2: Dictionary = COLONY_TYPES[chosen]
			var r2: Vector2 = td2["reach"]
			var age2 := _hash_u(seed_u, i, j, 5)
			var rad2 := lerpf(r2.x, r2.y, pow(age2, 0.7))
			colonies.append({
				"id": "%d_%d" % [i, j],
				"n": colonies.size(),
				"i": i,
				"j": j,
				"type": chosen,
				"x": cx,
				"z": cz,
				"age": age2,
				"R": rad2,
			})


func seam_width(a: Dictionary, b: Dictionary) -> float:
	var c1 := a if int(a["n"]) < int(b["n"]) else b
	var c2 := b if int(a["n"]) < int(b["n"]) else a
	var u := _hash_u(seed_u, int(c1["n"]) * 7919 + 13, int(c2["n"]) * 6971 + 29, 0x5EA)
	return lerpf(seam_range.x, seam_range.y, u)


func at(x: float, z: float, sampler: RefCounted) -> Dictionary:
	## Power-Voronoi territory & `2-8 m` `seam` lookup at world `(x, z)`.
	var wx := x + warp_m * (2.0 * _fbm2(x * warp_scale, z * warp_scale, seed_u + 101) - 1.0)
	var wz := z + warp_m * (2.0 * _fbm2(x * warp_scale + 31.7, z * warp_scale - 17.3, seed_u + 211) - 1.0)
	var b1: Dictionary = {}
	var b2: Dictionary = {}
	var p1 := INF
	var p2 := INF
	var d1 := 0.0
	var l1 := 0
	for c: Dictionary in colonies:
		var cr := float(c["R"])
		var dx := wx - float(c["x"])
		var dz := wz - float(c["z"])
		var dd := dx * dx + dz * dz
		if dd >= cr * cr:
			continue
		var lv := allow(str(c["type"]), x, z, sampler)
		if lv <= 0:
			continue
		var pw := dd - cr * cr
		if pw < p1:
			b2 = b1
			p2 = p1
			b1 = c
			p1 = pw
			d1 = sqrt(dd)
			l1 = lv
		elif pw < p2:
			b2 = c
			p2 = pw
	if b1.is_empty():
		return {"has_c": false, "id": "", "type": "", "c2_id": "", "c2_type": "", "level": 0, "d": 0.0, "u": 1.0, "gap": 0.0, "seam": false, "seam_w": 0.0, "ring": 0.0, "age": 0.0}
	var cr1 := float(b1["R"])
	var ring := cr1 - d1
	var gap := ring
	var sw := 0.0
	var on_seam := false
	if not b2.is_empty():
		var dist_12 := maxf(Vector2(float(b1["x"]) - float(b2["x"]), float(b1["z"]) - float(b2["z"])).length(), 1e-4)
		gap = (p2 - p1) / (2.0 * dist_12)
		sw = seam_width(b1, b2)
		on_seam = gap < (sw * 0.5)
	return {
		"has_c": true,
		"id": str(b1["id"]),
		"type": str(b1["type"]),
		"c2_id": str(b2.get("id", "")),
		"c2_type": str(b2.get("type", "")),
		"level": l1,
		"d": d1,
		"u": d1 / maxf(cr1, 1.0),
		"gap": gap,
		"seam": on_seam,
		"seam_w": sw,
		"ring": ring,
		"age": float(b1["age"]),
	}


func bake_colony_seam_texture(box: Vector4, sampler: RefCounted, res: int = 256) -> ImageTexture:
	## Bakes a `256x256` RGBA8 texture over `box`:
	##   - `RGB`: subtle mycelial territory color cast (`0.5` = neutral) + young-colony fairy-ring rim
	##   - `A`: `2-8 m` dark `#2a2026` inter-colony `seam` zone-line intensity (`0..1`)
	var img := Image.create(res, res, false, Image.FORMAT_RGBA8)
	var span_x := maxf(box.z - box.x, 1.0)
	var span_z := maxf(box.w - box.y, 1.0)
	for py: int in range(res):
		var wz := box.y + (float(py) + 0.5) / float(res) * span_z
		for px: int in range(res):
			var wx := box.x + (float(px) + 0.5) / float(res) * span_x
			var q := at(wx, wz, sampler)
			var col_rgb := Color(0.5, 0.5, 0.5, 0.0)
			var seam_a := 0.0
			if bool(q["has_c"]):
				var tkey := str(q["type"])
				var td: Dictionary = COLONY_TYPES.get(tkey, {})
				var tc: Color = td.get("tint", Color(0.5, 0.5, 0.5))
				col_rgb = Color(
					clampf(0.5 + (tc.r - 0.45) * 0.48, 0.25, 0.78),
					clampf(0.5 + (tc.g - 0.45) * 0.48, 0.25, 0.78),
					clampf(0.5 + (tc.b - 0.45) * 0.48, 0.25, 0.78),
					0.0
				)
				# Young colony growing-edge fairy ring (`age < 0.42`, no neighbor, `< 4.5 m` inside reach)
				if float(q["age"]) < 0.42 and str(q["c2_id"]) == "" and float(q["ring"]) < 4.5:
					col_rgb = col_rgb.lerp(Color(0.68, 0.65, 0.58), 0.55)
				if bool(q["seam"]):
					seam_a = 1.0
				elif str(q["c2_id"]) != "" and float(q["seam_w"]) > 0.1:
					seam_a = clampf(1.0 - (float(q["gap"]) - float(q["seam_w"]) * 0.5) / 2.2, 0.0, 0.45)
			img.set_pixel(px, py, Color(col_rgb.r, col_rgb.g, col_rgb.b, seam_a))
	return ImageTexture.create_from_image(img)


# ==============================================================================
# CANONICAL `COLCHK` POSITIVE & NEGATIVE AUDIT VERIFIERS (`98-host-views.js`)
# ==============================================================================

static func check_types9(col_list: Array) -> Dictionary:
	var seen: Dictionary = {}
	for c_v: Variant in col_list:
		if c_v is Dictionary:
			seen[str((c_v as Dictionary).get("type", ""))] = true
	var missing: Array[String] = []
	for tk_v: Variant in COLONY_TYPES.keys():
		if not seen.has(str(tk_v)):
			missing.append(str(tk_v))
	return {"ok": missing.is_empty(), "missing": missing, "seeded": col_list.size()}


static func check_owned(records: Array, vor: RefCounted, sampler: RefCounted) -> Dictionary:
	var col_n := 0
	var bad := 0
	for r_v: Variant in records:
		if not (r_v is Dictionary):
			continue
		var r := r_v as Dictionary
		var role := str(r.get("role", ""))
		if role in ["decomposer", "earth_crop", "gate_wood"]:
			continue
		col_n += 1
		var q: Dictionary = vor.call("at", float(r["x"]), float(r["z"]), sampler)
		if not bool(q["has_c"]) or str(q["id"]) != str(r.get("colony", "")) or str(q["type"]) != str(r.get("type", "")):
			bad += 1
	return {"ok": col_n > 0 and bad == 0, "colonial_count": col_n, "bad": bad}


static func check_solitary(records: Array) -> Dictionary:
	var dec_n := 0
	var bad := 0
	for r_v: Variant in records:
		if not (r_v is Dictionary):
			continue
		var r := r_v as Dictionary
		if str(r.get("role", "")) != "decomposer":
			continue
		dec_n += 1
		if str(r.get("colony", "")) != "" or str(r.get("type", "")) != "":
			bad += 1
	return {"ok": dec_n > 0 and bad == 0, "decomposers": dec_n, "bad": bad}


static func check_seams(records: Array, vor: RefCounted, sampler: RefCounted) -> Dictionary:
	var wardens_on_seam := 0
	var others_off_seam := 0
	var bad := 0
	for r_v: Variant in records:
		if not (r_v is Dictionary):
			continue
		var r := r_v as Dictionary
		var role := str(r.get("role", ""))
		if role in ["earth_crop", "gate_wood"]:
			continue
		var q: Dictionary = vor.call("at", float(r["x"]), float(r["z"]), sampler)
		var is_seam := bool(q["seam"])
		if role == "warden":
			if is_seam:
				wardens_on_seam += 1
			else:
				bad += 1
		else:
			if not is_seam:
				others_off_seam += 1
			else:
				bad += 1
	return {"ok": wardens_on_seam > 0 and bad == 0, "wardens_on_seam": wardens_on_seam, "others_off_seam": others_off_seam, "bad": bad}


static func check_miners_on_ore(records: Array, vor: RefCounted, sampler: RefCounted) -> Dictionary:
	var miners := 0
	var bad := 0
	for r_v: Variant in records:
		if not (r_v is Dictionary):
			continue
		var r := r_v as Dictionary
		if str(r.get("role", "")) != "miner":
			continue
		miners += 1
		if not bool(vor.call("is_ore_bed", float(r["x"]), float(r["z"]), sampler)):
			bad += 1
	return {"ok": miners > 0 and bad == 0, "miners": miners, "bad": bad}


static func check_runners_on_reach(records: Array, vor: RefCounted, sampler: RefCounted) -> Dictionary:
	var runners := 0
	var bad := 0
	for r_v: Variant in records:
		if not (r_v is Dictionary):
			continue
		var r := r_v as Dictionary
		if str(r.get("role", "")) != "runner":
			continue
		runners += 1
		var q: Dictionary = vor.call("at", float(r["x"]), float(r["z"]), sampler)
		if int(q["level"]) != 1:
			bad += 1
	return {"ok": runners > 0 and bad == 0, "runners": runners, "bad": bad}
