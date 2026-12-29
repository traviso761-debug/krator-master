extends RefCounted
## THE STUFFS OF LONGSONG (longsong/PLAN.md, section 8): the Sanctum's table of materials (sanctum/sn_mats.gd) with this house's own keys put in. A builder
## names what it draws with; the kit asks the table. Whitewash and granite outside and in, brick and terracotta where a chapterhouse would have them, red lacquer and
## gilding where something is honoured, saffron in cloth only, blue in glass and mosaic only. No earth.
##   m.*  what the house is made of     f.*  floors, laid        c.*  cloth, solid        h.*  what hangs (UV 0..1, ls_parts.gd `cloth`)
##   x.*  openwork                      p.*  paper and glass with a light behind it       sh.*  painted shafts          g.*  lamps' own glow; and "flame"
## Whatever is not a row of SPEC is made only if some builder's text names it (`scan`): a key put together out of pieces has to stand somewhere whole.

const S := "res://longsong/shaders/"
const PAT := "../patterns/"

const SPEC := {
	# lime. (a scan of whitewash is a grey picture: `gain` makes it white again)
	"m.wall": {"lib": "wall.rubble.limewash", "tile": 2.4, "tint": "fbf3e2", "gain": 1.22, "sat": 0.6, "calm": 0.62, "nscale": 0.85, "macro_k": 0.34, "rough_add": 0.06, "spec": 0.3},      # the house's wall: eight hundred coats of lime over rubble
	"m.lime": {"lib": "plaster.white_stucco_02", "tile": 2.6, "tint": "fbf4e4", "gain": 1.55, "calm": 0.30, "nscale": 0.35, "macro_k": 0.25, "spec": 0.3},      # ... run smooth: reveals, vaults, cells
	"m.limes": {"lib": "plaster.white_stucco_02", "tile": 2.6, "tint": "d9c6a6", "gain": 1.05, "calm": 0.15, "nscale": 0.45, "macro_k": 0.75, "spec": 0.3},      # ... smoked: kitchens, lamp halls
	"m.limeg": {"lib": "plaster.white_stucco_02", "tile": 2.6, "tint": "e2e4e6", "gain": 1.15, "calm": 0.35, "nscale": 0.30, "macro_k": 0.25, "spec": 0.3},      # ... grey: rooms people read in
	"m.mold": {"lib": "plaster.white_stucco_02", "tile": 2.6, "tint": "fdf7ea", "gain": 1.60, "calm": 0.75, "nscale": 0.15, "macro_k": 0.10, "spec": 0.35},      # ... run with a template: mouldings
	"m.saff": {"lib": "plaster.ochre", "tile": 2.4, "tint": "f4e8d4", "gain": 0.82, "sat": 0.88, "nscale": 0.45, "macro_k": 0.45, "spec": 0.3},      # ochre lime: the top storey, and the back of a niche
	"m.red": {"lib": "plaster.limewash.red", "tile": 2.6, "tint": "ffe8dc", "gain": 1.35, "sat": 0.92, "nscale": 0.55, "macro_k": 0.45, "spec": 0.3},      # the Red Palace
	"m.redd": {"lib": "plaster.limewash.red", "tile": 2.6, "tint": "e8c8bc", "gain": 0.70, "sat": 0.85, "nscale": 0.55, "macro_k": 0.55, "spec": 0.3},
	"m.black": {"lib": "plaster.white_stucco_02", "tile": 2.6, "tint": "2a2826", "gain": 1.0, "nscale": 0.4, "macro_k": 0.4, "spec": 0.35},      # the black trapezoid round a door
	# stone
	"m.gran": {"lib": "stone.cut.b", "tile": 2.4, "tint": "eaeaec", "gain": 1.15, "nscale": 0.7, "macro_k": 0.45},      # granite in courses: plinths, the stair, whatever carries
	"m.grand": {"lib": "stone.cut", "tile": 2.4, "tint": "8d9096", "gain": 0.8, "nscale": 0.7, "macro_k": 0.5},
	"m.chis": {"lib": "stone.chiselled", "tile": 1.5, "tint": "d6d4d0", "gain": 0.95, "nscale": 0.6, "macro_k": 0.4},      # tooled: treads, kerbs, basins
	"m.chisd": {"lib": "stone.chiselled", "tile": 1.5, "tint": "8c8a88", "gain": 0.65, "nscale": 0.7, "macro_k": 0.5},
	"m.hone": {"lib": "stone.chiselled", "tile": 1.7, "tint": "d6cab8", "gain": 0.80, "calm": 0.22, "nscale": 0.30, "macro_k": 0.45, "rough_mul": 0.55, "rough_add": 0.08},      # granite that eight hundred years of soles have polished
	"m.fort": {"lib": "stone.fortress.block", "tile": 2.6, "tint": "f2ece6", "gain": 2.6, "sat": 0.6, "nscale": 0.8, "macro_k": 0.45},      # the great blocks underground
	"m.tuff": {"lib": "stone.ashlar.tuff", "tile": 2.4, "tint": "e6dccc", "gain": 1.25, "nscale": 0.7, "macro_k": 0.45},
	"m.sand": {"lib": "stone.sandstone.ashlar", "tile": 2.4, "tint": "ece0ca", "nscale": 0.5, "macro_k": 0.4},
	"m.white": {"lib": "stone.travertine", "tile": 2.6, "tint": "fdf8ee", "gain": 1.18, "sat": 0.55, "calm": 0.35, "nscale": 0.3, "macro_k": 0.25, "rough_mul": 0.75},      # the White Stair
	"m.shell": {"lib": "paving.shell.terrazzo", "tile": 2.0, "tint": "fff6ea", "gain": 1.02, "nscale": 0.25, "macro_k": 0.2, "rough_mul": 0.7},
	"m.bas": {"lib": "stone.basalt.polished", "tile": 2.2, "turn_k": 0.7, "tint": "ffffff", "gain": 1.1, "rough_mul": 0.85, "macro_k": 0.3, "nscale": 0.25},
	"m.flag": {"lib": "stone.flag.basalt", "tile": 2.4, "tint": "e4e2de", "gain": 1.5, "nscale": 0.8, "macro_k": 0.45},
	"m.drill": {"lib": "rock.hewn.drillmarked", "tile": 2.2, "tint": "d8d0c4", "gain": 0.95, "nscale": 1.0, "macro_k": 0.55},      # a way cut through the hill
	"m.dry": {"lib": "stone.corbel.slab", "tile": 2.0, "tint": "dcd8d0", "gain": 1.3, "nscale": 1.0, "macro_k": 0.5},
	"m.mani": {"lib": PAT + "order/mani-stone", "tile": 2.0, "tint": "ece8e0", "gain": 1.1, "nscale": 0.9, "macro_k": 0.4},
	"m.alab": {"lib": "stone.alabaster", "tile": 1.8, "tint": "fff8ea", "rough_mul": 0.8, "macro_k": 0.2, "nscale": 0.2},
	"m.neph": {"lib": "stone.nephrite", "tile": 1.6, "tint": "d0e8d8", "rough_mul": 0.6, "macro_k": 0.2, "nscale": 0.25},
	# brick and clay
	"m.brick": {"lib": "brick.buff", "tile": 1.3, "tint": "f0dcc6", "gain": 0.74, "sat": 0.8, "nscale": 0.8, "macro_k": 0.4},      # the drums' pale brick
	"m.brickr": {"lib": "brick.red", "tile": 1.9, "tint": "ffe6d8", "gain": 1.15, "sat": 0.85, "nscale": 0.8, "macro_k": 0.4},
	"m.bricks": {"lib": "brick.red", "tile": 1.9, "tint": "b89a88", "gain": 0.62, "sat": 0.6, "nscale": 0.9, "macro_k": 0.7},      # ... smoked, over a hearth
	"m.terra": {"lib": "ceramic.terracotta", "tile": 1.6, "tint": "f2ddd0", "gain": 0.62, "sat": 0.80, "nscale": 0.5, "macro_k": 0.4},
	"m.terrad": {"lib": "ceramic.terracotta.sooty", "tile": 1.6, "tint": "e6cabc", "gain": 0.52, "sat": 0.75, "nscale": 0.6, "macro_k": 0.5},
	"m.cone": {"lib": "roof.scale.terracotta", "tile": 1.5, "tint": "ffe8da", "gain": 1.05, "sat": 0.85, "nscale": 1.1, "macro_k": 0.45},      # scales of terracotta: the cones
	"m.tile": {"lib": "roof.clay_roof_tiles", "tile": 1.8, "tint": "ffe6d6", "gain": 2.2, "sat": 0.85, "nscale": 1.0, "macro_k": 0.4},
	"m.pot": {"lib": "ceramic.terracotta", "tile": 0.9, "tint": "e8cdb8", "gain": 0.50, "sat": 0.7, "nscale": 0.25, "macro_k": 0.5, "both": true},
	# timber
	"m.beam": {"lib": "wood.beam", "tile": 1.5, "tint": "f2dcc6", "gain": 1.05, "nscale": 0.8, "macro_k": 0.35},      # old, dark, sawn by hand
	"m.beamd": {"lib": "wood.beam", "tile": 1.5, "tint": "c8ac94", "gain": 0.55, "nscale": 0.8, "macro_k": 0.4},
	"m.timb": {"lib": "wood.timber", "tile": 1.6, "tint": "f6e4d0", "gain": 1.25, "nscale": 0.6, "macro_k": 0.3},
	"m.pale": {"lib": "wood.softwood", "tile": 1.6, "tint": "f4e6d2", "gain": 0.95, "nscale": 0.4, "macro_k": 0.3},      # new wood
	"m.plank": {"lib": "wood.plank.smoked", "tile": 1.7, "tint": "f0dcc4", "gain": 1.25, "nscale": 0.7, "macro_k": 0.35, "rough_mul": 0.85},
	"m.maho": {"lib": "wood.mahogany", "tile": 1.6, "tint": "f0c8a8", "gain": 2.4, "sat": 0.55, "nscale": 0.25, "macro_k": 0.25, "rough_mul": 0.8, "rough_add": 0.1},      # tables, desks, drawers
	"m.lacr": {"lib": "wood.lacquer.crimson", "tile": 1.6, "tint": "f8d0ba", "gain": 1.45, "sat": 0.88, "rough_mul": 0.7, "rough_add": 0.04, "nscale": 0.25, "macro_k": 0.3},
	"m.lack": {"lib": "wood.lacquer.black", "tile": 1.6, "tint": "ffffff", "gain": 1.6, "rough_mul": 0.7, "nscale": 0.2, "macro_k": 0.2, "rough_min": 0.16},
	"m.carv": {"lib": "wood.carved", "tile": 1.3, "tint": "f0dac2", "gain": 0.75, "sat": 0.75, "nscale": 1.1, "macro_k": 0.3},
	"m.kund": {"lib": "wood.kundal.abysslac", "tile": 1.8, "tint": "ffeede", "gain": 1.4, "nscale": 0.8, "macro_k": 0.25},      # panels of red, green and gold lotus: a ceiling where something is honoured
	# metal
	"m.brass": {"lib": "metal.brass.burnished", "tile": 1.4, "metal": 1.0, "tint": "fff0dc", "gain": 1.15, "sat": 0.85, "calm": 0.55, "rough_mul": 0.7, "rough_add": 0.10, "nscale": 0.10, "macro_k": 0.25, "gi": Color(0.30, 0.22, 0.09)},
	"m.brass2": {"both": true, "lib": "metal.brass.burnished", "tile": 1.4, "metal": 1.0, "tint": "fff0dc", "gain": 1.15, "sat": 0.85, "calm": 0.55, "rough_mul": 0.7, "rough_add": 0.10, "nscale": 0.10, "macro_k": 0.25, "gi": Color(0.30, 0.22, 0.09)},
	"m.brassl": {"cast": false, "lib": "metal.brass.burnished", "tile": 1.4, "metal": 0.6, "tint": "fff0dc", "gain": 1.2, "sat": 0.85, "calm": 0.55, "rough_mul": 0.7, "rough_add": 0.14, "nscale": 0.10, "macro_k": 0.25, "gi": Color(0.30, 0.22, 0.09)},      # a lamp's own fittings: they throw no shadow
	"m.brassd": {"lib": "metal.brass.burnished", "tile": 1.4, "metal": 0.9, "tint": "d8bc98", "gain": 0.62, "sat": 0.7, "calm": 0.35, "rough_mul": 0.9, "rough_add": 0.16, "nscale": 0.15, "macro_k": 0.6, "gi": Color(0.16, 0.12, 0.06)},      # not polished since
	"m.gilt": {"lib": "metal.gilt.leaf", "tile": 1.3, "metal": 0.9, "tint": "ffeccc", "gain": 1.05, "sat": 0.86, "rough_mul": 0.8, "rough_add": 0.12, "nscale": 0.28, "macro_k": 0.35, "gi": Color(0.44, 0.30, 0.10)},
	"m.gilt2": {"both": true, "lib": "metal.gilt.leaf", "tile": 1.3, "metal": 0.9, "tint": "ffeccc", "gain": 1.05, "sat": 0.86, "rough_mul": 0.8, "rough_add": 0.12, "nscale": 0.28, "macro_k": 0.35, "gi": Color(0.44, 0.30, 0.10)},
	"m.giltm": {"lib": "metal.gilt.leaf", "tile": 1.3, "metal": 0.45, "tint": "ffe8c0", "gain": 1.0, "sat": 0.86, "rough_mul": 0.7, "rough_add": 0.28, "nscale": 0.25, "macro_k": 0.25, "gi": Color(0.44, 0.30, 0.10)},      # matt: a line that has to be found where nothing shines
	"m.brz": {"lib": "metal.bronze.cast", "tile": 1.4, "metal": 0.75, "tint": "f2cf96", "gain": 1.05, "sat": 0.9, "nscale": 0.4, "rough_mul": 0.8, "rough_add": 0.08, "macro_k": 0.45},
	"m.brz2": {"both": true, "lib": "metal.bronze.cast", "tile": 1.4, "metal": 0.75, "tint": "f2cf96", "gain": 1.05, "sat": 0.9, "nscale": 0.4, "rough_mul": 0.8, "rough_add": 0.08, "macro_k": 0.45},
	"m.brzd": {"lib": "metal.bronze.cast", "tile": 1.8, "metal": 0.7, "tint": "c8a470", "gain": 0.55, "nscale": 0.5, "rough_mul": 0.9, "rough_add": 0.10, "macro_k": 0.6},
	"m.verd": {"lib": "metal.bronze.verdigris", "tile": 2.0, "metal": 0.35, "tint": "e6f2e6", "macro_k": 0.4, "nscale": 0.2, "calm": 0.4},
	"m.clock": {"lib": "metal.bronze.clockwork", "tile": 1.2, "metal": 0.8, "tint": "f0d8b8", "gain": 0.75, "nscale": 0.8, "macro_k": 0.3, "gi": Color(0.26, 0.17, 0.07)},
	"m.mantra": {"lib": "metal.copper.mantra", "tile": 1.1, "metal": 0.75, "tint": "f6d2b0", "gain": 1.1, "sat": 0.75, "nscale": 0.9, "macro_k": 0.3, "gi": Color(0.26, 0.11, 0.05)},
	"m.iron": {"lib": "metal.iron", "tile": 1.4, "metal": 0.7, "tint": "e0e0e4", "gain": 0.9, "sat": 0.5, "nscale": 0.6, "macro_k": 0.35, "rough_add": 0.04},
	"m.iron2": {"both": true, "lib": "metal.iron", "tile": 1.4, "metal": 0.7, "tint": "e0e0e4", "gain": 0.9, "sat": 0.5, "nscale": 0.6, "macro_k": 0.35, "rough_add": 0.04},
	"m.lead": {"lib": "metal.iron", "tile": 1.4, "metal": 0.3, "tint": "c4ccd6", "gain": 1.4, "sat": 0.2, "nscale": 0.3, "macro_k": 0.4, "rough_add": 0.18},
	# cloth that has a body: cushions, blankets, robes on a peg
	"c.saff": {"both": true, "lib": "cloth.wool.fulled", "tile": 0.8, "tint": "f09a1c", "gain": 3.0, "sat": 0.0, "nscale": 0.6, "rough_add": 0.15, "spec": 0.14, "macro_k": 0.25},
	"c.maro": {"both": true, "lib": "cloth.wool.fulled", "tile": 0.8, "tint": "7a1c1a", "gain": 3.0, "sat": 0.0, "nscale": 0.6, "rough_add": 0.15, "spec": 0.14, "macro_k": 0.25},
	"c.white": {"both": true, "lib": "cloth.cotton.muslin", "tile": 0.9, "tint": "f6f0e2", "gain": 2.5, "nscale": 0.4, "rough_add": 0.2, "spec": 0.14, "macro_k": 0.12},
	"c.wool": {"both": true, "lib": "cloth.wool.fulled", "tile": 0.8, "tint": "c8b698", "gain": 2.3, "nscale": 0.7, "rough_add": 0.15, "spec": 0.12, "macro_k": 0.3},      # undyed
	"c.grey": {"both": true, "lib": "cloth.wool.fulled", "tile": 0.8, "tint": "8a8c90", "gain": 2.0, "nscale": 0.7, "rough_add": 0.15, "spec": 0.12, "macro_k": 0.3},
	"c.dark": {"both": true, "lib": "cloth.wool.fulled", "tile": 0.8, "tint": "38302e", "gain": 2.4, "nscale": 0.7, "rough_add": 0.15, "spec": 0.12, "macro_k": 0.3},
	"c.brok": {"both": true, "lib": PAT + "historians/longsong-mandala-brocade", "tile": 1.2, "tint": "f0e0d0", "sat": 0.75, "gain": 0.9, "nscale": 0.5, "spec": 0.25, "macro_k": 0.15},
	"c.kesa": {"both": true, "lib": PAT + "historians/saffron-kesa-patchwork", "tile": 1.2, "tint": "f6e8d8", "sat": 0.85, "gain": 0.9, "nscale": 0.5, "spec": 0.16, "macro_k": 0.15},
	"c.rug": {"lib": "cloth.rug.temple", "tile": 2.0, "tint": "ffe8dc", "gain": 1.25, "nscale": 0.5, "rough_add": 0.15, "spec": 0.12, "macro_k": 0.25},
	"c.felt": {"both": true, "lib": "cloth.cotton.muslin", "tile": 1.2, "tint": "4c6a50", "gain": 1.9, "rough_add": 0.3, "macro_k": 0.2, "spec": 0.12},      # a reading table's
	# reed, rope, paper, sand
	"m.reed": {"both": true, "lib": "reed.mat.woven", "tile": 0.62, "tint": "e8dcb8", "sat": 0.75, "macro_k": 0.25, "rough_add": 0.1, "nscale": 0.8, "spec": 0.2},
	"m.rope": {"both": true, "lib": "fibre.rope", "tile": 0.30, "tint": "f0dcc0", "gain": 1.3, "sat": 0.8, "nscale": 1.2, "spec": 0.2},
	"m.parch": {"both": true, "lib": "paper.parchment", "tile": 0.9, "tint": "f2e9d4", "nscale": 0.3, "macro_k": 0.2},
	"m.days": {"lib": "ground.sand.dune", "tile": 1.6, "tint": "f4e2c4", "gain": 1.05, "nscale": 0.35, "macro_k": 0.3, "spec": 0.25},      # the sand
	"m.moss": {"lib": "ground.moss001", "tile": 1.8, "tint": "d8f0c0", "macro_k": 0.4},
	"m.turf": {"lib": "ground.turf.native", "tile": 2.2, "tint": "f0f4d8", "gain": 1.3, "macro_k": 0.4},
	"m.stars": {"lib": "ceiling.night.stars", "tile": 3.0, "gain": 1.6, "tint": "ffffff", "nscale": 0.1, "macro_k": 0.0},
	"m.trenc": {"lib": "mosaic.trencadis", "tile": 1.4, "tint": "fffaf0", "gain": 1.05, "rough_mul": 0.6, "nscale": 0.5, "macro_k": 0.15},
	"m.bark": {"lib": "bark.bark015", "tile": 0.9, "tint": "b8a894", "macro_k": 0.3},
	# floors: slabs, each its own piece of the stone
	"f.gran": {"s": "sn_floor", "lib": "stone.chiselled", "lib2": "stone.basalt.polished", "tile": 2.2, "slab": Vector2(1.5, 1.0), "tint": "d2cfca", "rough_mul": 0.75, "rough_add": 0.02, "vary": 0.22, "joint": 0.012, "joint_metal": 0.0, "joint_col": Vector3(0.05, 0.048, 0.045), "spec": 0.45, "calm": 0.25},
	"f.shell": {"s": "sn_floor", "lib": "paving.shell.terrazzo", "lib2": "stone.basalt.polished", "tile": 1.35, "slab": Vector2(1.625, 1.5), "tint": "dcb98c", "gain": 0.60, "rough_mul": 0.50, "rough_add": 0.02, "vary": 0.10, "joint": 0.012, "joint_metal": 1.0, "spec": 0.45},
	"f.flag": {"s": "sn_floor", "lib": "stone.flag.basalt", "lib2": "stone.travertine", "tile": 2.4, "slab": Vector2(1.5, 1.0), "gain": 1.5, "rough_mul": 0.8, "vary": 0.25, "joint": 0.016, "joint_metal": 0.0, "joint_col": Vector3(0.02, 0.02, 0.02)},
	"f.dark": {"s": "sn_floor", "lib": "stone.basalt.polished", "lib2": "stone.alabaster", "tile": 2.4, "slab": Vector2(1.6, 1.2), "gain": 1.2, "rough_mul": 0.55, "vary": 0.25, "joint": 0.010, "joint_metal": 1.0},
	"f.honey": {"lib": "paving.tiles144", "tile": 2.4, "tint": "ffeede", "gain": 1.5, "sat": 0.75, "rough_mul": 0.7, "nscale": 0.5, "macro_k": 0.35, "gi": Color(0.30, 0.235, 0.165)},      # square clay tiles, waxed (their own red would turn a white room red)
	"f.brick": {"lib": "paving.red_brick", "tile": 2.0, "tint": "ffeadc", "gain": 1.2, "nscale": 0.8, "macro_k": 0.4},
	"f.wood": {"lib": "wood.plank.smoked", "tile": 1.8, "tint": "f6deC0", "gain": 1.6, "nscale": 0.4, "macro_k": 0.3, "rough_mul": 0.55, "rough_add": 0.03},      # broad boards that are waxed on Sa'arde
	"f.woodl": {"lib": "wood.softwood", "tile": 1.9, "tint": "f2dcbc", "gain": 0.92, "nscale": 0.25, "macro_k": 0.3, "rough_mul": 0.50, "rough_add": 0.02},
	"f.reed": {"lib": "reed.mat.woven", "tile": 0.9, "tint": "e4dcb4", "sat": 0.8, "nscale": 0.8, "macro_k": 0.25, "rough_add": 0.1, "spec": 0.2},
}

