extends RefCounted
## Mycelia's mesh and material builders (godot/mycelia/PLAN.md). The geometry is cloned from the Rift's flora
## (`godot/rift/rf_alien_flora.gd` section 1: the tube, ellipsoid, parasol cap and veil, and its winding rule) with
## the wind channel (UV2) dropped: a species carries one UV set, so a glTF reader never takes it for a lightmap.
## Materials are StandardMaterial3D only, textured from the material library, so a species exported to glTF looks the
## same in any reader (the pack's gate). A glowing part is its own surface with an emissive material: the glow mask.
##
##   var B := MyMesh.buf()      MyMesh.tube(B, pts, rads, cols, 10, 1.0, 0.5)
##   var mesh := MyMesh.build([[B, MyMesh.body("organic.fungus.stalk")], [G, MyMesh.glow("organic.fungus.gill", c, 2.0)]])

const LIB := "core/materials/library"

## The emission scale every glow material takes (a species' energy 1 to 3.5 lands at 0.35 to 1.2: AgX blows out above).
const GLOW_K := 0.35

static var _tex_cache := {}
static var _mat_cache := {}

## Set true to have every parasol() call recorded in parasol_log (the stem-gap test reads it).
static var log_parasols := false
static var parasol_log: Array = []


# ------------------------------------------------------------------------------------------------------------------
# Buffers and the winding rule (Godot's front faces wind clockwise seen from outside)
# ------------------------------------------------------------------------------------------------------------------

static func buf() -> Dictionary:
	return {"v": PackedVector3Array(), "n": PackedVector3Array(), "uv": PackedVector2Array(),
			"c": PackedColorArray(), "idx": PackedInt32Array()}


static func tri(B: Dictionary, i0: int, i1: int, i2: int, n_out: Vector3) -> void:
	var V: PackedVector3Array = B["v"]
	var idx: PackedInt32Array = B["idx"]
	if (V[i2] - V[i0]).cross(V[i1] - V[i0]).dot(n_out) >= 0.0:
		idx.append(i0); idx.append(i1); idx.append(i2)
	else:
		idx.append(i0); idx.append(i2); idx.append(i1)


static func frame(dir: Vector3) -> Array:
	var d := dir.normalized()
	var ref := Vector3.RIGHT if absf(d.x) < 0.82 else Vector3.BACK
	var e1 := (ref - d * d.dot(ref)).normalized()
	var e2 := d.cross(e1).normalized()
	return [e1, e2, d]


static func tris(B: Dictionary) -> int:
	return (B["idx"] as PackedInt32Array).size() / 3


# ------------------------------------------------------------------------------------------------------------------
# Shapes (from rf_alien_flora.gd: tube, ellipsoid, parasol cap, hanging veil; new: shelf, patch)
# ------------------------------------------------------------------------------------------------------------------

## A tube along pts with a radius and a colour at each point; flute_n ribs of flute_amp; a closed tip.
static func tube(B: Dictionary, pts: Array, rads: Array, cols: Array, segs: int, u_rep: float, v_per_m: float,
		flute_n := 0, flute_amp := 0.0, cap_tip := true) -> void:
	var n_rings := pts.size()
	if n_rings < 2:
		return
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV: PackedVector2Array = B["uv"]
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
			var fr := frame(tan_v)
			e1 = fr[0]
			e2 = fr[1]
		else:
			e1 = e1 - tan_v * tan_v.dot(e1)
			e1 = (frame(tan_v)[0] as Vector3) if e1.length_squared() < 1e-6 else e1.normalized()
			e2 = tan_v.cross(e1).normalized()
		var rad := float(rads[r])
		var col: Color = cols[r]
		for s in (segs + 1):
			var u := float(s) / float(segs)
			var a := u * TAU
			var fl := 1.0 + (flute_amp * cos(a * float(flute_n)) if flute_n > 0 else 0.0)
			var dir := (e1 * cos(a) + e2 * sin(a)).normalized()
			V.append(p + dir * (rad * fl))
			N.append(dir)
			UV.append(Vector2(u * u_rep, arc * v_per_m))
			C.append(col)
	var stride := segs + 1
	for r in (n_rings - 1):
		var r0 := base + r * stride
		var r1 := base + (r + 1) * stride
		for s in segs:
			var i00 := r0 + s
			var i10 := r0 + s + 1
			var i01 := r1 + s
			var i11 := r1 + s + 1
			var n_avg := (N[i00] + N[i10] + N[i11] + N[i01]).normalized()
			tri(B, i00, i10, i11, n_avg)
			tri(B, i00, i11, i01, n_avg)
	if cap_tip and float(rads[n_rings - 1]) > 0.006:
		var tip_p: Vector3 = pts[n_rings - 1]
		var tip_dir := (tip_p - (pts[n_rings - 2] as Vector3)).normalized()
		var c_idx := V.size()
		V.append(tip_p + tip_dir * (float(rads[n_rings - 1]) * 0.35))
		N.append(tip_dir)
		UV.append(Vector2(0.5 * u_rep, arc * v_per_m))
		C.append(cols[n_rings - 1])
		var rl := base + (n_rings - 1) * stride
		for s in segs:
			tri(B, c_idx, rl + s, rl + s + 1, tip_dir)


