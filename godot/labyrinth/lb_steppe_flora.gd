extends RefCounted
## LABYRINTH 5-STAGE MAMMOTH-STEPPE FLORA, GIANT WILD MELONS & PIT-TARN IRIDESCENT NATIVES (`godot/labyrinth/lb_steppe_flora.gd`).
## Synthesises the canonical Ice Age Mammoth-Steppe parkland/gallery trees, megafauna browse-line crowns, giant 1 m
## Wild Melon gourd vines, dry feather-grass/wormwood steppe, cold dwarf scrub, and Pit-Tarn iridescent Krator water
## plants (`biomes/labyrinth/PLAN.md` §3, `src/50-biome-labyrinth-species.js`, `src/55-biome-labyrinth-trees.js`,
## `src/60-biome-labyrinth-floor.js`) onto their exact 1K PBR Material Library sheets (`biomes/labyrinth/materials.json`):
##
##   1. FOUR 5-STAGE PARKLAND & GALLERY TREES (with flat ~4.3 m megafauna browse lines on mature & veteran crowns!):
##      - `steppe_larch`   (*Larix sibirica*, 14–26 m straight fissured `bark.larch` trunk, whorled boughs with bare
##                         browsed lower limbs & hanging `card.larch` needle-tuft sprays above the browse line)
##      - `silver_birch`   (*Betula pendula*, 12–20 m multi-stemmed snowy white `bark.birch` lenticel trunks with
##                         graceful pendant `card.birch.dwarf` emerald crowns trimmed flat at browser height)
##      - `steppe_poplar`  (*Populus laurifolia* / *P. tremula*, 16–28 m gallery woodland `bark.poplar.euphrates`
##                         broad round-topped `card.aspen` canopy browsed flat underneath by mammoths & deinotheres)
##      - `gallery_willow` (*Salix alba* / *S. viminalis*, 6–12 m 3–6 arching stems from one foot in `bark.bark_willow_02`
##                         with silvery `card.willow.woolly` foliage above a sharp browser-shorn underside)
##
##   2. FIVE ECOLOGICAL UNDERSTORY, MELON & TARN GUILDS:
##      - `lb_giant_wild_melon`     ("The Sweet Fall" — trailing 3D gourd vines, `card.crop.melon` leaves, and ribbed
##                                   0.65–1.02 m striped green-gold, ripe amber-gold & split fermenting wild melons on
##                                   warm `gate`, `paddocks` & `mesas` sun-traps; strictly absent from cold `pits`!)
##      - `lb_pit_tarn_iridescent`  (Krator's native cold-tarn refuge — floating `card.lily.iridescent` tarn-lily pads &
##                                   vertical `card.reed` glass reeds with strong grazing iridescence; strictly on `pits`!)
##      - `lb_dwarf_scrub_cushion`  (*Betula nana* `card.dwarfbirch`, woolly `card.willow.woolly`, prostrate `card.juniper`,
##                                   3D `surface.cushion` bolsters & `card.cladonia` reindeer lichen on `pits` & rock toes)
##      - `lb_steppe_stipa_wormwood`(*Stipa* `card.stipa` silky feather-grass, *Artemisia* `card.sage` silver wormwood &
##                                   violet/gold `card.flowerspike` larkspur on `mesas` & dry loess benches)
##      - `lb_sedge_forb_sward`     (*Carex* `card.sedge.fen` tussocks, `card.flower.bloom.highland` steppe blooms &
##                                   `card.cottongrass` along lake/river margins)

const KRand := preload("res://tests/rand/krand.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const TREE_SPECIES := [
	"steppe_larch",
	"silver_birch",
	"steppe_poplar",
	"gallery_willow",
]

const UG_SPECIES := [
	"lb_giant_wild_melon",
	"lb_pit_tarn_iridescent",
	"lb_dwarf_scrub_cushion",
	"lb_steppe_stipa_wormwood",
	"lb_sedge_forb_sward",
]

## Megafauna browse line (`LABY.BROWSE = 4.4 m` in `src/50-biome-labyrinth-species.js` L62):
const BROWSE_LINE_M := 4.35

# Exact atlas cell rects from `biomes/labyrinth/materials.json` (`Rect2(x0, y0, x1-x0, y1-y0)`)
const CELL_LARCH := Rect2(0.3333, 0.0000, 0.3334, 0.3333)
const CELL_BIRCH := Rect2(0.0090, 0.0150, 0.3160, 0.3060)
const CELL_ASPEN := Rect2(0.3350, 0.3290, 0.3360, 0.3420)
const CELL_WILLOW := Rect2(0.3580, 0.3470, 0.2990, 0.3100)
const CELL_DWARFBIRCH := Rect2(0.0010, 0.2200, 0.3300, 0.1740)
const CELL_JUNIPER := Rect2(0.3290, 0.3310, 0.3420, 0.3400)
const CELL_STIPA := Rect2(0.3333, 0.3333, 0.3334, 0.3334)
const CELL_SAGE := Rect2(0.3330, 0.3290, 0.3110, 0.3420)
const CELL_SEDGE := Rect2(0.4950, 0.0910, 0.4980, 0.3730)
const CELL_COTTON := Rect2(0.3333, 0.3333, 0.3334, 0.3334)
const CELL_FORB := Rect2(0.6800, 0.3400, 0.3100, 0.3200)
const CELL_SPIKE := Rect2(0.3400, 0.3400, 0.3200, 0.3200)
const CELL_MELON_LEAF := Rect2(0.3333, 0.3333, 0.3334, 0.3334)
const CELL_CLADONIA := Rect2(0.3333, 0.3333, 0.3334, 0.3334)
const CELL_TARN_LILY := Rect2(0.0280, 0.0200, 0.9440, 0.9400)
const CELL_TARN_REED := Rect2(0.3290, 0.3290, 0.3380, 0.3420)


