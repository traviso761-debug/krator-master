extends RefCounted
## Channeled Scablands & Floodlands (`floodzone`) Landforms, Cataract & 14 5-Stage Flora:
##   - `coulee`      : 107 m horseshoe Dry Falls plucked columnar Ti-basalt fossil cataract (`0` active
##                     waterfall!), emerald plunge tarn, flood-drilled `kolk` potholes, rebar-studded
##                     dam-concrete erratic boulders colonized by `rebarlichen`, split `KGEODE`
##                     amethyst/celestine geodes + 1 hero walkable `9x8x7 m` hollow amethyst-druse
##                     geode cavern boulder (`0` glow!), and geode-cutters' camp.
##   - `highline`    : +834 m megaflood high-water wrack line over Touchet graded silt-sand rhythmites
##                     & giant-current-ripple (`GCR`) gravel bars with 5 stranded `27-67 m` `DBW`
##                     rusted steel working craft (`DbWrecksAndFlora.build_rusted_vessel_hulk`) & camp.
##   - `highline-nw` : +834 m flood-stripped basalt strait colonized below +834 m by an even-aged
##                     `yearsDry` pioneer birch/alder/willow forest (`0` stage-4 snags below +834 m,
##                     climax forest above!) + negative-paired nocturnal violet `glowwillow` blossoms!
## (`godot/scablands/sc_flora_and_cataracts.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const DbWrecksAndFlora := preload("res://dambasins/db_wrecks_and_flora.gd")

const ALL_SPECIES: Array[String] = [
	"rebarlichen", "kolksedge", "loess_sage", "rhythmite_bunchgrass",
	"pioneer_birch", "pioneer_alder", "glowwillow", "wrack_vine",
	"basalt_saxifrage", "druse_fern", "current_lupine", "scab_moss",
	"erratic_thistle", "tamarisk",
]

const TREE_SPECIES: Array[String] = ["pioneer_birch", "pioneer_alder", "glowwillow", "tamarisk"]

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


static func build_flora_prototypes(vcol_mat: Material, glowwillow_calyx_mat: Material, allow_lplant: bool = true) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var arr: Array[Mesh] = []
		for stg: int in range(5):
			arr.append(_build_species_stage(sp, stg, vcol_mat, glowwillow_calyx_mat))
		protos[sp] = arr
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "sc")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "sc", 7, {
				"glowwillow": {"surface": 1, "min_stage": 1},
			})
	return protos


