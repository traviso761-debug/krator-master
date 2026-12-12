extends RefCounted
## RIFT RIM THREE-SUBBIOME DIVERSIFICATION & 5-STAGE FLORA (`godot/riftrim/rr_rim_flora.gd`).
## Synthesises the three visually & ecologically distinct Rift Rim worlds (`biomes/riftrim/PLAN.md` §3,
## `biomes/riftrim/src/50-biome-riftrim-species.js`, `src/55-biome-riftrim-trees.js`, `src/60-biome-riftrim-floor.js`)
## onto their exact 1K PBR Material Library sheets:
##
## 1. NORTH RIFT RIM — "THE GLASS RIM" (`rim = "north"`, stations `lakes`, `hearths`; 0.97–1.00 atm, Dsc +1..+2 °C):
##    Vertical translucent glass columns over still teal-violet algal lakes; water-filled tissues lit from inside:
##      - `frost_frill`          (25–38 m 10-fluted teal-to-violet iridescent glass column, ascending whorls of backlit
##                                translucent `card.fin.glass` ice-cyan fins, and glowing violet summer summit bud)
##      - `bell_fir`             (12–22 m pale lenticel `bark.birch` trunk forking 2–3x, suspending 3D pleated inverted
##                                `card.bellfir` blue-green needle umbrellas — open summer bells & winter seed-bells)
##      - `rim_beard_araucaria`  (14–23 m subalpine lake-grove puzzle-conifer with whorled teal scale-limbs, silver
##                                `card.beard` lake-mist strands, and violet-teal cone clusters)
##      + North-Rim Understory & Shallows:
##      - `rr_glass_cane`        (3–6 m jointed translucent water-filled crystal canes with emerald nodal rings & cold
##                                teal-violet stromatolite `algal_dome` bioherms in lake shallows)
##      - `rr_lenswort_mat`      (*Lithops*/*Fenestraria* fat jade window-leaves topped by glossy clear optical lenses)
##      - `rr_starberry_heath_n` (`card.starberry` shrubs with 3D teal-to-violet star-berries + teal-orange `card.heath`)
##
## 2. SOUTH RIFT RIM — "THE BLACK RIM" (`rim = "south"`, stations `barrens`, `pass`; 0.58–0.88 atm, ET -4..-23 °C):
##    Low heat-drinking black-violet carpets, wind-vaned rust sails, and lone night-glowing beacons on bare black rock:
##      - `lantern_lobelia`      (0.9 m -> 5.4 m Afroalpine spire of hairy silver-violet `card.lobelia.lantern` bracts
##                                housing a 3D translucent ice-blue bioluminescent lantern core that glows at night!)
##      - `rimroot_pagoda`       (0.6 m -> 3.4 m *Rheum nobile* translucent bone-ivory glasshouse bract pagoda lit warm
##                                from inside, sheltering broad magenta-veined `card.rheumleaf` medicinal leaves)
##      - `black_krummholz_pine` (0.7 m -> 4.2 m wind-sheared subnival peak-pine & giant-groundsel krummholz flagged low
##                                along the rim gale with dark heat-absorbing bark & silver-furred black-teal rosettes)
##      + South-Rim Understory (Heliotropic & Wind-Vaned!):
##      - `rr_sun_rosette`       (1.1–2.1 m fleshy furred black-violet 3D + `card.sunrosette` rosettes, all tilted in
##                                unison toward the sun across the plateau!)
##      - `rr_sailwort`          (1.0–2.2 m thin backlit rust-crimson `card.fin.membrane` parchment wing-sails on pivot
##                                stalks, all aligned edge-on to the rim wind!)
##      - `rr_cushion_anemone_s` (Dense dark bolsters crowned with vivid crimson `card.cushion.anemone` sprays, paired
##                                with rust-magenta `card.heath` and bone-white `card.cladonia` reindeer lichen)
##
## 3. WEST RIFT HIGHLAND — "THE VEILED RIM" (`rim = "west"`, stations `escarpment`, `gorge`; 1.32–1.54 atm, +15..+22 °C):
##    Hung & patched orographic cloud-belt: copper-gold veil threads, water-filled mist cups, autumn violet-gold lobe
##    larches, and Dalab's planted SW-lowland / S-highland patchwork:
##      - `mist_frill`           (8–16 m leaning copper-bronze 8-fluted column with furred copper-teal `card.fin.glass`
##                                whorls, `card.fogcomber` fog-drip strands, and 2–4 m copper-gold `veil_thread` curtains)
##      - `lobe_larch`           (10–21 m stringy plum `bark.ragbark` bole forking into crooked limbs with `card.lobelarch`
##                                foliage pads — built in BOTH lush summer moss-green AND vivid autumn violet-and-gold!)
##      - `dalab_cork_cedar`     (9–19 m Dalab-introduced `bark.cork` oak & tier-cedar patchwork with harvested raw
##                                cinnamon-copper lower cork bark, spreading lowland green crowns & copper veil wisps)
##      + West-Rim Understory:
##      - `rr_mist_cup`          (0.55–1.05 m olive-copper ground-bromeliad tank rosettes + `card.mistcup` holding an
##                                actual glinting clear water pool disc inside every cup heart!)
##      - `rr_moor_sponge_veil`  (Copper-green `ground.sphagnum` peat bolsters, white `card.cottongrass`, gold-magenta
##                                `card.heath`, and copper tors streaming golden `veil_thread`)
##      - `rr_dalab_aloe_crop`   (Fibonacci-spiraled Dalab `spiral_aloe` rosettes & golden `card.crop.grainhead` tufts)