## the Order's pictures, by the metre: key -> [set, tile (metres wide, high), what else ls_stuff.gdshader takes]
const PATS := {
	"m.glyph": ["order/glyph-relief", Vector2(3.2, 3.17), {"nscale": 1.1, "tint": Vector3(0.86, 0.78, 0.72), "sat": 0.85}],      # terracotta: circle, square, steps, a man
	"m.glyphs": ["order/glyph-relief", Vector2(1.6, 1.58), {"nscale": 1.1, "tint": Vector3(0.86, 0.78, 0.72), "sat": 0.85}],
	"m.glyphw": ["order/glyph-relief", Vector2(3.2, 3.17), {"nscale": 1.2, "tint": Vector3(3.1, 3.1, 3.0), "sat": 0.0}],      # ... under limewash
	"m.mosa": ["order/mosaic-band", Vector2(1.40, 0.802), {"nscale": 0.5, "rough_mul": 0.55, "tint": Vector3(0.95, 0.95, 0.95)}],
	"m.mosab": ["order/mosaic-band", Vector2(2.80, 1.604), {"nscale": 0.5, "rough_mul": 0.55, "tint": Vector3(0.95, 0.95, 0.95)}],
	"m.wheel": ["order/prayer-wheel", Vector2(1.60, 0.834), {"nscale": 1.1, "metal": 0.85, "tint": Vector3(1.25, 1.1, 0.95), "rough_mul": 0.8}],
	"m.books": ["order/book-spines", Vector2(1.60, 1.60), {"nscale": 0.7, "tint": Vector3(1.0, 0.95, 0.9), "sat": 0.75}],
	"m.booksb": ["order/book-spines", Vector2(1.60, 1.60), {"nscale": 0.7, "tint": Vector3(0.75, 0.62, 0.5), "sat": 0.45, "org": Vector2(0.7, 0.4)}],
	"m.etch": ["historians/procrastinator-bronze-etched", Vector2(2.4, 2.4), {"nscale": 0.9, "metal": 0.75, "tint": Vector3(0.95, 0.95, 0.95), "rough_mul": 0.8}],
	"m.mand": ["order/mandala-floor", Vector2(1, 1), {"fit": true, "nscale": 0.3, "gild": 0.8, "rough_mul": 0.6}],
	"m.mural": ["order/mural-cataclysm", Vector2(1, 1), {"fit": true, "nscale": 0.4, "sat": 0.72, "age": 0.55, "rough_add": 0.2}],
	"m.than": ["order/thangka-register", Vector2(1, 1), {"fit": true, "nscale": 0.4, "sat": 0.8, "age": 0.2, "rough_add": 0.2}],
	"m.rug": ["order/rug", Vector2(1, 1), {"fit": true, "nscale": 0.6, "sat": 0.85, "age": 0.35, "under": Vector3(0.24, 0.12, 0.08), "rough_add": 0.3}],
}

