extends RefCounted
## Sculpted & Chamfer-Bevelled 3D Tepui Landforms, Hexagonal Quartz Druzes & Cultural Setpieces
## (`godot/korona/kr_landforms_and_props.gd`).
##
## Replaces low-poly primitive cones/spheres/cylinders with high-resolution (`36-44` azimuthal x `28-34` ring)
## chamfer-bevelled 3D geological and zero-metal cultural meshes:
##   1. `build_tepui_pedestal_tor`      — Roraima-grade stepped & bevelled orthoquartzite pedestal hoodoo w/ lichen cap & basal talus
##   2. `build_jointed_block_outcrop`   — Stacked chamfer-bevelled orthorhombic sandstone strata outcrop
##   3. `build_quartz_druze_pocket`     — Fractured orthoquartzite vug collar + 15 bevel-edged hexagonal rhombohedral-terminated quartz crystals
##   4. `build_obsidian_coulee_rib`     — Stepped conchoidal-bevelled flow-banded obsidian & frothy perlite dome outcrop
##   5. `build_sculpted_seep_icefall`   — Continuous fluted organ-pipe blue-ice seep curtain w/ bevelled cornice shelves
##   6. `build_ham_carved_monolith`     — Chiseled chamfer-bevelled trapezoidal orthoquartzite monolith w/ recessed 6-tone *Ham* relief
##   7. `build_safe_slab_cairn`         — 5-tier stacked bevelled orthoquartzite slab cairn w/ tonal notch stone
##   8. `build_cantilever_gorge_winch`  — Lashed A-frame hardwood trestle, braced cantilever jib, sheave pulley, coiled silk drum & ratchet wheel
##   9. `build_trade_cargo`             — Flanged wooden spool w/ multi-layer golden silk hawser coils OR lashed batten-cornered reagent bale

const KRand := preload("res://tests/rand/krand.gd")
const KrFlora := preload("res://korona/kr_flora.gd")
const KrGround := preload("res://korona/kr_ground_pass.gd")


# ==============================================================================
# 1. CHAMFER-BEVELLED RORAIMA ORTHOQUARTZITE PEDESTAL TOR / HOODOO (`40 x 34`)
# ==============================================================================

static func build_tepui_pedestal_tor(
	r_cap: float,
	h_tot: float,
	mat_rock: Material,
	mat_cap_moss: Material,
	seed_i: int,
	is_desert_arkose: bool = false
) -> Node3D:
	# Multi-stratum differential-erosion sandstone profile with explicit 45-deg top & bottom chamfer bevels
	# on every horizontal bedding ledge, superelliptical blocky planform (`p = 3.4` -> never circular!),
	# conjugate vertical fracture flutes, closed bevelled caprock top, and 4 basal talus blocks.
	var prof := [
		[-0.14, 1.08], # deep subterranean anchor plinth
		[0.00, 1.04],
		[0.08, 0.90],
		[0.10, 0.85],  # bevel lip 1
		[0.20, 0.64],
		[0.22, 0.68],  # protruding hard sandstone rib 1 (bottom chamfer)
		[0.27, 0.70],
		[0.29, 0.58],  # undercut shale/soft-sandstone waist (top chamfer)
		[0.41, 0.46],
		[0.43, 0.52],  # hard sandstone rib 2 (bottom chamfer)
		[0.48, 0.54],
		[0.50, 0.47],  # upper waist
		[0.59, 0.52],
		[0.61, 0.72],  # lower overhang corbel (chamfered step!)
		[0.67, 0.75],
		[0.69, 0.96],  # main caprock overhang soffit chamfer!
		[0.72, 1.01],  # crisp vertical caprock face
		[0.83, 1.02],
		[0.855, 0.96], # upper caprock 45-deg chamfer bevel!
		[0.89, 0.84],  # stepped upper crown slab
		[0.94, 0.83],
		[0.965, 0.74], # crown top chamfer bevel!
		[0.988, 0.42],
		[1.00, 0.02],  # closed weather-etched summit pan
	]

	var sides := 40
	var p_exp := 3.35
	var p_inv := 2.0 / p_exp
	var asym_x := (KRand.unit(KRand._hash3(seed_i, 3, 11, 5)) - 0.5) * 0.24
	var asym_z := (KRand.unit(KRand._hash3(seed_i, 7, 17, 9)) - 0.5) * 0.24
	var aspect_z := 0.78 + KRand.unit(KRand._hash3(seed_i, 13, 23, 3)) * 0.36

	var rings: Array = []
	for ri: int in range(prof.size()):
		var hf := float((prof[ri] as Array)[0])
		var rf := float((prof[ri] as Array)[1])
		var overhang_shift := smoothstep(0.55, 0.82, hf)
		var cx := asym_x * r_cap * overhang_shift
		var cz := asym_z * r_cap * overhang_shift
		var row: Array[Vector3] = []
		for si: int in range(sides + 1):
			var s_mod := si % sides
			var th := float(s_mod) / float(sides) * TAU
			var ct := cos(th)
			var st_a := sin(th)
			# Blocky orthorhombic superellipse planform + conjugate fracture grooves
			var sx := signf(ct) * pow(maxf(absf(ct), 1e-4), p_inv)
			var sz := signf(st_a) * pow(maxf(absf(st_a), 1e-4), p_inv)
			var flute := 1.0 - 0.08 * pow(maxf(0.0, cos(th * 4.0 + float(seed_i) * 0.9)), 4.0) \
				+ 0.06 * sin(th * 3.0 - hf * 4.2 + float(seed_i))
			var jit := 1.0 + (KRand.unit(KRand._hash3(seed_i, ri * 43 + s_mod, 19, 7)) - 0.5) * 0.075
			var px := cx + sx * r_cap * rf * flute * jit
			var pz := cz + sz * r_cap * aspect_z * rf * flute * jit
			var py := hf * h_tot + (0.04 * sin(th * 5.0) * r_cap if hf > 0.7 else 0.0)
			row.append(Vector3(px, py, pz))
		rings.append(row)

	var grp := Node3D.new()
	grp.name = "KoronaBevelledPedestalTor"
	var tor_mi := MeshInstance3D.new()
	tor_mi.mesh = _commit_profile_rings_with_cap(rings, prof, sides, mat_rock, null if is_desert_arkose else mat_cap_moss, 0.955)
	grp.add_child(tor_mi)

	# 4 Chamfer-bevelled basal talus apron slabs wedged around the plinth so the tor anchors organically into the ground
	for bi: int in range(4):
		var ba := float(bi) * (TAU * 0.25) + KRand.unit(KRand._hash3(seed_i, bi, 29, 11)) * 0.9
		var bd := r_cap * (0.72 + KRand.unit(KRand._hash3(seed_i, bi, 31, 13)) * 0.34)
		var bw := r_cap * (0.34 + KRand.unit(KRand._hash3(seed_i, bi, 37, 17)) * 0.20)
		var bh := h_tot * (0.10 + KRand.unit(KRand._hash3(seed_i, bi, 41, 19)) * 0.07)
		var bmi := MeshInstance3D.new()
		bmi.mesh = KrGround._build_bevelled_clast_mesh(Vector3(bw, bh, bw * 0.76), 0.22, 0.11, mat_rock, seed_i * 17 + bi)
		bmi.position = Vector3(cos(ba) * bd, -bh * 0.45, sin(ba) * bd * aspect_z)
		bmi.rotation = Vector3(
			(KRand.unit(KRand._hash3(seed_i, bi, 43, 3)) - 0.5) * 0.22,
			ba + 0.5,
			(KRand.unit(KRand._hash3(seed_i, bi, 47, 5)) - 0.5) * 0.22
		)
		grp.add_child(bmi)
	return grp


