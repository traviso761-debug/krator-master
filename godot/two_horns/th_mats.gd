extends RefCounted
## BROTHERHOOD OF THE TWO HORNS MATERIALS (2026-12-30).
## Palette: Charcoal-basalt (`#282a30`), pomegranate-madder (`#7c2624`), frost-cream (`#ece8dc`),
## turquoise kashi (`#28a4a8`), sulfur-cairn saffron (`#e0a030`), tarred slate felt (`#30353b`),
## smoked juniper timber, and burnished bronze/brass. 100% non-LFS `core/materials/library/` sets.

static func add_all(m: RefCounted) -> void:
	m.call("add", "th.basalt",     {"lib": "stone.flag.basalt",         "tile": 2.2, "tint": "383c44", "sat": 0.55, "rough_add": 0.18, "nscale": 0.56, "gi": Color(0.11, 0.12, 0.14)})
	m.call("add", "th.basalt.p",   {"lib": "stone.basalt.polished",     "tile": 2.0, "tint": "282a30", "sat": 0.50, "rough_mul": 0.68, "nscale": 0.24, "gi": Color(0.08, 0.09, 0.11)})
	m.call("add", "th.madder",     {"lib": "plaster.ochre",             "tile": 2.2, "tint": "7c2624", "sat": 0.92, "rough_add": 0.20, "nscale": 0.34, "gi": Color(0.26, 0.08, 0.08)})
	m.call("add", "th.cream",      {"lib": "stone.travertine",          "tile": 2.0, "tint": "ece8dc", "sat": 0.55, "rough_add": 0.14, "nscale": 0.30, "gi": Color(0.52, 0.50, 0.44)})
	m.call("add", "th.kashi",      {"lib": "tile.kashi.teal_relief",    "tile": 1.3, "tint": "28a4a8", "sat": 0.94, "rough_mul": 0.56, "rough_min": 0.20, "nscale": 0.36, "gi": Color(0.09, 0.34, 0.36)})
	m.call("add", "th.saffron",    {"lib": "plaster.ochre",             "tile": 1.8, "tint": "e0a030", "sat": 0.94, "rough_add": 0.18, "nscale": 0.30, "gi": Color(0.46, 0.32, 0.10)})
	m.call("add", "th.felt.tar",   {"both": true, "lib": "cloth.canvas.striped", "tile": 1.2, "tint": "363c44", "sat": 0.65, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.11, 0.12, 0.14)})
	m.call("add", "th.brocade",    {"both": true, "lib": "cloth.brocade.damask", "tile": 1.5, "tint": "8a2826", "sat": 0.92, "rough_add": 0.18, "spec": 0.14, "gi": Color(0.28, 0.08, 0.08)})
	m.call("add", "th.silk.ninth", {"both": true, "lib": "cloth.velvet",         "tile": 1.0, "tint": "261834", "sat": 0.85, "rough_add": 0.16, "spec": 0.16, "gi": Color(0.08, 0.05, 0.12)})
	m.call("add", "th.juniper",    {"lib": "wood.plank.smoked",         "tile": 2.0, "tint": "5a3c26", "sat": 0.82, "rough_add": 0.16, "nscale": 0.42, "gi": Color(0.18, 0.12, 0.07)})
	m.call("add", "th.cedar",      {"lib": "wood.oak.coopered",         "tile": 1.8, "tint": "845430", "sat": 0.86, "rough_add": 0.15, "nscale": 0.34, "gi": Color(0.26, 0.16, 0.09)})
	m.call("add", "th.brass",      {"lib": "metal.brass.burnished",     "tile": 1.2, "metal": 0.94, "tint": "e4c064", "sat": 0.88, "rough_mul": 0.54, "rough_min": 0.24, "gi": Color(0.46, 0.38, 0.18)})
	m.call("add", "th.bronze",     {"lib": "metal.bronze.clockwork",    "tile": 1.3, "metal": 0.88, "tint": "9c7e50", "sat": 0.82, "rough_mul": 0.62, "rough_min": 0.26, "gi": Color(0.30, 0.24, 0.14)})
	m.call("add", "th.iron",       {"lib": "metal.iron.pitted",         "tile": 1.5, "metal": 0.88, "tint": "4a4e54", "rough_mul": 0.72, "rough_min": 0.34, "gi": Color(0.14, 0.15, 0.16)})
	m.call("add", "th.obsidian",   {"lib": "stone.obsidian",            "tile": 1.8, "tint": "1c2026", "rough_mul": 0.40, "rough_min": 0.12, "gi": Color(0.06, 0.07, 0.09)})
	m.call("add", "th.quartz",     {"lib": "stone.alabaster",           "tile": 1.4, "tint": "eef2f6", "sat": 0.25, "rough_mul": 0.55, "rough_min": 0.20, "gi": Color(0.56, 0.58, 0.60)})
	m.call("add", "th.scute",      {"lib": "leather.foundry.pigskin",   "tile": 0.9, "tint": "685842", "sat": 0.78, "rough_add": 0.18, "nscale": 0.52, "gi": Color(0.20, 0.17, 0.13)})
	m.call("add", "th.leather",    {"lib": "leather.foundry.pigskin",   "tile": 1.2, "tint": "4e3220", "rough_add": 0.16, "nscale": 0.36, "gi": Color(0.16, 0.10, 0.06)})
	m.call("add", "th.skin.xan",   {"lib": "stone.alabaster",           "tile": 1.2, "tint": "ba8e6c", "sat": 0.72, "rough_add": 0.24, "nscale": 0.08})
	m.call("add", "th.turf",       {"lib": "ground.turf.native",        "tile": 3.6, "tint": "587042", "sat": 0.80, "rough_add": 0.28, "nscale": 0.48, "spec": 0.12})

	m.call("add", "th.glow.sulfur",{"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.62, 0.16), "energy": 2.00, "tile": 1.4, "rim": 0.35, "lit": 1.0})
	m.call("add", "th.glow.lichen",{"both": true, "s": "sn_glow", "lib": "ground.moss001",         "glow": Vector3(0.94, 0.76, 0.18), "energy": 1.15, "tile": 1.2, "rim": 0.48, "lit": 1.0})
	m.call("add", "th.glow.lake",  {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.32, 0.82, 0.88), "energy": 1.25, "tile": 1.5, "rim": 0.55, "lit": 1.0})