## Flat horizontal pad for floating Pit-Tarn iridescent lily leaves (`card.lily.iridescent`).
static func _add_flat_disc_card(B: Dictionary, ctr: Vector3, radius: float, yaw: float,
		cell: Rect2, col_in: Color, col_rim: Color) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var ca := cos(yaw)
	var sa := sin(yaw)
	var ex := Vector3(ca, 0.0, sa) * radius
	var ez := Vector3(-sa, 0.0, ca) * radius
	var base := V.size()
	var corners := [
		[-1.0, -1.0, 0.0, 0.0],
		[ 1.0, -1.0, 1.0, 0.0],
		[ 1.0,  1.0, 1.0, 1.0],
		[-1.0,  1.0, 0.0, 1.0],
	]
	for q: Array in corners:
		V.append(ctr + ex * float(q[0]) + ez * float(q[1]))
		N.append(Vector3.UP)
		UV0.append(Vector2(cell.position.x + cell.size.x * float(q[2]), cell.position.y + cell.size.y * float(q[3])))
		C.append(col_in.lerp(col_rim, 0.5))
	RfGeo._tri(B, base, base + 2, base + 1, Vector3.UP)
	RfGeo._tri(B, base, base + 3, base + 2, Vector3.UP)


# ==============================================================================
# 1. FOUR 5-STAGE MAMMOTH-STEPPE TREES (WITH FLAT MEGAFAUNA BROWSE LINES!)
# ==============================================================================

## T1. Steppe Larch (`steppe_larch`, *Larix sibirica*, 1.6 m -> 24.5 m):
## Straight russet-brown fissured bole, whorled horizontal-to-upturned boughs, bare browsed lower limbs below ~4.35 m!
static func _build_steppe_larch(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(710100 + stage_i * 97 + variant_i * 37 + (0 if hero_lod else 500))
	var H := float([1.6, 4.4, 9.8, 17.6, 24.2][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H * 0.017 + 0.045
	var crown_r := H * 0.16 + 0.45
	var browse_y := BROWSE_LINE_M * float(rng.call("range_f", 0.92, 1.08)) if stage_i >= 3 else (2.6 if stage_i == 2 else 0.0)

	var B_wood := RfGeo._new_buf()
	var B_fol := RfGeo._new_buf()

	var lean_a := float(rng.call("range_f", 0.0, TAU))
	var lean := float(rng.call("range_f", 0.005, 0.022))
	var n_rings := 7 if hero_lod else 5
	var pts := []
	var rads := []
	var cols := []
	var bc0 := Color(0.54, 0.40, 0.30)
	var bc1 := Color(0.64, 0.48, 0.36)
	for i in range(n_rings + 1):
		var t := float(i) / float(n_rings)
		pts.append(Vector3(cos(lean_a) * lean * H * t, -0.25 + (H + 0.25) * t, sin(lean_a) * lean * H * t))
		rads.append(maxf(0.03, rb * lerpf(1.22, 0.08, pow(t, 0.82))))
		cols.append(bc0.lerp(bc1, t))
	RfGeo._add_tube(B_wood, pts, rads, cols, 8 if hero_lod else 6, 1.4, 0.55, 1.0, 0.40, float(variant_i))

	var n_boughs := int([5, 9, 15, 22, 27][stage_i])
	if not hero_lod:
		n_boughs = maxi(4, int(n_boughs * 0.62))
	for b in n_boughs:
		var t := clampf(0.16 + 0.80 * (float(b) / float(maxi(1, n_boughs - 1))) + float(rng.call("range_f", -0.02, 0.02)), 0.14, 0.97)
		var sy := H * t
		var sx := cos(lean_a) * lean * H * t
		var sz := sin(lean_a) * lean * H * t
		var a := float(b) * 2.399963 + float(rng.call("range_f", -0.35, 0.35))
		var is_browsed := browse_y > 0.0 and (sy + 0.35) < browse_y
		var L := (crown_r * 1.18 * pow(1.0 - t, 0.62) + 0.38) * float(rng.call("range_f", 0.82, 1.10))
		if is_browsed:
			# Megafauna-stripped lower bough stub!
			L *= float(rng.call("range_f", 0.28, 0.52))
		var el := float(rng.call("range_f", -0.14, 0.06))
		var dx := cos(a) * cos(el)
		var dy := sin(el)
		var dz := sin(a) * cos(el)
		var b0 := Vector3(sx, sy, sz)
		var b1 := Vector3(sx + dx * L * 0.52, sy + dy * L * 0.52 + 0.06 * L, sz + dz * L * 0.52)
		var b2 := Vector3(sx + dx * L, sy + dy * L + 0.22 * L, sz + dz * L)
		var br0 := maxf(0.025, rb * 0.22 * (1.0 - 0.55 * t))
		RfGeo._add_tube(B_wood, [b0, b1, b2], [br0, br0 * 0.58, 0.018], [bc1, bc1, bc0], 5 if hero_lod else 4, 1.0, 0.6, 0.7, 0.25, float(b))
		if is_browsed:
			continue
		var n_sprays := 3 if hero_lod else 2
		for si in n_sprays:
			var u := lerpf(0.34, 0.96, float(si) / float(maxi(1, n_sprays - 1)))
			var sp := b0.lerp(b1, u * 2.0) if u < 0.5 else b1.lerp(b2, (u - 0.5) * 2.0)
			if browse_y > 0.0 and sp.y < browse_y:
				sp.y = browse_y + 0.12
			var sr := clampf(L * 0.34, 0.36, 1.28)
			RfGeo._add_crown_cluster(B_fol, sp, sr, sr * 0.58, 4 if hero_lod else 3, rng, CELL_LARCH,
				Color(0.76, 0.88, 0.68), Color(0.96, 1.04, 0.86))

	# Leader crown tuft
	RfGeo._add_crown_cluster(B_fol, Vector3(cos(lean_a) * lean * H, H * 0.96, sin(lean_a) * lean * H),
		clampf(crown_r * 0.32, 0.34, 0.95), clampf(H * 0.06, 0.30, 0.90), 4, rng, CELL_LARCH,
		Color(0.80, 0.92, 0.72), Color(1.0, 1.06, 0.90))

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_wood, true), "bark_larch"],
		[RfGeo._commit_mesh(B_fol, false), "card_larch"],
	])