static func build_jointed_block_outcrop(
	scale_w: float,
	scale_h: float,
	mat_rock: Material,
	mat_moss: Material,
	seed_i: int
) -> Node3D:
	# Multi-tier stepped & chamfer-bevelled orthoquartzite block outcrop (3 interlocking cleaved sandstone slabs + moss shelf)
	var grp := Node3D.new()
	grp.name = "KoronaJointedQuartziteOutcrop"
	var specs := [
		[Vector3(scale_w, scale_h * 0.48, scale_w * 0.78), Vector3(0.0, -0.35, 0.0), 0.0],
		[Vector3(scale_w * 0.74, scale_h * 0.44, scale_w * 0.62), Vector3(scale_w * 0.14, scale_h * 0.38, -scale_w * 0.08), 0.14],
		[Vector3(scale_w * 0.52, scale_h * 0.32, scale_w * 0.46), Vector3(-scale_w * 0.28, scale_h * 0.18, scale_w * 0.24), -0.22],
	]
	for i: int in range(specs.size()):
		var he: Vector3 = specs[i][0]
		var pos: Vector3 = specs[i][1]
		var yaw: float = float(specs[i][2])
		var mi := MeshInstance3D.new()
		mi.mesh = KrGround._build_bevelled_clast_mesh(he, 0.18, 0.08, mat_rock, seed_i * 23 + i)
		mi.position = pos
		mi.rotation.y = yaw
		grp.add_child(mi)
	if mat_moss != null:
		var m_cap := MeshInstance3D.new()
		m_cap.mesh = KrGround._build_hummock_cushion_mesh(scale_w * 0.46, 0.18, mat_moss, seed_i + 91)
		m_cap.position = Vector3(scale_w * 0.14, scale_h * 1.18, -scale_w * 0.08)
		grp.add_child(m_cap)
	return grp


# ==============================================================================
# 2. BEVEL-EDGED HEXAGONAL RHOMBOHEDRAL-TERMINATED QUARTZ DRUZE POCKET
# ==============================================================================

