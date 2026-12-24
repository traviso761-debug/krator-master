extends RefCounted
## Greenstep 5-Terrace Ti-Basalt Staircase, Twin 430 m Great Veil & 600 m Gate Curtain Waterfalls,
## Roofed Da-Holwey Lava-Tube `rilleforge` Vault with 90 m Open Collapse Skylight (`0` Biological
## Cave Glow!), 3 Natural Columnar-Basalt Roof Bridges (`cloudstep`), Fissure Spatter Cones
## (`headvent`), 24 Right-Handed Chiral & Terrace 5-Stage Flora, Hydrated `vrivolci.glb` Four-Arm
## Free-Giant Sanctuary Architecture & 5 Trade Goods (`godot/greenstep/gs_flora_and_rilles.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_SPECIES: Array[String] = [
	"sprawloak", "corkoak", "coilbark", "spiraltrumpet", "crozierfern", "giant_groundsel",
	"fern", "mossC", "mossH", "sedge", "grass", "begonia",
	"rice", "ginger", "taro", "rhodo", "spikemoss", "bamboo",
	"cress", "clover", "collichen", "orchid", "clubmoss", "wetaro",
]

const TREE_SPECIES: Array[String] = ["sprawloak", "corkoak", "coilbark", "spiraltrumpet", "crozierfern", "giant_groundsel"]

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


static func _add_leaf_cluster(st: SurfaceTool, center: Vector3, rad: float, n_leaves: int, col_in: Color, col_out: Color) -> void:
	for li: int in range(n_leaves):
		var a := float(li) * TAU / float(n_leaves) + center.y * 0.9
		_add_curved_frond(st, center, a, 0.22, 0.28, rad, rad * 0.40, col_in, col_out, 4)


static func build_flora_prototypes(flora_mat: Material, allow_lplant: bool = true) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[Mesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage_mesh(sp, stg, flora_mat))
		protos[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "gs")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "gs", 7)
	return protos