## T2. Silver Birch (`silver_birch`, *Betula pendula*, 1.5 m -> 19.5 m):
## Multi-stemmed snowy white paper-birch clumps (1–4 stems) with black basal bark diamonds & flat browsed underside!
static func _build_silver_birch(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(710900 + stage_i * 89 + variant_i * 41 + (0 if hero_lod else 500))
	var H_main := float([1.5, 4.2, 8.8, 14.6, 19.2][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb_main := H_main * 0.013 + 0.038
	var crown_r := H_main * 0.19 + 0.48
	var browse_y := BROWSE_LINE_M * float(rng.call("range_f", 0.93, 1.07)) if stage_i >= 3 else (2.5 if stage_i == 2 else 0.0)

	var B_wood := RfGeo._new_buf()
	var B_fol := RfGeo._new_buf()

	var n_stems := 1 if stage_i == 0 else (int(rng.call("int_in", 2, 4)) if hero_lod else int(rng.call("int_in", 1, 2)))
	var c_base := Color(0.52, 0.50, 0.48) # dark fissured birch foot
	var c_white := Color(0.96, 0.95, 0.92) # bright snowy Betula pendula bark!

	for si in n_stems:
		var sa := float(si) / float(maxi(1, n_stems)) * TAU + float(rng.call("range_f", -0.35, 0.35))
		var off := (0.0 if si == 0 else float(rng.call("range_f", 0.22, 0.68)))
		var H := H_main * (1.0 if si == 0 else float(rng.call("range_f", 0.76, 0.95)))
		var rb := rb_main * (1.0 if si == 0 else float(rng.call("range_f", 0.68, 0.90)))
		var lean := float(rng.call("range_f", 0.04, 0.10)) if n_stems > 1 else float(rng.call("range_f", 0.01, 0.04))
		var x0 := cos(sa) * off
		var z0 := sin(sa) * off
		var p0 := Vector3(x0, -0.24, z0)
		var p1 := Vector3(x0 + cos(sa) * lean * H * 0.38, H * 0.42, z0 + sin(sa) * lean * H * 0.38)
		var p2 := Vector3(x0 + cos(sa) * lean * H, H * 0.92, z0 + sin(sa) * lean * H)
		RfGeo._add_tube(B_wood, [p0, p0.lerp(p1, 0.25), p1, p2],
			[rb * 1.22, rb * 0.96, rb * 0.68, rb * 0.16], [c_base, c_white, c_white, c_white],
			7 if hero_lod else 5, 1.2, 0.65, 1.0, 0.45, float(si + variant_i))

		var n_limbs := int([2, 4, 6, 8, 10][stage_i])
		if not hero_lod:
			n_limbs = maxi(2, int(n_limbs * 0.65))
		for li in n_limbs:
			var u := lerpf(0.34, 0.92, float(li) / float(maxi(1, n_limbs - 1)))
			var orig := p0.lerp(p1, u * 2.0) if u < 0.5 else p1.lerp(p2, (u - 0.5) * 2.0)
			var la := sa + float(li) * 2.399963 + float(rng.call("range_f", -0.3, 0.3))
			var el := float(rng.call("range_f", 0.58, 0.98))
			var env := sin(PI * clampf((u - 0.25) / 0.75, 0.15, 0.95))
			var L := crown_r * lerpf(0.45, 0.95, env) * float(rng.call("range_f", 0.85, 1.12))
			var dir := Vector3(cos(la) * cos(el), sin(el), sin(la) * cos(el)).normalized()
			var mid := orig + dir * (L * 0.58)
			var tip := orig + dir * L - Vector3(0.0, 0.16 * L, 0.0) # characteristic pendant birch droop!
			RfGeo._add_tube(B_wood, [orig, mid, tip], [maxf(0.02, rb * 0.38 * (1.0 - 0.5 * u)), 0.035, 0.015],
				[c_white, c_white, c_base], 5 if hero_lod else 3, 1.0, 0.6, 0.65, 0.25, float(li))
			for pt_v: Vector3 in [mid, tip]:
				if browse_y > 0.0 and pt_v.y < browse_y:
					continue
				var cr := clampf(crown_r * 0.34, 0.38, 1.55)
				var cy := maxf(pt_v.y, browse_y + cr * 0.34) if browse_y > 0.0 else pt_v.y
				RfGeo._add_crown_cluster(B_fol, Vector3(pt_v.x, cy, pt_v.z), cr, cr * 0.52,
					5 if hero_lod else 3, rng, CELL_BIRCH, Color(0.78, 0.90, 0.70), Color(0.98, 1.05, 0.88))

		if browse_y <= 0.0 or p2.y >= browse_y:
			RfGeo._add_crown_cluster(B_fol, p2, clampf(crown_r * 0.38, 0.42, 1.60), clampf(crown_r * 0.26, 0.30, 0.95),
				5 if hero_lod else 3, rng, CELL_BIRCH, Color(0.80, 0.92, 0.72), Color(1.0, 1.06, 0.90))

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_wood, true), "bark_birch"],
		[RfGeo._commit_mesh(B_fol, false), "card_birch"],
	])