static func build_quartz_druze_pocket(
	scale_k: float,
	mat_crystal: Material,
	mat_host_rock: Material,
	rng: RefCounted
) -> Node3D:
	var grp := Node3D.new()
	grp.name = "KoronaHexQuartzDruze"

	# 1. Fractured bevelled dark-orthoquartzite host vug collar
	for vi: int in range(5):
		var va := float(vi) / 5.0 * TAU + 0.2
		var vmi := MeshInstance3D.new()
		vmi.mesh = KrGround._build_bevelled_clast_mesh(
			Vector3(0.58, 0.26, 0.44) * scale_k, 0.20, 0.12, mat_host_rock, 701 + vi
		)
		vmi.position = Vector3(cos(va) * 0.68 * scale_k, -0.18 * scale_k, sin(va) * 0.68 * scale_k)
		vmi.rotation = Vector3(-0.14, va, 0.10)
		grp.add_child(vmi)

	# 2. 15 Bevel-edged hexagonal prismatic crystals with 6-facet rhombohedral pyramid terminations!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_cryst := 15
	for ci: int in range(n_cryst):
		var ring_u := float(ci) / float(n_cryst)
		var az := ring_u * TAU * 2.39996 # golden-angle phyllotaxis druze cluster
		var rad_off := (0.12 + sqrt(ring_u) * 0.66) * scale_k
		var tilt := lerpf(0.08, 0.62, sqrt(ring_u)) + (float(rng.call("next")) - 0.5) * 0.14
		var c_len := lerpf(2.05, 0.82, ring_u * 0.78) * (0.85 + float(rng.call("next")) * 0.32) * scale_k
		var c_rad := c_len * (0.14 + float(rng.call("next")) * 0.05)

		var tilt_axis := Vector3(-sin(az), 0.0, cos(az)).normalized()
		var bas := Basis(Vector3.UP, az * 0.7)
		bas = Basis(tilt_axis, tilt) * bas
		var origin := Vector3(cos(az) * rad_off, -0.12 * scale_k, sin(az) * rad_off)
		_append_bevelled_hex_quartz_crystal(st, Transform3D(bas, origin), c_rad, c_len)

	st.generate_tangents()
	var c_mi := MeshInstance3D.new()
	c_mi.mesh = st.commit()
	c_mi.material_override = mat_crystal
	grp.add_child(c_mi)
	return grp


static func _append_bevelled_hex_quartz_crystal(st: SurfaceTool, xf: Transform3D, rad: float, total_h: float) -> void:
	# 12-vertex chamfered hexagon perimeter: 6 wide flat prism faces + 6 narrow 45-deg bevelled edges!
	var bev := 0.085 # chamfer half-angle in radians (~10% edge bevel)
	var pts_2d: Array[Vector2] = []
	for h_i: int in range(6):
		var a_mid := float(h_i) * (TAU / 6.0)
		var a0 := a_mid - (PI / 6.0 - bev)
		var a1 := a_mid + (PI / 6.0 - bev)
		pts_2d.append(Vector2(cos(a0), sin(a0)))
		pts_2d.append(Vector2(cos(a1), sin(a1)))

	var n_perim := 12
	var h_prism := total_h * 0.72
	var h_shoulder := total_h * 0.75
	var h_apex_bev := total_h * 0.975

	# Build 4 rings: base (0), prism top (h_prism), termination shoulder bevel (h_shoulder, alternating r/z quartz face heights!), apex bevel, tip
	var rings: Array = []
	for ri: int in range(4):
		var ring: Array[Vector3] = []
		for pi: int in range(n_perim + 1):
			var p_mod := pi % n_perim
			var face_idx := int(p_mod / 2)
			# Authentic alpha-quartz major `r` vs minor `z` rhombohedron asymmetry
			var rz_mod := 0.035 * total_h * (1.0 if face_idx % 2 == 0 else -1.0)
			var r_sc := 1.0
			var yy := 0.0
			if ri == 0:
				r_sc = 1.04; yy = 0.0
			elif ri == 1:
				r_sc = 1.00; yy = h_prism + rz_mod
			elif ri == 2:
				r_sc = 0.93; yy = h_shoulder + rz_mod * 0.85
			else:
				r_sc = 0.09; yy = h_apex_bev
			var p2 := pts_2d[p_mod] * (rad * r_sc)
			ring.append(xf * Vector3(p2.x, yy, p2.y))
		rings.append(ring)

	var tip := xf * Vector3(0.0, total_h, 0.0)

	# Emit crisp per-quad facet normals so every flat crystal face & 45-deg edge chamfer gleams cleanly!
	for ri2: int in range(3):
		var col0 := Color(0.76, 0.80, 0.84, 1.0) if ri2 == 0 else Color(0.92, 0.95, 0.99, 1.0)
		var col1 := Color(0.90, 0.94, 0.98, 1.0) if ri2 == 0 else Color(0.97, 0.99, 1.00, 1.0)
		for pi2: int in range(n_perim):
			var p00: Vector3 = rings[ri2][pi2]
			var p10: Vector3 = rings[ri2][pi2 + 1]
			var p01: Vector3 = rings[ri2 + 1][pi2]
			var p11: Vector3 = rings[ri2 + 1][pi2 + 1]
			var fn := (p01 - p00).cross(p10 - p00)
			fn = fn.normalized() if fn.length_squared() > 1e-10 else Vector3.UP
			var u0 := float(pi2) / float(n_perim)
			var u1 := float(pi2 + 1) / float(n_perim)
			KrFlora._tri(st, [p00, fn, Vector2(u0, float(ri2) * 0.4), col0], [p10, fn, Vector2(u1, float(ri2) * 0.4), col0], [p01, fn, Vector2(u0, float(ri2 + 1) * 0.4), col1])
			KrFlora._tri(st, [p10, fn, Vector2(u1, float(ri2) * 0.4), col0], [p11, fn, Vector2(u1, float(ri2 + 1) * 0.4), col1], [p01, fn, Vector2(u0, float(ri2 + 1) * 0.4), col1])

	# Apex cap facets
	for pi3: int in range(n_perim):
		var pa: Vector3 = rings[3][pi3]
		var pb: Vector3 = rings[3][pi3 + 1]
		var fna := (tip - pa).cross(pb - pa)
		fna = fna.normalized() if fna.length_squared() > 1e-10 else Vector3.UP
		KrFlora._tri(st, [pa, fna, Vector2(0.0, 0.95), Color.WHITE], [pb, fna, Vector2(1.0, 0.95), Color.WHITE], [tip, fna, Vector2(0.5, 1.0), Color.WHITE])