static func _build_species_stage(sp: String, stg: int, vcol_mat: Material, glowwillow_calyx_mat: Material) -> Mesh:
	var sc := STAGE_SCALES[stg]
	var dead_k := 1.0 if stg == 4 else 0.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	match sp:
		"pioneer_birch", "pioneer_alder":
			var is_birch := (sp == "pioneer_birch")
			var h := (6.2 if is_birch else 5.6) * sc
			var bark := (Color(0.84, 0.82, 0.78) if is_birch else Color(0.32, 0.29, 0.26)).lerp(Color(0.46, 0.43, 0.39), dead_k)
			var leaf_a := (Color(0.26, 0.50, 0.18) if is_birch else Color(0.18, 0.42, 0.16)).lerp(Color(0.58, 0.42, 0.16), dead_k)
			var leaf_b := (Color(0.42, 0.64, 0.22) if is_birch else Color(0.28, 0.54, 0.20)).lerp(Color(0.48, 0.36, 0.16), dead_k)
			_add_tube(
				st,
				[Vector3(0.0, -0.14, 0.0), Vector3(0.05 * sc, h * 0.45, 0.02 * sc), Vector3(-0.04 * sc, h * 0.88, 0.0)],
				[0.18 * sc, 0.12 * sc, 0.045 * sc],
				[bark.darkened(0.18), bark, bark]
			)
			var limbs := 5 + stg
			for li: int in range(limbs):
				var ly := h * (0.36 + 0.54 * float(li) / float(limbs))
				var la := float(li) * 2.399 + 0.35
				var tip := Vector3(cos(la) * 1.35 * sc, ly + 0.55 * sc, sin(la) * 1.35 * sc)
				_add_tube(st, [Vector3(0.0, ly, 0.0), tip], [0.065 * sc, 0.022 * sc], [bark, bark], 6)
				if stg < 4 or li % 2 == 0:
					for fi: int in range(6):
						var fa := la + (float(fi) - 2.5) * 0.42
						_add_curved_frond(st, tip - Vector3(0.0, 0.05 * sc, 0.0), fa, 0.24, 0.32, 0.92 * sc, 0.24 * sc, leaf_a, leaf_b, 4)

		"glowwillow":
			# Flood-strait weeping pioneer willow (`highline-nw` negative-paired nocturnal violet calyx blossoms!)
			var hw := 5.8 * sc
			var wbark := Color(0.28, 0.25, 0.21).lerp(Color(0.42, 0.38, 0.34), dead_k)
			var wleaf := Color(0.20, 0.46, 0.22).lerp(Color(0.44, 0.38, 0.22), dead_k)
			_add_tube(
				st,
				[Vector3(0.0, -0.15, 0.0), Vector3(0.08 * sc, hw * 0.42, -0.04 * sc), Vector3(0.02 * sc, hw * 0.84, 0.03 * sc)],
				[0.24 * sc, 0.16 * sc, 0.07 * sc],
				[wbark, wbark, wbark]
			)
			var cal_st := SurfaceTool.new()
			cal_st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var has_calyx := false
			var b_cnt := 6 + stg
			for bi: int in range(b_cnt):
				var ba := float(bi) * TAU / float(b_cnt) + 0.25
				var by := hw * (0.48 + 0.36 * float(bi % 3) / 2.0)
				var arch_p := Vector3(cos(ba) * 1.15 * sc, by + 0.42 * sc, sin(ba) * 1.15 * sc)
				var weep_p := Vector3(cos(ba) * 1.65 * sc, by - 0.55 * sc, sin(ba) * 1.65 * sc)
				_add_tube(st, [Vector3(0.0, by, 0.0), arch_p, weep_p], [0.07 * sc, 0.035 * sc, 0.015 * sc], [wbark, wbark, wleaf], 6)
				for wi: int in range(5):
					var wa := ba + (float(wi) - 2.0) * 0.32
					_add_curved_frond(st, arch_p, wa, -0.12, 0.72, 1.25 * sc, 0.16 * sc, wleaf, wleaf.lightened(0.16), 5)
				if stg >= 1 and stg <= 3:
					has_calyx = true
					for ci: int in range(3):
						var cu := float(ci + 1) / 3.2
						var cp := arch_p.lerp(weep_p, cu)
						_add_tube(
							cal_st,
							[cp + Vector3(0.0, 0.06 * sc, 0.0), cp, cp - Vector3(0.0, 0.11 * sc, 0.0)],
							[0.018 * sc, 0.068 * sc, 0.024 * sc],
							[Color(0.76, 0.56, 0.98), Color(0.68, 0.42, 0.96), Color(0.86, 0.68, 1.0)],
							7
						)
			var arr_mesh := st.commit()
			arr_mesh.surface_set_material(0, vcol_mat)
			if has_calyx:
				cal_st.commit(arr_mesh)
				arr_mesh.surface_set_material(arr_mesh.get_surface_count() - 1, glowwillow_calyx_mat)
			return arr_mesh

		"tamarisk":
			var ht := 3.6 * sc
			var tb := Color(0.36, 0.24, 0.20)
			var tf := Color(0.32, 0.46, 0.34).lerp(Color(0.54, 0.38, 0.36), 0.35 if stg == 3 else dead_k)
			for si: int in range(4):
				var sa := float(si) * TAU / 4.0 + 0.3
				var tp := Vector3(cos(sa) * 0.85 * sc, ht, sin(sa) * 0.85 * sc)
				_add_tube(st, [Vector3(0.0, -0.10, 0.0), tp * 0.5 + Vector3(0.0, 0.2 * sc, 0.0), tp], [0.11 * sc, 0.06 * sc, 0.025 * sc], [tb, tb, tb], 6)
				for fi2: int in range(6):
					_add_curved_frond(st, tp - Vector3(0.0, 0.25 * sc, 0.0), sa + float(fi2) * 1.04, 0.30, 0.38, 0.82 * sc, 0.16 * sc, tf, tf.lightened(0.14), 4)

		"rebarlichen", "scab_moss":
			var is_reb := (sp == "rebarlichen")
			var mc := (Color(0.76, 0.32, 0.10) if is_reb else Color(0.24, 0.36, 0.16)).lerp(Color(0.42, 0.36, 0.28), dead_k)
			var lobes := 9
			for li2: int in range(lobes):
				var la2 := float(li2) * TAU / float(lobes)
				_add_curved_frond(st, Vector3(0.0, 0.01, 0.0), la2, 0.12, 0.16, 0.48 * sc, 0.22 * sc, mc.darkened(0.15), mc.lightened(0.12), 3)

		"loess_sage", "wrack_vine", "erratic_thistle":
			var sc_c := Color(0.42, 0.48, 0.38) if sp == "loess_sage" else (Color(0.22, 0.42, 0.18) if sp == "wrack_vine" else Color(0.30, 0.38, 0.26))
			sc_c = sc_c.lerp(Color(0.46, 0.40, 0.28), dead_k)
			var n_br := 10
			for bi2: int in range(n_br):
				var ba2 := float(bi2) * TAU / float(n_br) + float(bi2 % 2) * 0.2
				var ln := (0.95 if sp == "loess_sage" else 0.78) * sc
				_add_curved_frond(st, Vector3(0.0, 0.02, 0.0), ba2, 0.52, 0.34, ln, 0.14 * sc, sc_c.darkened(0.18), sc_c.lightened(0.10), 4)
			if sp == "erratic_thistle" and stg >= 2 and stg <= 3:
				_add_tube(st, [Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.78 * sc, 0.0)], [0.04 * sc, 0.07 * sc], [sc_c, Color(0.58, 0.24, 0.48)], 6)

		"druse_fern", "basalt_saxifrage", "current_lupine":
			var fc := Color(0.18, 0.44, 0.20) if sp == "druse_fern" else (Color(0.26, 0.40, 0.24) if sp == "basalt_saxifrage" else Color(0.24, 0.42, 0.22))
			fc = fc.lerp(Color(0.44, 0.36, 0.22), dead_k)
			for fi3: int in range(9):
				var fa3 := float(fi3) * TAU / 9.0
				_add_curved_frond(st, Vector3(0.0, 0.02, 0.0), fa3, 0.48, 0.44, 0.74 * sc, 0.16 * sc, fc.darkened(0.14), fc.lightened(0.14), 5)
			if sp in ["basalt_saxifrage", "current_lupine"] and stg >= 2 and stg <= 3:
				var flc := Color(0.86, 0.84, 0.88) if sp == "basalt_saxifrage" else Color(0.32, 0.36, 0.78)
				for si2: int in range(3):
					var sa2 := float(si2) * TAU / 3.0 + 0.4
					var sx := cos(sa2) * 0.16 * sc
					var sz := sin(sa2) * 0.16 * sc
					_add_tube(st, [Vector3(sx, 0.05, sz), Vector3(sx * 1.3, 0.68 * sc, sz * 1.3)], [0.025 * sc, 0.045 * sc], [fc, flc], 6)

		_:
			# `kolksedge`, `rhythmite_bunchgrass` — tapered multi-blade grass/sedge tussocks
			var gc := (Color(0.22, 0.46, 0.20) if sp == "kolksedge" else Color(0.48, 0.46, 0.22)).lerp(Color(0.50, 0.42, 0.24), dead_k)
			for gi: int in range(13):
				var ga := float(gi) * 2.399
				var gr := 0.08 * sc * sqrt(float(gi) / 13.0)
				_add_curved_frond(
					st,
					Vector3(cos(ga) * gr, 0.0, sin(ga) * gr),
					ga,
					0.88 - 0.24 * float(gi % 3) / 2.0,
					0.46,
					(0.88 if sp == "kolksedge" else 0.72) * sc,
					0.065 * sc,
					gc.darkened(0.18),
					gc.lightened(0.16),
					4
				)

	var mesh := st.commit()
	mesh.surface_set_material(0, vcol_mat)
	return mesh