## what hangs: key -> [cloth set, tint, what else ls_hang.gdshader takes; `pic`: the picture on it]
const HANGS := {
	"h.val": ["cloth.cotton.muslin", Vector3(0.9, 0.9, 0.9), {"pic": "order/valance", "figs": Vector2(1, 1), "win": Vector4(0, 0, 1, 0.978), "noblue": 1.0, "sway": 0.006, "back": 0.25, "fig_sat": 0.9}],
	"h.saff": ["cloth.silk.slub", Vector3(0.86, 0.36, 0.018), {"edge_w": 0.03, "sway": 0.03, "back": 0.35, "edge": Vector3(0.40, 0.03, 0.02)}],
	"h.maro": ["cloth.silk.slub", Vector3(0.24, 0.018, 0.014), {"edge_w": 0.03, "sway": 0.03, "back": 0.3}],
	"h.white": ["cloth.cotton.muslin", Vector3(0.88, 0.85, 0.78), {"sway": 0.03, "back": 0.4}],
	"h.sheet": ["cloth.cotton.muslin", Vector3(0.92, 0.91, 0.88), {"sway": 0.12, "gusts": 1.0, "back": 0.5, "size": Vector2(2.2, 1.7)}],
	"h.brok": ["cloth.silk.slub", Vector3(0.5, 0.4, 0.3), {"pic": "historians/longsong-mandala-brocade", "figs": Vector2(1, 1), "fig_sat": 0.8, "sway": 0.02, "back": 0.1}],
	"h.kesa": ["cloth.silk.slub", Vector3(0.5, 0.4, 0.3), {"pic": "historians/saffron-kesa-patchwork", "figs": Vector2(1, 1), "fig_sat": 0.9, "sway": 0.02, "back": 0.25}],
	"h.than": ["cloth.canvas", Vector3(0.24, 0.02, 0.016), {"pic": "order/thangka-register", "figs": Vector2(1, 1), "hem": 0.14, "edge_w": 0.05, "sway": 0.008, "fig_sat": 0.85, "size": Vector2(1.6, 2.3)}],
	"h.mur": ["cloth.canvas", Vector3(0.24, 0.02, 0.016), {"pic": "order/mural-cataclysm", "figs": Vector2(1, 1), "hem": 0.16, "edge_w": 0.05, "sway": 0.008, "fig_sat": 0.8, "size": Vector2(4.4, 1.6)}],
	"h.felt": ["cloth.wool.fulled", Vector3(0.20, 0.13, 0.09), {"pleat": 0.42, "sway": 0.01, "worn": 0.6}],      # a felt over a doorway
	"h.feltr": ["cloth.wool.fulled", Vector3(0.40, 0.035, 0.026), {"pleat": 0.42, "sway": 0.01, "worn": 0.5, "edge_w": 0.05}],
}

