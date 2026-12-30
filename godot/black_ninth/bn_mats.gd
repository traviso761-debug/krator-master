extends RefCounted
## THE STUFFS OF THE HOUSE OF THE NINTH SPOKE (black_ninth/PLAN.md, section 2): the Sanctum's table of materials (sanctum/sn_mats.gd) with this house's
## own keys put in, and with some of the Sanctum's keys said again in black, so that its benches, desks and lamps (sn_parts.gd) stand here in basalt, smoked
## wood and dirty gilt. A builder names what it draws with; the kit asks the table.
##   n.*  what the house is made of      c.<hue>  cloth      l.<hue>  lacquer      t.<hue>  tile      p.<hue>  paper with a lamp behind it
##   g.<hue>  a cove's light             h.*  what hangs     x.*  openwork         and "flame"
## The eight hues are bn_plan.gd's HUES. Colour is in the stuff; only coves and paper glow in one.

const BnPlan := preload("res://black_ninth/bn_plan.gd")
const S := "res://black_ninth/shaders/"
const PAT := "../patterns/"

const SPEC := {
	# masonry, black in five ways
	"n.wall": {"lib": "wall.rubble.limewash", "tile": 2.6, "tint": "47423f", "sat": 0.22, "nscale": 0.95, "macro_k": 0.38, "rough_add": 0.08, "spec": 0.35, "loose": true},      # soot and limewash over rubble: the battered walls
	"n.wash": {"lib": "plaster.limewash.red", "tile": 2.6, "tint": "8a6a64", "gain": 0.7, "sat": 0.30, "nscale": 0.5, "macro_k": 0.7, "rough_add": 0.05, "spec": 0.35, "loose": true},      # the inner walls: red once, smoked since
	"n.ox": {"lib": "plaster.limewash.red", "tile": 2.2, "tint": "d8a898", "gain": 0.62, "nscale": 0.5, "macro_k": 0.5, "spec": 0.35, "loose": true},      # oxblood, where it is kept fresh: reveals, the backs of niches
	"n.stone": {"lib": "stone.fortress.block", "tile": 2.4, "tint": "d0cac4", "nscale": 0.8, "macro_k": 0.5, "rough_add": 0.02},
	"n.cut": {"lib": "stone.cut", "tile": 2.2, "tint": "4e4a49", "nscale": 0.7, "macro_k": 0.6},
	"n.bas": {"lib": "stone.basalt.polished", "tile": 2.2, "turn_k": 0.7, "tint": "d2cbc6", "rough_mul": 0.85, "macro_k": 0.35, "nscale": 0.25},      # dressed members
	"n.bas.b": {"lib": "stone.basalt.polished", "tile": 2.2, "turn_k": 0.7, "tint": "f0e6de", "gain": 1.5, "rough_mul": 0.8, "macro_k": 0.35, "nscale": 0.25},      # ... and paler, for an edge against black
	"n.blk": {"lib": "stone.marble.black", "tile": 2.6, "turn_k": 0.8, "rough_mul": 0.45, "macro_k": 0.2, "nscale": 0.12, "rough_min": 0.10},
	"n.flag": {"lib": "stone.flag.basalt", "tile": 2.4, "tint": "c8beb4", "nscale": 0.8, "macro_k": 0.5},
	"n.rub": {"lib": "rock.basalt.frostshatter", "tile": 1.8, "tint": "a8a4a2", "sat": 0.4, "nscale": 1.2, "macro_k": 0.6},
	"n.dry": {"lib": "stone.corbel.slab", "tile": 2.0, "tint": "8e8883", "sat": 0.4, "nscale": 1.0, "macro_k": 0.6},
	"n.nich": {"lib": "stone.ancestor.niches", "tile": 2.4, "tint": "5a5350", "sat": 0.4, "nscale": 1.2, "macro_k": 0.3},      # bands of small niches
	"n.yes": {"lib": "stone.stucco.yeseria", "tile": 1.9, "tint": "3e3836", "sat": 0.0, "gain": 1.1, "nscale": 1.2, "macro_k": 0.3, "rough_add": -0.06},      # the carved dado
	"n.ganch": {"lib": "plaster.ganch.carved", "tile": 1.4, "tint": "34302f", "sat": 0.0, "nscale": 1.2, "macro_k": 0.3, "rough_add": -0.1},
	"n.blade": {"lib": "stone.jali.blade", "tile": 0.9, "tint": "b0a8a4", "sat": 0.4, "nscale": 1.1},
	"n.rose": {"lib": PAT + "xanadu/temple-tile-prismatic", "tile": 1.6, "tint": "2e2a2a", "gain": 1.1, "rough_mul": 0.55, "nscale": 0.9, "macro_k": 0.3},      # the Decree's own tile, fired black
	"n.ablaq": {"lib": "masonry.ablaq.basalt", "tile": 2.4, "tint": "b8aca0", "sat": 0.45, "nscale": 0.7, "macro_k": 0.4},
	"n.ganchw": {"lib": "plaster.ganch.carved", "tile": 1.4, "tint": "f0ece2", "sat": 0.0, "nscale": 1.1, "macro_k": 0.1, "gain": 1.1},
	"n.white": {"lib": "stone.alabaster", "tile": 2.4, "tint": "eeece6", "sat": 0.22, "calm": 0.45, "rough_mul": 0.8, "macro_k": 0.15, "nscale": 0.15},
	"n.chalk": {"lib": "plaster.limewash.red", "tile": 3.1, "tint": "dccfba", "gain": 1.9, "sat": 0.0, "nscale": 0.45, "macro_k": 0.8, "rough_add": 0.05, "spec": 0.3, "loose": true},      # white once: a room somebody has worked and cooked glue in for forty years
	"n.lime": {"lib": "wall.rubble.limewash", "tile": 2.6, "tint": "e6e2d8", "calm": 0.6, "nscale": 0.5, "macro_k": 0.12, "spec": 0.3, "loose": true},      # the white storey's walls
	"n.twig": {"lib": "band.xanadu.twig", "tile": 0.95, "tint": "6a3a30", "gain": 1.0, "nscale": 1.3, "macro_k": 0.3, "spec": 0.25},      # the band of twigs under an eave, dyed oxblood
	"n.twigk": {"lib": "band.xanadu.twig", "tile": 0.95, "tint": "3a3331", "nscale": 1.3, "macro_k": 0.3, "spec": 0.25},
	"n.lath": {"lib": "wood.timber", "tile": 1.4, "tint": "b8b2a6", "sat": 0.1, "nscale": 0.4, "macro_k": 0.4, "spec": 0.3},      # out of doors: the lath under the twigs, limed white every year
	"n.tip": {"lib": "wood.timber", "tile": 0.7, "tint": "8e6632", "sat": 0.0, "nscale": 0.3, "macro_k": 0.2, "spec": 0.3},      # ... and the ends of the beams over them, painted in ochre: gilt ones gave back the sky, and were rows of blue beads
	"n.oss": {"lib": "bone.ossuary", "tile": 1.5, "tint": "c8b8a0", "sat": 0.7, "nscale": 1.2, "macro_k": 0.3},
	"n.bone": {"both": true, "lib": "bone.skull", "tile": 1.0, "tint": "efe2c8", "sat": 0.8, "nscale": 0.4, "macro_k": 0.2, "rough_mul": 0.8},
	"n.tooth": {"both": true, "lib": "bone.skull", "tile": 1.4, "tint": "fff4dc", "gain": 1.05, "sat": 0.7, "calm": 0.55, "nscale": 0.2, "macro_k": 0.1, "rough_mul": 0.5},
	"n.slate": {"lib": "roof.scale.slate", "tile": 1.7, "tint": "a49c9c", "sat": 0.35, "nscale": 1.1, "macro_k": 0.4},
	"n.snow": {"lib": "ground.snow.drift", "tile": 2.6, "tint": "e8ecf4", "nscale": 0.5, "macro_k": 0.2, "spec": 0.3},
	"n.cinder": {"lib": "ground.cinder", "tile": 1.8, "tint": "b0a8a4", "nscale": 1.0, "macro_k": 0.5},
	"n.earth": {"lib": "ground.fellfield.fines", "tile": 2.6, "tint": "9a8c80", "nscale": 1.0, "macro_k": 0.6},
	"n.dung": {"lib": "earth.dung.stack", "tile": 1.2, "nscale": 1.1},
	# wood and lacquer
	"n.lac": {"lib": "wood.lacquer.black", "tile": 1.6, "tint": "ffffff", "gain": 1.1, "rough_mul": 0.62, "nscale": 0.25, "macro_k": 0.2, "rough_min": 0.14, "loose": true, "sat": 0.12, "calm": 0.55},
	"n.lac2": {"both": true, "lib": "wood.lacquer.black", "tile": 1.6, "tint": "ffffff", "gain": 1.1, "rough_mul": 0.62, "nscale": 0.25, "macro_k": 0.2, "rough_min": 0.14, "loose": true, "sat": 0.12, "calm": 0.55},
	"n.lacr": {"lib": "wood.lacquer.crimson", "tile": 1.6, "tint": "d8c0b8", "gain": 0.8, "rough_mul": 0.7, "nscale": 0.3, "macro_k": 0.3, "loose": true, "calm": 0.35},
	"n.beam": {"lib": "wood.beam", "tile": 1.4, "tint": "8a7466", "gain": 0.62, "nscale": 0.8, "macro_k": 0.3},
	"n.plank": {"lib": "wood.plank.smoked", "tile": 1.6, "tint": "a08c7c", "gain": 0.75, "nscale": 0.8, "macro_k": 0.3},
	"n.pale": {"lib": "wood.timber", "tile": 1.6, "tint": "d8c4a8", "gain": 1.1, "nscale": 0.6, "macro_k": 0.3},      # new wood: a ladder, a rack, the floor's repairs
	"n.stud": {"lib": "wood.gate.studded", "tile": 1.7, "tint": "7a6a62", "sat": 0.5, "nscale": 1.0, "macro_k": 0.3},
	"n.tar": {"lib": "wood.tarred", "tile": 1.6, "tint": "948a84", "sat": 0.4, "nscale": 1.0},
	"n.reed": {"both": true, "lib": "fibre.reedmat", "tile": 0.55, "tint": "c4b48a", "sat": 0.7, "nscale": 0.9, "macro_k": 0.25, "spec": 0.2},
	"n.straw": {"lib": "straw.bedding", "tile": 1.1, "tint": "c8bca0", "sat": 0.8, "nscale": 1.1, "spec": 0.2},
	"n.rope": {"lib": "fibre.rope", "tile": 0.30, "tint": "c4ac88", "sat": 0.8, "nscale": 1.2, "spec": 0.2},
	"n.ropek": {"lib": "fibre.rope", "tile": 0.30, "tint": "3c3431", "sat": 0.3, "nscale": 1.2, "spec": 0.2},
	# metal
	"n.gilt": {"lib": "metal.gilt.leaf", "tile": 1.3, "metal": 0.85, "tint": "d8b48a", "gain": 0.86, "sat": 0.72, "rough_mul": 0.8, "rough_add": 0.17, "nscale": 0.30, "macro_k": 0.45},      # shrine gilt, and nobody has polished it
	"n.gilt2": {"both": true, "lib": "metal.gilt.leaf", "tile": 1.3, "metal": 0.85, "tint": "d8b48a", "gain": 0.86, "sat": 0.72, "rough_mul": 0.8, "rough_add": 0.17, "nscale": 0.30, "macro_k": 0.45},
	"n.hoard": {"lib": "../../../godot/black_ninth/tex/coins", "tile": 0.42, "metal": 0.40, "tint": "ffecdc", "gain": 0.34, "sat": 1.0, "rough_mul": 0.9, "nscale": 1.0, "macro_k": 0.25},      # a heap of money from above (tools/make_coins.py). Dark: gold as pale as gold is, is popcorn from five metres
	"n.coin": {"lib": "metal.gilt.leaf", "tile": 0.6, "metal": 0.40, "tint": "fff4c6", "gain": 0.62, "sat": 1.0, "calm": 0.8, "rough_mul": 0.6, "rough_add": 0.17, "nscale": 0.20, "macro_k": 0.2},      # money: that has been handled, and is yellow
	"n.giltb": {"lib": "metal.gilt.leaf", "tile": 1.3, "metal": 0.5, "tint": "ecc898", "gain": 1.05, "sat": 0.72, "rough_mul": 0.7, "rough_add": 0.18, "nscale": 0.25, "macro_k": 0.25},      # a line of it, that has to be found in the dark
	"n.iron": {"lib": "metal.iron.pitted", "tile": 1.0, "metal": 0.75, "tint": "b4aeb0", "gain": 0.9, "nscale": 0.7, "macro_k": 0.3, "rough_add": 0.02},
	"n.iron2": {"both": true, "lib": "metal.iron.pitted", "tile": 1.0, "metal": 0.75, "tint": "b4aeb0", "gain": 0.9, "nscale": 0.7, "macro_k": 0.3, "rough_add": 0.02},
	"n.plate": {"lib": "metal.iron", "tile": 1.6, "metal": 0.7, "tint": "9a9496", "nscale": 0.9, "macro_k": 0.3},
	"n.blade2": {"both": true, "lib": "metal.damascus.forged", "tile": 0.35, "metal": 0.9, "tint": "aab0ba", "gain": 0.9, "nscale": 0.15, "rough_mul": 0.7, "rough_add": 0.06},
	"n.brz": {"both": true, "lib": "metal.bronze.cast", "tile": 1.2, "metal": 0.7, "tint": "a88a5e", "gain": 0.8, "nscale": 0.4, "rough_mul": 0.8, "rough_add": 0.1, "macro_k": 0.4},      # old bronze: bells, bowls, burners
	"n.mantra": {"lib": "metal.copper.mantra", "tile": 0.9, "metal": 0.7, "tint": "b89070", "sat": 0.6, "gain": 0.7, "nscale": 0.8},      # a drum's letters
	"n.wheel": {"lib": PAT + "order/prayer-wheel", "tile": 1.6, "metal": 0.7, "tint": "c8b090", "gain": 0.8, "nscale": 0.8},
	# cloth and skin
	"c.black": {"both": true, "lib": "cloth.tent.black", "tile": 0.9, "tint": "8a8286", "gain": 0.9, "sat": 0.3, "nscale": 0.8, "rough_add": 0.1, "spec": 0.16, "macro_k": 0.2},
	"c.silk": {"both": true, "lib": "cloth.silk.slub", "tile": 0.7, "tint": "24202a", "gain": 1.0, "nscale": 0.5, "rough_mul": 0.8, "spec": 0.4, "macro_k": 0.2},
	"c.wool": {"both": true, "lib": "cloth.wool.fulled", "tile": 0.8, "tint": "b8ac98", "nscale": 0.7, "rough_add": 0.15, "spec": 0.12},      # undyed
	"c.fur": {"both": true, "lib": "fur.yak", "tile": 0.7, "tint": "3c302a", "nscale": 1.3, "rough_add": 0.1, "spec": 0.2, "macro_k": 0.3},
	"c.khal": {"both": true, "lib": PAT + "xanadu/khalat-wheel-brocade", "tile": 1.0, "tint": "a89888", "sat": 0.7, "gain": 0.7, "nscale": 0.6, "rough_add": 0.1, "spec": 0.25},
	"c.horn": {"both": true, "lib": PAT + "xanadu/two-horns-brocade", "tile": 1.1, "tint": "c0b0a4", "sat": 0.85, "gain": 0.8, "nscale": 0.6, "spec": 0.2},
	"c.diap": {"both": true, "lib": PAT + "xanadu/column-diaper", "tile": 0.9, "tint": "c4a8a0", "gain": 0.55, "nscale": 0.6, "spec": 0.25},
	"c.stripe": {"both": true, "lib": PAT + "xanadu/cholet-pangden-stripe", "tile": 1.0, "tint": "c8b8b0", "sat": 0.8, "gain": 0.7, "nscale": 0.7, "spec": 0.18},
	"c.mosa": {"both": true, "lib": PAT + "xanadu/xanadu-mosaic-brocade", "tile": 1.0, "tint": "b0a49c", "sat": 0.75, "gain": 0.7, "nscale": 0.6, "spec": 0.22},
	"c.rug": {"lib": PAT + "order/rug", "tile": 2.4, "tint": "b8a49c", "sat": 0.8, "gain": 0.72, "nscale": 0.7, "spec": 0.14},
	"c.rugt": {"lib": "cloth.rug.temple", "tile": 1.7, "tint": "b0a09c", "sat": 0.8, "gain": 0.7, "nscale": 0.7, "spec": 0.14},
	"c.saf": {"lib": "cloth.rug.saf", "tile": 1.7, "tint": "a09488", "sat": 0.6, "gain": 0.6, "nscale": 0.7, "spec": 0.14},
	"c.sack": {"both": true, "lib": "cloth.canvas", "tile": 0.8, "tint": "b0a088", "nscale": 1.0, "spec": 0.14},
	"n.hide": {"both": true, "lib": "leather.cuir_bouilli", "tile": 0.9, "tint": "5a4030", "gain": 1.2, "nscale": 0.8, "rough_mul": 0.9, "spec": 0.35},
	"n.wax": {"both": true, "lib": "wax.tallow", "tile": 0.6, "tint": "f0e2c4", "nscale": 0.4, "rough_mul": 0.7},
	"n.felt": {"lib": "cloth.felt.boiled", "tile": 1.0, "tint": "6a645e", "nscale": 0.8, "spec": 0.12},
	# pictures and patterned stuffs of the Sultanate's
	"n.mgilt": {"lib": PAT + "xanadu/mughal-gilt-ceiling", "tile": 1.6, "tint": "d8c0a0", "sat": 0.75, "gain": 0.75, "metal": 0.25, "rough_mul": 0.8, "nscale": 0.8, "macro_k": 0.3},
	"n.night": {"lib": "ceiling.night.stars", "tile": 2.4, "tint": "b0b4c8", "gain": 0.7, "nscale": 0.4},
	"c.rugn": {"lib": "cloth.rug.temple", "tile": 2.3, "tint": "b04a3c", "sat": 0.62, "gain": 0.80, "nscale": 0.7, "spec": 0.14, "macro_k": 0.7},
	"c.tongue": {"both": true, "lib": "cloth.felt.boiled", "tile": 0.9, "tint": "8a1418", "gain": 1.25, "nscale": 0.8, "spec": 0.14, "macro_k": 0.3},      # felt from the first vat
	"n.tongue": {"lib": "leather.cuir_bouilli", "tile": 1.1, "tint": "9c1218", "gain": 1.15, "nscale": 0.6, "rough_mul": 0.55, "rough_add": 0.08, "spec": 0.30, "macro_k": 0.3},      # and the same thing lacquered, where it is wet
	"n.gum": {"lib": "leather.cuir_bouilli", "tile": 1.6, "tint": "7c1216", "gain": 1.6, "nscale": 0.8, "rough_mul": 0.8, "rough_add": 0.10, "spec": 0.22, "macro_k": 0.5},
	"n.moss": {"lib": "ground.moss002", "tile": 0.9, "tint": "5e7a44", "gain": 0.8, "nscale": 1.0, "rough_add": 0.1, "spec": 0.16, "macro_k": 0.3},
	"n.coff": {"lib": PAT + "xanadu/coffer-ceiling", "tile": 1.2, "tint": "b0a49c", "sat": 0.7, "gain": 0.6, "nscale": 0.8},
	"n.zel": {"lib": PAT + "xanadu/zellige-star", "tile": 1.0, "tint": "b8b4b0", "sat": 0.75, "gain": 0.6, "rough_mul": 0.7, "nscale": 0.5},
	"n.kashi": {"lib": "tile.kashi.teal_relief", "tile": 1.0, "tint": "b8b8b4", "gain": 0.8, "rough_mul": 0.6, "nscale": 0.8},
	"n.muq": {"lib": "tile.muqarnas.turquoise", "tile": 1.4, "tint": "b0b0b0", "gain": 0.75, "rough_mul": 0.7, "nscale": 0.7},
	"n.pietra": {"lib": "stone.pietra-dura", "tile": 0.8, "tint": "5c5450", "gain": 0.9, "sat": 0.9, "nscale": 0.3, "rough_mul": 0.7},
	"n.mural": {"lib": PAT + "order/mural-cataclysm", "tile": 5.6, "tint": "a89890", "sat": 0.7, "gain": 0.6, "nscale": 0.4},
	"n.mthang": {"lib": "wall.mural.temple", "tile": 2.2, "tint": "988880", "sat": 0.6, "gain": 0.45, "nscale": 0.5, "macro_k": 0.8},
	"n.mdream": {"lib": "wall.mural.dream", "tile": 2.2, "tint": "9898a0", "sat": 0.6, "gain": 0.45, "nscale": 0.5, "macro_k": 0.8},
	# floors
	"f.temple": {"s": "sn_floor", "lib": "stone.marble.black", "lib2": "stone.onyx", "tile": 2.6, "slab": Vector2(1.6, 1.6), "rough_mul": 0.30, "vary": 0.35, "joint": 0.010, "joint_col": Vector3(0.10, 0.065, 0.02)},
	"f.rose": {"s": "sn_floor", "lib": PAT + "xanadu/temple-tile-prismatic", "tile": 1.6, "slab": Vector2(1.6, 1.6), "tint": "302b2b", "rough_mul": 0.4, "vary": 0.2, "joint": 0.008, "joint_metal": 0.0, "joint_col": Vector3(0.01, 0.01, 0.01)},
	"f.nflag": {"s": "sn_floor", "lib": "stone.flag.basalt", "lib2": "stone.basalt.polished", "tile": 2.4, "slab": Vector2(1.6, 1.1), "tint": "b8aea6", "rough_mul": 0.85, "vary": 0.30, "joint": 0.022, "joint_metal": 0.0, "joint_col": Vector3(0.012, 0.011, 0.010)},
	"f.yard": {"s": "sn_floor", "lib": "stone.flag.basalt", "lib2": "stone.basalt.polished", "tile": 2.4, "slab": Vector2(1.5, 1.0), "tint": "a89e96", "rough_mul": 1.0, "vary": 0.28, "joint": 0.03, "joint_metal": 0.0, "joint_col": Vector3(0.016, 0.014, 0.012), "pools": 0.16},
	"f.board": {"s": "sn_floor", "lib": "wood.timber", "tile": 1.5, "slab": Vector2(0.26, 3.4), "grain": 1.0, "tint": "6a5444", "gain": 0.8, "rough_mul": 0.62, "rough_add": 0.04, "vary": 0.30, "joint": 0.007, "joint_metal": 0.0, "joint_col": Vector3(0.004, 0.003, 0.003)},
	"f.boardk": {"s": "sn_floor", "lib": "wood.timber", "tile": 1.5, "slab": Vector2(0.24, 4.2), "grain": 1.0, "tint": "2c2624", "gain": 0.8, "rough_mul": 0.32, "rough_add": 0.02, "vary": 0.30, "joint": 0.006, "joint_metal": 0.0, "joint_col": Vector3(0.002, 0.002, 0.002)},      # black boards somebody has polished for a hundred years
	"f.white": {"s": "sn_floor", "lib": "stone.marble.calacatta", "lib2": "stone.marble.black", "tile": 2.6, "slab": Vector2(1.2, 1.2), "rough_mul": 0.35, "vary": 0.05, "sat": 0.25, "calm": 0.6, "joint": 0.006, "joint_metal": 0.0, "joint_col": Vector3(0.35, 0.35, 0.36)},
	# lamps
	"g.oil": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.56, 0.22), "energy": 3.2, "tile": 0.6, "flick": 1.0, "lit": 1.0},
}

