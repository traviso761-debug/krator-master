extends RefCounted
## THE SANCTUM'S MATERIALS (2026-12-23): one table of short keys, each a set of the shared library (core/materials/library) at its
## true size in metres, or one of the shaders in godot/sanctum/shaders. The kit asks mat(key) for a surface, casts(key) for whether
## it throws a shadow, and the light bake asks gi(key) for the plain colour and glow a voxel takes (a shader's own are invisible to
## VoxelGI). Images are read off the disk on worker threads: load_all(keys) first, then mat() on the main thread.
##   the palette: warm pale stone and black glass-smooth floors for the Heirs' masonry, dark bronze and brass for what is made,
##   green stone for paper and office light, onyx and alabaster where light comes through, ANCIENT WHITE only where the plan says
##   the old fabric shows. No red anywhere, no rays round a face (the Eternian laws).

const LIB := "res://../core/materials/library/"
const S := "res://sanctum/shaders/"
const KWorkers := preload("res://krator/kworkers.gd")

## s: shader; lib: the set; tile: metres; tint: srgb hex; the rest are the shader's own uniforms
const SPEC := {
	# masonry
	"ash": {"lib": "stone.travertine", "tile": 2.4, "tint": "f2ead8", "macro_k": 0.5, "nscale": 0.6},
	"ash.u": {"lib": "stone.travertine", "tile": 2.4, "tint": "f2e8d2", "macro_k": 0.5, "nscale": 0.6, "under": 0.38, "rough_add": 0.16, "spec": 0.3},      # (a floor with a ceiling over it, beside an open court)
	"ashd": {"lib": "stone.travertine", "tile": 2.4, "tint": "b3a792", "macro_k": 0.6, "nscale": 0.55},
	"cream": {"lib": "stone.marble.ashlar", "blocks": true, "tile": 2.4, "tint": "f4eee0", "macro_k": 0.4, "rough_mul": 1.0, "rough_add": 0.06, "calm": 0.55, "nscale": 0.18},
	"sand": {"lib": "stone.sandstone.ashlar", "tile": 2.4, "tint": "d8cfbc", "macro_k": 0.6, "sat": 0.7},
	"dark": {"lib": "stone.ashlar.tuff", "tile": 2.4, "tint": "6e6a64", "macro_k": 0.7, "sat": 0.4},
	"cal": {"lib": "stone.marble.calacatta", "tile": 2.6, "turn_k": 0.8, "rough_mul": 0.6, "macro_k": 0.1, "nscale": 0.18},
	"blk": {"lib": "stone.marble.black", "tile": 2.6, "turn_k": 0.8, "rough_mul": 0.55, "macro_k": 0.2, "nscale": 0.18},
	"blk.h": {"lib": "stone.marble.black", "tile": 2.6, "turn_k": 0.8, "rough_mul": 0.8, "rough_min": 0.44, "macro_k": 0.2, "nscale": 0.18},      # honed: where one sits
	"bas": {"lib": "stone.basalt.polished", "tile": 2.2, "turn_k": 0.7, "rough_mul": 0.9, "macro_k": 0.3, "nscale": 0.25},
	"ony": {"lib": "stone.onyx", "tile": 2.2, "rough_mul": 0.6, "macro_k": 0.2, "nscale": 0.18},
	"alab": {"lib": "stone.alabaster", "tile": 1.8, "rough_mul": 0.8, "macro_k": 0.2, "nscale": 0.25},
	"neph": {"lib": "stone.nephrite", "tile": 1.6, "rough_mul": 0.6, "macro_k": 0.2, "tint": "c8e6d0", "nscale": 0.30},
	"obs": {"lib": "stone.obsidian", "tile": 2.0, "rough_mul": 0.6, "calm": 0.55, "nscale": 0.04, "rough_min": 0.12},
	"obs.v": {"lib": "stone.obsidian", "tile": 4.9, "turn_k": 0.55, "rough_mul": 0.6, "calm": 0.55, "nscale": 0.04, "rough_min": 0.12},      # (a room of sixteen panels: at two metres there was one white feather in each of them)
	"carve": {"lib": "stone.carved.spiral.circuit", "tile": 1.6, "tint": "e6dcc6", "nscale": 1.5, "macro_k": 0.3},
	"conc": {"lib": "concrete.ancient", "tile": 4.0, "macro_k": 0.5, "tint": "c8c6c0"},
	"plas": {"lib": "plaster.white_stucco_02", "tile": 2.4, "tint": "ece4d4", "macro_k": 0.25, "nscale": 0.28, "calm": 0.3},
	# metal
	# (one bronze, clean: the burnished scan calmed and drawn to a hue of 44 degrees. A scan with a patina in it reads as rust under a warm lamp)
	"brz": {"lib": "metal.brass.burnished", "tile": 1.6, "metal": 1.0, "tint": "aec5ff", "gain": 1.55, "sat": 0.86, "calm": 0.72, "nscale": 0.06, "macro_k": 0.15, "rough_mul": 0.4, "rough_add": 0.25, "gi": Color(0.24, 0.20, 0.11)},
	"brz.l": {"lib": "metal.brass.burnished", "tile": 1.6, "metal": 1.0, "tint": "aec5ff", "gain": 1.55, "sat": 0.86, "calm": 0.72, "nscale": 0.06, "macro_k": 0.15, "rough_mul": 0.4, "rough_add": 0.25, "gi": Color(0.24, 0.20, 0.11), "cast": false},      # (a lantern's frame, where its lamp is asked for shadows: milk glass lights a room evenly, and a bare lamp behind bars papered the walls with squares)
	"brzd": {"both": true, "lib": "metal.brass.burnished", "tile": 1.6, "metal": 1.0, "tint": "a4bbff", "gain": 1.25, "sat": 0.86, "calm": 0.72, "nscale": 0.06, "macro_k": 0.15, "rough_mul": 0.4, "rough_add": 0.27, "gi": Color(0.17, 0.14, 0.08)},
	# ... and what a head is made of: bronze, honed stone, celadon, basalt, each without its veins
	"hd.b": {"both": true, "lib": "metal.brass.burnished", "tile": 1.6, "metal": 1.0, "tint": "b5caff", "gain": 2.49, "sat": 0.86, "calm": 0.72, "nscale": 0.05, "macro_k": 0.12, "rough_mul": 0.4, "rough_add": 0.24, "gi": Color(0.40, 0.32, 0.17)},
	"hd.w": {"both": true, "lib": "stone.alabaster", "tile": 2.2, "tint": "e9e8e6", "calm": 0.70, "nscale": 0.06, "macro_k": 0.05, "rough_mul": 0.5, "rough_add": 0.30},
	"hd.c": {"both": true, "lib": "ceramic.celadon.glazed", "tile": 1.6, "tint": "eadfe2", "calm": 0.93, "nscale": 0.05, "macro_k": 0.0, "rough_mul": 0.5, "rough_add": 0.10},
	"hd.k": {"both": true, "lib": "stone.basalt.polished", "tile": 1.8, "tint": "e4e6ed", "gain": 1.3, "sat": 0.5, "calm": 0.70, "nscale": 0.05, "macro_k": 0.0, "rough_mul": 0.6, "rough_add": 0.20},
	"brzb": {"lib": "metal.bronze.black.inlaid", "tile": 1.2, "metal": 0.9, "rough_mul": 0.8, "rough_add": 0.06, "nscale": 0.38, "macro_k": 0.2},
	"verd": {"lib": "metal.bronze.verdigris", "tile": 2.0, "metal": 0.35, "macro_k": 0.25, "nscale": 0.12, "calm": 0.72},
	"scale": {"lib": "metal.bronze.leafscale", "tile": 1.6, "metal": 0.9, "macro_k": 0.4},
	"brass.r": {"lib": "metal.brass.burnished", "tile": 1.4, "metal": 1.0, "rough_mul": 0.75, "rough_add": 0.07, "rough_min": 0.40, "nscale": 0.10, "macro_k": 0.25, "calm": 0.55},      # (a rail: under the light of the whole well a smoother one was a white line round every gallery)
	"brass": {"lib": "metal.brass.burnished", "tile": 1.4, "metal": 1.0, "rough_mul": 0.75, "rough_add": 0.07, "nscale": 0.10, "macro_k": 0.25, "calm": 0.55},
	"brass.s": {"lib": "metal.brass.burnished", "tile": 1.4, "metal": 0.45, "gain": 1.5, "rough_mul": 0.75, "rough_add": 0.12, "nscale": 0.10, "macro_k": 0.2, "calm": 0.55},      # (a stem: thin, under its own shade; all metal, it shows the dark behind it, and the shade floats)
	"brass.l": {"lib": "metal.brass.burnished", "tile": 1.4, "metal": 1.0, "rough_mul": 0.75, "rough_add": 0.07, "nscale": 0.10, "macro_k": 0.25, "calm": 0.55, "cast": false},      # (the frame of a shade: its lamp glows all over, so a ring a hand from the light throws no bar across the room)
	"gilt": {"lib": "metal.gilt.leaf", "tile": 1.4, "metal": 1.0, "rough_mul": 0.8, "rough_add": 0.04, "nscale": 0.35, "macro_k": 0.2},
	# (matt gold beside burnished, as a gilder does it: the flat parts of a frame, which would throw the sun back in one's eyes)
	"gilt.m": {"lib": "metal.gilt.leaf", "tile": 1.4, "metal": 1.0, "rough_mul": 0.6, "rough_add": 0.36, "nscale": 0.35, "macro_k": 0.2},
	# (a gold thread on black glass. No lamp in such a room may have a gloss, or it stands in every wall as an egg; and all metal, without a gloss to
	# answer to, would be a black thread)
	"gilt.t": {"lib": "metal.gilt.leaf", "tile": 1.4, "metal": 0.35, "gain": 1.4, "rough_mul": 0.8, "rough_add": 0.2, "nscale": 0.2, "macro_k": 0.2},
	"iron": {"lib": "metal.pewter", "tile": 1.6, "metal": 0.9, "tint": "6a7076", "macro_k": 0.4},
	"silv": {"lib": "metal.pewter", "tile": 1.2, "metal": 0.9, "tint": "d3d6d6", "gain": 1.5, "macro_k": 0.15, "nscale": 0.12, "rough_mul": 0.8},
	# (what the Ancients left. Old it may be, rusty it may not: here somebody has washed it every day for three hundred years)
	"anc": {"lib": "metal.ancient.white.macro", "tile": 3.2, "metal": 0.1, "rough_mul": 0.8, "macro_k": 0.2, "sat": 0.35},
	"ancd": {"lib": "metal.ancient", "tile": 2.4, "metal": 0.4, "macro_k": 0.3, "sat": 0.22},
	"cer": {"lib": "cyber.ceramic.surgical", "tile": 2.0, "rough_mul": 0.7, "macro_k": 0.1},
	"cab": {"lib": "cyber.cable.bundle", "tile": 0.8, "metal": 0.2},
	"cel": {"lib": "ceramic.celadon.glazed", "tile": 1.6, "rough_mul": 0.7, "macro_k": 0.1, "nscale": 0.22, "calm": 0.62},
	"mask": {"both": true, "lib": "ceramic.mask.porcelain", "tile": 1.0, "rough_mul": 0.7},
	# soft and made
	"wood": {"lib": "wood.mahogany", "tile": 1.6, "tint": "8a866a", "gain": 4.2, "sat": 0.14, "rough_mul": 1.0, "rough_add": 0.17, "nscale": 0.25, "macro_k": 0.2},
	"woods": {"lib": "wood.silver", "tile": 1.8, "macro_k": 0.2},
	"musl": {"lib": "cloth.cotton.muslin", "tile": 1.6, "tint": "f0ece2", "rough_add": 0.2, "macro_k": 0.1, "spec": 0.14},
	"velv": {"lib": "cloth.velvet", "tile": 1.4, "tint": "3c5a4a", "sat": 0.2, "rough_add": 0.15, "spec": 0.14},
	"pack.a": {"lib": "cloth.cotton.muslin", "tile": 1.1, "tint": "66747f", "gain": 1.1, "rough_add": 0.3, "macro_k": 0.3, "spec": 0.10},
	"pack.b": {"lib": "cloth.cotton.muslin", "tile": 1.1, "tint": "b09c78", "gain": 1.1, "rough_add": 0.3, "macro_k": 0.3, "spec": 0.10},
	"reed.mat": {"lib": "reed.mat.woven", "tile": 0.62, "tint": "b9bca4", "sat": 0.55, "macro_k": 0.25, "rough_add": 0.1, "nscale": 0.8, "spec": 0.2},
	"felt": {"lib": "cloth.cotton.muslin", "tile": 1.2, "tint": "8f948c", "rough_add": 0.3, "macro_k": 0.2, "spec": 0.14},
	"blkc": {"lib": "cloth.velvet", "tile": 1.4, "tint": "2a2a2e", "sat": 0.0, "rough_add": 0.15, "spec": 0.14},
	"dam": {"lib": "cloth.brocade.damask", "tile": 1.8, "tint": "a8bcae", "sat": 0.35, "rough_add": 0.1, "nscale": 0.22, "spec": 0.14},
	"rug": {"lib": "cloth.damask.maze", "tile": 2.4, "tint": "7e9486", "sat": 0.4, "rough_add": 0.2, "nscale": 0.35, "spec": 0.14},
	"parch": {"lib": "paper.parchment", "tile": 0.9, "tint": "efe6d2"},
	# ... and written on: a sheet on a desk, a form on a stand, a letter, a slip somebody dropped (sn_page.gdshader; laid with `panel`)
	"page.b": {"s": "sn_page", "lib": "paper.parchment", "tint": "efe6d2", "kind": 1, "size": Vector2(0.48, 0.629), "edge": Vector4(0.050, 0.046, 0.040, 0.052), "pitch": 0.0212, "high": 0.0150, "ruled": 1.0, "cast": false},
	"page.c": {"s": "sn_page", "lib": "paper.parchment", "tint": "efe6d2", "kind": 1, "size": Vector2(0.48, 0.629), "edge": Vector4(0.040, 0.046, 0.050, 0.052), "pitch": 0.0212, "high": 0.0150, "ruled": 1.0, "written": 0.68, "fresh": 11.0, "cast": false},
	"page.n": {"s": "sn_page", "lib": "paper.parchment", "tint": "efe6d2", "metres": true, "size": Vector2(0.143, 0.198), "edge": Vector4(0.014, 0.016, 0.012, 0.018), "pitch": 0.0092, "high": 0.0064},
	"page.h": {"s": "sn_page", "lib": "paper.parchment", "tint": "efe6d2", "cast": false},
	"page.d": {"s": "sn_page", "lib": "paper.parchment", "tint": "f3ecda", "kind": 2, "written": 0.7, "cast": false},
	"page.f": {"s": "sn_page", "lib": "paper.parchment", "tint": "f3ecda", "kind": 2, "size": Vector2(0.36, 0.495), "edge": Vector4(0.034, 0.036, 0.030, 0.030), "pitch": 0.0235, "high": 0.0155, "written": 0.45, "cast": false},
	"page.l": {"s": "sn_page", "lib": "paper.parchment", "tint": "f3ecda", "size": Vector2(0.30, 0.42), "edge": Vector4(0.040, 0.050, 0.036, 0.10), "pitch": 0.0215, "high": 0.0130, "written": 0.8, "cast": false},
	"page.y": {"s": "sn_page", "lib": "paper.parchment", "tint": "f3ecda", "size": Vector2(0.284, 0.184), "edge": Vector4(0.046, 0.062, 0.046, 0.062), "pitch": 0.060, "high": 0.040, "written": 1.0, "cast": false},      # (one line, in a large hand)
	"page.a": {"s": "sn_page", "lib": "paper.parchment", "tint": "efe6d2", "size": Vector2(0.30, 0.305), "edge": Vector4(0.030, 0.034, 0.026, 0.040), "pitch": 0.0200, "high": 0.0130, "written": 0.35, "cast": false},
	"page.s": {"s": "sn_page", "lib": "paper.parchment", "tint": "efe6d2", "metres": true, "size": Vector2(0.11, 0.17), "edge": Vector4(0.010, 0.012, 0.008, 0.030), "pitch": 0.0098, "high": 0.0070, "written": 0.55},
	"moss": {"lib": "ground.moss001", "tile": 1.8, "macro_k": 0.4},
	"turf": {"lib": "ground.turf.native", "tile": 2.2, "macro_k": 0.4, "sat": 0.8},
	"tea": {"lib": "foliage.tea.clipped", "tile": 1.4, "macro_k": 0.3, "nscale": 1.2},
	"soil": {"lib": "rock.wet.dark", "tile": 1.6, "tint": "8a7a68"},
	# floors
	"f.black": {"s": "sn_floor", "lib": "stone.marble.black", "lib2": "stone.basalt.polished", "tile": 2.6, "slab": Vector2(2.0, 2.0), "rough_mul": 0.34, "vary": 0.35},
	"f.way": {"s": "sn_floor", "lib": "stone.marble.calacatta", "tile": 2.6, "slab": Vector2(2.2, 1.65), "rough_mul": 0.7, "rough_add": 0.08, "vary": 0.06, "sat": 0.3, "calm": 0.5,      # (the white stone only the Heirs may walk on)
		"joint": 0.012, "joint_metal": 0.0, "joint_col": Vector3(0.12, 0.12, 0.12), "tint": "ffffff", "gain": 1.5, "pools": 0.24, "gi": Color(0.62, 0.61, 0.58)},
	"f.nave": {"s": "sn_floor", "lib": "stone.marble.black", "lib2": "stone.onyx", "tile": 2.6, "slab": Vector2(2.0, 2.0), "pat": 3, "p0": 9.0, "p1": 0.5, "rough_mul": 0.3, "vary": 0.3},
	"f.pale": {"s": "sn_floor", "lib": "stone.marble.calacatta", "lib2": "stone.marble.black", "tile": 2.6, "slab": Vector2(1.5, 1.5), "rough_mul": 0.5, "vary": 0.1, "sat": 0.45, "calm": 0.45},
	"f.check": {"s": "sn_floor", "lib": "stone.marble.calacatta", "lib2": "stone.marble.black", "tile": 2.6, "pat": 1, "p0": 1.6, "rough_mul": 0.45, "vary": 0.12, "calm": 0.45, "sat": 0.75},
	"f.ring": {"s": "sn_floor", "lib": "stone.marble.calacatta", "lib2": "stone.nephrite", "tile": 2.6, "slab": Vector2(1.6, 1.6), "pat": 2, "p0": 3.0, "p1": 0.7, "rough_mul": 0.5, "vary": 0.12, "calm": 0.45, "sat": 0.75},
	"f.court": {"s": "sn_floor", "lib": "stone.travertine", "lib2": "stone.flag.basalt", "tile": 2.4, "slab": Vector2(1.8, 1.2), "pat": 2, "p0": 7.0, "p1": 1.2, "rough_mul": 1.0, "rough_add": 0.1, "vary": 0.16, "joint": 0.02, "joint_metal": 0.0, "joint_col": Vector3(0.05, 0.05, 0.045)},
	"f.flag": {"s": "sn_floor", "lib": "stone.flag.basalt", "lib2": "stone.travertine", "tile": 2.4, "slab": Vector2(1.5, 1.0), "rough_mul": 0.8, "vary": 0.25, "joint": 0.018, "joint_metal": 0.0, "joint_col": Vector3(0.02, 0.02, 0.02)},
	"f.reg": {"s": "sn_floor", "lib": "stone.marble.calacatta", "lib2": "stone.marble.black", "tile": 2.6, "slab": Vector2(1.25, 1.0), "rough_mul": 0.5, "vary": 0.1, "sat": 0.45, "calm": 0.45},
	"f.loz": {"s": "sn_floor", "lib": "stone.marble.calacatta", "lib2": "stone.nephrite", "tile": 2.6, "slab": Vector2(1.25, 1.0), "pat": 5, "p0": 4.0, "p1": 0.25, "rough_mul": 0.45, "vary": 0.1, "sat": 0.45, "calm": 0.45},
	"f.blkloz": {"s": "sn_floor", "lib": "stone.marble.black", "lib2": "stone.alabaster", "tile": 2.6, "slab": Vector2(1.5, 1.5), "pat": 5, "p0": 6.0, "p1": 0.3, "rough_mul": 0.36, "vary": 0.25},
	"f.cer": {"s": "sn_floor", "lib": "cyber.ceramic.surgical", "tile": 2.0, "slab": Vector2(1.2, 1.2), "rough_mul": 0.5, "vary": 0.05, "calm": 0.92, "joint": 0.008, "joint_col": Vector3(0.3, 0.32, 0.33)},
	# what grows (cards), and what it grows on
	"bark": {"lib": "bark.bark015", "tile": 0.9, "tint": "b8a894", "macro_k": 0.3},
	# (a leaf gives back a seventh of the light it gets and lets as much through: brighter than that, the one tree that stands in the sun is white)
	"l.ginkgo": {"s": "sn_leaf", "lib": "card.ginkgo", "tint": "bcc68c", "back": 0.9, "sway": 0.02},
	"l.willow": {"s": "sn_leaf", "lib": "card.willow.woolly", "pin": 1.0, "back": 0.4, "tint": "b2bba6"},
	"l.fern": {"s": "sn_leaf", "lib": "card.fern.porcelain", "pin": 1.0, "back": 0.7, "tint": "b8d2a8"},
	"l.frond": {"s": "sn_leaf", "lib": "card.treefern", "grid": Vector2(1, 1), "pin": 1.0, "back": 0.7, "sway": 0.05},
	"l.palm": {"s": "sn_leaf", "lib": "card.palm.fan", "pin": 1.0, "back": 0.5},
	"l.greens": {"s": "sn_leaf", "lib": "card.crop.greens", "pin": 1.0, "back": 0.6},
	"l.tea": {"s": "sn_leaf", "lib": "card.crop.tea", "pin": 1.0, "back": 0.5},
	"l.grain": {"s": "sn_leaf", "lib": "card.crop.grainhead", "pin": 1.0, "back": 0.6, "tint": "f0e2b0"},
	"l.vine0": {"s": "sn_leaf", "lib": "card.vine.hanging.0", "tint": "d4e6b4", "gain": 1.75, "grid": Vector2(1, 1), "pin": 2.0, "back": 1.3, "sway": 0.06},
	"l.vine1": {"s": "sn_leaf", "lib": "card.vine.hanging.1", "tint": "d4e6b4", "gain": 1.75, "grid": Vector2(1, 1), "pin": 2.0, "back": 1.3, "sway": 0.06},
	"l.vine4": {"s": "sn_leaf", "lib": "card.vine.hanging.4", "tint": "d4e6b4", "gain": 1.75, "grid": Vector2(1, 1), "pin": 2.0, "back": 1.3, "sway": 0.06},
	"l.lotus": {"s": "sn_leaf", "lib": "card.lotus", "back": 0.2, "sway": 0.006},
	# lamp glass, and light through stone
	"g.warm": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.62, 0.30), "energy": 2.6, "tile": 0.9, "lit": 1.0},
	"g.lamp": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.58, 0.26), "energy": 5.0, "tile": 0.7, "flick": 1.0, "lit": 1.0},
	"g.hall": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.50, 0.39, 0.25), "energy": 0.62, "tile": 3.0, "lit": 1.0},      # (a lit hall, seen from sixty metres off: sanctum.gd, _make_blinds)
	"g.dim": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.60, 0.30), "energy": 0.55, "tile": 0.9, "lit": 1.0},
	"g.neph": {"s": "sn_glow", "lib": "stone.nephrite", "glow": Vector3(0.42, 1.0, 0.60), "energy": 2.4, "tile": 0.6, "lit": 1.0},
	"g.bowl": {"both": true, "s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.74, 0.46), "energy": 1.05, "tile": 0.8, "rim": 0.55, "lit": 1.0},      # a bowl of alabaster with a lamp in it: stone first, light second
	"g.cloth": {"s": "sn_glow", "lib": "cloth.cotton.muslin", "glow": Vector3(1.0, 0.74, 0.44), "energy": 1.05, "tile": 0.6, "rim": 0.45, "near": Vector2(0.12, 0.34), "lit": 1.0},      # and a shade of cloth
	"g.under": {"s": "sn_glow", "lib": "cloth.cotton.muslin", "glow": Vector3(1.0, 0.74, 0.44), "energy": 2.4, "tile": 0.6, "rim": 0.6, "near": Vector2(0.20, 0.62), "lit": 1.0},      # the cloth stretched under such a lamp, a hand from it: what one sees who stands below, and it was grey
	"g.shade": {"s": "sn_glow", "lib": "stone.nephrite", "glow": Vector3(0.34, 0.86, 0.50), "energy": 0.32, "tile": 0.4, "lit": 1.0},      # a desk lamp's shade: seen from above it is stone with a light in it
	"g.cyan": {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.10, 0.80, 0.95), "energy": 3.6, "tile": 1.0, "rim": 0.9, "lit": 1.0},
	"g.day": {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.80, 0.90, 1.0), "energy": 4.0, "tile": 2.0, "rim": 0.85, "lit": 1.0},
	"g.white": {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(1.0, 0.97, 0.92), "energy": 5.0, "tile": 1.0, "rim": 0.9, "lit": 1.0},
	"g.gold": {"s": "sn_glow", "lib": "stone.onyx", "glow": Vector3(1.0, 0.55, 0.18), "energy": 2.0, "tile": 1.6, "rim": 0.8, "lit": 1.0},
	"g.off": {"lib": "stone.alabaster", "tile": 0.9, "tint": "8a8478", "rough_mul": 0.6},
}