## paper and glass with a light behind: key -> [glow, energy, skin, what else ls_paper.gdshader takes]
const PAPERS := {
	"p.oil": [Vector3(1.0, 0.52, 0.18), 1.05, Vector3(0.52, 0.38, 0.21), {"ribs": 0.075, "low": 0.45}],
	"p.pane": [Vector3(1.0, 0.56, 0.22), 0.85, Vector3(0.56, 0.44, 0.27), {"lattice": 0.22}],
	"p.bone": [Vector3(1.0, 0.76, 0.48), 0.85, Vector3(0.64, 0.56, 0.44), {"lattice": 0.28}],
	"p.day": [Vector3(0.92, 0.94, 1.0), 1.7, Vector3(0.66, 0.62, 0.54), {"lattice": 0.24, "day": 1.0}],      # a window's paper
	"p.dayw": [Vector3(1.0, 0.90, 0.74), 2.2, Vector3(0.66, 0.60, 0.50), {"lattice": 0.24, "day": 1.0}],      # ... with the sun on it
	"p.sky": [Vector3(0.78, 0.88, 1.0), 2.6, Vector3(0.50, 0.52, 0.55), {"day": 1.0}],      # ... a rooflight's frosted glass
	"p.blue": [Vector3(0.05, 0.16, 0.95), 1.5, Vector3(0.02, 0.05, 0.22), {"lattice": 0.16, "day": 1.0}],      # the Order's blue, which is glass
	"p.moon": [Vector3(0.86, 0.93, 1.0), 2.4, Vector3(0.60, 0.62, 0.64), {"day": 1.0, "tile": 2.0}],
}