static func _build_species_stage_mesh(sp: String, stg: int, mat: Material) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stg]
	var dead_k := 0.42 if stg == 4 else 0.0
	var c_bark := Color(0.28, 0.22, 0.16).lerp(Color(0.38, 0.36, 0.33), dead_k)
	var c_cork := Color(0.52, 0.39, 0.25).lerp(Color(0.44, 0.40, 0.35), dead_k)

	if sp in ["coilbark", "spiraltrumpet"]:
		# Right-handed chiral helical trunk & ascending spiral foliage pads!
		var is_trump := (sp == "spiraltrumpet")
		var h_ch := (8.4 if is_trump else 9.8) * sc
		var c_in := (Color(0.18, 0.44, 0.32) if is_trump else Color(0.14, 0.36, 0.18)).lerp(Color(0.36, 0.34, 0.28), dead_k)
		var c_out := (Color(0.34, 0.66, 0.44) if is_trump else Color(0.26, 0.52, 0.24)).lerp(Color(0.42, 0.38, 0.32), dead_k)
		var h_pts: Array[Vector3] = []
		var h_rads: Array[float] = []
		var h_cols: Array[Color] = []
		for hi: int in range(11):
			var u := float(hi) / 10.0
			var theta := u * TAU * 1.65 # Right-handed (+theta with +Y) chiral helix!
			var hrad := (0.42 * sin(u * PI)) * sc
			h_pts.append(Vector3(cos(theta) * hrad, -0.30 + u * h_ch * 0.92, sin(theta) * hrad))
			h_rads.append(lerpf(0.26, 0.04, u) * sc)
			h_cols.append(c_bark)
		_add_tube(st, h_pts, h_rads, h_cols, 8)
		for pi: int in range(5):
			var idx := 2 + pi * 2
			var p0: Vector3 = h_pts[min(idx, h_pts.size() - 1)]
			var pa := float(pi) * 1.35
			var b_end := p0 + Vector3(cos(pa) * 1.25 * sc, 0.48 * sc, sin(pa) * 1.25 * sc)
			_add_tube(st, [p0, b_end], [0.08 * sc, 0.025 * sc], [c_bark, c_bark], 6)
			_add_leaf_cluster(st, b_end, 1.18 * sc, 7, c_in, c_out)
		_add_leaf_cluster(st, h_pts[h_pts.size() - 1], 1.25 * sc, 8, c_in, c_out)

	elif sp in ["sprawloak", "corkoak"]:
		var is_cork := (sp == "corkoak")
		var h_oak := (8.6 if is_cork else 9.4) * sc
		var bk := c_cork if is_cork else c_bark
		var c_li := (Color(0.18, 0.34, 0.18) if is_cork else Color(0.15, 0.38, 0.16)).lerp(Color(0.36, 0.34, 0.28), dead_k)
		var c_lo := (Color(0.30, 0.48, 0.24) if is_cork else Color(0.26, 0.54, 0.22)).lerp(Color(0.42, 0.38, 0.31), dead_k)
		var fork_p := Vector3(0.0, h_oak * 0.48, 0.0)
		_add_tube(st, [Vector3(0.0, -0.35, 0.0), Vector3(0.05 * sc, h_oak * 0.25, 0.0), fork_p], [0.34 * sc, 0.26 * sc, 0.20 * sc], [bk, bk, bk], 8)
		for bi: int in range(4):
			var ba := float(bi) * TAU / 4.0 + 0.4
			var bmid := fork_p + Vector3(sin(ba) * 1.45 * sc, h_oak * 0.22, cos(ba) * 1.45 * sc)
			var btip := fork_p + Vector3(sin(ba) * 2.45 * sc, h_oak * 0.38, cos(ba) * 2.45 * sc)
			_add_tube(st, [fork_p, bmid, btip], [0.14 * sc, 0.09 * sc, 0.03 * sc], [bk, bk, bk], 7)
			_add_leaf_cluster(st, btip, 1.55 * sc, 7, c_li, c_lo)
		var top_p := fork_p + Vector3(0.0, h_oak * 0.42, 0.0)
		_add_tube(st, [fork_p, top_p], [0.13 * sc, 0.035 * sc], [bk, bk], 7)
		_add_leaf_cluster(st, top_p, 1.75 * sc, 8, c_li, c_lo)

	elif sp in ["crozierfern", "giant_groundsel"]:
		var is_gs := (sp == "giant_groundsel")
		var h_cf := (3.4 if is_gs else 4.8) * sc
		var crown := Vector3(0.0, h_cf, 0.0)
		_add_tube(st, [Vector3(0.0, -0.25, 0.0), Vector3(0.04 * sc, h_cf * 0.5, 0.0), crown], [0.20 * sc, 0.16 * sc, 0.12 * sc], [c_bark, c_bark, c_bark], 8)
		var cb_f := (Color(0.28, 0.42, 0.26) if is_gs else Color(0.16, 0.44, 0.18)).lerp(Color(0.38, 0.35, 0.29), dead_k)
		var ct_f := (Color(0.56, 0.62, 0.32) if is_gs else Color(0.34, 0.64, 0.24)).lerp(Color(0.44, 0.40, 0.32), dead_k)
		for fi: int in range(11):
			var fa := float(fi) * TAU / 11.0
			_add_curved_frond(st, crown, fa, 0.52, 0.44, (1.15 if is_gs else 2.15) * sc, 0.28 * sc, cb_f, ct_f, 5)

	elif sp == "bamboo":
		var h_bm := 5.8 * sc
		var c_culm := Color(0.26, 0.48, 0.20).lerp(Color(0.46, 0.42, 0.30), dead_k)
		for ci: int in range(3):
			var ca := float(ci) * TAU / 3.0 + 0.25
			var off := Vector3(sin(ca) * 0.18 * sc, 0.0, cos(ca) * 0.18 * sc)
			var tip_b := off + Vector3(sin(ca) * 0.55 * sc, h_bm, cos(ca) * 0.55 * sc)
			_add_tube(st, [off + Vector3(0.0, -0.20, 0.0), off + Vector3(0.0, h_bm * 0.52, 0.0), tip_b], [0.065 * sc, 0.052 * sc, 0.020 * sc], [c_culm, c_culm, c_culm], 6)
			_add_leaf_cluster(st, tip_b, 0.85 * sc, 6, c_culm * 0.88, c_culm * 1.18)

	elif sp in ["rhodo", "taro", "wetaro", "ginger", "begonia", "orchid"]:
		var is_taro := sp in ["taro", "wetaro"]
		var n_lv := 6 if is_taro else 8
		var flen := (1.10 if is_taro else 0.82) * sc
		var fwid := (0.36 if is_taro else 0.18) * sc
		var c0 := Color(0.16, 0.40, 0.18).lerp(Color(0.36, 0.34, 0.28), dead_k)
		var c1 := Color(0.28, 0.56, 0.24)
		if sp == "rhodo":
			c1 = Color(0.76, 0.26, 0.42)
		elif sp == "orchid":
			c1 = Color(0.68, 0.38, 0.78)
		elif sp == "begonia":
			c1 = Color(0.66, 0.24, 0.28)
		c1 = c1.lerp(Color(0.42, 0.38, 0.30), dead_k)
		for li2: int in range(n_lv):
			var la := float(li2) * TAU / float(n_lv) + 0.18 * float(li2 % 2)
			_add_curved_frond(st, Vector3(0.0, -0.06, 0.0), la, 0.66, 0.38, flen, fwid, c0, c1, 5)

	elif sp in ["fern", "sedge", "grass", "rice", "spikemoss", "clubmoss", "mossH"]:
		var is_rice := (sp == "rice")
		var n_bl := 12
		var bl_len := (0.85 if is_rice else 0.72) * sc
		var bl_w := (0.07 if sp in ["grass", "rice", "sedge"] else 0.13) * sc
		var cb2 := Color(0.18, 0.42, 0.16).lerp(Color(0.38, 0.35, 0.26), dead_k)
		var ct2 := (Color(0.68, 0.62, 0.22) if is_rice else Color(0.34, 0.58, 0.24)).lerp(Color(0.44, 0.40, 0.28), dead_k)
		for bi2: int in range(n_bl):
			var ba2 := float(bi2) * TAU / float(n_bl) + float(bi2 % 3) * 0.16
			_add_curved_frond(st, Vector3(0.0, -0.06, 0.0), ba2, 0.82, 0.42, bl_len, bl_w, cb2, ct2, 5)

	else:
		# Cushions & basalt mats (`mossC`, `cress`, `clover`, `collichen`)
		var rx := 0.52 * sc
		var ry := (0.10 if sp == "collichen" else 0.20) * sc
		var ct3 := (Color(0.48, 0.56, 0.40) if sp == "collichen" else Color(0.22, 0.48, 0.18)).lerp(Color(0.38, 0.36, 0.32), dead_k)
		var cr3 := ct3 * 0.68
		var segs_c := 14
		var rings_c := 5
		var gp: Array = []
		var gn: Array = []
		var gc: Array = []
		for ri: int in range(rings_c + 1):
			var v := float(ri) / float(rings_c)
			var phi := v * PI * 0.52
			var rp := sin(phi) * rx
			var yp := cos(phi) * ry - 0.05
			var pr: Array[Vector3] = []
			var nr: Array[Vector3] = []
			var cr: Array[Color] = []
			for si2: int in range(segs_c + 1):
				var th := float(si2) * TAU / float(segs_c)
				pr.append(Vector3(cos(th) * rp, yp, sin(th) * rp))
				nr.append(Vector3(cos(th) * sin(phi), maxf(cos(phi), 0.2), sin(th) * sin(phi)).normalized())
				cr.append(ct3.lerp(cr3, v))
			gp.append(pr)
			gn.append(nr)
			gc.append(cr)
		for r2: int in range(rings_c):
			for s2: int in range(segs_c):
				for ip: Array in [[r2, s2], [r2, s2 + 1], [r2 + 1, s2], [r2 + 1, s2], [r2, s2 + 1], [r2 + 1, s2 + 1]]:
					var rr := int(ip[0])
					var ss := int(ip[1])
					st.set_color(gc[rr][ss])
					st.set_normal(gn[rr][ss])
					st.add_vertex(gp[rr][ss])

	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func build_landforms_culture_and_trade(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	vrivolci_kit: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "GreenstepLandformsAndVrivolci"
	parent.add_child(grp)

	var waterfalls_built := 0
	var natural_bridges := 0
	var skylight_vault := 0
	var spatter_cones := 0
	var paddy_terraces := 0
	var buildings_placed := 0

	if station_id == "tallwalls":
		# Twin 430 m Great Veil Curtain Waterfalls flanking the Citadel of Tallwalls promontory!
		_build_draped_curtain_waterfall(grp, sampler, -54.0, 26.0, 186.0, 1548.0, 18.0, mats["waterfall_sheet"] as Material, mats["ti_basalt"] as Material, mats["steam_mist"] as Material, "GreatVeilWest")
		_build_draped_curtain_waterfall(grp, sampler, 56.0, 28.0, 186.0, 1548.0, 18.0, mats["waterfall_sheet"] as Material, mats["ti_basalt"] as Material, mats["steam_mist"] as Material, "GreatVeilEast")
		waterfalls_built = 2
		avoid_2d.append(Vector3(-54.0, 26.0, 24.0))
		avoid_2d.append(Vector3(56.0, 28.0, 24.0))

	elif station_id == "gatestep":
		# Monumental 600 m Gate Falls plunging from `+1,520 m` headwall into `+920 m` Gate Mere!
		_build_draped_curtain_waterfall(grp, sampler, 0.0, -142.0, -28.0, 920.2, 24.0, mats["waterfall_sheet"] as Material, mats["ti_basalt"] as Material, mats["steam_mist"] as Material, "GateFalls600m")
		waterfalls_built = 1
		avoid_2d.append(Vector3(0.0, -142.0, 28.0))
		avoid_2d.append(Vector3(0.0, -28.0, 34.0))

	elif station_id == "loamstep":
		# Upper Great Veil Spray Feeder Cascade + 5 Bunded Free-Giant Wet Rice & Taro Paddy Pools!
		_build_draped_curtain_waterfall(grp, sampler, -8.0, -168.0, -76.0, 1471.0, 16.0, mats["waterfall_sheet"] as Material, mats["ti_basalt"] as Material, mats["steam_mist"] as Material, "LoamstepFeederFall")
		waterfalls_built = 1
		for pi: int in range(5):
			var px_p := -36.0 + float(pi % 3) * 34.0
			var pz_p := -12.0 + float(pi / 3) * 34.0 + float(pi % 2) * 10.0
			_build_bunded_paddy_terrace(grp, sampler, px_p, pz_p, 13.5 - float(pi % 2) * 2.0, mats["paddy_bund"] as Material, mats["water_clear"] as Material, pi)
			paddy_terraces += 1
			avoid_2d.append(Vector3(px_p, pz_p, 16.0))

	elif station_id == "rilleforge":
		# Roofed 35 m-wide Columnar-Basalt Da-Holwey Lava-Tube Gallery Vault pierced by an open 88 m Circular Collapse Skylight (`0` cave glow!)
		_build_rilleforge_skylight_vault(grp, sampler, mats["ti_basalt"] as Material)
		skylight_vault = 1
		# 14 m Rille Waterfall driving the Vrivolci Four-Arm waterwheel trip-hammer smithy!
		_build_draped_curtain_waterfall(grp, sampler, 0.0, -56.0, -34.0, 1923.6, 8.5, mats["waterfall_sheet"] as Material, mats["ti_basalt"] as Material, mats["steam_mist"] as Material, "DaHolweyRilleFall14m")
		waterfalls_built = 1
		avoid_2d.append(Vector3(0.0, -44.0, 14.0))

	elif station_id == "cloudstep":
		# 3 Natural 45..75 m Columnar-Basalt Lava-Tube Roof Bridges spanning the unroofed Clodosriba Rille!
		for br_rec: Array in [[-54.0, 56.0, 14.0], [12.0, 66.0, 16.0], [76.0, 52.0, 13.0]]:
			_build_natural_basalt_rille_bridge(
				grp, sampler, float(br_rec[0]), float(br_rec[1]), float(br_rec[2]),
				mats["ti_basalt"] as Material, natural_bridges
			)
			natural_bridges += 1
			avoid_2d.append(Vector3(-float(br_rec[1]) * 0.45, float(br_rec[0]), 12.0))
			avoid_2d.append(Vector3(float(br_rec[1]) * 0.45, float(br_rec[0]), 12.0))

	elif station_id == "headvent":
		# 3 Fissure Shield Basaltic Spatter Cones + Steaming Warm Crater-Bog Plumes (`0` glow!)
		for sc_rec: Array in [[-44.0, -38.0, 15.0, 11.5], [38.0, -52.0, 17.5, 13.5], [56.0, 28.0, 13.0, 9.5]]:
			_build_spatter_cone_and_steam(
				grp, sampler, float(sc_rec[0]), float(sc_rec[1]), float(sc_rec[2]), float(sc_rec[3]),
				mats["scoria_rock"] as Material, mats["steam_mist"] as Material, spatter_cones
			)
			spatter_cones += 1
			avoid_2d.append(Vector3(float(sc_rec[0]), float(sc_rec[1]), float(sc_rec[2]) + 3.0))

	# 2. Hydrated `vrivolci.glb` Four-Armed Free-Giant Sanctuary Architecture (`72` protos!)
	var b_specs: Array = []
	var camp_anchor := Vector2(18.0, -24.0)
	match station_id:
		"tallwalls":
			b_specs = [
				["vr_tallwalls_gate#0", 0.0, -18.0, 0.0],
				["vr_murus_ishigaki_wall#0", -18.0, -14.0, 0.25],
				["vr_murus_ishigaki_wall#0", 18.0, -14.0, -0.25],
				["vr_great_clan_roundhall#0", -14.0, -38.0, 0.35],
				["vr_unchained_hall#0", 16.0, -40.0, -0.30],
				["vr_council_of_torcs#0", 0.0, -56.0, 0.0],
				["vr_defaced_eye_monument#0", 8.0, -8.0, -0.15],
				["vr_wingman_aerie_loft#0", -28.0, 6.0, 0.55],
			]
			camp_anchor = Vector2(12.0, -26.0)
		"gatestep":
			b_specs = [
				["vr_gatestep_toll_fort#0", -58.0, 34.0, 0.35],
				["vr_gorge_catapult_bastion#0", 58.0, 26.0, -0.45],
				["vr_rille_barge_quay#0", -58.0, 16.0, 0.25],
				["vr_giant_drum_roundhouse#0", -68.0, 48.0, 0.20],
			]
			camp_anchor = Vector2(-52.0, 38.0)
		"loamstep":
			b_specs = [
				["vr_paddy_watermill_granary#0", -48.0, -42.0, 0.35],
				["vr_cork_timber_mill#0", 44.0, -36.0, -0.40],
				["vr_freedman_court#0", 42.0, 18.0, -0.25],
				["vr_giant_drum_roundhouse#0", 56.0, 4.0, 0.15],
			]
			camp_anchor = Vector2(36.0, -18.0)
		"rilleforge":
			b_specs = [
				["vr_cavern_wheel_forge#0", -10.5, -24.0, 1.35],
				["vr_rille_water_forge#0", 10.5, -16.0, -1.40],
				["vr_hollow_way_shop_house#0", -11.0, 8.0, 1.45],
				["vr_tube_millipede_barn#0", 11.0, 16.0, -1.50],
			]
			camp_anchor = Vector2(8.0, -2.0)
			# Warm smithy charcoal hearth firelight at the two wheel-forges ONLY (`0` biological cave glow!)
			for f_pt: Vector3 in [Vector3(-8.5, 2.2, -22.0), Vector3(8.5, 2.2, -14.0)]:
				var fy := float(sampler.call("terrain_h", f_pt.x, f_pt.z))
				var fl := OmniLight3D.new()
				fl.name = "VrivolciForgeHearthLight"
				fl.light_color = Color(1.0, 0.62, 0.26)
				fl.light_energy = 1.65
				fl.omni_range = 16.0
				fl.omni_attenuation = 1.4
				fl.position = Vector3(f_pt.x, fy + f_pt.y, f_pt.z)
				grp.add_child(fl)
		"cloudstep":
			b_specs = [
				["vr_spiral_trilithon_shrine#0", 46.0, -18.0, -0.45],
				["vr_rille_arch_bridge#0", 0.0, -14.0, 0.0],
				["vr_giant_drum_roundhouse#0", 58.0, -34.0, -0.25],
			]
			camp_anchor = Vector2(42.0, -24.0)
		_:
			b_specs = [
				["vr_herder_ishigaki_cot#0", -18.0, 26.0, 0.35],
				["vr_spiral_trilithon_shrine#0", -6.0, 38.0, -0.20],
			]
			camp_anchor = Vector2(-12.0, 28.0)

	for bi: int in range(b_specs.size()):
		var br: Array = b_specs[bi]
		var pid := str(br[0])
		var bx := float(br[1])
		var bz := float(br[2])
		var byaw := float(br[3])
		var inst := KitPbrHydrator.spawn_seated_kit_proto(grp, vrivolci_kit, pid, "GsVrivolci_%s_%d" % [station_id, bi], bx, bz, byaw, 1.0, sampler, mats["ti_basalt"] as Material)
		if inst != null:
			buildings_placed += 1
			avoid_2d.append(Vector3(bx, bz, 9.0))

	var trade_placed := _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 4.8, camp_anchor.y - 4.0, 6.0))

	return {
		"waterfalls_built": waterfalls_built,
		"natural_bridges": natural_bridges,
		"skylight_vault": skylight_vault,
		"spatter_cones": spatter_cones,
		"paddy_terraces": paddy_terraces,
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
	}


