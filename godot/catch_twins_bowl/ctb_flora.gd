extends RefCounted
## CATCH, TWINS & BOWL DESERT / MOUNTAIN 5-STAGE FLORA (`godot/catch_twins_bowl/ctb_flora.gd`).
## Synthesises 100%-PBR 5-stage (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`) architectural
## trees, krummholz, thermal radiator shrubs, dense-air Socotran pachycauls, tugai riparian snags,
## and halophyte/thermal/alpine understory guilds across:
##
##   1. CATCH HYPERARID BASIN & FIVE OASES (`biomes/catch/PLAN.md`, `materials.json`):
##      - `catch_euphrates_poplar` (*Populus euphratica*, `bark.poplar.euphrates` + `card.poplar.euphrates`)
##      - `catch_dead_poplar`      (Century-standing bleached dead tugai poplar snags along dry channels)
##      - `catch_tamarisk_nebkha`  (*Tamarix* salt-cedar, `bark.saxaul` + `card.tamarisk`)
##      - `catch_saxaul_shrub`     (*Haloxylon* dune/reg saxaul, `bark.saxaul` + `card.saltbush`)
##      - `catch_oasis_reeds`      (*Phragmites* `card.reed` spring-pool & seep collars)
##      - `catch_soda_halophytes`  (`card.brinelamp` crimson/ochre soda-pan lamps & `card.saltbush`)
##
##   2. TWINS / TWO HORNS VOLCANIC PASSES & FIVE STEAMING STONES (`biomes/twins/PLAN.md`, `materials.json`):
##      - `twins_agate_krummholz`  (*Pinus agatoides var. pygmaea*, `0.5–4.2 m` wind-flagged agate-bark pine)
##      - `twins_pocket_hearth`    (*Caloridendron nanum-geminum*, `0.4–3.1 m` copper-ribbed thermal shrub
##                                  unfolding dark velvet-black nocturnal radiator parasols over warm ground)
##      - `twins_bobbysock_turf`   (Silica-cuffed `card.sedge.fen` thermal grazing sedge & emerald moss)
##      - `twins_skylight_ferns`   (`card.fern.green` fumarole-ferns & `surface.cushion` cinder-cushions)
##
##   3. BOWL DESERT, MANTIS SOCOTRAN POCKET & MOUNTAIN PASSES (`biomes/sedesert/`, `biomes/seouterwall/`):
##      - `bowl_dragons_blood`     (*Dracaena cinnabari*, squat dense-air `1.86 atm` umbrella dragon tree)
##      - `bowl_bottle_tree`       (*Adenium / Dendrosicyos*, swollen pachycaul trunk + rose-pink blooms)
##      - `bowl_wadi_palm`         (Spring-gorge & Mantis walled-garden `bark.palm` + `card.palm` date palm)
##      - `bowl_frankincense_thorn`(*Boswellia* & flat-top thorn acacia, `bark.mesquite` + `card.acacia`)
##      - `bowl_pan_glasswort`     (Crimson *Salicornia* `card.brinelamp` + `card.saltbush` pan halophytes)
##      - `wall_pass_furlarch`     (Wind-sheared `bark.larch` + `card.larch` subalpine conifers & cushions)

const KRand := preload("res://tests/rand/krand.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const WOODY_SPECIES := [
	"catch_euphrates_poplar",
	"catch_dead_poplar",
	"catch_tamarisk_nebkha",
	"catch_saxaul_shrub",
	"twins_agate_krummholz",
	"twins_pocket_hearth",
	"bowl_dragons_blood",
	"bowl_bottle_tree",
	"bowl_wadi_palm",
	"bowl_frankincense_thorn",
	"wall_pass_furlarch",
]

const UNDERSTORY_SPECIES := [
	"catch_oasis_reeds",
	"catch_soda_halophytes",
	"twins_bobbysock_turf",
	"twins_skylight_ferns",
	"bowl_pan_glasswort",
	"bowl_steppe_bunchgrass",
	"wall_alpine_goldroot",
]

const CELL_FULL := Rect2(0.02, 0.01, 0.96, 0.97)
const CELL_MID := Rect2(0.335, 0.335, 0.330, 0.330)
const CELL_TOP_MID := Rect2(0.335, 0.015, 0.330, 0.315)
const CELL_SWORD := Rect2(0.340, 0.340, 0.320, 0.320)
const CELL_FERN := Rect2(0.345, 0.329, 0.303, 0.342)
const CELL_SEDGE := Rect2(0.02, 0.01, 0.96, 0.97)
const CELL_FORB := Rect2(0.680, 0.340, 0.310, 0.320)
const CELL_BOTTLE_BLOOM := Rect2(0.484, 0.024, 0.460, 0.378)