## openwork: key -> [of which stuff, kind, cell, half a bar, what else]
const NETS := {
	"x.wheel": ["m.beam", 0, 0.62, 0.024, {}],
	"x.wheelr": ["m.lacr", 0, 0.46, 0.018, {}],
	"x.wheelg": ["m.giltm", 0, 0.42, 0.012, {}],
	"x.wheelw": ["m.mold", 0, 0.80, 0.036, {}],
	"x.great": ["m.beam", 0, 1.06, 0.040, {}],
	"x.glass": ["m.beam", 1, 0.36, 0.018, {}],
	"x.glassg": ["m.giltm", 1, 0.26, 0.010, {}],
	"x.glassw": ["m.terra", 1, 0.44, 0.034, {}],
	"x.bars": ["m.iron", 2, 0.15, 0.010, {}],
	"x.barsb": ["m.brass", 2, 0.12, 0.007, {}],
	"x.rays": ["m.beam", 3, 0.34, 0.016, {"rays": 32.0}],
	"x.raysg": ["m.brass", 3, 0.30, 0.010, {"rays": 24.0}],
	"x.net": ["m.rope", 4, 0.16, 0.007, {}],
	"x.netb": ["m.brass", 4, 0.10, 0.004, {}],
	"x.quarry": ["m.lead", 4, 0.17, 0.006, {}],      # a window's leading
}