static func _build_draped_curtain_waterfall(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	lip_z: float,
	pool_z: float,
	bot_y: float,
	half_w_top: float,
	fall_mat: Material,
	basalt_mat: Material,
	mist_mat: Material,
	tag: String
) -> void:
	var z_dir := 1.0 if pool_z >= lip_z else -1.0
	var top_y := float(sampler.call("water_h", cx, lip_z - z_dir * 10.0))
	if top_y < -5000.0:
		top_y = float(sampler.call("terrain_h", cx, lip_z - z_dir * 10.0)) - 0.8

	# Columnar Ti-basalt intake sill jaws anchoring the river takeoff (`0` waterfall from thin air!)
	for sgn: float in [-1.0, 1.0]:
		var jaw := MeshInstance3D.new()
		jaw.name = tag + ("_JawL" if sgn < 0.0 else "_JawR")
		jaw.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(8.5, 16.0, 15.0), 0.14, basalt_mat, 4101 + int(sgn + 2.0))
		jaw.position = Vector3(cx + sgn * (half_w_top + 3.2), top_y - 9.5, lip_z)
		parent.add_child(jaw)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ny := 44
	var nx := 12
	var grid: Array = []
	var prev_dist := 0.0
	var span_z := absf(pool_z - lip_z)
	for iy: int in range(ny + 1):
		var v := float(iy) / float(ny)
		var py := lerpf(top_y, bot_y - 1.5, v)
		var para_d := span_z * pow(v, 0.64)
		var cliff_d := 0.0
		for si: int in range(24):
			var d_s := span_z * (float(si) / 23.0)
			var zs := lip_z + z_dir * d_s
			var th_s := maxf(
				float(sampler.call("terrain_h", cx, zs)),
				maxf(float(sampler.call("terrain_h", cx - half_w_top * 0.6, zs)), float(sampler.call("terrain_h", cx + half_w_top * 0.6, zs)))
			)
			if th_s >= py - 2.2:
				cliff_d = maxf(cliff_d, d_s + 2.8)
		var cur_d := maxf(prev_dist, maxf(para_d, cliff_d))
		prev_dist = cur_d
		var pz := lip_z + z_dir * cur_d
		var hw := lerpf(half_w_top, half_w_top * 1.45, v)
		var row: Array = []
		for ix: int in range(nx + 1):
			var u := float(ix) / float(nx)
			var bow := sin(u * PI) * 2.2 * z_dir
			row.append([Vector3(cx + (u - 0.5) * 2.0 * hw, py, pz + bow), Vector2(u * 2.4, v * 9.0)])
		grid.append(row)

	for iy2: int in range(ny):
		for ix2: int in range(nx):
			var a00: Array = grid[iy2][ix2]
			var a10: Array = grid[iy2][ix2 + 1]
			var a01: Array = grid[iy2 + 1][ix2]
			var a11: Array = grid[iy2 + 1][ix2 + 1]
			var nrm := Vector3(0.0, 0.25, z_dir).normalized()
			for rec: Array in [a00, a01, a10, a10, a01, a11]:
				st.set_normal(nrm)
				st.set_uv(rec[1] as Vector2)
				st.add_vertex(rec[0] as Vector3)

	var wmi := MeshInstance3D.new()
	wmi.name = tag + "_CurtainSheet"
	wmi.mesh = st.commit()
	wmi.material_override = fall_mat
	parent.add_child(wmi)

	# Plunge mist puffs at the foot (`billboard_keep_scale = true`, `0` glow!)
	for mi_i: int in range(5):
		var qm := QuadMesh.new()
		var sz := half_w_top * (1.2 + 0.35 * float(mi_i))
		qm.size = Vector2(sz, sz)
		var pmi := MeshInstance3D.new()
		pmi.name = tag + "_PlungeMist_%d" % mi_i
		pmi.mesh = qm
		pmi.material_override = mist_mat
		pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pmi.position = Vector3(cx + float(mi_i - 2) * (half_w_top * 0.45), bot_y + 2.8 + float(mi_i % 3) * 2.2, pool_z - z_dir * 3.0)
		parent.add_child(pmi)


