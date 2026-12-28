extends RefCounted
## COLORFUL, PSYCHEDELIC, ORIENTALIST & EXTREME-CLIMATE FLORA FOR XANADU (godot/xanadu/xa_oriental_flora.gd).
## Synthesises the owner's orientalist & psychedelic botanical references (Allen Song's painted-silk parasol groves & pagoda
## bell-stalks, porcelain cobalt-and-amber filigree peacock-fan trees, braided jade flame-chrysanthemum candelabras, royal
## amethyst & saffron-horn plantains, rainbow peacock ferns, glowing jewel-bell mushroom/club drifts, and turquoise-cinnabar
## fluted organ chalices) PLUS 3 dedicated extreme-climate arborescent/architectural species + 2 extreme ground clusters for
## Xanadu's previously sparse climate poles (PLAN-STATIONS.md):
##   - `frostlantern`    (Cold ET/EF subnival alpine & frost-karst extreme: translucent glasshouse bract pagoda over silver
##                        furry alpine rosette, inspired by Himalayan Rheum nobile & Saussurea medusa)
##   - `windbonsai`      (Wind-sheared subalpine treeline, karst crags & White Gills breath-shelves: contorted petrified-agate
##                        Huangshan cliff-bonsai krummholz with glaucous juniper/cinnabar cloud-pads)
##   - `salinechalice`   (Hot 1.9 atm hypersaline shore flats & arid rain-shadow BSk/XS terraces: swollen fluted bottle-caudex
##                        halophyte splitting into dichotomous candelabra arches under coral-violet-amber umbrella rosettes)
##   - `xa_frostcushion` (High-alpine scree & mineral-karst flowering cushion domes studded with ice-lotus star cups)
##   - `xa_saltcoral`    (Hypersaline shore & arid badland ruby-gold-jade glasswort coral sprays & glowing brine-pearls)
##
## Every arborescent species is built across all 5 architectural stages of growth (`seedling`, `sapling`, `juvenile`,
## `mature`, `veteran`) — changing branching order, stem count, crown aspect, and reproductive structures with age rather than
## merely uniform-scaling an adult tree.

const KRand := preload("res://tests/rand/krand.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const TREE_SPECIES := [
	"silkparasol", "peacockfan", "chrysanthemum", "pagodabell", "royalmusa",
	"frostlantern", "windbonsai", "salinechalice",
]
const EXTREME_SPECIES := ["frostlantern", "windbonsai", "salinechalice"]
const UG_SPECIES := [
	"xa_rainbowfern", "xa_jewelbells", "xa_chalicebloom",
	"xa_frostcushion", "xa_saltcoral",
]

# Verified disjoint single-item UV rects on 1K library sheets (zero neighbour-cell bleed)
const LACEFAN_CELLS := [
	Rect2(0.010, 0.032, 0.326, 0.263), Rect2(0.329, 0.031, 0.316, 0.276), Rect2(0.666, 0.023, 0.324, 0.284),
	Rect2(0.014, 0.358, 0.322, 0.281), Rect2(0.329, 0.342, 0.340, 0.305), Rect2(0.662, 0.360, 0.325, 0.276),
	Rect2(0.008, 0.680, 0.328, 0.285), Rect2(0.329, 0.679, 0.340, 0.286), Rect2(0.662, 0.673, 0.328, 0.296),
]
const SPIDERLILY_CELLS := [
	Rect2(0.020, 0.015, 0.316, 0.317), Rect2(0.329, 0.016, 0.340, 0.320), Rect2(0.662, 0.016, 0.319, 0.320),
	Rect2(0.030, 0.336, 0.306, 0.333), Rect2(0.329, 0.329, 0.340, 0.339), Rect2(0.662, 0.329, 0.313, 0.340),
	Rect2(0.016, 0.662, 0.320, 0.305), Rect2(0.329, 0.669, 0.340, 0.304), Rect2(0.662, 0.662, 0.321, 0.322),
]
const FERN_CELLS := [
	Rect2(0.051, 0.022, 0.277, 0.307), Rect2(0.390, 0.011, 0.221, 0.318), Rect2(0.685, 0.049, 0.300, 0.277),
	Rect2(0.035, 0.362, 0.297, 0.293), Rect2(0.404, 0.341, 0.205, 0.328), Rect2(0.682, 0.367, 0.306, 0.287),
	Rect2(0.046, 0.679, 0.267, 0.295), Rect2(0.390, 0.662, 0.215, 0.312), Rect2(0.683, 0.710, 0.305, 0.265),
]
const JUNIPER_CELLS := [
	Rect2(0.331, 0.017, 0.336, 0.312),
	Rect2(0.664, 0.331, 0.315, 0.336),
	Rect2(0.331, 0.664, 0.321, 0.317),
]
const SILVER_ROSETTE_CELLS := [
	Rect2(0.148, 0.022, 0.085, 0.303),
	Rect2(0.456, 0.349, 0.086, 0.297),
	Rect2(0.447, 0.682, 0.101, 0.288),
]
const CORAL_PETAL_CELLS := [
	Rect2(0.368, 0.017, 0.299, 0.317),
	Rect2(0.664, 0.331, 0.299, 0.336),
	Rect2(0.331, 0.664, 0.299, 0.317),
]
const SAMPHIRE_CELLS := [
	Rect2(0.092, 0.017, 0.190, 0.316), Rect2(0.366, 0.025, 0.269, 0.308), Rect2(0.734, 0.017, 0.188, 0.316),
	Rect2(0.046, 0.353, 0.265, 0.300), Rect2(0.380, 0.356, 0.230, 0.298), Rect2(0.698, 0.347, 0.255, 0.308),
	Rect2(0.051, 0.666, 0.251, 0.313), Rect2(0.397, 0.666, 0.207, 0.313), Rect2(0.705, 0.665, 0.243, 0.317),
]
const BANANA_CELL := Rect2(0.338, 0.324, 0.328, 0.326)
const BANANA_LEAF := Rect2(0.338, 0.3335, 0.328, 0.3085)      # (the leaf alone: over and under it the cell holds the tips of its neighbours, which flew off its ends)
const IRIDLILY_CELL := Rect2(0.019, 0.025, 0.961, 0.947)
const SWORD_CELL := Rect2(0.332, 0.666, 0.332, 0.307)

## FROM CLOSE BY (2026-12-27; --old-garden: as they were). At eight metres these showed what they are put together of: a braid turned 42 degrees at every joint,
## twelve lobes or eight flutes caught by thirty-two or twelve points came out ragged, and the chrysanthemum's petals ended square and wore a blur. The shapes of
## the near ring (to 90 m) and the young plants round their bends, have the sides their flutes and lobes need, and the petals come to a point and wear a slice of
## the ribbed cap the parasols wear, its ribs along them. Heights, colours and designs stay as they are, and so do the shapes past 90 m but for the
## chrysanthemum's heads: the same petals at three triangles each, so that nothing changes its colour where one shape takes over from the other
static var near_on := not OS.get_cmdline_user_args().has("--old-garden")
static var _near := false                # the shape under the builder's hands is one of those
const BEND := 14.0                       # degrees a near stem turns between two of its rings at most


static func _new_buf() -> Dictionary:
	return {
		"v": PackedVector3Array(),
		"n": PackedVector3Array(),
		"uv": PackedVector2Array(),
		"uv2": PackedVector2Array(),
		"c": PackedColorArray(),
		"idx": PackedInt32Array(),
	}


static func _tri(B: Dictionary, i0: int, i1: int, i2: int, n_out: Vector3) -> void:
	var V: PackedVector3Array = B["v"]
	var idx: PackedInt32Array = B["idx"]
	# Godot 4 Vulkan front faces wind CW seen from +n_out: (v2 - v0).cross(v1 - v0).dot(n_out) >= 0
	if (V[i2] - V[i0]).cross(V[i1] - V[i0]).dot(n_out) >= 0.0:
		idx.append(i0); idx.append(i1); idx.append(i2)
	else:
		idx.append(i0); idx.append(i2); idx.append(i1)


static func _commit_mesh(B: Dictionary, use_uv2: bool) -> ArrayMesh:
	var V: PackedVector3Array = B["v"]
	if V.is_empty():
		return null
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = B["n"]
	arr[Mesh.ARRAY_TEX_UV] = B["uv"]
	if use_uv2:
		arr[Mesh.ARRAY_TEX_UV2] = B["uv2"]
	arr[Mesh.ARRAY_COLOR] = B["c"]
	arr[Mesh.ARRAY_INDEX] = B["idx"]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return KratorCook.cook_mesh(m)


static func _pack_parts(pairs: Array) -> Array:
	var out: Array = []
	for p_v: Variant in pairs:
		var p: Array = p_v
		var m := p[0] as ArrayMesh
		if m != null:
			out.append({"mesh": m, "ori_mat": str(p[1]), "use_colors": false})
	return out


static func _ortho_frame(dir: Vector3) -> Array:
	var d := dir.normalized()
	var ref := Vector3.RIGHT if absf(d.x) < 0.82 else Vector3.BACK
	var e1 := (ref - d * d.dot(ref)).normalized()
	var e2 := d.cross(e1).normalized()
	return [e1, e2, d]


## a near stem's joints with rings between them where it bends: [points, radii, colours, how far along by the joints given]
static func _bent(pts: Array, rads: Array, cols: Array) -> Array:
	var n := pts.size()
	var P := []
	var R := []
	var C := []
	var T := PackedFloat32Array()
	if n == 3:
		# one bend given: the arc through the three
		var a3: Vector3 = pts[0]
		var m3: Vector3 = pts[1]
		var b3: Vector3 = pts[2]
		var l0 := maxf(m3.distance_to(a3), 1e-4)
		var at := l0 / (l0 + maxf(b3.distance_to(m3), 1e-4))
		var k3 := clampi(int(ceil(rad_to_deg((m3 - a3).angle_to(b3 - m3)) * 1.6 / BEND)), 2, 8)
		for q in k3 + 1:
			var f := float(q) / float(k3)
			P.append(a3 * ((f - at) * (f - 1.0) / at) + m3 * (f * (f - 1.0) / (at * (at - 1.0))) + b3 * (f * (f - at) / (1.0 - at)))
			var half := 0 if f < at else 1
			var g := f / at if f < at else (f - at) / (1.0 - at)
			R.append(lerpf(float(rads[half]), float(rads[half + 1]), g))
			C.append((cols[half] as Color).lerp(cols[half + 1] as Color, g))
			T.append(0.5 * (float(half) + g))
		return [P, R, C, T]
	for i in n - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var pa: Vector3 = pts[i - 1] if i > 0 else a * 2.0 - b
		var pb: Vector3 = pts[i + 2] if i + 2 < n else b * 2.0 - a
		var ta := sqrt(maxf(a.distance_to(pa), 1e-4))
		var tb := sqrt(maxf(b.distance_to(a), 1e-4))
		var tc := sqrt(maxf(pb.distance_to(b), 1e-4))
		var turn := 0.5 * ((b - a).angle_to(a - pa) + (pb - b).angle_to(b - a))
		var k := clampi(int(ceil(rad_to_deg(turn) / BEND)), 1, 4)
		for q in k:
			var f := float(q) / float(k)
			P.append(a.cubic_interpolate_in_time(b, pa, pb, f, tb, -ta, tb + tc))
			R.append(lerpf(float(rads[i]), float(rads[i + 1]), f))
			C.append((cols[i] as Color).lerp(cols[i + 1] as Color, f))
			T.append((float(i) + f) / float(n - 1))
	P.append(pts[n - 1])
	R.append(float(rads[n - 1]))
	C.append(cols[n - 1])
	T.append(1.0)
	return [P, R, C, T]


## Smooth tapered tube along polyline `pts` (Vector3) with radii `rads` and linear vertex colours `cols`.
static func _add_tube(B: Dictionary, pts: Array, rads: Array, cols: Array, segs: int,
		uv_u_rep: float, uv_v_per_m: float, stiff0: float, stiff1: float, phase: float,
		flute_n := 0, flute_amp := 0.0, cap_tip := true) -> void:
	var n_rings := pts.size()
	if n_rings < 2:
		return
	var T := PackedFloat32Array()
	if _near:
		if n_rings > 2:
			var b := _bent(pts, rads, cols)
			pts = b[0]
			rads = b[1]
			cols = b[2]
			T = b[3]
			n_rings = pts.size()
		var thick := 0.0
		for q: float in rads:
			thick = maxf(thick, q)
		segs = maxi(maxi(segs, mini(int(ceil(TAU * thick / 0.17)), 14)), flute_n * 3)
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	var e1 := Vector3.RIGHT
	var e2 := Vector3.BACK
	var arc := 0.0
	for r in n_rings:
		var p: Vector3 = pts[r]
		if r > 0:
			arc += p.distance_to(pts[r - 1] as Vector3)
		var tan_v: Vector3
		if r == 0:
			tan_v = ((pts[1] as Vector3) - p).normalized()
		elif r == n_rings - 1:
			tan_v = (p - (pts[r - 1] as Vector3)).normalized()
		else:
			tan_v = ((pts[r + 1] as Vector3) - (pts[r - 1] as Vector3)).normalized()
		if tan_v.length_squared() < 1e-6:
			tan_v = Vector3.UP
		if r == 0:
			var fr := _ortho_frame(tan_v)
			e1 = fr[0]
			e2 = fr[1]
		else:
			e1 = (e1 - tan_v * tan_v.dot(e1))
			if e1.length_squared() < 1e-6:
				e1 = (_ortho_frame(tan_v)[0] as Vector3)
			else:
				e1 = e1.normalized()
			e2 = tan_v.cross(e1).normalized()
		var t := T[r] if not T.is_empty() else float(r) / float(n_rings - 1)
		var rad := float(rads[r])
		var col: Color = cols[r]
		var stiff := lerpf(stiff0, stiff1, t)
		for s in range(segs + 1):
			var u := float(s) / float(segs)
			var ang := u * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var r_mod := 1.0 + (flute_amp * cos(float(flute_n) * ang) if flute_n > 0 else 0.0)
			var dir_out := (e1 * ca + e2 * sa).normalized()
			V.append(p + dir_out * (rad * r_mod))
			N.append((dir_out + (e2 * ca - e1 * sa) * (flute_amp * float(flute_n) * sin(float(flute_n) * ang) / r_mod)).normalized() if _near and flute_n > 0 else dir_out)
			UV0.append(Vector2(u * uv_u_rep, arc * uv_v_per_m))
			UV2.append(Vector2(stiff, phase))
			C.append(col)
	var stride := segs + 1
	for r in range(n_rings - 1):
		for s in segs:
			var a := base + r * stride + s
			var b := a + 1
			var c_i := a + stride
			var d := c_i + 1
			var n_avg := (N[a] + N[b] + N[c_i] + N[d]).normalized()
			_tri(B, a, b, d, n_avg)
			_tri(B, a, d, c_i, n_avg)
	if cap_tip and float(rads[n_rings - 1]) > 0.008:
		var p_top: Vector3 = pts[n_rings - 1]
		var t_top := ((pts[n_rings - 1] as Vector3) - (pts[n_rings - 2] as Vector3)).normalized()
		var c_top: Color = cols[n_rings - 1]
		var tip_idx := V.size()
		V.append(p_top + t_top * (float(rads[n_rings - 1]) * 0.45))
		N.append(t_top)
		UV0.append(Vector2(0.5, arc * uv_v_per_m))
		UV2.append(Vector2(stiff1, phase))
		C.append(c_top)
		var ring_last := base + (n_rings - 1) * stride
		for s in segs:
			_tri(B, ring_last + s, ring_last + s + 1, tip_idx, t_top)