const KRand := preload("res://tests/rand/krand.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const NORTH_TREE_SPECIES := ["frost_frill", "bell_fir", "rim_beard_araucaria"]
const SOUTH_TREE_SPECIES := ["lantern_lobelia", "rimroot_pagoda", "black_krummholz_pine"]
const WEST_TREE_SPECIES := ["mist_frill", "lobe_larch", "dalab_cork_cedar"]

const TREE_SPECIES := [
	"frost_frill", "bell_fir", "rim_beard_araucaria",
	"lantern_lobelia", "rimroot_pagoda", "black_krummholz_pine",
	"mist_frill", "lobe_larch", "dalab_cork_cedar",
]

const NORTH_UG_SPECIES := ["rr_glass_cane", "rr_lenswort_mat", "rr_starberry_heath_n"]
const SOUTH_UG_SPECIES := ["rr_sun_rosette", "rr_sailwort", "rr_cushion_anemone_s"]
const WEST_UG_SPECIES := ["rr_mist_cup", "rr_moor_sponge_veil", "rr_dalab_aloe_crop"]

# Exact atlas cell rects from `biomes/riftrim/materials.json` (`Rect2(x0, y0, x1-x0, y1-y0)`)
const CELL_FIN_FROST := Rect2(0.3373, 0.0040, 0.3254, 0.3253)
const CELL_FIN_MIST := Rect2(0.0040, 0.3373, 0.3253, 0.3254)
const CELL_DRIP := Rect2(0.3700, 0.0220, 0.2600, 0.2350)
const CELL_VEIL := Rect2(0.3373, 0.3373, 0.3254, 0.3254)
const CELL_BELL_OPEN := Rect2(0.3373, 0.0040, 0.3254, 0.3253)
const CELL_BELL_SHUT := Rect2(0.3373, 0.6707, 0.3254, 0.3253)
const CELL_LOBE_SUM := Rect2(0.3670, 0.0000, 0.2580, 0.3230)
const CELL_LOBE_AUT := Rect2(0.3650, 0.6610, 0.2600, 0.3210)
const CELL_LANTERN := Rect2(0.3373, 0.3373, 0.3254, 0.3254)
const CELL_SAIL := Rect2(0.3373, 0.3373, 0.3254, 0.3254)
const CELL_ROSETTE := Rect2(0.3373, 0.3373, 0.3254, 0.3254)
const CELL_RHEUM := Rect2(0.3373, 0.3373, 0.3254, 0.3254)
const CELL_ANEMONE := Rect2(0.0040, 0.0040, 0.3253, 0.3253)
const CELL_MISTCUP := Rect2(0.3373, 0.0040, 0.3254, 0.3253)
const CELL_HEATH := Rect2(0.3373, 0.3373, 0.3254, 0.3254)
const CELL_BERRY := Rect2(0.3373, 0.3373, 0.3254, 0.3254)
const CELL_COTTON := Rect2(0.3373, 0.0040, 0.3254, 0.3253)
const CELL_CLAD := Rect2(0.3373, 0.3373, 0.3254, 0.3254)
const CELL_CROP := Rect2(0.3373, 0.3373, 0.3254, 0.3254)
const CELL_FULL := Rect2(0.03, 0.03, 0.94, 0.94)


# ==============================================================================
# 1. NORTH RIM — "THE GLASS RIM" BUILDERS (5 STAGES EACH)
# ==============================================================================

## N1. Frost Frill (`frost_frill`): 25–38 m ribbed teal-glass spire lit from inside + violet summit bud.
static func _build_frost_frill(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(410100 + stage_i * 97 + variant_i * 31 + (0 if hero_lod else 500))
	var H_band := float([2.4, 7.5, 16.5, 28.0, 36.5][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H_band * lerpf(0.038, 0.025, float(stage_i) / 4.0)
	var crown_r := H_band * 0.12 + 0.55

	var B_col := RfGeo._new_buf()
	var B_fin := RfGeo._new_buf()
	var B_bud := RfGeo._new_buf()

	var lean_a := float(rng.call("range_f", 0.0, TAU))
	var lean := float(rng.call("range_f", 0.004, 0.018))
	var n_rings := 9 if hero_lod else 6
	var pts := []
	var rads := []
	var cols := []
	for k in range(n_rings + 1):
		var u := float(k) / float(n_rings)
		var off := lean * H_band * u * u
		pts.append(Vector3(cos(lean_a) * off, -0.25 + (H_band + 0.25) * u, sin(lean_a) * off))
		var r_u := maxf(0.04, lerpf(rb, rb * 0.20, pow(u, 0.88)) * (1.26 if u < 0.06 else 1.0))
		rads.append(r_u)
		cols.append(Color(0.20, 0.48, 0.50).lerp(Color(0.32, 0.68, 0.70), u))
	RfGeo._add_tube(B_col, pts, rads, cols, 12 if hero_lod else 8, 2.5, 0.38, 1.0, 0.45, float(variant_i), 10, 0.09, true)

	# Ascending spiral whorls of stiff translucent ice-cyan glass fins (`card.fin.glass`)
	var n_whorls := int([4, 9, 15, 22, 28][stage_i])
	if not hero_lod:
		n_whorls = maxi(4, int(n_whorls * 0.62))
	for wi in n_whorls:
		var u := lerpf(0.12, 0.95, float(wi) / float(maxi(1, n_whorls - 1)))
		var idx_f := clampf(u * float(n_rings), 0.0, float(n_rings - 0.001))
		var i0 := int(floor(idx_f))
		var ft := idx_f - float(i0)
		var p: Vector3 = (pts[i0] as Vector3).lerp(pts[i0 + 1] as Vector3, ft)
		var pr := lerpf(float(rads[i0]), float(rads[i0 + 1]), ft)
		var n_fins := (6 if hero_lod else 4) if stage_i >= 2 else 4
		var a0 := float(wi) * 1.15 + float(rng.call("range_f", -0.15, 0.15))
		var fin_l := (crown_r * pow(1.0 - u, 0.72) + 0.45) * float(rng.call("range_f", 0.88, 1.12))
		for fi in n_fins:
			var a := a0 + float(fi) / float(n_fins) * TAU
			var el := lerpf(0.45, 0.98, u)
			var dir := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el)).normalized()
			var base_p := p + Vector3(cos(a), 0.0, sin(a)) * (pr * 0.76)
			var c_base := Color(0.46, 0.86, 0.88).lerp(Color(0.68, 0.96, 0.98), u)
			var c_tip := Color(0.76, 0.98, 1.0).lerp(Color(0.78, 0.66, 0.98), u * 0.45)
			RfGeo._add_curved_card(B_fin, base_p, dir, Vector3.UP, fin_l, fin_l * 0.92, -fin_l * 0.06, CELL_FIN_FROST, c_base, c_tip, true)

	# Glowing violet summer summit bud
	var tip_p: Vector3 = pts[n_rings]
	var bud_r := clampf(rb * 0.85, 0.12, 0.52)
	RfGeo._add_ellipsoid(B_bud, tip_p + Vector3(0.0, bud_r * 1.1, 0.0), Vector3(bud_r, bud_r * 2.3, bud_r),
		Color(0.74, 0.46, 0.98), Color(0.46, 0.24, 0.72), 10, 7, 0.35, float(variant_i), 8, 0.10)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_col, true), "frost_glass_bark"],
		[RfGeo._commit_mesh(B_fin, false), "card_frost_fin"],
		[RfGeo._commit_mesh(B_bud, true), "violet_glass_bud"],
	])


## N2. Bell Fir (`bell_fir`): 2–3x forked pale birch-lenticel trunk suspending pleated blue-green needle bells.
static func _build_bell_fir(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(410900 + stage_i * 89 + variant_i * 37 + (0 if hero_lod else 500))
	var H := float([1.6, 4.8, 9.8, 15.8, 20.8][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H * 0.028 + 0.05
	var closed_winter := (variant_i % 3 == 2) # 1 in 3 carries winter seed-closed bells (and used on `hearths`!)

	var B_wood := RfGeo._new_buf()
	var B_cap := RfGeo._new_buf()
	var B_under := RfGeo._new_buf()
	var B_bell := RfGeo._new_buf()

	var fork_y := H * float(rng.call("range_f", 0.40, 0.52))
	var p0 := Vector3(0.0, -0.22, 0.0)
	var p1 := Vector3(float(rng.call("range_f", -0.15, 0.15)), fork_y * 0.55, float(rng.call("range_f", -0.15, 0.15)))
	var p2 := Vector3(p1.x * 1.5, fork_y, p1.z * 1.5)
	var b_col0 := Color(0.76, 0.75, 0.70)
	var b_col1 := Color(0.84, 0.82, 0.77)
	RfGeo._add_tube(B_wood, [p0, p1, p2], [rb * 1.22, rb * 0.88, rb * 0.70], [b_col0, b_col1, b_col1],
		9 if hero_lod else 6, 1.6, 0.42, 1.0, 0.65, float(variant_i))

	var tips: Array = []
	if stage_i == 0:
		tips.append(p2 + Vector3(0.0, H - fork_y, 0.0))
		RfGeo._add_tube(B_wood, [p2, tips[0]], [rb * 0.70, rb * 0.35], [b_col1, b_col1], 6, 1.0, 0.5, 0.7, 0.4, 0.0)
	else:
		var n_b1 := 2 if stage_i == 1 else (2 + (variant_i % 2))
		var a0 := float(rng.call("range_f", 0.0, TAU))
		for i in n_b1:
			var a := a0 + float(i) / float(n_b1) * TAU + float(rng.call("range_f", -0.22, 0.22))
			var el := float(rng.call("range_f", 0.78, 1.06))
			var l1 := (H - fork_y) * (0.85 if stage_i == 1 else 0.54)
			var dir1 := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el)).normalized()
			var mid1 := p2 + dir1 * (l1 * 0.52) + Vector3(0.0, 0.12, 0.0)
			var end1 := p2 + dir1 * l1
			RfGeo._add_tube(B_wood, [p2 - dir1 * 0.10, mid1, end1], [rb * 0.62, rb * 0.46, rb * 0.34],
				[b_col1, b_col1, b_col0], 7 if hero_lod else 5, 1.2, 0.45, 0.65, 0.40, float(i))
			if stage_i >= 2:
				var n_b2 := 2 if stage_i < 4 else (2 + (i % 2))
				for j in n_b2:
					var a2 := a + (float(j) - 0.5 * float(n_b2 - 1)) * 1.15 + float(rng.call("range_f", -0.2, 0.2))
					var el2 := float(rng.call("range_f", 0.85, 1.18))
					var l2 := (H - fork_y) * float(rng.call("range_f", 0.38, 0.52))
					var dir2 := Vector3(cos(a2) * cos(el2), sin(el2), sin(a2) * cos(el2)).normalized()
					var end2 := end1 + dir2 * l2
					RfGeo._add_tube(B_wood, [end1 - dir2 * 0.08, end1 + dir2 * (l2 * 0.5), end2],
						[rb * 0.34, rb * 0.24, rb * 0.15], [b_col1, b_col0, b_col0], 6 if hero_lod else 4, 1.0, 0.5, 0.45, 0.25, float(j))
					tips.append(end2)
			else:
				tips.append(end1)

	var cell_b := CELL_BELL_SHUT if closed_winter else CELL_BELL_OPEN
	for tp_v: Variant in tips:
		var tp: Vector3 = tp_v
		var bh := clampf(H * 0.14 * float(rng.call("range_f", 0.88, 1.16)), 0.52, 2.45)
		var bw := bh * (0.48 if closed_winter else 0.72)
		# Conical pagodal blue-teal conifer needle whorls crowning each branch tip above its hanging winter seed-bell!
		RfGeo._add_crown_cluster(B_bell, tp + Vector3(0.0, bh * 0.55, 0.0), bw * 1.18, bh * 0.65,
			6 if hero_lod else 4, rng, cell_b, Color(0.16, 0.44, 0.46), Color(0.36, 0.74, 0.72))
		RfGeo._add_parasol_cap(B_cap, B_under, tp + Vector3(0.0, bh * 0.12, 0.0), Vector3.UP,
			bw * 0.48, bh * 0.36, bh * 0.42, Color(0.20, 0.48, 0.50), Color(0.34, 0.68, 0.66),
			Color(0.14, 0.34, 0.38), Color(0.26, 0.56, 0.56), 14 if hero_lod else 9, 4, 12, 0.09, 0.42, 0.0)
		RfGeo._add_hanging_veil(B_bell, tp + Vector3(0.0, bh * 0.14, 0.0), bh * 1.15, bw * 0.95,
			float(rng.call("range_f", 0.0, TAU)), cell_b, Color(0.26, 0.60, 0.62), Color(0.46, 0.82, 0.78), true)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_wood, true), "birch_bell_bark"],
		[RfGeo._commit_mesh(B_cap, true), "pleated_bell_shell"],
		[RfGeo._commit_mesh(B_under, true), "pleated_bell_shell"],
		[RfGeo._commit_mesh(B_bell, false), "card_bell_needle"],
	])