static func _build_bunded_paddy_terrace(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	rad: float,
	bund_mat: Material,
	water_mat: Material,
	idx: int
) -> void:
	var gy := float(sampler.call("terrain_h", cx, cz))
	var lo_y := gy
	for ki: int in range(8):
		var ka := float(ki) * TAU / 8.0
		lo_y = minf(lo_y, float(sampler.call("terrain_h", cx + cos(ka) * rad, cz + sin(ka) * rad)))
	var top_y := gy + 0.38
	var h_cyl := top_y - (lo_y - 1.5)
	var bund := CylinderMesh.new()
	bund.top_radius = rad + 0.85
	bund.bottom_radius = rad + 1.95
	bund.height = h_cyl
	bund.radial_segments = 40
	var bmi := MeshInstance3D.new()
	bmi.name = "LoamstepPaddyBund_%d" % idx
	bmi.mesh = bund
	bmi.material_override = bund_mat
	bmi.position = Vector3(cx, top_y - h_cyl * 0.5, cz)
	parent.add_child(bmi)

	var w_cyl := CylinderMesh.new()
	w_cyl.top_radius = rad - 0.15
	w_cyl.bottom_radius = rad - 0.15
	w_cyl.height = 0.08
	w_cyl.radial_segments = 40
	var wmi := MeshInstance3D.new()
	wmi.name = "LoamstepPaddyWater_%d" % idx
	wmi.mesh = w_cyl
	wmi.material_override = water_mat
	wmi.position = Vector3(cx, top_y + 0.03, cz)
	parent.add_child(wmi)


