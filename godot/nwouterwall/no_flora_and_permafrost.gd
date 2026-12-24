extends RefCounted
## Godot-Native 5-Stage Fur-Themed & Thule-Package Flora (`18` Species + Poisonous `bearroot`,
## `0` Bioluminescence, 4-Season `autumn`/`winter`/`spring`/`summer` Deciduous Larch/Birch Crown
## Shift), `38 m` Split-Ice-Core `Pingo`, Leng Solar Thermal `snowpotato` Pockets, Granite Tors,
## Hydrated `yeti.glb` Pycrete Capital *Qoold Lheek* & Leng Ruins, 5 Trade Goods & `KScript`
## Plaques (`godot/nwouterwall/no_flora_and_permafrost.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_SPECIES: Array[String] = [
	"furlarch",
	"stonepine",
	"snowbirch",
	"woolwillow",
	"seathorn",
	"plumegrass",
	"furflower",
	"ivanchai",
	"cottongrass",
	"beardlichen",
	"deerlichen",
	"sphagnum",
	"cloudberry",
	"snowball",
	"edelweiss",
	"cushion",
	"sweetroot",
	"goldroot",
]

const TREE_SPECIES: Array[String] = [
	"furlarch",
	"stonepine",
	"snowbirch",
]

const STAGE_SCALES: Array[float] = [0.24, 0.50, 0.80, 1.06, 0.90]


static func _grounded_xform(
	px: float,
	py: float,
	pz: float,
	nrm: Vector3,
	yaw: float,
	sc: float,
	tilt_k: float
) -> Transform3D:
	var up_v := Vector3.UP.lerp(nrm, tilt_k).normalized()
	if up_v.length_squared() < 1e-4:
		up_v = Vector3.UP
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right_v := up_v.cross(fwd)
	if right_v.length_squared() < 1e-5:
		right_v = up_v.cross(Vector3.RIGHT)
	right_v = right_v.normalized()
	var fwd_v := right_v.cross(up_v).normalized()
	var b := Basis(right_v * sc, up_v * sc, fwd_v * sc)
	return Transform3D(b, Vector3(px, py, pz))


static func _add_tube(
	st: SurfaceTool,
	pts: Array,
	rads: Array,
	cols: Array,
	segs: int = 7
) -> void:
	var n := pts.size()
	if n < 2:
		return
	var rings: Array = []
	var nrms: Array = []
	var prev_up := Vector3.RIGHT
	for i: int in range(n):
		var t_dir: Vector3
		if i == 0:
			t_dir = ((pts[1] as Vector3) - (pts[0] as Vector3)).normalized()
		elif i == n - 1:
			t_dir = ((pts[n - 1] as Vector3) - (pts[n - 2] as Vector3)).normalized()
		else:
			t_dir = ((pts[i + 1] as Vector3) - (pts[i - 1] as Vector3)).normalized()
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
			rp.append((pts[i] as Vector3) + nrm * float(rads[i]))
			rn.append(nrm)
		rings.append(rp)
		nrms.append(rn)
	for i2: int in range(n - 1):
		var c0 := cols[i2] as Color
		var c1 := cols[i2 + 1] as Color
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
	segs: int = 4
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
		rows_l.append(cp - side * (w * 0.5))
		rows_c.append(cp + Vector3(0.0, w * 0.14, 0.0))
		rows_r.append(cp + side * (w * 0.5))
		rows_n.append((Vector3.UP - dir_xz * (0.20 - 0.45 * u)).normalized())
		rows_col.append(col_base.lerp(col_tip, u))
	for i2: int in range(segs):
		var c0 := rows_col[i2]
		var c1 := rows_col[i2 + 1]
		var n0 := rows_n[i2]
		var n1 := rows_n[i2 + 1]
		for tri: Array in [
			[rows_l[i2], rows_c[i2], rows_l[i2 + 1], n0, n0, n1, c0, c0, c1],
			[rows_l[i2 + 1], rows_c[i2], rows_c[i2 + 1], n1, n0, n1, c1, c0, c1],
			[rows_c[i2], rows_r[i2], rows_c[i2 + 1], n0, n0, n1, c0, c0, c1],
			[rows_c[i2 + 1], rows_r[i2], rows_r[i2 + 1], n1, n0, n1, c1, c0, c1],
		]:
			for k: int in range(3):
				st.set_color(tri[6 + k] as Color)
				st.set_normal(tri[3 + k] as Vector3)
				st.add_vertex(tri[k] as Vector3)


static func build_flora_prototypes(vcol_mat: Material, deciduous_crown_mat: Material, allow_lplant: bool = true) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[Mesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage(sp, stg, vcol_mat, deciduous_crown_mat))
		protos[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "no")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "no", 7)
	return protos