## T3. Steppe / Euphrates Poplar (`steppe_poplar`, *Populus laurifolia* / *P. tremula*, 1.8 m -> 27.0 m):
## Tall, stout gallery-forest broadleaf along rivers & lakes, broad dome crown browsed flat underneath by mammoths!
static func _build_steppe_poplar(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(711700 + stage_i * 83 + variant_i * 43 + (0 if hero_lod else 500))
	var H := float([1.8, 5.0, 10.6, 18.8, 26.4][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H * 0.020 + 0.055
	var crown_r := H * 0.21 + 0.55
	var browse_y := BROWSE_LINE_M * float(rng.call("range_f", 0.95, 1.10)) if stage_i >= 3 else (2.7 if stage_i == 2 else 0.0)

	var B_wood := RfGeo._new_buf()
	var B_fol := RfGeo._new_buf()

	var c_low := Color(0.46, 0.44, 0.38)
	var c_up := Color(0.66, 0.64, 0.56)
	var p0 := Vector3(0.0, -0.26, 0.0)
	var p1 := Vector3(float(rng.call("range_f", -0.22, 0.22)), H * 0.36, float(rng.call("range_f", -0.22, 0.22)))
	var p2 := Vector3(p1.x * 1.5, H * 0.84, p1.z * 1.5)
	RfGeo._add_tube(B_wood, [p0, p1, p2], [rb * 1.26, rb * 0.82, rb * 0.26], [c_low, c_up, c_up],
		9 if hero_lod else 6, 1.4, 0.50, 1.0, 0.50, float(variant_i))

	var n_limbs := int([2, 4, 7, 10, 13][stage_i])
	if not hero_lod:
		n_limbs = maxi(3, int(n_limbs * 0.65))
	var is_gold_flush := (variant_i % 3 == 2) # warm late-summer golden-green aspen shimmer on 1/3 of poplars!
	var col_in := Color(0.56, 0.52, 0.18) if is_gold_flush else Color(0.26, 0.44, 0.18)
	var col_out := Color(0.84, 0.74, 0.28) if is_gold_flush else Color(0.44, 0.66, 0.28)

	for li in n_limbs:
		var u := lerpf(0.36, 0.92, float(li) / float(maxi(1, n_limbs - 1)))
		var orig := p0.lerp(p1, u * 2.0) if u < 0.5 else p1.lerp(p2, (u - 0.5) * 2.0)
		var a := float(li) * 2.399963 + float(rng.call("range_f", -0.30, 0.30))
		var el := float(rng.call("range_f", 0.52, 0.92))
		var env := sin(PI * clampf((u - 0.22) / 0.78, 0.20, 0.96))
		var L := crown_r * lerpf(0.55, 1.08, env) * float(rng.call("range_f", 0.86, 1.12))
		var dir := Vector3(cos(a) * cos(el), sin(el), sin(a) * cos(el)).normalized()
		var mid := orig + dir * (L * 0.55)
		var tip := orig + dir * L
		RfGeo._add_tube(B_wood, [orig, mid, tip], [maxf(0.03, rb * 0.45 * (1.0 - 0.45 * u)), rb * 0.20, 0.03],
			[c_up, c_up, c_low], 6 if hero_lod else 4, 1.2, 0.55, 0.70, 0.30, float(li))
		for pt_v: Vector3 in [mid, tip]:
			if browse_y > 0.0 and pt_v.y < browse_y:
				continue
			var cr := clampf(crown_r * 0.38, 0.48, 2.15)
			var cy := maxf(pt_v.y, browse_y + cr * 0.32) if browse_y > 0.0 else pt_v.y
			RfGeo._add_crown_cluster(B_fol, Vector3(pt_v.x, cy, pt_v.z), cr, cr * 0.50,
				6 if hero_lod else 4, rng, CELL_ASPEN, col_in, col_out)

	RfGeo._add_crown_cluster(B_fol, p2 + Vector3(0.0, H * 0.06, 0.0),
		clampf(crown_r * 0.46, 0.52, 2.30), clampf(crown_r * 0.28, 0.34, 1.25),
		6 if hero_lod else 4, rng, CELL_ASPEN, col_in, col_out)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_wood, true), "bark_poplar"],
		[RfGeo._commit_mesh(B_fol, false), "card_poplar"],
	])


## T4. Woolly Gallery Willow (`gallery_willow`, *Salix alba* / *S. viminalis*, 1.2 m -> 11.4 m):
## 3–6 arching grey-brown stems from one foot along every water bank, carrying a flat herd-shorn underside!
static func _build_gallery_willow(stage_i: int, variant_i: int, hero_lod: bool) -> Array:
	var rng := KRand.Stream.new(712500 + stage_i * 79 + variant_i * 47 + (0 if hero_lod else 500))
	var H := float([1.2, 2.9, 5.4, 8.6, 11.2][stage_i]) * float(rng.call("range_f", 0.90, 1.12))
	var rb := H * 0.022 + 0.045
	var crown_r := H * 0.36 + 0.55
	var browse_y := 3.65 * float(rng.call("range_f", 0.92, 1.06)) if stage_i >= 3 else 0.0

	var B_wood := RfGeo._new_buf()
	var B_fol := RfGeo._new_buf()

	var n_stems := int([2, 3, 4, 5, 6][stage_i]) if hero_lod else int([2, 2, 3, 3, 4][stage_i])
	var bc := Color(0.46, 0.40, 0.32)
	var a0 := float(rng.call("range_f", 0.0, TAU))

	for si in n_stems:
		var a := a0 + float(si) / float(n_stems) * TAU + float(rng.call("range_f", -0.35, 0.35))
		var out_r := crown_r * float(rng.call("range_f", 0.62, 0.95))
		var hs := H * float(rng.call("range_f", 0.82, 1.02))
		var rbs := rb * float(rng.call("range_f", 0.65, 0.92))
		var pts := []
		var rads := []
		var cols := []
		for k in 5:
			var u := float(k) / 4.0
			var dr := out_r * pow(u, 1.28)
			var yy := -0.22 + hs * sin(PI * 0.5 * minf(1.0, u * 1.22))
			pts.append(Vector3(cos(a) * dr, yy, sin(a) * dr))
			rads.append(maxf(0.028, rbs * (1.0 - 0.78 * u)))
			cols.append(bc)
		RfGeo._add_tube(B_wood, pts, rads, cols, 6 if hero_lod else 4, 1.2, 0.60, 1.0, 0.38, float(si))
		for k in range(2, 5):
			var sp: Vector3 = pts[k]
			if browse_y > 0.0 and sp.y < browse_y:
				continue
			var cr := clampf(crown_r * 0.34, 0.42, 1.75)
			var cy := maxf(sp.y, browse_y + cr * 0.28) if browse_y > 0.0 else sp.y
			RfGeo._add_crown_cluster(B_fol, Vector3(sp.x, cy, sp.z), cr, cr * 0.46,
				5 if hero_lod else 3, rng, CELL_WILLOW, Color(0.76, 0.84, 0.72), Color(0.96, 1.02, 0.92))

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_wood, true), "bark_willow"],
		[RfGeo._commit_mesh(B_fol, false), "card_willow"],
	])


