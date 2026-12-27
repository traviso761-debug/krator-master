extends RefCounted
## Ricochet Peaks Landforms, Inverted-Treeline 19-Species 5-Stage Boreal Flora (`0` Bioluminescence),
## Shatter-Cone Suevite Tors, Erebus Fumarolic Rime-Ice Chimneys, Meteoritic Fe-Ni-Au Veins,
## Boreal-Yuni `62 deg` Snow-Shingle Over-Roof Homesteads, *The Skippers* Bandit Toll-Gate + Spruce
## *Chevaux-de-Frise* Abatis & 5 Canonical Trade Goods (`godot/ricochetpeaks/rp_flora_and_craters.gd`).

const StationCamps := preload("res://krator/station_camps.gd")
const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_SPECIES: Array[String] = [
	"crater_spruce", "bowl_larch", "rim_juniper", "glass_pine", "paper_birch",
	"alder_willow", "nickel_heather", "frost_sedge", "shatter_fern", "suevite_moss",
	"steam_moss", "chimney_alga", "cloudberry", "bilberry", "fireweed",
	"monkshood", "melt_saxifrage", "rebound_cushion", "sulfur_mat",
]

const TREE_SPECIES: Array[String] = ["crater_spruce", "bowl_larch", "paper_birch"]

const STAGE_SCALES: Array[float] = [0.28, 0.52, 0.80, 1.00, 0.90]

# 6 boiling hydrothermal fumarole pools on `vents` (`[x, z, pool_rad, scald_rad, temp_c]`)
const VENTS_POOLS: Array = [
	[-26.0, -14.0, 5.2, 8.6, 72.0],
	[18.0, -24.0, 4.6, 7.8, 68.0],
	[34.0, 14.0, 5.8, 9.2, 74.0],
	[-12.0, 28.0, 4.2, 7.2, 65.0],
	[-48.0, 20.0, 3.8, 6.6, 63.0],
	[8.0, 46.0, 4.4, 7.4, 67.0],
]

# 4 meteoritic Fe-Ni-Au (`taenite`) veins cutting the glazed `tagamite` sheet on `glasssheet`
const FENI_VEINS: Array = [
	[-28.0, -18.0, 0.42, 18.0],
	[22.0, -26.0, -0.35, 21.0],
	[-14.0, 28.0, 0.78, 16.0],
	[38.0, 22.0, -0.62, 19.0],
]

# 5 hollow `7.4..13.2 m` Erebus fumarolic rime-ice chimneys on `highbowl` (`[x, z, base_r, height_m]`)
const EREBUS_CHIMNEYS: Array = [
	[-18.0, -16.0, 3.2, 12.6],
	[22.0, -12.0, 2.8, 10.4],
	[-6.0, 22.0, 3.5, 13.2],
	[36.0, 26.0, 2.5, 8.8],
	[-38.0, 18.0, 2.3, 7.4],
]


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
		var ring_p: Array[Vector3] = []
		var ring_n: Array[Vector3] = []
		for j: int in range(segs):
			var a := float(j) * TAU / float(segs)
			var nrm := (side * cos(a) + up_v * sin(a)).normalized()
			ring_p.append(pts[i] + nrm * rads[i])
			ring_n.append(nrm)
		rings.append(ring_p)
		nrms.append(ring_n)

	for i2: int in range(n - 1):
		var c0 := cols[i2]
		var c1 := cols[i2 + 1]
		var r0: Array = rings[i2]
		var r1: Array = rings[i2 + 1]
		var n0: Array = nrms[i2]
		var n1: Array = nrms[i2 + 1]
		for j2: int in range(segs):
			var jn := (j2 + 1) % segs
			var tri_p: Array[Vector3] = [r0[j2], r1[j2], r0[jn], r0[jn], r1[j2], r1[jn]]
			var tri_n: Array[Vector3] = [n0[j2], n1[j2], n0[jn], n0[jn], n1[j2], n1[jn]]
			var tri_c: Array[Color] = [c0, c1, c0, c0, c1, c1]
			for k: int in range(6):
				st.set_color(tri_c[k])
				st.set_normal(tri_n[k])
				st.add_vertex(tri_p[k])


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


static func _add_conifer_whorl(st: SurfaceTool, center: Vector3, rad: float, droop_y: float, boughs: int, col_in: Color, col_out: Color, flag_dir: Vector3 = Vector3.ZERO) -> void:
	for bi: int in range(boughs):
		var a := float(bi) * TAU / float(boughs) + center.y * 0.75
		if flag_dir.length_squared() > 0.01:
			var d := Vector3(sin(a), 0.0, cos(a))
			if d.dot(flag_dir) < -0.25:
				continue
		_add_curved_frond(st, center, a, 0.10, droop_y, rad, rad * 0.34, col_in, col_out, 4)


static func build_flora_prototypes(flora_mat: Material, allow_lplant: bool = true) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[Mesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage_mesh(sp, stg, flora_mat))
		protos[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "rp")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "rp", 7)
	return protos