var added := {}        # keys a zone makes for itself (add())
var who := ""          # whose turn it is while the building is made (the host says): what each zone gives and asks for is kept for tools/key_clash.gd
var gave := {}         # name -> {who: recipe}
var asked := {}        # name -> {who: true}
var _m := {}
var _imgs := {}        # "lib/kind" -> Image
var _tex := {}
var _avg := {}         # lib -> mean linear Color
var _gi := {}
var missing: Array = []
var _owed: Array = []         # the maps the game's cook has not met yet, read as plain pixels this time: [path, role]
var _mx := Mutex.new()
var _cook: Thread = null
var _cook_stop := false


## the shader surfaces every zone shares
func common() -> void:
	var tb := ShaderMaterial.new()
	tb.shader = load(S + "sn_tube.gdshader")
	tb.set_shader_parameter("alb", tex("metal.brass.burnished", "albedo"))
	tb.set_shader_parameter("rgh", tex("metal.brass.burnished", "roughness"))
	add("tube", {"mat": tb, "gi": Color(0.35, 0.25, 0.1)})
	add("tube.l", {"mat": tb, "gi": Color(0.35, 0.25, 0.1), "cast": false})
	var wide := tb.duplicate() as ShaderMaterial
	wide.set_shader_parameter("every", 9.0)
	wide.set_shader_parameter("glass", 2.2)
	wide.set_shader_parameter("speed", 14.0)
	wide.set_shader_parameter("gap", 31.0)
	wide.set_shader_parameter("ring", 0.2)
	add("main", {"mat": wide, "gi": Color(0.35, 0.25, 0.1)})
	var fr := ShaderMaterial.new()
	fr.shader = load(S + "sn_frost.gdshader")
	add("frost", {"mat": fr, "lit": 1.0, "gi": Color(0.3, 0.3, 0.3), "emit": Color(1.0, 0.8, 0.5), "e": 0.35})
	var wt := ShaderMaterial.new()
	wt.shader = load(S + "sn_water.gdshader")
	add("water", {"mat": wt, "gi": Color(0.02, 0.03, 0.03), "cast": false})
	var sc := ShaderMaterial.new()
	sc.shader = load(S + "sn_scan.gdshader")
	add("scan", {"mat": sc, "gi": Color(0, 0, 0), "cast": false})
	var gl := StandardMaterial3D.new()
	gl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gl.albedo_color = Color(0.72, 0.86, 0.86, 0.10)
	gl.roughness = 0.04
	gl.metallic_specular = 0.7
	gl.cull_mode = BaseMaterial3D.CULL_DISABLED
	add("glass", {"mat": gl, "gi": Color(0.6, 0.7, 0.7), "cast": false, "lit": 1.0})
	# the robes: black for the censors, green for the proxies, ash for the clerks, cream for a gold house, straw for who asks
	for q: Array in [["robe.k", "2c2c30", 0.0], ["robe.g", "4f7a63", 0.2], ["robe.a", "8d8c86", 0.1], ["robe.w", "e9e2d2", 0.3], ["robe.s", "a5957a", 0.5]]:
		var rb := ShaderMaterial.new()
		rb.shader = load(S + "sn_robe.gdshader")
		rb.set_shader_parameter("alb", tex("cloth.wool.fulled", "albedo"))
		rb.set_shader_parameter("nrm", tex("cloth.wool.fulled", "normal"))
		rb.set_shader_parameter("tint", lin(q[1]) * 1.5)
		rb.set_shader_parameter("sat", q[2])
		var g := lin(q[1])
		add(q[0], {"mat": rb, "gi": Color(g.x, g.y, g.z)})
	# what a figure wears that is not cloth moves with it: the same shader, as metal and as porcelain
	for q: Array in [["robe.gilt", "metal.gilt.leaf", "ffffff", 1.0, 0.34, 0.7], ["robe.brass", "metal.brass.burnished", "ffffff", 1.0, 0.36, 1.4], ["robe.mask", "ceramic.mask.porcelain", "ffffff", 0.0, 0.32, 1.0]]:
		var rm := ShaderMaterial.new()
		rm.shader = load(S + "sn_robe.gdshader")
		rm.set_shader_parameter("alb", tex(q[1], "albedo"))
		rm.set_shader_parameter("nrm", tex(q[1], "normal"))
		rm.set_shader_parameter("tint", lin(q[2]))
		rm.set_shader_parameter("sat", 1.0)
		rm.set_shader_parameter("fuzz", 0.0)
		rm.set_shader_parameter("metal", q[3])
		rm.set_shader_parameter("rough", q[4])
		rm.set_shader_parameter("tile", q[5])
		rm.set_shader_parameter("depth", 0.12)
		add(q[0], {"mat": rm, "gi": avg(q[1])})
	var bn := ShaderMaterial.new()
	bn.shader = load(S + "sn_cloth.gdshader")
	bn.set_shader_parameter("alb", tex("cloth.velvet", "albedo"))
	bn.set_shader_parameter("nrm", tex("cloth.velvet", "normal"))
	add("banner", {"mat": bn, "gi": Color(0.03, 0.03, 0.03)})
	for q: Array in [["port", "5f8069"], ["port.k", "3a3c42"], ["port.s", "b5a886"]]:       # the cloth of a curtained door: green, black, straw
		var pt := ShaderMaterial.new()
		pt.shader = load(S + "sn_drape.gdshader")
		pt.set_shader_parameter("alb", tex("cloth.velvet", "albedo"))
		pt.set_shader_parameter("nrm", tex("cloth.velvet", "normal"))
		var g := lin(q[1])
		pt.set_shader_parameter("tint", g)
		add(q[0], {"mat": pt, "gi": Color(g.x, g.y, g.z) * 0.6})