## Painted-silk scalloped pagoda parasol canopy (Allen Song new7.jpg): radial UV mapped onto gill/rib map, shallow conical-
## catenary profile with central finial knob and scalloped 12-lobe eave wave.
static func _add_parasol_disc(B: Dictionary, ctr: Vector3, n_up: Vector3, rad: float, arch_h: float,
		segs: int, rings: int, col_hub: Color, col_mid: Color, col_rim: Color, phase: float) -> Array:
	if _near:
		segs = 24 if rad < 1.2 else 48          # (two or four to a lobe: thirty-two points caught twelve lobes unevenly)
	var fr := _ortho_frame(n_up)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var up: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var hub_i := V.size()
	V.append(ctr + up * (arch_h * 1.32))
	N.append(up)
	UV0.append(Vector2(0.5, 0.5))
	UV2.append(Vector2(0.55, phase))
	C.append(col_hub)
	var ring_starts: Array[int] = []
	var eave_pts: Array[Vector3] = []
	for ri in range(1, rings + 1):
		var tr := float(ri) / float(rings)
		ring_starts.append(V.size())
		var r_cur := rad * tr
		var dome_y := arch_h * (1.0 - pow(tr, 1.35)) + arch_h * 0.14 * smoothstep(0.76, 1.0, tr)
		var col_r := col_hub.lerp(col_mid, clampf(tr * 1.75, 0.0, 1.0)) if tr < 0.55 else col_mid.lerp(col_rim, clampf((tr - 0.52) / 0.48, 0.0, 1.0))
		var stiff := lerpf(0.52, 0.18, tr)
		for s in range(segs + 1):
			var ang := float(s) / float(segs) * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var dir := e1 * ca + e2 * sa
			var scallop := 1.0 + 0.042 * tr * tr * cos(12.0 * ang)
			var wave_y := arch_h * 0.075 * tr * tr * cos(12.0 * ang)
			var pos := ctr + dir * (r_cur * scallop) + up * (dome_y + wave_y)
			var n_pt := (up * 0.88 + dir * (0.34 * tr)).normalized()
			V.append(pos)
			N.append(n_pt)
			UV0.append(Vector2(0.5 + 0.48 * tr * ca, 0.5 + 0.48 * tr * sa))
			UV2.append(Vector2(stiff, phase))
			C.append(col_r)
			if ri == rings and s < segs and (s % maxi(1, int(segs / 5))) == 0:
				eave_pts.append(pos)
	var r0 := ring_starts[0]
	for s in segs:
		var n_f := (up + N[r0 + s] + N[r0 + s + 1]).normalized()
		_tri(B, hub_i, r0 + s, r0 + s + 1, n_f)
	for ri in range(rings - 1):
		var a0 := ring_starts[ri]
		var b0 := ring_starts[ri + 1]
		for s in segs:
			var a := a0 + s
			var b := a + 1
			var c_i := b0 + s
			var d := c_i + 1
			var n_q := (N[a] + N[b] + N[c_i] + N[d]).normalized()
			_tri(B, a, c_i, d, n_q)
			_tri(B, a, d, b, n_q)
	return eave_pts


## Fluted Oriental pagoda bell-lantern cap (Allen Song new7.jpg left & new4.jpg #5) with glowing inner clapper pearl.
static func _add_bell_cap(B: Dictionary, apex: Vector3, hang_dir: Vector3, height: float, rim_rad: float,
		segs: int, col_crown: Color, col_rim: Color, col_pearl: Color, phase: float, add_pearl := true) -> void:
	if _near and segs < 24:
		segs = 24 if segs > 8 else 16           # (three or two to a flute)
	var fr := _ortho_frame(-hang_dir)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var dn := hang_dir.normalized()
	var up := -dn
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var top_i := V.size()
	V.append(apex)
	N.append(up)
	UV0.append(Vector2(0.5, 0.5))
	UV2.append(Vector2(0.28, phase))
	C.append(col_crown)
	var prof := [[0.24, 0.34], [0.58, 0.62], [0.84, 0.82], [1.0, 1.06]]
	var r_starts: Array[int] = []
	for pi in prof.size():
		var ty: float = prof[pi][0]
		var tr: float = prof[pi][1]
		r_starts.append(V.size())
		var col_p := col_crown.lerp(col_rim, ty)
		for s in range(segs + 1):
			var ang := float(s) / float(segs) * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var dir := e1 * ca + e2 * sa
			var flute := 1.0 + 0.065 * ty * cos(8.0 * ang)
			var flare_y := height * ty - height * 0.04 * ty * cos(8.0 * ang)
			var pos := apex + dn * flare_y + dir * (rim_rad * tr * flute)
			var n_out := (dir * 0.86 + up * (0.45 * (1.0 - 0.6 * ty))).normalized()
			V.append(pos)
			N.append(n_out)
			UV0.append(Vector2(0.5 + 0.47 * ty * ca, 0.5 + 0.47 * ty * sa))
			UV2.append(Vector2(lerpf(0.26, 0.12, ty), phase))
			C.append(col_p)
	var r0 := r_starts[0]
	for s in segs:
		_tri(B, top_i, r0 + s, r0 + s + 1, (up + N[r0 + s]).normalized())
	for pi in range(prof.size() - 1):
		var a0 := r_starts[pi]
		var b0 := r_starts[pi + 1]
		for s in segs:
			var a := a0 + s
			var b := a + 1
			var c_i := b0 + s
			var d := c_i + 1
			_tri(B, a, c_i, d, (N[a] + N[d]).normalized())
			_tri(B, a, d, b, (N[a] + N[b]).normalized())
	if add_pearl:
		_add_dome(B, apex + dn * (height * 0.82), dn, rim_rad * 0.24, rim_rad * 0.34, maxi(6, int(segs / 2)), col_pearl, col_pearl * 1.15, phase)


## Smooth 3D hemisphere / ovoid stamen dome or glowing club bulb.
static func _add_dome(B: Dictionary, base_ctr: Vector3, n_up: Vector3, rad: float, height: float,
		segs: int, col_base: Color, col_tip: Color, phase: float) -> void:
	var fr := _ortho_frame(n_up)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var up: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var rings := 3
	var r_starts: Array[int] = []
	for ri in rings:
		var t := float(ri) / float(rings)
		var phi := t * PI * 0.46
		var r_cur := rad * cos(phi)
		var y_cur := height * sin(phi)
		r_starts.append(V.size())
		var col_r := col_base.lerp(col_tip, sin(phi))
		for s in range(segs + 1):
			var ang := float(s) / float(segs) * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var dir := e1 * ca + e2 * sa
			var n_pt := (dir * cos(phi) + up * maxf(0.18, sin(phi))).normalized()
			V.append(base_ctr + dir * r_cur + up * y_cur)
			N.append(n_pt)
			UV0.append(Vector2(0.5 + 0.45 * cos(phi) * ca, 0.5 + 0.45 * cos(phi) * sa))
			UV2.append(Vector2(0.24, phase))
			C.append(col_r)
	var tip_i := V.size()
	V.append(base_ctr + up * height)
	N.append(up)
	UV0.append(Vector2(0.5, 0.5))
	UV2.append(Vector2(0.20, phase))
	C.append(col_tip)
	for ri in range(rings - 1):
		var a0 := r_starts[ri]
		var b0 := r_starts[ri + 1]
		for s in segs:
			var a := a0 + s
			var b := a + 1
			var c_i := b0 + s
			var d := c_i + 1
			_tri(B, a, b, d, (N[a] + N[d]).normalized())
			_tri(B, a, d, c_i, (N[a] + N[c_i]).normalized())
	var last0 := r_starts[rings - 1]
	for s in segs:
		_tri(B, last0 + s, last0 + s + 1, tip_i, up)


## 3D shell-curved peacock filigree fan (new3.jpg): 4x3 curved shell grid with multi-stop base->mid->crest vertex gradient.
static func _add_curved_fan(B: Dictionary, base_pos: Vector3, aim_dir: Vector3, face_up: Vector3,
		width: float, length: float, cup_arc: float, rc: Rect2,
		col_throat: Color, col_mid: Color, col_crest: Color, cols_n := 4, rows_n := 3) -> void:
	var fwd := aim_dir.normalized()
	var n_mid := (face_up - fwd * fwd.dot(face_up))
	n_mid = n_mid.normalized() if n_mid.length_squared() > 1e-6 else _ortho_frame(fwd)[0]
	var side := fwd.cross(n_mid).normalized()
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var b0 := V.size()
	for r in range(rows_n + 1):
		var tv := float(r) / float(rows_n)
		var arch_drop := -0.18 * length * tv * tv
		var w_row := width * lerpf(0.24, 1.0, smoothstep(0.0, 0.92, tv))
		var col_v := col_throat.lerp(col_mid, clampf(tv * 2.1, 0.0, 1.0)) if tv < 0.48 else col_mid.lerp(col_crest, clampf((tv - 0.45) / 0.55, 0.0, 1.0))
		for c_i in range(cols_n + 1):
			var tu := float(c_i) / float(cols_n)
			var u_sym := (tu - 0.5) * 2.0
			var theta := u_sym * cup_arc * 0.5
			var x_off := sin(theta) * (w_row * 0.5)
			var z_cup := (1.0 - cos(theta)) * (w_row * 0.28)
			var pos := base_pos + fwd * (tv * length) + side * x_off + n_mid * (arch_drop - z_cup)
			var n_pt := (n_mid * cos(theta) + side * (sin(theta) * 0.65) + fwd * (0.22 * tv)).normalized()
			V.append(pos)
			N.append(n_pt)
			UV0.append(Vector2(rc.position.x + tu * rc.size.x, rc.position.y + (1.0 - tv) * rc.size.y))
			C.append(col_v)
	var stride := cols_n + 1
	for r in rows_n:
		for c_i in cols_n:
			var a := b0 + r * stride + c_i
			var b := a + 1
			var c_v := a + stride
			var d := c_v + 1
			var n_q := (N[a] + N[b] + N[c_v] + N[d]).normalized()
			_tri(B, a, b, d, n_q)
			_tri(B, a, d, c_v, n_q)


## 3D arched V-folded botanical frond / royal plantain paddle (never a flat plane!).
static func _add_arched_frond(B: Dictionary, stem_pos: Vector3, out_dir: Vector3, pitch_rad: float, droop_rad: float,
		length: float, width: float, v_fold: float, rc: Rect2,
		col_base: Color, col_mid: Color, col_tip: Color, segs_l := 4, flip_stem_uv := true) -> void:
	var h_dir := Vector3(out_dir.x, 0.0, out_dir.z)
	h_dir = h_dir.normalized() if h_dir.length_squared() > 1e-6 else Vector3.RIGHT
	var side := Vector3(-h_dir.z, 0.0, h_dir.x)
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var b0 := V.size()
	var cur := stem_pos
	var step_l := length / float(segs_l)
	for r in range(segs_l + 1):
		var t := float(r) / float(segs_l)
		var ang := lerpf(pitch_rad, -droop_rad, pow(t, 1.25))
		var tan_r := (h_dir * cos(ang) + Vector3.UP * sin(ang)).normalized()
		var n_up := side.cross(tan_r).normalized()
		if n_up.y < 0.0:
			n_up = -n_up
		var w_cur := width * sin(clampf(0.15 + 0.82 * t, 0.0, 1.0) * PI * 0.88)
		var col_t := col_base.lerp(col_mid, clampf(t * 2.0, 0.0, 1.0)) if t < 0.5 else col_mid.lerp(col_tip, clampf((t - 0.5) * 2.0, 0.0, 1.0))
		var v_uv := (1.0 - t) if flip_stem_uv else t
		for wi in 3:
			var u := float(wi) * 0.5
			var s_x := (u - 0.5) * 2.0
			var fold_y := (1.0 - absf(s_x)) * v_fold * w_cur
			var p_w := cur + side * (s_x * w_cur * 0.5) + n_up * fold_y
			var n_w := (n_up + side * (s_x * 0.32)).normalized()
			V.append(p_w)
			N.append(n_w)
			UV0.append(Vector2(rc.position.x + u * rc.size.x, rc.position.y + v_uv * rc.size.y))
			C.append(col_t)
		if r < segs_l:
			cur += tan_r * step_l
	for r in segs_l:
		for wi in 2:
			var a := b0 + r * 3 + wi
			var b := a + 1
			var c_v := a + 3
			var d := c_v + 1
			var n_q := (N[a] + N[b] + N[c_v] + N[d]).normalized()
			_tri(B, a, b, d, n_q)
			_tri(B, a, d, c_v, n_q)


## 3D upward-cupped multi-whorl blossom chalice (for Flame-Chrysanthemum Candelabra & Iridescent Lotus).
static func _add_cup_whorl(B: Dictionary, ctr: Vector3, n_up: Vector3, rad: float, cup_h: float,
		n_sides: int, spin: float, rc: Rect2, col_ctr: Color, col_rim: Color) -> void:
	var fr := _ortho_frame(n_up)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var up: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	V.append(ctr)
	N.append(up)
	UV0.append(rc.position + rc.size * 0.5)
	C.append(col_ctr)
	for k in n_sides:
		var a := spin + float(k) * TAU / float(n_sides)
		var ca := cos(a)
		var sa := sin(a)
		var dir := e1 * ca + e2 * sa
		var wave := 0.86 + 0.28 * float(k & 1)
		V.append(ctr + dir * rad + up * (cup_h * wave))
		N.append((up * 0.80 + dir * 0.38).normalized())
		UV0.append(rc.position + rc.size * Vector2(0.5 + 0.49 * ca, 0.5 + 0.49 * sa))
		C.append(col_rim)
	for k in n_sides:
		var kn := (k + 1) % n_sides
		_tri(B, base, base + 1 + k, base + 1 + kn, up)



## A chrysanthemum head (the owner, 2026-12-17: the candelabra's blooms, each one eight-sided cone, "come off a little
## blocky"): whorls of separate narrow petals, the outer ones spreading, the inner ones rising and curling in, each petal
## a short curved strip (segs sections) tapering to a point, its texels from the solid heart of its card cell (the cell's
## cut-out read further out frayed every petal into teeth), shaded from tangerine at the heart to crimson at the rim. whorls: [[count, reach (share of rad), rise 0..1], ...]
static func _add_mum_head(B: Dictionary, ctr: Vector3, n_up: Vector3, rad: float, hero: bool,
		spin: float, rc: Rect2, col_ctr: Color, col_rim: Color) -> void:
	var fr := _ortho_frame(n_up)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var up: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var whorls: Array = [[26, 1.0, 0.10], [20, 0.82, 0.42], [14, 0.62, 0.74], [9, 0.40, 1.0]] if hero else [[16, 1.0, 0.16], [11, 0.70, 0.60]]
	var segs := 3 if hero else 2
	for wi in whorls.size():
		var wd: Array = whorls[wi]
		var cnt := int(wd[0])
		var reach := rad * float(wd[1])
		var rise := float(wd[2])
		var half := PI / float(cnt)
		for k in cnt:
			var a := spin + float(wi) * half + float(k) * TAU / float(cnt) + sin(float(k) * 2.7 + spin) * half * 0.25
			var dir := e1 * cos(a) + e2 * sin(a)
			var side := up.cross(dir).normalized()
			# a petal's width: a whorl's ring of petals overlaps a little at its widest (two thirds out)
			var w_max := reach * half * 0.95
			var p := ctr + up * (rad * 0.04 * float(wi))
			var base := V.size()
			var ln := reach * (0.92 + 0.16 * absf(sin(float(k) * 1.9 + spin)))
			for si in range(segs + 1):
				var t := float(si) / float(segs)
				var w := w_max * (0.40 + 0.60 * sin(clampf(t * 1.6, 0.0, 1.0) * PI * 0.5)) * (1.0 - 0.58 * t * t)
				# the rise: from the whorl's own angle at the base, curling up and in toward the tip
				var th := lerpf(0.10, 1.25, rise) + t * (0.45 + 0.55 * rise)
				var tng := (dir * cos(th) + up * sin(th)).normalized()
				var nrm := side.cross(tng).normalized()
				if nrm.dot(up) < 0.0:
					nrm = -nrm
				var col := col_ctr.lerp(col_rim, clampf(t * t * 1.3 + 0.22 * float(whorls.size() - 1 - wi), 0.0, 1.0)) * lerpf(0.86, 1.08, t)
				for sd: float in [-1.0, 1.0]:
					V.append(p + side * (w * sd))
					N.append((nrm * 0.78 + up * 0.22).normalized())
					var au := a + sd * half * 0.85
					var rho := 0.03 + 0.10 * t
					UV0.append(rc.position + rc.size * Vector2(0.5 + rho * cos(au), 0.5 + rho * sin(au)))
					C.append(col)
				if si < segs:
					p += tng * (ln / float(segs))
			for si in segs:
				var i0 := base + si * 2
				var nn := N[i0]
				_tri(B, i0, i0 + 1, i0 + 3, nn)
				_tri(B, i0, i0 + 3, i0 + 2, nn)