## N3. North-Rim Beard-Cedar & Monkey-Puzzle Kin (`rim_beard_araucaria`): lake-grove conifer with silver mist beards.
static func _build_rim_beard_araucaria(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(411700 + stage_i * 83 + variant_i * 41 + (0 if hero_lod else 500))
	var H := float([1.8, 5.2, 10.6, 16.8, 22.5][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H * 0.030 + 0.05

	var B_wood := RfGeo._new_buf()
	var B_fol := RfGeo._new_buf()
	var B_beard := RfGeo._new_buf()

	var p0 := Vector3(0.0, -0.22, 0.0)
	var p1 := Vector3(float(rng.call("range_f", -0.2, 0.2)), H * 0.5, float(rng.call("range_f", -0.2, 0.2)))
	var p2 := Vector3(p1.x * 1.4, H, p1.z * 1.4)
	var bc := Color(0.36, 0.40, 0.42)
	RfGeo._add_tube(B_wood, [p0, p1, p2], [rb * 1.25, rb * 0.72, rb * 0.14], [bc, bc, bc * 1.15],
		8 if hero_lod else 6, 1.8, 0.40, 1.0, 0.45, float(variant_i))

	var n_tiers := int([2, 3, 5, 7, 8][stage_i])
	for ti in n_tiers:
		var u := lerpf(0.34, 0.96, float(ti) / float(maxi(1, n_tiers - 1)))
		var ty := H * u
		var tr := H * 0.24 * (1.12 - 0.55 * u) + 0.45
		var n_arms := 4 if stage_i < 2 else 5
		var a0 := float(ti) * 0.95
		for ai in n_arms:
			var a := a0 + float(ai) / float(n_arms) * TAU
			var b_end := Vector3(cos(a) * tr, ty + tr * 0.18, sin(a) * tr)
			var b_mid := Vector3(cos(a) * tr * 0.52, ty - tr * 0.06, sin(a) * tr * 0.52)
			RfGeo._add_tube(B_wood, [Vector3(0.0, ty, 0.0), b_mid, b_end], [rb * 0.36, rb * 0.22, 0.04],
				[bc, bc, bc], 5, 1.0, 0.5, 0.65, 0.25, float(ai))
			RfGeo._add_crown_cluster(B_fol, b_end, clampf(tr * 0.46, 0.45, 1.85), clampf(tr * 0.24, 0.28, 0.95),
				5 if hero_lod else 3, rng, CELL_FULL, Color(0.18, 0.46, 0.48), Color(0.36, 0.74, 0.72))
			if stage_i >= 2 and hero_lod and (ai % 2 == 0):
				RfGeo._add_hanging_veil(B_beard, b_mid + Vector3(0.0, 0.05, 0.0), clampf(H * 0.11, 0.7, 2.1), 0.40, a, CELL_VEIL,
					Color(0.66, 0.84, 0.86), Color(0.48, 0.72, 0.78), false)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_wood, true), "juniper_rim_bark"],
		[RfGeo._commit_mesh(B_fol, false), "card_rim_pine"],
		[RfGeo._commit_mesh(B_beard, false), "card_veil_thread"],
	])


# ==============================================================================
# 2. SOUTH RIM — "THE BLACK RIM" BUILDERS (5 STAGES EACH)
# ==============================================================================

## S1. Lantern Lobelia (`lantern_lobelia`): 0.9..5.4 m hairy silver-violet bract spire with night-glowing ice-blue core!
static func _build_lantern_lobelia(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(420100 + stage_i * 97 + variant_i * 29 + (0 if hero_lod else 500))
	var H := float([0.85, 1.75, 2.85, 4.10, 5.35][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := clampf(H * 0.068, 0.09, 0.34)

	var B_stalk := RfGeo._new_buf()
	var B_bract := RfGeo._new_buf()
	var B_glow := RfGeo._new_buf()

	# Basal furred dark-silver rosette skirt + thick insulating pith stalk
	var n_base_leaves := 10 if hero_lod else 7
	for li in n_base_leaves:
		var a := float(li) / float(n_base_leaves) * TAU
		var l_len := clampf(rb * 3.4, 0.36, 1.15)
		var dir := Vector3(cos(a) * 0.92, 0.38, sin(a) * 0.92).normalized()
		RfGeo._add_curved_card(B_bract, Vector3(cos(a) * rb * 0.5, 0.06, sin(a) * rb * 0.5), dir, Vector3.UP,
			l_len, l_len * 0.52, l_len * 0.24, CELL_LANTERN, Color(0.28, 0.24, 0.36), Color(0.66, 0.72, 0.82), true)

	RfGeo._add_tube(B_stalk,
		[Vector3(0.0, -0.15, 0.0), Vector3(0.0, H * 0.42, 0.0), Vector3(0.0, H * 0.94, 0.0)],
		[rb * 1.15, rb * 0.92, rb * 0.22],
		[Color(0.24, 0.22, 0.30), Color(0.54, 0.60, 0.70), Color(0.70, 0.78, 0.88)],
		9 if hero_lod else 6, 1.4, 0.6, 1.0, 0.55, float(variant_i), 8, 0.06, true)

	# Dense overlapping bract spire (`card.lobelia.lantern`) + crossed full-height lantern silhouette
	for ci in (3 if hero_lod else 2):
		var cyaw := float(ci) * (PI / 3.0) + float(variant_i) * 0.4
		RfGeo._add_curved_card(B_bract, Vector3(0.0, H * 0.10, 0.0), Vector3.UP, Vector3(cos(cyaw), 0.0, sin(cyaw)),
			H * 0.92, H * 0.44, 0.0, CELL_LANTERN, Color(0.58, 0.66, 0.76), Color(0.80, 0.88, 0.96), true)

	# Internal 3D translucent ice-blue bioluminescent lantern core (`0x7ab8ff`, glows on cold nights!)
	if stage_i >= 1:
		RfGeo._add_tube(B_glow,
			[Vector3(0.0, H * 0.22, 0.0), Vector3(0.0, H * 0.56, 0.0), Vector3(0.0, H * 0.86, 0.0)],
			[rb * 0.68, rb * 0.82, rb * 0.26],
			[Color(0.36, 0.68, 1.0), Color(0.56, 0.84, 1.0), Color(0.74, 0.94, 1.0)],
			8, 1.0, 1.0, 0.9, 0.6, float(variant_i), 6, 0.08, true)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_stalk, true), "black_fur_bark"],
		[RfGeo._commit_mesh(B_bract, false), "card_lobelia_bract"],
		[RfGeo._commit_mesh(B_glow, true), "lobelia_blue_glow"],
	])


## S2. Rimroot Glasshouse Pagoda (`rimroot_pagoda`): translucent warm bone-ivory bract cone (*Rheum nobile*) + magenta-veined leaves.
static func _build_rimroot_pagoda(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(420900 + stage_i * 83 + variant_i * 31 + (0 if hero_lod else 500))
	var H := float([0.55, 1.15, 1.85, 2.65, 3.35][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var base_r := clampf(H * 0.34, 0.24, 0.96)

	var B_bract := RfGeo._new_buf()
	var B_leaf := RfGeo._new_buf()

	# Translucent tiered overlapping bone-ivory glasshouse bracts (`silk_back_k = 0.88`)
	var n_cups := int([2, 3, 4, 6, 7][stage_i])
	for ci in n_cups:
		var u := float(ci) / float(maxi(1, n_cups - 1))
		var cy := H * (0.16 + 0.78 * u)
		var cr := base_r * lerpf(0.86, 0.20, pow(u, 0.85))
		RfGeo._add_ellipsoid(B_bract, Vector3(0.0, cy, 0.0), Vector3(cr, H / float(n_cups) * 0.78, cr),
			Color(0.96, 0.92, 0.82), Color(0.84, 0.76, 0.66), 12 if hero_lod else 8, 6, 0.75, float(variant_i), 7, 0.09)

	# Basal rosette of huge magenta-veined `card.rheumleaf` medicinal leaves
	var n_lv := 6 if hero_lod else 4
	for li in n_lv:
		var a := float(li) / float(n_lv) * TAU + float(rng.call("range_f", -0.2, 0.2))
		var ll := base_r * float(rng.call("range_f", 1.15, 1.55))
		var dir := Vector3(cos(a) * 0.94, 0.32, sin(a) * 0.94).normalized()
		RfGeo._add_curved_card(B_leaf, Vector3(cos(a) * base_r * 0.25, 0.08, sin(a) * base_r * 0.25), dir, Vector3.UP,
			ll, ll * 0.92, ll * 0.22, CELL_RHEUM, Color(0.42, 0.58, 0.32), Color(0.86, 0.32, 0.58), true)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_bract, true), "rimroot_ivory_bract"],
		[RfGeo._commit_mesh(B_leaf, false), "card_rheum_leaf"],
	])