## what the Sanctum calls these, in this house's stuff (its parts are drawn with them)
const SAID_AGAIN := {
	"ash": "n.bas", "ashd": "n.stone", "cream": "n.cut", "cal": "n.bas.b", "brz": "n.iron", "brz.l": "n.iron", "brzd": "n.iron2", "brzb": "n.iron", "brass": "n.gilt", "brass.s": "n.giltb", "brass.l": "n.giltb", "brass.r": "n.gilt",
	"wood": "n.plank", "woods": "n.beam", "velv": "c.black", "dam": "c.khal", "gilt": "n.gilt", "felt": "n.felt"}


## the keys whose stones are to be read ahead (black_ninth.gd finds them in its builders)
static var wanted: Array = []


static func hue(h: String) -> Vector3:
	var c := Color.html((BnPlan.HUES[h] as Array)[0] if BnPlan.HUES.has(h) else "1c1a1c").srgb_to_linear()
	return Vector3(c.r, c.g, c.b)


static func lamp(h: String) -> Color:
	return (BnPlan.HUES[h] as Array)[1] if BnPlan.HUES.has(h) else Color(1.0, 0.62, 0.32)


## the table the house was last given, for the turntable, whose parts are not told theirs. Never as a meta of Engine's: the engine
## lets its own metas go after GDScript has gone, and a scripted object let go then ends the process in an access violation (every
## time the house was closed, until 2026-12-29). Held weakly: the house that made it keeps it
static var _table: WeakRef = null


