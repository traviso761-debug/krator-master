extends RefCounted
## THE CITADEL'S PLANTS (2026-12-24). What grows here was brought here: the Sultans' gardeners have been to Oidong, to the Opal Valley, down the Rift and
## round the Ring Sea. Four ways to grow a thing, all drawn as MultiMeshes in tiles, with ranges, in the layer of the zone that holds them:
##   lp     a tree or a shrub of the plant library (godot/krator/lplant: xa. Xanadu's, oi. Oidong's, rs. the Ring Sea's, fb. the Firebliss')
##   ov rf  the Opal Valley's and the Rift's own (their stations' builders, in place)
##   card   flowers, leaves and pads on cards (core/materials/library card.*), in clumps drawn here (shaders/cd_leaf.gdshader)
##   hedge  clipped green: a dark body in a coat of leaves
## A zone's builder says z.grow().put("cherry", at, yaw, size), .bed([...], poly, ...), .row(...), .hedge(...), .pot(...); the zone draws them when it is done.
const Lib := preload("res://krator/lplant/lplant_lib.gd")
const LEAF := preload("res://citadel/shaders/cd_leaf.gdshader")
const TILE := 24.0
var tile := TILE

## lp: [preset, how many kinds, least and greatest size, far, how far the last goes]
const TREES := {
	"wisteria": ["xa.wisteria", 2, 0.42, 0.58], "parrotia": ["xa.parrotia", 2, 0.50, 0.75, 1.0, 0.56], "flame": ["xa.flamecypress", 2, 0.42, 0.62], "lantern": ["xa.lanterntree", 2, 0.40, 0.60],
	"willow": ["made:6.0:willow:whip.w", 2, 0.92, 1.06], "willow.g": ["made:8.0:willow", 2, 0.94, 1.05], "prismgum": ["xa.prismgum", 2, 0.42, 0.60], "amethyst": ["xa.amethystgiant", 1, 0.32, 0.46], "pompom": ["xa.pompomspire", 2, 0.42, 0.62],
	"agate": ["xa.agatetree", 2, 0.42, 0.62], "topiary": ["xa.topiary", 2, 0.36, 0.52], "haze": ["xa.hazeblossom", 2, 0.45, 0.65, 1.0, 0.66], "redwood": ["xa.dawnredwood", 1, 0.50, 0.75, 1.0, 0.50],
	"braid": ["xa.braidcloud", 2, 0.42, 0.60], "cacao": ["xa.cacao", 2, 0.60, 0.85], "arbutus": ["xa.arbutus", 2, 0.45, 0.65], "swirl": ["xa.swirlpine", 1, 0.45, 0.62],
	"cherry": ["oi.cherry", 2, 0.55, 0.80, 1.0, 0.60], "maple": ["oi.maple", 2, 0.50, 0.72, 1.0, 0.54], "jade": ["oi.jade_bamboo", 2, 0.45, 0.62], "bell": ["oi.bellpod", 2, 0.45, 0.65],
	"chalice": ["oi.chalice", 2, 0.45, 0.65], "stupa": ["oi.stupa", 1, 0.45, 0.60], "bodhi": ["oi.bodhi", 1, 0.45, 0.60], "shangri": ["oi.shangri_cherry", 2, 0.45, 0.65, 1.0, 0.62],
	"mossball": ["oi.mossball", 2, 0.45, 0.65], "lattice": ["oi.lattice", 1, 0.45, 0.60], "cloud": ["oi.cloudpad", 2, 0.45, 0.62],
	"veil": ["rs.th_pink_veil_tree", 2, 0.45, 0.65], "candelabra": ["rs.hj_candelabra_cecropia", 1, 0.45, 0.62], "bliss": ["fb.blisspine", 1, 0.40, 0.55],
	"cedar": ["oi.cedar", 2, 0.42, 0.66, 1.0, 0.56], "cedar.s": ["oi.temple_cedar", 2, 0.40, 0.75, 1.0, 0.56], "pagfir": ["oi.pagodafir", 2, 0.45, 0.70, 1.0, 0.56], "larch": ["oi.rift_larch", 2, 0.55, 0.85, 1.0, 0.70],
	# (drawn here, spray by spray: `_cypress`. The number: how tall. One key for a grown tree, one for an old one, one for a young one, so that the sprays keep their size)
	"cypress": ["made:9.6", 3, 0.94, 1.06], "cypress.t": ["made:14.0", 2, 0.98, 1.02], "cypress.s": ["made:4.4", 2, 0.98, 1.02],
	"cypress.lib": ["dd.bluffcypress", 2, 0.60, 0.70, 0.40, 0.46],      # (the library's. The fifth: how slim it is kept; the sixth: how much of its light it gives back)
	"spire": ["hl.nwl_blue_spire_cypress", 2, 0.34, 0.40, 0.8],
	"bamb": ["hl.nwl_sky_bamboo_clump", 3, 0.40, 0.55, 1.0, 0.60],
	"ginkgo": ["hl.nwl_golden_fastigiate_ginkgo", 3, 0.42, 0.48, 1.0, 0.70], "birch": ["na.silver_birch", 3, 0.44, 0.55, 1.0, 0.62],
	"bush": ["bush", 3, 0.8, 1.2],
}
const DIM := 0.74                 # (a library tree without a sixth number: its leaves give back this much. With all of it a pink or yellow crown with the sun behind it burns out to white)
const OPAL := {"opalbark": "opalbark_hero", "nacre": "nacrepagoda", "sinter": "sintercandelabra", "cryo": "cryospire", "prism": "prismkrummholz", "prismfern": "ov_prismfern", "nacrelily": "ov_nacrelily", "hyalite": "ov_hyalitecushion"}
const RIFT := {"lacecap": "lacecap_pagoda", "frill": "abyssal_frill_column", "maw": "maw_trumpet_colony", "chimney": "reef_chimney_coral", "hood": "mantle_hood_palm", "comb": "glass_comb_frill", "beard": "cloud_beard_lantern", "horst": "horst_table_pine", "thornwhip": "rf_thornwhip_aroid", "crown": "rf_crown_barrel", "mistfern": "rf_cloud_mist_fern", "bladepear": "rf_blade_pear"}

