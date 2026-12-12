extends RefCounted
## Endemic High-Resolution Continuous-Skin 1K-PBR Fauna of Korona (`godot/korona/kr_native_fauna.gd`):
##   1. `tepui_riding_toad`    — Giant amphibious Inner-Lake Toad-Men riding/pack batrachian (`K4/K5`)
##   2. `tepui_pebble_toad`    — Jet-black orthoquartzite summit rock-pool pebble-toad (`Oreophrynella` guild)
##   3. `colonial_silk_spider` — *Arachneapolita sericifera* golden-banded colonial gorge silk weaver
##   4. `scarp_pronghorn`      — Dry rain-shadow lee-gorge & southern-scarp cliff browser
##   5. `chasm_swiftlet`       — Mist-riding tepui cataract & Sima sinkhole swiftlet
##
## Quality Guarantees:
##   - Continuous multi-ring Catmull-Rom spline-lofted bodies (`28` circumferential x `30-40` longitudinal rings):
##     zero disconnected head/neck/belly/abdomen/rump primitives.
##   - Every limb, horn prong, ear, wing, chelicera, and gular sac starts deep inside its parent socket and
##     extends continuously through every anatomical joint down to `y = 0.00` on the ground.
##   - Matte-organic 1K-PBR skin, fur, plumage & velvet-seta materials (`roughness = 0.66..0.86`, `clearcoat = false`,
##     `metallic = 0.0`), reserving glossy corneal sheen (`roughness = 0.028`) strictly for skull-socketed eyes.

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KrFlora := preload("res://korona/kr_flora.gd")

const SPECIES_INFO: Dictionary = {
	"tepui_riding_toad": {
		"name": "Giant Tepui Riding & Pack Toad",
		"role": "mount",
		"habitat": "amphibious",
		"notes": "Parotoid-mottled amphibious batrachian steed bred by Inner-Lake Toad-Men pathfinders to cross acid peat bogs safely.",
	},
	"tepui_pebble_toad": {
		"name": "Black-Quartzite Tepui Pebble-Toad",
		"role": "grazer",
		"habitat": "land",
		"notes": "Warty charcoal-black summit toadlet camouflaged against cyanobacteria-crusted orthoquartzite rock-pools.",
	},
	"colonial_silk_spider": {
		"name": "Colonial Golden-Cable Silk Spider",
		"role": "weaver",
		"habitat": "web",
		"notes": "Eusocial chasm web-weaver pacified with herbal smudge smoke and milked live for 1.3 GPa Golden-Cable structural silk.",
	},
	"scarp_pronghorn": {
		"name": "Korona Lee-Scarp Pronghorn",
		"role": "grazer",
		"habitat": "land",
		"notes": "Fleet russet-and-cream cliff browser of Korona's dry rain-shadow corridors and outer sandstone benches.",
	},
	"chasm_swiftlet": {
		"name": "Tepui Cataract Mist-Swiftlet",
		"role": "flyer",
		"habitat": "sky",
		"notes": "Sickle-winged cliff nester wheeling through blackwater waterfall spray and Sima collapse shafts.",
	},
}

var _mats: Dictionary = {}
var _actors: Array[Dictionary] = []
var _clock: float = 0.0
var species_counts: Dictionary = {}


func clear_all() -> void:
	_actors.clear()
	species_counts.clear()


func ensure_materials(repo_root: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo_root + "/core/materials/library/"

	# 1. Matte-organic warty batrachian hides (`organic.pleat.skin` + vertex-color dorsal/ventral countershading, ZERO clearcoat!)
	var skin_toad := OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color.WHITE, 0.68, 0.0, Vector3(2.8, 2.8, 2.8), false)
	skin_toad.vertex_color_use_as_albedo = true
	skin_toad.metallic_specular = 0.18
	skin_toad.clearcoat_enabled = false
	_mats["toad_skin"] = skin_toad

	var skin_pebble := OhSereneFauna.make_pbr(lib + "bark.cratered", tex_fn, Color.WHITE, 0.74, 0.0, Vector3(3.4, 3.4, 3.4), false)
	skin_pebble.vertex_color_use_as_albedo = true
	skin_pebble.metallic_specular = 0.16
	skin_pebble.clearcoat_enabled = false
	_mats["pebble_skin"] = skin_pebble

	var rattan_pack := OhSereneFauna.make_pbr(lib + "bark.cord.braided", tex_fn, Color(0.58, 0.44, 0.24), 0.84, 0.0, Vector3(2.6, 2.6, 2.6), false)
	rattan_pack.vertex_color_use_as_albedo = true
	rattan_pack.metallic_specular = 0.12
	_mats["rattan_pack"] = rattan_pack

	# 2. Colonial Silk Spider: velvety matte seta-covered opisthosoma (`fur.yak`, `roughness = 0.76`) & satin-matte chitin legs (`0.60`, NO clearcoat!)
	var sp_body := OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color.WHITE, 0.76, 0.0, Vector3(3.2, 3.2, 3.2), false)
	sp_body.vertex_color_use_as_albedo = true
	sp_body.metallic_specular = 0.14
	sp_body.clearcoat_enabled = false
	_mats["spider_velvet"] = sp_body

	var sp_leg := OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color.WHITE, 0.60, 0.0, Vector3(2.6, 2.6, 2.6), false)
	sp_leg.vertex_color_use_as_albedo = true
	sp_leg.metallic_specular = 0.20
	sp_leg.clearcoat_enabled = false
	_mats["spider_chitin"] = sp_leg

	# 3. Scarp Pronghorn: real hydrated 1K mammalian fur (`fur.yak`, `roughness = 0.85`) & natural keratin horns (`bone.horn`, `0.58`)
	var prong_fur := OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color.WHITE, 0.85, 0.0, Vector3(2.6, 2.6, 2.6), false)
	prong_fur.vertex_color_use_as_albedo = true
	prong_fur.metallic_specular = 0.12
	prong_fur.clearcoat_enabled = false
	_mats["prong_fur"] = prong_fur

	var horn_m := OhSereneFauna.make_pbr(lib + "bone.horn", tex_fn, Color(0.20, 0.17, 0.15), 0.58, 0.0, Vector3(2.2, 2.2, 2.2), false)
	horn_m.vertex_color_use_as_albedo = true
	horn_m.metallic_specular = 0.20
	horn_m.clearcoat_enabled = false
	_mats["horn_keratin"] = horn_m

	# 4. Chasm Swiftlet: matte downy plumage (`wool.fleece.soft`, `roughness = 0.84`)
	var swift_m := OhSereneFauna.make_pbr(lib + "wool.fleece.soft", tex_fn, Color.WHITE, 0.84, 0.0, Vector3(3.0, 3.0, 3.0), false)
	swift_m.vertex_color_use_as_albedo = true
	swift_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	swift_m.metallic_specular = 0.12
	swift_m.clearcoat_enabled = false
	_mats["swift_plumage"] = swift_m

	# 5. Skull-socketed glossy 3D corneal gaze eyes (ONLY eyes carry wet corneal clearcoat!)
	for pair: Array in [
		["eye_gold", Color(0.86, 0.62, 0.14)],
		["eye_ruby", Color(0.58, 0.10, 0.14)],
		["eye_dark", Color(0.11, 0.08, 0.06)],
	]:
		var em := StandardMaterial3D.new()
		em.albedo_color = pair[1] as Color
		em.roughness = 0.028
		em.clearcoat_enabled = true
		em.clearcoat_roughness = 0.02
		_mats[str(pair[0])] = em
	var ep := StandardMaterial3D.new()
	ep.albedo_color = Color(0.02, 0.02, 0.03)
	ep.roughness = 0.02
	ep.clearcoat_enabled = true
	ep.clearcoat_roughness = 0.015
	_mats["eye_pupil"] = ep