static func _build_species_stage_mesh(sp: String, stg: int, mat: Material) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stg]
	var dead_k := 0.42 if stg == 4 else 0.0
	var c_bark := Color(0.28, 0.21, 0.16).lerp(Color(0.38, 0.36, 0.33), dead_k)
	var c_birch := Color(0.84, 0.81, 0.75).lerp(Color(0.56, 0.54, 0.50), dead_k)

	if sp in ["crater_spruce", "bowl_larch"]:
		var is_larch := (sp == "bowl_larch")
		var h := (9.2 if is_larch else 10.6) * sc
		var c_in := (Color(0.68, 0.48, 0.12) if is_larch else Color(0.11, 0.26, 0.15)).lerp(Color(0.36, 0.31, 0.24), dead_k)
		var c_out := (Color(0.86, 0.66, 0.18) if is_larch else Color(0.18, 0.38, 0.22)).lerp(Color(0.42, 0.37, 0.29), dead_k)
		# Trunk terminates strictly BELOW top needle whorl (`0` umbrella stick!)
		_add_tube(st, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, h * 0.48, 0.0), Vector3(0.0, h * 0.90, 0.0)], [0.24 * sc, 0.15 * sc, 0.035 * sc], [c_bark, c_bark, c_bark], 8)
		var n_tiers := 4 + stg
		for ti: int in range(n_tiers):
			var u := float(ti) / float(max(n_tiers - 1, 1))
			var wy := lerpf(h * 0.22, h * 0.92, u)
			var wr := lerpf(2.15, 0.45, u) * sc
			_add_conifer_whorl(st, Vector3(0.0, wy, 0.0), wr, 0.32, 7, c_in, c_out)
		_add_conifer_whorl(st, Vector3(0.0, h * 0.94, 0.0), 0.36 * sc, 0.18, 5, c_in, c_out)

	elif sp == "glass_pine":
		# Contorted bonsai `tagamite` pine with 3 exposed gnarled acid root-claws gripping melt-glass fissures!
		var h_gp := 2.9 * sc
		var c_gp_in := Color(0.14, 0.30, 0.18).lerp(Color(0.36, 0.33, 0.28), dead_k)
		var c_gp_out := Color(0.24, 0.44, 0.26).lerp(Color(0.42, 0.38, 0.32), dead_k)
		for ci: int in range(3):
			var ca := float(ci) * TAU / 3.0 + 0.35
			var cd := Vector3(sin(ca), 0.0, cos(ca))
			_add_tube(
				st,
				[Vector3(0.0, 0.26 * sc, 0.0), cd * (0.48 * sc) + Vector3(0.0, 0.08 * sc, 0.0), cd * (0.92 * sc) + Vector3(0.0, -0.24, 0.0)],
				[0.14 * sc, 0.09 * sc, 0.035 * sc],
				[c_bark, c_bark, c_bark],
				7
			)
		var trunk_pts: Array[Vector3] = [
			Vector3(0.0, -0.15, 0.0),
			Vector3(0.28 * sc, h_gp * 0.42, 0.14 * sc),
			Vector3(-0.18 * sc, h_gp * 0.78, 0.26 * sc),
			Vector3(0.12 * sc, h_gp * 0.94, 0.34 * sc),
		]
		_add_tube(st, trunk_pts, [0.19 * sc, 0.13 * sc, 0.08 * sc, 0.035 * sc], [c_bark, c_bark, c_bark, c_bark], 8)
		for pad_p: Vector3 in [trunk_pts[1], trunk_pts[2], trunk_pts[3]]:
			_add_conifer_whorl(st, pad_p, 0.95 * sc, 0.14, 6, c_gp_in, c_gp_out)

	elif sp == "rim_juniper":
		# Venturi wind-flagged krummholz juniper swept `+X` across Skipper's Notch!
		var h_rj := 1.65 * sc
		var c_rj := Color(0.16, 0.32, 0.22).lerp(Color(0.38, 0.35, 0.30), dead_k)
		_add_tube(
			st,
			[Vector3(0.0, -0.22, 0.0), Vector3(0.35 * sc, h_rj * 0.55, 0.0), Vector3(1.15 * sc, h_rj * 0.78, 0.08 * sc)],
			[0.16 * sc, 0.11 * sc, 0.035 * sc],
			[c_bark, c_bark, c_bark],
			7
		)
		_add_conifer_whorl(st, Vector3(0.45 * sc, h_rj * 0.62, 0.0), 1.05 * sc, 0.18, 8, c_rj * 0.82, c_rj, Vector3(1.0, 0.0, 0.1))
		_add_conifer_whorl(st, Vector3(1.12 * sc, h_rj * 0.80, 0.08 * sc), 0.85 * sc, 0.16, 8, c_rj * 0.85, c_rj * 1.08, Vector3(1.0, 0.0, 0.1))

	elif sp == "paper_birch":
		var h_pb := 7.6 * sc
		var c_leaf_b := Color(0.76, 0.60, 0.14).lerp(Color(0.42, 0.36, 0.28), dead_k)
		_add_tube(st, [Vector3(0.0, -0.30, 0.0), Vector3(0.08 * sc, h_pb * 0.52, 0.0), Vector3(-0.06 * sc, h_pb * 0.86, 0.06 * sc)], [0.18 * sc, 0.11 * sc, 0.035 * sc], [c_birch, c_birch, c_birch], 8)
		for bi: int in range(3):
			var ba := float(bi) * TAU / 3.0 + 0.5
			var b0 := Vector3(0.04 * sc, h_pb * (0.48 + 0.14 * float(bi)), 0.0)
			var b1 := b0 + Vector3(sin(ba) * 1.15 * sc, 0.85 * sc, cos(ba) * 1.15 * sc)
			_add_tube(st, [b0, b1], [0.06 * sc, 0.024 * sc], [c_birch, c_birch], 6)
			_add_conifer_whorl(st, b1, 1.05 * sc, 0.24, 6, c_leaf_b * 0.86, c_leaf_b)
		_add_conifer_whorl(st, Vector3(-0.06 * sc, h_pb * 0.88, 0.06 * sc), 1.10 * sc, 0.22, 6, c_leaf_b * 0.88, c_leaf_b)

	elif sp in ["alder_willow", "nickel_heather", "bilberry", "cloudberry"]:
		var is_nickel := (sp == "nickel_heather")
		var h_sh := (1.55 if sp == "alder_willow" else (0.78 if is_nickel else 0.52)) * sc
		var c_sh_a := Color(0.18, 0.38, 0.58) if is_nickel else (Color(0.58, 0.18, 0.16) if sp == "bilberry" else Color(0.24, 0.40, 0.18))
		var c_sh_b := Color(0.32, 0.58, 0.82) if is_nickel else (Color(0.84, 0.56, 0.16) if sp == "cloudberry" else c_sh_a * 1.22)
		c_sh_a = c_sh_a.lerp(Color(0.36, 0.34, 0.30), dead_k)
		c_sh_b = c_sh_b.lerp(Color(0.40, 0.37, 0.32), dead_k)
		for si: int in range(5):
			var sa := float(si) * TAU / 5.0 + 0.2
			var tip := Vector3(sin(sa) * h_sh * 0.55, h_sh, cos(sa) * h_sh * 0.55)
			_add_tube(st, [Vector3(0.0, -0.14, 0.0), tip], [0.042 * sc, 0.016 * sc], [c_bark, c_bark], 6)
			_add_conifer_whorl(st, tip, h_sh * 0.52, 0.18, 5, c_sh_a, c_sh_b)

	elif sp in ["frost_sedge", "shatter_fern", "fireweed", "monkshood"]:
		var is_spike := sp in ["fireweed", "monkshood"]
		var n_blades := 8 if is_spike else 13
		var len_f := (1.15 if is_spike else 0.78) * sc
		var wid_f := (0.08 if sp == "frost_sedge" else 0.14) * sc
		var cb := Color(0.22, 0.36, 0.18).lerp(Color(0.42, 0.36, 0.24), dead_k)
		var ct := (Color(0.76, 0.22, 0.52) if sp == "fireweed" else (Color(0.24, 0.20, 0.68) if sp == "monkshood" else Color(0.46, 0.54, 0.26))).lerp(Color(0.46, 0.40, 0.28), dead_k)
		for fi: int in range(n_blades):
			var fa := float(fi) * TAU / float(n_blades) + float(fi % 3) * 0.19
			var fpitch := (1.18 if is_spike else 0.72) + 0.16 * float(fi % 3)
			_add_curved_frond(st, Vector3(0.0, -0.06, 0.0), fa, fpitch, 0.36, len_f, wid_f, cb, ct, 5)

	else:
		# Cushions & hydrothermal mats (`suevite_moss`, `steam_moss`, `chimney_alga`, `melt_saxifrage`, `rebound_cushion`, `sulfur_mat`)
		var rx := (0.88 if sp == "sulfur_mat" else 0.48) * sc
		var ry := (0.09 if sp in ["sulfur_mat", "chimney_alga"] else 0.24) * sc
		var c_top := Color(0.24, 0.46, 0.20)
		if sp == "sulfur_mat":
			c_top = Color(0.78, 0.62, 0.14)
		elif sp == "chimney_alga":
			c_top = Color(0.36, 0.52, 0.22)
		elif sp == "melt_saxifrage":
			c_top = Color(0.74, 0.78, 0.72)
		elif sp == "rebound_cushion":
			c_top = Color(0.32, 0.44, 0.26)
		c_top = c_top.lerp(Color(0.38, 0.36, 0.32), dead_k)
		var c_rim := c_top * 0.68
		var segs_c := 14
		var rings_c := 5
		var grid_p: Array = []
		var grid_n: Array = []
		var grid_c: Array = []
		for ri: int in range(rings_c + 1):
			var v := float(ri) / float(rings_c)
			var phi := v * PI * 0.52
			var rp := sin(phi) * rx
			var yp := cos(phi) * ry - 0.05
			var p_row: Array[Vector3] = []
			var n_row: Array[Vector3] = []
			var c_row: Array[Color] = []
			for si2: int in range(segs_c + 1):
				var th := float(si2) * TAU / float(segs_c)
				var wob := 1.0 + 0.10 * sin(th * 3.0 + v * 4.0)
				p_row.append(Vector3(cos(th) * rp * wob, yp, sin(th) * rp * wob))
				n_row.append(Vector3(cos(th) * sin(phi), maxf(cos(phi), 0.2), sin(th) * sin(phi)).normalized())
				c_row.append(c_top.lerp(c_rim, v))
			grid_p.append(p_row)
			grid_n.append(n_row)
			grid_c.append(c_row)
		for r2: int in range(rings_c):
			for s2: int in range(segs_c):
				for idx_pair: Array in [[r2, s2], [r2, s2 + 1], [r2 + 1, s2], [r2 + 1, s2], [r2, s2 + 1], [r2 + 1, s2 + 1]]:
					var rr := int(idx_pair[0])
					var ss := int(idx_pair[1])
					st.set_color(grid_c[rr][ss])
					st.set_normal(grid_n[rr][ss])
					st.add_vertex(grid_p[rr][ss])

	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func build_landforms_culture_and_trade(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	yuni_kit: Dictionary,
	postapoc_kit: Dictionary,
	tents_kit: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "RicochetPeaksLandformsAndCulture"
	parent.add_child(grp)

	var shatter_tors := 0
	var fumarole_pools := 0
	var erebus_chimneys := 0
	var feni_veins := 0
	var snow_overroofs := 0
	var abatis_built := 0
	var buildings_placed := 0

	if station_id == "ringlake":
		# 1a. 8 Radial Horsetail Shatter-Cone Suevite Tors radiating from the central rebound peak `(0, 0)`!
		for ti: int in range(8):
			var ta := float(ti) * TAU / 8.0 + 0.22
			var tr := 18.0 + float(ti % 3) * 14.0
			var tx := cos(ta) * tr
			var tz := sin(ta) * tr
			var ty := float(sampler.call("terrain_h", tx, tz))
			var tmi := MeshInstance3D.new()
			tmi.name = "ShatterConeSueviteTor_%d" % ti
			tmi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(4.2, 6.8 + float(ti % 3) * 2.2, 5.6), 0.14, mats["suevite_rock"] as Material, 3101 + ti)
			tmi.position = Vector3(tx, ty - 2.6, tz)
			tmi.rotation = Vector3(-0.22, atan2(tx, tz), 0.0)
			grp.add_child(tmi)
			shatter_tors += 1
			avoid_2d.append(Vector3(tx, tz, 6.0))

	elif station_id == "notch":
		# 1b. Sharpened Spruce *Chevaux-de-Frise* Abatis spanning Skipper's Notch V-pass (`z ~ -6..+6`)!
		for ai: int in range(5):
			var ax := -16.0 + float(ai) * 8.0
			var az := -4.0 + sin(float(ai) * 1.1) * 1.8
			_build_spruce_abatis_frame(grp, sampler, ax, az, 0.12 * sin(float(ai)), mats["larch_shingle"] as Material, ai)
			abatis_built += 1
			avoid_2d.append(Vector3(ax, az, 4.2))

	elif station_id == "vents":
		# 1c. 6 Boiling Hydrothermal Fumarole Sinter Pools (`62..74 C`) + Bare `>60 C` Scald Rings + Soft Steam Plumes!
		for vi: int in range(VENTS_POOLS.size()):
			var vp: Array = VENTS_POOLS[vi]
			var vx := float(vp[0])
			var vz := float(vp[1])
			var vr := float(vp[2])
			var scald_r := float(vp[3])
			_build_hydrothermal_fumarole_pool(grp, sampler, vx, vz, vr, mats["sinter_apron"] as Material, mats["water_emerald"] as Material, mats["steam_mist"] as Material, vi)
			fumarole_pools += 1
			# Bare >60 C scald exclusion ring (`avoid_2d` keeps trees & herbs off boiling scald!)
			avoid_2d.append(Vector3(vx, vz, scald_r))

	elif station_id == "glasssheet":
		# 1d. 4 Meteoritic Fe-Ni-Au (`taenite`) Ore Veins protruding through the glazed `tagamite` impact-melt pavement!
		for fi: int in range(FENI_VEINS.size()):
			var fv: Array = FENI_VEINS[fi]
			var fx := float(fv[0])
			var fz := float(fv[1])
			var fyaw := float(fv[2])
			var flen := float(fv[3])
			_build_meteoritic_feni_vein(grp, sampler, fx, fz, fyaw, flen, mats["tagamite_glass"] as Material, mats["taenite_metal"] as Material, fi)
			feni_veins += 1

	elif station_id == "highbowl":
		# 1e. 5 Hollow `7.4..13.2 m` Erebus Fumarolic Rime-Ice Chimneys steaming gently above the frozen +5,100 m bowl!
		for ci: int in range(EREBUS_CHIMNEYS.size()):
			var ec: Array = EREBUS_CHIMNEYS[ci]
			_build_erebus_rime_ice_chimney(
				grp, sampler, float(ec[0]), float(ec[1]), float(ec[2]), float(ec[3]),
				mats["rime_ice"] as Material, mats["steam_mist"] as Material, ci
			)
			erebus_chimneys += 1
			avoid_2d.append(Vector3(float(ec[0]), float(ec[1]), float(ec[2]) + 1.8))

	# 2. Hydrated Cultural Architecture (`yuni.glb`, `post-apoc.glb`, `tents.glb`)
	var b_specs: Array = []
	var camp_anchor := Vector2(28.0, -34.0)
	if station_id == "ringlake":
		# Boreal-Yuni Island/Shore Homestead retrofitted with `62 deg` steep larch snow-shingle over-roof caps!
		b_specs = [
			[yuni_kit, "poor_mud_house#0", -124.0, -32.0, 0.45, true],
			[yuni_kit, "prop_granary#0", -136.0, -22.0, 0.15, true],
			[yuni_kit, "trade_craft_shed#0", -114.0, -44.0, -0.30, true],
			[yuni_kit, "prop_well#0", -122.0, -18.0, 0.0, false],
		]
		camp_anchor = Vector2(-120.0, -26.0)
	elif station_id == "notch":
		# *The Skippers* Bandit Toll-Gate holding Skipper's Notch V-pass (`post-apoc.glb` + `tents.glb`)
		b_specs = [
			[postapoc_kit, "watchtower#0", -22.0, 14.0, 0.25, false],
			[postapoc_kit, "barricade#0", -8.0, 6.0, 0.05, false],
			[postapoc_kit, "palisade#0", 12.0, 8.0, -0.08, false],
			[postapoc_kit, "longhouse#0", 24.0, 22.0, -0.45, false],
			[tents_kit, "tn-camp-halt#0", -28.0, 28.0, 0.35, false],
		]
		camp_anchor = Vector2(18.0, 16.0)
	elif station_id == "vents":
		# Rival Boreal-Yuni Bath-Claim (`x < 0`) vs Skipper Bandit Camp (`x > 0`)
		b_specs = [
			[yuni_kit, "poor_mud_house#0", -52.0, -26.0, 0.35, true],
			[tents_kit, "tn-dress-yuni#0", -42.0, -36.0, 0.15, false],
			[postapoc_kit, "watchtower#0", 52.0, -18.0, -0.55, false],
			[tents_kit, "tn-camp-halt#0", 46.0, -32.0, -0.25, false],
		]
		camp_anchor = Vector2(-44.0, -28.0)
	elif station_id == "glasssheet":
		# Yuni Geomancer Assay & Flux Smelting Post on the `tagamite` glass pavement
		b_specs = [
			[yuni_kit, "trade_smithy#0", -36.0, 14.0, 0.25, false],
			[yuni_kit, "poor_mud_house#0", -48.0, 4.0, 0.10, true],
			[yuni_kit, "prop_market_stall#0", -24.0, 22.0, -0.15, false],
			[tents_kit, "tn-dress-yuni#0", -46.0, 24.0, 0.40, false],
		]
		camp_anchor = Vector2(-30.0, 16.0)
	elif station_id == "highbowl":
		b_specs = [
			[tents_kit, "tn-dress-yuni#0", -28.0, -34.0, 0.30, false],
		]
		camp_anchor = Vector2(-24.0, -30.0)

	for bi: int in range(b_specs.size()):
		var br: Array = b_specs[bi]
		var kdict: Dictionary = br[0]
		var pid := str(br[1])
		var bx := float(br[2])
		var bz := float(br[3])
		var byaw := float(br[4])
		var add_snow_roof := bool(br[5])
		var inst := KitPbrHydrator.spawn_seated_kit_proto(grp, kdict, pid, "RpCulture_%s_%d" % [station_id, bi], bx, bz, byaw, 1.0, sampler, mats["suevite_rock"] as Material)
		if inst != null:
			buildings_placed += 1
			avoid_2d.append(Vector3(bx, bz, 8.5))
			if add_snow_roof:
				_attach_62deg_larch_snow_roof(grp, inst, mats["larch_shingle"] as Material, bi)
				snow_overroofs += 1

	# 2b. the camps' people housed: each camp's census (openworld/se-basins/settlements.json) in its culture's dwellings round its anchor
	var snow_roof := func(inst: Node3D, snow: bool, n: int) -> bool:
		if snow:
			_attach_62deg_larch_snow_roof(grp, inst, mats["larch_shingle"] as Material, 100 + n)
		return snow
	var census := StationCamps.house(grp, station_id, CAMPS.get(station_id, []), {"yuni": yuni_kit, "postapoc": postapoc_kit, "tents": tents_kit},
		b_specs, sampler, avoid_2d, mats["suevite_rock"] as Material, 290.0, snow_roof)
	buildings_placed += int(census.placed)
	snow_overroofs += int(census.dressed)

	var trade_placed := _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 5.5, camp_anchor.y - 4.5, 6.5))

	return {
		"shatter_tors": shatter_tors,
		"fumarole_pools": fumarole_pools,
		"erebus_chimneys": erebus_chimneys,
		"feni_veins": feni_veins,
		"snow_overroofs": snow_overroofs,
		"abatis_built": abatis_built,
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
		"census": census.groups,
	}



