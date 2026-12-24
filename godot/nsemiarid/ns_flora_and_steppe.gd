extends RefCounted
## N Semiarid ("The Walking Steppe") 29-Species 5-Stage Flora, Wind-Spinning `trumpet` 8-Vane
## Rotor Bells, Nocturnal Detaching/Floating Amber-Gold `lantern` Drift Bulbs (`steppe` ONLY —
## Strictly `0` Glow on `high`/`strandlines` and `0` Glow on `window`!), 13 "Small & Weird"
## Travelling/Dew Species (`yearsDry`-Tiered `stepcone`, Gust-Closing `furler`, `strider`, `mace`,
## `bead`, `sail`, `star`, `censer`, `horn`, `egg`, `hitcher`, `window`, `finger`), South-Aspect
## Snowbed Exclusion (`0` Plants on Snow!), Hydrated `desert-nomads.glb` + `tents.glb` Camps &
## 5 Trade Goods (`godot/nsemiarid/ns_flora_and_steppe.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_SPECIES: Array[String] = [
	# Native Walking-Steppe Signatures (3)
	"frill", "trumpet", "lantern",
	# 13 "Small & Weird" Travelling, Wind-Dispersal & Dew-Condensing Species
	"strider", "mace", "bead", "sail", "star", "censer", "horn",
	"egg", "furler", "hitcher", "stepcone", "window", "finger",
	# Steppe Shrubs, Barchan Saxaul & Feral Ancient Orchard Trees (8)
	"saxaul", "apple", "walnut", "apricot", "pistachio", "pomegranate", "poplar", "tumbler",
	# High-Steppe Mountain Conifers (5)
	"drypine", "dryfir", "juniper", "pinyon", "bristlecone",
]

const TREE_SPECIES: Array[String] = [
	"saxaul", "apple", "walnut", "apricot", "pistachio", "pomegranate", "poplar",
	"drypine", "dryfir", "juniper", "pinyon", "bristlecone",
]

const STAGE_SCALES: Array[float] = [0.28, 0.52, 0.78, 1.00, 0.90]

# South-aspect lingering snowbeds on `high` (`[cx, cz, rad]`) — strictly `0` plants rooted inside!
const HIGH_SNOWBEDS: Array = [
	[-48.0, 36.0, 26.0],
	[42.0, 48.0, 30.0],
	[-12.0, 88.0, 24.0],
	[86.0, 22.0, 22.0],
]


static func is_in_snowbed(station_id: String, px: float, pz: float) -> bool:
	if station_id != "high":
		return false
	for sb: Array in HIGH_SNOWBEDS:
		if Vector2(px - float(sb[0]), pz - float(sb[1])).length() < float(sb[2]) + 1.5:
			return true
	return false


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


static func _add_ellipsoid(st: SurfaceTool, center: Vector3, rad_v: Vector3, col_top: Color, col_bot: Color, segs: int = 14, rings: int = 8) -> void:
	var gp: Array = []
	var gn: Array = []
	var gc: Array = []
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var phi := v * PI
		var sp := sin(phi)
		var cp := cos(phi)
		var pr: Array[Vector3] = []
		var nr: Array[Vector3] = []
		var cr: Array[Color] = []
		for si: int in range(segs + 1):
			var th := float(si) * TAU / float(segs)
			var u_dir := Vector3(cos(th) * sp, cp, sin(th) * sp)
			pr.append(center + Vector3(u_dir.x * rad_v.x, u_dir.y * rad_v.y, u_dir.z * rad_v.z))
			nr.append(u_dir.normalized())
			cr.append(col_top.lerp(col_bot, v))
		gp.append(pr)
		gn.append(nr)
		gc.append(cr)
	for r2: int in range(rings):
		for s2: int in range(segs):
			for qp: Array in [[r2, s2], [r2, s2 + 1], [r2 + 1, s2], [r2 + 1, s2], [r2, s2 + 1], [r2 + 1, s2 + 1]]:
				var rr := int(qp[0])
				var ss := int(qp[1])
				st.set_color(gc[rr][ss])
				st.set_normal(gn[rr][ss])
				st.add_vertex(gp[rr][ss])


static func build_flora_prototypes(flora_mat: Material, allow_lplant: bool = true) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[Mesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage_mesh(sp, stg, flora_mat))
		protos[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "ns")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "ns", 7)
	return protos