## card: [set, grid, form, height, width, n, {cells, tint, tint2, up, sway, back, sat}]. Forms: tuft (cards across one another), leaf (leaves out of a crown,
## bending over), pad (flat on the water), bloom (a flower that lies on the water, petals up), mat (low, on the ground), hang (down from an edge)
const CARDS := {
	"whip": ["art:lf_willow", Vector2(4, 1), "hang", 3.2, 0.42, 1, {"tint": Vector3(0.60, 0.76, 0.62), "tint2": Vector3(0.88, 0.96, 0.82), "back": 0.42, "up": 0.0, "sway": 0.13, "cut": 0.55}],      # (a willow's: `_willow`, tools/make_willow.py)
	"whip.w": ["art:lf_willow", Vector2(4, 1), "hang", 3.2, 0.42, 1, {"tint": Vector3(1.50, 1.68, 1.70), "tint2": Vector3(1.90, 2.04, 2.08), "sat": 0.20, "back": 0.36, "up": 0.0, "sway": 0.13, "cut": 0.55}],      # (the same tree in silver: the Night Garden's, and the household's white bed)
	"cyps": ["card.juniper", 3, "tuft", 0.46, 0.46, 1, {"cells": [1, 3, 5, 7], "tint": Vector3(0.165, 0.235, 0.150), "tint2": Vector3(0.270, 0.350, 0.205), "sat": 0.70, "back": 0.10, "up": 0.0, "sway": 0.012}],      # (a cypress's sprays)
	"flag": ["card.flower.bluebell", 3, "tuft", 0.62, 0.55, 3, {}], "firelily": ["card.firelily", 3, "tuft", 0.78, 0.60, 3, {}], "saffron": ["card.crop.saffron", 3, "tuft", 0.24, 0.26, 3, {}],
	"fireweed": ["card.fireweed", 3, "tuft", 1.05, 0.70, 3, {}], "spike": ["card.flowerspike", 3, "tuft", 0.80, 0.55, 3, {}], "lobelia": ["card.lobelia.lantern", 3, "tuft", 1.30, 0.80, 3, {}],
	"spider": ["card.flower.spiderlily", 3, "tuft", 0.55, 0.60, 3, {"up": 0.4}], "triplet": ["card.triplets", 3, "tuft", 0.95, 1.0, 3, {}], "snow": ["card.snowball", 3, "tuft", 0.60, 0.50, 2, {"tint": Vector3(0.66, 0.66, 0.68), "tint2": Vector3(0.80, 0.79, 0.77)}],
	"fan.r": ["card.fan.rainbow", 3, "tuft", 0.62, 0.66, 3, {"cells": [0, 8, 6]}], "fan.g": ["card.fan.rainbow", 3, "tuft", 0.62, 0.66, 3, {"cells": [1, 5]}], "fan.t": ["card.fan.rainbow", 3, "tuft", 0.66, 0.70, 3, {"cells": [2, 5]}],
	"fan.b": ["card.fan.rainbow", 3, "tuft", 0.62, 0.66, 3, {"cells": [3, 7]}], "fan.o": ["card.fan.rainbow", 3, "tuft", 0.62, 0.66, 3, {"cells": [4, 6]}], "lace": ["card.fan.lace", 3, "tuft", 0.50, 0.56, 3, {}],
	"lupin": ["card.flower.bloom.highland", 3, "tuft", 0.62, 0.52, 3, {"cells": [0, 4]}], "penst": ["card.flower.bloom.highland", 3, "tuft", 0.60, 0.52, 3, {"cells": [1, 3]}], "poppy": ["card.flower.bloom.highland", 3, "tuft", 0.42, 0.50, 3, {"cells": [2, 7]}],
	"daisy": ["card.flower.bloom.highland", 3, "tuft", 0.36, 0.44, 3, {"cells": [5, 6]}], "eve": ["card.flower.bloom.highland", 3, "tuft", 0.40, 0.46, 3, {"cells": [6]}], "salvia": ["card.flower.bloom.highland", 3, "tuft", 0.62, 0.52, 3, {"cells": [4]}], "aster": ["card.flower.bloom.highland", 3, "tuft", 0.40, 0.46, 3, {"cells": [8]}],
	"stipa": ["card.stipa", 3, "tuft", 0.80, 0.95, 3, {}], "stipa.go": ["card.stipa", 3, "tuft", 0.80, 0.95, 3, {"tint": Vector3(1.10, 0.80, 0.36), "tint2": Vector3(1.20, 0.70, 0.24)}], "themeda": ["card.grass.themeda", 1, "tuft", 1.10, 1.10, 3, {"tint": Vector3(0.62, 0.42, 0.26), "tint2": Vector3(0.80, 0.62, 0.36)}], "ember": ["card.streamer", 3, "tuft", 0.55, 0.42, 3, {}],
	"trumpet": ["card.pitcher.trumpet", 3, "tuft", 0.58, 0.50, 3, {}], "coral": ["card.flora.coral", 3, "tuft", 0.42, 0.46, 3, {}], "bulb": ["card.bulbheath", 3, "tuft", 0.46, 0.44, 3, {}],
	"treelily": ["card.treelily", 3, "tuft", 0.85, 0.80, 3, {}], "flax": ["card.crop.flax", 3, "tuft", 0.55, 0.42, 3, {}], "osmanthus": ["card.osmanthus", 3, "tuft", 0.80, 0.80, 4, {}], "berry": ["card.starberry", 3, "tuft", 0.55, 0.62, 3, {}],
	"palmfan": ["card.palm.fan", 3, "leaf", 1.7, 1.3, 9, {}], "paddle": ["card.paddle", 3, "leaf", 1.5, 0.72, 9, {}], "snail": ["card.begonia.escargot", 3, "leaf", 0.55, 0.40, 11, {"back": 0.9}], "fern": ["card.fern", 1, "leaf", 0.95, 0.62, 10, {"sat": 0.66, "tint": Vector3(0.52, 0.50, 0.42), "tint2": Vector3(0.82, 0.70, 0.50), "back": 0.35}],
	"iris": ["card.irisfern", 3, "leaf", 0.62, 0.46, 11, {}], "blood": ["card.frond.frill", 3, "leaf", 0.80, 0.42, 11, {"back": 0.8}], "silver": ["card.rosette.crownsilver", 3, "leaf", 0.55, 0.22, 16, {}], "glassfin": ["card.fin.glass", 3, "leaf", 0.75, 0.55, 8, {"back": 0.9}],
	"petal": ["card.petal.coral", 3, "leaf", 0.42, 0.26, 14, {"back": 0.9}], "crest": ["card.feather.crest", 1, "leaf", 0.85, 0.75, 5, {}], "pleat": ["card.hood.pleat", 3, "leaf", 0.75, 0.62, 8, {}],
	"trumpetflower": ["card.flower.angeltrumpet", 3, "hang", 0.36, 0.36, 1, {}], "bloom": ["card.flower.bloom", Vector2(2, 3), "tuft", 0.22, 0.26, 2, {"up": 0.5}],
	"pad": ["card.lotus", 3, "pad", 0.55, 0.55, 1, {}], "victoria": ["card.lily.victoria", 1, "pad", 1.7, 1.7, 1, {}], "lotus": ["card.lotus.bloom", 3, "bloom", 0.42, 0.42, 1, {}], "rainbowlily": ["card.lily.iridescent", 1, "pad", 0.62, 0.62, 1, {"back": 0.9}],
	# (the vine in the Tea room: a leaf with five fingers, taken grey and given the vine's own green; a few have begun to turn)
	"vine": ["card.lobed", 3, "mat", 0.19, 0.19, 1, {"cells": [1, 3, 5, 7], "sat": 0.0, "tint": Vector3(0.30, 0.56, 0.115), "tint2": Vector3(0.62, 0.86, 0.17), "back": 0.95, "up": 0.0, "sway": 0.006}],
	"vine.y": ["card.lobed", 3, "mat", 0.18, 0.18, 1, {"cells": [1, 3, 5, 7], "sat": 0.30, "tint": Vector3(0.90, 0.80, 0.20), "tint2": Vector3(0.78, 0.58, 0.16), "back": 0.95, "up": 0.0, "sway": 0.006}],
	"creeper": ["card.creeper.beach", 3, "mat", 0.62, 0.62, 5, {}], "night": ["card.sunrosette", 3, "mat", 0.26, 0.26, 5, {}], "jadeplant": ["card.jade", 3, "mat", 0.42, 0.42, 5, {}],
	"curtain": ["card.vine.hanging.2", 1, "hang", 1.8, 1.4, 3, {"tint": Vector3(1.9, 2.3, 1.5), "tint2": Vector3(2.5, 2.7, 1.8)}], "curtain2": ["card.vine.hanging.5", 1, "hang", 1.6, 1.3, 3, {"tint": Vector3(1.9, 2.2, 1.5), "tint2": Vector3(2.5, 2.6, 1.8)}],
	# (the climbers on the arches: a white blossom, dyed)
	"boon.cr": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.641, 0.017, 0.022), "tint2": Vector3(0.952, 0.044, 0.051), "sway": 0.008}], "boon.sf": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.764, 0.219, 0.009), "tint2": Vector3(1.000, 0.338, 0.033), "sway": 0.008}], "boon.go": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.764, 0.464, 0.010), "tint2": Vector3(1.000, 0.694, 0.035), "sway": 0.008}], "boon.gr": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.236, 0.475, 0.036), "tint2": Vector3(0.363, 0.710, 0.073), "sway": 0.008}],
	"boon.tq": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.024, 0.475, 0.412), "tint2": Vector3(0.056, 0.710, 0.619), "sway": 0.008}], "boon.bl": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.024, 0.105, 0.591), "tint2": Vector3(0.056, 0.173, 0.878), "sway": 0.008}], "boon.vi": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.219, 0.059, 0.542), "tint2": Vector3(0.338, 0.106, 0.808), "sway": 0.008}], "boon.wh": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.17, "sat": 0.30, "tint": Vector3(0.94, 1.00, 1.03), "tint2": Vector3(1.08, 1.13, 1.15), "sway": 0.008}],
	# (white and silver: for a garden that is walked by night)
	"edel": ["card.edelweiss", 3, "tuft", 0.36, 0.38, 3, {"tint": Vector3(1.0, 1.07, 1.34)}], "cotton": ["card.cottongrass", 3, "tuft", 0.60, 0.50, 3, {}], "ichu": ["card.ichu", 3, "tuft", 1.10, 1.10, 3, {}],
	"pappus": ["card.pappus.giant", 3, "tuft", 0.74, 0.58, 2, {"cells": [0, 1, 3, 7], "tint": Vector3(0.60, 0.60, 0.62), "tint2": Vector3(0.74, 0.73, 0.70)}], "ghost": ["card.ghostpipe", 1, "tuft", 0.58, 0.42, 3, {}], "fog": ["card.steamcomb", 3, "tuft", 0.78, 0.84, 3, {}],
	"plume": ["card.feather.ostrich", 2, "tuft", 1.25, 0.90, 3, {}], "mooncap": ["card.mooncap", 1, "tuft", 1.70, 1.60, 2, {"sway": 0.01}],
	# (from far off, and not all of it glad to be here)
	"claw": ["card.flower.claw", 3, "tuft", 0.58, 0.52, 3, {}], "hand": ["card.flower.hand", 1, "tuft", 0.60, 0.54, 2, {}], "spiral": ["card.spiral", 3, "mat", 0.50, 0.50, 1, {"sway": 0.0}],
	"aloe": ["card.flower.staraloe", 3, "tuft", 1.05, 0.74, 3, {"cells": [0, 1, 2, 4]}], "cushion": ["card.cushion.anemone", 3, "tuft", 0.34, 0.46, 3, {}], "pasque": ["card.pasque", 3, "tuft", 0.38, 0.38, 3, {}],
	"cornlily": ["card.cornlily", 3, "tuft", 1.00, 0.66, 3, {}], "cornlily.w": ["card.cornlily", 3, "tuft", 1.00, 0.66, 3, {"cells": [0, 2, 4, 7], "petal": 0.40, "sat": 0.12, "tint": Vector3(0.98, 1.02, 1.02), "tint2": Vector3(1.08, 1.12, 1.12)}], "cornlily.d": ["card.cornlily", 3, "tuft", 1.00, 0.66, 3, {"tint": Vector3(0.62, 0.56, 0.54)}], "treelily.d": ["card.treelily", 3, "tuft", 0.85, 0.80, 3, {"tint": Vector3(0.66, 0.60, 0.58)}], "cobra": ["card.pitcher.cobra", 3, "tuft", 0.95, 0.52, 3, {}], "pitcher": ["card.pitcher.lace", 3, "tuft", 0.72, 0.60, 3, {}],
	"photon": ["card.leaf.photonic", 1, "mat", 0.70, 0.70, 3, {}], "bromel": ["card.bromeliad", 1, "mat", 0.75, 0.75, 2, {}], "wine": ["card.wineweed", 3, "tuft", 0.95, 0.80, 3, {}],
	"lobel": ["card.lobelarch", 3, "tuft", 1.05, 0.90, 3, {}], "peyote": ["card.peyote", 1, "mat", 0.44, 0.44, 1, {"sway": 0.0}], "lure": ["card.lure.flower", 3, "hang", 0.44, 0.40, 1, {}],
	"orchid": ["card.orchid.dendrobium", 3, "tuft", 0.56, 0.46, 3, {}], "puya": ["card.puya", 3, "tuft", 1.80, 1.30, 3, {"cells": [6, 7, 8]}], "mistcup": ["card.mistcup", 3, "mat", 0.60, 0.60, 2, {}],
	"seapen": ["card.seapen.feather", 3, "tuft", 0.90, 0.60, 3, {"cells": [0, 1, 2, 7], "tint": Vector3(0.52, 0.53, 0.56), "tint2": Vector3(0.68, 0.67, 0.66)}], "sunthorn": ["card.sunthorn", 3, "tuft", 1.20, 1.00, 4, {}],
	"fern.d": ["card.fern", 1, "leaf", 0.95, 0.62, 10, {"tint": Vector3(0.150, 0.150, 0.110), "tint2": Vector3(0.260, 0.225, 0.150), "sat": 0.62, "back": 0.10}], "ferng.d": ["card.fern.green", 3, "leaf", 0.95, 0.52, 11, {"tint": Vector3(0.10, 0.15, 0.11), "tint2": Vector3(0.17, 0.22, 0.14), "sat": 0.7, "back": 0.10}], "sprig.d": ["card.croptree.glossy", 3, "mat", 0.34, 0.34, 1, {"sway": 0.006, "tint": Vector3(0.22, 0.28, 0.23), "tint2": Vector3(0.34, 0.40, 0.29), "back": 0.10}], "pleat.d": ["card.hood.pleat", 3, "leaf", 0.75, 0.62, 8, {"tint": Vector3(0.20, 0.27, 0.25), "tint2": Vector3(0.30, 0.38, 0.32), "back": 0.10}], "paddle.d": ["card.paddle", 3, "leaf", 1.5, 0.72, 9, {"tint": Vector3(0.24, 0.33, 0.25), "tint2": Vector3(0.36, 0.46, 0.32), "back": 0.12}],      # (what grows where it is dark: a winter garden)
	"ferng": ["card.fern.green", 3, "leaf", 0.95, 0.52, 11, {"tint": Vector3(0.56, 0.66, 0.50), "tint2": Vector3(0.74, 0.82, 0.58)}], "mossh": ["card.moss.hanging", 3, "hang", 1.30, 0.95, 2, {}],
	# (to eat, and to lie on)
	"greens": ["card.crop.greens", 3, "tuft", 0.42, 0.46, 3, {}], "melon": ["card.crop.melon", 3, "tuft", 0.40, 0.66, 2, {}], "grain": ["card.crop.grainhead", 3, "tuft", 1.00, 0.70, 3, {"tint": Vector3(0.74, 0.50, 0.20), "tint2": Vector3(0.96, 0.70, 0.32)}],
	"beans": ["card.crop.bean", 3, "tuft", 1.90, 0.72, 3, {}], "tea": ["card.crop.tea", 3, "tuft", 0.62, 0.62, 4, {}], "dande": ["card.crop.rosette", 3, "tuft", 0.26, 0.30, 2, {}],
	"clover": ["card.crop.clover", 3, "tuft", 0.17, 0.24, 2, {}], "turf": ["card.turf.native", 3, "tuft", 0.20, 0.28, 2, {"tint": Vector3(0.80, 1.05, 0.55), "tint2": Vector3(1.0, 1.15, 0.62)}],
	"tussock": ["card.slotgrass", 3, "tuft", 0.55, 0.60, 3, {"cells": [0, 1, 3, 4]}], "bent": ["card.slotgrass", 3, "tuft", 0.36, 0.40, 3, {"cells": [0, 1, 3, 4], "tint": Vector3(0.66, 0.84, 0.36), "tint2": Vector3(1.02, 0.94, 0.50)}], "mondo": ["card.slotgrass", 3, "tuft", 0.24, 0.34, 3, {"cells": [0, 1, 3, 4], "tint": Vector3(0.10, 0.07, 0.12), "tint2": Vector3(0.20, 0.13, 0.22)}],
	"lash": ["card.ichu", 3, "tuft", 0.95, 0.62, 3, {"tint": Vector3(0.035, 0.030, 0.045), "tint2": Vector3(0.10, 0.07, 0.13)}],
	"quin": ["card.crop.plume", 3, "tuft", 1.30, 0.86, 3, {"tint": Vector3(0.74, 0.52, 0.36), "tint2": Vector3(0.92, 0.66, 0.46), "leafy": Vector4(0.135, 0.200, 0.055, 0.62)}], "quin.cr": ["card.crop.plume", 3, "tuft", 1.30, 0.86, 3, {"leafy": Vector4(0.135, 0.200, 0.055, 0.62), "tint": Vector3(0.82, 0.05, 0.08), "tint2": Vector3(1.05, 0.15, 0.14)}],
	"quin.sf": ["card.crop.plume", 3, "tuft", 1.30, 0.86, 3, {"leafy": Vector4(0.135, 0.200, 0.055, 0.62), "tint": Vector3(1.02, 0.33, 0.04), "tint2": Vector3(1.12, 0.52, 0.10)}], "quin.go": ["card.crop.plume", 3, "tuft", 1.30, 0.86, 3, {"leafy": Vector4(0.135, 0.200, 0.055, 0.62), "tint": Vector3(1.00, 0.68, 0.06), "tint2": Vector3(1.12, 0.88, 0.18)}],
	"quin.vi": ["card.crop.plume", 3, "tuft", 1.30, 0.86, 3, {"leafy": Vector4(0.135, 0.200, 0.055, 0.62), "tint": Vector3(0.48, 0.12, 0.72), "tint2": Vector3(0.72, 0.26, 0.95)}], "rice": ["card.crop.rice", 3, "tuft", 0.95, 0.80, 3, {"cells": [6, 7, 8]}],
	"thule.vi": ["card.crop.thule", 3, "tuft", 0.86, 0.80, 3, {"cells": [0, 1, 2]}], "thule.pk": ["card.crop.thule", 3, "tuft", 0.80, 0.76, 3, {"cells": [3, 4, 5]}], "thule.go": ["card.crop.thule", 3, "tuft", 0.84, 0.76, 3, {"cells": [6, 7, 8]}],
	"amar": ["card.crop.plume", 3, "tuft", 1.30, 0.86, 3, {"leafy": Vector4(0.120, 0.100, 0.050, 0.62), "tint": Vector3(0.24, 0.028, 0.042), "tint2": Vector3(0.40, 0.060, 0.056)}], "quin.st": ["card.crop.plume", 3, "tuft", 1.30, 0.86, 3, {"leafy": Vector4(0.135, 0.200, 0.055, 0.62), "tint": Vector3(0.62, 0.38, 0.10), "tint2": Vector3(0.90, 0.62, 0.20)}],
	"quin.or": ["card.crop.plume", 3, "tuft", 1.30, 0.86, 3, {"leafy": Vector4(0.135, 0.200, 0.055, 0.62), "tint": Vector3(0.62, 0.17, 0.05), "tint2": Vector3(0.86, 0.34, 0.09)}],
	"annatto": ["card.crop.annatto", 3, "tuft", 1.05, 0.96, 3, {}], "cane": ["card.crop.cane", 3, "tuft", 1.90, 0.95, 3, {}], "flaxb": ["card.crop.flax", 3, "tuft", 0.74, 0.66, 3, {}], "indigo": ["card.crop.indigo", 3, "tuft", 0.90, 0.86, 3, {}],
	"woad": ["card.crop.woad", 3, "tuft", 0.76, 0.70, 3, {}], "umbra": ["card.crop.umbrella", 3, "tuft", 1.70, 0.96, 3, {}], "yam": ["card.crop.yam", 3, "tuft", 1.60, 0.72, 3, {}],
	"cabb.vi": ["card.crop.greens", 3, "tuft", 0.42, 0.50, 3, {"cells": [0, 1, 5], "tint": Vector3(0.95, 0.24, 0.95), "tint2": Vector3(1.10, 0.42, 1.12)}], "cabb.bl": ["card.crop.greens", 3, "tuft", 0.42, 0.50, 3, {"cells": [0, 1, 5], "tint": Vector3(0.62, 0.92, 1.60), "tint2": Vector3(0.86, 1.10, 1.80)}],
	# (what hangs in the tunnels: one white raceme, dyed)
	"boon.mg": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.440, 0.022, 0.150), "tint2": Vector3(0.720, 0.060, 0.270), "sway": 0.008}],
	"boon.pk": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.620, 0.190, 0.250), "tint2": Vector3(0.800, 0.340, 0.380), "sway": 0.008}],
	"boon.or": ["card.blossom", 3, "mat", 0.40, 0.40, 2, {"cells": [0, 1, 3, 4], "petal": 0.30, "tint": Vector3(0.720, 0.170, 0.030), "tint2": Vector3(0.860, 0.290, 0.060), "sway": 0.008}],
	"rac.wh": ["card.blossom", 3, "hang", 0.90, 0.46, 2, {"petal": 0.17, "sat": 0.30, "cells": [6, 7, 8], "tint": Vector3(0.94, 1.00, 1.03), "tint2": Vector3(1.08, 1.13, 1.15)}],
	"rac.pk": ["card.blossom", 3, "hang", 0.90, 0.46, 2, {"petal": 0.30, "cells": [6, 7, 8], "tint": Vector3(1.10, 0.42, 0.58), "tint2": Vector3(1.20, 0.60, 0.74)}],
	"rac.mg": ["card.blossom", 3, "hang", 0.90, 0.46, 2, {"petal": 0.30, "cells": [6, 7, 8], "tint": Vector3(0.95, 0.10, 0.48), "tint2": Vector3(1.15, 0.22, 0.62)}],
	"rac.vi": ["card.blossom", 3, "hang", 0.90, 0.46, 2, {"petal": 0.30, "cells": [6, 7, 8], "tint": Vector3(0.42, 0.20, 1.00), "tint2": Vector3(0.66, 0.36, 1.18)}],
	"rac.bl": ["card.blossom", 3, "hang", 0.90, 0.46, 2, {"petal": 0.30, "cells": [6, 7, 8], "tint": Vector3(0.14, 0.30, 1.05), "tint2": Vector3(0.28, 0.48, 1.18)}],
	"rac.go": ["card.blossom", 3, "hang", 0.90, 0.46, 2, {"petal": 0.30, "cells": [6, 7, 8], "tint": Vector3(1.10, 0.72, 0.06), "tint2": Vector3(1.20, 0.88, 0.16)}],
	"rac.or": ["card.blossom", 3, "hang", 0.90, 0.46, 2, {"petal": 0.30, "cells": [6, 7, 8], "tint": Vector3(1.10, 0.34, 0.04), "tint2": Vector3(1.18, 0.48, 0.08)}],
	"rac.cr": ["card.blossom", 3, "hang", 0.90, 0.46, 2, {"petal": 0.30, "cells": [6, 7, 8], "tint": Vector3(0.90, 0.05, 0.06), "tint2": Vector3(1.10, 0.12, 0.12)}],
	# (a flower like a cup, looking up: the carpet flower, dyed)
	"cup.wh": ["card.cupflower", 3, "mat", 0.24, 0.24, 3, {"petal": 0.30, "sway": 0.008, "tint": Vector3(0.90, 1.03, 1.45), "tint2": Vector3(0.97, 1.10, 1.58)}], "cup.mg": ["card.cupflower", 3, "mat", 0.24, 0.24, 3, {"petal": 0.30, "sway": 0.008, "tint": Vector3(0.95, 0.10, 0.45), "tint2": Vector3(1.10, 0.24, 0.62)}],
	"cup.or": ["card.cupflower", 3, "mat", 0.24, 0.24, 3, {"petal": 0.30, "sway": 0.008, "tint": Vector3(1.05, 0.30, 0.03), "tint2": Vector3(1.12, 0.46, 0.07)}],
	"cup.go": ["card.cupflower", 3, "mat", 0.24, 0.24, 3, {"petal": 0.30, "sway": 0.008, "tint": Vector3(1.05, 0.68, 0.04), "tint2": Vector3(1.12, 0.84, 0.12)}],
	"cup.cr": ["card.cupflower", 3, "mat", 0.24, 0.24, 3, {"petal": 0.30, "sway": 0.008, "tint": Vector3(0.84, 0.03, 0.04), "tint2": Vector3(1.00, 0.08, 0.07)}],
	"cup.vi": ["card.cupflower", 3, "mat", 0.24, 0.24, 3, {"petal": 0.30, "sway": 0.008, "tint": Vector3(0.36, 0.13, 0.86), "tint2": Vector3(0.56, 0.26, 1.02)}],
	"cup.bl": ["card.cupflower", 3, "mat", 0.24, 0.24, 3, {"petal": 0.30, "sway": 0.008, "tint": Vector3(0.08, 0.20, 0.90), "tint2": Vector3(0.18, 0.36, 1.05)}],
	"cup.tq": ["card.cupflower", 3, "mat", 0.24, 0.24, 3, {"petal": 0.30, "sway": 0.008, "tint": Vector3(0.05, 0.66, 0.62), "tint2": Vector3(0.12, 0.86, 0.80)}],
	"cup.pk": ["card.cupflower", 3, "mat", 0.24, 0.24, 3, {"petal": 0.30, "sway": 0.008, "tint": Vector3(1.05, 0.42, 0.55), "tint2": Vector3(1.12, 0.60, 0.72)}],
	# (shrubs, for the terraces under the town: forty sprays of leaves on a cushion, dark inside; and the blossom that goes over one, the white one again, dyed)
	"sh.fig": ["card.fig", 3, "mound", 1.25, 1.75, 44, {"spray": 0.50, "tint": Vector3(0.56, 0.78, 0.36), "tint2": Vector3(0.84, 1.02, 0.52), "sway": 0.010}],
	"sh.gloss": ["card.croptree.glossy", 3, "mound", 1.15, 1.65, 72, {"spray": 0.37, "tint": Vector3(0.70, 0.88, 0.60), "tint2": Vector3(1.00, 1.08, 0.80), "sway": 0.010}],
	"sh.sage": ["card.sage", 3, "mound", 0.85, 1.35, 40, {"spray": 0.50, "sway": 0.010}],
	"sh.cloud": ["card.broadleaf.cloud", 3, "mound", 1.45, 1.80, 76, {"spray": 0.36, "tint": Vector3(0.84, 0.92, 0.70), "tint2": Vector3(1.10, 1.10, 0.90), "sway": 0.010}],
	"sh.grape": ["card.seagrape", 3, "mound", 1.20, 1.70, 92, {"spray": 0.27, "sway": 0.010}],
	"bl.cr": ["card.blossom", 3, "mound", 1.30, 1.80, 40, {"petal": 0.30, "among": 0.26, "cells": [0, 1, 3, 4], "skin": true, "spray": 0.40, "sway": 0.010}], "bl.or": ["card.blossom", 3, "mound", 1.30, 1.80, 40, {"petal": 0.30, "among": 0.26, "cells": [0, 1, 3, 4], "skin": true, "spray": 0.40, "sway": 0.010}],
	"bl.go": ["card.blossom", 3, "mound", 1.30, 1.80, 40, {"petal": 0.30, "among": 0.26, "cells": [0, 1, 3, 4], "skin": true, "spray": 0.40, "sway": 0.010}], "bl.bl": ["card.blossom", 3, "mound", 1.30, 1.80, 40, {"petal": 0.30, "among": 0.26, "cells": [0, 1, 3, 4], "skin": true, "spray": 0.40, "sway": 0.010}],
	"bl.vi": ["card.blossom", 3, "mound", 1.30, 1.80, 40, {"petal": 0.30, "among": 0.26, "cells": [0, 1, 3, 4], "skin": true, "spray": 0.40, "sway": 0.010}], "bl.mg": ["card.blossom", 3, "mound", 1.30, 1.80, 40, {"petal": 0.30, "among": 0.26, "cells": [0, 1, 3, 4], "skin": true, "spray": 0.40, "sway": 0.010}],
	"bl.pk": ["card.blossom", 3, "mound", 1.30, 1.80, 40, {"petal": 0.30, "among": 0.26, "cells": [0, 1, 3, 4], "skin": true, "spray": 0.40, "sway": 0.010}],
	"bl.wh": ["card.blossom", 3, "mound", 1.30, 1.80, 40, {"petal": 0.17, "sat": 0.30, "among": 0.26, "cells": [0, 1, 3, 4], "skin": true, "spray": 0.40, "sway": 0.010, "tint": Vector3(0.94, 1.00, 1.03), "tint2": Vector3(1.08, 1.13, 1.15)}],
	"gink": ["card.ginkgo", 3, "mat", 0.17, 0.17, 4, {"sway": 0.0, "back": 0.2, "tint": Vector3(1.70, 0.92, 0.18), "tint2": Vector3(2.35, 1.38, 0.26)}],      # (fallen)
	"sprig": ["card.croptree.glossy", 3, "mat", 0.34, 0.34, 1, {"sway": 0.006}], "sprig.n": ["card.croptree.glossy", 3, "mat", 0.36, 0.36, 1, {"sway": 0.006, "tint": Vector3(0.20, 0.27, 0.27), "tint2": Vector3(0.34, 0.44, 0.42)}], "box": ["card.juniper", 3, "mat", 0.32, 0.32, 1, {"sway": 0.005}],
}