## THE CAMPS' CENSUS (openworld/se-basins/settlements.json, the station's settlement): who lives here, round which anchor, on which side
## of the station (the vents' rival halves), in which dwellings (kit, key, people it sleeps, a snow over-roof). A camp's fixed pieces
## above count first; krator/station_camps.gd lays the rest on rings round the anchor.
const CAMPS := {
	"ringlake": [{"id": "pioneer-homestead", "people": 30, "at": Vector2(-120.0, -26.0), "side": 0,
		"homes": [["yuni", "poor_mud_house#0", 6, true], ["yuni", "poor_mud_house#1", 6, true], ["tents", "tn-dress-yuni#0", 5, false]]}],
	"notch": [{"id": "bandit-gate", "people": 40, "at": Vector2(18.0, 16.0), "side": 0,
		"homes": [["tents", "tn-bell-m#0", 6, false], ["tents", "tn-wedge-m#0", 4, false], ["postapoc", "dw-box#0", 5, false]]}],
	"vents": [{"id": "bath-claim", "people": 90, "at": Vector2(-44.0, -28.0), "side": -1,
		"homes": [["yuni", "poor_mud_house#0", 6, true], ["yuni", "poor_mud_house#1", 6, true], ["tents", "tn-dress-yuni#0", 5, false]]},
		{"id": "bandit-shore", "people": 50, "at": Vector2(50.0, -24.0), "side": 1,
		"homes": [["tents", "tn-bell-m#0", 6, false], ["tents", "tn-wedge-m#0", 4, false], ["postapoc", "dw-box#0", 5, false], ["postapoc", "dw-bus#0", 6, false]]}],
	"glasssheet": [{"id": "glass-claim", "people": 25, "at": Vector2(-30.0, 16.0), "side": 0,
		"homes": [["yuni", "poor_mud_house#0", 6, true], ["tents", "tn-dress-yuni#0", 5, false]]}],
	"highbowl": [{"id": "ice-refuge", "people": 12, "at": Vector2(-24.0, -30.0), "side": 0,
		"homes": [["tents", "tn-yurt-m#0", 6, false]]}],
}
static func _attach_62deg_larch_snow_roof(parent: Node3D, b_inst: Node3D, shingle_mat: Material, idx: int) -> void:
	# Boreal-Yuni adaptation: steep 62 deg pitched split-larch snow-shingle over-roof gable frame above flat desert Yuni roof!
	var aabb := AABB(Vector3(-2.4, 0.0, -2.2), Vector3(4.8, 3.4, 4.4))
	var got_aabb := false
	var stack: Array[Node] = [b_inst]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch: Node in n.get_children():
			stack.push_back(ch)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var ma := (n as MeshInstance3D).mesh.get_aabb()
			if not got_aabb:
				aabb = ma
				got_aabb = true
			else:
				aabb = aabb.merge(ma)
	var span_x := clampf(aabb.size.x * 0.56 + 0.55, 1.8, 4.6)
	var span_z := clampf(aabb.size.z * 0.56 + 0.55, 1.8, 4.6)
	var eave_y := clampf(aabb.position.y + aabb.size.y - 0.18, 2.3, 5.8)
	var ridge_h := span_x * tan(deg_to_rad(62.0)) * 0.62 # Steep boreal snow-shedding pitch!

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p_ridge_f := Vector3(0.0, eave_y + ridge_h, span_z)
	var p_ridge_b := Vector3(0.0, eave_y + ridge_h, -span_z)
	var p_lf := Vector3(-span_x, eave_y, span_z)
	var p_lb := Vector3(-span_x, eave_y, -span_z)
	var p_rf := Vector3(span_x, eave_y, span_z)
	var p_rb := Vector3(span_x, eave_y, -span_z)
	for tri: Array in [
		[p_lb, p_lf, p_ridge_f], [p_lb, p_ridge_f, p_ridge_b],
		[p_rf, p_rb, p_ridge_b], [p_rf, p_ridge_b, p_ridge_f],
		[p_lf, p_rf, p_ridge_f], [p_rb, p_lb, p_ridge_b],
	]:
		var nrm := ((tri[1] as Vector3 - tri[0] as Vector3).cross(tri[2] as Vector3 - tri[0] as Vector3)).normalized()
		for k: int in range(3):
			st.set_normal(nrm)
			var vp := tri[k] as Vector3
			st.set_uv(Vector2(vp.z * 0.45, vp.y * 0.45))
			st.add_vertex(vp)
	var rmi := MeshInstance3D.new()
	rmi.name = "BorealYuniSnowRoof62_%d" % idx
	rmi.mesh = st.commit()
	rmi.material_override = shingle_mat
	rmi.global_transform = b_inst.global_transform
	parent.add_child(rmi)