## S3. Wind-Flagged Black-Rim Krummholz & Giant Groundsel (`black_krummholz_pine`): gale-sheared leeward cushions.
static func _build_black_krummholz_pine(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(421700 + stage_i * 79 + variant_i * 43 + (0 if hero_lod else 500))
	var H := float([0.65, 1.35, 2.15, 3.10, 4.05][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H * 0.055 + 0.06

	var B_wood := RfGeo._new_buf()
	var B_fol := RfGeo._new_buf()

	# Strongly wind-flagged trunk bent along +X/+Z gale (`[0.8, 0.6]`)
	var wdir := Vector3(0.8, 0.0, 0.6).normalized()
	var p0 := Vector3(0.0, -0.18, 0.0)
	var p1 := Vector3(0.0, H * 0.46, 0.0) + wdir * (H * 0.28)
	var p2 := Vector3(0.0, H * 0.88, 0.0) + wdir * (H * 0.82)
	var dk := Color(0.18, 0.15, 0.22)
	RfGeo._add_tube(B_wood, [p0, p1, p2], [rb * 1.25, rb * 0.78, rb * 0.32], [dk, dk * 1.15, dk * 1.25],
		8 if hero_lod else 5, 1.4, 0.5, 1.0, 0.55, float(variant_i))

	var n_pads := int([1, 2, 3, 4, 5][stage_i])
	for pi in n_pads:
		var u := lerpf(0.45, 1.0, float(pi) / float(maxi(1, n_pads - 1))) if n_pads > 1 else 1.0
		var bp := p1.lerp(p2, u) + Vector3(float(rng.call("range_f", -0.35, 0.35)), float(rng.call("range_f", -0.15, 0.22)), float(rng.call("range_f", -0.35, 0.35)))
		if pi > 0:
			RfGeo._add_tube(B_wood, [p1.lerp(p2, maxf(0.0, u - 0.25)), bp], [rb * 0.42, rb * 0.16], [dk, dk], 5, 1.0, 0.5, 0.7, 0.4, float(pi))
		var pr := clampf(H * 0.28, 0.38, 1.35)
		RfGeo._add_crown_cluster(B_fol, bp + wdir * (pr * 0.25), pr, pr * 0.48, 6 if hero_lod else 4, rng,
			CELL_ROSETTE, Color(0.22, 0.18, 0.28), Color(0.46, 0.44, 0.58))

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_wood, true), "black_fur_bark"],
		[RfGeo._commit_mesh(B_fol, false), "card_sun_rosette"],
	])


# ==============================================================================
# 3. WEST RIFT HIGHLAND — "THE VEILED RIM" BUILDERS (5 STAGES EACH)
# ==============================================================================

## W1. Mist Frill (`mist_frill`): 8–16 m leaning copper-teal column with furred fog-fins, fog-drip & copper-gold veil curtains!
static func _build_mist_frill(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(430100 + stage_i * 97 + variant_i * 37 + (0 if hero_lod else 500))
	var H := float([1.4, 3.8, 7.6, 11.8, 15.6][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H * 0.036 + 0.05
	var crown_r := H * 0.19 + 0.48

	var B_col := RfGeo._new_buf()
	var B_fin := RfGeo._new_buf()
	var B_veil := RfGeo._new_buf()

	var lean_a := float(rng.call("range_f", 0.0, TAU))
	var lean := float(rng.call("range_f", 0.07, 0.15)) # characteristic cloud-belt lean!
	var n_rings := 8 if hero_lod else 5
	var pts := []
	var rads := []
	var cols := []
	for k in range(n_rings + 1):
		var u := float(k) / float(n_rings)
		var off := lean * H * u * u
		pts.append(Vector3(cos(lean_a) * off, -0.22 + (H + 0.22) * u, sin(lean_a) * off))
		rads.append(maxf(0.04, lerpf(rb, rb * 0.26, pow(u, 0.88)) * (1.24 if u < 0.06 else 1.0)))
		cols.append(Color(0.42, 0.34, 0.24).lerp(Color(0.48, 0.42, 0.30), u))
	RfGeo._add_tube(B_col, pts, rads, cols, 10 if hero_lod else 7, 2.2, 0.42, 1.0, 0.42, float(variant_i), 8, 0.08, true)

	var n_whorls := int([3, 6, 10, 14, 18][stage_i])
	if not hero_lod:
		n_whorls = maxi(3, int(n_whorls * 0.65))
	for wi in n_whorls:
		var u := lerpf(0.18, 0.95, float(wi) / float(maxi(1, n_whorls - 1)))
		var idx_f := clampf(u * float(n_rings), 0.0, float(n_rings - 0.001))
		var i0 := int(floor(idx_f))
		var ft := idx_f - float(i0)
		var p: Vector3 = (pts[i0] as Vector3).lerp(pts[i0 + 1] as Vector3, ft)
		var pr := lerpf(float(rads[i0]), float(rads[i0 + 1]), ft)
		var n_fins := 5 if hero_lod else 3
		var a0 := float(wi) * 1.25
		var fin_l := (crown_r * pow(1.0 - u, 0.58) + 0.42) * float(rng.call("range_f", 0.88, 1.12))
		for fi in n_fins:
			var a := a0 + float(fi) / float(n_fins) * TAU
			var el := lerpf(0.28, 0.72, u)
			var dir := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el)).normalized()
			var bp := p + Vector3(cos(a), 0.0, sin(a)) * (pr * 0.78)
			RfGeo._add_curved_card(B_fin, bp, dir, Vector3.UP, fin_l, fin_l * 0.96, fin_l * 0.10, CELL_FIN_MIST,
				Color(0.42, 0.62, 0.56), Color(0.74, 0.62, 0.36), true)
			# Streaming copper-gold `veil_thread` curtains anchored directly inside the solid column/fin-collar (never floating out on alpha cutouts!)
			if stage_i >= 2 and u > 0.26 and ((fi + wi) % (2 if hero_lod else 3) == 0):
				var vp := p + Vector3(cos(a), 0.0, sin(a)) * (pr * 0.92 + fin_l * 0.12) + Vector3(0.0, 0.04, 0.0)
				var vlen := clampf(minf(H * float(rng.call("range_f", 0.12, 0.20)), p.y - 0.65), 0.65, 2.60)
				if vlen > 0.60:
					RfGeo._add_hanging_veil(B_veil, vp, vlen, 0.36, a + 0.3, CELL_VEIL,
						Color(0.82, 0.62, 0.30), Color(0.94, 0.76, 0.42), hero_lod and stage_i >= 3)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_col, true), "mist_copper_bark"],
		[RfGeo._commit_mesh(B_fin, false), "card_mist_fin"],
		[RfGeo._commit_mesh(B_veil, false), "card_veil_thread"],
	])


## W2. Lobe Larch (`lobe_larch`): stringy plum bole with summer moss-green AND autumn violet-and-gold crowns!
static func _build_lobe_larch(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(430900 + stage_i * 89 + variant_i * 41 + (0 if hero_lod else 500))
	var H := float([1.6, 4.6, 9.5, 15.2, 20.4][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H * 0.029 + 0.05
	var crown_r := H * 0.26 + 0.55
	var is_autumn := (variant_i % 2 == 1) # rich mosaic of summer emerald & autumn violet-gold crowns!

	var B_wood := RfGeo._new_buf()
	var B_fol := RfGeo._new_buf()
	var B_veil := RfGeo._new_buf()

	var p0 := Vector3(0.0, -0.22, 0.0)
	var p1 := Vector3(float(rng.call("range_f", -0.25, 0.25)), H * 0.42, float(rng.call("range_f", -0.25, 0.25)))
	var p2 := Vector3(p1.x * 1.6, H * 0.80, p1.z * 1.6)
	var plum0 := Color(0.36, 0.22, 0.28)
	var plum1 := Color(0.44, 0.28, 0.34)
	RfGeo._add_tube(B_wood, [p0, p1, p2], [rb * 1.24, rb * 0.78, rb * 0.32], [plum0, plum1, plum1],
		9 if hero_lod else 6, 1.8, 0.42, 1.0, 0.55, float(variant_i))

	var n_limbs := int([2, 3, 4, 5, 6][stage_i])
	var spots: Array = [p2]
	for li in n_limbs:
		var u := lerpf(0.38, 0.88, float(li) / float(maxi(1, n_limbs - 1))) if n_limbs > 1 else 0.75
		var orig := p0.lerp(p2, u)
		var a := float(li) * 2.39996 + float(rng.call("range_f", -0.3, 0.3))
		var el := float(rng.call("range_f", 0.28, 0.62))
		var llen := crown_r * float(rng.call("range_f", 0.65, 1.02)) * (1.12 - 0.38 * u)
		var dir := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el)).normalized()
		var mid := orig + dir * (llen * 0.55) + Vector3(0.0, 0.18, 0.0)
		var tip := orig + dir * llen
		RfGeo._add_tube(B_wood, [orig, mid, tip], [rb * 0.48, rb * 0.26, 0.05], [plum1, plum1, plum0],
			6 if hero_lod else 4, 1.2, 0.5, 0.65, 0.30, float(li))
		spots.append(mid)
		spots.append(tip)
		if stage_i >= 3 and hero_lod and (li % 2 == 0):
			RfGeo._add_hanging_veil(B_veil, mid + Vector3(0.0, 0.06, 0.0), clampf(H * 0.11, 0.8, 2.2), 0.38, a, CELL_VEIL,
				Color(0.80, 0.60, 0.28), Color(0.92, 0.74, 0.40), true)

	var cell_l := CELL_LOBE_AUT if is_autumn else CELL_LOBE_SUM
	var c_in := Color(0.84, 0.74, 0.88) if is_autumn else Color(0.28, 0.42, 0.20)
	var c_out := Color(1.0, 0.92, 0.78) if is_autumn else Color(0.44, 0.60, 0.28)
	for sp_v: Variant in spots:
		var sp: Vector3 = sp_v
		var pad_r := clampf(crown_r * 0.36, 0.48, 2.15)
		RfGeo._add_crown_cluster(B_fol, sp, pad_r, pad_r * 0.52, 6 if hero_lod else 4, rng, cell_l, c_in, c_out)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_wood, true), "ragbark_plum"],
		[RfGeo._commit_mesh(B_fol, false), "card_lobe_aut" if is_autumn else "card_lobe_sum"],
		[RfGeo._commit_mesh(B_veil, false), "card_veil_thread"],
	])