## the same head as it is drawn now: a petal comes to a point, is channelled along its middle, and wears a slice of the ribbed cap from its heart to its rim
## (material silk_petal, which moves with the stem that bears the head: stiff, phase)
const PETAL_AT := [[0.0, 0.30, 0.62, 0.88], [0.0, 0.52]]            # (near; past 90 m)
const PETAL_WIDE := [[0.40, 0.82, 0.98, 0.62], [0.46, 1.06]]


static func _add_mum_head_near(B: Dictionary, ctr: Vector3, n_up: Vector3, rad: float, hero: bool,
		spin: float, col_ctr: Color, col_rim: Color, stiff: float, phase: float) -> void:
	var fr := _ortho_frame(n_up)
	var e1: Vector3 = fr[0]
	var e2: Vector3 = fr[1]
	var up: Vector3 = fr[2]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var whorls: Array = [[26, 1.0, 0.10], [20, 0.82, 0.42], [14, 0.62, 0.74], [9, 0.40, 1.0]] if hero else [[16, 1.0, 0.16], [11, 0.70, 0.60]]
	if not _near:
		whorls = [[18, 1.0, 0.12], [13, 0.74, 0.54], [8, 0.46, 0.92]]
	var at_t: Array = PETAL_AT[0 if _near else 1]
	var wide: Array = PETAL_WIDE[0 if _near else 1]
	var last := at_t.size() - 1
	for wi in whorls.size():
		var wd: Array = whorls[wi]
		var cnt := int(wd[0])
		var reach := rad * float(wd[1])
		var rise := float(wd[2])
		var half := PI / float(cnt)
		var older := 0.22 * float(whorls.size() - 1 - wi)
		for k in cnt:
			var a := spin + float(wi) * half + float(k) * TAU / float(cnt) + sin(float(k) * 2.7 + spin) * half * 0.25
			var dir := e1 * cos(a) + e2 * sin(a)
			var side := up.cross(dir).normalized()
			var w_max := reach * half * 1.05
			var ln := reach * (0.92 + 0.16 * absf(sin(float(k) * 1.9 + spin)))
			var p := ctr + up * (rad * 0.04 * float(wi))
			var base := V.size()
			# (its slice of the cap: from any of its sides, as wide there as the petal is for its length)
			var au := spin * 3.0 + float(k) * 2.39996 + float(wi)
			var ax := Vector2(cos(au), sin(au))
			var t0 := 0.0
			for si in last + 2:
				var tip := si > last
				var t := 1.0 if tip else float(at_t[si])
				var th_m := lerpf(0.10, 1.25, rise) + 0.5 * (t0 + t) * (0.45 + 0.55 * rise)
				p += (dir * cos(th_m) + up * sin(th_m)) * (ln * (t - t0))
				t0 = t
				var th := lerpf(0.10, 1.25, rise) + t * (0.45 + 0.55 * rise)
				var nrm := side.cross((dir * cos(th) + up * sin(th)).normalized()).normalized()
				if nrm.dot(up) < 0.0:
					nrm = -nrm
				nrm = nrm * 0.78 + up * 0.22
				var col := col_ctr.lerp(col_rim, clampf(t * t * 1.3 + older, 0.0, 1.0)) * lerpf(0.60, 1.08, smoothstep(0.0, 0.55, t))
				var on := Vector2(0.5, 0.5) + ax * lerpf(0.09, 0.43, t)
				for sd: float in ([0.0] if tip else [-1.0, 1.0]):
					var w := 0.0 if tip else w_max * float(wide[si])
					V.append(p + side * (w * sd))
					N.append((nrm - side * (0.36 * sd)).normalized())
					UV0.append(on + Vector2(-ax.y, ax.x) * (sd * w / ln * 0.34))
					UV2.append(Vector2(lerpf(stiff, stiff * 0.7, t), phase))
					C.append(col)
			for si in last:
				var i0 := base + si * 2
				_tri(B, i0, i0 + 1, i0 + 3, N[i0])
				_tri(B, i0, i0 + 3, i0 + 2, N[i0])
			_tri(B, base + last * 2, base + last * 2 + 1, base + last * 2 + 2, N[base + last * 2])


## a chrysanthemum's head on its stem's end, with its heart: from close by the heart sits among the inner petals (it showed as a collar under the outer ones)
## and a green cup holds the petals' feet
static func _add_bloom(petals: Dictionary, wood: Dictionary, at: Vector3, aim: Vector3, diam: float, rad: float, hero: bool, spin: float, rc: Rect2,
		hot: Color, rim: Color, gold: Color, leaf: Color, round_n: int, stiff: float, sway: float, heart_phase: float) -> void:
	if not near_on:
		_add_mum_head(petals, at, aim, rad, hero, spin, rc, hot, rim)
		_add_dome(wood, at + aim * (diam * 0.04), aim, diam * (0.21 if round_n != 10 else 0.20), diam * (0.19 if round_n != 10 else 0.18), round_n, hot, gold, heart_phase)
		return
	_add_mum_head_near(petals, at, aim, rad, hero, spin, hot, rim, stiff, sway)
	_add_dome(wood, at + aim * (diam * 0.10), aim, diam * 0.13, diam * 0.16, 10 if _near else 6, hot, gold, sway)
	if _near:
		_add_dome(wood, at + aim * (diam * 0.045), -aim, diam * 0.155, diam * 0.17, 10, leaf, leaf * 0.7, sway)


# =================================================================================
# 1. SPECIES 38: silkparasol — Painted-Silk Pagoda Parasol Tree (5 Growth Stages)
# =================================================================================
static func _build_silkparasol(variant: int, hero: bool, stage_i := 3) -> Dictionary:
	var seed0 := 3800 + variant * 97 + stage_i * 409
	var h0 := KRand.mix32(seed0)
	var wood := _new_buf()
	var silk := _new_buf()
	var pals := [
		[Color(1.25, 0.72, 0.14), Color(0.92, 0.20, 0.14), Color(0.46, 0.08, 0.28)],
		[Color(1.18, 0.64, 0.30), Color(0.84, 0.14, 0.46), Color(0.20, 0.10, 0.48)],
		[Color(0.52, 0.96, 0.88), Color(0.16, 0.40, 0.92), Color(0.28, 0.10, 0.56)],
	]
	var pal: Array = pals[variant % pals.size()]
	var c_wood_lo := Color(0.32, 0.20, 0.28)
	var c_wood_hi := Color(0.68, 0.54, 0.58)

	# Seedling (0) & Sapling (1): tender single-shoot parasol bud / slender young umbrella sapling
	if stage_i <= 1:
		var is_sap := (stage_i == 1)
		var H_y := lerpf(0.58, 0.82, KRand.unit(h0)) if not is_sap else lerpf(1.85, 2.45, KRand.unit(h0))
		var r0_y := 0.052 if not is_sap else 0.115
		var lean_y := 0.12 if not is_sap else 0.42
		var az_y := KRand.unit(KRand.mix32(h0 + 3)) * TAU
		var pts_y := [
			Vector3(0.0, -0.10, 0.0),
			Vector3(cos(az_y) * lean_y * 0.45, H_y * 0.52, sin(az_y) * lean_y * 0.45),
			Vector3(cos(az_y) * lean_y, H_y, sin(az_y) * lean_y),
		]
		var c_shoot := Color(0.42, 0.38, 0.26) if not is_sap else c_wood_lo
		_add_tube(wood, pts_y, [r0_y * 1.18, r0_y * 0.72, r0_y * 0.38], [c_shoot, c_wood_hi, c_wood_hi], 6, 1.5, 0.5, 1.0, 0.25, 0.0)
		var tip_y: Vector3 = pts_y[2]
		var r_umb := 0.36 if not is_sap else 1.02
		var arch_k := 0.38 if not is_sap else 0.26
		_add_parasol_disc(silk, tip_y - Vector3.UP * 0.03, (Vector3.UP + Vector3(cos(az_y), 0.0, sin(az_y)) * 0.12).normalized(),
			r_umb, r_umb * arch_k, 16, 3, (pal[0] as Color) * 1.12, (pal[1] as Color) * 1.08, pal[2] as Color, 0.3)
		if is_sap:
			var side_p: Vector3 = (pts_y[1] as Vector3) + Vector3(-cos(az_y) * 0.52, 0.38, -sin(az_y) * 0.52)
			_add_tube(wood, [pts_y[1], side_p], [0.055, 0.026], [c_wood_lo, c_wood_hi], 5, 1.0, 0.6, 0.65, 0.22, 0.9)
			_add_parasol_disc(silk, side_p - Vector3.UP * 0.02, Vector3.UP, 0.52, 0.15, 14, 2, pal[0] as Color, pal[1] as Color, pal[2] as Color, 0.9)
		return {
			"H": H_y + 0.35, "crown_r": r_umb + 0.3,
			"parts": _pack_parts([[_commit_mesh(wood, true), "bark_agate"], [_commit_mesh(silk, true), "silk_parasol"]]),
		}

	var is_juv := (stage_i == 2)
	var is_vet := (stage_i == 4)
	var H := lerpf(5.0, 6.4, KRand.unit(h0)) if is_juv else (lerpf(15.2, 18.2, KRand.unit(h0)) if is_vet else lerpf(11.0, 14.8, KRand.unit(h0)))
	var n_stems := 2 if is_juv else (4 if is_vet else (3 if (variant != 1) else 2))
	var seg_w := 8 if hero else 5
	var seg_p := 32 if hero else 14
	var rings_p := 4 if hero else 2
	var bole_k := 0.58 if is_juv else (1.38 if is_vet else 1.0)
	var rad_k := 0.54 if is_juv else (1.28 if is_vet else 1.0)

	for si in n_stems:
		var hs := KRand.mix32(seed0 + si * 31 + 7)
		var az := float(si) * TAU / float(n_stems) + KRand.unit(hs) * 0.7
		var lean := lerpf(1.4, 2.8, KRand.unit(KRand.mix32(hs + 1))) * (0.52 if is_juv else (1.32 if is_vet else 1.0))
		var top_y := H * lerpf(0.70, 1.0, float(si + 1) / float(n_stems))
		var pts := []
		var rads := []
		var cols := []
		var n_seg := 7 if hero else 4
		for k in range(n_seg + 1):
			var t := float(k) / float(n_seg)
			var sway_s := sin(t * PI * 1.15) * lean * 0.55 + t * t * lean
			var px := cos(az + 0.35 * sin(t * 2.6)) * sway_s
			var pz := sin(az + 0.35 * sin(t * 2.6)) * sway_s
			var py := lerpf(-0.22, top_y, t)
			pts.append(Vector3(px, py, pz))
			var flare := (1.36 if is_vet else 1.18) if k == 0 else 1.0
			rads.append(lerpf(0.34, 0.085, pow(t, 0.72)) * bole_k * flare)
			cols.append(c_wood_lo.lerp(c_wood_hi, t))
		_add_tube(wood, pts, rads, cols, seg_w, 2.0, 0.35, 1.0, 0.35, float(si) * 1.7, 5 if is_vet else 0, 0.08 if is_vet else 0.0, true)
		var tip: Vector3 = pts[pts.size() - 1]
		var n_tilt := (Vector3.UP + Vector3(cos(az), 0.0, sin(az)) * 0.14).normalized()
		var r_main := lerpf(2.8, 4.3, float(si + 1) / float(n_stems)) * rad_k
		var c_shift := 0.88 + 0.24 * KRand.unit(KRand.mix32(hs + 2))
		var eaves := _add_parasol_disc(silk, tip - Vector3.UP * 0.08, n_tilt, r_main, r_main * 0.22, seg_p, rings_p,
			(pal[0] as Color) * c_shift, (pal[1] as Color) * c_shift, pal[2] as Color, float(si))
		if not is_juv:
			var n_arms := 2 if is_vet else 1
			for ai in n_arms:
				var frac_a := 0.58 if ai == 0 else 0.36
				var mid_i := maxi(1, int(n_seg * frac_a))
				var p_mid: Vector3 = pts[mid_i]
				var az2 := az + ((1.15 if (si & 1) == 0 else -1.15) * (1.0 if ai == 0 else -1.25))
				var arm_reach := 1.85 * rad_k * (1.0 if ai == 0 else 0.82)
				var arm_end := p_mid + Vector3(cos(az2) * arm_reach, 1.25 * (1.0 if ai == 0 else 0.85), sin(az2) * arm_reach)
				_add_tube(wood, [p_mid, 0.5 * (p_mid + arm_end) + Vector3(0, -0.15, 0), arm_end],
					[0.14 * bole_k, 0.09 * bole_k, 0.055 * bole_k], [c_wood_lo.lerp(c_wood_hi, 0.5), c_wood_hi, c_wood_hi], maxi(4, seg_w - 2),
					1.0, 0.4, 0.65, 0.25, float(si + ai) + 0.6, 0, 0.0, true)
				var r_sub := r_main * (0.62 if ai == 0 else 0.48)
				var n_sub_t := (Vector3.UP + Vector3(cos(az2), 0.0, sin(az2)) * 0.17).normalized()
				_add_parasol_disc(silk, arm_end - Vector3.UP * 0.05, n_sub_t, r_sub, r_sub * 0.23,
					maxi(12, int(seg_p * 0.75)), rings_p, pal[0] as Color, pal[1] as Color, pal[2] as Color, float(si + ai) + 0.6)
		if hero and not is_juv:
			var n_dr := mini(4 if is_vet else 3, eaves.size())
			for ei in n_dr:
				var ep: Vector3 = eaves[ei]
				var drop_l := (0.75 + 0.45 * float((ei + si) % 3)) * (1.22 if is_vet else 1.0)
				var dp := ep - Vector3.UP * drop_l
				_add_tube(wood, [ep, dp], [0.016, 0.012], [Color(0.75, 0.58, 0.25), Color(0.95, 0.75, 0.30)], 4, 1.0, 1.0, 0.22, 0.08, float(ei))
				_add_bell_cap(silk, dp, Vector3.DOWN, 0.36, 0.16, 8, pal[0] as Color, pal[1] as Color, Color(1.35, 1.05, 0.45), float(ei))
	return {
		"H": H + 1.2,
		"crown_r": 6.2 * rad_k,
		"parts": _pack_parts([[_commit_mesh(wood, true), "bark_agate"], [_commit_mesh(silk, true), "silk_parasol"]]),
	}