## what the white blossoms are dyed with: the colours flowers have, not a paintbox's
const DYE := {
	"cr": [Vector3(0.50, 0.012, 0.022), Vector3(0.72, 0.030, 0.040)], "or": [Vector3(0.70, 0.150, 0.020), Vector3(0.86, 0.250, 0.045)], "sf": [Vector3(0.74, 0.270, 0.020), Vector3(0.88, 0.400, 0.055)],
	"go": [Vector3(0.78, 0.440, 0.040), Vector3(0.92, 0.610, 0.100)], "gr": [Vector3(0.16, 0.290, 0.050), Vector3(0.26, 0.430, 0.090)], "tq": [Vector3(0.22, 0.360, 0.520), Vector3(0.38, 0.520, 0.680)],
	"bl": [Vector3(0.050, 0.085, 0.42), Vector3(0.100, 0.160, 0.62)], "vi": [Vector3(0.17, 0.060, 0.36), Vector3(0.32, 0.130, 0.56)], "mg": [Vector3(0.46, 0.030, 0.17), Vector3(0.66, 0.090, 0.30)],
	"pk": [Vector3(0.78, 0.360, 0.400), Vector3(0.94, 0.560, 0.580)],
}

static var _species := {}           # key -> {kinds: [[ [mesh, material, casts], ...] a LOD], far: [m...], h, r, s0, s1}
static var _mats := {}
static var _ov := {}
static var _rf := {}