static func table() -> RefCounted:
	return _table.get_ref() if _table != null else null


static func materials(m: RefCounted) -> void:
	if (m.get("added") as Dictionary).has("n.wall"):
		return
	_table = weakref(m)
	var ahead: Array = []
	for k: String in SPEC:
		m.call("add", k, SPEC[k])
		if wanted.has(k):
			ahead.append(k)
	m.call("load_all", ahead)
	for k: String in SAID_AGAIN:
		var s: Dictionary = (SPEC[SAID_AGAIN[k]] as Dictionary).duplicate()
		if k.ends_with(".l"):
			s["cast"] = false
		m.call("add", k, s)
	for h: String in BnPlan.EIGHT:
		var hex: String = BnPlan.HUES[h][0]
		m.call("add", "c." + h, {"both": true, "lib": "cloth.velvet", "tile": 1.1, "tint": hex, "gain": 1.5, "sat": 0.0, "rough_add": 0.12, "nscale": 0.6, "spec": 0.16, "macro_k": 0.2})
		m.call("add", "l." + h, {"lib": "leather.cuir_bouilli", "tile": 1.3, "tint": hex, "gain": 1.35, "sat": 0.0, "rough_mul": 0.45, "rough_add": 0.02, "nscale": 0.10, "macro_k": 0.45, "spec": 0.55, "rough_min": 0.16})
		m.call("add", "t." + h, {"lib": PAT + "xanadu/temple-tile-prismatic", "tile": 1.2, "tint": hex, "gain": 1.25, "rough_mul": 0.5, "nscale": 0.8, "macro_k": 0.3})
		var g := lamp(h)
		var gv := Vector3(g.r, g.g, g.b)
		m.call("add", "g." + h, {"s": "sn_glow", "lib": "stone.alabaster", "glow": gv, "energy": 1.5 if h != "white" else 2.4, "tile": 0.9, "rim": 0.8, "lit": 1.0})
		m.call("add", "gd." + h, {"s": "sn_glow", "lib": "stone.alabaster", "glow": gv, "energy": 0.38, "tile": 0.9, "rim": 0.8, "lit": 1.0})      # ... seen, and lighting nothing
		m.call("add", "p." + h, paper(m, gv, 0.85 if h != "white" else 1.2, gv * 0.30 + Vector3(0.02, 0.02, 0.02), {}))
	# twigs laid end on, dyed oxblood or smoked black (bn_orn.gd, `eave`)
	for q: Array in [["n.ends", Vector3(0.150, 0.034, 0.028)], ["n.endsk", Vector3(0.052, 0.040, 0.038)]]:
		var s := ShaderMaterial.new()
		s.shader = load(S + "bn_ends.gdshader")
		s.set_shader_parameter("dye", q[1])
		m.call("add", q[0], {"mat": s, "gi": Color(q[1].x, q[1].y, q[1].z)})
	# paper
	m.call("add", "p.lant", paper(m, Vector3(1.0, 0.030, 0.009), 0.66, Vector3(0.30, 0.012, 0.006), {"ribs": 0.075, "low": 0.42}))      # red lanterns
	m.call("add", "p.lant.out", paper(m, Vector3(1.0, 0.030, 0.009), 0.66, Vector3(0.30, 0.012, 0.006), {"ribs": 0.075, "low": 0.42}))      # exterior red lanterns (unlit in full sun)
	m.call("add", "p.oil", paper(m, Vector3(1.0, 0.55, 0.20), 0.85, Vector3(0.50, 0.36, 0.20), {"ribs": 0.075, "low": 0.45}))
	m.call("add", "p.bone", paper(m, Vector3(1.0, 0.80, 0.56), 0.75, Vector3(0.62, 0.55, 0.44), {"lattice": 0.28}))
	m.call("add", "p.dark", paper(m, Vector3(0.35, 0.42, 0.62), 0.05, Vector3(0.20, 0.17, 0.13), {"lattice": 0.28}))      # a pane with the night behind it
	# openwork
	for q: Array in [["x.star", "n.lac", 0, 0.30, 0.015], ["x.starg", "n.giltb", 0, 0.26, 0.011], ["x.step", "n.lac", 1, 0.62, 0.012], ["x.stepg", "n.giltb", 1, 0.62, 0.010], ["x.bars", "n.iron", 2, 0.16, 0.011], ["x.moon", "n.lac", 3, 0.42, 0.016],
			["x.net", "n.rope", 4, 0.16, 0.007], ["x.stone", "n.bas", 0, 0.42, 0.028], ["x.white", "n.white", 0, 0.34, 0.020]]:
		m.call("add", q[0], lattice(m, q[1], q[2], q[3], q[4]))
	# hangings: black with the Song in oxide, red with the Song in black, and the eight
	var song := sheet("song")
	m.call("add", "h.red", hang(m, "cloth.silk.slub", Vector3(0.42, 0.022, 0.012), {"strip": 0.0, "ink": Vector3(0.006, 0.005, 0.006), "song": song, "back": 0.25}))
	m.call("add", "h.black", hang(m, "cloth.silk.slub", Vector3(0.022, 0.019, 0.022), {"strip": 0.0, "ink": Vector3(0.60, 0.40, 0.14), "ink_metal": 0.75, "song": song}))
	m.call("add", "h.bone", hang(m, "cloth.cotton.muslin", Vector3(0.50, 0.44, 0.34), {"strip": 0.0, "ink": Vector3(0.008, 0.007, 0.008), "song": song, "back": 0.3}))
	m.call("add", "h.veil", hang(m, "cloth.silk.shot", Vector3(0.018, 0.013, 0.026), {"edge_w": 0.0, "sway": 0.16, "gusts": 1.0, "sheen": 2.4, "size": Vector2(6, 6)}))
	m.call("add", "h.flag", hang(m, "cloth.cotton.muslin", Vector3(0.030, 0.027, 0.030), {"edge_w": 0.0, "sway": 0.06, "gusts": 0.8, "size": Vector2(0.5, 0.4), "back": 0.35}))
	m.call("add", "h.pray", hang(m, "cloth.cotton.muslin", Vector3(0.017, 0.015, 0.018), {"edge_w": 0.0, "sway": 0.06, "gusts": 0.8, "size": Vector2(0.46, 0.40), "tile": 0.5, "back": 0.30, "strip": 0.0, "cols": 4.0, "ink": Vector3(0.26, 0.21, 0.14), "song": song}))
	for h: String in BnPlan.EIGHT:
		m.call("add", "h." + h, hang(m, "cloth.silk.slub", hue(h) * 1.1, {"edge_w": 0.0, "sway": 0.05, "back": 0.25}))
	for q: Array in [["h.khal", "khalat-wheel-brocade", Vector2(1.0, 4.0), 0.45, 0.6], ["h.poet", "portrait-sultan-poet", Vector2(1, 1), 0.7, 0.8], ["h.pens", "portrait-sultan-pensive", Vector2(1, 1), 0.7, 0.8], ["h.staff", "portrait-sultan-staff", Vector2(1, 1), 0.7, 0.8],
			["h.triu", "portrait-sultan-triumphant", Vector2(1, 1), 0.7, 0.8], ["h.sitar", "portrait-sultan-sitar", Vector2(1, 1), 0.7, 0.8], ["h.dome", "tapestry-pleasure-dome", Vector2(1, 1), 0.6, 0.7], ["h.ice", "tapestry-caves-of-ice", Vector2(1, 1), 0.7, 0.8]]:
		var tx: Texture2D = m.call("tex", PAT + "xanadu/" + q[1], "albedo")
		m.call("add", q[0], hang(m, "cloth.canvas", Vector3(0.4, 0.4, 0.4), {"fig": tx, "figs": q[2], "fig_sat": q[4], "edge_w": 0.0, "sway": 0.02, "dark": q[3]}))
	# the tabs a column is dressed in, and the coves of the ceilings
	for h: String in BnPlan.EIGHT + ["black", "ox"]:
		var hv := Vector3(0.020, 0.018, 0.020) if h == "black" else (Vector3(0.13, 0.012, 0.010) if h == "ox" else hue(h))
		m.call("add", "tab." + h, hang(m, "cloth.silk.slub", hv, {"size": Vector2(0.30, 0.46), "edge_w": 0.016, "hem_all": true, "sway": 0.003, "sheen": 1.0, "back": 0.02, "edge": Vector3(0.42, 0.26, 0.085)}))
		m.call("add", "col." + h, hang(m, "cloth.silk.slub", hv * 0.9, {"size": Vector2(2.6, 0.72), "edge_w": 0.030, "hem_all": true, "sway": 0.004, "sheen": 1.0, "back": 0.02, "edge": Vector3(0.42, 0.26, 0.085)}))
	m.call("add", "tab.khal", hang(m, "cloth.silk.slub", Vector3(0.05, 0.05, 0.05), {"size": Vector2(0.30, 0.46), "edge_w": 0.016, "hem_all": true, "sway": 0.003, "fig": m.call("tex", PAT + "xanadu/khalat-wheel-brocade", "albedo"), "figs": Vector2(0.45, 0.7), "fig_sat": 0.6, "fig_k": 0.75, "back": 0.02, "edge": Vector3(0.42, 0.26, 0.085)}))
	for h: String in BnPlan.EIGHT:
		var g := lamp(h)
		var c := ShaderMaterial.new()
		c.shader = load(S + "bn_cove.gdshader")
		c.set_shader_parameter("alb", m.call("tex", "wall.rubble.limewash", "albedo"))
		c.set_shader_parameter("paint", hue(h) * 0.5 + Vector3(0.01, 0.01, 0.01))
		c.set_shader_parameter("glow", Vector3(g.r, g.g, g.b))
		c.set_shader_parameter("energy", 0.80 if h != "white" else 1.3)
		m.call("add", "k." + h, {"mat": c, "lit": 1.0, "gi": Color(0.05, 0.05, 0.05), "emit": g, "e": 0.55})
	# rock
	# out of doors: grey, lichened, cracked, its beds broad and few. (The flow-banded one, a band to every hand's breadth, made timber of a cliff)
	m.call("add", "n.rock", rock(m, "rock.granite.tor", {"tile": 3.8, "tint": Vector3(0.50, 0.49, 0.49), "sat": 0.55, "beds": 0.75, "wet": 0.6, "rime": 0.30}))
	m.call("add", "n.rockd", rock(m, "rock.wet.dark", {"tile": 3.2, "tint": Vector3(1.9, 1.75, 1.7), "sat": 0.45, "beds": 0.35, "wet": 0.75, "rime": 0.0, "rough_mul": 0.8}))      # a wet cave
	m.call("add", "n.path", rock(m, "stone.chiselled", {"tile": 1.15, "tint": Vector3(0.47, 0.44, 0.41), "nscale": 0.9, "wet": 0.1, "worn": 0.8, "rime": 0.0, "course": Vector2(22.0 / 135.0, -34.0)}))      # cut out of it with a chisel, and trodden (a rock with drill marks looked like a quilt under a low lamp)
	for q: String in SCULPT:
		m.call("add", q, sculpt(m, SCULPT[q]))
	var fl := ShaderMaterial.new()
	fl.shader = load("res://black_ninth/shaders/bn_flame.gdshader")
	m.call("add", "flame", {"mat": fl, "cast": false, "lit": 1.0, "gi": Color(0.1, 0.05, 0.02), "emit": Color(1.0, 0.5, 0.2), "e": 0.8})
	var fb: ShaderMaterial = fl.duplicate()      # a brazier's: broad flames, so less of it and redder, or it is a crown of white paper
	fb.set_shader_parameter("wild", 1.0)
	fb.set_shader_parameter("speed", 0.8)
	fb.set_shader_parameter("core", Vector3(2.0, 0.98, 0.20))
	fb.set_shader_parameter("mid", Vector3(0.68, 0.125, 0.003))
	fb.set_shader_parameter("edge", Vector3(0.20, 0.014, 0.0))
	var em := ShaderMaterial.new()      # (what lies under them: coals, with a crust, and the fire in the cracks)
	em.shader = load("res://black_ninth/shaders/bn_ember.gdshader")
	m.call("add", "g.ember", {"mat": em, "lit": 1.0, "gi": m.call("avg", "ground.cinder"), "emit": Color(1.0, 0.20, 0.04), "e": 1.56})
	var cl := ShaderMaterial.new()
	cl.shader = load("res://black_ninth/shaders/bn_clear.gdshader")
	m.call("add", "clear", {"mat": cl, "cast": false, "lit": 1.0, "gi": Color(0.02, 0.02, 0.02)})
	m.call("add", "flame.b", {"mat": fb, "cast": false, "lit": 1.0, "gi": Color(0.1, 0.05, 0.02), "emit": Color(1.0, 0.45, 0.15), "e": 0.6})