# ==============================================================================
# 3. BEVELLED OBSIDIAN COULEE RIBS & CONTINUOUS FLUTED CURTAIN ICEFALLS
# ==============================================================================

static func build_obsidian_coulee_rib(
	h_rib: float,
	is_perlite: bool,
	mat_obs: Material,
	mat_perlite: Material,
	seed_i: int
) -> Node3D:
	# Multi-stepped conchoidal-bevelled volcanic glass coulee spine + frothy perlite basal rubble
	var grp := Node3D.new()
	grp.name = "KoronaObsidianCouleeRib"
	var main_mat: Material = mat_perlite if is_perlite else mat_obs
	var sub_mat: Material = mat_obs if is_perlite else mat_perlite
	var spine := MeshInstance3D.new()
	spine.mesh = KrGround._build_bevelled_clast_mesh(Vector3(2.2, h_rib * 0.54, 1.35), 0.16, 0.16, main_mat, seed_i)
	spine.position = Vector3(0.0, -0.45, 0.0)
	spine.rotation_degrees = Vector3(12.0, 0.0, -7.0)
	grp.add_child(spine)

	var shoulder := MeshInstance3D.new()
	shoulder.mesh = KrGround._build_bevelled_clast_mesh(Vector3(1.55, h_rib * 0.34, 1.10), 0.20, 0.15, sub_mat, seed_i + 31)
	shoulder.position = Vector3(1.45, -0.35, 0.55)
	shoulder.rotation_degrees = Vector3(-8.0, 28.0, 9.0)
	grp.add_child(shoulder)
	return grp


static func build_sculpted_seep_icefall(width: float, drop_h: float, mat_ice: Material) -> MeshInstance3D:
	# Continuous fluted organ-pipe sub-vertical ice-curtain mesh with bevelled cornice shelves (36 x 24 grid)
	var nu := 36
	var nv := 24
	var grid: Array = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var taper := 1.0 - smoothstep(0.55, 1.0, v) * 0.68
		var shelf_bev := 0.35 * sin(v * PI * 6.0) * (1.0 - v * 0.6)
		var row: Array[Vector3] = []
		for iu: int in range(nu + 1):
			var u := float(iu) / float(nu)
			var pipe_wave := absf(sin(u * PI * 9.0)) * 1.15 + 0.35 * cos(u * PI * 19.0)
			# Vary icicle column termination depth organically across width
			var col_len_k := 0.64 + 0.36 * (0.5 + 0.5 * sin(u * PI * 5.0 + 0.7) * cos(u * PI * 3.0))
			var eff_drop := drop_h * col_len_k
			var lx := (u - 0.5) * width * (0.94 + 0.12 * sin(v * PI))
			var ly := -eff_drop * v
			var lz := (1.4 + pipe_wave * taper + shelf_bev) * sin(minf(1.0, v * 3.2) * PI * 0.5)
			row.append(Vector3(lx, ly, lz))
		grid.append(row)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r: int in range(nv):
		for c: int in range(nu):
			var p00: Vector3 = grid[r][c]
			var p10: Vector3 = grid[r][c + 1]
			var p01: Vector3 = grid[r + 1][c]
			var p11: Vector3 = grid[r + 1][c + 1]
			var fn := (p01 - p00).cross(p10 - p00)
			fn = fn.normalized() if fn.length_squared() > 1e-8 else Vector3.BACK
			KrFlora._tri(st, [p00, fn, Vector2(float(c) * 0.25, float(r) * 0.4), Color.WHITE], [p10, fn, Vector2(float(c + 1) * 0.25, float(r) * 0.4), Color.WHITE], [p01, fn, Vector2(float(c) * 0.25, float(r + 1) * 0.4), Color.WHITE])
			KrFlora._tri(st, [p10, fn, Vector2(float(c + 1) * 0.25, float(r) * 0.4), Color.WHITE], [p11, fn, Vector2(float(c + 1) * 0.25, float(r + 1) * 0.4), Color.WHITE], [p01, fn, Vector2(float(c) * 0.25, float(r + 1) * 0.4), Color.WHITE])
	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "HoarSculptedSeepIcefall"
	mi.mesh = st.commit()
	mi.material_override = mat_ice
	return mi


# ==============================================================================
# 4. CHISELED BEVELLED *HAM* 6-TONE MONOLITH STELE, SLAB CAIRNS & GORGE WINCH
# ==============================================================================