## W3. Dalab's Planted Cork Oak & Tier-Cedar Patchwork (`dalab_cork_cedar`): stripped cinnamon lower cork bole + green canopy!
static func _build_dalab_cork_cedar(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(431700 + stage_i * 83 + variant_i * 47 + (0 if hero_lod else 500))
	var H := float([1.5, 4.2, 8.6, 13.8, 18.2][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H * 0.035 + 0.06
	var crown_r := H * 0.30 + 0.55

	var B_wood := RfGeo._new_buf()
	var B_fol := RfGeo._new_buf()
	var B_veil := RfGeo._new_buf()

	# Lower bole stripped for cork by Dalab harvesters on mature/veteran trees (warm raw cinnamon-copper below, grey cork above!)
	var stripped := stage_i >= 3
	var c_low := Color(0.68, 0.34, 0.18) if stripped else Color(0.48, 0.44, 0.40)
	var c_up := Color(0.50, 0.46, 0.42)
	var p0 := Vector3(0.0, -0.22, 0.0)
	var p1 := Vector3(float(rng.call("range_f", -0.2, 0.2)), H * 0.28, float(rng.call("range_f", -0.2, 0.2)))
	var p2 := Vector3(p1.x * 1.5, H * 0.48, p1.z * 1.5)
	RfGeo._add_tube(B_wood, [p0, p1, p2], [rb * 1.30, rb * 0.96, rb * 0.84], [c_low, c_low, c_up],
		9 if hero_lod else 6, 1.8, 0.45, 1.0, 0.72, float(variant_i))

	var n_boughs := int([1, 2, 3, 4, 5][stage_i])
	for bi in n_boughs:
		var a := float(bi) / float(maxi(1, n_boughs)) * TAU + float(rng.call("range_f", -0.35, 0.35))
		var el := float(rng.call("range_f", 0.42, 0.76))
		var bl := (H - p2.y) * float(rng.call("range_f", 0.72, 1.02))
		var dir := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el)).normalized()
		var tip := p2 + dir * bl
		RfGeo._add_tube(B_wood, [p2, p2 + dir * (bl * 0.5) + Vector3(0.0, 0.2, 0.0), tip],
			[rb * 0.62, rb * 0.36, 0.06], [c_up, c_up, c_up * 0.9], 7 if hero_lod else 4, 1.2, 0.5, 0.7, 0.3, float(bi))
		var pr := clampf(crown_r * 0.46, 0.55, 2.65)
		RfGeo._add_crown_cluster(B_fol, tip, pr, pr * 0.46, 7 if hero_lod else 4, rng, CELL_FULL,
			Color(0.20, 0.40, 0.22), Color(0.36, 0.62, 0.32))
		if stage_i >= 3 and hero_lod and bi == 0:
			var b_anc := p2.lerp(tip, 0.48) + Vector3(0.0, 0.12, 0.0)
			RfGeo._add_hanging_veil(B_veil, b_anc, clampf(H * 0.10, 0.75, 1.9), 0.36, a, CELL_VEIL,
				Color(0.78, 0.58, 0.28), Color(0.90, 0.72, 0.38), false)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_wood, true), "cork_dalab_bark"],
		[RfGeo._commit_mesh(B_fol, false), "card_dalab_broadleaf"],
		[RfGeo._commit_mesh(B_veil, false), "card_veil_thread"],
	])


# ==============================================================================
# 4. SIGNATURE UNDERSTORY & SHALLOWS CLUSTERS FOR NORTH, SOUTH, AND WEST RIMS
# ==============================================================================

## N-UG1. Glass Cane & Algal Stromatolite Domes (`rr_glass_cane`, 3–5.6 m jointed translucent canes in shallows!).
static func _build_ug_glass_cane(variant_i: int) -> Array:
	var rng := KRand.Stream.new(440100 + variant_i * 53)
	var B_cane := RfGeo._new_buf()
	var B_joint := RfGeo._new_buf()
	var B_dome := RfGeo._new_buf()

	var n_canes := 6 + (variant_i % 4)
	for ci in n_canes:
		var a := float(ci) / float(n_canes) * TAU + float(rng.call("range_f", -0.25, 0.25))
		var r := 0.0 if ci == 0 else float(rng.call("range_f", 0.28, 1.35))
		var bx := cos(a) * r
		var bz := sin(a) * r
		var ch := float(rng.call("range_f", 2.8, 5.4))
		var cr := float(rng.call("range_f", 0.042, 0.068))
		var lx := float(rng.call("range_f", -0.18, 0.18))
		var lz := float(rng.call("range_f", -0.18, 0.18))
		var pts := [Vector3(bx, -0.25, bz), Vector3(bx + lx * 0.4, ch * 0.5, bz + lz * 0.4), Vector3(bx + lx, ch, bz + lz)]
		RfGeo._add_tube(B_cane, pts, [cr * 1.15, cr, cr * 0.72],
			[Color(0.68, 0.94, 0.92), Color(0.80, 0.98, 0.96), Color(0.88, 1.0, 1.0)], 8, 1.0, 1.0, 0.95, 0.35, float(ci))
		for ji in range(1, 5):
			var ju := float(ji) / 5.0
			var jp := (pts[0] as Vector3).lerp(pts[2] as Vector3, ju)
			RfGeo._add_ellipsoid(B_joint, jp, Vector3(cr * 1.45, 0.038, cr * 1.45),
				Color(0.20, 0.66, 0.42), Color(0.14, 0.48, 0.32), 8, 4, 0.7, float(ci))

	# Cold teal & violet algal stromatolite domes at their submerged base
	for di in 2:
		var da := float(di) * 2.4 + float(variant_i)
		var dr := 0.35 + float(di) * 0.55
		var rad := float(rng.call("range_f", 0.36, 0.68))
		var is_v := ((di + variant_i) % 2 == 1)
		RfGeo._add_ellipsoid(B_dome, Vector3(cos(da) * dr, rad * 0.16, sin(da) * dr), Vector3(rad, rad * 0.42, rad),
			Color(0.46, 0.28, 0.68) if is_v else Color(0.18, 0.58, 0.58),
			Color(0.24, 0.16, 0.38) if is_v else Color(0.10, 0.34, 0.36), 10, 6, 1.0, 0.0, 8, 0.10)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_cane, true), "translucent_glass_cane"],
		[RfGeo._commit_mesh(B_joint, true), "frost_glass_bark"],
		[RfGeo._commit_mesh(B_dome, true), "algal_dome_sinter"],
	])


## N-UG2. Lenswort Optical Window-Cushions (`rr_lenswort_mat`, sparkling clear-tipped *Fenestraria* capsules!).
static func _build_ug_lenswort_mat(variant_i: int) -> Array:
	var rng := KRand.Stream.new(440500 + variant_i * 59)
	var B_body := RfGeo._new_buf()
	var B_lens := RfGeo._new_buf()
	var n_l := 12 + (variant_i % 5)
	for i in n_l:
		var a := float(i) * 2.39996
		var r := 0.09 * sqrt(float(i)) * float(rng.call("range_f", 0.85, 1.25))
		var lh := float(rng.call("range_f", 0.16, 0.30))
		var lr := lh * 0.38
		var p := Vector3(cos(a) * r, lh * 0.42, sin(a) * r)
		RfGeo._add_ellipsoid(B_body, p, Vector3(lr, lh * 0.55, lr),
			Color(0.48, 0.76, 0.64), Color(0.26, 0.48, 0.40), 8, 5, 1.0, 0.0)
		RfGeo._add_ellipsoid(B_lens, p + Vector3(0.0, lh * 0.44, 0.0), Vector3(lr * 0.88, lh * 0.24, lr * 0.88),
			Color(0.90, 0.99, 1.0), Color(0.68, 0.94, 0.92), 8, 5, 1.0, 0.0)
	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_body, true), "frost_glass_bark"],
		[RfGeo._commit_mesh(B_lens, true), "translucent_glass_cane"],
	])