static func _add_crossed_foliage_sprig(B: Dictionary, pos: Vector3, dir: Vector3, w: float, h: float,
		cell: Rect2, col_base: Color, col_tip: Color, rng: RefCounted) -> void:
	var up_d := dir.normalized() if dir.length_squared() > 1e-5 else Vector3.UP
	var ref := Vector3.FORWARD if absf(up_d.y) > 0.92 else Vector3.UP
	var side1 := up_d.cross(ref).normalized()
	var side2 := up_d.cross(side1).normalized()
	var rot_a := float(rng.call("range_f", 0.0, TAU))
	var ca := cos(rot_a)
	var sa := sin(rot_a)
	var ax1 := side1 * ca + side2 * sa
	var ax2 := -side1 * sa + side2 * ca
	for ax: Vector3 in [ax1, ax2]:
		var V: PackedVector3Array = B["v"]
		var N: PackedVector3Array = B["n"]
		var UV0: PackedVector2Array = B["uv"]
		var C: PackedColorArray = B["c"]
		var base := V.size()
		var p0 := pos - ax * (w * 0.5)
		var p1 := pos + ax * (w * 0.5)
		var p2 := pos + up_d * h + ax * (w * 0.46)
		var p3 := pos + up_d * h - ax * (w * 0.46)
		var nrm := (up_d * 0.65 + ax.cross(up_d) * 0.35).normalized()
		V.append(p0); N.append(nrm); UV0.append(Vector2(cell.position.x, cell.position.y + cell.size.y)); C.append(col_base)
		V.append(p1); N.append(nrm); UV0.append(Vector2(cell.position.x + cell.size.x, cell.position.y + cell.size.y)); C.append(col_base)
		V.append(p2); N.append(nrm); UV0.append(Vector2(cell.position.x + cell.size.x, cell.position.y)); C.append(col_tip)
		V.append(p3); N.append(nrm); UV0.append(Vector2(cell.position.x, cell.position.y)); C.append(col_tip)
		RfGeo._tri(B, base, base + 1, base + 2, nrm)
		RfGeo._tri(B, base, base + 2, base + 3, nrm)


static func _add_arch_frond(B: Dictionary, origin: Vector3, yaw: float, length: float, width: float,
		droop: float, rise: float, cell: Rect2, col_base: Color, col_tip: Color) -> void:
	var fwd := Vector3(cos(yaw), 0.0, sin(yaw))
	var right := Vector3(-sin(yaw), 0.0, cos(yaw))
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var segs := 4
	var base := V.size()
	for i: int in range(segs + 1):
		var t := float(i) / float(segs)
		var r := length * t
		var y := length * (rise * sin(t * PI * 0.62) - droop * t * t)
		var w_here := width * sin(clampf(t * 0.82 + 0.14, 0.0, 1.0) * PI)
		var ctr := origin + fwd * r + Vector3(0.0, y, 0.0)
		var col := col_base.lerp(col_tip, t)
		var v_uv := cell.position.y + cell.size.y * (1.0 - t)
		V.append(ctr - right * (w_here * 0.5))
		N.append(Vector3.UP)
		UV0.append(Vector2(cell.position.x, v_uv))
		C.append(col)
		V.append(ctr + right * (w_here * 0.5))
		N.append(Vector3.UP)
		UV0.append(Vector2(cell.position.x + cell.size.x, v_uv))
		C.append(col)
	for i2: int in range(segs):
		var a := base + i2 * 2
		RfGeo._tri(B, a, a + 1, a + 3, Vector3.UP)
		RfGeo._tri(B, a, a + 3, a + 2, Vector3.UP)


static func _add_tapered_limb(B: Dictionary, pts: Array, rads: Array, sides: int, col: Color) -> void:
	if pts.size() < 2 or pts.size() != rads.size():
		return
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	var acc_y := 0.0
	for ri: int in range(pts.size()):
		var p: Vector3 = pts[ri]
		if ri > 0:
			acc_y += p.distance_to(pts[ri - 1])
		var tan_v: Vector3 = ((pts[mini(ri + 1, pts.size() - 1)] as Vector3) - (pts[maxi(ri - 1, 0)] as Vector3)).normalized()
		if tan_v.length_squared() < 0.1:
			tan_v = Vector3.UP
		var ref := Vector3.FORWARD if absf(tan_v.y) > 0.92 else Vector3.UP
		var ex := tan_v.cross(ref).normalized()
		var ez := tan_v.cross(ex).normalized()
		var rad := float(rads[ri])
		for si: int in range(sides + 1):
			var u := float(si) / float(sides)
			var ang := u * TAU
			var nrm := ex * cos(ang) + ez * sin(ang)
			V.append(p + nrm * rad)
			N.append(nrm)
			UV0.append(Vector2(u * 1.5, acc_y * 0.42))
			C.append(col)
	var stride := sides + 1
	for ri2: int in range(pts.size() - 1):
		for si2: int in range(sides):
			var i0 := base + ri2 * stride + si2
			var i1 := i0 + 1
			var i2 := i0 + stride
			var i3 := i2 + 1
			RfGeo._tri(B, i0, i2, i1, N[i0])
			RfGeo._tri(B, i1, i2, i3, N[i1])


# ==============================================================================
# 1. WOODY 5-STAGE PROTOTYPES (CATCH, TWINS, BOWL & OUTER WALL)
# ==============================================================================

