extends RefCounted
## Dam Basins Procedural 1K-PBR Rusted Steel Pre-Breach Vessel Hulks (`DBW` — Never Loads LFS
## `port-ships.glb`!), Exposed-Piling Dry Harbor Quays & Lattice Gantry Cranes (`port` — `0`
## Water!), Sheared Rebar-Bristling Concrete Gravity-Dam Abutments & 13-Ship Breach Jam
## (`graveyard` — `0` Water!), Hypertree-Swallowed Rust-Garden Hulks (`east`), 16 5-Stage
## Flora (`0` Glow) & 5 Salvage Trade Goods (`godot/dambasins/db_wrecks_and_flora.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_SPECIES: Array[String] = [
	"hulkvine", "rustfern", "calcitebush", "siltsedge", "mudcrack_goosefoot",
	"rebar_moss", "bilge_rush", "strand_tamarisk", "alkali_atriplex", "rivet_lichen",
	"slag_mustard", "breach_thistle", "hypertree_buttress", "moat_epiphyte", "saxaul", "poplar",
]

const TREE_SPECIES: Array[String] = ["hypertree_buttress", "strand_tamarisk", "saxaul", "poplar"]

const STAGE_SCALES: Array[float] = [0.28, 0.52, 0.78, 1.00, 0.90]


static func _grounded_xform(px: float, py: float, pz: float, nrm: Vector3, yaw: float, sc: float, align_k: float = 0.25) -> Transform3D:
	var up := Vector3.UP.lerp(nrm, clampf(align_k, 0.0, 1.0)).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := fwd.cross(up)
	if right.length_squared() < 1e-6:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = up.cross(right).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(px, py, pz))


static func _add_tube(st: SurfaceTool, pts: Array[Vector3], rads: Array[float], cols: Array[Color], segs: int = 8) -> void:
	var n := pts.size()
	if n < 2:
		return
	var rings: Array = []
	var nrms: Array = []
	var prev_up := Vector3.RIGHT
	for i: int in range(n):
		var t_dir: Vector3
		if i == 0:
			t_dir = (pts[1] - pts[0]).normalized()
		elif i == n - 1:
			t_dir = (pts[n - 1] - pts[n - 2]).normalized()
		else:
			t_dir = (pts[i + 1] - pts[i - 1]).normalized()
		if t_dir.length_squared() < 1e-6:
			t_dir = Vector3.UP
		var side := t_dir.cross(prev_up)
		if side.length_squared() < 1e-5:
			side = t_dir.cross(Vector3.FORWARD if absf(t_dir.y) > 0.9 else Vector3.UP)
		side = side.normalized()
		var up_v := side.cross(t_dir).normalized()
		prev_up = up_v
		var rp: Array[Vector3] = []
		var rn: Array[Vector3] = []
		for j: int in range(segs):
			var a := float(j) * TAU / float(segs)
			var nrm := (side * cos(a) + up_v * sin(a)).normalized()
			rp.append(pts[i] + nrm * rads[i])
			rn.append(nrm)
		rings.append(rp)
		nrms.append(rn)
	for i2: int in range(n - 1):
		var c0 := cols[i2]
		var c1 := cols[i2 + 1]
		var r0: Array = rings[i2]
		var r1: Array = rings[i2 + 1]
		var n0: Array = nrms[i2]
		var n1: Array = nrms[i2 + 1]
		for j2: int in range(segs):
			var jn := (j2 + 1) % segs
			var tp: Array[Vector3] = [r0[j2], r1[j2], r0[jn], r0[jn], r1[j2], r1[jn]]
			var tn: Array[Vector3] = [n0[j2], n1[j2], n0[jn], n0[jn], n1[j2], n1[jn]]
			var tc: Array[Color] = [c0, c1, c0, c0, c1, c1]
			for k: int in range(6):
				st.set_color(tc[k])
				st.set_normal(tn[k])
				st.add_vertex(tp[k])


static func _add_curved_frond(
	st: SurfaceTool,
	root_p: Vector3,
	yaw: float,
	pitch_rad: float,
	droop: float,
	length_m: float,
	width_m: float,
	col_base: Color,
	col_tip: Color,
	segs: int = 5
) -> void:
	var dir_xz := Vector3(sin(yaw), 0.0, cos(yaw))
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	var rows_l: Array[Vector3] = []
	var rows_c: Array[Vector3] = []
	var rows_r: Array[Vector3] = []
	var rows_n: Array[Vector3] = []
	var rows_col: Array[Color] = []
	for i: int in range(segs + 1):
		var u := float(i) / float(segs)
		var reach := length_m * u * cos(pitch_rad * (1.0 - 0.35 * u))
		var lift := length_m * (u * sin(pitch_rad) - droop * u * u)
		var cp := root_p + dir_xz * reach + Vector3(0.0, lift, 0.0)
		var w := width_m * sin(clampf(u * PI * 0.92 + 0.10, 0.08, PI - 0.06))
		var arch := w * 0.22
		rows_l.append(cp - side * w - Vector3(0.0, arch, 0.0))
		rows_c.append(cp + Vector3(0.0, arch * 0.45, 0.0))
		rows_r.append(cp + side * w - Vector3(0.0, arch, 0.0))
		rows_n.append((Vector3.UP + dir_xz * (droop * 0.5 * u)).normalized())
		rows_col.append(col_base.lerp(col_tip, u))
	for i2: int in range(segs):
		for quad: Array in [
			[rows_l[i2], rows_c[i2], rows_l[i2 + 1], rows_c[i2 + 1]],
			[rows_c[i2], rows_r[i2], rows_c[i2 + 1], rows_r[i2 + 1]],
		]:
			var p00: Vector3 = quad[0]
			var p10: Vector3 = quad[1]
			var p01: Vector3 = quad[2]
			var p11: Vector3 = quad[3]
			for tri: Array in [[p00, p01, p10, rows_col[i2], rows_col[i2 + 1], rows_col[i2]], [p10, p01, p11, rows_col[i2], rows_col[i2 + 1], rows_col[i2 + 1]]]:
				for k: int in range(3):
					st.set_color(tri[3 + k] as Color)
					st.set_normal(rows_n[i2])
					st.add_vertex(tri[k] as Vector3)