## the hill: key -> [set, what ls_rock.gdshader takes]
const ROCKS := {
	"m.rock": ["rock.granite.tor.b", {"tile": 3.6, "tint": Vector3(0.80, 0.78, 0.80), "sat": 0.45, "beds": 0.45, "wet": 0.3, "vein_k": 0.6}],
	"m.rockd": ["rock.gneiss.banded", {"tile": 4.2, "tint": Vector3(0.62, 0.60, 0.64), "sat": 0.45, "beds": 0.75, "wet": 0.55, "vein_k": 0.7, "rough_mul": 0.9}],      # the cavern
	"m.rockf": ["stone.basalt.polished", {"tile": 2.6, "tint": Vector3(1.05, 1.0, 0.98), "sat": 0.6, "beds": 0.3, "wet": 0.10, "vein_k": 0.35, "rough_mul": 0.75, "rough_add": 0.10, "worn": 0.7}],      # its floor
	"m.rocks": ["rock.granite.tor", {"tile": 3.0, "tint": Vector3(0.95, 0.96, 1.0), "sat": 0.5, "beds": 0.3, "wet": 0.1}],      # standing stones in a garden
}

## a painted shaft: which bands stand where is a matter of how high it is: `shaft()`
const COLLAR := Vector2(0.333, 0.398)      # in the picture
const LOTUS := Vector2(0.483, 0.794)
const FOOT := Vector2(0.880, 0.957)

static var wanted := {}                    # every key some builder's text names


static func scan(files: Array) -> void:
	var rx := RegEx.create_from_string("\"((?:m|f|c|h|x|p|g|sh)\\.[a-z0-9_.]+)\"")
	for f: String in files:
		for m: RegExMatch in rx.search_all(FileAccess.get_file_as_string(f)):
			wanted[m.get_string(1)] = true
	for x: String in NETS:      # (a screen is made of something)
		if wanted.has(x):
			wanted[NETS[x][0]] = true


static func V3(h: String) -> Vector3:
	var c := Color.html(h).srgb_to_linear()
	return Vector3(c.r, c.g, c.b)


static func materials(m: RefCounted) -> void:
	if (m.get("added") as Dictionary).has("m.wall"):
		return
	for k: String in SPEC:
		m.call("add", k, SPEC[k])
	more(m)
	_lamps(m)


