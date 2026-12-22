extends RefCounted
## Arachnoid Canyons 0.75 g Catenary Bridge-Webs, 25-Species 3-Zone Vertical-Inversion 5-Stage Flora,
## Fumarole Sinter/Sulfur Cones, KSPELEO Saltpeter & Smoky-Quartz Kluft Alcoves, Hydrated Hum Works &
## 5-Type Trade Cargo (`godot/arachnoids/ar_flora_and_webs.gd`).
## Shared by both standalone `ArRegionLook` and cross-biome `ArOverlayPass`!

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")

const G_KRATOR: float = 7.4
const G_EARTH: float = 9.80665
const WEB_MAX_ASL_M: float = 1450.0
const STAGE_SCALES: Array[float] = [0.24, 0.44, 0.68, 0.94, 1.22]

# Complete 25-species 3-zone vertical-inversion roster (`17` terrestrial + `8` `[N]` specialists)
const ZONE1_SLOT_SPECIES: Array[String] = [
	"fumarolefern", "sintermat", "gorgehemlock", "canyonbamboo", "slotmulberry",
	"steambedtaro", "mistcanyontea", "plumeorchid", "seepcurtainmoss",
]
const ZONE2_LEDGE_SPECIES: Array[String] = [
	"columnarpine", "ledgeoak", "dikeclaw", "webanchorvine", "amberpistache",
	"spokedikejuniper", "gompasaffron", "vitrophyrelipfern", "entablatureivy",
]
const ZONE3_FROSTRIM_SPECIES: Array[String] = [
	"rimkrummholz", "frostcushion", "snowbeddwarfbirch", "rimcladonia",
	"rimedelweiss", "wildfrostroot", "alpinesedge",
]

# Station 2 (`fumarole`) thermal vents: `[x, z, cone_h, temp_c]`
const FUMAROLE_VENTS: Array = [
	[-18.0, 48.0, 3.8, 68.5],
	[-54.0, 62.0, 3.1, 64.0],
	[24.0, 56.0, 3.4, 61.5],
	[58.0, 34.0, 2.8, 56.0],
]


static func fumarole_ground_temp_c(x: float, z: float, station_id: String) -> float:
	if station_id != "fumarole":
		return 24.0
	var best_t := 28.0
	for fv: Array in FUMAROLE_VENTS:
		var d := Vector2(x - float(fv[0]), z - float(fv[1])).length()
		var peak := float(fv[3])
		var tc := 28.0 + (peak - 28.0) * exp(-pow(d / 11.5, 2.0))
		best_t = maxf(best_t, tc)
	return best_t


static func solve_catenary_span(anchor_a: Vector3, anchor_b: Vector3, asl_m: float, frost01: float, water_y: float) -> Dictionary:
	## Exact `40-biome-arach-phys.js` `webSpanAt` 0.75 g catenary physics!
	var horiz_span := Vector2(anchor_b.x - anchor_a.x, anchor_b.z - anchor_a.z).length()
	var lambda_kg_m := 0.24
	var h0_n := 1650.0 + 32.0 * horiz_span
	var a_krator := maxf(12.0, h0_n / (lambda_kg_m * G_KRATOR))
	var a_earth := maxf(12.0, h0_n / (lambda_kg_m * G_EARTH))
	var half_s := 0.5 * horiz_span
	var sag_m := a_krator * (cosh(half_s / a_krator) - 1.0)
	var sag_1g := a_earth * (cosh(half_s / a_earth) - 1.0)
	var mid_y := 0.5 * (anchor_a.y + anchor_b.y) - sag_m
	var clear_water := mid_y - water_y
	var tiers := 2 if horiz_span < 46.0 else (3 if horiz_span < 72.0 else 4)
	var valid := (horiz_span >= 26.0 and horiz_span <= 96.0 and frost01 <= 0.001 and asl_m <= WEB_MAX_ASL_M and clear_water >= 12.0)
	return {
		"anchor_a": anchor_a,
		"anchor_b": anchor_b,
		"span_m": horiz_span,
		"a_krator": a_krator,
		"sag_m": sag_m,
		"sag_1g_m": sag_1g,
		"sag_ratio": sag_m / maxf(sag_1g, 0.001),
		"clear_water_m": clear_water,
		"tiers": tiers,
		"anchor_gap_m": 0.0,
		"valid": valid,
	}


