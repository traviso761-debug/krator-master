extends RefCounted
## KLPLANT's Opal Valley trees (2026-12-19): the branching opaline natives of
## godot/opalvalley/ov_opal_flora.gd across all 5 growth stages (seedling..veteran), built on
## lplant_oidong.gd's shared growth rules and habit grammars with Opal Valley's 1K PBR sets
## and grazing iridescence (`leaf_irid`, `trunk_irid` in shaders/realistic_tree.gdshader;
## zero emission / strict Zero-Bioluminescence Law).
##
##   var pr := KLOpal.preset("opalbark_hero")             # mature (default)
##   var pr_s := KLOpal.preset("prismkrummholz", "veteran")
##   # or KLPresets.by_name("op.prismkrummholz@veteran")
##
## PORTED (active by default: `prismkrummholz`, `opalbark_hero`):
##   - prismkrummholz   (wind-sheared S-curved bonsai with tropism, `jin` spires, flat cyan-violet pads, `rock.opal.matrix` bark)
##   - opalbark_hero    (fluted opal-bark canopy tree, `card.leaf.photonic` 3-rosette UV mode 2, `rock.opal.matrix` bark)
##
## KEPT ON ov_opal_flora.gd (`KEEP_KIT`, owner ruling 2026-12-20):
##   - nacrepagoda      (multi-stem tiered parasol domes with hanging `card.beads.bell` curtains + grafted `shell.nacre` lathe caps)
##
## NOT PORTED (kept on ov_opal_flora.gd — mineral columns & unbranched obelisks, not branching trees):
##   - sintercandelabra (fluted hydrothermal mineral organ-columns + water-catching lathe chalices)
##   - cryospire        (unbranched subnival translucent hyalite bract obelisk over cushion rosette)

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")
const OvOpalFlora := preload("res://opalvalley/ov_opal_flora.gd")
const KLPlant := preload("res://krator/lplant/lplant.gd")

const STAGES := KLOidong.STAGES

## Measured linear RGB means of Opal Valley's 1K library sets (solid pixels, alpha >= 0.85)
const MEAN := {
	"card.leaf.photonic": Vector3(0.125, 0.165, 0.148),
	"card.prismgum": Vector3(0.061, 0.119, 0.021),
	"card.beads.bell": Vector3(0.654, 0.519, 0.359),
	"card.juniper": Vector3(0.159, 0.192, 0.147),
	"bark.prismgum": Vector3(0.314, 0.214, 0.105),
	"rock.opal.matrix": Vector3(0.289, 0.155, 0.103),
	"shell.nacre": Vector3(0.684, 0.582, 0.551),
}

## Species kept on ov_opal_flora.gd (owner ruling 2026-12-20):
##   KLPLANT (2): prismkrummholz, opalbark_hero (both dressed with rock.opal.matrix boulder-opal bark)
##   Kept on ov_opal_flora.gd (1): nacrepagoda (alongside non-ported sintercandelabra and cryospire)
const KEEP_KIT: Array = ["nacrepagoda"]


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


const SPECIES := {
	"prismkrummholz": {"name": "Prism krummholz", "habit": "spread",
		"H": [3.2, 4.8], "R": [2.4, 3.8], "rb": [0.22, 0.44], "boughs": 5,
		"leaf": [0x78f0f4, 0xb0ccff, 0x8ef8ee, 0xd0b0ff],
		"bark": [0x8a8aa4, 0x747692, 0xa2a0b8],
		"card": "card.juniper",
		"bset": "core/materials/library/rock.opal.matrix/albedo.jpg", "bark_n": "rock.opal.matrix",
		"bark_con": 1.68, "bark_sat": 1.32, "bark_tint_lin": Color(0.76, 0.58, 0.50), "btile": 1.8,
		"trunk_irid": Color(0.68, 1.26, 1.52, 0.42),
		"leaf_irid": Color(0.65, 1.25, 1.48, 0.58),
		"lean": [52, 70], "bole": 1.3, "forks": 1, "twigs": 1, "droop": 0.0, "lk": 1.55, "lum": 1.25,
		"flat": true, "pads": true, "s_bole": true, "pale": true,
		"bottle": [1.55, 1.25, 1.0],
		"tropism": Vector3(0.76, 0.52, 0.16), "tropism_e": 0.10,
		"leaf_roughness": 0.86,
		"shader_over": {"trunk_roughness": 0.78, "leaf_specular": 0.26}},

	"opalbark_hero": {"name": "Opal-bark canopy tree", "habit": "spread",
		"H": [8.6, 12.4], "R": [3.8, 5.6], "rb": [0.36, 0.62], "boughs": 6,
		"leaf": [0x70e0d4, 0x78c8f0, 0xaa92e8],
		"bark": [0x9aa2be, 0x848aa6, 0xb6b4cc],
		"card": "card.leaf.photonic", "leaf_cells": 1, "leaf_uv_mode": 2,
		"untinted_leaf": true, "leaf_lift": 1.35,
		"bset": "core/materials/library/rock.opal.matrix/albedo.jpg", "bark_n": "rock.opal.matrix",
		"bark_con": 1.68, "bark_sat": 1.32, "bark_tint_lin": Color(0.76, 0.58, 0.50), "btile": 2.1, "flare": 1.32,
		"trunk_irid": Color(0.68, 1.26, 1.52, 0.45),
		"leaf_irid": Color(1.28, 0.82, 1.44, 0.55),
		"lean": [24, 40], "bole": 3.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.35, "puff": 1, "pale": true,
		"bottle": [1.35, 1.22, 1.12, 1.05, 1.0],
		"leaf_roughness": 0.86,
		"shader_over": {"trunk_roughness": 0.78, "leaf_specular": 0.26}},

	"nacrepagoda": {"name": "Nacre pagoda tree", "habit": "cone",
		"H": [7.6, 11.2], "R": [2.4, 3.8], "rb": [0.22, 0.36], "stems": 2, "n": 4,
		"leaf": [0x94eef6, 0xd4b0ff, 0x84e0ee],
		"bark": [0x9a92a8, 0x827890, 0xb2a8bc],
		"card": "card.beads.bell", "leaf_cells": 1, "hang": true,
		"bset": "bark.prismgum", "bark_con": 1.30, "bark_sat": 1.20, "untinted_bark": true, "bark_lift": 1.22,
		"trunk_irid": Color(0.76, 1.18, 1.38, 0.48),
		"leaf_irid": Color(0.62, 1.26, 1.44, 0.58),
		"lean": [78, 88], "lmax": 0.28, "cp": 0.65, "droop": -0.08, "lk": 1.1, "lum": 1.18, "pale": true,
		"strands": [1, 2, 0.42, 0.18, 0.22, 3], "ribbon_w": 0.28,
		"nacre_caps": true},
}