static func build_ham_carved_monolith(
	mat_ortho: Material,
	mat_rust_relief: Material,
	mat_moss: Material,
	seed_i: int = 811
) -> Node3D:
	# Canonical 6-Tone *Ham* ("The Hum") rock-cut pitch-contour monolith stele:
	# Zero letters/consonants! Bevelled dry-stone orthoquartzite plinth + chamfer-edged trapezoidal monolith slab
	# + recessed chiseled alcove + mossy mid-tone datum groove + 6 bevelled pitch-contour bars & vowel cupules.
	var stele := Node3D.new()
	stele.name = "KoronaHam6ToneMonolith"

	# 1. Wide chamfer-bevelled dry-stone plinth
	var plinth := MeshInstance3D.new()
	plinth.mesh = KrGround._build_bevelled_clast_mesh(Vector3(1.08, 0.26, 0.56), 0.16, 0.05, mat_ortho, seed_i)
	plinth.position = Vector3(0.0, -0.14, 0.0)
	stele.add_child(plinth)

	# 2. Chamfer-bevelled upright trapezoidal monolith slab (flat dressed front/back faces, 45-deg bevelled edges!)
	var body := MeshInstance3D.new()
	body.mesh = _build_chamfered_monolith_slab_mesh(0.76, 0.60, 2.38, 0.24, 0.065, mat_ortho)
	body.position = Vector3(0.0, 0.18, 0.0)
	stele.add_child(body)

	# 3. Bevelled recessed frame borders + mossy central pitch-datum groove on BOTH front (+Z) and back (-Z) faces
	for sgn_z: float in [-1.0, 1.0]:
		var fz := sgn_z * 0.245
		var datum := MeshInstance3D.new()
		datum.mesh = _build_chamfered_bar_mesh(Vector3(0.98, 0.055, 0.035), mat_moss)
		datum.position = Vector3(0.0, 1.38, fz)
		stele.add_child(datum)

		# 6 relief-bevelled tonal pitch-contour bars (high/rising/dipping/falling/low around the mossy mid-datum)
		var tones := [
			[Vector3(-0.34, 1.78, fz), 12.0, 0.28],
			[Vector3(0.24, 1.72, fz), -16.0, 0.30],
			[Vector3(-0.26, 1.54, fz), 22.0, 0.25],
			[Vector3(0.28, 1.22, fz), -18.0, 0.27],
			[Vector3(-0.28, 1.02, fz), 8.0, 0.31],
			[Vector3(0.22, 0.88, fz), -9.0, 0.26],
		]
		for t_spec: Array in tones:
			var bar := MeshInstance3D.new()
			bar.mesh = _build_chamfered_bar_mesh(Vector3(float(t_spec[2]), 0.052, 0.038), mat_rust_relief)
			bar.position = t_spec[0] as Vector3
			bar.rotation_degrees.z = float(t_spec[1]) * sgn_z
			stele.add_child(bar)

		# 5 chiseled vowel-quality cupules
		for ci: int in range(5):
			var cup := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.036
			sm.height = 0.048
			sm.radial_segments = 14
			sm.rings = 7
			cup.mesh = sm
			cup.material_override = mat_rust_relief
			cup.position = Vector3(-0.36 + float(ci) * 0.18, 1.38 + (0.16 if ci % 2 == 0 else -0.16), fz)
			stele.add_child(cup)

	stele.set_meta("krator", {
		"id": "kor_ham_6tone_contour_panel",
		"kit": "korona",
		"class": "signage",
		"script": "ham_6tone_pitch_contour",
		"name": "Ham 6-Tone Pitch-Contour Carved Monolith",
	})
	return stele


static func build_safe_slab_cairn(mat_ortho: Material, mat_moss: Material, seed_i: int) -> Node3D:
	# 5-tier tapering stack of chamfer-bevelled orthoquartzite slabs + mossy base collar
	var cairn := Node3D.new()
	cairn.name = "KoronaHamSafePathCairn"
	var y_acc := -0.08
	for si: int in range(5):
		var u := float(si) / 4.0
		var w := lerpf(0.56, 0.18, u)
		var h := lerpf(0.14, 0.10, u)
		var mi := MeshInstance3D.new()
		mi.mesh = KrGround._build_bevelled_clast_mesh(Vector3(w, h, w * 0.82), 0.22, 0.07, mat_ortho, seed_i * 13 + si)
		mi.position = Vector3(0.0, y_acc, 0.0)
		mi.rotation.y = float(si) * 0.68 + float(seed_i % 5) * 0.3
		cairn.add_child(mi)
		y_acc += h * 1.68
	if mat_moss != null:
		var mc := MeshInstance3D.new()
		mc.mesh = KrGround._build_hummock_cushion_mesh(0.62, 0.14, mat_moss, seed_i + 7)
		mc.position = Vector3(0.0, -0.05, 0.0)
		cairn.add_child(mc)
	cairn.set_meta("krator", {"id": "kor_ham_safe_cairn", "kit": "korona", "name": "Toad-Men Safe-Path Stone Cairn"})
	return cairn