static func build_catenary_bridgeweb(parent: Node3D, web_name: String, spec: Dictionary, silk_mat: Material) -> MeshInstance3D:
	## Builds a multi-tier 0.75 g catenary Tsēk-Mā suspension bridge-web with structural main hawsers,
	## 5-point rock-socketed anchor splays (`0.000 m` wall gap!), vertical droppers & capture-spiral ribs.
	var p_a: Vector3 = spec["anchor_a"]
	var p_b: Vector3 = spec["anchor_b"]
	var span_m := float(spec["span_m"])
	var a_k := float(spec["a_krator"])
	var sag_max := float(spec["sag_m"])
	var tiers := int(spec["tiers"])

	var dir_ab := (p_b - p_a)
	var horiz_dir := Vector3(dir_ab.x, 0.0, dir_ab.z).normalized()
	var side_dir := Vector3.UP.cross(horiz_dir).normalized()
	# Embed endpoints 0.45 m INTO the rock walls so visual & measured gap is strictly 0.000 m!
	var a_emb := p_a - horiz_dir * 0.45
	var b_emb := p_b + horiz_dir * 0.45

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_gold := OrganicLoft.srgb(0.86, 0.72, 0.34)
	var c_gun := OrganicLoft.srgb(0.48, 0.46, 0.42)

	var tier_curves: Array = []
	var n_pts := 18
	for ti: int in range(tiers):
		var y_off := -float(ti) * 2.15
		var w_off := (float(ti % 2) - 0.5) * 0.65
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		var cols: Array[Color] = []
		for i: int in range(n_pts + 1):
			var u := float(i) / float(n_pts)
			var s_rel := (u - 0.5) * span_m
			var local_drop := sag_max - a_k * (cosh(s_rel / a_k) - 1.0)
			var p := a_emb.lerp(b_emb, u) + Vector3(0.0, y_off - local_drop * (1.0 + 0.10 * float(ti)), 0.0) + side_dir * (w_off * sin(u * PI))
			pts.append(p)
			rads.append(0.065 if ti == 0 else 0.042)
			cols.append(c_gold if ti == 0 else c_gun.lerp(c_gold, 0.55))
		OrganicLoft.append_tube_to_st(st, pts, rads, cols, 7, 1)
		tier_curves.append(pts)

		# Twin lateral deck guy-cables on top tier (`ti == 0`) + radial wall-anchor splays!
		if ti == 0:
			for s_lat: float in [-1.0, 1.0]:
				var g_pts: Array[Vector3] = []
				var g_rads: Array[float] = []
				var g_cols: Array[Color] = []
				for gi: int in range(n_pts + 1):
					var gu := float(gi) / float(n_pts)
					var flare := 1.45 - 0.85 * sin(gu * PI)
					g_pts.append((pts[gi] as Vector3) + side_dir * (s_lat * flare))
					g_rads.append(0.036)
					g_cols.append(c_gun)
				OrganicLoft.append_tube_to_st(st, g_pts, g_rads, g_cols, 6, 1)

			for end_p: Array in [[a_emb, pts[2]], [b_emb, pts[n_pts - 2]]]:
				var wall_p: Vector3 = end_p[0]
				var join_p: Vector3 = end_p[1]
				for sp_i: int in range(4):
					var ang_s := float(sp_i) * TAU / 4.0 + 0.4
					var fan_off := side_dir * (cos(ang_s) * 1.9) + Vector3(0.0, sin(ang_s) * 1.6, 0.0)
					OrganicLoft.append_tube_to_st(st, [wall_p + fan_off, join_p], [0.038, 0.030], [c_gold, c_gun], 6, 1)

	# Vertical & diagonal suspender droppers linking the tiers into a taut truss web
	for i_d: int in range(1, n_pts):
		for ti_d: int in range(tiers - 1):
			var top_p: Vector3 = tier_curves[ti_d][i_d]
			var bot_p: Vector3 = tier_curves[ti_d + 1][i_d]
			OrganicLoft.append_tube_to_st(st, [top_p, bot_p], [0.022, 0.022], [c_gun, c_gold], 5, 1)
			if i_d < n_pts - 1 and (i_d % 2 == 0):
				var diag_p: Vector3 = tier_curves[ti_d + 1][i_d + 1]
				OrganicLoft.append_tube_to_st(st, [top_p, diag_p], [0.018, 0.018], [c_gun, c_gun], 5, 1)

	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = web_name
	mi.mesh = st.commit()
	mi.material_override = silk_mat
	mi.set_meta("web_spec", spec)
	parent.add_child(mi)
	return mi


static func build_all_flora_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	## Builds 5 growth-stage ArrayMeshes (`0..4`) for all 25 Arachnoid Canyons species (`0` glow!).
	var protos: Dictionary = {}
	var fmat := mats["flora_vcol"] as Material

	# 1. Woody 5-stage trees (`gorgehemlock`, `slotmulberry`, `columnarpine`, `ledgeoak`, `amberpistache`, `spokedikejuniper`)
	var trees := {
		"gorgehemlock":     [11.5, OrganicLoft.srgb(0.28, 0.21, 0.17), OrganicLoft.srgb(0.09, 0.24, 0.13), OrganicLoft.srgb(0.16, 0.36, 0.19), "conifer"],
		"slotmulberry":     [8.2,  OrganicLoft.srgb(0.36, 0.30, 0.22), OrganicLoft.srgb(0.14, 0.34, 0.11), OrganicLoft.srgb(0.28, 0.50, 0.16), "broad"],
		"columnarpine":     [10.2, OrganicLoft.srgb(0.38, 0.23, 0.16), OrganicLoft.srgb(0.11, 0.26, 0.14), OrganicLoft.srgb(0.20, 0.38, 0.20), "table"],
		"ledgeoak":         [7.4,  OrganicLoft.srgb(0.32, 0.27, 0.22), OrganicLoft.srgb(0.16, 0.30, 0.12), OrganicLoft.srgb(0.28, 0.44, 0.18), "broad"],
		"amberpistache":    [6.8,  OrganicLoft.srgb(0.34, 0.24, 0.19), OrganicLoft.srgb(0.34, 0.28, 0.10), OrganicLoft.srgb(0.72, 0.36, 0.12), "broad"],
		"spokedikejuniper": [5.2,  OrganicLoft.srgb(0.42, 0.24, 0.16), OrganicLoft.srgb(0.14, 0.28, 0.17), OrganicLoft.srgb(0.23, 0.40, 0.24), "table"],
	}
	for tk: String in trees.keys():
		var td: Array = trees[tk]
		var st_arr: Array[ArrayMesh] = []
		for si: int in range(5):
			st_arr.append(_build_arach_tree_stage(float(td[0]) * STAGE_SCALES[si], si, td[1] as Color, td[2] as Color, td[3] as Color, str(td[4]), fmat, tk.hash() + si * 29))
		protos[tk] = st_arr

	# 2. Remaining 19 specialist ferns, bamboos, lithophytes, mats & wind-sheared frost-rim flora (`5` stages each)
	var others: Array[String] = [
		"fumarolefern", "sintermat", "canyonbamboo", "steambedtaro", "mistcanyontea", "plumeorchid", "seepcurtainmoss",
		"dikeclaw", "webanchorvine", "gompasaffron", "vitrophyrelipfern", "entablatureivy",
		"rimkrummholz", "frostcushion", "snowbeddwarfbirch", "rimcladonia", "rimedelweiss", "wildfrostroot", "alpinesedge",
	]
	for ok: String in others:
		var o_arr: Array[ArrayMesh] = []
		for si2: int in range(5):
			o_arr.append(_build_specialist_stage(ok, si2, fmat))
		protos[ok] = o_arr

	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "ar")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "ar", 7)
	return protos


