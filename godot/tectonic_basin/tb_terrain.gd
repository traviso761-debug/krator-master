extends RefCounted
## SE TECTONIC BASIN GEOLOGICAL TERRAIN & SETPIECE ENGINE (`godot/tectonic_basin/tb_terrain.gd`).
##
## Faithful GDScript representation of the three SE Tectonic Basin provinces and their stress-hinge transitions:
##   1. THE PITS (`siphon-pits`): Two-stage cryomagmatic maar-diatreme + magma-withdrawal piston collapse (`stepcut`),
##      6.0 m inter-maar knife-edge septum (`arete`), Voronoi periglacial frost polygons (`KFROST`), boiling geyserite
##      sinter cones & mud pots, thermally gated `polynya` shore-ice leads, and walk-in Fibonacci-raycast Amethyst Geodes.
##   2. THE CHASMS (`loom-chasms`): Conjugate extensional flood-basalt graben slots with Quilez uneven-capsule heads
##      (`scHead`), Weave-Step monocline flow-top cliff risers, exact 60-step bisection 3D `KSPAN` catenary solver &
##      geotechnical anchor-hardness gate for living cables & buoyant H2 pioneer shoots, and Lake Nim halite pool rims.
##   3. THE SLABS (`slabfields`): `KSlab` tilted flood-basalt crustal thrust blocks (`38d-core-slab.js` / `kslab.gd`),
##      Heim-runout sturzstrom rockslide aprons, Leaner magmatic-sill bradyseismic cracks & tilted strandlines, and
##      walk-in cold block-talus caves beneath field-sized sturzstrom megablocks.
##   4. INTER-BIOME TRANSITIONS: Elastic flexural stress-hinge partition-of-unity blending, fault-cleaved horseshoe
##      maars dammed by terraced white travertine sills (`Siphon-Breach`), overlapping en-echelon tilted basalt relay
##      ramps (`KRELIEF.relay`), hydrothermal silicified loess/tuff tent-rock needles (`Warp Head`), and dilational
##      boiling-quartz `gjar` fissures detonating into permafrost maar pit-chains (`Singing Gjar -> Siphon Rim`).

const KSlabScript := preload("res://tests/terrain/kslab.gd")
const KRand := preload("res://tests/rand/krand.gd")


# ==============================================================================
# 0. DETERMINISTIC NOISE, SMOOTHSTEP & PARTITION-OF-UNITY TRANSITION BLEND
# ==============================================================================

static func sm01(e0: float, e1: float, x: float) -> float:
	if absf(e1 - e0) < 1e-9:
		return 1.0 if x >= e1 else 0.0
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func fbm2(x: float, z: float, seed_i: int, octaves: int = 4) -> float:
	return float(KRand.fbm(x, 0.5, z, octaves, seed_i)) * 2.0 - 1.0


static func partition_of_unity_blend(heights: PackedFloat32Array, weights: PackedFloat32Array) -> float:
	var n := mini(heights.size(), weights.size())
	if n <= 0:
		return 0.0
	var num := 0.0
	var den := 0.0
	for i: int in n:
		var w := maxf(0.0, weights[i])
		num += heights[i] * w
		den += w
	return (num / den) if den > 1e-6 else heights[0]


static func flexural_hinge_deflection(dist_north_m: float, w0_m: float = 950.0, alpha_m: float = 80000.0) -> Dictionary:
	## Elastic lithospheric flexure profile north of the +4.3 km Siphon Pits flood-basalt load (`slabfields/PLAN.md` §2):
	##   0 < x < (PI/4)*alpha     : compressional moat -> tilted thrust slabs (Backstop, Leaner, Halves, Anvil)
	##   x == (PI/4)*alpha        : zero-curvature stress hinge -> phreatomagmatic maars & paterae
	##   (PI/4)*alpha < x < 5PI/4 : tensile flexural forebulge -> Loom Chasms extensional horst-and-graben net
	var u := dist_north_m / maxf(alpha_m, 1.0)
	var eu := exp(-u)
	var w := w0_m * eu * (cos(u) + sin(u))
	# Bending curvature proportional to d2w/dx2 ~ -2 * exp(-u) * cos(u - PI/2) -> flips sign at u = PI/4!
	var stress_sign := sin(u - PI * 0.25) * eu # <0 thrust compression, 0 hinge, >0 normal-fault tension
	var regime := "hinge_maar"
	if u < PI * 0.22:
		regime = "compressional_slab"
	elif u > PI * 0.28:
		regime = "tensile_chasm"
	return {"deflection_m": w, "stress": stress_sign, "regime": regime}


# ==============================================================================
# 1. THE PITS (SIPHON PITS): STEPPED MAARS, ARETE SEPTA, FROST POLYGONS & GEODES
# ==============================================================================

static func eval_siphon_pit(
	x: float,
	z: float,
	base_h: float,
	center: Vector2,
	radius_m: float,
	floor_y: float,
	steps: int = 3,
	tread_m: float = 36.0,
	riser_m: float = 6.0,
	warp_amp: float = 48.0,
	seed_i: int = 9830
) -> Dictionary:
	var wx := x + warp_amp * fbm2(x * 0.0011, z * 0.0011, seed_i, 3)
	var wz := z + warp_amp * fbm2(x * 0.0011 + 4.7, z * 0.0011 - 2.3, seed_i + 17, 3)
	var d := Vector2(wx - center.x, wz - center.y).length()
	var e := radius_m - d
	var tuff_collar := 14.0 * exp(-pow((d - radius_m * 1.08) / maxf(radius_m * 0.14, 18.0), 2.0))
	var g := base_h + tuff_collar
	if e < -3.0:
		return {"h": g, "part": "plateau", "e": e, "share": 0.0}
	var n_st := maxi(1, steps)
	var sh := 0.0
	var at_e := 0.0
	var part := "rim"
	for i: int in n_st:
		var drop_w := 1.0 / float(n_st)
		var r_k := sm01(at_e, at_e + riser_m, e)
		sh += drop_w * r_k
		if e >= at_e and e < at_e + riser_m:
			part = "riser"
		elif e >= at_e + riser_m and i < n_st - 1 and e < at_e + riser_m + tread_m:
			part = "tread"
		at_e += riser_m + (tread_m if i < n_st - 1 else 0.0)
	if e >= at_e:
		part = "floor"
	var lip := 1.5 * sm01(-3.0, 0.0, e) * (1.0 - sm01(0.0, 3.0, e))
	var h := lerpf(g, floor_y, clampf(sh, 0.0, 1.0)) + lip
	return {"h": h, "part": part, "e": e, "share": clampf(sh, 0.0, 1.0)}


static func eval_arete_septum(x: float, z: float, crest_y: float = 4269.0, floor_y: float = 3850.0) -> Dictionary:
	## Twin coalescing elliptical pits (`c = [0, +-1253]`, `rx = 2000, rz = 1250`) leaving a 6.0 m knife-edge bridge at z=0.
	var warp_gate := sm01(520.0, 820.0, absf(x))
	var wx := x + 8.0 * warp_gate * fbm2(x * 0.002, z * 0.002, 9841, 2)
	var wz := z + 8.0 * warp_gate * fbm2(x * 0.002 + 2.1, z * 0.002, 9842, 2)
	var h := crest_y + 0.45 * fbm2(x * 0.025, z * 0.025, 9843, 2)
	var part := "crest"
	for sgn: float in [-1.0, 1.0]:
		var cz := sgn * 1253.0
		var rn := sqrt(pow(wx / 2000.0, 2.0) + pow((wz - cz) / 1250.0, 2.0))
		var e := (1.0 - rn) * 1250.0
		if e > 0.0:
			var sh := 0.55 * sm01(0.0, 3.0, e) + 0.45 * sm01(25.0, 28.0, e)
			var y_pit := lerpf(crest_y, floor_y, clampf(sh, 0.0, 1.0))
			if y_pit < h:
				h = y_pit
				part = "floor" if e > 28.0 else ("tread" if (e > 3.0 and e < 25.0) else "riser")
	return {"h": h, "part": part, "crest_width_m": 6.0}