## N-UG3. Starberry & North-Rim Teal-Orange Prism Heath (`rr_starberry_heath_n`).
static func _build_ug_starberry_heath_n(variant_i: int) -> Array:
	var rng := KRand.Stream.new(440900 + variant_i * 61)
	var B_heath := RfGeo._new_buf()
	var B_berry_c := RfGeo._new_buf()
	var B_fruit := RfGeo._new_buf()

	for hi in 4:
		var a := float(hi) / 4.0 * TAU + float(rng.call("range_f", -0.3, 0.3))
		var p := Vector3(cos(a) * 0.48, 0.0, sin(a) * 0.48)
		var is_org := ((hi + variant_i) % 2 == 0)
		var hc0 := Color(0.18, 0.56, 0.52) if not is_org else Color(0.76, 0.42, 0.18)
		var hc1 := Color(0.32, 0.78, 0.72) if not is_org else Color(0.96, 0.58, 0.26)
		RfGeo._add_crown_cluster(B_heath, p + Vector3(0.0, 0.24, 0.0), 0.55, 0.36, 4, rng, CELL_HEATH, hc0, hc1)

	RfGeo._add_crown_cluster(B_berry_c, Vector3(0.0, 0.32, 0.0), 0.58, 0.42, 5, rng, CELL_BERRY,
		Color(0.78, 0.88, 0.86), Color(0.96, 1.0, 0.98))
	for fi in 6:
		var fa := float(fi) / 6.0 * TAU
		var fp := Vector3(cos(fa) * float(rng.call("range_f", 0.12, 0.36)), float(rng.call("range_f", 0.24, 0.48)), sin(fa) * float(rng.call("range_f", 0.12, 0.36)))
		var ripe := (fi % 2 == 0)
		RfGeo._add_ellipsoid(B_fruit, fp, Vector3(0.048, 0.042, 0.048),
			Color(0.58, 0.26, 0.82) if ripe else Color(0.24, 0.74, 0.68),
			Color(0.36, 0.14, 0.54) if ripe else Color(0.14, 0.48, 0.44), 6, 4, 0.8, 0.0, 5, 0.28)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_heath, false), "card_prism_heath"],
		[RfGeo._commit_mesh(B_berry_c, false), "card_starberry"],
		[RfGeo._commit_mesh(B_fruit, true), "violet_glass_bud"],
	])


## S-UG1. Heliotropic Black-Violet Sun Rosette (`rr_sun_rosette`: oriented in local +Z so station pass aims +Z at the sun!).
static func _build_ug_sun_rosette(variant_i: int) -> Array:
	var rng := KRand.Stream.new(450100 + variant_i * 53)
	var B_flesh := RfGeo._new_buf()
	var B_card := RfGeo._new_buf()

	var rad := float(rng.call("range_f", 0.95, 1.55))
	# Tilt rosette disc 26 deg toward local +Z (which `rr_station_look.gd` aligns uniformly to the sun azimuth!)
	var sun_up := Vector3(0.0, 0.89, 0.45).normalized()
	for ring_i in 3:
		var n_pet := 7 + ring_i * 3
		var r_pet := rad * (0.42 + float(ring_i) * 0.28)
		for pi in n_pet:
			var a := float(pi) / float(n_pet) * TAU + float(ring_i) * 0.35
			var radial := Vector3(cos(a), -0.35 * sin(a) * 0.45, sin(a)).normalized()
			var dir := (radial * 0.82 + sun_up * (0.55 - 0.16 * float(ring_i))).normalized()
			RfGeo._add_curved_card(B_card, Vector3(0.0, 0.10, 0.0) + sun_up * (0.04 * float(2 - ring_i)),
				dir, sun_up, r_pet, r_pet * 0.48, r_pet * 0.12, CELL_ROSETTE,
				Color(0.16, 0.10, 0.20), Color(0.46, 0.38, 0.56), true)
	RfGeo._add_ellipsoid(B_flesh, Vector3(0.0, 0.12, 0.04), Vector3(rad * 0.30, 0.14, rad * 0.30),
		Color(0.24, 0.16, 0.30), Color(0.12, 0.08, 0.16), 10, 6, 0.9, 0.0, 9, 0.14)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_flesh, true), "black_fur_bark"],
		[RfGeo._commit_mesh(B_card, false), "card_sun_rosette"],
	])


## S-UG2. Wind-Vaned Rust Sailwort (`rr_sailwort`: membrane lies in local YZ plane so station pass aligns +Z with wind!).
static func _build_ug_sailwort(variant_i: int) -> Array:
	var rng := KRand.Stream.new(450500 + variant_i * 59)
	var B_rod := RfGeo._new_buf()
	var B_sail := RfGeo._new_buf()

	var n_sails := 2 + (variant_i % 2)
	for si in n_sails:
		var ox := 0.0 if si == 0 else float(rng.call("range_f", -0.65, 0.65))
		var oz := 0.0 if si == 0 else float(rng.call("range_f", -0.65, 0.65))
		var sh := float(rng.call("range_f", 1.75, 2.95))
		RfGeo._add_tube(B_rod, [Vector3(ox, -0.10, oz), Vector3(ox, sh * 0.52, oz + 0.06), Vector3(ox, sh * 0.94, oz + 0.14)],
			[0.032, 0.024, 0.014], [Color(0.32, 0.20, 0.14), Color(0.46, 0.28, 0.18), Color(0.56, 0.34, 0.22)],
			6, 1.0, 1.0, 1.0, 0.35, float(si))
		# Thin translucent backlit rust-crimson membrane flag streaming along +Z (the rim wind vector!)
		RfGeo._add_curved_card(B_sail, Vector3(ox, sh * 0.24, oz + 0.03), Vector3(0.0, 0.72, 0.69).normalized(),
			Vector3.RIGHT, sh * 0.82, sh * 0.58, 0.0, CELL_SAIL,
			Color(0.62, 0.24, 0.14), Color(0.88, 0.42, 0.22), true)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_rod, true), "black_fur_bark"],
		[RfGeo._commit_mesh(B_sail, false), "card_sail_membrane"],
	])


## S-UG3. Cushion Anemone, Rust-Magenta Prism Heath & Reindeer Lichen (`rr_cushion_anemone_s`).
static func _build_ug_cushion_anemone_s(variant_i: int) -> Array:
	var rng := KRand.Stream.new(450900 + variant_i * 61)
	var B_dome := RfGeo._new_buf()
	var B_anem := RfGeo._new_buf()
	var B_heath := RfGeo._new_buf()

	var dr := float(rng.call("range_f", 0.62, 1.05))
	RfGeo._add_ellipsoid(B_dome, Vector3(0.0, dr * 0.22, 0.0), Vector3(dr, dr * 0.46, dr * 0.92),
		Color(0.20, 0.16, 0.20), Color(0.12, 0.10, 0.12), 12, 7, 1.0, 0.0, 8, 0.08)
	RfGeo._add_crown_cluster(B_anem, Vector3(0.0, dr * 0.44, 0.0), dr * 0.95, dr * 0.55, 6, rng, CELL_ANEMONE,
		Color(0.82, 0.20, 0.24), Color(1.0, 0.36, 0.32))

	for hi in 3:
		var a := float(hi) / 3.0 * TAU + 0.4
		var hp := Vector3(cos(a) * (dr + 0.42), 0.16, sin(a) * (dr + 0.42))
		RfGeo._add_crown_cluster(B_heath, hp, 0.46, 0.28, 3, rng, CELL_HEATH,
			Color(0.54, 0.20, 0.16), Color(0.76, 0.22, 0.52))

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_dome, true), "black_fur_bark"],
		[RfGeo._commit_mesh(B_anem, false), "card_cushion_anemone"],
		[RfGeo._commit_mesh(B_heath, false), "card_prism_heath"],
	])


## W-UG1. Mist Cup Ground-Bromeliad Tank (`rr_mist_cup`: holds a glinting specular water pool in its heart!).
static func _build_ug_mist_cup(variant_i: int) -> Array:
	var rng := KRand.Stream.new(460100 + variant_i * 53)
	var B_cup := RfGeo._new_buf()
	var B_pool := RfGeo._new_buf()

	var n_tanks := 1 + (variant_i % 2)
	for ti in n_tanks:
		var ctr := Vector3.ZERO if ti == 0 else Vector3(0.58, 0.0, 0.36)
		var rad := float(rng.call("range_f", 0.46, 0.78)) * (1.0 if ti == 0 else 0.72)
		# Stiff cupped olive-copper rosette wall + `card.mistcup` sprays
		for li in 9:
			var a := float(li) / 9.0 * TAU + float(ti) * 0.5
			var dir := Vector3(cos(a) * 0.72, 0.69, sin(a) * 0.72).normalized()
			RfGeo._add_curved_card(B_cup, ctr + Vector3(cos(a) * rad * 0.18, 0.02, sin(a) * rad * 0.18),
				dir, Vector3.UP, rad * 0.92, rad * 0.48, -rad * 0.10, CELL_MISTCUP,
				Color(0.46, 0.48, 0.22), Color(0.72, 0.64, 0.30), true)
		# Clear pooled fog-drip water mirror disc glinting inside the tank heart!
		RfGeo._add_ellipsoid(B_pool, ctr + Vector3(0.0, rad * 0.20, 0.0), Vector3(rad * 0.32, 0.022, rad * 0.32),
			Color(0.62, 0.88, 0.92), Color(0.32, 0.62, 0.68), 10, 4, 1.0, 0.0)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_cup, false), "card_mist_cup"],
		[RfGeo._commit_mesh(B_pool, true), "translucent_glass_cane"],
	])


