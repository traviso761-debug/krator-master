extends RefCounted
## THE STATIONS' OWN SPECIES IN THE OPEN WORLD (the owner, 2026-12-08: "deploy all stations' content to the open world where
## appropriate"). biomes/xanadu's stations grow species the kit's page does not, so the flora library (godot/data/xanadu-flora,
## exported from the open-world page) never had them:
##   - the ranges' conifers (biomes/xanadu/stations/ranges/87-host-ranges.js REC and conifer()): the agate pine (Dsc/Dsb, the agate
##     tree's white banding on a pine's bole, level whorls tufted at the ends, teal needles), the mist spruce (Dfc, a dark spire of
##     drooping tiers from near the foot), the agate pine's krummholz (the treeline's wind-trained mat, H x.11) and the dwarf frost
##     willow (ET: creeping stems a hand over the ground). Built here natively on xa_oriental_flora's tube and frond helpers, the
##     same parts and materials (bark_agate, card_wind_juniper) so its dress_materials binds them;
##   - the kin cousins (BIO.kin: a species of the library grown larger or slimmer): the cloud forest's cloudtrumpet, cloudhaze and
##     mistfern (stations/cloud/87-host-cloud.js), the floor's tall Vale cousins x1.35 to 2.2 (stations/floor/87-host-floor.js) and
##     the dwarf willow's source. A kin is its base's prototypes with a scale (xa_flora KIN, by_species[kin].kin_scale): what
##     BIO.kin does on the page. The cloud cherry is oidong's cherry, taken from the library (xa_flora._take_proto).
## Owed, not here: the Rift's lowland species on the floor (RIFT.make: not in any library Godot reads), the cloud forest's epiphyte
## loads, the Gills' life (biomes/gills 44).
const XaOrientalFlora := preload("res://xanadu/xa_oriental_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

## index slots after xa_oriental_flora's 38 to 45
const AGATEPINE := 46
const MISTSPRUCE := 47
const KRUMMHOLZ := 48

## the records (87-host-ranges.js REC): height range, bole radius, crown radius, bark and leaf colours (sRGB hex)
const REC := {
	"agatepine": {"H": [14.0, 26.0], "rb": [0.4, 0.75], "crownR": [4.0, 7.0], "bark": [0xffffff, 0xf4ece4, 0xfff2ea],
		"leaf": [0x2e5a52, 0x3a6a60, 0x24504a], "habit": "pine"},
	"mistspruce": {"H": [16.0, 30.0], "rb": [0.35, 0.6], "crownR": [2.4, 3.8], "bark": [0x6a6470, 0x5a5662, 0x787080],
		"leaf": [0x163a3a, 0x1c4440, 0x123234], "habit": "spire"},
	"krummholz": {"H": [1.5, 2.9], "rb": [0.22, 0.41], "crownR": [1.8, 3.2], "bark": [0xffffff, 0xf4ece4, 0xfff2ea],
		"leaf": [0x2e5a52, 0x3a6a60, 0x24504a], "habit": "krumm"},
}


## the library's conifer cards (card.pine, card.spruce: nine sprays on a 3 x 3 grid, cards.py's 2 % pad)
const NEEDLE_CELLS := [Rect2(0.02, 0.02, 0.31, 0.31), Rect2(0.345, 0.02, 0.31, 0.31), Rect2(0.67, 0.02, 0.31, 0.31),
	Rect2(0.02, 0.345, 0.31, 0.31), Rect2(0.345, 0.345, 0.31, 0.31), Rect2(0.67, 0.345, 0.31, 0.31),
	Rect2(0.02, 0.67, 0.31, 0.31), Rect2(0.345, 0.67, 0.31, 0.31), Rect2(0.67, 0.67, 0.31, 0.31)]


static func _lin(hex: int) -> Color:
	return Color.hex((hex << 8) | 0xff).srgb_to_linear()


## a needle pad: three to five short arched sprays round a point on a bough's end (the page's `pad`: a needle card)
static func _pad(fol: Dictionary, p: Vector3, size: float, flat: float, col: Color, seed_i: int, hero: bool) -> void:
	var n := (6 if size > 1.2 else 5) if hero else 4
	var tip := col.lerp(Color(0.30, 0.72, 0.64), 0.35)
	for k in n:
		var hs := KRand.mix32(seed_i + k * 31 + 3)
		var az := float(k) * TAU / float(n) + (KRand.unit(hs) - 0.5) * 0.5
		var rc: Rect2 = NEEDLE_CELLS[(k + seed_i) % NEEDLE_CELLS.size()]
		XaOrientalFlora._add_arched_frond(fol, p, Vector3(cos(az), 0.0, sin(az)), 0.10 + 0.25 * flat, 0.25,
			size, size * 0.7, 0.10, rc, col * 0.8, col, tip, 3 if hero else 2, true)


## a spray ON a bough (the owner, 2026-12-14: "leaf sprays not attached" to "flat plank branches"): fronds fanned forward and
## to the sides from a point of the bough, about its own direction `along`, so every frond's base is on the wood. _pad's tuft
## (fronds all round a point) is kept for the leader's top, where the trunk ends under it
static func _spray(fol: Dictionary, p: Vector3, along: Vector3, size: float, flat: float, col: Color, seed_i: int, hero: bool) -> void:
	var h := Vector3(along.x, 0.0, along.z)
	var a0 := atan2(h.z, h.x) if h.length_squared() > 1e-6 else float(seed_i % 7)
	var n := (5 if size > 1.2 else 4) if hero else 3
	var tip := col.lerp(Color(0.30, 0.72, 0.64), 0.35)
	for k in n:
		var hs := KRand.mix32(seed_i + k * 31 + 3)
		var f := (float(k) / float(maxi(n - 1, 1))) * 2.0 - 1.0          # -1 .. 1 across the fan
		var az := a0 + f * 1.15 + (KRand.unit(hs) - 0.5) * 0.3
		var rc: Rect2 = NEEDLE_CELLS[(k + seed_i) % NEEDLE_CELLS.size()]
		var ln := size * (1.0 - 0.3 * absf(f))                           # the forward fronds longest
		XaOrientalFlora._add_arched_frond(fol, p, Vector3(cos(az), 0.0, sin(az)), 0.10 + 0.25 * flat, 0.25,
			ln, ln * 0.7, 0.10, rc, col * 0.8, col, tip, 3 if hero else 2, true)


## a bough: a curved, tapered, round tube from `o` along (dx, dz), `L` long, falling `droop` x L and lifting at the tip (`lift`
## x L), with `rods` sides; returns its points, so the sprays sit on it. Four-sided straight rods read as planks (3.webp)
static func _bough(wood: Dictionary, o: Vector3, d: Vector3, L: float, droop: float, lift: float, r0: float, col: Color,
		sides: int, phase: float) -> Array:
	var bp: Array = []
	var br: Array = []
	var bc: Array = []
	for i in 5:
		var t := float(i) / 4.0
		bp.append(o + d * (L * t) + Vector3(0.0, droop * L * t + lift * L * t * t * t, 0.0))
		br.append(maxf(0.018, r0 * (1.0 - 0.85 * t)))
		bc.append(col)
	XaOrientalFlora._add_tube(wood, bp, br, bc, sides, 1.0, 0.5, 0.7, 0.3, phase, 0, 0.0, true)
	return bp


## the conifer builder (87-host-ranges.js conifer(): the pine, the spire, the krummholz), at one size: placement scales it
static func _build_conifer(sp: String, variant: int, hero: bool) -> Dictionary:
	var S: Dictionary = REC[sp]
	var seed0 := 5100 + variant * 211 + sp.length() * 977
	var h0 := KRand.mix32(seed0)
	var u := func(k: int) -> float: return KRand.unit(KRand.mix32(h0 + k * 13))
	var spire := str(S["habit"]) == "spire"
	var krumm := str(S["habit"]) == "krumm"
	var Hr: Array = S["H"]
	var H := lerpf(float(Hr[0]), float(Hr[1]), 0.45 + 0.3 * float(u.call(1)))
	var Rr: Array = S["rb"]
	var rb := lerpf(float(Rr[0]), float(Rr[1]), 0.5)
	var Cr: Array = S["crownR"]
	var crown := float(Cr[1])
	var barks: Array = S["bark"]
	var leaves: Array = S["leaf"]
	var wood := XaOrientalFlora._new_buf()
	var fol := XaOrientalFlora._new_buf()
	var la := float(u.call(2)) * TAU
	var wind := Vector3(cos(float(seed0 % 7)), 0.0, sin(float(seed0 % 7)))
	# the bole: a tube up the tree, a little bent, flared at the foot; the krummholz laid down the wind
	var n := 8 if hero else 4
	var pts: Array = []
	var rads: Array = []
	var cols: Array = []
	for i in range(n + 1):
		var t := float(i) / float(n)
		var s := sin(t * PI * 1.2) * H * 0.03
		var p := Vector3(cos(la) * s, t * H * (0.55 if krumm else 1.0), sin(la) * s)
		if krumm:
			p = wind * (t * t * H * 1.6) + Vector3(0.0, t * H * 0.55, 0.0)
		pts.append(p + Vector3(0.0, -0.3, 0.0))
		rads.append(rb * (1.0 - 0.82 * t) * (1.0 + 0.7 * exp(-t * 10.0)) + 0.02)
		var bc := _lin(int(barks[i % barks.size()]))
		cols.append(bc if spire else bc.lerp(Color(0.55, 0.42, 0.46), 0.25 * float((i + variant) % 2)))
	XaOrientalFlora._add_tube(wood, pts, rads, cols, 10 if hero else 6, 2.0, 0.35, 1.0, 0.3, float(variant), 0, 0.0, true)
	var pat := func(t: float) -> Vector3:
		var f := t * n
		var i0 := mini(n - 1, int(floor(f)))
		return (pts[i0] as Vector3).lerp(pts[i0 + 1] as Vector3, f - float(i0))
	var rat := func(t: float) -> float:
		var f := t * n
		var i0 := mini(n - 1, int(floor(f)))
		return lerpf(float(rads[i0]), float(rads[i0 + 1]), f - float(i0))
	var leaf_c := func(k: int) -> Color: return _lin(int(leaves[k % leaves.size()]))
	# the agate pine's upswept main limbs (hero only)
	if not spire and not krumm and hero:
		var m := 2 + int(float(u.call(3)) * 2.0)
		for k in m:
			var t0 := lerpf(0.42, 0.62, float(u.call(10 + k)))
			var o: Vector3 = pat.call(t0)
			var a := la + float(k) / float(m) * TAU + (float(u.call(20 + k)) - 0.5) * 0.8
			var L := crown * lerpf(0.55, 0.8, float(u.call(30 + k)))
			var el := lerpf(0.55, 0.9, float(u.call(40 + k)))
			var lp: Array = []
			var lr: Array = []
			var lc: Array = []
			for i in 5:
				var t := float(i) / 4.0
				lp.append(o + Vector3(cos(a) * cos(el) * L * t, sin(el) * L * t + t * t * 1.2, sin(a) * cos(el) * L * t))
				lr.append(float(rat.call(t0)) * 0.45 * (1.0 - 0.7 * t) + 0.04)
				lc.append(cols[k % cols.size()])
			XaOrientalFlora._add_tube(wood, lp, lr, lc, 8, 1.0, 0.5, 0.8, 0.3, float(k), 0, 0.0, true)
			# the limb's sprays on its own points (its outer half and its tip), not tufts floating round its end
			for c in 3:
				var li := 2 + c
				var along: Vector3 = ((lp[li] as Vector3) - (lp[li - 1] as Vector3)).normalized()
				_spray(fol, lp[li], along, lerpf(1.4, 2.1, float(u.call(80 + c))), 0.42, leaf_c.call(k + c), seed0 + k * 7 + c, hero)
	# the whorls of boughs: level (the pine, the crown's upper half, tufted at the ends), drooping tiers (the spire, from near the
	# foot), or low and down the wind (the krummholz)
	var u0 := 0.14 if spire else (0.1 if krumm else 0.5)
	var dh := 1.1 if spire else (0.45 if krumm else 1.5)
	var nW := maxi(2, int(round((1.0 - u0) * H / dh)))
	if not hero:
		nW = maxi(2, nW / 2)
	var rod: Color = (cols[2] as Color) * 0.8
	for w in nW:
		var tw := u0 + (1.0 - u0) * (float(w) + 0.5) / float(nW)
		var o: Vector3 = pat.call(minf(0.98, tw))
		var nb := (4 + int(float(u.call(100 + w)) * 3.0)) if hero else 3
		var a0 := float(u.call(120 + w)) * TAU
		var Lw := 0.0
		if spire:
			Lw = crown * pow(1.0 - tw, 0.85) * lerpf(0.85, 1.1, float(u.call(140 + w))) + 0.4
		elif krumm:
			Lw = crown * lerpf(0.6, 1.0, float(u.call(140 + w)))
		else:
			Lw = crown * lerpf(0.5, 0.9, float(u.call(140 + w))) * (1.0 - 0.45 * (tw - u0) / (1.0 - u0))
		for b in nb:
			var a := a0 + float(b) / float(nb) * TAU + (float(u.call(160 + w * 7 + b)) - 0.5) * 0.5
			var dx := cos(a) + (wind.x * 1.3 if krumm else 0.0)
			var dz := sin(a) + (wind.z * 1.3 if krumm else 0.0)
			var dl := maxf(Vector2(dx, dz).length(), 1e-3)
			var droop := -0.35 if spire else (-0.05 if krumm else 0.12)
			# every tree's boughs are wood now (only heroes and spires had them: the far pines' sprays hung in the air), round
			# and curved: the pine's fall a little then lift at the tip, the spire's droop, the krummholz's lie low
			var lift := 0.0 if spire else (0.02 if krumm else 0.16)
			var fall := droop - lift * 0.5 if not spire else droop
			var bp: Array = _bough(wood, o, Vector3(dx / dl, 0.0, dz / dl), Lw, fall - 0.08 if not spire else fall, lift,
				maxf(0.035, float(rat.call(tw)) * 0.32), rod, 7 if hero else 5, float(b))
			var np := (4 if hero else 3) if spire else (3 if hero else 2)
			for c in np:
				var t := float(c + 1) / float(np) if spire else 1.0 - 0.28 * float(c)
				var size := 0.0
				if spire:
					size = (lerpf(0.9, 1.4, float(u.call(200 + w + c))) * (1.0 - 0.4 * tw) + 0.4) * 1.6
				elif krumm:
					size = lerpf(0.7, 1.1, float(u.call(200 + w + c))) * 1.4
				else:
					size = lerpf(1.3, 2.0, float(u.call(200 + w + c))) * 1.7
				# the spray on the bough at t (its points every quarter): its base on the wood, fanned about the bough's way
				var ft := t * 4.0
				var i0 := mini(3, int(floor(ft)))
				var sp_p: Vector3 = (bp[i0] as Vector3).lerp(bp[i0 + 1] as Vector3, ft - float(i0))
				var sp_d: Vector3 = ((bp[i0 + 1] as Vector3) - (bp[i0] as Vector3)).normalized()
				_spray(fol, sp_p, sp_d, size, 0.38 if spire else 0.45, leaf_c.call(w + b + c), seed0 + w * 31 + b * 5 + c, hero)
	var top: Vector3 = pts[n]
	_pad(fol, top + Vector3(0.0, 0.2, 0.0), 1.3 if spire else 2.4, 0.5, leaf_c.call(0), seed0 + 999, hero)
	return {
		"H": H * (0.6 if krumm else 1.0) + 0.5,
		"crown_r": crown,
		"parts": XaOrientalFlora._pack_parts([[XaOrientalFlora._commit_mesh(wood, true), "bark_station_spruce" if spire else "bark_station_pale"],
			[XaOrientalFlora._commit_mesh(fol, false), "card_station_spruce" if spire else "card_station_pine"]]),
	}


## the dwarf frost willow (87-host-ranges.js dwarf()): three to six creeping stems a hand over the ground, short silver strands on them
static func _build_dwarfwillow(variant: int) -> Dictionary:
	var seed0 := 6300 + variant * 97
	var wood := XaOrientalFlora._new_buf()
	var fol := XaOrientalFlora._new_buf()
	var bark := Color(0.42, 0.40, 0.36)
	var leaf := _lin(0x9fb8a0) * 1.15
	var m := 4 + variant
	for k in m:
		var hk := KRand.mix32(seed0 + k * 17)
		var a := KRand.unit(hk) * TAU
		var L := lerpf(0.5, 1.2, KRand.unit(KRand.mix32(hk + 1)))
		var o := Vector3(0.0, 0.06, 0.0)
		var e := Vector3(cos(a) * L, 0.12, sin(a) * L)
		XaOrientalFlora._add_tube(wood, [o, (o + e) * 0.5 + Vector3(0, 0.04, 0), e], [0.035, 0.025, 0.015], [bark, bark, bark], 4, 1.0, 0.5, 0.9, 0.5, float(k), 0, 0.0, true)
		for i in range(1, 4):
			var t := float(i) / 3.3
			var p := o.lerp(e, t) + Vector3(0.0, 0.03, 0.0)
			var rc: Rect2 = XaOrientalFlora.JUNIPER_CELLS[(k + i) % XaOrientalFlora.JUNIPER_CELLS.size()]
			XaOrientalFlora._add_arched_frond(fol, p, Vector3(cos(a + float(i)), 0.0, sin(a + float(i))), 0.35, 0.1,
				lerpf(0.22, 0.36, KRand.unit(KRand.mix32(hk + i * 3))), 0.16, 0.08, rc, leaf * 0.8, leaf, leaf.lerp(Color(0.9, 0.92, 0.95), 0.3), 2, true)
	return {"H": 0.35, "crown_r": 1.2,
		"parts": XaOrientalFlora._pack_parts([[XaOrientalFlora._commit_mesh(wood, true), "bark_agate"], [XaOrientalFlora._commit_mesh(fol, false), "card_wind_juniper"]])}


## the stations' species into the library's protos and by_species (on the library's worker, after xa_oriental_flora's)
static func build_prototypes(protos: Dictionary, by_species: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var n_protos := 0
	for spec_v: Variant in [[AGATEPINE, "agatepine", 3], [MISTSPRUCE, "mistspruce", 3], [KRUMMHOLZ, "krummholz", 2]]:
		var spec: Array = spec_v
		var sp := str(spec[1])
		by_species[sp] = {"hero": [], "mid": [], "ug": []}
		for vi in int(spec[2]):
			for lv in [2, 1]:
				var pkey := "0|%d|%d|%d" % [int(spec[0]), vi, lv]
				protos[pkey] = _build_conifer(sp, vi, lv == 2)
				(by_species[sp]["hero" if lv == 2 else "mid"] as Array).append(pkey)
				n_protos += 1
	by_species["xa_dwarfwillow"] = {"hero": [], "mid": [], "ug": []}
	for vi2 in 2:
		var uk := "ug|xa_dwarfwillow|%s" % ["a", "b"][vi2]
		protos[uk] = _build_dwarfwillow(vi2)
		(by_species["xa_dwarfwillow"]["ug"] as Array).append(uk)
		n_protos += 1
	return {"protos": n_protos, "species": 4, "ms": Time.get_ticks_msec() - t0}