static func eval_frost_polygons(x: float, z: float, cell_m: float = 12.0, seed_i: int = 9860) -> float:
	## Periglacial Voronoi ice-wedge polygon troughs (`KFROST` `42-core-frost.js`).
	var px := x / maxf(cell_m, 1.0)
	var pz := z / maxf(cell_m, 1.0)
	var ix := int(floor(px))
	var iz := int(floor(pz))
	var d1 := 1e9
	var d2 := 1e9
	for dz: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var cx := float(ix + dx) + 0.15 + 0.70 * KRand.unit(KRand._hash3(seed_i, ix + dx, iz + dz, 1))
			var cz := float(iz + dz) + 0.15 + 0.70 * KRand.unit(KRand._hash3(seed_i, ix + dx, iz + dz, 2))
			var d := Vector2(px - cx, pz - cz).length()
			if d < d1:
				d2 = d1
				d1 = d
			elif d < d2:
				d2 = d
	var edge := clampf(1.0 - (d2 - d1) * 3.2, 0.0, 1.0)
	return -0.34 * edge * edge + 0.14 * 4.0 * edge * (1.0 - edge)


# ==============================================================================
# 2. THE CHASMS (LOOM CHASMS): QUILEZ HEADS, MONOCLINES & KSPAN LIVING CABLES
# ==============================================================================

static func quilez_amphitheatre_sd(u: float, perp: float, w_outer: float, r_bowl: float, head_len: float) -> float:
	var hl := maxf(head_len, 1.0)
	var b := clampf((w_outer - r_bowl) / hl, -0.98, 0.98)
	var c := sqrt(maxf(1e-6, 1.0 - b * b))
	var py := hl - u
	var kk := -b * perp + c * py
	if kk < 0.0:
		return Vector2(perp, py).length() - w_outer
	if kk > c * hl:
		return Vector2(perp, py - hl).length() - r_bowl
	return perp * c + py * b - w_outer


static func eval_loom_slot(
	x: float,
	z: float,
	base_h: float,
	seg_a: Vector2,
	seg_b: Vector2,
	half_w_floor: float = 70.0,
	depth_m: float = 180.0,
	tread_m: float = 40.0,
	head_len: float = 700.0,
	amph_ratio: float = 0.35,
	wall_keep: float = 0.0
) -> Dictionary:
	var ab := seg_b - seg_a
	var len_ab := maxf(ab.length(), 1.0)
	var dir := ab / len_ab
	var rel := Vector2(x, z) - seg_a
	var s := rel.dot(dir)
	var perp := absf(rel.x * (-dir.y) + rel.y * dir.x)
	var riser_m := 3.0
	var w_outer := half_w_floor + tread_m + 2.0 * riser_m
	var r_bowl := maxf(8.0, amph_ratio * w_outer)
	var u_tip := minf(s, len_ab - s)
	var e_in := w_outer - perp
	if u_tip <= head_len:
		e_in = -quilez_amphitheatre_sd(u_tip, perp, w_outer, r_bowl, head_len)
	if e_in < -3.0:
		return {"h": base_h, "part": "mesa", "e": e_in}
	var f_depth := wall_keep + (1.0 - wall_keep) * sm01(-r_bowl, head_len, u_tip)
	var sh := (0.54 * sm01(0.0, riser_m, e_in) + 0.46 * sm01(riser_m + tread_m, 2.0 * riser_m + tread_m, e_in)) * f_depth
	var lip := 1.2 * sm01(-3.0, 0.0, e_in) * (1.0 - sm01(0.0, 3.0, e_in))
	var part := "floor" if e_in >= 2.0 * riser_m + tread_m else ("tread" if (e_in >= riser_m and e_in < riser_m + tread_m) else "riser")
	return {"h": base_h - depth_m * clampf(sh, 0.0, 1.0) + lip, "part": part, "e": e_in}


static func eval_monocline_terraces(
	x: float,
	z: float,
	base_h: float,
	rise_m: float = 22.0,
	riser_frac: float = 0.07,
	bund_m: float = 0.0,
	wobble_frac: float = 0.18,
	seed_i: int = 99210
) -> Dictionary:
	var off := wobble_frac * rise_m * fbm2(x / 90.0, z / 90.0, seed_i, 3)
	var u := (base_h - off) / maxf(rise_m, 0.2)
	var k := floorf(u)
	var f := u - k
	var y_ter := off + rise_m * (k + sm01(1.0 - riser_frac, 1.0, f) + 0.5 * (1.0 - riser_frac))
	if bund_m > 0.001:
		y_ter += bund_m * exp(-pow((f - (1.0 - riser_frac * 0.85)) / 0.065, 2.0))
	var part := "riser" if f >= (1.0 - riser_frac) else "tread"
	return {"h": y_ter, "part": part, "field_idx": int(k)}


static func solve_kspan_catenary(
	a: Vector3,
	b: Vector3,
	slack: float = 0.028,
	up_arch: bool = false,
	radius_m: float = 0.095,
	anchor_hardness_min: float = 0.90
) -> Dictionary:
	## Exact 60-step bisection 3D Catenary Solver (`45-core-span.js` + `85-host-canopy.js` geotechnical pull gate).
	## `up_arch = false` -> hanging grown iron-silica living cable; `up_arch = true` -> buoyant H2/CH4 pioneer shoot!
	var dx := b.x - a.x
	var dz := b.z - a.z
	var D := sqrt(dx * dx + dz * dz)
	if D < 0.5:
		return {"ok": false}
	var dy_signed := (b.y - a.y) * (-1.0 if up_arch else 1.0)
	var chord := a.distance_to(b)
	var L := maxf(chord * (1.0 + maxf(slack, 0.003)), sqrt(D * D + dy_signed * dy_signed) * 1.001)
	var target := sqrt(maxf(L * L - dy_signed * dy_signed, D * D * 1.0002))

	# Bisection in ln(c) for 2*c*sinh(D / (2*c)) = target
	var lo := log(maxf(D * 0.04, 0.2))
	var hi := log(maxf(D * 80.0, 200.0))
	for _it: int in 60:
		var mid := 0.5 * (lo + hi)
		var c_try := exp(mid)
		var lhs := 2.0 * c_try * sinh(minf(D / (2.0 * c_try), 25.0))
		# Larger c -> smaller D/(2c) -> lhs approaches D (decreases toward D)
		if lhs > target:
			lo = mid
		else:
			hi = mid
	var c := exp(0.5 * (lo + hi))
	var sh_half := sinh(minf(D / (2.0 * c), 25.0))
	var ratio := dy_signed / maxf(2.0 * c * sh_half, 1e-5)
	var x0 := 0.5 * D - c * asinh(ratio)
	var k_off := -c * cosh(clampf(x0 / c, -25.0, 25.0))

	# Geotechnical iron-silica cable tension & basalt hardness pullout gate (rho = 3380 kg/m3, g = 7.4 m/s2)
	var w_per_m := PI * radius_m * radius_m * 3380.0 * 7.4
	var H_ten := w_per_m * c
	var T_a := H_ten * cosh(clampf(-x0 / c, -25.0, 25.0)) / 1e6 # MN
	var T_b := H_ten * cosh(clampf((D - x0) / c, -25.0, 25.0)) / 1e6
	var T_hold := 0.30 + 1.20 * clampf(anchor_hardness_min, 0.0, 1.0) # MN (colon/entab ~1.38-1.44 MN, bole ~0.54 MN)
	var geo_ok := up_arch or (maxf(T_a, T_b) <= T_hold)

	return {
		"ok": geo_ok,
		"a": a,
		"b": b,
		"D": D,
		"c": c,
		"x0": x0,
		"k": k_off,
		"up": up_arch,
		"radius": radius_m,
		"tension_mn": maxf(T_a, T_b),
		"hold_mn": T_hold,
	}


