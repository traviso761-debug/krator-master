extends "res://sanctum/sn_mats.gd"
## THE PLEASURE DOME OF THE BAY — PBR MATERIAL & SHADER TABLE
## Extends sn_mats.gd so every material pulls genuine PBR maps from core/materials/library/
## on worker threads (zero flat untextured boxes, zero missing texture warnings).
## White-over-black (2:1 Calacatta marble : Nero black marble) + razor-thin spun gold +
## glazed turquoise Zsolnay/muqarnas tiles + crystal skylight glass + electrified night shaders.

const BDS := "res://bay_dome/shaders/"

const BD_SPEC := {
	# ---- Core Architectural Stones (STYLE.md: Two Stones and Gold, 2:1 White over Black) ----
	"cal": {"lib": "stone.marble.calacatta", "tile": 2.8, "turn_k": 0.75, "tint": "faf9f6", "gain": 1.07, "rough_mul": 0.42, "rough_min": 0.10, "macro_k": 0.12, "nscale": 0.18, "spec": 0.58},
	"cal.p": {"lib": "stone.marble.calacatta", "tile": 2.6, "turn_k": 0.75, "tint": "fcfbfa", "gain": 1.08, "rough_mul": 0.28, "rough_min": 0.07, "macro_k": 0.10, "nscale": 0.12, "spec": 0.68}, # mirror-polished white marble floors/tables
	"cal.w": {"lib": "rock.marble.white", "tile": 3.2, "turn_k": 0.5, "tint": "eeeae0", "rough_mul": 0.72, "rough_min": 0.26, "macro_k": 0.35, "nscale": 0.45, "spec": 0.40}, # weathered seawall / ghat white marble
	"blk": {"lib": "stone.marble.black", "tile": 2.6, "turn_k": 0.75, "tint": "9ea2aa", "rough_mul": 0.36, "rough_min": 0.08, "macro_k": 0.16, "nscale": 0.14, "spec": 0.66},
	"blk.p": {"lib": "stone.marble.black", "tile": 2.4, "turn_k": 0.80, "tint": "9096a0", "rough_mul": 0.22, "rough_min": 0.05, "macro_k": 0.12, "nscale": 0.08, "spec": 0.78}, # glossy obsidian-veined treads, orbs & columns
	"blk.m": {"lib": "stone.basalt.polished", "tile": 2.4, "tint": "767c84", "rough_mul": 0.62, "rough_min": 0.24, "macro_k": 0.32, "nscale": 0.30, "spec": 0.42}, # matte grotto dark plinths & seawalls
	"slate": {"lib": "stone.basalt.polished", "tile": 1.8, "tint": "464c54", "rough_mul": 0.52, "rough_min": 0.20, "macro_k": 0.18, "nscale": 0.22, "spec": 0.45}, # honed slate dynamo switchboard panels
	"dial.face": {"lib": "stone.alabaster", "tile": 0.8, "tint": "f6f1e4", "gain": 1.15, "rough_mul": 0.28, "rough_min": 0.10, "nscale": 0.10, "spec": 0.68}, # ivory glass-faced voltmeter & pressure dial faces
	"ghat.wet": {"lib": "stone.ghat.wet", "tile": 2.4, "tint": "b4b8b4", "rough_mul": 0.55, "rough_min": 0.18, "macro_k": 0.45, "nscale": 0.85, "spec": 0.52},
	"basalt": {"lib": "rock.basalt.polygonal", "tile": 3.6, "tint": "787e84", "rough_mul": 0.90, "rough_min": 0.48, "macro_k": 0.55, "nscale": 0.95, "spec": 0.22},
	"limestone": {"lib": "rock.limestone.karst", "tile": 3.8, "tint": "d4c8b4", "rough_mul": 0.88, "rough_min": 0.48, "macro_k": 0.55, "nscale": 0.90, "spec": 0.22},

	# ---- Spun Gold, Silver, Brass, Copper, Black Iron, Walnut & Lacquer ----
	"gilt": {"lib": "metal.gilt.leaf", "tile": 1.4, "metal": 1.0, "tint": "ffdfa0", "gain": 1.30, "calm": 0.62, "rough_mul": 0.58, "rough_add": 0.06, "rough_min": 0.14, "nscale": 0.24, "macro_k": 0.15, "gi": Color(0.45, 0.32, 0.10)},
	"gilt.2": {"both": true, "lib": "metal.gilt.leaf", "tile": 1.4, "metal": 1.0, "tint": "ffdfa0", "gain": 1.30, "calm": 0.62, "rough_mul": 0.58, "rough_add": 0.06, "rough_min": 0.14, "nscale": 0.24, "macro_k": 0.15, "gi": Color(0.45, 0.32, 0.10)},
	"gbeat": {"lib": "metal.gold.sheet.beaten", "tile": 1.2, "metal": 1.0, "tint": "ffe2a6", "gain": 1.15, "rough_mul": 0.65, "rough_add": 0.08, "nscale": 0.55, "macro_k": 0.18, "gi": Color(0.44, 0.30, 0.09)},
	"silver": {"lib": "metal.brass.burnished", "tile": 1.2, "metal": 1.0, "sat": 0.0, "tint": "eef2f8", "gain": 1.32, "calm": 0.72, "rough_mul": 0.26, "rough_min": 0.06, "nscale": 0.12, "macro_k": 0.10, "spec": 0.85}, # gleaming mirror-silver banquet cloches & platters!
	"brass": {"lib": "metal.brass.burnished", "tile": 1.4, "metal": 1.0, "tint": "e8cf94", "gain": 1.15, "calm": 0.55, "rough_mul": 0.62, "rough_add": 0.08, "nscale": 0.18, "macro_k": 0.20},
	"copper": {"lib": "metal.copper.mantra", "tile": 1.4, "metal": 0.96, "tint": "eba076", "gain": 1.15, "rough_mul": 0.60, "rough_add": 0.10, "nscale": 0.42, "macro_k": 0.24},
	"bronze": {"lib": "metal.bronze.cast", "tile": 1.6, "metal": 0.94, "tint": "a68e74", "rough_mul": 0.72, "rough_add": 0.12, "nscale": 0.36, "macro_k": 0.28},
	"iron.k": {"lib": "metal.bronze.black.inlaid", "tile": 1.4, "metal": 0.88, "tint": "3a3e44", "rough_mul": 0.65, "rough_add": 0.10, "nscale": 0.22, "macro_k": 0.20},
	"lacq.k": {"lib": "wood.lacquer.black", "tile": 1.6, "tint": "62646c", "rough_mul": 0.24, "rough_min": 0.06, "nscale": 0.10, "macro_k": 0.12, "spec": 0.76},
	"lacq.r": {"lib": "wood.lacquer.crimson", "tile": 1.6, "tint": "c45048", "rough_mul": 0.32, "rough_min": 0.09, "nscale": 0.14, "macro_k": 0.15, "spec": 0.66},
	"walnut": {"lib": "wood.plank.smoked", "tile": 1.8, "tint": "76563e", "gain": 1.05, "rough_mul": 0.74, "rough_min": 0.42, "nscale": 0.42, "macro_k": 0.22, "spec": 0.32}, # clean rich dark walnut timber racks!
	"cedar": {"lib": "wood.plank.smoked", "tile": 2.0, "tint": "8a6648", "rough_mul": 0.76, "rough_min": 0.45, "nscale": 0.45, "macro_k": 0.25},
	"hull": {"lib": "wood.mahogany", "tile": 2.0, "tint": "764a32", "rough_mul": 0.58, "nscale": 0.35, "macro_k": 0.24, "spec": 0.48},
	"fruit.ruby": {"lib": "ceramic.glaze", "tile": 0.6, "tint": "a61a2c", "gain": 1.15, "rough_mul": 0.42, "rough_min": 0.22, "nscale": 0.15, "spec": 0.52}, # pomegranates & ruby banquet fruit
	"fruit.gold": {"lib": "ceramic.glaze", "tile": 0.6, "tint": "e8a832", "gain": 1.18, "rough_mul": 0.45, "rough_min": 0.26, "nscale": 0.15, "spec": 0.48}, # golden figs, citrus & sweetmeats

	# ---- Glazed Turquoise Dome Tiles & Ceramics ----
	"turq.dome": {"lib": "roof.tile.zsolnay.teal", "tile": 1.8, "tint": "3ad4cc", "gain": 1.18, "sat": 1.18, "rough_mul": 0.36, "rough_min": 0.08, "nscale": 0.58, "macro_k": 0.22, "spec": 0.74, "gi": Color(0.08, 0.36, 0.36)},
	"turq.muq": {"lib": "tile.muqarnas.turquoise", "tile": 1.5, "tint": "46dcd4", "gain": 1.15, "sat": 1.15, "rough_mul": 0.42, "rough_min": 0.10, "nscale": 0.55, "macro_k": 0.18, "spec": 0.68},
	"turq.glaze": {"lib": "ceramic.glaze", "tile": 1.6, "tint": "169c9c", "gain": 1.20, "rough_mul": 0.30, "rough_min": 0.07, "nscale": 0.18, "macro_k": 0.22, "spec": 0.72},
	"celadon": {"lib": "ceramic.celadon.glazed", "tile": 1.4, "tint": "a6d6c8", "rough_mul": 0.40, "rough_min": 0.10, "nscale": 0.20, "macro_k": 0.14},
	"terracotta": {"lib": "ceramic.terracotta", "tile": 1.2, "tint": "c67c56", "rough_mul": 0.85, "nscale": 0.55, "macro_k": 0.32},
	"ice": {"lib": "stone.alabaster", "tile": 1.2, "tint": "b4e8f4", "gain": 1.12, "rough_mul": 0.24, "rough_min": 0.06, "nscale": 0.25, "spec": 0.76},

	# ---- Luxury Textiles (Divans, Cushions, Barge Canopy, Pavilions) ----
	"silk.wh": {"both": true, "lib": "cloth.silk", "tile": 1.2, "tint": "f6f1e6", "gain": 1.12, "rough_mul": 0.72, "rough_min": 0.34, "nscale": 0.32, "spec": 0.38},
	"silk.tq": {"both": true, "lib": "cloth.silk", "tile": 1.2, "tint": "1c9e9a", "gain": 1.18, "sat": 1.15, "rough_mul": 0.68, "rough_min": 0.32, "nscale": 0.32, "spec": 0.42},
	"silk.go": {"both": true, "lib": "cloth.silk.golden_cable", "tile": 0.9, "tint": "f2c86c", "gain": 1.12, "metal": 0.35, "rough_mul": 0.62, "nscale": 0.40, "spec": 0.48},
	"velv.bk": {"lib": "cloth.velvet", "tile": 1.2, "tint": "1c1c22", "sat": 0.0, "rough_mul": 0.95, "rough_add": 0.15, "nscale": 0.38, "spec": 0.14},
	"velv.cr": {"lib": "cloth.velvet", "tile": 1.2, "tint": "8a1824", "gain": 1.15, "rough_mul": 0.90, "rough_add": 0.12, "nscale": 0.38, "spec": 0.16},
	"rug.court": {"lib": "cloth.quatrefoil_jacquard_fabric", "tile": 1.8, "tint": "c8dcd8", "rough_mul": 0.90, "rough_add": 0.10, "nscale": 0.45, "spec": 0.16},

	# ---- Botanical Foliage & Bark (Strictly matte roughness >= 0.78 per godot-worldbuilding!) ----
	"bark.ol": {"lib": "bark.bark_brown_01", "tile": 1.4, "tint": "9a8e7c", "rough_mul": 1.0, "rough_min": 0.80, "nscale": 1.1, "macro_k": 0.45, "spec": 0.12},
	"bark.cy": {"lib": "bark.cedar.red", "tile": 1.4, "tint": "7c604e", "rough_mul": 1.0, "rough_min": 0.80, "nscale": 1.0, "macro_k": 0.40, "spec": 0.12},
	"bark.pl": {"lib": "bark.palm", "tile": 1.2, "tint": "9e8c72", "rough_mul": 1.0, "rough_min": 0.82, "nscale": 1.1, "macro_k": 0.35, "spec": 0.12},
	"soil.p": {"lib": "ground.dirt", "tile": 1.0, "tint": "463628", "rough_mul": 1.0, "rough_min": 0.85, "nscale": 1.2, "spec": 0.08},
	"fol.cy": {"both": true, "lib": "foliage.tea.clipped", "tile": 1.1, "tint": "245232", "gain": 0.92, "rough_mul": 1.0, "rough_min": 0.82, "nscale": 0.95, "macro_k": 0.30, "spec": 0.12},
	"fol.ol": {"both": true, "lib": "foliage.tea.clipped", "tile": 1.0, "tint": "5d7d56", "gain": 1.08, "rough_mul": 1.0, "rough_min": 0.80, "nscale": 0.85, "macro_k": 0.32, "spec": 0.14},
	"fol.ol.lt": {"both": true, "lib": "foliage.tea.clipped", "tile": 0.9, "tint": "8fa886", "gain": 1.18, "rough_mul": 1.0, "rough_min": 0.80, "nscale": 0.80, "macro_k": 0.28, "spec": 0.15}, # sunlit silver-sage olive foliage!
	"fol.citrus": {"lib": "organic.flower.marigold_cluster", "tile": 0.5, "tint": "f6b42c", "gain": 1.24, "rough_mul": 0.90, "rough_min": 0.78, "nscale": 0.35, "spec": 0.20}, # courtyard golden citrus fruit notes!
	"fol.boug": {"both": true, "lib": "organic.flower.marigold_cluster", "tile": 0.65, "tint": "dc3878", "gain": 1.28, "sat": 1.25, "rough_mul": 1.0, "rough_min": 0.80, "nscale": 0.65, "spec": 0.14}, # Mediterranean magenta-rose bougainvillea cascades!
	"fol.pl": {"both": true, "lib": "leaf.forest_leaves_02", "tile": 1.2, "tint": "386c34", "gain": 1.04, "rough_mul": 1.0, "rough_min": 0.78, "nscale": 0.80, "macro_k": 0.25, "spec": 0.16},
	"fol.flw": {"both": true, "lib": "organic.flower.marigold_cluster", "tile": 0.7, "tint": "f8d6de", "gain": 1.22, "rough_mul": 1.0, "rough_min": 0.80, "nscale": 0.65, "spec": 0.14},
	"lotus.pad": {"both": true, "lib": "foliage.tea.clipped", "tile": 0.75, "tint": "54c268", "gain": 1.48, "sat": 1.25, "rough_mul": 0.72, "rough_min": 0.56, "nscale": 0.62, "spec": 0.28}, # rich veined emerald-jade lotus foliage!
	"lotus.blm": {"both": true, "lib": "stone.alabaster", "tile": 0.5, "tint": "f4a6be", "gain": 1.22, "rough_mul": 0.85, "rough_min": 0.78, "nscale": 0.25, "spec": 0.20},
	"lotus.blm.pk": {"both": true, "lib": "stone.alabaster", "tile": 0.5, "tint": "f28cb0", "gain": 1.25, "sat": 1.20, "rough_mul": 0.85, "rough_min": 0.78, "nscale": 0.22, "spec": 0.20}, # outer rose-pink lotus petals
	"lotus.blm.iv": {"both": true, "lib": "stone.alabaster", "tile": 0.5, "tint": "fff5f2", "gain": 1.24, "rough_mul": 0.85, "rough_min": 0.78, "nscale": 0.20, "spec": 0.20}, # inner creamy-ivory lotus petals
	"lotus.stamen": {"lib": "organic.flower.marigold_cluster", "tile": 0.4, "tint": "ffd242", "gain": 1.28, "rough_mul": 0.88, "rough_min": 0.78, "nscale": 0.30, "spec": 0.18},

	# ---- Electrified Sultan's Lamp Glasses (STRICTLY 0.0 daytime emission for all above-ground lamps!) ----
	"lamp.amber": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.74, 0.34), "energy": 3.0, "tile": 0.7, "rim": 0.65, "lit": 1.0, "cast": false, "bd_eve": 0.0},
	"lamp.crys": {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(1.0, 0.88, 0.62), "energy": 4.2, "tile": 0.6, "rim": 0.75, "lit": 1.0, "cast": false, "bd_eve": 0.0},
	"lamp.beacon": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.72, 0.30), "energy": 5.0, "tile": 0.7, "rim": 0.78, "lit": 1.0, "cast": false, "bd_eve": 0.0},
	"lamp.cyan": {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.18, 0.88, 0.96), "energy": 3.6, "tile": 0.8, "rim": 0.72, "lit": 1.0, "cast": false, "bd_eve": 0.0},
	# Deep enclosed undercroft / oil-dynamo / servery lamps (may keep localized warm/electric glow by day!)
	"lamp.under.amber": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.74, 0.34), "energy": 3.2, "tile": 0.7, "rim": 0.65, "lit": 1.0, "cast": false, "bd_eve": 0.62},
	"lamp.dyn": {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.32, 0.82, 1.0), "energy": 4.0, "tile": 0.6, "rim": 0.80, "flick": 0.65, "lit": 1.0, "cast": false, "bd_eve": 0.58},
}