# ==============================================================================
# 2. FIVE SIGNATURE UNDERSTORY, WILD MELON & PIT-TARN NATIVE BUILDERS
# ==============================================================================

## U1. Giant Wild Melon Patch (`lb_giant_wild_melon` — "The Sweet Fall", `PLAN.md` §3):
## Trailing 3D gourd runners (`RfGeo._add_tube`), broad `card.crop.melon` leaves, and 0.65–1.02 m 10-ribbed giant
## melons (striped green-gold ripening, golden-orange ripe, and split fermenting brown-amber!).
static func _build_ug_giant_wild_melon(variant_i: int) -> Array:
	var rng := KRand.Stream.new(720100 + variant_i * 53)
	var B_vine := RfGeo._new_buf()
	var B_melon := RfGeo._new_buf()
	var B_leaf := RfGeo._new_buf()

	var n_runners := 4 + (variant_i % 2)
	var a0 := float(rng.call("range_f", 0.0, TAU))
	for ri in n_runners:
		var a := a0 + float(ri) / float(n_runners) * TAU + float(rng.call("range_f", -0.32, 0.32))
		var L := float(rng.call("range_f", 2.4, 4.4))
		var pts := []
		var rads := []
		var cols := []
		for k in 5:
			var u := float(k) / 4.0
			var wa := a + 0.28 * sin(u * 3.4 + float(ri))
			pts.append(Vector3(cos(wa) * L * u, 0.045, sin(wa) * L * u))
			rads.append(lerpf(0.042, 0.020, u))
			cols.append(Color(0.30, 0.42, 0.18).lerp(Color(0.40, 0.52, 0.22), u))
		RfGeo._add_tube(B_vine, pts, rads, cols, 5, 1.0, 1.0, 1.0, 0.9, float(ri))

		for k in range(1, 5):
			var lp: Vector3 = pts[k]
			var lh := float(rng.call("range_f", 0.34, 0.56))
			for ci in 3:
				var ca := float(ci) / 3.0 * TAU + float(k)
				var dir := Vector3(cos(ca) * 0.72, 0.68, sin(ca) * 0.72).normalized()
				RfGeo._add_curved_card(B_leaf, lp, dir, Vector3.UP, lh, lh * 1.15, lh * 0.14,
					CELL_MELON_LEAF, Color(0.84, 0.94, 0.78), Color(0.98, 1.04, 0.92), true)

			# Giant 0.65–1.02 m 10-ribbed gourd melon along runner!
			if k == 2 or (k == 4 and (ri % 2 == 0)):
				var mr := float(rng.call("range_f", 0.32, 0.51)) # diameter 0.64..1.02 m!
				var state := (ri + k + variant_i) % 4
				var mpos := lp + Vector3(float(rng.call("range_f", -0.18, 0.18)), 0.0, float(rng.call("range_f", -0.18, 0.18)))
				if state == 3:
					# Fallen split fermenting melon (squashed oblate amber-brown with exposed orange flesh!)
					RfGeo._add_ellipsoid(B_melon, Vector3(mpos.x, mr * 0.44, mpos.z), Vector3(mr * 1.16, mr * 0.54, mr * 1.04),
						Color(0.48, 0.34, 0.16), Color(0.30, 0.20, 0.10), 14, 8, 1.0, 0.0, 10, 0.06)
					RfGeo._add_ellipsoid(B_melon, Vector3(mpos.x + mr * 0.18, mr * 0.58, mpos.z), Vector3(mr * 0.62, mr * 0.32, mr * 0.42),
						Color(0.90, 0.48, 0.14), Color(0.72, 0.34, 0.10), 10, 6)
				elif state == 0:
					# Striped green-and-gold ripening gourd
					RfGeo._add_ellipsoid(B_melon, Vector3(mpos.x, mr * 0.76, mpos.z), Vector3(mr * 1.08, mr * 0.82, mr),
						Color(0.76, 0.74, 0.24), Color(0.28, 0.44, 0.18), 16, 10, 1.0, 0.0, 10, 0.055)
				else:
					# Glowing golden-orange ripe 1 m Wild Melon!
					RfGeo._add_ellipsoid(B_melon, Vector3(mpos.x, mr * 0.78, mpos.z), Vector3(mr * 1.10, mr * 0.84, mr * 1.02),
						Color(0.94, 0.68, 0.20), Color(0.74, 0.46, 0.12), 16, 10, 1.0, 0.0, 10, 0.055)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_vine, true), "bark_willow"],
		[RfGeo._commit_mesh(B_melon, true), "melon_rind_waxy"],
		[RfGeo._commit_mesh(B_leaf, false), "card_melon_leaf"],
	])