var at := {}                        # key -> [Transform3D...]
var body: Array = []                # trunks to stand in the way: [place, radius, height]
var rng := RandomNumberGenerator.new()


func _init(seed_ := 1816) -> void:
	rng.seed = seed_


# ------------------------------------------------------------------ to plant
## one plant standing at p (in the zone's axes). s: its size over its kind's own
func put(key: String, p: Vector3, yaw := INF, s := 1.0) -> void:
	if key.begins_with("cypress") and key != "cypress.lib" and not KFxSwitch.on("cd_cypress"):
		s *= float(str(TREES[key][0]).get_slice(":", 1)) / 9.6
		key = "cypress.lib"
	var t: Array = TREES.get(key, [])
	var size := s * (rng.randf_range(t[2], t[3]) if t.size() > 3 else rng.randf_range(0.86, 1.16))
	if not at.has(key):
		at[key] = []
	var slim: float = t[4] if t.size() > 4 else 1.0
	(at[key] as Array).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU if yaw == INF else yaw).scaled(Vector3(size * slim, size, size * slim)), p))
	if t.size() > 3 and key != "bush":
		body.append([p, 0.16 + 0.22 * size, 2.6])


## a plant in a narrow strip before a wall: pressed flat against it to a share `flat` of its breadth, and it leans away from it (`off`: the wall's outward side, in the plan)
## by `lean` metres for each metre of its height
func pressed(key: String, p: Vector3, off: Vector2, s := 1.0, flat := 0.24, lean := 0.10) -> void:
	put(key, p, INF, s)
	var l: Array = at[key]
	var t: Transform3D = l[-1]
	var n := Vector3(off.x, 0.0, off.y).normalized()
	var press := Basis(Vector3.RIGHT - n * n.x * (1.0 - flat), Vector3.UP + n * lean, Vector3.BACK - n * n.z * (1.0 - flat))
	l[-1] = Transform3D(press * t.basis, t.origin)


## what climbs along a line on a wall: `green` leaves with blossoms of `key` among them, wide metres broad, thickest in the middle of its way. fr: the wall's frame
## (its z out of the wall), line: in the wall's own x and y
func climb(fr: Transform3D, line: PackedVector2Array, wide: float, key: String, o := {}) -> void:
	var green: String = o.get("green", "sprig")
	var gap: float = o.get("gap", 0.17)
	var deep: float = o.get("deep", 0.16)
	var share: float = o.get("share", 0.55)
	for j in line.size() - 1:
		var a := line[j]
		var d := line[j + 1] - a
		var L := d.length()
		var side := Vector2(-d.y, d.x) / maxf(L, 1e-4)
		for i in ceili(L * wide / (gap * gap)):
			var u := rng.randf()
			var w := rng.randfn(0.0, 0.42)
			var p := a + d * u + side * w * wide
			var out := deep * rng.randf_range(0.25, 1.0) * (1.0 - 0.6 * minf(1.0, absf(w)))
			var n := (Vector3(side.x * w * 0.9, side.y * w * 0.9 + 0.25, 1.0)).normalized()
			var x := Vector3.UP.cross(n).normalized()
			var turn := Basis(x, n, x.cross(n)) * Basis(Vector3.UP, rng.randf() * TAU)
			var nm := key if rng.randf() < share else green
			if not at.has(nm):
				at[nm] = []
			(at[nm] as Array).append(fr * Transform3D(turn.scaled(Vector3.ONE * rng.randf_range(0.7, 1.25) * float(o.get("s", 1.0))), Vector3(p.x, p.y, out)))


## a bed: keys turn about in drifts (o.drift metres across), `gap` metres apart, over a polygon at height y (a number or a Callable(x, z)), but where
## `keep` (Callable(x, z) -> bool) says no
func bed(keys: Array, poly: PackedVector2Array, y: Variant, gap := 0.34, o := {}) -> void:
	var b := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		b = b.expand(q)
	var ns := FastNoiseLite.new()
	ns.seed = rng.randi() % 9999
	ns.frequency = 1.0 / float(o.get("drift", 3.0))
	var keep: Callable = o.get("keep", Callable())
	var nx := ceili(b.size.x / gap)
	var nz := ceili(b.size.y / gap)
	for i in nx:
		for j in nz:
			var p := b.position + Vector2((i + 0.5 + (0.5 if j % 2 == 1 else 0.0) + rng.randf_range(-0.36, 0.36)) * gap, (j + 0.5 + rng.randf_range(-0.36, 0.36)) * gap)
			if not Geometry2D.is_point_in_polygon(p, poly) or keep.is_valid() and bool(keep.call(p.x, p.y)):
				continue
			var u := clampf(ns.get_noise_2d(p.x, p.y) * 0.95 + 0.5, 0.0, 0.999)
			var key: String = keys[int(u * keys.size())]
			put(key, Vector3(p.x, float((y as Callable).call(p.x, p.y)) if y is Callable else float(y), p.y), INF, o.get("s", 1.0))