static func _build_rilleforge_skylight_vault(parent: Node3D, sampler: RefCounted, basalt_mat: Material) -> void:
	# Enclosed 35 m-wide Da-Holwey columnar-basalt lava-tube roof arch pierced at `(0, 0)` by a 90 m circular collapse skylight!
	var floor_y := float(sampler.call("terrain_h", 0.0, 0.0))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nz := 56
	var na := 24
	var sky_r := 44.0 # 88..90 m diameter circular collapse skylight opening!
	var grid_p: Array = []
	var grid_n: Array = []
	for iz: int in range(nz + 1):
		var pz := lerpf(-220.0, 220.0, float(iz) / float(nz))
		var row_p: Array[Vector3] = []
		var row_n: Array[Vector3] = []
		for ia: int in range(na + 1):
			var phi := lerpf(-0.12, PI + 0.12, float(ia) / float(na))
			var rx := 24.5 + 1.8 * sin(pz * 0.05 + phi * 3.0)
			var ry := 23.0 + 1.4 * cos(pz * 0.04)
			var px := -cos(phi) * rx
			var py := floor_y + sin(phi) * ry
			row_p.append(Vector3(px, py, pz))
			row_n.append(Vector3(cos(phi), -sin(phi), 0.0).normalized())
		grid_p.append(row_p)
		grid_n.append(row_n)

	for iz2: int in range(nz):
		for ia2: int in range(na):
			var p00: Vector3 = grid_p[iz2][ia2]
			var p10: Vector3 = grid_p[iz2][ia2 + 1]
			var p01: Vector3 = grid_p[iz2 + 1][ia2]
			var p11: Vector3 = grid_p[iz2 + 1][ia2 + 1]
			var mid := (p00 + p11) * 0.5
			# Carve open the 90 m circular collapse skylight in the crown of the basalt lava tube!
			if mid.y > floor_y + 8.5 and Vector2(mid.x, mid.z).length() < sky_r:
				continue
			for qp: Array in [[iz2, ia2], [iz2, ia2 + 1], [iz2 + 1, ia2], [iz2 + 1, ia2], [iz2, ia2 + 1], [iz2 + 1, ia2 + 1]]:
				var zz := int(qp[0])
				var aa := int(qp[1])
				var vp: Vector3 = grid_p[zz][aa]
				st.set_normal(grid_n[zz][aa])
				st.set_uv(Vector2(vp.z * 0.18, float(aa) * 0.45))
				st.add_vertex(vp)

	var vmi := MeshInstance3D.new()
	vmi.name = "DaHolweyLavaTubeSkylightVault"
	vmi.mesh = st.commit()
	vmi.material_override = basalt_mat
	parent.add_child(vmi)