# =================================================================================
# 2. SPECIES 39: peacockfan — Porcelain Filigree Peacock-Fan Tree (5 Growth Stages)
# =================================================================================
static func _build_peacockfan(variant: int, hero: bool, stage_i := 3) -> Dictionary:
	var seed0 := 3900 + variant * 113 + stage_i * 397
	var h0 := KRand.mix32(seed0)
	var wood := _new_buf()
	var fans := _new_buf()
	var c_sapphire := Color(0.012, 0.055, 0.62)
	var c_cobalt := Color(0.022, 0.22, 0.88)
	var c_amber := Color(1.08, 0.24, 0.015)
	var c_gold := Color(1.22, 0.62, 0.04)

	if stage_i <= 1:
		var is_sap := (stage_i == 1)
		var H_y := lerpf(0.50, 0.72, KRand.unit(h0)) if not is_sap else lerpf(1.65, 2.25, KRand.unit(h0))
		var r0_y := 0.065 if not is_sap else 0.14
		_add_tube(wood, [Vector3(0, -0.08, 0), Vector3(0.06, H_y * 0.48, 0.02), Vector3(0.02, H_y * 0.82, -0.03)],
			[r0_y * 1.2, r0_y * 0.75, r0_y * 0.42], [c_sapphire, c_cobalt, c_amber], 5, 1.5, 0.6, 1.0, 0.35, 0.0)
		var nf_y := 2 if not is_sap else 4
		for fi in nf_y:
			var az_f := float(fi) * TAU / float(nf_y) + 0.4
			var aim_y := Vector3(cos(az_f) * 0.72, 0.68, sin(az_f) * 0.72).normalized()
			var face_y := (Vector3.UP * 0.62 + Vector3(cos(az_f), 0.0, sin(az_f)) * 0.78).normalized()
			var fw_y := 0.56 if not is_sap else 1.28
			_add_curved_fan(fans, Vector3(0.02, H_y * 0.76, -0.02), aim_y, face_y, fw_y, fw_y * 0.92, 1.05,
				LACEFAN_CELLS[fi % LACEFAN_CELLS.size()], c_gold, c_cobalt, c_sapphire, 3, 2)
		return {
			"H": H_y + 0.45, "crown_r": 0.6 if not is_sap else 1.4,
			"parts": _pack_parts([[_commit_mesh(wood, true), "bark_filigree"], [_commit_mesh(fans, false), "card_peacockfan"]]),
		}

	var is_juv := (stage_i == 2)
	var is_vet := (stage_i == 4)
	var H := lerpf(4.2, 5.4, KRand.unit(h0)) if is_juv else (lerpf(11.8, 14.2, KRand.unit(h0)) if is_vet else lerpf(8.2, 11.0, KRand.unit(h0)))
	var bole_k := 0.56 if is_juv else (1.42 if is_vet else 1.0)
	var rad_k := 0.55 if is_juv else (1.30 if is_vet else 1.0)
	var seg_w := 8 if hero else 5
	var bole_pts := []
	var bole_r := []
	var bole_c := []
	var lean_a := float(variant + stage_i) * 2.1
	var trunk_top := H * (0.50 if is_juv else (0.38 if is_vet else 0.44))
	for k in 6:
		var t := float(k) / 5.0
		var bend := sin(t * PI * 0.9) * (0.45 if is_juv else (1.25 if is_vet else 0.85))
		bole_pts.append(Vector3(cos(lean_a) * bend, lerpf(-0.20, trunk_top, t), sin(lean_a) * bend))
		bole_r.append(lerpf(0.54, 0.26, pow(t, 0.65)) * bole_k * ((1.35 if is_vet else 1.22) if k == 0 else 1.0))
		bole_c.append(c_sapphire.lerp(c_cobalt, t * 0.55))
	_add_tube(wood, bole_pts, bole_r, bole_c, seg_w, 2.5, 0.42, 1.0, 0.62, 0.0, 6, 0.08 if is_vet else 0.06, true)
	var fork_origin: Vector3 = bole_pts[bole_pts.size() - 1]
	var n_boughs := 3 if is_juv else ((8 if hero else 6) if is_vet else (6 if hero else 5))
	for bi in n_boughs:
		var hb := KRand.mix32(seed0 + bi * 43 + 11)
		var az := float(bi) * TAU / float(n_boughs) + (KRand.unit(hb) - 0.5) * 0.42
		var reach := lerpf(2.2, 3.6, KRand.unit(KRand.mix32(hb + 1))) * rad_k
		var b_top := H * lerpf(0.74, 0.98, KRand.unit(KRand.mix32(hb + 2)))
		var b_pts := []
		var b_r := []
		var b_c := []
		var nb_s := 5 if hero else 3
		for k in range(nb_s + 1):
			var t := float(k) / float(nb_s)
			var r_out := reach * pow(t, 0.78)
			var y_b := lerpf(fork_origin.y - 0.2, b_top, smoothstep(0.0, 1.0, t))
			b_pts.append(Vector3(fork_origin.x + cos(az) * r_out, y_b, fork_origin.z + sin(az) * r_out))
			b_r.append(lerpf(0.21, 0.065, t) * bole_k)
			b_c.append(c_cobalt.lerp(c_amber, smoothstep(0.32, 1.0, t)))
		_add_tube(wood, b_pts, b_r, b_c, maxi(6, seg_w - 2), 1.5, 0.5, 0.62, 0.22, float(bi) * 1.1, 0, 0.0, true)
		var b_mid: Vector3 = b_pts[maxi(1, int(nb_s / 2))]
		var n_sub_fans := (2 if hero else 2) if is_juv else (4 if hero else 2)
		for fi in n_sub_fans:
			var hf := KRand.mix32(hb + fi * 19 + 5)
			var is_lower := (fi == n_sub_fans - 1) and hero and not is_juv
			var yaw_f := az + (float(fi) - 0.5 * float(n_sub_fans - 1)) * 0.62
			var aim := Vector3(cos(yaw_f) * 0.84, lerpf(0.38, 0.76, float(fi) / float(n_sub_fans)), sin(yaw_f) * 0.84).normalized()
			var f_w := lerpf(3.1, 4.1, KRand.unit(hf)) * rad_k * (0.78 if is_lower else 1.0) * (1.0 if hero else 1.18)
			var f_l := f_w * 0.88
			var rc: Rect2 = LACEFAN_CELLS[(bi * 4 + fi) % LACEFAN_CELLS.size()]
			# on the bough's own curve, stepping back from its tip (b_end - out_d x d left the bough for fi > 0: its fans hung off
			# the wood, 2026-12-14); the lower fan at its middle
			var back := clampf(0.28 * float(fi) * rad_k / maxf(reach, 0.01), 0.0, 0.6) * float(nb_s)
			var bk := clampi(int(floor(float(nb_s) - back)), 0, nb_s - 1)
			var anchor: Vector3 = b_mid if is_lower else (b_pts[bk] as Vector3).lerp(b_pts[bk + 1] as Vector3, (float(nb_s) - back) - float(bk))
			var face_n := (Vector3.UP * 0.55 + Vector3(cos(yaw_f), 0.0, sin(yaw_f)) * 0.84).normalized()
			_add_curved_fan(fans, anchor, aim, face_n, f_w, f_l, 1.15, rc,
				c_amber, c_cobalt, c_sapphire, 4 if hero else 2, 3 if hero else 2)
			if hero:
				_add_dome(wood, anchor + aim * (f_l * 0.64), face_n, 0.11 * rad_k, 0.13 * rad_k, 6, c_amber, c_gold, float(bi))
	return {
		"H": H + 1.8 * rad_k,
		"crown_r": 6.0 * rad_k,
		"parts": _pack_parts([[_commit_mesh(wood, true), "bark_filigree"], [_commit_mesh(fans, false), "card_peacockfan"]]),
	}


# =================================================================================
# 3. SPECIES 40: chrysanthemum — Imperial Flame-Chrysanthemum Candelabra (5 Stages)
# =================================================================================
static func _build_chrysanthemum(variant: int, hero: bool, stage_i := 3) -> Dictionary:
	var seed0 := 4000 + variant * 131 + stage_i * 431
	var h0 := KRand.mix32(seed0)
	var wood := _new_buf()
	var petals := _new_buf()
	var c_jade_lo := Color(0.045, 0.20, 0.19)
	var c_jade_hi := Color(0.18, 0.38, 0.22)
	var c_crimson := Color(0.68, 0.025, 0.012)
	var c_tangerine := Color(0.92, 0.13, 0.015)
	var c_saffron := Color(1.12, 0.62, 0.025)

	if stage_i <= 1:
		var is_sap := (stage_i == 1)
		var H_y := lerpf(0.42, 0.58, KRand.unit(h0)) if not is_sap else lerpf(1.35, 1.80, KRand.unit(h0))
		var nb_y := 1 if not is_sap else 2
		for bi in nb_y:
			var a0 := float(bi) * PI
			var r_b := 0.0 if not is_sap else 0.11
			_add_tube(wood,
				[Vector3(cos(a0) * r_b, -0.06, sin(a0) * r_b), Vector3(cos(a0 + 1.2) * r_b, H_y * 0.5, sin(a0 + 1.2) * r_b), Vector3(0.0, H_y * 0.84, 0.0)],
				[0.09, 0.075, 0.065], [c_jade_lo, c_jade_hi, c_jade_hi], 5, 1.0, 0.6, 1.0, 0.35, float(bi))
		var nc_y := 1 if not is_sap else 3
		for ci in nc_y:
			var az_c := float(ci) * TAU / float(nc_y) + 0.3
			var rr := 0.0 if ci == 0 else 0.34
			var cpos := Vector3(cos(az_c) * rr, H_y * (0.94 if ci == 0 else 0.78), sin(az_c) * rr)
			if rr > 0.01:
				_add_tube(wood, [Vector3(0, H_y * 0.55, 0), cpos], [0.055, 0.05], [c_jade_lo, c_jade_hi], 4, 1.0, 0.6, 0.5, 0.25, float(ci))
			var na := (Vector3.UP + Vector3(cos(az_c), 0.0, sin(az_c)) * (0.35 if rr > 0.0 else 0.0)).normalized()
			var dm := 0.42 if not is_sap else 0.72
			_add_bloom(petals, wood, cpos, na, dm, dm * 0.72, is_sap, float(ci), SPIDERLILY_CELLS[ci % SPIDERLILY_CELLS.size()],
				c_tangerine, c_crimson, c_saffron, c_jade_hi, 10, 0.25, float(ci), float(ci))
		return {
			"H": H_y + 0.35, "crown_r": 0.45 if not is_sap else 0.95,
			"parts": _pack_parts([[_commit_mesh(wood, true), "bark_jade_succulent"], [_commit_mesh(petals, near_on), "silk_petal" if near_on else "card_chrysanthemum"]]),
		}

	var is_juv := (stage_i == 2)
	var is_vet := (stage_i == 4)
	var H := lerpf(3.1, 4.0, KRand.unit(h0)) if is_juv else (lerpf(8.5, 10.2, KRand.unit(h0)) if is_vet else lerpf(5.6, 7.8, KRand.unit(h0)))
	var bole_k := 0.60 if is_juv else (1.35 if is_vet else 1.0)
	var seg_w := 7 if hero else 4
	var n_braid := 3 if is_juv else ((5 if hero else 4) if is_vet else (4 if hero else 3))
	for bi in n_braid:
		var a0 := float(bi) * TAU / float(n_braid)
		var b_pts := []
		var b_r := []
		var b_c := []
		var ns := 7 if hero else 4
		for k in range(ns + 1):
			var t := float(k) / float(ns)
			var twist := a0 + t * PI * 1.65
			var rad_ring := (lerpf(0.34, 0.24, sin(t * PI)) + 0.18 * smoothstep(0.65, 1.0, t)) * bole_k
			b_pts.append(Vector3(cos(twist) * rad_ring, lerpf(-0.16, H * 0.50, t), sin(twist) * rad_ring))
			b_r.append(lerpf(0.28, 0.17, t) * bole_k)
			b_c.append(c_jade_lo.lerp(c_jade_hi, t))
		_add_tube(wood, b_pts, b_r, b_c, seg_w, 1.5, 0.45, 1.0, 0.55, float(bi) * 0.8, 5, 0.08, true)

	var tiers: Array
	if is_juv:
		tiers = [[0.56, 5, 0.92], [0.80, 3, 0.52], [0.98, 1, 0.0]]
	elif is_vet:
		tiers = [[0.46, 10, 2.05], [0.64, 9, 1.62], [0.80, 7, 1.12], [0.95, 4, 0.48]] if hero else [[0.50, 8, 1.85], [0.74, 5, 1.25], [0.96, 2, 0.35]]
	else:
		tiers = [[0.50, 8, 1.60], [0.68, 7, 1.25], [0.85, 5, 0.82], [0.99, 2, 0.30]] if hero else [[0.55, 6, 1.45], [0.78, 4, 0.95], [0.98, 1, 0.0]]
	var cup_idx := 0
	for ti in tiers.size():
		var td: Array = tiers[ti]
		var ty := H * float(td[0])
		var cnt := int(td[1])
		var ring_r := float(td[2]) * (H / 6.6)
		for ci in cnt:
			var hc := KRand.mix32(seed0 + cup_idx * 29 + 13)
			cup_idx += 1
			var az := float(ci) * TAU / float(maxi(1, cnt)) + float(ti) * 0.55 + (KRand.unit(hc) - 0.5) * 0.22
			var r_here := ring_r * lerpf(0.90, 1.10, KRand.unit(KRand.mix32(hc + 1)))
			var cup_pos := Vector3(cos(az) * r_here, ty + (KRand.unit(KRand.mix32(hc + 2)) - 0.5) * 0.26, sin(az) * r_here)
			var stem_root := Vector3(cos(az) * (r_here * 0.25), maxf(H * 0.35, cup_pos.y - 1.30 * bole_k), sin(az) * (r_here * 0.25))
			_add_tube(wood, [stem_root, 0.5 * (stem_root + cup_pos) + Vector3(cos(az) * 0.22, -0.1, sin(az) * 0.22), cup_pos],
				[0.15 * bole_k, 0.12 * bole_k, 0.15 * bole_k], [c_jade_lo, c_jade_hi, c_jade_hi], maxi(4, seg_w - 2), 1.0, 0.5, 0.55, 0.24, float(cup_idx) * 0.5)
			var n_aim := (Vector3.UP * 0.82 + Vector3(cos(az), 0.0, sin(az)) * (0.58 if ring_r > 0.4 else 0.18)).normalized()
			var diam := lerpf(1.22, 1.62, KRand.unit(KRand.mix32(hc + 3))) * (0.72 if is_juv else (1.16 if is_vet else 1.0)) * (1.0 if hero else 1.25)
			var rc: Rect2 = SPIDERLILY_CELLS[cup_idx % SPIDERLILY_CELLS.size()]
			# a chrysanthemum head of separate curling petals (was one eight-sided cone, and a second inside it on a hero)
			_add_bloom(petals, wood, cup_pos, n_aim, diam, diam * 0.80, hero, KRand.unit(hc) * TAU, rc,
				c_tangerine, c_crimson, c_saffron, c_jade_hi, 12 if hero else 8, 0.24, float(cup_idx) * 0.5, float(cup_idx))
	return {
		"H": H + 1.2,
		"crown_r": 2.9 * (H / 6.6),
		"parts": _pack_parts([[_commit_mesh(wood, true), "bark_jade_succulent"], [_commit_mesh(petals, near_on), "silk_petal" if near_on else "card_chrysanthemum"]]),
	}