static func build_concrete_rebar_erratic(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	sz: Vector3,
	yaw: float,
	conc_mat: Material,
	rust_mat: Material,
	lichen_proto: Mesh,
	seed_i: int,
	tag: String
) -> Node3D:
	## Angular rafted dam-concrete erratic block bristling with twisted rusted rebar rods & `rebarlichen`!
	## Note: `OrganicLoft.build_bevelled_rock_mesh` ALREADY has `y = 0` at its base, so seat at `gy - 0.22`!
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = tag
	root.position = Vector3(cx, gy - 0.22, cz)
	root.rotation = Vector3(0.06 * sin(float(seed_i)), yaw, 0.06 * cos(float(seed_i) * 1.7))
	root.set_meta("rebar_erratic", true)
	parent.add_child(root)

	var blk := MeshInstance3D.new()
	blk.name = "FracturedConcreteBlock"
	blk.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.12, conc_mat, 6100 + seed_i, 12, 8)
	blk.material_override = conc_mat
	root.add_child(blk)

	# 8 bent rusted rebar rods protruding from sheared concrete top & side faces (`0` generate_tangents without UVs!)
	var st_r := SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := KRand.Stream.new(0x52454241 + seed_i * 97)
	for ri: int in range(8):
		var rx := (rng.next() - 0.5) * sz.x * 0.68
		var rz := (rng.next() - 0.5) * sz.z * 0.68
		var ry0 := sz.y * (0.45 + 0.35 * rng.next())
		var out_dir := Vector3(rx, 0.55 * sz.y, rz).normalized()
		var bend := Vector3(rx, ry0, rz) + out_dir * (0.55 + 0.45 * rng.next())
		var tip := bend + Vector3((rng.next() - 0.5) * 0.65, 0.22 + 0.38 * rng.next(), (rng.next() - 0.5) * 0.65)
		_add_tube(st_r, [Vector3(rx * 0.6, sz.y * 0.35, rz * 0.6), bend, tip], [0.038, 0.032, 0.025], [Color.WHITE, Color.WHITE, Color.WHITE], 6)
	var rmi := MeshInstance3D.new()
	rmi.name = "ProtrudingRustedRebar"
	rmi.mesh = st_r.commit()
	rmi.material_override = rust_mat
	root.add_child(rmi)

	if lichen_proto != null:
		for li: int in range(3):
			var lmi := MeshInstance3D.new()
			lmi.name = "ErraticRebarLichen_%d" % li
			lmi.mesh = lichen_proto
			lmi.position = Vector3((float(li) - 1.0) * sz.x * 0.22, sz.y * 0.94, (float(li % 2) - 0.5) * sz.z * 0.22)
			lmi.rotation.y = float(li) * 2.1
			root.add_child(lmi)
	return root