## W-UG2. Copper-Green Moor Sponge, Cottongrass & Gold-Magenta Prism Heath (`rr_moor_sponge_veil`).
static func _build_ug_moor_sponge_veil(variant_i: int) -> Array:
	var rng := KRand.Stream.new(460500 + variant_i * 59)
	var B_sp := RfGeo._new_buf()
	var B_cot := RfGeo._new_buf()
	var B_hth := RfGeo._new_buf()

	for si in 3:
		var a := float(si) * 2.1 + float(variant_i)
		var r := 0.0 if si == 0 else 0.52
		var sr := float(rng.call("range_f", 0.44, 0.76))
		RfGeo._add_ellipsoid(B_sp, Vector3(cos(a) * r, sr * 0.16, sin(a) * r), Vector3(sr, sr * 0.34, sr * 0.88),
			Color(0.48, 0.56, 0.24), Color(0.34, 0.38, 0.18), 10, 6, 1.0, 0.0, 7, 0.10)
	RfGeo._add_crown_cluster(B_cot, Vector3(0.18, 0.34, -0.14), 0.52, 0.48, 4, rng, CELL_COTTON,
		Color(0.68, 0.76, 0.54), Color(0.96, 0.96, 0.92))
	RfGeo._add_crown_cluster(B_hth, Vector3(-0.46, 0.22, 0.32), 0.54, 0.34, 4, rng, CELL_HEATH,
		Color(0.82, 0.64, 0.24), Color(0.78, 0.24, 0.56))

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_sp, true), "sphagnum_sponge"],
		[RfGeo._commit_mesh(B_cot, false), "card_cottongrass"],
		[RfGeo._commit_mesh(B_hth, false), "card_prism_heath"],
	])


## W-UG3. Dalab's Fibonacci Spiral Aloe & Golden Grain Patchwork (`rr_dalab_aloe_crop`).
static func _build_ug_dalab_aloe_crop(variant_i: int) -> Array:
	var rng := KRand.Stream.new(460900 + variant_i * 61)
	var B_aloe := RfGeo._new_buf()
	var B_crop := RfGeo._new_buf()

	# Geometric 5-spiral Fibonacci `spiral_aloe` succulent dome!
	var n_leaves := 25
	for i in n_leaves:
		var u := float(i) / float(n_leaves - 1)
		var a := float(i) * 1.25664 + u * 0.55 # 5 tight parastichy spirals!
		var rad := lerpf(0.14, 0.62, u)
		var blade_p := Vector3(cos(a) * rad * 0.45, lerpf(0.34, 0.06, u), sin(a) * rad * 0.45)
		var b_end := Vector3(cos(a) * rad, lerpf(0.42, 0.12, u), sin(a) * rad)
		RfGeo._add_tube(B_aloe, [blade_p, b_end], [0.065, 0.012],
			[Color(0.32, 0.54, 0.42), Color(0.76, 0.44, 0.28)], 5, 1.0, 1.0, 1.0, 0.8, 0.0)

	RfGeo._add_crown_cluster(B_crop, Vector3(0.72, 0.36, 0.32), 0.58, 0.48, 4, rng, CELL_CROP,
		Color(0.68, 0.58, 0.24), Color(0.92, 0.78, 0.36))

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_aloe, true), "frost_glass_bark"],
		[RfGeo._commit_mesh(B_crop, false), "card_dalab_crop"],
	])


# ==============================================================================
# 5. PROTOTYPE REGISTRY & 1K PBR + IRIDESCENT + TRANSLUCENT MATERIAL DRESSING
# ==============================================================================