static func _build_spruce_abatis_frame(parent: Node3D, sampler: RefCounted, cx: float, cz: float, yaw: float, timber_mat: Material, idx: int) -> void:
	var gy := float(sampler.call("terrain_h", cx, cz))
	var root := Node3D.new()
	root.name = "SkippersSpruceAbatis_%d" % idx
	root.position = Vector3(cx, gy - 0.12, cz)
	root.rotation.y = yaw
	parent.add_child(root)

	var cw := Color.WHITE
	var beam_pts: Array[Vector3] = [Vector3(-2.6, 0.72, 0.0), Vector3(0.0, 0.75, 0.0), Vector3(2.6, 0.72, 0.0)]
	var beam_r: Array[float] = [0.16, 0.17, 0.16]
	var beam_c: Array[Color] = [cw, cw, cw]
	OrganicLoft.build_continuous_limb(root, beam_pts, beam_r, beam_c, timber_mat, 10, 2)
	for si: int in range(5):
		var sx := -2.1 + float(si) * 1.05
		var sgn := 1.0 if (si % 2 == 0) else -1.0
		var sp_pts: Array[Vector3] = [
			Vector3(sx, -0.35, -sgn * 1.15),
			Vector3(sx, 0.74, 0.0),
			Vector3(sx, 1.85, sgn * 1.25),
		]
		var sp_r: Array[float] = [0.11, 0.09, 0.015]
		OrganicLoft.build_continuous_limb(root, sp_pts, sp_r, beam_c, timber_mat, 8, 2)