static func sample_kspan_point(span: Dictionary, t: float) -> Vector3:
	var u := clampf(t, 0.0, 1.0)
	var a: Vector3 = span["a"]
	var b: Vector3 = span["b"]
	var D := float(span["D"])
	var c := float(span["c"])
	var x0 := float(span["x0"])
	var k_off := float(span["k"])
	var up_arch := bool(span["up"])
	var x_loc := D * u
	var y_loc := c * cosh(clampf((x_loc - x0) / c, -25.0, 25.0)) + k_off
	var wy := (a.y - y_loc) if up_arch else (a.y + y_loc)
	return Vector3(lerpf(a.x, b.x, u), wy, lerpf(a.z, b.z, u))


# ==============================================================================
# 3. THE SLABS (SLAB FIELDS): KSLAB WRAPPER, STURZSTROM APRONS & BRADYSEISM
# ==============================================================================

static func create_kslab_from_export(rec: Dictionary) -> RefCounted:
	return KSlabScript.from_export(rec)


static func eval_sturzstrom_apron(
	x: float,
	z: float,
	z_foot: float,
	x0: float = 150.0,
	run_ap: float = 3600.0,
	t_foot: float = 110.0,
	rim_factor: float = 1.25,
	half0: float = 2500.0,
	half1: float = 1500.0,
	h_lev: float = 18.0,
	h_hum: float = 22.0,
	seed_i: int = 5130
) -> float:
	## Long-runout sturzstrom rockslide apron (`slabfields/src/45-host-stage.js`): lateral levees, raised distal rim,
	## longitudinal flow grooves, and transverse compression ridges.
	var t := (z_foot - z) / maxf(run_ap, 1.0)
	if t < -0.06 or t > 1.06:
		return 0.0
	var hw := lerpf(half0, half1, clampf(t, 0.0, 1.0))
	var u := (x - x0) / maxf(hw, 1.0)
	var r := absf(u) if t < 0.55 else Vector2(u, (t - 0.55) / 0.45).length()
	var env := sm01(1.0, 0.95, r) * sm01(-0.06, 0.04, t)
	if env <= 1e-4:
		return 0.0
	var fbm1 := float(KRand.fbm(x * 0.004, 0.5, z * 0.004, 3, seed_i))
	var n2 := fbm2(x * 0.009, z * 0.009, seed_i + 11, 2)
	var n3 := fbm2(x * 0.032, z * 0.032, seed_i + 23, 2)
	var body := t_foot * (1.0 - 0.5 * clampf(t, 0.0, 1.0))
	var distal_rim := t_foot * (rim_factor - 1.0) * exp(-pow((t - 0.92) / 0.05, 2.0)) * sm01(0.75, 0.85, 1.0 - 0.5 * absf(u))
	var levee := h_lev * exp(-pow((absf(u) - 0.86) / 0.07, 2.0)) * (1.0 - sm01(0.70, 0.95, t))
	var hummock := 2.0 * h_hum * maxf(-0.3, fbm1 - 0.45) * (0.35 + 0.65 * clampf(t, 0.0, 1.0))
	var grooves := 5.0 * sin(38.0 * u) * (1.0 - sm01(0.20, 0.50, t)) * sm01(0.02, 0.12, t)
	var comp_ridges := 6.0 * sin((t * run_ap) / 48.0 + 2.0 * n2) * sm01(0.68, 0.86, t)
	return env * (body + distal_rim + levee + hummock + grooves + comp_ridges + 3.0 * n3)


static func eval_en_echelon_relay_ramps(x: float, z: float, base_h: float, segments: Array, seed_i: int = 5190) -> Dictionary:
	## Overlapping en-echelon faulted basalt relay ramps (`KRELIEF.relay` `38c-core-landforms.js`).
	var n_med := fbm2(x * 0.006, z * 0.006, seed_i, 3)
	var lift := 0.0
	var ramp_mask := 0.0
	for seg_v: Variant in segments:
		var seg: Dictionary = seg_v
		var x0_f := float(seg.get("x0", 0.0))
		var sl_z := float(seg.get("slope_z", 0.22))
		var z_lo := float(seg.get("z_lo", -1800.0))
		var z_hi := float(seg.get("z_hi", 1800.0))
		var tip_l := float(seg.get("tip_len", 320.0))
		var throw_m := float(seg.get("throw_m", 120.0))
		var w_face := float(seg.get("w_face", 52.0))
		var tp := sm01(z_lo, z_lo + tip_l, z) * sm01(z_hi, z_hi - tip_l, z)
		var dd := x - (x0_f + sl_z * z + 12.0 * n_med)
		var face_sh := pow(sm01(-8.0, w_face, dd), 0.62)
		var back_tilt := -0.045 * maxf(0.0, dd - w_face) * exp(-maxf(0.0, dd - w_face) / 260.0)
		var lip_up := 4.5 * exp(-pow((dd - w_face) / 22.0, 2.0))
		lift += tp * (throw_m * face_sh + back_tilt + lip_up)
		ramp_mask = maxf(ramp_mask, tp * sm01(-12.0, 26.0, dd))
	return {"h": base_h + lift, "lift": lift, "basalt_mask": ramp_mask}


# ==============================================================================
# 4. WATERTIGHT CLOCKWISE 3D GEOLOGICAL MESH BUILDERS (ZERO WINDING-FLIP HOLES!)
# ==============================================================================

static func _finalize_grid_mesh(
	V: PackedVector3Array,
	UV0: PackedVector2Array,
	C: PackedColorArray,
	IDX: PackedInt32Array,
	mat: Material
) -> ArrayMesh:
	var N := PackedVector3Array()
	N.resize(V.size())
	var n_tri := int(IDX.size() / 3)
	for ti: int in n_tri:
		var ia := IDX[ti * 3]
		var ib := IDX[ti * 3 + 1]
		var ic := IDX[ti * 3 + 2]
		# Godot clockwise front-face outward normal = (V[ic] - V[ia]).cross(V[ib] - V[ia])
		var fn := (V[ic] - V[ia]).cross(V[ib] - V[ia])
		N[ia] += fn
		N[ib] += fn
		N[ic] += fn
	for vi: int in N.size():
		var l2 := N[vi].length_squared()
		N[vi] = (N[vi] / sqrt(l2)) if l2 > 1e-10 else Vector3.UP
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV0
	if C.size() == V.size():
		arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if mat != null:
		am.surface_set_material(0, mat)
	return am