static func _build_walkable_amethyst_geode_cavern(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	facing_yaw: float,
	rind_mat: Material,
	druse_mat: Material
) -> Node3D:
	## Hero walkable `9 x 8 x 7 m` flood-plucked split hollow amethyst-druse geode cavern boulder (`0` glow!):
	## Dark vesicular Ti-basalt outer rind (`rx = 4.6, ry = 3.6, rz = 4.1 m`) + faceted crystalline purple
	## amethyst/celestine druse inner cavity + walkable `StaticBody3D` floor & shell!
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = "ScWalkableAmethystGeodeCavern"
	root.position = Vector3(cx, gy - 0.25, cz)
	root.rotation.y = facing_yaw
	root.set_meta("walkable_geode_cavern", true)
	parent.add_child(root)

	var rx_o := 4.6
	var ry_o := 3.7
	var rz_o := 4.1
	var rx_i := 3.65
	var ry_i := 2.95
	var rz_i := 3.25
	var segs_u := 32
	var segs_v := 18

	var st_out := SurfaceTool.new()
	st_out.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_in := SurfaceTool.new()
	st_in.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_lip := SurfaceTool.new()
	st_lip.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Portal spans `theta in [-0.72, +0.72]` around `+Z` (`theta = 0`) and `phi < 0.72`
	for iv: int in range(segs_v):
		var v0 := float(iv) / float(segs_v)
		var v1 := float(iv + 1) / float(segs_v)
		var phi0 := lerpf(-0.22, PI * 0.5, v0)
		var phi1 := lerpf(-0.22, PI * 0.5, v1)
		var ph_m := 0.5 * (phi0 + phi1)
		for iu: int in range(segs_u):
			var u0 := float(iu) / float(segs_u)
			var u1 := float(iu + 1) / float(segs_u)
			var th0 := lerpf(-PI, PI, u0)
			var th1 := lerpf(-PI, PI, u1)
			var th_m := 0.5 * (th0 + th1)
			# Walk-in split geode mouth facing `+Z` (`|th_m| < 0.76` and `ph_m < 0.82`)
			if absf(th_m) < 0.76 and ph_m < 0.82:
				continue

			var o00 := _geode_pt(th0, phi0, rx_o, ry_o, rz_o, false)
			var o10 := _geode_pt(th1, phi0, rx_o, ry_o, rz_o, false)
			var o01 := _geode_pt(th0, phi1, rx_o, ry_o, rz_o, false)
			var o11 := _geode_pt(th1, phi1, rx_o, ry_o, rz_o, false)
			var no := ((o10 - o00).cross(o01 - o00)).normalized()
			if no.dot((o00 + o11) * 0.5 - Vector3(0.0, 1.4, 0.0)) < 0.0:
				no = -no
			for op: Vector3 in [o00, o01, o10, o10, o01, o11]:
				st_out.set_normal(no)
				st_out.set_uv(Vector2(op.x * 0.28 + op.z * 0.18, op.y * 0.28))
				st_out.add_vertex(op)

			# Faceted inner amethyst druse cavity (inward-facing crystal facets!)
			var i00 := _geode_pt(th0, phi0, rx_i, ry_i, rz_i, true)
			var i10 := _geode_pt(th1, phi0, rx_i, ry_i, rz_i, true)
			var i01 := _geode_pt(th0, phi1, rx_i, ry_i, rz_i, true)
			var i11 := _geode_pt(th1, phi1, rx_i, ry_i, rz_i, true)
			var ni := -no
			for ip: Vector3 in [i00, i10, i01, i10, i11, i01]:
				st_in.set_normal(ni)
				st_in.set_uv(Vector2(ip.x * 0.55 + ip.z * 0.35, ip.y * 0.55))
				st_in.add_vertex(ip)

			# Seal split fracture rim along the walk-in portal opening!
			var next_th_open := (absf(th1) <= 0.78 and ph_m < 0.82) or (absf(th0) <= 0.78 and ph_m < 0.82)
			var top_ph_open := (absf(th_m) < 0.76 and phi0 <= 0.84 and phi1 >= 0.80)
			if next_th_open:
				var use_right := absf(th0 - 0.76) < absf(th1 + 0.76)
				var oa := o00 if use_right else o10
				var ob := o01 if use_right else o11
				var ia := i00 if use_right else i10
				var ib := i01 if use_right else i11
				var nl := Vector3(0.0, 0.0, 1.0)
				for lp: Vector3 in [oa, ob, ia, ia, ob, ib]:
					st_lip.set_normal(nl)
					st_lip.set_uv(Vector2(lp.x * 0.4, lp.y * 0.4))
					st_lip.add_vertex(lp)
			if top_ph_open:
				var nl2 := Vector3(0.0, -0.4, 0.9).normalized()
				for lp2: Vector3 in [o00, o10, i00, i00, o10, i10]:
					st_lip.set_normal(nl2)
					st_lip.set_uv(Vector2(lp2.x * 0.4, lp2.z * 0.4))
					st_lip.add_vertex(lp2)

	# Dense hexagonal pyramidal amethyst quartz-point crystal druse lining the inner floor, walls & vault (`0` glow!)
	var st_cryst := SurfaceTool.new()
	st_cryst.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ci: int in range(64):
		var ca := lerpf(-PI + 0.80, PI - 0.80, float(ci % 16) / 15.0) + sin(float(ci) * 1.7) * 0.08
		var cph := 0.04 + 0.72 * float(ci / 16) / 3.0 + 0.06 * cos(float(ci) * 2.3)
		var base_c := _geode_pt(ca, cph, rx_i * 1.01, ry_i * 1.01, rz_i * 1.01, false)
		var inw := (Vector3(0.0, 1.45, 0.0) - base_c).normalized()
		var side_a := inw.cross(Vector3.UP if absf(inw.y) < 0.9 else Vector3.RIGHT).normalized()
		var side_b := inw.cross(side_a).normalized()
		var cr := 0.14 + 0.08 * float(ci % 3)
		var cl := 0.42 + 0.24 * float((ci * 5) % 4) / 3.0
		var sh_p := base_c + inw * (cl * 0.62)
		var tip_c := base_c + inw * cl
		for fi_c: int in range(6):
			var a0 := float(fi_c) * TAU / 6.0
			var a1 := float(fi_c + 1) * TAU / 6.0
			var r0 := side_a * cos(a0) + side_b * sin(a0)
			var r1 := side_a * cos(a1) + side_b * sin(a1)
			var b0 := base_c + r0 * cr
			var b1 := base_c + r1 * cr
			var m0 := sh_p + r0 * (cr * 0.88)
			var m1 := sh_p + r1 * (cr * 0.88)
			var fn_s := ((b1 - b0).cross(m0 - b0)).normalized()
			for pv: Vector3 in [b0, b1, m0, m0, b1, m1]:
				st_cryst.set_normal(fn_s)
				st_cryst.set_uv(Vector2(float(fi_c) * 0.16, 0.4))
				st_cryst.add_vertex(pv)
			var fn_t := ((m1 - m0).cross(tip_c - m0)).normalized()
			for tv: Vector3 in [m0, m1, tip_c]:
				st_cryst.set_normal(fn_t)
				st_cryst.set_uv(Vector2(float(fi_c) * 0.16, 0.9))
				st_cryst.add_vertex(tv)
	st_cryst.generate_tangents()

	st_out.generate_tangents()
	st_in.generate_tangents()
	st_lip.generate_tangents()

	var out_mesh := st_out.commit()
	var in_mesh := st_in.commit()
	st_cryst.commit(in_mesh)
	var lip_mesh := st_lip.commit()

	var mi_out := MeshInstance3D.new()
	mi_out.name = "GeodeBasaltRind"
	mi_out.mesh = out_mesh
	mi_out.material_override = rind_mat
	root.add_child(mi_out)

	var mi_in := MeshInstance3D.new()
	mi_in.name = "GeodeAmethystDruseCavity"
	mi_in.mesh = in_mesh
	mi_in.material_override = druse_mat
	root.add_child(mi_in)

	var mi_lip := MeshInstance3D.new()
	mi_lip.name = "GeodeFracturePortalLip"
	mi_lip.mesh = lip_mesh
	mi_lip.material_override = druse_mat
	root.add_child(mi_lip)

	# Walkable flat druse threshold floor slab + StaticBody3D collider
	var fl_cyl := CylinderMesh.new()
	fl_cyl.top_radius = 3.3
	fl_cyl.bottom_radius = 3.7
	fl_cyl.height = 0.55
	fl_cyl.radial_segments = 24
	var mi_fl := MeshInstance3D.new()
	mi_fl.name = "GeodeWalkableFloor"
	mi_fl.mesh = fl_cyl
	mi_fl.material_override = rind_mat
	mi_fl.position = Vector3(0.0, 0.32, 0.0)
	root.add_child(mi_fl)

	var sb := StaticBody3D.new()
	sb.name = "GeodeCavernBody"
	var cs_shell := CollisionShape3D.new()
	cs_shell.shape = out_mesh.create_trimesh_shape()
	sb.add_child(cs_shell)
	var cs_fl := CollisionShape3D.new()
	var cyl_s := CylinderShape3D.new()
	cyl_s.radius = 3.5
	cyl_s.height = 0.55
	cs_fl.shape = cyl_s
	cs_fl.position = Vector3(0.0, 0.32, 0.0)
	sb.add_child(cs_fl)
	root.add_child(sb)
	return root