var _night_mats: Array = []   # [{mat, param, day_val, night_val}]
var _custom_built := false


func spec(key: String) -> Dictionary:
	if added.has(key):
		return added[key]
	if BD_SPEC.has(key):
		return BD_SPEC[key]
	return super(key)


func prepare_all() -> void:
	if _custom_built:
		return
	_custom_built = true

	# Preload all needed library textures in parallel on worker threads
	var preload_keys := BD_SPEC.keys()
	load_all(preload_keys)
	# Also ensure custom shader dependencies are loaded (including Bay Islet triplanar terrain & crystal ice!)
	for lib_name: String in [
		"stone.marble.calacatta", "stone.marble.black", "stone.stucco.yeseria",
		"tile.muqarnas.turquoise", "tile.kashi.teal_relief",
		"ice.clear", "rock.basalt.flowbanded", "rock.wet.dark", "ground.grass.lush", "ground.warmsoil"
	]:
		tex(lib_name, "albedo")
		tex(lib_name, "normal")
		tex(lib_name, "roughness")

	# 1. World-Y 2:1 White-over-Black Banded Marble (Main Rotunda & Peristyle)
	var m_band := _make_banded(0.56, 0.667, 0.018, 0.0)
	add("band", {"mat": m_band, "gi": Color(0.62, 0.60, 0.56)})

	# 2. Finer Banded Marble (Pavilions, Stair Soffits, Grotto Vaults)
	var m_band_f := _make_banded(0.36, 0.65, 0.014, 0.0)
	add("band.fine", {"mat": m_band_f, "gi": Color(0.60, 0.58, 0.54)})

	# 3. Radial Concentric Banded Marble (Curved Soffits / Pavilions)
	var m_band_r := _make_banded(0.62, 0.667, 0.018, 1.0)
	add("band.rad", {"mat": m_band_r, "gi": Color(0.62, 0.60, 0.56)})

	# 4. Chevron Banded Marble (Upper Dome Springing Drum & Grotto Arch Springing)
	var m_chev := ShaderMaterial.new()
	m_chev.shader = load(BDS + "bd_chevron_marble.gdshader")
	m_chev.set_shader_parameter("alb_w", tex("stone.marble.calacatta", "albedo"))
	m_chev.set_shader_parameter("nrm_w", tex("stone.marble.calacatta", "normal"))
	m_chev.set_shader_parameter("rgh_w", tex("stone.marble.calacatta", "roughness"))
	m_chev.set_shader_parameter("alb_b", tex("stone.marble.black", "albedo"))
	m_chev.set_shader_parameter("nrm_b", tex("stone.marble.black", "normal"))
	m_chev.set_shader_parameter("rgh_b", tex("stone.marble.black", "roughness"))
	add("chevron", {"mat": m_chev, "gi": Color(0.58, 0.56, 0.52)})

	# 5. Crazy Paving with Gold Joints (ref 04 — Main Garden Courts & Terraces)
	var m_crazy := ShaderMaterial.new()
	m_crazy.shader = load(BDS + "bd_crazy_pave.gdshader")
	m_crazy.set_shader_parameter("alb_w", tex("stone.marble.calacatta", "albedo"))
	m_crazy.set_shader_parameter("nrm_w", tex("stone.marble.calacatta", "normal"))
	m_crazy.set_shader_parameter("rgh_w", tex("stone.marble.calacatta", "roughness"))
	m_crazy.set_shader_parameter("alb_b", tex("stone.marble.black", "albedo"))
	m_crazy.set_shader_parameter("nrm_b", tex("stone.marble.black", "normal"))
	m_crazy.set_shader_parameter("rgh_b", tex("stone.marble.black", "roughness"))
	add("crazy", {"mat": m_crazy, "gi": Color(0.58, 0.56, 0.52)})

	# 6. White Stone & Inlaid Gold Coin Court Paving (ref 08 — Forecourt & Peristyle Deck)
	var m_coin := ShaderMaterial.new()
	m_coin.shader = load(BDS + "bd_coin_pave.gdshader")
	m_coin.set_shader_parameter("alb_w", tex("stone.marble.calacatta", "albedo"))
	m_coin.set_shader_parameter("nrm_w", tex("stone.marble.calacatta", "normal"))
	m_coin.set_shader_parameter("rgh_w", tex("stone.marble.calacatta", "roughness"))
	m_coin.set_shader_parameter("alb_b", tex("stone.marble.black", "albedo"))
	m_coin.set_shader_parameter("rgh_b", tex("stone.marble.black", "roughness"))
	add("coin", {"mat": m_coin, "gi": Color(0.60, 0.58, 0.54)})

	# 7. Greek-Key Marble Runner (ref 06 — Portal & Axial Approaches)
	var m_key := ShaderMaterial.new()
	m_key.shader = load(BDS + "bd_greek_key.gdshader")
	m_key.set_shader_parameter("alb_w", tex("stone.marble.calacatta", "albedo"))
	m_key.set_shader_parameter("alb_b", tex("stone.marble.black", "albedo"))
	m_key.set_shader_parameter("rgh_w", tex("stone.marble.calacatta", "roughness"))
	m_key.set_shader_parameter("rgh_b", tex("stone.marble.black", "roughness"))
	add("runner", {"mat": m_key, "gi": Color(0.42, 0.40, 0.36)})

	# 8. Pierced White Plaster Arabesque Tracery Ceilings (ref 03)
	var m_trac := ShaderMaterial.new()
	m_trac.shader = load(BDS + "bd_tracery_plaster.gdshader")
	m_trac.set_shader_parameter("alb", tex("stone.stucco.yeseria", "albedo"))
	m_trac.set_shader_parameter("nrm", tex("stone.stucco.yeseria", "normal"))
	m_trac.set_shader_parameter("rgh", tex("stone.stucco.yeseria", "roughness"))
	add("tracery", {"mat": m_trac, "gi": Color(0.76, 0.74, 0.70)})
	_night_mats.append({"mat": m_trac, "param": "night_w", "day": 0.0, "night": 1.0})

	# 9. Ribbed Crystal Dome Skylight Glass (16 glass gores + oculus!)
	var m_sky := ShaderMaterial.new()
	m_sky.shader = load(BDS + "bd_skylight_glass.gdshader")
	add("skylight", {"mat": m_sky, "cast": false, "lit": 1.0, "gi": Color(0.70, 0.80, 0.85)})
	_night_mats.append({"mat": m_sky, "param": "night_w", "day": 0.0, "night": 1.0})

	# 10. Clear Panoramic Lake Window Glass (lower energy warm glow at night for distant window jewel effect)
	var m_win := ShaderMaterial.new()
	m_win.shader = load(BDS + "bd_skylight_glass.gdshader")
	m_win.set_shader_parameter("night_energy", 0.75)
	m_win.set_shader_parameter("rib_freq", 4.0)
	add("win.glass", {"mat": m_win, "cast": false, "lit": 1.0, "gi": Color(0.72, 0.82, 0.86)})
	_night_mats.append({"mat": m_win, "param": "night_w", "day": 0.0, "night": 1.0})

	# 11. Central Turquoise Mirror-Pool Water & Lily Canals
	var m_pool := ShaderMaterial.new()
	m_pool.shader = load(BDS + "bd_turq_caustic.gdshader")
	m_pool.set_shader_parameter("bed_tex", tex("tile.muqarnas.turquoise", "albedo"))
	m_pool.set_shader_parameter("night_caustic", 1.15)
	add("wa.pool", {"mat": m_pool, "cast": false, "gi": Color(0.06, 0.24, 0.26)})
	_night_mats.append({"mat": m_pool, "param": "night_w", "day": 0.0, "night": 1.0})

	# 12. Submerged Water-Grotto Luminous Turquoise Lake Water
	var m_grot := ShaderMaterial.new()
	m_grot.shader = load(BDS + "bd_turq_caustic.gdshader")
	m_grot.set_shader_parameter("bed_tex", tex("tile.kashi.teal_relief", "albedo"))
	m_grot.set_shader_parameter("deep_col", Vector3(0.006, 0.095, 0.145))
	m_grot.set_shader_parameter("bed_tint", Vector3(0.22, 0.74, 0.82))
	m_grot.set_shader_parameter("night_caustic", 1.35)
	m_grot.set_shader_parameter("ripple_k", 0.032)
	add("wa.grotto", {"mat": m_grot, "cast": false, "gi": Color(0.04, 0.22, 0.26)})
	_night_mats.append({"mat": m_grot, "param": "night_w", "day": 0.0, "night": 1.0})

	# 13. Cascading Fountain / Water-Stair Turquoise Water
	var m_casc := ShaderMaterial.new()
	m_casc.shader = load(BDS + "bd_turq_caustic.gdshader")
	m_casc.set_shader_parameter("bed_tex", tex("tile.muqarnas.turquoise", "albedo"))
	m_casc.set_shader_parameter("caustic_col", Vector3(0.32, 0.94, 0.96))
	m_casc.set_shader_parameter("night_caustic", 0.85)
	m_casc.set_shader_parameter("ripple_k", 0.045)
	add("wa.casc", {"mat": m_casc, "cast": false, "gi": Color(0.08, 0.30, 0.32)})
	_night_mats.append({"mat": m_casc, "param": "night_w", "day": 0.0, "night": 1.0})

	# 14. Sultan's Oil-Dynamo Glowing Copper Coils
	var m_dyn := ShaderMaterial.new()
	m_dyn.shader = load(BDS + "bd_dynamo_coil.gdshader")
	add("dyn.coil", {"mat": m_dyn, "cast": false, "lit": 1.0, "gi": Color(0.45, 0.30, 0.16)})
	_night_mats.append({"mat": m_dyn, "param": "night_w", "day": 0.0, "night": 1.0})

	# 15. Translucent Crystalline Glacier Ice Blocks for the Royal Feast Servery!
	var m_ice := ShaderMaterial.new()
	m_ice.shader = load(BDS + "bd_ice_crystal.gdshader")
	m_ice.set_shader_parameter("nrm_tex", tex("ice.clear", "normal"))
	m_ice.set_shader_parameter("rgh_tex", tex("ice.clear", "roughness"))
	add("ice.crystal", {"mat": m_ice, "cast": false, "gi": Color(0.65, 0.85, 0.95)})

	# 16. Multi-Layer Triplanar PBR Bay Islet & Distant Lake Erehwon Caldera Terrain Shader!
	var m_ter := ShaderMaterial.new()
	m_ter.shader = load(BDS + "bd_terrain.gdshader")
	m_ter.set_shader_parameter("rock_alb", tex("rock.basalt.flowbanded", "albedo"))
	m_ter.set_shader_parameter("rock_nrm", tex("rock.basalt.flowbanded", "normal"))
	m_ter.set_shader_parameter("rock_rgh", tex("rock.basalt.flowbanded", "roughness"))
	m_ter.set_shader_parameter("wet_alb", tex("rock.wet.dark", "albedo"))
	m_ter.set_shader_parameter("wet_nrm", tex("rock.wet.dark", "normal"))
	m_ter.set_shader_parameter("grass_alb", tex("ground.grass.lush", "albedo"))
	m_ter.set_shader_parameter("grass_nrm", tex("ground.grass.lush", "normal"))
	m_ter.set_shader_parameter("grass_rgh", tex("ground.grass.lush", "roughness"))
	m_ter.set_shader_parameter("soil_alb", tex("ground.warmsoil", "albedo"))
	m_ter.set_shader_parameter("soil_nrm", tex("ground.warmsoil", "normal"))
	add("terrain.islet", {"mat": m_ter, "gi": Color(0.28, 0.36, 0.24)})
	_night_mats.append({"mat": m_ter, "param": "night_w", "day": 0.0, "night": 1.0})

	# Register dynamic evening lamp materials (ALL above-ground electric lamps are 0.0 in bright daytime!)
	for k: String in ["lamp.amber", "lamp.crys", "lamp.beacon", "lamp.cyan", "lamp.under.amber", "lamp.dyn"]:
		var lm := mat(k) as ShaderMaterial
		if lm != null:
			var sp := BD_SPEC[k] as Dictionary
			var e_max := float(sp.get("energy", 3.0))
			var e_day := e_max * float(sp.get("bd_eve", 0.0))
			_night_mats.append({"mat": lm, "param": "energy", "day": e_day, "night": e_max})