## U2. Pit-Tarn Iridescent Krator Natives (`lb_pit_tarn_iridescent` — strictly in `pits` cold tarn shallows!):
## Floating `card.lily.iridescent` pads at water level (`y = 0.025`) + emerging `card.reed` iridescent glass reeds!
static func _build_ug_pit_tarn_iridescent(variant_i: int) -> Array:
	var rng := KRand.Stream.new(720500 + variant_i * 59)
	var B_pad := RfGeo._new_buf()
	var B_reed := RfGeo._new_buf()

	var n_pads := 4 + (variant_i % 3)
	for pi in n_pads:
		var a := float(pi) / float(n_pads) * TAU + float(rng.call("range_f", -0.3, 0.3))
		var d := 0.0 if pi == 0 else float(rng.call("range_f", 0.55, 1.55))
		var pr := float(rng.call("range_f", 0.34, 0.62))
		_add_flat_disc_card(B_pad, Vector3(cos(a) * d, 0.025 + float(pi) * 0.003, sin(a) * d), pr,
			float(rng.call("range_f", 0.0, TAU)), CELL_TARN_LILY,
			Color(0.82, 0.96, 0.98), Color(0.94, 0.86, 1.04))

	var n_reeds := 5 + (variant_i % 3)
	for ri in n_reeds:
		var ra := float(ri) / float(n_reeds) * TAU + 0.4
		var rd := float(rng.call("range_f", 0.12, 0.85))
		var rh := float(rng.call("range_f", 0.95, 1.65))
		var base := Vector3(cos(ra) * rd, -0.18, sin(ra) * rd)
		for pl in 2:
			var pa := ra + float(pl) * (PI * 0.5)
			var dir := Vector3(cos(pa) * 0.12, 0.99, sin(pa) * 0.12).normalized()
			RfGeo._add_curved_card(B_reed, base, dir, Vector3(cos(pa), 0.0, sin(pa)), rh, rh * 0.46, 0.06,
				CELL_TARN_REED, Color(0.24, 0.58, 0.56), Color(0.56, 0.86, 0.92), true)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_pad, false), "card_tarn_lily"],
		[RfGeo._commit_mesh(B_reed, false), "card_tarn_reed"],
	])


## U3. Cold Dwarf Scrub, Alpine Cushions & Reindeer Lichen (`lb_dwarf_scrub_cushion` — `pits` & bastion feet):
static func _build_ug_dwarf_scrub_cushion(variant_i: int) -> Array:
	var rng := KRand.Stream.new(720900 + variant_i * 61)
	var B_cush := RfGeo._new_buf()
	var B_dbirch := RfGeo._new_buf()
	var B_jun := RfGeo._new_buf()
	var B_clad := RfGeo._new_buf()

	# 3D cold-lineage cushion bolster
	var cr := float(rng.call("range_f", 0.36, 0.68))
	RfGeo._add_ellipsoid(B_cush, Vector3(0.0, cr * 0.22, 0.0), Vector3(cr, cr * 0.42, cr * 0.92),
		Color(0.54, 0.66, 0.38), Color(0.32, 0.40, 0.24), 11, 6, 1.0, 0.0, 7, 0.08)

	# Knee-high Dwarf Birch (*Betula nana*) & prostrate Juniper
	RfGeo._add_crown_cluster(B_dbirch, Vector3(cr * 0.85, 0.34, 0.20), 0.62, 0.34, 4, rng,
		CELL_DWARFBIRCH, Color(0.78, 0.88, 0.70), Color(0.96, 1.02, 0.86))
	RfGeo._add_crown_cluster(B_jun, Vector3(-cr * 0.78, 0.26, -0.25), 0.74, 0.28, 4, rng,
		CELL_JUNIPER, Color(0.20, 0.34, 0.20), Color(0.34, 0.50, 0.32))

	# Reindeer lichen (`card.cladonia`) tufts
	for ci in 3:
		var ca := float(ci) / 3.0 * TAU + 0.5
		var cp := Vector3(cos(ca) * (cr + 0.32), 0.0, sin(ca) * (cr + 0.32))
		RfGeo._add_curved_card(B_clad, cp, Vector3(cos(ca) * 0.35, 0.93, sin(ca) * 0.35).normalized(),
			Vector3.UP, 0.22, 0.36, 0.02, CELL_CLADONIA, Color(0.84, 0.86, 0.78), Color(0.96, 0.98, 0.92), true)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_cush, true), "surface_cushion"],
		[RfGeo._commit_mesh(B_dbirch, false), "card_dwarfbirch"],
		[RfGeo._commit_mesh(B_jun, false), "card_juniper"],
		[RfGeo._commit_mesh(B_clad, false), "card_cladonia"],
	])