## an atlas of 8 x 8 Eternian signs, white on black, for the shaders that write (the Roll's plates)
func signs() -> Texture2D:
	if _tex.has("signs"):
		return _tex["signs"]
	const KS := preload("res://krator/kscript_plaques.gd")
	var db: Dictionary = KS._ensure_eternian_json().get("signs", {})
	var im := Image.create(512, 512, false, Image.FORMAT_RGBA8)
	im.fill(Color.BLACK)
	var hgt := PackedFloat32Array()
	hgt.resize(512 * 512)
	var names: Array = db.keys().filter(func(q: String) -> bool: return not q.begins_with("n") or q in ["no", "needle", "north"])
	for j in mini(64, names.size()):
		KS._fill_et_polys(im, hgt, (db[names[j]] as Dictionary)["polys"], Vector2(j % 8, j / 8) * 64.0 + Vector2(6, 6), 1.3, Color.WHITE, 1.0)
	im.convert(Image.FORMAT_L8)
	im.generate_mipmaps()
	_tex["signs"] = ImageTexture.create_from_image(im)
	return _tex["signs"]


func spec(key: String) -> Dictionary:
	return added.get(key, SPEC.get(key, {}))


## a zone's own material: a spec as above, or {"mat": Material, "gi": Color, "emit": Color, "e": float, "cast": bool}
func add(key: String, sp: Dictionary) -> void:
	added[key] = sp
	if not gave.has(key):
		gave[key] = {}
	gave[key][who] = sp