static func build_cantilever_gorge_winch(
	mat_timber: Material,
	mat_ortho: Material,
	mat_rattan: Material,
	mat_silk: Material
) -> Node3D:
	# Zero-metal Korona cantilevered Silkhead Gorge cargo winch:
	# Twin chamfer-bevelled orthoquartzite counterweight anchor blocks, twin mortised A-frame hardwood trestles,
	# diagonal lashed cross-braces, projecting twin cantilever jib beams + carved wooden sheave wheel over the lip,
	# flanged 18-sided hardwood winding drum wound with 10 torus coils of Golden-Cable wild silk, wooden ratchet wheel + capstan bars!
	var winch := Node3D.new()
	winch.name = "KoronaSilkheadGorgeWinch"

	for sgn_z: float in [-1.0, 1.0]:
		var zo := sgn_z * 1.48
		# Bevelled stone anchor block
		var blk := MeshInstance3D.new()
		blk.mesh = KrGround._build_bevelled_clast_mesh(Vector3(1.45, 0.26, 0.42), 0.18, 0.05, mat_ortho, 901 + int(sgn_z + 2.0))
		blk.position = Vector3(-0.35, -0.10, zo)
		winch.add_child(blk)

		# Front & rear A-frame hardwood legs (`16`-seg chamfered beams)
		_add_beam(winch, Vector3(-1.35, 0.15, zo), Vector3(-0.15, 2.55, zo), 0.135, mat_timber)
		_add_beam(winch, Vector3(0.75, 0.15, zo), Vector3(-0.15, 2.55, zo), 0.135, mat_timber)
		# Projecting cantilever jib beam extending +2.85 m out over the gorge lip (+X)!
		_add_beam(winch, Vector3(-1.55, 2.15, zo), Vector3(2.85, 2.85, zo * 0.42), 0.125, mat_timber)
		# Under-strut knee brace
		_add_beam(winch, Vector3(0.62, 0.55, zo), Vector3(1.95, 2.60, zo * 0.62), 0.095, mat_timber)
		# Lashed rattan binding collars at joints
		_add_torus(winch, Vector3(-0.15, 2.45, zo), 0.19, 0.055, Vector3(0.0, 0.0, 90.0), mat_rattan)

	# Transverse tie-beams
	_add_beam(winch, Vector3(-1.25, 0.65, -1.48), Vector3(-1.25, 0.65, 1.48), 0.095, mat_timber)
	_add_beam(winch, Vector3(-0.15, 2.50, -1.55), Vector3(-0.15, 2.50, 1.55), 0.105, mat_timber)

	# Flanged 18-sided hardwood winding drum + 10 golden wild-silk hawser coils + wooden ratchet wheel & 4 capstan spokes
	_add_cyl(winch, Vector3(-0.15, 1.52, 0.0), 0.34, 2.86, Vector3(90.0, 0.0, 0.0), mat_timber, 18)
	for sgn_f: float in [-1.0, 1.0]:
		_add_cyl(winch, Vector3(-0.15, 1.52, sgn_f * 1.28), 0.54, 0.10, Vector3(90.0, 0.0, 0.0), mat_timber, 20)
	for ci: int in range(10):
		var cz := lerpf(-1.08, 1.08, float(ci) / 9.0)
		_add_torus(winch, Vector3(-0.15, 1.52, cz), 0.38, 0.058, Vector3(90.0, 0.0, 0.0), mat_silk)
	for sp_i: int in range(4):
		var sa := float(sp_i) * (PI * 0.5) + 0.35
		var dir_s := Vector3(cos(sa), sin(sa), 0.0)
		_add_beam(winch, Vector3(-0.15, 1.52, 1.40) - dir_s * 0.85, Vector3(-0.15, 1.52, 1.40) + dir_s * 0.85, 0.048, mat_timber)

	# Tip sheave pulley wheel at cantilever nose (`x = 2.75, y = 2.82`) + taut golden silk hawser running drum -> sheave -> gorge chasm!
	_add_cyl(winch, Vector3(2.75, 2.82, 0.0), 0.32, 0.16, Vector3(90.0, 0.0, 0.0), mat_timber, 18)
	_add_torus(winch, Vector3(2.75, 2.82, 0.0), 0.31, 0.045, Vector3(90.0, 0.0, 0.0), mat_silk)
	_add_beam(winch, Vector3(-0.15, 1.88, 0.0), Vector3(2.75, 3.10, 0.0), 0.036, mat_silk)
	_add_beam(winch, Vector3(2.85, 2.82, 0.0), Vector3(2.85, -18.0, 0.0), 0.034, mat_silk)

	winch.set_meta("krator", {"id": "kor_silkhead_gorge_winch", "kit": "korona", "name": "Cantilevered Silkhead Gorge Cargo Winch"})
	return winch