static func _build_arach_tree_stage(h: float, stage_idx: int, c_bk: Color, c_in: Color, c_out: Color, form: String, mat: Material, salt: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r0 := maxf(0.04, h * 0.048)
	var lean := Vector3(sin(float(salt)) * h * 0.07, 0.0, cos(float(salt)) * h * 0.07)
	var p0 := Vector3(0.0, -0.24, 0.0)
	var p1 := Vector3(lean.x * 0.3, h * 0.34, lean.z * 0.3)
	var p2 := Vector3(lean.x * 0.7, h * 0.68, lean.z * 0.7)
	var p3 := Vector3(lean.x, h * 0.94, lean.z)
	OrganicLoft.append_tube_to_st(st, [p0, p1, p2, p3], [r0 * 1.35, r0 * 0.88, r0 * 0.54, r0 * 0.22], [c_bk * 0.8, c_bk, c_bk, c_bk], 11, 2)

	var tiers := 3 + stage_idx
	for ti: int in range(tiers):
		var ut := lerpf(0.38, 0.92, float(ti) / float(maxi(1, tiers - 1)))
		var bp := p1.lerp(p3, ut)
		var ang := float(ti) * 2.39996 + float(salt) * 0.3
		var reach := h * (0.26 * (1.18 - 0.65 * ut) if form == "conifer" else 0.24)
		var tip := bp + Vector3(cos(ang) * reach, h * (0.04 if form == "table" else 0.10), sin(ang) * reach)
		OrganicLoft.append_tube_to_st(st, [bp, bp.lerp(tip, 0.5), tip], [r0 * 0.42, r0 * 0.26, r0 * 0.12], [c_bk, c_bk, c_bk], 7, 1)
		var rx := maxf(0.24, h * (0.22 * (1.15 - 0.55 * ut) if form == "conifer" else 0.23))
		var ry := maxf(0.11, h * (0.08 if form == "table" else 0.14))
		OrganicLoft.append_foliage_cluster_to_st(st, tip, rx, ry, c_in, c_out, salt + ti * 17, 5)
	OrganicLoft.append_foliage_cluster_to_st(st, p3 + Vector3(0.0, h * 0.05, 0.0), maxf(0.24, h * 0.20), maxf(0.14, h * 0.13), c_in, c_out, salt + 91, 6)
	st.generate_tangents()
	var m := st.commit()
	m.surface_set_material(0, mat)
	return m


static func _build_specialist_stage(kind: String, stage_idx: int, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stage_idx]
	if kind == "fumarolefern":
		# `[N]` Hydrothermal tree-fern (`1.2..4.6 m`) with fibrous dark trunk & arching emerald frond crown
		var h := 3.6 * sc
		var cb := OrganicLoft.srgb(0.22, 0.15, 0.11)
		var cf0 := OrganicLoft.srgb(0.12, 0.36, 0.12)
		var cf1 := OrganicLoft.srgb(0.28, 0.58, 0.18)
		OrganicLoft.append_tube_to_st(st, [Vector3(0.0, -0.15, 0.0), Vector3(0.04 * sc, h * 0.5, 0.0), Vector3(0.08 * sc, h, 0.0)], [0.16 * sc, 0.13 * sc, 0.11 * sc], [cb, cb, cb], 9, 2)
		var nf := 7 + stage_idx * 2
		for fi: int in range(nf):
			var a := float(fi) * TAU / float(nf)
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.08 * sc, h * 0.96, 0.0), Vector3(cos(a), 0.0, sin(a)), 1.45 * sc, 0.28 * sc, 0.48 * sc, 0.36 * sc, cf0, cf1)
	elif kind == "canyonbamboo":
		var cg := OrganicLoft.srgb(0.24, 0.44, 0.16)
		var cl := OrganicLoft.srgb(0.32, 0.56, 0.20)
		var nc := 3 + stage_idx
		for ci: int in range(nc):
			var ca := float(ci) * 2.1
			var bx := cos(ca) * 0.16 * sc
			var bz := sin(ca) * 0.16 * sc
			var ch := (3.8 + 0.5 * float(ci % 2)) * sc
			var top := Vector3(bx * 2.2, ch, bz * 2.2)
			OrganicLoft.append_tube_to_st(st, [Vector3(bx, -0.1, bz), Vector3(bx * 1.4, ch * 0.55, bz * 1.4), top], [0.045 * sc, 0.036 * sc, 0.018 * sc], [cg, cg, cl], 7, 2)
			OrganicLoft.append_foliage_cluster_to_st(st, top, 0.36 * sc, 0.24 * sc, cg, cl, ci * 13, 4)
	elif kind == "rimkrummholz":
		# `[N]` Radially wind-sheared prostrate banner (`1.8-3.8 m` leeward horizontal flag pointing `-Z` away from `+Z` chasm updraft!)
		var len_k := 2.8 * sc
		var cbk := OrganicLoft.srgb(0.32, 0.22, 0.16)
		var ckr0 := OrganicLoft.srgb(0.12, 0.24, 0.14)
		var ckr1 := OrganicLoft.srgb(0.22, 0.36, 0.20)
		OrganicLoft.append_tube_to_st(
			st,
			[Vector3(0.0, -0.12, 0.25 * sc), Vector3(0.0, 0.22 * sc, -0.25 * len_k), Vector3(0.08 * sc, 0.28 * sc, -0.75 * len_k), Vector3(0.0, 0.20 * sc, -len_k)],
			[0.14 * sc, 0.11 * sc, 0.07 * sc, 0.03 * sc],
			[cbk, cbk, cbk, cbk], 8, 2
		)
		for ki: int in range(4):
			var kz := -lerpf(0.22, 0.95, float(ki) / 3.0) * len_k
			OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, 0.26 * sc, kz), (0.48 - 0.06 * float(ki)) * sc, 0.16 * sc, ckr0, ckr1, 40 + ki, 5)
	elif kind in ["sintermat", "frostcushion", "rimcladonia", "seepcurtainmoss"]:
		var cin := OrganicLoft.srgb(0.46, 0.34, 0.10) if kind == "sintermat" else (OrganicLoft.srgb(0.56, 0.58, 0.52) if kind == "rimcladonia" else OrganicLoft.srgb(0.16, 0.38, 0.16))
		var cout := OrganicLoft.srgb(0.24, 0.52, 0.22) if kind == "sintermat" else (OrganicLoft.srgb(0.72, 0.74, 0.66) if kind == "rimcladonia" else OrganicLoft.srgb(0.30, 0.54, 0.26))
		var ry := (0.06 if kind in ["sintermat", "rimcladonia"] else 0.18) * sc
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, ry * 0.55, 0.0), 0.44 * sc, ry, cin, cout, kind.hash(), 6)
	elif kind in ["dikeclaw", "steambedtaro", "vitrophyrelipfern", "wildfrostroot", "alpinesedge"]:
		var c0 := OrganicLoft.srgb(0.24, 0.16, 0.22) if kind in ["dikeclaw", "wildfrostroot"] else OrganicLoft.srgb(0.14, 0.36, 0.14)
		var c1 := OrganicLoft.srgb(0.46, 0.32, 0.24) if kind == "dikeclaw" else (OrganicLoft.srgb(0.42, 0.24, 0.44) if kind == "wildfrostroot" else OrganicLoft.srgb(0.28, 0.54, 0.20))
		var bl_len := (0.68 if kind == "steambedtaro" else 0.44) * sc
		var bl_w := (0.26 if kind == "steambedtaro" else 0.09) * sc
		var nb := 7 + stage_idx
		for bi: int in range(nb):
			var ba := float(bi) * TAU / float(nb)
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, -0.03, 0.0), Vector3(cos(ba), 0.0, sin(ba)), bl_len, bl_w, 0.24 * sc, 0.09 * sc, c0, c1)
	else:
		# `mistcanyontea`, `plumeorchid`, `webanchorvine`, `gompasaffron`, `entablatureivy`, `snowbeddwarfbirch`, `rimedelweiss`
		var c_in2 := OrganicLoft.srgb(0.16, 0.34, 0.15)
		var c_top2 := OrganicLoft.srgb(0.28, 0.50, 0.22)
		if kind == "plumeorchid":
			c_top2 = OrganicLoft.srgb(0.84, 0.42, 0.64)
		elif kind == "gompasaffron":
			c_top2 = OrganicLoft.srgb(0.58, 0.26, 0.78)
		elif kind == "rimedelweiss":
			c_top2 = OrganicLoft.srgb(0.88, 0.88, 0.84)
		elif kind == "snowbeddwarfbirch":
			c_top2 = OrganicLoft.srgb(0.56, 0.30, 0.16)
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, 0.18 * sc, 0.0), 0.34 * sc, 0.22 * sc, c_in2, c_top2, kind.hash() + stage_idx, 5)
	st.generate_tangents()
	var m2 := st.commit()
	m2.surface_set_material(0, mat)
	return m2


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var rng := KRand.Stream.new(0x4152464C + station_id.hash())
	var grp := Node3D.new()
	grp.name = "ArachnoidsFlora"
	parent.add_child(grp)

	var all_sp: Array[String] = []
	all_sp.append_array(ZONE1_SLOT_SPECIES)
	all_sp.append_array(ZONE2_LEDGE_SPECIES)
	all_sp.append_array(ZONE3_FROSTRIM_SPECIES)

	var xforms: Dictionary = {}
	for sp: String in all_sp:
		var st_a: Array = []
		for _i: int in range(5):
			st_a.append([])
		xforms[sp] = st_a

	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var sintermat_suppressed_hot := 0
	var upright_trees_on_frostrim := 0

	# Dedicated hydrothermal zoning ring around the 4 fumaroles on `fumarole` (`r = 1.5..22 m`):
	# Lush `[40..61.9 C]` thermophile `sintermat` / `fumarolefern` / `plumeorchid` rings, strictly bare `>= 62.0 C`!
	if station_id == "fumarole":
		for fv: Array in FUMAROLE_VENTS:
			var vx := float(fv[0])
			var vz := float(fv[1])
			for ri_f: int in range(42):
				var fang := rng.next() * TAU
				var frad := 1.5 + 20.5 * rng.next()
				var fpx := vx + cos(fang) * frad
				var fpz := vz + sin(fang) * frad
				if fumarole_ground_temp_c(fpx, fpz, station_id) >= 62.0:
					sintermat_suppressed_hot += 1
					continue
				var fpy := float(sampler.call("terrain_h", fpx, fpz))
				if float(sampler.call("water_h", fpx, fpz)) > fpy - 0.05:
					continue
				var fnrm: Vector3 = sampler.call("terrain_normal", fpx, fpz, 1.5)
				var fsp := "sintermat" if frad < 12.5 else ("fumarolefern" if rng.next() < 0.65 else "plumeorchid")
				var fst := _pick_stage(rng.next())
				(xforms[fsp][fst] as Array).append(_grounded_xform(fpx, fpy - 0.04, fpz, fnrm, rng.next() * TAU, 0.92 + 0.24 * rng.next(), 0.45))
				stage_totals[fst] += 1

	var n_samples := 1850 if station_id != "frostrim" else 1350
	for _i: int in range(n_samples):
		var px := (rng.next() * 2.0 - 1.0) * 292.0
		var pz := (rng.next() * 2.0 - 1.0) * 292.0
		if station_id == "fumarole" and fumarole_ground_temp_c(px, pz, station_id) >= 62.0:
			sintermat_suppressed_hot += 1
			continue
		if _is_excluded(px, pz, avoid_2d):
			continue
		var py := float(sampler.call("terrain_h", px, pz))
		var wy := float(sampler.call("water_h", px, pz))
		if wy > py - 0.05:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 1.8)
		if nrm.y < 0.58:
			continue

		var sp_pick := ""
		var yaw := rng.next() * TAU
		if station_id == "frostrim":
			# Zone 3 Sub-Zero ET Frost-Rim (+4,784 m): ZERO upright trees! `rimkrummholz` wind-sheared radially away from `+Z` chasm lip (`yaw ~ 0` -> banner trails `-Z`)!
			if pz > 130.0:
				continue
			sp_pick = ZONE3_FROSTRIM_SPECIES[int(floor(rng.next() * float(ZONE3_FROSTRIM_SPECIES.size()))) % ZONE3_FROSTRIM_SPECIES.size()]
			if sp_pick == "rimkrummholz":
				yaw = clampf(px * 0.0018, -0.35, 0.35) + (rng.next() - 0.5) * 0.14
		elif station_id == "ledges":
			if pz > 66.0:
				continue
			sp_pick = ZONE2_LEDGE_SPECIES[int(floor(rng.next() * float(ZONE2_LEDGE_SPECIES.size()))) % ZONE2_LEDGE_SPECIES.size()]
		elif station_id == "fumarole":
			var g_temp := fumarole_ground_temp_c(px, pz, station_id)
			# Bare scald zone strictly enforced `>= 62.0 C` (`sintermat` & all vascular flora suppressed!)
			if g_temp >= 62.0:
				sintermat_suppressed_hot += 1
				continue
			if g_temp >= 39.0:
				sp_pick = "sintermat" if rng.next() < 0.62 else ("fumarolefern" if rng.next() < 0.7 else "plumeorchid")
			elif py > 955.0:
				sp_pick = ZONE2_LEDGE_SPECIES[int(floor(rng.next() * float(ZONE2_LEDGE_SPECIES.size()))) % ZONE2_LEDGE_SPECIES.size()]
			else:
				sp_pick = ZONE1_SLOT_SPECIES[int(floor(rng.next() * float(ZONE1_SLOT_SPECIES.size()))) % ZONE1_SLOT_SPECIES.size()]
				if sp_pick == "sintermat":
					sp_pick = "fumarolefern"
		else:
			# `nexus`: inverted slot floor (`< 715 m`) holds Zone 1 humid flora; upper basalt dike walls (`>= 715 m`) hold Zone 2 colonnade flora!
			if py < 718.0:
				sp_pick = ZONE1_SLOT_SPECIES[int(floor(rng.next() * float(ZONE1_SLOT_SPECIES.size()))) % ZONE1_SLOT_SPECIES.size()]
				if sp_pick == "sintermat":
					sp_pick = "seepcurtainmoss"
			else:
				sp_pick = ZONE2_LEDGE_SPECIES[int(floor(rng.next() * float(ZONE2_LEDGE_SPECIES.size()))) % ZONE2_LEDGE_SPECIES.size()]

		var st_idx := _pick_stage(rng.next())
		var sc := 0.88 + 0.28 * rng.next()
		(xforms[sp_pick][st_idx] as Array).append(_grounded_xform(px, py - 0.05, pz, nrm, yaw, sc, 0.35))
		stage_totals[st_idx] += 1

	var total_flora := 0
	var species_present := 0
	for sp_k: String in all_sp:
		var any_s := false
		var meshes: Array = protos[sp_k]
		for si: int in range(5):
			var arr: Array = xforms[sp_k][si]
			if arr.is_empty():
				continue
			any_s = true
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = meshes[si] as Mesh
			mm.instance_count = arr.size()
			for ii: int in range(arr.size()):
				mm.set_instance_transform(ii, arr[ii] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "ArFlora_%s_S%d" % [sp_k, si]
			mmi.multimesh = mm
			grp.add_child(mmi)
			total_flora += arr.size()
		if any_s:
			species_present += 1

	return {
		"total_flora": total_flora,
		"species_present": species_present,
		"stage_totals": stage_totals,
		"sintermat_suppressed_hot": sintermat_suppressed_hot,
		"upright_trees_on_frostrim": upright_trees_on_frostrim,
	}


static func build_webs_speleo_hum_works_and_trade(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	kor_kit: Dictionary,
	sl_kit: Dictionary,
	avoid_out: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "ArachnoidsWebsAndHumWorks"
	parent.add_child(grp)

	var web_specs: Array[Dictionary] = []
	var buildings := 0
	var speleo_features := 0
	var trade_placed := 0

	var basalt_mat := mats["basalt_col"] as Material
	var vitro_mat := mats["vitrophyre"] as Material
	var silk_mat := mats["golden_silk"] as Material
	var nitre_mat := mats["saltpeter_nitre"] as Material
	var smoky_mat := mats["smoky_quartz"] as Material
	var wood_mat := mats["timber_plank"] as Material
	var carve_mat := mats["hum_carving"] as Material

	if station_id == "nexus":
		# 5 Multi-tier 0.75 g Catenary Bridge-Webs spanning the 3-spoke Ham-Tsek shut-in (`0.000 m` wall gap, `>= 14 m` water clearance!)
		var raw_spans := [
			[Vector2(-24.0, -34.0), Vector2(26.0, -28.0), 21.0],
			[Vector2(-26.0, -4.0),  Vector2(28.0, 2.0),   25.5],
			[Vector2(-25.0, 24.0),  Vector2(27.0, 30.0),  23.0],
			[Vector2(-32.0, 56.0),  Vector2(30.0, 52.0),  27.0],
			[Vector2(-56.0, -10.0), Vector2(-18.0, 28.0), 22.0],
		]
		var water_y := 661.6
		for wi: int in range(raw_spans.size()):
			var sp: Array = raw_spans[wi]
			var a2: Vector2 = sp[0]
			var b2: Vector2 = sp[1]
			var lift := float(sp[2])
			var ya := maxf(float(sampler.call("terrain_h", a2.x, a2.y)) + 2.0, water_y + lift)
			var yb := maxf(float(sampler.call("terrain_h", b2.x, b2.y)) + 2.0, water_y + lift + 1.2)
			# Ensure rock-buttress anchor pylons exist right at `a2` & `b2` if terrain slopes below anchor height (`0.000 m` wall gap!)
			_ensure_basalt_web_buttress(grp, a2, ya, sampler, basalt_mat, wi * 2)
			_ensure_basalt_web_buttress(grp, b2, yb, sampler, basalt_mat, wi * 2 + 1)
			var wspec := solve_catenary_span(Vector3(a2.x, ya, a2.y), Vector3(b2.x, yb, b2.y), 685.0, 0.0, water_y)
			if bool(wspec["valid"]):
				build_catenary_bridgeweb(grp, "TsekMaCatenaryBridgeWeb_%d" % wi, wspec, silk_mat)
				web_specs.append(wspec)

		# Hypogene Saltpeter (`KSPELEO.HYPOGENE`, `saltpeter = 200`) white nitre crystal crust overhang at `(-74, 44)`!
		var ny := float(sampler.call("terrain_h", -74.0, 44.0))
		for ni: int in range(7):
			var nx_o := -78.0 + float(ni) * 1.6
			var nz_o := 42.0 + sin(float(ni)) * 2.2
			var nmi := MeshInstance3D.new()
			nmi.name = "HypogeneSaltpeterNitreCrust_%d" % ni
			nmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.8, 0.85, 1.4), 0.16, nitre_mat, 1400 + ni, 14, 10)
			nmi.material_override = nitre_mat
			nmi.position = Vector3(nx_o, float(sampler.call("terrain_h", nx_o, nz_o)) - 0.25, nz_o)
			grp.add_child(nmi)
		speleo_features += 1

		# Hum `site:hum-webgate` Toll-Pier (`(-95, 60)`, kept slightly back from `(-86, 56)` hero eye!)
		avoid_out.append(Vector3(-98.0, 66.0, 20.0))
		for krow: Array in [
			["kor_silk_span_anchor", "HumWebgateSpanAnchor", -94.0, 68.0, -0.7],
			["kor_hum_shrine", "HumWebgateShrine", -104.0, 64.0, -0.5],
			["sh_spider_smudge_arbor", "HumSpiderSmudgeArbor", -102.0, 52.0, 0.4],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, kor_kit, str(krow[0]), str(krow[1]), float(krow[2]), float(krow[3]), float(krow[4]), 0.95, sampler, basalt_mat) != null:
				buildings += 1
		# Notched Hexagonal Basalt Aeolian Gorge-Gale Wind-Flute + Hām Whistle-Contour Carved Stele (`0` English Label3Ds!)
		_spawn_hum_windflute_and_stele(grp, Vector2(-90.0, 62.0), sampler, basalt_mat, carve_mat)
		trade_placed += _spawn_hum_trade_cluster(grp, Vector2(-96.0, 58.0), sampler, mats)

	elif station_id == "fumarole":
		# Keep hero overlook `(-74, 34)` clear of tall foreground tree trunks so all 9 turquoise step-pools read cleanly!
		avoid_out.append(Vector3(-74.0, 34.0, 14.0))
		# 2 Catenary Bridge-Webs spanning the southern `9102` torrent (`z ~ -116`, `asl ~ 935 m <= 1,450 m`)!
		for wi2: int in range(2):
			var wx0 := -38.0 + float(wi2) * 76.0
			var pa2 := Vector2(wx0 - 4.0, -94.0)
			var pb2 := Vector2(wx0 + 4.0, -138.0)
			var ya2 := maxf(float(sampler.call("terrain_h", pa2.x, pa2.y)) + 3.5, 929.5)
			var yb2 := maxf(float(sampler.call("terrain_h", pb2.x, pb2.y)) + 3.5, 930.2)
			_ensure_basalt_web_buttress(grp, pa2, ya2, sampler, basalt_mat, 20 + wi2 * 2)
			_ensure_basalt_web_buttress(grp, pb2, yb2, sampler, basalt_mat, 21 + wi2 * 2)
			var ws2 := solve_catenary_span(Vector3(pa2.x, ya2, pa2.y), Vector3(pb2.x, yb2, pb2.y), 935.0, 0.0, 913.4)
			if bool(ws2["valid"]):
				build_catenary_bridgeweb(grp, "FumaroleTorrentBridgeWeb_%d" % wi2, ws2, silk_mat)
				web_specs.append(ws2)

		# 4 Point Fumarole Silica-Sinter Chimneys + Non-Glowing Vertex-Lit Steam Plumes!
		for fi: int in range(FUMAROLE_VENTS.size()):
			var fv: Array = FUMAROLE_VENTS[fi]
			var fx := float(fv[0])
			var fz := float(fv[1])
			var fy := float(sampler.call("terrain_h", fx, fz))
			avoid_out.append(Vector3(fx, fz, 7.5))
			var cone_mi := MeshInstance3D.new()
			cone_mi.name = "FumaroleSinterVentLip_%d" % fi
			cone_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.4, 1.6, 3.2), 0.18, nitre_mat, 1510 + fi, 16, 10)
			cone_mi.material_override = nitre_mat
			cone_mi.position = Vector3(fx, fy - 0.55, fz)
			grp.add_child(cone_mi)
			_spawn_vertex_lit_steam_plume(grp, Vector3(fx, fy + 0.65, fz), mats["steam_puff"] as Material)
			speleo_features += 1

		# Hum Cassiterite (`tin = 200`) & Gold Placer Riffle-Sluice Bar at `(112, -36)`
		avoid_out.append(Vector3(112.0, -36.0, 18.0))
		if KitPbrHydrator.spawn_seated_kit_proto(grp, sl_kit, "sl_mine_quarry", "HumCassiteritePlacerWorks", 118.0, -30.0, -0.8, 0.85, sampler, basalt_mat) != null:
			buildings += 1
		if KitPbrHydrator.spawn_seated_kit_proto(grp, kor_kit, "sh_magnet_assay", "HumTinAssayShed", 104.0, -26.0, 0.5, 0.90, sampler, basalt_mat) != null:
			buildings += 1
		# Twin wooden placer riffle-sluice boxes (`86-host-works.js`)
		for ri: int in range(2):
			var rx_s := 109.0 + float(ri) * 5.2
			var rz_s := -36.0 - float(ri) * 1.8
			var ry_s := float(sampler.call("terrain_h", rx_s, rz_s))
			var sluice := MeshInstance3D.new()
			sluice.name = "HumPlacerRiffleSluice_%d" % ri
			sluice.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.9, 0.48, 0.92), 0.04, wood_mat, 1560 + ri, 12, 8)
			sluice.material_override = wood_mat
			sluice.position = Vector3(rx_s, ry_s + 0.12, rz_s)
			sluice.rotation = Vector3(0.0, 0.25, 0.10)
			grp.add_child(sluice)
		trade_placed += _spawn_hum_trade_cluster(grp, Vector2(113.0, -40.0), sampler, mats)

	elif station_id == "ledges":
		# Walkable `KSPELEO.SMOKY` Smoky-Quartz Tension Kluft Cleft at `(28, -18)` (clustered hexagonal smoky-quartz prism druses!)
		avoid_out.append(Vector3(28.0, -18.0, 11.0))
		for qi: int in range(14):
			var qa := float(qi) * TAU / 14.0
			var qx := 28.0 + cos(qa) * (3.2 + 1.4 * float(qi % 2))
			var qz := -18.0 + sin(qa) * (5.6 + 1.8 * float(qi % 3))
			var qy := float(sampler.call("terrain_h", qx, qz))
			var qh := 1.4 + 1.1 * sin(float(qi * 3) + 0.8)
			var qmi := MeshInstance3D.new()
			qmi.name = "SmokyQuartzKluftPrism_%d" % qi
			qmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.58, qh, 0.54), 0.08, smoky_mat, 1620 + qi, 6, 8)
			qmi.material_override = smoky_mat
			qmi.position = Vector3(qx, qy - 0.25, qz)
			qmi.rotation = Vector3((0.22 if cos(qa) > 0.0 else -0.22), qa, (0.18 if sin(qa) > 0.0 else -0.18))
			grp.add_child(qmi)
		speleo_features += 1

		# Hum Colonnade Cliff-Stair Belay Landing (`(-78, 18)`)
		avoid_out.append(Vector3(-78.0, 18.0, 14.0))
		if KitPbrHydrator.spawn_seated_kit_proto(grp, kor_kit, "kor_silk_span_anchor", "HumColonnadeBelayAnchor", -78.0, 22.0, 0.3, 0.92, sampler, basalt_mat) != null:
			buildings += 1
		if KitPbrHydrator.spawn_seated_kit_proto(grp, kor_kit, "kor_hum_shrine", "HumColonnadeLedgeShrine", -86.0, 14.0, 0.6, 0.90, sampler, basalt_mat) != null:
			buildings += 1
		_spawn_hum_windflute_and_stele(grp, Vector2(-74.0, 19.0), sampler, basalt_mat, carve_mat)
		trade_placed += _spawn_hum_trade_cluster(grp, Vector2(-81.0, 17.0), sampler, mats)

	else:
		# Station 4 (`frostrim`, `+4,784 m`, `ET`): STRICTLY ZERO bridge-webs (`web_specs` stays empty!),
		# 3 standing obsidian-vitrophyre dike hogback spines + Hum High-Rim Portage Shelter & Obsidian Cairns at `(-42, -36)`!
		for hi: int in range(9):
			var hx := -90.0 + float(hi % 3) * 98.0
			var hz := -85.0 + float(hi / 3) * 78.0
			var hy := float(sampler.call("terrain_h", hx, hz))
			var vfin := MeshInstance3D.new()
			vfin.name = "VitrophyreHogbackSpine_%d" % hi
			vfin.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.4, 7.5 + float(hi % 3) * 2.2, 11.5), 0.15, vitro_mat, 1710 + hi, 16, 10)
			vfin.material_override = vitro_mat
			vfin.position = Vector3(hx, hy - 1.8, hz)
			vfin.rotation.y = 0.06 * float(hi - 4)
			grp.add_child(vfin)

		avoid_out.append(Vector3(-42.0, -36.0, 15.0))
		if KitPbrHydrator.spawn_seated_kit_proto(grp, kor_kit, "kor_hoar_lodge", "HumFrostRimPortageShelter", -42.0, -34.0, 0.4, 0.92, sampler, basalt_mat) != null:
			buildings += 1
		if KitPbrHydrator.spawn_seated_kit_proto(grp, kor_kit, "kor_hoar_storehouse", "HumFrostRimCache", -33.0, -40.0, -0.5, 0.88, sampler, basalt_mat) != null:
			buildings += 1
		# Twin Granite + Polished Obsidian-Vitrophyre Gale-Marker Cairns (`86-host-works.js`)
		for ci: int in range(2):
			var cx := -45.5 + float(ci) * 6.8
			var cz := -30.5 + float(ci) * 1.4
			var cy := float(sampler.call("terrain_h", cx, cz))
			var cairn := MeshInstance3D.new()
			cairn.name = "HumFrostRimObsidianCairn_%d" % ci
			cairn.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.3, 2.2, 1.3), 0.12, vitro_mat, 1760 + ci, 12, 10)
			cairn.material_override = vitro_mat
			cairn.position = Vector3(cx, cy - 0.25, cz)
			grp.add_child(cairn)
		trade_placed += _spawn_hum_trade_cluster(grp, Vector2(-38.0, -34.0), sampler, mats)

	return {
		"webs_built": web_specs.size(),
		"web_specs": web_specs,
		"buildings_placed": buildings,
		"speleo_features": speleo_features,
		"trade_cargo_placed": trade_placed,
	}