func casts(key: String) -> bool:
	var s := spec(key)
	return bool(s.get("cast", not s.has("lit")))


static func _path(lib: String, kind: String) -> String:
	# (a set of the library by its name; "patterns/<people>/<set>": one of core/materials/patterns; "res://...": a folder of a scene's own)
	var dir := ProjectSettings.globalize_path(lib) if lib.begins_with("res://") else ProjectSettings.globalize_path("res://").path_join("../core/materials/" + ("" if lib.begins_with("patterns/") else "library/") + lib)
	for ext: String in [".jpg", ".png"]:
		var p := dir.path_join(kind + ext)
		if FileAccess.file_exists(p):
			var f := FileAccess.open(p, FileAccess.READ)
			if f != null and f.get_length() > 2048:
				return p
	return ""


## every image the keys need, on worker threads and out of the game's own cook (krator/cook.gd), where each is compressed for the card
## once and read back after that. (As plain pixels the building's stones were 2.2 GB of an 8 GB card.) The first goes alone, as
## krator/kmat.gd's prefetch has it: the engine's first image work, started on every core at once, has crashed
const ROLE := {"albedo": "albedo", "normal": "normal", "roughness": "data"}
func load_all(keys: Array) -> void:
	var want: Array = []
	for key: String in keys:
		var s := spec(key)
		for lk: String in ["lib", "lib2"]:
			if not s.has(lk):
				continue
			for kind: String in ["albedo", "normal", "roughness"]:
				var id := str(s[lk]) + "/" + kind
				if not _imgs.has(id) and not _tex.has(id) and not want.has(id):
					want.append(id)
	if want.is_empty():
		return
	var got: Array = []
	got.resize(want.size())
	var means: Array = []
	means.resize(want.size())
	var job := func(i: int) -> void:
		if KWorkers.cancelled():
			return
		var id: String = want[i]
		var p := _path(id.get_base_dir(), id.get_file())      # (a set may be a path: "../patterns/xanadu/haft-rangi")
		if p == "":
			return
		var im := _read(p, id.get_file())
		if im == null:
			return
		if id.ends_with("albedo"):
			means[i] = _mean(im)
		got[i] = im
	job.call(0)
	if want.size() > 1 and not KWorkers.cancelled():
		var g := WorkerThreadPool.add_group_task(func(i: int) -> void: job.call(i + 1), want.size() - 1, 4, true, "the Sanctum's stones")
		WorkerThreadPool.wait_for_group_task_completion(g)
	for i in want.size():
		_imgs[want[i]] = got[i]
		if means[i] != null:
			_avg[(want[i] as String).get_base_dir()] = means[i]
		if got[i] == null and not str(want[i]).ends_with("normal") and not str(want[i]).ends_with("roughness"):
			missing.append(want[i])


