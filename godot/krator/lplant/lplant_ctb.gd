extends RefCounted
## KLPLANT presets for The Catch, SE Outer Wall, Stalker Range, and Bowl (`ctb.*`), behind `KRATOR_LPLANT_CTB` / `KRATOR_LPLANT_SURVEY`.
## Covers 9 woody 5-stage species from `godot/catch_twins_bowl/ctb_flora.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/catch_twins_bowl/ctb_flora.gd`):
##   - `twins_pocket_hearth` (fumarolic thermal radiator organ)
##   - `bowl_wadi_palm` (palm rosette)
##   - Understory sedges, reeds, bunchgrasses, halophytes, glasswort, and alpine goldroot tufts.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

## Owner ruling (2026-12-20): `bowl_bottle_tree` kept on original `ctb_flora.gd` ceramic-vase mesh (`KEEP_KIT`).
const KEEP_KIT: Array = ["bowl_bottle_tree"]


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"catch_euphrates_poplar": {
			"name": "Euphrates poplar", "habit": "spread", "H": [10.5, 13.8], "R": [4.2, 6.0], "rb": [0.38, 0.62], "boughs": 6,
			"leaf": [0x8fa856, 0xb8a648, 0x7e984c, 0xc8b252], "bark": [0xb8ae9c, 0xc6bcb0, 0xa89e8c],
			"card": "card.poplar.euphrates", "bset": "bark.poplar.euphrates",
			"lean": [30, 48], "bole": 2.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.28, "puff": 1, "lum": 1.16,
		},
		"catch_dead_poplar": {
			"name": "Dead Euphrates poplar snag", "habit": "spread", "no_leaves": true, "jin": true, "s_bole": true,
			"H": [9.2, 12.6], "R": [3.2, 4.8], "rb": [0.50, 0.76], "boughs": 5,
			"leaf": [0x9e988c, 0xaea89c], "bark": [0xd8d2c6, 0xe4ded2, 0xc8c2b6],
			"card": "card.poplar.euphrates", "bset": "bark.ghostwood",
			"lean": [28, 48], "bole": 2.1, "forks": 2, "twigs": 1, "droop": -0.02, "lk": 1.0,
		},
		"catch_tamarisk_nebkha": {
			"name": "Tamarisk nebkha shrub", "habit": "stems", "stems": 4, "H": [3.0, 4.2], "R": [2.2, 3.2], "rb": [0.11, 0.18], "boughs": 5,
			"leaf": [0xb88c96, 0x8ea47e, 0xc89ca6], "bark": [0x6e5e50, 0x605246, 0x7c6a5c],
			"card": "card.tamarisk", "bset": "bark.saxaul",
			"lean": [36, 56], "bole": 0.85, "forks": 3, "twigs": 2, "droop": -0.04, "lk": 1.32, "pale": true, "lum": 1.32,
		},
		"catch_saxaul_shrub": {
			"name": "Saxaul shrub", "habit": "stems", "stems": 4, "H": [2.6, 3.8], "R": [2.0, 3.0], "rb": [0.12, 0.20], "boughs": 5,
			"leaf": [0x96a67e, 0xa6b48c, 0x869670], "bark": [0x9a9082, 0x8a8072, 0xa89e90],
			"card": "card.calligonum", "bset": "bark.saxaul",
			"lean": [40, 62], "bole": 0.80, "forks": 3, "twigs": 1, "droop": -0.04, "lk": 1.42, "lum": 1.28,
		},
		"twins_agate_krummholz": {
			"name": "Agate-bark krummholz", "habit": "krumm", "H": [2.5, 3.6], "R": [2.2, 3.4], "rb": [0.16, 0.26], "boughs": 5,
			"leaf": [0x4c7450, 0x5c845e, 0x3e6442], "bark": [0xa8765e, 0x94644e, 0xb8846a],
			"card": "card.krummholz",
			"bset": "core/materials/library/rock.opal.matrix/albedo.jpg", "bark_n": "rock.opal.matrix",
			"btile": 1.8, "bark_con": 1.55, "bark_sat": 1.25, "bark_tint_lin": Color(0.88, 0.66, 0.50),
			"lean": [26, 46], "bole": 1.45, "forks": 2, "twigs": 1, "droop": -0.02, "lk": 1.25, "pads": true, "flat": true, "lum": 1.18,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
		},
		"wall_pass_furlarch": {
			"name": "Pass furlarch", "habit": "cone", "H": [6.8, 9.6], "R": [2.4, 3.5], "rb": [0.24, 0.38],
			"leaf": [0x8aa450, 0xa0b65e, 0x789244], "bark": [0x927c68, 0xa28c78],
			"card": "card.larch", "bset": "bark.larch",
			"lean": [68, 82], "lmax": 0.22, "cp": 0.82, "n": 14, "droop": -0.05, "lk": 1.22, "lum": 1.20,
		},
		"bowl_frankincense_thorn": {
			"name": "Frankincense thorn", "habit": "spread", "H": [3.6, 5.2], "R": [3.0, 4.4], "rb": [0.18, 0.30], "boughs": 6,
			"leaf": [0x7e9a52, 0x90ac60, 0x6e8846], "bark": [0xb89e7c, 0xa88e6e, 0xc6ac8a],
			"card": "card.acacia", "bset": "bark.paperbark",
			"lean": [54, 68], "bole": 1.85, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.25, "flat": true, "lum": 1.20,
		},
		"bowl_bottle_tree": {
			"name": "Socotran bottle tree", "habit": "spread", "bottle": [0.95, 1.85, 2.15, 1.75, 1.10, 0.72], "flare_over": 1.0,
			"H": [3.5, 4.8], "R": [1.4, 2.2], "rb": [0.36, 0.52], "boughs": 5,
			"leaf": [0xd86e86, 0xe6849a, 0x728a58, 0xea96aa], "bark": [0xd4ccc4, 0xe2dad2, 0xc4bcb4],
			"card": "card.flower.bloom", "bset": "bark.baobab",
			"lean": [22, 38], "bole": 2.55, "forks": 1, "twigs": 1, "droop": 0.02, "lk": 0.95, "pale": true, "puff": 1,
		},
		"bowl_dragons_blood": {
			"name": "Dragon's blood tree", "habit": "dragon", "H": [5.4, 7.0], "R": [3.8, 5.2], "rb": [0.44, 0.60], "boughs": 4,
			"leaf": [0x588250, 0x6a965e, 0x487042], "bark": [0x9e9488, 0xaca296, 0x8e8478],
			"card": "card.sword", "cells": [0, 2, 4, 6, 8], "bset": "bark.dragon", "btile": 1.6,
			"lean": [38, 48], "bole": 2.4, "forks": 5, "lk": 0.95,
			"dome_cap": {"rim_y": 0.72, "crown_y": 0.98, "curve": 1.65, "rad_pow": 0.80},
			"lum": 1.28, "leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.28},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "ctb." + key + ("" if stg == "mature" else ("@" + stg)), key)