# =================================================================================
# 4. SPECIES 41: pagodabell — Jade & Orchid Pagoda Bell-Chime Stalks (5 Stages)
# =================================================================================
static func _build_pagodabell(variant: int, hero: bool, stage_i := 3) -> Dictionary:
	var seed0 := 4100 + variant * 149 + stage_i * 443
	var h0 := KRand.mix32(seed0)
	var stalks := _new_buf()
	var bells := _new_buf()
	var c_stalk_lo := Color(0.28, 0.12, 0.32)
	var c_stalk_hi := Color(0.24, 0.56, 0.34)

	var H: float
	var n_stalks: int
	var n_bells: int
	var bole_k: float
	match stage_i:
		0:
			H = lerpf(0.45, 0.65, KRand.unit(h0)); n_stalks = 1; n_bells = 1; bole_k = 0.45
		1:
			H = lerpf(1.35, 1.85, KRand.unit(h0)); n_stalks = 1; n_bells = 2; bole_k = 0.65
		2:
			H = lerpf(2.8, 3.8, KRand.unit(h0)); n_stalks = 2; n_bells = 4 if hero else 3; bole_k = 0.80
		4:
			H = lerpf(7.6, 9.4, KRand.unit(h0)); n_stalks = 5 if hero else 3; n_bells = 9 if hero else 5; bole_k = 1.25
		_:
			H = lerpf(4.8, 7.0, KRand.unit(h0)); n_stalks = 3 if hero else 2; n_bells = 7 if hero else 4; bole_k = 1.0

	var seg_s := 6 if hero else 4
	for si in n_stalks:
		var is_orchid := ((si + stage_i) & 1) == 1
		var c_bell_top := Color(0.92, 0.22, 0.72) if is_orchid else Color(0.56, 1.05, 0.10)
		var c_bell_rim := Color(0.46, 0.18, 0.96) if is_orchid else Color(1.08, 0.92, 0.16)
		var c_pearl := Color(1.35, 0.55, 1.05) if is_orchid else Color(1.38, 1.05, 0.32)
		var hs := KRand.mix32(seed0 + si * 37 + 9)
		var az := float(si) * TAU / float(n_stalks) + KRand.unit(hs) * 0.5
		var st_h := H * (1.0 if n_stalks == 1 else lerpf(0.72, 1.0, float(si + 1) / float(n_stalks)))
		var lean := lerpf(0.55, 1.15, KRand.unit(KRand.mix32(hs + 1))) * (H / 5.8)
		var pts := []
		var rads := []
		var cols := []
		var ns := 8 if (hero and stage_i >= 2) else 4
		for k in range(ns + 1):
			var t := float(k) / float(ns)
			var s_curve := sin(t * PI * 1.35) * lean * 0.55 + t * t * lean * 0.65
			pts.append(Vector3(cos(az) * s_curve, lerpf(-0.12, st_h, t), sin(az) * s_curve))
			rads.append(lerpf(0.11, 0.028, pow(t, 0.8)) * bole_k * (1.25 if k == 0 else 1.0))
			cols.append(c_stalk_lo.lerp(c_stalk_hi, t))
		_add_tube(stalks, pts, rads, cols, seg_s, 1.0, 0.7, 1.0, 0.18, float(si) * 1.4)
		for bi in n_bells:
			var tb := 0.92 if n_bells == 1 else lerpf(0.38, 0.98, float(bi) / float(maxi(1, n_bells - 1)))
			var idx_f := tb * float(ns)
			var i0 := mini(ns - 1, int(floor(idx_f)))
			var frac := idx_f - float(i0)
			var p_node := (pts[i0] as Vector3).lerp(pts[i0 + 1] as Vector3, frac)
			var b_az := az + float(bi) * 2.25
			var ped_len := lerpf(0.52, 0.24, tb) * bole_k
			var ped_tip := p_node + Vector3(cos(b_az) * ped_len, 0.06 - 0.12 * ped_len, sin(b_az) * ped_len)
			if hero or stage_i <= 1:
				_add_tube(stalks, [p_node, 0.5 * (p_node + ped_tip) + Vector3(0, 0.06 * bole_k, 0), ped_tip],
					[0.030 * bole_k, 0.020 * bole_k, 0.014 * bole_k], [c_stalk_hi, c_stalk_hi, c_stalk_hi], 4, 1.0, 1.0, 0.30, 0.14, float(si + bi))
			var b_scale := lerpf(1.05, 0.64, tb) * bole_k * (1.0 if hero else 1.22)
			_add_bell_cap(bells, ped_tip, Vector3(cos(b_az) * 0.12, -1.0, sin(b_az) * 0.12).normalized(),
				0.62 * b_scale, 0.30 * b_scale, 12 if hero else 8, c_bell_top, c_bell_rim, c_pearl, float(si + bi))
	return {
		"H": H + 0.5,
		"crown_r": maxf(0.55, 2.2 * (H / 5.8)),
		"parts": _pack_parts([[_commit_mesh(stalks, true), "bark_jade_bamboo"], [_commit_mesh(bells, true), "silk_bell"]]),
	}


# =================================================================================
# 5. SPECIES 42: royalmusa — Imperial Amethyst & Golden-Horn Plantain (5 Stages)
# =================================================================================
static func _build_royalmusa(variant: int, hero: bool, stage_i := 3) -> Dictionary:
	var seed0 := 4200 + variant * 163 + stage_i * 461
	var h0 := KRand.mix32(seed0)
	var body := _new_buf()
	var horns := _new_buf()
	var paddles := _new_buf()
	var c_plum := Color(0.11, 0.02, 0.18)
	var c_magenta := Color(0.58, 0.022, 0.44)
	var c_orchid := Color(0.76, 0.045, 0.62)
	var c_violet_edge := Color(0.24, 0.018, 0.40)
	var c_horn_gold := Color(1.18, 0.74, 0.025)
	var c_horn_orange := Color(1.05, 0.32, 0.02)

	var H: float
	var n_leaves: int
	var bole_k: float
	match stage_i:
		0:
			H = lerpf(0.52, 0.72, KRand.unit(h0)); n_leaves = 4; bole_k = 0.28
		1:
			H = lerpf(1.45, 1.95, KRand.unit(h0)); n_leaves = 8; bole_k = 0.52
		2:
			H = lerpf(3.0, 3.8, KRand.unit(h0)); n_leaves = 13 if hero else 8; bole_k = 0.76
		4:
			H = lerpf(7.2, 8.6, KRand.unit(h0)); n_leaves = 24 if hero else 12; bole_k = 1.24
		_:
			H = lerpf(4.8, 6.6, KRand.unit(h0)); n_leaves = 22 if hero else 10; bole_k = 1.0

	var add_stem := func(off: Vector3, st_h: float, bk: float, nl: int, with_horns: bool, with_bud: bool) -> void:
		_add_tube(body,
			[off + Vector3(0, -0.14, 0), off + Vector3(0.03 * bk, st_h * 0.32, 0.02 * bk), off + Vector3(-0.02 * bk, st_h * 0.68, 0.03 * bk), off + Vector3(0.0, st_h * 0.92, 0.0)],
			[0.48 * bk, 0.38 * bk, 0.28 * bk, 0.18 * bk], [c_plum, c_plum, c_violet_edge, c_magenta], 8 if hero else 5, 2.0, 0.45, 1.0, 0.35, 0.0, 6, 0.07, true)
		for li in nl:
			var hl := KRand.mix32(seed0 + li * 23 + 3)
			var tl := float(li) / float(maxi(1, nl - 1))
			var az := float(li) * 2.39996 + KRand.unit(hl) * 0.24
			var y_stem := lerpf(st_h * 0.16, st_h * 0.92, tl)
			var p_len := lerpf(1.95, 2.55, sin(tl * PI * 0.85 + 0.2)) * bk
			var p_wid := p_len * (0.52 if stage_i == 0 else 0.68)
			var pitch := lerpf(0.35 if stage_i <= 1 else 0.10, 1.05 if stage_i == 0 else 0.92, tl)
			var droop := lerpf(0.32 if stage_i <= 1 else 0.86, 0.14 if stage_i <= 1 else 0.22, tl)
			_add_arched_frond(paddles, off + Vector3(cos(az) * 0.20 * bk, y_stem, sin(az) * 0.20 * bk), Vector3(cos(az), 0.0, sin(az)),
				pitch, droop, p_len, p_wid, 0.14, BANANA_LEAF if near_on else BANANA_CELL,
				c_violet_edge, c_orchid, c_magenta, 4 if (hero and stage_i >= 2) else 2, true)
		if with_horns:
			var horn_tiers := [[0.14, 5, 0.40, 1.05], [0.48, 4, 0.30, 0.96], [0.90, 7, 0.15, 1.24]] if hero else [[0.18, 3, 0.36, 1.0], [0.90, 5, 0.15, 1.18]]
			for ht in horn_tiers:
				var hy := st_h * float(ht[0])
				var h_cnt := int(ht[1])
				var h_r0 := float(ht[2]) * bk
				var h_len := float(ht[3]) * bk
				for ki in h_cnt:
					var az_h := float(ki) * TAU / float(h_cnt) + hy * 0.9
					var dir_h := Vector3(cos(az_h), 0.0, sin(az_h))
					var p0 := off + Vector3(dir_h.x * h_r0, hy, dir_h.z * h_r0)
					var p1 := p0 + dir_h * (h_len * 0.55) + Vector3.UP * (h_len * 0.26)
					var p2 := p1 + dir_h * (h_len * 0.38) + Vector3.UP * (h_len * 0.52)
					var p3 := p2 + dir_h * (h_len * 0.12) + Vector3.UP * (h_len * 0.30)
					_add_tube(horns, [p0, p1, p2, p3], [0.11 * bk, 0.135 * bk, 0.09 * bk, 0.022 * bk],
						[c_horn_orange, c_horn_gold, c_horn_gold, c_plum], 6 if hero else 4, 1.0, 1.0, 0.45, 0.20, az_h)
		if with_bud:
			_add_dome(horns, off + Vector3(0.0, st_h * 0.90, 0.0), Vector3.UP, 0.28 * bk, 0.65 * bk, 7 if hero else 5, c_magenta, c_horn_orange, 0.5)

	add_stem.call(Vector3.ZERO, H, bole_k, n_leaves, stage_i >= 3, stage_i >= 2)
	# Veteran royalmusa forms an established clump with 2 basal offset sucker pups!
	if stage_i == 4:
		for pi in 2:
			var az_p := 1.1 + float(pi) * 2.5
			var off_p := Vector3(cos(az_p) * 1.18, 0.0, sin(az_p) * 1.18)
			add_stem.call(off_p, H * (0.28 + 0.14 * float(pi)), 0.46 + 0.12 * float(pi), 6 if hero else 4, false, pi == 1)

	return {
		"H": H + 1.4 * bole_k,
		"crown_r": maxf(0.65, 2.8 * bole_k),
		"parts": _pack_parts([
			[_commit_mesh(body, true), "bark_royal_plum"],
			[_commit_mesh(horns, true), "silk_bell"],
			[_commit_mesh(paddles, false), "card_royal_paddle"],
		]),
	}


# =================================================================================
# 6. SPECIES 43 (EXTREME COLD ALPINE ET/EF): frostlantern — Subnival Glass-Lotus Pagoda
# =================================================================================
## Translucent imbricated glasshouse bract pagoda (inspired by Himalayan Rheum nobile & Tibetan snow-lotus Saussurea medusa)
## warming a glowing amethyst-and-gold inner reproductive spadix above a frosted silver-celadon furry alpine rosette!
static func _add_frost_spire(root_b: Dictionary, bract_b: Dictionary, ros_b: Dictionary,
		origin: Vector3, spire_h: float, base_r: float, n_tiers: int, n_ros: int, hero: bool, seed_i: int) -> void:
	var c_agate_lo := Color(0.32, 0.24, 0.42)
	var c_core_violet := Color(0.76, 0.14, 0.96)
	var c_core_gold := Color(1.32, 0.86, 0.18)
	# Jewel-toned Himalayan glasshouse lantern palette (AgX-calibrated so pagodas glow glacier-cyan -> rose-magenta -> saffron, never bleaching white!)
	var is_cyan_morph := (seed_i & 1) == 0
	var c_bract_top := Color(0.10, 0.78, 1.04) if is_cyan_morph else Color(0.88, 0.22, 0.86)
	var c_bract_mid := Color(0.96, 0.24, 0.68) if is_cyan_morph else Color(1.08, 0.56, 0.18)
	var c_bract_rim := Color(0.24, 0.96, 0.78) if is_cyan_morph else Color(0.28, 0.88, 1.06)
	var c_ros_in := Color(0.12, 0.56, 0.54)
	var c_ros_mid := Color(0.46, 0.88, 0.86)
	var c_ros_tip := Color(1.04, 0.42, 0.78)

	# 1. Ground-hugging multi-whorl furry silver-celadon alpine rosette
	for ri in n_ros:
		var hr := KRand.mix32(seed_i + ri * 19 + 5)
		var outer := ri < int(n_ros * 0.62)
		var az := float(ri) * 2.39996 + KRand.unit(hr) * 0.18
		var bl_len := base_r * (lerpf(1.12, 1.48, KRand.unit(KRand.mix32(hr + 1))) if outer else lerpf(0.74, 1.02, KRand.unit(KRand.mix32(hr + 1))))
		var pitch := 0.24 if outer else 0.58
		var droop := 0.14 if outer else 0.06
		var rc: Rect2 = SILVER_ROSETTE_CELLS[ri % SILVER_ROSETTE_CELLS.size()]
		_add_arched_frond(ros_b, origin + Vector3(cos(az) * base_r * 0.16, 0.03, sin(az) * base_r * 0.16),
			Vector3(cos(az), 0.0, sin(az)), pitch, droop, bl_len, bl_len * 0.48, 0.10, rc,
			c_ros_in, c_ros_mid, c_ros_tip, 3 if hero else 2, true)

	# 2. Petrified-agate rootstock & glowing inner amethyst-gold thermal spadix core
	if n_tiers <= 0:
		_add_dome(bract_b, origin + Vector3(0.0, 0.02, 0.0), Vector3.UP, base_r * 0.38, spire_h * 0.94, 8, c_core_violet, c_core_gold, 0.2)
		return
	_add_tube(root_b,
		[origin + Vector3(0, -0.22, 0), origin + Vector3(0.02, spire_h * 0.38, 0.0), origin + Vector3(0.0, spire_h * 0.86, 0.0)],
		[base_r * 0.36, base_r * 0.24, base_r * 0.10],
		[c_agate_lo, c_core_violet, c_core_gold], 7 if hero else 5, 1.5, 0.8, 1.0, 0.28, 0.0, 6, 0.08, true)

	# 3. Overlapping translucent glasshouse bract pagoda skirts + apical snow-lotus crown
	var seg_b := 14 if hero else 8
	for ti in n_tiers:
		var tt := float(ti) / float(maxi(1, n_tiers - 1)) if n_tiers > 1 else 0.5
		var apex_y := lerpf(spire_h * 0.34, spire_h * 0.98, tt)
		var skirt_h := lerpf(spire_h * 0.34, spire_h * 0.22, tt)
		var skirt_r := base_r * lerpf(0.84, 0.30, pow(tt, 0.78))
		var c_top := c_bract_top.lerp(c_bract_mid, tt * 0.65)
		var c_rim := c_bract_rim.lerp(c_core_gold, tt * 0.55)
		_add_bell_cap(bract_b, origin + Vector3(0.0, apex_y, 0.0), Vector3.DOWN, skirt_h, skirt_r, seg_b,
			c_top, c_rim, c_core_gold, float(ti) * 0.6, ti == 0 and hero)
	_add_dome(bract_b, origin + Vector3(0.0, spire_h * 0.95, 0.0), Vector3.UP, base_r * 0.20, spire_h * 0.15, 8 if hero else 6, c_bract_mid, c_core_gold, 1.0)


static func _build_frostlantern(variant: int, hero: bool, stage_i := 3) -> Dictionary:
	var seed0 := 4300 + variant * 157 + stage_i * 479
	var h0 := KRand.mix32(seed0)
	var root_b := _new_buf()
	var bract_b := _new_buf()
	var ros_b := _new_buf()
	var H: float
	var base_r: float
	match stage_i:
		0:
			H = lerpf(0.38, 0.52, KRand.unit(h0)); base_r = 0.48
			_add_frost_spire(root_b, bract_b, ros_b, Vector3.ZERO, H, base_r, 0, 9, hero, seed0)
		1:
			H = lerpf(0.95, 1.28, KRand.unit(h0)); base_r = 0.74
			_add_frost_spire(root_b, bract_b, ros_b, Vector3.ZERO, H, base_r, 2, 11, hero, seed0)
		2:
			H = lerpf(1.95, 2.45, KRand.unit(h0)); base_r = 1.02
			_add_frost_spire(root_b, bract_b, ros_b, Vector3.ZERO, H, base_r, 4, 13 if hero else 8, hero, seed0)
		4:
			H = lerpf(4.6, 5.6, KRand.unit(h0)); base_r = 1.56
			_add_frost_spire(root_b, bract_b, ros_b, Vector3.ZERO, H, base_r, 6 if hero else 4, 16 if hero else 10, hero, seed0)
			for di in 2:
				var az_d := 0.85 + float(di) * 2.65
				var off_d := Vector3(cos(az_d) * 1.24, -0.06, sin(az_d) * 1.24)
				_add_frost_spire(root_b, bract_b, ros_b, off_d, H * (0.50 + 0.14 * float(di)), base_r * 0.64, 4 if hero else 3, 9 if hero else 6, hero, seed0 + 91 + di * 37)
		_:
			H = lerpf(3.3, 4.2, KRand.unit(h0)); base_r = 1.28
			_add_frost_spire(root_b, bract_b, ros_b, Vector3.ZERO, H, base_r, 5 if hero else 3, 15 if hero else 9, hero, seed0)
	return {
		"H": H + 0.35,
		"crown_r": base_r * (1.95 if stage_i == 4 else 1.45),
		"parts": _pack_parts([
			[_commit_mesh(root_b, true), "bark_agate"],
			[_commit_mesh(bract_b, true), "silk_frost"],
			[_commit_mesh(ros_b, false), "card_frost_rosette"],
		]),
	}