static func build_kspan_cable_span(
	span: Dictionary,
	mat_cable: Material,
	mat_bladder: Material,
	seed_i: int = 9931
) -> Node3D:
	## Builds a 3D braided catenary living cable (`up=false`) or buoyant H2 pioneer shoot (`up=true`)
	## with terminal icosahedral/ribbed lift bladders and basalt anchor holdfast collars!
	var root := Node3D.new()
	root.name = "LivingCableSpan"
	var up_arch := bool(span.get("up", false))
	var rad := float(span.get("radius", 0.095))
	var n_seg := 26
	var sides := 7
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()

	var pts: Array[Vector3] = []
	for i: int in range(n_seg + 1):
		pts.append(sample_kspan_point(span, float(i) / float(n_seg)))

	var acc_len := 0.0
	for ri: int in range(n_seg + 1):
		var p := pts[ri]
		if ri > 0:
			acc_len += p.distance_to(pts[ri - 1])
		var t_u := float(ri) / float(n_seg)
		# Flared anchor holdfast necks at ends (t near 0 or 1)
		var end_flare := 1.0 + 1.85 * maxf(sm01(0.10, 0.0, t_u), sm01(0.90, 1.0, t_u))
		var r_here := rad * end_flare * (0.94 + 0.12 * sin(acc_len * 2.4))
		var tan_v := (pts[mini(ri + 1, n_seg)] - pts[maxi(ri - 1, 0)]).normalized()
		if tan_v.length_squared() < 0.01:
			tan_v = Vector3.RIGHT
		var ref := Vector3.FORWARD if absf(tan_v.y) > 0.92 else Vector3.UP
		var ex := tan_v.cross(ref).normalized()
		var ez := tan_v.cross(ex).normalized()
		for si: int in range(sides + 1):
			var u := float(si) / float(sides)
			var ang := u * TAU + acc_len * 0.35
			var nrm := ex * cos(ang) + ez * sin(ang)
			V.append(p + nrm * r_here)
			UV0.append(Vector2(u * 2.0, acc_len * 0.55))
			var shade := 0.88 + 0.12 * sin(float(si) * 2.1 + float(seed_i))
			C.append(Color(shade, shade * 0.97, shade * 0.94, 1.0))

	var stride := sides + 1
	for ri2: int in n_seg:
		for si2: int in sides:
			var a := ri2 * stride + si2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, c, b, b, c, d])

	var mi := MeshInstance3D.new()
	mi.name = "CableCord"
	mi.mesh = _finalize_grid_mesh(V, UV0, C, IDX, mat_cable)
	root.add_child(mi)

	# Add buoyant H2 lift bladders along pioneer arches OR amber nutrient gall-bladders along grown cables!
	if mat_bladder != null:
		var n_bl := 5 if up_arch else 4
		for bi: int in n_bl:
			var tb := lerpf(0.18, 0.82, (float(bi) + 0.5) / float(n_bl)) + 0.04 * (KRand.unit(KRand._hash3(seed_i, bi, 1, 7)) - 0.5)
			var pb := sample_kspan_point(span, clampf(tb, 0.12, 0.88))
			var bl_r := (0.42 + 0.26 * KRand.unit(KRand._hash3(seed_i, bi, 2, 7))) if up_arch else (0.24 + 0.18 * KRand.unit(KRand._hash3(seed_i, bi, 3, 7)))
			var b_mi := MeshInstance3D.new()
			b_mi.name = "CableBladder_%d" % bi
			b_mi.mesh = build_pleated_bladder_mesh(bl_r, bl_r * (1.35 if up_arch else 1.15), mat_bladder, seed_i + bi * 13)
			b_mi.position = pb + Vector3(0.0, bl_r * 0.82 if up_arch else -bl_r * 0.72, 0.0)
			root.add_child(b_mi)
	return root


static func build_pleated_bladder_mesh(rxz: float, ry: float, mat: Material, seed_i: int = 101) -> ArrayMesh:
	var rings := 8
	var segs := 12
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var phi := v * PI
		var sp := sin(phi)
		var cp := cos(phi)
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var th := u * TAU
			var pleat := 1.0 + 0.11 * cos(th * 8.0) * sp
			var px := cos(th) * sp * rxz * pleat
			var pz := sin(th) * sp * rxz * pleat
			var py := -cp * ry
			V.append(Vector3(px, py, pz))
			UV0.append(Vector2(u * 2.0, v * 1.5))
			var rib := 0.84 + 0.16 * (0.5 + 0.5 * cos(th * 8.0))
			C.append(Color(rib, rib * 0.94, rib * 0.86, 1.0))
	var stride := segs + 1
	for ri2: int in rings:
		for si2: int in segs:
			var a := ri2 * stride + si2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])
	return _finalize_grid_mesh(V, UV0, C, IDX, mat)