static func ellipsoid(B: Dictionary, ctr: Vector3, rad: Vector3, col_top: Color, col_bot: Color,
		nu := 12, nv := 8, scallop_n := 0, scallop_amp := 0.0, uv_rep := 1.0) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	for j in range(nv + 1):
		var v := float(j) / float(nv)
		var phi := v * PI
		var sp := sin(phi)
		var cp := cos(phi)
		for i in range(nu + 1):
			var u := float(i) / float(nu)
			var th := u * TAU
			var sc := 1.0 + (scallop_amp * cos(th * float(scallop_n)) * sp if scallop_n > 0 else 0.0)
			var dir := Vector3(sin(th) * sp, cp, cos(th) * sp)
			V.append(ctr + Vector3(dir.x * rad.x * sc, dir.y * rad.y, dir.z * rad.z * sc))
			N.append(Vector3(dir.x / maxf(0.01, rad.x), dir.y / maxf(0.01, rad.y), dir.z / maxf(0.01, rad.z)).normalized())
			UV.append(Vector2(u * 2.0 * uv_rep, v * 1.5 * uv_rep))
			C.append(col_bot.lerp(col_top, clampf(0.5 + 0.5 * cp, 0.0, 1.0)))
	var st := nu + 1
	for j in nv:
		for i in nu:
			var a := base + j * st + i
			var b := a + 1
			var c := a + st
			var d := c + 1
			var n_avg := (N[a] + N[b] + N[d] + N[c]).normalized()
			if n_avg.length_squared() < 1e-5:
				n_avg = Vector3.UP
			tri(B, a, b, d, n_avg)
			tri(B, a, d, c, n_avg)


## How far above a parasol's centre point its gill surface stands at the middle (parasol() draws it at 0.68 dome_h - 0.04).
static func gill_rise(dome_h: float) -> float:
	return dome_h * 0.68 - 0.04


## Carries a stalk on up into the cap that parasol() draws at ctr: a short tube from just below ctr to 0.82 of the
## dome's height, so the stalk meets the cap instead of stopping at the hole in the gills.
static func stem_into_cap(B: Dictionary, ctr: Vector3, tilt_up: Vector3, rad: float, dome_h: float, col: Color) -> void:
	var up := tilt_up.normalized()
	var top := dome_h * 0.82
	tube(B, [ctr - up * 0.06, ctr + up * top * 0.5, ctr + up * top], [rad, rad * 0.97, rad * 0.9], [col, col, col], 12, 1.0, 0.5,
			0, 0.0, false)