static func _build_species_stage_mesh(sp: String, stg: int, mat: Material) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stg]
	var dead_k := 0.44 if stg == 4 else 0.0
	var c_bark := Color(0.34, 0.27, 0.20).lerp(Color(0.42, 0.39, 0.35), dead_k)
	var c_fung := Color(0.56, 0.50, 0.40).lerp(Color(0.44, 0.41, 0.36), dead_k)

	if sp == "frill":
		# Downwind seed-shedding native fungoid frill-fin stalk!
		var h_fr := 2.8 * sc
		_add_tube(st, [Vector3(0.0, -0.22, 0.0), Vector3(0.18 * sc, h_fr * 0.55, 0.0), Vector3(0.42 * sc, h_fr, 0.0)], [0.18 * sc, 0.13 * sc, 0.05 * sc], [c_fung, c_fung, c_fung], 8)
		var c_fin := Color(0.58, 0.42, 0.24).lerp(Color(0.42, 0.38, 0.32), dead_k)
		for fi: int in range(6):
			var fy := lerpf(h_fr * 0.28, h_fr * 0.94, float(fi) / 5.0)
			_add_curved_frond(st, Vector3(0.24 * sc, fy, 0.0), 1.57, 0.08, 0.16, 0.95 * sc, 0.24 * sc, c_fung, c_fin, 4)

	elif sp == "trumpet":
		# Stalked wind-trumpet support (hero instances also carry animated 8-vane spinning rotor bells!)
		var h_tr := 2.4 * sc
		_add_tube(st, [Vector3(0.0, -0.20, 0.0), Vector3(0.0, h_tr * 0.72, 0.0), Vector3(0.28 * sc, h_tr, 0.0)], [0.15 * sc, 0.10 * sc, 0.08 * sc], [c_fung, c_fung, c_fung], 8)
		var c_vane := Color(0.72, 0.60, 0.38).lerp(Color(0.46, 0.42, 0.36), dead_k)
		for vi: int in range(8):
			var va := float(vi) * TAU / 8.0
			var vp := Vector3(0.28 * sc, h_tr, 0.0) + Vector3(0.0, sin(va) * 0.08 * sc, cos(va) * 0.08 * sc)
			_add_curved_frond(st, vp, va, 0.32, 0.12, 0.55 * sc, 0.13 * sc, c_fung, c_vane, 3)

	elif sp == "lantern":
		# Arching native steppe stalk bearing hanging amber-gold drift-bulb cradles (bulbs rendered on dedicated night-only emissive pass on `steppe`!)
		var h_ln := 2.35 * sc
		var tip_l := Vector3(0.72 * sc, h_ln * 0.82, 0.0)
		_add_tube(st, [Vector3(0.0, -0.20, 0.0), Vector3(0.18 * sc, h_ln * 0.65, 0.0), Vector3(0.52 * sc, h_ln, 0.0), tip_l], [0.14 * sc, 0.10 * sc, 0.06 * sc, 0.03 * sc], [c_fung, c_fung, c_fung, c_fung], 8)
		_add_ellipsoid(st, tip_l - Vector3(0.0, 0.18 * sc, 0.0), Vector3(0.16, 0.22, 0.16) * sc, Color(0.84, 0.70, 0.36), Color(0.62, 0.48, 0.22), 12, 7)

	elif sp == "stepcone":
		# `yearsDry`-tiered stacked cone recording concentric lake-recession drought rings!
		var tiers := 4 + stg
		var c_sc := Color(0.54, 0.48, 0.36).lerp(Color(0.42, 0.39, 0.34), dead_k)
		for ti: int in range(tiers):
			var u := float(ti) / float(max(tiers - 1, 1))
			var ty := 0.08 + u * 1.15 * sc
			var tr := lerpf(0.46, 0.12, u) * sc
			_add_ellipsoid(st, Vector3(0.0, ty, 0.0), Vector3(tr, 0.11 * sc, tr), c_sc * 1.12, c_sc * 0.76, 14, 6)

	elif sp in ["window", "finger", "egg", "bead", "star"]:
		# Translucent-topped lithops-like `window` (`0` glow!), succulent `finger`, `egg`, `bead`, `star`
		var c_succ := Color(0.44, 0.56, 0.42) if sp == "window" else (Color(0.56, 0.46, 0.36) if sp == "finger" else Color(0.72, 0.68, 0.58))
		c_succ = c_succ.lerp(Color(0.42, 0.40, 0.36), dead_k)
		var n_lobes := 1 if sp == "egg" else (5 if sp == "star" else 4)
		for li: int in range(n_lobes):
			var la := float(li) * TAU / float(max(n_lobes, 1))
			var off := Vector3.ZERO if n_lobes == 1 else Vector3(sin(la) * 0.18 * sc, 0.0, cos(la) * 0.18 * sc)
			var rv := Vector3(0.14, 0.34 if sp == "finger" else 0.18, 0.14) * sc
			_add_ellipsoid(st, off + Vector3(0.0, rv.y * 0.65 - 0.04, 0.0), rv, c_succ * 1.14, c_succ * 0.74, 12, 7)

	elif sp in ["strider", "mace", "sail", "censer", "horn", "furler", "hitcher", "tumbler"]:
		# Wind-travelling & gust-reactive steppe weirds
		var h_sw := (0.95 if sp in ["strider", "tumbler", "mace"] else 0.68) * sc
		var c_sw := Color(0.58, 0.50, 0.32).lerp(Color(0.44, 0.40, 0.34), dead_k)
		if sp == "tumbler":
			_add_ellipsoid(st, Vector3(0.0, h_sw * 0.48, 0.0), Vector3(h_sw * 0.55, h_sw * 0.48, h_sw * 0.55), c_sw, c_sw * 0.75, 12, 7)
		elif sp == "sail":
			_add_curved_frond(st, Vector3(0.0, -0.06, 0.0), 0.0, 1.32, 0.12, h_sw * 1.25, h_sw * 0.55, c_fung, Color(0.76, 0.68, 0.48), 5)
		else:
			_add_tube(st, [Vector3(0.0, -0.14, 0.0), Vector3(0.08 * sc, h_sw, 0.0)], [0.06 * sc, 0.03 * sc], [c_fung, c_sw], 6)
			for k_i: int in range(5):
				var ka := float(k_i) * TAU / 5.0
				_add_curved_frond(st, Vector3(0.08 * sc, h_sw * 0.85, 0.0), ka, 0.45, 0.25, 0.38 * sc, 0.10 * sc, c_fung, c_sw * 1.15, 4)

	elif sp in ["drypine", "dryfir", "pinyon", "bristlecone", "juniper"]:
		var is_bc := (sp == "bristlecone")
		var h_cf := (4.8 if sp in ["juniper", "pinyon", "bristlecone"] else 8.2) * sc
		var c_nd := (Color(0.18, 0.32, 0.20) if not is_bc else Color(0.22, 0.34, 0.22)).lerp(Color(0.38, 0.35, 0.30), dead_k)
		var lean_x := (0.45 if is_bc else 0.08) * sc
		_add_tube(st, [Vector3(0.0, -0.32, 0.0), Vector3(lean_x * 0.5, h_cf * 0.48, 0.0), Vector3(lean_x, h_cf * 0.90, 0.0)], [0.24 * sc, 0.15 * sc, 0.035 * sc], [c_bark, c_bark, c_bark], 8)
		for wi: int in range(4):
			var u_w := float(wi) / 3.0
			var wp := Vector3(lean_x * (0.3 + 0.7 * u_w), lerpf(h_cf * 0.28, h_cf * 0.92, u_w), 0.0)
			var wr := lerpf(1.65, 0.55, u_w) * sc
			for bi: int in range(6):
				_add_curved_frond(st, wp, float(bi) * TAU / 6.0 + u_w, 0.14, 0.26, wr, wr * 0.35, c_nd * 0.85, c_nd * 1.12, 4)

	else:
		# Barchan `saxaul`, `poplar` & Feral Ancient Orchard Fruit Trees (`apple`, `walnut`, `apricot`, `pistachio`, `pomegranate`)
		var is_sax := (sp == "saxaul")
		var is_pop := (sp == "poplar")
		var h_tr2 := (3.2 if is_sax else (9.4 if is_pop else 5.6)) * sc
		var c_lf := Color(0.34, 0.48, 0.24)
		if sp == "apricot":
			c_lf = Color(0.76, 0.52, 0.20)
		elif sp == "pomegranate":
			c_lf = Color(0.62, 0.26, 0.18)
		elif sp == "poplar":
			c_lf = Color(0.78, 0.64, 0.16)
		elif is_sax:
			c_lf = Color(0.36, 0.44, 0.28)
		c_lf = c_lf.lerp(Color(0.42, 0.38, 0.32), dead_k)
		var fork_y := h_tr2 * 0.42
		_add_tube(st, [Vector3(0.0, -0.28, 0.0), Vector3(0.05 * sc, fork_y, 0.0)], [0.22 * sc, 0.15 * sc], [c_bark, c_bark], 8)
		var n_br := 4
		for bri: int in range(n_br):
			var ba := float(bri) * TAU / float(n_br) + 0.35
			var spread := (0.65 if is_pop else 1.45) * sc
			var btip := Vector3(sin(ba) * spread, h_tr2 * 0.88, cos(ba) * spread)
			_add_tube(st, [Vector3(0.05 * sc, fork_y, 0.0), btip], [0.10 * sc, 0.03 * sc], [c_bark, c_bark], 6)
			for li2: int in range(6):
				_add_curved_frond(st, btip, float(li2) * TAU / 6.0, 0.24, 0.28, 1.05 * sc, 0.38 * sc, c_lf * 0.85, c_lf * 1.12, 4)

	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func build_landforms_rotors_lanterns_and_camps(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	nomads_kit: Dictionary,
	tents_kit: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "NSemiaridLandformsAndCamps"
	parent.add_child(grp)

	var rotors: Array[Node3D] = []
	var drift_lanterns: Array[Dictionary] = []
	var lantern_lights: Array[OmniLight3D] = []
	var buildings_placed := 0

	if station_id == "steppe":
		# 1a. 14 Hero Wind-Spinning 8-Vane `trumpet` Rotor Bells across the Walking Steppe!
		var rng_r := KRand.Stream.new(0x4E53524F)
		for ri: int in range(14):
			var rx := -78.0 + float(ri % 5) * 38.0 + (rng_r.next() - 0.5) * 14.0
			var rz := -56.0 + float(ri / 5) * 44.0 + (rng_r.next() - 0.5) * 14.0
			var ry := float(sampler.call("terrain_h", rx, rz))
			var rotor_piv := _spawn_spinning_trumpet_rotor(grp, Vector3(rx, ry, rz), mats["flora_vcol"] as Material, ri)
			rotors.append(rotor_piv)
			avoid_2d.append(Vector3(rx, rz, 2.2))

		# 1b. 16 Nocturnal Amber-Gold `lantern` Drift Bulbs (`steppe` ONLY — `0` glow by day, detaching & rising softly at night with localized `OmniLight3D`s!)
		var bulb_mesh := SphereMesh.new()
		bulb_mesh.radius = 0.22
		bulb_mesh.height = 0.52
		bulb_mesh.radial_segments = 18
		bulb_mesh.rings = 10
		for li: int in range(16):
			var la := float(li) * TAU / 16.0 + 0.3
			var lr := 16.0 + float(li % 4) * 18.0
			var lx := cos(la) * lr
			var lz := sin(la) * lr
			var ly := float(sampler.call("terrain_h", lx, lz))
			var l_node := Node3D.new()
			l_node.name = "SteppeNightLanternBulb_%d" % li
			var base_pos := Vector3(lx, ly + 1.85 + float(li % 3) * 0.45, lz)
			l_node.position = base_pos
			var bmi := MeshInstance3D.new()
			bmi.mesh = bulb_mesh
			bmi.material_override = mats["lantern_bulb"] as Material
			l_node.add_child(bmi)
			if li < 8:
				var omni := OmniLight3D.new()
				omni.name = "LanternAmberGlow_%d" % li
				omni.light_color = Color(0.94, 0.82, 0.44)
				omni.light_energy = 0.0
				omni.omni_range = 11.5
				omni.omni_attenuation = 1.4
				l_node.add_child(omni)
				lantern_lights.append(omni)
			grp.add_child(l_node)
			drift_lanterns.append({
				"node": l_node,
				"base": base_pos,
				"detached": (li % 2 == 0),
				"ph": float(li) * 0.85,
			})

	elif station_id == "strandlines":
		# Selenite gypsum crystal slabs protruding along the 18+ concentric aragonite recession steps!
		for si: int in range(12):
			var sa := float(si) * TAU / 12.0 + 0.2
			var sr := 34.0 + float(si % 3) * 26.0
			var sx := cos(sa) * sr
			var sz := sin(sa) * sr
			var sy := float(sampler.call("terrain_h", sx, sz))
			var smi := MeshInstance3D.new()
			smi.name = "StrandlineSeleniteSlab_%d" % si
			smi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.8, 1.35, 0.65), 0.10, mats["selenite_gypsum"] as Material, 5151 + si, 12, 8)
			smi.position = Vector3(sx, sy + 0.15, sz)
			smi.rotation = Vector3(0.28, sa, 0.15)
			grp.add_child(smi)
			avoid_2d.append(Vector3(sx, sz, 2.5))

	# 2. Hydrated Steppe Pastoralist & Salt-Cutter Camps (`desert-nomads.glb`, `tents.glb`)
	var b_specs: Array = []
	var camp_anchor := Vector2(22.0, -18.0)
	match station_id:
		"steppe":
			b_specs = [
				[nomads_kit, "tent-bayt-great#0", 24.0, -14.0, -0.35],
				[nomads_kit, "dn_tent_weaver_sadu#0", 40.0, -6.0, -0.55],
				[nomads_kit, "dn_tent_guest_camel_line#0", 14.0, -30.0, 0.20],
				[tents_kit, "tn-camp-halt#0", 34.0, -28.0, -0.15],
			]
			camp_anchor = Vector2(26.0, -20.0)
		"high":
			b_specs = [
				[nomads_kit, "tent-hide-wedge#0", -24.0, -22.0, 0.35],
				[nomads_kit, "tent-tuareg#0", -12.0, -30.0, -0.20],
				[tents_kit, "tn-struck-camel-bale#0", -28.0, -32.0, 0.50],
			]
			camp_anchor = Vector2(-18.0, -26.0)
		_:
			b_specs = [
				[nomads_kit, "tent-khaima-small#0", -58.0, -44.0, 0.45],
				[nomads_kit, "tent-supply#0", -74.0, -34.0, 0.25],
				[tents_kit, "tn-camp-halt#0", -62.0, -58.0, -0.30],
			]
			camp_anchor = Vector2(-64.0, -46.0)

	for bi: int in range(b_specs.size()):
		var br: Array = b_specs[bi]
		var inst := KitPbrHydrator.spawn_seated_kit_proto(
			grp, br[0] as Dictionary, str(br[1]), "NsNomad_%s_%d" % [station_id, bi],
			float(br[2]), float(br[3]), float(br[4]), 1.0, sampler, mats["steppe_rock"] as Material
		)
		if inst != null:
			buildings_placed += 1
			avoid_2d.append(Vector3(float(br[2]), float(br[3]), 9.5))

	var trade_placed := _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 5.5, camp_anchor.y - 4.5, 6.0))

	return {
		"rotors": rotors,
		"drift_lanterns": drift_lanterns,
		"lantern_lights": lantern_lights,
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
	}