static func build_walkin_amethyst_geode(
	mat_basalt: Material,
	mat_agate: Material,
	mat_amethyst: Material,
	scale_k: float = 1.0,
	seed_i: int = 9890
) -> Node3D:
	## Walk-in split vesicular-basalt Amethyst Geode Ejecta Block (`stations/pitfloor/87g-host-geode.js` & `monocline`):
	##   - Outer craggy vesicular basalt boulder shell (`8.8 x 7.4 x 6.4 m`) with a walk-in front arch breach (+Z)
	##   - Banded agate/chalcedony inner doorway rind
	##   - Fibonacci-sphere raycast inner druze lining (~780 hexagonal terminated violet amethyst points!)
	var root := Node3D.new()
	root.name = "WalkInAmethystGeode"

	var rx := 4.4 * scale_k
	var ry := 3.4 * scale_k
	var rz := 3.9 * scale_k
	var rings := 14
	var segs := 24

	# 1. Outer vesicular basalt carapace (omitting front walk-in doorway sector around th ~ PI/2, v in [0.35..0.88])
	var Vo := PackedVector3Array()
	var UVo := PackedVector2Array()
	var Co := PackedColorArray()
	var IDXo := PackedInt32Array()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var phi := v * PI * 0.62 # dome from apex (0) down below base (0.62*PI)
		var sp := sin(phi)
		var cp := cos(phi)
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var th := u * TAU
			var crag := 1.0 + 0.14 * fbm2(cos(th) * 2.1 + v * 2.4, sin(th) * 2.1 - v * 1.7, seed_i, 3)
			var px := cos(th) * sp * rx * crag
			var pz := sin(th) * sp * rz * crag
			var py := maxf(-0.35, (cp * 0.85 + 0.25) * ry * crag)
			Vo.append(Vector3(px, py, pz))
			UVo.append(Vector2(u * 4.0, v * 3.0))
			Co.append(Color(0.92, 0.90, 0.88, 1.0))

	# 2. Inner agate-rind vault cavity (`0.64x` shell radius)
	var Vi := PackedVector3Array()
	var UVi := PackedVector2Array()
	var Ci := PackedColorArray()
	var IDXi := PackedInt32Array()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var phi := v * PI * 0.60
		var sp := sin(phi)
		var cp := cos(phi)
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var th := u * TAU
			var wob := 1.0 + 0.06 * sin(th * 5.0 + v * 4.0)
			var px := cos(th) * sp * (rx * 0.62) * wob
			var pz := sin(th) * sp * (rz * 0.62) * wob
			var py := maxf(0.02, (cp * 0.84 + 0.24) * (ry * 0.66) * wob)
			Vi.append(Vector3(px, py, pz))
			UVi.append(Vector2(u * 3.0, v * 2.5))
			var band := 0.82 + 0.18 * sin(v * 26.0 + u * 8.0)
			Ci.append(Color(band, band * 0.98, minf(1.0, band * 1.06), 1.0))

	var stride := segs + 1
	var is_door := func(ri_k: int, si_k: int) -> bool:
		var u_m := (float(si_k) + 0.5) / float(segs)
		var v_m := (float(ri_k) + 0.5) / float(rings)
		# Front doorway faces +Z (th = PI/2 -> u = 0.25)
		return absf(u_m - 0.25) < 0.115 and v_m > 0.30

	for ri2: int in rings:
		for si2: int in segs:
			if is_door.call(ri2, si2):
				continue
			var a := ri2 * stride + si2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDXo.append_array([a, b, c, b, d, c])
			# Inner cavity faces inward -> reversed winding!
			IDXi.append_array([a, c, b, b, c, d])

	# Stitch breached agate rind collar around doorway opening connecting outer basalt to inner vault!
	var Vr := PackedVector3Array()
	var UVr := PackedVector2Array()
	var Cr := PackedColorArray()
	var IDXr := PackedInt32Array()
	for ri3: int in rings:
		for si3: int in segs:
			if is_door.call(ri3, si3):
				continue
			var a0 := ri3 * stride + si3
			# Left/right/top doorway frame edges
			var neighbors := [
				[ri3, (si3 + 1) % segs, a0 + 1, a0 + stride + 1, a0, a0 + stride],
				[ri3, (si3 - 1 + segs) % segs, a0 + stride, a0, a0 + stride + 1, a0 + 1],
				[ri3 + 1, si3, a0 + stride, a0 + stride + 1, a0, a0 + 1],
			]
			for nb: Array in neighbors:
				var nr: int = nb[0]
				var ns: int = nb[1]
				if nr >= rings or is_door.call(nr, ns):
					var e0: int = nb[2]
					var e1: int = nb[3]
					var base_r := Vr.size()
					Vr.append_array([Vo[e0], Vo[e1], Vi[e0], Vi[e1]])
					UVr.append_array([Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, 1.0)])
					Cr.append_array([Color(0.86, 0.88, 0.94), Color(0.86, 0.88, 0.94), Color(0.72, 0.62, 0.88), Color(0.72, 0.62, 0.88)])
					IDXr.append_array([base_r, base_r + 1, base_r + 2, base_r + 1, base_r + 3, base_r + 2])

	var mi_out := MeshInstance3D.new()
	mi_out.name = "BasaltEjectaShell"
	mi_out.mesh = _finalize_grid_mesh(Vo, UVo, Co, IDXo, mat_basalt)
	mi_out.create_trimesh_collision()
	root.add_child(mi_out)

	var mi_in := MeshInstance3D.new()
	mi_in.name = "AgateVaultWall"
	mi_in.mesh = _finalize_grid_mesh(Vi, UVi, Ci, IDXi, mat_agate)
	root.add_child(mi_in)

	if not IDXr.is_empty():
		var mi_rind := MeshInstance3D.new()
		mi_rind.name = "BreachedAgateRind"
		mi_rind.mesh = _finalize_grid_mesh(Vr, UVr, Cr, IDXr, mat_agate)
		root.add_child(mi_rind)

	# 3. Fibonacci-raycast terminated hexagonal Amethyst Druze crystal points (`MultiMeshInstance3D`, ~720 crystals!)
	var cryst_mesh := _build_hex_crystal_mesh(mat_amethyst)
	var xforms: Array[Transform3D] = []
	var cols: Array[Color] = []
	var n_fib := 860
	var golden := PI * (3.0 - sqrt(5.0))
	var center_p := Vector3(0.0, 0.92 * scale_k, 0.0)
	for fi: int in n_fib:
		var y_dir := 1.0 - (float(fi) / float(n_fib - 1)) * 1.48 # upper + side vault
		if y_dir < -0.32:
			continue
		var r_xy := sqrt(maxf(0.0, 1.0 - y_dir * y_dir))
		var th_f := golden * float(fi)
		var dir := Vector3(cos(th_f) * r_xy, y_dir, sin(th_f) * r_xy).normalized()
		# Skip front doorway cone (+Z)
		if dir.z > 0.72 and dir.y < 0.48:
			continue
		var hit := Vector3(
			dir.x * rx * 0.60,
			maxf(0.10, center_p.y + dir.y * ry * 0.56),
			dir.z * rz * 0.60
		)
		var in_nrm := (center_p - hit).normalized()
		var depth_from_door := clampf((1.0 - dir.z) * 0.5, 0.0, 1.0)
		var h_u := KRand.unit(KRand._hash3(seed_i, fi, 1, 19))
		var c_len := lerpf(0.16, 0.46, h_u) * (0.52 + 0.75 * depth_from_door) * scale_k
		var c_rad := c_len * lerpf(0.24, 0.36, KRand.unit(KRand._hash3(seed_i, fi, 2, 19)))
		var up_v := in_nrm
		var ref_v := Vector3.FORWARD if absf(up_v.y) > 0.92 else Vector3.UP
		var rx_v := up_v.cross(ref_v).normalized()
		var rz_v := rx_v.cross(up_v).normalized()
		var spin := KRand.unit(KRand._hash3(seed_i, fi, 3, 19)) * TAU
		var bx := (rx_v * cos(spin) + rz_v * sin(spin)) * c_rad
		var bz := (-rx_v * sin(spin) + rz_v * cos(spin)) * c_rad
		xforms.append(Transform3D(Basis(bx, up_v * c_len, bz), hit - up_v * (0.04 * scale_k)))
		# Grade from pale quartz-lavender near agate doorway rind to saturated royal violet amethyst in vault back!
		var c_door := Color(0.96, 0.82, 1.0, 1.0)
		var c_deep := Color(0.86, 0.24, 0.96, 1.0)
		cols.append(c_door.lerp(c_deep, clampf(depth_from_door * 1.15, 0.0, 1.0)))

	if not xforms.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = cryst_mesh
		mm.instance_count = xforms.size()
		for ci: int in xforms.size():
			mm.set_instance_transform(ci, xforms[ci])
			mm.set_instance_color(ci, cols[ci])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "AmethystDruzeLining"
		mmi.multimesh = mm
		root.add_child(mmi)
	return root


static func _build_hex_crystal_mesh(mat: Material) -> ArrayMesh:
	var sides := 6
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	# Ring 0: base (y=0, r=1), Ring 1: shoulder (y=0.68, r=0.92), Ring 2: terminated apex (y=1.0, r=0.02)
	var y_rings: Array[float] = [0.0, 0.68, 1.0]
	var r_rings: Array[float] = [1.0, 0.92, 0.015]
	for ri: int in 3:
		for si: int in range(sides + 1):
			var u := float(si) / float(sides)
			var ang := u * TAU
			V.append(Vector3(cos(ang) * r_rings[ri], y_rings[ri], sin(ang) * r_rings[ri]))
			UV0.append(Vector2(u * 2.0, y_rings[ri]))
			var tip_bright := 0.85 + 0.22 * y_rings[ri]
			C.append(Color(tip_bright, tip_bright * 0.95, minf(1.1, tip_bright * 1.05), 1.0))
	var stride := sides + 1
	for ri2: int in 2:
		for si2: int in sides:
			var a := ri2 * stride + si2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, c, b, b, c, d])
	return _finalize_grid_mesh(V, UV0, C, IDX, mat)


