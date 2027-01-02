extends RefCounted
## SEKRIḌ CRIMSON MONASTERY & VICTORY SHRINE MATERIALS (2026-12-30).
## Qiblai Crimson Order Dress (QSPOKE[0]) adapted to tropical Af monsoon heat:
##   - Blazing Crimson stucco (#a8302a), deep Oxblood dado (#5a1c1c), chalk-white tropical limewash,
##     saffron-ochre carved trim, glazed teal kashi friezes, upturned red-tiled monsoon eaves,
##     single gilded Dukhang roof crown, dark monsoon teak, scorched basalt Oath-Stone,
##     and gleaming silvered speculum heliograph mirrors.
##   - Authentic Lizardman 800 BP Trophy Palette (ZERO iron/steel, ZERO cloth, ZERO drums!):
##     verdigris/cast/black-inlaid Shang bronze, carved dark-green nephrite jade, dark basalt/obsidian,
##     crimson & black lacquered wood, and warm bone/carapace!
## 100% mapped onto verified non-LFS pulled PBR texture sets in `core/materials/library/` (0 missing!).

static func add_all(m: RefCounted) -> void:
	# ---- Qiblai Crimson Order Stucco, Oxblood Dado, Chalk Limewash, Saffron Trim & Stonework
	m.call("add", "sk.crimson",    {"lib": "plaster.white_stucco_02",   "tile": 2.4, "tint": "a8302a", "sat": 0.94, "rough_add": 0.20, "nscale": 0.16, "spec": 0.14, "macro_k": 0.08, "calm": 0.72, "gi": Color(0.42, 0.12, 0.10)})
	m.call("add", "sk.crimson.d",  {"lib": "plaster.white_stucco_02",   "tile": 2.4, "tint": "822420", "sat": 0.92, "rough_add": 0.22, "nscale": 0.16, "spec": 0.14, "macro_k": 0.08, "calm": 0.72, "gi": Color(0.32, 0.09, 0.08)})
	m.call("add", "sk.oxblood",    {"lib": "plaster.white_stucco_02",   "tile": 2.2, "tint": "5a1c1c", "sat": 0.88, "rough_add": 0.24, "nscale": 0.16, "spec": 0.14, "macro_k": 0.08, "calm": 0.72, "gi": Color(0.20, 0.06, 0.06)})
	m.call("add", "sk.lime",       {"lib": "plaster.white_stucco_02","tile": 2.4, "tint": "efe6d4", "sat": 0.64, "rough_add": 0.22, "nscale": 0.28, "spec": 0.14, "macro_k": 0.20, "gi": Color(0.56, 0.52, 0.44)})
	m.call("add", "sk.saffron",    {"lib": "plaster.ochre",          "tile": 2.0, "tint": "e2a43a", "sat": 0.92, "rough_add": 0.18, "nscale": 0.34, "spec": 0.16, "macro_k": 0.22, "gi": Color(0.50, 0.36, 0.14)})
	m.call("add", "sk.trav",       {"lib": "stone.travertine",       "tile": 2.2, "tint": "dec6a0", "sat": 0.82, "rough_add": 0.18, "nscale": 0.36, "macro_k": 0.24, "gi": Color(0.50, 0.43, 0.32)})
	m.call("add", "sk.sand",       {"lib": "stone.sandstone.ashlar", "tile": 2.2, "tint": "c69d74", "sat": 0.84, "rough_add": 0.20, "nscale": 0.48, "macro_k": 0.28, "gi": Color(0.42, 0.32, 0.22)})
	m.call("add", "sk.sand.d",     {"lib": "stone.sandstone.ashlar", "tile": 2.2, "tint": "967252", "sat": 0.80, "rough_add": 0.22, "nscale": 0.52, "macro_k": 0.30, "gi": Color(0.30, 0.22, 0.16)})
	m.call("add", "sk.marble",     {"lib": "stone.marble.calacatta", "tile": 2.0, "tint": "ebe4d6", "sat": 0.48, "rough_add": 0.18, "nscale": 0.20, "macro_k": 0.16, "gi": Color(0.54, 0.52, 0.46)})
	m.call("add", "sk.basalt",     {"lib": "stone.flag.basalt",      "tile": 2.0, "tint": "726c64", "sat": 0.36, "rough_add": 0.24, "nscale": 0.56, "spec": 0.14, "macro_k": 0.28, "gi": Color(0.16, 0.16, 0.17)})
	m.call("add", "sk.basalt.d",   {"lib": "stone.basalt.polished",  "tile": 2.0, "tint": "484540", "sat": 0.36, "rough_add": 0.38, "nscale": 0.44, "spec": 0.16, "macro_k": 0.24, "gi": Color(0.09, 0.09, 0.10)})
	m.call("add", "sk.basalt.wet", {"lib": "stone.basalt.polished",  "tile": 1.8, "tint": "32383c", "sat": 0.42, "rough_mul": 0.34, "rough_min": 0.14, "nscale": 0.30, "spec": 0.46, "macro_k": 0.22, "gi": Color(0.06, 0.08, 0.10)})
	m.call("add", "sk.obsidian",   {"lib": "stone.obsidian",         "tile": 1.6, "tint": "1f232a", "sat": 0.50, "rough_mul": 0.46, "rough_min": 0.20, "nscale": 0.18, "spec": 0.60, "gi": Color(0.05, 0.06, 0.08)})
	m.call("add", "sk.brick",      {"lib": "brick.dark",             "tile": 1.8, "tint": "d87854", "sat": 0.92, "rough_add": 0.22, "nscale": 0.52, "macro_k": 0.26, "gi": Color(0.38, 0.20, 0.14)})
	m.call("add", "sk.hazarbaf",   {"lib": "brick.hazarbaf.buff_rose","tile": 1.8, "tint": "d4a88c", "sat": 0.84, "rough_add": 0.20, "nscale": 0.44, "macro_k": 0.24, "gi": Color(0.42, 0.32, 0.26)})
	m.call("add", "sk.poche",      {"both": true, "lib": "brick.dark","tile": 3.0, "tint": "121014", "sat": 0.20, "rough_add": 0.48, "nscale": 0.30, "spec": 0.04, "gi": Color(0.02, 0.02, 0.03)})
	m.call("add", "sk.soot",       {"lib": "ash.hearth",             "tile": 1.4, "tint": "1c1918", "sat": 0.24, "rough_add": 0.44, "nscale": 0.36, "spec": 0.05, "gi": Color(0.03, 0.03, 0.03)})
	m.call("add", "sk.ash",        {"lib": "ash.hearth",             "tile": 1.4, "tint": "36322e", "sat": 0.22, "rough_add": 0.48, "nscale": 0.44, "spec": 0.05, "gi": Color(0.08, 0.07, 0.07)})

	# ---- Glazed Teal Friezes, Red-Tiled Monsoon Eaves & Xanadu Syllabary Script Bands
	m.call("add", "sk.teal",       {"lib": "tile.kashi.teal_relief",   "tile": 1.4, "tint": "1e8290", "sat": 0.94, "rough_mul": 0.56, "rough_min": 0.20, "nscale": 0.34, "gi": Color(0.07, 0.30, 0.34)})
	m.call("add", "sk.teal.d",     {"lib": "tile.muqarnas.turquoise",  "tile": 1.4, "tint": "195b72", "sat": 0.92, "rough_mul": 0.56, "rough_min": 0.20, "nscale": 0.32, "gi": Color(0.06, 0.20, 0.26)})
	m.call("add", "sk.bannai",     {"lib": "tile.dome.bannai",         "tile": 1.6, "tint": "388894", "sat": 0.90, "rough_mul": 0.58, "rough_min": 0.22, "nscale": 0.30, "gi": Color(0.12, 0.30, 0.34)})
	m.call("add", "sk.eave.red",   {"lib": "ceramic.terracotta",       "tile": 1.5, "tint": "b43c2a", "sat": 0.92, "rough_add": 0.16, "nscale": 0.44, "gi": Color(0.38, 0.14, 0.10)})
	m.call("add", "sk.terra",      {"lib": "ceramic.terracotta",       "tile": 1.5, "tint": "c6643c", "sat": 0.88, "rough_add": 0.18, "nscale": 0.40, "gi": Color(0.38, 0.20, 0.12)})
	m.call("add", "sk.celadon",    {"lib": "ceramic.celadon.glazed",   "tile": 1.5, "tint": "88beb2", "sat": 0.84, "rough_mul": 0.60, "rough_min": 0.22, "nscale": 0.22, "gi": Color(0.24, 0.38, 0.34)})
	m.call("add", "sk.band",       {"lib": "band.xanadu.twig",         "tile": 1.1, "tint": "ddb052", "sat": 0.90, "rough_add": 0.14, "nscale": 0.38, "gi": Color(0.46, 0.36, 0.16)})

	# ---- Dark Monsoon Teak, Carved Reddish Timber & Coopered Oak
	m.call("add", "sk.teak",       {"lib": "wood.plank.smoked",        "tile": 2.2, "tint": "462c1e", "sat": 0.82, "rough_add": 0.18, "nscale": 0.38, "gi": Color(0.14, 0.09, 0.06)})
	m.call("add", "sk.cedar",      {"lib": "wood.cedar.moorish",       "tile": 2.0, "tint": "84482c", "sat": 0.86, "rough_add": 0.16, "nscale": 0.38, "gi": Color(0.26, 0.14, 0.09)})
	m.call("add", "sk.carv.w",     {"lib": "wood.carved.reddish",      "tile": 1.5, "tint": "763222", "sat": 0.90, "rough_add": 0.14, "nscale": 0.46, "gi": Color(0.24, 0.10, 0.07)})
	m.call("add", "sk.oak",        {"lib": "wood.oak.coopered",        "tile": 2.0, "tint": "a06d40", "sat": 0.84, "rough_add": 0.16, "nscale": 0.34, "gi": Color(0.32, 0.22, 0.12)})

	# ---- Gilded Dukhang Crown, Burnished Brass, Copper Prayer Wheels & Silvered Speculum Mirrors
	m.call("add", "sk.gilt",       {"lib": "metal.gilt.leaf",          "tile": 1.2, "metal": 0.88, "tint": "f0ca60", "sat": 0.92, "rough_mul": 0.54, "rough_min": 0.26, "nscale": 0.22, "gi": Color(0.52, 0.42, 0.16)})
	m.call("add", "sk.brass",      {"lib": "metal.brass.burnished",    "tile": 1.4, "metal": 0.60, "gain": 1.25, "tint": "deb454", "sat": 0.90, "rough_mul": 0.56, "rough_min": 0.26, "nscale": 0.26, "gi": Color(0.46, 0.36, 0.16)})
	m.call("add", "sk.copper",     {"lib": "metal.copper.mantra",      "tile": 1.0, "metal": 0.84, "tint": "d47a44", "sat": 0.92, "rough_mul": 0.58, "rough_min": 0.26, "nscale": 0.34, "gi": Color(0.42, 0.24, 0.12)})
	m.call("add", "sk.speculum",   {"lib": "metal.pewter",             "tile": 1.2, "metal": 0.92, "tint": "e2eaf2", "sat": 0.25, "rough_mul": 0.28, "rough_min": 0.08, "nscale": 0.08, "spec": 0.92, "gi": Color(0.52, 0.54, 0.58)})

	# ---- STRICT AUTHENTIC LIZARDMAN 800 BP TROPHY MATERIALS (ZERO iron/steel, ZERO cloth, ZERO drums!)
	m.call("add", "sk.bronze.v",   {"lib": "metal.bronze.verdigris",   "tile": 1.2, "metal": 0.50, "gain": 1.2, "tint": "5ca08a", "sat": 0.88, "rough_mul": 0.72, "rough_min": 0.34, "nscale": 0.38, "gi": Color(0.18, 0.32, 0.28)})
	m.call("add", "sk.bronze.c",   {"lib": "metal.bronze.clockwork",   "tile": 1.2, "metal": 0.55, "gain": 1.3, "tint": "c08e48", "sat": 0.86, "rough_mul": 0.62, "rough_min": 0.28, "nscale": 0.36, "gi": Color(0.34, 0.26, 0.14)})
	m.call("add", "sk.bronze.d",   {"lib": "metal.bronze.black.inlaid","tile": 1.2, "metal": 0.52, "tint": "7d5a34", "sat": 0.86, "rough_mul": 0.66, "rough_min": 0.30, "nscale": 0.36, "gi": Color(0.16, 0.12, 0.09)})
	m.call("add", "sk.nephrite",   {"lib": "stone.nephrite",           "tile": 1.2, "tint": "2d7456", "sat": 0.92, "rough_mul": 0.52, "rough_min": 0.20, "nscale": 0.28, "spec": 0.55, "gi": Color(0.09, 0.26, 0.18)})
	m.call("add", "sk.lacq.r",     {"lib": "wood.lacquer.crimson",     "tile": 1.4, "tint": "96201c", "sat": 0.94, "rough_mul": 0.48, "rough_min": 0.18, "nscale": 0.20, "spec": 0.52, "gi": Color(0.30, 0.07, 0.06)})
	m.call("add", "sk.lacq.b",     {"lib": "wood.lacquer.black",       "tile": 1.4, "tint": "221e20", "sat": 0.40, "rough_mul": 0.46, "rough_min": 0.18, "nscale": 0.20, "spec": 0.54, "gi": Color(0.07, 0.06, 0.07)})
	m.call("add", "sk.bone",       {"lib": "stone.alabaster",          "tile": 1.0, "tint": "e2d4b4", "sat": 0.62, "rough_add": 0.18, "nscale": 0.28, "spec": 0.22, "gi": Color(0.46, 0.42, 0.34)})
	m.call("add", "sk.wax",        {"lib": "stone.alabaster",          "tile": 1.0, "tint": "ebd498", "sat": 0.76, "rough_add": 0.22, "nscale": 0.18, "spec": 0.18, "gi": Color(0.48, 0.40, 0.24)})

	# ---- Monastic Textiles, Vigil Cushions, Parchment & Woven Mats (NEVER used in trophy_reliquary!)
	m.call("add", "sk.rug",        {"lib": "cloth.rug.temple",         "tile": 1.5, "tint": "a62c24", "sat": 0.90, "rough_add": 0.28, "nscale": 0.30, "spec": 0.10, "gi": Color(0.34, 0.10, 0.08)})
	m.call("add", "sk.brocade",    {"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "8e1e22", "sat": 0.92, "rough_add": 0.24, "spec": 0.14, "gi": Color(0.28, 0.07, 0.07)})
	m.call("add", "sk.saffron.c",  {"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "e49a28", "sat": 0.94, "rough_add": 0.24, "spec": 0.14, "gi": Color(0.48, 0.32, 0.08)})
	m.call("add", "sk.linen",      {"lib": "cloth.cotton.muslin",      "tile": 1.6, "tint": "ece2ce", "sat": 0.64, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.50, 0.48, 0.42)})
	m.call("add", "sk.reed",       {"lib": "reed.mat.woven",           "tile": 1.6, "tint": "c6a872", "sat": 0.82, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.40, 0.34, 0.22)})
	m.call("add", "sk.parch",      {"lib": "paper.parchment",          "tile": 1.2, "tint": "e8d8b0", "sat": 0.78, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.46, 0.36)})
	m.call("add", "sk.porcelain",  {"lib": "ceramic.mask.porcelain",   "tile": 1.2, "tint": "f0eadc", "sat": 0.42, "rough_mul": 0.50, "rough_min": 0.20, "nscale": 0.10, "gi": Color(0.54, 0.52, 0.48)})

	# ---- Tropical Af Monsoon Flora, Lower Lake Qiblai & Strongbow Scarp Backdrop
	m.call("add", "sk.bark",       {"lib": "bark.bark015",             "tile": 1.6, "tint": "5a422e", "sat": 0.82, "rough_add": 0.26, "nscale": 0.56, "gi": Color(0.16, 0.12, 0.08)})
	m.call("add", "sk.leaf",       {"lib": "ground.moss001",           "tile": 1.6, "tint": "2f6e34", "sat": 0.90, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.10, 0.24, 0.11)})
	m.call("add", "sk.leaf.d",     {"lib": "ground.moss001",           "tile": 1.6, "tint": "1f4d26", "sat": 0.88, "rough_add": 0.28, "spec": 0.12, "gi": Color(0.07, 0.18, 0.08)})
	m.call("add", "sk.turf",       {"lib": "ground.turf.native",       "tile": 3.0, "tint": "3e6e36", "sat": 0.86, "rough_add": 0.28, "nscale": 0.48, "spec": 0.12, "gi": Color(0.13, 0.24, 0.11)})
	m.call("add", "sk.hill",       {"lib": "ground.turf.native",       "tile": 6.5, "tint": "3a623c", "sat": 0.78, "rough_add": 0.36, "nscale": 0.50, "spec": 0.06, "gi": Color(0.12, 0.21, 0.13)})
	m.call("add", "sk.hill.far",   {"lib": "stone.ashlar.tuff",        "tile": 8.0, "tint": "647280", "sat": 0.44, "rough_add": 0.40, "nscale": 0.36, "spec": 0.05, "gi": Color(0.20, 0.24, 0.28)})
	m.call("add", "sk.crag",       {"lib": "stone.ashlar.tuff",        "tile": 6.0, "tint": "5c524a", "sat": 0.50, "rough_add": 0.38, "nscale": 0.58, "spec": 0.08, "gi": Color(0.16, 0.14, 0.13)})
	m.call("add", "sk.lake",       {"lib": "stone.basalt.polished",    "tile": 14.0, "tint": "1c6076", "sat": 0.86, "rough_mul": 0.22, "rough_min": 0.08, "nscale": 0.18, "spec": 0.84, "gi": Color(0.06, 0.20, 0.26)})
	m.call("add", "sk.water.deep", {"lib": "stone.basalt.polished",    "tile": 2.4, "metal": 0.36, "tint": "0d4450", "sat": 0.86, "rough_mul": 0.14, "rough_min": 0.06, "nscale": 0.26, "spec": 0.88, "gi": Color(0.04, 0.14, 0.18)})

	# ---- Butter-Lamps, Clerestory Beams, Cistern Water & Heliograph Glint
	m.call("add", "sk.water.glow",  {"both": true, "s": "sn_glow", "lib": "stone.basalt.polished",  "glow": Vector3(0.08, 0.42, 0.48), "energy": 0.34, "tile": 2.6, "rim": 0.52, "lit": 1.0, "cast": false})
	m.call("add", "sk.glass.prism", {"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(0.76, 0.24, 0.12), "energy": 0.42, "tile": 1.4, "rim": 0.32, "lit": 1.0})
	m.call("add", "sk.glow.candle", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.56, 0.12), "energy": 2.85, "tile": 1.4, "rim": 0.55, "lit": 1.0})
	m.call("add", "sk.glow.crimson",{"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.44, 0.16), "energy": 1.45, "tile": 1.4, "rim": 0.55, "lit": 1.0})
	m.call("add", "sk.ember",       {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.30, 0.05), "energy": 2.35, "tile": 1.2, "rim": 0.45, "lit": 1.0})
	m.call("add", "sk.volc.lava",   {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.28, 0.04), "energy": 2.60, "tile": 2.4, "rim": 0.40, "lit": 1.0})
	m.call("add", "sk.glow.sun",    {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.90, 0.62), "energy": 2.80, "tile": 1.4, "rim": 0.55, "lit": 1.0})
	m.call("add", "sk.glow.amber",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.62, 0.18), "energy": 2.35, "tile": 1.5, "rim": 0.55, "lit": 1.0})