static func _spawn_spinning_trumpet_rotor(parent: Node3D, base_p: Vector3, mat: Material, idx: int) -> Node3D:
	var root := Node3D.new()
	root.name = "WindTrumpetHero_%d" % idx
	root.position = base_p
	parent.add_child(root)

	var st_s := SurfaceTool.new()
	st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cf := Color(0.56, 0.50, 0.40)
	_add_tube(st_s, [Vector3(0.0, -0.22, 0.0), Vector3(0.0, 1.55, 0.0), Vector3(0.0, 2.25, 0.26)], [0.16, 0.11, 0.08], [cf, cf, cf], 8)
	var smi := MeshInstance3D.new()
	smi.mesh = st_s.commit()
	smi.material_override = mat
	root.add_child(smi)

	var rotor := Node3D.new()
	rotor.name = "Trumpet8VaneRotor"
	rotor.position = Vector3(0.0, 2.25, 0.30)
	root.add_child(rotor)

	var st_r := SurfaceTool.new()
	st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cv := Color(0.76, 0.64, 0.40)
	_add_ellipsoid(st_r, Vector3.ZERO, Vector3(0.11, 0.11, 0.14), cf, cv, 10, 6)
	for vi: int in range(8):
		var a := float(vi) * TAU / 8.0
		var p0 := Vector3(cos(a) * 0.08, sin(a) * 0.08, 0.0)
		var p1 := Vector3(cos(a + 0.22) * 0.68, sin(a + 0.22) * 0.68, 0.12)
		var p2 := Vector3(cos(a - 0.18) * 0.64, sin(a - 0.18) * 0.64, -0.06)
		var nrm := ((p1 - p0).cross(p2 - p0)).normalized()
		for vp: Vector3 in [p0, p1, p2]:
			st_r.set_color(cv)
			st_r.set_normal(nrm)
			st_r.add_vertex(vp)
	var rmi := MeshInstance3D.new()
	rmi.mesh = st_r.commit()
	rmi.material_override = mat
	rotor.add_child(rmi)
	return rotor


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
		["borate_crystal_blocks", Vector2(0.0, 0.0), Vector3(0.90, 0.42, 0.66), "selenite_gypsum"],
		["selenite_gypsum_slabs", Vector2(1.45, 0.20), Vector3(1.12, 0.36, 0.68), "selenite_gypsum"],
		["rose_potash_kegs", Vector2(2.80, -0.15), Vector3(0.68, 0.66, 0.68), "rose_potash"],
		["saxaul_charcoal_sacks", Vector2(0.55, 1.35), Vector3(0.86, 0.56, 0.72), "saxaul_char"],
		["feral_pistachio_crates", Vector2(2.05, 1.45), Vector3(0.94, 0.48, 0.68), "pistachio_wood"],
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
		mi.name = "NsTradeCargo_%s" % str(sr[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.10, mats[str(sr[3])] as Material, 5301 + si, 10, 6)
		mi.material_override = mats[str(sr[3])] as Material
		mi.position = Vector3(px, py - 0.06, pz)
		mi.set_meta("trade_good", str(sr[0]))
		parent.add_child(mi)
		placed += 1

	var sx := tx0 - 1.35
	var sz_p := tz0 + 0.60
	var sy := float(sampler.call("terrain_h", sx, sz_p))
	var stele := MeshInstance3D.new()
	stele.name = "NsKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.76, 1.60, 0.34), 0.07, mats["steppe_rock"] as Material, 5399, 10, 8)
	stele.position = Vector3(sx, sy - 0.08, sz_p)
	parent.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "NsKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.54, 0.36)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat("steppe " + station_id)
	pq.position = Vector3(sx, sy + 0.88, sz_p + 0.21)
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
	grp.name = "NSemiarid5StageFlora"
	parent.add_child(grp)

	var weights: Dictionary = {}
	match station_id:
		"steppe":
			weights = {
				"frill": 95, "trumpet": 85, "lantern": 75,
				"strider": 80, "mace": 70, "bead": 75, "sail": 75, "star": 70, "censer": 65, "horn": 65,
				"egg": 70, "furler": 85, "hitcher": 85, "stepcone": 65, "window": 75, "finger": 70,
				"saxaul": 95, "apple": 24, "walnut": 18, "apricot": 24, "pistachio": 28, "pomegranate": 22, "poplar": 26, "tumbler": 95,
			}
		"high":
			weights = {
				"drypine": 85, "dryfir": 75, "juniper": 95, "pinyon": 80, "bristlecone": 70,
				"frill": 55, "furler": 75, "star": 80, "cushion_horn": 0, "horn": 70, "egg": 65,
			}
		_:
			weights = {
				"stepcone": 185, "window": 145, "finger": 135, "bead": 110, "star": 95,
				"sail": 85, "furler": 90, "saxaul": 75, "tumbler": 95, "frill": 65, "trumpet": 60,
			}

	var rng := KRand.Stream.new(0x4E53464C + station_id.hash())
	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var species_present := 0
	var snowbed_violations := 0

	for sp: String in weights.keys():
		var target_n := int(weights[sp])
		if target_n <= 0 or not protos.has(sp):
			continue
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

			# Strictly ZERO plants rooted on south-aspect snowbeds on `high`!
			if is_in_snowbed(station_id, px, pz):
				continue

			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if wy > py - 0.14:
				continue

			var hit_avoid := false
			for av: Vector3 in avoid_2d:
				if Vector2(px - av.x, pz - av.y).length() < av.z:
					hit_avoid = true
					break
			if hit_avoid:
				continue

			var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
			if nrm.y < (0.72 if is_tree else 0.58):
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

			var xf := _grounded_xform(px, py - 0.04, pz, nrm, rng.next() * TAU, 0.86 + 0.32 * rng.next(), 0.18 if is_tree else 0.56)
			(bucket_xforms[stg] as Array).append(xf)
			if is_in_snowbed(station_id, px, pz):
				snowbed_violations += 1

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
			mmi.name = "NsFlora_%s_s%d" % [sp, stg_i]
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
		"snowbed_violations": snowbed_violations,
	}