## A domed cap (top surface into B_top, radially mapped for the library's radial cap swatches) with its gill dome
## underneath (into B_gill: the glow surface of a glowing species).
static func parasol(B_top: Dictionary, B_gill: Dictionary, ctr: Vector3, tilt_up: Vector3, rad_xz: float,
		dome_h: float, droop_rim: float, col_apex: Color, col_rim: Color, gill_inner: Color, gill_outer: Color,
		nu := 24, nr := 6, scallop_n := 12, scallop_amp := 0.08) -> void:
	# at least four vertices a wave of the rim's scallop, or the wave aliases into notches
	nu = maxi(nu, scallop_n * 4)
	if log_parasols:
		parasol_log.append({"ctr": ctr, "up": tilt_up.normalized(), "rad": rad_xz, "dome_h": dome_h})
	var fr := frame(tilt_up)
	var ex: Vector3 = fr[0]
	var ez: Vector3 = fr[1]
	var ey: Vector3 = fr[2]
	var V: PackedVector3Array = B_top["v"]
	var N: PackedVector3Array = B_top["n"]
	var UV: PackedVector2Array = B_top["uv"]
	var C: PackedColorArray = B_top["c"]
	var base := V.size()
	for j in range(nr + 1):
		var t := float(j) / float(nr)
		var r_cur := rad_xz * sin(t * PI * 0.5)
		var y_cur := dome_h * cos(t * PI * 0.5) - droop_rim * pow(t, 2.2)
		for i in range(nu + 1):
			var a := float(i) / float(nu) * TAU
			var sc := 1.0 + scallop_amp * sin(a * float(scallop_n)) * smoothstep(0.35, 1.0, t)
			var y_w := -scallop_amp * 0.25 * rad_xz * cos(a * float(scallop_n)) * smoothstep(0.55, 1.0, t)
			var radial := ex * cos(a) + ez * sin(a)
			V.append(ctr + radial * (r_cur * sc) + ey * (y_cur + y_w))
			N.append((ey * (1.0 - 0.45 * t) + radial * (0.65 * t)).normalized())
			UV.append(Vector2(0.5 + 0.48 * cos(a) * t, 0.5 + 0.48 * sin(a) * t))
			C.append(col_apex.lerp(col_rim, pow(t, 0.85)))
	var stride := nu + 1
	for j in nr:
		for i in nu:
			var i00 := base + j * stride + i
			var i10 := i00 + 1
			var i01 := i00 + stride
			var i11 := i01 + 1
			var n_avg := (N[i00] + N[i10] + N[i11] + N[i01]).normalized()
			tri(B_top, i00, i10, i11, n_avg)
			tri(B_top, i00, i11, i01, n_avg)
	var Vg: PackedVector3Array = B_gill["v"]
	var Ng: PackedVector3Array = B_gill["n"]
	var UVg: PackedVector2Array = B_gill["uv"]
	var Cg: PackedColorArray = B_gill["c"]
	var gbase := Vg.size()
	# the gills' ribs are in the vertex colour only (a ripple in the geometry aliased into spikes at nu <= 2 x ribs)
	var ribs := maxi(6, nu / 2)
	for j in range(nr + 1):
		var t := float(j) / float(nr)
		var r_cur := rad_xz * (0.10 + 0.87 * sin(t * PI * 0.5))
		var y_cur := dome_h * 0.68 * cos(t * PI * 0.5) - droop_rim * pow(t, 2.2) - 0.04
		for i in range(nu + 1):
			var a := float(i) / float(nu) * TAU
			var rib := 0.5 + 0.5 * cos(a * float(ribs))
			var sc := 1.0 + scallop_amp * 0.85 * sin(a * float(scallop_n)) * smoothstep(0.35, 1.0, t)
			var radial := ex * cos(a) + ez * sin(a)
			Vg.append(ctr + radial * (r_cur * sc) + ey * y_cur)
			# the underside of a dome falling outward faces down and in
			Ng.append((-ey * 0.85 - radial * (0.32 * t)).normalized())
			UVg.append(Vector2(0.5 + 0.48 * cos(a) * t, 0.5 + 0.48 * sin(a) * t))
			Cg.append(gill_inner.lerp(gill_outer, pow(t, 0.9)) * lerpf(0.8, 1.12, rib))
	for j in nr:
		for i in nu:
			var i00 := gbase + j * stride + i
			var i10 := i00 + 1
			var i01 := i00 + stride
			var i11 := i01 + 1
			var n_avg := (Ng[i00] + Ng[i10] + Ng[i11] + Ng[i01]).normalized()
			tri(B_gill, i00, i10, i11, n_avg)
			tri(B_gill, i00, i11, i01, n_avg)