static func build_rusted_vessel_hulk(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	hull_len: float,
	heel_rad: float,
	pitch_rad: float,
	rust_mat: Material,
	steel_mat: Material,
	vine_mat: Material,
	with_rust_garden: bool,
	tag: String
) -> Node3D:
	## Procedural 1K-PBR Pre-Breach Rusted Steel Working Vessel Hulk (`DBW` — 100% LFS-free!):
	## Tapered double-ended flared bow/transom hull with open cargo coaming, aft wheelhouse cabin,
	## raked exhaust stack, cargo boom mast & optional `hulkvine` rust-garden festoons!
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = tag
	root.position = Vector3(cx, gy - 0.55, cz)
	root.rotation = Vector3(pitch_rad, yaw, heel_rad)
	root.set_meta("dbw_wreck", true)
	parent.add_child(root)

	var beam := hull_len * 0.23
	var depth := hull_len * 0.14
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nu := 18
	var nv := 12
	var grid_p: Array = []
	var grid_n: Array = []
	for iu: int in range(nu + 1):
		var u := float(iu) / float(nu) # 0=stern, 1=pointed bow
		var pz := lerpf(-hull_len * 0.48, hull_len * 0.52, u)
		var beam_k := sin(pow(clampf(u, 0.02, 0.99), 0.72) * PI)
		if u < 0.25:
			beam_k = maxf(beam_k, 0.62 * (u / 0.25 + 0.35))
		var shear_y := depth * (1.0 + 0.38 * pow(maxf(0.0, u - 0.55) / 0.45, 1.6) + 0.16 * pow(maxf(0.0, 0.30 - u) / 0.30, 1.4))
		var row_p: Array[Vector3] = []
		var row_n: Array[Vector3] = []
		for iv: int in range(nv + 1):
			var w := (float(iv) / float(nv) - 0.5) * 2.0 # -1 port gunwale -> 0 keel -> +1 stbd gunwale
			var aw := absf(w)
			var px := signf(w) * pow(aw, 0.68) * beam * 0.5 * beam_k
			var py := lerpf(-0.45, shear_y, pow(aw, 1.45))
			row_p.append(Vector3(px, py, pz))
			row_n.append(Vector3(signf(w) * (0.4 + 0.6 * aw), -0.7 + 0.8 * aw, (u - 0.5) * 0.3).normalized())
		grid_p.append(row_p)
		grid_n.append(row_n)

	for iu2: int in range(nu):
		for iv2: int in range(nv):
			for qp: Array in [[iu2, iv2], [iu2 + 1, iv2], [iu2, iv2 + 1], [iu2, iv2 + 1], [iu2 + 1, iv2], [iu2 + 1, iv2 + 1]]:
				var uu := int(qp[0])
				var vv := int(qp[1])
				var vp: Vector3 = grid_p[uu][vv]
				st.set_normal(grid_n[uu][vv])
				st.set_uv(Vector2(vp.z * 0.22, (vp.y + absf(vp.x)) * 0.22))
				st.add_vertex(vp)
		# Deck & sunken cargo hold floor
		var p_port0: Vector3 = grid_p[iu2][0]
		var p_stbd0: Vector3 = grid_p[iu2][nv]
		var p_port1: Vector3 = grid_p[iu2 + 1][0]
		var p_stbd1: Vector3 = grid_p[iu2 + 1][nv]
		var in_hold := (iu2 >= 5 and iu2 <= 12)
		var drop_h := Vector3(0.0, -depth * 0.48, 0.0) if in_hold else Vector3.ZERO
		for dp: Vector3 in [p_port0 + drop_h, p_port1 + drop_h, p_stbd0 + drop_h, p_stbd0 + drop_h, p_port1 + drop_h, p_stbd1 + drop_h]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(dp.x, dp.z) * 0.22)
			st.add_vertex(dp)
	st.generate_tangents()

	var hmi := MeshInstance3D.new()
	hmi.name = "RustedSteelHull"
	hmi.mesh = st.commit()
	hmi.material_override = rust_mat
	root.add_child(hmi)

	# Welded 2-Tier Aft Steel Deckhouse, Glazed Navigation Bridge, Bridge Wings, Raked Funnel,
	# Cargo Hold Hatch Coaming & Forward Cargo Derrick Mast + Boom (`0` floating parts!)
	var st_sup := SurfaceTool.new()
	st_sup.begin(Mesh.PRIMITIVE_TRIANGLES)
	var add_box_to_st := func(st_b: SurfaceTool, c_p: Vector3, sz_b: Vector3) -> void:
		var hx := sz_b.x * 0.5
		var hy := sz_b.y * 0.5
		var hz := sz_b.z * 0.5
		var p000 := c_p + Vector3(-hx, -hy, -hz)
		var p100 := c_p + Vector3(hx, -hy, -hz)
		var p101 := c_p + Vector3(hx, -hy, hz)
		var p001 := c_p + Vector3(-hx, -hy, hz)
		var p010 := c_p + Vector3(-hx, hy, -hz)
		var p110 := c_p + Vector3(hx, hy, -hz)
		var p111 := c_p + Vector3(hx, hy, hz)
		var p011 := c_p + Vector3(-hx, hy, hz)
		for f_q: Array in [
			[p010, p110, p111, p011, Vector3.UP],
			[p001, p101, p100, p000, Vector3.DOWN],
			[p011, p111, p101, p001, Vector3(0, 0, 1)],
			[p110, p010, p000, p100, Vector3(0, 0, -1)],
			[p111, p110, p100, p101, Vector3(1, 0, 0)],
			[p010, p011, p001, p000, Vector3(-1, 0, 0)],
		]:
			var qa := f_q[0] as Vector3
			var qb := f_q[1] as Vector3
			var qc := f_q[2] as Vector3
			var qd := f_q[3] as Vector3
			var qn := f_q[4] as Vector3
			for qv: Vector3 in [qa, qb, qc, qa, qc, qd]:
				st_b.set_normal(qn)
				st_b.set_uv(Vector2(qv.x + qv.z, qv.y) * 0.28)
				st_b.add_vertex(qv)

	# Lower aft poop deckhouse sunk `0.45 * depth` down into the aft hull deck so zero gap can ever appear
	add_box_to_st.call(st_sup, Vector3(0.0, depth * 0.96, -hull_len * 0.25), Vector3(beam * 0.62, depth * 0.98, hull_len * 0.20))
	# Upper wheelhouse navigation bridge + overhanging bridge-roof visor + port/starboard bridge wings
	add_box_to_st.call(st_sup, Vector3(0.0, depth * 1.66, -hull_len * 0.21), Vector3(beam * 0.50, depth * 0.54, hull_len * 0.11))
	add_box_to_st.call(st_sup, Vector3(0.0, depth * 1.95, -hull_len * 0.205), Vector3(beam * 0.76, depth * 0.08, hull_len * 0.125))
	add_box_to_st.call(st_sup, Vector3(0.0, depth * 1.44, -hull_len * 0.21), Vector3(beam * 0.78, depth * 0.10, hull_len * 0.08))
	add_box_to_st.call(st_sup, Vector3(-beam * 0.37, depth * 1.60, -hull_len * 0.21), Vector3(beam * 0.05, depth * 0.24, hull_len * 0.08))
	add_box_to_st.call(st_sup, Vector3(beam * 0.37, depth * 1.60, -hull_len * 0.21), Vector3(beam * 0.05, depth * 0.24, hull_len * 0.08))
	# Raised midships steel cargo-hold hatch coaming walls & 3 transverse hatch web beams
	var hold_z0 := -hull_len * 0.09
	var hold_z1 := hull_len * 0.22
	var hold_zc := 0.5 * (hold_z0 + hold_z1)
	var hold_zl := hold_z1 - hold_z0
	var hold_w := beam * 0.58
	add_box_to_st.call(st_sup, Vector3(-hold_w * 0.5, depth * 0.72, hold_zc), Vector3(0.24, depth * 0.62, hold_zl))
	add_box_to_st.call(st_sup, Vector3(hold_w * 0.5, depth * 0.72, hold_zc), Vector3(0.24, depth * 0.62, hold_zl))
	add_box_to_st.call(st_sup, Vector3(0.0, depth * 0.72, hold_z0), Vector3(hold_w, depth * 0.62, 0.24))
	add_box_to_st.call(st_sup, Vector3(0.0, depth * 0.72, hold_z1), Vector3(hold_w, depth * 0.62, 0.24))
	for hbi: int in range(3):
		var hbz := lerpf(hold_z0 + hold_zl * 0.25, hold_z1 - hold_zl * 0.25, float(hbi) / 2.0)
		add_box_to_st.call(st_sup, Vector3(0.0, depth * 0.96, hbz), Vector3(hold_w, 0.20, 0.26))
	# Raised forecastle winch plinth & twin bow mooring bollards
	add_box_to_st.call(st_sup, Vector3(0.0, depth * 1.02, hull_len * 0.34), Vector3(beam * 0.28, depth * 0.36, hull_len * 0.07))
	add_box_to_st.call(st_sup, Vector3(-beam * 0.16, depth * 1.22, hull_len * 0.41), Vector3(0.24, 0.48, 0.24))
	add_box_to_st.call(st_sup, Vector3(beam * 0.16, depth * 1.22, hull_len * 0.41), Vector3(0.24, 0.48, 0.24))
	st_sup.generate_tangents()

	var cab := MeshInstance3D.new()
	cab.name = "AftWheelhouseAndCoamings"
	cab.mesh = st_sup.commit()
	cab.material_override = steel_mat
	root.add_child(cab)

	# Dark recessed wheelhouse window band
	var win_bm := BoxMesh.new()
	win_bm.size = Vector3(beam * 0.515, depth * 0.19, hull_len * 0.114)
	var wmi := MeshInstance3D.new()
	wmi.name = "BridgeWindowBand"
	wmi.mesh = win_bm
	var win_mat := StandardMaterial3D.new()
	win_mat.albedo_color = Color(0.05, 0.06, 0.07)
	win_mat.roughness = 0.42
	win_mat.metallic = 0.15
	wmi.material_override = win_mat
	wmi.position = Vector3(0.0, depth * 1.73, -hull_len * 0.208)
	root.add_child(wmi)

	var fun := CylinderMesh.new()
	fun.top_radius = beam * 0.075
	fun.bottom_radius = beam * 0.095
	fun.height = depth * 1.15
	fun.radial_segments = 16
	var fmi := MeshInstance3D.new()
	fmi.name = "ExhaustFunnel"
	fmi.mesh = fun
	fmi.material_override = rust_mat
	fmi.position = Vector3(0.0, depth * 1.82, -hull_len * 0.30)
	fmi.rotation.x = -0.15
	root.add_child(fmi)

	# Forward Cargo Kingpost Mast + Angled Cargo Derrick Boom seated into deck
	var mast := CylinderMesh.new()
	mast.top_radius = 0.10
	mast.bottom_radius = 0.18
	mast.height = hull_len * 0.26
	mast.radial_segments = 12
	var mmi := MeshInstance3D.new()
	mmi.name = "CargoDerrickMast"
	mmi.mesh = mast
	mmi.material_override = steel_mat
	mmi.position = Vector3(0.0, depth * 0.65 + hull_len * 0.13, hull_len * 0.25)
	root.add_child(mmi)

	var boom := CylinderMesh.new()
	boom.top_radius = 0.07
	boom.bottom_radius = 0.12
	boom.height = hull_len * 0.24
	boom.radial_segments = 10
	var bmi := MeshInstance3D.new()
	bmi.name = "CargoDerrickBoom"
	bmi.mesh = boom
	bmi.material_override = rust_mat
	bmi.position = Vector3(0.0, depth * 1.18 + hull_len * 0.04, hull_len * 0.16)
	bmi.rotation.x = -0.88
	root.add_child(bmi)

	if with_rust_garden and vine_mat != null:
		var st_v := SurfaceTool.new()
		st_v.begin(Mesh.PRIMITIVE_TRIANGLES)
		var c_stem := Color(0.28, 0.22, 0.15)
		var c_leaf0 := Color(0.15, 0.36, 0.13)
		var c_leaf1 := Color(0.46, 0.32, 0.14)
		for vi: int in range(16):
			var u_v := lerpf(0.14, 0.84, float(vi) / 15.0)
			var vz := lerpf(-hull_len * 0.48, hull_len * 0.52, u_v)
			var bk_v := sin(pow(clampf(u_v, 0.02, 0.99), 0.72) * PI)
			if u_v < 0.25:
				bk_v = maxf(bk_v, 0.62 * (u_v / 0.25 + 0.35))
			var sh_v := depth * (1.0 + 0.38 * pow(maxf(0.0, u_v - 0.55) / 0.45, 1.6) + 0.16 * pow(maxf(0.0, 0.30 - u_v) / 0.30, 1.4))
			var sgn := -1.0 if (vi % 2 == 0) else 1.0
			var stem_pts: Array[Vector3] = []
			var stem_r: Array[float] = []
			var stem_c: Array[Color] = []
			for si_v: int in range(6):
				var tv := float(si_v) / 5.0
				var aw_v := lerpf(0.32, 1.0, tv)
				var px_v := sgn * (pow(aw_v, 0.68) * beam * 0.5 * bk_v + 0.04)
				var py_v := lerpf(-0.32, sh_v + 0.08, pow(aw_v, 1.45))
				var wz_v := vz + sin(tv * 4.2 + float(vi) * 1.7) * 0.42
				var pt_v := Vector3(px_v, py_v, wz_v)
				stem_pts.append(pt_v)
				stem_r.append(lerpf(0.045, 0.018, tv))
				stem_c.append(c_stem)
				if si_v >= 1:
					for l_side: float in [-1.0, 1.0]:
						var lyaw := (PI * 0.5 if sgn > 0.0 else -PI * 0.5) + l_side * 0.85 + sin(float(vi + si_v)) * 0.25
						_add_curved_frond(st_v, pt_v, lyaw, 0.18, 0.28, 0.28 + 0.08 * float(si_v % 2), 0.16, c_leaf0, c_leaf1, 3)
			_add_tube(st_v, stem_pts, stem_r, stem_c, 5)
		var vmi := MeshInstance3D.new()
		vmi.name = "HulkvineRustGarden"
		vmi.mesh = st_v.commit()
		vmi.material_override = vine_mat
		root.add_child(vmi)

	return root