static func build_prototypes(protos: Dictionary, by_species: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var builders := {
		"frost_frill": ["north", _build_frost_frill],
		"bell_fir": ["north", _build_bell_fir],
		"rim_beard_araucaria": ["north", _build_rim_beard_araucaria],
		"lantern_lobelia": ["south", _build_lantern_lobelia],
		"rimroot_pagoda": ["south", _build_rimroot_pagoda],
		"black_krummholz_pine": ["south", _build_black_krummholz_pine],
		"mist_frill": ["west", _build_mist_frill],
		"lobe_larch": ["west", _build_lobe_larch],
		"dalab_cork_cedar": ["west", _build_dalab_cork_cedar],
	}
	var ug_builders := {
		"rr_glass_cane": ["north", _build_ug_glass_cane],
		"rr_lenswort_mat": ["north", _build_ug_lenswort_mat],
		"rr_starberry_heath_n": ["north", _build_ug_starberry_heath_n],
		"rr_sun_rosette": ["south", _build_ug_sun_rosette],
		"rr_sailwort": ["south", _build_ug_sailwort],
		"rr_cushion_anemone_s": ["south", _build_ug_cushion_anemone_s],
		"rr_mist_cup": ["west", _build_ug_mist_cup],
		"rr_moor_sponge_veil": ["west", _build_ug_moor_sponge_veil],
		"rr_dalab_aloe_crop": ["west", _build_ug_dalab_aloe_crop],
	}

	var n_protos := 0
	for sp_name: String in builders.keys():
		var pair: Array = builders[sp_name]
		var guild_s := str(pair[0])
		var fn: Callable = pair[1]
		var stg_dict := {}
		for si in STAGES.size():
			var stg_name: String = STAGES[si]
			var hero_keys := []
			var mid_keys := []
			var n_var := 2 if si < 2 else 3
			for vi in n_var:
				var hk := "rr_%s_%s_v%d" % [sp_name, stg_name, vi]
				protos[hk] = {"species": sp_name, "guild": guild_s, "stage": stg_name, "parts": fn.call(si, vi, true)}
				hero_keys.append(hk)
				n_protos += 1
				if si >= 2 and vi < 2:
					var mk := "rr_%s_%s_mid_v%d" % [sp_name, stg_name, vi]
					protos[mk] = {"species": sp_name, "guild": guild_s, "stage": stg_name, "parts": fn.call(si, vi, false)}
					mid_keys.append(mk)
					n_protos += 1
			stg_dict[stg_name] = hero_keys
			if not mid_keys.is_empty():
				stg_dict[stg_name + "_mid"] = mid_keys
		by_species[sp_name] = {"guild": guild_s, "stages": stg_dict}

	for ug_name: String in ug_builders.keys():
		var upair: Array = ug_builders[ug_name]
		var uguild := str(upair[0])
		var ufn: Callable = upair[1]
		var u_list := []
		for vi in 3:
			var uk := "%s_v%d" % [ug_name, vi]
			protos[uk] = {"species": ug_name, "guild": uguild, "stage": "cluster", "parts": ufn.call(vi)}
			u_list.append(uk)
			n_protos += 1
		by_species[ug_name] = {"guild": uguild, "ug": u_list}

	return {"protos": n_protos, "species": builders.size() + ug_builders.size(), "ms": Time.get_ticks_msec() - t0}


static func dress_materials(protos: Dictionary, repo: String, tex_cache: Dictionary, dream_k: float) -> Dictionary:
	var lib_dir := repo + "/core/materials/library/"
	var mats := {}

	var make_bark := func(folder: String, norm_ext: String, desat: float, mode_i: int,
			ir_a: Vector3, ir_b: Vector3, silk_back: float, wind_a: float, n_scale := 1.16, r_lift := 0.10) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.BARK
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("wind_uv2", true)
		sm.set_shader_parameter("wind_a", wind_a)
		sm.set_shader_parameter("dream_k", dream_k)
		sm.set_shader_parameter("mode", mode_i)
		sm.set_shader_parameter("irid_a", ir_a)
		sm.set_shader_parameter("irid_b", ir_b)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("silk_back_k", silk_back)
		var at := RfGeo._tex(lib_dir + folder + "/albedo.jpg", "albedo", tex_cache)
		if at != null:
			sm.set_shader_parameter("albedo_tex", at); sm.set_shader_parameter("has_tex", true)
		var nt := RfGeo._tex(lib_dir + folder + "/normal." + norm_ext, "normal", tex_cache)
		if nt != null:
			sm.set_shader_parameter("normal_tex", nt); sm.set_shader_parameter("has_normal", true); sm.set_shader_parameter("normal_scale", n_scale)
		var rt := RfGeo._tex(lib_dir + folder + "/roughness.png", "data", tex_cache)
		if rt != null:
			sm.set_shader_parameter("rough_tex", rt); sm.set_shader_parameter("has_rough", true); sm.set_shader_parameter("rough_lift", r_lift)
		return sm

	var make_fol := func(folder_png: String, desat: float, at_thr: float, back_l: float, p_irid: Vector4, sway: float) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.FOLIAGE
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("flip_v", false)
		sm.set_shader_parameter("coupled_tree", true)
		sm.set_shader_parameter("alpha_test", at_thr)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("back_light", back_l)
		sm.set_shader_parameter("petal_irid", p_irid)
		sm.set_shader_parameter("dream_k", dream_k)
		sm.set_shader_parameter("sway_a", sway)
		sm.set_shader_parameter("sway_c", 0.0)
		sm.set_shader_parameter("sway_w", Vector3.ZERO)
		var at := RfGeo._tex(lib_dir + folder_png + "/albedo.png", "albedo", tex_cache)
		if at != null:
			sm.set_shader_parameter("albedo_tex", at); sm.set_shader_parameter("has_tex", true)
		return sm

	# --- NORTH RIM (GLASS RIM) MATERIALS ---
	mats["frost_glass_bark"] = make_bark.call("bark.frill.ribbed", "jpg", 1.30, 1,
		Vector3(0.82, 1.16, 1.10), Vector3(1.18, 0.86, 1.32), 0.56, 0.024, 1.24, 0.05)
	mats["birch_bell_bark"] = make_bark.call("bark.birch", "jpg", 0.75, 0,
		Vector3.ONE, Vector3.ONE, 0.10, 0.026, 1.18, 0.14)
	mats["pleated_bell_shell"] = make_bark.call("organic.pleat.skin", "jpg", 1.30, 1,
		Vector3(0.86, 1.10, 1.08), Vector3(1.06, 0.96, 1.18), 0.48, 0.036, 1.14, 0.08)
	mats["juniper_rim_bark"] = make_bark.call("bark.juniper", "png", 1.05, 0,
		Vector3.ONE, Vector3.ONE, 0.08, 0.024, 1.22, 0.16)
	mats["algal_dome_sinter"] = make_bark.call("ground.lakebed.algal", "jpg", 1.15, 1,
		Vector3(0.82, 1.14, 1.12), Vector3(1.24, 0.82, 1.36), 0.22, 0.0, 1.18, 0.06)

	var glass_cane := StandardMaterial3D.new()
	glass_cane.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass_cane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_cane.vertex_color_use_as_albedo = true
	glass_cane.albedo_color = Color(0.84, 0.98, 0.98, 0.74)
	glass_cane.roughness = 0.07
	glass_cane.metallic = 0.06
	glass_cane.emission_enabled = true
	glass_cane.emission = Color(0.32, 0.82, 0.86)
	glass_cane.emission_energy_multiplier = 0.28
	mats["translucent_glass_cane"] = glass_cane

	var violet_bud := StandardMaterial3D.new()
	violet_bud.cull_mode = BaseMaterial3D.CULL_DISABLED
	violet_bud.vertex_color_use_as_albedo = true
	violet_bud.albedo_color = Color(0.94, 0.86, 1.0)
	violet_bud.roughness = 0.18
	violet_bud.emission_enabled = true
	violet_bud.emission = Color(0.62, 0.32, 0.94)
	violet_bud.emission_energy_multiplier = 0.55
	mats["violet_glass_bud"] = violet_bud

	mats["card_frost_fin"] = make_fol.call("card.fin.glass", 1.35, 0.28, 0.96, Vector4(0.76, 1.18, 1.24, 0.52), 0.024)
	mats["card_bell_needle"] = make_fol.call("card.bellfir", 1.25, 0.32, 0.54, Vector4(0.82, 1.10, 1.08, 0.34), 0.026)
	mats["card_rim_pine"] = make_fol.call("card.pine", 1.20, 0.34, 0.46, Vector4(0.84, 1.12, 1.10, 0.30), 0.024)
	mats["card_starberry"] = make_fol.call("card.starberry", 0.0, 0.34, 0.48, Vector4(0.88, 1.08, 1.12, 0.32), 0.032)

	# --- SOUTH RIM (BLACK RIM) MATERIALS ---
	mats["black_fur_bark"] = make_bark.call("ground.lichen.crust", "jpg", 1.20, 1,
		Vector3(0.96, 0.88, 1.10), Vector3(1.18, 0.92, 1.26), 0.14, 0.016, 1.24, 0.20)
	mats["rimroot_ivory_bract"] = make_bark.call("organic.tube.waxy", "jpg", 1.25, 0,
		Vector3.ONE, Vector3.ONE, 0.88, 0.022, 0.95, 0.06)

	var lobelia_glow := StandardMaterial3D.new()
	lobelia_glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	lobelia_glow.vertex_color_use_as_albedo = true
	lobelia_glow.albedo_color = Color(0.82, 0.94, 1.0)
	lobelia_glow.roughness = 0.24
	lobelia_glow.emission_enabled = true
	lobelia_glow.emission = Color(0.38, 0.72, 1.0)
	lobelia_glow.emission_energy_multiplier = 0.42 # ramps up to ~2.8 at night in `rr_station_look.gd`!
	mats["lobelia_blue_glow"] = lobelia_glow

	mats["card_lobelia_bract"] = make_fol.call("card.lobelia.lantern", 0.0, 0.32, 0.72, Vector4(0.82, 0.96, 1.22, 0.42), 0.016)
	mats["card_rheum_leaf"] = make_fol.call("card.rheumleaf", 0.0, 0.34, 0.66, Vector4(1.18, 0.72, 1.08, 0.38), 0.022)
	mats["card_sun_rosette"] = make_fol.call("card.sunrosette", 0.0, 0.34, 0.32, Vector4(0.92, 0.76, 1.24, 0.44), 0.012)
	mats["card_sail_membrane"] = make_fol.call("card.fin.membrane", 1.35, 0.30, 0.92, Vector4(1.24, 0.78, 0.66, 0.38), 0.068)
	mats["card_cushion_anemone"] = make_fol.call("card.cushion.anemone", 0.0, 0.32, 0.52, Vector4(1.18, 0.82, 0.92, 0.30), 0.020)

	# --- WEST RIM (VEILED RIM) MATERIALS ---
	mats["mist_copper_bark"] = make_bark.call("bark.frill.ribbed", "jpg", 1.25, 1,
		Vector3(1.08, 0.98, 0.84), Vector3(0.88, 1.10, 1.12), 0.28, 0.026, 1.22, 0.10)
	mats["ragbark_plum"] = make_bark.call("bark.ragbark", "jpg", 1.15, 0,
		Vector3.ONE, Vector3.ONE, 0.08, 0.026, 1.24, 0.14)
	mats["cork_dalab_bark"] = make_bark.call("bark.cork", "jpg", 1.10, 0,
		Vector3.ONE, Vector3.ONE, 0.08, 0.024, 1.26, 0.16)
	mats["sphagnum_sponge"] = make_bark.call("ground.sphagnum", "jpg", 0.0, 0,
		Vector3.ONE, Vector3.ONE, 0.18, 0.008, 1.18, 0.18)

	# Note: coupled_tree foliage sway_a MUST match bark wind_a (0.024..0.026) so hanging veil tops never drift off branches!
	mats["card_mist_fin"] = make_fol.call("card.fin.glass", 1.30, 0.30, 0.76, Vector4(1.06, 1.08, 0.92, 0.42), 0.026)
	mats["card_veil_thread"] = make_fol.call("card.beard", 1.55, 0.28, 0.82, Vector4(1.16, 1.02, 0.78, 0.36), 0.026)
	mats["card_lobe_sum"] = make_fol.call("card.lobelarch", 0.0, 0.34, 0.56, Vector4(0.92, 1.08, 0.94, 0.28), 0.026)
	mats["card_lobe_aut"] = make_fol.call("card.lobelarch", 0.0, 0.34, 0.68, Vector4(1.16, 0.96, 1.18, 0.44), 0.026)
	mats["card_dalab_broadleaf"] = make_fol.call("card.broadleaf.cloud", 0.0, 0.36, 0.52, Vector4(0.94, 1.08, 0.96, 0.26), 0.024)
	mats["card_mist_cup"] = make_fol.call("card.mistcup", 0.0, 0.32, 0.56, Vector4(1.06, 1.04, 0.84, 0.30), 0.020)
	mats["card_cottongrass"] = make_fol.call("card.cottongrass", 0.0, 0.30, 0.74, Vector4(1.02, 1.02, 1.04, 0.20), 0.056)
	mats["card_dalab_crop"] = make_fol.call("card.crop.grainhead", 1.35, 0.32, 0.64, Vector4(1.12, 1.04, 0.82, 0.26), 0.052)
	mats["card_prism_heath"] = make_fol.call("card.heath", 1.50, 0.32, 0.52, Vector4(1.10, 0.94, 1.12, 0.36), 0.032)

	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			if pt.has("rf_mat") and mats.has(str(pt["rf_mat"])):
				pt["material"] = mats[str(pt["rf_mat"])]
				pt["rf_dressed"] = true
	return mats