## A surface of revolution about `up` through `base`: prof is a list of Vector2(radius, height) in order (centre to
## rim, or foot to top), cols a colour each. Normals come from the profile: (dy, -dr), so a profile running outward and
## upward faces down and out; `flip` turns them (the top of a bowl, the inside of a funnel). planar maps the radial
## swatches from above (u, v = 0.5 + 0.48 r/rmax (cos, sin)); else u round, v along the profile. wav_n lobes of wav_a
## wave the rim (growing with the radius); rib_n ridges of rib_a raise and lower the surface along its normal.
static func lathe(B: Dictionary, prof: Array, cols: Array, segs: int, base := Vector3.ZERO, up := Vector3.UP,
		flip := false, planar := false, u_rep := 1.0, v_per_m := 0.5, wav_n := 0, wav_a := 0.0, rib_n := 0,
		rib_a := 0.0) -> void:
	var n_r := prof.size()
	if n_r < 2:
		return
	segs = maxi(segs, maxi(wav_n, rib_n) * 4)
	var fr := frame(up)
	var ex: Vector3 = fr[0]
	var ez: Vector3 = fr[1]
	var ey: Vector3 = fr[2]
	var rmax := 0.0
	for q: Vector2 in prof:
		rmax = maxf(rmax, q.x)
	rmax = maxf(rmax, 1e-3)
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var start := V.size()
	var arc := 0.0
	for i in n_r:
		var p: Vector2 = prof[i]
		if i > 0:
			arc += p.distance_to(prof[i - 1] as Vector2)
		var d: Vector2 = (prof[mini(i + 1, n_r - 1)] as Vector2) - (prof[maxi(i - 1, 0)] as Vector2)
		var n2 := Vector2(d.y, -d.x).normalized()
		if flip:
			n2 = -n2
		var rk := p.x / rmax
		for s in (segs + 1):
			var a := float(s) / float(segs) * TAU
			var radial := ex * cos(a) + ez * sin(a)
			var r := p.x * (1.0 + wav_a * sin(a * float(wav_n)) * rk)
			var nrm := (radial * n2.x + ey * n2.y).normalized()
			# ridges fade toward the axis: a fixed bump on the tiny flat triangles there would turn them over
			var rib := rib_a * rmax * rk * cos(a * float(rib_n)) if rib_n > 0 else 0.0
			V.append(base + radial * r + ey * p.y + nrm * rib)
			N.append(nrm)
			UV.append(Vector2(0.5 + 0.48 * rk * cos(a), 0.5 + 0.48 * rk * sin(a)) if planar
					else Vector2(float(s) / float(segs) * u_rep, arc * v_per_m))
			C.append(cols[i])
	var st := segs + 1
	for i in (n_r - 1):
		for s in segs:
			var i00 := start + i * st + s
			var i10 := i00 + 1
			var i01 := i00 + st
			var i11 := i01 + 1
			var n_avg := N[i00] + N[i10] + N[i11] + N[i01]
			if n_avg.length_squared() < 1e-8:
				continue
			tri(B, i00, i10, i11, n_avg.normalized())
			tri(B, i00, i11, i01, n_avg.normalized())


## Crossed hanging curtain: threads from a rim or a cap's edge.
static func veil(B: Dictionary, top_pt: Vector3, drop_len: float, width: float, yaw: float, col_top: Color,
		col_bot: Color, crossed := true) -> void:
	for k in (2 if crossed else 1):
		var a := yaw + float(k) * (PI * 0.5)
		var side := Vector3(cos(a), 0.0, sin(a)) * (width * 0.5)
		var nrm := Vector3(-sin(a), 0.15, cos(a)).normalized()
		var V: PackedVector3Array = B["v"]
		var N: PackedVector3Array = B["n"]
		var UV: PackedVector2Array = B["uv"]
		var C: PackedColorArray = B["c"]
		var base := V.size()
		for j in 4:
			var t := float(j) / 3.0
			var sway_x := sin(yaw * 2.3 + t * 2.1) * 0.06 * drop_len * t * t
			var p := top_pt + Vector3(sway_x, -drop_len * t, 0.0)
			var w_t := lerpf(1.0, 0.55, t)
			V.append(p - side * w_t)
			V.append(p + side * w_t)
			N.append(nrm)
			N.append(nrm)
			UV.append(Vector2(0.0, t * drop_len * 0.5))
			UV.append(Vector2(width * 0.5, t * drop_len * 0.5))
			var cc := col_top.lerp(col_bot, t)
			C.append(cc)
			C.append(cc)
		for s in 3:
			var i0 := base + s * 2
			# one face: a thread's material is two-sided (glTF doubleSided), which lights the back with the normal
			# turned, so no back triangles are stored
			tri(B, i0, i0 + 1, i0 + 3, nrm)
			tri(B, i0, i0 + 3, i0 + 2, nrm)