## U4. Dry Mammoth-Steppe Feather Grass (*Stipa*), Silver Wormwood (*Artemisia*) & Larkspur (`lb_steppe_stipa_wormwood`):
static func _build_ug_steppe_stipa_wormwood(variant_i: int) -> Array:
	var rng := KRand.Stream.new(721300 + variant_i * 67)
	var B_stipa := RfGeo._new_buf()
	var B_sage := RfGeo._new_buf()
	var B_spike := RfGeo._new_buf()

	for si in 4:
		var a := float(si) / 4.0 * TAU + float(rng.call("range_f", -0.25, 0.25))
		var p := Vector3(cos(a) * 0.42, -0.03, sin(a) * 0.42)
		var h := float(rng.call("range_f", 0.58, 0.92))
		for pl in 2:
			var pa := a + float(pl) * 1.1
			RfGeo._add_curved_card(B_stipa, p, Vector3(cos(pa) * 0.28, 0.96, sin(pa) * 0.28).normalized(),
				Vector3.UP, h, h * 0.85, h * 0.14, CELL_STIPA, Color(0.66, 0.62, 0.44), Color(0.88, 0.84, 0.66), true)

	for wi in 3:
		var wa := float(wi) / 3.0 * TAU + 0.7
		var wp := Vector3(cos(wa) * 0.68, -0.02, sin(wa) * 0.68)
		var wh := float(rng.call("range_f", 0.36, 0.58))
		RfGeo._add_curved_card(B_sage, wp, Vector3(cos(wa) * 0.34, 0.94, sin(wa) * 0.34).normalized(),
			Vector3.UP, wh, wh * 1.15, 0.04, CELL_SAGE, Color(0.46, 0.52, 0.44), Color(0.68, 0.74, 0.66), true)

	var is_gold := (variant_i % 3 == 0)
	var sp_col0 := Color(0.72, 0.56, 0.16) if is_gold else Color(0.38, 0.24, 0.66)
	var sp_col1 := Color(0.92, 0.76, 0.26) if is_gold else Color(0.58, 0.40, 0.88)
	for fi in 2:
		var fa := float(fi) * 2.1 + 0.2
		var fp := Vector3(cos(fa) * 0.22, -0.02, sin(fa) * 0.22)
		RfGeo._add_curved_card(B_spike, fp, Vector3(cos(fa) * 0.16, 0.98, sin(fa) * 0.16).normalized(),
			Vector3.UP, 0.62, 0.40, 0.03, CELL_SPIKE, sp_col0, sp_col1, true)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_stipa, false), "card_stipa"],
		[RfGeo._commit_mesh(B_sage, false), "card_wormwood"],
		[RfGeo._commit_mesh(B_spike, false), "card_spike"],
	])


## U5. Wet Graben Sedge Tussocks (*Carex*) & Highland Steppe Forbs (`lb_sedge_forb_sward`):
static func _build_ug_sedge_forb_sward(variant_i: int) -> Array:
	var rng := KRand.Stream.new(721700 + variant_i * 71)
	var B_sedge := RfGeo._new_buf()
	var B_forb := RfGeo._new_buf()

	for si in 4:
		var a := float(si) / 4.0 * TAU + float(rng.call("range_f", -0.2, 0.2))
		var p := Vector3(cos(a) * 0.36, -0.03, sin(a) * 0.36)
		var h := float(rng.call("range_f", 0.52, 0.86))
		RfGeo._add_curved_card(B_sedge, p, Vector3(cos(a) * 0.38, 0.92, sin(a) * 0.38).normalized(),
			Vector3.UP, h, h * 0.95, h * 0.16, CELL_SEDGE, Color(0.76, 0.86, 0.66), Color(0.94, 1.02, 0.82), true)

	for fi in 3:
		var fa := float(fi) / 3.0 * TAU + 0.55
		var fp := Vector3(cos(fa) * 0.58, -0.02, sin(fa) * 0.58)
		var fh := float(rng.call("range_f", 0.32, 0.48))
		RfGeo._add_curved_card(B_forb, fp, Vector3(cos(fa) * 0.25, 0.96, sin(fa) * 0.25).normalized(),
			Vector3.UP, fh, fh * 1.12, 0.03, CELL_FORB, Color(0.92, 0.94, 0.90), Color(1.02, 1.02, 1.0), true)

	return RfGeo._pack_parts([
		[RfGeo._commit_mesh(B_sedge, false), "card_sedge"],
		[RfGeo._commit_mesh(B_forb, false), "card_forb"],
	])


# ==============================================================================
# 3. PROTOTYPE REGISTRY & 1K PBR MATERIAL LIBRARY BINDING (ZERO EMISSION!)
# ==============================================================================

static func build_prototypes(protos: Dictionary, by_species: Dictionary) -> void:
	protos.clear()
	by_species.clear()

	for sp: String in TREE_SPECIES:
		by_species[sp] = {}
		for stg_i in STAGES.size():
			var stg: String = STAGES[stg_i]
			var keys: Array = []
			for vi in 2:
				var parts: Array
				match sp:
					"steppe_larch":
						parts = _build_steppe_larch(stg_i, vi, true)
					"silver_birch":
						parts = _build_silver_birch(stg_i, vi, true)
					"steppe_poplar":
						parts = _build_steppe_poplar(stg_i, vi, true)
					"gallery_willow":
						parts = _build_gallery_willow(stg_i, vi, true)
					_:
						parts = []
				var pkey := "lb_%s_%s_v%d" % [sp, stg, vi]
				protos[pkey] = {"species": sp, "stage": stg, "guild": "steppe_tree", "parts": parts}
				keys.append(pkey)
			by_species[sp][stg] = keys

	for ug: String in UG_SPECIES:
		var ukeys: Array = []
		for vi in 3:
			var uparts: Array
			var g_tag := "steppe_floor"
			match ug:
				"lb_giant_wild_melon":
					uparts = _build_ug_giant_wild_melon(vi); g_tag = "wild_melon"
				"lb_pit_tarn_iridescent":
					uparts = _build_ug_pit_tarn_iridescent(vi); g_tag = "pit_tarn_native"
				"lb_dwarf_scrub_cushion":
					uparts = _build_ug_dwarf_scrub_cushion(vi); g_tag = "cold_scrub"
				"lb_steppe_stipa_wormwood":
					uparts = _build_ug_steppe_stipa_wormwood(vi); g_tag = "dry_steppe"
				"lb_sedge_forb_sward":
					uparts = _build_ug_sedge_forb_sward(vi); g_tag = "wet_meadow"
				_:
					uparts = []
			var ukey := "%s_v%d" % [ug, vi]
			protos[ukey] = {"species": ug, "stage": "cluster", "guild": g_tag, "parts": uparts}
			ukeys.append(ukey)
		by_species[ug] = {"cluster": ukeys}