static func build_silicified_loess_needle(height_m: float, base_r: float, mat: Material, seed_i: int = 5195) -> ArrayMesh:
	## Hydrothermal silicified loess & maar-tuff tent-rock spire (`slabfields/PLAN.md` Station 5 `Warp Head`, Kasha-Katuwe analog).
	var rings := 16
	var segs := 14
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var taper := pow(maxf(0.015, 1.0 - v), 0.78)
		# Horizontal tuff-bedding ledges & wind-fluted ribs
		var ledge := 1.0 + 0.09 * sin(v * 22.0 + float(seed_i % 7))
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var th := u * TAU
			var flute := 1.0 + 0.12 * cos(th * 6.0 + v * 2.5) + 0.08 * fbm2(cos(th) * 1.8, v * 4.2, seed_i, 2)
			var r_here := base_r * taper * ledge * flute
			V.append(Vector3(cos(th) * r_here, v * height_m - 0.8, sin(th) * r_here))
			UV0.append(Vector2(u * 3.0, v * height_m * 0.22))
			var band := 0.82 + 0.18 * sin(v * 18.0)
			C.append(Color(band, band * 0.94, band * 0.84, 1.0))
	var stride := segs + 1
	for ri2: int in rings:
		for si2: int in segs:
			var a := ri2 * stride + si2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, c, b, b, c, d])
	return _finalize_grid_mesh(V, UV0, C, IDX, mat)


static func build_sturzstrom_megablock_cave(scale_m: float, mat_basalt: Material, seed_i: int = 5131) -> Node3D:
	## Walk-in cold block-talus shelter (`slabfields/KNOWN_ISSUES.md`): two massive angular tilted flood-basalt slabs
	## leaning together over a walkable shaded void (`voidlung`, `chasmcup`, and `dusttube` microhabitat!).
	var root := Node3D.new()
	root.name = "SturzstromMegablockCave"
	var specs := [
		# [offset, size_xyz, rot_deg]
		[Vector3(-scale_m * 0.34, scale_m * 0.28, 0.0), Vector3(scale_m * 0.56, scale_m * 0.78, scale_m * 0.95), Vector3(4.0, 8.0, -24.0)],
		[Vector3(scale_m * 0.36, scale_m * 0.34, 0.05 * scale_m), Vector3(scale_m * 0.52, scale_m * 0.86, scale_m * 0.92), Vector3(-3.0, -6.0, 28.0)],
		[Vector3(0.02 * scale_m, scale_m * 0.66, -scale_m * 0.32), Vector3(scale_m * 0.82, scale_m * 0.38, scale_m * 0.54), Vector3(14.0, 3.0, 4.0)],
	]
	for bi: int in specs.size():
		var sp: Array = specs[bi]
		var mi := MeshInstance3D.new()
		mi.name = "Megablock_%d" % bi
		mi.mesh = build_angular_basalt_block(sp[1] as Vector3, mat_basalt, seed_i + bi * 29)
		mi.position = sp[0] as Vector3
		mi.rotation_degrees = sp[2] as Vector3
		mi.create_trimesh_collision()
		root.add_child(mi)
	return root


static func build_angular_basalt_block(extents: Vector3, mat: Material, seed_i: int = 5137) -> ArrayMesh:
	## Faceted columnar/vesicular flood-basalt block with closed clockwise outward grid winding.
	var rings := 10
	var segs := 14
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var phi := v * PI
		var sp := sin(phi)
		var cp := cos(phi)
		# Superellipsoid boxiness so flood-basalt blocks read as crisp fractured slabs, not smooth spheres!
		var sy := signf(-cp) * pow(absf(-cp), 0.58)
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var th := u * TAU
			var ct := cos(th)
			var st := sin(th)
			var sx := signf(ct) * pow(absf(ct), 0.62) * sp
			var sz := signf(st) * pow(absf(st), 0.62) * sp
			var crag := 1.0 + 0.11 * fbm2(ct * 2.2 + v * 3.1, st * 2.2 - v * 2.4, seed_i, 3)
			var p := Vector3(sx * extents.x * 0.5, sy * extents.y * 0.5, sz * extents.z * 0.5) * crag
			V.append(p)
			UV0.append(Vector2(u * extents.x * 0.35, v * extents.y * 0.35))
			var bed := 0.86 + 0.14 * sin(p.y * 1.4 + float(seed_i % 5))
			C.append(Color(bed, bed * 0.97, bed * 0.94, 1.0))
	var stride := segs + 1
	for ri2: int in rings:
		for si2: int in segs:
			var a := ri2 * stride + si2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])
	return _finalize_grid_mesh(V, UV0, C, IDX, mat)


# ==============================================================================
# 5. SIPHON PITS THERMAL INVERSION FOG & CLOUD-SEA DECK
# ==============================================================================

static func _build_inversion_cloud_sea_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform float u_daylight : hint_range(0.0, 1.5) = 1.0;
uniform vec3 u_sun_dir = vec3(0.42, 0.68, 0.60);
uniform float u_amber_mix : hint_range(0.0, 1.0) = 0.35;
uniform float u_opacity : hint_range(0.0, 1.0) = 0.90;
uniform float u_billow_amp = 18.0;
uniform float u_shore_soft_m = 34.0;
uniform float u_near_clear_m = 18.0;
uniform vec2 u_wind_vel = vec2(2.6, 1.1);

varying vec3 v_wp;
varying float v_layer_t;
varying float v_rad_fade;
varying float v_crest;