## the ten numerals, the same way: five to a row
func digits() -> Texture2D:
	if _tex.has("digits"):
		return _tex["digits"]
	const KS := preload("res://krator/kscript_plaques.gd")
	var db: Dictionary = KS._ensure_eternian_json().get("signs", {})
	var im := Image.create(320, 128, false, Image.FORMAT_RGBA8)
	im.fill(Color.BLACK)
	var hgt := PackedFloat32Array()
	hgt.resize(320 * 128)
	for j in 10:
		KS._fill_et_polys(im, hgt, (db["n%d" % j] as Dictionary)["polys"], Vector2(j % 5, j / 5) * 64.0 + Vector2(6, 6), 1.3, Color.WHITE, 1.0)
	im.convert(Image.FORMAT_L8)
	im.generate_mipmaps()
	_tex["digits"] = ImageTexture.create_from_image(im)
	return _tex["digits"]


func tex(lib: String, kind: String) -> Texture2D:
	var id := lib + "/" + kind
	if _tex.has(id):
		return _tex[id]
	if not _imgs.has(id):
		var p := _path(lib, kind)
		_imgs[id] = _read(p, kind) if p != "" else null
		if kind == "albedo" and _imgs[id] != null:
			_avg[lib] = _mean(_imgs[id])
	var t: Texture2D = null
	if _imgs[id] != null:
		t = ImageTexture.create_from_image(_imgs[id])
	_tex[id] = t
	_imgs.erase(id)      # (it is on the card now)
	return t