static func _build_dry_harbor_quay_and_crane(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	conc_mat: Material,
	steel_mat: Material,
	rust_mat: Material,
	idx: int
) -> void:
	# High-and-dry concrete pier deck (`32 m x 10.5 m`) perched on 10 exposed `11 m`-tall concrete pilings above the drained mudcrack harbor floor, topped by an industrial lattice portal gantry crane!
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = "DryHarborQuayPier_%d" % idx
	root.position = Vector3(cx, gy, cz)
	root.rotation.y = yaw
	parent.add_child(root)

	var deck_h := 9.2
	var deck_bm := BoxMesh.new()
	deck_bm.size = Vector3(10.5, 1.35, 32.0)
	var dmi := MeshInstance3D.new()
	dmi.name = "ConcreteQuayDeck"
	dmi.mesh = deck_bm
	dmi.material_override = conc_mat
	dmi.position = Vector3(0.0, deck_h, 0.0)
	root.add_child(dmi)

	var pile := CylinderMesh.new()
	pile.top_radius = 0.52
	pile.bottom_radius = 0.58
	pile.height = deck_h + 3.5
	pile.radial_segments = 16
	for pi: int in range(5):
		var pz := -13.0 + float(pi) * 6.5
		for sgn: float in [-1.0, 1.0]:
			var pmi := MeshInstance3D.new()
			pmi.name = "ExposedHarborPile_%d_%d" % [pi, 0 if sgn < 0.0 else 1]
			pmi.mesh = pile
			pmi.material_override = conc_mat
			pmi.position = Vector3(sgn * 3.8, (deck_h - 3.5) * 0.5, pz)
			root.add_child(pmi)

	# Industrial Rusted-Steel Portal Gantry Crane astride the dry concrete pier deck (`0` rock-blob cab!)
	var cw := Color.WHITE
	for lx: float in [-3.4, 3.4]:
		for lz: float in [-3.4, 3.4]:
			var p_foot := Vector3(lx, deck_h + 0.4, lz)
			var p_mid := Vector3(lx * 0.80, deck_h + 6.0, lz * 0.80)
			var p_top := Vector3(lx * 0.58, deck_h + 11.4, lz * 0.58)
			OrganicLoft.build_continuous_limb(root, [p_foot, p_mid, p_top], [0.24, 0.21, 0.18], [cw, cw, cw], steel_mat, 8, 2)
		# Horizontal portal tie-girder & X-brace along Z
		OrganicLoft.build_continuous_limb(
			root, [Vector3(lx * 0.80, deck_h + 6.0, -2.72), Vector3(lx * 0.80, deck_h + 6.0, 2.72)],
			[0.14, 0.14], [cw, cw], steel_mat, 6, 1
		)
	for lz2: float in [-2.72, 2.72]:
		OrganicLoft.build_continuous_limb(
			root, [Vector3(-2.72, deck_h + 6.0, lz2), Vector3(2.72, deck_h + 6.0, lz2)],
			[0.14, 0.14], [cw, cw], steel_mat, 6, 1
		)

	# Portal turntable deck + slewing ring + angular steel machinery house + cantilevered glazed operator cab
	var plat_bm := BoxMesh.new()
	plat_bm.size = Vector3(4.6, 0.48, 4.8)
	var pl_mi := MeshInstance3D.new()
	pl_mi.name = "CranePortalTable"
	pl_mi.mesh = plat_bm
	pl_mi.material_override = steel_mat
	pl_mi.position = Vector3(0.0, deck_h + 11.55, 0.0)
	root.add_child(pl_mi)

	var slew_cyl := CylinderMesh.new()
	slew_cyl.top_radius = 1.65
	slew_cyl.bottom_radius = 1.75
	slew_cyl.height = 0.52
	slew_cyl.radial_segments = 18
	var sl_mi := MeshInstance3D.new()
	sl_mi.name = "CraneSlewingRing"
	sl_mi.mesh = slew_cyl
	sl_mi.material_override = steel_mat
	sl_mi.position = Vector3(0.0, deck_h + 12.0, 0.0)
	root.add_child(sl_mi)

	var house_bm := BoxMesh.new()
	house_bm.size = Vector3(3.1, 2.35, 4.6)
	var hs_mi := MeshInstance3D.new()
	hs_mi.name = "CraneMachineryHouse"
	hs_mi.mesh = house_bm
	hs_mi.material_override = rust_mat
	hs_mi.position = Vector3(0.0, deck_h + 13.38, -0.45)
	root.add_child(hs_mi)

	var c_wt := BoxMesh.new()
	c_wt.size = Vector3(3.3, 1.65, 1.35)
	var cw_mi := MeshInstance3D.new()
	cw_mi.name = "CraneCounterweight"
	cw_mi.mesh = c_wt
	cw_mi.material_override = conc_mat
	cw_mi.position = Vector3(0.0, deck_h + 13.0, -3.1)
	root.add_child(cw_mi)

	var op_bm := BoxMesh.new()
	op_bm.size = Vector3(1.45, 2.05, 1.75)
	var op_mi := MeshInstance3D.new()
	op_mi.name = "CraneOperatorCab"
	op_mi.mesh = op_bm
	op_mi.material_override = steel_mat
	op_mi.position = Vector3(1.15, deck_h + 13.30, 2.35)
	root.add_child(op_mi)

	# Twin-chord lattice jib boom + A-frame mast + twin backstay tie-rods + hanging hook block!
	var jib_tip := Vector3(0.0, deck_h + 22.8, 17.2)
	var a_apex := Vector3(0.0, deck_h + 18.2, 0.2)
	for jx: float in [-0.75, 0.75]:
		OrganicLoft.build_continuous_limb(
			root, [Vector3(jx, deck_h + 12.8, 1.6), jib_tip + Vector3(jx * 0.28, 0.0, 0.0)],
			[0.18, 0.11], [cw, cw], rust_mat, 7, 2
		)
		OrganicLoft.build_continuous_limb(
			root, [Vector3(jx * 1.15, deck_h + 14.3, -0.6), a_apex + Vector3(jx * 0.35, 0.0, 0.0)],
			[0.14, 0.10], [cw, cw], steel_mat, 6, 1
		)
		OrganicLoft.build_continuous_limb(
			root, [a_apex + Vector3(jx * 0.35, 0.0, 0.0), jib_tip + Vector3(jx * 0.28, 0.0, 0.0)],
			[0.055, 0.055], [cw, cw], steel_mat, 6, 1
		)
		OrganicLoft.build_continuous_limb(
			root, [a_apex + Vector3(jx * 0.35, 0.0, 0.0), Vector3(jx * 1.1, deck_h + 13.8, -2.9)],
			[0.06, 0.06], [cw, cw], steel_mat, 6, 1
		)
	# Vertical hoist cable & hook block suspended from jib tip
	OrganicLoft.build_continuous_limb(
		root, [jib_tip, Vector3(jib_tip.x, deck_h + 12.6, jib_tip.z)],
		[0.045, 0.045], [cw, cw], steel_mat, 6, 1
	)
	var hk_bm := BoxMesh.new()
	hk_bm.size = Vector3(0.55, 0.75, 0.42)
	var hk_mi := MeshInstance3D.new()
	hk_mi.name = "CraneHookBlock"
	hk_mi.mesh = hk_bm
	hk_mi.material_override = rust_mat
	hk_mi.position = Vector3(jib_tip.x, deck_h + 12.4, jib_tip.z)
	root.add_child(hk_mi)