static func _build_natural_basalt_rille_bridge(
	parent: Node3D,
	sampler: RefCounted,
	cz: float,
	span_x: float,
	deck_w: float,
	basalt_mat: Material,
	idx: int
) -> void:
	var rim_y := maxf(
		float(sampler.call("terrain_h", -span_x * 0.5, cz)),
		float(sampler.call("terrain_h", span_x * 0.5, cz))
	)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nu := 22
	var nring := 14
	var rings_p: Array = []
	var rings_n: Array = []
	for iu: int in range(nu + 1):
		var u := (float(iu) / float(nu) - 0.5) * 2.0 # -1..+1 across the rille
		var px := u * span_x * 0.56
		var arch_lift := (1.0 - u * u) * 5.2
		var thick_y := lerpf(9.5, 4.2, 1.0 - u * u)
		var cy := rim_y - 4.8 + arch_lift
		var rp: Array[Vector3] = []
		var rn: Array[Vector3] = []
		for ir: int in range(nring + 1):
			var th := float(ir) * TAU / float(nring)
			var wob := 1.0 + 0.08 * cos(th * 5.0 + u * 4.0)
			var ly := sin(th) * thick_y * 0.5 * wob
			var lz := cos(th) * deck_w * 0.5 * wob
			rp.append(Vector3(px, cy + ly, cz + lz))
			rn.append(Vector3(0.0, sin(th), cos(th)).normalized())
		rings_p.append(rp)
		rings_n.append(rn)

	for iu2: int in range(nu):
		for ir2: int in range(nring):
			for qp: Array in [[iu2, ir2], [iu2 + 1, ir2], [iu2, ir2 + 1], [iu2, ir2 + 1], [iu2 + 1, ir2], [iu2 + 1, ir2 + 1]]:
				var uu := int(qp[0])
				var rr := int(qp[1])
				var vp: Vector3 = rings_p[uu][rr]
				st.set_normal(rings_n[uu][rr])
				st.set_uv(Vector2(vp.x * 0.22, (vp.y + vp.z) * 0.22))
				st.add_vertex(vp)

	var bmi := MeshInstance3D.new()
	bmi.name = "ClodosribaNaturalBasaltBridge_%d" % idx
	bmi.mesh = st.commit()
	bmi.material_override = basalt_mat
	parent.add_child(bmi)