static func dress_materials(protos: Dictionary, repo_root: String, tex_cache: Dictionary) -> Dictionary:
	var lib_dir := repo_root + "/core/materials/library/"
	var mats := {}

	# Note: desat_gain = 0.0 preserves true 1K PBR RGB texture color; desat_gain = 1.65..1.85 normalizes neutral luma!
	var make_bark := func(folder: String, norm_ext: String, desat: float, wind_a: float, n_scale: float, r_lift: float, silk := 0.08) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.BARK
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("silk_back_k", silk)
		sm.set_shader_parameter("dream_k", 0.14)
		sm.set_shader_parameter("wind_a", wind_a)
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

	var make_fol := func(folder_png: String, desat: float, at_thr: float, back_l: float, p_irid: Vector4, sway: float, coupled := true) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.FOLIAGE
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("flip_v", false)
		sm.set_shader_parameter("coupled_tree", coupled)
		sm.set_shader_parameter("alpha_test", at_thr)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("back_light", back_l)
		sm.set_shader_parameter("petal_irid", p_irid)
		sm.set_shader_parameter("dream_k", 0.16)
		sm.set_shader_parameter("sway_a", sway)
		sm.set_shader_parameter("sway_c", 0.0 if coupled else 0.35)
		sm.set_shader_parameter("sway_w", Vector3.ZERO if coupled else Vector3(0.0, 1.0, 0.0))
		var at := RfGeo._tex(lib_dir + folder_png + "/albedo.png", "albedo", tex_cache)
		if at != null:
			sm.set_shader_parameter("albedo_tex", at); sm.set_shader_parameter("has_tex", true)
		return sm

	# 1. Tree Barks & Waxy Gourd/Cushion Surfaces (wind_a = 0.024 matched 1:1 to coupled_tree foliage sway_a!)
	mats["bark_larch"] = make_bark.call("bark.larch", "jpg", 1.72, 0.024, 1.24, 0.14)
	mats["bark_birch"] = make_bark.call("bark.birch", "jpg", 0.0, 0.024, 1.18, 0.14) # true snowy white birch bark!
	mats["bark_poplar"] = make_bark.call("bark.poplar.euphrates", "jpg", 1.70, 0.024, 1.22, 0.14)
	mats["bark_willow"] = make_bark.call("bark.bark_willow_02", "jpg", 1.68, 0.024, 1.22, 0.16)
	mats["melon_rind_waxy"] = make_bark.call("organic.tube.waxy", "jpg", 1.75, 0.0, 0.90, -0.06, 0.28)
	mats["surface_cushion"] = make_bark.call("surface.cushion", "jpg", 1.65, 0.0, 1.15, 0.14)

	# 2. 5-Stage Tree Crowns (coupled_tree = true, sway_a = 0.024 == bark wind_a!)
	mats["card_larch"] = make_fol.call("card.larch", 0.0, 0.34, 0.48, Vector4.ZERO, 0.024, true)
	mats["card_birch"] = make_fol.call("card.birch.dwarf", 0.0, 0.34, 0.56, Vector4.ZERO, 0.024, true)
	mats["card_poplar"] = make_fol.call("card.aspen", 1.78, 0.34, 0.58, Vector4(1.06, 1.04, 0.86, 0.18), 0.024, true)
	mats["card_willow"] = make_fol.call("card.willow.woolly", 0.0, 0.34, 0.46, Vector4.ZERO, 0.024, true)

	# 3. Understory, Wild Melon & Iridescent Pit-Tarn Natives
	mats["card_melon_leaf"] = make_fol.call("card.crop.melon", 0.0, 0.36, 0.44, Vector4.ZERO, 0.016, false)
	mats["card_tarn_lily"] = make_fol.call("card.lily.iridescent", 0.0, 0.34, 0.42, Vector4(0.62, 1.18, 1.26, 0.74), 0.006, false)
	mats["card_tarn_reed"] = make_fol.call("card.reed", 1.78, 0.34, 0.62, Vector4(0.84, 0.68, 1.30, 0.68), 0.036, false)
	mats["card_dwarfbirch"] = make_fol.call("card.dwarfbirch", 0.0, 0.34, 0.42, Vector4.ZERO, 0.020, false)
	mats["card_juniper"] = make_fol.call("card.juniper", 1.72, 0.34, 0.34, Vector4.ZERO, 0.014, false)
	mats["card_cladonia"] = make_fol.call("card.cladonia", 0.0, 0.32, 0.36, Vector4.ZERO, 0.0, false)
	mats["card_stipa"] = make_fol.call("card.stipa", 1.82, 0.32, 0.64, Vector4(1.08, 1.04, 0.90, 0.16), 0.064, false)
	mats["card_wormwood"] = make_fol.call("card.sage", 1.76, 0.34, 0.38, Vector4.ZERO, 0.028, false)
	mats["card_spike"] = make_fol.call("card.flowerspike", 1.85, 0.34, 0.52, Vector4.ZERO, 0.034, false)
	mats["card_sedge"] = make_fol.call("card.sedge.fen", 0.0, 0.34, 0.48, Vector4.ZERO, 0.042, false)
	mats["card_forb"] = make_fol.call("card.flower.bloom.highland", 0.0, 0.34, 0.46, Vector4.ZERO, 0.028, false)

	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			if pt.has("rf_mat") and mats.has(str(pt["rf_mat"])):
				pt["material"] = mats[str(pt["rf_mat"])]
				pt["rf_dressed"] = true
	return mats