# =================================================================================
# 7. SPECIES 44 (EXTREME WIND-KARST & TREELINE): windbonsai — Prostrate Jade-Cloud Krummholz
# =================================================================================
static func _add_bonsai_cloud_pad(fol_b: Dictionary, wood_b: Dictionary, ctr: Vector3, rad: float,
		hero: bool, seed_i: int, flush_warm: float) -> void:
	var c_jade_base := Color(0.06, 0.38, 0.34)
	var c_glaucous := Color(0.24, 0.82, 0.76)
	var c_cinnabar_tip := Color(1.12, 0.28, 0.12).lerp(Color(0.36, 0.94, 0.82), 1.0 - flush_warm)
	var n_sprays := (7 if rad > 0.75 else 5) if hero else 4
	for si in n_sprays:
		var hs := KRand.mix32(seed_i + si * 23 + 7)
		var az := float(si) * TAU / float(n_sprays) + (KRand.unit(hs) - 0.5) * 0.28
		var rc: Rect2 = JUNIPER_CELLS[(si + seed_i) % JUNIPER_CELLS.size()]
		_add_arched_frond(fol_b, ctr + Vector3(cos(az) * rad * 0.12, 0.05, sin(az) * rad * 0.12),
			Vector3(cos(az), 0.0, sin(az)), 0.24, 0.18, rad * 0.96, rad * 0.84, 0.11, rc,
			c_jade_base, c_glaucous, c_cinnabar_tip, 3 if hero else 2, true)
	if hero and rad > 0.48:
		_add_arched_frond(fol_b, ctr + Vector3(0.0, 0.11, 0.0), Vector3(1.0, 0.0, 0.2),
			0.45, 0.22, rad * 0.68, rad * 0.66, 0.14, JUNIPER_CELLS[seed_i % JUNIPER_CELLS.size()],
			c_glaucous, c_glaucous * 1.08, c_cinnabar_tip, 2, true)
		_add_dome(wood_b, ctr + Vector3(0.08, 0.12, -0.05), Vector3.UP, 0.08, 0.10, 6, Color(0.86, 0.16, 0.12), Color(1.18, 0.64, 0.14), 0.4)


static func _build_windbonsai(variant: int, hero: bool, stage_i := 3) -> Dictionary:
	var seed0 := 4400 + variant * 173 + stage_i * 491
	var h0 := KRand.mix32(seed0)
	var wood := _new_buf()
	var fol := _new_buf()
	var c_agate_dark := Color(0.36, 0.26, 0.34)
	var c_agate_pale := Color(0.88, 0.80, 0.76)
	var wind_az := KRand.unit(h0) * TAU
	var w_dir := Vector3(cos(wind_az), 0.0, sin(wind_az))
	var w_side := Vector3(-w_dir.z, 0.0, w_dir.x)

	if stage_i <= 1:
		var is_sap := (stage_i == 1)
		var H_y := 0.46 if not is_sap else 1.08
		var lean_y := 0.24 if not is_sap else 0.76
		var p_top := w_dir * lean_y + Vector3(0.0, H_y, 0.0)
		_add_tube(wood, [Vector3(0, -0.14, 0), w_dir * (lean_y * 0.35) + Vector3(0, H_y * 0.55, 0), p_top],
			[0.095 if not is_sap else 0.18, 0.065 if not is_sap else 0.12, 0.036 if not is_sap else 0.065],
			[c_agate_dark, c_agate_pale, c_agate_pale], 6, 1.5, 0.6, 1.0, 0.35, 0.0)
		_add_bonsai_cloud_pad(fol, wood, p_top, 0.46 if not is_sap else 0.86, hero, seed0, 0.75)
		if is_sap:
			var p_mid := w_dir * 0.32 + w_side * 0.36 + Vector3(0.0, H_y * 0.58, 0.0)
			_add_bonsai_cloud_pad(fol, wood, p_mid, 0.64, hero, seed0 + 19, 0.55)
		return {
			"H": H_y + 0.30, "crown_r": 0.58 if not is_sap else 1.25,
			"parts": _pack_parts([[_commit_mesh(wood, true), "bark_agate"], [_commit_mesh(fol, false), "card_wind_juniper"]]),
		}

	var is_juv := (stage_i == 2)
	var is_vet := (stage_i == 4)
	var H := lerpf(1.75, 2.20, KRand.unit(h0)) if is_juv else (lerpf(3.45, 4.15, KRand.unit(h0)) if is_vet else lerpf(2.65, 3.25, KRand.unit(h0)))
	var reach := 1.95 if is_juv else (3.85 if is_vet else 2.85)
	var bole_k := 0.76 if is_juv else (1.58 if is_vet else 1.22)
	var seg_w := 8 if hero else 5

	# Contorted wind-trained dragon-agate bole sweeping low across the karst/alpine rock
	var t_pts := []
	var t_r := []
	var t_c := []
	var ns := 7 if hero else 4
	for k in range(ns + 1):
		var t := float(k) / float(ns)
		var s_lat := sin(t * PI * 1.4) * 0.38 * bole_k
		var pos := w_dir * (reach * pow(t, 1.15)) + w_side * s_lat + Vector3(0.0, lerpf(-0.28, H * 0.86, sin(t * PI * 0.58)), 0.0)
		t_pts.append(pos)
		t_r.append(lerpf(0.36, 0.08, pow(t, 0.68)) * bole_k * (1.28 if k == 0 else 1.0))
		t_c.append(c_agate_dark.lerp(c_agate_pale, smoothstep(0.0, 0.85, t)))
	_add_tube(wood, t_pts, t_r, t_c, seg_w, 2.2, 0.5, 1.0, 0.35, 0.0, 5, 0.09, true)
	_add_bonsai_cloud_pad(fol, wood, t_pts[ns], 1.02 if is_juv else (1.62 if is_vet else 1.34), hero, seed0 + 3, 0.65)

	# Exposed rock-gripping surface roots + silver *jin* deadwood spire on veteran/mature cliff trees
	if is_vet or (stage_i == 3 and hero):
		var n_roots := 3 if is_vet else 2
		for ri in n_roots:
			var ra := wind_az + PI + (float(ri) - 0.5 * float(n_roots - 1)) * 0.95
			var rd := Vector3(cos(ra), 0.0, sin(ra))
			_add_tube(wood, [Vector3(0, 0.14, 0), rd * (0.55 * bole_k) + Vector3(0, 0.02, 0), rd * (1.05 * bole_k) + Vector3(0, -0.32, 0)],
				[0.20 * bole_k, 0.13 * bole_k, 0.05 * bole_k], [c_agate_dark, c_agate_pale, c_agate_dark], 5, 1.0, 0.6, 1.0, 0.8, float(ri))
	if is_vet:
		var jin_base: Vector3 = t_pts[2]
		_add_tube(wood, [jin_base, jin_base + Vector3(-w_dir.x * 0.25, 0.76, -w_dir.z * 0.25), jin_base + Vector3(w_dir.x * 0.15, 1.32, w_dir.z * 0.15)],
			[0.18, 0.09, 0.02], [c_agate_pale, Color(0.96, 0.94, 0.92), Color(0.98, 0.96, 0.94)], 5, 1.0, 0.8, 0.9, 0.6, 0.5)

	# Cantilevered horizontal pagoda cloud-arms
	var n_pads := 2 if is_juv else (7 if is_vet else 4)
	for bi in n_pads:
		var hb := KRand.mix32(seed0 + bi * 37 + 17)
		var tb := lerpf(0.28, 0.84, float(bi + 1) / float(n_pads + 1))
		var idx_f := tb * float(ns)
		var i0 := mini(ns - 1, int(floor(idx_f)))
		var p_anc := (t_pts[i0] as Vector3).lerp(t_pts[i0 + 1] as Vector3, idx_f - float(i0))
		var side_sign := 1.0 if (bi & 1) == 0 else -1.0
		var b_dir := (w_dir * 0.58 + w_side * (side_sign * 0.82)).normalized()
		var arm_l := lerpf(0.75, 1.35, KRand.unit(hb)) * bole_k
		var p_end := p_anc + b_dir * arm_l + Vector3(0.0, lerpf(0.12, 0.42, float(bi) / float(n_pads)), 0.0)
		_add_tube(wood, [p_anc, 0.5 * (p_anc + p_end) + Vector3(0, -0.08, 0), p_end],
			[0.14 * bole_k, 0.09 * bole_k, 0.048 * bole_k], [c_agate_pale * 0.85, c_agate_pale, c_agate_pale],
			maxi(4, seg_w - 2), 1.2, 0.5, 0.72, 0.28, float(bi))
		var pad_r := lerpf(0.92, 1.36, KRand.unit(KRand.mix32(hb + 1))) * (0.76 if is_juv else (1.22 if is_vet else 1.0))
		_add_bonsai_cloud_pad(fol, wood, p_end, pad_r, hero, seed0 + 41 + bi * 13, 0.45 + 0.45 * float(bi & 1))

	return {
		"H": H + 0.55,
		"crown_r": reach + 1.55,
		"parts": _pack_parts([[_commit_mesh(wood, true), "bark_agate"], [_commit_mesh(fol, false), "card_wind_juniper"]]),
	}


# =================================================================================
# 8. SPECIES 45 (EXTREME HOT ARID & 1.9 ATM SALT-SHORE): salinechalice — Salt-Coral Umbrella Tree
# =================================================================================
static func _add_coral_chalice_crown(pet_b: Dictionary, wood_b: Dictionary, ctr: Vector3, rad: float,
		hero: bool, seed_i: int) -> void:
	var c_saffron_heart := Color(1.22, 0.74, 0.10)
	var c_coral_mid := Color(1.04, 0.26, 0.24)
	var c_amethyst_tip := Color(0.66, 0.14, 0.82)
	var n_pet := (8 if rad > 0.85 else 6) if hero else 5
	for pi in n_pet:
		var az := float(pi) * TAU / float(n_pet) + float(seed_i % 7) * 0.3
		var rc: Rect2 = CORAL_PETAL_CELLS[(pi + seed_i) % CORAL_PETAL_CELLS.size()]
		_add_arched_frond(pet_b, ctr + Vector3(cos(az) * rad * 0.10, 0.02, sin(az) * rad * 0.10),
			Vector3(cos(az), 0.0, sin(az)), 0.38, 0.12, rad * 0.96, rad * 0.68, 0.12, rc,
			c_saffron_heart, c_coral_mid, c_amethyst_tip, 3 if hero else 2, true)
	if hero and rad > 0.65:
		for pi2 in 5:
			var az2 := float(pi2) * TAU / 5.0 + 0.32
			_add_arched_frond(pet_b, ctr + Vector3(0.0, 0.08, 0.0), Vector3(cos(az2), 0.0, sin(az2)),
				0.72, 0.04, rad * 0.58, rad * 0.44, 0.14, CORAL_PETAL_CELLS[(pi2 + 1) % CORAL_PETAL_CELLS.size()],
				c_saffron_heart * 1.08, c_coral_mid, c_amethyst_tip, 2, true)
	_add_dome(wood_b, ctr + Vector3(0.0, 0.04, 0.0), Vector3.UP, rad * 0.22, rad * 0.18, 7 if hero else 5, c_coral_mid, c_saffron_heart, float(seed_i % 5))


static func _build_salinechalice(variant: int, hero: bool, stage_i := 3) -> Dictionary:
	var seed0 := 4500 + variant * 181 + stage_i * 503
	var h0 := KRand.mix32(seed0)
	var wood := _new_buf()
	var gems := _new_buf()
	var petals := _new_buf()
	var c_caudex_salt := Color(0.84, 0.78, 0.72)
	var c_caudex_ochre := Color(0.76, 0.44, 0.30)
	var c_rib_crimson := Color(0.72, 0.18, 0.28)

	if stage_i <= 1:
		var is_sap := (stage_i == 1)
		var H_y := 0.48 if not is_sap else 1.32
		# Swollen striated succulent bottle-bulb caudex
		_add_tube(wood,
			[Vector3(0, -0.10, 0), Vector3(0.0, H_y * 0.28, 0), Vector3(0.01, H_y * 0.62, 0.0), Vector3(0.0, H_y * 0.88, 0.0)],
			[0.13, 0.19, 0.12, 0.055] if not is_sap else [0.22, 0.30, 0.19, 0.09],
			[c_caudex_salt, c_caudex_ochre, c_caudex_ochre, c_rib_crimson], 7, 1.8, 0.6, 1.0, 0.4, 0.0, 6, 0.10, true)
		if not is_sap:
			_add_coral_chalice_crown(petals, gems, Vector3(0.0, H_y * 0.86, 0.0), 0.38, hero, seed0)
		else:
			for fi in 2:
				var az_s := float(fi) * PI + 0.5
				var tip_s := Vector3(cos(az_s) * 0.36, H_y + 0.16, sin(az_s) * 0.36)
				_add_tube(wood, [Vector3(0, H_y * 0.82, 0), tip_s], [0.08, 0.045], [c_caudex_ochre, c_rib_crimson], 5, 1.0, 0.7, 0.6, 0.25, float(fi))
				_add_coral_chalice_crown(petals, gems, tip_s, 0.58, hero, seed0 + fi * 17)
		return {
			"H": H_y + 0.35, "crown_r": 0.45 if not is_sap else 0.98,
			"parts": _pack_parts([
				[_commit_mesh(wood, true), "bark_agate"],
				[_commit_mesh(gems, true), "silk_bell"],
				[_commit_mesh(petals, false), "card_coral_chalice"],
			]),
		}

	var is_juv := (stage_i == 2)
	var is_vet := (stage_i == 4)
	var H := lerpf(2.5, 3.2, KRand.unit(h0)) if is_juv else (lerpf(8.0, 9.8, KRand.unit(h0)) if is_vet else lerpf(5.2, 6.6, KRand.unit(h0)))
	var bole_k := 0.58 if is_juv else (1.45 if is_vet else 1.0)
	var seg_w := 9 if hero else 6

	# Swollen fluted bottle-caudex (stores brine-filtered water through drought & salt stress)
	var c_top := H * 0.46
	var c_pts := []
	var c_r := []
	var c_col := []
	for k in 6:
		var t := float(k) / 5.0
		var belly := 1.0 + 0.42 * sin(t * PI * 0.88)
		c_pts.append(Vector3(0.06 * sin(t * 2.4) * bole_k, lerpf(-0.20, c_top, t), 0.04 * cos(t * 2.1) * bole_k))
		c_r.append(lerpf(0.46, 0.28, t) * belly * bole_k)
		c_col.append(c_caudex_salt.lerp(c_caudex_ochre, smoothstep(0.15, 0.85, t)))
	_add_tube(wood, c_pts, c_r, c_col, seg_w, 2.4, 0.45, 1.0, 0.65, 0.0, 7, 0.09, true)

	if is_vet:
		for ri in 4:
			var ra := float(ri) * TAU / 4.0 + 0.4
			var rd := Vector3(cos(ra), 0.0, sin(ra))
			_add_tube(wood, [Vector3(0, 0.42, 0), rd * 0.95 + Vector3(0, 0.10, 0), rd * 1.65 + Vector3(0, -0.24, 0)],
				[0.32, 0.20, 0.08], [c_caudex_ochre, c_caudex_salt, c_caudex_salt], 5, 1.2, 0.5, 1.0, 0.85, float(ri))

	# Dichotomous candelabra arches supporting a vaulted parasol table of coral-amethyst-gold succulent rosettes
	var fork0: Vector3 = c_pts[5]
	var n_arms := 3 if is_juv else (10 if is_vet else 6)
	var spread := 1.15 if is_juv else (3.65 if is_vet else 2.25)
	for ai in n_arms:
		var ha := KRand.mix32(seed0 + ai * 41 + 13)
		var ring_inner := is_vet and (ai >= 7)
		var az := float(ai) * TAU / float(7 if is_vet else n_arms) + (0.45 if ring_inner else 0.0) + (KRand.unit(ha) - 0.5) * 0.24
		var r_out := spread * (0.46 if ring_inner else lerpf(0.84, 1.08, KRand.unit(KRand.mix32(ha + 1))))
		var tip_y := H * (1.04 if ring_inner else lerpf(0.92, 1.0, KRand.unit(KRand.mix32(ha + 2))))
		var p_elb := fork0 + Vector3(cos(az) * r_out * 0.58, (tip_y - fork0.y) * 0.42, sin(az) * r_out * 0.58)
		var p_tip := Vector3(cos(az) * r_out, tip_y, sin(az) * r_out)
		_add_tube(wood, [fork0 - Vector3(0, 0.14, 0), p_elb, p_tip],
			[0.21 * bole_k, 0.13 * bole_k, 0.075 * bole_k],
			[c_caudex_ochre, c_rib_crimson, Color(1.02, 0.46, 0.22)], maxi(4, seg_w - 3), 1.4, 0.5, 0.65, 0.24, float(ai))
		var cr_rad := (0.86 if is_juv else (1.58 if is_vet else 1.28)) * lerpf(0.90, 1.12, KRand.unit(ha))
		_add_coral_chalice_crown(petals, gems, p_tip, cr_rad, hero, seed0 + ai * 29)
		if hero and not is_juv and (ai & 1) == 0:
			var drop_p := p_elb - Vector3(0.0, 0.52 * bole_k, 0.0)
			_add_tube(wood, [p_elb, drop_p], [0.022, 0.014], [c_rib_crimson, Color(1.1, 0.7, 0.2)], 4, 1.0, 1.0, 0.25, 0.10, float(ai))
			_add_bell_cap(gems, drop_p, Vector3.DOWN, 0.34 * bole_k, 0.16 * bole_k, 8,
				Color(1.16, 0.48, 0.14), Color(0.86, 0.18, 0.68), Color(1.38, 1.08, 0.42), float(ai))

	return {
		"H": H + 0.65,
		"crown_r": spread + 1.45,
		"parts": _pack_parts([
			[_commit_mesh(wood, true), "bark_agate"],
			[_commit_mesh(gems, true), "silk_bell"],
			[_commit_mesh(petals, false), "card_coral_chalice"],
		]),
	}