## from a to b, `gap` metres apart, keys turn about
func row(keys: Array, a: Vector3, b: Vector3, gap: float, s := 1.0, wander := 0.0) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / gap))
	for j in n + 1:
		put(keys[j % keys.size()], a.lerp(b, float(j) / n) + Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * wander, INF, s)


## clipped green over a box from a to b (its foot's middle line), w wide, h high: the coat only; the body is the kit's (`hedge_body`)
func hedge(k: RefCounted, a: Vector3, b: Vector3, w := 0.6, h := 0.8, key := "sprig", solid := true) -> void:
	var d := b - a
	var L := Vector2(d.x, d.z).length()
	var f := Vector3(d.x, 0, d.z) / maxf(L, 1e-4)
	var r := Vector3(-f.z, 0, f.x)
	var xf := Transform3D(Basis(f, Vector3.UP, r), (a + b) * 0.5)
	k.push(xf)
	k.bx("leafdark", -L * 0.5 + 0.05, 0.0, -w * 0.5 + 0.05, L * 0.5 - 0.05, h - 0.05, w * 0.5 - 0.05, 0.0, "b")
	if solid:
		k.sol_box(-L * 0.5, 0.0, -w * 0.5, L * 0.5, h, w * 0.5)
	k.pop()
	var step := 0.17
	for side: Array in [[Vector3.UP, L, w, 0], [r, L, h, 1], [-r, L, h, 1], [f, w, h, 2], [-f, w, h, 2]]:
		var n: Vector3 = side[0]
		var m0 := ceili(float(side[1]) / step)
		var m1 := ceili(float(side[2]) / step)
		for i in m0:
			for j in m1:
				var u := (i + rng.randf()) / m0 - 0.5
				var v := (j + rng.randf()) / m1
				var p := xf.origin
				match int(side[3]):
					0:
						p += f * u * L + r * (v - 0.5) * w + Vector3.UP * h
					1:
						p += f * u * L + n * w * 0.5 + Vector3.UP * v * h
					2:
						p += r * u * w + n * L * 0.5 + Vector3.UP * v * h
				var up := (n + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.2, 0.5), rng.randf_range(-0.5, 0.5))).normalized()
				var bs := Basis(Quaternion(Vector3.UP, up)) if up.dot(Vector3.UP) > -0.99 else Basis.IDENTITY
				if not at.has(key):
					at[key] = []
				(at[key] as Array).append(Transform3D((bs * Basis(Vector3.UP, rng.randf() * TAU)).scaled(Vector3.ONE * rng.randf_range(0.8, 1.15)), p - n * 0.03))


# ------------------------------------------------------------------ the kinds
static func _tex(set_: String) -> Texture2D:
	if set_.begins_with("art:"):      # (drawn here: godot/citadel/data/art)
		var own := Image.load_from_file(ProjectSettings.globalize_path("res://citadel/data/art/" + set_.substr(4) + ".webp"))
		if own == null:
			push_error("citadel: no picture " + set_)
			return null
		own.generate_mipmaps()
		return ImageTexture.create_from_image(own)
	var root := ProjectSettings.globalize_path("res://").path_join("../core/materials/library").path_join(set_)
	for f: String in ["albedo.png", "albedo.webp", "albedo.jpg"]:
		var p := root.path_join(f)
		if FileAccess.file_exists(p):
			var im := Image.new()
			if im.load(p) != OK:
				return null
			if maxi(im.get_width(), im.get_height()) > 1024:
				im.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
			im.fix_alpha_edges()
			im.generate_mipmaps()
			return ImageTexture.create_from_image(im)
	return null


static func _card_mat(key: String) -> ShaderMaterial:
	if _mats.has(key):
		return _mats[key]
	var c: Array = CARDS[key]
	var o: Dictionary = c[6]
	var m := ShaderMaterial.new()
	m.shader = LEAF
	var tk := "tex " + str(c[0])
	if not _mats.has(tk):
		_mats[tk] = _tex(str(c[0]))
	m.set_shader_parameter("alb", _mats[tk])
	m.set_shader_parameter("grid", c[1] if c[1] is Vector2 else Vector2(c[1], c[1]))
	var form: String = c[2]
	m.set_shader_parameter("pin", 3.0 if key.get_slice(".", 0) == "whip" else 2.0 if form == "hang" else (1.0 if form in ["tuft", "leaf"] else 0.0))
	m.set_shader_parameter("sway", float(o.get("sway", 0.004 if form in ["pad", "bloom"] else 0.030 * float(c[3]))))
	m.set_shader_parameter("back", float(o.get("back", 0.5)))
	m.set_shader_parameter("up", float(o.get("up", 0.75 if form in ["tuft", "leaf"] else 0.25)))
	m.set_shader_parameter("sat", float(o.get("sat", 1.0)))
	var dye: Array = [o.get("tint", Vector3.ONE * 0.92), o.get("tint2", Vector3.ONE * 1.08)]
	if key.get_slice(".", 0) in ["cup", "boon", "rac", "bl"] and DYE.has(key.get_slice(".", 1)) and KFxSwitch.on("cd_sober"):
		dye = DYE[key.get_slice(".", 1)]
	m.set_shader_parameter("tint", dye[0])
	m.set_shader_parameter("tint2", dye[1])
	for q: String in ["petal", "among", "leafy", "cut"]:
		if o.has(q):
			m.set_shader_parameter(q, o[q])
	var cells: Array = o.get("cells", [])
	if not cells.is_empty():
		m.set_shader_parameter("pick", Vector4(cells[0], cells[1 % cells.size()], cells[2 % cells.size()], cells[3 % cells.size()]))
	_mats[key] = m
	return m