## A blade: a tapered strip from base along dir, bending by bend (m at the tip, grows with t squared), `side` the
## direction its width lies along. Every face is wound to `nrm` (tilted up so the sward is lit from the sky); the
## material is two-sided, so no back faces are stored.
static func blade(B: Dictionary, base: Vector3, dir: Vector3, length: float, width: float, side: Vector3,
		bend: Vector3, c0: Color, c1: Color, segs := 3) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var sd := side.normalized()
	var nrm := sd.cross(dir.normalized())
	if nrm.y < 0.0:
		nrm = -nrm
	# tilted well up: a sward reads lit from the sky, as grass cards are shaded
	nrm = (nrm + Vector3.UP * 0.8).normalized()
	var b0 := V.size()
	for j in (segs + 1):
		var t := float(j) / float(segs)
		var p := base + dir.normalized() * length * t + bend * t * t
		var w := width * maxf(0.08, pow(1.0 - t, 0.7)) * 0.5
		V.append(p - sd * w)
		V.append(p + sd * w)
		N.append(nrm)
		N.append(nrm)
		UV.append(Vector2(0.0, t * length))
		UV.append(Vector2(width, t * length))
		var c := c0.lerp(c1, t)
		C.append(c)
		C.append(c)
	for s in segs:
		var i0 := b0 + s * 2
		tri(B, i0, i0 + 1, i0 + 3, nrm)
		tri(B, i0, i0 + 3, i0 + 2, nrm)


## A bracket (shelf) fungus: a half-disc lip standing out of a wall along out_dir, a ridged top into B_top and its
## pore face underneath into B_under (the glow surface of a glowing shelf).
static func shelf(B_top: Dictionary, B_under: Dictionary, ctr: Vector3, out_dir: Vector3, rad: float, thick: float,
		col_top: Color, col_rim: Color, col_under: Color, nu := 12, nr := 5) -> void:
	var fwd := Vector3(out_dir.x, 0.0, out_dir.z).normalized()
	var side := Vector3.UP.cross(fwd).normalized()
	for face in 2:
		var B: Dictionary = B_top if face == 0 else B_under
		var V: PackedVector3Array = B["v"]
		var N: PackedVector3Array = B["n"]
		var UV: PackedVector2Array = B["uv"]
		var C: PackedColorArray = B["c"]
		var base := V.size()
		for j in range(nr + 1):
			var t := float(j) / float(nr)
			for i in range(nu + 1):
				var a := (float(i) / float(nu) - 0.5) * PI * 0.96
				var radial := fwd * cos(a) + side * sin(a)
				var wav := 1.0 + 0.06 * sin(a * 9.0 + t * 3.0) * t
				var p := ctr + radial * (rad * t * wav)
				var y := thick * (1.0 - t * t) * (0.55 if face == 0 else -0.35) - 0.12 * rad * t * t
				p.y += y
				V.append(p)
				var nrm := (Vector3.UP * (1.0 - 0.5 * t) + radial * (0.6 * t)).normalized()
				N.append(nrm if face == 0 else Vector3(nrm.x * 0.4, -1.0, nrm.z * 0.4).normalized())
				UV.append(Vector2(0.5 + 0.48 * cos(a + PI * 0.5) * t, 0.5 + 0.48 * sin(a + PI * 0.5) * t))
				C.append((col_top.lerp(col_rim, pow(t, 1.6))) if face == 0 else col_under)
		var stride := nu + 1
		for j in nr:
			for i in nu:
				var i00 := base + j * stride + i
				var i10 := i00 + 1
				var i01 := i00 + stride
				var i11 := i01 + 1
				var n_avg := (N[i00] + N[i10] + N[i11] + N[i01]).normalized()
				tri(B, i00, i10, i11, n_avg)
				tri(B, i00, i11, i01, n_avg)


## A low mat or cushion on the ground: a flattened dome of radius rad and height h, its rim tucked 3 cm under.
static func patch(B: Dictionary, ctr: Vector3, rad: float, h: float, col_mid: Color, col_rim: Color, lobes := 5,
		lobe_amp := 0.18, nu := 20, nr := 4, uv_per_m := 0.5) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	for j in range(nr + 1):
		var t := float(j) / float(nr)
		for i in range(nu + 1):
			var a := float(i) / float(nu) * TAU
			var r := rad * t * (1.0 + lobe_amp * sin(a * float(lobes) + 1.3) * t)
			var p := ctr + Vector3(cos(a) * r, h * (1.0 - t * t) - 0.03 * t, sin(a) * r)
			V.append(p)
			N.append(Vector3(cos(a) * t * 0.6, 1.0, sin(a) * t * 0.6).normalized())
			UV.append(Vector2(p.x - ctr.x, p.z - ctr.z) * uv_per_m)
			C.append(col_mid.lerp(col_rim, t))
	var stride := nu + 1
	for j in nr:
		for i in nu:
			var i00 := base + j * stride + i
			var i10 := i00 + 1
			var i01 := i00 + stride
			var i11 := i01 + 1
			tri(B, i00, i10, i11, Vector3.UP)
			tri(B, i00, i11, i01, Vector3.UP)