static func _build_hydrothermal_fumarole_pool(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	rad: float,
	sinter_mat: Material,
	water_mat: Material,
	steam_mat: Material,
	idx: int
) -> void:
	var gy := float(sampler.call("terrain_h", cx, cz))
	var lo_y := gy
	for ki: int in range(8):
		var ka := float(ki) * TAU / 8.0
		lo_y = minf(lo_y, float(sampler.call("terrain_h", cx + cos(ka) * rad, cz + sin(ka) * rad)))
	var rim_top := gy + 0.36
	var h_cyl := rim_top - (lo_y - 1.6)
	var rim := CylinderMesh.new()
	rim.top_radius = rad + 0.65
	rim.bottom_radius = rad + 1.85
	rim.height = h_cyl
	rim.radial_segments = 44
	var rmi := MeshInstance3D.new()
	rmi.name = "RpFumaroleSinterRim_%d" % idx
	rmi.mesh = rim
	rmi.material_override = sinter_mat
	rmi.position = Vector3(cx, rim_top - h_cyl * 0.5, cz)
	parent.add_child(rmi)

	var w_cyl := CylinderMesh.new()
	w_cyl.top_radius = rad - 0.18
	w_cyl.bottom_radius = rad - 0.18
	w_cyl.height = 0.08
	w_cyl.radial_segments = 44
	var wmi := MeshInstance3D.new()
	wmi.name = "RpFumaroleBoilingMirror_%d" % idx
	wmi.mesh = w_cyl
	wmi.material_override = water_mat
	wmi.position = Vector3(cx, rim_top + 0.03, cz)
	parent.add_child(wmi)

	# 4 soft radial shaded steam puffs (`billboard_keep_scale = true`, `0` glow!)
	for pi: int in range(4):
		var qm := QuadMesh.new()
		var sz := rad * (0.95 + 0.35 * float(pi))
		qm.size = Vector2(sz, sz)
		var pmi := MeshInstance3D.new()
		pmi.name = "RpFumaroleSteam_%d_%d" % [idx, pi]
		pmi.mesh = qm
		pmi.material_override = steam_mat
		pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pmi.position = Vector3(cx + sin(float(pi + idx)) * 0.9, rim_top + 1.1 + float(pi) * 1.45, cz + cos(float(pi * 2)) * 0.9)
		parent.add_child(pmi)