static func paper(m: RefCounted, glow: Vector3, e: float, skin: Vector3, o: Dictionary) -> Dictionary:
	var s := ShaderMaterial.new()
	s.shader = load(S + "bn_paper.gdshader")
	s.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
	s.set_shader_parameter("glow", glow)
	s.set_shader_parameter("energy", e)
	s.set_shader_parameter("skin", skin)
	for q: String in o:
		s.set_shader_parameter(q, o[q])
	return {"mat": s, "cast": false, "lit": 1.0, "gi": Color(skin.x, skin.y, skin.z), "emit": Color(glow.x, glow.y, glow.z), "e": e * 0.5}


static func lattice(m: RefCounted, of: String, kind: int, cell: float, bar: float) -> Dictionary:
	var sp: Dictionary = SPEC[of]
	var s := ShaderMaterial.new()
	s.shader = load(S + "bn_lattice.gdshader")
	s.set_shader_parameter("alb", m.call("tex", sp["lib"], "albedo"))
	s.set_shader_parameter("rgh", m.call("tex", sp["lib"], "roughness"))
	var c := Color.html(sp.get("tint", "ffffff")).srgb_to_linear()
	s.set_shader_parameter("tint", Vector3(c.r, c.g, c.b) * float(sp.get("gain", 1.0)))
	s.set_shader_parameter("kind", kind)
	s.set_shader_parameter("cell", cell)
	s.set_shader_parameter("bar", bar)
	s.set_shader_parameter("metal", sp.get("metal", 0.0))
	s.set_shader_parameter("rough_mul", sp.get("rough_mul", 1.0))
	s.set_shader_parameter("rough_add", sp.get("rough_add", 0.0))
	return {"mat": s, "gi": Color(0.02, 0.02, 0.02)}