static func _build_species_stage(
	sp: String,
	stg: int,
	vcol_mat: Material,
	deciduous_crown_mat: Material
) -> Mesh:
	var sc := STAGE_SCALES[stg]
	var dead_k := 0.72 if stg == 4 else 0.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	match sp:
		"furlarch":
			# Fur-barked Dahurian larch (`Larix gmelinii` cousin) with seasonal deciduous crown surface!
			var h := 11.2 * sc
			var bark := Color(0.38, 0.28, 0.21).lerp(Color(0.46, 0.42, 0.38), dead_k)
			_add_tube(
				st,
				[Vector3(0.0, -0.25, 0.0), Vector3(0.05 * sc, h * 0.35, -0.04 * sc), Vector3(-0.03 * sc, h * 0.75, 0.04 * sc), Vector3(0.0, h, 0.0)],
				[0.34 * sc, 0.24 * sc, 0.14 * sc, 0.04 * sc],
				[bark.darkened(0.14), bark, bark, bark.lightened(0.08)],
				8
			)
			var st_cr := SurfaceTool.new()
			st_cr.begin(Mesh.PRIMITIVE_TRIANGLES)
			var has_cr := false
			var tiers := 4 + stg
			for ti: int in range(tiers):
				var ty := h * (0.26 + 0.68 * float(ti) / float(maxi(1, tiers - 1)))
				var tr := (2.25 - 1.45 * float(ti) / float(maxi(1, tiers - 1))) * sc
				for wi: int in range(4):
					var wa := float(wi) * TAU / 4.0 + float(ti) * 0.85
					var tip := Vector3(cos(wa) * tr, ty - 0.14 * sc, sin(wa) * tr)
					_add_tube(st, [Vector3(0.0, ty, 0.0), tip * 0.55 + Vector3(0.0, ty * 0.45 + 0.1 * sc, 0.0), tip], [0.08 * sc, 0.045 * sc, 0.02 * sc], [bark, bark, bark], 6)
					if stg < 4:
						has_cr = true
						for ni: int in range(6):
							var na := wa + (float(ni) - 2.5) * 0.44
							var np := Vector3(0.0, ty, 0.0).lerp(tip, 0.45 + 0.50 * float(ni % 3) / 2.0)
							_add_curved_frond(st_cr, np, na, 0.16, 0.34, 0.78 * sc, 0.24 * sc, Color(0.92, 0.88, 0.80), Color(1.0, 0.96, 0.88), 4)
			var m_larch := st.commit()
			m_larch.surface_set_material(0, vcol_mat)
			if has_cr:
				st_cr.commit(m_larch)
				m_larch.surface_set_material(m_larch.get_surface_count() - 1, deciduous_crown_mat)
			return m_larch

		"stonepine":
			# Evergreen Siberian stone-pine (`Pinus sibirica`) with thick dark blue-green 5-needle whorls!
			var hp := 9.6 * sc
			var pbark := Color(0.32, 0.24, 0.19).lerp(Color(0.44, 0.40, 0.36), dead_k)
			var pneed := Color(0.14, 0.30, 0.20).lerp(Color(0.38, 0.34, 0.26), dead_k)
			_add_tube(
				st,
				[Vector3(0.0, -0.25, 0.0), Vector3(-0.06 * sc, hp * 0.42, 0.05 * sc), Vector3(0.03 * sc, hp * 0.88, -0.02 * sc)],
				[0.36 * sc, 0.24 * sc, 0.08 * sc],
				[pbark, pbark, pbark],
				8
			)
			var pt_n := 4 + mini(stg, 3)
			for ti2: int in range(pt_n):
				var py2 := hp * (0.32 + 0.60 * float(ti2) / float(maxi(1, pt_n - 1)))
				var pr2 := (2.05 - 1.10 * float(ti2) / float(maxi(1, pt_n - 1))) * sc
				for bi: int in range(5):
					var ba := float(bi) * TAU / 5.0 + float(ti2) * 0.72
					var bp := Vector3(cos(ba) * pr2, py2 + 0.16 * sc, sin(ba) * pr2)
					_add_tube(st, [Vector3(0.0, py2, 0.0), bp], [0.09 * sc, 0.03 * sc], [pbark, pbark], 6)
					if stg < 4:
						for fi: int in range(6):
							var fa := ba + float(fi) * TAU / 6.0
							_add_curved_frond(st, bp - Vector3(0.0, 0.05 * sc, 0.0), fa, 0.32, 0.26, 0.74 * sc, 0.26 * sc, pneed.darkened(0.18), pneed.lightened(0.12), 4)

		"snowbirch":
			# Peeling white-barked subarctic birch with season-tinted foliage surface
			var hb := 6.8 * sc
			var bcol := Color(0.84, 0.81, 0.76).lerp(Color(0.56, 0.53, 0.50), dead_k)
			var st_bc := SurfaceTool.new()
			st_bc.begin(Mesh.PRIMITIVE_TRIANGLES)
			var has_bc := false
			for si: int in range(2 + (stg % 2)):
				var sa := float(si) * 2.1 + 0.4
				var lean := Vector3(cos(sa) * 0.52 * sc, hb, sin(sa) * 0.52 * sc)
				_add_tube(st, [Vector3(0.0, -0.20, 0.0), lean * 0.48 + Vector3(0.0, 0.2 * sc, 0.0), lean], [0.18 * sc, 0.11 * sc, 0.035 * sc], [Color(0.28, 0.26, 0.25), bcol, bcol], 7)
				if stg < 4:
					has_bc = true
					for li: int in range(7):
						var la := sa + float(li) * 0.90
						var lp := lean * (0.52 + 0.44 * float(li % 3) / 2.0)
						_add_curved_frond(st_bc, lp, la, 0.22, 0.45, 0.85 * sc, 0.24 * sc, Color(0.90, 0.86, 0.78), Color(1.0, 0.96, 0.86), 4)
			var m_birch := st.commit()
			m_birch.surface_set_material(0, vcol_mat)
			if has_bc:
				st_bc.commit(m_birch)
				m_birch.surface_set_material(m_birch.get_surface_count() - 1, deciduous_crown_mat)
			return m_birch

		"woolwillow", "seathorn":
			var is_sea := (sp == "seathorn")
			var wc := (Color(0.36, 0.44, 0.34) if is_sea else Color(0.52, 0.58, 0.50)).lerp(Color(0.44, 0.40, 0.34), dead_k)
			var sw := Color(0.32, 0.26, 0.20)
			for si2: int in range(6):
				var sa2 := float(si2) * TAU / 6.0 + 0.25
				var tp2 := Vector3(cos(sa2) * 0.95 * sc, (1.55 if is_sea else 1.15) * sc, sin(sa2) * 0.95 * sc)
				_add_tube(st, [Vector3(0.0, -0.08, 0.0), tp2 * 0.55 + Vector3(0.0, 0.18 * sc, 0.0), tp2], [0.06 * sc, 0.038 * sc, 0.018 * sc], [sw, sw, wc], 5)
				for fi2: int in range(5):
					_add_curved_frond(st, tp2 * 0.72, sa2 + (float(fi2) - 2.0) * 0.45, 0.32, 0.28, 0.52 * sc, 0.15 * sc, wc.darkened(0.14), wc.lightened(0.16), 3)
				if is_sea and stg >= 2 and stg <= 3:
					_add_tube(st, [tp2 * 0.65, tp2 * 0.82], [0.055 * sc, 0.050 * sc], [Color(0.86, 0.44, 0.08), Color(0.92, 0.52, 0.12)], 6)

		"snowball":
			# High-fellfield `Saussurea gossipiphora` woolly white fleece column!
			var h_sb := 0.68 * sc
			var wool_a := Color(0.78, 0.76, 0.72).lerp(Color(0.55, 0.52, 0.48), dead_k)
			var wool_b := Color(0.92, 0.91, 0.88).lerp(Color(0.62, 0.60, 0.56), dead_k)
			for ri: int in range(9):
				var ra := float(ri) * TAU / 9.0
				_add_curved_frond(st, Vector3(0.0, 0.02, 0.0), ra, 0.22, 0.18, 0.38 * sc, 0.16 * sc, Color(0.32, 0.40, 0.28), wool_a, 3)
			_add_tube(
				st,
				[Vector3(0.0, -0.04, 0.0), Vector3(0.0, h_sb * 0.45, 0.0), Vector3(0.0, h_sb * 0.86, 0.0), Vector3(0.0, h_sb, 0.0)],
				[0.16 * sc, 0.22 * sc, 0.18 * sc, 0.07 * sc],
				[wool_a, wool_b, wool_b, Color(0.46, 0.32, 0.48) if stg == 3 else wool_a],
				10
			)

		"cottongrass", "ivanchai", "furflower":
			var stm_c := Color(0.26, 0.38, 0.22).lerp(Color(0.46, 0.40, 0.28), dead_k)
			var hd_c := Color(0.93, 0.92, 0.90) if sp == "cottongrass" else (Color(0.76, 0.22, 0.52) if sp == "ivanchai" else Color(0.48, 0.32, 0.68))
			hd_c = hd_c.lerp(Color(0.58, 0.54, 0.48), dead_k)
			for bi2: int in range(7):
				var ba2 := float(bi2) * TAU / 7.0
				_add_curved_frond(st, Vector3(0.0, 0.01, 0.0), ba2, 0.62, 0.38, 0.54 * sc, 0.08 * sc, stm_c.darkened(0.16), stm_c, 3)
			for si3: int in range(3):
				var sa3 := float(si3) * TAU / 3.0 + 0.35
				var sx := cos(sa3) * 0.12 * sc
				var sz := sin(sa3) * 0.12 * sc
				var sh := (0.78 if sp == "ivanchai" else 0.56) * sc
				_add_tube(st, [Vector3(sx, 0.0, sz), Vector3(sx * 1.35, sh, sz * 1.35)], [0.022 * sc, 0.018 * sc], [stm_c, stm_c], 5)
				if stg >= 1 and stg <= 3:
					_add_tube(
						st,
						[Vector3(sx * 1.30, sh * 0.82, sz * 1.30), Vector3(sx * 1.38, sh * 1.08, sz * 1.38)],
						[0.068 * sc, 0.032 * sc],
						[hd_c, hd_c.lightened(0.14)],
						7
					)

		"deerlichen", "sphagnum", "cushion", "beardlichen":
			var mc := Color(0.80, 0.80, 0.74) if sp == "deerlichen" else (
				Color(0.54, 0.28, 0.20) if sp == "sphagnum" else (
					Color(0.24, 0.44, 0.22) if sp == "cushion" else Color(0.56, 0.66, 0.50)
				)
			)
			mc = mc.lerp(Color(0.46, 0.42, 0.36), dead_k)
			for li2: int in range(11):
				var la2 := float(li2) * TAU / 11.0
				_add_curved_frond(st, Vector3(0.0, 0.01, 0.0), la2, 0.26, 0.22, 0.44 * sc, 0.18 * sc, mc.darkened(0.16), mc.lightened(0.14), 3)

		"goldroot", "edelweiss", "cloudberry", "sweetroot":
			var lc := Color(0.30, 0.46, 0.32) if sp == "goldroot" else Color(0.34, 0.44, 0.28)
			lc = lc.lerp(Color(0.46, 0.40, 0.30), dead_k)
			var fl_c := Color(0.86, 0.72, 0.16) if sp == "goldroot" else (
				Color(0.90, 0.90, 0.86) if sp == "edelweiss" else (
					Color(0.88, 0.52, 0.14) if sp == "cloudberry" else Color(0.74, 0.28, 0.54)
				)
			)
			for ri2: int in range(9):
				var ra2 := float(ri2) * TAU / 9.0
				_add_curved_frond(st, Vector3(0.0, 0.02, 0.0), ra2, 0.44, 0.30, 0.46 * sc, 0.14 * sc, lc.darkened(0.15), lc.lightened(0.12), 4)
			if stg >= 2 and stg <= 3:
				_add_tube(st, [Vector3(0.0, 0.04, 0.0), Vector3(0.0, 0.34 * sc, 0.0)], [0.045 * sc, 0.085 * sc], [lc, fl_c], 7)

		_:
			# `plumegrass`: Silvery feather-awned *Stipa* steppe tussock waving in the Outer Wall wind!
			var pg_a := Color(0.44, 0.46, 0.34).lerp(Color(0.48, 0.44, 0.34), dead_k)
			var pg_b := Color(0.80, 0.79, 0.73).lerp(Color(0.64, 0.60, 0.52), dead_k)
			for gi: int in range(14):
				var ga := float(gi) * 2.399
				var gr := 0.09 * sc * sqrt(float(gi) / 14.0)
				_add_curved_frond(
					st,
					Vector3(cos(ga) * gr, 0.0, sin(ga) * gr),
					ga,
					0.84 - 0.22 * float(gi % 3) / 2.0,
					0.54,
					0.88 * sc,
					0.065 * sc,
					pg_a,
					pg_b,
					5
				)

	var mesh := st.commit()
	mesh.surface_set_material(0, vcol_mat)
	return mesh