static func _build_meteoritic_feni_vein(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	length_m: float,
	glass_mat: Material,
	taenite_mat: Material,
	idx: int
) -> void:
	var dir := Vector2(sin(yaw), cos(yaw))
	for si: int in range(7):
		var t := (float(si) / 6.0 - 0.5) * length_m
		var vx := cx + dir.x * t
		var vz := cz + dir.y * t
		var vy := float(sampler.call("terrain_h", vx, vz))
		var vmi := MeshInstance3D.new()
		vmi.name = "MeteoriticTaeniteVein_%d_%d" % [idx, si]
		var is_ore := (si % 2 == 1)
		vmi.mesh = OrganicLoft.build_bevelled_rock_mesh(
			Vector3(1.15 if is_ore else 1.65, 0.95 + 0.35 * float(si % 3), 2.45),
			0.14,
			taenite_mat if is_ore else glass_mat,
			3251 + idx * 17 + si
		)
		vmi.position = Vector3(vx, vy - 0.38, vz)
		vmi.rotation.y = yaw + 0.08 * float(si % 3 - 1)
		parent.add_child(vmi)


static func _build_erebus_rime_ice_chimney(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	base_r: float,
	height_m: float,
	ice_mat: Material,
	steam_mat: Material,
	idx: int
) -> void:
	var gy := float(sampler.call("terrain_h", cx, cz))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 36
	var rings := 14
	var outer_p: Array = []
	var outer_n: Array = []
	var inner_p: Array = []
	var inner_n: Array = []
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var py := lerpf(-1.6, height_m, v)
		var r_out := lerpf(base_r * 1.28, base_r * 0.48, pow(v, 0.78)) * (1.0 + 0.08 * sin(v * 19.0 + float(idx)))
		var r_in := maxf(0.38, r_out * 0.54)
		var op_r: Array[Vector3] = []
		var on_r: Array[Vector3] = []
		var ip_r: Array[Vector3] = []
		var in_r: Array[Vector3] = []
		for si: int in range(segs + 1):
			var th := float(si) * TAU / float(segs)
			var rime_flute := 1.0 + 0.07 * cos(th * 7.0 + v * 6.0)
			var cs := cos(th)
			var sn := sin(th)
			op_r.append(Vector3(cs * r_out * rime_flute, py, sn * r_out * rime_flute))
			on_r.append(Vector3(cs, 0.16, sn).normalized())
			ip_r.append(Vector3(cs * r_in, py, sn * r_in))
			in_r.append(Vector3(-cs, 0.08, -sn).normalized())
		outer_p.append(op_r)
		outer_n.append(on_r)
		inner_p.append(ip_r)
		inner_n.append(in_r)

	# Outer rime-ice chimney wall + hollow fumarole throat + lip annulus!
	for r2: int in range(rings):
		for s2: int in range(segs):
			for p_idx: Array in [[r2, s2], [r2 + 1, s2], [r2, s2 + 1], [r2, s2 + 1], [r2 + 1, s2], [r2 + 1, s2 + 1]]:
				var rr := int(p_idx[0])
				var ss := int(p_idx[1])
				st.set_normal(outer_n[rr][ss])
				st.set_uv(Vector2(float(ss) / float(segs) * 3.0, float(rr) / float(rings) * 3.0))
				st.add_vertex(outer_p[rr][ss])
			for p_in: Array in [[r2, s2], [r2, s2 + 1], [r2 + 1, s2], [r2, s2 + 1], [r2 + 1, s2 + 1], [r2 + 1, s2]]:
				var rr2 := int(p_in[0])
				var ss2 := int(p_in[1])
				st.set_normal(inner_n[rr2][ss2])
				st.set_uv(Vector2(float(ss2) / float(segs) * 2.0, float(rr2) / float(rings) * 3.0))
				st.add_vertex(inner_p[rr2][ss2])
	for s3: int in range(segs):
		var o0: Vector3 = outer_p[rings][s3]
		var o1: Vector3 = outer_p[rings][s3 + 1]
		var i0: Vector3 = inner_p[rings][s3]
		var i1: Vector3 = inner_p[rings][s3 + 1]
		for lp: Vector3 in [o0, i0, o1, o1, i0, i1]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(lp.x * 0.4, lp.z * 0.4))
			st.add_vertex(lp)

	var cmi := MeshInstance3D.new()
	cmi.name = "ErebusRimeIceChimney_%d" % idx
	cmi.mesh = st.commit()
	cmi.material_override = ice_mat
	cmi.position = Vector3(cx, gy, cz)
	parent.add_child(cmi)

	for pi: int in range(4):
		var qm := QuadMesh.new()
		var sz := base_r * (1.1 + 0.42 * float(pi))
		qm.size = Vector2(sz, sz)
		var smi := MeshInstance3D.new()
		smi.name = "ErebusChimneySteam_%d_%d" % [idx, pi]
		smi.mesh = qm
		smi.material_override = steam_mat
		smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		smi.position = Vector3(cx + float(pi) * 0.45, gy + height_m + 0.8 + float(pi) * 1.55, cz)
		parent.add_child(smi)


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
		["taenite_ingots", Vector2(0.0, 0.0), Vector3(0.95, 0.36, 0.62), "taenite_metal"],
		["tagamite_blades", Vector2(1.45, 0.25), Vector3(0.88, 0.42, 0.68), "tagamite_glass"],
		["cobalt_nickel_flux", Vector2(2.85, -0.15), Vector3(0.66, 0.56, 0.66), "cobalt_flux"],
		["larch_snow_shingles", Vector2(0.55, 1.35), Vector3(1.15, 0.48, 0.72), "larch_shingle"],
		["birch_syrup_amphorae", Vector2(2.05, 1.45), Vector3(0.62, 0.72, 0.62), "sinter_apron"],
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
		mi.name = "RpTradeCargo_%s" % str(sr[0])
		if si in [2, 4]:
			var cyl := CylinderMesh.new()
			cyl.top_radius = sz.x * 0.36
			cyl.bottom_radius = sz.x * 0.46
			cyl.height = sz.y
			cyl.radial_segments = 18
			mi.mesh = cyl
		else:
			mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.09, mats[str(sr[3])] as Material, 3301 + si, 10, 6)
		mi.material_override = mats[str(sr[3])] as Material
		mi.position = Vector3(px, py + sz.y * 0.42 - 0.06, pz)
		mi.set_meta("trade_good", str(sr[0]))
		parent.add_child(mi)
		placed += 1

	# Non-ASCII `KScript` Boreal-Yuni Marker Stele (`0` English Label3Ds!)
	var sx := tx0 - 1.35
	var sz_p := tz0 + 0.65
	var sy := float(sampler.call("terrain_h", sx, sz_p))
	var stele := MeshInstance3D.new()
	stele.name = "RpKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.76, 1.55, 0.34), 0.07, mats["suevite_rock"] as Material, 3399, 10, 8)
	stele.position = Vector3(sx, sy + 0.52, sz_p)
	parent.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "RpKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.54, 0.36)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat("ricochet " + station_id)
	pq.position = Vector3(sx, sy + 0.86, sz_p + 0.21)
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
	grp.name = "RicochetPeaks5StageFlora"
	parent.add_child(grp)

	var weights: Dictionary = {}
	match station_id:
		"ringlake":
			weights = {
				"crater_spruce": 110, "bowl_larch": 95, "paper_birch": 70, "rim_juniper": 45,
				"alder_willow": 85, "frost_sedge": 220, "shatter_fern": 130, "suevite_moss": 160,
				"cloudberry": 90, "bilberry": 95, "fireweed": 85, "monkshood": 70, "rebound_cushion": 75,
			}
		"notch":
			weights = {
				"rim_juniper": 130, "crater_spruce": 75, "bowl_larch": 65, "glass_pine": 55,
				"alder_willow": 65, "frost_sedge": 180, "shatter_fern": 115, "suevite_moss": 140,
				"bilberry": 95, "monkshood": 70, "melt_saxifrage": 85, "rebound_cushion": 95,
			}
		"vents":
			weights = {
				"bowl_larch": 85, "paper_birch": 80, "alder_willow": 95, "shatter_fern": 120,
				"suevite_moss": 150, "steam_moss": 165, "chimney_alga": 120, "sulfur_mat": 135,
				"cloudberry": 95, "fireweed": 110, "frost_sedge": 130,
			}
		"glasssheet":
			weights = {
				"glass_pine": 145, "nickel_heather": 180, "rim_juniper": 85, "frost_sedge": 145,
				"bilberry": 95, "melt_saxifrage": 155, "suevite_moss": 120, "rebound_cushion": 90,
			}
		_:
			weights = {
				"steam_moss": 95, "chimney_alga": 85, "melt_saxifrage": 70, "rebound_cushion": 65,
			}

	var rng := KRand.Stream.new(0x5250464C + station_id.hash())
	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var species_present := 0
	var inverted_hollow_trees := 0
	var scald_violations := 0
	var nickel_on_veins := 0
	var lake_level_y := 3250.0 if station_id == "ringlake" else -1e9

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

			var px := (rng.next() * 2.0 - 1.0) * 248.0
			var pz := (rng.next() * 2.0 - 1.0) * 248.0

			# Special ecological micro-siting rules!
			if sp == "nickel_heather" and station_id == "glasssheet":
				var fv: Array = FENI_VEINS[int(rng.next() * float(FENI_VEINS.size())) % FENI_VEINS.size()]
				var vt := (rng.next() - 0.5) * float(fv[3])
				var vyaw := float(fv[2])
				px = float(fv[0]) + sin(vyaw) * vt + (rng.next() * 2.0 - 1.0) * 3.2
				pz = float(fv[1]) + cos(vyaw) * vt + (rng.next() * 2.0 - 1.0) * 3.2
			elif sp in ["steam_moss", "chimney_alga", "sulfur_mat"] and station_id == "vents":
				var vp: Array = VENTS_POOLS[int(rng.next() * float(VENTS_POOLS.size())) % VENTS_POOLS.size()]
				var pa := rng.next() * TAU
				var pr := float(vp[3]) + 0.6 + rng.next() * 6.5 # Warm 40..60 C ring strictly outside >60 C scald!
				px = float(vp[0]) + cos(pa) * pr
				pz = float(vp[1]) + sin(pa) * pr
			elif sp in ["steam_moss", "chimney_alga"] and station_id == "highbowl":
				var ec: Array = EREBUS_CHIMNEYS[int(rng.next() * float(EREBUS_CHIMNEYS.size())) % EREBUS_CHIMNEYS.size()]
				var ca := rng.next() * TAU
				var cr := float(ec[2]) + 1.9 + rng.next() * 3.0
				px = float(ec[0]) + cos(ca) * cr
				pz = float(ec[1]) + sin(ca) * cr

			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if wy > py - 0.14:
				continue

			# Inverted Bowl Treeline Law on `ringlake`: cold-air frost hollow excludes trees `< +5.8 m` above lake!
			if station_id == "ringlake":
				if is_tree and (py < lake_level_y + 5.8 or py > lake_level_y + 108.0):
					continue
				if sp == "frost_sedge" and py > lake_level_y + 9.5:
					continue

			# Highbowl ET permafrost rule: non-chimney species sit only on bare frost-shattered rim rock (`py > 5106.0`), `0` plants on open ice tarn!
			if station_id == "highbowl" and not (sp in ["steam_moss", "chimney_alga"]) and py < 5106.5:
				continue

			var hit_avoid := false
			for av: Vector3 in avoid_2d:
				if Vector2(px - av.x, pz - av.y).length() < av.z:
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

			var yaw := 0.0 if sp == "rim_juniper" else rng.next() * TAU
			var align_k := 0.16 if is_tree else 0.60
			var xf := _grounded_xform(px, py - 0.04, pz, nrm, yaw, 0.86 + 0.32 * rng.next(), align_k)
			(bucket_xforms[stg] as Array).append(xf)

			if station_id == "ringlake" and is_tree and py < lake_level_y + 5.8:
				inverted_hollow_trees += 1
			if station_id == "glasssheet" and sp == "nickel_heather":
				nickel_on_veins += 1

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
			mmi.name = "RpFlora_%s_s%d" % [sp, stg_i]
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
		"inverted_hollow_trees": inverted_hollow_trees,
		"scald_violations": scald_violations,
		"nickel_on_veins": nickel_on_veins,
	}