# =================================================================================
# 9. FLOOR CLUSTERS: xa_rainbowfern, xa_jewelbells, xa_chalicebloom, xa_frostcushion, xa_saltcoral
# =================================================================================
static func _build_rainbowfern(variant: int) -> Dictionary:
	var seed0 := 6100 + variant * 79
	var fronds := _new_buf()
	var c_jade := Color(0.035, 0.34, 0.08)
	var c_peacock := Color(0.045, 0.16, 0.88)
	var c_amber_tip := Color(0.96, 0.26, 0.02)
	var n_clumps := 2
	for ci in n_clumps:
		var hc := KRand.mix32(seed0 + ci * 53)
		var off := Vector3.ZERO if ci == 0 else Vector3(cos(float(variant) * 2.4) * 0.85, 0.0, sin(float(variant) * 2.4) * 0.85)
		var sc_c := 1.0 if ci == 0 else 0.72
		var nf := 9 if ci == 0 else 6
		for fi in nf:
			var hf := KRand.mix32(hc + fi * 17 + 5)
			var az := float(fi) * TAU / float(nf) + (KRand.unit(hf) - 0.5) * 0.35
			var inner := fi >= int(nf * 0.6)
			var f_len := lerpf(1.05, 1.55, KRand.unit(KRand.mix32(hf + 1))) * sc_c * (0.78 if inner else 1.0)
			var rc: Rect2 = FERN_CELLS[(fi + variant * 3) % FERN_CELLS.size()]
			_add_arched_frond(fronds, off + Vector3(0.0, -0.02, 0.0), Vector3(cos(az), 0.0, sin(az)),
				0.78 if inner else 0.44, 0.12 if inner else 0.28, f_len, f_len * 0.58, 0.10, rc,
				c_jade, c_peacock, c_amber_tip, 3, true)
	return {
		"H": 1.35, "crown_r": 1.6,
		"parts": _pack_parts([[_commit_mesh(fronds, false), "card_rainbow_fern"]]),
	}


static func _build_jewelbells(variant: int) -> Dictionary:
	var seed0 := 6200 + variant * 89
	var solid := _new_buf()
	var c_jade_st := Color(0.10, 0.46, 0.34)
	var c_amethyst := Color(0.68, 0.16, 1.18)
	var c_orchid_glow := Color(1.12, 0.36, 1.25)
	var c_lime_cap := Color(0.58, 1.10, 0.10)
	var n_bells := 5
	for bi in n_bells:
		var hb := KRand.mix32(seed0 + bi * 31 + 3)
		var a := float(bi) * TAU / float(n_bells) + KRand.unit(hb) * 0.6
		var r := lerpf(0.14, 0.88, float(bi) / float(n_bells))
		var h_st := lerpf(0.55, 1.18, KRand.unit(KRand.mix32(hb + 1)))
		var lean := 0.18 * h_st
		var p0 := Vector3(cos(a) * r, -0.05, sin(a) * r)
		var p1 := p0 + Vector3(cos(a) * lean * 0.4, h_st * 0.55, sin(a) * lean * 0.4)
		var p2 := p0 + Vector3(cos(a) * lean, h_st, sin(a) * lean)
		_add_tube(solid, [p0, p1, p2], [0.048, 0.034, 0.024], [c_jade_st, c_jade_st, c_amethyst], 5, 1.0, 1.0, 1.0, 0.25, float(bi))
		var is_lime := ((bi + variant) % 3) == 1
		var c_top := c_lime_cap if is_lime else c_amethyst
		var c_rim := Color(1.05, 0.90, 0.14) if is_lime else Color(0.32, 0.12, 0.92)
		_add_bell_cap(solid, p2 + Vector3(0, 0.04, 0), Vector3(-cos(a) * 0.10, -1.0, -sin(a) * 0.10).normalized(),
			0.30 + 0.14 * (h_st / 1.18), 0.19 + 0.09 * (h_st / 1.18), 10, c_top, c_rim, c_orchid_glow, float(bi))
	var n_clubs := 9
	for ki in n_clubs:
		var hk := KRand.mix32(seed0 + ki * 41 + 19)
		var ak := float(ki) * 2.39996 + float(variant)
		var rk := lerpf(0.28, 1.25, sqrt(float(ki + 1) / float(n_clubs)))
		var ch := lerpf(0.28, 0.62, KRand.unit(hk))
		var cp0 := Vector3(cos(ak) * rk, -0.05, sin(ak) * rk)
		var dir_k := Vector3(cos(ak) * 0.22, 1.0, sin(ak) * 0.22).normalized()
		var cp1 := cp0 + dir_k * ch
		_add_tube(solid, [cp0, cp1], [0.036, 0.046], [c_jade_st * 0.75, c_jade_st * 1.15], 5, 1.0, 1.0, 1.0, 0.35, float(ki))
		_add_dome(solid, cp1 - dir_k * 0.02, dir_k, 0.078, 0.135, 7, c_amethyst, c_orchid_glow, float(ki))
	return {
		"H": 1.25, "crown_r": 1.35,
		"parts": _pack_parts([[_commit_mesh(solid, true), "silk_bell"]]),
	}


static func _build_chalicebloom(variant: int) -> Dictionary:
	var seed0 := 6300 + variant * 101
	var pipes := _new_buf()
	var blooms := _new_buf()
	var leaves := _new_buf()
	var c_teal_base := Color(0.05, 0.36, 0.42)
	var c_cyan_body := Color(0.18, 0.92, 0.96)
	var c_crimson_lip := Color(1.18, 0.14, 0.44)
	var n_pipes := 4 if variant == 0 else 3
	for pi in n_pipes:
		var ap := float(pi) * TAU / float(n_pipes) + 0.4
		var rp := 0.16 + 0.16 * float(pi)
		var ph := lerpf(0.75, 1.42, float(n_pipes - pi) / float(n_pipes))
		var lean := 0.20 + 0.10 * float(pi)
		var p_pts := []
		var p_r := []
		var p_c := []
		for k in 5:
			var t := float(k) / 4.0
			p_pts.append(Vector3(cos(ap) * (rp + lean * t * t), lerpf(-0.05, ph, t), sin(ap) * (rp + lean * t * t)))
			var swell := sin(clampf(t * 1.1, 0.0, 1.0) * PI * 0.72)
			p_r.append(lerpf(0.09, 0.21, swell) * (1.18 if k == 4 else 1.0))
			p_c.append(c_teal_base.lerp(c_cyan_body, clampf(t * 1.35, 0.0, 1.0)) if t < 0.82 else c_crimson_lip)
		_add_tube(pipes, p_pts, p_r, p_c, 10, 2.0, 0.8, 1.0, 0.28, float(pi), 6, 0.14, false)
	for li in 6:
		var al := float(li) * TAU / 6.0 + 0.25
		_add_arched_frond(leaves, Vector3(cos(al) * 0.14, -0.03, sin(al) * 0.14), Vector3(cos(al), 0.0, sin(al)),
			0.62, 0.15, 0.82, 0.32, 0.08, SWORD_CELL,
			Color(0.04, 0.20, 0.18), Color(0.08, 0.42, 0.34), c_crimson_lip * 0.7, 3, true)
	var n_bl := 2 + (variant & 1)
	for bi in n_bl:
		var ab := float(bi) * TAU / float(n_bl) + 1.05
		var b_pos := Vector3(cos(ab) * 0.72, 0.34 + 0.14 * float(bi), sin(ab) * 0.72)
		_add_tube(pipes, [Vector3(b_pos.x * 0.65, -0.05, b_pos.z * 0.65), b_pos], [0.024, 0.018], [c_teal_base, c_cyan_body], 4, 1.0, 1.0, 1.0, 0.3, float(bi))
		var n_b := (Vector3.UP + Vector3(cos(ab), 0.0, sin(ab)) * 0.26).normalized()
		_add_cup_whorl(blooms, b_pos, n_b, 0.36, 0.14, 8, float(bi) * 0.8, IRIDLILY_CELL, Color(1.08, 1.02, 1.08), Color(1.04, 0.96, 1.12))
	return {
		"H": 1.45, "crown_r": 1.3,
		"parts": _pack_parts([
			[_commit_mesh(pipes, true), "silk_chalice"],
			[_commit_mesh(leaves, false), "card_teal_sword"],
			[_commit_mesh(blooms, false), "card_irid_lily"],
		]),
	}


## High-alpine subnival & White Gills mineral-karst flowering cushion mat (`xa_frostcushion`).
static func _build_frostcushion(variant: int) -> Dictionary:
	var seed0 := 6400 + variant * 107
	var cushions := _new_buf()
	var blooms := _new_buf()
	var rosettes := _new_buf()
	var c_moss_lo := Color(0.05, 0.36, 0.24)
	var c_moss_hi := Color(0.18, 0.72, 0.48)
	# 3 coalescing ground-hugging emerald-turquoise alpine cushion hummocks carpeted in jewel blossoms
	var pads := [[Vector3(0.0, -0.14, 0.0), 0.96, 0.52], [Vector3(0.76, -0.16, 0.36), 0.68, 0.38], [Vector3(-0.64, -0.16, 0.46), 0.62, 0.35]]
	for pi in pads.size():
		var pd: Array = pads[pi]
		var ctr: Vector3 = pd[0]
		var pr := float(pd[1])
		var ph := float(pd[2])
		_add_dome(cushions, ctr, Vector3.UP, pr, ph, 10, c_moss_lo, c_moss_hi, float(pi))
		var nb := 6 if pi == 0 else 4
		for bi in nb:
			var hb := KRand.mix32(seed0 + pi * 29 + bi * 13)
			var az := float(bi) * TAU / float(nb) + float(pi) * 0.8 + KRand.unit(hb) * 0.4
			var rr := pr * lerpf(0.20, 0.68, KRand.unit(KRand.mix32(hb + 1)))
			var sy := ph * sqrt(maxf(0.05, 1.0 - (rr / pr) * (rr / pr)))
			var bpos := ctr + Vector3(cos(az) * rr, sy + 0.03, sin(az) * rr)
			var na := (Vector3.UP + Vector3(cos(az), 0.0, sin(az)) * 0.34).normalized()
			var warm_pink := ((pi + bi) & 1) == 0
			var c_in := Color(1.26, 0.86, 0.18) if warm_pink else Color(0.24, 0.96, 1.20)
			var c_out := Color(1.06, 0.14, 0.58) if warm_pink else Color(0.28, 0.46, 1.18)
			_add_cup_whorl(blooms, bpos, na, 0.28, 0.11, 7, float(bi), IRIDLILY_CELL, c_in, c_out)
	# Flanking frosted silver-celadon alpine rosette tufts
	for ri in 8:
		var ar := float(ri) * TAU / 8.0 + 0.5
		_add_arched_frond(rosettes, Vector3(cos(ar) * 0.86, -0.04, sin(ar) * 0.86), Vector3(cos(ar), 0.0, sin(ar)),
			0.38, 0.10, 0.64, 0.28, 0.09, SILVER_ROSETTE_CELLS[ri % SILVER_ROSETTE_CELLS.size()],
			Color(0.18, 0.62, 0.58), Color(0.56, 0.92, 0.90), Color(1.06, 0.42, 0.78), 2, true)
	return {
		"H": 0.62, "crown_r": 1.55,
		"parts": _pack_parts([
			[_commit_mesh(cushions, true), "bark_frost_cushion"],
			[_commit_mesh(rosettes, false), "card_frost_rosette"],
			[_commit_mesh(blooms, false), "card_irid_lily"],
		]),
	}


## Hot arid rain-shadow & 1.9 atm hypersaline shore halophyte coral-succulent cluster (`xa_saltcoral`).
static func _build_saltcoral(variant: int) -> Dictionary:
	var seed0 := 6500 + variant * 113
	var sprays := _new_buf()
	var pearls := _new_buf()
	var c_jade_foot := Color(0.14, 0.48, 0.32)
	var c_coral_mid := Color(1.06, 0.30, 0.16)
	var c_gold_tip := Color(1.24, 0.78, 0.12)
	var c_violet_tip := Color(0.84, 0.18, 0.74)
	for ci in 2:
		var off := Vector3.ZERO if ci == 0 else Vector3(0.68, -0.02, -0.42)
		var sc := 1.0 if ci == 0 else 0.76
		var ns := 8 if ci == 0 else 5
		for si in ns:
			var hs := KRand.mix32(seed0 + ci * 37 + si * 17)
			var az := float(si) * TAU / float(ns) + KRand.unit(hs) * 0.3
			var slen := lerpf(0.56, 0.88, KRand.unit(KRand.mix32(hs + 1))) * sc
			var tip_c := c_gold_tip if (si & 1) == 0 else c_violet_tip
			_add_arched_frond(sprays, off + Vector3(cos(az) * 0.08, -0.04, sin(az) * 0.08), Vector3(cos(az), 0.0, sin(az)),
				0.82, 0.08, slen, slen * 0.62, 0.12, SAMPHIRE_CELLS[(si + ci * 3) % SAMPHIRE_CELLS.size()],
				c_jade_foot, c_coral_mid, tip_c, 3, true)
	# Translucent amber-and-amethyst brine-bladder pearls rising among the coral fingers (card.flora.coral motif!)
	for bi in 8:
		var hb := KRand.mix32(seed0 + bi * 43 + 9)
		var ab := float(bi) * 2.39996 + 0.4
		var rb := lerpf(0.14, 0.84, sqrt(float(bi + 1) / 8.0))
		var bh := lerpf(0.26, 0.58, KRand.unit(hb))
		var p0 := Vector3(cos(ab) * rb, -0.05, sin(ab) * rb)
		var dir_b := Vector3(cos(ab) * 0.18, 1.0, sin(ab) * 0.18).normalized()
		var p1 := p0 + dir_b * bh
		_add_tube(pearls, [p0, p1], [0.028, 0.034], [c_jade_foot, c_coral_mid], 5, 1.0, 1.0, 1.0, 0.35, float(bi))
		var is_amber := (bi & 1) == 0
		_add_dome(pearls, p1 - dir_b * 0.02, dir_b, 0.072, 0.095, 7,
			c_coral_mid if is_amber else Color(0.62, 0.14, 0.86),
			Color(1.32, 0.92, 0.24) if is_amber else Color(1.18, 0.42, 1.12), float(bi))
	return {
		"H": 0.72, "crown_r": 1.15,
		"parts": _pack_parts([
			[_commit_mesh(sprays, false), "card_salt_samphire"],
			[_commit_mesh(pearls, true), "silk_bell"],
		]),
	}