static func _build_spatter_cone_and_steam(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	base_r: float,
	height_m: float,
	scoria_mat: Material,
	steam_mat: Material,
	idx: int
) -> void:
	# Craggy breached volcanic scoria spatter cone (`36 x 12` irregular agglutinate rim + inner crater throat + tangents!)
	var gy := float(sampler.call("terrain_h", cx, cz))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 36
	var rings := 12
	var outer_p: Array = []
	var outer_n: Array = []
	var fl := float(idx) * 2.1
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var r_row: Array[Vector3] = []
		var n_row: Array[Vector3] = []
		for si: int in range(segs + 1):
			var th := float(si) * TAU / float(segs)
			var breach := 1.0 - 0.26 * exp(-pow(sin((th - fl) * 0.5), 2.0) * 9.0) * smoothstep(0.45, 1.0, v)
			var jag := 1.0 + 0.11 * sin(th * 5.0 + v * 4.0 + fl) + 0.06 * cos(th * 11.0 - v * 7.0)
			var rad := lerpf(base_r * 1.28, base_r * 0.34, pow(v, 0.84)) * jag
			var py := lerpf(-2.8, height_m * breach, v)
			r_row.append(Vector3(cos(th) * rad, py, sin(th) * rad))
			n_row.append(Vector3(cos(th), 0.52, sin(th)).normalized())
		outer_p.append(r_row)
		outer_n.append(n_row)
	for r2: int in range(rings):
		for s2: int in range(segs):
			for qp: Array in [[r2, s2], [r2 + 1, s2], [r2, s2 + 1], [r2, s2 + 1], [r2 + 1, s2], [r2 + 1, s2 + 1]]:
				var rr := int(qp[0])
				var ss := int(qp[1])
				var vp: Vector3 = outer_p[rr][ss]
				st.set_normal(outer_n[rr][ss])
				st.set_uv(Vector2(float(ss) / float(segs) * 5.0, float(rr) / float(rings) * 3.0))
				st.add_vertex(vp)
	# Sunken inner crater bowl
	var throat_c := Vector3(0.0, height_m * 0.52, 0.0)
	for s3: int in range(segs):
		var p0: Vector3 = outer_p[rings][s3]
		var p1: Vector3 = outer_p[rings][s3 + 1]
		var n_in := ((p0 - throat_c).cross(p1 - throat_c)).normalized()
		for vp2: Vector3 in [p0, throat_c, p1]:
			st.set_normal(n_in)
			st.set_uv(Vector2(vp2.x, vp2.z) * 0.25)
			st.add_vertex(vp2)
	st.generate_tangents()

	var cmi := MeshInstance3D.new()
	cmi.name = "HeadventSpatterCone_%d" % idx
	cmi.mesh = st.commit()
	cmi.material_override = scoria_mat
	cmi.position = Vector3(cx, gy, cz)
	parent.add_child(cmi)

	for pi: int in range(4):
		var qm := QuadMesh.new()
		var sz := base_r * (0.65 + 0.28 * float(pi))
		qm.size = Vector2(sz, sz)
		var smi := MeshInstance3D.new()
		smi.name = "HeadventFumaroleSteam_%d_%d" % [idx, pi]
		smi.mesh = qm
		smi.material_override = steam_mat
		smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		smi.position = Vector3(cx + float(pi - 1) * 0.8, gy + height_m + 0.6 + float(pi) * 1.8, cz)
		parent.add_child(smi)