## a clump of cards: UV.x's whole part numbers the card (the shader gives it a cell of the sheet), v runs down
static func _clump(key: String, few := false) -> ArrayMesh:
	var c: Array = CARDS[key]
	var form: String = c[2]
	if form == "mound":
		return _mound(c, hash(key), few)
	var h: float = c[3]
	var w: float = c[4]
	var n: int = c[5]
	if few:
		n = maxi(1, n / 2) if form != "tuft" else 2
	var g := RandomNumberGenerator.new()
	g.seed = hash(key)
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	for j in n:
		var a := TAU * j / n + g.randf_range(-0.3, 0.3)
		var rows: Array = []      # [left, right] from the foot (v 1) to the head (v 0)
		match form:
			"tuft":
				a = PI * j / n + g.randf_range(-0.2, 0.2)
				var r := Vector3(cos(a), 0, sin(a)) * w * 0.5
				var off := Vector3(-r.z, 0, r.x) * g.randf_range(-0.25, 0.25)
				var lean := Vector3(-r.z, 0, r.x).normalized() * h * g.randf_range(-0.16, 0.16)
				for q in 3:
					var t := q / 2.0
					rows.append([off - r + lean * t * t + Vector3.UP * (h * t - 0.02), off + r + lean * t * t + Vector3.UP * (h * t - 0.02)])
			"leaf":
				var out := Vector3(cos(a), 0, sin(a))
				var r := Vector3(-out.z, 0, out.x) * w * 0.5
				var rise := g.randf_range(0.55, 1.15)
				var long := h * g.randf_range(0.8, 1.1)
				for q in 5:
					var t := q / 4.0
					rows.append([out * long * (0.04 + 0.72 * t) + Vector3.UP * long * (sin(rise * 1.25 * minf(t * 1.25, 1.0) + 0.1) * 0.62 * sqrt(t) - 0.24 * t * t * t) - r * (0.55 + 0.45 * sin(PI * t)), out * long * (0.04 + 0.72 * t) + Vector3.UP * long * (sin(rise * 1.25 * minf(t * 1.25, 1.0) + 0.1) * 0.62 * sqrt(t) - 0.24 * t * t * t) + r * (0.55 + 0.45 * sin(PI * t))])
			"pad":
				rows = [[Vector3(-w * 0.5, 0.012, w * 0.5), Vector3(w * 0.5, 0.012, w * 0.5)], [Vector3(-w * 0.5, 0.012, -w * 0.5), Vector3(w * 0.5, 0.012, -w * 0.5)]]
			"bloom":
				rows = [[Vector3(-w * 0.5, 0.05, w * 0.42), Vector3(w * 0.5, 0.05, w * 0.42)], [Vector3(-w * 0.5, 0.05 + h * 0.62, -w * 0.10), Vector3(w * 0.5, 0.05 + h * 0.62, -w * 0.10)]]
			"mat":
				var at_ := Vector3(cos(a), 0, sin(a)) * w * (0.32 if n > 1 else 0.0)
				var b := Basis(Vector3.UP, a * 1.7) * Basis(Vector3.RIGHT, g.randf_range(0.12, 0.5))
				rows = [[at_ + b * Vector3(-w * 0.5, 0.03, h * 0.5), at_ + b * Vector3(w * 0.5, 0.03, h * 0.5)], [at_ + b * Vector3(-w * 0.5, 0.05, -h * 0.5), at_ + b * Vector3(w * 0.5, 0.05, -h * 0.5)]]
			"hang":
				a = PI * j / maxi(n, 1) * 0.5 - 0.4
				var r := Vector3(cos(a), 0, sin(a)) * w * 0.5
				var off := Vector3(-r.z, 0, r.x) * 0.2 * j
				rows = [[off - r - Vector3.UP * h, off + r - Vector3.UP * h], [off - r, off + r]]
		var base := V.size()
		var m := rows.size()
		for q in m:
			for s in 2:
				V.append(rows[q][s])
				U.append(Vector2(j + (0.001 if s == 0 else 0.999), 1.0 - float(q) / (m - 1)))
				var tan_: Vector3 = (rows[mini(q + 1, m - 1)][s] as Vector3) - (rows[maxi(q - 1, 0)][s] as Vector3)
				var nn := ((rows[q][1] as Vector3) - (rows[q][0] as Vector3)).cross(tan_).normalized()
				N.append(nn if nn.y >= 0.0 else -nn)
		for q in m - 1:
			I.append_array(PackedInt32Array([base + q * 2, base + q * 2 + 2, base + q * 2 + 1, base + q * 2 + 1, base + q * 2 + 2, base + q * 2 + 3]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = U
	arr[Mesh.ARRAY_INDEX] = I
	var out_ := ArrayMesh.new()
	out_.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out_


## a shrub: sprays on a cushion, their heads lifted out of it, the light on it as on a ball (every corner's normal points away from its middle), and dark within. "skin": blossoms,
## only on the outside and lying closer to it
static func _mound(c: Array, seed_: int, few: bool) -> ArrayMesh:
	var h: float = c[3]
	var w: float = c[4]
	var o: Dictionary = c[6]
	var skin := bool(o.get("skin", false))
	var n: int = c[5]
	var q: float = float(o.get("spray", 0.45)) * w
	if few:
		n = int(n * 0.45)
		q *= 1.45
	var g := RandomNumberGenerator.new()
	g.seed = seed_
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	var mid := Vector3(0, h * 0.32, 0)
	var r := Vector3(w * 0.5 - q * 0.22, h * 0.62 - q * 0.16, w * 0.5 - q * 0.22)
	var lop := Vector3(g.randf_range(-0.10, 0.10), 0, g.randf_range(-0.10, 0.10)) * w
	for j in n:
		var t := (j + 0.5) / n
		var sy := lerpf(-0.22, 0.99, t)
		var a := j * 2.39996 + g.randf_range(-0.35, 0.35)
		var cs := sqrt(maxf(0.0, 1.0 - sy * sy))
		var out := Vector3(cos(a) * cs, sy, sin(a) * cs)
		var at_: float = (0.98 + g.randf_range(-0.10, 0.08)) if skin else float([0.96, 0.80, 0.56, 0.92][j % 4]) + g.randf_range(-0.07, 0.07)
		var knob := 1.0 + 0.16 * sin(a * 3.0 + seed_ % 7) * cs
		var p := mid + out * r * at_ * knob + lop * maxf(0.0, sy)
		var t1 := (Vector3.UP - out * out.y)
		t1 = t1.normalized() if t1.length() > 0.05 else Vector3(cos(a), 0, sin(a))
		var t2 := out.cross(t1)
		var f := g.randf_range(-1.25, 1.25)
		var head := (out * (0.30 if skin else 0.62) + (t1 * cos(f) + t2 * sin(f)) * 0.86).normalized()
		var side := head.cross(out).normalized() * q * 0.5 * g.randf_range(0.85, 1.12)
		var base := V.size()
		for s in 4:      # (left foot, right foot, left head, right head)
			var v: Vector3 = p + side * (-1.0 if s % 2 == 0 else 1.0) + head * q * (-0.42 if s < 2 else 0.58)
			v.y = maxf(v.y, -0.10)
			V.append(v)
			N.append(((v - mid) / r + Vector3(0, 0.34, 0)).normalized())
			U.append(Vector2(j + (0.001 if s % 2 == 0 else 0.999), 1.0 if s < 2 else 0.0))
			var deep := clampf(((v - mid) / r).length(), 0.0, 1.0)
			var lit := (0.80 if skin else 0.30) + (0.20 if skin else 0.72) * deep * deep
			C.append(Color(lit * lerpf(0.52, 1.0, clampf(v.y / (h * 0.55), 0.0, 1.0)), 1, 1))
		I.append_array(PackedInt32Array([base, base + 2, base + 1, base + 1, base + 2, base + 3]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = U
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## THE CYPRESS OF THE OLD GARDENS: a flame. A dark body, fluted, and standing up against it its sprays, some hundreds of them, so that the outline is torn and the light runs down
## it in strands. H: how tall. -> [near, middle, far], each [[mesh, material, casts]...]
static func _cypress(H: float, seed_: int) -> Array:
	var R := 0.30 + 0.034 * H
	var y0 := 0.035 * H
	var g := RandomNumberGenerator.new()
	g.seed = seed_
	var ph := g.randf() * TAU
	var ph2 := g.randf() * TAU
	var tip := Vector3(cos(ph) * 0.012 * H, 0.0, sin(ph) * 0.012 * H)      # (no two lean alike)
	var wide := func(u: float) -> float: return R * pow(maxf(sin(PI * pow(clampf(u, 0.0, 1.0), 0.62)), 0.0), 0.78)
	var lobe := func(a: float, y: float) -> float: return 1.0 + 0.13 * sin(a * 5.0 + y * 0.55 + ph) + 0.07 * sin(a * 9.0 - y * 0.9 + ph2)
	# where on its height a spray stands, so that they lie equally close all over
	var cum: Array = [0.0]
	for i in 64:
		cum.append(float(cum[i]) + float(wide.call((i + 0.5) / 64.0)) + 0.05 * R)
	var lods: Array = []
	for li in 3:
		var n := int([1050, 330, 120][li] * pow(H / 9.6, 1.45))
		var size: float = [0.44, 0.80, 1.32][li] * pow(H / 9.6, 0.25)
		var V := PackedVector3Array()
		var N := PackedVector3Array()
		var U := PackedVector2Array()
		var I := PackedInt32Array()
		g.seed = seed_ + 100
		for j in n:
			var c := (j + g.randf()) / n * float(cum[64])
			var i := 0
			while i < 63 and float(cum[i + 1]) < c:
				i += 1
			var u := (i + clampf((c - float(cum[i])) / (float(cum[i + 1]) - float(cum[i])), 0.0, 1.0)) / 64.0
			var y := lerpf(y0, H, u)
			var a := j * 2.399963 + g.randf_range(-0.2, 0.2)
			var o := Vector3(cos(a), 0, sin(a))
			var r: float = wide.call(u) * lobe.call(a, y)
			var lean := lerpf(0.05, 0.42, g.randf()) * (1.0 - 0.75 * smoothstep(0.86, 1.0, u))
			var d := (Vector3.UP * cos(lean) + o * sin(lean)).normalized()
			var t := Vector3(-o.z, 0, o.x)
			var turn := g.randf_range(-0.95, 0.95)
			var b := (t * cos(turn) + d.cross(t) * sin(turn)).normalized()
			var s := size * g.randf_range(0.78, 1.18)
			var p := o * maxf(r - 0.16 * s, 0.0) + Vector3.UP * (y - 0.55 * s) + tip * u * u
			var nn := (o * 0.92 + Vector3.UP * 0.22 + b * g.randf_range(-0.25, 0.25)).normalized()
			var base := V.size()
			for e: Array in [[-0.5, 0.0], [0.5, 0.0], [0.5, 1.0], [-0.5, 1.0]]:
				V.append(p + b * s * float(e[0]) + d * s * float(e[1]))
				N.append((nn + b * float(e[0]) * 0.5).normalized())
				U.append(Vector2(j + (0.001 if float(e[0]) < 0.0 else 0.999), 1.0 - float(e[1])))
			I.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2]))
		# the body: what one would see between them is dark
		var bV := PackedVector3Array()
		var bN := PackedVector3Array()
		var bI := PackedInt32Array()
		var m := 14
		var rows := [18, 12, 8][li] as int
		for q in rows + 1:
			var u := pow(float(q) / rows, 1.25)
			var y := lerpf(y0 + 0.02 * H, H * 0.985, u)
			for q2 in m:
				var a := TAU * q2 / m
				var o := Vector3(cos(a), 0, sin(a))
				bV.append(o * (0.80 * float(wide.call(u)) * float(lobe.call(a, y)) + 0.01) + Vector3.UP * y + tip * u * u)
				bN.append((o + Vector3.UP * 0.2).normalized())
		for q in rows:
			for q2 in m:
				var a0 := q * m + q2
				var a1 := q * m + (q2 + 1) % m
				bI.append_array(PackedInt32Array([a0, a1, a0 + m, a1, a1 + m, a0 + m]))
		# and what it stands on
		var tV := PackedVector3Array()
		var tN := PackedVector3Array()
		var tU := PackedVector2Array()
		var tI := PackedInt32Array()
		var rt := 0.035 + 0.0085 * H
		for q in 3:
			for q2 in 11:
				var a := TAU * q2 / 10.0
				tV.append(Vector3(cos(a), 0, sin(a)) * rt * ([1.55, 1.05, 0.95][q] as float) * (1.0 + 0.10 * sin(a * 3.0 + ph)) + Vector3.UP * ([-0.25, 0.10, y0 + 0.10 * H][q] as float))
				tN.append(Vector3(cos(a), 0, sin(a)))
				tU.append(Vector2(q2 * 0.1, -([-0.25, 0.10, y0 + 0.10 * H][q] as float) * 0.7))
		for q in 2:
			for q2 in 10:
				var a0 := q * 11 + q2
				tI.append_array(PackedInt32Array([a0, a0 + 1, a0 + 11, a0 + 1, a0 + 12, a0 + 11]))
		lods.append([[_mesh_of(V, N, U, I), _card_mat("cyps"), li < 2], [_mesh_of(bV, bN, PackedVector2Array(), bI), _plain_mat("cypress body", Color(0.075, 0.105, 0.070), ""), true], [_mesh_of(tV, tN, tU, tI), _plain_mat("cypress bark", Color(0.62, 0.58, 0.54), "bark.juniper"), li == 0]])
	return lods


## THE WILLOW BY THE WATER: a short trunk, heavy limbs that go up and bend over, boughs from them to both sides, and from the outer half of all that whips of leaves straight down.
## They hang in curtains, with gaps between, so that one sees in to the limbs, and come to within a step of the ground. H: how tall. (The library has only the frost willow, whose
## leaf is a fir's spray. The picture: tools/make_willow.py, four hangings of 3.2 m; a longer whip begins with a piece of the same one.) -> as `_cypress`
static func _willow(H: float, seed_: int, whip := "whip") -> Array:
	var g := RandomNumberGenerator.new()
	g.seed = seed_
	var R := 0.58 * H
	var fork := Vector3(g.randf_range(-0.05, 0.05), 0.23, g.randf_range(-0.05, 0.05)) * H
	var r0 := 0.036 * H
	var ph := g.randf() * TAU
	# [the line, how thick it begins, how thick it ends, from which share of it on it is hung with leaves]
	var lines: Array = []
	var over := func(from: Vector3, a: float, reach: float, top: float, fall: float, n: int) -> PackedVector3Array:      # (up, over and down again)
		var o := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-o.z, 0, o.x) * reach * g.randf_range(-0.16, 0.16)
		var l := PackedVector3Array()
		for i in n + 1:
			var t := float(i) / n
			var up := 1.0 - pow(1.0 - minf(t / 0.62, 1.0), 2.0)
			l.append(from + o * reach * pow(t, 0.92) + side * sin(t * PI) + Vector3.UP * ((top - from.y) * up - fall * pow(maxf(t - 0.62, 0.0) / 0.38, 1.7)))
		return l
	for i in 9:      # (six all round, and three steeper ones between them that make the crown)
		var mid := i > 5
		var a := ph + (TAU * i / 6.0 if not mid else TAU * (i - 6) / 3.0 + 0.5) + g.randf_range(-0.24, 0.24)
		var far := g.randf_range(0.24, 0.42) if mid else g.randf_range(0.60, 0.80)
		var top := H * (1.0 - 0.46 * far * far) * g.randf_range(0.95, 1.02)
		var l: PackedVector3Array = over.call(fork - Vector3.UP * H * g.randf_range(0.02, 0.08), a, R * far, top, H * g.randf_range(0.06, 0.13), 12)
		var thick := r0 * (0.52 if mid else g.randf_range(0.56, 0.72))
		lines.append([l, thick, thick * 0.20, 0.34 if mid else 0.42])
		for q in 6:
			var t := (0.34 if mid else 0.40) + 0.115 * q
			var k := int(t * 12.0)
			var p := l[k].lerp(l[mini(k + 1, 12)], t * 12.0 - k)
			var b := a + (1.0 if q % 2 == 0 else -1.0) * g.randf_range(0.55, 1.25)
			lines.append([over.call(p, b, R * (g.randf_range(0.30, 0.46) if mid else g.randf_range(0.22, 0.38)), p.y + H * g.randf_range(0.01, 0.05), H * g.randf_range(0.05, 0.13), 6), thick * lerpf(0.52, 0.26, t), thick * 0.09, 0.16])
	# every place a whip can hang from, by its length along the wood
	var at: Array = []
	var cum: Array = [0.0]
	for e: Array in lines:
		var l: PackedVector3Array = e[0]
		for i in l.size() - 1:
			if float(i) / (l.size() - 1) >= float(e[3]) - 0.01:
				at.append([l[i], l[i + 1]])
				cum.append(float(cum[-1]) + l[i].distance_to(l[i + 1]))
	var lods: Array = []
	for li in 3:
		g.seed = seed_ + 100
		var V := PackedVector3Array()
		var N := PackedVector3Array()
		var U := PackedVector2Array()
		var C := PackedColorArray()
		var I := PackedInt32Array()
		var n := int([900, 430, 170][li] * pow(H / 8.0, 1.6))
		var i := 0
		for j in n:
			var c := (j + g.randf()) / n * float(cum[-1])
			while i < at.size() - 1 and float(cum[i + 1]) < c:
				i += 1
			var p := (at[i][0] as Vector3).lerp(at[i][1], clampf((c - float(cum[i])) / (float(cum[i + 1]) - float(cum[i])), 0.0, 1.0))
			var a := atan2(p.z, p.x)
			var out_ := Vector2(p.x, p.z).length()
			var thick := 0.5 + 0.5 * sin(a * 5.0 + ph) * sin(a * 2.0 + ph * 1.7)      # (where a curtain is, and where a gap)
			var luck := g.randf()
			var yaw := g.randf_range(-1.15, 1.15)
			var L := (p.y - H * (0.045 + 0.10 * (1.0 - thick) + 0.05 * g.randf())) * lerpf(0.55, 1.0, smoothstep(0.0, 0.7, g.randf())) * (0.62 if out_ < 0.35 * R else 1.0)
			var crest := j % 4 == 0      # (one in four springs up first and makes the round of the crown)
			if crest:
				L = minf(L, g.randf_range(0.9, 1.7))
			elif luck > 0.58 + 0.62 * thick:
				continue
			if L < 0.5:
				continue
			L = minf(L, 5.1)
			var o := Vector3(cos(a), 0, sin(a))
			var b: Vector3 = (Vector3(-o.z, 0, o.x) * cos(yaw) + o * sin(yaw)).normalized() * ([0.36, 0.58, 1.05][li] as float) * g.randf_range(0.40, 0.58)
			var wave := g.randf() * TAU
			var rise := g.randf_range(0.30, 0.62) if crest else 0.16
			var throw_ := g.randf_range(0.34, 0.60) if crest else 0.24
			var nn: Vector3 = (o * 0.90 + Vector3.UP * 0.34 + b.normalized() * g.randf_range(-0.3, 0.3)).normalized()
			var shade := lerpf(0.52, 1.0, smoothstep(0.25, 0.95, out_ / R)) * g.randf_range(0.90, 1.06)
			# in two pieces, if it is longer than the picture; a short one is the lower end of it
			var first := maxf(L - 3.2, 0.0)
			var pieces: Array = [[0.0, L, 1.0 - minf(L / 3.2, 1.0), 1.0]] if first < 0.05 else [[0.0, first, 0.03, 0.03 + first / 3.2], [first, L, 0.0, 1.0]]
			for q: Array in pieces:
				var long: float = q[1] - q[0]
				var bow: bool = float(q[0]) == 0.0 and li < 2      # (where it bends over it needs more corners)
				var m := maxi(1, ceili(long / ([0.62, 1.3, 2.6][li] as float))) + ([3, 2, 0][li] as int if bow else 0)
				for s in m + 1:
					var d: float = q[0] + long * (pow(float(s) / m, 1.7) if bow else float(s) / m)
					var bend := 1.0 - exp(-d / (0.46 if crest else 0.34))
					var w := p + o * (throw_ * bend + 0.035 * d) + Vector3.DOWN * (d - (rise + (0.30 if crest else 0.0)) * bend) + b * 0.22 * sin(wave + d * 1.9)
					for e in 2:
						V.append(w + b * (e * 2.0 - 1.0))
						N.append((nn + b.normalized() * (0.62 * (e * 2.0 - 1.0) + 0.25 * sin(wave + d * 2.6))).normalized())      # (a bundle, not a ribbon)
						U.append(Vector2(j + (0.012 if e == 0 else 0.988), lerpf(q[2], q[3], (d - float(q[0])) / long)))
						C.append(Color(shade * lerpf(0.72, 1.0, minf(d / 1.2, 1.0)), d / maxf(L, 2.4), 1.0))
					if s > 0:
						var k := V.size() - 4
						I.append_array(PackedInt32Array([k, k + 1, k + 2, k + 1, k + 3, k + 2]))
		# the wood
		var bV := PackedVector3Array()
		var bN := PackedVector3Array()
		var bU := PackedVector2Array()
		var bI := PackedInt32Array()
		var foot := PackedVector3Array([Vector3(0, -0.30, 0), Vector3(0, 0.05, 0), fork * 0.42 + Vector3(0.02, 0, 0.01) * H, fork * 0.80 + Vector3(0.008, 0, 0.004) * H, fork, fork + Vector3.UP * 0.045 * H])
		for e: Array in [[foot, r0 * 1.75, r0 * 0.98, 0.0]] + lines:
			if li > 0 and float(e[3]) == 0.16:
				continue
			var l: PackedVector3Array = e[0]
			var sides: int = ([12, 8, 5] if float(e[3]) == 0.0 else [7, 5, 3])[li]
			var lay := 1.0 if li < 2 else 2.0
			var base := bV.size()
			var gone := 0.0
			var rows := 0
			var x := Vector3.ZERO
			for s in l.size():
				if s > 0:
					gone += l[s].distance_to(l[s - 1])
				if li == 2 and s % 2 == 1 and s < l.size() - 1:
					continue
				var t := float(s) / (l.size() - 1)
				var dir := (l[mini(s + 1, l.size() - 1)] - l[maxi(s - 1, 0)]).normalized()
				x = (x if x != Vector3.ZERO else (Vector3.RIGHT if absf(dir.x) < 0.8 else Vector3.BACK))
				x = (x - dir * x.dot(dir)).normalized()
				var z := x.cross(dir)
				var r: float = lerpf(e[1], e[2], pow(t, 0.7)) * lay if float(e[3]) > 0.0 else r0 * ([1.75, 1.36, 1.02, 1.0, 0.92, 0.20][s] as float)
				for w in sides + 1:
					var a := TAU * w / sides
					var d := x * cos(a) + z * sin(a)
					bV.append(l[s] + d * r * (1.0 + (0.10 * sin(a * 3.0 + ph) if float(e[3]) == 0.0 else 0.0)))
					bN.append(d)
					bU.append(Vector2(float(w) / sides * maxf(1.0, roundf(TAU * float(e[1]) / 0.7)), -gone / 0.9))
				rows += 1
			for s in rows - 1:
				for w in sides:
					var k := base + s * (sides + 1) + w
					bI.append_array(PackedInt32Array([k, k + 1, k + sides + 1, k + 1, k + sides + 2, k + sides + 1]))
		lods.append([[_mesh_of(V, N, U, I, C), _card_mat(whip), li < 2], [_mesh_of(bV, bN, bU, bI), _plain_mat("willow bark", Color(0.80, 0.74, 0.64), "bark.bark_willow_02") if whip == "whip" else _plain_mat("silver bark", Color(1.10, 1.10, 1.08), "bark.bark_willow_02"), li < 2]])
	return lods