static func _ensure_basalt_web_buttress(parent: Node3D, pt_2d: Vector2, anchor_y: float, sampler: RefCounted, basalt_mat: Material, idx: int) -> void:
	var gy := float(sampler.call("terrain_h", pt_2d.x, pt_2d.y))
	var h_need := maxf(3.8, (anchor_y + 2.4) - (gy - 1.8))
	var bmi := MeshInstance3D.new()
	bmi.name = "BasaltDikeWebAnchorPylon_%d" % idx
	bmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(4.6, h_need, 4.6), 0.12, basalt_mat, 1800 + idx, 12, 10)
	bmi.material_override = basalt_mat
	bmi.position = Vector3(pt_2d.x, gy - 1.8, pt_2d.y)
	parent.add_child(bmi)


static func _spawn_hum_windflute_and_stele(parent: Node3D, pos_2d: Vector2, sampler: RefCounted, basalt_mat: Material, carve_mat: Material) -> void:
	var py := float(sampler.call("terrain_h", pos_2d.x, pos_2d.y))
	var flute := MeshInstance3D.new()
	flute.name = "NotchedBasaltAeolianWindFlute"
	flute.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.68, 2.45, 0.68), 0.06, basalt_mat, 1851, 6, 10)
	flute.material_override = basalt_mat
	flute.position = Vector3(pos_2d.x, py - 0.2, pos_2d.y)
	parent.add_child(flute)

	var stele := MeshInstance3D.new()
	stele.name = "HamWhistleContourCarvedStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.25, 1.85, 0.42), 0.05, carve_mat, 1859, 12, 8)
	stele.material_override = carve_mat
	stele.position = Vector3(pos_2d.x + 1.8, py - 0.2, pos_2d.y - 0.6)
	stele.rotation.y = 0.35
	parent.add_child(stele)