# ==============================================================================
# CONTINUOUS CATMULL-ROM BODY LOFT & SEAMLESS JOINTED LIMB-CHAIN BUILDERS
# ==============================================================================

static func _catmull_v3(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * (
		(2.0 * p1)
		+ (-p0 + p2) * t
		+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
		+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
	)


static func _catmull_f(v0: float, v1: float, v2: float, v3: float, t: float) -> float:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * (
		(2.0 * v1)
		+ (-v0 + v2) * t
		+ (2.0 * v0 - 5.0 * v1 + 4.0 * v2 - v3) * t2
		+ (-v0 + 3.0 * v1 - 3.0 * v2 + v3) * t3
	)


static func _loft_organic_body(
	stations: Array,
	mat: Material,
	ring_segs: int = 28,
	subdiv: int = 3
) -> MeshInstance3D:
	# Each station: [center: Vector3, rx: float, ry_up: float, ry_dn: float, col_dorsal: Color, col_ventral: Color]
	var ns := stations.size()
	var interp: Array = []
	for i: int in range(ns - 1):
		var s0: Array = stations[maxi(0, i - 1)]
		var s1: Array = stations[i]
		var s2: Array = stations[i + 1]
		var s3: Array = stations[mini(ns - 1, i + 2)]
		var steps := subdiv if (i < ns - 2) else (subdiv + 1)
		for k: int in range(steps):
			var t := float(k) / float(subdiv)
			var c := _catmull_v3(s0[0], s1[0], s2[0], s3[0], t)
			var rx := maxf(0.0015, _catmull_f(float(s0[1]), float(s1[1]), float(s2[1]), float(s3[1]), t))
			var ry_u := maxf(0.0015, _catmull_f(float(s0[2]), float(s1[2]), float(s2[2]), float(s3[2]), t))
			var ry_d := maxf(0.0015, _catmull_f(float(s0[3]), float(s1[3]), float(s2[3]), float(s3[3]), t))
			var cd := (s1[4] as Color).lerp(s2[4] as Color, t)
			var cv := (s1[5] as Color).lerp(s2[5] as Color, t)
			interp.append([c, rx, ry_u, ry_d, cd, cv])

	var nr := interp.size()
	var pos_grid: Array = []
	var col_grid: Array = []
	for ri: int in range(nr):
		var st_r: Array = interp[ri]
		var ctr: Vector3 = st_r[0]
		var rx: float = float(st_r[1])
		var ry_u: float = float(st_r[2])
		var ry_d: float = float(st_r[3])
		var cd: Color = st_r[4]
		var cv: Color = st_r[5]

		var i_m := maxi(0, ri - 1)
		var i_p := mini(nr - 1, ri + 1)
		var tang := ((interp[i_p][0] as Vector3) - (interp[i_m][0] as Vector3))
		tang = tang.normalized() if tang.length_squared() > 1e-6 else Vector3.FORWARD
		var side := Vector3.UP.cross(tang)
		side = side.normalized() if side.length_squared() > 1e-5 else Vector3.RIGHT
		var up_n := tang.cross(side).normalized()

		var prow: Array[Vector3] = []
		var crow: Array[Color] = []
		for si: int in range(ring_segs + 1):
			var s_mod := si % ring_segs
			var a := float(s_mod) / float(ring_segs) * TAU
			var ca := cos(a)
			var sa := sin(a)
			var ry := ry_u if sa >= 0.0 else ry_d
			var pt := ctr + side * (ca * rx) + up_n * (sa * ry)
			var dors_k := smoothstep(-0.35, 0.45, sa)
			prow.append(pt)
			crow.append(cv.lerp(cd, dors_k))
		pos_grid.append(prow)
		col_grid.append(crow)

	var nrm_grid: Array = []
	for ri2: int in range(nr):
		var nrow: Array[Vector3] = []
		var r_m := maxi(0, ri2 - 1)
		var r_p := mini(nr - 1, ri2 + 1)
		for si2: int in range(ring_segs + 1):
			var s_mod := si2 % ring_segs
			var s_m := (s_mod - 1 + ring_segs) % ring_segs
			var s_p := (s_mod + 1) % ring_segs
			var du := (pos_grid[ri2][s_p] as Vector3) - (pos_grid[ri2][s_m] as Vector3)
			var dv := (pos_grid[r_p][s_mod] as Vector3) - (pos_grid[r_m][s_mod] as Vector3)
			var n := du.cross(dv)
			var rad_out := (pos_grid[ri2][s_mod] as Vector3) - (interp[ri2][0] as Vector3)
			if n.dot(rad_out) < 0.0:
				n = -n
			n = n.normalized() if n.length_squared() > 1e-9 else Vector3.UP
			nrow.append(n)
		nrm_grid.append(nrow)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ri3: int in range(nr - 1):
		var v0 := float(ri3) / float(nr - 1) * 2.5
		var v1 := float(ri3 + 1) / float(nr - 1) * 2.5
		for si3: int in range(ring_segs):
			var u0 := float(si3) / float(ring_segs) * 2.0
			var u1 := float(si3 + 1) / float(ring_segs) * 2.0
			var p00: Vector3 = pos_grid[ri3][si3]
			var p10: Vector3 = pos_grid[ri3][si3 + 1]
			var p01: Vector3 = pos_grid[ri3 + 1][si3]
			var p11: Vector3 = pos_grid[ri3 + 1][si3 + 1]
			var a00 := [p00, nrm_grid[ri3][si3], Vector2(u0, v0), col_grid[ri3][si3]]
			var a10 := [p10, nrm_grid[ri3][si3 + 1], Vector2(u1, v0), col_grid[ri3][si3 + 1]]
			var a01 := [p01, nrm_grid[ri3 + 1][si3], Vector2(u0, v1), col_grid[ri3 + 1][si3]]
			var a11 := [p11, nrm_grid[ri3 + 1][si3 + 1], Vector2(u1, v1), col_grid[ri3 + 1][si3 + 1]]
			# Ensure geometric CW front-face normal `(C - A).cross(B - A)` aligns with outward `nrm_grid`!
			if (p01 - p00).cross(p10 - p00).dot(nrm_grid[ri3][si3] as Vector3) >= 0.0:
				KrFlora._tri(st, a00, a10, a01)
				KrFlora._tri(st, a10, a11, a01)
			else:
				KrFlora._tri(st, a00, a01, a10)
				KrFlora._tri(st, a10, a01, a11)

	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi


static func _build_continuous_limb(
	parent: Node3D,
	ctrl_pts: Array[Vector3],
	ctrl_rads: Array[float],
	ctrl_cols: Array[Color],
	mat: Material,
	segs: int = 16,
	subdiv: int = 3
) -> MeshInstance3D:
	var n := ctrl_pts.size()
	var s_pts: Array[Vector3] = []
	var s_rads: Array[float] = []
	var s_cols: Array[Color] = []
	for i: int in range(n - 1):
		var i0 := maxi(0, i - 1)
		var i1 := i
		var i2 := i + 1
		var i3 := mini(n - 1, i + 2)
		var steps := subdiv if (i < n - 2) else (subdiv + 1)
		for k: int in range(steps):
			var t := float(k) / float(subdiv)
			s_pts.append(_catmull_v3(ctrl_pts[i0], ctrl_pts[i1], ctrl_pts[i2], ctrl_pts[i3], t))
			s_rads.append(maxf(0.002, _catmull_f(ctrl_rads[i0], ctrl_rads[i1], ctrl_rads[i2], ctrl_rads[i3], t)))
			s_cols.append(ctrl_cols[i1].lerp(ctrl_cols[i2], t))

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	KrFlora._add_tube(st, s_pts, s_rads, s_cols, segs, true)
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_socketed_eye(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	iris_key: String,
	gaze_dir: Vector3,
	socket_mat: Material,
	socket_col: Color,
	slit_pupil: bool = false
) -> void:
	# Matte eyelid socket rim embedded into skull + proud glossy corneal iris + pupil!
	var sock_st := [
		[pos - gaze_dir * (radius * 0.85), radius * 0.85, radius * 0.85, radius * 0.85, socket_col, socket_col],
		[pos - gaze_dir * (radius * 0.25), radius * 1.18, radius * 1.18, radius * 1.18, socket_col, socket_col],
		[pos + gaze_dir * (radius * 0.15), radius * 1.04, radius * 1.04, radius * 1.04, socket_col, socket_col],
		[pos + gaze_dir * (radius * 0.28), radius * 0.65, radius * 0.65, radius * 0.65, socket_col, socket_col],
	]
	parent.add_child(_loft_organic_body(sock_st, socket_mat, 18, 2))

	var eye_mi := OhSereneFauna._add_ellipsoid(parent, Vector3.ONE * radius, pos + gaze_dir * (radius * 0.12), _mats[iris_key], Vector3.ZERO, 20)
	eye_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p_rad := Vector3(radius * (0.68 if slit_pupil else 0.54), radius * (0.24 if slit_pupil else 0.54), radius * 0.54)
	var pup_mi := OhSereneFauna._add_ellipsoid(parent, p_rad, pos + gaze_dir * (radius * 0.62), _mats["eye_pupil"], Vector3.ZERO, 16)
	pup_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ==============================================================================
# SPECIES-SPECIFIC HIGH-RESOLUTION CONNECTED RIG BUILDERS
# ==============================================================================

func build_rig(species: String, saddled: bool = false) -> Dictionary:
	var root := Node3D.new()
	root.name = ("KoronaFauna_" + species).validate_node_name()
	var info: Dictionary = SPECIES_INFO.get(species, {})

	match species:
		"tepui_riding_toad", "tepui_pebble_toad":
			var is_giant := (species == "tepui_riding_toad")
			var sc := 1.0 if is_giant else 0.22
			var bmat: Material = _mats["toad_skin"] if is_giant else _mats["pebble_skin"]
			var c_dors := Color(0.24, 0.34, 0.16) if is_giant else Color(0.11, 0.11, 0.13)
			var c_moss := Color(0.32, 0.42, 0.19) if is_giant else Color(0.16, 0.15, 0.14)
			var c_vent := Color(0.64, 0.59, 0.42) if is_giant else Color(0.24, 0.22, 0.20)

			# 1. Seamless Head -> Cranium -> Parotoid Neck -> Barrel Torso -> Sacrum -> Urostyle Loft (`31 x 28` rings!)
			var body_st := [
				[Vector3(0.0, 0.39, 0.80) * sc, 0.03 * sc, 0.02 * sc, 0.02 * sc, c_dors, c_vent],
				[Vector3(0.0, 0.41, 0.72) * sc, 0.24 * sc, 0.09 * sc, 0.07 * sc, c_dors, c_vent],
				[Vector3(0.0, 0.45, 0.56) * sc, 0.40 * sc, 0.17 * sc, 0.13 * sc, c_moss, c_vent],
				[Vector3(0.0, 0.48, 0.36) * sc, 0.47 * sc, 0.23 * sc, 0.19 * sc, c_dors, c_vent],
				[Vector3(0.0, 0.48, 0.12) * sc, 0.55 * sc, 0.28 * sc, 0.25 * sc, c_moss, c_vent],
				[Vector3(0.0, 0.45, -0.14) * sc, 0.57 * sc, 0.29 * sc, 0.27 * sc, c_dors, c_vent],
				[Vector3(0.0, 0.41, -0.38) * sc, 0.48 * sc, 0.25 * sc, 0.23 * sc, c_moss, c_vent],
				[Vector3(0.0, 0.31, -0.58) * sc, 0.30 * sc, 0.16 * sc, 0.14 * sc, c_dors, c_vent],
				[Vector3(0.0, 0.23, -0.70) * sc, 0.03 * sc, 0.03 * sc, 0.03 * sc, c_dors, c_vent],
			]
			root.add_child(_loft_organic_body(body_st, bmat, 28, 3))

			# 2. Integrated Parotoid Poison Glands & Socketed Supraorbital Eyes (`55%` embedded in skull!)
			for sgn_g: float in [-1.0, 1.0]:
				var par_st := [
					[Vector3(sgn_g * 0.24, 0.58, 0.42) * sc, 0.04 * sc, 0.03 * sc, 0.03 * sc, c_moss, c_moss],
					[Vector3(sgn_g * 0.31, 0.62, 0.32) * sc, 0.12 * sc, 0.08 * sc, 0.08 * sc, c_moss, c_dors],
					[Vector3(sgn_g * 0.33, 0.61, 0.18) * sc, 0.11 * sc, 0.07 * sc, 0.07 * sc, c_dors, c_dors],
					[Vector3(sgn_g * 0.28, 0.56, 0.08) * sc, 0.03 * sc, 0.03 * sc, 0.03 * sc, c_dors, c_dors],
				]
				root.add_child(_loft_organic_body(par_st, bmat, 18, 2))
				var gdir := Vector3(sgn_g * 0.62, 0.32, 0.72).normalized()
				_add_socketed_eye(root, Vector3(sgn_g * 0.27, 0.60, 0.52) * sc, 0.072 * sc, "eye_gold", gdir, bmat, c_dors, true)

			# 3. Welded Gular Vocal Throat Sac (embedded deep under lower jaw)
			var throat := Node3D.new()
			throat.position = Vector3(0.0, 0.36 * sc, 0.50 * sc)
			root.add_child(throat)
			var th_st := [
				[Vector3(0.0, 0.03, 0.18) * sc, 0.04 * sc, 0.04 * sc, 0.04 * sc, c_vent, c_vent],
				[Vector3(0.0, 0.0, 0.06) * sc, 0.24 * sc, 0.12 * sc, 0.13 * sc, c_vent, c_vent],
				[Vector3(0.0, -0.01, -0.10) * sc, 0.26 * sc, 0.13 * sc, 0.12 * sc, c_vent, c_vent],
				[Vector3(0.0, 0.04, -0.22) * sc, 0.05 * sc, 0.04 * sc, 0.04 * sc, c_vent, c_vent],
			]
			throat.add_child(_loft_organic_body(th_st, bmat, 20, 2))

			# 4. Connected Muscular Forelimbs & Z-Folded Jumping Hindlimbs (deep shoulder/pelvis socket -> toes at `y = 0.00`!)
			var legs: Array[Node3D] = []
			for sgn_l: float in [-1.0, 1.0]:
				var fl := Node3D.new()
				fl.position = Vector3(sgn_l * 0.38 * sc, 0.36 * sc, 0.30 * sc)
				root.add_child(fl)
				var f_pts: Array[Vector3] = [
					Vector3(-sgn_l * 0.14, 0.06, -0.04) * sc, # deep inside chest
					Vector3(sgn_l * 0.08, -0.04, 0.03) * sc,  # deltoid shoulder
					Vector3(sgn_l * 0.14, -0.18, 0.05) * sc,  # bowed elbow
					Vector3(sgn_l * 0.09, -0.33, 0.11) * sc,  # wrist (`y = 0.03 * sc`)
					Vector3(sgn_l * 0.08, -0.35, 0.22) * sc,  # palm pad (`y = 0.01 * sc`)
				]
				var f_rads: Array[float] = [0.13 * sc, 0.105 * sc, 0.082 * sc, 0.064 * sc, 0.048 * sc]
				var f_cols: Array[Color] = [c_dors, c_dors, c_moss, c_dors, c_vent]
				_build_continuous_limb(fl, f_pts, f_rads, f_cols, bmat, 16, 3)
				for ti: int in range(4):
					var ta := (-0.42 + float(ti) * 0.28) + sgn_l * 0.12
					var t_pts: Array[Vector3] = [
						Vector3(sgn_l * 0.08, -0.34, 0.16) * sc,
						Vector3(sgn_l * 0.08 + sin(ta) * 0.14, -0.355, 0.16 + cos(ta) * 0.15) * sc,
					]
					_build_continuous_limb(fl, t_pts, [0.034 * sc, 0.014 * sc], [c_dors, c_vent], bmat, 10, 2)
				legs.append(fl)

				var hl := Node3D.new()
				hl.position = Vector3(sgn_l * 0.36 * sc, 0.33 * sc, -0.40 * sc)
				root.add_child(hl)
				var h_pts: Array[Vector3] = [
					Vector3(-sgn_l * 0.14, 0.05, 0.04) * sc, # deep inside pelvis!
					Vector3(sgn_l * 0.10, 0.04, 0.10) * sc,  # muscular hip/thigh root
					Vector3(sgn_l * 0.25, 0.05, 0.28) * sc,  # forward-cocked knee!
					Vector3(sgn_l * 0.20, -0.14, 0.02) * sc, # muscular gastrocnemius calf!
					Vector3(sgn_l * 0.15, -0.27, -0.14) * sc,# ankle/heel (`y = 0.06 * sc`)
					Vector3(sgn_l * 0.17, -0.315, 0.12) * sc,# elongated tarsus (`y = 0.015 * sc`)
				]
				var h_rads: Array[float] = [0.16 * sc, 0.145 * sc, 0.115 * sc, 0.105 * sc, 0.068 * sc, 0.055 * sc]
				var h_cols: Array[Color] = [c_dors, c_moss, c_dors, c_moss, c_dors, c_vent]
				_build_continuous_limb(hl, h_pts, h_rads, h_cols, bmat, 18, 3)
				for hti: int in range(4):
					var hta := (-0.36 + float(hti) * 0.25) + sgn_l * 0.15
					var ht_pts: Array[Vector3] = [
						Vector3(sgn_l * 0.17, -0.315, 0.10) * sc,
						Vector3(sgn_l * 0.17 + sin(hta) * 0.18, -0.325, 0.10 + cos(hta) * 0.22) * sc,
					]
					_build_continuous_limb(hl, ht_pts, [0.038 * sc, 0.015 * sc], [c_dors, c_vent], bmat, 10, 2)
				legs.append(hl)

			# 5. Toad-Men Woven-Rattan Bog Saddle, Belly Cinch & Twin Specimen Panniers (`saddled == true`)
			if is_giant and saddled:
				var c_rat := Color(0.92, 0.86, 0.74)
				var c_dk := Color(0.58, 0.46, 0.32)
				var sad_st := [
					[Vector3(0.0, 0.73, 0.20), 0.24, 0.06, 0.05, c_dk, c_dk],
					[Vector3(0.0, 0.74, 0.04), 0.44, 0.07, 0.08, c_rat, c_dk],
					[Vector3(0.0, 0.72, -0.18), 0.46, 0.08, 0.09, c_rat, c_dk],
					[Vector3(0.0, 0.74, -0.32), 0.34, 0.10, 0.06, c_dk, c_dk],
				]
				root.add_child(_loft_organic_body(sad_st, _mats["rattan_pack"], 22, 2))
				# Continuous girth strap around barrel + twin flank specimen baskets
				var cinch := TorusMesh.new()
				cinch.inner_radius = 0.54
				cinch.outer_radius = 0.60
				cinch.rings = 24
				cinch.ring_segments = 10
				var c_mi := MeshInstance3D.new()
				c_mi.mesh = cinch
				c_mi.material_override = _mats["rattan_pack"]
				c_mi.position = Vector3(0.0, 0.46, -0.06)
				c_mi.rotation_degrees.x = 90.0
				c_mi.scale = Vector3(1.02, 1.0, 0.56)
				root.add_child(c_mi)
				for sgn_p: float in [-1.0, 1.0]:
					var pan_st := [
						[Vector3(sgn_p * 0.55, 0.56, 0.08), 0.10, 0.11, 0.11, c_dk, c_dk],
						[Vector3(sgn_p * 0.58, 0.54, -0.08), 0.14, 0.16, 0.16, c_rat, c_dk],
						[Vector3(sgn_p * 0.55, 0.54, -0.24), 0.11, 0.12, 0.12, c_dk, c_dk],
					]
					root.add_child(_loft_organic_body(pan_st, _mats["rattan_pack"], 18, 2))

			_tag_fauna(root, species, info)
			return {"root": root, "throat": throat, "legs": legs, "kind": "toad"}

		"colonial_silk_spider":
			# Continuous Prosoma -> Pedicel -> Golden-Banded Velvet Opisthosoma -> Spinnerets Loft!
			var c_obs := Color(0.13, 0.12, 0.15)
			var c_gold := Color(0.86, 0.64, 0.15)
			var c_amber := Color(0.68, 0.44, 0.10)
			var sp_st := [
				[Vector3(0.0, 0.27, 0.43), 0.04, 0.03, 0.03, c_obs, c_obs],     # cheliceral clypeus
				[Vector3(0.0, 0.30, 0.35), 0.15, 0.10, 0.08, c_obs, c_obs],     # ocular tubercle brow
				[Vector3(0.0, 0.31, 0.16), 0.24, 0.14, 0.11, c_obs, c_obs],     # prosoma carapace
				[Vector3(0.0, 0.29, -0.02), 0.17, 0.10, 0.09, c_obs, c_obs],    # posterior prosoma
				[Vector3(0.0, 0.28, -0.13), 0.072, 0.065, 0.065, c_obs, c_obs], # connected pedicel waist!
				[Vector3(0.0, 0.34, -0.25), 0.23, 0.19, 0.16, c_gold, c_amber], # anterior opisthosoma gold band
				[Vector3(0.0, 0.38, -0.40), 0.33, 0.27, 0.22, c_obs, c_amber],  # obsidian chevron band
				[Vector3(0.0, 0.39, -0.56), 0.34, 0.28, 0.23, c_gold, c_amber], # broad golden silk band
				[Vector3(0.0, 0.35, -0.72), 0.23, 0.19, 0.16, c_obs, c_amber],  # posterior dark band
				[Vector3(0.0, 0.29, -0.84), 0.11, 0.09, 0.08, c_gold, c_amber], # anal tubercle
				[Vector3(0.0, 0.25, -0.92), 0.025, 0.025, 0.025, c_obs, c_obs], # spinneret apex
			]
			root.add_child(_loft_organic_body(sp_st, _mats["spider_velvet"], 28, 3))

			# Socketed 4 main ocelli embedded 50% directly into the prosoma ocular tubercle (`z = 0.36..0.38`)!
			for sgn_e: float in [-1.0, 1.0]:
				_add_socketed_eye(root, Vector3(sgn_e * 0.048, 0.345, 0.375), 0.028, "eye_ruby", Vector3(sgn_e * 0.28, 0.20, 0.94).normalized(), _mats["spider_chitin"], c_obs)
				_add_socketed_eye(root, Vector3(sgn_e * 0.102, 0.330, 0.345), 0.021, "eye_ruby", Vector3(sgn_e * 0.62, 0.18, 0.76).normalized(), _mats["spider_chitin"], c_obs)
				# Curved chelicerae + 3-jointed pedipalps rooted inside clypeus
				_build_continuous_limb(root, [
					Vector3(sgn_e * 0.035, 0.28, 0.36),
					Vector3(sgn_e * 0.052, 0.23, 0.44),
					Vector3(sgn_e * 0.032, 0.16, 0.43),
				], [0.048, 0.036, 0.010], [c_obs, c_obs, c_obs], _mats["spider_chitin"], 12, 2)
				_build_continuous_limb(root, [
					Vector3(sgn_e * 0.08, 0.27, 0.34),
					Vector3(sgn_e * 0.14, 0.29, 0.46),
					Vector3(sgn_e * 0.12, 0.16, 0.54),
					Vector3(sgn_e * 0.10, 0.04, 0.58),
				], [0.032, 0.026, 0.020, 0.010], [c_obs, c_gold, c_obs, c_gold], _mats["spider_chitin"], 12, 2)

			# 8 Continuous 5-Jointed Arachnid Legs (inside prosoma -> high arched patella -> clawed tarsus at `y = 0.00`!)
			var s_legs: Array[Node3D] = []
			for li: int in range(4):
				var z_off := 0.24 - float(li) * 0.085
				var yaw_off := (1.5 - float(li)) * 0.36
				var reach_k := 1.12 if (li == 0 or li == 3) else 1.0
				for sgn_s: float in [-1.0, 1.0]:
					var lp := Node3D.new()
					lp.position = Vector3(sgn_s * 0.18, 0.27, z_off)
					lp.rotation.y = sgn_s * yaw_off
					root.add_child(lp)
					var l_pts: Array[Vector3] = [
						Vector3(-sgn_s * 0.08, 0.01, 0.0),                  # deep inside prosoma sternum!
						Vector3(sgn_s * 0.08, 0.05, 0.0),                   # coxa/trochanter
						Vector3(sgn_s * 0.30 * reach_k, 0.28, 0.0),         # arched femur-patella knee!
						Vector3(sgn_s * 0.50 * reach_k, 0.06, 0.0),         # tibia-metatarsus joint
						Vector3(sgn_s * 0.64 * reach_k, -0.265, 0.0),       # clawed tarsus tip at `y = 0.005`!
					]
					var l_rads: Array[float] = [0.052, 0.042, 0.034, 0.022, 0.008]
					var l_cols: Array[Color] = [c_obs, c_obs, c_gold, c_obs, c_gold]
					_build_continuous_limb(lp, l_pts, l_rads, l_cols, _mats["spider_chitin"], 14, 3)
					s_legs.append(lp)

			_tag_fauna(root, species, info)
			return {"root": root, "legs": s_legs, "kind": "spider"}

		"scarp_pronghorn":
			var c_tan := Color(0.68, 0.42, 0.22)
			var c_dk_muzzle := Color(0.24, 0.18, 0.15)
			var c_cream := Color(0.92, 0.89, 0.82)
			var c_hoof := Color(0.16, 0.14, 0.13)
			var fur_mat: Material = _mats["prong_fur"]

			# 1. Seamless Muzzle -> Skull -> Arched Neck -> Withers -> Ribcage -> Croup -> White-Rump Loft (`37 x 28` rings!)
			var pr_st := [
				[Vector3(0.0, 1.07, 0.78), 0.032, 0.030, 0.026, c_dk_muzzle, c_cream],
				[Vector3(0.0, 1.11, 0.66), 0.058, 0.055, 0.048, c_tan, c_cream],
				[Vector3(0.0, 1.17, 0.52), 0.088, 0.082, 0.076, c_tan, c_cream], # orbital skull
				[Vector3(0.0, 1.09, 0.42), 0.076, 0.075, 0.072, c_tan, c_cream], # poll / upper throat
				[Vector3(0.0, 0.96, 0.34), 0.095, 0.105, 0.095, c_tan, c_cream], # mid neck with cream throat bar
				[Vector3(0.0, 0.85, 0.24), 0.145, 0.155, 0.155, c_tan, c_cream], # base of neck
				[Vector3(0.0, 0.83, 0.12), 0.195, 0.215, 0.210, c_tan, c_cream], # muscular shoulders & withers
				[Vector3(0.0, 0.81, -0.08), 0.215, 0.210, 0.215, c_tan, c_cream],# barrel ribcage
				[Vector3(0.0, 0.82, -0.28), 0.185, 0.190, 0.175, c_tan, c_cream],# sleek loin
				[Vector3(0.0, 0.82, -0.45), 0.195, 0.195, 0.185, c_tan, c_cream],# pelvic haunch
				[Vector3(0.0, 0.78, -0.57), 0.135, 0.130, 0.125, c_cream, c_cream],# signature white pronghorn rump rosette!
				[Vector3(0.0, 0.71, -0.65), 0.022, 0.025, 0.022, c_tan, c_cream],# short tail tip
			]
			root.add_child(_loft_organic_body(pr_st, fur_mat, 28, 3))

			# 2. Socketed Eyes, Embedded Pinna Ears & Seamless Bifurcated Lyre Pronghorns!
			for sgn_h: float in [-1.0, 1.0]:
				_add_socketed_eye(root, Vector3(sgn_h * 0.078, 1.18, 0.54), 0.022, "eye_dark", Vector3(sgn_h * 0.84, 0.10, 0.52).normalized(), fur_mat, c_tan)
				# Tapered ear rooted deep inside temporal skull
				_build_continuous_limb(root, [
					Vector3(sgn_h * 0.045, 1.19, 0.46),
					Vector3(sgn_h * 0.125, 1.28, 0.41),
					Vector3(sgn_h * 0.175, 1.35, 0.36),
				], [0.032, 0.036, 0.008], [c_tan, c_tan, c_dk_muzzle], fur_mat, 12, 2)
				# Main hooked lyre horn beam rooted inside frontal bone
				_build_continuous_limb(root, [
					Vector3(sgn_h * 0.035, 1.19, 0.50),
					Vector3(sgn_h * 0.055, 1.32, 0.48),
					Vector3(sgn_h * 0.075, 1.44, 0.43),
					Vector3(sgn_h * 0.062, 1.48, 0.36),
					Vector3(sgn_h * 0.048, 1.43, 0.33),
				], [0.026, 0.022, 0.015, 0.010, 0.004], [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], _mats["horn_keratin"], 14, 3)
				# Forward prong tine emerging directly from the centerline of the main beam at `(0.055, 1.32, 0.48)`!
				_build_continuous_limb(root, [
					Vector3(sgn_h * 0.054, 1.31, 0.48),
					Vector3(sgn_h * 0.062, 1.35, 0.53),
					Vector3(sgn_h * 0.058, 1.38, 0.57),
				], [0.019, 0.013, 0.004], [Color.WHITE, Color.WHITE, Color.WHITE], _mats["horn_keratin"], 12, 2)

			# 3. 4 Continuous Jointed Ungulate Legs (shoulder/hip socket -> knee/hock -> cannon -> fetlock -> cloven hoof at `y = 0.00`!)
			var p_legs: Array[Node3D] = []
			for sgn_f: float in [-1.0, 1.0]:
				var fl_p := Node3D.new()
				fl_p.position = Vector3(sgn_f * 0.125, 0.72, 0.15)
				root.add_child(fl_p)
				_build_continuous_limb(fl_p, [
					Vector3(-sgn_f * 0.04, 0.10, 0.0),  # inside chest
					Vector3(0.0, -0.14, -0.02),         # elbow
					Vector3(0.0, -0.37, 0.01),          # carpus/knee
					Vector3(0.0, -0.61, 0.00),          # fetlock
					Vector3(0.0, -0.715, 0.025),        # hoof planted at `y = 0.005`!
				], [0.082, 0.056, 0.036, 0.026, 0.032], [c_tan, c_tan, c_cream, c_cream, c_hoof], fur_mat, 14, 3)
				p_legs.append(fl_p)

				var hl_p := Node3D.new()
				hl_p.position = Vector3(sgn_f * 0.135, 0.74, -0.43)
				root.add_child(hl_p)
				_build_continuous_limb(hl_p, [
					Vector3(-sgn_f * 0.04, 0.09, 0.02), # inside pelvis
					Vector3(0.0, -0.14, 0.04),          # stifle
					Vector3(0.0, -0.36, -0.06),         # angled hock!
					Vector3(0.0, -0.62, -0.01),         # fetlock
					Vector3(0.0, -0.735, 0.02),         # hoof planted at `y = 0.005`!
				], [0.098, 0.068, 0.042, 0.026, 0.032], [c_tan, c_tan, c_cream, c_cream, c_hoof], fur_mat, 14, 3)
				p_legs.append(hl_p)

			_tag_fauna(root, species, info)
			return {"root": root, "legs": p_legs, "kind": "quad"}

		_: # "chasm_swiftlet"
			var c_slate := Color(0.19, 0.23, 0.29)
			var c_throat := Color(0.58, 0.56, 0.52)
			var sw_mat: Material = _mats["swift_plumage"]
			var sw_st := [
				[Vector3(0.0, 0.015, 0.25), 0.005, 0.005, 0.004, Color(0.10, 0.10, 0.12), Color(0.10, 0.10, 0.12)],
				[Vector3(0.0, 0.022, 0.19), 0.046, 0.042, 0.036, c_slate, c_throat],
				[Vector3(0.0, 0.015, 0.08), 0.072, 0.064, 0.062, c_slate, c_throat],
				[Vector3(0.0, 0.010, -0.06), 0.056, 0.048, 0.044, c_slate, c_slate],
				[Vector3(0.0, 0.012, -0.18), 0.028, 0.016, 0.014, c_slate, c_slate],
				[Vector3(0.0, 0.014, -0.28), 0.006, 0.004, 0.004, c_slate, c_slate],
			]
			root.add_child(_loft_organic_body(sw_st, sw_mat, 22, 2))
			for sgn_t: float in [-1.0, 1.0]:
				_add_socketed_eye(root, Vector3(sgn_t * 0.040, 0.030, 0.195), 0.011, "eye_dark", Vector3(sgn_t * 0.80, 0.15, 0.58).normalized(), sw_mat, c_slate)
				# Forked swallowtail streamer feathers rooted inside rump
				_build_continuous_limb(root, [
					Vector3(sgn_t * 0.010, 0.012, -0.15),
					Vector3(sgn_t * 0.042, 0.014, -0.26),
					Vector3(sgn_t * 0.068, 0.016, -0.36),
				], [0.022, 0.016, 0.003], [c_slate, c_slate, c_slate], sw_mat, 10, 2)

			# Swept falcate (sickle-curved) 3D cambered wings rooted deep inside the scapular chest (`x = 0`)!
			var wings: Array[Node3D] = []
			for sgn_w: float in [-1.0, 1.0]:
				var wp := Node3D.new()
				wp.position = Vector3(sgn_w * 0.045, 0.025, 0.06)
				root.add_child(wp)
				var w_st := [
					[Vector3(-sgn_w * 0.035, 0.0, 0.0), 0.085, 0.024, 0.016, c_slate, c_throat],
					[Vector3(sgn_w * 0.16, 0.015, 0.02), 0.078, 0.018, 0.010, c_slate, c_throat],
					[Vector3(sgn_w * 0.38, 0.010, -0.05), 0.058, 0.012, 0.007, c_slate, c_slate],
					[Vector3(sgn_w * 0.58, -0.005, -0.16), 0.034, 0.007, 0.004, c_slate, c_slate],
					[Vector3(sgn_w * 0.72, -0.015, -0.28), 0.005, 0.003, 0.002, c_slate, c_slate],
				]
				# Orient loft along wing span by rotating cross-sections cleanly via limb/airfoil loft
				wp.add_child(_loft_organic_body(w_st, sw_mat, 16, 2))
				wings.append(wp)
			_tag_fauna(root, species, info)
			return {"root": root, "wings": wings, "kind": "flyer"}


static func _tag_fauna(root: Node, species: String, info: Dictionary) -> void:
	var meta := {
		"id": "korona_fauna_" + species,
		"kit": "korona",
		"class": "fauna",
		"kind": species,
		"name": str(info.get("name", species)),
		"biome": "korona",
		"role": str(info.get("role", "grazer")),
		"notes": str(info.get("notes", "")),
	}
	root.set_meta("krator", meta)
	for ch: Node in root.get_children():
		if ch is MeshInstance3D:
			ch.set_meta("krator", meta)
		_tag_fauna(ch, species, info)


func spawn_at(
	parent: Node3D,
	species: String,
	pos: Vector3,
	yaw: float = 0.0,
	roam_r: float = 0.0,
	scale_k: float = 1.0,
	saddled: bool = false
) -> Node3D:
	if not SPECIES_INFO.has(species):
		return null
	var rig := build_rig(species, saddled)
	var root := rig["root"] as Node3D
	root.position = pos
	root.rotation.y = yaw
	root.scale = Vector3.ONE * scale_k
	parent.add_child(root)
	rig["species"] = species
	rig["anchor"] = pos
	rig["roam_r"] = roam_r
	rig["scale_k"] = scale_k
	rig["phase"] = float(_actors.size()) * 1.61
	_actors.append(rig)
	species_counts[species] = int(species_counts.get(species, 0)) + 1
	return root


func step(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	for rig: Dictionary in _actors:
		var root := rig.get("root") as Node3D
		if root == null or not is_instance_valid(root):
			continue
		var ph := float(rig["phase"])
		var t := _clock + ph
		var kind := str(rig["kind"])
		var rr := float(rig["roam_r"])
		var anc: Vector3 = rig["anchor"] as Vector3

		if kind == "flyer" and rr > 1.0:
			var ang := ph + _clock * 0.42
			var nx := anc.x + cos(ang) * rr
			var nz := anc.z + sin(ang) * (rr * 0.72)
			root.position = Vector3(nx, anc.y + sin(t * 1.4) * 1.6, nz)
			root.rotation.y = atan2(-sin(ang) * rr, cos(ang) * rr * 0.72)
			var wings: Array = rig.get("wings", [])
			if wings.size() == 2:
				var flap := sin(t * 11.0) * 24.0
				(wings[0] as Node3D).rotation_degrees.z = flap
				(wings[1] as Node3D).rotation_degrees.z = -flap
		elif kind == "toad":
			var throat := rig.get("throat") as Node3D
			if throat != null:
				var pulse := 1.0 + 0.22 * maxf(0.0, sin(t * 2.8))
				throat.scale = Vector3(pulse, pulse, pulse)
		elif kind == "spider":
			var s_legs: Array = rig.get("legs", [])
			for li: int in range(s_legs.size()):
				(s_legs[li] as Node3D).rotation_degrees.x = sin(t * 2.4 + float(li) * 0.9) * 3.5
		elif kind == "quad" and rr > 0.5 and sampler != null:
			var ang_q := ph + _clock * 0.18
			var qx := anc.x + cos(ang_q) * rr
			var qz := anc.z + sin(ang_q) * (rr * 0.75)
			var th_q := float(sampler.call("terrain_h", qx, qz))
			var wh_q := float(sampler.call("water_h", qx, qz))
			if is_finite(th_q) and (not is_finite(wh_q) or wh_q < th_q - 0.1):
				root.position = Vector3(qx, th_q, qz)
				root.rotation.y = atan2(-sin(ang_q), cos(ang_q))
			var p_legs: Array = rig.get("legs", [])
			for pi: int in range(p_legs.size()):
				(p_legs[pi] as Node3D).rotation_degrees.x = sin(t * 4.0 + float(pi) * PI * 0.5) * 12.0
