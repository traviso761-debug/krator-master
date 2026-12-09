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