static func build_trade_cargo(
	is_herb_bale: bool,
	mat_timber: Material,
	mat_rattan: Material,
	mat_silk: Material,
	mat_herb: Material
) -> Node3D:
	var grp := Node3D.new()
	if is_herb_bale:
		grp.name = "KoronaReagentHerbBale"
		# Chamfer-bevelled pressed herb/leaf bale + 4 hardwood corner battens + 3 braided rattan binding straps
		var bale := MeshInstance3D.new()
		bale.mesh = _build_chamfered_bar_mesh(Vector3(0.92, 0.58, 0.66), mat_herb)
		bale.position = Vector3(0.0, 0.31, 0.0)
		grp.add_child(bale)
		for sx: float in [-0.45, 0.45]:
			for sz: float in [-0.32, 0.32]:
				_add_beam(grp, Vector3(sx, 0.04, sz), Vector3(sx, 0.60, sz), 0.032, mat_timber)
		for bx_off: float in [-0.28, 0.0, 0.28]:
			var strap := MeshInstance3D.new()
			strap.mesh = _build_chamfered_bar_mesh(Vector3(0.055, 0.61, 0.70), mat_rattan)
			strap.position = Vector3(bx_off, 0.31, 0.0)
			grp.add_child(strap)
		grp.set_meta("krator", {
			"id": "korona_reagent_herb_bale",
			"kit": "korona",
			"class": "trade_good",
			"good": "carnivore_reagents",
			"mass_kg": 24.0,
			"name": "Pressed Korona Carnivore-Reagent & Styptic Herb Bale (24 kg)",
		})
	else:
		grp.name = "KoronaSpiderSilkHawserReel"
		# Cradled hardwood spool frame + twin bevelled octagonal wooden reel flanges + 7 layered torus coils of golden spider-silk hawser!
		for sgn_c: float in [-1.0, 1.0]:
			_add_beam(grp, Vector3(-0.42, 0.04, sgn_c * 0.44), Vector3(0.42, 0.04, sgn_c * 0.44), 0.055, mat_timber)
			_add_cyl(grp, Vector3(0.0, 0.46, sgn_c * 0.36), 0.42, 0.065, Vector3(90.0, 0.0, 0.0), mat_timber, 16)
		_add_cyl(grp, Vector3(0.0, 0.46, 0.0), 0.16, 0.84, Vector3(90.0, 0.0, 0.0), mat_timber, 16)
		for ri: int in range(7):
			var rz := lerpf(-0.27, 0.27, float(ri) / 6.0)
			_add_torus(grp, Vector3(0.0, 0.46, rz), 0.28, 0.062, Vector3(90.0, 0.0, 0.0), mat_silk)
		grp.set_meta("krator", {
			"id": "spider_silk_hawser_reel",
			"kit": "korona",
			"class": "trade_good",
			"good": "golden_cable_silk",
			"mass_kg": 32.0,
			"name": "Silkhead Golden-Cable Spider-Silk Hawser Reel (32 kg)",
		})
	return grp


# ==============================================================================
# INTERNAL CHAMFER-BEVELLED GEOMETRY HELPERS
# ==============================================================================

static func _build_chamfered_monolith_slab_mesh(
	half_w_bot: float,
	half_w_top: float,
	height_m: float,
	half_thick: float,
	chamfer: float,
	mat: Material
) -> ArrayMesh:
	# 8-sided chamfered rectangular cross-section extruded into a tapered bevel-topped monolith
	var prof_y := [
		[0.0, 1.02, 1.02],
		[height_m - chamfer * 1.4, 1.0, 1.0],
		[height_m - chamfer * 0.35, 0.88, 0.72],
		[height_m, 0.45, 0.18],
	]
	var rings: Array = []
	for ri: int in range(prof_y.size()):
		var yy := float((prof_y[ri] as Array)[0])
		var u := clampf(yy / maxf(height_m, 0.1), 0.0, 1.0)
		var hw := lerpf(half_w_bot, half_w_top, u) * float((prof_y[ri] as Array)[1])
		var ht := half_thick * float((prof_y[ri] as Array)[2])
		var ch := minf(chamfer, minf(hw, ht) * 0.45)
		var pts2 := [
			Vector2(-hw + ch, ht), Vector2(hw - ch, ht),
			Vector2(hw, ht - ch), Vector2(hw, -ht + ch),
			Vector2(hw - ch, -ht), Vector2(-hw + ch, -ht),
			Vector2(-hw, -ht + ch), Vector2(-hw, ht - ch),
		]
		var ring: Array[Vector3] = []
		for pi: int in range(9):
			var p2: Vector2 = pts2[pi % 8]
			ring.append(Vector3(p2.x, yy, p2.y))
		rings.append(ring)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r: int in range(rings.size() - 1):
		for s: int in range(8):
			var p00: Vector3 = rings[r][s]
			var p10: Vector3 = rings[r][s + 1]
			var p01: Vector3 = rings[r + 1][s]
			var p11: Vector3 = rings[r + 1][s + 1]
			var fn := (p10 - p00).cross(p01 - p00)
			fn = fn.normalized() if fn.length_squared() > 1e-9 else Vector3.UP
			KrFlora._tri(st, [p00, fn, Vector2(float(s) * 0.25, p00.y * 0.5), Color.WHITE], [p01, fn, Vector2(float(s) * 0.25, p01.y * 0.5), Color.WHITE], [p10, fn, Vector2(float(s + 1) * 0.25, p10.y * 0.5), Color.WHITE])
			KrFlora._tri(st, [p10, fn, Vector2(float(s + 1) * 0.25, p10.y * 0.5), Color.WHITE], [p01, fn, Vector2(float(s) * 0.25, p01.y * 0.5), Color.WHITE], [p11, fn, Vector2(float(s + 1) * 0.25, p11.y * 0.5), Color.WHITE])
	var top_c := Vector3(0.0, height_m + 0.01, 0.0)
	var top_r: Array = rings[rings.size() - 1]
	for s2: int in range(8):
		KrFlora._tri(st, [top_r[s2], Vector3.UP, Vector2.ZERO, Color.WHITE], [top_r[s2 + 1], Vector3.UP, Vector2.ONE, Color.WHITE], [top_c, Vector3.UP, Vector2(0.5, 0.5), Color.WHITE])
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