## Worker-safe prototype registration across all 8 arborescent species (all 5 stages of growth!) + 5 floor clusters.
static func build_prototypes(protos: Dictionary, by_species: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var n_protos := 0
	var builders := [
		[38, "silkparasol", 2, _build_silkparasol],
		[39, "peacockfan", 1, _build_peacockfan],
		[40, "chrysanthemum", 1, _build_chrysanthemum],
		[41, "pagodabell", 1, _build_pagodabell],
		[42, "royalmusa", 1, _build_royalmusa],
		[43, "frostlantern", 1, _build_frostlantern],
		[44, "windbonsai", 1, _build_windbonsai],
		[45, "salinechalice", 1, _build_salinechalice],
	]
	for spec_v: Variant in builders:
		var spec: Array = spec_v
		var idx := int(spec[0])
		var sp_name := str(spec[1])
		var n_var := int(spec[2])
		var fn: Callable = spec[3]
		var stg_map := {
			"seedling": [], "sapling": [], "juvenile": [], "mature": [], "veteran": [],
			"juvenile_mid": [], "mature_mid": [], "veteran_mid": [],
		}
		by_species[sp_name] = {"hero": [], "mid": [], "ug": [], "stages": stg_map}

		# 1. Mature (stage 3) — also populates `hero` & `mid` for 100% compatibility with ov_flora.gd & tests
		for vi in n_var:
			for lv in [2, 1]:
				var pkey := "0|%d|%d|%d" % [idx, vi, lv]
				_near = near_on and lv == 2
				protos[pkey] = fn.call(vi, lv == 2, 3)
				(by_species[sp_name]["hero" if lv == 2 else "mid"] as Array).append(pkey)
				(stg_map["mature" if lv == 2 else "mature_mid"] as Array).append(pkey)
				n_protos += 1

		# 2. Seedling (stage 0) & Sapling (stage 1) — compact lightweight near-ground prototypes (`|1`: no cascade shadow dup)
		for stg_pair: Array in [[0, "seedling", "s0"], [1, "sapling", "s1"]]:
			var si := int(stg_pair[0])
			var sname := str(stg_pair[1])
			var stag := str(stg_pair[2])
			var skey := "0|%d|%s|1" % [idx, stag]
			_near = near_on
			protos[skey] = fn.call(0, true, si)
			(stg_map[sname] as Array).append(skey)
			n_protos += 1

		# 3. Juvenile (stage 2) & Veteran (stage 4) — both hero (`|2`) and mid/shadow (`|1`) tiers
		for stg_pair2: Array in [[2, "juvenile", "s2"], [4, "veteran", "s4"]]:
			var si2 := int(stg_pair2[0])
			var sname2 := str(stg_pair2[1])
			var stag2 := str(stg_pair2[2])
			for lv2 in [2, 1]:
				var skey2 := "0|%d|%s|%d" % [idx, stag2, lv2]
				_near = near_on and lv2 == 2
				protos[skey2] = fn.call(0, lv2 == 2, si2)
				(stg_map[sname2 if lv2 == 2 else (sname2 + "_mid")] as Array).append(skey2)
				n_protos += 1

	_near = false
	var ug_builders := [
		["xa_rainbowfern", _build_rainbowfern],
		["xa_jewelbells", _build_jewelbells],
		["xa_chalicebloom", _build_chalicebloom],
		["xa_frostcushion", _build_frostcushion],
		["xa_saltcoral", _build_saltcoral],
	]
	for u_v: Variant in ug_builders:
		var u: Array = u_v
		var u_name := str(u[0])
		var u_fn: Callable = u[1]
		by_species[u_name] = {"hero": [], "mid": [], "ug": []}
		var pkey := "ug|%s|a" % u_name
		protos[pkey] = u_fn.call(0)
		(by_species[u_name]["ug"] as Array).append(pkey)
		n_protos += 1
	return {
		"protos": n_protos,
		"species": builders.size() + ug_builders.size(),
		"stages": STAGES.size(),
		"ms": Time.get_ticks_msec() - t0,
	}


## Resolve a stage-specific prototype key (`hero` vs `mid` tier) for any XaOrientalFlora arborescent species.
static func pick_stage_key(by_species: Dictionary, sp_name: String, stage_name: String, use_hero: bool, unit_r: float) -> String:
	if not by_species.has(sp_name):
		return ""
	var rec: Dictionary = by_species[sp_name]
	var stg_map: Dictionary = rec.get("stages", {})
	if stg_map.is_empty():
		var fallback: Array = rec.get("hero" if use_hero else "mid", [])
		if fallback.is_empty():
			fallback = rec.get("hero", [])
		return str(fallback[int(unit_r * fallback.size()) % fallback.size()]) if not fallback.is_empty() else ""
	var list_key := stage_name
	if not use_hero and stage_name in ["juvenile", "mature", "veteran"]:
		list_key = stage_name + "_mid"
	var keys: Array = stg_map.get(list_key, [])
	if keys.is_empty():
		keys = stg_map.get(stage_name, [])
	if keys.is_empty():
		return ""
	return str(keys[int(unit_r * keys.size()) % keys.size()])


static func _is_lfs_or_missing(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return true
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return true
	var len_b := f.get_length()
	f.close()
	return len_b < 256


static func _tex(path: String, role: String, cache: Dictionary) -> Texture2D:
	var key := path + "|" + role
	if cache.has(key):
		return cache[key]
	if _is_lfs_or_missing(path):
		cache[key] = null
		return null
	var t := KratorCook.texture_file(path, role)
	cache[key] = t
	return t


static var _clear: Texture2D = null


## a 1x1 texture of alpha 0: a card drawn with it is cut whole by the scissor
static func _clear_tex() -> Texture2D:
	if _clear == null:
		var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.0, 0.0, 0.0, 0.0))
		_clear = ImageTexture.create_from_image(img)
	return _clear


## Main-thread material binding (shares xa_flora._dress_lib()'s texture cache so zero textures load twice).
static func dress_materials(protos: Dictionary, repo: String, tex_cache: Dictionary, dream_k: float) -> int:
	var xa_tex := repo + "/biomes/xanadu/tex/"
	var lib_dir := repo + "/core/materials/library/"
	var mats := {}

	var make_bark := func(albedo_p: String, norm_p: String, rough_p: String, desat: float, mode_i: int,
			ir_a: Vector3, ir_b: Vector3, silk_back: float, wind_a: float, n_scale := 1.0, r_lift := 0.14) -> ShaderMaterial:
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
		sm.set_shader_parameter("flip_v", false)
		if albedo_p != "":
			var at := _tex(albedo_p, "albedo", tex_cache)
			if at != null:
				sm.set_shader_parameter("albedo_tex", at)
				sm.set_shader_parameter("has_tex", true)
		if norm_p != "":
			var nt := _tex(norm_p, "normal", tex_cache)
			if nt != null:
				sm.set_shader_parameter("normal_tex", nt)
				sm.set_shader_parameter("has_normal", true)
				sm.set_shader_parameter("normal_scale", n_scale)
		if rough_p != "":
			var rt := _tex(rough_p, "data", tex_cache)
			if rt != null:
				sm.set_shader_parameter("rough_tex", rt)
				sm.set_shader_parameter("has_rough", true)
				sm.set_shader_parameter("rough_lift", r_lift)
		return sm

	var make_fol := func(albedo_p: String, desat: float, at_thr: float, back_l: float, p_irid: Vector4, sway: float) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.FOLIAGE
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("flip_v", false)
		sm.set_shader_parameter("alpha_test", at_thr)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("back_light", back_l)
		sm.set_shader_parameter("petal_irid", p_irid)
		sm.set_shader_parameter("dream_k", dream_k)
		sm.set_shader_parameter("sway_a", sway)
		sm.set_shader_parameter("sway_c", 0.0)
		sm.set_shader_parameter("sway_w", Vector3(0.0, 0.11, 0.0))
		var at := _tex(albedo_p, "albedo", tex_cache)
		if at == null:
			# a card whose texture did not load (missing, an LFS pointer) drew as a solid quad: foliage.gdshader's has_tex
			# defaults to true, so its sampler read the default opaque white and the scissor cut nothing (the 2026-12-14
			# squares). It is drawn with a clear texture instead, so it is not drawn at all, and said
			push_warning("xa_oriental_flora: no card texture %s: its cards are hidden" % albedo_p)
			at = _clear_tex()
		sm.set_shader_parameter("albedo_tex", at)
		sm.set_shader_parameter("has_tex", true)
		return sm

	mats["bark_agate"] = make_bark.call(xa_tex + "bark1.albedo.webp", lib_dir + "wood.petrified/normal.jpg", lib_dir + "wood.petrified/roughness.png",
		0.0, 0, Vector3.ONE, Vector3.ONE, 0.0, 0.045, 1.0, 0.12)
	mats["silk_parasol"] = make_bark.call(lib_dir + "organic.cap.gillcoral/albedo.jpg", lib_dir + "organic.cap.gillcoral/normal.jpg", lib_dir + "organic.cap.gillcoral/roughness.png",
		2.35, 1, Vector3(0.94, 0.98, 1.06), Vector3(1.24, 0.88, 1.16), 0.62, 0.055, 0.95, 0.08)
	mats["bark_filigree"] = make_bark.call(lib_dir + "bark.mosaic/albedo.jpg", lib_dir + "bark.mosaic/normal.jpg", lib_dir + "bark.mosaic/roughness.png",
		2.20, 1, Vector3(0.86, 0.98, 1.24), Vector3(1.38, 0.94, 0.62), 0.0, 0.042, 1.15, 0.10)
	mats["bark_jade_succulent"] = make_bark.call(xa_tex + "bark6.albedo.webp", lib_dir + "skin.cactus/normal.jpg", lib_dir + "skin.cactus/roughness.png",
		0.0, 0, Vector3.ONE, Vector3.ONE, 0.18, 0.038, 1.0, 0.14)
	mats["bark_jade_bamboo"] = make_bark.call(lib_dir + "bark.bamboo.jade/albedo.jpg", lib_dir + "bark.bamboo.jade/normal.jpg", lib_dir + "bark.bamboo.jade/roughness.png",
		2.25, 0, Vector3.ONE, Vector3.ONE, 0.0, 0.065, 1.0, 0.10)
	mats["silk_petal"] = make_bark.call(lib_dir + "organic.cap.gillcoral/albedo.jpg", lib_dir + "organic.cap.gillcoral/normal.jpg", lib_dir + "organic.cap.gillcoral/roughness.png",
		1.60, 1, Vector3(1.0, 0.96, 0.94), Vector3(1.16, 0.92, 0.88), 0.50, 0.038, 0.90, 0.10)
	mats["silk_bell"] = make_bark.call(lib_dir + "organic.cap.gillcoral/albedo.jpg", lib_dir + "organic.cap.gillcoral/normal.jpg", lib_dir + "organic.cap.gillcoral/roughness.png",
		2.45, 1, Vector3(0.92, 1.04, 0.98), Vector3(1.26, 0.86, 1.24), 0.72, 0.075, 0.80, 0.06)
	mats["silk_frost"] = make_bark.call(lib_dir + "organic.cap.gillcoral/albedo.jpg", lib_dir + "organic.cap.gillcoral/normal.jpg", lib_dir + "organic.cap.gillcoral/roughness.png",
		2.55, 1, Vector3(0.92, 1.08, 1.14), Vector3(1.18, 0.92, 1.08), 0.84, 0.035, 0.75, 0.06)
	mats["bark_frost_cushion"] = make_bark.call(lib_dir + "foliage.tea.clipped/albedo.jpg", lib_dir + "foliage.tea.clipped/normal.jpg", lib_dir + "foliage.tea.clipped/roughness.png",
		2.40, 0, Vector3.ONE, Vector3.ONE, 0.20, 0.015, 1.15, 0.12)
	mats["bark_royal_plum"] = make_bark.call(xa_tex + "bark3.albedo.webp", lib_dir + "bark.juniper/normal.jpg", lib_dir + "bark.juniper/roughness.png",
		0.0, 0, Vector3.ONE, Vector3.ONE, 0.22, 0.040, 1.1, 0.14)
	mats["silk_chalice"] = make_bark.call(xa_tex + "bark4_rib.albedo.webp" if FileAccess.file_exists(xa_tex + "bark4_rib.albedo.webp") else (lib_dir + "bark.frill.ribbed/albedo.jpg"),
		lib_dir + "bark.frill.ribbed/normal.jpg", lib_dir + "bark.frill.ribbed/roughness.png",
		2.30, 1, Vector3(0.88, 1.12, 1.16), Vector3(1.34, 0.72, 1.08), 0.68, 0.045, 1.05, 0.05)

	mats["card_peacockfan"] = make_fol.call(lib_dir + "card.lacefan.tree/albedo.png", 1.42, 0.22, 0.52, Vector4(0.04, 0.48, 0.96, 0.34), 0.055)
	mats["card_chrysanthemum"] = make_fol.call(lib_dir + "card.flower.spiderlily/albedo.png", 3.35, 0.30, 0.55, Vector4(0.95, 0.32, 0.04, 0.28), 0.045)
	mats["card_royal_paddle"] = make_fol.call(xa_tex + "banana.albedo.webp", 0.0, 0.40, 0.48, Vector4(0.72, 0.08, 0.86, 0.38), 0.055)
	mats["card_rainbow_fern"] = make_fol.call(lib_dir + "card.fern.porcelain/albedo.png", 2.95, 0.32, 0.50, Vector4(0.24, 0.08, 0.92, 0.45), 0.055)
	mats["card_teal_sword"] = make_fol.call(xa_tex + "reed.albedo.webp", 0.0, 0.36, 0.44, Vector4(0.28, 0.92, 0.88, 0.38), 0.050)
	mats["card_irid_lily"] = make_fol.call(lib_dir + "card.lily.iridescent/albedo.png", 0.0, 0.38, 0.72, Vector4(1.12, 0.86, 1.18, 0.55), 0.045)
	mats["card_frost_rosette"] = make_fol.call(lib_dir + "card.rosette.crownsilver/albedo.png", 2.10, 0.28, 0.62, Vector4(0.72, 1.06, 1.14, 0.46), 0.032)
	mats["card_wind_juniper"] = make_fol.call(lib_dir + "card.juniper/albedo.png", 2.15, 0.30, 0.44, Vector4(0.38, 0.96, 0.86, 0.32), 0.036)
	mats["card_coral_chalice"] = make_fol.call(lib_dir + "card.petal.coral/albedo.png", 2.05, 0.28, 0.64, Vector4(1.08, 0.36, 0.92, 0.48), 0.042)
	mats["card_salt_samphire"] = make_fol.call(lib_dir + "card.samphire/albedo.png", 2.65, 0.30, 0.48, Vector4(1.12, 0.54, 0.28, 0.38), 0.038)
	# the ranges' conifers (xa_station_flora.gd): the agate pine's chalk-white bark and pine needles, the mist spruce's scaled bark
	# and spruce sprays (the library's own conifer cards; the agate bark and the juniper card read as bare red spikes)
	mats["bark_station_pale"] = make_bark.call(lib_dir + "bark.ghostwood/albedo.jpg", lib_dir + "bark.ghostwood/normal.jpg", lib_dir + "bark.ghostwood/roughness.png",
		0.0, 0, Vector3.ONE, Vector3.ONE, 0.0, 0.030, 1.0, 0.12)
	mats["bark_station_spruce"] = make_bark.call(lib_dir + "bark.spruce/albedo.jpg", lib_dir + "bark.spruce/normal.jpg", lib_dir + "bark.spruce/roughness.png",
		0.0, 0, Vector3.ONE, Vector3.ONE, 0.0, 0.030, 1.0, 0.12)
	mats["card_station_pine"] = make_fol.call(lib_dir + "card.pine/albedo.png", 0.0, 0.32, 0.40, Vector4(0.0, 0.0, 0.0, 0.0), 0.030)
	mats["card_station_spruce"] = make_fol.call(lib_dir + "card.spruce/albedo.png", 0.0, 0.32, 0.40, Vector4(0.0, 0.0, 0.0, 0.0), 0.030)

	var bound := 0
	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			if not pt.has("ori_mat"):
				continue
			var mname := str(pt["ori_mat"])
			if mats.has(mname):
				pt["material"] = mats[mname]
				pt["oriental_dressed"] = true
				bound += 1
	return bound