static func _build_split_ice_core_pingo(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	peat_mat: Material,
	ice_mat: Material
) -> Node3D:
	## Hero `38 m`-tall ice-cored `pingo` hydro-laccolith mound (`taiga`) split open at the summit
	## by 5 radial dilation tension fissures exposing gleaming massive blue-white pingo core ice!
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = "NoSplitIceCorePingo38m"
	root.position = Vector3(cx, gy - 0.6, cz)
	root.set_meta("pingo_38m", true)
	parent.add_child(root)

	var rad_base := 54.0
	var h_pingo := 38.0
	var nu := 36
	var nv := 16

	var st_peat := SurfaceTool.new()
	st_peat.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_ice := SurfaceTool.new()
	st_ice.begin(Mesh.PRIMITIVE_TRIANGLES)

	var grid_p: Array = []
	var grid_n: Array = []
	var grid_ice: Array = []

	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv) # 0 = foot, 1 = cratered summit apex
		var r := rad_base * (1.0 - 0.94 * pow(v, 0.92))
		var h_bell := h_pingo * pow(sin(v * PI * 0.5), 1.35)
		var crater_dip := 4.4 * smoothstep(0.72, 1.0, v)
		var row_p: Array[Vector3] = []
		var row_n: Array[Vector3] = []
		var row_ic: Array[bool] = []
		for iu: int in range(nu + 1):
			var u := float(iu % nu) / float(nu)
			var th := u * TAU
			# 5 radial summit dilation cracks exposing massive blue-white core ice!
			var star := absf(sin(th * 2.5 + 0.35))
			var in_fissure := (v > 0.46 and star < 0.22 + 0.30 * v)
			var wob := 1.0 + 0.08 * sin(th * 4.0 + v * 3.0) + 0.05 * cos(th * 7.0 - v * 5.0) + 0.03 * sin(th * 11.0)
			var hummock := 1.15 * sin(th * 6.0 + v * 8.0) * (1.0 - v)
			var y := h_bell + hummock - crater_dip - (2.8 * smoothstep(0.46, 0.92, v) if in_fissure else 0.0)
			var pt := Vector3(cos(th) * r * wob, y, sin(th) * r * wob)
			var nrm := Vector3(cos(th) * 0.62 + 0.12 * sin(th * 7.0), 0.78, sin(th) * 0.62 + 0.12 * cos(th * 7.0)).normalized()
			row_p.append(pt)
			row_n.append(nrm)
			row_ic.append(in_fissure)
		grid_p.append(row_p)
		grid_n.append(row_n)
		grid_ice.append(row_ic)

	for iv2: int in range(nv):
		for iu2: int in range(nu):
			var is_ice_q := bool(grid_ice[iv2][iu2]) or bool(grid_ice[iv2 + 1][iu2])
			var dst_st := st_ice if is_ice_q else st_peat
			for qp: Array in [[iv2, iu2], [iv2, iu2 + 1], [iv2 + 1, iu2], [iv2 + 1, iu2], [iv2, iu2 + 1], [iv2 + 1, iu2 + 1]]:
				var vv := int(qp[0])
				var uu := int(qp[1])
				var vp: Vector3 = grid_p[vv][uu]
				dst_st.set_normal(grid_n[vv][uu] as Vector3)
				dst_st.set_uv(Vector2(vp.x, vp.z) * 0.14)
				dst_st.add_vertex(vp)

	# Central exposed massive pingo ice-core wedges & ruptured peat blocks crowning the split summit crater!
	for ci: int in range(6):
		var ca := float(ci) * TAU / 6.0 + 0.25
		var ice_wedge := OrganicLoft.build_bevelled_rock_mesh(Vector3(7.4, 7.2, 4.2), 0.18, ice_mat, 7101 + ci, 14, 10)
		var imi := MeshInstance3D.new()
		imi.name = "PingoSummitCoreIceWedge_%d" % ci
		imi.mesh = ice_wedge
		imi.material_override = ice_mat
		imi.position = Vector3(cos(ca) * 4.8, h_pingo - 8.4, sin(ca) * 4.8)
		imi.rotation = Vector3(0.22 * sin(ca), ca, -0.18 * cos(ca))
		root.add_child(imi)

	st_peat.generate_tangents()
	st_ice.generate_tangents()
	var m_peat := st_peat.commit()
	var m_ice := st_ice.commit()

	var mi_p := MeshInstance3D.new()
	mi_p.name = "PingoTundraMantle"
	mi_p.mesh = m_peat
	mi_p.material_override = peat_mat
	root.add_child(mi_p)

	var mi_i := MeshInstance3D.new()
	mi_i.name = "PingoRupturedIceFissures"
	mi_i.mesh = m_ice
	mi_i.material_override = ice_mat
	root.add_child(mi_i)

	var sb := StaticBody3D.new()
	sb.name = "PingoStaticBody"
	var cs := CollisionShape3D.new()
	cs.shape = m_peat.create_trimesh_shape()
	sb.add_child(cs)
	root.add_child(sb)
	return root