## what has been wanted since (`scan`): a zone that is built while the house stands may ask for stuffs nobody in it has
static func more(m: RefCounted) -> void:
	var had: Dictionary = m.get("added")
	var ahead: Array = []
	for k: String in SPEC:
		if wanted.has(k):
			ahead.append(k)
	var also: Array = []      # (the pictures the other tables ask for, read with the rest by the engine's threads)
	for t: Array in [[PATS, 0, PAT], [ROCKS, 0, ""], [HANGS, 0, ""]]:
		for k: String in t[0]:
			if wanted.has(k) and not had.has(k):
				also.append(str(t[2]) + str((t[0][k] as Array)[t[1]]))
				if t[0] == HANGS and (HANGS[k][2] as Dictionary).has("pic"):
					also.append(PAT + str(HANGS[k][2]["pic"]))
	var tmp: Array = []
	for i in also.size():
		m.call("add", "tmp.%d" % i, {"lib": also[i]})
		tmp.append("tmp.%d" % i)
	m.call("load_all", ahead + tmp)
	for k: String in tmp:
		(m.get("added") as Dictionary).erase(k)
		(m.get("gave") as Dictionary).erase(k)
	for k: String in PATS:
		if wanted.has(k) and not had.has(k):
			m.call("add", k, pat(m, PATS[k][0], PATS[k][1], PATS[k][2]))
	for k: String in HANGS:
		if wanted.has(k) and not had.has(k):
			m.call("add", k, hang(m, HANGS[k][0], HANGS[k][1], HANGS[k][2]))
	for k: String in PAPERS:
		if wanted.has(k) and not had.has(k):
			m.call("add", k, paper(m, PAPERS[k][0], PAPERS[k][1], PAPERS[k][2], PAPERS[k][3]))
	for k: String in NETS:
		if wanted.has(k) and not had.has(k):
			m.call("add", k, lattice(m, NETS[k][0], NETS[k][1], NETS[k][2], NETS[k][3], NETS[k][4]))
	for k: String in ROCKS:
		if wanted.has(k) and not had.has(k):
			m.call("add", k, rock(m, ROCKS[k][0], ROCKS[k][1]))
	if wanted.has("m.bulb") and not had.has("m.bulb"):
		var gb := ShaderMaterial.new()
		gb.shader = load(S + "ls_bulb.gdshader")
		m.call("add", "m.bulb", {"mat": gb, "cast": false, "gi": Color(0.4, 0.45, 0.42), "lit": 1.0})
	if wanted.has("m.thread") and not had.has("m.thread"):
		var th := ShaderMaterial.new()
		th.shader = load(S + "ls_thread.gdshader")
		th.render_priority = 2
		m.call("add", "m.thread", {"mat": th, "cast": false, "gi": Color(0.5, 0.4, 0.25), "lit": 1.0})


static func _lamps(m: RefCounted) -> void:
	var fl := ShaderMaterial.new()
	fl.shader = load(S + "ls_flame.gdshader")
	m.call("add", "flame", {"mat": fl, "cast": false, "lit": 1.0, "gi": Color(0.1, 0.05, 0.02), "emit": Color(1.0, 0.5, 0.2), "e": 0.8})
	var fb: ShaderMaterial = fl.duplicate()      # a hearth's: broad, and redder
	for q: Array in [["wild", 1.0], ["speed", 0.8], ["core", Vector3(2.0, 0.98, 0.20)], ["mid", Vector3(0.68, 0.125, 0.003)], ["edge", Vector3(0.20, 0.014, 0.0)]]:
		fb.set_shader_parameter(q[0], q[1])
	m.call("add", "flame.b", {"mat": fb, "cast": false, "lit": 1.0, "gi": Color(0.1, 0.05, 0.02), "emit": Color(1.0, 0.45, 0.15), "e": 0.6})
	# lamps' own glow, in this house's colours
	m.call("add", "g.oil", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.56, 0.24), "energy": 2.2, "tile": 0.7, "rim": 0.6, "flick": 1.0, "lit": 1.0})
	m.call("add", "g.wax", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.62, 0.30), "energy": 0.9, "tile": 0.7, "rim": 0.6, "flick": 1.0, "lit": 1.0})
	m.call("add", "g.green", {"s": "sn_glow", "lib": "stone.nephrite", "glow": Vector3(0.30, 0.86, 0.46), "energy": 0.30, "tile": 0.4, "lit": 1.0})      # a desk lamp's shade
	m.call("add", "g.valve", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.36, 0.08), "energy": 3.0, "tile": 0.4, "rim": 0.8, "lit": 1.0})
	m.call("add", "g.glyph", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.60, 0.22), "energy": 1.6, "tile": 0.8, "rim": 0.9, "flick": 0.4, "lit": 1.0})
	m.call("add", "g.blue", {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.05, 0.18, 1.0), "energy": 1.4, "tile": 0.8, "rim": 0.8, "lit": 1.0})