static func _build_woody_species(sp: String, stage_i: int, variant_i: int) -> Array:
	var rng := KRand.Stream.new(880100 + sp.hash() % 9000 + stage_i * 131 + variant_i * 43)
	var B_wood := RfGeo._new_buf()
	var B_fol := RfGeo._new_buf()

	match sp:
		"catch_euphrates_poplar", "catch_dead_poplar":
			var is_dead := (sp == "catch_dead_poplar")
			var H := float([1.3, 3.2, 6.8, 11.8, 15.6][stage_i]) * float(rng.call("range_f", 0.88, 1.14))
			var rb := H * 0.032 + 0.055
			var w_col := Color(0.72, 0.68, 0.62) if is_dead else Color(0.84, 0.78, 0.68)
			var lean_a := float(rng.call("range_f", 0.0, TAU))
			var lean := float(rng.call("range_f", 0.08, 0.22))
			var pts := []
			var rads := []
			for k: int in range(6):
				var t := float(k) / 5.0
				var bend := sin(t * PI * 1.1) * H * lean
				pts.append(Vector3(cos(lean_a) * bend, -0.14 + H * 0.62 * t, sin(lean_a) * bend))
				rads.append(lerpf(rb * 1.25, rb * 0.42, t))
			_add_tapered_limb(B_wood, pts, rads, 7, w_col)
			var n_boughs := maxi(2, stage_i + 2)
			for bi: int in range(n_boughs):
				var ba := float(bi) / float(n_boughs) * TAU + float(rng.call("range_f", -0.35, 0.35))
				var t0 := float(rng.call("range_f", 0.45, 0.92))
				var p_start: Vector3 = (pts[min(4, int(t0 * 5.0))] as Vector3)
				var b_len := H * float(rng.call("range_f", 0.28, 0.48))
				var p_mid := p_start + Vector3(cos(ba) * b_len * 0.55, b_len * 0.46, sin(ba) * b_len * 0.55)
				var p_end := p_start + Vector3(cos(ba) * b_len, b_len * (0.72 if not is_dead else 0.52), sin(ba) * b_len)
				_add_tapered_limb(B_wood, [p_start, p_mid, p_end], [rb * 0.42, rb * 0.22, rb * 0.06], 5, w_col)
				if not is_dead:
					var n_tufts := 2 + stage_i
					for ti: int in range(n_tufts):
						var u := float(ti + 1) / float(n_tufts)
						var tp := p_mid.lerp(p_end, u) + Vector3(float(rng.call("range_f", -0.4, 0.4)), float(rng.call("range_f", -0.2, 0.45)), float(rng.call("range_f", -0.4, 0.4)))
						var gold_k := float(rng.call("range_f", 0.0, 0.35))
						var c0 := Color(0.82, 0.88, 0.72).lerp(Color(0.96, 0.86, 0.48), gold_k)
						var c1 := Color(0.94, 0.98, 0.84).lerp(Color(1.0, 0.92, 0.56), gold_k)
						var sz := (0.75 + 0.32 * float(stage_i)) * float(rng.call("range_f", 0.85, 1.2))
						_add_crossed_foliage_sprig(B_fol, tp - Vector3(0, sz * 0.35, 0), Vector3(cos(ba) * 0.25, 1.0, sin(ba) * 0.25), sz * 1.15, sz, CELL_MID, c0, c1, rng)

		"catch_tamarisk_nebkha", "catch_saxaul_shrub":
			var is_tam := (sp == "catch_tamarisk_nebkha")
			var H := float([0.55, 1.25, 2.25, 3.45, 4.65][stage_i]) * float(rng.call("range_f", 0.88, 1.15))
			var n_stems := 3 + stage_i
			var w_col := Color(0.66, 0.56, 0.48) if is_tam else Color(0.76, 0.72, 0.64)
			for si: int in range(n_stems):
				var sa := float(si) / float(n_stems) * TAU + float(rng.call("range_f", -0.3, 0.3))
				var spread := H * float(rng.call("range_f", 0.36, 0.68))
				var p0 := Vector3(cos(sa) * 0.08, -0.10, sin(sa) * 0.08)
				var p1 := Vector3(cos(sa) * spread * 0.48, H * 0.48, sin(sa) * spread * 0.48)
				var p2 := Vector3(cos(sa + 0.25) * spread, H * float(rng.call("range_f", 0.78, 1.04)), sin(sa + 0.25) * spread)
				var rb := H * 0.022 + 0.022
				_add_tapered_limb(B_wood, [p0, p1, p2], [rb, rb * 0.58, rb * 0.18], 5, w_col)
				var sz := (0.48 + 0.22 * float(stage_i)) * float(rng.call("range_f", 0.85, 1.18))
				var c0 := Color(0.84, 0.78, 0.82) if is_tam else Color(0.78, 0.82, 0.72)
				var c1 := Color(0.96, 0.86, 0.90) if is_tam else Color(0.88, 0.92, 0.80)
				_add_crossed_foliage_sprig(B_fol, p1.lerp(p2, 0.65) - Vector3(0, sz * 0.25, 0), Vector3(cos(sa) * 0.35, 1.0, sin(sa) * 0.35), sz * 1.25, sz * 0.95, CELL_MID, c0, c1, rng)

		"twins_agate_krummholz":
			# Wind-flagged 0.5–4.2 m dwarf Xanadu agate-bark pine krummholz (`biomes/twins/PLAN.md` §5.1)
			var H := float([0.48, 1.05, 1.95, 2.95, 4.05][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
			var flag_dir := Vector2(0.82, -0.57).normalized()
			var rb := H * 0.040 + 0.035
			var w_col := Color(0.76, 0.56, 0.44) # warm banded agate-pine bark
			var pts := [
				Vector3(0.0, -0.12, 0.0),
				Vector3(flag_dir.x * H * 0.18, H * 0.38, flag_dir.y * H * 0.18),
				Vector3(flag_dir.x * H * 0.52, H * 0.72, flag_dir.y * H * 0.52),
				Vector3(flag_dir.x * H * 0.92, H * 0.94, flag_dir.y * H * 0.92),
			]
			_add_tapered_limb(B_wood, pts, [rb * 1.25, rb * 0.82, rb * 0.48, rb * 0.18], 6, w_col)
			var n_pads := 3 + stage_i * 2
			for pi: int in range(n_pads):
				var u := 0.28 + 0.72 * (float(pi) / float(maxi(1, n_pads - 1)))
				var pa := float(pi) * 2.15 + float(rng.call("range_f", -0.25, 0.25))
				var base_p: Vector3 = (pts[1] as Vector3).lerp(pts[3] as Vector3, u)
				var off := Vector3(cos(pa) * H * 0.26 + flag_dir.x * H * 0.16, float(rng.call("range_f", -0.06, 0.16)) * H, sin(pa) * H * 0.26 + flag_dir.y * H * 0.16)
				var p_tip := base_p + off
				_add_tapered_limb(B_wood, [base_p, p_tip], [rb * 0.34, rb * 0.10], 4, w_col)
				var sz := (0.62 + 0.26 * float(stage_i)) * float(rng.call("range_f", 0.88, 1.15))
				for frac: float in [0.55, 0.95]:
					var sp_p := base_p.lerp(p_tip, frac)
					_add_crossed_foliage_sprig(B_fol, sp_p - Vector3(0, sz * 0.30, 0), Vector3(flag_dir.x * 0.30, 1.0, flag_dir.y * 0.30), sz * 1.48, sz * 0.88, CELL_MID, Color(0.24, 0.44, 0.28), Color(0.38, 0.60, 0.38), rng)
			var top_sz := 0.68 + 0.24 * float(stage_i)
			_add_crossed_foliage_sprig(B_fol, (pts[3] as Vector3) - Vector3(0, top_sz * 0.30, 0), Vector3(flag_dir.x * 0.25, 1.0, flag_dir.y * 0.25), top_sz * 1.45, top_sz * 0.92, CELL_MID, Color(0.26, 0.46, 0.30), Color(0.42, 0.64, 0.40), rng)

		"twins_pocket_hearth":
			# Dwarf Pocket-Hearth (`Caloridendron nanum-geminum`, 0.45–3.1 m): copper-ribbed heat-pipe stems & velvet-black/ember radiator parasols!
			var H := float([0.45, 0.95, 1.65, 2.35, 3.10][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
			var n_pipes := 2 + stage_i
			var copper_col := Color(0.68, 0.38, 0.22)
			for pi: int in range(n_pipes):
				var pa := float(pi) / float(n_pipes) * TAU + float(rng.call("range_f", -0.28, 0.28))
				var sp_r := H * float(rng.call("range_f", 0.24, 0.48))
				var p0 := Vector3(cos(pa) * 0.06, -0.10, sin(pa) * 0.06)
				var p1 := Vector3(cos(pa) * sp_r * 0.55, H * 0.52, sin(pa) * sp_r * 0.55)
				var p2 := Vector3(cos(pa) * sp_r, H * float(rng.call("range_f", 0.82, 1.04)), sin(pa) * sp_r)
				var rb := H * 0.034 + 0.025
				_add_tapered_limb(B_wood, [p0, p1, p2], [rb * 1.2, rb * 0.75, rb * 0.42], 6, copper_col)
				# Umbrella radiator parasol of 7 velvet-black / warm-copper underside fronds!
				var n_ribs := 7
				var rad_p := (0.34 + 0.17 * float(stage_i)) * float(rng.call("range_f", 0.88, 1.14))
				for ri: int in range(n_ribs):
					var ra := pa + float(ri) / float(n_ribs) * TAU
					_add_arch_frond(B_fol, p2, ra, rad_p, rad_p * 0.56, 0.16, 0.08, CELL_SWORD, Color(0.24, 0.14, 0.10), Color(0.08, 0.07, 0.09))

		"bowl_dragons_blood":
			# Squat dense-air (`1.86 atm`) Socotran Dragon's-Blood Umbrella Tree (`Dracaena cinnabari`, 0.9–8.6 m)
			var H := float([0.90, 2.10, 4.10, 6.40, 8.50][stage_i]) * float(rng.call("range_f", 0.90, 1.10))
			var rb := H * 0.058 + 0.065 # stout dense-air trunk!
			var w_col := Color(0.68, 0.60, 0.54)
			var fork_y := H * 0.56
			_add_tapered_limb(B_wood, [Vector3(0, -0.14, 0), Vector3(0.04, fork_y * 0.5, -0.03), Vector3(0, fork_y, 0)], [rb * 1.28, rb * 0.96, rb * 0.84], 8, w_col)
			if stage_i == 0:
				for fi: int in range(9):
					_add_arch_frond(B_fol, Vector3(0, fork_y, 0), float(fi) / 9.0 * TAU, 0.52, 0.16, 0.06, 0.34, CELL_SWORD, Color(0.24, 0.38, 0.22), Color(0.32, 0.48, 0.26))
			else:
				var n_arms := 4 + stage_i * 2
				var spread := H * (0.48 + 0.06 * float(stage_i))
				for ai: int in range(n_arms):
					var aa := float(ai) / float(n_arms) * TAU + float(rng.call("range_f", -0.18, 0.18))
					var r_arm := spread * float(rng.call("range_f", 0.72, 1.04))
					var p_mid := Vector3(cos(aa) * r_arm * 0.55, lerpf(fork_y, H * 0.92, 0.55), sin(aa) * r_arm * 0.55)
					var p_tip := Vector3(cos(aa) * r_arm, H * float(rng.call("range_f", 0.88, 0.98)), sin(aa) * r_arm)
					_add_tapered_limb(B_wood, [Vector3(0, fork_y - 0.08, 0), p_mid, p_tip], [rb * 0.48, rb * 0.28, rb * 0.16], 5, w_col)
					for ri: int in range(8):
						var ra := aa + float(ri) / 8.0 * TAU
						_add_arch_frond(B_fol, p_tip, ra, 0.55 + 0.14 * float(stage_i), 0.18, 0.05, 0.38, CELL_SWORD, Color(0.20, 0.34, 0.18), Color(0.32, 0.50, 0.26))

		"bowl_bottle_tree":
			# Swollen Socotran Desert-Rose Bottle Tree (`Adenium obesum socotranum`, 0.55–4.4 m) with rose-crimson blooms!
			var H := float([0.55, 1.25, 2.20, 3.30, 4.35][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
			var belly_r := H * 0.22 + 0.09
			var w_col := Color(0.76, 0.70, 0.64)
			var pts := [
				Vector3(0, -0.12, 0),
				Vector3(0.02, H * 0.22, -0.01),
				Vector3(-0.02, H * 0.46, 0.02),
				Vector3(0.01, H * 0.68, 0.0),
			]
			var rads := [belly_r * 0.78, belly_r * 1.14, belly_r * 0.96, belly_r * 0.48]
			_add_tapered_limb(B_wood, pts, rads, 8, w_col)
			var n_stubs := 3 + stage_i
			for si: int in range(n_stubs):
				var sa := float(si) / float(n_stubs) * TAU + float(rng.call("range_f", -0.25, 0.25))
				var p_top := Vector3(cos(sa) * H * 0.24, H * float(rng.call("range_f", 0.86, 1.02)), sin(sa) * H * 0.24)
				_add_tapered_limb(B_wood, [pts[3], p_top], [belly_r * 0.28, belly_r * 0.10], 5, w_col)
				var sz := 0.34 + 0.12 * float(stage_i)
				_add_crossed_foliage_sprig(B_fol, p_top - Vector3(0, sz * 0.18, 0), Vector3(cos(sa) * 0.3, 1.0, sin(sa) * 0.3), sz * 1.15, sz * 0.85, CELL_BOTTLE_BLOOM, Color(0.82, 0.24, 0.42), Color(0.98, 0.56, 0.68), rng)

		"bowl_wadi_palm":
			# Wadi & Mantis Date-Palm (`Phoenix`, 1.2–13.8 m)
			var H := float([1.15, 3.10, 6.40, 10.20, 13.60][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
			var rb := 0.12 + H * 0.016
			var lean_a := float(rng.call("range_f", 0.0, TAU))
			var lean := H * float(rng.call("range_f", 0.05, 0.14))
			var pts := []
			var rads := []
			for k: int in range(6):
				var t := float(k) / 5.0
				var b := t * t * lean
				pts.append(Vector3(cos(lean_a) * b, -0.14 + H * 0.82 * t, sin(lean_a) * b))
				rads.append(lerpf(rb * 1.18, rb * 0.76, t))
			_add_tapered_limb(B_wood, pts, rads, 7, Color(0.70, 0.58, 0.46))
			var crown_p: Vector3 = pts[5]
			var n_fronds := 7 + stage_i * 2
			var f_len := 0.95 + H * 0.22
			for fi: int in range(n_fronds):
				var fa := float(fi) / float(n_fronds) * TAU + float(rng.call("range_f", -0.14, 0.14))
				var tier_k := float(fi % 3) * 0.5
				_add_arch_frond(B_fol, crown_p + Vector3(0, -0.08 * tier_k, 0), fa, f_len, f_len * 0.30, 0.34 + 0.12 * tier_k, 0.28, CELL_MID, Color(0.76, 0.84, 0.68), Color(0.90, 0.96, 0.78))

		"bowl_frankincense_thorn":
			# Flat-topped Thorn Acacia & Frankincense (`Boswellia`, 0.8–7.6 m)
			var H := float([0.85, 1.95, 3.65, 5.60, 7.45][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
			var rb := H * 0.028 + 0.045
			var w_col := Color(0.58, 0.48, 0.40)
			var p_fork := Vector3(0.0, H * 0.42, 0.0)
			_add_tapered_limb(B_wood, [Vector3(0, -0.12, 0), p_fork], [rb * 1.25, rb * 0.82], 6, w_col)
			var n_b := 3 + stage_i
			var spread := H * 0.68
			for bi: int in range(n_b):
				var ba := float(bi) / float(n_b) * TAU + float(rng.call("range_f", -0.25, 0.25))
				var p_end := Vector3(cos(ba) * spread * float(rng.call("range_f", 0.75, 1.05)), H * float(rng.call("range_f", 0.86, 0.98)), sin(ba) * spread * float(rng.call("range_f", 0.75, 1.05)))
				_add_tapered_limb(B_wood, [p_fork, p_fork.lerp(p_end, 0.5) + Vector3(0, H * 0.12, 0), p_end], [rb * 0.48, rb * 0.24, rb * 0.08], 5, w_col)
				var sz := 0.65 + 0.28 * float(stage_i)
				_add_crossed_foliage_sprig(B_fol, p_end - Vector3(0, sz * 0.22, 0), Vector3(0, 1, 0), sz * 1.65, sz * 0.58, CELL_TOP_MID, Color(0.32, 0.46, 0.22), Color(0.46, 0.60, 0.30), rng)

		_: # "wall_pass_furlarch"
			var H := float([0.95, 2.35, 4.90, 8.60, 12.40][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
			var rb := H * 0.026 + 0.045
			var w_col := Color(0.68, 0.56, 0.46)
			_add_tapered_limb(B_wood, [Vector3(0, -0.14, 0), Vector3(0.08, H * 0.48, -0.05), Vector3(0.16, H * 0.96, -0.10)], [rb * 1.25, rb * 0.65, rb * 0.12], 6, w_col)
			var n_tiers := 4 + stage_i * 3
			for ti: int in range(n_tiers):
				var u := 0.24 + 0.72 * (float(ti) / float(maxi(1, n_tiers - 1)))
				var ta := float(ti) * 2.399
				var rad_t := H * 0.22 * (1.15 - 0.72 * u) + 0.30
				var p_b := Vector3(0.14 * u, H * u, -0.09 * u)
				var p_t := p_b + Vector3(cos(ta) * rad_t, -0.10 * rad_t, sin(ta) * rad_t)
				_add_tapered_limb(B_wood, [p_b, p_t], [rb * 0.32, rb * 0.08], 4, w_col)
				var sz := (0.64 + 0.24 * float(stage_i)) * (1.12 - 0.38 * u)
				for frac: float in [0.42, 0.78, 1.0]:
					var sp_p := p_b.lerp(p_t, frac)
					_add_crossed_foliage_sprig(B_fol, sp_p - Vector3(0, sz * 0.32, 0), Vector3(cos(ta) * 0.18, 1.0, sin(ta) * 0.18), sz * 1.48, sz * 0.95, CELL_MID, Color(0.42, 0.56, 0.26), Color(0.78, 0.74, 0.34), rng)
			var apex_sz := 0.68 + 0.20 * float(stage_i)
			_add_crossed_foliage_sprig(B_fol, Vector3(0.16, H * 0.90, -0.10), Vector3.UP, apex_sz * 1.25, apex_sz * 1.15, CELL_MID, Color(0.46, 0.60, 0.28), Color(0.84, 0.78, 0.36), rng)

	var m_wood := RfGeo._commit_mesh(B_wood, false)
	var m_fol := RfGeo._commit_mesh(B_fol, false) if (B_fol["v"] as PackedVector3Array).size() >= 3 else null
	return [m_wood, m_fol]


# ==============================================================================
# 2. UNDERSTORY, REED, HALOPHYTE & THERMAL-SEDGE CLUSTERS
# ==============================================================================

static func _build_understory_species(sp: String, variant_i: int) -> ArrayMesh:
	var rng := KRand.Stream.new(895100 + sp.hash() % 9000 + variant_i * 61)
	var B := RfGeo._new_buf()
	match sp:
		"catch_oasis_reeds":
			# Spear-tapered 3D arching *Phragmites* reed blades & nodding golden-buff feathery seed panicles
			# (never flat-topped rectangular `CELL_FULL` walls where `card.reed` stems hit `v = 0`!)
			var n_culms := 18 + (variant_i % 3) * 4
			for i: int in range(n_culms):
				var a := float(rng.call("range_f", 0.0, TAU))
				var r := float(rng.call("range_f", 0.04, 0.84))
				var h := float(rng.call("range_f", 1.15, 2.38))
				var yaw := a + float(rng.call("range_f", -0.45, 0.45))
				var lean := float(rng.call("range_f", 0.14, 0.36))
				var w_b := float(rng.call("range_f", 0.055, 0.095))
				var V: PackedVector3Array = B["v"]
				var N: PackedVector3Array = B["n"]
				var UV0: PackedVector2Array = B["uv"]
				var C: PackedColorArray = B["c"]
				var fwd := Vector3(cos(yaw), 0.0, sin(yaw))
				var rgt := Vector3(-sin(yaw), 0.0, cos(yaw))
				var org := Vector3(cos(a) * r, -0.08, sin(a) * r)
				var c_lo := Color(0.42, 0.52, 0.28).lerp(Color(0.62, 0.64, 0.36), float(rng.call("range_f", 0.0, 1.0)))
				var c_hi := Color(0.76, 0.78, 0.48).lerp(Color(0.92, 0.86, 0.58), float(rng.call("range_f", 0.0, 1.0)))
				var segs_r := 4
				var base_r := V.size()
				for sr: int in range(segs_r + 1):
					var t := float(sr) / float(segs_r)
					var bend_r := h * lean * (t * t)
					var py := h * (t - 0.07 * t * t * t)
					var w_here := w_b * (1.0 - pow(t, 1.45))
					var ctr := org + fwd * bend_r + Vector3(0.0, py, 0.0)
					var nrm := (-fwd * 0.25 + Vector3.UP * 0.96).normalized()
					var col_r := c_lo.lerp(c_hi, t)
					var v_uv := 0.94 - 0.56 * t
					V.append(ctr - rgt * (w_here * 0.5)); N.append(nrm); UV0.append(Vector2(0.42, v_uv)); C.append(col_r)
					V.append(ctr + rgt * (w_here * 0.5)); N.append(nrm); UV0.append(Vector2(0.58, v_uv)); C.append(col_r)
				for sr2: int in range(segs_r):
					var idx0 := base_r + sr2 * 2
					RfGeo._tri(B, idx0, idx0 + 1, idx0 + 3, Vector3.UP)
					RfGeo._tri(B, idx0, idx0 + 3, idx0 + 2, Vector3.UP)
				# Nodding golden-tan feathery seed panicle at every 3rd tall culm apex
				if i % 3 == 0 and h > 1.55:
					var tip_p := org + fwd * (h * lean) + Vector3(0.0, h * 0.93, 0.0)
					var pl_len := float(rng.call("range_f", 0.26, 0.42))
					_add_arch_frond(B, tip_p, yaw, pl_len, pl_len * 0.42, 0.22, 0.26, CELL_TOP_MID, Color(0.86, 0.78, 0.54), Color(0.96, 0.90, 0.70))
		"catch_soda_halophytes", "bowl_pan_glasswort":
			var is_bowl := (sp == "bowl_pan_glasswort")
			var n := 5 + (variant_i % 3) * 2
			for i: int in range(n):
				var a := float(rng.call("range_f", 0.0, TAU))
				var r := float(rng.call("range_f", 0.08, 0.95))
				var h := float(rng.call("range_f", 0.32, 0.78))
				var c0 := Color(0.86, 0.42, 0.38) if (is_bowl or i % 2 == 0) else Color(0.78, 0.82, 0.74)
				var c1 := Color(0.96, 0.62, 0.46) if (is_bowl or i % 2 == 0) else Color(0.88, 0.90, 0.82)
				_add_crossed_foliage_sprig(B, Vector3(cos(a) * r, -0.05, sin(a) * r), Vector3(0, 1, 0), h * 1.25, h, CELL_MID, c0, c1, rng)
		"twins_bobbysock_turf":
			# Silica-white root-cuffed bobby-sock thermal sedge (`biomes/twins/PLAN.md` §5.1)!
			var n := 8
			for i: int in range(n):
				var a := float(rng.call("range_f", 0.0, TAU))
				var r := float(rng.call("range_f", 0.06, 0.88))
				var h := float(rng.call("range_f", 0.36, 0.72))
				_add_crossed_foliage_sprig(B, Vector3(cos(a) * r, -0.04, sin(a) * r), Vector3(cos(a) * 0.15, 1.0, sin(a) * 0.15), h * 1.15, h, CELL_SEDGE, Color(0.86, 0.88, 0.84), Color(0.28, 0.58, 0.26), rng)
		"twins_skylight_ferns":
			# Fumarole-fern rosettes around warm lava-tube skylights & portals
			var n_f := 7
			for fi: int in range(n_f):
				var fa := float(fi) / float(n_f) * TAU + float(rng.call("range_f", -0.2, 0.2))
				var fl := float(rng.call("range_f", 0.45, 0.82))
				_add_arch_frond(B, Vector3(0.0, 0.02, 0.0), fa, fl, fl * 0.44, 0.18, 0.28, CELL_FERN, Color(0.18, 0.42, 0.20), Color(0.36, 0.66, 0.30))
		"bowl_steppe_bunchgrass":
			var n_b := 7
			for bi: int in range(n_b):
				var ba := float(rng.call("range_f", 0.0, TAU))
				var br := float(rng.call("range_f", 0.05, 0.92))
				var bh := float(rng.call("range_f", 0.45, 0.95))
				_add_crossed_foliage_sprig(B, Vector3(cos(ba) * br, -0.05, sin(ba) * br), Vector3(0, 1, 0), bh * 0.92, bh, CELL_MID, Color(0.58, 0.54, 0.32), Color(0.78, 0.72, 0.46), rng)
		_: # "wall_alpine_goldroot"
			var n_g := 6
			for gi: int in range(n_g):
				var ga := float(rng.call("range_f", 0.0, TAU))
				var gr := float(rng.call("range_f", 0.06, 0.76))
				var gh := float(rng.call("range_f", 0.24, 0.52))
				_add_crossed_foliage_sprig(B, Vector3(cos(ga) * gr, -0.04, sin(ga) * gr), Vector3(0, 1, 0), gh * 1.25, gh, CELL_FORB, Color(0.32, 0.48, 0.24), Color(0.92, 0.76, 0.22), rng)
	return RfGeo._commit_mesh(B, false)


# ==============================================================================
# 3. PROTOTYPE REGISTRY & 1K PBR MATERIAL BINDING
# ==============================================================================

static func build_prototypes(out_woody: Dictionary, out_under: Dictionary) -> void:
	out_woody.clear()
	out_under.clear()
	for sp: String in WOODY_SPECIES:
		var stage_map := {}
		for si: int in range(STAGES.size()):
			var st_nm: String = STAGES[si]
			var vars_arr := []
			for vi: int in range(2):
				vars_arr.append(_build_woody_species(sp, si, vi))
			stage_map[st_nm] = vars_arr
		out_woody[sp] = stage_map
	for usp: String in UNDERSTORY_SPECIES:
		var uvars := []
		for uvi: int in range(3):
			uvars.append(_build_understory_species(usp, uvi))
		out_under[usp] = uvars


static func _make_bark_mat(lib_dir: String, folder: String, desat: float, tex_cache: Dictionary, wind_a := 0.06) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = KratorBiome.BARK
	sm.set_shader_parameter("colour", Color.WHITE)
	sm.set_shader_parameter("srgb_vcol", false)
	sm.set_shader_parameter("desat_gain", desat)
	sm.set_shader_parameter("wind_a", wind_a)
	sm.set_shader_parameter("dream_k", 0.12)
	var at := RfGeo._tex(lib_dir + folder + "/albedo.jpg", "albedo", tex_cache)
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
	var nt := RfGeo._tex(lib_dir + folder + "/normal.jpg", "normal", tex_cache)
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", 1.24)
	var rt := RfGeo._tex(lib_dir + folder + "/roughness.png", "data", tex_cache)
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", 0.16)
	return sm


static func _make_foliage_mat(lib_dir: String, folder: String, desat: float, tex_cache: Dictionary,
		alpha_cut := 0.34, wind_a := 0.24) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = KratorBiome.FOLIAGE
	sm.set_shader_parameter("colour", Color.WHITE)
	sm.set_shader_parameter("srgb_vcol", false)
	sm.set_shader_parameter("desat_gain", desat)
	sm.set_shader_parameter("alpha_test", alpha_cut)
	sm.set_shader_parameter("wind_a", wind_a)
	sm.set_shader_parameter("back_light", 0.46)
	sm.set_shader_parameter("dream_k", 0.12)
	var at_path := lib_dir + folder + "/albedo.png"
	if not FileAccess.file_exists(at_path):
		at_path = lib_dir + folder + "/albedo.jpg"
	var at := RfGeo._tex(at_path, "albedo", tex_cache)
	if at != null:
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
	var op_path := lib_dir + folder + "/opacity.png"
	if FileAccess.file_exists(op_path):
		var ot := RfGeo._tex(op_path, "data", tex_cache)
		if ot != null:
			sm.set_shader_parameter("opacity_tex", ot)
			sm.set_shader_parameter("has_opacity", true)
	var nt := RfGeo._tex(lib_dir + folder + "/normal.jpg", "normal", tex_cache)
	if nt != null:
		sm.set_shader_parameter("normal_tex", nt)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", 0.92)
	var rt := RfGeo._tex(lib_dir + folder + "/roughness.png", "data", tex_cache)
	if rt != null:
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", 0.14)
	return sm


static func build_materials(repo_root: String, tex_cache: Dictionary) -> Dictionary:
	var lib := repo_root.trim_suffix("/") + "/core/materials/library/"
	return {
		"wood": {
			"catch_euphrates_poplar": _make_bark_mat(lib, "bark.poplar.euphrates", 1.72, tex_cache),
			"catch_dead_poplar":      _make_bark_mat(lib, "wood.silver", 1.74, tex_cache, 0.02),
			"catch_tamarisk_nebkha":  _make_bark_mat(lib, "bark.saxaul", 1.72, tex_cache),
			"catch_saxaul_shrub":     _make_bark_mat(lib, "bark.saxaul", 1.72, tex_cache),
			"twins_agate_krummholz":  _make_bark_mat(lib, "bark.larch", 1.74, tex_cache, 0.04),
			"twins_pocket_hearth":    _make_bark_mat(lib, "bark.dragon", 1.78, tex_cache, 0.03),
			"bowl_dragons_blood":     _make_bark_mat(lib, "bark.dragon", 1.72, tex_cache, 0.04),
			"bowl_bottle_tree":       _make_bark_mat(lib, "bark.boojum", 1.72, tex_cache, 0.03),
			"bowl_wadi_palm":         _make_bark_mat(lib, "bark.palm", 1.72, tex_cache, 0.08),
			"bowl_frankincense_thorn":_make_bark_mat(lib, "bark.mesquite", 1.74, tex_cache, 0.05),
			"wall_pass_furlarch":     _make_bark_mat(lib, "bark.larch", 1.72, tex_cache, 0.05),
		},
		"fol": {
			"catch_euphrates_poplar": _make_foliage_mat(lib, "card.poplar.euphrates", 0.0, tex_cache),
			"catch_dead_poplar":      null,
			"catch_tamarisk_nebkha":  _make_foliage_mat(lib, "card.tamarisk", 0.0, tex_cache),
			"catch_saxaul_shrub":     _make_foliage_mat(lib, "card.saltbush", 0.0, tex_cache),
			"twins_agate_krummholz":  _make_foliage_mat(lib, "card.larch", 1.72, tex_cache),
			"twins_pocket_hearth":    _make_foliage_mat(lib, "card.sword", 1.80, tex_cache, 0.30, 0.12),
			"bowl_dragons_blood":     _make_foliage_mat(lib, "card.sword", 1.74, tex_cache, 0.32, 0.14),
			"bowl_bottle_tree":       _make_foliage_mat(lib, "card.flower.bloom", 1.76, tex_cache),
			"bowl_wadi_palm":         _make_foliage_mat(lib, "card.palm", 0.0, tex_cache, 0.32, 0.30),
			"bowl_frankincense_thorn":_make_foliage_mat(lib, "card.acacia", 1.72, tex_cache),
			"wall_pass_furlarch":     _make_foliage_mat(lib, "card.larch", 1.72, tex_cache),
		},
		"under": {
			"catch_oasis_reeds":      _make_foliage_mat(lib, "card.reed", 0.0, tex_cache, 0.30, 0.34),
			"catch_soda_halophytes":  _make_foliage_mat(lib, "card.brinelamp", 0.0, tex_cache, 0.32, 0.14),
			"twins_bobbysock_turf":   _make_foliage_mat(lib, "card.sedge.fen", 1.74, tex_cache, 0.30, 0.24),
			"twins_skylight_ferns":   _make_foliage_mat(lib, "card.fern.green", 1.74, tex_cache, 0.32, 0.20),
			"bowl_pan_glasswort":     _make_foliage_mat(lib, "card.brinelamp", 0.0, tex_cache, 0.32, 0.12),
			"bowl_steppe_bunchgrass": _make_foliage_mat(lib, "card.stipa", 1.74, tex_cache, 0.28, 0.32),
			"wall_alpine_goldroot":   _make_foliage_mat(lib, "card.flower.bloom.highland", 0.0, tex_cache, 0.32, 0.18),
		},
	}


static func dress_materials(flat_protos: Dictionary, repo_root: String, tex_cache: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var mats := build_materials(repo_root, tex_cache)
	var wood_mats: Dictionary = mats["wood"]
	var fol_mats: Dictionary = mats["fol"]
	var under_mats: Dictionary = mats["under"]
	flat_protos.clear()
	for sp: String in WOODY_SPECIES:
		for si: int in range(STAGES.size()):
			var st_nm: String = STAGES[si]
			var pair: Array = _build_woody_species(sp, si, si % 2)
			var mw := pair[0] as ArrayMesh
			var mf := pair[1] as ArrayMesh if pair.size() > 1 else null
			var comb := ArrayMesh.new()
			if mw != null and mw.get_surface_count() > 0:
				comb.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mw.surface_get_arrays(0))
				if wood_mats.get(sp) != null:
					comb.surface_set_material(comb.get_surface_count() - 1, wood_mats[sp] as Material)
			if mf != null and mf.get_surface_count() > 0:
				comb.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mf.surface_get_arrays(0))
				if fol_mats.get(sp) != null:
					comb.surface_set_material(comb.get_surface_count() - 1, fol_mats[sp] as Material)
			flat_protos[sp + ":" + st_nm] = comb
	for usp: String in UNDERSTORY_SPECIES:
		for si2: int in range(STAGES.size()):
			var st_nm2: String = STAGES[si2]
			var um := _build_understory_species(usp, si2 % 3)
			var ucomb := ArrayMesh.new()
			if um != null and um.get_surface_count() > 0:
				ucomb.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, um.surface_get_arrays(0))
				if under_mats.get(usp) != null:
					ucomb.surface_set_material(0, under_mats[usp] as Material)
			flat_protos[usp + ":" + st_nm2] = ucomb
	if allow_lplant:
		var lp_ctb := KLPlantSwap.wanted("ctb")
		if not lp_ctb.is_empty():
			KLPlantSwap.swap_stage_meshes(flat_protos, lp_ctb, "ctb", 7)
	return mats