static func build_landforms_architecture_and_gardens(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	yeti_kit: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "NwOuterWallLandformsAndQooldLheek"
	parent.add_child(grp)

	var tors_built := 0
	var solar_pockets := 0
	var pingo_built := 0
	var buildings_placed := 0
	var rng := KRand.Stream.new(0x4E574F57 + station_id.hash())
	var camp_anchor := Vector2(-28.0, 26.0)

	if station_id == "steppe":
		# 1. 9 Jointed Sub-Rounded Granite Tors across the Leng Forest-Steppe (`y = 0` base seated `0.38 m` into ground!)
		for ti: int in range(9):
			var ta := float(ti) * TAU / 9.0 + 0.35
			var tr := 58.0 + float(ti % 3) * 38.0
			var tx := cos(ta) * tr
			var tz := sin(ta) * tr
			var ty := float(sampler.call("terrain_h", tx, tz))
			if float(sampler.call("water_h", tx, tz)) > ty - 0.3:
				continue
			var tsz := Vector3(5.4 + 3.2 * rng.next(), 3.8 + 2.8 * rng.next(), 4.6 + 2.6 * rng.next())
			var tor := MeshInstance3D.new()
			tor.name = "NoSteppeGraniteTor_%d" % ti
			tor.mesh = OrganicLoft.build_bevelled_rock_mesh(tsz, 0.16, mats["granite_tor"] as Material, 7201 + ti, 14, 10)
			tor.material_override = mats["granite_tor"] as Material
			tor.position = Vector3(tx, ty - 0.38, tz)
			tor.rotation.y = rng.next() * TAU
			grp.add_child(tor)
			tors_built += 1
			avoid_2d.append(Vector3(tx, tz, tsz.x * 0.72))

		# 2. 14 Drystone-Walled Leng `snowpotato` Solar Thermal Pockets + `sweetroot` & Poisonous Purple `bearroot`!
		for pi: int in range(14):
			var px := -74.0 + float(pi % 7) * 22.0 + (rng.next() - 0.5) * 4.5
			var pz := 32.0 + float(pi / 7) * 18.0 + (rng.next() - 0.5) * 3.5
			var py := float(sampler.call("terrain_h", px, pz))
			if float(sampler.call("water_h", px, pz)) > py - 0.25:
				continue
			for ws: int in range(5):
				var wa := lerpf(-1.25, 1.25, float(ws) / 4.0)
				var wx := px + sin(wa) * 2.1
				var wz := pz + cos(wa) * 2.1
				var wy := float(sampler.call("terrain_h", wx, wz))
				var wblk := MeshInstance3D.new()
				wblk.name = "LengSolarPocketStone_%d_%d" % [pi, ws]
				wblk.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.15, 0.85, 0.72), 0.12, mats["granite_tor"] as Material, 7251 + pi * 5 + ws, 10, 6)
				wblk.position = Vector3(wx, wy - 0.16, wz)
				wblk.rotation.y = wa
				grp.add_child(wblk)
			# Dark heat-absorbing loam bed + poisonous `bearroot` purple-hooded monkshood marker at pocket edge (`pi % 3 == 0`)
			if pi % 3 == 0:
				var st_br := SurfaceTool.new()
				st_br.begin(Mesh.PRIMITIVE_TRIANGLES)
				_add_tube(
					st_br,
					[Vector3(0.0, -0.05, 0.0), Vector3(0.0, 0.52, 0.0), Vector3(0.0, 0.88, 0.0)],
					[0.035, 0.055, 0.030],
					[Color(0.20, 0.34, 0.18), Color(0.32, 0.12, 0.48), Color(0.46, 0.18, 0.66)],
					7
				)
				var brmi := MeshInstance3D.new()
				brmi.name = "PoisonousBearrootMonkshood_%d" % pi
				brmi.mesh = st_br.commit()
				brmi.material_override = mats["flora_vcol"] as Material
				brmi.position = Vector3(px + 0.45, py, pz - 0.30)
				brmi.set_meta("bearroot_poison", true)
				grp.add_child(brmi)
			solar_pockets += 1
			avoid_2d.append(Vector3(px, pz, 3.2))

		# 3. Yeti-Occupied Leng Valley Ruin & Winter Balagan (`yeti.glb`)
		camp_anchor = Vector2(-28.0, -34.0)
		for b_rec: Array in [
			["yt_leng_hall#0", -32.0, -42.0, 0.32],
			["yt_leng_bay_house#0", -12.0, -48.0, -0.24],
			["yt_leng_plug#0", -48.0, -28.0, 0.58],
			["yt_balagan#0", 16.0, -36.0, -0.40],
			["yt_urasa#0", 32.0, -24.0, 0.22],
		]:
			var inst := KitPbrHydrator.spawn_seated_kit_proto(
				grp, yeti_kit, str(b_rec[0]), "NoLengRuin_%d" % buildings_placed,
				float(b_rec[1]), float(b_rec[2]), float(b_rec[3]), 1.0, sampler, mats["granite_tor"] as Material
			)
			if inst != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec[1]), float(b_rec[2]), 9.5))

	elif station_id == "taiga":
		# 1. Hero `38 m`-tall Split-Ice-Core `Pingo` Mound rising above the permafrost taiga & thaw-lake alases!
		_build_split_ice_core_pingo(
			grp, sampler, 18.0, -44.0,
			mats["tundra_peat"] as Material, mats["pingo_ice"] as Material
		)
		pingo_built = 1
		avoid_2d.append(Vector3(18.0, -44.0, 56.0))

		# 2. Khaayken Permafrost Hunting & Reindeer Camp (`yeti.glb`)
		camp_anchor = Vector2(-46.0, 38.0)
		for b_rec2: Array in [
			["yt_travel_dome#0", -48.0, 42.0, 0.38],
			["yt_khoton#0", -64.0, 28.0, -0.28],
			["yt_raised_cache#0", -34.0, 46.0, 0.15],
			["yt_signal_cairn#0", -28.0, 26.0, 0.0],
			["yt_urasa#0", -56.0, 54.0, 0.62],
		]:
			var inst2 := KitPbrHydrator.spawn_seated_kit_proto(
				grp, yeti_kit, str(b_rec2[0]), "NoTaigaCamp_%d" % buildings_placed,
				float(b_rec2[1]), float(b_rec2[2]), float(b_rec2[3]), 1.0, sampler, mats["granite_tor"] as Material
			)
			if inst2 != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec2[1]), float(b_rec2[2]), 8.5))

	else:
		# `yeti`: +5,716 m Hypoxic Thin-Air Capital *Qoold Lheek* beside the Frozen High Lake (`+5,680 m`)!
		# 1. 10 High Granite Fellfield Tors & Rock-Glacier Boulder Ridges
		for ti2: int in range(10):
			var ta2 := float(ti2) * TAU / 10.0 + 0.22
			var tr2 := 76.0 + float(ti2 % 3) * 34.0
			var tx2 := cos(ta2) * tr2
			var tz2 := sin(ta2) * tr2
			if tz2 < -24.0 and absf(tx2) < 74.0:
				tz2 = 64.0 + float(ti2) * 5.0
			var ty2 := float(sampler.call("terrain_h", tx2, tz2))
			var tsz2 := Vector3(6.2 + 3.6 * rng.next(), 4.4 + 3.2 * rng.next(), 5.2 + 2.8 * rng.next())
			var tor2 := MeshInstance3D.new()
			tor2.name = "NoYetiFellfieldTor_%d" % ti2
			tor2.mesh = OrganicLoft.build_bevelled_rock_mesh(tsz2, 0.18, mats["granite_tor"] as Material, 7301 + ti2, 14, 10)
			tor2.material_override = mats["granite_tor"] as Material
			tor2.position = Vector3(tx2, ty2 - 0.42, tz2)
			tor2.rotation.y = rng.next() * TAU
			grp.add_child(tor2)
			tors_built += 1
			avoid_2d.append(Vector3(tx2, tz2, tsz2.x * 0.72))

		# 2. Permanent Wood-Fiber Blue-White Pycrete Capital *Qoold Lheek* (`yeti.glb`)!
		camp_anchor = Vector2(-18.0, 26.0)
		for b_rec3: Array in [
			["yt_chief_hall#0", -6.0, 18.0, 0.12],
			["yt_quunsul_hall#0", 24.0, 22.0, -0.18],
			["yt_clan_compound#0", -36.0, 24.0, 0.28],
			["yt_family_cluster#0", -38.0, 48.0, -0.22],
			["yt_dome#0", 12.0, 44.0, 0.45],
			["yt_pycrete_works#0", 18.0, -4.0, -0.20],
			["yt_ice_quarry#0", 28.0, -22.0, 0.08],
			["yt_tea_house#0", -14.0, 46.0, 0.15],
			["yt_song_house#0", 38.0, 38.0, -0.42],
			["yt_muskox_byre#0", -62.0, 34.0, 0.30],
			["yt_caribou_corral#0", 60.0, 26.0, -0.25],
			["yt_watch_tower#0", -54.0, 6.0, 0.10],
		]:
			var inst3 := KitPbrHydrator.spawn_seated_kit_proto(
				grp, yeti_kit, str(b_rec3[0]), "QooldLheek_%d" % buildings_placed,
				float(b_rec3[1]), float(b_rec3[2]), float(b_rec3[3]), 1.0, sampler, mats["pycrete_plinth"] as Material
			)
			if inst3 != null:
				buildings_placed += 1
				avoid_2d.append(Vector3(float(b_rec3[1]), float(b_rec3[2]), 10.5))

	var trade_placed := _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 6.5, camp_anchor.y - 5.5, 5.5))

	return {
		"tors_built": tors_built,
		"solar_pockets": solar_pockets,
		"pingo_built": pingo_built,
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
	var tx0 := anchor.x + 6.5
	var tz0 := anchor.y - 5.5
	var specs := [
		["goldroot_thin_air_bundles", Vector2(0.0, 0.0), Vector3(0.86, 0.48, 0.66), "tundra_peat"],
		["qiviut_underwool_bolts", Vector2(1.40, 0.15), Vector3(1.06, 0.56, 0.74), "qiviut_wool"],
		["fermented_ivanchai_tea_bricks", Vector2(2.75, -0.10), Vector3(0.88, 0.44, 0.64), "birch_tar"],
		["snow_birch_tar_kegs", Vector2(0.55, 1.35), Vector3(0.68, 0.72, 0.68), "birch_tar"],
		["leng_ruin_saltpeter_casks", Vector2(2.05, 1.40), Vector3(0.76, 0.68, 0.76), "pycrete_plinth"],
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
		mi.name = "NoTradeCargo_%s" % str(sr[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.09, mats[str(sr[3])] as Material, 7401 + si, 10, 6)
		mi.material_override = mats[str(sr[3])] as Material
		mi.position = Vector3(px, py - 0.06, pz)
		mi.set_meta("trade_good", str(sr[0]))
		parent.add_child(mi)
		placed += 1

	var sx := tx0 - 1.35
	var sz_p := tz0 + 0.55
	var sy := float(sampler.call("terrain_h", sx, sz_p))
	var stele := MeshInstance3D.new()
	stele.name = "NoKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.80, 1.68, 0.36), 0.07, mats["granite_tor"] as Material, 7499, 10, 8)
	stele.position = Vector3(sx, sy - 0.08, sz_p)
	parent.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "NoKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.56, 0.38)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat("khaay qantir " + station_id)
	pq.position = Vector3(sx, sy + 0.94, sz_p + 0.22)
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
	grp.name = "NwOuterWall5StageFlora"
	parent.add_child(grp)

	var weights: Dictionary = {}
	match station_id:
		"steppe":
			weights = {
				"furlarch": 88, "stonepine": 52, "snowbirch": 46, "woolwillow": 64, "seathorn": 58,
				"plumegrass": 260, "furflower": 125, "ivanchai": 110, "sweetroot": 95,
				"beardlichen": 75, "deerlichen": 115,
			}
		"taiga":
			weights = {
				"furlarch": 145, "stonepine": 54, "snowbirch": 62, "woolwillow": 82,
				"cottongrass": 175, "deerlichen": 210, "sphagnum": 185, "cloudberry": 130,
				"beardlichen": 95, "ivanchai": 85, "cushion": 75,
			}
		_:
			# `yeti` (+5,716 m fellfield above treeline — `0` tall trees, woolly `snowball`, `edelweiss`, `goldroot`, `cushion`!)
			weights = {
				"snowball": 145, "edelweiss": 155, "cushion": 220, "goldroot": 135,
				"deerlichen": 195, "woolwillow": 65, "plumegrass": 110, "sphagnum": 75,
			}

	var rng := KRand.Stream.new(0x4E4F464C + station_id.hash())
	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var species_present := 0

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
			if float(sampler.call("water_h", px, pz)) > py - 0.14:
				continue

			# Exclude frozen high lake ice sheet (`yeti`: `z < -42 m`, `y <= 5681.5 m`) and valley `aufeis` sheet (`steppe`: `|z| < 18 m`)!
			if station_id == "yeti" and py < 5682.2 and pz < -38.0:
				continue
			if station_id == "steppe" and absf(pz) < 16.5:
				continue

			# Aspect-split forest-steppe rule on `steppe` (`PLAN.md` §4):
			# Shaded south-facing slope (`z < -16 m`) holds the `furlarch` / `stonepine` / `snowbirch` forest;
			# Sunny north-facing slope (`z > +16 m`) is open `plumegrass` & `furflower` steppe (`0` forest trees)!
			if station_id == "steppe":
				if is_tree and pz > -10.0:
					continue
				if sp in ["plumegrass", "furflower"] and pz < -22.0 and rng.next() < 0.78:
					continue

			var hit_avoid := false
			for av: Vector3 in avoid_2d:
				if Vector2(px - av.x, pz - av.y).length() < av.z * 0.78:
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
			elif r_st < 0.60:
				stg = 2
			elif r_st < 0.88:
				stg = 3
			else:
				stg = 4

			var xf := _grounded_xform(px, py - 0.04, pz, nrm, rng.next() * TAU, 0.86 + 0.30 * rng.next(), 0.18 if is_tree else 0.56)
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
			mmi.name = "NoFlora_%s_s%d" % [sp, stg_i]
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