# ------------------------------------------------------------------------------------------------------------------
# Meshes and materials
# ------------------------------------------------------------------------------------------------------------------

## One ArrayMesh, a surface for each [buffer, material] pair that holds triangles, with tangents for the normal maps.
static func build(parts: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for p_v: Variant in parts:
		var p: Array = p_v
		var B: Dictionary = p[0]
		if (B["idx"] as PackedInt32Array).is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = B["v"]
		arr[Mesh.ARRAY_NORMAL] = B["n"]
		arr[Mesh.ARRAY_TEX_UV] = B["uv"]
		arr[Mesh.ARRAY_COLOR] = B["c"]
		arr[Mesh.ARRAY_INDEX] = B["idx"]
		var st := SurfaceTool.new()
		st.create_from_arrays(arr, Mesh.PRIMITIVE_TRIANGLES)
		st.generate_tangents()
		st.set_material(p[1] as Material)
		st.commit(mesh)
		mesh.surface_set_name(mesh.get_surface_count() - 1, String((p[1] as Material).resource_name))
	return mesh


## sRGB hex to the linear colour vertex colours are read in (AgX tone mapping, godot/CLAUDE.md 4).
static func lin(hex: String, a := 1.0) -> Color:
	var c := Color(hex).srgb_to_linear()
	c.a = a
	return c


static func lib_dir() -> String:
	return ProjectSettings.globalize_path("res://").path_join("..").path_join(LIB).simplify_path()


## A library set's image (albedo, normal or roughness), or null when the file is a Git LFS pointer or missing.
static func tex(set_name: String, slot: String) -> Texture2D:
	var key := set_name + "/" + slot
	if _tex_cache.has(key):
		return _tex_cache[key]
	var file: String = {"albedo": "albedo.jpg", "normal": "normal.jpg", "roughness": "roughness.png"}[slot]
	var path := lib_dir().path_join(set_name).path_join(file)
	var t: Texture2D = null
	if FileAccess.file_exists(path) and FileAccess.get_file_as_bytes(path).size() >= 256:
		var img := Image.load_from_file(path)
		if img != null and not img.is_empty():
			if slot == "normal":
				img.generate_mipmaps(true)
			else:
				img.generate_mipmaps()
			t = ImageTexture.create_from_image(img)
	_tex_cache[key] = t
	return t


## A body material: the set's albedo times the vertex colour, its normal map, matte (roughness 0.78 at least).
static func body(set_name: String, rough := 0.86, uv := Vector2.ONE, two_sided := false) -> StandardMaterial3D:
	var key := "body|%s|%.2f|%s|%s" % [set_name, rough, uv, two_sided]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.resource_name = set_name.replace(".", "_")
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex(set_name, "albedo")
	var n := tex(set_name, "normal")
	if n != null:
		m.normal_enabled = true
		m.normal_texture = n
		m.normal_scale = 0.9
	m.roughness = maxf(0.78, rough)
	m.metallic = 0.0
	m.metallic_specular = 0.12
	m.uv1_scale = Vector3(uv.x, uv.y, 1.0)
	if two_sided:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat_cache[key] = m
	return m


## A glow material (the glow mask): the body's look, plus an emission of colour `emit` modulated by the set's albedo,
## so the light follows the gills, pores or veins of the image. `energy` is the multiplier at full night.
static func glow(set_name: String, emit: Color, energy: float, uv := Vector2.ONE, two_sided := false) -> StandardMaterial3D:
	var key := "glow|%s|%s|%.2f|%s|%s" % [set_name, emit, energy, uv, two_sided]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := body(set_name, 0.84, uv, two_sided).duplicate() as StandardMaterial3D
	m.resource_name = set_name.replace(".", "_") + "_glow"
	m.emission_enabled = true
	m.emission = emit
	m.emission_energy_multiplier = energy * GLOW_K
	m.emission_texture = tex(set_name, "albedo")
	m.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
	_mat_cache[key] = m
	return m


static func is_glow(m: Material) -> bool:
	return m is StandardMaterial3D and (m as StandardMaterial3D).emission_enabled