static func keys() -> Array:
	var k: Array = SPECIES.keys()
	k.sort()
	return k


static func preset(key: String, stage: String = "mature") -> Dictionary:
	if not SPECIES.has(key):
		return {}
	var stg := stage if STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(SPECIES[key] as Dictionary, stg)
	var pr := KLOidong.build_from_record(S, "op." + key + ("" if stg == "mature" else ("@" + stg)), key)
	if not bool(S.get("untinted_leaf", false)) and MEAN.has(str(S["card"])):
		var m: Vector3 = MEAN[str(S["card"])]
		var t := KLOidong.KLX._mean_lin(S["leaf"])
		var k := Vector3(clampf(t.x / maxf(m.x, 0.01), 0.10, 3.6), clampf(t.y / maxf(m.y, 0.01), 0.10, 3.6), clampf(t.z / maxf(m.z, 0.01), 0.10, 3.6))
		(pr["shader"] as Dictionary)["leaf_tint"] = Color(k.x, k.y, k.z).linear_to_srgb()
	return pr


## Pure worker-safe ArrayMesh builder for nacrepagoda's pleated mother-of-pearl (`shell.nacre`) lathe parasol domes,
## seated directly on the derived KLPLANT variant's main stem whorl hubs.
static func build_nacre_caps(pr: Dictionary, v_seed: int, scale_s: float, is_hero: bool) -> ArrayMesh:
	var g := KLPlant.new(pr)
	var s_arr := g.derive(v_seed)
	var T: Dictionary = g.call("_fitted", s_arr, v_seed)
	var branches: Array = T.get("branches", [])
	if branches.is_empty():
		return null
	var n_tiers := maxi(1, int(pr.get("nacre_tiers", 3)))
	var segs_c := 20 if is_hero else 12
	var cap_b := OvOpalFlora._new_buf()
	var c_apex := Color(1.12, 0.92, 0.78, 1.0)
	var c_mid := Color(0.94, 0.96, 1.12, 1.0)
	var c_rim := Color(0.72, 1.08, 1.10, 1.0)
	# Gather main trunk/stem chains (order 0 or 1 with >= 3 points)
	var stems: Array = []
	for b_v: Variant in branches:
		var b: Dictionary = b_v
		var pts: PackedVector3Array = b["pts"]
		if int(b.get("o", 9)) <= 1 and pts.size() >= 3:
			var top_y := pts[pts.size() - 1].y
			if top_y >= (pts[0].y + 0.4):
				stems.append(pts)
	if stems.is_empty():
		var p0: PackedVector3Array = (branches[0] as Dictionary)["pts"]
		if p0.size() >= 2:
			stems.append(p0)
	var fit_r: Array = pr.get("fit_r", [2.0, 3.0])
	var r_base := lerpf(float(fit_r[0]), float(fit_r[1]), 0.5) * 0.72 * scale_s
	for si in stems.size():
		var pts: PackedVector3Array = stems[si]
		var n_pts := pts.size()
		for di in n_tiers:
			var fd := float(di + 1) / float(n_tiers)
			var u := lerpf(0.42, 0.96, fd)
			var fi := u * float(n_pts - 1)
			var i0 := clampi(int(floor(fi)), 0, n_pts - 1)
			var i1 := clampi(i0 + 1, 0, n_pts - 1)
			var dp := pts[i0].lerp(pts[i1], fi - float(i0)) * scale_s
			var dr := maxf(0.28, lerpf(r_base, r_base * 0.54, fd))
			var up_dir := Vector3.UP
			if i1 > i0:
				var seg_d := (pts[i1] - pts[i0]).normalized()
				up_dir = Vector3.UP.lerp(seg_d, 0.25).normalized()
			OvOpalFlora._add_lathe_shell(cap_b, dp, up_dir, [
				[0.02, dr * 0.22, c_apex],
				[dr * 0.38, dr * 0.17, c_mid],
				[dr * 0.78, dr * 0.04, c_mid],
				[dr, -dr * 0.08, c_rim],
			], segs_c, 16, 0.08, 0.62, float(si * 3 + di))
	return OvOpalFlora._commit_mesh(cap_b, true)