static func _build_chamfered_bar_mesh(size: Vector3, mat: Material) -> ArrayMesh:
	return KrGround._build_bevelled_clast_mesh(size * 0.5, 0.24, 0.0, mat, 17)


static func _add_beam(parent: Node3D, p0: Vector3, p1: Vector3, radius: float, mat: Material) -> void:
	var seg := p1 - p0
	var l := seg.length()
	if l < 0.01:
		return
	var cm := CylinderMesh.new()
	cm.top_radius = radius * 0.94
	cm.bottom_radius = radius
	cm.height = l
	cm.radial_segments = 14
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	var up := seg / l
	var ref := Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.92 else Vector3.RIGHT
	var side := up.cross(ref).normalized()
	var fwd := side.cross(up).normalized()
	mi.transform = Transform3D(Basis(side, up, fwd), (p0 + p1) * 0.5)
	parent.add_child(mi)


static func _add_cyl(parent: Node3D, pos: Vector3, rad: float, h: float, rot_deg: Vector3, mat: Material, segs: int = 16) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = rad
	cm.bottom_radius = rad
	cm.height = h
	cm.radial_segments = segs
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)


static func _add_torus(parent: Node3D, pos: Vector3, r_outer: float, thickness: float, rot_deg: Vector3, mat: Material) -> void:
	var tm := TorusMesh.new()
	tm.inner_radius = maxf(0.02, r_outer - thickness)
	tm.outer_radius = r_outer + thickness
	tm.rings = 20
	tm.ring_segments = 12
	var mi := MeshInstance3D.new()
	mi.mesh = tm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)


static func _commit_profile_rings_with_cap(
	rings: Array,
	prof: Array,
	sides: int,
	mat_body: Material,
	mat_cap: Material,
	cap_from: float
) -> ArrayMesh:
	var nr := rings.size()
	var nrm_grid: Array = []
	for ri: int in range(nr):
		var nrow: Array[Vector3] = []
		var r_m := maxi(0, ri - 1)
		var r_p := mini(nr - 1, ri + 1)
		for si: int in range(sides + 1):
			var s_mod := si % sides
			var s_m := (s_mod - 1 + sides) % sides
			var s_p := (s_mod + 1) % sides
			var du := (rings[ri][s_p] as Vector3) - (rings[ri][s_m] as Vector3)
			var dv := (rings[r_p][s_mod] as Vector3) - (rings[r_m][s_mod] as Vector3)
			var n := dv.cross(du)
			n = n.normalized() if n.length_squared() > 1e-9 else Vector3.UP
			nrow.append(n)
		nrm_grid.append(nrow)

	var st_body := SurfaceTool.new()
	st_body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_cap := SurfaceTool.new()
	var has_cap := false
	if mat_cap != null:
		st_cap.begin(Mesh.PRIMITIVE_TRIANGLES)

	for ri2: int in range(nr - 1):
		var hf0 := float((prof[ri2] as Array)[0])
		var use_c := (mat_cap != null and hf0 >= cap_from)
		var st_cur := st_cap if use_c else st_body
		if use_c:
			has_cap = true
		for si2: int in range(sides):
			var p00: Vector3 = rings[ri2][si2]
			var p10: Vector3 = rings[ri2][si2 + 1]
			var p01: Vector3 = rings[ri2 + 1][si2]
			var p11: Vector3 = rings[ri2 + 1][si2 + 1]
			var a00 := [p00, nrm_grid[ri2][si2], Vector2(float(si2) / float(sides) * 2.0, p00.y * 0.25), Color.WHITE]
			var a10 := [p10, nrm_grid[ri2][si2 + 1], Vector2(float(si2 + 1) / float(sides) * 2.0, p10.y * 0.25), Color.WHITE]
			var a01 := [p01, nrm_grid[ri2 + 1][si2], Vector2(float(si2) / float(sides) * 2.0, p01.y * 0.25), Color.WHITE]
			var a11 := [p11, nrm_grid[ri2 + 1][si2 + 1], Vector2(float(si2 + 1) / float(sides) * 2.0, p11.y * 0.25), Color.WHITE]
			KrFlora._tri(st_cur, a00, a10, a01)
			KrFlora._tri(st_cur, a10, a11, a01)

	st_body.generate_tangents()
	var am := st_body.commit()
	am.surface_set_material(0, mat_body)
	if has_cap:
		st_cap.generate_tangents()
		var am_c := st_cap.commit()
		if am_c.get_surface_count() > 0:
			var arr_c := am_c.surface_get_arrays(0)
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr_c)
			am.surface_set_material(1, mat_cap)
	return am