func _read(p: String, kind: String) -> Image:
	var role: String = ROLE[kind]
	var mode := KratorKmat.vram_mode()
	if mode != "none" and KratorCook.enabled() and _cooked(p, role, mode):
		return KratorCook.image_file(p, role)
	# (never met: three hundred of them would hold the first visitor at the door for minutes. The plain pixels now, the cook behind his back)
	var im := Image.load_from_file(p)
	if im == null or im.is_empty():
		return null
	im.convert(Image.FORMAT_L8 if kind == "roughness" else (Image.FORMAT_RGBA8 if im.detect_alpha() != Image.ALPHA_NONE else Image.FORMAT_RGB8))
	im.generate_mipmaps(kind == "normal")
	if mode != "none" and KratorCook.enabled():
		_mx.lock()
		_owed.append([p, role])
		_mx.unlock()
	return im


static func _cooked(p: String, role: String, mode: String) -> bool:      # (where krator/cook.gd's image_file would look for it)
	var h := KratorCook.file_md5(p)
	return h != "" and FileAccess.file_exists("%s/tex/%s.kimg" % [KratorCook.root(), KratorCook.key([h, role, mode, "src"])])


## the maps the cook has not met, for the next visit: one thread, one map at a time and a rest after each, because the compressor takes
## every core while it is at it
func cook_rest() -> void:
	if _owed.is_empty() or _cook != null or OS.get_cmdline_user_args().has("--quit-after-load"):
		return
	_cook = Thread.new()
	_cook.start(func() -> void:
		for j in 150:      # (not while the first rooms' shaders are being made)
			if _cook_stop or KWorkers.cancelled():
				return
			OS.delay_msec(200)
		for q: Array in _owed:
			if _cook_stop or KWorkers.cancelled():
				break
			KratorCook.image_file(q[0], q[1])
			for _r in 6:
				if _cook_stop or KWorkers.cancelled():
					break
				OS.delay_msec(100)
		if not _cook_stop and not KWorkers.cancelled():
			KratorCook.flush(), Thread.PRIORITY_LOW)