static func _build_breached_concrete_dam_monolith(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	conc_mat: Material,
	rust_mat: Material,
	sgn_breach: float
) -> void:
	# Colossal sheared concrete gravity-dam abutment (`26 m` tall battered monolith) bristling with bent rusted steel rebar rods at the fracture face!
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = "BreachedGravityDamAbutment_" + ("W" if sgn_breach < 0.0 else "E")
	root.position = Vector3(cx, gy, cz)
	root.rotation.y = yaw
	parent.add_child(root)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := 26.0
	var p_b0 := Vector3(-24.0, -4.0, -11.0)
	var p_b1 := Vector3(24.0, -4.0, -11.0)
	var p_b2 := Vector3(24.0, -4.0, 11.0)
	var p_b3 := Vector3(-24.0, -4.0, 11.0)
	var p_t0 := Vector3(-24.0, h, -5.5)
	var p_t1 := Vector3(18.0, h, -5.5)
	var p_t2 := Vector3(21.0, h, 5.5)
	var p_t3 := Vector3(-24.0, h, 5.5)
	for quad: Array in [
		[p_t0, p_t1, p_t2, p_t3],
		[p_t0, p_b0, p_b1, p_t1],
		[p_t1, p_b1, p_b2, p_t2],
		[p_t2, p_b2, p_b3, p_t3],
		[p_t3, p_b3, p_b0, p_t0],
	]:
		var q0 := quad[0] as Vector3
		var q1 := quad[1] as Vector3
		var q2 := quad[2] as Vector3
		var q3 := quad[3] as Vector3
		var nrm := ((q1 - q0).cross(q2 - q0)).normalized()
		for vp: Vector3 in [q0, q1, q2, q0, q2, q3]:
			st.set_normal(nrm)
			st.set_uv(Vector2(vp.x + vp.z, vp.y) * 0.16)
			st.add_vertex(vp)
	st.generate_tangents()
	var dmi := MeshInstance3D.new()
	dmi.mesh = st.commit()
	dmi.material_override = conc_mat
	root.add_child(dmi)

	# 16 bent rusted steel rebar rods jutting out of the sheared breach face (`+X`)!
	var cw := Color.WHITE
	for ri: int in range(16):
		var ry := 2.5 + float(ri % 8) * 2.8
		var rz := -4.2 + float(ri / 8) * 8.4 + sin(float(ri) * 1.9) * 1.8
		var pts_rb: Array[Vector3] = [
			Vector3(19.0, ry, rz),
			Vector3(23.5, ry - 0.6 + sin(float(ri)) * 0.8, rz + 0.9),
			Vector3(26.8, ry - 2.1, rz + 1.8),
		]
		var rads_rb: Array[float] = [0.11, 0.09, 0.06]
		var cols_rb: Array[Color] = [cw, cw, cw]
		OrganicLoft.build_continuous_limb(root, pts_rb, rads_rb, cols_rb, rust_mat, 7, 2)