float inv_h21(vec2 p) {
	vec3 p3 = fract(vec3(mod(p, 2048.0).xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float inv_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(inv_h21(i), inv_h21(i + vec2(1.0, 0.0)), f.x),
		mix(inv_h21(i + vec2(0.0, 1.0)), inv_h21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float inv_puff(vec2 p) {
	// Rounded cumulus dome profile (convex puff tops + crisp dark cloud-street troughs)
	float n = inv_vn(p) * 2.0 - 1.0;
	return 1.0 - abs(n);
}

float inv_fbm(vec2 p) {
	mat2 r37 = mat2(vec2(0.7986, -0.6018), vec2(0.6018, 0.7986));
	float s = 0.0;
	float a = 0.53;
	for (int i = 0; i < 4; i++) {
		s += a * inv_vn(p);
		p = (r37 * p) * 2.05 + vec2(13.7, -7.3);
		a *= 0.50;
	}
	return s;
}

float inv_cumulus_field(vec2 p, float layer_shift) {
	mat2 r37 = mat2(vec2(0.7986, -0.6018), vec2(0.6018, 0.7986));
	vec2 q = p + vec2(layer_shift * 0.55, -layer_shift * 0.35);
	float s = 0.0;
	s += 0.46 * inv_puff(q);
	q = (r37 * q) * 2.08 + vec2(7.3, -4.9);
	s += 0.29 * inv_puff(q);
	q = (r37 * q) * 2.12 + vec2(-5.1, 9.4);
	s += 0.16 * inv_puff(q);
	q = (r37 * q) * 2.15 + vec2(3.7, 6.2);
	s += 0.09 * inv_vn(q);
	return clamp(s, 0.0, 1.0);
}

void vertex() {
	v_layer_t = COLOR.r;
	v_rad_fade = COLOR.a;
	vec3 wp0 = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 drift = u_wind_vel * (TIME * 0.45);
	vec2 q = (wp0.xz + drift) * 0.0022;
	vec2 warp = vec2(inv_fbm(q + vec2(3.1, 7.4)), inv_fbm(q + vec2(-5.8, 2.3))) - vec2(0.5);
	float crest = inv_cumulus_field(q * 1.45 + warp * 0.85, v_layer_t);
	v_crest = crest;
	float undul = (crest - 0.48) * u_billow_amp * (0.35 + 1.05 * v_layer_t);
	VERTEX.y += undul;
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 drift = u_wind_vel * (TIME * 0.45);
	vec2 p = (v_wp.xz + drift) * 0.0025;
	vec2 warp = vec2(inv_fbm(p + vec2(1.9, -4.2)), inv_fbm(p + vec2(6.3, 3.7))) - vec2(0.5);
	float f_macro = inv_cumulus_field(p * 1.05 + warp * 0.80, v_layer_t * 0.5);
	float f_main = inv_cumulus_field(p * 2.25 + warp * 1.15, v_layer_t);
	float f_wisp = inv_fbm((v_wp.xz + drift * 1.55) * 0.0125 + warp * 1.85 + vec2(-2.7, 5.1));
	float cloud_d = clamp(f_macro * 0.42 + f_main * 0.40 + f_wisp * 0.18, 0.0, 1.0);

	// Soft DEPTH_TEXTURE vertical-column shoreline & basin-depth pooling:
	// Reconstructs linear view-space depth `scene_z` from `INV_PROJECTION_MATRIX * vec4(0, 0, raw_d, 1)` (zero Vulkan/GL
	// SCREEN_UV.y sign ambiguity!) and projects along the exact world fragment ray `v_wp - CAMERA_POSITION_WORLD` so the
	// cloud-sea hugs right up against sheer crater cliffs while feathering wispy FBM tendrils up sloped rock gullies!
	float raw_d = texture(depth_tex, SCREEN_UV).x;
	bool is_sky = raw_d <= 0.000001;
	float cloud_col_depth = 180.0;
	float ray_gap = 180.0;
	bool seen_from_above = CAMERA_POSITION_WORLD.y >= v_wp.y;
	float shore_fade = 1.0;
	if (!is_sky) {
		float frag_z = max(1e-4, -VERTEX.z);
		vec4 vp_z = INV_PROJECTION_MATRIX * vec4(0.0, 0.0, raw_d, 1.0);
		float w_safe = abs(vp_z.w) > 1e-6 ? vp_z.w : 1e-6;
		float scene_z = -vp_z.z / w_safe;
		ray_gap = max(0.0, scene_z - frag_z);
		vec3 scene_wp = CAMERA_POSITION_WORLD + (v_wp - CAMERA_POSITION_WORLD) * (scene_z / frag_z);
		cloud_col_depth = seen_from_above ? max(0.0, v_wp.y - scene_wp.y) : ray_gap;
		float soft_span = u_shore_soft_m * mix(0.26, 1.75, f_wisp);
		shore_fade = smoothstep(0.0, max(2.2, soft_span), cloud_col_depth) * smoothstep(0.0, 3.0, ray_gap);
	}
	float deep_pool = seen_from_above ? smoothstep(14.0, 64.0, cloud_col_depth) : 0.0;

	// Bottom 2 strata form a dense moody stratus shadow floor sealing the deep basin; upper 4 strata sculpt bold 3D cumulus domes!
	bool is_base_stratus = seen_from_above && (v_layer_t < 0.28);
	float erode_lo = is_base_stratus ? mix(0.16, -0.12, deep_pool) : mix(0.30, 0.54, v_layer_t);
	float erode_hi = is_base_stratus ? mix(0.52, 0.24, deep_pool) : mix(0.56, 0.80, v_layer_t);
	float puff_a = smoothstep(erode_lo, erode_hi, cloud_d);

	// Analytical cumulus gradient normal for bold shadow-cascade-free 3D sunlit billows across 6 km maar bowls!
	float eps = 11.0;
	vec2 px1 = ((v_wp.xz + vec2(eps, 0.0)) + drift) * 0.0025;
	vec2 pz1 = ((v_wp.xz + vec2(0.0, eps)) + drift) * 0.0025;
	float fx = 0.48 * inv_cumulus_field(px1 * 1.05 + warp * 0.80, v_layer_t * 0.5) + 0.52 * inv_cumulus_field(px1 * 2.25 + warp * 1.15, v_layer_t);
	float fz = 0.48 * inv_cumulus_field(pz1 * 1.05 + warp * 0.80, v_layer_t * 0.5) + 0.52 * inv_cumulus_field(pz1 * 2.25 + warp * 1.15, v_layer_t);
	float fc = 0.48 * f_macro + 0.52 * f_main;
	vec3 billow_n = normalize(vec3((fc - fx) * 14.0, 1.0, (fc - fz) * 14.0));

	vec3 sun_n = normalize(u_sun_dir);
	vec3 view_dir = normalize(v_wp - CAMERA_POSITION_WORLD);
	float ndl = clamp(dot(billow_n, sun_n) * 0.82 + 0.24, 0.0, 1.0);
	float cos_theta = clamp(dot(view_dir, sun_n), -1.0, 1.0);
	float mie_t = clamp(cos_theta * 0.5 + 0.5, 0.001, 1.0);
	float mie_fwd = mie_t * mie_t * mie_t * mie_t * mie_t;

	// Deep cool Alpine slate-blue cloud valleys -> luminous silver-cream sunlit cumulus crests + warm geothermal sulfur-amber core
	vec3 alpine_shadow = vec3(0.18, 0.26, 0.39);
	vec3 alpine_lit = vec3(1.02, 1.01, 0.99);
	vec3 amber_core = vec3(0.52, 0.35, 0.17);
	vec3 amber_lit = vec3(1.02, 0.90, 0.66);

	vec3 c_shadow = mix(alpine_shadow, amber_core, u_amber_mix * (seen_from_above ? 0.45 : 0.88));
	vec3 c_lit = mix(alpine_lit, amber_lit, u_amber_mix * (seen_from_above ? 0.40 : 0.84));
	float strata_sun = smoothstep(0.05, 0.82, v_layer_t);
	float self_ao = smoothstep(0.26, 0.78, cloud_d) * (0.16 + 0.84 * strata_sun);
	float lit_k = clamp(ndl * self_ao + 0.24 * smoothstep(0.35, 0.85, fc) * strata_sun, 0.0, 1.0);
	if (!seen_from_above) {
		// Looking up at the +2,580 m thermal inversion ceiling from the maar floor: luminous transmitted sunlight & dappled cloud ribs
		lit_k = clamp(0.28 + 0.52 * (1.0 - cloud_d * 0.68) + 0.34 * mie_fwd, 0.0, 1.0);
	}
	vec3 cloud_rgb = mix(c_shadow, c_lit, lit_k) + vec3(0.15, 0.13, 0.09) * mie_fwd * strata_sun;

	// Smooth camera pass-through & foreground clarity gate
	float cam_dist = length(v_wp - CAMERA_POSITION_WORLD);
	float vert_gap = abs(CAMERA_POSITION_WORLD.y - v_wp.y);
	float cam_clear = smoothstep(u_near_clear_m * 0.35, u_near_clear_m, cam_dist) * smoothstep(1.2, 12.0, vert_gap + cam_dist * 0.08);

	float layer_weight = seen_from_above ? (is_base_stratus ? mix(0.58, 0.92, deep_pool) : mix(0.62, 0.46, v_layer_t)) : mix(0.42, 0.22, v_layer_t);
	float alpha = clamp(puff_a * u_opacity * layer_weight * shore_fade * cam_clear * v_rad_fade, 0.0, 0.97);

	// STRICT ZERO NIGHT-GLOW COUPLING (`u_daylight` -> 0 at night!)
	ALBEDO = cloud_rgb * u_daylight;
	ALPHA = alpha * clamp(u_daylight * 1.25, 0.0, 1.0);
}
"""
	return sh


static func _build_inversion_fog_volume_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type fog;

uniform float u_lid_y = 2580.0;
uniform float u_floor_y = 2276.0;
uniform float u_density = 0.0026;
uniform float u_daylight = 1.0;
uniform vec3 u_albedo = vec3(0.88, 0.72, 0.46);

float fv_h(vec2 p) {
	return fract(sin(dot(mod(p, 4096.0), vec2(127.1, 311.7))) * 43758.5453);
}
float fv_n(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(fv_h(i), fv_h(i + vec2(1.0, 0.0)), f.x), mix(fv_h(i + vec2(0.0, 1.0)), fv_h(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fog() {
	float lid_fade = 1.0 - smoothstep(u_lid_y - 26.0, u_lid_y + 14.0, WORLD_POSITION.y);
	float floor_pool = 1.0 + 0.65 * (1.0 - smoothstep(u_floor_y, u_floor_y + 65.0, WORLD_POSITION.y));
	float wisp = 0.68 + 0.64 * fv_n(WORLD_POSITION.xz * 0.006 + vec2(TIME * 0.08, -TIME * 0.04));
	DENSITY = u_density * lid_fade * floor_pool * wisp * clamp(u_daylight, 0.0, 1.0);
	ALBEDO = u_albedo;
	EMISSION = vec3(0.0);
}
"""
	return sh


static func build_siphon_inversion_fog_deck(
	center_xz: Vector2,
	lid_y: float,
	floor_y: float,
	thickness_m: float = 42.0,
	extent_m: float = 4400.0,
	amber_mix: float = 0.38,
	opacity_k: float = 0.88,
	billow_amp: float = 18.0,
	add_low_floor_veil: bool = false,
	vol_density: float = 0.0024
) -> Node3D:
	## Builds the physical Siphon Pits Thermal Inversion Fog & Cloud-Sea Deck (`SiphonInversionFogDeck`):
	##   1) 6-strata 3D FBM-billowing `DEPTH_TEXTURE`-feathered `SiphonInversionCloudSea` mesh spanning the maar bowls
	##      (silky wispy gully shorelines from above on `arete` / `gjar-siphon-hinge` / `scarp`, luminous dappled amber-silver
	##      thermal ceiling from below on `pitfloor`, and zero 320 m shadow-cascade line!).
	##   2) Optional ground-hugging geothermal floor mist veil (`pitfloor` warm vent floor).
	##   3) Bounded `SiphonInversionFogVolume` pooling strictly beneath `lid_y` with `EMISSION = vec3(0.0)`.
	var root := Node3D.new()
	root.name = "SiphonInversionFogDeck"
	root.position = Vector3(center_xz.x, 0.0, center_xz.y)

	var cloud_mat := ShaderMaterial.new()
	cloud_mat.shader = _build_inversion_cloud_sea_shader()
	cloud_mat.set_shader_parameter("u_amber_mix", amber_mix)
	cloud_mat.set_shader_parameter("u_opacity", opacity_k)
	cloud_mat.set_shader_parameter("u_billow_amp", billow_amp)
	cloud_mat.set_shader_parameter("u_shore_soft_m", clampf(thickness_m * 0.88, 12.0, 46.0))
	cloud_mat.set_shader_parameter("u_near_clear_m", 34.0 if add_low_floor_veil else 16.0)
	cloud_mat.render_priority = 2

	var n_layers := 6
	var grid_n := 72
	var half_ext := extent_m * 0.5
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()

	var layer_specs: Array = []
	for li: int in n_layers:
		var lt := float(li) / float(maxi(1, n_layers - 1))
		var ly := lerpf(lid_y - thickness_m * 0.72, lid_y + thickness_m * 0.28, lt)
		layer_specs.append([ly, lt, 1.0])
	if add_low_floor_veil:
		# Delicate low drifting geothermal mist ribbon hovering 9-16 m over the warm maar floor vents
		layer_specs.append([floor_y + 10.5, 0.35, 0.34])
		layer_specs.append([floor_y + 18.0, 0.62, 0.26])

	var stride := grid_n + 1
	for spec_v: Variant in layer_specs:
		var spec: Array = spec_v
		var ly := float(spec[0])
		var lt := float(spec[1])
		var wt := float(spec[2])
		var base_v := V.size()
		for gz: int in range(grid_n + 1):
			var vz := float(gz) / float(grid_n)
			var lz := lerpf(-half_ext, half_ext, vz)
			for gx: int in range(grid_n + 1):
				var ux := float(gx) / float(grid_n)
				var lx := lerpf(-half_ext, half_ext, ux)
				var r_norm := Vector2(lx, lz).length() / maxf(half_ext, 1.0)
				var edge_fade := (1.0 - sm01(0.76, 0.99, r_norm)) * wt
				V.append(Vector3(lx, ly, lz))
				N.append(Vector3.UP)
				UV0.append(Vector2(ux, vz))
				C.append(Color(lt, 0.0, 0.0, edge_fade))
		for gz2: int in grid_n:
			for gx2: int in grid_n:
				var a := base_v + gz2 * stride + gx2
				var b := a + 1
				var c := a + stride
				var d := c + 1
				IDX.append_array([a, b, c, b, d, c])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.surface_set_material(0, cloud_mat)

	var cloud_mi := MeshInstance3D.new()
	cloud_mi.name = "SiphonInversionCloudSea"
	cloud_mi.mesh = am
	cloud_mi.material_override = cloud_mat
	cloud_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloud_mi.extra_cull_margin = 120.0
	root.add_child(cloud_mi)

	var fv_mat := ShaderMaterial.new()
	fv_mat.shader = _build_inversion_fog_volume_shader()
	var fv_alb := Color(0.86, 0.89, 0.94).lerp(Color(0.89, 0.71, 0.43), amber_mix)
	fv_mat.set_shader_parameter("u_lid_y", lid_y)
	fv_mat.set_shader_parameter("u_floor_y", floor_y)
	fv_mat.set_shader_parameter("u_density", vol_density)
	fv_mat.set_shader_parameter("u_albedo", Vector3(fv_alb.r, fv_alb.g, fv_alb.b))

	var fv := FogVolume.new()
	fv.name = "SiphonInversionFogVolume"
	fv.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
	var depth_box := maxf(40.0, (lid_y - floor_y) + 32.0)
	fv.size = Vector3(minf(extent_m * 0.75, 2600.0), depth_box, minf(extent_m * 0.75, 2600.0))
	fv.position = Vector3(0.0, floor_y + depth_box * 0.5 - 12.0, 0.0)
	fv.material = fv_mat
	root.add_child(fv)

	root.set_meta("cloud_mat", cloud_mat)
	root.set_meta("fog_vol_mat", fv_mat)
	root.set_meta("lid_y", lid_y)
	return root