func stop_cooking() -> void:
	_cook_stop = true
	if _cook != null:
		_cook.wait_to_finish()
		_cook = null


## an image's mean colour, linear, from the first of its mipmaps that is no more than 32 pixels wide
static func _mean(im: Image) -> Color:
	var m := 0
	while (im.get_width() >> m) > 32 and m < im.get_mipmap_count():
		m += 1
	var s := im
	if m > 0:
		var a := im.get_mipmap_offset(m)
		var b := im.get_mipmap_offset(m + 1) if m < im.get_mipmap_count() else im.get_data_size()
		s = Image.create_from_data(maxi(1, im.get_width() >> m), maxi(1, im.get_height() >> m), false, im.get_format(), im.get_data().slice(a, b))
	else:
		s = im.duplicate()
		s.clear_mipmaps()
	if s.is_compressed():
		s.decompress()
	s.convert(Image.FORMAT_RGBA8)
	var acc := Vector3.ZERO
	var w := 0.0
	for y in s.get_height():
		for x in s.get_width():
			var q := s.get_pixel(x, y)
			var l := q.srgb_to_linear()
			acc += Vector3(l.r, l.g, l.b) * q.a
			w += q.a
	acc /= maxf(w, 0.001)
	return Color(acc.x, acc.y, acc.z)


## a set's mean colour, linear
func avg(lib: String) -> Color:
	if _avg.has(lib):
		return _avg[lib]
	tex(lib, "albedo")      # (which measures it)
	if not _avg.has(lib):
		_avg[lib] = Color(0.4, 0.4, 0.4)
	return _avg[lib]


static func lin(hex: String) -> Vector3:
	var c := Color.html(hex).srgb_to_linear()
	return Vector3(c.r, c.g, c.b)