static func build_flora_prototypes(flora_mat: Material) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[Mesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage_mesh(sp, stg, flora_mat))
		protos[sp] = stages
	return protos


static func _build_species_stage_mesh(sp: String, stg: int, mat: Material) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stg]
	var dead_k := 0.42 if stg == 4 else 0.0
	var c_bark := Color(0.32, 0.24, 0.18).lerp(Color(0.40, 0.38, 0.34), dead_k)

	if sp == "hypertree_buttress":
		var h_ht := 15.5 * sc
		var c_can := Color(0.14, 0.38, 0.16).lerp(Color(0.36, 0.34, 0.28), dead_k)
		for bi: int in range(4):
			var ba := float(bi) * TAU / 4.0 + 0.3
			var bd := Vector3(sin(ba), 0.0, cos(ba))
			_add_tube(st, [bd * (1.8 * sc) + Vector3(0.0, -0.35, 0.0), Vector3(0.0, h_ht * 0.28, 0.0)], [0.24 * sc, 0.18 * sc], [c_bark, c_bark], 7)
		_add_tube(st, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, h_ht * 0.88, 0.0)], [0.46 * sc, 0.12 * sc], [c_bark, c_bark], 8)
		for ci: int in range(7):
			var ca := float(ci) * TAU / 7.0
			_add_curved_frond(st, Vector3(0.0, h_ht * 0.88, 0.0), ca, 0.18, 0.24, 3.2 * sc, 1.15 * sc, c_can * 0.85, c_can * 1.18, 5)

	elif sp in ["strand_tamarisk", "saxaul", "poplar"]:
		var h_st := (7.8 if sp == "poplar" else 3.6) * sc
		var c_tl := (Color(0.68, 0.44, 0.48) if sp == "strand_tamarisk" else Color(0.44, 0.52, 0.26)).lerp(Color(0.40, 0.38, 0.32), dead_k)
		_add_tube(st, [Vector3(0.0, -0.25, 0.0), Vector3(0.0, h_st * 0.45, 0.0)], [0.18 * sc, 0.12 * sc], [c_bark, c_bark], 7)
		for br: int in range(4):
			var ba2 := float(br) * TAU / 4.0 + 0.4
			var tip := Vector3(sin(ba2) * 1.15 * sc, h_st * 0.88, cos(ba2) * 1.15 * sc)
			_add_tube(st, [Vector3(0.0, h_st * 0.45, 0.0), tip], [0.09 * sc, 0.03 * sc], [c_bark, c_bark], 6)
			for fi: int in range(5):
				_add_curved_frond(st, tip, float(fi) * TAU / 5.0, 0.22, 0.30, 0.95 * sc, 0.32 * sc, c_tl * 0.86, c_tl * 1.12, 4)

	elif sp in ["hulkvine", "rustfern", "moat_epiphyte", "slag_mustard", "breach_thistle"]:
		var c_base := Color(0.20, 0.40, 0.16).lerp(Color(0.38, 0.35, 0.28), dead_k)
		var c_tip := Color(0.62, 0.32, 0.16) if sp in ["hulkvine", "rustfern"] else (Color(0.76, 0.64, 0.18) if sp == "slag_mustard" else Color(0.58, 0.28, 0.56))
		c_tip = c_tip.lerp(Color(0.42, 0.38, 0.30), dead_k)
		for li: int in range(9):
			var la := float(li) * TAU / 9.0
			_add_curved_frond(st, Vector3(0.0, -0.06, 0.0), la, 0.58, 0.40, 0.95 * sc, 0.18 * sc, c_base, c_tip, 5)

	else:
		# Halophytes, mudcrack herbs & concrete/rivet mosses (`calcitebush`, `siltsedge`, `mudcrack_goosefoot`, `rebar_moss`, `bilge_rush`, `alkali_atriplex`, `rivet_lichen`)
		var cb := Color(0.32, 0.42, 0.28).lerp(Color(0.40, 0.38, 0.32), dead_k)
		var ct := (Color(0.70, 0.68, 0.60) if sp in ["calcitebush", "alkali_atriplex"] else Color(0.46, 0.54, 0.30)).lerp(Color(0.44, 0.40, 0.34), dead_k)
		for gi: int in range(10):
			var ga := float(gi) * TAU / 10.0
			_add_curved_frond(st, Vector3(0.0, -0.05, 0.0), ga, 0.78, 0.38, 0.68 * sc, 0.10 * sc, cb, ct, 4)

	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func build_landforms_wrecks_and_salvage(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	postapoc_kit: Dictionary,
	tents_kit: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "DamBasinsWrecksAndQuays"
	parent.add_child(grp)

	var wrecks_built := 0
	var quays_built := 0
	var dam_stubs := 0
	var buildings_placed := 0
	var camp_anchor := Vector2(-32.0, -24.0)

	if station_id == "port":
		# 2 High-and-Dry Exposed-Piling Concrete Harbor Quays + Gantry Cranes (`0` water!)
		_build_dry_harbor_quay_and_crane(grp, sampler, -42.0, -18.0, 0.12, mats["concrete_slab"] as Material, mats["dark_steel"] as Material, mats["hull_rust"] as Material, 0)
		_build_dry_harbor_quay_and_crane(grp, sampler, 46.0, -22.0, -0.10, mats["concrete_slab"] as Material, mats["dark_steel"] as Material, mats["hull_rust"] as Material, 1)
		quays_built = 2
		avoid_2d.append(Vector3(-42.0, -18.0, 20.0))
		avoid_2d.append(Vector3(46.0, -22.0, 20.0))

		# 3 Heeled Pre-Breach Rusted Steel Working Vessel Hulks stranded on the cracked mud harbor bed (`0` LFS `port-ships.glb`!)
		for w_rec: Array in [
			[-8.0, 8.0, 0.42, 46.0, 0.28, -0.05],
			[24.0, 32.0, -0.65, 34.0, -0.34, 0.06],
			[-56.0, 38.0, 1.15, 29.0, 0.22, 0.04],
		]:
			build_rusted_vessel_hulk(
				grp, sampler, float(w_rec[0]), float(w_rec[1]), float(w_rec[2]), float(w_rec[3]),
				float(w_rec[4]), float(w_rec[5]), mats["hull_rust"] as Material, mats["dark_steel"] as Material,
				mats["flora_vcol"] as Material, true, "PortStrandedVessel_%d" % wrecks_built
			)
			wrecks_built += 1
			avoid_2d.append(Vector3(float(w_rec[0]), float(w_rec[1]), float(w_rec[3]) * 0.45))

		for b_rec: Array in [
			[postapoc_kit, "watchtower#0", -22.0, -44.0, 0.25],
			[tents_kit, "tn-camp-halt#0", -34.0, -52.0, 0.40],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, b_rec[0] as Dictionary, str(b_rec[1]), "DbPortSalvage_%d" % buildings_placed, float(b_rec[2]), float(b_rec[3]), float(b_rec[4]), 1.0, sampler, mats["concrete_slab"] as Material) != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec[2]), float(b_rec[3]), 8.5))
		camp_anchor = Vector2(-26.0, -46.0)

	elif station_id == "graveyard":
		# Twin Sheared Rebar-Bristling Concrete Gravity-Dam Abutments flanking the West Notch Breach Throat (`0` water!)
		_build_breached_concrete_dam_monolith(grp, sampler, -68.0, -34.0, 0.14, mats["concrete_slab"] as Material, mats["hull_rust"] as Material, -1.0)
		_build_breached_concrete_dam_monolith(grp, sampler, 68.0, -34.0, 3.00, mats["concrete_slab"] as Material, mats["hull_rust"] as Material, 1.0)
		dam_stubs = 2
		avoid_2d.append(Vector3(-68.0, -34.0, 26.0))
		avoid_2d.append(Vector3(68.0, -34.0, 26.0))

		# 13 Jammed Rusted Steel Ship Hulks swept into the breach choke-point!
		var rng_w := KRand.Stream.new(0x44424759)
		for wi: int in range(13):
			var wx := -52.0 + float(wi % 4) * 34.0 + (rng_w.next() - 0.5) * 14.0
			var wz := -18.0 + float(wi / 4) * 32.0 + (rng_w.next() - 0.5) * 12.0
			var wlen := 24.0 + 22.0 * rng_w.next()
			var heel := (rng_w.next() - 0.5) * 0.72
			var pitch := (rng_w.next() - 0.5) * 0.22
			build_rusted_vessel_hulk(
				grp, sampler, wx, wz, rng_w.next() * TAU, wlen, heel, pitch,
				mats["hull_rust"] as Material, mats["dark_steel"] as Material, mats["flora_vcol"] as Material,
				(wi % 2 == 0), "BreachJamHulk_%d" % wi
			)
			wrecks_built += 1
			avoid_2d.append(Vector3(wx, wz, wlen * 0.36))

		for bg_rec: Array in [
			[postapoc_kit, "watchtower#0", -44.0, -68.0, 0.30],
			[postapoc_kit, "longhouse#0", -26.0, -74.0, 0.12],
			[postapoc_kit, "barricade#0", -12.0, -62.0, -0.20],
			[tents_kit, "tn-camp-halt#0", -54.0, -78.0, 0.45],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, bg_rec[0] as Dictionary, str(bg_rec[1]), "DbGraveyardSalvage_%d" % buildings_placed, float(bg_rec[2]), float(bg_rec[3]), float(bg_rec[4]), 1.0, sampler, mats["concrete_slab"] as Material) != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(bg_rec[2]), float(bg_rec[3]), 8.5))
		camp_anchor = Vector2(-34.0, -68.0)

	else:
		# `east` (+1,050 m Korona moat recession strandlines): 6 Hulks half-swallowed by hypertrees & lush `hulkvine` rust gardens!
		var east_wrecks := [
			[-18.0, 4.0, 0.52, 42.0, 0.26],
			[28.0, -12.0, -0.85, 36.0, -0.32],
			[-48.0, 34.0, 1.30, 31.0, 0.24],
			[46.0, 38.0, -0.35, 38.0, -0.28],
			[4.0, -48.0, 0.95, 28.0, 0.30],
			[-64.0, -26.0, -1.15, 33.0, -0.22],
		]
		for ew: Array in east_wrecks:
			build_rusted_vessel_hulk(
				grp, sampler, float(ew[0]), float(ew[1]), float(ew[2]), float(ew[3]),
				float(ew[4]), 0.04, mats["hull_rust"] as Material, mats["dark_steel"] as Material,
				mats["flora_vcol"] as Material, true, "EastMoatRustGardenHulk_%d" % wrecks_built
			)
			wrecks_built += 1
			avoid_2d.append(Vector3(float(ew[0]), float(ew[1]), float(ew[3]) * 0.38))

		for be_rec: Array in [
			[postapoc_kit, "longhouse#0", -32.0, -46.0, 0.35],
			[tents_kit, "tn-camp-halt#0", -46.0, -38.0, 0.20],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, be_rec[0] as Dictionary, str(be_rec[1]), "DbEastSalvage_%d" % buildings_placed, float(be_rec[2]), float(be_rec[3]), float(be_rec[4]), 1.0, sampler, mats["concrete_slab"] as Material) != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(be_rec[2]), float(be_rec[3]), 8.5))
		camp_anchor = Vector2(-36.0, -42.0)

	var trade_placed := _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 5.5, camp_anchor.y - 4.5, 6.0))

	return {
		"wrecks_built": wrecks_built,
		"quays_built": quays_built,
		"dam_stubs": dam_stubs,
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
	}