static func _spawn_trade_goods_and_plaque(
	parent: Node3D,
	sampler: RefCounted,
	anchor: Vector2,
	station_id: String,
	mats: Dictionary
) -> int:
	var tx0 := anchor.x + 4.8
	var tz0 := anchor.y - 4.0
	var specs := [
		["freedmans_bronze_torcs", Vector2(0.0, 0.0), Vector3(0.92, 0.40, 0.66), "bronze_torc"],
		["four_arm_forged_iron_arms", Vector2(1.45, 0.20), Vector3(1.15, 0.44, 0.62), "forged_iron"],
		["vrivolci_plaid_wool", Vector2(2.85, -0.15), Vector3(0.95, 0.58, 0.72), "plaid_wool"],
		["cork_oak_bark_slabs", Vector2(0.55, 1.35), Vector3(1.18, 0.46, 0.74), "cork_slab"],
		["paddy_rice_taro_sacks", Vector2(2.10, 1.45), Vector3(0.72, 0.68, 0.72), "paddy_bund"],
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
		mi.name = "GsTradeCargo_%s" % str(sr[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.10, mats[str(sr[3])] as Material, 4301 + si, 10, 6)
		mi.material_override = mats[str(sr[3])] as Material
		mi.position = Vector3(px, py + sz.y * 0.42 - 0.06, pz)
		mi.set_meta("trade_good", str(sr[0]))
		parent.add_child(mi)
		placed += 1

	# Non-ASCII `KScript` Vrivolci Trilithon Stele (`0` English Label3Ds!)
	var sx := tx0 - 1.35
	var sz_p := tz0 + 0.60
	var sy := float(sampler.call("terrain_h", sx, sz_p))
	var stele := MeshInstance3D.new()
	stele.name = "GsKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.82, 1.75, 0.36), 0.07, mats["ti_basalt"] as Material, 4399, 10, 8)
	stele.position = Vector3(sx, sy + 0.62, sz_p)
	parent.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "GsKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.56, 0.38)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat("vrivolci " + station_id)
	pq.position = Vector3(sx, sy + 0.96, sz_p + 0.22)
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
	grp.name = "Greenstep5StageFlora"
	parent.add_child(grp)

	var weights: Dictionary = {}
	match station_id:
		"tallwalls":
			weights = {
				"sprawloak": 75, "corkoak": 65, "coilbark": 65, "spiraltrumpet": 55, "crozierfern": 85,
				"fern": 160, "mossC": 180, "mossH": 120, "begonia": 95, "rhodo": 85,
				"bamboo": 75, "collichen": 120, "orchid": 80, "spikemoss": 110,
			}
		"gatestep":
			weights = {
				"sprawloak": 85, "corkoak": 70, "crozierfern": 95, "fern": 165, "mossC": 170,
				"sedge": 140, "grass": 150, "ginger": 95, "bamboo": 85, "cress": 110,
				"clover": 95, "wetaro": 90,
			}
		"loamstep":
			weights = {
				"corkoak": 75, "sprawloak": 65, "crozierfern": 85, "rice": 240, "taro": 180,
				"wetaro": 135, "ginger": 110, "bamboo": 95, "sedge": 130, "grass": 140,
				"cress": 95, "clover": 110,
			}
		"rilleforge":
			# Inside Da-Holwey lava-tube gallery: flora clusters ONLY under the 90 m open collapse skylight (`r < 46 m`, `0` glow!)
			weights = {
				"crozierfern": 28, "fern": 95, "mossC": 135, "mossH": 85,
				"spikemoss": 90, "cress": 75, "collichen": 80, "begonia": 55,
			}
		"cloudstep":
			weights = {
				"coilbark": 95, "spiraltrumpet": 85, "crozierfern": 90, "giant_groundsel": 55,
				"fern": 155, "mossC": 175, "mossH": 135, "rhodo": 110, "orchid": 115,
				"clubmoss": 110, "spikemoss": 115, "collichen": 110,
			}
		_:
			weights = {
				"giant_groundsel": 125, "spiraltrumpet": 45, "sedge": 180, "grass": 175,
				"mossC": 160, "clubmoss": 125, "rhodo": 95, "collichen": 130, "clover": 85,
			}

	var rng := KRand.Stream.new(0x4753464C + station_id.hash())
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
			if station_id == "rilleforge":
				# Strictly confined to the 90 m natural collapse skylight cone (`r < 44 m`)!
				var sa := rng.next() * TAU
				var sr := sqrt(rng.next()) * 42.0
				px = clampf(cos(sa) * sr, -16.5, 16.5)
				pz = sin(sa) * sr

			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if wy > py - (0.04 if sp in ["rice", "taro", "wetaro", "cress"] else 0.14):
				continue

			var hit_avoid := false
			for av: Vector3 in avoid_2d:
				if Vector2(px - av.x, pz - av.y).length() < av.z:
					hit_avoid = true
					break
			if hit_avoid:
				continue

			var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
			if nrm.y < (0.72 if is_tree else 0.55):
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

			var xf := _grounded_xform(px, py - 0.04, pz, nrm, rng.next() * TAU, 0.86 + 0.32 * rng.next(), 0.16 if is_tree else 0.58)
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
			mmi.name = "GsFlora_%s_s%d" % [sp, stg_i]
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