static func _mesh_of(V: PackedVector3Array, N: PackedVector3Array, U: PackedVector2Array, I: PackedInt32Array, C := PackedColorArray()) -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	if not C.is_empty():
		arr[Mesh.ARRAY_COLOR] = C
	if not U.is_empty():
		arr[Mesh.ARRAY_TEX_UV] = U
	arr[Mesh.ARRAY_INDEX] = I
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


static func _plain_mat(nm: String, col: Color, set_: String) -> StandardMaterial3D:
	if _mats.has(nm):
		return _mats[nm]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 1.0
	m.metallic_specular = 0.15
	if set_ != "":
		m.albedo_texture = _tex(set_)
	_mats[nm] = m
	return m


static func _station(which: String, name_: String) -> Array:
	var st: Dictionary = _ov if which == "ov" else _rf
	if st.is_empty():
		var S: GDScript = load("res://opalvalley/ov_opal_flora.gd" if which == "ov" else "res://rift/rf_alien_flora.gd")
		var protos := {}
		var by := {}
		S.call("build_prototypes", protos, by)
		S.call("dress_materials", protos, ProjectSettings.globalize_path("res://").path_join("..").simplify_path(), {}, 0.35)
		st["protos"] = protos
		st["by"] = by
	var by_: Dictionary = (st["by"] as Dictionary).get(name_, {})
	var protos_: Dictionary = st["protos"]
	var out: Array = []
	for level: Array in ([["hero", "ug"], ["mid"]] as Array):
		for l: String in level:
			var keys: Array = by_.get(l, [])
			if keys.is_empty():
				continue
			var kinds: Array = []
			for pk: String in keys.slice(0, 2):
				kinds.append(protos_[pk])
			out.append(kinds)
			break
	return out