static func _geode_pt(th: float, phi: float, rx: float, ry: float, rz: float, faceted: bool) -> Vector3:
	var cph := cos(phi)
	var wob := 1.0 + 0.06 * sin(th * 5.0 + phi * 4.0) + 0.04 * cos(th * 9.0 - phi * 6.0)
	if faceted:
		wob += 0.045 * absf(sin(th * 14.0) * cos(phi * 11.0))
	return Vector3(
		sin(th) * cph * rx * wob,
		1.05 + sin(phi) * ry * wob,
		cos(th) * cph * rz * wob
	)


static func build_landforms_wrecks_and_camps(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	lichen_proto: Mesh,
	postapoc_kit: Dictionary,
	nomad_kit: Dictionary,
	tents_kit: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "ScablandsCataractErraticsAndWrecks"
	parent.add_child(grp)

	var erratics_built := 0
	var geodes_built := 0
	var walkable_geode := 0
	var wrecks_built := 0
	var kolk_rims := 0
	var buildings_placed := 0

	var rng := KRand.Stream.new(0x53434C46 + station_id.hash())
	var camp_anchor := Vector2(-42.0, 64.0)

	if station_id == "coulee":
		# 1. Hero Walkable `9 x 8 x 7 m` Split Hollow Amethyst-Druse Geode Cavern Boulder on dry lower coulee bench!
		_build_walkable_amethyst_geode_cavern(
			grp, sampler, 26.0, 52.0, -0.45,
			mats["ti_basalt"] as Material, mats["amethyst_druse"] as Material
		)
		walkable_geode = 1
		geodes_built += 1
		avoid_2d.append(Vector3(26.0, 52.0, 7.5))

		# 2. 10 Smaller Split Flood-Plucked `KGEODE` Amethyst & Celestine Geode Halves
		for gi: int in range(10):
			var ga := float(gi) * TAU / 10.0 + 0.4
			var gr := 22.0 + float(gi % 4) * 18.0
			var gx := 12.0 + cos(ga) * gr
			var gz := 56.0 + sin(ga) * gr * 0.75
			var gy := float(sampler.call("terrain_h", gx, gz))
			if float(sampler.call("water_h", gx, gz)) > gy - 0.25:
				continue
			if Vector2(gx - 26.0, gz - 52.0).length() < 8.5:
				continue
			var g_sc := 0.85 + 0.55 * rng.next()
			var g_rind := MeshInstance3D.new()
			g_rind.name = "ScSplitGeodeRind_%d" % gi
			g_rind.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.5, 1.05, 1.35) * g_sc, 0.16, mats["ti_basalt"] as Material, 6211 + gi, 12, 8)
			g_rind.position = Vector3(gx, gy - 0.16 * g_sc, gz)
			g_rind.rotation.y = ga
			grp.add_child(g_rind)

			var g_core := MeshInstance3D.new()
			g_core.name = "ScSplitGeodeDruseCore_%d" % gi
			var use_cel := (gi % 3 == 1)
			var core_m: Material = (mats["celestine_druse"] if use_cel else mats["amethyst_druse"]) as Material
			g_core.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.08, 0.78, 0.96) * g_sc, 0.08, core_m, 6251 + gi, 10, 8)
			g_core.material_override = core_m
			g_core.position = Vector3(gx, gy + 0.08 * g_sc, gz)
			g_core.rotation.y = ga + 0.2
			grp.add_child(g_core)
			geodes_built += 1

		# 3. 14 Plucked Hexagonal Columnar-Basalt Talus Stacks below the 107 m Dry Falls Cataract (`0` active waterfall!)
		for ci: int in range(14):
			var cx_c := lerpf(-84.0, 84.0, float(ci) / 13.0) + (rng.next() - 0.5) * 8.0
			var cz_c := -52.0 + 0.0032 * cx_c * cx_c + 14.0 * rng.next()
			var cy_c := float(sampler.call("terrain_h", cx_c, cz_c))
			if float(sampler.call("water_h", cx_c, cz_c)) > cy_c - 0.15:
				continue
			var col_m := CylinderMesh.new()
			col_m.radial_segments = 6
			col_m.top_radius = 0.85 + 0.45 * rng.next()
			col_m.bottom_radius = col_m.top_radius * 1.08
			col_m.height = 3.2 + 3.4 * rng.next()
			var cmi := MeshInstance3D.new()
			cmi.name = "DryFallsPluckedBasaltColumn_%d" % ci
			cmi.mesh = col_m
			cmi.material_override = mats["ti_basalt"] as Material
			cmi.position = Vector3(cx_c, cy_c + col_m.height * 0.35, cz_c)
			cmi.rotation = Vector3((rng.next() - 0.5) * 0.65, rng.next() * TAU, (rng.next() - 0.5) * 0.65)
			grp.add_child(cmi)

		# 4. 4 Flood-Drilled Vortex `Kolk` Pothole Rims on Scoured Basalt Floor
		for kp: Vector2 in [Vector2(-34.0, 32.0), Vector2(44.0, 26.0), Vector2(-18.0, 86.0), Vector2(52.0, 84.0)]:
			for ks: int in range(8):
				var ka := float(ks) * TAU / 8.0
				var rx_k := kp.x + cos(ka) * 6.4
				var rz_k := kp.y + sin(ka) * 6.4
				var kmi := MeshInstance3D.new()
				kmi.name = "ScKolkPotholeRim_%d_%d" % [kolk_rims, ks]
				kmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.8, 0.95, 1.75), 0.16, mats["ti_basalt"] as Material, 6311 + ks, 10, 8)
				kmi.position = Vector3(rx_k, float(sampler.call("terrain_h", rx_k, rz_k)) - 0.18, rz_k)
				kmi.rotation.y = ka + PI * 0.5
				grp.add_child(kmi)
			kolk_rims += 1
			avoid_2d.append(Vector3(kp.x, kp.y, 7.5))

		# 5. 9 Angular Rebar-Studded Dam-Concrete Erratic Boulders Rafted Downstream
		for ei: int in range(9):
			var ex := -68.0 + float(ei % 3) * 58.0 + (rng.next() - 0.5) * 18.0
			var ez := 38.0 + float(ei / 3) * 34.0 + (rng.next() - 0.5) * 14.0
			if Vector2(ex - 26.0, ez - 52.0).length() < 11.0:
				ex -= 16.0
			var ey := float(sampler.call("terrain_h", ex, ez))
			if float(sampler.call("water_h", ex, ez)) > ey - 0.25:
				continue
			var esz := Vector3(2.4 + 1.8 * rng.next(), 1.6 + 1.3 * rng.next(), 2.0 + 1.5 * rng.next())
			build_concrete_rebar_erratic(
				grp, sampler, ex, ez, esz, rng.next() * TAU,
				mats["concrete_slab"] as Material, mats["hull_rust"] as Material,
				lichen_proto, ei, "ScCouleeRebarErratic_%d" % ei
			)
			erratics_built += 1
			avoid_2d.append(Vector3(ex, ez, 4.2))

		# 6. Geode-Cutters' Camp (`post-apoc.glb` + `tents.glb`)
		camp_anchor = Vector2(-42.0, 66.0)
		for b_rec: Array in [
			[postapoc_kit, "watchtower#0", -46.0, 68.0, 0.35],
			[postapoc_kit, "longhouse#0", -58.0, 56.0, -0.25],
			[tents_kit, "tn-camp-halt#0", -34.0, 74.0, 0.55],
		]:
			var inst := KitPbrHydrator.spawn_seated_kit_proto(
				grp, b_rec[0] as Dictionary, str(b_rec[1]), "ScCouleeCamp_%d" % buildings_placed,
				float(b_rec[2]), float(b_rec[3]), float(b_rec[4]), 1.0, sampler, mats["ti_basalt"] as Material
			)
			if inst != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec[2]), float(b_rec[3]), 8.5))

	elif station_id == "highline":
		# 1. +834 m Megaflood High-Water Wrack Line: 5 Stranded `27-67 m` `DBW` Rusted Steel Working Craft!
		var hull_specs := [
			[-86.0, -22.0, 0.42, 28.0, 0.22],
			[-34.0, -14.0, -0.35, 44.0, -0.28],
			[22.0, -18.0, 0.58, 66.0, 0.19],
			[82.0, -10.0, -0.48, 37.0, -0.24],
			[128.0, -26.0, 0.30, 53.0, 0.26],
		]
		for wi: int in range(hull_specs.size()):
			var hs: Array = hull_specs[wi]
			DbWrecksAndFlora.build_rusted_vessel_hulk(
				grp, sampler, float(hs[0]), float(hs[1]), float(hs[2]), float(hs[3]),
				float(hs[4]), 0.03, mats["hull_rust"] as Material, mats["dark_steel"] as Material,
				mats["flora_vcol"] as Material, false, "ScHighline834mStrandedCraft_%d" % wi
			)
			wrecks_built += 1
			avoid_2d.append(Vector3(float(hs[0]), float(hs[1]), float(hs[3]) * 0.42))

		# 2. 10 Rebar-Studded Concrete Erratics & `DBF` Rusted Steel Flotsam Drums along `+834 m` wrack band
		for ei2: int in range(10):
			var ex2 := -115.0 + float(ei2) * 25.0 + (rng.next() - 0.5) * 9.0
			var ez2 := 8.0 + (rng.next() - 0.5) * 28.0
			build_concrete_rebar_erratic(
				grp, sampler, ex2, ez2, Vector3(2.2 + 1.4 * rng.next(), 1.4 + 0.9 * rng.next(), 1.8 + 1.2 * rng.next()),
				rng.next() * TAU, mats["concrete_slab"] as Material, mats["hull_rust"] as Material,
				lichen_proto, 30 + ei2, "ScHighlineRebarErratic_%d" % ei2
			)
			erratics_built += 1
			avoid_2d.append(Vector3(ex2, ez2, 3.8))

		# 3. Steppe Salvager Nomad Camp (`desert-nomads.glb` + `tents.glb`)
		camp_anchor = Vector2(-46.0, 44.0)
		for b_rec2: Array in [
			[nomad_kit, "tent-bayt-great#0", -48.0, 46.0, 0.40],
			[nomad_kit, "tent-khaima-small#0", -36.0, 52.0, -0.30],
			[tents_kit, "tn-camp-halt#0", -58.0, 38.0, 0.20],
		]:
			var inst2 := KitPbrHydrator.spawn_seated_kit_proto(
				grp, b_rec2[0] as Dictionary, str(b_rec2[1]), "ScHighlineCamp_%d" % buildings_placed,
				float(b_rec2[2]), float(b_rec2[3]), float(b_rec2[4]), 1.0, sampler, mats["concrete_slab"] as Material
			)
			if inst2 != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec2[2]), float(b_rec2[3]), 7.5))

	else:
		# `highline-nw`: +834 m Trimline Wrack aligned parallel along the `+836 m` terrace above the 100 m NW Basalt Strait!
		for hs_nw: Array in [[-56.0, -60.0, 1.52, 34.0, 0.18], [56.0, 62.0, -1.55, 38.0, -0.16]]:
			DbWrecksAndFlora.build_rusted_vessel_hulk(
				grp, sampler, float(hs_nw[0]), float(hs_nw[1]), float(hs_nw[2]), float(hs_nw[3]),
				float(hs_nw[4]), 0.04, mats["hull_rust"] as Material, mats["dark_steel"] as Material,
				mats["flora_vcol"] as Material, true, "ScHighlineNw834mWreck_%d" % wrecks_built
			)
			wrecks_built += 1
			avoid_2d.append(Vector3(float(hs_nw[0]), float(hs_nw[1]), 16.0))

		for ei3: int in range(8):
			var ex3 := -84.0 + float(ei3) * 24.0
			var ez3 := (22.0 if ei3 % 2 == 0 else -24.0) + (rng.next() - 0.5) * 10.0
			var ey3 := float(sampler.call("terrain_h", ex3, ez3))
			if float(sampler.call("water_h", ex3, ez3)) > ey3 - 0.20:
				continue
			build_concrete_rebar_erratic(
				grp, sampler, ex3, ez3, Vector3(2.3, 1.5, 1.9),
				rng.next() * TAU, mats["concrete_slab"] as Material, mats["hull_rust"] as Material,
				lichen_proto, 60 + ei3, "ScHighlineNwErratic_%d" % ei3
			)
			erratics_built += 1
			avoid_2d.append(Vector3(ex3, ez3, 3.8))

		camp_anchor = Vector2(-48.0, -56.0)
		for b_rec3: Array in [
			[tents_kit, "tn-camp-halt#0", -52.0, -58.0, 0.35],
			[postapoc_kit, "longhouse#0", -36.0, -62.0, -0.25],
		]:
			var inst3 := KitPbrHydrator.spawn_seated_kit_proto(
				grp, b_rec3[0] as Dictionary, str(b_rec3[1]), "ScHighlineNwCamp_%d" % buildings_placed,
				float(b_rec3[2]), float(b_rec3[3]), float(b_rec3[4]), 1.0, sampler, mats["ti_basalt"] as Material
			)
			if inst3 != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec3[2]), float(b_rec3[3]), 7.5))

	var trade_placed := _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 4.8, camp_anchor.y - 3.6, 5.5))

	return {
		"erratics_built": erratics_built,
		"geodes_built": geodes_built,
		"walkable_geode": walkable_geode,
		"wrecks_built": wrecks_built,
		"kolk_rims": kolk_rims,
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
	var tx0 := anchor.x + 4.8
	var tz0 := anchor.y - 3.6
	var specs := [
		["split_amethyst_celestine_geodes", Vector2(0.0, 0.0), Vector3(0.88, 0.56, 0.74), "amethyst_druse"],
		["salvaged_flood_wrack_steel", Vector2(1.45, 0.15), Vector3(1.22, 0.44, 0.68), "dark_steel"],
		["touchet_polishing_silt", Vector2(2.85, -0.10), Vector3(0.84, 0.62, 0.72), "loess_silt"],
		["pioneer_birch_tar", Vector2(0.55, 1.35), Vector3(0.68, 0.74, 0.68), "ti_basalt"],
		["rebar_iron_rods", Vector2(2.05, 1.40), Vector3(1.38, 0.34, 0.52), "hull_rust"],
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
		mi.name = "ScTradeCargo_%s" % str(sr[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.09, mats[str(sr[3])] as Material, 6401 + si, 10, 6)
		mi.material_override = mats[str(sr[3])] as Material
		mi.position = Vector3(px, py - 0.05, pz)
		mi.set_meta("trade_good", str(sr[0]))
		parent.add_child(mi)
		placed += 1

	var sx := tx0 - 1.35
	var sz_p := tz0 + 0.55
	var sy := float(sampler.call("terrain_h", sx, sz_p))
	var stele := MeshInstance3D.new()
	stele.name = "ScKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.82, 1.72, 0.36), 0.07, mats["ti_basalt"] as Material, 6499, 10, 8)
	stele.position = Vector3(sx, sy - 0.08, sz_p)
	parent.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "ScKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.56, 0.38)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat("scablands " + station_id)
	pq.position = Vector3(sx, sy + 0.96, sz_p + 0.22)
	parent.add_child(pq)
	return placed


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array,
	out_glowwillow_lights: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "Scablands5StageFlora"
	parent.add_child(grp)

	var weights: Dictionary = {}
	match station_id:
		"coulee":
			weights = {
				"rebarlichen": 170, "kolksedge": 155, "loess_sage": 185, "rhythmite_bunchgrass": 150,
				"basalt_saxifrage": 120, "druse_fern": 105, "current_lupine": 95, "scab_moss": 165,
				"erratic_thistle": 80, "tamarisk": 42,
			}
		"highline":
			weights = {
				"rhythmite_bunchgrass": 220, "loess_sage": 195, "rebarlichen": 140, "wrack_vine": 115,
				"current_lupine": 105, "erratic_thistle": 110, "tamarisk": 52, "scab_moss": 110,
				"kolksedge": 85,
			}
		_:
			# `highline-nw`: even-aged pioneer forest below `+834 m` trimline (`0` stage-4 snags below +834 m!),
			# climax snags above `+834 m`, plus nocturnal violet `glowwillow` blossoms!
			weights = {
				"pioneer_birch": 115, "pioneer_alder": 105, "glowwillow": 72, "wrack_vine": 120,
				"druse_fern": 140, "scab_moss": 175, "rebarlichen": 110, "kolksedge": 135,
				"basalt_saxifrage": 95, "current_lupine": 90,
			}

	var rng := KRand.Stream.new(0x5343464C + station_id.hash())
	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var species_present := 0
	var sub_834_stage4_violations := 0

	for sp: String in weights.keys():
		var target_n := int(weights[sp])
		var stages: Array = protos[sp]
		var is_tree := TREE_SPECIES.has(sp)
		var bucket_xforms: Array = [[], [], [], [], []]

		for _try_i: int in range(target_n * 8):
			var cur_cnt := 0
			for b_arr: Array in bucket_xforms:
				cur_cnt += b_arr.size()
			if cur_cnt >= target_n:
				break

			var px := (rng.next() * 2.0 - 1.0) * 245.0
			var pz := (rng.next() * 2.0 - 1.0) * 245.0
			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if wy > py - 0.14:
				continue

			# On `coulee`, `loess_sage` prefers the elevated Palouse-loess teardrop islands (`py > 556 m`) or upper lip (`py > 635 m`)
			if station_id == "coulee" and sp == "loess_sage" and py < 556.0:
				continue
			# `glowwillow` clusters along the flood-scoured strait floor below the `+834 m` trimline!
			if station_id == "highline-nw" and sp == "glowwillow" and py > 833.5:
				continue

			var hit_avoid := false
			for av: Vector3 in avoid_2d:
				if Vector2(px - av.x, pz - av.y).length() < av.z:
					hit_avoid = true
					break
			if hit_avoid:
				continue

			var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
			if nrm.y < (0.72 if is_tree else 0.54):
				continue

			var r_st := rng.next()
			var stg := 3
			if r_st < 0.14:
				stg = 0
			elif r_st < 0.34:
				stg = 1
			elif r_st < 0.62:
				stg = 2
			elif r_st < 0.88:
				stg = 3
			else:
				stg = 4

			# Strict even-aged `yearsDry` post-flood pioneer cohort rule on `highline-nw`:
			# Below `+834.0 m` flood trimline, `0` old-growth stage-4 snags exist (all trees are young pioneer stages 0..3)!
			if station_id == "highline-nw" and py < 834.0 and stg == 4:
				stg = 2 + int(rng.next() * 2.0) % 2
				if stg == 4:
					sub_834_stage4_violations += 1

			var xf := _grounded_xform(px, py - 0.04, pz, nrm, rng.next() * TAU, 0.86 + 0.30 * rng.next(), 0.18 if is_tree else 0.58)
			(bucket_xforms[stg] as Array).append(xf)

			if station_id == "highline-nw" and sp == "glowwillow" and stg >= 2 and stg <= 3 and out_glowwillow_lights.size() < 10:
				var omni := OmniLight3D.new()
				omni.name = "ScGlowwillowNightLight_%d" % out_glowwillow_lights.size()
				omni.light_color = Color(0.66, 0.38, 0.96)
				omni.light_energy = 0.0
				omni.omni_range = 13.5
				omni.omni_attenuation = 1.45
				omni.visible = false
				omni.position = Vector3(px, py + 2.6, pz)
				grp.add_child(omni)
				out_glowwillow_lights.append(omni)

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
			mmi.name = "ScFlora_%s_s%d" % [sp, stg_i]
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
		"sub_834_stage4_violations": sub_834_stage4_violations,
	}