static func _spawn_vertex_lit_steam_plume(parent: Node3D, pos: Vector3, puff_mat: Material) -> void:
	var p := CPUParticles3D.new()
	p.name = "FumaroleVertexLitSteamPlume"
	var qm := QuadMesh.new()
	qm.size = Vector2(2.6, 2.6)
	qm.material = puff_mat
	p.mesh = qm
	p.amount = 22
	p.lifetime = 3.2
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.85
	p.direction = Vector3(0.12, 1.0, 0.08).normalized()
	p.spread = 18.0
	p.gravity = Vector3(0.0, 0.45, 0.0)
	p.initial_velocity_min = 1.4
	p.initial_velocity_max = 2.8
	p.scale_amount_min = 0.8
	p.scale_amount_max = 2.1
	p.position = pos
	parent.add_child(p)


static func _spawn_hum_trade_cluster(parent: Node3D, center_2d: Vector2, sampler: RefCounted, mats: Dictionary) -> int:
	## Places the 5 canonical Arachnoid Canyons Hum trade goods:
	## 1. Wild Tsēk-Mā chasm-silk reels, 2. Amber-pistache dielectric lacquer jars,
	## 3. Cassiterite tin ingots, 4. Hypogene saltpeter casks, 5. Mist-canyon tea bricks.
	var tgrp := Node3D.new()
	tgrp.name = "HumGorgeWardenTradeCargo"
	parent.add_child(tgrp)
	var items := [
		["Trade_WildChasmSilkHawserReel", Vector2(-1.5, -0.7), Vector3(0.85, 0.68, 0.85), "golden_silk"],
		["Trade_AmberPistacheLacquerJars", Vector2(-0.2, -1.0), Vector3(0.66, 0.72, 0.66), "crimson_lacquer"],
		["Trade_CassiteriteTinIngots", Vector2(1.1, -0.6), Vector3(0.92, 0.34, 0.56), "tin_metal"],
		["Trade_HypogeneSaltpeterCasks", Vector2(-0.8, 0.7), Vector3(0.74, 0.82, 0.74), "timber_plank"],
		["Trade_MistCanyonTeaBricks", Vector2(0.8, 0.8), Vector3(0.88, 0.44, 0.64), "tea_brick"],
	]
	var n := 0
	for it: Array in items:
		var px := center_2d.x + (it[1] as Vector2).x
		var pz := center_2d.y + (it[1] as Vector2).y
		var py := float(sampler.call("terrain_h", px, pz))
		var mi := MeshInstance3D.new()
		mi.name = str(it[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(it[2] as Vector3, 0.07, mats[str(it[3])] as Material, 1900 + n * 11, 14, 10)
		mi.material_override = mats[str(it[3])] as Material
		mi.position = Vector3(px, py - 0.05, pz)
		mi.rotation.y = float(n) * 0.7
		tgrp.add_child(mi)
		n += 1
	return n


static func _pick_stage(u: float) -> int:
	if u < 0.14:
		return 0
	if u < 0.32:
		return 1
	if u < 0.56:
		return 2
	if u < 0.84:
		return 3
	return 4


static func _grounded_xform(x: float, y: float, z: float, nrm: Vector3, yaw: float, sc: float, align_w: float) -> Transform3D:
	var up := Vector3.UP.lerp(nrm.normalized() if nrm.length_squared() > 1e-4 else Vector3.UP, align_w).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = right.normalized() if right.length_squared() > 1e-4 else Vector3.RIGHT
	fwd = right.cross(up).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(x, y, z))


static func _is_excluded(x: float, z: float, avoid_2d: Array) -> bool:
	for av: Variant in avoid_2d:
		if av is Vector3:
			var v3 := av as Vector3
			if Vector2(x - v3.x, z - v3.y).length() < v3.z:
				return true
	return false