static func hang(m: RefCounted, lib: String, tint: Vector3, o: Dictionary) -> Dictionary:
	var s := ShaderMaterial.new()
	s.shader = load(S + "bn_hang.gdshader")
	s.set_shader_parameter("alb", m.call("tex", lib, "albedo"))
	s.set_shader_parameter("nrm", m.call("tex", lib, "normal"))
	s.set_shader_parameter("tint", tint)
	for q: String in o:
		if q == "dark":
			s.set_shader_parameter("tint", tint * float(o[q]))
			s.set_shader_parameter("fig_k", 1.0)
		else:
			s.set_shader_parameter(q, o[q])
	return {"mat": s, "cast": false, "gi": Color(minf(tint.x, 0.6), minf(tint.y, 0.6), minf(tint.z, 0.6))}      # (it moves: every lamp with a shadow would draw its whole room anew for it, sixty times a second)


static func rock(m: RefCounted, lib: String, o: Dictionary) -> Dictionary:
	var s := ShaderMaterial.new()
	s.shader = load(S + "bn_rock.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		s.set_shader_parameter(q[0], m.call("tex", lib, q[1]))
	s.set_shader_parameter("alb2", m.call("tex", "ground.snow.drift", "albedo"))
	for q: String in o:
		s.set_shader_parameter(q, o[q])
	var a: Color = m.call("avg", lib)
	var t: Vector3 = o.get("tint", Vector3.ONE)
	return {"mat": s, "gi": Color(a.r * t.x, a.g * t.y, a.b * t.z)}


## what the carved figures are made of (bn_sculpt.gd): a stuff, what shows where it is rubbed, what lies in the folds. `tile` is in a person's measure: a figure
## seven times as large has a texture seven times as large
const SCULPT := {
	"s.pale": {"lib": "wood.carved", "tile": 0.10, "tint": Vector3(0.62, 0.50, 0.36), "sat": 0.25, "gain": 1.25, "rough_mul": 0.8, "rough_add": 0.16, "nscale": 0.35, "spec": 0.25, "edge": Vector3(0.78, 0.66, 0.50), "edge_k": 0.35, "edge_rough": 0.7, "hollow": Vector3(0.10, 0.07, 0.045), "hollow_k": 0.7},
	"s.lacq": {"lib": "wood.lacquer.black", "tile": 0.3, "tint": Vector3(0.022, 0.020, 0.022), "sat": 0.0, "gain": 2.0, "rough_mul": 0.4, "rough_add": 0.10, "nscale": 0.08, "spec": 0.6, "edge": Vector3(0.05, 0.045, 0.05), "edge_k": 0.4, "edge_rough": 0.2},
	"s.oxl": {"lib": "wood.lacquer.crimson", "tile": 0.3, "tint": Vector3(0.62, 0.42, 0.42), "gain": 1.0, "rough_mul": 0.5, "rough_add": 0.12, "nscale": 0.10, "spec": 0.5, "edge": Vector3(0.34, 0.06, 0.05), "edge_k": 0.3, "edge_rough": 0.25, "hollow": Vector3(0.03, 0.005, 0.005), "hollow_k": 0.7},
	"s.violet": {"lib": "leather.cuir_bouilli", "tile": 0.24, "tint": Vector3(0.050, 0.022, 0.235), "sat": 0.0, "gain": 2.6, "rough_mul": 0.42, "rough_add": 0.10, "nscale": 0.10, "spec": 0.55, "edge": Vector3(0.20, 0.10, 0.26), "edge_k": 0.35, "edge_rough": 0.22, "hollow": Vector3(0.006, 0.002, 0.012), "hollow_k": 0.85},
	"s.robe": {"lib": "leather.cuir_bouilli", "tile": 0.22, "tint": Vector3(0.026, 0.020, 0.024), "sat": 0.0, "gain": 2.0, "rough_mul": 0.45, "rough_add": 0.14, "nscale": 0.12, "edge": Vector3(0.62, 0.40, 0.14), "edge_k": 0.75, "edge_metal": 0.5, "edge_rough": 0.38, "hollow": Vector3(0.003, 0.002, 0.003), "hollow_k": 0.8},
	"s.gilt": {"lib": "metal.gilt.leaf", "tile": 0.10, "tint": Vector3(0.95, 0.66, 0.28), "sat": 0.5, "gain": 1.5, "metal": 0.5, "rough_mul": 0.7, "rough_add": 0.12, "nscale": 0.2, "edge": Vector3(1.0, 0.76, 0.40), "edge_k": 0.5, "edge_metal": 0.5, "edge_rough": 0.25, "hollow": Vector3(0.030, 0.014, 0.006), "hollow_k": 0.95},
	"s.giltd": {"lib": "metal.gilt.leaf", "tile": 0.20, "tint": Vector3(0.62, 0.42, 0.17), "sat": 0.5, "gain": 1.4, "metal": 0.45, "rough_mul": 0.8, "rough_add": 0.20, "nscale": 0.25, "edge": Vector3(0.95, 0.68, 0.32), "edge_k": 0.7, "edge_metal": 0.5, "edge_rough": 0.30, "hollow": Vector3(0.020, 0.012, 0.008), "hollow_k": 1.0, "rime": 0.25},
	"s.hair": {"lib": "wood.lacquer.black", "tile": 0.2, "tint": Vector3(0.030, 0.034, 0.060), "sat": 0.0, "gain": 3.0, "rough_mul": 0.6, "nscale": 0.1, "edge": Vector3(0.10, 0.12, 0.20), "edge_k": 0.6, "edge_rough": 0.25},
	"s.iron": {"lib": "metal.iron.pitted", "tile": 0.2, "tint": Vector3(0.42, 0.41, 0.42), "sat": 0.2, "gain": 1.6, "metal": 0.5, "rough_mul": 0.7, "nscale": 0.4, "edge": Vector3(0.55, 0.55, 0.58), "edge_k": 0.8, "edge_metal": 0.5, "edge_rough": 0.25, "hollow": Vector3(0.02, 0.012, 0.01)},
	"s.mirror": {"lib": "stone.obsidian", "tile": 1.0, "tint": Vector3(0.008, 0.008, 0.010), "sat": 0.0, "rough_mul": 0.0, "rough_add": 0.045, "nscale": 0.0, "spec": 1.0, "hollow_k": 0.0},
	"s.giant": {"lib": "rock.granite.tor", "tile": 0.36, "tint": Vector3(0.52, 0.51, 0.50), "sat": 0.5, "gain": 1.0, "nscale": 0.8, "edge": Vector3(0.24, 0.22, 0.20), "edge_k": 0.45, "edge_rough": 0.8, "hollow": Vector3(0.012, 0.011, 0.012), "hollow_k": 0.85, "wet": 0.9, "rime": 0.35},
	"s.basalt": {"lib": "stone.basalt.polished", "tile": 0.7, "tint": Vector3(1.0, 1.0, 1.0), "gain": 1.3, "rough_mul": 0.8, "nscale": 0.3, "edge": Vector3(0.16, 0.15, 0.15), "edge_k": 0.5, "edge_rough": 0.35, "hollow": Vector3(0.004, 0.004, 0.005), "rime": 0.35, "wet": 0.3},
	"s.marble": {"lib": "stone.alabaster", "tile": 0.8, "tint": Vector3(1.0, 0.97, 0.92), "sat": 0.4, "gain": 1.05, "rough_mul": 0.6, "nscale": 0.15, "edge": Vector3(0.80, 0.77, 0.72), "edge_k": 0.4, "edge_rough": 0.3, "hollow": Vector3(0.10, 0.07, 0.05), "hollow_k": 0.6},
	"s.marbled": {"lib": "stone.alabaster", "tile": 0.3, "tint": Vector3(1.0, 1.0, 1.0), "sat": 0.1, "rough_mul": 0.4, "rough_add": 0.6, "nscale": 0.4, "hollow_k": 0.3},
	"s.bone": {"lib": "bone.skull", "tile": 0.5, "tint": Vector3(1.0, 0.95, 0.86), "sat": 0.7, "gain": 1.1, "nscale": 0.5, "edge": Vector3(0.75, 0.70, 0.60), "edge_k": 0.5, "edge_rough": 0.55, "hollow": Vector3(0.035, 0.022, 0.014), "hollow_k": 0.95, "rime": 0.2},
	"s.horn": {"lib": "wood.lacquer.black", "tile": 0.3, "tint": Vector3(0.09, 0.08, 0.075), "sat": 0.0, "gain": 2.0, "rough_mul": 0.7, "rough_add": 0.1, "nscale": 0.2, "edge": Vector3(0.24, 0.20, 0.16), "edge_k": 0.6, "edge_rough": 0.35},
	"s.wool": {"lib": "cloth.felt.boiled", "tile": 0.4, "tint": Vector3(0.050, 0.050, 0.062), "sat": 0.0, "gain": 1.6, "rough_add": 0.2, "nscale": 0.8, "spec": 0.15, "edge": Vector3(0.09, 0.09, 0.11), "edge_k": 0.4, "edge_rough": 0.95, "hollow": Vector3(0.004, 0.004, 0.006), "sheen": 0.6},
	"s.skin": {"lib": "leather.cuir_bouilli", "tile": 0.30, "tint": Vector3(0.300, 0.165, 0.105), "sat": 0.0, "gain": 1.5, "rough_mul": 0.35, "rough_add": 0.42, "nscale": 0.10, "spec": 0.35, "edge": Vector3(0.42, 0.25, 0.17), "edge_k": 0.3, "edge_rough": 0.5, "hollow": Vector3(0.10, 0.035, 0.022)},
	"s.raw": {"lib": "cloth.felt.boiled", "tile": 0.4, "tint": Vector3(0.52, 0.47, 0.39), "sat": 0.0, "rough_add": 0.2, "nscale": 0.8, "spec": 0.10, "edge": Vector3(0.62, 0.57, 0.49), "edge_k": 0.3, "edge_rough": 0.95, "hollow": Vector3(0.085, 0.072, 0.058), "hollow_k": 0.8},      # (undyed: what one came in)
	"s.net": {"lib": "fibre.rope", "tile": 0.12, "tint": Vector3(0.12, 0.10, 0.08), "sat": 0.4, "nscale": 0.8, "spec": 0.15, "hollow_k": 0.4},
	"s.black": {"lib": "cloth.wool.fulled", "tile": 0.32, "tint": Vector3(0.030, 0.026, 0.032), "sat": 0.0, "gain": 1.7, "rough_mul": 0.6, "rough_add": 0.38, "nscale": 0.9, "spec": 0.16, "edge": Vector3(0.070, 0.062, 0.076), "edge_k": 0.6, "edge_rough": 0.88, "hollow": Vector3(0.003, 0.003, 0.004), "sheen": 0.9},
	"s.porc": {"lib": "ceramic.mask.porcelain", "tile": 0.6, "tint": Vector3(0.93, 0.91, 0.87), "sat": 0.3, "gain": 1.15, "rough_mul": 0.4, "rough_add": 0.10, "nscale": 0.10, "spec": 0.7, "edge": Vector3(0.95, 0.93, 0.90), "edge_k": 0.3, "edge_rough": 0.2, "hollow": Vector3(0.10, 0.07, 0.06), "hollow_k": 0.55},
	"s.turban": {"lib": "cloth.silk.slub", "tile": 0.35, "tint": Vector3(0.036, 0.022, 0.050), "sat": 0.0, "gain": 1.5, "rough_mul": 0.6, "rough_add": 0.28, "nscale": 0.6, "spec": 0.25, "edge": Vector3(0.085, 0.060, 0.11), "edge_k": 0.8, "edge_rough": 0.66, "hollow": Vector3(0.004, 0.003, 0.006), "sheen": 0.9},
}
static func sculpt(m: RefCounted, o: Dictionary) -> Dictionary:
	var s := ShaderMaterial.new()
	s.shader = load(S + "bn_sculpt.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		s.set_shader_parameter(q[0], m.call("tex", o["lib"], q[1]))
	var t: Vector3 = o.get("tint", Vector3.ONE) * float(o.get("gain", 1.0))
	for q: String in o:
		if not q in ["lib", "gain", "tint"]:
			s.set_shader_parameter(q, o[q])
	s.set_shader_parameter("tint", t)
	var a: Color = m.call("avg", o["lib"])
	return {"mat": s, "gi": Color(minf(a.r * t.x, 0.9), minf(a.g * t.y, 0.9), minf(a.b * t.z, 0.9))}


## what is made on demand, and is there already: whoever asks for it again gives it as well (the walk test asks who draws with what only another zone gives)
static func again(m: Object, name: String) -> String:
	var by: Dictionary = (m.get("gave") as Dictionary).get(name, {})
	if not by.is_empty() and not by.has(m.get("who")):
		by[m.get("who")] = by.values()[0]
	return name


static var _said := {}      # name -> the words it was asked for with
static var _for := {}       # name -> for which table of materials


## the same material with something else about it, under a name of its own (a hanging of another size, a paper with a sign on it)
static func variant(m: RefCounted, key: String, name: String, o: Dictionary) -> String:
	var words := key + str(o)
	if (m.get("added") as Dictionary).has(name):
		if str(_said.get(name, words)) != words and int(_for.get(name, 0)) == m.get_instance_id():
			push_error("bn_mats: %s is two things: %s, and %s" % [name, _said[name], words])
		return again(m, name)
	_said[name] = words
	_for[name] = m.get_instance_id()
	if true:
		var sp: Dictionary = ((m.get("added") as Dictionary)[key] as Dictionary).duplicate()
		if not sp.has("mat"):      # (a stone out of SPEC, made only when it is asked for: its row with other words in it; a tint may be linear)
			var row := sp.merged(o, true)
			if row.get("tint") is Vector3:
				var t: Vector3 = row["tint"]
				var top := maxf(maxf(t.x, t.y), maxf(t.z, 1e-4))
				row["tint"] = Color(t.x / top, t.y / top, t.z / top).linear_to_srgb().to_html(false)
				row["gain"] = top
			m.call("add", name, row)
			return name
		var s := (sp["mat"] as ShaderMaterial).duplicate() as ShaderMaterial
		for q: String in o:
			s.set_shader_parameter(q, o[q])
		sp["mat"] = s
		m.call("add", name, sp)
	return name


static var _sheets := {}
static var _at := {}
## one of the baked sheets of writing (tools/make_script.py)
static func sheet(name: String) -> Texture2D:
	if not _sheets.has(name):
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://black_ninth/tex/%s.png" % name))
		if im == null:
			push_error("bn_mats: no sheet " + name)
			im = Image.create(8, 8, false, Image.FORMAT_L8)
		im.convert(Image.FORMAT_L8)
		im.generate_mipmaps()
		_sheets[name] = ImageTexture.create_from_image(im)
	return _sheets[name]


## where a sign stands on signs.png
static func sign_at(name: String) -> Vector4:
	if _at.is_empty():
		_at = JSON.parse_string(FileAccess.get_file_as_string("res://black_ninth/tex/signs.json"))
	var q: Array = _at.get(name, [0, 0, 0, 0])
	return Vector4(q[0], q[1], q[2], q[3])


## A SIGN of the house on a piece `size` metres large (its UV 0..1: Kit.panel): what it says (signs.json) and on what: "wood" gilt on black lacquer,
## "stone" cut into black stone, "bone" black on a bone plate, "cloth" gilt on black silk, "paper" ink on oiled paper, "red" black on red lacquer
const SIGN_ON := {
	"wood": {"lib": "wood.lacquer.black", "tile": 0.7, "tint": Vector3(1.4, 1.35, 1.3), "col": Vector3(0.62, 0.40, 0.14), "metal": 0.5, "rough": 0.30, "nscale": 0.2, "edge": 0.018},
	"stone": {"lib": "stone.basalt.polished", "tile": 0.9, "tint": Vector3(2.2, 2.1, 2.0), "col": Vector3(0.62, 0.40, 0.14), "metal": 0.5, "rough": 0.40, "nscale": 0.5},
	"bone": {"lib": "bone.skull", "tile": 0.5, "tint": Vector3(0.95, 0.90, 0.80), "col": Vector3(0.012, 0.010, 0.010), "metal": 0.0, "rough": 0.6, "nscale": 0.4},
	"cloth": {"lib": "cloth.silk.slub", "tile": 0.4, "tint": Vector3(0.035, 0.030, 0.036), "col": Vector3(0.60, 0.38, 0.13), "metal": 0.4, "rough": 0.42, "nscale": 0.5, "edge": 0.022},
	"paper": {"lib": "paper.parchment", "tile": 0.6, "tint": Vector3(0.80, 0.72, 0.58), "col": Vector3(0.018, 0.014, 0.014), "metal": 0.0, "rough": 0.7, "nscale": 0.3},
	"red": {"lib": "wood.lacquer.crimson", "tile": 0.7, "tint": Vector3(0.9, 0.8, 0.8), "col": Vector3(0.010, 0.008, 0.008), "metal": 0.0, "rough": 0.28, "nscale": 0.2, "edge": 0.018},
}
static func sign(m: RefCounted, word: String, size: Vector2, on := "wood") -> String:
	var name := "sign.%s.%s.%d.%d" % [word, on, roundi(size.x * 100.0), roundi(size.y * 100.0)]
	var a := sign_at(word)
	return _written(m, name, on, {"ink": sheet("signs"), "size": size, "at": a, "aspect": (a.z - a.x) * 1024.0 / maxf(1.0, (a.w - a.y) * 512.0)})


## A WRITTEN PAGE: so many lines of the Song, `seed` says which
static func page(m: RefCounted, name: String, size: Vector2, lines: int, seed := 0.0, o := {}) -> String:
	return _written(m, "leaf." + name, str(o.get("on", "paper")), {"ink": sheet("song"), "size": size, "lines": float(lines), "seed": seed, "margin": 0.10}.merged(o, true))


static func _written(m: RefCounted, name: String, on: String, o: Dictionary) -> String:
	if (m.get("added") as Dictionary).has(name):
		return again(m, name)
	var b: Dictionary = SIGN_ON[on]
	var s := ShaderMaterial.new()
	s.shader = load(S + "bn_sign.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		s.set_shader_parameter(q[0], m.call("tex", b["lib"], q[1]))
	for q: String in b:
		if q != "lib":
			s.set_shader_parameter(q, b[q])
	for q: String in o:
		if q != "on":
			s.set_shader_parameter(q, o[q])
	var c: Color = m.call("avg", b["lib"])
	var t: Vector3 = b["tint"]
	m.call("add", name, {"mat": s, "gi": Color(c.r * t.x, c.g * t.y, c.b * t.z)})
	return name