func mat(key: String) -> Material:
	if who != "":
		if not asked.has(key):
			asked[key] = {}
		asked[key][who] = true
	if _m.has(key):
		return _m[key]
	var s := spec(key)
	if s.is_empty():
		push_error("sn_mats: no material " + key)
		var e := StandardMaterial3D.new()
		e.albedo_color = Color(1, 0, 1)
		_m[key] = e
		return e
	if s.has("mat"):
		(s["mat"] as Material).resource_name = key
		_m[key] = s["mat"]
		return s["mat"]
	var m := ShaderMaterial.new()
	m.resource_name = key
	m.shader = load(S + str(s.get("s", "sn_stone")) + ".gdshader")
	if str(s.get("s", "")) in ["sn_leaf", "sn_grille"]:
		if KFxSwitch.on("sn_edges"):
			m.render_priority = -50      # (before the glass, the water's fall and every shaft of light, which else came and went behind a tree)
		else:
			m.shader = _hard(m.shader)
	var lib: String = s.get("lib", "")
	if lib != "":
		m.set_shader_parameter("alb", tex(lib, "albedo"))
		var r := tex(lib, "roughness")
		if r != null:
			m.set_shader_parameter("rgh", r)
		if not s.has("s"):
			m.set_shader_parameter("nrm", tex(lib, "normal"))
			var a := avg(lib)
			m.set_shader_parameter("mean_l", (a.r + a.g + a.b) / 3.0)
			m.set_shader_parameter("mean_c", Vector3(a.r, a.g, a.b))
		elif str(s["s"]) == "sn_floor":
			var a := avg(lib)
			m.set_shader_parameter("mean_c", Vector3(a.r, a.g, a.b))
	if str(s.get("s", "")) == "sn_page":
		m.set_shader_parameter("signs", signs())
		m.set_shader_parameter("digits", digits())
	if s.has("lib2"):
		m.set_shader_parameter("alb2", tex(s["lib2"], "albedo"))
		m.set_shader_parameter("rgh2", tex(s["lib2"], "roughness"))
	for k: String in s:
		if k in ["lib", "lib2", "s", "lit", "cast", "gi", "emit", "e", "gain", "both"]:
			continue
		m.set_shader_parameter(k, lin(s[k]) * float(s.get("gain", 1.0)) if k in ["tint", "tint2"] else s[k])       # (gain: a cloth paler than its scan)
	if s.get("both", false):
		m.shader = _open(m.shader)
	_m[key] = m
	return m


## the same shader with its edges cut hard (--fx-off=sn_edges)
var _cut := {}
func _hard(sh: Shader) -> Shader:
	if not _cut.has(sh.resource_path):
		var o := Shader.new()
		o.code = sh.code.replace("#define SMOOTH 1", "#define SMOOTH 0")
		_cut[sh.resource_path] = o
	return _cut[sh.resource_path]


## a figure cast in one skin has openings (a neck under its crown, a sleeve, a hood seen from below), and a skin with one side is not there
## from behind: one saw the sky through the shoulder of the giant in the atrium. The same stuff, drawn on both sides: `both(key)`, or "both" in a spec
var _two := {}
func both(key: String) -> Material:
	if not _two.has(key):
		var m := mat(key) as ShaderMaterial
		if m == null or m.shader == null:
			return mat(key)
		var q := m.duplicate() as ShaderMaterial
		q.shader = _open(m.shader)
		for u: Dictionary in m.shader.get_shader_uniform_list():
			q.set_shader_parameter(u["name"], m.get_shader_parameter(u["name"]))
		_two[key] = q
	return _two[key]


var _opened := {}
func _open(sh: Shader) -> Shader:
	if not sh.code.contains("cull_back"):
		return sh
	var p := sh.resource_path
	if not _opened.has(p):
		var o := Shader.new()
		o.code = sh.code.replace("cull_back", "cull_disabled").replace("#include \"sn_", "#include \"" + S + "sn_")      # (a shader without a file has no folder to look in)
		_opened[p] = o
	return _opened[p]


static func _greyed(c: Color, sat: float) -> Color:
	var l := c.r * 0.2126 + c.g * 0.7152 + c.b * 0.0722
	return Color(lerpf(l, c.r, sat), lerpf(l, c.g, sat), lerpf(l, c.b, sat))


## what a voxel takes for this surface: a plain material of its mean colour, and its glow (e: the glow's strength in the bake)
func gi(key: String) -> StandardMaterial3D:
	if _gi.has(key):
		return _gi[key]
	var s := spec(key)
	var m := StandardMaterial3D.new()
	var c := Color(0.5, 0.5, 0.5)
	if s.has("gi"):
		c = s["gi"]
	elif s.has("lib"):
		# (as its shader makes it: the wood's scan is a red one drawn to grey, and baked by its own colour it turned a white court orange)
		c = avg(s["lib"])
		var sat := float(s.get("sat", 1.0))
		if str(s.get("s", "")) != "sn_floor":
			c = _greyed(c, sat)
		var t: Vector3 = lin(s.get("tint", "ffffff")) * float(s.get("gain", 1.0))
		c = Color(minf(c.r * t.x, 0.9), minf(c.g * t.y, 0.9), minf(c.b * t.z, 0.9))
		if str(s.get("s", "")) == "sn_floor":
			c = _greyed(c, sat)
		if float(s.get("metal", 0.0)) > 0.5:
			c = c * 0.6
	c.a = 1.0
	m.albedo_color = c.linear_to_srgb()
	var em := Color.BLACK
	var e := 0.0
	if s.has("emit"):
		em = s["emit"]
		e = float(s.get("e", 1.0))
	elif s.has("glow"):
		var g: Vector3 = s["glow"]
		em = Color(g.x, g.y, g.z)
		e = float(s.get("energy", 1.0)) * 0.6
	if e > 0.0:
		m.emission_enabled = true
		m.emission = em.linear_to_srgb()
		m.emission_energy_multiplier = e
	_gi[key] = m
	return m