## the trees' own material, a copy that takes lamps as lamps (shaders/realistic_tree.gdshader, KRATOR 11)
static func _by_lamplight(m: Variant) -> Variant:
	if not m is ShaderMaterial:
		return m
	var own := (m as ShaderMaterial).duplicate() as ShaderMaterial
	own.set_shader_parameter("lamp_light", true)
	own.set_shader_parameter("leaf_edge_on", 0.17)      # (KRATOR 14: nor is a card seen that shows its edge)
	return own


static func species(key: String) -> Dictionary:
	if _species.has(key):
		return _species[key]
	var d := {"kinds": [], "far": [], "h": 1.0}
	if TREES.has(key) and str(TREES[key][0]).begins_with("made:"):
		var H := float(str(TREES[key][0]).get_slice(":", 1))
		for j in int(TREES[key][1]):
			(d["kinds"] as Array).append(_willow(H, 71 + j * 13, str(TREES[key][0]).get_slice(":", 3) if str(TREES[key][0]).get_slice_count(":") > 3 else "whip") if str(TREES[key][0]).contains(":willow") else _cypress(H, 71 + j * 13))
		d["h"] = H
		d["far"] = [24.0, 80.0, 460.0]
	elif TREES.has(key):
		var t: Array = TREES[key]
		var lib: Array = Lib.variants(t[0], 1816, t[1], 3)
		for v: Dictionary in lib:
			var lods: Array = []
			var leafy: Variant = _by_lamplight(v["material"])
			if leafy is ShaderMaterial and KFxSwitch.on("cd_sober"):
				var dim: float = t[5] if t.size() > 5 else DIM
				var was: Variant = (leafy as ShaderMaterial).get_shader_parameter("leaf_tint")
				var lin := Vector3.ONE
				if was is Vector3:
					lin = was
				elif was is Color:
					var c := (was as Color).srgb_to_linear()
					lin = Vector3(c.r, c.g, c.b)
				(leafy as ShaderMaterial).set_shader_parameter("leaf_tint", lin * Vector3(dim, dim, dim * 0.9) * (t[6] as Vector3 if t.size() > 6 else Vector3.ONE))      # (the seventh: another leaf on the same tree)
				(leafy as ShaderMaterial).set_shader_parameter("scattering_exposure", 0.8)
				var gloss: Variant = (leafy as ShaderMaterial).get_shader_parameter("leaf_specular")      # (the library's leaves are glossy to the last degree: against the sun a crown was frosted)
				(leafy as ShaderMaterial).set_shader_parameter("leaf_specular", minf(float(gloss) if gloss != null else 1.0, 0.18))
			for li in (v["meshes"] as Array).size():
				var parts: Array = [[v["meshes"][li], leafy, li == 0]]
				var fr: Array = v.get("fruit_meshes", [])
				if li < 2 and li < fr.size() and (fr[li] as ArrayMesh).get_surface_count() > 0:
					parts.append([fr[li], v["fruit_material"] if li == 0 else v["fruit_mid_material"], li == 0])
				lods.append(parts)
			(d["kinds"] as Array).append(lods)
			d["h"] = maxf(d["h"], float(v["height"]))
		d["far"] = [26.0, 70.0, 420.0]
	elif CARDS.has(key):
		var m := _card_mat(key)
		(d["kinds"] as Array).append([[[_clump(key), m, float(CARDS[key][3]) > 0.7]], [[_clump(key, true), m, false]]])
		d["far"] = [22.0, 170.0] if str(CARDS[key][2]) == "mound" else [16.0, 90.0]
		d["h"] = CARDS[key][3]
	else:
		var ov := OPAL.has(key)
		var lv := _station("ov" if ov else "rf", str((OPAL if ov else RIFT)[key]))
		for v in (lv[0] as Array).size() if not lv.is_empty() else 0:
			var lods: Array = []
			for l: Array in lv:
				var pr: Dictionary = l[v % l.size()]
				var parts: Array = []
				for p: Variant in pr["parts"]:
					var mesh: Mesh = p["mesh"] if p is Dictionary else p[0]
					var mat: Variant = (p.get("mat_res", p.get("material")) if p is Dictionary else p[1])
					parts.append([mesh, mat if mat is Material else null, lods.is_empty()])
				lods.append(parts)
			(d["kinds"] as Array).append(lods)
		d["far"] = [40.0, 260.0] if lv.size() > 1 else [70.0]
		d["h"] = 6.0
	_species[key] = d
	return d


# ------------------------------------------------------------------ a tree a quarter of a mile off
## what is left of it there: a dark lump of some fifty triangles, as tall and as broad as it was. Only for whoever asks (`build`'s `off`): the hill outside the walls
const HUE := {"ginkgo": Vector3(0.40, 0.23, 0.04), "larch": Vector3(0.26, 0.18, 0.045), "willow": Vector3(0.095, 0.115, 0.048), "birch": Vector3(0.13, 0.15, 0.060), "cherry": Vector3(0.50, 0.25, 0.28),
	"arbutus": Vector3(0.075, 0.075, 0.035), "bush": Vector3(0.055, 0.068, 0.030), "wisteria": Vector3(0.23, 0.12, 0.42), "haze": Vector3(0.40, 0.17, 0.30), "flame": Vector3(0.40, 0.07, 0.015),
	"parrotia": Vector3(0.36, 0.045, 0.025), "maple": Vector3(0.30, 0.03, 0.10), "shangri": Vector3(0.46, 0.17, 0.22)}
const POINTED := ["cedar", "cedar.s", "pagfir", "larch", "spire", "redwood", "cypress", "cypress.t", "cypress.s", "ginkgo"]
static var _lumps := {}
static func lump(key: String, like: Mesh) -> Array:
	if _lumps.has(key):
		return _lumps[key]
	var b := like.get_aabb()
	var r := 0.40 * minf(b.size.x, b.size.z)
	var cone := key in POINTED
	var q := RandomNumberGenerator.new()
	q.seed = hash(key)
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var I := PackedInt32Array()
	var rows := [[0.10, 0.62], [0.30, 1.0], [0.55, 0.66], [0.78, 0.34]] if cone else [[0.24, 0.55], [0.42, 1.0], [0.68, 0.94], [0.88, 0.52]]
	for j in rows.size():
		for i in 7:
			var a := TAU * (i + 0.5 * (j % 2)) / 7.0
			var s: float = float(rows[j][1]) * r * q.randf_range(0.72, 1.18)
			V.append(Vector3(cos(a) * s, b.size.y * (float(rows[j][0]) + q.randf_range(-0.04, 0.04)), sin(a) * s))
			N.append(Vector3(cos(a), 0.25 + 0.9 * float(j) / 3.0, sin(a)).normalized())
	V.append(Vector3(0, b.size.y * 0.98, 0))
	N.append(Vector3.UP)
	for j in rows.size():
		for i in 7:
			var a := j * 7 + i
			var c := j * 7 + (i + 1) % 7
			if j == rows.size() - 1:
				I.append_array([a, V.size() - 1, c])
			else:
				var d := a + 7
				var e := c + 7
				I.append_array([a, d, c, c, d, e] if j % 2 == 0 else [a, e, c, a, d, e])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var h: Vector3 = HUE.get(key, Vector3(0.040, 0.052, 0.027))
	_lumps[key] = [m, _plain_mat("far " + key, Color(h.x, h.y, h.z).linear_to_srgb(), ""), false]
	return _lumps[key]


# ------------------------------------------------------------------ drawing them
## -> {plants, nodes}. far: how much farther than their kind's own ranges they are drawn
func build(parent: Node3D, layers: int, solid: CollisionObject3D = null, far := 1.0, off := 0.0) -> Dictionary:
	var root := Node3D.new()
	root.name = "Plants"
	root.set_meta("moves", true)
	parent.add_child(root)
	var st := {"plants": 0, "nodes": 0}
	for key: String in at:
		var sp := species(key)
		var kinds: Array = sp["kinds"]
		if kinds.is_empty():
			push_warning("plants: nothing for " + key)
			continue
		var tiles := {}
		var list: Array = at[key]
		for i in list.size():
			var p: Vector3 = (list[i] as Transform3D).origin
			var tk := Vector3i(floori(p.x / tile), floori(p.z / tile), i % kinds.size())
			if not tiles.has(tk):
				tiles[tk] = []
			(tiles[tk] as Array).append(list[i])
		st["plants"] += list.size()
		for tk: Vector3i in tiles:
			var L: Array = tiles[tk]
			var c := Vector3.ZERO
			for t: Transform3D in L:
				c += t.origin / L.size()
			var lods: Array = kinds[tk.z]
			var F: Array = sp["far"]
			if off > float(F[-1]) and TREES.has(key):
				lods = lods + [[lump(key, lods[-1][0][0])]]
				F = F + [off]
			for li in lods.size():
				for part: Array in lods[li]:
					var mm := MultiMesh.new()
					mm.transform_format = MultiMesh.TRANSFORM_3D
					mm.mesh = part[0]
					mm.instance_count = L.size()
					for q in L.size():
						var t: Transform3D = L[q]
						mm.set_instance_transform(q, Transform3D(t.basis, t.origin - c))
					var n := MultiMeshInstance3D.new()
					n.multimesh = mm
					n.name = "%s_%d_%d" % [key.replace(".", "_"), li, st["nodes"]]
					n.position = c
					n.layers = layers
					if CARDS.has(key):
						n.add_to_group("no_twin")      # (cd_twin.gd: too small to be seen in the water)
					if part[1] != null:
						n.material_override = part[1]
					if DisplayServer.get_name() == "headless":
						n.set_meta("stand", L)      # (without a picture a MultiMesh forgets where its plants stand: tools/leaves_in.gd)
					n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
					n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if part[2] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					var fx := far if CARDS.has(key) else 1.0      # (a flower bed seen from a window needs it, a tree does not)
					n.visibility_range_begin = 0.0 if li == 0 else float(F[li - 1]) * fx
					n.visibility_range_end = float(F[mini(li, F.size() - 1)]) * fx if li < lods.size() - 1 else float(F[-1]) * fx
					n.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
					root.add_child(n)
					st["nodes"] += 1
	if solid != null:
		for b: Array in body:
			var cs := CollisionShape3D.new()
			var cy := CylinderShape3D.new()
			cy.radius = b[1]
			cy.height = b[2]
			cs.shape = cy
			cs.position = (b[0] as Vector3) + Vector3.UP * float(b[2]) * 0.5
			solid.add_child(cs)
	at.clear()
	return st