func _make_banded(course_h: float, white_frac: float, gold_w: float, mode: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(BDS + "bd_banded_marble.gdshader")
	m.set_shader_parameter("alb_w", tex("stone.marble.calacatta", "albedo"))
	m.set_shader_parameter("nrm_w", tex("stone.marble.calacatta", "normal"))
	m.set_shader_parameter("rgh_w", tex("stone.marble.calacatta", "roughness"))
	m.set_shader_parameter("alb_b", tex("stone.marble.black", "albedo"))
	m.set_shader_parameter("nrm_b", tex("stone.marble.black", "normal"))
	m.set_shader_parameter("rgh_b", tex("stone.marble.black", "roughness"))
	m.set_shader_parameter("course_h", course_h)
	m.set_shader_parameter("white_frac", white_frac)
	m.set_shader_parameter("gold_w", gold_w)
	m.set_shader_parameter("band_mode", mode)
	return m


## Smoothly updates all sky-coupled electrified emissives, dome glass radiance & underwater caustics.
func set_night(night_w: float) -> void:
	var nw := clampf(night_w, 0.0, 1.0)
	for rec: Dictionary in _night_mats:
		var m: ShaderMaterial = rec["mat"]
		var v := lerpf(float(rec["day"]), float(rec["night"]), nw)
		m.set_shader_parameter(str(rec["param"]), v)