static func pat(m: RefCounted, lib: String, tile: Vector2, o: Dictionary) -> Dictionary:
	var s := ShaderMaterial.new()
	s.shader = load(S + "ls_stuff.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		var t: Texture2D = m.call("tex", PAT + lib, q[1])
		if t != null:
			s.set_shader_parameter(q[0], t)
	s.set_shader_parameter("tile", tile)
	for q: String in o:
		s.set_shader_parameter(q, o[q])
	var a: Color = m.call("avg", PAT + lib)
	var t: Vector3 = o.get("tint", Vector3.ONE)
	var k := 0.6 if float(o.get("metal", 0.0)) > 0.5 else 1.0
	return {"mat": s, "gi": Color(minf(a.r * t.x * k, 0.85), minf(a.g * t.y * k, 0.85), minf(a.b * t.z * k, 0.85))}


static func hang(m: RefCounted, lib: String, tint: Vector3, o: Dictionary) -> Dictionary:
	var s := ShaderMaterial.new()
	s.shader = load(S + "ls_hang.gdshader")
	s.set_shader_parameter("alb", m.call("tex", lib, "albedo"))
	s.set_shader_parameter("nrm", m.call("tex", lib, "normal"))
	s.set_shader_parameter("tint", tint * (0.5 / 0.27 * 0.5) if not o.has("pic") else tint)
	var g := Color(minf(tint.x, 0.8), minf(tint.y, 0.8), minf(tint.z, 0.8))
	for q: String in o:
		if q == "pic":
			s.set_shader_parameter("fig", m.call("tex", PAT + str(o[q]), "albedo"))
			g = m.call("avg", PAT + str(o[q]))
		else:
			s.set_shader_parameter(q, o[q])
	return {"mat": s, "cast": false, "gi": g}      # (it moves: every lamp with a shadow would draw its whole room anew for it, sixty times a second)


static func paper(m: RefCounted, glow: Vector3, e: float, skin: Vector3, o: Dictionary) -> Dictionary:
	var s := ShaderMaterial.new()
	s.shader = load(S + "ls_paper.gdshader")
	s.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
	s.set_shader_parameter("glow", glow)
	s.set_shader_parameter("energy", e)
	s.set_shader_parameter("skin", skin)
	for q: String in o:
		s.set_shader_parameter(q, o[q])
	return {"mat": s, "cast": false, "lit": 1.0, "gi": Color(skin.x, skin.y, skin.z), "emit": Color(glow.x, glow.y, glow.z), "e": 0.0 if o.has("day") else e * 0.5}      # (a window's paper gives the bake nothing: the lamp that stands for the day does)


static func lattice(m: RefCounted, of: String, kind: int, cell: float, bar: float, o := {}) -> Dictionary:
	var sp: Dictionary = SPEC[of]
	var s := ShaderMaterial.new()
	s.shader = load(S + "ls_lattice.gdshader")
	s.set_shader_parameter("alb", m.call("tex", sp["lib"], "albedo"))
	s.set_shader_parameter("rgh", m.call("tex", sp["lib"], "roughness"))
	s.set_shader_parameter("tint", V3(sp.get("tint", "ffffff")) * float(sp.get("gain", 1.0)))
	for q: Array in [["kind", kind], ["cell", cell], ["bar", bar], ["metal", sp.get("metal", 0.0)], ["rough_mul", sp.get("rough_mul", 1.0)], ["rough_add", sp.get("rough_add", 0.0)]]:
		s.set_shader_parameter(q[0], q[1])
	for q: String in o:
		s.set_shader_parameter(q, o[q])
	return {"mat": s, "gi": Color(0.10, 0.09, 0.08)}


static func rock(m: RefCounted, lib: String, o: Dictionary) -> Dictionary:
	var s := ShaderMaterial.new()
	s.shader = load(S + "ls_rock.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		s.set_shader_parameter(q[0], m.call("tex", lib, q[1]))
	for q: String in o:
		s.set_shader_parameter(q, o[q])
	var a: Color = m.call("avg", lib)
	var t: Vector3 = o.get("tint", Vector3.ONE)
	return {"mat": s, "gi": Color(a.r * t.x, a.g * t.y, a.b * t.z)}


## a painted shaft's own material: h high, r thick; at: how high its lotus stands (its middle). o: smoke, hands_k, plain (no bands but the foot's and the collar's)
static func shaft(m: RefCounted, name: String, h: float, r: float, at := 0.0, o := {}) -> String:
	if (m.get("added") as Dictionary).has(name):
		return again(m, name)
	var s := ShaderMaterial.new()
	s.shader = load(S + "ls_shaft.gdshader")
	s.set_shader_parameter("alb", m.call("tex", "wood.lacquer.crimson", "albedo"))
	s.set_shader_parameter("nrm", m.call("tex", "wood.lacquer.crimson", "normal"))
	s.set_shader_parameter("rgh", m.call("tex", "wood.lacquer.crimson", "roughness"))
	s.set_shader_parameter("pic", m.call("tex", PAT + "order/column-paint", "albedo"))
	s.set_shader_parameter("wood", m.call("tex", "wood.timber", "albedo"))
	s.set_shader_parameter("tint", V3("f6cdb6") * 1.45)      # (cinnabar that has been waxed for eight hundred years, and not new paint)
	s.set_shader_parameter("r0", r)
	var n := maxf(2.0, 2.0 * roundf(TAU * r / 0.52 * 0.5))      # (a petal is as wide as a hand is long, whatever the shaft)
	s.set_shader_parameter("rounds", n)
	var one := TAU * r / n / 0.157 * 1.023                        # metres that the whole picture would be high at that width
	var b := PackedVector4Array()
	b.append(Vector4(0.0, one * (FOOT.y - FOOT.x), FOOT.x, FOOT.y))
	b.append(Vector4(h - one * (COLLAR.y - COLLAR.x), h, COLLAR.x, COLLAR.y))
	if not o.get("plain", false):
		var q := one * (LOTUS.y - LOTUS.x) * 0.5
		var c := at if at > 0.0 else h * 0.5
		b.append(Vector4(c - q, c + q, LOTUS.x, LOTUS.y))
	s.set_shader_parameter("bands", b.size())
	b.resize(6)
	s.set_shader_parameter("band", b)
	for q: String in ["smoke", "hands_k", "hands", "noblue"]:
		if o.has(q):
			s.set_shader_parameter(q, o[q])
	m.call("add", name, {"mat": s, "gi": Color(0.26, 0.03, 0.02)})
	return name


## what is made on demand, and is there already: whoever asks for it again gives it as well (the walk test asks who draws with what only another zone gives)
static func again(m: Object, name: String) -> String:
	var by: Dictionary = (m.get("gave") as Dictionary).get(name, {})
	if not by.is_empty() and not by.has(m.get("who")):
		by[m.get("who")] = by.values()[0]
	return name


## the same material with something else about it, under a name of its own (a hanging of another size, a screen of another cell). A row of SPEC: its row with other
## words in it; a tint may be linear
static func variant(m: RefCounted, key: String, name: String, o: Dictionary) -> String:
	if (m.get("added") as Dictionary).has(name):
		return again(m, name)
	if not (m.get("added") as Dictionary).has(key):
		push_error("ls_mats: a variant of %s, which nobody has named" % key)
		return key
	var sp: Dictionary = ((m.get("added") as Dictionary)[key] as Dictionary).duplicate()
	if not sp.has("mat"):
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
		if q == "pic":
			s.set_shader_parameter("fig", m.call("tex", PAT + str(o[q]), "albedo"))
		else:
			s.set_shader_parameter(q, o[q])
	sp["mat"] = s
	m.call("add", name, sp)
	return name