static func _spawn_trade_goods_and_plaque(
	parent: Node3D,
	sampler: RefCounted,
	anchor: Vector2,
	station_id: String,
	mats: Dictionary
) -> int:
	var tx0 := anchor.x + 5.5
	var tz0 := anchor.y - 4.5
	var specs := [
		["pre_breach_hull_plate", Vector2(0.0, 0.0), Vector3(1.25, 0.34, 0.72), "dark_steel"],
		["salvaged_bronze_propellers", Vector2(1.55, 0.20), Vector3(0.88, 0.46, 0.88), "bronze_prop"],
		["rebar_iron_bundles", Vector2(2.90, -0.15), Vector3(1.18, 0.38, 0.56), "hull_rust"],
		["calcite_marl_blocks", Vector2(0.55, 1.35), Vector3(0.92, 0.48, 0.68), "calcite_tufa"],
		["hulkvine_tannin_bales", Vector2(2.10, 1.45), Vector3(0.86, 0.56, 0.70), "concrete_slab"],
	]
	var placed := 0
	for si: int in range(specs.size()):
		var sr: Array = specs[si]
		var off: Vector2 = sr[1]
		var sz: Vector3 = sr[2]
		var px := tx0 + off.x
		var pz := tz0 + off.y
		var py := float(sampler.call("terrain_h", px, pz))
		var mi := MeshInstance3D.new()
		mi.name = "DbTradeCargo_%s" % str(sr[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.09, mats[str(sr[3])] as Material, 5601 + si, 10, 6)
		mi.material_override = mats[str(sr[3])] as Material
		mi.position = Vector3(px, py - 0.06, pz)
		mi.set_meta("trade_good", str(sr[0]))
		parent.add_child(mi)
		placed += 1

	var sx := tx0 - 1.35
	var sz_p := tz0 + 0.60
	var sy := float(sampler.call("terrain_h", sx, sz_p))
	var stele := MeshInstance3D.new()
	stele.name = "DbKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.78, 1.65, 0.34), 0.07, mats["concrete_slab"] as Material, 5699, 10, 8)
	stele.position = Vector3(sx, sy - 0.08, sz_p)
	parent.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "DbKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.54, 0.36)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat("dambasin " + station_id)
	pq.position = Vector3(sx, sy + 0.90, sz_p + 0.21)
	parent.add_child(pq)
	return placed


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "DamBasins5StageFlora"
	parent.add_child(grp)

	var weights: Dictionary = {}
	match station_id:
		"port":
			weights = {
				"hulkvine": 115, "rustfern": 95, "calcitebush": 130, "siltsedge": 145,
				"mudcrack_goosefoot": 135, "rebar_moss": 95, "strand_tamarisk": 55,
				"alkali_atriplex": 120, "rivet_lichen": 85, "saxaul": 45,
			}
		"graveyard":
			weights = {
				"hulkvine": 135, "rustfern": 110, "rebar_moss": 125, "slag_mustard": 115,
				"breach_thistle": 125, "calcitebush": 95, "siltsedge": 110, "rivet_lichen": 105,
				"strand_tamarisk": 45, "poplar": 35,
			}
		_:
			weights = {
				"hypertree_buttress": 58, "hulkvine": 185, "rustfern": 165, "moat_epiphyte": 145,
				"bilge_rush": 140, "rebar_moss": 130, "siltsedge": 135, "poplar": 45, "strand_tamarisk": 50,
			}

	var rng := KRand.Stream.new(0x4442464C + station_id.hash())
	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var species_present := 0

	for sp: String in weights.keys():
		var target_n := int(weights[sp])
		var stages: Array = protos[sp]
		var is_tree := TREE_SPECIES.has(sp)
		var bucket_xforms: Array = [[], [], [], [], []]

		for _try_i: int in range(target_n * 7):
			var cur_cnt := 0
			for b_arr: Array in bucket_xforms:
				cur_cnt += b_arr.size()
			if cur_cnt >= target_n:
				break
			var px := (rng.next() * 2.0 - 1.0) * 245.0
			var pz := (rng.next() * 2.0 - 1.0) * 245.0
			var py := float(sampler.call("terrain_h", px, pz))
			if float(sampler.call("water_h", px, pz)) > py - 0.12:
				continue
			var hit_avoid := false
			for av: Vector3 in avoid_2d:
				if Vector2(px - av.x, pz - av.y).length() < av.z * 0.72:
					hit_avoid = true
					break
			if hit_avoid:
				continue
			var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
			if nrm.y < (0.72 if is_tree else 0.56):
				continue

			var r_st := rng.next()
			var stg := 3
			if r_st < 0.14:
				stg = 0
			elif r_st < 0.34:
				stg = 1
			elif r_st < 0.60:
				stg = 2
			elif r_st < 0.88:
				stg = 3
			else:
				stg = 4
			var xf := _grounded_xform(px, py - 0.04, pz, nrm, rng.next() * TAU, 0.86 + 0.32 * rng.next(), 0.18 if is_tree else 0.58)
			(bucket_xforms[stg] as Array).append(xf)

		var sp_cnt := 0
		for stg_i: int in range(5):
			var arr: Array = bucket_xforms[stg_i]
			if arr.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = stages[stg_i] as Mesh
			mm.instance_count = arr.size()
			for ii: int in range(arr.size()):
				mm.set_instance_transform(ii, arr[ii] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "DbFlora_%s_s%d" % [sp, stg_i]
			mmi.multimesh = mm
			mmi.set_meta("species", sp)
			mmi.set_meta("growth_stage", stg_i)
			grp.add_child(mmi)
			stage_totals[stg_i] += arr.size()
			sp_cnt += arr.size()
		if sp_cnt > 0:
			species_present += 1
			total_flora += sp_cnt

	return {
		"total_flora": total_flora,
		"species_present": species_present,
		"stage_totals": stage_totals,
	}
